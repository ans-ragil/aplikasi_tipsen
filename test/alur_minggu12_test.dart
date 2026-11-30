// Uji alur end-to-end Minggu 12 — Alur Bisnis Inti.
//
// Satu test menelusuri alur penuh: Login → Beranda (panduan langkah) →
// Riwayat → pencarian kata kunci → keadaan "tidak cocok" → kembali tampil.
// Jalankan: flutter test test/alur_minggu12_test.dart

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:aplikasi_tipsen/main.dart';

Future<void> bukaAplikasi(WidgetTester tester) async {
  tester.view.physicalSize = const Size(1100, 2000);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);

  SharedPreferences.setMockInitialValues(<String, Object>{});
  await tester.pumpWidget(const TipsenApp());
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 400));
}

void main() {
  testWidgets(
      'Alur penuh: login → panduan langkah di Beranda → Riwayat → '
      'cari kata kunci → tidak cocok → tampil lagi', (tester) async {
    await bukaAplikasi(tester);

    // ── Langkah 0 — login akun demo ──────────────────────────
    await tester.enterText(
        find.widgetWithText(TextFormField, 'Email Karyawan'),
        'anisa@tipsen.id');
    await tester.enterText(
        find.widgetWithText(TextFormField, 'Kata Sandi'), 'tipsen123');
    await tester.pump();
    await tester.tap(find.text('Masuk Sekarang'));
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pump(const Duration(milliseconds: 400));

    // ── Langkah 1 — Beranda memuat panduan langkah alur presensi ──
    // Pengguna langsung tahu langkah berikutnya (alur tidak buntu).
    expect(find.text('LANGKAH PRESENSI HARI INI'), findsOneWidget);

    // ── Langkah 2 — buka Riwayat dari kartu menu cepat ───────
    await tester.tap(find.text('Lihat catatan presensi dan status izin'));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Riwayat Presensi'), findsOneWidget);

    // ── Langkah 3 — pencarian kata kunci yang cocok ──────────
    // Seed berisi pengajuan "Izin Sakit" milik Anisa pada bulan berjalan.
    await tester.enterText(find.byType(TextField), 'sakit');
    await tester.pump();
    expect(find.text('Izin Sakit'), findsOneWidget);
    // Kartu presensi (keterangan tidak memuat "sakit") tersaring keluar.
    expect(find.text('Presensi di dalam radius kantor'), findsNothing);

    // ── Langkah 4 — kata kunci tidak cocok → pesan khusus ────
    await tester.enterText(find.byType(TextField), 'zzz-tidak-ada');
    await tester.pump();
    expect(find.text('Tidak ada catatan yang cocok'), findsOneWidget);

    // ── Langkah 5 — hapus kata kunci → daftar tampil kembali ─
    await tester.enterText(find.byType(TextField), '');
    await tester.pump();
    expect(find.text('Tidak ada catatan yang cocok'), findsNothing);
  });
}
