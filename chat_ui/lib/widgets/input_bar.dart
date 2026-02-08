import 'dart:async';
import 'dart:io';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;
import 'package:permission_handler/permission_handler.dart';
import 'package:image_picker/image_picker.dart';

class InputBar extends StatefulWidget {
  final Function(String) onSendMessage;
  final VoidCallback? onPickImage;
  final TextEditingController textController;
  final XFile? selectedImage;
  final VoidCallback? onRemoveImage;

  const InputBar({
    super.key,
    required this.onSendMessage,
    this.onPickImage,
    required this.textController,
    this.selectedImage,
    this.onRemoveImage,
  });

  @override
  State<InputBar> createState() => _InputBarState();
}

class _InputBarState extends State<InputBar> with SingleTickerProviderStateMixin {
  final stt.SpeechToText _speech = stt.SpeechToText();
  bool _isListening = false;
  String _recognizedWords = '';
  late AnimationController _rippleController;
  Timer? _autoSendTimer;
  Function(void Function())? _modalSetState;

  List<stt.LocaleName> _availableLocales = [];
  String _selectedLocaleId = '';

  @override
  void initState() {
    super.initState();
    _requestPermission();
    _initSpeech();
    _rippleController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    );
  }

  @override
  void dispose() {
    _rippleController.dispose();
    _autoSendTimer?.cancel();
    super.dispose();
  }

  Future<void> _requestPermission() async {
    await Permission.microphone.request();
  }

  Future<void> _initSpeech() async {
    bool available = await _speech.initialize();
    if (available) {
      _availableLocales = await _speech.locales();
      var systemLocale = await _speech.systemLocale();
      if (mounted) {
        setState(() {
          _selectedLocaleId = systemLocale?.localeId ?? '';
        });
      }
    }
  }

  void _showVoiceOverlay() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
      ),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            _modalSetState = setModalState;
            return Container(
              height: MediaQuery.of(context).size.height * 0.55,
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 24),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (_availableLocales.isNotEmpty)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      decoration: BoxDecoration(
                        color: Colors.grey[100],
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: DropdownButtonHideUnderline(
                        child: DropdownButton<String>(
                          value: _selectedLocaleId,
                          icon: const Icon(Icons.language, size: 20),
                          onChanged: (String? newValue) {
                            if (newValue != null) {
                              setModalState(() {
                                _selectedLocaleId = newValue;
                              });
                              _stopVoice();
                              Future.delayed(const Duration(milliseconds: 200), () => _startVoice());
                            }
                          },
                          items: _availableLocales.map<DropdownMenuItem<String>>((stt.LocaleName locale) {
                            return DropdownMenuItem<String>(
                              value: locale.localeId,
                              child: Text(
                                locale.name,
                                style: const TextStyle(fontSize: 14),
                              ),
                            );
                          }).toList(),
                        ),
                      ),
                    ),
                  const SizedBox(height: 20),
                  Expanded(
                    child: Center(
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          AnimatedBuilder(
                            animation: _rippleController,
                            builder: (context, child) {
                              return Container(
                                width: 120 + (60 * _rippleController.value),
                                height: 120 + (60 * _rippleController.value),
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: Colors.blue.withOpacity(0.15 * (1 - _rippleController.value)),
                                ),
                              );
                            },
                          ),
                          Container(
                            width: 100,
                            height: 100,
                            decoration: const BoxDecoration(
                              shape: BoxShape.circle,
                              color: Color(0xFF4285F4),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black12,
                                  blurRadius: 10,
                                  offset: Offset(0, 4),
                                ),
                              ],
                            ),
                            child: const Icon(Icons.mic, color: Colors.white, size: 45),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    _recognizedWords.isEmpty ? 'Try saying something' : _recognizedWords,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 22,
                      color: _recognizedWords.isEmpty ? Colors.black54 : Colors.blueAccent,
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                  const SizedBox(height: 40),
                ],
              ),
            );
          },
        );
      },
    ).then((_) {
      if (_isListening) _stopVoice();
      _modalSetState = null;
    });
  }

  void _startVoice() async {
    bool available = await _speech.initialize(
      onStatus: (status) {
        if (status == 'notListening') {
          if (mounted) setState(() => _isListening = false);
        }
      },
      onError: (error) {
        if (mounted) setState(() => _isListening = false);
        if (Navigator.canPop(context)) Navigator.of(context).pop();
      },
    );

    if (available) {
      if (mounted) {
        setState(() {
          _isListening = true;
          _recognizedWords = '';
          _rippleController.repeat();
        });
      }
      if (_modalSetState == null) _showVoiceOverlay();

      _speech.listen(
        localeId: _selectedLocaleId,
        onResult: (result) {
          if (mounted) {
            _autoSendTimer?.cancel();
            if (_modalSetState != null) {
              _modalSetState!(() => _recognizedWords = result.recognizedWords);
            }
            _autoSendTimer = Timer(const Duration(milliseconds: 1500), () {
              if (_recognizedWords.trim().isNotEmpty) {
                widget.onSendMessage(_recognizedWords);
                _recognizedWords = '';
                if (Navigator.canPop(context)) Navigator.of(context).pop();
                _stopVoice();
              }
            });
          }
        },
      );
    }
  }

  void _stopVoice() {
    _speech.stop();
    _autoSendTimer?.cancel();
    if (mounted) setState(() => _isListening = false);
  }

  void _sendMessage() {
    final text = widget.textController.text.trim();
    if (text.isNotEmpty || widget.selectedImage != null) {
      widget.onSendMessage(text);
      widget.textController.clear();
      FocusScope.of(context).unfocus();
    }
  }

 @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDarkMode = theme.brightness == Brightness.dark;

    return Container(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 20),
      color: theme.scaffoldBackgroundColor,
      child: Container(
        decoration: BoxDecoration(
          color: isDarkMode ? Colors.grey[850] : Colors.white,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: isDarkMode ? Colors.white24 : Colors.grey[300]!),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 10,
            )
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (widget.selectedImage != null)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                child: Stack(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: kIsWeb
                          ? Image.network(widget.selectedImage!.path, height: 100, width: 100, fit: BoxFit.cover)
                          : Image.file(File(widget.selectedImage!.path), height: 100, width: 100, fit: BoxFit.cover),
                    ),
                    Positioned(
                      top: -8,
                      right: -8,
                      child: Row(
                        children: [
                          _SmallCircleButton(icon: Icons.edit_outlined, onTap: widget.onPickImage),
                          _SmallCircleButton(icon: Icons.close, onTap: widget.onRemoveImage),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            TextField(
              controller: widget.textController,
              maxLines: null,
              style: const TextStyle(fontSize: 16),
              decoration: const InputDecoration(
                hintText: 'Type your Message here...',
                border: InputBorder.none,
                contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 0, 8, 8),
              child: Row(
                children: [
                  TextButton.icon(
                    onPressed: widget.onPickImage,
                    icon: const Icon(Icons.attach_file, size: 20),
                    label: const Text('Attach File here'),
                    style: TextButton.styleFrom(
                      foregroundColor: isDarkMode ? Colors.white70 : Colors.black54,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                    ),
                  ),
                  const Spacer(),
                  IconButton(
                    icon: const Icon(Icons.mic_none, size: 22),
                    onPressed: _startVoice,
                    color: Colors.grey,
                  ),
                  const SizedBox(width: 4),
                  GestureDetector(
                    onTap: _sendMessage,
                    child: Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: isDarkMode ? Colors.white : Colors.black,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.arrow_upward,
                        color: isDarkMode ? Colors.black : Colors.white,
                        size: 20,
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

class _SmallCircleButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback? onTap;

  const _SmallCircleButton({required this.icon, this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(4),
        decoration: const BoxDecoration(color: Colors.black54, shape: BoxShape.circle),
        child: Icon(icon, size: 14, color: Colors.white),
      ),
    );
  }
}
