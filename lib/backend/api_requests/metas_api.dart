import 'dart:async';
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../configuracao_api.dart';
import '../sessao_autenticacao.dart';
import 'api_manager.dart';
import 'autenticacao_api.dart';

class FalhaMetas implements Exception {
  const FalhaMetas(this.mensagem);
  final String mensagem;
}

/// Conversão sem ponto flutuante; aceita apenas o formato monetário da interface.
String valorDecimalBrasileiro(String valor) {
  if (!RegExp(r'^(?:\d+|\d{1,3}(?:\.\d{3})+)(?:,\d{1,2})?$').hasMatch(valor)) {
    throw const FalhaMetas('Informe um valor em reais válido.');
  }
  final partes = valor.replaceAll('.', '').split(',');
  final inteiro = int.tryParse(partes[0]);
  if (inteiro == null || inteiro > 9999999999) {
    throw const FalhaMetas('Valor acima do limite permitido.');
  }
  final fracao = partes.length == 1 ? '00' : partes[1].padRight(2, '0');
  if (inteiro == 0 && fracao == '00') {
    throw const FalhaMetas('Informe um valor maior que zero.');
  }
  return '$inteiro.$fracao';
}

String formatarDinheiro(String valor) {
  final partes = valor.split('.');
  final inteiro = partes.first
      .replaceAllMapped(RegExp(r'(\d)(?=(\d{3})+$)'), (m) => '${m[1]}.');
  return 'R\$ $inteiro,${partes.length == 2 ? partes[1] : '00'}';
}

class MetaRecebida {
  MetaRecebida._(this.dados, this.historico);
  final Map<String, dynamic> dados;
  final List<Map<String, dynamic>> historico;
  int get id => dados['id'] as int;
  String get titulo => dados['title'] as String;
  String get categoria => dados['category'] as String? ?? 'Não informada';
  String dinheiro(String campo) => formatarDinheiro(dados[campo] as String);
  double get progresso => (dados['progress_percent'] as num).toDouble();
  bool get concluida => dados['completed'] as bool;
  String get prazo => dados['deadline_months'] == null
      ? 'Não informado'
      : '${dados['deadline_months']} meses';
  String get mensal => dados['monthly_amount'] == null
      ? 'Não informado'
      : dinheiro('monthly_amount');

  static MetaRecebida ler(dynamic valor, {bool detalhes = true}) {
    if (valor is! Map<String, dynamic> ||
        valor['id'] is! int ||
        valor['id'] <= 0 ||
        valor['title'] is! String ||
        (valor['title'] as String).trim().isEmpty ||
        (valor['category'] != null && valor['category'] is! String) ||
        (valor['deadline_months'] != null &&
            (valor['deadline_months'] is! int ||
                valor['deadline_months'] <= 0)) ||
        valor['completed'] is! bool ||
        valor['progress_percent'] is! num ||
        !(valor['progress_percent'] as num).isFinite ||
        valor['progress_percent'] < 0 ||
        valor['progress_percent'] > 100) {
      throw const FalhaMetas('Resposta de metas inválida.');
    }
    for (final campo in [
      'target_amount',
      'saved_amount',
      'remaining_amount',
      'monthly_amount'
    ]) {
      if (campo == 'monthly_amount' && valor[campo] == null) continue;
      if (valor[campo] is! String ||
          !RegExp(r'^\d+\.\d{2}$').hasMatch(valor[campo] as String)) {
        throw const FalhaMetas('Resposta financeira inválida.');
      }
    }
    final historico = <Map<String, dynamic>>[];
    if (detalhes) {
      if (valor['savings'] is! List) {
        throw const FalhaMetas('Histórico inválido.');
      }
      for (final item in valor['savings'] as List) {
        if (item is! Map<String, dynamic> ||
            item['id'] is! int ||
            item['id'] <= 0 ||
            item['amount'] is! String ||
            !RegExp(r'^\d+\.\d{2}$').hasMatch(item['amount'] as String) ||
            item['created_at'] is! String ||
            DateTime.tryParse(item['created_at'] as String) == null) {
          throw const FalhaMetas('Histórico inválido.');
        }
        historico.add(item);
      }
    }
    return MetaRecebida._(valor, historico);
  }
}

class EconomiaRecenteRecebida {
  EconomiaRecenteRecebida(
      this.id, this.metaId, this.titulo, this.valor, this.data);
  final int id;
  final int metaId;
  final String titulo;
  final String valor;
  final DateTime data;
  static EconomiaRecenteRecebida ler(dynamic item) {
    if (item is! Map ||
        item['id'] is! int ||
        item['id'] <= 0 ||
        item['goal_id'] is! int ||
        item['goal_id'] <= 0 ||
        item['goal_title'] is! String ||
        (item['goal_title'] as String).trim().isEmpty ||
        item['amount'] is! String ||
        !RegExp(r'^\d+\.\d{2}$').hasMatch(item['amount'] as String) ||
        item['created_at'] is! String ||
        DateTime.tryParse(item['created_at'] as String) == null) {
      throw const FalhaMetas('Resposta de economias inválida.');
    }
    return EconomiaRecenteRecebida(
        item['id'] as int,
        item['goal_id'] as int,
        item['goal_title'] as String,
        item['amount'] as String,
        DateTime.parse(item['created_at'] as String));
  }
}

class _ClienteMetas extends http.BaseClient {
  _ClienteMetas(this.cliente);
  final http.Client cliente;
  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) {
    request.followRedirects = false;
    return cliente.send(request);
  }

  @override
  void close() => cliente.close();
}

class MetasApi {
  MetasApi({SessaoAutenticacao? sessao, this.cliente, this.enderecoBase})
      : sessao = sessao ?? SessaoAutenticacao.instance;
  final SessaoAutenticacao sessao;
  final http.Client? cliente;
  final Uri? enderecoBase;

  Future<Map<String, dynamic>> _chamar(String caminho,
          {Map<String, Object>? corpo, bool excluir = false}) =>
      sessao.executarAutenticada((token) async {
        final transporte = _ClienteMetas(cliente ?? ApiManager.getClient());
        try {
          final base = ConfiguracaoApi.validar(
              (enderecoBase ?? ConfiguracaoApi.enderecoBase).toString());
          final resposta = await ApiManager.instance
              .makeApiCall(
                callName: 'FinQuestMetas',
                apiUrl: base.resolve(caminho).toString(),
                callType: excluir
                    ? ApiCallType.DELETE
                    : corpo == null
                        ? ApiCallType.GET
                        : ApiCallType.POST,
                headers: {
                  'Accept': 'application/json',
                  'Authorization': 'Bearer $token'
                },
                body: corpo == null ? null : jsonEncode(corpo),
                bodyType: corpo == null ? BodyType.NONE : BodyType.JSON,
                encodeBodyUtf8: true,
                decodeUtf8: true,
                cache: false,
                client: transporte,
              )
              .timeout(const Duration(seconds: 15));
          if (resposta.statusCode == 401) {
            throw const FalhaAutenticacao('Sessão inválida. Entre novamente.',
                codigoHttp: 401);
          }
          if (resposta.statusCode != (excluir || corpo == null ? 200 : 201)) {
            throw FalhaMetas(switch (resposta.statusCode) {
              400 => 'Confira os dados informados.',
              404 => 'Meta não encontrada.',
              409 => 'Já existe uma meta com esse título.',
              403 => 'Acesso à API não permitido nesta origem.',
              _ => excluir
                  ? 'Não foi possível confirmar a exclusão. Confira os dados antes de tentar novamente.'
                  : corpo == null
                      ? 'Não foi possível carregar as metas.'
                      : 'Não foi possível confirmar a operação. Confira os dados antes de tentar novamente.',
            });
          }
          if (resposta.jsonBody is! Map<String, dynamic>) {
            throw const FalhaMetas('Resposta de metas inválida.');
          }
          return resposta.jsonBody as Map<String, dynamic>;
        } on FalhaMetas {
          rethrow;
        } on FalhaAutenticacao {
          rethrow;
        } catch (_) {
          throw const FalhaMetas(
              'Não foi possível confirmar a operação. Confira os dados antes de tentar novamente.');
        } finally {
          if (cliente == null) transporte.close();
        }
      });

  Future<MetaRecebida> criar(
          String titulo, String categoria, String valor, int prazo) async =>
      MetaRecebida.ler((await _chamar('/goals', corpo: {
        'title': titulo.trim(),
        'category': categoria,
        'target_amount': valorDecimalBrasileiro(valor),
        'deadline_months': prazo
      }))['goal']);
  Future<List<MetaRecebida>> listar() async {
    final dados = (await _chamar('/goals'))['goals'];
    if (dados is! List) throw const FalhaMetas('Resposta de metas inválida.');
    return dados
        .map((item) => MetaRecebida.ler(item, detalhes: false))
        .toList();
  }

  Future<List<EconomiaRecenteRecebida>> recentes() async {
    final dados = (await _chamar('/savings/recent'))['savings'];
    if (dados is! List || dados.length > 5) {
      throw const FalhaMetas('Resposta de economias inválida.');
    }
    return dados.map(EconomiaRecenteRecebida.ler).toList();
  }

  Future<void> excluir(int id) async {
    await _chamar('/goals/${_id(id)}', excluir: true);
  }

  String _id(int id) {
    if (id <= 0) throw const FalhaMetas('Meta inválida.');
    return '$id';
  }

  Future<MetaRecebida> detalhar(int id) async =>
      MetaRecebida.ler((await _chamar('/goals/${_id(id)}'))['goal']);
  Future<MetaRecebida> economizar(int id, String valor) async =>
      MetaRecebida.ler((await _chamar('/goals/${_id(id)}/savings',
          corpo: {'amount': valorDecimalBrasileiro(valor)}))['goal']);
}
