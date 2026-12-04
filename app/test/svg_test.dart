/// Vérifie que les illustrations SVG du projet se chargent sans erreur.
///
/// Pourquoi ce test existe : les écrans référencent les SVG par leur nom
/// de fichier (`SvgPicture.asset('assets/illustrations/...')`). Si un
/// fichier est renommé ou retiré de `pubspec.yaml`, l'app planterait au
/// runtime — ce test le détecte avant.
library;

import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('SVG illustrations se chargent', (tester) async {
    for (final asset in [
      'assets/illustrations/walking-together_2u0k.svg',
      'assets/illustrations/houses_owky.svg',
      'assets/illustrations/mailbox_j5kg.svg',
      'assets/illustrations/sign-up_qamz.svg',
    ]) {
      await tester.pumpWidget(MaterialApp(
        home: Scaffold(body: SvgPicture.asset(asset, height: 100)),
      ));
      await tester.pumpAndSettle();
      expect(find.byType(SvgPicture), findsOneWidget, reason: asset);
      // Vérifie qu'aucune exception n'a été levée
      expect(tester.takeException(), isNull, reason: asset);
    }
  });
}
