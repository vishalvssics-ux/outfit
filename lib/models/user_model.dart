class UserModel {
  final String id;
  final String fullName;
  final String username;
  final String email;
  final String bio;
  final String styleTitle;
  final String avatarUrl;
  final List<String> styleTags;
  final bool dailyOutfitAlerts;
  final String authProvider;

  const UserModel({
    required this.id,
    required this.fullName,
    required this.username,
    required this.email,
    required this.bio,
    required this.styleTitle,
    required this.avatarUrl,
    required this.styleTags,
    required this.dailyOutfitAlerts,
    required this.authProvider,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: (json['_id'] ?? json['id'] ?? '').toString(),
      fullName: (json['fullName'] ?? '').toString(),
      username: (json['username'] ?? '').toString(),
      email: (json['email'] ?? '').toString(),
      bio: (json['bio'] ?? '').toString(),
      styleTitle: (json['styleTitle'] ?? 'Everyday Minimalist').toString(),
      avatarUrl: (json['avatarUrl'] ?? '').toString(),
      styleTags: (json['styleTags'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          const ['Minimal', 'Earth Tones'],
      dailyOutfitAlerts: json['dailyOutfitAlerts'] ?? true,
      authProvider: (json['authProvider'] ?? 'local').toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'fullName': fullName,
      'username': username,
      'email': email,
      'bio': bio,
      'styleTitle': styleTitle,
      'avatarUrl': avatarUrl,
      'styleTags': styleTags,
      'dailyOutfitAlerts': dailyOutfitAlerts,
      'authProvider': authProvider,
    };
  }

  UserModel copyWith({
    String? fullName,
    String? username,
    String? email,
    String? bio,
    String? styleTitle,
    String? avatarUrl,
    List<String>? styleTags,
    bool? dailyOutfitAlerts,
  }) {
    return UserModel(
      id: id,
      fullName: fullName ?? this.fullName,
      username: username ?? this.username,
      email: email ?? this.email,
      bio: bio ?? this.bio,
      styleTitle: styleTitle ?? this.styleTitle,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      styleTags: styleTags ?? this.styleTags,
      dailyOutfitAlerts: dailyOutfitAlerts ?? this.dailyOutfitAlerts,
      authProvider: authProvider,
    );
  }
}

class ProfileStats {
  final int items;
  final int outfits;
  final int saved;

  const ProfileStats({
    this.items = 0,
    this.outfits = 0,
    this.saved = 0,
  });

  factory ProfileStats.fromJson(Map<String, dynamic> json) {
    return ProfileStats(
      items: (json['items'] ?? 0) as int,
      outfits: (json['outfits'] ?? 0) as int,
      saved: (json['saved'] ?? 0) as int,
    );
  }
}
