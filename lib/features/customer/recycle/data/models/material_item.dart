class MaterialItem {
  final int id;
  final String name;
  final bool isActive;
  final String asset;
  final int minimumQuantity;

  const MaterialItem({
    required this.id,
    required this.name,
    required this.isActive,
    required this.asset,
    this.minimumQuantity = 0,
  });

  factory MaterialItem.fromJson(Map<String, dynamic> json) {
    final rawName = (json['name'] ?? '').toString();
    final name = rawName.trim();

    final dynamic activeRaw = json['is_active'];
    final bool isActive = activeRaw is bool
        ? activeRaw
        : (activeRaw is num ? activeRaw != 0 : false);

    return MaterialItem(
      id: (json['id'] as num?)?.toInt() ?? 0,
      name: name,
      isActive: isActive,
      asset: _assetForName(name),
      minimumQuantity: (json['minimum_quantity'] as num?)?.toInt() ?? 0,
    );
  }

  static String _assetForName(String name) {
    switch (name.toLowerCase()) {
      case 'plastic':
        return 'assets/images/submissions/plastic.svg';
      case 'paper':
        return 'assets/images/submissions/paper.svg';
      case 'glass':
        return 'assets/images/submissions/glass.svg';
      case 'metal':
        return 'assets/images/submissions/metal.svg';
      case 'electronics':
      case 'electronic':
        return 'assets/images/submissions/electronic.svg';
      default:
        // Fallback to a generic illustration
        return 'assets/images/submissions/electronic.svg';
    }
  }
}