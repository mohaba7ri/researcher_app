import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_theme.dart';
import 'add_search_page.dart';
import 'searches_notifier.dart';
import 'widgets/searches_view.dart';

final class HomePage extends ConsumerWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final searches = ref.watch(searchesProvider);
    return SafeArea(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 30, 24, 22),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'باحث',
                        style: Theme.of(context).textTheme.displaySmall,
                      ),
                      const SizedBox(height: 5),
                      Text(
                        'حوّل فضولك إلى معرفة.',
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                    ],
                  ),
                ),
                Semantics(
                  label: 'إضافة بحث جديد',
                  button: true,
                  child: FilledButton.icon(
                    onPressed: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => const AddSearchPage(),
                      ),
                    ),
                    style: FilledButton.styleFrom(
                      elevation: 0,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 17,
                        vertical: 13,
                      ),
                    ),
                    icon: const Icon(Icons.add_rounded, size: 20),
                    label: const Text('بحث جديد'),
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 24, 24, 4),
            child: Text(
              'أحدث الأبحاث',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
          ),
          Expanded(
            child: searches.when(
              data: (items) => SearchesView(
                searches: items.take(3).toList(growable: false),
                showLeadingArrow: false,
                emptyTitle: 'ابدأ أول بحث لك',
                emptyBody: 'أضف عنواناً ووصفاً وسنحتفظ به هنا.',
              ),
              loading: () => const Center(
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
              error: (error, stackTrace) => const _LoadError(),
            ),
          ),
        ],
      ),
    );
  }
}

final class _LoadError extends StatelessWidget {
  const _LoadError();

  @override
  Widget build(BuildContext context) => Center(
    child: Text(
      'تعذّر تحميل الأبحاث',
      style: Theme.of(
        context,
      ).textTheme.bodyLarge?.copyWith(color: AppTheme.muted),
    ),
  );
}
