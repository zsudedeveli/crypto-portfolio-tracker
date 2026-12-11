import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import 'screens/ana_ekran.dart';
import 'screens/giris_ekrani.dart';
import 'theme/app_tema.dart';

class AsapUygulamasi extends StatelessWidget {
  const AsapUygulamasi({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'asap',
      debugShowCheckedModeBanner: false,
      theme: uygulamaTemasi(),
      // Oturum açıksa ana ekran, değilse giriş ekranı.
      home: StreamBuilder<User?>(
        stream: FirebaseAuth.instance.authStateChanges(),
        builder: (context, snapshot) {
          if (snapshot.hasData) return const AnaEkran();
          return const GirisEkrani();
        },
      ),
    );
  }
}
