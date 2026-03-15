import 'package:flutter/material.dart';
import 'package:dio/dio.dart';
import '../services/crud_service.dart';

class DataProvider<T> extends ChangeNotifier {
  final CrudService<T> service;

  DataProvider(this.service);

  List<T> _items = [];
  T? _selectedItem;
  int _page = 1;
  int _totalPages = 1;
  int _total = 0;
  bool _isLoading = false;
  String? _error;
  String _searchTerms = '';

  List<T> get items => _items;
  T? get selectedItem => _selectedItem;
  int get page => _page;
  int get totalPages => _totalPages;
  int get total => _total;
  bool get isLoading => _isLoading;
  String? get error => _error;
  String get searchTerms => _searchTerms;

  Future<void> loadData({int? page, String? terms}) async {
    _isLoading = true;
    _error = null;
    if (terms != null) _searchTerms = terms;
    if (page != null) _page = page;
    notifyListeners();

    try {
      final response = await service.list(page: _page, terms: _searchTerms);
      _items = response.results;
      _page = response.page;
      _totalPages = response.numberOfPage;
      _total = response.total;
    } on ApiException catch (e) {
      _error = e.message;
      debugPrint('[DataProvider] ApiException: ${e.statusCode} ${e.message}');
    } on DioException catch (e) {
      _error = e.response?.data?['error'] ?? 'Gagal memuat data';
      debugPrint('[DataProvider] DioException: ${e.response?.statusCode} ${e.message}');
    } catch (e) {
      _error = e.toString();
      debugPrint('[DataProvider] Error: $e');
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<T?> getDetail(String id) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _selectedItem = await service.get(id);
    } on ApiException catch (e) {
      _error = e.message;
    } on DioException catch (e) {
      _error = e.response?.data?['error'] ?? 'Gagal memuat detail';
    } catch (e) {
      _error = e.toString();
    }

    _isLoading = false;
    notifyListeners();
    return _selectedItem;
  }

  Future<String?> create(Map<String, dynamic> data) async {
    try {
      final result = await service.create(data);
      if (result['success'] == true || result['error'] == null) {
        await loadData();
        return null;
      }
      return result['error'] ?? 'Gagal menambahkan data';
    } on DioException catch (e) {
      return _extractError(e);
    }
  }

  Future<String?> update(String id, Map<String, dynamic> data) async {
    try {
      final result = await service.update(id, data);
      if (result['success'] == true || result['error'] == null) {
        await loadData();
        return null;
      }
      return result['error'] ?? 'Gagal mengubah data';
    } on DioException catch (e) {
      return _extractError(e);
    }
  }

  Future<String?> deleteItem(String id) async {
    try {
      final result = await service.delete(id);
      if (result['success'] == true || result['error'] == null) {
        await loadData();
        return null;
      }
      return result['error'] ?? 'Gagal menghapus data';
    } on DioException catch (e) {
      return _extractError(e);
    }
  }

  void search(String terms) {
    _searchTerms = terms;
    loadData(page: 1, terms: terms);
  }

  void nextPage() {
    if (_page < _totalPages) loadData(page: _page + 1);
  }

  void prevPage() {
    if (_page > 1) loadData(page: _page - 1);
  }

  String _extractError(DioException e) {
    final data = e.response?.data;
    if (data is Map) {
      if (data['errors'] is List) {
        return (data['errors'] as List).map((e) => e['msg']).join(', ');
      }
      return data['error'] ?? data['message'] ?? 'Terjadi kesalahan';
    }
    return 'Koneksi ke server gagal';
  }
}
