import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart' show kDebugMode;
import 'package:provider/provider.dart';
import 'package:recycler_app_mobile/core/theme/app_colors.dart';
import 'package:recycler_app_mobile/core/components/my_button.dart';
import 'package:recycler_app_mobile/core/components/my_text_field.dart';
import 'package:recycler_app_mobile/core/components/toast_service.dart';
import 'package:recycler_app_mobile/core/config/api_keys.dart';
import 'package:recycler_app_mobile/core/services/google_places_service.dart';
import 'package:recycler_app_mobile/core/widgets/custom_google_places_field.dart';
import '../../data/models/customer_address.dart';
import '../providers/addresses_provider.dart';

/// Bottom sheet for selecting a saved address
class AddressSelectionBottomSheet extends StatefulWidget {
  final Function(CustomerAddress) onAddressSelected;

  const AddressSelectionBottomSheet({
    super.key,
    required this.onAddressSelected,
  });

  @override
  State<AddressSelectionBottomSheet> createState() => _AddressSelectionBottomSheetState();
}

class _AddressSelectionBottomSheetState extends State<AddressSelectionBottomSheet> {
  CustomerAddress? _selectedAddress;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final provider = context.read<AddressesProvider>();
      provider.loadCustomerAddresses();
      // Auto-select default address if exists
      if (provider.defaultAddress != null) {
        setState(() {
          _selectedAddress = provider.defaultAddress;
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: const BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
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
              Icon(Icons.location_on, size: 20, color: AppColors.brandGreen),
              SizedBox(width: 8),
              Text(
                'Select Saved Address',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Consumer<AddressesProvider>(
            builder: (context, provider, _) {
              if (provider.isAddressesLoading) {
                return const Center(
                  child: Padding(
                    padding: EdgeInsets.all(32.0),
                    child: CircularProgressIndicator(),
                  ),
                );
              }

              if (provider.addresses.isEmpty) {
                return Padding(
                  padding: const EdgeInsets.all(32.0),
                  child: Center(
                    child: Column(
                      children: [
                        const Icon(
                          Icons.location_off,
                          size: 48,
                          color: Colors.grey,
                        ),
                        const SizedBox(height: 16),
                        const Text(
                          'No saved addresses',
                          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'You can add addresses from your profile settings',
                          style: TextStyle(fontSize: 14, color: Colors.grey[600]),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
                );
              }

              return ConstrainedBox(
                constraints: BoxConstraints(
                  maxHeight: MediaQuery.of(context).size.height * 0.5,
                ),
                child: ListView.separated(
                  shrinkWrap: true,
                  itemCount: provider.addresses.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 12),
                  itemBuilder: (context, index) {
                    final addr = provider.addresses[index];
                    final isSelected = _selectedAddress?.id == addr.id;
                    
                    return InkWell(
                      onTap: () {
                        setState(() {
                          _selectedAddress = addr;
                        });
                      },
                      borderRadius: BorderRadius.circular(12),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                        decoration: BoxDecoration(
                          color: isSelected 
                              ? AppColors.brandGreen.withValues(alpha: 0.1)
                              : AppColors.fillLightGray,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: isSelected 
                                ? AppColors.brandGreen 
                                : Colors.transparent,
                            width: 2,
                          ),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              isSelected ? Icons.radio_button_checked : Icons.radio_button_unchecked,
                              color: isSelected ? AppColors.brandGreen : Colors.grey,
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Expanded(
                                        child: Text(
                                          addr.addressLine,
                                          style: TextStyle(
                                            fontSize: 16,
                                            fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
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
                          ],
                        ),
                      ),
                    );
                  },
                ),
              );
            },
          ),
          const SizedBox(height: 16),
          MyButton(
            buttonText: 'Use Selected Address',
            fullWidth: true,
            isDisabled: _selectedAddress == null,
            onTap: () {
              if (_selectedAddress != null) {
                widget.onAddressSelected(_selectedAddress!);
                Navigator.of(context).pop();
              }
            },
          ),
          const SizedBox(height: 12),
          OutlinedButton(
            onPressed: () => _openAddAddressSheet(context),
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.brandGreen,
              side: const BorderSide(color: AppColors.brandGreen),
              minimumSize: const Size(double.infinity, 48),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            child: const Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.add, size: 20),
                SizedBox(width: 8),
                Text('Add New Address', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
              ],
            ),
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }

  /// Open bottom sheet to add new address
  void _openAddAddressSheet(BuildContext context) {
    final provider = context.read<AddressesProvider>();
    provider.clearForm();
    final TextEditingController addressController = TextEditingController();
    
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
                      textEditingController: addressController,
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
                          addressController.text = prediction.description;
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
                        
                        try {
                          final ok = await provider.saveAddress();
                          if (!context.mounted) return;
                          
                          if (ok) {
                            ToastService.showSaveSuccess(context, itemName: 'Address');
                            if (navigator.canPop()) {
                              navigator.pop(); // Close add address sheet
                            }
                            // Reload addresses in parent sheet
                            Future.microtask(() => provRef.loadCustomerAddresses());
                          } else {
                            ToastService.showError(context, 'Failed to save address');
                          }
                        } catch (e) {
                          if (kDebugMode) {
                            print('❌ Error saving address: $e');
                          }
                          if (context.mounted) {
                            ToastService.showError(context, 'An error occurred while saving');
                          }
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

