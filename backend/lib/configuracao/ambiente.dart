import 'dart:io';

import 'package:dotenv/dotenv.dart';

/// Variáveis do processo têm prioridade sobre .env, permitindo alterar PORT temporariamente.
Map<String, String> carregarAmbiente() {
  final variaveisArquivo = DotEnv(quiet: true)..load();
  return {
    for (final chave in [
      'DB_HOST',
      'DB_PORT',
      'DB_USER',
      'DB_PASSWORD',
      'DB_NAME',
      'PORT',
      'CORS_ALLOWED_ORIGINS',
    ])
      if (variaveisArquivo[chave] != null) chave: variaveisArquivo[chave]!,
    ...Platform.environment,
  };
}

int lerPorta(Map<String, String> ambiente, String chave, int valorPadrao) {
  final porta = int.tryParse(ambiente[chave] ?? '$valorPadrao');
  if (porta == null || porta < 1 || porta > 65535) {
    throw FormatException(
      'Valor inválido para $chave; informe uma porta de 1 a 65535.',
    );
  }
  return porta;
}
