import 'models.dart';

class AkinatorEngine {
  final List<Professor> professores;
  final List<Pergunta> perguntas;
  final int maxPerguntas;

  final Map<String, double> _scores = {};
  final Set<String> _traitsRespondidos = {};

  AkinatorEngine({
    required this.professores,
    required this.perguntas,
    this.maxPerguntas = 12,
  }) {
    _resetScores();
  }

  void _resetScores() {
    _scores.clear();
    for (final p in professores) {
      _scores[p.nome] = 0.0;
    }
  }

  int get perguntasFeitas => _traitsRespondidos.length;

  Map<String, double> get scores => Map.unmodifiable(_scores);

  void responder(Pergunta pergunta, Resposta resposta) {
    _traitsRespondidos.add(pergunta.trait);
    if (resposta == Resposta.naoSei) return;

    for (final prof in professores) {
      final tem = prof.traits[pergunta.trait];
      if (tem == null) continue;
      final sinal = tem ? 1 : -1;
      _scores[prof.nome] = _scores[prof.nome]! + sinal * resposta.peso;
    }
  }

  Pergunta? proximaPergunta() {
    if (_traitsRespondidos.length >= maxPerguntas) return null;
    if (_temPalpiteSeguro()) return null;

    final disponiveis = perguntas
        .where((p) => !_traitsRespondidos.contains(p.trait))
        .toList();
    if (disponiveis.isEmpty) return null;

    final topProfs = _topN(8);
    Pergunta? melhor;
    double melhorInfo = -1;

    for (final p in disponiveis) {
      int sim = 0, nao = 0;
      for (final prof in topProfs) {
        final v = prof.traits[p.trait];
        if (v == true) sim++;
        if (v == false) nao++;
      }
      final total = sim + nao;
      if (total == 0) continue;
      final balanco = 1 - ((sim - nao).abs() / total);
      final cobertura = total / topProfs.length;
      final info = balanco * cobertura;
      if (info > melhorInfo) {
        melhorInfo = info;
        melhor = p;
      }
    }

    return melhor ?? disponiveis.first;
  }

  bool _temPalpiteSeguro() {
    if (_traitsRespondidos.length < 5) return false;
    final ordenados = _professoresOrdenados();
    if (ordenados.length < 2) return true;
    final lider = _scores[ordenados[0].nome]!;
    final segundo = _scores[ordenados[1].nome]!;
    return (lider - segundo) >= 8;
  }

  List<Professor> _professoresOrdenados() {
    final lista = List<Professor>.from(professores);
    lista.sort((a, b) => _scores[b.nome]!.compareTo(_scores[a.nome]!));
    return lista;
  }

  List<Professor> _topN(int n) {
    return _professoresOrdenados().take(n).toList();
  }

  Professor palpite() => _professoresOrdenados().first;

  List<Professor> topRanking(int n) => _topN(n);

  void reiniciar() {
    _traitsRespondidos.clear();
    _resetScores();
  }
}
