import 'dart:convert';

import 'package:http/http.dart' as http;

import 'search_entry.dart';

final class GeminiResearchException implements Exception {
  const GeminiResearchException(this.message);

  final String message;

  @override
  String toString() => message;
}

final class GeminiResearchService {
  GeminiResearchService({http.Client? client})
    : _client = client ?? http.Client();

  final http.Client _client;

  Future<String> research({
    required String apiKey,
    required String title,
    required String description,
    required ResearchLength length,
  }) async {
    final uri = Uri.parse(
      'https://generativelanguage.googleapis.com/v1beta/interactions',
    );
    final response = await _client
        .post(
          uri,
          headers: {
            'Content-Type': 'application/json',
            'x-goog-api-key': apiKey,
          },
          body: jsonEncode({
            'model': 'gemini-3.7-flash',
            'input': _prompt(title, description, length),
            'tools': [
              {'type': 'google_search'},
            ],
          }),
        )
        .timeout(const Duration(minutes: 3));

    final body = jsonDecode(response.body) as Map<String, dynamic>;
    if (response.statusCode < 200 || response.statusCode >= 300) {
      final error = body['error'] as Map<String, dynamic>?;
      throw GeminiResearchException(
        (error?['message'] as String?) ?? 'تعذّر الاتصال بخدمة Gemini.',
      );
    }

    final steps = (body['steps'] as List<dynamic>? ?? const [])
        .whereType<Map<String, dynamic>>();
    final outputSteps = steps.where((step) => step['type'] == 'model_output');
    final textParts = <String>[];
    final citations = <({String title, String url})>[];
    for (final step in outputSteps) {
      final content = (step['content'] as List<dynamic>? ?? const [])
          .whereType<Map<String, dynamic>>();
      for (final part in content) {
        if (part['text'] case final String text when text.trim().isNotEmpty) {
          textParts.add(text.trim());
        }
        final annotations = (part['annotations'] as List<dynamic>? ?? const [])
            .whereType<Map<String, dynamic>>();
        for (final annotation in annotations) {
          final url = annotation['url'];
          if (annotation['type'] == 'url_citation' && url is String) {
            citations.add((
              title: (annotation['title'] as String?) ?? url,
              url: url,
            ));
          }
        }
      }
    }
    if (textParts.isEmpty) {
      throw const GeminiResearchException('لم يُرجع Gemini نتيجة مكتملة.');
    }
    final uniqueCitations = <String, String>{
      for (final citation in citations) citation.url: citation.title,
    };
    final sources = uniqueCitations.isEmpty
        ? ''
        : '\n\n## المصادر\n${uniqueCitations.entries.map((item) => '- [${item.value}](${item.key})').join('\n')}';
    return '${textParts.join('\n\n')}$sources';
  }

  String _prompt(String title, String description, ResearchLength length) =>
      '''
أنت باحث عربي محترف. نفّذ بحثاً معمقاً وموثقاً باستخدام بحث Google.

موضوع البحث: $title
تفاصيل طلب المستخدم: $description
الطول المطلوب: ${length.instruction}

اكتب النتيجة بالعربية الفصحى الواضحة بصيغة Markdown. ابدأ بملخص تنفيذي، ثم نظّم البحث إلى عناوين واضحة ونقاط عملية. قارن الآراء والحقائق عند الحاجة، اذكر الأرقام والتواريخ بدقة، ميّز بين الحقائق والاستنتاجات، واختم بأهم النتائج. لا تخترع مراجع أو روابط، واعتمد على مصادر حديثة وموثوقة ومتنوعة.
''';
}
