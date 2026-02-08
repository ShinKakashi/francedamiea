import 'package:flutter/material.dart';
import '../main.dart';
import '../services/localization_service.dart';
import 'chat_screen.dart';

class TopicSelectionScreen extends StatefulWidget {
  const TopicSelectionScreen({super.key});

  @override
  _TopicSelectionScreenState createState() => _TopicSelectionScreenState();
}

class _TopicSelectionScreenState extends State<TopicSelectionScreen> {
  String? _hoveredTopic;
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  final LocalizationService _loc = LocalizationService();

  void _changeLanguage(AppLanguage lang) {
    setState(() {
      _loc.setLanguage(lang);
    });
  }

  String _getFlag(AppLanguage lang) {
    switch (lang) {
      case AppLanguage.filipino: return '🇵🇭';
      case AppLanguage.chinese: return '🇨🇳';
      case AppLanguage.japanese: return '🇯🇵';
      case AppLanguage.korean: return '🇰🇷';
      case AppLanguage.thai: return '🇹🇭';
      case AppLanguage.vietnamese: return '🇻🇳';
      case AppLanguage.indonesian: return '🇮🇩';
      default: return '🇺🇸';
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDarkMode = theme.brightness == Brightness.dark;

    return Scaffold(
      key: _scaffoldKey,
      appBar: AppBar(
        toolbarHeight: 80, // Tinaasan para magkasya ang logo
        leading: IconButton(
          icon: const Icon(Icons.menu),
          onPressed: () => _scaffoldKey.currentState?.openDrawer(),
        ),
        title: Image.asset(
          'assets/logo.png.jpg',
          height: 60, // Size ng logo sa AppBar
          fit: BoxFit.contain,
        ),
        centerTitle: true,
        actions: [
          PopupMenuButton<AppLanguage>(
            icon: Text(_getFlag(_loc.currentLanguage), style: const TextStyle(fontSize: 20)),
            onSelected: _changeLanguage,
            itemBuilder: (context) => [
              _buildMenuItem(AppLanguage.english, '🇺🇸', 'English'),
              _buildMenuItem(AppLanguage.filipino, '🇵🇭', 'Filipino'),
              _buildMenuItem(AppLanguage.chinese, '🇨🇳', 'Chinese'),
              _buildMenuItem(AppLanguage.japanese, '🇯🇵', 'Japanese'),
              _buildMenuItem(AppLanguage.korean, '🇰🇷', 'Korean'),
              _buildMenuItem(AppLanguage.thai, '🇹🇭', 'Thai'),
              _buildMenuItem(AppLanguage.vietnamese, '🇻🇳', 'Vietnamese'),
              _buildMenuItem(AppLanguage.indonesian, '🇮🇩', 'Indonesian'),
            ],
          ),
          Switch(
            value: isDarkMode,
            onChanged: (value) {
              ChatApp.of(context)?.changeTheme(value ? ThemeMode.dark : ThemeMode.light);
            },
          ),
        ],
      ),
      drawer: Drawer(
        child: Column(
          children: [
            DrawerHeader(
              decoration: BoxDecoration(
                color: isDarkMode ? Colors.grey[850] : Colors.grey[100],
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Image.asset('assets/logo.png', height: 80), // Logo rin sa loob ng drawer
                  const SizedBox(height: 10),
                  Text(
                    _loc.getTranslate('app_title'),
                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                ],
              ),
            ),
            ListTile(
              leading: const Icon(Icons.chat_bubble_outline),
              title: Text(_loc.getTranslate('select_topic')),
              subtitle: Text(_loc.getTranslate('history_subtitle')),
            ),
          ],
        ),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 500),
          child: ListView(
            shrinkWrap: true,
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
            children: <Widget>[
              _buildTopicListItem(context, 'Law', Icons.gavel),
              const SizedBox(height: 10.0),
              _buildTopicListItem(context, 'History', Icons.history_edu),
              const SizedBox(height: 10.0),
              _buildTopicListItem(context, 'Rizal Life', Icons.person_search),
              const SizedBox(height: 10.0),
              _buildTopicListItem(context, 'Science', Icons.science),
              const SizedBox(height: 10.0),
              _buildTopicListItem(context, 'Movies', Icons.movie),
              const SizedBox(height: 10.0),
              _buildTopicListItem(context, 'Sports', Icons.sports_baseball),
              const SizedBox(height: 10.0),
              _buildTopicListItem(context, 'Music', Icons.music_note),
            ],
          ),
        ),
      ),
    );
  }

  PopupMenuItem<AppLanguage> _buildMenuItem(AppLanguage lang, String flag, String name) {
    return PopupMenuItem(
      value: lang,
      child: Row(
        children: [
          Text(flag, style: const TextStyle(fontSize: 18)),
          const SizedBox(width: 10),
          Text(name),
        ],
      ),
    );
  }

  Widget _buildTopicListItem(BuildContext context, String topic, IconData icon) {
    final theme = Theme.of(context);
    final isHovering = _hoveredTopic == topic;

    return MouseRegion(
      onEnter: (_) => setState(() => _hoveredTopic = topic),
      onExit: (_) => setState(() => _hoveredTopic = null),
      child: Card(
        elevation: isHovering ? 10.0 : 4.0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12.0),
        ),
        child: ListTile(
          hoverColor: theme.hoverColor,
          contentPadding: const EdgeInsets.all(20.0),
          leading: Icon(icon, size: 40.0, color: theme.colorScheme.primary),
          title: Text(
            _loc.getTranslate(topic),
            style: const TextStyle(
              fontSize: 18.0,
              fontWeight: FontWeight.bold,
            ),
          ),
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => ChatScreen(topic: topic)),
            ).then((_) => setState(() {}));
          },
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12.0),
          ),
        ),
      ),
    );
  }
}
