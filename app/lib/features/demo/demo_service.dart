/// Service du mode démonstration (local uniquement).
///
/// Envoie les médias fournis dans `assets/demo/` vers le bucket privé
/// `media`, lit les textes, puis appelle la RPC `demo_seed` (définie dans
/// `supabase/seed.sql`) qui crée 5 familles complètes, des invités, des
/// messages, des documents, des réactions et des notifications.
///
/// ⚠️ Les fonctions SQL refusent de s'exécuter hors localhost. Ne jamais
/// embarquer de clé `service_role` ici : tout passe par la session de
/// l'utilisateur connecté.
library;

import 'package:flutter/services.dart' show AssetManifest, rootBundle;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../core/providers.dart';

/// Résumé renvoyé par la RPC `demo_seed`.
class DemoSeedResult {
  const DemoSeedResult({
    required this.circles,
    required this.messages,
    required this.documents,
    required this.media,
    required this.invitations,
    required this.notifications,
  });

  final int circles;
  final int messages;
  final int documents;
  final int media;
  final int invitations;
  final int notifications;

  factory DemoSeedResult.fromJson(Map<String, dynamic> json) {
    int value(String key) => (json[key] as num?)?.toInt() ?? 0;
    return DemoSeedResult(
      circles: value('circles'),
      messages: value('messages'),
      documents: value('documents'),
      media: value('media'),
      invitations: value('invitations'),
      notifications: value('notifications'),
    );
  }
}

class DemoService {
  DemoService(this._client);

  final SupabaseClient _client;

  String get _uid => _client.auth.currentUser!.id;

  /// Supprime puis recrée toute la démonstration du compte courant.
  Future<DemoSeedResult> seed({void Function(String)? onProgress}) async {
    onProgress?.call('Nettoyage des anciennes données…');
    await _client.rpc('demo_purge');
    await _removeDemoFiles();

    final assets = await _loadDemoAssets();
    final media = <Map<String, dynamic>>[];
    final texts = <Map<String, dynamic>>[];

    for (final asset in assets) {
      if (asset.kind == 'text') {
        final text = await rootBundle.loadString(asset.path);
        texts.add({
          'title': _textTitle(asset.fileName),
          'content': {
            'ops': [
              {'insert': '$text\n'},
            ],
          },
        });
        continue;
      }

      onProgress?.call('Envoi de ${asset.displayName}…');
      final data = await rootBundle.load(asset.path);
      final bytes = data.buffer.asUint8List(
        data.offsetInBytes,
        data.lengthInBytes,
      );
      final storagePath = '$_uid/demo/${asset.fileName}';
      await _client.storage.from('media').uploadBinary(
        storagePath,
        bytes,
        fileOptions: FileOptions(contentType: asset.mime, upsert: true),
      );
      media.add({
        'path': storagePath,
        'kind': asset.kind,
        'mime': asset.mime,
        'file_name': asset.displayName,
        'size': bytes.length,
      });
    }

    onProgress?.call('Création des familles, messages et notifications…');
    final response = await _client.rpc(
      'demo_seed',
      params: {'p_media': media, 'p_texts': texts},
    );
    return DemoSeedResult.fromJson(
      (response as Map).cast<String, dynamic>(),
    );
  }

  /// Supprime les données de démonstration et les fichiers Storage associés.
  Future<Map<String, dynamic>> purge({
    void Function(String)? onProgress,
  }) async {
    onProgress?.call('Suppression des données…');
    final response = await _client.rpc('demo_purge');
    onProgress?.call('Suppression des médias…');
    await _removeDemoFiles();
    return (response as Map).cast<String, dynamic>();
  }

  /// Supprime les fichiers du dossier `{uid}/demo/` du bucket `media`.
  Future<void> _removeDemoFiles() async {
    final folder = '$_uid/demo';
    final files = await _client.storage.from('media').list(path: folder);
    if (files.isEmpty) return;
    await _client.storage
        .from('media')
        .remove(files.map((file) => '$folder/${file.name}').toList());
  }

  /// Liste les assets de `assets/demo/` et devine leur type.
  Future<List<_DemoAsset>> _loadDemoAssets() async {
    final manifest = await AssetManifest.loadFromAssetBundle(rootBundle);
    final paths = manifest
        .listAssets()
        .where((path) => path.startsWith('assets/demo/'))
        .toList()
      ..sort();

    return paths.map((path) {
      final fileName = path.split('/').last;
      final extension = fileName.split('.').last.toLowerCase();
      final mime = _mimes[extension] ?? 'application/octet-stream';
      final kind = mime.startsWith('image/')
          ? 'image'
          : mime.startsWith('video/')
              ? 'video'
              : mime == 'text/plain'
                  ? 'text'
                  : 'file';
      return _DemoAsset(
        path: path,
        fileName: fileName,
        kind: kind,
        mime: mime,
        displayName: _displayName(fileName),
      );
    }).toList();
  }

  static const _mimes = <String, String>{
    'jpg': 'image/jpeg',
    'jpeg': 'image/jpeg',
    'png': 'image/png',
    'webp': 'image/webp',
    'mp4': 'video/mp4',
    'mov': 'video/quicktime',
    'webm': 'video/webm',
    'txt': 'text/plain',
    'md': 'text/plain',
  };

  static String _displayName(String fileName) {
    final base = fileName.split('.').first;
    final parts = base.split('-');
    if (parts.length == 2 && parts[0] == 'photo') {
      return 'Photo de famille ${parts[1]}.jpg';
    }
    if (parts.length == 2 && parts[0] == 'video') {
      return 'Vidéo de famille ${parts[1]}.mp4';
    }
    if (parts.length == 2 && parts[0] == 'family') {
      return 'Photo de famille ${parts[1]}.jpg';
    }
    return fileName;
  }

  static String _textTitle(String fileName) {
    final base = fileName.split('.').first;
    return _textTitles[base] ?? base;
  }

  static const _textTitles = <String, String>{
    'LaJoie': 'La Joie',
    'LEspoir': "L'Espoir",
    'LeTemps': 'Le Temps',
    'LaTristesse': 'La Tristesse',
    'LAmour': "L'Amour",
    'LaSolitude': 'La Solitude',
    'LesSouvenirs': 'Les Souvenirs',
    'LaVie': 'La Vie',
    'LaMort': 'La Mort',
    'LaLiberte': 'La Liberté',
  };
}

class _DemoAsset {
  const _DemoAsset({
    required this.path,
    required this.fileName,
    required this.kind,
    required this.mime,
    required this.displayName,
  });

  final String path;
  final String fileName;
  final String kind;
  final String mime;
  final String displayName;
}

/// Provider du service de démonstration.
final demoServiceProvider = Provider<DemoService>(
  (ref) => DemoService(ref.watch(supabaseClientProvider)),
);
