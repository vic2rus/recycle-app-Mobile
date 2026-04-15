import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart' show kDebugMode;
import 'package:provider/provider.dart';
import 'package:recycler_app_mobile/core/components/app_top_bar.dart';
import 'package:recycler_app_mobile/core/components/my_button.dart';
import 'package:recycler_app_mobile/core/components/my_text_field.dart';
import 'package:recycler_app_mobile/core/theme/app_colors.dart';
import 'package:recycler_app_mobile/core/components/toast_service.dart';
import 'package:recycler_app_mobile/core/services/google_places_service.dart';
import 'package:recycler_app_mobile/core/config/api_keys.dart';
import 'package:recycler_app_mobile/core/widgets/custom_google_places_field.dart';
import '../providers/addresses_provider.dart';

/// Page for managing customer addresses
class CustomerAddressesPage extends StatefulWidget {
  const CustomerAddressesPage({super.key});

  @override
  State<CustomerAddressesPage> createState() => _CustomerAddressesPageState();
}

class _CustomerAddressesPageState extends State<CustomerAddressesPage> {
  // Stable controller for the Google Places autocomplete field.
  // Must live in State so it isn't recreated on every provider notifyListeners().
  late final TextEditingController _addressController;

  @override
  void initState() {
    super.initState();
    _addressController = TextEditingController();
    // Trigger fetch on page open
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<AddressesProvider>().loadCustomerAddresses();
    });
  }

  @override
  void dispose() {
    _addressController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      body: SafeArea(
        child: Column(
          children: [
            const AppTopBar(title: 'Saved Addresses', showBack: true),
            Expanded(
              child: Consumer<AddressesProvider>(
                builder: (context, provider, _) {
                  if (provider.isAddressesLoading) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  if (provider.addressesError != null) {
                    return Center(
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.wifi_off, size: 48, color: AppColors.greyText),
                            const SizedBox(height: 12),
                            const Text(
                              'Could not load addresses',
                              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'Check your connection and try again.',
                              style: const TextStyle(fontSize: 14, color: AppColors.greyText),
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 16),
                            TextButton(
                              onPressed: () => provider.loadCustomerAddresses(),
                              child: const Text('Retry'),
                            ),
                          ],
                        ),
                      ),
                    );
                  }
                  if (provider.addresses.isEmpty) {
                    return _EmptyState(onAdd: () => _openAddSheet(context));
                  }
                  return Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      children: [
                        Expanded(
                          child: ListView.separated(
                            itemCount: provider.addresses.length,
                            separatorBuilder: (_, __) => const SizedBox(height: 12),
                            itemBuilder: (context, index) {
                              final addr = provider.addresses[index];
                              return Container(
                                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                                decoration: BoxDecoration(
                                  color: AppColors.fillLightGray,
                                  borderRadius: BorderRadius.circular(12),
                                  border: addr.isDefault
                                      ? Border.all(color: AppColors.brandGreen, width: 2)
                                      : null,
                                ),
                                child: Row(
                                  children: [
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Row(
                                            children: [
                                              Expanded(
                                                child: Text(
                                                  addr.addressLine,
                                                  style: const TextStyle(
                                                    fontSize: 16,
                                                    fontWeight: FontWeight.w600,
                                                  ),
                                                  maxLines: 2,
                                                  overflow: TextOverflow.ellipsis,
                                                ),
                                              ),
                                              if (addr.isDefault) ...[
                                                const SizedBox(width: 8),
                                                Container(
                                                  padding: const EdgeInsets.symmetric(
                                                    horizontal: 8,
                                                    vertical: 4,
                                                  ),
                                                  decoration: BoxDecoration(
                                                    color: AppColors.brandGreen,
                                                    borderRadius: BorderRadius.circular(4),
                                                  ),
                                                  child: const Text(
                                                    'DEFAULT',
                                                    style: TextStyle(
                                                      color: AppColors.white,
                                                      fontSize: 10,
                                                      fontWeight: FontWeight.bold,
                                                    ),
                                                  ),
                                                ),
                                              ],
                                            ],
                                          ),
                                          if (addr.notes != null && addr.notes!.isNotEmpty) ...[
                                            const SizedBox(height: 4),
                                            Text(
                                              addr.notes!,
                                              style: const TextStyle(color: Colors.black54, fontSize: 14),
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                          ],
                                        ],
                                      ),
                                    ),
                                    if (!addr.isDefault && addr.id != null)
                                      InkWell(
                                        onTap: () async {
                                          final confirmed = await showDialog<bool>(
                                            context: context,
                                            builder: (ctx) {
                                              return AlertDialog(
                                                backgroundColor: AppColors.white,
                                                title: const Text('Set as Default'),
                                                content: const Text('Set this address as your default address?'),
                                                actions: [
                                                  TextButton(
                                                    onPressed: () => Navigator.of(ctx).pop(false),
                                                    child: const Text('Cancel'),
                                                  ),
                                                  TextButton(
                                                    onPressed: () => Navigator.of(ctx).pop(true),
                                                    child: const Text('Set Default'),
                                                  ),
                                                ],
                                              );
                                            },
                                          ) ?? false;
                                          if (!confirmed) return;
                                          final ok = await context.read<AddressesProvider>().setAsDefault(addr.id!);
                                          if (!mounted) return;
                                          if (ok) {
                                            ToastService.showSuccess(context, 'Default address updated');
                                          } else {
                                            ToastService.showError(context, 'Failed to update default address');
                                          }
                                        },
                                        child: const Padding(
                                          padding: EdgeInsets.all(8.0),
                                          child: Icon(Icons.star_outline, color: Colors.grey),
                                        ),
                                      ),
                                    if (addr.id != null)
                                      InkWell(
                                        onTap: () async {
                                          final confirmed = await showDialog<bool>(
                                            context: context,
                                            builder: (ctx) {
                                              return AlertDialog(
                                                backgroundColor: AppColors.white,
                                                title: const Text('Delete Address'),
                                                content: const Text('Delete this address? This action cannot be undone.'),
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
                                          final ok = await context.read<AddressesProvider>().deleteAddressById(addr.id!);
                                          if (!mounted) return;
                                          if (ok) {
                                            ToastService.showDeleteSuccess(context, itemName: 'Address');
                                          } else {
                                            ToastService.showError(context, 'Failed to delete address');
                                          }
                                        },
                                        child: const Padding(
                                          padding: EdgeInsets.all(8.0),
                                          child: Icon(Icons.delete_outline, color: Colors.red),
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
                          buttonText: 'Add New Address',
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

  /// Open bottom sheet to add new address
  void _openAddSheet(BuildContext context) {
    final provider = context.read<AddressesProvider>();
    provider.clearForm();
    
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
          child: Consumer<AddressesProvider>(
            builder: (context, provider, _) {
              return Container(
                padding: const EdgeInsets.all(16),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Drag handle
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
                    const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.add_location, size: 20, color: AppColors.brandGreen),
                        SizedBox(width: 8),
                        Text('Add New Address', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                      ],
                    ),
                    const SizedBox(height: 16),
                    
                    // Google Places autocomplete with error handling
                    CustomGooglePlacesField(
                      textEditingController: _addressController,
                      googleAPIKey: ApiKeys.googlePlacesApiKey,
                      hintText: 'Search for address',
                      getPlaceDetailWithLatLng: (PlacePrediction prediction) {
                        try {
                          provider.setAddressData(
                            addressLine: prediction.description,
                            latitude: prediction.lat ?? '',
                            longitude: prediction.lng ?? '',
                          );
                        } catch (e) {
                          if (kDebugMode) {
                            debugPrint('❌ Error in getPlaceDetailWithLatLng: $e');
                          }
                          ToastService.showError(context, 'Failed to get address details');
                        }
                      },
                      itemClick: (PlacePrediction prediction) {
                        try {
                          provider.updateAddressLine(prediction.description);
                        } catch (e) {
                          if (kDebugMode) {
                            debugPrint('❌ Error in itemClick: $e');
                          }
                        }
                      },
                    ),
                    const SizedBox(height: 16),
                    MyTextField(
                      labelText: 'Notes (Optional)',
                      hintText: 'e.g., Ring doorbell twice',
                      onChanged: provider.updateNotes,
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Checkbox(
                          value: provider.isDefault,
                          onChanged: (value) => provider.updateIsDefault(value ?? false),
                          activeColor: AppColors.brandGreen,
                        ),
                        const Text('Set as default address'),
                      ],
                    ),
                    const SizedBox(height: 100),
                    MyButton(
                      buttonText: provider.isSaving ? 'Saving…' : 'Save Address',
                      fullWidth: true,
                      isDisabled: !provider.canSave,
                      isLoading: provider.isSaving,
                      onTap: () async {
                        final navigator = Navigator.of(context);
                        final provRef = context.read<AddressesProvider>();
                        final ok = await provider.saveAddress();
                        if (!context.mounted) return;
                        if (ok) {
                          ToastService.showSaveSuccess(context, itemName: 'Address');
                          if (navigator.canPop()) {
                            navigator.pop();
                          }
                          Future.microtask(() => provRef.loadCustomerAddresses());
                        } else {
                          ToastService.showError(context, 'Failed to save address');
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

/// Empty state widget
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
                  const Icon(Icons.add_location, size: 20, color: AppColors.brandGreen),
                  const SizedBox(width: 8),
                  const Expanded(
                    child: Text('Add New Address', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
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

