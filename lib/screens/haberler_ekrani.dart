// Haberler sekmesi: TCMB'nin basın duyuruları ve PPK (faiz) kararları.
//
// Başlıklar TCMB'nin RSS akışından gelir; bir duyuruya dokununca TCMB
// sitesindeki asıl metin tarayıcıda açılır. Uygulama duyuruları
// yorumlamaz, özetlemez ve yorum eklemez.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

import '../models/duyuru.dart';
import '../providers/haber_providerlari.dart';
import '../services/haber_servisi.dart';
import '../theme/app_renkleri.dart';
import '../utils/bicim.dart';
import '../widgets/hata_gorunumu.dart';
import '../widgets/iskelet.dart';
import '../widgets/ortak.dart';

class HaberlerEkrani extends ConsumerStatefulWidget {
  const HaberlerEkrani({super.key});

  @override
  ConsumerState<HaberlerEkrani> createState() => _HaberlerEkraniState();
}

class _HaberlerEkraniState extends ConsumerState<HaberlerEkrani> {
  /// null: hepsi
  DuyuruKategorisi? _filtre;

  Future<void> _yenile() async {
    ref.invalidate(duyurularProvider);
    try {
      await ref.read(duyurularProvider.future);
    } catch (_) {
      // Hata zaten ekranda gösteriliyor.
    }
  }

  @override
  Widget build(BuildContext context) {
    final duyurular = ref.watch(duyurularProvider);

    return RefreshIndicator(
      color: context.renk.vurgu,
      backgroundColor: context.renk.kart,
      onRefresh: _yenile,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
        children: [
          Wrap(
            spacing: 8,
            children: [
              _cip('Tümü', null),
              for (final k in DuyuruKategorisi.values) _cip(k.etiket, k),
            ],
          ),
          const SizedBox(height: 12),
          ...duyurular.when(
            loading: () => const [IskeletListe(satirSayisi: 5)],
            error: (h, _) => [HataGorunumu(hata: h, tekrarDene: _yenile)],
            data: (liste) {
              final gosterilen = _filtre == null
                  ? liste
                  : liste.where((d) => d.kategori == _filtre).toList();
              if (gosterilen.isEmpty) {
                return const [
                  HataKutusu(
                    mesaj: 'Şu an gösterilecek duyuru yok.',
                    ikon: Icons.article_outlined,
                  ),
                ];
              }
              return [for (final d in gosterilen) _DuyuruKarti(d)];
            },
          ),
          Padding(
            padding: EdgeInsets.symmetric(vertical: 8),
            child: Text(
              'Kaynak: Türkiye Cumhuriyet Merkez Bankası (tcmb.gov.tr). '
              'Duyuru metinleri TCMB\'ye aittir ve TCMB sitesinde açılır.',
              style: TextStyle(fontSize: 11, color: context.renk.cokSoluk),
            ),
          ),
          const TavsiyeNotu(),
        ],
      ),
    );
  }

  Widget _cip(String etiket, DuyuruKategorisi? k) {
    final secili = _filtre == k;
    return ChoiceChip(
      label: Text(etiket),
      selected: secili,
      onSelected: (_) => setState(() => _filtre = k),
      selectedColor: context.renk.vurgu,
      backgroundColor: context.renk.kart,
      side: BorderSide(color: context.renk.cerceve, width: 0.5),
      labelStyle: TextStyle(
        fontSize: 12,
        color: secili ? context.renk.vurguUstuYazi : context.renk.soluk,
      ),
      showCheckmark: false,
    );
  }
}

class _DuyuruKarti extends StatelessWidget {
  const _DuyuruKarti(this.d);

  final Duyuru d;

  Future<void> _ac(BuildContext context) async {
    // Akışa başka bir site karışmışsa açma (bkz. guvenliTcmbBaglantisi).
    var acildi = false;
    if (guvenliTcmbBaglantisi(d.baglanti)) {
      try {
        acildi = await launchUrl(
          d.baglanti,
          mode: LaunchMode.externalApplication,
        );
      } catch (_) {
        acildi = false;
      }
    }
    if (!acildi && context.mounted) {
      mesajGoster(context, 'Duyuru açılamadı. Tarayıcın var mı kontrol et.');
    }
  }

  @override
  Widget build(BuildContext context) {
    final tarih = d.tarih;
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      child: Material(
        color: context.renk.kart,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(color: context.renk.cerceve, width: 0.5),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => _ac(context),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  d.baslik,
                  style: TextStyle(
                    fontSize: 14,
                    color: context.renk.baslik,
                    height: 1.3,
                  ),
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    Text(
                      d.kategori.etiket,
                      style: TextStyle(fontSize: 11, color: context.renk.vurgu),
                    ),
                    if (tarih != null)
                      Text(
                        '  ·  ${tarihYazi(tarih)}',
                        style: TextStyle(
                          fontSize: 11,
                          color: context.renk.soluk,
                        ),
                      ),
                    const Spacer(),
                    Icon(
                      Icons.open_in_new,
                      size: 14,
                      color: context.renk.soluk,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
