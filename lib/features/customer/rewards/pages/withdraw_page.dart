import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:provider/provider.dart';

import 'package:recycler_app_mobile/core/components/app_top_bar.dart';
import 'package:recycler_app_mobile/core/components/my_button.dart';
import 'package:recycler_app_mobile/core/components/app_dropdown_no_search.dart';
import 'package:recycler_app_mobile/core/components/toast_service.dart';
import 'package:recycler_app_mobile/core/theme/app_colors.dart';
import 'package:recycler_app_mobile/core/utils/number_formatter.dart';
import 'package:recycler_app_mobile/core/utils/currency_input_formatter.dart';
import 'package:recycler_app_mobile/core/routes/app_routes.dart';

import 'package:recycler_app_mobile/features/customer/home/presentation/providers/dashboard_provider.dart';
import 'package:recycler_app_mobile/features/customer/rewards/presentation/providers/billers_provider.dart';
import 'package:recycler_app_mobile/features/customer/bank_accounts/presentation/providers/bank_accounts_provider.dart';
import 'package:recycler_app_mobile/features/customer/bank_accounts/data/models/bank_account.dart';
import 'package:recycler_app_mobile/features/auth/presentation/providers/auth_provider.dart';
import 'package:recycler_app_mobile/features/customer/history/presentation/providers/transactions_provider.dart';

class WithdrawPage extends StatefulWidget {
  const WithdrawPage({super.key});

  @override
  State<WithdrawPage> createState() => _WithdrawPageState();
}

class _WithdrawPageState extends State<WithdrawPage> {
  final TextEditingController _amountController = TextEditingController();
  BankAccount? _selectedAccount;
  final bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    // Trigger initial loads after first frame
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final bankProv = context.read<BankAccountsProvider>();
      final billersProv = context.read<BillersProvider>();
      bankProv.loadCustomerAccounts();
      billersProv.loadPointsCap();
    });
    _amountController.addListener(() {
      // Recompute points when amount changes
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _amountController.dispose();
    super.dispose();
  }

  double _parseAmount() {
    final txt = _amountController.text.trim();
    return CurrencyInputFormatter.getNumericValue(txt);
  }

  int _computePoints({required double nairaPerPoint}) {
    final amount = _parseAmount();
    if (nairaPerPoint <= 0) return 0;
    final points = (amount / nairaPerPoint).floor();
    return points < 0 ? 0 : points;
  }

  bool _isFormValid(
    BankAccountsProvider bankProv,
    BillersProvider billersProv,
    DashboardProvider dashProv,
  ) {
    final hasAccount = _selectedAccount != null;
    final double rate = (billersProv.nairaPerPoint ?? 0).toDouble();
    final points = _computePoints(nairaPerPoint: rate);
    final available = dashProv.dashboardData?.points.submissionBalance ?? 0;
    final minReq = billersProv.minRedeemBalance ?? 0;
    final meetsMin = minReq <= 0 || points >= minReq;
    return hasAccount && points > 0 && points <= available && meetsMin;
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.dark,
        statusBarBrightness: Brightness.light,
      ),
      child: Scaffold(
        backgroundColor: AppColors.white,
        body: SafeArea(
        child:
            Consumer3<BankAccountsProvider, BillersProvider, DashboardProvider>(
          builder: (context, bankProv, billersProv, dashProv, _) {
            final double rate = (billersProv.nairaPerPoint ?? 0).toDouble();
            final points = rate > 0 ? _computePoints(nairaPerPoint: rate) : 0;

            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const AppTopBar(title: 'Withdraw', showBack: true),
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 24, vertical: 16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildWalletCard(dashProv),
                        const SizedBox(height: 24),
                        const Text('Bank Account',
                            style: TextStyle(
                                fontSize: 14, fontWeight: FontWeight.w600)),
                        const SizedBox(height: 8),
                        AppDropdownNoSearch<BankAccount>(
                          value: _selectedAccount,
                          items: bankProv.accounts.map((acc) {
                            final masked = (acc.accountMasked != null &&
                                    acc.accountMasked!.isNotEmpty)
                                ? acc.accountMasked!
                                : (() {
                                    final n = acc.accountNumber;
                                    final tail = n.length >= 4
                                        ? n.substring(n.length - 4)
                                        : n;
                                    return '****$tail';
                                  })();
                            final label = '${acc.bankName} • $masked';
                            return DropdownMenuItem<BankAccount>(
                              value: acc,
                              child: Text(label),
                            );
                          }).toList(),
                          onChanged: (acc) =>
                              setState(() => _selectedAccount = acc),
                          hint: const Text('Select bank account'),
                          isLoading: bankProv.isAccountsLoading,
                        ),
                        const SizedBox(height: 8),
                        if (bankProv.accounts.isNotEmpty)
                          InkWell(
                            onTap: () =>
                                AppRoutes.navigateToBankAccounts(context),
                            borderRadius: BorderRadius.circular(8),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 4, vertical: 8),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(Icons.add_circle_outline,
                                      size: 16, color: AppColors.brandGreen),
                                  const SizedBox(width: 4),
                                  const Text(
                                    'Add New Account',
                                    style: TextStyle(
                                        fontSize: 13,
                                        color: AppColors.brandGreen,
                                        fontWeight: FontWeight.w600),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        const SizedBox(height: 12),
                        if (bankProv.accounts.isEmpty &&
                            !bankProv.isAccountsLoading)
                          InkWell(
                            onTap: () =>
                                AppRoutes.navigateToBankAccounts(context),
                            borderRadius: BorderRadius.circular(8),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 12, vertical: 10),
                              decoration: BoxDecoration(
                                color: AppColors.achievementBgColor,
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(color: AppColors.accent),
                              ),
                              child: const Row(
                                children: [
                                  Icon(Icons.info_outline,
                                      size: 18, color: AppColors.accent),
                                  SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      'No saved bank accounts found. Tap to add an account.',
                                      style: TextStyle(
                                          fontSize: 12,
                                          color: AppColors.black87),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        const SizedBox(height: 20),
                        const Text(
                          'Amount',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w500,
                            color: AppColors.blackText,
                          ),
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: _amountController,
                          keyboardType: const TextInputType.numberWithOptions(
                              decimal: true),
                          inputFormatters: [
                            CurrencyInputFormatter(),
                          ],
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.w700,
                            color: AppColors.black,
                          ),
                          decoration: InputDecoration(
                            hintText: '₦0.00',
                            hintStyle: const TextStyle(
                                color: AppColors.inputHintText, fontSize: 16),
                            filled: true,
                            fillColor: AppColors.screenBody,
                            contentPadding: const EdgeInsets.symmetric(
                                horizontal: 16.0, vertical: 18.0),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12.0),
                              borderSide: const BorderSide(
                                  color: AppColors.borderLightGray),
                            ),
                            disabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12.0),
                              borderSide: const BorderSide(
                                  color: AppColors.borderLightGray),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12.0),
                              borderSide:
                                  const BorderSide(color: AppColors.brandGreen),
                            ),
                          ),
                          onChanged: (_) => setState(() {}),
                        ),
                        const SizedBox(height: 12),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text('Points',
                                style: TextStyle(
                                    fontSize: 14, fontWeight: FontWeight.w600)),
                            Text(
                              NumberFormatter.formatWithCommas(points),
                              style: const TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.brandGreen),
                            ),
                          ],
                        ),
                        const SizedBox(height: 24),
                        MyButton(
                          buttonText: 'Continue',
                          fullWidth: true,
                          isDisabled:
                              !_isFormValid(bankProv, billersProv, dashProv) ||
                                  _isSubmitting,
                          isLoading: _isSubmitting,
                          onTap: () async {
                            await _handleContinueTap(
                              context,
                              bankProv,
                              billersProv,
                              dashProv,
                            );
                          },
                        ),
                        const SizedBox(height: 24),
                        if (rate <= 0)
                          const Text(
                            'Note: Points conversion rate is currently unavailable.',
                            style: TextStyle(
                                fontSize: 12, color: AppColors.greyText),
                          ),
                      ],
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
      ),
    );
  }

  Future<void> _handleContinueTap(
    BuildContext context,
    BankAccountsProvider bankProv,
    BillersProvider billersProv,
    DashboardProvider dashProv,
  ) async {
    if (!_isFormValid(bankProv, billersProv, dashProv)) {
      final double rateVal = (billersProv.nairaPerPoint ?? 0).toDouble();
      if (rateVal <= 0) {
        ToastService.showError(context, 'Conversion rate unavailable. Please try again later.');
        return;
      }
      if (_selectedAccount == null) {
        ToastService.showError(context, 'Please select a bank account.');
        return;
      }
      final pts = _computePoints(nairaPerPoint: rateVal);
      if (pts <= 0) {
        ToastService.showError(context, 'Enter a valid amount to convert to points.');
        return;
      }
      final availablePts = dashProv.dashboardData?.points.submissionBalance ?? 0;
      if (pts > availablePts) {
        ToastService.showError(context, 'Insufficient points for this withdrawal.');
        return;
      }
      final minReq = billersProv.minRedeemBalance ?? 0;
      if (minReq > 0 && pts < minReq) {
        ToastService.showError(
          context,
          'Minimum redeemable points is ${NumberFormatter.formatWithCommas(minReq)}.',
        );
        return;
      }
    }
    final double rateVal = (billersProv.nairaPerPoint ?? 0).toDouble();
    final pts = _computePoints(nairaPerPoint: rateVal);
    final acc = _selectedAccount!;
    final auth = context.read<AuthProvider>();
    final user = auth.currentUser;
    final beneficiaryName = acc.accountName.isNotEmpty
        ? acc.accountName
        : ('${(user?.firstName ?? '').trim()} ${(user?.lastName ?? '').trim()}').trim();
    final idempotencyKey = 'cust-${user?.id ?? 'na'}-ts-${DateTime.now().millisecondsSinceEpoch}';
    final narration = 'Withdrawal to ${acc.bankName} ${acc.accountNumber}';
    await _promptForPasswordAndTransfer(
      context: context,
      points: pts,
      account: acc,
      narration: narration,
      idempotencyKey: idempotencyKey,
      debitCurrency: 'NGN',
      beneficiaryName: beneficiaryName,
    );
  }

  Future<void> _promptForPasswordAndTransfer({
    required BuildContext context,
    required int points,
    required BankAccount account,
    required String narration,
    required String idempotencyKey,
    required String debitCurrency,
    required String beneficiaryName,
  }) async {
    String password = '';
    bool obscure = true;
    final transferResult = await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: AppColors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (ctx) {
        return Padding(
          padding: EdgeInsets.only(
            left: 24,
            right: 24,
            bottom: MediaQuery.of(ctx).viewInsets.bottom,
            top: 24,
          ),
          child: Consumer<TransactionsProvider>(
            builder: (ctx2, txProv, _) {
              return StatefulBuilder(
                builder: (context3, setSheetState) {
                  return SafeArea(
                    child: SingleChildScrollView(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Enter Password',
                            style:
                                Theme.of(ctx).textTheme.headlineSmall?.copyWith(
                                      fontWeight: FontWeight.w600,
                                    ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Please enter your account password to complete this process',
                            style: Theme.of(ctx).textTheme.bodyMedium?.copyWith(
                                  color: AppColors.grey600,
                                ),
                          ),
                          const SizedBox(height: 24),
                          TextField(
                            obscureText: obscure,
                            onChanged: (v) => setSheetState(() => password = v),
                            decoration: InputDecoration(
                              hintText: 'Enter password',
                              prefixIcon: const Icon(Icons.lock_outline),
                              suffixIcon: IconButton(
                                icon: Icon(obscure
                                    ? Icons.visibility_off
                                    : Icons.visibility),
                                onPressed: () =>
                                    setSheetState(() => obscure = !obscure),
                              ),
                              filled: true,
                              fillColor: AppColors.screenBody,
                              contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 16.0, vertical: 14.0),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12.0),
                                borderSide: const BorderSide(
                                    color: AppColors.borderLightGray),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12.0),
                                borderSide: const BorderSide(
                                    color: AppColors.brandGreen),
                              ),
                            ),
                          ),
                          const SizedBox(height: 50),
                          MyButton(
                            buttonText: txProv.isTransferring
                                ? 'Processing...'
                                : 'Continue',
                            fullWidth: true,
                            isDisabled: txProv.isTransferring,
                            isLoading: txProv.isTransferring,
                            onTap: () async {
                              FocusScope.of(ctx2).unfocus();
                              final pwd = password.trim();
                              if (pwd.isEmpty) {
                                ToastService.showError(
                                    ctx2, 'Password is required.');
                                return;
                              }
                              final result = await ctx2
                                  .read<TransactionsProvider>()
                                  .initiateTransfer(
                                points: points,
                                accountId: account.id ?? 0,
                                narration: narration,
                                idempotencyKey: idempotencyKey,
                                debitCurrency: debitCurrency,
                                beneficiaryName: beneficiaryName,
                                password: pwd,
                                meta: const {'source': 'mobile'},
                              );
                              if (!ctx2.mounted) return;
                              if (result != null) {
                                Navigator.of(ctx2).pop(result);
                              } else {
                                final err = ctx2
                                        .read<TransactionsProvider>()
                                        .errorMessage ??
                                    'Failed to initiate transfer. Please try again.';
                                ToastService.showError(ctx2, err);
                              }
                            },
                          ),
                          const SizedBox(height: 40),
                        ],
                      ),
                    ),
                  );
                },
              );
            },
          ),
        );
      },
    );
    // After the sheet is fully dismissed, handle success navigation and refresh.
    if (transferResult != null) {
      if (!context.mounted) return;
      final dashProv = context.read<DashboardProvider>();
      ToastService.showSuccess(context, 'Transfer initiated successfully.');
      dashProv.fetchDashboardData();
      Navigator.pushReplacementNamed(context, AppRoutes.withdrawSuccess,
          arguments: transferResult);
    }
  }

  Widget _buildWalletCard(DashboardProvider dashboardProvider) {
    final points = dashboardProvider.dashboardData?.points.submissionBalance ?? 0;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 16.0),
      decoration: BoxDecoration(
        color: AppColors.brandGreen,
        image: const DecorationImage(
          image: AssetImage('assets/images/redemption/bg_wireframe.png'),
          fit: BoxFit.cover,
          alignment: Alignment.center,
        ),
        borderRadius: BorderRadius.circular(16.0),
        boxShadow: const [
          BoxShadow(
            color: AppColors.shadowBlack04,
            blurRadius: 24.0,
            offset: Offset(0.0, 2.0),
            spreadRadius: 0.0,
          ),
        ],
      ),
      child: Row(
        children: [
          SvgPicture.asset(
            'assets/images/home/currency_icon.svg',
            width: 44.0,
            height: 44.0,
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  'Your Points',
                  style: TextStyle(
                    fontSize: 12,
                    color: AppColors.white.withValues(alpha: 0.8),
                    fontWeight: FontWeight.w500,
                  ),
                ),
                Text(
                  NumberFormatter.formatCurrency(points.toDouble()),
                  style: const TextStyle(
                    fontSize: 24,
                    color: AppColors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
