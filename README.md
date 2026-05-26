# STPI Mobile App
## Aplikasi Flutter untuk Mitra & Kader Stop TB Partnership Indonesia

---

## Fitur Lengkap

### ✅ 1. Halaman Login Mobile
- Form login dengan validasi email & password
- Loading indicator saat proses autentikasi
- Link "Lupa Password"
- Desain branded STPI dengan gradient biru

### ✅ 2. Halaman Beranda (Dashboard)
- Sapaan personalisasi nama pengguna
- Ringkasan statistik (total laporan, divalidasi, klinik)
- Aksi cepat: Buat Laporan, Klinik Terdekat, Dokumen, Status Laporan
- 3 laporan terbaru dengan status badge
- Berita & Info TBC terkini (horizontal scroll)
- Tombol notifikasi

### ✅ 3. Fitur Klinik Terdekat (GPS + `/api/clinics/nearby`)
- Tombol "Lokasi Saya" untuk mengaktifkan GPS
- Kalkulasi jarak otomatis dari lokasi user (Haversine formula)
- Sorting berdasarkan jarak terdekat
- Search klinik berdasarkan nama/kota
- Filter berdasarkan tipe (Puskesmas, RS Umum, Klinik)
- Detail klinik: alamat, telepon, jam buka, layanan TBC
- Modal bottom sheet detail dengan tombol Telepon & Rute

### ✅ 4. Fitur Input Laporan Kegiatan dari HP
- Dropdown jenis kegiatan (Penyuluhan, Distribusi, Kunjungan, dll.)
- Input judul, lokasi, deskripsi
- Upload foto dokumentasi (image_picker)
- Validasi form lengkap
- Dialog konfirmasi sukses setelah submit
- Data langsung masuk ke daftar laporan

### ✅ 5. Fitur Lihat Status Laporan
- Tab Daftar Laporan dengan filter status
- Badge status: Menunggu (kuning), Divalidasi (hijau), Ditolak (merah)
- Detail laporan: judul, deskripsi, tanggal, lokasi, jenis, ID
- Filter chip: Semua / Menunggu / Divalidasi / Ditolak

### ✅ 6. Halaman Dokumen Kebijakan
- Daftar dokumen yang bisa dibuka/diunduh
- Search dokumen
- Filter kategori (Laporan Tahunan, Laporan Kegiatan)
- Preview dialog dengan info dokumen
- Tombol Unduh dengan SnackBar feedback

---

## Struktur Project

```
lib/
├── main.dart                       # Entry point
├── models/
│   ├── klinik_model.dart           # Model data klinik
│   └── laporan_model.dart          # Model laporan & dokumen
├── services/
│   └── data_service.dart           # Data layer (mock + API ready)
├── utils/
│   └── app_theme.dart              # Tema & warna STPI
└── screens/
    ├── login_screen.dart           # Halaman login
    ├── main_screen.dart            # Bottom nav wrapper
    ├── home_screen.dart            # Beranda / Dashboard
    ├── klinik_terdekat_screen.dart # Klinik terdekat + GPS
    ├── laporan_screen.dart         # Daftar laporan + tab
    ├── input_laporan_screen.dart   # Form input laporan + foto
    ├── dokumen_screen.dart         # Dokumen kebijakan
    └── profil_screen.dart          # Profil pengguna
```

---

## Setup & Jalankan

```bash
# Install dependencies
flutter pub get

# Jalankan di emulator/device
flutter run

# Build APK
flutter build apk --release
```

---

## Dependencies Utama

| Package             | Kegunaan                          |
|---------------------|-----------------------------------|
| geolocator          | GPS & lokasi pengguna             |
| permission_handler  | Request izin kamera & lokasi      |
| image_picker        | Upload foto dari galeri/kamera    |
| http                | API calls ke backend Laravel      |
| shared_preferences  | Simpan sesi login lokal           |
| intl                | Format tanggal Indonesia          |

---

## Koneksi ke Backend Laravel (KP-STPI)

Ubah base URL di `data_service.dart`:

```dart
static const baseUrl = 'https://your-stpi-api.com';

// Endpoint klinik terdekat
GET /api/clinics/nearby?lat={lat}&lng={lng}&radius=10
```

---

## Warna Brand STPI

| Warna         | Hex       |
|---------------|-----------|
| Primary       | #1A5C8E   |
| Primary Dark  | #0D3D6B   |
| Success       | #43A047   |
| Warning       | #FF9800   |
| Error         | #E53935   |
