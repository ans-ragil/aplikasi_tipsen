import '../models/models.dart';

// ═══════════════════════════════════════════════════════════════
// PENYARING RIWAYAT (Minggu 13 — Pencarian & Filter)
//
// Fungsi MURNI (pure function): tidak menyentuh widget maupun layanan,
// mudah diuji unit test, dan aturan pencarian hanya ditulis sekali
// untuk dipakai di halaman Riwayat maupun halaman lain.
// Pencarian dilakukan di Dart (in-memory) — sesuai materi Minggu 13,
// selama daftar masih kecil penyaringan di klien lebih murah daripada
// query Firestore yang menuntut indeks.
// ═══════════════════════════════════════════════════════════════

/// Pilihan chip "Semua" pada filter status.
const String statusSemua = 'Semua';

/// Daftar label chip status pengajuan (urutan tampil di Riwayat).
const List<String> statusPengajuanTersedia = [
  statusSemua,
  'Menunggu',
  'Disetujui',
  'Ditolak',
];

/// Normalisasi kata kunci: buang spasi di awal/akhir dan ubah ke huruf
/// kecil, sehingga "  SAKIT " dan "sakit" dianggap sama.
String normalisasiKataKunci(String kata) => kata.trim().toLowerCase();

/// Apakah salah satu [field] memuat kata kunci?
///
/// Pencarian multi-field TANPA membedakan huruf besar/kecil dan TANPA
/// sensitif terhadap spasi berlebih. Kata kunci kosong selalu cocok
/// (artinya: tidak ada penyaringan kata kunci).
bool cocokKataKunci(String kata, Iterable<String> field) {
  final kunci = normalisasiKataKunci(kata);
  if (kunci.isEmpty) return true;
  return field.any((f) => f.toLowerCase().contains(kunci));
}

/// Kunci tanggal untuk pencarian: memuat nama bulan pendek Indonesia
/// ("30 Nov 2026") dan bentuk ISO ("2026-11-30") sehingga pengguna bisa
/// mencari dengan mengetik "nov" maupun "2026-11".
List<String> kunciTanggal(DateTime d) => [
      '${d.day} ${namaBulanPendek[d.month]} ${d.year}',
      '${d.year}-${d.month.toString().padLeft(2, '0')}',
    ];

/// Saring catatan presensi berdasarkan kata kunci.
/// Field yang dicari: lokasi, keterangan, status, dan tanggal.
List<Presensi> saringPresensi(
  List<Presensi> daftar, {
  String kataKunci = '',
}) {
  return daftar
      .where((p) => cocokKataKunci(kataKunci, [
            p.lokasiNama,
            p.keterangan ?? '',
            p.status.label,
            ...kunciTanggal(p.tanggal),
          ]))
      .toList();
}

/// Saring pengajuan izin berdasarkan kata kunci DAN status.
///
/// - [status] memakai label tampilan ('Menunggu'/'Disetujui'/'Ditolak')
///   atau [statusSemua] untuk tanpa filter status.
/// - Field kata kunci: jenis, alasan, pemohon, status, dan tanggal.
List<PengajuanIzin> saringPengajuan(
  List<PengajuanIzin> daftar, {
  String kataKunci = '',
  String status = statusSemua,
}) {
  return daftar.where((p) {
    final cocokStatus = status == statusSemua || p.status.label == status;
    if (!cocokStatus) return false;
    return cocokKataKunci(kataKunci, [
      p.jenis,
      p.alasan,
      p.namaPemohon ?? '',
      p.status.label,
      ...kunciTanggal(p.tanggalMulai),
    ]);
  }).toList();
}

/// Hitung jumlah pengajuan per status dari [daftar] LENGKAP
/// (sebelum disaring kata kunci) — jumlah pada chip harus tetap
/// stabil meskipun tampilan sedang disaring.
///
/// Mengembalikan map berisi 'Menunggu', 'Disetujui', 'Ditolak', dan
/// 'total' (jumlah seluruh pengajuan).
Map<String, int> hitungStatusPengajuan(List<PengajuanIzin> daftar) {
  final hasil = <String, int>{
    'Menunggu': 0,
    'Disetujui': 0,
    'Ditolak': 0,
  };
  for (final p in daftar) {
    final k = p.status.label;
    hasil[k] = (hasil[k] ?? 0) + 1;
  }
  hasil['total'] = daftar.length;
  return hasil;
}

/// Apakah ada filter yang sedang aktif? Dipakai untuk membedakan pesan
/// keadaan kosong: "belum ada data" vs "tidak ada yang cocok".
bool filterAktif({String kataKunci = '', String status = statusSemua}) =>
    normalisasiKataKunci(kataKunci).isNotEmpty || status != statusSemua;
