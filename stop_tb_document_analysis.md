# Analisis Dokumen Platform Stop TB Indonesia

Laporan ini menyajikan analisis komprehensif dari berkas dokumen Stop TB Indonesia (`stop-tb-platform-document (2).zip`). Dokumen-dokumen ini menjadi acuan utama (blueprint) dalam pengembangan aplikasi mobile kader (**mobile app**) dan sistem web admin (**web panel**).

---

## 1. Daftar Berkas Dokumen

Di dalam folder dokumen hasil ekstraksi, terdapat 4 file utama:
1. **`stoptb_platform_document.html`**: Dokumen bisnis, alur sistem, definisi use case, sistem scoring, model data utama (database), dan referensi medis.
2. **`form_skrining_warga.html`**: Prototype antarmuka interaktif (HTML/CSS/JS) untuk formulir skrining warga yang mencakup tiga langkah alur di mobile app.
3. **`flowchart_business_flow.svg`**: Diagram alur bisnis platform dari onboarding kader hingga pelaporan data ke dashboard admin.
4. **`flowchart_screening.svg`**: Diagram alur logika skrining TBC (Two-Tier Screening) berbasis WHO dan Kemenkes RI.

---

## 2. Gambaran Sistem & Arsitektur Bisnis

Platform Stop TB Indonesia dirancang dengan pendekatan **kader-centric** untuk memperkuat peran komunitas di lapangan. Berikut adalah pilar penting arsitektur sistem:

* **Kader-Centric**: Semua aktivitas lapangan (sosialisasi dan pemeriksaan) diinisiasi dan dicatat oleh kader melalui **Mobile App (Android/iOS)**.
* **Masyarakat Tanpa Akun**: Warga yang diperiksa tidak memerlukan akun atau akses ke aplikasi. Data mereka dicatat langsung oleh kader.
* **Klinik sebagai Direktori Pasif**: Klinik mitra dimasukkan oleh Admin dan berfungsi sebagai direktori statis untuk rekomendasi rujukan lisan. Klinik **tidak memiliki akun, tidak masuk sistem (login), dan tidak menerima notifikasi digital**.
* **Notifikasi Email**: Sistem mengirim notifikasi email otomatis kepada kader pada dua kondisi:
  1. Persetujuan/penolakan registrasi akun kader (beserta alasan penolakan).
  2. Persetujuan/penolakan proposal event sosialisasi.
* **Scoring Terbuka (Configurable)**: Bobot nilai untuk gejala dan faktor risiko dapat diubah oleh admin melalui web panel tanpa perubahan kode pemrograman.

---

## 3. Alur Bisnis (5 Fase Utama)

```mermaid
graph TD
    F1[Fase 1: Onboarding Kader] -->|Disetujui Admin & Kirim Email| F2[Fase 2: Proposal & Jadwal Event]
    F2 -->|Disetujui Admin & Kirim Email| F3[Fase 3: Pelaksanaan Event & Skrining]
    F3 -->|Output Report A & Report B| F4[Fase 4: Rujukan & Tindak Lanjut]
    F4 -->|Sinkronisasi Real-time| F5[F5: Dashboard Statistik & Ekspor Laporan]
```

1. **Fase 1: Onboarding Kader**
   * Calon kader mendaftar via website umum.
   * Admin meninjau data (Nama, NIK, Kontak, Domisili).
   * Status kader: `pending` $\rightarrow$ `aktif` / `ditolak` / `suspend`. Notifikasi dikirim otomatis ke email kader.
2. **Fase 2: Persiapan Event Sosialisasi**
   * Kader mengajukan proposal event sosialisasi via Mobile App.
   * Admin meninjau proposal. Jika disetujui, notifikasi email dikirim ke kader dan jadwal tampil di website publik.
3. **Fase 3: Pelaksanaan Event (Lapangan)**
   * Di hari H, kader melakukan sosialisasi dan pemeriksaan.
   * Pemeriksaan warga dapat dilakukan melalui **2 jalur**:
     * **Sesi terkait event** yang sudah terdaftar.
     * **Sesi mandiri** (tidak terikat event, kader menginput lokasi & tanggal manual).
   * Menghasilkan dua output utama:
     * **Report A (Rekap Sosialisasi)**: Jumlah peserta, topik, foto dokumentasi.
     * **Report B (Hasil Pemeriksaan Warga)**: Identitas warga, jawaban skrining, skor total, rekomendasi klinik.
4. **Fase 4: Tindak Lanjut Hasil Pemeriksaan**
   * Sistem menghitung skor dan mengklasifikasikan risiko warga.
   * Kader memberikan tindakan lisan (edukasi untuk risiko rendah, pemantauan untuk risiko sedang, rujukan klinik terdekat untuk risiko tinggi).
5. **Fase 5: Pelaporan & Dashboard Admin**
   * Sinkronisasi data ke dashboard web admin untuk visualisasi statistik, filter wilayah, dan ekspor laporan (Excel/PDF).

---

## 4. Mekanisme Scoring TBC (Two-Tier Screening)

Skrining TBC menggunakan model **dua lapis** berbasis standar medis **WHO 2021** dan **Kemenkes RI 2023**:

```mermaid
flowchart TD
    Start([Mulai Skrining]) --> ID[Input Identitas Warga & Verbal Consent]
    ID --> L1{Lapis 1: WHO 4-Symptom Screen <br> Batuk, Demam, Keringat Malam, BB Turun}
    L1 -- Tidak Ada Gejala --> Low1[Risiko Rendah <br> Skor = 0]
    L1 -- Minimal 1 Gejala Positif --> L2[Lapis 2: Faktor Risiko & Lingkungan]
    L2 --> Calc[Hitung Total Skor Lapis 2]
    Calc --> Class{Klasifikasi Skor}
    
    Class -- "Skor 0 - 3" --> Low2[Risiko Rendah]
    Class -- "Skor 4 - 7" --> Med[Risiko Sedang]
    Class -- "Skor >= 8" --> High[Risiko Tinggi]
    
    Low1 & Low2 --> ActLow[Edukasi & Skrining Ulang 6 Bulan]
    Med --> ActMed[Pantau & Skrining Ulang 1 Bulan / Rujuk Puskesmas]
    High --> ActHigh[Rujuk Segera ke Klinik Rekomendasi untuk BTA/Rontgen]
```

### Lapis 1: WHO 4-Symptom Screen (Gerbang Masuk)
Ditanyakan kepada warga:
1. **Batuk terus-menerus** (berlangsung $\ge$ 2 minggu).
2. **Demam berkepanjangan** (berlangsung > 2 minggu).
3. **Keringat malam** (tanpa aktivitas fisik berat).
4. **Penurunan berat badan** (signifikan tanpa sebab jelas).

> [!NOTE]
> Jika tidak ada satu pun gejala di atas yang positif, warga langsung dikategorikan sebagai **Risiko Rendah (Skor 0)**. Jika minimal ada 1 gejala positif, form Lapis 2 akan terbuka untuk diisi.

### Lapis 2: Faktor Risiko Pemberat & Skor
Setiap faktor memiliki bobot tertentu:

| Faktor Risiko / Gejala | Kategori | Dasar Referensi | Skor |
| :--- | :--- | :--- | :---: |
| **Batuk darah (hemoptisis)** | Gejala Berat | WHO 2021 | **+3** |
| **Kontak serumah dengan pasien TBC aktif** | Riwayat Kontak | Kemenkes RI 2023 | **+3** |
| **Batuk terus-menerus $\ge$ 2 minggu** | Gejala Lapis 1 | WHO 2021 | **+3** |
| **Demam > 2 minggu** | Gejala Lapis 1 | WHO 2021 | **+2** |
| **Keringat malam tanpa aktivitas** | Gejala Lapis 1 | WHO 2021 | **+2** |
| **Penurunan berat badan signifikan** | Gejala Lapis 1 | WHO 2021 | **+2** |
| **Penyakit penyerta (komorbid): DM atau HIV** | Kondisi Medis | Kemenkes RI 2023 | **+2** |
| **Merokok aktif** | Lingkungan/Kebiasaan | TB-SSR Unair/UNS 2022 | **+1** |
| **Tinggal di lingkungan padat / kumuh** | Kondisi Hunian | Kemenkes RI 2023 | **+1** |

### Klasifikasi & Tindak Lanjut

* **Risiko Rendah (Skor 0 – 3)**:
  * *Tindakan*: Edukasi pencegahan, catat data warga, jadwalkan skrining ulang **6 bulan** kemudian.
* **Risiko Sedang (Skor 4 – 7)**:
  * *Tindakan*: Catat & pantau perkembangan gejala, sarankan ke Puskesmas, jadwalkan skrining ulang **1 bulan** kemudian.
* **Risiko Tinggi (Skor $\ge$ 8)**:
  * *Tindakan*: Rujuk segera ke Klinik/Faskes terdekat untuk pemeriksaan dahak (BTA) atau rontgen dada. Kader memilih dan menyampaikan klinik terdekat dari direktori secara lisan.

---

## 5. Struktur Model Data Utama (Database)

Skema entitas yang direkomendasikan untuk pengembangan backend dan penyimpanan lokal mobile app:

1. **Kader**
   * `id` (UUID, PK)
   * `nik` (VARCHAR(16), Unique)
   * `nama_lengkap` (VARCHAR)
   * `email` (VARCHAR, untuk notifikasi)
   * `no_telepon` (VARCHAR)
   * `provinsi`, `kota`, `kecamatan` (VARCHAR)
   * `status` (ENUM: pending, aktif, suspend, ditolak)
   * `tanggal_daftar` (TIMESTAMP)
2. **Event**
   * `id` (UUID, PK)
   * `kader_id` (UUID, FK $\rightarrow$ Kader)
   * `judul` (VARCHAR)
   * `tanggal_pelaksanaan` (DATE)
   * `lokasi_alamat` (TEXT)
   * `lokasi_lat`, `lokasi_lng` (DECIMAL, koordinat GPS)
   * `status` (ENUM: draft, menunggu, disetujui, selesai, batal)
3. **Report A (Rekap Sosialisasi)**
   * `id` (UUID, PK)
   * `event_id` (UUID, FK $\rightarrow$ Event)
   * `kader_id` (UUID, FK $\rightarrow$ Kader)
   * `jumlah_peserta` (INTEGER)
   * `catatan` (TEXT)
   * `foto_url` (TEXT[], array URL foto)
   * `dibuat_pada` (TIMESTAMP)
4. **Sesi Pemeriksaan**
   * `id` (UUID, PK)
   * `kader_id` (UUID, FK $\rightarrow$ Kader)
   * `event_id` (UUID, FK $\rightarrow$ Event, nullable jika sesi mandiri)
   * `tanggal_sesi` (DATE)
   * `lokasi_alamat` (TEXT)
   * `total_diperiksa` (INTEGER)
   * `status` (ENUM: aktif, selesai)
5. **Warga**
   * `nik` (VARCHAR(16), PK, unik)
   * `nama_lengkap` (VARCHAR)
   * `alamat` (TEXT)
   * `tanggal_lahir` (DATE)
   * `jenis_kelamin` (ENUM: L, P)
6. **Hasil Skrining (Report B - detail per warga)**
   * `id` (UUID, PK)
   * `sesi_id` (UUID, FK $\rightarrow$ Sesi)
   * `warga_nik` (VARCHAR(16), FK $\rightarrow$ Warga)
   * `jawaban_gejala` (JSONB, menyimpan respons checklist Lapis 1 & 2)
   * `skor_total` (INTEGER)
   * `level_risiko` (ENUM: rendah, sedang, tinggi)
   * `klinik_id` (UUID, FK $\rightarrow$ Klinik, nullable)
   * `catatan_kader` (TEXT)
   * `diperiksa_pada` (TIMESTAMP)
7. **Klinik (Direktori)**
   * `id` (UUID, PK)
   * `nama` (VARCHAR)
   * `alamat` (TEXT)
   * `lat`, `lng` (DECIMAL, untuk GPS)
   * `no_telepon` (VARCHAR)
   * `layanan` (TEXT[], e.g., rontgen, BTA, DOTS)
   * `jam_operasional` (TEXT)
   * `aktif` (BOOLEAN)

---

## 6. Analisis Teknis Prototype `form_skrining_warga.html`

File prototype web mobile ini memodelkan alur kerja mobile app dengan sangat baik:
* **Struktur Halaman**: Menggunakan pendekatan SPA (Single Page Application) sederhana yang membagi alur menjadi **3 Halaman utama**:
  1. **Halaman 1 (Identitas)**: Form NIK (dengan validasi 16 digit), Nama, Alamat, Tanggal Lahir, dan Jenis Kelamin, serta informasi sesi kader yang aktif.
  2. **Halaman 2 (Skrining)**: Checklist Lapis 1 & 2. Mengandung logika interaktif di mana Lapis 2 disembunyikan secara default (`.lapis2-hidden`) dan baru ditampilkan jika minimal ada 1 gejala Lapis 1 yang tercentang. Skor terhitung secara real-time disertai visualisasi slider bar dan preview kategori risiko secara langsung.
  3. **Halaman 3 (Hasil)**: Ringkasan hasil skrining warga, detail poin, checklist gejala yang terdeteksi, panduan langkah rujukan, dan opsi direktori rujukan klinik terdekat (hanya tampil jika level risiko "Tinggi").
* **Interaktivitas JS**: Logika perhitungan skor menggunakan pemetaan objek `gejalaMap` dengan fungsi-fungsi utama seperti `toggleCheck()`, `totalScore()`, `getLevel()`, `nikCount()`, dan `goNext()` / `goBack()`.
* **Privasi Data**: NIK diwajibkan sebagai data sensitif, sejalan dengan UU Perlindungan Data Pribadi (UU No. 27 Tahun 2022).

---

## 7. Panduan Implementasi pada Aplikasi Flutter (`stpi_mobile_app`)

Untuk mengintegrasikan alur dokumen ini ke proyek Flutter Anda, berikut beberapa rekomendasi langkah pengembangan:

1. **State Management**:
   * Implementasikan alur wizard 3-step menggunakan `PageView` atau Router state management (seperti BLoC/Cubit atau Provider) untuk mengatur alur form: Data Diri $\rightarrow$ Skrining Gejala $\rightarrow$ Ringkasan & Hasil.
2. **Validasi Formulir**:
   * Terapkan `Form` dan `TextFormField` Flutter dengan filter input angka (`FilteringTextInputFormatter.digitsOnly`) serta pembatas panjang karakter (`MaxLengthFormatter(16)`) untuk NIK.
3. **Logika Scoring**:
   * Buat class model Dart untuk memetakan gejala dan skor. Logika Lapis 1 & Lapis 2 dapat diimplementasikan menggunakan pemantauan state perubahan checkbox, di mana checkbox Lapis 2 (DM/HIV, merokok, kontak, dll) hanya diaktifkan/ditampilkan jika state Lapis 1 (Batuk, Demam, Keringat malam, BB turun) bernilai positif.
4. **Penyimpanan Lokal (Offline Capability)**:
   * Mengingat kader sering kali bekerja di lapangan dengan keterbatasan sinyal internet, gunakan **SQLite** (`sqflite`) atau **Hive** untuk menyimpan data pendaftaran warga, data sesi, serta hasil skrining secara lokal terlebih dahulu sebelum disinkronkan ke API backend.
5. **Integrasi Peta / GPS**:
   * Untuk direktori klinik, Anda dapat menggunakan library seperti `geolocator` untuk menghitung jarak terdekat kader dengan koordinat klinik mitra, serupa dengan fungsionalitas jarak di prototype (`0.8 km`, `1.2 km`).
