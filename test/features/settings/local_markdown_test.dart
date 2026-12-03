import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sela/core/widgets/local_markdown.dart';

import '../../helpers/pump_app.dart';

void main() {
  testWidgets('Markdown previews never create network, file or data images', (
    tester,
  ) async {
    await tester.pumpWidget(
      localizedTestApp(
        const LocalMarkdown(
          data: '![tracking](https://untrusted.example/pixel)\n\n![private](file:///private/file.png)\n\n![inline](data:image/png;base64,AAAA)',
        ),
      ),
    );
    await tester.pump();
    expect(find.byType(Image), findsNothing);
    expect(find.textContaining('Image hidden for privacy'), findsNWidgets(3));
    expect(tester.takeException(), isNull);
  });
}
