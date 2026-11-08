import '/components/history_item_widget.dart';
import '/flutter_flow/flutter_flow_util.dart';
import 'page_detalhes_meta_widget.dart' show PageDetalhesMetaWidget;
import 'package:flutter/material.dart';

class PageDetalhesMetaModel extends FlutterFlowModel<PageDetalhesMetaWidget> {
  ///  State fields for stateful widgets in this page.

  final formKey = GlobalKey<FormState>();
  // State field(s) for savingsAmountInput widget.
  FocusNode? savingsAmountInputFocusNode;
  TextEditingController? savingsAmountInputTextController;
  String? Function(BuildContext, String?)?
      savingsAmountInputTextControllerValidator;
  String? _savingsAmountInputTextControllerValidator(
      BuildContext context, String? val) {
    if (val == null || val.isEmpty) {
      return 'Informe um valor de economia maior que zero.';
    }

    if (!RegExp('^(?=.*[1-9])(?:\\d+|\\d{1,3}(?:\\.\\d{3})+)(?:,\\d{1,2})?\$')
        .hasMatch(val)) {
      return 'Informe um valor de economia maior que zero.';
    }
    return null;
  }

  // Model for HistoryItem.
  late HistoryItemModel historyItemModel1;
  // Model for HistoryItem.
  late HistoryItemModel historyItemModel2;
  // Model for HistoryItem.
  late HistoryItemModel historyItemModel3;

  @override
  void initState(BuildContext context) {
    savingsAmountInputTextControllerValidator =
        _savingsAmountInputTextControllerValidator;
    historyItemModel1 = createModel(context, () => HistoryItemModel());
    historyItemModel2 = createModel(context, () => HistoryItemModel());
    historyItemModel3 = createModel(context, () => HistoryItemModel());
  }

  @override
  void dispose() {
    savingsAmountInputFocusNode?.dispose();
    savingsAmountInputTextController?.dispose();

    historyItemModel1.dispose();
    historyItemModel2.dispose();
    historyItemModel3.dispose();
  }
}
