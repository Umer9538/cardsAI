import 'package:flutter/foundation.dart';

import 'nutrition.dart';

/// Where a food's figures came from. Drives the "AI estimate" labelling and
/// tells the eval pipeline which numbers a person corrected.
enum FoodSource { ai, barcode, database, manual }

/// How sure the scan pipeline is about one identified item.
enum FoodConfidence { high, medium, low, unknown }

/// One identified food inside a meal or a scan result.
@immutable
class FoodItem {
  const FoodItem({
    required this.id,
    required this.name,
    required this.nutrition,
    this.portionDescription = '',
    this.portionGrams,
    this.source = FoodSource.ai,
    this.confidence = FoodConfidence.unknown,
    this.userEdited = false,
    this.imageUrl,
    this.localName,
    this.localPortion,
    this.localLanguage,
  });

  final String id;
  final String name;

  /// Figures for the portion actually eaten, not per 100g.
  final Nutrition nutrition;

  /// Household description of the portion — "1 cup", "2 slices".
  final String portionDescription;

  /// Estimated weight, when the source provides one.
  final double? portionGrams;

  final FoodSource source;
  final FoodConfidence confidence;

  /// A picture of the product itself, when the database has one.
  ///
  /// Open Food Facts photographs packaging, so a barcode scan can show the jar
  /// the person is holding rather than the stock plate of food the artboard
  /// ships. Null for anything the model estimated — there the user's own photo
  /// is the picture.
  final String? imageUrl;

  /// The food named in the reader's own language — "چکن کڑاہی" — when the
  /// source gave one: the scan model writes it beside the English, and the
  /// Gulf tables carry Arabic. [name] stays English underneath, because it is
  /// what the databases, the home measures and Apple Health understand.
  final String? localName;

  /// [portionDescription] in the same language, "آدھی پلیٹ".
  final String? localPortion;

  /// Which language [localName] and [localPortion] are in (`ur`, `ar`).
  final String? localLanguage;

  /// The name to draw for a reader of [language]: the food's own local name
  /// when it is in that language, else the English.
  String displayName(String language) =>
      language == localLanguage && (localName?.isNotEmpty ?? false)
      ? localName!
      : name;

  /// The portion to draw for a reader of [language], or null to fall back to
  /// translating [portionDescription] word by word.
  String? displayPortion(String language) =>
      language == localLanguage && (localPortion?.isNotEmpty ?? false)
      ? localPortion
      : null;

  /// Set once someone changes a value, so an edit is never silently overwritten
  /// by a re-analysis, and so the edit rate can be measured.
  final bool userEdited;

  /// True when the item should render a "check this" affordance.
  bool get needsReview => confidence == FoodConfidence.low && !userEdited;

  /// Re-scales the figures to [factor] times the current portion.
  FoodItem scaledBy(double factor) => copyWith(
    nutrition: nutrition * factor,
    portionGrams: portionGrams == null ? null : portionGrams! * factor,
    userEdited: true,
  );

  FoodItem copyWith({
    String? id,
    String? name,
    Nutrition? nutrition,
    String? portionDescription,
    double? portionGrams,
    FoodSource? source,
    FoodConfidence? confidence,
    bool? userEdited,
    String? imageUrl,
  }) {
    // A new name is a new food as far as the translation goes: keeping the
    // old local name would show "Chicken karahi" in Urdu over a food someone
    // just renamed to "Mutton karahi".
    final renamed = name != null && name != this.name;
    return FoodItem(
      id: id ?? this.id,
      name: name ?? this.name,
      nutrition: nutrition ?? this.nutrition,
      portionDescription: portionDescription ?? this.portionDescription,
      portionGrams: portionGrams ?? this.portionGrams,
      source: source ?? this.source,
      confidence: confidence ?? this.confidence,
      userEdited: userEdited ?? this.userEdited,
      imageUrl: imageUrl ?? this.imageUrl,
      localName: renamed ? null : localName,
      localPortion: renamed ? null : localPortion,
      localLanguage: renamed ? null : localLanguage,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'nutrition': nutrition.toJson(),
    'portionDescription': portionDescription,
    'portionGrams': portionGrams,
    'source': source.name,
    'confidence': confidence.name,
    'userEdited': userEdited,
    'imageUrl': imageUrl,
    if (localName != null) 'localName': localName,
    if (localPortion != null) 'localPortion': localPortion,
    if (localLanguage != null) 'localLanguage': localLanguage,
  };

  factory FoodItem.fromJson(Map<String, dynamic> json) => FoodItem(
    id: json['id'] as String,
    name: json['name'] as String? ?? '',
    nutrition: Nutrition.fromJson(
      (json['nutrition'] as Map?)?.cast<String, dynamic>() ?? const {},
    ),
    portionDescription: json['portionDescription'] as String? ?? '',
    portionGrams: (json['portionGrams'] as num?)?.toDouble(),
    source: _enumOf(FoodSource.values, json['source'], FoodSource.ai),
    confidence: _enumOf(
      FoodConfidence.values,
      json['confidence'],
      FoodConfidence.unknown,
    ),
    userEdited: json['userEdited'] as bool? ?? false,
    imageUrl: json['imageUrl'] as String?,
    localName: json['localName'] as String?,
    localPortion: json['localPortion'] as String?,
    localLanguage: json['localLanguage'] as String?,
  );

  /// Unknown names fall back to [fallback] rather than throwing, so a value
  /// added server-side cannot crash an older build.
  static T _enumOf<T extends Enum>(List<T> values, Object? name, T fallback) {
    for (final value in values) {
      if (value.name == name) return value;
    }
    return fallback;
  }

  @override
  bool operator ==(Object other) => other is FoodItem && other.id == id;

  @override
  int get hashCode => id.hashCode;
}
