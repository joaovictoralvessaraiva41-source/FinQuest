import '/backend/api_requests/autenticacao_api.dart';
import '/backend/api_requests/missoes_api.dart';
import '/backend/sessao_autenticacao.dart';
import '/flutter_flow/flutter_flow_util.dart';
import 'page_missoes_widget.dart' show PageMissoesWidget;
import 'package:flutter/material.dart';

class ControleMissoes extends ChangeNotifier {
  ControleMissoes({SessaoAutenticacao? sessao, MissoesApi? api})
      : _sessao = sessao ?? SessaoAutenticacao.instance,
        _api = api ?? MissoesApi(sessao: sessao) {
    _sessao.addListener(_mudouSessao);
  }

  final SessaoAutenticacao _sessao;
  final MissoesApi _api;
  List<MissaoRecebida> missoes = const [];
  String? erro;
  bool carregando = false;
  bool carregou = false;
  bool get todasMissoesConcluidas =>
      carregou && missoes.isNotEmpty && quantidadeConcluida == missoes.length;
  bool _encerrado = false;
  int _versao = 0;
  Future<void>? _pendente;

  int get quantidadeConcluida {
    var quantidade = 0;
    for (final missao in missoes) {
      if (missao.concluida) quantidade++;
    }
    return quantidade;
  }

  double get progresso => missoes.isEmpty
      ? 0
      : (quantidadeConcluida / missoes.length).clamp(0.0, 1.0).toDouble();

  int get percentual => missoes.isEmpty
      ? 0
      : (quantidadeConcluida * 100 / missoes.length).floor();

  MissaoRecebida? get missaoAtual {
    for (final missao in missoes) {
      if (!missao.concluida) return missao;
    }
    return null;
  }

  bool bloqueada(int indice) {
    if (indice < 0 || indice >= missoes.length || missoes[indice].concluida) {
      return false;
    }
    final atual = missaoAtual;
    return atual != null && missoes[indice].codigo != atual.codigo;
  }

  void _mudouSessao() {
    if (_encerrado) return;
    _versao++;
    _pendente = null;
    missoes = const [];
    carregando = false;
    carregou = false;
    erro = _sessao.autenticada
        ? null
        : 'Entre novamente para consultar suas missões.';
    notifyListeners();
    if (_sessao.autenticada) carregar();
  }

  Future<void> carregar({bool atualizar = false}) {
    if (_encerrado) return Future.value();
    if (atualizar) {
      _versao++;
      _pendente = null;
    }
    if (_pendente != null) return _pendente!;
    if (!_sessao.autenticada) {
      missoes = const [];
      carregando = false;
      carregou = false;
      erro = 'Entre novamente para consultar suas missões.';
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
    try {
      final recebidas = await _api.listar();
      if (_encerrado || versao != _versao || !_sessao.autenticada) return;
      missoes = recebidas;
      carregou = true;
      erro = null;
    } catch (falha) {
      if (_encerrado || versao != _versao) return;
      missoes = const [];
      carregou = false;
      erro = falha is FalhaMissoes
          ? falha.mensagem
          : falha is FalhaAutenticacao
              ? falha.mensagem
              : 'Não foi possível carregar as missões.';
    } finally {
      if (!_encerrado && versao == _versao) {
        carregando = false;
        _pendente = null;
        notifyListeners();
      }
    }
  }

  @override
  void dispose() {
    _encerrado = true;
    _versao++;
    _sessao.removeListener(_mudouSessao);
    missoes = const [];
    super.dispose();
  }
}

class PageMissoesModel extends FlutterFlowModel<PageMissoesWidget> {
  PageMissoesModel({SessaoAutenticacao? sessao, MissoesApi? api})
      : controle = ControleMissoes(sessao: sessao, api: api);

  final ControleMissoes controle;

  @override
  void initState(BuildContext context) {}

  @override
  void dispose() => controle.dispose();
}
