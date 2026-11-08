import 'package:finquest_servidor/configuracao/banco_de_dados.dart';
import 'package:finquest_servidor/repositorios/repositorio_metas.dart';
import 'package:test/test.dart';

// Simula fronteiras transacionais; nunca abre conexão nem executa SQL real.
class BancoTransacionalDuble implements ClienteSqlTransacional {
  final comandos = <String>[];
  final parametros = <List<Object?>>[];
  bool metaExiste = true;
  bool economiaExiste = true;
  String? falharEm;
  bool esquemaValido = true;
  String regraExclusao = 'RESTRICT';
  @override
  Future<T> emTransacao<T>(Future<T> Function(ClienteSql) acao) {
    final metaAntes = metaExiste;
    final economiaAntes = economiaExiste;
    return executarTransacaoSql(this, (comando) async {
      comandos.add(comando);
      if (comando == 'ROLLBACK') {
        metaExiste = metaAntes;
        economiaExiste = economiaAntes;
      }
    }, acao);
  }

  @override
  Future<ResultadoSql> executarInstrucaoPreparada(
    String sql,
    List<Object?> valores,
  ) async {
    comandos.add(sql);
    parametros.add(valores);
    if (falharEm != null && sql.startsWith(falharEm!))
      throw StateError('Falha simulada');
    if (sql.contains('information_schema.TABLES')) {
      return ResultadoSql(
        linhas: [
          {
            'tabela': 'metas_financeiras',
            'mecanismo': esquemaValido ? 'InnoDB' : 'MyISAM',
          },
          {'tabela': 'movimentacoes_poupanca', 'mecanismo': 'InnoDB'},
        ],
        identificadorInserido: BigInt.zero,
      );
    }
    if (sql.contains('information_schema.KEY_COLUMN_USAGE')) {
      return ResultadoSql(
        linhas: [
          {
            'tabela': 'movimentacoes_poupanca',
            'coluna': 'meta_financeira_id',
            'coluna_referenciada': 'id',
            'regra_exclusao': regraExclusao,
            'regra_atualizacao': 'CASCADE',
          },
        ],
        identificadorInserido: BigInt.zero,
      );
    }
    if (sql.startsWith('SELECT id')) {
      return ResultadoSql(
        linhas: metaExiste && valores[0] == 8 && valores[1] == 7
            ? [
                {'id': '8'},
              ]
            : [],
        identificadorInserido: BigInt.zero,
      );
    }
    if (sql.startsWith('DELETE FROM movimentacoes')) economiaExiste = false;
    if (sql.startsWith('DELETE FROM metas')) {
      if (economiaExiste)
        throw StateError('Chave estrangeira RESTRICT simulada');
      metaExiste = false;
    }
    return ResultadoSql(linhas: [], identificadorInserido: BigInt.zero);
  }
}

void main() {
  test('regra de chave estrangeira inesperada impede exclusão', () async {
    final banco = BancoTransacionalDuble()..regraExclusao = 'CASCADE';
    await expectLater(
      RepositorioMetasMySql(banco).excluir(7, 8),
      throwsStateError,
    );
    expect(banco.comandos.where((sql) => sql.startsWith('DELETE')), isEmpty);
    expect(banco.comandos.last, 'ROLLBACK');
  });
  test(
    'exclusão bloqueia meta própria, remove dependências e confirma uma vez',
    () async {
      final banco = BancoTransacionalDuble();
      await RepositorioMetasMySql(banco).excluir(7, 8);
      expect(
        banco.comandos
            .where((sql) => !sql.contains('information_schema'))
            .toList(),
        [
          'START TRANSACTION',
          'SELECT id FROM metas_financeiras WHERE id = ? AND usuario_id = ? FOR UPDATE',
          'DELETE FROM movimentacoes_poupanca WHERE meta_financeira_id = ?',
          'DELETE FROM metas_financeiras WHERE id = ? AND usuario_id = ?',
          'COMMIT',
        ],
      );
      expect(banco.parametros.skip(2).toList(), [
        [8, 7],
        [8],
        [8, 7],
      ]);
      expect(banco.metaExiste, false);
      expect(banco.economiaExiste, false);
    },
  );
  test('outra conta não executa nenhum DELETE e encerra a transação', () async {
    final banco = BancoTransacionalDuble();
    await expectLater(
      RepositorioMetasMySql(banco).excluir(9, 8),
      throwsA(isA<MetaNaoEncontrada>()),
    );
    expect(banco.metaExiste && banco.economiaExiste, true);
    expect(banco.comandos.where((sql) => sql.startsWith('DELETE')), isEmpty);
    expect(banco.comandos.last, 'ROLLBACK');
  });
  test('tabela não transacional impede qualquer exclusão', () async {
    final banco = BancoTransacionalDuble()..esquemaValido = false;
    await expectLater(
      RepositorioMetasMySql(banco).excluir(7, 8),
      throwsStateError,
    );
    expect(banco.comandos.where((sql) => sql.startsWith('DELETE')), isEmpty);
    expect(banco.metaExiste && banco.economiaExiste, true);
    expect(banco.comandos.last, 'ROLLBACK');
  });
  for (final comando in ['DELETE FROM movimentacoes', 'DELETE FROM metas']) {
    test('falha em $comando desfaz a exclusão inteira', () async {
      final banco = BancoTransacionalDuble()..falharEm = comando;
      await expectLater(
        RepositorioMetasMySql(banco).excluir(7, 8),
        throwsStateError,
      );
      expect(banco.metaExiste && banco.economiaExiste, true);
      expect(banco.comandos.last, 'ROLLBACK');
      expect(banco.comandos, isNot(contains('COMMIT')));
    });
  }
  test(
    'falha de COMMIT preserva exceção e tenta rollback sem repetir escrita',
    () async {
      final banco = BancoTransacionalDuble();
      final erro = StateError('Falha original');
      final comandos = <String>[];
      await expectLater(
        executarTransacaoSql(banco, (comando) async {
          comandos.add(comando);
          if (comando == 'COMMIT' || comando == 'ROLLBACK') throw erro;
        }, (_) async => 1),
        throwsA(same(erro)),
      );
      expect(comandos, ['START TRANSACTION', 'COMMIT', 'ROLLBACK']);
    },
  );
  test(
    'consulta recente aplica usuário, ordenação determinística e limite fixo',
    () async {
      final banco = BancoTransacionalDuble();
      expect(await RepositorioMetasMySql(banco).recentes(7), isEmpty);
      expect(banco.comandos.single, contains('WHERE m.usuario_id = ?'));
      expect(
        banco.comandos.single,
        contains('ORDER BY p.criado_em DESC, p.id DESC LIMIT 5'),
      );
      expect(banco.parametros.single, [7]);
    },
  );
}
