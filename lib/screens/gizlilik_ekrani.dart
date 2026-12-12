// Gizlilik ve KVKK aydınlatma metni (taslak).
import 'package:flutter/material.dart';

import '../metinler/gizlilik_metni.dart';
import '../theme/app_renkleri.dart';

class GizlilikEkrani extends StatelessWidget {
  const GizlilikEkrani({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.renk.arkaPlan,
      appBar: AppBar(
        backgroundColor: context.renk.arkaPlan,
        foregroundColor: context.renk.baslik,
        title: const Text('Gizlilik', style: TextStyle(fontSize: 16)),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
        children: [
          Text(
            gizlilikBasligi,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w500,
              color: context.renk.baslik,
            ),
          ),
          for (final (baslik, metin) in gizlilikBolumleri) ...[
            const SizedBox(height: 16),
            Text(
              baslik,
              style: TextStyle(fontSize: 14, color: context.renk.vurgu),
            ),
            const SizedBox(height: 6),
            Text(
              metin,
              style: TextStyle(
                fontSize: 13,
                height: 1.4,
                color: context.renk.yazi,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
