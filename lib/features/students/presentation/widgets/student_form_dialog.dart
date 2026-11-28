import 'package:flutter/material.dart';

import 'package:hifaz_tracker/features/students/domain/student.dart';
import 'package:hifaz_tracker/l10n/app_localizations.dart';

class StudentFormDialog extends StatefulWidget {
  const StudentFormDialog({required this.onSave, this.student, super.key});

  final Student? student;
  final Future<bool> Function(String name) onSave;

  @override
  State<StudentFormDialog> createState() => _StudentFormDialogState();
}

class _StudentFormDialogState extends State<StudentFormDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController = TextEditingController(
    text: widget.student?.name,
  );
  bool _isSaving = false;

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_isSaving) {
      return;
    }

    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _isSaving = true;
    });
    final saved = await widget.onSave(_nameController.text);
    if (!mounted) {
      return;
    }
    setState(() {
      _isSaving = false;
    });
    if (saved) {
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.student != null;
    final localizations = AppLocalizations.of(context)!;
    return AlertDialog(
      title: Text(
        isEditing ? localizations.editStudent : localizations.addStudent,
      ),
      content: Form(
        key: _formKey,
        child: TextFormField(
          key: const ValueKey('studentNameField'),
          controller: _nameController,
          autofocus: true,
          textCapitalization: TextCapitalization.words,
          textInputAction: TextInputAction.done,
          decoration: InputDecoration(
            labelText: localizations.studentName,
            hintText: localizations.enterStudentName,
            prefixIcon: Icon(Icons.person_outline),
            border: const OutlineInputBorder(),
          ),
          validator: (value) => value?.trim().isNotEmpty == true
              ? null
              : localizations.nameIsRequired,
          onFieldSubmitted: (_) => _save(),
        ),
      ),
      actions: [
        TextButton(
          onPressed: _isSaving ? null : () => Navigator.of(context).pop(),
          child: Text(localizations.cancel),
        ),
        FilledButton(
          key: const ValueKey('studentFormSaveButton'),
          onPressed: _isSaving ? null : _save,
          child: _isSaving
              ? const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : Text(isEditing ? localizations.save : localizations.add),
        ),
      ],
    );
  }
}
