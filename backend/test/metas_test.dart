import 'dart:convert';

import 'package:finquest_servidor/aplicacao.dart';
import 'package:finquest_servidor/modelos/meta_financeira.dart';
import 'package:finquest_servidor/repositorios/repositorio_metas.dart';
import 'package:finquest_servidor/servicos/servico_autenticacao.dart';
import 'package:finquest_servidor/servicos/servico_token.dart';
import 'package:shelf/shelf.dart';
import 'package:test/test.dart';

import 'apoio/dubles_autenticacao.dart';

class MetasEmMemoria implements RepositorioMetas {
  int _proximoMovimento = 1;
  @override
  Future<void> excluir(int usuario, int meta) async {
    await detalhar(usuario, meta);
    economias.remove(meta);
    registros.remove(meta);
  }

  @override
  Future<List<EconomiaRecente>> recentes(int usuario) async {
    final itens = <EconomiaRecente>[
      for (final entrada in registros.entries)
        if (entrada.value.usuario == usuario)
          for (final economia in economias[entrada.key]!)
            EconomiaRecente(economia, entrada.key, entrada.value.titulo),
    ];
    itens.sort((a, b) {
      final ordem = b.economia.criadoEm.compareTo(a.economia.criadoEm);
      return ordem == 0
          ? b.economia.identificador.compareTo(a.economia.identificador)
          : ordem;
    });
    return itens.take(5).toList();
  }

  final registros =
      <
        int,
        ({int usuario, String titulo, String categoria, int valor, int prazo})
      >{};
  final economias = <int, List<EconomiaMeta>>{};
  @override
  Future<int> criar(
    int usuario,
    String titulo,
    String categoria,
    int valor,
    int prazo,
  ) async {
    if (registros.values.any((r) => r.usuario == usuario && r.titulo == titulo))
      throw MetaDuplicada();
    final id = registros.length + 1;
    registros[id] = (
      usuario: usuario,
      titulo: titulo,
      categoria: categoria,
      valor: valor,
      prazo: prazo,
    );
    economias[id] = [];
    return id;
  }

  @override
  Future<MetaFinanceira> detalhar(int usuario, int meta) async {
    final registro = registros[meta];
    if (registro == null || registro.usuario != usuario)
      throw MetaNaoEncontrada();
    final historico = economias[meta]!.reversed.toList();
    return MetaFinanceira(
      identificador: meta,
      titulo: registro.titulo,
      categoria: registro.categoria,
      valorMeta: registro.valor,
      prazoMeses: registro.prazo,
      totalEconomizado: historico.fold(0, (soma, item) => soma + item.centavos),
      historico: historico,
    );
  }

  @override
  Future<List<MetaFinanceira>> listar(int usuario) async => [
    for (final id in registros.keys)
      if (registros[id]!.usuario == usuario) await detalhar(usuario, id),
  ];
  @override
  Future<void> economizar(int usuario, int meta, int valor) async {
    await detalhar(usuario, meta);
    economias[meta]!.add(
      EconomiaMeta(_proximoMovimento++, valor, '2030-01-01 10:00:00'),
    );
  }
}

void main() {
  late Handler aplicacao;
  late ServicoSessoes tokens;
  late DateTime agora;
  late MetasEmMemoria metas;
  setUp(() async {
    final usuarios = UsuariosEmMemoria();
    for (var i = 1; i <= 2; i++) {
      await usuarios.criar(
        nomeCompleto: 'Pessoa $i',
        enderecoEmail: 'pessoa$i@example.com',
        hashSenha: 'somente-teste:senha1234',
      );
    }
    agora = DateTime.utc(2030, 1, 1);
    tokens = ServicoSessoes(agora: () => agora);
    metas = MetasEmMemoria();
    aplicacao = criarAplicacao(
      autenticacao: ServicoAutenticacao(
        usuarios,
        DubleGeradorHashSenha(),
        tokens,
      ),
      metas: metas,
      verificarConexao: () async {},
    );
  });
  final cadastro = <String, Object>{
    'title': 'Computador',
    'category': 'Tecnologia',
    'target_amount': '100.01',
    'deadline_months': 3,
    'usuario_id': 2,
  };
  Future<Response> enviar(
    String metodo,
    String caminho, {
    Object? corpo,
    int? usuario = 1,
  }) async => aplicacao(
    Request(
      metodo,
      Uri.parse('http://localhost$caminho'),
      headers: {
        'content-type': 'application/json',
        if (usuario != null) 'authorization': 'Bearer ${tokens.criar(usuario)}',
      },
      body: corpo == null ? null : jsonEncode(corpo),
    ),
  );
  Future<Map<String, dynamic>> ler(Response resposta) async =>
      jsonDecode(await resposta.readAsString()) as Map<String, dynamic>;

  test(
    'token do login usa a mesma sessão em /me e em todas as rotas de metas',
    () async {
      final login = await enviar(
        'POST',
        '/auth/login',
        usuario: null,
        corpo: {'email': 'pessoa1@example.com', 'password': 'senha1234'},
      );
      expect(login.statusCode, 200);
      final token = (await ler(login))['token'] as String;
      expect(tokens.consultar(token).usuarioId, 1);

      Future<Response> comSessao(
        String metodo,
        String caminho, [
        Object? corpo,
      ]) async => aplicacao(
        Request(
          metodo,
          Uri.parse('http://localhost$caminho'),
          headers: {
            'authorization': 'Bearer $token',
            'content-type': 'application/json',
          },
          body: corpo == null ? null : jsonEncode(corpo),
        ),
      );

      expect((await comSessao('GET', '/auth/me')).statusCode, 200);
      expect((await comSessao('POST', '/goals', cadastro)).statusCode, 201);
      expect((await comSessao('GET', '/goals')).statusCode, 200);
      expect((await comSessao('GET', '/goals/1')).statusCode, 200);
      expect(
        (await comSessao('POST', '/goals/1/savings', {
          'amount': '0.10',
        })).statusCode,
        201,
      );
      expect((await comSessao('GET', '/savings/recent')).statusCode, 200);
      expect((await comSessao('DELETE', '/goals/1')).statusCode, 200);
    },
  );

  test(
    'sessão expirada ou de usuário inexistente recebe 401 nas rotas de metas',
    () async {
      final expirado = tokens.criar(1);
      agora = agora.add(const Duration(hours: 2));
      final inexistente = tokens.criar(999);
      final desconhecido = ServicoSessoes().criar(1);
      for (final token in [
        expirado,
        inexistente,
        desconhecido,
        'cabecalho.conteudo.assinatura',
      ]) {
        for (final rota in [
          ('POST', '/goals'),
          ('GET', '/goals'),
          ('GET', '/goals/1'),
          ('POST', '/goals/1/savings'),
          ('GET', '/savings/recent'),
          ('DELETE', '/goals/1'),
        ]) {
          final resposta = await aplicacao(
            Request(
              rota.$1,
              Uri.parse('http://localhost${rota.$2}'),
              headers: {'authorization': 'Bearer $token'},
            ),
          );
          expect(resposta.statusCode, 401);
          expect(resposta.headers['www-authenticate'], 'Bearer');
          expect(resposta.headers['cache-control'], 'no-store');
          expect(await resposta.readAsString(), '{"message":"Não autorizado"}');
        }
      }
      expect(metas.registros, isEmpty);
    },
  );

  test('economias recentes são privadas, limitadas e ordenadas; exclusão remove histórico', () async {
    expect(
      (await ler(await enviar('GET', '/savings/recent')))['savings'],
      isEmpty,
    );
    await enviar('POST', '/goals', corpo: cadastro);
    for (var i = 1; i <= 7; i++) {
      await enviar('POST', '/goals/1/savings', corpo: {'amount': '0.10'});
    }
    final recentes =
        (await ler(await enviar('GET', '/savings/recent')))['savings'] as List;
    expect(recentes.map((e) => e['id']), [7, 6, 5, 4, 3]);
    expect(recentes.first['amount'], '0.10');
    expect(recentes.first['goal_id'], 1);
    expect(recentes.first['goal_title'], cadastro['title']);
    expect(
      (await ler(
        await enviar('GET', '/savings/recent', usuario: 2),
      ))['savings'],
      isEmpty,
    );
    expect((await enviar('DELETE', '/goals/1', usuario: 2)).statusCode, 404);
    expect(metas.economias[1]!.length, 7);
    expect((await enviar('DELETE', '/goals/1')).statusCode, 200);
    expect(metas.economias, isEmpty);
    expect((await enviar('DELETE', '/goals/1')).statusCode, 404);
    expect(
      (await ler(await enviar('GET', '/savings/recent')))['savings'],
      isEmpty,
    );
  });
  test('novos endpoints exigem sessão validada', () async {
    expect((await enviar('DELETE', '/goals/1', usuario: null)).statusCode, 401);
    expect(
      (await enviar('GET', '/savings/recent', usuario: null)).statusCode,
      401,
    );
  });
  test('novo usuário sem metas, criação sem economias e propriedade obtida da sessão', () async {
    expect((await ler(await enviar('GET', '/goals')))['goals'], isEmpty);
    final resposta = await enviar('POST', '/goals', corpo: cadastro);
    expect(resposta.statusCode, 201);
    final meta = (await ler(resposta))['goal'] as Map;
    expect(meta['id'], 1);
    expect(meta['savings'], isEmpty);
    expect(meta['saved_amount'], '0.00');
    expect(meta['progress_percent'], 0);
    expect(meta['monthly_amount'], '33.34');
    expect(metas.registros[1]!.usuario, 1);
    expect(
      (await ler(await enviar('GET', '/goals', usuario: 2)))['goals'],
      isEmpty,
    );
    expect(
      ((await ler(await enviar('GET', '/goals')))['goals'] as List).length,
      1,
    );
  });
  test(
    'detalhes, soma exata, histórico recente e conclusão acima do objetivo',
    () async {
      await enviar('POST', '/goals', corpo: cadastro);
      for (final valor in ['0.10', '0.20', '120.00']) {
        expect(
          (await enviar(
            'POST',
            '/goals/1/savings',
            corpo: {'amount': valor},
          )).statusCode,
          201,
        );
      }
      final meta = (await ler(await enviar('GET', '/goals/1')))['goal'] as Map;
      expect(meta['saved_amount'], '120.30');
      expect(meta['remaining_amount'], '0.00');
      expect(meta['progress_percent'], 100);
      expect(meta['completed'], true);
      expect((meta['savings'] as List).map((e) => e['id']), [3, 2, 1]);
    },
  );
  test('outra conta não consulta nem adiciona economias', () async {
    await enviar('POST', '/goals', corpo: cadastro);
    expect((await enviar('GET', '/goals/1', usuario: 2)).statusCode, 404);
    expect(
      (await enviar(
        'POST',
        '/goals/1/savings',
        usuario: 2,
        corpo: {'amount': '10.00'},
      )).statusCode,
      404,
    );
    expect(metas.economias[1], isEmpty);
  });
  for (final rota in [
    ('GET', '/goals'),
    ('POST', '/goals'),
    ('GET', '/goals/1'),
    ('POST', '/goals/1/savings'),
  ]) {
    test('Sessão obrigatória em ${rota.$1} ${rota.$2}', () async {
      expect(
        (await enviar(
          rota.$1,
          rota.$2,
          usuario: null,
          corpo: cadastro,
        )).statusCode,
        401,
      );
    });
  }
  for (final alteracao in <Map<String, Object?>>[
    {'title': ''},
    {'title': 'x' * 151},
    {'category': 'Inválida'},
    {'deadline_months': 4},
    {'deadline_months': '3'},
    {'target_amount': '0'},
    {'target_amount': '-1'},
    {'target_amount': '1.001'},
    {'target_amount': '10000000000.00'},
    {'target_amount': true},
  ]) {
    test('criação rejeita $alteracao sem gravar', () async {
      expect(
        (await enviar(
          'POST',
          '/goals',
          corpo: {...cadastro, ...alteracao},
        )).statusCode,
        400,
      );
      expect(metas.registros, isEmpty);
    });
  }
  test('duplicidade de título retorna 409', () async {
    await enviar('POST', '/goals', corpo: cadastro);
    expect((await enviar('POST', '/goals', corpo: cadastro)).statusCode, 409);
  });
  test('economias inválidas não geram movimentos', () async {
    await enviar('POST', '/goals', corpo: cadastro);
    for (final valor in ['0', '-1', '1.001', 'NaN', '1e3', '10000000000']) {
      expect(
        (await enviar(
          'POST',
          '/goals/1/savings',
          corpo: {'amount': valor},
        )).statusCode,
        400,
      );
    }
    expect(metas.economias[1], isEmpty);
  });
  test('valores limite e frações conservam centavos', () {
    expect(lerCentavos('9999999999.99'), 999999999999);
    expect(decimalCentavos(lerCentavos('0.1') + lerCentavos('0.2')), '0.30');
  });
}
