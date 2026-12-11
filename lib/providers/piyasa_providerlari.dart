// Piyasa ekranının provider'ları: izleme listesi, fiyatlar, arama ve
// grafik verisi.
import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/piyasa.dart';
import '../services/favori_servisi.dart';
import '../services/portfoy_servisi.dart';
import 'portfoy_providerlari.dart';

/// Favori seçilmediyse gösterilen popüler kripto paralar.
const varsayilanSemboller = ['BTC', 'ETH', 'BNB', 'SOL', 'XRP', 'AVAX'];

/// Fiyatlar kaç saniyede bir kendiliğinden yenilensin.
const otomatikYenileme = Duration(seconds: 30);

final favoriServisiProvider = Provider<FavoriServisi?>((ref) {
  final uid = ref.watch(kullaniciProvider).value?.uid;
  if (uid == null || !PortfoyServisi.firestoreDestekleniyor) return null;
  return FavoriServisi(uid);
});

/// Kullanıcının favori sembolleri (Firestore'dan canlı).
final favorilerProvider = StreamProvider<List<String>>((ref) {
  final servis = ref.watch(favoriServisiProvider);
  if (servis == null) return Stream.value(const []);
  return servis.dinle();
});

/// Ekranda listelenen semboller: favoriler varsa onlar, yoksa popülerler.
final izlemeListesiProvider = Provider<List<String>>((ref) {
  final favoriler = ref.watch(favorilerProvider).value ?? const [];
  return favoriler.isEmpty ? varsayilanSemboller : favoriler;
});

/// Arama kutusundaki metin.
final aramaMetniProvider = NotifierProvider<AramaMetni, String>(AramaMetni.new);

class AramaMetni extends Notifier<String> {
  @override
  String build() => '';

  void degistir(String metin) => state = metin.trim().toUpperCase();
}

/// Binance'te ₺ ile işlem gören tüm semboller. Bir kez alınır ve
/// uygulama açık kaldıkça saklanır.
final tumSembollerProvider = FutureProvider<List<String>>((ref) {
  ref.keepAlive();
  return ref.watch(piyasaServisiProvider).trySemboller();
});

/// Ekranda gösterilecek semboller: arama yoksa izleme listesi,
/// arama varsa eşleşen ilk 20 sembol.
final gosterilecekSemboller = FutureProvider<List<String>>((ref) async {
  final arama = ref.watch(aramaMetniProvider);
  if (arama.isEmpty) return ref.watch(izlemeListesiProvider);
  final hepsi = await ref.watch(tumSembollerProvider.future);
  final basla = hepsi.where((s) => s.startsWith(arama));
  final icerir = hepsi.where((s) => !s.startsWith(arama) && s.contains(arama));
  return [...basla, ...icerir].take(20).toList();
});

/// Gösterilen sembollerin fiyatları. 30 saniyede bir kendini yeniler;
/// yenilenirken eski veri ekranda kalır.
final piyasaFiyatlariProvider = FutureProvider<List<PiyasaVarligi>>((
  ref,
) async {
  final zamanlayici = Timer(otomatikYenileme, ref.invalidateSelf);
  ref.onDispose(zamanlayici.cancel);

  final semboller = await ref.watch(gosterilecekSemboller.future);
  return ref.watch(piyasaServisiProvider).topluFiyat(semboller);
});

/// Detay ekranındaki grafik verisi.
final grafikProvider =
    FutureProvider.family<List<GrafikNoktasi>, (String, GrafikAraligi)>(
      (ref, istek) =>
          ref.watch(piyasaServisiProvider).grafik(istek.$1, istek.$2),
    );

/// Detay ekranındaki tek sembolün 24 saatlik özeti (30 sn'de bir yenilenir).
final tekVarlikProvider = FutureProvider.family<PiyasaVarligi?, String>((
  ref,
  sembol,
) async {
  final zamanlayici = Timer(otomatikYenileme, ref.invalidateSelf);
  ref.onDispose(zamanlayici.cancel);
  final liste = await ref.watch(piyasaServisiProvider).topluFiyat([sembol]);
  return liste.isEmpty ? null : liste.first;
});
