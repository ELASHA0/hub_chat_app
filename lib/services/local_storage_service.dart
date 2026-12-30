import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/channel_model.dart';
import '../models/message_model.dart';
import '../models/user_model.dart';

/// Persists simulated authentication state, channels, messages, and unread counts
/// locally using [SharedPreferences].
class LocalStorageService {
  LocalStorageService(this._prefs);

  final SharedPreferences _prefs;

  static const String _currentUserKey = 'chat_app_current_user';
  static const String _registeredUsersKey = 'chat_app_registered_users';
  static const String _channelsKey = 'chat_app_channels';
  static const String _messagesKey = 'chat_app_messages';
  static const String _unreadCountsKey = 'chat_app_unread_counts';

  // --- Auth Session ---

  AppUser? loadCurrentUser() {
    final raw = _prefs.getString(_currentUserKey);
    if (raw == null || raw.isEmpty) return null;
    try {
      return AppUser.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } catch (_) {
      return null;
    }
  }

  Future<void> saveCurrentUser(AppUser? user) async {
    if (user == null) {
      await _prefs.remove(_currentUserKey);
    } else {
      await _prefs.setString(_currentUserKey, jsonEncode(user.toJson()));
    }
  }

  List<AppUser>? loadRegisteredUsers() {
    final raw = _prefs.getString(_registeredUsersKey);
    if (raw == null || raw.isEmpty) return null;
    try {
      final list = jsonDecode(raw) as List<dynamic>;
      return list
          .map((item) => AppUser.fromJson(item as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return null;
    }
  }

  Future<void> saveRegisteredUsers(List<AppUser> users) async {
    final encoded = jsonEncode(users.map((u) => u.toJson()).toList());
    await _prefs.setString(_registeredUsersKey, encoded);
  }

  // --- Channels ---

  List<Channel>? loadChannels() {
    final raw = _prefs.getString(_channelsKey);
    if (raw == null || raw.isEmpty) return null;
    try {
      final list = jsonDecode(raw) as List<dynamic>;
      return list
          .map((item) => Channel.fromJson(item as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return null;
    }
  }

  Future<void> saveChannels(List<Channel> channels) async {
    final encoded = jsonEncode(channels.map((c) => c.toJson()).toList());
    await _prefs.setString(_channelsKey, encoded);
  }

  // --- Messages ---

  Map<String, List<ChatMessage>>? loadMessages() {
    final raw = _prefs.getString(_messagesKey);
    if (raw == null || raw.isEmpty) return null;
    try {
      final decoded = jsonDecode(raw) as Map<String, dynamic>;
      return decoded.map((conversationId, value) {
        final items = (value as List<dynamic>)
            .map((item) => ChatMessage.fromJson(item as Map<String, dynamic>))
            .toList();
        return MapEntry(conversationId, items);
      });
    } catch (_) {
      return null;
    }
  }

  Future<void> saveMessages(Map<String, List<ChatMessage>> messages) async {
    final mapped = messages.map(
      (key, list) => MapEntry(key, list.map((m) => m.toJson()).toList()),
    );
    await _prefs.setString(_messagesKey, jsonEncode(mapped));
  }

  // --- Unread Counts ---

  Map<String, int>? loadUnreadCounts() {
    final raw = _prefs.getString(_unreadCountsKey);
    if (raw == null || raw.isEmpty) return null;
    try {
      final decoded = jsonDecode(raw) as Map<String, dynamic>;
      return decoded.map((key, value) => MapEntry(key, value as int));
    } catch (_) {
      return null;
    }
  }

  Future<void> saveUnreadCounts(Map<String, int> unreadCounts) async {
    await _prefs.setString(_unreadCountsKey, jsonEncode(unreadCounts));
  }
}
