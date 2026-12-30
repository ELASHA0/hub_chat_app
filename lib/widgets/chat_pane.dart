import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/message_model.dart';
import '../providers/auth_provider.dart';
import '../providers/chat_provider.dart';
import '../theme/app_theme.dart';
import '../utils/date_formatter.dart';
import 'message_bubble.dart';
import 'message_composer.dart';
import 'unread_badge.dart';
import 'user_avatar.dart';

/// Main messages screen displaying the active channel or DM thread,
/// optional in-conversation keyword search bar, scrollable timeline, and composer.
class ChatPane extends StatefulWidget {
  const ChatPane({
    super.key,
    required this.showMenuButton,
    this.onMenuPressed,
  });

  final bool showMenuButton;
  final VoidCallback? onMenuPressed;

  @override
  State<ChatPane> createState() => _ChatPaneState();
}

class _ChatPaneState extends State<ChatPane> {
  final ScrollController _scrollController = ScrollController();
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocusNode = FocusNode();

  String? _lastConversationId;
  int _lastMessageCount = 0;

  @override
  void dispose() {
    _scrollController.dispose();
    _searchController.dispose();
    _searchFocusNode.dispose();
    super.dispose();
  }

  void _scrollToBottom({bool animated = true}) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scrollController.hasClients) return;
      final targetOffset = _scrollController.position.maxScrollExtent;
      if (animated) {
        _scrollController.animateTo(
          targetOffset,
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOutCubic,
        );
      } else {
        _scrollController.jumpTo(targetOffset);
      }
    });
  }

  bool _shouldGroupWithPrevious(List<ChatMessage> messages, int index) {
    if (index == 0) return false;
    final previous = messages[index - 1];
    final current = messages[index];
    if (previous.senderId != current.senderId) return false;
    if (!DateFormatter.isSameDay(previous.timestamp, current.timestamp)) {
      return false;
    }
    return current.timestamp.difference(previous.timestamp).inMinutes <= 5;
  }

  @override
  Widget build(BuildContext context) {
    final chat = context.watch<ChatProvider>();
    final currentUser = context.watch<AuthProvider>().currentUser;
    final activeChannel = chat.activeChannel;
    final activeDmUser = chat.activeDmUser;
    final messages = chat.activeMessages;
    final conversationId = chat.activeTarget.conversationId;

    // Reset search text controller when changing conversations.
    if (_lastConversationId != conversationId) {
      _lastConversationId = conversationId;
      _lastMessageCount = messages.length;
      if (_searchController.text.isNotEmpty) {
        _searchController.clear();
      }
      _scrollToBottom(animated: false);
    } else if (messages.length > _lastMessageCount && !chat.filterMatchesOnly) {
      _lastMessageCount = messages.length;
      _scrollToBottom(animated: true);
    } else {
      _lastMessageCount = messages.length;
    }

    final headerTitle = activeChannel != null
        ? activeChannel.name
        : activeDmUser?.displayName ?? 'Conversation';
    final headerSubtitle = activeChannel != null
        ? activeChannel.description
        : '${activeDmUser?.title ?? 'Teammate'} • ${activeDmUser?.presenceLabel ?? 'Active'}';
    final composerHint = activeChannel != null
        ? 'Message #${activeChannel.name}'
        : 'Message ${activeDmUser?.displayName ?? ''}';

    final otherUnread = chat.totalUnreadExcludingActive;

    return ColoredBox(
      color: AppColors.iceWhite,
      child: Column(
        children: [
          // Top Conversation Header
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: const BoxDecoration(
              color: AppColors.surface,
              border: Border(bottom: BorderSide(color: AppColors.border)),
            ),
            child: SafeArea(
              bottom: false,
              left: false,
              child: Row(
                children: [
                  if (widget.showMenuButton)
                    Stack(
                      clipBehavior: Clip.none,
                      children: [
                        IconButton(
                          tooltip: 'Open channels',
                          onPressed: widget.onMenuPressed,
                          icon: const Icon(Icons.menu_rounded),
                        ),
                        if (otherUnread > 0)
                          Positioned(
                            right: 4,
                            top: 4,
                            child: UnreadBadge(
                              count: otherUnread,
                              compact: true,
                              backgroundColor: AppColors.unreadBadgeOnLight,
                              textColor: Colors.white,
                            ),
                          ),
                      ],
                    ),
                  if (activeChannel != null) ...[
                    Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: AppColors.teal.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Icon(
                        activeChannel.isPrivate
                            ? Icons.lock_rounded
                            : Icons.tag_rounded,
                        size: 18,
                        color: AppColors.teal,
                      ),
                    ),
                    const SizedBox(width: 10),
                  ] else if (activeDmUser != null) ...[
                    UserAvatar(
                      initials: activeDmUser.initials,
                      backgroundColor: activeDmUser.avatarColor,
                      size: 34,
                      presence: activeDmUser.presence,
                      presenceBorderColor: AppColors.surface,
                    ),
                    const SizedBox(width: 10),
                  ],
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          activeChannel != null ? '#$headerTitle' : headerTitle,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w800,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        Text(
                          headerSubtitle,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 12.5,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (activeChannel != null &&
                      MediaQuery.sizeOf(context).width >= 520) ...[
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.background,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.people_outline_rounded,
                            size: 15,
                            color: AppColors.textSecondary,
                          ),
                          const SizedBox(width: 5),
                          Text(
                            '${activeChannel.memberCount}',
                            style: const TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w600,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 6),
                  ],
                  IconButton(
                    tooltip: chat.isSearchOpen
                        ? 'Close search'
                        : 'Search messages',
                    isSelected: chat.isSearchOpen,
                    style: IconButton.styleFrom(
                      backgroundColor: chat.isSearchOpen
                          ? AppColors.infoSurface
                          : Colors.transparent,
                    ),
                    onPressed: () {
                      final willOpen = !chat.isSearchOpen;
                      chat.toggleSearch();
                      if (willOpen) {
                        WidgetsBinding.instance.addPostFrameCallback((_) {
                          _searchFocusNode.requestFocus();
                        });
                      } else {
                        _searchController.clear();
                      }
                    },
                    icon: Icon(
                      chat.isSearchOpen
                          ? Icons.search_off_rounded
                          : Icons.search_rounded,
                      color: chat.isSearchOpen
                          ? AppColors.teal
                          : AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Bonus: Search bar with match highlighting & filter chip
          if (chat.isSearchOpen)
            _SearchBar(
              controller: _searchController,
              focusNode: _searchFocusNode,
              hintText: activeChannel != null
                  ? 'Search in #${activeChannel.name}...'
                  : 'Search conversation with ${activeDmUser?.displayName ?? ''}...',
              query: chat.searchQuery,
              matchingMessageCount: chat.matchingMessageCount,
              totalOccurrences: chat.totalKeywordOccurrences,
              filterMatchesOnly: chat.filterMatchesOnly,
              onChanged: chat.setSearchQuery,
              onClear: () {
                _searchController.clear();
                chat.clearSearchQuery();
              },
              onToggleFilter: chat.toggleFilterMatchesOnly,
            ),

          // Scrollable Messages Timeline (latest messages at the bottom)
          Expanded(
            child: messages.isEmpty
                ? _EmptyMessagesState(
                    isSearchActive: chat.searchQuery.trim().isNotEmpty,
                    query: chat.searchQuery,
                    title: activeChannel != null
                        ? '#${activeChannel.name}'
                        : activeDmUser?.displayName ?? 'this thread',
                  )
                : ListView.builder(
                    controller: _scrollController,
                    padding: const EdgeInsets.only(top: 8, bottom: 16),
                    itemCount: messages.length,
                    itemBuilder: (context, index) {
                      final message = messages[index];
                      final showDayDivider = index == 0 ||
                          !DateFormatter.isSameDay(
                            messages[index - 1].timestamp,
                            message.timestamp,
                          );
                      final isGrouped =
                          !showDayDivider && _shouldGroupWithPrevious(messages, index);

                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          if (showDayDivider)
                            DayDivider(
                              label: DateFormatter.formatDayDivider(
                                message.timestamp,
                              ),
                            ),
                          MessageBubble(
                            message: message,
                            isCurrentUser:
                                currentUser != null && message.senderId == currentUser.id,
                            isGrouped: isGrouped,
                            searchQuery: chat.searchQuery,
                          ),
                        ],
                      );
                    },
                  ),
          ),

          // Message Composer
          MessageComposer(
            hintText: composerHint,
            onSend: chat.sendMessage,
          ),
        ],
      ),
    );
  }
}

class _SearchBar extends StatelessWidget {
  const _SearchBar({
    required this.controller,
    required this.focusNode,
    required this.hintText,
    required this.query,
    required this.matchingMessageCount,
    required this.totalOccurrences,
    required this.filterMatchesOnly,
    required this.onChanged,
    required this.onClear,
    required this.onToggleFilter,
  });

  final TextEditingController controller;
  final FocusNode focusNode;
  final String hintText;
  final String query;
  final int matchingMessageCount;
  final int totalOccurrences;
  final bool filterMatchesOnly;
  final ValueChanged<String> onChanged;
  final VoidCallback onClear;
  final VoidCallback onToggleFilter;

  @override
  Widget build(BuildContext context) {
    final hasQuery = query.trim().isNotEmpty;

    return Container(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 10),
      decoration: const BoxDecoration(
        color: AppColors.infoSurface,
        border: Border(bottom: BorderSide(color: AppColors.border)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: SizedBox(
                  height: 40,
                  child: TextField(
                    controller: controller,
                    focusNode: focusNode,
                    onChanged: onChanged,
                    style: const TextStyle(fontSize: 14),
                    decoration: InputDecoration(
                      hintText: hintText,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 0,
                      ),
                      prefixIcon: const Icon(Icons.search_rounded, size: 19),
                      suffixIcon: hasQuery
                          ? IconButton(
                              tooltip: 'Clear search',
                              onPressed: onClear,
                              icon: const Icon(Icons.close_rounded, size: 18),
                            )
                          : null,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              FilterChip(
                label: const Text('Matches only'),
                selected: filterMatchesOnly,
                onSelected: hasQuery ? (_) => onToggleFilter() : null,
                selectedColor: AppColors.mint.withValues(alpha: 0.35),
                checkmarkColor: AppColors.navy,
                labelStyle: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                  color: filterMatchesOnly
                      ? AppColors.navy
                      : AppColors.textSecondary,
                ),
              ),
            ],
          ),
          if (hasQuery) ...[
            const SizedBox(height: 6),
            Text(
              matchingMessageCount == 0
                  ? 'No messages match "$query".'
                  : '$totalOccurrences match${totalOccurrences == 1 ? '' : 'es'} across $matchingMessageCount message${matchingMessageCount == 1 ? '' : 's'} — highlighted below.',
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: AppColors.tealDark,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _EmptyMessagesState extends StatelessWidget {
  const _EmptyMessagesState({
    required this.isSearchActive,
    required this.query,
    required this.title,
  });

  final bool isSearchActive;
  final String query;
  final String title;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.background,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Icon(
                isSearchActive
                    ? Icons.search_off_rounded
                    : Icons.chat_bubble_outline_rounded,
                size: 32,
                color: AppColors.textMuted,
              ),
            ),
            const SizedBox(height: 14),
            Text(
              isSearchActive
                  ? 'No matches found'
                  : 'This is the very beginning of $title',
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 16.5,
                fontWeight: FontWeight.w800,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              isSearchActive
                  ? 'Try searching for a different keyword than "$query".'
                  : 'Send a message below to kick off the conversation.',
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 14,
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
