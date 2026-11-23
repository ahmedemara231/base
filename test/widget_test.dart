import 'package:base/main.dart';
import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('switches the starter between English and Arabic', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({'locale': 'en'});
    await EasyLocalization.ensureInitialized();

    await tester.runAsync(() async {
      await tester.pumpWidget(const BaseApp());
      await tester.idle();
      await tester.pumpAndSettle();
    });

    final Finder englishTitle = find.text('Base starter');
    expect(englishTitle, findsOneWidget);
    expect(Directionality.of(tester.element(englishTitle)), TextDirection.ltr);

    await tester.runAsync(() async {
      await tester.tap(find.text('Arabic'));
      for (
        var attempt = 0;
        attempt < 100 && englishTitle.evaluate().isNotEmpty;
        attempt++
      ) {
        await Future<void>.delayed(const Duration(milliseconds: 10));
        await tester.pump();
      }
      await tester.pumpAndSettle();
    });

    expect(englishTitle, findsNothing);
    final Finder title = find.descendant(
      of: find.byType(AppBar),
      matching: find.byType(Text),
    );
    expect(title, findsOneWidget);
    expect(Directionality.of(tester.element(title)), TextDirection.rtl);
  });
}
