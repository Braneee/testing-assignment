// lib/screens/home_screen.dart
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../utils/app_theme.dart';
import '../services/api_service.dart';
import '../models/hasil_skrining_model.dart';
import 'screening_screen.dart';
import 'profil_screen.dart';

class HomeScreen extends StatefulWidget {
  final VoidCallback? onBuatLaporan;
  final VoidCallback? onDokumenKebijakan;
  final VoidCallback? onStatusLaporan;

  const HomeScreen({
    super.key,
    this.onBuatLaporan,
    this.onDokumenKebijakan,
    this.onStatusLaporan,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  bool _isLoading = false;
  List<HasilSkrining> _recentScreenings = [];
  int _totalScreened = 0;
  int _highRiskCount = 0;
  String _activeSesiAlamat = 'Tidak ada sesi aktif';

  @override
  void initState() {
    super.initState();
    _loadDashboardData();
  }

  Future<void> _loadDashboardData() async {
    if (mounted) setState(() => _isLoading = true);
    try {
      final api = ApiService();
      
      // Fetch screening results
      final list = await api.fetchHasilSkriningList();
      
      // Fetch sessions to check active one
      final sesiList = await api.fetchSesiList();
      final activeSesi = sesiList.where((s) => s.status == 'aktif');
      
      if (mounted) {
        setState(() {
          _recentScreenings = list;
          _totalScreened = list.length;
          _highRiskCount = list.where((h) => h.levelRisiko.toLowerCase() == 'tinggi').length;
          if (activeSesi.isNotEmpty) {
            _activeSesiAlamat = activeSesi.first.lokasiAlamat;
          } else {
            _activeSesiAlamat = 'Tidak ada sesi aktif';
          }
        });
      }
    } catch (_) {}
    if (mounted) setState(() => _isLoading = false);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    
    final kader = ApiService().currentKader;
    final kaderName = kader?.namaLengkap ?? 'Kader Lapangan';
    final initialLetter = kaderName.isNotEmpty ? kaderName[0].toUpperCase() : 'K';

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: RefreshIndicator(
        onRefresh: _loadDashboardData,
        color: AppColors.primary,
        child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            // SliverAppBar with Navy Brand Background
            SliverAppBar(
              expandedHeight: 150,
              floating: false,
              pinned: true,
              backgroundColor: const Color(0xFF003366),
              flexibleSpace: FlexibleSpaceBar(
                background: Container(
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [Color(0xFF002244), Color(0xFF003366)],
                    ),
                  ),
                  child: SafeArea(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              GestureDetector(
                                onTap: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(builder: (context) => const ProfilScreen()),
                                  ).then((_) => _loadDashboardData());
                                },
                                child: Container(
                                  width: 42,
                                  height: 42,
                                  decoration: BoxDecoration(
                                    color: Colors.white.withOpacity(0.15),
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(color: Colors.white30),
                                  ),
                                  child: Center(
                                    child: Text(
                                      initialLetter,
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.bold,
                                        fontSize: 18,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text(
                                      'Selamat Datang,',
                                      style: TextStyle(color: Colors.white70, fontSize: 11),
                                    ),
                                    Text(
                                      kaderName,
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold,
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ],
                                ),
                              ),
                              IconButton(
                                onPressed: _loadDashboardData,
                                icon: const Icon(Icons.refresh, color: Colors.white),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(Icons.sensors, size: 12, color: Colors.greenAccent),
                                const SizedBox(width: 6),
                                Flexible(
                                  child: Text(
                                    'Sesi: $_activeSesiAlamat',
                                    style: const TextStyle(color: Colors.white90, fontSize: 11),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ],
                            ),
                          )
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),

            SliverToBoxAdapter(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Real Statistics Cards Row
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 20, 16, 0),
                    child: Row(
                      children: [
                        _buildStatCard(
                          context,
                          'Total Skrining',
                          '$_totalScreened',
                          Icons.people_outline,
                          const Color(0xFF003366),
                        ),
                        const SizedBox(width: 12),
                        _buildStatCard(
                          context,
                          'Risiko Tinggi',
                          '$_highRiskCount',
                          Icons.warning_amber_outlined,
                          AppColors.error,
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 24),

                  // Quick actions
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Aksi Cepat',
                          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: Color(0xFF003366)),
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            _buildQuickAction(
                              context,
                              Icons.assignment_ind_outlined,
                              'Skrining\nWarga',
                              AppColors.primary,
                              () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(builder: (_) => const ScreeningScreen()),
                                ).then((_) => _loadDashboardData());
                              },
                            ),
                            const SizedBox(width: 10),
                            _buildQuickAction(
                              context,
                              Icons.add_circle_outline,
                              'Buat\nLaporan',
                              const Color(0xFF003366),
                              widget.onBuatLaporan,
                            ),
                            const SizedBox(width: 10),
                            _buildQuickAction(
                              context,
                              Icons.bar_chart_outlined,
                              'Status\nLaporan',
                              const Color(0xFF9C27B0),
                              widget.onStatusLaporan,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 24),

                  // Recent screening list
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Hasil Skrining Terbaru',
                          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: Color(0xFF003366)),
                        ),
                        TextButton(
                          onPressed: widget.onStatusLaporan,
                          child: const Text('Lihat Semua', style: TextStyle(color: AppColors.primary, fontSize: 12)),
                        ),
                      ],
                    ),
                  ),

                  _isLoading
                      ? const Center(
                          child: Padding(
                            padding: EdgeInsets.symmetric(vertical: 40),
                            child: CircularProgressIndicator(color: AppColors.primary),
                          ),
                        )
                      : _recentScreenings.isEmpty
                          ? _buildEmptyState(context)
                          : ListView.separated(
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
                              padding: const EdgeInsets.symmetric(horizontal: 16),
                              itemCount: _recentScreenings.take(3).length,
                              separatorBuilder: (_, __) => const SizedBox(height: 8),
                              itemBuilder: (_, i) => _buildHasilCard(context, _recentScreenings[i]),
                            ),

                  const SizedBox(height: 24),

                  // Info Section
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: const Text(
                      'Pencegahan & Info TBC',
                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: Color(0xFF003366)),
                    ),
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    height: 140,
                    child: ListView(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      children: [
                        _buildInfoCard(
                          context,
                          'Apa itu 2-Tier Screening?',
                          'Mekanisme skrining Lapis 1 (gejala klinis WHO) dan Lapis 2 (faktor risiko Kemenkes) untuk penemuan kasus secara dini.',
                          Icons.info_outline,
                          const Color(0xFF003366),
                        ),
                        _buildInfoCard(
                          context,
                          'Edukasi Protokol Rujukan',
                          'Pasien berisiko Tinggi (skor >= 8) wajib segera dirujuk ke faskes/klinik terdekat untuk uji TCM/BTA.',
                          Icons.local_hospital_outlined,
                          AppColors.primary,
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 40),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatCard(BuildContext context, String label, String value, IconData icon, Color color) {
    final theme = Theme.of(context);
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.grey[200]!),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.01),
              blurRadius: 10,
              offset: const Offset(0, 4),
            )
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: color.withOpacity(0.08),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: color, size: 20),
            ),
            const SizedBox(height: 12),
            Text(
              value,
              style: TextStyle(color: color, fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: TextStyle(color: theme.textTheme.bodyMedium?.color?.withOpacity(0.6), fontSize: 11),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildQuickAction(BuildContext context, IconData icon, String label, Color color, VoidCallback? onTap) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: Colors.grey[200]!),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.01),
                blurRadius: 8,
                offset: const Offset(0, 2),
              )
            ],
          ),
          child: Column(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: color.withOpacity(0.08),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: color, size: 22),
              ),
              const SizedBox(height: 8),
              Text(
                label,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, height: 1.3),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHasilCard(BuildContext context, HasilSkrining hasil) {
    final theme = Theme.of(context);
    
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
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey[200]!),
      ),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: riskColor.withOpacity(0.08),
              shape: BoxShape.circle,
            ),
            child: Icon(
              hasil.levelRisiko.toLowerCase() == 'tinggi'
                  ? Icons.warning_rounded
                  : Icons.check_circle_outline,
              color: riskColor,
              size: 20,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  hasil.wargaNama ?? 'NIK: ${hasil.wargaNik}',
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 3),
                Text(
                  'Skor: ${hasil.skorTotal} Poin  |  ${DateFormat('dd MMM yyyy').format(hasil.diperiksaPada)}',
                  style: TextStyle(fontSize: 11, color: theme.textTheme.bodyMedium?.color?.withOpacity(0.6)),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: riskColor.withOpacity(0.08),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              'Risiko ${hasil.levelRisiko[0].toUpperCase()}${hasil.levelRisiko.substring(1)}',
              style: TextStyle(color: riskColor, fontSize: 10, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return Center(
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 24),
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Icon(Icons.assignment_ind_outlined, size: 48, color: Colors.grey[300]),
            const SizedBox(height: 12),
            const Text('Belum ada data skrining', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Colors.grey)),
            const SizedBox(height: 4),
            const Text('Silakan tekan tombol Skrining Warga untuk memulai', style: TextStyle(fontSize: 11, color: Colors.grey)),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoCard(BuildContext context, String title, String desc, IconData icon, Color color) {
    return Container(
      width: 260,
      margin: const EdgeInsets.only(right: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey[200]!),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                const SizedBox(height: 4),
                Text(
                  desc,
                  style: const TextStyle(fontSize: 10, color: Colors.grey, height: 1.4),
                  maxLines: 4,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
