// BIST 100, döviz ve altın göstergeleri (TCMB EVDS) ile hisse
// kapanışları (EODHD) için provider'lar.
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/piyasa.dart';
import '../services/evds_seriler.dart';
import 'portfoy_providerlari.dart';

/// Bir göstergenin son değeri ve bir önceki iş gününe göre değişimi.
class GostergeDurumu {
  const GostergeDurumu(this.seri, this.son, this.onceki);

  final EvdsSeri seri;
  final GrafikNoktasi? son;
  final GrafikNoktasi? onceki;

  /// Önceki iş gününe göre değişim (%). Veri yoksa null.
  double? get degisimYuzde {
    if (son == null || onceki == null || onceki!.fiyat == 0) return null;
    return (son!.fiyat / onceki!.fiyat - 1) * 100;
  }
}

/// "BIST ve kurlar" listesi: tek EVDS isteğiyle tüm göstergeler.
final gostergelerProvider = FutureProvider<List<GostergeDurumu>>((ref) async {
  final evds = ref.watch(piyasaServisiProvider).evds;
  final seriler = EvdsSerileri.gostergeler;
  final veri = await evds.cokluSeri([
    for (final s in seriler) s.kod,
  ], baslangic: DateTime.now().subtract(const Duration(days: 15)));
  return [
    for (final s in seriler)
      () {
        final liste = veri[s.kod] ?? const [];
        return GostergeDurumu(
          s,
          liste.isEmpty ? null : liste.last,
          liste.length < 2 ? null : liste[liste.length - 2],
        );
      }(),
  ];
});

/// Bir EVDS serisinin son bir yıllık geçmişi (grafik için).
final evdsGecmisProvider = FutureProvider.family<List<GrafikNoktasi>, String>(
  (ref, kod) => ref
      .watch(piyasaServisiProvider)
      .evds
      .seri(kod, baslangic: DateTime.now().subtract(const Duration(days: 366))),
);

/// Bir BIST hissesinin son bir yıllık gün sonu kapanışları (EODHD).
final hisseGecmisProvider = FutureProvider.family<List<GrafikNoktasi>, String>(
  (ref, kod) => ref.watch(piyasaServisiProvider).eodhd.birYillikKapanislar(kod),
);
