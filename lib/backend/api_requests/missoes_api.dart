import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../configuracao_api.dart';
import '../sessao_autenticacao.dart';
import 'api_manager.dart';
import 'autenticacao_api.dart';

class FalhaMissoes implements Exception {
  const FalhaMissoes(this.mensagem);

  final String mensagem;
}

class MissaoRecebida {
  const MissaoRecebida({
    required this.id,
    required this.codigo,
    required this.titulo,
    required this.descricao,
    required this.ordemExibicao,
    required this.pontosRecompensa,
    required this.concluidoEm,
    required this.pontosObtidos,
  });

  final int id;
  final String codigo;
  final String titulo;
  final String? descricao;
  final int ordemExibicao;
  final int pontosRecompensa;
  final String? concluidoEm;
  final int pontosObtidos;

  bool get concluida => concluidoEm != null;

  static MissaoRecebida ler(dynamic valor) {
    if (valor is! Map<String, dynamic> ||
        valor['id'] is! int ||
        (valor['id'] as int) <= 0 ||
        valor['code'] is! String ||
        (valor['code'] as String).trim().isEmpty ||
        valor['title'] is! String ||
        (valor['title'] as String).trim().isEmpty ||
        (valor['description'] != null && valor['description'] is! String) ||
        valor['display_order'] is! int ||
        (valor['display_order'] as int) < 0 ||
        valor['reward_points'] is! int ||
        (valor['reward_points'] as int) < 0 ||
        valor['points_earned'] is! int ||
        (valor['points_earned'] as int) < 0) {
      throw const FalhaMissoes('Resposta de missões inválida.');
    }
    final concluidoEm = valor['completed_at'];
    if (concluidoEm != null &&
        (concluidoEm is! String || DateTime.tryParse(concluidoEm) == null)) {
      throw const FalhaMissoes('Resposta de missões inválida.');
    }
    return MissaoRecebida(
      id: valor['id'] as int,
      codigo: valor['code'] as String,
      titulo: valor['title'] as String,
      descricao: valor['description'] as String?,
      ordemExibicao: valor['display_order'] as int,
      pontosRecompensa: valor['reward_points'] as int,
      concluidoEm: concluidoEm as String?,
      pontosObtidos: valor['points_earned'] as int,
    );
  }
}

class ConclusaoMissaoRecebida {
  const ConclusaoMissaoRecebida({
    required this.codigo,
    required this.titulo,
    required this.pontosObtidos,
    required this.concluidoEm,
  });

  final String codigo;
  final String titulo;
  final int pontosObtidos;
  final String concluidoEm;

  static ConclusaoMissaoRecebida ler(dynamic valor) {
    if (valor is! Map<String, dynamic> ||
        valor['code'] is! String ||
        (valor['code'] as String).trim().isEmpty ||
        valor['title'] is! String ||
        (valor['title'] as String).trim().isEmpty ||
        valor['points_earned'] is! int ||
        (valor['points_earned'] as int) < 0 ||
        valor['completed_at'] is! String ||
        DateTime.tryParse(valor['completed_at'] as String) == null) {
      throw const FalhaMissoes('Resposta de conclusão inválida.');
    }
    return ConclusaoMissaoRecebida(
      codigo: valor['code'] as String,
      titulo: valor['title'] as String,
      pontosObtidos: valor['points_earned'] as int,
      concluidoEm: valor['completed_at'] as String,
    );
  }
}

class _ClienteMissoes extends http.BaseClient {
  _ClienteMissoes(this.cliente);

  final http.Client cliente;

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) {
    request.followRedirects = false;
    return cliente.send(request);
  }

  @override
  void close() => cliente.close();
}

class MissoesApi {
  MissoesApi({SessaoAutenticacao? sessao, this.cliente, this.enderecoBase})
      : sessao = sessao ?? SessaoAutenticacao.instance;

  final SessaoAutenticacao sessao;
  final http.Client? cliente;
  final Uri? enderecoBase;

  Future<List<MissaoRecebida>> listar() =>
      sessao.executarAutenticada((token) async {
        final transporte = _ClienteMissoes(cliente ?? ApiManager.getClient());
        try {
          final base = ConfiguracaoApi.validar(
            (enderecoBase ?? ConfiguracaoApi.enderecoBase).toString(),
          );
          final resposta = await ApiManager.instance
              .makeApiCall(
                callName: 'FinQuestMissoes',
                apiUrl: base.resolve('/missions').toString(),
                callType: ApiCallType.GET,
                headers: {
                  'Accept': 'application/json',
                  'Authorization': 'Bearer $token',
                },
                bodyType: BodyType.NONE,
                decodeUtf8: true,
                cache: false,
                client: transporte,
              )
              .timeout(const Duration(seconds: 15));
          if (resposta.statusCode == 401) {
            throw const FalhaAutenticacao(
              'Sessão inválida. Entre novamente.',
              codigoHttp: 401,
            );
          }
          if (resposta.statusCode != 200) {
            throw FalhaMissoes(switch (resposta.statusCode) {
              403 => 'Acesso à API não permitido nesta origem.',
              _ => 'Não foi possível carregar as missões.',
            });
          }
          if (resposta.jsonBody is! Map<String, dynamic>) {
            throw const FalhaMissoes('Resposta de missões inválida.');
          }
          final dados = (resposta.jsonBody as Map<String, dynamic>)['missions'];
          if (dados is! List) {
            throw const FalhaMissoes('Resposta de missões inválida.');
          }
          final missoes = dados.map(MissaoRecebida.ler).toList();
          if (missoes.map((m) => m.id).toSet().length != missoes.length ||
              missoes.map((m) => m.codigo).toSet().length != missoes.length) {
            throw const FalhaMissoes('Resposta de missões inválida.');
          }
          missoes.sort((a, b) {
            final ordem = a.ordemExibicao.compareTo(b.ordemExibicao);
            return ordem == 0 ? a.id.compareTo(b.id) : ordem;
          });
          return List.unmodifiable(missoes);
        } on FalhaMissoes {
          rethrow;
        } on FalhaAutenticacao {
          rethrow;
        } catch (_) {
          throw const FalhaMissoes('Não foi possível carregar as missões.');
        } finally {
          if (cliente == null) transporte.close();
        }
      });

  Future<ConclusaoMissaoRecebida> concluir(
    String codigo,
    List<String> respostas,
  ) =>
      sessao.executarAutenticada((token) async {
        final transporte = _ClienteMissoes(cliente ?? ApiManager.getClient());
        try {
          final base = ConfiguracaoApi.validar(
            (enderecoBase ?? ConfiguracaoApi.enderecoBase).toString(),
          );
          final resposta = await ApiManager.instance
              .makeApiCall(
                callName: 'FinQuestConcluirMissao',
                apiUrl: base.resolve('/missions/$codigo/complete').toString(),
                callType: ApiCallType.POST,
                headers: {
                  'Accept': 'application/json',
                  'Authorization': 'Bearer $token',
                },
                body: jsonEncode({'answers': respostas}),
                bodyType: BodyType.JSON,
                encodeBodyUtf8: true,
                decodeUtf8: true,
                cache: false,
                client: transporte,
              )
              .timeout(const Duration(seconds: 15));
          if (resposta.statusCode == 401) {
            throw const FalhaAutenticacao(
              'Sessão inválida. Entre novamente.',
              codigoHttp: 401,
            );
          }
          if (resposta.statusCode != 200) {
            throw FalhaMissoes(switch (resposta.statusCode) {
              400 => 'Resposta incorreta. Tente novamente.',
              403 => 'Esta missão ainda está bloqueada.',
              404 => 'Missão não encontrada.',
              409 => 'Esta missão já foi concluída.',
              _ => 'Não foi possível concluir a missão.',
            });
          }
          if (resposta.jsonBody is! Map<String, dynamic>) {
            throw const FalhaMissoes('Resposta de conclusão inválida.');
          }
          return ConclusaoMissaoRecebida.ler(
            (resposta.jsonBody as Map<String, dynamic>)['mission'],
          );
        } on FalhaMissoes {
          rethrow;
        } on FalhaAutenticacao {
          rethrow;
        } catch (_) {
          throw const FalhaMissoes('Não foi possível concluir a missão.');
        } finally {
          if (cliente == null) transporte.close();
        }
      });
}
