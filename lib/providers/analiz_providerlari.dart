// Analiz sekmesinin provider'ları: portföy değer geçmişi, TÜFE ve reel
// getiri.
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/piyasa.dart';
import '../services/evds_seriler.dart';
import '../services/portfoy_servisi.dart';
import '../utils/portfoy_hesaplama.dart';
import '../utils/reel_getiri.dart';
import 'portfoy_providerlari.dart';

/// Günlük portföy değeri kayıtları (zaman içinde portföy değeri grafiği).
final degerGecmisiProvider = StreamProvider<List<GrafikNoktasi>>((ref) {
  final servis = ref.watch(portfoyServisiProvider);
  if (servis == null) return Stream.value(const []);
  return servis.degerGecmisiniDinle();
});

/// Bugünün değeri kaydedilmeli mi? Fiyatı alınamayan varlık varsa
/// kaydetmeyiz, çünkü o zaman değer gerçeği yansıtmaz.
bool gunlukKayitUygun(PortfoyOzeti ozet) =>
    ozet.varliklar.isNotEmpty && !ozet.eksikFiyatVar && ozet.toplamDeger > 0;

/// Portföy özeti her hesaplandığında bugünün değerini Firestore'a yazar.
/// Grafik bu kayıtlardan oluşur; yani geçmiş, uygulamayı açtığın
/// günlerden birikir. Analiz ekranı bu provider'ı izleyerek çalıştırır.
final gunlukKayitProvider = Provider<void>((ref) {
  String? sonYazilan;
  ref.listen<AsyncValue<PortfoyOzeti>>(portfoyOzetiProvider, (_, yeni) {
    final ozet = yeni.value;
    final servis = ref.read(portfoyServisiProvider);
    if (ozet == null || servis == null || !gunlukKayitUygun(ozet)) return;

    final bugun = DateTime.now();
    final anahtar =
        '${gunAnahtari(bugun)}|${ozet.toplamDeger.toStringAsFixed(2)}';
    if (anahtar == sonYazilan) return; // aynı değeri tekrar yazma
    sonYazilan = anahtar;
    servis
        .gunlukDegerKaydet(bugun, ozet.toplamDeger, ozet.toplamMaliyet)
        .catchError((Object h) => debugPrint('Günlük kayıt yazılamadı: $h'));
  }, fireImmediately: true);
});

/// TÜFE endeksi, portföydeki en eski alışın ayından bugüne.
final tufeProvider = FutureProvider<List<GrafikNoktasi>>((ref) async {
  final varliklar = await ref.watch(varliklarProvider.future);
  final tarihler = varliklar
      .map((v) => v.islemTarihi)
      .whereType<DateTime>()
      .toList();
  if (tarihler.isEmpty) return const [];
  final enEski = tarihler.reduce((a, b) => a.isBefore(b) ? a : b);
  return ref
      .watch(piyasaServisiProvider)
      .evds
      .seri(
        EvdsSerileri.tufe.kod,
        // Bir ay önceden başla ki alış ayının endeksi kesin gelsin.
        baslangic: DateTime(enEski.year, enEski.month - 1),
      );
});

final reelGetiriProvider = FutureProvider<ReelGetiriOzeti>((ref) async {
  final ozet = await ref.watch(portfoyOzetiProvider.future);
  final tufe = await ref.watch(tufeProvider.future);
  return ReelGetiriOzeti.olustur(ozet, tufe);
});
