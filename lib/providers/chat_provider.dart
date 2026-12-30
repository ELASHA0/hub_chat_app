import 'dart:collection';
import 'dart:math';

import 'package:flutter/foundation.dart';

import '../data/seed_data.dart';
import '../models/channel_model.dart';
import '../models/conversation_target.dart';
import '../models/message_model.dart';
import '../models/user_model.dart';
import '../services/local_storage_service.dart';

/// Global state manager for channels, direct messages, active conversation,
/// real-time unread counts, and in-channel message search.
class ChatProvider extends ChangeNotifier {
  ChatProvider({required LocalStorageService storage}) : _storage = storage {
    _hydrate();
  }

  final LocalStorageService _storage;
  final Random _random = Random();

  static const List<String> _simulatedReplies = [
    'Just pushed an update — let me know what you think!',
    'Could someone double-check the latest changes before standup?',
    'Heads up: I added a few notes to the design spec.',
    'Quick question: are we still targeting Friday for the release APK?',
    'Looks great on mobile! The unread badge updates instantaneously.',
  ];

  AppUser? _currentUser;
  List<Channel> _channels = [];
  List<AppUser> _dmUsers = [];
  Map<String, List<ChatMessage>> _messagesByConversation = {};
  Map<String, int> _unreadCounts = {};
  ConversationTarget _activeTarget = const ConversationTarget.channel('general');
  String _searchQuery = '';
  bool _isSearchOpen = false;
  bool _filterMatchesOnly = false;

  // --- Getters ---

  AppUser? get currentUser => _currentUser;
  UnmodifiableListView<Channel> get channels => UnmodifiableListView(_channels);
  UnmodifiableListView<AppUser> get dmUsers => UnmodifiableListView(_dmUsers);
  ConversationTarget get activeTarget => _activeTarget;
  String get searchQuery => _searchQuery;
  bool get isSearchOpen => _isSearchOpen;
  bool get filterMatchesOnly => _filterMatchesOnly;

  /// Returns the currently selected [Channel], or `null` if a DM is active.
  Channel? get activeChannel {
    if (!_activeTarget.isChannel) return null;
    return _channels.where((c) => c.id == _activeTarget.id).firstOrNull;
  }

  /// Returns the currently selected DM [AppUser], or `null` if a channel is active.
  AppUser? get activeDmUser {
    if (!_activeTarget.isDirectMessage) return null;
    return _dmUsers.where((u) => u.id == _activeTarget.id).firstOrNull;
  }

  /// Messages for the active conversation, optionally filtered by [searchQuery].
  List<ChatMessage> get activeMessages {
    final all = _messagesByConversation[_activeTarget.conversationId] ?? [];
    if (!_filterMatchesOnly || _searchQuery.trim().isEmpty) {
      return List.unmodifiable(all);
    }
    final query = _searchQuery.trim().toLowerCase();
    return List.unmodifiable(
      all.where((m) => m.text.toLowerCase().contains(query)),
    );
  }

  /// Total number of messages in the active conversation matching [searchQuery].
  int get matchingMessageCount {
    final query = _searchQuery.trim().toLowerCase();
    if (query.isEmpty) return 0;
    final all = _messagesByConversation[_activeTarget.conversationId] ?? [];
    return all.where((m) => m.text.toLowerCase().contains(query)).length;
  }

  /// Total keyword occurrences across the active conversation.
  int get totalKeywordOccurrences {
    final query = _searchQuery.trim().toLowerCase();
    if (query.isEmpty) return 0;
    final all = _messagesByConversation[_activeTarget.conversationId] ?? [];
    var count = 0;
    for (final message in all) {
      final text = message.text.toLowerCase();
      var startIndex = 0;
      while (true) {
        final found = text.indexOf(query, startIndex);
        if (found == -1) break;
        count++;
        startIndex = found + query.length;
      }
    }
    return count;
  }

  /// Unread message count for a specific channel.
  int unreadCountForChannel(String channelId) {
    return _unreadCounts['channel:$channelId'] ?? 0;
  }

  /// Unread message count for a specific DM peer.
  int unreadCountForDm(String peerUserId) {
    return _unreadCounts['dm:$peerUserId'] ?? 0;
  }

  /// Total unread messages across every channel and DM.
  int get totalUnreadCount {
    return _unreadCounts.values.fold(0, (sum, value) => sum + value);
  }

  /// Total unread messages in conversations other than the active one.
  int get totalUnreadExcludingActive {
    final activeKey = _activeTarget.conversationId;
    return _unreadCounts.entries
        .where((entry) => entry.key != activeKey)
        .fold(0, (sum, entry) => sum + entry.value);
  }

  /// Latest message preview for a given conversation key.
  ChatMessage? lastMessageFor(String conversationId) {
    final list = _messagesByConversation[conversationId];
    if (list == null || list.isEmpty) return null;
    return list.last;
  }

  // --- Initialization & Auth Sync ---

  void _hydrate() {
    _channels = _storage.loadChannels() ?? List<Channel>.from(SeedData.channels);
    _dmUsers = List<AppUser>.from(SeedData.peers);
    _messagesByConversation =
        _storage.loadMessages() ?? SeedData.initialMessages();
    _unreadCounts = _storage.loadUnreadCounts() ?? SeedData.initialUnreadCounts();

    // Ensure the initially active channel exists and starts marked as read.
    if (_channels.isNotEmpty) {
      _activeTarget = ConversationTarget.channel(_channels.first.id);
      _unreadCounts[_activeTarget.conversationId] = 0;
    }
  }

  /// Updates the active authenticated user from [AuthProvider].
  /// Called from `ChangeNotifierProxyProvider.update`, so it must not invoke
  /// `notifyListeners()` synchronously during a build frame.
  void syncCurrentUser(AppUser? user) {
    if (_currentUser?.id == user?.id) return;
    _currentUser = user;
    // Close any lingering search UI on sign-in/sign-out transitions.
    if (user == null) {
      _isSearchOpen = false;
      _searchQuery = '';
      _filterMatchesOnly = false;
    }
  }

  // --- Navigation & Unread Tracking ---

  /// Opens a channel thread and clears its unread badge in real time.
  void selectChannel(String channelId) {
    _selectTarget(ConversationTarget.channel(channelId));
  }

  /// Opens a direct message thread and clears its unread badge in real time.
  void selectDirectMessage(String peerUserId) {
    _selectTarget(ConversationTarget.directMessage(peerUserId));
  }

  void _selectTarget(ConversationTarget target) {
    final targetChanged = _activeTarget != target;
    _activeTarget = target;

    final key = target.conversationId;
    final hadUnread = (_unreadCounts[key] ?? 0) > 0;
    if (hadUnread) {
      _unreadCounts[key] = 0;
      _storage.saveUnreadCounts(_unreadCounts);
    }

    if (targetChanged) {
      _searchQuery = '';
      _filterMatchesOnly = false;
      _isSearchOpen = false;
    }

    if (targetChanged || hadUnread) {
      notifyListeners();
    }
  }

  /// Manually marks a conversation unread (useful for testing unread badges).
  void markConversationUnread(ConversationTarget target) {
    final key = target.conversationId;
    final current = _unreadCounts[key] ?? 0;
    _unreadCounts[key] = current + 1;
    _storage.saveUnreadCounts(_unreadCounts);
    notifyListeners();
  }

  // --- Messaging ---

  /// Sends a new message into the currently active channel or DM thread.
  Future<void> sendMessage(String rawText) async {
    final text = rawText.trim();
    final sender = _currentUser;
    if (text.isEmpty || sender == null) return;

    final conversationId = _activeTarget.conversationId;
    final newMessage = ChatMessage(
      id: 'msg_${DateTime.now().microsecondsSinceEpoch}',
      conversationId: conversationId,
      senderId: sender.id,
      senderName: sender.displayName,
      senderColorHex: sender.avatarColorHex,
      text: text,
      timestamp: DateTime.now(),
    );

    final updatedList = [...?_messagesByConversation[conversationId], newMessage];
    _messagesByConversation[conversationId] = updatedList;
    _unreadCounts[conversationId] = 0;

    // Clear active match filter so the sender immediately sees their message.
    if (_filterMatchesOnly) {
      _filterMatchesOnly = false;
    }

    await Future.wait([
      _storage.saveMessages(_messagesByConversation),
      _storage.saveUnreadCounts(_unreadCounts),
    ]);

    notifyListeners();
  }

  /// Creates a new workspace channel and opens it immediately.
  Future<bool> createChannel({
    required String rawName,
    String description = '',
    bool isPrivate = false,
  }) async {
    final normalized = rawName.trim().toLowerCase().replaceAll(' ', '-');
    if (normalized.isEmpty) return false;
    if (_channels.any((c) => c.name.toLowerCase() == normalized)) {
      return false;
    }

    final channel = Channel(
      id: normalized,
      name: normalized,
      description: description.trim().isEmpty
          ? 'Team discussions in #$normalized.'
          : description.trim(),
      memberCount: 1 + _dmUsers.length,
      isPrivate: isPrivate,
    );

    _channels = [..._channels, channel];
    _messagesByConversation[channel.conversationId] = [];
    _unreadCounts[channel.conversationId] = 0;
    _activeTarget = ConversationTarget.channel(channel.id);

    await Future.wait([
      _storage.saveChannels(_channels),
      _storage.saveMessages(_messagesByConversation),
      _storage.saveUnreadCounts(_unreadCounts),
    ]);

    notifyListeners();
    return true;
  }

  /// Simulates an incoming message from a teammate in a non-active conversation
  /// (or the active one if none exist) to demonstrate real-time unread badges.
  Future<String> simulateIncomingMessage() async {
    final peer = _dmUsers[_random.nextInt(_dmUsers.length)];
    final candidates = <ConversationTarget>[
      ..._channels.map((c) => ConversationTarget.channel(c.id)),
      ..._dmUsers.map((u) => ConversationTarget.directMessage(u.id)),
    ].where((t) => t != _activeTarget).toList();

    final target = candidates.isNotEmpty
        ? candidates[_random.nextInt(candidates.length)]
        : _activeTarget;
    final conversationId = target.conversationId;
    final text = _simulatedReplies[_random.nextInt(_simulatedReplies.length)];

    final incoming = ChatMessage(
      id: 'sim_${DateTime.now().microsecondsSinceEpoch}',
      conversationId: conversationId,
      senderId: peer.id,
      senderName: peer.displayName,
      senderColorHex: peer.avatarColorHex,
      text: text,
      timestamp: DateTime.now(),
    );

    _messagesByConversation[conversationId] = [
      ...?_messagesByConversation[conversationId],
      incoming,
    ];

    if (target != _activeTarget) {
      _unreadCounts[conversationId] = (_unreadCounts[conversationId] ?? 0) + 1;
    }

    await Future.wait([
      _storage.saveMessages(_messagesByConversation),
      _storage.saveUnreadCounts(_unreadCounts),
    ]);

    notifyListeners();

    if (target.isChannel) {
      final channel = _channels.where((c) => c.id == target.id).firstOrNull;
      return '${peer.displayName} posted in #${channel?.name ?? target.id}';
    }
    final user = _dmUsers.where((u) => u.id == target.id).firstOrNull;
    return 'New DM from ${user?.displayName ?? peer.displayName}';
  }

  // --- Bonus: Message Search ---

  void toggleSearch() {
    _isSearchOpen = !_isSearchOpen;
    if (!_isSearchOpen) {
      _searchQuery = '';
      _filterMatchesOnly = false;
    }
    notifyListeners();
  }

  void setSearchQuery(String query) {
    if (_searchQuery == query) return;
    _searchQuery = query;
    notifyListeners();
  }

  void clearSearchQuery() {
    if (_searchQuery.isEmpty && !_filterMatchesOnly) return;
    _searchQuery = '';
    _filterMatchesOnly = false;
    notifyListeners();
  }

  void toggleFilterMatchesOnly() {
    _filterMatchesOnly = !_filterMatchesOnly;
    notifyListeners();
  }
}
