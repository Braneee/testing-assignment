// lib/models/kader_model.dart

class Kader {
  final String id;
  final String nik;
  final String namaLengkap;
  final String email;
  final String noTelepon;
  final String provinsi;
  final String kota;
  final String kecamatan;
  final String status; // pending, aktif, suspend, ditolak
  final DateTime tanggalDaftar;
  final String? authUserId;

  Kader({
    required this.id,
    required this.nik,
    required this.namaLengkap,
    required this.email,
    required this.noTelepon,
    required this.provinsi,
    required this.kota,
    required this.kecamatan,
    required this.status,
    required this.tanggalDaftar,
    this.authUserId,
  });

  factory Kader.fromJson(Map<String, dynamic> json) {
    return Kader(
      id: json['id'] as String,
      nik: json['nik'] as String,
      namaLengkap: json['nama_lengkap'] as String,
      email: json['email'] as String,
      noTelepon: json['no_telepon'] as String,
      provinsi: json['provinsi'] as String,
      kota: json['kota'] as String,
      kecamatan: json['kecamatan'] as String,
      status: json['status'] as String,
      tanggalDaftar: DateTime.parse(json['tanggal_daftar'] as String),
      authUserId: json['auth_user_id'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'nik': nik,
      'nama_lengkap': namaLengkap,
      'email': email,
      'no_telepon': noTelepon,
      'provinsi': provinsi,
      'kota': kota,
      'kecamatan': kecamatan,
      'status': status,
      'tanggal_daftar': tanggalDaftar.toIso8601String(),
      'auth_user_id': authUserId,
    };
  }
}
