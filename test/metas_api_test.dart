import 'dart:async';
import 'dart:convert';
import 'package:finquest/backend/api_requests/autenticacao_api.dart';
import 'package:finquest/backend/api_requests/metas_api.dart';
import 'package:finquest/backend/sessao_autenticacao.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'apoio_autenticacao.dart';

Map<String, Object?> metaTeste(
        {List<Map<String, Object>> economias = const []}) =>
    {
      'id': 4,
      'title': 'Computador',
      'category': 'Tecnologia',
      'target_amount': '1000.00',
      'deadline_months': 6,
      'saved_amount': '0.00',
      'remaining_amount': '1000.00',
      'monthly_amount': '166.67',
      'progress_percent': 0,
      'completed': false,
      'savings': economias,
    };
void main() {
  Future<SessaoAutenticacao> autenticar() async {
    final sessao = SessaoAutenticacao(
        agora: () => instanteTeste,
        api: AutenticacaoApi(
            agora: () => instanteTeste,
            enderecoBase: Uri.parse('https://finquest.test'),
            cliente: MockClient((r) async => r.url.path == '/auth/login'
                ? respostaLoginTeste()
                : respostaJsonTeste({'user': usuarioTeste}))));
    addTearDown(sessao.dispose);
    await sessao.entrar('maria@example.com', 'senha1234');
    return sessao;
  }

  test('conversão monetária preserva centavos e rejeita valores inválidos', () {
    expect(valorDecimalBrasileiro('1.234,56'), '1234.56');
    expect(valorDecimalBrasileiro('0,1'), '0.10');
    expect(formatarDinheiro('1234.56'), 'R\$ 1.234,56');
    for (final valor in ['0', '-1', '1,001', '1e3', '10.000.000.000,00']) {
      expect(() => valorDecimalBrasileiro(valor), throwsA(isA<FalhaMetas>()));
    }
  });
  test(
      'cria, lista, detalha e economiza com Bearer apenas na API e sem redirecionamento',
      () async {
    final sessao = await autenticar();
    final chamadas = <http.Request>[];
    final cliente = MockClient((r) async {
      chamadas.add(r);
      expect(r.url.origin, 'https://finquest.test');
      expect(r.headers['Authorization'], 'Bearer ${tokenTeste()}');
      expect(r.followRedirects, false);
      if (r.method == 'GET' && r.url.path == '/goals') {
        return respostaJsonTeste({
          'goals': [metaTeste()]
        });
      }
      return respostaJsonTeste(
          {'goal': metaTeste()}, r.method == 'POST' ? 201 : 200);
    });
    final api = MetasApi(
        sessao: sessao,
        cliente: cliente,
        enderecoBase: Uri.parse('https://finquest.test'));
    expect(
        (await api.criar(' Computador ', 'Tecnologia', '1.000,00', 6)).id, 4);
    expect(jsonDecode(chamadas.first.body), {
      'title': 'Computador',
      'category': 'Tecnologia',
      'target_amount': '1000.00',
      'deadline_months': 6
    });
    expect((await api.listar()).single.id, 4);
    expect((await api.detalhar(4)).historico, isEmpty);
    await api.economizar(4, '0,10');
    expect(chamadas.last.url.path, '/goals/4/savings');
    expect(jsonDecode(chamadas.last.body), {'amount': '0.10'});
    expect(chamadas.length, 4);
  });
  test('novo usuário sem metas e histórico somente com dados reais', () async {
    final sessao = await autenticar();
    final api = MetasApi(
        sessao: sessao,
        enderecoBase: Uri.parse('https://finquest.test'),
        cliente: MockClient((r) async => respostaJsonTeste({'goals': []})));
    expect(await api.listar(), isEmpty);
    final meta = MetaRecebida.ler(metaTeste(economias: [
      {'id': 1, 'amount': '10.00', 'created_at': '2030-01-01 10:00:00'}
    ]));
    expect(meta.historico.single['amount'], '10.00');
  });
  test('sem sessão não envia requisição', () async {
    final sessao = SessaoAutenticacao();
    addTearDown(sessao.dispose);
    var chamadas = 0;
    final api = MetasApi(
        sessao: sessao,
        cliente: MockClient((r) async {
          chamadas++;
          return respostaJsonTeste({});
        }));
    await expectLater(api.listar(), throwsA(isA<FalhaAutenticacao>()));
    expect(chamadas, 0);
  });
  test('401 encerra a sessão existente', () async {
    final sessao = await autenticar();
    final api = MetasApi(
        sessao: sessao,
        cliente: MockClient((r) async => respostaJsonTeste({}, 401)));
    await expectLater(api.listar(), throwsA(isA<FalhaAutenticacao>()));
    expect(sessao.autenticada, false);
  });
  for (final codigo in [400, 404, 409, 500, 302]) {
    test('erro $codigo não retorna sucesso e não repete inclusão', () async {
      final sessao = await autenticar();
      var chamadas = 0;
      final api = MetasApi(
          sessao: sessao,
          cliente: MockClient((r) async {
            chamadas++;
            return respostaJsonTeste({'message': 'mensagem privada'}, codigo);
          }));
      await expectLater(api.economizar(4, '1,00'), throwsA(isA<FalhaMetas>()));
      expect(chamadas, 1);
    });
  }
  test('resposta tardia após saída não revela dados da conta anterior',
      () async {
    final sessao = await autenticar();
    final chegou = Completer<void>();
    final resposta = Completer<http.Response>();
    final api = MetasApi(
        sessao: sessao,
        cliente: MockClient((r) async {
          chegou.complete();
          return resposta.future;
        }));
    final operacao = api.detalhar(4);
    await chegou.future;
    sessao.sair();
    resposta.complete(respostaJsonTeste({'goal': metaTeste()}));
    await expectLater(operacao, throwsA(isA<FalhaAutenticacao>()));
  });
  test('respostas malformadas são rejeitadas', () {
    for (final alteracao in [
      <String, Object?>{'id': -1},
      {'target_amount': 12.5},
      {'progress_percent': 101},
      {
        'savings': [
          {'id': 1, 'amount': '1.00', 'created_at': 'inválida'}
        ]
      }
    ]) {
      expect(() => MetaRecebida.ler({...metaTeste(), ...alteracao}),
          throwsA(isA<FalhaMetas>()));
    }
  });
}
