// lib/screens/klinik_terdekat_screen.dart
import 'dart:math';
import 'package:flutter/material.dart';
import '../utils/app_theme.dart';
import '../models/klinik_model.dart';
import '../services/data_service.dart';

class KlinikTerdekatScreen extends StatefulWidget {
  const KlinikTerdekatScreen({super.key});

  @override
  State<KlinikTerdekatScreen> createState() => _KlinikTerdekatScreenState();
}

class _KlinikTerdekatScreenState extends State<KlinikTerdekatScreen> {
  List<Klinik> _klinikList = [];
  bool _isLocating = false;
  bool _hasLocation = false;
  double? _userLat;
  double? _userLng;
  String _searchQuery = '';
  String _selectedTipe = 'Semua';
  final _searchCtrl = TextEditingController();

  final _tipeList = ['Semua', 'Puskesmas', 'RS Umum', 'Klinik'];

  @override
  void initState() {
    super.initState();
    _klinikList = DataService().klinikList;
  }

  void _getLocation() async {
    setState(() => _isLocating = true);
    // Simulate GPS (mock: Jakarta center)
    await Future.delayed(const Duration(seconds: 2));
    setState(() {
      _isLocating = false;
      _hasLocation = true;
      _userLat = -6.2088;
      _userLng = 106.8456;
      // Calculate distance
      for (var k in _klinikList) {
        k.jarakKm = _calcDistance(_userLat!, _userLng!, k.lat, k.lng);
      }
      _klinikList.sort((a, b) => (a.jarakKm ?? 999).compareTo(b.jarakKm ?? 999));
    });
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Lokasi berhasil ditemukan'),
        backgroundColor: AppColors.success,
        duration: Duration(seconds: 2),
      ),
    );
  }

  double _calcDistance(double lat1, double lng1, double lat2, double lng2) {
    const R = 6371.0;
    final dLat = _toRad(lat2 - lat1);
    final dLng = _toRad(lng2 - lng1);
    final a = sin(dLat / 2) * sin(dLat / 2) +
        cos(_toRad(lat1)) * cos(_toRad(lat2)) * sin(dLng / 2) * sin(dLng / 2);
    final c = 2 * atan2(sqrt(a), sqrt(1 - a));
    return double.parse((R * c).toStringAsFixed(1));
  }

  double _toRad(double deg) => deg * (pi / 180);

  List<Klinik> get _filteredList {
    return _klinikList.where((k) {
      final matchSearch = _searchQuery.isEmpty ||
          k.nama.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          k.kota.toLowerCase().contains(_searchQuery.toLowerCase());
      final matchTipe = _selectedTipe == 'Semua' || k.tipe == _selectedTipe;
      return matchSearch && matchTipe;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Klinik Terdekat'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: TextButton.icon(
              onPressed: _isLocating ? null : _getLocation,
              icon: _isLocating
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(
                          strokeWidth: 2, color: Colors.white))
                  : const Icon(Icons.my_location, color: Colors.white, size: 18),
              label: Text(
                _isLocating ? 'Mencari...' : 'Lokasi Saya',
                style: const TextStyle(color: Colors.white, fontSize: 13),
              ),
            ),
          )
        ],
      ),
      body: Column(
        children: [
          // Info banner jika belum ada lokasi
          if (!_hasLocation)
            Container(
              width: double.infinity,
              margin: const EdgeInsets.all(16),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: AppColors.primary.withValues(alpha: 0.2)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.location_searching,
                      color: AppColors.primary, size: 20),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Temukan klinik terdekat dari lokasi Anda',
                            style: TextStyle(
                                fontWeight: FontWeight.w600,
                                fontSize: 13,
                                color: AppColors.textPrimary)),
                        const SizedBox(height: 2),
                        Text('Aktifkan GPS untuk mengurutkan berdasarkan jarak',
                            style: TextStyle(
                                fontSize: 12, color: AppColors.textSecondary)),
                      ],
                    ),
                  ),
                  ElevatedButton(
                    onPressed: _isLocating ? null : _getLocation,
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 8),
                      textStyle: const TextStyle(fontSize: 12),
                      minimumSize: const Size(0, 32),
                    ),
                    child:
                        const Text('Aktifkan', style: TextStyle(fontSize: 12)),
                  ),
                ],
              ),
            ),

          // Search bar
          Padding(
            padding: EdgeInsets.fromLTRB(
                16, _hasLocation ? 16 : 0, 16, 10),
            child: TextField(
              controller: _searchCtrl,
              onChanged: (v) => setState(() => _searchQuery = v),
              decoration: InputDecoration(
                hintText: 'Cari nama klinik atau kota...',
                prefixIcon:
                    const Icon(Icons.search, color: AppColors.textSecondary),
                suffixIcon: _searchQuery.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear,
                            color: AppColors.textSecondary),
                        onPressed: () {
                          _searchCtrl.clear();
                          setState(() => _searchQuery = '');
                        },
                      )
                    : null,
              ),
            ),
          ),

          // Filter chips
          SizedBox(
            height: 36,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: _tipeList.length,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (_, i) {
                final t = _tipeList[i];
                final selected = t == _selectedTipe;
                return FilterChip(
                  label: Text(t,
                      style: TextStyle(
                          color: selected ? Colors.white : AppColors.textPrimary,
                          fontSize: 13,
                          fontWeight: FontWeight.w500)),
                  selected: selected,
                  onSelected: (_) => setState(() => _selectedTipe = t),
                  backgroundColor: Colors.white,
                  selectedColor: AppColors.primary,
                  showCheckmark: false,
                  side: BorderSide(
                      color: selected ? AppColors.primary : AppColors.divider),
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                );
              },
            ),
          ),

          const SizedBox(height: 12),

          // Count
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                Text(
                  '${_filteredList.length} klinik ditemukan',
                  style: const TextStyle(
                      fontSize: 13, color: AppColors.textSecondary),
                ),
                if (_hasLocation) ...[
                  const SizedBox(width: 6),
                  const Icon(Icons.sort, size: 14, color: AppColors.textSecondary),
                  const Text(' Diurutkan by jarak',
                      style: TextStyle(
                          fontSize: 12, color: AppColors.textSecondary)),
                ]
              ],
            ),
          ),
          const SizedBox(height: 8),

          // List
          Expanded(
            child: _filteredList.isEmpty
                ? const Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.location_off_outlined,
                            size: 48, color: AppColors.textSecondary),
                        SizedBox(height: 12),
                        Text('Klinik tidak ditemukan',
                            style: TextStyle(color: AppColors.textSecondary)),
                      ],
                    ),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
                    itemCount: _filteredList.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 10),
                    itemBuilder: (_, i) => _buildKlinikCard(_filteredList[i]),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildKlinikCard(Klinik klinik) {
    Color tipeColor;
    IconData tipeIcon;
    switch (klinik.tipe) {
      case 'Puskesmas':
        tipeColor = AppColors.success;
        tipeIcon = Icons.medical_services_outlined;
        break;
      case 'RS Umum':
        tipeColor = AppColors.primary;
        tipeIcon = Icons.local_hospital_outlined;
        break;
      default:
        tipeColor = AppColors.warning;
        tipeIcon = Icons.healing_outlined;
    }

    return InkWell(
      onTap: () => _showKlinikDetail(klinik),
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.divider),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.03),
              blurRadius: 6,
              offset: const Offset(0, 2),
            )
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: tipeColor.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(tipeIcon, color: tipeColor, size: 22),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(klinik.nama,
                          style: const TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 14,
                              color: AppColors.textPrimary)),
                      const SizedBox(height: 2),
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: tipeColor.withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Text(klinik.tipe,
                                style: TextStyle(
                                    color: tipeColor,
                                    fontSize: 10,
                                    fontWeight: FontWeight.w600)),
                          ),
                          const SizedBox(width: 6),
                          Text(klinik.kota,
                              style: const TextStyle(
                                  fontSize: 12,
                                  color: AppColors.textSecondary)),
                        ],
                      ),
                    ],
                  ),
                ),
                if (klinik.jarakKm != null)
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: AppColors.primary.withValues(alpha: 0.08),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text('${klinik.jarakKm} km',
                        style: const TextStyle(
                            color: AppColors.primary,
                            fontWeight: FontWeight.w700,
                            fontSize: 12)),
                  ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                const Icon(Icons.location_on_outlined,
                    size: 14, color: AppColors.textSecondary),
                const SizedBox(width: 4),
                Expanded(
                  child: Text(klinik.alamat,
                      style: const TextStyle(
                          fontSize: 12, color: AppColors.textSecondary),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Row(
              children: [
                const Icon(Icons.access_time_outlined,
                    size: 14, color: AppColors.textSecondary),
                const SizedBox(width: 4),
                Text('${klinik.hariBuka}, ${klinik.jamBuka}–${klinik.jamTutup}',
                    style: const TextStyle(
                        fontSize: 12, color: AppColors.textSecondary)),
              ],
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 6,
              runSpacing: 4,
              children: klinik.layanan
                  .map((l) => Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: AppColors.primary.withValues(alpha: 0.05),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(l,
                            style: const TextStyle(
                                fontSize: 11,
                                color: AppColors.textSecondary)),
                      ))
                  .toList(), 
            ),
          ],
        ),
      ),
    );
  }

  void _showKlinikDetail(Klinik klinik) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.divider,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text(klinik.nama,
                style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary)),
            const SizedBox(height: 4),
            Text(klinik.tipe,
                style: const TextStyle(
                    color: AppColors.primary,
                    fontWeight: FontWeight.w600)),
            const Divider(height: 24),
            _detailRow(Icons.location_on_outlined, klinik.alamat),
            const SizedBox(height: 10),
            _detailRow(Icons.phone_outlined, klinik.telepon),
            const SizedBox(height: 10),
            _detailRow(Icons.access_time_outlined,
                '${klinik.hariBuka}, ${klinik.jamBuka}–${klinik.jamTutup}'),
            const SizedBox(height: 16),
            const Text('Layanan Tersedia',
                style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: klinik.layanan
                  .map((l) => Chip(
                        label: Text(l,
                            style: const TextStyle(fontSize: 12)),
                        backgroundColor:
                            AppColors.primary.withValues(alpha: 0.08),
                        labelStyle:
                            const TextStyle(color: AppColors.primary),
                        side: BorderSide.none,
                        padding: EdgeInsets.zero,
                      ))
                  .toList(),
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () {},
                    icon: const Icon(Icons.phone),
                    label: const Text('Telepon'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.primary,
                      side: const BorderSide(color: AppColors.primary),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () {},
                    icon: const Icon(Icons.directions),
                    label: const Text('Rute'),
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: MediaQuery.of(context).viewInsets.bottom + 8),
          ],
        ),
      ),
    );
  }

  Widget _detailRow(IconData icon, String text) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 16, color: AppColors.textSecondary),
        const SizedBox(width: 8),
        Expanded(
          child: Text(text,
              style: const TextStyle(
                  fontSize: 13, color: AppColors.textSecondary)),
        ),
      ],
    );
  }
}
