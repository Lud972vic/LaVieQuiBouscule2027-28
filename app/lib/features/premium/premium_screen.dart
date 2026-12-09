/// Écran Premium et abonnement Stripe (D-61).
///
/// Route : `/premium`. Le paiement se fait sur Stripe Checkout ; le
/// webhook met à jour `subscriptions`, puis `my_premium_status()`.
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../l10n/app_localizations.dart';
import '../../ui/brand.dart';
import 'premium_repository.dart';
import '../tours/guided_tour.dart';

class PremiumScreen extends ConsumerStatefulWidget {
  const PremiumScreen({super.key});

  @override
  ConsumerState<PremiumScreen> createState() => _PremiumScreenState();
}

class _PremiumScreenState extends ConsumerState<PremiumScreen> {
  bool _busy = false;

  Future<void> _checkout() async {
    await _openStripe(
      () => ref.read(premiumRepositoryProvider).createCheckout(),
      'Paiement indisponible. Vérifie que les fonctions Stripe sont '
          'servies et configurées.',
    );
  }

  Future<void> _manage() async {
    await _openStripe(
      () => ref.read(premiumRepositoryProvider).createPortal(),
      'Portail indisponible. Vérifie que la fonction Stripe est servie.',
    );
  }

  Future<void> _cancel(PremiumStatus status) async {
    final trial = status.status == 'trialing';
    final date = trial ? status.trialEnd : status.currentPeriodEnd;
    final label = date == null
        ? ''
        : '${date.day.toString().padLeft(2, '0')}/'
              '${date.month.toString().padLeft(2, '0')}/${date.year}';
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(trial ? 'Annuler l’essai ?' : 'Résilier Premium ?'),
        content: Text(
          trial
              ? 'Vous gardez l’accès Premium jusqu’au $label, sans débit. '
                    'Aucun engagement ne commencera.'
              : 'Premium reste actif jusqu’au $label. Aucun nouveau '
                    'prélèvement ne sera effectué.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Annuler'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(dialogContext).colorScheme.error,
            ),
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(trial ? 'Annuler l’essai' : 'Résilier'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    setState(() => _busy = true);
    try {
      await ref.read(premiumRepositoryProvider).cancelSubscription();
      ref.invalidate(premiumStatusProvider);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              trial
                  ? 'Essai annulé. Premium reste actif jusqu’au $label.'
                  : 'Résiliation programmée à la fin de la période.',
            ),
          ),
        );
      }
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              error is StateError
                  ? error.message
                  : 'Résiliation impossible.',
            ),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _openStripe(
    Future<String> Function() create,
    String errorMessage,
  ) async {
    setState(() => _busy = true);
    try {
      final url = await create();
      final opened = await launchUrl(
        Uri.parse(url),
        mode: LaunchMode.externalApplication,
      );
      if (!opened) throw StateError('Navigateur indisponible');
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(errorMessage)),
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final status = ref.watch(premiumStatusProvider);
    final query = GoRouterState.of(context).uri.queryParameters;
    final success = query['success'] == '1';
    final canceled = query['canceled'] == '1';

    return Scaffold(
      appBar: AppBar(
        leading: const Padding(
          padding: EdgeInsets.only(left: 8),
          child: SoftBackButton(fallbackLocation: '/profile'),
        ),
        leadingWidth: 64,
        title: Text(AppLocalizations.of(context)!.premiumTitle),
      ),
      body: AppBackground(
        child: SafeArea(
          top: false,
          child: status.when(
            loading: () => const Padding(
              padding: EdgeInsets.all(20),
              child: SkeletonList(count: 3, padding: EdgeInsets.zero),
            ),
            error: (_, _) => Padding(
              padding: const EdgeInsets.all(20),
              child: ErrorState(
                message: 'Impossible de charger le statut Premium.',
                onRetry: () => ref.invalidate(premiumStatusProvider),
              ),
            ),
            data: (value) => ListView(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 40),
              children: [
                if (success) ...[
                  const _Notice(
                    icon: Icons.check_circle_outline_rounded,
                    text:
                        'Paiement reçu. Le statut Premium peut prendre quelques '
                        'secondes pour apparaître. Actualise si besoin.',
                  ),
                  const SizedBox(height: 14),
                ],
                if (canceled) ...[
                  const _Notice(
                    icon: Icons.info_outline_rounded,
                    text: 'Paiement annulé. Aucun montant n’a été débité.',
                  ),
                  const SizedBox(height: 14),
                ],
                PageIntro(
                  eyebrow: 'Abonnement',
                  title: AppLocalizations.of(context)!.premiumTitle,
                  subtitle:
                      'Tout l’espace familial, la transmission et les souvenirs '
                      'réunis. 10 € par mois, engagement 12 mois.',
                ),
                const SizedBox(height: 18),
                if (value.isPremium)
                  TourAnchor(
                    id: 'premium_manage',
                    child: _ActiveCard(
                    status: value,
                    busy: _busy,
                    onManage: _manage,
                    onCancel: () => _cancel(value),
                    ),
                  )
                else
                  TourAnchor(
                    id: 'premium_cta',
                    child: _OfferCard(busy: _busy, onCheckout: _checkout),
                  ),
                const SizedBox(height: 18),
                const _BenefitsCard(),
                const SizedBox(height: 14),
                Text(
                  'Paiement sécurisé par Stripe. En mode test, aucune carte '
                  'réelle n’est débitée.',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _OfferCard extends StatelessWidget {
  const _OfferCard({required this.busy, required this.onCheckout});

  final bool busy;
  final VoidCallback onCheckout;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return SurfaceCard(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '10 €',
                style: Theme.of(context).textTheme.displaySmall?.copyWith(
                  color: colors.primary,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(width: 6),
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Text(
                  '/ mois',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ),
            ],
          ),
          Text(
            '15 jours offerts, puis engagement 12 mois à partir de la fin '
            'de l’essai.',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: colors.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: busy ? null : onCheckout,
              icon: busy
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.lock_outline_rounded, size: 18),
              label: Text(AppLocalizations.of(context)!.premiumStart),
            ),
          ),
        ],
      ),
    );
  }
}

class _ActiveCard extends StatelessWidget {
  const _ActiveCard({
    required this.status,
    required this.busy,
    required this.onManage,
    required this.onCancel,
  });

  final PremiumStatus status;
  final bool busy;
  final VoidCallback onManage;
  final VoidCallback onCancel;

  String _date(DateTime? value) => value == null
      ? '—'
      : '${value.day.toString().padLeft(2, '0')}/'
            '${value.month.toString().padLeft(2, '0')}/${value.year}';

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final trial = status.status == 'trialing' && status.trialEnd != null;
    final canCancel = trial ||
        status.commitmentEnd == null ||
        !DateTime.now().isBefore(status.commitmentEnd!);
    return SurfaceCard(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.workspace_premium_outlined, color: colors.primary),
              const SizedBox(width: 8),
              Text(
                trial ? 'Essai Premium' : 'Premium actif',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  color: colors.primary,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            trial
                ? 'Essai gratuit jusqu’au ${_date(status.trialEnd)}'
                : 'Prochaine échéance : ${_date(status.currentPeriodEnd)}',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          if (trial)
            Text(
              'Puis 10 €/mois, engagement jusqu’au '
              '${_date(status.commitmentEnd)}',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: colors.onSurfaceVariant,
              ),
            ),
          if (status.commitmentEnd != null)
            Text(
              'Engagement jusqu’au ${_date(status.commitmentEnd)}',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: colors.onSurfaceVariant,
              ),
            ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: busy ? null : onManage,
              icon: busy
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.manage_accounts_outlined, size: 18),
              label: Text(AppLocalizations.of(context)!.premiumManage),
            ),
          ),
          const SizedBox(height: 8),
          if (status.cancelAtPeriodEnd)
            Text(
              'Résiliation programmée à la fin de la période.',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: colors.onSurfaceVariant,
              ),
            )
          else if (canCancel)
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: busy ? null : onCancel,
                style: OutlinedButton.styleFrom(
                  foregroundColor: colors.error,
                  side: BorderSide(
                    color: colors.error.withValues(alpha: 0.35),
                  ),
                ),
                icon: const Icon(Icons.cancel_outlined, size: 18),
                label: Text(trial ? 'Annuler l’essai' : 'Résilier'),
              ),
            )
          else
            Text(
              'Résiliation possible à partir du '
              '${_date(status.commitmentEnd)}.',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: colors.onSurfaceVariant,
              ),
            ),
        ],
      ),
    );
  }
}

class _BenefitsCard extends StatelessWidget {
  const _BenefitsCard();

  static const _benefits = [
    'Créer et animer vos cercles familiaux',
    'Albums, souvenirs et documents sans limite de lecture',
    'Messages différés et contacts de confiance',
    'Kit de continuité et export chiffré',
    '250 Go de stockage familial',
  ];

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return SurfaceCard(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Ce que Premium débloque',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 10),
          for (final benefit in _benefits)
            Padding(
              padding: const EdgeInsets.only(bottom: 7),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    Icons.check_circle_outline_rounded,
                    size: 18,
                    color: colors.primary,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      benefit,
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _Notice extends StatelessWidget {
  const _Notice({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: colors.secondaryContainer,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: colors.onSecondaryContainer),
          const SizedBox(width: 9),
          Expanded(
            child: Text(
              text,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: colors.onSecondaryContainer,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class PremiumCard extends ConsumerWidget {
  const PremiumCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = Theme.of(context).colorScheme;
    final status = ref.watch(premiumStatusProvider).value;
    return SurfaceCard(
      padding: const EdgeInsets.all(18),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: colors.tertiaryContainer,
              borderRadius: BorderRadius.circular(13),
            ),
            child: Icon(
              Icons.workspace_premium_outlined,
              color: colors.onTertiaryContainer,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Premium',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                Text(
                  status?.isPremium == true
                      ? status?.status == 'trialing'
                            ? 'Essai en cours'
                            : 'Abonnement actif'
                      : '15 jours offerts · puis 10 €/mois',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          TextButton(
            onPressed: () => context.push('/premium'),
            child: Text(status?.isPremium == true ? AppLocalizations.of(context)!.premiumView : AppLocalizations.of(context)!.premiumDiscover),
          ),
        ],
      ),
    );
  }
}
