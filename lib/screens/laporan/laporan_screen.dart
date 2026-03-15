import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../../config/app_theme.dart';
import '../../services/export_service.dart';
import '../../widgets/app_scaffold.dart';

class LaporanScreen extends StatefulWidget {
  const LaporanScreen({super.key});

  @override
  State<LaporanScreen> createState() => _LaporanScreenState();
}

class _LaporanScreenState extends State<LaporanScreen> {
  final _export = ExportService();
  DateTime _startDate = DateTime.now().subtract(const Duration(days: 30));
  DateTime _endDate = DateTime.now();
  bool _loading = false;

  void _showSnack(String msg, {bool error = false}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(msg),
      backgroundColor: error ? AppTheme.dangerColor : AppTheme.successColor,
    ));
  }

  Future<void> _doExport(Future<String> Function() fn, String name) async {
    setState(() => _loading = true);
    try {
      await fn();
      _showSnack('$name berhasil diexport');
    } catch (e) {
      _showSnack('Gagal export $name', error: true);
    }
    if (mounted) setState(() => _loading = false);
  }

  Future<void> _pickDate(bool isStart) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: isStart ? _startDate : _endDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
    );
    if (picked != null) {
      setState(() {
        if (isStart) {
          _startDate = picked;
        } else {
          _endDate = picked;
        }
      });
    }
  }

  String _fmt(DateTime d) => DateFormat('yyyy-MM-dd').format(d);
  String _fmtDisplay(DateTime d) => DateFormat('dd MMM yyyy').format(d);

  @override
  Widget build(BuildContext context) {
    final isMobile = MediaQuery.of(context).size.width < 600;

    return AppScaffold(
      title: 'Laporan & Export',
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
          : SingleChildScrollView(
              padding: EdgeInsets.all(isMobile ? 16 : 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Period selector
                  Container(
                    width: double.infinity,
                    padding: EdgeInsets.all(isMobile ? 16 : 20),
                    decoration: AppDecorations.glassCard(),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(Icons.date_range_rounded,
                                size: 18, color: AppTheme.primaryColor),
                            const SizedBox(width: 8),
                            Text('Periode Laporan',
                                style: GoogleFonts.spaceGrotesk(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w700,
                                    color: AppTheme.textPrimary)),
                          ],
                        ),
                        const SizedBox(height: 14),
                        Wrap(
                          spacing: 10,
                          runSpacing: 10,
                          children: [
                            _dateChip('Dari', _startDate, () => _pickDate(true)),
                            _dateChip('Sampai', _endDate, () => _pickDate(false)),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),

                  _sectionLabel('EXPORT SEMUA DATA'),
                  const SizedBox(height: 12),
                  _exportGrid(isMobile, [
                    _ExportItem('Data Gaji', Icons.payments_rounded,
                        AppTheme.successColor,
                        () => _doExport(_export.exportGaji, 'Data Gaji')),
                    _ExportItem('Slip Gaji', Icons.receipt_long_rounded,
                        AppTheme.primaryColor,
                        () => _doExport(_export.exportSlipAll, 'Slip Gaji')),
                    _ExportItem('PPH', Icons.account_balance_rounded,
                        AppTheme.accentGold,
                        () => _doExport(_export.exportPph, 'PPH')),
                    _ExportItem('BPJS', Icons.shield_rounded,
                        const Color(0xFFA78BFA),
                        () => _doExport(_export.exportBpjs, 'BPJS')),
                  ]),
                  const SizedBox(height: 24),

                  _sectionLabel('EXPORT PER PERIODE'),
                  const SizedBox(height: 12),
                  _exportGrid(isMobile, [
                    _ExportItem('Gaji Periode', Icons.calendar_month_rounded,
                        AppTheme.successColor,
                        () => _doExport(
                              () => _export.exportReportPeriod(
                                  _fmt(_startDate), _fmt(_endDate), ''),
                              'Gaji Periode')),
                    _ExportItem('PPH Periode', Icons.calendar_month_rounded,
                        AppTheme.accentGold,
                        () => _doExport(
                              () => _export.exportPphPeriod(
                                  _fmt(_startDate), _fmt(_endDate), ''),
                              'PPH Periode')),
                    _ExportItem('BPJS Periode', Icons.calendar_month_rounded,
                        const Color(0xFFA78BFA),
                        () => _doExport(
                              () => _export.exportBpjsPeriod(
                                  _fmt(_startDate), _fmt(_endDate), ''),
                              'BPJS Periode')),
                  ]),
                ],
              ),
            ),
    );
  }

  Widget _sectionLabel(String label) {
    return Text(label,
        style: GoogleFonts.plusJakartaSans(
          fontSize: 11,
          fontWeight: FontWeight.w700,
          color: AppTheme.textTertiary,
          letterSpacing: 1,
        ));
  }

  Widget _exportGrid(bool isMobile, List<_ExportItem> items) {
    return LayoutBuilder(builder: (context, constraints) {
      final crossAxisCount =
          constraints.maxWidth > 800 ? 4 : constraints.maxWidth > 500 ? 3 : 2;
      return GridView.count(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        crossAxisCount: crossAxisCount,
        crossAxisSpacing: 10,
        mainAxisSpacing: 10,
        childAspectRatio: isMobile ? 1.3 : 1.6,
        children: items.map((item) => _exportCard(item)).toList(),
      );
    });
  }

  Widget _dateChip(String label, DateTime date, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: AppTheme.surface3.withAlpha(100),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: AppTheme.surfaceBorder.withAlpha(80)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.calendar_today_rounded,
                size: 14, color: AppTheme.primaryColor),
            const SizedBox(width: 8),
            Text('$label: ${_fmtDisplay(date)}',
                style: GoogleFonts.plusJakartaSans(
                    fontSize: 12, color: AppTheme.textSecondary)),
          ],
        ),
      ),
    );
  }

  Widget _exportCard(_ExportItem item) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: item.onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppTheme.surface2,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
                color: AppTheme.surfaceBorder.withAlpha(100), width: 0.5),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: item.color.withAlpha(20),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: item.color.withAlpha(40)),
                ),
                child: Icon(item.icon, size: 18, color: item.color),
              ),
              const Spacer(),
              Text(item.label,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.textPrimary,
                  )),
              const SizedBox(height: 2),
              Text('Export XLSX',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 10,
                    color: AppTheme.textTertiary,
                  )),
            ],
          ),
        ),
      ),
    );
  }
}

class _ExportItem {
  final String label;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;
  _ExportItem(this.label, this.icon, this.color, this.onTap);
}
