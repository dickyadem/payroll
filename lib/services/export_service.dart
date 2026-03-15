import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'package:open_file/open_file.dart';
import 'api_service.dart';

class ExportService {
  final ApiService _api = ApiService();

  Future<String> _saveAndOpen(List<int> bytes, String filename) async {
    final dir = await getApplicationDocumentsDirectory();
    final file = File('${dir.path}/$filename');
    await file.writeAsBytes(bytes);
    await OpenFile.open(file.path);
    return file.path;
  }

  Future<String> exportGaji() async {
    final r = await _api.downloadExcel('/gaji/gaji-excel');
    return _saveAndOpen(r.data, 'laporan_gaji.xlsx');
  }

  Future<String> exportSlipAll() async {
    final r = await _api.downloadExcel('/gaji/slip-excel');
    return _saveAndOpen(r.data, 'slip_gaji_all.xlsx');
  }

  Future<String> exportSlipById(String idGaji) async {
    final r = await _api.downloadExcel('/gaji/$idGaji/slip-excel');
    return _saveAndOpen(r.data, 'slip_$idGaji.xlsx');
  }

  Future<String> exportReportPeriod(
      String startDate, String endDate, String terms) async {
    final r = await _api.downloadExcel('/gaji/report-period-excel', data: {
      'startDate': startDate,
      'endDate': endDate,
      'terms': terms,
    });
    return _saveAndOpen(r.data, 'laporan_period.xlsx');
  }

  Future<String> exportPph() async {
    final r = await _api.downloadExcel('/gaji/pph-excel');
    return _saveAndOpen(r.data, 'laporan_pph.xlsx');
  }

  Future<String> exportPphPeriod(
      String startDate, String endDate, String terms) async {
    final r = await _api.downloadExcel('/gaji/reportPph-period-excel', data: {
      'startDate': startDate,
      'endDate': endDate,
      'terms': terms,
    });
    return _saveAndOpen(r.data, 'laporan_pph_period.xlsx');
  }

  Future<String> exportBpjs() async {
    final r = await _api.downloadExcel('/gaji/bpjs-excel');
    return _saveAndOpen(r.data, 'laporan_bpjs.xlsx');
  }

  Future<String> exportBpjsPeriod(
      String startDate, String endDate, String terms) async {
    final r = await _api.downloadExcel('/gaji/reportBpjs-period-excel', data: {
      'startDate': startDate,
      'endDate': endDate,
      'terms': terms,
    });
    return _saveAndOpen(r.data, 'laporan_bpjs_period.xlsx');
  }
}
