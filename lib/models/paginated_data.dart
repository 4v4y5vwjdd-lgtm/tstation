class PaginatedData<T> {
  final T data;
  final Uri firstPageUrl;
  final Uri lastPageUrl;
  final Uri? prevPageUrl;
  final Uri? nextPageUrl;
  final int? from;
  final int? to;
  final int total;
  final int currentPage;
  final int lastPage;

  /// Handle paginated data from API
  PaginatedData({
    required this.data,
    required this.firstPageUrl,
    required this.lastPageUrl,
    this.prevPageUrl,
    this.nextPageUrl,
    this.from,
    this.to,
    required this.total,
    required this.currentPage,
    required this.lastPage,
  });

  static PaginatedData<T> fromDealResponse<T>(Map<String, dynamic> pagination, T data) {
    return PaginatedData(
        data: data,
        firstPageUrl: Uri.parse(pagination['first_page_url']),
        lastPageUrl: Uri.parse(pagination['last_page_url']),
        prevPageUrl: Uri.tryParse(pagination['prev_page_url'] ?? '::Not valid URI::'),
        nextPageUrl: Uri.tryParse(pagination['next_page_url'] ?? '::Not valid URI::'),
        from: pagination['from'],
        to: pagination['to'],
        total: pagination['total'],
        currentPage: pagination['current_page'],
        lastPage: pagination['last_page']);
  }

  bool hasNextPage() => nextPageUrl != null;
}
