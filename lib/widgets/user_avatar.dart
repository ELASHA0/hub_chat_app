import 'package:flutter/material.dart';

import '../models/user_model.dart';
import '../theme/app_theme.dart';

/// Rounded-square Slack-style initials avatar with an optional presence dot.
class UserAvatar extends StatelessWidget {
  const UserAvatar({
    super.key,
    required this.initials,
    required this.backgroundColor,
    this.size = 36,
    this.presence,
    this.presenceBorderColor = AppColors.sidebarBg,
  });

  final String initials;
  final Color backgroundColor;
  final double size;
  final UserPresence? presence;
  final Color presenceBorderColor;

  Color _dotColor(UserPresence status) {
    switch (status) {
      case UserPresence.online:
        return AppColors.online;
      case UserPresence.away:
        return AppColors.away;
      case UserPresence.offline:
        return AppColors.offline;
    }
  }

  @override
  Widget build(BuildContext context) {
    final radius = size * 0.24;
    final avatar = Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(radius),
      ),
      alignment: Alignment.center,
      child: Text(
        initials,
        style: TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.w700,
          fontSize: size * 0.36,
          letterSpacing: 0.2,
        ),
      ),
    );

    if (presence == null) return avatar;

    final dotSize = (size * 0.34).clamp(9.0, 13.0);
    return SizedBox(
      width: size + 2,
      height: size + 2,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          avatar,
          Positioned(
            right: -1,
            bottom: -1,
            child: Container(
              width: dotSize,
              height: dotSize,
              decoration: BoxDecoration(
                color: presence == UserPresence.offline
                    ? presenceBorderColor
                    : _dotColor(presence!),
                shape: BoxShape.circle,
                border: Border.all(
                  color: presence == UserPresence.offline
                      ? AppColors.sidebarIcon
                      : presenceBorderColor,
                  width: 2,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
