import 'dart:io';

class ChatMessage {
  final String text;
  final String role;
  final DateTime timestamp;
  final String? imagePath; // String path na lang para ma-save sa history
  final String? imageUrl;

  ChatMessage({
    required this.text,
    required this.role,
    required this.timestamp,
    this.imagePath,
    this.imageUrl,
  });

  bool get isUserMessage => role == "user";

  // I-load ang File object mula sa path kung kailangan
  File? get imageFile => imagePath != null ? File(imagePath!) : null;

  Map<String, dynamic> toJson() => {
    'text': text,
    'role': role,
    'timestamp': timestamp.toIso8601String(),
    'imagePath': imagePath,
    'imageUrl': imageUrl,
  };

  factory ChatMessage.fromJson(Map<String, dynamic> json) => ChatMessage(
    text: json['text'] as String,
    role: json['role'] as String,
    timestamp: DateTime.parse(json['timestamp'] as String),
    imagePath: json['imagePath'] as String?,
    imageUrl: json['imageUrl'] as String?,
  );
}
