import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hifaz_tracker/core/database/app_database.dart';
import 'package:hifaz_tracker/features/attendance/data/attendance_repository.dart';
import 'package:hifaz_tracker/features/attendance/domain/attendance.dart';
import 'package:hifaz_tracker/features/students/data/student_repository.dart';
import 'package:path/path.dart' as path;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  setUpAll(sqfliteFfiInit);

  test(
    'repository saves, updates, and returns individual student history',
    () async {
      await _withDatabasePath((databasePath) async {
        final database = await AppDatabase.open(
          factory: databaseFactoryFfi,
          filePath: databasePath,
        );
        try {
          final students = StudentRepository(database);
          final attendance = AttendanceRepository(database);
          final firstStudent = await students.insert('Ali');
          final secondStudent = await students.insert('Usman');
          final dayOne = DateTime(2026, 11, 26);
          final dayTwo = DateTime(2026, 11, 27);

          final original = await attendance.save(
            studentId: firstStudent.id,
            date: dayOne,
            status: AttendanceStatus.present,
          );
          final updated = await attendance.save(
            studentId: firstStudent.id,
            date: dayOne,
            status: AttendanceStatus.absent,
          );
          await attendance.save(
            studentId: firstStudent.id,
            date: dayTwo,
            status: AttendanceStatus.leave,
          );
          await attendance.save(
            studentId: secondStudent.id,
            date: dayOne,
            status: AttendanceStatus.leave,
          );

          expect(updated.id, original.id);
          expect(updated.status, AttendanceStatus.absent);
          expect((await attendance.getForDate(dayOne)).length, 2);
          expect(
            (await attendance.getForStudent(firstStudent.id))
                .map((record) => record.status),
            [AttendanceStatus.leave, AttendanceStatus.absent],
          );
        } finally {
          await database.close();
        }
      });
    },
  );

  test(
    'version 1 migration preserves students and enforces attendance keys',
    () async {
      await _withDatabasePath((databasePath) async {
        final versionOne = await databaseFactoryFfi.openDatabase(
          databasePath,
          options: OpenDatabaseOptions(
            version: 1,
            onCreate: (database, _) async {
              await database.execute(
                'CREATE TABLE students ('
                'id INTEGER PRIMARY KEY AUTOINCREMENT, '
                'name TEXT NOT NULL, '
                'created_at INTEGER NOT NULL, '
                'updated_at INTEGER NOT NULL'
                ')',
              );
            },
          ),
        );
        await versionOne.insert('students', {
          'name': 'Existing student',
          'created_at': 1,
          'updated_at': 1,
        });
        await versionOne.close();

        final database = await AppDatabase.open(
          factory: databaseFactoryFfi,
          filePath: databasePath,
        );
        try {
          final migratedStudents = await StudentRepository(database).getAll();
          expect(migratedStudents.map((student) => student.name), [
            'Existing student',
          ]);
          expect(
            (await database.rawQuery('PRAGMA foreign_keys'))
                .single['foreign_keys'],
            1,
          );
          expect(await database.query('attendance'), isEmpty);

          await expectLater(
            database.insert('attendance', {
              'student_id': 999,
              'attendance_date': '2026-11-27',
              'status': 'present',
              'created_at': 1,
              'updated_at': 1,
            }),
            throwsA(isA<DatabaseException>()),
          );

          final student = migratedStudents.single;
          await AttendanceRepository(database).save(
            studentId: student.id,
            date: DateTime(2026, 11, 27),
            status: AttendanceStatus.present,
          );
          await expectLater(
            database.insert('attendance', {
              'student_id': student.id,
              'attendance_date': '2026-11-27',
              'status': 'absent',
              'created_at': 2,
              'updated_at': 2,
            }),
            throwsA(isA<DatabaseException>()),
          );
          await StudentRepository(database).delete(student.id);
          expect(await database.query('attendance'), isEmpty);
        } finally {
          await database.close();
        }
      });
    },
  );
}

Future<void> _withDatabasePath(
  Future<void> Function(String databasePath) run,
) async {
  final directory = await Directory.systemTemp.createTemp(
    'hifaz_attendance_repository_',
  );
  try {
    await run(path.join(directory.path, 'test.db'));
  } finally {
    await directory.delete(recursive: true);
  }
}
