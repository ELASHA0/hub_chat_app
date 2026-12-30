import 'package:flutter/material.dart';

import '../models/channel_model.dart';
import '../theme/app_theme.dart';
import 'unread_badge.dart';

/// Sidebar row representing a single Slack-like channel.
class ChannelTile extends StatelessWidget {
  const ChannelTile({
    super.key,
    required this.channel,
    required this.isActive,
    required this.unreadCount,
    required this.onTap,
  });

  final Channel channel;
  final bool isActive;
  final int unreadCount;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final hasUnread = unreadCount > 0 && !isActive;
    final textColor = isActive || hasUnread
        ? AppColors.sidebarTextBright
        : AppColors.sidebarText;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 1.5),
      child: Material(
        color: isActive ? AppColors.sidebarActive : Colors.transparent,
        borderRadius: BorderRadius.circular(8),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(8),
          hoverColor: isActive ? AppColors.sidebarActive : AppColors.sidebarHover,
          splashColor: Colors.white.withValues(alpha: 0.08),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
            child: Row(
              children: [
                Icon(
                  channel.isPrivate ? Icons.lock_rounded : Icons.tag_rounded,
                  size: 17,
                  color: isActive || hasUnread
                      ? AppColors.sidebarTextBright
                      : AppColors.sidebarIcon,
                ),
                const SizedBox(width: 9),
                Expanded(
                  child: Text(
                    channel.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: textColor,
                      fontSize: 14.5,
                      fontWeight: isActive || hasUnread
                          ? FontWeight.w700
                          : FontWeight.w400,
                    ),
                  ),
                ),
                if (hasUnread) ...[
                  const SizedBox(width: 8),
                  UnreadBadge(count: unreadCount),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
