import '../../domain/models/carousel_project.dart';
import '../services/project_storage_service.dart';

/// Repository managing saved carousel drafts on local device storage.
class ProjectRepository {
  ProjectRepository({ProjectStorageService? storageService})
    : _storageService = storageService ?? ProjectStorageService();

  final ProjectStorageService _storageService;

  Future<List<CarouselProject>> loadDrafts() async {
    final rawItems = await _storageService.readAll();
    return rawItems.map(CarouselProject.fromJson).toList();
  }

  Future<List<CarouselProject>> saveDraft(CarouselProject project) async {
    final drafts = await loadDrafts();
    final existingIndex = drafts.indexWhere((d) => d.id == project.id);

    if (existingIndex != -1) {
      drafts.removeAt(existingIndex);
    }
    // Insert at top so the most recently updated draft appears first.
    drafts.insert(0, project);

    await _storageService.writeAll(
      drafts.map((d) => d.toJson()).toList(),
    );
    return drafts;
  }

  Future<List<CarouselProject>> deleteDraft(String id) async {
    final drafts = await loadDrafts();
    drafts.removeWhere((d) => d.id == id);

    await _storageService.writeAll(
      drafts.map((d) => d.toJson()).toList(),
    );
    return drafts;
  }
}
