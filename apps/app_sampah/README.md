# app_sampah — Petugas Retribusi Sampah

Aplikasi Flutter untuk petugas retribusi kebersihan/sampah Pemda Tapanuli Utara.

## Fitur

- **Login** — autentikasi JWT 2-step (via `core_auth`)
- **Dashboard** — statistik tagihan & pembayaran hari ini
- **Daftar Tagihan** — lihat tagihan retribusi kebersihan jatuh tempo
- **Catat Pembayaran** — rekam pembayaran cash + pilih metode
- **Profil** — data petugas + logout

## Menjalankan

### VS Code
`Ctrl+Shift+D` → pilih **"app_sampah (Chrome - local)"** → `F5`

### Terminal
```bash
cd apps/app_sampah
flutter run -d chrome --dart-define-from-file=$(pwd)/.env.web    # Chrome
flutter run --dart-define-from-file=$(pwd)/.env.local             # Android emulator
```

### Melos
```bash
melos run run:sampah              # staging (default)
melos run run:sampah:local        # backend lokal
```

### Staging
```bash
cd apps/app_sampah
flutter run --dart-define-from-file=.env.staging
```
Login: `petugas.sampah` / `password`

## Environment

| File | Backend |
|---|---|
| `.env.staging` | `https://pajak-platform.manoume.com` — staging (`MOBILE_SAMPAH`) |
| `.env.web` | `http://localhost:18088` — untuk Chrome |
| `.env.local` | `http://127.0.0.1:18088` — untuk Android emulator / lokal |

## Detail Structure

Lihat [PROJECT_GUIDE.md](PROJECT_GUIDE.md) untuk panduan lengkap struktur fitur & arsitektur.

**Last Updated:** 20 Maret 2026
