import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../constants/colors.dart';
import '../../constants/spacing.dart';
import '../../theme/app_typography.dart';
import '../../providers/auth_provider.dart';
import '../../utils/validator.dart';
import '../../widgets/forms/custom_text_field.dart';
import '../../widgets/buttons/primary_button.dart';
import 'widgets/auth_header.dart';

/// Register Screen — halaman pendaftaran akun baru.
class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen>
    with SingleTickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _usernameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  late AnimationController _animController;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _fadeAnimation = CurvedAnimation(
      parent: _animController,
      curve: Curves.easeInOut,
    );
    _animController.forward();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _usernameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    _animController.dispose();
    super.dispose();
  }

  Future<void> _handleRegister() async {
    if (!_formKey.currentState!.validate()) return;

    final authProvider = context.read<AuthProvider>();
    final success = await authProvider.register(
      name: _nameController.text.trim(),
      username: _usernameController.text.trim(),
      email: _emailController.text.trim(),
      password: _passwordController.text,
    );

    if (!mounted) return;

    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Pendaftaran berhasil! Silakan masuk.'),
          backgroundColor: AppColors.success,
        ),
      );
      Navigator.of(context).pop(); // Kembali ke Login
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(authProvider.errorMessage ?? 'Pendaftaran gagal'),
          backgroundColor: AppColors.error,
        ),
      );
    }
  }

  String? _validateConfirmPassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'Konfirmasi password tidak boleh kosong';
    }
    if (value != _passwordController.text) {
      return 'Password tidak sama';
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: FadeTransition(
            opacity: _fadeAnimation,
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // ─── Header ────────────────────────────
                  AuthHeader(
                    title: 'Buat Akun Baru',
                    subtitle: 'Mulai perjalanan filmmu bersama Elitisxd',
                    logo: Image.asset(
                      'assets/images/blacklogo.png',
                      width: 105,
                      height: 105,
                      fit: BoxFit.contain,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xl),

                  // ─── Nama Lengkap ─────────────────────
                  AppTextField(
                    controller: _nameController,
                    label: 'Nama Lengkap',
                    prefixIcon: Icons.person_outline,
                    textInputAction: TextInputAction.next,
                    validator: (v) =>
                        AppValidator.validateRequired(v, 'Nama Lengkap'),
                  ),
                  const SizedBox(height: AppSpacing.md),

                  // ─── Username ──────────────────────────
                  AppTextField(
                    controller: _usernameController,
                    label: 'Username',
                    prefixIcon: Icons.alternate_email,
                    textInputAction: TextInputAction.next,
                    validator: (v) =>
                        AppValidator.validateRequired(v, 'Username'),
                  ),
                  const SizedBox(height: AppSpacing.md),

                  // ─── Email ────────────────────────────
                  AppTextField(
                    controller: _emailController,
                    label: 'Email',
                    hint: 'contoh@email.com',
                    prefixIcon: Icons.email_outlined,
                    keyboardType: TextInputType.emailAddress,
                    textInputAction: TextInputAction.next,
                    validator: AppValidator.validateEmail,
                  ),
                  const SizedBox(height: AppSpacing.md),

                  // ─── Password ─────────────────────────
                  PasswordTextField(
                    controller: _passwordController,
                    label: 'Password',
                    textInputAction: TextInputAction.next,
                    validator: AppValidator.validatePassword,
                  ),
                  const SizedBox(height: AppSpacing.md),

                  // ─── Konfirmasi Password ──────────────
                  PasswordTextField(
                    controller: _confirmPasswordController,
                    label: 'Konfirmasi Password',
                    textInputAction: TextInputAction.done,
                    onFieldSubmitted: (_) => _handleRegister(),
                    validator: _validateConfirmPassword,
                  ),
                  const SizedBox(height: AppSpacing.lg),

                  // ─── Register Button ──────────────────
                  Consumer<AuthProvider>(
                    builder: (context, auth, _) => PrimaryButton(
                      text: 'Daftar',
                      isLoading: auth.isLoading,
                      onPressed: _handleRegister,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),

                  // ─── Login Link ───────────────────────
                  _buildLoginLink(),
                  const SizedBox(height: AppSpacing.lg),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLoginLink() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          'Sudah punya akun? ',
          style: AppTypography.bodySmall.copyWith(
            color: AppColors.textMuted,
          ),
        ),
        GestureDetector(
          onTap: () => Navigator.of(context).pop(),
          child: Text(
            'Masuk',
            style: AppTypography.bodySmall.copyWith(
              color: AppColors.primary,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }
}
