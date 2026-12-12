// Piyasa ekranındaki "BIST ve kurlar" bölümü:
//  - TCMB EVDS'den BIST 100, döviz kurları ve gram altın (günlük)
//  - EODHD ile BIST hisse sorgulama (gün sonu)
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/bist_providerlari.dart';
import '../screens/gecmis_detay_ekrani.dart';
import '../theme/app_renkleri.dart';
import '../utils/bicim.dart';
import '../utils/dogrulama.dart';
import 'hata_gorunumu.dart';
import 'iskelet.dart';
import 'ortak.dart';

class BistPaneli extends ConsumerStatefulWidget {
  const BistPaneli({super.key});

  @override
  ConsumerState<BistPaneli> createState() => _BistPaneliState();
}

class _BistPaneliState extends ConsumerState<BistPaneli> {
  final _hisse = TextEditingController();

  @override
  void dispose() {
    _hisse.dispose();
    super.dispose();
  }

  void _hisseAc() {
    final kod = _hisse.text.trim().toUpperCase();
    final hata = sembolDogrula(kod);
    if (hata != null) {
      mesajGoster(context, hata);
      return;
    }
    FocusScope.of(context).unfocus();
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => GecmisDetayEkrani(
          baslik: '$kod (BIST)',
          provider: hisseGecmisProvider(kod),
          kaynak:
              'Kaynak: EODHD gün sonu verisi. Gün içi anlık fiyat değildir. '
              'Ücretsiz planda günde 20 istek hakkı olduğu için her hisse '
              'günde bir kez alınıp telefonda saklanır.',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final gostergeler = ref.watch(gostergelerProvider);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Endeks, kurlar ve altın',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color: context.renk.baslik,
          ),
        ),
        const SizedBox(height: 12),
        gostergeler.when(
          loading: () => const IskeletListe(satirSayisi: 5),
          error: (h, _) => HataGorunumu(
            hata: h,
            tekrarDene: () => ref.invalidate(gostergelerProvider),
          ),
          data: (liste) =>
              Column(children: [for (final g in liste) _GostergeSatiri(g: g)]),
        ),
        Text(
          'Kaynak: TCMB EVDS. Günlük veridir, anlık değildir.',
          style: TextStyle(fontSize: 11, color: context.renk.cokSoluk),
        ),
        const SizedBox(height: 20),
        Text(
          'BIST hisse sorgula',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color: context.renk.baslik,
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: _hisse,
                textCapitalization: TextCapitalization.characters,
                style: TextStyle(color: context.renk.yazi),
                decoration: alanSusu(
                  context,
                  'Hisse kodu',
                  ipucu: 'örn: THYAO',
                ),
                onSubmitted: (_) => _hisseAc(),
              ),
            ),
            const SizedBox(width: 8),
            IconButton.filled(
              onPressed: _hisseAc,
              style: IconButton.styleFrom(backgroundColor: context.renk.vurgu),
              icon: Icon(Icons.search, color: context.renk.vurguUstuYazi),
            ),
          ],
        ),
        const SizedBox(height: 6),
        Text(
          'Gün sonu kapanış fiyatları EODHD\'den gelir.',
          style: TextStyle(fontSize: 11, color: context.renk.cokSoluk),
        ),
      ],
    );
  }
}

class _GostergeSatiri extends StatelessWidget {
  const _GostergeSatiri({required this.g});

  final GostergeDurumu g;

  @override
  Widget build(BuildContext context) {
    final birimTl = g.seri.birim == '₺';
    final son = g.son;
    final degisim = g.degisimYuzde;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => GecmisDetayEkrani(
              baslik: g.seri.ad,
              birim: g.seri.birim,
              provider: evdsGecmisProvider(g.seri.kod),
              kaynak: 'Kaynak: TCMB EVDS (${g.seri.kod}). Günlük veridir.',
            ),
          ),
        ),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: kartSusu(context),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      g.seri.ad,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                        color: context.renk.baslik,
                      ),
                    ),
                    Text(
                      son == null ? 'veri yok' : tarihYazi(son.zaman),
                      style: TextStyle(fontSize: 11, color: context.renk.soluk),
                    ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    son == null
                        ? '—'
                        : birimTl
                        ? tlFormat(son.fiyat, ondalik: 2)
                        : son.fiyat.toStringAsFixed(2).replaceAll('.', ','),
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                      color: context.renk.baslik,
                    ),
                  ),
                  if (degisim != null)
                    Text(
                      'önceki güne göre ${yuzdeFormat(degisim)}',
                      style: TextStyle(
                        fontSize: 11,
                        color: degisim >= 0
                            ? context.renk.kar
                            : context.renk.zarar,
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
