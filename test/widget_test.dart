import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:pakar_mesin_avanza_k3/data/knowledge_base_k3.dart';
import 'package:pakar_mesin_avanza_k3/models/pakar_model.dart';
import 'package:pakar_mesin_avanza_k3/theme/app_theme.dart';
import 'package:pakar_mesin_avanza_k3/widgets/gejala_card.dart';
import 'package:pakar_mesin_avanza_k3/widgets/section_header.dart';

void main() {
  testWidgets('GejalaCard menampilkan nomor dan pilihan keyakinan',
      (WidgetTester tester) async {
    const rule = GejalaRule(
      kode: 'R01',
      pernyataan: 'Mesin sulit dihidupkan saat pagi hari.',
      cfPakar: 0.5,
      saran: 'Periksa aki dan busi.',
    );

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: const Scaffold(
          body: GejalaCard(
            rule: rule,
            pilihan: kPilihanKeyakinan,
            nilaiTerpilih: 0.0,
            onChanged: _tidakAksi,
          ),
        ),
      ),
    );

    expect(find.text('01'), findsOneWidget);
    expect(find.text('Mesin sulit dihidupkan saat pagi hari.'), findsOneWidget);
    expect(find.text('Sangat yakin'), findsOneWidget);
  });

  testWidgets('SectionHeader menampilkan judul dan trailing',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: const Scaffold(
          body: SectionHeader(judul: 'Daftar gejala', trailing: Text('8')),
        ),
      ),
    );

    expect(find.text('Daftar gejala'), findsOneWidget);
    expect(find.text('8'), findsOneWidget);
  });
}

void _tidakAksi(double _) {}
