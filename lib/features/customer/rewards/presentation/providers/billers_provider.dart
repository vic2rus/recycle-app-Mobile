import 'package:flutter/foundation.dart';
import 'package:recycler_app_mobile/features/customer/rewards/data/datasources/billers_remote_datasource.dart';
import 'package:recycler_app_mobile/features/customer/rewards/data/models/biller_model.dart';

class BillersProvider extends ChangeNotifier {
  final BillersRemoteDataSource remote;
  BillersProvider({required this.remote});

  List<Biller> _billers = [];
  List<Biller> get billers => _billers;

  String? _selectedCode;
  String? get selectedCode => _selectedCode;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  String? _error;
  String? get error => _error;

  // Payment state
  bool _isPaying = false;
  bool get isPaying => _isPaying;

  String? _paymentError;
  String? get paymentError => _paymentError;

  // Points cap (rate) state
  bool _isCapLoading = false;
  bool get isCapLoading => _isCapLoading;

  String? _capError;
  String? get capError => _capError;

  int? _nairaPerPoint;
  int? get nairaPerPoint => _nairaPerPoint;

  // Minimum redeemable points threshold loaded from points cap
  int? _minRedeemBalance;
  int? get minRedeemBalance => _minRedeemBalance;

  Future<void> loadBillers(
      {String category = 'AIRTIME',
      String country = 'NG',
      bool forceRefresh = false}) async {
    if (_billers.isNotEmpty && !forceRefresh) return;
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      final list =
          await remote.getBillers(category: category, country: country);
      _billers = list;
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadPointsCap() async {
    _isCapLoading = true;
    _capError = null;
    notifyListeners();
    try {
      final cap = await remote.getPointsCap();
      final dynamic rateDyn = cap['naira_per_point'];
      int? parsedRate;
      if (rateDyn is int) {
        parsedRate = rateDyn;
      } else if (rateDyn is double) {
        parsedRate = rateDyn.round();
      } else if (rateDyn is String) {
        parsedRate = int.tryParse(rateDyn);
      }
      _nairaPerPoint = parsedRate; // may be null; caller should guard

      // Attempt to parse minimum redeemable points from various possible keys
      final dynamic minDyn = cap['min_redeem_points'] ??
          cap['min_points'] ??
          cap['min_redeem_balance'] ??
          cap['min_balance'] ??
          cap['minimum_points'];

      int? parsedMin;
      if (minDyn is int) {
        parsedMin = minDyn;
      } else if (minDyn is double) {
        parsedMin = minDyn.round();
      } else if (minDyn is String) {
        parsedMin = int.tryParse(minDyn);
      }
      _minRedeemBalance = parsedMin;
    } catch (e) {
      _capError = e.toString();
    } finally {
      _isCapLoading = false;
      notifyListeners();
    }
  }

  void select(String? billerCode) {
    _selectedCode = billerCode;
    notifyListeners();
  }

  void clearSelection() {
    _selectedCode = null;
    notifyListeners();
  }

  /// Fetch the first biller item and initiate payment.
  Future<Map<String, dynamic>?> fetchFirstItemAndPay({
    required String billerCode,
    required int points,
    required String country,
    required String customer,
    required String source,
    String reference = '',
    Map<String, dynamic>? meta,
    String? password,
  }) async {
    _isPaying = true;
    _paymentError = null;
    notifyListeners();
    try {
      final items = await remote.getBillerItems(billerCode: billerCode);
      if (items.isEmpty) {
        debugPrint('Billers Providers: No biller items available for $billerCode');
        throw Exception('No biller items available for $billerCode');
      }

      final first = items.first;
      final dynamic codeCandidate = first['item_code'] ?? first['code'] ?? first['id'];
      final String itemCode = codeCandidate is String ? codeCandidate : codeCandidate?.toString() ?? '';
      if (itemCode.isEmpty) {
        debugPrint('Billers Providers: Invalid item code for $billerCode');
        throw Exception('Invalid item code for $billerCode');
      }

      final res = await remote.payBillerItem(
        billerCode: billerCode,
        itemCode: itemCode,
        points: points,
        country: country,
        customer: customer,
        source: source,
        reference: reference,
        meta: meta,
        password: password,
      );
      if (kDebugMode) debugPrint('Billers Providers: Payment response: $res');
      return res;
    } catch (e) {
      _paymentError = e.toString();
      if (kDebugMode) debugPrint('Billers Providers: Payment error: $_paymentError');
      rethrow;
    } finally {
      _isPaying = false;
      notifyListeners();
    }
  }

  /// Pay a specific biller item directly (for data plans where user selects specific plan).
  Future<Map<String, dynamic>?> payBillerItemDirectly({
    required String billerCode,
    required String itemCode,
    required int points,
    required String country,
    required String customer,
    required String source,
    String reference = '',
    Map<String, dynamic>? meta,
    String? password,
  }) async {
    _isPaying = true;
    _paymentError = null;
    notifyListeners();
    try {
      final res = await remote.payBillerItem(
        billerCode: billerCode,
        itemCode: itemCode,
        points: points,
        country: country,
        customer: customer,
        source: source,
        reference: reference,
        meta: meta,
        password: password,
      );
      if (kDebugMode) debugPrint('Billers Providers: Direct payment response: $res');
      return res;
    } catch (e) {
      _paymentError = e.toString();
      if (kDebugMode) debugPrint('Billers Providers: Direct payment error: $_paymentError');
      rethrow;
    } finally {
      _isPaying = false;
      notifyListeners();
    }
  }

  /// Validate customer information for a specific item (e.g., meter number).
  Future<Map<String, dynamic>> validateItemCustomer({
    required String itemCode,
    required Map<String, dynamic> query,
  }) async {
    try {
      final res = await remote.validateItemCustomer(
        itemCode: itemCode,
        query: query,
      );
      if (kDebugMode) debugPrint('Billers Providers: Validation response: $res');
      return res;
    } catch (e) {
      if (kDebugMode) debugPrint('Billers Providers: Validation error: $e');
      rethrow;
    }
  }
}
