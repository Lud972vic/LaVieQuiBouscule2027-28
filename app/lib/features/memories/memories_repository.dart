/// Couche « données » des souvenirs de cercle (Phase 4, D-46) :
/// albums photo/vidéo, « Notre histoire » datée et stockage utilisé.
///
/// Les médias réutilisent le bucket privé `media` et `media_assets` :
/// la RLS de `can_read_media_asset` a été étendue aux albums/souvenirs,
/// donc les URL signées fonctionnent pour tous les membres du cercle.
library;

import 'dart:typed_data';

import 'package:flutter/foundation.dart' show debugPrint;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../core/providers.dart';

class AlbumInfo {
  const AlbumInfo({
    required this.id,
    required this.circleId,
    required this.title,
    required this.description,
    required this.itemCount,
    required this.createdAt,
    this.favoriteCount = 0,
    this.isFavorite = false,
    this.commentCount = 0,
  });

  final String id;
  final String circleId;
  final String title;
  final String? description;
  final int itemCount;
  final DateTime createdAt;
  final int favoriteCount;
  final bool isFavorite;
  final int commentCount;

  factory AlbumInfo.fromRow(Map<String, dynamic> row) {
    final items = row['album_items'];
    var count = 0;
    if (items is List && items.isNotEmpty) {
      count = (items.first as Map)['count'] as int? ?? 0;
    }
    final favorites = row['album_favorites'] as List? ?? const [];
    final comments = row['album_comments'] as List? ?? const [];
    return AlbumInfo(
      id: row['id'] as String,
      circleId: row['circle_id'] as String,
      title: row['title'] as String,
      description: row['description'] as String?,
      itemCount: count,
      createdAt: DateTime.parse(row['created_at'] as String),
      favoriteCount: favorites.length,
      isFavorite: favorites.any(
        (favorite) => (favorite as Map)['user_id'] == row['current_user_id'],
      ),
      commentCount: comments.isEmpty
          ? 0
          : ((comments.first as Map)['count'] as int? ?? 0),
    );
  }
}

/// Média affichable (album ou souvenir), avec URL signée.
class MemoryMedia {
  const MemoryMedia({
    required this.kind,
    required this.mimeType,
    required this.fileName,
    required this.storagePath,
    required this.signedUrl,
    this.ownerName,
  });

  final String kind;
  final String mimeType;
  final String fileName;
  final String storagePath;
  final String signedUrl;
  final String? ownerName;

  bool get isImage => kind == 'image';
  bool get isVideo => kind == 'video';
}

class AlbumItem {
  const AlbumItem({
    required this.mediaAssetId,
    required this.caption,
    required this.createdAt,
    required this.media,
  });

  final String mediaAssetId;
  final String? caption;
  final DateTime createdAt;
  final MemoryMedia media;
}

class MemoryInfo {
  const MemoryInfo({
    required this.id,
    required this.circleId,
    required this.title,
    required this.story,
    required this.memoryDate,
    required this.createdAt,
    required this.media,
    this.favoriteCount = 0,
    this.isFavorite = false,
    this.commentCount = 0,
    this.isMine = false,
  });

  final String id;
  final String circleId;
  final String title;
  final String? story;
  final DateTime? memoryDate;
  final DateTime createdAt;
  final MemoryMedia? media;
  final int favoriteCount;
  final bool isFavorite;
  final int commentCount;
  final bool isMine;
}

/// Média partagé dans un album du cercle (entrée automatique de la timeline).
class CircleMedia {
  const CircleMedia({
    required this.mediaAssetId,
    required this.albumId,
    required this.albumTitle,
    required this.caption,
    required this.createdAt,
    required this.media,
    this.favoriteCount = 0,
    this.isFavorite = false,
    this.commentCount = 0,
  });

  final String mediaAssetId;
  final String albumId;
  final String albumTitle;
  final String? caption;
  final DateTime createdAt;
  final MemoryMedia media;
  final int favoriteCount;
  final bool isFavorite;
  final int commentCount;
}

/// Commentaire d'un souvenir de « Notre histoire ».
class MemoryComment {
  const MemoryComment({
    required this.id,
    required this.body,
    required this.authorName,
    required this.authorAvatarUrl,
    required this.isMine,
    required this.createdAt,
  });

  final String id;
  final String body;
  final String authorName;
  final String? authorAvatarUrl;
  final bool isMine;
  final DateTime createdAt;
}

class MemoriesRepository {
  MemoriesRepository(this._client);

  final SupabaseClient _client;

  String get _uid => _client.auth.currentUser!.id;

  // ---------- Albums ----------

  Future<List<AlbumInfo>> fetchAlbums(String circleId) async {
    final rows = await _client
        .from('albums')
        .select(
          'id, circle_id, title, description, created_at, '
          'album_items(count), album_favorites(user_id), '
          'album_comments(count)',
        )
        .eq('circle_id', circleId)
        .order('created_at', ascending: false);
    return (rows as List)
        .map(
          (row) => AlbumInfo.fromRow({
            ...row as Map<String, dynamic>,
            'current_user_id': _uid,
          }),
        )
        .toList();
  }

  Future<String> createAlbum({
    required String circleId,
    required String title,
    String? description,
  }) async {
    final row = await _client
        .from('albums')
        .insert({
          'circle_id': circleId,
          'title': title.trim(),
          'description': (description?.trim().isEmpty ?? true)
              ? null
              : description!.trim(),
          'created_by': _uid,
        })
        .select('id')
        .single();
    return row['id'] as String;
  }

  Future<void> renameAlbum({
    required String albumId,
    required String title,
  }) async {
    await _client
        .from('albums')
        .update({'title': title.trim()})
        .eq('id', albumId);
  }

  Future<void> updateAlbumDetails({
    required String albumId,
    required String title,
    String? description,
  }) async {
    await _client.from('albums').update({
      'title': title.trim(),
      'description': (description?.trim().isEmpty ?? true)
          ? null
          : description!.trim(),
    }).eq('id', albumId);
  }

  Future<void> deleteAlbum(String albumId) async {
    await _client.from('albums').delete().eq('id', albumId);
  }

  Future<List<AlbumItem>> fetchAlbumItems(String albumId) async {
    final rows = await _client
        .from('album_items')
        .select(
          'media_asset_id, caption, created_at, '
          'media:media_assets!album_items_media_asset_id_fkey('
          'kind, mime_type, file_name, storage_path, '
          'profiles!media_assets_owner_id_fkey(display_name))',
        )
        .eq('album_id', albumId)
        .order('created_at', ascending: false);

    final paths = <String>[];
    for (final row in rows) {
      final media = row['media'] as Map<String, dynamic>?;
      if (media != null) paths.add(media['storage_path'] as String);
    }
    final signed = await _signPaths(paths);

    return (rows as List).map((raw) {
      final row = raw as Map<String, dynamic>;
      final media = row['media'] as Map<String, dynamic>?;
      final profile = media?['profiles'] as Map<String, dynamic>?;
      final path = media?['storage_path'] as String? ?? '';
      return AlbumItem(
        mediaAssetId: row['media_asset_id'] as String,
        caption: row['caption'] as String?,
        createdAt: DateTime.parse(row['created_at'] as String),
        media: MemoryMedia(
          kind: media?['kind'] as String? ?? 'file',
          mimeType: media?['mime_type'] as String? ?? '',
          fileName: media?['file_name'] as String? ?? 'fichier',
          storagePath: path,
          signedUrl: signed[path] ?? '',
          ownerName: profile?['display_name'] as String?,
        ),
      );
    }).toList();
  }

  Future<void> addMediaToAlbum({
    required String albumId,
    required String mediaAssetId,
    String? caption,
  }) async {
    await _client.from('album_items').insert({
      'album_id': albumId,
      'media_asset_id': mediaAssetId,
      'caption': (caption?.trim().isEmpty ?? true) ? null : caption!.trim(),
      'added_by': _uid,
    });
  }

  Future<void> removeAlbumItem({
    required String albumId,
    required String mediaAssetId,
  }) async {
    await _client
        .from('album_items')
        .delete()
        .eq('album_id', albumId)
        .eq('media_asset_id', mediaAssetId);
  }

  /// Ajoute ou retire mon favori sur un album (D-48).
  Future<void> toggleAlbumFavorite(String albumId) async {
    final existing = await _client
        .from('album_favorites')
        .select('album_id')
        .eq('album_id', albumId)
        .eq('user_id', _uid)
        .maybeSingle();
    if (existing != null) {
      await _client
          .from('album_favorites')
          .delete()
          .eq('album_id', albumId)
          .eq('user_id', _uid);
    } else {
      await _client.from('album_favorites').insert({
        'album_id': albumId,
        'user_id': _uid,
      });
    }
  }

  /// Commentaires d'un album, du plus ancien au plus récent.
  Future<List<MemoryComment>> fetchAlbumComments(String albumId) async {
    final rows = await _client
        .from('album_comments')
        .select(
          'id, body, created_at, author_id, '
          'profiles!album_comments_author_id_fkey(display_name, avatar_url)',
        )
        .eq('album_id', albumId)
        .order('created_at', ascending: true);
    return (rows as List).map((raw) {
      final row = raw as Map<String, dynamic>;
      final profile = row['profiles'] as Map<String, dynamic>?;
      return MemoryComment(
        id: row['id'] as String,
        body: row['body'] as String,
        authorName: profile?['display_name'] as String? ?? 'Membre',
        authorAvatarUrl: profile?['avatar_url'] as String?,
        isMine: row['author_id'] == _uid,
        createdAt: DateTime.parse(row['created_at'] as String),
      );
    }).toList();
  }

  Future<void> addAlbumComment({
    required String albumId,
    required String body,
  }) async {
    await _client.from('album_comments').insert({
      'album_id': albumId,
      'author_id': _uid,
      'body': body.trim(),
    });
  }

  Future<void> updateAlbumComment({
    required String commentId,
    required String body,
  }) async {
    await _client
        .from('album_comments')
        .update({'body': body.trim()})
        .eq('id', commentId);
  }

  Future<void> deleteAlbumComment(String commentId) async {
    await _client.from('album_comments').delete().eq('id', commentId);
  }

  // ---------- Notre histoire ----------

  Future<List<MemoryInfo>> fetchMemories(String circleId) async {
    final rows = await _client
        .from('memories')
        .select(
          'id, circle_id, title, story, memory_date, created_at, created_by, '
          'memory_favorites(user_id), memory_comments(count), '
          'media:media_assets!memories_media_asset_id_fkey('
          'kind, mime_type, file_name, storage_path, '
          'profiles!media_assets_owner_id_fkey(display_name))',
        )
        .eq('circle_id', circleId)
        .order('memory_date', ascending: false, nullsFirst: false)
        .order('created_at', ascending: false);

    final paths = <String>[];
    for (final row in rows) {
      final media = row['media'] as Map<String, dynamic>?;
      if (media != null) paths.add(media['storage_path'] as String);
    }
    final signed = await _signPaths(paths);

    return (rows as List).map((raw) {
      final row = raw as Map<String, dynamic>;
      final media = row['media'] as Map<String, dynamic>?;
      final profile = media?['profiles'] as Map<String, dynamic>?;
      final path = media?['storage_path'] as String? ?? '';
      final favorites = row['memory_favorites'] as List? ?? const [];
      final comments = row['memory_comments'] as List? ?? const [];
      return MemoryInfo(
        id: row['id'] as String,
        circleId: row['circle_id'] as String,
        title: row['title'] as String,
        story: row['story'] as String?,
        memoryDate: row['memory_date'] == null
            ? null
            : DateTime.parse(row['memory_date'] as String),
        createdAt: DateTime.parse(row['created_at'] as String),
        favoriteCount: favorites.length,
        isFavorite: favorites.any(
          (favorite) => (favorite as Map)['user_id'] == _uid,
        ),
        commentCount: comments.isEmpty
            ? 0
            : ((comments.first as Map)['count'] as int? ?? 0),
        isMine: row['created_by'] == _uid,
        media: media == null
            ? null
            : MemoryMedia(
                kind: media['kind'] as String? ?? 'file',
                mimeType: media['mime_type'] as String? ?? '',
                fileName: media['file_name'] as String? ?? 'fichier',
                storagePath: path,
                signedUrl: signed[path] ?? '',
                ownerName: profile?['display_name'] as String?,
              ),
      );
    }).toList();
  }

  /// Médias de tous les albums du cercle, pour la timeline automatique.
  Future<List<CircleMedia>> fetchCircleMedia(String circleId) async {
    final rows = await _client
        .from('album_items')
        .select(
          'media_asset_id, caption, created_at, album_id, '
          'albums!inner(circle_id, title, album_favorites(user_id), '
          'album_comments(count)), '
          'media:media_assets!album_items_media_asset_id_fkey('
          'kind, mime_type, file_name, storage_path, '
          'profiles!media_assets_owner_id_fkey(display_name))',
        )
        .eq('albums.circle_id', circleId)
        .order('created_at', ascending: false);

    final paths = <String>[];
    for (final row in rows) {
      final media = row['media'] as Map<String, dynamic>?;
      if (media != null) paths.add(media['storage_path'] as String);
    }
    final signed = await _signPaths(paths);

    return (rows as List).map((raw) {
      final row = raw as Map<String, dynamic>;
      final media = row['media'] as Map<String, dynamic>?;
      final album = row['albums'] as Map<String, dynamic>?;
      final profile = media?['profiles'] as Map<String, dynamic>?;
      final path = media?['storage_path'] as String? ?? '';
      final favorites = album?['album_favorites'] as List? ?? const [];
      final comments = album?['album_comments'] as List? ?? const [];
      return CircleMedia(
        mediaAssetId: row['media_asset_id'] as String,
        albumId: row['album_id'] as String,
        albumTitle: album?['title'] as String? ?? 'Album',
        caption: row['caption'] as String?,
        createdAt: DateTime.parse(row['created_at'] as String),
        favoriteCount: favorites.length,
        isFavorite: favorites.any(
          (favorite) => (favorite as Map)['user_id'] == _uid,
        ),
        commentCount: comments.isEmpty
            ? 0
            : ((comments.first as Map)['count'] as int? ?? 0),
        media: MemoryMedia(
          kind: media?['kind'] as String? ?? 'file',
          mimeType: media?['mime_type'] as String? ?? '',
          fileName: media?['file_name'] as String? ?? 'fichier',
          storagePath: path,
          signedUrl: signed[path] ?? '',
          ownerName: profile?['display_name'] as String?,
        ),
      );
    }).toList();
  }

  Future<String> createMemory({
    required String circleId,
    required String title,
    String? story,
    DateTime? memoryDate,
    String? mediaAssetId,
  }) async {
    final row = await _client
        .from('memories')
        .insert({
          'circle_id': circleId,
          'title': title.trim(),
          'story': (story?.trim().isEmpty ?? true) ? null : story!.trim(),
          'memory_date': memoryDate?.toIso8601String().split('T').first,
          'media_asset_id': mediaAssetId,
          'created_by': _uid,
        })
        .select('id')
        .single();
    return row['id'] as String;
  }

  Future<void> updateMemory({
    required String memoryId,
    required String title,
    String? story,
    DateTime? memoryDate,
  }) async {
    await _client.from('memories').update({
      'title': title.trim(),
      'story': (story?.trim().isEmpty ?? true) ? null : story!.trim(),
      'memory_date': memoryDate?.toIso8601String().split('T').first,
    }).eq('id', memoryId);
  }

  Future<void> deleteMemory(String memoryId) async {
    await _client.from('memories').delete().eq('id', memoryId);
  }

  /// Ajoute ou retire mon favori sur un souvenir (D-47).
  Future<void> toggleMemoryFavorite(String memoryId) async {
    final existing = await _client
        .from('memory_favorites')
        .select('memory_id')
        .eq('memory_id', memoryId)
        .eq('user_id', _uid)
        .maybeSingle();
    if (existing != null) {
      await _client
          .from('memory_favorites')
          .delete()
          .eq('memory_id', memoryId)
          .eq('user_id', _uid);
    } else {
      await _client.from('memory_favorites').insert({
        'memory_id': memoryId,
        'user_id': _uid,
      });
    }
  }

  /// Commentaires d'un souvenir, du plus ancien au plus récent.
  Future<List<MemoryComment>> fetchMemoryComments(String memoryId) async {
    final rows = await _client
        .from('memory_comments')
        .select(
          'id, body, created_at, author_id, '
          'profiles!memory_comments_author_id_fkey(display_name, avatar_url)',
        )
        .eq('memory_id', memoryId)
        .order('created_at', ascending: true);
    return (rows as List).map((raw) {
      final row = raw as Map<String, dynamic>;
      final profile = row['profiles'] as Map<String, dynamic>?;
      return MemoryComment(
        id: row['id'] as String,
        body: row['body'] as String,
        authorName: profile?['display_name'] as String? ?? 'Membre',
        authorAvatarUrl: profile?['avatar_url'] as String?,
        isMine: row['author_id'] == _uid,
        createdAt: DateTime.parse(row['created_at'] as String),
      );
    }).toList();
  }

  Future<void> addMemoryComment({
    required String memoryId,
    required String body,
  }) async {
    await _client.from('memory_comments').insert({
      'memory_id': memoryId,
      'author_id': _uid,
      'body': body.trim(),
    });
  }

  Future<void> updateMemoryComment({
    required String commentId,
    required String body,
  }) async {
    await _client
        .from('memory_comments')
        .update({'body': body.trim()})
        .eq('id', commentId);
  }

  Future<void> deleteMemoryComment(String commentId) async {
    await _client.from('memory_comments').delete().eq('id', commentId);
  }

  // ---------- Médias et stockage ----------

  /// Envoie un fichier dans le bucket privé puis crée `media_assets`.
  Future<String> uploadMedia({
    required Uint8List bytes,
    required String fileName,
    required String mimeType,
    required String kind,
  }) async {
    final ext = fileName.contains('.') ? fileName.split('.').last : 'bin';
    final path = '$_uid/albums/${DateTime.now().microsecondsSinceEpoch}-$ext';
    await _client.storage.from('media').uploadBinary(
      path,
      bytes,
      fileOptions: FileOptions(contentType: mimeType, upsert: false),
    );
    final asset = await _client
        .from('media_assets')
        .insert({
          'owner_id': _uid,
          'storage_path': path,
          'kind': kind,
          'mime_type': mimeType,
          'size_bytes': bytes.length,
          'file_name': fileName,
        })
        .select('id')
        .single();
    return asset['id'] as String;
  }

  Future<int> fetchStorageUsage(String circleId) async {
    final value = await _client.rpc(
      'circle_storage_usage',
      params: {'p_circle_id': circleId},
    );
    return (value as num?)?.toInt() ?? 0;
  }

  Future<Map<String, String>> _signPaths(List<String> paths) async {
    final unique = paths.where((p) => p.isNotEmpty).toSet().toList();
    if (unique.isEmpty) return const {};
    try {
      final results = await _client.storage
          .from('media')
          .createSignedUrlsResult(unique, 3600);
      final signed = <String, String>{};
      for (final result in results) {
        if (result is SignedUrlSuccess) {
          signed[result.path] = result.signedUrl;
        }
      }
      return signed;
    } catch (error) {
      debugPrint('Album signed URLs failed: $error');
      return const {};
    }
  }
}

final memoriesRepositoryProvider = Provider<MemoriesRepository>(
  (ref) => MemoriesRepository(ref.watch(supabaseClientProvider)),
);

final albumsProvider = FutureProvider.autoDispose
    .family<List<AlbumInfo>, String>(
      (ref, circleId) =>
          ref.watch(memoriesRepositoryProvider).fetchAlbums(circleId),
    );

final albumItemsProvider = FutureProvider.autoDispose
    .family<List<AlbumItem>, String>(
      (ref, albumId) =>
          ref.watch(memoriesRepositoryProvider).fetchAlbumItems(albumId),
    );

final memoriesProvider = FutureProvider.autoDispose
    .family<List<MemoryInfo>, String>(
      (ref, circleId) =>
          ref.watch(memoriesRepositoryProvider).fetchMemories(circleId),
    );

final circleMediaProvider = FutureProvider.autoDispose
    .family<List<CircleMedia>, String>(
      (ref, circleId) =>
          ref.watch(memoriesRepositoryProvider).fetchCircleMedia(circleId),
    );

final memoryCommentsProvider = FutureProvider.autoDispose
    .family<List<MemoryComment>, String>(
      (ref, memoryId) =>
          ref.watch(memoriesRepositoryProvider).fetchMemoryComments(memoryId),
    );

final albumCommentsProvider = FutureProvider.autoDispose
    .family<List<MemoryComment>, String>(
      (ref, albumId) =>
          ref.watch(memoriesRepositoryProvider).fetchAlbumComments(albumId),
    );

final circleStorageProvider = FutureProvider.autoDispose
    .family<int, String>(
      (ref, circleId) =>
          ref.watch(memoriesRepositoryProvider).fetchStorageUsage(circleId),
    );
