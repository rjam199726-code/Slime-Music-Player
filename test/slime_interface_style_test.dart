import 'package:finamp/components/PlayerScreen/slime_interface_surfaces.dart';
import 'package:finamp/theme/slime_interface_style.dart';
import 'package:finamp/theme/slime_interface_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('stored style IDs round trip and unknown values fall back', () {
    for (final style in SlimeInterfaceStyle.values) {
      expect(SlimeInterfaceStyle.fromStorage(style.id), style);
    }
    expect(SlimeInterfaceStyle.fromStorage(null), SlimeInterfaceStyle.rackTerminal);
    expect(SlimeInterfaceStyle.fromStorage('unknown'), SlimeInterfaceStyle.rackTerminal);
  });

  test('styles have distinct light and dark palettes and preserve AMOLED', () {
    for (final brightness in Brightness.values) {
      final original = ColorScheme.fromSeed(seedColor: Colors.blue, brightness: brightness);
      final rack = slimeInterfaceColorScheme(
        original,
        SlimeInterfaceStyle.rackTerminal,
        customAccent: false,
        amoled: false,
      );
      final tape = slimeInterfaceColorScheme(
        original,
        SlimeInterfaceStyle.cassetteRoom,
        customAccent: false,
        amoled: false,
      );
      expect(rack.surface, isNot(tape.surface));
      expect(rack.brightness, brightness);
      expect(tape.brightness, brightness);
      final custom = slimeInterfaceColorScheme(
        original,
        SlimeInterfaceStyle.rackTerminal,
        customAccent: true,
        amoled: false,
      );
      expect(custom.primary, original.primary);
    }
    final dark = ColorScheme.fromSeed(seedColor: Colors.blue, brightness: Brightness.dark);
    expect(
      slimeInterfaceColorScheme(dark, SlimeInterfaceStyle.cassetteRoom, customAccent: false, amoled: true).surface,
      Colors.black,
    );
  });

  testWidgets('both player frames render square artwork', (tester) async {
    for (final style in [SlimeInterfaceStyle.rackTerminal, SlimeInterfaceStyle.cassetteRoom]) {
      await tester.pumpWidget(
        MaterialApp(
          theme: applySlimeInterfaceTheme(ThemeData(), style),
          home: Scaffold(
            body: Center(
              child: SizedBox.square(
                dimension: 200,
                child: SlimeInterfaceArtworkFrame(
                  style: style,
                  child: const ColoredBox(color: Colors.blue),
                ),
              ),
            ),
          ),
        ),
      );
      expect(find.byType(SlimeInterfaceArtworkFrame), findsOneWidget);
      expect(tester.getSize(find.byType(ColoredBox).last).width, tester.getSize(find.byType(ColoredBox).last).height);
    }
  });
}
