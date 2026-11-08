import '../modelos/usuario.dart';
import '../repositorios/repositorio_usuarios.dart';
import 'servico_senha.dart';
import 'servico_token.dart';

class CredenciaisInvalidas implements Exception {}

class ServicoAutenticacao {
  ServicoAutenticacao(this.usuarios, this.geradorHashSenha, this.sessoes);
  final RepositorioUsuarios usuarios;
  final GeradorHashSenha geradorHashSenha;
  final ServicoSessoes sessoes;
  Future<String>? _hashSimulado;

  Future<Usuario> cadastrar(
    String nomeCompleto,
    String enderecoEmail,
    String senha,
  ) async => usuarios.criar(
    nomeCompleto: nomeCompleto,
    enderecoEmail: enderecoEmail,
    hashSenha: await geradorHashSenha.gerarHash(senha),
  );

  Future<({Usuario usuario, String tokenAcesso, DateTime expiraEm})> autenticar(
    String enderecoEmail,
    String senha,
  ) async {
    final credenciais = await usuarios.buscarPorEmail(enderecoEmail);
    // Usuários desconhecidos também passam por uma verificação real de senha. Armazene
    // apenas este hash simulado, nunca a senha em texto simples ou o token de um usuário.
    final hashSenha =
        credenciais?.hashSenha ??
        await (_hashSimulado ??= geradorHashSenha.gerarHash(
          'finquest-senha-simulada-nao-e-uma-conta',
        ));
    final valido = await geradorHashSenha.verificar(senha, hashSenha);
    if (credenciais == null || !valido) throw CredenciaisInvalidas();
    final token = sessoes.criar(credenciais.usuario.identificador);
    return (
      usuario: credenciais.usuario,
      tokenAcesso: token,
      expiraEm: sessoes.consultar(token).expiraEm,
    );
  }
}
