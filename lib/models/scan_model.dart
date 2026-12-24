import 'package:flutter_outfit/models/outfit_model.dart';

class DetectedPieceModel {
  final String name;
  final String category;
  final String color;
  final int confidence;
  final String? savedClothingId;

  const DetectedPieceModel({
    required this.name,
    required this.category,
    required this.color,
    required this.confidence,
    this.savedClothingId,
  });

  factory DetectedPieceModel.fromJson(Map<String, dynamic> json) {
    return DetectedPieceModel(
      name: (json['name'] ?? '').toString(),
      category: (json['category'] ?? 'Tops').toString(),
      color: (json['color'] ?? 'Neutral').toString(),
      confidence: (json['confidence'] ?? 95) as int,
      savedClothingId: json['savedClothingId']?.toString(),
    );
  }
}

class OutfitScanModel {
  final String id;
  final String mode;
  final String imageUrl;
  final bool flashUsed;
  final String stylePalette;
  final List<DetectedPieceModel> detectedPieces;
  final List<OutfitModel> generatedOutfits;
  final DateTime? createdAt;

  const OutfitScanModel({
    required this.id,
    required this.mode,
    this.imageUrl = '',
    this.flashUsed = false,
    this.stylePalette = 'Earth Tones',
    this.detectedPieces = const [],
    this.generatedOutfits = const [],
    this.createdAt,
  });

  factory OutfitScanModel.fromJson(Map<String, dynamic> json) {
    return OutfitScanModel(
      id: (json['_id'] ?? json['id'] ?? '').toString(),
      mode: (json['mode'] ?? 'full_outfit').toString(),
      imageUrl: (json['imageUrl'] ?? '').toString(),
      flashUsed: json['flashUsed'] == true,
      stylePalette: (json['stylePalette'] ?? 'Earth Tones').toString(),
      detectedPieces: (json['detectedPieces'] as List<dynamic>?)
              ?.whereType<Map<String, dynamic>>()
              .map(DetectedPieceModel.fromJson)
              .toList() ??
          const [],
      generatedOutfits: (json['generatedOutfits'] as List<dynamic>?)
              ?.whereType<Map<String, dynamic>>()
              .map(OutfitModel.fromJson)
              .toList() ??
          const [],
      createdAt: json['createdAt'] != null
          ? DateTime.tryParse(json['createdAt'].toString())
          : null,
    );
  }
}
