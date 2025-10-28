import 'package:shared_preferences/shared_preferences.dart';

import '../models/referral_code_model.dart';

/// Local datasource for caching referral code and link.
abstract class ReferralsLocalDataSource {
  Future<void> saveReferralCode(ReferralCodeModel model);
  Future<ReferralCodeModel?> getReferralCode();
  Future<void> clearReferralCode();
}

class ReferralsLocalDataSourceImpl implements ReferralsLocalDataSource {
  final SharedPreferences _prefs;

  static const String _codeKey = 'referral_code';
  static const String _linkKey = 'referral_link';

  const ReferralsLocalDataSourceImpl(this._prefs);

  @override
  Future<void> saveReferralCode(ReferralCodeModel model) async {
    await _prefs.setString(_codeKey, model.code);
    await _prefs.setString(_linkKey, model.link);
  }

  @override
  Future<ReferralCodeModel?> getReferralCode() async {
    final code = _prefs.getString(_codeKey) ?? '';
    final link = _prefs.getString(_linkKey) ?? '';
    if (code.isEmpty) return null;
    return ReferralCodeModel(code: code, link: link);
  }

  @override
  Future<void> clearReferralCode() async {
    await _prefs.remove(_codeKey);
    await _prefs.remove(_linkKey);
  }
}