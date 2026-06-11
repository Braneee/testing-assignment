// lib/services/api_service.dart
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'api_config.dart';
import '../models/klinik_model.dart';
import '../models/kader_model.dart';
import '../models/warga_model.dart';
import '../models/event_model.dart';
import '../models/report_a_model.dart';
import '../models/sesi_pemeriksaan_model.dart';
import '../models/hasil_skrining_model.dart';

class ApiService {
  static final ApiService _instance = ApiService._internal();
  factory ApiService() => _instance;
  ApiService._internal();

  // Session state variables
  Kader? _currentKader;
  String? _authToken;

  Kader? get currentKader => _currentKader;
  String? get authToken => _authToken;

  // Check if we are running in mock fallback mode
  bool get isMockMode => ApiConfig.baseUrl.contains('PLACEHOLDER');

  // In-Memory storage for mock mode
  final List<Klinik> _mockKliniks = [];
  final List<Kader> _mockKaders = [];
  final List<Event> _mockEvents = [];
  final List<ReportA> _mockReportsA = [];
  final List<SesiPemeriksaan> _mockSesiPemeriksaans = [];
  final List<Warga> _mockWargas = [];
  final List<HasilSkrining> _mockHasilSkrinings = [];

  // Initialize service & load session
  Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    _authToken = prefs.getString('auth_token');
    final kaderJson = prefs.getString('current_kader');
    if (kaderJson != null) {
      try {
        _currentKader = Kader.fromJson(jsonDecode(kaderJson));
      } catch (_) {
        // Clear corrupt session
        await logout();
      }
    }

    if (isMockMode) {
      _seedMockData();
    }
  }

  void _seedMockData() {
    // Seed initial clinics matching database values
    _mockKliniks.addAll([
      Klinik(
        id: 'f8f62c0b-486a-4d2d-9610-d85c1eb48a01',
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
        id: 'f8f62c0b-486a-4d2d-9610-d85c1eb48a02',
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
        id: 'f8f62c0b-486a-4d2d-9610-d85c1eb48a03',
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
        id: 'f8f62c0b-486a-4d2d-9610-d85c1eb48a04',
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
      )
    ]);

    // Seed mock kader
    final now = DateTime.now();
    _mockKaders.add(Kader(
      id: 'kader-uuid-1111-2222',
      nik: '3174010101900001',
      namaLengkap: 'Budi Santoso',
      email: 'kader@stpi.or.id',
      noTelepon: '081234567890',
      provinsi: 'DKI Jakarta',
      kota: 'Jakarta Selatan',
      kecamatan: 'Cilandak',
      status: 'aktif',
      tanggalDaftar: now.subtract(const Duration(days: 30)),
    ));

    // Seed mock events
    _mockEvents.add(Event(
      id: 'event-uuid-3333',
      kaderId: 'kader-uuid-1111-2222',
      judul: 'Sosialisasi TBC RW 04 Cilandak',
      tanggalPelaksanaan: now.subtract(const Duration(days: 2)),
      lokasiAlamat: 'Balai Warga RW 04, Cilandak Barat',
      status: 'disetujui',
      dibuatPada: now.subtract(const Duration(days: 7)),
    ));

    // Seed mock sessions
    _mockSesiPemeriksaans.add(SesiPemeriksaan(
      id: 'sesi-uuid-4444',
      kaderId: 'kader-uuid-1111-2222',
      eventId: 'event-uuid-3333',
      tanggalSesi: now.subtract(const Duration(days: 2)),
      lokasiAlamat: 'Balai Warga RW 04, Cilandak Barat',
      totalDiperiksa: 2,
      status: 'aktif',
      dibuatPada: now.subtract(const Duration(days: 2)),
    ));

    // Seed mock citizens
    _mockWargas.addAll([
      Warga(
        nik: '3174021212950001',
        namaLengkap: 'Ahmad Fauzi',
        alamat: 'Jl. Margaguna No. 12',
        tanggalLahir: DateTime(1995, 12, 12),
        jenisKelamin: 'L',
      ),
      Warga(
        nik: '3174025005980002',
        namaLengkap: 'Siti Rahma',
        alamat: 'Jl. Terogong Raya No. 45',
        tanggalLahir: DateTime(1998, 5, 10),
        jenisKelamin: 'P',
      ),
    ]);

    // Seed mock screening results (Report B)
    _mockHasilSkrinings.addAll([
      HasilSkrining(
        id: 'hasil-uuid-5555',
        sesiId: 'sesi-uuid-4444',
        wargaNik: '3174021212950001',
        jawabanGejala: {
          'lapis1': {'batuk': true, 'demam': false, 'keringat': false, 'bb': false},
          'lapis2': {'batuk_darah': false, 'kontak': true, 'komorbid': false, 'merokok': true, 'kumuh': false}
        },
        skorTotal: 7, // batuk lapis1 (3) + kontak (3) + merokok (1)
        levelRisiko: 'sedang',
        klinikId: 'f8f62c0b-486a-4d2d-9610-d85c1eb48a04',
        catatanKader: 'Mengeluh batuk ringan, disarankan periksa lanjutan',
        diperiksaPada: now.subtract(const Duration(days: 2)),
        wargaNama: 'Ahmad Fauzi',
        klinikNama: 'Puskesmas Cilandak',
      ),
      HasilSkrining(
        id: 'hasil-uuid-6666',
        sesiId: 'sesi-uuid-4444',
        wargaNik: '3174025005980002',
        jawabanGejala: {
          'lapis1': {'batuk': true, 'demam': true, 'keringat': true, 'bb': true},
          'lapis2': {'batuk_darah': true, 'kontak': true, 'komorbid': true, 'merokok': false, 'kumuh': true}
        },
        skorTotal: 14,
        levelRisiko: 'tinggi',
        klinikId: 'f8f62c0b-486a-4d2d-9610-d85c1eb48a02',
        catatanKader: 'Symptomatic berat. Segera rujuk faskes rontgen.',
        diperiksaPada: now.subtract(const Duration(days: 2)),
        wargaNama: 'Siti Rahma',
        klinikNama: 'RSUD Fatmawati',
      ),
    ]);
  }

  // --- 1. AUTHENTICATION SERVICES ---

  Future<Kader> login(String email, String password) async {
    if (isMockMode) {
      await Future.delayed(const Duration(milliseconds: 800));
      // In mock mode, find existing mock user or login mock user
      final kader = _mockKaders.firstWhere(
        (k) => k.email.toLowerCase() == email.toLowerCase(),
        orElse: () => _mockKaders.first,
      );
      _currentKader = kader;
      _authToken = 'mock-jwt-token-for-kader-budi';

      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('auth_token', _authToken!);
      await prefs.setString('current_kader', jsonEncode(kader.toJson()));
      return kader;
    } else {
      // Direct Supabase Auth REST call
      final authUrl = Uri.parse('${ApiConfig.baseUrl}/auth/v1/token?grant_type=password');
      final response = await http.post(
        authUrl,
        headers: ApiConfig.getHeaders(),
        body: jsonEncode({
          'email': email,
          'password': password,
        }),
      );

      if (response.statusCode != 200) {
        final errorMsg = jsonDecode(response.body)['error_description'] ?? 'Login gagal. Periksa kembali email dan sandi.';
        throw Exception(errorMsg);
      }

      final data = jsonDecode(response.body);
      final token = data['access_token'] as String;
      final userUuid = data['user']['id'] as String;

      // Query kader table via REST API to retrieve their profile matching their auth user ID
      final profileUrl = Uri.parse('${ApiConfig.baseUrl}/rest/v1/kader?auth_user_id=eq.$userUuid&select=*');
      final profileResponse = await http.get(
        profileUrl,
        headers: ApiConfig.getHeaders(token: token),
      );

      if (profileResponse.statusCode != 200 || jsonDecode(profileResponse.body).isEmpty) {
        throw Exception('Data profil kader tidak ditemukan di sistem.');
      }

      final profiles = jsonDecode(profileResponse.body) as List;
      final kader = Kader.fromJson(profiles.first);

      if (kader.status != 'aktif') {
        throw Exception('Akun kader Anda belum aktif (status: ${kader.status}).');
      }

      _authToken = token;
      _currentKader = kader;

      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('auth_token', token);
      await prefs.setString('current_kader', jsonEncode(kader.toJson()));

      return kader;
    }
  }

  Future<void> logout() async {
    _authToken = null;
    _currentKader = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('auth_token');
    await prefs.remove('current_kader');
  }

  // --- 2. KLINIK SERVICES ---

  Future<List<Klinik>> fetchKlinikList() async {
    if (isMockMode) {
      return List.from(_mockKliniks);
    } else {
      final url = Uri.parse('${ApiConfig.baseUrl}/rest/v1/klinik?aktif=eq.true&select=*');
      final response = await http.get(url, headers: ApiConfig.getHeaders(token: _authToken));
      
      if (response.statusCode != 200) {
        throw Exception('Gagal mengambil direktori klinik.');
      }

      final list = jsonDecode(response.body) as List;
      return list.map((item) => Klinik.fromJson(item)).toList();
    }
  }

  // --- 3. EVENT SERVICES ---

  Future<List<Event>> fetchEventList() async {
    if (isMockMode) {
      return List.from(_mockEvents);
    } else {
      if (_currentKader == null) return [];
      final url = Uri.parse('${ApiConfig.baseUrl}/rest/v1/event?kader_id=eq.${_currentKader!.id}&select=*');
      final response = await http.get(url, headers: ApiConfig.getHeaders(token: _authToken));
      
      if (response.statusCode != 200) {
        throw Exception('Gagal mengambil daftar event.');
      }

      final list = jsonDecode(response.body) as List;
      return list.map((item) => Event.fromJson(item)).toList();
    }
  }

  Future<Event> createEvent(String judul, DateTime tanggal, String lokasi) async {
    final newEvent = Event(
      id: isMockMode ? 'event-uuid-${nowString()}' : '',
      kaderId: _currentKader?.id ?? 'kader-uuid-1111-2222',
      judul: judul,
      tanggalPelaksanaan: tanggal,
      lokasiAlamat: lokasi,
      status: 'menunggu', // default proposal
      dibuatPada: DateTime.now(),
    );

    if (isMockMode) {
      _mockEvents.add(newEvent);
      return newEvent;
    } else {
      final url = Uri.parse('${ApiConfig.baseUrl}/rest/v1/event');
      // Create request body without id (auto-generated in DB)
      final body = newEvent.toJson();
      body.remove('id');

      final response = await http.post(
        url,
        headers: {
          ...ApiConfig.getHeaders(token: _authToken),
          'Prefer': 'return=representation', // returns the newly created row
        },
        body: jsonEncode(body),
      );

      if (response.statusCode != 201) {
        throw Exception('Gagal mendaftarkan proposal event.');
      }

      final createdList = jsonDecode(response.body) as List;
      return Event.fromJson(createdList.first);
    }
  }

  // --- 4. SESI PEMERIKSAAN SERVICES ---

  Future<List<SesiPemeriksaan>> fetchSesiList() async {
    if (isMockMode) {
      return List.from(_mockSesiPemeriksaans);
    } else {
      if (_currentKader == null) return [];
      final url = Uri.parse('${ApiConfig.baseUrl}/rest/v1/sesi_pemeriksaan?kader_id=eq.${_currentKader!.id}&select=*');
      final response = await http.get(url, headers: ApiConfig.getHeaders(token: _authToken));
      
      if (response.statusCode != 200) {
        throw Exception('Gagal mengambil daftar sesi.');
      }

      final list = jsonDecode(response.body) as List;
      return list.map((item) => SesiPemeriksaan.fromJson(item)).toList();
    }
  }

  Future<SesiPemeriksaan> createSesi(String lokasi, {String? eventId}) async {
    final newSesi = SesiPemeriksaan(
      id: isMockMode ? 'sesi-uuid-${nowString()}' : '',
      kaderId: _currentKader?.id ?? 'kader-uuid-1111-2222',
      eventId: eventId,
      tanggalSesi: DateTime.now(),
      lokasiAlamat: lokasi,
      totalDiperiksa: 0,
      status: 'aktif',
      dibuatPada: DateTime.now(),
    );

    if (isMockMode) {
      _mockSesiPemeriksaans.add(newSesi);
      return newSesi;
    } else {
      final url = Uri.parse('${ApiConfig.baseUrl}/rest/v1/sesi_pemeriksaan');
      final body = newSesi.toJson();
      body.remove('id');

      final response = await http.post(
        url,
        headers: {
          ...ApiConfig.getHeaders(token: _authToken),
          'Prefer': 'return=representation',
        },
        body: jsonEncode(body),
      );

      if (response.statusCode != 201) {
        throw Exception('Gagal memulai sesi pemeriksaan baru.');
      }

      final createdList = jsonDecode(response.body) as List;
      return SesiPemeriksaan.fromJson(createdList.first);
    }
  }

  // --- 5. WARGA SERVICES ---

  Future<Warga> upsertWarga(Warga warga) async {
    if (isMockMode) {
      _mockWargas.removeWhere((w) => w.nik == warga.nik);
      _mockWargas.add(warga);
      return warga;
    } else {
      final url = Uri.parse('${ApiConfig.baseUrl}/rest/v1/warga');
      final response = await http.post(
        url,
        headers: {
          ...ApiConfig.getHeaders(token: _authToken),
          'Prefer': 'resolution=merge-duplicates,return=representation', // Updates if NIK duplicate
        },
        body: jsonEncode(warga.toJson()),
      );

      if (response.statusCode != 201 && response.statusCode != 200) {
        throw Exception('Gagal menyimpan identitas warga.');
      }

      final list = jsonDecode(response.body) as List;
      return Warga.fromJson(list.first);
    }
  }

  // --- 6. HASIL SKRINING (REPORT B) SERVICES ---

  Future<List<HasilSkrining>> fetchHasilSkriningList() async {
    if (isMockMode) {
      return List.from(_mockHasilSkrinings);
    } else {
      // PostgREST join query to pull related warga (nama) and klinik (nama) automatically
      final url = Uri.parse('${ApiConfig.baseUrl}/rest/v1/hasil_skrining?select=*,warga(nama_lengkap),klinik(nama)');
      final response = await http.get(url, headers: ApiConfig.getHeaders(token: _authToken));
      
      if (response.statusCode != 200) {
        throw Exception('Gagal mengambil hasil skrining.');
      }

      final list = jsonDecode(response.body) as List;
      return list.map((item) {
        // Unpack join maps
        final wargaObj = item['warga'] as Map<String, dynamic>?;
        final klinikObj = item['klinik'] as Map<String, dynamic>?;
        
        final map = Map<String, dynamic>.from(item);
        map['warga_nama'] = wargaObj != null ? wargaObj['nama_lengkap'] : 'Tidak diketahui';
        map['klinik_nama'] = klinikObj != null ? klinikObj['nama'] : null;
        
        return HasilSkrining.fromJson(map);
      }).toList();
    }
  }

  Future<HasilSkrining> insertHasilSkrining({
    required String sesiId,
    required String wargaNik,
    required Map<String, dynamic> jawabanGejala,
    required int skorTotal,
    required String levelRisiko,
    String? klinikId,
    String? catatanKader,
  }) async {
    final newSkrining = HasilSkrining(
      id: isMockMode ? 'skrining-uuid-${nowString()}' : '',
      sesiId: sesiId,
      wargaNik: wargaNik,
      jawabanGejala: jawabanGejala,
      skorTotal: skorTotal,
      levelRisiko: levelRisiko,
      klinikId: klinikId,
      catatanKader: catatanKader,
      diperiksaPada: DateTime.now(),
    );

    if (isMockMode) {
      // Fill UI helpers
      final warga = _mockWargas.firstWhere((w) => w.nik == wargaNik, orElse: () => Warga(nik: wargaNik, namaLengkap: 'Warga Mock', alamat: '', tanggalLahir: DateTime.now(), jenisKelamin: 'L'));
      final klinik = klinikId != null ? _mockKliniks.firstWhere((k) => k.id == klinikId) : null;
      
      final savedSkrining = HasilSkrining(
        id: newSkrining.id,
        sesiId: newSkrining.sesiId,
        wargaNik: newSkrining.wargaNik,
        jawabanGejala: newSkrining.jawabanGejala,
        skorTotal: newSkrining.skorTotal,
        levelRisiko: newSkrining.levelRisiko,
        klinikId: newSkrining.klinikId,
        catatanKader: newSkrining.catatanKader,
        diperiksaPada: newSkrining.diperiksaPada,
        wargaNama: warga.namaLengkap,
        klinikNama: klinik?.nama,
      );

      _mockHasilSkrinings.add(savedSkrining);

      // Increment count on mock session
      final sesiIdx = _mockSesiPemeriksaans.indexWhere((s) => s.id == sesiId);
      if (sesiIdx != -1) {
        final currentSesi = _mockSesiPemeriksaans[sesiIdx];
        _mockSesiPemeriksaans[sesiIdx] = SesiPemeriksaan(
          id: currentSesi.id,
          kaderId: currentSesi.kaderId,
          eventId: currentSesi.eventId,
          tanggalSesi: currentSesi.tanggalSesi,
          lokasiAlamat: currentSesi.lokasiAlamat,
          totalDiperiksa: currentSesi.totalDiperiksa + 1,
          status: currentSesi.status,
          dibuatPada: currentSesi.dibuatPada,
        );
      }

      return savedSkrining;
    } else {
      // Save skrining row
      final url = Uri.parse('${ApiConfig.baseUrl}/rest/v1/hasil_skrining');
      final body = newSkrining.toJson();
      body.remove('id');

      final response = await http.post(
        url,
        headers: {
          ...ApiConfig.getHeaders(token: _authToken),
          'Prefer': 'return=representation',
        },
        body: jsonEncode(body),
      );

      if (response.statusCode != 201) {
        throw Exception('Gagal menyimpan hasil skrining TBC.');
      }

      // Increment total count in sessions table
      final updateSesiUrl = Uri.parse('${ApiConfig.baseUrl}/rest/v1/rpc/increment_sesi_total');
      // Supabase RPC or direct PATCH
      await http.post(
        updateSesiUrl,
        headers: ApiConfig.getHeaders(token: _authToken),
        body: jsonEncode({'p_sesi_id': sesiId}),
      ).catchError((_) {
        // Fallback to PATCH if RPC not defined
        final patchSesiUrl = Uri.parse('${ApiConfig.baseUrl}/rest/v1/sesi_pemeriksaan?id=eq.$sesiId');
        return http.patch(
          patchSesiUrl,
          headers: ApiConfig.getHeaders(token: _authToken),
          body: jsonEncode({'total_diperiksa': 'total_diperiksa + 1'}), // raw increment not supported easily by standard REST unless handled by DB trigger
        );
      });

      final createdList = jsonDecode(response.body) as List;
      return HasilSkrining.fromJson(createdList.first);
    }
  }

  // --- 7. REPORT A (REKAP SOSIALISASI) SERVICES ---

  Future<List<ReportA>> fetchReportAList() async {
    if (isMockMode) {
      return List.from(_mockReportsA);
    } else {
      if (_currentKader == null) return [];
      final url = Uri.parse('${ApiConfig.baseUrl}/rest/v1/report_a?kader_id=eq.${_currentKader!.id}&select=*');
      final response = await http.get(url, headers: ApiConfig.getHeaders(token: _authToken));

      if (response.statusCode != 200) {
        throw Exception('Gagal mengambil rekap sosialisasi.');
      }

      final list = jsonDecode(response.body) as List;
      return list.map((item) => ReportA.fromJson(item)).toList();
    }
  }

  Future<ReportA> insertReportA({
    required String eventId,
    required int jumlahPeserta,
    required String catatan,
    List<String> fotoUrl = const [],
  }) async {
    final newReport = ReportA(
      id: isMockMode ? 'reporta-uuid-${nowString()}' : '',
      eventId: eventId,
      kaderId: _currentKader?.id ?? 'kader-uuid-1111-2222',
      jumlahPeserta: jumlahPeserta,
      catatan: catatan,
      fotoUrl: fotoUrl,
      dibuatPada: DateTime.now(),
    );

    if (isMockMode) {
      _mockReportsA.add(newReport);
      
      // Update Event status in mock list
      final idx = _mockEvents.indexWhere((e) => e.id == eventId);
      if (idx != -1) {
        final ev = _mockEvents[idx];
        _mockEvents[idx] = Event(
          id: ev.id,
          kaderId: ev.kaderId,
          judul: ev.judul,
          tanggalPelaksanaan: ev.tanggalPelaksanaan,
          lokasiAlamat: ev.lokasiAlamat,
          status: 'selesai', // completed
          dibuatPada: ev.dibuatPada,
        );
      }

      return newReport;
    } else {
      final url = Uri.parse('${ApiConfig.baseUrl}/rest/v1/report_a');
      final body = newReport.toJson();
      body.remove('id');

      final response = await http.post(
        url,
        headers: {
          ...ApiConfig.getHeaders(token: _authToken),
          'Prefer': 'return=representation',
        },
        body: jsonEncode(body),
      );

      if (response.statusCode != 201) {
        throw Exception('Gagal mengirim rekap sosialisasi.');
      }

      // Update Event status to 'selesai'
      final patchEventUrl = Uri.parse('${ApiConfig.baseUrl}/rest/v1/event?id=eq.$eventId');
      await http.patch(
        patchEventUrl,
        headers: ApiConfig.getHeaders(token: _authToken),
        body: jsonEncode({'status': 'selesai'}),
      );

      final createdList = jsonDecode(response.body) as List;
      return ReportA.fromJson(createdList.first);
    }
  }

  // Utils
  String nowString() => DateTime.now().millisecondsSinceEpoch.toString();
}
