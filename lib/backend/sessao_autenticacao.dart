import 'dart:async';

import 'package:flutter/foundation.dart';

import 'api_requests/autenticacao_api.dart';

/// Sessão exclusivamente em memória. Não persiste token, senha ou usuário.
class SessaoAutenticacao extends ChangeNotifier {
  SessaoAutenticacao({AutenticacaoApi? api, DateTime Function()? agora})
      : _api = api ?? AutenticacaoApi(),
        _agora = agora ?? DateTime.now;

  static final instance = SessaoAutenticacao();

  final AutenticacaoApi _api;
  final DateTime Function() _agora;
  AutenticacaoValidada? _credenciais;
  Timer? _expiracao;
  int _operacao = 0;
  String? _aviso;

  bool get autenticada =>
      _credenciais != null && _agora().isBefore(_credenciais!.expiraEm);
  UsuarioAutenticado? get usuario => autenticada ? _credenciais!.usuario : null;

  String? consumirAviso() {
    final aviso = _aviso;
    _aviso = null;
    return aviso;
  }

  Future<bool> entrar(String email, String senha) =>
      _autenticar(() => _api.entrar(email, senha));

  Future<bool> cadastrar(String nome, String email, String senha) =>
      _autenticar(() => _api.cadastrar(nome, email, senha));

  /// Uso exclusivo pelas chamadas protegidas da API FinQuest, sem persistência.
  Future<T> executarAutenticada<T>(
      Future<T> Function(String token) acao) async {
    final credenciais = _credenciais;
    final operacao = _operacao;
    if (!autenticada || credenciais == null) {
      throw const FalhaAutenticacao('Entre novamente.', codigoHttp: 401);
    }
    try {
      final resultado = await acao(credenciais.token);
      if (operacao != _operacao || !autenticada) {
        throw const FalhaAutenticacao('Sessão alterada. Entre novamente.',
            codigoHttp: 401);
      }
      return resultado;
    } on FalhaAutenticacao catch (erro) {
      if (erro.codigoHttp == 401 && operacao == _operacao) sair(expirada: true);
      rethrow;
    }
  }

  Future<bool> _autenticar(
      Future<AutenticacaoValidada> Function() executar) async {
    final operacao = ++_operacao;
    final credenciais = await executar();
    if (operacao != _operacao) return false;
    final restante = credenciais.expiraEm.difference(_agora());
    if (restante <= Duration.zero) {
      throw const FalhaAutenticacao('Sessão expirada. Entre novamente.');
    }
    _credenciais = credenciais;
    _aviso = null;
    _expiracao?.cancel();
    _expiracao = Timer(restante, () => sair(expirada: true));
    notifyListeners();
    return true;
  }

  Future<void> validarSessao() async {
    final credenciais = _credenciais;
    final operacao = _operacao;
    if (credenciais == null) return;
    if (!autenticada) {
      sair(expirada: true);
      return;
    }
    try {
      final usuario = await _api.consultarUsuario(credenciais.token);
      if (operacao != _operacao) return;
      if (usuario.id != credenciais.usuario.id || !autenticada) {
        sair(expirada: true);
      }
    } on FalhaAutenticacao catch (erro) {
      if (operacao == _operacao && erro.codigoHttp == 401) {
        sair(expirada: true);
      }
      // Uma indisponibilidade temporária não transforma o token em inválido.
    }
  }

  void sair({bool expirada = false}) {
    _operacao++;
    _expiracao?.cancel();
    _expiracao = null;
    _credenciais = null;
    _aviso = expirada ? 'Sessão expirada ou inválida. Entre novamente.' : null;
    notifyListeners();
  }

  @override
  void dispose() {
    _operacao++;
    _expiracao?.cancel();
    _credenciais = null;
    super.dispose();
  }
}
