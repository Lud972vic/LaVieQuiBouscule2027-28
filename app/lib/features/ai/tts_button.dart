/// Bouton de lecture audio Kokoro réutilisable (documents, réponses IA).
library;

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'ai_repository.dart';

class TtsButton extends ConsumerStatefulWidget {
  const TtsButton({
    super.key,
    this.text = '',
    this.textLoader,
    this.label = 'Écouter',
  }) : assert(text != '' || textLoader != null);

  final String text;
  /// Extraction paresseuse (PDF) au moment du clic.
  final Future<String> Function()? textLoader;
  final String label;

  @override
  ConsumerState<TtsButton> createState() => _TtsButtonState();
}

class _TtsButtonState extends ConsumerState<TtsButton> {
  final _player = AudioPlayer();
  bool _busy = false;

  @override
  void dispose() {
    _player.dispose();
    super.dispose();
  }

  Future<void> _play() async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      final text = (widget.text.trim().isEmpty
              ? await widget.textLoader!()
              : widget.text)
          .trim();
      if (text.isEmpty) throw StateError('Aucun texte lisible.');
      final bytes = await ref.read(aiRepositoryProvider).speak(text);
      await _player.play(BytesSource(bytes));
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              error is StateError
                  ? error.message
                  : 'Lecture audio impossible.',
            ),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return OutlinedButton.icon(
      onPressed: _busy ? null : _play,
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(0, 42),
        padding: const EdgeInsets.symmetric(horizontal: 14),
      ),
      icon: _busy
          ? const SizedBox(
              width: 16,
              height: 16,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
          : const Icon(Icons.volume_up_outlined, size: 18),
      label: Text(widget.label),
    );
  }
}

class TtsIconButton extends ConsumerStatefulWidget {
  const TtsIconButton({
    super.key,
    required this.text,
    this.tooltip = 'Écouter',
    this.color,
  });

  final String text;
  final String tooltip;
  final Color? color;

  @override
  ConsumerState<TtsIconButton> createState() => _TtsIconButtonState();
}

class _TtsIconButtonState extends ConsumerState<TtsIconButton>
    with SingleTickerProviderStateMixin {
  final _player = AudioPlayer();
  late final AnimationController _pulse;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _pulse = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _pulse.dispose();
    _player.dispose();
    super.dispose();
  }

  Future<void> _play() async {
    final text = widget.text.trim();
    if (text.isEmpty || _busy) return;
    setState(() => _busy = true);
    try {
      final bytes = await ref.read(aiRepositoryProvider).speak(text);
      await _player.play(BytesSource(bytes));
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              error is StateError ? error.message : 'Lecture audio impossible.',
            ),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: widget.tooltip,
      onPressed: widget.text.trim().isEmpty || _busy ? null : _play,
      visualDensity: VisualDensity.compact,
      iconSize: 16,
      color: widget.color,
      icon: _busy
          ? const SizedBox(
              width: 14,
              height: 14,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
          : FadeTransition(
              opacity: Tween<double>(begin: 0.55, end: 1).animate(
                CurvedAnimation(parent: _pulse, curve: Curves.easeInOut),
              ),
              child: const Icon(Icons.volume_up_outlined),
            ),
    );
  }
}
