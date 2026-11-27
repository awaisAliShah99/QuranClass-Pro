import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:hifaz_tracker/core/widgets/feature_placeholder_content.dart';
import 'package:hifaz_tracker/core/widgets/theme_mode_selector.dart';
import 'package:hifaz_tracker/features/onboarding/presentation/state/hafiz_profile_controller.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final profile = context.watch<HafizProfileController>();

    return SafeArea(
      child: FeaturePlaceholderContent(
        title: 'Settings',
        description: 'Application preferences will appear here.',
        icon: Icons.settings_outlined,
        additionalContent: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            HafizNameEditor(
              initialName: profile.name!,
              onSave: profile.saveName,
            ),
            const SizedBox(height: 24),
            const ThemeModeSelector(),
          ],
        ),
      ),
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
    final saved = await widget.onSave(_nameController.text.trim());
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
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Name updated')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('Hafiz profile', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 12),
          TextFormField(
            key: const ValueKey('settingsNameField'),
            controller: _nameController,
            textCapitalization: TextCapitalization.words,
            textInputAction: TextInputAction.done,
            decoration: const InputDecoration(
              labelText: 'Hafiz name',
              border: OutlineInputBorder(),
            ),
            validator: (value) =>
                value?.trim().isNotEmpty == true ? null : 'Name is required',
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
                : const Text('Save name'),
          ),
        ],
      ),
    );
  }
}
