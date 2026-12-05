/// Archive chiffrée du kit de continuité (D-54 / D-58).
///
/// Le ZIP contient un manifeste chiffré (titres, enveloppes, destinataires)
/// et les pièces jointes déjà chiffrées. Aucun contenu en clair n'est inclus.
library;

import 'dart:convert';
import 'dart:typed_data';

import 'package:archive/archive.dart';

import 'legacy_messages_repository.dart';

class ContinuityKitArchiveService {
  const ContinuityKitArchiveService();

  Future<Uint8List> build({
    required LegacyMessagesRepository repository,
    required LegacyCryptoService crypto,
    required String keyBase64,
    required String ownerName,
    required int version,
    required DateTime createdAt,
  }) async {
    final messages = await repository.fetchMine();
    final archive = Archive();
    final entries = <Map<String, dynamic>>[];

    for (final message in messages) {
      if (message.status == 'draft') continue;
      final attachments = await repository.fetchAttachments(message.id);
      final attachmentEntries = <Map<String, dynamic>>[];

      for (final attachment in attachments) {
        final cipher = await repository.downloadAttachment(attachment);
        // Le nom d'origine reste dans le manifeste chiffré : le nom du
        // fichier dans le ZIP ne doit pas révéler de métadonnées.
        final archivePath = cipher == null
            ? null
            : 'pieces-jointes/${attachment.id}.enc';
        if (cipher != null && archivePath != null) {
          archive.addFile(
            ArchiveFile(archivePath, cipher.length, cipher),
          );
        }
        attachmentEntries.add({
          'id': attachment.id,
          'file_name': attachment.fileName,
          'mime_type': attachment.mimeType,
          'kind': attachment.kind,
          'size_bytes': attachment.sizeBytes,
          'envelope': attachment.envelope,
          'archive_path': archivePath,
          'missing': cipher == null,
        });
      }

      entries.add({
        'id': message.id,
        'title': message.title,
        'delivery_mode': message.deliveryMode,
        'delivery_date': message.deliveryDate.toIso8601String().split('T').first,
        'created_at': message.createdAt.toIso8601String(),
        'status': message.status,
        'recipients': message.recipients,
        'content_envelope': message.contentEnvelope,
        'attachments': attachmentEntries,
      });
    }

    final manifest = {
      'format': 'laviequibouscule.continuity.v1',
      'owner': ownerName,
      'version': version,
      'generated_at': createdAt.toUtc().toIso8601String(),
      'key_derivation': 'XOR des parts A et B (32 octets)',
      'messages': entries,
    };

    final envelope = await crypto.encryptBytesWithKey(
      Uint8List.fromList(utf8.encode(jsonEncode(manifest))),
      keyBase64,
    );
    final manifestBytes = utf8.encode(jsonEncode(envelope));
    archive.addFile(
      ArchiveFile('manifest.enc', manifestBytes.length, manifestBytes),
    );

    final readme = _readme(version, createdAt);
    final readmeBytes = utf8.encode(readme);
    archive.addFile(
      ArchiveFile('LISEZ-MOI.txt', readmeBytes.length, readmeBytes),
    );

    final zip = ZipEncoder().encode(archive);
    return Uint8List.fromList(zip);
  }

  String _readme(int version, DateTime createdAt) {
    final date =
        '${createdAt.day.toString().padLeft(2, '0')}/'
        '${createdAt.month.toString().padLeft(2, '0')}/${createdAt.year}';
    return '''
KIT DE CONTINUITÉ — DONNÉES CHIFFRÉES
Version $version — générée le $date

Ce fichier contient :
- manifest.enc : le manifeste JSON chiffré (messages, destinataires,
  enveloppes de contenu, métadonnées des pièces jointes) ;
- pieces-jointes/*.enc : les pièces jointes déjà chiffrées.

Aucun contenu n'est en clair. Pour lire les données :
1. Réunissez les deux parts PDF (A et B).
2. Décodez les deux parts Base64 (32 octets chacune).
3. Combinez-les par XOR, octet par octet, pour retrouver la clé.
4. Déchiffrez manifest.enc avec XChaCha20-Poly1305 et cette clé.
5. Déchiffrez chaque fichier .enc avec l'enveloppe indiquée dans le manifeste.

Cette archive ne remplace pas les PDF de parts : sans les deux parts,
elle reste illisible.
''';
  }
}
