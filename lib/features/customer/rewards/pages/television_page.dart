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
import 'package:recycler_app_mobile/features/customer/rewards/data/models/television_payment_summary.dart';

class TelevisionPage extends StatefulWidget {
  const TelevisionPage({super.key});

  @override
  State<TelevisionPage> createState() => _TelevisionPageState();
}

class _TelevisionPageState extends State<TelevisionPage> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _amountController = TextEditingController();
  final TextEditingController _smartcardController = TextEditingController();
  final PageController _walletPageController = PageController(viewportFraction: 0.9);
  int _walletCurrentIndex = 0;

  // Validation state
  bool _isValidating = false;
  bool _isCustomerValid = false;
  String? _customerName;
  String? _validationError;

  // Cached first item details (for success screen)
  String? _firstItemName;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<BillersProvider>().clearSelection();
      context.read<BillersProvider>().loadBillers(category: 'CABLEBILLS', country: 'NG', forceRefresh: true);
      context.read<BillersProvider>().loadPointsCap();
    });
    _amountController.addListener(() => setState(() {}));
    _smartcardController.addListener(() {
      setState(() {});
      // Clear validation state when input changes
      final text = _smartcardController.text.trim();
      if (text.length != 10) {
        _isCustomerValid = false;
        _customerName = null;
        _validationError = null;
      }
      if (text.length == 10) {
        _validateSmartcardNumber();
      }
    });
  }

  @override
  void dispose() {
    _amountController.dispose();
    _smartcardController.dispose();
    _walletPageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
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
                        const AppTopBar(title: 'Television', showBack: true),
                        const SizedBox(height: 16.0),
                        _buildSelectWalletSection(context),
                        const SizedBox(height: 24.0),
                        _buildProviderField(),
                        const SizedBox(height: 20.0),
                        _buildAmountField(),
                        const SizedBox(height: 20.0),
                        _buildSmartcardField(),
                        
                        // Display customer validation success
                        if (_isCustomerValid && _customerName != null)
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(16),
                            margin: const EdgeInsets.only(top: 12, left: 24, right: 24),
                            decoration: BoxDecoration(
                              color: Colors.green.withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(
                                  color: Colors.green.withValues(alpha: 0.3)),
                            ),
                            child: Row(
                              children: [
                                Icon(Icons.check_circle,
                                    color: Colors.green, size: 20),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'Customer Verified',
                                        style: TextStyle(
                                          fontSize: 12,
                                          color: Colors.green,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                      Text(
                                        _customerName!,
                                        style: TextStyle(
                                          fontSize: 14,
                                          color: Colors.black87,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),

                        // Display validation error if any
                        if (_validationError != null)
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(16),
                            margin: const EdgeInsets.only(top: 12, left: 24, right: 24),
                            decoration: BoxDecoration(
                              color: Colors.red.withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(
                                  color: Colors.red.withValues(alpha: 0.3)),
                            ),
                            child: Row(
                              children: [
                                Icon(Icons.error, color: Colors.red, size: 20),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    _validationError!,
                                    style: TextStyle(
                                      fontSize: 14,
                                      color: Colors.red,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),

                        // Display validation loading state
                        if (_isValidating)
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(16),
                            margin: const EdgeInsets.only(top: 12, left: 24, right: 24),
                            decoration: BoxDecoration(
                              color: Colors.blue.withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(
                                  color: Colors.blue.withValues(alpha: 0.3)),
                            ),
                            child: Row(
                              children: [
                                SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    valueColor: AlwaysStoppedAnimation<Color>(Colors.blue),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  'Validating smartcard number...',
                                  style: TextStyle(
                                    fontSize: 14,
                                    color: Colors.blue,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        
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
                    final String digits = _smartcardController.text.trim();
                    final bool isValidDigits = _isValidSmartcard(digits);
                    final bool isEnabled = billerCode != null && isValidDigits && _isCustomerValid && !billersProvider.isPaying;

                    return Column(
                      children: [
                        if (_isValidating)
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(16),
                            margin: const EdgeInsets.only(bottom: 16),
                            decoration: BoxDecoration(
                              color: AppColors.fillLightGray,
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(color: AppColors.borderLightGray),
                            ),
                            child: Row(
                              children: const [
                                SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2)),
                                SizedBox(width: 12),
                                Expanded(
                                  child: Text('Validating smartcard number...'),
                                ),
                              ],
                            ),
                          ),

                        MyButton(
                          fullWidth: true,
                          buttonText: billersProvider.isPaying ? 'Processing...' : 'Continue',
                          isDisabled: !isEnabled,
                          onTap: () async {
                            final rate = billersProvider.nairaPerPoint ?? 0;
                            final double amountValue = CurrencyInputFormatter.getNumericValue(_amountController.text.trim());
                            int points = 0;
                            if (rate > 0 && amountValue > 0) {
                              points = (amountValue / rate).floor();
                            }
                            if (points <= 0) {
                              ToastService.showError(context, 'Enter a valid amount');
                              return;
                            }
                            final String source = _walletCurrentIndex == 0 ? 'submission' : 'referral';
                            await _promptForPasswordAndPay(
                              context,
                              billersProvider: billersProvider,
                              billerCode: billerCode!,
                              points: points,
                              country: 'NG',
                              customer: digits,
                              source: source,
                              reference: '',
                              meta: {
                                'validator_name': _customerName,
                                'plan_name': _firstItemName,
                              },
                            );
                          },
                        ),
                      ],
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSelectWalletSection(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Select Wallet',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: AppColors.blackText),
          ),
          const SizedBox(height: 12),
          Consumer<DashboardProvider>(
            builder: (context, provider, child) {
              final pointsData = provider.dashboardData?.points;
              final double points = (pointsData?.totalBalance ?? 0).toDouble();
              final double referralBalance = (pointsData?.referralBalance ?? 0).toDouble();
              return Column(
                children: [
                  SizedBox(
                    height: 100.0,
                    child: PageView(
                      controller: _walletPageController,
                      onPageChanged: (index) => setState(() => _walletCurrentIndex = index),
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
                          isActive ? 'assets/images/home/indicator-1.svg' : 'assets/images/home/indicator-2.svg',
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
          BoxShadow(color: AppColors.shadowBlack04, blurRadius: 24.0, offset: Offset(0.0, 2.0), spreadRadius: 0.0),
        ],
      ),
      child: Row(
        children: [
          SvgPicture.asset('assets/images/home/currency_icon.svg', width: 44.0, height: 44.0),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text('Your Points', style: TextStyle(fontSize: 12, color: AppColors.white.withValues(alpha: 0.8), fontWeight: FontWeight.w500)),
                Text(NumberFormatter.formatCurrency(points), style: const TextStyle(fontSize: 24, color: AppColors.white, fontWeight: FontWeight.bold)),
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
          BoxShadow(color: AppColors.shadowBlack04, blurRadius: 24.0, offset: Offset(0.0, 2.0), spreadRadius: 0.0),
        ],
      ),
      child: Row(
        children: [
          SvgPicture.asset('assets/images/home/currency_icon.svg', width: 44.0, height: 44.0),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text('Referral Bonus', style: TextStyle(fontSize: 12, color: AppColors.white, fontWeight: FontWeight.w500)),
                const SizedBox(height: 6.0),
                Text(NumberFormatter.formatCurrency(referralBalance), style: const TextStyle(fontSize: 24, color: AppColors.white, fontWeight: FontWeight.bold)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProviderField() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Television Provider', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500, color: AppColors.blackText)),
          const SizedBox(height: 12),
          Consumer<BillersProvider>(
            builder: (context, provider, child) {
              final items = provider.billers.map((b) => DropdownMenuItem<String>(value: b.billerCode, child: Row(children: [Text(b.name)],))).toList();
              return AppDropdownNoSearch<String>(
                value: provider.selectedCode,
                items: items,
                onChanged: provider.select,
                hint: const Text('Select provider'),
                isLoading: provider.isLoading,
                showAvatar: false,
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildAmountField() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Amount', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500, color: AppColors.blackText)),
          const SizedBox(height: 12),
          TextFormField(
            controller: _amountController,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            inputFormatters: [CurrencyInputFormatter()],
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w700, color: AppColors.black),
            decoration: _inputDecoration(hintText: '₦0.00'),
          ),
        ],
      ),
    );
  }

  Widget _buildSmartcardField() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Smartcard Number', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500, color: AppColors.blackText)),
          const SizedBox(height: 12),
          TextFormField(
            controller: _smartcardController,
            keyboardType: TextInputType.number,
            autovalidateMode: AutovalidateMode.onUserInteraction,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(10)],
            validator: (value) {
              final digits = (value ?? '').trim();
              if (digits.isEmpty) return 'Smartcard number is required';
              if (digits.length != 10) return 'Smartcard number must be exactly 10 digits';
              return null;
            },
            decoration: _inputDecoration(
              hintText: 'Enter smartcard number',
              suffixIcon: Padding(
                padding: const EdgeInsets.only(right: 12.0),
                child: Image.asset('assets/images/redemption/user-square.png', width: 15.0, height: 15.0),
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
            decoration: BoxDecoration(border: Border(top: BorderSide(color: AppColors.borderLightGray))),
            padding: const EdgeInsets.only(top: 24),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Points', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500, color: AppColors.blackText)),
                Text('$pointsText pts', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: AppColors.brandGreen)),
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
      contentPadding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 18.0),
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

  bool _isValidSmartcard(String digits) {
    if (digits.isEmpty) return false;
    return digits.length == 10;
  }

  String _friendlyPaymentError(dynamic error, {String? fallback}) {
    if (error is NetworkException) {
      // Check for specific error conditions first
      if (error.statusCode == 401) {
        return 'Session expired. Please log in again.';
      }
      final msgLower = error.message.toLowerCase();
      if (msgLower.contains('invalid password') || msgLower.contains('incorrect password')) {
        return 'Incorrect password. Please try again.';
      }
      
      switch (error.type) {
        case NetworkExceptionType.noInternet:
          return 'No internet connection. Please check your network.';
        case NetworkExceptionType.timeout:
          return 'Request timed out. Please try again.';
        case NetworkExceptionType.unauthorized:
          return 'Session expired. Please log in again.';
        case NetworkExceptionType.forbidden:
          return 'You are not authorized to perform this action.';
        case NetworkExceptionType.notFound:
          return 'Service not available. Please try again later.';
        case NetworkExceptionType.server:
          return 'Server error. Please try again later.';
        default:
          return error.message;
      }
    }
    
    // Fallback for other exception types
    final msgLower = error.toString().toLowerCase();
    if (msgLower.contains('unauthorized') || msgLower.contains('401')) {
      return 'Session expired. Please log in again.';
    }
    if (msgLower.contains('invalid password') || msgLower.contains('incorrect password')) {
      return 'Incorrect password. Please try again.';
    }
    return fallback ?? error.toString();
  }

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
                    Text('Enter Password', style: Theme.of(ctx).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w600)),
                    const SizedBox(height: 8),
                    Text('Please enter your account password to complete this process', style: Theme.of(ctx).textTheme.bodyMedium?.copyWith(color: AppColors.grey600)),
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

                              // Extract provider name from selected biller
                              final selectedBiller = billersProvider.billers.where((b) => b.billerCode == billerCode).firstOrNull;
                              final providerName = selectedBiller?.name ?? 'Unknown';

                              // Create payment summary
                              final summary = TelevisionPaymentSummary.fromPaymentData(
                                provider: providerName,
                                smartcardNumber: customer,
                                subscriptionPlan: _firstItemName ?? 'Basic',
                                pointsUsed: points,
                                reference: paymentResponse?['reference']?.toString(),
                              );

                              Navigator.pushNamed(ctx2, AppRoutes.televisionSuccess, arguments: summary);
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

  Future<void> _validateSmartcardNumber() async {
    final smartcard = _smartcardController.text.trim();
    final billerCode = context.read<BillersProvider>().selectedCode;

    if (smartcard.length != 10 || billerCode == null) {
      return;
    }

    setState(() {
      _isValidating = true;
      _isCustomerValid = false;
      _customerName = null;
      _validationError = null;
      _firstItemName = null;
    });

    try {
      final billersProvider = context.read<BillersProvider>();
      final items = await billersProvider.remote.getBillerItems(billerCode: billerCode);
      if (items.isEmpty) {
        throw Exception('No items available for this biller');
      }
      final first = items.first;
      final dynamic codeCandidate = first['item_code'] ?? first['code'] ?? first['id'];
      final String itemCode = codeCandidate is String ? codeCandidate : codeCandidate?.toString() ?? '';
      final String planName = (first['name'] ?? first['item_name'] ?? 'Plan').toString();
      if (itemCode.isEmpty) {
        throw Exception('Invalid item code');
      }
      _firstItemName = planName;

      final queryData = {'customer': smartcard};
      final validationResponse = await billersProvider.validateItemCustomer(itemCode: itemCode, query: queryData);

      final dynamic data = validationResponse['data'];
      String? customerName;
      if (data is Map<String, dynamic>) {
        // Handle nested data structure: data.data.name
        final nestedData = data['data'];
        if (nestedData is Map<String, dynamic>) {
          customerName = nestedData['name'] as String? ??
              nestedData['customer_name'] as String? ??
              nestedData['account_name'] as String? ??
              nestedData['customer'] as String?;
        } else {
          // Fallback to direct data access
          customerName = data['customer_name'] as String? ??
              data['name'] as String? ??
              data['customer'] as String? ??
              data['account_name'] as String?;
        }
      }

      setState(() {
        _isValidating = false;
        _isCustomerValid = true;
        _customerName = customerName;
        _validationError = null;
      });
    } catch (e) {
      setState(() {
        _isValidating = false;
        _isCustomerValid = false;
        _customerName = null;
        _validationError = _friendlyValidationError(e);
      });
    }
  }

  String _friendlyValidationError(dynamic error) {
    if (error is NetworkException) {
      if (error.statusCode == 422) {
        final msgLower = error.message.toLowerCase();
        if (msgLower.contains('invalid customer id') || msgLower.contains('invalid customer') || msgLower.contains('customer not found')) {
          return 'Invalid smartcard number. Please check and try again.';
        }
        return 'Please check your smartcard number and try again.';
      }
      switch (error.type) {
        case NetworkExceptionType.noInternet:
          return 'No internet connection. Please check your network.';
        case NetworkExceptionType.timeout:
          return 'Request timed out. Please try again.';
        case NetworkExceptionType.server:
          return 'Server error. Please try again later.';
        default:
          return error.message;
      }
    }
    final errorStr = error.toString().toLowerCase();
    if (errorStr.contains('invalid customer') || errorStr.contains('customer not found') || errorStr.contains('422')) {
      return 'Invalid smartcard number. Please check and try again.';
    }
    return 'Unable to validate smartcard number. Please try again.';
  }
}