import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme.dart';
import '../../data/community_models.dart';
import '../../data/models.dart';
import '../../data/providers.dart';
import 'dues_rules.dart';
import '../../l10n/l10n.dart';

/// Start or edit dues (treasurers only): what for, how much each, by when, and who pays.
class DuesFormScreen extends ConsumerStatefulWidget {
  const DuesFormScreen({super.key, required this.family, this.existing});

  final MyFamily family;
  final Dues? existing;

  @override
  ConsumerState<DuesFormScreen> createState() => _DuesFormScreenState();
}

class _DuesFormScreenState extends ConsumerState<DuesFormScreen> {
  final _form = GlobalKey<FormState>();
  late final _title = TextEditingController(text: widget.existing?.title);
  late final _description = TextEditingController(text: widget.existing?.description);
  late final _amount =
      TextEditingController(text: widget.existing == null ? '' : editableAmount(widget.existing!.amountMinor));
  late String _currency = widget.existing?.currency ?? 'NGN';
  late DateTime? _due = widget.existing?.dueDate;
  late bool _public = (widget.existing?.visibility ?? 'FAMILY') == 'FAMILY';
  Set<String>? _payers;
  bool _saving = false;

  @override
  void dispose() {
    _title.dispose();
    _description.dispose();
    _amount.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate() || _payers == null) return;
    if (_payers!.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(context.l10n.choosePayer)));
      return;
    }
    setState(() => _saving = true);
    try {
      await ref.read(apiProvider).saveDues(widget.family.id, {
        'title': _title.text.trim(),
        'description': _description.text.trim().isEmpty ? null : _description.text.trim(),
        'amountMinor': parseMoney(_amount.text),
        'currency': _currency,
        'dueDate': _due?.toIso8601String().substring(0, 10),
        'visibility': _public ? 'FAMILY' : 'ADMINS',
        'payerIds': _payers!.toList(),
        'version': widget.existing?.version,
      }, duesId: widget.existing?.id);
      if (mounted) Navigator.of(context).pop();
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$e')));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final graph = ref.watch(graphProvider(widget.family.id));
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.existing == null ? context.l10n.newDues : context.l10n.editDues),
        actions: [
          TextButton(onPressed: _saving ? null : _save, child: Text(context.l10n.save)),
        ],
      ),
      body: graph.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('$e')),
        data: (g) {
          final people = [...g.people]..sort((a, b) => a.displayName.compareTo(b.displayName));
          _payers ??= widget.existing != null
              ? {for (final p in widget.existing!.payers) p.personId}
              : defaultPayers(people).toSet();
          return Form(
            key: _form,
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 640),
                child: ListView(padding: const EdgeInsets.all(16), children: [
                  TextFormField(
                    controller: _title,
                    maxLength: 120,
                    textCapitalization: TextCapitalization.sentences,
                    decoration: InputDecoration(labelText: context.l10n.whatFor, hintText: context.l10n.whatForHint, border: const OutlineInputBorder()),
                    validator: (v) => (v == null || v.trim().isEmpty) ? context.l10n.giveName : null,
                  ),
                  const SizedBox(height: 8),
                  TextFormField(
                    controller: _description,
                    maxLines: 3,
                    maxLength: 1000,
                    decoration: InputDecoration(
                        labelText: context.l10n.detailsOptional, hintText: context.l10n.detailsHint, border: const OutlineInputBorder()),
                  ),
                  const SizedBox(height: 8),
                  Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Expanded(
                      child: TextFormField(
                        controller: _amount,
                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                        decoration: InputDecoration(labelText: context.l10n.amountEachLabel, hintText: '20,000', border: const OutlineInputBorder()),
                        validator: (v) => parseMoney(v ?? '') == null ? context.l10n.amountShortError : null,
                      ),
                    ),
                    const SizedBox(width: 12),
                    DropdownButton<String>(
                      value: _currency,
                      items: [
                        for (final c in ['NGN', 'GBP', 'USD', 'EUR', 'CAD', 'GHS']) DropdownMenuItem(value: c, child: Text(c)),
                      ],
                      onChanged: (c) => setState(() => _currency = c ?? _currency),
                    ),
                  ]),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.event_outlined),
                    title: Text(_due == null ? context.l10n.noDueDate : context.l10n.dueDate(duesDate(_due!))),
                    trailing: _due == null ? null : IconButton(icon: const Icon(Icons.clear), onPressed: () => setState(() => _due = null)),
                    onTap: () async {
                      final now = DateTime.now();
                      final d = await showDatePicker(
                        context: context,
                        initialDate: _due ?? now.add(const Duration(days: 30)),
                        firstDate: DateTime(now.year - 1),
                        lastDate: DateTime(now.year + 5),
                      );
                      if (d != null) setState(() => _due = d);
                    },
                  ),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(context.l10n.everyoneSees),
                    subtitle: Text(context.l10n.everyoneSeesOff),
                    value: _public,
                    onChanged: (v) => setState(() => _public = v),
                  ),
                  const Divider(),
                  Row(children: [
                    Expanded(
                      child: Text(context.l10n.whoPays(_payers!.length), style: const TextStyle(fontWeight: FontWeight.w600)),
                    ),
                    TextButton(
                      onPressed: () => setState(() => _payers = defaultPayers(people).toSet()),
                      child: Text(context.l10n.livingAdults),
                    ),
                    TextButton(onPressed: () => setState(() => _payers = {}), child: Text(context.l10n.none)),
                  ]),
                  for (final p in people)
                    CheckboxListTile(
                      dense: true,
                      contentPadding: EdgeInsets.zero,
                      value: _payers!.contains(p.id),
                      title: Text(p.displayName),
                      subtitle: p.living ? null : Text(context.l10n.deceasedOne, style: const TextStyle(color: IranColors.muted)),
                      onChanged: (v) => setState(() => v == true ? _payers!.add(p.id) : _payers!.remove(p.id)),
                    ),
                  const SizedBox(height: 16),
                  FilledButton(onPressed: _saving ? null : _save, child: Text(widget.existing == null ? context.l10n.startCollecting : context.l10n.save)),
                  const SizedBox(height: 8),
                  Text(
                    context.l10n.duesNoMoney,
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: IranColors.muted, fontSize: 12),
                  ),
                ]),
              ),
            ),
          );
        },
      ),
    );
  }
}
