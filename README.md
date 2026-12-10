# Tool Tukin — Perhitungan Tukin & Uang Makan

Aplikasi perhitungan Tukin (Tunjangan Kinerja) dan uang makan pegawai dari file presensi
`absensi.kemenag.go.id`. Terdiri dari dua bagian yang terpisah:

| Folder | Isi |
|---|---|
| `aplikasi-offline/` | Aplikasi lama (HTML/JS, tanpa server): `APLIKASI/`, `AMBIL-DARI-DRIVE/`, `CADANGAN/` (uji + diary), `TOOL-TUKIN-siap-upload.zip` |
| `aplikasi-web/` | Versi online: dokumen rancangan, migrasi database, halaman masuk, server lokal |
| `website.md` | Rencana lama + tambahan (10 tahap, TAHAP 1 = audit & rancangan) |

Rumus perhitungan ada di `aplikasi-offline/APLIKASI/app.js` dan menjadi **sumber kebenaran**;
versi web harus menghasilkan angka yang sama (uji paritas).

---

## Status per 10 Desember 2026

*Item 1–8 dan bukti uji di bawah dicatat per 10 November 2026 sebagai riwayat; item 9–10
ditambahkan pada 16 November 2026, item 11 pada 17 November 2026, item 12 pada
18 November 2026, dan item 13 pada 10 Desember 2026.*

### Selesai

1. **Pemisahan folder** — aplikasi offline dipindah utuh ke `aplikasi-offline/`, aplikasi web
   disiapkan di `aplikasi-web/`; seluruh `require` relatif tetap jalan.
2. **TAHAP 1 — audit & rancangan** (`aplikasi-web/docs/01`–`04`): 19 temuan audit, arsitektur,
   skema database, checklist akun/API.
3. **Keputusan yang sudah diambil**
   - Penyimpanan berkas: **Google Drive** (Supabase hanya Auth + database).
   - **HUKDIS/TB aktif sekarang**, diisi admin per pengajuan (`hukdis_pct`, `tb_pct`).
   - NIP/username admin + password untuk login; kunci Supabase baru (`sb_publishable_` / `sb_secret_`).
4. **TAHAP 2 — database Supabase** (sudah diterapkan, bukan draf):
   - 14 tabel, 8 enum, 25 policy RLS, trigger `updated_at`.
   - 11 bidang, 16 aturan potongan versi 1 (nilai identik `app.js`), 30 pegawai dari roster.
   - Admin kini memakai username `admin_tukin` (email internal `admin_tukin@admin.tooltukin.id`,
     peran `admin`); email lama sudah tidak berlaku.
5. **TAHAP 3 awal — halaman login lokal**:
   - `aplikasi-web/public/masuk.html` (email + password ke Supabase Auth),
     `public/dasbor.html` (profil, peran, ringkasan jumlah data untuk admin, tombol keluar).
   - `aplikasi-web/server.mjs`: server statis + `/api/konfigurasi` (hanya kunci publishable).
   - `aplikasi-web/jalankan-web.cmd`: klik dua kali untuk menjalankan server + buka browser.
6. **Ambil dari Drive di halaman admin** (10 Nov 2026, lanjutan):
   - Tab **Ambil dari Drive** di `public/admin.html`: tempel link folder Drive publik,
     pilih bulan + tahun → **Baca Folder** → daftar file → **Proses Semua File**.
   - `server.mjs` memakai pengambil Drive offline apa adanya
     (`aplikasi-offline/AMBIL-DARI-DRIVE/alat-drive.js`): tanpa kunci API, rekursif maks. 6 tingkat,
     melewati file rekap manual dan bulan lain, folder harus dibagikan "siapa saja yang punya link".
   - Nama file/folder dicocokkan ke daftar pegawai dengan aturan yang sama seperti `index.html`
     offline; file ganda untuk satu orang dipilih yang namanya jelas; nama ambigu dilaporkan.
   - Hasil: `pengajuan_tukin` + `presensi` + 3 tabel rekap per pegawai, status `menunggu_verifikasi`.
7. **Deploy Vercel Production Selesai & Live**:
   - Project `aplikasi-web` berhasil di-link dan di-deploy ke Vercel production.
   - Variabel lingkungan (`SUPABASE_URL`, `SUPABASE_PUBLISHABLE_KEY`, `SUPABASE_SECRET_KEY`) telah disinkronkan ke Vercel.
   - Seluruh halaman publik, admin, mesin hitung di browser (`/lib/app.js`), dan endpoint serverless (`/api/konfigurasi`, `/api/pegawai`, dll.) telah diverifikasi live & aktif terhubung ke Supabase.
8. **Pemantau Pegawai Sudah & Belum Mengunggah Presensi**:
   - Tab **Sudah Unggah** kini dilengkapi pemilih periode (Bulan & Tahun), filter bidang, serta kartu ringkasan status (*Sudah Mengunggah*, *Belum Mengunggah*, *Menunggu Verifikasi*, *Disetujui*).
   - Admin dapat beralih ke sub-tab **Belum Mengunggah** untuk melihat langsung daftar nama, NIP, bidang, dan jabatan pegawai yang belum mengirimkan presensi pada periode tersebut, lengkap dengan tombol **Salin Daftar Belum Unggah** untuk dibagikan ke WhatsApp.
   - Di tab **Ekspor Rekap**, sistem otomatis menampilkan notifikasi peringatan jika masih ada pegawai aktif yang belum mengunggah presensi sebelum admin mengunduh laporan Excel.
9. **Usulan nominal Tukin & uang makan dengan verifikasi admin** (16 November 2026):
   - Pegawai mengisi sendiri **Tukin**, **uang makan harian**, dan **potongan PPh 21** (0% / 5% / 15%)
     lewat tombol **Edit data** di dasbor, lengkap dengan keterangan SBM dan tarif PPh 21.
   - Usulan disimpan di tabel baru `usulan_nominal` (migrasi `0007`) dan **belum mengubah acuan**
     sampai admin menyetujui.
   - Admin memverifikasi di menu **Perlu Tindakan**, yang menggabungkan antrian pengajuan presensi
     dan usulan nominal dengan satu badge jumlah menunggu. Persetujuan nominal menyalin nilai usulan
     ke `pegawai.tukin`, `pegawai.tarif_uang_makan`, dan `pegawai.pph_pct`; penolakan menyimpan catatan.
   - Diuji: 7/7 migrasi OK, tabel dapat dibaca, halaman dasbor/admin HTTP 200, endpoint verifikasi
     tanpa token HTTP 401, sintaks server dan seluruh JS inline lolos. Commit `dd9f35e` sudah
     di-push ke `main`; push memicu deploy otomatis Vercel (belum diverifikasi ulang di produksi).
10. **Panduan pendaftaran & pengisian dalam PDF** (16 November 2026):
   - PDF (kini 10 halaman, `±360 KB` setelah pembaruan 18 November 2026) disajikan sebagai aset statis di
     `aplikasi-web/public/panduan/Panduan-Pendaftaran-dan-Pengisian.pdf` — bukan dari database.
   - Tombol unduh tersedia di dasbor pegawai, sidebar panel admin, dan halaman masuk.
   - Commit `798071b` sudah di-push; di produksi PDF merespons `HTTP 200` dengan tipe
     `application/pdf`, dan halaman `masuk.html` serta `admin.html` memuat tautannya.
11. **Pilihan pegawai langsung di tabel Ekspor Rekap** (17 November 2026):
   - Bagian pilihan **“Pegawai pada bidang terpilih”** (centang pegawai + kolom cari) dihapus;
     pilihan yang tersisa hanya **Bidang** (*semua · kosongkan*).
   - Tabel rekap (Pegawai | Bidang | Status | Hadir | Tukin bersih | Uang makan) hanya menampilkan
     pegawai dari bidang yang dicentang, dan tiap baris punya **kotak centang di samping tanda
     panah ▸** untuk menandai pegawai yang ikut diekspor.
   - Tombol **Rekap Kehadiran**, **Rekap Tukin**, **Rekap Uang Makan**, dan **Ketiga berkas**
     mengikuti centang tersebut; tautan *semua · kosongkan* pegawai pindah ke atas tabel.
   - Tiap bidang punya tombol **✓ semua** / **✕ kosong** untuk memilih atau mengosongkan semua
     pegawai bidang itu sekaligus, plus ringkasan **`x/y`** pegawai tercentang di samping nama
     bidang, dan kolom **pencarian nama/NIP** di atas tabel menyaring baris tanpa menghidupkan
     kembali bagian pilihan pegawai yang terpisah.
   - Tombol **Reset** mengembalikan centang pegawai (dan bidang) ke **semua** tanpa perlu memuat
     ulang data.
   - Detail teknis ada di `aplikasi-web/README.md` bagian **Perubahan 17 November 2026**.
12. **Halaman awal baru & konfirmasi kirim ke admin** (18 November 2026):
    - Halaman awal `https://tool-tukin.vercel.app/` tidak lagi memuat menu/form **Unggah Presensi**.
      Tampilannya kini seperti halaman masuk: tombol **Masuk** dan tombol **Daftar** di bawahnya,
      plus tautan panduan PDF.
    - Form unggah pindah ke halaman **`/unggah.html`**; menu **Unggah Presensi** di dasbor,
      tombol **Buat pengajuan baru**, dan tautan di halaman Daftar mengarah ke sana.
    - Setelah **Proses**, hasil hanya dihitung (belum disimpan). Di atas kotak Tukin dan Uang Makan
      ada tautan **“Tolong cek kebenaran jumlah uang tukin dan uang makan di
      absensi.kemenag.go.id”**. Masing-masing kotak punya centang **“Sudah benar”**; bila keduanya
      dicentang, tombol **Proses Kirim ke Admin** aktif dan pengajuan baru tersimpan sebagai
      `menunggu_verifikasi` (penanda `aturan_snapshot.diperiksa_pengirim = true`).
    - Panel verifikasi admin (tab **Perlu Tindakan**) menampilkan kolom **Pemeriksaan pengirim**:
      **Sudah diperiksa pengirim** atau **Belum dikonfirmasi pengirim** (pengajuan lama), termasuk
      di dialog **Detail pengajuan**.
    - Panduan PDF (10 halaman, ±360 KB) dan `README` diperbarui mengikuti halaman dan alur baru:
      halaman awal Masuk/Daftar, langkah cek di absensi.kemenag.go.id, centang “Sudah benar” dan
      kirim ke admin, serta penanda “Sudah diperiksa pengirim” di panel verifikasi. Tangkapan layar
      halaman unggah ikut diperbarui. Detail teknis ada di `aplikasi-web/README.md` bagian
      **Perubahan 18 November 2026**.
13. **Pemakaian penyimpanan database & bersihkan riwayat gagal impor** (10 Desember 2026):
    - Tab **Dasbor** panel admin kini punya kartu **Penyimpanan database**: batang persentase
      kuota dengan **biru = terisi** dan **hijau = kosong**, angka terpakai & sisa (MB/persen),
      serta daftar 5 tabel terbesar. Ada tombol **Muat ulang** untuk memperbarui angka.
    - Sumber data `GET /api/admin/penyimpanan` (admin saja) yang memanggil fungsi database
      `public.penyimpanan_database()`; kuota default **500 MB** (Supabase Free), dapat diubah
      lewat env `SUPABASE_DB_QUOTA_MB`. Migrasi `0009_penyimpanan.sql` sudah diterapkan.
    - Hasil pengukuran saat itu: database **15,89 MB dari 500 MB (3,18 %)**, sisa **484,11 MB**;
      tabel terbesar `presensi` 2,72 MB / 10.019 baris.
    - Di menu **Upload**, riwayat kegagalan impor Drive kini bisa dibersihkan per periode dengan
      tombol **Bersihkan riwayat** (`DELETE /api/drive/gagal?bulan=&tahun=`, admin). Yang dihapus
      hanya catatan `audit_log` aksi `impor_drive_gagal` untuk bulan/tahun terpilih, bukan data
      presensi/Tukin/uang makan.
    - Buku panduan (`panduan/panduan.html` + PDF 10 halaman ±368 KB) ditambah bagian
      **Memantau penyimpanan database** dan **Membersihkan riwayat gagal impor**; sampul menjadi
      **Versi Desember 2026**.
    - Commit `489c8ba` dan `3597541` sudah di-push ke `main` dan tayang di
      https://tool-tukin.vercel.app. Detail teknis ada di `aplikasi-web/README.md` bagian
      **Perubahan 10 Desember 2026**.

### Alamat & akun

| Keperluan | Alamat |
|---|---|
| Website Live (Vercel) | https://tool-tukin.vercel.app |
| Halaman awal (Masuk / Daftar) | https://tool-tukin.vercel.app |
| Halaman masuk / login | https://tool-tukin.vercel.app/masuk.html |
| Halaman unggah presensi | https://tool-tukin.vercel.app/unggah.html |
| Halaman Admin | https://tool-tukin.vercel.app/admin.html |
| Halaman masuk (lokal) | http://localhost:3000/masuk.html |
| Dasbor (lokal) | http://localhost:3000/dasbor.html |
| Dashboard Supabase | https://supabase.com/dashboard/project/nbgwulqufumtqnmlghef |
| API project | `https://nbgwulqufumtqnmlghef.supabase.co` |

Login memakai **email**, bukan username. Password admin dibuat acak saat pembuatan akun dan
ditampilkan **sekali** di layar — tidak disimpan di file mana pun dan tidak ditulis di README ini.
Segera ganti setelah menu akun tersedia.

### Cara menjalankan halaman web

```bash
cd aplikasi-web
node server.mjs          # lalu buka http://localhost:3000/masuk.html
```

Di Windows cukup klik dua kali `aplikasi-web/jalankan-web.cmd`. Jendela server harus tetap
terbuka selama aplikasi dipakai. Halaman ini masih lokal (belum di Vercel).

### Bukti uji hari ini

- `aplikasi-offline/CADANGAN/uji-app.js` → 141 asersi LULUS; `uji-presensi-terpisah.js` → 85 LULUS
  (mesin hitung offline tidak berubah).
- Migrasi diuji di **Postgres asli (PGlite)** dengan stub `auth.uid()`: 25 asersi LULUS
  (pengajuan ganda ditolak, `hukdis_pct > 100` ditolak, migrasi aman dijalankan dua kali).
- `aplikasi-web/scripts/cek-skema.mjs` ke project Supabase → SEMUA CEK LULUS
  (14 tabel, 25 policy, 11 bidang, 16 aturan, 30 pegawai).
- Uji RLS dengan token login: admin lihat 30 pegawai & boleh ubah `pengaturan`; anon tidak
  lihat `pengaturan` dan ditolak menulis `pegawai` (HTTP 401); `direktori_pegawai()` publik
  hanya `nama, nip_masked, bidang, jabatan`.
- Halaman: `/`, `/masuk.html`, `/dasbor.html` → HTTP 200; path tak dikenal → 404;
  login admin → 200 + peran `admin`; password salah → 400.
- **Ambil dari Drive** dengan folder asli Bapak ("9. SEPTEMBER 2026", 20 file presensi):
  14–15 pegawai tersimpan otomatis, tukin/uang makan sama dengan hitungan `app.js`, file rekap
  manual & 50+ berkas PDF/JPG dilewati, nama ambigu (DAVID, NELLY) dilaporkan. Data uji dihapus.
- **Deploy Vercel Production**:
  - Domain Utama: `https://tool-tukin.vercel.app` (alias lama: `https://aplikasi-web-seven.vercel.app`)
  - URL pengujian endpoint:
    - `/` (200 OK)
    - `/masuk.html` (200 OK)
    - `/admin.html` (200 OK)
    - `/lib/app.js` (200 OK, 28.8 KB)
    - `/api/konfigurasi` (200 OK, mengembalikan Supabase URL & publishable key)
    - `/api/pegawai?nip=197904112025211007` (200 OK, data pegawai Supabase berhasil dibaca)

### Belum dikerjakan

- Unggah berkas **ke** Google Drive (OAuth admin). Pembacaan folder Drive sudah jalan.
- Pilihan HUKDIS/TB oleh admin untuk hasil yang masuk lewat Drive (tidak ada input per file).
- Mesin hitung di web (port `app.js` + uji paritas angka terhadap golden test).
- Isi HUKDIS/TB oleh admin saat verifikasi pengajuan.
- Isi `hari_libur` (libur nasional 2026) agar tidak dihitung sebagai hari kerja.
- Domain khusus (kustom) bila dibutuhkan (saat ini sudah live di domain Vercel).
- Ganti password admin.

---

## Pedoman Pemotongan Tukin & Uang Makan (Tugas Belajar & Hukuman Disiplin)

Rujukan resmi berdasarkan **PMA No. 11 Tahun 2019**, diselaraskan dengan **PP No. 94 Tahun 2021** dan **PMK No. 72/PMK.05/2016**:

| Kondisi Pegawai | Dasar Hukum | Potongan Tukin Menurut PMA | Potongan Uang Makan Menurut PMK | Keterangan Tambahan |
|---|---|---|---|---|
| **Tugas Belajar (≤ 6 Bulan)** | PMA 11/2019 Ps. 23 | **0%** (Tukin dibayarkan 100%) | **100%** (Uang makan dihentikan) | Berlaku untuk diklat/kursus jangka pendek yang dibebaskan dari jabatan. |
| **Tugas Belajar (> 6 Bulan)** | PMA 11/2019 Ps. 23 | **50%** (Tukin dibayarkan 50%) | **100%** (Uang makan dihentikan) | Potongan 50% berlaku mulai bulan ke-7 sejak tanggal surat penugasan studi. |
| **Hukuman Disiplin Ringan** | PP 94/2021 & PMA 11/2019 | **0%** (Tidak ada potongan langsung atas status hukuman) | **0%** (Dibayar penuh sesuai hari hadir kerja fisik) | Hanya dipotong nominal harian (0,5% - 3%) jika hukuman dipicu oleh ketidakhadiran jam kerja. |
| **Hukuman Disiplin Sedang** | PP 94/2021 & PMA 11/2019 | **25%** (Selama 6, 9, atau 12 bulan) | **0%** (Dibayar penuh sesuai hari hadir kerja fisik) | Persentase potongan mengacu pada PP 94/2021 yang menjadi dasar hukum disiplin nasional. |
| **Hukuman Disiplin Berat** | PP 94/2021 & PMA 11/2019 | Menyesuaikan kelas jabatan baru atau **100%** jika diberhentikan | **0%** selama aktif ngantor / **100%** jika diberhentikan | Mengalami penurunan jabatan setingkat lebih rendah atau pembebasan jabatan menjadi pelaksana selama 12 bulan. |

### Penerapan pada Sistem Tool Tukin:
1. **Tugas Belajar (TB)**:
   - Jika &le; 6 bulan: Tukin 100% utuh (`tb_pct = 0%`), uang makan dihentikan (`uang_makan = 0`).
   - Jika &gt; 6 bulan: Potongan Tukin diisi `tb_pct = 50%`, uang makan dihentikan (100% dipotong).
2. **Hukuman Disiplin (HUKDIS)**:
   - **Ringan**: `hukdis_pct = 0%` (hanya potongan harian absensi dari file presensi). Uang makan tetap dibayar sesuai hari hadir fisik.
   - **Sedang**: `hukdis_pct = 25%` selama periode berlakunya sanksi (6, 9, atau 12 bulan). Uang makan tetap dibayar sesuai hari hadir fisik.
   - **Berat**: Admin menyesuaikan kelas jabatan / nominal tukin bruto di tab Data Pegawai, atau `100%` jika diberhentikan. Uang makan tetap dibayar selama masih aktif ngantor secara fisik.

---

## Catatan Evaluasi & Kekurangan Ide Website (Perspektif Pegawai / PPPK)

*Simulasi pengalaman pengguna saat bertindak sebagai salah satu pegawai (misal: PPPK Penyuluh Agama Kristen) yang menggunakan website ini secara mandiri:*

### 1. Ketiadaan Dasbor Akun Pegawai (Tidak Ada Riwayat / Self-Service)
* **Kondisi Saat Ini:** Pegawai hanya bisa memasukkan NIP, unggah file, dan melihat ringkasan satu kali di layar. Begitu halaman ditutup atau refresh, pegawai tidak bisa lagi memantau status pengajuannya.
* **Keluhan Pegawai:** *"Apakah berkas saya sudah disetujui atau ditolak admin? Berapa uang makan saya bulan lalu? Saya tetap harus chat WA manual ke admin kepegawaian untuk tanya status."*
* **Rekomendasi:** Aktifkan login mandiri pegawai (berbasis email/password dari menu Daftar) sehingga pegawai punya dasbor arsip bulanan (bisa melihat riwayat slip tukin & uang makan dari bulan-bulan sebelumnya).

### 2. Isu Privasi & Keamanan (Form NIP Terbuka Bebas)
* **Kondisi Saat Ini:** Siapa pun di internet bisa mengetik 18 digit NIP pegawai lain di halaman depan tanpa login. Nama, jabatan, golongan, dan bidang langsung muncul terbuka.
* **Keluhan Pegawai:** *"Data kepegawaian dan estimasi tukin saya bisa dilihat atau bahkan diisengi orang lain yang tahu NIP saya."*
* **Rekomendasi:** Batasi pencarian data/unggah file hanya untuk pengguna yang sudah login, atau tambahkan verifikasi tanggal lahir / PIN sederhana jika tetap tanpa login.

### 3. Tidak Ada Bukti Tanda Terima / Unduh Slip Pengajuan
* **Kondisi Saat Ini:** Setelah klik Proses, hanya muncul pesan *"Selamat Data Anda Sudah Terupload"*.
* **Keluhan Pegawai:** *"Jika sewaktu-waktu admin bilang saya belum mengumpulkan presensi, saya tidak memegang bukti digital bahwa saya sudah kirim tepat waktu sebelum deadline."*
* **Rekomendasi:** Tambahkan tombol **"Unduh Bukti Pengajuan (PDF / Struk)"** yang mencantumkan nama, NIP, tanggal & jam submit, serta ringkasan kehadiran.

### 4. Beban Alur Manual Pengambilan File dari Portal Resmi
* **Kondisi Saat Ini:** Pegawai harus membuka `absensi.kemenag.go.id`, login, unduh file Excel bulanan ke perangkat, lalu buka web Tool Tukin ini untuk unggah ulang.
* **Keluhan Pegawai:** *"Bagi penyuluh yang tugas di lapangan dan hanya bawa ponsel pintar, proses unduh xlsx dari web kemenag lalu upload ke web ini di browser HP lumayan merepotkan dan rawan salah unduh bulan."*
* **Rekomendasi:** Berikan validasi ekstra di frontend jika file Excel yang diunggah pegawai ternyata bukan periode bulan/tahun yang dipilih di dropdown agar pegawai tidak keliru.

### 5. Ketidakpastian Potongan Tambahan (HUKDIS / TB) & Ketiadaan Kolom Catatan
* **Kondisi Saat Ini:** Pegawai melihat angka tukin bersih di web, namun ada keterangan *"Potongan HUKDIS/TB diisi admin saat verifikasi"*.
* **Keluhan Pegawai:** *"Angka bersih yang saya lihat di web belum tentu sama persis dengan yang saya terima di rekening bank karena admin bisa menambah potongan di belakang tanpa saya ketahui alasannya."*
* **Rekomendasi:** Sediakan kolom **"Catatan / Keterangan Pegawai"** (misal: keterangan surat tugas dinas luar atau dispensasi) saat mengunggah, dan transparansi rincian potongan jika admin menerapkan HUKDIS/TB saat verifikasi.

### 6. Ketiadaan Notifikasi Real-Time (WhatsApp / Email)
* **Kondisi Saat Ini:** Pegawai tidak mendapat notifikasi otomatis saat pengajuannya disetujui atau ditolak dengan catatan perbaikan.
* **Rekomendasi:** Integrasikan notifikasi email otomatis (atau pesan WhatsApp via bot gateway sederhana) begitu admin mengklik **Setujui** atau **Tolak** di dasbor admin.

---

## Catatan Desain UI/UX (16 November 2026)

Audit tampilan dilakukan setelah fitur usulan nominal. Sebagian sudah diterapkan pada
16 November 2026: **penggabungan antrian verifikasi** ke menu **Perlu Tindakan**. Catatan lain
di bawah masih berupa rekomendasi untuk tahap berikutnya.

### Duplikasi tombol yang perlu dikurangi

- **Buka form pengajuan**: tombol **Buat pengajuan baru** di kartu sambutan dan menu sidebar
  **Unggah Presensi** menuju halaman yang sama. Pertahankan tombol kartu sebagai aksi utama;
  sidebar cukup menjadi navigasi biasa.
- **Panduan**: tautan sidebar **Panduan** / **Unduh Panduan**, tombol **Unduh panduan lengkap (PDF)**
  di dasbor, dan tombol di halaman masuk menuju PDF yang sama. Satu pintu per halaman sudah cukup.
- **Verifikasi pengajuan**: menu **Pengajuan & Kehadiran** dan tombol **Lihat semua pengajuan** di
  dasbor admin. Tombol kedua sebaiknya menjadi tautan teks, bukan tombol yang bersaing.
- **Mengubah nominal**: form **Data Pegawai** (Tukin/Tarif/PPh) dan menu **Perlu Tindakan**
  sama-sama dapat mengubah nilai acuan. Perlu ditetapkan satu sumber perubahan.
- **Pengajuan & Kehadiran**: kartu statistik yang dapat diklik, sub-tab, filter, dan tombol
  **50 Riwayat Terbaru** adalah empat cara berpindah tampilan. Sisakan satu mekanisme utama.
- **Unduh Rekap**: tautan sidebar dan panel ekspor. Sidebar cukup mengarah ke panel; tombol format
  di dalam panel adalah pilihan, bukan duplikasi.

### Kekurangan struktur

- **Sudah diterapkan 16 November 2026**: pengajuan presensi dan usulan nominal kini berada di satu
  menu **Perlu Tindakan** dengan badge gabungan. Tombol Setujui pada tabel pemantauan dihapus agar
  keputusan terpusat.
- Sidebar admin masih mencampur antrian (Pendaftar), data master (Pegawai, Potongan), impor
  (Drive), dan laporan (Rekap). Kelompokkan menjadi **Ringkasan / Antrian / Data / Laporan / Akun**.
- Dasbor admin memuat 5 kartu statistik, 4 grafik, filter, dan aktivitas sekaligus; untuk aplikasi
  administrasi kecil, 3–4 angka kunci dan 1–2 grafik sudah memadai.
- Kartu **Tukin & uang makan** mengerjakan dua hal sekaligus: nominal acuan yang diisi pegawai dan
  hasil perhitungan periode terakhir. Sebaiknya dipecah menjadi dua blok/kartu.
- Form **Edit data** menggabungkan No. WA dan nominal dalam satu tombol Simpan; pegawai yang hanya
  ingin mengganti nomor tetap dipaksa mengisi nominal. Pisahkan bagian **Kontak** dan **Nominal**.

### Catatan kecil

- Verifikasi admin masih memakai `alert()` / `prompt()` bawaan peramban; modal di dalam halaman
  akan terasa lebih konsisten.
- Istilah status belum seragam: usulan memakai “menunggu”, pengajuan memakai “Menunggu verifikasi”.
- Gaya tombol terlalu banyak yang terlihat sama penting (`.utama`, `.kecil`, `.tombol-putih`,
  `.tombol-situs`). Tetapkan tiga tingkat: utama, sekunder, tautan teks; aksi berbahaya berwarna merah.
- Teks kredit `created:` berukuran 9,5 px dan `position: fixed`, berisiko menimpa tabel di layar
  kecil. Pindahkan ke footer atau sembunyikan di ponsel. Teksnya sendiri hanya **38 byte**; bila
  ingin menambah logo, **SVG inline** lebih ringan daripada photo/ikon raster.
- Seragamkan label dengan pola **kata kerja + objek**: “Unggah presensi”, “Impor dari Drive”,
  “Ekspor rekap”.

### Susunan menu yang disarankan

- **Pegawai**: Dasbor · Pengajuan · Rekap · Akun · Panduan.
- **Admin**: Ringkasan (Dasbor) · Antrian (Pengajuan, Pendaftar, Nominal) · Data (Pegawai,
  Pengaturan Potongan) · Laporan (Ekspor Rekap) · Akun (Ganti Password, Panduan).
- **Ambil dari Drive** lebih tepat menjadi aksi sekunder di halaman Pengajuan, bukan menu utama.

---

## Menyimpan perubahan ke GitHub (aman)

Repo: `https://github.com/bastantabangun2024-ind/tool-tukin` (private).
Alur singkat setiap kali selesai mengubah sesuatu — jalankan di folder `tool-tukin`:

```bash
git status                 # lihat apa yang berubah
git diff                   # baca isi perubahannya
git add -A
git diff --cached --name-only | grep -E '\.env|node_modules|username pasword'   # harus kosong
git commit -m "Penjelasan singkat perubahan"
git push
```

**Aturan aman:**

1. **Jangan pernah** `git add` paksa file rahasia: `.env.local`, `username pasword.txt`,
   `*.pem`. Ketiganya sudah masuk `.gitignore`; kalau `grep` di atas mengeluarkan hasil,
   batalkan dengan `git restore --staged <berkas>`.
2. Repo wajib **private** — `aplikasi-offline/CADANGAN/permasalahan/` berisi presensi asli pegawai.
3. Satu commit = satu perubahan yang jelas. Hindari `git commit -a` tanpa memeriksa `git status`.
4. Bila ada perubahan dari komputer lain: `git pull --rebase` dulu, baru `git push`.
5. Kalau kunci `.env.local` **terlanjur** ter-commit: jangan hanya hapus filenya — segera
   ganti kunci di Supabase (Settings → API) karena riwayat git tetap menyimpannya.
6. Menambah berkas baru pada mesin hitung offline? Jalankan `node aplikasi-web/scripts/siapkan-mesin.mjs`
   lebih dulu agar salinan `public/lib/` ikut berubah, lalu commit keduanya.

---

## Berkas penting

```
aplikasi-offline/APLIKASI/app.js              mesin hitung (sumber kebenaran rumus)
aplikasi-offline/CADANGAN/uji-app.js          uji regresi mesin hitung
aplikasi-offline/CADANGAN/hasil-hari-ini.md   diary pekerjaan
aplikasi-web/docs/01..04                      audit, arsitektur, skema, setup akun
aplikasi-web/supabase/migrations/0001..0003   skema + seed (sudah diterapkan)
aplikasi-web/scripts/                         migrasi, cek skema, buat admin, seed pegawai
aplikasi-web/app.mjs                          handler HTTP (lokal + Vercel)
aplikasi-web/api/[...jalur].mjs               fungsi serverless Vercel
aplikasi-web/vercel.json                     konfigurasi deploy Vercel
aplikasi-web/public/                          halaman masuk, dasbor, admin, public/lib
aplikasi-web/.env.example                     daftar variabel (tanpa nilai rahasia)
```

Kredensial disimpan di `aplikasi-web/.env.local` (diabaikan git). Jangan pernah mengirim isi
file itu lewat chat, dan jangan menaruh `sb_secret_` di frontend.
