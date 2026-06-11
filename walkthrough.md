# Walkthrough: Revamp Mobile App & Setup Database Supabase

Seluruh perubahan untuk mempersiapkan aplikasi mobile STPI (`stpi_mobile_app`) agar dapat berjalan menggunakan database riil via Supabase REST API telah selesai diimplementasikan. Berikut adalah panduan komprehensif mengenai struktur database, integrasi service, serta cara menjalankan pengujian.

---

## 1. Setup Database Supabase
Kami telah membuat file skrip SQL lengkap yang siap dijalankan pada panel **SQL Editor** di dashboard Supabase Anda:
- **Lokasi File**: [supabase_setup.sql](file:///d:/PROJECT%20MAGANG/stpi_mobile_app/database/supabase_setup.sql)

### Tabel yang Terbentuk:
1. `klinik`: Menyimpan data direktori klinik (tipe, alamat, telepon, koordinat GPS, array layanan). *Tabel ini otomatis di-seed dengan 8 data klinik awal.*
2. `kader`: Profil kader lapangan (NIK, Nama, Email, Telepon, Domisili, Status `aktif`/`pending`, dan tautan ke user auth).
3. `event`: Proposal sosialisasi yang diajukan oleh kader.
4. `report_a`: Rekapitulasi sosialisasi (jumlah peserta, catatan, foto dokumentasi).
5. `sesi_pemeriksaan`: Sesi pemeriksaan (kolektif/mandiri) tempat di mana pemeriksaan warga dikelompokkan.
6. `warga`: Data kependudukan warga (NIK, Nama, Alamat, Tanggal Lahir, Jenis Kelamin).
7. `hasil_skrining` (Report B): Jawaban checklist skrining Lapis 1 & Lapis 2, total skor, kategori risiko, catatan kader, dan klinik rujukan.

---

## 2. Struktur API Integration & Decoupled Service
Untuk memudahkan Anda memindahkan database tanpa mengubah kode UI, seluruh logika integrasi jaringan telah dipisahkan:

* **Pusat Konfigurasi**: [api_config.dart](file:///d:/PROJECT%20MAGANG/stpi_mobile_app/lib/services/api_config.dart)
  * Berisi `baseUrl` dan `anonKey`. Jika Anda telah membuat project Supabase baru, Anda **hanya perlu memperbarui data di file ini**.
* **Engine Integrasi REST**: [api_service.dart](file:///d:/PROJECT%20MAGANG/stpi_mobile_app/lib/services/api_service.dart)
  * Mengintegrasikan package `http` standard untuk autentikasi user (`POST /auth/v1/token`) dan manajemen data PostgREST (GET, POST, PATCH).
  * **Developer Mock Mode**: Jika Anda belum mengisi data project di `api_config.dart` (masih menggunakan nilai `PLACEHOLDER`), **ApiService otomatis mendeteksi dan mengaktifkan simulasi database lokal (mock dataset)**. Hal ini memastikan aplikasi langsung siap dijalankan, diuji, dan didemonstrasikan tanpa konfigurasi internet terlebih dahulu!

---

## 3. Struktur Model Data Dart Baru
Model Dart baru telah dibuat untuk menjamin keselarasan data (data type safety) dengan Supabase:
- [kader_model.dart](file:///d:/PROJECT%20MAGANG/stpi_mobile_app/lib/models/kader_model.dart)
- [warga_model.dart](file:///d:/PROJECT%20MAGANG/stpi_mobile_app/lib/models/warga_model.dart)
- [event_model.dart](file:///d:/PROJECT%20MAGANG/stpi_mobile_app/lib/models/event_model.dart)
- [report_a_model.dart](file:///d:/PROJECT%20MAGANG/stpi_mobile_app/lib/models/report_a_model.dart)
- [sesi_pemeriksaan_model.dart](file:///d:/PROJECT%20MAGANG/stpi_mobile_app/lib/models/sesi_pemeriksaan_model.dart)
- [hasil_skrining_model.dart](file:///d:/PROJECT%20MAGANG/stpi_mobile_app/lib/models/hasil_skrining_model.dart)
- [klinik_model.dart](file:///d:/PROJECT%20MAGANG/stpi_mobile_app/lib/models/klinik_model.dart) (Tipe data ID telah diubah dari `int` menjadi `String` UUID)

---

## 4. Revamp UI Minimalis & Profesional
Antarmuka telah diperbarui agar minimalis, profesional, dan menonjolkan warna brand (Navy Blue `#003366` dan Red `#D30000`/`#D50000`):

* **Login Screen** ([login_screen.dart](file:///d:/PROJECT%20MAGANG/stpi_mobile_app/lib/screens/login_screen.dart)):
  * Terkoneksi ke auth API. Menampilkan peringatan error login secara dinamis.
* **Home Screen** ([home_screen.dart](file:///d:/PROJECT%20MAGANG/stpi_mobile_app/lib/screens/home_screen.dart)):
  * Menampilkan nama Kader aktif dan status Sesi Pemeriksaan yang sedang berjalan di bagian atas.
  * Kartu statistik real-time yang memantau total warga yang telah diperiksa serta jumlah warga berisiko tinggi.
  * Menampilkan 3 riwayat skrining terbaru kader di dashboard utama.
* **Screening Wizard Screen** ([screening_screen.dart](file:///d:/PROJECT%20MAGANG/stpi_mobile_app/lib/screens/screening_screen.dart)):
  * **Langkah 1**: Form Data Diri warga (validasi NIK 16 digit angka, pemilih tanggal lahir, dan checklist verbal consent). Terintegrasi dengan pilihan Sesi Pemeriksaan aktif.
  * **Langkah 2**: Kuesioner interaktif 2-lapis.
    * Gejala Lapis 1 (Batuk, Demam, Keringat Malam, Penurunan BB).
    * Jika tidak ada gejala, Lapis 2 disembunyikan dan warga diklasifikasikan Risiko Rendah.
    * Jika ada gejala positif, Lapis 2 (Faktor Risiko: Batuk Darah, Kontak Serumah, DM/HIV, Merokok, Lingkungan Kumuh) otomatis muncul.
    * Menampilkan visualisasi skor bar dan status risiko (Rendah/Sedang/Tinggi) secara real-time.
  * **Langkah 3**: Kesimpulan hasil. Jika risiko Tinggi, akan menampilkan direktori rujukan 3 klinik terdekat lengkap dengan jarak (km) untuk dipilih oleh kader.
* **Proposal & Event Form** ([input_laporan_screen.dart](file:///d:/PROJECT%20MAGANG/stpi_mobile_app/lib/screens/input_laporan_screen.dart)):
  * Didedikasikan untuk mendaftarkan proposal event sosialisasi baru dengan DatePicker.
* **Laporan Screen** ([laporan_screen.dart](file:///d:/PROJECT%20MAGANG/stpi_mobile_app/lib/screens/laporan_screen.dart)):
  * Terdiri dari 2 Tab logis: Daftar Hasil Skrining Warga (dengan filter tingkat risiko dan review detail gejala per warga) serta Daftar Event & proposal sosialisasi kader (dengan tombol pemicu "Isi Rekap Sosialisasi" jika event telah disetujui admin).

---

## 5. Cara Pengujian & Verifikasi

### Pengujian dengan Mock Dataset (Default)
Aplikasi Anda siap langsung dijalankan. Untuk mengujinya:
1. Jalankan aplikasi via terminal atau IDE (`flutter run`).
2. Di halaman Login, masukkan email: `kader@stpi.or.id` dengan sandi minimal 6 karakter.
3. Anda akan masuk ke Beranda utama sebagai **Budi Santoso**. Anda dapat melihat statistik awal, mencoba mengajukan event baru, memulai sesi pemeriksaan mandiri, serta menjalankan alur skrining warga 3-langkah secara interaktif hingga selesai.

### Migrasi ke Supabase Riil
Untuk menghubungkan aplikasi ke backend Supabase Anda sendiri:
1. Buka dashboard project Supabase Anda.
2. Salin isi skrip dari file `database/supabase_setup.sql` dan jalankan di **SQL Editor** Supabase untuk menyiapkan tabel dan data klinik.
3. Buka menu **Project Settings -> API** di Supabase Anda, lalu salin **Project URL** dan **anon key** Anda.
4. Buka file [api_config.dart](file:///d:/PROJECT%20MAGANG/stpi_mobile_app/lib/services/api_config.dart) dan perbarui nilai variabel `baseUrl` dan `anonKey` dengan data yang Anda salin.
5. Lakukan registrasi user baru di Supabase Auth atau buat data Kader di tabel `kader` melalui database.
6. Jalankan kembali aplikasi (`flutter run`). Aplikasi sekarang akan membaca dan mengirimkan seluruh data skrining secara real-time langsung ke tabel database Supabase Anda.
