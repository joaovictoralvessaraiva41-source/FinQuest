import 'dart:io';

import 'package:finquest_servidor/configuracao/banco_de_dados.dart';
import 'package:finquest_servidor/configuracao/ambiente.dart';
import 'package:mysql_client_plus/exception.dart';

enum _EtapaDiagnostico {
  configuracao('Carregamento e validação da configuração'),
  conexaoEVerificacao(
    'Conexão MySQL (rede, autenticação ou TLS) e verificação com SELECT 1',
  ),
  listagem('Listagem das tabelas'),
  encerramento('Encerramento da conexão');

  const _EtapaDiagnostico(this.descricao);

  final String descricao;
}

//Informa o erro caso de alhum problema
void _informarFalha(Object erro, _EtapaDiagnostico etapa) {
  stderr.writeln('Etapa: ${etapa.descricao}');
  stderr.writeln('Tipo da exceção: ${erro.runtimeType}');

  if (erro is MySQLServerException) {
    stderr.writeln('Código do erro MySQL: ${erro.errorCode}');
  }

  if (erro is SocketException) {
    stderr.writeln('Etapa identificável: comunicação de rede');
    final codigo = erro.osError?.errorCode;
    if (codigo != null) stderr.writeln('Código do erro de rede: $codigo');
    stderr.writeln(
      'Causa específica indeterminada; o tipo não distingue abertura de conexão de comunicação posterior.',
    );
  } else if (erro is TlsException) {
    stderr.writeln(
      erro is HandshakeException
          ? 'Etapa identificável: negociação TLS'
          : 'Etapa identificável: negociação ou comunicação TLS',
    );
    final codigo = erro.osError?.errorCode;
    if (codigo != null)
      stderr.writeln('Código do sistema operacional TLS: $codigo');
  } else if (erro is MySQLServerException && erro.errorCode == 1045) {
    stderr.writeln('Etapa identificável: autenticação MySQL (acesso negado)');
  } else {
    stderr.writeln(
      'Causa indeterminada; o tipo e os códigos disponíveis não permitem distinguir a operação interna que falhou.',
    );
  }
}

Future<void> main() async {
  BancoDeDados? bancoDeDados;
  var etapa = _EtapaDiagnostico.configuracao;
  try {
    stdout.writeln('Etapa: ${etapa.descricao}');
    bancoDeDados = BancoDeDados(carregarAmbiente());
    stdout.writeln('Etapa concluída: ${etapa.descricao}');
    etapa = _EtapaDiagnostico.conexaoEVerificacao;
    stdout.writeln('Etapa: ${etapa.descricao}');
    await bancoDeDados.verificarConexao();
    stdout.writeln('Etapa concluída: ${etapa.descricao}');

    etapa = _EtapaDiagnostico.listagem;
    stdout.writeln('Etapa: ${etapa.descricao}');
    await bancoDeDados.listarTabelas();
    stdout.writeln('Etapa concluída: ${etapa.descricao}');
  } catch (erro) {
    _informarFalha(erro, etapa);
    exitCode = 1;
  } finally {
    if (bancoDeDados != null) {
      try {
        await bancoDeDados.fechar();
      } catch (erro) {
        // Evita que uma falha no encerramento imprima uma exceção sem filtro ou esconda o diagnóstico já apresentado para a operação anterior
        _informarFalha(erro, _EtapaDiagnostico.encerramento);
        exitCode = 1;
      }
    }
  }
}
