import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/database_provider.dart';
import '../data/search_entry.dart';
import '../data/gemini_research_service.dart';
import '../data/search_repository.dart';
import '../../settings/ui/settings_notifier.dart';

final searchRepositoryProvider = Provider<SearchRepository>(
  (ref) => SearchRepository(ref.watch(appDatabaseProvider)),
);

final geminiResearchServiceProvider = Provider<GeminiResearchService>(
  (ref) => GeminiResearchService(),
);

final searchesProvider =
    AsyncNotifierProvider<SearchesNotifier, List<SearchEntry>>(
      SearchesNotifier.new,
    );

final historySearchQueryProvider =
    NotifierProvider<HistorySearchQueryNotifier, String>(
      HistorySearchQueryNotifier.new,
    );

final filteredHistoryProvider = Provider<AsyncValue<List<SearchEntry>>>((ref) {
  final query = ref.watch(historySearchQueryProvider).trim().toLowerCase();
  return ref.watch(searchesProvider).whenData((items) {
    if (query.isEmpty) return items;
    return items
        .where(
          (item) =>
              item.title.toLowerCase().contains(query) ||
              item.description.toLowerCase().contains(query),
        )
        .toList(growable: false);
  });
});

final researchRequestProvider =
    AsyncNotifierProvider<ResearchRequestNotifier, SearchEntry?>(
      ResearchRequestNotifier.new,
    );

final class HistorySearchQueryNotifier extends Notifier<String> {
  @override
  String build() => '';

  void update(String value) => state = value;
}

final class ResearchRequestNotifier extends AsyncNotifier<SearchEntry?> {
  @override
  Future<SearchEntry?> build() async => null;

  Future<SearchEntry> start({
    required String title,
    required String description,
    required ResearchLength length,
  }) async {
    state = const AsyncLoading();
    try {
      final apiKey = await ref.read(settingsRepositoryProvider).loadApiKey();
      if (apiKey.trim().isEmpty) {
        throw const GeminiResearchException(
          'أضف مفتاح Gemini API من صفحة الإعدادات أولاً.',
        );
      }
      final result = await ref
          .read(geminiResearchServiceProvider)
          .research(
            apiKey: apiKey,
            title: title,
            description: description,
            length: length,
          );
      final entry = await ref
          .read(searchRepositoryProvider)
          .add(
            title: title,
            description: description,
            result: result,
            researchLength: length,
          );
      state = AsyncData(entry);
      ref.invalidate(searchesProvider);
      return entry;
    } on Object catch (error, stackTrace) {
      state = AsyncError(error, stackTrace);
      rethrow;
    }
  }

  Future<SearchEntry> saveEdit(SearchEntry entry, String result) async {
    final trimmedResult = result.trim();
    if (trimmedResult.isEmpty) {
      throw const GeminiResearchException('لا يمكن حفظ نتيجة فارغة.');
    }
    state = const AsyncLoading();
    try {
      final updated = await ref
          .read(searchRepositoryProvider)
          .updateResult(entry, trimmedResult);
      state = AsyncData(updated);
      ref.invalidate(searchesProvider);
      return updated;
    } on Object catch (error, stackTrace) {
      state = AsyncError(error, stackTrace);
      rethrow;
    }
  }

  Future<SearchEntry> redo(SearchEntry entry) async {
    state = const AsyncLoading();
    try {
      final apiKey = await ref.read(settingsRepositoryProvider).loadApiKey();
      if (apiKey.trim().isEmpty) {
        throw const GeminiResearchException(
          'أضف مفتاح Gemini API من صفحة الإعدادات أولاً.',
        );
      }
      final result = await ref
          .read(geminiResearchServiceProvider)
          .research(
            apiKey: apiKey,
            title: entry.title,
            description: entry.description,
            length: entry.researchLength,
          );
      final updated = await ref
          .read(searchRepositoryProvider)
          .updateResult(entry, result);
      state = AsyncData(updated);
      ref.invalidate(searchesProvider);
      return updated;
    } on Object catch (error, stackTrace) {
      state = AsyncError(error, stackTrace);
      rethrow;
    }
  }
}

final class SearchesNotifier extends AsyncNotifier<List<SearchEntry>> {
  @override
  Future<List<SearchEntry>> build() =>
      ref.watch(searchRepositoryProvider).all();

  Future<void> delete(SearchEntry entry) async {
    final currentItems = state.value;
    await ref.read(searchRepositoryProvider).delete(entry.id);
    if (currentItems == null) {
      ref.invalidateSelf();
      return;
    }
    state = AsyncData(
      currentItems.where((item) => item.id != entry.id).toList(growable: false),
    );
  }
}
