import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

import '../../data/models.dart';
import '../../data/providers.dart';
import '../../data/uploader.dart';
import 'audience.dart';
import 'audience_picker.dart';
import 'audio_note_player.dart';
import 'voice_recorder.dart';
import '../../l10n/l10n.dart';

/// Add a memory: whole family, one generation, or about specific people.
/// Photos, videos and voice notes are previewed on the device and uploaded only on Save.
class AddMemoryScreen extends ConsumerStatefulWidget {
  const AddMemoryScreen({super.key, required this.family});

  final MyFamily family;

  @override
  ConsumerState<AddMemoryScreen> createState() => _AddMemoryScreenState();
}

class _AddMemoryScreenState extends ConsumerState<AddMemoryScreen> {
  final _form = GlobalKey<FormState>();
  final _title = TextEditingController();
  final _story = TextEditingController();
  final _place = TextEditingController();
  String _scope = 'FAMILY';
  int? _generation;
  DateTime? _date;
  final Set<String> _people = {};
  AudienceChoice _audience = const AudienceChoice();
  /// Photos, videos and voice notes picked and previewed. Each is uploaded on Save; uploadedId
  /// remembers success so a second Save (after a network error) doesn't upload it again.
  final List<({PickedMedia media, String? uploadedId})> _photos = [];
  static const _maxMedia = 10;
  bool _saving = false;
  String? _progress; // "Uploading 2 of 5…"

  /// One key per "Add memory" screen. If Save fails halfway (bad network) and is tapped again,
  /// the same key is sent, so the server returns the first memory instead of making a duplicate.
  final String _idempotencyKey =
      '${DateTime.now().microsecondsSinceEpoch}-${Random.secure().nextInt(0x7fffffff)}';

  @override
  void dispose() {
    _title.dispose();
    _story.dispose();
    _place.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _date ?? now,
      firstDate: DateTime(1850),
      lastDate: now,
    );
    if (picked != null) setState(() => _date = picked);
  }

  Future<void> _addPhotos() async {
    try {
      final picked = await Uploader(ref.read(apiProvider)).pickMany(limit: _maxMedia - _photos.length);
      if (mounted) {
        setState(() => _photos.addAll(
            picked.take(_maxMedia - _photos.length).map((p) => (media: PickedMedia.photo(p), uploadedId: null))));
      }
    } catch (e) {
      _snack('$e');
    }
  }

  /// Swap one previewed photo for another.
  Future<void> _replacePhoto(int index) async {
    final picked = await Uploader(ref.read(apiProvider)).pickOne();
    if (picked != null && mounted) setState(() => _photos[index] = (media: PickedMedia.photo(picked), uploadedId: null));
  }

  Future<void> _addVideo() async {
    final source = await showModalBottomSheet<ImageSource>(
      context: context,
      builder: (sheet) => SafeArea(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          ListTile(
            leading: const Icon(Icons.video_library_outlined),
            title: Text(context.l10n.chooseVideo),
            onTap: () => Navigator.of(sheet).pop(ImageSource.gallery),
          ),
          ListTile(
            leading: const Icon(Icons.videocam_outlined),
            title: Text(context.l10n.recordVideo),
            onTap: () => Navigator.of(sheet).pop(ImageSource.camera),
          ),
        ]),
      ),
    );
    if (source == null) return;
    try {
      final v = await Uploader(ref.read(apiProvider)).pickVideo(source: source);
      if (v != null && mounted) setState(() => _photos.add((media: v, uploadedId: null)));
    } catch (e) {
      _snack('$e');
    }
  }

  Future<void> _addVoiceNote() async {
    final note = await showVoiceRecorder(context);
    if (note != null && mounted) setState(() => _photos.add((media: note, uploadedId: null)));
  }

  Future<void> _previewVoice(PickedMedia note) => showDialog<void>(
        context: context,
        builder: (d) => AlertDialog(
          title: Text(context.l10n.voiceNote),
          content: SizedBox(
            width: 360,
            child: AudioNotePlayer.local(note.localPath!, knownDuration: note.duration),
          ),
          actions: [TextButton(onPressed: () => Navigator.of(d).pop(), child: Text(d.l10n.close))],
        ),
      );

  static String _clock(Duration d) => '${d.inMinutes}:${(d.inSeconds % 60).toString().padLeft(2, '0')}';

  /// The preview square for one item: the photo itself, or a tile for a video or voice note.
  Widget _tile(PickedMedia m) {
    if (m.kind == MediaKind.photo) return Image.memory(m.bytes, width: 96, height: 96, fit: BoxFit.cover);
    final isVideo = m.kind == MediaKind.video;
    return Container(
      width: 96,
      height: 96,
      color: isVideo ? const Color(0xFF1E2A5A) : const Color(0xFFFBEFD9),
      child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
        Icon(isVideo ? Icons.play_circle_outline : Icons.mic,
            size: 32, color: isVideo ? Colors.white : const Color(0xFF6B4510)),
        const SizedBox(height: 4),
        Text(isVideo ? m.sizeLabel : (m.duration == null ? context.l10n.voice : _clock(m.duration!)),
            style: TextStyle(fontSize: 12, color: isVideo ? Colors.white70 : const Color(0xFF6B4510))),
      ]),
    );
  }

  /// Uploads whatever hasn't been uploaded yet; returns the public ids in order.
  Future<List<String>> _uploadPhotos() async {
    final uploader = Uploader(ref.read(apiProvider));
    // Read the strings before the first await: the screen's context mustn't be used across async gaps.
    final l = context.l10n;
    for (var i = 0; i < _photos.length; i++) {
      if (_photos[i].uploadedId != null) continue;
      final what = switch (_photos[i].media.kind) {
        MediaKind.photo => l.kindPhoto,
        MediaKind.video => l.kindVideo,
        MediaKind.audio => l.kindVoiceNote,
      };
      if (!mounted) return [];
      setState(() => _progress = l.uploadingItem(what, i + 1, _photos.length));
      final id = await uploader.uploadMedia(widget.family.id, _photos[i].media, onProgress: (p) {
        // Videos are big: show a percentage so people don't think it's stuck.
        if (mounted && _photos[i].media.kind == MediaKind.video) {
          setState(() => _progress = l.uploadingVideoPct(i + 1, _photos.length, (p * 100).round()));
        }
      });
      _photos[i] = (media: _photos[i].media, uploadedId: id);
    }
    return [for (final p in _photos) p.uploadedId!];
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    if (_scope == 'PERSONAL' && _people.isEmpty) {
      _snack(context.l10n.tagSomeone);
      return;
    }
    final problem = _audience.problem(myPersonId: widget.family.myPersonId);
    if (problem != null) {
      _snack(problem == AudienceProblem.noViewers ? context.l10n.chooseViewers : context.l10n.claimProfileFirst);
      return;
    }
    setState(() => _saving = true);
    try {
      final photoIds = await _uploadPhotos();
      if (mounted) setState(() => _progress = 'Saving…');
      await ref.read(apiProvider).createMemory(
        widget.family.id,
        {
          'scope': _scope,
          if (_scope == 'GENERATION') 'generation': _generation,
          'title': _title.text.trim(),
          if (_story.text.trim().isNotEmpty) 'story': _story.text.trim(),
          if (_place.text.trim().isNotEmpty) 'place': _place.text.trim(),
          if (_date != null) 'memoryDate': _date!.toIso8601String().substring(0, 10),
          'personIds': _people.toList(),
          'media': [
            for (var i = 0; i < photoIds.length; i++) {'publicId': photoIds[i], 'kind': _photos[i].media.apiKind, 'delivery': 'authenticated'},
          ],
          ..._audience.toJson(),
        },
        idempotencyKey: _idempotencyKey,
      );
      if (mounted) Navigator.of(context).pop(true);
    } catch (e) {
      _snack('$e');
    } finally {
      if (mounted) {
        setState(() {
          _saving = false;
          _progress = null;
        });
      }
    }
  }

  void _snack(String text) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  @override
  Widget build(BuildContext context) {
    final graph = ref.watch(graphProvider(widget.family.id)).valueOrNull;
    final generations = graph?.generations ?? 1;

    return Scaffold(
      appBar: AppBar(
        title: Text(context.l10n.addMemory),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: FilledButton(
              onPressed: _saving ? null : _save,
              child: _saving
                  ? const SizedBox.square(dimension: 18, child: CircularProgressIndicator(strokeWidth: 2))
                  : Text(context.l10n.save),
            ),
          ),
        ],
      ),
      body: Form(
        key: _form,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            SegmentedButton<String>(
              segments: [
                ButtonSegment(value: 'FAMILY', label: Text(context.l10n.wholeFamily), icon: const Icon(Icons.groups_outlined)),
                ButtonSegment(value: 'GENERATION', label: Text(context.l10n.generation), icon: const Icon(Icons.layers_outlined)),
                ButtonSegment(value: 'PERSONAL', label: Text(context.l10n.people), icon: const Icon(Icons.person_outline)),
              ],
              selected: {_scope},
              onSelectionChanged: (s) => setState(() {
                _scope = s.first;
                if (_scope == 'GENERATION') _generation ??= 1;
              }),
            ),
            const SizedBox(height: 16),
            if (_scope == 'GENERATION') ...[
              DropdownButtonFormField<int>(
                initialValue: _generation,
                decoration: InputDecoration(labelText: context.l10n.generation),
                items: [
                  for (var g = 1; g <= generations; g++) DropdownMenuItem(value: g, child: Text(context.l10n.generationN(g))),
                ],
                onChanged: (g) => setState(() => _generation = g),
              ),
              const SizedBox(height: 16),
            ],
            TextFormField(
              controller: _title,
              decoration: InputDecoration(labelText: context.l10n.title),
              maxLength: 160,
              validator: (v) => (v == null || v.trim().isEmpty) ? context.l10n.giveTitle : null,
            ),
            const SizedBox(height: 8),
            TextFormField(
              controller: _story,
              decoration: InputDecoration(labelText: context.l10n.theStory, alignLabelWithHint: true),
              minLines: 4,
              maxLines: 10,
              maxLength: 5000,
            ),
            const SizedBox(height: 8),
            Row(children: [
              Expanded(
                child: TextFormField(
                  controller: _place,
                  decoration: InputDecoration(labelText: context.l10n.place),
                  maxLength: 160,
                ),
              ),
              const SizedBox(width: 12),
              Padding(
                padding: const EdgeInsets.only(bottom: 22),
                child: OutlinedButton.icon(
                  onPressed: _pickDate,
                  icon: const Icon(Icons.event_outlined),
                  label: Text(formatDate(_date) ?? context.l10n.date),
                ),
              ),
            ]),
            const SizedBox(height: 8),
            Text(context.l10n.mediaHeading, style: Theme.of(context).textTheme.titleSmall),
            const SizedBox(height: 8),
            // Previews from the phone's memory: tap one to swap it, × to remove. Uploaded on Save.
            Wrap(spacing: 8, runSpacing: 8, children: [
              for (var i = 0; i < _photos.length; i++)
                Stack(children: [
                  InkWell(
                    onTap: _saving
                        ? null
                        : switch (_photos[i].media.kind) {
                            MediaKind.photo => () => _replacePhoto(i),
                            MediaKind.audio => () => _previewVoice(_photos[i].media),
                            MediaKind.video => null,
                          },
                    borderRadius: BorderRadius.circular(10),
                    child: ClipRRect(borderRadius: BorderRadius.circular(10), child: _tile(_photos[i].media)),
                  ),
                  Positioned(
                    top: 2,
                    right: 2,
                    child: Material(
                      color: Colors.black54,
                      shape: const CircleBorder(),
                      child: InkWell(
                        customBorder: const CircleBorder(),
                        onTap: _saving ? null : () => setState(() => _photos.removeAt(i)),
                        child: const Padding(
                          padding: EdgeInsets.all(4),
                          child: Icon(Icons.close, size: 16, color: Colors.white, semanticLabel: 'Remove'),
                        ),
                      ),
                    ),
                  ),
                  if (_photos[i].uploadedId != null)
                    const PositionedDirectional(
                      start: 4,
                      bottom: 4,
                      child: Icon(Icons.cloud_done, size: 18, color: Colors.white, semanticLabel: 'Uploaded'),
                    ),
                ]),
              if (_photos.length < _maxMedia)
                for (final (icon, label, action) in [
                  (Icons.add_photo_alternate_outlined, context.l10n.photos, _addPhotos),
                  (Icons.videocam_outlined, context.l10n.video, _addVideo),
                  (Icons.mic_none, context.l10n.voiceNote, _addVoiceNote),
                ])
                  SizedBox.square(
                    dimension: 96,
                    child: OutlinedButton(
                      onPressed: _saving ? null : action,
                      style: OutlinedButton.styleFrom(
                        padding: EdgeInsets.zero,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      ),
                      child: Column(mainAxisSize: MainAxisSize.min, children: [
                        Icon(icon),
                        const SizedBox(height: 4),
                        Text(label, style: const TextStyle(fontSize: 12)),
                      ]),
                    ),
                  ),
            ]),
            if (_photos.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Text(_progress ?? context.l10n.mediaHint,
                    style: Theme.of(context).textTheme.bodySmall),
              ),
            const SizedBox(height: 16),
            Text(_scope == 'PERSONAL' ? context.l10n.whoAbout : context.l10n.whoIn,
                style: Theme.of(context).textTheme.titleSmall),
            const SizedBox(height: 8),
            if (graph == null)
              const LinearProgressIndicator()
            else
              Wrap(spacing: 6, runSpacing: 6, children: [
                for (final p in graph.people)
                  FilterChip(
                    label: Text(p.displayName),
                    selected: _people.contains(p.id),
                    onSelected: (on) => setState(() {
                      if (on) {
                        _people.add(p.id);
                      } else {
                        _people.remove(p.id);
                      }
                    }),
                  ),
              ]),
            const SizedBox(height: 20),
            const Divider(),
            const SizedBox(height: 8),
            // Who can SEE it is a separate choice from who it's about (the chips above).
            if (graph != null)
              AudiencePicker(
                family: widget.family,
                people: graph.people,
                value: _audience,
                onChanged: (c) => setState(() => _audience = c),
              ),
          ],
        ),
      ),
    );
  }
}
