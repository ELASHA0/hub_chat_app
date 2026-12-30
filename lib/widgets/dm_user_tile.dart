import 'package:flutter/material.dart';

import '../models/user_model.dart';
import '../theme/app_theme.dart';
import 'unread_badge.dart';
import 'user_avatar.dart';

/// Sidebar row representing a direct message contact.
class DmUserTile extends StatelessWidget {
  const DmUserTile({
    super.key,
    required this.user,
    required this.isActive,
    required this.unreadCount,
    required this.onTap,
  });

  final AppUser user;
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
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            child: Row(
              children: [
                UserAvatar(
                  initials: user.initials,
                  backgroundColor: user.avatarColor,
                  size: 24,
                  presence: user.presence,
                  presenceBorderColor: isActive
                      ? AppColors.sidebarActive
                      : AppColors.sidebarBg,
                ),
                const SizedBox(width: 9),
                Expanded(
                  child: Text(
                    user.displayName,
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
