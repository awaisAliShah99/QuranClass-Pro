import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hifaz_tracker/core/database/app_database.dart';
import 'package:hifaz_tracker/features/fees/data/fee_repository.dart';
import 'package:hifaz_tracker/features/fees/domain/fee_record.dart';
import 'package:hifaz_tracker/features/students/data/student_repository.dart';
import 'package:path/path.dart' as path;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  setUpAll(sqfliteFfiInit);

  test(
    'saves, updates, and returns month-wise and student histories',
    () async {
      await _withDatabasePath((databasePath) async {
        final database = await AppDatabase.open(
          factory: databaseFactoryFfi,
          filePath: databasePath,
        );
        try {
          final students = StudentRepository(database);
          final fees = FeeRepository(database);
          final first = await students.insert('Ali');
          final second = await students.insert('Usman');
          final november = DateTime(2026, 11);
          final october = DateTime(2026, 10);

          final original = await fees.save(
            studentId: first.id,
            month: november,
            status: FeeStatus.unpaid,
          );
          final updated = await fees.save(
            studentId: first.id,
            month: november,
            status: FeeStatus.paid,
          );
          await fees.save(
            studentId: first.id,
            month: october,
            status: FeeStatus.paid,
          );
          await fees.save(
            studentId: second.id,
            month: november,
            status: FeeStatus.unpaid,
          );

          expect(updated.id, original.id);
          expect(updated.status, FeeStatus.paid);
          expect((await fees.getForMonth(november)).length, 2);
          expect(
            (await fees.getForStudent(first.id)).map((record) => record.status),
            [FeeStatus.paid, FeeStatus.paid],
          );

          await students.delete(first.id);
          expect(await fees.getForStudent(first.id), isEmpty);
        } finally {
          await database.close();
        }
      });
    },
  );

  test('version 2 migration preserves students and attendance', () async {
    await _withDatabasePath((databasePath) async {
      final versionTwo = await databaseFactoryFfi.openDatabase(
        databasePath,
        options: OpenDatabaseOptions(
          version: 2,
          onCreate: (database, _) async {
            await database.execute(
              'CREATE TABLE students ('
              'id INTEGER PRIMARY KEY AUTOINCREMENT, '
              'name TEXT NOT NULL, '
              'created_at INTEGER NOT NULL, '
              'updated_at INTEGER NOT NULL'
              ')',
            );
            await database.execute(
              'CREATE TABLE attendance ('
              'id INTEGER PRIMARY KEY AUTOINCREMENT, '
              'student_id INTEGER NOT NULL, '
              'attendance_date TEXT NOT NULL, '
              'status TEXT NOT NULL CHECK (status IN (\'present\', \'absent\', \'leave\')), '
              'created_at INTEGER NOT NULL, '
              'updated_at INTEGER NOT NULL, '
              'FOREIGN KEY (student_id) REFERENCES students(id) ON DELETE CASCADE, '
              'UNIQUE (student_id, attendance_date)'
              ')',
            );
          },
        ),
      );
      final studentId = await versionTwo.insert('students', {
        'name': 'Existing student',
        'created_at': 1,
        'updated_at': 1,
      });
      await versionTwo.insert('attendance', {
        'student_id': studentId,
        'attendance_date': '2026-11-27',
        'status': 'present',
        'created_at': 1,
        'updated_at': 1,
      });
      await versionTwo.close();

      final database = await AppDatabase.open(
        factory: databaseFactoryFfi,
        filePath: databasePath,
      );
      try {
        expect(
          (await StudentRepository(database).getAll()).single.name,
          'Existing student',
        );
        expect(await database.query('attendance'), hasLength(1));
        expect(await database.query('fee_records'), isEmpty);

        await expectLater(
          database.insert('fee_records', {
            'student_id': 999,
            'fee_month': '2026-11',
            'status': 'paid',
            'created_at': 1,
            'updated_at': 1,
          }),
          throwsA(isA<DatabaseException>()),
        );

        await FeeRepository(database).save(
          studentId: studentId,
          month: DateTime(2026, 11),
          status: FeeStatus.paid,
        );
        await expectLater(
          database.insert('fee_records', {
            'student_id': studentId,
            'fee_month': '2026-11',
            'status': 'unpaid',
            'created_at': 2,
            'updated_at': 2,
          }),
          throwsA(isA<DatabaseException>()),
        );

        await StudentRepository(database).delete(studentId);
        expect(await database.query('attendance'), isEmpty);
        expect(await database.query('fee_records'), isEmpty);
      } finally {
        await database.close();
      }
    });
  });
}

Future<void> _withDatabasePath(
  Future<void> Function(String databasePath) run,
) async {
  final directory = await Directory.systemTemp.createTemp(
    'hifaz_fee_repository_',
  );
  try {
    await run(path.join(directory.path, 'test.db'));
  } finally {
    await directory.delete(recursive: true);
  }
}
