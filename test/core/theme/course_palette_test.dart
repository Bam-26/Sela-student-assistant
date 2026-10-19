import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sela/core/theme/course_palette.dart';
import 'package:sela/core/theme/tokens.dart';

void main() {
  test('has 8 named colors', () {
    expect(CoursePalette.colors, hasLength(8));
    expect(CoursePalette.names, hasLength(8));
  });

  test('colorAt cycles', () {
    expect(CoursePalette.colorAt(8), CoursePalette.colors[0]);
    expect(CoursePalette.colorAt(-1), CoursePalette.colors[7]);
  });

  test('luminance and contrast match WCAG reference values', () {
    expect(CoursePalette.relativeLuminance(Colors.white), closeTo(1, 1e-6));
    expect(CoursePalette.relativeLuminance(Colors.black), closeTo(0, 1e-6));
    expect(
      CoursePalette.contrastRatio(Colors.black, Colors.white),
      closeTo(21, 1e-6),
    );
  });

  final backgrounds = {
    'light': SelaTokens.light.surface,
    'dark': SelaTokens.dark.surface,
  };
  backgrounds.forEach((label, bg) {
    test('on-color text has contrast >= 4.5 against every tint ($label)', () {
      for (final c in CoursePalette.colors) {
        final tint = CoursePalette.tint(c, background: bg);
        final on = CoursePalette.onColor(tint);
        expect(
          CoursePalette.contrastRatio(on, tint),
          greaterThanOrEqualTo(4.5),
          reason: 'color $c on $label',
        );
      }
    });
  });

  test('tint is opaque and lighter than the color on white', () {
    for (final c in CoursePalette.colors) {
      final tint = CoursePalette.tint(c);
      expect(tint.a, closeTo(1, 1e-6));
      expect(
        CoursePalette.relativeLuminance(tint),
        greaterThan(CoursePalette.relativeLuminance(c)),
      );
    }
  });
}
