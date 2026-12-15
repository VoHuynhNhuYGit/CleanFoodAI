import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';

const green = Color(0xff286547),
    ink = Color(0xff23352A),
    leaf = Color(0xff95C8A3);
const macroColors = [green, Color(0xff6597CC), Color(0xffE9B65B), leaf];
bool dark(BuildContext c) => Theme.of(c).brightness == Brightness.dark;
Color primary(BuildContext c) => dark(c) ? const Color(0xffa0dfb5) : green;
Color mint(BuildContext c) =>
    dark(c) ? const Color(0xff244535) : const Color(0xffE6F3E9);
Color muted(BuildContext c) =>
    dark(c) ? const Color(0xffbecdc3) : const Color(0xff59695F);
ThemeData appTheme(bool dark) {
  final scheme =
      ColorScheme.fromSeed(
        seedColor: green,
        brightness: dark ? Brightness.dark : Brightness.light,
      ).copyWith(
        surface: dark ? const Color(0xff1d2d25) : Colors.white,
        onSurface: dark ? const Color(0xffedf7ef) : ink,
        primary: dark ? const Color(0xffa0dfb5) : green,
      );
  final base = ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    fontFamily: kIsWeb ? 'Segoe UI' : null,
    fontFamilyFallback: const ['Arial', 'Roboto', 'Segoe UI Emoji'],
  );
  return base.copyWith(
    scaffoldBackgroundColor: dark
        ? const Color(0xff112018)
        : const Color(0xffF6F8F3),
    textTheme: base.textTheme.copyWith(
      bodyMedium: base.textTheme.bodyMedium!.copyWith(fontSize: 15),
      titleLarge: base.textTheme.titleLarge!.copyWith(
        fontWeight: FontWeight.w700,
        fontSize: 19,
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size(48, 50),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(48, 48),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: scheme.surfaceContainerLow,
      border: OutlineInputBorder(
        borderSide: BorderSide.none,
        borderRadius: BorderRadius.circular(15),
      ),
    ),
    snackBarTheme: const SnackBarThemeData(behavior: SnackBarBehavior.floating),
    listTileTheme: const ListTileThemeData(
      contentPadding: EdgeInsets.symmetric(horizontal: 4),
      titleTextStyle: null,
    ),
  );
}
