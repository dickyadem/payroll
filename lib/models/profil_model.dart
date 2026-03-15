class ProfilModel {
  final String idProfil;
  final String nama;
  final String alamat;
  final String telepon;
  final String fax;
  final String email;
  final String website;

  ProfilModel({
    required this.idProfil,
    required this.nama,
    required this.alamat,
    required this.telepon,
    required this.fax,
    required this.email,
    required this.website,
  });

  factory ProfilModel.fromJson(Map<String, dynamic> json) {
    return ProfilModel(
      idProfil: json['ID_Profil']?.toString() ?? '',
      nama: json['Nama']?.toString() ?? '',
      alamat: json['Alamat']?.toString() ?? '',
      telepon: json['Telepon']?.toString() ?? '',
      fax: json['Fax']?.toString() ?? '',
      email: json['Email']?.toString() ?? '',
      website: json['Website']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toJson() => {
        'ID_Profil': idProfil,
        'Nama': nama,
        'Alamat': alamat,
        'Telepon': telepon,
        'Fax': fax,
        'Email': email,
        'Website': website,
      };
}
