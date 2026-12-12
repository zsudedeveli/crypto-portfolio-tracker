// Uygulamanın kökü: tema ve hangi ekranın açılacağı burada seçilir.
//
//   Oturum yok                      -> Giriş ekranı
//   Oturum var, e-posta doğrulanmadı -> E-posta doğrulama ekranı
//   Oturum var, doğrulandı          -> Ana ekran
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'providers/portfoy_providerlari.dart';
import 'screens/ana_ekran.dart';
import 'screens/eposta_dogrulama_ekrani.dart';
import 'screens/giris_ekrani.dart';
import 'theme/app_renkleri.dart';
import 'theme/app_tema.dart';

class AsapUygulamasi extends StatelessWidget {
  const AsapUygulamasi({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'asap',
      debugShowCheckedModeBanner: false,
      theme: uygulamaTemasi(),
      home: const _Yonlendirici(),
    );
  }
}

class _Yonlendirici extends ConsumerWidget {
  const _Yonlendirici();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final kullanici = ref.watch(kullaniciProvider);
    return kullanici.when(
      loading: () => Scaffold(
        body: Center(
          child: CircularProgressIndicator(color: context.renk.vurgu),
        ),
      ),
      error: (_, _) => const GirisEkrani(),
      data: (user) {
        if (user == null) return const GirisEkrani();
        if (!user.emailVerified) return const EpostaDogrulamaEkrani();
        return const AnaEkran();
      },
    );
  }
}
