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
        padding: EdgeInsets.all(rack ? 5 : 10),
        child: rack
            ? ClipRRect(borderRadius: BorderRadius.circular(1), child: child)
            : Column(
                children: [
                  Text(
                    'TAPE ROOM',
                    style: Theme.of(
                      context,
                    ).textTheme.labelSmall?.copyWith(letterSpacing: 2, color: colors.onSurfaceVariant),
                  ),
                  const SizedBox(height: 6),
                  Expanded(
                    child: Center(
                      child: AspectRatio(
                        aspectRatio: 1,
                        child: ClipRRect(borderRadius: BorderRadius.circular(8), child: child),
                      ),
                    ),
                  ),
                  const SizedBox(height: 6),
                  const SlimeTapeReels(),
                ],
              ),
      ),
    );
  }
}

/// A compact cassette window used on the deck and in the mini-player.
class SlimeTapeReels extends StatelessWidget {
  const SlimeTapeReels({super.key});

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.onSurfaceVariant;
    return ExcludeSemantics(
      child: SizedBox(
        height: 16,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.adjust, size: 16, color: color),
            const SizedBox(width: 5),
            Flexible(child: Container(height: 1, width: 80, color: color)),
            const SizedBox(width: 5),
            Icon(Icons.adjust, size: 16, color: color),
          ],
        ),
      ),
    );
  }
}
