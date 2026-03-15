class PendapatanModel {
  final String idPendapatan;
  final String namaPendapatan;
  final double nominal;
  final String idJabatan;
  final String keterangan;
  final String? namaJabatan;

  PendapatanModel({
    required this.idPendapatan,
    required this.namaPendapatan,
    required this.nominal,
    required this.idJabatan,
    required this.keterangan,
    this.namaJabatan,
  });

  factory PendapatanModel.fromJson(Map<String, dynamic> json) {
    return PendapatanModel(
      idPendapatan: json['ID_Pendapatan']?.toString() ?? '',
      namaPendapatan: json['Nama_Pendapatan']?.toString() ?? '',
      nominal: _d(json['Nominal']),
      idJabatan: json['ID_Jabatan']?.toString() ?? '',
      keterangan: json['Keterangan']?.toString() ?? '',
      namaJabatan: json['Nama_Jabatan']?.toString(),
    );
  }

  Map<String, dynamic> toJson() => {
        'ID_Pendapatan': idPendapatan,
        'Nama_Pendapatan': namaPendapatan,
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
