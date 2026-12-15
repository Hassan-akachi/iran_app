import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme.dart';
import '../../data/community_models.dart';
import '../../data/models.dart';
import '../../data/providers.dart';
import '../../l10n/l10n.dart';

/// On a departed relative's profile: candles lit by the family and written tributes.
class RemembranceSection extends ConsumerStatefulWidget {
  const RemembranceSection({super.key, required this.familyId, required this.person});

  final String familyId;
  final Person person;

  @override
  ConsumerState<RemembranceSection> createState() => _RemembranceSectionState();
}

class _RemembranceSectionState extends ConsumerState<RemembranceSection> {
  bool _busy = false;
  bool _all = false;

  ({String familyId, String personId}) get _key => (familyId: widget.familyId, personId: widget.person.id);

  Future<void> _run(Future<Remembrance> Function() action) async {
    setState(() => _busy = true);
    try {
      await action();
      ref.invalidate(remembranceProvider(_key));
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$e')));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _write() async {
    final text = TextEditingController();
    final first = widget.person.preferredName ?? widget.person.firstName;
    final message = await showDialog<String>(
      context: context,
      builder: (d) => AlertDialog(
        title: Text(d.l10n.tributeTo(first)),
        content: TextField(
          controller: text,
          autofocus: true,
          maxLines: 5,
          maxLength: 1000,
          textCapitalization: TextCapitalization.sentences,
          decoration: InputDecoration(hintText: d.l10n.tributeHint, border: const OutlineInputBorder()),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(d), child: Text(d.l10n.cancel)),
          FilledButton(onPressed: () => Navigator.pop(d, text.text.trim()), child: Text(d.l10n.post)),
        ],
      ),
    );
    text.dispose();
    if (message == null || message.isEmpty) return;
    await _run(() => ref.read(apiProvider).addTribute(widget.familyId, widget.person.id, message: message));
  }

  @override
  Widget build(BuildContext context) {
    final r = ref.watch(remembranceProvider(_key));
    final first = widget.person.preferredName ?? widget.person.firstName;
    final scheme = Theme.of(context).colorScheme;

    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const Divider(),
      const SizedBox(height: 8),
      Text(context.l10n.rememberingName(first), style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
      const SizedBox(height: 8),
      r.when(
        loading: () => const Padding(padding: EdgeInsets.all(12), child: LinearProgressIndicator()),
        error: (e, _) => Text(context.l10n.couldntLoadTributes('$e'), style: TextStyle(color: scheme.error)),
        data: (data) {
          final shown = _all ? data.tributes : data.tributes.take(3).toList();
          return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: IranColors.ochre.withValues(alpha: 0.10),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(children: [
                _Candles(count: data.candles),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    data.candles == 0
                        ? context.l10n.firstCandle(first)
                        : context.l10n.candlesLit(data.candles, data.lighters),
                  ),
                ),
              ]),
            ),
            const SizedBox(height: 10),
            Wrap(spacing: 8, runSpacing: 8, children: [
              FilledButton.tonalIcon(
                onPressed: _busy || data.litByMeToday
                    ? null
                    : () => _run(() => ref.read(apiProvider).addTribute(widget.familyId, widget.person.id)),
                icon: const Text('🕯️'),
                label: Text(data.litByMeToday ? context.l10n.litToday : context.l10n.lightCandle),
              ),
              OutlinedButton.icon(
                onPressed: _busy ? null : _write,
                icon: const Icon(Icons.edit_note_outlined),
                label: Text(context.l10n.writeTribute),
              ),
            ]),
            for (final t in shown)
              Padding(
                padding: const EdgeInsets.only(top: 12),
                child: Container(
                  padding: const EdgeInsetsDirectional.fromSTEB(12, 4, 4, 4),
                  decoration: const BoxDecoration(border: BorderDirectional(start: BorderSide(color: IranColors.ochre, width: 2))),
                  child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Expanded(
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text(t.message ?? '', style: const TextStyle(height: 1.45)),
                        const SizedBox(height: 4),
                        Text('${t.authorName} · ${_ago(context, t.createdAt)}',
                            style: const TextStyle(color: IranColors.muted, fontSize: 12)),
                      ]),
                    ),
                    if (t.canDelete)
                      IconButton(
                        tooltip: context.l10n.removeTribute,
                        icon: const Icon(Icons.close, size: 18),
                        onPressed: _busy
                            ? null
                            : () => _run(() => ref.read(apiProvider).deleteTribute(widget.familyId, widget.person.id, t.id)),
                      ),
                  ]),
                ),
              ),
            if (!_all && data.tributes.length > 3)
              TextButton(
                onPressed: () => setState(() => _all = true),
                child: Text(context.l10n.showAllTributes(data.tributes.length)),
              ),
            const SizedBox(height: 8),
          ]);
        },
      ),
    ]);
  }
}

/// Up to five little flames; the number says the rest.
class _Candles extends StatelessWidget {
  const _Candles({required this.count});
  final int count;

  @override
  Widget build(BuildContext context) {
    final n = count.clamp(1, 5);
    return Opacity(
      opacity: count == 0 ? 0.35 : 1,
      child: Text('🕯️' * n, style: const TextStyle(fontSize: 22)),
    );
  }
}

/// "3 h ago" style, in the app's language (intl's compact relative time isn't in every locale, so
/// recent ones use our own strings and older ones a date).
String _ago(BuildContext context, DateTime t) {
  final d = DateTime.now().difference(t);
  if (d.inDays < 1) return context.l10n.today;
  if (d.inDays < 30) return context.l10n.daysAgo(d.inDays);
  return formatDate(t) ?? '';
}
