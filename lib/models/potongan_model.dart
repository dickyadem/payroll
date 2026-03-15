class PotonganModel {
  final String idPotongan;
  final String namaPotongan;
  final double nominal;
  final String idJabatan;
  final String keterangan;
  final String? namaJabatan;

  PotonganModel({
    required this.idPotongan,
    required this.namaPotongan,
    required this.nominal,
    required this.idJabatan,
    required this.keterangan,
    this.namaJabatan,
  });

  factory PotonganModel.fromJson(Map<String, dynamic> json) {
    return PotonganModel(
      idPotongan: json['ID_Potongan']?.toString() ?? '',
      namaPotongan: json['Nama_Potongan']?.toString() ?? '',
      nominal: _d(json['Nominal']),
      idJabatan: json['ID_Jabatan']?.toString() ?? '',
      keterangan: json['Keterangan']?.toString() ?? '',
      namaJabatan: json['Nama_Jabatan']?.toString(),
    );
  }

  Map<String, dynamic> toJson() => {
        'ID_Potongan': idPotongan,
        'Nama_Potongan': namaPotongan,
        'Nominal': nominal,
        'ID_Jabatan': idJabatan,
        'Keterangan': keterangan,
      };
}

double _d(dynamic v) {
  if (v is double) return v;
  if (v is int) return v.toDouble();
  if (v is String) return double.tryParse(v) ?? 0;
  return 0;
}
