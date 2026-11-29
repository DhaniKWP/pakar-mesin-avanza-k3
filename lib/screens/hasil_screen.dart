import 'package:flutter/material.dart';

import 'package:pakar_mesin_avanza_k3/data/database_helper.dart';
import 'package:pakar_mesin_avanza_k3/models/pakar_model.dart';
import 'package:pakar_mesin_avanza_k3/theme/app_theme.dart';
import 'package:pakar_mesin_avanza_k3/widgets/health_gauge.dart';
import 'package:pakar_mesin_avanza_k3/widgets/section_header.dart';

class HasilScreen extends StatefulWidget {
  final HasilDiagnosa hasil;

  const HasilScreen({super.key, required this.hasil});

  @override
  State<HasilScreen> createState() => _HasilScreenState();
}

class _HasilScreenState extends State<HasilScreen> {
  bool _tersimpan = false;

  @override
  void initState() {
    super.initState();
    _simpan();
  }

  Future<void> _simpan() async {
    try {
      await DatabaseHelper.instance.simpanRiwayat(widget.hasil);
      if (mounted) setState(() => _tersimpan = true);
    } catch (_) {
      // Gagal menyimpan tidak boleh mengganggu tampilan hasil.
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final hasil = widget.hasil;
    final persen = hasil.persentaseKesehatan;
    final warna = AppTheme.warnaKesehatan(context, persen);

    return Scaffold(
      appBar: AppBar(title: const Text('Hasil Diagnosa')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
              child: Column(
                children: [
                  HealthGauge(persentase: persen),
                  const SizedBox(height: 16),
                  Text(
                    hasil.status,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: warna,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 14),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      _meta(context, Icons.fact_check_outlined,
                          '${hasil.gejalaTerpilih.length} gejala'),
                      const SizedBox(width: 20),
                      _meta(context, Icons.lightbulb_outline,
                          '${hasil.saran.length} saran'),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),

          SectionHeader(judul: 'Gejala yang dipilih'),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: hasil.gejalaTerpilih.isEmpty
                  ? Text('Tidak ada gejala yang dipilih.',
                      style: theme.textTheme.bodyMedium)
                  : Column(
                      children: [
                        for (var i = 0;
                            i < hasil.gejalaTerpilih.length;
                            i++) ...[
                          if (i > 0) const Divider(height: 20),
                          Row(
                            children: [
                              Container(
                                width: 30,
                                height: 30,
                                decoration: BoxDecoration(
                                  color: cs.primary.withValues(alpha: 0.10),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                alignment: Alignment.center,
                                child: Text(
                                  _nomor(hasil.gejalaTerpilih[i].kode),
                                  style: theme.textTheme.labelMedium?.copyWith(
                                    color: cs.primary,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  hasil.gejalaTerpilih[i].pernyataan,
                                  style: theme.textTheme.bodyMedium,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Text(
                                hasil.gejalaTerpilih[i].label,
                                style: theme.textTheme.labelMedium?.copyWith(
                                  color: cs.primary,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ],
                    ),
            ),
          ),
          const SizedBox(height: 20),

          SectionHeader(judul: 'Saran pengecekan'),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (final s in hasil.saran)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Padding(
                            padding: const EdgeInsets.only(top: 2),
                            child: Icon(Icons.check_circle_outline,
                                size: 18, color: cs.primary),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(s, style: theme.textTheme.bodyMedium),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),

          if (_tersimpan)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Text(
                'Hasil tersimpan di riwayat.',
                textAlign: TextAlign.center,
                style: theme.textTheme.bodySmall,
              ),
            ),
          const SizedBox(height: 4),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Diagnosa Ulang'),
          ),
        ],
      ),
    );
  }

  Widget _meta(BuildContext context, IconData icon, String teks) => Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: Theme.of(context).colorScheme.primary),
          const SizedBox(width: 6),
          Text(teks, style: Theme.of(context).textTheme.bodySmall),
        ],
      );

  String _nomor(String kode) {
    final angka = kode.replaceAll(RegExp(r'\D'), '');
    return angka.isEmpty ? kode : angka.padLeft(2, '0');
  }
}
