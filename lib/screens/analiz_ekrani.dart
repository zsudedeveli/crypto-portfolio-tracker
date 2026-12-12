// Analiz sekmesi: portföyün dağılımı, en çok kazandıran ve kaybettiren
// varlıklar, zaman içinde portföy değeri ve enflasyona göre reel getiri.
//
// Burada yalnızca geçmiş ve bugünkü veriler gösterilir. Tahmin, sinyal
// ya da al/sat önerisi yoktur.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/piyasa.dart';
import '../providers/analiz_providerlari.dart';
import '../providers/ayarlar_providerlari.dart';
import '../providers/portfoy_providerlari.dart';
import '../services/piyasa_servisi.dart';
import '../services/portfoy_servisi.dart';
import '../theme/app_renkleri.dart';
import '../utils/bicim.dart';
import '../utils/para_birimi.dart';
import '../utils/portfoy_hesaplama.dart';
import '../utils/reel_getiri.dart';
import '../widgets/dagilim_grafigi.dart';
import '../widgets/fiyat_grafigi.dart';
import '../widgets/iskelet.dart';
import '../widgets/ortak.dart';
import 'gecmis_detay_ekrani.dart';

class AnalizEkrani extends ConsumerStatefulWidget {
  const AnalizEkrani({super.key});

  @override
  ConsumerState<AnalizEkrani> createState() => _AnalizEkraniState();
}

class _AnalizEkraniState extends ConsumerState<AnalizEkrani> {
  /// Dağılım: varlığa göre mi, türe göre mi?
  bool _tureGore = false;
  GrafikAraligi _aralik = GrafikAraligi.birAy;

  Future<void> _yenile() async {
    ref.invalidate(fiyatlarProvider);
    ref.invalidate(tufeProvider);
    try {
      await ref.read(portfoyOzetiProvider.future);
    } catch (_) {
      // Hata zaten ekranda gösteriliyor.
    }
  }

  @override
  Widget build(BuildContext context) {
    // Bugünün portföy değerini kaydeden provider'ı çalışır tut.
    ref.watch(gunlukKayitProvider);
    final ozet = ref.watch(portfoyOzetiProvider);
    final desteklenir = PortfoyServisi.firestoreDestekleniyor;

    return RefreshIndicator(
      color: context.renk.vurgu,
      backgroundColor: context.renk.kart,
      onRefresh: _yenile,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
        children: [
          if (!desteklenir)
            const HataKutusu(mesaj: PortfoyServisi.desteklenmiyorMesaji)
          else
            ...ozet.when(
              loading: () => const [IskeletKutu(), SizedBox(height: 12)],
              error: (hata, _) => [
                HataKutusu(
                  mesaj: PortfoyServisi.hataMesaji(hata),
                  tekrarDene: () => ref.invalidate(varliklarProvider),
                ),
              ],
              data: (o) => o.varliklar.isEmpty
                  ? const [
                      HataKutusu(
                        mesaj:
                            'Analiz için önce Portföy sekmesinden varlık ekle.',
                        ikon: Icons.pie_chart_outline,
                      ),
                    ]
                  : _icerik(o),
            ),
          const SizedBox(height: 12),
          const TavsiyeNotu(),
        ],
      ),
    );
  }

  List<Widget> _icerik(PortfoyOzeti ozet) {
    final dagilim = _tureGore
        ? [for (final e in ozet.turDagilimi()) MapEntry(e.key.etiket, e.value)]
        : ozet.dagilim();
    return [
      _Bolum(
        baslik: 'Dağılım',
        sag: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            _Cip('Varlık', !_tureGore, () => setState(() => _tureGore = false)),
            const SizedBox(width: 6),
            _Cip('Tür', _tureGore, () => setState(() => _tureGore = true)),
          ],
        ),
        child: DagilimGrafigi(kalemler: dagilim),
      ),
      _Bolum(
        baslik: 'Getiri sıralaması',
        child: _Siralama(ozet: ozet),
      ),
      _Bolum(
        baslik: 'Portföy değeri',
        sag: Wrap(
          spacing: 4,
          children: [
            for (final a in GrafikAraligi.values)
              _Cip(a.etiket, a == _aralik, () => setState(() => _aralik = a)),
          ],
        ),
        child: _DegerGecmisi(aralik: _aralik),
      ),
      const _Bolum(baslik: 'Reel getiri (enflasyona göre)', child: _Reel()),
      if (ozet.eksikFiyatVar)
        Padding(
          padding: EdgeInsets.only(bottom: 8),
          child: Text(
            'Bazı varlıkların güncel fiyatı alınamadı; onlar maliyetiyle '
            'hesaba katıldı.',
            style: TextStyle(fontSize: 11, color: context.renk.soluk),
          ),
        ),
    ];
  }
}

/// Başlıklı kart.
class _Bolum extends StatelessWidget {
  const _Bolum({required this.baslik, required this.child, this.sag});

  final String baslik;
  final Widget child;
  final Widget? sag;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: kartSusu(context, yaricap: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  baslik,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: context.renk.baslik,
                  ),
                ),
              ),
              ?sag,
            ],
          ),
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }
}

class _Cip extends StatelessWidget {
  const _Cip(this.metin, this.secili, this.onTap);

  final String metin;
  final bool secili;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: secili ? context.renk.vurgu : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: secili ? context.renk.vurgu : context.renk.cerceve,
          ),
        ),
        child: Text(
          metin,
          style: TextStyle(
            fontSize: 11,
            color: secili ? context.renk.vurguUstuYazi : context.renk.soluk,
          ),
        ),
      ),
    );
  }
}

/// En çok kazandıran ve en çok kaybettiren varlıklar (geçmiş performans).
class _Siralama extends ConsumerWidget {
  const _Siralama({required this.ozet});

  final PortfoyOzeti ozet;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final para = ref.watch(paraBicimiProvider);
    final sirali = ozet.getiriSirali();
    if (sirali.isEmpty) {
      return Text(
        'Güncel fiyat alınamadığı için sıralama yapılamadı.',
        style: TextStyle(fontSize: 12, color: context.renk.soluk),
      );
    }
    return Column(
      children: [
        _satir(context, 'En çok kazandıran', sirali.first, para),
        if (sirali.length > 1)
          _satir(context, 'En çok kaybettiren', sirali.last, para),
      ],
    );
  }

  Widget _satir(
    BuildContext context,
    String etiket,
    VarlikDurumu d,
    ParaBicimi para,
  ) {
    final renk = d.karZarar >= 0 ? context.renk.kar : context.renk.zarar;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  etiket,
                  style: TextStyle(fontSize: 11, color: context.renk.soluk),
                ),
                Text(
                  d.varlik.sembol,
                  style: TextStyle(fontSize: 14, color: context.renk.baslik),
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                yuzdeFormat(d.karZararYuzde),
                style: TextStyle(fontSize: 13, color: renk),
              ),
              Text(
                para(d.karZarar),
                style: TextStyle(fontSize: 11, color: context.renk.soluk),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Zaman içinde portföy değeri. Noktalar, uygulamanın her gün kaydettiği
/// değerlerden oluşur; bu yüzden ilk günlerde grafik kısa olur.
class _DegerGecmisi extends ConsumerWidget {
  const _DegerGecmisi({required this.aralik});

  final GrafikAraligi aralik;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final gecmis = ref.watch(degerGecmisiProvider);
    return gecmis.when(
      loading: () => const IskeletKutu(yukseklik: 160),
      error: (h, _) => Text(
        PortfoyServisi.hataMesaji(h),
        style: TextStyle(fontSize: 12, color: context.renk.soluk),
      ),
      data: (hepsi) {
        final noktalar = araligaGoreSuz(hepsi, aralik);
        if (noktalar.length < 2) {
          return Text(
            'Grafik, uygulamayı açtığın günlerde kaydedilen değerlerden '
            'oluşur. Birkaç gün sonra burada çizgi görünecek.',
            style: TextStyle(fontSize: 12, color: context.renk.soluk),
          );
        }
        final degisim = (noktalar.last.fiyat / noktalar.first.fiyat - 1) * 100;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              height: 160,
              child: FiyatGrafigi(
                noktalar: noktalar,
                bicim: ref.watch(paraBicimiProvider).call,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Bu aralıkta değer değişimi: ${yuzdeFormat(degisim)}. '
              'Yeni alımlar da değeri artırır.',
              style: TextStyle(fontSize: 11, color: context.renk.soluk),
            ),
          ],
        );
      },
    );
  }
}

/// Reel getiri kartı: nominal getiri, aynı dönemdeki enflasyon ve
/// enflasyondan arındırılmış getiri.
class _Reel extends ConsumerWidget {
  const _Reel();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final reel = ref.watch(reelGetiriProvider);
    return reel.when(
      loading: () => const IskeletKutu(yukseklik: 80),
      error: (h, _) => Text(
        h is PiyasaHatasi
            ? 'TÜFE verisi alınamadı: ${h.mesaj}'
            : 'Reel getiri hesaplanamadı.',
        style: TextStyle(fontSize: 12, color: context.renk.soluk),
      ),
      data: (r) {
        if (r.bos) {
          return Text(
            'Hesaplamak için alış tarihi ve güncel fiyatı olan bir varlık '
            'gerekiyor.',
            style: TextStyle(fontSize: 12, color: context.renk.soluk),
          );
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                _Sayi('Nominal', r.nominalYuzde),
                _Sayi('Enflasyon', r.enflasyonYuzde, renkli: false),
                _Sayi('Reel', r.reelYuzde),
              ],
            ),
            const SizedBox(height: 10),
            for (final v in r.varliklar) _VarlikReelSatiri(v),
            const SizedBox(height: 8),
            Text(
              [
                'Reel getiri = (1 + getiri) ÷ (1 + enflasyon) − 1.',
                'Enflasyon, alış ayından ${r.sonTufeAyi == null ? 'son açıklanan aya' : ayYilYazi(r.sonTufeAyi!)} '
                    'kadar TÜFE değişimidir (kaynak: TCMB EVDS). TÜFE aylık '
                    'açıklandığı için sonuç yaklaşıktır.',
                if (r.hesaplanamayan > 0)
                  '${r.hesaplanamayan} varlık, fiyatı ya da alış ayının '
                      'TÜFE verisi olmadığı için hesaba katılmadı.',
              ].join(' '),
              style: TextStyle(fontSize: 11, color: context.renk.soluk),
            ),
          ],
        );
      },
    );
  }
}

class _Sayi extends StatelessWidget {
  const _Sayi(this.etiket, this.yuzde, {this.renkli = true});

  final String etiket;
  final double yuzde;
  final bool renkli;

  @override
  Widget build(BuildContext context) {
    final renk = !renkli
        ? context.renk.baslik
        : (yuzde >= 0 ? context.renk.kar : context.renk.zarar);
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            etiket,
            style: TextStyle(fontSize: 11, color: context.renk.soluk),
          ),
          const SizedBox(height: 2),
          Text(
            '%${yuzde.toStringAsFixed(1).replaceAll('.', ',')}',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w500,
              color: renk,
            ),
          ),
        ],
      ),
    );
  }
}

class _VarlikReelSatiri extends StatelessWidget {
  const _VarlikReelSatiri(this.v);

  final VarlikReelGetirisi v;

  @override
  Widget build(BuildContext context) {
    final tarih = v.durum.varlik.islemTarihi;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        children: [
          Expanded(
            child: Text(
              '${v.durum.varlik.sembol}'
              '${tarih == null ? '' : '  ·  ${tarihYazi(tarih)}'}',
              style: TextStyle(fontSize: 12, color: context.renk.baslik),
            ),
          ),
          Text(
            'reel %${v.reelYuzde.toStringAsFixed(1).replaceAll('.', ',')}',
            style: TextStyle(
              fontSize: 12,
              color: v.reelYuzde >= 0 ? context.renk.kar : context.renk.zarar,
            ),
          ),
        ],
      ),
    );
  }
}
