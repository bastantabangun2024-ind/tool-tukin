# Diary Tool Tukin — 15 Oktober 2026

## 🗂️ 10 November 2026 — APLIKASI OFFLINE DIPISAH DARI APLIKASI WEB (TAHAP 1)
Permintaan user: (1) pisahkan folder aplikasi offline dengan aplikasi web, (2) untuk aplikasi
web, baca `website.md` (catatan lama + tambahan dari ChatGPT) dan kerjakan detail tugasnya.
Tambahan ChatGPT menetapkan TAHAP 1 = audit aplikasi lama + rancangan arsitektur, lalu
**berhenti menunggu persetujuan**; jadi sesi ini tidak menulis kode web.

### Struktur baru
tool-tukin/
- `website.md` (tetap di akar, sebagai acuan)
- `aplikasi-offline/` — isi lama dipindah utuh: `APLIKASI/`, `AMBIL-DARI-DRIVE/`, `CADANGAN/`,
  `TOOL-TUKIN-siap-upload.zip`, plus `README.md` baru.
- `aplikasi-web/` — `README.md` + `docs/01-audit-aplikasi-lama.md`,
  `docs/02-rancangan-arsitektur.md`, `docs/03-skema-database.md`. Belum ada kode.

Tidak ada path relatif yang diubah: `alat-drive.js` (`../APLIKASI/app.js`), skrip uji, dan
`build-roster.js` tetap menemukan berkasnya karena ketiga folder tetap berdampingan.

### Bukti
- `node aplikasi-offline/CADANGAN/uji-app.js` → **Semua uji LULUS** (141 assertion).
- `node aplikasi-offline/CADANGAN/uji-presensi-terpisah.js` → **LULUS** (85 assertion).
- `require('./APLIKASI/app.js')` dan `require('./AMBIL-DARI-DRIVE/alat-drive.js')` OK.
- `APLIKASI/CARA-PAKAI.txt` diberi catatan lokasi baru (petunjuk lama tetap berlaku).

### Hasil audit yang perlu dibaca sebelum tahap 2
- 19 temuan (A1–A19) di `aplikasi-web/docs/01-audit-aplikasi-lama.md`; yang kritis: identitas
  dari nama file (file presensi Kemenag tidak memuat NIP), belum ada auth/RLS, roster hardcode.
- Temuan sedang yang perlu keputusan: SATKER 2 kosong di sheet Tukin, aturan PMA yang belum
  dihitung (sakit 15+ hari, cuti besar, tugas belajar, alasan penting >2 hari), hari libur nasional.
- Rancangan memilih frontend HTML/JS tanpa build, Vercel functions, Supabase (Auth+DB+Storage),
  mesin hitung **salinan identik** `app.js` + uji paritas, Drive lewat OAuth server-side.

### Berikutnya (menunggu persetujuan user)
TAHAP 2: project Supabase, skema tabel + RLS, admin pertama. Keputusan yang perlu diambil
(10 poin) ada di bagian 13 `02-rancangan-arsitektur.md`.

## 🩹 5 November 2026 — PRESENSI MASUK/PULANG TERPISAH & UANG MAKAN DIPERBAIKI
Permintaan user: pegawai punya JAM MASUK tetapi JAM PULANG kosong di file
absensi.kemenag.go.id, namun kedua jam hilang dari rekap. Uang makan juga salah
karena pegawai dianggap tidak hadir bila salah satu presensi kosong.

### Akar masalah
- `klasifikasiHari()` membuat satu objek `noPresensi` untuk kedua arah, tetapi tidak
  membawa `masukMin`/`masukAbsen` (saat pulang kosong) maupun `pulangMin`/`pulangAbsen`
  (saat masuk kosong).
- `barisKehadiran()` karena itu mengisi kolom ABSEN dengan `-`, sehingga jam yang sah hilang.
- `prosesSatuOrang()` memakai satu variabel `hariMasuk` (hanya hari presensi lengkap)
  untuk menghitung uang makan.

### Perubahan kode
- `APLIKASI/app.js` — `klasifikasiHari()`: sisi `noPresensi` kini membawa data presensi
  yang valid dari sisi lainnya. `barisKehadiran()`: ABSEN MASUK/PULANG menampilkan jam
  asli, CEPAT TELAT/PSW dihitung bila datanya ada, sisi kosong tetap `-` (PSW pulang
  kosong tetap `-990`). `prosesSatuOrang()`: variabel baru `hariHadirUangMakan`
  (hadir + noPresensi; TK/cuti/libur tidak dihitung) dipakai untuk hari UM, bruto, PPH,
  dan bersih; `hariMasuk` dan seluruh persentase potongan Tukin tidak berubah.
- `APLIKASI/app.js` — `lembarUangMakan()`: kolom HARI MASUK memakai `u.hariHadir`
  (bug `undefined` ditemukan saat uji ekspor).
- `APLIKASI/index.html` — kolom "hari UM" membaca `uangMakan.hariHadir`.
- `APLIKASI/CARA-PAKAI.txt` — penjelasan kolom "hadir"/"hari UM" dan rumus uang makan.
- `CADANGAN/uji-presensi-terpisah.js` — uji baru (5 skenario + lintas bidang/status +
  data asli Oktober + ekspor Excel).
- `TOOL-TUKIN-siap-upload.zip` — paket aplikasi diperbarui.

### Aturan uang makan yang sekarang berlaku
| Kondisi presensi | Uang makan |
|---|---|
| Masuk ada, pulang ada | dihitung 1 hari |
| Masuk ada, pulang kosong | dihitung 1 hari |
| Masuk kosong, pulang ada | dihitung 1 hari |
| Masuk kosong, pulang kosong (TK) | tidak dihitung |
| Cuti / izin / dinas luar / hari libur | tidak dihitung (aturan lama) |

### Bukti uji (`node CADANGAN/uji-presensi-terpisah.js`)
- Uji 1 (masuk 07:30, pulang kosong): ABSEN MASUK `7:30` tampil, UM 1 hari Rp37.000,
  Tukin PSW 1,5% = Rp49.785.
- Uji 2 (masuk kosong, pulang 17:00): ABSEN PULANG `17:0` tampil, UM 1 hari,
  Tukin TL 1,5% = Rp49.785.
- Uji 3 (07:30 / 16:30): hadir normal, UM 1 hari, potongan Rp0.
- Uji 4 (keduanya kosong): TK 3% = Rp99.570, UM 0 hari.
- Uji 5 (KRISTEN PPPK, masuk 07:30, pulang kosong): jam masuk tetap ada di Excel,
  UM 1 hari, potongan pulang 1,5%.
- Lintas bidang/status (Katolik, Buddha, PNS) lolos; 85 assertion, 0 gagal.
- Data asli: HENDRO 23 Okt ABSEN MASUK `7:18` (CEPAT TELAT 42); MAYANI 16 Okt
  ABSEN PULANG `17:26`; DAVID 20 Okt `7:0`. Uang makan HENDRO 22 hari (dari 21),
  MAYANI 21 (dari 19), DAVID 22 (dari 20); potongan Tukin tetap 1,5%/3%/3,5%.
- Regresi `node CADANGAN/uji-app.js` (data September + PNS + Drive + format laporan)
  tetap LULUS (141 assertion).
- Contoh laporan hasil uji (HENDRO, MAYANI, DAVID — Oktober 2026) tersimpan di
  `CADANGAN/hasil-uji/`: `Rekapitulasi Kehadiran/Tukin/Uang Makan Bimas KRISTEN OKT.xlsx`.
- `TOOL-TUKIN-siap-upload.zip` dikemas ulang dan isinya dibandingkan byte-per-byte
  dengan file aplikasi di folder `APLIKASI/` + `AMBIL-DARI-DRIVE/` — semua COCOK.

### File yang berubah
`APLIKASI/app.js`, `APLIKASI/index.html`, `APLIKASI/CARA-PAKAI.txt`,
`CADANGAN/uji-presensi-terpisah.js` (baru), `TOOL-TUKIN-siap-upload.zip` (diperbarui).

## 🆕 3 November 2026 — PEGAWAI PNS DITAMBAHKAN (KRISTEN / KATOLIK / BUDDHA)
Permintaan user: rekap PPPK sudah memuaskan; sekarang tambahkan **pegawai PNS** di tiap bidang.
Rumus sama, hanya tukin berbeda karena pangkatnya berbeda. Sumber data baru:
`CADANGAN/ABSEN SEPTEMBER 2026 PNS/PEMBIMAS {KRISTEN,KATOLIK,BUDDHA}/`
(3 file: Rekapitulasi Kehadiran / Tukin / Uang Makan \`20269.xlsx\`).

### Data PNS yang masuk roster (4 orang, total roster 26 -> 30)
| Bidang | Nama | Gol | Tukin | UM/hari | PPH |
|---|---|---|---|---|---|
| KRISTEN | Dr. SAMAREL TELAUM BANUA, S PAK, M.Pd. | IV/b | 4.551.000 | 41.000 | 15% |
| KRISTEN | BASTANTA, S.S. | III/b | 2.928.000 | 37.000 | 5% |
| KATOLIK | BARON FERRY SON PANDIANGAN, S.Ag, M.Th | IV/a | 4.551.000 | 41.000 | 15% |
| BUDDHA | SUWARNO, S.Ag, M.Pd | IV/a | 4.551.000 | 41.000 | 15% |

### Perubahan kode
- `APLIKASI/pegawai.js`: 4 entri PNS baru berisi `status: "PNS"`, `pphPct` (15 / 5).
- `APLIKASI/app.js`:
  - `statusPegawai(g)` + `akhiranStatus()` — status per orang (bukan konstanta `PPPK` lagi)
    dipakai di baris Tukin, Uang Makan, Kehadiran, judul lembar, dan nama file.
  - PPH uang makan per orang: `pegawai.pphPct` (PNS gol IV 15%, gol III/PPPK 5%,
    tarif khusus 35.000 tetap tanpa PPH).
  - `susunWorkbookBidang(hasil, tahun, bulan, status)`; sheet `TUKIN PNS`;
    berkas PNS bernama "… Bimas <BIDANG> PNS <BULAN>.xlsx", **PPPK tetap tanpa akhiran**
    (nama file lama tidak berubah).
  - Nama sheet kehadiran pakai `namaKey` roster supaya "Dr. SAMAREL …" jadi `SAMAREL`, bukan `DR`.
- `APLIKASI/index.html`: tombol unduh dikelompokkan per `BIDANG|STATUS` ("Unduh KRISTEN PNS"),
  status ditulis kecil di bawah kolom bidang; pencocokan nama tahan gelar
  ("Dr. SAMAREL TELAUM BANUA…" -> SAMAREL) dan memakai `namaKey` roster.
- `CADANGAN/build-roster.js`: sekarang membaca 6 folder (3 PPPK + 3 PNS), baca file lewat
  `fs.readFileSync` (bundle SheetJS di browser tidak punya `readFile`), menyimpan `status`,
  `pphPct`, dan `namaKey` yang melewati gelar. Dijalankan: 30 pegawai, 26 PPPK **tidak berubah**
  (dibandingkan per-field dengan roster lama).
- `APLIKASI/CARA-PAKAI.txt`: judul, tombol unduh, bagian "PEGAWAI PNS", struktur folder.

### Bukti uji
- `node CADANGAN/uji-app.js` -> **141 assertion LULUS** (sebelumnya 104). Tambahan uji PNS:
  roster 4 PNS + 26 PPPK utuh; SAMAREL 17 hari / tukin 4.551.000 / UM 697.000 / PPH 104.550 /
  bersih 592.450; BASTANTA 22 hari / 2.928.000 / 814.000 / 40.700; BARON 18 hari / 738.000 /
  110.700 / 627.300; SUWARNO 19 hari / TL 1,5% = 68.265 / tukin 4.482.735 / UM 779.000 /
  PPH 116.850 — **semua sama dengan file manual PNS September**. Berkas PNS terpisah (nama,
  sheet, judul, status, catatan pajak 15%) juga diuji; PPPK tetap tanpa akhiran & PPH 5%.
  Contoh output: `hasil-uji/tukin-pns-kr-test.xlsx`, `um-pns-kr-test.xlsx`, `kehadiran-pns-kr-test.xlsx`.
- Catatan data (bukan bug): di rekap manual BUDDHA, ABSEN MASUK SUWARNO 2026-09-07 kosong
  padahal kolom CEPAT TELAT -225 (artinya masuk 11:45); manual menghitung hari itu sebagai hari
  masuk (19 hari). Di uji, jam masuk itu diisi 11:45 lalu hasilnya cocok persis. Kalau file
  presensi asli memuat 11:45, tool otomatis memberi 19 hari + TL 1,5% seperti manual.

### Cara pakai untuk PNS
Sama seperti PPPK: pilih file presensi (mis. `SAMAREL_Presensi 9-2026.xlsx`) atau ambil dari
Drive, lalu klik "Unduh <BIDANG> PNS". Presensi PNS belum ada di folder ini — tinggal diunduh
dari absensi.kemenag.go.id seperti biasa.

## 🗂️ 2 November 2026 (sore) — FOLDER DIRAPIKAN JADI 3 SAJA
Permintaan user: isi folder `C:\Users\HP\tool-tukin` terlalu banyak, cukup 3 kelompok:
(1) file ambil dari Drive, (2) index.html + berkasnya, (3) sisanya sebagai arsip.

### Struktur sekarang
```
tool-tukin/
├── APLIKASI/          (936 KB)  index.html, app.js, pegawai.js, lib/xlsx.full.min.js, CARA-PAKAI.txt
├── AMBIL-DARI-DRIVE/  (17 KB)   AMBIL-DARI-DRIVE.cmd, alat-drive.js
└── CADANGAN/          (234 MB)  BIMAS KRISTEN/KATOLIK/BUDDHA, uji-app.js, uji-drive.js,
                                 build-roster.js, alat-lama/, halaman-ocr/, hasil-uji/,
                                 node_modules/, PDF+JPG+txt PMA 11/2019, diary ini
```

### Penyesuaian path (agar tidak ada yang rusak)
- `AMBIL-DARI-DRIVE/alat-drive.js`: `require('./app.js')` -> `require('../APLIKASI/app.js')`.
- `CADANGAN/uji-app.js` & `uji-drive.js`: `require` ke `../APLIKASI/...` dan
  `../AMBIL-DARI-DRIVE/alat-drive.js`; data dibaca lewat `path.join(__dirname, ...)`
  (folder `BIMAS .../` dan `hasil-uji/` ada di CADANGAN), jadi bisa dijalankan dari
  folder mana pun. `uji-drive.js` juga memuat `../APLIKASI/index.html` di Chrome.
- `CADANGAN/build-roster.js`: baca `CADANGAN/BIMAS ...` dan tulis `APLIKASI/pegawai.js`;
  `require` xlsx diganti ke `../APLIKASI/lib/xlsx.full.min.js` (tidak lagi menunjuk
  `C:/Users/HP/karo/node_modules/xlsx`). **Belum dijalankan** (akan menimpa pegawai.js).
- `CADANGAN/alat-lama/*.js`: path absolut PMA/halaman-ocr/pma-ocr-full.txt diarahkan ke `CADANGAN/`.
- `APLIKASI/index.html`: dua teks bantuan menyebut "AMBIL-DARI-DRIVE.cmd di folder
  AMBIL-DARI-DRIVE, sebelah folder APLIKASI".
- `APLIKASI/CARA-PAKAI.txt`: langkah pakai + bagian STRUKTUR FOLDER ditulis ulang,
  ditambah bagian "SIMPAN / CADANGAN DI GOOGLE DRIVE".

### Bukti uji
- `node CADANGAN/uji-app.js` (dari root maupun dari CADANGAN) -> **Semua uji LULUS ✔**
- `require('./AMBIL-DARI-DRIVE/alat-drive.js')` dan `require('./APLIKASI/app.js')` OK.
- Aset `index.html` lengkap: `lib/xlsx.full.min.js`, `pegawai.js`, `app.js` ada di APLIKASI.
- Uji Drive ke internet **tidak** dijalankan sore ini.

### Keputusan untuk Google Drive
- Yang diunggah cukup 2 folder berdampingan: `APLIKASI/` + `AMBIL-DARI-DRIVE/`
  (path relatif `../APLIKASI/app.js` butuh keduanya di folder induk yang sama).
- `CADANGAN/` tidak perlu diunggah (node_modules 213 MB, gambar OCR, data contoh);
  kalau mau arsip, taruh terpisah di folder Drive lain.
- Peringatan: jangan biarkan Windows mengubah nama jadi `APLIKASI (1)` setelah diunduh.

---

## 🔧 2 November 2026 — PERBAIKAN "AMBIL DARI DRIVE" FOLDER KATOLIK
Laporan user: link folder PPPK Bimas Katolik sudah ditempel, tombol "Ambil dari Drive"
tidak menghasilkan apa-apa (tabel kosong).

### Sebab (terbukti, bukan dugaan)
- Folder Katolik menamai file secara bebas: `Presensi Septemeber 2026 Eliyani Ginting.xlsx`,
  `Absensi Mei 2026.xlsx`, `Presensi  Juni-2026 Eliyani Br Ginting, S.S.xlsx`, dst.
- `namaFileDrive` hanya mencari bulan-tahun di NAMA FILE. Kalau kolom bulan-tahun (1b)
  kosong, 21 dari 39 file tidak menghasilkan nama berpola `NAMA_Presensi BULAN-TAHUN`
  → `terimaFile` melempar error → semua baris jadi ⛔ dan tabel tidak terisi.
- Filter rekap hanya `/^\s*rekap/`, sehingga "Salinan Rekapitulasi ..." dan
  "FIX_Rekapitulasi ..." lolos dianggap file presensi.

### Perbaikan
- `app.js`: `periodeDariJalur()` + `tahunTerdekat()` — bulan-tahun dibaca dari JALUR folder
  Drive (`1. 2026 / 9. SEPTEMBER`, `2025 / DES`, `5.MEI`), termasuk salah ketik
  ("Septemeber", pakai 4 huruf pertama) dan bulan yang muncul lebih awal menang
  (nama penyuluh "AGUSTINA" tidak dianggap Agustus). `namaFileDrive` memakai jalur ini
  sebelum kolom bulan-tahun manual.
- `alat-drive.js`: `namaRekapManual()` — buang awalan SALINAN/COPY/FIX/BARU/TERBARU/DARI
  sebelum cek "REKAP", jadi file rekap manual tidak ikut terbaca.
- `index.html`: kalau kolom bulan-tahun kosong dan folder berisi >1 bulan, muncul saran
  isi kolom itu (mis. `9-2026`) agar hanya satu bulan diambil.

### Bukti uji (folder Drive asli)
- Folder `BIMAS KATOLIK` tanpa kolom bulan-tahun: 32/32 file terbaca (sebelumnya 21 gagal),
  0 file rekap lolos. Dengan `9-2026`: tepat 3 file (ELIYANI, LUSIANA, MARLIANA).
- Klik tombol nyata di Chrome (`file://`): "32 dari 32 file presensi diambil dari Drive",
  3 baris tabel, tanpa error "nama file tidak sesuai pola".
- Regresi folder KRISTEN: tetap 20/20 file, 19 baris tabel; `node uji-app.js` semua LULUS
  (ditambah 10 assertion baru untuk `periodeDariJalur`).

### Catatan data (bukan bug tool)
- `MARLIANA ... 1. JAN ... MARLIANA PRESENSI JAN 2026.xlsx` → "Tidak ada baris tanggal"
  (isi file Januari berbeda/kosong) — perlu dicek manual.
- Folder Katolik 2025 masih ada `RUDOLF SIBAGARIANG` yang tidak ada di roster.

---

## ✅ 2 November 2026 (lanjutan) — VERIFIKASI KATOLIK OKTOBER 2026 (TUKIN/UM BAYAR NOVEMBER)
Permintaan user: "untuk bulan November (tukin uang makan Oktober) Bimas Katolik PPPK, link drivenya
… bagaimana agar file Excel-nya terbaca sehingga keluar rekap kehadiran, tukin dan uang makan."

### Link & isi folder yang dipakai
- Link: `https://drive.google.com/drive/folders/1Zx4rPKDHFMirGDS6U1lgWkBlEqrQj81a`
  (folder **10. OKTOBER**, id `1Zx4rPKDHFMirGDS6U1lgWkBlEqrQj81a`, di bawah `BIMAS KATOLIK / 1. 2026`).
- Isi: 3 file presensi (`Eliyani Br Ginting/Presensi Eliyani Br Ginting _Oktober 2026.xlsx`,
  `Lusiana Rotua Naibaho/Presensi 10-2026.xlsx`, `MARLIANA SIBAGARIANG/Presensi 10-2026.xlsx`),
  3 file `Salinan Rekapitulasi … KATOLIK OKT.xlsx`, dan 6 gambar (SS tukin/uang makan).
  Total 12 item → 3 diambil, **9 dilewati** (rekap manual & gambar).
- Nama bebas tetap terbaca: `Presensi Eliyani Br Ginting _Oktober 2026.xlsx` → `ELIYANI_Presensi 10-2026.xlsx`
  (bulan-tahun dari jalur `1. 2026 / 10. OKTOBER`).

### PENTING: kolom bulan-tahun = 10-2026, bukan 11-2026
Tool menamai hasil dari **bulan presensi**, bukan bulan pembayaran. Diuji: isi `11-2026` →
**0 file** ("3 file bulan lain dilewati"). Jadi tukin/uang makan yang dibayar November tetap
memakai `10-2026` dan file keluar bernama `… Bimas KATOLIK OKT.xlsx`.

### Langkah pakai (yang dijanjikan ke user)
1. Dobel-klik `AMBIL-DARI-DRIVE.cmd`, biarkan jendela terbuka.
2. Dobel-klik `index.html`.
3. Panel 1b: tempel link folder, kolom bulan-tahun isi `10-2026`, klik **Ambil dari Drive**.
4. Tunggu "3 dari 3 file presensi diambil dari Drive" → tabel 3 baris.
5. Klik **Unduh KATOLIK** → 3 file ke folder Unduhan.
6. Kalau muncul "Pengambil Drive belum jalan" → jendela `.cmd` sudah tertutup, buka lagi.

### Hasil hitung (terverifikasi, disimpan di `hasil-uji/`)
| Pegawai | Hadir | Tukin bersih | Uang makan | PPH | UM bersih |
|---|---|---|---|---|---|
| ELIYANI BR GINTING, S.S (IX) | 22 | Rp3.319.000 | Rp814.000 | Rp40.700 | Rp773.300 |
| LUSIANA ROTUA NAIBAHO, S.Ag (IX) | 22 | Rp3.319.000 | Rp814.000 | Rp40.700 | Rp773.300 |
| MARLIANA SIBAGARIANG, A.Md (VII) | 22 | Rp2.702.000 | Rp770.000 | – (tarif 35.000, bebas PPH) | Rp770.000 |

- Tanpa telat / PSW / TK / cuti pada ketiga orang.
- **Cocok persis** dengan `Salinan Rekapitulasi Tukin/Uang Makan Bimas KATOLIK OKT.xlsx`
  buatan user (tukin 3.319.000 / 3.319.000 / 2.702.000; hari masuk 22; PPH 40.700).
- File uji yang dihasilkan: `hasil-uji/Rekapitulasi Kehadiran Bimas KATOLIK OKT.xlsx`
  (sheet DATA PENYULUH + ELIYANI/LUSIANA/MARLIANA), `… Tukin … OKT.xlsx` (TUKIN PPPK),
  `… Uang Makan … OKT.xlsx` (UANG MAKAN).

### Beda tampilan vs file manual (bukan bug, sudah ada sejak awal)
- `SATKER_2` ditulis "Pembimbing Masyarakat **KATOLIK**" (manual: "Katolik").
- Rupiah ditulis sebagai teks format ` Rp814.000 ` (manual: angka murni 814000).

### Sisa / catatan
- `MARLIANA … 1. JAN … MARLIANA PRESENSI JAN 2026.xlsx` masih "Tidak ada baris tanggal"
  (isi file Januari beda) — perlu dicek manual, tidak menghalangi bulan Oktober.
- `RUDOLF SIBAGARIANG` (folder Katolik 2025) masih tidak ada di roster.
- Kalau nanti user mau nama file keluar "NOV" (bulan bayar), perlu perubahan kode — belum diminta.

---

## 🆕 16 Oktober 2026 (siang) — FITUR "AMBIL DARI GOOGLE DRIVE" (panel 1b)
Permintaan user: "tombol upload bisa langsung ke presensi penyuluh via link drive"
(folder Drive user: editor untuk semua orang → tiap penyuluh punya subfolder + file presensi).

### Hasil investigasi (penting, jangan diulang)
- Dari halaman `file://` (index.html dobel-klik) **Chrome memblokir isi file Drive**:
  `drive.google.com/uc?export=download` & `drive.usercontent.google.com/download`
  → "No 'Access-Control-Allow-Origin' header is present" (origin `null` tidak dilayani ACAO,
  walau curl/server melihat ACAO `*`). Drive API `www.googleapis.com` sendiri boleh dibaca
  (uji kunci palsu → 400 terbaca), tapi langkah unduh isinya lewat redirect tetap diblokir
  → **versi kunci API murni-browser tidak dipakai (tidak bisa diandalkan)**.
- Yang JALAN dan sudah dibuktikan dengan data asli: **helper Node lokal** (Node tidak dibatasi CORS):
  - daftar folder via `drive.google.com/embeddedfolderview?id=<ID>` (tanpa kunci API, tanpa login)
  - unduh isi via `drive.google.com/uc?export=download&id=<ID>` (9514 byte, magic PK ✓)
  - halaman `file://` boleh mengambil dari `http://127.0.0.1` (server helper kirim CORS `*`)

### Yang dibuat
- `alat-drive.js` — server kecil 127.0.0.1:8787 (Node saja, tanpa npm baru):
  `/status`, `/daftar?link=&periode=9-2026`, `/isi?id=`. Membaca folder **rekursif**
  (tahun / bulan / folder nama penyuluh / file), menyaring file rekap manual & PDF/JPG/PNG,
  dan menyaring bulan lain kalau kolom bulan-tahun diisi.
- `AMBIL-DARI-DRIVE.cmd` — peluncur dobel-klik (cek Node ada, kasih petunjuk di jendelanya).
- `index.html` panel **1b**: tempel link (boleh banyak baris) + kolom bulan-tahun + tombol
  "Ambil dari Drive". Hasil langsung masuk pipeline lama (tabel, HUKDIS/TB, unduh 3 Excel).
  Tambahan: "Kosongkan daftar", sumber file ditulis di tabel ("Drive: jalur"), dan satu orang
  yang punya 2 file otomatis dipakai yang namanya paling jelas (catatan kuning).
- `app.js`: `ambilIdDrive`, `parseDriveLinks`, `namaFileDrive` (nama folder + bulan-tahun
  kalau nama file tak berpola), `namaDariFolder` (buang "01.", "FIX", "SS TUKIN" dll.),
  `cocokPeriodeDrive`, `periodeDariNama`. Ditambah: `cariPegawai` di index.html mencoba
  kata pertama kalau nama file memuat nama lengkap ("ELIYANI BR GINTING_Presensi 2-2026.xlsx").

### Bukti uji (data asli dari Drive user)
- `node uji-app.js` → **semua LULUS** (64 assertion; lama 40 + Drive/nama folder/penyaring).
- `node uji-drive.js` → **semua LULUS**:
  - folder KRISTEN "9. SEPTEMBER 2026": 20/20 file diambil, **ARDI 18 hari / UM 666.000 /
    PPH 33.300 / tukin 3.319.000** (sama dengan file manual), CHRISTIN 22 hari TL Rp16.595,
    MAYANI "Presensi 9-2026.xlsx" → dibaca 20 hari. 56 file rekap/PDF/JPG disaring.
  - link arsip besar (Katolik+Buddha, `1DhF5IdQqltlTv-XrdZnnG4pVuTiDXNG3`): tanpa penyaring
    75 file; dengan penyaring `9-2026` → **6 file saja** (ADES, ANSANI, WINNER, ELIYANI,
    LUSIANA, MARLIANA), tidak ada bulan lain yang lolos, 69 dicatat dilewati.
  - uji tombol nyata di Chrome (index.html) → 17 baris tabel terisi dari Drive.
- Contoh hasil unduhan dari Drive: `hasil-uji/drive-ARDI.xlsx`.

### Sisa / catatan
- Helper harus jalan (jendela `.cmd` terbuka) saat memakai panel 1b; tanpa itu tool tetap
  normal untuk pilih file manual.
- Penyuluh sebaiknya satu bulan satu folder (seperti KRISTEN) supaya cukup tempel 1 link;
  link arsip tetap bisa tapi wajib diisi kolom bulan-tahun.
- Belum dikonfirmasi user: PSW `-990/-1020` (SUTIKNO / ELIYANI / MAYANI) dihitung 1,5%.

---

## 🎉 LANJUTAN 16 Oktober 2026 — TOOL SELESAI & LULUS UJI
Semua langkah "rencana besok" sudah dikerjakan:
- **`app.js`** (UMD): parser presensi (nama/bulan/tahun dari nama file), klasifikasi harian (hadir / libur / TK / telat / psw-awal / tidak-presensi), tangga PMA, PPH uang makan, cap 100%, dan penyusun 3 workbook per bidang meniru struktur file manual persis (kolom, format `" Rp3,319,000 "`, `" Rp-   "`, persen `0.5`, jam `8:0`/`17:0`, tanggal `2026-9-01 00:00:00`, Dinas Luar di kolom JENIS TUGAS, PSW `-990` untuk tidak rekam kepulangan).
- **`index.html`**: UI dobel-klik — pilih banyak file, tabel hasil, deteksi anomali (baris kuning), dropdown untuk nama ambigu (2 DAVID) tersimpan localStorage, kolom manual HUKDIS/TB, unduh per bidang + Unduh SEMUA.
- **`uji-app.js`**: 40 assertion LULUS — ARDI (hadir 18, cuti 4×15-18, UM 666.000, PPH 33.300, bersih 632.700, potongan 0) & CHRISTIN (hadir 22, telat 2 menit 2026-09-09 → TL Rp16.595 0,5%, UM 814.000/40.700/773.300, tukin bersih 3.302.405) + tangga persen + format + nama file + sheet. Contoh output Excel tersimpan di `hasil-uji/`.
- **`CARA-PAKAI.txt`**: petunjuk bulanan untuk user.
- Skrip sekali-pakai (OCR/inspect) dipindah ke `alat-lama/`; folder kini bersih: index.html, app.js, pegawai.js, uji-app.js, CARA-PAKAI.txt, build-roster.js.

**Sisa untuk demo:** dobel-klik index.html di Chrome & uji unduhan nyata (tombol unduh); konfirmasi user tentang kasus PSW `?` (SUTIKNO/ELIYANI/MAYANI tipe: tidak rekam kepulangan = 1,5%).

---

## ⇡ Catatan sesi asli — 15 Oktober 2026

### 1. Pemetaan format file (3 bidang, selesai)
- **File presensi** (unduhan per orang dari absensi.kemenag.go.id):
  1 sheet `Worksheet`: `TANGGAL | HARI | JAM MASUK | JAM PULANG | ALASAN TIDAK HADIR | DESKRIPSI` (30–31 baris; Sabtu/Minggu kosong).
  Nama pegawai = awalan nama file sebelum `_Presensi` (contoh: `ARDI_Presensi 9-2026.xlsx`), bulan-tahun di akhir nama file (`9-2026`).
- **Rekapitulasi Kehadiran** (karya manual user): 1 sheet per orang: `NAMA | NIP | JABATAN | TANGGAL | HARI | JAM MASUK (harus 8:00) | ABSEN MASUK | CEPAT TELAT (menit; negatif = telat) | JAM PULANG (harus: 16:30, Jumat 17:00) | ABSEN PULANG | PSW (menit; negatif = pulang terlambat/kosong anomali) | LIBUR (Cuti Tahunan, Dinas Luar, dll.)`
- **Rekapitulasi Tukin**: `NO | TAHUN | BULAN | NIP | NAMA | GOL/RUANG | JABATAN | KELAS JABATAN | TUKIN | TK JUMLAH | TK PERSEN | TL (rupiah)` + legend TK/TL/PSW/HUKDIS/TB.
- **Rekapitulasi Uang Makan**: `NO | TAHUN | BULAN | NIP | NAMA | GOL/RUANG | HARI MASUK | UANG MAKAN | PPH | JUMLAH BERSIH` + baris tarif (`1 HARI = Rp37.000` / Katolik punya juga `Rp35.000` untuk Marliana Gol VII) + `PAJAK UANG MAKAN 5%`.

### 2. Aturan potongan — diekstrak dari SK via OCR (selesai & dikonfirmasi user)
- PDF `PMA_NOMOR_11_TAHUN_2019.pdf` = scan (19 hlm, tanpa teks) → dirender per halaman dengan pdfjs-dist + @napi-rs/canvas lalu OCR tesseract.js (bahasa `ind`) → `pma-ocr-full.txt`; jpeg ss Instagram juga dibaca via OCR (`pma-ocr-jpeg.txt`).
- **Tukin (tanpa alasan sah):**
  - Tidak masuk kerja (TK) → **3%/hari**
  - Tidak di tempat tugas tanpa izin/penugasan → **2%**
  - Tidak presensi masuk ATAU pulang → **1,5%/kejadian**
  - TL & PSW (tangga sama, dikonfirmasi user):
    - 1–29 menit → **0,5%**; 30–59 menit → **1%**; 61–89 menit → **1,25%**; ≥90 menit / tidak absen → **1,5%**
  - Potongan kumulatif maksimal **100%/bulan**
- **Cuti sah → tukin 0%** (sakit 1–14 hri 0%, 15 hri+ mulai 1,5%/hri; bersalin anak 1–3 = 0%, ke-4+: b1 30%/b2 40%/b3 50%; alasan penting 1–2 hri 0%, >2 → 2,5%/hri; cuti besar b1 50%, b2 75%, b3 90%; Tugas Belajar >6 bln → 50% sejak bulan ke-7). **HUKDIS & TB → kolom manual di tool (keputusan user).**
- **Uang makan** = tarif/hari × **jumlah hari hadir kerja saja** (cuti/DL/TK tidak dihitung); **PPH 5%** dari uang makan (kecuali per-orang khusus, mis. Marliana Katolik: tanpa PPH, tarif 35.000).
- **Verifikasi silang dengan data September cocok:** telat 2 menit × 0,5% × 3.319.000 = Rp16.595 ✔; Ades Buddha 0,5% × 2.928.000 = Rp14.640 ✔; Ardi cuti 4 hri → hari masuk 18 → 666.000 → PPH 33.300 ✔.

### 3. Aset yang sudah dibuat di folder ini
- `pegawai.js` — **roster 26 pegawai** (KRISTEN 20, KATOLIK 3, BUDDHA 3): bidang, nip, nama, namaKey (kata pertama), gol, jabatan, kelasJabatan, tukin (dibaca dari file, contoh Gol IX = 3.319.000; SABAR VII Penata = 2.928.000; Marliana VII Pengelola = 2.702.000), tarifUangMakan (default 37.000; Marliana 35.000). Dibangun oleh `build-roster.js` dari file Rekapitulasi Tukin/Uang Makan September.
- `lib/xlsx.full.min.js` — library SheetJS (disalin dari node_modules project situs) untuk baca/tulis Excel di browser, **100% offline**.
- `node_modules` (pdf-parse, tesseract.js, pdfjs-dist, @napi-rs/canvas) + skrip sekali-pakai: `inspect-tmp.js`, `build-roster.js`, `extract-pdf.js`, `ocr-ekstrak.js`, `ocr-pdf-full.js`, hasil ekstraksi `pma-ekstrak.txt`, `pma-ocr-jpeg.txt`, `pma-ocr-full.txt`, `halaman-ocr/hal-01..19.png`.

### Keputusan user yang tercatat
- Bentuk **A** (dobel-klik `index.html`, tanpa server) di folder `C:\Users\HP\tool-tukin`
- **Tidak mengubah project situs IMKKSA** (repo karo tetap bersih, situs tetap di deploy `17b4e42`).
- TK/tidak-presensi dipindai **otomatis** dari file presensi; HUKDIS/TB/koreksi via **manual UI**.
- Uang makan hanya dari hari hadir; no huge extra rules.

---

## ⬜ Rencana besok (16 Oktober 2026) — lanjut di sini

1. **Tulis `app.js`** (UMD-style agar bisa dites dari Node):
   - parse unduhan presensi (nama/bulan/tahun dari nama file),
   - klasifikasi tiap hari kerja: hadir / TK (3%) / alasan sah (cuti/DL; 0%) / telat (tangga PMA) / PSW (tangga sama) / tidak-presensi (1,5%/kejadian),
   - aneh-aneg data: PSW -990/-1020 & absen masuk 480 → perlakukan sbg kejadian tidak-presensi 1,5%, tunjukkan di UI agar bisa dikoreksi manual,
   - hitung: hariMasuk, TK JUMLAH, TK PERSEN, TL (rupiah sdg TL+PSW+no-presens+manual HUKDIS/TB), potongan kumulatif maks 100%,
   - uang makan: tarif × hariMasuk − PPH 5% (per-orang flag pph),
   - export **3 file Excel per bidang** dengan struktur & nama yang meniru file manual: `Rekapitulasi Kehadiran/Tukin/Uang Makan Bimas <BIDANG> <LABEL>.xlsx` + (opsional) sheet rekap gabungan.
2. **Tulis `index.html`**: UI sederhana (pilih banyak file presensi; tabel hasil per orang bertag bidang; jika nama ambigu/ketemu ganda seperti 2 DAVID → dropdown tetapkan manual, disimpan localStorage agar bulan depan otomatis; kolom manual HUKDIS/TB %; tombol unduh per bidang & "unduh semua").
3. **Uji di Node** dengan 2 contoh unduhan (ARDI & CHRISTIN September) vs file manual user:
   - ARDI: hariMasuk 18, uang makan 666.000, PPH 33.300, bersih 632.700, potongan tukin Rp0, TK 0.
   - CHRISTIN: hariMasuk 22, uang makan 814.000, PPH 40.700, TL = Rp16.595 (telat 2 menit di 2026-09-09!), TK 0.
4. **Tulis `CARA-PAKAI.txt`** + bersihkan skrip sekali-pakai (pindah ke `alat-lama/`) + uji dobel-klik di Chrome (file://).
5. Roster bisa di-refresh tiap bulan dengan `node build-roster.js` kalau daftar pegawai berubah.

## 🧪 Data uji penting (supaya besok tidak mencari lagi)
- ARDI: cuti tahunan 15–18 Sep (4 hari) → tk 0, hari masuk 18.
- CHRISTIN: telat **2 menit di 2026-09-09** (absen 8:02 vs 08:00) → TL Rp16.595 (0,5%).
- Marliana Katolik (Gol VII, tarif 35.000) → tanpa PPH.
- SABAR: Dinas Luar 15–18 Sep → tidak dihitung hari masuk, tukin 0%.
- SUTIKNO & ELIYANI: anomali absen pulang (PSW −990 / −1020) → 1,5%/kejadian menurut aturan "tidak rekam kehadiran pulang" — mohon konfirmasi ulang user saat demo.

## 📌 Cara resumi keadaan
- Project situs IMKKSA: master = `17b4e42` (hapus NIK), bersih, sudah live.
- Folder tool: `C:\Users\HP\tool-tukin` — semua progress tool tersendiri, tidak terkait repo situs.

### TAHAP 2 — skema Supabase + admin (10 November 2026)

- `aplikasi-web/supabase/migrations/0001_init.sql`: 14 tabel, 8 enum, trigger `updated_at`,
  `is_admin()`, `pegawai_saya()`, `direktori_pegawai()` (security definer), 25 policy RLS.
- `0002_seed_referensi.sql`: 11 bidang, 16 aturan potongan versi 1 (nilai sama dengan `app.js`),
  `jam_kerja`, `aturan_versi_aktif`, kunci folder Drive.
- `0003_seed_pegawai.sql`: 30 pegawai hasil generate `scripts/buat-seed-pegawai.mjs`
  (22 Kristen, 4 Katolik, 4 Buddha); semua NIP 18 digit.
- Enum `jenis_hari` disesuaikan dengan keluaran `klasifikasiHari()`:
  `hadir | libur | tk | tidak_presensi | weekend` + kolom `sisi`, `libur_sub`, `jenis_tugas`.
- Diterapkan ke Supabase 10 Nov 2026; `scripts/cek-skema.mjs` → SEMUA CEK LULUS.
- Admin pertama `bastantabangun2024@gmail.com` (login diuji, peran `admin` terbaca),
  tercatat di `audit_log` sebagai `buat_admin`.
- Uji RLS dengan token login: admin lihat 30 pegawai & boleh ubah `pengaturan`; anon
  tidak lihat `pengaturan` dan ditolak menulis `pegawai` (HTTP 401); direktori publik
  hanya 4 kolom non-sensitif.
- Uji migrasi di Postgres asli (PGlite) sebelum diterapkan: 25 asersi lulus, termasuk
  pengajuan ganda ditolak, `hukdis_pct > 100` ditolak, dan migrasi aman dijalankan dua kali.
- Catatan data: 1 dari 4 PNS bergolongan III/b (PPh uang makan 5%, bukan 15%).
- HUKDIS/TB aktif: `hukdis_pct` & `tb_pct` per pengajuan (diisi admin), bukan setelan global.

### TAHAP 3 awal — halaman login lokal (10 November 2026)

- `aplikasi-web/server.mjs`: server statis + `/api/konfigurasi`. Dua bug ditemukan & diperbaiki:
  `process.env` kosong menimpa `.env.local`, dan `readFileSync` tanpa `'utf8'` membuat parse gagal
  (Buffer.split tidak ada, tertangkap `catch` sehingga env dianggap kosong).
- `public/masuk.html` + `public/dasbor.html`: login Supabase Auth, profil/peran, ringkasan data admin.
- `jalankan-web.cmd`: peluncur Windows.
- Uji: `/`, `/masuk.html`, `/dasbor.html` 200; 404 untuk path asing; login admin 200 (peran `admin`);
  password salah 400; `/api/konfigurasi` mengembalikan URL + kunci publishable saja.
- Ringkasan menyeluruh hari ini dicatat di `README.md` akar project.

### Perbaikan nama pegawai bergelar saat impor Drive (1 Desember 2026)

- **Masalah:** link Drive folder November 2026 memuat subfolder `Dr. SAMAREL`, dan versi
  online melaporkan "nama tidak ada di daftar pegawai". Penyebab: `namaKey()` mengambil
  kata pertama nama lengkap apa adanya, sehingga `Dr. SAMAREL TELAUM BANUA, S PAK, M.Pd.`
  menjadi kunci `DR` — tidak pernah sama dengan `SAMAREL` dari nama folder.
- **Perbaikan (satu mesin untuk dua versi):** `APLIKASI/app.js` kini melewati gelar depan
  (`DR|DRS|DRA|IR|H|HJ|PROF|NY|NYI`) pada `namaKey()`, ditambah `kataNama()`,
  `kunciPegawai()`, dan `cocokPegawai()` yang diekspor. `index.html` offline dan
  `aplikasi-web/app.mjs` sama-sama memakai `cocokPegawai()` itu, jadi aturannya identik.
- **Tahan data lama:** urutan pencocokan = `namaKey`/`nama_key` tersimpan -> `namaKey(nama)`
  -> per kata nama. Baris DB lama yang `nama_key`-nya masih `DR` tetap ketemu, jadi tidak
  perlu mengubah data Supabase.
- **Uji:** folder `SAMAREL`, `Dr. SAMAREL`, `SAMAREL TELAUM BANUA`,
  `Dr. SAMAREL TELAUM BANUA, S PAK, M.Pd.`, `SAMAREL, S.PAK, M.Pd.`, dan huruf kecil
  semuanya cocok 1 orang. Impor nyata `Presensi 11-2026.xlsx` -> hadir 18,
  tukin bersih 4.482.735, uang makan bersih 662.150. `node CADANGAN/uji-app.js` LULUS
  (termasuk cek `sheet kehadiran pakai kata nama (bukan "DR")`).
- **Dipakai:** `TOOL-TUKIN-siap-upload.zip` dibuat ulang (app.js baru + `lib/format-rekap.js`).
  Versi online: commit `cd61eb0` sudah di-push ke `main`, workflow "Deploy ke Vercel"
  sukses, dan `https://tool-tukin.vercel.app/lib/app.js` sudah versi baru.
- **Belum ditangani:** folder berpola `PAK SAMAREL` / `BU ...` masih ambigu karena kata
  "PAK/BU" ikut dianggap nama.

## 🗓️ 3 Desember 2026 — ATURAN "ALASAN MENANG ATAS PRESENSI" (DINAS LUAR & CUTI TAHUNAN) + JALAN NPM/GIT

### Permintaan user
1. Cek project tukin/uang makan, offline maupun online. Pertanyaan: kalau file presensi punya JAM MASUK
   tapi keterangannya "Dinas Luar", dianggap masuk atau dianggap Dinas Luar?
2. Perintah baru: kalau keterangan Dinas Luar ada, **meskipun** presensi masuk dan pulang lengkap,
   pegawai tetap dianggap Dinas Luar (motif: ada pegawai yang tetap absen padahal sudah jelas dinas luar).
3. Berlaku juga untuk "Cuti Tahunan".
4. Jalankan perintah npm dan git, lalu simpan semuanya di file ini (`hasil-hari-ini.md`).

### Temuan: satu mesin, tidak mungkin beda rumus
- Offline: `aplikasi-offline/APLIKASI/app.js`.
- Web: `aplikasi-web/public/lib/app.js` — `diff` dengan berkas offline: **IDENTIK**.
- Server/Vercel: `aplikasi-web/mesin.mjs` memuat berkas yang **sama** (pakai folder
  `aplikasi-offline/APLIKASI` kalau ada, kalau tidak salinan `public/lib/`).
- Di `klasifikasiHari()` cabang `if (row.alasan)` berada **di atas** pemeriksaan jam masuk/pulang,
  dan cabang `libur` **tidak membawa** `masukMin`/`pulangMin`. Jadi jam presensi bukan hanya
  diabaikan saat menghitung — memang tidak pernah masuk ke hasil.
- Pemetaan kolom rekap: `Dinas Luar` → kolom **JENIS TUGAS** (kolom LIBUR kosong); alasan lain
  (`Cuti Tahunan`, `Cuti`, `Sakit`, `Izin`) → kolom **LIBUR** (JENIS TUGAS kosong).
- Akibatnya untuk hari ber-alasan: `hariMasuk` tidak bertambah, hari uang makan tidak bertambah,
  potongan hari itu 0%, telat tidak dihitung. Pegawai yang absen di hari DL/cuti **tidak untung apa pun**.

### Bukti uji dengan file presensi nyata
Berkas: `CADANGAN/BIMAS KRISTEN PPPK/DAVID_Presensi 10-2026.xlsx`; tanggal 1 Oktober 2026 (Kamis)
presensi lengkap **07:50 masuk / 16:32 pulang** (bahkan tidak telat). Kolom ALASAN TIDAK HADIR
(file Kemenag) sengaja diisi lalu dihitung ulang:

| ALASAN pada tanggal itu | jenis | LIBUR | JENIS TUGAS | hariMasuk | hari uang makan | potongan % |
|---|---|---|---|---|---|---|
| *(tanpa alasan)* | hadir | – | – | 20 | 22 | 3,5 |
| `Dinas Luar` | libur | *(kosong)* | `Dinas Luar` | 19 | 21 | 3,5 |
| `Cuti Tahunan` | libur | `Cuti Tahunan` | *(kosong)* | 19 | 21 | 3,5 |
| `Cuti` | libur | `Cuti` | *(kosong)* | 19 | 21 | 3,5 |

Objek klasifikasi hari DL: `{jenis:'libur', sub:'Dinas Luar', libur:'', jenisTugas:'Dinas Luar'}`
tanpa `masukMin`/`pulangMin` → jam 470/992 menit hilang dari rekap (ABSEN MASUK/PULANG = `-`).

### Celah yang masih ada (butuh keputusan, belum diubah)
1. Keterangan harus ada di kolom **ALASAN TIDAK HADIR**. Kalau "Dinas Luar" ditulis di kolom
   DESKRIPSI, atau disingkat `DL`, atau salah ketik, hari itu dianggap `hadir` biasa.
2. Kalau file presensi tidak memuat baris tanggal tersebut sama sekali, tidak ada yang bisa dideteksi.
3. Tidak ada mekanisme koreksi/override di aplikasi untuk "setengah hari DL".

### Perintah npm (dijalankan di `aplikasi-web`)
- `node -v` → v24.15.0 · `npm -v` → 12.2.3
- `npm install` → `up to date, audited 1 package in 1s`, `found 0 vulnerabilities` (project tanpa dependency runtime).
- `npm run siapkan-mesin` → menyalin `app.js`, `xlsx.full.min.js`, `pegawai.js`, `format-rekap.js`,
  `alat-drive.js` ke `public/lib`. Exit 0.
- Verifikasi salinan (`cmp`): `app.js`, `pegawai.js`, `format-rekap.js`, `xlsx.full.min.js` **IDENTIK**;
  `alat-drive.js` beda **hanya satu baris** `require('../APLIKASI/app.js')` → `require('./app.js')`
  (memang disengaja untuk salinan server).
- `PORT=3111 node server.mjs` → `Tool Tukin jalan di http://localhost:3111`,
  `mesin hitung: aplikasi-offline (asli)`. Hasil HTTP:
  `200 /`, `200 /masuk.html`, `200 /dasbor.html`, `200 /api/konfigurasi`, `404 /tidak-ada`.
  `/lib/app.js` yang disajikan **31.550 byte, identik** dengan `APLIKASI/app.js` (memuat `RE_DINAS_LUAR`).
  Server dihentikan setelah uji (PID 9720).

### Perintah git
- Branch: `main`.
- `git status --short` → `?? format_excel/` (3 berkas .xlsx yang sudah ada sejak awal sesi, belum di-commit).
- `git diff --stat HEAD` → kosong: **tidak ada perubahan kode** pada sesi ini.
- Tidak dibuat commit baru (tidak ada perubahan; commit kosong tidak berguna).
- 8 commit terakhir:
  `594972e` Segarkan lencana Perlu Tindakan otomatis setelah impor Drive ·
  `544c14a` Isi PPh bawaan 0% saat tarif uang makan Rp35.000 ·
  `4063874` Tambahkan pilihan bulan dan tahun pada rekap presensi dasbor ·
  `86aa9b0` Ulangi verifikasi pengajuan saat koneksi putus ·
  `1bd0f40` Urutkan rekap kehadiran secara kronologis ·
  `a720f1e` Perbaiki PPh uang makan PPPK tarif Rp35.000 agar bebas potongan ·
  `9c18451` Segarkan paket offline dengan rekap kehadiran yang menampilkan telat ·
  `f50a133` Tampilkan menit telat dan keterangannya di rekap kehadiran.

### Uji regresi (dijalankan ulang hari ini)
- `node CADANGAN/uji-app.js` → **Semua uji LULUS ✔**
- `node CADANGAN/uji-presensi-terpisah.js` → **Semua uji LULUS ✔**

### Kesimpulan
Tidak ada kode yang diubah: aturan "Dinas Luar menang atas presensi" dan "Cuti Tahunan diperlakukan
sama" **sudah** berjalan di offline, web, dan server. Kalau nanti perlu penegasan untuk pegawai yang
nakal absen, langkah berikutnya: (a) kenali singkatan `DL` dan kolom DESKRIPSI, (b) tampilkan penanda
"ADA PRESENSI SAAT DINAS LUAR jam 7:50/16:32" di rekap kehadiran.

## 🔎 4 Desember 2026 — RUSMIDAWATI TIDAK MASUK REKAP JULI 2026 (LINK DRIVE JULI)

### Laporan user
Link folder Drive Juli `1XOS80yVkuMPAscrU95GNCT2MjortIRbS` (folder **7. JULI 2026**) diimpor,
tetapi **RUSMIDAWATI BUTAR BUTAR, S.Pd.K** tidak ikut terekap.

### Hasil pemeriksaan (yang terbukti)
- Folder Drive dibaca lengkap: 20 file presensi (21 subfolder, termasuk `RUSMIDAWATI`), 57 item
  dilewati (rekap manual/PDF/gambar). Nama file hasil: `RUSMIDAWATI_Presensi 7-2026.xlsx`.
- Roster tidak bermasalah: offline `APLIKASI/pegawai.js` dan DB Supabase sama-sama berisi
  `RUSMIDAWATI BUTAR BUTAR, S.Pd.K`, `nama_key = RUSMIDAWATI`, bidang KRISTEN. `cocokPegawai()`
  menemukan tepat 1 orang (tidak ambigu).
- Mesin hitung benar. Diuji lewat API produksi `/api/proses` (`simpan:false`, tanpa menulis):
  hadir **15** hari, cuti tahunan 2–12 Juli, 31 Juli hanya jam masuk →
  potongan PSW 1,5% = Rp49.785, tukin bersih **Rp3.269.215**;
  uang makan 16 hari = Rp592.000 − PPh 5% Rp29.600 = **Rp562.400**.
- Jalur simpan juga benar. Diuji tulis-lalu-hapus (pengajuan + 31 baris presensi + 4 rekap)
  ke Supabase: **semua berhasil**, lalu di-rollback (tidak ada sisa baris).
- Isi DB per 4 Des 2026: pengajuan Juli 2026 ada **19** (semua `disetujui`), dibuat
  4 Des 2026 01:58–02:05 UTC oleh impor Drive — semuanya angkanya **cocok persis** dengan file
  masing-masing (dicek satu per satu). Hanya RUSMIDAWATI yang tidak punya baris.
  Bulan lain untuk dia lengkap: Agustus, September, Oktober, November.

### Kesimpulan
Tidak ada bug pencocokan nama maupun perhitungan, dan bukan salah roster. Pada impor Juli itu
satu file (punya RUSMIDAWATI) gagal di langkahnya sendiri — halaman admin mencatatnya di
**"Perlu dicek"** dan impor lanjut ke file berikutnya, jadi tidak terlihat. Karena kegagalan
per-file tidak disimpan di database, pesan aslinya tidak bisa diambil lagi.
Perbaikannya: **impor ulang Juli (cukup folder `RUSMIDAWATI` atau satu file itu)**, lalu
verifikasi di tab "Perlu Tindakan".

### Catatan untuk pengembangan (belum dikerjakan, belum diminta)
- Impor Drive yang gagal per-file sebaiknya dicatat (mis. tabel `audit_log`) supaya bisa
  ditelusuri setelah halaman ditutup.
- Tombol "Perlu dicek" bisa dibuat lebih menonjol (jumlah + nama file) agar file yang gagal
  tidak lolos dari pandangan admin.

## 🛠️ 4 Desember 2026 (lanjutan) — KEGAGALAN IMPOR DRIVE DICATAT + "PERLU DICEK" DIPERJELAS

### Permintaan user
1. Catat setiap kegagalan impor Drive per file supaya bisa ditelusuri setelah halaman ditutup.
2. Bagian "Perlu dicek" di halaman admin dibuat lebih menonjol agar file gagal tidak terlewat.

### Perubahan kode
- `aplikasi-web/app.mjs`
  - `catatGagalDrive(f, alasan, { bulan, tahun })` — menulis satu baris `audit_log`
    (`aksi = 'impor_drive_gagal'`, `tabel = 'drive'`, `record_id = <id file Drive>`,
    `data_baru = { nama, jalur, folder, alasan, bulan, tahun }`). Dibungkus try/catch supaya
    pencatatan tidak pernah menggagalkan impor.
  - Dipanggil di semua jalur `/api/drive/proses`: mode satu file (error unduh Google, nama tidak
    ada di roster, isi file beda bulan) dan mode folder (hasil `dilewati` berstatus `gagal`
    maupun exception per file). Ambiguitas (perlu pilih pegawai) dan file ganda **tidak**
    dicatat sebagai kegagalan.
  - Endpoint baru `GET /api/drive/gagal?bulan=&tahun=` (khusus admin, pakai `wajibAdmin`)
    membaca 200 catatan terakhir lalu menyaring bulan/tahun di server.
- `aplikasi-web/public/admin.html`
  - `kotakGagal()` — kotak merah 2px: "⛔ N file GAGAL diimpor", tabel File / Folder / Alasan
    (+ Waktu untuk riwayat), plus kalimat bahwa file itu **tidak masuk rekap** dan harus
    diproses ulang.
  - `muatGagalDrive()` + blok `#gagalDriveTersimpan` di panel Drive: menampilkan riwayat
    kegagalan tersimpan untuk bulan/tahun yang dipilih (dimuat saat tab Drive dibuka dan
    sesudah impor selesai), dengan tombol "Muat ulang riwayat".
  - `gambar()` sekarang memisahkan **gagal** (kotak merah di atas tabel hasil) dari
    **dilewati/ganda** (tabel kecil terpisah), tidak lagi satu daftar "Perlu dicek" abu-abu.
  - `selesai()` menambah peringatan merah "⛔ N file GAGAL — tidak masuk rekap" bila ada.

### Verifikasi
- `node --check aplikasi-web/app.mjs` → OK.
- Blok `<script>` `admin.html` diurai (`new Function`) → OK (1 blok, 0 gagal).
- Server lokal `PORT=3210 node server.mjs` (mesin hitung: aplikasi-offline asli):
  - `GET /api/drive/gagal?bulan=7&tahun=2026` tanpa token → **401**
    `{"pesan":"Hanya admin yang boleh. Silakan masuk ulang."}`.
  - `POST /api/drive/proses` dengan id file Drive palsu → **500** `Google menjawab status 404`
    (perilaku lama tetap), dan baris `audit_log` baru terbentuk
    (`data_baru.alasan = "Google menjawab status 404"`, `record_id = 1ujiGagalImporDriveXX`).
    Baris uji itu **dihapus** setelah verifikasi (`impor_drive_gagal` sisa: 0).
  - Server lokal dihentikan (PID 3228/3828, port 3210 kosong lagi).
- Jalur sukses endpoint admin (dengan sesi login admin) **belum** diuji langsung karena tidak
  memakai kredensial admin; query + penyaringan yang sama sudah diuji langsung ke Supabase.

### Impor ulang RUSMIDAWATI Juli 2026 (atas permintaan user)
Dijalankan lewat API produksi `/api/drive/proses` untuk satu file
(`Presensi 7-2026.xlsx`, folder `RUSMIDAWATI`, bulan 7 tahun 2026):
- hasil: **tersimpan**, `pengajuanId 4df64c96-8afd-4dce-865c-49a6c2824446`
- hadir **15** hari, tukin bersih **Rp3.269.215** (potongan pulang 1,5% karena 31 Juli hanya
  jam masuk), uang makan **Rp562.400** (16 hari, PPh Rp29.600), 31 baris presensi.
- Total pengajuan Juli 2026 sekarang **20**. Statusnya **menunggu verifikasi** — admin perlu
  menyetujui di tab "Perlu Tindakan" supaya ikut rekap final.

### Catatan
- Perubahan ini **sudah di-deploy**: commit `035df01` di-push ke `main` (workflow "Deploy ke
  Vercel"). Verifikasi online: `/api/drive/gagal` → **401** (endpoint ada, khusus admin),
  `admin.html` memuat penanda `gagalDriveTersimpan`, dan `/`, `/masuk.html`, `/dasbor.html`,
  `POST /api/drive/daftar` semuanya **200** (folder Juli tetap terbaca 20 file).
- Tampilan kotak merah belum dilihat langsung di browser (halaman admin butuh login).

## 💾 10 Desember 2026 — PEMAKAIAN PENYIMPANAN DATABASE + BERSIHKAN RIWAYAT GAGAL IMPOR

### Permintaan user
1. Tombol **bersihkan riwayat "Gagal impor"** di menu Upload.
2. Indikator **berapa persen penyimpanan database terpakai dan berapa sisa** (kuota gratis).
3. Bentuk tampilan: awalnya lingkaran/donat, lalu user memilih **batang** dengan
   **biru = terisi, hijau = kosong**.
4. Setelah fitur dianggap bagus, user meminta semuanya **dicatat di buku panduan, diary ini,
   dan `README.md`**.

### Perubahan kode
- `supabase/migrations/0009_penyimpanan.sql` — fungsi `public.penyimpanan_database()`
  (`pg_database_size` + `pg_total_relation_size` per tabel `public`, 5 terbesar), grant hanya
  `service_role`. **Dijalankan user** di SQL Editor Supabase; diuji
  `POST /rest/v1/rpc/penyimpanan_database` → **200**.
- `aplikasi-web/app.mjs`
  - `GET /api/admin/penyimpanan` (khusus admin, `wajibAdmin`): memanggil RPC di atas, menghitung
    `terpakaiBytes`, `sisaBytes`, `persen`, `sisaPersen`. Kuota dari env `SUPABASE_DB_QUOTA_MB`
    (default **500 MB**). Persen sengaja **tidak dipotong 100** agar kondisi over-kuota terlihat.
    Bila fungsi belum ada → **503** dengan pesan agar migrasi dijalankan.
  - `DELETE /api/drive/gagal?bulan=&tahun=` (khusus admin): menghapus `audit_log` beraksi
    `impor_drive_gagal` untuk periode itu saja, mengembalikan jumlah baris terhapus.
- `aplikasi-web/public/admin.html`
  - Kartu **Penyimpanan database** di tab **Dasbor** + tombol **Muat ulang**:
    `renderPenyimpanan()` menggambar `.meter-penyimpanan > .meter-isi` (lebar = persen terpakai),
    legenda swatch biru **Terpakai** / hijau **Kosong**, angka MB terpakai & sisa, dan daftar
    5 tabel terbesar.
  - Tombol **Bersihkan riwayat** di bawah tabel riwayat kegagalan impor
    (`bersihkanGagalDrive()`), dengan konfirmasi dan pemuatan ulang daftar.
- `aplikasi-web/public/gaya.css` — aturan `.meter-penyimpanan`, `.meter-isi` (gradien biru),
  `.legenda-meter`, `.contoh.terpakai` / `.contoh.kosong`; aturan `.donat-penyimpanan` dihapus.
- `aplikasi-web/README.md` + `.env.example` — dokumentasi fitur dan variabel `SUPABASE_DB_QUOTA_MB`.

### Hasil pengukuran hari ini
- Ukuran database: **15,89 MB dari 500 MB** → **3,18 % terpakai**, sisa **484,11 MB (96,82 %)**.
- Tabel terbesar: `presensi` **2,72 MB / 10.019 baris** (30 pegawai × 11 bulan Jan–Nov 2026 =
  330 pengajuan; hadir 6.170, weekend 2.880, libur 886, tidak presensi 83, TK 0; ±285 byte/baris).
- Perkiraan bila foto pegawai 500 KB/orang (ide yang akhirnya **diurungkan**): database
  +14,65 MB (jadi ±30,5 MB / 6,1 %) bila disimpan di tabel; hanya +3 KB database bila file
  diletakkan di Supabase Storage. Tidak dikerjakan.

### Verifikasi
- `node --check aplikasi-web/app.mjs` → OK; skrip inline `admin.html` diurai → OK.
- Tanpa token: `GET /api/admin/penyimpanan` dan `DELETE /api/drive/gagal` → **401** (bukan 404).
- Visual: render Chrome headless memakai `gaya.css` asli dengan data 15,9/500 MB → potongan biru
  kecil di kiri, sisanya hijau, legenda dan tabel rapi.
- Live https://tool-tukin.vercel.app memuat `meter-penyimpanan` dan `meter-isi`, tanpa
  `donat-penyimpanan`; `/`, `/admin.html`, `/gaya.css` → **200**.
- Commit `489c8ba` (fitur) dan `3597541` (donat → batang biru/hijau) di-push ke `main`; workflow
  **Deploy ke Vercel** sukses.

### Dokumentasi yang diperbarui (sesi ini)
- Buku panduan `panduan/panduan.html`: bagian **G (Untuk Admin)** ditambah
  **Memantau penyimpanan database** (arti batang biru = terisi, hijau = kosong, angka MB, tombol
  Muat ulang) dan **Membersihkan riwayat gagal impor** (pilih bulan/tahun → Bersihkan riwayat →
  konfirmasi; hanya catatan gagal yang dihapus). Sampul kini **Versi Desember 2026**.
  PDF dicetak ulang dengan Chrome headless → **10 halaman, ±368 KB**, disalin ke
  `panduan/Panduan-Pendaftaran-dan-Pengisian.pdf` dan
  `aplikasi-web/public/panduan/Panduan-Pendaftaran-dan-Pengisian.pdf`. Nomor halaman daftar isi
  dicek ulang lewat `pdftotext` (A hal. 3 … H hal. 10 — **tidak berubah**).
- `README.md` akar: status diperbarui ke **10 Desember 2026**, item **13** baru merangkum kedua fitur.
- `aplikasi-web/README.md`: bagian **Perubahan 10 Desember 2026** sudah memuat keduanya
  (termasuk keterangan biru = terisi, hijau = kosong).

### Catatan
- Angka penyimpanan berasal dari `pg_database_size`, jadi mencakup seluruh database (tabel,
  indeks, WAL tidak dihitung). Kuota 500 MB adalah kuota paket Free Supabase.
- Jangan commit folder `format_excel/` (3 berkas .xlsx contoh, tetap untracked).
