# Repository Greener - indrwjyn

[![Greener and Greener](https://img.shields.io/badge/Repo%20Greener-Automatic%20Contribution-green)](https://github.com/indrwjyn/repository-greener)

## Apa ini?
Repository ini berjalan otomatis menggunakan GitHub Actions untuk menambah commit harian agar contribution graph GitHub tetap hijau setiap hari.

## Cara kerja
- Workflow berjalan 4x sehari (00:00, 06:00, 12:00, 18:00 WIB)
- Setiap run membuat 1-4 commit otomatis
- Setiap commit memperbarui `green.log` dan `README.md`
- Semua aktivitas tercatat di contribution graph akun `indrwjyn`

## Struktur
```
.github/workflows/green.yml  # Workflow utama
green.log                     # Log commit otomatis
README.md                     # Deskripsi repo + update timestamp
```

## Kontribusi
Kamu bisa menambah commit manual kapan saja, atau tinggalkan saja dan biarkan GitHub Actions yang mengurusnya.

---
*Last updated: auto-commit oleh GitHub Actions*
