import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zikirmatik_app/models/theme_model.dart';
import 'package:zikirmatik_app/ui/theme_atmosphere.dart';

void main() {
  test('starting set stays six themes, with Azure Night plain', () {
    expect(
      AppThemes.themes.map((theme) => theme.id).toSet(),
      ThemeAtmosphere.startingThemeIds.toSet(),
    );
    expect(AppThemes.themes, hasLength(6));
    expect(ThemeAtmosphere.kindOf(AppThemes.getTheme('calm')), ThemeKind.motif);
    expect(
        ThemeAtmosphere.kindOf(AppThemes.getTheme('pure_dark')), ThemeKind.plain);
    expect(ThemeAtmosphere.kindOf(AppThemes.getTheme('ocean_blue')),
        ThemeKind.plain);
    expect(ThemeAtmosphere.kindOf(AppThemes.getTheme('emerald_green')),
        ThemeKind.motif);
    expect(ThemeAtmosphere.kindOf(AppThemes.getTheme('cat')), ThemeKind.cute);
    expect(
        ThemeAtmosphere.kindOf(AppThemes.getTheme('rose_pink')), ThemeKind.cute);
  });

  test('plain themes, including Graphite and Azure Night, have no overlay asset',
      () {
    expect(ThemeAtmosphere.overlayAsset(AppThemes.getTheme('calm')),
        'assets/generated/motifs/calm_sprig.png');
    expect(ThemeAtmosphere.overlayAsset(AppThemes.getTheme('pure_dark')), isNull);
    expect(ThemeAtmosphere.overlayAsset(AppThemes.getTheme('ocean_blue')), isNull);
    expect(ThemeAtmosphere.overlayAsset(AppThemes.getTheme('emerald_green')),
        'assets/generated/motifs/verdant_garden.png');
    expect(ThemeAtmosphere.overlayAsset(AppThemes.getTheme('rose_pink')),
        'assets/generated/motifs/sunset_rose.png');
    expect(ThemeAtmosphere.overlayAsset(AppThemes.getTheme('cat')),
        'assets/generated/motifs/cat_paws.png');
  });

  test('motif and cute overlay files exist and carry no Gemini mark', () {
    const files = [
      'assets/generated/motifs/verdant_garden.png',
      'assets/generated/motifs/calm_sprig.png',
      'assets/generated/motifs/sunset_rose.png',
      'assets/generated/motifs/cat_paws.png',
      'assets/generated/backgrounds/app_bg_light.png',
      'assets/generated/backgrounds/app_bg_dark.png',
      'assets/generated/illustrations/about_hero.png',
      'assets/generated/illustrations/support_hero.png',
    ];
    for (final path in files) {
      final bytes = File(path).readAsBytesSync();
      expect(bytes.length, greaterThan(1000), reason: path);
      final lower = String.fromCharCodes(bytes).toLowerCase();
      expect(lower.contains('gemini'), isFalse, reason: path);
      expect(lower.contains('c2pa'), isFalse, reason: path);
    }
  });

  test('cute titles use Nunito or Quicksand and Arabic stays readable', () {
    final cat = AppThemes.getTheme('cat');
    final rose = AppThemes.getTheme('rose_pink');
    final calm = AppThemes.getTheme('calm');

    expect(
      ThemeAtmosphere.titleStyle(cat, text: 'Kedi').fontFamily,
      'Nunito',
    );
    expect(
      ThemeAtmosphere.titleStyle(rose, text: 'Sunset Rose').fontFamily,
      'Quicksand',
    );
    expect(
      ThemeAtmosphere.titleStyle(cat, text: 'قطة').fontFamily,
      'Noto Sans Arabic',
    );
    expect(
      ThemeAtmosphere.titleStyle(rose, text: 'وردة الغروب').fontFamily,
      'Noto Sans Arabic',
    );
    expect(
      ThemeAtmosphere.titleStyle(rose, text: 'Кошка').fontFamily,
      isNot('Quicksand'),
    );
    expect(
      ThemeAtmosphere.titleStyle(cat, text: 'Кошка').fontFamily,
      'Nunito',
    );
    expect(
      ThemeAtmosphere.titleStyle(calm, text: 'Calm').fontFamily,
      isNot('Nunito'),
    );
    expect(File('assets/fonts/Nunito-Variable.ttf').existsSync(), isTrue);
    expect(File('assets/fonts/Quicksand-Variable.ttf').existsSync(), isTrue);
  });

  test('counter style stays Noto Sans and the count stays still on every theme', () {
    final cat = AppThemes.getTheme('cat');
    final style = ThemeAtmosphere.counterStyle(cat, size: 88);
    expect(style.fontFamily, 'Noto Sans');

    final home = File('lib/screens/home_page.dart').readAsStringSync();
    expect(home.contains('ThemeHeaderMotif(theme: _currentTheme)'), isTrue);
    final header = home.indexOf('ThemeHeaderMotif(theme: _currentTheme)');
    final counter = home.indexOf('_buildCounterDisplay()');
    expect(header, greaterThan(0));
    expect(counter, greaterThan(header));
    final body = home.substring(
      home.indexOf('Widget _buildCounterDisplay()'),
      home.indexOf('Widget _buildCounterDisplay()') + 1800,
    );
    expect(body.contains('ScaleTransition'), isFalse);
    expect(body.contains('_counterScaleAnimation'), isFalse);
    expect(home.contains('_counterAnimationController'), isFalse);
    expect(body.contains('alignment: Alignment.center'), isTrue);
    expect(body.contains('Expanded(child: count)'), isFalse);
    expect(body.contains('height: 112'), isTrue);
    expect(body.contains('ThemeAtmosphere.counterStyle'), isTrue);
  });

  test('restyled motif overlays cover more of the page than sparse flowers', () {
    // The approved Cat overlay stays the quiet paw field.
    final cat = File('assets/generated/motifs/cat_paws.png').readAsBytesSync();
    expect(cat.length, greaterThan(1000));
    for (final path in [
      'assets/generated/motifs/verdant_garden.png',
      'assets/generated/motifs/calm_sprig.png',
      'assets/generated/motifs/sunset_rose.png',
    ]) {
      final bytes = File(path).readAsBytesSync();
      expect(bytes.length, greaterThan(8000), reason: path);
    }
    final language = File('lib/screens/settings_screen.dart').readAsStringSync();
    final sheet = language.substring(language.indexOf('Future<void> _showLanguagePickerSheet'));
    expect(sheet.contains('ThemeHeaderMotif(theme: _currentTheme)'), isTrue);
    expect(sheet.contains('ThemeAtmosphere.decoration'), isTrue);
  });

  test('opened pages spread the header motif and theme overlay', () {
    const pages = [
      'lib/screens/home_page.dart',
      'lib/screens/settings_screen.dart',
      'lib/screens/statistics_screen_new.dart',
      'lib/screens/kupa_screen_new.dart',
      'lib/screens/leaderboard_screen.dart',
      'lib/screens/profile_screen.dart',
      'lib/screens/about_screen_new.dart',
      'lib/screens/support_screen_new.dart',
      'lib/screens/import_export_screen.dart',
      'lib/ui/calm_style.dart',
      'lib/widgets/zikr_selection_dialog.dart',
      'lib/widgets/add_zikr_dialog.dart',
      'lib/widgets/edit_zikr_dialog.dart',
      'lib/widgets/goal_dialog.dart',
      'lib/widgets/target_dialog.dart',
    ];
    for (final path in pages) {
      final source = File(path).readAsStringSync();
      final hasMotif = source.contains('ThemeHeaderMotif') ||
          source.contains('CalmHeader');
      final hasOverlay = source.contains('ThemeAtmosphere.decoration') ||
          source.contains('CalmPage');
      expect(hasMotif, isTrue, reason: path);
      expect(hasOverlay, isTrue, reason: path);
    }
  });

  testWidgets('plain Graphite decoration has no image overlay', (tester) async {
    late BoxDecoration graphite;
    late BoxDecoration verdant;
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) {
            graphite = ThemeAtmosphere.decoration(
              AppThemes.getTheme('pure_dark'),
              context,
            );
            verdant = ThemeAtmosphere.decoration(
              AppThemes.getTheme('emerald_green'),
              context,
            );
            return const SizedBox.shrink();
          },
        ),
      ),
    );
    expect(graphite.image, isNull);
    expect(graphite.gradient, isNull);
    expect(graphite.color, isNotNull);
    expect(verdant.image, isNotNull);
  });

  testWidgets('plain Azure Night keeps the blue field and has no overlay',
      (tester) async {
    late BoxDecoration azure;
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) {
            azure = ThemeAtmosphere.decoration(
              AppThemes.getTheme('ocean_blue'),
              context,
            );
            return const SizedBox.shrink();
          },
        ),
      ),
    );
    expect(azure.image, isNull);
    expect(azure.gradient, isNotNull);
  });
}
