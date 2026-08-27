import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_theme.dart';
import '../data/gemini_research_service.dart';
import '../data/search_entry.dart';
import 'searches_notifier.dart';

final class EditResultPage extends ConsumerStatefulWidget {
  const EditResultPage({super.key, required this.entry});

  final SearchEntry entry;

  @override
  ConsumerState<EditResultPage> createState() => _EditResultPageState();
}

final class _EditResultPageState extends ConsumerState<EditResultPage> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.entry.result);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    try {
      final updated = await ref
          .read(researchRequestProvider.notifier)
          .saveEdit(widget.entry, _controller.text);
      if (mounted) Navigator.of(context).pop(updated);
    } on GeminiResearchException catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(error.message)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final saving = ref.watch(researchRequestProvider).isLoading;
    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppTheme.background,
        title: const Text('تعديل النتيجة'),
        actions: [
          TextButton(
            onPressed: saving ? null : _save,
            child: saving
                ? const SizedBox.square(
                    dimension: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Text('حفظ'),
          ),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
          child: TextField(
            controller: _controller,
            enabled: !saving,
            expands: true,
            maxLines: null,
            minLines: null,
            textAlignVertical: TextAlignVertical.top,
            decoration: const InputDecoration(
              hintText: 'اكتب نتيجة البحث…',
              alignLabelWithHint: true,
            ),
          ),
        ),
      ),
    );
  }
}
