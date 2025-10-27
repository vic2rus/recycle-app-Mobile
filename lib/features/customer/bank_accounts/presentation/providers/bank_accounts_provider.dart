import 'package:flutter/material.dart';
// Toasts are handled in the UI layer to avoid async context issues.
import '../../data/datasources/bank_accounts_remote_datasource.dart';
import '../../data/models/bank.dart';
import '../../data/models/bank_account.dart';

class BankAccountsProvider extends ChangeNotifier {
  final BankAccountsRemoteDataSource remote;

  BankAccountsProvider({required this.remote});

  // Banks
  List<Bank> _banks = [];
  bool _isBanksLoading = false;
  List<Bank> get banks => _banks;
  bool get isBanksLoading => _isBanksLoading;

  // Saved accounts (local list for now)
  final List<BankAccount> _accounts = [];
  List<BankAccount> get accounts => List.unmodifiable(_accounts);
  bool _isAccountsLoading = false;
  bool get isAccountsLoading => _isAccountsLoading;

  // Add form state
  Bank? _selectedBank;
  static const int kAccountNumberLength = 10; // NUBAN standard
  String _accountNumber = '';
  String? _resolvedAccountName;
  bool _isResolving = false;
  bool _isSaving = false;
  bool _hasResolutionError = false;

  Bank? get selectedBank => _selectedBank;
  String get accountNumber => _accountNumber;
  String? get resolvedAccountName => _resolvedAccountName;
  bool get isResolving => _isResolving;
  bool get isSaving => _isSaving;
  bool get hasResolutionError => _hasResolutionError;

  Future<void> loadBanks() async {
    if (_banks.isNotEmpty || _isBanksLoading) return;
    _isBanksLoading = true;
    notifyListeners();
    try {
      _banks = await remote.getBanks();
    } catch (e) {
      // Swallow errors here; UI may choose to present a message.
    } finally {
      _isBanksLoading = false;
      notifyListeners();
    }
  }

  void selectBank(Bank? bank) {
    _selectedBank = bank;
    _resolvedAccountName = null;
    notifyListeners();
    _triggerResolveIfReady();
  }

  void updateAccountNumber(String value) {
    final onlyDigits = value.replaceAll(RegExp(r'\D'), '');
    _accountNumber = onlyDigits.length > kAccountNumberLength
        ? onlyDigits.substring(0, kAccountNumberLength)
        : onlyDigits;
    _resolvedAccountName = null;
    _hasResolutionError = false; // Reset error state when account number changes
    notifyListeners();
    _triggerResolveIfReady();
  }

  bool get canSave =>
      _selectedBank != null && _accountNumber.length == kAccountNumberLength && _resolvedAccountName != null && !_isSaving;

  Future<void> _triggerResolveIfReady() async {
    if (_selectedBank == null) return;
    if (_accountNumber.length != kAccountNumberLength) return;
    if (_isResolving) return;
    _isResolving = true;
    _hasResolutionError = false; // Reset error state when starting resolution
    notifyListeners();
    try {
      final name = await remote.resolveAccount(
        bankCode: _selectedBank!.code,
        accountNumber: _accountNumber,
      );
      _resolvedAccountName = name.isNotEmpty ? name : null;
      _hasResolutionError = false; // Successful resolution
    } catch (e) {
      _resolvedAccountName = null;
      _hasResolutionError = true; // Mark error state
    } finally {
      _isResolving = false;
      notifyListeners();
    }
  }

  Future<bool> saveAccount() async {
    if (!canSave) return false;
    _isSaving = true;
    notifyListeners();
    try {
      await remote.createAccount(
        bankCode: _selectedBank!.code,
        bankName: _selectedBank!.name,
        accountNumber: _accountNumber,
        accountName: _resolvedAccountName!,
      );
      // reset form
      _resolvedAccountName = null;
      _accountNumber = '';
      _selectedBank = null;
      return true;
    } catch (e) {
      // Error will be handled by UI layer
      return false;
    } finally {
      _isSaving = false;
      notifyListeners();
    }
  }

  BankAccount? deleteAccount(int index) {
    if (index < 0 || index >= _accounts.length) return null;
    final removed = _accounts.removeAt(index);
    notifyListeners();
    return removed;
  }

  /// Delete an account by server id and refresh the list
  Future<bool> deleteAccountById(int id) async {
    try {
      await remote.deleteAccount(id);
      await loadCustomerAccounts();
      return true;
    } catch (e) {
      return false;
    }
  }

  void insertAccountAt(int index, BankAccount account) {
    final insertIndex = index.clamp(0, _accounts.length);
    _accounts.insert(insertIndex, account);
    notifyListeners();
  }

  Future<void> loadCustomerAccounts() async {
    _isAccountsLoading = true;
    notifyListeners();
    try {
      final fetched = await remote.getCustomerAccounts();
      _accounts
        ..clear()
        ..addAll(fetched);
    } catch (e) {
      // UI can surface errors via toasts
    } finally {
      _isAccountsLoading = false;
      notifyListeners();
    }
  }
}