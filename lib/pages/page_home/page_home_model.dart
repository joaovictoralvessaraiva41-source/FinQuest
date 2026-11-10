import '/backend/api_requests/api_calls.dart';
import '/backend/api_requests/metas_api.dart';
import '/backend/api_requests/missoes_api.dart';
import '/backend/sessao_autenticacao.dart';
import '/components/button_widget.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/index.dart';
import 'page_home_widget.dart' show PageHomeWidget;
import 'package:flutter/material.dart';

class PageHomeModel extends FlutterFlowModel<PageHomeWidget> {
  PageHomeModel({
    SessaoAutenticacao? sessao,
    MetasApi? api,
    MissoesApi? missoesApi,
  })  : _sessao = sessao ?? SessaoAutenticacao.instance,
        _api = api ?? MetasApi(sessao: sessao),
        _missoesApi = missoesApi ?? MissoesApi(sessao: sessao) {
    _sessao.addListener(_mudouSessao);
  }

  final SessaoAutenticacao _sessao;
  final MetasApi _api;
  final MissoesApi _missoesApi;
  String resumoCofrinho = 'Carregando suas metas...';
  int? xpTotal;
  int? missoesConcluidas;
  double? progressoMissoes;
  bool get todasMissoesConcluidas =>
      progressoMissoes == 1 && (missoesConcluidas ?? 0) > 0;
  int _consulta = 0;
  bool _encerrado = false;

  String get primeiroNome {
    final nome = _sessao.usuario?.nomeCompleto.trim() ?? '';
    return nome.isEmpty ? '' : nome.split(RegExp(r'\s+')).first;
  }

  String get inicial =>
      primeiroNome.isEmpty ? '' : primeiroNome.characters.first.toUpperCase();

  String get saudacao => primeiroNome.isEmpty ? 'Oi.' : 'Oi, $primeiroNome.';

  Future<void> carregarDadosExternos({
    Future<ApiCallResponse> Function()? dolar,
    Future<ApiCallResponse> Function()? euro,
    Future<ApiCallResponse> Function()? noticias,
    Duration prazo = const Duration(seconds: 15),
  }) async {
    if (_encerrado) return;
    await Future.wait([
      _carregarCotacao(dolar ?? GetDolarQuoteCall.call, false, prazo),
      _carregarCotacao(euro ?? GetEuroQuoteCall.call, true, prazo),
      _carregarNoticias(noticias ?? GetFinancialNewsCall.call, prazo),
    ]);
  }

  Future<void> _carregarCotacao(
    Future<ApiCallResponse> Function() consultar,
    bool euro,
    Duration prazo,
  ) async {
    ApiCallResponse? resposta;
    double? cotacao;
    try {
      resposta = await consultar().timeout(prazo);
      final corpo = resposta.jsonBody;
      final valor = corpo is Map ? corpo['rate'] : null;
      if (resposta.succeeded && valor is num && valor.isFinite && valor > 0) {
        final convertido = valor.toDouble();
        if (convertido.isFinite) cotacao = convertido;
      }
    } catch (_) {
      // Falhas de transporte, conteúdo ou timeout usam o estado já existente.
    }
    if (_encerrado) return;
    if (euro) {
      getEuroQuoteDslRes0 = resposta;
      cotacaoEuro = cotacao;
      falhaEuro = cotacao == null;
      carregandoEuro = false;
    } else {
      getDolarQuoteDslRes0 = resposta;
      cotacaoDolar = cotacao;
      falhaDolar = cotacao == null;
      carregandoDolar = false;
    }
    onUpdate();
  }

  Future<void> _carregarNoticias(
    Future<ApiCallResponse> Function() consultar,
    Duration prazo,
  ) async {
    ApiCallResponse? resposta;
    String titulo = '', link = '', descricao = '', fonte = '';
    try {
      resposta = await consultar().timeout(prazo);
      final corpo = resposta.jsonBody;
      final artigos = corpo is Map ? corpo['articles'] : null;
      final artigo = artigos is List && artigos.isNotEmpty ? artigos.first : null;
      if (resposta.succeeded && artigo is Map) {
        final tituloRecebido = _textoExterno(artigo['title']);
        final linkRecebido = _textoExterno(artigo['url']);
        final endereco = Uri.tryParse(linkRecebido);
        if (tituloRecebido.isNotEmpty &&
            endereco != null &&
            endereco.scheme == 'https' &&
            endereco.host.isNotEmpty &&
            endereco.userInfo.isEmpty) {
          titulo = tituloRecebido;
          link = linkRecebido;
          descricao = _textoExterno(artigo['description']);
          final origem = artigo['source'];
          fonte = origem is Map ? _textoExterno(origem['name']) : '';
        }
      }
    } catch (_) {
      // A notícia indisponível não interfere nas cotações ou no restante da Home.
    }
    if (_encerrado) return;
    getFinancialNewsDslRes0 = resposta;
    tituloNoticia = titulo;
    linkNoticia = link;
    descricaoNoticia = descricao;
    fonteNoticia = fonte;
    noticiaDisponivel = titulo.isNotEmpty && link.isNotEmpty;
    onUpdate();
  }

  String _textoExterno(Object? valor) => valor is String ? valor.trim() : '';

  void _mudouSessao() {
    carregarMetas();
    carregarMissoes();
  }

  Future<void> carregarMissoes() async {
    if (_encerrado) return;
    if (!_sessao.autenticada) {
      xpTotal = null;
      missoesConcluidas = null;
      progressoMissoes = null;
      onUpdate();
      return;
    }
    try {
      final missoes = await _missoesApi.listar();
      if (_encerrado || !_sessao.autenticada) return;
      xpTotal = 0;
      missoesConcluidas = 0;
      for (final missao in missoes) {
        if (missao.concluida) {
          missoesConcluidas = missoesConcluidas! + 1;
          xpTotal = xpTotal! + missao.pontosObtidos;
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
