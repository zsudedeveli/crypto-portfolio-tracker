// Bir kripto paranın detayı: anlık fiyat, 24 saatlik özet ve
// 7G / 1A / 3A / 1Y geçmiş fiyat grafiği.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/piyasa.dart';
import '../providers/piyasa_providerlari.dart';
import '../theme/app_renkleri.dart';
import '../utils/bicim.dart';
import '../widgets/favori_dugmesi.dart';
import '../widgets/fiyat_grafigi.dart';
import '../widgets/hata_gorunumu.dart';
import '../widgets/iskelet.dart';
import '../widgets/ortak.dart';

class VarlikDetayEkrani extends ConsumerStatefulWidget {
  const VarlikDetayEkrani({super.key, required this.sembol});

  final String sembol;

  @override
  ConsumerState<VarlikDetayEkrani> createState() => _VarlikDetayEkraniState();
}

class _VarlikDetayEkraniState extends ConsumerState<VarlikDetayEkrani> {
  GrafikAraligi _aralik = GrafikAraligi.yediGun;

  @override
  Widget build(BuildContext context) {
    final s = widget.sembol;
    final ozet = ref.watch(tekVarlikProvider(s));
    final grafik = ref.watch(grafikProvider((s, _aralik)));

    Future<void> yenile() async {
      ref.invalidate(tekVarlikProvider(s));
      ref.invalidate(grafikProvider((s, _aralik)));
      try {
        await ref.read(grafikProvider((s, _aralik)).future);
      } catch (_) {}
    }

    return Scaffold(
      backgroundColor: context.renk.arkaPlan,
      appBar: AppBar(
        backgroundColor: context.renk.arkaPlan,
        foregroundColor: context.renk.baslik,
        title: Text('$s / TRY'),
        actions: [FavoriDugmesi(sembol: s)],
      ),
      body: RefreshIndicator(
        color: context.renk.vurgu,
        backgroundColor: context.renk.kart,
        onRefresh: yenile,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(20),
          children: [
            ozet.when(
              loading: () => const IskeletKutu(yukseklik: 90),
              error: (h, _) => HataGorunumu(
                hata: h,
                tekrarDene: () => ref.invalidate(tekVarlikProvider(s)),
              ),
              data: (v) => v == null
                  ? const HataKutusu(mesaj: 'Bu sembol için ₺ fiyatı yok.')
                  : _OzetBlok(v: v),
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
            grafik.when(
              loading: () => const IskeletKutu(),
              error: (h, _) => HataGorunumu(
                hata: h,
                tekrarDene: () => ref.invalidate(grafikProvider((s, _aralik))),
              ),
              data: (noktalar) => Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  FiyatGrafigi(noktalar: noktalar),
                  if (noktalar.length >= 2) ...[
                    const SizedBox(height: 8),
                    Text(
                      '${_aralik.etiket} değişim: ${yuzdeFormat((noktalar.last.fiyat / noktalar.first.fiyat - 1) * 100)}',
                      style: TextStyle(color: context.renk.soluk, fontSize: 12),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Kaynak: Binance herkese açık piyasa verisi. Fiyatlar 30 '
              'saniyede bir yenilenir ve gecikmeli olabilir.',
              style: TextStyle(color: context.renk.cokSoluk, fontSize: 11),
            ),
            const TavsiyeNotu(),
          ],
        ),
      ),
    );
  }
}

class _OzetBlok extends StatelessWidget {
  const _OzetBlok({required this.v});

  final PiyasaVarligi v;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: kartSusu(context),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            tlFormat(v.fiyat),
            style: TextStyle(
              fontSize: 26,
              fontWeight: FontWeight.w500,
              color: context.renk.baslik,
            ),
          ),
          Text(
            '24 saat: ${yuzdeFormat(v.yuzde24s)}',
            style: TextStyle(
              color: v.yuzde24s >= 0 ? context.renk.kar : context.renk.zarar,
              fontSize: 13,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            '24 saatin en yükseği ${tlFormat(v.yuksek24s)} · '
            'en düşüğü ${tlFormat(v.dusuk24s)}',
            style: TextStyle(color: context.renk.soluk, fontSize: 12),
          ),
        ],
      ),
    );
  }
}
