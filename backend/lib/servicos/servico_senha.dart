import 'dart:isolate';

import 'package:serverpod_argon2/serverpod_argon2.dart';

abstract interface class GeradorHashSenha {
  Future<String> gerarHash(String senha);
  Future<bool> verificar(String senha, String codificado);
}

/// Mantém Argon2id v19, 19 MiB, duas iterações, uma via e sal de 16 bytes.
/// O cálculo permanece em outro isolate para não bloquear as requisições HTTP.
class GeradorHashSenhaArgon2 implements GeradorHashSenha {
  // Restringe a verificação ao formato e aos parâmetros gerados pelo FinQuest.
  static final _formato = RegExp(
    r'^\$argon2id\$v=19\$m=19456,t=2,p=1\$[A-Za-z0-9+/]{22}\$[A-Za-z0-9+/]{43}$',
  );

  @override
  Future<String> gerarHash(String senha) => Isolate.run(() async {
    final argon2 = await Argon2.load();
    return argon2.hash(senha, parameters: Argon2Parameters.owasp);
  });

  @override
  Future<bool> verificar(String senha, String codificado) async {
    if (!_formato.hasMatch(codificado)) return false;
    return Isolate.run(() async {
      final argon2 = await Argon2.load();
      try {
        return argon2.verify(senha, codificado);
      } on FormatException {
        return false;
      }
    });
  }
}
