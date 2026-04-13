import 'package:flutter/material.dart';
import 'package:recycler_app_mobile/core/network/api_client.dart';
import 'package:recycler_app_mobile/core/network/api_endpoints.dart';
import 'package:recycler_app_mobile/core/network/network_exceptions.dart';
import 'package:recycler_app_mobile/features/customer/rewards/data/models/biller_model.dart';

abstract class BillersRemoteDataSource {
  Future<List<Biller>> getBillers({required String category, required String country});

  /// Fetch items for a given biller code (e.g., AT099 for MTN airtime).
  Future<List<Map<String, dynamic>>> getBillerItems({required String billerCode});

  /// Validate customer identifier for a given item (e.g., meter number).
  Future<Map<String, dynamic>> validateItemCustomer({
    required String itemCode,
    required Map<String, dynamic> query,
  });

  /// Pay a specific biller item.
  Future<Map<String, dynamic>> payBillerItem({
    required String billerCode,
    required String itemCode,
    required int points,
    required String country,
    required String customer,
    required String source,
    String reference = '',
    Map<String, dynamic>? meta,
    String? password,
  });

  /// Get daily points cap object (used for naira-per-point conversion).
  Future<Map<String, dynamic>> getPointsCap();
}

class BillersRemoteDataSourceImpl implements BillersRemoteDataSource {
  final ApiClient apiClient;
  BillersRemoteDataSourceImpl(this.apiClient);

  @override
  Future<List<Biller>> getBillers({required String category, required String country}) async {
    try {
      final res = await apiClient.get(
        ApiEndpoints.customerBillers,
        queryParameters: {
          'category': category,
          'country': country,
        },
      );

      // Expected shape: { data: { status, message, data: [ ... ] } }
      final dynamic outerData = res['data'];
      final List<dynamic> list = outerData is Map<String, dynamic>
          ? (outerData['data'] as List<dynamic>? ?? const [])
          : (outerData is List<dynamic> ? outerData : const []);

      return list.map((e) => Biller.fromJson(e as Map<String, dynamic>)).toList();
    } on NetworkException {
      rethrow;
    } catch (e) {
      throw NetworkException(
        message: 'Failed to parse billers: $e',
        type: NetworkExceptionType.parsing,
      );
    }
  }

  @override
  Future<List<Map<String, dynamic>>> getBillerItems({required String billerCode}) async {
    try {
      final res = await apiClient.get(
        ApiEndpoints.customerBillerItemsFor(billerCode),
      );

      // Expected shape similar to billers: { data: { data: [ ... ] } }
      final dynamic outerData = res['data'];
      final List<dynamic> list = outerData is Map<String, dynamic>
          ? (outerData['data'] as List<dynamic>? ?? const [])
          : (outerData is List<dynamic> ? outerData : const []);

      return list.map((e) => (e as Map<String, dynamic>)).toList();
    } on NetworkException {
      rethrow;
    } catch (e) {
      throw NetworkException(
        message: 'Failed to parse biller items: $e',
        type: NetworkExceptionType.parsing,
      );
    }
  }

  @override
  Future<Map<String, dynamic>> validateItemCustomer({
    required String itemCode,
    required Map<String, dynamic> query,
  }) async {
    try {
      final res = await apiClient.get(
        ApiEndpoints.customerItemValidateFor(itemCode),
        queryParameters: query,
      );
      return res;
    } on NetworkException {
      rethrow;
    } catch (e) {
      throw NetworkException(
        message: 'Failed to validate bill item customer: $e',
        type: NetworkExceptionType.parsing,
      );
    }
  }

  @override
  Future<Map<String, dynamic>> payBillerItem({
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
    try {
      debugPrint('Billers Remote DataSource: Request: $billerCode, $itemCode, $points, $country, $customer, $source, $reference, $meta');
      final res = await apiClient.post(
        ApiEndpoints.customerBillerItemPaymentFor(billerCode, itemCode),
        data: {
          'points': points,
          'country': country,
          'customer': customer,
          'source': source,
          'reference': reference,
          'meta': meta ?? {},
          if (password != null) 'password': password,
        },
      );
      return res;
    } on NetworkException {
      rethrow;
    } catch (e) {
      throw NetworkException(
        message: 'Failed to initiate bill item payment: $e',
        type: NetworkExceptionType.parsing,
      );
    }
  }

  @override
  Future<Map<String, dynamic>> getPointsCap() async {
    try {
      final res = await apiClient.get(ApiEndpoints.customerPointsCap);
      // Expected shape:
      // { success, message, data: { cap: { ... } }, meta }
      final dynamic dataObj = res['data'];
      final Map<String, dynamic> dataMap =
          dataObj is Map<String, dynamic> ? dataObj : <String, dynamic>{};
      final dynamic capObj = dataMap['cap'];
      final Map<String, dynamic> capMap =
          capObj is Map<String, dynamic> ? capObj : <String, dynamic>{};
      return capMap;
    } on NetworkException {
      rethrow;
    } catch (e) {
      throw NetworkException(
        message: 'Failed to fetch points cap: $e',
        type: NetworkExceptionType.parsing,
      );
    }
  }
}