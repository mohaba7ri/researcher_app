final class SearchEntry {
  const SearchEntry({
    required this.id,
    required this.title,
    required this.description,
    required this.result,
    required this.researchLength,
    required this.createdAt,
  });

  final int id;
  final String title;
  final String description;
  final String result;
  final ResearchLength researchLength;
  final DateTime createdAt;

  factory SearchEntry.fromMap(Map<String, Object?> map) => SearchEntry(
    id: map['id']! as int,
    title: map['title']! as String,
    description: map['description']! as String,
    result: (map['result'] as String?) ?? '',
    researchLength: ResearchLength.fromDatabase(
      (map['research_length'] as String?) ?? 'medium',
    ),
    createdAt: DateTime.fromMillisecondsSinceEpoch(map['created_at']! as int),
  );

  SearchEntry copyWith({String? result}) => SearchEntry(
    id: id,
    title: title,
    description: description,
    result: result ?? this.result,
    researchLength: researchLength,
    createdAt: createdAt,
  );
}

enum ResearchLength {
  short('short', 'قصير', 'ملخص مركز من 500 إلى 700 كلمة'),
  medium('medium', 'متوسط', 'بحث متوازن من 1000 إلى 1400 كلمة'),
  long('long', 'طويل', 'بحث متعمق من 2000 إلى 2600 كلمة');

  const ResearchLength(this.databaseValue, this.arabicLabel, this.instruction);

  final String databaseValue;
  final String arabicLabel;
  final String instruction;

  static ResearchLength fromDatabase(String value) => values.firstWhere(
    (length) => length.databaseValue == value,
    orElse: () => medium,
  );
}
