import 'dart:async';

import 'package:finamp/components/slime_mini_player.dart';
import 'package:finamp/theme/slime_interface_style.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  for (final style in [SlimeInterfaceStyle.rackTerminal, SlimeInterfaceStyle.cassetteRoom]) {
    for (final width in [280.0, 400.0]) {
      for (final scale in [1.0, 2.0]) {
        testWidgets('${style.name} mini-player at width $width and text scale $scale', (tester) async {
          await tester.pumpWidget(
            MaterialApp(
              home: MediaQuery(
                data: MediaQueryData(textScaler: TextScaler.linear(scale)),
                child: Scaffold(
                  body: Center(
                    child: SizedBox(
                      width: width,
                      child: SlimeMiniPlayer(
                        style: style,
                        artwork: const ColoredBox(color: Colors.blue),
                        title: 'A long track title for the mini-player',
                        artist: 'A long artist name',
                        play: const SizedBox(width: 48, height: 48),
                        next: const SizedBox(width: 48, height: 48),
                        position: const Stream<Duration>.empty(),
                        duration: const Duration(minutes: 4),
                        showProgress: true,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          );
          await tester.pump();
          expect(tester.takeException(), isNull);
          expect(find.text('A long track title for the mini-player'), findsOneWidget);
        });
      }
    }
  }
}
