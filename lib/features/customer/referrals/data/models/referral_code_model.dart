/// Model representing a customer's referral code and shareable link.
class ReferralCodeModel {
  final String code;
  final String link;

  const ReferralCodeModel({required this.code, required this.link});

  factory ReferralCodeModel.fromJson(Map<String, dynamic> json) {
    final String code = (json['code']?.toString() ?? '').trim();
    final String link = (json['link']?.toString() ?? '').trim();
    return ReferralCodeModel(code: code, link: link);
  }

  /// Accepts both top-level and nested `data` nodes and returns a safe model.
  static ReferralCodeModel fromApiResponse(Map<String, dynamic> res) {
    final dynamic dataNode = res['data'];
    final Map<String, dynamic> payload =
        (dataNode is Map<String, dynamic>) ? dataNode : res;
    return ReferralCodeModel.fromJson(payload);
  }

  Map<String, dynamic> toJson() => {
        'code': code,
        'link': link,
      };
}