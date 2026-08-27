import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_theme.dart';
import '../data/gemini_research_service.dart';
import '../data/search_entry.dart';
import 'research_result_page.dart';
import 'searches_notifier.dart';

final class AddSearchPage extends ConsumerStatefulWidget {
  const AddSearchPage({super.key});

  @override
  ConsumerState<AddSearchPage> createState() => _AddSearchPageState();
}

final class _AddSearchPageState extends ConsumerState<AddSearchPage> {
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  ResearchLength _length = ResearchLength.medium;
  bool _showValidation = false;

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _startResearch() async {
    final title = _titleController.text.trim();
    final description = _descriptionController.text.trim();
    if (title.isEmpty || description.isEmpty) {
      setState(() => _showValidation = true);
      return;
    }
    FocusScope.of(context).unfocus();
    try {
      final entry = await ref
          .read(researchRequestProvider.notifier)
          .start(title: title, description: description, length: _length);
      if (!mounted) return;
      await Navigator.of(context).pushReplacement(
        MaterialPageRoute<void>(
          builder: (_) => ResearchResultPage(entry: entry),
        ),
      );
    } on GeminiResearchException catch (error) {
      if (!mounted) return;
      _showError(error.message);
    } on Object {
      if (!mounted) return;
      _showError('حدث خطأ غير متوقع. تحقق من اتصالك وحاول مجدداً.');
    }
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final request = ref.watch(researchRequestProvider);
    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppTheme.background,
        elevation: 0,
        leading: IconButton(
          tooltip: 'رجوع',
          onPressed: request.isLoading
              ? null
              : () => Navigator.of(context).pop(),
          icon: const Icon(Icons.arrow_forward_ios_rounded, size: 20),
        ),
        title: const Text('بحث جديد'),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(24, 20, 24, 32),
                children: [
                  Text(
                    'ما الذي تريد بحثه؟',
                    style: Theme.of(context).textTheme.displaySmall,
                  ),
                  const SizedBox(height: 32),
                  TextField(
                    controller: _titleController,
                    enabled: !request.isLoading,
                    autofocus: true,
                    textInputAction: TextInputAction.next,
                    decoration: InputDecoration(
                      labelText: 'العنوان',
                      hintText: 'مثال: مستقبل الطاقة الشمسية',
                      errorText:
                          _showValidation &&
                              _titleController.text.trim().isEmpty
                          ? 'أدخل عنوان البحث'
                          : null,
                    ),
                  ),
                  const SizedBox(height: 20),
                  TextField(
                    controller: _descriptionController,
                    enabled: !request.isLoading,
                    minLines: 4,
                    maxLines: 8,
                    decoration: InputDecoration(
                      labelText: 'التفاصيل',
                      hintText:
                          'ما الجوانب والأسئلة التي تريد من البحث تغطيتها؟',
                      alignLabelWithHint: true,
                      errorText:
                          _showValidation &&
                              _descriptionController.text.trim().isEmpty
                          ? 'أدخل تفاصيل البحث'
                          : null,
                    ),
                  ),
                  const SizedBox(height: 28),
                  Text(
                    'طول البحث',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 12),
                  SegmentedButton<ResearchLength>(
                    segments: [
                      for (final length in ResearchLength.values)
                        ButtonSegment(
                          value: length,
                          label: Text(length.arabicLabel),
                        ),
                    ],
                    selected: {_length},
                    showSelectedIcon: false,
                    onSelectionChanged: request.isLoading
                        ? null
                        : (selection) =>
                              setState(() => _length = selection.first),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    _length.instruction,
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  if (request.isLoading) ...[
                    const SizedBox(height: 32),
                    const LinearProgressIndicator(minHeight: 2),
                    const SizedBox(height: 12),
                    Text(
                      'يبحث Gemini في المصادر ويجمع النتيجة… قد يستغرق ذلك قليلاً.',
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ],
                ],
              ),
            ),
            DecoratedBox(
              decoration: const BoxDecoration(
                border: Border(top: BorderSide(color: AppTheme.line)),
              ),
              child: SafeArea(
                top: false,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: request.isLoading ? null : _startResearch,
                      style: FilledButton.styleFrom(
                        elevation: 0,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                      ),
                      icon: request.isLoading
                          ? const SizedBox.square(
                              dimension: 19,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : const Icon(Icons.auto_awesome_rounded),
                      label: Text(
                        request.isLoading ? 'جارٍ البحث…' : 'ابدأ البحث',
                      ),
                    ),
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
