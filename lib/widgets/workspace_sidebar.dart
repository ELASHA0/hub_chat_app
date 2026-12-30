import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../data/seed_data.dart';
import '../providers/auth_provider.dart';
import '../providers/chat_provider.dart';
import '../theme/app_theme.dart';
import '../utils/validators.dart';
import 'channel_tile.dart';
import 'dm_user_tile.dart';
import 'unread_badge.dart';
import 'user_avatar.dart';

/// Deep navy navigation sidebar listing channels, direct messages,
/// unread badges, and the active user session footer.
class WorkspaceSidebar extends StatefulWidget {
  const WorkspaceSidebar({
    super.key,
    this.onConversationSelected,
  });

  /// Invoked after picking a channel or DM (used to close the drawer on mobile).
  final VoidCallback? onConversationSelected;

  @override
  State<WorkspaceSidebar> createState() => _WorkspaceSidebarState();
}

class _WorkspaceSidebarState extends State<WorkspaceSidebar> {
  bool _channelsExpanded = true;
  bool _dmsExpanded = true;

  Future<void> _showCreateChannelDialog(BuildContext context) async {
    final created = await showDialog<bool>(
      context: context,
      builder: (_) => const _CreateChannelDialog(),
    );
    if (created == true) {
      widget.onConversationSelected?.call();
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final chat = context.watch<ChatProvider>();
    final currentUser = auth.currentUser;

    return Container(
      width: 280,
      color: AppColors.sidebarBg,
      child: SafeArea(
        right: false,
        child: Column(
          children: [
            // Workspace Header
            Container(
              padding: const EdgeInsets.fromLTRB(16, 14, 10, 14),
              decoration: const BoxDecoration(
                color: AppColors.sidebarHeader,
                border: Border(
                  bottom: BorderSide(color: AppColors.sidebarDivider),
                ),
              ),
              child: Row(
                children: [
                  Container(
                    width: 30,
                    height: 30,
                    decoration: BoxDecoration(
                      color: AppColors.teal,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    alignment: Alignment.center,
                    child: const Icon(
                      Icons.forum_rounded,
                      size: 17,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(width: 10),
                  const Expanded(
                    child: Text(
                      SeedData.workspaceName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: AppColors.sidebarTextBright,
                        fontSize: 16.5,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  if (chat.totalUnreadCount > 0) ...[
                    UnreadBadge(count: chat.totalUnreadCount, compact: true),
                    const SizedBox(width: 4),
                  ],
                  Tooltip(
                    message: 'Simulate incoming message',
                    child: IconButton(
                      onPressed: () async {
                        final notice = await chat.simulateIncomingMessage();
                        if (context.mounted) {
                          ScaffoldMessenger.of(context)
                            ..hideCurrentSnackBar()
                            ..showSnackBar(
                              SnackBar(
                                content: Text(notice),
                                duration: const Duration(seconds: 2),
                              ),
                            );
                        }
                      },
                      icon: const Icon(
                        Icons.notifications_active_outlined,
                        color: AppColors.sidebarIcon,
                        size: 19,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Scrollable navigation sections
            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(vertical: 12),
                children: [
                  // Channels Section Header
                  _SectionHeader(
                    title: 'Channels',
                    isExpanded: _channelsExpanded,
                    onToggle: () {
                      setState(() => _channelsExpanded = !_channelsExpanded);
                    },
                    onAdd: () => _showCreateChannelDialog(context),
                    addTooltip: 'Create channel',
                  ),
                  if (_channelsExpanded)
                    ...chat.channels.map((channel) {
                      final isActive = chat.activeTarget.isChannel &&
                          chat.activeTarget.id == channel.id;
                      return ChannelTile(
                        channel: channel,
                        isActive: isActive,
                        unreadCount: chat.unreadCountForChannel(channel.id),
                        onTap: () {
                          chat.selectChannel(channel.id);
                          widget.onConversationSelected?.call();
                        },
                      );
                    }),

                  const SizedBox(height: 18),

                  // Direct Messages Section Header
                  _SectionHeader(
                    title: 'Direct Messages',
                    isExpanded: _dmsExpanded,
                    onToggle: () {
                      setState(() => _dmsExpanded = !_dmsExpanded);
                    },
                  ),
                  if (_dmsExpanded)
                    ...chat.dmUsers.map((user) {
                      final isActive = chat.activeTarget.isDirectMessage &&
                          chat.activeTarget.id == user.id;
                      return DmUserTile(
                        user: user,
                        isActive: isActive,
                        unreadCount: chat.unreadCountForDm(user.id),
                        onTap: () {
                          chat.selectDirectMessage(user.id);
                          widget.onConversationSelected?.call();
                        },
                      );
                    }),
                ],
              ),
            ),

            // Active User Profile & Logout Footer
            if (currentUser != null)
              Container(
                padding: const EdgeInsets.fromLTRB(14, 10, 10, 12),
                decoration: const BoxDecoration(
                  color: AppColors.sidebarHeader,
                  border: Border(
                    top: BorderSide(color: AppColors.sidebarDivider),
                  ),
                ),
                child: Row(
                  children: [
                    UserAvatar(
                      initials: currentUser.initials,
                      backgroundColor: currentUser.avatarColor,
                      size: 34,
                      presence: currentUser.presence,
                      presenceBorderColor: AppColors.sidebarHeader,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            currentUser.displayName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: AppColors.sidebarTextBright,
                              fontSize: 13.5,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          Text(
                            '@${currentUser.username}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: AppColors.sidebarIcon,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Tooltip(
                      message: 'Sign out',
                      child: IconButton(
                        onPressed: () async {
                          final confirmed = await showDialog<bool>(
                            context: context,
                            builder: (dialogContext) => AlertDialog(
                              title: const Text('Sign out?'),
                              content: const Text(
                                'Your local messages and channels will remain saved on this device.',
                              ),
                              actions: [
                                TextButton(
                                  onPressed: () =>
                                      Navigator.of(dialogContext).pop(false),
                                  child: const Text('Cancel'),
                                ),
                                FilledButton(
                                  style: FilledButton.styleFrom(
                                    backgroundColor: AppColors.error,
                                  ),
                                  onPressed: () =>
                                      Navigator.of(dialogContext).pop(true),
                                  child: const Text('Sign out'),
                                ),
                              ],
                            ),
                          );
                          if (confirmed == true) {
                            await auth.logout();
                          }
                        },
                        icon: const Icon(
                          Icons.logout_rounded,
                          color: AppColors.sidebarIcon,
                          size: 19,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({
    required this.title,
    required this.isExpanded,
    required this.onToggle,
    this.onAdd,
    this.addTooltip,
  });

  final String title;
  final bool isExpanded;
  final VoidCallback onToggle;
  final VoidCallback? onAdd;
  final String? addTooltip;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 0, 8, 4),
      child: Row(
        children: [
          Expanded(
            child: InkWell(
              onTap: onToggle,
              borderRadius: BorderRadius.circular(6),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 2),
                child: Row(
                  children: [
                    Icon(
                      isExpanded
                          ? Icons.arrow_drop_down_rounded
                          : Icons.arrow_right_rounded,
                      color: AppColors.sidebarIcon,
                      size: 20,
                    ),
                    const SizedBox(width: 2),
                    Text(
                      title,
                      style: const TextStyle(
                        color: AppColors.sidebarText,
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.2,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          if (onAdd != null)
            Tooltip(
              message: addTooltip ?? 'Add',
              child: InkWell(
                onTap: onAdd,
                borderRadius: BorderRadius.circular(6),
                child: const Padding(
                  padding: EdgeInsets.all(4),
                  child: Icon(
                    Icons.add_rounded,
                    color: AppColors.sidebarIcon,
                    size: 19,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Modal dialog for creating a new workspace channel.
/// Owns its [TextEditingController] instances so they are only disposed after
/// the dialog route's exit animation completes.
class _CreateChannelDialog extends StatefulWidget {
  const _CreateChannelDialog();

  @override
  State<_CreateChannelDialog> createState() => _CreateChannelDialogState();
}

class _CreateChannelDialogState extends State<_CreateChannelDialog> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _descController = TextEditingController();

  bool _isPrivate = false;
  bool _isSubmitting = false;
  String? _duplicateError;

  @override
  void dispose() {
    _nameController.dispose();
    _descController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_isSubmitting || !_formKey.currentState!.validate()) return;

    setState(() => _isSubmitting = true);
    final chat = context.read<ChatProvider>();
    final created = await chat.createChannel(
      rawName: _nameController.text,
      description: _descController.text,
      isPrivate: _isPrivate,
    );

    if (!mounted) return;

    if (!created) {
      setState(() {
        _isSubmitting = false;
        _duplicateError = 'A channel with that name already exists.';
      });
      return;
    }

    Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text(
        'Create a channel',
        style: TextStyle(fontWeight: FontWeight.w800),
      ),
      content: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextFormField(
                controller: _nameController,
                autofocus: true,
                textInputAction: TextInputAction.next,
                decoration: InputDecoration(
                  labelText: 'Channel name',
                  hintText: 'e.g. mobile-team',
                  prefixIcon: Icon(
                    _isPrivate ? Icons.lock_rounded : Icons.tag_rounded,
                    size: 18,
                  ),
                  errorText: _duplicateError,
                ),
                validator: Validators.channelName,
                onChanged: (_) {
                  if (_duplicateError != null) {
                    setState(() => _duplicateError = null);
                  }
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _descController,
                decoration: const InputDecoration(
                  labelText: 'Description (optional)',
                  hintText: 'What is this channel about?',
                ),
                maxLines: 2,
              ),
              const SizedBox(height: 8),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                value: _isPrivate,
                title: const Text(
                  'Make private',
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                ),
                onChanged: (value) {
                  setState(() => _isPrivate = value);
                },
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: _isSubmitting ? null : () => Navigator.of(context).pop(false),
          child: const Text('Cancel'),
        ),
        FilledButton(
          style: FilledButton.styleFrom(
            backgroundColor: AppColors.teal,
          ),
          onPressed: _isSubmitting ? null : _submit,
          child: const Text('Create'),
        ),
      ],
    );
  }
}
