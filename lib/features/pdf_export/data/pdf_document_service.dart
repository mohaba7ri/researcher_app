import 'package:flutter/services.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../../research/data/search_entry.dart';
import 'pdf_design.dart';

final class PdfDocumentService {
  Future<Uint8List> generate(SearchEntry entry, PdfDesignState design) async {
    final regular = pw.Font.ttf(
      await rootBundle.load('assets/fonts/NotoNaskhArabic-Regular.ttf'),
    );
    final bold = pw.Font.ttf(
      await rootBundle.load('assets/fonts/NotoNaskhArabic-Bold.ttf'),
    );
    final document = pw.Document(
      theme: pw.ThemeData.withFont(base: regular, bold: bold),
    );
    final totalPages = design.totalPageCount;
    if (design.titleOnSeparatePage) {
      document.addPage(
        pw.Page(
          pageFormat: PdfPageFormat.a4,
          textDirection: pw.TextDirection.rtl,
          margin: pw.EdgeInsets.zero,
          build: (context) => _page(
            content: '',
            title: entry.title,
            showTitle: true,
            isCover: true,
            design: design,
            style: design.styleFor(0),
            pageNumber: 1,
            pageCount: totalPages,
            regular: regular,
            bold: bold,
          ),
        ),
      );
    }
    for (var index = 0; index < design.pages.length; index++) {
      final documentIndex = index + (design.titleOnSeparatePage ? 1 : 0);
      final style = design.styleFor(documentIndex);
      document.addPage(
        pw.Page(
          pageFormat: PdfPageFormat.a4,
          textDirection: pw.TextDirection.rtl,
          margin: pw.EdgeInsets.zero,
          build: (context) => _page(
            content: design.pages[index],
            title: entry.title,
            showTitle: !design.titleOnSeparatePage && index == 0,
            isCover: false,
            design: design,
            style: style,
            pageNumber: documentIndex + 1,
            pageCount: totalPages,
            regular: regular,
            bold: bold,
          ),
        ),
      );
    }
    return document.save();
  }

  pw.Widget _page({
    required String content,
    required String title,
    required bool showTitle,
    required bool isCover,
    required PdfDesignState design,
    required PdfPageStyle style,
    required int pageNumber,
    required int pageCount,
    required pw.Font regular,
    required pw.Font bold,
  }) {
    final backgroundImage = style.backgroundImage;
    return pw.Stack(
      children: [
        pw.Positioned.fill(
          child: pw.Container(color: _color(style.backgroundColor)),
        ),
        if (backgroundImage != null)
          pw.Positioned.fill(
            child: pw.Opacity(
              opacity: style.backgroundImageOpacity,
              child: pw.Image(
                pw.MemoryImage(backgroundImage),
                fit: pw.BoxFit.cover,
              ),
            ),
          ),
        if (showTitle)
          _titleLayer(
            title: title,
            style: style,
            design: design,
            bold: bold,
            isCover: isCover,
          ),
        pw.Padding(
          padding: pw.EdgeInsets.fromLTRB(
            48,
            showTitle && !isCover ? 150 : 44,
            48,
            34,
          ),
          child: pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.stretch,
            children: [
              if (!isCover)
                pw.Expanded(
                  child: pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.stretch,
                    children: _contentWidgets(content, style, regular, bold),
                  ),
                ),
              if (isCover) pw.Spacer(),
              pw.Divider(color: PdfColors.grey400, thickness: 0.5),
              pw.Text(
                '$pageNumber / $pageCount',
                textAlign: pw.TextAlign.center,
                style: pw.TextStyle(
                  font: regular,
                  fontSize: 9,
                  color: PdfColors.grey700,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  pw.Widget _titleLayer({
    required String title,
    required PdfPageStyle style,
    required PdfDesignState design,
    required pw.Font bold,
    required bool isCover,
  }) {
    final horizontalAlignment = pw.Alignment(
      design.titleX * 2 - 1,
      // The PDF package uses a bottom-up Y axis, unlike Flutter's top-down
      // coordinate system used by the designer.
      isCover ? 1 - (design.titleY * 2) : 0,
    );
    final titleWidget = pw.Text(
      title,
      textAlign: design.titleX < 0.34
          ? pw.TextAlign.left
          : design.titleX > 0.66
          ? pw.TextAlign.right
          : pw.TextAlign.center,
      style: pw.TextStyle(
        font: bold,
        fontSize: style.headingFontSize + 8,
        color: _color(style.headingColor),
        lineSpacing: 3,
      ),
    );
    if (isCover) {
      return pw.Positioned.fill(
        child: pw.Padding(
          padding: const pw.EdgeInsets.all(48),
          child: pw.Align(alignment: horizontalAlignment, child: titleWidget),
        ),
      );
    }
    return pw.Positioned(
      left: 48,
      right: 48,
      top: 24 + (design.titleY * 70),
      child: pw.SizedBox(
        height: 100,
        child: pw.Align(alignment: horizontalAlignment, child: titleWidget),
      ),
    );
  }

  List<pw.Widget> _contentWidgets(
    String content,
    PdfPageStyle style,
    pw.Font regular,
    pw.Font bold,
  ) {
    final lines = content.split('\n');
    final widgets = <pw.Widget>[];
    var index = 0;
    while (index < lines.length) {
      if (_isTableRow(lines[index])) {
        final tableLines = <String>[];
        while (index < lines.length && _isTableRow(lines[index])) {
          tableLines.add(lines[index]);
          index++;
        }
        if (tableLines.length >= 2) {
          widgets.add(_tableWidget(tableLines, style, regular, bold));
          continue;
        }
        widgets.add(_lineWidget(tableLines.single, style, regular, bold));
        continue;
      }
      widgets.add(_lineWidget(lines[index], style, regular, bold));
      index++;
    }
    return widgets;
  }

  bool _isTableRow(String line) {
    final trimmed = line.trim();
    if (!trimmed.contains('|')) return false;
    return _parseTableRow(trimmed).length >= 2;
  }

  List<String> _parseTableRow(String line) {
    var value = line.trim();
    if (value.startsWith('|')) value = value.substring(1);
    if (value.endsWith('|')) value = value.substring(0, value.length - 1);
    return value.split('|').map((cell) => cell.trim()).toList();
  }

  bool _isTableSeparator(List<String> cells) =>
      cells.isNotEmpty &&
      cells.every(
        (cell) => RegExp(r'^:?-{3,}:?$').hasMatch(cell.replaceAll(' ', '')),
      );

  pw.Widget _tableWidget(
    List<String> lines,
    PdfPageStyle style,
    pw.Font regular,
    pw.Font bold,
  ) {
    final parsedRows = lines.map(_parseTableRow).toList();
    final hasHeader = parsedRows.length > 1 && _isTableSeparator(parsedRows[1]);
    final rows = <List<String>>[
      parsedRows.first,
      ...parsedRows.skip(hasHeader ? 2 : 1),
    ];
    final columnCount = rows.fold<int>(
      0,
      (largest, row) => row.length > largest ? row.length : largest,
    );

    return pw.Padding(
      padding: const pw.EdgeInsets.symmetric(vertical: 10),
      child: pw.Table(
        border: pw.TableBorder.all(color: PdfColors.grey400, width: 0.6),
        defaultVerticalAlignment: pw.TableCellVerticalAlignment.middle,
        children: [
          for (var rowIndex = 0; rowIndex < rows.length; rowIndex++)
            pw.TableRow(
              decoration: rowIndex == 0 && hasHeader
                  ? const pw.BoxDecoration(color: PdfColors.grey200)
                  : null,
              children: [
                // PDF tables lay columns out left-to-right. Reverse Markdown
                // cells so the first Arabic column appears on the right.
                for (final cell in _normalizedRow(
                  rows[rowIndex],
                  columnCount,
                ).reversed)
                  pw.Padding(
                    padding: const pw.EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 7,
                    ),
                    child: pw.Text(
                      cell.replaceAll(RegExp(r'\*\*|__|`'), ''),
                      textAlign: pw.TextAlign.right,
                      style: pw.TextStyle(
                        font: rowIndex == 0 && hasHeader ? bold : regular,
                        fontSize: style.bodyFontSize - 1,
                        color: rowIndex == 0 && hasHeader
                            ? _color(style.headingColor)
                            : PdfColors.black,
                        lineSpacing: 2,
                      ),
                    ),
                  ),
              ],
            ),
        ],
      ),
    );
  }

  List<String> _normalizedRow(List<String> row, int length) => [
    ...row,
    for (var index = row.length; index < length; index++) '',
  ];

  pw.Widget _lineWidget(
    String line,
    PdfPageStyle style,
    pw.Font regular,
    pw.Font bold,
  ) {
    if (line.trim().isEmpty) return pw.SizedBox(height: 6);
    if (line.startsWith('#')) {
      return pw.Padding(
        padding: const pw.EdgeInsets.only(bottom: 10, top: 4),
        child: pw.Text(
          line.replaceFirst(RegExp(r'^#+\s*'), ''),
          style: pw.TextStyle(
            font: bold,
            fontSize: style.headingFontSize,
            color: _color(style.headingColor),
            lineSpacing: 2,
          ),
        ),
      );
    }
    final citation = RegExp(
      r'^-\s*\[([^\]]+)\]\((https?://[^)]+)\)\s*$',
    ).firstMatch(line.trim());
    if (citation != null) {
      final url = citation.group(2)!;
      final label = _shortSourceLabel(citation.group(1)!, url);
      return pw.Padding(
        padding: const pw.EdgeInsets.only(bottom: 7),
        child: pw.UrlLink(
          destination: url,
          child: pw.Text(
            '- $label',
            style: pw.TextStyle(
              font: regular,
              fontSize: style.bodyFontSize,
              color: _color(style.headingColor),
              decoration: pw.TextDecoration.underline,
              lineSpacing: 3,
            ),
          ),
        ),
      );
    }
    return pw.Padding(
      padding: const pw.EdgeInsets.only(bottom: 6),
      child: pw.Text(
        line.startsWith('- ') ? '• ${line.substring(2)}' : line,
        style: pw.TextStyle(
          font: regular,
          fontSize: style.bodyFontSize,
          color: PdfColors.black,
          lineSpacing: 3,
        ),
      ),
    );
  }

  String _shortSourceLabel(String title, String url) {
    final cleanedTitle = title.trim();
    final uri = Uri.tryParse(url);
    final domain = uri?.host.replaceFirst(RegExp(r'^www\.'), '') ?? 'مصدر';
    final titleLooksLikeUrl =
        cleanedTitle.startsWith('http') ||
        cleanedTitle.contains('/') ||
        cleanedTitle.length > 64;
    if (cleanedTitle.isEmpty || titleLooksLikeUrl) return domain;
    return cleanedTitle.length > 52
        ? '${cleanedTitle.substring(0, 49)}...'
        : cleanedTitle;
  }

  PdfColor _color(int value) => PdfColor.fromInt(value);
}
