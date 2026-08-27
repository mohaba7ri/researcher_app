import 'package:flutter_test/flutter_test.dart';
import 'package:researcher/features/pdf_export/data/pdf_design.dart';
import 'package:researcher/features/pdf_export/data/pdf_document_service.dart';
import 'package:researcher/features/research/data/search_entry.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('generates visual QA PDF', () async {
    final entry = SearchEntry(
      id: 1,
      title: 'مستقبل الطاقة المتجددة',
      description: 'بحث تجريبي',
      result: '',
      researchLength: ResearchLength.medium,
      createdAt: DateTime(2026),
    );
    const pageOne = '''
## ملخص تنفيذي
يشهد قطاع الطاقة تحولاً واسعاً يعتمد على الابتكار والاستثمار طويل الأجل.

- تنخفض تكلفة التقنيات مع توسع الإنتاج.
- تتطلب الشبكات الحديثة حلول تخزين مرنة.
- تظل السياسات العامة عاملاً مؤثراً في سرعة التحول.

## النتائج الرئيسية
يوضح التحليل أن الجمع بين الطاقة الشمسية وطاقة الرياح والتخزين يرفع موثوقية الإمداد ويحسن الكفاءة الاقتصادية.

| التقنية | التكلفة | الاستقرار |
|---|---|---|
| الطاقة الشمسية | منخفضة | متوسط |
| طاقة الرياح | متوسطة | جيد |
| التخزين | مرتفعة | ممتاز |
''';
    const pageTwo = '''
## الفرص والتحديات

تفتح التقنيات الحديثة فرصاً للصناعة المحلية وتطوير المهارات، لكنها تحتاج إلى تخطيط دقيق للبنية الأساسية والتمويل.

- الاستثمار في البحث والتطوير.
- تحديث شبكات النقل والتوزيع.
- بناء قدرات بشرية متخصصة.

## الخلاصة
يتطلب النجاح رؤية متكاملة تربط التقنية بالاقتصاد والاستدامة.

## المصادر
- [International Energy Agency](https://www.iea.org/reports/renewables-2025/very-long-reference-address)
- [https://example.com/a/very/long/source/url/that/should/not/be-visible](https://example.com/a/very/long/source/url/that/should/not/be-visible)
''';
    final design = PdfDesignState(
      pages: const [pageOne, pageTwo],
      titleOnSeparatePage: true,
      titleX: 0.2,
      titleY: 0.72,
      globalStyle: const PdfPageStyle(
        headingColor: 0xFF155EEF,
        headingFontSize: 24,
        bodyFontSize: 14,
        backgroundColor: 0xFFF7F7F5,
      ),
      pageOverrides: const {
        1: PdfPageStyle(
          headingColor: 0xFF006B5E,
          headingFontSize: 21,
          bodyFontSize: 13,
          backgroundColor: 0xFFF2F8F5,
        ),
      },
    );
    final bytes = await PdfDocumentService().generate(entry, design);
    expect(bytes, isNotEmpty);
    expect(String.fromCharCodes(bytes.take(4)), '%PDF');
  }, timeout: const Timeout(Duration(minutes: 2)));
}
