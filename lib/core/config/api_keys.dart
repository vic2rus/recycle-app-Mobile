/// Configuration for API keys used in the application.
/// Keys must be injected at build time via --dart-define (e.g. --dart-define=GOOGLE_PLACES_API_KEY=...).
/// Never add a defaultValue here — a missing key should be a detectable runtime gap, not a silent credential leak.
class ApiKeys {
  /// Google Places API key for address autocomplete.
  /// Inject via: --dart-define=GOOGLE_PLACES_API_KEY=YOUR_KEY
  static const String googlePlacesApiKey = String.fromEnvironment(
    'GOOGLE_PLACES_API_KEY',
  );
}

