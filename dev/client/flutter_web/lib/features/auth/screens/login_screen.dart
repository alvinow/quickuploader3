import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:responsive_framework/responsive_framework.dart';
import '../../../shared/widgets/custom_text_field.dart';
import '../../../shared/widgets/custom_button.dart';
import '../../../shared/widgets/language_selector.dart';
import '../providers/auth_provider.dart';
import '../../../core/i18n/localization_service.dart';
import '../../../core/i18n/localization_provider.dart';
import 'register_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({Key? key}) : super(key: key);

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  late LocalizationService _localizationService;
  bool _rememberMe = false;

  @override
  void initState() {
    super.initState();
    _localizationService = LocalizationService.instance;
    _localizationService.addListener(_onLanguageChanged);
    debugPrint('🟢 LoginScreen: initState() - Added listener to LocalizationService');
  }

  @override
  void dispose() {
    _localizationService.removeListener(_onLanguageChanged);
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _onLanguageChanged() {
    debugPrint('🔥 LoginScreen: _onLanguageChanged() called - Current language: ${_localizationService.currentLanguage}');
    debugPrint('🔥 LoginScreen: Testing direct service t() calls:');
    debugPrint('   - auth.email: ${_localizationService.t("auth.email")}');
    debugPrint('   - auth.password: ${_localizationService.t("auth.password")}');
    debugPrint('   - auth.sign_in: ${_localizationService.t("auth.sign_in")}');

    if (mounted) {
      debugPrint('🔄 LoginScreen: Calling setState() to rebuild UI');
      setState(() {
        // Force rebuild
      });
    }
  }

  String? _validateEmail(String? value, BuildContext context) {
    if (value == null || value.isEmpty) {
      return context.t('auth.email_required');
    }
    if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(value)) {
      return context.t('auth.email_invalid');
    }
    return null;
  }

  String? _validatePassword(String? value, BuildContext context) {
    if (value == null || value.isEmpty) {
      return context.t('auth.password_required');
    }
    if (value.length < 6) {
      return context.t('auth.password_min_length');
    }
    return null;
  }

  Future<void> _handleLogin() async {
    if (!_formKey.currentState!.validate()) return;

    final authProvider = context.read<AuthProvider>();
    final success = await authProvider.login(
      _emailController.text.trim(),
      _passwordController.text,
      rememberMe: _rememberMe,
    );

    if (success && mounted) {
      Navigator.of(context).pushReplacementNamed('/dashboard');
    }
  }

  @override
  Widget build(BuildContext context) {
    debugPrint('🟢 LoginScreen: build() called');
    debugPrint('🔑 LoginScreen: Testing context.t("auth.email"): ${context.t("auth.email")}');
    debugPrint('🔑 LoginScreen: Testing context.t("auth.password"): ${context.t("auth.password")}');
    debugPrint('🔑 LoginScreen: Testing context.t("auth.sign_in"): ${context.t("auth.sign_in")}');

    final isMobile = ResponsiveBreakpoints.of(context).isMobile;

    return Scaffold(
      body: SafeArea(
        child: Stack(
          children: [
            // Language selector in top-right corner
            Positioned(
              top: 16,
              right: 16,
              child: LanguageSelector(
                compact: true,
                showLabel: true,
              ),
            ),
            // Main content
            Center(
              child: SingleChildScrollView(
                padding: EdgeInsets.all(isMobile ? 16 : 24),
                child: ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: isMobile ? double.infinity : 400),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Icon(
                          Icons.cloud_upload_outlined,
                          size: isMobile ? 64 : 80,
                          color: Theme.of(context).colorScheme.primary,
                        ),
                        SizedBox(height: isMobile ? 16 : 24),
                        Text(
                          context.t('auth.welcome_back'),
                          style: (isMobile
                              ? Theme.of(context).textTheme.headlineSmall
                              : Theme.of(context).textTheme.headlineMedium)?.copyWith(
                                fontWeight: FontWeight.bold,
                                color: Theme.of(context).colorScheme.onSurface,
                              ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          context.t('auth.sign_in_description'),
                          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                                color: Theme.of(context).colorScheme.onSurfaceVariant,
                                fontSize: isMobile ? 14 : null,
                              ),
                          textAlign: TextAlign.center,
                        ),
                        SizedBox(height: isMobile ? 24 : 32),
                        CustomTextField(
                          label: context.t('auth.email'),
                          hint: context.t('auth.email_hint'),
                          controller: _emailController,
                          keyboardType: TextInputType.emailAddress,
                          validator: (value) => _validateEmail(value, context),
                          prefixIcon: Icons.email_outlined,
                        ),
                        SizedBox(height: isMobile ? 12 : 16),
                        CustomTextField(
                          label: context.t('auth.password'),
                          hint: context.t('auth.password_hint'),
                          controller: _passwordController,
                          obscureText: true,
                          validator: (value) => _validatePassword(value, context),
                          prefixIcon: Icons.lock_outlined,
                        ),
                        SizedBox(height: isMobile ? 12 : 16),
                        // Remember me checkbox
                        Row(
                          children: [
                            Checkbox(
                              value: _rememberMe,
                              onChanged: (value) {
                                setState(() {
                                  _rememberMe = value ?? false;
                                });
                              },
                              materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                              visualDensity: VisualDensity.compact,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: GestureDetector(
                                onTap: () {
                                  setState(() {
                                    _rememberMe = !_rememberMe;
                                  });
                                },
                                child: Text(
                                  context.t('auth.remember_me'),
                                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                    fontSize: isMobile ? 14 : null,
                                    color: Theme.of(context).colorScheme.onSurface,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: isMobile ? 16 : 24),
                        Consumer<AuthProvider>(
                          builder: (context, authProvider, child) {
                            return Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                if (authProvider.error != null) ...[
                                  Container(
                                    padding: const EdgeInsets.all(12),
                                    decoration: BoxDecoration(
                                      color: Theme.of(context).colorScheme.errorContainer,
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Row(
                                      children: [
                                        Icon(
                                          Icons.error_outline,
                                          color: Theme.of(context).colorScheme.error,
                                          size: 20,
                                        ),
                                        const SizedBox(width: 8),
                                        Expanded(
                                          child: Text(
                                            authProvider.error!,
                                            style: TextStyle(
                                              color: Theme.of(context).colorScheme.error,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  SizedBox(height: isMobile ? 12 : 16),
                                ],
                                CustomButton(
                                  text: context.t('auth.sign_in'),
                                  onPressed: _handleLogin,
                                  isLoading: authProvider.isLoading,
                                  width: double.infinity,
                                  isCompact: isMobile,
                                ),
                              ],
                            );
                          },
                        ),
                        SizedBox(height: isMobile ? 16 : 24),
                        Wrap(
                          alignment: WrapAlignment.center,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            Text(
                              context.t('auth.no_account'),
                              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                fontSize: isMobile ? 14 : null,
                              ),
                            ),
                            TextButton(
                              onPressed: () {
                                Navigator.of(context).push(
                                  MaterialPageRoute(
                                    builder: (context) => const RegisterScreen(),
                                  ),
                                );
                              },
                              style: TextButton.styleFrom(
                                padding: EdgeInsets.symmetric(
                                  horizontal: isMobile ? 8 : 16,
                                  vertical: isMobile ? 4 : 8,
                                ),
                              ),
                              child: Text(
                                context.t('auth.sign_up'),
                                style: TextStyle(
                                  fontSize: isMobile ? 14 : null,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}