/// Vérifie le format de contenu des documents familiaux (Delta Quill).
///
/// La base stocke `{"ops": [...]}`, alors que `Document.fromJson` attend
/// la liste `ops`. Une erreur ici rendrait tous les documents vides.
library;

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_localizations/flutter_localizations.dart'
    show GlobalWidgetsLocalizations;
import 'package:flutter_quill/flutter_quill.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lavie_quibouscule/features/documents/document_composer_dialog.dart';
import 'package:lavie_quibouscule/features/documents/document_preview_dialog.dart';
import 'package:lavie_quibouscule/features/documents/documents_repository.dart';
import 'package:material_ui/material_ui.dart';

/// Faux repository : enregistre le titre reçu sans toucher à Supabase.
class _FakeDocumentsRepository implements DocumentsRepository {
  String? createdTitle;
  bool shared = false;

  @override
  Future<String> createDocument({
    required String circleId,
    required String title,
    required String contentJson,
  }) async {
    createdTitle = title;
    return 'doc-test';
  }

  @override
  Future<void> shareInCircleChat(String documentId) async {
    shared = true;
  }

  @override
  Future<List<FamilyDocument>> fetchDocuments(String circleId) async =>
      const [];

  @override
  Future<FamilyDocument> fetchDocument(String documentId) async =>
      throw UnimplementedError();

  @override
  Future<void> updateDocument({
    required String documentId,
    required String title,
    required String contentJson,
  }) async {}

  @override
  Future<void> deleteDocument(String documentId) async {}
}

FamilyDocument _document(String content) {
  return FamilyDocument(
    id: 'doc-1',
    circleId: 'circle-1',
    title: 'Recette de famille',
    contentJson: content,
    createdBy: 'user-1',
    createdAt: DateTime(2026, 12, 4, 10),
    updatedAt: DateTime(2026, 12, 4, 11),
  );
}

void main() {
  test('deltaOps extrait la liste de la map {"ops": ...}', () {
    final doc = _document('{"ops":[{"insert":"Ingrédients\\n"}]}');
    expect(doc.deltaOps, hasLength(1));
    expect((doc.deltaOps.first as Map)['insert'], 'Ingrédients\n');
  });

  test('deltaOps accepte une liste brute', () {
    final doc = _document('[{"insert":"Bonjour\\n"}]');
    expect((doc.deltaOps.first as Map)['insert'], 'Bonjour\n');
  });

  test('deltaOps ne casse pas sur un contenu illisible', () {
    expect(_document('pas du json').deltaOps, isEmpty);
    expect(_document('{}').deltaOps, isEmpty);
  });

  testWidgets('l’aperçu affiche le texte et demande l’édition', (tester) async {
    final doc = _document('{"ops":[{"insert":"La recette de mamie\\n"}]}');
    var editRequested = false;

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
          body: Builder(
            builder: (context) => Center(
              child: TextButton(
                onPressed: () => showDocumentPreview(
                  context,
                  doc,
                  onEdit: () => editRequested = true,
                ),
                child: const Text('Ouvrir'),
              ),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Ouvrir'));
    await tester.pumpAndSettle();

    expect(find.text('Recette de famille'), findsOneWidget);
    // Quill dessine le texte dans un RichText (pas un widget Text).
    expect(
      find.byWidgetPredicate(
        (widget) =>
            widget is RichText &&
            widget.text.toPlainText().contains('La recette de mamie'),
      ),
      findsOneWidget,
    );
    expect(find.text('Modifier'), findsOneWidget);

    await tester.tap(find.text('Modifier'));
    await tester.pumpAndSettle();
    expect(editRequested, isTrue);
    expect(tester.takeException(), isNull);
  });

  testWidgets('la création depuis le chat transmet le titre et partage', (
    tester,
  ) async {
    final fake = _FakeDocumentsRepository();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          documentsRepositoryProvider.overrideWithValue(fake),
        ],
        child: MaterialApp(
          locale: const Locale('fr'),
          supportedLocales: const [Locale('fr')],
          localizationsDelegates: const [
            FlutterQuillLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          home: Scaffold(
            body: Consumer(
              builder: (context, ref, _) => Center(
                child: TextButton(
                  onPressed: () => showDocumentComposer(
                    context,
                    ref,
                    circleId: 'circle-1',
                  ),
                  child: const Text('Créer'),
                ),
              ),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Créer'));
    await tester.pumpAndSettle();

    // Le champ titre est le seul TextField de la modale (Quill n'en est pas un).
    await tester.enterText(find.byType(TextField), 'Le potager de papi');
    await tester.tap(find.text('Publier'));
    await tester.pumpAndSettle();

    expect(fake.createdTitle, 'Le potager de papi');
    expect(fake.shared, isTrue);
    expect(tester.takeException(), isNull);
  });
}
