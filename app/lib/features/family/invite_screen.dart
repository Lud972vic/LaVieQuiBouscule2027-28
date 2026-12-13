import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../ui/brand.dart';
import 'family_repository.dart';

class InviteScreen extends ConsumerStatefulWidget {
  const InviteScreen({super.key});

  @override
  ConsumerState<InviteScreen> createState() => _InviteScreenState();
}

class _InviteScreenState extends ConsumerState<InviteScreen> {
  final _emailController = TextEditingController();
  String? _circleId;
  String _role = 'member';
  bool _sending = false;
  String? _error;

  static final _emailPattern = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final email = _emailController.text.trim().toLowerCase();
    if (_circleId == null) {
      setState(() => _error = 'Choisissez un cercle.');
      return;
    }
    if (!_emailPattern.hasMatch(email)) {
      setState(() => _error = 'Adresse e-mail invalide.');
      return;
    }
    setState(() {
      _sending = true;
      _error = null;
    });
    try {
      await ref.read(familyRepositoryProvider).inviteToCircle(
            circleId: _circleId!,
            email: email,
            role: _role,
          );
      if (!mounted) return;
      _emailController.clear();
      setState(() => _circleId = null);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Invitation envoyée.')),
      );
    } catch (_) {
      if (mounted) {
        setState(
          () => _error = 'Envoi impossible. Vous devez être propriétaire ou '
              'administrateur du cercle.',
        );
      }
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final circles = ref.watch(myCirclesProvider);
    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        leading: const Padding(
          padding: EdgeInsets.only(left: 8),
          child: SoftBackButton(fallbackLocation: '/circles'),
        ),
        leadingWidth: 64,
        title: const Text('Inviter un proche'),
      ),
      body: AppBackground(
        child: SafeArea(
          top: false,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 40),
            children: [
              const PageIntro(
                eyebrow: 'FAIRE GRANDIR LE CERCLE',
                title: 'Inviter un proche',
                subtitle: 'Choisissez le cercle, saisissez l’adresse e-mail et '
                    'le rôle. La personne recevra une notification et un '
                    'e-mail d’invitation.',
              ),
              const SizedBox(height: 20),
              SurfaceCard(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    circles.when(
                      loading: () => const LinearProgressIndicator(),
                      error: (_, _) => Text(
                        'Impossible de charger vos cercles.',
                        style: TextStyle(color: colors.error),
                      ),
                      data: (list) {
                        if (list.isEmpty) {
                          return const Text(
                            'Créez d’abord un cercle pour inviter un proche.',
                          );
                        }
                        return DropdownButtonFormField<String>(
                          initialValue: _circleId,
                          decoration: const InputDecoration(
                            labelText: 'Cercle',
                            prefixIcon: Icon(Icons.groups_outlined),
                          ),
                          items: [
                            for (final circle in list)
                              DropdownMenuItem(
                                value: circle.id,
                                child: Text(
                                  circle.name,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                          ],
                          onChanged: (value) =>
                              setState(() => _circleId = value),
                        );
                      },
                    ),
                    const SizedBox(height: 14),
                    TextField(
                      controller: _emailController,
                      keyboardType: TextInputType.emailAddress,
                      autocorrect: false,
                      onChanged: (_) {
                        if (_error != null) setState(() => _error = null);
                      },
                      decoration: InputDecoration(
                        labelText: 'Adresse e-mail',
                        prefixIcon: const Icon(Icons.mail_outline_rounded),
                        errorText: _error,
                      ),
                    ),
                    const SizedBox(height: 14),
                    DropdownButtonFormField<String>(
                      initialValue: _role,
                      decoration: const InputDecoration(
                        labelText: 'Rôle',
                        prefixIcon: Icon(Icons.badge_outlined),
                      ),
                      items: const [
                        DropdownMenuItem(
                          value: 'member',
                          child: Text('Membre'),
                        ),
                        DropdownMenuItem(
                          value: 'admin',
                          child: Text('Administrateur'),
                        ),
                      ],
                      onChanged: (value) =>
                          setState(() => _role = value ?? 'member'),
                    ),
                    const SizedBox(height: 18),
                    FilledButton.icon(
                      onPressed: _sending ? null : _send,
                      icon: _sending
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(Icons.person_add_alt_1_rounded),
                      label: Text(
                        _sending ? 'Envoi…' : 'Envoyer l’invitation',
                      ),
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
