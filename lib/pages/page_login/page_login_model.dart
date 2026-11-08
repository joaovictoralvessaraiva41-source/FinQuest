import '/flutter_flow/flutter_flow_util.dart';
import '/index.dart';
import 'page_login_widget.dart' show PageLoginWidget;
import 'package:flutter/material.dart';

class PageLoginModel extends FlutterFlowModel<PageLoginWidget> {
  ///  State fields for stateful widgets in this page.

  final formKey = GlobalKey<FormState>();
  // State field(s) for textEmail widget.
  FocusNode? textEmailFocusNode;
  TextEditingController? textEmailTextController;
  String? Function(BuildContext, String?)? textEmailTextControllerValidator;
  String? _textEmailTextControllerValidator(BuildContext context, String? val) {
    if (val == null || val.isEmpty) {
      return 'Informe seu e-mail.';
    }

    if (!RegExp(kTextValidatorEmailRegex).hasMatch(val)) {
      return 'Informe um e-mail válido.';
    }
    return null;
  }

  // State field(s) for txtSenha widget.
  late FocusNode txtSenhaPasswordVisibilityFocusNode;
  FocusNode? txtSenhaFocusNode;
  TextEditingController? txtSenhaTextController;
  late bool txtSenhaVisibility;
  String? Function(BuildContext, String?)? txtSenhaTextControllerValidator;
  String? _txtSenhaTextControllerValidator(BuildContext context, String? val) {
    if (val == null || val.isEmpty) {
      return 'Informe sua senha.';
    }

    return null;
  }

  @override
  void initState(BuildContext context) {
    textEmailTextControllerValidator = _textEmailTextControllerValidator;
    txtSenhaPasswordVisibilityFocusNode = FocusNode();
    txtSenhaVisibility = false;
    txtSenhaTextControllerValidator = _txtSenhaTextControllerValidator;
  }

  @override
  void dispose() {
    textEmailFocusNode?.dispose();
    textEmailTextController?.dispose();

    txtSenhaFocusNode?.dispose();
    txtSenhaTextController?.dispose();
    txtSenhaPasswordVisibilityFocusNode.dispose();
  }
}
