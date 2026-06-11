// lib/models/warga_model.dart

class Warga {
  final String nik;
  final String namaLengkap;
  final String alamat;
  final DateTime tanggalLahir;
  final String jenisKelamin; // L or P

  Warga({
    required this.nik,
    required this.namaLengkap,
    required this.alamat,
    required this.tanggalLahir,
    required this.jenisKelamin,
  });

  factory Warga.fromJson(Map<String, dynamic> json) {
    return Warga(
      nik: json['nik'] as String,
      namaLengkap: json['nama_lengkap'] as String,
      alamat: json['alamat'] as String,
      tanggalLahir: DateTime.parse(json['tanggal_lahir'] as String),
      jenisKelamin: json['jenis_kelamin'] as String,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'nik': nik,
      'nama_lengkap': namaLengkap,
      'alamat': alamat,
      'tanggal_lahir': '${tanggalLahir.year.toString().padLeft(4, '0')}-${tanggalLahir.month.toString().padLeft(2, '0')}-${tanggalLahir.day.toString().padLeft(2, '0')}',
      'jenis_kelamin': jenisKelamin,
    };
  }
}
