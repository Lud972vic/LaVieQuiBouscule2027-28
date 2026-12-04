/// Vérifie que les boutons du thème restent utilisables partout.
///
/// Pourquoi ce test existe : le thème définissait
/// `minimumSize: Size.fromHeight(...)`, soit une largeur minimale infinie.
/// Dans une AppBar, une Row ou les actions d'un dialogue (largeur non
/// bornée), Flutter levait « RenderBox was not laid out » et le bouton
/// devenait invisible/inerte. Ces tests empêchent la régression.
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:lavie_quibouscule/theme/app_theme.dart';
import 'package:material_ui/material_ui.dart';

Widget _app(Widget home) => MaterialApp(theme: AppTheme.light(), home: home);

void main() {
  testWidgets('FilledButton dans les actions d’une AppBar', (tester) async {
    await tester.pumpWidget(
      _app(
        Scaffold(
          appBar: AppBar(
            title: const Text('Titre'),
            actions: [
              Padding(
                padding: const EdgeInsets.only(right: 12),
                child: FilledButton.tonalIcon(
                  onPressed: () {},
                  icon: const Icon(Icons.check, size: 18),
                  label: const Text('Enregistrer'),
                ),
              ),
            ],
          ),
          body: const SizedBox.shrink(),
        ),
      ),
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('FilledButton dans une Row bornée en hauteur', (tester) async {
    await tester.pumpWidget(
      _app(
        Scaffold(
          body: Row(
            children: [
              const Expanded(child: Text('champ')),
              const SizedBox(width: 12),
              SizedBox(
                height: 56,
                child: FilledButton(
                  onPressed: () {},
                  child: const Text('Inviter'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('OutlinedButton dans une Row bornée en hauteur', (tester) async {
    await tester.pumpWidget(
      _app(
        Scaffold(
          body: Row(
            children: [
              const Expanded(child: Text('champ')),
              const SizedBox(width: 12),
              SizedBox(
                height: 56,
                child: OutlinedButton(
                  onPressed: () {},
                  child: const Text('Annuler'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('Boutons d’un dialogue visibles et cliquables', (tester) async {
    var confirmed = false;

    await tester.pumpWidget(
      _app(
        Scaffold(
          body: Builder(
            builder: (context) => Center(
              child: ElevatedButton(
                onPressed: () => showDialog<void>(
                  context: context,
                  builder: (dialogContext) => AlertDialog(
                    title: const Text('Titre'),
                    content: const Text('Contenu'),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(dialogContext),
                        child: const Text('Annuler'),
                      ),
                      FilledButton(
                        onPressed: () {
                          confirmed = true;
                          Navigator.pop(dialogContext);
                        },
                        child: const Text('OK'),
                      ),
                    ],
                  ),
                ),
                child: const Text('open'),
              ),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    expect(confirmed, isTrue);
    expect(tester.takeException(), isNull);
  });
}
