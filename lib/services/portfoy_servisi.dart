// Firestore ile konuşan tek yer. Ekranlar Firestore'a doğrudan değil,
// bu sınıf üzerinden erişir; böylece veri yapısı tek bir yerde durur.
//
// Veri yapısı: portfoyler/{uid}/varliklar/{id}
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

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
