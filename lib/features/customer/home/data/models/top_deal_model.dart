/// Data model for top deal information from API response.
class TopDealModel {
  final int id;
  final String name;
  final String url;
  final String image;

  const TopDealModel({
    required this.id,
    required this.name,
    required this.url,
    required this.image,
  });

  /// Create TopDealModel from JSON response.
  factory TopDealModel.fromJson(Map<String, dynamic> json) {
    return TopDealModel(
      id: json['id'] as int,
      name: json['name'] as String,
      url: json['url'] as String,
      image: json['image'] as String,
    );
  }

  /// Convert TopDealModel to JSON format.
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'url': url,
      'image': image,
    };
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is TopDealModel &&
        other.id == id &&
        other.name == name &&
        other.url == url &&
        other.image == image;
  }

  @override
  int get hashCode {
    return Object.hash(id, name, url, image);
  }

  @override
  String toString() {
    return 'TopDealModel(id: $id, name: $name, url: $url, image: $image)';
  }
}