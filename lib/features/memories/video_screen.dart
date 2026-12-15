import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';

/// Full-screen video player for a memory's video (streamed from Cloudinary).
class VideoScreen extends StatefulWidget {
  const VideoScreen({super.key, required this.url, this.title});

  final String url;
  final String? title;

  @override
  State<VideoScreen> createState() => _VideoScreenState();
}

class _VideoScreenState extends State<VideoScreen> {
  late final VideoPlayerController _c = VideoPlayerController.networkUrl(Uri.parse(widget.url));
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    _c.addListener(() {
      if (mounted) setState(() {});
    });
    _c.initialize().then((_) => _c.play()).catchError((_) {
      if (mounted) setState(() => _failed = true);
    });
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  static String _clock(Duration d) => '${d.inMinutes}:${(d.inSeconds % 60).toString().padLeft(2, '0')}';

  @override
  Widget build(BuildContext context) {
    final v = _c.value;
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        title: Text(widget.title ?? 'Video', maxLines: 1, overflow: TextOverflow.ellipsis),
      ),
      body: Column(children: [
        Expanded(
          child: Center(
            child: _failed
                ? const Text('Couldn’t play this video. Check your connection.', style: TextStyle(color: Colors.white70))
                : !v.isInitialized
                    ? const CircularProgressIndicator(color: Colors.white)
                    : GestureDetector(
                        onTap: () => v.isPlaying ? _c.pause() : _c.play(),
                        child: AspectRatio(aspectRatio: v.aspectRatio, child: VideoPlayer(_c)),
                      ),
          ),
        ),
        if (v.isInitialized)
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(8, 0, 16, 8),
              child: Row(children: [
                IconButton(
                  tooltip: v.isPlaying ? 'Pause' : 'Play',
                  color: Colors.white,
                  onPressed: () => v.isPlaying ? _c.pause() : _c.play(),
                  icon: Icon(v.isPlaying ? Icons.pause : Icons.play_arrow),
                ),
                Expanded(
                  child: VideoProgressIndicator(
                    _c,
                    allowScrubbing: true,
                    colors: const VideoProgressColors(playedColor: Color(0xFFE0A63A)),
                  ),
                ),
                const SizedBox(width: 12),
                Text('${_clock(v.position)} / ${_clock(v.duration)}',
                    style: const TextStyle(color: Colors.white70, fontSize: 12)),
              ]),
            ),
          ),
      ]),
    );
  }
}
