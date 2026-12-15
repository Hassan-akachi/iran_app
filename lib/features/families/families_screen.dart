import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/iran_logo.dart';
import '../../core/theme.dart';
import '../../data/models.dart';
import '../../data/providers.dart';
import 'family_form_screen.dart';
import 'family_home_screen.dart';
import 'home_dashboard.dart';
import 'family_logo.dart';
import '../notifications/inbox_screen.dart';
import '../settings/settings_screen.dart';
import '../../l10n/l10n.dart';

/// Home: the families I belong to. Start a new one, or join with an invite code.
class FamiliesScreen extends ConsumerWidget {
  const FamiliesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final families = ref.watch(myFamiliesProvider);
    final user = ref.watch(authProvider).valueOrNull;

    return Scaffold(
      appBar: AppBar(
        title: const Row(children: [IranLogo(size: 30), SizedBox(width: 10), Text('Ìran')]),
        actions: [
          const _Bell(),
          PopupMenuButton<String>(
            tooltip: context.l10n.account,
            icon: const Icon(Icons.account_circle_outlined),
            itemBuilder: (_) => [
              PopupMenuItem(enabled: false, child: Text(user?.displayName ?? '')),
              PopupMenuItem(value: 'settings', child: Text(context.l10n.settingsHelp)),
              PopupMenuItem(value: 'logout', child: Text(context.l10n.logOut)),
            ],
            onSelected: (v) {
              if (v == 'logout') ref.read(authProvider.notifier).logout();
              if (v == 'settings') {
                Navigator.of(context).push(MaterialPageRoute(builder: (_) => const SettingsScreen()));
              }
            },
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showActions(context, ref),
        icon: const Icon(Icons.add),
        label: Text(context.l10n.family),
      ),
      body: RefreshIndicator(
        onRefresh: () => ref.refresh(myFamiliesProvider.future),
        child: families.when(
          data: (list) => LayoutBuilder(builder: (context, box) {
            // Wide screens: families on the left, "Coming up" and the checklist in a right column,
            // instead of one stretched phone column.
            final wide = box.maxWidth >= 1000;
            final listView = ListView(
            padding: const EdgeInsets.all(16),
            children: [
              if (!wide && list.isNotEmpty) HomeDashboard(families: list, compact: true),
              Text(context.l10n.yourFamilies, style: Theme.of(context).textTheme.headlineSmall),
              const SizedBox(height: 12),
              if (list.isEmpty)
                _Welcome(
                  name: user?.displayName,
                  onJoin: () => _joinFamily(context, ref),
                  onStart: () => _createFamily(context, ref),
                ),
              for (final f in list)
                Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  child: ListTile(
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    leading: FamilyLogo(url: f.logoUrl),
                    title: Text(f.name, style: const TextStyle(fontWeight: FontWeight.w700)),
                    subtitle: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text([_roleLabel(f.myRole), f.originLocation].whereType<String>().join(' · ')),
                      if (f.motto != null)
                        Text('“${f.motto}”',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(fontStyle: FontStyle.italic)),
                    ]),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => Navigator.of(context)
                        .push(MaterialPageRoute(builder: (_) => FamilyHomeScreen(family: f))),
                  ),
                ),
            ],
          );
            if (!wide) return listView;
            return Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1240),
                child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Expanded(child: listView),
                  SizedBox(
                    width: 400,
                    child: ListView(
                      padding: const EdgeInsets.fromLTRB(8, 16, 16, 16),
                      children: [
                        Text(context.l10n.atAGlance, style: Theme.of(context).textTheme.headlineSmall),
                        const SizedBox(height: 12),
                        HomeDashboard(families: list),
                      ],
                    ),
                  ),
                ]),
              ),
            );
          }),
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => ListView(children: [
            Padding(padding: const EdgeInsets.all(32), child: Text('$e', textAlign: TextAlign.center)),
            Center(
              child: FilledButton(onPressed: () => ref.invalidate(myFamiliesProvider), child: Text(context.l10n.tryAgain)),
            ),
          ]),
        ),
      ),
    );
  }

  static String roleLabel(String role) => _roleLabel(role);

  /// The role's name in the app's language.
  static String roleLabelOf(BuildContext context, String role) => switch (role) {
        'OWNER' => context.l10n.roleOwner,
        'ADMIN' => context.l10n.roleAdmin,
        'EDITOR' => context.l10n.roleEditor,
        'CONTRIBUTOR' => context.l10n.roleContributor,
        _ => context.l10n.roleViewer,
      };

  static String _roleLabel(String role) => switch (role) {
        'OWNER' => 'Owner',
        'ADMIN' => 'Admin',
        'EDITOR' => 'Editor',
        'CONTRIBUTOR' => 'Contributor',
        _ => 'Viewer',
      };

  void _showActions(BuildContext context, WidgetRef ref) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (sheet) => SafeArea(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          ListTile(
            leading: const Icon(Icons.account_tree_outlined),
            title: Text(context.l10n.startNewTree),
            onTap: () {
              Navigator.of(sheet).pop();
              _createFamily(context, ref);
            },
          ),
          ListTile(
            leading: const Icon(Icons.vpn_key_outlined),
            title: Text(context.l10n.joinWithCode),
            onTap: () {
              Navigator.of(sheet).pop();
              _joinFamily(context, ref);
            },
          ),
        ]),
      ),
    );
  }

  Future<void> _createFamily(BuildContext context, WidgetRef ref) async {
    final created = await Navigator.of(context).push<MyFamily>(
      MaterialPageRoute(builder: (_) => const FamilyFormScreen()),
    );
    if (created != null && context.mounted) {
      // Go straight into the new (empty) family so they can add the first person.
      Navigator.of(context).push(MaterialPageRoute(builder: (_) => FamilyHomeScreen(family: created)));
    }
  }

  /// Two steps: preview the code ("You're invited to the Ogunleye family as Editor"), then accept.
  Future<void> _joinFamily(BuildContext context, WidgetRef ref) async {
    final code = await _askText(context, title: context.l10n.inviteCode, hint: 'K7MQ-4XPA', action: context.l10n.check);
    if (code == null || code.isEmpty || !context.mounted) return;
    final api = ref.read(apiProvider);
    try {
      final InvitePreview preview = await api.previewInvite(code);
      if (!context.mounted) return;
      if (preview.status != 'ACTIVE') {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(context.l10n.inviteStatus(switch (preview.status) {
              'EXPIRED' => context.l10n.inviteExpired,
              'REVOKED' => context.l10n.inviteRevoked,
              _ => context.l10n.inviteUsedUp,
            }))));
        return;
      }
      final ok = await showDialog<bool>(
        context: context,
        builder: (d) => AlertDialog(
          title: Text(d.l10n.joinFamilyQ(preview.familyName)),
          content: Text(preview.personName != null
              ? d.l10n.joinAsLinked(FamiliesScreen.roleLabelOf(d, preview.role), preview.personName!)
              : d.l10n.joinAs(FamiliesScreen.roleLabelOf(d, preview.role))),
          actions: [
            TextButton(onPressed: () => Navigator.of(d).pop(false), child: Text(d.l10n.cancel)),
            FilledButton(onPressed: () => Navigator.of(d).pop(true), child: Text(d.l10n.join)),
          ],
        ),
      );
      if (ok != true) return;
      final joined = await api.acceptInvite(code);
      ref.invalidate(myFamiliesProvider);
      if (!context.mounted) return;
      // Straight into the family. If the invite wasn't linked to a profile, show how to claim one.
      Navigator.of(context).push(MaterialPageRoute(builder: (_) => FamilyHomeScreen(family: joined)));
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        duration: const Duration(seconds: 8),
        content: Text(joined.myPersonId != null
            ? context.l10n.welcomeLinked(joined.name)
            : context.l10n.welcomeClaim(joined.name)),
      ));
    } catch (e) {
      if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$e')));
    }
  }

  Future<String?> _askText(BuildContext context,
      {required String title, required String hint, required String action}) {
    final controller = TextEditingController();
    return showDialog<String>(
      context: context,
      builder: (d) => AlertDialog(
        title: Text(title),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: InputDecoration(hintText: hint),
          onSubmitted: (v) => Navigator.of(d).pop(v.trim()),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.of(d).pop(), child: Text(d.l10n.cancel)),
          FilledButton(onPressed: () => Navigator.of(d).pop(controller.text.trim()), child: Text(action)),
        ],
      ),
    );
  }
}

/// Bell with the number of unread notifications.
class _Bell extends ConsumerWidget {
  const _Bell();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final unread = ref.watch(inboxProvider).valueOrNull?.unread ?? 0;
    return IconButton(
      tooltip: context.l10n.notifications,
      onPressed: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const InboxScreen())),
      icon: Badge(
        isLabelVisible: unread > 0,
        label: Text(unread > 9 ? '9+' : '$unread'),
        child: const Icon(Icons.notifications_outlined),
      ),
    );
  }
}

/// First run: a new account with no families yet. Explains the two ways in and the claim step.
class _Welcome extends StatelessWidget {
  const _Welcome({this.name, required this.onJoin, required this.onStart});

  final String? name;
  final VoidCallback onJoin;
  final VoidCallback onStart;

  @override
  Widget build(BuildContext context) {
    Widget step(int n, String title, String text) => Padding(
          padding: const EdgeInsets.only(bottom: 14),
          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            CircleAvatar(
              radius: 13,
              backgroundColor: IranColors.ochre,
              child: Text('$n', style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: IranColors.ink)),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
                const SizedBox(height: 2),
                Text(text, style: const TextStyle(color: IranColors.muted, height: 1.4)),
              ]),
            ),
          ]),
        );

    return Card(
      margin: const EdgeInsets.only(top: 8),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Text(name == null ? context.l10n.welcomeToIran : context.l10n.welcomeName(name!.split(' ').first),
              style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 6),
          Text(context.l10n.familyAlreadyOn, style: const TextStyle(color: IranColors.muted)),
          const SizedBox(height: 20),
          step(1, context.l10n.step1Title, context.l10n.step1Body),
          step(2, context.l10n.step2Title, context.l10n.step2Body),
          step(3, context.l10n.step3Title, context.l10n.step3Body),
          const SizedBox(height: 6),
          FilledButton.icon(
            onPressed: onJoin,
            icon: const Icon(Icons.vpn_key_outlined),
            label: Text(context.l10n.joinWithCodeShort),
            style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(48)),
          ),
          const SizedBox(height: 16),
          Row(children: [
            const Expanded(child: Divider()),
            Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Text(context.l10n.or, style: const TextStyle(color: IranColors.muted))),
            const Expanded(child: Divider()),
          ]),
          const SizedBox(height: 16),
          OutlinedButton.icon(
            onPressed: onStart,
            icon: const Icon(Icons.account_tree_outlined),
            label: Text(context.l10n.startNewTree),
            style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(48)),
          ),
          const SizedBox(height: 8),
          Text(context.l10n.thenInvite,
              textAlign: TextAlign.center, style: const TextStyle(fontSize: 12, color: IranColors.muted)),
        ]),
      ),
    );
  }
}
