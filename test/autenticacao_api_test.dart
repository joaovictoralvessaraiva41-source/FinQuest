import 'dart:convert';

import 'package:finquest/backend/api_requests/autenticacao_api.dart';
import 'package:finquest/backend/configuracao_api.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'apoio_autenticacao.dart';

void main() {
  AutenticacaoApi criarApi(http.Client cliente,
          {Duration prazo = const Duration(seconds: 1)}) =>
      AutenticacaoApi(
          enderecoBase: Uri.parse('https://finquest.test'),
          cliente: cliente,
          prazo: prazo,
          agora: () => instanteTeste);

  test('cadastro envia JSON exato, autentica e valida /me sem repetir cadastro',
      () async {
    final chamadas = <String>[];
    const senha = ' Senha"com\\caracteres123! ';
    final cliente = MockClient((requisicao) async {
      chamadas.add('${requisicao.method} ${requisicao.url.path}');
      expect(requisicao.url.origin, 'https://finquest.test');
      expect(requisicao.followRedirects, isFalse);
      if (requisicao.url.path == '/auth/me') {
        expect(requisicao.headers['authorization'], 'Bearer ${tokenTeste()}');
        return respostaJsonTeste({'user': usuarioTeste});
      }
      expect(requisicao.headers.containsKey('authorization'), isFalse);
      expect(requisicao.headers['content-type'], contains('application/json'));
      final corpo = jsonDecode(utf8.decode(requisicao.bodyBytes));
      expect(corpo['password'], senha);
      expect(corpo['email'], 'maria@example.com');
      if (requisicao.url.path == '/auth/register') {
        expect(corpo, {
          'full_name': 'Maria "Silva"',
          'email': 'maria@example.com',
          'password': senha,
        });
        return respostaJsonTeste({'user': usuarioTeste}, 201);
      }
      expect(corpo.keys, unorderedEquals(['email', 'password']));
      return respostaLoginTeste();
    });
    final resultado = await criarApi(cliente)
        .cadastrar(' Maria "Silva" ', ' MARIA@example.com ', senha);
    expect(resultado.usuario.nomeCompleto, 'Maria Silva');
    expect(resultado.expiraEm, instanteTeste.add(const Duration(hours: 2)));
    expect(chamadas, [
      'POST /auth/register',
      'POST /auth/login',
      'GET /auth/me',
    ]);
  });

  test('e-mail duplicado não tenta login nem repete a criação', () async {
    var chamadas = 0;
    final api = criarApi(MockClient((r) async {
      chamadas++;
      expect(r.url.path, '/auth/register');
      return respostaJsonTeste({'message': 'detalhe não utilizado'}, 409);
    }));
    await expectLater(
        api.cadastrar('Maria', 'maria@example.com', 'senha1234'),
        throwsA(isA<FalhaAutenticacao>()
            .having((e) => e.codigoHttp, 'código', 409)
            .having((e) => e.contaCriada, 'conta criada', isFalse)));
    expect(chamadas, 1);
  });

  test('conta criada com login recusado permite login manual', () async {
    var cadastros = 0;
    final api = criarApi(MockClient((r) async {
      if (r.url.path == '/auth/register') {
        cadastros++;
        return respostaJsonTeste({'user': usuarioTeste}, 201);
      }
      return respostaJsonTeste({}, 401);
    }));
    await expectLater(
        api.cadastrar('Maria', 'maria@example.com', 'senha1234'),
        throwsA(isA<FalhaAutenticacao>()
            .having((e) => e.contaCriada, 'conta criada', isTrue)));
    expect(cadastros, 1);
  });

  for (final codigo in [400, 401, 403, 500, 503]) {
    test('HTTP $codigo produz falha segura sem mensagem bruta', () async {
      final api = criarApi(MockClient((_) async =>
          respostaJsonTeste({'message': 'SEGREDO_NAO_EXIBIR'}, codigo)));
      await expectLater(
          api.entrar('maria@example.com', 'senha1234'),
          throwsA(isA<FalhaAutenticacao>()
              .having((e) => e.codigoHttp, 'código', codigo)
              .having((e) => e.mensagem, 'mensagem segura',
                  isNot(contains('SEGREDO_NAO_EXIBIR')))));
    });
  }

  test('erro de rede não expõe a exceção original', () async {
    final api = criarApi(MockClient(
        (_) async => throw http.ClientException('SEGREDO_NAO_EXIBIR')));
    await expectLater(
        api.entrar('maria@example.com', 'senha1234'),
        throwsA(isA<FalhaAutenticacao>().having((e) => e.mensagem,
            'mensagem segura', isNot(contains('SEGREDO_NAO_EXIBIR')))));
  });

  test('prazo de resposta é limitado e não dispara nova tentativa', () async {
    var chamadas = 0;
    final api = criarApi(MockClient((_) async {
      chamadas++;
      await Future<void>.delayed(const Duration(milliseconds: 20));
      return respostaLoginTeste();
    }), prazo: const Duration(milliseconds: 1));
    await expectLater(api.entrar('maria@example.com', 'senha1234'),
        throwsA(isA<FalhaAutenticacao>()));
    await Future<void>.delayed(const Duration(milliseconds: 30));
    expect(chamadas, 1);
  });

  final tokensInvalidos = [
    '',
    'nao-e-token',
    'a' * 63,
    'a' * 65,
    'g' * 64,
    'A' * 64,
    'cabecalho.conteudo.assinatura',
  ];
  for (var i = 0; i < tokensInvalidos.length; i++) {
    test('token inválido $i não estabelece sessão nem chama /me', () async {
      final api = criarApi(MockClient((r) async {
        expect(r.url.path, '/auth/login');
        return respostaLoginTeste(token: tokensInvalidos[i]);
      }));
      await expectLater(api.entrar('maria@example.com', 'senha1234'),
          throwsA(isA<FalhaAutenticacao>()));
    });
  }

  for (final expiracao in <Object?>[
    null,
    123,
    'invalida',
    '2030-01-01T02:00:00',
    instanteTeste.toIso8601String(),
    instanteTeste.subtract(const Duration(seconds: 1)).toIso8601String(),
  ]) {
    test('expiração inválida $expiracao não chama /me', () async {
      final api = criarApi(MockClient((r) async {
        expect(r.url.path, '/auth/login');
        return respostaJsonTeste({
          'token': tokenTeste(),
          'user': usuarioTeste,
          'expires_at': expiracao,
        });
      }));
      await expectLater(api.entrar('maria@example.com', 'senha1234'),
          throwsA(isA<FalhaAutenticacao>()));
    });
  }

  test('/me é obrigatório e sua recusa não é ignorada', () async {
    final api = criarApi(MockClient((r) async => r.url.path == '/auth/login'
        ? respostaLoginTeste()
        : respostaJsonTeste({}, 401)));
    await expectLater(
        api.entrar('maria@example.com', 'senha1234'),
        throwsA(isA<FalhaAutenticacao>()
            .having((e) => e.codigoHttp, 'código', 401)));
  });

  test('/me não pode confirmar outro usuário', () async {
    final api = criarApi(MockClient((r) async => r.url.path == '/auth/login'
        ? respostaLoginTeste()
        : respostaJsonTeste({
            'user': {...usuarioTeste, 'id': 2}
          })));
    await expectLater(api.entrar('maria@example.com', 'senha1234'),
        throwsA(isA<FalhaAutenticacao>()));
  });

  test('resposta HTTP 200 sem contrato válido é rejeitada', () async {
    final api = criarApi(MockClient((_) async => http.Response('HTML', 200)));
    await expectLater(api.entrar('maria@example.com', 'senha1234'),
        throwsA(isA<FalhaAutenticacao>()));
  });

  test('autenticação não usa cache', () async {
    var chamadas = 0;
    final api = criarApi(MockClient((r) async {
      chamadas++;
      return r.url.path == '/auth/login'
          ? respostaLoginTeste()
          : respostaJsonTeste({'user': usuarioTeste});
    }));
    await api.entrar('maria@example.com', 'senha1234');
    await api.entrar('maria@example.com', 'senha1234');
    expect(chamadas, 4);
  });

  test('URL base rejeita credenciais e caminhos inesperados', () {
    for (final endereco in [
      'ftp://servidor',
      'https://usuario:senha@servidor',
      'https://servidor/api',
      'https://servidor?token=x'
    ]) {
      expect(() => ConfiguracaoApi.validar(endereco), throwsFormatException);
    }
    expect(ConfiguracaoApi.validar('http://10.0.2.2:3000').host, '10.0.2.2');
  });
}
