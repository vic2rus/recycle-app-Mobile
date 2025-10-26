import 'package:recycler_app_mobile/core/network/api_client.dart';
import 'package:recycler_app_mobile/core/network/api_endpoints.dart';
import '../models/redemption_transaction.dart';

/// Paginated page model for transactions
class TransactionsPage {
  final List<RedemptionTransaction> items;
  final int currentPage;
  final int lastPage;
  final int perPage;
  final int total;

  const TransactionsPage({
    required this.items,
    required this.currentPage,
    required this.lastPage,
    required this.perPage,
    required this.total,
  });

  bool get hasMore => currentPage < lastPage;
}

abstract class TransactionsRemoteDataSource {
  Future<TransactionsPage> getTransactions({int perPage = 15, int page = 1});
}

class TransactionsRemoteDataSourceImpl implements TransactionsRemoteDataSource {
  final ApiClient _apiClient;
  const TransactionsRemoteDataSourceImpl(this._apiClient);

  @override
  Future<TransactionsPage> getTransactions({int perPage = 15, int page = 1}) async {
    final res = await _apiClient.get(
      ApiEndpoints.customerTransactions,
      queryParameters: {
        'per_page': perPage,
        'page': page,
      },
    );

    // Accept both shapes:
    // { data: { transactions: [ ... ] }, meta: { pagination: { ... } } }
    // { data: [ ... ], meta: { pagination: { ... } } }
    final dynamic dataNode = res['data'];
    final List<dynamic> rawList = dataNode is List
        ? dataNode
        : (dataNode is Map<String, dynamic>
            ? (dataNode['transactions'] as List<dynamic>? ??
                dataNode['items'] as List<dynamic>? ??
                [])
            : []);

    final items = rawList
        .map((e) => RedemptionTransaction.fromJson(e as Map<String, dynamic>))
        .toList();

    final dynamic metaNode = res['meta'];
    final dynamic paginationNode = metaNode is Map<String, dynamic>
        ? (metaNode['pagination'] ?? metaNode)
        : null;

    int currentPage = page;
    int lastPage = page;
    int totalItems = items.length;
    int perPageValue = perPage;

    if (paginationNode is Map<String, dynamic>) {
      currentPage = _asInt(paginationNode['current_page'], fallback: page);
      lastPage = _asInt(paginationNode['last_page'], fallback: page);
      totalItems = _asInt(paginationNode['total'], fallback: items.length);
      perPageValue = _asInt(paginationNode['per_page'], fallback: perPage);
    }

    return TransactionsPage(
      items: items,
      currentPage: currentPage,
      lastPage: lastPage,
      perPage: perPageValue,
      total: totalItems,
    );
  }

  int _asInt(dynamic v, {required int fallback}) {
    if (v is int) return v;
    if (v is double) return v.round();
    if (v is String) return int.tryParse(v) ?? fallback;
    return fallback;
  }
}