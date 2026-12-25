// ignore_for_file: unnecessary_const, prefer_const_constructors
import 'package:flutter/material.dart';

class Styles {
  static ThemeData themeData(bool isDarkTheme, BuildContext context) {
    // Flutter 3.22 switched the canvas, scaffold, dialog and bottom sheet
    // defaults from `colorScheme.background` (now deprecated) to
    // `colorScheme.surface`, which is the orange accent in this theme. Pin them
    // to the app background so screens look the way they did on Flutter 3.3.
    final background =
        isDarkTheme ? const Color(0xFF212121) : const Color(0xFFF7F7F7);
    return ThemeData(
      useMaterial3: true,
      textTheme: isDarkTheme
          ? ThemeData.dark().textTheme.apply(
                fontFamily: 'Poppins',
              )
          : ThemeData.light().textTheme.apply(
                fontFamily: 'Poppins',
              ),
      appBarTheme: AppBarTheme(
          backgroundColor:
              !isDarkTheme ? const Color(0xFFF7F7F7) : const Color(0xFF202124),
          iconTheme: const IconThemeData(
            color: Color(0xFF000000),
          ),
          titleTextStyle: TextStyle(
              color: !isDarkTheme
                  ? const Color(0xFFF7F7F7)
                  : const Color(0xFF202124),
              fontFamily: 'PoppinsSB',
              fontSize: 21)),
      primaryColor: const Color(0xFFF57C00),
      iconTheme: const IconThemeData(color: Color(0xFFF57C00)),
      canvasColor: background,
      scaffoldBackgroundColor: background,
      dialogTheme: DialogThemeData(backgroundColor: background),
      bottomSheetTheme: BottomSheetThemeData(backgroundColor: background),
      colorScheme: ColorScheme(
        primary: const Color(0xFFF57C00),
        primaryContainer:
            !isDarkTheme ? const Color(0xFF8f4700) : const Color(0xFF202124),
        secondary:
            isDarkTheme ? const Color(0xFF202124) : const Color(0xFF8f4700),
        secondaryContainer: const Color(0xFF141517),
        surface: const Color(0xFFF57C00),
        error: const Color(0xFFFF0000),
        onPrimary:
            isDarkTheme ? const Color(0xFF212121) : const Color(0xFFF7F7F7),
        onSecondary:
            isDarkTheme ? const Color(0xFF212121) : const Color(0xFFF7F7F7),
        onSurface:
            isDarkTheme ? const Color(0xFF212121) : const Color(0xFFF7F7F7),
        onError: const Color(0xFFFFFFFF),
        brightness: isDarkTheme ? Brightness.dark : Brightness.light,
      ),
    );
  }
}
