import 'package:flutter/material.dart';

import '../models/message_model.dart';
import '../theme/app_theme.dart';
import '../utils/date_formatter.dart';
import 'highlighted_text.dart';
import 'user_avatar.dart';

/// Displays a single chat message with sender avatar, name, timestamp,
/// and optional keyword search highlighting.
class MessageBubble extends StatelessWidget {
  const MessageBubble({
    super.key,
    required this.message,
    required this.isCurrentUser,
    required this.isGrouped,
    required this.searchQuery,
  });

  final ChatMessage message;
  final bool isCurrentUser;
  final bool isGrouped;
  final String searchQuery;

  @override
  Widget build(BuildContext context) {
    final trimmedQuery = searchQuery.trim();
    final isMatch = trimmedQuery.isNotEmpty &&
        message.text.toLowerCase().contains(trimmedQuery.toLowerCase());

    return Container(
      width: double.infinity,
      color: isMatch
          ? AppColors.searchHighlight.withValues(alpha: 0.2)
          : Colors.transparent,
      padding: EdgeInsets.fromLTRB(
        18,
        isGrouped ? 3 : 10,
        18,
        3,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Keep column aligned when consecutive messages are grouped.
          SizedBox(
            width: 38,
            child: isGrouped
                ? Padding(
                    padding: const EdgeInsets.only(top: 3),
                    child: Text(
                      DateFormatter.formatTime(message.timestamp)
                          .replaceAll(' AM', '')
                          .replaceAll(' PM', ''),
                      textAlign: TextAlign.right,
                      style: const TextStyle(
                        fontSize: 10,
                        color: AppColors.textMuted,
                      ),
                    ),
                  )
                : UserAvatar(
                    initials: message.senderInitials,
                    backgroundColor: message.senderColor,
                    size: 38,
                  ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (!isGrouped)
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.baseline,
                    textBaseline: TextBaseline.alphabetic,
                    children: [
                      Flexible(
                        child: Text(
                          message.senderName,
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w800,
                            color: AppColors.textPrimary,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      if (isCurrentUser) ...[
                        const SizedBox(width: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 5,
                            vertical: 1,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.teal.withValues(alpha: 0.14),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: const Text(
                            'you',
                            style: TextStyle(
                              fontSize: 10.5,
                              fontWeight: FontWeight.w700,
                              color: AppColors.tealDark,
                            ),
                          ),
                        ),
                      ],
                      const SizedBox(width: 8),
                      Text(
                        DateFormatter.formatTime(message.timestamp),
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                SizedBox(height: isGrouped ? 0 : 2),
                HighlightedText(
                  text: message.text,
                  query: searchQuery,
                  style: const TextStyle(
                    fontSize: 15,
                    height: 1.42,
                    color: AppColors.textPrimary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Horizontal date separator line rendered between messages from different days.
class DayDivider extends StatelessWidget {
  const DayDivider({super.key, required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 14),
      child: Stack(
        alignment: Alignment.center,
        children: [
          const Divider(color: AppColors.border, height: 1),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(999),
              border: Border.all(color: AppColors.border),
            ),
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
