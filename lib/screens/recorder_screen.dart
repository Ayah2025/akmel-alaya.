import 'dart:async';
import 'dart:convert';

import 'package:material_ui/material_ui.dart';

import '../recorder/clip_store.dart';
import '../recorder/voice_recorder.dart';
import '../theme.dart';

/// Her own voice, recorded, played back, and kept.
///
/// The recording stays on the phone inside the app, and the same clip can be
/// saved as a file she keeps in Files or sends to someone.
class RecorderScreen extends StatefulWidget {
  const RecorderScreen({super.key});

  @override
  State<RecorderScreen> createState() => _RecorderScreenState();
}

class _RecorderScreenState extends State<RecorderScreen> {
  final VoiceRecorder _recorder = VoiceRecorder();
  final ClipStore _store = ClipStore();

  bool _recording = false;
  bool _busy = false;
  int _seconds = 0;
  Timer? _ticker;
  RecordedClip? _pending;
  String? _status;
  String? _playingId;

  @override
  void initState() {
    super.initState();
    _loadStore();
  }

  Future<void> _loadStore() async {
    final store = await ClipStore.load();
    if (!mounted) return;
    setState(() {
      _store.clips
        ..clear()
        ..addAll(store.clips);
    });
  }

  @override
  void dispose() {
    _ticker?.cancel();
    _recorder.dispose();
    super.dispose();
  }

  Future<void> _toggleRecording() async {
    if (_busy) return;
    if (_recording) {
      await _finishRecording();
      return;
    }
    setState(() {
      _busy = true;
      _status = null;
      _pending = null;
    });
    final started = await _recorder.start();
    if (!mounted) return;
    if (!started) {
      setState(() {
        _busy = false;
        _status = 'مقدرتش أوصل للمايك. اسمحي للتطبيق يستخدم المايك من إعدادات المتصفح.';
      });
      return;
    }
    setState(() {
      _busy = false;
      _recording = true;
      _seconds = 0;
    });
    _ticker?.cancel();
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      setState(() => _seconds++);
    });
  }

  Future<void> _finishRecording() async {
    _ticker?.cancel();
    setState(() {
      _recording = false;
      _busy = true;
    });
    final clip = await _recorder.stop();
    if (!mounted) return;
    setState(() {
      _busy = false;
      _pending = clip;
      _status = clip == null
          ? 'التسجيل طلع فاضي، جربي تاني.'
          : 'تمام! اسمعيها الأول، وبعدين احفظيها.';
    });
  }

  Future<void> _savePending() async {
    final clip = _pending;
    if (clip == null) return;
    final name = 'تسجيل ${_store.clips.length + 1}';
    final saved = SavedClip(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      name: name,
      mime: clip.mime,
      base64Bytes: base64Encode(clip.bytes),
      savedAt: DateTime.now(),
    );
    setState(() => _busy = true);
    await _store.add(saved);
    if (!mounted) return;
    setState(() {
      _busy = false;
      _pending = null;
      _status = 'اتحفظت في التطبيق على الموبايل ده.';
    });
  }

  Future<void> _play(RecordedClip clip, String id) async {
    if (_playingId == id) {
      await _recorder.stopPlayback();
      setState(() => _playingId = null);
      return;
    }
    setState(() => _playingId = id);
    try {
      await _recorder.play(clip);
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _playingId = null;
        _status = 'مقدرتش أشغل التسجيل ده.';
      });
    }
  }

  void _download(RecordedClip clip, String name) {
    _recorder.download(clip, '$name.m4a');
    setState(() => _status = 'التسجيل بينزل على الموبايل كملف، تقدري تحفظيه في الملفات.');
  }

  String get _time {
    final m = (_seconds ~/ 60).toString().padLeft(2, '0');
    final s = (_seconds % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('سجّلي صوتك')),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 680),
            child: ListView(
              padding: const EdgeInsets.all(18),
              children: [
                if (!_recorder.supported)
                  _note('التسجيل مش متاح على الجهاز ده.')
                else ...[
                  Container(
                    padding: const EdgeInsets.all(22),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: kLine),
                    ),
                    child: Column(
                      children: [
                        Text(
                          _recording ? 'بتسجلي... $_time' : 'سجّلي صوتك وإنتي بتقرأي',
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: kGreen,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          _recording
                              ? 'اضغطي تاني لما تخلصي'
                              : 'اضغطي على الزرار، اقرأي بصوتك، واضغطي تاني لما تخلصي.',
                          textAlign: TextAlign.center,
                          style: const TextStyle(color: Colors.grey, height: 1.7),
                        ),
                        const SizedBox(height: 20),
                        GestureDetector(
                          onTap: _toggleRecording,
                          child: Container(
                            width: 104,
                            height: 104,
                            decoration: BoxDecoration(
                              color: _recording ? const Color(0xFFB3261E) : kGreen,
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              _recording ? Icons.stop : Icons.mic,
                              color: Colors.white,
                              size: 46,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (_status != null) ...[
                    const SizedBox(height: 14),
                    _note(_status!),
                  ],
                  if (_pending != null) ...[
                    const SizedBox(height: 14),
                    _clipCard(
                      title: 'تسجيل جديد',
                      subtitle: 'لسه مش متحفظ',
                      onPlay: () => _play(_pending!, 'pending'),
                      playing: _playingId == 'pending',
                      actions: [
                        _action('احفظيه في التطبيق', _savePending),
                        _action('نزّلي الملف', () => _download(_pending!, 'تسجيلي')),
                        _action('امسحي', () {
                          _recorder.stopPlayback();
                          setState(() {
                            _pending = null;
                            _playingId = null;
                          });
                        }),
                      ],
                    ),
                  ],
                  const SizedBox(height: 22),
                  const Text(
                    'تسجيلاتي',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: kGreen,
                    ),
                  ),
                  const SizedBox(height: 10),
                  if (_store.clips.isEmpty)
                    _note('لسه مفيش تسجيلات متحفظة.')
                  else
                    for (final clip in _store.clips)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: _clipCard(
                          title: clip.name,
                          subtitle: '${clip.savedAt.year}/${clip.savedAt.month}/${clip.savedAt.day}',
                          onPlay: () => _play(clip.clip, clip.id),
                          playing: _playingId == clip.id,
                          actions: [
                            _action('نزّلي الملف', () => _download(clip.clip, clip.name)),
                            _action('امسحي', () async {
                              await _store.remove(clip.id);
                              if (!mounted) return;
                              setState(() {});
                            }),
                          ],
                        ),
                      ),
                  const SizedBox(height: 8),
                  const Text(
                    'التسجيلات بتتحفظ على الموبايل ده بس، جوه التطبيق. لو نزّلتي الملف تقدري تحتفظي بيه في الملفات أو تبعتيها لحد.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.grey, height: 1.7),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _note(String text) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFF3EFE2),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Text(
        text,
        textAlign: TextAlign.center,
        style: const TextStyle(color: kGreen, height: 1.7),
      ),
    );
  }

  Widget _clipCard({
    required String title,
    required String subtitle,
    required VoidCallback onPlay,
    required bool playing,
    required List<Widget> actions,
  }) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: kLine),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              IconButton(
                onPressed: onPlay,
                icon: Icon(
                  playing ? Icons.stop_circle : Icons.play_circle_fill,
                  color: kGreen,
                  size: 38,
                ),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                        color: kGreen,
                      ),
                    ),
                    Text(subtitle, style: const TextStyle(color: Colors.grey, fontSize: 13)),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Wrap(spacing: 8, runSpacing: 8, children: actions),
        ],
      ),
    );
  }

  Widget _action(String label, VoidCallback onTap) {
    return OutlinedButton(
      onPressed: _busy ? null : onTap,
      style: OutlinedButton.styleFrom(
        foregroundColor: kGreen,
        side: const BorderSide(color: kLine),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      ),
      child: Text(label, style: const TextStyle(fontSize: 14)),
    );
  }
}
