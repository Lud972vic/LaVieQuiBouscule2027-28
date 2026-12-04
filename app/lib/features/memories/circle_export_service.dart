/// Export complet des souvenirs d'un cercle (Phase 4, D-46) :
/// albums + médias, souvenirs de « Notre histoire » + médias, documents.
///
/// Construit un ZIP côté client, organisé par dossiers, avec des
/// manifestes JSON. Les médias sont récupérés via leurs URL signées.
library;

import 'dart:convert';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:file_saver/file_saver.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;

import '../documents/documents_repository.dart';
import 'memories_repository.dart';

class CircleExportResult {
  const CircleExportResult({
    required this.albums,
    required this.memories,
    required this.documents,
    required this.files,
  });

  final int albums;
  final int memories;
  final int documents;
  final int files;
}

class CircleExportService {
  CircleExportService({
    required this.memories,
    required this.documents,
  });

  final MemoriesRepository memories;
  final DocumentsRepository documents;

  Future<CircleExportResult> export({
    required String circleId,
    required String circleName,
    void Function(String)? onProgress,
  }) async {
    onProgress?.call('Lecture des albums et souvenirs…');
    final albums = await memories.fetchAlbums(circleId);
    final memoryList = await memories.fetchMemories(circleId);
    final documentList = await documents.fetchDocuments(circleId);

    final archive = Archive();
    final albumManifest = <Map<String, dynamic>>[];
    final memoryManifest = <Map<String, dynamic>>[];
    final documentManifest = <Map<String, dynamic>>[];
    var fileCount = 0;

    for (var i = 0; i < albums.length; i++) {
      final album = albums[i];
      onProgress?.call('Album ${i + 1}/${albums.length} : ${album.title}');
      final items = await memories.fetchAlbumItems(album.id);
      final albumFolder = _safe(album.title);
      final entries = <Map<String, dynamic>>[];
      for (var j = 0; j < items.length; j++) {
        final item = items[j];
        final bytes = await _download(item.media.signedUrl);
        if (bytes == null) continue;
        final name = '${_pad(j + 1)}-${_safe(item.media.fileName)}';
        archive.addFile(
          ArchiveFile('albums/$albumFolder/$name', bytes.length, bytes),
        );
        fileCount++;
        entries.add({
          'fichier': name,
          'legende': item.caption,
          'type': item.media.kind,
        });
      }
      albumManifest.add({
        'titre': album.title,
        'description': album.description,
        'medias': entries,
      });
    }

    for (var i = 0; i < memoryList.length; i++) {
      final memory = memoryList[i];
      onProgress?.call('Souvenir ${i + 1}/${memoryList.length}');
      String? fileName;
      final media = memory.media;
      if (media != null) {
        final bytes = await _download(media.signedUrl);
        if (bytes != null) {
          final ext = media.fileName.contains('.')
              ? media.fileName.split('.').last
              : 'bin';
          fileName = '${_pad(i + 1)}-${_safe(memory.title)}.$ext';
          archive.addFile(
            ArchiveFile('souvenirs/$fileName', bytes.length, bytes),
          );
          fileCount++;
        }
      }
      memoryManifest.add({
        'titre': memory.title,
        'date': (memory.memoryDate ?? memory.createdAt)
            .toIso8601String()
            .split('T')
            .first,
        'recit': memory.story,
        'fichier': fileName,
      });
    }

    for (var i = 0; i < documentList.length; i++) {
      final document = documentList[i];
      final text = _plainText(document);
      final bytes = utf8.encode(text);
      final name = '${_pad(i + 1)}-${_safe(document.title)}.txt';
      archive.addFile(ArchiveFile('documents/$name', bytes.length, bytes));
      fileCount++;
      documentManifest.add({
        'titre': document.title,
        'fichier': name,
        'delta': jsonDecode(document.contentJson),
      });
    }

    final manifests = {
      'cercle': circleName,
      'exporte_le': DateTime.now().toIso8601String(),
      'albums': albumManifest,
      'souvenirs': memoryManifest,
      'documents': documentManifest,
    };
    final manifestBytes = utf8.encode(
      const JsonEncoder.withIndent('  ').convert(manifests),
    );
    archive.addFile(
      ArchiveFile('souvenirs.json', manifestBytes.length, manifestBytes),
    );

    onProgress?.call('Création de l’archive ZIP…');
    final zip = ZipEncoder().encode(archive);
    await FileSaver.instance.saveFile(
      name: 'souvenirs-${_safe(circleName)}',
      bytes: Uint8List.fromList(zip),
      fileExtension: 'zip',
      mimeType: MimeType.custom,
      customMimeType: 'application/zip',
    );

    return CircleExportResult(
      albums: albums.length,
      memories: memoryList.length,
      documents: documentList.length,
      files: fileCount,
    );
  }

  Future<Uint8List?> _download(String url) async {
    if (url.isEmpty) return null;
    try {
      final response = await http.get(Uri.parse(url));
      if (response.statusCode != 200) return null;
      return response.bodyBytes;
    } catch (_) {
      return null;
    }
  }

  String _plainText(FamilyDocument document) {
    final buffer = StringBuffer();
    for (final op in document.deltaOps) {
      if (op is Map && op['insert'] is String) {
        buffer.write(op['insert'] as String);
      }
    }
    return buffer.toString();
  }

  String _safe(String value) {
    final cleaned = value
        .trim()
        .replaceAll(RegExp(r'[^\wÀ-ÿ\- ]+'), '')
        .replaceAll(RegExp(r'\s+'), '_');
    return cleaned.isEmpty ? 'sans_titre' : cleaned;
  }

  String _pad(int value) => value.toString().padLeft(2, '0');
}

final circleExportServiceProvider = Provider<CircleExportService>(
  (ref) => CircleExportService(
    memories: ref.watch(memoriesRepositoryProvider),
    documents: ref.watch(documentsRepositoryProvider),
  ),
);
