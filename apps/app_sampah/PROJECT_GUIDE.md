## App Sampah - Aplikasi Petugas Retribusi Sampah

> Aplikasi mobile Flutter untuk petugas retribusi sampah di Pemda Taput
> - Lihat daftar tagihan pelanggan yang jatuh tempo
> - Catat pembayaran retribusi sampah
> - Kelola profil petugas dan dashboard

---

## 🏗️ Project Structure

### Feature-Based Architecture

```
lib/
├── main.dart                 # Entry point aplikasi
├── features/                 # Fitur aplikasi
│   ├── auth/                 # Authentication
│   │   ├── cubit/           # State management
│   │   ├── data/            # Repository & datasource
│   │   ├── view/            # UI Pages
│   │   └── auth.dart        # Barrel export
│   ├── home/                 # Dashboard
│   │   ├── cubit/
│   │   ├── view/
│   │   └── home.dart
│   ├── tagihan/              # Invoice list
│   │   ├── cubit/
│   │   ├── data/            # Models
│   │   ├── view/
│   │   └── tagihan.dart
│   ├── pembayaran/           # Payment
│   │   ├── cubit/
│   │   ├── view/
│   │   └── pembayaran.dart
│   └── profil/               # User profile
│       ├── cubit/
│       ├── view/
│       └── profil.dart
└── core/
    ├── routes/              # Router configuration
    ├── constants/           # App strings & constants
    └── injection/           # Dependency injection
```

### Architecture Layers

1. **Presentation (View)** - UI Pages & Widgets
2. **State Management (Cubit)** - BLoC pattern untuk business logic
3. **Data** - Repository, Models, API calls
4. **Core** - Utilities, routing, dependency injection

---

## 🚀 Getting Started

### Prerequisites

- Flutter >= 3.19.0
- Dart >= 3.3.0
- Android SDK (untuk emulator testing)

### Setup

1. **Install dependencies**
   ```bash
   cd apps/app_sampah
   flutter pub get
   ```

2. **Run app**
   ```bash
   # Development (staging API)
   # Chrome / web (lokal)
flutter run -d chrome --dart-define-from-file=$(pwd)/.env.web

# Android emulator (lokal)
flutter run --dart-define-from-file=$(pwd)/.env.local

# Staging
flutter run --dart-define-from-file=$(cd ../.. && pwd)/.env.staging

   # Production
   flutter run --dart-define-from-file=../../.env.production
   ```

3. **Run tests**
   ```bash
   flutter test
   ```

---

## 📱 Features

### 1. Authentication (auth)
- Login dengan email & password
- Token-based authentication
- Secure token storage

### 2. Dashboard (home)
- Overview statistik tagihan
- Total pembayaran bulan ini
- Quick action buttons
- Recent activity

### 3. Invoice List (tagihan)
- Daftar tagihan pelanggan
- Filter berdasarkan status (belum lunas, jatuh tempo, lunas)
- Search pelanggan
- Pull-to-refresh
- Pagination support

### 4. Payment (pembayaran)
- Input jumlah pembayaran
- Pilih metode pembayaran (cash, transfer, kartu)
- Catatan pembayaran
- Success/failure confirmation

### 5. User Profile (profil)
- View profil petugas
- Edit profil (nama, HP, alamat)
- Logout

---

## 🛠️ Tech Stack

### Core Dependencies
- **flutter_bloc**: State management
- **go_router**: Navigation
- **equatable**: Equality comparison
- **get_it**: Dependency injection
- **intl**: Localization & formatting

### Shared Packages
- **core_auth**: Authentication utilities
- **core_network**: API client & network
- **core_ui**: Design system & UI components

---

## 🎯 State Management with Cubit

### Pattern

Setiap feature memiliki:
- **`*State`** - Immutable state classes
- **`*Cubit`** - State management logic
- **View** - Widget yang listen ke state changes

### Contoh: Auth Flow

```dart
// In page
BlocBuilder<AuthCubit, AuthState>(
  builder: (context, state) {
    if (state is AuthSuccess) {
      // Navigate to home
    } else if (state is AuthFailure) {
      // Show error
    }
  },
);

// Trigger action
context.read<AuthCubit>().login(email: '...', password: '...');
```

---

## 🔄 Navigation with GoRouter

### Define Routes
Routes didefinisikan di `core/routes/app_router.dart`:
- `/login` - Login page
- `/home` - Home dashboard
- `/tagihan` - Invoice list
- `/pembayaran?tagihanId=xxx&amount=yyy` - Payment
- `/profil` - User profile

### Navigate
```dart
// Using context extension
context.goHome();
context.goTagihan();
context.goPembayaran(tagihanId: '123', amount: 250000);

// Or using GoRouter directly
GoRouter.of(context).push('/tagihan');
```

---

## 💉 Dependency Injection with GetIt

### Setup
```dart
// Di injection.dart
final getIt = GetIt.instance;

void setupInjection() {
  getIt.registerSingleton<AuthRepository>(AuthRepository());
  // ...
}
```

### Usage
```dart
final authRepo = getIt<AuthRepository>();
```

---

## 📝 Code Conventions

### Naming
- `*Cubit` - State management classes
- `*State` - State classes
- `*Page` - Full-screen widgets
- `*Model` - Data models
- `*Repository` - Data layer

### Formatting
- Use `const` for compile-time constants
- Prefer single quotes di Dart
- Max line length: 80-100 chars
- Use meaningful variable names

### Documentation
- Add comments untuk complex logic
- Document function parameters
- Use /// untuk public APIs

---

## 🧪 Testing

### Unit Tests
```bash
flutter test test/features/auth/cubit/auth_cubit_test.dart
```

### Widget Tests
```bash
flutter test test/features/auth/view/login_page_test.dart
```

### Run All Tests
```bash
flutter test
```

---

## 🔐 Environment Configuration

Setup environment variables di `.env.staging` dan `.env.production`:

```env
# API Configuration
API_BASE_URL=https://api.dev.taput.go.id
API_TIMEOUT=30

# Feature Flags
ENABLE_ANALYTICS=false
```

---

## 🐛 Common Issues

### Issue: Emulator tidak terdeteksi dari WSL
**Solution**: 
```bash
export ADB_SERVER_SOCKET=tcp:$(awk '/nameserver/ {print $2; exit}' /etc/resolv.conf):5037
adb devices
flutter devices
```

### Issue: Hot reload tidak bekerja
**Solution**: 
```bash
flutter clean
flutter pub get
flutter run
```

### Issue: Build error: permission denied
**Solution**: 
```bash
chmod +x android/gradlew
flutter clean
```

---

## 📚 Additional Resources

- [Flutter Documentation](https://flutter.dev/docs)
- [go_router Guide](https://pub.dev/packages/go_router)
- [BLoC Pattern](https://bloclibrary.dev)
- [Monorepo Best Practices](../../docs/MOBILE_DEV_GUIDE.md)

---

## 🤝 Contributing

Sebelum submit PR, pastikan:
1. Code sudah lint-free: `flutter analyze`
2. Tests semua pass: `flutter test`
3. Follow code conventions
4. Add documentation jika ada fitur baru

---

## 📄 License

Internal - Pemda Taput 2026

---

## 👨‍💻 Authors

- **Petugas Development Team** - Initial setup

---

## 📞 Support

Hubungi team development untuk bantuan dan pertanyaan.
