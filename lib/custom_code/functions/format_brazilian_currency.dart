

String formatBrazilianCurrency(String amount) {
  final normalized = amount.contains(',')
      ? amount.replaceAll('.', '').replaceAll(',', '.')
      : amount;
  final value = double.tryParse(normalized) ?? 0;
  final cents = (value * 100).round();
  final integerPart = (cents ~/ 100).toString();
  final fractionPart = (cents % 100).toString().padLeft(2, '0');
  final grouped = integerPart.replaceAllMapped(
    RegExp(r'\B(?=(\d{3})+(?!\d))'),
    (_) => '.',
  );
  return '$grouped,$fractionPart';
}
