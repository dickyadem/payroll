class JabatanModel {
  final String idJabatan;
  final String namaJabatan;

  JabatanModel({required this.idJabatan, required this.namaJabatan});

  factory JabatanModel.fromJson(Map<String, dynamic> json) {
    return JabatanModel(
      idJabatan: json['ID_Jabatan']?.toString() ?? '',
      namaJabatan: json['Nama_Jabatan']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toJson() => {
        'ID_Jabatan': idJabatan,
        'Nama_Jabatan': namaJabatan,
      };
}
