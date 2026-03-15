class GajiModel {
  final String idGaji;
  final String tanggal;
  final String idKaryawan;
  final double totalPendapatan;
  final double totalPotongan;
  final double gajiBersih;
  final String keterangan;
  final String email;
  final String idProfil;
  final String? namaKaryawan;
  final List<PendapatanDetailModel>? itemsPendapatan;
  final List<PotonganDetailModel>? itemsPotongan;

  GajiModel({
    required this.idGaji,
    required this.tanggal,
    required this.idKaryawan,
    required this.totalPendapatan,
    required this.totalPotongan,
    required this.gajiBersih,
    required this.keterangan,
    required this.email,
    required this.idProfil,
    this.namaKaryawan,
    this.itemsPendapatan,
    this.itemsPotongan,
  });

  factory GajiModel.fromJson(Map<String, dynamic> json) {
    List<PendapatanDetailModel>? pendapatan;
    List<PotonganDetailModel>? potongan;

    if (json['items'] != null) {
      if (json['items']['pendapatan'] != null) {
        pendapatan = (json['items']['pendapatan'] as List)
            .map((e) => PendapatanDetailModel.fromJson(e))
            .toList();
      }
      if (json['items']['potongan'] != null) {
        potongan = (json['items']['potongan'] as List)
            .map((e) => PotonganDetailModel.fromJson(e))
            .toList();
      }
    }

    return GajiModel(
      idGaji: _s(json['ID_Gaji']),
      tanggal: _s(json['Tanggal']),
      idKaryawan: _s(json['ID_Karyawan']),
      totalPendapatan: _d(json['Total_Pendapatan']),
      totalPotongan: _d(json['Total_Potongan']),
      gajiBersih: _d(json['Gaji_Bersih']),
      keterangan: _s(json['Keterangan']),
      email: _s(json['email']),
      idProfil: _s(json['ID_Profil']),
      namaKaryawan: json['Nama_Karyawan']?.toString(),
      itemsPendapatan: pendapatan,
      itemsPotongan: potongan,
    );
  }

  Map<String, dynamic> toJson() => {
        'ID_Gaji': idGaji,
        'Tanggal': tanggal,
        'ID_Karyawan': idKaryawan,
        'Total_Pendapatan': totalPendapatan,
        'Total_Potongan': totalPotongan,
        'Gaji_Bersih': gajiBersih,
        'Keterangan': keterangan,
        'email': email,
        'ID_Profil': idProfil,
      };

  Map<String, dynamic> toCreateJson({
    required List<Map<String, dynamic>> itemsPendapatan,
    required List<Map<String, dynamic>> itemsPotongan,
  }) =>
      {
        ...toJson(),
        'itemsPendapatan': itemsPendapatan,
        'itemsPotongan': itemsPotongan,
      };
}

class PendapatanDetailModel {
  final String? idPendapatanDetail;
  final String idPendapatan;
  final String? namaPendapatan;
  final double jumlahPendapatan;
  final String? idGaji;

  PendapatanDetailModel({
    this.idPendapatanDetail,
    required this.idPendapatan,
    this.namaPendapatan,
    required this.jumlahPendapatan,
    this.idGaji,
  });

  factory PendapatanDetailModel.fromJson(Map<String, dynamic> json) {
    return PendapatanDetailModel(
      idPendapatanDetail: json['ID_PendapatanDetail']?.toString(),
      idPendapatan: _s(json['ID_Pendapatan']),
      namaPendapatan: json['Nama_Pendapatan']?.toString(),
      jumlahPendapatan: _d(json['Jumlah_Pendapatan']),
      idGaji: json['ID_Gaji']?.toString(),
    );
  }

  Map<String, dynamic> toJson() => {
        'ID_Pendapatan': idPendapatan,
        'Jumlah_Pendapatan': jumlahPendapatan,
      };
}

class PotonganDetailModel {
  final String? idPotonganDetail;
  final String idPotongan;
  final String? namaPotongan;
  final double jumlahPotongan;
  final String? idGaji;

  PotonganDetailModel({
    this.idPotonganDetail,
    required this.idPotongan,
    this.namaPotongan,
    required this.jumlahPotongan,
    this.idGaji,
  });

  factory PotonganDetailModel.fromJson(Map<String, dynamic> json) {
    return PotonganDetailModel(
      idPotonganDetail: json['ID_PotonganDetail']?.toString(),
      idPotongan: _s(json['ID_Potongan']),
      namaPotongan: json['Nama_Potongan']?.toString(),
      jumlahPotongan: _d(json['Jumlah_Potongan']),
      idGaji: json['ID_Gaji']?.toString(),
    );
  }

  Map<String, dynamic> toJson() => {
        'ID_Potongan': idPotongan,
        'Jumlah_Potongan': jumlahPotongan,
      };
}

String _s(dynamic v) => v?.toString() ?? '';
double _d(dynamic v) {
  if (v is double) return v;
  if (v is int) return v.toDouble();
  if (v is String) return double.tryParse(v) ?? 0;
  return 0;
}
