import '../../../core/database/app_database.dart';
import 'search_entry.dart';

final class SearchRepository {
  SearchRepository(this._database);

  final AppDatabase _database;

  Future<List<SearchEntry>> all() async {
    final database = await _database.instance;
    final rows = await database.query('searches', orderBy: 'created_at DESC');
    return rows.map(SearchEntry.fromMap).toList(growable: false);
  }

  Future<SearchEntry> add({
    required String title,
    required String description,
    required String result,
    required ResearchLength researchLength,
  }) async {
    final database = await _database.instance;
    final createdAt = DateTime.now();
    final id = await database.insert('searches', {
      'title': title.trim(),
      'description': description.trim(),
      'result': result,
      'research_length': researchLength.databaseValue,
      'created_at': createdAt.millisecondsSinceEpoch,
    });
    return SearchEntry(
      id: id,
      title: title.trim(),
      description: description.trim(),
      result: result,
      researchLength: researchLength,
      createdAt: createdAt,
    );
  }

  Future<SearchEntry> updateResult(SearchEntry entry, String result) async {
    final database = await _database.instance;
    final affectedRows = await database.update(
      'searches',
      {'result': result},
      where: 'id = ?',
      whereArgs: [entry.id],
    );
    if (affectedRows != 1) {
      throw StateError('Search result ${entry.id} was not found.');
    }
    return entry.copyWith(result: result);
  }

  Future<void> delete(int id) async {
    final database = await _database.instance;
    final affectedRows = await database.delete(
      'searches',
      where: 'id = ?',
      whereArgs: [id],
    );
    if (affectedRows != 1) {
      throw StateError('Search $id was not found.');
    }
  }
}
