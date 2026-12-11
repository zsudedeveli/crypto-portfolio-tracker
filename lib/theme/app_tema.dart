import 'package:flutter/material.dart';
import 'app_renkleri.dart';

/// Uygulamanın genel teması: koyu zemin, zümrüt yeşil, gold vurgu.
ThemeData uygulamaTemasi() {
  return ThemeData.dark().copyWith(
    scaffoldBackgroundColor: Renk.arkaPlan,
    colorScheme: const ColorScheme.dark(
      primary: Renk.altin,
      onPrimary: Renk.altinUstuYazi,
      secondary: Renk.soluk,
      surface: Renk.kart,
      onSurface: Renk.baslik,
    ),
    snackBarTheme: const SnackBarThemeData(
      backgroundColor: Renk.kart,
      contentTextStyle: TextStyle(color: Renk.baslik),
    ),
    progressIndicatorTheme: const ProgressIndicatorThemeData(
      color: Renk.altin,
    ),
  );
}
