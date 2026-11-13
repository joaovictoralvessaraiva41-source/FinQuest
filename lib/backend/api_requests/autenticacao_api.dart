import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../configuracao_api.dart';
import 'api_manager.dart';

class _ClienteSemRedirecionamento extends http.BaseClient {
  _ClienteSemRedirecionamento(this._cliente);

  final http.Client _cliente;

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) {
    request.followRedirects = false;
    return _cliente.send(request);
  }

  @override
  void close() => _cliente.close();
}

class FalhaAutenticacao implements Exception {
  const FalhaAutenticacao(this.mensagem,
      {this.codigoHttp, this.contaCriada = false});

  final String mensagem;
  final int? codigoHttp;
  final bool contaCriada;
}

class UsuarioAutenticado {
  const UsuarioAutenticado(this.id, this.nomeCompleto, this.email);

  final int id;
  final String nomeCompleto;
  final String email;

  static UsuarioAutenticado ler(dynamic valor) {
    if (valor is! Map ||
        valor['id'] is! int ||
        (valor['id'] as int) <= 0 ||
        valor['full_name'] is! String ||
        (valor['full_name'] as String).trim().isEmpty ||
        valor['email'] is! String ||
        (valor['email'] as String).trim().isEmpty) {
      throw const FalhaAutenticacao('Resposta de autenticação inválida.');
    }
    return UsuarioAutenticado(valor['id'] as int, valor['full_name'] as String,
        valor['email'] as String);
  }
}

class AutenticacaoValidada {
  const AutenticacaoValidada(this.token, this.usuario, this.expiraEm);

  final String token;
  final UsuarioAutenticado usuario;
  final DateTime expiraEm;
}

class AutenticacaoApi {
  AutenticacaoApi(
      {Uri? enderecoBase,
      http.Client? cliente,
      this.prazo = const Duration(seconds: 15),
      DateTime Function()? agora})
      : _enderecoBase = enderecoBase,
        _cliente = cliente,
        _agora = agora ?? DateTime.now;

  final Uri? _enderecoBase;
  final http.Client? _cliente;
  final DateTime Function() _agora;
  final Duration prazo;

  Future<Map<String, dynamic>> _requisitar(String caminho,
      {Map<String, String>? corpo, String? token}) async {
    http.Client? clienteDaChamada;
    try {
      final base = ConfiguracaoApi.validar(
          (_enderecoBase ?? ConfiguracaoApi.enderecoBase).toString());
      final cabecalhos = <String, dynamic>{'Accept': 'application/json'};
      if (token != null) cabecalhos['Authorization'] = 'Bearer $token';
      // Cabeçalhos por chamada: nunca preencher o token global do ApiManager.
      final cliente =
          _ClienteSemRedirecionamento(_cliente ?? ApiManager.getClient());
      clienteDaChamada = _cliente == null ? cliente : null;
      final resposta = await ApiManager.instance
          .makeApiCall(
            callName: 'FinQuest$caminho',
            apiUrl: base.resolve(caminho).toString(),
            callType: corpo == null ? ApiCallType.GET : ApiCallType.POST,
            headers: cabecalhos,
            body: corpo == null ? null : jsonEncode(corpo),
            bodyType: corpo == null ? BodyType.NONE : BodyType.JSON,
            encodeBodyUtf8: true,
            decodeUtf8: true,
            cache: false,
            client: cliente,
          )
          .timeout(prazo);
      final esperado = caminho == '/auth/register' ? 201 : 200;
      if (resposta.statusCode != esperado) {
        final mensagem = switch (resposta.statusCode) {
          400 => 'Confira os dados informados.',
          409 => 'E-mail já cadastrado.',
          401 => caminho == '/auth/login'
              ? 'E-mail ou senha inválidos.'
              : 'Sessão expirada ou inválida. Entre novamente.',
          403 => 'Acesso à API não permitido nesta origem.',
          -1 =>
            'Não foi possível conectar. Verifique sua conexão e tente novamente.',
          >= 500 => 'Servidor indisponível. Tente novamente mais tarde.',
          _ => 'Não foi possível concluir a autenticação.',
        };
        throw FalhaAutenticacao(mensagem, codigoHttp: resposta.statusCode);
      }
      if (resposta.jsonBody is! Map<String, dynamic>) {
        throw FalhaAutenticacao('Resposta de autenticação inválida.',
            contaCriada: caminho == '/auth/register');
      }
      return resposta.jsonBody as Map<String, dynamic>;
    } on FalhaAutenticacao {
      rethrow;
    } on TimeoutException {
      throw const FalhaAutenticacao(
          'O servidor demorou a responder. Tente novamente mais tarde.');
    } on FormatException {
      throw const FalhaAutenticacao('Confira a configuração da URL da API.');
    } catch (_) {
      throw const FalhaAutenticacao(
          'Não foi possível concluir a autenticação.');
    } finally {
      clienteDaChamada?.close();
    }
  }

  Future<AutenticacaoValidada> cadastrar(
      String nome, String email, String senha) async {
    final resposta = await _requisitar('/auth/register', corpo: {
      'full_name': nome.trim(),
      'email': email.trim().toLowerCase(),
      'password': senha,
    });
    try {
      UsuarioAutenticado.ler(resposta['user']);
      return await entrar(email, senha);
    } on FalhaAutenticacao {
      throw const FalhaAutenticacao(
          'Conta criada. Não foi possível entrar automaticamente. Faça login normalmente.',
          contaCriada: true);
    }
  }

  Future<AutenticacaoValidada> entrar(String email, String senha) async {
    final resposta = await _requisitar('/auth/login', corpo: {
      'email': email.trim().toLowerCase(),
      'password': senha,
    });
    final usuario = UsuarioAutenticado.ler(resposta['user']);
    final token = resposta['token'];
    if (token is! String || !RegExp(r'^[0-9a-f]{64}$').hasMatch(token)) {
      throw const FalhaAutenticacao('Resposta de autenticação inválida.');
    }
    final validade = _lerExpiracao(resposta['expires_at']);
    // O servidor confirma a sessão e a identidade do usuário em /auth/me.
    final confirmado = await consultarUsuario(token);
    if (confirmado.id != usuario.id || !_agora().isBefore(validade)) {
      throw const FalhaAutenticacao('Resposta de autenticação inválida.');
    }
    return AutenticacaoValidada(token, confirmado, validade);
  }

  Future<UsuarioAutenticado> consultarUsuario(String token) async =>
      UsuarioAutenticado.ler(
          (await _requisitar('/auth/me', token: token))['user']);

  DateTime _lerExpiracao(Object? valor) {
    if (valor is! String || !valor.endsWith('Z')) {
      throw const FalhaAutenticacao('Resposta de autenticação inválida.');
    }
    final validade = DateTime.tryParse(valor);
    if (validade == null || !validade.isUtc || !_agora().isBefore(validade)) {
      throw const FalhaAutenticacao(
          'Token de autenticação inválido ou expirado.');
    }
    return validade;
  }
}
