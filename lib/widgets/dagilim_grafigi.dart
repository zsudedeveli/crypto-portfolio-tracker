// Portföy dağılımı için pasta (halka) grafik ve renkli açıklama listesi.
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

import '../theme/app_renkleri.dart';

/// Grafik dilimlerinin renkleri; tema ile uyumlu, birbirinden ayırt edilir.
const dilimRenkleri = [
  Renk.altin,
  Color(0xFF34D399),
  Color(0xFFFCD34D),
  Color(0xFFA7F3D0),
  Color(0xFF10B981),
];

/// "Diğer" diliminin rengi.
const digerRengi = Color(0xFF4A7A6A);

/// İlk [enFazla] kalemi bırakır, kalanları "Diğer" adıyla toplar.
/// Böylece pasta grafik çok parçaya bölünüp okunmaz hale gelmez.
List<MapEntry<String, double>> digerleriBirlestir(
  List<MapEntry<String, double>> sirali, {
  int enFazla = 5,
}) {
  if (sirali.length <= enFazla) return sirali;
  final kalan = sirali.skip(enFazla - 1).fold(0.0, (t, e) => t + e.value);
  return [...sirali.take(enFazla - 1), MapEntry('Diğer', kalan)];
}

class DagilimGrafigi extends StatelessWidget {
  const DagilimGrafigi({super.key, required this.kalemler});

  /// Büyükten küçüğe sıralı (ad, değer) listesi.
  final List<MapEntry<String, double>> kalemler;

  Color _renk(int i, String ad) =>
      ad == 'Diğer' ? digerRengi : dilimRenkleri[i % dilimRenkleri.length];

  @override
  Widget build(BuildContext context) {
    final liste = digerleriBirlestir(kalemler);
    final toplam = liste.fold(0.0, (t, e) => t + e.value);

    return Row(
      children: [
        SizedBox(
          width: 120,
          height: 120,
          child: PieChart(
            PieChartData(
              sectionsSpace: 2,
              centerSpaceRadius: 30,
              sections: [
                for (var i = 0; i < liste.length; i++)
                  PieChartSectionData(
                    value: liste[i].value,
                    color: _renk(i, liste[i].key),
                    radius: 28,
                    showTitle: false,
                  ),
              ],
            ),
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (var i = 0; i < liste.length; i++)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 3),
                  child: Row(
                    children: [
                      Container(
                        width: 10,
                        height: 10,
                        decoration: BoxDecoration(
                          color: _renk(i, liste[i].key),
                          borderRadius: BorderRadius.circular(3),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          liste[i].key,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 12,
                            color: Renk.baslik,
                          ),
                        ),
                      ),
                      Text(
                        toplam > 0
                            ? '%${(liste[i].value / toplam * 100).toStringAsFixed(1).replaceAll('.', ',')}'
                            : '—',
                        style: const TextStyle(fontSize: 12, color: Renk.yazi),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}
