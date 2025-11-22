import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:provider/provider.dart';
import 'package:recycler_app_mobile/core/components/my_button.dart';
import 'package:recycler_app_mobile/core/components/toast_service.dart';
import 'package:recycler_app_mobile/core/theme/app_colors.dart';
import 'package:recycler_app_mobile/core/utils/number_formatter.dart';
import 'package:recycler_app_mobile/core/utils/string_formatter.dart';
import '../../../dashboard/data/models/agent_submission_model.dart';
import '../../presentation/providers/review_provider.dart';

/// Bottom sheet for editing submission item quantities (agent review).
class AgentItemEditBottomSheet extends StatefulWidget {
  final SubmissionItem item;
  final VoidCallback onSaved;

  const AgentItemEditBottomSheet({
    super.key,
    required this.item,
    required this.onSaved,
  });

  @override
  State<AgentItemEditBottomSheet> createState() => _AgentItemEditBottomSheetState();
}

class _AgentItemEditBottomSheetState extends State<AgentItemEditBottomSheet> {
  late int _quantity;

  @override
  void initState() {
    super.initState();
    // Get current quantity from provider (includes any unsaved changes)
    _quantity = context.read<ReviewProvider>().getQuantity(widget.item.id);
  }

  /// Show image preview in full screen.
  void _showImagePreview() {
    final imageUrl = widget.item.imageUrl;
    if (imageUrl == null || imageUrl.isEmpty) return;
    
    showDialog(
      context: context,
      builder: (context) => Dialog(
        backgroundColor: Colors.black,
        insetPadding: EdgeInsets.zero,
        child: Stack(
          children: [
            Center(
              child: InteractiveViewer(
                child: Image.network(
                  imageUrl,
                  fit: BoxFit.contain,
                ),
              ),
            ),
            Positioned(
              top: 40,
              right: 16,
              child: IconButton(
                icon: const Icon(Icons.close, color: Colors.white, size: 32),
                onPressed: () => Navigator.pop(context),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Save the updated quantity.
  void _save() {
    if (_quantity < 0) {
      ToastService.showError(context, 'Quantity cannot be negative');
      return;
    }

    // Update quantity in provider
    context.read<ReviewProvider>().updateQuantity(widget.item.id, _quantity);
    
    // Call callback and close
    widget.onSaved();
    Navigator.pop(context);
  }

  void _increment() {
    setState(() => _quantity += 1);
  }

  void _decrement() {
    if (_quantity <= 0) return;
    setState(() => _quantity -= 1);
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
            // Drag handle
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
            
            // Header with close button
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    StringFormatter.capitalizeFirstLetter(widget.item.material.name),
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: AppColors.black,
                    ),
                  ),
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

            // Photo section
            const Text(
              'Photo',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: AppColors.darkText,
              ),
            ),
            const SizedBox(height: 8),
            GestureDetector(
              onTap: _showImagePreview,
              child: Container(
                height: 160,
                decoration: BoxDecoration(
                  color: AppColors.borderLightGray.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.borderLightGray),
                ),
                child: widget.item.imageUrl != null && widget.item.imageUrl!.isNotEmpty
                    ? ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: Image.network(
                          widget.item.imageUrl!,
                          width: double.infinity,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) {
                            return const Center(
                              child: Icon(Icons.image, size: 48, color: AppColors.greyText),
                            );
                          },
                        ),
                      )
                    : const Center(
                        child: Icon(Icons.image, size: 48, color: AppColors.greyText),
                      ),
              ),
            ),

            const SizedBox(height: 16),

            // Quantity section
            const Text(
              'Input Quantity (Unit)',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: AppColors.darkText,
              ),
            ),
            const SizedBox(height: 8),
            
            // Quantity controls (matching customer styling)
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
                  child: Text(
                    _quantity.toString(),
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.w500,
                      color: AppColors.darkText,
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

            // Points preview (read-only)
            Container(
              padding: const EdgeInsets.only(top: 24),
              decoration: const BoxDecoration(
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
                    child: Text(
                      'Points',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                  ),
                  Text(
                    NumberFormatter.formatWithCommas(
                      widget.item.pointsPerUnit * _quantity,
                    ),
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      color: AppColors.brandGreen,
                      fontSize: 16,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            // Save button
            MyButton(
              buttonText: 'Save Item',
              onTap: _save,
              fullWidth: true,
            ),
          ],
        ),
      ),
    );
  }
}

