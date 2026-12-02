import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';

import 'family_repository.dart';

final myCirclesProvider = FutureProvider.autoDispose<List<MyCircle>>(
  (ref) => ref.watch(familyRepositoryProvider).fetchMyCircles(),
);

/// Liste des cercles familiaux de l'utilisateur + création.
class CirclesScreen extends ConsumerWidget {
  const CirclesScreen({super.key});

  Future<void> _createCircle(BuildContext context, WidgetRef ref) async {
    final controller = TextEditingController();
    final name = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Nouveau cercle'),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: const InputDecoration(
            labelText: 'Nom du cercle',
            hintText: 'Ex. Famille Martin',
          ),
          onSubmitted: (value) => Navigator.pop(context, value),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Annuler'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, controller.text),
            child: const Text('Créer'),
          ),
        ],
      ),
    );

    if (name == null || name.trim().isEmpty || !context.mounted) return;

    try {
      final circleId = await ref
          .read(familyRepositoryProvider)
          .createCircle(name);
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

    return Scaffold(
      appBar: AppBar(title: const Text('Mes cercles')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _createCircle(context, ref),
        icon: const Icon(Icons.add),
        label: const Text('Créer'),
      ),
      body: circles.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) =>
            Center(child: Text('Erreur de chargement : $error')),
        data: (list) => list.isEmpty
            ? Center(
                child: Padding(
                  padding: const EdgeInsets.all(32),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      SvgPicture.asset(
                        'assets/illustrations/houses_owky.svg',
                        height: 110,
                      ),
                      const SizedBox(height: 24),
                      Text(
                        'Vous ne faites encore partie d’aucun cercle.\n'
                        'Créez le vôtre ou attendez une invitation.',
                        style: Theme.of(context).textTheme.bodyLarge,
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
              )
            : RefreshIndicator(
                onRefresh: () async => ref.invalidate(myCirclesProvider),
                child: ListView.separated(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.all(16),
                  itemCount: list.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 12),
                  itemBuilder: (context, index) {
                    final circle = list[index];
                    return Card(
                      child: ListTile(
                        leading: Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                              colors: [Color(0xFFC47D62), Color(0xFF8B422A)],
                            ),
                            borderRadius: BorderRadius.circular(12),
                            boxShadow: [
                              BoxShadow(
                                color: const Color(0xFFC47D62)
                                    .withValues(alpha: 0.3),
                                blurRadius: 8,
                                offset: const Offset(0, 3),
                              ),
                            ],
                          ),
                          child: const Icon(
                            Icons.groups_outlined,
                            color: Colors.white,
                          ),
                        ),
                        title: Text(circle.name),
                        subtitle: Text('Votre rôle : ${circle.role}'),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () => context.push('/circles/${circle.id}'),
                      ),
                    );
                  },
                ),
              ),
      ),
    );
  }
}
