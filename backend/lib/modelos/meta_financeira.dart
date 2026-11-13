class DadosMetaInvalidos implements Exception {}

// Usa valores inteiros em centavos para evitar erros de precisão nos cálculos
int lerCentavos(Object? valor, {bool positivo = true}) {
  final texto = valor is String || valor is num ? valor.toString() : '';
  if (!RegExp(r'^\d{1,10}(?:\.\d{1,2})?$').hasMatch(texto)) {
    throw DadosMetaInvalidos();
  }
  final partes = texto.split('.');
  final centavos =
      int.parse(partes[0]) * 100 +
      int.parse(partes.length == 1 ? '0' : partes[1].padRight(2, '0'));
  if ((positivo && centavos <= 0) || centavos > 999999999999) {
    throw DadosMetaInvalidos();
  }
  return centavos;
}

String decimalCentavos(int centavos) =>
    '${centavos ~/ 100}.${(centavos % 100).toString().padLeft(2, '0')}';

/// Representa um valor economizado para uma meta
class EconomiaMeta {
  const EconomiaMeta(this.identificador, this.centavos, this.criadoEm);
  final int identificador;
  final int centavos;
  final String criadoEm;
  Map<String, Object> toJson() => {
    'id': identificador,
    'amount': decimalCentavos(centavos),
    'created_at': criadoEm,
  };
}

/// Reúne uma economia e os dados da meta para a lista de economias recentes
class EconomiaRecente {
  const EconomiaRecente(this.economia, this.meta, this.titulo);
  final EconomiaMeta economia;
  final int meta;
  final String titulo;
  Map<String, Object> toJson() => {
    ...economia.toJson(),
    'goal_id': meta,
    'goal_title': titulo,
  };
}

/// Representa uma meta financeira e acompanha o valor economizado
class MetaFinanceira {
  const MetaFinanceira({
    required this.identificador,
    required this.titulo,
    required this.categoria,
    required this.valorMeta,
    required this.prazoMeses,
    required this.totalEconomizado,
    this.historico = const [],
  });
  final int identificador;
  final String titulo;
  final String? categoria;
  final int valorMeta;
  final int? prazoMeses;
  final int totalEconomizado;
  final List<EconomiaMeta> historico;

  Map<String, Object?> toJson({bool incluirHistorico = false}) => {
    'id': identificador, 'title': titulo, 'category': categoria,
    'target_amount': decimalCentavos(valorMeta), 'deadline_months': prazoMeses,
    'saved_amount': decimalCentavos(totalEconomizado),
    'remaining_amount': decimalCentavos(
      (valorMeta - totalEconomizado).clamp(0, valorMeta),
    ),
    'progress_percent':
        (totalEconomizado * 10000 ~/ valorMeta).clamp(0, 10000) / 100,
    // Arredondamento para cima garante que o planejamento cubra a meta
    'monthly_amount': prazoMeses == null
        ? null
        : decimalCentavos((valorMeta + prazoMeses! - 1) ~/ prazoMeses!),
    'completed': totalEconomizado >= valorMeta,
    if (incluirHistorico)
      'savings': historico.map((item) => item.toJson()).toList(),
  };
}
