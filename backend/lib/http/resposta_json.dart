import 'dart:convert';

import 'package:shelf/shelf.dart';

/// Cria uma resposta HTTP em formato JSON.
Response respostaJson(
  int codigoHttp,
  Map<String, Object?> corpo, {
  Map<String, String> cabecalhos = const {},
}) => Response(
  codigoHttp,
  body: jsonEncode(corpo),
  headers: {
    'content-type': 'application/json; charset=utf-8',
    'cache-control': 'no-store',
    ...cabecalhos,
  },
);
