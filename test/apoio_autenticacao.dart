import 'dart:convert';

import 'package:http/http.dart' as http;

final instanteTeste = DateTime.utc(2030, 1, 1);
final usuarioTeste = <String, dynamic>{
  'id': 1,
  'full_name': 'Maria Silva',
  'email': 'maria@example.com',
};

// Token fictício determinístico, exclusivo dos testes; não é emitido pelo backend.
String tokenTeste({int conta = 1}) => conta.toRadixString(16).padLeft(64, '0');

http.Response respostaJsonTeste(Object corpo, [int codigo = 200]) =>
    http.Response(
      jsonEncode(corpo),
      codigo,
      headers: {'content-type': 'application/json; charset=utf-8'},
    );

http.Response respostaLoginTeste({String? token, DateTime? expiraEm}) =>
    respostaJsonTeste({
      'token': token ?? tokenTeste(),
      'user': usuarioTeste,
      'expires_at': (expiraEm ?? instanteTeste.add(const Duration(hours: 2)))
          .toUtc()
          .toIso8601String(),
    });
