import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/database_provider.dart';
import '../data/settings_repository.dart';

final settingsRepositoryProvider = Provider<SettingsRepository>(
  (ref) => SettingsRepository(ref.watch(appDatabaseProvider)),
);

final apiKeyProvider = AsyncNotifierProvider<ApiKeyNotifier, String>(
  ApiKeyNotifier.new,
);

final class ApiKeyNotifier extends AsyncNotifier<String> {
  @override
  Future<String> build() => ref.watch(settingsRepositoryProvider).loadApiKey();

  Future<bool> save(String value) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      await ref.read(settingsRepositoryProvider).saveApiKey(value);
      return value.trim();
    });
    return !state.hasError;
  }
}
