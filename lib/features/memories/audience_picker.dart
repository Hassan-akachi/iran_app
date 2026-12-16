import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/models.dart';
import '../../data/providers.dart';
import '../../l10n/l10n.dart';
import 'audience.dart';

/// "Who can see this?": used when adding a memory and when changing it later.
/// For a household it asks the server who that is and lists the names before saving,
/// so nobody has to guess what "Extended family" means on their tree.
class AudiencePicker extends ConsumerStatefulWidget {
  const AudiencePicker({
    super.key,
    required this.family,
    required this.people,
    required this.value,
    required this.onChanged,
  });

  final MyFamily family;

  /// Everyone on the tree (from the graph), for "Whose household?" and "Specific people".
  final List<Person> people;
  final AudienceChoice value;
  final ValueChanged<AudienceChoice> onChanged;

  @override
  ConsumerState<AudiencePicker> createState() => _AudiencePickerState();
}

class _AudiencePickerState extends ConsumerState<AudiencePicker> {
  // One request per (type, anchor), not one per rebuild.
  final Map<String, Future<AudiencePreview>> _previews = {};

  Future<AudiencePreview> _preview(AudienceChoice c) => _previews.putIfAbsent(
        '${c.type.api}|${c.anchorPersonId}',
        () => ref.read(apiProvider).audiencePreview(widget.family.id, c.type.api, anchorPersonId: c.anchorPersonId),
      );

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final c = widget.value;
    final me = widget.family.myPersonId;
    final muted = Theme.of(context).textTheme.bodySmall;

    final label = {
      AudienceType.family: l.audienceFamily,
      AudienceType.nuclear: l.audienceNuclear,
      AudienceType.extended: l.audienceExtended,
      AudienceType.people: l.audiencePeople,
    };
    final hint = {
      AudienceType.family: l.audienceFamilyHint,
      AudienceType.nuclear: l.audienceNuclearHint,
      AudienceType.extended: l.audienceExtendedHint,
      AudienceType.people: l.audiencePeopleHint,
    };

    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(l.whoCanSee, style: Theme.of(context).textTheme.titleSmall),
      const SizedBox(height: 8),
      Wrap(spacing: 6, runSpacing: 6, children: [
        for (final t in AudienceType.values)
          ChoiceChip(
            avatar: Icon(t == AudienceType.family ? Icons.groups_outlined : Icons.lock_outline, size: 18),
            label: Text(label[t]!),
            selected: c.type == t,
            onSelected: (_) => widget.onChanged(c.copyWith(type: t)),
          ),
      ]),
      const SizedBox(height: 6),
      Text(hint[c.type]!, style: muted),
      if (c.type.hasAnchor) ...[
        const SizedBox(height: 12),
        DropdownButtonFormField<String>(
          initialValue: c.anchorPersonId ?? me,
          decoration: InputDecoration(labelText: l.whoseHousehold),
          items: [
            for (final p in widget.people)
              DropdownMenuItem(value: p.id, child: Text(p.id == me ? l.meName(p.displayName) : p.displayName)),
          ],
          onChanged: (id) => widget.onChanged(c.copyWith(anchorPersonId: id)),
        ),
        const SizedBox(height: 8),
        if (c.anchorPersonId == null && me == null)
          Text(l.claimProfileFirst, style: muted?.copyWith(color: Theme.of(context).colorScheme.error))
        else
          FutureBuilder<AudiencePreview>(
            future: _preview(c),
            builder: (context, snap) {
              if (snap.hasError) return Text('${snap.error}', style: muted);
              if (!snap.hasData) return const LinearProgressIndicator();
              final members = snap.data!.members;
              return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(l.audienceWillSee(members.length), style: muted),
                const SizedBox(height: 6),
                Wrap(spacing: 6, runSpacing: 6, children: [
                  for (final m in members)
                    Chip(
                      visualDensity: VisualDensity.compact,
                      label: Text(m.hasAccount ? m.name : '${m.name} · ${l.noAccountYet}',
                          style: const TextStyle(fontSize: 12)),
                    ),
                ]),
              ]);
            },
          ),
      ],
      if (c.type == AudienceType.people) ...[
        const SizedBox(height: 8),
        Wrap(spacing: 6, runSpacing: 6, children: [
          for (final p in widget.people.where((p) => p.id != me))
            FilterChip(
              label: Text(p.displayName),
              selected: c.viewerPersonIds.contains(p.id),
              onSelected: (on) => widget.onChanged(c.copyWith(
                viewerPersonIds: on ? {...c.viewerPersonIds, p.id} : ({...c.viewerPersonIds}..remove(p.id)),
              )),
            ),
        ]),
      ],
      const SizedBox(height: 8),
      Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Icon(Icons.info_outline, size: 16, color: muted?.color),
        const SizedBox(width: 6),
        Expanded(child: Text(l.tagsAreNotAccess, style: muted)),
      ]),
    ]);
  }
}

/// Bottom sheet to change who sees a saved memory (writer only). Returns the updated memory.
Future<Memory?> showAudienceSheet(BuildContext context, WidgetRef ref,
    {required MyFamily family, required List<Person> people, required Memory memory}) {
  return showModalBottomSheet<Memory>(
    context: context,
    isScrollControlled: true,
    builder: (sheet) => _AudienceSheet(family: family, people: people, memory: memory),
  );
}

class _AudienceSheet extends ConsumerStatefulWidget {
  const _AudienceSheet({required this.family, required this.people, required this.memory});

  final MyFamily family;
  final List<Person> people;
  final Memory memory;

  @override
  ConsumerState<_AudienceSheet> createState() => _AudienceSheetState();
}

class _AudienceSheetState extends ConsumerState<_AudienceSheet> {
  late AudienceChoice _choice = AudienceChoice.of(
    audience: widget.memory.audience,
    anchorPersonId: widget.memory.audienceAnchorId,
    viewerPersonIds: widget.memory.viewerPersonIds,
  );
  bool _saving = false;

  Future<void> _save() async {
    final l = context.l10n;
    final problem = _choice.problem(myPersonId: widget.family.myPersonId);
    if (problem != null) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text(problem == AudienceProblem.noViewers ? l.chooseViewers : l.claimProfileFirst)));
      return;
    }
    setState(() => _saving = true);
    try {
      final updated = await ref
          .read(apiProvider)
          .setMemoryAudience(widget.family.id, widget.memory.id, _choice.toJson());
      if (mounted) Navigator.of(context).pop(updated);
    } catch (e) {
      if (mounted) {
        setState(() => _saving = false);
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$e')));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(16, 16, 16, 16 + MediaQuery.viewInsetsOf(context).bottom),
        child: SingleChildScrollView(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
            Text(widget.memory.title, style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 12),
            AudiencePicker(
              family: widget.family,
              people: widget.people,
              value: _choice,
              onChanged: (c) => setState(() => _choice = c),
            ),
            const SizedBox(height: 16),
            Align(
              alignment: AlignmentDirectional.centerEnd,
              child: FilledButton(
                onPressed: _saving ? null : _save,
                child: _saving
                    ? const SizedBox.square(dimension: 18, child: CircularProgressIndicator(strokeWidth: 2))
                    : Text(context.l10n.save),
              ),
            ),
          ]),
        ),
      ),
    );
  }
}
