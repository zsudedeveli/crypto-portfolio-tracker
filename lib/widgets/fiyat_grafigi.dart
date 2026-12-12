// fl_chart ile çizgi grafik. Yalnızca geçmiş fiyatları gösterir;
// tahmin ya da sinyal çizgisi yoktur.
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

import '../models/piyasa.dart';
import '../theme/app_renkleri.dart';
import '../utils/bicim.dart';

class FiyatGrafigi extends StatelessWidget {
  const FiyatGrafigi({super.key, required this.noktalar, this.bicim});

  final List<GrafikNoktasi> noktalar;

  /// Değerin yazılış biçimi (varsayılan ₺).
  final String Function(double)? bicim;

  @override
  Widget build(BuildContext context) {
    if (noktalar.length < 2) {
      return SizedBox(
        height: 200,
        child: Center(
          child: Text(
            'Bu aralık için yeterli veri yok',
            style: TextStyle(color: context.renk.soluk, fontSize: 12),
          ),
        ),
      );
    }

    final noktaListesi = [
      for (var i = 0; i < noktalar.length; i++)
        FlSpot(i.toDouble(), noktalar[i].fiyat),
    ];
    final fiyatlar = noktalar.map((n) => n.fiyat);
    final enDusuk = fiyatlar.reduce((a, b) => a < b ? a : b);
    final enYuksek = fiyatlar.reduce((a, b) => a > b ? a : b);
    final pay = (enYuksek - enDusuk) * 0.08;
    final yukseldi = noktalar.last.fiyat >= noktalar.first.fiyat;
    final renk = yukseldi ? context.renk.kar : context.renk.zarar;

    return SizedBox(
      height: 200,
      child: LineChart(
        LineChartData(
          minY: enDusuk - pay,
          maxY: enYuksek + pay,
          gridData: const FlGridData(show: false),
          borderData: FlBorderData(show: false),
          titlesData: const FlTitlesData(show: false),
          lineTouchData: LineTouchData(
            touchTooltipData: LineTouchTooltipData(
              getTooltipColor: (_) => context.renk.arkaPlan,
              fitInsideHorizontally: true,
              getTooltipItems: (dokunulan) => [
                for (final d in dokunulan)
                  LineTooltipItem(
                    '${(bicim ?? tlFormat)(d.y)}\n${tarihYazi(noktalar[d.x.toInt()].zaman)}',
                    TextStyle(color: context.renk.baslik, fontSize: 11),
                  ),
              ],
            ),
          ),
          lineBarsData: [
            LineChartBarData(
              spots: noktaListesi,
              isCurved: false,
              color: renk,
              barWidth: 2,
              dotData: const FlDotData(show: false),
              belowBarData: BarAreaData(
                show: true,
                color: renk.withValues(alpha: 0.12),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
