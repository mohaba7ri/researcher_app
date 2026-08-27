import 'package:path/path.dart' as path;
import 'package:sqflite/sqflite.dart';

final class AppDatabase {
  Database? _database;

  Future<Database> get instance async {
    if (_database case final database?) return database;
    final databasePath = path.join(
      await getDatabasesPath(),
      'researcher.sqlite',
    );
    return _database = await openDatabase(
      databasePath,
      version: 2,
      onCreate: (database, version) async {
        await database.execute('''
          CREATE TABLE searches(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            title TEXT NOT NULL,
            description TEXT NOT NULL,
            result TEXT NOT NULL DEFAULT '',
            research_length TEXT NOT NULL DEFAULT 'medium',
            created_at INTEGER NOT NULL
          )
        ''');
        await database.execute('''
          CREATE TABLE settings(
            key TEXT PRIMARY KEY,
            value TEXT NOT NULL
          )
        ''');
      },
      onUpgrade: (database, oldVersion, newVersion) async {
        if (oldVersion < 2) {
          await database.execute(
            "ALTER TABLE searches ADD COLUMN result TEXT NOT NULL DEFAULT ''",
          );
          await database.execute(
            "ALTER TABLE searches ADD COLUMN research_length TEXT NOT NULL DEFAULT 'medium'",
          );
        }
      },
    );
  }
}
