// Ana sayfa sekmesi: portföy özeti, kripto arama ve izleme listesi,
// ayrıca "BIST ve kurlar" bölümü (TCMB EVDS + EODHD).
//
// Liste: favorilerin varsa onlar, yoksa popüler kripto paralar.
// Fiyatlar 30 saniyede bir kendiliğinden yenilenir; aşağı çekerek de
// yenileyebilirsin. Bir satıra dokununca grafikli detay açılır.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/piyasa.dart';
import '../providers/ayarlar_providerlari.dart';
import '../providers/bist_providerlari.dart';
import '../providers/piyasa_providerlari.dart';
import '../providers/portfoy_providerlari.dart';
import '../theme/app_renkleri.dart';
import '../utils/bicim.dart';
import '../widgets/bist_paneli.dart';
import '../widgets/favori_dugmesi.dart';
import '../widgets/hata_gorunumu.dart';
import '../widgets/iskelet.dart';
import '../widgets/ortak.dart';
import 'varlik_detay_ekrani.dart';

class PiyasaEkrani extends ConsumerStatefulWidget {
  const PiyasaEkrani({super.key});

  @override
  ConsumerState<PiyasaEkrani> createState() => _PiyasaEkraniState();
}

class _PiyasaEkraniState extends ConsumerState<PiyasaEkrani> {
  final _arama = TextEditingController();

  /// 0: Kripto, 1: BIST ve kurlar
  int _bolum = 0;

  @override
  void dispose() {
    _arama.dispose();
    super.dispose();
  }

  Future<void> _yenile() async {
    ref.invalidate(fiyatlarProvider);
    try {
      if (_bolum == 1) {
        ref.invalidate(gostergelerProvider);
        await ref.read(gostergelerProvider.future);
        return;
      }
      ref.invalidate(piyasaFiyatlariProvider);
      await ref.read(piyasaFiyatlariProvider.future);
    } catch (_) {
      // Hata ekranda gösteriliyor.
    }
  }

  @override
  Widget build(BuildContext context) {
    // Yalnızca kripto bölümü açıkken izlenir; böylece BIST bölümündeyken
    // kripto fiyatları boşuna yenilenmez.
    final fiyatlar = _bolum == 0 ? ref.watch(piyasaFiyatlariProvider) : null;
    final arama = ref.watch(aramaMetniProvider);
    final favoriVar = (ref.watch(favorilerProvider).value ?? []).isNotEmpty;

    final baslik = arama.isNotEmpty
        ? 'Arama sonuçları'
        : favoriVar
        ? 'Favorilerim'
        : 'Popüler kripto paralar';

    return RefreshIndicator(
      color: context.renk.vurgu,
      backgroundColor: context.renk.kart,
      onRefresh: _yenile,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
        children: [
          const _PortfoyOzetKarti(),
          const SizedBox(height: 16),
          Row(
            children: [
              for (final (i, ad) in const [
                (0, 'Kripto'),
                (1, 'BIST ve kurlar'),
              ])
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text(ad),
                    selected: _bolum == i,
                    onSelected: (_) => setState(() => _bolum = i),
                    selectedColor: context.renk.vurgu,
                    backgroundColor: context.renk.kart,
                    labelStyle: TextStyle(
                      color: _bolum == i
                          ? context.renk.vurguUstuYazi
                          : context.renk.yazi,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 16),
          if (_bolum == 1) ...[
            const BistPaneli(),
            const TavsiyeNotu(),
          ] else ...[
            TextField(
              controller: _arama,
              textCapitalization: TextCapitalization.characters,
              style: TextStyle(color: context.renk.yazi),
              decoration:
                  alanSusu(
                    context,
                    'Kripto ara',
                    ipucu: 'örn: BTC, AVAX',
                  ).copyWith(
                    prefixIcon: Icon(Icons.search, color: context.renk.soluk),
                    suffixIcon: arama.isEmpty
                        ? null
                        : IconButton(
                            icon: Icon(Icons.close, color: context.renk.soluk),
                            onPressed: () {
                              _arama.clear();
                              ref
                                  .read(aramaMetniProvider.notifier)
                                  .degistir('');
                            },
                          ),
                  ),
              onChanged: ref.read(aramaMetniProvider.notifier).degistir,
            ),
            const SizedBox(height: 16),
            Text(
              baslik,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: context.renk.baslik,
              ),
            ),
            if (!favoriVar && arama.isEmpty)
              Padding(
                padding: EdgeInsets.only(top: 4),
                child: Text(
                  'Yıldıza dokunarak kendi listeni oluşturabilirsin.',
                  style: TextStyle(fontSize: 11, color: context.renk.cokSoluk),
                ),
              ),
            const SizedBox(height: 12),
            fiyatlar!.when(
              loading: () => const IskeletListe(),
              error: (h, _) => HataGorunumu(hata: h, tekrarDene: _yenile),
              data: (liste) => liste.isEmpty
                  ? const HataKutusu(
                      mesaj: 'Eşleşen ₺ çifti bulunamadı.',
                      ikon: Icons.search_off,
                    )
                  : Column(
                      children: [for (final v in liste) _PiyasaSatiri(v: v)],
                    ),
            ),
            Padding(
              padding: EdgeInsets.only(top: 8),
              child: Text(
                'Kaynak: Binance. Fiyatlar 30 saniyede bir yenilenir.',
                style: TextStyle(fontSize: 11, color: context.renk.cokSoluk),
              ),
            ),
            const TavsiyeNotu(),
          ],
        ],
      ),
    );
  }
}

/// Portföyün toplam değeri ve kâr/zararı (Portföy sekmesindekiyle aynı veri).
class _PortfoyOzetKarti extends ConsumerWidget {
  const _PortfoyOzetKarti();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ozet = ref.watch(portfoyOzetiProvider);
    final para = ref.watch(paraBicimiProvider);
    final o = ozet.value;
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
            o == null ? '—' : para(o.toplamDeger),
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.w500,
              color: context.renk.baslik,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            o == null || o.varliklar.isEmpty
                ? 'Varlık eklemek için Portföy sekmesine geç'
                : 'Kâr/zarar: ${para(o.toplamKarZarar)}  '
                      '${yuzdeFormat(o.toplamKarZararYuzde)}',
            style: TextStyle(
              fontSize: 12,
              color: (o?.toplamKarZarar ?? 0) >= 0
                  ? context.renk.kar
                  : context.renk.zarar,
            ),
          ),
        ],
      ),
    );
  }
}

class _PiyasaSatiri extends StatelessWidget {
  const _PiyasaSatiri({required this.v});

  final PiyasaVarligi v;

  @override
  Widget build(BuildContext context) {
    final yukselis = v.yuzde24s >= 0;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => VarlikDetayEkrani(sembol: v.sembol),
          ),
        ),
        child: Container(
          padding: const EdgeInsets.fromLTRB(14, 10, 4, 10),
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
                    v.sembol.length > 4 ? v.sembol.substring(0, 4) : v.sembol,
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
                      v.sembol,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                        color: context.renk.baslik,
                      ),
                    ),
                    Text(
                      '${v.sembol}/TRY',
                      style: TextStyle(fontSize: 11, color: context.renk.soluk),
                    ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    tlFormat(v.fiyat),
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                      color: context.renk.baslik,
                    ),
                  ),
                  Text(
                    '24s ${yuzdeFormat(v.yuzde24s)}',
                    style: TextStyle(
                      fontSize: 11,
                      color: yukselis ? context.renk.kar : context.renk.zarar,
                    ),
                  ),
                ],
              ),
              FavoriDugmesi(sembol: v.sembol),
            ],
          ),
        ),
      ),
    );
  }
}
