import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

// Bu dosya repoda yok: kendi bilgisayarında `flutterfire configure`
// komutu üretir (README'deki kurulum adımlarına bak).
import 'firebase_options.dart';
import 'app.dart';

void main() async {
  // Flutter motoru hazır olmadan Firebase başlatılamaz.
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  // ProviderScope: Riverpod'un "durum deposu". Uygulamadaki bütün
  // provider'lar bunun altında yaşar.
  runApp(const ProviderScope(child: AsapUygulamasi()));
}
