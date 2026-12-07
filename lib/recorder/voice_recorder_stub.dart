import 'dart:typed_data';

/// A recording the child made, ready to play back or save.
class RecordedClip {
  final Uint8List bytes;
  final String mime;

  const RecordedClip(this.bytes, this.mime);
}

/// Recording is only possible in the browser, where the app is published.
/// On a build without a microphone this reports itself as unavailable and the
/// screen says so plainly instead of failing when she taps record.
class VoiceRecorder {
  bool get supported => false;
  bool get recording => false;

  Future<bool> start() async => false;

  Future<RecordedClip?> stop() async => null;

  Future<void> play(RecordedClip clip) async {}

  Future<void> stopPlayback() async {}

  void download(RecordedClip clip, String name) {}

  void dispose() {}
}
