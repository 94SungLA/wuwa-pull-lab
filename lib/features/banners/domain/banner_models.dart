enum BannerType {
  limitedCharacter('limited_character'),
  limitedWeapon('limited_weapon'),
  standardCharacter('standard_character'),
  standardWeapon('standard_weapon'),
  novice('novice');

  const BannerType(this.value);
  final String value;

  static BannerType fromValue(String value) {
    return BannerType.values.firstWhere(
      (type) => type.value == value,
      orElse: () => BannerType.limitedCharacter,
    );
  }
}

enum ItemType {
  character('character'),
  weapon('weapon');

  const ItemType(this.value);
  final String value;

  static ItemType fromValue(String value) {
    return ItemType.values.firstWhere(
      (type) => type.value == value,
      orElse: () => ItemType.character,
    );
  }
}

enum FeaturedGuaranteeMode {
  fiftyFiftyThenGuarantee('5050_then_guarantee'),
  alwaysFeatured('always_featured'),
  targeted('targeted'),
  none('none');

  const FeaturedGuaranteeMode(this.value);
  final String value;

  static FeaturedGuaranteeMode fromValue(String value) {
    return FeaturedGuaranteeMode.values.firstWhere(
      (mode) => mode.value == value,
      orElse: () => FeaturedGuaranteeMode.none,
    );
  }
}

enum BannerSourceStatus { live, cached, fallback }

class BannerFeed {
  const BannerFeed({
    required this.source,
    required this.sourceStatus,
    required this.fetchedAt,
    required this.versionLabel,
    required this.banners,
  });

  final String source;
  final BannerSourceStatus sourceStatus;
  final DateTime fetchedAt;
  final String versionLabel;
  final List<Banner> banners;

  Banner? bannerById(String bannerId) {
    for (final banner in banners) {
      if (banner.bannerId == bannerId) {
        return banner;
      }
    }
    return null;
  }

  factory BannerFeed.fromJson(Map<String, dynamic> json) {
    return BannerFeed(
      source: json['source'] as String? ?? 'unknown',
      sourceStatus: switch (json['sourceStatus'] as String? ?? 'fallback') {
        'live' => BannerSourceStatus.live,
        'cached' => BannerSourceStatus.cached,
        _ => BannerSourceStatus.fallback,
      },
      fetchedAt: DateTime.parse(json['fetchedAt'] as String),
      versionLabel: json['versionLabel'] as String? ?? '',
      banners: (json['banners'] as List<dynamic>? ?? [])
          .map((entry) => Banner.fromJson(entry as Map<String, dynamic>))
          .toList(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'source': source,
      'sourceStatus': sourceStatus.name,
      'fetchedAt': fetchedAt.toIso8601String(),
      'versionLabel': versionLabel,
      'banners': banners.map((banner) => banner.toJson()).toList(),
    };
  }
}

class Banner {
  const Banner({
    required this.bannerId,
    required this.bannerType,
    required this.name,
    required this.startAt,
    required this.endAt,
    required this.featuredFiveStars,
    required this.featuredFourStars,
    required this.pityRules,
    required this.media,
  });

  final String bannerId;
  final BannerType bannerType;
  final String name;
  final DateTime startAt;
  final DateTime endAt;
  final List<FeaturedItem> featuredFiveStars;
  final List<FeaturedItem> featuredFourStars;
  final PityRules pityRules;
  final BannerMedia media;

  String get simulationSessionKey => pityRules.pitySharedGroup.trim().isEmpty
      ? bannerId
      : pityRules.pitySharedGroup.trim();

  factory Banner.fromJson(Map<String, dynamic> json) {
    return Banner(
      bannerId: json['bannerId'] as String,
      bannerType: BannerType.fromValue(json['bannerType'] as String? ?? ''),
      name: json['name'] as String? ?? '',
      startAt: DateTime.parse(json['startAt'] as String),
      endAt: DateTime.parse(json['endAt'] as String),
      featuredFiveStars: (json['featuredFiveStars'] as List<dynamic>? ?? [])
          .map((entry) => FeaturedItem.fromJson(entry as Map<String, dynamic>))
          .toList(),
      featuredFourStars: (json['featuredFourStars'] as List<dynamic>? ?? [])
          .map((entry) => FeaturedItem.fromJson(entry as Map<String, dynamic>))
          .toList(),
      pityRules: PityRules.fromJson(json['pityRules'] as Map<String, dynamic>),
      media: BannerMedia.fromJson(json['media'] as Map<String, dynamic>? ?? {}),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'bannerId': bannerId,
      'bannerType': bannerType.value,
      'name': name,
      'startAt': startAt.toIso8601String(),
      'endAt': endAt.toIso8601String(),
      'featuredFiveStars': featuredFiveStars
          .map((item) => item.toJson())
          .toList(),
      'featuredFourStars': featuredFourStars
          .map((item) => item.toJson())
          .toList(),
      'pityRules': pityRules.toJson(),
      'media': media.toJson(),
    };
  }
}

class FeaturedItem {
  const FeaturedItem({
    required this.id,
    required this.name,
    required this.rarity,
    required this.itemType,
    this.weaponClass,
    this.element,
    this.imageUrl,
    this.displayName,
    this.cardAssetPath,
    this.iconAssetPath,
  });

  final String id;
  final String name;
  final int rarity;
  final ItemType itemType;
  final String? weaponClass;
  final String? element;
  final String? imageUrl;
  final String? displayName;
  final String? cardAssetPath;
  final String? iconAssetPath;

  String get resolvedName =>
      (displayName != null && displayName!.trim().isNotEmpty)
      ? displayName!.trim()
      : name;

  String get resolvedCardAssetPath =>
      (cardAssetPath != null && cardAssetPath!.trim().isNotEmpty)
      ? cardAssetPath!.trim()
      : 'assets/cards/$id.png';

  String get resolvedIconAssetPath =>
      (iconAssetPath != null && iconAssetPath!.trim().isNotEmpty)
      ? iconAssetPath!.trim()
      : resolvedCardAssetPath;

  factory FeaturedItem.fromJson(Map<String, dynamic> json) {
    return FeaturedItem(
      id: json['id'] as String,
      name: json['name'] as String? ?? '',
      rarity: json['rarity'] as int? ?? 4,
      itemType: ItemType.fromValue(json['itemType'] as String? ?? ''),
      weaponClass: json['weaponClass'] as String?,
      element: json['element'] as String?,
      imageUrl: json['imageUrl'] as String?,
      displayName: json['displayName'] as String?,
      cardAssetPath: json['cardAssetPath'] as String?,
      iconAssetPath: json['iconAssetPath'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'rarity': rarity,
      'itemType': itemType.value,
      'weaponClass': weaponClass,
      'element': element,
      'imageUrl': imageUrl,
      'displayName': displayName,
      'cardAssetPath': cardAssetPath,
      'iconAssetPath': iconAssetPath,
    };
  }
}

class PityRules {
  const PityRules({
    required this.hardPity5,
    required this.hardPity4,
    required this.baseRate5,
    required this.baseRate4,
    required this.featured5GuaranteeMode,
    required this.featured4GuaranteeMode,
    required this.pitySharedGroup,
  });

  final int hardPity5;
  final int hardPity4;
  final double baseRate5;
  final double baseRate4;
  final FeaturedGuaranteeMode featured5GuaranteeMode;
  final String featured4GuaranteeMode;
  final String pitySharedGroup;

  factory PityRules.fromJson(Map<String, dynamic> json) {
    return PityRules(
      hardPity5: json['hardPity5'] as int? ?? 80,
      hardPity4: json['hardPity4'] as int? ?? 10,
      baseRate5: (json['baseRate5'] as num?)?.toDouble() ?? 0.008,
      baseRate4: (json['baseRate4'] as num?)?.toDouble() ?? 0.06,
      featured5GuaranteeMode: FeaturedGuaranteeMode.fromValue(
        json['featured5GuaranteeMode'] as String? ?? '',
      ),
      featured4GuaranteeMode:
          json['featured4GuaranteeMode'] as String? ?? 'none',
      pitySharedGroup: json['pitySharedGroup'] as String? ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'hardPity5': hardPity5,
      'hardPity4': hardPity4,
      'baseRate5': baseRate5,
      'baseRate4': baseRate4,
      'featured5GuaranteeMode': featured5GuaranteeMode.value,
      'featured4GuaranteeMode': featured4GuaranteeMode,
      'pitySharedGroup': pitySharedGroup,
    };
  }
}

class BannerMedia {
  const BannerMedia({
    this.cardImageUrl,
    this.splashImageUrl,
    this.localAnimationProfileId,
  });

  final String? cardImageUrl;
  final String? splashImageUrl;
  final String? localAnimationProfileId;

  factory BannerMedia.fromJson(Map<String, dynamic> json) {
    return BannerMedia(
      cardImageUrl: json['cardImageUrl'] as String?,
      splashImageUrl: json['splashImageUrl'] as String?,
      localAnimationProfileId: json['localAnimationProfileId'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'cardImageUrl': cardImageUrl,
      'splashImageUrl': splashImageUrl,
      'localAnimationProfileId': localAnimationProfileId,
    };
  }
}
