import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../core/theme.dart';
import '../../data/models.dart';
import '../../data/providers.dart';
import 'family_home_screen.dart';
import '../../l10n/l10n.dart';

/// "Coming up" across all your families (birthdays, anniversaries, remembrance days, events) plus
/// a short getting-started checklist. A sidebar on wide screens, a compact card on phones.
class HomeDashboard extends ConsumerWidget {
  const HomeDashboard({super.key, required this.families, this.compact = false});

  final List<MyFamily> families;

  /// Phones: only the next three items, no checklist once everything is done.
  final bool compact;

  static const _window = Duration(days: 30);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final today = DateUtils.dateOnly(DateTime.now());
    final items = <({CalendarItem item, MyFamily family})>[];
    var loading = false;
    for (final f in families) {
      final cal = ref.watch(calendarProvider(f.id));
      if (cal.isLoading && !cal.hasValue) loading = true;
      for (final i in cal.valueOrNull ?? const <CalendarItem>[]) {
        final d = DateUtils.dateOnly(i.date);
        if (!d.isBefore(today) && d.isBefore(today.add(_window))) items.add((item: i, family: f));
      }
    }
    items.sort((a, b) => a.item.date.compareTo(b.item.date));
    final shown = items.take(compact ? 3 : 8).toList();

    final steps = [
      (context.l10n.stepJoinOrStart, families.isNotEmpty),
      (context.l10n.stepClaim, families.any((f) => f.myPersonId != null)),
      (context.l10n.stepWords, (ref.watch(kinshipLanguageProvider).valueOrNull ?? 'EN') != 'EN'),
    ];
    final allDone = steps.every((s) => s.$2);

    if (compact && shown.isEmpty && allDone) return const SizedBox.shrink();

    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, mainAxisSize: MainAxisSize.min, children: [
      Card(
        margin: EdgeInsets.only(bottom: compact ? 16 : 12),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Row(children: [
              Icon(Icons.event_note_outlined, size: 20, color: Theme.of(context).colorScheme.primary),
              const SizedBox(width: 8),
              Text(context.l10n.comingUp, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
              const Spacer(),
              Text(context.l10n.next30, style: const TextStyle(color: IranColors.muted, fontSize: 12)),
            ]),
            const SizedBox(height: 6),
            if (shown.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 12),
                child: Text(
                  loading ? context.l10n.loading : context.l10n.nothingSoon,
                  style: const TextStyle(color: IranColors.muted),
                ),
              ),
            for (final e in shown)
              ListTile(
                contentPadding: EdgeInsets.zero,
                dense: true,
                leading: CircleAvatar(
                  radius: 18,
                  backgroundColor: Theme.of(context).colorScheme.primaryContainer.withValues(alpha: 0.6),
                  child: Icon(_icon(e.item.kind), size: 18, color: Theme.of(context).colorScheme.onPrimaryContainer),
                ),
                title: Text(e.item.title, maxLines: 1, overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontWeight: FontWeight.w600)),
                subtitle: Text(
                  [_when(context, DateUtils.dateOnly(e.item.date), today), if (families.length > 1) e.family.name]
                      .join(' · '),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                // Straight to that family's calendar, where the item is.
                onTap: () => Navigator.of(context).push(MaterialPageRoute(
                    builder: (_) => FamilyHomeScreen(family: e.family, initialTab: FamilyHomeScreen.calendarTab))),
              ),
            if (items.length > shown.length)
              Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Text('+${items.length - shown.length} more in your family calendars',
                    style: const TextStyle(color: IranColors.muted, fontSize: 12)),
              ),
          ]),
        ),
      ),
      if (!allDone)
        Card(
          margin: EdgeInsets.only(bottom: compact ? 16 : 12),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 10),
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              Row(children: [
                Text(context.l10n.gettingStarted, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
                const Spacer(),
                Text(context.l10n.xOfY(steps.where((s) => s.$2).length, steps.length),
                    style: const TextStyle(color: IranColors.ochreText, fontWeight: FontWeight.w700, fontSize: 12)),
              ]),
              const SizedBox(height: 8),
              ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: LinearProgressIndicator(
                  value: steps.where((s) => s.$2).length / steps.length,
                  minHeight: 6,
                  color: IranColors.ochre,
                  backgroundColor: IranColors.muted.withValues(alpha: 0.2),
                ),
              ),
              const SizedBox(height: 8),
              for (final (label, done) in steps)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Row(children: [
                    Icon(done ? Icons.check_circle : Icons.radio_button_unchecked,
                        size: 20, color: done ? const Color(0xFF3E8E5E) : IranColors.muted),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(label,
                          style: TextStyle(
                              decoration: done ? TextDecoration.lineThrough : null,
                              color: done ? IranColors.muted : null)),
                    ),
                  ]),
                ),
              const SizedBox(height: 4),
              Text(context.l10n.gettingStartedHint,
                  style: const TextStyle(color: IranColors.muted, fontSize: 12)),
            ]),
          ),
        ),
    ]);
  }

  static IconData _icon(String kind) => switch (kind) {
        'BIRTHDAY' => Icons.cake_outlined,
        'ANNIVERSARY' => Icons.favorite_border,
        'REMEMBRANCE' => Icons.local_florist_outlined,
        _ => Icons.event_outlined,
      };

  static String _when(BuildContext context, DateTime d, DateTime today) {
    final days = d.difference(today).inDays;
    if (days == 0) return context.l10n.today;
    if (days == 1) return context.l10n.tomorrow;
    if (days < 7) return context.l10n.inDays(days);
    return DateFormat.MMMd(context.l10n.localeName).format(d);
  }
}
