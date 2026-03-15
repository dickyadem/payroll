import '../models/paginated_response.dart';
import 'api_service.dart';

class CrudService<T> {
  final ApiService _api = ApiService();
  final String endpoint;
  final T Function(Map<String, dynamic>) fromJson;

  CrudService({required this.endpoint, required this.fromJson});

  Future<PaginatedResponse<T>> list({int page = 1, String? terms}) async {
    final response = await _api.get(endpoint, queryParams: {
      'page': '$page',
      if (terms != null && terms.isNotEmpty) 'terms': terms,
    });

    final data = response.data;

    // Handle error responses (4xx)
    if (response.statusCode != null && response.statusCode! >= 400) {
      final msg = data is Map
          ? (data['error'] ?? data['message'] ?? 'Error ${response.statusCode}')
          : 'Error ${response.statusCode}';
      throw ApiException(msg.toString(), response.statusCode!);
    }

    // Handle different response formats:
    // Format 1: { page, next, prev, numberOfPage, total, results: [...] }
    // Format 2: { success: true, data: [...] }
    // Format 3: Direct array [...]
    if (data is Map<String, dynamic>) {
      if (data.containsKey('results')) {
        return PaginatedResponse.fromJson(data, fromJson);
      }
      if (data.containsKey('data') && data['data'] is List) {
        return PaginatedResponse<T>(
          page: 1,
          numberOfPage: 1,
          total: (data['data'] as List).length,
          results: (data['data'] as List)
              .map((e) => fromJson(e as Map<String, dynamic>))
              .toList(),
        );
      }
      // Try parsing as paginated anyway
      return PaginatedResponse.fromJson(data, fromJson);
    }

    if (data is List) {
      return PaginatedResponse<T>(
        page: 1,
        numberOfPage: 1,
        total: data.length,
        results: data
            .map((e) => fromJson(e as Map<String, dynamic>))
            .toList(),
      );
    }

    return PaginatedResponse<T>(
      page: 1,
      numberOfPage: 1,
      total: 0,
      results: [],
    );
  }

  Future<T> get(String id) async {
    final response = await _api.get('$endpoint/$id');
    final data = response.data;

    if (response.statusCode != null && response.statusCode! >= 400) {
      final msg = data is Map
          ? (data['error'] ?? data['message'] ?? 'Error')
          : 'Error ${response.statusCode}';
      throw ApiException(msg.toString(), response.statusCode!);
    }

    // Handle { success: true, data: {...} } or direct object
    if (data is Map<String, dynamic>) {
      final item = data['data'] ?? data;
      return fromJson(item is Map<String, dynamic> ? item : data);
    }
    throw ApiException('Format response tidak valid', 0);
  }

  Future<Map<String, dynamic>> create(Map<String, dynamic> body) async {
    final response = await _api.post(endpoint, data: body);
    return _handleMutationResponse(response);
  }

  Future<Map<String, dynamic>> update(
      String id, Map<String, dynamic> body) async {
    final response = await _api.put('$endpoint/$id', data: body);
    return _handleMutationResponse(response);
  }

  Future<Map<String, dynamic>> delete(String id) async {
    final response = await _api.delete('$endpoint/$id');
    return _handleMutationResponse(response);
  }

  Map<String, dynamic> _handleMutationResponse(dynamic response) {
    final data = response.data;
    if (data is Map<String, dynamic>) return data;
    return {'success': response.statusCode == 200 || response.statusCode == 201};
  }

  Future<List<T>> listAll() async {
    final List<T> all = [];
    int page = 1;
    while (true) {
      final response = await list(page: page);
      all.addAll(response.results);
      if (response.next == null) break;
      page = response.next!;
    }
    return all;
  }
}

class ApiException implements Exception {
  final String message;
  final int statusCode;
  ApiException(this.message, this.statusCode);

  @override
  String toString() => message;
}
