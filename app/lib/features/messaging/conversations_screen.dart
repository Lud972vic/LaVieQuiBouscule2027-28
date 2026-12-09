import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../core/providers.dart';
import '../../l10n/app_localizations.dart';
import '../../theme/app_theme.dart';
import '../../ui/app_motion.dart';
import '../../ui/brand.dart';
import 'messaging_repository.dart';

final conversationsProvider =
    FutureProvider.autoDispose<List<ConversationInfo>>(
      (ref) => ref.watch(messagingRepositoryProvider).fetchConversations(),
    );

enum _ConversationFilter { all, circles, direct, media }

/// Écran « Discussions » : liste de toutes les conversations.
///
/// Route : `/conversations` (branche 3 du shell de navigation).
///
/// Affiche les salons de cercle ET les échanges privés (kind = 'circle'
/// ou 'direct'), avec recherche texte et filtres (voir [_ConversationFilter]).
/// Chaque tuile montre le dernier message, son auteur et le nombre de
/// non-lus ; taper dessus ouvre `/chat/:id` (chat_screen.dart).
///
/// Les données viennent de `conversationsProvider` →
/// `MessagingRepository.fetchConversations()` (RPC `my_conversations`).
/// Le même provider alimente le badge « non lus » de la barre du bas
/// (voir `navUnreadMessagesProvider` dans app_shell.dart).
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

  RealtimeChannel? _channel;
  SupabaseClient? _client;
  Timer? _debounce;

  @override
  void initState() {
    super.initState();
    // La liste se met à jour quand un message arrive, sans tirer pour
    // rafraîchir ni changer d'écran.
    final client = ref.read(supabaseClientProvider);
    _client = client;
    _channel = client
        .channel('conversations-list')
        .onPostgresChanges(
          event: PostgresChangeEvent.all,
          schema: 'public',
          table: 'messages',
          callback: (_) {
            _debounce?.cancel();
            _debounce = Timer(const Duration(milliseconds: 300), () {
              if (mounted) ref.invalidate(conversationsProvider);
            });
          },
        )
        .subscribe();
  }

  @override
  void dispose() {
    _debounce?.cancel();
    final channel = _channel;
    if (channel != null) _client?.removeChannel(channel);
    _searchController.dispose();
    super.dispose();
  }

  String _conversationCount(int count) {
    if (count == 0) return 'Aucune';
    return '$count conversation${count > 1 ? 's' : ''}';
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
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 960),
                child: ListView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 34),
                  children: [
                    PageIntro(
                      eyebrow: AppLocalizations.of(context)!.conversationsEyebrow,
                      title: AppLocalizations.of(context)!.conversationsTitle,
                      subtitle:
                          AppLocalizations.of(context)!.conversationsSubtitle,
                      trailing: conversations.hasValue
                          ? StatusPill(
                              label: _conversationCount(
                                conversations.value!.length,
                              ),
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
                          hintText: AppLocalizations.of(context)!.conversationsSearchHint,
                          prefixIcon: const Icon(Icons.search_rounded),
                          suffixIcon: _query.isEmpty
                              ? null
                              : IconButton(
                                  tooltip: AppLocalizations.of(context)!.convClearSearch,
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
                            label: AppLocalizations.of(context)!.convFilterAll,
                            icon: Icons.all_inclusive_rounded,
                            selected: _filter == _ConversationFilter.all,
                            onTap: () => setState(
                              () => _filter = _ConversationFilter.all,
                            ),
                          ),
                          _FilterChip(
                            label: AppLocalizations.of(context)!.convFilterCircles,
                            icon: Icons.groups_outlined,
                            selected: _filter == _ConversationFilter.circles,
                            onTap: () => setState(
                              () => _filter = _ConversationFilter.circles,
                            ),
                          ),
                          _FilterChip(
                            label: AppLocalizations.of(context)!.convFilterDirect,
                            icon: Icons.person_outline_rounded,
                            selected: _filter == _ConversationFilter.direct,
                            onTap: () => setState(
                              () => _filter = _ConversationFilter.direct,
                            ),
                          ),
                          _FilterChip(
                            label: AppLocalizations.of(context)!.convFilterMedia,
                            icon: Icons.perm_media_outlined,
                            selected: _filter == _ConversationFilter.media,
                            onTap: () => setState(
                              () => _filter = _ConversationFilter.media,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 18),
                    AnimatedSwitcher(
                      duration: appMotion(
                        context,
                        const Duration(milliseconds: 240),
                      ),
                      switchInCurve: Curves.easeOutCubic,
                      switchOutCurve: Curves.easeInCubic,
                      // Évite que l'ancienne liste reste visible sous la
                      // nouvelle pendant le fondu (effet de double carte).
                      layoutBuilder: (currentChild, previousChildren) =>
                          currentChild ?? const SizedBox.shrink(),
                      transitionBuilder: (child, animation) {
                        final slide = Tween<Offset>(
                          begin: const Offset(0, 0.025),
                          end: Offset.zero,
                        ).animate(animation);
                        return FadeTransition(
                          opacity: animation,
                          child: SlideTransition(
                            position: slide,
                            child: child,
                          ),
                        );
                      },
                      child: KeyedSubtree(
                        key: ValueKey(
                          '${_filter.name}-$_query-${conversations.hasValue}',
                        ),
                        child: conversations.when(
                      loading: () => const SkeletonList(
                        count: 4,
                        height: 76,
                        padding: EdgeInsets.zero,
                      ),
                      error: (error, _) => ErrorState(
                        message: 'Impossible de charger vos discussions pour le moment.',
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
                            _ConversationFilter.media =>
                              conversation.lastMessageIsMedia,
                          };
                          final matchesQuery =
                              _query.isEmpty ||
                              conversation.title.toLowerCase().contains(
                                _query,
                              ) ||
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
                              actionLabel: noConversation
                                  ? 'Voir mes cercles'
                                  : null,
                              onAction: noConversation
                                  // Branche du shell : `go` évite d'empiler
                                  // une seconde coquille de navigation.
                                  ? () => context.go('/circles')
                                  : null,
                            ),
                          );
                        }

                        return Column(
                          children: [
                            for (var i = 0; i < filtered.length; i++) ...[
                              FadeSlideIn(
                                duration: const Duration(milliseconds: 320),
                                delay: Duration(
                                  milliseconds: 20 + (i > 7 ? 7 : i) * 30,
                                ),
                                child: _ConversationTile(
                                  conversation: filtered[i],
                                  index: i,
                                  onTap: () => context.push(
                                    '/chat/${filtered[i].id}'
                                    '?title=${Uri.encodeComponent(filtered[i].title)}'
                                    '${filtered[i].kind == 'direct' ? '&direct=1' : ''}',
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
                      ),
                    ),
                    const SizedBox(height: 20),
                    SurfaceCard(
                      padding: const EdgeInsets.all(14),
                      child: Row(
                        children: [
                          const GradientIcon(
                            icon: Icons.auto_awesome_rounded,
                            size: 40,
                            radius: 12,
                            gradient: [
                              AppColors.terracottaSoft,
                              AppColors.terracotta,
                            ],
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              'Astuce : appuyez longuement sur un message pour y '
                              'réagir, le modifier ou le supprimer.',
                              style: Theme.of(context).textTheme.bodySmall
                                  ?.copyWith(
                                    color: colors.onSurfaceVariant,
                                    height: 1.45,
                                  ),
                            ),
                          ),
                        ],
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
          boxShadow: selected
              ? [
                  BoxShadow(
                    color: colors.primary.withValues(alpha: 0.18),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ]
              : null,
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
    final author = conversation.lastMessageAuthor?.trim();
    final preview =
        isCircle &&
            conversation.lastMessageAt != null &&
            author != null &&
            author.isNotEmpty
        ? '$author : ${conversation.lastMessagePreview}'
        : conversation.lastMessagePreview;

    return PressableScale(
      onTap: onTap,
      borderRadius: BorderRadius.circular(22),
      semanticLabel: 'Ouvrir la discussion ${conversation.title}',
      child: Stack(
        children: [
          SurfaceCard(
            padding: const EdgeInsets.fromLTRB(15, 14, 14, 14),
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
                      seed: conversation.title.length,
                    ),
                    Positioned(
                      right: -4,
                      bottom: -4,
                      child: Container(
                        width: 23,
                        height: 23,
                        decoration: BoxDecoration(
                          color: unread
                              ? colors.secondaryContainer
                              : colors.surfaceContainerLowest,
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: unread
                                ? colors.secondary.withValues(alpha: 0.5)
                                : colors.outlineVariant,
                          ),
                        ),
                        child: Icon(
                          isCircle
                              ? Icons.groups_rounded
                              : Icons.person_rounded,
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
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              conversation.title,
                              style: Theme.of(context).textTheme.titleMedium
                                  ?.copyWith(
                                    fontWeight: unread
                                        ? FontWeight.w700
                                        : FontWeight.w600,
                                  ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          const SizedBox(width: 8),
                          if (conversation.lastMessageAt != null)
                            Text(
                              _formatTime(conversation.lastMessageAt!),
                              style: Theme.of(context).textTheme.labelSmall
                                  ?.copyWith(
                                    color: unread
                                        ? colors.secondary
                                        : colors.outline,
                                    fontWeight: unread
                                        ? FontWeight.w700
                                        : FontWeight.w500,
                                  ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 5),
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              preview,
                              style: Theme.of(context).textTheme.bodySmall
                                  ?.copyWith(
                                    color: unread
                                        ? colors.onSurface
                                        : colors.onSurfaceVariant,
                                    height: 1.35,
                                    fontWeight: unread
                                        ? FontWeight.w500
                                        : FontWeight.w400,
                                  ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          const SizedBox(width: 8),
                          if (unread)
                            Container(
                              constraints: const BoxConstraints(minWidth: 22),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 7,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.terracotta,
                                borderRadius: BorderRadius.circular(999),
                                boxShadow: [
                                  BoxShadow(
                                    color: AppColors.terracotta.withValues(
                                      alpha: 0.3,
                                    ),
                                    blurRadius: 8,
                                    offset: const Offset(0, 3),
                                  ),
                                ],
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
                              Icons.chevron_right_rounded,
                              size: 19,
                              color: colors.outline,
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          if (unread)
            Positioned(
              left: 0,
              top: 20,
              bottom: 20,
              child: Container(
                width: 3,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [AppColors.terracottaSoft, AppColors.terracotta],
                  ),
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
            ),
        ],
      ),
    );
  }

  static const _monthsShort = [
    'janv.', 'févr.', 'mars', 'avr.', 'mai', 'juin',
    'juil.', 'août', 'sept.', 'oct.', 'nov.', 'déc.',
  ];

  /// Date + heure du dernier message : heure seule si aujourd'hui,
  /// « Hier » hier, sinon « 3 déc. 14:32 ».
  static String _formatTime(DateTime dt) {
    final local = dt.toLocal();
    final now = DateTime.now();
    final time =
        '${local.hour.toString().padLeft(2, '0')}:'
        '${local.minute.toString().padLeft(2, '0')}';
    final today = DateTime(now.year, now.month, now.day);
    final day = DateTime(local.year, local.month, local.day);
    final diff = today.difference(day).inDays;
    if (diff == 0) return time;
    if (diff == 1) return 'Hier $time';
    if (diff < 7) {
      const days = ['lun.', 'mar.', 'mer.', 'jeu.', 'ven.', 'sam.', 'dim.'];
      return '${days[local.weekday - 1]} $time';
    }
    return '${local.day} ${_monthsShort[local.month - 1]} $time';
  }
}
