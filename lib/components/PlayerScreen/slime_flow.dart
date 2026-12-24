import 'dart:math' as math;
import 'dart:async';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// The same visual surface is used by the player and the standalone preview.
class SlimeFlowBackground extends StatefulWidget {
  const SlimeFlowBackground({super.key, required this.palette, this.previewPhase});

  final ColorScheme palette;

  /// An optional fixed phase for rendering the preview and testing.
  final double? previewPhase;

  @override
  State<SlimeFlowBackground> createState() => _SlimeFlowBackgroundState();
}

class _SlimeFlowBackgroundState extends State<SlimeFlowBackground> with SingleTickerProviderStateMixin {
  // AnimationController is driven by the engine's display vsync, with no FPS cap.
  late final AnimationController _clock = AnimationController(vsync: this, duration: const Duration(seconds: 48));
  static const _display = MethodChannel('com.unicornsonlsd.finamp/slime_flow_display');
  bool _refreshRequested = false;

  void _requestRefreshRate(bool enabled) {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android || _refreshRequested == enabled) return;
    _refreshRequested = enabled;
    unawaited(_setAndroidRefreshRate(enabled));
  }

  Future<void> _setAndroidRefreshRate(bool enabled) async {
    try {
      await _display.invokeMethod<void>('setHighRefresh', enabled);
    } on MissingPluginException {
      // Preview harnesses may not register the Android activity channel.
    } on PlatformException {
      // Refresh-rate hints are optional; vsync continues at the system rate.
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final animate =
        widget.previewPhase == null && !MediaQuery.disableAnimationsOf(context) && TickerMode.valuesOf(context).enabled;
    _requestRefreshRate(animate);
    if (widget.previewPhase != null ||
        MediaQuery.disableAnimationsOf(context) ||
        !TickerMode.valuesOf(context).enabled) {
      _clock.stop();
    } else if (!_clock.isAnimating) {
      _clock.repeat();
    }
  }

  @override
  void dispose() {
    _requestRefreshRate(false);
    _clock.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => RepaintBoundary(
    child: CustomPaint(
      painter: _FlowPainter(_clock, widget.palette, widget.previewPhase),
      child: const SizedBox.expand(),
    ),
  );
}

class _FlowPainter extends CustomPainter {
  _FlowPainter(this.clock, this.palette, this.previewPhase) : super(repaint: clock);

  final Animation<double> clock;
  final ColorScheme palette;
  final double? previewPhase;
  Size? _dotSize;
  List<Offset> _dots = const [];

  void _prepareDots(Size size) {
    if (_dotSize == size) return;
    _dotSize = size;
    final dots = <Offset>[];
    const spacing = 6.0;
    for (var row = 0; row * spacing < size.height; row++) {
      final y = row * spacing;
      for (var x = (row.isOdd ? spacing / 2 : 0.0); x < size.width; x += spacing) {
        final nx = x / size.width;
        final ny = y / size.height;
        final left = math.exp(-((nx - 0.02) * (nx - 0.02) / 0.026 + (ny - 0.76) * (ny - 0.76) / 0.018));
        final right = math.exp(-((nx - 0.98) * (nx - 0.98) / 0.026 + (ny - 0.58) * (ny - 0.58) / 0.012));
        if (math.max(left, right) > 0.38) dots.add(Offset(x, y));
      }
    }
    _dots = dots;
  }

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final rect = Offset.zero & size;
    final t = (previewPhase ?? clock.value) * math.pi * 2;
    final light = palette.brightness == Brightness.light;
    Color tone(int day, int night, [double amount = 0.10]) =>
        Color.lerp(Color(light ? day : night), palette.primary, amount)!;
    canvas.drawRect(
      rect,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            tone(0xfff1f3f6, 0xff171e29, 0.04),
            tone(0xfff7f8f5, 0xff202b35, 0.05),
            tone(0xffded8c8, 0xff34333b, 0.08),
          ],
          stops: const [0, 0.48, 1],
        ).createShader(rect),
    );

    // Broad, overlapping sheets move independently through a seamless loop.
    const levels = [0.48, 0.515, 0.56, 0.625, 0.70];
    final shades = [
      tone(0xffb6cccf, 0xff344b56),
      tone(0xff98b5b7, 0xff304953),
      tone(0xff86a5a6, 0xff30444d),
      tone(0xff91aaa3, 0xff38494b),
      tone(0xffa9b6a5, 0xff424b47),
    ];
    Path sheet(int layer) {
      final path = Path();
      const steps = 64;
      for (var i = 0; i <= steps; i++) {
        final x = i / steps;
        final u = x * math.pi * 2;
        final y =
            size.height *
            (levels[layer] +
                0.035 * math.sin(u * 0.83 + t + layer * 0.57) +
                0.014 * math.sin(u * 1.65 - 2 * t + layer * 0.9) +
                0.018 * (x - 0.5));
        if (i == 0) {
          path.moveTo(0, y);
        } else {
          path.lineTo(size.width * x, y);
        }
      }
      return path
        ..lineTo(size.width, size.height)
        ..lineTo(0, size.height)
        ..close();
    }

    final surface = sheet(0);
    for (var layer = 0; layer < levels.length; layer++) {
      final shade = shades[layer];
      canvas.drawPath(
        sheet(layer),
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              shade.withValues(alpha: light ? 0.62 : 0.72),
              shade.withValues(alpha: light ? 0.42 : 0.53),
              tone(0xffd6c6ad, 0xff37343c).withValues(alpha: 0.28),
            ],
            stops: const [0.37, 0.70, 1],
          ).createShader(rect),
      );
    }

    // Concentric translucent bands appear only within the water.
    canvas.save();
    canvas.clipPath(surface);
    final center = Offset(size.width * 0.5, size.height * 0.46);
    final unit = size.shortestSide;
    for (var ring = 0; ring < 4; ring++) {
      final radius = unit * (0.44 + ring * 0.17 + 0.012 * math.sin(t + ring * 0.7));
      final band = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = unit * 0.10
        ..color = (light ? Colors.white : const Color(0xffb6d6d4)).withValues(
          alpha: light ? 0.18 - ring * 0.022 : 0.065 - ring * 0.008,
        );
      canvas.drawCircle(center, radius, band);
    }
    canvas.restore();

    _prepareDots(size);
    canvas.drawPoints(
      ui.PointMode.points,
      _dots,
      Paint()
        ..strokeCap = StrokeCap.round
        ..strokeWidth = 1.25
        ..color = (light ? const Color(0xff395d60) : const Color(0xffa6c9c6)).withValues(alpha: light ? 0.16 : 0.13),
    );
  }

  @override
  bool shouldRepaint(_FlowPainter oldDelegate) =>
      oldDelegate.palette != palette || oldDelegate.clock != clock || oldDelegate.previewPhase != previewPhase;
}

class SlimeFlowArtworkFrame extends StatelessWidget {
  const SlimeFlowArtworkFrame({super.key, required this.child, required this.color});

  final Widget child;
  final Color color;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(20),
      border: Border.all(color: Colors.white.withValues(alpha: 0.32), width: 1),
      boxShadow: [
        BoxShadow(color: color.withValues(alpha: 0.08), blurRadius: 24, spreadRadius: 1),
        const BoxShadow(color: Color(0x40000000), blurRadius: 18, offset: Offset(0, 8)),
      ],
    ),
    child: Padding(
      padding: const EdgeInsets.all(2),
      child: ClipRRect(borderRadius: BorderRadius.circular(15), child: child),
    ),
  );
}

class SlimeFlowPlaySurface extends StatelessWidget {
  const SlimeFlowPlaySurface({
    super.key,
    required this.child,
    this.onTap,
    this.size = 62,
    this.borderRadius = const BorderRadius.all(Radius.circular(16)),
  });

  final Widget child;
  final VoidCallback? onTap;
  final double size;
  final BorderRadius borderRadius;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return SizedBox.square(
      dimension: size,
      child: Material(
        color: colors.primary,
        borderRadius: borderRadius,
        child: InkWell(
          borderRadius: borderRadius,
          onTap: onTap,
          child: IconTheme(
            data: IconThemeData(color: colors.onPrimary),
            child: Center(child: child),
          ),
        ),
      ),
    );
  }
}

/// Shared portrait arrangement. The app supplies live controls and artwork.
class SlimeFlowPortraitLayout extends StatelessWidget {
  const SlimeFlowPortraitLayout({
    super.key,
    required this.artwork,
    required this.details,
    required this.controls,
    this.actions,
    this.artworkInset = 6,
  });

  final Widget artwork;
  final Widget details;
  final Widget controls;
  final Widget? actions;
  final double artworkInset;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final content = <Widget>[
        const SizedBox(height: 22),
        details,
        const SizedBox(height: 12),
        controls,
        if (actions != null) ...[const SizedBox(height: 10), actions!],
      ];
      final cover = AspectRatio(
        aspectRatio: 1,
        child: Padding(padding: EdgeInsets.all(artworkInset), child: artwork),
      );
      final compact = constraints.maxHeight < 480 || MediaQuery.textScalerOf(context).scale(14) > 22;
      return Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 520),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 8, 24, 12),
            child: compact
                ? SingleChildScrollView(child: Column(children: [cover, ...content]))
                : Column(
                    children: [
                      Expanded(child: Center(child: cover)),
                      ...content,
                    ],
                  ),
          ),
        ),
      );
    },
  );
}
