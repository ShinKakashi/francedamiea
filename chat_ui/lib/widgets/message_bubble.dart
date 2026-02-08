import 'dart:io';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_markdown/flutter_markdown.dart';
import 'package:share_plus/share_plus.dart';
import '../models/chat_message.dart';

class MessageBubble extends StatelessWidget {
  final ChatMessage message;

  const MessageBubble({super.key, required this.message});

  @override
  Widget build(BuildContext context) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;
    final bubbleColor = _getBubbleColor(context, isDarkMode);
    final textColor = _getTextColor(context, isDarkMode);

    return Align(
      alignment: message.role == 'user'
          ? Alignment.centerRight
          : Alignment.centerLeft,
      child: Column(
        crossAxisAlignment: message.role == 'user' ? CrossAxisAlignment.end : CrossAxisAlignment.start,
        children: [
          Container(
            margin: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: bubbleColor,
              borderRadius: BorderRadius.circular(18),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // WEB vs MOBILE Image Display
                if (message.imagePath != null)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8.0),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: kIsWeb
                        ? Image.network(
                            message.imagePath!,
                            height: 200,
                            width: 250,
                            fit: BoxFit.cover,
                          )
                        : Image.file(
                            File(message.imagePath!),
                            height: 200,
                            width: 250,
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) => const SizedBox.shrink(),
                          ),
                    ),
                  ),
                MarkdownBody(
                  data: message.text,
                  styleSheet: MarkdownStyleSheet(
                    p: TextStyle(color: textColor, fontSize: 16),
                  ),
                ),
              ],
            ),
          ),
          if (message.role == 'model')
            Padding(
              padding: const EdgeInsets.only(left: 12.0, bottom: 8.0),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _ActionButton(
                    icon: Icons.copy_rounded,
                    onTap: () {
                      Clipboard.setData(ClipboardData(text: message.text));
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Copied to clipboard'), duration: Duration(seconds: 1)),
                      );
                    },
                  ),
                  _ActionButton(icon: Icons.thumb_up_outlined, onTap: () {}),
                  _ActionButton(icon: Icons.thumb_down_outlined, onTap: () {}),
                  _ActionButton(
                    icon: Icons.ios_share_rounded,
                    onTap: () {
                      Share.share(message.text);
                    },
                  ),
                  _ActionButton(icon: Icons.refresh_rounded, onTap: () {}),
                  _ActionButton(icon: Icons.more_horiz_rounded, onTap: () {}),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Color _getBubbleColor(BuildContext context, bool isDarkMode) {
    if (message.role == 'user') {
      return isDarkMode ? Colors.blueAccent.withOpacity(0.2) : Colors.blueAccent.withOpacity(0.1);
    }
    return isDarkMode ? Colors.grey[850]! : Colors.grey[100]!;
  }

  Color _getTextColor(BuildContext context, bool isDarkMode) {
    return isDarkMode ? Colors.white : Colors.black;
  }
}

class _ActionButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;

  const _ActionButton({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
        child: Icon(
          icon,
          size: 18,
          color: Colors.grey[600],
        ),
      ),
    );
  }
}
