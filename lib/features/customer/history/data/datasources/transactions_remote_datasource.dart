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
  Future<TransactionsPage> getTransactions({int perPage = 15, int page = 1, String? bucket});
  Future<RedemptionTransaction> initiateTransfer({
    required int points,
    required int accountId,
    required String narration,
    required String idempotencyKey,
    required String debitCurrency,
    required String beneficiaryName,
    required String password,
    String? callbackUrl,
    Map<String, dynamic>? meta,
  });
}

class TransactionsRemoteDataSourceImpl implements TransactionsRemoteDataSource {
  final ApiClient _apiClient;
  const TransactionsRemoteDataSourceImpl(this._apiClient);

  @override
  Future<TransactionsPage> getTransactions({int perPage = 15, int page = 1, String? bucket}) async {
    final queryParameters = {
      'per_page': perPage,
      'page': page,
      if (bucket != null) 'bucket': bucket,
    };
    final res = await _apiClient.get(
      ApiEndpoints.customerTransactions,
      queryParameters: queryParameters,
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

  @override
  Future<RedemptionTransaction> initiateTransfer({
    required int points,
    required int accountId,
    required String narration,
    required String idempotencyKey,
    required String debitCurrency,
    required String beneficiaryName,
    required String password,
    String? callbackUrl,
    Map<String, dynamic>? meta,
  }) async {
    final body = <String, dynamic>{
      'points': points,
      'account_id': accountId,
      'narration': narration,
      'idempotency_key': idempotencyKey,
      'debit_currency': debitCurrency,
      'beneficiary_name': beneficiaryName,
      'password': password,
    };
    if (callbackUrl != null && callbackUrl.isNotEmpty) {
      body['callback_url'] = callbackUrl;
    }
    if (meta != null && meta.isNotEmpty) {
      body['meta'] = meta;
    }

    final res = await _apiClient.post(
      ApiEndpoints.customerRedemptionsTransfer,
      data: body,
    );

    // Expected response shape in current_task.md:
    // { success, message, data: { ledger_id, reference, transfer: { status, data: { amount, bank_name, account_number, created_at, status } } } }
    dynamic dataNode = res['data'];
    if (dataNode is Map && dataNode.containsKey('data')) {
      dataNode = dataNode['data'];
    }

    final transferNode = (dataNode is Map)
        ? (dataNode['transfer'] as Map<String, dynamic>?)
        : null;
    final transferData = transferNode != null
        ? (transferNode['data'] as Map<String, dynamic>?)
        : null;

    final num amount = _parseAmount((transferData?['amount'] ?? 0));
    final String bankName =
        (transferData?['bank_name']?.toString() ?? 'Bank').trim();
    final String? accountNumber = transferData?['account_number']?.toString();
    final String? accountName = transferData?['full_name']?.toString();
    final String rawDate = transferData?['created_at']?.toString() ??
        ((dataNode is Map) ? (dataNode['created_at']?.toString()) : null) ??
        '';
    final DateTime date = DateTime.tryParse(rawDate) ?? DateTime.now();
    final String? status = transferData?['status']?.toString() ??
        transferNode?['status']?.toString();

    return RedemptionTransaction(
      itemName: 'Bank Transfer',
      amount: amount,
      points: points,
      date: date,
      code: accountNumber,
      status: status,
      type: 'transfer',
      accountName: accountName,
      bankName: bankName,
    );
  }

  num _parseAmount(dynamic v) {
    if (v is num) return v;
    if (v is String) return num.tryParse(v) ?? 0;
    return 0;
  }
}
