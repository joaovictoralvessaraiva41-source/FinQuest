import '/backend/api_requests/missoes_api.dart';
import '/backend/sessao_autenticacao.dart';
import '/components/menu_item_widget.dart';
import '/components/stat_pill_widget.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/index.dart';
import 'page_perfil_widget.dart' show PagePerfilWidget;
import 'package:flutter/material.dart';

class PagePerfilModel extends FlutterFlowModel<PagePerfilWidget> {
  PagePerfilModel({SessaoAutenticacao? sessao, MissoesApi? api})
      : _sessao = sessao ?? SessaoAutenticacao.instance,
        _api = api ?? MissoesApi(sessao: sessao) {
    _sessao.addListener(_mudouSessao);
  }

  final SessaoAutenticacao _sessao;
  final MissoesApi _api;
  int? xpTotal;
  int? missoesConcluidas;
  double? progressoMissoes;
  bool _encerrado = false;

  String get nome => _sessao.usuario?.nomeCompleto.trim() ?? '';
  String get primeiroNome =>
      nome.isEmpty ? 'Aprendiz' : nome.split(RegExp(r'\s+')).first;
  String get inicial => primeiroNome.characters.first.toUpperCase();

  void _mudouSessao() {
    carregarMissoes();
  }

  Future<void> carregarMissoes() async {
    if (_encerrado || !_sessao.autenticada) return;
    try {
      final missoes = await _api.listar();
      if (_encerrado || !_sessao.autenticada) return;
      xpTotal = 0;
      missoesConcluidas = 0;
      for (final missao in missoes) {
        if (missao.concluida) {
          xpTotal = xpTotal! + missao.pontosObtidos;
          missoesConcluidas = missoesConcluidas! + 1;
        }
      }
      progressoMissoes =
          missoes.isEmpty ? 0 : missoesConcluidas! / missoes.length;
    } catch (_) {
      xpTotal = null;
      missoesConcluidas = null;
      progressoMissoes = null;
    }
    onUpdate();
  }

  ///  State fields for stateful widgets in this page.

  // Model for StatPill.
  late StatPillModel statPillModel1;
  // Model for StatPill.
  late StatPillModel statPillModel2;
  // Model for MenuItem.
  late MenuItemModel menuItemModel1;
  // Model for MenuItem.
  late MenuItemModel menuItemModel2;
  // Model for MenuItem.
  late MenuItemModel menuItemModel3;

  @override
  void initState(BuildContext context) {
    statPillModel1 = createModel(context, () => StatPillModel());
    statPillModel2 = createModel(context, () => StatPillModel());
    menuItemModel1 = createModel(context, () => MenuItemModel());
    menuItemModel2 = createModel(context, () => MenuItemModel());
    menuItemModel3 = createModel(context, () => MenuItemModel());
  }

  @override
  void dispose() {
    _encerrado = true;
    _sessao.removeListener(_mudouSessao);
    statPillModel1.dispose();
    statPillModel2.dispose();
    menuItemModel1.dispose();
    menuItemModel2.dispose();
    menuItemModel3.dispose();
  }
}
