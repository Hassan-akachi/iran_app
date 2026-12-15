import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme.dart';
import '../../data/community_models.dart';
import '../../data/models.dart';
import '../../data/providers.dart';
import 'dues_form_screen.dart';
import 'dues_rules.dart';
import 'dues_screen.dart';
import '../../l10n/l10n.dart';

class DuesDetailScreen extends ConsumerStatefulWidget {
  const DuesDetailScreen({super.key, required this.family, required this.duesId, required this.title});

  final MyFamily family;
  final String duesId;
  final String title;

  @override
  ConsumerState<DuesDetailScreen> createState() => _DuesDetailScreenState();
}

class _DuesDetailScreenState extends ConsumerState<DuesDetailScreen> {
  bool _busy = false;

  ({String familyId, String duesId}) get _key => (familyId: widget.family.id, duesId: widget.duesId);

  Future<void> _run(Future<void> Function() action) async {
    setState(() => _busy = true);
    try {
      await action();
      ref.invalidate(duesDetailProvider(_key));
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$e')));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _menu(String action, Dues d) async {
    final api = ref.read(apiProvider);
    switch (action) {
      case 'edit':
        await Navigator.of(context).push(MaterialPageRoute(builder: (_) => DuesFormScreen(family: widget.family, existing: d)));
        ref.invalidate(duesDetailProvider(_key));
      case 'close':
        await _run(() => api.closeDues(widget.family.id, d.id, !d.closed));
      case 'delete':
        final ok = await showDialog<bool>(
          context: context,
          builder: (c) => AlertDialog(
            title: Text(c.l10n.deleteDuesQ),
            content: Text(c.l10n.deleteDuesBody),
            actions: [
              TextButton(onPressed: () => Navigator.pop(c, false), child: Text(c.l10n.cancel)),
              FilledButton(onPressed: () => Navigator.pop(c, true), child: Text(c.l10n.delete)),
            ],
          ),
        );
        if (ok == true) {
          await _run(() => api.deleteDues(widget.family.id, d.id));
          if (mounted) Navigator.of(context).pop();
        }
    }
  }

  Future<void> _record(Dues d, DuesPayer p) async {
    // Pre-filled with what they still owe (or the full amount for a second payment).
    final amount = TextEditingController(text: editableAmount(p.outstandingMinor > 0 ? p.outstandingMinor : d.amountMinor));
    final note = TextEditingController();
    var method = 'TRANSFER';
    var date = DateTime.now();
    String? error;
    final saved = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (sheet) => StatefulBuilder(
        builder: (sheet, set) => Padding(
          padding: EdgeInsets.fromLTRB(20, 0, 20, 20 + MediaQuery.viewInsetsOf(sheet).bottom),
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Text(sheet.l10n.paymentFrom(p.name), style: Theme.of(sheet).textTheme.titleLarge),
            const SizedBox(height: 16),
            TextField(
              controller: amount,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration: InputDecoration(
                labelText: sheet.l10n.amountIn(d.currency),
                border: const OutlineInputBorder(),
                errorText: error,
              ),
            ),
            const SizedBox(height: 12),
            SegmentedButton<String>(
              showSelectedIcon: false,
              segments: [
                ButtonSegment(value: 'TRANSFER', label: Text(sheet.l10n.transfer)),
                ButtonSegment(value: 'CASH', label: Text(sheet.l10n.cash)),
                ButtonSegment(value: 'POS', label: Text(sheet.l10n.pos)),
                ButtonSegment(value: 'OTHER', label: Text(sheet.l10n.other)),
              ],
              selected: {method},
              onSelectionChanged: (s) => set(() => method = s.first),
            ),
            const SizedBox(height: 8),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.event_outlined),
              title: Text(sheet.l10n.paidOn(duesDate(date))),
              onTap: () async {
                final picked = await showDatePicker(
                  context: sheet,
                  initialDate: date,
                  firstDate: DateTime(2000),
                  lastDate: DateTime.now(),
                );
                if (picked != null) set(() => date = picked);
              },
            ),
            TextField(
              controller: note,
              maxLength: 200,
              decoration: InputDecoration(labelText: sheet.l10n.noteOptional, hintText: sheet.l10n.noteHint, border: const OutlineInputBorder()),
            ),
            const SizedBox(height: 8),
            FilledButton(
              onPressed: () {
                if (parseMoney(amount.text) == null) {
                  set(() => error = sheet.l10n.amountError);
                  return;
                }
                Navigator.pop(sheet, true);
              },
              child: Text(sheet.l10n.recordPayment),
            ),
          ]),
        ),
      ),
    );
    final minor = parseMoney(amount.text);
    final noteText = note.text.trim();
    amount.dispose();
    note.dispose();
    if (saved != true || minor == null) return;
    await _run(() => ref.read(apiProvider).addPayment(widget.family.id, d.id,
        personId: p.personId, amountMinor: minor, paidOn: date, method: method, note: noteText.isEmpty ? null : noteText));
  }

  @override
  Widget build(BuildContext context) {
    final async = ref.watch(duesDetailProvider(_key));
    final d = async.valueOrNull;
    return Scaffold(
      appBar: AppBar(
        title: Text(d?.title ?? widget.title),
        actions: [
          if (d != null && d.canManage)
            PopupMenuButton<String>(
              onSelected: (a) => _menu(a, d),
              itemBuilder: (_) => [
                PopupMenuItem(value: 'edit', child: Text(context.l10n.edit)),
                PopupMenuItem(value: 'close', child: Text(d.closed ? context.l10n.reopen : context.l10n.closeDues)),
                PopupMenuItem(value: 'delete', child: Text(context.l10n.delete)),
              ],
            ),
        ],
      ),
      body: async.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Padding(padding: const EdgeInsets.all(24), child: Text('$e'))),
        data: (d) => Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: ListView(padding: const EdgeInsets.all(16), children: [
              if (_busy) const LinearProgressIndicator(),
              DuesCard(dues: d),
              if (d.description != null)
                Padding(padding: const EdgeInsets.fromLTRB(4, 12, 4, 0), child: Text(d.description!)),
              if (!d.canManage && d.visibility == 'ADMINS')
                Padding(
                  padding: const EdgeInsets.fromLTRB(4, 12, 4, 0),
                  child: Text(context.l10n.adminsOnlySee,
                      style: const TextStyle(color: IranColors.muted)),
                ),
              const SizedBox(height: 16),
              for (final p in d.payers)
                Card(
                  child: ExpansionTile(
                    title: Text(p.me ? context.l10n.youSuffix(p.name) : p.name),
                    subtitle: Text(p.status == PayStatus.paid
                        ? context.l10n.paidAmount(formatMoney(p.paidMinor, d.currency))
                        : context.l10n.paidToGo(formatMoney(p.paidMinor, d.currency), formatMoney(p.outstandingMinor, d.currency))),
                    trailing: StatusPill(p.status),
                    children: [
                      for (final pay in p.payments)
                        ListTile(
                          dense: true,
                          title: Text('${formatMoney(pay.amountMinor, d.currency)} · ${pay.method.toLowerCase()}'),
                          subtitle: Text([
                            duesDate(pay.paidOn),
                            if (pay.note != null) pay.note!,
                            if (pay.recordedBy != null) context.l10n.recordedBy(pay.recordedBy!),
                          ].join(' · ')),
                          trailing: d.canManage
                              ? IconButton(
                                  tooltip: context.l10n.deletePayment,
                                  icon: const Icon(Icons.delete_outline),
                                  onPressed: _busy
                                      ? null
                                      : () => _run(() => ref.read(apiProvider).deletePayment(widget.family.id, d.id, pay.id)),
                                )
                              : null,
                        ),
                      if (p.payments.isEmpty)
                        ListTile(dense: true, title: Text(context.l10n.noPaymentsYet, style: const TextStyle(color: IranColors.muted))),
                      if (d.canManage && !d.closed)
                        Padding(
                          padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                          child: Align(
                            alignment: AlignmentDirectional.centerStart,
                            child: FilledButton.tonalIcon(
                              onPressed: _busy ? null : () => _record(d, p),
                              icon: const Icon(Icons.add),
                              label: Text(context.l10n.recordPayment),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
            ]),
          ),
        ),
      ),
    );
  }
}
