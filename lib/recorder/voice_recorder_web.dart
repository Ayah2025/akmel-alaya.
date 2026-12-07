import 'dart:async';
import 'dart:js_interop';
import 'dart:typed_data';

import 'package:web/web.dart' as web;

/// A recording the child made, ready to play back or save.
class RecordedClip {
  final Uint8List bytes;
  final String mime;

  const RecordedClip(this.bytes, this.mime);
}

/// Records the child's voice with the phone's own microphone.
///
/// The browser asks for permission once; if she says no, [start] returns false
/// and the screen tells her what to do instead of failing silently.
class VoiceRecorder {
  web.MediaStream? _stream;
  web.MediaRecorder? _recorder;
  final List<web.Blob> _chunks = <web.Blob>[];
  Completer<RecordedClip?>? _finished;
  web.HTMLAudioElement? _player;
  String? _playerUrl;

  /// Every browser the app is opened in has both; the try/catch in [start]
  /// covers the odd one that blocks the microphone.
  bool get supported => true;

  bool get recording => _recorder != null && _recorder!.state == 'recording';

  Future<bool> start() async {
    if (!supported) return false;
    try {
      final stream = await web.window.navigator.mediaDevices
          .getUserMedia(web.MediaStreamConstraints(audio: true.toJS))
          .toDart;
      _stream = stream;
      _chunks.clear();

      final mime = _pickMime();
      final recorder = mime == null
          ? web.MediaRecorder(stream)
          : web.MediaRecorder(
              stream,
              web.MediaRecorderOptions(mimeType: mime),
            );
      _recorder = recorder;
      _finished = Completer<RecordedClip?>();

      recorder.ondataavailable = ((web.BlobEvent event) {
        if (event.data.size > 0) _chunks.add(event.data);
      }).toJS;

      recorder.onstop = ((web.Event _) async {
        final mime = _chunks.isEmpty ? 'audio/mp4' : _chunks.first.type;
        final blob = web.Blob(
          _chunks.map((c) => c).toList().toJS,
          web.BlobPropertyBag(type: mime),
        );
        final buffer = await blob.arrayBuffer().toDart;
        final bytes = buffer.toDart.asUint8List();
        _cleanUpStream();
        final done = _finished;
        _finished = null;
        _recorder = null;
        if (done != null && !done.isCompleted) {
          done.complete(
            bytes.isEmpty ? null : RecordedClip(bytes, mime),
          );
        }
      }).toJS;

      recorder.start();
      return true;
    } catch (_) {
      _cleanUpStream();
      _recorder = null;
      return false;
    }
  }

  Future<RecordedClip?> stop() async {
    final recorder = _recorder;
    final finished = _finished;
    if (recorder == null || finished == null) return null;
    try {
      recorder.stop();
    } catch (_) {
      _cleanUpStream();
      _recorder = null;
      return null;
    }
    return finished.future;
  }

  Future<void> play(RecordedClip clip) async {
    await stopPlayback();
    final blob = web.Blob(
      <JSAny>[clip.bytes.toJS].toJS,
      web.BlobPropertyBag(type: clip.mime),
    );
    final url = web.URL.createObjectURL(blob);
    final player = web.HTMLAudioElement()..src = url;
    _player = player;
    _playerUrl = url;
    await player.play().toDart;
  }

  Future<void> stopPlayback() async {
    final player = _player;
    _player = null;
    if (player != null) {
      player.pause();
      player.removeAttribute('src');
    }
    final url = _playerUrl;
    _playerUrl = null;
    if (url != null) web.URL.revokeObjectURL(url);
  }

  /// Hands the recording to the phone as a file she can keep in Files or send.
  void download(RecordedClip clip, String name) {
    final blob = web.Blob(
      <JSAny>[clip.bytes.toJS].toJS,
      web.BlobPropertyBag(type: clip.mime),
    );
    final url = web.URL.createObjectURL(blob);
    final anchor = web.HTMLAnchorElement()
      ..href = url
      ..download = name;
    web.document.body?.append(anchor);
    anchor.click();
    anchor.remove();
    Timer(const Duration(seconds: 30), () => web.URL.revokeObjectURL(url));
  }

  void dispose() {
    stopPlayback();
    _cleanUpStream();
    _recorder = null;
    _finished = null;
  }

  void _cleanUpStream() {
    final stream = _stream;
    _stream = null;
    if (stream == null) return;
    for (final track in stream.getTracks().toDart) {
      track.stop();
    }
  }

  String? _pickMime() {
    const options = <String>[
      'audio/mp4',
      'audio/mpeg',
      'audio/webm;codecs=opus',
      'audio/webm',
    ];
    for (final option in options) {
      if (web.MediaRecorder.isTypeSupported(option)) return option;
    }
    return null;
  }
}
