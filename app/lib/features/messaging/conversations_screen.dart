import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../theme/app_theme.dart';
import '../../ui/app_motion.dart';
import '../../ui/brand.dart';
import 'messaging_repository.dart';

final conversationsProvider =
    FutureProvider.autoDispose<List<ConversationInfo>>(
      (ref) => ref.watch(messagingRepositoryProvider).fetchConversations(),
    );

enum _ConversationFilter { all, circles, direct }

/// Liste des discussions : salons de cercles et échanges privés.
class ConversationsScreen extends ConsumerStatefulWidget {
  const ConversationsScreen({super.key});

  @override
  ConsumerState<ConversationsScreen> createState() =>
      _ConversationsScreenState();
}

class _ConversationsScreenState extends ConsumerState<ConversationsScreen> {
  final _searchController = TextEditingController();
  String _query = '';
  _ConversationFilter _filter = _ConversationFilter.all;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final conversations = ref.watch(conversationsProvider);
    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        leading: const Padding(
          padding: EdgeInsets.only(left: 8),
          child: SoftBackButton(),
        ),
        leadingWidth: 64,
      ),
      body: AppBackground(
        child: SafeArea(
          top: false,
          child: RefreshIndicator(
            onRefresh: () async {
              ref.invalidate(conversationsProvider);
              await Future<void>.delayed(const Duration(milliseconds: 320));
            },
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 34),
              children: [
                PageIntro(
                  eyebrow: 'Vos échanges',
                  title: 'Discussions',
                  subtitle:
                      'Les conversations de vos cercles et vos échanges privés, '
                      'réunis au même endroit.',
                  trailing: conversations.hasValue
                      ? StatusPill(
                          label: '${conversations.value!.length}',
                          icon: Icons.forum_outlined,
                          tone: PillTone.success,
                        )
                      : null,
                ),
                const SizedBox(height: 20),
                FadeSlideIn(
                  delay: const Duration(milliseconds: 60),
                  child: TextField(
                    controller: _searchController,
                    textInputAction: TextInputAction.search,
                    decoration: InputDecoration(
                      hintText: 'Rechercher une discussion…',
                      prefixIcon: const Icon(Icons.search_rounded),
                      suffixIcon: _query.isEmpty
                          ? null
                          : IconButton(
                              tooltip: 'Effacer la recherche',
                              icon: const Icon(Icons.close_rounded),
                              onPressed: () {
                                _searchController.clear();
                                setState(() => _query = '');
                              },
                            ),
                    ),
                    onChanged: (value) =>
                        setState(() => _query = value.trim().toLowerCase()),
                  ),
                ),
                const SizedBox(height: 14),
                FadeSlideIn(
                  delay: const Duration(milliseconds: 100),
                  child: Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      _FilterChip(
                        label: 'Tout',
                        icon: Icons.all_inclusive_rounded,
                        selected: _filter == _ConversationFilter.all,
                        onTap: () => setState(
                          () => _filter = _ConversationFilter.all,
                        ),
                      ),
                      _FilterChip(
                        label: 'Cercles',
                        icon: Icons.groups_outlined,
                        selected: _filter == _ConversationFilter.circles,
                        onTap: () => setState(
                          () => _filter = _ConversationFilter.circles,
                        ),
                      ),
                      _FilterChip(
                        label: 'Privé',
                        icon: Icons.person_outline_rounded,
                        selected: _filter == _ConversationFilter.direct,
                        onTap: () => setState(
                          () => _filter = _ConversationFilter.direct,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),
                conversations.when(
                  loading: () => const SkeletonList(
                    count: 4,
                    height: 76,
                    padding: EdgeInsets.zero,
                  ),
                  error: (error, _) => ErrorState(
                    message:
                        'Impossible de charger vos discussions pour le moment.',
                    onRetry: () => ref.invalidate(conversationsProvider),
                  ),
                  data: (list) {
                    final filtered = list.where((conversation) {
                      final matchesFilter = switch (_filter) {
                        _ConversationFilter.all => true,
                        _ConversationFilter.circles =>
                          conversation.kind == 'circle',
                        _ConversationFilter.direct =>
                          conversation.kind == 'direct',
                      };
                      final matchesQuery =
                          _query.isEmpty ||
                          conversation.title.toLowerCase().contains(_query) ||
                          conversation.peerName.toLowerCase().contains(
                            _query,
                          ) ||
                          conversation.lastMessagePreview
                              .toLowerCase()
                              .contains(_query);
                      return matchesFilter && matchesQuery;
                    }).toList();

                    if (filtered.isEmpty) {
                      final noConversation = list.isEmpty;
                      return FadeSlideIn(
                        child: EmptyState(
                          illustration: noConversation
                              ? 'assets/illustrations/hey-chat_lo3e.svg'
                              : null,
                          icon: noConversation
                              ? null
                              : Icons.search_off_rounded,
                          title: noConversation
                              ? 'Aucune discussion pour l’instant'
                              : 'Aucun résultat',
                          message: noConversation
                              ? 'Ouvrez la discussion d’un cercle depuis '
                                    'son détail pour commencer à échanger.'
                              : 'Essayez un autre mot ou un autre filtre.',
                          actionLabel: noConversation ? 'Voir mes cercles' : null,
                          onAction: noConversation
                              ? () => context.push('/circles')
                              : null,
                        ),
                      );
                    }

                    return Column(
                      children: [
                        for (var i = 0; i < filtered.length; i++) ...[
                          FadeSlideIn(
                            delay: Duration(
                              milliseconds: 40 + (i > 7 ? 7 : i) * 45,
                            ),
                            child: _ConversationTile(
                              conversation: filtered[i],
                              index: i,
                              onTap: () => context.push(
                                '/chat/${filtered[i].id}'
                                '?title=${Uri.encodeComponent(filtered[i].title)}',
                              ),
                            ),
                          ),
                          if (i != filtered.length - 1)
                            const SizedBox(height: 10),
                        ],
                      ],
                    );
                  },
                ),
                const SizedBox(height: 18),
                Text(
                  'Astuce : appuyez longuement sur un message pour y réagir, '
                  'le modifier ou le supprimer.',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: colors.outline,
                    height: 1.45,
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(999),
      child: AnimatedContainer(
        duration: appMotion(context, const Duration(milliseconds: 180)),
        curve: Curves.easeOut,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
        decoration: BoxDecoration(
          color: selected ? colors.primary : colors.surfaceContainerLowest,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(
            color: selected
                ? colors.primary
                : colors.outlineVariant.withValues(alpha: 0.55),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 16,
              color: selected ? colors.onPrimary : colors.onSurfaceVariant,
            ),
            const SizedBox(width: 6),
            Text(
              label,
              style: Theme.of(context).textTheme.labelMedium?.copyWith(
                color: selected ? colors.onPrimary : colors.onSurface,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ConversationTile extends StatelessWidget {
  const _ConversationTile({
    required this.conversation,
    required this.index,
    required this.onTap,
  });

  final ConversationInfo conversation;
  final int index;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final isCircle = conversation.kind == 'circle';
    final unread = conversation.unreadCount > 0;

    return PressableScale(
      onTap: onTap,
      borderRadius: BorderRadius.circular(22),
      semanticLabel: 'Ouvrir la discussion ${conversation.title}',
      child: SurfaceCard(
        padding: const EdgeInsets.all(15),
        borderColor: unread
            ? colors.secondary.withValues(alpha: 0.45)
            : null,
        child: Row(
          children: [
            Stack(
              clipBehavior: Clip.none,
              children: [
                InitialsAvatar(
                  name: conversation.title,
                  size: 52,
                  seed: index + (isCircle ? 0 : 2),
                ),
                Positioned(
                  right: -4,
                  bottom: -4,
                  child: Container(
                    width: 22,
                    height: 22,
                    decoration: BoxDecoration(
                      color: colors.surfaceContainerLowest,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: colors.outlineVariant,
                      ),
                    ),
                    child: Icon(
                      isCircle
                          ? Icons.groups_outlined
                          : Icons.person_outline_rounded,
                      size: 12,
                      color: colors.secondary,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    conversation.title,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: unread ? FontWeight.w700 : FontWeight.w600,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 3),
                  Text(
                    conversation.lastMessagePreview,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: colors.onSurfaceVariant,
                      height: 1.35,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            const SizedBox(width: 10),
            Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                if (conversation.lastMessageAt != null)
                  Text(
                    _formatTime(conversation.lastMessageAt!),
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: unread ? colors.secondary : colors.outline,
                      fontWeight: unread ? FontWeight.w700 : FontWeight.w500,
                    ),
                  ),
                const SizedBox(height: 6),
                if (unread)
                  Container(
                    constraints: const BoxConstraints(minWidth: 21),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.terracotta,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      conversation.unreadCount > 99
                          ? '99+'
                          : '${conversation.unreadCount}',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  )
                else
                  Icon(
                    Icons.arrow_forward_rounded,
                    size: 16,
                    color: colors.outline,
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  static String _formatTime(DateTime dt) {
    final local = dt.toLocal();
    final now = DateTime.now();
    if (local.year == now.year &&
        local.month == now.month &&
        local.day == now.day) {
      return '${local.hour.toString().padLeft(2, '0')}:'
          '${local.minute.toString().padLeft(2, '0')}';
    }
    return '${local.day.toString().padLeft(2, '0')}/'
        '${local.month.toString().padLeft(2, '0')}';
  }
}
