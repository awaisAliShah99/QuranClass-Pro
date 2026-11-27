import 'package:path/path.dart' as path;
import 'package:sqflite/sqflite.dart';

abstract final class AppDatabase {
  static const int schemaVersion = 1;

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
  }
}
