/// Configuration for API keys used in the application
class ApiKeys {
  /// Google Places API key for address autocomplete
  static const String googlePlacesApiKey = String.fromEnvironment(
    'GOOGLE_PLACES_API_KEY',
    defaultValue: 'AIzaSyAb-jDlBvnf_Q7yt_5uge9DtGpmCx5OL9A',
  );
}

