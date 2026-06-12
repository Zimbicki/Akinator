import 'package:flutter/material.dart';
import 'package:audioplayers/audioplayers.dart';
import '../engine.dart';
import 'home_page.dart';

class ResultadoPage extends StatefulWidget {
  final AkinatorEngine engine;
  const ResultadoPage({super.key, required this.engine});

  @override
  State<ResultadoPage> createState() => _ResultadoPageState();
}

class _ResultadoPageState extends State<ResultadoPage> {
  bool? _acertou;
  int _indicePalpite = 0;
  final AudioPlayer _audioPlayer = AudioPlayer();

  @override
  void dispose() {
    _audioPlayer.dispose();
    super.dispose();
  }

  void _voltarHome() {
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const HomePage()),
      (_) => false,
    );
  }

  void _tentarOutro() {
    final ranking = widget.engine.topRanking(5);
    if (_indicePalpite + 1 < ranking.length) {
      setState(() {
        _indicePalpite++;
        _acertou = null;
      });
    } else {
      _voltarHome();
    }
  }

  void _marcarErro() async {
    setState(() => _acertou = false);
    await _audioPlayer.play(AssetSource('audio/fahhh_KcgAXfs.mp3'));
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final ranking = widget.engine.topRanking(5);
    final palpite = ranking[_indicePalpite];
    final acertou = _acertou == true;

    final gradiente = acertou
        ? [Colors.green.shade400, Colors.green.shade700]
        : [cs.primary, cs.primaryContainer];

    return Scaffold(
      body: AnimatedContainer(
        duration: const Duration(milliseconds: 400),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: gradiente,
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 480),
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        _indicePalpite == 0
                            ? 'Acho que é...'
                            : 'Hmm, então é...',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 22,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 20),
                      AnimatedSwitcher(
                        duration: const Duration(milliseconds: 350),
                        transitionBuilder: (child, anim) => ScaleTransition(
                          scale: anim,
                          child: FadeTransition(opacity: anim, child: child),
                        ),
                        child: Card(
                          key: ValueKey(palpite.nome),
                          elevation: 10,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(24),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                                vertical: 36, horizontal: 24),
                            child: Column(
                              children: [
                                Container(
                                  height: 120,
                                  width: 120,
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    shape: BoxShape.circle,
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.black.withOpacity(0.15),
                                        blurRadius: 10,
                                        offset: const Offset(0, 5),
                                      )
                                    ],
                                  ),
                                  child: ClipOval(
                                    child: Image.network(
                                      acertou 
                                          ? 'https://media.tenor.com/ygg6FxDJeLMAAAAM/sealdog-black-dog-wagging-tail.gif'
                                          : 'https://media.tenor.com/pZxJ1m0eg8kAAAAM/doge-type.gif',
                                      fit: BoxFit.cover,
                                      errorBuilder: (context, error, stackTrace) => const Icon(Icons.pets, size: 64, color: Colors.grey),
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 16),
                                Text(
                                  palpite.nome,
                                  style: const TextStyle(
                                    fontSize: 32,
                                    fontWeight: FontWeight.bold,
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                                const SizedBox(height: 6),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 12, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: cs.secondaryContainer,
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  child: Text(
                                    'Palpite ${_indicePalpite + 1} de ${ranking.length}',
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: cs.onSecondaryContainer,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 28),
                      if (_acertou == null) _AcaoInicial(
                        onAcertou: () => setState(() => _acertou = true),
                        onErrou: _marcarErro,
                      ) else if (_acertou == true) _Comemoracao(
                        onJogarNovamente: _voltarHome,
                      ) else _ProximoPalpite(
                        temProximo: _indicePalpite + 1 < ranking.length,
                        onTentarOutro: _tentarOutro,
                        onVoltarHome: _voltarHome,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _AcaoInicial extends StatelessWidget {
  final VoidCallback onAcertou;
  final VoidCallback onErrou;
  const _AcaoInicial({required this.onAcertou, required this.onErrou});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const Text(
          'Acertei?',
          style: TextStyle(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 14),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            Expanded(
              child: FilledButton.icon(
                onPressed: onAcertou,
                style: FilledButton.styleFrom(
                  backgroundColor: Colors.green.shade600,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                icon: const Icon(Icons.check_circle),
                label: const Text('Sim, acertou!',
                    style: TextStyle(fontWeight: FontWeight.bold)),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: FilledButton.icon(
                onPressed: onErrou,
                style: FilledButton.styleFrom(
                  backgroundColor: Colors.red.shade600,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                icon: const Icon(Icons.cancel),
                label: const Text('Errou',
                    style: TextStyle(fontWeight: FontWeight.bold)),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _Comemoracao extends StatelessWidget {
  final VoidCallback onJogarNovamente;
  const _Comemoracao({required this.onJogarNovamente});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const Icon(Icons.celebration, size: 72, color: Colors.amber),
        const SizedBox(height: 12),
        const Text(
          'Acertei!',
          style: TextStyle(
            color: Colors.white,
            fontSize: 28,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 24),
        SizedBox(
          width: double.infinity,
          child: FilledButton.icon(
            onPressed: onJogarNovamente,
            style: FilledButton.styleFrom(
              backgroundColor: Colors.white,
              foregroundColor: Colors.green.shade800,
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
            icon: const Icon(Icons.replay),
            label: const Text(
              'Jogar novamente',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
          ),
        ),
      ],
    );
  }
}

class _ProximoPalpite extends StatelessWidget {
  final bool temProximo;
  final VoidCallback onTentarOutro;
  final VoidCallback onVoltarHome;
  const _ProximoPalpite({
    required this.temProximo,
    required this.onTentarOutro,
    required this.onVoltarHome,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const Text(
          'Vou tentar outro palpite...',
          style: TextStyle(
            color: Colors.white,
            fontSize: 16,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: onVoltarHome,
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.white,
                  side: const BorderSide(color: Colors.white, width: 1.5),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                icon: const Icon(Icons.home),
                label: const Text('Início'),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: FilledButton.icon(
                onPressed: onTentarOutro,
                style: FilledButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: Theme.of(context).colorScheme.primary,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                icon: const Icon(Icons.arrow_forward),
                label: Text(temProximo ? 'Próximo' : 'Recomeçar'),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
