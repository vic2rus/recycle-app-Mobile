/// Typed representation of a submission's lifecycle status.
///
/// Use [SubmissionStatus.fromApi] to parse API strings. Unknown values map to
/// [SubmissionStatus.unknown] instead of throwing, so new backend statuses
/// degrade gracefully without crashing the app.
enum SubmissionStatus {
  pending('pending'),
  inReview('in_review'),
  approved('approved'),
  rejected('rejected'),
  unknown('unknown');

  /// The raw string value used by the API.
  final String apiValue;

  const SubmissionStatus(this.apiValue);

  /// Parse a raw API string into a [SubmissionStatus].
  /// Returns [SubmissionStatus.unknown] for any unrecognised value.
  static SubmissionStatus fromApi(String? value) {
    if (value == null) return SubmissionStatus.unknown;
    for (final status in SubmissionStatus.values) {
      if (status.apiValue == value.toLowerCase()) return status;
    }
    return SubmissionStatus.unknown;
  }
}
