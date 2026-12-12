// Yüklenirken gösterilen "iskelet" kutular ve üstlerinde kayan parıltı
// (shimmer). Ek paket kullanmadan, basit bir animasyonla yapıldı.
import 'package:flutter/material.dart';

import '../theme/app_renkleri.dart';

class Parilti extends StatefulWidget {
  const Parilti({super.key, required this.child});

  final Widget child;

  @override
  State<Parilti> createState() => _PariltiState();
}

class _PariltiState extends State<Parilti> with SingleTickerProviderStateMixin {
  late final AnimationController _kontrol = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1200),
  )..repeat();

  @override
  void dispose() {
    _kontrol.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _kontrol,
      child: widget.child,
      builder: (context, child) {
        // Parlak şerit soldan sağa kayar.
        final x = _kontrol.value * 3 - 1;
        return ShaderMask(
          blendMode: BlendMode.srcATop,
          shaderCallback: (alan) => LinearGradient(
            begin: Alignment(x - 1, 0),
            end: Alignment(x + 1, 0),
            colors: [
              context.renk.kart,
              context.renk.cerceve,
              context.renk.kart,
            ],
            stops: const [0.3, 0.5, 0.7],
          ).createShader(alan),
          child: child,
        );
      },
    );
  }
}

/// Liste satırı şeklinde iskelet kutular.
class IskeletListe extends StatelessWidget {
  const IskeletListe({super.key, this.satirSayisi = 6});

  final int satirSayisi;

  @override
  Widget build(BuildContext context) {
    return Parilti(
      child: Column(
        children: [
          for (var i = 0; i < satirSayisi; i++)
            Container(
              height: 64,
              margin: const EdgeInsets.only(bottom: 8),
              decoration: BoxDecoration(
                color: context.renk.kart,
                borderRadius: BorderRadius.circular(12),
              ),
            ),
        ],
      ),
    );
  }
}

/// Grafik alanı büyüklüğünde iskelet kutu.
class IskeletKutu extends StatelessWidget {
  const IskeletKutu({super.key, this.yukseklik = 200});

  final double yukseklik;

  @override
  Widget build(BuildContext context) {
    return Parilti(
      child: Container(
        height: yukseklik,
        decoration: BoxDecoration(
          color: context.renk.kart,
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    );
  }
}
