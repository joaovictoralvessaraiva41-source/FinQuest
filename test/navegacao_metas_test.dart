import 'dart:convert';

import 'package:finquest/backend/sessao_autenticacao.dart';
import 'package:finquest/components/goal_card_widget.dart';
import 'package:finquest/pages/page_cofrinho/page_cofrinho_widget.dart';
import 'package:finquest/pages/page_criar_meta/page_criar_meta_widget.dart';
import 'package:finquest/pages/page_detalhes_meta/page_detalhes_meta_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'apoio_autenticacao.dart';
import 'metas_api_test.dart' show metaTeste;

void main() {
  for (final voltar in ['cabeçalho', 'sistema', 'evento do navegador']) {
    testWidgets('criação sai do histórico e volta pelo $voltar para o Cofrinho',
        (tester) async {
      Map<String, Object?>? meta;
      var cadastros = 0;
      var consultasLista = 0;
      await http.runWithClient(() async {
        final sessao = SessaoAutenticacao.instance;
        sessao.sair();
        addTearDown(sessao.sair);
        await sessao.entrar('maria@example.com', 'senha-ficticia');
        tester.view.physicalSize = const Size(1200, 2400);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        final roteador = GoRouter(initialLocation: '/pageCofrinho', routes: [
          GoRoute(
              name: PageCofrinhoWidget.routeName,
              path: '/pageCofrinho',
              builder: (_, __) => const PageCofrinhoWidget()),
          GoRoute(
              name: PageCriarMetaWidget.routeName,
              path: '/pageCriarMeta',
              builder: (_, __) => const PageCriarMetaWidget()),
          GoRoute(
              name: PageDetalhesMetaWidget.routeName,
              path: '/pageDetalhesMeta',
              builder: (_, estado) => PageDetalhesMetaWidget(
                  metaId: estado.uri.queryParameters['metaId'])),
        ]);
        addTearDown(roteador.dispose);
        await tester.pumpWidget(MaterialApp.router(routerConfig: roteador));
        await tester.pumpAndSettle();
        expect(consultasLista, 1);
        await tester.ensureVisible(find.text('Criar nova meta'));
        await tester.tap(find.text('Criar nova meta'));
        await tester.pumpAndSettle();
        final estadoCriacao = tester.state(find.byType(PageCriarMetaWidget));
        final campos = find.byType(TextFormField);
        await tester.enterText(campos.at(0), 'Viagem criada no teste');
        await tester.enterText(campos.at(1), '1.000,00');
        await tester.ensureVisible(find.text('Criar minha meta'));
        await tester.tap(find.text('Criar minha meta'));
        await tester.pumpAndSettle();
        expect(cadastros, 1);
        expect(find.byType(PageDetalhesMetaWidget), findsOneWidget);
        expect(
            tester
                .widget<PageDetalhesMetaWidget>(
                    find.byType(PageDetalhesMetaWidget))
                .metaId,
            '4');
        expect(estadoCriacao.mounted, isFalse);
        expect(find.byType(PageCriarMetaWidget, skipOffstage: false),
            findsNothing);

        if (voltar == 'cabeçalho') {
          await tester.tap(find.byIcon(Icons.arrow_back_ios_new_rounded));
        } else if (voltar == 'sistema') {
          await tester.binding.handlePopRoute();
        } else {
          // Simula a notificação de endereço recebida pelo Router ao voltar na web.
          await roteador.routeInformationProvider.didPushRouteInformation(
            RouteInformation(uri: Uri.parse('/pageCofrinho')),
          );
        }
        await tester.pumpAndSettle();
        expect(find.byType(PageCofrinhoWidget), findsOneWidget);
        expect(find.byType(PageDetalhesMetaWidget), findsNothing);
        expect(find.byType(PageCriarMetaWidget, skipOffstage: false),
            findsNothing);
        expect(find.byType(GoalCardWidget), findsOneWidget);
        expect(tester.widget<GoalCardWidget>(find.byType(GoalCardWidget)).title,
            contains('Viagem criada no teste'));
        expect(consultasLista, greaterThanOrEqualTo(2));

        await tester.ensureVisible(find.text('Criar nova meta'));
        await tester.tap(find.text('Criar nova meta'));
        await tester.pumpAndSettle();
        for (final campo
            in tester.widgetList<TextFormField>(find.byType(TextFormField))) {
          expect(campo.controller!.text, isEmpty);
        }
        expect(cadastros, 1);
        // Cancelar uma nova criação continua voltando normalmente, sem enviar POST.
        await tester.tap(find.byIcon(Icons.arrow_back_rounded));
        await tester.pumpAndSettle();
        expect(find.byType(PageCofrinhoWidget), findsOneWidget);

        // O fluxo já existente de abrir uma meta pelo cartão também é preservado.
        await tester.ensureVisible(find.byType(GoalCardWidget));
        await tester.tap(find.byType(GoalCardWidget));
        await tester.pumpAndSettle();
        expect(find.byType(PageDetalhesMetaWidget), findsOneWidget);
        await tester.tap(find.byIcon(Icons.arrow_back_ios_new_rounded));
        await tester.pumpAndSettle();
        expect(find.byType(PageCofrinhoWidget), findsOneWidget);
        expect(find.byType(GoalCardWidget), findsOneWidget);
        expect(cadastros, 1);
        expect(tester.takeException(), isNull);
        await tester.pumpWidget(const SizedBox.shrink());
        sessao.sair();
      },
          () => MockClient((requisicao) async {
                final caminho = requisicao.url.path;
                if (caminho == '/auth/login') {
                  return respostaLoginTeste(
                      expiraEm:
                          DateTime.now().toUtc().add(const Duration(hours: 2)));
                }
                expect(requisicao.headers['Authorization'],
                    'Bearer ${tokenTeste()}');
                if (caminho == '/auth/me') {
                  return respostaJsonTeste({'user': usuarioTeste});
                }
                if (caminho == '/goals' && requisicao.method == 'GET') {
                  consultasLista++;
                  return respostaJsonTeste({
                    'goals': [if (meta != null) meta]
                  });
                }
                if (caminho == '/savings/recent') {
                  return respostaJsonTeste({'savings': []});
                }
                if (caminho == '/goals' && requisicao.method == 'POST') {
                  cadastros++;
                  final dados =
                      jsonDecode(requisicao.body) as Map<String, dynamic>;
                  expect(dados['title'], 'Viagem criada no teste');
                  expect(dados['target_amount'], '1000.00');
                  meta = {...metaTeste(), 'title': dados['title']};
                  return respostaJsonTeste({'goal': meta}, 201);
                }
                if (caminho == '/goals/4') {
                  return respostaJsonTeste({'goal': meta});
                }
                fail('Requisição inesperada: ${requisicao.method} $caminho');
              }));
    });
  }
}
