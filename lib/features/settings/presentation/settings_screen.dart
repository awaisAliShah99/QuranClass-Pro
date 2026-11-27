import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:hifaz_tracker/core/widgets/feature_placeholder_content.dart';
import 'package:hifaz_tracker/core/widgets/theme_mode_selector.dart';
import 'package:hifaz_tracker/features/onboarding/presentation/state/hafiz_profile_controller.dart';
import 'package:hifaz_tracker/features/settings/presentation/state/app_locale_controller.dart';
import 'package:hifaz_tracker/l10n/app_localizations.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final profile = context.watch<HafizProfileController>();
    final localeController = context.watch<AppLocaleController>();
    final localizations = AppLocalizations.of(context)!;

    return SafeArea(
      child: FeaturePlaceholderContent(
        title: localizations.settings,
        description: localizations.settingsDescription,
        icon: Icons.settings_outlined,
        additionalContent: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            HafizNameEditor(
              initialName: profile.name ?? '',
              onSave: profile.saveName,
            ),
            const SizedBox(height: 24),
            LanguageSelector(
              locale: localeController.locale,
              onChanged: (locale) =>
                  unawaited(_setLocale(context, locale)),
            ),
            const SizedBox(height: 24),
            const ThemeModeSelector(),
          ],
        ),
      ),
    );
  }

  Future<void> _setLocale(BuildContext context, Locale locale) async {
    final messenger = ScaffoldMessenger.of(context);
    final message = AppLocalizations.of(context)!.preferencesSaveFailed;
    try {
      await context.read<AppLocaleController>().setLocale(locale);
    } catch (_) {
      messenger.showSnackBar(SnackBar(content: Text(message)));
    }
  }
}

class LanguageSelector extends StatelessWidget {
  const LanguageSelector({
    required this.locale,
    required this.onChanged,
    super.key,
  });

  final Locale locale;
  final ValueChanged<Locale> onChanged;

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context)!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(localizations.language, style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 12),
        SegmentedButton<String>(
          segments: [
            ButtonSegment(
              value: 'en',
              label: Text(localizations.english),
            ),
            ButtonSegment(
              value: 'ur',
              label: Text(localizations.urdu),
            ),
          ],
          selected: {locale.languageCode},
          onSelectionChanged: (selection) =>
              onChanged(Locale(selection.first)),
        ),
      ],
    );
  }
}

class HafizNameEditor extends StatefulWidget {
  const HafizNameEditor({
    required this.initialName,
    required this.onSave,
    super.key,
  });

  final String initialName;
  final Future<bool> Function(String name) onSave;

  @override
  State<HafizNameEditor> createState() => _HafizNameEditorState();
}

class _HafizNameEditorState extends State<HafizNameEditor> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController = TextEditingController(
    text: widget.initialName,
  );
  bool _isSaving = false;

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _saveName() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _isSaving = true;
    });
    bool saved;
    try {
      saved = await widget.onSave(_nameController.text.trim());
    } catch (_) {
      if (!mounted) {
        return;
      }
      setState(() {
        _isSaving = false;
      });
      _showMessage(AppLocalizations.of(context)!.couldNotSaveName);
      return;
    }
    if (!mounted) {
      return;
    }
    setState(() {
      _isSaving = false;
      if (saved) {
        _nameController.text = _nameController.text.trim();
      }
    });
    if (saved) {
      _showMessage(AppLocalizations.of(context)!.nameUpdated);
    } else {
      _showMessage(AppLocalizations.of(context)!.nameIsRequired);
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context)!;
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            localizations.hafizProfile,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 12),
          TextFormField(
            key: const ValueKey('settingsNameField'),
            controller: _nameController,
            textCapitalization: TextCapitalization.words,
            textInputAction: TextInputAction.done,
            decoration: InputDecoration(
              labelText: localizations.hafizName,
              border: const OutlineInputBorder(),
            ),
            validator: (value) => value?.trim().isNotEmpty == true
                ? null
                : localizations.nameIsRequired,
            onFieldSubmitted: (_) => _saveName(),
          ),
          const SizedBox(height: 12),
          FilledButton(
            key: const ValueKey('settingsSaveNameButton'),
            onPressed: _isSaving ? null : _saveName,
            child: _isSaving
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : Text(localizations.saveName),
          ),
        ],
      ),
    );
  }
}
