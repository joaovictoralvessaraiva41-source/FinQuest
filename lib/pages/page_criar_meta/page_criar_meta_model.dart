import '/components/category_card_widget.dart';
import '/components/time_option_widget.dart';
import '/flutter_flow/flutter_flow_util.dart';
import 'page_criar_meta_widget.dart' show PageCriarMetaWidget;
import 'package:flutter/material.dart';

class PageCriarMetaModel extends FlutterFlowModel<PageCriarMetaWidget> {
  ///  Local state fields for this page.

  String? selectedCategory = 'Tecnologia';

  int? selectedMonths = 6;

  ///  State fields for stateful widgets in this page.

  final formKey = GlobalKey<FormState>();
  // State field(s) for goalNameInput widget.
  FocusNode? goalNameInputFocusNode;
  TextEditingController? goalNameInputTextController;
  String? Function(BuildContext, String?)? goalNameInputTextControllerValidator;
  // Model for CategoryCard.
  late CategoryCardModel categoryCardModel1;
  // Model for CategoryCard.
  late CategoryCardModel categoryCardModel2;
  // Model for CategoryCard.
  late CategoryCardModel categoryCardModel3;
  // Model for CategoryCard.
  late CategoryCardModel categoryCardModel4;
  // State field(s) for goalAmountInput widget.
  FocusNode? goalAmountInputFocusNode;
  TextEditingController? goalAmountInputTextController;
  String? Function(BuildContext, String?)?
      goalAmountInputTextControllerValidator;
  String? _goalAmountInputTextControllerValidator(
      BuildContext context, String? val) {
    if (val == null || val.isEmpty) {
      return 'Field is required';
    }

    if (!RegExp('^(?:\\d+|\\d{1,3}(?:\\.\\d{3})+)(?:,\\d{1,2})?\$')
        .hasMatch(val)) {
      return 'Informe um valor em reais válido.';
    }
    return null;
  }

  // Model for TimeOption.
  late TimeOptionModel timeOptionModel1;
  // Model for TimeOption.
  late TimeOptionModel timeOptionModel2;
  // Model for TimeOption.
  late TimeOptionModel timeOptionModel3;

  @override
  void initState(BuildContext context) {
    categoryCardModel1 = createModel(context, () => CategoryCardModel());
    categoryCardModel2 = createModel(context, () => CategoryCardModel());
    categoryCardModel3 = createModel(context, () => CategoryCardModel());
    categoryCardModel4 = createModel(context, () => CategoryCardModel());
    goalAmountInputTextControllerValidator =
        _goalAmountInputTextControllerValidator;
    timeOptionModel1 = createModel(context, () => TimeOptionModel());
    timeOptionModel2 = createModel(context, () => TimeOptionModel());
    timeOptionModel3 = createModel(context, () => TimeOptionModel());
  }

  @override
  void dispose() {
    goalNameInputFocusNode?.dispose();
    goalNameInputTextController?.dispose();

    categoryCardModel1.dispose();
    categoryCardModel2.dispose();
    categoryCardModel3.dispose();
    categoryCardModel4.dispose();
    goalAmountInputFocusNode?.dispose();
    goalAmountInputTextController?.dispose();

    timeOptionModel1.dispose();
    timeOptionModel2.dispose();
    timeOptionModel3.dispose();
  }
}
