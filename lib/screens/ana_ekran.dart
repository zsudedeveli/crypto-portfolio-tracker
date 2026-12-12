import 'package:flutter/material.dart';

import '../theme/app_renkleri.dart';

import 'package:firebase_auth/firebase_auth.dart';

import 'analiz_ekrani.dart';
import 'ayarlar_ekrani.dart';
import 'haberler_ekrani.dart';
import 'piyasa_ekrani.dart';
import 'portfoy_ekrani.dart';

class AnaEkran extends StatefulWidget {
  const AnaEkran({super.key});

  @override
  State<AnaEkran> createState() => _AnaEkraniState();
}

class _AnaEkraniState extends State<AnaEkran> {
  int secilenIndex = 0;
  bool profilMenuAcik = false;

  void _ayarlariAc() {
    setState(() => profilMenuAcik = false);
    Navigator.of(context)
        .push(MaterialPageRoute(builder: (_) => const AyarlarEkrani()));
  }

  void cikisYap() async {
    setState(() => profilMenuAcik = false);
    await FirebaseAuth.instance.signOut();
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    final ilkHarf = user?.email?.substring(0, 1).toUpperCase() ?? 'K';

    return Scaffold(
      backgroundColor: context.renk.arkaPlan,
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
                          Text(
                            'Merhaba,',
                            style: TextStyle(
                              fontSize: 12,
                              color: context.renk.soluk,
                            ),
                          ),
                          Text(
                            user?.displayName ??
                                user?.email?.split('@')[0] ??
                                'Kullanıcı',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w500,
                              color: context.renk.baslik,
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
                            color: context.renk.vurgu,
                            borderRadius: BorderRadius.circular(19),
                          ),
                          child: Center(
                            child: Text(
                              ilkHarf,
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w500,
                                color: context.renk.vurguUstuYazi,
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
                      const PiyasaEkrani(),
                      const PortfolyoEkrani(),
                      const AnalizEkrani(),
                      const HaberlerEkrani(),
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
                      color: context.renk.kart,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: context.renk.cerceve,
                        width: 0.5,
                      ),
                    ),
                    child: Column(
                      children: [
                        _profilMenuItem(
                          icon: Icons.person_outline,
                          metin: 'Profilim',
                          renk: context.renk.baslik,
                          onTap: _ayarlariAc,
                        ),
                        _profilMenuItem(
                          icon: Icons.settings_outlined,
                          metin: 'Ayarlar',
                          renk: context.renk.baslik,
                          onTap: _ayarlariAc,
                        ),
                        Divider(
                          color: context.renk.cerceve,
                          thickness: 0.5,
                          height: 1,
                        ),
                        _profilMenuItem(
                          icon: Icons.logout,
                          metin: 'Çıkış yap',
                          renk: context.renk.vurgu,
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
          color: context.renk.kart,
          border: Border(
            top: BorderSide(color: context.renk.cerceve, width: 0.5),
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
            color: aktif ? context.renk.vurgu : context.renk.soluk,
            size: 22,
          ),
          const SizedBox(height: 4),
          Text(
            metin,
            style: TextStyle(
              fontSize: 10,
              color: aktif ? context.renk.vurgu : context.renk.soluk,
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
