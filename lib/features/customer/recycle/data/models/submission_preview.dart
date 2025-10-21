class PreviewItem {
  final int materialId;
  final int quantity;
  final int bundleQuantity;
  final int pointsPerUnit;
  final int computedPoints;
  final String? notes;

  const PreviewItem({
    required this.materialId,
    required this.quantity,
    required this.bundleQuantity,
    required this.pointsPerUnit,
    required this.computedPoints,
    this.notes,
  });

  factory PreviewItem.fromJson(Map<String, dynamic> json) {
    return PreviewItem(
      materialId: (json['material_id'] as num).toInt(),
      quantity: (json['quantity'] as num).toInt(),
      bundleQuantity: (json['bundle_quantity'] as num?)?.toInt() ?? 1,
      pointsPerUnit: (json['points_per_unit'] as num?)?.toInt() ?? 0,
      computedPoints: (json['computed_points'] as num?)?.toInt() ?? 0,
      notes: json['notes'] as String?,
    );
  }
}

class PreviewCapInfo {
  final int? pointsInflowDailyCap;
  final int? earnedToday;
  final int? remaining;
  final String? resetsAt;

  const PreviewCapInfo({this.pointsInflowDailyCap, this.earnedToday, this.remaining, this.resetsAt});

  factory PreviewCapInfo.fromJson(Map<String, dynamic> json) {
    return PreviewCapInfo(
      pointsInflowDailyCap: (json['points_inflow_daily_cap'] as num?)?.toInt(),
      earnedToday: (json['earned_today'] as num?)?.toInt(),
      remaining: (json['remaining'] as num?)?.toInt(),
      resetsAt: json['resets_at']?.toString(),
    );
  }
}

class SubmissionPreview {
  final List<PreviewItem> items;
  final int proposedTotalPoints;
  final int capAppliedTotalPoints;
  final int overflowPoints;
  final PreviewCapInfo? cap;

  const SubmissionPreview({
    required this.items,
    required this.proposedTotalPoints,
    required this.capAppliedTotalPoints,
    required this.overflowPoints,
    this.cap,
  });

  factory SubmissionPreview.fromJson(Map<String, dynamic> json) {
    final dataNode = json['data'] ?? json;
    final itemsJson = (dataNode['items'] as List<dynamic>? ?? []);
    final items = itemsJson
        .whereType<Map<String, dynamic>>()
        .map((e) => PreviewItem.fromJson(e))
        .toList();

    return SubmissionPreview(
      items: items,
      proposedTotalPoints: (dataNode['proposed_total_points'] as num?)?.toInt() ?? 0,
      capAppliedTotalPoints: (dataNode['cap_applied_total_points'] as num?)?.toInt() ?? 0,
      overflowPoints: (dataNode['overflow_points'] as num?)?.toInt() ?? 0,
      cap: dataNode['cap'] is Map<String, dynamic> ? PreviewCapInfo.fromJson(dataNode['cap'] as Map<String, dynamic>) : null,
    );
  }
}