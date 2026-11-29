import 'package:flutter/material.dart';

import 'package:pakar_mesin_avanza_k3/models/pakar_model.dart';

class GejalaCard extends StatelessWidget {
  final GejalaRule rule;
  final List<PilihanKeyakinan> pilihan;
  final double nilaiTerpilih;
  final ValueChanged<double> onChanged;

  const GejalaCard({
    super.key,
    required this.rule,
    required this.pilihan,
    required this.nilaiTerpilih,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final angka = rule.kode.replaceAll(RegExp(r'\D'), '');
    final nomor = angka.isEmpty ? rule.kode : angka.padLeft(2, '0');

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Container(
                  width: 34,
                  height: 34,
                  decoration: BoxDecoration(
                    color: cs.primary.withValues(alpha: 0.10),
                    borderRadius: BorderRadius.circular(9),
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    nomor,
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: cs.primary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    rule.pernyataan,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontSize: 15,
                      height: 1.35,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: pilihan.map((p) {
                final aktif = (p.nilai - nilaiTerpilih).abs() < 0.001;
                return AnimatedScale(
                  scale: aktif ? 1.03 : 1.0,
                  duration: const Duration(milliseconds: 160),
                  curve: Curves.easeOut,
                  child: ChoiceChip(
                    label: Text(
                      p.label,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight:
                            aktif ? FontWeight.w600 : FontWeight.w400,
                        color: aktif ? cs.onPrimary : cs.onSurface,
                      ),
                    ),
                    selected: aktif,
                    showCheckmark: false,
                    selectedColor: cs.primary,
                    backgroundColor: cs.surface,
                    side: BorderSide(
                      color: aktif ? cs.primary : cs.outline,
                      width: 1,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    onSelected: (_) => onChanged(p.nilai),
                  ),
                );
              }).toList(),
            ),
          ],
        ),
      ),
    );
  }
}
