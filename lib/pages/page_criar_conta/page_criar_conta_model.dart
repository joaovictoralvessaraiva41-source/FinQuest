import '/flutter_flow/flutter_flow_util.dart';
import '/index.dart';
import 'page_criar_conta_widget.dart' show PageCriarContaWidget;
import 'package:flutter/material.dart';

class PageCriarContaModel extends FlutterFlowModel<PageCriarContaWidget> {
  ///  Local state fields for this page.

  bool? senhaDivergente = false;

  ///  State fields for stateful widgets in this page.

  final formKey = GlobalKey<FormState>();
  // State field(s) for txtNome widget.
  FocusNode? txtNomeFocusNode;
  TextEditingController? txtNomeTextController;
  String? Function(BuildContext, String?)? txtNomeTextControllerValidator;
  String? _txtNomeTextControllerValidator(BuildContext context, String? val) {
    if (val == null || val.isEmpty) {
      return 'Informe seu nome.';
    }

    return null;
  }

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

    if (val.length < 8) {
      return 'A senha deve ter pelo menos 8 caracteres.';
    }

    return null;
  }

  // State field(s) for txtConfirmarSenha widget.
  late FocusNode txtConfirmarSenhaPasswordVisibilityFocusNode;
  FocusNode? txtConfirmarSenhaFocusNode;
  TextEditingController? txtConfirmarSenhaTextController;
  late bool txtConfirmarSenhaVisibility;
  String? Function(BuildContext, String?)?
      txtConfirmarSenhaTextControllerValidator;
  String? _txtConfirmarSenhaTextControllerValidator(
      BuildContext context, String? val) {
    if (val == null || val.isEmpty) {
      return 'Confirme sua senha.';
    }

    return null;
  }

  @override
  void initState(BuildContext context) {
    txtNomeTextControllerValidator = _txtNomeTextControllerValidator;
    textEmailTextControllerValidator = _textEmailTextControllerValidator;
    txtSenhaPasswordVisibilityFocusNode = FocusNode();
    txtSenhaVisibility = false;
    txtSenhaTextControllerValidator = _txtSenhaTextControllerValidator;
    txtConfirmarSenhaPasswordVisibilityFocusNode = FocusNode();
    txtConfirmarSenhaVisibility = false;
    txtConfirmarSenhaTextControllerValidator =
        _txtConfirmarSenhaTextControllerValidator;
  }

  @override
  void dispose() {
    txtNomeFocusNode?.dispose();
    txtNomeTextController?.dispose();

    textEmailFocusNode?.dispose();
    textEmailTextController?.dispose();

    txtSenhaFocusNode?.dispose();
    txtSenhaTextController?.dispose();
    txtSenhaPasswordVisibilityFocusNode.dispose();
    txtConfirmarSenhaFocusNode?.dispose();
    txtConfirmarSenhaTextController?.dispose();
    txtConfirmarSenhaPasswordVisibilityFocusNode.dispose();
  }
}
