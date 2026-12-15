import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/launch.dart';
import '../../core/theme.dart';
import '../remembrance/remembrance_section.dart';
import '../../data/models.dart';
import '../../data/providers.dart';
import '../health/health_screen.dart';
import '../person/person_page_screen.dart';
import 'person_avatar.dart';
import 'person_form_screen.dart';
import '../../l10n/l10n.dart';
import '../../core/data_saver.dart';

/// The panel that opens when you tap someone: a side panel on wide screens, a bottom sheet on phones.
class PersonDetails extends ConsumerWidget {
  const PersonDetails({
    super.key,
    required this.family,
    required this.graph,
    required this.person,
    required this.onSelect,
    this.onEdit,
    this.onAddRelative,
    this.onThisIsMe,
    this.onInvite,
    this.onClose,
    this.scrollController,
    this.showOpenPage = true,
  });

  /// "Full page & life timeline" link; off on the full page itself.
  final bool showOpenPage;

  final MyFamily family;
  final FamilyGraphData graph;
  final Person person;
  final void Function(String personId) onSelect;

  /// Null when the user can't edit the tree (below EDITOR).
  final VoidCallback? onEdit;
  final void Function(RelativeType type)? onAddRelative;

  /// Shown while your account isn't linked to anyone on this tree yet.
  final VoidCallback? onThisIsMe;

  /// Admins: invite this relative to join, already linked to this profile.
  final VoidCallback? onInvite;
  final VoidCallback? onClose;
  final ScrollController? scrollController;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final me = family.myPersonId;
    final groups = <(String, List<Person>)>[
      ('Parents', graph.parentsOf(person.id)),
      ('Spouse', graph.spousesOf(person.id)),
      ('Children', graph.childrenOf(person.id)),
      ('Siblings', graph.siblingsOf(person.id)),
    ].where((g) => g.$2.isNotEmpty).toList();
    final hasContact = person.phone != null || person.currentAddress != null || person.socialLinks.isNotEmpty;

    return ListView(
      controller: scrollController,
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            PersonAvatar(person: person, radius: 34),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(person.fullName, style: Theme.of(context).textTheme.titleLarge),
                  if (person.preferredName != null)
                    Text(context.l10n.calledName(person.preferredName!), style: const TextStyle(color: IranColors.muted)),
                  if (person.nameMeaning != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Text('“${person.nameMeaning}”',
                          style: const TextStyle(fontStyle: FontStyle.italic, color: IranColors.muted)),
                    ),
                  Wrap(spacing: 6, children: [
                    if (me != null && me != person.id) _KinshipChip(familyId: family.id, from: me, to: person.id),
                    if (me == person.id) _Chip(context.l10n.youChip),
                    if (!person.living) _Chip(context.l10n.rememberedChip),
                  ]),
                ],
              ),
            ),
            if (onClose != null) IconButton(tooltip: context.l10n.close, onPressed: onClose, icon: const Icon(Icons.close)),
          ],
        ),
        if (onThisIsMe != null) ...[
          const SizedBox(height: 12),
          FilledButton.icon(
            onPressed: onThisIsMe,
            icon: const Icon(Icons.how_to_reg_outlined),
            label: Text(context.l10n.thisIsMe),
          ),
        ],
        if (onEdit != null || onInvite != null) ...[
          const SizedBox(height: 12),
          Wrap(spacing: 8, runSpacing: 8, children: [
            if (onEdit != null)
              OutlinedButton.icon(onPressed: onEdit, icon: const Icon(Icons.edit_outlined, size: 18), label: Text(context.l10n.edit)),
            if (onInvite != null)
              OutlinedButton.icon(
                onPressed: onInvite,
                icon: const Icon(Icons.send_outlined, size: 18),
                label: Text(context.l10n.inviteToClaim),
              ),
            if (onAddRelative != null)
              PopupMenuButton<RelativeType>(
              tooltip: context.l10n.addRelativeTooltip,
              onSelected: onAddRelative,
              itemBuilder: (_) => [
                for (final t in RelativeType.values)
                  PopupMenuItem(
                      value: t,
                      child: Text(switch (t) {
                        RelativeType.parent => context.l10n.addParent,
                        RelativeType.child => context.l10n.addChild,
                        RelativeType.spouse => context.l10n.addSpouse,
                        RelativeType.sibling => context.l10n.addSibling,
                      })),
              ],
              child: Chip(avatar: const Icon(Icons.person_add_alt, size: 18), label: Text(context.l10n.addRelative)),
            ),
          ]),
        ],
        if (showOpenPage) ...[
          const SizedBox(height: 8),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: TextButton.icon(
              onPressed: () => Navigator.of(context).push(MaterialPageRoute(
                builder: (_) => PersonPageScreen(family: family, personId: person.id),
              )),
              icon: const Icon(Icons.timeline, size: 18),
              label: Text(context.l10n.fullPage),
            ),
          ),
        ],
        const SizedBox(height: 12),
        const Divider(),
        _Facts(person: person),
        ListTile(
          contentPadding: EdgeInsets.zero,
          leading: Icon(Icons.medical_information_outlined, color: Theme.of(context).colorScheme.primary),
          title: Text(context.l10n.healthHistory),
          subtitle: Text(me == person.id
              ? context.l10n.healthMine
              : context.l10n.healthTheirs(person.preferredName ?? person.firstName)),
          trailing: const Icon(Icons.chevron_right),
          onTap: () => Navigator.of(context).push(MaterialPageRoute(
            builder: (_) => HealthScreen(family: family, person: person),
          )),
        ),
        if (person.oriki != null) ...[
          const Divider(),
          const SizedBox(height: 8),
          _SectionTitle(context.l10n.oriki),
          const SizedBox(height: 6),
          Container(
            padding: const EdgeInsetsDirectional.fromSTEB(14, 4, 4, 4),
            decoration: const BoxDecoration(border: BorderDirectional(start: BorderSide(color: IranColors.ochre, width: 3))),
            child: Text(person.oriki!, style: const TextStyle(height: 1.6, fontStyle: FontStyle.italic)),
          ),
          const SizedBox(height: 8),
        ],
        if (!person.living) RemembranceSection(familyId: family.id, person: person),
        if (person.biography != null) ...[
          const Divider(),
          const SizedBox(height: 8),
          _SectionTitle(context.l10n.lifeStory),
          const SizedBox(height: 6),
          Text(person.biography!, style: const TextStyle(height: 1.45)),
          const SizedBox(height: 8),
        ],
        if (hasContact) ...[
          const Divider(),
          const SizedBox(height: 4),
          _SectionTitle(context.l10n.contact),
          if (person.phone != null)
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: Icon(Icons.phone_outlined, color: Theme.of(context).colorScheme.primary),
              title: Text(person.phone!),
              subtitle: Text(context.l10n.tapToCall),
              onTap: () => Launch.call(context, person.phone!),
            ),
          if (person.currentAddress != null)
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: Icon(Icons.place_outlined, color: Theme.of(context).colorScheme.primary),
              title: Text(person.currentAddress!),
              subtitle: Text(context.l10n.openInMaps),
              onTap: () => Launch.map(context, person.currentAddress!),
            ),
          if (person.socialLinks.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 4, bottom: 8),
              child: Wrap(spacing: 6, runSpacing: 6, children: [
                for (final link in person.socialLinks)
                  ActionChip(
                    avatar: Icon(_socialIcon(link.platform), size: 18),
                    label: Text(SocialLinkItem.label(link.platform)),
                    tooltip: link.url,
                    onPressed: () => Launch.web(context, link.url),
                  ),
              ]),
            ),
        ],
        const Divider(),
        for (final g in groups) ...[
          const SizedBox(height: 8),
          Text(g.$1, style: const TextStyle(fontSize: 12, color: IranColors.muted)),
          const SizedBox(height: 6),
          Wrap(spacing: 6, runSpacing: 6, children: [
            for (final p in g.$2) ActionChip(label: Text(p.displayName), onPressed: () => onSelect(p.id)),
          ]),
        ],
        const SizedBox(height: 16),
        const Divider(),
        const SizedBox(height: 8),
        _SectionTitle(context.l10n.memories),
        const SizedBox(height: 8),
        _PersonMemories(familyId: family.id, personId: person.id),
      ],
    );
  }

  static IconData _socialIcon(String platform) => switch (platform) {
        'WHATSAPP' => Icons.chat_outlined,
        'FACEBOOK' => Icons.facebook,
        'INSTAGRAM' => Icons.camera_alt_outlined,
        'LINKEDIN' => Icons.work_outline,
        'YOUTUBE' => Icons.play_circle_outline,
        'TIKTOK' => Icons.music_note_outlined,
        'X' => Icons.alternate_email,
        _ => Icons.language,
      };
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text);

  final String text;

  @override
  Widget build(BuildContext context) =>
      Text(text, style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700));
}

class _Facts extends StatelessWidget {
  const _Facts({required this.person});

  final Person person;

  @override
  Widget build(BuildContext context) {
    Widget fact(String label, String? value) => Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label.toUpperCase(),
                    style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: IranColors.muted)),
                const SizedBox(height: 2),
                Text(value ?? '—', style: const TextStyle(fontSize: 14)),
              ],
            ),
          ),
        );
    final died = person.living ? null : (formatDate(person.deathDate) ?? context.l10n.dateUnknown);
    return Column(
      children: [
        Row(children: [fact(context.l10n.factBorn, formatDate(person.birthDate)), fact(context.l10n.factDied, died)]),
        Row(children: [
          fact(context.l10n.factPlaceOfBirth, person.placeOfBirth),
          fact(context.l10n.factHometown, person.hometown),
        ]),
        Row(children: [
          fact(person.living ? context.l10n.factLivesIn : context.l10n.factLastLivedIn, person.residence),
          const Spacer(),
        ]),
        Row(children: [fact(context.l10n.factOccupation, person.occupation), fact(context.l10n.factEducation, person.education)]),
      ],
    );
  }
}

class _KinshipChip extends ConsumerWidget {
  const _KinshipChip({required this.familyId, required this.from, required this.to});

  final String familyId;
  final String from;
  final String to;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final kinship = ref.watch(kinshipProvider((familyId: familyId, from: from, to: to)));
    return kinship.when(
      data: (k) => Tooltip(
        message: k.pathNames.join(' → '),
        // "ẹ̀gbọ́n ọkùnrin · your brother": the family's own word first, English as a hint.
        child: _Chip(k.translated ? '${k.label}  ·  your ${k.english}' : 'Your ${k.label}'),
      ),
      loading: () => const _Chip('…'),
      error: (_, __) => const SizedBox.shrink(),
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(top: 8),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.primaryContainer.withValues(alpha: 0.6),
        borderRadius: BorderRadius.circular(99),
      ),
      child: Text(text,
          style: TextStyle(
              fontSize: 12, fontWeight: FontWeight.w600, color: Theme.of(context).colorScheme.onPrimaryContainer)),
    );
  }
}

class _PersonMemories extends ConsumerWidget {
  const _PersonMemories({required this.familyId, required this.personId});

  final String familyId;
  final String personId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final memories = ref.watch(personMemoriesProvider((familyId: familyId, personId: personId)));
    return memories.when(
      data: (items) => items.isEmpty
          ? Text(context.l10n.noMemoriesYet, style: const TextStyle(color: IranColors.muted))
          : Column(
              children: [
                for (final m in items)
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: m.media.isNotEmpty && m.media.first.thumbnailUrl != null
                        ? ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: Image.network(DataSaver.image(m.media.first.thumbnailUrl!, width: 44), width: 44, height: 44, fit: BoxFit.cover),
                          )
                        : const CircleAvatar(
                            backgroundColor: IranColors.indigo,
                            child: Icon(Icons.photo_album_outlined, color: Colors.white, size: 20),
                          ),
                    title: Text(m.title),
                    subtitle: Text([formatDate(m.memoryDate), m.place].whereType<String>().join(' · ')),
                  ),
              ],
            ),
      loading: () => const LinearProgressIndicator(),
      error: (e, _) => Text('$e', style: const TextStyle(color: Colors.red)),
    );
  }
}
