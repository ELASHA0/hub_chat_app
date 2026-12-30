import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Pill-shaped badge displaying the unread message count.
class UnreadBadge extends StatelessWidget {
  const UnreadBadge({
    super.key,
    required this.count,
    this.backgroundColor = AppColors.unreadBadge,
    this.textColor = AppColors.unreadBadgeText,
    this.compact = false,
  });

  final int count;
  final Color backgroundColor;
  final Color textColor;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    if (count <= 0) return const SizedBox.shrink();

    final label = count > 99 ? '99+' : count.toString();

    return Container(
      constraints: BoxConstraints(
        minWidth: compact ? 18 : 22,
        minHeight: compact ? 18 : 20,
      ),
      padding: EdgeInsets.symmetric(horizontal: compact ? 5 : 6, vertical: 1),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(999),
      ),
      alignment: Alignment.center,
      child: Text(
        label,
        style: TextStyle(
          color: textColor,
          fontSize: compact ? 10 : 11,
          fontWeight: FontWeight.w800,
          height: 1.1,
        ),
      ),
    );
  }
}
