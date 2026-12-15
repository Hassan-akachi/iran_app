import 'dart:async';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:just_audio/just_audio.dart';

import '../../core/theme.dart';

/// A compact voice-note player: play/pause, a seek bar and the time.
/// `.network` plays an uploaded note (Cloudinary MP3); `.local` plays a recording before Save.
class AudioNotePlayer extends StatefulWidget {
  const AudioNotePlayer.network(String url, {super.key, this.knownDuration, this.label})
      : source = url,
        local = false;

  const AudioNotePlayer.local(String path, {super.key, this.knownDuration, this.label})
      : source = path,
        local = true;

  final String source;
  final bool local;
  final Duration? knownDuration;
  final String? label;

  @override
  State<AudioNotePlayer> createState() => _AudioNotePlayerState();
}

class _AudioNotePlayerState extends State<AudioNotePlayer> {
  final _player = AudioPlayer();
  bool _loaded = false;
  bool _failed = false;
  final _subs = <StreamSubscription<dynamic>>[];

  @override
  void initState() {
    super.initState();
    // Rebuild on position/state changes only while this widget is on screen.
    _subs.add(_player.positionStream.listen((_) {
      if (mounted) setState(() {});
    }));
    _subs.add(_player.playerStateStream.listen((s) {
      if (s.processingState == ProcessingState.completed) {
        _player.pause();
        _player.seek(Duration.zero);
      }
      if (mounted) setState(() {});
    }));
  }

  @override
  void dispose() {
    for (final s in _subs) {
      s.cancel();
    }
    _player.dispose();
    super.dispose();
  }

  /// Load lazily on first play, so a list of memories doesn't download every note.
  Future<void> _ensureLoaded() async {
    if (_loaded) return;
    try {
      if (widget.local && !kIsWeb) {
        await _player.setFilePath(widget.source);
      } else {
        await _player.setUrl(widget.source); // web recordings are blob: URLs
      }
      _loaded = true;
    } catch (_) {
      setState(() => _failed = true);
    }
  }

  Future<void> _toggle() async {
    await _ensureLoaded();
    if (_failed) return;
    _player.playing ? await _player.pause() : await _player.play();
  }

  static String _clock(Duration d) => '${d.inMinutes}:${(d.inSeconds % 60).toString().padLeft(2, '0')}';

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final total = _player.duration ?? widget.knownDuration ?? Duration.zero;
    final pos = _player.position;
    final loading = _player.processingState == ProcessingState.loading ||
        _player.processingState == ProcessingState.buffering;
    final max = total.inMilliseconds.toDouble();

    return Container(
      padding: const EdgeInsetsDirectional.fromSTEB(4, 4, 14, 4),
      decoration: BoxDecoration(
        color: scheme.primaryContainer.withValues(alpha: 0.45),
        borderRadius: BorderRadius.circular(40),
      ),
      child: Row(children: [
        IconButton.filled(
          tooltip: _player.playing ? 'Pause' : 'Play voice note',
          onPressed: _failed ? null : _toggle,
          icon: loading
              ? const SizedBox.square(dimension: 18, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
              : Icon(_player.playing ? Icons.pause : Icons.play_arrow),
        ),
        const SizedBox(width: 4),
        Expanded(
          child: _failed
              ? const Text('Couldn’t play this note', style: TextStyle(color: IranColors.muted))
              : Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
                  if (widget.label != null)
                    Padding(
                      padding: const EdgeInsetsDirectional.only(start: 12, top: 4),
                      child: Text(widget.label!, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
                    ),
                  SliderTheme(
                    data: SliderTheme.of(context).copyWith(
                      trackHeight: 3,
                      thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 6),
                      overlayShape: const RoundSliderOverlayShape(overlayRadius: 12),
                    ),
                    child: Slider(
                      value: max <= 0 ? 0 : pos.inMilliseconds.clamp(0, max.toInt()).toDouble(),
                      max: max <= 0 ? 1 : max,
                      activeColor: IranColors.ochre,
                      onChanged: max <= 0 || !_loaded ? null : (v) => _player.seek(Duration(milliseconds: v.round())),
                    ),
                  ),
                ]),
        ),
        Text(
          total == Duration.zero ? _clock(pos) : '${_clock(pos)} / ${_clock(total)}',
          style: const TextStyle(fontSize: 12, fontFeatures: [FontFeature.tabularFigures()], color: IranColors.muted),
        ),
      ]),
    );
  }
}
