import 'dart:convert';

enum MessageRole { user, model }

class ChatMessage {
  final String id;
  final MessageRole role;
  final String text;
  final DateTime timestamp;
  final String? imagePath;
  final String? audioPath;
  final Duration? audioDuration;
  final bool isError;

  const ChatMessage({
    required this.id,
    required this.role,
    required this.text,
    required this.timestamp,
    this.imagePath,
    this.audioPath,
    this.audioDuration,
    this.isError = false,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'role': role.name,
        'text': text,
        'timestamp': timestamp.toIso8601String(),
        'imagePath': imagePath,
        'audioPath': audioPath,
        'audioDurationMs': audioDuration?.inMilliseconds,
        'isError': isError,
      };

  factory ChatMessage.fromJson(Map<String, dynamic> json) {
    final ms = json['audioDurationMs'] as int?;
    return ChatMessage(
      id: json['id'] as String,
      role: json['role'] == 'user' ? MessageRole.user : MessageRole.model,
      text: json['text'] as String? ?? '',
      timestamp: DateTime.tryParse(json['timestamp'] as String? ?? '') ??
          DateTime.now(),
      imagePath: json['imagePath'] as String?,
      audioPath: json['audioPath'] as String?,
      audioDuration: ms != null ? Duration(milliseconds: ms) : null,
      isError: json['isError'] as bool? ?? false,
    );
  }

  static String encodeList(List<ChatMessage> messages) =>
      jsonEncode(messages.map((m) => m.toJson()).toList());

  static List<ChatMessage> decodeList(String raw) {
    final list = jsonDecode(raw) as List<dynamic>;
    return list
        .map((e) => ChatMessage.fromJson(e as Map<String, dynamic>))
        .toList();
  }
}

class ChatSession {
  final String id;
  final String title;
  final DateTime updatedAt;
  final List<ChatMessage> messages;

  const ChatSession({
    required this.id,
    required this.title,
    required this.updatedAt,
    required this.messages,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'updatedAt': updatedAt.toIso8601String(),
        'messages': messages.map((m) => m.toJson()).toList(),
      };

  factory ChatSession.fromJson(Map<String, dynamic> json) {
    final rawMsgs = json['messages'] as List<dynamic>? ?? [];
    return ChatSession(
      id: json['id'] as String,
      title: json['title'] as String? ?? 'New Chat',
      updatedAt: DateTime.tryParse(json['updatedAt'] as String? ?? '') ??
          DateTime.now(),
      messages: rawMsgs
          .map((e) => ChatMessage.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }
}
