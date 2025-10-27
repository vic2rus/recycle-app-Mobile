import 'package:recycler_app_mobile/core/network/api_client.dart';
import 'package:recycler_app_mobile/core/network/api_endpoints.dart';
import '../models/bank.dart';
import '../models/bank_account.dart';

abstract class BankAccountsRemoteDataSource {
  Future<List<Bank>> getBanks();
  Future<String> resolveAccount({required String bankCode, required String accountNumber});
  Future<BankAccount> createAccount({
    required String bankCode,
    required String bankName,
    required String accountNumber,
    required String accountName,
  });
  Future<List<BankAccount>> getCustomerAccounts();
  Future<void> deleteAccount(int id);
}

class BankAccountsRemoteDataSourceImpl implements BankAccountsRemoteDataSource {
  final ApiClient apiClient;

  BankAccountsRemoteDataSourceImpl(this.apiClient);

  @override
  Future<List<Bank>> getBanks() async {
    final res = await apiClient.get(ApiEndpoints.customerBanks);
    dynamic data = res['data'];
    // Some APIs nest data under data.data
    if (data is Map && data.containsKey('data')) {
      data = data['data'];
    }
    if (data is List) {
      return data.map((e) => Bank.fromJson(e as Map<String, dynamic>)).toList();
    }
    // Fallback for unexpected shapes
    final list = (res['banks'] ?? res['data'] ?? []) as List<dynamic>;
    return list.map((e) => Bank.fromJson(e as Map<String, dynamic>)).toList();
  }

  @override
  Future<List<BankAccount>> getCustomerAccounts() async {
    final res = await apiClient.get(ApiEndpoints.customerBankAccounts);
    // Expected shape: { success, message, data: { accounts: [...] }, meta }
    dynamic data = res['data'];
    if (data is Map && data.containsKey('data')) {
      data = data['data'];
    }
    final accounts = (data is Map && data['accounts'] is List)
        ? (data['accounts'] as List)
        : (res['accounts'] as List?) ?? const [];
    return accounts
        .map((e) => BankAccount.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<String> resolveAccount({required String bankCode, required String accountNumber}) async {
    final body = {
      'bank_code': bankCode,
      'account_number': accountNumber,
    };
    final res = await apiClient.post(
      ApiEndpoints.customerBankAccountsResolve,
      data: body,
    );
    dynamic data = res['data'];
    if (data is Map && data.containsKey('data')) {
      data = data['data'];
    }
    if (data is Map && data.containsKey('account_name')) {
      return data['account_name']?.toString() ?? '';
    }
    // Alternate keys
    return (res['account_name'] ?? '').toString();
  }

  @override
  Future<BankAccount> createAccount({
    required String bankCode,
    required String bankName,
    required String accountNumber,
    required String accountName,
  }) async {
    final body = {
      'bank_code': bankCode,
      'bank_name': bankName,
      'account_number': accountNumber,
      'account_name': accountName,
    };
    final res = await apiClient.post(
      ApiEndpoints.customerBankAccounts,
      data: body,
    );
    dynamic data = res['data'];
    if (data is Map && data.containsKey('data')) {
      data = data['data'];
    }
    if (data is Map<String, dynamic>) {
      return BankAccount.fromJson(data);
    }
    return BankAccount(
      bankName: bankName,
      bankCode: bankCode,
      accountNumber: accountNumber,
      accountName: accountName,
    );
  }

  @override
  Future<void> deleteAccount(int id) async {
    await apiClient.delete('${ApiEndpoints.customerBankAccounts}/$id');
  }
}