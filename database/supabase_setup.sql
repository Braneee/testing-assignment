-- Enable UUID extension
create extension if not exists "uuid-ossp";

-- 1. KLINIK (DIREKTORI) TABLE
create table if not exists public.klinik (
    id uuid primary key default uuid_generate_v4(),
    nama varchar not null,
    tipe varchar not null, -- Puskesmas, RS Umum, Klinik
    alamat text not null,
    kota varchar not null,
    provinsi varchar not null,
    telepon varchar not null,
    lat decimal(10, 8) not null,
    lng decimal(11, 8) not null,
    jam_buka varchar not null,
    jam_tutup varchar not null,
    hari_buka varchar not null,
    layanan text[] not null, -- e.g., '{"Diagnosis TBC", "Pengobatan OAT"}'
    aktif boolean not null default true,
    dibuat_pada timestamp with time zone default timezone('utc'::text, now()) not null
);

-- 2. KADER TABLE
create table if not exists public.kader (
    id uuid primary key default uuid_generate_v4(),
    nik varchar(16) unique not null,
    nama_lengkap varchar not null,
    email varchar unique not null,
    no_telepon varchar not null,
    provinsi varchar not null,
    kota varchar not null,
    kecamatan varchar not null,
    status varchar not null default 'pending', -- pending, aktif, suspend, ditolak
    tanggal_daftar timestamp with time zone default timezone('utc'::text, now()) not null,
    auth_user_id uuid unique -- optional: links to Supabase auth.users
);

-- 3. EVENT TABLE
create table if not exists public.event (
    id uuid primary key default uuid_generate_v4(),
    kader_id uuid references public.kader(id) on delete cascade not null,
    judul varchar not null,
    tanggal_pelaksanaan date not null,
    lokasi_alamat text not null,
    lokasi_lat decimal(10, 8),
    lokasi_lng decimal(11, 8),
    status varchar not null default 'menunggu', -- draft, menunggu, disetujui, selesai, batal
    dibuat_pada timestamp with time zone default timezone('utc'::text, now()) not null
);

-- 4. REPORT A (REKAP SOSIALISASI) TABLE
create table if not exists public.report_a (
    id uuid primary key default uuid_generate_v4(),
    event_id uuid references public.event(id) on delete cascade not null,
    kader_id uuid references public.kader(id) on delete cascade not null,
    jumlah_peserta integer not null default 0,
    catatan text,
    foto_url text[] not null default '{}',
    dibuat_pada timestamp with time zone default timezone('utc'::text, now()) not null
);

-- 5. SESI PEMERIKSAAN TABLE
create table if not exists public.sesi_pemeriksaan (
    id uuid primary key default uuid_generate_v4(),
    kader_id uuid references public.kader(id) on delete cascade not null,
    event_id uuid references public.event(id) on delete set null, -- nullable jika sesi mandiri
    tanggal_sesi date not null default current_date,
    lokasi_alamat text not null,
    total_diperiksa integer not null default 0,
    status varchar not null default 'aktif', -- aktif, selesai
    dibuat_pada timestamp with time zone default timezone('utc'::text, now()) not null
);

-- 6. WARGA TABLE
create table if not exists public.warga (
    nik varchar(16) primary key,
    nama_lengkap varchar not null,
    alamat text not null,
    tanggal_lahir date not null,
    jenis_kelamin varchar(1) not null check (jenis_kelamin in ('L', 'P')),
    dibuat_pada timestamp with time zone default timezone('utc'::text, now()) not null
);

-- 7. HASIL SKRINING (REPORT B) TABLE
create table if not exists public.hasil_skrining (
    id uuid primary key default uuid_generate_v4(),
    sesi_id uuid references public.sesi_pemeriksaan(id) on delete cascade not null,
    warga_nik varchar(16) references public.warga(nik) on delete cascade not null,
    jawaban_gejala jsonb not null, -- stores WHO 4-Symptoms + Risk Factors checkbox answers
    skor_total integer not null,
    level_risiko varchar not null, -- rendah, sedang, tinggi
    klinik_id uuid references public.klinik(id) on delete set null, -- nullable
    catatan_kader text,
    diperiksa_pada timestamp with time zone default timezone('utc'::text, now()) not null
);

-- Indexes for performance
create index if not exists idx_kader_nik on public.kader(nik);
create index if not exists idx_warga_nik on public.warga(nik);
create index if not exists idx_event_kader on public.event(kader_id);
create index if not exists idx_sesi_kader on public.sesi_pemeriksaan(kader_id);
create index if not exists idx_hasil_skrining_sesi on public.hasil_skrining(sesi_id);
create index if not exists idx_hasil_skrining_warga on public.hasil_skrining(warga_nik);

-- SEED DATA FOR KLINIK (Based on data_service.dart)
insert into public.klinik (id, nama, tipe, alamat, kota, provinsi, telepon, lat, lng, jam_buka, jam_tutup, hari_buka, layanan, aktif) values
('f8f62c0b-486a-4d2d-9610-d85c1eb48a01', 'Puskesmas Kebayoran Lama', 'Puskesmas', 'Jl. Ciputat Raya No.4, Kebayoran Lama Utara', 'Jakarta Selatan', 'DKI Jakarta', '021-7262441', -6.24410000, 106.79220000, '07:30', '15:00', 'Senin – Jumat', '{"Diagnosis TBC", "Pengobatan OAT"}', true),
('f8f62c0b-486a-4d2d-9610-d85c1eb48a02', 'RSUD Fatmawati', 'RS Umum', 'Jl. RS Fatmawati Raya, Cilandak Barat', 'Jakarta Selatan', 'DKI Jakarta', '021-7660552', -6.28640000, 106.79670000, '08:00', '16:00', 'Senin – Sabtu', '{"Poliklinik TB", "TCM"}', true),
('f8f62c0b-486a-4d2d-9610-d85c1eb48a03', 'Klinik JRC–PPTI', 'Klinik', 'Jl. Sultan Iskandar Muda No.66A Lt 3', 'Jakarta Selatan', 'DKI Jakarta', '021-7255901', -6.23210000, 106.78540000, '08:00', '15:00', 'Senin – Jumat', '{"Konsultasi TBC", "TCM"}', true),
('f8f62c0b-486a-4d2d-9610-d85c1eb48a04', 'Puskesmas Cilandak', 'Puskesmas', 'Jl. Cilandak KKO No.1, Cilandak', 'Jakarta Selatan', 'DKI Jakarta', '021-7698112', -6.29720000, 106.80110000, '07:30', '14:00', 'Senin – Jumat', '{"Diagnosis TBC", "Pengobatan OAT"}', true),
('f8f62c0b-486a-4d2d-9610-d85c1eb48a05', 'Puskesmas Mampang Prapatan', 'Puskesmas', 'Jl. Mampang Prapatan Raya No.32', 'Jakarta Selatan', 'DKI Jakarta', '021-7943210', -6.24530000, 106.82130000, '07:30', '15:00', 'Senin – Jumat', '{"Diagnosis TBC", "Pengobatan OAT", "TCM"}', true),
('f8f62c0b-486a-4d2d-9610-d85c1eb48a06', 'RSUP Persahabatan', 'RS Umum', 'Jl. Persahabatan Raya No.1, Rawamangun', 'Jakarta Timur', 'DKI Jakarta', '021-4891708', -6.19740000, 106.87630000, '07:00', '17:00', 'Senin – Sabtu', '{"Poliklinik TB", "TCM", "Rawat Inap TB"}', true),
('f8f62c0b-486a-4d2d-9610-d85c1eb48a07', 'Puskesmas Penjaringan', 'Puskesmas', 'Jl. Pluit Selatan Raya No.2, Penjaringan', 'Jakarta Utara', 'DKI Jakarta', '021-6617345', -6.11260000, 106.78700000, '07:30', '15:00', 'Senin – Jumat', '{"Diagnosis TBC", "Pengobatan OAT"}', true),
('f8f62c0b-486a-4d2d-9610-d85c1eb48a08', 'RS Dharmais', 'RS Umum', 'Jl. Let. Jend. S. Parman Kav. 84-86', 'Jakarta Barat', 'DKI Jakarta', '021-5681570', -6.18320000, 106.78940000, '08:00', '16:00', 'Senin – Sabtu', '{"Poliklinik TB", "TCM", "Konsultasi"}', true)
on conflict (id) do nothing;
