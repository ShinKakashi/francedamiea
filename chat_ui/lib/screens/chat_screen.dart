import 'dart:io';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:uuid/uuid.dart';
import '../models/chat_message.dart';
import '../services/chat_history_service.dart';
import '../widgets/message_bubble.dart';
import '../widgets/input_bar.dart';
import '../services/gemini_service.dart';
import '../services/localization_service.dart';

class ChatScreen extends StatefulWidget {
  final String topic;
  final String? sessionId;

  const ChatScreen({super.key, required this.topic, this.sessionId});

  @override
  _ChatScreenState createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  late String _currentSessionId;
  List<ChatMessage> messages = [];
  final ScrollController scrollController = ScrollController();
  final ChatHistoryService _chatHistoryService = ChatHistoryService();
  final LocalizationService _loc = LocalizationService();
  final TextEditingController textController = TextEditingController();
  bool _isLoading = false;
  XFile? _pickedFile;
  Map<String, List<ChatSession>> _groupedSessions = {};

  @override
  void initState() {
    super.initState();
    _currentSessionId = widget.sessionId ?? const Uuid().v4();
    _loadSession();
    _loadTopicHistory();
  }

  Future<void> _loadSession() async {
    if (widget.sessionId != null) {
      final session = await _chatHistoryService.getSessionById(widget.sessionId!);
      if (session != null) {
        setState(() {
          messages = List.from(session.messages);
        });
        scrollToBottom();
      }
    } else {
      addMessage('${_loc.getTranslate('try_saying')} ${_loc.getTranslate(widget.topic)}.', 'model');
    }
  }

  Future<void> _loadTopicHistory() async {
    final sessions = await _chatHistoryService.getSessionsByTopic(widget.topic);
    final Map<String, List<ChatSession>> grouped = {};
    final now = DateTime.now();

    for (final s in sessions) {
      final diff = now.difference(s.lastUpdate).inDays;
      String group;
      if (diff == 0 && now.day == s.lastUpdate.day) {
        group = _loc.getTranslate('today');
      } else if (diff <= 7) {
        group = _loc.getTranslate('previous_7_days');
      } else {
        group = _loc.getTranslate('older');
      }
      grouped.putIfAbsent(group, () => []).add(s);
    }

    if (mounted) {
      setState(() {
        _groupedSessions = grouped;
      });
    }
  }

  void _startNewChat() {
    Navigator.of(context).popUntil((route) => route.isFirst);
  }

  Future<void> _saveCurrentSession() async {
    if (messages.length <= 1) return;

    String title = messages.firstWhere((m) => m.role == 'user',
        orElse: () => ChatMessage(text: 'New Chat', role: 'user', timestamp: DateTime.now())).text;
    if (title.length > 40) title = '${title.substring(0, 40)}...';

    final session = ChatSession(
      id: _currentSessionId,
      topic: widget.topic,
      title: title,
      lastUpdate: DateTime.now(),
      messages: messages,
    );
    await _chatHistoryService.saveSession(session);
    _loadTopicHistory();
  }

  void addMessage(String text, String role, {String? imagePath, String? imageUrl}) {
    if (!mounted) return;
    setState(() {
      messages.add(ChatMessage(
        text: text,
        role: role,
        timestamp: DateTime.now(),
        imagePath: imagePath,
        imageUrl: imageUrl,
      ));
    });
    scrollToBottom();
  }

  void scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (scrollController.hasClients) {
        scrollController.animateTo(
          scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  Future<void> handleSend(String text) async {
    final currentImagePath = _pickedFile?.path;
    addMessage(text, "user", imagePath: currentImagePath);
    setState(() => _isLoading = true);

    // Get current language name for prompt
    final currentLanguageName = _loc.currentLanguage.name;

    try {
      String aiResponse;
      if (_pickedFile != null) {
        if (kIsWeb) {
           aiResponse = "Image analysis is currently more stable on Mobile.";
        } else {
           aiResponse = await GeminiService.sendMultiModalMessage(
             text.isEmpty ? "Analyze this" : text,
             File(_pickedFile!.path),
             topic: widget.topic,
             language: currentLanguageName, // Pass language to AI
           );
        }
      } else {
        aiResponse = await GeminiService.sendMultiTurnMessage(
          messages,
          text,
          topic: widget.topic,
          language: currentLanguageName, // Pass language to AI
        );
      }

      addMessage(aiResponse, "model");
      await _saveCurrentSession();
    } catch (e) {
      addMessage('Error: $e', "model");
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
          _pickedFile = null;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_loc.getTranslate(widget.topic))),
      drawer: Drawer(
        child: Column(
          children: [
            SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.auto_awesome, color: Colors.blue),
                        const SizedBox(width: 10),
                        Text(_loc.getTranslate(widget.topic), style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                      ],
                    ),
                    const SizedBox(height: 20),
                    OutlinedButton.icon(
                      onPressed: _startNewChat,
                      icon: const Icon(Icons.add),
                      label: Text(_loc.getTranslate('new_chat')),
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size(double.infinity, 50),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const Divider(),
            Expanded(
              child: ListView(
                padding: EdgeInsets.zero,
                children: _groupedSessions.entries.map((entry) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                        child: Text(entry.key, style: TextStyle(color: Colors.grey[600], fontWeight: FontWeight.bold, fontSize: 12)),
                      ),
                      ...entry.value.map((s) => ListTile(
                            title: Text(s.title, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 14)),
                            selected: s.id == _currentSessionId,
                            selectedTileColor: Colors.blue.withOpacity(0.1),
                            onTap: () {
                              Navigator.pop(context);
                              Navigator.pushReplacement(
                                context,
                                MaterialPageRoute(builder: (context) => ChatScreen(topic: widget.topic, sessionId: s.id)),
                              );
                            },
                          )),
                    ],
                  );
                }).toList(),
              ),
            ),
          ],
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              controller: scrollController,
              itemCount: messages.length,
              itemBuilder: (context, index) => MessageBubble(message: messages[index]),
            ),
          ),
          if (_isLoading)
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: LinearProgressIndicator(),
            ),
          InputBar(
            onSendMessage: handleSend,
            onPickImage: () async {
               final picked = await ImagePicker().pickImage(source: ImageSource.gallery);
               if (picked != null) {
                 setState(() => _pickedFile = picked);
               }
            },
            selectedImage: _pickedFile,
            onRemoveImage: () => setState(() => _pickedFile = null),
            textController: textController,
          ),
        ],
      ),
    );
  }
}
