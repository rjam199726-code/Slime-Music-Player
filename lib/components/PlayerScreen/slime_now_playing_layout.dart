import 'dart:math' as math;

import 'package:finamp/theme/slime_interface_style.dart';
import 'package:flutter/material.dart';

/// The two player compositions share playback services and the animated background.
class SlimeNowPlayingLayout extends StatelessWidget {
  const SlimeNowPlayingLayout({
    super.key,
    required this.style,
    required this.details,
    required this.controls,
    required this.artwork,
    this.actions,
  });

  final SlimeInterfaceStyle style;
  final Widget details;
  final Widget controls;
  final Widget artwork;
  final Widget? actions;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final rack = style == SlimeInterfaceStyle.rackTerminal;
      final compact = constraints.maxHeight < 520 || MediaQuery.textScalerOf(context).scale(14) > 21;
      final horizontal = constraints.maxWidth < 340 ? 12.0 : (rack ? 24.0 : 32.0);
      final contentWidth = math.min(480.0, math.max(0.0, constraints.maxWidth - horizontal * 2));
      final cover = SizedBox.square(
        dimension: math.min(contentWidth * (rack ? 0.90 : 0.94), compact ? 300.0 : 400.0),
        child: artwork,
      );
      final content = <Widget>[
        Center(child: cover),
        const SizedBox(height: 18),
        details,
        const SizedBox(height: 12),
        controls,
        if (actions != null) ...[const SizedBox(height: 8), actions!],
      ];
      return Padding(
        padding: EdgeInsets.only(bottom: compact ? 16 : 32),
        child: Center(
          child: SizedBox(
            width: contentWidth,
            child: compact
                ? SingleChildScrollView(
                    child: Column(mainAxisSize: MainAxisSize.min, children: content),
                  )
                : Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Flexible(
                        child: Center(
                          child: FittedBox(fit: BoxFit.scaleDown, child: cover),
                        ),
                      ),
                      const SizedBox(height: 18),
                      details,
                      const SizedBox(height: 12),
                      controls,
                      if (actions != null) ...[const SizedBox(height: 8), actions!],
                    ],
                  ),
          ),
        ),
      );
    },
  );
}

