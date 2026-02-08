import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/chat_message.dart';

class ChatSession {
  final String id;
  final String topic;
  final String title;
  final DateTime lastUpdate;
  final List<ChatMessage> messages;

  ChatSession({
    required this.id,
    required this.topic,
    required this.title,
    required this.lastUpdate,
    required this.messages,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'topic': topic,
        'title': title,
        'lastUpdate': lastUpdate.toIso8601String(),
        'messages': messages.map((m) => m.toJson()).toList(),
      };

  factory ChatSession.fromJson(Map<String, dynamic> json) => ChatSession(
        id: json['id'],
        topic: json['topic'],
        title: json['title'],
        lastUpdate: DateTime.parse(json['lastUpdate']),
        messages: (json['messages'] as List)
            .map((m) => ChatMessage.fromJson(m))
            .toList(),
      );
}

class ChatHistoryService {
  static const String _storageKey = 'chat_sessions_v2';

  Future<List<ChatSession>> getAllSessions() async {
    final prefs = await SharedPreferences.getInstance();
    final data = prefs.getString(_storageKey);
    if (data == null) return [];
    final List decoded = jsonDecode(data);
    return decoded.map((s) => ChatSession.fromJson(s)).toList();
  }

  Future<List<ChatSession>> getSessionsByTopic(String topic) async {
    final all = await getAllSessions();
    return all.where((s) => s.topic == topic).toList()
      ..sort((a, b) => b.lastUpdate.compareTo(a.lastUpdate));
  }

  Future<void> saveSession(ChatSession session) async {
    final all = await getAllSessions();
    final index = all.indexWhere((s) => s.id == session.id);
    if (index != -1) {
      all[index] = session;
    } else {
      all.add(session);
    }
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_storageKey, jsonEncode(all.map((s) => s.toJson()).toList()));
  }

  Future<ChatSession?> getSessionById(String id) async {
    final all = await getAllSessions();
    try {
      return all.firstWhere((s) => s.id == id);
    } catch (_) {
      return null;
    }
  }
}
