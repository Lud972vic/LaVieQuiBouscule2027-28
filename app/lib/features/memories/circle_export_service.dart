/// Export complet des souvenirs d'un cercle (Phase 4, D-46) :
/// albums + médias, souvenirs de « Notre histoire » + médias, documents
/// et **transcript HTML de la discussion du cercle**.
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
import '../messaging/messaging_repository.dart';
import 'memories_repository.dart';

class CircleExportResult {
  const CircleExportResult({
    required this.albums,
    required this.memories,
    required this.documents,
    required this.messages,
    required this.files,
  });

  final int albums;
  final int memories;
  final int documents;
  final int messages;
  final int files;
}

class CircleExportService {
  CircleExportService({
    required this.memories,
    required this.documents,
    required this.messaging,
  });

  final MemoriesRepository memories;
  final DocumentsRepository documents;
  final MessagingRepository messaging;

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
    final documentFiles = <String, String>{};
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
        final name = '${_pad(j + 1)}-${_safeFileName(item.media.fileName)}';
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
      documentFiles[document.id] = name;
      documentManifest.add({
        'titre': document.title,
        'fichier': name,
        'delta': jsonDecode(document.contentJson),
      });
    }


    var messageCount = 0;
    final conversations = await messaging.fetchConversations();
    ConversationInfo? circleConversation;
    for (final conversation in conversations) {
      if (conversation.kind == 'circle' &&
          conversation.circleId == circleId) {
        circleConversation = conversation;
        break;
      }
    }
    if (circleConversation != null) {
      onProgress?.call('Export de la discussion…');
      final chatMessages =
          await messaging.fetchAllMessages(circleConversation.id);
      messageCount = chatMessages.length;
      final html = await _buildChatHtml(
        circleName: circleName,
        messages: chatMessages,
        archive: archive,
        documentFiles: documentFiles,
      );
      final htmlBytes = utf8.encode(html);
      archive.addFile(
        ArchiveFile('chat/chat.html', htmlBytes.length, htmlBytes),
      );
      fileCount++;
    }

    final manifests = {
      'cercle': circleName,
      'exporte_le': DateTime.now().toIso8601String(),
      'albums': albumManifest,
      'souvenirs': memoryManifest,
      'documents': documentManifest,
      'chat': {
        'fichier': messageCount > 0 ? 'chat/chat.html' : null,
        'messages': messageCount,
      },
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
      messages: messageCount,
      files: fileCount,
    );
  }

  Future<String> _buildChatHtml({
    required String circleName,
    required List<ChatMessage> messages,
    required Archive archive,
    required Map<String, String> documentFiles,
  }) async {
    final buffer = StringBuffer();
    final exportedAt = DateTime.now().toLocal();
    buffer.write('<!doctype html><html lang="fr"><head><meta charset="utf-8">');
    buffer.write('<title>${_escape(circleName)} — Discussion</title>');
    buffer.write('''
<style>
:root{color-scheme:light}
body{margin:0;padding:32px 18px;background:#F7F4EE;color:#252B29;font:15px/1.55 system-ui,-apple-system,"Segoe UI",sans-serif}
main{max-width:760px;margin:0 auto}
header{margin-bottom:26px;padding-bottom:16px;border-bottom:1px solid #DCE5D9}
h1{margin:0 0 6px;font-family:Georgia,"Times New Roman",serif;font-size:30px;color:#263F39}
header p{margin:0;color:#55605B;font-size:13px}
h2{margin:28px 0 10px;font-size:13px;text-transform:uppercase;letter-spacing:.08em;color:#8B422A}
article{margin:0 0 10px;padding:11px 14px;background:#FFFDF9;border:1px solid #E7DED1;border-radius:14px}
article.mine{background:#263F39;color:#FFFDF9;border-color:#263F39}
article.mine .meta{color:#FFFDF9}
article.mine time{color:#C9D8D2}
.meta{display:flex;justify-content:space-between;gap:12px;font-size:12px;color:#55605B}
.meta strong{font-size:13px}
p{margin:6px 0 0;white-space:normal}
img{display:block;max-width:100%;max-height:420px;margin-top:8px;border-radius:10px}
video{display:block;max-width:100%;max-height:480px;margin-top:8px;border-radius:10px;background:#000}
audio{display:block;width:100%;margin-top:8px}
a{color:#8B422A}
article.mine a{color:#F3D2C4}
.doc{font-size:13px}
.reactions{margin-top:6px;font-size:13px;opacity:.85}
footer{margin-top:30px;color:#55605B;font-size:12px;text-align:center}
</style></head><body><main>''');
    buffer.write('<header><h1>${_escape(circleName)}</h1>');
    buffer.write(
      '<p>${messages.length} message${messages.length > 1 ? 's' : ''} · '
      'exporté le ${exportedAt.day.toString().padLeft(2, '0')}/'
      '${exportedAt.month.toString().padLeft(2, '0')}/${exportedAt.year} '
      'à ${exportedAt.hour.toString().padLeft(2, '0')}:'
      '${exportedAt.minute.toString().padLeft(2, '0')}</p></header>',
    );

    String? currentDate;
    for (var i = 0; i < messages.length; i++) {
      final message = messages[i];
      final local = message.createdAt.toLocal();
      final dateLabel = '${local.day.toString().padLeft(2, '0')}/'
          '${local.month.toString().padLeft(2, '0')}/${local.year}';
      if (dateLabel != currentDate) {
        currentDate = dateLabel;
        buffer.write('<h2>$dateLabel</h2>');
      }
      final time = '${local.hour.toString().padLeft(2, '0')}:'
          '${local.minute.toString().padLeft(2, '0')}';
      buffer.write('<article class="msg${message.isMine ? ' mine' : ''}">');
      buffer.write(
        '<div class="meta"><strong>${_escape(message.authorName)}</strong>'
        '<time>$time</time></div>',
      );
      final body = message.body?.trim();
      if (body != null && body.isNotEmpty) {
        buffer.write('<p>${_escape(body).replaceAll('\n', '<br>')}</p>');
      }

      final media = message.media;
      if (media != null) {
        final bytes = await _download(media.signedUrl);
        if (bytes != null) {
          final name = '${_pad(i + 1)}-${_safeFileName(media.fileName)}';
          archive.addFile(
            ArchiveFile('chat/media/$name', bytes.length, bytes),
          );
          if (media.kind == 'image') {
            buffer.write(
              '<img src="media/$name" alt="${_escape(media.fileName)}">',
            );
          } else if (media.kind == 'video') {
            buffer.write(
              '<video controls preload="metadata" '
              'src="media/$name"></video>',
            );
          } else if (media.kind == 'audio') {
            buffer.write(
              '<audio controls preload="metadata" src="media/$name"></audio>',
            );
          } else {
            buffer.write(
              '<p><a href="media/$name">${_escape(media.fileName)}</a></p>',
            );
          }
        }
      }

      final document = message.document;
      if (document != null) {
        final file = documentFiles[document.id];
        buffer.write('<p class="doc">Document : ');
        if (file != null) {
          buffer.write(
            '<a href="../documents/${_escape(file)}">'
            '${_escape(document.title)}</a>',
          );
        } else {
          buffer.write(_escape(document.title));
        }
        buffer.write('</p>');
      }

      if (message.reactions.isNotEmpty) {
        final reactions = message.reactions
            .map((reaction) => '${reaction.emoji} ${reaction.count}')
            .join(' · ');
        buffer.write('<p class="reactions">$reactions</p>');
      }
      buffer.write('</article>');
    }

    buffer.write(
      '<footer>Export « La vie qui bouscule » — '
      '${_escape(circleName)}</footer></main></body></html>',
    );
    return buffer.toString();
  }

  String _escape(String value) {
    return value
        .replaceAll('&', '&amp;')
        .replaceAll('<', '&lt;')
        .replaceAll('>', '&gt;')
        .replaceAll('"', '&quot;')
        .replaceAll("'", '&#39;');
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

  /// Nettoie un nom de fichier en conservant son extension.
  String _safeFileName(String value) {
    final dot = value.lastIndexOf('.');
    if (dot <= 0 || dot == value.length - 1) return _safe(value);
    final base = _safe(value.substring(0, dot));
    final ext = value
        .substring(dot + 1)
        .replaceAll(RegExp(r'[^\w]+'), '')
        .toLowerCase();
    return ext.isEmpty ? base : '$base.$ext';
  }

  String _pad(int value) => value.toString().padLeft(2, '0');
}

final circleExportServiceProvider = Provider<CircleExportService>(
  (ref) => CircleExportService(
    memories: ref.watch(memoriesRepositoryProvider),
    documents: ref.watch(documentsRepositoryProvider),
    messaging: ref.watch(messagingRepositoryProvider),
  ),
);
