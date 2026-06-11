// lib/models/klinik_model.dart

class Klinik {
  final String id;
  final String nama;
  final String tipe;
  final String kota;
  final String provinsi;
  final String alamat;
  final String telepon;
  final double lat;
  final double lng;
  final String jamBuka;
  final String jamTutup;
  final String hariBuka;
  final List<String> layanan;
  double? jarakKm;

  Klinik({
    required this.id,
    required this.nama,
    required this.tipe,
    required this.kota,
    required this.provinsi,
    required this.alamat,
    required this.telepon,
    required this.lat,
    required this.lng,
    required this.jamBuka,
    required this.jamTutup,
    required this.hariBuka,
    required this.layanan,
    this.jarakKm,
  });

  factory Klinik.fromJson(Map<String, dynamic> json) {
    return Klinik(
      id: json['id'] as String,
      nama: json['nama'] as String,
      tipe: json['tipe'] as String,
      kota: json['kota'] as String,
      provinsi: json['provinsi'] as String,
      alamat: json['alamat'] as String,
      telepon: json['telepon'] as String,
      lat: (json['lat'] as num).toDouble(),
      lng: (json['lng'] as num).toDouble(),
      jamBuka: json['jam_buka'] as String,
      jamTutup: json['jam_tutup'] as String,
      hariBuka: json['hari_buka'] as String,
      layanan: List<String>.from(json['layanan'] ?? []),
    );
  }
}
