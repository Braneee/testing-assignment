// lib/screens/screening_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import '../utils/app_theme.dart';
import '../models/warga_model.dart';
import '../models/klinik_model.dart';
import '../models/sesi_pemeriksaan_model.dart';
import '../models/event_model.dart';
import '../services/api_service.dart';

class ScreeningScreen extends StatefulWidget {
  final SesiPemeriksaan? initialSesi;
  const ScreeningScreen({super.key, this.initialSesi});

  @override
  State<ScreeningScreen> createState() => _ScreeningScreenState();
}

class _ScreeningScreenState extends State<ScreeningScreen> {
  int _currentStep = 0; // 0: Identitas, 1: Skrining Gejala, 2: Hasil & Rujukan
  bool _isLoading = false;

  // Session State
  SesiPemeriksaan? _activeSesi;
  List<SesiPemeriksaan> _sesiList = [];
  List<Event> _eventList = [];
  bool _loadingSesi = false;

  // Step 1: Identitas Form Controllers
  final _idFormKey = GlobalKey<FormState>();
  final _nikCtrl = TextEditingController();
  final _namaCtrl = TextEditingController();
  final _alamatCtrl = TextEditingController();
  DateTime? _tanggalLahir;
  String _jenisKelamin = 'L'; // L / P
  bool _consentChecked = false;

  // Step 2: Questionnaire Checklist State
  // Lapis 1 (WHO 4-Symptoms)
  bool _sympBatuk = false; // Batuk >= 2 minggu
  bool _sympDemam = false; // Demam > 2 minggu
  bool _sympKeringat = false; // Keringat malam
  bool _sympBeratBadan = false; // Penurunan BB

  // Lapis 2 (Risk Factors)
  bool _riskBatukDarah = false; // Batuk darah (+3)
  bool _riskKontak = false; // Kontak serumah (+3)
  bool _riskKomorbid = false; // DM / HIV (+2)
  bool _riskMerokok = false; // Merokok aktif (+1)
  bool _riskKumuh = false; // Lingkungan kumuh (+1)

  // Step 3: Referral & Finalization State
  List<Klinik> _klinikList = [];
  Klinik? _selectedKlinik;
  final _catatanCtrl = TextEditingController();
  double? _userLat = -6.2441; // Mock GPS
  double? _userLng = 106.7922;

  @override
  void initState() {
    super.initState();
    _activeSesi = widget.initialSesi;
    _loadSessionInfo();
    _loadClinics();
  }

  Future<void> _loadSessionInfo() async {
    setState(() => _loadingSesi = true);
    try {
      final api = ApiService();
      final lists = await Future.wait([
        api.fetchSesiList(),
        api.fetchEventList(),
      ]);
      setState(() {
        _sesiList = lists[0] as List<SesiPemeriksaan>;
        _eventList = (lists[1] as List<Event>).where((e) => e.status == 'disetujui').toList();
        
        // Find an active session if not passed
        if (_activeSesi == null && _sesiList.isNotEmpty) {
          final active = _sesiList.where((s) => s.status == 'aktif');
          if (active.isNotEmpty) {
            _activeSesi = active.first;
          }
        }
      });
    } catch (_) {}
    setState(() => _loadingSesi = false);
  }

  Future<void> _loadClinics() async {
    try {
      final list = await ApiService().fetchKlinikList();
      setState(() {
        _klinikList = list;
        // Mock distance calculations
        for (var k in _klinikList) {
          k.jarakKm = _calcDistance(_userLat!, _userLng!, k.lat, k.lng);
        }
        _klinikList.sort((a, b) => (a.jarakKm ?? 999).compareTo(b.jarakKm ?? 999));
      });
    } catch (_) {}
  }

  double _calcDistance(double lat1, double lng1, double lat2, double lng2) {
    // Haversine formula
    final dLat = (lat2 - lat1) * 3.141592653589793 / 180.0;
    final dLng = (lng2 - lng1) * 3.141592653589793 / 180.0;
    final a = (double.parse((dLat / 2).toString()) * double.parse((dLat / 2).toString())) +
        (double.parse((lat1 * 3.141592653589793 / 180.0).toString()) * double.parse((lat2 * 3.141592653589793 / 180.0).toString()) *
        double.parse((dLng / 2).toString()) * double.parse((dLng / 2).toString()));
    return double.parse((12742.0 * double.parse((a).toString())).toStringAsFixed(1));
  }

  // Two-Tier Logic & Scoring Engine
  bool get _hasLapis1Gejala => _sympBatuk || _sympDemam || _sympKeringat || _sympBeratBadan;

  int get _calculateScore {
    if (!_hasLapis1Gejala) return 0;
    
    int score = 0;
    // Symptoms weight
    if (_sympBatuk) score += 3;
    if (_sympDemam) score += 2;
    if (_sympKeringat) score += 2;
    if (_sympBeratBadan) score += 2;

    // Risk factors weight
    if (_riskBatukDarah) score += 3;
    if (_riskKontak) score += 3;
    if (_riskKomorbid) score += 2;
    if (_riskMerokok) score += 1;
    if (_riskKumuh) score += 1;

    return score;
  }

  String get _riskLevel {
    final score = _calculateScore;
    if (score == 0 || score <= 3) return 'Rendah';
    if (score <= 7) return 'Sedang';
    return 'Tinggi';
  }

  Color get _riskColor {
    final level = _riskLevel;
    if (level == 'Rendah') return AppColors.success;
    if (level == 'Sedang') return AppColors.warning;
    return AppColors.error;
  }

  void _createNewSesi() async {
    final lokasiCtrl = TextEditingController();
    String? selectedEventId;

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: const Text('Mulai Sesi Pemeriksaan Baru', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Lokasi Alamat Sesi *', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
              const SizedBox(height: 6),
              TextField(
                controller: lokasiCtrl,
                decoration: const InputDecoration(hintText: 'Nama Balai, RW, RT, atau alamat H-H'),
              ),
              const SizedBox(height: 12),
              const Text('Hubungkan dengan Event (Opsional)', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
              const SizedBox(height: 6),
              DropdownButtonFormField<String>(
                value: selectedEventId,
                decoration: const InputDecoration(hintText: 'Pilih event aktif'),
                items: [
                  const DropdownMenuItem(value: null, child: Text('Sesi Mandiri (Tidak Terkait Event)')),
                  ..._eventList.map((e) => DropdownMenuItem(value: e.id, child: Text(e.judul))),
                ],
                onChanged: (val) => setDialogState(() => selectedEventId = val),
              ),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text('Batal')),
            ElevatedButton(
              onPressed: () async {
                if (lokasiCtrl.text.trim().isEmpty) return;
                Navigator.pop(context);
                setState(() => _isLoading = true);
                try {
                  final newSesi = await ApiService().createSesi(lokasiCtrl.text.trim(), eventId: selectedEventId);
                  setState(() {
                    _activeSesi = newSesi;
                    _sesiList.add(newSesi);
                  });
                  if (!mounted) return;
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Sesi pemeriksaan berhasil dimulai'), backgroundColor: AppColors.success),
                  );
                } catch (e) {
                  if (!mounted) return;
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(e.toString()), backgroundColor: AppColors.error),
                  );
                }
                setState(() => _isLoading = false);
              },
              child: const Text('Mulai Sesi'),
            ),
          ],
        ),
      ),
    );
  }

  void _goNext() {
    if (_currentStep == 0) {
      if (_activeSesi == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Silakan pilih atau buat Sesi Pemeriksaan aktif terlebih dahulu.'), backgroundColor: AppColors.warning),
        );
        return;
      }
      if (!_idFormKey.currentState!.validate()) return;
      if (_tanggalLahir == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Tanggal lahir wajib diisi.'), backgroundColor: AppColors.warning),
        );
        return;
      }
      if (!_consentChecked) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Verbal consent wajib disetujui.'), backgroundColor: AppColors.warning),
        );
        return;
      }
      setState(() => _currentStep = 1);
    } else if (_currentStep == 1) {
      setState(() {
        _currentStep = 2;
        // Automatically preselect nearest clinic if Risk is Tinggi and none selected
        if (_riskLevel == 'Tinggi' && _selectedKlinik == null && _klinikList.isNotEmpty) {
          _selectedKlinik = _klinikList.first;
        }
      });
    }
  }

  void _goBack() {
    if (_currentStep > 0) {
      setState(() => _currentStep--);
    }
  }

  void _submitScreening() async {
    setState(() => _isLoading = true);
    try {
      final api = ApiService();
      
      // 1. Save Citizen Profile
      final warga = Warga(
        nik: _nikCtrl.text.trim(),
        namaLengkap: _namaCtrl.text.trim(),
        alamat: _alamatCtrl.text.trim(),
        tanggalLahir: _tanggalLahir!,
        jenisKelamin: _jenisKelamin,
      );
      await api.upsertWarga(warga);

      // 2. Prepare Questionnaire Responses JSON
      final jawaban = {
        'lapis1': {
          'batuk': _sympBatuk,
          'demam': _sympDemam,
          'keringat': _sympKeringat,
          'bb': _sympBeratBadan,
        },
        'lapis2': {
          'batuk_darah': _riskBatukDarah,
          'kontak': _riskKontak,
          'komorbid': _riskKomorbid,
          'merokok': _riskMerokok,
          'kumuh': _riskKumuh,
        }
      };

      // 3. Save Hasil Skrining
      await api.insertHasilSkrining(
        sesiId: _activeSesi!.id,
        wargaNik: warga.nik,
        jawabanGejala: jawaban,
        skorTotal: _calculateScore,
        levelRisiko: _riskLevel.toLowerCase(),
        klinikId: _riskLevel == 'Tinggi' ? _selectedKlinik?.id : null,
        catatanKader: _catatanCtrl.text.trim().isEmpty ? null : _catatanCtrl.text.trim(),
      );

      if (!mounted) return;
      setState(() => _isLoading = false);

      // Show Success dialog
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (_) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          contentPadding: const EdgeInsets.all(24),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 64,
                height: 64,
                decoration: const BoxDecoration(color: AppColors.success, shape: BoxShape.circle),
                child: const Icon(Icons.check, color: Colors.white, size: 40),
              ),
              const SizedBox(height: 16),
              const Text('Skrining Terkirim!', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
              const SizedBox(height: 8),
              Text(
                'Data pemeriksaan warga ${_namaCtrl.text} berhasil dikirim ke server Supabase.',
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 13, height: 1.5, color: Colors.grey),
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.pop(context); // Close dialog
                    Navigator.pop(context); // Return to home screen
                  },
                  style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF003366)),
                  child: const Text('Kembali ke Beranda'),
                ),
              ),
            ],
          ),
        ),
      );
    } catch (e) {
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Terjadi kesalahan: ${e.toString()}'), backgroundColor: AppColors.error),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFCFCFC),
      appBar: AppBar(
        title: const Text('Skrining TBC Warga'),
        backgroundColor: const Color(0xFF003366), // Professional Navy
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: AppColors.primary))
          : Column(
              children: [
                _buildStepperProgress(),
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(16),
                    child: _buildStepBody(),
                  ),
                ),
                _buildBottomNavigation(),
              ],
            ),
    );
  }

  // --- STEPPER PROGRESS BAR ---
  Widget _buildStepperProgress() {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 24),
      child: Row(
        children: [
          _stepIndicator(0, 'Identitas'),
          _stepDivider(0),
          _stepIndicator(1, 'Pemeriksaan'),
          _stepDivider(1),
          _stepIndicator(2, 'Hasil & Tindakan'),
        ],
      ),
    );
  }

  Widget _stepIndicator(int step, String title) {
    final isCompleted = _currentStep > step;
    final isActive = _currentStep == step;
    return Row(
      children: [
        Container(
          width: 28,
          height: 28,
          decoration: BoxDecoration(
            color: isCompleted
                ? AppColors.success
                : isActive
                    ? const Color(0xFF003366)
                    : Colors.grey[300],
            shape: BoxShape.circle,
          ),
          child: Center(
            child: isCompleted
                ? const Icon(Icons.check, size: 16, color: Colors.white)
                : Text(
                    '${step + 1}',
                    style: TextStyle(
                      color: isActive || isCompleted ? Colors.white : Colors.grey[600],
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
          ),
        ),
        const SizedBox(width: 8),
        Text(
          title,
          style: TextStyle(
            color: isActive ? const Color(0xFF003366) : (isCompleted ? Colors.grey[800] : Colors.grey[500]),
            fontWeight: isActive || isCompleted ? FontWeight.bold : FontWeight.normal,
            fontSize: 12,
          ),
        )
      ],
    );
  }

  Widget _stepDivider(int step) {
    final isCompleted = _currentStep > step;
    return Expanded(
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 8),
        height: 2,
        color: isCompleted ? AppColors.success : Colors.grey[300],
      ),
    );
  }

  // --- STEPS BODY ---
  Widget _buildStepBody() {
    switch (_currentStep) {
      case 0:
        return _buildStepIdentitas();
      case 1:
        return _buildStepScreening();
      case 2:
        return _buildStepHasil();
      default:
        return const SizedBox.shrink();
    }
  }

  // STEP 1: IDENTITAS WARGA
  Widget _buildStepIdentitas() {
    return Form(
      key: _idFormKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Sesi Pemeriksaan selector Card
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.grey[200]!),
              boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 10)],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Sesi Pemeriksaan Aktif', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Color(0xFF003366))),
                    TextButton.icon(
                      onPressed: _createNewSesi,
                      icon: const Icon(Icons.add, size: 16),
                      label: const Text('Sesi Baru', style: TextStyle(fontSize: 12)),
                      style: TextButton.styleFrom(
                        padding: EdgeInsets.zero,
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        foregroundColor: AppColors.primary,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                _loadingSesi
                    ? const LinearProgressIndicator(color: AppColors.primary)
                    : _activeSesi == null
                        ? Text(
                            'Belum ada Sesi Pemeriksaan. Buat Sesi Baru terlebih dahulu di atas.',
                            style: TextStyle(color: AppColors.error, fontSize: 12),
                          )
                        : Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  const Icon(Icons.location_on, size: 16, color: Colors.grey),
                                  const SizedBox(width: 6),
                                  Expanded(
                                    child: Text(
                                      _activeSesi!.lokasiAlamat,
                                      style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'Tanggal: ${DateFormat('dd MMMM yyyy').format(_activeSesi!.tanggalSesi)}  |  Total diperiksa: ${_activeSesi!.totalDiperiksa}',
                                style: const TextStyle(color: Colors.grey, fontSize: 11),
                              ),
                            ],
                          ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          const Text('Identitas Warga', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: Color(0xFF003366))),
          const SizedBox(height: 12),

          // NIK
          _fieldLabel('NIK Warga (KTP) *'),
          TextFormField(
            controller: _nikCtrl,
            keyboardType: TextInputType.number,
            maxLength: 16,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            decoration: const InputDecoration(hintText: 'Masukkan 16 digit NIK', counterText: ''),
            validator: (v) {
              if (v == null || v.isEmpty) return 'NIK wajib diisi';
              if (v.length != 16) return 'NIK harus terdiri dari 16 digit';
              return null;
            },
          ),
          const SizedBox(height: 14),

          // Nama Lengkap
          _fieldLabel('Nama Lengkap Warga *'),
          TextFormField(
            controller: _namaCtrl,
            keyboardType: TextInputType.name,
            decoration: const InputDecoration(hintText: 'Nama lengkap sesuai KTP'),
            validator: (v) => v == null || v.isEmpty ? 'Nama wajib diisi' : null,
          ),
          const SizedBox(height: 14),

          // Alamat
          _fieldLabel('Alamat Lengkap *'),
          TextFormField(
            controller: _alamatCtrl,
            maxLines: 2,
            decoration: const InputDecoration(hintText: 'Alamat tempat tinggal saat ini'),
            validator: (v) => v == null || v.isEmpty ? 'Alamat wajib diisi' : null,
          ),
          const SizedBox(height: 14),

          // Tanggal Lahir & Jenis Kelamin Row
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _fieldLabel('Tanggal Lahir *'),
                    InkWell(
                      onTap: () async {
                        final date = await showDatePicker(
                          context: context,
                          initialDate: DateTime.now().subtract(const Duration(days: 365 * 30)),
                          firstDate: DateTime(1900),
                          lastDate: DateTime.now(),
                          builder: (context, child) {
                            return Theme(
                              data: Theme.of(context).copyWith(
                                colorScheme: const ColorScheme.light(
                                  primary: Color(0xFF003366),
                                  onPrimary: Colors.white,
                                ),
                              ),
                              child: child!,
                            );
                          },
                        );
                        if (date != null) {
                          setState(() => _tanggalLahir = date);
                        }
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: Colors.grey[300]!),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              _tanggalLahir == null
                                  ? 'Pilih Tanggal'
                                  : DateFormat('dd/MM/yyyy').format(_tanggalLahir!),
                              style: TextStyle(
                                color: _tanggalLahir == null ? Colors.grey[600] : Colors.black,
                                fontSize: 14,
                              ),
                            ),
                            const Icon(Icons.calendar_today_outlined, size: 18, color: Colors.grey),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _fieldLabel('Jenis Kelamin *'),
                    DropdownButtonFormField<String>(
                      value: _jenisKelamin,
                      items: const [
                        DropdownMenuItem(value: 'L', child: Text('Laki-laki')),
                        DropdownMenuItem(value: 'P', child: Text('Perempuan')),
                      ],
                      onChanged: (val) => setState(() => _jenisKelamin = val!),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),

          // Consent Checkbox
          CheckboxListTile(
            value: _consentChecked,
            onChanged: (val) => setState(() => _consentChecked = val ?? false),
            title: const Text(
              'Pernyataan Persetujuan Sukarela',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
            ),
            subtitle: const Text(
              'Dengan ini warga menyatakan setuju untuk menjalani skrining TBC secara sukarela dan memberikan persetujuan verbal data dicatat.',
              style: TextStyle(fontSize: 11, height: 1.3),
            ),
            controlAffinity: ListTileControlAffinity.leading,
            contentPadding: EdgeInsets.zero,
            activeColor: const Color(0xFF003366),
          ),
        ],
      ),
    );
  }

  // STEP 2: SCREENING (TWO-TIER GEJALA & RISIKO)
  Widget _buildStepScreening() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Real-time Score Indicator Panel
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.grey[200]!),
            boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 10)],
          ),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Skor Skrining TBC', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: _riskColor.withOpacity(0.12),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      'Risiko $_riskLevel',
                      style: TextStyle(color: _riskColor, fontWeight: FontWeight.bold, fontSize: 12),
                    ),
                  )
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Text(
                    '$_calculateScore',
                    style: TextStyle(fontSize: 36, fontWeight: FontWeight.bold, color: _riskColor),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(6),
                          child: LinearProgressIndicator(
                            value: _calculateScore / 18,
                            minHeight: 8,
                            color: _riskColor,
                            backgroundColor: Colors.grey[100],
                          ),
                        ),
                        const SizedBox(height: 4),
                        const Text('Total bobot nilai dari gejala yang dialami', style: TextStyle(color: Colors.grey, fontSize: 11)),
                      ],
                    ),
                  )
                ],
              )
            ],
          ),
        ),
        const SizedBox(height: 20),

        // LAPIS 1 SECTION
        _sectionHeader('Lapis 1: Skrining 4-Gejala Utama (WHO)'),
        const SizedBox(height: 6),
        const Text(
          'Tanyakan kepada warga apakah mereka mengalami salah satu gejala berikut:',
          style: TextStyle(color: Colors.grey, fontSize: 12),
        ),
        const SizedBox(height: 12),

        _buildCheckItem(
          title: 'Batuk terus-menerus',
          subtitle: 'Berlangsung selama 2 minggu atau lebih',
          value: _sympBatuk,
          onChanged: (val) => setState(() => _sympBatuk = val ?? false),
        ),
        _buildCheckItem(
          title: 'Demam berkepanjangan',
          subtitle: 'Suhu tubuh tinggi berlangsung lebih dari 2 minggu',
          value: _sympDemam,
          onChanged: (val) => setState(() => _sympDemam = val ?? false),
        ),
        _buildCheckItem(
          title: 'Keringat malam tanpa aktivitas',
          subtitle: 'Keringat berlebih di malam hari tanpa aktivitas fisik',
          value: _sympKeringat,
          onChanged: (val) => setState(() => _sympKeringat = val ?? false),
        ),
        _buildCheckItem(
          title: 'Penurunan berat badan',
          subtitle: 'Penurunan BB secara signifikan tanpa alasan yang jelas',
          value: _sympBeratBadan,
          onChanged: (val) => setState(() => _sympBeratBadan = val ?? false),
        ),

        const SizedBox(height: 20),

        // LAPIS 2 SECTION (CONDITIONAL)
        if (_hasLapis1Gejala) ...[
          _sectionHeader('Lapis 2: Faktor Risiko & Lingkungan'),
          const SizedBox(height: 6),
          const Text(
            'Karena ada gejala Lapis 1 positif, lapis 2 wajib diisi untuk menilai faktor pemberat:',
            style: TextStyle(color: Colors.grey, fontSize: 12),
          ),
          const SizedBox(height: 12),

          _buildCheckItem(
            title: 'Batuk Darah (Hemoptisis)',
            subtitle: 'Mengeluarkan darah saat batuk (Bobot: +3)',
            value: _riskBatukDarah,
            onChanged: (val) => setState(() => _riskBatukDarah = val ?? false),
            badgeScore: '+3',
          ),
          _buildCheckItem(
            title: 'Kontak Serumah Pasien TBC',
            subtitle: 'Tinggal satu rumah dengan penderita TBC aktif (Bobot: +3)',
            value: _riskKontak,
            onChanged: (val) => setState(() => _riskKontak = val ?? false),
            badgeScore: '+3',
          ),
          _buildCheckItem(
            title: 'Penyakit Penyerta (Komorbid)',
            subtitle: 'Memiliki riwayat Diabetes Melitus (DM) atau HIV (Bobot: +2)',
            value: _riskKomorbid,
            onChanged: (val) => setState(() => _riskKomorbid = val ?? false),
            badgeScore: '+2',
          ),
          _buildCheckItem(
            title: 'Merokok Aktif',
            subtitle: 'Merokok aktif setiap hari (Bobot: +1)',
            value: _riskMerokok,
            onChanged: (val) => setState(() => _riskMerokok = val ?? false),
            badgeScore: '+1',
          ),
          _buildCheckItem(
            title: 'Lingkungan Padat / Kumuh',
            subtitle: 'Tempat tinggal padat penduduk dan kurang ventilasi (Bobot: +1)',
            value: _riskKumuh,
            onChanged: (val) => setState(() => _riskKumuh = val ?? false),
            badgeScore: '+1',
          ),
        ] else ...[
          // Lapis 2 is hidden alert
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.success.withOpacity(0.08),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: AppColors.success.withOpacity(0.2)),
            ),
            child: Row(
              children: [
                const Icon(Icons.info_outline, color: AppColors.success, size: 20),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Warga tidak memiliki gejala utama WHO (Lapis 1). Lapis 2 disembunyikan dan warga diklasifikasikan sebagai Risiko Rendah (Skor: 0).',
                    style: TextStyle(color: AppColors.success.withOpacity(0.9), fontSize: 12, height: 1.4),
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }

  Widget _sectionHeader(String title) {
    return Text(
      title,
      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Color(0xFF003366)),
    );
  }

  Widget _buildCheckItem({
    required String title,
    required String subtitle,
    required bool value,
    required ValueChanged<bool?> onChanged,
    String? badgeScore,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: value ? const Color(0xFF003366).withOpacity(0.3) : Colors.grey[200]!),
      ),
      child: CheckboxListTile(
        value: value,
        onChanged: onChanged,
        title: Row(
          children: [
            Expanded(child: Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13))),
            if (badgeScore != null)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(color: const Color(0xFF003366).withOpacity(0.1), borderRadius: BorderRadius.circular(4)),
                child: Text(badgeScore, style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Color(0xFF003366))),
              )
          ],
        ),
        subtitle: Text(subtitle, style: const TextStyle(fontSize: 11, color: Colors.grey)),
        activeColor: const Color(0xFF003366),
        controlAffinity: ListTileControlAffinity.trailing,
      ),
    );
  }

  // STEP 3: HASIL & RUJUKAN
  Widget _buildStepHasil() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Hasil Risk Panel
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: _riskColor.withOpacity(0.08),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: _riskColor.withOpacity(0.2)),
          ),
          child: Column(
            children: [
              Text('HASIL PEMERIKSAAN WARGA', style: TextStyle(color: _riskColor, fontWeight: FontWeight.bold, fontSize: 11, letterSpacing: 0.8)),
              const SizedBox(height: 8),
              Text(
                'Risiko $_riskLevel',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: _riskColor),
              ),
              const SizedBox(height: 6),
              Text(
                'Total Skor: $_calculateScore Poin',
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: _riskColor),
              ),
              const SizedBox(height: 14),
              const Divider(color: Colors.white70),
              const SizedBox(height: 8),
              Text(
                _getReferralRecommendation(),
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 12, height: 1.4, color: _riskColor.withOpacity(0.9), fontWeight: FontWeight.w500),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),

        // Summary Identitas
        const Text('Ringkasan Data Warga', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Color(0xFF003366))),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12), border: Border.all(color: Colors.grey[200]!)),
          child: Column(
            children: [
              _summaryRow('Nama Lengkap', _namaCtrl.text),
              _summaryRow('NIK', _nikCtrl.text),
              _summaryRow('Alamat', _alamatCtrl.text),
              _summaryRow('Jenis Kelamin', _jenisKelamin == 'L' ? 'Laki-laki' : 'Perempuan'),
              _summaryRow('Tgl Lahir', _tanggalLahir == null ? '' : DateFormat('dd MMMM yyyy').format(_tanggalLahir!)),
            ],
          ),
        ),
        const SizedBox(height: 20),

        // KLINIK REFERRAL SECTION (Conditional on Risiko Tinggi)
        if (_riskLevel == 'Tinggi') ...[
          const Text('Rekomendasi Klinik Terdekat *', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Color(0xFF003366))),
          const SizedBox(height: 4),
          const Text('Pilih klinik untuk rujukan pemeriksaan BTA/Rontgen:', style: TextStyle(color: Colors.grey, fontSize: 11)),
          const SizedBox(height: 8),
          _klinikList.isEmpty
              ? const Padding(
                  padding: EdgeInsets.all(8.0),
                  child: Text('Tidak ada klinik rujukan ditemukan.', style: TextStyle(fontSize: 12, color: Colors.grey)),
                )
              : ListView.separated(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: _klinikList.take(3).length,
                  separatorBuilder: (_, __) => const SizedBox(height: 8),
                  itemBuilder: (_, idx) {
                    final k = _klinikList[idx];
                    final isSelected = _selectedKlinik?.id == k.id;
                    return InkWell(
                      onTap: () => setState(() => _selectedKlinik = k),
                      child: Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: isSelected ? const Color(0xFF003366) : Colors.grey[200]!),
                        ),
                        child: Row(
                          children: [
                            Radio<Klinik>(
                              value: k,
                              groupValue: _selectedKlinik,
                              onChanged: (val) => setState(() => _selectedKlinik = val),
                              activeColor: const Color(0xFF003366),
                            ),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(k.nama, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                                  const SizedBox(height: 2),
                                  Text(k.alamat, style: const TextStyle(fontSize: 11, color: Colors.grey), maxLines: 1, overflow: TextOverflow.ellipsis),
                                ],
                              ),
                            ),
                            if (k.jarakKm != null)
                              Text('${k.jarakKm} km', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: AppColors.primary)),
                          ],
                        ),
                      ),
                    );
                  },
                ),
          const SizedBox(height: 20),
        ],

        // Catatan Kader
        const Text('Catatan Kader (Opsional)', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Color(0xFF003366))),
        const SizedBox(height: 8),
        TextField(
          controller: _catatanCtrl,
          maxLines: 3,
          decoration: const InputDecoration(hintText: 'Tuliskan catatan tambahan mengenai kondisi warga atau kesepakatan tindak lanjut...'),
        ),
      ],
    );
  }

  Widget _summaryRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(width: 100, child: Text(label, style: const TextStyle(fontSize: 12, color: Colors.grey))),
          const SizedBox(width: 8),
          Expanded(child: Text(value, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold))),
        ],
      ),
    );
  }

  String _getReferralRecommendation() {
    final level = _riskLevel;
    if (level == 'Rendah') {
      return 'Tindakan: Berikan edukasi pencegahan TBC, PHBS (Perilaku Hidup Bersih & Sehat), dan jadwalkan skrining ulang dalam 6 bulan.';
    }
    if (level == 'Sedang') {
      return 'Tindakan: Pantau perkembangan gejala secara intensif, sarankan warga melakukan cek kesehatan di Puskesmas terdekat, dan jadwalkan skrining ulang dalam 1 bulan.';
    }
    return 'Tindakan: Rujuk segera warga ke Klinik/Faskes rujukan untuk pemeriksaan dahak (TCM/BTA) atau rontgen dada.';
  }

  // --- BOTTOM ACTION NAVIGATION BAR ---
  Widget _buildBottomNavigation() {
    final isLastStep = _currentStep == 2;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: Colors.grey[200]!)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Back Button
          _currentStep > 0
              ? OutlinedButton(
                  onPressed: _goBack,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: const Color(0xFF003366),
                    side: const BorderSide(color: Color(0xFF003366)),
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
                  ),
                  child: const Text('Kembali'),
                )
              : const SizedBox.shrink(),
          
          // Next/Submit Button
          ElevatedButton(
            onPressed: isLastStep ? _submitScreening : _goNext,
            style: ElevatedButton.styleFrom(
              backgroundColor: isLastStep ? AppColors.success : const Color(0xFF003366),
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
            ),
            child: Text(isLastStep ? 'Simpan & Kirim' : 'Lanjutkan'),
          ),
        ],
      ),
    );
  }

  Widget _fieldLabel(String label) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Text(
        label,
        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: AppColors.textPrimary),
      ),
    );
  }
}
