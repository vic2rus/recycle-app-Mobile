import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter/foundation.dart' show kDebugMode;
import 'dart:io' show Platform;
import 'package:provider/provider.dart';
import 'package:recycler_app_mobile/core/components/app_top_bar.dart';
import 'package:recycler_app_mobile/core/components/my_button.dart';
import 'package:recycler_app_mobile/core/components/toast_service.dart';
import 'package:recycler_app_mobile/core/network/network_exceptions.dart';
import 'package:recycler_app_mobile/core/theme/app_colors.dart';
import 'package:recycler_app_mobile/core/utils/number_formatter.dart';
import 'package:recycler_app_mobile/core/utils/string_formatter.dart';
import 'package:recycler_app_mobile/core/routes/app_routes.dart';
import 'package:recycler_app_mobile/core/utils/image_utils.dart';
import 'package:recycler_app_mobile/features/customer/recycle/pages/widgets/add_edit_item_bottom_sheet.dart';
import 'package:recycler_app_mobile/core/services/google_places_service.dart';
import 'package:recycler_app_mobile/core/widgets/custom_google_places_field.dart';

import '../data/models/material_item.dart';
import '../presentation/providers/locations_provider.dart';
import '../presentation/providers/submission_cart_provider.dart';
import 'package:recycler_app_mobile/core/components/app_dropdown.dart';
import 'package:recycler_app_mobile/features/customer/home/domain/repositories/submissions_repository.dart';
import 'package:recycler_app_mobile/features/customer/addresses/presentation/widgets/address_selection_bottom_sheet.dart';
import 'package:recycler_app_mobile/core/config/api_keys.dart';

class SubmissionEntryPage extends StatefulWidget {
  final MaterialItem material;

  const SubmissionEntryPage({super.key, required this.material});

  @override
  State<SubmissionEntryPage> createState() => _SubmissionEntryPageState();
}

class _SubmissionEntryPageState extends State<SubmissionEntryPage> {
  int? _selectedLocationId;
  bool _isSubmitting = false;
  int _activeTab = 0; // 0 = Pickup, 1 = Drop-off
  final TextEditingController _addressController = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<LocationsProvider>().refreshLocations();
      // Set default type to pickup
      context.read<SubmissionCartProvider>().setType('pickup');
      setState(() {
        _activeTab = 0; // Start with pickup tab
      });
    });
  }

  @override
  void dispose() {
    _addressController.dispose();
    super.dispose();
  }

  Future<void> _onContinue() async {
    final cart = context.read<SubmissionCartProvider>();
    cart.setLocationId(_selectedLocationId);
    
    if (!cart.hasRequiredFields) {
      String errorMessage = 'Please ';
      if (cart.items.isEmpty) {
        errorMessage += 'add at least one item with photo';
      } else if (_selectedLocationId == null) {
        errorMessage += 'select a location';
      } else if (cart.type == 'pickup' && cart.pickupAddressLine == null) {
        errorMessage += 'enter or select a pickup address';
      } else {
        errorMessage += 'complete all required fields';
      }
      
      ToastService.showError(context, errorMessage);
      return;
    }

    setState(() => _isSubmitting = true);
    try {
      final repo = context.read<SubmissionsRepository>();
      final submission = await repo.createSubmission(
        type: cart.type,
        locationId: cart.locationId, // Optional for pickup, will be null
        items: cart.toCreatePayloadItems(),
        customerAddressId: cart.customerAddressId,
        pickupAddressLine: cart.pickupAddressLine,
        pickupLatitude: cart.pickupLatitude,
        pickupLongitude: cart.pickupLongitude,
        pickupNotes: cart.pickupNotes,
      );

      if (!mounted) return;
      cart.clear();
      Navigator.pushNamed(
        context,
        AppRoutes.recycleSuccess,
        arguments: submission,
      );
    } catch (e) {
      if (kDebugMode) print('Submission error: $e');
      if (!mounted) return;
      final message = e is NetworkException
          ? e.message
          : 'Failed to submit. Please try again.';
      ToastService.showError(context, message);
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  /// Build tabs widget
  Widget _buildTabs() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 20.0),
      child: Container(
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          color: AppColors.pointsHistoryTabBgColor,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            _buildTabButton('Pickup', 0),
            _buildTabButton('Drop-off', 1),
          ],
        ),
      ),
    );
  }

  /// Build individual tab button
  Widget _buildTabButton(String label, int index) {
    final bool isActive = _activeTab == index;
    return Expanded(
      child: GestureDetector(
        onTap: () {
          setState(() {
            _activeTab = index;
            // Update cart type
            final cart = context.read<SubmissionCartProvider>();
            cart.setType(index == 0 ? 'pickup' : 'dropoff');
            if (index == 1) {
              // Clear pickup address when switching to dropoff
              cart.clearPickupAddress();
              _addressController.clear();
            }
          });
        },
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: isActive ? AppColors.white : Colors.transparent,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 14,
              fontWeight: isActive ? FontWeight.w600 : FontWeight.w400,
              color: isActive ? AppColors.black : AppColors.black.withValues(alpha: 0.6),
            ),
          ),
        ),
      ),
    );
  }

  /// Build pickup tab content
  List<Widget> _buildPickupContent() {
    return [
      const Text(
        'Location',
        style: TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w500,
          color: AppColors.darkText,
        ),
      ),
      const SizedBox(height: 12),
      Consumer<LocationsProvider>(
        builder: (context, provider, _) {
          final isLoading = provider.isLoading;
          final locations = provider.locations;
          final items = locations
              .map((l) => DropdownMenuItem<int>(
                  value: l.id, child: Text(l.name)))
              .toList();
          return AppDropdown<int>(
            value: _selectedLocationId,
            items: items,
            onChanged: (value) {
              setState(() => _selectedLocationId = value);
              context
                  .read<SubmissionCartProvider>()
                  .setLocationId(value);
            },
            hint: const Text('Select a location'),
            isLoading: isLoading,
            primaryGroupBy: (id) {
              try {
                final l =
                    locations.firstWhere((loc) => loc.id == id);
                final name = l.stateName?.trim();
                return (name == null || name.isEmpty)
                    ? 'Other'
                    : name;
              } catch (_) {
                return 'Other';
              }
            },
            secondaryGroupBy: (id) {
              try {
                final l =
                    locations.firstWhere((loc) => loc.id == id);
                final name = l.lgaName?.trim();
                return (name == null || name.isEmpty)
                    ? 'Other'
                    : name;
              } catch (_) {
                return 'Other';
              }
            },
          );
        },
      ),
      const SizedBox(height: 24),
      
      // Google Places autocomplete with error handling
      CustomGooglePlacesField(
        textEditingController: _addressController,
        googleAPIKey: ApiKeys.googlePlacesApiKey,
        topLabelText: 'Pickup Address',
        hintText: 'Enter pickup address',
        isRequired: true,
        getPlaceDetailWithLatLng: (PlacePrediction prediction) {
          try {
            final cart = context.read<SubmissionCartProvider>();
            cart.setPickupAddressInline(
              addressLine: prediction.description,
              latitude: prediction.lat ?? '',
              longitude: prediction.lng ?? '',
            );
          } catch (e) {
            if (kDebugMode) {
              debugPrint('❌ Error in getPlaceDetailWithLatLng: $e');
            }
            if (mounted) {
              ToastService.showError(context, 'Failed to get address details');
            }
          }
        },
        itemClick: (PlacePrediction prediction) {
          try {
            _addressController.text = prediction.description;
          } catch (e) {
            if (kDebugMode) {
              debugPrint('❌ Error in itemClick: $e');
            }
          }
        },
      ),
      const SizedBox(height: 12),
      // Link to select from saved addresses
      Consumer<SubmissionCartProvider>(
        builder: (context, cart, _) {
          if (cart.pickupAddressLine != null && cart.customerAddressId != null) {
            return Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.brandGreen.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: AppColors.brandGreen),
              ),
              child: Row(
                children: [
                  const Icon(Icons.check_circle, color: AppColors.brandGreen, size: 20),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Using saved address',
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        color: AppColors.brandGreen,
                      ),
                    ),
                  ),
                  TextButton(
                    onPressed: () => _openSavedAddressesSheet(),
                    child: const Text('Change'),
                  ),
                ],
              ),
            );
          }
          return InkWell(
            onTap: () => _openSavedAddressesSheet(),
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: const Row(
                children: [
                  Icon(Icons.bookmark, color: AppColors.brandGreen, size: 20),
                  SizedBox(width: 8),
                  Text(
                    'Select from saved addresses',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: AppColors.brandGreen,
                      decoration: TextDecoration.underline,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    ];
  }

  /// Build drop-off tab content
  List<Widget> _buildDropoffContent() {
    return [
      const Text(
        'Drop-off Center',
        style: TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w500,
          color: AppColors.darkText,
        ),
      ),
      const SizedBox(height: 12),
      Consumer<LocationsProvider>(
        builder: (context, provider, _) {
          final isLoading = provider.isLoading;
          final locations = provider.locations;
          final items = locations
              .map((l) => DropdownMenuItem<int>(
                  value: l.id, child: Text(l.name)))
              .toList();
          return AppDropdown<int>(
            value: _selectedLocationId,
            items: items,
            onChanged: (value) {
              setState(() => _selectedLocationId = value);
              context
                  .read<SubmissionCartProvider>()
                  .setLocationId(value);
            },
            hint: const Text('Select a location'),
            isLoading: isLoading,
            primaryGroupBy: (id) {
              try {
                final l =
                    locations.firstWhere((loc) => loc.id == id);
                final name = l.stateName?.trim();
                return (name == null || name.isEmpty)
                    ? 'Other'
                    : name;
              } catch (_) {
                return 'Other';
              }
            },
            secondaryGroupBy: (id) {
              try {
                final l =
                    locations.firstWhere((loc) => loc.id == id);
                final name = l.lgaName?.trim();
                return (name == null || name.isEmpty)
                    ? 'Other'
                    : name;
              } catch (_) {
                return 'Other';
              }
            },
          );
        },
      ),
    ];
  }

  /// Open saved addresses bottom sheet
  void _openSavedAddressesSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return AddressSelectionBottomSheet(
          onAddressSelected: (address) {
            final cart = context.read<SubmissionCartProvider>();
            cart.setPickupAddressFromSaved(
              customerAddressId: address.id!,
              addressLine: address.addressLine,
              latitude: address.latitude,
              longitude: address.longitude,
              notes: address.notes,
            );
            _addressController.text = address.addressLine;
            setState(() {});
          },
        );
      },
    );
  }

  void _openAddItemSheet({int? editIndex}) {
    final cart = context.read<SubmissionCartProvider>();
    final existing = editIndex != null ? cart.items[editIndex] : null;
    if (kDebugMode && Platform.isIOS) {
      debugPrint('[SubmissionEntry] openAddItemSheet editIndex=${editIndex?.toString() ?? 'null'}');
    }
    if (kDebugMode && Platform.isIOS) {
      debugPrint('[SubmissionEntry] bottomSheet config useRootNavigator=true, isDismissible=false (iOS), enableDrag=false (iOS)');
    }
    final future = showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      useRootNavigator: true,
      isDismissible: Platform.isIOS ? false : true,
      enableDrag: Platform.isIOS ? false : true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (ctx) {
        if (kDebugMode && Platform.isIOS) {
          debugPrint('[SubmissionEntry] bottomSheet builder (iOS)');
        }
        return AddEditItemBottomSheet(
          material: widget.material,
          initialQuantity: existing?.quantity,
          initialImageBase64: existing?.imageBase64,
          editIndex: editIndex,
          onSaved: (selectedMaterial, qty, base64, points) {
            if (editIndex != null) {
              // Prevent changing to a material that already exists in another item
              final existsElsewhere = cart.items.asMap().entries.any((entry) =>
                  entry.key != editIndex &&
                  entry.value.material.id == selectedMaterial.id);
              if (existsElsewhere) {
                ToastService.showError(
                    context, 'This material is already added');
                return;
              }
              cart.updateItemAt(
                editIndex,
                material: selectedMaterial,
                quantity: qty,
                imageBase64: base64,
                computedPoints: points,
              );
            } else {
              // Prevent adding duplicate material
              final exists =
                  cart.items.any((i) => i.material.id == selectedMaterial.id);
              if (exists) {
                ToastService.showError(
                    context, 'This material is already added');
                return;
              }
              cart.addItem(
                selectedMaterial,
                qty,
                imageBase64: base64,
                computedPoints: points,
              );
            }
            setState(() {});
          },
        );
      },
    );
    future.whenComplete(() {
      if (kDebugMode && Platform.isIOS) {
        debugPrint('[SubmissionEntry] bottomSheet dismissed');
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final material = widget.material;
    final title =
        '${StringFormatter.capitalizeFirstLetter(material.name)} Recycle';

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.dark,
        statusBarBrightness: Brightness.light,
      ),
      child: Scaffold(
        backgroundColor: AppColors.white,
        body: Column(
        children: [
          AppTopBar(title: title, showBack: true),
          _buildTabs(),
          Expanded(
            child: SingleChildScrollView(
              child: Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Conditionally show pickup or drop-off content
                    if (_activeTab == 0) ..._buildPickupContent() else ..._buildDropoffContent(),
                    const SizedBox(height: 20),
                    const Text(
                      'Items',
                      style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                          color: AppColors.darkText),
                    ),
                    const SizedBox(height: 12),
                    Consumer<SubmissionCartProvider>(
                      builder: (context, cart, _) {
                        if (cart.items.isEmpty) {
                          return GestureDetector(
                            onTap: () => _openAddItemSheet(),
                            child: Container(
                              padding: const EdgeInsets.symmetric(vertical: 20),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(color: AppColors.brandGreen),
                              ),
                              child: const Center(
                                child: Text(
                                  '+ Add New Item',
                                  style: TextStyle(
                                      color: AppColors.brandGreen,
                                      fontWeight: FontWeight.w600),
                                ),
                              ),
                            ),
                          );
                        }
                        return Column(
                          children: [
                            for (final entry in cart.items.asMap().entries) ...[
                              Container(
                                padding: const EdgeInsets.symmetric(vertical: 12),
                                decoration: BoxDecoration(
                                  border: Border(
                                      bottom: BorderSide(
                                          color: AppColors.borderLightGray)),
                                ),
                                child: Row(
                                  children: [
                                    Container(
                                      width: 44,
                                      height: 44,
                                      decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(8),
                                        color: AppColors.borderLightGray
                                            .withValues(alpha: 0.2),
                                      ),
                                      child: ClipRRect(
                                        borderRadius: BorderRadius.circular(8),
                                        child: entry.value.imageBase64 != null
                                            ? Image.memory(
                                                base64Decode(
                                                    ImageUtils.removeDataUriPrefix(
                                                        entry.value.imageBase64!
                                                    )
                                                ),
                                                fit: BoxFit.cover)
                                            : const Icon(Icons.image,
                                                color: AppColors.black87),
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            entry.value.material.name,
                                            style: const TextStyle(
                                                fontSize: 14,
                                                fontWeight: FontWeight.w600,
                                                color: AppColors.black),
                                          ),
                                          const SizedBox(height: 2),
                                          Text(
                                            '${NumberFormatter.formatWithCommas(entry.value.quantity)} units',
                                            style: const TextStyle(
                                                fontSize: 12,
                                                color: AppColors.black87),
                                          ),
                                        ],
                                      ),
                                    ),
                                    Text(
                                      '${NumberFormatter.formatWithCommas(entry.value.computedPoints ?? 0)} pt',
                                      style: const TextStyle(
                                          fontSize: 14,
                                          fontWeight: FontWeight.w600,
                                          color: AppColors.brandGreen),
                                    ),
                                    IconButton(
                                      icon: const Icon(Icons.edit_outlined),
                                      onPressed: () => _openAddItemSheet(
                                          editIndex: entry.key),
                                    ),
                                    IconButton(
                                      icon: const Icon(Icons.delete_outline),
                                      onPressed: () => context
                                          .read<SubmissionCartProvider>()
                                          .removeItemAt(entry.key),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                            const SizedBox(height: 24),
                            GestureDetector(
                              onTap: () => _openAddItemSheet(),
                              child: Container(
                                padding:
                                    const EdgeInsets.symmetric(vertical: 14),
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(12),
                                  border:
                                      Border.all(color: AppColors.brandGreen),
                                ),
                                child: const Center(
                                  child: Text(
                                    '+ Add New Item',
                                    style: TextStyle(
                                        color: AppColors.brandGreen,
                                        fontWeight: FontWeight.w600),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        );
                      },
                    ),
                    const SizedBox(height: 24),
                    Consumer<SubmissionCartProvider>(
                      builder: (context, cart, _) {
                        return Container(
                          padding: const EdgeInsets.only(top: 24),
                          decoration: BoxDecoration(
                            border: Border(
                                top: BorderSide(
                                    color: AppColors.borderLightGray,
                                    width: 1)),
                          ),
                          child: Row(
                            children: [
                              const Expanded(
                                child: Text('Points',
                                    style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 16)),
                              ),
                              Text(
                                NumberFormatter.formatWithCommas(
                                    cart.computedTotalPoints),
                                style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: AppColors.brandGreen,
                                    fontSize: 16),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                    const SizedBox(height: 20),
                  ],
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 48),
            child: Consumer<SubmissionCartProvider>(
              builder: (context, cart, _) {
                final isDisabled = !cart.hasRequiredFields || _isSubmitting;
                final buttonText = _isSubmitting 
                    ? 'Submitting...' 
                    : (_activeTab == 0 ? 'Request Pickup' : 'Submit Drop-off');
                
                return MyButton(
                  buttonText: buttonText,
                  onTap: _onContinue,
                  isDisabled: isDisabled,
                  isLoading: _isSubmitting,
                  backgroundColor: AppColors.accent,
                  foregroundColor: AppColors.black,
                  fullWidth: true,
                );
              },
            ),
          ),
        ],
      ),
      ),
    );
  }
}
