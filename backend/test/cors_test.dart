import 'package:finquest_servidor/intermediarios/cors.dart';
import 'package:shelf/shelf.dart';
import 'package:test/test.dart';

void main() {
  const origem = 'http://localhost:59107';
  late Handler aplicacao;
  late int chamadas;
  late int codigoResposta;
  setUp(() {
    chamadas = 0;
    codigoResposta = 200;
    aplicacao = const Pipeline()
        .addMiddleware(corsDesenvolvimento('$origem, https://finquest.example'))
        .addHandler((_) {
          chamadas++;
          return Response(
            codigoResposta,
            headers: {'content-type': 'application/json'},
          );
        });
  });

  Future<Response> enviar(
    String metodo, {
    String? origemRequisicao = origem,
    String? metodoSolicitado,
    String? cabecalhosSolicitados,
  }) async => aplicacao(
    Request(
      metodo,
      Uri.parse('http://localhost:3000/goals/37'),
      headers: {
        if (origemRequisicao != null) 'origin': origemRequisicao,
        if (metodoSolicitado != null)
          'access-control-request-method': metodoSolicitado,
        if (cabecalhosSolicitados != null)
          'access-control-request-headers': cabecalhosSolicitados,
      },
    ),
  );

  for (final metodo in ['GET', 'POST', 'DELETE']) {
    test(
      'OPTIONS autoriza $metodo e os cabeçalhos existentes sem chamar o endpoint',
      () async {
        final resposta = await enviar(
          'OPTIONS',
          metodoSolicitado: metodo,
          cabecalhosSolicitados: 'Authorization, Content-Type',
        );
        expect(resposta.statusCode, 204);
        expect(await resposta.readAsString(), isEmpty);
        expect(resposta.headers['access-control-allow-origin'], origem);
        expect(resposta.headers['vary'], 'Origin');
        expect(
          resposta.headers['access-control-allow-methods'],
          'GET, POST, DELETE',
        );
        expect(
          resposta.headers['access-control-allow-headers'],
          'Authorization, Content-Type',
        );
        expect(chamadas, 0);
      },
    );
  }
  test('preflight DELETE aceita cabeçalhos sem distinguir maiúsculas e sem cabeçalhos opcionais', () async {
    expect(
      (await enviar(
        'OPTIONS',
        metodoSolicitado: 'DELETE',
        cabecalhosSolicitados: ' authorization , CONTENT-TYPE ',
      )).statusCode,
      204,
    );
    expect(
      (await enviar('OPTIONS', metodoSolicitado: 'DELETE')).statusCode,
      204,
    );
    expect(chamadas, 0);
  });
  for (final origemNegada in [
    'http://localhost:59108',
    'https://origem-nao-permitida.example',
    'null',
  ]) {
    test(
      'origem $origemNegada não pode realizar DELETE nem seu preflight',
      () async {
        for (final metodo in ['OPTIONS', 'DELETE']) {
          final resposta = await enviar(
            metodo,
            origemRequisicao: origemNegada,
            metodoSolicitado: 'DELETE',
          );
          expect(resposta.statusCode, 403);
          expect(
            resposta.headers.containsKey('access-control-allow-origin'),
            false,
          );
          expect(
            resposta.headers.containsKey('access-control-allow-methods'),
            false,
          );
        }
        expect(chamadas, 0);
      },
    );
  }
  test(
    'outros métodos e cabeçalhos continuam bloqueados no preflight',
    () async {
      for (final metodo in ['PUT', 'PATCH', null]) {
        final resposta = await enviar('OPTIONS', metodoSolicitado: metodo);
        expect(resposta.statusCode, 403);
        expect(
          resposta.headers.containsKey('access-control-allow-methods'),
          false,
        );
      }
      expect(
        (await enviar(
          'OPTIONS',
          metodoSolicitado: 'DELETE',
          cabecalhosSolicitados: 'Authorization, X-Cabecalho-Nao-Permitido',
        )).statusCode,
        403,
      );
      expect(chamadas, 0);
    },
  );
  for (final codigo in [200, 401, 404, 500]) {
    test(
      'resposta DELETE $codigo preserva cabeçalhos CORS para origem autorizada',
      () async {
        codigoResposta = codigo;
        final resposta = await enviar('DELETE');
        expect(resposta.statusCode, codigo);
        expect(resposta.headers['access-control-allow-origin'], origem);
        expect(resposta.headers['vary'], 'Origin');
        expect(resposta.headers['content-type'], 'application/json');
        expect(chamadas, 1);
      },
    );
  }
  test(
    'segunda origem explicitamente configurada é aceita sem curinga',
    () async {
      final resposta = await enviar(
        'OPTIONS',
        origemRequisicao: 'https://finquest.example',
        metodoSolicitado: 'DELETE',
      );
      expect(resposta.statusCode, 204);
      expect(
        resposta.headers['access-control-allow-origin'],
        'https://finquest.example',
      );
    },
  );
  test(
    'configuração vazia rejeita origem e curinga continua inválido',
    () async {
      final semOrigens = corsDesenvolvimento(null)((_) => Response.ok(''));
      final resposta = await semOrigens(
        Request(
          'OPTIONS',
          Uri.parse('http://localhost:3000/goals/37'),
          headers: {
            'origin': origem,
            'access-control-request-method': 'DELETE',
          },
        ),
      );
      expect(resposta.statusCode, 403);
      expect(() => corsDesenvolvimento('*'), throwsFormatException);
      expect(() => corsDesenvolvimento('$origem/'), throwsFormatException);
    },
  );
  test(
    'cliente sem Origin mantém o comportamento anterior, sem cabeçalhos CORS',
    () async {
      final resposta = await enviar('DELETE', origemRequisicao: null);
      expect(resposta.statusCode, 200);
      expect(
        resposta.headers.containsKey('access-control-allow-origin'),
        false,
      );
      expect(chamadas, 1);
    },
  );
}
