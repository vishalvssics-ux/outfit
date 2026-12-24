class ClothingModel {
  final String id;
  final String name;
  final String category;
  final String color;
  final bool favorite;
  final String imageUrl;
  final String brand;
  final String season;
  final int wearCount;

  const ClothingModel({
    required this.id,
    required this.name,
    required this.category,
    required this.color,
    this.favorite = false,
    this.imageUrl = '',
    this.brand = '',
    this.season = 'All Season',
    this.wearCount = 0,
  });

  factory ClothingModel.fromJson(Map<String, dynamic> json) {
    return ClothingModel(
      id: (json['_id'] ?? json['id'] ?? '').toString(),
      name: (json['name'] ?? '').toString(),
      category: (json['category'] ?? 'Tops').toString(),
      color: (json['color'] ?? '').toString(),
      favorite: json['favorite'] == true,
      imageUrl: (json['imageUrl'] ?? '').toString(),
      brand: (json['brand'] ?? '').toString(),
      season: (json['season'] ?? 'All Season').toString(),
      wearCount: (json['wearCount'] ?? 0) as int,
    );
  }

  ClothingModel copyWith({
    String? name,
    String? category,
    String? color,
    bool? favorite,
    String? imageUrl,
    String? brand,
    String? season,
    int? wearCount,
  }) {
    return ClothingModel(
      id: id,
      name: name ?? this.name,
      category: category ?? this.category,
      color: color ?? this.color,
      favorite: favorite ?? this.favorite,
      imageUrl: imageUrl ?? this.imageUrl,
      brand: brand ?? this.brand,
      season: season ?? this.season,
      wearCount: wearCount ?? this.wearCount,
    );
  }
}
