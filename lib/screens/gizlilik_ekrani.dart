// Gizlilik ve KVKK aydınlatma metni (taslak).
import 'package:flutter/material.dart';

import '../metinler/gizlilik_metni.dart';
import '../theme/app_renkleri.dart';

class GizlilikEkrani extends StatelessWidget {
  const GizlilikEkrani({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Renk.arkaPlan,
      appBar: AppBar(
        backgroundColor: Renk.arkaPlan,
        foregroundColor: Renk.baslik,
        title: const Text('Gizlilik', style: TextStyle(fontSize: 16)),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
        children: [
          const Text(
            gizlilikBasligi,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w500,
              color: Renk.baslik,
            ),
          ),
          for (final (baslik, metin) in gizlilikBolumleri) ...[
            const SizedBox(height: 16),
            Text(
              baslik,
              style: const TextStyle(fontSize: 14, color: Renk.altin),
            ),
            const SizedBox(height: 6),
            Text(
              metin,
              style: const TextStyle(
                fontSize: 13,
                height: 1.4,
                color: Renk.yazi,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
