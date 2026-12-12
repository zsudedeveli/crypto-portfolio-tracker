// Ayarlar: profil, para birimi, bildirim tercihi, gizlilik metni,
// çıkış ve hesap silme.
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/ayarlar_providerlari.dart';
import '../providers/portfoy_providerlari.dart';
import '../services/auth_servisi.dart';
import '../theme/app_renkleri.dart';
import '../theme/app_tema.dart';
import '../utils/para_birimi.dart';
import '../widgets/ortak.dart';
import 'gizlilik_ekrani.dart';

class AyarlarEkrani extends ConsumerWidget {
  const AyarlarEkrani({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final kullanici = ref.watch(kullaniciProvider).value;
    final profil = ref.watch(profilProvider).value;
    final tema = ref.watch(temaProvider);
    final birim = ref.watch(paraBirimiProvider);
    final bicim = ref.watch(paraBicimiProvider);

    return Scaffold(
      backgroundColor: context.renk.arkaPlan,
      appBar: AppBar(
        backgroundColor: context.renk.arkaPlan,
        foregroundColor: context.renk.baslik,
        title: const Text('Ayarlar', style: TextStyle(fontSize: 16)),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
        children: [
          _Kart(
            children: [
              ListTile(
                leading: Icon(Icons.person_outline, color: context.renk.vurgu),
                title: Text(
                  (profil?.adSoyad.isNotEmpty ?? false)
                      ? profil!.adSoyad
                      : (kullanici?.displayName ?? 'Kullanıcı'),
                  style: TextStyle(color: context.renk.baslik),
                ),
                subtitle: Text(
                  kullanici?.email ?? '',
                  style: TextStyle(color: context.renk.soluk, fontSize: 12),
                ),
              ),
            ],
          ),
          const _Baslik('Görünüm'),
          _Kart(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                child: Row(
                  children: [
                    Icon(Icons.palette_outlined, color: context.renk.soluk),
                    const SizedBox(width: 16),
                    Text('Tema', style: TextStyle(color: context.renk.baslik)),
                  ],
                ),
              ),
              RadioGroup<TemaSecimi>(
                groupValue: tema,
                onChanged: (t) {
                  if (t != null) ref.read(temaProvider.notifier).sec(t);
                },
                child: Column(
                  children: [
                    for (final t in TemaSecimi.values)
                      RadioListTile<TemaSecimi>(
                        value: t,
                        activeColor: context.renk.vurgu,
                        title: Text(
                          t.etiket,
                          style: TextStyle(color: context.renk.baslik),
                        ),
                        subtitle: Text(
                          t.aciklama,
                          style: TextStyle(
                            color: context.renk.soluk,
                            fontSize: 12,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
          const _Baslik('Para birimi'),
          _Kart(
            children: [
              RadioGroup<ParaBirimi>(
                groupValue: birim,
                onChanged: (p) {
                  if (p != null) ref.read(paraBirimiProvider.notifier).sec(p);
                },
                child: Column(
                  children: [
                    for (final p in ParaBirimi.values)
                      RadioListTile<ParaBirimi>(
                        value: p,
                        activeColor: context.renk.vurgu,
                        title: Text(
                          p.etiket,
                          style: TextStyle(color: context.renk.baslik),
                        ),
                      ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                child: Text(
                  bicim.kurEksik
                      ? 'Dolar kuru alınamadı (EVDS anahtarı gerekli), '
                            'tutarlar şimdilik ₺ gösteriliyor.'
                      : 'Portföy ve analiz tutarları bu para biriminde '
                            'gösterilir. Dolar karşılığı TCMB kuruyla '
                            'hesaplanır. Piyasa fiyatları ₺ kalır.',
                  style: TextStyle(color: context.renk.soluk, fontSize: 12),
                ),
              ),
            ],
          ),
          const _Baslik('Bildirimler'),
          _Kart(
            children: [
              SwitchListTile(
                activeThumbColor: context.renk.vurgu,
                value: profil?.bildirimler ?? false,
                onChanged: profil == null
                    ? null
                    : (acik) => _bildirimKaydet(context, ref, acik),
                title: Text(
                  'Bildirim almak istiyorum',
                  style: TextStyle(color: context.renk.baslik),
                ),
                subtitle: Text(
                  'Uygulama şu an bildirim göndermiyor. Tercihin hesabına '
                  'kaydedilir ve bildirimler eklendiğinde kullanılır.',
                  style: TextStyle(color: context.renk.soluk, fontSize: 12),
                ),
              ),
            ],
          ),
          const _Baslik('Hakkında'),
          _Kart(
            children: [
              ListTile(
                leading: Icon(
                  Icons.privacy_tip_outlined,
                  color: context.renk.soluk,
                ),
                title: Text(
                  'Gizlilik ve KVKK metni',
                  style: TextStyle(color: context.renk.baslik),
                ),
                trailing: Icon(Icons.chevron_right, color: context.renk.soluk),
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const GizlilikEkrani()),
                ),
              ),
            ],
          ),
          const _Baslik('Hesap'),
          _Kart(
            children: [
              ListTile(
                leading: Icon(Icons.logout, color: context.renk.vurgu),
                title: Text(
                  'Çıkış yap',
                  style: TextStyle(color: context.renk.vurgu),
                ),
                onTap: () async {
                  Navigator.of(context).popUntil((r) => r.isFirst);
                  await ref.read(authServisiProvider).cikisYap();
                },
              ),
              Divider(color: context.renk.cerceve, height: 1, thickness: 0.5),
              ListTile(
                leading: Icon(
                  Icons.delete_forever_outlined,
                  color: context.renk.hata,
                ),
                title: Text(
                  'Hesabımı sil',
                  style: TextStyle(color: context.renk.hata),
                ),
                subtitle: Text(
                  'Hesabın ve bütün verilerin kalıcı olarak silinir.',
                  style: TextStyle(color: context.renk.soluk, fontSize: 12),
                ),
                onTap: () => hesapSilmeDiyalogu(context, ref),
              ),
            ],
          ),
          const SizedBox(height: 16),
          const TavsiyeNotu(),
        ],
      ),
    );
  }

  Future<void> _bildirimKaydet(
    BuildContext context,
    WidgetRef ref,
    bool acik,
  ) async {
    try {
      await ref.read(hesapServisiProvider)?.bildirimTercihiKaydet(acik);
    } catch (_) {
      if (context.mounted) mesajGoster(context, 'Tercih kaydedilemedi.');
    }
  }
}

/// Şifre sorup onay alarak hesabı siler.
Future<void> hesapSilmeDiyalogu(BuildContext context, WidgetRef ref) async {
  final sifre = TextEditingController();
  var siliniyor = false;
  String? hata;

  await showDialog<void>(
    context: context,
    barrierDismissible: false,
    builder: (diyalog) => StatefulBuilder(
      builder: (diyalog, yenile) => AlertDialog(
        backgroundColor: context.renk.kart,
        title: Text(
          'Hesabını silmek istiyor musun?',
          style: TextStyle(color: context.renk.baslik, fontSize: 16),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Portföyün, kayıtlı değer geçmişin, favorilerin ve profilin '
              'kalıcı olarak silinir. Bu işlem geri alınamaz. Onaylamak '
              'için şifreni gir.',
              style: TextStyle(color: context.renk.yazi, fontSize: 13),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: sifre,
              obscureText: true,
              enabled: !siliniyor,
              style: TextStyle(color: context.renk.baslik),
              decoration: alanSusu(context, 'Şifre'),
            ),
            if (hata != null) ...[
              const SizedBox(height: 8),
              Text(
                hata!,
                style: TextStyle(color: context.renk.hata, fontSize: 12),
              ),
            ],
          ],
        ),
        actions: [
          TextButton(
            onPressed: siliniyor ? null : () => Navigator.of(diyalog).pop(),
            child: Text('Vazgeç', style: TextStyle(color: context.renk.soluk)),
          ),
          TextButton(
            onPressed: siliniyor
                ? null
                : () async {
                    if (sifre.text.isEmpty) {
                      yenile(() => hata = 'Şifreni girmelisin.');
                      return;
                    }
                    yenile(() {
                      siliniyor = true;
                      hata = null;
                    });
                    try {
                      await ref.read(authServisiProvider).hesabiSil(sifre.text);
                      if (diyalog.mounted) {
                        Navigator.of(diyalog).popUntil((r) => r.isFirst);
                      }
                    } on AuthHatasi catch (e) {
                      yenile(() {
                        siliniyor = false;
                        hata = e.mesaj;
                      });
                    } on FirebaseAuthException catch (e) {
                      yenile(() {
                        siliniyor = false;
                        hata = e.message ?? 'Hesap silinemedi.';
                      });
                    }
                  },
            child: siliniyor
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : Text(
                    'Kalıcı olarak sil',
                    style: TextStyle(color: context.renk.hata),
                  ),
          ),
        ],
      ),
    ),
  );
  sifre.dispose();
}

class _Baslik extends StatelessWidget {
  const _Baslik(this.metin);
  final String metin;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(4, 20, 4, 8),
    child: Text(
      metin,
      style: TextStyle(fontSize: 12, color: context.renk.soluk),
    ),
  );
}

class _Kart extends StatelessWidget {
  const _Kart({required this.children});
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Material(
    // ListTile dokunma efektleri Material üzerinde çizilir; kartın
    // rengini burada verirsek efektler görünür kalır.
    color: context.renk.kart,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(12),
      side: BorderSide(color: context.renk.cerceve, width: 0.5),
    ),
    clipBehavior: Clip.antiAlias,
    child: Column(children: children),
  );
}
