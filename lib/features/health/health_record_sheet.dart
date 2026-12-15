import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme.dart';
import '../../data/models.dart';
import '../../data/providers.dart';

/// Add or edit one health record. Returns true when something was saved or deleted.
/// [taken]: single-value categories (genotype, blood group) this person already has.
Future<bool?> showHealthRecordSheet(
  BuildContext context, {
  required MyFamily family,
  required Person person,
  HealthCategory? category,
  HealthRecord? record,
  Set<HealthCategory> taken = const {},
}) =>
    showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => Padding(
        // Lift the sheet above the keyboard.
        padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
        child: _HealthRecordSheet(family: family, person: person, category: category, record: record, taken: taken),
      ),
    );

class _HealthRecordSheet extends ConsumerStatefulWidget {
  const _HealthRecordSheet({
    required this.family,
    required this.person,
    this.category,
    this.record,
    required this.taken,
  });

  final MyFamily family;
  final Person person;
  final HealthCategory? category;
  final HealthRecord? record;
  final Set<HealthCategory> taken;

  @override
  ConsumerState<_HealthRecordSheet> createState() => _HealthRecordSheetState();
}

class _HealthRecordSheetState extends ConsumerState<_HealthRecordSheet> {
  late HealthCategory _category;
  late final _name = TextEditingController(text: widget.record?.name ?? '');
  late final _details = TextEditingController(text: widget.record?.details ?? '');
  late final _year = TextEditingController(text: widget.record?.sinceYear?.toString() ?? '');
  late bool _hereditary = widget.record?.hereditary ?? false;
  late HealthVisibility _visibility;
  bool _busy = false;
  String? _error;

  bool get _editing => widget.record != null;

  @override
  void initState() {
    super.initState();
    final r = widget.record;
    _category = r?.category ??
        widget.category ??
        (widget.person.living ? HealthCategory.condition : HealthCategory.causeOfDeath);
    // Health data is private by default; a late relative's history is usually shared with everyone.
    _visibility = r?.visibility ?? (widget.person.living ? HealthVisibility.closeFamily : HealthVisibility.family);
    if (!_editing && !_choices.contains(_category)) _category = _choices.first;
  }

  @override
  void dispose() {
    _name.dispose();
    _details.dispose();
    _year.dispose();
    super.dispose();
  }

  List<HealthCategory> get _choices => HealthCategory.values
      .where((c) => _editing || !c.singleValue || !widget.taken.contains(c))
      .where((c) => c != HealthCategory.causeOfDeath || !widget.person.living)
      .toList();

  Future<void> _save() async {
    final name = _name.text.trim();
    if (name.isEmpty) {
      setState(() => _error = _category.singleValue ? 'Pick a value' : 'Give it a name');
      return;
    }
    final year = int.tryParse(_year.text.trim());
    if (_year.text.trim().isNotEmpty && (year == null || year < 1800 || year > DateTime.now().year)) {
      setState(() => _error = 'Year should be between 1800 and ${DateTime.now().year}');
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    final body = {
      'category': _category.api,
      'name': name,
      'details': _details.text.trim(),
      'sinceYear': year,
      'hereditary': _hereditary,
      'visibility': _visibility.api,
      if (_editing) 'version': widget.record!.version,
    };
    final api = ref.read(apiProvider);
    try {
      if (_editing) {
        await api.updateHealthRecord(widget.family.id, widget.person.id, widget.record!.id, body);
      } else {
        await api.addHealthRecord(widget.family.id, widget.person.id, body);
      }
      if (mounted) Navigator.of(context).pop(true);
    } catch (e) {
      setState(() {
        _busy = false;
        _error = '$e';
      });
    }
  }

  Future<void> _delete() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (d) => AlertDialog(
        title: Text('Delete “${widget.record!.name}”?'),
        content: const Text('This can’t be undone.'),
        actions: [
          TextButton(onPressed: () => Navigator.of(d).pop(false), child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.of(d).pop(true), child: const Text('Delete')),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    setState(() => _busy = true);
    try {
      await ref.read(apiProvider).deleteHealthRecord(widget.family.id, widget.person.id, widget.record!.id);
      if (mounted) Navigator.of(context).pop(true);
    } catch (e) {
      setState(() {
        _busy = false;
        _error = '$e';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final fixedValues = switch (_category) {
      HealthCategory.genotype => genotypes,
      HealthCategory.bloodGroup => bloodGroups,
      _ => null,
    };
    final hint = switch (_category) {
      HealthCategory.condition => 'e.g. Hypertension, Type 2 diabetes, Asthma',
      HealthCategory.allergy => 'e.g. Penicillin, Groundnuts',
      HealthCategory.medication => 'e.g. Amlodipine 5 mg',
      HealthCategory.surgery => 'e.g. Appendectomy',
      HealthCategory.causeOfDeath => 'e.g. Stroke',
      _ => 'Title',
    };

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Text(
            _editing ? 'Edit ${_category.label.toLowerCase()}' : 'Add to ${widget.person.displayName}’s health',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 16),
          if (!_editing) ...[
            DropdownButtonFormField<HealthCategory>(
              initialValue: _category,
              decoration: const InputDecoration(labelText: 'Type'),
              items: [for (final c in _choices) DropdownMenuItem(value: c, child: Text(c.label))],
              onChanged: (c) => setState(() {
                if (c!.singleValue || _category.singleValue) _name.clear();
                _category = c;
              }),
            ),
            const SizedBox(height: 14),
          ],
          if (fixedValues != null) ...[
            Text(_category.label, style: const TextStyle(fontWeight: FontWeight.w600)),
            const SizedBox(height: 8),
            Wrap(spacing: 8, runSpacing: 8, children: [
              for (final v in fixedValues)
                ChoiceChip(
                  label: Text(v, style: const TextStyle(fontWeight: FontWeight.w700)),
                  selected: _name.text == v,
                  onSelected: (_) => setState(() => _name.text = v),
                ),
            ]),
            if (_category == HealthCategory.genotype)
              const Padding(
                padding: EdgeInsets.only(top: 8),
                child: Text('From a haemoglobin electrophoresis test. With a spouse’s genotype, Ìran shows '
                    'the odds for your children.',
                    style: TextStyle(color: IranColors.muted, fontSize: 12)),
              ),
          ] else ...[
            TextField(
              controller: _name,
              textCapitalization: TextCapitalization.sentences,
              decoration: InputDecoration(labelText: 'Name', hintText: hint),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _details,
              maxLines: 3,
              minLines: 1,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(labelText: 'Details (optional)'),
            ),
            if (_category != HealthCategory.causeOfDeath && _category != HealthCategory.note) ...[
              const SizedBox(height: 12),
              TextField(
                controller: _year,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Since (year, optional)', hintText: 'e.g. 2005'),
              ),
            ],
            if (_category == HealthCategory.condition || _category == HealthCategory.causeOfDeath)
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Can run in families'),
                subtitle: const Text('e.g. hypertension, diabetes, sickle cell, some cancers'),
                value: _hereditary,
                onChanged: (v) => setState(() => _hereditary = v),
              ),
          ],
          const SizedBox(height: 16),
          const Text('Who can see this?', style: TextStyle(fontWeight: FontWeight.w600)),
          const SizedBox(height: 8),
          SegmentedButton<HealthVisibility>(
            showSelectedIcon: false,
            segments: const [
              ButtonSegment(value: HealthVisibility.onlyMe, icon: Icon(Icons.lock_outline), label: Text('Only me')),
              ButtonSegment(value: HealthVisibility.closeFamily, icon: Icon(Icons.people_outline), label: Text('Close')),
              ButtonSegment(value: HealthVisibility.family, icon: Icon(Icons.groups_outlined), label: Text('Family')),
            ],
            selected: {_visibility},
            onSelectionChanged: (s) => setState(() => _visibility = s.first),
          ),
          const SizedBox(height: 6),
          Text(_visibility.explain, style: const TextStyle(color: IranColors.muted, fontSize: 12)),
          if (_error != null) ...[
            const SizedBox(height: 12),
            Text(_error!, style: TextStyle(color: Theme.of(context).colorScheme.error)),
          ],
          const SizedBox(height: 20),
          Row(children: [
            if (_editing)
              TextButton.icon(
                onPressed: _busy ? null : _delete,
                icon: const Icon(Icons.delete_outline),
                label: const Text('Delete'),
                style: TextButton.styleFrom(foregroundColor: Theme.of(context).colorScheme.error),
              ),
            const Spacer(),
            FilledButton(
              onPressed: _busy ? null : _save,
              child: _busy
                  ? const SizedBox.square(dimension: 18, child: CircularProgressIndicator(strokeWidth: 2))
                  : const Text('Save'),
            ),
          ]),
        ]),
      ),
    );
  }
}
