import 'dart:typed_data';

final class PdfPageStyle {
  const PdfPageStyle({
    this.headingColor = 0xFF155EEF,
    this.headingFontSize = 22,
    this.bodyFontSize = 13,
    this.backgroundColor = 0xFFFFFFFF,
    this.backgroundImage,
    this.backgroundImageOpacity = 0.2,
  });

  final int headingColor;
  final double headingFontSize;
  final double bodyFontSize;
  final int backgroundColor;
  final Uint8List? backgroundImage;
  final double backgroundImageOpacity;

  PdfPageStyle copyWith({
    int? headingColor,
    double? headingFontSize,
    double? bodyFontSize,
    int? backgroundColor,
    Uint8List? backgroundImage,
    bool removeBackgroundImage = false,
    double? backgroundImageOpacity,
  }) => PdfPageStyle(
    headingColor: headingColor ?? this.headingColor,
    headingFontSize: headingFontSize ?? this.headingFontSize,
    bodyFontSize: bodyFontSize ?? this.bodyFontSize,
    backgroundColor: backgroundColor ?? this.backgroundColor,
    backgroundImage: removeBackgroundImage
        ? null
        : backgroundImage ?? this.backgroundImage,
    backgroundImageOpacity:
        backgroundImageOpacity ?? this.backgroundImageOpacity,
  );
}

final class PdfDesignState {
  const PdfDesignState({
    required this.pages,
    required this.globalStyle,
    this.selectedPage,
    this.pageOverrides = const {},
    this.titleOnSeparatePage = false,
    this.titleX = 1,
    this.titleY = 0.15,
  });

  final List<String> pages;
  final PdfPageStyle globalStyle;
  final int? selectedPage;
  final Map<int, PdfPageStyle> pageOverrides;
  final bool titleOnSeparatePage;
  final double titleX;
  final double titleY;

  int get totalPageCount => pages.length + (titleOnSeparatePage ? 1 : 0);

  PdfPageStyle styleFor(int page) => pageOverrides[page] ?? globalStyle;

  PdfPageStyle get selectedStyle {
    final page = selectedPage;
    return page == null ? globalStyle : styleFor(page);
  }

  PdfDesignState copyWith({
    PdfPageStyle? globalStyle,
    int? selectedPage,
    bool selectAllPages = false,
    Map<int, PdfPageStyle>? pageOverrides,
    bool? titleOnSeparatePage,
    double? titleX,
    double? titleY,
  }) => PdfDesignState(
    pages: pages,
    globalStyle: globalStyle ?? this.globalStyle,
    selectedPage: selectAllPages ? null : selectedPage ?? this.selectedPage,
    pageOverrides: pageOverrides ?? this.pageOverrides,
    titleOnSeparatePage: titleOnSeparatePage ?? this.titleOnSeparatePage,
    titleX: titleX ?? this.titleX,
    titleY: titleY ?? this.titleY,
  );
}
