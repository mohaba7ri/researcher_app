import '../../../core/database/app_database.dart';
import 'package:sqflite/sqflite.dart';

final class SettingsRepository {
  SettingsRepository(this._database);

  static const _geminiApiKey = 'gemini_api_key';
  final AppDatabase _database;

  Future<String> loadApiKey() async {
    final database = await _database.instance;
    final rows = await database.query(
      'settings',
      columns: ['value'],
      where: 'key = ?',
      whereArgs: [_geminiApiKey],
      limit: 1,
    );
    return rows.isEmpty ? '' : rows.first['value']! as String;
  }

  Future<void> saveApiKey(String value) async {
    final database = await _database.instance;
    await database.insert('settings', {
      'key': _geminiApiKey,
      'value': value.trim(),
    }, conflictAlgorithm: ConflictAlgorithm.replace);
  }
}
