

double parseBrazilianAmount(String amount) {
  final trimmed = amount.trim();
  if (trimmed.isEmpty) return 0;
  final groupedInteger = RegExp(r'^\d{1,3}(?:\.\d{3})+$').hasMatch(trimmed);
  final normalized = trimmed.contains(',')
      ? trimmed.replaceAll('.', '').replaceAll(',', '.')
      : groupedInteger
          ? trimmed.replaceAll('.', '')
          : trimmed;
  return double.tryParse(normalized) ?? 0;
}
