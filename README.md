# 📱 AGRILINK MBG — Flutter App

Aplikasi Android untuk platform digital pertanian AGRILINK MBG.

## 🚀 Cara Menjalankan

### Prasyarat
- Flutter SDK >= 3.0.0
- Android Studio / VS Code
- Device Android atau Emulator

### 1. Install Dependencies
```bash
flutter pub get
```

### 2. Konfigurasi API URL

Buka `lib/utils/constants.dart`:

```dart
// Untuk emulator Android (akses localhost PC)
static const String baseUrl = 'http://10.0.2.2:8000/api/v1';

// Untuk device fisik (ganti dengan IP komputer kamu)
static const String baseUrl = 'http://192.168.1.XXX:8000/api/v1';
```

Dan `lib/models/product.dart`:
```dart
class AppBaseUrl {
  static const String storage = 'http://10.0.2.2:8000/storage';
  // atau: static const String storage = 'http://192.168.1.XXX:8000/storage';
}
```

### 3. Pastikan Backend Berjalan

```bash
# Di folder agrilink-mbg (Laravel)
php artisan serve --host=0.0.0.0 --port=8000
```

`--host=0.0.0.0` penting agar bisa diakses dari device fisik/emulator.

### 4. Jalankan App

```bash
flutter run
```

---

## 📁 Struktur Project

```
lib/
├── main.dart                    # Entry point + Splash Screen
├── models/
│   ├── user.dart               # Model User & Farmer
│   ├── product.dart            # Model Product & Category
│   └── mbg_request.dart        # Model MBGRequest & Item
├── services/
│   ├── api_service.dart        # HTTP client & semua API calls
│   └── auth_provider.dart      # State management autentikasi
├── screens/
│   ├── auth/
│   │   └── login_screen.dart   # Halaman login + demo accounts
│   ├── dashboard/
│   │   └── home_tab.dart       # Beranda utama
│   ├── marketplace/
│   │   └── product_detail_screen.dart
│   ├── mbg/
│   │   ├── mbg_list_screen.dart    # List pengadaan + transparansi
│   │   └── mbg_detail_screen.dart  # Detail & daftar penawaran
│   ├── profile/
│   │   └── profile_screen.dart
│   └── main_screen.dart        # Bottom navigation
├── widgets/
│   └── common_widgets.dart     # Reusable UI components
└── utils/
    ├── theme.dart              # Warna, font, tema global
    └── constants.dart          # URL & konstanta
```

---

## 🔌 API Endpoints yang Digunakan

| Method | Endpoint | Keterangan |
|--------|----------|------------|
| POST | `/api/v1/login` | Login & dapat token |
| POST | `/api/v1/logout` | Logout |
| GET | `/api/v1/me` | Data user yang login |
| GET | `/api/v1/products` | Daftar produk |
| GET | `/api/v1/products/{id}` | Detail produk |
| GET | `/api/v1/categories` | Kategori produk |
| GET | `/api/v1/mbg/open` | Pengadaan MBG aktif |
| GET | `/api/v1/mbg/transparency` | Data transparansi |
| GET | `/api/v1/mbg/{id}/bids` | Daftar penawaran |

---

## 📱 Fitur Aplikasi

- ✅ **Splash Screen** animasi dengan logo
- ✅ **Login** dengan demo accounts
- ✅ **Beranda** — kategori, produk unggulan, banner MBG
- ✅ **Detail Produk** — foto, info petani, quantity selector
- ✅ **Pengadaan MBG** — list aktif & tab transparansi
- ✅ **Detail Pengadaan** — daftar penawaran transparan dengan ranking
- ✅ **Profil** — info user, data kebun petani, logout
- ✅ **Pull to Refresh** di semua halaman
- ✅ **Dark navbar** + gradient cards

---

## 🎨 Design System

| Elemen | Value |
|--------|-------|
| Font Display | Syne (Bold/ExtraBold) |
| Font Body | DM Sans |
| Primary | #1A7A4A |
| Primary Dark | #0F5C35 |
| Primary Light | #4ADE80 |
| Background | #F0F7F0 |
| Dark | #0F1F0F |

---

## 📦 Build APK

```bash
flutter build apk --release
```

APK tersedia di: `build/app/outputs/flutter-apk/app-release.apk`

---

## 🔧 Troubleshooting

**Tidak bisa connect ke API:**
- Pastikan Laravel jalan dengan `--host=0.0.0.0`
- Ganti IP di `constants.dart` dan `product.dart`
- Untuk emulator: gunakan `10.0.2.2` (bukan `localhost`)
- Untuk device fisik: gunakan IP WiFi komputer

**Font tidak muncul:**
- Tambahkan file font Syne ke `assets/fonts/`
- Atau hapus font dari `pubspec.yaml` (akan pakai Google Fonts otomatis)
# Agrilink-MBG-flutter-version
