import 'package:mysql_client_plus/mysql_client_plus.dart';

import 'ambiente.dart';

class ResultadoSql {
  const ResultadoSql({
    required this.linhas,
    required this.identificadorInserido,
  });
  final List<Map<String, String?>> linhas;
  final BigInt identificadorInserido;
}

abstract interface class ClienteSql {
  Future<ResultadoSql> executarInstrucaoPreparada(
    String instrucaoSql,
    List<Object?> parametros,
  );
}

abstract interface class ClienteSqlTransacional implements ClienteSql {
  Future<T> emTransacao<T>(Future<T> Function(ClienteSql) acao);
}

// Os comandos são fixos. Falhas preservam a exceção original, inclusive quando
// a conexão cai durante COMMIT; nenhuma operação é repetida automaticamente.
Future<T> executarTransacaoSql<T>(
  ClienteSql cliente,
  Future<void> Function(String) controlar,
  Future<T> Function(ClienteSql) acao,
) async {
  await controlar('START TRANSACTION');
  try {
    final resultado = await acao(cliente);
    await controlar('COMMIT');
    return resultado;
  } catch (_) {
    try {
      await controlar('ROLLBACK');
    } catch (_) {}
    rethrow;
  }
}

class _ClienteTransacao implements ClienteSql {
  _ClienteTransacao(this.executar);
  final Future<ResultadoSql> Function(String, List<Object?>) executar;
  bool ativo = true;
  @override
  Future<ResultadoSql> executarInstrucaoPreparada(
    String sql,
    List<Object?> parametros,
  ) {
    if (!ativo) throw StateError('Transação encerrada.');
    return executar(sql, parametros);
  }
}

class BancoDeDados implements ClienteSqlTransacional {
  BancoDeDados(Map<String, String> ambiente)
    : _endereco = ambiente['DB_HOST'] ?? 'localhost',
      _porta = lerPorta(ambiente, 'DB_PORT', 3306),
      _usuario = ambiente['DB_USER'] ?? 'finquest_app',
      _senha = _senhaObrigatoria(ambiente),
      _nomeBanco = ambiente['DB_NAME'] ?? 'finquest_BD';

  final String _endereco;
  final int _porta;
  final String _usuario;
  final String _senha;
  final String _nomeBanco;
  MySQLConnection? _conexao;
  Future<void> _operacaoPendente = Future<void>.value();
  bool _fechado = false;

  static String _senhaObrigatoria(Map<String, String> ambiente) {
    if (!ambiente.containsKey('DB_PASSWORD')) {
      throw const FormatException('DB_PASSWORD deve ser configurada.');
    }
    return ambiente['DB_PASSWORD']!;
  }

  // Uma única conexão reutilizável é suficiente para este MVP. A serialização das
  // operações impede consultas simultâneas no mesmo canal de comunicação MySQL.
  Future<TipoResultado> _serializar<TipoResultado>(
    Future<TipoResultado> Function() acao,
  ) {
    final resultado = _operacaoPendente.then((_) => acao());
    _operacaoPendente = resultado.then<void>(
      (_) {},
      onError: (Object _, StackTrace rastreamentoIgnorado) {},
    );
    return resultado;
  }

  Future<MySQLConnection> _conectar() async {
    if (_fechado)
      throw StateError('A conexão com o banco de dados está fechada.');
    if (_conexao?.connected == true) return _conexao!;
    final conexao = await MySQLConnection.createConnection(
      host: _endereco,
      port: _porta,
      userName: _usuario,
      password: _senha,
      databaseName: _nomeBanco,
    );
    _conexao = conexao;
    await conexao.connect(timeoutMs: 5000);
    return conexao;
  }

  Future<TipoResultado> _comConexao<TipoResultado>(
    Future<TipoResultado> Function(MySQLConnection) consulta,
  ) => _serializar(() async {
    try {
      return await consulta(await _conectar());
    } catch (_) {
      await _desconectar();
      rethrow;
    }
  });

  // Instruções nunca são repetidas automaticamente: um INSERT pode ter sido confirmado
  // mesmo que a conexão tenha sido perdida antes do recebimento da resposta.
  @override
  Future<ResultadoSql> executarInstrucaoPreparada(
    String instrucaoSql,
    List<Object?> parametros,
  ) => _comConexao(
    (conexao) => _executarNaConexao(conexao, instrucaoSql, parametros),
  );

  Future<ResultadoSql> _executarNaConexao(
    MySQLConnection conexao,
    String instrucaoSql,
    List<Object?> parametros,
  ) async {
    final instrucao = await conexao.prepare(instrucaoSql);
    try {
      final resultado = await instrucao.execute(parametros);
      return ResultadoSql(
        linhas: resultado.rows
            .map(
              (linha) => linha.assoc().map(
                (chave, valor) => MapEntry(chave, valor as String?),
              ),
            )
            .toList(),
        identificadorInserido: resultado.lastInsertID,
      );
    } finally {
      if (conexao.connected) await instrucao.deallocate();
    }
  }

  @override
  Future<T> emTransacao<T>(Future<T> Function(ClienteSql) acao) => _comConexao((
    conexao,
  ) async {
    // A fila abrange toda a transação. O cliente interno usa a mesma conexão
    // sem entrar novamente na fila, evitando intercalação e bloqueio mútuo.
    final cliente = _ClienteTransacao(
      (sql, parametros) => _executarNaConexao(conexao, sql, parametros),
    );
    try {
      return await executarTransacaoSql(cliente, (comando) async {
        await conexao.execute(comando);
      }, acao);
    } finally {
      cliente.ativo = false;
    }
  });

  Future<void> verificarConexao() => _comConexao((conexao) async {
    final resultado = await conexao.execute('SELECT 1');
    if (resultado.rows.length != 1 || resultado.rows.first.colAt(0) != '1') {
      throw StateError(
        'Resultado inesperado na consulta de verificação de integridade.',
      );
    }
  });

  Future<List<String>> listarTabelas() => _comConexao((conexao) async {
    final resultado = await conexao.execute('SHOW TABLES');
    return resultado.rows
        .map<String>((linha) => linha.colAt(0) as String)
        .toList();
  });

  Future<void> _desconectar() async {
    final conexao = _conexao;
    _conexao = null;
    if (conexao?.connected == true) await conexao!.close();
  }

  Future<void> fechar() => _serializar(() async {
    _fechado = true;
    await _desconectar();
  });
}
