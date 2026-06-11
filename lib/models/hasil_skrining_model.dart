// lib/models/hasil_skrining_model.dart

class HasilSkrining {
  final String id;
  final String sesiId;
  final String wargaNik;
  final Map<String, dynamic> jawabanGejala; // stores all questionnaire checklist answers
  final int skorTotal;
  final String levelRisiko; // rendah, sedang, tinggi
  final String? klinikId;
  final String? catatanKader;
  final DateTime diperiksaPada;

  // UI helper fields (not stored as columns, but retrieved/linked in logic)
  final String? wargaNama;
  final String? klinikNama;

  HasilSkrining({
    required this.id,
    required this.sesiId,
    required this.wargaNik,
    required this.jawabanGejala,
    required this.skorTotal,
    required this.levelRisiko,
    this.klinikId,
    this.catatanKader,
    required this.diperiksaPada,
    this.wargaNama,
    this.klinikNama,
  });

  factory HasilSkrining.fromJson(Map<String, dynamic> json) {
    return HasilSkrining(
      id: json['id'] as String,
      sesiId: json['sesi_id'] as String,
      wargaNik: json['warga_nik'] as String,
      jawabanGejala: json['jawaban_gejala'] as Map<String, dynamic>,
      skorTotal: json['skor_total'] as int,
      levelRisiko: json['level_risiko'] as String,
      klinikId: json['klinik_id'] as String?,
      catatanKader: json['catatan_kader'] as String?,
      diperiksaPada: DateTime.parse(json['diperiksa_pada'] as String),
      // Handled by joins or mock mappings in service layer
      wargaNama: json['warga_nama'] as String?,
      klinikNama: json['klinik_nama'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'sesi_id': sesiId,
      'warga_nik': wargaNik,
      'jawaban_gejala': jawabanGejala,
      'skor_total': skorTotal,
      'level_risiko': levelRisiko,
      if (klinikId != null) 'klinik_id': klinikId,
      if (catatanKader != null) 'catatan_kader': catatanKader,
      'diperiksa_pada': diperiksaPada.toIso8601String(),
    };
  }
}
