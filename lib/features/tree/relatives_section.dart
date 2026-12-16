import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme.dart';
import '../../data/models.dart';
import '../../data/providers.dart';
import '../../l10n/l10n.dart';

/// Parents, spouses, children and siblings on a person's panel, each with what kind of link it
/// is: "Morenike · marriage 2 · m. 1958 · widowed", "Femi · adoptive", "Bukola · half".
/// Editors get a pencil on each link to record a divorce, a wedding date or an adoption.
class RelativesSection extends StatelessWidget {
  const RelativesSection({
    super.key,
    required this.family,
    required this.graph,
    required this.person,
    required this.onSelect,
    required this.canEdit,
  });

  final MyFamily family;
  final FamilyGraphData graph;
  final Person person;
  final void Function(String personId) onSelect;
  final bool canEdit;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final id = person.id;

    String? parentTag(String parent, String child, {required bool asParent}) {
      return switch (graph.parentKindOf(parent, child)) {
        'ADOPTIVE' => asParent ? l.tagAdoptive : l.tagAdopted,
        'FOSTER' => l.tagFoster,
        _ => null,
      };
    }

    String spouseTag(Person s) {
      final r = graph.marriage(id, s.id);
      final parts = <String>[];
      final n = graph.marriageOrder(id, s.id);
      if (n != null) parts.add(l.marriageNumber(n));
      final start = r?.startDate, end = r?.endDate, reason = r?.endReason;
      if (start != null) parts.add(l.marriedYear('${start.year}'));
      if (reason != null) parts.add(l.marriageEnded(reason) + (end != null ? ' ${end.year}' : ''));
      return parts.join(' · ');
    }

    final groups = <(String, List<_Link>)>[
      (l.relGroupParents, [
        for (final p in graph.parentsOf(id))
          _Link(p, parentTag(p.id, id, asParent: true), graph.parentLink(p.id, id)),
      ]),
      (l.relGroupSpouses, [
        for (final s in graph.spousesOf(id)) _Link(s, spouseTag(s), graph.marriage(id, s.id)),
      ]),
      (l.relGroupChildren, [
        for (final c in graph.childrenOf(id))
          _Link(c, parentTag(id, c.id, asParent: false), graph.parentLink(id, c.id)),
      ]),
      (l.relGroupSiblings, [
        for (final s in graph.siblingsOf(id))
          _Link(s, switch (graph.siblingKind(id, s.id)) {
            'half' => l.tagHalf,
            'adoptive' => l.tagAdoptive,
            _ => null,
          }, null),
      ]),
    ].where((g) => g.$2.isNotEmpty).toList();

    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      for (final g in groups) ...[
        const SizedBox(height: 8),
        Text(g.$1, style: const TextStyle(fontSize: 12, color: IranColors.muted)),
        const SizedBox(height: 6),
        Wrap(spacing: 6, runSpacing: 6, children: [
          for (final link in g.$2)
            InputChip(
              label: Text(link.tag == null || link.tag!.isEmpty
                  ? link.person.displayName
                  : '${link.person.displayName} · ${link.tag}'),
              onPressed: () => onSelect(link.person.id),
              deleteIcon: const Icon(Icons.edit_outlined, size: 16),
              deleteButtonTooltipMessage: l.edit,
              onDeleted: canEdit && link.relationship != null
                  ? () => showRelationshipSheet(context, family: family, graph: graph, link: link.relationship!)
                  : null,
            ),
        ]),
      ],
    ]);
  }
}

class _Link {
  const _Link(this.person, this.tag, this.relationship);

  final Person person;
  final String? tag;
  final Relationship? relationship;
}

/// Edit one link: a marriage (wedding date, ended by divorce / separation / death) or a parent
/// link (birth, adoptive or foster, and when). Or remove it.
Future<void> showRelationshipSheet(
  BuildContext context, {
  required MyFamily family,
  required FamilyGraphData graph,
  required Relationship link,
}) =>
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => _RelationshipSheet(family: family, graph: graph, link: link),
    );

class _RelationshipSheet extends ConsumerStatefulWidget {
  const _RelationshipSheet({required this.family, required this.graph, required this.link});

  final MyFamily family;
  final FamilyGraphData graph;
  final Relationship link;

  @override
  ConsumerState<_RelationshipSheet> createState() => _RelationshipSheetState();
}

class _RelationshipSheetState extends ConsumerState<_RelationshipSheet> {
  late DateTime? _start = widget.link.startDate;
  late DateTime? _end = widget.link.endDate;
  late bool _ended = widget.link.endReason != null || widget.link.endDate != null;
  late String _reason = widget.link.endReason ?? 'DIVORCED';
  late String _kind = widget.link.parentKind ?? 'BIRTH';
  bool _saving = false;

  Relationship get r => widget.link;
  String _name(String id) => widget.graph.byId[id]?.displayName ?? '?';

  Future<DateTime?> _pick(DateTime? current) {
    final now = DateTime.now();
    return showDatePicker(context: context, initialDate: current ?? now, firstDate: DateTime(1700), lastDate: now);
  }

  Future<void> _save() async {
    setState(() => _saving = true);
    try {
      await ref.read(apiProvider).updateRelationship(
            widget.family.id,
            r.id,
            startDate: r.isParent ? (_kind == 'BIRTH' ? null : _start) : _start,
            endDate: !r.isParent && _ended ? _end : null,
            endReason: !r.isParent && _ended ? _reason : null,
            parentKind: r.isParent ? _kind : null,
          );
      ref.invalidate(graphProvider(widget.family.id));
      if (mounted) Navigator.of(context).pop();
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$e')));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _remove() async {
    final l = context.l10n;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        content: Text(l.removeLinkConfirm(_name(r.from), _name(r.to))),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(l.cancel)),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: Text(l.remove)),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    try {
      await ref.read(apiProvider).deleteRelationship(widget.family.id, r.id);
      ref.invalidate(graphProvider(widget.family.id));
      if (mounted) Navigator.of(context).pop();
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$e')));
    }
  }

  /// Choice chips wrap onto a second line on narrow phones (a segmented button would overflow).
  Widget _choices(Map<String, String> options, String selected, ValueChanged<String> onChanged) => Wrap(
        spacing: 6,
        runSpacing: 6,
        children: [
          for (final e in options.entries)
            ChoiceChip(label: Text(e.value), selected: e.key == selected, onSelected: (_) => onChanged(e.key)),
        ],
      );

  Widget _dateRow(String label, DateTime? value, ValueChanged<DateTime?> onChanged) {
    final l = context.l10n;
    return ListTile(
      contentPadding: EdgeInsets.zero,
      title: Text(label),
      subtitle: Text(formatDate(value) ?? l.notSet),
      trailing: Wrap(children: [
        if (value != null)
          IconButton(tooltip: l.clear, icon: const Icon(Icons.close), onPressed: () => onChanged(null)),
        IconButton(
          tooltip: label,
          icon: const Icon(Icons.event_outlined),
          onPressed: () async {
            final d = await _pick(value);
            if (d != null) onChanged(d);
          },
        ),
      ]),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Padding(
      padding: EdgeInsets.fromLTRB(20, 0, 20, 20 + MediaQuery.viewInsetsOf(context).bottom),
      child: SingleChildScrollView(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
          Text(r.isParent ? l.parentLinkDetails(_name(r.from), _name(r.to)) : l.marriageDetails,
              style: Theme.of(context).textTheme.titleMedium),
          if (!r.isParent)
            Text(l.linkDetailsTitle(_name(r.from), _name(r.to)), style: const TextStyle(color: IranColors.muted)),
          const SizedBox(height: 12),
          if (r.isParent) ...[
            Text(l.parentKindLabel, style: const TextStyle(fontSize: 12, color: IranColors.muted)),
            const SizedBox(height: 6),
            _choices({'BIRTH': l.kindBirth, 'ADOPTIVE': l.kindAdoptive, 'FOSTER': l.kindFoster}, _kind,
                (v) => setState(() => _kind = v)),
            if (_kind != 'BIRTH') _dateRow(l.adoptionDate, _start, (d) => setState(() => _start = d)),
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(l.healthBirthOnly, style: const TextStyle(fontSize: 12, color: IranColors.muted)),
            ),
          ] else ...[
            _dateRow(l.weddingDate, _start, (d) => setState(() => _start = d)),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(l.marriageEndedSwitch),
              value: _ended,
              onChanged: (v) => setState(() => _ended = v),
            ),
            if (_ended) ...[
              Text(l.endReasonLabel, style: const TextStyle(fontSize: 12, color: IranColors.muted)),
              const SizedBox(height: 6),
              _choices({'DIVORCED': l.reasonDivorced, 'SEPARATED': l.reasonSeparated, 'WIDOWED': l.reasonWidowed}, _reason,
                  (v) => setState(() => _reason = v)),
              _dateRow(l.endDateLabel, _end, (d) => setState(() => _end = d)),
            ],
          ],
          const SizedBox(height: 16),
          Row(children: [
            TextButton.icon(
              onPressed: _saving ? null : _remove,
              icon: const Icon(Icons.link_off),
              label: Text(l.removeLink),
              style: TextButton.styleFrom(foregroundColor: Theme.of(context).colorScheme.error),
            ),
            const Spacer(),
            FilledButton(onPressed: _saving ? null : _save, child: Text(l.save)),
          ]),
        ]),
      ),
    );
  }
}
