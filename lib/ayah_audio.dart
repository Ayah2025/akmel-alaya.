import 'dart:async';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart' show kIsWeb;

/// What the screens need from an audio player. Lets tests run without plugins.
abstract class AyahPlayer {
  /// Plays [url]. Throws if the file cannot be loaded or played.
  Future<void> playUrl(String url);

  /// Plays a bundled asset, given its asset key (assets/stories/...).
  Future<void> playAsset(String assetKey);

  /// Plays audio carried inline as a data URI (stories bundled as JSON).
  Future<void> playDataUri(String dataUri);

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
    // On web the play() call must stay inside the tap gesture, so the source is
    // swapped by play() itself instead of awaiting a stop() first (iOS Safari
    // refuses to start audio when the gesture chain is broken by an await).
    if (!kIsWeb) await _player.stop();
    await _player.play(UrlSource(url));
  }

  @override
  Future<void> playAsset(String assetKey) async {
    final Source source;
    if (kIsWeb) {
      // Flutter web serves asset keys under assets/<key>.
      source = UrlSource(Uri.base.resolve('assets/$assetKey').toString());
    } else {
      source = AssetSource(
        assetKey.startsWith('assets/') ? assetKey.substring(7) : assetKey,
      );
    }
    if (!kIsWeb) await _player.stop();
    await _player.play(source);
  }

  @override
  Future<void> playDataUri(String dataUri) async {
    if (!kIsWeb) await _player.stop();
    await _player.play(UrlSource(dataUri));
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
