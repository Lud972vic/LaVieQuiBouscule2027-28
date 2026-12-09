/// Accès à l'assistant et à la transcription IA locale (D-73).
library;

import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../core/providers.dart';

class AiHealth {
  const AiHealth({
    required this.enabled,
    required this.llm,
    required this.whisper,
  });

  final bool enabled;
  final bool llm;
  final bool whisper;
}

class AiRepository {
  AiRepository(this._client);

  final SupabaseClient _client;

  Future<AiHealth> health() async {
    final response = await _client.functions.invoke('ai-health');
    final data = (response.data as Map?)?.cast<String, dynamic>() ?? {};
    return AiHealth(
      enabled: data['enabled'] == true,
      llm: data['llm'] == true,
      whisper: data['whisper'] == true,
    );
  }

  Future<String> ask(List<Map<String, String>> messages) async {
    final response = await _client.functions.invoke(
      'ai-assistant',
      body: {'messages': messages},
    );
    final data = (response.data as Map?)?.cast<String, dynamic>() ?? {};
    if (data['error'] != null) throw StateError(data['error'] as String);
    return data['answer'] as String? ?? '';
  }

  Future<String> extractText({
    required Uint8List bytes,
    required String filename,
    required String mime,
  }) async {
    final response = await _client.functions.invoke(
      'ai-document-text',
      body: {
        'file_base64': _base64(bytes),
        'filename': filename,
        'mime': mime,
      },
    );
    final data = (response.data as Map?)?.cast<String, dynamic>() ?? {};
    if (data['error'] != null) throw StateError(data['error'] as String);
    return data['text'] as String? ?? '';
  }

  Future<Uint8List> speak(String text) async {
    final response = await _client.functions.invoke(
      'ai-speak',
      body: {'text': text},
    );
    final data = (response.data as Map?)?.cast<String, dynamic>() ?? {};
    if (data['error'] != null) throw StateError(data['error'] as String);
    return base64Decode(data['audio_base64'] as String);
  }

  Future<String> transcribe({
    required Uint8List audio,
    required String filename,
    required String mime,
  }) async {
    final response = await _client.functions.invoke(
      'ai-transcribe',
      body: {
        'audio_base64': _base64(audio),
        'filename': filename,
        'mime': mime,
      },
    );
    final data = (response.data as Map?)?.cast<String, dynamic>() ?? {};
    if (data['error'] != null) throw StateError(data['error'] as String);
    return data['text'] as String? ?? '';
  }

  String _base64(Uint8List bytes) {
    const chars =
        'ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/';
    final buffer = StringBuffer();
    for (var i = 0; i < bytes.length; i += 3) {
      final b0 = bytes[i];
      final b1 = i + 1 < bytes.length ? bytes[i + 1] : 0;
      final b2 = i + 2 < bytes.length ? bytes[i + 2] : 0;
      final triple = (b0 << 16) | (b1 << 8) | b2;
      buffer.write(chars[(triple >> 18) & 63]);
      buffer.write(chars[(triple >> 12) & 63]);
      buffer.write(i + 1 < bytes.length ? chars[(triple >> 6) & 63] : '=');
      buffer.write(i + 2 < bytes.length ? chars[triple & 63] : '=');
    }
    return buffer.toString();
  }
}

final aiRepositoryProvider = Provider<AiRepository>(
  (ref) => AiRepository(ref.watch(supabaseClientProvider)),
);

final aiHealthProvider = FutureProvider.autoDispose<AiHealth>(
  (ref) => ref.watch(aiRepositoryProvider).health(),
);
