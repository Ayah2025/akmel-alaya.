import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import 'voice_recorder.dart';

/// One recording she saved, kept on her own phone.
class SavedClip {
  final String id;
  final String name;
  final String mime;
  final String base64Bytes;
  final DateTime savedAt;

  const SavedClip({
    required this.id,
    required this.name,
    required this.mime,
    required this.base64Bytes,
    required this.savedAt,
  });

  RecordedClip get clip => RecordedClip(base64Decode(base64Bytes), mime);

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'mime': mime,
        'b': base64Bytes,
        'at': savedAt.toIso8601String(),
      };

  static SavedClip? fromJson(Map<String, dynamic> json) {
    final id = json['id'];
    final b = json['b'];
    if (id is! String || b is! String) return null;
    return SavedClip(
      id: id,
      name: json['name'] as String? ?? 'تسجيل',
      mime: json['mime'] as String? ?? 'audio/mp4',
      base64Bytes: b,
      savedAt: DateTime.tryParse(json['at'] as String? ?? '') ?? DateTime.now(),
    );
  }
}

/// The recordings she keeps in the app, in order, on this phone only.
class ClipStore {
  static const _key = 'voice_clips';

  final List<SavedClip> clips = <SavedClip>[];

  static Future<ClipStore> load() async {
    final store = ClipStore();
    try {
      final prefs = await SharedPreferences.getInstance();
      for (final raw in prefs.getStringList(_key) ?? const <String>[]) {
        final decoded = jsonDecode(raw);
        if (decoded is Map<String, dynamic>) {
          final clip = SavedClip.fromJson(decoded);
          if (clip != null) store.clips.add(clip);
        }
      }
    } catch (_) {
      // Storage blocked in this browser: the screen still records and plays.
    }
    return store;
  }

  Future<void> add(SavedClip clip) async {
    clips.insert(0, clip);
    await _write();
  }

  Future<void> remove(String id) async {
    clips.removeWhere((c) => c.id == id);
    await _write();
  }

  Future<void> _write() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setStringList(
        _key,
        clips.map((c) => jsonEncode(c.toJson())).toList(),
      );
    } catch (_) {
      // Ignore storage failures; the session still works.
    }
  }
}
