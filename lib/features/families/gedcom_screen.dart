import 'dart:convert';
import '../tree/tree_style.dart' show familyShortName;
import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';

import '../../core/theme.dart';
import '../../data/models.dart';
import '../../data/providers.dart';

/// Move a tree in and out of Ìran with GEDCOM (.ged), the format every family-tree site speaks.
/// Import is two steps: the server previews the file (nothing saved), then the user confirms.
class GedcomScreen extends ConsumerStatefulWidget {
  const GedcomScreen({super.key, required this.family});

  final MyFamily family;

  @override
  ConsumerState<GedcomScreen> createState() => _GedcomScreenState();
}

class _GedcomScreenState extends ConsumerState<GedcomScreen> {
  bool _exporting = false;
  bool _working = false;
  String? _fileName;
  String? _text;
  GedcomImportResult? _preview;
  String? _error;

  Future<void> _export() async {
    setState(() => _exporting = true);
    try {
      final (name, bytes) = await ref.read(apiProvider).exportGedcom(widget.family.id);
      await SharePlus.instance.share(ShareParams(
        files: [XFile.fromData(Uint8List.fromList(bytes), name: name, mimeType: 'text/plain')],
        fileNameOverrides: [name],
        subject: 'The ${familyShortName(widget.family.name)} family tree (GEDCOM)',
      ));
    } catch (e) {
      _snack('$e');
    } finally {
      if (mounted) setState(() => _exporting = false);
    }
  }

  Future<void> _pick() async {
    // file_picker 13: static pickFile() for one file, then readAsBytes() (works on web and mobile).
    // FileType.any: Android doesn't know the .ged extension, so a custom filter can fail there.
    final file = await FilePicker.pickFile(type: FileType.any);
    if (file == null) return;
    if (!file.name.toLowerCase().endsWith('.ged')) {
      _snack('Choose a .ged file (GEDCOM). Most family-tree sites can export one.');
      return;
    }
    final Uint8List bytes;
    try {
      bytes = await file.readAsBytes();
    } catch (_) {
      _snack('Couldn’t read that file. Try again.');
      return;
    }
    if (bytes.length > 5 * 1024 * 1024) {
      _snack('That file is over 5 MB. Export a smaller part of the tree.');
      return;
    }
    // Most exports are UTF-8. Older ones may be Latin-1: fall back if UTF-8 decoding fails.
    var text = utf8.decode(bytes, allowMalformed: true);
    // '\uFFFD' is the replacement character utf8.decode inserts for bytes that aren't valid UTF-8.
    // Keep it as an escape: pasted literally it can vanish, and contains('') is always true,
    // which would decode every file as Latin-1 and garble Yorùbá letters.
    if (text.contains('\uFFFD')) text = latin1.decode(bytes);

    setState(() {
      _fileName = file.name;
      _text = text;
      _preview = null;
      _error = null;
      _working = true;
    });
    try {
      final preview = await ref.read(apiProvider).importGedcom(widget.family.id, text, dryRun: true);
      setState(() => _preview = preview);
    } catch (e) {
      setState(() => _error = '$e');
    } finally {
      if (mounted) setState(() => _working = false);
    }
  }

  Future<void> _confirm() async {
    setState(() => _working = true);
    try {
      final done = await ref.read(apiProvider).importGedcom(widget.family.id, _text!, dryRun: false);
      ref.invalidate(graphProvider(widget.family.id));
      if (!mounted) return;
      _snack('Added ${done.people} people to the ${widget.family.name} tree.');
      Navigator.of(context).pop(true);
    } catch (e) {
      setState(() {
        _working = false;
        _error = '$e';
      });
    }
  }

  void _snack(String text) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  @override
  Widget build(BuildContext context) {
    final preview = _preview;
    return Scaffold(
      appBar: AppBar(title: const Text('Import & export')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 640),
          child: ListView(padding: const EdgeInsets.all(16), children: [
            _Section(
              icon: Icons.file_download_outlined,
              title: 'Export the tree',
              text: 'Download everyone on the tree as a GEDCOM (.ged) file. Open it in Ancestry, MyHeritage, '
                  'FamilySearch or Gramps, or keep it as a backup.',
              note: 'Phone numbers, addresses, photos and health records are never included.',
              action: FilledButton.icon(
                onPressed: _exporting ? null : _export,
                icon: _exporting
                    ? const SizedBox.square(dimension: 18, child: CircularProgressIndicator(strokeWidth: 2))
                    : const Icon(Icons.ios_share),
                label: const Text('Export .ged'),
              ),
            ),
            const SizedBox(height: 16),
            _Section(
              icon: Icons.file_upload_outlined,
              title: 'Import a tree',
              text: 'Already built your tree somewhere else? Export it there as GEDCOM, then add it here. '
                  'You’ll see what’s in the file before anything is saved.',
              action: OutlinedButton.icon(
                onPressed: _working ? null : _pick,
                icon: const Icon(Icons.folder_open_outlined),
                label: Text(_fileName == null ? 'Choose .ged file' : 'Choose another file'),
              ),
            ),
            if (_working && preview == null) ...[
              const SizedBox(height: 24),
              const Center(child: CircularProgressIndicator()),
              const SizedBox(height: 8),
              Center(child: Text('Reading $_fileName…', style: const TextStyle(color: IranColors.muted))),
            ],
            if (_error != null) ...[
              const SizedBox(height: 16),
              Text(_error!, style: TextStyle(color: Theme.of(context).colorScheme.error)),
            ],
            if (preview != null) ...[const SizedBox(height: 16), _previewCard(preview)],
          ]),
        ),
      ),
    );
  }

  Widget _previewCard(GedcomImportResult p) {
    Widget stat(int n, String label) => Expanded(
          child: Column(children: [
            Text('$n', style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w800)),
            Text(label, style: const TextStyle(color: IranColors.muted, fontSize: 12)),
          ]),
        );
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Text(_fileName ?? 'Preview', style: const TextStyle(fontWeight: FontWeight.w700)),
          const SizedBox(height: 14),
          Row(children: [stat(p.people, 'people'), stat(p.parentLinks, 'parent links'), stat(p.marriages, 'marriages')]),
          const SizedBox(height: 14),
          Wrap(spacing: 6, runSpacing: 6, children: [
            for (final name in p.sample) Chip(visualDensity: VisualDensity.compact, label: Text(name)),
            if (p.people > p.sample.length)
              Chip(visualDensity: VisualDensity.compact, label: Text('+${p.people - p.sample.length} more')),
          ]),
          if (p.alreadyInFamily > 0) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: IranColors.ochre.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                'This tree already has ${p.alreadyInFamily} people. The imported people are added alongside '
                'them, not merged, so anyone in both will appear twice. For a clean copy, start a new family '
                'and import there.',
                style: const TextStyle(height: 1.4),
              ),
            ),
          ],
          if (p.warnings.isNotEmpty) ...[
            const SizedBox(height: 8),
            ExpansionTile(
              tilePadding: EdgeInsets.zero,
              title: Text('${p.warnings.length + p.moreWarnings} '
                  '${p.warnings.length + p.moreWarnings == 1 ? 'thing' : 'things'} to check'),
              subtitle: const Text('Skipped lines and links that break family rules'),
              children: [
                for (final w in p.warnings)
                  ListTile(
                    dense: true,
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.info_outline, size: 18),
                    title: Text(w),
                  ),
                if (p.moreWarnings > 0) Text('…and ${p.moreWarnings} more', style: const TextStyle(color: IranColors.muted)),
              ],
            ),
          ],
          const SizedBox(height: 12),
          const Text(
            'Dates like “about 1931” are kept in each person’s life story; only exact dates are used for '
            'birthdays and reminders.',
            style: TextStyle(color: IranColors.muted, fontSize: 12),
          ),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: _working ? null : _confirm,
            style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(48)),
            child: _working
                ? const SizedBox.square(dimension: 18, child: CircularProgressIndicator(strokeWidth: 2))
                : Text('Import ${p.people} people'),
          ),
        ]),
      ),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({required this.icon, required this.title, required this.text, this.note, required this.action});

  final IconData icon;
  final String title;
  final String text;
  final String? note;
  final Widget action;

  @override
  Widget build(BuildContext context) => Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Icon(icon, color: Theme.of(context).colorScheme.primary),
              const SizedBox(width: 10),
              Text(title, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
            ]),
            const SizedBox(height: 8),
            Text(text, style: const TextStyle(height: 1.4)),
            if (note != null) ...[
              const SizedBox(height: 6),
              Row(children: [
                const Icon(Icons.lock_outline, size: 14, color: IranColors.muted),
                const SizedBox(width: 6),
                Expanded(child: Text(note!, style: const TextStyle(color: IranColors.muted, fontSize: 12))),
              ]),
            ],
            const SizedBox(height: 14),
            action,
          ]),
        ),
      );
}
