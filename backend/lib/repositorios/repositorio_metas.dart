import 'package:mysql_client_plus/exception.dart';

import '../configuracao/banco_de_dados.dart';
import '../modelos/meta_financeira.dart';

class MetaNaoEncontrada implements Exception {}

class MetaDuplicada implements Exception {}

/// Define as operações disponíveis para as metas financeiras
abstract interface class RepositorioMetas {
  Future<int> criar(
    int usuario,
    String titulo,
    String categoria,
    int valor,
    int prazo,
  );
  Future<List<MetaFinanceira>> listar(int usuario);
  Future<MetaFinanceira> detalhar(int usuario, int meta);
  Future<void> economizar(int usuario, int meta, int valor);
  Future<List<EconomiaRecente>> recentes(int usuario);
  Future<void> excluir(int usuario, int meta);
}

/// Consulta e atualiza as metas financeiras no banco de dados MySQL
class RepositorioMetasMySql implements RepositorioMetas {
  RepositorioMetasMySql(this._banco);
  final ClienteSql _banco;
  static const limiteRecentes = 5;

  @override
  Future<List<EconomiaRecente>> recentes(int usuario) async {
    final resultado = await _banco.executarInstrucaoPreparada(
      '''SELECT p.id, p.meta_financeira_id, m.titulo, p.valor, p.criado_em
      FROM movimentacoes_poupanca p JOIN metas_financeiras m ON m.id = p.meta_financeira_id
      WHERE m.usuario_id = ? ORDER BY p.criado_em DESC, p.id DESC LIMIT $limiteRecentes''',
      [usuario],
    );
    return resultado.linhas
        .map(
          (linha) => EconomiaRecente(
            _mapearEconomia(linha),
            int.parse(linha['meta_financeira_id']!),
            linha['titulo']!,
          ),
        )
        .toList();
  }

  @override
  Future<void> excluir(int usuario, int meta) async {
    final banco = _banco;
    if (banco is! ClienteSqlTransacional)
      throw StateError('Transação obrigatória.');
    await banco.emTransacao((cliente) async {
      // Confere a estrutura do banco antes de excluir a meta.
      await _verificarEstruturaParaExclusao(cliente);
      final resultado = await cliente.executarInstrucaoPreparada(
        'SELECT id FROM metas_financeiras WHERE id = ? AND usuario_id = ? FOR UPDATE',
        [meta, usuario],
      );
      if (resultado.linhas.isEmpty) throw MetaNaoEncontrada();
      // Mantém a meta bloqueada até o fim da transação.
      await cliente.executarInstrucaoPreparada(
        'DELETE FROM movimentacoes_poupanca WHERE meta_financeira_id = ?',
        [meta],
      );
      await cliente.executarInstrucaoPreparada(
        'DELETE FROM metas_financeiras WHERE id = ? AND usuario_id = ?',
        [meta, usuario],
      );
    });
  }

  Future<void> _verificarEstruturaParaExclusao(ClienteSql cliente) async {
    final tabelas = await cliente.executarInstrucaoPreparada(
      '''SELECT TABLE_NAME AS tabela, ENGINE AS mecanismo
        FROM information_schema.TABLES WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME IN (?, ?)''',
      ['metas_financeiras', 'movimentacoes_poupanca'],
    );
    if (tabelas.linhas.length != 2 ||
        tabelas.linhas.any(
          (linha) => linha['mecanismo']?.toUpperCase() != 'INNODB',
        )) {
      throw StateError('A exclusão exige tabelas transacionais InnoDB.');
    }
    final relacoes = await cliente.executarInstrucaoPreparada(
      '''SELECT k.TABLE_NAME AS tabela, k.COLUMN_NAME AS coluna,
        k.REFERENCED_COLUMN_NAME AS coluna_referenciada, r.DELETE_RULE AS regra_exclusao, r.UPDATE_RULE AS regra_atualizacao
        FROM information_schema.KEY_COLUMN_USAGE k JOIN information_schema.REFERENTIAL_CONSTRAINTS r
        ON r.CONSTRAINT_SCHEMA = k.CONSTRAINT_SCHEMA AND r.CONSTRAINT_NAME = k.CONSTRAINT_NAME AND r.TABLE_NAME = k.TABLE_NAME
        WHERE k.REFERENCED_TABLE_SCHEMA = DATABASE() AND k.REFERENCED_TABLE_NAME = ?''',
      ['metas_financeiras'],
    );
    if (relacoes.linhas.length != 1 ||
        relacoes.linhas.single['tabela'] != 'movimentacoes_poupanca' ||
        relacoes.linhas.single['coluna'] != 'meta_financeira_id' ||
        relacoes.linhas.single['coluna_referenciada'] != 'id' ||
        relacoes.linhas.single['regra_exclusao'] != 'RESTRICT' ||
        relacoes.linhas.single['regra_atualizacao'] != 'CASCADE') {
      throw StateError('Relacionamentos diferentes do esquema esperado.');
    }
  }

  static const _consultaListagem =
      '''SELECT m.id, m.titulo, m.categoria, m.valor_meta, m.prazo_meses,
    COALESCE((SELECT SUM(p.valor) FROM movimentacoes_poupanca p
    WHERE p.meta_financeira_id = m.id), 0) AS total_economizado
    FROM metas_financeiras m WHERE m.usuario_id = ?''';

  static const _consultaDetalhe =
      '''SELECT m.id, m.titulo, m.categoria, m.valor_meta, m.prazo_meses
    FROM metas_financeiras m WHERE m.usuario_id = ? AND m.id = ? LIMIT 1''';

  @override
  Future<int> criar(
    int usuario,
    String titulo,
    String categoria,
    int valor,
    int prazo,
  ) async {
    try {
      final resultado = await _banco.executarInstrucaoPreparada(
        'INSERT INTO metas_financeiras (usuario_id, titulo, categoria, valor_meta, prazo_meses) VALUES (?, ?, ?, ?, ?)',
        [usuario, titulo, categoria, decimalCentavos(valor), prazo],
      );
      return int.parse(resultado.identificadorInserido.toString());
    } on MySQLServerException catch (erro) {
      if (erro.errorCode == 1062) throw MetaDuplicada();
      rethrow;
    }
  }

  @override
  Future<List<MetaFinanceira>> listar(int usuario) async {
    final resultado = await _banco.executarInstrucaoPreparada(
      '$_consultaListagem ORDER BY m.id DESC',
      [usuario],
    );
    return resultado.linhas.map((linha) => _mapear(linha)).toList();
  }

  @override
  Future<MetaFinanceira> detalhar(int usuario, int meta) async {
    final resultado = await _banco.executarInstrucaoPreparada(
      _consultaDetalhe,
      [usuario, meta],
    );
    if (resultado.linhas.isEmpty) throw MetaNaoEncontrada();
    final movimentos = await _banco.executarInstrucaoPreparada(
      '''SELECT p.id, p.valor, p.criado_em
      FROM movimentacoes_poupanca p JOIN metas_financeiras m ON m.id = p.meta_financeira_id
      WHERE m.usuario_id = ? AND m.id = ? ORDER BY p.criado_em DESC, p.id DESC''',
      [usuario, meta],
    );
    final historico = movimentos.linhas.map(_mapearEconomia).toList();
    // Calcula o total com os mesmos dados usados no histórico.
    var totalEconomizado = 0;
    for (final economia in historico) {
      totalEconomizado += economia.centavos;
    }
    return _mapear(
      resultado.linhas.first,
      historico: historico,
      total: totalEconomizado,
    );
  }

  @override
  Future<void> economizar(int usuario, int meta, int valor) async {
    // Só registra a economia se a meta pertencer ao usuário
    final resultado = await _banco.executarInstrucaoPreparada(
      '''INSERT INTO movimentacoes_poupanca (meta_financeira_id, valor)
      SELECT id, ? FROM metas_financeiras WHERE id = ? AND usuario_id = ?''',
      [decimalCentavos(valor), meta, usuario],
    );
    if (resultado.identificadorInserido == BigInt.zero)
      throw MetaNaoEncontrada();
  }

  MetaFinanceira _mapear(
    Map<String, String?> linha, {
    List<EconomiaMeta> historico = const [],
    int? total,
  }) => MetaFinanceira(
    identificador: int.parse(linha['id']!),
    titulo: linha['titulo']!,
    categoria: linha['categoria'],
    valorMeta: lerCentavos(linha['valor_meta']),
    prazoMeses: int.tryParse(linha['prazo_meses'] ?? ''),
    totalEconomizado: total ?? _lerTotal(linha['total_economizado']!),
    historico: historico,
  );

  EconomiaMeta _mapearEconomia(Map<String, String?> linha) => EconomiaMeta(
    int.parse(linha['id']!),
    lerCentavos(linha['valor']),
    linha['criado_em']!,
  );

  int _lerTotal(String valor) {
    // O total pode ser maior que o valor permitido em uma única movimentação.
    if (!RegExp(r'^\d+(?:\.\d{1,2})?$').hasMatch(valor))
      throw StateError('Total inválido.');
    final partes = valor.split('.');
    return int.parse(partes[0]) * 100 +
        int.parse(partes.length == 1 ? '0' : partes[1].padRight(2, '0'));
  }
}
