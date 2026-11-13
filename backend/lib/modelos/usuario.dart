/// Representa os dados de identificação do usuário
class Usuario {
  const Usuario({
    required this.identificador,
    required this.nomeCompleto,
    required this.enderecoEmail,
  });
  final int identificador;
  final String nomeCompleto;
  final String enderecoEmail;

  Map<String, Object> toJson() => {
    'id': identificador,
    'full_name': nomeCompleto,
    'email': enderecoEmail,
  };
}

/// Reúne os dados do usuário e a senha usada na autenticação
class CredenciaisUsuario {
  const CredenciaisUsuario(this.usuario, this.senha);
  final Usuario usuario;
  final String senha;
}
