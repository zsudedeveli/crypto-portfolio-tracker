// Günlük verisi olan göstergeler (BIST 100, kurlar, altın) ve BIST
// hisseleri için detay ekranı. Bir yıllık veri bir kez alınır; 7G / 1A
// / 3A / 1Y seçimi telefonda süzülür, yeni istek atılmaz.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/piyasa.dart';
import '../theme/app_renkleri.dart';
import '../utils/bicim.dart';
import '../widgets/fiyat_grafigi.dart';
import '../widgets/hata_gorunumu.dart';
import '../widgets/iskelet.dart';
import '../widgets/ortak.dart';

/// Seçilen aralığa düşen noktaları döndürür (son noktaya göre geriye).
List<GrafikNoktasi> araligaGoreSuz(
  List<GrafikNoktasi> hepsi,
  GrafikAraligi aralik,
) {
  if (hepsi.isEmpty) return hepsi;
  final gun = switch (aralik) {
    GrafikAraligi.yediGun => 7,
    GrafikAraligi.birAy => 30,
    GrafikAraligi.ucAy => 91,
    GrafikAraligi.birYil => 366,
  };
  final sinir = hepsi.last.zaman.subtract(Duration(days: gun));
  return hepsi.where((n) => !n.zaman.isBefore(sinir)).toList();
}

class GecmisDetayEkrani extends ConsumerStatefulWidget {
  const GecmisDetayEkrani({
    super.key,
    required this.baslik,
    required this.kaynak,
    required this.provider,
    this.birim = '₺',
  });

  final String baslik;

  /// Ekranın altında yazan kaynak açıklaması.
  final String kaynak;

  /// Bir yıllık veriyi getiren provider.
  final FutureProvider<List<GrafikNoktasi>> provider;

  /// '₺' ya da 'puan'.
  final String birim;

  @override
  ConsumerState<GecmisDetayEkrani> createState() => _GecmisDetayEkraniState();
}

class _GecmisDetayEkraniState extends ConsumerState<GecmisDetayEkrani> {
  GrafikAraligi _aralik = GrafikAraligi.birAy;

  String _bicimle(double d) => widget.birim == '₺'
      ? tlFormat(d)
      : '${d.toStringAsFixed(2).replaceAll('.', ',')} ${widget.birim}';

  @override
  Widget build(BuildContext context) {
    final veri = ref.watch(widget.provider);

    return Scaffold(
      backgroundColor: context.renk.arkaPlan,
      appBar: AppBar(
        backgroundColor: context.renk.arkaPlan,
        foregroundColor: context.renk.baslik,
        title: Text(widget.baslik),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          veri.when(
            loading: () => const Column(
              children: [
                IskeletKutu(yukseklik: 80),
                SizedBox(height: 20),
                IskeletKutu(),
              ],
            ),
            error: (h, _) => HataGorunumu(
              hata: h,
              tekrarDene: () => ref.invalidate(widget.provider),
            ),
            data: (hepsi) {
              if (hepsi.isEmpty) {
                return const HataKutusu(mesaj: 'Bu seri için veri gelmedi.');
              }
              final secili = araligaGoreSuz(hepsi, _aralik);
              final son = hepsi.last;
              final degisim = secili.length >= 2
                  ? (secili.last.fiyat / secili.first.fiyat - 1) * 100
                  : null;
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: kartSusu(context),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _bicimle(son.fiyat),
                          style: TextStyle(
                            fontSize: 26,
                            fontWeight: FontWeight.w500,
                            color: context.renk.baslik,
                          ),
                        ),
                        Text(
                          'Son veri: ${tarihYazi(son.zaman)}',
                          style: TextStyle(
                            color: context.renk.soluk,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  Wrap(
                    spacing: 8,
                    children: [
                      for (final a in GrafikAraligi.values)
                        ChoiceChip(
                          label: Text(a.etiket),
                          selected: _aralik == a,
                          onSelected: (_) => setState(() => _aralik = a),
                          selectedColor: context.renk.vurgu,
                          backgroundColor: context.renk.kart,
                          labelStyle: TextStyle(
                            color: _aralik == a
                                ? context.renk.vurguUstuYazi
                                : context.renk.yazi,
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  FiyatGrafigi(noktalar: secili, bicim: _bicimle),
                  if (degisim != null) ...[
                    const SizedBox(height: 8),
                    Text(
                      '${_aralik.etiket} değişim: ${yuzdeFormat(degisim)}',
                      style: TextStyle(color: context.renk.soluk, fontSize: 12),
                    ),
                  ],
                ],
              );
            },
          ),
          const SizedBox(height: 8),
          Text(
            widget.kaynak,
            style: TextStyle(color: context.renk.cokSoluk, fontSize: 11),
          ),
          const TavsiyeNotu(),
        ],
      ),
    );
  }
}
