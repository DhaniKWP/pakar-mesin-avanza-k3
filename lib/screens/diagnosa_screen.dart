import 'package:flutter/material.dart';

import 'package:pakar_mesin_avanza_k3/data/database_helper.dart';
import 'package:pakar_mesin_avanza_k3/data/knowledge_base_k3.dart';
import 'package:pakar_mesin_avanza_k3/engine/certainty_factor_engine.dart';
import 'package:pakar_mesin_avanza_k3/models/pakar_model.dart';
import 'package:pakar_mesin_avanza_k3/screens/hasil_screen.dart';
import 'package:pakar_mesin_avanza_k3/widgets/gejala_card.dart';
import 'package:pakar_mesin_avanza_k3/widgets/section_header.dart';

class DiagnosaScreen extends StatefulWidget {
  /// Dipanggil saat tombol pindah tema ditekan.
  final VoidCallback onToggleTheme;

  const DiagnosaScreen({super.key, required this.onToggleTheme});

  @override
  State<DiagnosaScreen> createState() => _DiagnosaScreenState();
}

class _DiagnosaScreenState extends State<DiagnosaScreen> {
  late final Future<List<GejalaRule>> _futureRules;
  final Map<String, double> _jawaban = {};

  @override
  void initState() {
    super.initState();
    _futureRules = DatabaseHelper.instance.getRules();
  }

  Future<void> _hitung(List<GejalaRule> rules) async {
    final hasil = CertaintyFactorEngine.hitung(
      rules: rules,
      jawaban: _jawaban,
    );
    await Navigator.of(context).push<void>(
      MaterialPageRoute(builder: (_) => HasilScreen(hasil: hasil)),
    );
    if (!mounted) return;
    setState(_jawaban.clear); // reset setelah "Diagnosa Ulang"
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Pakar Mesin Avanza K3'),
        actions: [
          IconButton(
            tooltip: isDark ? 'Mode terang' : 'Mode gelap',
            icon: Icon(
              isDark ? Icons.light_mode_outlined : Icons.dark_mode_outlined,
            ),
            onPressed: widget.onToggleTheme,
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: FutureBuilder<List<GejalaRule>>(
        future: _futureRules,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError || !snapshot.hasData) {
            return const Center(child: Text('Gagal memuat data gejala.'));
          }
          final rules = snapshot.data!;
          final dijawab = _jawaban.values.where((nilai) => nilai > 0).length;
          final total = rules.length;
          final progres = total == 0 ? 0.0 : dijawab / total;

          return Column(
            children: [
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                  children: [
                    Text(
                      'Cek kesehatan mesin',
                      style: theme.textTheme.headlineMedium,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Pilih seberapa yakin Anda merasakan tiap kondisi berikut.',
                      style: theme.textTheme.bodyMedium,
                    ),
                    const SizedBox(height: 20),
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Icon(Icons.fact_check_outlined,
                                    size: 20, color: cs.primary),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Text(
                                    'Progres pemeriksaan',
                                    style: theme.textTheme.titleMedium
                                        ?.copyWith(fontSize: 15),
                                  ),
                                ),
                                Text(
                                  '$dijawab/$total',
                                  style: theme.textTheme.labelLarge?.copyWith(
                                    color: cs.primary,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(6),
                              child: LinearProgressIndicator(
                                value: progres,
                                minHeight: 8,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                    SectionHeader(
                      judul: 'Daftar gejala',
                      trailing: Text(
                        '$total pemeriksaan',
                        style: theme.textTheme.bodySmall,
                      ),
                    ),
                    const SizedBox(height: 8),
                    for (final rule in rules) ...[
                      GejalaCard(
                        rule: rule,
                        pilihan: kPilihanKeyakinan,
                        nilaiTerpilih: _jawaban[rule.kode] ?? 0.0,
                        onChanged: (nilai) =>
                            setState(() => _jawaban[rule.kode] = nilai),
                      ),
                      const SizedBox(height: 12),
                    ],
                  ],
                ),
              ),
              Container(
                decoration: BoxDecoration(
                  color: cs.surface,
                  border: Border(top: BorderSide(color: cs.outlineVariant)),
                ),
                padding: EdgeInsets.fromLTRB(
                  20,
                  12,
                  20,
                  12 + MediaQuery.viewPaddingOf(context).bottom,
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            '$dijawab dari $total gejala',
                            style: theme.textTheme.bodySmall,
                          ),
                          const SizedBox(height: 6),
                          LinearProgressIndicator(value: progres, minHeight: 5),
                        ],
                      ),
                    ),
                    const SizedBox(width: 16),
                    SizedBox(
                      width: 168,
                      child: FilledButton(
                        onPressed: () => _hitung(rules),
                        child: const Text('Hitung'),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
