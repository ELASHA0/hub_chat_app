/// Distinguishes between a channel room and a direct message thread.
enum ConversationType { channel, directMessage }

/// Identifies the currently active conversation in the workspace.
class ConversationTarget {
  const ConversationTarget._({
    required this.type,
    required this.id,
  });

  const ConversationTarget.channel(String channelId)
      : this._(type: ConversationType.channel, id: channelId);

  const ConversationTarget.directMessage(String peerUserId)
      : this._(type: ConversationType.directMessage, id: peerUserId);

  final ConversationType type;
  final String id;

  bool get isChannel => type == ConversationType.channel;
  bool get isDirectMessage => type == ConversationType.directMessage;

  /// Canonical key used to index message lists and unread counts.
  String get conversationId => isChannel ? 'channel:$id' : 'dm:$id';

  @override
  bool operator ==(Object other) {
    return other is ConversationTarget && other.type == type && other.id == id;
  }

  @override
  int get hashCode => Object.hash(type, id);
}
