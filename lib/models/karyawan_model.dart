class KaryawanModel {
  final String idKaryawan;
  final String namaKaryawan;
  final String email;
  final String idGolongan;
  final String idJabatan;
  final String divisi;
  final String statusPernikahan;
  final int jumlahAnak;
  final String? namaGolongan;
  final String? namaJabatan;

  KaryawanModel({
    required this.idKaryawan,
    required this.namaKaryawan,
    required this.email,
    required this.idGolongan,
    required this.idJabatan,
    required this.divisi,
    required this.statusPernikahan,
    required this.jumlahAnak,
    this.namaGolongan,
    this.namaJabatan,
  });

  factory KaryawanModel.fromJson(Map<String, dynamic> json) {
    return KaryawanModel(
      idKaryawan: _s(json['ID_Karyawan']),
      namaKaryawan: _s(json['Nama_Karyawan']),
      email: _s(json['email']),
      idGolongan: _s(json['ID_Golongan']),
      idJabatan: _s(json['ID_Jabatan']),
      divisi: _s(json['Divisi']),
      statusPernikahan: _s(json['Status_Pernikahan']),
      jumlahAnak: _i(json['Jumlah_Anak']),
      namaGolongan: json['Nama_Golongan']?.toString(),
      namaJabatan: json['Nama_Jabatan']?.toString(),
    );
  }

  Map<String, dynamic> toJson() => {
        'ID_Karyawan': idKaryawan,
        'Nama_Karyawan': namaKaryawan,
        'email': email,
        'ID_Golongan': idGolongan,
        'ID_Jabatan': idJabatan,
        'Divisi': divisi,
        'Status_Pernikahan': statusPernikahan,
        'Jumlah_Anak': jumlahAnak,
      };
}

String _s(dynamic v) => v?.toString() ?? '';
int _i(dynamic v) {
  if (v is int) return v;
  if (v is double) return v.toInt();
  if (v is String) return int.tryParse(v) ?? 0;
  return 0;
}
