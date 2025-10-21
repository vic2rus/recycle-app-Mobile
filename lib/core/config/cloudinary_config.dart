/// Cloudinary configuration for unsigned uploads.
/// TODO: Update these values with your production credentials.
class CloudinaryConfig {
  /// Your Cloudinary cloud name, e.g. 'my-company-cloud'.
  static const String cloudName = '';

  /// The unsigned upload preset configured in Cloudinary.
  static const String uploadPreset = '';

  /// Optional folder path for organization, e.g. 'recycler/uploads'.
  /// Set to empty string to disable folder.
  static const String folder = 'recycler/uploads';
}