import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_localizations/flutter_localizations.dart'
    show GlobalWidgetsLocalizations;
import 'package:flutter_quill/flutter_quill.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// L'éditeur de documents (flutter_quill) exige ses propres traductions.
///
/// Sans `FlutterQuillLocalizations.delegate` dans `MaterialApp`, l'écran
/// « Modifier le document » plante au premier rendu avec
/// « FlutterQuillLocalizations instance is required and could not found ».
/// Ce test vérifie que la configuration utilisée dans `main.dart` fonctionne
/// et que la locale française est bien résolue.
void main() {
  testWidgets('Quill trouve ses traductions avec la configuration de l’app', (
    tester,
  ) async {
    final controller = QuillController.basic();
    addTearDown(controller.dispose);

    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('fr'),
        supportedLocales: const [Locale('fr')],
        // ⚠️ Doit rester synchronisé avec `lib/main.dart`.
        localizationsDelegates: const [
          FlutterQuillLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        home: Scaffold(
          body: QuillEditor.basic(controller: controller),
        ),
      ),
    );

    expect(tester.takeException(), isNull);
    final context = tester.element(find.byType(QuillEditor));
    expect(FlutterQuillLocalizations.of(context), isNotNull);
    expect(
      FlutterQuillLocalizations.of(context)!.localeName,
      startsWith('fr'),
    );
  });
}
