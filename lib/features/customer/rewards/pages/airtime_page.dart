import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:provider/provider.dart';
import 'package:recycler_app_mobile/core/components/app_top_bar.dart';
import 'package:recycler_app_mobile/core/components/my_button.dart';
import 'package:recycler_app_mobile/core/components/app_dropdown_no_search.dart';
import 'package:recycler_app_mobile/core/theme/app_colors.dart';
import 'package:recycler_app_mobile/core/utils/number_formatter.dart';
import 'package:recycler_app_mobile/core/utils/currency_input_formatter.dart';
import 'package:recycler_app_mobile/features/customer/home/presentation/providers/dashboard_provider.dart';
import 'package:recycler_app_mobile/features/customer/rewards/presentation/providers/billers_provider.dart';
import 'package:recycler_app_mobile/core/components/toast_service.dart';
import 'package:recycler_app_mobile/core/components/my_text_field.dart';
import 'package:recycler_app_mobile/core/network/network_exceptions.dart';
import 'package:recycler_app_mobile/core/routes/app_routes.dart';
import 'package:recycler_app_mobile/features/customer/rewards/data/models/airtime_payment_summary.dart';

class AirtimePage extends StatefulWidget {
  const AirtimePage({super.key});

  @override
  State<AirtimePage> createState() => _AirtimePageState();
}

class _AirtimePageState extends State<AirtimePage> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _amountController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final PageController _walletPageController =
      PageController(viewportFraction: 0.9);
  int _walletCurrentIndex = 0;

  @override
  void initState() {
    super.initState();
    // Re-add amount listener so points row updates with amount input
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<BillersProvider>().clearSelection();
      context.read<BillersProvider>().loadBillers(category: 'AIRTIME', country: 'NG', forceRefresh: true);
    });
    _amountController.addListener(() {
      setState(() {});
    });
    // Rebuild button state when phone text changes so isEnabled updates
    _phoneController.addListener(() {
      setState(() {});
    });
  }

  @override
  void dispose() {
    _amountController.dispose();
    _phoneController.dispose();
    _walletPageController.dispose();
    super.dispose();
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
        child: Form(
          key: _formKey,
          child: Column(
            children: [
            Expanded(
              child: SingleChildScrollView(
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const AppTopBar(title: 'Airtime', showBack: true),
                      const SizedBox(height: 16.0),
                      _buildSelectWalletSection(context),
                      const SizedBox(height: 24.0),
                      _buildNetworkProviderField(),
                      const SizedBox(height: 20.0),
                      _buildAirtimeAmountField(),
                      const SizedBox(height: 20.0),
                      _buildRecipientPhoneField(),
                      const SizedBox(height: 20.0),
                      _buildPointsRow(),
                      const SizedBox(height: 24.0),
                    ],
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(24.0),
              child: Consumer<BillersProvider>(
                builder: (context, billersProvider, _) {
                  final String? billerCode = billersProvider.selectedCode;
                  final String phoneDigits = _phoneController.text.trim();
                  final bool isPhoneValid = phoneDigits.length == 11;
                  final bool isEnabled = billerCode != null && isPhoneValid && !billersProvider.isPaying;

                  return MyButton(
                    fullWidth: true,
                    buttonText: 'Continue',
                    isDisabled: !isEnabled,
                    isLoading: billersProvider.isPaying,
                    backgroundColor: AppColors.accent,
                    foregroundColor: AppColors.black,
                    onTap: () async {
                      if (!(_formKey.currentState?.validate() ?? false)) {
                        ToastService.showError(context, 'Please fix validation errors');
                        return;
                      }

                      try {
                        final String normalizedCustomer = _normalizeNigerianPhone(phoneDigits);
                        final String source = _walletCurrentIndex == 0 ? 'submission' : 'referral';
                        const String country = 'NG';

                        final double amountValue = CurrencyInputFormatter.getNumericValue(_amountController.text.trim());
                        final billersProv = context.read<BillersProvider>();
                        final int rate = billersProv.nairaPerPoint ?? 0;
                        if (rate <= 0) {
                          ToastService.showError(context, 'Conversion rate unavailable. Please try again.');
                          return;
                        }
                        if (amountValue <= 0) {
                          ToastService.showError(context, 'Enter a valid amount.');
                          return;
                        }
                        final int points = (amountValue / rate).floor();
                        if (points <= 0) {
                          ToastService.showError(context, 'Amount too low to convert to points.');
                          return;
                        }

                        // Get current wallet balance based on selected wallet
                        final dashboardProvider = context.read<DashboardProvider>();
                        final pointsData = dashboardProvider.dashboardData?.points;
                        
                        if (pointsData == null) {
                          ToastService.showError(context, 'Unable to verify wallet balance. Please try again.');
                          return;
                        }

                        // Determine which balance to check based on selected wallet
                        final int availableBalance = _walletCurrentIndex == 0 
                            ? pointsData.submissionBalance 
                            : pointsData.referralBalance;

                        // Check if wallet balance is zero
                        if (availableBalance <= 0) {
                          final walletType = _walletCurrentIndex == 0 ? 'points' : 'referral';
                          ToastService.showError(context, 'Your $walletType wallet balance is empty. Please earn more points to continue.');
                          return;
                        }

                        // Check if wallet balance is sufficient for the transaction
                        if (points > availableBalance) {
                          final walletType = _walletCurrentIndex == 0 ? 'points' : 'referral';
                          ToastService.showError(context, 'Insufficient $walletType balance. You need ${NumberFormatter.formatWithCommas(points)} points but only have ${NumberFormatter.formatWithCommas(availableBalance)} points.');
                          return;
                        }

                        await _promptForPasswordAndPay(
                          context,
                          billersProvider: billersProvider,
                          billerCode: billerCode!,
                          points: points,
                          country: country,
                          customer: normalizedCustomer,
                          source: source,
                        );
                      } catch (e) {
                        if (!context.mounted) return;
                        final msg = _friendlyPaymentError(e, fallback: billersProvider.paymentError);
                        ToastService.showError(context, msg);
                      }
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
      ),
    ));
  }

  Widget _buildSelectWalletSection(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Select Wallet',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: AppColors.blackText,
            ),
          ),
          const SizedBox(height: 12),
          Consumer<DashboardProvider>(
            builder: (context, provider, child) {
              final pointsData = provider.dashboardData?.points;
              final double points = (pointsData?.submissionBalance ?? 0).toDouble();
              final double referralBalance =
                  (pointsData?.referralBalance ?? 0).toDouble();
              return Column(
                children: [
                  SizedBox(
                    height: 100.0,
                    child: PageView(
                      controller: _walletPageController,
                      onPageChanged: (index) =>
                          setState(() => _walletCurrentIndex = index),
                      padEnds: false,
                      children: [
                        Padding(
                          padding: const EdgeInsets.only(right: 16.0),
                          child: _buildWalletPointsCard(points),
                        ),
                        _buildWalletReferralCard(referralBalance),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12.0),
                  Row(
                    children: List.generate(2, (index) {
                      final bool isActive = _walletCurrentIndex == index;
                      return Container(
                        margin: const EdgeInsets.symmetric(horizontal: 4.0),
                        child: SvgPicture.asset(
                          isActive
                              ? 'assets/images/home/indicator-1.svg'
                              : 'assets/images/home/indicator-2.svg',
                          width: isActive ? 20.0 : 6.0,
                          height: 6.0,
                        ),
                      );
                    }),
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildWalletPointsCard(double points) {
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
          SvgPicture.asset('assets/images/home/currency_icon.svg',
              width: 44.0, height: 44.0),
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
                      fontWeight: FontWeight.w500),
                ),
                Text(
                  NumberFormatter.formatCurrency(points),
                  style: const TextStyle(
                      fontSize: 24,
                      color: AppColors.white,
                      fontWeight: FontWeight.bold),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWalletReferralCard(double referralBalance) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 16.0),
      decoration: BoxDecoration(
        color: const Color(0xFF2D2D2D),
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
          SvgPicture.asset('assets/images/home/currency_icon.svg',
              width: 44.0, height: 44.0),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text(
                  'Referral Bonus',
                  style: TextStyle(
                      fontSize: 12,
                      color: AppColors.white,
                      fontWeight: FontWeight.w500),
                ),
                const SizedBox(height: 6.0),
                Text(
                  NumberFormatter.formatCurrency(referralBalance),
                  style: const TextStyle(
                      fontSize: 24,
                      color: AppColors.white,
                      fontWeight: FontWeight.bold),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNetworkProviderField() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Network Provider',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w500,
              color: AppColors.blackText,
            ),
          ),
          const SizedBox(height: 12),
          Consumer<BillersProvider>(
            builder: (context, provider, child) {
              final items = provider.billers
                  .map(
                    (b) => DropdownMenuItem<String>(
                      value: b.billerCode,
                      child: Row(
                        children: [
                          Image.asset(
                            _telcoIconFor(b.name),
                            width: 24,
                            height: 24,
                            fit: BoxFit.contain,
                          ),
                          const SizedBox(width: 8),
                          Text(b.name),
                        ],
                      ),
                    ),
                  )
                  .toList();

              return AppDropdownNoSearch<String>(
                value: provider.selectedCode,
                items: items,
                onChanged: provider.select,
                hint: const Text('Select network provider'),
                isLoading: provider.isLoading,
                showAvatar: false,
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildAirtimeAmountField() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Airtime Amount',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w500,
              color: AppColors.blackText,
            ),
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: _amountController,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            inputFormatters: [
              CurrencyInputFormatter(),
            ],
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.w700,
              color: AppColors.black,
            ),
            decoration: _inputDecoration(
              hintText: '₦0.00',
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRecipientPhoneField() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Recipient Phone Number',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w500,
              color: AppColors.blackText,
            ),
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: _phoneController,
            keyboardType: TextInputType.phone,
            autovalidateMode: AutovalidateMode.onUserInteraction,
            inputFormatters: [
              FilteringTextInputFormatter.digitsOnly,
              LengthLimitingTextInputFormatter(11),
            ],
            validator: (value) {
              final text = (value ?? '').trim();
              if (text.length != 11) {
                return 'Phone number must be 11 digits';
              }
              return null;
            },
            decoration: _inputDecoration(
              hintText: 'Enter phone number',
              suffixIcon: Padding(
                padding: const EdgeInsets.only(right: 12.0),
                child: Image.asset(
                  'assets/images/redemption/user-square.png',
                  width: 15.0,
                  height: 15.0,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPointsRow() {
    return Consumer<BillersProvider>(
      builder: (context, billersProvider, _) {
        final int rate = billersProvider.nairaPerPoint ?? 0;
        final double amountValue = CurrencyInputFormatter.getNumericValue(_amountController.text.trim());
        int points = 0;
        if (rate > 0 && amountValue > 0) {
          points = (amountValue / rate).floor();
        }
        final pointsText = NumberFormatter.formatWithCommas(points);
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Container(
            decoration: BoxDecoration(
              border: Border(top: BorderSide(color: AppColors.borderLightGray)),
            ),
            padding: const EdgeInsets.only(top: 24),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Points',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                    color: AppColors.blackText,
                  ),
                ),
                Text(
                  '$pointsText pts',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: AppColors.brandGreen,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  InputDecoration _inputDecoration({String? hintText, Widget? suffixIcon}) {
    return InputDecoration(
      hintText: hintText,
      hintStyle: const TextStyle(color: AppColors.inputHintText, fontSize: 16),
      filled: true,
      fillColor: AppColors.screenBody,
      contentPadding:
          const EdgeInsets.symmetric(horizontal: 16.0, vertical: 18.0),
      suffixIcon: suffixIcon,
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12.0),
        borderSide: const BorderSide(color: AppColors.borderLightGray),
      ),
      disabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12.0),
        borderSide: const BorderSide(color: AppColors.borderLightGray),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12.0),
        borderSide: const BorderSide(color: AppColors.brandGreen),
      ),
    );
  }

  String _telcoIconFor(String name) {
    final n = name.toLowerCase();
    if (n.contains('mtn')) return 'assets/images/redemption/mtn.png';
    if (n.contains('glo')) return 'assets/images/redemption/glo.png';
    if (n.contains('airtel')) return 'assets/images/redemption/airtel.png';
    if (n.contains('9mobile') || n.contains('9 mobile') || n.contains('etisalat')) {
      return 'assets/images/redemption/9_mobile.png';
    }
    return 'assets/images/redemption/telco.png';
  }
}

String _normalizeNigerianPhone(String input) {
  // Keep digits only
  final digits = input.replaceAll(RegExp(r'[^0-9]'), '');
  if (digits.isEmpty) return digits;
  // If starts with 0 and length 11 (e.g., 08012345678) -> 2348012345678
  if (digits.length == 11 && digits.startsWith('0')) {
    return '234${digits.substring(1)}';
  }
  // If already starts with 234 and length 13, return as is
  if (digits.length == 13 && digits.startsWith('234')) {
    return digits;
  }
  // Fallback: attempt to ensure country code 234
  if (digits.startsWith('234')) {
    return digits;
  }
  // If 10 or 11 digits without leading 0, prefix 234
  if (digits.length >= 10 && digits.length <= 11) {
    return '234$digits';
  }
  return digits;
}

String _friendlyPaymentError(Object e, {String? fallback}) {
  // Handle NetworkException objects by extracting their user-friendly message
  if (e is NetworkException) {
    // Check for specific error conditions first
    if (e.statusCode == 401) {
      return 'Session expired. Please log in again.';
    }
    final msgLower = e.message.toLowerCase();
    if (msgLower.contains('invalid password') || msgLower.contains('incorrect password')) {
      return 'Incorrect password. Please try again.';
    }
    // Return the user-friendly message from NetworkException
    return e.message;
  }
  
  // Fallback for other exception types
  final msgLower = e.toString().toLowerCase();
  if (msgLower.contains('unauthorized') || msgLower.contains('401')) {
    return 'Session expired. Please log in again.';
  }
  if (msgLower.contains('invalid password') || msgLower.contains('incorrect password')) {
    return 'Incorrect password. Please try again.';
  }
  // Fallback to captured provider message or a generic one
  return fallback ?? 'Payment failed. Please try again later.';
}

// Helper to get a reference from varied API shapes
// Remove unused helper _extractPaymentReference
// String? _extractPaymentReference(dynamic res) {
//   try {
//     if (res is Map<String, dynamic>) {
//       if (res['reference'] is String) return res['reference'] as String;
//       final data = res['data'];
//       if (data is Map<String, dynamic>) {
//         if (data['reference'] is String) return data['reference'] as String;
//         final inner = data['data'];
//         if (inner is Map<String, dynamic> && inner['reference'] is String) {
//           return inner['reference'] as String;
//         }
//       }
//     }
//   } catch (_) {}
//   return null;
// }

  Future<void> _promptForPasswordAndPay(
    BuildContext context, {
    required BillersProvider billersProvider,
    required String billerCode,
    required int points,
    required String country,
    required String customer,
    required String source,
    String reference = '',
    Map<String, dynamic>? meta,
  }) async {
    final passwordController = TextEditingController();
    bool obscure = true;

    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (ctx) {
        return Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(ctx).viewInsets.bottom,
            left: 24,
            right: 24,
            top: 24,
          ),
          child: StatefulBuilder(
            builder: (ctx, setState) {
              return SafeArea(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Enter Password',
                      style: Theme.of(ctx).textTheme.headlineSmall?.copyWith(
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
                    MyTextField(
                      controller: passwordController,
                      hintText: 'Enter password',
                      prefixImage: 'assets/images/redemption/lock.svg',
                      obscureText: obscure,
                      suffixImage: 'assets/images/auth/eye_icon.svg',
                      onSuffixImageTap: () => setState(() => obscure = !obscure),
                    ),
                    const SizedBox(height: 150),
                    Consumer<BillersProvider>(
                      builder: (ctx2, prov, _) {
                        return MyButton(
                          fullWidth: true,
                          buttonText: prov.isPaying ? 'Processing...' : 'Continue',
                          isDisabled: prov.isPaying,
                          onTap: () async {
                            FocusScope.of(ctx2).unfocus();
                            final pwd = passwordController.text.trim();
                            if (pwd.isEmpty) {
                              ToastService.showError(ctx2, 'Password is required');
                              return;
                            }
                            try {
                              final paymentResponse = await prov.fetchFirstItemAndPay(
                                billerCode: billerCode,
                                points: points,
                                country: country,
                                customer: customer,
                                source: source,
                                reference: reference,
                                meta: meta,
                                password: pwd,
                              );
                              if (!ctx2.mounted) return;
                              Navigator.of(ctx2).pop();
                              
                              // Extract network name from selected biller
                              final selectedBiller = billersProvider.billers
                                  .where((b) => b.billerCode == billerCode)
                                  .firstOrNull;
                              final networkName = selectedBiller?.name ?? 'Unknown';
                              
                              // Calculate amount from points
                              final rate = billersProvider.nairaPerPoint ?? 1;
                              final amount = (points * rate).toDouble();
                              
                              // Create payment summary
                              final summary = AirtimePaymentSummary.fromPaymentData(
                                network: networkName,
                                phoneNumber: customer,
                                amount: amount,
                                pointsUsed: points,
                                reference: paymentResponse?['reference']?.toString(),
                              );
                              
                              // Navigate to success page
                              Navigator.pushNamed(
                                ctx2,
                                AppRoutes.airtimeSuccess,
                                arguments: summary,
                              );
                            } catch (e) {
                              final msg = _friendlyPaymentError(e, fallback: prov.paymentError);
                              ToastService.showError(ctx2, msg);
                            }
                          },
                        );
                      },
                    ),
                    const SizedBox(height: 16),
                  ],
                ),
              );
            },
          ),
        );
      },
    );
  }