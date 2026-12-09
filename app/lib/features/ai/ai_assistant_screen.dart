/// Assistant IA locale (D-73).
///
/// Route : `/assistant`. Aucun contenu n'est envoyé à un service cloud :
/// l'app appelle Ollama via une Edge Function locale.
library;

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../ui/brand.dart';
import 'ai_repository.dart';

class AiAssistantScreen extends ConsumerStatefulWidget {
  const AiAssistantScreen({super.key});

  @override
  ConsumerState<AiAssistantScreen> createState() => _AiAssistantScreenState();
}

class _AiAssistantScreenState extends ConsumerState<AiAssistantScreen> {
  final _controller = TextEditingController();
  final _messages = <_AiMessage>[];
  final _player = AudioPlayer();
  bool _busy = false;
  bool _speaking = false;

  @override
  void dispose() {
    _controller.dispose();
    _player.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final text = _controller.text.trim();
    if (text.isEmpty || _busy) return;
    setState(() {
      _messages.add(_AiMessage(role: 'user', text: text));
      _busy = true;
    });
    _controller.clear();
    try {
      final history = _messages
          .map((m) => {'role': m.role, 'content': m.text})
          .toList();
      final answer = await ref.read(aiRepositoryProvider).ask(history);
      if (!mounted) return;
      setState(() {
        _messages.add(_AiMessage(role: 'assistant', text: answer));
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _messages.add(
          _AiMessage(
            role: 'assistant',
            text: error is StateError
                ? error.message
                : 'Assistant local indisponible.',
            error: true,
          ),
        );
      });
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _speakLast() async {
    final last = _messages.reversed
        .where((m) => m.role == 'assistant' && !m.error)
        .firstOrNull;
    if (last == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Aucune réponse à écouter.')),
      );
      return;
    }
    setState(() => _speaking = true);
    try {
      final bytes = await ref.read(aiRepositoryProvider).speak(last.text);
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
      if (mounted) setState(() => _speaking = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final health = ref.watch(aiHealthProvider);
    return Scaffold(
      appBar: AppBar(
        leading: const Padding(
          padding: EdgeInsets.only(left: 8),
          child: SoftBackButton(fallbackLocation: '/profile'),
        ),
        leadingWidth: 64,
        title: const Text('Assistant local'),
        actions: [
          IconButton(
            tooltip: 'Écouter la dernière réponse',
            onPressed: _speaking ? null : _speakLast,
            icon: _speaking
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.volume_up_outlined),
          ),
          IconButton(
            tooltip: 'FAQ',
            onPressed: () => context.push('/faq'),
            icon: const Icon(Icons.help_outline_rounded),
          ),
        ],
      ),
      body: AppBackground(
        child: SafeArea(
          top: false,
          child: Column(
            children: [
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(20, 10, 20, 20),
                  children: [
                    const PageIntro(
                      eyebrow: 'IA locale',
                      title: 'Un assistant\nsans cloud',
                      subtitle:
                          'Ollama, Whisper et Kokoro tournent sur votre serveur. '
                          'Vos souvenirs ne partent pas chez un fournisseur.',
                    ),
                    const SizedBox(height: 14),
                    _HealthCard(health: health),
                    const SizedBox(height: 14),
                    if (_messages.isEmpty)
                      const SurfaceCard(
                        padding: EdgeInsets.all(18),
                        child: Text(
                          'Posez une question sur l’organisation de vos '
                          'souvenirs, la transmission ou la rédaction d’un '
                          'message. L’assistant ne remplace pas un '
                          'professionnel de santé ou un juriste.',
                        ),
                      ),
                    for (final message in _messages) ...[
                      const SizedBox(height: 10),
                      _Bubble(message: message),
                    ],
                    if (_messages.any(
                      (m) => m.role == 'assistant' && !m.error,
                    )) ...[
                      const SizedBox(height: 12),
                      OutlinedButton.icon(
                        onPressed: _speaking ? null : _speakLast,
                        icon: _speaking
                            ? const SizedBox(
                                width: 16,
                                height: 16,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              )
                            : const Icon(Icons.volume_up_outlined, size: 18),
                        label: const Text('Écouter la dernière réponse'),
                      ),
                    ],
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 6, 16, 12),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _controller,
                        minLines: 1,
                        maxLines: 4,
                        textInputAction: TextInputAction.send,
                        onSubmitted: (_) => _send(),
                        decoration: const InputDecoration(
                          hintText: 'Écrire à l’assistant local…',
                          prefixIcon: Icon(Icons.auto_awesome_outlined),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    IconButton.filled(
                      onPressed: _busy ? null : _send,
                      icon: _busy
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(Icons.send_rounded),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AiMessage {
  const _AiMessage({
    required this.role,
    required this.text,
    this.error = false,
  });

  final String role;
  final String text;
  final bool error;
}

class _Bubble extends StatelessWidget {
  const _Bubble({required this.message});

  final _AiMessage message;

  @override
  Widget build(BuildContext context) {
    final mine = message.role == 'user';
    final colors = Theme.of(context).colorScheme;
    return Align(
      alignment: mine ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        constraints: const BoxConstraints(maxWidth: 620),
        padding: const EdgeInsets.all(13),
        decoration: BoxDecoration(
          color: mine
              ? colors.primaryContainer
              : message.error
              ? colors.errorContainer
              : colors.surfaceContainerLowest,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Text(
          message.text,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            color: mine
                ? colors.onPrimaryContainer
                : message.error
                ? colors.onErrorContainer
                : colors.onSurface,
            height: 1.45,
          ),
        ),
      ),
    );
  }
}

class _HealthCard extends StatelessWidget {
  const _HealthCard({required this.health});

  final AsyncValue<AiHealth> health;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return health.when(
      loading: () => const SurfaceCard(
        padding: EdgeInsets.all(14),
        child: Text('Vérification des services locaux…'),
      ),
      error: (_, _) => SurfaceCard(
        padding: const EdgeInsets.all(14),
        child: Text(
          'Impossible de vérifier l’IA locale.',
          style: TextStyle(color: colors.error),
        ),
      ),
      data: (value) {
        if (!value.enabled) {
          return const SurfaceCard(
            padding: EdgeInsets.all(14),
            child: Text(
              'IA locale désactivée. Activez-la dans app_settings '
              '(ai_enabled = true) après avoir lancé la stack IA locale (Ollama).',
            ),
          );
        }
        return SurfaceCard(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              Icon(
                value.llm
                    ? Icons.check_circle_outline_rounded
                    : Icons.error_outline_rounded,
                color: value.llm ? colors.primary : colors.error,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  value.llm
                      ? 'Ollama répond${value.whisper ? ' · Whisper prêt' : ' · Whisper non configuré'}'
                      : 'Ollama ne répond pas sur le serveur local.',
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class AiAssistantCard extends ConsumerWidget {
  const AiAssistantCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final health = ref.watch(aiHealthProvider).value;
    final colors = Theme.of(context).colorScheme;
    return SurfaceCard(
      padding: const EdgeInsets.all(18),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: colors.secondaryContainer,
              borderRadius: BorderRadius.circular(13),
            ),
            child: Icon(
              Icons.auto_awesome_outlined,
              color: colors.onSecondaryContainer,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Assistant local',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                Text(
                  health?.enabled == true
                      ? health!.llm
                            ? 'Ollama prêt · aucune donnée cloud'
                            : 'Ollama indisponible'
                      : 'IA locale désactivée',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          TextButton(
            onPressed: () => context.push('/assistant'),
            child: const Text('Ouvrir'),
          ),
        ],
      ),
    );
  }
}
