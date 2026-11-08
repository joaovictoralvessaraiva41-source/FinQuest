import 'package:shelf/shelf.dart';
import 'package:shelf_router/shelf_router.dart';

import 'intermediarios/cors.dart';
import 'rotas/rotas_autenticacao.dart';
import 'rotas/rotas_integridade.dart';
import 'servicos/servico_autenticacao.dart';
import 'repositorios/repositorio_metas.dart';
import 'rotas/rotas_metas.dart';

Handler criarAplicacao({
  required ServicoAutenticacao autenticacao,
  required Future<void> Function() verificarConexao,
  String? origensCorsPermitidas,
  RepositorioMetas? metas,
}) {
  final roteador = Router()
    ..mount('/', rotasIntegridade(verificarConexao).call)
    ..mount('/', rotasAutenticacao(autenticacao).call);
  if (metas != null) roteador.mount('/', rotasMetas(metas, autenticacao).call);
  return const Pipeline()
      .addMiddleware(corsDesenvolvimento(origensCorsPermitidas))
      .addHandler(roteador.call);
}
