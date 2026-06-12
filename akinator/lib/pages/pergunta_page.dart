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
  String _dogGif = 'https://media.tenor.com/pZxJ1m0eg8kAAAAM/doge-type.gif';

  @override
  void initState() {
    super.initState();
    _atual = widget.engine.proximaPergunta();
  }

  void _responder(Resposta r) async {
    setState(() {
      if (r == Resposta.sim || r == Resposta.provavelmenteSim) {
        _dogGif = 'https://media.tenor.com/ygg6FxDJeLMAAAAM/sealdog-black-dog-wagging-tail.gif';
      } else if (r == Resposta.nao || r == Resposta.provavelmenteNao) {
        _dogGif = 'https://media.tenor.com/90uqX2bLJgIAAAAM/what.gif';
      } else {
        _dogGif = 'https://media.tenor.com/pZxJ1m0eg8kAAAAM/doge-type.gif';
      }
    });

    await Future.delayed(const Duration(milliseconds: 700));

    widget.engine.responder(_atual!, r);
    final prox = widget.engine.proximaPergunta();
    if (prox == null) {
      if (!mounted) return;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => ResultadoPage(engine: widget.engine),
        ),
      );
    } else {
      if (!mounted) return;
      setState(() {
        _atual = prox;
        _dogGif = 'https://media.tenor.com/pZxJ1m0eg8kAAAAM/doge-type.gif';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final pergunta = _atual!;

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
                        const Spacer(),
                      ],
                    ),
                    const SizedBox(height: 10),
                    // GIF do Cachorro
                    Container(
                      height: 160,
                      width: 160,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.2),
                            blurRadius: 15,
                            offset: const Offset(0, 5),
                          )
                        ],
                      ),
                      child: ClipOval(
                        child: Image.network(
                          _dogGif,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) => const Icon(Icons.pets, size: 64, color: Colors.grey),
                        ),
                      ),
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
