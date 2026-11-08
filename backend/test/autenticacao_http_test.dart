import 'dart:convert';
import 'dart:io';

import 'package:finquest_servidor/aplicacao.dart';
import 'package:finquest_servidor/servicos/servico_autenticacao.dart';
import 'package:finquest_servidor/servicos/servico_senha.dart';
import 'package:finquest_servidor/servicos/servico_token.dart';
import 'package:shelf/shelf_io.dart' as servidorHttp;
import 'package:test/test.dart';

import 'apoio/dubles_autenticacao.dart';

void main() {
  test('cadastro, autenticação e perfil por HTTP real com Argon2id e usuários isolados em memória', () async {
    final usuarios = UsuariosEmMemoria();
    final aplicacao = criarAplicacao(
      autenticacao: ServicoAutenticacao(
        usuarios,
        GeradorHashSenhaArgon2(),
        ServicoSessoes(),
      ),
      verificarConexao: () async {},
    );
    final servidor = await servidorHttp.serve(
      aplicacao,
      InternetAddress.loopbackIPv4,
      0,
    );
    final cliente = HttpClient();
    addTearDown(() async {
      cliente.close(force: true);
      await servidor.close(force: true);
    });

    Future<({int codigoHttp, Map<String, dynamic> corpo})> enviarRequisicao(
      String metodo,
      String caminho, {
      Map<String, Object>? corpo,
      String? tokenAcesso,
    }) async {
      final requisicao = await cliente.openUrl(
        metodo,
        Uri.parse('http://127.0.0.1:${servidor.port}$caminho'),
      );
      if (corpo != null) {
        requisicao.headers.contentType = ContentType.json;
        requisicao.write(jsonEncode(corpo));
      }
      if (tokenAcesso != null)
        requisicao.headers.set('authorization', 'Bearer $tokenAcesso');
      final resposta = await requisicao.close();
      return (
        codigoHttp: resposta.statusCode,
        corpo: jsonDecode(
          await utf8.decodeStream(resposta),
        ) as Map<String, dynamic>,
      );
    }

    final cadastrado = await enviarRequisicao(
      'POST',
      '/auth/register',
      corpo: {
        'full_name': 'Maria Silva',
        'email': 'maria@example.com',
        'password': 'SenhaDeExemplo123!',
      },
    );
    expect(cadastrado.codigoHttp, 201);
    expect(usuarios.registros[1]!.hashSenha, startsWith(r'$argon2id$'));
    expect(cadastrado.corpo['user'], {
      'id': 1,
      'full_name': 'Maria Silva',
      'email': 'maria@example.com',
    });
    final autenticado = await enviarRequisicao(
      'POST',
      '/auth/login',
      corpo: {'email': 'maria@example.com', 'password': 'SenhaDeExemplo123!'},
    );
    expect(autenticado.codigoHttp, 200);
    final perfil = await enviarRequisicao(
      'GET',
      '/auth/me',
      tokenAcesso: autenticado.corpo['token'] as String,
    );
    expect(perfil.codigoHttp, 200);
    expect(perfil.corpo, {'user': cadastrado.corpo['user']});
    expect((await enviarRequisicao('GET', '/health')).codigoHttp, 200);
  }, timeout: const Timeout(Duration(minutes: 3)));
}
