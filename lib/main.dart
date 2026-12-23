import 'package:material_ui/material_ui.dart';

import 'data/repositories/project_repository.dart';
import 'ui/core/studio_theme.dart';
import 'ui/features/home/views/home_screen.dart';

void main() {
  runApp(const DekorinStudioApp());
}

class DekorinStudioApp extends StatelessWidget {
  const DekorinStudioApp({super.key, this.projectRepository});

  final ProjectRepository? projectRepository;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Dekorin Studio',
      debugShowCheckedModeBanner: false,
      theme: StudioTheme.dark(),
      home: HomeScreen(
        projectRepository: projectRepository ?? ProjectRepository(),
      ),
    );
  }
}
