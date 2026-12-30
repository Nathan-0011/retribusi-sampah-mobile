# app_retribusi — Wajib Retribusi (Masyarakat)

Aplikasi Flutter untuk masyarakat/wajib retribusi Pemda Tapanuli Utara.

## Fitur

- **Login** — autentikasi JWT 2-step (via `core_auth`)
- **Dashboard** — ringkasan tagihan aktif & jatuh tempo
- **Daftar Tagihan** — lihat semua tagihan (aset, pasar, sampah)
- **Detail Tagihan** — informasi lengkap & tombol bayar
- **Pembayaran** — proses pembayaran online multi-metode
- **Riwayat** — riwayat transaksi pembayaran
- **Profil** — data pengguna + logout

## Struktur

```
lib/
├── main.dart
├── app.dart
├── core/
│   ├── theme/        # AppColors, AppTheme
│   └── widgets/      # GradientCard, StatusChip, dll
├── features/
│   ├── auth/         # LoginScreen
│   ├── dashboard/    # HomeScreen
│   ├── tagihan/      # TagihanListScreen, TagihanDetailScreen
│   ├── bayar/        # BayarScreen
│   ├── profil/       # ProfilScreen
│   └── riwayat/      # RiwayatScreen
├── router/           # app_router.dart (go_router)
└── scaffold/         # MainScaffold (bottom nav)
```

## Menjalankan

### VS Code
`Ctrl+Shift+D` → pilih **"app_retribusi (Chrome - local)"** → `F5`

### Terminal
```bash
cd apps/app_retribusi
flutter run -d chrome --dart-define-from-file=$(pwd)/.env.web    # Chrome
flutter run --dart-define-from-file=$(pwd)/.env.local             # Android emulator
```

### Melos
```bash
melos run run:retribusi           # Android/Chrome, staging (default)
ENV=local melos run run:retribusi # Android/Chrome, backend lokal
```

## Environment

| File | Backend |
|---|---|
| `.env.web` | `http://localhost:18088` — untuk Chrome |
| `.env.local` | `http://10.0.2.2:18088` — untuk Android emulator |

## API Endpoints

```
POST /auth/api/login
POST /auth/api/issue
GET  /bills/api/my-bills
GET  /bills/api/bills/{id}
POST /payments/api/pay
GET  /payments/api/methods
```

## Dependencies

- `flutter_bloc` — state management
- `go_router` — navigasi
- `google_fonts` — tipografi
- `core_auth`, `core_network`, `core_ui` — shared packages

**Last Updated:** 20 Maret 2026
