import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart' show kDebugMode;
import 'dart:io' show Platform;
import 'package:flutter_svg/flutter_svg.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'package:recycler_app_mobile/core/components/my_button.dart';
import 'package:recycler_app_mobile/core/components/toast_service.dart';
import 'package:recycler_app_mobile/core/theme/app_colors.dart';
import 'package:recycler_app_mobile/core/utils/number_formatter.dart';
import 'package:recycler_app_mobile/core/utils/string_formatter.dart';
import 'package:recycler_app_mobile/core/utils/image_utils.dart';
import 'package:recycler_app_mobile/core/components/app_dropdown_no_search.dart';
import 'package:recycler_app_mobile/core/navigation/navigator_key.dart';
import '../../../home/domain/repositories/submissions_repository.dart';
import '../../data/models/material_item.dart';
import '../../presentation/providers/materials_provider.dart';
import '../../presentation/providers/submission_cart_provider.dart';

class AddEditItemBottomSheet extends StatefulWidget {
  final MaterialItem material;
  final int? initialQuantity;
  final String? initialImageBase64;
  final int? editIndex;
  final void Function(MaterialItem material, int quantity, String imageBase64,
      int computedPoints) onSaved;

  const AddEditItemBottomSheet({
    super.key,
    required this.material,
    this.initialQuantity,
    this.initialImageBase64,
    this.editIndex,
    required this.onSaved,
  });

  @override
  State<AddEditItemBottomSheet> createState() => _AddEditItemBottomSheetState();
}

class _AddEditItemBottomSheetState extends State<AddEditItemBottomSheet> {
  int _quantity = 0;
  int _computedPoints = 0;
  bool _isPreviewLoading = false;

  Uint8List? _localImageBytes;
  String? _imageBase64;
  bool _isProcessingImage = false;

  late final TextEditingController _quantityController;
  late final SubmissionsRepository _repo;

  // Material selection state
  MaterialItem? _selectedMaterial;
  bool _isPointsPerMaterialLoading = false;
  final Map<int, int> _pointsPerUnitByMaterialId = <int, int>{};

  void _dLog(String msg) {
    if (kDebugMode && Platform.isIOS) {
      debugPrint('[RecycleSheet] $msg');
    }
  }

  @override
  void initState() {
    super.initState();
    _quantity = widget.initialQuantity ?? 0;
    _imageBase64 = widget.initialImageBase64;
    _quantityController = TextEditingController(text: (_quantity).toString());
    _repo = context.read<SubmissionsRepository>();
    _selectedMaterial = widget.material;
    // Populate local image bytes for preview when editing existing item
    if (_imageBase64 != null && _imageBase64!.isNotEmpty) {
      try {
        // Remove data URI prefix if it exists before decoding
        final pureBase64 = ImageUtils.removeDataUriPrefix(_imageBase64!);
        _localImageBytes = base64Decode(pureBase64);
      } catch (_) {
        // If decode fails, leave preview empty
      }
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _alignSelectedMaterialInstanceWithProvider();
      _loadPointsPerUnitForMaterials();
      _updatePreview();
    });
    _dLog('init: qty=$_quantity, hasImage=${_imageBase64 != null && _imageBase64!.isNotEmpty}');
  }

  @override
  void dispose() {
    _dLog('dispose');
    _quantityController.dispose();
    super.dispose();
  }

  void _alignSelectedMaterialInstanceWithProvider() {
    final materials = context.read<MaterialsProvider>().materials;
    try {
      final match = materials.firstWhere((m) => m.id == widget.material.id);
      setState(() => _selectedMaterial = match);
    } catch (_) {
      // keep existing
    }
  }

  Future<void> _loadPointsPerUnitForMaterials() async {
    final materials = context.read<MaterialsProvider>().materials;
    if (materials.isEmpty) return;
    setState(() => _isPointsPerMaterialLoading = true);
    try {
      final items = materials
          .map((m) => {
                'material_id': m.id,
                'quantity': 1,
              })
          .toList();
      final preview = await _repo.previewSubmission(items: items);
      final map = <int, int>{};
      for (final item in preview.items) {
        map[item.materialId] = item.pointsPerUnit;
      }
      setState(() {
        _pointsPerUnitByMaterialId.clear();
        _pointsPerUnitByMaterialId.addAll(map);
      });
    } catch (e) {
      if (!mounted) return;
      // Silent fail; dropdown will show names without points
    } finally {
      if (mounted) setState(() => _isPointsPerMaterialLoading = false);
    }
  }

  Future<void> _updatePreview() async {
    if (_quantity <= 0 || _selectedMaterial == null) {
      setState(() {
        _computedPoints = 0;
      });
      return;
    }
    _dLog('preview:start materialId=${_selectedMaterial?.id ?? 'null'}, qty=$_quantity');
    setState(() => _isPreviewLoading = true);
    try {
      final preview = await _repo.previewSubmission(items: [
        {
          'material_id': _selectedMaterial!.id,
          'quantity': _quantity,
        }
      ]);
      setState(() {
        _computedPoints = preview.capAppliedTotalPoints > 0
            ? preview.capAppliedTotalPoints
            : preview.proposedTotalPoints;
      });
      _dLog('preview:done points=$_computedPoints');
    } catch (e) {
      if (!mounted) return;
      _dLog('preview:error $e');
      ToastService.showError(context, 'Failed to preview points: $e');
    } finally {
      if (mounted) setState(() => _isPreviewLoading = false);
      _dLog('preview:end');
    }
  }

  /// Captures a photo using the device camera and updates the image state
  ///
  /// Intent: Handle photo capture, encode to base64 with proper data URI prefix
  /// Inputs: None (uses ImagePicker)
  /// Outputs: Updates _localImageBytes and _imageBase64 state
  /// Side effects: Updates UI state, shows toast on error
  Future<void> _capturePhoto() async {
    if (!mounted) return;
    setState(() => _isProcessingImage = true);
    try {
      _dLog('capture:start');
      final sw = Stopwatch()..start();
      final picker = ImagePicker();
      // Capture with compression and bounded resolution to reduce upload size
      final XFile? file = await picker.pickImage(
        source: ImageSource.camera,
        imageQuality: 60, // slightly lower quality to shrink size
        maxWidth: 1280,   // cap width to reduce payload size
        maxHeight: 1280,  // cap height to reduce payload size
      );
      _dLog('capture:picker_returned file=${file != null}');
      if (file == null) {
        if (!mounted) return;
        setState(() => _isProcessingImage = false);
        _dLog('capture:cancelled');
        return;
      }
      final bytes = await file.readAsBytes();
      _dLog('capture:read_bytes len=${bytes.length}');
      final String base64String = base64Encode(bytes);
      _dLog('capture:base64_done elapsed_ms=${sw.elapsedMilliseconds}');

      if (!mounted) return;
      setState(() {
        _localImageBytes = bytes;
        _imageBase64 = ImageUtils.addDataUriPrefix(base64String, bytes);
      });
      _dLog('capture:set_state preview_updated');
    } catch (e) {
      if (!mounted) return;
      _dLog('capture:error $e');
      ToastService.showError(context, 'Failed to capture image: $e');
    } finally {
      if (mounted) {
        setState(() => _isProcessingImage = false);
        _dLog('capture:end');
      }
    }
  }

  /// Saves the item with the current state values
  ///
  /// Intent: Validate inputs and pass data to parent callback with proper data URI prefix
  /// Inputs: Current form state (_selectedMaterial, _quantity, _imageBase64)
  /// Outputs: Calls widget.onSaved callback with validated data
  /// Side effects: Shows error toast if validation fails, closes bottom sheet on success
  void _save() {
    final ctx = navigatorKey.currentContext;
    if (ctx == null) {
      _dLog('save:ctx_null');
      return;
    }
    if (_selectedMaterial == null) {
      _dLog('save:error no_material');
      ToastService.showError(ctx, 'Please select a material');
      return;
    }
    if (_quantity <= 0 || _imageBase64 == null || _imageBase64!.isEmpty) {
      _dLog('save:error invalid_inputs');
      ToastService.showError(ctx, 'Add photo and quantity');
      return;
    }
    // Check minimum quantity
    if (_quantity < _selectedMaterial!.minimumQuantity) {
      _dLog('save:error below_minimum');
      ToastService.showError(ctx, 'Quantity must be at least ${_selectedMaterial!.minimumQuantity} units');
      return;
    }

    // Ensure the imageBase64 has the proper data URI prefix before saving
    String finalImageBase64 = _imageBase64!;
    if (_localImageBytes != null &&
        !finalImageBase64.startsWith('data:image/')) {
      finalImageBase64 =
          ImageUtils.addDataUriPrefix(finalImageBase64, _localImageBytes!);
    }

    widget.onSaved(
        _selectedMaterial!, _quantity, finalImageBase64, _computedPoints);
    _dLog('save:pop');
    Navigator.pop(ctx);
  }

  void _increment() {
    setState(() {
      _quantity += 1;
      _quantityController.text = _quantity.toString();
    });
    _updatePreview();
  }

  void _decrement() {
    if (_quantity <= 0) return;
    setState(() {
      _quantity -= 1;
      _quantityController.text = _quantity.toString();
    });
    _updatePreview();
  }

  void _onQuantityTyped(String value) {
    final parsed = int.tryParse(value.replaceAll(',', '')) ?? 0;
    setState(() => _quantity = parsed);
    _updatePreview();
  }

  Widget _buildEmptyMaterialsState(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        border: Border.all(
          color: AppColors.borderLightGray,
        ),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          const Text(
            'No more materials available',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: AppColors.black87,
            ),
            textAlign: TextAlign.center,
          ),
          const Text(
            'You\'ve added all available materials',
            style: TextStyle(
              fontSize: 14,
              color: AppColors.greyText,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.only(
          left: 24,
          right: 24,
          bottom: MediaQuery.of(context).viewInsets.bottom + 24,
          top: 16,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 42,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.borderLightGray,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Add Item',
                  style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: AppColors.black),
                ),
                IconButton(
                  icon: const Icon(Icons.close, color: AppColors.black87),
                  onPressed: () => Navigator.pop(context),
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                  iconSize: 24,
                ),
              ],
            ),
            const SizedBox(height: 12),

            // Material selection
            const Text(
              'Material',
              style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: AppColors.darkText),
            ),
            const SizedBox(height: 8),
            Consumer2<MaterialsProvider, SubmissionCartProvider>(
              builder: (context, materialsProvider, cart, _) {
                final materials = materialsProvider.materials;
                final usedIds = cart.items.map((i) => i.material.id).toSet();
                // Allow current item material if editing
                if (widget.editIndex != null &&
                    widget.editIndex! >= 0 &&
                    widget.editIndex! < cart.items.length) {
                  usedIds.remove(cart.items[widget.editIndex!].material.id);
                }
                final filtered =
                    materials.where((m) => !usedIds.contains(m.id)).toList();

                // Show empty state if no materials left to select
                if (!materialsProvider.isLoading && filtered.isEmpty) {
                  return _buildEmptyMaterialsState(context);
                }

                // Ensure selected value is in filtered list; else treat as null
                final MaterialItem? effectiveSelected =
                    _selectedMaterial != null &&
                            filtered.any((m) => m.id == _selectedMaterial!.id)
                        ? _selectedMaterial
                        : null;

                final items = filtered
                    .map((m) => DropdownMenuItem<MaterialItem>(
                          value: m,
                          child: Text(
                              '${StringFormatter.capitalizeFirstLetter(m.name)} — ${NumberFormatter.formatWithCommas(_pointsPerUnitByMaterialId[m.id] ?? 0)} pt/unit'),
                        ))
                    .toList();

                return AppDropdownNoSearch<MaterialItem>(
                  value: effectiveSelected,
                  items: items,
                  onChanged: (value) {
                    setState(() => _selectedMaterial = value);
                    _updatePreview();
                  },
                  hint: const Text('Select a material'),
                  isLoading: materialsProvider.isLoading ||
                      _isPointsPerMaterialLoading,
                );
              },
            ),


            // Minimum quantity hint
            if (_selectedMaterial != null && _selectedMaterial!.minimumQuantity > 0)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text(
                  'Minimum quantity: ${NumberFormatter.formatWithCommas(_selectedMaterial!.minimumQuantity)} units',
                  style: TextStyle(
                    fontSize: 12,
                    color: AppColors.brandGreen,
                  ),
                ),
              ),

            const SizedBox(height: 12),

            // Photo
            const Text(
              'Waste Photo',
              style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: AppColors.darkText),
            ),
            const SizedBox(height: 8),
            GestureDetector(
              onTap: _capturePhoto,
              child: Container(
                height: 160,
                decoration: BoxDecoration(
                  color: AppColors.borderLightGray.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.borderLightGray),
                ),
                child: Stack(
                  children: [
                    Positioned.fill(
                      child: _localImageBytes != null
                          ? ClipRRect(
                              borderRadius: BorderRadius.circular(12),
                              child: Image.memory(_localImageBytes!,
                                  fit: BoxFit.cover),
                            )
                          : Center(
                              child: Text(
                                'Tap to take photo',
                                style:
                                    const TextStyle(color: AppColors.black87),
                              ),
                            ),
                    ),
                    if (_isProcessingImage)
                      const Positioned.fill(
                        child: ColoredBox(
                          color: Color.fromRGBO(0, 0, 0, 0.3),
                          child: Center(
                              child: CircularProgressIndicator(strokeWidth: 2)),
                        ),
                      ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 16),

            // Quantity
            const Text(
              'Input Quantity (Unit)',
              style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: AppColors.darkText),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                GestureDetector(
                  onTap: _decrement,
                  child: SizedBox(
                    width: 42,
                    height: 42,
                    child: SvgPicture.asset(
                      'assets/images/submissions/minus.svg',
                      width: 18,
                      height: 18,
                    ),
                  ),
                ),
                const SizedBox(width: 20),
                Expanded(
                  child: Container(
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.transparent, width: 0),
                    ),
                    child: TextField(
                      style: const TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.w500,
                        color: AppColors.darkText,
                      ),
                      controller: _quantityController,
                      onChanged: _onQuantityTyped,
                      keyboardType: TextInputType.number,
                      textAlign: TextAlign.center,
                      decoration: const InputDecoration(
                        border: InputBorder.none,
                        contentPadding: EdgeInsets.symmetric(vertical: 10),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                GestureDetector(
                  onTap: _increment,
                  child: SizedBox(
                    width: 42,
                    height: 42,
                    child: SvgPicture.asset(
                      'assets/images/submissions/add.svg',
                      width: 18,
                      height: 18,
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 16),

            // Points preview
            Container(
              padding: EdgeInsets.only(top: 24),
              decoration: BoxDecoration(
                border: Border(
                  top: BorderSide(
                    color: AppColors.borderLightGray,
                    width: 2,
                  ),
                ),
              ),
              child: Row(
                children: [
                  const Expanded(
                    child: Text('Points',
                        style: TextStyle(
                            fontWeight: FontWeight.bold, fontSize: 16)),
                  ),
                  if (_isPreviewLoading)
                    const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  else
                    Text(
                      NumberFormatter.formatWithCommas(_computedPoints),
                      style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          color: AppColors.brandGreen,
                          fontSize: 16),
                    ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            MyButton(
              buttonText: 'Save Item',
              onTap: _save,
              fullWidth: true,
              isDisabled: _selectedMaterial != null && _quantity < _selectedMaterial!.minimumQuantity,
            ),
          ],
        ),
      ),
    );
  }
}
