# Telegram Cloud Drive (Teldrive)

Mengubah akun Telegram menjadi "Google Drive" pribadi dengan **Teldrive** — project
open-source yang sudah jadi, bukan dibangun dari nol.

- Repo: <https://github.com/tgdrive/teldrive> (Go, ~3.2k stars; catatan lisensi: lihat `THIRD_PARTY.md`)
- Dokumentasi: <https://tgdrive.github.io/teldrive/>
- Fitur: web UI mirip Drive, upload/download/stream file, multi-user, integrasi rclone
  (bisa di-mount jadi drive huruf di Windows: `T:`), API HTTP.
- Penyimpanan file aslinya ada di server Telegram (channel privat yang dibuat otomatis
  oleh Teldrive). Database PostgreSQL hanya menyimpan metadata.

## Isi folder

| File             | Fungsi                                                        |
| ---------------- | ------------------------------------------------------------- |
| `compose.yaml`   | Teldrive + PostgreSQL, dijalankan dengan Docker Compose        |
| `.env`           | Password database & kunci rahasia (SUDAH dibuatkan)           |
| `.env.example`   | Contoh format `.env` kalau mau bikin ulang di mesin lain       |
| `rclone.conf.example` | Contoh config rclone untuk mount sebagai drive           |
| `scripts/`       | `up.ps1`, `backup.ps1`, `mount-drive.ps1`                      |
| `LICENSE`        | Lisensi MIT untuk isi repo ini                                 |
| `THIRD_PARTY.md` | Atribusi Teldrive, PostgreSQL, rclone, dll.                    |
| `.github/`       | CI validasi compose + Dependabot                               |

> **PENTING:** `.env` berisi kunci rahasia. Jangan di-commit ke git / dibagikan.
> Tanpa `DATA_KEY` yang sama, sesi Telegram yang tersimpan tidak bisa dibuka lagi.

## 1. Jalankan

Prasyarat: Docker Desktop, dan akun Telegram.

```powershell
docker compose up -d
docker compose logs -f teldrive
```

Tunggu sampai log berhenti di pesan server listening, lalu buka:

<http://127.0.0.1:8090>

## 2. Login

1. Buka UI di browser, masukkan **nomor telepon** Telegram (format `+62...`).
2. Masukkan **kode OTP** yang dikirim Telegram.
3. Kalau akun punya **password 2FA**, masukkan juga.
4. Teldrive otomatis membuat channel privat untuk menyimpan file.

## 3. Batasi siapa yang boleh login (disarankan)

Secara default, siapa pun yang bisa membuka UI dan punya akun Telegram bisa login.
Tambahkan username Telegram-mu di `compose.yaml`:

```yaml
TELDRIVE_SECURITY_ALLOWED_USERS: username_kamu
```

lalu `docker compose up -d` lagi.

## 4. Pakai sehari-hari

```powershell
.\scripts\up.ps1           # nyalakan Docker Desktop bila perlu + jalankan Teldrive
docker compose up -d       # jalankan
docker compose stop        # hentikan (data tetap aman)
docker compose logs -f     # lihat log
docker compose pull        # ambil versi image terbaru
docker compose up -d       # terapkan update
```

## 5. Opsional: mount sebagai drive di Windows (rclone)

Supaya muncul sebagai drive `T:` di File Explorer:

1. Install [rclone](https://rclone.org/downloads/) dan [WinFsp](https://winfsp.dev/).
2. Buat API key di UI Teldrive (menu pengaturan/API keys).
3. Salin `rclone.conf.example` ke `%APPDATA%\rclone\rclone.conf` dan isi `api_key`.
4. Mount:

```powershell
.\scripts\mount-drive.ps1          # atau manual:
rclone mount teldrive: T: --vfs-cache-mode full --vfs-cache-max-size 20G
```

## 6. Backup

- Backup `.env` (kunci rahasia) di tempat aman.
- Backup database + `.env` sekaligus:

```powershell
.\scripts\backup.ps1
```

- Atau manual:

```powershell
docker compose exec postgres pg_dumpall -U teldrive | Set-Content backup-teldrive.sql
```

## 7. Publish ke GitHub

Repo ini sudah di-commit pertama kali di branch `main` dengan identitas git
lokal (hanya untuk repo ini). Tinggal:

1. Buat repository **kosong** (tanpa README) di GitHub.
2. Jalankan di folder ini:

```powershell
git remote add origin https://github.com/USERNAME/NAMA-REPO.git
git push -u origin main
```

> Sebelum push, cek sekali lagi: `git status` tidak boleh menampilkan `.env`.

## Lisensi & atribusi

- Isi repo ini (konfigurasi, dokumentasi, script) dilisensikan
  [MIT](LICENSE).
- Kode Teldrive **tidak** disalin ke repo ini; ia dijalankan dari image resmi
  `ghcr.io/tgdrive/teldrive`. Teldrive tidak menerbitkan lisensi, jadi semua hak
  kode tersebut tetap milik pembuatnya. Detail: [`THIRD_PARTY.md`](THIRD_PARTY.md).
- Repo ini bukan afiliasi Teldrive, Telegram, rclone, maupun PostgreSQL.

## Catatan keamanan & batasan

- Ini bukan backup sejati: file ada di server Telegram dan bisa hilang kalau akun
  kena limit/ban atau channel dihapus. **Jangan jadikan satu-satunya tempat
  menyimpan data penting.**
- Ikuti syarat layanan Telegram; Telegram melarang penggunaan sebagai CDN umum,
  tapi pemakaian pribadi wajar.
- Jangan buka port ke internet tanpa HTTPS/reverse proxy (lihat docs bagian
  *Deployment*).
- Ada juga alternatif lain kalau perlu klien desktop: TeleDrive
  (<https://github.com/senapati484/teledrive>), atau WebDAV lewat
  telegram-files untuk mount tanpa UI.
