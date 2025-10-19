import 'points_model.dart';
import 'submissions_model.dart';
import 'referrals_model.dart';
import 'achievement_model.dart';
import 'top_deal_model.dart';
import 'recent_submission_model.dart';

/// Data model for complete dashboard information from API response.
class DashboardModel {
  final PointsModel points;
  final SubmissionsModel submissions;
  final ReferralsModel referrals;
  final AchievementModel? currentAchievement;
  final List<TopDealModel> topDeals;
  final List<RecentSubmissionModel> recentSubmissions;

  const DashboardModel({
    required this.points,
    required this.submissions,
    required this.referrals,
    this.currentAchievement,
    required this.topDeals,
    required this.recentSubmissions,
  });

  /// Create DashboardModel from JSON response.
  factory DashboardModel.fromJson(Map<String, dynamic> json) {
    final data = json['data'] as Map<String, dynamic>;
    
    return DashboardModel(
      points: PointsModel.fromJson(data['points'] as Map<String, dynamic>),
      submissions: SubmissionsModel.fromJson(data['submissions'] as Map<String, dynamic>),
      referrals: ReferralsModel.fromJson(data['referrals'] as Map<String, dynamic>),
      currentAchievement: data['current_achievement'] != null 
          ? AchievementModel.fromJson(data['current_achievement'] as Map<String, dynamic>)
          : null,
      topDeals: (data['top_deals'] as List<dynamic>? ?? [])
          .map((deal) => TopDealModel.fromJson(deal as Map<String, dynamic>))
          .toList(),
      recentSubmissions: (data['recent_submissions'] as List<dynamic>? ?? [])
          .map((submission) => RecentSubmissionModel.fromJson(submission as Map<String, dynamic>))
          .toList(),
    );
  }

  /// Convert DashboardModel to JSON format.
  Map<String, dynamic> toJson() {
    return {
      'data': {
        'points': points.toJson(),
        'submissions': submissions.toJson(),
        'referrals': referrals.toJson(),
        'current_achievement': currentAchievement?.toJson(),
        'top_deals': topDeals.map((deal) => deal.toJson()).toList(),
        'recent_submissions': recentSubmissions.map((submission) => submission.toJson()).toList(),
      },
    };
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is DashboardModel &&
        other.points == points &&
        other.submissions == submissions &&
        other.referrals == referrals &&
        other.currentAchievement == currentAchievement &&
        other.topDeals == topDeals &&
        other.recentSubmissions == recentSubmissions;
  }

  @override
  int get hashCode => Object.hash(points, submissions, referrals, currentAchievement, topDeals, recentSubmissions);

  @override
  String toString() {
    return 'DashboardModel(points: $points, submissions: $submissions, referrals: $referrals, currentAchievement: $currentAchievement, topDeals: $topDeals, recentSubmissions: $recentSubmissions)';
  }
}