// lib/models/sesi_pemeriksaan_model.dart

class SesiPemeriksaan {
  final String id;
  final String kaderId;
  final String? eventId;
  final DateTime tanggalSesi;
  final String lokasiAlamat;
  final int totalDiperiksa;
  final String status; // aktif, selesai
  final DateTime dibuatPada;

  SesiPemeriksaan({
    required this.id,
    required this.kaderId,
    this.eventId,
    required this.tanggalSesi,
    required this.lokasiAlamat,
    required this.totalDiperiksa,
    required this.status,
    required this.dibuatPada,
  });

  factory SesiPemeriksaan.fromJson(Map<String, dynamic> json) {
    return SesiPemeriksaan(
      id: json['id'] as String,
      kaderId: json['kader_id'] as String,
      eventId: json['event_id'] as String?,
      tanggalSesi: DateTime.parse(json['tanggal_sesi'] as String),
      lokasiAlamat: json['lokasi_alamat'] as String,
      totalDiperiksa: json['total_diperiksa'] as int,
      status: json['status'] as String,
      dibuatPada: DateTime.parse(json['dibuat_pada'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'kader_id': kaderId,
      if (eventId != null) 'event_id': eventId,
      'tanggal_sesi': '${tanggalSesi.year.toString().padLeft(4, '0')}-${tanggalSesi.month.toString().padLeft(2, '0')}-${tanggalSesi.day.toString().padLeft(2, '0')}',
      'lokasi_alamat': lokasiAlamat,
      'total_diperiksa': totalDiperiksa,
      'status': status,
      'dibuat_pada': dibuatPada.toIso8601String(),
    };
  }
}
