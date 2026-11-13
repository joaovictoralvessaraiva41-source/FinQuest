import 'dart:convert';

import 'package:shelf/shelf.dart';
import 'package:shelf_router/shelf_router.dart';

import '../http/resposta_json.dart';
import '../repositorios/repositorio_usuarios.dart';
import '../servicos/servico_autenticacao.dart';
import '../servicos/servico_token.dart';

class EntradaInvalida implements Exception {}

/// Organiza as rotas de cadastro, login e consulta do usuário autenticad
Router rotasAutenticacao(ServicoAutenticacao servico) {
  final roteador = Router();
  roteador.post(
    '/auth/register',
    (Request requisicao) => _tratarRequisicao(() async {
      final corpo = await _lerCorpo(requisicao);
      final nome = _lerTexto(corpo, 'full_name').trim();
      final enderecoEmail = _validarEmail(corpo);
      final senha = _validarSenha(corpo, cadastro: true);
      if (nome.isEmpty ||
          nome.runes.length > 150 ||
          RegExp(r'[\x00-\x1f\x7f]').hasMatch(nome))
        throw EntradaInvalida();
      final usuario = await servico.cadastrar(nome, enderecoEmail, senha);
      return respostaJson(201, {
        'message': 'Usuário cadastrado com sucesso',
        'user': usuario.toJson(),
      });
    }),
  );
  roteador.post(
    '/auth/login',
    (Request requisicao) => _tratarRequisicao(() async {
      final corpo = await _lerCorpo(requisicao);
      final resultado = await servico.autenticar(
        _validarEmail(corpo),
        _validarSenha(corpo),
      );
      return respostaJson(200, {
        'message': 'Autenticação realizada com sucesso',
        'token': resultado.tokenAcesso,
        'user': resultado.usuario.toJson(),
        'expires_at': resultado.expiraEm.toUtc().toIso8601String(),
      });
    }),
  );
  roteador.get(
    '/auth/me',
    (Request requisicao) => _tratarRequisicao(() async {
      final autorizacao = requisicao.headers['authorization'] ?? '';
      final correspondencia = RegExp(
        r'^Bearer ([0-9a-f]{64})$',
        caseSensitive: false,
      ).firstMatch(autorizacao);
      if (correspondencia == null) throw TokenInvalido();
      final sessao = servico.sessoes.consultar(correspondencia.group(1)!);
      final usuario = await servico.usuarios.buscarPorId(sessao.usuarioId);
      if (usuario == null) throw TokenInvalido();
      return respostaJson(200, {'user': usuario.toJson()});
    }),
  );
  return roteador;
}

Future<Response> _tratarRequisicao(Future<Response> Function() acao) async {
  try {
    return await acao();
  } on EntradaInvalida {
    return respostaJson(400, {'message': 'Requisição inválida'});
  } on EmailDuplicado {
    return respostaJson(409, {'message': 'E-mail já cadastrado'});
  } on CredenciaisInvalidas {
    return respostaJson(401, {'message': 'E-mail ou senha inválidos'});
  } on TokenInvalido {
    return respostaJson(
      401,
      {'message': 'Não autorizado'},
      cabecalhos: {'www-authenticate': 'Bearer'},
    );
  } catch (_) {
    return respostaJson(500, {'message': 'Erro interno do servidor'});
  }
}

Future<Map<String, dynamic>> _lerCorpo(Request requisicao) async {
  final tipoConteudo = requisicao.headers['content-type']
      ?.split(';')
      .first
      .trim()
      .toLowerCase();
  if (tipoConteudo != 'application/json') throw EntradaInvalida();
  final octetos = <int>[];
  await for (final trecho in requisicao.read()) {
    if (octetos.length + trecho.length > 16384) throw EntradaInvalida();
    octetos.addAll(trecho);
  }
  try {
    final decodificado = jsonDecode(utf8.decode(octetos));
    if (decodificado is! Map<String, dynamic>) throw EntradaInvalida();
    return decodificado;
  } on FormatException {
    throw EntradaInvalida();
  }
}

String _lerTexto(Map<String, dynamic> corpo, String chave) {
  final valor = corpo[chave];
  if (valor is! String) throw EntradaInvalida();
  return valor;
}

String _validarEmail(Map<String, dynamic> corpo) {
  final enderecoEmail = _lerTexto(corpo, 'email').trim().toLowerCase();
  final partes = enderecoEmail.split('@');
  if (enderecoEmail.length > 255 ||
      partes.length != 2 ||
      partes.first.length > 64 ||
      partes.first.startsWith('.') ||
      partes.first.endsWith('.') ||
      partes.first.contains('..') ||
      !RegExp(
        r"^[a-z0-9.!#$%&'*+/=?^_`{|}~-]+@[a-z0-9](?:[a-z0-9-]*[a-z0-9])?(?:\.[a-z0-9](?:[a-z0-9-]*[a-z0-9])?)+$",
      ).hasMatch(enderecoEmail) ||
      partes.last.split('.').any((rotulo) => rotulo.length > 63)) {
    throw EntradaInvalida();
  }
  return enderecoEmail;
}

String _validarSenha(Map<String, dynamic> corpo, {bool cadastro = false}) {
  final senha = _lerTexto(corpo, 'password');
  if (senha.runes.length < (cadastro ? 8 : 1) ||
      utf8.encode(senha).length > 1024)
    throw EntradaInvalida();
  return senha;
}
