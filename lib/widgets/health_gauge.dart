import 'package:flutter/material.dart';
import 'package:percent_indicator/circular_percent_indicator.dart';

import 'package:pakar_mesin_avanza_k3/theme/app_theme.dart';

class HealthGauge extends StatelessWidget {
  final double persentase;

  const HealthGauge({super.key, required this.persentase});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final warna = AppTheme.warnaKesehatan(context, persentase);
    final nilai = persentase.clamp(0.0, 100.0);

    return CircularPercentIndicator(
      radius: 78,
      lineWidth: 10,
      percent: nilai / 100,
      animation: true,
      animationDuration: 900,
      progressColor: warna,
      backgroundColor: cs.outline.withValues(alpha: 0.6),
      circularStrokeCap: CircularStrokeCap.round,
      center: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            '${nilai.toStringAsFixed(0)}%',
            style: theme.textTheme.displaySmall?.copyWith(
              color: warna,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 2),
          Text('kesehatan', style: theme.textTheme.bodySmall),
        ],
      ),
    );
  }
}
