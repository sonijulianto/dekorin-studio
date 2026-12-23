import 'package:material_ui/material_ui.dart';

import '../../../core/studio_theme.dart';
import '../view_models/auth_view_model.dart';

/// Matte-black SCRL-style Login / Register modal bottom sheet.
class AuthSheet extends StatefulWidget {
  const AuthSheet({super.key, required this.authViewModel});

  final AuthViewModel authViewModel;

  @override
  State<AuthSheet> createState() => _AuthSheetState();
}

class _AuthSheetState extends State<AuthSheet> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  bool _isRegisterMode = false;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final email = _emailController.text.trim();
    final password = _passwordController.text;
    final name = _nameController.text.trim();

    if (email.isEmpty || password.length < 6) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Masukkan email valid dan password minimal 6 karakter.'),
        ),
      );
      return;
    }

    final success = _isRegisterMode
        ? await widget.authViewModel.register(
            email: email,
            password: password,
            displayName: name.isEmpty ? email.split('@').first : name,
          )
        : await widget.authViewModel.login(
            email: email,
            password: password,
          );

    if (success && mounted) {
      Navigator.of(context).pop(true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;

    return ListenableBuilder(
      listenable: widget.authViewModel,
      builder: (context, _) {
        final vm = widget.authViewModel;

        return SafeArea(
          child: Padding(
            padding: EdgeInsets.only(bottom: bottomInset),
            child: Container(
              padding: const EdgeInsets.fromLTRB(18, 12, 18, 22),
              decoration: const BoxDecoration(
                color: StudioTheme.panelBg,
                borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
                border: Border(top: BorderSide(color: StudioTheme.border)),
              ),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Center(
                      child: Container(
                        width: 38,
                        height: 4,
                        margin: const EdgeInsets.only(bottom: 16),
                        decoration: BoxDecoration(
                          color: StudioTheme.border,
                          borderRadius: BorderRadius.circular(999),
                        ),
                      ),
                    ),
                    Row(
                      children: [
                        Container(
                          width: 38,
                          height: 38,
                          decoration: BoxDecoration(
                            color: Colors.black,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                              color: StudioTheme.pillBorder,
                              width: 0.7,
                            ),
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(9),
                            child: Image.asset(
                              'assets/branding/dekorin_logo.png',
                              fit: BoxFit.cover,
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                _isRegisterMode
                                    ? 'Buat Akun Kreator'
                                    : 'Masuk Dekorin Studio',
                                style: const TextStyle(
                                  fontSize: 17,
                                  fontWeight: FontWeight.w700,
                                  color: StudioTheme.textPrimary,
                                ),
                              ),
                              Text(
                                _isRegisterMode
                                    ? 'Bonus 100 Dekorin Credit untuk akun baru'
                                    : 'Publish & beli template komunitas',
                                style: const TextStyle(
                                  fontSize: 11.5,
                                  color: StudioTheme.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    // Segmented switch
                    Container(
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        color: StudioTheme.workspaceBg,
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(color: StudioTheme.border),
                      ),
                      child: Row(
                        children: [
                          _ModePill(
                            label: 'Masuk',
                            isActive: !_isRegisterMode,
                            onTap: () {
                              vm.clearError();
                              setState(() => _isRegisterMode = false);
                            },
                          ),
                          _ModePill(
                            label: 'Daftar (+100 Credit)',
                            isActive: _isRegisterMode,
                            onTap: () {
                              vm.clearError();
                              setState(() => _isRegisterMode = true);
                            },
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),
                    if (_isRegisterMode) ...[
                      TextField(
                        controller: _nameController,
                        textCapitalization: TextCapitalization.words,
                        decoration: _inputDecoration(
                          'Nama Kreator',
                          Icons.person_outline_rounded,
                        ),
                      ),
                      const SizedBox(height: 10),
                    ],
                    TextField(
                      controller: _emailController,
                      keyboardType: TextInputType.emailAddress,
                      autocorrect: false,
                      decoration: _inputDecoration(
                        'Email',
                        Icons.email_outlined,
                      ),
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: _passwordController,
                      obscureText: true,
                      decoration: _inputDecoration(
                        'Password (min. 6 karakter)',
                        Icons.lock_outline_rounded,
                      ),
                      onSubmitted: (_) => _submit(),
                    ),
                    if (vm.errorMessage != null) ...[
                      const SizedBox(height: 12),
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: const Color(0x33E57373),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: const Color(0x88E57373)),
                        ),
                        child: Text(
                          vm.errorMessage!,
                          style: const TextStyle(
                            fontSize: 12,
                            color: Color(0xFFFFB4B4),
                          ),
                        ),
                      ),
                    ],
                    const SizedBox(height: 16),
                    FilledButton(
                      onPressed: vm.isBusy ? null : _submit,
                      style: FilledButton.styleFrom(
                        backgroundColor: StudioTheme.accent,
                        foregroundColor: const Color(0xFF181410),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(999),
                        ),
                      ),
                      child: vm.isBusy
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Color(0xFF181410),
                              ),
                            )
                          : Text(
                              _isRegisterMode ? 'Daftar Sekarang' : 'Masuk',
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  InputDecoration _inputDecoration(String hint, IconData icon) {
    return InputDecoration(
      hintText: hint,
      prefixIcon: Icon(icon, size: 19, color: StudioTheme.textSecondary),
      filled: true,
      fillColor: StudioTheme.surfaceBg,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: StudioTheme.border),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: StudioTheme.border),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: StudioTheme.accent),
      ),
    );
  }
}

class _ModePill extends StatelessWidget {
  const _ModePill({
    required this.label,
    required this.isActive,
    required this.onTap,
  });

  final String label;
  final bool isActive;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(999),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          padding: const EdgeInsets.symmetric(vertical: 8),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: isActive ? StudioTheme.surfaceBg : Colors.transparent,
            borderRadius: BorderRadius.circular(999),
          ),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: isActive
                  ? StudioTheme.textPrimary
                  : StudioTheme.textSecondary,
            ),
          ),
        ),
      ),
    );
  }
}
