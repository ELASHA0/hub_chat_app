import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Renders [text] with all case-insensitive occurrences of [query] highlighted.
class HighlightedText extends StatelessWidget {
  const HighlightedText({
    super.key,
    required this.text,
    required this.query,
    this.style,
    this.highlightColor = AppColors.searchHighlight,
  });

  final String text;
  final String query;
  final TextStyle? style;
  final Color highlightColor;

  @override
  Widget build(BuildContext context) {
    final trimmedQuery = query.trim();
    final baseStyle = style ?? DefaultTextStyle.of(context).style;

    if (trimmedQuery.isEmpty) {
      return SelectableText(text, style: baseStyle);
    }

    final lowerText = text.toLowerCase();
    final lowerQuery = trimmedQuery.toLowerCase();
    final spans = <TextSpan>[];
    var start = 0;

    while (start < text.length) {
      final index = lowerText.indexOf(lowerQuery, start);
      if (index == -1) {
        spans.add(TextSpan(text: text.substring(start)));
        break;
      }

      if (index > start) {
        spans.add(TextSpan(text: text.substring(start, index)));
      }

      spans.add(
        TextSpan(
          text: text.substring(index, index + trimmedQuery.length),
          style: baseStyle.copyWith(
            backgroundColor: highlightColor,
            color: AppColors.textPrimary,
            fontWeight: FontWeight.w700,
          ),
        ),
      );
      start = index + trimmedQuery.length;
    }

    return SelectableText.rich(TextSpan(style: baseStyle, children: spans));
  }
}
