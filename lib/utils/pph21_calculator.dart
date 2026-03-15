class PPh21Result {
  final double penghasilanBrutoPerBulan;
  final double penghasilanBrutoPerTahun;
  final double biayaJabatan;
  final double totalIuranPerTahun;
  final double totalPengurangan;
  final double penghasilanNettoPerTahun;
  final double ptkp;
  final double pkp;
  final double pphTerutangSetahun;
  final double pph21Bulanan;
  final String statusPTKP;

  PPh21Result({
    required this.penghasilanBrutoPerBulan,
    required this.penghasilanBrutoPerTahun,
    required this.biayaJabatan,
    required this.totalIuranPerTahun,
    required this.totalPengurangan,
    required this.penghasilanNettoPerTahun,
    required this.ptkp,
    required this.pkp,
    required this.pphTerutangSetahun,
    required this.pph21Bulanan,
    required this.statusPTKP,
  });
}

// PTKP 2024
const Map<String, double> _ptkpTable = {
  'TK0': 54000000,
  'K0': 58500000,
  'K1': 63000000,
  'K2': 67500000,
  'K3': 72000000,
};

// Progressive tax brackets
const List<_TaxBracket> _taxBrackets = [
  _TaxBracket(limit: 60000000, rate: 0.05),
  _TaxBracket(limit: 250000000, rate: 0.15),
  _TaxBracket(limit: 500000000, rate: 0.25),
  _TaxBracket(limit: 5000000000, rate: 0.30),
  _TaxBracket(limit: double.infinity, rate: 0.35),
];

class _TaxBracket {
  final double limit;
  final double rate;
  const _TaxBracket({required this.limit, required this.rate});
}

PPh21Result hitungPPh21Bulanan({
  required double gajiPokok,
  double tunjangan = 0,
  double bonus = 0,
  double thr = 0,
  double iuranPensiun = 0,
  double iuranBPJS = 0,
  required String statusPernikahan,
  required int jumlahAnak,
}) {
  // Step 1: Annual gross
  final brutoPerBulan = gajiPokok + tunjangan + bonus + thr;
  final brutoPerTahun = brutoPerBulan * 12;

  // Step 2: Deductions
  final biayaJabatan = (brutoPerTahun * 0.05).clamp(0, 6000000).toDouble();
  final totalIuranPerTahun = (iuranPensiun + iuranBPJS) * 12;
  final totalPengurangan = biayaJabatan + totalIuranPerTahun;

  // Step 3: Net income
  final nettoPerTahun = brutoPerTahun - totalPengurangan;

  // Step 4: PTKP status
  String statusPTKP;
  if (statusPernikahan.toUpperCase() == 'KAWIN') {
    final anak = jumlahAnak.clamp(0, 3);
    statusPTKP = 'K$anak';
  } else {
    statusPTKP = 'TK0';
  }
  final ptkp = _ptkpTable[statusPTKP] ?? 54000000;

  // Step 5: PKP
  final pkp = (nettoPerTahun - ptkp).clamp(0, double.infinity).toDouble();

  // Step 6: Progressive tax
  double pphSetahun = 0;
  double remaining = pkp;
  double prevLimit = 0;
  for (final bracket in _taxBrackets) {
    if (remaining <= 0) break;
    final taxableInBracket =
        (remaining).clamp(0, bracket.limit - prevLimit).toDouble();
    pphSetahun += taxableInBracket * bracket.rate;
    remaining -= taxableInBracket;
    prevLimit = bracket.limit;
  }

  // Step 7: Monthly
  final pph21Bulanan = (pphSetahun / 12).roundToDouble();

  return PPh21Result(
    penghasilanBrutoPerBulan: brutoPerBulan,
    penghasilanBrutoPerTahun: brutoPerTahun,
    biayaJabatan: biayaJabatan,
    totalIuranPerTahun: totalIuranPerTahun,
    totalPengurangan: totalPengurangan,
    penghasilanNettoPerTahun: nettoPerTahun,
    ptkp: ptkp,
    pkp: pkp,
    pphTerutangSetahun: pphSetahun,
    pph21Bulanan: pph21Bulanan,
    statusPTKP: statusPTKP,
  );
}
