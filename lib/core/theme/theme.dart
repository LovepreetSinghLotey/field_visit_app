import 'package:flutter/material.dart';

const pine = Color(0xff005347);
const lime = Color(0xffc4f481);
const cream = Color(0xfffffbed);

ThemeData theme(Brightness brightness) {
  final dark = brightness == Brightness.dark;
  final colors = ColorScheme.fromSeed(seedColor: pine, brightness: brightness)
      .copyWith(
        primary: dark ? lime : pine,
        onPrimary: dark ? pine : Colors.white,
        surface: dark ? const Color(0xff10221e) : const Color(0xfffafaf5),
        surfaceContainerLowest: dark ? const Color(0xff1b332d) : Colors.white,
        onSurface: dark ? cream : const Color(0xff122f29),
        outlineVariant: dark
            ? const Color(0xff3a554d)
            : const Color(0xffd8dfd9),
      );
  final border = OutlineInputBorder(
    borderRadius: BorderRadius.circular(16),
    borderSide: BorderSide(color: colors.outlineVariant),
  );
  return ThemeData(
    colorScheme: colors,
    fontFamily: 'DM Sans',
    scaffoldBackgroundColor: colors.surface,
    appBarTheme: AppBarTheme(
      centerTitle: false,
      backgroundColor: colors.surface,
      scrolledUnderElevation: 0,
      titleTextStyle: TextStyle(
        fontFamily: 'DM Sans',
        fontWeight: FontWeight.bold,
        fontSize: 22,
        color: colors.onSurface,
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: colors.surfaceContainerLowest,
      enabledBorder: border,
      border: border,
      focusedBorder: border.copyWith(
        borderSide: BorderSide(color: colors.primary, width: 2),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size(0, 56),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        textStyle: const TextStyle(
          fontFamily: 'DM Sans',
          fontSize: 17,
          fontWeight: FontWeight.bold,
        ),
      ),
    ),
  );
}

const titleStyle = TextStyle(
  fontWeight: FontWeight.bold,
  fontSize: 32,
  letterSpacing: -1.2,
);
const labelStyle = TextStyle(fontWeight: FontWeight.w700, fontSize: 16);
