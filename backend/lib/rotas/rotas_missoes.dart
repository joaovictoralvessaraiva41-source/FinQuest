import 'dart:convert';

import 'package:shelf/shelf.dart';
import 'package:shelf_router/shelf_router.dart';

import '../http/resposta_json.dart';
import '../repositorios/repositorio_missoes.dart';
import '../servicos/servico_autenticacao.dart';
import '../servicos/servico_token.dart';

/// Organiza as rotas autenticadas de consulta e conclusão de missões
Router rotasMissoes(
  RepositorioMissoes missoes,
  ServicoAutenticacao autenticacao,
) {
  final roteador = Router();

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
      if (await autenticacao.usuarios.buscarPorId(usuario) == null) {
        throw TokenInvalido();
      }
      return await acao(usuario);
    } on TokenInvalido {
      return respostaJson(
        401,
        {'message': 'Não autorizado'},
        cabecalhos: {'www-authenticate': 'Bearer'},
      );
    } on RespostasDesafioInvalidas {
      return respostaJson(400, {'message': 'Respostas incorretas.'});
    } on MissaoBloqueada {
      return respostaJson(403, {'message': 'Missão bloqueada.'});
    } on MissaoNaoEncontrada {
      return respostaJson(404, {'message': 'Missão não encontrada.'});
    } on MissaoJaConcluida {
      return respostaJson(409, {'message': 'Missão já concluída.'});
    } catch (_) {
      return respostaJson(500, {'message': 'Erro interno do servidor'});
    }
  }

  roteador.get(
    '/missions',
    (Request requisicao) => proteger(
      requisicao,
      (usuario) async => respostaJson(200, {
        'missions': (await missoes.listar(usuario))
            .map((missao) => missao.toJson())
            .toList(),
      }),
    ),
  );
  roteador.post(
    '/missions/<codigo>/complete',
    (Request requisicao, String codigo) =>
        proteger(requisicao, (usuario) async {
          final corpo = await _lerCorpo(requisicao);
          final respostas = corpo['answers'];
          // Limita a quantidade de respostas e aceita apenas textos
          if (respostas is! List ||
              respostas.length > 8 ||
              respostas.any((resposta) => resposta is! String)) {
            throw RespostasDesafioInvalidas();
          }
          final conclusao = await missoes.concluir(
            usuario,
            codigo,
            respostas.cast<Object?>(),
          );
          return respostaJson(200, {'mission': conclusao.toJson()});
        }),
  );
  return roteador;
}

Future<Map<String, dynamic>> _lerCorpo(Request requisicao) async {
  final tipo = requisicao.headers['content-type']
      ?.split(';')
      .first
      .trim()
      .toLowerCase();
  if (tipo != 'application/json') throw RespostasDesafioInvalidas();
  final bytes = <int>[];
  await for (final trecho in requisicao.read()) {
    if (bytes.length + trecho.length > 16384) {
      throw RespostasDesafioInvalidas();
    }
    bytes.addAll(trecho);
  }
  try {
    final corpo = jsonDecode(utf8.decode(bytes));
    if (corpo is! Map<String, dynamic>) throw RespostasDesafioInvalidas();
    return corpo;
  } on FormatException {
    throw RespostasDesafioInvalidas();
  }
}
