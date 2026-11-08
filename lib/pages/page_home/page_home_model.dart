import '/backend/api_requests/api_calls.dart';
import '/backend/api_requests/metas_api.dart';
import '/backend/sessao_autenticacao.dart';
import '/components/button_widget.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/index.dart';
import 'page_home_widget.dart' show PageHomeWidget;
import 'package:flutter/material.dart';

class PageHomeModel extends FlutterFlowModel<PageHomeWidget> {
  PageHomeModel({SessaoAutenticacao? sessao, MetasApi? api})
      : _sessao = sessao ?? SessaoAutenticacao.instance,
        _api = api ?? MetasApi(sessao: sessao) {
    _sessao.addListener(_mudouSessao);
  }

  final SessaoAutenticacao _sessao;
  final MetasApi _api;
  String resumoCofrinho = 'Carregando suas metas...';
  int _consulta = 0;
  bool _encerrado = false;

  String get primeiroNome {
    final nome = _sessao.usuario?.nomeCompleto.trim() ?? '';
    return nome.isEmpty ? '' : nome.split(RegExp(r'\s+')).first;
  }

  String get inicial =>
      primeiroNome.isEmpty ? '' : primeiroNome.characters.first.toUpperCase();

  String get saudacao => primeiroNome.isEmpty ? 'Oi.' : 'Oi, $primeiroNome.';

  void _mudouSessao() {
    carregarMetas();
  }

  Future<void> carregarMetas() async {
    if (_encerrado) return;
    final consulta = ++_consulta;
    resumoCofrinho = _sessao.autenticada
        ? 'Carregando suas metas...'
        : 'Entre novamente para consultar suas metas.';
    onUpdate();
    if (!_sessao.autenticada) return;

    try {
      final metas = await _api.listar();
      if (_encerrado || consulta != _consulta || !_sessao.autenticada) return;
      if (metas.isEmpty) {
        resumoCofrinho = 'Você ainda não tem metas.';
      } else {
        var totalCentavos = BigInt.zero;
        for (final meta in metas) {
          totalCentavos += BigInt.parse(
              (meta.dados['saved_amount'] as String).replaceAll('.', ''));
        }
        final cem = BigInt.from(100);
        final total = formatarDinheiro(
            '${totalCentavos ~/ cem}.${(totalCentavos % cem).toString().padLeft(2, '0')}');
        final quantidade =
            metas.length == 1 ? '1 meta' : '${metas.length} metas';
        resumoCofrinho = '$quantidade · $total economizados';
      }
    } catch (_) {
      if (_encerrado || consulta != _consulta) return;
      resumoCofrinho = 'Não foi possível carregar suas metas.';
    }
    onUpdate();
  }

  ///  Local state fields for this page.

  double? cotacaoDolar = 0.0;

  double? cotacaoEuro = 0.0;

  bool? carregandoDolar = true;

  bool? carregandoEuro = true;

  bool? falhaDolar = false;

  bool? falhaEuro = false;

  String? tituloNoticia = '';

  String? descricaoNoticia = '';

  String? linkNoticia = '';

  String? fonteNoticia = '';

  bool? noticiaDisponivel = false;

  ///  State fields for stateful widgets in this page.

  // Stores action output result for [Backend Call - API (GetDolarQuote)] action in PageHome widget.
  ApiCallResponse? getDolarQuoteDslRes0;
  // Stores action output result for [Backend Call - API (GetEuroQuote)] action in PageHome widget.
  ApiCallResponse? getEuroQuoteDslRes0;
  // Stores action output result for [Backend Call - API (GetFinancialNews)] action in PageHome widget.
  ApiCallResponse? getFinancialNewsDslRes0;
  // Model for Button.
  late ButtonModel buttonModel;

  @override
  void initState(BuildContext context) {
    buttonModel = createModel(context, () => ButtonModel());
  }

  @override
  void dispose() {
    _encerrado = true;
    _consulta++;
    _sessao.removeListener(_mudouSessao);
    buttonModel.dispose();
  }
}
