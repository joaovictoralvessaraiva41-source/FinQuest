
import '/flutter_flow/custom_functions.dart';

bool isValidGoalDetails(
  String name,
  String amount,
) {
  return name.trim().isNotEmpty && parseBrazilianAmount(amount) > 0;
}
