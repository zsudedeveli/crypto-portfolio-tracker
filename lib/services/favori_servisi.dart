// Favori kripto paralar Firestore'da users/{uid} belgesindeki
// "favoriler" listesinde tutulur (ör. ["BTC", "ETH"]).
import 'package:cloud_firestore/cloud_firestore.dart';

class FavoriServisi {
  FavoriServisi(this.uid);

  final String uid;

  DocumentReference<Map<String, dynamic>> get _belge =>
      FirebaseFirestore.instance.collection('users').doc(uid);

  /// Favori listesini canlı dinler. Belge ya da alan yoksa boş liste.
  Stream<List<String>> dinle() => _belge.snapshots().map((doc) {
    final liste = doc.data()?['favoriler'];
    if (liste is! List) return const <String>[];
    return liste.whereType<String>().toList();
  });

  Future<void> ekle(String sembol) => _belge.set({
    'favoriler': FieldValue.arrayUnion([sembol]),
  }, SetOptions(merge: true));

  Future<void> cikar(String sembol) => _belge.set({
    'favoriler': FieldValue.arrayRemove([sembol]),
  }, SetOptions(merge: true));
}
