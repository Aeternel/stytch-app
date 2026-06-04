import 'package:flutter/material.dart';

import 'stytch_colors.dart';

abstract final class StytchTheme {
  static ThemeData dark() {
    const base = ColorScheme.dark(
      primary: StytchColors.gold,
      secondary: StytchColors.goldSoft,
      surface: StytchColors.panel,
      error: StytchColors.red,
      onPrimary: StytchColors.black,
      onSecondary: StytchColors.black,
      onSurface: StytchColors.text,
      onError: StytchColors.textBright,
    );

    final textTheme = ThemeData.dark().textTheme.apply(
      bodyColor: StytchColors.text,
      displayColor: StytchColors.text,
      fontFamily: 'Nunito',
    );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: base,
      scaffoldBackgroundColor: StytchColors.scaffold,
      splashFactory: NoSplash.splashFactory,
      highlightColor: Colors.transparent,
      textTheme: textTheme.copyWith(
        displayLarge: textTheme.displayLarge?.copyWith(
          fontFamily: 'InstrumentSans',
          fontWeight: FontWeight.w700,
          letterSpacing: -1.5,
        ),
        displayMedium: textTheme.displayMedium?.copyWith(
          fontFamily: 'InstrumentSans',
          fontWeight: FontWeight.w700,
        ),
        headlineLarge: textTheme.headlineLarge?.copyWith(
          fontFamily: 'InstrumentSans',
          fontWeight: FontWeight.w700,
        ),
        headlineMedium: textTheme.headlineMedium?.copyWith(
          fontFamily: 'InstrumentSans',
          fontWeight: FontWeight.w700,
        ),
        titleLarge: textTheme.titleLarge?.copyWith(
          fontFamily: 'InstrumentSans',
          fontWeight: FontWeight.w700,
          letterSpacing: -0.4,
        ),
        titleMedium: textTheme.titleMedium?.copyWith(
          fontFamily: 'InstrumentSans',
          fontWeight: FontWeight.w700,
        ),
        labelLarge: textTheme.labelLarge?.copyWith(
          fontFamily: 'InstrumentSans',
          fontWeight: FontWeight.w700,
          letterSpacing: 0.8,
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: StytchColors.panel,
        labelStyle: const TextStyle(color: StytchColors.textDim),
        hintStyle: const TextStyle(color: StytchColors.textFaint),
        enabledBorder: const OutlineInputBorder(
          borderRadius: BorderRadius.zero,
          borderSide: BorderSide(color: StytchColors.borderLight),
        ),
        focusedBorder: const OutlineInputBorder(
          borderRadius: BorderRadius.zero,
          borderSide: BorderSide(color: StytchColors.borderLight, width: 1.5),
        ),
        border: const OutlineInputBorder(
          borderRadius: BorderRadius.zero,
          borderSide: BorderSide(color: StytchColors.borderLight),
        ),
      ),
      dividerColor: StytchColors.borderLight,
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: false,
        foregroundColor: StytchColors.text,
      ),
    );
  }
}
