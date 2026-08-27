import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:printing/printing.dart';

import '../../../core/theme/app_theme.dart';
import '../../research/data/search_entry.dart';
import '../data/pdf_design.dart';
import 'pdf_designer_notifier.dart';

final class PdfDesignerPage extends ConsumerWidget {
  const PdfDesignerPage({super.key, required this.entry});

  final SearchEntry entry;

  Future<void> _pickBackground(BuildContext context, WidgetRef ref) async {
    final image = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      imageQuality: 85,
      maxWidth: 2200,
      requestFullMetadata: false,
    );
    if (image == null || !context.mounted) return;
    final bytes = await image.readAsBytes();
    ref.read(pdfDesignerProvider(entry).notifier).setBackgroundImage(bytes);
  }

  Future<void> _export(WidgetRef ref) async {
    final design = ref.read(pdfDesignerProvider(entry));
    final bytes = await ref
        .read(pdfDocumentServiceProvider)
        .generate(entry, design);
    final safeTitle = entry.title.replaceAll(
      RegExp(r'[^\w\u0600-\u06FF-]+'),
      '_',
    );
    await Printing.sharePdf(bytes: bytes, filename: '$safeTitle.pdf');
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final design = ref.watch(pdfDesignerProvider(entry));
    final notifier = ref.read(pdfDesignerProvider(entry).notifier);
    final style = design.selectedStyle;
    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppTheme.background,
        title: const Text('تصميم ملف PDF'),
        actions: [
          TextButton.icon(
            onPressed: () => _export(ref),
            icon: const Icon(Icons.ios_share_rounded, size: 19),
            label: const Text('تصدير'),
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              flex: 5,
              child: PdfPreview(
                build: (format) => ref
                    .read(pdfDocumentServiceProvider)
                    .generate(entry, design),
                canChangePageFormat: false,
                canChangeOrientation: false,
                canDebug: false,
                allowPrinting: true,
                allowSharing: true,
                pdfFileName: '${entry.title}.pdf',
                loadingWidget: const Center(
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
              ),
            ),
            const Divider(height: 1),
            Expanded(
              flex: 5,
              child: _DesignControls(
                title: entry.title,
                design: design,
                style: style,
                notifier: notifier,
                onPickBackground: () => _pickBackground(context, ref),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

enum _DesignTool { title, typography, background, pages }

final class _DesignControls extends StatefulWidget {
  const _DesignControls({
    required this.title,
    required this.design,
    required this.style,
    required this.notifier,
    required this.onPickBackground,
  });

  final String title;
  final PdfDesignState design;
  final PdfPageStyle style;
  final PdfDesignerNotifier notifier;
  final VoidCallback onPickBackground;

  @override
  State<_DesignControls> createState() => _DesignControlsState();
}

final class _DesignControlsState extends State<_DesignControls> {
  _DesignTool selectedTool = _DesignTool.title;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      const SizedBox(height: 8),
      Container(
        width: 36,
        height: 4,
        decoration: BoxDecoration(
          color: AppTheme.line,
          borderRadius: BorderRadius.circular(2),
        ),
      ),
      const SizedBox(height: 8),
      _ToolBar(
        selected: selectedTool,
        onSelected: (tool) => setState(() => selectedTool = tool),
      ),
      const Divider(height: 1),
      Expanded(
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 220),
          switchInCurve: Curves.easeOutCubic,
          switchOutCurve: Curves.easeInCubic,
          transitionBuilder: (child, animation) => FadeTransition(
            opacity: animation,
            child: SlideTransition(
              position: Tween(
                begin: const Offset(0, .035),
                end: Offset.zero,
              ).animate(animation),
              child: child,
            ),
          ),
          child: ListView(
            key: ValueKey(selectedTool),
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
            children: _toolChildren(),
          ),
        ),
      ),
    ],
  );

  List<Widget> _toolChildren() => switch (selectedTool) {
    _DesignTool.title => [
      _TitlePositionEditor(
        title: widget.title,
        x: widget.design.titleX,
        y: widget.design.titleY,
        separatePage: widget.design.titleOnSeparatePage,
        onPositionChanged: widget.notifier.setTitlePosition,
        onAlignmentChanged: widget.notifier.alignTitle,
        onSeparatePageChanged: widget.notifier.setTitleOnSeparatePage,
      ),
    ],
    _DesignTool.typography => [
      _SectionIntro(
        title: 'الخطوط والعناوين',
        description: 'غيّر اللون والحجم، ثم شاهد النتيجة مباشرة في المعاينة.',
      ),
      const SizedBox(height: 20),
      _ColorSetting(
        label: 'لون العناوين',
        selected: widget.style.headingColor,
        onSelected: widget.notifier.setHeadingColor,
      ),
      const SizedBox(height: 24),
      _SliderSetting(
        label: 'حجم العناوين',
        value: widget.style.headingFontSize,
        min: 16,
        max: 34,
        onChanged: widget.notifier.setHeadingSize,
      ),
      const SizedBox(height: 20),
      _SliderSetting(
        label: 'حجم النص',
        value: widget.style.bodyFontSize,
        min: 10,
        max: 20,
        onChanged: widget.notifier.setBodySize,
      ),
    ],
    _DesignTool.background => [
      _SectionIntro(
        title: 'خلفية الصفحات',
        description: 'استخدم لونًا هادئًا أو صورة، للصفحات التي اخترتها فقط.',
      ),
      const SizedBox(height: 20),
      _ColorSetting(
        label: 'لون الخلفية',
        selected: widget.style.backgroundColor,
        onSelected: widget.notifier.setBackgroundColor,
      ),
      const SizedBox(height: 24),
      Text('صورة الخلفية', style: Theme.of(context).textTheme.titleMedium),
      const SizedBox(height: 12),
      Row(
        children: [
          Expanded(
            child: OutlinedButton.icon(
              onPressed: widget.onPickBackground,
              icon: const Icon(Icons.add_photo_alternate_outlined),
              label: Text(
                widget.style.backgroundImage == null
                    ? 'اختيار صورة'
                    : 'تغيير الصورة',
              ),
            ),
          ),
          if (widget.style.backgroundImage != null) ...[
            const SizedBox(width: 8),
            IconButton.outlined(
              tooltip: 'إزالة الصورة',
              onPressed: widget.notifier.removeBackgroundImage,
              icon: const Icon(Icons.delete_outline_rounded),
            ),
          ],
        ],
      ),
      if (widget.style.backgroundImage != null) ...[
        const SizedBox(height: 20),
        _SliderSetting(
          label: 'وضوح الصورة',
          value: widget.style.backgroundImageOpacity,
          min: 0.05,
          max: 0.6,
          divisions: 11,
          onChanged: widget.notifier.setImageOpacity,
        ),
      ],
    ],
    _DesignTool.pages => [
      _SectionIntro(
        title: 'نطاق التعديلات',
        description:
            'اختر هل تطبّق إعدادات الخط والخلفية على الملف كاملًا أو صفحة واحدة.',
      ),
      const SizedBox(height: 20),
      SegmentedButton<bool>(
        segments: const [
          ButtonSegment(value: true, label: Text('كل الصفحات')),
          ButtonSegment(value: false, label: Text('صفحة محددة')),
        ],
        selected: {widget.design.selectedPage == null},
        showSelectedIcon: false,
        onSelectionChanged: (selection) {
          if (selection.first) {
            widget.notifier.selectAllPages();
          } else {
            widget.notifier.selectPage(widget.design.selectedPage ?? 0);
          }
        },
      ),
      if (widget.design.selectedPage != null) ...[
        const SizedBox(height: 20),
        DropdownButtonFormField<int>(
          initialValue: widget.design.selectedPage,
          decoration: const InputDecoration(
            labelText: 'الصفحة التي تريد تعديلها',
            prefixIcon: Icon(Icons.description_outlined),
          ),
          items: [
            for (var page = 0; page < widget.design.totalPageCount; page++)
              DropdownMenuItem(value: page, child: Text('صفحة ${page + 1}')),
          ],
          onChanged: (page) {
            if (page != null) widget.notifier.selectPage(page);
          },
        ),
      ],
    ],
  };
}

final class _ToolBar extends StatelessWidget {
  const _ToolBar({required this.selected, required this.onSelected});

  final _DesignTool selected;
  final ValueChanged<_DesignTool> onSelected;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      _ToolButton(
        icon: Icons.title_rounded,
        label: 'العنوان',
        selected: selected == _DesignTool.title,
        onTap: () => onSelected(_DesignTool.title),
      ),
      _ToolButton(
        icon: Icons.text_fields_rounded,
        label: 'الخطوط',
        selected: selected == _DesignTool.typography,
        onTap: () => onSelected(_DesignTool.typography),
      ),
      _ToolButton(
        icon: Icons.format_color_fill_rounded,
        label: 'الخلفية',
        selected: selected == _DesignTool.background,
        onTap: () => onSelected(_DesignTool.background),
      ),
      _ToolButton(
        icon: Icons.layers_outlined,
        label: 'الصفحات',
        selected: selected == _DesignTool.pages,
        onTap: () => onSelected(_DesignTool.pages),
      ),
    ],
  );
}

final class _ToolButton extends StatelessWidget {
  const _ToolButton({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Expanded(
    child: Semantics(
      button: true,
      selected: selected,
      label: label,
      child: InkWell(
        onTap: onTap,
        child: SizedBox(
          height: 64,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                height: 3,
                width: selected ? 28 : 0,
                decoration: BoxDecoration(
                  color: AppTheme.accent,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(height: 5),
              Icon(icon, size: 21, color: selected ? AppTheme.accent : null),
              const SizedBox(height: 3),
              Text(
                label,
                style: Theme.of(context).textTheme.labelMedium?.copyWith(
                  color: selected ? AppTheme.accent : null,
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

final class _SectionIntro extends StatelessWidget {
  const _SectionIntro({required this.title, required this.description});

  final String title;
  final String description;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(title, style: Theme.of(context).textTheme.titleLarge),
      const SizedBox(height: 4),
      Text(description, style: Theme.of(context).textTheme.bodyMedium),
    ],
  );
}

final class _ColorSetting extends StatelessWidget {
  const _ColorSetting({
    required this.label,
    required this.selected,
    required this.onSelected,
  });

  final String label;
  final int selected;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(label, style: Theme.of(context).textTheme.titleMedium),
      const SizedBox(height: 10),
      OutlinedButton.icon(
        onPressed: () async {
          final color = await showDialog<int>(
            context: context,
            builder: (_) => _ColorPickerDialog(initialColor: selected),
          );
          if (color != null) onSelected(color);
        },
        icon: DecoratedBox(
          decoration: BoxDecoration(
            color: Color(selected),
            shape: BoxShape.circle,
            border: Border.all(color: AppTheme.line),
          ),
          child: const SizedBox.square(dimension: 24),
        ),
        label: Text(
          '#${selected.toRadixString(16).substring(2).toUpperCase()}',
        ),
      ),
    ],
  );
}

final class _TitlePositionEditor extends StatelessWidget {
  const _TitlePositionEditor({
    required this.title,
    required this.x,
    required this.y,
    required this.separatePage,
    required this.onPositionChanged,
    required this.onAlignmentChanged,
    required this.onSeparatePageChanged,
  });

  final String title;
  final double x;
  final double y;
  final bool separatePage;
  final void Function(double x, double y) onPositionChanged;
  final ValueChanged<double> onAlignmentChanged;
  final ValueChanged<bool> onSeparatePageChanged;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Row(
        children: [
          Expanded(
            child: Text(
              'موضع عنوان البحث',
              style: Theme.of(context).textTheme.titleMedium,
            ),
          ),
          const Text('صفحة مستقلة'),
          Switch(value: separatePage, onChanged: onSeparatePageChanged),
        ],
      ),
      const SizedBox(height: 10),
      SegmentedButton<double>(
        segments: const [
          ButtonSegment(
            value: 1,
            icon: Icon(Icons.format_align_right_rounded),
            label: Text('يمين'),
          ),
          ButtonSegment(
            value: 0.5,
            icon: Icon(Icons.format_align_center_rounded),
            label: Text('وسط'),
          ),
          ButtonSegment(
            value: 0,
            icon: Icon(Icons.format_align_left_rounded),
            label: Text('يسار'),
          ),
        ],
        selected: {
          x < 0.25
              ? 0
              : x > 0.75
              ? 1
              : 0.5,
        },
        showSelectedIcon: false,
        onSelectionChanged: (selection) => onAlignmentChanged(selection.first),
      ),
      const SizedBox(height: 12),
      Text(
        'اسحب العنوان داخل المعاينة لتحديد مكانه بدقة.',
        style: Theme.of(context).textTheme.bodyMedium,
      ),
      const SizedBox(height: 10),
      AspectRatio(
        aspectRatio: separatePage ? 1 / 1.15 : 2.4,
        child: LayoutBuilder(
          builder: (context, constraints) {
            const safeInset = 16.0;
            final activeWidth = constraints.maxWidth - (safeInset * 2);
            final activeHeight = constraints.maxHeight - (safeInset * 2);

            void update(Offset position) => onPositionChanged(
              ((position.dx - safeInset) / activeWidth).clamp(0, 1),
              ((position.dy - safeInset) / activeHeight).clamp(0, 1),
            );

            return GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTapDown: (details) => update(details.localPosition),
              onPanStart: (details) => update(details.localPosition),
              onPanUpdate: (details) => update(details.localPosition),
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: const Color(0xFFF1F3F5),
                  border: Border.all(color: AppTheme.line),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(safeInset),
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      Align(
                        alignment: Alignment(x * 2 - 1, y * 2 - 1),
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            color: AppTheme.background,
                            border: Border.all(color: AppTheme.accent),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 7,
                            ),
                            child: Text(
                              title,
                              textAlign: x < 0.25
                                  ? TextAlign.left
                                  : x > 0.75
                                  ? TextAlign.right
                                  : TextAlign.center,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: Theme.of(context).textTheme.titleMedium
                                  ?.copyWith(color: AppTheme.accent),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
      const SizedBox(height: 16),
      _PositionSlider(
        label: 'أفقيًا',
        startLabel: 'يسار',
        endLabel: 'يمين',
        value: x,
        onChanged: (value) => onPositionChanged(value, y),
      ),
      const SizedBox(height: 8),
      _PositionSlider(
        label: 'عموديًا',
        startLabel: 'أعلى',
        endLabel: 'أسفل',
        value: y,
        onChanged: (value) => onPositionChanged(x, value),
      ),
      const SizedBox(height: 10),
      Row(
        children: [
          Expanded(
            child: OutlinedButton.icon(
              onPressed: () => onPositionChanged(1, 0.15),
              icon: const Icon(Icons.restart_alt_rounded),
              label: const Text('إعادة الموضع'),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: PopupMenuButton<Offset>(
              onSelected: (position) =>
                  onPositionChanged(position.dx, position.dy),
              itemBuilder: (context) => const [
                PopupMenuItem(value: Offset(1, 0), child: Text('أعلى اليمين')),
                PopupMenuItem(value: Offset(.5, 0), child: Text('أعلى الوسط')),
                PopupMenuItem(value: Offset(0, 0), child: Text('أعلى اليسار')),
                PopupMenuItem(value: Offset(1, .5), child: Text('وسط اليمين')),
                PopupMenuItem(value: Offset(.5, .5), child: Text('وسط الصفحة')),
                PopupMenuItem(value: Offset(0, .5), child: Text('وسط اليسار')),
                PopupMenuItem(value: Offset(1, 1), child: Text('أسفل اليمين')),
                PopupMenuItem(value: Offset(.5, 1), child: Text('أسفل الوسط')),
                PopupMenuItem(value: Offset(0, 1), child: Text('أسفل اليسار')),
              ],
              child: DecoratedBox(
                decoration: BoxDecoration(
                  border: Border.all(color: AppTheme.line),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16, vertical: 11),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.grid_view_rounded, size: 19),
                      SizedBox(width: 8),
                      Text('موضع جاهز'),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    ],
  );
}

final class _PositionSlider extends StatelessWidget {
  const _PositionSlider({
    required this.label,
    required this.startLabel,
    required this.endLabel,
    required this.value,
    required this.onChanged,
  });

  final String label;
  final String startLabel;
  final String endLabel;
  final double value;
  final ValueChanged<double> onChanged;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Text(label, style: Theme.of(context).textTheme.labelLarge),
      const SizedBox(height: 2),
      Directionality(
        // Position values always run 0 → 1 visually. Keeping this control LTR
        // prevents the app's RTL direction from reversing the coordinates.
        textDirection: TextDirection.ltr,
        child: Row(
          children: [
            Text(startLabel, style: Theme.of(context).textTheme.bodySmall),
            Expanded(
              child: Slider(
                value: value,
                divisions: 100,
                label: '${(value * 100).round()}٪',
                onChanged: onChanged,
              ),
            ),
            Text(endLabel, style: Theme.of(context).textTheme.bodySmall),
          ],
        ),
      ),
    ],
  );
}

final class _ColorPickerDialog extends StatefulWidget {
  const _ColorPickerDialog({required this.initialColor});

  final int initialColor;

  @override
  State<_ColorPickerDialog> createState() => _ColorPickerDialogState();
}

final class _ColorPickerDialogState extends State<_ColorPickerDialog> {
  late HSVColor _color;

  @override
  void initState() {
    super.initState();
    _color = HSVColor.fromColor(Color(widget.initialColor));
  }

  @override
  Widget build(BuildContext context) {
    final color = _color.toColor();
    return AlertDialog(
      title: const Text('اختيار اللون'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            DecoratedBox(
              decoration: BoxDecoration(
                color: color,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppTheme.line),
              ),
              child: const SizedBox(width: double.infinity, height: 72),
            ),
            const SizedBox(height: 16),
            _colorSlider('درجة اللون', _color.hue, 0, 360, (value) {
              setState(() => _color = _color.withHue(value));
            }),
            _colorSlider('التشبّع', _color.saturation, 0, 1, (value) {
              setState(() => _color = _color.withSaturation(value));
            }),
            _colorSlider('الإضاءة', _color.value, 0, 1, (value) {
              setState(() => _color = _color.withValue(value));
            }),
            Text(
              '#${color.toARGB32().toRadixString(16).substring(2).toUpperCase()}',
              textDirection: TextDirection.ltr,
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('إلغاء'),
        ),
        FilledButton(
          onPressed: () => Navigator.of(context).pop(color.toARGB32()),
          child: const Text('اختيار'),
        ),
      ],
    );
  }

  Widget _colorSlider(
    String label,
    double value,
    double min,
    double max,
    ValueChanged<double> onChanged,
  ) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(label),
      Slider(value: value, min: min, max: max, onChanged: onChanged),
    ],
  );
}

final class _SliderSetting extends StatelessWidget {
  const _SliderSetting({
    required this.label,
    required this.value,
    required this.min,
    required this.max,
    required this.onChanged,
    this.divisions,
  });

  final String label;
  final double value;
  final double min;
  final double max;
  final int? divisions;
  final ValueChanged<double> onChanged;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Row(
        children: [
          Expanded(
            child: Text(label, style: Theme.of(context).textTheme.titleMedium),
          ),
          Text(
            value.toStringAsFixed(1),
            style: Theme.of(context).textTheme.bodyMedium,
          ),
        ],
      ),
      Slider(
        value: value,
        min: min,
        max: max,
        divisions: divisions ?? (max - min).round(),
        onChanged: onChanged,
      ),
    ],
  );
}
