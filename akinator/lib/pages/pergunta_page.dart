import 'package:flutter/material.dart';
import '../engine.dart';
import '../models.dart';
import 'resultado_page.dart';

class PerguntaPage extends StatefulWidget {
  final AkinatorEngine engine;
  const PerguntaPage({super.key, required this.engine});

  @override
  State<PerguntaPage> createState() => _PerguntaPageState();
}

class _PerguntaPageState extends State<PerguntaPage> {
  late Pergunta? _atual;

  @override
  void initState() {
    super.initState();
    _atual = widget.engine.proximaPergunta();
  }

  void _responder(Resposta r) {
    widget.engine.responder(_atual!, r);
    final prox = widget.engine.proximaPergunta();
    if (prox == null) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => ResultadoPage(engine: widget.engine),
        ),
      );
    } else {
      setState(() => _atual = prox);
    }
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final pergunta = _atual!;
    final n = widget.engine.perguntasFeitas + 1;
    final progresso = n / widget.engine.maxPerguntas;

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              cs.primary,
              cs.primaryContainer,
            ],
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 560),
                child: Column(
                  children: [
                    Row(
                      children: [
                        IconButton(
                          icon: const Icon(Icons.arrow_back,
                              color: Colors.white),
                          onPressed: () => Navigator.pop(context),
                        ),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Pergunta $n de ${widget.engine.maxPerguntas}',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w600,
                                  fontSize: 13,
                                ),
                              ),
                              const SizedBox(height: 6),
                              ClipRRect(
                                borderRadius: BorderRadius.circular(10),
                                child: LinearProgressIndicator(
                                  value: progresso.clamp(0, 1),
                                  minHeight: 6,
                                  backgroundColor:
                                      Colors.white.withOpacity(0.25),
                                  valueColor:
                                      const AlwaysStoppedAnimation<Color>(
                                          Colors.white),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 40),
                      ],
                    ),
                    const SizedBox(height: 24),
                    Expanded(
                      child: Center(
                        child: AnimatedSwitcher(
                          duration: const Duration(milliseconds: 250),
                          child: Card(
                            key: ValueKey(pergunta.trait),
                            elevation: 8,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 28, vertical: 36),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(Icons.help_outline,
                                      color: cs.primary, size: 36),
                                  const SizedBox(width: 16),
                                  Flexible(
                                    child: Text(
                                      pergunta.texto,
                                      style: const TextStyle(
                                        fontSize: 22,
                                        fontWeight: FontWeight.w600,
                                        height: 1.3,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    for (final r in Resposta.values)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 4),
                        child: SizedBox(
                          width: double.infinity,
                          child: _BotaoResposta(
                            resposta: r,
                            onTap: () => _responder(r),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _BotaoResposta extends StatelessWidget {
  final Resposta resposta;
  final VoidCallback onTap;
  const _BotaoResposta({required this.resposta, required this.onTap});

  ({Color cor, IconData icone}) get _estilo {
    switch (resposta) {
      case Resposta.sim:
        return (cor: const Color(0xFF2E7D32), icone: Icons.check_circle);
      case Resposta.provavelmenteSim:
        return (cor: const Color(0xFF66BB6A), icone: Icons.check);
      case Resposta.naoSei:
        return (cor: const Color(0xFF757575), icone: Icons.help);
      case Resposta.provavelmenteNao:
        return (cor: const Color(0xFFFF7043), icone: Icons.close);
      case Resposta.nao:
        return (cor: const Color(0xFFC62828), icone: Icons.cancel);
    }
  }

  @override
  Widget build(BuildContext context) {
    final e = _estilo;
    return Material(
      color: e.cor,
      borderRadius: BorderRadius.circular(14),
      elevation: 3,
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 18),
          child: Row(
            children: [
              Icon(e.icone, color: Colors.white, size: 22),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  resposta.label,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const Icon(Icons.arrow_forward_ios,
                  color: Colors.white70, size: 14),
            ],
          ),
        ),
      ),
    );
  }
}
