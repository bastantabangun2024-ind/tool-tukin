-- 0008_perbaiki_pph_uang_makan.sql — PPh uang makan PPPK tarif Rp35.000
--
-- Sebelumnya 0003_seed_pegawai.sql menulis pph_pct = 5 untuk semua pegawai yang
-- di roster offline tidak punya field pphPct. Akibatnya pegawai tarif Rp35.000
-- (PPPK golongan I–VIII, mis. MARLIANA SIBAGARIANG dan WINNER golongan VII)
-- ikut dipotong PPh 5%, padahal mesin rekap (public/lib/app.js) menetapkan
-- tarif Rp35.000 bebas PPh. Aturan offline dan online kini disamakan.
--
-- Aman dijalankan ulang.

begin;

-- Perbaiki data pegawai yang sudah terlanjur tersimpan.
update public.pegawai
   set pph_pct = 0
 where tarif_uang_makan = 35000
   and pph_pct <> 0;

-- Usulan nominal yang masih menunggu ikut dibetulkan agar saat disetujui
-- tidak mengembalikan PPh 5% untuk tarif Rp35.000.
update public.usulan_nominal
   set pph_pct = 0
 where uang_makan = 35000
   and pph_pct <> 0
   and status = 'menunggu';

-- Rekap uang makan yang sudah telanjur tersimpan ikut dibetulkan, supaya
-- laporan/Excel yang dibuat dari data tersimpan tidak lagi menampilkan PPh.
update public.rekap_uang_makan
   set pph_pct = 0,
       pph     = 0,
       bersih  = bruto
 where tarif = 35000
   and (pph_pct <> 0 or pph <> 0 or bersih <> bruto);

commit;
