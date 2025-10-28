import 'package:recycler_app_mobile/core/network/api_client.dart';
import 'package:recycler_app_mobile/core/network/api_endpoints.dart';

import '../models/referral_code_model.dart';
import '../models/referral_item.dart';

/// Abstract remote datasource for referrals-related operations.
abstract class ReferralsRemoteDataSource {
  /// Fetch the authenticated customer's referral code and shareable link.
  Future<ReferralCodeModel> getReferralCode();

  /// Fetch paginated referral collections for the authenticated customer.
  Future<ReferralsPage> getReferralCollections({int perPage = 15, int page = 1});
}

/// Concrete implementation using ApiClient.
class ReferralsRemoteDataSourceImpl implements ReferralsRemoteDataSource {
  final ApiClient _apiClient;
  const ReferralsRemoteDataSourceImpl(this._apiClient);

  @override
  Future<ReferralCodeModel> getReferralCode() async {
    final res = await _apiClient.get(ApiEndpoints.customerReferralsCode);
    return ReferralCodeModel.fromApiResponse(res);
  }

  @override
  Future<ReferralsPage> getReferralCollections({int perPage = 15, int page = 1}) async {
    final res = await _apiClient.get(
      ApiEndpoints.customerReferrals,
      queryParameters: {
        'per_page': perPage,
        'page': page,
      },
    );
    return ReferralsPage.fromApiResponse(res, fallbackPage: page, fallbackPerPage: perPage);
  }
}