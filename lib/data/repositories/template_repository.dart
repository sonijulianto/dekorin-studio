import 'dart:convert';
import 'dart:typed_data';

import '../../domain/models/carousel_project.dart';
import '../../domain/models/community_template.dart';
import '../services/api_client.dart';

/// Repository communicating with `/api/v1/templates` on `dekorin_studio_api`.
class TemplateRepository {
  TemplateRepository({required this.apiClient});

  final ApiClient apiClient;

  Future<List<CommunityTemplate>> listTemplates({
    String? category,
    String? price,
    String sort = 'newest',
    String? query,
  }) async {
    final params = <String, String>{
      'sort': sort,
      if (category != null && category.isNotEmpty && category != 'Semua')
        'category': category,
      if (price != null && price.isNotEmpty) 'price': price,
      if (query != null && query.trim().isNotEmpty) 'q': query.trim(),
    };
    final qs = Uri(queryParameters: params).query;
    final data = await apiClient.getJson('/api/v1/templates?$qs');
    final rawList = data['templates'] as List<dynamic>? ?? const [];
    return rawList
        .whereType<Map<String, dynamic>>()
        .map(CommunityTemplate.fromJson)
        .toList();
  }

  /// Publishes [project] as a community template with mandatory [previewSlides] PNGs.
  /// Private user photo file paths are automatically stripped into empty `+` slots.
  Future<CommunityTemplate> publishTemplate({
    required CarouselProject project,
    required String title,
    required String description,
    required String category,
    required int priceCredits,
    required List<Uint8List> previewSlides,
  }) async {
    if (previewSlides.isEmpty) {
      throw const ApiException(
        'Minimal 1 gambar preview slide wajib disertakan.',
      );
    }

    // Strip private local file paths so buyers always receive clean `+` placeholder slots.
    final sanitizedLayers = project.layers.map((layer) {
      if (layer.isPhoto) {
        return layer.copyWith(imagePath: '');
      }
      return layer;
    }).toList();

    final sanitizedProject = project.copyWith(
      title: title,
      layers: sanitizedLayers,
    );

    final photoCount = project.layers.where((l) => l.isPhoto).length;
    final files = List.generate(
      previewSlides.length,
      (i) => (
        fieldName: 'previews',
        filename: 'slide_${(i + 1).toString().padLeft(2, '0')}.png',
        bytes: previewSlides[i],
      ),
    );

    final data = await apiClient.postMultipart(
      '/api/v1/templates',
      fields: {
        'title': title,
        'description': description,
        'category': category,
        'aspect_ratio': project.aspectRatio.name,
        'slide_count': project.slideCount.toString(),
        'photo_count': photoCount.toString(),
        'price_credits': priceCredits.toString(),
        'layout_json': jsonEncode(sanitizedProject.toJson()),
      },
      files: files,
    );

    final tplJson = data['template'] as Map<String, dynamic>? ?? const {};
    return CommunityTemplate.fromJson(tplJson);
  }

  /// Unlocks a free template or purchases a paid template (80/20 credit split).
  Future<({CarouselProject project, int newBalance, bool alreadyOwned})>
  acquireTemplate(String templateId) async {
    final data = await apiClient.postJson(
      '/api/v1/templates/$templateId/acquire',
      const {},
    );
    final rawLayout = data['layout_json'] as Map<String, dynamic>? ?? const {};
    final project = CarouselProject.fromJson(rawLayout);
    final newBalance = (data['new_balance'] as num?)?.toInt() ?? 0;
    final alreadyOwned = data['already_owned'] as bool? ?? false;
    return (
      project: project,
      newBalance: newBalance,
      alreadyOwned: alreadyOwned,
    );
  }

  Future<void> reportTemplate(String templateId, String reason) async {
    await apiClient.postJson(
      '/api/v1/templates/$templateId/report',
      {'reason': reason},
    );
  }
}
