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
    final useMonochromeIcon = ref.watch(finampSettingsProvider.useMonochromeIcon);
    final icon = SvgPicture.asset(
      overrideColor != null || useMonochromeIcon
          ? "images/slime_glacier_bit_monochrome.svg"
          : "images/slime_glacier_bit.svg",
      width: width,
      height: height,
    );
    final scheme = Theme.of(context).colorScheme;
    if (overrideColor == null && !useMonochromeIcon) return icon;
    final color = overrideColor ?? scheme.primary;
    return ColorFiltered(colorFilter: ColorFilter.mode(color, BlendMode.srcIn), child: icon);
  }
}
