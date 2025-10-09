import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:recycler_app_mobile/core/theme/app_colors.dart';

class MyDateField extends StatelessWidget {
  final String topLabel;
  final DateTime? selectedDate;
  final ValueChanged<DateTime?> onChanged;
  final String suffixIconPath;
  final String? errorMessage;
  final bool isRequired;

  const MyDateField({
    super.key,
    required this.topLabel,
    required this.selectedDate,
    required this.onChanged,
    required this.suffixIconPath,
    this.errorMessage,
    this.isRequired = false,
  });

  String _formatDate(DateTime date) {
    final y = date.year.toString().padLeft(4, '0');
    final m = date.month.toString().padLeft(2, '0');
    final d = date.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(topLabel, style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w500)),
            if (isRequired)
              Text(
                ' *',
                style: TextStyle(
                  color: cs.error,
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
              ),
          ],
        ),
        const SizedBox(height: 8),
        InkWell(
          onTap: () async {
            final DateTime? picked = await showDatePicker(
              context: context,
              initialDate: selectedDate ?? DateTime.now(),
              firstDate: DateTime(2000),
              lastDate: DateTime(2101),
            );
            if (picked != null) onChanged(picked);
          },
          child: InputDecorator(
            decoration: InputDecoration(
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(
                  color: errorMessage != null && errorMessage!.isNotEmpty ? cs.error : AppColors.borderLightGray,
                  width: 1,
                ),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(
                  color: errorMessage != null && errorMessage!.isNotEmpty ? cs.error : AppColors.borderLightGray,
                  width: 1,
                ),
              ),
              filled: true,
              fillColor: AppColors.fillLightGray,
              suffixIcon: Padding(
                padding: const EdgeInsets.all(12.0),
                child: SvgPicture.asset(suffixIconPath),
              ),
            ),
            child: Text(
              selectedDate != null ? _formatDate(selectedDate!) : 'Select Date',
              style: const TextStyle(fontWeight: FontWeight.w400),
            ),
          ),
        ),
        if (errorMessage != null && errorMessage!.isNotEmpty) ...[
          const SizedBox(height: 4),
          Text(
            errorMessage!,
            style: TextStyle(
              color: cs.error,
              fontSize: 12,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ],
    );
  }
}
