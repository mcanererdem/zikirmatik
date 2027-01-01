import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zikirmatik_app/models/theme_model.dart';
import 'package:zikirmatik_app/models/zikr_model.dart';
import 'package:zikirmatik_app/utils/localizations.dart';
import 'package:zikirmatik_app/widgets/add_zikr_dialog.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('add dhikr caps an oversized count and keeps actions above the keyboard',
      (tester) async {
    tester.view.physicalSize = const Size(420, 860);
    tester.view.devicePixelRatio = 1;
    tester.view.viewInsets = const FakeViewPadding(bottom: 320);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetViewInsets);

    ZikrModel? added;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: AddZikrDialog(
            themeConfig: AppThemes.getTheme('calm'),
            localizations: AppLocalizations('en'),
            currentLanguage: 'en',
            onZikrAdded: (zikr) => added = zikr,
          ),
        ),
      ),
    );
    await tester.pump();

    final cancel = tester.getRect(find.text('Cancel'));
    final save = tester.getRect(find.text('Save'));
    expect(cancel.bottom, lessThanOrEqualTo(860 - 320));
    expect(save.bottom, lessThanOrEqualTo(860 - 320));

    await tester.enterText(find.byType(TextField).at(0), 'aaaaaaa');
    await tester.enterText(find.byType(TextField).at(2), '335555');
    await tester.pump();
    expect(find.text('335555'), findsNothing);
    expect(find.text('3355'), findsOneWidget);

    await tester.enterText(find.byType(TextField).at(2), '9999');
    await tester.pump();
    await tester.tap(find.text('Save'));
    await tester.pump();
    expect(added, isNotNull);
    expect(added!.defaultCount, 9999);
    expect(added!.nameEn, 'aaaaaaa');
  });
}
