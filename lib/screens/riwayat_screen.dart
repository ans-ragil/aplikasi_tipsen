import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/csv.dart';
import '../core/theme.dart';
import '../core/widgets.dart';
import '../models/models.dart';
import '../state/app_state.dart';
import '../utils/filter_riwayat.dart';
import 'detail_pengajuan_screen.dart';
import 'detail_presensi_screen.dart';
import 'shell_screen.dart';

/// Satu baris gabungan pada daftar riwayat (presensi atau pengajuan izin).
class _Entri {
  _Entri.presensi(Presensi p)
      : presensi = p,
        pengajuan = null,
        tanggal = p.tanggal;
  _Entri.izin(PengajuanIzin p)
      : presensi = null,
        pengajuan = p,
        tanggal = p.tanggalMulai;

  final Presensi? presensi;
  final PengajuanIzin? pengajuan;
  final DateTime tanggal;
}

/// Halaman Riwayat: filter periode bulan + filter status + daftar + unduh CSV.
class RiwayatScreen extends StatefulWidget {
  const RiwayatScreen({super.key, this.filterAwal = RiwayatFilter.semua});

  final RiwayatFilter filterAwal;

  @override
  State<RiwayatScreen> createState() => _RiwayatScreenState();
}

class _RiwayatScreenState extends State<RiwayatScreen> {
  late RiwayatFilter _filter = widget.filterAwal;

  /// null = semua periode.
  DateTime? _periode = DateTime(DateTime.now().year, DateTime.now().month);

  /// Kata kunci pencarian (Minggu 13) — jenis, alasan, lokasi, tanggal.
  final TextEditingController _kataKunci = TextEditingController();

  /// Filter status pengajuan aktif (chip 'Semua'/'Menunggu'/…).
  String _status = statusSemua;

  @override
  void dispose() {
    _kataKunci.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();

    // Minggu 13 — jumlah chip dihitung dari data LENGKAP (tab + periode)
    // sebelum disaring kata kunci, sehingga angka chip tetap stabil.
    final entriMentah = _susunEntri(app);
    final entri = _terapkanFilter(entriMentah);
    final adaFilter = filterAktif(
        kataKunci: _kataKunci.text, status: _status);
    final jumlahStatus = hitungStatusPengajuan([
      for (final e in entriMentah)
        if (e.pengajuan != null) e.pengajuan!,
    ]);

    final (judul, subjudul) = switch (_filter) {
      RiwayatFilter.semua => (
          'Riwayat Presensi',
          'Semua aktivitas kehadiran dan pengajuan Anda.'
        ),
      RiwayatFilter.hadir => (
          'Riwayat Kehadiran',
          'Catatan presensi yang sudah tercatat.'
        ),
      RiwayatFilter.izin => (
          'Riwayat Izin & Cuti',
          'Pengajuan izin beserta status persetujuannya.'
        ),
    };

    final totalMenit = entri.fold<int>(
        0, (t, e) => t + (e.presensi?.durasiMenit ?? 0));

    // ── Kepala halaman ───────────────────────────────────────
    final kepala = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(judul,
            style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
        const SizedBox(height: 4),
        Text(subjudul,
            style: const TextStyle(fontSize: 12, color: T.textSecondary)),
      ],
    );

    // ── Pemilih periode ──────────────────────────────────────
    final periodeCard = AppCard(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      onTap: () => _pilihPeriode(context),
      child: Row(
        children: [
          const Icon(Icons.calendar_month_rounded,
              size: 18, color: T.accent),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Periode',
                    style: TextStyle(fontSize: 10.5, color: T.textSecondary)),
                const SizedBox(height: 2),
                Text(
                  _periode == null ? 'Semua periode' : bulanTahun(_periode!),
                  style: const TextStyle(
                      fontSize: 13, fontWeight: FontWeight.w700),
                ),
              ],
            ),
          ),
          Text('${entri.length} catatan',
              style:
                  const TextStyle(fontSize: 11.5, color: T.textSecondary)),
          const SizedBox(width: 6),
          const Icon(Icons.expand_more_rounded, size: 20, color: T.textMuted),
        ],
      ),
    );

    // ── Ringkasan periode ────────────────────────────────────
    final ringkasan = Row(
      children: [
        Expanded(
          child: _RingkasanKecil(
            ikon: Icons.event_available_rounded,
            label: 'Catatan presensi',
            nilai: '${entri.where((e) => e.presensi != null).length} hari',
            warna: T.green,
            bg: T.greenBg,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _RingkasanKecil(
            ikon: Icons.timer_outlined,
            label: 'Total jam kerja',
            nilai: totalMenit == 0 ? '—' : durasiLabel(totalMenit),
            warna: T.accent,
            bg: T.blueBg,
          ),
        ),
      ],
    );

    // ── Filter tab ───────────────────────────────────────────
    final tabFilter = Row(
      children: [
        _TabFilter(
          label: 'Semua',
          aktif: _filter == RiwayatFilter.semua,
          onTap: () => setState(() => _filter = RiwayatFilter.semua),
        ),
        const SizedBox(width: 8),
        _TabFilter(
          label: 'Hadir',
          aktif: _filter == RiwayatFilter.hadir,
          onTap: () => setState(() => _filter = RiwayatFilter.hadir),
        ),
        const SizedBox(width: 8),
        _TabFilter(
          label: 'Izin',
          aktif: _filter == RiwayatFilter.izin,
          onTap: () => setState(() => _filter = RiwayatFilter.izin),
        ),
      ],
    );

    // ── Bilah pencarian (Minggu 13) ──────────────────────────
    final bilahCari = TextField(
      controller: _kataKunci,
      onChanged: (_) => setState(() {}),
      textInputAction: TextInputAction.search,
      style: const TextStyle(fontSize: 12.5),
      decoration: InputDecoration(
        hintText: 'Cari jenis, alasan, lokasi, atau tanggal…',
        hintStyle: const TextStyle(fontSize: 12, color: T.textMuted),
        prefixIcon:
            const Icon(Icons.search_rounded, size: 20, color: T.textMuted),
        suffixIcon: _kataKunci.text.isEmpty
            ? null
            : IconButton(
                icon: const Icon(Icons.close_rounded,
                    size: 18, color: T.textMuted),
                onPressed: () {
                  setState(() => _kataKunci.clear());
                },
              ),
        isDense: true,
        filled: true,
        fillColor: T.card,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
        border: _garis(T.border),
        enabledBorder: _garis(T.border),
        focusedBorder: _garis(T.accent),
      ),
    );

    // ── Chip status berjumlah (Minggu 13) ────────────────────
    // Jumlah dihitung dari data lengkap; chip hanya menyaring tampilan.
    final chipsStatus = Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final s in statusPengajuanTersedia)
          FilterChip(
            label: Text(
              '$s (${s == statusSemua
                  ? (jumlahStatus['total'] ?? 0)
                  : (jumlahStatus[s] ?? 0)})',
            ),
            selected: _status == s,
            showCheckmark: false,
            visualDensity: VisualDensity.compact,
            labelStyle: TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w700,
              color: _status == s ? Colors.white : T.textSecondary,
            ),
            selectedColor: T.navy,
            backgroundColor: T.card,
            checkmarkColor: Colors.white,
            side: BorderSide(color: _status == s ? T.navy : T.border),
            onSelected: (_) => setState(() => _status = s),
          ),
      ],
    );

    // ── Daftar / keadaan kosong ──────────────────────────────
    // Minggu 13 — satu pohon widget, dua tata letak: ListView satu kolom
    // di ponsel, GridView dua kolom (tinggi kartu dipatok mainAxisExtent)
    // bila lebar kontainernya ≥ 860 px.
    Widget bangunDaftar() {
      if (entri.isEmpty) {
        return _KeadaanKosong(
            filter: _filter, adaData: entriMentah.isNotEmpty, adaFilter: adaFilter);
      }
      return LayoutBuilder(
        builder: (context, c) {
          if (c.maxWidth >= 860) {
            return GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                mainAxisExtent: 74, // tinggi kartu dipatok — anti overflow
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
              ),
              itemCount: entri.length,
              itemBuilder: (context, i) => _kartuEntri(entri[i]),
            );
          }
          return Column(
            children: [
              for (final e in entri)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: _kartuEntri(e),
                ),
            ],
          );
        },
      );
    }

    final daftarKonten = bangunDaftar();

    // ── Ekspor ───────────────────────────────────────────────
    final aksiEkspor = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppButton(
          label: 'Unduh Riwayat (CSV)',
          icon: Icons.download_rounded,
          variant: AppButtonVariant.secondary,
          onPressed: entri.isEmpty ? null : () => _unduh(app, entri),
        ),
        const SizedBox(height: 6),
        const Text(
          'Berkas CSV dapat dibuka di Excel atau Google Sheets.',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 10.5, color: T.textMuted),
        ),
      ],
    );

    return LayoutBuilder(
      builder: (context, c) {
        final web = c.maxWidth >= lebarWeb;

        // Web: daftar di kiri, ringkasan + ekspor menempel di kanan.
        if (web) {
          return SingleChildScrollView(
            padding: paddingHalaman(c.maxWidth),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                kepala,
                const SizedBox(height: 16),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      flex: 3,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          periodeCard,
                          const SizedBox(height: 12),
                          bilahCari,
                          const SizedBox(height: 10),
                          if (_filter != RiwayatFilter.hadir) ...[
                            chipsStatus,
                            const SizedBox(height: 10),
                          ],
                          tabFilter,
                          const SizedBox(height: 14),
                          daftarKonten,
                        ],
                      ),
                    ),
                    const SizedBox(width: 18),
                    Expanded(
                      flex: 2,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          const SectionLabel('Ringkasan Periode'),
                          const SizedBox(height: 8),
                          ringkasan,
                          const SizedBox(height: 16),
                          aksiEkspor,
                          const SizedBox(height: 18),
                          const _KeteranganStatus(),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          );
        }

        return SingleChildScrollView(
          padding: paddingHalaman(c.maxWidth),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              kepala,
              const SizedBox(height: 14),
              periodeCard,
              const SizedBox(height: 10),
              bilahCari,
              const SizedBox(height: 10),
              if (_filter != RiwayatFilter.hadir) ...[
                chipsStatus,
                const SizedBox(height: 10),
              ],
              ringkasan,
              const SizedBox(height: 12),
              tabFilter,
              const SizedBox(height: 14),
              daftarKonten,
              const SizedBox(height: 10),
              aksiEkspor,
            ],
          ),
        );
      },
    );
  }

  // ── Susun data ─────────────────────────────────────────────
  List<_Entri> _susunEntri(AppState app) {
    final list = <_Entri>[];
    bool cocok(DateTime d) =>
        _periode == null ||
        (d.year == _periode!.year && d.month == _periode!.month);

    switch (_filter) {
      case RiwayatFilter.semua:
        list.addAll(app.riwayat.where((r) => cocok(r.tanggal)).map(_Entri.presensi));
        list.addAll(app
            .pengajuanSaya()
            .where((p) => cocok(p.tanggalMulai))
            .map(_Entri.izin));
      case RiwayatFilter.hadir:
        list.addAll(app.riwayat.where((r) => cocok(r.tanggal)).map(_Entri.presensi));
      case RiwayatFilter.izin:
        list.addAll(app
            .pengajuanSaya()
            .where((p) => cocok(p.tanggalMulai))
            .map(_Entri.izin));
    }
    list.sort((a, b) => b.tanggal.compareTo(a.tanggal));
    return list;
  }

  /// Terapkan kata kunci + chip status (Minggu 13) pada hasil tab & periode.
  /// Fungsi penyaring murni di `lib/utils/filter_riwayat.dart` dipakai di sini
  /// sehingga aturan pencarian hanya ditulis sekali dan mudah diuji unit test.
  List<_Entri> _terapkanFilter(List<_Entri> entri) {
    final kata = _kataKunci.text;
    if (!filterAktif(kataKunci: kata, status: _status)) return entri;
    return entri.where((e) {
      if (e.presensi != null) {
        return saringPresensi([e.presensi!], kataKunci: kata).isNotEmpty;
      }
      return saringPengajuan([e.pengajuan!],
              kataKunci: kata, status: _status)
          .isNotEmpty;
    }).toList();
  }

  /// Kartu satu entri (presensi atau pengajuan) — dipakai ListView maupun
  /// GridView dua kolom.
  Widget _kartuEntri(_Entri e) => e.presensi != null
      ? _ItemPresensi(
          presensi: e.presensi!,
          onTap: () => Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) => DetailPresensiScreen(presensi: e.presensi!),
            ),
          ),
        )
      : _ItemIzin(
          pengajuan: e.pengajuan!,
          onTap: () => Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) => DetailPengajuanScreen(pengajuan: e.pengajuan!),
            ),
          ),
        );

  OutlineInputBorder _garis(Color warna) => OutlineInputBorder(
        borderRadius: BorderRadius.circular(T.rMd),
        borderSide: BorderSide(color: warna),
      );

  // ── Aksi ───────────────────────────────────────────────────
  Future<void> _pilihPeriode(BuildContext context) async {
    final app = context.read<AppState>();
    final now = DateTime.now();
    final opsi = <DateTime?>[null];
    for (var i = 0; i < 12; i++) {
      opsi.add(DateTime(now.year, now.month - i));
    }
    // Sertakan bulan dari data bila lebih lama dari 12 bulan.
    for (final r in app.riwayat) {
      final b = DateTime(r.tanggal.year, r.tanggal.month);
      if (!opsi.any((o) => o != null && o.year == b.year && o.month == b.month)) {
        opsi.add(b);
      }
    }
    opsi.sort((a, b) {
      if (a == null) return -1;
      if (b == null) return 1;
      return b.compareTo(a);
    });

    final hasil = await showModalBottomSheet<Object?>(
      context: context,
      backgroundColor: T.card,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(T.rXl)),
      ),
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Padding(
              padding: EdgeInsets.fromLTRB(18, 16, 18, 6),
              child: Row(
                children: [
                  Icon(Icons.calendar_month_rounded, size: 18, color: T.accent),
                  SizedBox(width: 8),
                  Text('Pilih Periode',
                      style: TextStyle(
                          fontSize: 14, fontWeight: FontWeight.w800)),
                ],
              ),
            ),
            Flexible(
              child: ListView(
                shrinkWrap: true,
                padding: const EdgeInsets.symmetric(vertical: 6),
                children: [
                  for (final o in opsi)
                    ListTile(
                      dense: true,
                      title: Text(
                        o == null ? 'Semua periode' : bulanTahun(o),
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: _sama(o, _periode)
                              ? FontWeight.w800
                              : FontWeight.w500,
                          color: _sama(o, _periode) ? T.accent : T.text,
                        ),
                      ),
                      trailing: _sama(o, _periode)
                          ? const Icon(Icons.check_rounded,
                              size: 18, color: T.accent)
                          : null,
                      onTap: () => Navigator.of(ctx).pop(o ?? 'semua'),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );

    if (hasil == null) return;
    setState(() {
      _periode = hasil == 'semua' ? null : hasil as DateTime;
    });
  }

  bool _sama(DateTime? a, DateTime? b) {
    if (a == null && b == null) return true;
    if (a == null || b == null) return false;
    return a.year == b.year && a.month == b.month;
  }

  Future<void> _unduh(AppState app, List<_Entri> entri) async {
    final baris = <List<String>>[
      ['Tanggal', 'Jenis', 'Keterangan', 'Jam Masuk', 'Jam Pulang',
        'Durasi', 'Status', 'Lokasi'],
      for (final e in entri)
        if (e.presensi != null)
          [
            tanggalSingkat(e.presensi!.tanggal),
            'Presensi',
            e.presensi!.keterangan ?? '-',
            e.presensi!.clockIn ?? '-',
            e.presensi!.clockOut ?? '-',
            e.presensi!.durasi,
            e.presensi!.status.label,
            e.presensi!.lokasiNama,
          ]
        else
          [
            tanggalSingkat(e.pengajuan!.tanggalMulai),
            e.pengajuan!.jenis,
            e.pengajuan!.alasan,
            '-',
            '-',
            '${e.pengajuan!.jumlahHari} hari',
            e.pengajuan!.status.label,
            e.pengajuan!.lampiran?.nama ?? '-',
          ],
    ];
    final label = _periode == null
        ? 'semua-periode'
        : '${_periode!.year}-${_periode!.month.toString().padLeft(2, '0')}';
    await unduhCsv('tipsen-riwayat-$label.csv', baris);
    if (!mounted) return;
    showToast(context, 'Riwayat diunduh sebagai CSV (${entri.length} catatan).',
        ToastKind.success);
  }
}

// ═══════════════════════════════════════════════════════════════
class _RingkasanKecil extends StatelessWidget {
  const _RingkasanKecil({
    required this.ikon,
    required this.label,
    required this.nilai,
    required this.warna,
    required this.bg,
  });

  final IconData ikon;
  final String label;
  final String nilai;
  final Color warna;
  final Color bg;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(T.rLg),
        border: Border.all(color: warna.withValues(alpha: 0.22)),
      ),
      child: Row(
        children: [
          Icon(ikon, size: 17, color: warna),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label,
                    style: const TextStyle(
                        fontSize: 10, color: T.textSecondary)),
                const SizedBox(height: 2),
                Text(nilai,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w800,
                        color: warna)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _TabFilter extends StatelessWidget {
  const _TabFilter({
    required this.label,
    required this.aktif,
    required this.onTap,
  });

  final String label;
  final bool aktif;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Material(
        color: aktif ? T.navy : T.card,
        borderRadius: BorderRadius.circular(T.rMd),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(T.rMd),
          child: Container(
            height: 40,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(T.rMd),
              border: Border.all(color: aktif ? T.navy : T.border),
            ),
            child: Text(
              label,
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w700,
                color: aktif ? Colors.white : T.textSecondary,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ItemPresensi extends StatelessWidget {
  const _ItemPresensi({required this.presensi, required this.onTap});

  final Presensi presensi;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = presensi;
    final badgeTone = switch (p.status) {
      StatusPresensi.hadir => AppBadgeTone.green,
      StatusPresensi.izinDisetujui => AppBadgeTone.blue,
      StatusPresensi.terlambat || StatusPresensi.wfh => AppBadgeTone.amber,
    };

    return AppCard(
      onTap: onTap,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: T.blueBg,
              borderRadius: BorderRadius.circular(T.rMd),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text('${p.tanggal.day}',
                    style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        color: T.accent)),
                Text(namaBulanPendek[p.tanggal.month],
                    style: const TextStyle(fontSize: 9, color: T.accent)),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(p.tanggalLabel,
                    style: const TextStyle(
                        fontSize: 12.5, fontWeight: FontWeight.w700)),
                const SizedBox(height: 3),
                Text(
                  'Masuk ${p.clockIn ?? '—'} · Pulang ${p.clockOut ?? '—'}',
                  style: const TextStyle(fontSize: 11, color: T.textSecondary),
                ),
                if (p.clockOut != null) ...[
                  const SizedBox(height: 2),
                  Text('Durasi kerja ${p.durasi}',
                      style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: T.green)),
                ],
              ],
            ),
          ),
          const SizedBox(width: 8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              AppBadge(p.status.label, tone: badgeTone),
              const SizedBox(height: 6),
              const Icon(Icons.chevron_right_rounded,
                  size: 18, color: T.textMuted),
            ],
          ),
        ],
      ),
    );
  }
}

class _ItemIzin extends StatelessWidget {
  const _ItemIzin({required this.pengajuan, required this.onTap});

  final PengajuanIzin pengajuan;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = pengajuan;
    final tone = switch (p.status) {
      StatusPengajuan.disetujui => AppBadgeTone.green,
      StatusPengajuan.menunggu => AppBadgeTone.amber,
      StatusPengajuan.ditolak => AppBadgeTone.red,
    };

    return AppCard(
      onTap: onTap,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: T.amberBg,
              borderRadius: BorderRadius.circular(T.rMd),
            ),
            child: const Icon(Icons.event_note_rounded,
                size: 20, color: T.amber),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(p.jenis,
                    style: const TextStyle(
                        fontSize: 12.5, fontWeight: FontWeight.w700)),
                const SizedBox(height: 3),
                Text('${p.periodeLabel} · ${p.jumlahHari} hari',
                    style:
                        const TextStyle(fontSize: 11, color: T.textSecondary)),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              AppBadge(p.status.label, tone: tone),
              const SizedBox(height: 6),
              const Icon(Icons.chevron_right_rounded,
                  size: 18, color: T.textMuted),
            ],
          ),
        ],
      ),
    );
  }
}

class _KeadaanKosong extends StatelessWidget {
  const _KeadaanKosong({
    required this.filter,
    required this.adaData,
    required this.adaFilter,
  });

  final RiwayatFilter filter;

  /// Masih ada data pada tab & periode ini (sebelum kata kunci)?
  /// false → pesan "belum ada data".
  final bool adaData;

  /// Ada kata kunci / chip status aktif?
  /// true (bersama adaData) → pesan "tidak ada yang cocok" (Minggu 13).
  final bool adaFilter;

  @override
  Widget build(BuildContext context) {
    final (ikon, judul, ket) = !adaData
        ? switch (filter) {
            RiwayatFilter.semua => (
                Icons.inbox_rounded,
                'Belum ada catatan pada periode ini',
                'Catatan presensi dan pengajuan Anda akan tampil di sini.'
              ),
            RiwayatFilter.hadir => (
                Icons.inbox_rounded,
                'Belum ada presensi pada periode ini',
                'Lakukan presensi pada menu Presensi untuk mulai mencatat.'
              ),
            RiwayatFilter.izin => (
                Icons.inbox_rounded,
                'Belum ada pengajuan pada periode ini',
                'Ajukan cuti atau izin melalui menu Pengajuan Izin.'
              ),
          }
        : (
            Icons.search_off_rounded,
            'Tidak ada catatan yang cocok',
            'Data ada, tetapi tidak cocok dengan kata kunci atau filter '
                'status. Ubah pencarian untuk memperluas hasil.'
          );

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 20),
      decoration: BoxDecoration(
        color: T.card,
        borderRadius: BorderRadius.circular(T.rLg),
        border: Border.all(color: T.border),
      ),
      child: Column(
        children: [
          Icon(ikon, size: 38, color: T.textMuted),
          const SizedBox(height: 10),
          Text(judul,
              textAlign: TextAlign.center,
              style:
                  const TextStyle(fontSize: 13, fontWeight: FontWeight.w700)),
          const SizedBox(height: 4),
          Text(ket,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 11.5, color: T.textSecondary)),
        ],
      ),
    );
  }
}

/// Keterangan arti tiap status presensi (kolom kanan versi web).
class _KeteranganStatus extends StatelessWidget {
  const _KeteranganStatus();

  @override
  Widget build(BuildContext context) {
    const baris = [
      (AppBadgeTone.green, 'Hadir', 'Masuk sebelum pukul 08:15 WIB.'),
      (AppBadgeTone.amber, 'Terlambat', 'Masuk setelah batas 08:15 WIB.'),
      (AppBadgeTone.blue, 'WFH', 'Presensi di luar radius kantor.'),
      (AppBadgeTone.slate, 'Izin Disetujui', 'Cuti/izin yang disetujui HC.'),
    ];

    return AppCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SectionLabel('Arti Status'),
          const SizedBox(height: 12),
          for (var i = 0; i < baris.length; i++) ...[
            if (i > 0) const SizedBox(height: 10),
            Row(
              children: [
                SizedBox(
                  width: 104,
                  child: AppBadge(baris[i].$2, tone: baris[i].$1),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(baris[i].$3,
                      style: const TextStyle(
                          fontSize: 11, color: T.textSecondary)),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
