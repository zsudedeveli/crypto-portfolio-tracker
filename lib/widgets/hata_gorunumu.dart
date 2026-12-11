// Bir provider hata verdiğinde gösterilecek kutuyu seçer: internet yoksa
// "çevrimdışı", değilse genel hata.
import 'package:flutter/material.dart';

import '../services/piyasa_servisi.dart';
import '../services/portfoy_servisi.dart';
import 'ortak.dart';

class HataGorunumu extends StatelessWidget {
  const HataGorunumu({super.key, required this.hata, this.tekrarDene});

  final Object hata;
  final VoidCallback? tekrarDene;

  @override
  Widget build(BuildContext context) {
    final h = hata;
    if (h is PiyasaHatasi) {
      return HataKutusu(
        mesaj: h.mesaj,
        ikon: h.internetYok ? Icons.wifi_off : Icons.error_outline,
        tekrarDene: tekrarDene,
      );
    }
    return HataKutusu(
      mesaj: PortfoyServisi.hataMesaji(h),
      tekrarDene: tekrarDene,
    );
  }
}
