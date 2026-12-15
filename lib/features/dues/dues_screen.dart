import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme.dart';
import '../../data/community_models.dart';
import '../../data/models.dart';
import '../../data/providers.dart';
import 'dues_detail_screen.dart';
import 'dues_form_screen.dart';
import 'dues_rules.dart';
import '../../l10n/l10n.dart';

/// The family's dues and levies: what's being collected, how far along, and your own status.
class DuesScreen extends ConsumerWidget {
  const DuesScreen({super.key, required this.family});

  final MyFamily family;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final list = ref.watch(duesListProvider(family.id));
    final treasurer = isTreasurer(family);
    return Scaffold(
      appBar: AppBar(title: Text(context.l10n.familyDues)),
      floatingActionButton: treasurer
          ? FloatingActionButton.extended(
              onPressed: () async {
                await Navigator.of(context).push(MaterialPageRoute(builder: (_) => DuesFormScreen(family: family)));
                ref.invalidate(duesListProvider(family.id));
              },
              icon: const Icon(Icons.add),
              label: Text(context.l10n.newDues),
            )
          : null,
      body: RefreshIndicator(
        onRefresh: () async => ref.invalidate(duesListProvider(family.id)),
        child: list.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => ListView(children: [Padding(padding: const EdgeInsets.all(24), child: Text('$e'))]),
          data: (items) => items.isEmpty
              ? ListView(padding: const EdgeInsets.all(32), children: [
                  const Icon(Icons.savings_outlined, size: 56, color: IranColors.muted),
                  const SizedBox(height: 12),
                  Text(
                    treasurer
                        ? context.l10n.duesEmptyAdmin
                        : context.l10n.duesEmptyMember,
                    textAlign: TextAlign.center,
                  ),
                ])
              : Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 720),
                    child: ListView.separated(
                      padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
                      itemCount: items.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 12),
                      itemBuilder: (_, i) => DuesCard(
                        dues: items[i],
                        onTap: () async {
                          await Navigator.of(context).push(MaterialPageRoute(
                            builder: (_) => DuesDetailScreen(family: family, duesId: items[i].id, title: items[i].title),
                          ));
                          ref.invalidate(duesListProvider(family.id));
                        },
                      ),
                    ),
                  ),
                ),
        ),
      ),
    );
  }
}

class DuesCard extends StatelessWidget {
  const DuesCard({super.key, required this.dues, this.onTap});

  final Dues dues;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final d = dues;
    final scheme = Theme.of(context).colorScheme;
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Expanded(child: Text(d.title, style: Theme.of(context).textTheme.titleMedium)),
              if (d.closed) _Pill(context.l10n.closed, IranColors.muted),
              if (d.myStatus != null && !d.closed) StatusPill(d.myStatus!, mine: true),
            ]),
            const SizedBox(height: 4),
            Text(
              [
                context.l10n.amountEach(formatMoney(d.amountMinor, d.currency)),
                if (d.dueDate != null) context.l10n.dueOn(duesDate(d.dueDate!)),
              ].join(' · '),
              style: TextStyle(color: d.overdue ? scheme.error : IranColors.muted),
            ),
            const SizedBox(height: 12),
            ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: LinearProgressIndicator(
                value: d.percent / 100,
                minHeight: 8,
                backgroundColor: IranColors.ochre.withValues(alpha: 0.15),
                color: IranColors.ochre,
              ),
            ),
            const SizedBox(height: 8),
            Text(context.l10n.collectedOf(formatMoney(d.collectedMinor, d.currency), formatMoney(d.expectedMinor, d.currency), d.paidCount, d.payerCount)),
          ]),
        ),
      ),
    );
  }
}

class StatusPill extends StatelessWidget {
  const StatusPill(this.status, {super.key, this.mine = false});

  final PayStatus status;
  final bool mine;

  @override
  Widget build(BuildContext context) {
    final (label, colour) = switch (status) {
      PayStatus.paid => (mine ? context.l10n.youPaid : context.l10n.paidStatus, const Color(0xFF2E7D4F)),
      PayStatus.part => (mine ? context.l10n.youPartPaid : context.l10n.partPaid, IranColors.ochreText),
      PayStatus.unpaid => (mine ? context.l10n.youOwe : context.l10n.notPaid, Theme.of(context).colorScheme.error),
    };
    return _Pill(label, colour);
  }
}

class _Pill extends StatelessWidget {
  const _Pill(this.text, this.colour);
  final String text;
  final Color colour;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
        decoration: BoxDecoration(color: colour.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(20)),
        child: Text(text, style: TextStyle(color: colour, fontSize: 12, fontWeight: FontWeight.w600)),
      );
}
