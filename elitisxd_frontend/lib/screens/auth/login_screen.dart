import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../constants/colors.dart';
import '../../constants/spacing.dart';
import '../../theme/app_typography.dart';
import '../../routes/app_routes.dart';
import '../../providers/auth_provider.dart';
import '../../utils/validator.dart';
import '../../widgets/forms/custom_text_field.dart';
import '../../widgets/buttons/primary_button.dart';
import 'widgets/auth_header.dart';

/// Login Screen — halaman masuk untuk User & Admin.
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen>
    with SingleTickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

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
    _emailController.dispose();
    _passwordController.dispose();
    _animController.dispose();
    super.dispose();
  }

  Future<void> _handleLogin() async {
    if (!_formKey.currentState!.validate()) return;

    final authProvider = context.read<AuthProvider>();
    final success = await authProvider.login(
      _emailController.text.trim(),
      _passwordController.text,
    );

    if (!mounted) return;

    if (success) {
      final route = authProvider.isAdmin
          ? AppRoutes.adminDashboard
          : AppRoutes.home;
      Navigator.of(context).pushReplacementNamed(route);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(authProvider.errorMessage ?? 'Login gagal'),
          backgroundColor: AppColors.error,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: FadeTransition(
              opacity: _fadeAnimation,
              child: Form(
                key: _formKey,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // ─── Header ────────────────────────────
                    AuthHeader(
                      title: 'Selamat Datang',
                      subtitle: 'Masuk ke akun Elitisxd kamu',
                      logo: Image.asset(
                        'assets/images/blacklogo.png',
                        width: 110,
                        height: 110,
                        fit: BoxFit.contain,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xl),

                    // ─── Email ─────────────────────────────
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

                    // ─── Password ──────────────────────────
                    PasswordTextField(
                      controller: _passwordController,
                      label: 'Password',
                      textInputAction: TextInputAction.done,
                      onFieldSubmitted: (_) => _handleLogin(),
                      validator: AppValidator.validatePassword,
                    ),
                    const SizedBox(height: AppSpacing.sm),

                    // ─── Remember Me ──────────────────────
                    _buildRememberMe(),
                    const SizedBox(height: AppSpacing.lg),

                    // ─── Login Button ─────────────────────
                    Consumer<AuthProvider>(
                      builder: (context, auth, _) => PrimaryButton(
                        text: 'Masuk',
                        isLoading: auth.isLoading,
                        onPressed: _handleLogin,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.lg),

                    // ─── Register Link ────────────────────
                    _buildRegisterLink(),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildRememberMe() {
    return Consumer<AuthProvider>(
      builder: (context, auth, _) => Row(
        children: [
          SizedBox(
            width: 24,
            height: 24,
            child: Checkbox(
              value: auth.rememberMe,
              onChanged: (v) => auth.rememberMe = v ?? false,
              activeColor: AppColors.primary,
              side: const BorderSide(color: AppColors.textMuted),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(4),
              ),
            ),
          ),
          const SizedBox(width: 8),
          Text(
            'Ingat Saya',
            style: AppTypography.bodySmall.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRegisterLink() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          'Belum punya akun? ',
          style: AppTypography.bodySmall.copyWith(
            color: AppColors.textMuted,
          ),
        ),
        GestureDetector(
          onTap: () => Navigator.of(context).pushNamed(AppRoutes.register),
          child: Text(
            'Daftar',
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
