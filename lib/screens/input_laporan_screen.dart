// lib/screens/input_laporan_screen.dart
import 'dart:math';
import 'package:flutter/material.dart';
import '../utils/app_theme.dart';
import '../models/laporan_model.dart';
import '../services/data_service.dart';

class InputLaporanScreen extends StatefulWidget {
  final VoidCallback? onSubmit;

  const InputLaporanScreen({super.key, this.onSubmit});

  @override
  State<InputLaporanScreen> createState() => _InputLaporanScreenState();
}

class _InputLaporanScreenState extends State<InputLaporanScreen> {
  final _formKey = GlobalKey<FormState>();
  final _judulCtrl = TextEditingController();
  final _deskCtrl = TextEditingController();
  final _lokasiCtrl = TextEditingController();

  String? _selectedJenis;
  bool _hasPhoto = false;
  bool _isSubmitting = false;

  final _jenisList = [
    'Penyuluhan',
    'Distribusi',
    'Kunjungan',
    'Pelatihan',
    'Skrining',
    'Lainnya',
  ];

  void _pickPhoto() {
    setState(() => _hasPhoto = true);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Foto berhasil ditambahkan'),
        backgroundColor: AppColors.success,
        duration: Duration(seconds: 2),
      ),
    );
  }

  void _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isSubmitting = true);
    await Future.delayed(const Duration(seconds: 1));

    final now = DateTime.now();
    final laporan = Laporan(
      id: 'L${100 + Random().nextInt(900)}',
      judul: _judulCtrl.text,
      deskripsi: _deskCtrl.text,
      tanggal:
          '${now.day} ${_bulanName(now.month)} ${now.year}',
      lokasi: _lokasiCtrl.text,
      status: StatusLaporan.pending,
      jenis: _selectedJenis ?? 'Lainnya',
    );

    DataService().tambahLaporan(laporan);

    if (!mounted) return;
    setState(() => _isSubmitting = false);

    // Reset form
    _judulCtrl.clear();
    _deskCtrl.clear();
    _lokasiCtrl.clear();
    setState(() {
      _selectedJenis = null;
      _hasPhoto = false;
    });

    // Show success
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        contentPadding: const EdgeInsets.all(24),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(
                color: AppColors.success.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.check_circle_outline,
                  color: AppColors.success, size: 36),
            ),
            const SizedBox(height: 16),
            const Text('Laporan Terkirim!',
                style: TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 18,
                    color: AppColors.textPrimary)),
            const SizedBox(height: 8),
            const Text(
              'Laporan Anda telah berhasil dikirim dan sedang dalam proses validasi.',
              textAlign: TextAlign.center,
              style: TextStyle(
                  fontSize: 13,
                  color: AppColors.textSecondary,
                  height: 1.5),
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.of(context).pop();
                  widget.onSubmit?.call();
                },
                child: const Text('Lihat Laporan Saya'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _bulanName(int m) {
    const names = [
      '', 'Januari', 'Februari', 'Maret', 'April', 'Mei', 'Juni',
      'Juli', 'Agustus', 'September', 'Oktober', 'November', 'Desember'
    ];
    return names[m];
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.06),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                    color: AppColors.primary.withValues(alpha: 0.15)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.info_outline,
                      color: AppColors.primary, size: 18),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Isi formulir laporan kegiatan yang telah Anda lakukan di lapangan.',
                      style: TextStyle(
                          fontSize: 12,
                          color: AppColors.primary.withValues(alpha: 0.8),
                          height: 1.4),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Jenis kegiatan
            _fieldLabel('Jenis Kegiatan *'),
            const SizedBox(height: 8),
            DropdownButtonFormField<String>(
              value: _selectedJenis,
              decoration: const InputDecoration(
                  hintText: 'Pilih jenis kegiatan'),
              items: _jenisList
                  .map((j) => DropdownMenuItem(value: j, child: Text(j)))
                  .toList(),
              onChanged: (v) => setState(() => _selectedJenis = v),
              validator: (v) =>
                  v == null ? 'Jenis kegiatan wajib dipilih' : null,
            ),
            const SizedBox(height: 16),

            // Judul
            _fieldLabel('Judul Laporan *'),
            const SizedBox(height: 8),
            TextFormField(
              controller: _judulCtrl,
              decoration: const InputDecoration(
                  hintText: 'Contoh: Penyuluhan TBC di RW 05 Kebayoran'),
              validator: (v) {
                if (v == null || v.isEmpty) return 'Judul wajib diisi';
                if (v.length < 5) return 'Judul terlalu pendek';
                return null;
              },
            ),
            const SizedBox(height: 16),

            // Lokasi
            _fieldLabel('Lokasi Kegiatan *'),
            const SizedBox(height: 8),
            TextFormField(
              controller: _lokasiCtrl,
              decoration: const InputDecoration(
                prefixIcon: Icon(Icons.location_on_outlined,
                    color: AppColors.textSecondary),
                hintText: 'Kelurahan, Kecamatan, Kota',
              ),
              validator: (v) =>
                  v == null || v.isEmpty ? 'Lokasi wajib diisi' : null,
            ),
            const SizedBox(height: 16),

            // Deskripsi
            _fieldLabel('Deskripsi Kegiatan *'),
            const SizedBox(height: 8),
            TextFormField(
              controller: _deskCtrl,
              maxLines: 4,
              decoration: const InputDecoration(
                hintText:
                    'Jelaskan kegiatan yang dilakukan, jumlah peserta, dan hasil yang dicapai...',
                alignLabelWithHint: true,
              ),
              validator: (v) {
                if (v == null || v.isEmpty) return 'Deskripsi wajib diisi';
                if (v.length < 20) return 'Deskripsi minimal 20 karakter';
                return null;
              },
            ),
            const SizedBox(height: 16),

            // Foto upload
            _fieldLabel('Foto Dokumentasi'),
            const SizedBox(height: 8),
            InkWell(
              onTap: _pickPhoto,
              borderRadius: BorderRadius.circular(10),
              child: Container(
                height: 120,
                decoration: BoxDecoration(
                  color: _hasPhoto
                      ? AppColors.success.withValues(alpha: 0.06)
                      : AppColors.primary.withValues(alpha: 0.05),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: _hasPhoto ? AppColors.success : AppColors.divider,
                    style: BorderStyle.solid,
                  ),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      _hasPhoto
                          ? Icons.check_circle_outline
                          : Icons.add_photo_alternate_outlined,
                      size: 36,
                      color: _hasPhoto
                          ? AppColors.success
                          : AppColors.textSecondary,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      _hasPhoto
                          ? '1 foto ditambahkan'
                          : 'Ketuk untuk upload foto',
                      style: TextStyle(
                        color: _hasPhoto
                            ? AppColors.success
                            : AppColors.textSecondary,
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    if (!_hasPhoto)
                      const Text(
                        'Format: JPG, PNG (maks. 5MB)',
                        style: TextStyle(
                            fontSize: 11,
                            color: AppColors.textSecondary),
                      ),
                  ],
                ),
              ),
            ),
            if (_hasPhoto)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: TextButton.icon(
                  onPressed: () => setState(() => _hasPhoto = false),
                  icon: const Icon(Icons.delete_outline,
                      size: 16, color: AppColors.error),
                  label: const Text('Hapus foto',
                      style:
                          TextStyle(color: AppColors.error, fontSize: 13)),
                  style: TextButton.styleFrom(
                      padding: EdgeInsets.zero,
                      minimumSize: Size.zero,
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap),
                ),
              ),

            const SizedBox(height: 28),

            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton.icon(
                onPressed: _isSubmitting ? null : _submit,
                icon: _isSubmitting
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                            strokeWidth: 2, color: Colors.white))
                    : const Icon(Icons.send_outlined),
                label: Text(_isSubmitting ? 'Mengirim...' : 'Kirim Laporan'),
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _fieldLabel(String label) {
    return Text(
      label,
      style: const TextStyle(
        fontWeight: FontWeight.w600,
        fontSize: 13,
        color: AppColors.textPrimary,
      ),
    );
  }
}
