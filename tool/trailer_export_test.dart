// Trailer export helper (not part of `flutter test`, which only runs test/).
//
// Renders the parts of Sela that are drawn in code to transparent PNGs in
// trailer_assets/exports/, using the app's own widgets and painters unchanged.
// Run from the repo root:
//
//   flutter test tool/trailer_export_test.dart
//
// No network: fonts come from assets/fonts/ in the repo.
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sela/core/l10n/app_localizations.dart';
import 'package:sela/core/theme/app_theme.dart';
import 'package:sela/core/theme/course_palette.dart';
import 'package:sela/core/theme/tokens.dart';
import 'package:sela/core/widgets/sela_mascot.dart';
import 'package:sela/core/widgets/stempel.dart';
import 'package:sela/core/widgets/tear_line.dart';

const _out = 'trailer_assets/exports';

Future<void> _loadFonts(WidgetTester tester) => tester.runAsync(() async {
  for (final family in {
    'Barlow': ['Barlow-Regular', 'Barlow-Medium', 'Barlow-SemiBold'],
    'BarlowCondensed': [
      'BarlowCondensed-Medium',
      'BarlowCondensed-SemiBold',
      'BarlowCondensed-Bold',
    ],
    'DMMono': ['DMMono-Regular', 'DMMono-Medium'],
  }.entries) {
    final loader = FontLoader(family.key);
    for (final file in family.value) {
      loader.addFont(rootBundle.load('assets/fonts/$file.ttf'));
    }
    await loader.load();
  }
});

/// Pumps [child] inside the app theme on a transparent page, then writes the
/// [RepaintBoundary] around it to `$_out/$name.png` at [pixelRatio].
Future<void> _export(
  WidgetTester tester,
  String name,
  Widget child, {
  double pixelRatio = 4,
  bool dark = false,
}) async {
  final key = GlobalKey();
  await tester.pumpWidget(
    MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: dark ? AppTheme.dark() : AppTheme.light(),
      color: Colors.transparent,
      // Transparent Material so text gets the theme style, not the debug
      // underline, and nothing paints behind the piece.
      home: Material(
        type: MaterialType.transparency,
        child: Center(
          child: RepaintBoundary(key: key, child: child),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
  expect(tester.takeException(), isNull);
  await tester.runAsync(() async {
    final boundary =
        key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
    final image = await boundary.toImage(pixelRatio: pixelRatio);
    final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
    // [name] holds a subfolder (mascot/, stamps/, …): create that too.
    final file = File('$_out/$name.png');
    await file.parent.create(recursive: true);
    await file.writeAsBytes(bytes!.buffer.asUint8List());
    image.dispose();
  });
}

void main() {
  testWidgets('export Sela trailer assets', (tester) async {
    tester.view.physicalSize = const Size(1920, 1080);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await _loadFonts(tester);

    // Mascot: every mood, 1024 px square, straight from SelaMascotPainter.
    for (final mood in SelaMood.values) {
      await _export(
        tester,
        'mascot/sela_${mood.name}',
        CustomPaint(
          painter: SelaMascotPainter(mood),
          size: const Size.square(256),
        ),
      );
    }

    // Stamps: the real StampLabel with the app's own labels (EN and ID).
    for (final locale in const [Locale('en'), Locale('id')]) {
      final l10n = lookupAppLocalizations(locale);
      final stamps = {
        'cancelled': (l10n.badgeCancelled, SelaStamp.red, -0.08),
        'moved': (l10n.badgeMoved, SelaStamp.red, -0.08),
        'room_changed': (l10n.badgeRoomChanged, SelaStamp.red, -0.08),
        // class_block.dart: replacement uses ink at +0.05 rad.
        'replacement': (l10n.badgeReplacement, SelaStamp.ink, 0.05),
      };
      for (final s in stamps.entries) {
        final (label, color, angle) = s.value;
        await _export(
          tester,
          'stamps/stamp_${s.key}_${locale.languageCode}',
          Padding(
            padding: const EdgeInsets.all(8),
            child: StampLabel(label: label, color: color, angle: angle),
          ),
          pixelRatio: 8,
        );
      }
    }

    // Ticket shapes: the real Ticket with empty stub and body (shape only).
    Widget ticket(Color fill, {Color? outline}) => SizedBox(
      width: 360,
      child: Ticket(
        fill: fill,
        outline: outline,
        minHeight: 80,
        stub: const SizedBox.shrink(),
        body: const SizedBox.shrink(),
      ),
    );
    for (final dark in [false, true]) {
      final t = dark ? SelaTokens.dark : SelaTokens.light;
      final mode = dark ? 'dark' : 'light';
      await _export(
        tester,
        'tickets/ticket_surface_$mode',
        ticket(t.surface),
        dark: dark,
      );
      await _export(
        tester,
        'tickets/ticket_free_slot_$mode',
        ticket(Colors.transparent, outline: t.line),
        dark: dark,
      );
    }
    for (var i = 0; i < CoursePalette.colors.length; i++) {
      await _export(
        tester,
        'tickets/ticket_course_${CoursePalette.names[i]}',
        ticket(CoursePalette.colors[i]),
      );
    }

    // Perforations: the shared dashed line, and the tear line with notches.
    for (final dark in [false, true]) {
      final mode = dark ? 'dark' : 'light';
      await _export(
        tester,
        'perforation/dashed_line_$mode',
        const SizedBox(width: 480, child: DashedLine()),
        dark: dark,
      );
      // Notches are circles in the page colour (the card clips them in the
      // app), so on a transparent export they show as page-coloured dots.
      await _export(
        tester,
        'perforation/tear_line_$mode',
        const Padding(
          padding: EdgeInsets.all(8),
          child: SizedBox(width: 480, child: TearLine()),
        ),
        dark: dark,
      );
    }
  });
}
