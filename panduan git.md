# Panduan Git 4 Akun di Satu Laptop (tanpa logout–login)

Panduan ini untuk kasus: **satu laptop Windows, 4 akun GitHub/GitLab, dan Freebuff
dibuka di browser**. Selama ini tiap ganti akun harus logout–login, baik di browser
maupun saat `git push`. Setelah mengikuti panduan ini, tiap akun punya **kunci SSH
sendiri**, **identitas Git sendiri per folder**, dan **profil browser sendiri**, jadi
berpindah akun cukup berpindah folder/profil — tanpa logout.

---

## 0. Ringkasan solusi

| Lapisan | Masalah lama | Solusi di panduan ini |
|---|---|---|
| Autentikasi Git | 1 credential tersimpan, akun lain tertimpa | 4 kunci SSH + alias host (`github-akun1` … `github-akun4`) |
| Identitas commit | `user.name`/`user.email` global ketimpa | `git config --local` per repo + `includeIf` per folder |
| Browser (Freebuff) | 1 sesi GitHub, harus logout | Profil Chrome terpisah per akun, dibuka bersamaan |
| CLI GitHub (opsional) | `gh` hanya 1 akun aktif | `gh auth login` 4× lalu `gh auth switch` |

Prinsip utama:

> **Satu akun = satu kunci SSH = satu folder kerja = satu profil browser.**
> Jangan pernah memakai satu kunci SSH yang sama untuk beberapa akun GitHub —
> GitHub akan menolak kunci yang sudah terdaftar di akun lain.

---

## 1. Siapkan folder kerja per akun

Buat 4 folder, satu untuk tiap akun. Contoh:

```bash
mkdir -p ~/kerja/akun1 ~/kerja/akun2 ~/kerja/akun3 ~/kerja/akun4
```

Semua repo akun ke-1 di-clone ke `~/kerja/akun1/`, akun ke-2 ke `~/kerja/akun2/`,
dan seterusnya. Pemisahan folder inilah yang nanti dipakai untuk mengatur identitas
otomatis (bagian 4).

---

## 2. Buat 4 kunci SSH (sekali saja)

Buka **Git Bash**, lalu jalankan satu per satu. Ganti `akun1`…`akun4` dengan nama
panggilan akun Anda.

```bash
ssh-keygen -t ed25519 -C "email-akun1@contoh.com" -f ~/.ssh/id_akun1
ssh-keygen -t ed25519 -C "email-akun2@contoh.com" -f ~/.ssh/id_akun2
ssh-keygen -t ed25519 -C "email-akun3@contoh.com" -f ~/.ssh/id_akun3
ssh-keygen -t ed25519 -C "email-akun4@contoh.com" -f ~/.ssh/id_akun4
```

Saat ditanya *passphrase*, boleh kosong (Enter) agar tidak diminta terus. Kalau ingin
lebih aman, isi passphrase — Windows akan mengingatnya lewat ssh-agent (bagian 6).

Hasilnya ada 4 pasang berkas:

```
C:\Users\<Anda>\.ssh\id_akun1      (kunci privat — JANGAN dibagikan)
C:\Users\<Anda>\.ssh\id_akun1.pub  (kunci publik — ini yang ditempel ke GitHub)
```

---

## 3. Daftarkan kunci publik ke masing-masing akun

1. Buka isi kunci publik, misalnya:

   ```bash
   cat ~/.ssh/id_akun1.pub
   ```

2. Salin seluruh baris (`ssh-ed25519 AAAAC3... email-akun1@contoh.com`).
3. Login ke akun GitHub yang sesuai → **Settings → SSH and GPG keys → New SSH key**
   → tempel → **Add SSH key**.
4. Ulangi untuk akun 2–4 dengan kunci yang **berbeda** tiap akun.

> Untuk GitLab: **Preferences → SSH Keys**. Langkahnya sama.

---

## 4. Buat file `~/.ssh/config` dengan alias host

Alias inilah yang membuat satu laptop bisa memakai 4 kunci sekaligus. Buat/edit
berkas `C:\Users\<Anda>\.ssh\config`:

```bash
notepad ~/.ssh/config
```

Isi (sesuaikan nama host alias dan nama berkas kunci):

```sshconfig
# ---- Akun 1 ----
Host github-akun1
  HostName github.com
  User git
  IdentityFile ~/.ssh/id_akun1
  IdentitiesOnly yes

# ---- Akun 2 ----
Host github-akun2
  HostName github.com
  User git
  IdentityFile ~/.ssh/id_akun2
  IdentitiesOnly yes

# ---- Akun 3 ----
Host github-akun3
  HostName github.com
  User git
  IdentityFile ~/.ssh/id_akun3
  IdentitiesOnly yes

# ---- Akun 4 ----
Host github-akun4
  HostName github.com
  User git
  IdentityFile ~/.ssh/id_akun4
  IdentitiesOnly yes
```

Penjelasan singkat:

- `Host github-akun1` → nama alias yang dipakai di URL repo.
- `HostName github.com` → tujuan sebenarnya.
- `IdentitiesOnly yes` → **wajib**, supaya SSH hanya memakai kunci yang ditunjuk
  dan tidak mencoba kunci akun lain.

### Uji tiap kunci

```bash
ssh -T git@github-akun1
ssh -T git@github-akun2
ssh -T git@github-akun3
ssh -T git@github-akun4
```

Yang benar, tiap perintah menjawab dengan nama akun yang berbeda:

```
Hi nama-akun1! You've successfully authenticated, but GitHub does not provide shell access.
```

Kalau muncul `Permission denied (publickey)`, lihat bagian **Troubleshooting**.

---

## 5. Pakai alias saat clone / ubah remote

Format URL repo memakai alias, **bukan** `github.com`:

```bash
# clone baru
git clone git@github-akun1:username-akun1/nama-repo.git ~/kerja/akun1/nama-repo

# repo yang sudah ada: ganti remote-nya
cd ~/kerja/akun1/nama-repo
git remote set-url origin git@github-akun1:username-akun1/nama-repo.git
git remote -v
```

Setelah ini `git push` / `git pull` **tidak akan membuka browser atau meminta
password lagi** — SSH langsung memakai kunci yang tepat.

> Catatan: repo yang sudah memakai HTTPS (`https://github.com/...`) akan tetap
> memakai Windows Credential Manager dan bisa memicu login browser. Ganti semuanya
> ke URL alias SSH di atas.

---

## 6. Identitas commit otomatis per folder (`includeIf`)

Supaya `user.name`/`user.email` tidak salah akun, atur global hanya sebagai
cadangan, lalu tambahkan aturan per folder di `~/.gitconfig`:

```bash
git config --global user.name "Nama Cadangan"
git config --global user.email "cadangan@contoh.com"
notepad ~/.gitconfig
```

Tambahkan blok berikut di akhir berkas (path pakai garis miring `/`):

```ini
[includeIf "gitdir:C:/Users/<Anda>/kerja/akun1/"]
    path = ~/.gitconfig-akun1

[includeIf "gitdir:C:/Users/<Anda>/kerja/akun2/"]
    path = ~/.gitconfig-akun2

[includeIf "gitdir:C:/Users/<Anda>/kerja/akun3/"]
    path = ~/.gitconfig-akun3

[includeIf "gitdir:C:/Users/<Anda>/kerja/akun4/"]
    path = ~/.gitconfig-akun4
```

Lalu buat empat berkas identitas:

```bash
printf '[user]\n\tname = Nama Akun 1\n\temail = email-akun1@contoh.com\n' > ~/.gitconfig-akun1
printf '[user]\n\tname = Nama Akun 2\n\temail = email-akun2@contoh.com\n' > ~/.gitconfig-akun2
printf '[user]\n\tname = Nama Akun 3\n\temail = email-akun3@contoh.com\n' > ~/.gitconfig-akun3
printf '[user]\n\tname = Nama Akun 4\n\temail = email-akun4@contoh.com\n' > ~/.gitconfig-akun4
```

Cek hasilnya dari dalam folder masing-masing:

```bash
cd ~/kerja/akun1 && git config user.email   # harus email akun 1
cd ~/kerja/akun2 && git config user.email   # harus email akun 2
```

Kalau nama/email di akun GitHub berbeda dari ini, commit tetap bisa di-push, tetapi
tidak akan terhubung ke profil akun tersebut. Pastikan email-nya cocok (atau pakai
email `no-reply` dari GitHub masing-masing).

---

## 7. Browser: profil Chrome terpisah untuk Freebuff

Ini bagian yang menghilangkan logout–login di browser. Chrome menyimpan cookie per
**profil**, bukan per tab.

1. Buka Chrome → klik ikon profil di kanan atas → **Add** / **Tambah**.
2. Buat 4 profil, misalnya: `Akun 1`, `Akun 2`, `Akun 3`, `Akun 4`.
3. Buka masing-masing profil, login ke akun GitHub yang sesuai **satu kali saja**.
4. Buka `freebuff.com` (atau aplikasi web Anda) di profil yang sesuai.
5. Buka jendela tiap profil bersamaan: menu **⋮ → New window** pada profil tersebut,
   atau klik kanan ikon profil → **Open in new window**.

Hasilnya: 4 sesi login berjalan bersamaan, masing-masing di jendela sendiri. Tidak
ada lagi logout–login.

Tips tambahan:

- **Pin profil ke taskbar**: di Chrome, buka profil → **⋮ → Cast, save and share →
  Install page as app** (atau buat shortcut `chrome.exe --profile-directory="Profile 1"`).
- Beri nama profil sesuai akun agar tidak tertukar.
- Jangan pakai **mode Incognito** untuk ini — cookie-nya hilang saat ditutup.
- Kalau memakai Firefox: gunakan **Firefox Multi-Account Containers** atau profil
  terpisah lewat `firefox -P`.

---

## 8. Opsional: GitHub CLI dengan banyak akun

Kalau memakai `gh` (misalnya untuk membuat repo/PR), `gh` mendukung banyak akun:

```bash
gh auth login          # ulangi 4x, pilih akun yang berbeda tiap kali
gh auth status         # lihat semua akun terdaftar
gh auth switch         # pindah akun aktif
gh auth switch --user nama-akun2
```

Karena `gh` menyimpan token per akun, `gh auth switch` cukup — tidak perlu login
ulang browser. Untuk repo tertentu, pastikan remote memakai alias SSH yang benar
agar push tetap masuk ke akun yang sesuai.

---

## 9. Agar passphrase tidak diminta terus (Windows)

Aktifkan ssh-agent sekali per sesi Git Bash:

```bash
eval "$(ssh-agent -s)"
ssh-add ~/.ssh/id_akun1
ssh-add ~/.ssh/id_akun2
ssh-add ~/.ssh/id_akun3
ssh-add ~/.ssh/id_akun4
```

Supaya otomatis saat Windows login, aktifkan service **OpenSSH Authentication Agent**
(`services.msc` → cari *OpenSSH Authentication Agent* → **Automatic** → **Start**),
lalu tambahkan ke `~/.bashrc`:

```bash
if [ -z "$SSH_AUTH_SOCK" ]; then
  eval "$(ssh-agent -s)" > /dev/null
fi
```

Kalau kunci dibuat **tanpa** passphrase, langkah ini sebenarnya tidak wajib.

---

## 10. Cheat sheet harian

```bash
# Masuk ke akun tertentu (cukup pindah folder)
cd ~/kerja/akun3/nama-repo

# Cek identitas & remote yang sedang dipakai
git config user.name && git config user.email
git remote -v

# Push/pull seperti biasa — tidak ada prompt login
git pull
git push

# Cek kunci mana yang dipakai sebuah remote
ssh -T git@github-akun3

# Pindah akun gh (kalau memakai GitHub CLI)
gh auth switch --user nama-akun3
```

Di browser: buka jendela profil Chrome akun yang dituju. Selesai.

---

## 11. Troubleshooting

| Gejala | Penyebab umum | Perbaikan |
|---|---|---|
| `Permission denied (publickey)` | Kunci belum terdaftar, atau alias salah | `ssh -T git@github-akunX`, cek `~/.ssh/config`, pastikan `IdentitiesOnly yes` |
| Masih muncul login browser saat push | Remote masih `https://github.com/...` | `git remote set-url origin git@github-akunX:user/repo.git` |
| Push masuk ke akun yang salah | `user.email`/remote salah | Cek `git config --local --list`, perbaiki remote & `includeIf` |
| `Key is already in use` di GitHub | Satu kunci dipakai 2 akun | Buat kunci baru untuk akun kedua (`ssh-keygen -f ~/.ssh/id_akunX`) |
| `Bad owner or permissions on ~/.ssh/config` (Windows) | Izin berkas terlalu terbuka | `chmod 600 ~/.ssh/config ~/.ssh/id_akun*` di Git Bash |
| `includeIf` tidak berlaku | Path tidak cocok / garis miring terbalik | Pakai `gitdir:C:/Users/<Anda>/kerja/akun1/` (garis miring `/`, akhiri `/`) |
| Chrome tetap 1 sesi | Memakai jendela profil yang sama | Pastikan **New window** dari profil berbeda, bukan tab baru |
| `ssh-agent` tidak menyimpan passphrase | Service belum aktif | Aktifkan *OpenSSH Authentication Agent* seperti bagian 9 |

---

## 12. Checklist migrasi (±30 menit, sekali saja)

- [ ] Buat folder `~/kerja/akun1` … `akun4`.
- [ ] Buat 4 kunci SSH (bagian 2).
- [ ] Tempel tiap kunci publik ke akun GitHub yang benar (bagian 3).
- [ ] Tulis `~/.ssh/config` dengan 4 alias (bagian 4).
- [ ] `ssh -T git@github-akun1` … `akun4` semuanya berhasil.
- [ ] Ganti remote repo lama ke URL alias SSH (bagian 5).
- [ ] Atur `includeIf` + 4 berkas identitas (bagian 6).
- [ ] Buat 4 profil Chrome dan login sekali di masing-masing (bagian 7).
- [ ] Uji: buka 4 jendela profil, jalankan `git push` di 4 folder — tanpa logout/login.

Setelah checklist ini selesai, rutinitas "logout–login per akun" tidak diperlukan lagi.

---

## Lampiran — konfigurasi yang sudah terpasang di laptop ini (4 Des 2026)

Kunci SSH dan `~/.ssh/config` sudah dibuat. Tabel ini adalah nilai nyata yang
terpasang, jadi pakai nama alias di bawah (bukan `akun1`…`akun4`).

| Keperluan | Alias SSH | Berkas kunci | Username GitHub | Email |
|---|---|---|---|---|
| Tool Tukin | `github-tooltukin` | `~/.ssh/id_tooltukin` | bastantabangun2024-ind | bastantabangun2024@gmail.com |
| Gereja GPIB Banda Aceh | `github-gpib` | `~/.ssh/id_gpib` | gpibbandaacehreal-arch | gpibbandaacehreal@gmail.com |
| IMKKSA Karo | `github-imkksa` | `~/.ssh/id_imkksa` | imkksabandaaceh-web | imkksabandaaceh@gmail.com |
| Penyuluhan Agama Kristen Aceh | `github-penyuluhan` | `~/.ssh/id_penyuluhan` | penyuluhagama-aceh | penyuluhagamakristenaceh@gmail.com |

Status 4 Des 2026: keempat kunci sudah ditempel ke akun masing-masing dan
`ssh -T` untuk keempat alias berhasil (balasan `Hi <username>!`). Repo di folder
proyek ini (`tool-tukin`) sudah dipindahkan ke
`git@github-tooltukin:bastantabangun2024-ind/tool-tukin.git` dengan identitas lokal
`bastantabangun2024-ind <bastantabangun2024@gmail.com>`.

### Yang masih perlu dilakukan (butuh login tiap akun GitHub)

1. Buka `~/.ssh/id_<nama>.pub` lalu tempel isinya ke akun GitHub yang sesuai:
   **Settings → SSH and GPG keys → New SSH key**. Satu kunci untuk satu akun.
2. Setelah semua kunci ditempel, uji dari Git Bash:

   ```bash
   ssh -T git@github-tooltukin
   ssh -T git@github-gpib
   ssh -T git@github-imkksa
   ssh -T git@github-penyuluhan
   ```

   Balasan yang benar menyebut nama akun masing-masing, misalnya
   `Hi nama-akun! You've successfully authenticated...`.
3. Ganti remote repo yang sudah ada ke alias yang sesuai, contoh:

   ```bash
   git remote set-url origin git@github-tooltukin:<username-github>/<nama-repo>.git
   git remote set-url origin git@github-gpib:<username-github>/<nama-repo>.git
   ```

   Ganti `<username-github>` dengan username GitHub akun tersebut (bukan email).
4. ~~Opsional: buat folder kerja dan `includeIf`~~ — **sudah dibuat**, lihat bagian
   berikut.

### Folder kerja & launcher browser (sudah dibuat 4 Des 2026)

Folder `~/kerja/tooltukin`, `~/kerja/gpib`, `~/kerja/imkksa`, `~/kerja/penyuluhan`
sudah ada, dan `~/.gitconfig` sudah memuat blok `includeIf` untuk keempatnya:

| Folder | Identitas commit otomatis |
|---|---|
| `~/kerja/tooltukin` | bastantabangun2024-ind &lt;bastantabangun2024@gmail.com&gt; |
| `~/kerja/gpib` | gpibbandaacehreal-arch &lt;gpibbandaacehreal@gmail.com&gt; |
| `~/kerja/imkksa` | imkksabandaaceh-web &lt;imkksabandaaceh@gmail.com&gt; |
| `~/kerja/penyuluhan` | penyuluhagama-aceh &lt;penyuluhagamakristenaceh@gmail.com&gt; |

Clone repo tiap akun ke folder pasangannya, lalu remote-nya memakai alias SSH:

```bash
git clone git@github-gpib:gpibbandaacehreal-arch/<nama-repo>.git ~/kerja/gpib/<nama-repo>
```

Di Desktop (`D:\OneDrive\Desktop`) ada 5 launcher:

- `Freebuff - Tool Tukin.cmd`
- `Freebuff - GPIB Banda Aceh.cmd`
- `Freebuff - IMKKSA Karo.cmd`
- `Freebuff - Penyuluhan.cmd`
- `Buka Semua Freebuff.cmd` — membuka keempatnya sekaligus.

Tiap launcher menjalankan Chrome dengan `--user-data-dir` sendiri di
`C:\Users\HP\chrome-akun\<nama>`, sehingga cookie dan login Freebuff tiap akun
terpisah dan keempatnya bisa terbuka bersamaan. Cukup login GitHub **sekali** di
tiap jendela; setelah itu tidak perlu logout–login lagi.
