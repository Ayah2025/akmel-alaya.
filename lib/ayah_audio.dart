import 'dart:async';

import 'package:audioplayers/audioplayers.dart';

/// What the screens need from an audio player. Lets tests run without plugins.
abstract class AyahPlayer {
  /// Plays [url]. Throws if the file cannot be loaded or played.
  Future<void> playUrl(String url);

  Future<void> pause();

  Future<void> resume();

  Future<void> stop();

  /// Registers a callback fired when the current recitation ends.
  void onComplete(void Function()? callback);

  Future<void> dispose();
}

/// Plays one ayah at a time. Works on web and on Android.
class AyahAudio implements AyahPlayer {
  final AudioPlayer _player = AudioPlayer();
  StreamSubscription<void>? _completeSub;

  AyahAudio() {
    _player.setReleaseMode(ReleaseMode.stop);
  }

  @override
  void onComplete(void Function()? callback) {
    _completeSub?.cancel();
    _completeSub = null;
    if (callback == null) return;
    _completeSub = _player.onPlayerComplete.listen((_) => callback());
  }

  @override
  Future<void> playUrl(String url) async {
    await _player.stop();
    await _player.play(UrlSource(url));
  }

  @override
  Future<void> pause() async {
    try {
      await _player.pause();
    } catch (_) {
      // Pausing a stopped player is harmless.
    }
  }

  @override
  Future<void> resume() async {
    try {
      await _player.resume();
    } catch (_) {
      // Nothing to resume.
    }
  }

  @override
  Future<void> stop() async {
    try {
      await _player.stop();
    } catch (_) {
      // Stopping a stopped player is harmless.
    }
  }

  @override
  Future<void> dispose() async {
    await _completeSub?.cancel();
    await _player.dispose();
  }
}
