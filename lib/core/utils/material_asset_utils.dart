/// Shared helper for resolving the SVG asset path for a material name.
class MaterialAssetUtils {
  MaterialAssetUtils._();

  /// Return the asset path for a given material name (case-insensitive).
  static String assetFor(String materialName) {
    switch (materialName.toLowerCase()) {
      case 'plastic':
        return 'assets/images/submissions/plastic.svg';
      case 'paper':
        return 'assets/images/submissions/paper.svg';
      case 'glass':
        return 'assets/images/submissions/glass.svg';
      case 'metal':
        return 'assets/images/submissions/metal.svg';
      case 'electronic':
      case 'electronics':
        return 'assets/images/submissions/electronic.svg';
      default:
        return 'assets/images/submissions/plastic.svg';
    }
  }
}
