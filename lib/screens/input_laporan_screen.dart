// lib/screens/input_laporan_screen.dart
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../utils/app_theme.dart';
import '../services/api_service.dart';

class InputLaporanScreen extends StatefulWidget {
  final VoidCallback? onSubmit;

  const InputLaporanScreen({super.key, this.onSubmit});

  @override
  State<InputLaporanScreen> createState() => _InputLaporanScreenState();
}

class _InputLaporanScreenState extends State<InputLaporanScreen> {
  final _formKey = GlobalKey<FormState>();
  final _judulCtrl = TextEditingController();
  final _lokasiCtrl = TextEditingController();
  DateTime? _tanggalPelaksanaan;
  bool _isSubmitting = false;

  void _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (_tanggalPelaksanaan == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Tanggal pelaksanaan wajib dipilih'), backgroundColor: AppColors.warning),
      );
      return;
    }

    setState(() => _isSubmitting = true);
    
    try {
      await ApiService().createEvent(
        _judulCtrl.text.trim(),
        _tanggalPelaksanaan!,
        _lokasiCtrl.text.trim(),
      );

      if (!mounted) return;
      setState(() => _isSubmitting = false);

      // Reset form
      _judulCtrl.clear();
      _lokasiCtrl.clear();
      setState(() {
        _tanggalPelaksanaan = null;
      });

      // Show success dialog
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
                decoration: const BoxDecoration(
                  color: AppColors.success,
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.check, color: Colors.white, size: 36),
              ),
              const SizedBox(height: 16),
              const Text('Proposal Terkirim!',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
              const SizedBox(height: 8),
              const Text(
                'Proposal event Anda telah diajukan ke Web Admin dan sedang menunggu persetujuan (Status: MENUNGGU).',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 12, color: Colors.grey, height: 1.5),
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.of(context).pop();
                    widget.onSubmit?.call();
                  },
                  style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF003366)),
                  child: const Text('Lihat Daftar Event'),
                ),
              ),
            ],
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      setState(() => _isSubmitting = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Terjadi kesalahan: ${e.toString()}'), backgroundColor: AppColors.error),
      );
    }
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
            // Header Info Card
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: const Color(0xFF003366).withOpacity(0.06),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: const Color(0xFF003366).withOpacity(0.15)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.info_outline, color: Color(0xFF003366), size: 18),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Ajukan proposal event sosialisasi baru. Setelah disetujui oleh admin, Anda dapat memulai sesi skrining pada event tersebut.',
                      style: TextStyle(
                          fontSize: 12,
                          color: const Color(0xFF003366).withOpacity(0.85),
                          height: 1.4),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Judul Event
            _fieldLabel('Judul Event Sosialisasi *'),
            const SizedBox(height: 6),
            TextFormField(
              controller: _judulCtrl,
              decoration: const InputDecoration(
                  hintText: 'Contoh: Sosialisasi TBC RW 04 Kelurahan Cilandak'),
              validator: (v) {
                if (v == null || v.isEmpty) return 'Judul event wajib diisi';
                if (v.length < 5) return 'Judul terlalu pendek';
                return null;
              },
            ),
            const SizedBox(height: 16),

            // Tanggal Pelaksanaan
            _fieldLabel('Tanggal Pelaksanaan *'),
            const SizedBox(height: 6),
            InkWell(
              onTap: () async {
                final date = await showDatePicker(
                  context: context,
                  initialDate: DateTime.now().add(const Duration(days: 1)),
                  firstDate: DateTime.now(),
                  lastDate: DateTime.now().add(const Duration(days: 90)),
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
                  setState(() => _tanggalPelaksanaan = date);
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
                      _tanggalPelaksanaan == null
                          ? 'Pilih tanggal pelaksanaan'
                          : DateFormat('dd MMMM yyyy').format(_tanggalPelaksanaan!),
                      style: TextStyle(
                        color: _tanggalPelaksanaan == null ? Colors.grey[600] : Colors.black,
                        fontSize: 14,
                      ),
                    ),
                    const Icon(Icons.calendar_today_outlined, size: 18, color: Colors.grey),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Lokasi
            _fieldLabel('Lokasi Alamat Rencana Kegiatan *'),
            const SizedBox(height: 6),
            TextFormField(
              controller: _lokasiCtrl,
              decoration: const InputDecoration(
                prefixIcon: Icon(Icons.location_on_outlined, color: Colors.grey),
                hintText: 'e.g. Balai Warga RW 04, Cilandak Barat',
              ),
              validator: (v) =>
                  v == null || v.isEmpty ? 'Lokasi alamat wajib diisi' : null,
            ),

            const SizedBox(height: 28),

            // Submit Button
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton.icon(
                onPressed: _isSubmitting ? null : _submit,
                icon: _isSubmitting
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                    : const Icon(Icons.send_outlined, size: 16),
                label: Text(_isSubmitting ? 'Mengirim...' : 'Ajukan Proposal'),
                style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF003366)),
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
        fontWeight: FontWeight.bold,
        fontSize: 12,
        color: AppColors.textPrimary,
      ),
    );
  }
}
