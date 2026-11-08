import 'dart:io';

import 'package:finquest_servidor/configuracao/banco_de_dados.dart';
import 'package:finquest_servidor/configuracao/ambiente.dart';
import 'package:test/test.dart';

void main() {
  test(
    'MySQL real permite verificações sequenciais e concorrentes somente de leitura',
    () async {
      final bancoDeDados = BancoDeDados(carregarAmbiente());
      addTearDown(bancoDeDados.fechar);
      await bancoDeDados.verificarConexao();
      await Future.wait([
        bancoDeDados.verificarConexao(),
        bancoDeDados.verificarConexao(),
      ]);
      expect(
        await bancoDeDados.listarTabelas(),
        containsAll([
          'usuarios',
          'missoes',
          'metas_financeiras',
          'movimentacoes_poupanca',
          'progresso_missoes_usuarios',
        ]),
      );
      // Teste a vinculação real de parâmetros no servidor sem criar usuários
      // nem retornar credenciais armazenadas.
      final resultadoPreparado = await bancoDeDados.executarInstrucaoPreparada(
        'SELECT ? AS verificacao',
        ['finquest-verificacao-somente-leitura'],
      );
      expect(
        resultadoPreparado.linhas.single['verificacao'],
        'finquest-verificacao-somente-leitura',
      );
      final linhasPublicas = await bancoDeDados.executarInstrucaoPreparada(
        'SELECT id, nome_completo, email FROM usuarios WHERE id = ? LIMIT 1',
        [0],
      );
      expect(linhasPublicas.linhas.length, lessThanOrEqualTo(1));
      await bancoDeDados.fechar();
      await expectLater(bancoDeDados.verificarConexao(), throwsStateError);
    },
    skip: Platform.environment['FINQUEST_TEST_MYSQL'] != '1'
        ? 'Defina FINQUEST_TEST_MYSQL=1 para testar o banco de dados local existente.'
        : false,
  );
}
