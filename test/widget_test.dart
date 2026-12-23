import 'package:dekorin_studio/data/repositories/auth_repository.dart';
import 'package:dekorin_studio/data/repositories/project_repository.dart';
import 'package:dekorin_studio/data/services/api_client.dart';
import 'package:dekorin_studio/domain/models/app_user.dart';
import 'package:dekorin_studio/domain/models/carousel_project.dart';
import 'package:dekorin_studio/domain/models/studio_decor.dart';
import 'package:dekorin_studio/main.dart';
import 'package:dekorin_studio/ui/features/auth/view_models/auth_view_model.dart';
import 'package:dekorin_studio/ui/features/editor/view_models/editor_view_model.dart';
import 'package:dekorin_studio/ui/features/editor/views/editor_screen.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

class _InMemoryProjectRepository extends ProjectRepository {
  final List<CarouselProject> _items = [];

  @override
  Future<List<CarouselProject>> loadDrafts() async => List.of(_items);

  @override
  Future<List<CarouselProject>> saveDraft(CarouselProject project) async {
    _items.removeWhere((p) => p.id == project.id);
    _items.insert(0, project);
    return List.of(_items);
  }

  @override
  Future<List<CarouselProject>> deleteDraft(String id) async {
    _items.removeWhere((p) => p.id == id);
    return List.of(_items);
  }
}

class _FakeAuthRepository extends AuthRepository {
  _FakeAuthRepository() : super(apiClient: ApiClient());

  @override
  Future<AppUser?> restoreSession() async => null;

  @override
  Future<void> logout() async {}
}

void main() {
  testWidgets(
    'Dekorin Studio shows SCRL-style Home screen and opens editor',
    (WidgetTester tester) async {
      final authVm = AuthViewModel(authRepository: _FakeAuthRepository());
      addTearDown(authVm.dispose);

      await tester.pumpWidget(
        DekorinStudioApp(
          projectRepository: _InMemoryProjectRepository(),
          authViewModel: authVm,
        ),
      );
      await tester.pumpAndSettle();

      // SCRL-style Home elements
      expect(find.text('DEKORIN'), findsOneWidget);
      expect(find.text('Untukmu'), findsOneWidget);
      expect(find.text('Musim Perayaan'), findsOneWidget);
      expect(find.text('Beranda'), findsOneWidget);
      expect(find.text('Template'), findsOneWidget);
      expect(find.text('Proyek'), findsOneWidget);
      expect(find.text('Profil'), findsOneWidget);

      // Navigate into blank editor canvas via detached '+' button
      await tester.tap(find.byIcon(Icons.add_rounded).last);
      await tester.pumpAndSettle();

      expect(find.byTooltip('Undo'), findsOneWidget);
      expect(find.byTooltip('Redo'), findsOneWidget);
      expect(find.byTooltip('Pengaturan Canvas'), findsOneWidget);
      expect(find.byTooltip('Export HD'), findsOneWidget);
      expect(find.byTooltip('Foto'), findsOneWidget);
      expect(find.byTooltip('Teks'), findsOneWidget);
      expect(find.byTooltip('Stiker'), findsOneWidget);
      expect(find.byTooltip('Template'), findsOneWidget);
      expect(find.byTooltip('Tambah slide'), findsOneWidget);
      expect(find.text('Slide 1'), findsOneWidget);
    },
  );

  testWidgets(
    'SeamlessCanvas renders photo, text, sticker, and locked layers without ParentDataWidget error',
    (WidgetTester tester) async {
      final vm = EditorViewModel();
      final photo = vm.addPhotoLayer(
        imagePath: 'asset:assets/samples/beach.jpg',
      );
      vm.addStickerLayer(StudioSticker.tapeGold);
      vm.addTextLayer(text: 'Hello Canvas');
      vm.toggleLayerLocked(photo.id);

      await tester.pumpWidget(
        MaterialApp(home: EditorScreen(viewModel: vm)),
      );
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.text('Hello Canvas'), findsOneWidget);
    },
  );
}
