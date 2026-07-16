import 'dart:convert';
import 'dart:typed_data';

enum ItemCategory { top, bottom, shoes }

extension ItemCategoryX on ItemCategory {
  String get label => switch (this) {
        ItemCategory.top => 'top',
        ItemCategory.bottom => 'bottom',
        ItemCategory.shoes => 'shoes',
      };

  String get plural => switch (this) {
        ItemCategory.top => 'Tops',
        ItemCategory.bottom => 'Bottoms',
        ItemCategory.shoes => 'Footwear',
      };

  static ItemCategory parse(String s) =>
      ItemCategory.values.firstWhere((c) => c.name == s, orElse: () => ItemCategory.top);
}

class ClosetItem {
  ClosetItem({
    required this.id,
    required this.name,
    required this.category,
    required this.tags,
    this.colorHex,
    this.imageB64,
    this.wornCount = 0,
    this.lastWorn,
    DateTime? addedAt,
  }) : addedAt = addedAt ?? DateTime.now();

  final String id;
  String name;
  ItemCategory category;
  List<String> tags;

  /// Dominant color extracted from the photo, as #RRGGBB.
  String? colorHex;

  /// Resized item photo, base64-encoded JPEG. Null for seeded demo items.
  String? imageB64;

  int wornCount;
  DateTime? lastWorn;
  final DateTime addedAt;

  bool get neverWorn => wornCount == 0;

  Uint8List? get imageBytes => imageB64 == null ? null : base64Decode(imageB64!);

  int? get daysSinceWorn =>
      lastWorn == null ? null : DateTime.now().difference(lastWorn!).inDays;

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'category': category.name,
        'tags': tags,
        'colorHex': colorHex,
        'imageB64': imageB64,
        'wornCount': wornCount,
        'lastWorn': lastWorn?.toIso8601String(),
        'addedAt': addedAt.toIso8601String(),
      };

  factory ClosetItem.fromJson(Map<String, dynamic> j) => ClosetItem(
        id: j['id'] as String,
        name: j['name'] as String,
        category: ItemCategoryX.parse(j['category'] as String),
        tags: (j['tags'] as List).cast<String>(),
        colorHex: j['colorHex'] as String?,
        imageB64: j['imageB64'] as String?,
        wornCount: (j['wornCount'] as num?)?.toInt() ?? 0,
        lastWorn: j['lastWorn'] == null ? null : DateTime.parse(j['lastWorn'] as String),
        addedAt: j['addedAt'] == null ? null : DateTime.parse(j['addedAt'] as String),
      );
}

class SavedLook {
  SavedLook({
    required this.id,
    required this.name,
    required this.topId,
    required this.bottomId,
    required this.shoesId,
    this.wornCount = 0,
    DateTime? savedAt,
  }) : savedAt = savedAt ?? DateTime.now();

  final String id;
  String name;
  final String topId;
  final String bottomId;
  final String shoesId;
  int wornCount;
  final DateTime savedAt;

  bool get worn => wornCount > 0;

  List<String> get itemIds => [topId, bottomId, shoesId];

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'topId': topId,
        'bottomId': bottomId,
        'shoesId': shoesId,
        'wornCount': wornCount,
        'savedAt': savedAt.toIso8601String(),
      };

  factory SavedLook.fromJson(Map<String, dynamic> j) => SavedLook(
        id: j['id'] as String,
        name: j['name'] as String,
        topId: j['topId'] as String,
        bottomId: j['bottomId'] as String,
        shoesId: j['shoesId'] as String,
        wornCount: (j['wornCount'] as num?)?.toInt() ?? 0,
        savedAt: j['savedAt'] == null ? null : DateTime.parse(j['savedAt'] as String),
      );
}

/// Vibes the onboarding swipe can teach the stylist.
const kAllVibes = [
  'streetwear', 'minimal', 'y2k', 'sporty', 'boho', 'office', 'grunge', 'clean girl',
];
