import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';
import '../../data/search_entry.dart';

final class SearchRow extends StatefulWidget {
  const SearchRow({
    super.key,
    required this.entry,
    this.showLeadingArrow = true,
    this.onTap,
    this.onLongPress,
  });

  final SearchEntry entry;
  final bool showLeadingArrow;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;

  @override
  State<SearchRow> createState() => _SearchRowState();
}

final class _SearchRowState extends State<SearchRow> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    const radius = BorderRadius.all(Radius.circular(16));
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    return Semantics(
      button: true,
      expanded: _expanded,
      label: widget.entry.title,
      onLongPress: widget.onLongPress,
      hint: widget.onLongPress == null ? null : 'اضغط مطولاً لحذف البحث',
      child: Material(
        color: Colors.transparent,
        shape: const RoundedRectangleBorder(
          borderRadius: radius,
          side: BorderSide(color: AppTheme.line),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          borderRadius: radius,
          splashColor: AppTheme.accent.withValues(alpha: 0.12),
          highlightColor: AppTheme.accent.withValues(alpha: 0.05),
          onTap: widget.onTap ?? () => setState(() => _expanded = !_expanded),
          onLongPress: widget.onLongPress,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (widget.showLeadingArrow) ...[
                  AnimatedRotation(
                    turns: _expanded ? -0.25 : 0,
                    duration: reduceMotion
                        ? Duration.zero
                        : const Duration(milliseconds: 220),
                    child: const Padding(
                      padding: EdgeInsets.only(top: 4),
                      child: Icon(Icons.arrow_back_ios_new_rounded, size: 15),
                    ),
                  ),
                  const SizedBox(width: 12),
                ],
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.entry.title,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 5),
                      AnimatedSize(
                        duration: reduceMotion
                            ? Duration.zero
                            : const Duration(milliseconds: 240),
                        curve: Curves.easeOutCubic,
                        alignment: Alignment.topCenter,
                        child: Text(
                          widget.entry.description,
                          maxLines: _expanded ? null : 2,
                          overflow: _expanded
                              ? TextOverflow.visible
                              : TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        _arabicDate(widget.entry.createdAt),
                        style: const TextStyle(
                          color: AppTheme.muted,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  String _arabicDate(DateTime date) {
    const months = [
      'يناير',
      'فبراير',
      'مارس',
      'أبريل',
      'مايو',
      'يونيو',
      'يوليو',
      'أغسطس',
      'سبتمبر',
      'أكتوبر',
      'نوفمبر',
      'ديسمبر',
    ];
    return '${date.day} ${months[date.month - 1]}، ${date.year}';
  }
}
