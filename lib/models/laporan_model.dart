// lib/models/laporan_model.dart

enum StatusLaporan { pending, divalidasi, ditolak }

class Laporan {
  final String id;
  final String judul;
  final String deskripsi;
  final String tanggal;
  final String lokasi;
  final StatusLaporan status;
  final String? fotoUrl;
  final String jenis;

  Laporan({
    required this.id,
    required this.judul,
    required this.deskripsi,
    required this.tanggal,
    required this.lokasi,
    required this.status,
    this.fotoUrl,
    required this.jenis,
  });

  String get statusLabel {
    switch (status) {
      case StatusLaporan.pending:
        return 'Menunggu';
      case StatusLaporan.divalidasi:
        return 'Divalidasi';
      case StatusLaporan.ditolak:
        return 'Ditolak';
    }
  }
}

// lib/models/dokumen_model.dart
class Dokumen {
  final String nama;
  final String tanggal;
  final String link;
  final String? kategori;

  Dokumen({
    required this.nama,
    required this.tanggal,
    required this.link,
    this.kategori,
  });
}

class BeritaItem {
  final String img;
  final String category;
  final String title;
  final String excerpt;

  BeritaItem({
    required this.img,
    required this.category,
    required this.title,
    required this.excerpt,
  });
}
