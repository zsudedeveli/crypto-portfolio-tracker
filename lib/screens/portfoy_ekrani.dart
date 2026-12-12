// Portföy sekmesi: varlık listesi, toplam değer ve kâr/zarar.
//
// Eski sürümde bu sekmeye basınca uygulama kapanıyordu. Olası nedenler
// ve buradaki çözümler:
//  1. Firestore'dan gelen sayılar "as double" ile okunuyordu; sayı int
//     gelince TypeError oluşuyordu. Artık sayiyaCevir() kullanılıyor.
//  2. Hiç hata yakalama yoktu; izin hatası ya da internet kesintisinde
//     ekran sonsuz yükleniyordu. Artık hata kutusu gösteriliyor.
//  3. Sekme değiştirince kapanmış ekranda setState çağrılıyordu. Artık
//     veri Riverpod ile geliyor, elle setState yok.
//  4. Windows'ta cloud_firestore uygulamayı kapatabiliyor. Artık bu
//     platformda Firestore'a hiç dokunulmuyor.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/ayarlar_providerlari.dart';
import '../providers/portfoy_providerlari.dart';
import '../services/portfoy_servisi.dart';
import '../theme/app_renkleri.dart';
import '../utils/bicim.dart';
import '../utils/portfoy_hesaplama.dart';
import '../widgets/ortak.dart';
import '../widgets/varlik_formu.dart';

class PortfolyoEkrani extends ConsumerWidget {
  const PortfolyoEkrani({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final desteklenir = PortfoyServisi.firestoreDestekleniyor;
    final ozet = ref.watch(portfoyOzetiProvider);

    // Aşağı çekince fiyatlar yeniden alınır.
    Future<void> yenile() async {
      ref.invalidate(fiyatlarProvider);
      try {
        await ref.read(portfoyOzetiProvider.future);
      } catch (_) {
        // Hata zaten ekranda gösteriliyor.
      }
    }

    return Stack(
      children: [
        RefreshIndicator(
          color: context.renk.vurgu,
          backgroundColor: context.renk.kart,
          onRefresh: yenile,
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            // Alttaki boşluk: + butonu son kartın üstüne binmesin.
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 90),
            children: [
              if (!desteklenir)
                const HataKutusu(mesaj: PortfoyServisi.desteklenmiyorMesaji)
              else
                ...ozet.when(
                  loading: () => [
                    Padding(
                      padding: EdgeInsets.all(40),
                      child: Center(
                        child: CircularProgressIndicator(
                          color: context.renk.vurgu,
                        ),
                      ),
                    ),
                  ],
                  error: (hata, _) => [
                    HataKutusu(
                      mesaj: PortfoyServisi.hataMesaji(hata),
                      tekrarDene: () => ref.invalidate(varliklarProvider),
                    ),
                  ],
                  data: (o) => _icerik(context, o),
                ),
              const TavsiyeNotu(),
            ],
          ),
        ),
        Positioned(
          right: 16,
          bottom: 16,
          child: FloatingActionButton(
            onPressed: desteklenir ? () => varlikFormuAc(context) : null,
            backgroundColor: desteklenir
                ? context.renk.vurgu
                : context.renk.pasifButon,
            tooltip: 'Varlık ekle',
            child: Icon(Icons.add, color: context.renk.vurguUstuYazi),
          ),
        ),
      ],
    );
  }

  List<Widget> _icerik(BuildContext context, PortfoyOzeti ozet) {
    return [
      _OzetKarti(ozet: ozet),
      const SizedBox(height: 20),
      Text(
        'Varlıklarım',
        style: TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w500,
          color: context.renk.baslik,
        ),
      ),
      const SizedBox(height: 12),
      if (ozet.varliklar.isEmpty)
        const _BosDurum()
      else
        for (final v in ozet.varliklar)
          _VarlikKarti(durum: v, agirlik: ozet.agirlikYuzde(v)),
    ];
  }
}

class _OzetKarti extends ConsumerWidget {
  const _OzetKarti({required this.ozet});

  final PortfoyOzeti ozet;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final para = ref.watch(paraBicimiProvider);
    final kar = ozet.toplamKarZarar;
    final renk = kar >= 0 ? context.renk.kar : context.renk.zarar;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: kartSusu(context, yaricap: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Toplam portföy değeri',
            style: TextStyle(fontSize: 12, color: context.renk.soluk),
          ),
          const SizedBox(height: 6),
          Text(
            para(ozet.toplamDeger),
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.w500,
              color: context.renk.baslik,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Kâr/zarar: ${para(kar)}  ${yuzdeFormat(ozet.toplamKarZararYuzde)}',
            style: TextStyle(fontSize: 13, color: renk),
          ),
          const SizedBox(height: 4),
          Text(
            'Toplam maliyet: ${para(ozet.toplamMaliyet)}',
            style: TextStyle(fontSize: 12, color: context.renk.soluk),
          ),
          if (ozet.eksikFiyatVar) ...[
            const SizedBox(height: 8),
            Text(
              'Bazı varlıkların güncel fiyatı alınamadı. Onlar alış '
              'fiyatıyla hesaba katıldı.',
              style: TextStyle(fontSize: 11, color: context.renk.cokSoluk),
            ),
          ],
        ],
      ),
    );
  }
}

class _BosDurum extends StatelessWidget {
  const _BosDurum();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.all(40),
      child: Column(
        children: [
          Icon(Icons.add_circle_outline, color: context.renk.soluk, size: 48),
          SizedBox(height: 12),
          Text(
            'Henüz varlık eklemedin',
            style: TextStyle(color: context.renk.soluk, fontSize: 14),
          ),
          SizedBox(height: 6),
          Text(
            'Sağ alttaki + butonuna bas',
            style: TextStyle(color: context.renk.cokSoluk, fontSize: 12),
          ),
        ],
      ),
    );
  }
}

/// Tek bir varlığın kartı. Dokununca düzenleme açılır, sağdaki
/// menüden silinebilir.
class _VarlikKarti extends ConsumerWidget {
  const _VarlikKarti({required this.durum, required this.agirlik});

  final VarlikDurumu durum;
  final double agirlik;

  Future<void> _sil(BuildContext context, WidgetRef ref) async {
    final v = durum.varlik;
    final onay = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        backgroundColor: context.renk.kart,
        title: Text(
          '${v.sembol} silinsin mi?',
          style: TextStyle(color: context.renk.baslik),
        ),
        content: Text(
          'Bu kayıt portföyünden kalıcı olarak silinir.',
          style: TextStyle(color: context.renk.yazi),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(c, false),
            child: Text('Vazgeç', style: TextStyle(color: context.renk.soluk)),
          ),
          TextButton(
            onPressed: () => Navigator.pop(c, true),
            child: Text('Sil', style: TextStyle(color: context.renk.vurgu)),
          ),
        ],
      ),
    );
    if (onay != true) return;
    final servis = ref.read(portfoyServisiProvider);
    if (servis == null) return;
    try {
      await servis.varlikSil(v.id);
      if (context.mounted) mesajGoster(context, '${v.sembol} silindi');
    } catch (e) {
      if (context.mounted) mesajGoster(context, PortfoyServisi.hataMesaji(e));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final para = ref.watch(paraBicimiProvider);
    final v = durum.varlik;
    final pozitif = durum.karZarar >= 0;
    final kisa = v.sembol.length > 4 ? v.sembol.substring(0, 4) : v.sembol;

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () => varlikFormuAc(context, mevcut: v),
        child: Container(
          padding: const EdgeInsets.fromLTRB(14, 12, 4, 12),
          decoration: kartSusu(context),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: context.renk.cerceve,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Center(
                  child: Text(
                    kisa,
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w500,
                      color: context.renk.baslik,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${v.sembol} · ${v.tur.etiket}',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                        color: context.renk.baslik,
                      ),
                    ),
                    Text(
                      '${adetYazi(v.adet)} adet × ${para(v.alisFiyati)}',
                      style: TextStyle(fontSize: 11, color: context.renk.soluk),
                    ),
                    Text(
                      [
                        if (v.islemTarihi != null) tarihYazi(v.islemTarihi!),
                        'ağırlık %${agirlik.toStringAsFixed(1).replaceAll('.', ',')}',
                      ].join(' · '),
                      style: TextStyle(
                        fontSize: 11,
                        color: context.renk.cokSoluk,
                      ),
                    ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    para(durum.toplamDeger),
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                      color: context.renk.baslik,
                    ),
                  ),
                  if (durum.fiyatVar) ...[
                    Text(
                      para(durum.karZarar),
                      style: TextStyle(
                        fontSize: 11,
                        color: pozitif ? context.renk.kar : context.renk.zarar,
                      ),
                    ),
                    Text(
                      yuzdeFormat(durum.karZararYuzde),
                      style: TextStyle(
                        fontSize: 11,
                        color: pozitif ? context.renk.kar : context.renk.zarar,
                      ),
                    ),
                  ] else
                    Text(
                      'fiyat yok',
                      style: TextStyle(
                        fontSize: 11,
                        color: context.renk.cokSoluk,
                      ),
                    ),
                ],
              ),
              PopupMenuButton<String>(
                icon: Icon(Icons.more_vert, color: context.renk.soluk),
                color: context.renk.kart,
                onSelected: (secim) {
                  if (secim == 'duzenle') {
                    varlikFormuAc(context, mevcut: v);
                  } else {
                    _sil(context, ref);
                  }
                },
                itemBuilder: (_) => [
                  PopupMenuItem(
                    value: 'duzenle',
                    child: Text(
                      'Düzenle',
                      style: TextStyle(color: context.renk.yazi),
                    ),
                  ),
                  PopupMenuItem(
                    value: 'sil',
                    child: Text(
                      'Sil',
                      style: TextStyle(color: context.renk.yazi),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
