import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme.dart';
import '../../data/models.dart';
import '../../data/providers.dart';
import '../../l10n/l10n.dart';

/// The family's relationship words for one language. Everyone can read them; admins can replace
/// any word with what their family actually says (usage differs between towns and families).
class KinshipWordsScreen extends ConsumerStatefulWidget {
  const KinshipWordsScreen({super.key, required this.family});

  final MyFamily family;

  @override
  ConsumerState<KinshipWordsScreen> createState() => _KinshipWordsScreenState();
}

class _KinshipWordsScreenState extends ConsumerState<KinshipWordsScreen> {
  String _lang = 'YO';
  KinshipTerms? _terms;
  final Map<String, TextEditingController> _edits = {};
  bool _loading = true;
  bool _saving = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    final mine = ref.read(kinshipLanguageProvider).valueOrNull;
    if (mine != null && mine != 'EN') _lang = mine;
    _load();
  }

  @override
  void dispose() {
    for (final c in _edits.values) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final t = await ref.read(apiProvider).kinshipTerms(widget.family.id, _lang);
      for (final c in _edits.values) {
        c.dispose();
      }
      _edits
        ..clear()
        ..addAll({for (final r in t.rows) r.key: TextEditingController(text: r.term)});
      setState(() => _terms = t);
    } catch (e) {
      setState(() => _error = '$e');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Map<String, String?> get _changes {
    final t = _terms;
    if (t == null) return {};
    return {
      for (final r in t.rows)
        if (_edits[r.key]!.text.trim() != r.term) r.key: _edits[r.key]!.text.trim(),
    };
  }

  Future<void> _save() async {
    setState(() => _saving = true);
    try {
      final t = await ref.read(apiProvider).updateKinshipTerms(widget.family.id, _lang, _changes);
      for (final r in t.rows) {
        _edits[r.key]!.text = r.term;
      }
      setState(() => _terms = t);
      ref.invalidate(kinshipProvider); // labels on cards pick up the new words
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(context.l10n.savedForFamily)));
      }
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$e')));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = _terms;
    final canEdit = t?.canEdit ?? false;
    final dirty = _changes.isNotEmpty;
    final rtl = _lang == 'AR';
    return Scaffold(
      appBar: AppBar(
        title: Text(context.l10n.relationshipWords),
        actions: [
          if (canEdit)
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: FilledButton(
                onPressed: dirty && !_saving ? _save : null,
                child: _saving
                    ? const SizedBox.square(dimension: 16, child: CircularProgressIndicator(strokeWidth: 2))
                    : Text(context.l10n.save),
              ),
            ),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: ListView(padding: const EdgeInsets.all(16), children: [
            SegmentedButton<String>(
              showSelectedIcon: false,
              segments: [
                for (final (code, name, _) in kinshipLanguages.where((l) => l.$1 != 'EN'))
                  ButtonSegment(value: code, label: Text(name, overflow: TextOverflow.ellipsis)),
              ],
              selected: {_lang},
              onSelectionChanged: (s) {
                if (dirty) {
                  ScaffoldMessenger.of(context)
                      .showSnackBar(SnackBar(content: Text(context.l10n.saveOrUndo)));
                  return;
                }
                setState(() => _lang = s.first);
                _load();
              },
            ),
            const SizedBox(height: 12),
            Text(
              canEdit
                  ? context.l10n.wordsIntroEdit(widget.family.name)
                  : context.l10n.wordsIntroView(widget.family.name),
              style: const TextStyle(color: IranColors.muted, height: 1.4),
            ),
            if (_lang != 'FR') ...[
              const SizedBox(height: 8),
              Text(
                context.l10n.wordsDraft,
                style: const TextStyle(color: IranColors.ochreText, fontSize: 12),
              ),
            ],
            const SizedBox(height: 16),
            if (_loading) const Center(child: Padding(padding: EdgeInsets.all(24), child: CircularProgressIndicator())),
            if (_error != null) Text(_error!, style: TextStyle(color: Theme.of(context).colorScheme.error)),
            if (!_loading && t != null)
              Card(
                child: Column(children: [
                  for (final r in t.rows) ...[
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
                      child: Row(crossAxisAlignment: CrossAxisAlignment.center, children: [
                        Expanded(
                          flex: 5,
                          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                            Text(r.meaning, style: const TextStyle(fontWeight: FontWeight.w600)),
                            if (r.custom)
                              Text(context.l10n.defaultTerm(r.defaultTerm),
                                  textDirection: rtl ? TextDirection.rtl : null,
                                  style: const TextStyle(color: IranColors.muted, fontSize: 12)),
                          ]),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          flex: 4,
                          child: canEdit
                              ? TextField(
                                  controller: _edits[r.key],
                                  textDirection: rtl ? TextDirection.rtl : TextDirection.ltr,
                                  maxLength: 60,
                                  onChanged: (_) => setState(() {}),
                                  decoration: InputDecoration(
                                    isDense: true,
                                    counterText: '',
                                    hintText: r.defaultTerm,
                                  ),
                                )
                              : Text(r.term,
                                  textDirection: rtl ? TextDirection.rtl : null,
                                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
                        ),
                      ]),
                    ),
                    if (r != t.rows.last) const Divider(height: 1),
                  ],
                ]),
              ),
          ]),
        ),
      ),
    );
  }
}
