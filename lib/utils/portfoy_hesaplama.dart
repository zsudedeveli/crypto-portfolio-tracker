// Portföy hesaplamaları: değer, kâr/zarar, ağırlık.
// Flutter ve Firebase'e bağlı değil; test/portfoy_hesaplama_test.dart
// bu dosyayı tek başına test eder.
import '../models/varlik.dart';

/// Bir varlığın güncel fiyatla hesaplanmış değerleri.
class VarlikDurumu {
  final Varlik varlik;

  /// Güncel birim fiyat (₺). Fiyat alınamadıysa null.
  final double? guncelFiyat;

  const VarlikDurumu(this.varlik, this.guncelFiyat);

  bool get fiyatVar => guncelFiyat != null;

  double get toplamMaliyet => varlik.toplamMaliyet;

  /// Fiyat alınamadıysa maliyetten gösterilir; böylece toplam,
  /// sahte bir %100 zarar göstermez.
  double get toplamDeger => (guncelFiyat ?? varlik.alisFiyati) * varlik.adet;

  /// Kâr/zarar (₺) = güncel değer − maliyet.
  double get karZarar => fiyatVar ? toplamDeger - toplamMaliyet : 0.0;

  /// Kâr/zarar yüzdesi = kâr/zarar ÷ maliyet × 100.
  double get karZararYuzde =>
      toplamMaliyet > 0 ? karZarar / toplamMaliyet * 100 : 0.0;
}

/// Tüm portföyün özeti.
class PortfoyOzeti {
  final List<VarlikDurumu> varliklar;

  const PortfoyOzeti(this.varliklar);

  /// Varlık listesi ve fiyat tablosundan (anahtar: "kripto:BTC") özet yapar.
  factory PortfoyOzeti.olustur(
    List<Varlik> liste,
    Map<String, double?> fiyatlar,
  ) {
    return PortfoyOzeti([
      for (final v in liste) VarlikDurumu(v, fiyatlar[v.fiyatAnahtari]),
    ]);
  }

  double get toplamDeger => varliklar.fold(0.0, (t, v) => t + v.toplamDeger);

  double get toplamMaliyet =>
      varliklar.fold(0.0, (t, v) => t + v.toplamMaliyet);

  double get toplamKarZarar => varliklar.fold(0.0, (t, v) => t + v.karZarar);

  /// Toplam kâr/zarar yüzdesi. Fiyatı alınamayan varlıklar hem kâra hem
  /// maliyete katılmaz, yoksa yüzde yanlış küçülürdü.
  double get toplamKarZararYuzde {
    final fiyatliMaliyet = varliklar
        .where((v) => v.fiyatVar)
        .fold(0.0, (t, v) => t + v.toplamMaliyet);
    return fiyatliMaliyet > 0 ? toplamKarZarar / fiyatliMaliyet * 100 : 0.0;
  }

  /// En az bir varlığın fiyatı alınamadıysa true.
  bool get eksikFiyatVar => varliklar.any((v) => !v.fiyatVar);

  /// Bir varlığın portföy içindeki ağırlığı (%).
  double agirlikYuzde(VarlikDurumu v) =>
      toplamDeger > 0 ? v.toplamDeger / toplamDeger * 100 : 0.0;

  /// Sembole göre değer dağılımı (aynı sembol birden çok kez eklendiyse
  /// birleştirilir), büyükten küçüğe sıralı.
  List<MapEntry<String, double>> dagilim() {
    final toplamlar = <String, double>{};
    for (final v in varliklar) {
      final s = v.varlik.sembol;
      toplamlar[s] = (toplamlar[s] ?? 0) + v.toplamDeger;
    }
    return toplamlar.entries.where((e) => e.value > 0).toList()
      ..sort((a, b) => b.value.compareTo(a.value));
  }

  /// Varlık türüne göre değer dağılımı (kripto, hisse, döviz, altın),
  /// büyükten küçüğe sıralı.
  List<MapEntry<VarlikTuru, double>> turDagilimi() {
    final toplamlar = <VarlikTuru, double>{};
    for (final v in varliklar) {
      toplamlar[v.varlik.tur] = (toplamlar[v.varlik.tur] ?? 0) + v.toplamDeger;
    }
    return toplamlar.entries.where((e) => e.value > 0).toList()
      ..sort((a, b) => b.value.compareTo(a.value));
  }

  /// Getiri yüzdesine göre sıralı liste (en çok kazandıran başta).
  /// Fiyatı alınamayanlar dışarıda kalır.
  List<VarlikDurumu> getiriSirali() =>
      varliklar.where((v) => v.fiyatVar).toList()
        ..sort((a, b) => b.karZararYuzde.compareTo(a.karZararYuzde));
}
