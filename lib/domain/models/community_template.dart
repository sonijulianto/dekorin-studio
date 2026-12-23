import 'app_user.dart';

/// Community-published carousel template served by `dekorin_studio_api`.
class CommunityTemplate {
  const CommunityTemplate({
    required this.id,
    required this.creatorId,
    required this.title,
    required this.description,
    required this.category,
    required this.aspectRatio,
    required this.slideCount,
    required this.photoCount,
    required this.priceCredits,
    required this.previewUrls,
    required this.usesCount,
    this.creator,
  });

  final String id;
  final String creatorId;
  final String title;
  final String description;
  final String category;
  final String aspectRatio;
  final int slideCount;
  final int photoCount;
  final int priceCredits;
  final List<String> previewUrls;
  final int usesCount;
  final AppUser? creator;

  bool get isFree => priceCredits <= 0;

  factory CommunityTemplate.fromJson(Map<String, dynamic> json) {
    final rawPreviews = json['preview_urls'];
    final previews = rawPreviews is List
        ? rawPreviews.whereType<String>().toList()
        : const <String>[];

    final rawCreator = json['creator'];
    final creator = rawCreator is Map<String, dynamic>
        ? AppUser.fromJson(rawCreator)
        : null;

    return CommunityTemplate(
      id: json['id'] as String? ?? '',
      creatorId: json['creator_id'] as String? ?? '',
      title: json['title'] as String? ?? 'Template',
      description: json['description'] as String? ?? '',
      category: json['category'] as String? ?? 'Scrapbook',
      aspectRatio: json['aspect_ratio'] as String? ?? 'portrait4x5',
      slideCount: (json['slide_count'] as num?)?.toInt() ?? 4,
      photoCount: (json['photo_count'] as num?)?.toInt() ?? 0,
      priceCredits: (json['price_credits'] as num?)?.toInt() ?? 0,
      previewUrls: previews,
      usesCount: (json['uses_count'] as num?)?.toInt() ?? 0,
      creator: creator,
    );
  }
}
