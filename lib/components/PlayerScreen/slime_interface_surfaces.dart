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
    return ClipRRect(
      borderRadius: BorderRadius.circular(style == SlimeInterfaceStyle.rackTerminal ? 4 : 14),
      child: child,
    );
  }
}
