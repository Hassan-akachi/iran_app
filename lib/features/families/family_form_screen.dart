import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme.dart';
import '../../data/models.dart';
import '../../data/providers.dart';
import '../../data/uploader.dart';
import 'family_logo.dart';
import '../../l10n/l10n.dart';

/// Create a family (anyone) or edit one (admins). A "family" can be a clan, a lineage or a household.
/// Returns the saved MyFamily.
class FamilyFormScreen extends ConsumerStatefulWidget {
  const FamilyFormScreen({super.key, this.family});

  final MyFamily? family;

  @override
  ConsumerState<FamilyFormScreen> createState() => _FamilyFormScreenState();
}

class _FamilyFormScreenState extends ConsumerState<FamilyFormScreen> {
  final _form = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.family?.name ?? '');
  late final _description = TextEditingController(text: widget.family?.description ?? '');
  late final _origin = TextEditingController(text: widget.family?.originLocation ?? '');
  late final _motto = TextEditingController(text: widget.family?.motto ?? '');
  late String? _logoId = widget.family?.logoPublicId;
  late String? _logoUrl = widget.family?.logoUrl;
  PickedImage? _pendingLogo; // previewed; uploaded on Save
  String? _pendingUploadedId;
  bool _saving = false;
  bool _uploading = false;

  bool get _editing => widget.family != null;

  @override
  void dispose() {
    _name.dispose();
    _description.dispose();
    _origin.dispose();
    _motto.dispose();
    super.dispose();
  }

  /// Preview first; the logo is uploaded only when Save is tapped.
  Future<void> _pickLogo() async {
    try {
      final picked = await Uploader(ref.read(apiProvider)).pickOne();
      if (picked != null && mounted) {
        setState(() {
          _pendingLogo = picked;
          _pendingUploadedId = null;
        });
      }
    } catch (e) {
      _snack('$e');
    }
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    String? opt(TextEditingController c) => c.text.trim().isEmpty ? null : c.text.trim();
    if (_pendingLogo != null && _editing) {
      setState(() => _uploading = true);
      try {
        _pendingUploadedId ??= await Uploader(ref.read(apiProvider)).upload(widget.family!.id, _pendingLogo!);
        _logoId = _pendingUploadedId;
      } catch (e) {
        _snack('$e');
        if (mounted) setState(() => _uploading = false);
        return;
      }
      if (mounted) setState(() => _uploading = false);
    }
    final body = {
      'name': _name.text.trim(),
      'description': opt(_description),
      'originLocation': opt(_origin),
      'motto': opt(_motto),
      'logoPublicId': _logoId,
    };
    setState(() => _saving = true);
    try {
      final api = ref.read(apiProvider);
      final saved = _editing ? await api.updateFamily(widget.family!.id, body) : await api.createFamily(body);
      ref.invalidate(myFamiliesProvider);
      if (mounted) Navigator.of(context).pop(saved);
    } catch (e) {
      _snack('$e');
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  void _snack(String text) {
    if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_editing ? context.l10n.familyDetails : context.l10n.newFamily),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: FilledButton(
              onPressed: _saving || _uploading ? null : _save,
              child: _saving
                  ? const SizedBox.square(dimension: 18, child: CircularProgressIndicator(strokeWidth: 2))
                  : Text(_editing ? context.l10n.save : context.l10n.create),
            ),
          ),
        ],
      ),
      body: Form(
        key: _form,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Center(
              child: Column(children: [
                FamilyLogo(url: _logoUrl, size: 88, bytes: _pendingLogo?.bytes),
                const SizedBox(height: 8),
                if (_editing)
                  TextButton.icon(
                    onPressed: _uploading ? null : _pickLogo,
                    icon: _uploading
                        ? const SizedBox.square(dimension: 16, child: CircularProgressIndicator(strokeWidth: 2))
                        : const Icon(Icons.image_outlined),
                    label: Text(_logoId == null && _pendingLogo == null ? context.l10n.addLogo : context.l10n.changeLogo),
                  ),
                if (_editing && (_logoId != null || _pendingLogo != null))
                  TextButton(
                    onPressed: () => setState(() {
                      _pendingLogo = null;
                      _pendingUploadedId = null;
                      _logoId = null;
                      _logoUrl = null;
                    }),
                    child: Text(context.l10n.removeLogo),
                  )
                else
                  Text(context.l10n.logoLater,
                      style: const TextStyle(fontSize: 12, color: IranColors.muted)),
                if (_pendingLogo != null)
                  Text(_uploading ? context.l10n.uploadingLogo : context.l10n.logoPreview,
                      style: const TextStyle(fontSize: 12, color: IranColors.muted)),
              ]),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _name,
              decoration: InputDecoration(labelText: context.l10n.familyName, hintText: context.l10n.familyNameHint),
              textCapitalization: TextCapitalization.words,
              maxLength: 120,
              validator: (v) => (v == null || v.trim().isEmpty) ? context.l10n.giveFamilyName : null,
            ),
            const SizedBox(height: 8),
            TextFormField(
              controller: _origin,
              decoration: InputDecoration(labelText: context.l10n.origin, hintText: context.l10n.originHint),
              textCapitalization: TextCapitalization.words,
              maxLength: 160,
            ),
            const SizedBox(height: 8),
            TextFormField(
              controller: _motto,
              decoration: InputDecoration(labelText: context.l10n.motto),
              maxLength: 200,
            ),
            const SizedBox(height: 8),
            TextFormField(
              controller: _description,
              decoration: InputDecoration(
                labelText: context.l10n.aboutFamily,
                hintText: context.l10n.aboutFamilyHint,
                alignLabelWithHint: true,
              ),
              minLines: 3,
              maxLines: 8,
              maxLength: 2000,
            ),
          ],
        ),
      ),
    );
  }
}
