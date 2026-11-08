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

class CredenciaisUsuario {
  const CredenciaisUsuario(this.usuario, this.hashSenha);
  final Usuario usuario;
  final String hashSenha;
}
