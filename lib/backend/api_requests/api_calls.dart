import 'dart:convert';
import 'package:flutter/foundation.dart';

import '/flutter_flow/flutter_flow_util.dart';
import 'api_manager.dart';

export 'api_manager.dart' show ApiCallResponse;

const _kPrivateApiFunctionName = 'ffPrivateApiCall';

class GetDolarQuoteCall {
  static Future<ApiCallResponse> call() async {
    return ApiManager.instance.makeApiCall(
      callName: 'GetDolarQuote',
      apiUrl: 'https://api.frankfurter.dev/v2/rate/usd/brl',
      callType: ApiCallType.GET,
      headers: {},
      params: {},
      returnBody: true,
      encodeBodyUtf8: false,
      decodeUtf8: false,
      cache: false,
      isStreamingApi: false,
      alwaysAllowBody: false,
    );
  }

  static double? cotacaoDolar(dynamic response) =>
      castToType<double>(getJsonField(
        response,
        r'''$.rate''',
      ));
  static String? dataCotacao(dynamic response) =>
      castToType<String>(getJsonField(
        response,
        r'''$.date''',
      ));
}

class GetEuroQuoteCall {
  static Future<ApiCallResponse> call() async {
    return ApiManager.instance.makeApiCall(
      callName: 'GetEuroQuote',
      apiUrl: 'https://api.frankfurter.dev/v2/rate/eur/brl',
      callType: ApiCallType.GET,
      headers: {},
      params: {},
      returnBody: true,
      encodeBodyUtf8: false,
      decodeUtf8: false,
      cache: false,
      isStreamingApi: false,
      alwaysAllowBody: false,
    );
  }

  static double? cotacaoEuro(dynamic response) =>
      castToType<double>(getJsonField(
        response,
        r'''$.rate''',
      ));
  static dynamic dataCotacaoEuro(dynamic response) => getJsonField(
        response,
        r'''$.date''',
      );
}

class GetFinancialNewsCall {
  static Future<ApiCallResponse> call() async {
    return ApiManager.instance.makeApiCall(
      callName: 'GetFinancialNews',
      apiUrl: 'https://gnews.io/api/v4/search',
      callType: ApiCallType.GET,
      headers: {},
      params: {
        'q':
            "\"finanças pessoais\" OR \"educação financeira\" OR \"orçamento doméstico\" OR \"dívidas pessoais\" OR \"poupança\"",
        'lang': "pt",
        'contry': "br",
        'max': 3,
        'sortyby': "publishedAt",
        'apikey': "3301c66296cc40c39088837c0bf36378",
      },
      returnBody: true,
      encodeBodyUtf8: false,
      decodeUtf8: false,
      cache: false,
      isStreamingApi: false,
      alwaysAllowBody: false,
    );
  }

  static String? tituloNoticia(dynamic response) =>
      castToType<String>(getJsonField(
        response,
        r'''$.articles[0].title''',
      ));
  static String? descricaoNoticia(dynamic response) =>
      castToType<String>(getJsonField(
        response,
        r'''$.articles[0].description''',
      ));
  static String? linkNoticia(dynamic response) =>
      castToType<String>(getJsonField(
        response,
        r'''$.articles[0].url''',
      ));
  static List<String>? dataNoticia(dynamic response) => (getJsonField(
        response,
        r'''$.articles[0].publishedAt''',
        true,
      ) as List?)
          ?.withoutNulls
          .map((x) => castToType<String>(x))
          .withoutNulls
          .toList();
  static String? fonteNoticia(dynamic response) =>
      castToType<String>(getJsonField(
        response,
        r'''$.articles[0].source.name''',
      ));
}

class ApiPagingParams {
  int nextPageNumber = 0;
  int numItems = 0;
  dynamic lastResponse;

  ApiPagingParams({
    required this.nextPageNumber,
    required this.numItems,
    required this.lastResponse,
  });

  @override
  String toString() =>
      'PagingParams(nextPageNumber: $nextPageNumber, numItems: $numItems, lastResponse: $lastResponse,)';
}

String _toEncodable(dynamic item) {
  return item;
}

String _serializeList(List? list) {
  list ??= <String>[];
  try {
    return json.encode(list, toEncodable: _toEncodable);
  } catch (_) {
    if (kDebugMode) {
      print("List serialization failed. Returning empty list.");
    }
    return '[]';
  }
}

String _serializeJson(dynamic jsonVar, [bool isList = false]) {
  jsonVar ??= (isList ? [] : {});
  try {
    return json.encode(jsonVar, toEncodable: _toEncodable);
  } catch (_) {
    if (kDebugMode) {
      print("Json serialization failed. Returning empty json.");
    }
    return isList ? '[]' : '{}';
  }
}
