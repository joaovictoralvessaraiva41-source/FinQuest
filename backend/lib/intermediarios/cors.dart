import 'package:shelf/shelf.dart';

import '../http/resposta_json.dart';

/// Define quais origens podem acessar as respostas do backend pelo navegador
Middleware corsDesenvolvimento(String? origensConfiguradas) {
  const metodosPermitidos = ['GET', 'POST', 'DELETE'];
  final origens = (origensConfiguradas ?? '')
      .split(',')
      .map((origem) => origem.trim())
      .where((origem) => origem.isNotEmpty)
      .toSet();
  // Exige origens completas, sem caminhos ou parâmetros, para evitar configurações inválidas
  for (final origem in origens) {
    final endereco = Uri.tryParse(origem);
    if (endereco == null ||
        !['http', 'https'].contains(endereco.scheme) ||
        endereco.host.isEmpty ||
        endereco.userInfo.isNotEmpty ||
        endereco.path.isNotEmpty ||
        endereco.hasQuery ||
        endereco.hasFragment ||
        origem != endereco.origin) {
      throw const FormatException(
        'CORS_ALLOWED_ORIGINS deve conter origens explicitamente permitidas.',
      );
    }
  }
  return (Handler tratadorInterno) => (Request requisicao) async {
    final origem = requisicao.headers['origin'];
    if (origem == null) return tratadorInterno(requisicao);
    // Recusa origens que não foram autorizadas na configuração
    if (!origens.contains(origem)) {
      return respostaJson(
        403,
        {'message': 'Origem não permitida'},
        cabecalhos: {'vary': 'Origin'},
      );
    }
    final cabecalhos = {
      'access-control-allow-origin': origem,
      'vary': 'Origin',
    };
    if (requisicao.method == 'OPTIONS') {
      final metodo = requisicao.headers['access-control-request-method'];
      final cabecalhosSolicitados =
          (requisicao.headers['access-control-request-headers'] ?? '')
              .toLowerCase()
              .split(',')
              .map((valor) => valor.trim())
              .where((valor) => valor.isNotEmpty);
      if (!metodosPermitidos.contains(metodo) ||
          cabecalhosSolicitados.any(
            (valor) => !['authorization', 'content-type'].contains(valor),
          )) {
        return respostaJson(403, {
          'message': 'Requisição CORS não permitida',
        }, cabecalhos: cabecalhos);
      }
      return Response(
        204,
        headers: {
          ...cabecalhos,
          'access-control-allow-methods': metodosPermitidos.join(', '),
          'access-control-allow-headers': 'Authorization, Content-Type',
        },
      );
    }
    return (await tratadorInterno(requisicao)).change(headers: cabecalhos);
  };
}
