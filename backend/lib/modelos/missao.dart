/// Representa uma missão e o progresso do usuário nela
class Missao {
  const Missao({
    required this.identificador,
    required this.codigo,
    required this.titulo,
    required this.descricao,
    required this.ordemExibicao,
    required this.pontosRecompensa,
    required this.concluidoEm,
    required this.pontosObtidos,
  });

  final int identificador;
  final String codigo;
  final String titulo;
  final String? descricao;
  final int ordemExibicao;
  final int pontosRecompensa;
  final String? concluidoEm;
  final int pontosObtidos;

  Map<String, Object?> toJson() => {
    'id': identificador,
    'code': codigo,
    'title': titulo,
    'description': descricao,
    'display_order': ordemExibicao,
    'reward_points': pontosRecompensa,
    'completed_at': concluidoEm,
    'points_earned': pontosObtidos,
  };
}

/// Guarda a data de conclusão da missão e os pontos obtidos
class ConclusaoMissao {
  const ConclusaoMissao({
    required this.codigo,
    required this.titulo,
    required this.pontosObtidos,
    required this.concluidoEm,
  });

  final String codigo;
  final String titulo;
  final int pontosObtidos;
  final String concluidoEm;

  Map<String, Object?> toJson() => {
    'code': codigo,
    'title': titulo,
    'points_earned': pontosObtidos,
    'completed_at': concluidoEm,
  };
}
