import 'package:finamp/services/finamp_settings_helper.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/svg.dart';

class FinampIcon extends ConsumerWidget {
  final double height;
  final double width;
  final Color? overrideColor;
  const FinampIcon(this.width, this.height, {this.overrideColor, super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final icon = SvgPicture.asset("images/finamp_cropped.svg", width: width, height: height);
    final useMonochromeIcon = ref.watch(finampSettingsProvider.useMonochromeIcon);
    final scheme = Theme.of(context).colorScheme;
    // White on dark themes and black on light ones, unless the accent color option is on
    final color = overrideColor ?? (useMonochromeIcon ? scheme.primary : scheme.onSurface);

    // Basically this uses the icon as a mask on top of a solid color
    return ColorFiltered(colorFilter: ColorFilter.mode(color, BlendMode.srcIn), child: icon);
  }
}
