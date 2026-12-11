// Reel getiri: enflasyondan arındırılmış getiri.
//
// Fikir basit: 1 Ocak'ta 100 ₺'ye aldığın şey bugün 130 ₺ ediyorsa
// nominal getirin %30'dur. Ama aynı sürede fiyatlar genel olarak %20
// arttıysa, 130 ₺ ile alabildiğin şeyler 1 Ocak'taki 108,3 ₺'ye denk
// gelir. Yani alım gücün aslında %8,3 arttı. Buna reel getiri denir.
//
//   reel = (1 + nominal) / (1 + enflasyon) − 1        (Fisher denklemi)
//
// Enflasyonu TÜİK'in TÜFE endeksinden (TCMB EVDS üzerinden) alırız:
//   enflasyon = son açıklanan TÜFE / alış ayındaki TÜFE − 1
//
// Bu dosya Flutter'a bağlı değil, test/reel_getiri_test.dart test eder.
import '../models/piyasa.dart';
import 'portfoy_hesaplama.dart';

/// Fisher denklemi. Oranlar ondalık (0.30 = %30).
double reelGetiri(double nominal, double enflasyon) =>
    (1 + nominal) / (1 + enflasyon) - 1;

/// [alis] tarihinden son açıklanan TÜFE ayına kadarki enflasyon (oran).
///
/// [tufe] aylık TÜFE endeksi, eskiden yeniye sıralı. TÜFE ay ay
/// açıklandığı için alış ayının endeksi kullanılır (gün düzeyinde
/// kesin değil, yaklaşık bir değerdir).
/// - Alış ayı, son açıklanan aydan sonraysa henüz veri yoktur: 0 döner.
/// - Alış, eldeki ilk aydan önceyse hesaplanamaz: null döner.
double? donemEnflasyonu(List<GrafikNoktasi> tufe, DateTime alis) {
  if (tufe.isEmpty) return null;
  final alisAyi = DateTime(alis.year, alis.month);
  final son = tufe.last;
  if (!alisAyi.isBefore(DateTime(son.zaman.year, son.zaman.month))) {
    return 0.0;
  }
  for (final n in tufe) {
    if (n.zaman.year == alisAyi.year && n.zaman.month == alisAyi.month) {
      return n.fiyat > 0 ? son.fiyat / n.fiyat - 1 : null;
    }
  }
  return null;
}

/// Bir varlığın reel getirisi.
class VarlikReelGetirisi {
  const VarlikReelGetirisi(this.durum, this.enflasyon);

  final VarlikDurumu durum;

  /// Alıştan bugüne enflasyon (oran).
  final double enflasyon;

  /// Maliyetin bugünkü parayla karşılığı.
  double get enflasyonluMaliyet => durum.toplamMaliyet * (1 + enflasyon);

  double get nominalYuzde => durum.karZararYuzde;

  double get reelYuzde =>
      reelGetiri(durum.karZararYuzde / 100, enflasyon) * 100;
}

/// Tüm portföyün reel getiri özeti.
class ReelGetiriOzeti {
  const ReelGetiriOzeti({
    required this.varliklar,
    required this.hesaplanamayan,
    required this.sonTufeAyi,
  });

  /// Reel getirisi hesaplanabilen varlıklar.
  final List<VarlikReelGetirisi> varliklar;

  /// Fiyatı ya da alış ayının TÜFE'si olmadığı için dışarıda kalanlar.
  final int hesaplanamayan;

  /// Kullanılan en son TÜFE ayı.
  final DateTime? sonTufeAyi;

  bool get bos => varliklar.isEmpty;

  double get _deger => varliklar.fold(0.0, (t, v) => t + v.durum.toplamDeger);
  double get _maliyet =>
      varliklar.fold(0.0, (t, v) => t + v.durum.toplamMaliyet);
  double get _enflasyonluMaliyet =>
      varliklar.fold(0.0, (t, v) => t + v.enflasyonluMaliyet);

  /// Portföyün nominal getirisi (%), aynı varlıklar üzerinden.
  double get nominalYuzde => _maliyet > 0 ? (_deger / _maliyet - 1) * 100 : 0;

  /// Portföyün reel getirisi (%). Her varlığın maliyeti, alındığı aydan
  /// bu yana enflasyonla büyütülüp toplanır; bugünkü değer bununla
  /// karşılaştırılır. Böylece büyük alımlar sonuca daha çok etki eder.
  double get reelYuzde =>
      _enflasyonluMaliyet > 0 ? (_deger / _enflasyonluMaliyet - 1) * 100 : 0;

  /// Bu varlıklar için ortalama enflasyon (%), aynı ağırlıkla.
  double get enflasyonYuzde =>
      _maliyet > 0 ? (_enflasyonluMaliyet / _maliyet - 1) * 100 : 0;

  static ReelGetiriOzeti olustur(PortfoyOzeti ozet, List<GrafikNoktasi> tufe) {
    final liste = <VarlikReelGetirisi>[];
    var disarida = 0;
    for (final d in ozet.varliklar) {
      final tarih = d.varlik.islemTarihi;
      final enf = tarih == null ? null : donemEnflasyonu(tufe, tarih);
      if (!d.fiyatVar || enf == null || d.toplamMaliyet <= 0) {
        disarida++;
        continue;
      }
      liste.add(VarlikReelGetirisi(d, enf));
    }
    return ReelGetiriOzeti(
      varliklar: liste,
      hesaplanamayan: disarida,
      sonTufeAyi: tufe.isEmpty ? null : tufe.last.zaman,
    );
  }
}
