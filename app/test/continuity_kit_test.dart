/// Vérifie le mécanisme 2-de-2 du kit de continuité (D-38 / D-54).
library;

import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:lavie_quibouscule/features/transmission/continuity_kit_repository.dart';

void main() {
  test('les deux parts reconstituent la clé par XOR', () async {
    final key = Uint8List.fromList(List<int>.generate(32, (i) => i));
    final draft = await const ContinuityKitService().generate(
      ownerName: 'Alice',
      contactAName: 'Bob',
      contactBName: 'Camille',
      keyBase64: base64Encode(key),
      version: 1,
      createdAt: DateTime(2026, 12, 5),
    );

    final shareA = base64Decode(draft.shareA);
    final shareB = base64Decode(draft.shareB);
    expect(shareA.length, 32);
    expect(shareB.length, 32);

    final combined = Uint8List.fromList(
      List<int>.generate(32, (i) => shareA[i] ^ shareB[i]),
    );
    expect(combined, key);
    expect(draft.shareA, isNot(draft.shareB));
  });

  test('le test du kit accepte les bonnes parts et refuse une altération',
      () async {
    final key = base64Encode(List<int>.generate(32, (i) => i * 2));
    final draft = await const ContinuityKitService().generate(
      ownerName: 'Alice',
      contactAName: 'Bob',
      contactBName: 'Camille',
      keyBase64: key,
      version: 1,
      createdAt: DateTime(2026, 12, 5),
    );

    expect(
      const ContinuityKitService().verifyShares(
        shareA: draft.shareA,
        shareB: draft.shareB,
        keyBase64: key,
      ),
      isTrue,
    );
    expect(
      const ContinuityKitService().verifyShares(
        shareA: draft.shareA,
        shareB: 'AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA=',
        keyBase64: key,
      ),
      isFalse,
    );
  });

  test('le kit produit deux PDF distincts', () async {
    final draft = await const ContinuityKitService().generate(
      ownerName: 'Alice',
      contactAName: 'Bob',
      contactBName: 'Camille',
      keyBase64: base64Encode(List<int>.generate(32, (i) => 255 - i)),
      version: 3,
      createdAt: DateTime(2026, 12, 5),
    );

    expect(draft.pdfA.length, greaterThan(4));
    expect(draft.pdfB.length, greaterThan(4));
    expect(utf8.decode(draft.pdfA.sublist(0, 4)), '%PDF');
    expect(utf8.decode(draft.pdfB.sublist(0, 4)), '%PDF');
    expect(draft.pdfA, isNot(draft.pdfB));
  });
}
