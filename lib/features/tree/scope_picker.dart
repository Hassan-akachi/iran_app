import 'package:flutter/material.dart';

import '../../core/theme.dart';
import '../../data/models.dart';
import '../../l10n/l10n.dart';
import '../book/book_plan.dart';
import 'tree_filter.dart';
import 'tree_scope.dart';

/// Pick who is on the tree: whole family, a household, an extended family, the connection
/// between people, or a custom selection. Used by the tree screen and the print sheet.
class ScopePicker extends StatelessWidget {
  const ScopePicker({super.key, required this.graph, required this.value, required this.onChanged, this.me});

  final FamilyGraphData graph;
  final TreeScope value;
  final ValueChanged<TreeScope> onChanged;

  /// The viewer's own person id (households default to it).
  final String? me;

  static String kindLabel(BuildContext context, ScopeKind k) => switch (k) {
        ScopeKind.everyone => context.l10n.scopeEveryone,
        ScopeKind.nuclear => context.l10n.scopeNuclear,
        ScopeKind.extended => context.l10n.scopeExtended,
        ScopeKind.connection => context.l10n.scopeConnection,
        ScopeKind.custom => context.l10n.scopeCustom,
      };

  static String _hint(BuildContext context, ScopeKind k) => switch (k) {
        ScopeKind.everyone => context.l10n.scopeEveryoneHint,
        ScopeKind.nuclear => context.l10n.scopeNuclearHint,
        ScopeKind.extended => context.l10n.scopeExtendedHint,
        ScopeKind.connection => context.l10n.scopeConnectionHint,
        ScopeKind.custom => context.l10n.scopeCustomHint,
      };

  /// A short description for the banner over the tree, e.g. "Mama Iyabode’s household".
  static String describe(BuildContext context, FamilyGraphData g, TreeScope s, {String? me}) {
    String name(String? id) => id == null ? '?' : (g.byId[id]?.displayName ?? '?');
    return switch (s.kind) {
      ScopeKind.everyone => context.l10n.scopeEveryone,
      ScopeKind.nuclear => context.l10n.scopeHouseholdOf(name(s.anchor ?? me)),
      ScopeKind.extended => context.l10n.scopeExtendedOf(name(s.anchor ?? me)),
      ScopeKind.connection => context.l10n.scopeConnectionOf(s.people.map(name).join(' · ')),
      ScopeKind.custom => context.l10n.scopeCustom,
    };
  }

  @override
  Widget build(BuildContext context) {
    final problem = value.problem(me: me);
    final count = value.peopleIn(graph, me: me)?.length ?? graph.people.length;
    final byName = [...graph.people]..sort((a, b) => a.displayName.compareTo(b.displayName));

    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, mainAxisSize: MainAxisSize.min, children: [
      Wrap(spacing: 8, runSpacing: 8, children: [
        for (final k in ScopeKind.values)
          ChoiceChip(
            label: Text(kindLabel(context, k)),
            selected: value.kind == k,
            onSelected: (_) => onChanged(value.copyWith(kind: k)),
          ),
      ]),
      const SizedBox(height: 8),
      Text(_hint(context, value.kind), style: const TextStyle(color: IranColors.muted, fontSize: 13)),
      if (value.kind == ScopeKind.nuclear || value.kind == ScopeKind.extended) ...[
        const SizedBox(height: 12),
        DropdownButtonFormField<String?>(
          initialValue: value.anchor,
          isExpanded: true,
          decoration: InputDecoration(labelText: context.l10n.whoseHousehold),
          items: [
            if (me != null && graph.byId[me] != null)
              DropdownMenuItem(value: null, child: Text(context.l10n.meName(graph.byId[me]!.displayName))),
            for (final p in byName)
              if (p.id != me) DropdownMenuItem(value: p.id, child: Text(p.displayName, overflow: TextOverflow.ellipsis)),
          ],
          onChanged: (id) => onChanged(value.copyWith(anchor: () => id)),
        ),
      ],
      if (value.kind == ScopeKind.custom) ...[
        const SizedBox(height: 14),
        Text(context.l10n.scopeGenerations, style: const TextStyle(fontWeight: FontWeight.w600)),
        const SizedBox(height: 6),
        Wrap(spacing: 6, runSpacing: 6, children: [
          for (final n in _generations(graph))
            FilterChip(
              label: Text(context.l10n.scopeGenerationN(n)),
              selected: value.generations.contains(n),
              onSelected: (on) => onChanged(value.copyWith(
                  generations: on ? {...value.generations, n} : ({...value.generations}..remove(n)))),
            ),
        ]),
        const SizedBox(height: 12),
        DropdownButtonFormField<String?>(
          initialValue: value.branchOf,
          isExpanded: true,
          decoration: InputDecoration(labelText: context.l10n.scopeBranch, helperText: context.l10n.scopeBranchHint),
          items: [
            DropdownMenuItem(value: null, child: Text(context.l10n.scopeNoBranch)),
            for (final p in byName) DropdownMenuItem(value: p.id, child: Text(p.displayName, overflow: TextOverflow.ellipsis)),
          ],
          onChanged: (id) => onChanged(value.copyWith(branchOf: () => id)),
        ),
      ],
      if (value.kind == ScopeKind.connection || value.kind == ScopeKind.custom) ...[
        const SizedBox(height: 14),
        Text(context.l10n.scopePeople, style: const TextStyle(fontWeight: FontWeight.w600)),
        const SizedBox(height: 6),
        PeoplePicker(
          people: byName,
          selected: value.people,
          onChanged: (ids) => onChanged(value.copyWith(people: ids)),
        ),
      ],
      const SizedBox(height: 12),
      Text(
        switch (problem) {
          ScopeProblem.noAnchor => context.l10n.claimProfileFirst,
          ScopeProblem.pickTwo => context.l10n.scopePickTwo,
          ScopeProblem.pickSomething => context.l10n.scopePickSomething,
          null => context.l10n.scopeShowing(count),
        },
        style: TextStyle(
          fontWeight: FontWeight.w600,
          color: problem == null ? Theme.of(context).colorScheme.primary : Theme.of(context).colorScheme.error,
        ),
      ),
    ]);
  }

  static List<int> _generations(FamilyGraphData g) {
    final set = BookPlan.generations(g).values.toSet().toList()..sort();
    return set;
  }
}

/// Chips for choosing people, with a search box (a family can have hundreds of people).
class PeoplePicker extends StatefulWidget {
  const PeoplePicker({super.key, required this.people, required this.selected, required this.onChanged});

  final List<Person> people;
  final Set<String> selected;
  final ValueChanged<Set<String>> onChanged;

  @override
  State<PeoplePicker> createState() => _PeoplePickerState();
}

class _PeoplePickerState extends State<PeoplePicker> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final tokens = TreeFilter.normalize(_query).split(' ').where((t) => t.isNotEmpty).toList();
    final chosen = widget.people.where((p) => widget.selected.contains(p.id)).toList();
    final others = widget.people
        .where((p) => !widget.selected.contains(p.id))
        .where((p) => tokens.every(TreeFilter.searchText(p).contains))
        .take(tokens.isEmpty ? 24 : 60)
        .toList();
    void toggle(String id, bool on) =>
        widget.onChanged(on ? {...widget.selected, id} : ({...widget.selected}..remove(id)));

    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, mainAxisSize: MainAxisSize.min, children: [
      if (chosen.isNotEmpty) ...[
        Wrap(spacing: 6, runSpacing: 6, children: [
          for (final p in chosen) InputChip(label: Text(p.displayName), onDeleted: () => toggle(p.id, false)),
        ]),
        const SizedBox(height: 8),
      ],
      TextField(
        decoration: InputDecoration(
          isDense: true,
          prefixIcon: const Icon(Icons.search, size: 20),
          hintText: context.l10n.scopeSearchPeople,
        ),
        onChanged: (q) => setState(() => _query = q),
      ),
      const SizedBox(height: 8),
      Wrap(spacing: 6, runSpacing: 6, children: [
        for (final p in others) FilterChip(label: Text(p.displayName), selected: false, onSelected: (on) => toggle(p.id, on)),
      ]),
    ]);
  }
}

/// A bottom sheet with the picker and a Show button; returns the chosen scope.
Future<TreeScope?> showScopeSheet(BuildContext context,
    {required FamilyGraphData graph, required TreeScope initial, String? me}) {
  return showModalBottomSheet<TreeScope>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    builder: (_) => _ScopeSheet(graph: graph, initial: initial, me: me),
  );
}

class _ScopeSheet extends StatefulWidget {
  const _ScopeSheet({required this.graph, required this.initial, this.me});

  final FamilyGraphData graph;
  final TreeScope initial;
  final String? me;

  @override
  State<_ScopeSheet> createState() => _ScopeSheetState();
}

class _ScopeSheetState extends State<_ScopeSheet> {
  late TreeScope _scope = widget.initial;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * 0.85),
        child: SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(20, 0, 20, 16 + MediaQuery.viewInsetsOf(context).bottom),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Text(context.l10n.scopeTitle, style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 12),
            ScopePicker(graph: widget.graph, value: _scope, me: widget.me, onChanged: (s) => setState(() => _scope = s)),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: _scope.problem(me: widget.me) == null ? () => Navigator.of(context).pop(_scope) : null,
              style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(48)),
              child: Text(context.l10n.scopeShow),
            ),
          ]),
        ),
      ),
    );
  }
}
