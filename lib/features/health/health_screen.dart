import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme.dart';
import '../../data/models.dart';
import '../../data/providers.dart';
import '../legal/legal_screens.dart';
import 'health_record_sheet.dart';

/// One person's health history: genotype and blood group, "runs in the family" patterns,
/// children's genotype odds with each spouse, and every record the viewer is allowed to see.
class HealthScreen extends ConsumerWidget {
  const HealthScreen({super.key, required this.family, required this.person});

  final MyFamily family;
  final Person person;

  PersonMemoriesKey get _key => (familyId: family.id, personId: person.id);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(healthProvider(_key));
    final summary = async.valueOrNull;

    Future<void> edit({HealthCategory? category, HealthRecord? record}) async {
      // Health data is sensitive: explicit consent first (once; withdrawable in Settings).
      if (!await ensureHealthConsent(context, ref)) return;
      if (!context.mounted) return;
      final changed = await showHealthRecordSheet(
        context,
        family: family,
        person: person,
        category: category,
        record: record,
        taken: {
          if (summary?.single(HealthCategory.genotype) != null) HealthCategory.genotype,
          if (summary?.single(HealthCategory.bloodGroup) != null) HealthCategory.bloodGroup,
        },
      );
      if (changed == true) ref.invalidate(healthProvider(_key));
    }

    return Scaffold(
      appBar: AppBar(title: Text('Health · ${person.displayName}')),
      floatingActionButton: summary?.canAdd == true
          ? FloatingActionButton.extended(
              onPressed: () => edit(),
              icon: const Icon(Icons.add),
              label: const Text('Add'),
            )
          : null,
      body: async.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              Text('$e', textAlign: TextAlign.center),
              const SizedBox(height: 12),
              OutlinedButton(onPressed: () => ref.invalidate(healthProvider(_key)), child: const Text('Try again')),
            ]),
          ),
        ),
        data: (h) => RefreshIndicator(
          onRefresh: () async => ref.invalidate(healthProvider(_key)),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 720),
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 100),
                children: [
                  _PrivacyNote(summary: h, person: person),
                  const SizedBox(height: 12),
                  _KeyValues(
                    summary: h,
                    onTap: (c) {
                      final existing = h.single(c);
                      if (existing != null && existing.canEdit) {
                        edit(record: existing);
                      } else if (existing == null && h.canAdd) {
                        edit(category: c);
                      }
                    },
                  ),
                  for (final c in h.couples) ...[const SizedBox(height: 12), _CoupleCard(me: h, couple: c)],
                  if (h.patterns.isNotEmpty) ...[
                    const SizedBox(height: 20),
                    const _Title('Runs in the family', Icons.account_tree_outlined),
                    const SizedBox(height: 4),
                    const Text('From blood relatives’ records you can see, up to first cousins.',
                        style: TextStyle(color: IranColors.muted, fontSize: 13)),
                    const SizedBox(height: 8),
                    for (final p in h.patterns) _PatternTile(pattern: p),
                  ],
                  const SizedBox(height: 20),
                  ..._records(context, h, (r) => edit(record: r)),
                  const SizedBox(height: 24),
                  const Text(
                    'Ìran keeps family health history so relatives can share it with their doctors. '
                    'It isn’t medical advice.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: IranColors.muted, fontSize: 12),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  List<Widget> _records(BuildContext context, HealthSummary h, void Function(HealthRecord) onEdit) {
    final listed = h.records.where((r) => !r.category.singleValue).toList();
    if (listed.isEmpty) {
      return [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(children: [
              const Icon(Icons.medical_information_outlined, size: 36, color: IranColors.muted),
              const SizedBox(height: 8),
              Text(
                h.canAdd
                    ? 'Nothing here yet. Add conditions, allergies or medication, and choose who sees each one.'
                    : 'Nothing shared with you yet.',
                textAlign: TextAlign.center,
                style: const TextStyle(color: IranColors.muted),
              ),
            ]),
          ),
        ),
      ];
    }
    return [
      for (final c in HealthCategory.values.where((c) => !c.singleValue))
        if (listed.any((r) => r.category == c)) ...[
          _Title(c.plural, _icon(c)),
          const SizedBox(height: 4),
          Card(
            margin: const EdgeInsets.only(bottom: 16),
            child: Column(children: [
              for (final r in listed.where((r) => r.category == c))
                ListTile(
                  title: Row(children: [
                    Flexible(child: Text(r.name, style: const TextStyle(fontWeight: FontWeight.w600))),
                    if (r.hereditary) ...[
                      const SizedBox(width: 6),
                      const Tooltip(
                        message: 'Can run in families',
                        child: Icon(Icons.share_outlined, size: 16, color: IranColors.ochreText),
                      ),
                    ],
                  ]),
                  subtitle: Text([
                    if (r.sinceYear != null) 'Since ${r.sinceYear}',
                    if (r.details != null) r.details!,
                    if (r.createdByName != null && !h.isMe) 'Added by ${r.createdByName}',
                  ].join(' · ')),
                  trailing: _VisibilityIcon(r.visibility),
                  onTap: r.canEdit ? () => onEdit(r) : null,
                ),
            ]),
          ),
        ],
    ];
  }

  static IconData _icon(HealthCategory c) => switch (c) {
        HealthCategory.condition => Icons.monitor_heart_outlined,
        HealthCategory.allergy => Icons.warning_amber_rounded,
        HealthCategory.medication => Icons.medication_outlined,
        HealthCategory.surgery => Icons.healing_outlined,
        HealthCategory.causeOfDeath => Icons.local_florist_outlined,
        HealthCategory.genotype => Icons.biotech_outlined,
        HealthCategory.bloodGroup => Icons.bloodtype_outlined,
        HealthCategory.note => Icons.notes_outlined,
      };
}

class _PrivacyNote extends StatelessWidget {
  const _PrivacyNote({required this.summary, required this.person});

  final HealthSummary summary;
  final Person person;

  @override
  Widget build(BuildContext context) {
    final first = person.preferredName ?? person.firstName;
    final text = summary.isMe
        ? 'This is your health history. You choose who sees each record: only you, close family or the whole family.'
        : summary.claimed
            ? 'You see what $first has shared with you. Only $first can add to their own health history.'
            : summary.canAdd
                ? '$first’s profile isn’t linked to an account, so relatives can record what they know, '
                    'e.g. a late grandparent’s conditions.'
                : 'You see what relatives have shared with you.';
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.primaryContainer.withValues(alpha: 0.35),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Icon(Icons.lock_outline, size: 20, color: Theme.of(context).colorScheme.primary),
        const SizedBox(width: 10),
        Expanded(child: Text(text, style: const TextStyle(height: 1.4))),
      ]),
    );
  }
}

/// Genotype and blood group: two big tiles.
class _KeyValues extends StatelessWidget {
  const _KeyValues({required this.summary, required this.onTap});

  final HealthSummary summary;
  final ValueChanged<HealthCategory> onTap;

  @override
  Widget build(BuildContext context) {
    Widget tile(HealthCategory c, String? value, IconData icon) {
      final record = summary.single(c);
      final tappable = (record != null && record.canEdit) || (record == null && summary.canAdd);
      return Expanded(
        child: Card(
          margin: EdgeInsets.zero,
          child: InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: tappable ? () => onTap(c) : null,
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(children: [
                  Icon(icon, size: 18, color: IranColors.muted),
                  const SizedBox(width: 6),
                  Text(c.label, style: const TextStyle(color: IranColors.muted, fontSize: 13)),
                  const Spacer(),
                  if (record != null) _VisibilityIcon(record.visibility, size: 16),
                ]),
                const SizedBox(height: 8),
                Text(
                  value ?? (summary.canAdd ? 'Add' : 'Unknown'),
                  style: TextStyle(
                    fontSize: value == null ? 16 : 26,
                    fontWeight: FontWeight.w800,
                    color: value == null ? IranColors.muted : null,
                  ),
                ),
              ]),
            ),
          ),
        ),
      );
    }

    return Row(children: [
      tile(HealthCategory.genotype, summary.genotype, Icons.biotech_outlined),
      const SizedBox(width: 12),
      tile(HealthCategory.bloodGroup, summary.bloodGroup, Icons.bloodtype_outlined),
    ]);
  }
}

/// "With Yetunde (AS): children 25% AA · 50% AS · 25% SS", drawn as a segmented bar.
class _CoupleCard extends StatelessWidget {
  const _CoupleCard({required this.me, required this.couple});

  final HealthSummary me;
  final CoupleGenotype couple;

  static Color _colour(String g) => switch (g) {
        'AA' => const Color(0xFF3E8E5E),
        'AS' || 'AC' => IranColors.ochre,
        _ => const Color(0xFFC0392B), // SS, SC, CC
      };

  @override
  Widget build(BuildContext context) {
    final risk = couple.sickleCellPercent > 0;
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('Children with ${couple.spouseName}',
              style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
          const SizedBox(height: 2),
          Text('${me.genotype} + ${couple.spouseGenotype}', style: const TextStyle(color: IranColors.muted)),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: Row(children: [
              for (final e in couple.childOdds.entries)
                Expanded(
                  flex: e.value,
                  child: Container(
                    height: 34,
                    alignment: Alignment.center,
                    color: _colour(e.key),
                    child: Text('${e.key} ${e.value}%',
                        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 12)),
                  ),
                ),
            ]),
          ),
          const SizedBox(height: 10),
          Text(
            risk
                ? 'Each child has a ${couple.sickleCellPercent}% chance of sickle-cell disease. '
                    'A doctor or genetic counsellor can explain what this means for you.'
                : 'No child can have sickle-cell disease with these genotypes.',
            style: TextStyle(
              height: 1.4,
              color: risk ? const Color(0xFFC0392B) : IranColors.muted,
              fontWeight: risk ? FontWeight.w600 : FontWeight.normal,
            ),
          ),
        ]),
      ),
    );
  }
}

class _PatternTile extends StatelessWidget {
  const _PatternTile({required this.pattern});

  final HealthPattern pattern;

  @override
  Widget build(BuildContext context) {
    final n = pattern.relatives.length;
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Expanded(child: Text(pattern.condition, style: const TextStyle(fontWeight: FontWeight.w700))),
            Text('$n ${n == 1 ? 'relative' : 'relatives'}',
                style: const TextStyle(color: IranColors.ochreText, fontWeight: FontWeight.w700, fontSize: 13)),
          ]),
          const SizedBox(height: 8),
          Wrap(spacing: 6, runSpacing: 6, children: [
            for (final r in pattern.relatives)
              Chip(
                visualDensity: VisualDensity.compact,
                label: Text('${_cap(r.relation)} · ${r.name}', style: const TextStyle(fontSize: 12)),
              ),
          ]),
        ]),
      ),
    );
  }

  static String _cap(String s) => s.isEmpty ? s : s[0].toUpperCase() + s.substring(1);
}

class _VisibilityIcon extends StatelessWidget {
  const _VisibilityIcon(this.visibility, {this.size = 20});

  final HealthVisibility visibility;
  final double size;

  @override
  Widget build(BuildContext context) => Tooltip(
        message: '${visibility.label}: ${visibility.explain}',
        child: Icon(
          switch (visibility) {
            HealthVisibility.onlyMe => Icons.lock_outline,
            HealthVisibility.closeFamily => Icons.people_outline,
            HealthVisibility.family => Icons.groups_outlined,
          },
          size: size,
          color: IranColors.muted,
        ),
      );
}

class _Title extends StatelessWidget {
  const _Title(this.text, this.icon);

  final String text;
  final IconData icon;

  @override
  Widget build(BuildContext context) => Row(children: [
        Icon(icon, size: 18, color: Theme.of(context).colorScheme.primary),
        const SizedBox(width: 8),
        Text(text, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
      ]);
}
