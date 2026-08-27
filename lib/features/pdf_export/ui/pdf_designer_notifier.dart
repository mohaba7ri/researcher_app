import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../research/data/search_entry.dart';
import '../data/pdf_design.dart';
import '../data/pdf_document_service.dart';

final pdfDocumentServiceProvider = Provider<PdfDocumentService>(
  (ref) => PdfDocumentService(),
);

final pdfDesignerProvider = NotifierProvider.autoDispose
    .family<PdfDesignerNotifier, PdfDesignState, SearchEntry>(
      PdfDesignerNotifier.new,
    );

final class PdfDesignerNotifier extends Notifier<PdfDesignState> {
  PdfDesignerNotifier(this.entry);

  final SearchEntry entry;

  @override
  PdfDesignState build() => PdfDesignState(
    pages: _paginate(entry.result),
    globalStyle: const PdfPageStyle(),
  );

  void selectAllPages() => state = state.copyWith(selectAllPages: true);

  void selectPage(int page) => state = state.copyWith(selectedPage: page);

  void updateStyle(PdfPageStyle Function(PdfPageStyle) change) {
    if (state.selectedPage case final page?) {
      state = state.copyWith(
        pageOverrides: {
          ...state.pageOverrides,
          page: change(state.styleFor(page)),
        },
      );
      return;
    }
    state = state.copyWith(globalStyle: change(state.globalStyle));
  }

  void setHeadingColor(int color) =>
      updateStyle((style) => style.copyWith(headingColor: color));

  void setBackgroundColor(int color) =>
      updateStyle((style) => style.copyWith(backgroundColor: color));

  void setHeadingSize(double size) =>
      updateStyle((style) => style.copyWith(headingFontSize: size));

  void setBodySize(double size) =>
      updateStyle((style) => style.copyWith(bodyFontSize: size));

  void setBackgroundImage(Uint8List bytes) =>
      updateStyle((style) => style.copyWith(backgroundImage: bytes));

  void removeBackgroundImage() =>
      updateStyle((style) => style.copyWith(removeBackgroundImage: true));

  void setImageOpacity(double opacity) =>
      updateStyle((style) => style.copyWith(backgroundImageOpacity: opacity));

  void setTitleOnSeparatePage(bool value) {
    final previous = state.titleOnSeparatePage;
    var overrides = state.pageOverrides;
    if (previous != value && overrides.isNotEmpty) {
      overrides = {
        for (final item in overrides.entries)
          if (value)
            item.key + 1: item.value
          else if (item.key > 0)
            item.key - 1: item.value,
      };
    }
    final selected = state.selectedPage;
    state = state.copyWith(
      titleOnSeparatePage: value,
      pageOverrides: overrides,
      selectedPage: selected == null
          ? null
          : value
          ? selected + 1
          : (selected - 1).clamp(0, state.pages.length - 1),
    );
  }

  void setTitlePosition(double x, double y) {
    state = state.copyWith(titleX: x.clamp(0, 1), titleY: y.clamp(0, 1));
  }

  void alignTitle(double x) => setTitlePosition(x, state.titleY);

  static List<String> _paginate(String markdown) {
    const limit = 1300;
    final pages = <String>[];
    var current = StringBuffer();
    for (final sourceLine in markdown.split('\n')) {
      final pieces = _splitLongLine(sourceLine, limit);
      for (final line in pieces) {
        if (current.length + line.length + 1 > limit && current.isNotEmpty) {
          pages.add(current.toString().trim());
          current = StringBuffer();
        }
        current.writeln(line);
      }
    }
    if (current.isNotEmpty) pages.add(current.toString().trim());
    return pages.isEmpty ? [''] : pages;
  }

  static List<String> _splitLongLine(String line, int limit) {
    if (line.length <= limit) return [line];
    final words = line.split(' ');
    final result = <String>[];
    var current = StringBuffer();
    for (final word in words) {
      if (current.length + word.length + 1 > limit && current.isNotEmpty) {
        result.add(current.toString().trim());
        current = StringBuffer();
      }
      current.write('$word ');
    }
    if (current.isNotEmpty) result.add(current.toString().trim());
    return result;
  }
}
