import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../../config/app_theme.dart';
import '../../models/gaji_model.dart';
import '../../services/crud_service.dart';

final _currencyFmt =
    NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0);

class GajiDetailScreen extends StatefulWidget {
  final String idGaji;
  const GajiDetailScreen({super.key, required this.idGaji});

  @override
  State<GajiDetailScreen> createState() => _GajiDetailScreenState();
}

class _GajiDetailScreenState extends State<GajiDetailScreen> {
  final _service = CrudService<GajiModel>(
      endpoint: '/gaji', fromJson: GajiModel.fromJson);

  GajiModel? _gaji;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      _gaji = await _service.get(widget.idGaji);
    } catch (_) {}
    if (mounted) setState(() => _loading = false);
  }

  @override
  Widget build(BuildContext context) {
    final isMobile = MediaQuery.of(context).size.width < 600;

    return Scaffold(
      appBar: AppBar(title: Text('Detail Gaji - ${widget.idGaji}')),
      body: _loading
          ? Center(
              child: SizedBox(
                width: 28,
                height: 28,
                child: CircularProgressIndicator(
                    strokeWidth: 2.5,
                    color: AppTheme.primaryColor.withAlpha(180)),
              ),
            )
          : _gaji == null
              ? Center(
                  child: Text('Data tidak ditemukan',
                      style: GoogleFonts.plusJakartaSans(
                          color: AppTheme.textTertiary)))
              : SingleChildScrollView(
                  padding: EdgeInsets.all(isMobile ? 16 : 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _infoCard(isMobile),
                      SizedBox(height: isMobile ? 16 : 24),
                      _sectionTitle('Pendapatan', AppTheme.successColor),
                      const SizedBox(height: 8),
                      _itemsList(
                        _gaji!.itemsPendapatan
                                ?.map((p) => _ItemRow(
                                    p.namaPendapatan ?? p.idPendapatan,
                                    p.jumlahPendapatan))
                                .toList() ??
                            [],
                        AppTheme.successColor,
                      ),
                      SizedBox(height: isMobile ? 16 : 24),
                      _sectionTitle('Potongan', AppTheme.dangerColor),
                      const SizedBox(height: 8),
                      _itemsList(
                        _gaji!.itemsPotongan
                                ?.map((p) => _ItemRow(
                                    p.namaPotongan ?? p.idPotongan,
                                    p.jumlahPotongan))
                                .toList() ??
                            [],
                        AppTheme.dangerColor,
                      ),
                      SizedBox(height: isMobile ? 16 : 24),
                      // Total card
                      Container(
                        width: double.infinity,
                        padding: EdgeInsets.all(isMobile ? 16 : 24),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              AppTheme.primaryColor.withAlpha(15),
                              AppTheme.primaryColor.withAlpha(8),
                            ],
                          ),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                              color: AppTheme.primaryColor.withAlpha(60)),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text('GAJI BERSIH',
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  color: AppTheme.textTertiary,
                                  letterSpacing: 1,
                                )),
                            Flexible(
                              child: Text(
                                _currencyFmt.format(_gaji!.gajiBersih),
                                style: GoogleFonts.spaceGrotesk(
                                  fontSize: isMobile ? 22 : 28,
                                  fontWeight: FontWeight.w700,
                                  color: AppTheme.primaryColor,
                                  letterSpacing: -0.5,
                                ),
                                textAlign: TextAlign.end,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
    );
  }

  Widget _infoCard(bool isMobile) {
    final g = _gaji!;
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(isMobile ? 14 : 20),
      decoration: AppDecorations.glassCard(),
      child: Wrap(
        spacing: isMobile ? 20 : 40,
        runSpacing: 16,
        children: [
          _infoItem('ID Gaji', g.idGaji),
          _infoItem('Tanggal', _formatDate(g.tanggal)),
          _infoItem('Karyawan', g.namaKaryawan ?? g.idKaryawan),
          _infoItem('Keterangan', g.keterangan),
        ],
      ),
    );
  }

  Widget _infoItem(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label,
            style: GoogleFonts.plusJakartaSans(
                color: AppTheme.textTertiary,
                fontSize: 11,
                fontWeight: FontWeight.w600,
                letterSpacing: 0.3)),
        const SizedBox(height: 4),
        Text(value,
            style: GoogleFonts.plusJakartaSans(
                color: AppTheme.textPrimary,
                fontWeight: FontWeight.w600,
                fontSize: 14)),
      ],
    );
  }

  Widget _sectionTitle(String title, Color color) {
    return Row(
      children: [
        Container(
          width: 3,
          height: 18,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(width: 10),
        Text(title,
            style: GoogleFonts.spaceGrotesk(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: AppTheme.textPrimary,
            )),
      ],
    );
  }

  Widget _itemsList(List<_ItemRow> items, Color color) {
    if (items.isEmpty) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(20),
        decoration: AppDecorations.glassCard(),
        child: Text('Tidak ada data',
            style: GoogleFonts.plusJakartaSans(
                color: AppTheme.textTertiary, fontSize: 13)),
      );
    }

    return Container(
      decoration: AppDecorations.glassCard(),
      child: Column(
        children: [
          for (int i = 0; i < items.length; i++) ...[
            Padding(
              padding:
                  const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Row(
                children: [
                  Container(
                    width: 6,
                    height: 6,
                    decoration: BoxDecoration(
                      color: color.withAlpha(150),
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(items[i].name,
                        style: GoogleFonts.plusJakartaSans(
                            color: AppTheme.textSecondary, fontSize: 13)),
                  ),
                  Text(
                    _currencyFmt.format(items[i].amount),
                    style: GoogleFonts.spaceGrotesk(
                      fontWeight: FontWeight.w600,
                      color: color,
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            ),
            if (i < items.length - 1)
              Divider(
                  height: 1,
                  color: AppTheme.surfaceBorder.withAlpha(60),
                  indent: 34),
          ],
        ],
      ),
    );
  }

  String _formatDate(String date) {
    try {
      return DateFormat('dd MMMM yyyy').format(DateTime.parse(date));
    } catch (_) {
      return date;
    }
  }
}

class _ItemRow {
  final String name;
  final double amount;
  _ItemRow(this.name, this.amount);
}
