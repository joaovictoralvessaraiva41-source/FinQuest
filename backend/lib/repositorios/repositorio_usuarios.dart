import 'package:mysql_client_plus/exception.dart';

import '../configuracao/banco_de_dados.dart';
import '../modelos/usuario.dart';

class EmailDuplicado implements Exception {}

/// Define as operações disponíveis para cadastro e consulta de usuários
abstract interface class RepositorioUsuarios {
  Future<Usuario> criar({
    required String nomeCompleto,
    required String enderecoEmail,
    required String senha,
  });
  Future<CredenciaisUsuario?> buscarPorEmail(String enderecoEmail);
  Future<Usuario?> buscarPorId(int identificador);
}

/// Cadastra e consulta usuários no banco de dados MySQL
class RepositorioUsuariosMySql implements RepositorioUsuarios {
  RepositorioUsuariosMySql(this._banco);
  final ClienteSql _banco;

  @override
  Future<Usuario> criar({
    required String nomeCompleto,
    required String enderecoEmail,
    required String senha,
  }) async {
    try {
      final resultado = await _banco.executarInstrucaoPreparada(
        'INSERT INTO usuarios (nome_completo, email, senha) VALUES (?, ?, ?)',
        [nomeCompleto, enderecoEmail, senha],
      );
      final identificador = int.parse(
        resultado.identificadorInserido.toString(),
      );
      if (identificador <= 0)
        throw StateError('ID inválido para o usuário cadastrado.');
      return Usuario(
        identificador: identificador,
        nomeCompleto: nomeCompleto,
        enderecoEmail: enderecoEmail,
      );
    } on MySQLServerException catch (erro) {
      if (erro.errorCode == 1062) throw EmailDuplicado();
      rethrow;
    }
  }

  @override
  Future<CredenciaisUsuario?> buscarPorEmail(String enderecoEmail) async {
    final resultado = await _banco.executarInstrucaoPreparada(
      'SELECT id, nome_completo, email, senha FROM usuarios WHERE email = ? LIMIT 1',
      [enderecoEmail],
    );
    if (resultado.linhas.isEmpty) return null;
    final linha = resultado.linhas.first;
    return CredenciaisUsuario(_mapearUsuario(linha), linha['senha']!);
  }

  @override
  Future<Usuario?> buscarPorId(int identificador) async {
    final resultado = await _banco.executarInstrucaoPreparada(
      'SELECT id, nome_completo, email FROM usuarios WHERE id = ? LIMIT 1',
      [identificador],
    );
    return resultado.linhas.isEmpty
        ? null
        : _mapearUsuario(resultado.linhas.first);
  }

  Usuario _mapearUsuario(Map<String, String?> linha) => Usuario(
    identificador: int.parse(linha['id']!),
    nomeCompleto: linha['nome_completo']!,
    enderecoEmail: linha['email']!,
  );
}
