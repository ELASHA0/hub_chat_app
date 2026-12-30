import 'package:flutter/material.dart';

/// Represents a single message inside either a channel or a direct message thread.
class ChatMessage {
  const ChatMessage({
    required this.id,
    required this.conversationId,
    required this.senderId,
    required this.senderName,
    required this.senderColorHex,
    required this.text,
    required this.timestamp,
  });

  final String id;
  final String conversationId;
  final String senderId;
  final String senderName;
  final int senderColorHex;
  final String text;
  final DateTime timestamp;

  Color get senderColor => Color(senderColorHex);

  String get senderInitials {
    final parts = senderName.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty || parts.first.isEmpty) return '?';
    if (parts.length == 1) {
      return parts.first
          .substring(0, parts.first.length >= 2 ? 2 : 1)
          .toUpperCase();
    }
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'conversationId': conversationId,
        'senderId': senderId,
        'senderName': senderName,
        'senderColorHex': senderColorHex,
        'text': text,
        'timestamp': timestamp.toIso8601String(),
      };

  factory ChatMessage.fromJson(Map<String, dynamic> json) {
    return ChatMessage(
      id: json['id'] as String,
      conversationId: json['conversationId'] as String,
      senderId: json['senderId'] as String,
      senderName: json['senderName'] as String,
      senderColorHex: json['senderColorHex'] as int? ?? 0xFF1C9C91,
      text: json['text'] as String,
      timestamp: DateTime.parse(json['timestamp'] as String),
    );
  }
}
