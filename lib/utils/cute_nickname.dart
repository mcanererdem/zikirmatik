import 'dart:math';

/// Generated public nicknames. These are not real names.
class CuteNickname {
  static const int minLength = 2;
  static const int maxLength = 30;

  static const List<String> _adjectives = [
    'Soft',
    'Quiet',
    'Gentle',
    'Warm',
    'Calm',
    'Tiny',
    'Happy',
    'Sunny',
    'Misty',
    'Cozy',
    'Lucky',
    'Brave',
    'Kind',
    'Sweet',
    'Bright',
    'Little',
  ];

  static const List<String> _nouns = [
    'Pebble',
    'Lantern',
    'Willow',
    'Sparrow',
    'Cloud',
    'Maple',
    'Harbor',
    'Meadow',
    'Finch',
    'Acorn',
    'Petal',
    'Brook',
    'Comet',
    'Lumen',
    'Nimbus',
    'Saffron',
  ];

  static const Set<String> placeholderNames = {
    'Kullanıcı',
    'Zikir Çalışanı',
    'Dhikr Practitioner',
    'Pengamal Zikir',
    'الذاكر',
    'user',
    'User',
    'Zikir',
    'Dhikr',
    'الذكر',
    'Dzikir',
    'ذكر',
    'যিকির',
    '赞念',
    'ズィクル',
    'Зикр',
    'Dhikri',
  };

  static String generate([Random? random]) {
    final r = random ?? Random();
    final adjective = _adjectives[r.nextInt(_adjectives.length)];
    final noun = _nouns[r.nextInt(_nouns.length)];
    var name = '$adjective $noun';
    if (name.length > maxLength) {
      name = name.substring(0, maxLength).trim();
    }
    return name;
  }

  static bool isPlaceholder(String? value) {
    if (value == null) return true;
    final trimmed = value.trim();
    if (trimmed.length < minLength) return true;
    return placeholderNames.contains(trimmed);
  }

  static bool isGeneratedShape(String value) {
    final trimmed = value.trim();
    if (trimmed.length < minLength || trimmed.length > maxLength) return false;
    final parts = trimmed.split(' ');
    if (parts.length != 2) return false;
    return _adjectives.contains(parts[0]);
  }

  static bool isValidDisplayName(String value) {
    final trimmed = value.trim();
    return trimmed.length >= minLength && trimmed.length <= maxLength;
  }
}
