/// Guarda a resposta correta do desafio de uma missão
class DesafioMissao {
  const DesafioMissao({required this.respostaCorreta});

  final String respostaCorreta;
}

const desafiosDasMissoes = <String, DesafioMissao>{
  'missao1': DesafioMissao(respostaCorreta: r'R$ 600'),
  'missao2': DesafioMissao(respostaCorreta: r'R$ 300'),
  'missao3': DesafioMissao(respostaCorreta: 'Desejo'),
};

bool respostasDoDesafioEstaoCorretas(String codigo, List<Object?> respostas) {
  final desafio = desafiosDasMissoes[codigo];
  return desafio != null &&
      respostas.length == 1 &&
      respostas.single == desafio.respostaCorreta;
}
