import 'package:flutter/material.dart';
import 'package:flutter_markdown/flutter_markdown.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/theme/app_theme.dart';
import '../../pdf_export/ui/pdf_designer_page.dart';
import '../data/gemini_research_service.dart';
import '../data/search_entry.dart';
import 'edit_result_page.dart';
import 'searches_notifier.dart';

final class ResearchResultPage extends ConsumerStatefulWidget {
  const ResearchResultPage({super.key, required this.entry});

  final SearchEntry entry;

  @override
  ConsumerState<ResearchResultPage> createState() => _ResearchResultPageState();
}

final class _ResearchResultPageState extends ConsumerState<ResearchResultPage> {
  late SearchEntry _entry;

  @override
  void initState() {
    super.initState();
    _entry = widget.entry;
  }

  Future<void> _edit() async {
    final updated = await Navigator.of(context).push<SearchEntry>(
      MaterialPageRoute<SearchEntry>(
        builder: (_) => EditResultPage(entry: _entry),
      ),
    );
    if (mounted && updated != null) setState(() => _entry = updated);
  }

  Future<void> _redo() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('إعادة البحث؟'),
        content: const Text(
          'سيجري Gemini بحثاً جديداً، وستُستبدل النتيجة الحالية بعد نجاحه.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('إلغاء'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('إعادة البحث'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    try {
      final updated = await ref
          .read(researchRequestProvider.notifier)
          .redo(_entry);
      if (!mounted) return;
      setState(() => _entry = updated);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('تم تحديث نتيجة البحث وحفظها.')),
      );
    } on GeminiResearchException catch (error) {
      if (!mounted) return;
      _showError(error.message);
    } on Object {
      if (!mounted) return;
      _showError('تعذّرت إعادة البحث. بقيت النتيجة السابقة محفوظة.');
    }
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final loading = ref.watch(researchRequestProvider).isLoading;
    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppTheme.background,
        elevation: 0,
        title: const Text('نتيجة البحث'),
        actions: [
          IconButton(
            tooltip: 'إنشاء ملف PDF',
            onPressed: loading
                ? null
                : () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => PdfDesignerPage(entry: _entry),
                    ),
                  ),
            icon: const Icon(Icons.picture_as_pdf_outlined),
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            if (loading) const LinearProgressIndicator(minHeight: 2),
            Expanded(
              child: Markdown(
                padding: const EdgeInsets.fromLTRB(24, 20, 24, 48),
                selectable: true,
                data: '# ${_entry.title}\n\n${_entry.result}',
                onTapLink: (text, href, title) async {
                  if (href case final href?) {
                    await launchUrl(
                      Uri.parse(href),
                      mode: LaunchMode.externalApplication,
                    );
                  }
                },
                styleSheet: MarkdownStyleSheet.fromTheme(Theme.of(context))
                    .copyWith(
                      h1: Theme.of(context).textTheme.displaySmall,
                      h2: Theme.of(context).textTheme.headlineSmall,
                      h3: Theme.of(context).textTheme.titleMedium,
                      p: Theme.of(context).textTheme.bodyLarge,
                      listBullet: Theme.of(context).textTheme.bodyLarge,
                      blockquoteDecoration: const BoxDecoration(
                        border: Border(
                          right: BorderSide(color: AppTheme.accent, width: 3),
                        ),
                      ),
                      blockquotePadding: const EdgeInsets.only(right: 16),
                      horizontalRuleDecoration: const BoxDecoration(
                        border: Border(top: BorderSide(color: AppTheme.line)),
                      ),
                      a: const TextStyle(
                        color: AppTheme.accent,
                        decoration: TextDecoration.underline,
                      ),
                    ),
              ),
            ),
            DecoratedBox(
              decoration: const BoxDecoration(
                color: AppTheme.background,
                border: Border(top: BorderSide(color: AppTheme.line)),
              ),
              child: SafeArea(
                top: false,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: loading ? null : _edit,
                          icon: const Icon(Icons.edit_outlined),
                          label: const Text('تعديل النتيجة'),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: FilledButton.icon(
                          onPressed: loading ? null : _redo,
                          icon: loading
                              ? const SizedBox.square(
                                  dimension: 18,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Colors.white,
                                  ),
                                )
                              : const Icon(Icons.refresh_rounded),
                          label: Text(loading ? 'جارٍ البحث…' : 'إعادة البحث'),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
