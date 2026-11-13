import 'dart:convert';

import 'package:shelf/shelf.dart';
import 'package:shelf_router/shelf_router.dart';

import '../http/resposta_json.dart';
import '../modelos/meta_financeira.dart';
import '../repositorios/repositorio_metas.dart';
import '../servicos/servico_autenticacao.dart';
import '../servicos/servico_token.dart';

/// Organiza as rotas autenticadas de metas e economias do usuário
Router rotasMetas(RepositorioMetas metas, ServicoAutenticacao autenticacao) {
  const categoriasPermitidas = ['Tecnologia', 'Educação', 'Viagem', 'Outros'];
  const prazosPermitidos = [3, 6, 12];
  final roteador = Router();
  // Valida a sessão antes de executar qualquer operação com metas
  Future<Response> proteger(
    Request requisicao,
    Future<Response> Function(int) acao,
  ) async {
    try {
      final token = RegExp(
        r'^Bearer ([0-9a-f]{64})$',
        caseSensitive: false,
      ).firstMatch(requisicao.headers['authorization'] ?? '');
      if (token == null) throw TokenInvalido();
      final usuario = autenticacao.sessoes.consultar(token.group(1)!).usuarioId;
      if (await autenticacao.usuarios.buscarPorId(usuario) == null)
        throw TokenInvalido();
      return await acao(usuario);
    } on TokenInvalido {
      return respostaJson(
        401,
        {'message': 'Não autorizado'},
        cabecalhos: {'www-authenticate': 'Bearer'},
      );
    } on DadosMetaInvalidos {
      return respostaJson(400, {
        'message': 'Confira os dados da meta ou da economia.',
      });
    } on MetaNaoEncontrada {
      return respostaJson(404, {'message': 'Meta não encontrada.'});
    } on MetaDuplicada {
      return respostaJson(409, {
        'message': 'Já existe uma meta com esse título.',
      });
    } catch (_) {
      return respostaJson(500, {'message': 'Erro interno do servidor'});
    }
  }

  roteador.post(
    '/goals',
    (Request requisicao) => proteger(requisicao, (usuario) async {
      final corpo = await _lerCorpo(requisicao);
      final titulo = _texto(corpo['title'], 150);
      final categoria = _texto(corpo['category'], 100);
      if (!categoriasPermitidas.contains(categoria)) throw DadosMetaInvalidos();
      final prazo = corpo['deadline_months'];
      if (prazo is! int || !prazosPermitidos.contains(prazo))
        throw DadosMetaInvalidos();
      final id = await metas.criar(
        usuario,
        titulo,
        categoria,
        lerCentavos(corpo['target_amount']),
        prazo,
      );
      final metaCriada = await metas.detalhar(usuario, id);
      return respostaJson(201, {
        'goal': metaCriada.toJson(incluirHistorico: true),
      });
    }),
  );
  roteador.get(
    '/goals',
    (Request requisicao) => proteger(
      requisicao,
      (usuario) async => respostaJson(200, {
        'goals': (await metas.listar(usuario))
            .map((meta) => meta.toJson())
            .toList(),
      }),
    ),
  );
  roteador.get(
    '/goals/<id>',
    (Request requisicao, String id) => proteger(requisicao, (usuario) async {
      final metaEncontrada = await metas.detalhar(usuario, _id(id));
      return respostaJson(200, {
        'goal': metaEncontrada.toJson(incluirHistorico: true),
      });
    }),
  );
  roteador.post(
    '/goals/<id>/savings',
    (Request requisicao, String id) => proteger(requisicao, (usuario) async {
      final meta = _id(id);
      final corpo = await _lerCorpo(requisicao);
      await metas.economizar(usuario, meta, lerCentavos(corpo['amount']));
      final metaAtualizada = await metas.detalhar(usuario, meta);
      return respostaJson(201, {
        'goal': metaAtualizada.toJson(incluirHistorico: true),
      });
    }),
  );
  roteador.get(
    '/savings/recent',
    (Request requisicao) => proteger(
      requisicao,
      (usuario) async => respostaJson(200, {
        'savings': (await metas.recentes(usuario))
            .map((item) => item.toJson())
            .toList(),
      }),
    ),
  );
  roteador.delete(
    '/goals/<id>',
    (Request requisicao, String id) => proteger(requisicao, (usuario) async {
      await metas.excluir(usuario, _id(id));
      return respostaJson(200, {
        'message': 'Meta e histórico de economias excluídos.',
      });
    }),
  );
  return roteador;
}

int _id(String texto) {
  final id = int.tryParse(texto);
  if (!RegExp(r'^[1-9][0-9]*$').hasMatch(texto) || id == null || id <= 0)
    throw DadosMetaInvalidos();
  return id;
}

String _texto(Object? valor, int tamanho) {
  if (valor is! String) throw DadosMetaInvalidos();
  final texto = valor.trim();
  if (texto.isEmpty ||
      texto.runes.length > tamanho ||
      RegExp(r'[\x00-\x1f\x7f]').hasMatch(valor))
    throw DadosMetaInvalidos();
  return texto;
}

Future<Map<String, dynamic>> _lerCorpo(Request requisicao) async {
  final tipoConteudo = requisicao.headers['content-type']
      ?.split(';')
      .first
      .trim()
      .toLowerCase();
  if (tipoConteudo != 'application/json') throw DadosMetaInvalidos();
  final bytes = <int>[];
  await for (final trecho in requisicao.read()) {
    if (bytes.length + trecho.length > 16384) throw DadosMetaInvalidos();
    bytes.addAll(trecho);
  }
  try {
    final corpo = jsonDecode(utf8.decode(bytes));
    if (corpo is! Map<String, dynamic>) throw DadosMetaInvalidos();
    return corpo;
  } on FormatException {
    throw DadosMetaInvalidos();
  }
}
