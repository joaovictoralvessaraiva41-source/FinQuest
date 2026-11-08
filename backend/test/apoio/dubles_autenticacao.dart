import 'package:finquest_servidor/modelos/usuario.dart';
import 'package:finquest_servidor/repositorios/repositorio_usuarios.dart';
import 'package:finquest_servidor/servicos/servico_senha.dart';

class UsuariosEmMemoria implements RepositorioUsuarios {
  final registros = <int, CredenciaisUsuario>{};
  bool indisponivel = false;
  int _proximoIdentificador = 1;

  void _verificarDisponibilidade() {
    if (indisponivel)
      throw StateError('detalhes privados da conexão com o banco de dados');
  }

  @override
  Future<Usuario> criar({
    required String nomeCompleto,
    required String enderecoEmail,
    required String hashSenha,
  }) async {
    _verificarDisponibilidade();
    if (registros.values.any(
      (entrada) => entrada.usuario.enderecoEmail == enderecoEmail,
    )) {
      throw EmailDuplicado();
    }
    final usuario = Usuario(
      identificador: _proximoIdentificador++,
      nomeCompleto: nomeCompleto,
      enderecoEmail: enderecoEmail,
    );
    registros[usuario.identificador] = CredenciaisUsuario(usuario, hashSenha);
    return usuario;
  }

  @override
  Future<CredenciaisUsuario?> buscarPorEmail(String enderecoEmail) async {
    _verificarDisponibilidade();
    for (final registro in registros.values) {
      if (registro.usuario.enderecoEmail == enderecoEmail) return registro;
    }
    return null;
  }

  @override
  Future<Usuario?> buscarPorId(int identificador) async {
    _verificarDisponibilidade();
    return registros[identificador]?.usuario;
  }
}

// Dublê rápido exclusivo dos testes. A aplicação sempre usa GeradorHashSenhaArgon2;
// servico_senha_test.dart e autenticacao_http_test.dart verificam a geração real de hashes.
class DubleGeradorHashSenha implements GeradorHashSenha {
  int quantidadeVerificacoes = 0;

  @override
  Future<String> gerarHash(String senha) async => 'somente-teste:$senha';

  @override
  Future<bool> verificar(String senha, String codificado) async {
    quantidadeVerificacoes++;
    return codificado == 'somente-teste:$senha';
  }
}
