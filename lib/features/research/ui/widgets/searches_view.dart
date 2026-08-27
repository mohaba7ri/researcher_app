import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';
import '../../data/search_entry.dart';
import '../research_result_page.dart';
import 'search_row.dart';

final class SearchesView extends StatelessWidget {
  const SearchesView({
    super.key,
    required this.searches,
    required this.emptyTitle,
    required this.emptyBody,
    this.showLeadingArrow = true,
    this.onDelete,
  });

  final List<SearchEntry> searches;
  final String emptyTitle;
  final String emptyBody;
  final bool showLeadingArrow;
  final Future<void> Function(SearchEntry entry)? onDelete;

  Future<void> _confirmDelete(BuildContext context, SearchEntry entry) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('حذف البحث؟'),
        content: Text('سيتم حذف «${entry.title}» ونتيجته المحفوظة نهائيًا.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('إلغاء'),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            style: TextButton.styleFrom(
              foregroundColor: Theme.of(dialogContext).colorScheme.error,
            ),
            child: const Text('حذف'),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;

    try {
      await onDelete!(entry);
      if (!context.mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('تم حذف البحث')));
    } on Object {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('تعذّر حذف البحث، حاول مرة أخرى.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    if (searches.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.manage_search_rounded,
                size: 44,
                color: AppTheme.muted,
              ),
              const SizedBox(height: 16),
              Text(emptyTitle, style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 6),
              Text(
                emptyBody,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            ],
          ),
        ),
      );
    }
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(24, 12, 24, 24),
      itemCount: searches.length,
      separatorBuilder: (context, index) => const SizedBox(height: 12),
      itemBuilder: (context, index) => SearchRow(
        entry: searches[index],
        showLeadingArrow: showLeadingArrow,
        onLongPress: onDelete == null
            ? null
            : () => _confirmDelete(context, searches[index]),
        onTap: searches[index].result.isEmpty
            ? null
            : () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => ResearchResultPage(entry: searches[index]),
                ),
              ),
      ),
    );
  }
}
