import '../modelos/usuario.dart';
import '../repositorios/repositorio_usuarios.dart';
import 'servico_token.dart';

class CredenciaisInvalidas implements Exception {}

/// Cadastra usuários e verifica credenciais para iniciar novas sessões
class ServicoAutenticacao {
  ServicoAutenticacao(this.usuarios, this.sessoes);
  final RepositorioUsuarios usuarios;
  final ServicoSessoes sessoes;

  Future<Usuario> cadastrar(
    String nomeCompleto,
    String enderecoEmail,
    String senha,
  ) => usuarios.criar(
    nomeCompleto: nomeCompleto,
    enderecoEmail: enderecoEmail,
    senha: senha,
  );

  Future<({Usuario usuario, String tokenAcesso, DateTime expiraEm})> autenticar(
    String enderecoEmail,
    String senha,
  ) async {
    final credenciais = await usuarios.buscarPorEmail(enderecoEmail);
    if (credenciais == null || senha != credenciais.senha) {
      throw CredenciaisInvalidas();
    }
    final token = sessoes.criar(credenciais.usuario.identificador);
    return (
      usuario: credenciais.usuario,
      tokenAcesso: token,
      expiraEm: sessoes.consultar(token).expiraEm,
    );
  }
}
