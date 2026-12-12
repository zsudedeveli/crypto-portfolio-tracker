// Kayıttan sonra, e-posta doğrulanana kadar gösterilen ekran.
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/portfoy_providerlari.dart';
import '../services/auth_servisi.dart';
import '../theme/app_renkleri.dart';
import '../widgets/ortak.dart';

class EpostaDogrulamaEkrani extends ConsumerStatefulWidget {
  const EpostaDogrulamaEkrani({super.key});

  @override
  ConsumerState<EpostaDogrulamaEkrani> createState() =>
      _EpostaDogrulamaEkraniState();
}

class _EpostaDogrulamaEkraniState extends ConsumerState<EpostaDogrulamaEkrani> {
  Timer? _zamanlayici;
  bool _bekliyor = false;

  @override
  void initState() {
    super.initState();
    // Kullanıcı bağlantıya tıklayınca ekran kendiliğinden geçsin diye
    // 5 saniyede bir sessizce kontrol ediyoruz.
    _zamanlayici = Timer.periodic(const Duration(seconds: 5), (_) async {
      try {
        await ref.read(authServisiProvider).dogrulandiMi();
      } catch (_) {
        // Sessiz kontrol; hata olursa bir sonraki turda tekrar denenir.
      }
    });
  }

  @override
  void dispose() {
    _zamanlayici?.cancel();
    super.dispose();
  }

  Future<void> _islem(Future<void> Function() f, String basariMesaji) async {
    setState(() => _bekliyor = true);
    try {
      await f();
      if (mounted && basariMesaji.isNotEmpty) {
        mesajGoster(context, basariMesaji);
      }
    } on AuthHatasi catch (e) {
      if (mounted) mesajGoster(context, e.mesaj);
    } finally {
      if (mounted) setState(() => _bekliyor = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final servis = ref.read(authServisiProvider);
    final eposta = servis.kullanici?.email ?? 'e-posta adresine';

    return Scaffold(
      backgroundColor: context.renk.arkaPlan,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.mark_email_unread,
                color: context.renk.vurgu,
                size: 56,
              ),
              const SizedBox(height: 20),
              Text(
                'E-postanı doğrula',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w500,
                  color: context.renk.baslik,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                '$eposta adresine bir doğrulama bağlantısı gönderdik. '
                'Bağlantıya tıkladıktan sonra bu ekran kendiliğinden geçer. '
                'Gelmediyse gereksiz (spam) klasörüne de bak.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 13, color: context.renk.yazi),
              ),
              const SizedBox(height: 28),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _bekliyor
                      ? null
                      : () => _islem(() async {
                          final tamam = await servis.dogrulandiMi();
                          if (!tamam) {
                            throw const AuthHatasi(
                              'Henüz doğrulanmamış görünüyor.',
                            );
                          }
                        }, ''),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: context.renk.vurgu,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                  child: Text(
                    'Doğruladım, devam et',
                    style: TextStyle(
                      color: context.renk.vurguUstuYazi,
                      fontSize: 15,
                    ),
                  ),
                ),
              ),
              TextButton(
                onPressed: _bekliyor
                    ? null
                    : () => _islem(
                        servis.dogrulamaEpostasiGonder,
                        'Doğrulama e-postası yeniden gönderildi',
                      ),
                child: Text(
                  'E-postayı tekrar gönder',
                  style: TextStyle(color: context.renk.vurgu),
                ),
              ),
              TextButton(
                onPressed: servis.cikisYap,
                child: Text(
                  'Çıkış yap',
                  style: TextStyle(color: context.renk.soluk),
                ),
              ),
              const TavsiyeNotu(),
            ],
          ),
        ),
      ),
    );
  }
}
