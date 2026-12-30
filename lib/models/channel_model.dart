/// Represents a Slack-like chat room (channel).
class Channel {
  const Channel({
    required this.id,
    required this.name,
    required this.description,
    this.memberCount = 12,
    this.isPrivate = false,
  });

  final String id;
  final String name;
  final String description;
  final int memberCount;
  final bool isPrivate;

  /// Canonical storage key for messages belonging to this channel.
  String get conversationId => 'channel:$id';

  Channel copyWith({
    String? id,
    String? name,
    String? description,
    int? memberCount,
    bool? isPrivate,
  }) {
    return Channel(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      memberCount: memberCount ?? this.memberCount,
      isPrivate: isPrivate ?? this.isPrivate,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'description': description,
        'memberCount': memberCount,
        'isPrivate': isPrivate,
      };

  factory Channel.fromJson(Map<String, dynamic> json) {
    return Channel(
      id: json['id'] as String,
      name: json['name'] as String,
      description: json['description'] as String? ?? '',
      memberCount: json['memberCount'] as int? ?? 8,
      isPrivate: json['isPrivate'] as bool? ?? false,
    );
  }
}
