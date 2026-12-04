/// Recherche globale dans les messages, documents, souvenirs et albums.
///
/// Route : `/search` (plein écran, accessible depuis l'accueil).
library;

import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../ui/app_motion.dart';
import '../../ui/brand.dart';
import 'global_search_repository.dart';

class GlobalSearchScreen extends ConsumerStatefulWidget {
  const GlobalSearchScreen({super.key});

  @override
  ConsumerState<GlobalSearchScreen> createState() =>
      _GlobalSearchScreenState();
}

class _GlobalSearchScreenState extends ConsumerState<GlobalSearchScreen> {
  final _controller = TextEditingController();
  Timer? _debounce;
  List<SearchHit>? _results;
  bool _loading = false;

  @override
  void dispose() {
    _controller.dispose();
    _debounce?.cancel();
    super.dispose();
  }

  void _onChanged(String value) {
    _debounce?.cancel();
    final query = value.trim();
    if (query.length < 2) {
      setState(() {
        _results = null;
        _loading = false;
      });
      return;
    }
    setState(() => _loading = true);
    _debounce = Timer(const Duration(milliseconds: 320), () async {
      try {
        final hits = await ref
            .read(globalSearchRepositoryProvider)
            .search(query);
        if (!mounted) return;
        setState(() {
          _results = hits;
          _loading = false;
        });
      } catch (_) {
        if (!mounted) return;
        setState(() {
          _results = const [];
          _loading = false;
        });
      }
    });
  }

  IconData _icon(String type) => switch (type) {
        'Message' => Icons.forum_outlined,
        'Document' => Icons.description_outlined,
        'Souvenir' => Icons.auto_stories_outlined,
        'Album' => Icons.photo_library_outlined,
        _ => Icons.search_rounded,
      };

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final results = _results;

    return Scaffold(
      appBar: AppBar(
        leading: const Padding(
          padding: EdgeInsets.only(left: 8),
          child: SoftBackButton(fallbackLocation: '/'),
        ),
        leadingWidth: 64,
        title: TextField(
          controller: _controller,
          autofocus: true,
          onChanged: _onChanged,
          textInputAction: TextInputAction.search,
          decoration: InputDecoration(
            hintText: 'Rechercher dans votre famille…',
            isDense: true,
            prefixIcon: const Icon(Icons.search_rounded),
            suffixIcon: _controller.text.isEmpty
                ? null
                : IconButton(
                    tooltip: 'Effacer',
                    onPressed: () {
                      _controller.clear();
                      _onChanged('');
                    },
                    icon: const Icon(Icons.close_rounded),
                  ),
          ),
        ),
      ),
      body: AppBackground(
        child: SafeArea(
          top: false,
          child: _loading
              ? const Center(child: CircularProgressIndicator())
              : results == null
                  ? ListView(
                      padding: const EdgeInsets.all(20),
                      children: [
                        PageIntro(
                          eyebrow: 'Recherche',
                          title: 'Retrouver\nun souvenir',
                          subtitle:
                              'Messages, documents, souvenirs et albums : '
                              'tapez au moins deux lettres pour chercher.',
                        ),
                        const SizedBox(height: 24),
                        EmptyState(
                          icon: Icons.manage_search_rounded,
                          title: 'Que cherchez-vous ?',
                          message:
                              'Un mot d’un message, un titre de document, '
                              'un récit ou un album.',
                        ),
                      ],
                    )
                  : results.isEmpty
                      ? ListView(
                          padding: const EdgeInsets.all(20),
                          children: [
                            EmptyState(
                              icon: Icons.search_off_rounded,
                              title: 'Aucun résultat',
                              message:
                                  'Essayez un autre mot ou vérifiez '
                                  'l’orthographe.',
                            ),
                          ],
                        )
                      : ListView.separated(
                          padding: const EdgeInsets.fromLTRB(20, 8, 20, 30),
                          itemCount: results.length,
                          separatorBuilder: (_, _) =>
                              const SizedBox(height: 8),
                          itemBuilder: (context, index) {
                            final hit = results[index];
                            return FadeSlideIn(
                              delay: Duration(milliseconds: 25 * index),
                              child: PressableScale(
                                onTap: () => context.push(hit.route),
                                child: SurfaceCard(
                                  padding: const EdgeInsets.all(14),
                                  child: Row(
                                    children: [
                                      Container(
                                        width: 42,
                                        height: 42,
                                        decoration: BoxDecoration(
                                          color: colors.primaryContainer
                                              .withValues(alpha: 0.55),
                                          borderRadius:
                                              BorderRadius.circular(12),
                                        ),
                                        child: Icon(
                                          _icon(hit.type),
                                          size: 20,
                                          color: colors.primary,
                                        ),
                                      ),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              hit.title,
                                              maxLines: 2,
                                              overflow: TextOverflow.ellipsis,
                                              style: Theme.of(context)
                                                  .textTheme
                                                  .titleSmall,
                                            ),
                                            const SizedBox(height: 2),
                                            Text(
                                              '${hit.type} · ${hit.subtitle}',
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: Theme.of(context)
                                                  .textTheme
                                                  .bodySmall
                                                  ?.copyWith(
                                                    color: colors
                                                        .onSurfaceVariant,
                                                  ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      Icon(
                                        Icons.chevron_right_rounded,
                                        color: colors.outline,
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
        ),
      ),
    );
  }
}
