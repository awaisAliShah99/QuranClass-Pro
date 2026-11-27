import 'package:path/path.dart' as path;
import 'package:sqflite/sqflite.dart';

abstract final class AppDatabase {
  static const int schemaVersion = 3;

  static Future<Database> open({
    DatabaseFactory? factory,
    String? filePath,
  }) async {
    final selectedFactory = factory ?? databaseFactory;
    final databasePath =
        filePath ??
        path.join(await selectedFactory.getDatabasesPath(), 'hifaz_tracker.db');

    return selectedFactory.openDatabase(
      databasePath,
      options: OpenDatabaseOptions(
        version: schemaVersion,
        onConfigure: (database) async {
          await database.execute('PRAGMA foreign_keys = ON');
        },
        onCreate: (database, _) async {
          await database.execute(
            'CREATE TABLE students ('
            'id INTEGER PRIMARY KEY AUTOINCREMENT, '
            'name TEXT NOT NULL, '
            'created_at INTEGER NOT NULL, '
            'updated_at INTEGER NOT NULL'
            ')',
          );
          await _createAttendanceTable(database);
          await _createFeesTable(database);
        },
        onUpgrade: (database, oldVersion, newVersion) async {
          if (oldVersion < 2) {
            await _createAttendanceTable(database);
          }
          if (oldVersion < 3) {
            await _createFeesTable(database);
          }
        },
      ),
    );
  }

  static Future<void> _createAttendanceTable(DatabaseExecutor database) async {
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
    await database.execute(
      'CREATE INDEX attendance_date_idx ON attendance(attendance_date)',
    );
  }

  static Future<void> _createFeesTable(DatabaseExecutor database) async {
    await database.execute(
      'CREATE TABLE fee_records ('
      'id INTEGER PRIMARY KEY AUTOINCREMENT, '
      'student_id INTEGER NOT NULL, '
      'fee_month TEXT NOT NULL, '
      'status TEXT NOT NULL CHECK (status IN (\'paid\', \'unpaid\')), '
      'created_at INTEGER NOT NULL, '
      'updated_at INTEGER NOT NULL, '
      'FOREIGN KEY (student_id) REFERENCES students(id) ON DELETE CASCADE, '
      'UNIQUE (student_id, fee_month)'
      ')',
    );
    await database.execute(
      'CREATE INDEX fee_month_idx ON fee_records(fee_month)',
    );
  }
}
