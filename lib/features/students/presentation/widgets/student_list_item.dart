import 'package:flutter/material.dart';

import 'package:hifaz_tracker/features/students/domain/student.dart';

class StudentListItem extends StatelessWidget {
  const StudentListItem({
    required this.student,
    required this.onEdit,
    required this.onDelete,
    super.key,
  });

  final Student student;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Card(
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: colors.primary.withValues(alpha: 0.12),
          foregroundColor: colors.primary,
          child: const Icon(Icons.person_outline),
        ),
        title: Text(student.name),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              key: ValueKey('studentEditButton-${student.id}'),
              tooltip: 'Edit ${student.name}',
              onPressed: onEdit,
              icon: const Icon(Icons.edit_outlined),
            ),
            IconButton(
              key: ValueKey('studentDeleteButton-${student.id}'),
              tooltip: 'Delete ${student.name}',
              onPressed: onDelete,
              icon: Icon(Icons.delete_outline, color: colors.error),
            ),
          ],
        ),
      ),
    );
  }
}
