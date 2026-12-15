import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme.dart';
import '../../data/models.dart';
import '../../data/providers.dart';
import '../../l10n/l10n.dart';

/// Pick the language relationship words appear in ("Your ẹ̀gbọ́n ọkùnrin", "ابن خال"...).
Future<void> showKinshipLanguagePicker(BuildContext context, WidgetRef ref) async {
  final current = ref.read(kinshipLanguageProvider).valueOrNull ?? 'EN';
  final picked = await showModalBottomSheet<String>(
    context: context,
    showDragHandle: true,
    // Six options don't fit in the default half-height sheet on a phone: let it grow and scroll.
    isScrollControlled: true,
    constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * 0.85),
    builder: (sheet) => SafeArea(
      child: SingleChildScrollView(
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 4),
          child: Text(context.l10n.relationshipWords, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700)),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
          child: Text(
            context.l10n.kinshipSheetIntro,
            style: const TextStyle(color: IranColors.muted, height: 1.4),
          ),
        ),
        RadioGroup<String>(
          groupValue: current,
          onChanged: (v) => Navigator.of(sheet).pop(v),
          child: Column(children: [
            for (final (code, name, sample) in kinshipLanguages)
              RadioListTile<String>(
                value: code,
                title: Text(name),
                subtitle: Text(sample, textDirection: code == 'AR' ? TextDirection.rtl : null),
              ),
          ]),
        ),
        const SizedBox(height: 8),
        ]),
      ),
    ),
  );
  if (picked == null || picked == current) return;
  try {
    await ref.read(apiProvider).setKinshipLanguage(picked);
    ref.invalidate(kinshipLanguageProvider);
  } catch (e) {
    if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$e')));
  }
}
