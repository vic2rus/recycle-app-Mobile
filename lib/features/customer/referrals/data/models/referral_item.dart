/// Model representing a single referral collection item.
class ReferralItem {
  final int id;
  final String status;
  final DateTime? qualifiedAt;
  final DateTime? createdAt;
  final String inviteeMasked; // masked phone or generic masked
  final String inviteeName;
  final String inviteeEmail;
  final String inviteePhone;
  final int awardedPoints;

  const ReferralItem({
    required this.id,
    required this.status,
    required this.qualifiedAt,
    required this.createdAt,
    required this.inviteeMasked,
    required this.inviteeName,
    required this.inviteeEmail,
    required this.inviteePhone,
    required this.awardedPoints,
  });

  factory ReferralItem.fromJson(Map<String, dynamic> json) {
    int asInt(dynamic v, {int fallback = 0}) {
      if (v is int) return v;
      if (v is double) return v.round();
      if (v is String) return int.tryParse(v) ?? fallback;
      return fallback;
    }

    DateTime? parseDate(dynamic v) {
      final s = v?.toString();
      if (s == null || s.isEmpty) return null;
      return DateTime.tryParse(s);
    }

    return ReferralItem(
      id: asInt(json['id']),
      status: (json['status']?.toString() ?? '').trim(),
      qualifiedAt: parseDate(json['qualified_at']),
      createdAt: parseDate(json['created_at']),
      inviteeMasked: (json['invitee_masked']?.toString() ?? '').trim(),
      inviteeName: (json['invitee_name']?.toString() ?? '').trim(),
      inviteeEmail: (json['invitee_email']?.toString() ?? '').trim(),
      inviteePhone: (json['invitee_phone']?.toString() ?? '').trim(),
      awardedPoints: asInt(json['awarded_points']),
    );
  }
}

/// Paginated page model for referrals collections.
class ReferralsPage {
  final List<ReferralItem> items;
  final int currentPage;
  final int lastPage;
  final int perPage;
  final int total;

  const ReferralsPage({
    required this.items,
    required this.currentPage,
    required this.lastPage,
    required this.perPage,
    required this.total,
  });

  bool get hasMore => currentPage < lastPage;

  /// Build ReferralsPage from API response accepting flexible shapes
  static ReferralsPage fromApiResponse(Map<String, dynamic> res, {int fallbackPage = 1, int fallbackPerPage = 15}) {
    final dynamic dataNode = res['data'];
    final List<dynamic> rawItems = dataNode is Map<String, dynamic>
        ? (dataNode['items'] as List<dynamic>? ?? [])
        : (dataNode is List<dynamic> ? dataNode : []);

    final items = rawItems.map((e) => ReferralItem.fromJson(e as Map<String, dynamic>)).toList();

    final dynamic metaNode = res['meta'];
    final Map<String, dynamic>? paginationNode = metaNode is Map<String, dynamic>
        ? (metaNode['pagination'] as Map<String, dynamic>? ?? metaNode)
        : null;

    int currentPage = fallbackPage;
    int lastPage = fallbackPage;
    int totalItems = items.length;
    int perPageValue = fallbackPerPage;

    int asInt(dynamic v, {required int fallback}) {
      if (v is int) return v;
      if (v is double) return v.round();
      if (v is String) return int.tryParse(v) ?? fallback;
      return fallback;
    }

    if (paginationNode != null) {
      currentPage = asInt(paginationNode['current_page'], fallback: currentPage);
      lastPage = asInt(paginationNode['last_page'], fallback: lastPage);
      totalItems = asInt(paginationNode['total'], fallback: totalItems);
      perPageValue = asInt(paginationNode['per_page'], fallback: perPageValue);
    }

    return ReferralsPage(
      items: items,
      currentPage: currentPage,
      lastPage: lastPage,
      perPage: perPageValue,
      total: totalItems,
    );
  }
}