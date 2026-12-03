# repository-green

Script kecil untuk mengisi activity log dan membuat commit dengan tanggal tertentu. Cocok sebagai penanda kebiasaan harian. Grafik hijau bukan ukuran skill, jadi jangan dijadikan satu-satunya bukti kemampuan.

## Setup

1. Buat repo kosong di GitHub, lalu clone dan salin isi folder ini ke dalamnya.
2. Pastikan email commit sudah **terverifikasi** di akun GitHub (Settings > Emails).
3. Jalankan:

```bash
chmod +x green.sh
./green.sh --days 30 --natural --email kamu@contoh.com --push
```

## Contoh

```bash
./green.sh --days 7 --dry-run                       # simulasi
./green.sh --start 2026-01-01 --end 2026-03-31 --weekdays-only
./green.sh --days 1 --message "docs(log): {date} {time}"
```

## Otomatis harian lewat GitHub Actions

1. Repo > Settings > Secrets and variables > Actions > tab **Variables**.
2. Tambah `GIT_NAME` dan `GIT_EMAIL` (email terverifikasi milikmu).
3. Workflow `.github/workflows/daily.yml` jalan tiap hari 20:17 WIB. Bisa dites lewat tab Actions > Run workflow.

Catatan: jadwal GitHub Actions bisa tertunda, dan workflow terjadwal di repo yang lama tidak aktif dapat dinonaktifkan otomatis.

## Syarat agar kotak jadi hijau

- Email author terverifikasi dan terhubung ke akunmu.
- Commit ada di default branch.
- Repo milikmu atau kamu kolaborator.
- Untuk repo private, aktifkan "Include private contributions" di profil.
