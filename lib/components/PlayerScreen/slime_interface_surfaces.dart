import 'package:finamp/components/PlayerScreen/slime_flow.dart';
import 'package:finamp/theme/slime_interface_style.dart';
import 'package:flutter/material.dart';

/// The live flow remains driven by display vsync in both styles.
class SlimeInterfaceBackdrop extends StatelessWidget {
  const SlimeInterfaceBackdrop({super.key, required this.style});
  final SlimeInterfaceStyle style;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return IgnorePointer(
      child: Stack(
        fit: StackFit.expand,
        children: [
          SlimeFlowBackground(palette: colors),
          RepaintBoundary(child: CustomPaint(painter: _PanelPattern(style, colors.outline))),
        ],
      ),
    );
  }
}

class _PanelPattern extends CustomPainter {
  const _PanelPattern(this.style, this.color);
  final SlimeInterfaceStyle style;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color.withValues(alpha: 0.12)
      ..strokeWidth = 0.7
      ..style = PaintingStyle.stroke;
    if (style == SlimeInterfaceStyle.rackTerminal) {
      for (double x = 0; x < size.width; x += 32) {
        canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
      }
      for (double y = 0; y < size.height; y += 32) {
        canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
      }
    } else if (style == SlimeInterfaceStyle.cassetteRoom) {
      for (double y = 0; y < size.height; y += 8) {
        canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
      }
    }
  }

  @override
  bool shouldRepaint(_PanelPattern oldDelegate) => style != oldDelegate.style || color != oldDelegate.color;
}

/// The cover remains square and centered in the shared player layout.
class SlimeInterfaceArtworkFrame extends StatelessWidget {
  const SlimeInterfaceArtworkFrame({super.key, required this.style, required this.child});
  final SlimeInterfaceStyle style;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    if (style == SlimeInterfaceStyle.slimeFlow) {
      return SlimeFlowArtworkFrame(color: colors.primary, child: child);
    }
    final rack = style == SlimeInterfaceStyle.rackTerminal;
    final radius = BorderRadius.circular(rack ? 5 : 20);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.surfaceContainerHigh,
        borderRadius: radius,
        border: Border.all(color: colors.outline, width: rack ? 1 : 2),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.22), blurRadius: 16, offset: const Offset(0, 6))],
      ),
      child: Padding(
        padding: EdgeInsets.all(rack ? 5 : 8),
        child: ClipRRect(borderRadius: BorderRadius.circular(rack ? 2 : 12), child: child),
      ),
    );
  }
}

/// A compact instrument strip or a cassette window around the live controls.
class SlimeInterfaceControlPanel extends StatelessWidget {
  const SlimeInterfaceControlPanel({super.key, required this.style, required this.child});
  final SlimeInterfaceStyle style;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (style == SlimeInterfaceStyle.slimeFlow) return child;
    final colors = Theme.of(context).colorScheme;
    final rack = style == SlimeInterfaceStyle.rackTerminal;
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 8),
      padding: const EdgeInsets.fromLTRB(8, 6, 8, 6),
      decoration: BoxDecoration(
        color: colors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(rack ? 4 : 20),
        border: Border.all(color: colors.outlineVariant),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ExcludeSemantics(
            child: SizedBox(
              height: rack ? 3 : 18,
              width: double.infinity,
              child: CustomPaint(painter: _ControlStripPainter(rack, colors.primary)),
            ),
          ),
          const SizedBox(height: 4),
          child,
        ],
      ),
    );
  }
}

class _ControlStripPainter extends CustomPainter {
  const _ControlStripPainter(this.rack, this.color);
  final bool rack;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = color.withValues(alpha: 0.55);
    if (rack) {
      for (double x = 0; x < size.width; x += 8) {
        canvas.drawRect(Rect.fromLTWH(x, 0, 4, size.height), paint);
      }
    } else {
      final center = Offset(size.width / 2, size.height / 2);
      final window = Rect.fromCenter(center: center, width: size.width * 0.65, height: size.height);
      paint.style = PaintingStyle.stroke;
      paint.strokeWidth = 1.2;
      canvas.drawRRect(RRect.fromRectAndRadius(window, const Radius.circular(9)), paint);
      for (final x in [window.left + 12, window.right - 12]) {
        canvas.drawCircle(Offset(x, center.dy), 5, paint);
        canvas.drawCircle(Offset(x, center.dy), 2, paint);
      }
      canvas.drawLine(Offset(window.left + 22, center.dy), Offset(window.right - 22, center.dy), paint);
    }
  }

  @override
  bool shouldRepaint(_ControlStripPainter oldDelegate) => rack != oldDelegate.rack || color != oldDelegate.color;
}
