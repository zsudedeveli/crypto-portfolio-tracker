import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'hisse_servisi.dart';

class PortfolyoEkrani extends StatefulWidget {
  const PortfolyoEkrani({super.key});

  @override
  State<PortfolyoEkrani> createState() => _PortfolyoEkraniState();
}

class _PortfolyoEkraniState extends State<PortfolyoEkrani> {
  final _firestore = FirebaseFirestore.instance;
  final _auth = FirebaseAuth.instance;

  List<Map<String, dynamic>> portfoyler = [];
  bool yukleniyor = true;

  @override
  void initState() {
    super.initState();
    portfoyleriYukle();
  }

  Future<void> portfoyleriYukle() async {
    setState(() => yukleniyor = true);
    final uid = _auth.currentUser?.uid;
    if (uid == null) return;

    final snapshot = await _firestore
        .collection('portfoyler')
        .doc(uid)
        .collection('varliklar')
        .get();

    List<Map<String, dynamic>> liste = [];

    for (final doc in snapshot.docs) {
      final data = doc.data();
      final sembol = data['sembol'];
      final adet = data['adet'];
      final alisFiyati = data['alisFiyati'];

      final veri = await HisseServisi.kriptofiyatiGetir(sembol);
      final guncelFiyat = veri?['fiyat'] ?? 0.0;
      final toplamDeger = guncelFiyat * adet;
      final toplamMaliyet = alisFiyati * adet;
      final karZarar = toplamDeger - toplamMaliyet;
      final karZararYuzde = toplamMaliyet > 0
          ? (karZarar / toplamMaliyet) * 100
          : 0.0;

      liste.add({
        'id': doc.id,
        'sembol': sembol,
        'adet': adet,
        'alisFiyati': alisFiyati,
        'guncelFiyat': guncelFiyat,
        'toplamDeger': toplamDeger,
        'karZarar': karZarar,
        'karZararYuzde': karZararYuzde,
      });
    }

    setState(() {
      portfoyler = liste;
      yukleniyor = false;
    });
  }

  double get toplamDeger =>
      portfoyler.fold(0, (t, p) => t + (p['toplamDeger'] as double));
  double get toplamKarZarar =>
      portfoyler.fold(0, (t, p) => t + (p['karZarar'] as double));

  void varlikEkleDialog() {
    final sembolController = TextEditingController();
    final adetController = TextEditingController();
    final fiyatController = TextEditingController();

    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF065F46),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      isScrollControlled: true,
      builder: (context) => Padding(
        padding: EdgeInsets.only(
          left: 24,
          right: 24,
          top: 24,
          bottom: MediaQuery.of(context).viewInsets.bottom + 24,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Varlık ekle',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w500,
                color: Color(0xFFECFDF5),
              ),
            ),
            const SizedBox(height: 20),
            _dialogInput(sembolController, 'Sembol (örn: BTC, ETH, SOL)'),
            const SizedBox(height: 12),
            _dialogInput(adetController, 'Adet', sayisal: true),
            const SizedBox(height: 12),
            _dialogInput(fiyatController, 'Alış fiyatı (₺)', sayisal: true),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () async {
                  final sembol = sembolController.text.toUpperCase().trim();
                  final adet = double.tryParse(adetController.text) ?? 0;
                  final fiyat = double.tryParse(fiyatController.text) ?? 0;

                  if (sembol.isEmpty || adet <= 0 || fiyat <= 0) return;

                  final uid = _auth.currentUser?.uid;
                  if (uid == null) return;

                  await _firestore
                      .collection('portfoyler')
                      .doc(uid)
                      .collection('varliklar')
                      .add({
                        'sembol': sembol,
                        'adet': adet,
                        'alisFiyati': fiyat,
                        'eklemeTarihi': DateTime.now().toIso8601String(),
                      });

                  Navigator.pop(context);
                  portfoyleriYukle();
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFF5C518),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                child: const Text(
                  'Ekle',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                    color: Color(0xFF1A1200),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _dialogInput(
    TextEditingController controller,
    String label, {
    bool sayisal = false,
  }) {
    return TextField(
      controller: controller,
      keyboardType: sayisal ? TextInputType.number : TextInputType.text,
      style: const TextStyle(color: Color(0xFFA7F3D0)),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(color: Color(0xFF6EE7B7), fontSize: 12),
        filled: true,
        fillColor: const Color(0xFF064E3B),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 12,
          vertical: 14,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: Color(0xFF047857)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: Color(0xFF047857)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: Color(0xFFF5C518)),
        ),
      ),
    );
  }

  Future<void> varlikSil(String id) async {
    final uid = _auth.currentUser?.uid;
    if (uid == null) return;
    await _firestore
        .collection('portfoyler')
        .doc(uid)
        .collection('varliklar')
        .doc(id)
        .delete();
    portfoyleriYukle();
  }

  @override
  Widget build(BuildContext context) {
    final karZararPositif = toplamKarZarar >= 0;

    return Stack(
      children: [
        yukleniyor
            ? const Center(
                child: CircularProgressIndicator(color: Color(0xFFF5C518)),
              )
            : RefreshIndicator(
                color: const Color(0xFFF5C518),
                backgroundColor: const Color(0xFF065F46),
                onRefresh: portfoyleriYukle,
                child: SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Özet kart
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: const Color(0xFF065F46),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: const Color(0xFF047857),
                            width: 0.5,
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Toplam portföy değeri',
                              style: TextStyle(
                                fontSize: 12,
                                color: Color(0xFF6EE7B7),
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              '₺${toplamDeger.toStringAsFixed(2)}',
                              style: const TextStyle(
                                fontSize: 28,
                                fontWeight: FontWeight.w500,
                                color: Color(0xFFECFDF5),
                              ),
                            ),
                            const SizedBox(height: 8),
                            Row(
                              children: [
                                Text(
                                  '${karZararPositif ? '▲' : '▼'} ₺${toplamKarZarar.abs().toStringAsFixed(2)}',
                                  style: TextStyle(
                                    fontSize: 13,
                                    color: karZararPositif
                                        ? const Color(0xFFF5C518)
                                        : const Color(0xFFA7F3D0),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                const Text(
                                  'toplam kâr/zarar',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: Color(0xFF6EE7B7),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 20),

                      const Text(
                        'Varlıklarım',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                          color: Color(0xFFECFDF5),
                        ),
                      ),
                      const SizedBox(height: 12),

                      if (portfoyler.isEmpty)
                        Center(
                          child: Padding(
                            padding: const EdgeInsets.all(40),
                            child: Column(
                              children: const [
                                Icon(
                                  Icons.add_circle_outline,
                                  color: Color(0xFF6EE7B7),
                                  size: 48,
                                ),
                                SizedBox(height: 12),
                                Text(
                                  'Henüz varlık eklemedin',
                                  style: TextStyle(
                                    color: Color(0xFF6EE7B7),
                                    fontSize: 14,
                                  ),
                                ),
                                SizedBox(height: 6),
                                Text(
                                  'Sağ alttaki + butonuna bas',
                                  style: TextStyle(
                                    color: Color(0xFF4A7A6A),
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        )
                      else
                        ...portfoyler.map((p) {
                          final pozitif = p['karZarar'] >= 0;
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 8),
                            child: Dismissible(
                              key: Key(p['id']),
                              direction: DismissDirection.endToStart,
                              background: Container(
                                alignment: Alignment.centerRight,
                                padding: const EdgeInsets.only(right: 20),
                                decoration: BoxDecoration(
                                  color: Colors.red.shade900,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: const Icon(
                                  Icons.delete_outline,
                                  color: Colors.white,
                                ),
                              ),
                              onDismissed: (_) => varlikSil(p['id']),
                              child: Container(
                                padding: const EdgeInsets.all(14),
                                decoration: BoxDecoration(
                                  color: const Color(0xFF065F46),
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: const Color(0xFF047857),
                                    width: 0.5,
                                  ),
                                ),
                                child: Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Row(
                                      children: [
                                        Container(
                                          width: 36,
                                          height: 36,
                                          decoration: BoxDecoration(
                                            color: const Color(0xFF047857),
                                            borderRadius: BorderRadius.circular(
                                              8,
                                            ),
                                          ),
                                          child: Center(
                                            child: Text(
                                              p['sembol'].length > 3
                                                  ? p['sembol'].substring(0, 3)
                                                  : p['sembol'],
                                              style: const TextStyle(
                                                fontSize: 10,
                                                fontWeight: FontWeight.w500,
                                                color: Color(0xFFECFDF5),
                                              ),
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: 10),
                                        Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              p['sembol'],
                                              style: const TextStyle(
                                                fontSize: 13,
                                                fontWeight: FontWeight.w500,
                                                color: Color(0xFFECFDF5),
                                              ),
                                            ),
                                            Text(
                                              '${p['adet']} adet',
                                              style: const TextStyle(
                                                fontSize: 11,
                                                color: Color(0xFF6EE7B7),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                    Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.end,
                                      children: [
                                        Text(
                                          '₺${p['toplamDeger'].toStringAsFixed(2)}',
                                          style: const TextStyle(
                                            fontSize: 13,
                                            fontWeight: FontWeight.w500,
                                            color: Color(0xFFECFDF5),
                                          ),
                                        ),
                                        Text(
                                          '${pozitif ? '▲' : '▼'} %${p['karZararYuzde'].abs().toStringAsFixed(2)}',
                                          style: TextStyle(
                                            fontSize: 11,
                                            color: pozitif
                                                ? const Color(0xFFF5C518)
                                                : const Color(0xFFA7F3D0),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          );
                        }).toList(),
                    ],
                  ),
                ),
              ),

        // + butonu
        Positioned(
          right: 16,
          bottom: 16,
          child: FloatingActionButton(
            onPressed: varlikEkleDialog,
            backgroundColor: const Color(0xFFF5C518),
            child: const Icon(Icons.add, color: Color(0xFF1A1200)),
          ),
        ),
      ],
    );
  }
}
