import 'package:flutter_test/flutter_test.dart';
import 'package:zikirmatik_app/utils/initial_language.dart';

void main() {
  test('supported phone languages stay as they are, including Turkish', () {
    expect(resolveInitialLanguage('tr'), 'tr');
    expect(resolveInitialLanguage('EN'), 'en');
    expect(resolveInitialLanguage('ar'), 'ar');
    expect(resolveInitialLanguage('ha'), 'ha');
  });

  test('unsupported phone languages fall back to English', () {
    expect(resolveInitialLanguage('es'), 'en');
    expect(resolveInitialLanguage('pt'), 'en');
    expect(resolveInitialLanguage(''), 'en');
  });

  test('the supported set still has all 15 in-app languages', () {
    expect(supportedAppLanguages.length, 15);
    expect(supportedAppLanguages.contains('tr'), isTrue);
    expect(supportedAppLanguages.contains('en'), isTrue);
  });
}
