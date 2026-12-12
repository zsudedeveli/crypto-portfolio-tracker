// Ayarlar: tema ve para birimi (telefonda saklanır) ve bildirim tercihi
// (hesapta, Firestore'da saklanır).
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/varlik.dart';
import '../services/hesap_servisi.dart';
import '../theme/app_tema.dart';
import '../utils/para_birimi.dart';
import 'portfoy_providerlari.dart';

/// Uygulama açılırken telefondan okunan tema (main.dart doldurur).
/// Böylece ilk karede bile doğru tema görünür, Zümrüt'ten geçiş olmaz.
final ilkTemaProvider = Provider<TemaSecimi?>((ref) => null);

class TemaAyari extends Notifier<TemaSecimi> {
  static const anahtar = 'tema';

  @override
  TemaSecimi build() {
    final ilk = ref.read(ilkTemaProvider);
    if (ilk != null) return ilk;
    _yukle();
    return TemaSecimi.zumrut;
  }

  Future<void> _yukle() async {
    try {
      final depo = await SharedPreferences.getInstance();
      state = TemaSecimi.adindan(depo.getString(anahtar));
    } catch (h) {
      debugPrint('Tema ayarı okunamadı: $h');
    }
  }

  Future<void> sec(TemaSecimi yeni) async {
    state = yeni;
    final depo = await SharedPreferences.getInstance();
    await depo.setString(anahtar, yeni.name);
  }

  /// main.dart'ta, uygulama açılmadan önce kayıtlı temayı okur.
  static Future<TemaSecimi> kayitliTema() async {
    try {
      final depo = await SharedPreferences.getInstance();
      return TemaSecimi.adindan(depo.getString(anahtar));
    } catch (h) {
      debugPrint('Tema ayarı okunamadı: $h');
      return TemaSecimi.zumrut;
    }
  }
}

/// Seçili tema: Zümrüt (varsayılan), Açık, Koyu ya da Sistem.
final temaProvider = NotifierProvider<TemaAyari, TemaSecimi>(TemaAyari.new);

class ParaBirimiAyari extends Notifier<ParaBirimi> {
  static const _anahtar = 'paraBirimi';

  @override
  ParaBirimi build() {
    _yukle();
    return ParaBirimi.tl;
  }

  Future<void> _yukle() async {
    try {
      final depo = await SharedPreferences.getInstance();
      state = ParaBirimi.adindan(depo.getString(_anahtar));
    } catch (h) {
      debugPrint('Para birimi ayarı okunamadı: $h');
    }
  }

  Future<void> sec(ParaBirimi yeni) async {
    state = yeni;
    final depo = await SharedPreferences.getInstance();
    await depo.setString(_anahtar, yeni.name);
  }
}

final paraBirimiProvider = NotifierProvider<ParaBirimiAyari, ParaBirimi>(
  ParaBirimiAyari.new,
);

/// TCMB dolar kuru; yalnızca dolar seçiliyse istenir.
final usdKurProvider = FutureProvider<double?>((ref) async {
  if (ref.watch(paraBirimiProvider) != ParaBirimi.usd) return null;
  return ref.watch(piyasaServisiProvider).birimFiyat(VarlikTuru.doviz, 'USD');
});

/// Ekranların kullandığı biçimlendirici: ₺ tutarı seçili para biriminde
/// yazar.
final paraBicimiProvider = Provider<ParaBicimi>((ref) {
  final birim = ref.watch(paraBirimiProvider);
  if (birim == ParaBirimi.tl) return ParaBicimi.tl;
  return ParaBicimi(birim, ref.watch(usdKurProvider).value);
});

final hesapServisiProvider = Provider<HesapServisi?>((ref) {
  final uid = ref.watch(kullaniciProvider).value?.uid;
  return uid == null ? null : HesapServisi(uid);
});

/// Kullanıcının profili (ad, soyad, bildirim tercihi).
final profilProvider = StreamProvider<Profil?>((ref) {
  final servis = ref.watch(hesapServisiProvider);
  if (servis == null) return Stream.value(null);
  return servis.profiliDinle();
});
