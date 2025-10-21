/// Material types supported in the submission flow.
enum RecycleMaterial { plastic, paper, glass, metal, electronics }

extension RecycleMaterialX on RecycleMaterial {
  /// Display label for UI
  String get label => switch (this) {
        RecycleMaterial.plastic => 'Plastic',
        RecycleMaterial.paper => 'Paper',
        RecycleMaterial.glass => 'Glass',
        RecycleMaterial.metal => 'Metal',
        RecycleMaterial.electronics => 'Electronics',
      };

  /// SVG asset path for the material illustration
  String get asset => switch (this) {
        RecycleMaterial.plastic => 'assets/images/submissions/plastic.svg',
        RecycleMaterial.paper => 'assets/images/submissions/paper.svg',
        RecycleMaterial.glass => 'assets/images/submissions/glass.svg',
        RecycleMaterial.metal => 'assets/images/submissions/metal.svg',
        // Note: asset file name is electronic.svg (singular)
        RecycleMaterial.electronics => 'assets/images/submissions/electronic.svg',
      };

  /// Convenience: All values as a const list for iteration in UI
  static const List<RecycleMaterial> all = [
    RecycleMaterial.plastic,
    RecycleMaterial.paper,
    RecycleMaterial.glass,
    RecycleMaterial.metal,
    RecycleMaterial.electronics,
  ];
}