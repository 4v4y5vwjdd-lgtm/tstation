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

  /// 后端返回：当前搜索条件下是否至少有一条带地址的订单（用于控制地图按钮显示）
  final bool? hasOrdersWithAddress;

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
    this.hasOrdersWithAddress,
  });

  static PaginatedData<T> fromDealResponse<T>(Map<String, dynamic> pagination, T data) {
    final raw = pagination['has_orders_with_address'];
    final hasOrdersWithAddress = raw is bool
        ? raw
        : (raw is int ? raw > 0 : null);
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
        lastPage: pagination['last_page'],
        hasOrdersWithAddress: hasOrdersWithAddress);
  }

  bool hasNextPage() => nextPageUrl != null;
}
