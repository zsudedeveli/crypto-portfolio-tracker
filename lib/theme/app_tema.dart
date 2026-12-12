import 'package:flutter/material.dart';

import 'app_renkleri.dart';

/// Ayarlar'dan seçilebilen temalar.
enum TemaSecimi {
  zumrut('Zümrüt', 'Koyu zümrüt yeşil ve altın'),
  acik('Açık', 'Beyaz zemin, koyu yazı'),
  koyu('Koyu', 'Siyah zemin, açık yazı'),
  sistem('Sistem', 'Telefon açıksa Açık, koyuysa Koyu');

  const TemaSecimi(this.etiket, this.aciklama);

  final String etiket;
  final String aciklama;

  /// Kayıtlı ad bilinmiyorsa varsayılan Zümrüt.
  static TemaSecimi adindan(String? ad) =>
      values.firstWhere((t) => t.name == ad, orElse: () => zumrut);
}

/// Seçilen temanın ThemeData'sı. Varsayılan Zümrüt.
///
/// "Sistem" için açık temayı döner; koyu karşılığı [koyuKarsiligi] verir.
ThemeData uygulamaTemasi([TemaSecimi secim = TemaSecimi.zumrut]) {
  switch (secim) {
    case TemaSecimi.zumrut:
      return _zumrutTemasi();
    case TemaSecimi.acik:
    case TemaSecimi.sistem:
      return _acikTema(AsapRenkleri.acik);
    case TemaSecimi.koyu:
      return _koyuTema(AsapRenkleri.koyu);
  }
}

/// "Sistem" seçiliyken telefon koyu moddaysa kullanılacak tema.
ThemeData? koyuKarsiligi(TemaSecimi secim) =>
    secim == TemaSecimi.sistem ? uygulamaTemasi(TemaSecimi.koyu) : null;

/// Zümrüt: temalar eklenmeden önceki temanın aynısı, üstüne yalnızca
/// renk takımı eklendi (bu çizimi değiştirmez).
ThemeData _zumrutTemasi() {
  const r = AsapRenkleri.zumrut;
  return ThemeData.dark().copyWith(
    scaffoldBackgroundColor: r.arkaPlan,
    colorScheme: ColorScheme.dark(
      primary: r.vurgu,
      onPrimary: r.vurguUstuYazi,
      secondary: r.soluk,
      surface: r.kart,
      onSurface: r.baslik,
    ),
    snackBarTheme: SnackBarThemeData(
      backgroundColor: r.kart,
      contentTextStyle: TextStyle(color: r.baslik),
    ),
    progressIndicatorTheme: ProgressIndicatorThemeData(color: r.vurgu),
    extensions: const [AsapRenkleri.zumrut],
  );
}

ThemeData _acikTema(AsapRenkleri r) {
  return ThemeData.light().copyWith(
    scaffoldBackgroundColor: r.arkaPlan,
    colorScheme: ColorScheme.light(
      primary: r.vurgu,
      onPrimary: r.vurguUstuYazi,
      secondary: r.soluk,
      surface: r.kart,
      onSurface: r.baslik,
      error: r.hata,
    ),
    snackBarTheme: SnackBarThemeData(
      backgroundColor: r.baslik,
      contentTextStyle: TextStyle(color: r.kart),
    ),
    progressIndicatorTheme: ProgressIndicatorThemeData(color: r.vurgu),
    extensions: [r],
  );
}

ThemeData _koyuTema(AsapRenkleri r) {
  return ThemeData.dark().copyWith(
    scaffoldBackgroundColor: r.arkaPlan,
    colorScheme: ColorScheme.dark(
      primary: r.vurgu,
      onPrimary: r.vurguUstuYazi,
      secondary: r.soluk,
      surface: r.kart,
      onSurface: r.baslik,
      error: r.hata,
    ),
    snackBarTheme: SnackBarThemeData(
      backgroundColor: r.kart,
      contentTextStyle: TextStyle(color: r.baslik),
    ),
    progressIndicatorTheme: ProgressIndicatorThemeData(color: r.vurgu),
    extensions: [r],
  );
}
