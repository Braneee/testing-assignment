// lib/models/klinik_model.dart

class Klinik {
  final int id;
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
      id: json['id'],
      nama: json['nama'],
      tipe: json['tipe'],
      kota: json['kota'],
      provinsi: json['provinsi'],
      alamat: json['alamat'],
      telepon: json['telepon'],
      lat: (json['lat'] as num).toDouble(),
      lng: (json['lng'] as num).toDouble(),
      jamBuka: json['jam_buka'],
      jamTutup: json['jam_tutup'],
      hariBuka: json['hari_buka'],
      layanan: List<String>.from(json['layanan']),
    );
  }
}
