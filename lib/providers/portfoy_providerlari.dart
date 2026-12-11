// Riverpod "provider"ları: ekranların ihtiyaç duyduğu veriyi hazırlayan
// küçük kutular. Ekran bir provider'ı "izler" (ref.watch); veri
// değişince ekran kendiliğinden yenilenir. setState ile elle yükleme
// yapmaya ve "ekran kapandıktan sonra setState" hatalarına gerek kalmaz.
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/varlik.dart';
import '../services/auth_servisi.dart';
import '../services/piyasa_servisi.dart';
import '../services/portfoy_servisi.dart';
import '../utils/portfoy_hesaplama.dart';

/// Giriş yapmış kullanıcı (çıkış yapılınca null). userChanges, e-posta
/// doğrulandıktan sonra yapılan reload'u da haber verir.
final kullaniciProvider = StreamProvider<User?>(
  (ref) => FirebaseAuth.instance.userChanges(),
);

final authServisiProvider = Provider<AuthServisi>((ref) => AuthServisi());

final piyasaServisiProvider = Provider<PiyasaServisi>((ref) => PiyasaServisi());

/// Giriş yapan kullanıcının portföy servisi. Oturum yoksa ya da
/// platform Firestore'u desteklemiyorsa null.
final portfoyServisiProvider = Provider<PortfoyServisi?>((ref) {
  final uid = ref.watch(kullaniciProvider).value?.uid;
  if (uid == null || !PortfoyServisi.firestoreDestekleniyor) return null;
  return PortfoyServisi(uid);
});

/// Portföydeki varlıklar, Firestore'dan canlı.
final varliklarProvider = StreamProvider<List<Varlik>>((ref) {
  final servis = ref.watch(portfoyServisiProvider);
  if (servis == null) return Stream.value(const []);
  return servis.varliklariDinle();
});

/// Varlıkların güncel fiyatları. Anahtar: "kripto:BTC".
/// Aynı sembol bir kez sorulur; istekler aynı anda (paralel) gider.
final fiyatlarProvider = FutureProvider<Map<String, double?>>((ref) async {
  final varliklar = await ref.watch(varliklarProvider.future);
  final piyasa = ref.watch(piyasaServisiProvider);

  final benzersiz = {for (final v in varliklar) v.fiyatAnahtari: v};
  final sonuclar = await Future.wait(
    benzersiz.values.map((v) => piyasa.birimFiyat(v.tur, v.sembol)),
  );
  return Map.fromIterables(benzersiz.keys, sonuclar);
});

/// Portföy özeti: varlıklar + fiyatlar birleşmiş hali.
final portfoyOzetiProvider = FutureProvider<PortfoyOzeti>((ref) async {
  final varliklar = await ref.watch(varliklarProvider.future);
  final fiyatlar = await ref.watch(fiyatlarProvider.future);
  return PortfoyOzeti.olustur(varliklar, fiyatlar);
});
