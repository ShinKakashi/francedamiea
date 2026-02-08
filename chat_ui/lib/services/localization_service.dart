import 'package:flutter/material.dart';

enum AppLanguage {
  english,
  filipino,
  chinese,
  japanese,
  korean,
  thai,
  vietnamese,
  indonesian,
}

class LocalizationService {
  static final LocalizationService _instance = LocalizationService._internal();
  factory LocalizationService() => _instance;
  LocalizationService._internal();

  AppLanguage _currentLanguage = AppLanguage.english;
  AppLanguage get currentLanguage => _currentLanguage;

  void setLanguage(AppLanguage lang) {
    _currentLanguage = lang;
  }

  String getTranslate(String key) {
    switch (_currentLanguage) {
      case AppLanguage.filipino:
        return _filipino[key] ?? _english[key] ?? key;
      case AppLanguage.chinese:
        return _chinese[key] ?? _english[key] ?? key;
      case AppLanguage.japanese:
        return _japanese[key] ?? _english[key] ?? key;
      case AppLanguage.korean:
        return _korean[key] ?? _english[key] ?? key;
      case AppLanguage.thai:
        return _thai[key] ?? _english[key] ?? key;
      case AppLanguage.vietnamese:
        return _vietnamese[key] ?? _english[key] ?? key;
      case AppLanguage.indonesian:
        return _indonesian[key] ?? _english[key] ?? key;
      default:
        return _english[key] ?? key;
    }
  }

  static const Map<String, String> _english = {
    'app_title': 'Dark System',
    'select_topic': 'Select a topic to start chatting',
    'history_subtitle': 'Each topic has its own history.',
    'ask_anything': 'Ask anything',
    'attach': 'Attach',
    'new_chat': 'New Chat',
    'today': 'Today',
    'previous_7_days': 'Previous 7 Days',
    'older': 'Older',
    'try_saying': 'Try saying something',
    'Law': 'Law',
    'History': 'History',
    'Rizal Life': 'Rizal Life',
    'Science': 'Science',
    'Movies': 'Movies',
    'Sports': 'Sports',
    'Music': 'Music',
  };

  static const Map<String, String> _filipino = {
    'app_title': 'Madilim na Sistema',
    'select_topic': 'Pumili ng paksa para mag-chat',
    'history_subtitle': 'Bawat paksa ay may sariling kasaysayan.',
    'ask_anything': 'Magtanong ng kahit ano',
    'attach': 'I-attach',
    'new_chat': 'Bagong Chat',
    'today': 'Ngayon',
    'previous_7_days': 'Nakaraang 7 Araw',
    'older': 'Mas luma',
    'try_saying': 'Subukang magsalita',
    'Law': 'Batas',
    'History': 'Kasaysayan',
    'Rizal Life': 'Buhay ni Rizal',
    'Science': 'Agham',
    'Movies': 'Mga Pelikula',
    'Sports': 'Isports',
    'Music': 'Musika',
  };

  static const Map<String, String> _chinese = {
    'app_title': '黑暗系统',
    'select_topic': '选择一个主题开始聊天',
    'history_subtitle': '每个主题都有自己的历史。',
    'ask_anything': '问任何事',
    'attach': '附件',
    'new_chat': '新聊天',
    'today': '今天',
    'previous_7_days': '过去 7 天',
    'older': '更早',
    'try_saying': '试着说点什么',
    'Law': '法律',
    'History': '历史',
    'Rizal Life': '黎刹的生活',
    'Science': '科学',
    'Movies': '电影',
    'Sports': '体育',
    'Music': '音乐',
  };

  static const Map<String, String> _japanese = {
    'app_title': 'ダークシステム',
    'select_topic': 'トピックを選択してチャットを開始します',
    'history_subtitle': '各トピックには独自の履歴があります。',
    'ask_anything': '何でも聞いてください',
    'attach': '添付',
    'new_chat': '新しいチャット',
    'today': '今日',
    'previous_7_days': '過去7日間',
    'older': 'それ以前',
    'try_saying': '何か言ってみてください',
    'Law': '法律',
    'History': '歴史',
    'Rizal Life': 'リサールの人生',
    'Science': '科学',
    'Movies': '映画',
    'Sports': 'スポーツ',
    'Music': '音楽',
  };

  static const Map<String, String> _korean = {
    'app_title': '다크 시스템',
    'select_topic': '채팅을 시작할 주제를 선택하세요',
    'history_subtitle': '각 주제에는 고유한 기록이 있습니다.',
    'ask_anything': '무엇이든 물어보세요',
    'attach': '첨부',
    'new_chat': '새 채팅',
    'today': '오늘',
    'previous_7_days': '지난 7일',
    'older': '이전',
    'try_saying': '말씀해 보세요',
    'Law': '법률',
    'History': '역사',
    'Rizal Life': '리잘의 삶',
    'Science': '과학',
    'Movies': '영화',
    'Sports': '스포츠',
    'Music': '음악',
  };

  static const Map<String, String> _thai = {
    'app_title': 'ระบบมืด',
    'select_topic': 'เลือกหัวข้อเพื่อเริ่มแชท',
    'history_subtitle': 'แต่ละหัวข้อมีประวัติของตัวเอง',
    'ask_anything': 'ถามอะไรก็ได้',
    'attach': 'แนบ',
    'new_chat': 'แชทใหม่',
    'today': 'วันนี้',
    'previous_7_days': '7 วันที่ผ่านมา',
    'older': 'เก่ากว่า',
    'try_saying': 'ลองพูดอะไรบางอย่าง',
    'Law': 'กฎหมาย',
    'History': 'ประวัติศาสตร์',
    'Rizal Life': 'ชีวิตของริซาล',
    'Science': 'วิทยาศาสตร์',
    'Movies': 'ภาพยนตร์',
    'Sports': 'กีฬา',
    'Music': 'ดนตรี',
  };

  static const Map<String, String> _vietnamese = {
    'app_title': 'Hệ thống tối',
    'select_topic': 'Chọn một chủ đề để bắt đầu trò chuyện',
    'history_subtitle': 'Mỗi chủ đề có lịch sử riêng.',
    'ask_anything': 'Hỏi bất cứ điều gì',
    'attach': 'Đính kèm',
    'new_chat': 'Trò chuyện mới',
    'today': 'Hôm nay',
    'previous_7_days': '7 ngày qua',
    'older': 'Cũ hơn',
    'try_saying': 'Thử nói gì đó',
    'Law': 'Luật pháp',
    'History': 'Lịch sử',
    'Rizal Life': 'Cuộc đời Rizal',
    'Science': 'Khoa học',
    'Movies': 'Phim ảnh',
    'Sports': 'Thể thao',
    'Music': 'Âm nhạc',
  };

  static const Map<String, String> _indonesian = {
    'app_title': 'Sistem Gelap',
    'select_topic': 'Pilih topik untuk mulai mengobrol',
    'history_subtitle': 'Setiap topik memiliki riwayatnya sendiri.',
    'ask_anything': 'Tanya apa saja',
    'attach': 'Lampirkan',
    'new_chat': 'Obrolan Baru',
    'today': 'Hari ini',
    'previous_7_days': '7 Hari Terakhir',
    'older': 'Lebih lama',
    'try_saying': 'Coba katakan sesuatu',
    'Law': 'Hukum',
    'History': 'Sejarah',
    'Rizal Life': 'Kehidupan Rizal',
    'Science': 'Sains',
    'Movies': 'Film',
    'Sports': 'Olahraga',
    'Music': 'Musik',
  };
}
