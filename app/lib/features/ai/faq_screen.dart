/// FAQ consultable (D-75).
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../../ui/brand.dart';
import 'faq_repository.dart';

class FaqScreen extends ConsumerStatefulWidget {
  const FaqScreen({super.key});

  @override
  ConsumerState<FaqScreen> createState() => _FaqScreenState();
}

class _FaqScreenState extends ConsumerState<FaqScreen> {
  final _search = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final faq = ref.watch(faqProvider);
    return Scaffold(
      appBar: AppBar(
        leading: const Padding(
          padding: EdgeInsets.only(left: 8),
          child: SoftBackButton(fallbackLocation: '/assistant'),
        ),
        leadingWidth: 64,
        title: Text(AppLocalizations.of(context)!.faqTitle),
        actions: [
          IconButton(
            tooltip: 'Demander à l’assistant',
            onPressed: () => context.push('/assistant'),
            icon: const Icon(Icons.auto_awesome_outlined),
          ),
        ],
      ),
      body: AppBackground(
        child: SafeArea(
          top: false,
          child: faq.when(
            loading: () => const Padding(
              padding: EdgeInsets.all(20),
              child: SkeletonList(count: 3, padding: EdgeInsets.zero),
            ),
            error: (_, _) => Padding(
              padding: const EdgeInsets.all(20),
              child: ErrorState(
                message: 'Impossible de charger la FAQ.',
                onRetry: () => ref.invalidate(faqProvider),
              ),
            ),
            data: (entries) {
              final filtered = _query.trim().isEmpty
                  ? entries
                  : entries.where((e) {
                      final q = _query.toLowerCase();
                      return e.question.toLowerCase().contains(q) ||
                          e.answer.toLowerCase().contains(q) ||
                          e.category.toLowerCase().contains(q);
                    }).toList();
              return ListView(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 40),
                children: [
                  const PageIntro(
                    eyebrow: 'Aide',
                    title: 'Questions\nfréquentes',
                    subtitle:
                        'La même base alimente l’assistant local. Cherchez '
                        'un mot ou demandez directement à l’IA.',
                  ),
                  const SizedBox(height: 14),
                  TextField(
                    controller: _search,
                    onChanged: (value) => setState(() => _query = value),
                    decoration: InputDecoration(
                      hintText: 'Chercher dans la FAQ…',
                      prefixIcon: const Icon(Icons.search_rounded),
                      suffixIcon: _query.isEmpty
                          ? null
                          : IconButton(
                              onPressed: () {
                                _search.clear();
                                setState(() => _query = '');
                              },
                              icon: const Icon(Icons.close_rounded),
                            ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  if (filtered.isEmpty)
                    const SurfaceCard(
                      padding: EdgeInsets.all(18),
                      child: Text(
                        'Aucune réponse trouvée. Posez la question à '
                        'l’assistant local : il utilisera la FAQ et vous dira '
                        'si l’information manque.',
                      ),
                    )
                  else
                    for (final entry in filtered) ...[
                      SurfaceCard(
                        padding: EdgeInsets.zero,
                        child: ExpansionTile(
                          tilePadding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 2,
                          ),
                          childrenPadding: const EdgeInsets.fromLTRB(
                            16,
                            0,
                            16,
                            14,
                          ),
                          title: Text(
                            entry.question,
                            style: Theme.of(context).textTheme.titleSmall,
                          ),
                          subtitle: Text(
                            entry.category,
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                          children: [
                            Align(
                              alignment: Alignment.centerLeft,
                              child: Text(
                                entry.answer,
                                style: Theme.of(context).textTheme.bodyMedium
                                    ?.copyWith(height: 1.45),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 8),
                    ],
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}
