import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../config/app_theme.dart';
import '../../models/gaji_model.dart';
import '../../providers/data_provider.dart';
import '../../services/export_service.dart';
import '../../widgets/app_scaffold.dart';
import '../../widgets/data_table_view.dart';
import '../../widgets/form_dialog.dart';
import 'gaji_detail_screen.dart';

final _currencyFmt =
    NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0);

class GajiScreen extends StatefulWidget {
  const GajiScreen({super.key});

  @override
  State<GajiScreen> createState() => _GajiScreenState();
}

class _GajiScreenState extends State<GajiScreen> {
  final _exportService = ExportService();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<DataProvider<GajiModel>>().loadData();
    });
  }

  void _showSnack(String msg, {bool error = false}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(msg),
      backgroundColor: error ? AppTheme.dangerColor : AppTheme.successColor,
    ));
  }

  @override
  Widget build(BuildContext context) {
    final prov = context.watch<DataProvider<GajiModel>>();

    return AppScaffold(
      title: 'Data Gaji',
      actions: [
        IconButton(
          icon: const Icon(Icons.file_download),
          tooltip: 'Export Excel',
          onPressed: () async {
            try {
              await _exportService.exportGaji();
              _showSnack('File Excel berhasil diexport');
            } catch (e) {
              _showSnack('Gagal export: $e', error: true);
            }
          },
        ),
      ],
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          final result = await Navigator.pushNamed(context, '/penggajian-input');
          if (result == true) {
            if (!mounted) return;
            context.read<DataProvider<GajiModel>>().loadData();
          }
        },
        icon: const Icon(Icons.add_rounded),
        label: const Text('Input Gaji'),
      ),
      body: DataTableView(
        columns: const [
          DataColumn(label: Text('ID Gaji')),
          DataColumn(label: Text('Tanggal')),
          DataColumn(label: Text('Karyawan')),
          DataColumn(label: Text('Total Pendapatan')),
          DataColumn(label: Text('Total Potongan')),
          DataColumn(label: Text('Gaji Bersih')),
          DataColumn(label: Text('Aksi')),
        ],
        rows: prov.items
            .map((g) => DataRow(cells: [
                  DataCell(Text(g.idGaji)),
                  DataCell(Text(_formatDate(g.tanggal))),
                  DataCell(Text(g.namaKaryawan ?? g.idKaryawan)),
                  DataCell(Text(_currencyFmt.format(g.totalPendapatan))),
                  DataCell(Text(_currencyFmt.format(g.totalPotongan))),
                  DataCell(Text(
                    _currencyFmt.format(g.gajiBersih),
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  )),
                  DataCell(Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.visibility,
                            color: AppTheme.primaryColor, size: 20),
                        tooltip: 'Detail',
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) =>
                                  GajiDetailScreen(idGaji: g.idGaji),
                            ),
                          );
                        },
                      ),
                      IconButton(
                        icon: const Icon(Icons.receipt_long,
                            color: AppTheme.successColor, size: 20),
                        tooltip: 'Export Slip',
                        onPressed: () async {
                          try {
                            await _exportService.exportSlipById(g.idGaji);
                            _showSnack('Slip berhasil diexport');
                          } catch (e) {
                            _showSnack('Gagal export slip', error: true);
                          }
                        },
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete,
                            color: AppTheme.dangerColor, size: 20),
                        onPressed: () async {
                          final ok = await showConfirmDialog(
                            context: context,
                            title: 'Hapus Gaji',
                            message: 'Hapus data gaji ${g.idGaji}?',
                          );
                          if (ok == true && mounted) {
                            prov.deleteItem(g.idGaji);
                          }
                        },
                      ),
                    ],
                  )),
                ]))
            .toList(),
        page: prov.page,
        totalPages: prov.totalPages,
        total: prov.total,
        isLoading: prov.isLoading,
        error: prov.error,
        onNext: prov.nextPage,
        onPrev: prov.prevPage,
        onRefresh: () => prov.loadData(),
        onSearch: (s) => prov.search(s),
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
