import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'searches_notifier.dart';
import 'widgets/searches_view.dart';

final class HistoryPage extends ConsumerStatefulWidget {
  const HistoryPage({super.key});

  @override
  ConsumerState<HistoryPage> createState() => _HistoryPageState();
}

final class _HistoryPageState extends ConsumerState<HistoryPage> {
  final _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final searches = ref.watch(filteredHistoryProvider);
    final query = ref.watch(historySearchQueryProvider);
    return SafeArea(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 30, 24, 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text('السجل', style: Theme.of(context).textTheme.displaySmall),
                const SizedBox(height: 20),
                TextField(
                  controller: _searchController,
                  textInputAction: TextInputAction.search,
                  onChanged: ref
                      .read(historySearchQueryProvider.notifier)
                      .update,
                  decoration: InputDecoration(
                    hintText: 'ابحث في السجل…',
                    prefixIcon: const Icon(Icons.search_rounded),
                    suffixIcon: query.isEmpty
                        ? null
                        : IconButton(
                            tooltip: 'مسح البحث',
                            onPressed: () {
                              _searchController.clear();
                              ref
                                  .read(historySearchQueryProvider.notifier)
                                  .update('');
                            },
                            icon: const Icon(Icons.close_rounded),
                          ),
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          Expanded(
            child: searches.when(
              data: (items) => SearchesView(
                searches: items,
                emptyTitle: query.isEmpty ? 'السجل فارغ' : 'لا توجد نتائج',
                emptyBody: query.isEmpty
                    ? 'ستظهر أبحاثك المحفوظة هنا بترتيبها الزمني.'
                    : 'جرّب البحث بكلمات مختلفة.',
                showLeadingArrow: false,
                onDelete: ref.read(searchesProvider.notifier).delete,
              ),
              loading: () => const Center(
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
              error: (error, stackTrace) =>
                  const Center(child: Text('تعذّر تحميل السجل')),
            ),
          ),
        ],
      ),
    );
  }
}
