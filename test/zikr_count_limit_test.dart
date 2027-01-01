import 'package:flutter_test/flutter_test.dart';
import 'package:zikirmatik_app/utils/zikr_count_limit.dart';

void main() {
  test('9999 is the highest usable dhikr default count', () {
    expect(ZikrCountLimit.max, 9999);
    expect(ZikrCountLimit.isValid(33), isTrue);
    expect(ZikrCountLimit.isValid(9999), isTrue);
    expect(ZikrCountLimit.isValid(10000), isFalse);
    expect(ZikrCountLimit.isValid(335555), isFalse);
    expect(ZikrCountLimit.clamp(335555), 9999);
  });
}
