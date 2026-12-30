import 'package:flutter/material.dart';

/// Availability status for workspace members.
enum UserPresence { online, away, offline }

/// Represents a user in the workspace (both authenticated user and DM peers).
class AppUser {
  const AppUser({
    required this.id,
    required this.displayName,
    required this.username,
    required this.email,
    required this.title,
    required this.avatarColorHex,
    this.presence = UserPresence.online,
    this.password,
  });

  final String id;
  final String displayName;
  final String username;
  final String email;
  final String title;
  final int avatarColorHex;
  final UserPresence presence;

  /// Only stored for locally registered accounts in this simulated frontend.
  final String? password;

  Color get avatarColor => Color(avatarColorHex);

  /// Two-letter uppercase initials for rendering fallback avatars.
  String get initials {
    final parts = displayName.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty || parts.first.isEmpty) return '?';
    if (parts.length == 1) {
      return parts.first.substring(0, parts.first.length >= 2 ? 2 : 1).toUpperCase();
    }
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }

  /// Human-readable status label.
  String get presenceLabel {
    switch (presence) {
      case UserPresence.online:
        return 'Active';
      case UserPresence.away:
        return 'Away';
      case UserPresence.offline:
        return 'Offline';
    }
  }

  AppUser copyWith({
    String? id,
    String? displayName,
    String? username,
    String? email,
    String? title,
    int? avatarColorHex,
    UserPresence? presence,
    String? password,
  }) {
    return AppUser(
      id: id ?? this.id,
      displayName: displayName ?? this.displayName,
      username: username ?? this.username,
      email: email ?? this.email,
      title: title ?? this.title,
      avatarColorHex: avatarColorHex ?? this.avatarColorHex,
      presence: presence ?? this.presence,
      password: password ?? this.password,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'displayName': displayName,
        'username': username,
        'email': email,
        'title': title,
        'avatarColorHex': avatarColorHex,
        'presence': presence.name,
        if (password != null) 'password': password,
      };

  factory AppUser.fromJson(Map<String, dynamic> json) {
    final presenceName = json['presence'] as String? ?? 'online';
    final presence = UserPresence.values.firstWhere(
      (value) => value.name == presenceName,
      orElse: () => UserPresence.online,
    );
    return AppUser(
      id: json['id'] as String,
      displayName: json['displayName'] as String,
      username: json['username'] as String,
      email: json['email'] as String,
      title: json['title'] as String? ?? 'Team Member',
      avatarColorHex: json['avatarColorHex'] as int? ?? 0xFF1C9C91,
      presence: presence,
      password: json['password'] as String?,
    );
  }
}
