/// Supported in-app language codes. English is the fallback for any other
/// phone language, because English is the primary store listing language.
const supportedAppLanguages = {
  'tr',
  'en',
  'ar',
  'id',
  'ur',
  'bn',
  'ms',
  'fa',
  'fr',
  'zh',
  'ja',
  'ru',
  'de',
  'sw',
  'ha',
};

/// Picks the first-launch language from the phone locale.
String resolveInitialLanguage(String deviceLanguageCode) {
  final code = deviceLanguageCode.trim().toLowerCase();
  if (supportedAppLanguages.contains(code)) return code;
  return 'en';
}
