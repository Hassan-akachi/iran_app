import 'dart:async';

import 'package:cross_file/cross_file.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:record/record.dart';

import '../../core/theme.dart';
import '../../data/uploader.dart';
import 'audio_note_player.dart';
import '../../l10n/l10n.dart';

/// Record a voice note: an elder telling a story, a greeting, a song. Returns the recording, or
/// null if cancelled. Nothing is uploaded here; the memory uploads it on Save.
Future<PickedMedia?> showVoiceRecorder(BuildContext context) => showModalBottomSheet<PickedMedia>(
      context: context,
      isDismissible: false, // don't lose a recording to a stray tap
      showDragHandle: true,
      builder: (_) => const _VoiceRecorderSheet(),
    );

class _VoiceRecorderSheet extends StatefulWidget {
  const _VoiceRecorderSheet();

  @override
  State<_VoiceRecorderSheet> createState() => _VoiceRecorderSheetState();
}

enum _Stage { ready, recording, recorded }

class _VoiceRecorderSheetState extends State<_VoiceRecorderSheet> {
  /// Long enough for a story, short enough to upload on a phone connection (~5 MB).
  static const maxLength = Duration(minutes: 5);

  final _recorder = AudioRecorder();
  _Stage _stage = _Stage.ready;
  Duration _elapsed = Duration.zero;
  double _level = 0; // 0..1, for the live meter
  Timer? _ticker;
  StreamSubscription<Amplitude>? _amp;
  PickedMedia? _result;
  String? _error;

  @override
  void dispose() {
    _ticker?.cancel();
    _amp?.cancel();
    _recorder.dispose();
    super.dispose();
  }

  Future<void> _start() async {
    try {
      if (!await _recorder.hasPermission()) {
        setState(() => _error = 'Ìran needs the microphone to record. Allow it in your phone or browser settings.');
        return;
      }
      // AAC (.m4a) on phones; browsers record Opus in WebM. Cloudinary turns both into MP3 for playback.
      final encoder = kIsWeb ? AudioEncoder.opus : AudioEncoder.aacLc;
      final path = kIsWeb ? '' : '${(await getTemporaryDirectory()).path}/voice-${DateTime.now().millisecondsSinceEpoch}.m4a';
      await _recorder.start(RecordConfig(encoder: encoder, bitRate: 64000, numChannels: 1), path: path);
      _amp = _recorder.onAmplitudeChanged(const Duration(milliseconds: 120)).listen((a) {
        // dBFS: about -45 (quiet room) to 0 (loud). Map to 0..1 for the meter.
        if (mounted) setState(() => _level = ((a.current + 45) / 45).clamp(0.0, 1.0));
      });
      _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
        setState(() => _elapsed += const Duration(seconds: 1));
        if (_elapsed >= maxLength) _stop();
      });
      setState(() {
        _stage = _Stage.recording;
        _error = null;
      });
    } catch (e) {
      setState(() => _error = context.l10n.couldntRecord('$e'));
    }
  }

  Future<void> _stop() async {
    _ticker?.cancel();
    await _amp?.cancel();
    final path = await _recorder.stop(); // a file path on phones, a blob: URL on web
    if (path == null) {
      setState(() {
        _stage = _Stage.ready;
        _error = context.l10n.nothingRecorded;
      });
      return;
    }
    final bytes = await XFile(path).readAsBytes();
    final stamp = DateTime.now().toIso8601String().substring(0, 16).replaceAll(':', '-');
    setState(() {
      _result = PickedMedia(MediaKind.audio, bytes, 'voice-note-$stamp.${kIsWeb ? 'webm' : 'm4a'}',
          localPath: path, duration: _elapsed);
      _stage = _Stage.recorded;
      _level = 0;
    });
  }

  void _again() => setState(() {
        _result = null;
        _elapsed = Duration.zero;
        _stage = _Stage.ready;
      });

  static String _clock(Duration d) =>
      '${d.inMinutes}:${(d.inSeconds % 60).toString().padLeft(2, '0')}';

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final recording = _stage == _Stage.recording;
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 0, 24, 20),
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Text(context.l10n.voiceNote, style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 4),
          Text(context.l10n.recordHelp,
              style: const TextStyle(color: IranColors.muted, height: 1.4)),
          const SizedBox(height: 24),
          Center(
            child: Text(_clock(_elapsed),
                style: TextStyle(
                    fontSize: 44,
                    fontWeight: FontWeight.w800,
                    fontFeatures: const [FontFeature.tabularFigures()],
                    color: recording ? const Color(0xFFC0392B) : null)),
          ),
          const SizedBox(height: 4),
          Center(
            child: Text(recording ? context.l10n.recordingLeft(_clock(maxLength - _elapsed)) : ' ',
                style: const TextStyle(color: IranColors.muted, fontSize: 12)),
          ),
          const SizedBox(height: 16),
          // Live level meter so people can see the mic is hearing them.
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: LinearProgressIndicator(
              value: recording ? _level : 0,
              minHeight: 10,
              color: IranColors.ochre,
              backgroundColor: scheme.surfaceContainerHighest,
            ),
          ),
          const SizedBox(height: 24),
          if (_stage == _Stage.recorded && _result != null) ...[
            AudioNotePlayer.local(_result!.localPath!, knownDuration: _result!.duration),
            const SizedBox(height: 16),
          ],
          if (_error != null) ...[
            Text(_error!, style: TextStyle(color: scheme.error)),
            const SizedBox(height: 12),
          ],
          switch (_stage) {
            _Stage.ready => FilledButton.icon(
                onPressed: _start,
                icon: const Icon(Icons.mic),
                label: Text(context.l10n.startRecording),
                style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(52)),
              ),
            _Stage.recording => FilledButton.icon(
                onPressed: _stop,
                icon: const Icon(Icons.stop),
                label: Text(context.l10n.stop),
                style: FilledButton.styleFrom(
                    minimumSize: const Size.fromHeight(52), backgroundColor: const Color(0xFFC0392B)),
              ),
            _Stage.recorded => Row(children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _again,
                    icon: const Icon(Icons.refresh),
                    label: Text(context.l10n.recordAgain),
                    style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(52)),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: FilledButton.icon(
                    onPressed: () => Navigator.of(context).pop(_result),
                    icon: const Icon(Icons.check),
                    label: Text(context.l10n.useIt),
                    style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(52)),
                  ),
                ),
              ]),
          },
          const SizedBox(height: 8),
          TextButton(
            onPressed: () async {
              if (recording) {
                _ticker?.cancel();
                await _recorder.cancel(); // discards the file
              }
              if (context.mounted) Navigator.of(context).pop();
            },
            child: Text(context.l10n.cancel),
          ),
        ]),
      ),
    );
  }
}
