import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme.dart';
import '../../data/models.dart';
import '../../data/providers.dart';
import '../../l10n/l10n.dart';
import 'families_screen.dart';

/// Admins: create an invite code and share it. Optionally link it to someone already on the tree,
/// so when they join they're automatically connected to their profile.
Future<void> showInviteSheet(BuildContext context, {required MyFamily family, Person? forPerson}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) => Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: _InviteSheet(family: family, forPerson: forPerson),
    ),
  );
}

class _InviteSheet extends ConsumerStatefulWidget {
  const _InviteSheet({required this.family, this.forPerson});

  final MyFamily family;
  final Person? forPerson;

  @override
  ConsumerState<_InviteSheet> createState() => _InviteSheetState();
}

class _InviteSheetState extends ConsumerState<_InviteSheet> {
  String _role = 'CONTRIBUTOR';
  late String? _personId = widget.forPerson?.id;
  bool _busy = false;
  InviteCreated? _created;

  static String _roleHelpOf(BuildContext context, String role) => switch (role) {
        'CONTRIBUTOR' => context.l10n.helpContributor,
        'EDITOR' => context.l10n.helpEditor,
        'ADMIN' => context.l10n.helpAdmin,
        _ => context.l10n.helpViewer,
      };

  List<String> get _roles => [
        'VIEWER',
        'CONTRIBUTOR',
        'EDITOR',
        if (widget.family.myRole == 'OWNER') 'ADMIN', // only the owner creates admins
      ];

  Future<void> _create() async {
    setState(() => _busy = true);
    try {
      final invite = await ref.read(apiProvider).createInvite(widget.family.id, role: _role, personId: _personId);
      if (mounted) setState(() => _created = invite);
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$e')));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  String _message(InviteCreated i, String? personName) => personName != null
      ? context.l10n.inviteMessageLinked(widget.family.name, personName, i.code)
      : context.l10n.inviteMessage(widget.family.name, i.code);

  Future<void> _copy(String text, String what) async {
    await Clipboard.setData(ClipboardData(text: text));
    if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(what)));
  }

  @override
  Widget build(BuildContext context) {
    final graph = ref.watch(graphProvider(widget.family.id)).valueOrNull;
    final people = graph?.people ?? const <Person>[];
    final personName = _personId == null ? null : graph?.byId[_personId]?.displayName ?? widget.forPerson?.displayName;

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
        child: _created == null
            ? Column(crossAxisAlignment: CrossAxisAlignment.stretch, mainAxisSize: MainAxisSize.min, children: [
                Text(widget.forPerson == null ? context.l10n.inviteRelative : context.l10n.inviteName(widget.forPerson!.displayName),
                    style: Theme.of(context).textTheme.titleLarge),
                const SizedBox(height: 16),
                DropdownButtonFormField<String>(
                  initialValue: _role,
                  decoration: InputDecoration(labelText: context.l10n.whatCanTheyDo),
                  items: [
                    for (final r in _roles)
                      DropdownMenuItem(value: r, child: Text('${FamiliesScreen.roleLabelOf(context, r)} · ${_roleHelpOf(context, r)}',
                          overflow: TextOverflow.ellipsis)),
                  ],
                  onChanged: (v) => setState(() => _role = v ?? _role),
                  isExpanded: true,
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String?>(
                  initialValue: _personId,
                  isExpanded: true,
                  decoration: InputDecoration(
                    labelText: context.l10n.alreadyOnTree,
                    helperText: context.l10n.linkingHelp,
                  ),
                  items: [
                    DropdownMenuItem<String?>(value: null, child: Text(context.l10n.noNotSure)),
                    for (final p in people) DropdownMenuItem<String?>(value: p.id, child: Text(context.l10n.yesTheyAre(p.displayName))),
                  ],
                  onChanged: (v) => setState(() => _personId = v),
                ),
                const SizedBox(height: 20),
                FilledButton.icon(
                  onPressed: _busy ? null : _create,
                  icon: const Icon(Icons.vpn_key_outlined),
                  label: Text(context.l10n.createInviteCode),
                ),
              ])
            : Column(mainAxisSize: MainAxisSize.min, children: [
                const Icon(Icons.mark_email_read_outlined, size: 40, color: IranColors.ochreText),
                const SizedBox(height: 12),
                Text(context.l10n.shareThisCode, style: const TextStyle(color: IranColors.muted)),
                const SizedBox(height: 8),
                SelectableText(_created!.code,
                    style: Theme.of(context)
                        .textTheme
                        .headlineMedium
                        ?.copyWith(letterSpacing: 4, fontWeight: FontWeight.w800)),
                const SizedBox(height: 4),
                Text(context.l10n.worksOnceExpires(MaterialLocalizations.of(context).formatMediumDate(_created!.expiresAt.toLocal())),
                    style: const TextStyle(fontSize: 12, color: IranColors.muted)),
                const SizedBox(height: 20),
                Row(children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => _copy(_created!.code, context.l10n.codeCopied),
                      icon: const Icon(Icons.copy),
                      label: Text(context.l10n.copyCode),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: () => _copy(_message(_created!, personName), context.l10n.messageCopied),
                      icon: const Icon(Icons.message_outlined),
                      label: Text(context.l10n.copyMessage),
                    ),
                  ),
                ]),
                const SizedBox(height: 8),
                Text(context.l10n.pasteIt, style: const TextStyle(fontSize: 12, color: IranColors.muted)),
              ]),
      ),
    );
  }
}
