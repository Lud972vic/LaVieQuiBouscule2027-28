/// Vérifie que [LivelyIcon] reste purement décoratif : il anime l'icône
/// mais ne doit JAMAIS intercepter le tap de son parent (IconButton,
/// NavigationDestination, champ de formulaire…).
///
/// Pourquoi ce test existe : une première version utilisait un
/// `GestureDetector`, qui gagnait l'arène de gestes et rendait les
/// boutons inertes. Ce test empêche la régression.
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:lavie_quibouscule/ui/lively_icon.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('LivelyIcon laisse passer le tap au bouton parent', (
    tester,
  ) async {
    var taps = 0;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Center(
            child: IconButton(
              onPressed: () => taps++,
              icon: const LivelyIcon(icon: Icons.favorite_rounded),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.byType(LivelyIcon));
    await tester.pumpAndSettle();

    expect(taps, 1);
    expect(tester.takeException(), isNull);
  });
}
