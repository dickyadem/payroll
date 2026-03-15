class PaginatedResponse<T> {
  final int page;
  final int? next;
  final int? prev;
  final int numberOfPage;
  final int total;
  final List<T> results;

  PaginatedResponse({
    required this.page,
    this.next,
    this.prev,
    required this.numberOfPage,
    required this.total,
    required this.results,
  });

  factory PaginatedResponse.fromJson(
    Map<String, dynamic> json,
    T Function(Map<String, dynamic>) fromJsonT,
  ) {
    return PaginatedResponse(
      page: _toInt(json['page']) ?? 1,
      next: _toInt(json['next']),
      prev: _toInt(json['prev']),
      numberOfPage: _toInt(json['numberOfPage']) ?? 1,
      total: _toInt(json['total']) ?? 0,
      results: (json['results'] as List? ?? [])
          .map((e) => fromJsonT(e as Map<String, dynamic>))
          .toList(),
    );
  }

  static int? _toInt(dynamic v) {
    if (v == null) return null;
    if (v is int) return v;
    if (v is double) return v.toInt();
    if (v is String) return int.tryParse(v);
    return null;
  }
}
