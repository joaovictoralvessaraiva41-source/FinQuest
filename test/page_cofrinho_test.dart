import 'dart:async';
import 'dart:convert';
import 'package:finquest/backend/api_requests/autenticacao_api.dart';
import 'package:finquest/backend/api_requests/metas_api.dart';
import 'package:finquest/backend/sessao_autenticacao.dart';
import 'package:finquest/components/goal_card_widget.dart';
import 'package:finquest/components/activity_item_widget.dart';
import 'package:finquest/components/confirmar_exclusao_meta_dialog.dart';
import 'package:finquest/pages/page_criar_meta/page_criar_meta_widget.dart';
import 'package:finquest/pages/page_cofrinho/page_cofrinho_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'apoio_autenticacao.dart';
import 'metas_api_test.dart' show metaTeste;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late SessaoAutenticacao sessao;
  late int conta;

  setUp(() async {
    conta = 1;
    sessao = SessaoAutenticacao(
        agora: () => instanteTeste,
        api: AutenticacaoApi(
            agora: () => instanteTeste,
            enderecoBase: Uri.parse('https://finquest.test'),
            cliente: MockClient((r) async {
              final usuario = {...usuarioTeste, 'id': conta};
              return r.url.path == '/auth/login'
                  ? respostaJsonTeste({
                      'user': usuario,
                      'token': tokenTeste(conta: conta),
                      'expires_at': instanteTeste
                          .add(const Duration(hours: 2))
                          .toIso8601String()
                    })
                  : respostaJsonTeste({'user': usuario});
            })));
    await sessao.entrar('maria@example.com', 'senha1234');
    addTearDown(sessao.dispose);
  });

  MetasApi criarApi(Future<http.Response> Function(http.Request) responder,
          {Future<http.Response> Function(http.Request)? recentes,
          Future<http.Response> Function(http.Request)? excluir}) =>
      MetasApi(
          sessao: sessao,
          enderecoBase: Uri.parse('https://finquest.test'),
          cliente: MockClient((r) async {
            if (r.url.path == '/savings/recent') {
              return recentes == null
                  ? respostaJsonTeste({'savings': []})
                  : await recentes(r);
            }
            if (r.method == 'DELETE') {
              expect(r.headers['Authorization'],
                  'Bearer ${tokenTeste(conta: conta)}');
              expect(r.followRedirects, false);
              return excluir == null ? respostaJsonTeste({}) : await excluir(r);
            }
            expect(r.url.path, '/goals');
            expect(r.method, 'GET');
            expect(r.headers['Authorization'],
                'Bearer ${tokenTeste(conta: conta)}');
            return responder(r);
          }));

  test('lista vazia é um resultado válido com total zero', () async {
    final controle = ControleCofrinho(
        sessao: sessao,
        api: criarApi((_) async => respostaJsonTeste({'goals': []})));
    addTearDown(controle.dispose);
    await controle.carregar();
    expect(controle.metas, isEmpty);
    expect(controle.quantidade, '0 metas');
    expect(controle.totalEconomizado, 'R\$ 0,00');
    expect(controle.carregou, true);
    expect(controle.erro, isNull);
  });
  test('uma meta conserva valores, categoria e progresso da API', () async {
    final controle = ControleCofrinho(
        sessao: sessao,
        api: criarApi((_) async => respostaJsonTeste({
              'goals': [
                {
                  ...metaTeste(),
                  'saved_amount': '123.45',
                  'progress_percent': 12.34
                }
              ]
            })));
    addTearDown(controle.dispose);
    await controle.carregar();
    expect(controle.quantidade, '1 meta');
    expect(controle.totalEconomizado, 'R\$ 123,45');
    expect(controle.metas.single.categoria, 'Tecnologia');
    expect(controle.metas.single.progresso, 12.34);
  });
  test('múltiplas metas somam centavos sem arredondamento binário', () async {
    final controle = ControleCofrinho(
        sessao: sessao,
        api: criarApi((_) async => respostaJsonTeste({
              'goals': [
                {...metaTeste(), 'id': 11, 'saved_amount': '0.10'},
                {...metaTeste(), 'id': 12, 'saved_amount': '0.20'},
                {...metaTeste(), 'id': 13, 'saved_amount': '1000.00'}
              ]
            })));
    addTearDown(controle.dispose);
    await controle.carregar();
    expect(controle.metas.length, 3);
    expect(controle.totalEconomizado, 'R\$ 1.000,30');
  });
  test('chamadas simultâneas compartilham o carregamento e retorno atualiza',
      () async {
    var chamadas = 0;
    final resposta = Completer<http.Response>();
    final controle = ControleCofrinho(
        sessao: sessao,
        api: criarApi((_) async {
          chamadas++;
          return chamadas == 1
              ? await resposta.future
              : respostaJsonTeste({
                  'goals': [metaTeste()]
                });
        }));
    addTearDown(controle.dispose);
    final primeira = controle.carregar();
    final segunda = controle.carregar();
    expect(identical(primeira, segunda), true);
    resposta.complete(respostaJsonTeste({'goals': []}));
    await Future.wait([primeira, segunda]);
    expect(chamadas, 1);
    await controle.carregar(atualizar: true);
    expect(chamadas, 2);
    expect(controle.metas.single.id, 4);
  });
  for (final codigo in [401, 500]) {
    test('erro HTTP $codigo não se apresenta como lista vazia bem-sucedida',
        () async {
      final controle = ControleCofrinho(
          sessao: sessao,
          api: criarApi((_) async => respostaJsonTeste({}, codigo)));
      addTearDown(controle.dispose);
      await controle.carregar();
      expect(controle.metas, isEmpty);
      expect(controle.erro, isNotNull);
      expect(controle.carregou, false);
      expect(controle.totalEconomizado, '—');
    });
  }
  test('falha de rede e resposta inválida limpam dados sem inventar metas',
      () async {
    var chamadas = 0;
    final controle = ControleCofrinho(
        sessao: sessao,
        api: criarApi((_) async {
          chamadas++;
          if (chamadas == 1) {
            return respostaJsonTeste({
              'goals': [metaTeste()]
            });
          }
          if (chamadas == 2) throw http.ClientException('informação privada');
          return respostaJsonTeste({
            'goals': [
              {'id': 1}
            ]
          });
        }));
    addTearDown(controle.dispose);
    await controle.carregar();
    await controle.carregar(atualizar: true);
    expect(controle.erro, isNot(contains('privada')));
    expect(controle.metas, isEmpty);
    await controle.carregar(atualizar: true);
    expect(controle.erro, isNotNull);
    expect(controle.carregou, false);
  });
  test(
      'logout e troca de conta descartam resposta antiga e recarregam a nova conta',
      () async {
    final antiga = Completer<http.Response>();
    final chegou = Completer<void>();
    var chamadas = 0;
    final controle = ControleCofrinho(
        sessao: sessao,
        api: criarApi((_) async {
          chamadas++;
          if (chamadas == 1) {
            chegou.complete();
            return antiga.future;
          }
          return respostaJsonTeste({
            'goals': [
              {...metaTeste(), 'id': 22, 'title': 'Meta da segunda conta'}
            ]
          });
        }));
    addTearDown(controle.dispose);
    final primeira = controle.carregar();
    await chegou.future;
    sessao.sair();
    expect(controle.metas, isEmpty);
    expect(controle.totalEconomizado, '—');
    conta = 2;
    await sessao.entrar('outra@example.com', 'senha1234');
    await controle.carregar();
    antiga.complete(respostaJsonTeste({
      'goals': [metaTeste()]
    }));
    await primeira;
    expect(controle.metas.single.id, 22);
    expect(chamadas, 2);
  });

  // Substitui apenas o carregamento de fontes nos testes; não faz downloads.
  Future<void> prepararFontes() async {
    final mensageiro =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    final fontes = [
      for (final familia in ['Inter', 'InterTight'])
        for (final peso in ['Regular', 'Medium', 'SemiBold', 'Bold', 'Black'])
          '$familia-$peso.ttf'
    ];
    mensageiro.setMockMessageHandler('flutter/assets', (mensagem) async {
      final chave = utf8.decode(mensagem!.buffer.asUint8List());
      if (chave == 'AssetManifest.bin') {
        return const StandardMessageCodec().encodeMessage({
          for (final fonte in fontes)
            fonte: [
              {'asset': fonte}
            ]
        });
      }
      if (chave.endsWith('.ttf')) return ByteData(0);
      return null;
    });
    addTearDown(() => mensageiro.setMockMessageHandler('flutter/assets', null));
  }

  Future<GoRouter> montar(WidgetTester tester, MetasApi api,
      {void Function(String)? abriu}) async {
    await prepararFontes();
    tester.view.physicalSize = const Size(1200, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final roteador = GoRouter(initialLocation: '/cofrinho', routes: [
      GoRoute(
          path: '/cofrinho',
          builder: (_, __) => PageCofrinhoWidget(api: api, sessao: sessao)),
      GoRoute(
          path: '/detalhes',
          name: 'PageDetalhesMeta',
          builder: (_, estado) {
            abriu?.call(estado.uri.queryParameters['metaId']!);
            return const Scaffold(body: Text('Detalhes isolados'));
          }),
      GoRoute(
          path: '/criar',
          name: 'PageCriarMeta',
          builder: (_, __) => const Scaffold(body: Text('Criação isolada'))),
    ]);
    addTearDown(roteador.dispose);
    await tester.pumpWidget(MaterialApp.router(routerConfig: roteador));
    await tester.pumpAndSettle();
    return roteador;
  }

  testWidgets(
      'lista dinâmica mostra mais de dois cartões com dados e estilos existentes',
      (tester) async {
    final api = criarApi((_) async => respostaJsonTeste({
          'goals': [
            for (var id = 1; id <= 3; id++)
              {
                ...metaTeste(),
                'id': id,
                'title': 'Objetivo $id',
                'saved_amount': '250.00',
                'progress_percent': 25
              }
          ]
        }));
    await montar(tester, api);
    expect(find.byType(GoalCardWidget), findsNWidgets(3));
    final cartao =
        tester.widget<GoalCardWidget>(find.byType(GoalCardWidget).first);
    expect(cartao.metaId, '1');
    expect(cartao.saved, 'R\$ 250,00');
    expect(cartao.target, 'de R\$ 1.000,00');
    expect(cartao.progressVal, .25);
    expect(cartao.progressTxt, '25,00%');
    expect(cartao.title, contains('Tecnologia'));
    expect(cartao.iconBg, const Color(0xFFDDD8F4));
    expect(find.text('R\$ 750,00'), findsOneWidget);
    await tester.pumpWidget(const SizedBox.shrink());
  });
  testWidgets(
      'lista vazia preserva criar meta e não apresenta cartões fictícios',
      (tester) async {
    await montar(
        tester, criarApi((_) async => respostaJsonTeste({'goals': []})));
    expect(find.byType(GoalCardWidget), findsNothing);
    expect(find.text('Você ainda não tem metas. Crie sua primeira meta!'),
        findsOneWidget);
    expect(find.text('R\$ 0,00'), findsOneWidget);
    expect(find.text('Criar nova meta'), findsOneWidget);
    await tester.pumpWidget(const SizedBox.shrink());
  });
  testWidgets(
      'cartão abre ID real e retorno dos detalhes e da criação atualiza uma vez',
      (tester) async {
    var chamadas = 0;
    String? idAberto;
    final api = criarApi((_) async {
      chamadas++;
      return respostaJsonTeste({
        'goals': [
          {
            ...metaTeste(),
            'id': 37,
            'saved_amount': chamadas == 1 ? '0.00' : '10.00'
          }
        ]
      });
    });
    final roteador = await montar(tester, api, abriu: (id) => idAberto = id);
    await tester.tap(find.byType(GoalCardWidget));
    await tester.pumpAndSettle();
    expect(idAberto, '37');
    roteador.pop();
    await tester.pumpAndSettle();
    expect(chamadas, 2);
    expect(tester.widget<GoalCardWidget>(find.byType(GoalCardWidget)).saved,
        'R\$ 10,00');
    await tester.ensureVisible(find.text('Criar nova meta'));
    await tester.tap(find.text('Criar nova meta'));
    await tester.pumpAndSettle();
    expect(find.text('Criação isolada'), findsOneWidget);
    roteador.pop();
    await tester.pumpAndSettle();
    expect(chamadas, 3);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  test(
      'economias vazias, falha e dados inválidos são distinguidos sem inventar valores',
      () async {
    var chamadas = 0;
    final controle = ControleCofrinho(
        sessao: sessao,
        api: criarApi((_) async => respostaJsonTeste({'goals': []}),
            recentes: (_) async {
          chamadas++;
          if (chamadas == 1) return respostaJsonTeste({'savings': []});
          if (chamadas == 2) throw http.ClientException('informação privada');
          return respostaJsonTeste({
            'savings': [
              {'id': 1}
            ]
          });
        }));
    addTearDown(controle.dispose);
    await controle.carregar();
    expect(controle.economiasCarregadas, true);
    expect(controle.economias, isEmpty);
    expect(controle.erroEconomias, isNull);
    await controle.carregar(atualizar: true);
    expect(controle.economiasCarregadas, false);
    expect(controle.erroEconomias, isNot(contains('privada')));
    await controle.carregar(atualizar: true);
    expect(controle.economias, isEmpty);
    expect(controle.erroEconomias, isNotNull);
  });
  test('economia recebida depois do logout é descartada', () async {
    final resposta = Completer<http.Response>();
    final chegou = Completer<void>();
    final controle = ControleCofrinho(
        sessao: sessao,
        api: criarApi((_) async => respostaJsonTeste({'goals': []}),
            recentes: (_) async {
          chegou.complete();
          return resposta.future;
        }));
    addTearDown(controle.dispose);
    final consulta = controle.carregar();
    await chegou.future;
    sessao.sair();
    resposta.complete(respostaJsonTeste({
      'savings': [
        {
          'id': 10,
          'goal_id': 4,
          'goal_title': 'Meta anterior',
          'amount': '10.00',
          'created_at': '2030-01-01 10:00:00'
        }
      ]
    }));
    await consulta;
    expect(controle.economias, isEmpty);
    expect(controle.economiasCarregadas, false);
  });

  for (final largura in [280.0, 320.0, 360.0]) {
    testWidgets(
        'nomes longos, valores máximos e lixeira sem overflow em $largura',
        (tester) async {
      final api = criarApi(
          (_) async => respostaJsonTeste({
                'goals': [
                  {
                    ...metaTeste(),
                    'title':
                        'Um objetivo financeiro com um nome muito longo para uma tela estreita',
                    'saved_amount': '9999999999.99',
                    'target_amount': '9999999999.99',
                    'progress_percent': 99.99
                  }
                ]
              }),
          recentes: (_) async => respostaJsonTeste({
                'savings': [
                  {
                    'id': 10,
                    'goal_id': 4,
                    'goal_title':
                        'Título longo de economia registrada para verificar o cartão',
                    'amount': '9999999999.99',
                    'created_at': '2030-01-01 10:00:00'
                  }
                ]
              }));
      await montar(tester, api);
      tester.view.physicalSize = Size(largura, 2400);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.byType(GoalCardWidget), findsOneWidget);
      expect(find.byType(ActivityItemWidget), findsOneWidget);
      final atividade =
          tester.widget<ActivityItemWidget>(find.byType(ActivityItemWidget));
      expect(atividade.value, '+ R\$ 9.999.999.999,99');
      expect(atividade.data, '01/01/2030 10:00');
      await tester.pumpWidget(const SizedBox.shrink());
    });
  }
  testWidgets('cancelar exclusão não envia DELETE nem abre detalhes',
      (tester) async {
    var exclusoes = 0;
    String? abriu;
    await montar(
        tester,
        criarApi(
            (_) async => respostaJsonTeste({
                  'goals': [metaTeste()]
                }), excluir: (_) async {
          exclusoes++;
          return respostaJsonTeste({});
        }),
        abriu: (id) => abriu = id);
    await tester.tap(find.byTooltip('Excluir meta'));
    await tester.pumpAndSettle();
    expect(find.textContaining('excluídos permanentemente'), findsOneWidget);
    await tester.tap(find.text('Cancelar'));
    await tester.pumpAndSettle();
    expect(exclusoes, 0);
    expect(abriu, isNull);
    expect(find.byType(GoalCardWidget), findsOneWidget);
    await tester.pumpWidget(const SizedBox.shrink());
  });
  testWidgets('confirmação exclui uma vez e atualiza metas, total e economias',
      (tester) async {
    var excluida = false;
    var exclusoes = 0;
    var consultas = 0;
    var consultasEconomias = 0;
    final concluir = Completer<http.Response>();
    await montar(
        tester,
        criarApi((_) async {
          consultas++;
          return respostaJsonTeste({
            'goals': excluida ? [] : [metaTeste()]
          });
        }, recentes: (_) async {
          consultasEconomias++;
          return respostaJsonTeste({
            'savings': excluida
                ? []
                : [
                    {
                      'id': 10,
                      'goal_id': 4,
                      'goal_title': 'Computador',
                      'amount': '10.00',
                      'created_at': '2030-01-01 10:00:00'
                    }
                  ]
          });
        }, excluir: (requisicao) async {
          expect(requisicao.url.path, '/goals/4');
          exclusoes++;
          return concluir.future;
        }));
    await tester.tap(find.byTooltip('Excluir meta'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Excluir'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Excluindo…'), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(tester.widget<OutlinedButton>(find.byType(OutlinedButton)).onPressed,
        isNull);
    expect(find.byType(GoalCardWidget), findsOneWidget);
    final botao = tester.widget<IconButton>(find.byWidgetPredicate(
        (widget) => widget is IconButton && widget.tooltip == 'Excluir meta'));
    expect(botao.onPressed, isNull);
    expect(exclusoes, 1);
    excluida = true;
    concluir.complete(respostaJsonTeste({'message': 'Meta excluída.'}));
    await tester.pumpAndSettle();
    expect(find.byType(GoalCardWidget), findsNothing);
    expect(find.byType(ActivityItemWidget), findsNothing);
    expect(find.text('R\$ 0,00'), findsOneWidget);
    expect(consultas, 2);
    expect(consultasEconomias, 2);
    await tester.pumpWidget(const SizedBox.shrink());
  });
  testWidgets('falha de rede ao excluir mantém cartão e informa o erro',
      (tester) async {
    var exclusoes = 0;
    await montar(
        tester,
        criarApi(
            (_) async => respostaJsonTeste({
                  'goals': [metaTeste()]
                }), excluir: (_) async {
          exclusoes++;
          throw http.ClientException('detalhe privado');
        }));
    await tester.tap(find.byTooltip('Excluir meta'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Excluir'));
    await tester.pumpAndSettle();
    expect(exclusoes, 1);
    expect(find.byType(GoalCardWidget), findsOneWidget);
    expect(find.byType(SnackBar), findsOneWidget);
    expect(find.textContaining('detalhe privado'), findsNothing);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('diálogo customizado preserva aviso e cabe em tela estreita',
      (tester) async {
    await prepararFontes();
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(MaterialApp(
        home: Scaffold(
            body: ConfirmarExclusaoMetaDialog(
      tituloMeta:
          'Uma meta com um título muito longo para validar a quebra do texto',
      confirmar: () async => true,
    ))));
    await tester.pumpAndSettle();
    expect(find.text('Excluir meta?'), findsOneWidget);
    expect(find.text('Essa ação não poderá ser desfeita.'), findsOneWidget);
    expect(find.byType(AlertDialog), findsNothing);
    expect(tester.widget<Dialog>(find.byType(Dialog)).backgroundColor,
        Colors.white);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets(
      'CriarMeta remove brilho e respingos locais, mantém foco e rolagem',
      (tester) async {
    await prepararFontes();
    tester.view.physicalSize = const Size(1200, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(const MaterialApp(home: PageCriarMetaWidget()));
    await tester.pumpAndSettle();
    final campo = tester.widget<TextField>(find.byType(TextField).first);
    final contextoCampo = tester.element(find.byType(TextFormField).first);
    expect(Theme.of(contextoCampo).splashFactory, NoSplash.splashFactory);
    expect(
        ScrollConfiguration.of(contextoCampo).buildOverscrollIndicator(
            contextoCampo,
            const SizedBox(),
            const ScrollableDetails(direction: AxisDirection.down)),
        isA<SizedBox>());
    campo.focusNode!.requestFocus();
    await tester.pumpAndSettle();
    expect(campo.focusNode!.hasFocus, true);
    await tester.tap(find.text('Criar meta'));
    await tester.pumpAndSettle();
    expect(campo.focusNode!.hasFocus, false);
    campo.focusNode!.requestFocus();
    await tester.pumpAndSettle();
    final rolavel = find
        .descendant(
            of: find.byType(SingleChildScrollView),
            matching: find.byType(Scrollable))
        .first;
    final estado = tester.state<ScrollableState>(rolavel);
    final antes = estado.position.pixels;
    await tester.drag(
        find.byType(SingleChildScrollView), const Offset(0, -250));
    await tester.pumpAndSettle();
    expect(estado.position.pixels, greaterThan(antes));
    expect(campo.focusNode!.hasFocus, false);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox.shrink());
  });
}
