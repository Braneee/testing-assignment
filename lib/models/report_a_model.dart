// lib/models/report_a_model.dart

class ReportA {
  final String id;
  final String eventId;
  final String kaderId;
  final int jumlahPeserta;
  final String? catatan;
  final List<String> fotoUrl;
  final DateTime dibuatPada;

  ReportA({
    required this.id,
    required this.eventId,
    required this.kaderId,
    required this.jumlahPeserta,
    this.catatan,
    required this.fotoUrl,
    required this.dibuatPada,
  });

  factory ReportA.fromJson(Map<String, dynamic> json) {
    return ReportA(
      id: json['id'] as String,
      eventId: json['event_id'] as String,
      kaderId: json['kader_id'] as String,
      jumlahPeserta: json['jumlah_peserta'] as int,
      catatan: json['catatan'] as String?,
      fotoUrl: List<String>.from(json['foto_url'] ?? []),
      dibuatPada: DateTime.parse(json['dibuat_pada'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'event_id': eventId,
      'kader_id': kaderId,
      'jumlah_peserta': jumlahPeserta,
      if (catatan != null) 'catatan': catatan,
      'foto_url': fotoUrl,
      'dibuat_pada': dibuatPada.toIso8601String(),
    };
  }
}
