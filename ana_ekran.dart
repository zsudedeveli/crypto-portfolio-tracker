import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'hisse_servisi.dart';
import 'portfolyo_ekrani.dart';

class AnaEkran extends StatefulWidget {
  const AnaEkran({super.key});

  @override
  State<AnaEkran> createState() => _AnaEkraniState();
}

class _AnaEkraniState extends State<AnaEkran> {
  int secilenIndex = 0;
  bool profilMenuAcik = false;

  void cikisYap() async {
    setState(() => profilMenuAcik = false);
    await FirebaseAuth.instance.signOut();
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    final ilkHarf = user?.email?.substring(0, 1).toUpperCase() ?? 'K';

    return Scaffold(
      backgroundColor: const Color(0xFF064E3B),
      body: SafeArea(
        child: Stack(
          children: [
            Column(
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 16,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Merhaba,',
                            style: TextStyle(
                              fontSize: 12,
                              color: Color(0xFF6EE7B7),
                            ),
                          ),
                          Text(
                            user?.displayName ??
                                user?.email?.split('@')[0] ??
                                'Kullanıcı',
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w500,
                              color: Color(0xFFECFDF5),
                            ),
                          ),
                        ],
                      ),
                      GestureDetector(
                        onTap: () =>
                            setState(() => profilMenuAcik = !profilMenuAcik),
                        child: Container(
                          width: 38,
                          height: 38,
                          decoration: BoxDecoration(
                            color: const Color(0xFFF5C518),
                            borderRadius: BorderRadius.circular(19),
                          ),
                          child: Center(
                            child: Text(
                              ilkHarf,
                              style: const TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w500,
                                color: Color(0xFF1A1200),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: IndexedStack(
                    index: secilenIndex,
                    children: [
                      const AnaSayfaIcerik(),
                      PortfolyoEkrani(),
                      const Center(
                        child: Text(
                          'Analiz',
                          style: TextStyle(color: Colors.white),
                        ),
                      ),
                      const Center(
                        child: Text(
                          'Haberler',
                          style: TextStyle(color: Colors.white),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),

            if (profilMenuAcik)
              Positioned.fill(
                child: GestureDetector(
                  onTap: () => setState(() => profilMenuAcik = false),
                  child: Container(color: Colors.transparent),
                ),
              ),

            if (profilMenuAcik)
              Positioned(
                top: 60,
                right: 20,
                child: Material(
                  color: Colors.transparent,
                  child: Container(
                    width: 170,
                    decoration: BoxDecoration(
                      color: const Color(0xFF065F46),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: const Color(0xFF047857),
                        width: 0.5,
                      ),
                    ),
                    child: Column(
                      children: [
                        _profilMenuItem(
                          icon: Icons.person_outline,
                          metin: 'Profilim',
                          renk: const Color(0xFFECFDF5),
                          onTap: () => setState(() => profilMenuAcik = false),
                        ),
                        _profilMenuItem(
                          icon: Icons.settings_outlined,
                          metin: 'Ayarlar',
                          renk: const Color(0xFFECFDF5),
                          onTap: () => setState(() => profilMenuAcik = false),
                        ),
                        const Divider(
                          color: Color(0xFF047857),
                          thickness: 0.5,
                          height: 1,
                        ),
                        _profilMenuItem(
                          icon: Icons.logout,
                          metin: 'Çıkış yap',
                          renk: const Color(0xFFF5C518),
                          onTap: cikisYap,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),

      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: const Color(0xFF065F46),
          border: const Border(
            top: BorderSide(color: Color(0xFF047857), width: 0.5),
          ),
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(20),
            topRight: Radius.circular(20),
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 10),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _altMenuItem(0, Icons.home_outlined, 'Ana sayfa'),
              _altMenuItem(1, Icons.pie_chart_outline, 'Portföy'),
              _altMenuItem(2, Icons.show_chart, 'Analiz'),
              _altMenuItem(3, Icons.article_outlined, 'Haberler'),
            ],
          ),
        ),
      ),
    );
  }

  Widget _altMenuItem(int index, IconData ikon, String metin) {
    final aktif = secilenIndex == index;
    return GestureDetector(
      onTap: () => setState(() => secilenIndex = index),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            ikon,
            color: aktif ? const Color(0xFFF5C518) : const Color(0xFF6EE7B7),
            size: 22,
          ),
          const SizedBox(height: 4),
          Text(
            metin,
            style: TextStyle(
              fontSize: 10,
              color: aktif ? const Color(0xFFF5C518) : const Color(0xFF6EE7B7),
            ),
          ),
        ],
      ),
    );
  }

  Widget _profilMenuItem({
    required IconData icon,
    required String metin,
    required Color renk,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        child: Row(
          children: [
            Icon(icon, color: renk, size: 18),
            const SizedBox(width: 10),
            Text(metin, style: TextStyle(fontSize: 13, color: renk)),
          ],
        ),
      ),
    );
  }
}

class AnaSayfaIcerik extends StatefulWidget {
  const AnaSayfaIcerik({super.key});

  @override
  State<AnaSayfaIcerik> createState() => _AnaSayfaIcerikState();
}

class _AnaSayfaIcerikState extends State<AnaSayfaIcerik> {
  Map<String, Map<String, dynamic>> fiyatlar = {};
  bool yukleniyor = true;

  final List<Map<String, String>> hisseler = [
    {
      'sembol': 'BTC',
      'kisaAd': 'BTC',
      'uzunAd': 'Bitcoin',
      'altBaslik': 'BTC/TRY',
      'tur': 'kripto',
    },
    {
      'sembol': 'ETH',
      'kisaAd': 'ETH',
      'uzunAd': 'Ethereum',
      'altBaslik': 'ETH/TRY',
      'tur': 'kripto',
    },
    {
      'sembol': 'BNB',
      'kisaAd': 'BNB',
      'uzunAd': 'BNB',
      'altBaslik': 'BNB/TRY',
      'tur': 'kripto',
    },
    {
      'sembol': 'SOL',
      'kisaAd': 'SOL',
      'uzunAd': 'Solana',
      'altBaslik': 'SOL/TRY',
      'tur': 'kripto',
    },
  ];

  @override
  void initState() {
    super.initState();
    fiyatlariYukle();
  }

  Future<void> fiyatlariYukle() async {
    setState(() => yukleniyor = true);
    for (final hisse in hisseler) {
      final veri = await HisseServisi.kriptofiyatiGetir(hisse['sembol']!);
      if (veri != null) {
        setState(() => fiyatlar[hisse['sembol']!] = veri);
      }
    }
    setState(() => yukleniyor = false);
  }

  String _fiyatFormat(dynamic fiyat) {
    if (fiyat == null) return '—';
    if (fiyat >= 1000) return '₺${fiyat.toStringAsFixed(0)}';
    return '₺${fiyat.toStringAsFixed(2)}';
  }

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      color: const Color(0xFFF5C518),
      backgroundColor: const Color(0xFF065F46),
      onRefresh: fiyatlariYukle,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: const Color(0xFF065F46),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: const Color(0xFF047857), width: 0.5),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: const [
                  Text(
                    'Toplam portföy değeri',
                    style: TextStyle(fontSize: 12, color: Color(0xFF6EE7B7)),
                  ),
                  SizedBox(height: 6),
                  Text(
                    '₺0',
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.w500,
                      color: Color(0xFFECFDF5),
                    ),
                  ),
                  SizedBox(height: 6),
                  Text(
                    'Portföy eklemek için + kullan',
                    style: TextStyle(fontSize: 12, color: Color(0xFF6EE7B7)),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Piyasa',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: Color(0xFFECFDF5),
                  ),
                ),
                GestureDetector(
                  onTap: fiyatlariYukle,
                  child: const Text(
                    'Yenile',
                    style: TextStyle(fontSize: 12, color: Color(0xFFF5C518)),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            if (yukleniyor)
              const Center(
                child: Padding(
                  padding: EdgeInsets.all(40),
                  child: CircularProgressIndicator(color: Color(0xFFF5C518)),
                ),
              )
            else
              ...hisseler.map((hisse) {
                final veri = fiyatlar[hisse['sembol']!];
                final fiyat = _fiyatFormat(veri?['fiyat']);
                final yuzde = veri?['yuzde'] ?? 0.0;
                final yukselis = yuzde >= 0;
                final degisimYazi =
                    '${yukselis ? '▲' : '▼'} %${yuzde.abs().toStringAsFixed(2)}';

                return Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: _hisseKart(
                    hisse['kisaAd']!,
                    hisse['uzunAd']!,
                    hisse['altBaslik']!,
                    fiyat,
                    degisimYazi,
                    yukselis,
                  ),
                );
              }).toList(),

            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _hisseKart(
    String kisaAd,
    String uzunAd,
    String altBaslik,
    String fiyat,
    String degisim,
    bool yukselis,
  ) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: const Color(0xFF065F46),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFF047857), width: 0.5),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: const Color(0xFF047857),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Center(
                  child: Text(
                    kisaAd,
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
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    uzunAd,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                      color: Color(0xFFECFDF5),
                    ),
                  ),
                  Text(
                    altBaslik,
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
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                fiyat,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  color: Color(0xFFECFDF5),
                ),
              ),
              Text(
                degisim,
                style: TextStyle(
                  fontSize: 11,
                  color: yukselis
                      ? const Color(0xFFF5C518)
                      : const Color(0xFFA7F3D0),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
