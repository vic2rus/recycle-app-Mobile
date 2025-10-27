import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:recycler_app_mobile/core/theme/app_colors.dart';

/// Searchable bottom-sheet dropdown, modeled after AppDropdownNoSearch
/// with a search field and alphabetical sorting.
class AppDropdownSearchable<T> extends StatelessWidget {
  final T? value;
  final List<DropdownMenuItem<T>> items;
  final ValueChanged<T?>? onChanged;
  final Widget? hint;
  final bool isLoading;
  final bool showAvatar;
  final bool isExpanded;
  final EdgeInsetsGeometry? padding;
  final double borderRadius;

  const AppDropdownSearchable({
    super.key,
    required this.value,
    required this.items,
    required this.onChanged,
    this.hint,
    this.isLoading = false,
    this.showAvatar = true,
    this.isExpanded = true,
    this.padding,
    this.borderRadius = 12,
  });

  @override
  Widget build(BuildContext context) {
    final Widget displayChild = _selectedChildOrHint();
    return Container(
      padding: padding ?? const EdgeInsets.only(left: 16, right: 16, top: 16),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(borderRadius),
        border: Border.all(
          color: AppColors.borderLightGray,
          width: 1,
        ),
      ),
      child: Column(
        children: [
          InkWell(
            onTap: isLoading ? null : () => _openDropdownSheet(context),
            borderRadius: BorderRadius.circular(borderRadius),
            child: Row(
              mainAxisSize: MainAxisSize.max,
              children: [
                if (isExpanded)
                  Expanded(child: displayChild)
                else
                  Flexible(child: displayChild),
                const SizedBox(width: 8),
                SvgPicture.asset(
                  'assets/images/home/arrow_down.svg',
                  width: 20,
                  height: 20,
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          if (isLoading)
            LinearProgressIndicator(
              minHeight: 2,
              color: AppColors.brandGreen,
              backgroundColor: AppColors.borderLightGray,
            ),
        ],
      ),
    );
  }

  Widget _selectedChildOrHint() {
    try {
      final DropdownMenuItem<T> selected =
          items.firstWhere((it) => it.value == value);
      if (!showAvatar) {
        return selected.child;
      }
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _buildAvatar(_firstLetter(_labelFromItem(selected)), _colorForItem(selected)),
          const SizedBox(width: 8),
          selected.child,
        ],
      );
    } catch (_) {
      return hint ?? const Text('Select');
    }
  }

  void _openDropdownSheet(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: AppColors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (ctx) {
        final TextEditingController searchController = TextEditingController();
        final ValueNotifier<String> searchQuery = ValueNotifier<String>('');

        List<DropdownMenuItem<T>> sorted = List.of(items);
        sorted.sort((a, b) => _labelFromItem(a).toLowerCase().compareTo(_labelFromItem(b).toLowerCase()));

        return Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
          child: SizedBox(
            height: MediaQuery.of(ctx).size.height * 0.7,
            child: Column(
              children: [
                Container(
                  width: 40,
                  height: 4,
                  margin: const EdgeInsets.only(bottom: 12),
                  decoration: BoxDecoration(
                    color: AppColors.borderLightGray,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                Text(
                  "Select Option",
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 16,
                    color: AppColors.darkText,
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: searchController,
                  decoration: const InputDecoration(
                    hintText: 'Search',
                    prefixIcon: Icon(Icons.search, color: AppColors.greyText),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.all(Radius.circular(8)),
                    ),
                  ),
                  onChanged: (val) => searchQuery.value = val.trim(),
                ),
                const SizedBox(height: 12),
                Expanded(
                  child: ValueListenableBuilder<String>(
                    valueListenable: searchQuery,
                    builder: (context, query, _) {
                      final q = query.toLowerCase();
                      final filtered = q.isEmpty
                          ? sorted
                          : sorted.where((item) {
                              final label = _labelFromItem(item).toLowerCase();
                              return label.contains(q);
                            }).toList();
                      return ListView.separated(
                        itemCount: filtered.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 8),
                        itemBuilder: (context, i) => _groupedTile(ctx, filtered[i]),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _groupedTile(BuildContext context, DropdownMenuItem<T> item) {
    final String label = _labelFromItem(item);
    final String letter = _firstLetter(label);
    final Color bg = _colorForItem(item);
    return InkWell(
      onTap: () {
        Navigator.of(context).pop();
        onChanged?.call(item.value);
      },
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(8),
          boxShadow: const [
            BoxShadow(
              color: AppColors.shadowBlack04,
              blurRadius: 6,
              offset: Offset(0, 1),
            ),
          ],
        ),
        child: Row(
          children: [
            if (showAvatar) _buildAvatar(letter, bg),
            if (showAvatar) const SizedBox(width: 8),
            Expanded(child: item.child),
          ],
        ),
      ),
    );
  }

  static const List<Color> _avatarColors = <Color>[
    Color(0xFF1A237E),
    Color(0xFF311B92),
    Color(0xFF880E4F),
    Color(0xFF3E2723),
    Color(0xFF1B5E20),
    Color(0xFF006064),
    Color(0xFF263238),
    Color(0xFF4A148C),
    Color(0xFF827717),
    Color(0xFF3E2723),
  ];

  Widget _buildAvatar(String letter, Color bg) {
    return Container(
      width: 26,
      height: 26,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: bg.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(13),
      ),
      child: Text(
        letter,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w700,
          color: bg,
        ),
      ),
    );
  }

  Color _colorForIndex(int index) => _avatarColors[index % _avatarColors.length];

  Color _colorForHash(int hash) {
    final int positive = hash & 0x7fffffff;
    return _avatarColors[positive % _avatarColors.length];
  }

  Color _colorForItem(DropdownMenuItem<T> item) {
    final T? v = item.value;
    if (v != null) return _colorForHash(v.hashCode);
    return _colorForIndex(items.indexOf(item));
  }

  String _labelFromItem(DropdownMenuItem<T> item) {
    final Widget child = item.child;
    if (child is Text && child.data != null) {
      return child.data!.trim();
    }
    final v = item.value;
    return v?.toString() ?? '';
  }

  String _firstLetter(String label) {
    final trimmed = label.trim();
    if (trimmed.isEmpty) return '';
    return trimmed[0].toUpperCase();
  }
}