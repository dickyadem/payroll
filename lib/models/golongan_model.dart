class GolonganModel {
  final String idGolongan;
  final String namaGolongan;

  GolonganModel({required this.idGolongan, required this.namaGolongan});

  factory GolonganModel.fromJson(Map<String, dynamic> json) {
    return GolonganModel(
      idGolongan: json['ID_Golongan']?.toString() ?? '',
      namaGolongan: json['Nama_Golongan']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toJson() => {
        'ID_Golongan': idGolongan,
        'Nama_Golongan': namaGolongan,
      };
}
