import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../theme/app_theme.dart';
import '../../ui/app_motion.dart';
import '../../ui/brand.dart';
import 'family_repository.dart';

/// Liste des cercles familiaux de l'utilisateur + création.
class CirclesScreen extends ConsumerWidget {
  const CirclesScreen({super.key});

  Future<void> _createCircle(BuildContext context, WidgetRef ref) async {
    final controller = TextEditingController();
    final name = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        icon: Container(
          width: 54,
          height: 54,
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [AppColors.terracotta, AppColors.terracottaInk],
            ),
            borderRadius: BorderRadius.circular(16),
          ),
          child: const Icon(
            Icons.groups_outlined,
            color: AppColors.ivoryStrong,
          ),
        ),
        title: const Text('Nouveau cercle'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Donnez-lui un nom qui rassemble : la famille, les cousins, '
              'les amis de toujours…',
              style: Theme.of(dialogContext).textTheme.bodySmall?.copyWith(
                color: Theme.of(dialogContext).colorScheme.onSurfaceVariant,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: controller,
              autofocus: true,
              textCapitalization: TextCapitalization.sentences,
              textInputAction: TextInputAction.done,
              decoration: const InputDecoration(
                labelText: 'Nom du cercle',
                hintText: 'Ex. Famille Martin',
                prefixIcon: Icon(Icons.edit_outlined),
              ),
              onSubmitted: (value) => Navigator.pop(dialogContext, value),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Annuler'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, controller.text),
            child: const Text('Créer'),
          ),
        ],
      ),
    );
    controller.dispose();

    if (name == null || name.trim().isEmpty || !context.mounted) return;

    try {
      final circleId = await ref
          .read(familyRepositoryProvider)
          .createCircle(name.trim());
      ref.invalidate(myCirclesProvider);
      if (context.mounted) context.push('/circles/$circleId');
    } catch (_) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Création impossible. Réessayez.')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final circles = ref.watch(myCirclesProvider);
    final count = circles.value?.length ?? 0;

    return Scaffold(
      appBar: AppBar(
        leading: const Padding(
          padding: EdgeInsets.only(left: 8),
          child: SoftBackButton(),
        ),
        leadingWidth: 64,
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: IconButton(
              tooltip: 'Nouveau cercle',
              onPressed: () => _createCircle(context, ref),
              icon: const Icon(Icons.add_rounded),
              style: IconButton.styleFrom(
                backgroundColor: Theme.of(
                  context,
                ).colorScheme.surfaceContainerLowest,
                side: BorderSide(
                  color: Theme.of(
                    context,
                  ).colorScheme.outlineVariant.withValues(alpha: 0.6),
                ),
              ),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _createCircle(context, ref),
        icon: const Icon(Icons.add_rounded),
        label: const Text('Nouveau cercle'),
      ),
      body: AppBackground(
        child: SafeArea(
          top: false,
          child: RefreshIndicator(
            onRefresh: () async => ref.invalidate(myCirclesProvider),
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 110),
              children: [
                PageIntro(
                  eyebrow: 'Vos familles',
                  title: 'Les cercles qui\nvous rassemblent',
                  subtitle:
                      'Chaque cercle est un espace privé pour vos proches. '
                      'Invitez, discutez, gardez le lien.',
                  trailing: circles.hasValue
                      ? StatusPill(
                          label: '$count',
                          icon: Icons.groups_outlined,
                          tone: PillTone.success,
                        )
                      : null,
                ),
                const SizedBox(height: 22),
                circles.when(
                  loading: () => const SkeletonList(
                    count: 3,
                    padding: EdgeInsets.zero,
                  ),
                  error: (error, _) => ErrorState(
                    message:
                        'Impossible de charger vos cercles pour le moment.',
                    onRetry: () => ref.invalidate(myCirclesProvider),
                  ),
                  data: (list) {
                    if (list.isEmpty) {
                      return FadeSlideIn(
                        child: EmptyState(
                          illustration:
                              'assets/illustrations/houses_owky.svg',
                          title: 'Votre premier cercle vous attend',
                          message:
                              'Réunissez vos proches dans un espace privé, '
                              'puis invitez-les par e-mail. Tout commence ici.',
                          actionLabel: 'Créer mon premier cercle',
                          onAction: () => _createCircle(context, ref),
                        ),
                      );
                    }

                    return Column(
                      children: [
                        for (var i = 0; i < list.length; i++) ...[
                          FadeSlideIn(
                            delay: Duration(milliseconds: 40 + i * 55),
                            child: _CircleCard(
                              circle: list[i],
                              index: i,
                              onTap: () =>
                                  context.push('/circles/${list[i].id}'),
                            ),
                          ),
                          if (i != list.length - 1)
                            const SizedBox(height: 12),
                        ],
                      ],
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _CircleCard extends StatelessWidget {
  const _CircleCard({
    required this.circle,
    required this.index,
    required this.onTap,
  });

  final MyCircle circle;
  final int index;
  final VoidCallback onTap;

  String get _role {
    return switch (circle.role) {
      'owner' => 'Propriétaire',
      'admin' => 'Admin',
      'guest' => 'Invité',
      _ => 'Membre',
    };
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return PressableScale(
      onTap: onTap,
      borderRadius: BorderRadius.circular(24),
      semanticLabel: 'Ouvrir le cercle ${circle.name}',
      child: SurfaceCard(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            InitialsAvatar(name: circle.name, size: 56, seed: index),
            const SizedBox(width: 15),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    circle.name,
                    style: Theme.of(context).textTheme.titleLarge,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 5),
                  Row(
                    children: [
                      StatusPill(
                        label: _role,
                        tone: circle.role == 'owner' || circle.role == 'admin'
                            ? PillTone.accent
                            : PillTone.neutral,
                      ),
                      const SizedBox(width: 8),
                      Flexible(
                        child: Text(
                          'Espace privé',
                          style: Theme.of(context).textTheme.bodySmall
                              ?.copyWith(color: colors.onSurfaceVariant),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(width: 10),
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: colors.surfaceContainerHigh,
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.arrow_forward_rounded,
                size: 17,
                color: colors.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
