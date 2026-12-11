// Firestore ile konuşan tek yer. Ekranlar Firestore'a doğrudan değil,
// bu sınıf üzerinden erişir; böylece veri yapısı tek bir yerde durur.
//
// Veri yapısı:
//   portfoyler/{uid}/varliklar/{id}      portföydeki varlıklar
//   portfoyler/{uid}/gunluk/{yyyy-aa-gg} günde bir portföy değeri kaydı
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

import '../models/piyasa.dart';
import '../models/varlik.dart';

class PortfoyServisi {
  PortfoyServisi(this.uid);

  /// Giriş yapmış kullanıcının kimliği.
  final String uid;

  /// cloud_firestore Windows ve Linux masaüstünde düzgün çalışmıyor;
  /// Windows'ta uygulamayı tamamen kapatabiliyor. Bu platformlarda
  /// Firestore'a hiç dokunmuyoruz, ekranda açıklama gösteriyoruz.
  static bool get firestoreDestekleniyor {
    if (kIsWeb) return true;
    return defaultTargetPlatform == TargetPlatform.android ||
        defaultTargetPlatform == TargetPlatform.iOS ||
        defaultTargetPlatform == TargetPlatform.macOS;
  }

  static const desteklenmiyorMesaji =
      'Portföy verileri bu cihazda açılamıyor, çünkü Firestore Windows\'ta '
      'çalışmıyor. Android emülatörde ya da telefonda deneyebilirsin.';

  CollectionReference<Map<String, dynamic>> get _varliklar => FirebaseFirestore
      .instance
      .collection('portfoyler')
      .doc(uid)
      .collection('varliklar');

  /// Varlık listesini canlı dinler. Bir ekranda eklenen varlık diğer
  /// ekranlarda da hemen görünür. Tarihe göre yeniden eskiye sıralı.
  Stream<List<Varlik>> varliklariDinle() {
    return _varliklar.snapshots().map((snapshot) {
      final liste = snapshot.docs
          .map((doc) => Varlik.haritadan(doc.id, doc.data()))
          .where((v) => v.sembol.isNotEmpty)
          .toList();
      liste.sort(
        (a, b) => (b.islemTarihi ?? DateTime(2000)).compareTo(
          a.islemTarihi ?? DateTime(2000),
        ),
      );
      return liste;
    });
  }

  Future<void> varlikEkle(Varlik v) => _varliklar.add({
    ...v.haritaya(),
    'eklemeTarihi': DateTime.now().toIso8601String(),
  });

  Future<void> varlikGuncelle(Varlik v) =>
      _varliklar.doc(v.id).update(v.haritaya());

  Future<void> varlikSil(String id) => _varliklar.doc(id).delete();

  CollectionReference<Map<String, dynamic>> get _gunluk => FirebaseFirestore
      .instance
      .collection('portfoyler')
      .doc(uid)
      .collection('gunluk');

  /// Bugünün portföy değerini kaydeder. Aynı gün tekrar çağrılırsa o
  /// günün kaydının üzerine yazar; yani her gün için tek nokta kalır.
  Future<void> gunlukDegerKaydet(DateTime gun, double deger, double maliyet) =>
      _gunluk.doc(gunAnahtari(gun)).set({
        'tarih': gunAnahtari(gun),
        'deger': deger,
        'maliyet': maliyet,
      });

  /// Kayıtlı günlük değerler, eskiden yeniye (grafik için).
  Stream<List<GrafikNoktasi>> degerGecmisiniDinle() => _gunluk
      .orderBy('tarih')
      .limitToLast(400)
      .snapshots()
      .map((s) => degerGecmisiniCoz(s.docs.map((d) => d.data())));

  /// Firestore hatalarını Türkçe ve anlaşılır hale getirir.
  static String hataMesaji(Object hata) {
    if (hata is FirebaseException) {
      switch (hata.code) {
        case 'permission-denied':
          return 'Bu veriye erişim izni yok. Firebase konsolunda Firestore '
              'kurallarını kontrol et.';
        case 'unavailable':
          return 'Sunucuya ulaşılamadı. İnternet bağlantını kontrol et.';
        case 'failed-precondition':
          return 'Firestore veritabanı henüz açılmamış olabilir. Firebase '
              'konsolunda Firestore Database\'i etkinleştir.';
        case 'not-found':
          return 'Kayıt bulunamadı, silinmiş olabilir.';
      }
      return 'Veritabanı hatası: ${hata.message ?? hata.code}';
    }
    return 'Bir şeyler ters gitti. Lütfen tekrar dene.';
  }
}

/// Gün belgesinin adı: "2026-12-11".
String gunAnahtari(DateTime t) =>
    '${t.year.toString().padLeft(4, '0')}-'
    '${t.month.toString().padLeft(2, '0')}-'
    '${t.day.toString().padLeft(2, '0')}';

/// Günlük kayıtları grafik noktalarına çevirir; bozuk kayıtları atlar.
List<GrafikNoktasi> degerGecmisiniCoz(Iterable<Map<String, dynamic>> kayitlar) {
  final noktalar = <GrafikNoktasi>[];
  for (final k in kayitlar) {
    final tarih = DateTime.tryParse('${k['tarih']}');
    final deger = k['deger'];
    if (tarih == null || deger is! num) continue;
    noktalar.add(GrafikNoktasi(tarih, deger.toDouble()));
  }
  noktalar.sort((a, b) => a.zaman.compareTo(b.zaman));
  return noktalar;
}
