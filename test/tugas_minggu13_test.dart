// Uji unit Minggu 13 — Pencarian, Filter Status & Responsif.
//
// Fokus: fungsi murni penyaring di lib/utils/filter_riwayat.dart
// (aturan pencarian ditulis sekali, dipakai halaman Riwayat).
// Jalankan: flutter test test/tugas_minggu13_test.dart

import 'package:flutter_test/flutter_test.dart';

import 'package:aplikasi_tipsen/models/models.dart';
import 'package:aplikasi_tipsen/utils/filter_riwayat.dart';

/// Tanggal acuan uji: 30 November 2026.
final _tgl = DateTime(2026, 11, 30);

PengajuanIzin _izin({
  String id = 'IZ-1',
  String jenis = 'Izin Sakit',
  String alasan = 'Demam dan sakit tenggorokan',
  StatusPengajuan status = StatusPengajuan.menunggu,
  String pemohon = 'Anisa',
  DateTime? mulai,
}) =>
    PengajuanIzin(
      id: id,
      jenis: jenis,
      tanggalMulai: mulai ?? _tgl,
      tanggalSelesai: mulai ?? _tgl,
      alasan: alasan,
      status: status,
      namaPemohon: pemohon,
      jabatanPemohon: 'Karyawan',
      diajukanPada: _tgl,
    );

Presensi _presensi({
  String id = 'P-1',
  StatusPresensi status = StatusPresensi.hadir,
  String lokasi = 'Kantor Pusat',
  String? keterangan,
}) =>
    Presensi(
      id: id,
      tanggal: _tgl,
      status: status,
      lokasiNama: lokasi,
      jarakMeter: 9,
      dalamRadius: true,
      clockIn: '07:58',
      clockOut: '17:02',
      selfie: true,
      keterangan: keterangan ?? 'Presensi di dalam radius kantor',
    );

void main() {
  final pengajuanUji = [
    _izin(id: 'IZ-1', jenis: 'Izin Sakit', status: StatusPengajuan.menunggu),
    _izin(
        id: 'IZ-2',
        jenis: 'Cuti Tahunan',
        alasan: 'Acara pernikahan keluarga',
        status: StatusPengajuan.disetujui),
    _izin(
        id: 'IZ-3',
        jenis: 'Izin Keperluan Pribadi',
        alasan: 'Mengurus dokumen kependudukan',
        status: StatusPengajuan.ditolak),
  ];

  // ── Pencarian kata kunci ───────────────────────────────────
  test('Kasus 1 — Kata kunci cocok JENIS, tanpa peduli huruf besar/kecil',
      () {
    final hasil =
        saringPengajuan(pengajuanUji, kataKunci: 'sakit');
    expect(hasil.map((p) => p.id), ['IZ-1']);
  });

  test('Kasus 2 — Spasi berlebih & HURUF BESAR tetap cocok', () {
    final hasil =
        saringPengajuan(pengajuanUji, kataKunci: '  SAKIT  ');
    expect(hasil.map((p) => p.id), ['IZ-1']);
  });

  test('Kasus 3 — Kata kunci cocok ALASAN (field kedua)', () {
    final hasil = saringPengajuan(pengajuanUji, kataKunci: 'pernikahan');
    expect(hasil.map((p) => p.id), ['IZ-2']);
  });

  test('Kasus 4 — Kata kunci cocok TANGGAL (nama bulan dan bentuk ISO)', () {
    expect(saringPengajuan(pengajuanUji, kataKunci: 'nov').length, 3);
    expect(
        saringPengajuan(pengajuanUji, kataKunci: '2026-11').length, 3);
    // Bulan lain tidak cocok.
    expect(saringPengajuan(pengajuanUji, kataKunci: 'januari'), isEmpty);
  });

  test('Kasus 5 — Presensi dicari berdasarkan LOKASI dan keterangan', () {
    final presensi = [
      _presensi(id: 'P-1', lokasi: 'Kantor Pusat'),
      _presensi(
          id: 'P-2',
          status: StatusPresensi.wfh,
          lokasi: 'WFH — Jl. Pandanaran',
          keterangan: 'WFH — 8,2 km dari kantor'),
    ];
    expect(saringPresensi(presensi, kataKunci: 'pandanaran').map((p) => p.id),
        ['P-2']);
    expect(saringPresensi(presensi, kataKunci: 'pusat').map((p) => p.id),
        ['P-1']);
  });

  // ── Filter status ──────────────────────────────────────────
  test('Kasus 6 — Filter status Disetujui hanya mengembalikan yang disetujui',
      () {
    final hasil = saringPengajuan(pengajuanUji, status: 'Disetujui');
    expect(hasil.map((p) => p.id), ['IZ-2']);
  });

  test('Kasus 7 — Gabungan kata kunci + status memakai IRISAN (dan)', () {
    final hasil = saringPengajuan(pengajuanUji,
        kataKunci: 'sakit', status: 'Ditolak');
    expect(hasil, isEmpty); // "sakit" ada, tapi statusnya Menunggu.
    final cocok = saringPengajuan(pengajuanUji,
        kataKunci: 'sakit', status: 'Menunggu');
    expect(cocok.map((p) => p.id), ['IZ-1']);
  });

  // ── Jumlah per status ──────────────────────────────────────
  test('Kasus 8 — hitungStatusPengajuan menghitung tiap status + total', () {
    final jumlah = hitungStatusPengajuan(pengajuanUji);
    expect(jumlah['Menunggu'], 1);
    expect(jumlah['Disetujui'], 1);
    expect(jumlah['Ditolak'], 1);
    expect(jumlah['total'], 3);
  });

  test(
      'Kasus 9 — Jumlah chip tetap dihitung dari data lengkap walau hasil '
      'saring kosong', () {
    final hasil = saringPengajuan(pengajuanUji,
        kataKunci: 'zzz-tidak-ada', status: 'Menunggu');
    expect(hasil, isEmpty);
    // Angka pada chip tetap dari daftar lengkap:
    final jumlah = hitungStatusPengajuan(pengajuanUji);
    expect(jumlah['total'], 3);
  });

  // ── Keadaan kosong ─────────────────────────────────────────
  test('Kasus 10 — filterAktif membedakan "belum ada data" vs "tidak cocok"',
      () {
    // Tanpa kata kunci & status Semua → filter tidak aktif → pesan
    // "belum ada data".
    expect(filterAktif(), isFalse);
    expect(filterAktif(kataKunci: '   '), isFalse);
    // Ada kata kunci → filter aktif → bila hasil kosong berarti
    // "tidak ada yang cocok".
    expect(filterAktif(kataKunci: 'sakit'), isTrue);
    expect(filterAktif(status: 'Ditolak'), isTrue);
  });

  test('Kasus 11 — Kata kunci kosong mengembalikan seluruh daftar', () {
    expect(saringPengajuan(pengajuanUji, kataKunci: '').length, 3);
    expect(saringPresensi(
        [_presensi(), _presensi(id: 'P-2')], kataKunci: '').length,
        2);
  });
}
