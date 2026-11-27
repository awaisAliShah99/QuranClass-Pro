import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hifaz_tracker/core/database/app_database.dart';
import 'package:hifaz_tracker/features/attendance/data/attendance_repository.dart';
import 'package:hifaz_tracker/features/attendance/domain/attendance.dart';
import 'package:hifaz_tracker/features/attendance/presentation/state/attendance_controller.dart';
import 'package:hifaz_tracker/features/students/data/student_repository.dart';
import 'package:path/path.dart' as path;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  setUpAll(sqfliteFfiInit);

  test(
    'selecting dates loads saved statuses and edits without duplicates',
    () async {
      final directory = await Directory.systemTemp.createTemp(
        'hifaz_attendance_controller_',
      );
      try {
        final database = await AppDatabase.open(
          factory: databaseFactoryFfi,
          filePath: path.join(directory.path, 'test.db'),
        );
        try {
          final student = await StudentRepository(database).insert('Ali');
          final repository = AttendanceRepository(database);
          final controller = AttendanceController(repository);
          final today = dateOnly(DateTime.now());
          final previousDate = today.subtract(const Duration(days: 1));

          expect(controller.selectedDate, today);
          await controller.selectDate(today);
          expect(controller.statuses, isEmpty);
          expect(
            await controller.saveStatus(student.id, AttendanceStatus.present),
            isTrue,
          );

          await controller.selectDate(previousDate);
          expect(controller.statuses, isEmpty);
          expect(
            await controller.saveStatus(student.id, AttendanceStatus.leave),
            isTrue,
          );

          await controller.selectDate(today);
          expect(controller.statuses[student.id], AttendanceStatus.present);
          await controller.selectDate(previousDate);
          expect(controller.statuses[student.id], AttendanceStatus.leave);
          expect(
            await controller.saveStatus(student.id, AttendanceStatus.absent),
            isTrue,
          );

          final history = await repository.getForStudent(student.id);
          expect(history, hasLength(2));
          expect(history.map((record) => record.status), [
            AttendanceStatus.present,
            AttendanceStatus.absent,
          ]);
          expect(await repository.getForDate(previousDate), hasLength(1));
        } finally {
          await database.close();
        }
      } finally {
        await directory.delete(recursive: true);
      }
    },
  );
}
