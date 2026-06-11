// lib/screens/laporan_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import '../utils/app_theme.dart';
import '../models/hasil_skrining_model.dart';
import '../models/event_model.dart';
import '../services/api_service.dart';
import 'input_laporan_screen.dart';

class LaporanScreen extends StatefulWidget {
  const LaporanScreen({super.key});

  @override
  State<LaporanScreen> createState() => LaporanScreenState();
}

class LaporanScreenState extends State<LaporanScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  
  // Tab 1 state: Hasil Skrining
  List<HasilSkrining> _screeningList = [];
  String _filterRisk = 'Semua';
  final _riskFilters = ['Semua', 'Rendah', 'Sedang', 'Tinggi'];
  bool _loadingScreening = false;

  // Tab 2 state: Events
  List<Event> _eventList = [];
  bool _loadingEvents = false;

  /// Switch between tabs (0 = Skrining Warga, 1 = Kegiatan & Event)
  void switchSubTab(int index) {
    if (_tabController.index != index) {
      _tabController.animateTo(index);
    }
  }

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _tabController.addListener(() {
      if (_tabController.indexIsChanging) return;
      _refreshTab(_tabController.index);
    });
    _refreshTab(0);
  }

  void _refreshTab(int tabIndex) {
    if (tabIndex == 0) {
      _loadScreeningList();
    } else {
      _loadEventList();
    }
  }

  Future<void> _loadScreeningList() async {
    if (mounted) setState(() => _loadingScreening = true);
    try {
      final list = await ApiService().fetchHasilSkriningList();
      if (mounted) {
        setState(() {
          _screeningList = list;
        });
      }
    } catch (_) {}
    if (mounted) setState(() => _loadingScreening = false);
  }

  Future<void> _loadEventList() async {
    if (mounted) setState(() => _loadingEvents = true);
    try {
      final list = await ApiService().fetchEventList();
      if (mounted) {
        setState(() {
          _eventList = list;
        });
      }
    } catch (_) {}
    if (mounted) setState(() => _loadingEvents = false);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  List<HasilSkrining> get _filteredScreenings {
    if (_filterRisk == 'Semua') return _screeningList;
    return _screeningList.where((h) => h.levelRisiko.toLowerCase() == _filterRisk.toLowerCase()).toList();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    
    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: const Text('Laporan Lapangan'),
        backgroundColor: const Color(0xFF003366),
        foregroundColor: Colors.white,
        bottom: TabBar(
          controller: _tabController,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white70,
          indicatorColor: Colors.white,
          indicatorSize: TabBarIndicatorSize.tab,
          tabs: const [
            Tab(text: 'Hasil Skrining Warga'),
            Tab(text: 'Kegiatan & Event'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildSkriningTab(),
          _buildEventTab(),
        ],
      ),
    );
  }

  // --- TAB 1: SKRINING WARGA (REPORT B) ---
  Widget _buildSkriningTab() {
    final theme = Theme.of(context);
    final screenings = _filteredScreenings;

    return RefreshIndicator(
      onRefresh: _loadScreeningList,
      color: AppColors.primary,
      child: Column(
        children: [
          // Filter Chips
          Container(
            color: Colors.white,
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Row(
                    children: [
                      Icon(Icons.filter_list_outlined, size: 16, color: Colors.grey[600]),
                      const SizedBox(width: 6),
                      Text(
                        'Filter Tingkat Risiko',
                        style: TextStyle(fontSize: 12, color: Colors.grey[600], fontWeight: FontWeight.w500),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
                SizedBox(
                  height: 32,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: _riskFilters.length,
                    separatorBuilder: (_, __) => const SizedBox(width: 8),
                    itemBuilder: (_, i) {
                      final f = _riskFilters[i];
                      final selected = f == _filterRisk;
                      return FilterChip(
                        label: Text(f),
                        selected: selected,
                        onSelected: (_) => setState(() => _filterRisk = f),
                        backgroundColor: Colors.white,
                        selectedColor: const Color(0xFF003366),
                        showCheckmark: false,
                        labelStyle: TextStyle(
                            color: selected ? Colors.white : Colors.black87,
                            fontSize: 12,
                            fontWeight: FontWeight.bold),
                        side: BorderSide(
                          color: selected ? const Color(0xFF003366) : Colors.grey[200]!,
                        ),
                        padding: const EdgeInsets.symmetric(horizontal: 6),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1),

          Expanded(
            child: _loadingScreening
                ? const Center(child: CircularProgressIndicator(color: AppColors.primary))
                : screenings.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.assignment_ind_outlined, size: 48, color: Colors.grey[300]),
                            const SizedBox(height: 12),
                            const Text('Tidak ada data skrining', style: TextStyle(color: Colors.grey, fontWeight: FontWeight.bold)),
                          ],
                        ),
                      )
                    : ListView.separated(
                        physics: const AlwaysScrollableScrollPhysics(),
                        padding: const EdgeInsets.all(16),
                        itemCount: screenings.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 10),
                        itemBuilder: (_, i) => _buildSkriningCard(screenings[i]),
                      ),
          ),
        ],
      ),
    );
  }

  Widget _buildSkriningCard(HasilSkrining hasil) {
    Color riskColor;
    switch (hasil.levelRisiko.toLowerCase()) {
      case 'tinggi':
        riskColor = AppColors.error;
        break;
      case 'sedang':
        riskColor = AppColors.warning;
        break;
      default:
        riskColor = AppColors.success;
    }

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey[200]!),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.01), blurRadius: 6, offset: const Offset(0, 2))
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => _showSkriningDetails(hasil),
          borderRadius: BorderRadius.circular(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                decoration: BoxDecoration(
                  color: riskColor.withOpacity(0.08),
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
                ),
                child: Row(
                  children: [
                    Icon(
                      hasil.levelRisiko.toLowerCase() == 'tinggi' ? Icons.warning_amber_rounded : Icons.check_circle_outline,
                      color: riskColor,
                      size: 16,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'Risiko ${hasil.levelRisiko[0].toUpperCase()}${hasil.levelRisiko.substring(1)}',
                      style: TextStyle(color: riskColor, fontWeight: FontWeight.bold, fontSize: 12),
                    ),
                    const Spacer(),
                    Text(
                      'Skor: ${hasil.skorTotal}',
                      style: TextStyle(color: riskColor, fontWeight: FontWeight.bold, fontSize: 12),
                    )
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      hasil.wargaNama ?? 'NIK: ${hasil.wargaNik}',
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        const Icon(Icons.calendar_today_outlined, size: 12, color: Colors.grey),
                        const SizedBox(width: 4),
                        Text(
                          DateFormat('dd MMMM yyyy HH:mm').format(hasil.diperiksaPada),
                          style: const TextStyle(fontSize: 11, color: Colors.grey),
                        ),
                      ],
                    ),
                    if (hasil.klinikNama != null) ...[
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          const Icon(Icons.local_hospital_outlined, size: 12, color: Colors.grey),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Text(
                              'Rujukan: ${hasil.klinikNama}',
                              style: const TextStyle(fontSize: 11, color: Colors.grey),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ]
                  ],
                ),
              )
            ],
          ),
        ),
      ),
    );
  }

  void _showSkriningDetails(HasilSkrining hasil) {
    // Show a bottom sheet summarizing detail of checklist answers
    final lapis1 = hasil.jawabanGejala['lapis1'] as Map<String, dynamic>? ?? {};
    final lapis2 = hasil.jawabanGejala['lapis2'] as Map<String, dynamic>? ?? {};

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(child: Container(width: 40, height: 4, decoration: BoxDecoration(color: Colors.grey[300], borderRadius: BorderRadius.circular(2)))),
            const SizedBox(height: 16),
            Text('Detail Hasil Skrining', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: const Color(0xFF003366))),
            const Divider(),
            const SizedBox(height: 8),
            _detailRow('Nama Warga', hasil.wargaNama ?? 'Tidak Diketahui'),
            _detailRow('NIK Warga', hasil.wargaNik),
            _detailRow('Tingkat Risiko', 'Risiko ${hasil.levelRisiko[0].toUpperCase()}${hasil.levelRisiko.substring(1)} (${hasil.skorTotal} Poin)'),
            if (hasil.klinikNama != null) _detailRow('Klinik Rujukan', hasil.klinikNama!),
            if (hasil.catatanKader != null) _detailRow('Catatan Kader', hasil.catatanKader!),
            
            const SizedBox(height: 16),
            const Text('Gejala & Faktor Terdeteksi:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
            const SizedBox(height: 6),
            Wrap(
              spacing: 6,
              runSpacing: 4,
              children: [
                // Gejala Lapis 1
                if (lapis1['batuk'] == true) _symptomBadge('Batuk >= 2 minggu'),
                if (lapis1['demam'] == true) _symptomBadge('Demam > 2 minggu'),
                if (lapis1['keringat'] == true) _symptomBadge('Keringat malam'),
                if (lapis1['bb'] == true) _symptomBadge('Penurunan BB'),
                
                // Gejala Lapis 2
                if (lapis2['batuk_darah'] == true) _symptomBadge('Batuk darah'),
                if (lapis2['kontak'] == true) _symptomBadge('Kontak TBC aktif'),
                if (lapis2['komorbid'] == true) _symptomBadge('DM/HIV'),
                if (lapis2['merokok'] == true) _symptomBadge('Merokok'),
                if (lapis2['kumuh'] == true) _symptomBadge('Lingkungan kumuh'),
              ],
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () => Navigator.pop(context),
                style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF003366)),
                child: const Text('Tutup Detail'),
              ),
            ),
            const SizedBox(height: 10),
          ],
        ),
      ),
    );
  }

  Widget _symptomBadge(String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(color: Colors.red[50], borderRadius: BorderRadius.circular(6), border: Border.all(color: Colors.red[100]!)),
      child: Text(label, style: TextStyle(color: Colors.red[800], fontSize: 10, fontWeight: FontWeight.bold)),
    );
  }

  Widget _detailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(width: 110, child: Text(label, style: const TextStyle(fontSize: 12, color: Colors.grey))),
          const SizedBox(width: 8),
          Expanded(child: Text(value, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold))),
        ],
      ),
    );
  }

  // --- TAB 2: KEGIATAN & EVENT (REPORT A) ---
  Widget _buildEventTab() {
    return RefreshIndicator(
      onRefresh: _loadEventList,
      color: AppColors.primary,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Daftar Proposal Event Sosialisasi', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Color(0xFF003366))),
                ElevatedButton.icon(
                  onPressed: () {
                    // Navigate to Event Proposal inside InputLaporanScreen
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => Scaffold(
                          appBar: AppBar(title: const Text('Buat Proposal Event'), backgroundColor: const Color(0xFF003366), foregroundColor: Colors.white),
                          body: InputLaporanScreen(
                            onSubmit: () {
                              Navigator.pop(context);
                              _loadEventList();
                            },
                          ),
                        ),
                      ),
                    );
                  },
                  icon: const Icon(Icons.add, size: 14),
                  label: const Text('Event Baru', style: TextStyle(fontSize: 12)),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF003366),
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    minimumSize: const Size(0, 32),
                  ),
                )
              ],
            ),
          ),
          const Divider(height: 1),
          
          Expanded(
            child: _loadingEvents
                ? const Center(child: CircularProgressIndicator(color: AppColors.primary))
                : _eventList.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.event_note, size: 48, color: Colors.grey[300]),
                            const SizedBox(height: 12),
                            const Text('Belum ada proposal event', style: TextStyle(color: Colors.grey, fontWeight: FontWeight.bold)),
                          ],
                        ),
                      )
                    : ListView.separated(
                        physics: const AlwaysScrollableScrollPhysics(),
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                        itemCount: _eventList.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 10),
                        itemBuilder: (_, i) => _buildEventCard(_eventList[i]),
                      ),
          ),
        ],
      ),
    );
  }

  Widget _buildEventCard(Event event) {
    Color statusColor;
    IconData statusIcon;
    switch (event.status.toLowerCase()) {
      case 'disetujui':
        statusColor = AppColors.success;
        statusIcon = Icons.check_circle_outline;
        break;
      case 'selesai':
        statusColor = const Color(0xFF003366);
        statusIcon = Icons.task_alt;
        break;
      case 'batal':
      case 'ditolak':
        statusColor = AppColors.error;
        statusIcon = Icons.cancel_outlined;
        break;
      default: // menunggu
        statusColor = AppColors.warning;
        statusIcon = Icons.hourglass_empty;
    }

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey[200]!),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: statusColor.withOpacity(0.08),
              borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
            ),
            child: Row(
              children: [
                Icon(statusIcon, color: statusColor, size: 14),
                const SizedBox(width: 6),
                Text(
                  event.status.toUpperCase(),
                  style: TextStyle(color: statusColor, fontWeight: FontWeight.bold, fontSize: 10),
                ),
                const Spacer(),
                Text(
                  DateFormat('dd MMM yyyy').format(event.tanggalPelaksanaan),
                  style: const TextStyle(fontSize: 10, color: Colors.grey),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(event.judul, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                const SizedBox(height: 6),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(Icons.location_on_outlined, size: 12, color: Colors.grey),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        event.lokasiAlamat,
                        style: const TextStyle(fontSize: 11, color: Colors.grey),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
                
                // Show 'Isi Rekap Sosialisasi' button if event is approved (status = disetujui)
                if (event.status.toLowerCase() == 'disetujui') ...[
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: () => _fillRekapSosialisasi(event),
                      icon: const Icon(Icons.rate_review_outlined, size: 14),
                      label: const Text('Isi Rekap Sosialisasi (Report A)', style: TextStyle(fontSize: 11)),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        minimumSize: const Size(0, 32),
                      ),
                    ),
                  ),
                ]
              ],
            ),
          )
        ],
      ),
    );
  }

  void _fillRekapSosialisasi(Event event) {
    final jmlPesertaCtrl = TextEditingController();
    final catatanCtrl = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(
          'Rekap Sosialisasi: ${event.judul}',
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Color(0xFF003366)),
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Jumlah Peserta Lapangan *', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
              const SizedBox(height: 6),
              TextField(
                controller: jmlPesertaCtrl,
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                decoration: const InputDecoration(hintText: 'e.g. 50'),
              ),
              const SizedBox(height: 12),
              const Text('Catatan & Ringkasan Acara *', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
              const SizedBox(height: 6),
              TextField(
                controller: catatanCtrl,
                maxLines: 3,
                decoration: const InputDecoration(hintText: 'Jelaskan topik sosialisasi dan respons warga...'),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Batal')),
          ElevatedButton(
            onPressed: () async {
              if (jmlPesertaCtrl.text.trim().isEmpty || catatanCtrl.text.trim().isEmpty) return;
              Navigator.pop(context);
              setState(() => _loadingEvents = true);
              try {
                await ApiService().insertReportA(
                  eventId: event.id,
                  jumlahPeserta: int.parse(jmlPesertaCtrl.text.trim()),
                  catatan: catatanCtrl.text.trim(),
                );
                _loadEventList();
                if (!mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Rekap sosialisasi berhasil disimpan'), backgroundColor: AppColors.success),
                );
              } catch (e) {
                if (!mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(e.toString()), backgroundColor: AppColors.error),
                );
              }
              setState(() => _loadingEvents = false);
            },
            child: const Text('Kirim Rekap'),
          ),
        ],
      ),
    );
  }
}
