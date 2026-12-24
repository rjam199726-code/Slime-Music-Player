import 'dart:io';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:finamp/components/PlayerScreen/slime_flow.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

// This fixture supplies sample data to the same layout, frame and background
// used by the real player. No server or audio is required.
class PreviewScreen extends StatelessWidget {
  const PreviewScreen({super.key, required this.phase});
  final double phase;

  static final palette = ColorScheme.fromSeed(
    seedColor: const Color(0xff6ceac2),
    brightness: const bool.fromEnvironment('SLIME_DARK') ? Brightness.dark : Brightness.light,
  ).copyWith(primary: const Color(0xff6b9f9c), secondary: const Color(0xff779da9), tertiary: const Color(0xffa5a894));

  @override
  Widget build(BuildContext context) => MaterialApp(
    debugShowCheckedModeBanner: false,
    theme: ThemeData(colorScheme: palette, brightness: palette.brightness, fontFamily: 'Roboto'),
    home: Scaffold(
      body: Stack(
        children: [
          Positioned.fill(
            child: SlimeFlowBackground(palette: palette, previewPhase: phase),
          ),
          SafeArea(
            child: Column(
              children: [
                SizedBox(
                  height: 62,
                  child: Row(
                    children: [
                      const SizedBox(width: 18),
                      const Icon(Icons.keyboard_arrow_down_rounded, size: 30),
                      Expanded(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text('Playing from album', style: TextStyle(fontSize: 12, color: palette.onSurfaceVariant)),
                            const Text('Glass Tides', style: TextStyle(fontSize: 14)),
                          ],
                        ),
                      ),
                      const SizedBox(width: 48),
                    ],
                  ),
                ),
                Expanded(
                  child: SlimeFlowPortraitLayout(
                    artwork: SlimeFlowArtworkFrame(
                      color: palette.primary,
                      child: const CustomPaint(painter: _CoverPainter()),
                    ),
                    details: const Column(
                      children: [
                        Text('Aqueous', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w500)),
                        SizedBox(height: 8),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Icon(Icons.more_horiz),
                            _Chip(label: 'Luma Field'),
                            Icon(Icons.playlist_add),
                          ],
                        ),
                        SizedBox(height: 4),
                        _Chip(label: 'Glass Tides'),
                      ],
                    ),
                    controls: Column(
                      children: [
                        Slider(value: 0.42, onChanged: (_) {}),
                        const Padding(
                          padding: EdgeInsets.symmetric(horizontal: 18),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [Text('1:38'), Text('3:52')],
                          ),
                        ),
                        const SizedBox(height: 12),
                        const Row(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          children: [
                            Icon(Icons.shuffle_rounded),
                            Icon(Icons.skip_previous_rounded, size: 28),
                            SlimeFlowPlaySurface(child: Icon(Icons.pause_rounded, size: 32)),
                            Icon(Icons.skip_next_rounded, size: 28),
                            Icon(Icons.repeat_rounded),
                          ],
                        ),
                      ],
                    ),
                    actions: const Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        _Action(Icons.speaker_outlined, 'Output'),
                        _Action(Icons.queue_music, 'Queue'),
                        _Action(Icons.mic_none, 'Lyrics'),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}

class _Chip extends StatelessWidget {
  const _Chip({required this.label});
  final String label;
  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: const BoxDecoration(color: Color(0x33ffffff), borderRadius: BorderRadius.all(Radius.circular(20))),
    child: Padding(padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6), child: Text(label)),
  );
}

class _Action extends StatelessWidget {
  const _Action(this.icon, this.label);
  final IconData icon;
  final String label;
  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      Icon(icon, size: 22),
      Text(label, style: const TextStyle(fontSize: 12)),
    ],
  );
}

/// Original, fictional album artwork for the preview.
class _CoverPainter extends CustomPainter {
  const _CoverPainter();
  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 400, size.height / 400);
    final bounds = const Rect.fromLTWH(0, 0, 400, 400);
    canvas.drawRect(
      bounds,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xff222353), Color(0xff488e9d), Color(0xffc4ead2)],
        ).createShader(bounds),
    );
    final glow = Paint()
      ..shader = const RadialGradient(
        colors: [Color(0xffe7d7ff), Color(0xffa3a0fa), Color(0x00a3a0fa)],
        stops: [0, 0.42, 1],
      ).createShader(const Rect.fromLTWH(75, 12, 250, 250));
    canvas.drawCircle(const Offset(200, 137), 125, glow);
    canvas.drawCircle(const Offset(200, 137), 52, Paint()..color = const Color(0xffdfd4ff));
    final rng = math.Random(19);
    for (var i = 0; i < 85; i++) {
      canvas.drawCircle(
        Offset(rng.nextDouble() * 400, rng.nextDouble() * 210),
        rng.nextDouble() * 1.1 + 0.3,
        Paint()..color = Colors.white.withValues(alpha: 0.35 + rng.nextDouble() * 0.5),
      );
    }
    final layers = [
      const [Color(0xff67b8c2), Color(0xff4d6dba)],
      const [Color(0xff79d3b6), Color(0xff256c8d)],
      const [Color(0xff478f9a), Color(0xff174968)],
      const [Color(0xff346e83), Color(0xff152d51)],
      const [Color(0xff296479), Color(0xff101d40)],
    ];
    for (var i = 0; i < layers.length; i++) {
      final y = 208.0 + i * 31;
      final path = Path()
        ..moveTo(0, y)
        ..cubicTo(80, y - 55 + i * 9, 130, y + 32, 217, y - 10)
        ..cubicTo(285, y - 47, 345, y + 18, 400, y - 18)
        ..lineTo(400, 400)
        ..lineTo(0, 400)
        ..close();
      canvas.drawPath(
        path,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: layers[i],
          ).createShader(Rect.fromLTWH(0, y - 40, 400, 100)),
      );
      canvas.drawPath(
        path,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 0.8
          ..color = Colors.white.withValues(alpha: 0.24),
      );
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_CoverPainter oldDelegate) => false;
}

void main() {
  setUpAll(() async {
    final fontDir = Platform.environment['SLIME_FONT_DIR'];
    if (fontDir != null) {
      for (final entry in {'Roboto': 'roboto-regular.ttf', 'MaterialIcons': 'materialicons-regular.otf'}.entries) {
        final loader = FontLoader(entry.key)
          ..addFont(Future.value(ByteData.sublistView(await File('$fontDir/${entry.value}').readAsBytes())));
        await loader.load();
      }
    }
  });
  testWidgets('render Slime Flow preview frames', (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(390, 844);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final boundary = GlobalKey();
    final output = Platform.environment['SLIME_PREVIEW_FRAMES'];
    final count = output == null ? 1 : int.tryParse(Platform.environment['SLIME_FRAME_COUNT'] ?? '') ?? 96;
    for (var i = 0; i < count; i++) {
      await tester.pumpWidget(
        RepaintBoundary(
          key: boundary,
          child: PreviewScreen(phase: i / count),
        ),
      );
      await tester.pump();
      if (output != null) {
        await tester.runAsync(() async {
          final render = boundary.currentContext!.findRenderObject()! as RenderRepaintBoundary;
          final image = await render.toImage(pixelRatio: 1);
          final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
          image.dispose();
          await File('$output/frame_${i.toString().padLeft(3, '0')}.png').writeAsBytes(bytes!.buffer.asUint8List());
        });
      }
      expect(tester.takeException(), isNull);
    }
  }, timeout: const Timeout(Duration(minutes: 8)));
}
