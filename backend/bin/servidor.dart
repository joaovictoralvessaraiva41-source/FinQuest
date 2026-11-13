import 'dart:async';
import 'dart:io';

import 'package:finquest_servidor/configuracao/banco_de_dados.dart';
import 'package:finquest_servidor/configuracao/ambiente.dart';
import 'package:finquest_servidor/aplicacao.dart';
import 'package:finquest_servidor/repositorios/repositorio_missoes.dart';
import 'package:finquest_servidor/repositorios/repositorio_usuarios.dart';
import 'package:finquest_servidor/repositorios/repositorio_metas.dart';
import 'package:finquest_servidor/servicos/servico_autenticacao.dart';
import 'package:finquest_servidor/servicos/servico_token.dart';
import 'package:shelf/shelf_io.dart' as servidorHttp;

Future<void> main() async {
  BancoDeDados? bancoDeDados;
  HttpServer? servidor;
  final assinaturas = <StreamSubscription<ProcessSignal>>[];
  try {
    final ambiente = carregarAmbiente();
    final porta = lerPorta(ambiente, 'PORT', 3000);
    final sessoes = ServicoSessoes();
    final banco = BancoDeDados(ambiente);
    bancoDeDados = banco;
    servidor = await servidorHttp.serve(
      criarAplicacao(
        autenticacao: ServicoAutenticacao(
          RepositorioUsuariosMySql(banco),
          sessoes,
        ),
        verificarConexao: banco.verificarConexao,
        metas: RepositorioMetasMySql(banco),
        missoes: RepositorioMissoesMySql(banco),
        origensCorsPermitidas: ambiente['CORS_ALLOWED_ORIGINS'],
      ),
      InternetAddress.loopbackIPv4,
      porta,
    );
    stdout.writeln(
      'Servidor FinQuest em execução: http://localhost:${servidor.port}/health',
    );

    final encerrado = Completer<void>();
    void encerrar(ProcessSignal _) {
      if (!encerrado.isCompleted) encerrado.complete();
    }

    assinaturas.add(ProcessSignal.sigint.watch().listen(encerrar));
    if (!Platform.isWindows) {
      assinaturas.add(ProcessSignal.sigterm.watch().listen(encerrar));
    }
    await encerrado.future;
  } on SocketException {
    stderr.writeln(
      'Não foi possível abrir a porta. Verifique PORT; tente 3001.',
    );
    exitCode = 1;
  } catch (_) {
    stderr.writeln('Falha ao iniciar o backend. Verifique a configuração.');
    exitCode = 1;
  } finally {
    for (final assinatura in assinaturas) {
      await assinatura.cancel();
    }
    await servidor?.close();
    await bancoDeDados?.fechar();
  }
}
