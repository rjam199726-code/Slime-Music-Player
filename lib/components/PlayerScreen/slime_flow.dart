import 'dart:math' as math;
import 'dart:async';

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

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final rect = Offset.zero & size;
    final t = (previewPhase ?? clock.value) * math.pi * 2;
    final light = palette.brightness == Brightness.light;
    canvas.drawRect(rect, Paint()..color = light ? const Color(0xfff1f4f2) : const Color(0xff101417));
    final colors = [palette.primary, palette.tertiary, palette.secondary];
    for (var i = 0; i < colors.length; i++) {
      final phase = t + i * 2.1;
      final center = Offset(size.width * (0.5 + 0.42 * math.cos(phase)), size.height * (0.43 + 0.37 * math.sin(phase)));
      final radius = math.max(size.width, size.height) * (0.55 + 0.05 * math.sin(phase));
      final paint = Paint()
        ..shader = RadialGradient(
          colors: [
            colors[i].withValues(alpha: light ? 0.30 : 0.57),
            colors[i].withValues(alpha: light ? 0.12 : 0.20),
            colors[i].withValues(alpha: 0),
          ],
          stops: const [0, 0.48, 1],
        ).createShader(Rect.fromCircle(center: center, radius: radius));
      canvas.drawRect(rect, paint);
    }
    // Each ribbon has independent harmonics. Integer time harmonics keep the
    // long loop seamless while the width and curvature continually change.
    const seeds = [1.7, 4.2, 2.6, 5.3];
    const levels = [0.25, 0.47, 0.66, 0.83];
    const samples = 16;
    for (var ribbon = 0; ribbon < seeds.length; ribbon++) {
      final seed = seeds[ribbon];
      final center = <double>[];
      final widths = <double>[];
      for (var i = 0; i <= samples; i++) {
        final x = i / samples;
        final u = x * math.pi * 2;
        center.add(
          size.height *
              (levels[ribbon] +
                  (0.5 - x) * (0.19 + ribbon * 0.018) +
                  0.072 * math.sin(u * (0.75 + ribbon * 0.09) + 2 * t + seed) +
                  0.033 * math.sin(u * 1.55 - 3 * t + seed * 1.8) +
                  0.023 * math.sin(u * 0.42 + t + seed * 2.3)),
        );
        widths.add(
          size.height *
              (0.047 + 0.023 * math.sin(u * 0.72 + 2 * t + seed) + 0.013 * math.sin(u * 1.28 - t + seed * 1.4)),
        );
      }
      List<Offset> strand(double fraction) => [
        for (var i = 0; i <= samples; i++) Offset(size.width * i / samples, center[i] + widths[i] * fraction),
      ];
      final top = strand(-1);
      final bottom = strand(1).reversed.toList();
      final sheet = _smoothPath(top)..lineTo(bottom.first.dx, bottom.first.dy);
      _appendSmoothPath(sheet, bottom);
      sheet.close();
      final color = colors[ribbon % colors.length];
      final sheen = LinearGradient(
        colors: [
          color.withValues(alpha: 0.015),
          color.withValues(alpha: light ? 0.10 : 0.22),
          color.withValues(alpha: light ? 0.06 : 0.13),
          color.withValues(alpha: 0.01),
        ],
        stops: const [0, 0.34, 0.67, 1],
      ).createShader(rect);
      canvas.drawPath(sheet, Paint()..shader = sheen);

      // Fine strands fan out and converge with the ribbon's changing width.
      final threadPaint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.8
        ..shader = LinearGradient(
          colors: [
            color.withValues(alpha: 0.02),
            color.withValues(alpha: light ? 0.18 : 0.38),
            color.withValues(alpha: light ? 0.11 : 0.22),
            color.withValues(alpha: 0.015),
          ],
          stops: const [0, 0.35, 0.7, 1],
        ).createShader(rect);
      for (var thread = 0; thread <= 8; thread++) {
        threadPaint.strokeWidth = thread == 0 || thread == 8 ? 1.35 : 0.7;
        canvas.drawPath(_smoothPath(strand(-1 + thread / 4)), threadPaint);
      }
    }
    // A fixed scrim keeps controls legible as the colors move.
    canvas.drawRect(
      rect,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: light
              ? const [Color(0x44ffffff), Color(0x22ffffff), Color(0xcfffffff)]
              : const [Color(0x330b1014), Color(0x100b1014), Color(0xc90b1014)],
          stops: [0, 0.47, 1],
        ).createShader(rect),
    );
  }

  // Interpolating cubic curves keep the sampled strands smooth at joins.
  static Path _smoothPath(List<Offset> points) {
    final path = Path()..moveTo(points.first.dx, points.first.dy);
    _appendSmoothPath(path, points);
    return path;
  }

  static void _appendSmoothPath(Path path, List<Offset> points) {
    for (var i = 0; i < points.length - 1; i++) {
      final before = points[i == 0 ? 0 : i - 1];
      final start = points[i];
      final end = points[i + 1];
      final after = points[i + 2 < points.length ? i + 2 : points.length - 1];
      final c1 = start + (end - before) / 6;
      final c2 = end - (after - start) / 6;
      path.cubicTo(c1.dx, c1.dy, c2.dx, c2.dy, end.dx, end.dy);
    }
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
      borderRadius: BorderRadius.circular(18),
      border: Border.all(color: color.withValues(alpha: 0.48), width: 1.5),
      boxShadow: [
        BoxShadow(color: color.withValues(alpha: 0.22), blurRadius: 28, spreadRadius: 2),
        const BoxShadow(color: Color(0x66000000), blurRadius: 18, offset: Offset(0, 8)),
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
