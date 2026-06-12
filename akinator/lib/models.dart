class Professor {
  final String nome;
  final Map<String, bool?> traits;

  const Professor(this.nome, this.traits);
}

class Pergunta {
  final String trait;
  final String texto;

  const Pergunta(this.trait, this.texto);
}

enum Resposta {
  sim('Sim', 2),
  provavelmenteSim('Provavelmente sim', 1),
  naoSei('Não sei', 0),
  provavelmenteNao('Provavelmente não', -1),
  nao('Não', -2);

  final String label;
  final int peso;
  const Resposta(this.label, this.peso);
}
