class OutfitModel {
  final String id;
  final String title;
  final String subtitle;
  final String description;
  final String occasion;
  final List<String> itemTags;
  final String imageUrl;
  final int matchScore;
  final String styleTheme;
  final bool isAiPick;
  final bool isSaved;
  final int wearCount;

  const OutfitModel({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.description,
    required this.occasion,
    required this.itemTags,
    this.imageUrl = '',
    this.matchScore = 95,
    this.styleTheme = 'Earth Tones',
    this.isAiPick = false,
    this.isSaved = false,
    this.wearCount = 0,
  });

  factory OutfitModel.fromJson(Map<String, dynamic> json) {
    return OutfitModel(
      id: (json['_id'] ?? json['id'] ?? '').toString(),
      title: (json['title'] ?? '').toString(),
      subtitle: (json['subtitle'] ?? '').toString(),
      description: (json['description'] ?? '').toString(),
      occasion: (json['occasion'] ?? 'Studio casual').toString(),
      itemTags: (json['itemTags'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          const [],
      imageUrl: (json['imageUrl'] ?? '').toString(),
      matchScore: (json['matchScore'] ?? 95) as int,
      styleTheme: (json['styleTheme'] ?? 'Earth Tones').toString(),
      isAiPick: json['isAiPick'] == true,
      isSaved: json['isSaved'] == true,
      wearCount: (json['wearCount'] ?? 0) as int,
    );
  }

  OutfitModel copyWith({bool? isSaved, int? wearCount}) {
    return OutfitModel(
      id: id,
      title: title,
      subtitle: subtitle,
      description: description,
      occasion: occasion,
      itemTags: itemTags,
      imageUrl: imageUrl,
      matchScore: matchScore,
      styleTheme: styleTheme,
      isAiPick: isAiPick,
      isSaved: isSaved ?? this.isSaved,
      wearCount: wearCount ?? this.wearCount,
    );
  }
}

class PairingModel {
  final String id;
  final String title;
  final String subtitle;
  final String category;
  final String color;
  final String imageUrl;
  final int matchCount;
  final String matchLabel;
  final bool isSaved;

  const PairingModel({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.category,
    required this.color,
    this.imageUrl = '',
    this.matchCount = 0,
    this.matchLabel = 'looks',
    this.isSaved = false,
  });

  factory PairingModel.fromJson(Map<String, dynamic> json) {
    return PairingModel(
      id: (json['_id'] ?? json['id'] ?? '').toString(),
      title: (json['title'] ?? '').toString(),
      subtitle: (json['subtitle'] ?? '').toString(),
      category: (json['category'] ?? 'Tops').toString(),
      color: (json['color'] ?? 'Neutral').toString(),
      imageUrl: (json['imageUrl'] ?? '').toString(),
      matchCount: (json['matchCount'] ?? 0) as int,
      matchLabel: (json['matchLabel'] ?? 'looks').toString(),
      isSaved: json['isSaved'] == true,
    );
  }
}

class WeatherInfo {
  final int temperatureC;
  final String condition;
  final String display;

  const WeatherInfo({
    this.temperatureC = 18,
    this.condition = 'Mild & Sunny',
    this.display = '18°C · Mild & Sunny',
  });

  factory WeatherInfo.fromJson(Map<String, dynamic> json) {
    return WeatherInfo(
      temperatureC: (json['temperatureC'] ?? 18) as int,
      condition: (json['condition'] ?? 'Mild & Sunny').toString(),
      display: (json['display'] ?? '18°C · Mild & Sunny').toString(),
    );
  }
}

class WardrobeSnapshot {
  final int items;
  final int outfits;
  final int saved;
  final int wornPercentage;
  final String wornDisplay;

  const WardrobeSnapshot({
    this.items = 0,
    this.outfits = 0,
    this.saved = 0,
    this.wornPercentage = 0,
    this.wornDisplay = '0%',
  });

  factory WardrobeSnapshot.fromJson(Map<String, dynamic> json) {
    return WardrobeSnapshot(
      items: (json['items'] ?? 0) as int,
      outfits: (json['outfits'] ?? 0) as int,
      saved: (json['saved'] ?? 0) as int,
      wornPercentage: (json['wornPercentage'] ?? 0) as int,
      wornDisplay: (json['wornDisplay'] ?? '0%').toString(),
    );
  }
}

class HomeDashboardModel {
  final String greeting;
  final WeatherInfo weather;
  final OutfitModel? todaysPick;
  final List<PairingModel> closetPairings;
  final WardrobeSnapshot wardrobeSnapshot;

  const HomeDashboardModel({
    required this.greeting,
    required this.weather,
    required this.todaysPick,
    required this.closetPairings,
    required this.wardrobeSnapshot,
  });

  factory HomeDashboardModel.fromJson(Map<String, dynamic> json) {
    return HomeDashboardModel(
      greeting: (json['greeting'] ?? 'Good morning').toString(),
      weather: json['weather'] is Map<String, dynamic>
          ? WeatherInfo.fromJson(json['weather'])
          : const WeatherInfo(),
      todaysPick: json['todaysPick'] is Map<String, dynamic>
          ? OutfitModel.fromJson(json['todaysPick'])
          : null,
      closetPairings: (json['closetPairings'] as List<dynamic>?)
              ?.whereType<Map<String, dynamic>>()
              .map(PairingModel.fromJson)
              .toList() ??
          const [],
      wardrobeSnapshot: json['wardrobeSnapshot'] is Map<String, dynamic>
          ? WardrobeSnapshot.fromJson(json['wardrobeSnapshot'])
          : const WardrobeSnapshot(),
    );
  }
}
