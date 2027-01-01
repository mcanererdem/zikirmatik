import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  String appName(String folder) {
    final file = File('android/app/src/main/res/$folder/strings.xml');
    final match = RegExp(r'<string name="app_name">([^<]+)</string>')
        .firstMatch(file.readAsStringSync());
    expect(match, isNotNull, reason: folder);
    return match!.group(1)!;
  }

  test('completed launcher names keep Turkish and the other existing labels', () {
    expect(appName('values'), 'Tasbih Counter');
    expect(appName('values-tr'), 'Zikirmatik');
    expect(appName('values-ar'), 'مسبحة إلكترونية');
    expect(appName('values-bn'), 'তসবিহ কাউন্টার');
    expect(appName('values-fa'), 'شمارنده تسبیح');
    expect(appName('values-fr'), 'Compteur Tasbih');
    expect(appName('values-ha'), 'Mai Ƙidaya');
    expect(appName('values-id'), 'Tasbih Digital');
    expect(appName('values-in'), 'Tasbih Digital');
    expect(appName('values-ms'), 'Kaunter Tasbih');
    expect(appName('values-sw'), 'Kihesabu');
    expect(appName('values-ur'), 'تسبیح کاؤنٹر');

    expect(appName('values-de'), 'Tasbih-Zähler');
    expect(appName('values-ja'), 'タスビーフカウンター');
    expect(appName('values-zh'), '塔斯比赫计数器');
    expect(appName('values-ru'), 'Счётчик тасбиха');
  });
}
