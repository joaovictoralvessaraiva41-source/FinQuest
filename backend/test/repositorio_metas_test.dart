import 'package:finquest_servidor/configuracao/banco_de_dados.dart';
import 'package:finquest_servidor/repositorios/repositorio_metas.dart';
import 'package:test/test.dart';

class SqlMetasDuble implements ClienteSql {
  final consultas = <({String sql, List<Object?> parametros})>[];
  final respostas = <ResultadoSql>[];
  @override
  Future<ResultadoSql> executarInstrucaoPreparada(
    String sql,
    List<Object?> parametros,
  ) async {
    consultas.add((sql: sql, parametros: parametros));
    return respostas.removeAt(0);
  }
}

void main() {
  test('SQL de criação mantém dados separados dos identificadores', () async {
    final banco = SqlMetasDuble()
      ..respostas.add(
        ResultadoSql(linhas: [], identificadorInserido: BigInt.one),
      );
    final repositorio = RepositorioMetasMySql(banco);
    const titulo = "Meta'); SELECT segredo; --";
    expect(await repositorio.criar(7, titulo, 'Outros', 12345, 6), 1);
    expect(banco.consultas.single.sql, isNot(contains(titulo)));
    expect(banco.consultas.single.parametros, [
      7,
      titulo,
      'Outros',
      '123.45',
      6,
    ]);
  });
  test('inclusão condicionada ao proprietário não adiciona movimento de outra conta', () async {
    final banco = SqlMetasDuble()
      ..respostas.add(
        ResultadoSql(linhas: [], identificadorInserido: BigInt.zero),
      );
    await expectLater(
      RepositorioMetasMySql(banco).economizar(7, 8, 10),
      throwsA(isA<MetaNaoEncontrada>()),
    );
    expect(
      banco.consultas.single.sql,
      contains('WHERE id = ? AND usuario_id = ?'),
    );
    expect(banco.consultas.single.parametros, ['0.10', 8, 7]);
  });
  test('detalhes calculam total do mesmo histórico e filtram usuário nas duas consultas', () async {
    final banco = SqlMetasDuble()
      ..respostas.addAll([
        ResultadoSql(
          linhas: [
            {
              'id': '8',
              'titulo': 'Meta',
              'categoria': 'Outros',
              'valor_meta': '10.00',
              'prazo_meses': '3',
              'total_economizado': '0.00',
            },
          ],
          identificadorInserido: BigInt.zero,
        ),
        ResultadoSql(
          linhas: [
            {'id': '2', 'valor': '0.20', 'criado_em': '2030-01-02 10:00:00'},
            {'id': '1', 'valor': '0.10', 'criado_em': '2030-01-01 10:00:00'},
          ],
          identificadorInserido: BigInt.zero,
        ),
      ]);
    final meta = await RepositorioMetasMySql(banco).detalhar(7, 8);
    expect(meta.totalEconomizado, 30);
    expect(meta.historico.map((e) => e.identificador), [2, 1]);
    for (final consulta in banco.consultas) {
      expect(consulta.sql, contains('m.usuario_id = ?'));
      expect(consulta.parametros, [7, 8]);
    }
    expect(
      banco.consultas.last.sql,
      contains('ORDER BY p.criado_em DESC, p.id DESC'),
    );
  });
}
