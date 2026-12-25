import 'package:finamp/components/PlayerScreen/slime_interface_surfaces.dart';
import 'package:finamp/components/PlayerScreen/slime_now_playing_layout.dart';
import 'package:finamp/components/MusicScreen/slime_list_surface.dart';
import 'package:finamp/components/slime_mini_player.dart';
import 'package:finamp/theme/slime_interface_style.dart';
import 'package:finamp/theme/slime_interface_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('mini-player shows the selected deck and keeps its controls usable', (tester) async {
    for (final style in [SlimeInterfaceStyle.rackTerminal, SlimeInterfaceStyle.cassetteRoom]) {
      var played = false;
      var skipped = false;
      await tester.pumpWidget(
        MaterialApp(
          theme: applySlimeInterfaceTheme(ThemeData(), style),
          home: Scaffold(
            body: SlimeMiniPlayer(
              style: style,
              artwork: const ColoredBox(color: Colors.blue),
              title: 'Track',
              artist: 'Artist',
              play: IconButton(onPressed: () => played = true, icon: const Icon(Icons.play_arrow)),
              next: IconButton(onPressed: () => skipped = true, icon: const Icon(Icons.skip_next)),
              position: Stream.value(const Duration(seconds: 30)),
              duration: const Duration(seconds: 60),
              showProgress: true,
            ),
          ),
        ),
      );
      await tester.pump();
      expect(find.text(style == SlimeInterfaceStyle.rackTerminal ? 'NOW PLAYING' : 'ON THE DECK'), findsOneWidget);
      expect(find.byType(SlimeTapeReels), style == SlimeInterfaceStyle.cassetteRoom ? findsOneWidget : findsNothing);
      await tester.tap(find.byIcon(Icons.play_arrow));
      await tester.tap(find.byIcon(Icons.skip_next));
      expect(played && skipped, isTrue);
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets('library rows paint on Material and remain tappable in every style', (tester) async {
    for (final style in SlimeInterfaceStyle.values) {
      var tapped = false;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SlimeListSurface(
              style: style,
              child: ListTile(title: const Text('Album'), onTap: () => tapped = true),
            ),
          ),
        ),
      );
      expect(tester.takeException(), isNull);
      await tester.tap(find.text('Album'));
      await tester.pump();
      expect(tapped, isTrue);
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets('player styles keep artwork centered above details', (tester) async {
    tester.view.physicalSize = const Size(400, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    for (final style in [SlimeInterfaceStyle.rackTerminal, SlimeInterfaceStyle.cassetteRoom]) {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SlimeNowPlayingLayout(
              style: style,
              artwork: const ColoredBox(key: ValueKey('art'), color: Colors.blue),
              details: const SizedBox(key: ValueKey('details'), height: 60),
              controls: const SizedBox(key: ValueKey('controls'), height: 70),
            ),
          ),
        ),
      );
      final art = tester.getRect(find.byKey(const ValueKey('art')));
      final details = tester.getRect(find.byKey(const ValueKey('details')));
      expect(art.center.dx, closeTo(200, 1));
      expect(art.width, closeTo(art.height, 1));
      expect(details.top, greaterThan(art.bottom));
      expect(tester.takeException(), isNull);
    }
  });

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
                  child: const ColoredBox(key: ValueKey('cover'), color: Colors.blue),
                ),
              ),
            ),
          ),
        ),
      );
      expect(find.byType(SlimeInterfaceArtworkFrame), findsOneWidget);
      expect(find.byType(SlimeTapeReels), style == SlimeInterfaceStyle.cassetteRoom ? findsOneWidget : findsNothing);
      final size = tester.getSize(find.byKey(const ValueKey('cover')));
      expect(size.width, size.height);
    }
  });
}
