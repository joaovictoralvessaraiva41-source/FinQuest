import 'dart:convert';

import 'package:finquest_servidor/servicos/servico_senha.dart';
import 'package:finquest_servidor/aplicacao.dart';
import 'package:finquest_servidor/servicos/servico_autenticacao.dart';
import 'package:finquest_servidor/servicos/servico_token.dart';
import 'package:shelf/shelf.dart';
import 'package:test/test.dart';

import 'apoio/dubles_autenticacao.dart';

// Vetores gerados pela implementação antiga com cryptography, antes da troca.
// Todas as senhas são fictícias; nenhum dado de conta existente foi consultado.
void main() {
  final exemplos = [
    (
      'SenhaFicticia123!',
      r'$argon2id$v=19$m=19456,t=2,p=1$lGHoz8Z1e1iFe1p3A4Olxg$+f8WFdLo4heDnMgvrK86GpBTiKLJib5y3okwM2q1XbM',
    ),
    (
      'Ação🔐 acadêmica 456!',
      r'$argon2id$v=19$m=19456,t=2,p=1$EssdKfPJjCDCAjP3P8bpZw$9KBZsOWBrjYVRPgjEdmrmo9z5UKmPLwNKy+8dyZ6iio',
    ),
    (
      ' senha fictícia com espaços ',
      r'$argon2id$v=19$m=19456,t=2,p=1$RTHADqrB73HmhvaL1Ngfzg$hsNISn3fTJQTnfLew2TzyitAfU03e6aM/Bup4i7Y9kw',
    ),
    (
      'á' * 512,
      r'$argon2id$v=19$m=19456,t=2,p=1$AMLjCtzinmVMWrD6cbZQAw$wbqJoTJBQV1P+H0nSA2Dh8ATdTnR86dzmsAZe4EMHyU',
    ),
  ];

  test(
    'login HTTP aceita conta com hash legado sem reescrever a senha',
    () async {
      final (senha, hashAntigo) = exemplos.first;
      final usuarios = UsuariosEmMemoria();
      final usuario = await usuarios.criar(
        nomeCompleto: 'Pessoa Fictícia',
        enderecoEmail: 'legado@example.com',
        hashSenha: hashAntigo,
      );
      final aplicacao = criarAplicacao(
        autenticacao: ServicoAutenticacao(
          usuarios,
          GeradorHashSenhaArgon2(),
          ServicoSessoes(),
        ),
        verificarConexao: () async {},
      );
      Future<Response> entrar(String tentativa) async => aplicacao(
        Request(
          'POST',
          Uri.parse('http://localhost/auth/login'),
          headers: {'content-type': 'application/json'},
          body: jsonEncode({
            'email': 'legado@example.com',
            'password': tentativa,
          }),
        ),
      );
      final resposta = await entrar(senha);
      expect(resposta.statusCode, 200);
      final corpo =
          jsonDecode(await resposta.readAsString()) as Map<String, dynamic>;
      expect((corpo['user'] as Map)['id'], usuario.identificador);
      expect(corpo['expires_at'], isA<String>());
      final perfil = await aplicacao(
        Request(
          'GET',
          Uri.parse('http://localhost/auth/me'),
          headers: {'authorization': 'Bearer ${corpo['token']}'},
        ),
      );
      expect(perfil.statusCode, 200);
      final recusado = await entrar('senha-incorreta');
      expect(recusado.statusCode, 401);
      expect(
        await recusado.readAsString(),
        '{"message":"E-mail ou senha inválidos"}',
      );
      expect(usuarios.registros[usuario.identificador]!.hashSenha, hashAntigo);
    },
  );

  for (var i = 0; i < exemplos.length; i++) {
    test('verifica hash legado fictício $i sem migrar a conta', () async {
      final (senha, hashAntigo) = exemplos[i];
      final servico = GeradorHashSenhaArgon2();
      expect(await servico.verificar(senha, hashAntigo), isTrue);
      expect(await servico.verificar('senha-incorreta', hashAntigo), isFalse);
      expect(hashAntigo.length, lessThanOrEqualTo(255));
    });
  }
}
