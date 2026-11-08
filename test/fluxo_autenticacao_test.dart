import 'package:finquest/backend/api_requests/autenticacao_api.dart';
import 'package:finquest/backend/sessao_autenticacao.dart';
import 'package:finquest/flutter_flow/nav/nav.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/testing.dart';

import 'apoio_autenticacao.dart';

void main() {
  test('rotas públicas continuam livres e internas exigem autenticação', () {
    for (final publica in [
      '/',
      '/pageBemVindo',
      '/pageLogin',
      '/pageCriarConta'
    ]) {
      expect(redirecionarAutenticacao(publica, false), isNull);
    }
    for (final interna in [
      '/pageHome',
      '/pagePerfil',
      '/pageCofrinho',
      '/pageMissoes',
      '/pageCriarMeta',
      '/pageDetalhesMeta'
    ]) {
      expect(redirecionarAutenticacao(interna, false), '/pageLogin');
      expect(redirecionarAutenticacao(interna, true), isNull);
    }
  });

  testWidgets('expiração da sessão redireciona rota protegida para login',
      (tester) async {
    var agora = instanteTeste;
    final expiraEm = instanteTeste.add(const Duration(seconds: 2));
    final sessao = SessaoAutenticacao(
        api: AutenticacaoApi(
            enderecoBase: Uri.parse('https://finquest.test'),
            cliente: MockClient((r) async => r.url.path == '/auth/login'
                ? respostaLoginTeste(expiraEm: expiraEm)
                : respostaJsonTeste({'user': usuarioTeste})),
            agora: () => agora),
        agora: () => agora);
    await sessao.entrar('maria@example.com', 'senha1234');
    final roteador = GoRouter(
        initialLocation: '/pageHome',
        refreshListenable: sessao,
        redirect: (_, estado) =>
            redirecionarAutenticacao(estado.uri.path, sessao.autenticada),
        routes: [
          GoRoute(
              path: '/pageHome',
              builder: (_, __) => const Text('home de teste')),
          GoRoute(
              path: '/pageLogin',
              builder: (_, __) => const Text('login de teste')),
        ]);
    await tester.pumpWidget(MaterialApp.router(routerConfig: roteador));
    expect(find.text('home de teste'), findsOneWidget);
    agora = agora.add(const Duration(seconds: 3));
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();
    expect(sessao.autenticada, isFalse);
    expect(find.text('login de teste'), findsOneWidget);
    await tester.pumpWidget(const SizedBox.shrink());
    roteador.dispose();
    sessao.dispose();
  });
}
