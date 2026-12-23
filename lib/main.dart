import 'package:material_ui/material_ui.dart';

import 'data/repositories/auth_repository.dart';
import 'data/repositories/project_repository.dart';
import 'data/repositories/template_repository.dart';
import 'data/services/api_client.dart';
import 'ui/core/studio_theme.dart';
import 'ui/features/auth/view_models/auth_view_model.dart';
import 'ui/features/home/views/home_screen.dart';

void main() {
  runApp(const DekorinStudioApp());
}

class DekorinStudioApp extends StatefulWidget {
  const DekorinStudioApp({
    super.key,
    this.projectRepository,
    this.authViewModel,
    this.templateRepository,
  });

  final ProjectRepository? projectRepository;
  final AuthViewModel? authViewModel;
  final TemplateRepository? templateRepository;

  @override
  State<DekorinStudioApp> createState() => _DekorinStudioAppState();
}

class _DekorinStudioAppState extends State<DekorinStudioApp> {
  late final AuthViewModel _authViewModel;
  late final TemplateRepository _templateRepository;
  late final bool _ownsAuthVm;

  @override
  void initState() {
    super.initState();
    final apiClient = ApiClient();
    _templateRepository =
        widget.templateRepository ?? TemplateRepository(apiClient: apiClient);

    if (widget.authViewModel != null) {
      _authViewModel = widget.authViewModel!;
      _ownsAuthVm = false;
    } else {
      _authViewModel = AuthViewModel(
        authRepository: AuthRepository(apiClient: apiClient),
      )..restoreSession();
      _ownsAuthVm = true;
    }
  }

  @override
  void dispose() {
    if (_ownsAuthVm) {
      _authViewModel.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Dekorin Studio',
      debugShowCheckedModeBanner: false,
      theme: StudioTheme.dark(),
      home: HomeScreen(
        projectRepository: widget.projectRepository ?? ProjectRepository(),
        authViewModel: _authViewModel,
        templateRepository: _templateRepository,
      ),
    );
  }
}
