import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../config/app_theme.dart';
import '../../models/karyawan_model.dart';
import '../../models/pendapatan_model.dart';
import '../../models/potongan_model.dart';
import '../../models/profil_model.dart';
import '../../providers/data_provider.dart';
import '../../services/crud_service.dart';
import '../../services/api_service.dart';
import '../../utils/pph21_calculator.dart';
import '../../widgets/app_scaffold.dart';

final _currFmt =
    NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0);

class PenggajianInputScreen extends StatefulWidget {
  const PenggajianInputScreen({super.key});

  @override
  State<PenggajianInputScreen> createState() => _PenggajianInputScreenState();
}

class _PenggajianInputScreenState extends State<PenggajianInputScreen> {
  final _keteranganCtrl = TextEditingController();
  DateTime _tanggal = DateTime.now();
  bool _saving = false;

  // Data lists
  List<KaryawanModel> _karyawanList = [];
  List<ProfilModel> _profilList = [];
  List<PendapatanModel> _allPendapatan = [];
  List<PotonganModel> _allPotongan = [];

  // Selected
  KaryawanModel? _selectedKaryawan;
  ProfilModel? _selectedProfil;

  // Dynamic items
  List<_IncomeItem> _incomeItems = [];
  List<_DeductionItem> _deductionItems = [];

  // PPh result
  PPh21Result? _pphResult;

  bool _loadingData = true;

  @override
  void initState() {
    super.initState();
    _loadAllData();
  }

  Future<void> _loadAllData() async {
    try {
      final karyawanSvc =
          CrudService<KaryawanModel>(endpoint: '/karyawan', fromJson: KaryawanModel.fromJson);
      final profilSvc =
          CrudService<ProfilModel>(endpoint: '/profil', fromJson: ProfilModel.fromJson);
      final pendapatanSvc =
          CrudService<PendapatanModel>(endpoint: '/pendapatan', fromJson: PendapatanModel.fromJson);
      final potonganSvc =
          CrudService<PotonganModel>(endpoint: '/potongan', fromJson: PotonganModel.fromJson);

      final results = await Future.wait([
        karyawanSvc.listAll(),
        profilSvc.listAll(),
        pendapatanSvc.listAll(),
        potonganSvc.listAll(),
      ]);

      if (!mounted) return;
      setState(() {
        _karyawanList = results[0] as List<KaryawanModel>;
        _profilList = results[1] as List<ProfilModel>;
        _allPendapatan = results[2] as List<PendapatanModel>;
        _allPotongan = results[3] as List<PotonganModel>;
        if (_profilList.isNotEmpty) _selectedProfil = _profilList.first;
        _loadingData = false;
      });
    } catch (e) {
      if (mounted) {
        setState(() => _loadingData = false);
        _snack('Gagal memuat data: $e', error: true);
      }
    }
  }

  void _onKaryawanChanged(KaryawanModel? k) {
    setState(() {
      _selectedKaryawan = k;
      if (k == null) {
        _incomeItems = [];
        _deductionItems = [];
        _pphResult = null;
        return;
      }

      // Filter pendapatan/potongan by jabatan
      final pendFiltered = _allPendapatan
          .where((p) => p.idJabatan == k.idJabatan || p.idJabatan.isEmpty)
          .toList();
      final potFiltered = _allPotongan
          .where((p) => p.idJabatan == k.idJabatan || p.idJabatan.isEmpty)
          .toList();

      _incomeItems = pendFiltered
          .map((p) => _IncomeItem(
                idPendapatan: p.idPendapatan,
                nama: p.namaPendapatan,
                controller: TextEditingController(text: '${p.nominal.toInt()}'),
              ))
          .toList();

      _deductionItems = potFiltered
          .map((p) => _DeductionItem(
                idPotongan: p.idPotongan,
                nama: p.namaPotongan,
                controller: TextEditingController(text: '${p.nominal.toInt()}'),
              ))
          .toList();

      _recalculate();
    });
  }

  void _recalculate() {
    if (_selectedKaryawan == null) return;

    double tunjangan = 0;
    for (int i = 0; i < _incomeItems.length; i++) {
      final val = double.tryParse(
              _incomeItems[i].controller.text.replaceAll(RegExp(r'[^0-9]'), '')) ??
          0;
      if (i > 0) tunjangan += val; // First item = gaji pokok
    }

    double gajiPokok =
        _incomeItems.isNotEmpty
            ? (double.tryParse(_incomeItems[0]
                    .controller
                    .text
                    .replaceAll(RegExp(r'[^0-9]'), '')) ??
                0)
            : 0;

    double iuranPensiun = 0;
    double iuranBPJS = 0;
    for (final item in _deductionItems) {
      final val = double.tryParse(
              item.controller.text.replaceAll(RegExp(r'[^0-9]'), '')) ??
          0;
      final namaLower = item.nama.toLowerCase();
      if (namaLower.contains('pensiun')) {
        iuranPensiun += val;
      } else if (namaLower.contains('bpjs') || namaLower.contains('jht') || namaLower.contains('jp')) {
        iuranBPJS += val;
      }
    }

    final result = hitungPPh21Bulanan(
      gajiPokok: gajiPokok,
      tunjangan: tunjangan,
      iuranPensiun: iuranPensiun,
      iuranBPJS: iuranBPJS,
      statusPernikahan: _selectedKaryawan!.statusPernikahan,
      jumlahAnak: _selectedKaryawan!.jumlahAnak,
    );

    setState(() => _pphResult = result);
  }

  double get _totalPendapatan {
    double total = 0;
    for (final item in _incomeItems) {
      total += double.tryParse(
              item.controller.text.replaceAll(RegExp(r'[^0-9]'), '')) ??
          0;
    }
    return total;
  }

  double get _totalPotongan {
    double total = 0;
    for (final item in _deductionItems) {
      final idLower = item.idPotongan.toLowerCase();
      final namaLower = item.nama.toLowerCase();
      final isPPh = idLower.endsWith('-02') ||
          namaLower.contains('pph') ||
          namaLower.contains('pajak penghasilan');

      if (isPPh && _pphResult != null && _pphResult!.pph21Bulanan > 0) {
        // Use calculated PPh instead of input value
        total += _pphResult!.pph21Bulanan;
      } else {
        total += double.tryParse(
                item.controller.text.replaceAll(RegExp(r'[^0-9]'), '')) ??
            0;
      }
    }
    return total;
  }

  String _generateId() {
    final now = DateTime.now();
    final yy = now.year.toString().substring(2);
    final mm = now.month.toString().padLeft(2, '0');
    final rand = (Random().nextInt(9000) + 1000).toString();
    return 'GJI-$yy$mm-$rand';
  }

  Future<void> _save() async {
    if (_selectedKaryawan == null) {
      _snack('Pilih karyawan terlebih dahulu', error: true);
      return;
    }
    if (_selectedProfil == null) {
      _snack('Pilih profil perusahaan', error: true);
      return;
    }

    setState(() => _saving = true);

    final idGaji = _generateId();
    final itemsPendapatan = _incomeItems.map((item) {
      final val = double.tryParse(
              item.controller.text.replaceAll(RegExp(r'[^0-9]'), '')) ?? 0;
      return {
        'ID_Pendapatan': item.idPendapatan,
        'Nama_Pendapatan': item.nama,
        'Jumlah_Pendapatan': val,
      };
    }).toList();

    final itemsPotongan = _deductionItems.map((item) {
      var val = double.tryParse(
              item.controller.text.replaceAll(RegExp(r'[^0-9]'), '')) ?? 0;

      // Inject calculated PPh21 into the existing PPh potongan item
      if (_pphResult != null && _pphResult!.pph21Bulanan > 0) {
        final idLower = item.idPotongan.toLowerCase();
        final namaLower = item.nama.toLowerCase();
        if (idLower.endsWith('-02') ||
            namaLower.contains('pph') ||
            namaLower.contains('pajak penghasilan')) {
          val = _pphResult!.pph21Bulanan;
        }
      }

      return {
        'ID_Potongan': item.idPotongan,
        'Nama_Potongan': item.nama,
        'Jumlah_Potongan': val,
      };
    }).toList();

    final payload = {
      'ID_Gaji': idGaji,
      'Tanggal': DateFormat('yyyy-MM-dd').format(_tanggal),
      'ID_Karyawan': _selectedKaryawan!.idKaryawan,
      'ID_Profil': _selectedProfil!.idProfil,
      'email': _selectedKaryawan!.email,
      'Keterangan': _keteranganCtrl.text,
      'itemsPendapatan': itemsPendapatan,
      'itemsPotongan': itemsPotongan,
      'Total_Pendapatan': _totalPendapatan,
      'Total_Potongan': _totalPotongan,
      'Gaji_Bersih': _totalPendapatan - _totalPotongan,
    };

    try {
      final api = ApiService();
      final response = await api.post('/gaji', data: payload);
      if (response.statusCode != null && response.statusCode! < 300) {
        if (mounted) {
          _snack('Gaji berhasil disimpan');
          // Refresh gaji list
          context.read<DataProvider<dynamic>>(); // not used directly
          Navigator.pop(context, true);
        }
      } else {
        final msg = response.data is Map
            ? (response.data['error'] ?? response.data['message'] ?? 'Gagal')
            : 'Gagal menyimpan';
        _snack(msg.toString(), error: true);
      }
    } catch (e) {
      _snack('Error: $e', error: true);
    }

    if (mounted) setState(() => _saving = false);
  }

  void _snack(String msg, {bool error = false}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(msg),
      backgroundColor: error ? AppTheme.dangerColor : AppTheme.successColor,
    ));
  }

  @override
  void dispose() {
    _keteranganCtrl.dispose();
    for (final item in _incomeItems) {
      item.controller.dispose();
    }
    for (final item in _deductionItems) {
      item.controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isMobile = MediaQuery.of(context).size.width < 600;

    return AppScaffold(
      title: 'Input Penggajian',
      actions: [
        if (!_saving)
          TextButton.icon(
            onPressed: _save,
            icon: const Icon(Icons.save_rounded, size: 18),
            label: const Text('Simpan'),
            style: TextButton.styleFrom(foregroundColor: AppTheme.primaryColor),
          )
        else
          const Padding(
            padding: EdgeInsets.all(12),
            child: SizedBox(
              width: 20, height: 20,
              child: CircularProgressIndicator(strokeWidth: 2)),
          ),
      ],
      body: _loadingData
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: EdgeInsets.all(isMobile ? 16 : 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildHeaderSection(isMobile),
                  SizedBox(height: isMobile ? 16 : 24),
                  _buildIncomeSection(isMobile),
                  SizedBox(height: isMobile ? 16 : 24),
                  _buildDeductionSection(isMobile),
                  SizedBox(height: isMobile ? 16 : 24),
                  if (_pphResult != null) ...[
                    _buildPPhSection(isMobile),
                    SizedBox(height: isMobile ? 16 : 24),
                  ],
                  _buildSummarySection(isMobile),
                  const SizedBox(height: 40),
                ],
              ),
            ),
    );
  }

  Widget _sectionTitle(String title, IconData icon, Color color) {
    return Row(
      children: [
        Container(
          width: 4,
          height: 20,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(width: 10),
        Icon(icon, size: 18, color: color),
        const SizedBox(width: 8),
        Text(title,
            style: GoogleFonts.spaceGrotesk(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: AppTheme.textPrimary,
            )),
      ],
    );
  }

  Widget _buildHeaderSection(bool isMobile) {
    return Container(
      padding: EdgeInsets.all(isMobile ? 16 : 20),
      decoration: AppDecorations.glassCard(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _sectionTitle('Informasi Gaji', Icons.info_outline_rounded, AppTheme.primaryColor),
          const SizedBox(height: 16),
          // Tanggal
          InkWell(
            onTap: () async {
              final picked = await showDatePicker(
                context: context,
                initialDate: _tanggal,
                firstDate: DateTime(2020),
                lastDate: DateTime(2030),
              );
              if (picked != null) setState(() => _tanggal = picked);
            },
            borderRadius: BorderRadius.circular(10),
            child: InputDecorator(
              decoration: const InputDecoration(
                labelText: 'Tanggal',
                prefixIcon: Icon(Icons.calendar_today_rounded, size: 18),
              ),
              child: Text(DateFormat('dd MMMM yyyy').format(_tanggal),
                  style: const TextStyle(color: AppTheme.textPrimary)),
            ),
          ),
          const SizedBox(height: 14),
          // Karyawan dropdown
          DropdownButtonFormField<KaryawanModel>(
            value: _selectedKaryawan,
            decoration: const InputDecoration(
              labelText: 'Karyawan',
              prefixIcon: Icon(Icons.person_rounded, size: 18),
            ),
            isExpanded: true,
            dropdownColor: AppTheme.surface3,
            items: _karyawanList
                .map((k) => DropdownMenuItem(
                      value: k,
                      child: Text('${k.namaKaryawan} (${k.idKaryawan})',
                          style: const TextStyle(fontSize: 13)),
                    ))
                .toList(),
            onChanged: _onKaryawanChanged,
          ),
          const SizedBox(height: 14),
          // Profil dropdown
          DropdownButtonFormField<ProfilModel>(
            value: _selectedProfil,
            decoration: const InputDecoration(
              labelText: 'Profil Perusahaan',
              prefixIcon: Icon(Icons.business_rounded, size: 18),
            ),
            isExpanded: true,
            dropdownColor: AppTheme.surface3,
            items: _profilList
                .map((p) => DropdownMenuItem(
                      value: p,
                      child: Text(p.nama, style: const TextStyle(fontSize: 13)),
                    ))
                .toList(),
            onChanged: (v) => setState(() => _selectedProfil = v),
          ),
          const SizedBox(height: 14),
          TextField(
            controller: _keteranganCtrl,
            decoration: const InputDecoration(
              labelText: 'Keterangan',
              prefixIcon: Icon(Icons.notes_rounded, size: 18),
            ),
          ),
          // Info karyawan
          if (_selectedKaryawan != null) ...[
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppTheme.surface3.withAlpha(60),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: AppTheme.surfaceBorder.withAlpha(80)),
              ),
              child: Wrap(
                spacing: 16,
                runSpacing: 8,
                children: [
                  _infoChip('Jabatan', _selectedKaryawan!.namaJabatan ?? _selectedKaryawan!.idJabatan),
                  _infoChip('Status', _selectedKaryawan!.statusPernikahan),
                  _infoChip('Anak', '${_selectedKaryawan!.jumlahAnak}'),
                  _infoChip('Divisi', _selectedKaryawan!.divisi),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _infoChip(String label, String value) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text('$label: ',
            style: GoogleFonts.plusJakartaSans(
                fontSize: 11, color: AppTheme.textTertiary)),
        Text(value,
            style: GoogleFonts.plusJakartaSans(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: AppTheme.textSecondary)),
      ],
    );
  }

  Widget _buildIncomeSection(bool isMobile) {
    return Container(
      padding: EdgeInsets.all(isMobile ? 16 : 20),
      decoration: AppDecorations.glassCard(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _sectionTitle('Pendapatan', Icons.trending_up_rounded, AppTheme.successColor),
          const SizedBox(height: 14),
          if (_incomeItems.isEmpty)
            Padding(
              padding: const EdgeInsets.all(20),
              child: Center(
                child: Text('Pilih karyawan untuk menampilkan pendapatan',
                    style: GoogleFonts.plusJakartaSans(
                        color: AppTheme.textTertiary, fontSize: 12)),
              ),
            )
          else
            ..._incomeItems.asMap().entries.map((entry) {
              final item = entry.value;
              return Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Row(
                  children: [
                    Expanded(
                      flex: 2,
                      child: Text(item.nama,
                          style: GoogleFonts.plusJakartaSans(
                              fontSize: 12, color: AppTheme.textSecondary)),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      flex: 2,
                      child: TextField(
                        controller: item.controller,
                        keyboardType: TextInputType.number,
                        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                        style: GoogleFonts.spaceGrotesk(
                            fontSize: 13, color: AppTheme.textPrimary),
                        decoration: InputDecoration(
                          prefixText: 'Rp ',
                          prefixStyle: GoogleFonts.spaceGrotesk(
                              fontSize: 12, color: AppTheme.textTertiary),
                          isDense: true,
                          contentPadding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 10),
                        ),
                        onChanged: (_) => _recalculate(),
                      ),
                    ),
                  ],
                ),
              );
            }),
          if (_incomeItems.isNotEmpty) ...[
            const Divider(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Total Pendapatan',
                    style: GoogleFonts.plusJakartaSans(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.textPrimary)),
                Text(_currFmt.format(_totalPendapatan),
                    style: GoogleFonts.spaceGrotesk(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.successColor)),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildDeductionSection(bool isMobile) {
    return Container(
      padding: EdgeInsets.all(isMobile ? 16 : 20),
      decoration: AppDecorations.glassCard(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _sectionTitle('Potongan', Icons.trending_down_rounded, AppTheme.dangerColor),
          const SizedBox(height: 14),
          if (_deductionItems.isEmpty)
            Padding(
              padding: const EdgeInsets.all(20),
              child: Center(
                child: Text('Pilih karyawan untuk menampilkan potongan',
                    style: GoogleFonts.plusJakartaSans(
                        color: AppTheme.textTertiary, fontSize: 12)),
              ),
            )
          else
            ..._deductionItems.asMap().entries.map((entry) {
              final item = entry.value;
              final idLower = item.idPotongan.toLowerCase();
              final namaLower = item.nama.toLowerCase();
              final isPPh = idLower.endsWith('-02') ||
                  namaLower.contains('pph') ||
                  namaLower.contains('pajak penghasilan');
              final pphVal = (_pphResult != null && isPPh)
                  ? _pphResult!.pph21Bulanan
                  : null;

              return Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Row(
                  children: [
                    Expanded(
                      flex: 2,
                      child: Row(
                        children: [
                          Flexible(
                            child: Text(item.nama,
                                style: GoogleFonts.plusJakartaSans(
                                    fontSize: 12, color: AppTheme.textSecondary)),
                          ),
                          if (isPPh) ...[
                            const SizedBox(width: 6),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 5, vertical: 2),
                              decoration: BoxDecoration(
                                color: AppTheme.accentGold.withAlpha(20),
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: Text('auto',
                                  style: GoogleFonts.plusJakartaSans(
                                      fontSize: 9,
                                      fontWeight: FontWeight.w700,
                                      color: AppTheme.accentGold)),
                            ),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      flex: 2,
                      child: isPPh && pphVal != null
                          ? Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 12, vertical: 10),
                              decoration: BoxDecoration(
                                color: AppTheme.surface3.withAlpha(60),
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(
                                    color: AppTheme.accentGold.withAlpha(40)),
                              ),
                              child: Text(_currFmt.format(pphVal),
                                  style: GoogleFonts.spaceGrotesk(
                                      fontSize: 13,
                                      color: AppTheme.accentGold,
                                      fontWeight: FontWeight.w600)),
                            )
                          : TextField(
                              controller: item.controller,
                              keyboardType: TextInputType.number,
                              inputFormatters: [
                                FilteringTextInputFormatter.digitsOnly
                              ],
                              style: GoogleFonts.spaceGrotesk(
                                  fontSize: 13, color: AppTheme.textPrimary),
                              decoration: InputDecoration(
                                prefixText: 'Rp ',
                                prefixStyle: GoogleFonts.spaceGrotesk(
                                    fontSize: 12, color: AppTheme.textTertiary),
                                isDense: true,
                                contentPadding: const EdgeInsets.symmetric(
                                    horizontal: 12, vertical: 10),
                              ),
                              onChanged: (_) => _recalculate(),
                            ),
                    ),
                  ],
                ),
              );
            }),
          if (_deductionItems.isNotEmpty) ...[
            const Divider(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Total Potongan',
                    style: GoogleFonts.plusJakartaSans(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.textPrimary)),
                Text(_currFmt.format(_totalPotongan),
                    style: GoogleFonts.spaceGrotesk(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.dangerColor)),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildPPhSection(bool isMobile) {
    final r = _pphResult!;
    return Container(
      padding: EdgeInsets.all(isMobile ? 16 : 20),
      decoration: AppDecorations.glassCard(
          borderColor: AppTheme.accentGold.withAlpha(60)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _sectionTitle('Perhitungan PPh 21', Icons.calculate_rounded, AppTheme.accentGold),
          const SizedBox(height: 14),
          _pphRow('Status PTKP', r.statusPTKP),
          _pphRow('PTKP', _currFmt.format(r.ptkp)),
          _pphRow('Bruto/Tahun', _currFmt.format(r.penghasilanBrutoPerTahun)),
          _pphRow('Biaya Jabatan', _currFmt.format(r.biayaJabatan)),
          _pphRow('Netto/Tahun', _currFmt.format(r.penghasilanNettoPerTahun)),
          _pphRow('PKP', _currFmt.format(r.pkp)),
          _pphRow('PPh/Tahun', _currFmt.format(r.pphTerutangSetahun)),
          const Divider(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('PPh 21 / Bulan',
                  style: GoogleFonts.plusJakartaSans(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: AppTheme.textPrimary)),
              Text(_currFmt.format(r.pph21Bulanan),
                  style: GoogleFonts.spaceGrotesk(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: AppTheme.accentGold)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _pphRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label,
              style: GoogleFonts.plusJakartaSans(
                  fontSize: 12, color: AppTheme.textTertiary)),
          Text(value,
              style: GoogleFonts.spaceGrotesk(
                  fontSize: 12, color: AppTheme.textSecondary)),
        ],
      ),
    );
  }

  Widget _buildSummarySection(bool isMobile) {
    final gajiBersih = _totalPendapatan - _totalPotongan;
    return Container(
      padding: EdgeInsets.all(isMobile ? 16 : 24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppTheme.primaryColor.withAlpha(20),
            AppTheme.surface2.withAlpha(200),
          ],
        ),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppTheme.primaryColor.withAlpha(60)),
      ),
      child: Column(
        children: [
          _summaryRow('Total Pendapatan', _totalPendapatan, AppTheme.successColor),
          const SizedBox(height: 8),
          _summaryRow('Total Potongan', _totalPotongan, AppTheme.dangerColor),
          const Divider(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('GAJI BERSIH',
                  style: GoogleFonts.plusJakartaSans(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: AppTheme.textPrimary,
                      letterSpacing: 0.5)),
              Text(_currFmt.format(gajiBersih),
                  style: GoogleFonts.spaceGrotesk(
                      fontSize: 22,
                      fontWeight: FontWeight.w700,
                      color: AppTheme.primaryColor)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _summaryRow(String label, double value, Color color) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label,
            style: GoogleFonts.plusJakartaSans(
                fontSize: 13, color: AppTheme.textSecondary)),
        Text(_currFmt.format(value),
            style: GoogleFonts.spaceGrotesk(
                fontSize: 14, fontWeight: FontWeight.w600, color: color)),
      ],
    );
  }
}

class _IncomeItem {
  final String idPendapatan;
  final String nama;
  final TextEditingController controller;
  _IncomeItem(
      {required this.idPendapatan,
      required this.nama,
      required this.controller});
}

class _DeductionItem {
  final String idPotongan;
  final String nama;
  final TextEditingController controller;
  _DeductionItem(
      {required this.idPotongan,
      required this.nama,
      required this.controller});
}
