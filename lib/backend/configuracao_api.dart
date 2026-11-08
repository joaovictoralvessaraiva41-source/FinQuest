import 'package:flutter/foundation.dart';

/// Sobrescreva com --dart-define=FINQUEST_API_URL=https://endereco-da-api.
/// Em dispositivo físico, localhost é o próprio aparelho. Rede local, HTTPS,
/// CORS e encaminhamento de portas exigem configuração separada autorizada.
class ConfiguracaoApi {
  static Uri get enderecoBase {
    const configurado = String.fromEnvironment('FINQUEST_API_URL');
    final padrao = !kIsWeb && defaultTargetPlatform == TargetPlatform.android
        ? 'http://10.0.2.2:3000'
        : 'http://localhost:3000';
    return validar(configurado.isEmpty ? padrao : configurado);
  }

  static Uri validar(String endereco) {
    final uri = Uri.tryParse(endereco);
    if (uri == null ||
        !['http', 'https'].contains(uri.scheme) ||
        uri.host.isEmpty ||
        uri.userInfo.isNotEmpty ||
        uri.hasQuery ||
        uri.hasFragment ||
        (uri.path.isNotEmpty && uri.path != '/')) {
      throw const FormatException('URL base da API inválida.');
    }
    return uri;
  }
}
