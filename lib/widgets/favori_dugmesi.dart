// Yıldız düğmesi: sembolü favorilere ekler ya da çıkarır.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/piyasa_providerlari.dart';
import '../services/portfoy_servisi.dart';
import '../theme/app_renkleri.dart';
import 'ortak.dart';

class FavoriDugmesi extends ConsumerWidget {
  const FavoriDugmesi({super.key, required this.sembol});

  final String sembol;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final favoriler = ref.watch(favorilerProvider).value ?? const [];
    final favori = favoriler.contains(sembol);
    return IconButton(
      tooltip: favori ? 'Favorilerden çıkar' : 'Favorilere ekle',
      icon: Icon(
        favori ? Icons.star : Icons.star_border,
        color: favori ? context.renk.vurgu : context.renk.soluk,
      ),
      onPressed: () async {
        final servis = ref.read(favoriServisiProvider);
        if (servis == null) {
          mesajGoster(context, PortfoyServisi.desteklenmiyorMesaji);
          return;
        }
        try {
          favori ? await servis.cikar(sembol) : await servis.ekle(sembol);
        } catch (e) {
          if (context.mounted) {
            mesajGoster(context, PortfoyServisi.hataMesaji(e));
          }
        }
      },
    );
  }
}
