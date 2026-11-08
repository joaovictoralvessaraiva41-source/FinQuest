import 'dart:math';

class TokenInvalido implements Exception {}

class Sessao {
  const Sessao(this.usuarioId, this.expiraEm);

  final int usuarioId;
  final DateTime expiraEm;

  bool expirou(DateTime agora) => !agora.isBefore(expiraEm);
}

/// As sessões pertencem a esta instância e são perdidas ao reiniciar o servidor.
class ServicoSessoes {
  ServicoSessoes({DateTime Function()? agora}) : _agora = agora ?? DateTime.now;

  final DateTime Function() _agora;
  final Random _aleatorio = Random.secure();
  final Map<String, Sessao> _sessoes = {};

  String criar(int usuarioId) {
    if (usuarioId <= 0) throw ArgumentError.value(usuarioId, 'usuarioId');
    final agora = _agora().toUtc();
    removerExpiradas();
    String token;
    do {
      final octetos = List<int>.generate(32, (_) => _aleatorio.nextInt(256));
      token = octetos
          .map((valor) => valor.toRadixString(16).padLeft(2, '0'))
          .join();
    } while (_sessoes.containsKey(token));
    _sessoes[token] = Sessao(usuarioId, agora.add(const Duration(hours: 2)));
    return token;
  }

  Sessao consultar(String token) {
    removerExpiradas();
    if (!RegExp(r'^[0-9a-f]{64}$').hasMatch(token)) throw TokenInvalido();
    final sessao = _sessoes[token];
    if (sessao == null) throw TokenInvalido();
    return sessao;
  }

  void removerExpiradas() {
    final agora = _agora().toUtc();
    _sessoes.removeWhere((_, sessao) => sessao.expirou(agora));
  }
}
