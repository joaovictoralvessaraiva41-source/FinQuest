
import '/flutter_flow/custom_functions.dart';

String monthlySavingsText(
  String amount,
  int months,
) {
  if (months <= 0) return formatBrazilianCurrency('0');
  final monthly = parseBrazilianAmount(amount) / months;
  if (!monthly.isFinite) return formatBrazilianCurrency('0');
  return formatBrazilianCurrency(monthly.toStringAsFixed(2));
}
