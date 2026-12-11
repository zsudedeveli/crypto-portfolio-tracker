// Piyasa ekranının veri modelleri.

/// Listede görünen bir kripto paranın anlık durumu (₺ çifti).
class PiyasaVarligi {
  const PiyasaVarligi({
    required this.sembol,
    required this.fiyat,
    required this.yuzde24s,
    required this.yuksek24s,
    required this.dusuk24s,
  });

  /// Kısa ad, ör. "BTC".
  final String sembol;

  /// Son fiyat (₺).
  final double fiyat;

  /// Son 24 saatteki değişim (%).
  final double yuzde24s;

  final double yuksek24s;
  final double dusuk24s;
}

/// Grafikteki tek bir nokta.
class GrafikNoktasi {
  const GrafikNoktasi(this.zaman, this.fiyat);
  final DateTime zaman;
  final double fiyat;
}

/// Grafik zaman aralıkları ve Binance'ten istenecek mum ayarları.
enum GrafikAraligi {
  yediGun('7G', '1h', 168), // 7 gün × 24 saat
  birAy('1A', '4h', 180), // 30 gün × 6
  ucAy('3A', '1d', 90),
  birYil('1Y', '1d', 365);

  const GrafikAraligi(this.etiket, this.mumAraligi, this.mumSayisi);

  final String etiket;

  /// Binance "interval" değeri.
  final String mumAraligi;

  /// Kaç mum (nokta) istenecek.
  final int mumSayisi;
}
