import 'dart:convert';

import 'package:finquest_servidor/rotas/rotas_integridade.dart';
import 'package:shelf/shelf.dart';
import 'package:test/test.dart';

void main() {
  test(
    'rota /health verifica o MySQL e retorna exatamente o contrato de sucesso',
    () async {
      var verificacoes = 0;
      final roteador = rotasIntegridade(() async {
        verificacoes++;
      });
      final resposta = await roteador(
        Request('GET', Uri.parse('http://localhost/health')),
      );
      expect(verificacoes, 1);
      expect(resposta.statusCode, 200);
      expect(
        resposta.headers['content-type'],
        'application/json; charset=utf-8',
      );
      expect(jsonDecode(await resposta.readAsString()), {
        'status': 'ok',
        'message': 'API FinQuest funcionando!',
        'database': 'connected',
      });
    },
  );

  test('falhas no banco retornam 503 sem expor detalhes da exceção', () async {
    final roteador = rotasIntegridade(() async {
      throw StateError('detalhes sensíveis da conexão');
    });
    final resposta = await roteador(
      Request('GET', Uri.parse('http://localhost/health')),
    );
    expect(resposta.statusCode, 503);
    expect(jsonDecode(await resposta.readAsString()), {
      'status': 'error',
      'message': 'Banco de dados indisponível',
      'database': 'disconnected',
    });
  });

  test('rotas não implementadas não acessam o MySQL', () async {
    final roteador = rotasIntegridade(() async {
      fail('Acesso inesperado ao banco de dados');
    });
    final resposta = await roteador(
      Request('GET', Uri.parse('http://localhost/users')),
    );
    expect(resposta.statusCode, 404);
  });
}
