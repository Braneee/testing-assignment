// lib/screens/laporan_screen.dart
import 'package:flutter/material.dart';
import '../utils/app_theme.dart';
import '../models/laporan_model.dart';
import '../services/data_service.dart';
import 'input_laporan_screen.dart';

class LaporanScreen extends StatefulWidget {
  const LaporanScreen({super.key});

  @override
  State<LaporanScreen> createState() => LaporanScreenState();
}

class LaporanScreenState extends State<LaporanScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  String _filterStatus = 'Semua';

  final _statusFilters = ['Semua', 'Menunggu', 'Divalidasi', 'Ditolak'];

  /// Pindah ke sub-tab tertentu (0 = Daftar, 1 = Buat Laporan)
  void switchSubTab(int index) {
    if (_tabController.index != index) {
      _tabController.animateTo(index);
    }
  }

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  List<Laporan> get _filteredLaporan {
    final all = DataService().laporanList;
    if (_filterStatus == 'Semua') return all;
    return all.where((l) => l.statusLabel == _filterStatus).toList();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: const Text('Laporan Kegiatan'),
        bottom: TabBar(
          controller: _tabController,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white70,
          indicatorColor: Colors.white,
          tabs: const [
            Tab(text: 'Daftar Laporan'),
            Tab(text: 'Buat Laporan'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildDaftarTab(context),
          InputLaporanScreen(
            onSubmit: () {
              setState(() {});
              _tabController.animateTo(0);
            },
          ),
        ],
      ),
    );
  }

  Widget _buildDaftarTab(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final laporan = _filteredLaporan;

    return Column(
      children: [
        // Filter chips
        Container(
          color: theme.cardTheme.color,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 0),
                child: Row(
                  children: [
                    Icon(Icons.filter_list_outlined,
                        size: 16, color: theme.iconTheme.color?.withValues(alpha: 0.7)),
                    const SizedBox(width: 6),
                    Text('Filter Status',
                        style: TextStyle(
                            fontSize: 13, color: theme.textTheme.bodyMedium?.color?.withValues(alpha: 0.7))),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              SizedBox(
                height: 36,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: _statusFilters.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 8),
                  itemBuilder: (_, i) {
                    final f = _statusFilters[i];
                    final selected = f == _filterStatus;
                    return FilterChip(
                      label: Text(f),
                      selected: selected,
                      onSelected: (_) => setState(() => _filterStatus = f),
                      backgroundColor: theme.cardTheme.color,
                      selectedColor: AppColors.primary,
                      showCheckmark: false,
                      labelStyle: TextStyle(
                          color:
                              selected ? Colors.white : theme.textTheme.bodyLarge?.color,
                          fontSize: 13),
                      side: BorderSide(
                          color: selected ? AppColors.primary : (isDark ? AppColors.dividerDark : AppColors.dividerLight)),
                    );
                  },
                ),
              ),
              const SizedBox(height: 12),
            ],
          ),
        ),
        const Divider(height: 1),

        Expanded(
          child: laporan.isEmpty
              ? Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.assignment_outlined,
                          size: 52, color: theme.iconTheme.color?.withValues(alpha: 0.5)),
                      const SizedBox(height: 12),
                      Text('Belum ada laporan',
                          style: TextStyle(
                              color: theme.textTheme.bodyMedium?.color?.withValues(alpha: 0.7), fontSize: 15)),
                      const SizedBox(height: 4),
                      Text('Buat laporan kegiatan pertama Anda',
                          style: TextStyle(
                              color: theme.textTheme.bodyMedium?.color?.withValues(alpha: 0.7), fontSize: 13)),
                    ],
                  ),
                )
              : ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: laporan.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 10),
                  itemBuilder: (_, i) => _buildLaporanCard(context, laporan[i]),
                ),
        ),
      ],
    );
  }

  Widget _buildLaporanCard(BuildContext context, Laporan laporan) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    Color statusColor;
    IconData statusIcon;
    Color bgColor;

    switch (laporan.status) {
      case StatusLaporan.divalidasi:
        statusColor = AppColors.success;
        statusIcon = Icons.check_circle_outline;
        bgColor = AppColors.success.withValues(alpha: 0.08);
        break;
      case StatusLaporan.ditolak:
        statusColor = AppColors.error;
        statusIcon = Icons.cancel_outlined;
        bgColor = AppColors.error.withValues(alpha: 0.08);
        break;
      case StatusLaporan.pending:
        statusColor = AppColors.warning;
        statusIcon = Icons.hourglass_empty_outlined;
        bgColor = AppColors.warning.withValues(alpha: 0.08);
        break;
    }

    return Container(
      decoration: BoxDecoration(
        color: theme.cardTheme.color,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: isDark ? AppColors.dividerDark : AppColors.dividerLight),
        boxShadow: [
          BoxShadow(
            color: isDark ? Colors.transparent : Colors.black.withValues(alpha: 0.03),
            blurRadius: 6,
            offset: const Offset(0, 2),
          )
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header dengan status
          Container(
            padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
            decoration: BoxDecoration(
              color: bgColor,
              borderRadius:
                  const BorderRadius.vertical(top: Radius.circular(12)),
            ),
            child: Row(
              children: [
                Icon(statusIcon, color: statusColor, size: 18),
                const SizedBox(width: 8),
                Text(laporan.statusLabel,
                    style: TextStyle(
                        color: statusColor,
                        fontWeight: FontWeight.w600,
                        fontSize: 13)),
                const Spacer(),
                Text('ID: ${laporan.id}',
                    style: const TextStyle(
                        color: AppColors.textSecondary, fontSize: 11)),
              ],
            ),
          ),

          Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(laporan.judul,
                          style: TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 14,
                              color: theme.textTheme.titleMedium?.color)),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: AppColors.primary.withValues(alpha: 0.08),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(laporan.jenis,
                          style: const TextStyle(
                              color: AppColors.primary,
                              fontSize: 11,
                              fontWeight: FontWeight.w600)),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(laporan.deskripsi,
                    style: TextStyle(
                        fontSize: 13,
                        color: theme.textTheme.bodyMedium?.color?.withValues(alpha: 0.7),
                        height: 1.4),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Icon(Icons.calendar_today_outlined,
                        size: 13, color: theme.iconTheme.color?.withValues(alpha: 0.7)),
                    const SizedBox(width: 4),
                    Text(laporan.tanggal,
                        style: TextStyle(
                            fontSize: 12,
                            color: theme.textTheme.bodyMedium?.color?.withValues(alpha: 0.7))),
                    const SizedBox(width: 14),
                    Icon(Icons.location_on_outlined,
                        size: 13, color: theme.iconTheme.color?.withValues(alpha: 0.7)),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(laporan.lokasi,
                          style: TextStyle(
                              fontSize: 12,
                              color: theme.textTheme.bodyMedium?.color?.withValues(alpha: 0.7)),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
