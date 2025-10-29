import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter/foundation.dart' show kDebugMode;
import 'dart:io' show Platform;
import 'package:provider/provider.dart';
import 'package:recycler_app_mobile/core/components/app_top_bar.dart';
import 'package:recycler_app_mobile/core/components/my_button.dart';
import 'package:recycler_app_mobile/core/components/toast_service.dart';
import 'package:recycler_app_mobile/core/theme/app_colors.dart';
import 'package:recycler_app_mobile/core/utils/number_formatter.dart';
import 'package:recycler_app_mobile/core/utils/string_formatter.dart';
import 'package:recycler_app_mobile/core/routes/app_routes.dart';
import 'package:recycler_app_mobile/core/utils/image_utils.dart';
import 'package:recycler_app_mobile/features/customer/recycle/pages/widgets/add_edit_item_bottom_sheet.dart';

import '../data/models/material_item.dart';
import '../presentation/providers/locations_provider.dart';
import '../presentation/providers/submission_cart_provider.dart';
import 'package:recycler_app_mobile/core/components/app_dropdown.dart';
import 'package:recycler_app_mobile/features/customer/home/domain/repositories/submissions_repository.dart';

class SubmissionEntryPage extends StatefulWidget {
  final MaterialItem material;

  const SubmissionEntryPage({super.key, required this.material});

  @override
  State<SubmissionEntryPage> createState() => _SubmissionEntryPageState();
}

class _SubmissionEntryPageState extends State<SubmissionEntryPage> {
  int? _selectedLocationId;
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<LocationsProvider>().prefetchLocations();
    });
  }

  Future<void> _onContinue() async {
    final cart = context.read<SubmissionCartProvider>();
    cart.setLocationId(_selectedLocationId);
    if (!cart.hasRequiredFields) {
      ToastService.showError(
        context,
        'Please select a location and add at least one item with photo',
      );
      return;
    }

    setState(() => _isSubmitting = true);
    try {
      final repo = context.read<SubmissionsRepository>();
      final submission = await repo.createSubmission(
        locationId: cart.locationId!,
        items: cart.toCreatePayloadItems(),
      );

      if (!mounted) return;
      cart.clear();
      Navigator.pushNamed(
        context,
        AppRoutes.recycleSuccess,
        arguments: submission,
      );
    } catch (e) {
      ToastService.showError(
        context,
        'Failed to submit. Please try again.',
      );
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  void _openAddItemSheet({int? editIndex}) {
    final cart = context.read<SubmissionCartProvider>();
    final existing = editIndex != null ? cart.items[editIndex] : null;
    if (kDebugMode && Platform.isIOS) {
      debugPrint('[SubmissionEntry] openAddItemSheet editIndex=${editIndex?.toString() ?? 'null'}');
    }
    if (kDebugMode && Platform.isIOS) {
      debugPrint('[SubmissionEntry] bottomSheet config useRootNavigator=false, isDismissible=false, enableDrag=false');
    }
    final future = showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      useRootNavigator: Platform.isIOS ? false : false,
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
          Expanded(
            child: SingleChildScrollView(
              child: Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Drop-off Center',
                      style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                          color: AppColors.darkText),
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
                final isDisabled =
                    _selectedLocationId == null || cart.items.isEmpty || _isSubmitting;
                return MyButton(
                  buttonText: _isSubmitting ? 'Submitting...' : 'Request Pickup',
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
