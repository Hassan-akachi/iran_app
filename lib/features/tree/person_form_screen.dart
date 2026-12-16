import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

import '../../core/theme.dart';
import '../../data/models.dart';
import '../../data/providers.dart';
import '../../data/uploader.dart';
import 'person_avatar.dart';
import '../../l10n/l10n.dart';

/// Who the new person is, relative to the person you started from.
enum RelativeType {
  parent('Add parent', 'New parent of'),
  child('Add child', 'New child of'),
  spouse('Add spouse', 'New spouse of'),
  sibling('Add sibling', 'New sibling of');

  const RelativeType(this.menuLabel, this.titlePrefix);

  final String menuLabel;
  final String titlePrefix;
}

/// Create or edit a profile. Profiles don't need an account: add a great-grandfather or a
/// newborn here. If they sign up later, they claim this profile and everything stays linked.
///
/// Modes:
///   edit:      PersonFormScreen(family, graph, person: p)
///   relative:  PersonFormScreen(family, graph, anchor: p, relative: RelativeType.child)
///   first:     PersonFormScreen(family, graph)   (empty tree)
class PersonFormScreen extends ConsumerStatefulWidget {
  const PersonFormScreen({
    super.key,
    required this.family,
    required this.graph,
    this.person,
    this.anchor,
    this.relative,
  });

  final MyFamily family;
  final FamilyGraphData graph;
  final Person? person;
  final Person? anchor;
  final RelativeType? relative;

  @override
  ConsumerState<PersonFormScreen> createState() => _PersonFormScreenState();
}

class _SocialRow {
  _SocialRow(this.platform, String value) : controller = TextEditingController(text: value);

  String platform;
  final TextEditingController controller;
}

class _PersonFormScreenState extends ConsumerState<PersonFormScreen> {
  final _form = GlobalKey<FormState>();
  late final Map<String, TextEditingController> _text;
  late String _gender;
  DateTime? _birth;
  DateTime? _death;
  late bool _living;
  String? _photoId; // already saved on the server
  String? _photoPreviewUrl;
  PickedImage? _pendingPhoto; // picked, previewed, uploaded only on Save
  String? _pendingUploadedId; // set once that upload succeeded (so a failed save doesn't upload twice)
  final List<_SocialRow> _socials = [];
  /// "Add child": which of the anchor's partners is the other parent (null = not on the tree).
  /// A man with four wives has to say which wife; with one current partner, she's the default.
  String? _otherParentId;
  /// "Add parent" / "Add child": BIRTH, ADOPTIVE or FOSTER.
  String _linkKind = 'BIRTH';
  /// "Add spouse": optional wedding date.
  DateTime? _wedding;
  bool _saving = false;
  bool _uploading = false;

  Person? get _p => widget.person;

  /// For "Add child": the anchor's partners, in marriage order.
  List<Person> get _partners {
    if (widget.relative != RelativeType.child || widget.anchor == null) return const [];
    return widget.graph.spousesOf(widget.anchor!.id);
  }

  @override
  void initState() {
    super.initState();
    final partners = _partners;
    if (partners.isNotEmpty) {
      final current = [
        for (final p in partners)
          if (widget.graph.marriage(widget.anchor!.id, p.id)?.endReason == null) p,
      ];
      _otherParentId = partners.length == 1 ? partners.first.id : (current.length == 1 ? current.first.id : null);
    }
    final p = _p;
    final inheritSurname = widget.relative == RelativeType.child || widget.relative == RelativeType.sibling;
    _text = {
      'firstName': p?.firstName,
      'middleName': p?.middleName,
      'lastName': p?.lastName ?? (inheritSurname ? widget.anchor?.lastName : null),
      'maidenName': p?.maidenName,
      'preferredName': p?.preferredName,
      'nameMeaning': p?.nameMeaning,
      'oriki': p?.oriki,
      'placeOfBirth': p?.placeOfBirth,
      'hometown': p?.hometown ?? (inheritSurname ? widget.anchor?.hometown : null),
      'residence': p?.residence,
      'occupation': p?.occupation,
      'education': p?.education,
      'biography': p?.biography,
      'currentAddress': p?.currentAddress,
      'phone': p?.phone,
    }.map((k, v) => MapEntry(k, TextEditingController(text: v ?? '')));
    _gender = p?.gender ?? 'UNKNOWN';
    _birth = p?.birthDate;
    _death = p?.deathDate;
    _living = p?.living ?? true;
    _photoId = p?.profilePhotoPublicId;
    _photoPreviewUrl = p?.profilePhotoUrl;
    for (final s in p?.socialLinks ?? const <SocialLinkItem>[]) {
      _socials.add(_SocialRow(s.platform, s.url));
    }
  }

  @override
  void dispose() {
    for (final c in _text.values) {
      c.dispose();
    }
    for (final s in _socials) {
      s.controller.dispose();
    }
    super.dispose();
  }

  String? _val(String key) {
    final v = _text[key]!.text.trim();
    return v.isEmpty ? null : v;
  }

  /// Gallery or camera → preview right away. Nothing is uploaded until Save.
  Future<void> _pickPhoto() async {
    final source = await showModalBottomSheet<ImageSource>(
      context: context,
      showDragHandle: true,
      builder: (sheet) => SafeArea(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          ListTile(
            leading: const Icon(Icons.photo_library_outlined),
            title: Text(context.l10n.chooseGallery),
            onTap: () => Navigator.of(sheet).pop(ImageSource.gallery),
          ),
          ListTile(
            leading: const Icon(Icons.photo_camera_outlined),
            title: Text(context.l10n.takePhoto),
            onTap: () => Navigator.of(sheet).pop(ImageSource.camera),
          ),
        ]),
      ),
    );
    if (source == null) return;
    try {
      final picked = await Uploader(ref.read(apiProvider)).pickOne(source: source);
      if (picked != null && mounted) {
        setState(() {
          _pendingPhoto = picked;
          _pendingUploadedId = null;
        });
      }
    } catch (e) {
      _snack('$e');
    }
  }

  Future<DateTime?> _pickDate(DateTime? current) {
    final now = DateTime.now();
    return showDatePicker(context: context, initialDate: current ?? now, firstDate: DateTime(1700), lastDate: now);
  }

  Map<String, dynamic> _body() => {
        'firstName': _val('firstName'),
        'middleName': _val('middleName'),
        'lastName': _val('lastName'),
        'maidenName': _val('maidenName'),
        'preferredName': _val('preferredName'),
        'gender': _gender,
        'birthDate': isoDate(_birth),
        'deathDate': _living ? null : isoDate(_death),
        'living': _living,
        'placeOfBirth': _val('placeOfBirth'),
        'hometown': _val('hometown'),
        'residence': _val('residence'),
        'occupation': _val('occupation'),
        'education': _val('education'),
        'biography': _val('biography'),
        'nameMeaning': _val('nameMeaning'),
        'oriki': _val('oriki'),
        'currentAddress': _val('currentAddress'),
        'phone': _val('phone'),
        'socialLinks': [
          for (final s in _socials)
            if (s.controller.text.trim().isNotEmpty) {'platform': s.platform, 'value': s.controller.text.trim()},
        ],
        'profilePhotoPublicId': _photoId,
        if (_p != null) 'version': _p!.version,
      };

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    final api = ref.read(apiProvider);
    final familyId = widget.family.id;
    final anchor = widget.anchor;
    if (widget.relative == RelativeType.sibling && anchor != null && widget.graph.parentsOf(anchor.id).isEmpty) {
      _snack(context.l10n.addParentsFirst(anchor.displayName));
      return;
    }

    setState(() => _saving = true);
    try {
      // Upload the previewed photo now that the user has confirmed by tapping Save.
      if (_pendingPhoto != null) {
        if (_pendingUploadedId == null) {
          setState(() => _uploading = true);
          _pendingUploadedId = await Uploader(api).upload(familyId, _pendingPhoto!);
          if (mounted) setState(() => _uploading = false);
        }
        _photoId = _pendingUploadedId;
      }
      if (_p != null) {
        await api.updatePerson(familyId, _p!.id, _body());
      } else {
        final created = await api.createPerson(familyId, _body());
        // Link the new profile to the person we started from.
        if (anchor != null) {
          switch (widget.relative!) {
            case RelativeType.parent:
              await api.createRelationship(familyId, created.id, anchor.id, 'PARENT_OF', parentKind: _linkKind);
            case RelativeType.child:
              await api.createRelationship(familyId, anchor.id, created.id, 'PARENT_OF', parentKind: _linkKind);
              final other = _otherParentId;
              if (other != null) {
                await api.createRelationship(familyId, other, created.id, 'PARENT_OF', parentKind: _linkKind);
              }
            case RelativeType.spouse:
              await api.createRelationship(familyId, anchor.id, created.id, 'SPOUSE_OF', startDate: _wedding);
            case RelativeType.sibling:
              // Same parents, each the same kind of parent as for the anchor.
              for (final parent in widget.graph.parentsOf(anchor.id)) {
                await api.createRelationship(familyId, parent.id, created.id, 'PARENT_OF',
                    parentKind: widget.graph.parentKindOf(parent.id, anchor.id));
              }
          }
        }
      }
      ref.invalidate(graphProvider(familyId));
      if (mounted) Navigator.of(context).pop(true);
    } catch (e) {
      _snack('$e');
    } finally {
      if (mounted) {
        setState(() {
          _saving = false;
          _uploading = false;
        });
      }
    }
  }

  /// How the new person joins the tree: which partner is the other parent, birth or adopted,
  /// and a wedding date for a new spouse.
  List<Widget> _relationshipFields(BuildContext context) {
    final l = context.l10n;
    final type = widget.relative;
    if (type == null || widget.anchor == null || type == RelativeType.sibling) return const [];
    final anchor = widget.anchor!;
    Widget chips(Map<String, String> options) => Wrap(spacing: 6, runSpacing: 6, children: [
          for (final e in options.entries)
            ChoiceChip(
              label: Text(e.value),
              selected: _linkKind == e.key,
              onSelected: (_) => setState(() => _linkKind = e.key),
            ),
        ]);
    return [
      if (type == RelativeType.child && _partners.isNotEmpty)
        Padding(
          padding: const EdgeInsets.only(top: 8),
          child: DropdownButtonFormField<String?>(
            initialValue: _otherParentId,
            isExpanded: true,
            decoration: InputDecoration(labelText: l.otherParentLabel),
            items: [
              for (final p in _partners)
                DropdownMenuItem(
                  value: p.id,
                  child: Text([
                    p.displayName,
                    if (widget.graph.marriageOrder(anchor.id, p.id) != null)
                      l.marriageNumber(widget.graph.marriageOrder(anchor.id, p.id)!),
                  ].join(' · '), overflow: TextOverflow.ellipsis),
                ),
              DropdownMenuItem(value: null, child: Text(l.noOtherParent)),
            ],
            onChanged: (v) => setState(() => _otherParentId = v),
          ),
        ),
      if (type == RelativeType.child) ...[
        const SizedBox(height: 12),
        Text(l.newChildKindLabel, style: const TextStyle(fontSize: 12, color: IranColors.muted)),
        const SizedBox(height: 6),
        chips({'BIRTH': l.childBornToThem, 'ADOPTIVE': l.childAdopted, 'FOSTER': l.childFostered}),
      ],
      if (type == RelativeType.parent) ...[
        const SizedBox(height: 12),
        Text(l.parentKindLabel, style: const TextStyle(fontSize: 12, color: IranColors.muted)),
        const SizedBox(height: 6),
        chips({'BIRTH': l.kindBirth, 'ADOPTIVE': l.kindAdoptive, 'FOSTER': l.kindFoster}),
      ],
      if (type == RelativeType.spouse)
        ListTile(
          contentPadding: EdgeInsets.zero,
          leading: const Icon(Icons.favorite_border),
          title: Text(l.weddingDateOptional),
          subtitle: Text(formatDate(_wedding) ?? l.notSet),
          onTap: () async {
            final d = await _pickDate(_wedding);
            if (d != null) setState(() => _wedding = d);
          },
        ),
    ];
  }

  void _snack(String text) {
    if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  String get _title {
    final l = context.l10n;
    if (_p != null) return l.editName(_p!.displayName);
    if (widget.anchor != null && widget.relative != null) {
      final name = widget.anchor!.displayName;
      return switch (widget.relative!) {
        RelativeType.parent => l.newParentOf(name),
        RelativeType.child => l.newChildOf(name),
        RelativeType.spouse => l.newSpouseOf(name),
        RelativeType.sibling => l.newSiblingOf(name),
      };
    }
    return l.addFirstPerson;
  }

  @override
  Widget build(BuildContext context) {
    // A stand-in person so the avatar preview shows initials as you type.
    final preview = Person(
      id: 'preview',
      displayName: _val('preferredName') ?? '${_val('firstName') ?? '?'} ${_val('lastName') ?? ''}'.trim(),
      firstName: _val('firstName') ?? '?',
      lastName: _val('lastName'),
      gender: _gender,
      living: _living,
      profilePhotoUrl: _photoPreviewUrl,
    );

    return Scaffold(
      appBar: AppBar(
        title: Text(_title),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: FilledButton(
              onPressed: _saving || _uploading ? null : _save,
              child: _saving
                  ? const SizedBox.square(dimension: 18, child: CircularProgressIndicator(strokeWidth: 2))
                  : Text(context.l10n.save),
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
                Stack(children: [
                  PersonAvatar(person: preview, radius: 48, imageBytes: _pendingPhoto?.bytes),
                  if (_uploading)
                    const Positioned.fill(child: Center(child: CircularProgressIndicator())),
                ]),
                const SizedBox(height: 8),
                Row(mainAxisSize: MainAxisSize.min, children: [
                  TextButton.icon(
                    onPressed: _saving ? null : _pickPhoto,
                    icon: const Icon(Icons.photo_camera_outlined),
                    label: Text(_photoId == null && _pendingPhoto == null ? context.l10n.addPhoto : context.l10n.changePhoto),
                  ),
                  if (_photoId != null || _pendingPhoto != null)
                    TextButton(
                      onPressed: _saving
                          ? null
                          : () => setState(() {
                                _pendingPhoto = null;
                                _pendingUploadedId = null;
                                _photoId = null;
                                _photoPreviewUrl = null;
                              }),
                      child: Text(context.l10n.remove),
                    ),
                ]),
                if (_pendingPhoto != null)
                  Text(_uploading ? context.l10n.uploadingPhoto : context.l10n.photoPreview,
                      style: const TextStyle(fontSize: 12, color: IranColors.muted)),
              ]),
            ),
            ..._relationshipFields(context),
            _Section(context.l10n.sectionName),
            _field('firstName', context.l10n.firstName, required: true, caps: TextCapitalization.words),
            _field('middleName', context.l10n.middleName, caps: TextCapitalization.words),
            _field('lastName', context.l10n.surname, caps: TextCapitalization.words),
            _field('maidenName', context.l10n.maidenName, hint: context.l10n.maidenNameHint, caps: TextCapitalization.words),
            _field('preferredName', context.l10n.familyCallsThem, hint: context.l10n.familyCallsThemHint),
            _field('nameMeaning', context.l10n.nameMeaning, hint: context.l10n.nameMeaningHint),
            const SizedBox(height: 4),
            SegmentedButton<String>(
              segments: [
                ButtonSegment(value: 'MALE', label: Text(context.l10n.male)),
                ButtonSegment(value: 'FEMALE', label: Text(context.l10n.female)),
                ButtonSegment(value: 'UNKNOWN', label: Text(context.l10n.notSet)),
              ],
              selected: {_gender},
              onSelectionChanged: (s) => setState(() => _gender = s.first),
            ),
            _Section(context.l10n.sectionLife),
            _DateRow(label: context.l10n.dateOfBirth, value: _birth, onPick: () async {
              final d = await _pickDate(_birth);
              if (d != null) setState(() => _birth = d);
            }, onClear: () => setState(() => _birth = null)),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(context.l10n.livingSwitch),
              value: _living,
              onChanged: (v) => setState(() => _living = v),
            ),
            if (!_living)
              _DateRow(label: context.l10n.dateOfDeath, value: _death, onPick: () async {
                final d = await _pickDate(_death);
                if (d != null) setState(() => _death = d);
              }, onClear: () => setState(() => _death = null)),
            _field('placeOfBirth', context.l10n.factPlaceOfBirth, caps: TextCapitalization.words),
            _field('hometown', context.l10n.hometownField, hint: context.l10n.hometownHint, caps: TextCapitalization.words),
            _field('residence', _living ? context.l10n.livesInField : context.l10n.lastLivedInField,
                hint: 'e.g. Lagos, Abuja, London. Shown on the family map', caps: TextCapitalization.words),
            _field('occupation', context.l10n.factOccupation),
            _field('education', context.l10n.factEducation, hint: context.l10n.educationHint),
            _field('biography', context.l10n.lifeStory, lines: 5, max: 5000),
            _field('oriki', context.l10n.orikiField, lines: 5, max: 3000, hint: context.l10n.orikiHint),
            _Section(context.l10n.contact),
            _field('phone', context.l10n.phoneNumber,
                hint: '+234 803 123 4567',
                keyboard: TextInputType.phone,
                autofill: AutofillHints.telephoneNumber,
                validator: (v) => v == null || v.trim().isEmpty || RegExp(r'^\+?[0-9 ()-]{7,20}$').hasMatch(v.trim())
                    ? null
                    : context.l10n.phoneError),
            _field('currentAddress', context.l10n.currentAddress, autofill: AutofillHints.fullStreetAddress, lines: 2),
            const SizedBox(height: 8),
            Text(context.l10n.socialMedia, style: Theme.of(context).textTheme.titleSmall),
            const SizedBox(height: 8),
            for (final row in _socials) _socialRow(row),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: TextButton.icon(
                onPressed: _socials.length >= 10
                    ? null
                    : () => setState(() => _socials.add(_SocialRow('INSTAGRAM', ''))),
                icon: const Icon(Icons.add),
                label: Text(context.l10n.addSocial),
              ),
            ),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  Widget _field(
    String key,
    String label, {
    bool required = false,
    String? hint,
    int lines = 1,
    int? max,
    TextInputType? keyboard,
    String? autofill,
    TextCapitalization caps = TextCapitalization.sentences,
    String? Function(String?)? validator,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextFormField(
        controller: _text[key],
        decoration: InputDecoration(labelText: required ? '$label *' : label, hintText: hint),
        minLines: lines,
        maxLines: lines == 1 ? 1 : lines + 4,
        maxLength: max,
        keyboardType: keyboard ?? (lines > 1 ? TextInputType.multiline : TextInputType.text),
        textCapitalization: caps,
        autofillHints: autofill == null ? null : [autofill],
        onChanged: key == 'firstName' || key == 'lastName' || key == 'preferredName' ? (_) => setState(() {}) : null,
        validator: validator ?? (required ? (v) => (v == null || v.trim().isEmpty) ? context.l10n.required : null : null),
      ),
    );
  }

  Widget _socialRow(_SocialRow row) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        SizedBox(
          width: 140,
          child: DropdownButtonFormField<String>(
            initialValue: row.platform,
            isExpanded: true,
            items: [
              for (final p in SocialLinkItem.platforms)
                DropdownMenuItem(value: p, child: Text(SocialLinkItem.label(p))),
            ],
            onChanged: (v) => setState(() => row.platform = v ?? row.platform),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: TextFormField(
            controller: row.controller,
            decoration: InputDecoration(
              hintText: switch (row.platform) {
                'WHATSAPP' => '+234 803 123 4567',
                'WEBSITE' => 'example.com',
                _ => '@username or link',
              },
            ),
            keyboardType: row.platform == 'WHATSAPP' ? TextInputType.phone : TextInputType.url,
            autocorrect: false,
          ),
        ),
        IconButton(
          tooltip: context.l10n.remove,
          onPressed: () {
            setState(() => _socials.remove(row));
            // Dispose after the field has left the screen, never while it still uses the controller.
            WidgetsBinding.instance.addPostFrameCallback((_) => row.controller.dispose());
          },
          icon: const Icon(Icons.close),
        ),
      ]),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(top: 20, bottom: 12),
        child: Text(text, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
      );
}

class _DateRow extends StatelessWidget {
  const _DateRow({required this.label, required this.value, required this.onPick, required this.onClear});

  final String label;
  final DateTime? value;
  final VoidCallback onPick;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: const Icon(Icons.event_outlined),
      title: Text(label),
      subtitle: Text(formatDate(value) ?? context.l10n.notSet),
      onTap: onPick,
      trailing: value == null ? null : IconButton(tooltip: context.l10n.clear, onPressed: onClear, icon: const Icon(Icons.clear)),
    );
  }
}
