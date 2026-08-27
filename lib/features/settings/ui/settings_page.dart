import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_theme.dart';
import 'settings_notifier.dart';

final class SettingsPage extends ConsumerStatefulWidget {
  const SettingsPage({super.key});

  @override
  ConsumerState<SettingsPage> createState() => _SettingsPageState();
}

final class _SettingsPageState extends ConsumerState<SettingsPage> {
  final _controller = TextEditingController();
  bool _obscure = true;
  bool _initialized = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final saved = await ref
        .read(apiKeyProvider.notifier)
        .save(_controller.text);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(saved ? 'تم حفظ مفتاح Gemini' : 'تعذّر حفظ المفتاح'),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final apiKey = ref.watch(apiKeyProvider);
    final value = apiKey.value;
    if (!_initialized && value != null) {
      _controller.text = value;
      _initialized = true;
    }
    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(24, 30, 24, 40),
        children: [
          Text('الإعدادات', style: Theme.of(context).textTheme.displaySmall),
          const SizedBox(height: 10),
          Text(
            'إعدادات الاتصال والخصوصية.',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: 34),
          const Divider(height: 1),
          const SizedBox(height: 28),
          Text('Gemini API', style: Theme.of(context).textTheme.headlineSmall),
          const SizedBox(height: 8),
          Text(
            'يُحفظ المفتاح محلياً على هذا الجهاز داخل قاعدة البيانات.',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: 20),
          TextField(
            controller: _controller,
            obscureText: _obscure,
            textDirection: TextDirection.ltr,
            decoration: InputDecoration(
              labelText: 'مفتاح Gemini API',
              hintText: 'AIza…',
              suffixIcon: IconButton(
                tooltip: _obscure ? 'إظهار المفتاح' : 'إخفاء المفتاح',
                onPressed: () => setState(() => _obscure = !_obscure),
                icon: Icon(
                  _obscure
                      ? Icons.visibility_outlined
                      : Icons.visibility_off_outlined,
                ),
              ),
            ),
          ),
          const SizedBox(height: 24),
          Align(
            alignment: Alignment.centerLeft,
            child: FilledButton(
              onPressed: apiKey.isLoading ? null : _save,
              style: FilledButton.styleFrom(
                elevation: 0,
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 14,
                ),
              ),
              child: apiKey.isLoading
                  ? const SizedBox.square(
                      dimension: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Text('حفظ المفتاح'),
            ),
          ),
          const SizedBox(height: 42),
          const Divider(height: 1, color: AppTheme.line),
          const SizedBox(height: 18),
          const Text(
            'باحث  •  الإصدار 1.0',
            style: TextStyle(color: AppTheme.muted, fontSize: 13),
          ),
        ],
      ),
    );
  }
}
