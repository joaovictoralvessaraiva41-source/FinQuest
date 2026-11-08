import 'dart:async';

import 'package:finquest/backend/api_requests/autenticacao_api.dart';
import 'package:finquest/backend/sessao_autenticacao.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'apoio_autenticacao.dart';

void main() {
  SessaoAutenticacao criarSessao(http.Client cliente) => SessaoAutenticacao(
      api: AutenticacaoApi(
          enderecoBase: Uri.parse('https://finquest.test'),
          cliente: cliente,
          agora: () => instanteTeste),
      agora: () => instanteTeste);

  test('sessão só é estabelecida depois da confirmação /me', () async {
    final confirmar = Completer<http.Response>();
    final chegouAoPerfil = Completer<void>();
    final sessao = criarSessao(MockClient((r) async {
      if (r.url.path == '/auth/login') return respostaLoginTeste();
      chegouAoPerfil.complete();
      return confirmar.future;
    }));
    addTearDown(sessao.dispose);
    final operacao = sessao.entrar('maria@example.com', 'senha1234');
    await chegouAoPerfil.future;
    expect(sessao.autenticada, isFalse);
    confirmar.complete(respostaJsonTeste({'user': usuarioTeste}));
    expect(await operacao, isTrue);
    expect(sessao.usuario!.id, 1);
    sessao.sair();
    expect(sessao.autenticada, isFalse);
    expect(sessao.usuario, isNull);
  });

  test('resposta tardia depois de sair não recria a sessão', () async {
    final confirmar = Completer<http.Response>();
    final chegouAoPerfil = Completer<void>();
    final sessao = criarSessao(MockClient((r) async {
      if (r.url.path == '/auth/login') return respostaLoginTeste();
      chegouAoPerfil.complete();
      return confirmar.future;
    }));
    addTearDown(sessao.dispose);
    final operacao = sessao.entrar('maria@example.com', 'senha1234');
    await chegouAoPerfil.future;
    sessao.sair();
    confirmar.complete(respostaJsonTeste({'user': usuarioTeste}));
    expect(await operacao, isFalse);
    expect(sessao.autenticada, isFalse);
  });

  test('401 ao revalidar encerra a sessão e informa novo login', () async {
    var consultas = 0;
    final sessao = criarSessao(MockClient((r) async {
      if (r.url.path == '/auth/login') return respostaLoginTeste();
      consultas++;
      return consultas == 1
          ? respostaJsonTeste({'user': usuarioTeste})
          : respostaJsonTeste({}, 401);
    }));
    addTearDown(sessao.dispose);
    await sessao.entrar('maria@example.com', 'senha1234');
    await sessao.validarSessao();
    expect(sessao.autenticada, isFalse);
    expect(sessao.consumirAviso(), contains('Entre novamente'));
    expect(sessao.consumirAviso(), isNull);
  });

  test('indisponibilidade temporária não apaga sessão ainda válida', () async {
    var consultas = 0;
    final sessao = criarSessao(MockClient((r) async {
      if (r.url.path == '/auth/login') return respostaLoginTeste();
      consultas++;
      return consultas == 1
          ? respostaJsonTeste({'user': usuarioTeste})
          : respostaJsonTeste({}, 503);
    }));
    addTearDown(sessao.dispose);
    await sessao.entrar('maria@example.com', 'senha1234');
    await sessao.validarSessao();
    expect(sessao.autenticada, isTrue);
  });

  test('nova instância não recupera token ou usuário da sessão anterior',
      () async {
    final cliente = MockClient((r) async => r.url.path == '/auth/login'
        ? respostaLoginTeste()
        : respostaJsonTeste({'user': usuarioTeste}));
    final primeira = criarSessao(cliente);
    final segunda = criarSessao(cliente);
    addTearDown(primeira.dispose);
    addTearDown(segunda.dispose);
    await primeira.entrar('maria@example.com', 'senha1234');
    expect(primeira.autenticada, isTrue);
    expect(segunda.autenticada, isFalse);
    expect(segunda.usuario, isNull);
  });
}
