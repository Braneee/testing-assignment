// lib/models/event_model.dart

class Event {
  final String id;
  final String kaderId;
  final String judul;
  final DateTime tanggalPelaksanaan;
  final String lokasiAlamat;
  final double? lokasiLat;
  final double? lokasiLng;
  final String status; // draft, menunggu, disetujui, selesai, batal
  final DateTime dibuatPada;

  Event({
    required this.id,
    required this.kaderId,
    required this.judul,
    required this.tanggalPelaksanaan,
    required this.lokasiAlamat,
    this.lokasiLat,
    this.lokasiLng,
    required this.status,
    required this.dibuatPada,
  });

  factory Event.fromJson(Map<String, dynamic> json) {
    return Event(
      id: json['id'] as String,
      kaderId: json['kader_id'] as String,
      judul: json['judul'] as String,
      tanggalPelaksanaan: DateTime.parse(json['tanggal_pelaksanaan'] as String),
      lokasiAlamat: json['lokasi_alamat'] as String,
      lokasiLat: json['lokasi_lat'] != null ? (json['lokasi_lat'] as num).toDouble() : null,
      lokasiLng: json['lokasi_lng'] != null ? (json['lokasi_lng'] as num).toDouble() : null,
      status: json['status'] as String,
      dibuatPada: DateTime.parse(json['dibuat_pada'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'kader_id': kaderId,
      'judul': judul,
      'tanggal_pelaksanaan': '${tanggalPelaksanaan.year.toString().padLeft(4, '0')}-${tanggalPelaksanaan.month.toString().padLeft(2, '0')}-${tanggalPelaksanaan.day.toString().padLeft(2, '0')}',
      'lokasi_alamat': lokasiAlamat,
      if (lokasiLat != null) 'lokasi_lat': lokasiLat,
      if (lokasiLng != null) 'lokasi_lng': lokasiLng,
      'status': status,
      'dibuat_pada': dibuatPada.toIso8601String(),
    };
  }
}
