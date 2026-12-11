// Ayarlar: profil, para birimi, bildirim tercihi, gizlilik metni,
// çıkış ve hesap silme.
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/ayarlar_providerlari.dart';
import '../providers/portfoy_providerlari.dart';
import '../services/auth_servisi.dart';
import '../theme/app_renkleri.dart';
import '../utils/para_birimi.dart';
import '../widgets/ortak.dart';
import 'gizlilik_ekrani.dart';

class AyarlarEkrani extends ConsumerWidget {
  const AyarlarEkrani({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final kullanici = ref.watch(kullaniciProvider).value;
    final profil = ref.watch(profilProvider).value;
    final birim = ref.watch(paraBirimiProvider);
    final bicim = ref.watch(paraBicimiProvider);

    return Scaffold(
      backgroundColor: Renk.arkaPlan,
      appBar: AppBar(
        backgroundColor: Renk.arkaPlan,
        foregroundColor: Renk.baslik,
        title: const Text('Ayarlar', style: TextStyle(fontSize: 16)),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
        children: [
          _Kart(
            children: [
              ListTile(
                leading: const Icon(Icons.person_outline, color: Renk.altin),
                title: Text(
                  (profil?.adSoyad.isNotEmpty ?? false)
                      ? profil!.adSoyad
                      : (kullanici?.displayName ?? 'Kullanıcı'),
                  style: const TextStyle(color: Renk.baslik),
                ),
                subtitle: Text(
                  kullanici?.email ?? '',
                  style: const TextStyle(color: Renk.soluk, fontSize: 12),
                ),
              ),
            ],
          ),
          const _Baslik('Görünüm'),
          const _Kart(
            children: [
              ListTile(
                leading: Icon(Icons.dark_mode_outlined, color: Renk.soluk),
                title: Text('Tema', style: TextStyle(color: Renk.baslik)),
                subtitle: Text(
                  'Koyu zümrüt. Şimdilik tek tema var.',
                  style: TextStyle(color: Renk.soluk, fontSize: 12),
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
                        activeColor: Renk.altin,
                        title: Text(
                          p.etiket,
                          style: const TextStyle(color: Renk.baslik),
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
                  style: const TextStyle(color: Renk.soluk, fontSize: 12),
                ),
              ),
            ],
          ),
          const _Baslik('Bildirimler'),
          _Kart(
            children: [
              SwitchListTile(
                activeThumbColor: Renk.altin,
                value: profil?.bildirimler ?? false,
                onChanged: profil == null
                    ? null
                    : (acik) => _bildirimKaydet(context, ref, acik),
                title: const Text(
                  'Bildirim almak istiyorum',
                  style: TextStyle(color: Renk.baslik),
                ),
                subtitle: const Text(
                  'Uygulama şu an bildirim göndermiyor. Tercihin hesabına '
                  'kaydedilir ve bildirimler eklendiğinde kullanılır.',
                  style: TextStyle(color: Renk.soluk, fontSize: 12),
                ),
              ),
            ],
          ),
          const _Baslik('Hakkında'),
          _Kart(
            children: [
              ListTile(
                leading: const Icon(
                  Icons.privacy_tip_outlined,
                  color: Renk.soluk,
                ),
                title: const Text(
                  'Gizlilik ve KVKK metni',
                  style: TextStyle(color: Renk.baslik),
                ),
                trailing: const Icon(Icons.chevron_right, color: Renk.soluk),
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
                leading: const Icon(Icons.logout, color: Renk.altin),
                title: const Text(
                  'Çıkış yap',
                  style: TextStyle(color: Renk.altin),
                ),
                onTap: () async {
                  Navigator.of(context).popUntil((r) => r.isFirst);
                  await ref.read(authServisiProvider).cikisYap();
                },
              ),
              const Divider(color: Renk.cerceve, height: 1, thickness: 0.5),
              ListTile(
                leading: const Icon(
                  Icons.delete_forever_outlined,
                  color: Colors.redAccent,
                ),
                title: const Text(
                  'Hesabımı sil',
                  style: TextStyle(color: Colors.redAccent),
                ),
                subtitle: const Text(
                  'Hesabın ve bütün verilerin kalıcı olarak silinir.',
                  style: TextStyle(color: Renk.soluk, fontSize: 12),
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
        backgroundColor: Renk.kart,
        title: const Text(
          'Hesabını silmek istiyor musun?',
          style: TextStyle(color: Renk.baslik, fontSize: 16),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Portföyün, kayıtlı değer geçmişin, favorilerin ve profilin '
              'kalıcı olarak silinir. Bu işlem geri alınamaz. Onaylamak '
              'için şifreni gir.',
              style: TextStyle(color: Renk.yazi, fontSize: 13),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: sifre,
              obscureText: true,
              enabled: !siliniyor,
              style: const TextStyle(color: Renk.baslik),
              decoration: alanSusu('Şifre'),
            ),
            if (hata != null) ...[
              const SizedBox(height: 8),
              Text(
                hata!,
                style: const TextStyle(color: Colors.redAccent, fontSize: 12),
              ),
            ],
          ],
        ),
        actions: [
          TextButton(
            onPressed: siliniyor ? null : () => Navigator.of(diyalog).pop(),
            child: const Text('Vazgeç', style: TextStyle(color: Renk.soluk)),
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
                : const Text(
                    'Kalıcı olarak sil',
                    style: TextStyle(color: Colors.redAccent),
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
    child: Text(metin, style: const TextStyle(fontSize: 12, color: Renk.soluk)),
  );
}

class _Kart extends StatelessWidget {
  const _Kart({required this.children});
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Material(
    // ListTile dokunma efektleri Material üzerinde çizilir; kartın
    // rengini burada verirsek efektler görünür kalır.
    color: Renk.kart,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(12),
      side: const BorderSide(color: Renk.cerceve, width: 0.5),
    ),
    clipBehavior: Clip.antiAlias,
    child: Column(children: children),
  );
}
