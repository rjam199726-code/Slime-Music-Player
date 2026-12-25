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
    return IgnorePointer(child: SlimeFlowBackground(palette: colors));
  }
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
    final radius = BorderRadius.circular(rack ? 4 : 18);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.surfaceContainerHigh,
        borderRadius: radius,
        border: Border.all(color: colors.outline, width: rack ? 1 : 2),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.18), blurRadius: 16, offset: const Offset(0, 6))],
      ),
      child: Padding(
        padding: EdgeInsets.all(rack ? 5 : 6),
        child: ClipRRect(borderRadius: BorderRadius.circular(rack ? 1 : 8), child: child),
      ),
    );
  }
}
