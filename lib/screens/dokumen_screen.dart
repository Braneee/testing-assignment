// lib/screens/dokumen_screen.dart
import 'package:flutter/material.dart';
import '../utils/app_theme.dart';
import '../models/laporan_model.dart';
import '../services/data_service.dart';

class DokumenScreen extends StatefulWidget {
  const DokumenScreen({super.key});

  @override
  State<DokumenScreen> createState() => _DokumenScreenState();
}

class _DokumenScreenState extends State<DokumenScreen> {
  String _searchQuery = '';
  String _selectedKategori = 'Semua';
  final _searchCtrl = TextEditingController();

  final _kategoris = ['Semua', 'Laporan Tahunan', 'Laporan Kegiatan'];

  List<Dokumen> get _filteredDocs {
    final docs = DataService().dokumenList;
    return docs.where((d) {
      final matchSearch = _searchQuery.isEmpty ||
          d.nama.toLowerCase().contains(_searchQuery.toLowerCase());
      final matchKat = _selectedKategori == 'Semua' ||
          (d.kategori ?? '') == _selectedKategori;
      return matchSearch && matchKat;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final docs = _filteredDocs;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: const Text('Dokumen Kebijakan'),
      ),
      body: Column(
        children: [
          // Search
          Container(
            color: theme.cardTheme.color,
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 0),
            child: Column(
              children: [
                TextField(
                  controller: _searchCtrl,
                  onChanged: (v) => setState(() => _searchQuery = v),
                  style: TextStyle(color: theme.textTheme.bodyLarge?.color),
                  decoration: InputDecoration(
                    hintText: 'Cari dokumen...',
                    prefixIcon: Icon(Icons.search,
                        color: theme.iconTheme.color?.withValues(alpha: 0.7)),
                    suffixIcon: _searchQuery.isNotEmpty
                        ? IconButton(
                            icon: Icon(Icons.clear,
                                color: theme.iconTheme.color?.withValues(alpha: 0.7)),
                            onPressed: () {
                              _searchCtrl.clear();
                              setState(() => _searchQuery = '');
                            })
                        : null,
                    contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 10),
                  ),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  height: 34,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: _kategoris.length,
                    separatorBuilder: (_, __) => const SizedBox(width: 8),
                    itemBuilder: (_, i) {
                      final k = _kategoris[i];
                      final selected = k == _selectedKategori;
                      return FilterChip(
                        label: Text(k),
                        selected: selected,
                        onSelected: (_) =>
                            setState(() => _selectedKategori = k),
                        backgroundColor: theme.cardTheme.color,
                        selectedColor: AppColors.primary,
                        showCheckmark: false,
                        labelStyle: TextStyle(
                            color: selected
                                ? Colors.white
                                : theme.textTheme.bodyLarge?.color,
                            fontSize: 12),
                        side: BorderSide(
                            color: selected
                                ? AppColors.primary
                                : (isDark ? AppColors.dividerDark : AppColors.dividerLight)),
                        padding: const EdgeInsets.symmetric(horizontal: 2),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 12),
              ],
            ),
          ),
          const Divider(height: 1),

          // Stats bar
          Container(
            color: theme.cardTheme.color,
            padding:
                const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            child: Row(
              children: [
                Icon(Icons.folder_outlined,
                    size: 16, color: theme.iconTheme.color?.withValues(alpha: 0.7)),
                const SizedBox(width: 6),
                Text('${docs.length} dokumen tersedia',
                    style: TextStyle(
                        fontSize: 13,
                        color: theme.textTheme.bodyMedium?.color?.withValues(alpha: 0.7))),
              ],
            ),
          ),
          const Divider(height: 1),

          // List
          Expanded(
            child: docs.isEmpty
                ? Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.folder_open_outlined,
                            size: 52, color: theme.iconTheme.color?.withValues(alpha: 0.5)),
                        const SizedBox(height: 12),
                        Text('Dokumen tidak ditemukan',
                            style: TextStyle(
                                color: theme.textTheme.bodyMedium?.color?.withValues(alpha: 0.7))),
                      ],
                    ),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.all(16),
                    itemCount: docs.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 10),
                    itemBuilder: (_, i) => _buildDokumenCard(context, docs[i]),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildDokumenCard(BuildContext context, Dokumen doc) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    IconData docIcon;
    Color docColor;

    if (doc.nama.contains('Laporan')) {
      docIcon = Icons.description_outlined;
      docColor = AppColors.primary;
    } else {
      docIcon = Icons.picture_as_pdf_outlined;
      docColor = AppColors.error;
    }

    return Container(
      decoration: BoxDecoration(
        color: theme.cardTheme.color,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: isDark ? AppColors.dividerDark : AppColors.dividerLight),
        boxShadow: [
          BoxShadow(
            color: isDark ? Colors.transparent : Colors.black.withValues(alpha: 0.03),
            blurRadius: 4,
            offset: const Offset(0, 2),
          )
        ],
      ),
      child: ListTile(
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        leading: Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: docColor.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(docIcon, color: docColor, size: 22),
        ),
        title: Text(
          doc.nama,
          style: TextStyle(
              fontWeight: FontWeight.w600,
              fontSize: 13,
              color: theme.textTheme.titleMedium?.color),
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 4),
          child: Row(
            children: [
              if (doc.kategori != null) ...[
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(doc.kategori!,
                      style: const TextStyle(
                          fontSize: 10,
                          color: AppColors.primary,
                          fontWeight: FontWeight.w500)),
                ),
                const SizedBox(width: 6),
              ],
              Text(doc.tanggal,
                  style: TextStyle(
                      fontSize: 11, color: theme.textTheme.bodyMedium?.color?.withValues(alpha: 0.7))),
            ],
          ),
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              icon: const Icon(Icons.remove_red_eye_outlined,
                  size: 20, color: AppColors.primary),
              onPressed: () => _showPreviewDialog(doc),
              tooltip: 'Lihat',
            ),
            IconButton(
              icon: const Icon(Icons.download_outlined,
                  size: 20, color: AppColors.success),
              onPressed: () => _downloadDoc(doc),
              tooltip: 'Unduh',
            ),
          ],
        ),
      ),
    );
  }

  void _showPreviewDialog(Dokumen doc) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Row(
          children: [
            const Icon(Icons.description_outlined,
                color: AppColors.primary, size: 22),
            const SizedBox(width: 8),
            Expanded(
              child: Text(doc.nama,
                  style: const TextStyle(fontSize: 15),
                  maxLines: 2),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Divider(),
            _infoRow(context, 'Kategori', doc.kategori ?? '-'),
            const SizedBox(height: 8),
            _infoRow(context, 'Tanggal', doc.tanggal),
            const SizedBox(height: 8),
            _infoRow(context, 'Format', 'PDF'),
            const Divider(),
            Text(
              'Dokumen ini dapat dibuka dan diunduh untuk keperluan informasi.',
              style: TextStyle(
                  fontSize: 12,
                  color: Theme.of(context).textTheme.bodyMedium?.color?.withValues(alpha: 0.7),
                  height: 1.4),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Tutup'),
          ),
          ElevatedButton.icon(
            onPressed: () {
              Navigator.pop(context);
              _downloadDoc(doc);
            },
            icon: const Icon(Icons.download_outlined, size: 16),
            label: const Text('Unduh'),
            style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(
                    horizontal: 16, vertical: 8),
                textStyle: const TextStyle(fontSize: 13)),
          ),
        ],
      ),
    );
  }

  Widget _infoRow(BuildContext context, String label, String value) {
    final theme = Theme.of(context);
    
    return Row(
      children: [
        SizedBox(
          width: 70,
          child: Text(label,
              style: TextStyle(
                  fontSize: 12, color: theme.textTheme.bodyMedium?.color?.withValues(alpha: 0.7))),
        ),
        Text(': ',
            style: TextStyle(color: theme.textTheme.bodyMedium?.color?.withValues(alpha: 0.7))),
        Expanded(
          child: Text(value,
              style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: theme.textTheme.titleMedium?.color)),
        ),
      ],
    );
  }

  void _downloadDoc(Dokumen doc) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Mengunduh "${doc.nama}"...'),
        backgroundColor: AppColors.primary,
        duration: const Duration(seconds: 2),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
    );
  }
}
