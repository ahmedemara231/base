/// Transport metadata shared by JSON reads, pagination and recovery.
class ResponseMetadata {
  const ResponseMetadata({
    this.statusCode,
    this.headers = const {},
    this.page,
    this.perPage,
    this.totalCount,
    this.totalPages,
    this.nextPage,
    this.previousPage,
  });

  factory ResponseMetadata.fromHeaders(
    int? statusCode,
    Map<String, List<String>> headers,
  ) {
    final normalized = Map<String, String>.unmodifiable({
      for (final entry in headers.entries)
        entry.key.toLowerCase(): entry.value.join(', '),
    });
    int? integer(String name) {
      final raw = normalized[name];
      if (raw == null) return null;
      final value = int.tryParse(raw);
      if (value == null || value < 0) {
        throw const FormatException('Invalid response pagination.');
      }
      return value;
    }

    final page = integer('x-page');
    final perPage = integer('x-per-page');
    final pages = integer('x-total-pages');
    final count = integer('x-total-count');
    final next = integer('x-next-page');
    final previous = integer('x-previous-page');
    final required = [page, perPage, pages, count];
    if (required.any((value) => value != null) &&
        required.any((value) => value == null)) {
      throw const FormatException('Incomplete response pagination.');
    }
    if ((page != null && page < 1) ||
        (perPage != null && perPage < 1) ||
        (pages != null && pages < 1) ||
        (next != null && (page == null || next != page + 1)) ||
        (page != null && pages != null && page > pages) ||
        (next != null && pages != null && next > pages) ||
        (previous != null &&
            (previous < 1 || page == null || previous != page - 1))) {
      throw const FormatException('Invalid response pagination.');
    }
    return ResponseMetadata(
      statusCode: statusCode,
      headers: normalized,
      page: page,
      perPage: perPage,
      totalCount: count,
      totalPages: pages,
      nextPage: next,
      previousPage: previous,
    );
  }

  final int? statusCode, page, perPage, totalCount, totalPages;
  final int? nextPage, previousPage;
  final Map<String, String> headers;
  bool get isPaginated => page != null;

  /// Existing typed page loaders use one internal mapping, independent of
  /// the HTTP array representation. Totals always originate from headers.
  Map<String, dynamic> collection(List<dynamic> items) {
    if (page == null ||
        perPage == null ||
        totalCount == null ||
        totalPages == null) {
      throw const FormatException('Incomplete response pagination.');
    }
    return {
      'results': items,
      'count': totalCount,
      'page': page,
      'per_page': perPage,
      'total_pages': totalPages,
      'next': nextPage == null ? null : '?page=$nextPage',
      'previous': previousPage == null ? null : '?page=$previousPage',
    };
  }
}
