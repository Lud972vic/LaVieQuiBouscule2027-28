import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_svg/flutter_svg.dart';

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
