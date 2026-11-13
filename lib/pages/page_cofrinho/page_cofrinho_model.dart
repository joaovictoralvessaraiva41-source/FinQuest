import '/backend/api_requests/autenticacao_api.dart';
import '/backend/api_requests/metas_api.dart';
import '/backend/sessao_autenticacao.dart';
import '/flutter_flow/flutter_flow_util.dart';
import 'page_cofrinho_widget.dart' show PageCofrinhoWidget;
import 'package:flutter/material.dart';

/// Estado da listagem, isolado da apresentação e sem persistir dados da conta.
class ControleCofrinho extends ChangeNotifier {
  ControleCofrinho({SessaoAutenticacao? sessao, MetasApi? api})
      : _sessao = sessao ?? SessaoAutenticacao.instance,
        _api = api ?? MetasApi(sessao: sessao) {
    _sessao.addListener(_mudouSessao);
  }
  final SessaoAutenticacao _sessao;
  final MetasApi _api;
  List<MetaRecebida> metas = const [];
  String? erro;
  List<EconomiaRecenteRecebida> economias = const [];
  String? erroEconomias;
  bool economiasCarregadas = false;
  final excluindo = <int>{};
  bool carregando = false;
  bool carregou = false;
  bool _encerrado = false;
  int _versao = 0;
  int _geracaoSessao = 0;
  Future<void>? _pendente;

  String get totalEconomizado {
    if (!carregou || erro != null) return '—';
    var total = BigInt.zero;
    for (final meta in metas) {
      total += BigInt.parse(
          (meta.dados['saved_amount'] as String).replaceAll('.', ''));
    }
    final cem = BigInt.from(100);
    return formatarDinheiro(
        '${total ~/ cem}.${(total % cem).toString().padLeft(2, '0')}');
  }

  String get quantidade => !carregou || erro != null
      ? '—'
      : '${metas.length} ${metas.length == 1 ? 'meta' : 'metas'}';

  void _mudouSessao() {
    if (_encerrado) return;
    _versao++;
    _geracaoSessao++;
    _pendente = null;
    metas = const [];
    economias = const [];
    erroEconomias = null;
    economiasCarregadas = false;
    excluindo.clear();
    erro = null;
    carregou = false;
    carregando = false;
    notifyListeners();
    carregar();
  }

  Future<void> carregar({bool atualizar = false}) {
    if (_encerrado) return Future.value();
    if (atualizar) {
      _versao++;
      _pendente = null;
    }
    if (_pendente != null) return _pendente!;
    if (!_sessao.autenticada) {
      metas = const [];
      economias = const [];
      economiasCarregadas = false;
      erroEconomias = 'Entre novamente para consultar suas economias.';
      carregando = false;
      carregou = false;
      erro = 'Entre novamente para consultar suas metas.';
      notifyListeners();
      return Future.value();
    }
    final versao = _versao;
    carregando = true;
    erro = null;
    notifyListeners();
    final operacao = _consultar(versao);
    _pendente = operacao;
    return operacao;
  }

  Future<void> _consultar(int versao) async {
    await Future.wait([_consultarMetas(versao), _consultarEconomias(versao)]);
    if (!_encerrado && versao == _versao) {
      carregando = false;
      _pendente = null;
      notifyListeners();
    }
  }

  Future<void> _consultarEconomias(int versao) async {
    try {
      final recebidas = await _api.recentes();
      if (_encerrado || versao != _versao || !_sessao.autenticada) return;
      economias = List.unmodifiable(recebidas);
      economiasCarregadas = true;
      erroEconomias = null;
    } catch (_) {
      if (_encerrado || versao != _versao) return;
      economias = const [];
      economiasCarregadas = false;
      erroEconomias =
          'Não foi possível carregar as últimas economias. Toque para tentar novamente.';
    }
  }

  Future<bool> excluir(int id) async {
    if (_encerrado || excluindo.isNotEmpty) return false;
    final geracao = _geracaoSessao;
    excluindo.add(id);
    notifyListeners();
    try {
      await _api.excluir(id);
      if (_encerrado || geracao != _geracaoSessao) return false;
      await carregar(atualizar: true);
      return true;
    } finally {
      if (!_encerrado && geracao == _geracaoSessao) {
        excluindo.remove(id);
        notifyListeners();
      }
    }
  }

  Future<void> _consultarMetas(int versao) async {
    try {
      final recebidas = await _api.listar();
      if (_encerrado || versao != _versao || !_sessao.autenticada) return;
      if (recebidas.map((meta) => meta.id).toSet().length != recebidas.length) {
        throw const FalhaMetas('Resposta de metas inválida.');
      }
      metas = List.unmodifiable(recebidas);
      carregou = true;
    } catch (falha) {
      if (_encerrado || versao != _versao) return;
      metas = const [];
      carregou = false;
      erro = falha is FalhaMetas
          ? falha.mensagem
          : falha is FalhaAutenticacao
              ? falha.mensagem
              : 'Não foi possível carregar as metas. Tente novamente.';
    }
  }

  @override
  void dispose() {
    _encerrado = true;
    _versao++;
    _sessao.removeListener(_mudouSessao);
    metas = const [];
    economias = const [];
    super.dispose();
  }
}

class PageCofrinhoModel extends FlutterFlowModel<PageCofrinhoWidget> {
  PageCofrinhoModel({SessaoAutenticacao? sessao, MetasApi? api})
      : controle = ControleCofrinho(sessao: sessao, api: api);
  final ControleCofrinho controle;
  @override
  void initState(BuildContext context) {}
  @override
  void dispose() => controle.dispose();
}
