import 'package:finamp/theme/slime_interface_style.dart';
import 'package:flutter/material.dart';

ColorScheme slimeInterfaceColorScheme(
  ColorScheme original,
  SlimeInterfaceStyle style, {
  required bool customAccent,
  required bool amoled,
}) {
  if (style == SlimeInterfaceStyle.slimeFlow) return original;
  final dark = original.brightness == Brightness.dark;
  final rack = style == SlimeInterfaceStyle.rackTerminal;
  final seed = rack ? const Color(0xff71dba9) : const Color(0xffd99a63);
  final base = customAccent ? original : ColorScheme.fromSeed(seedColor: seed, brightness: original.brightness);
  final surface = dark
      ? (amoled
            ? Colors.black
            : rack
            ? const Color(0xff101a18)
            : const Color(0xff201913))
      : (rack ? const Color(0xfff0f5f2) : const Color(0xfff8f1e8));
  final low = dark
      ? (rack ? const Color(0xff15231e) : const Color(0xff2b2119))
      : (rack ? const Color(0xffe5eee8) : const Color(0xffefe3d5));
  final high = dark
      ? (rack ? const Color(0xff20342b) : const Color(0xff3b2c20))
      : (rack ? const Color(0xffd4e3d9) : const Color(0xffe7d3bf));
  return base.copyWith(
    surface: surface,
    surfaceDim: surface,
    surfaceBright: high,
    surfaceContainerLowest: surface,
    surfaceContainerLow: low,
    surfaceContainer: low,
    surfaceContainerHigh: high,
    surfaceContainerHighest: high,
    outline: rack
        ? (dark ? const Color(0xff82948a) : const Color(0xff59695e))
        : (dark ? const Color(0xffb69a82) : const Color(0xff775a43)),
    outlineVariant: dark ? high : (rack ? const Color(0xffb6c6ba) : const Color(0xffd2bba5)),
  );
}

ThemeData applySlimeInterfaceTheme(ThemeData base, SlimeInterfaceStyle style) {
  if (style == SlimeInterfaceStyle.slimeFlow) return base;
  final colors = base.colorScheme;
  final radius = BorderRadius.circular(style.cornerRadius);
  final shape = RoundedRectangleBorder(borderRadius: radius);
  final text = style == SlimeInterfaceStyle.rackTerminal
      ? base.textTheme.apply(fontFamily: 'monospace')
      : base.textTheme.copyWith(
          headlineSmall: base.textTheme.headlineSmall?.copyWith(fontFamily: 'serif'),
          titleLarge: base.textTheme.titleLarge?.copyWith(fontFamily: 'serif'),
        );
  return base.copyWith(
    scaffoldBackgroundColor: colors.surface,
    canvasColor: colors.surface,
    textTheme: text,
    cardTheme: CardThemeData(
      color: colors.surfaceContainerLow,
      shape: RoundedRectangleBorder(
        borderRadius: radius,
        side: BorderSide(color: colors.outlineVariant),
      ),
    ),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: colors.surfaceContainerLow,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(style.cornerRadius + 8))),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: colors.surfaceContainerLow,
      border: OutlineInputBorder(
        borderRadius: radius,
        borderSide: BorderSide(color: colors.outlineVariant),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(style: FilledButton.styleFrom(shape: shape)),
    outlinedButtonTheme: OutlinedButtonThemeData(style: OutlinedButton.styleFrom(shape: shape)),
    chipTheme: base.chipTheme.copyWith(
      shape: shape,
      side: BorderSide(color: colors.outlineVariant),
    ),
  );
}
