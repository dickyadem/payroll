import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../config/app_theme.dart';
import '../../models/karyawan_model.dart';
import '../../models/gaji_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/data_provider.dart';
import '../../services/crud_service.dart';
import '../../widgets/app_scaffold.dart';
import '../../widgets/stat_card.dart';

final _currFmt =
    NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0);

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _animCtrl;

  // Dashboard stats
  double _totalGaji = 0;
  double _totalPendapatan = 0;
  double _totalPotonganAll = 0;
  double _totalBPJS = 0;
  double _totalPPh = 0;
  int _gajiCount = 0;
  List<GajiModel> _recentGaji = [];
  Map<String, int> _divisiCount = {};
  Map<String, double> _monthlyTrend = {};

  @override
  void initState() {
    super.initState();
    _animCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<DataProvider<KaryawanModel>>().loadData();
      context.read<DataProvider<GajiModel>>().loadData();
      _animCtrl.forward();
      _loadDashboardData();
    });
  }

  Future<void> _loadDashboardData() async {
    try {
      final gajiSvc = CrudService<GajiModel>(
          endpoint: '/gaji', fromJson: GajiModel.fromJson);
      final karyawanSvc = CrudService<KaryawanModel>(
          endpoint: '/karyawan', fromJson: KaryawanModel.fromJson);

      final results = await Future.wait([
        gajiSvc.listAll(),
        karyawanSvc.listAll(),
      ]);

      final allGaji = results[0] as List<GajiModel>;
      final allKaryawan = results[1] as List<KaryawanModel>;

      double totalGaji = 0;
      double totalPend = 0;
      double totalPot = 0;
      double totalBPJS = 0;
      double totalPPh = 0;

      // Monthly trend (last 6 months)
      final now = DateTime.now();
      final months = <String, double>{};
      for (int i = 5; i >= 0; i--) {
        final m = DateTime(now.year, now.month - i, 1);
        final key = DateFormat('MMM yy').format(m);
        months[key] = 0;
      }

      for (final g in allGaji) {
        totalGaji += g.gajiBersih;
        totalPend += g.totalPendapatan;
        totalPot += g.totalPotongan;

        // Parse date for trend
        try {
          final date = DateTime.parse(g.tanggal);
          final key = DateFormat('MMM yy').format(date);
          if (months.containsKey(key)) {
            months[key] = months[key]! + g.gajiBersih;
          }
        } catch (_) {}

        // Analyze detail items for BPJS/PPh
        if (g.itemsPotongan != null) {
          for (final pot in g.itemsPotongan!) {
            final nama = pot.namaPotongan?.toLowerCase() ?? '';
            final id = pot.idPotongan.toLowerCase();
            if (id.endsWith('-02') ||
                nama.contains('pph') ||
                nama.contains('pajak')) {
              totalPPh += pot.jumlahPotongan;
            } else {
              totalBPJS += pot.jumlahPotongan;
            }
          }
        }
      }

      // Divisi distribution
      final divisi = <String, int>{};
      for (final k in allKaryawan) {
        final div = k.divisi.isNotEmpty ? k.divisi : 'Lainnya';
        divisi[div] = (divisi[div] ?? 0) + 1;
      }

      if (!mounted) return;
      setState(() {
        _totalGaji = totalGaji;
        _totalPendapatan = totalPend;
        _totalPotonganAll = totalPot;
        _totalBPJS = totalBPJS;
        _totalPPh = totalPPh;
        _gajiCount = allGaji.length;
        _recentGaji = allGaji.take(5).toList();
        _divisiCount = divisi;
        _monthlyTrend = months;
      });
    } catch (e) {
      debugPrint('[Dashboard] Error loading stats: $e');
    }
  }

  @override
  void dispose() {
    _animCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final karyawanProv = context.watch<DataProvider<KaryawanModel>>();
    final gajiProv = context.watch<DataProvider<GajiModel>>();
    final isMobile = MediaQuery.of(context).size.width < 600;

    return AppScaffold(
      title: 'Dashboard',
      body: SingleChildScrollView(
        padding: EdgeInsets.all(isMobile ? 16 : 24),
        child: FadeTransition(
          opacity: CurvedAnimation(parent: _animCtrl, curve: Curves.easeOut),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Greeting section
              _buildGreeting(auth, isMobile),
              SizedBox(height: isMobile ? 16 : 24),

              // Stats grid
              _buildStatsGrid(karyawanProv, gajiProv, isMobile),
              SizedBox(height: isMobile ? 16 : 24),

              // Financial breakdown
              _buildFinancialBreakdown(isMobile),
              SizedBox(height: isMobile ? 16 : 24),

              // Charts row
              if (!isMobile)
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(flex: 3, child: _buildTrendChart()),
                    const SizedBox(width: 16),
                    Expanded(flex: 2, child: _buildDivisiChart()),
                  ],
                )
              else ...[
                _buildTrendChart(),
                const SizedBox(height: 16),
                _buildDivisiChart(),
              ],
              SizedBox(height: isMobile ? 16 : 24),

              // Recent activities
              _buildRecentActivities(isMobile),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildGreeting(AuthProvider auth, bool isMobile) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(isMobile ? 18 : 28),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppTheme.surface2,
            AppTheme.surface2.withAlpha(180),
          ],
        ),
        borderRadius: BorderRadius.circular(16),
        border:
            Border.all(color: AppTheme.surfaceBorder.withAlpha(100), width: 0.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: AppTheme.primaryColor.withAlpha(20),
                  borderRadius: BorderRadius.circular(6),
                  border:
                      Border.all(color: AppTheme.primaryColor.withAlpha(50)),
                ),
                child: Text(
                  auth.user?.role ?? '',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.primaryColor,
                    letterSpacing: 0.5,
                  ),
                ),
              ),
              const Spacer(),
              Text(
                auth.user?.department ?? '',
                style: GoogleFonts.plusJakartaSans(
                    color: AppTheme.textTertiary, fontSize: 12),
              ),
            ],
          ),
          SizedBox(height: isMobile ? 14 : 18),
          Text(
            'Selamat datang,',
            style: GoogleFonts.plusJakartaSans(
              color: AppTheme.textTertiary,
              fontSize: isMobile ? 13 : 15,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            auth.user?.username ?? '',
            style: GoogleFonts.spaceGrotesk(
              fontSize: isMobile ? 24 : 30,
              fontWeight: FontWeight.w700,
              color: AppTheme.textPrimary,
              letterSpacing: -0.8,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatsGrid(
      DataProvider<KaryawanModel> karyawanProv,
      DataProvider<GajiModel> gajiProv,
      bool isMobile) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final w = constraints.maxWidth;
        final crossAxisCount = w > 900 ? 4 : 2;
        final aspectRatio = w > 900 ? 1.5 : w > 600 ? 1.6 : 1.4;

        return GridView.count(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisCount: crossAxisCount,
          crossAxisSpacing: isMobile ? 10 : 14,
          mainAxisSpacing: isMobile ? 10 : 14,
          childAspectRatio: aspectRatio,
          children: [
            StatCard(
              title: 'Total Karyawan',
              value: '${karyawanProv.total}',
              icon: Icons.people_alt_rounded,
              color: AppTheme.primaryColor,
              onTap: () =>
                  Navigator.pushReplacementNamed(context, '/karyawan'),
            ),
            StatCard(
              title: 'Data Gaji',
              value: '$_gajiCount',
              icon: Icons.payments_rounded,
              color: AppTheme.successColor,
              onTap: () =>
                  Navigator.pushReplacementNamed(context, '/gaji'),
            ),
            StatCard(
              title: 'Total Gaji',
              value: _currFmt.format(_totalGaji),
              icon: Icons.account_balance_wallet_rounded,
              color: AppTheme.accentGold,
            ),
            StatCard(
              title: 'Laporan',
              value: 'Excel',
              icon: Icons.assessment_rounded,
              color: const Color(0xFFA78BFA),
              onTap: () =>
                  Navigator.pushReplacementNamed(context, '/laporan'),
            ),
          ],
        );
      },
    );
  }

  Widget _buildFinancialBreakdown(bool isMobile) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(isMobile ? 16 : 20),
      decoration: AppDecorations.glassCard(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 4,
                height: 20,
                decoration: BoxDecoration(
                  color: AppTheme.accentGold,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(width: 10),
              Text('Ringkasan Keuangan',
                  style: GoogleFonts.spaceGrotesk(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.textPrimary,
                  )),
            ],
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: isMobile ? 12 : 20,
            runSpacing: 12,
            children: [
              _finCard('Total Pendapatan', _totalPendapatan,
                  AppTheme.successColor, isMobile),
              _finCard('Total Potongan', _totalPotonganAll,
                  AppTheme.dangerColor, isMobile),
              _finCard('Total BPJS', _totalBPJS,
                  const Color(0xFFA78BFA), isMobile),
              _finCard('Total PPh', _totalPPh,
                  AppTheme.accentGold, isMobile),
            ],
          ),
        ],
      ),
    );
  }

  Widget _finCard(String label, double value, Color color, bool isMobile) {
    return Container(
      width: isMobile ? double.infinity : 180,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: color.withAlpha(10),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: color.withAlpha(40)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(color: color, shape: BoxShape.circle),
              ),
              const SizedBox(width: 6),
              Text(label,
                  style: GoogleFonts.plusJakartaSans(
                      fontSize: 11,
                      color: AppTheme.textTertiary,
                      fontWeight: FontWeight.w600)),
            ],
          ),
          const SizedBox(height: 8),
          Text(_currFmt.format(value),
              style: GoogleFonts.spaceGrotesk(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: color,
              )),
        ],
      ),
    );
  }

  Widget _buildTrendChart() {
    final entries = _monthlyTrend.entries.toList();
    if (entries.isEmpty) return const SizedBox.shrink();

    final maxVal = entries.fold<double>(
        0, (max, e) => e.value > max ? e.value : max);
    final safeMax = maxVal == 0 ? 1.0 : maxVal;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: AppDecorations.glassCard(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 4,
                height: 20,
                decoration: BoxDecoration(
                  color: AppTheme.primaryColor,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(width: 10),
              Text('Tren Gaji 6 Bulan',
                  style: GoogleFonts.spaceGrotesk(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.textPrimary,
                  )),
            ],
          ),
          const SizedBox(height: 20),
          SizedBox(
            height: 200,
            child: LineChart(
              LineChartData(
                gridData: FlGridData(
                  show: true,
                  drawVerticalLine: false,
                  getDrawingHorizontalLine: (value) => FlLine(
                    color: AppTheme.surfaceBorder.withAlpha(60),
                    strokeWidth: 0.5,
                  ),
                ),
                titlesData: FlTitlesData(
                  topTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false)),
                  rightTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false)),
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      getTitlesWidget: (value, meta) {
                        final idx = value.toInt();
                        if (idx < 0 || idx >= entries.length) {
                          return const SizedBox.shrink();
                        }
                        return Padding(
                          padding: const EdgeInsets.only(top: 8),
                          child: Text(entries[idx].key,
                              style: GoogleFonts.plusJakartaSans(
                                  fontSize: 10, color: AppTheme.textTertiary)),
                        );
                      },
                      reservedSize: 28,
                    ),
                  ),
                  leftTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 52,
                      getTitlesWidget: (value, meta) {
                        if (value == 0) return const SizedBox.shrink();
                        String text;
                        if (value >= 1000000000) {
                          text = '${(value / 1000000000).toStringAsFixed(1)}B';
                        } else if (value >= 1000000) {
                          text = '${(value / 1000000).toStringAsFixed(0)}M';
                        } else if (value >= 1000) {
                          text = '${(value / 1000).toStringAsFixed(0)}K';
                        } else {
                          text = value.toStringAsFixed(0);
                        }
                        return Text(text,
                            style: GoogleFonts.plusJakartaSans(
                                fontSize: 9, color: AppTheme.textTertiary));
                      },
                    ),
                  ),
                ),
                borderData: FlBorderData(show: false),
                minX: 0,
                maxX: (entries.length - 1).toDouble(),
                minY: 0,
                maxY: safeMax * 1.2,
                lineBarsData: [
                  LineChartBarData(
                    spots: entries.asMap().entries.map((e) {
                      return FlSpot(e.key.toDouble(), e.value.value);
                    }).toList(),
                    isCurved: true,
                    color: AppTheme.primaryColor,
                    barWidth: 2.5,
                    dotData: FlDotData(
                      show: true,
                      getDotPainter: (spot, percent, barData, index) =>
                          FlDotCirclePainter(
                        radius: 3,
                        color: AppTheme.primaryColor,
                        strokeWidth: 1.5,
                        strokeColor: AppTheme.surface0,
                      ),
                    ),
                    belowBarData: BarAreaData(
                      show: true,
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          AppTheme.primaryColor.withAlpha(40),
                          AppTheme.primaryColor.withAlpha(5),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDivisiChart() {
    if (_divisiCount.isEmpty) return const SizedBox.shrink();

    final colors = [
      AppTheme.primaryColor,
      AppTheme.successColor,
      AppTheme.accentGold,
      const Color(0xFFA78BFA),
      AppTheme.dangerColor,
      const Color(0xFF06B6D4),
      const Color(0xFFF97316),
    ];

    final entries = _divisiCount.entries.toList();
    final total = entries.fold<int>(0, (sum, e) => sum + e.value);

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: AppDecorations.glassCard(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 4,
                height: 20,
                decoration: BoxDecoration(
                  color: AppTheme.successColor,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(width: 10),
              Text('Distribusi Divisi',
                  style: GoogleFonts.spaceGrotesk(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.textPrimary,
                  )),
            ],
          ),
          const SizedBox(height: 20),
          SizedBox(
            height: 160,
            child: PieChart(
              PieChartData(
                sectionsSpace: 2,
                centerSpaceRadius: 35,
                sections: entries.asMap().entries.map((e) {
                  final color = colors[e.key % colors.length];
                  final pct = total > 0
                      ? (e.value.value / total * 100).toStringAsFixed(0)
                      : '0';
                  return PieChartSectionData(
                    value: e.value.value.toDouble(),
                    color: color,
                    radius: 30,
                    title: '$pct%',
                    titleStyle: GoogleFonts.spaceGrotesk(
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        color: Colors.white),
                  );
                }).toList(),
              ),
            ),
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 12,
            runSpacing: 6,
            children: entries.asMap().entries.map((e) {
              final color = colors[e.key % colors.length];
              return Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 8,
                    height: 8,
                    decoration:
                        BoxDecoration(color: color, shape: BoxShape.circle),
                  ),
                  const SizedBox(width: 4),
                  Text('${e.value.key} (${e.value.value})',
                      style: GoogleFonts.plusJakartaSans(
                          fontSize: 10, color: AppTheme.textSecondary)),
                ],
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildRecentActivities(bool isMobile) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(isMobile ? 16 : 20),
      decoration: AppDecorations.glassCard(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 4,
                height: 20,
                decoration: BoxDecoration(
                  color: const Color(0xFFA78BFA),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(width: 10),
              Text('Aktivitas Terbaru',
                  style: GoogleFonts.spaceGrotesk(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.textPrimary,
                  )),
            ],
          ),
          const SizedBox(height: 14),
          if (_recentGaji.isEmpty)
            Padding(
              padding: const EdgeInsets.all(20),
              child: Center(
                child: Text('Belum ada aktivitas',
                    style: GoogleFonts.plusJakartaSans(
                        fontSize: 12, color: AppTheme.textTertiary)),
              ),
            )
          else
            ..._recentGaji.map((g) => Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: AppTheme.successColor.withAlpha(15),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Icon(Icons.payments_rounded,
                            size: 16, color: AppTheme.successColor),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(g.idGaji,
                                style: GoogleFonts.plusJakartaSans(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    color: AppTheme.textPrimary)),
                            Text(
                              '${g.namaKaryawan ?? g.idKaryawan} - ${_formatDate(g.tanggal)}',
                              style: GoogleFonts.plusJakartaSans(
                                  fontSize: 11, color: AppTheme.textTertiary),
                            ),
                          ],
                        ),
                      ),
                      Text(_currFmt.format(g.gajiBersih),
                          style: GoogleFonts.spaceGrotesk(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: AppTheme.successColor)),
                    ],
                  ),
                )),
        ],
      ),
    );
  }

  String _formatDate(String date) {
    try {
      return DateFormat('dd MMM yyyy').format(DateTime.parse(date));
    } catch (_) {
      return date;
    }
  }
}
