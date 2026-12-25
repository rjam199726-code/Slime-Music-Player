import 'package:finamp/theme/slime_interface_style.dart';
import 'package:flutter/material.dart';

/// Paint the row surface on Material so ListTile ink remains visible.
class SlimeListSurface extends StatelessWidget {
  const SlimeListSurface({super.key, required this.style, required this.child});

  final SlimeInterfaceStyle style;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final plain = style == SlimeInterfaceStyle.slimeFlow;
    return Material(
      type: plain ? MaterialType.transparency : MaterialType.canvas,
      color: plain ? null : Theme.of(context).colorScheme.surfaceContainerLow,
      shape: plain ? null : RoundedRectangleBorder(borderRadius: BorderRadius.circular(style.cornerRadius + 4)),
      clipBehavior: plain ? Clip.none : Clip.antiAlias,
      child: child,
    );
  }
}
