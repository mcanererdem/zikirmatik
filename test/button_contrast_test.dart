import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zikirmatik_app/models/theme_model.dart';
import 'package:zikirmatik_app/ui/calm_style.dart';

void main() {
  test('add-button labels stay readable on calm and the other themes', () {
    for (final theme in AppThemes.themes) {
      final fill = theme.buttonGradient.colors.first;
      final label = CalmStyle.onButton(theme);
      final contrast = _contrastRatio(fill, label);
      expect(
        contrast,
        greaterThanOrEqualTo(3.0),
        reason: '${theme.id} add button contrast was $contrast',
      );
    }

    expect(
      CalmStyle.onButton(AppThemes.getTheme('calm')).computeLuminance(),
      greaterThan(0.5),
    );
    expect(
      CalmStyle.onButton(AppThemes.getTheme('cat')).computeLuminance(),
      lessThan(0.5),
    );
  });
}

double _contrastRatio(Color a, Color b) {
  final light = a.computeLuminance() > b.computeLuminance() ? a : b;
  final dark = identical(light, a) ? b : a;
  return (light.computeLuminance() + 0.05) / (dark.computeLuminance() + 0.05);
}
