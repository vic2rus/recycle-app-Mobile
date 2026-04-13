import 'package:flutter/material.dart';
import 'package:recycler_app_mobile/core/theme/app_colors.dart';
import 'package:flutter_svg/flutter_svg.dart';

class AppDropdown<T> extends StatelessWidget {
  final T? value;
  final List<DropdownMenuItem<T>> items;
  final ValueChanged<T?>? onChanged;
  final Widget? hint;
  final bool isLoading;
  final bool isExpanded;
  final EdgeInsetsGeometry? padding;
  final double borderRadius;
  final String Function(T value)? groupBy;
  final String Function(T value)? primaryGroupBy; // e.g., state
  final String Function(T value)? secondaryGroupBy; // e.g., lga

  const AppDropdown({
    super.key,
    required this.value,
    required this.items,
    required this.onChanged,
    this.hint,
    this.isLoading = false,
    this.isExpanded = true,
    this.padding,
    this.borderRadius = 12,
    this.groupBy,
    this.primaryGroupBy,
    this.secondaryGroupBy,
  });

  // Avatar background color palette for items
  static const List<Color> _avatarColors = <Color>[
    Color(0xFF1A237E), // Deep Indigo
    Color(0xFF311B92), // Deep Purple
    Color(0xFF880E4F), // Dark Pink
    Color(0xFF3E2723), // Dark Brown
    Color(0xFF1B5E20), // Dark Green
    Color(0xFF006064), // Dark Cyan
    Color(0xFF263238), // Blue Grey
    Color(0xFF4A148C), // Purple
    Color(0xFF827717), // Olive
    Color(0xFF3E2723), // Brown
  ];

  @override
  Widget build(BuildContext context) {
    final Widget displayChild = _selectedChildOrHint();
    return Container(
      padding: padding ?? const EdgeInsets.only(left: 16, right: 16, top: 16),
      decoration: BoxDecoration(
        color: AppColors.screenBody,
        borderRadius: BorderRadius.circular(borderRadius),
        border: Border.all(
          color: AppColors.borderLightGray,
          width: 2,
        )
      ),
      child: Column(
        children: [
          InkWell(
            onTap: () => _openDropdownSheet(context),
            borderRadius: BorderRadius.circular(borderRadius),
            child: Row(
              mainAxisSize: MainAxisSize.max,
              children: [
                if (isExpanded) Expanded(child: displayChild) else Flexible(child: displayChild),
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
      final DropdownMenuItem<T> selected = items.firstWhere((it) => it.value == value);
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Show avatar for selected item as well for consistency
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
      useRootNavigator: false,
      enableDrag: true,
      isDismissible: true,
      backgroundColor: AppColors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (ctx) {
        String query = '';
        return Padding(
          padding: EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom),
          child: SafeArea(
            child: StatefulBuilder(
              builder: (context, setState) {
                final List<DropdownMenuItem<T>> filtered = items.where((item) {
                  final label = _labelFromItem(item).toLowerCase();
                  return query.isEmpty || label.contains(query.toLowerCase());
                }).toList();

                final bool hasHierGrouping = primaryGroupBy != null;
                final bool hasSingleGrouping = !hasHierGrouping && groupBy != null;

                // Build hierarchical groups: State -> LGA -> Items
                final Map<String, Map<String, List<DropdownMenuItem<T>>>> grouped2 = <String, Map<String, List<DropdownMenuItem<T>>>>{};
                final List<String> stateOrder = <String>[];
                final Map<String, List<String>> lgaOrderByState = <String, List<String>>{};

                if (hasHierGrouping) {
                  for (final item in filtered) {
                    final T? v = item.value;
                    final String stateKey;
                    if (v != null) {
                      final s = primaryGroupBy!(v).trim();
                      stateKey = s.isEmpty ? 'Other' : s;
                    } else {
                      stateKey = 'Other';
                    }

                    final String lgaKey;
                    if (v != null && secondaryGroupBy != null) {
                      final l = secondaryGroupBy!(v).trim();
                      lgaKey = l.isEmpty ? 'Other' : l;
                    } else {
                      lgaKey = 'Other';
                    }

                    grouped2.putIfAbsent(stateKey, () => <String, List<DropdownMenuItem<T>>>{});
                    if (!stateOrder.contains(stateKey)) stateOrder.add(stateKey);
                    grouped2[stateKey]!.putIfAbsent(lgaKey, () => <DropdownMenuItem<T>>[]);
                    lgaOrderByState.putIfAbsent(stateKey, () => <String>[]);
                    if (!lgaOrderByState[stateKey]!.contains(lgaKey)) lgaOrderByState[stateKey]!.add(lgaKey);
                    grouped2[stateKey]![lgaKey]!.add(item);
                  }
                }

                // Build single-level grouping if needed
                final Map<String, List<DropdownMenuItem<T>>> singleGrouped = <String, List<DropdownMenuItem<T>>>{};
                final List<String> singleOrder = <String>[];
                if (hasSingleGrouping) {
                  for (final item in filtered) {
                    final T? v = item.value;
                    final String key;
                    if (v != null) {
                      final computed = groupBy!(v).trim();
                      key = computed.isEmpty ? 'Other' : computed;
                    } else {
                      key = 'Other';
                    }
                    singleGrouped.putIfAbsent(key, () => <DropdownMenuItem<T>>[]);
                    if (!singleOrder.contains(key)) singleOrder.add(key);
                    singleGrouped[key]!.add(item);
                  }
                }
                return Padding(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
                  child: SizedBox(
                    height: MediaQuery.of(context).size.height * 0.7,
                    child: Column(
                      children: [
                        TextField(
                          autofocus: false,
                          decoration: InputDecoration(
                            hintText: 'Search...',
                            prefixIcon: const Icon(Icons.search),
                            filled: true,
                            fillColor: AppColors.fillLightGray,
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: const BorderSide(color: AppColors.borderLightGray),
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: const BorderSide(color: AppColors.borderLightGray),
                            ),
                          ),
                          onChanged: (text) => setState(() => query = text),
                        ),
                        const SizedBox(height: 12),
                        Expanded(
                          child: hasHierGrouping
                              ? ListView(
                                  children: [
                                    for (final state in stateOrder) ...[
                                      Padding(
                                        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 4),
                                        child: Text(
                                          state,
                                          style: const TextStyle(
                                            fontSize: 14,
                                            fontWeight: FontWeight.w700,
                                            color: AppColors.darkText,
                                          ),
                                        ),
                                      ),
                                      for (final lga in lgaOrderByState[state]!) ...[
                                        Padding(
                                          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
                                          child: Text(
                                            lga,
                                            style: const TextStyle(
                                              fontSize: 13,
                                              fontWeight: FontWeight.w600,
                                              color: AppColors.greyText,
                                            ),
                                          ),
                                        ),
                                        for (final item in grouped2[state]![lga]!) _groupedTile(context, item),
                                      ],
                                      const SizedBox(height: 8),
                                    ],
                                  ],
                                )
                              : hasSingleGrouping
                                  ? ListView(
                                      children: [
                                        for (final key in singleOrder) ...[
                                          Padding(
                                            padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 4),
                                            child: Text(
                                              key,
                                              style: const TextStyle(
                                                fontSize: 13,
                                                fontWeight: FontWeight.w600,
                                                color: AppColors.darkText,
                                              ),
                                            ),
                                          ),
                                          for (final item in singleGrouped[key]!) _groupedTile(context, item),
                                          const SizedBox(height: 8),
                                        ],
                                      ],
                                    )
                                  : ListView.separated(
                                      itemCount: filtered.length,
                                      separatorBuilder: (_, __) => const SizedBox(height: 8),
                                      itemBuilder: (context, i) => _groupedTile(context, filtered[i]),
                                    ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        );
      },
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

  Widget _buildAvatar(String letter, Color bgColor) {
    return Container(
      width: 24,
      height: 24,
      decoration: BoxDecoration(
        color: bgColor,
        shape: BoxShape.circle,
      ),
      alignment: Alignment.center,
      child: Text(
        letter.isNotEmpty ? letter : '',
        style: const TextStyle(
          color: AppColors.white,
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
      ),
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
          border: Border(bottom: BorderSide(color: AppColors.borderLightGray)),
        ),
        child: Row(
          children: [
            _buildAvatar(letter, bg),
            const SizedBox(width: 16),
            Expanded(child: item.child),
          ],
        ),
      ),
    );
  }
}
