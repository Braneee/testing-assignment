// lib/services/data_service.dart
import '../models/klinik_model.dart';
import '../models/laporan_model.dart';

class DataService {
  static final DataService _instance = DataService._internal();
  factory DataService() => _instance;
  DataService._internal();

  // Klinik data (from klinik.json)
  List<Klinik> get klinikList => [
        Klinik(
          id: '1',
          nama: 'Puskesmas Kebayoran Lama',
          tipe: 'Puskesmas',
          kota: 'Jakarta Selatan',
          provinsi: 'DKI Jakarta',
          alamat: 'Jl. Ciputat Raya No.4, Kebayoran Lama Utara',
          telepon: '021-7262441',
          lat: -6.2441,
          lng: 106.7922,
          jamBuka: '07:30',
          jamTutup: '15:00',
          hariBuka: 'Senin – Jumat',
          layanan: ['Diagnosis TBC', 'Pengobatan OAT'],
        ),
        Klinik(
          id: '2',
          nama: 'RSUD Fatmawati',
          tipe: 'RS Umum',
          kota: 'Jakarta Selatan',
          provinsi: 'DKI Jakarta',
          alamat: 'Jl. RS Fatmawati Raya, Cilandak Barat',
          telepon: '021-7660552',
          lat: -6.2864,
          lng: 106.7967,
          jamBuka: '08:00',
          jamTutup: '16:00',
          hariBuka: 'Senin – Sabtu',
          layanan: ['Poliklinik TB', 'TCM'],
        ),
        Klinik(
          id: '3',
          nama: 'Klinik JRC–PPTI',
          tipe: 'Klinik',
          kota: 'Jakarta Selatan',
          provinsi: 'DKI Jakarta',
          alamat: 'Jl. Sultan Iskandar Muda No.66A Lt 3',
          telepon: '021-7255901',
          lat: -6.2321,
          lng: 106.7854,
          jamBuka: '08:00',
          jamTutup: '15:00',
          hariBuka: 'Senin – Jumat',
          layanan: ['Konsultasi TBC', 'TCM'],
        ),
        Klinik(
          id: '4',
          nama: 'Puskesmas Cilandak',
          tipe: 'Puskesmas',
          kota: 'Jakarta Selatan',
          provinsi: 'DKI Jakarta',
          alamat: 'Jl. Cilandak KKO No.1, Cilandak',
          telepon: '021-7698112',
          lat: -6.2972,
          lng: 106.8011,
          jamBuka: '07:30',
          jamTutup: '14:00',
          hariBuka: 'Senin – Jumat',
          layanan: ['Diagnosis TBC', 'Pengobatan OAT'],
        ),
        Klinik(
          id: '5',
          nama: 'Puskesmas Mampang Prapatan',
          tipe: 'Puskesmas',
          kota: 'Jakarta Selatan',
          provinsi: 'DKI Jakarta',
          alamat: 'Jl. Mampang Prapatan Raya No.32',
          telepon: '021-7943210',
          lat: -6.2453,
          lng: 106.8213,
          jamBuka: '07:30',
          jamTutup: '15:00',
          hariBuka: 'Senin – Jumat',
          layanan: ['Diagnosis TBC', 'Pengobatan OAT', 'TCM'],
        ),
        Klinik(
          id: '6',
          nama: 'RSUP Persahabatan',
          tipe: 'RS Umum',
          kota: 'Jakarta Timur',
          provinsi: 'DKI Jakarta',
          alamat: 'Jl. Persahabatan Raya No.1, Rawamangun',
          telepon: '021-4891708',
          lat: -6.1974,
          lng: 106.8763,
          jamBuka: '07:00',
          jamTutup: '17:00',
          hariBuka: 'Senin – Sabtu',
          layanan: ['Poliklinik TB', 'TCM', 'Rawat Inap TB'],
        ),
        Klinik(
          id: '7',
          nama: 'Puskesmas Penjaringan',
          tipe: 'Puskesmas',
          kota: 'Jakarta Utara',
          provinsi: 'DKI Jakarta',
          alamat: 'Jl. Pluit Selatan Raya No.2, Penjaringan',
          telepon: '021-6617345',
          lat: -6.1126,
          lng: 106.7870,
          jamBuka: '07:30',
          jamTutup: '15:00',
          hariBuka: 'Senin – Jumat',
          layanan: ['Diagnosis TBC', 'Pengobatan OAT'],
        ),
        Klinik(
          id: '8',
          nama: 'RS Dharmais',
          tipe: 'RS Umum',
          kota: 'Jakarta Barat',
          provinsi: 'DKI Jakarta',
          alamat: 'Jl. Let. Jend. S. Parman Kav. 84-86',
          telepon: '021-5681570',
          lat: -6.1832,
          lng: 106.7894,
          jamBuka: '08:00',
          jamTutup: '16:00',
          hariBuka: 'Senin – Sabtu',
          layanan: ['Poliklinik TB', 'TCM', 'Konsultasi'],
        ),
      ];

  // Mock laporan data
  List<Laporan> _laporanList = [
    Laporan(
      id: 'L001',
      judul: 'Kegiatan Penyuluhan TBC',
      deskripsi:
          'Penyuluhan tentang TBC kepada 50 warga di RW 05 Kelurahan Kebayoran',
      tanggal: '10 Mei 2026',
      lokasi: 'Kebayoran Lama, Jakarta',
      status: StatusLaporan.divalidasi,
      jenis: 'Penyuluhan',
    ),
    Laporan(
      id: 'L002',
      judul: 'Distribusi Masker & Vitamin',
      deskripsi: 'Distribusi 200 masker dan vitamin untuk pasien OAT di wilayah',
      tanggal: '8 Mei 2026',
      lokasi: 'Cilandak, Jakarta',
      status: StatusLaporan.pending,
      jenis: 'Distribusi',
    ),
    Laporan(
      id: 'L003',
      judul: 'Kunjungan Pasien TBC',
      deskripsi: 'Kunjungan rumah pasien TBC untuk pemantauan kepatuhan minum OAT',
      tanggal: '5 Mei 2026',
      lokasi: 'Mampang Prapatan, Jakarta',
      status: StatusLaporan.ditolak,
      jenis: 'Kunjungan',
    ),
    Laporan(
      id: 'L004',
      judul: 'Pelatihan Kader TB',
      deskripsi: 'Pelatihan 15 kader TB baru di wilayah Jakarta Selatan',
      tanggal: '2 Mei 2026',
      lokasi: 'Jakarta Selatan',
      status: StatusLaporan.divalidasi,
      jenis: 'Pelatihan',
    ),
  ];

  List<Laporan> get laporanList => List.unmodifiable(_laporanList);

  void tambahLaporan(Laporan laporan) {
    _laporanList = [laporan, ..._laporanList];
  }

  // Berita / Kegiatan terkini
  List<BeritaItem> get beritaList => [
        BeritaItem(
          img: '',
          category: 'Seputar TBC',
          title:
              'Penyelamatan Nyawa di Desa "Kantong TB": X-Ray Di Kaki Gunung',
          excerpt:
              'Hujan di kaki gunung Bogor sering turun tanpa aba-aba. Jalanan menjadi licin, udara menggigil, dan rumah-rumah berdiri berjauhan...',
        ),
        BeritaItem(
          img: '',
          category: 'Karir',
          title:
              'Rekrutmen Data Inputter Life-saving Facility and Community-based Service',
          excerpt:
              'Wilayah kerja Data Inputter dapat meliputi satu atau lebih Puskesmas dan akan bertanggung jawab kepada Koordinator Distrik...',
        ),
        BeritaItem(
          img: '',
          category: 'Seputar TBC',
          title: 'Kemenkes Usulkan Program Bedah 1.000 Rumah Pasien TB',
          excerpt:
              'Pemerintah berencana melakukan perbaikan terhadap 1.000 rumah milik pasien tuberkulosis dari kalangan MBR...',
        ),
      ];

  // Dokumen kebijakan
  List<Dokumen> get dokumenList {
    final docs = <Dokumen>[];
    for (int i = 0; i < 20; i++) {
      docs.add(Dokumen(
        nama: 'Laporan Dampak ${2025 - (i ~/ 3)}',
        tanggal: '20 Januari ${2026 - i}',
        link: '#',
        kategori: i % 3 == 0 ? 'Laporan Tahunan' : 'Laporan Kegiatan',
      ));
    }
    return docs;
  }
}
