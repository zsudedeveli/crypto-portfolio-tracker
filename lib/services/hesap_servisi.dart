// Kullanıcının hesap verileri: profil (users/{uid}), bildirim tercihi
// ve hesap silinirken bütün verilerin temizlenmesi.
import 'package:cloud_firestore/cloud_firestore.dart';

/// users/{uid} belgesinin ekranda kullanılan kısmı.
class Profil {
  const Profil({this.ad = '', this.soyad = '', this.bildirimler = false});

  factory Profil.haritadan(Map<String, dynamic>? veri) => Profil(
    ad: veri?['ad'] is String ? veri!['ad'] as String : '',
    soyad: veri?['soyad'] is String ? veri!['soyad'] as String : '',
    bildirimler: veri?['bildirimler'] == true,
  );

  final String ad;
  final String soyad;

  /// Kullanıcı bildirim almak istiyor mu? (Uygulama henüz bildirim
  /// göndermiyor; tercih, bildirimler eklendiğinde kullanılacak.)
  final bool bildirimler;

  String get adSoyad => '$ad $soyad'.trim();
}

class HesapServisi {
  HesapServisi(this.uid, {FirebaseFirestore? db})
    : _db = db ?? FirebaseFirestore.instance;

  final String uid;
  final FirebaseFirestore _db;

  DocumentReference<Map<String, dynamic>> get _profil =>
      _db.collection('users').doc(uid);

  Stream<Profil> profiliDinle() =>
      _profil.snapshots().map((d) => Profil.haritadan(d.data()));

  Future<void> bildirimTercihiKaydet(bool acik) =>
      _profil.set({'bildirimler': acik}, SetOptions(merge: true));

  /// Kullanıcının Firestore'daki bütün verilerini siler: portföy
  /// varlıkları, günlük değer kayıtları ve profil. Firestore'da bir
  /// belgeyi silmek alt koleksiyonlarını silmediği için her biri tek tek
  /// silinir.
  Future<void> verileriSil() async {
    final portfoy = _db.collection('portfoyler').doc(uid);
    for (final ad in ['varliklar', 'gunluk']) {
      await _koleksiyonuSil(portfoy.collection(ad));
    }
    await portfoy.delete();
    await _profil.delete();
  }

  /// Bir koleksiyonu 400'erli gruplar halinde siler (tek seferde en
  /// fazla 500 işlem yapılabiliyor).
  Future<void> _koleksiyonuSil(
    CollectionReference<Map<String, dynamic>> k,
  ) async {
    while (true) {
      final parca = await k.limit(400).get();
      if (parca.docs.isEmpty) return;
      final toplu = _db.batch();
      for (final d in parca.docs) {
        toplu.delete(d.reference);
      }
      await toplu.commit();
    }
  }
}
