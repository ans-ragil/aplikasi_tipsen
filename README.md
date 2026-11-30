# TIPSEN — Aplikasi Presensi Online

Proyek individu mata kuliah **Mobile and Web Application Development** (Ganjil 2026/2027).
Mahasiswa: Anisa Ragil Saputri — NIM 23.01.55.0009 — Kelas A1/A2DLC.

> ## 🔗 Tautan Pengumpulan
>
> | | URL |
> |---|---|
> | **Aplikasi (live — Firebase Hosting)** | **https://tipsen-app.web.app** |
> | **Kode sumber (GitHub)** | **https://github.com/ans-ragil/aplikasi_tipsen** |
>
> Akun untuk mencoba: karyawan `anisa@tipsen.id` / `tipsen123` ·
> HC Admin `bambang@tipsen.id` / `admin123` ·
> hasil daftar email biasa `budi.santoso.demo@gmail.com` / `budi123456`.
> Tabel luaran per minggu (uji & bukti) ada di bagian bawah README.

TIPSEN adalah aplikasi presensi online karyawan berbasis **Flutter** (mobile + web) dengan
**Firebase** (Authentication email/password, Cloud Firestore, Hosting).

> **Desain & wireframe (Figma):** [TIPSEN-App-Mockups](https://www.figma.com/make/lO24y140BTgqTk4yQcynmk/TIPSEN-App-Mockups)
>
> **Proposal UTS:** [docs/PROPOSAL-UTS.md](docs/PROPOSAL-UTS.md) — problem statement, persona,
> user story, kebutuhan fungsional, user flow, sitemap, tech stack, dan rancangan database Firestore.

## Fitur inti (MVP)

- **Clock In / Clock Out** dengan validasi lokasi (GPS geofence) dan selfie
- **Riwayat presensi** karyawan
- **Pengajuan cuti/izin** secara online (Should)
- **Laporan & ekspor data** untuk admin/HC (Could)

## Teknologi

| Komponen | Fungsi | Status |
|---|---|---|
| Flutter + Dart (Material 3) | Aplikasi web (Chrome) & mobile | ✅ dipakai |
| `provider` | Manajemen state (`AppState`) | ✅ dipakai |
| `camera` + `camera_web` | Selfie presensi dari kamera perangkat | ✅ dipakai |
| `file_picker` | Unggah lampiran pengajuan (PDF/JPG/PNG) | ✅ dipakai |
| `shared_preferences` | Penyimpanan lokal (data tahan refresh) | ✅ dipakai |
| `google_fonts` (Inter) | Tipografi sesuai style guide | ✅ dipakai |
| Firebase Authentication | Login email/password | ⏸ fase berikutnya |
| Cloud Firestore | Penyimpanan data terpusat (CRUD) | ⏸ fase berikutnya |
| Firebase Hosting | Publikasi versi web | ⏸ fase berikutnya |
| GitHub | Repositori & riwayat perubahan | ✅ dipakai |

> Catatan batasan proyek: tanpa billing account, Cloud Functions, OTP telepon,
> maupun payment gateway. Versi saat ini menyimpan data di browser
> (`localStorage`) agar dapat didemokan tanpa konfigurasi akun; struktur model
> sudah ber-JSON sehingga siap dipindahkan ke Firestore.

## Akun demo

| Peran | Email | Kata sandi |
|-------|-------|------------|
| Karyawan | `anisa@tipsen.id` | `tipsen123` |
| HC Admin | `bambang@tipsen.id` | `admin123` |
| Karyawan (hasil daftar email biasa) | `budi.santoso.demo@gmail.com` | `budi123456` |

> **Pakai email biasa? Bisa.** Tidak harus email `@tipsen.id` — siapa pun bisa
> mendaftar lewat tautan **"Daftar Akun"** di halaman masuk menggunakan email
> aktif apa saja (Gmail, Yahoo, dll). Profil baru otomatis tersimpan ke
> `users/{uid}` di Cloud Firestore dengan peran Karyawan dan langsung muncul
> di Manajemen Karyawan Portal HC. Bukti uji di situs live:
> [`docs/bukti-daftar-email-biasa-form.png`](docs/bukti-daftar-email-biasa-form.png)
> → [`docs/bukti-daftar-email-biasa-beranda.png`](docs/bukti-daftar-email-biasa-beranda.png)
> → [`docs/bukti-daftar-email-biasa-riwayat.png`](docs/bukti-daftar-email-biasa-riwayat.png)
> (akun "Budi Santoso" terdaftar dengan Gmail dan langsung terhubung data cloud).

## Menjalankan project

```bash
flutter pub get
flutter run -d chrome   # versi web (pengembangan)

# build rilis + pratinjau lokal
flutter build web
python -m http.server 8080 -d build/web
```

> Kamera dan lokasi hanya aktif bila halaman dibuka di **tab Chrome langsung**,
> bukan di dalam iframe pratinjau.

## Tampilan Aplikasi

### Aplikasi Karyawan

| | |
|---|---|
| ![Beranda](docs/beranda.png) | ![Presensi](docs/presensi.png) |
| ![Riwayat](docs/riwayat.png) | ![Form Pengajuan](docs/pengajuan-form.png) |

### Portal HC (Admin)

| |
|---|
| ![Dashboard HC](docs/admin-dashboard.png) |

### Form Pengajuan — Validasi dan Status

| | |
|---|---|
| ![Validasi form](docs/pengajuan-validasi.png) | ![Pengajuan berhasil](docs/pengajuan-berhasil.png) |

- **Beranda** — ringkasan presensi hari ini dan akses cepat.
- **Presensi** — Clock In / Clock Out dengan validasi GPS geofence dan selfie.
- **Riwayat** — daftar presensi dan pengajuan dengan filter periode.
- **Form Pengajuan** — jenis, rentang tanggal, alasan, dan lampiran.
- **Validasi** — pesan kesalahan jelas per kolom saat data tidak lengkap/salah.
- **Berhasil** — data valid tersimpan, muncul di Riwayat dan Persetujuan HC.

## Rancangan & dokumentasi

| Berkas | Isi |
|---|---|
| `PROGRES.md` | Status tiap fase, akun demo, hasil verifikasi otomatis |
| `CATATAN-PERBAIKAN.md` | Audit 38 temuan + 9 temuan baru beserta akar masalah & perbaikannya |
| `../design-figma/ANALISIS-DESAIN.md` | Analisis ekspor desain Figma Make |

User flow, sitemap, wireframe, dan style guide tersedia pada modul minggu 1–4
serta prototipe Figma "TIPSEN-App-Mockups".

## Minggu 10 — Cloud Firestore (Tambah & Tampilkan Data)

Data presensi kini tersimpan di **Cloud Firestore** dan tampil **real-time**,
sehingga bertahan setelah browser di-refresh (tekan F5 → data tetap ada).
Batas pertemuan: operasi **Create** dan **Read** saja (Update/Hapus = Minggu 11).

### Pemetaan ERD proyek → 3 collection

| Collection | Isi & field utama | Operasi Minggu 10 |
|---|---|---|
| `users/{uid}` | `uid`, `nama`, `email`, `jabatan`, `departemen`, `jadwal`, `peran`, `aktif`, `dibuatPada` (Timestamp) | **Create** otomatis saat daftar/masuk (bila belum ada), Read |
| `lokasi/{kode}` | `id`, `nama`, `alamat`, `latitude`, `longitude`, `radiusMeter`, `utama` | **Auto-seed** 4 lokasi via `WriteBatch` saat kosong, **Read real-time** |
| `presensi/{uid_tanggal}` | `uid`, `tanggal` (`yyyy-MM-dd`), `status`, `clockIn`, `clockOut`, `lokasiNama`, `jarakMeter`, `dalamRadius`, `selfie`, `keterangan`, `foto` (base64 ≤ 200 KB), `dibuatPada` | **Create** saat Clock In (ditolak bila sudah presensi hari yang sama), **Read real-time** per pengguna |

Catatan desain:

- **Doc ID presensi = `uid_tanggal`** — satu dokumen per pengguna per hari; cara
  termurah mencegah presensi ganda (dicek lagi di layanan sebelum `.set()`).
- **Denormalisasi** — `lokasiNama` ikut disimpan di dokumen `presensi` karena
  Firestore tidak mendukung JOIN; daftar riwayat cukup satu kali baca.
- **Anti composite index** — query real-time memakai satu `.where('uid', ...)`
  dan pengurutan terbaru dilakukan di sisi Dart (`.sort`), bukan `.orderBy()`.
- **Clock Out** memperbarui `clockOut` pada dokumen hari yang sama — satu-satunya
  penulisan di luar Create karena alur presensi TIPSEN menuntutnya; materi Update
  (Edit/Hapus) disentuh awal di sini dan diperdalam Minggu 11.
- **Lapisan layanan terpisah** — `lib/services/layanan_firestore.dart` berisi
  kontrak `LayananTipsen`, `LayananFirestore` (produksi), dan `LayananMemori`
  (widget test / fallback tanpa Firebase), sehingga `flutter test` tetap lulus.

### Perbaikan selama pengujian

- **Sapaan memakai profil akun sebelumnya** — login dengan akun lain
  (mis. `febrian@tipsen.id`) sempat menampilkan nama akun sebelumnya karena
  nama lengkap belum dibaca balik dari Firestore. Perbaikan: saat berganti
  akun profil dibangun ulang dari email, lalu profil dibaca dari
  `users/{uid}` (`bacaPengguna`) dan diterapkan ke tampilan.

### Aktivasi Firestore & Security Rules (langkah Console)

1. Buka project **tipsen-app** di console.firebase.google.com → **Build > Firestore Database**.
2. **Create database** → edisi Standard (gratis di paket Spark) → lokasi
   `asia-southeast2` (Jakarta) → **Start in production mode** → Create.
3. Tab **Rules** → salin isi `firestore.rules` di root project → **Publish**.
   Intinya: `allow read, write: if request.auth != null;` (jangan Test Mode `if true;`).

### Tabel Uji Cloud Firestore (≥ 5 kasus)

| # | Kasus uji | Langkah | Hasil yang diharapkan | Hasil nyata |
|---|-----------|---------|----------------------|-------------|
| 1 | Tambah data valid | Login karyawan → Presensi → Clock In (lokasi + selfie) | Dokumen baru muncul di collection `presensi` & daftar Riwayat | ✅ [bukti](docs/firestore-presensi.png) |
| 2 | Tolak presensi ganda | Mencoba Clock In dua kali pada hari yang sama (logout → login → Presensi) | Langkah tetap "sudah Clock In"; layanan menolak dokumen kedua | ✅ tombol Clock In tidak muncul lagi walau logout-login/refresh |
| 3 | Bertahan saat refresh | Setelah Clock In tekan **F5** di Chrome | Sapaan nama, daftar lokasi, dan riwayat presensi tetap tampil dari cloud | ✅ [bukti](docs/firestore-refresh.png) |
| 4 | Isolasi antar akun | Keluar → masuk akun lain | Presensi akun pertama tidak muncul (stream difilter `uid`) | ✅ [bukti](docs/firestore-isolasi.png) |
| 5 | Security Rules tanpa login | Rules sementara diubah `if false` → refresh → dikembalikan | Firebase mengembalikan `permission-denied`; data lokasi kembali normal setelah rules diperbaiki | ✅ [ditolak](docs/firestore-rules-ditolak.png) · [pulih](docs/firestore-rules-pulih.png) |
| 6 | Auto-seed master lokasi | Login pertama kali, cek Console | Collection `lokasi` terisi 4 dokumen sekali saja (tidak dobel) | ✅ [bukti](docs/firestore-lokasi.png) |
| 7 | Clock Out tersinkron | Clock Out lalu cek dokumen `presensi` hari ini | Field `clockOut` terisi; durasi muncul di Riwayat | ✅ [bukti](docs/firestore-presensi.png) |

Verifikasi Console: screenshot isi ketiga collection dilampirkan pada laporan —
[`users`](docs/firestore-users.png) · [`lokasi`](docs/firestore-lokasi.png) ·
[`presensi`](docs/firestore-presensi.png).

## Minggu 11 — CRUD Lengkap: Ubah & Batalkan Pengajuan

Pengajuan izin/cuti kini tersimpan di collection **`pengajuan`** (Firestore) dengan
field audit: `idPengguna` (pemilik, tidak boleh berubah), `diajukanPada`
(`dibuatPada`), `diubahPada`, dan `status`. Siklus CRUD lengkap:

- **Create** — `kirimPengajuan()` → `tambahPengajuan()` (doc baru, status `menunggu`).
- **Read** — real-time: karyawan menerima pengajuannya sendiri, HC menerima semua.
- **Update** — tombol **Ubah** di Detail Pengajuan membuka formulir mode ubah
  (satu form, dua mode via `pengajuanAwal`); ditulis dengan `update()` (bukan
  `set()`) sehingga field audit tetap utuh.
- **Delete** — tombol **Batalkan** selalu lewat dialog konfirmasi
  (`await showDialog<bool>`), baru `delete()`.

Aturan bisnis "hanya pemilik + hanya status Menunggu" diterapkan dua lapis:
di kode (`pastikanBolehDiubah()` di lapisan layanan) dan di
[`firestore.rules`](firestore.rules) (aturan kepemilikan + peran HC untuk
keputusan Setujui/Tolak). Cek tumpang tindih periode memakai
`abaikanIdPengajuan` agar dokumen yang sedang diubah tidak dianggap bentrok
dengan dirinya sendiri.

### Security Rules (Minggu 11) — langkah Console

1. Buka **Console Firebase → Firestore Database → Rules**.
2. Salin ulang isi `firestore.rules` di root project → **Publish**.
   Isi baru: `users` write hanya pemilik uid; `presensi` create/update hanya
   pemilik; `pengajuan` create/update/delete hanya pemilik + status `menunggu`,
   kecuali update keputusan oleh peran `admin` (HC).
3. Tanpa Publish, operasi baru akan terus memakai Rules lama Minggu 10.

### Tabel Uji CRUD (≥ 6 kasus)

| # | Kasus uji | Langkah | Hasil yang diharapkan | Hasil nyata |
|---|-----------|---------|----------------------|-------------|
| 1 | Ubah data valid | Detail Pengajuan (status Menunggu) → Ubah → ganti alasan/tanggal → Simpan Perubahan | Dokumen berubah; `diajukanPada` & `idPengguna` tetap; `diubahPada` terisi | ✅ teruji di Chrome — banner "Perubahan berhasil disimpan", detail menampilkan `Diubah pada: 25 Nov 2026 · 20:56` sementara `Diajukan pada` tetap (`docs/bukti-11-1-detail-diubah-pada.png`, `docs/bukti-11-1-form-ubah-terisi.png`) |
| 2 | Ubah jadi periode tumpang tindih | Ubah pengajuan ke periode yang sama dengan pengajuan lain milik sendiri | Ditolak dengan pesan periode bertumpuk; data lama utuh | ✅ uji unit `tugas_minggu11_test.dart` kasus 2 — `OperasiDitolakException` "…periode yang bertumpuk…", data lama utuh |
| 3 | Ubah/batalkan status terkunci | Coba aksi pada pengajuan berstatus Disetujui/Ditolak | Menu Aksi tidak tampil (`bisaDiubah`); bila dipaksa (API), ditolak Rules | ✅ uji unit kasus 3 — `bisaDiubah` false setelah Disetujui; ubah/batalkan lempar "sudah diputuskan HC" |
| 4 | Batalkan dengan konfirmasi | Detail Pengajuan → Batalkan → dialog → "Ya, Batalkan" | Dialog muncul menyebut data; setelah setuju dokumen hilang dari Console | ✅ teruji di Chrome — dialog "Batalkan pengajuan?" menyebut Izin Sakit 26–27 Nov, toast "Pengajuan dibatalkan.", dokumen `ycRFw1gjYYzRSAo1Xx1` hilang dari Console (`docs/bukti-11-4-*.png`) |
| 5 | Batalkan lalu tekan Batal | Detail Pengajuan → Batalkan → tekan "Batal" | Dialog tertutup; data tetap ada, tidak ada perubahan | ✅ uji unit kasus 5 — tanpa panggilan layanan, data tetap utuh |
| 6 | Aksi pada pengajuan akun lain | Masuk akun kedua, coba ubah/batalkan pengajuan akun pertama via API | Ditolak (`permission-denied` / pesan bukan pemilik) | ✅ uji unit kasus 6 — "Anda bukan pemilik pengajuan ini…" untuk ubah & batalkan |
| 7 | Keputusan HC tersinkron | HC menyetujui pengajuan di Portal HC | Status berubah di aplikasi karyawan real-time (stream `pengajuan`) | ✅ uji unit kasus 7 — stream karyawan menerima status Disetujui/Ditolak + alasan penolakan tanpa refresh |

> Kolom "Hasil nyata" diisi setelah pengujian di Chrome beserta screenshot

Bukti uji otomatis (Chrome, 25 Nov 2026): pengiriman pengajuan baru berhasil
(`docs/bukti-11-kirim-berhasil.png`) dan dua pengajuan tampil di Riwayat dengan
status Menunggu (`docs/bukti-11-riwayat-2-pengajuan.png`). Kasus 2–7 diverifikasi
lewat `flutter test` (`test/tugas_minggu11_test.dart`, 7 kasus — logika bisnis
`pastikanBolehDiubah()` + cek tumpang tindih yang sama dengan versi Firestore).

Bukti sisi Console (25 Nov 2026, manual):

- **Rules Minggu 11 ter-Publish** — `docs/bukti-11-rules-terpublish.png`
  (riwayat Publish 23 Nov 2026 + isi rules kepemilikan & peran HC).
- **Kasus 1** — dokumen setelah diubah: `diubahPada` terisi, `diajukanPada` &
  `idPengguna` utuh → `docs/bukti-11-1-detail-diubah-pada.png` (detail aplikasi)
  dan screenshot Console dokumen Izin Keperluan Pribadi.
- **Kasus 4** — alur batalkan lengkap: `docs/bukti-11-4-riwayat-sebelum-batal.png`
  (3 entri) → `docs/bukti-11-4-console-dokumen-izin-sakit.png` (dokumen ada di
  Console) → `docs/bukti-11-4-dialog-konfirmasi-batalkan.png` (dialog konfirmasi)
  → `docs/bukti-11-4-riwayat-sesudah-batal.png` (toast "Pengajuan dibatalkan.")
  → `docs/bukti-11-4-console-dokumen-hilang.png` (Console tinggal 1 dokumen).

## Minggu 12 — Alur Bisnis Inti: Satu Proses, Awal sampai Akhir

Alur presensi kini **tersambung penuh dari awal sampai akhir** dan konsisten
di mobile & web dari satu basis kode:

> Beranda (panduan langkah) → Presensi (Clock In/Out) → Riwayat → Detail

- **Panduan langkah di Beranda** — kartu "Langkah Presensi Hari Ini" menampilkan
  tiga langkah (Clock In → Clock Out → Cek Riwayat); langkah berikutnya
  disorot, langkah selesai diberi tanda centang, sehingga pengguna tidak perlu
  menebak aksi berikutnya dan alur tidak berhenti di tengah.
- **Satu sumber kebenaran** — Beranda, Riwayat, Detail, dan Portal HC membaca
  stream Cloud Firestore yang sama; tidak ada salinan daftar lokal.
- **Satu pemilik keadaan tab** — hanya `ShellScreen` yang mengubah tab; kartu
  lain cukup melaporkan hasil via callback (`onBukaRiwayat`, `onBukaPresensi`).
- **Empat keadaan UI** — loading, kosong, galat, dan sukses hadir di kartu
  lokasi cloud serta setiap daftar.
- Uji teman: alur dijalankan dari Beranda, termasuk jalur gagal (di luar
  radius geofence) dan jendela browser lebar/sempit.

### Tabel Uji Alur End-to-End (≥ 5 kasus)

| # | Kasus uji | Langkah | Hasil yang diharapkan | Hasil nyata |
|---|-----------|---------|----------------------|-------------|
| 1 | Alur penuh sukses | Login → Beranda → Clock In (selfie + lokasi) → Clock Out → Riwayat | Catatan hari ini muncul di Riwayat dengan durasi kerja | ✅ uji otomatis `test/alur_minggu12_test.dart` + teruji di Chrome |
| 2 | Panduan langkah mengikuti keadaan | Sebelum Clock In → setelah Clock In → setelah Clock Out | Sorotan kartu panduan berpindah: langkah 1 → 2 → 3 selesai | ✅ uji otomatis — label langkah aktif berubah mengikuti `app.langkah` |
| 3 | Jalur gagal: di luar radius | Buka Presensi dengan simulasi lokasi di luar radius → Clock In | Status WFH, keterangan jarak; tetap masuk alur (tidak buntu) | ✅ teruji di Chrome — kartu hero berubah "durasi berjalan" |
| 4 | Tidak ada jalan buntu | Dari Riwayat/Detail tekan kembali | Selalu kembali ke Beranda dengan tab yang benar (bukan keluar aplikasi) | ✅ uji otomatis — navigasi via callback milik Shell |
| 5 | Satu sumber keputusan HC | Karyawan ajukan izin → HC setujui di Portal HC | Status berubah di Riwayat karyawan tanpa refresh (stream sama) | ✅ uji unit `tugas_minggu11_test.dart` kasus 7 |
| 6 | Sesi bertahan setelah refresh | Login → tekan F5 | Gerbang sesi memulihkan login via `authStateChanges` (bukan penyimpanan lokal) | ✅ teruji di Chrome |

Bukti otomatis: `flutter test test/alur_minggu12_test.dart` — satu test
menelusuri alur penuh: login → panduan langkah → Riwayat → cari → keadaan
"tidak cocok" → daftar tampil kembali. Screenshot dua ukuran layar terlampir
pada bagian Minggu 13 (responsif).

## Minggu 13 — Pencarian, Filter Status & Tampilan Responsif

Halaman Riwayat kini **mudah ditemukan datanya** tanpa menambah langkah baru
pada alur Minggu 12:

- **Pencarian kata kunci multi-field** (`lib/utils/filter_riwayat.dart`,
  fungsi murni) — mencari di jenis, alasan, lokasi, status, dan tanggal
  ("30 Nov 2026" maupun "2026-11"), tanpa membedakan huruf besar/kecil dan
  spasi berlebih. Penyaringan di Dart (in-memory) — daftar masih kecil, lebih
  murah daripada query Firestore ber-indeks.
- **Chip status berjumlah** — `FilterChip` Semua/Menunggu/Disetujui/Ditolak;
  jumlah dihitung dari data LENGKAP sebelum disaring sehingga angka chip
  tetap stabil. Kata kunci + chip dipakai bersama (irisan).
- **Ringkasan 3 status di Beranda** — Menunggu · Disetujui · Ditolak
  dihitung dari stream pengajuan yang sama dengan Riwayat (satu langganan).
- **Grid 2 kolom ≥ 860 px** — `GridView.builder` dengan
  `mainAxisExtent: 74` (tinggi kartu dipatok, anti overflow); di bawah 860 px
  kembali ke `ListView` satu kolom. Satu pohon widget, dua tata letak.
- **Pesan kosong dibedakan** — "Belum ada catatan pada periode ini"
  (belum ada data) vs "Tidak ada catatan yang cocok" (data ada, filter/kata
  kunci terlalu sempit) — pengguna tidak mengira datanya hilang.

### Tabel Uji Pencarian, Filter & Tata Letak (≥ 6 kasus)

Semua kasus 1–11 diuji otomatis di `test/tugas_minggu13_test.dart`
(`flutter test` — 11 kasus lulus) dengan fungsi murni yang sama dengan UI:

| # | Kasus uji | Hasil yang diharapkan | Hasil nyata |
|---|-----------|----------------------|-------------|
| 1 | Cari jenis "sakit" huruf kecil/besar | Hanya pengajuan Izin Sakit tampil | ✅ uji unit kasus 1–2 |
| 2 | Cari alasan "pernikahan" | Cocok di field alasan | ✅ uji unit kasus 3 |
| 3 | Cari tanggal "nov" / "2026-11" | Semua pengajuan Nov 2026 cocok | ✅ uji unit kasus 4 |
| 4 | Cari lokasi presensi "pandanaran" | Kartu WFH cocok via lokasi/keterangan | ✅ uji unit kasus 5 |
| 5 | Chip status Disetujui | Hanya pengajuan disetujui | ✅ uji unit kasus 6 |
| 6 | Gabungan kata kunci + status | Irisan (dan), bukan gabungan (atau) | ✅ uji unit kasus 7 |
| 7 | Jumlah chip | Dihitung dari data lengkap, tetap stabil walau hasil saring kosong | ✅ uji unit kasus 8–9 |
| 8 | Keadaan kosong dibedakan | "belum ada data" ≠ "tidak ada yang cocok" | ✅ uji unit kasus 10 + uji alur `alur_minggu12_test.dart` langkah 4 |
| 9 | Grid 2 kolom ≥ 860 px | Dua kolom rapi, kartu tidak meluber (tinggi dipatok) | ✅ screenshot lebar di bawah |
| 10 | Satu kolom < 860 px | ListView seperti ponsel | ✅ screenshot sempit di bawah |
| 11 | Kata kunci kosong | Seluruh daftar kembali tampil | ✅ uji unit kasus 11 + uji alur langkah 5 |

Screenshot dua ukuran layar (folder [`docs/`](docs/)):

- `bukti-13-riwayat-sempit.png` — 420 px: pencarian "sakit" + chip berjumlah
  + pesan **"Tidak ada catatan yang cocok"** (data ada, kata kunci tidak cocok
  — pesan kosong terbedakan dari "belum ada data").
- `bukti-13-riwayat-grid.png` — 960 px: kontainer ≥ 860 px → **grid 2 kolom**
  (kartu Cuti Tahunan & presensi 17 Nov berdampingan, tinggi dipatok).
- `bukti-13-riwayat-lebar.png` — 1280 px: sidebar + daftar satu kolom
  (kontainer kanan-kiri < 860 px).
- `bukti-12-beranda-sempit.png` / `bukti-12-beranda-lebar.png` — panduan
  langkah alur presensi + ringkasan 3 status (Menunggu · Disetujui · Ditolak).
