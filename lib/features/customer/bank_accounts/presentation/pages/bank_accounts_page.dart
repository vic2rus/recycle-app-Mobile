import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:recycler_app_mobile/core/components/app_top_bar.dart';
import 'package:recycler_app_mobile/core/components/my_button.dart';
import 'package:recycler_app_mobile/core/components/my_text_field.dart';
// import 'package:recycler_app_mobile/core/components/app_dropdown_no_search.dart';
import 'package:recycler_app_mobile/core/components/app_dropdown_searchable.dart';
import 'package:recycler_app_mobile/core/theme/app_colors.dart';
import 'package:recycler_app_mobile/core/components/toast_service.dart';
import '../providers/bank_accounts_provider.dart';
import '../../data/models/bank.dart';

class BankAccountsPage extends StatefulWidget {
  const BankAccountsPage({super.key});

  @override
  State<BankAccountsPage> createState() => _BankAccountsPageState();
}

class _BankAccountsPageState extends State<BankAccountsPage> {
  @override
  void initState() {
    super.initState();
    // Trigger fetch on page open
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<BankAccountsProvider>().loadCustomerAccounts();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      body: SafeArea(
        child: Column(
          children: [
            const AppTopBar(title: 'Bank Accounts', showBack: true),
            Expanded(
              child: Consumer<BankAccountsProvider>(
                builder: (context, provider, _) {
                  if (provider.isAccountsLoading) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  if (provider.accountsError != null) {
                    return Center(
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.wifi_off, size: 48, color: AppColors.greyText),
                            const SizedBox(height: 12),
                            const Text(
                              'Could not load bank accounts',
                              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                            ),
                            const SizedBox(height: 8),
                            const Text(
                              'Check your connection and try again.',
                              style: TextStyle(fontSize: 14, color: AppColors.greyText),
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 16),
                            TextButton(
                              onPressed: () => provider.loadCustomerAccounts(),
                              child: const Text('Retry'),
                            ),
                          ],
                        ),
                      ),
                    );
                  }
                  if (provider.accounts.isEmpty) {
                    return _EmptyState(onAdd: () => _openAddSheet(context));
                  }
                  return Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      children: [
                        Expanded(
                          child: ListView.separated(
                            itemCount: provider.accounts.length,
                            separatorBuilder: (_, __) => const SizedBox(height: 12),
                            itemBuilder: (context, index) {
                              final acc = provider.accounts[index];
                              final masked = (acc.accountMasked != null && acc.accountMasked!.isNotEmpty)
                                  ? acc.accountMasked!
                                  : (() {
                                      final tail = acc.accountNumber.length >= 4
                                          ? acc.accountNumber.substring(acc.accountNumber.length - 4)
                                          : acc.accountNumber;
                                      return '****$tail';
                                    })();
                              return Container(
                                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                                decoration: BoxDecoration(
                                  color: AppColors.fillLightGray,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Row(
                                  children: [
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(acc.bankName, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                                          const SizedBox(height: 4),
                                          Text(masked, style: const TextStyle(color: Colors.black54)),
                                        ],
                                      ),
                                    ),
                                    InkWell(
                                      onTap: () async {
                                        final accId = acc.id;
                                        if (accId == null) {
                                          ToastService.showError(context, 'Missing account id');
                                          return;
                                        }
                                        final provRef = context.read<BankAccountsProvider>();
                                        final confirmed = await showDialog<bool>(
                                          context: context,
                                          builder: (ctx) {
                                            return AlertDialog(
                                              backgroundColor: AppColors.white,
                                              title: const Text('Delete Account'),
                                              content: Text('Delete bank account $masked? This action cannot be undone.'),
                                              actions: [
                                                TextButton(
                                                  onPressed: () => Navigator.of(ctx).pop(false),
                                                  child: const Text('Cancel'),
                                                ),
                                                TextButton(
                                                  onPressed: () => Navigator.of(ctx).pop(true),
                                                  child: const Text('Delete'),
                                                ),
                                              ],
                                            );
                                          },
                                        ) ?? false;
                                        if (!confirmed) return;
                                        final ok = await provRef.deleteAccountById(accId);
                                        if (!context.mounted) return;
                                        if (ok) {
                                          ToastService.showDeleteSuccess(context, itemName: 'Account');
                                        } else {
                                          ToastService.showError(context, 'Failed to delete account');
                                        }
                                      },
                                      child: Image.asset(
                                        'assets/images/bank_accounts/delete.png',
                                        width: 28,
                                        height: 28,
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            },
                          ),
                        ),
                        const SizedBox(height: 12),
                        MyButton(
                          buttonText: 'Add New Account',
                          fullWidth: true,
                          onTap: () => _openAddSheet(context),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _openAddSheet(BuildContext context) {
    final provider = context.read<BankAccountsProvider>();
    provider.loadBanks();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: AppColors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) {
        return Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom,
          ),
          child: Consumer<BankAccountsProvider>(
            builder: (context, provider, _) {
              return Container(
                padding: const EdgeInsets.all(16),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Drag handle for consistency with other sheets
                    Center(
                      child: Container(
                        width: 40,
                        height: 4,
                        decoration: BoxDecoration(
                          color: AppColors.borderLightGray,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Image.asset('assets/images/bank_accounts/add.png', width: 20, height: 20),
                        const SizedBox(width: 8),
                        const Text('Add Bank Account', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                      ],
                    ),
                    const SizedBox(height: 16),
                    AppDropdownSearchable<Bank>(
                      value: provider.selectedBank,
                      items: provider.banks
                          .map((b) => DropdownMenuItem<Bank>(value: b, child: Text(b.name)))
                          .toList(),
                      onChanged: provider.selectBank,
                      hint: const Text('Select Bank', style: TextStyle(fontSize: 16)),
                      isLoading: provider.isBanksLoading,
                    ),
                    const SizedBox(height: 16),
                    MyTextField(
                      labelText: 'Account Number',
                      keyboardType: TextInputType.number,
                      onChanged: provider.updateAccountNumber,
                      helperText: provider.resolvedAccountName == null
                          ? (provider.isResolving 
                              ? 'Resolving…' 
                              : (provider.hasResolutionError 
                                  ? 'Could not verify account details' 
                                  : '10 digits'))
                          : 'Account Name: ${provider.resolvedAccountName!}',
                    ),
                    const SizedBox(height: 100),
                    MyButton(
                      buttonText: provider.isSaving ? 'Saving…' : 'Add Account',
                      fullWidth: true,
                      isDisabled: !provider.canSave,
                      isLoading: provider.isSaving,
                      onTap: () async {
                        // Acquire navigator and provider reference before awaiting
                        final navigator = Navigator.of(context);
                        final provRef = context.read<BankAccountsProvider>();
                        final ok = await provider.saveAccount();
                        if (!context.mounted) return;
                        if (ok) {
                          ToastService.showSaveSuccess(context, itemName: 'Account');
                          if (navigator.canPop()) {
                            navigator.pop();
                          }
                          // Trigger background fetch after returning to list
                          Future.microtask(() => provRef.loadCustomerAccounts());
                        } else {
                          ToastService.showError(context, 'Failed to save account');
                        }
                      },
                    ),
                    const SizedBox(height: 40),
                  ],
                ),
              );
            },
          ),
        );
      },
    );
  }
}

class _EmptyState extends StatelessWidget {
  final VoidCallback onAdd;
  const _EmptyState({required this.onAdd});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          InkWell(
            onTap: onAdd,
            borderRadius: BorderRadius.circular(12),
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFFE8FFF1),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFFB8F6CF)),
              ),
              child: Row(
                children: [
                  Image.asset('assets/images/bank_accounts/add.png', width: 20, height: 20),
                  const SizedBox(width: 8),
                  const Expanded(
                    child: Text('Add New Account', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                  ),
                  const Icon(Icons.arrow_forward_ios, size: 16, color: Colors.black54),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}