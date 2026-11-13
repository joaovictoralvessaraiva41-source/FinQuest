import '../configuracao/banco_de_dados.dart';
import '../modelos/desafio_missao.dart';
import '../modelos/missao.dart';

class MissaoNaoEncontrada implements Exception {}

class MissaoBloqueada implements Exception {}

class MissaoJaConcluida implements Exception {}

class RespostasDesafioInvalidas implements Exception {}

/// Define as operações disponíveis para as missões do usuário
abstract interface class RepositorioMissoes {
  Future<List<Missao>> listar(int usuario);

  Future<ConclusaoMissao> concluir(
    int usuario,
    String codigo,
    List<Object?> respostas,
  );
}

/// Consulta missões e registra conclusões no banco de dados MySQL
class RepositorioMissoesMySql implements RepositorioMissoes {
  RepositorioMissoesMySql(this._banco);

  final ClienteSql _banco;

  @override
  Future<List<Missao>> listar(int usuario) async {
    final resultado = await _banco.executarInstrucaoPreparada(
      '''SELECT m.id, m.codigo_missao, m.titulo, m.descricao,
        m.ordem_exibicao, m.pontos_recompensa,
        p.concluido_em, COALESCE(p.pontos_obtidos, 0) AS pontos_obtidos
      FROM missoes m
      LEFT JOIN progresso_missoes_usuarios p
        ON p.missao_id = m.id AND p.usuario_id = ?
      ORDER BY m.ordem_exibicao ASC, m.id ASC''',
      [usuario],
    );
    return resultado.linhas
        .map(
          (linha) => Missao(
            identificador: int.parse(linha['id']!),
            codigo: linha['codigo_missao']!,
            titulo: linha['titulo']!,
            descricao: linha['descricao'],
            ordemExibicao: int.parse(linha['ordem_exibicao']!),
            pontosRecompensa: int.parse(linha['pontos_recompensa']!),
            concluidoEm: linha['concluido_em'],
            pontosObtidos: int.parse(linha['pontos_obtidos']!),
          ),
        )
        .toList();
  }

  @override
  Future<ConclusaoMissao> concluir(
    int usuario,
    String codigo,
    List<Object?> respostas,
  ) async {
    final bancoTransacional = _banco;
    if (bancoTransacional is! ClienteSqlTransacional) {
      throw StateError('O banco precisa aceitar transações.');
    }
    // A transação evita que a mesma missão seja concluída duas vezes ao mesmo tempo
    return bancoTransacional.emTransacao((transacao) async {
      final missao = await transacao.executarInstrucaoPreparada(
        '''SELECT id, codigo_missao, titulo, ordem_exibicao, pontos_recompensa
        FROM missoes WHERE codigo_missao = ? LIMIT 1 FOR UPDATE''',
        [codigo],
      );
      if (missao.linhas.isEmpty) throw MissaoNaoEncontrada();
      final linha = missao.linhas.first;
      final id = int.parse(linha['id']!);
      final ordem = int.parse(linha['ordem_exibicao']!);
      if (!respostasDoDesafioEstaoCorretas(codigo, respostas)) {
        throw RespostasDesafioInvalidas();
      }

      // A missão só é liberada após a conclusão de todas as anteriores
      final anteriores = await transacao.executarInstrucaoPreparada(
        '''SELECT COUNT(*) AS quantidade
        FROM missoes m
        LEFT JOIN progresso_missoes_usuarios p
          ON p.missao_id = m.id AND p.usuario_id = ?
        WHERE m.ordem_exibicao < ? AND p.concluido_em IS NULL''',
        [usuario, ordem],
      );
      if (int.parse(anteriores.linhas.first['quantidade']!) > 0) {
        throw MissaoBloqueada();
      }

      final progresso = await transacao.executarInstrucaoPreparada(
        '''SELECT concluido_em FROM progresso_missoes_usuarios
        WHERE usuario_id = ? AND missao_id = ? LIMIT 1 FOR UPDATE''',
        [usuario, id],
      );
      if (progresso.linhas.isNotEmpty &&
          progresso.linhas.first['concluido_em'] != null) {
        throw MissaoJaConcluida();
      }

      await transacao.executarInstrucaoPreparada(
        '''INSERT INTO progresso_missoes_usuarios
          (usuario_id, missao_id, concluido_em, pontos_obtidos)
        VALUES (?, ?, CURRENT_TIMESTAMP, ?)''',
        [usuario, id, int.parse(linha['pontos_recompensa']!)],
      );
      final concluido = await transacao.executarInstrucaoPreparada(
        '''SELECT concluido_em FROM progresso_missoes_usuarios
        WHERE usuario_id = ? AND missao_id = ? LIMIT 1''',
        [usuario, id],
      );
      return ConclusaoMissao(
        codigo: linha['codigo_missao']!,
        titulo: linha['titulo']!,
        pontosObtidos: int.parse(linha['pontos_recompensa']!),
        concluidoEm: concluido.linhas.first['concluido_em']!,
      );
    });
  }
}
