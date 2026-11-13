import 'package:shelf/shelf.dart';
import 'package:shelf_router/shelf_router.dart';

import '../http/resposta_json.dart';

/// Cria a rota que verifica se a API consegue acessar o banco de dados
Router rotasIntegridade(Future<void> Function() verificarConexao) {
  final roteador = Router();
  roteador.get('/health', (Request requisicao) async {
    try {
      // Aguarda a verificação do banco antes de definir a resposta
      await verificarConexao();
      return respostaJson(200, {
        'status': 'ok',
        'message': 'API FinQuest funcionando!',
        'database': 'connected',
      });
    } catch (_) {
      return respostaJson(503, {
        'status': 'error',
        'message': 'Banco de dados indisponível',
        'database': 'disconnected',
      });
    }
  });
  return roteador;
}
