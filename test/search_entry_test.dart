import 'package:flutter_test/flutter_test.dart';
import 'package:researcher/features/research/data/search_entry.dart';

void main() {
  test('creates a search entry from a database row', () {
    final entry = SearchEntry.fromMap({
      'id': 7,
      'title': 'عنوان',
      'description': 'وصف',
      'result': 'نتيجة',
      'research_length': 'long',
      'created_at': 1000,
    });

    expect(entry.id, 7);
    expect(entry.title, 'عنوان');
    expect(entry.description, 'وصف');
    expect(entry.result, 'نتيجة');
    expect(entry.researchLength, ResearchLength.long);
    expect(entry.createdAt.millisecondsSinceEpoch, 1000);
  });
}
