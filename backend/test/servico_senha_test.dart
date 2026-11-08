import 'dart:async';

import 'package:finquest_servidor/servicos/servico_senha.dart';
import 'package:test/test.dart';

void main() {
  test(
    'geração e verificação permitem que o laço de eventos continue',
    () async {
      final servico = GeradorHashSenhaArgon2();
      var eventoProcessado = false;
      Timer.run(() => eventoProcessado = true);
      final hash = await servico.gerarHash('SenhaFicticiaResponsividade123!');
      expect(eventoProcessado, isTrue);

      eventoProcessado = false;
      Timer.run(() => eventoProcessado = true);
      expect(
        await servico.verificar('SenhaFicticiaResponsividade123!', hash),
        isTrue,
      );
      expect(eventoProcessado, isTrue);
    },
  );

  test(
    'mantém algoritmo, custo, sal e tamanho do hash da política atual',
    () async {
      final servico = GeradorHashSenhaArgon2();
      final hash = await servico.gerarHash('SenhaFicticiaPolitica123!');
      expect(
        hash,
        matches(
          r'^\$argon2id\$v=19\$m=19456,t=2,p=1\$[A-Za-z0-9+/]{22}\$[A-Za-z0-9+/]{43}$',
        ),
      );
      for (final alterado in [
        hash.replaceFirst('argon2id', 'argon2i'),
        hash.replaceFirst('v=19', 'v=16'),
        hash.replaceFirst('m=19456', 'm=65536'),
        hash.replaceFirst('t=2', 't=3'),
        hash.replaceFirst('p=1', 'p=2'),
        '${hash}A',
      ]) {
        expect(
          await servico.verificar('SenhaFicticiaPolitica123!', alterado),
          isFalse,
        );
      }
    },
  );

  test('Argon2id real gera valores de sal criptográfico diferentes, verifica a senha original e rejeita senhas incorretas', () async {
    final geradorHash = GeradorHashSenhaArgon2();
    const senha = 'SenhaDeExemplo123!';
    final primeiro = await geradorHash.gerarHash(senha);
    final segundo = await geradorHash.gerarHash(senha);
    expect(primeiro, startsWith(r'$argon2id$v=19$m=19456,t=2,p=1$'));
    expect(primeiro.length, lessThanOrEqualTo(255));
    expect(primeiro, isNot(contains(senha)));
    expect(primeiro, isNot(segundo));
    expect(await geradorHash.verificar(senha, primeiro), isTrue);
    expect(await geradorHash.verificar('senha-incorreta', primeiro), isFalse);
    expect(
      await geradorHash.verificar(senha, 'marcador-apenas-de-desenvolvimento'),
      isFalse,
    );
    expect(
      await geradorHash.verificar(
        senha,
        r'$argon2id$v=19$m=19456,t=2,p=1$invalido$invalido',
      ),
      isFalse,
    );
  }, timeout: const Timeout(Duration(minutes: 3)));
}
