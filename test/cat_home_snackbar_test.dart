import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:zikirmatik_app/utils/trophy_assets.dart';

void main() {
  test('cat theme keeps the counter still and can wake to celebrate', () {
    final home = File('lib/screens/home_page.dart').readAsStringSync();
    final counter = home.indexOf('Widget _buildCounterDisplay()');
    expect(counter, greaterThanOrEqualTo(0));
    final body = home.substring(counter, counter + 1800);
    expect(body.contains('ScaleTransition'), isFalse);
    expect(body.contains('Center(child: countText)'), isTrue);
    expect(body.contains('alignment: Alignment.center'), isTrue);
    expect(body.contains('right: 16'), isTrue);
    expect(body.contains('Expanded(child: count)'), isFalse);
    expect(body.contains('height: 112'), isTrue);
    expect(body.contains('TrophyAssets.catAwake'), isTrue);
    expect(home.contains('_wakeCatForTarget()'), isTrue);
    expect(File('assets/generated/cat/cat_awake.png').existsSync(), isTrue);
    expect(TrophyAssets.catAwake, isNot(TrophyAssets.catSitting));
  });

  test('home goal and achievement snackbars use the theme color', () {
    final home = File('lib/screens/home_page.dart').readAsStringSync();
    expect(home.contains('Colors.green.shade700'), isFalse);
    expect(home.contains('_homeSnackBackground'), isTrue);
    expect(home.contains('_currentTheme.primaryColor'), isTrue);
  });

  test('custom dhikr target stays on home and in the picker', () {
    final home = File('lib/screens/home_page.dart').readAsStringSync();
    final picker = File('lib/widgets/zikr_selection_dialog.dart').readAsStringSync();
    expect(home.contains('_target = usable.defaultCount'), isTrue);
    expect(home.contains('saveZikrTarget(usable.id, usable.defaultCount)'), isTrue);
    expect(home.contains('\${_localizations.target} \$_target'), isTrue);
    expect(picker.contains('zikrTargets[zikr.id] ?? zikr.defaultCount'), isTrue);
  });
}
