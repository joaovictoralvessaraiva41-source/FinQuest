import 'dart:async';

import 'package:finquest/backend/api_requests/autenticacao_api.dart';
import 'package:finquest/backend/api_requests/metas_api.dart';
import 'package:finquest/backend/sessao_autenticacao.dart';
import 'package:finquest/components/button_widget.dart';
import 'package:finquest/pages/page_home/page_home_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'apoio_autenticacao.dart';
import 'metas_api_test.dart' show metaTeste;

void main() {
  late SessaoAutenticacao sessao;
  late MetasApi api;
  late DateTime agora;
  late int conta;
  late String nome;
  late int consultas;
  late Future<http.Response> Function(http.Request) responderMetas;

  setUp(() async {
    agora = instanteTeste;
    conta = 1;
    nome = 'Maria Silva';
    consultas = 0;
    sessao = SessaoAutenticacao(
      agora: () => agora,
      api: AutenticacaoApi(
        agora: () => agora,
        enderecoBase: Uri.parse('https://finquest.test'),
        cliente: MockClient((r) async {
          final usuario = {...usuarioTeste, 'id': conta, 'full_name': nome};
          return r.url.path == '/auth/login'
              ? respostaJsonTeste({
                  'user': usuario,
                  'token': tokenTeste(conta: conta),
                  'expires_at':
                      agora.add(const Duration(hours: 2)).toIso8601String(),
                })
              : respostaJsonTeste({'user': usuario});
        }),
      ),
    );
    addTearDown(sessao.dispose);
    await sessao.entrar('pessoa@example.com', 'senha-ficticia');
    responderMetas = (_) async => respostaJsonTeste({'goals': []});
    api = MetasApi(
      sessao: sessao,
      enderecoBase: Uri.parse('https://finquest.test'),
      cliente: MockClient((r) async {
        consultas++;
        expect(r.method, 'GET');
        expect(r.url.path, '/goals');
        expect(
            r.headers['Authorization'], 'Bearer ${tokenTeste(conta: conta)}');
        return responderMetas(r);
      }),
    );
  });

  group('Estado da Home', () {
    late PageHomeModel modelo;
    setUp(() {
      modelo = PageHomeModel(sessao: sessao, api: api);
      modelo.buttonModel = ButtonModel();
      addTearDown(modelo.dispose);
    });

    test('saudação e inicial usam o usuário da sessão e reconhecem acentos',
        () async {
      expect(modelo.saudacao, 'Oi, Maria.');
      expect(modelo.inicial, 'M');
      nome = '  Érica   Oliveira ';
      await sessao.entrar('erica@example.com', 'senha-ficticia');
      expect(modelo.saudacao, 'Oi, Érica.');
      expect(modelo.inicial, 'É');
    });

    test('carregamento e lista vazia não exibem economias inventadas',
        () async {
      final resposta = Completer<http.Response>();
      responderMetas = (_) => resposta.future;
      final carregamento = modelo.carregarMetas();
      expect(modelo.resumoCofrinho, 'Carregando suas metas...');
      resposta.complete(respostaJsonTeste({'goals': []}));
      await carregamento;
      expect(modelo.resumoCofrinho, 'Você ainda não tem metas.');
      expect(consultas, 1);
    });

    test('soma centavos de todas as metas sem arredondamento binário',
        () async {
      responderMetas = (_) async => respostaJsonTeste({
            'goals': [
              {...metaTeste(), 'id': 1, 'saved_amount': '0.10'},
              {...metaTeste(), 'id': 2, 'saved_amount': '0.20'},
            ]
          });
      await modelo.carregarMetas();
      expect(modelo.resumoCofrinho, '2 metas · R\$ 0,30 economizados');
    });

    test('uma meta tem singular e usa o formatador monetário existente',
        () async {
      responderMetas = (_) async => respostaJsonTeste({
            'goals': [
              {...metaTeste(), 'saved_amount': '1234.56'},
            ]
          });
      await modelo.carregarMetas();
      expect(modelo.resumoCofrinho, '1 meta · R\$ 1.234,56 economizados');
    });

    test('totais grandes permanecem exatos também no Flutter Web', () async {
      responderMetas = (_) async => respostaJsonTeste({
            'goals': [
              {...metaTeste(), 'id': 1, 'saved_amount': '90071992547409.91'},
              {...metaTeste(), 'id': 2, 'saved_amount': '90071992547409.91'},
            ]
          });
      await modelo.carregarMetas();
      expect(modelo.resumoCofrinho,
          '2 metas · R\$ 180.143.985.094.819,82 economizados');
    });

    for (final codigo in [403, 500]) {
      test('erro HTTP $codigo não se apresenta como lista vazia', () async {
        responderMetas = (_) async => respostaJsonTeste({}, codigo);
        await modelo.carregarMetas();
        expect(modelo.resumoCofrinho, 'Não foi possível carregar suas metas.');
      });
    }

    test('erro de rede ou JSON inválido remove o resumo anterior', () async {
      responderMetas = (_) async => respostaJsonTeste({
            'goals': [metaTeste()]
          });
      await modelo.carregarMetas();
      responderMetas =
          (_) async => throw http.ClientException('falha simulada');
      await modelo.carregarMetas();
      expect(modelo.resumoCofrinho, 'Não foi possível carregar suas metas.');
      responderMetas = (_) async => respostaJsonTeste({'goals': 'invalido'});
      await modelo.carregarMetas();
      expect(modelo.resumoCofrinho, 'Não foi possível carregar suas metas.');
    });

    test('401 encerra a sessão e limpa o cabeçalho e o resumo', () async {
      responderMetas = (_) async => respostaJsonTeste({}, 401);
      await modelo.carregarMetas();
      expect(sessao.autenticada, isFalse);
      expect(modelo.inicial, isEmpty);
      expect(modelo.saudacao, 'Oi.');
      expect(
          modelo.resumoCofrinho, 'Entre novamente para consultar suas metas.');
    });

    test('sessão expirada não consulta a API', () async {
      agora = agora.add(const Duration(hours: 2));
      await modelo.carregarMetas();
      expect(consultas, 0);
      expect(
          modelo.resumoCofrinho, 'Entre novamente para consultar suas metas.');
      expect(modelo.inicial, isEmpty);
    });

    test('resposta atrasada da conta anterior não aparece para a nova conta',
        () async {
      final respostaAntiga = Completer<http.Response>();
      responderMetas = (_) => respostaAntiga.future;
      final carregamentoAntigo = modelo.carregarMetas();
      sessao.sair();
      expect(
          modelo.resumoCofrinho, 'Entre novamente para consultar suas metas.');
      conta = 2;
      nome = 'Bruno Santos';
      responderMetas = (_) async => respostaJsonTeste({
            'goals': [
              {...metaTeste(), 'saved_amount': '25.00'},
            ]
          });
      await sessao.entrar('bruno@example.com', 'senha-ficticia');
      await Future<void>.delayed(Duration.zero);
      expect(modelo.saudacao, 'Oi, Bruno.');
      expect(modelo.resumoCofrinho, '1 meta · R\$ 25,00 economizados');
      respostaAntiga.complete(respostaJsonTeste({
        'goals': [
          {...metaTeste(), 'saved_amount': '999.00'},
        ]
      }));
      await carregamentoAntigo;
      expect(modelo.resumoCofrinho, '1 meta · R\$ 25,00 economizados');
    });

    test('consulta antiga não sobrescreve uma atualização mais recente',
        () async {
      final respostaAntiga = Completer<http.Response>();
      responderMetas = (_) => respostaAntiga.future;
      final carregamentoAntigo = modelo.carregarMetas();
      responderMetas = (_) async => respostaJsonTeste({'goals': []});
      await modelo.carregarMetas();
      respostaAntiga.complete(respostaJsonTeste({
        'goals': [metaTeste()]
      }));
      await carregamentoAntigo;
      expect(modelo.resumoCofrinho, 'Você ainda não tem metas.');
    });
  });

  Future<GoRouter> montar(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1200, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final roteador = GoRouter(initialLocation: '/pageHome', routes: [
      GoRoute(
        name: 'PageHome',
        path: '/pageHome',
        builder: (_, __) => PageHomeWidget(sessao: sessao, api: api),
      ),
      GoRoute(
        name: 'PageCofrinho',
        path: '/cofrinho',
        builder: (_, __) => const Scaffold(body: Text('Cofrinho de teste')),
      ),
    ]);
    addTearDown(roteador.dispose);
    await tester.pumpWidget(MaterialApp.router(routerConfig: roteador));
    await tester.pumpAndSettle();
    return roteador;
  }

  testWidgets(
      'mostra os estados no mesmo Text e preserva indicadores e componentes',
      (tester) async {
    final resposta = Completer<http.Response>();
    responderMetas = (_) => resposta.future;
    await montar(tester);
    expect(find.text('Oi, Maria.'), findsOneWidget);
    expect(find.text('M'), findsOneWidget);
    expect(find.text('Carregando suas metas...'), findsOneWidget);
    expect(find.text('3 dias'), findsOneWidget);
    expect(find.text('120 XP'), findsOneWidget);
    expect(find.text('1 de 2 lições'), findsOneWidget);
    expect(find.byType(ButtonWidget), findsOneWidget);
    final resumo = find.text('Carregando suas metas...');
    final estilo = tester.widget<Text>(resumo).style;
    final totalTextos = find.byType(Text).evaluate().length;
    resposta.complete(respostaJsonTeste({
      'goals': [
        {...metaTeste(), 'saved_amount': '450.00'},
      ]
    }));
    await tester.pumpAndSettle();
    expect(find.text('1 meta · R\$ 450,00 economizados'), findsOneWidget);
    expect(
        tester
            .widget<Text>(find.text('1 meta · R\$ 450,00 economizados'))
            .style,
        estilo);
    expect(find.byType(Text).evaluate().length, totalTextos);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  for (final entrada in ['Meu cofrinho', 'Cofrinho']) {
    testWidgets(
        'retorno pelo acesso $entrada atualiza o resumo sem mudar o destino',
        (tester) async {
      responderMetas = (_) async => respostaJsonTeste({
            'goals': [
              {
                ...metaTeste(),
                'saved_amount': consultas == 1 ? '0.10' : '25.00'
              },
            ]
          });
      final roteador = await montar(tester);
      expect(consultas, 1);
      final acesso = find.text(entrada);
      await tester.ensureVisible(acesso);
      await tester.tap(acesso);
      await tester.pumpAndSettle();
      expect(find.text('Cofrinho de teste'), findsOneWidget);
      roteador.pop();
      await tester.pumpAndSettle();
      expect(consultas, 2);
      expect(find.text('1 meta · R\$ 25,00 economizados'), findsOneWidget);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox.shrink());
    });
  }

  for (final codigo in [200, 500]) {
    testWidgets('lista vazia ou erro HTTP $codigo usa o Text já existente',
        (tester) async {
      responderMetas = (_) async => respostaJsonTeste({'goals': []}, codigo);
      await montar(tester);
      expect(
          find.text(codigo == 200
              ? 'Você ainda não tem metas.'
              : 'Não foi possível carregar suas metas.'),
          findsOneWidget);
      expect(find.text('Meu cofrinho'), findsOneWidget);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox.shrink());
    });
  }

  testWidgets('resposta após fechar a Home não atualiza widget descartado',
      (tester) async {
    final resposta = Completer<http.Response>();
    responderMetas = (_) => resposta.future;
    await montar(tester);
    await tester.pumpWidget(const SizedBox.shrink());
    resposta.complete(respostaJsonTeste({
      'goals': [metaTeste()]
    }));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  for (final largura in [280.0, 320.0, 360.0]) {
    testWidgets(
        'cartão integrado isolado cabe em $largura sem alterar seus estilos',
        (tester) async {
      responderMetas = (_) async => respostaJsonTeste({
            'goals': [
              {...metaTeste(), 'saved_amount': '90071992547409.91'},
            ]
          });
      await montar(tester);
      // A Home completa tem overflows legados em outras seções nessas larguras.
      // Aqui verificamos o próprio cartão existente, sem substituir seus widgets.
      final cartao = tester.widget<InkWell>(find
          .ancestor(
              of: find.text('Meu cofrinho'), matching: find.byType(InkWell))
          .first);
      tester.view.physicalSize = Size(largura, 2400);
      await tester.pumpWidget(MaterialApp(
          home: Scaffold(
        body: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12), child: cartao),
      )));
      await tester.pumpAndSettle();
      expect(find.text('1 meta · R\$ 90.071.992.547.409,91 economizados'),
          findsOneWidget);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox.shrink());
    });
  }
}
