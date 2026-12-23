import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../app/theme.dart';
import '../../core/widgets/quantum_loader.dart';
import 'auth_service.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({
    super.key,
    required this.onAuthenticated,
    this.themeMode = ThemeMode.light,
    this.onToggleTheme,
  });

  final ValueChanged<AuthSession> onAuthenticated;
  final ThemeMode themeMode;
  final VoidCallback? onToggleTheme;

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  bool _isSignUp = false;
  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;
  bool _rememberMe = true;
  bool _agreeTerms = true;
  bool _submitting = false;
  String? _errorMessage;
  String? _infoMessage;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (_isSignUp && !_agreeTerms) {
      setState(() {
        _errorMessage = 'Please agree to the Terms & Conditions to continue.';
      });
      return;
    }

    setState(() {
      _submitting = true;
      _errorMessage = null;
      _infoMessage = null;
    });

    final result = _isSignUp
        ? await AuthService.signUp(
            fullName: _nameController.text,
            email: _emailController.text,
            password: _passwordController.text,
          )
        : await AuthService.signIn(
            email: _emailController.text,
            password: _passwordController.text,
          );

    if (!mounted) return;

    setState(() {
      _submitting = false;
      _errorMessage = result.error;
      _infoMessage = result.infoMessage;
    });

    if (result.session != null) {
      widget.onAuthenticated(result.session!);
    } else if (result.infoMessage != null) {
      setState(() => _isSignUp = false);
    }
  }

  void _continueDemo() {
    final session = AuthService.enterDemoMode();
    widget.onAuthenticated(session);
  }

  @override
  Widget build(BuildContext context) {
    final dark = AppTheme.isDark(context);
    final sheetBg = dark ? AppTheme.darkSurface : AppTheme.stone;
    final muted = AppTheme.mutedText(context);
    final linkColor = dark ? AppTheme.lime : AppTheme.graphite;

    return Scaffold(
      backgroundColor: AppTheme.graphite,
      body: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset(
            'assets/branding/rdrps_hero.png',
            fit: BoxFit.cover,
            alignment: Alignment.center,
          ),
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.black.withValues(alpha: 0.56),
                  Colors.black.withValues(alpha: 0.42),
                  Colors.black.withValues(alpha: 0.72),
                ],
                stops: const [0.0, 0.35, 1.0],
              ),
            ),
          ),
          SafeArea(
            bottom: false,
            child: Stack(
              children: [
                if (widget.onToggleTheme != null)
                  Positioned(
                    top: 8,
                    right: 12,
                    child: IconButton(
                      tooltip:
                          dark ? 'Switch to light mode' : 'Switch to dark mode',
                      icon: Icon(
                        dark ? LucideIcons.sun : LucideIcons.moon,
                        size: 20,
                        color: Colors.white,
                      ),
                      onPressed: widget.onToggleTheme,
                    ),
                  ),
                LayoutBuilder(
                  builder: (context, constraints) {
                    return SingleChildScrollView(
                      child: ConstrainedBox(
                        constraints: BoxConstraints(
                          minHeight: constraints.maxHeight,
                        ),
                        child: IntrinsicHeight(
                          child: Column(
                            children: [
                              const SizedBox(height: 36),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(10),
                                    child: Image.asset(
                                      'assets/branding/rdrps_logo.png',
                                      width: 34,
                                      height: 34,
                                      fit: BoxFit.cover,
                                    ),
                                  ),
                                  const SizedBox(width: 9),
                                  const Text.rich(
                                    TextSpan(
                                      style: TextStyle(
                                        fontSize: 27,
                                        fontWeight: FontWeight.w900,
                                        letterSpacing: -0.5,
                                        shadows: [
                                          Shadow(
                                            color: Colors.black54,
                                            blurRadius: 10,
                                          ),
                                        ],
                                      ),
                                      children: [
                                        TextSpan(
                                          text: 'Raasta',
                                          style:
                                              TextStyle(color: AppTheme.lime),
                                        ),
                                        TextSpan(
                                          text: 'Care',
                                          style: TextStyle(color: Colors.white),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 6),
                              Text(
                                'Safer roads for Islamabad',
                                style: TextStyle(
                                  fontSize: 13,
                                  color: Colors.white.withValues(alpha: 0.9),
                                  fontWeight: FontWeight.w600,
                                  shadows: const [
                                    Shadow(
                                      color: Colors.black45,
                                      blurRadius: 8,
                                    ),
                                  ],
                                ),
                              ),
                          const SizedBox(height: 28),
                          Expanded(
                            child: Center(
                              child: ConstrainedBox(
                                constraints:
                                    const BoxConstraints(maxWidth: 460),
                                child: Container(
                                  width: double.infinity,
                                  padding:
                                      const EdgeInsets.fromLTRB(24, 28, 24, 28),
                                  decoration: BoxDecoration(
                                    color: sheetBg,
                                    borderRadius: const BorderRadius.vertical(
                                      top: Radius.circular(32),
                                    ),
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.black.withValues(
                                            alpha: dark ? 0.35 : 0.06),
                                        blurRadius: 24,
                                        offset: const Offset(0, -6),
                                      ),
                                    ],
                                  ),
                                  child: AutofillGroup(
                                    child: Form(
                                      key: _formKey,
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.stretch,
                                        children: [
                                          Text(
                                            _isSignUp
                                                ? 'Create An Account'
                                                : 'Sign in Your Account',
                                            textAlign: TextAlign.center,
                                            style: const TextStyle(
                                              fontSize: 21,
                                              fontWeight: FontWeight.w800,
                                            ),
                                          ),
                                          const SizedBox(height: 22),
                                          if (_isSignUp) ...[
                                            _AuthField(
                                              controller: _nameController,
                                              hint: 'Enter Your Full Name',
                                              icon: LucideIcons.user,
                                              autofillHints: const [
                                                AutofillHints.name
                                              ],
                                              validator: (v) =>
                                                  (v == null ||
                                                          v.trim().isEmpty)
                                                      ? 'Enter your name'
                                                      : null,
                                            ),
                                            const SizedBox(height: 14),
                                          ],
                                          _AuthField(
                                            controller: _emailController,
                                            hint: 'Enter Your Email',
                                            icon: LucideIcons.mail,
                                            keyboardType:
                                                TextInputType.emailAddress,
                                            autofillHints: const [
                                              AutofillHints.email
                                            ],
                                            validator: (v) {
                                              final text = v?.trim() ?? '';
                                              if (text.isEmpty ||
                                                  !text.contains('@')) {
                                                return 'Enter a valid email';
                                              }
                                              return null;
                                            },
                                          ),
                                          const SizedBox(height: 14),
                                          _AuthField(
                                            controller: _passwordController,
                                            hint: _isSignUp
                                                ? 'Password'
                                                : 'Enter Your Password',
                                            icon: LucideIcons.lock,
                                            obscureText: _obscurePassword,
                                            autofillHints: [
                                              _isSignUp
                                                  ? AutofillHints.newPassword
                                                  : AutofillHints.password
                                            ],
                                            suffixIcon: IconButton(
                                              icon: Icon(
                                                _obscurePassword
                                                    ? LucideIcons.eyeOff
                                                    : LucideIcons.eye,
                                                size: 18,
                                                color: muted,
                                              ),
                                              onPressed: () => setState(() =>
                                                  _obscurePassword =
                                                      !_obscurePassword),
                                            ),
                                            validator: (v) =>
                                                (v == null || v.length < 6)
                                                    ? 'Minimum 6 characters'
                                                    : null,
                                          ),
                                          if (_isSignUp) ...[
                                            const SizedBox(height: 14),
                                            _AuthField(
                                              controller:
                                                  _confirmPasswordController,
                                              hint: 'Confirm Password',
                                              icon: LucideIcons.lock,
                                              obscureText:
                                                  _obscureConfirmPassword,
                                              suffixIcon: IconButton(
                                                icon: Icon(
                                                  _obscureConfirmPassword
                                                      ? LucideIcons.eyeOff
                                                      : LucideIcons.eye,
                                                  size: 18,
                                                  color: muted,
                                                ),
                                                onPressed: () => setState(() =>
                                                    _obscureConfirmPassword =
                                                        !_obscureConfirmPassword),
                                              ),
                                              validator: (v) =>
                                                  v != _passwordController.text
                                                      ? 'Passwords do not match'
                                                      : null,
                                            ),
                                          ],
                                          const SizedBox(height: 12),
                                          if (!_isSignUp)
                                            Row(
                                              children: [
                                                _SmallCheckbox(
                                                  value: _rememberMe,
                                                  onChanged: (v) => setState(
                                                      () => _rememberMe = v),
                                                ),
                                                const SizedBox(width: 8),
                                                Text(
                                                  'Remember me',
                                                  style: TextStyle(
                                                    fontSize: 13,
                                                    color: muted,
                                                  ),
                                                ),
                                                const Spacer(),
                                                TextButton(
                                                  onPressed: () {
                                                    setState(() {
                                                      _infoMessage =
                                                          'Use Demo Mode below or contact your admin to reset password.';
                                                    });
                                                  },
                                                  style: TextButton.styleFrom(
                                                    padding: EdgeInsets.zero,
                                                    minimumSize:
                                                        const Size(0, 32),
                                                    tapTargetSize:
                                                        MaterialTapTargetSize
                                                            .shrinkWrap,
                                                  ),
                                                  child: Text(
                                                    'Forgot Password?',
                                                    style: TextStyle(
                                                      fontSize: 13,
                                                      fontWeight:
                                                          FontWeight.w700,
                                                      color: linkColor,
                                                    ),
                                                  ),
                                                ),
                                              ],
                                            )
                                          else
                                            Row(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.center,
                                              children: [
                                                _SmallCheckbox(
                                                  value: _agreeTerms,
                                                  onChanged: (v) => setState(
                                                      () => _agreeTerms = v),
                                                ),
                                                const SizedBox(width: 8),
                                                Expanded(
                                                  child: Text.rich(
                                                    TextSpan(
                                                      style: TextStyle(
                                                        fontSize: 12.5,
                                                        color: muted,
                                                      ),
                                                      children: [
                                                        const TextSpan(
                                                            text:
                                                                'I agree to the '),
                                                        TextSpan(
                                                          text:
                                                              'Terms & Conditions',
                                                          style: TextStyle(
                                                            color: linkColor,
                                                            fontWeight:
                                                                FontWeight.w700,
                                                          ),
                                                        ),
                                                        const TextSpan(
                                                            text: ' and '),
                                                        TextSpan(
                                                          text:
                                                              'Privacy Policy',
                                                          style: TextStyle(
                                                            color: linkColor,
                                                            fontWeight:
                                                                FontWeight.w700,
                                                          ),
                                                        ),
                                                      ],
                                                    ),
                                                  ),
                                                ),
                                              ],
                                            ),
                                          if (_errorMessage != null) ...[
                                            const SizedBox(height: 12),
                                            Container(
                                              padding: const EdgeInsets.all(11),
                                              decoration: BoxDecoration(
                                                color: Colors.red.shade50,
                                                borderRadius:
                                                    BorderRadius.circular(12),
                                                border: Border.all(
                                                    color: Colors.red.shade200),
                                              ),
                                              child: Text(
                                                _errorMessage!,
                                                style: TextStyle(
                                                  color: Colors.red.shade900,
                                                  fontSize: 12.5,
                                                ),
                                              ),
                                            ),
                                          ],
                                          if (_infoMessage != null) ...[
                                            const SizedBox(height: 12),
                                            Container(
                                              padding: const EdgeInsets.all(11),
                                              decoration: BoxDecoration(
                                                color: Colors.green.shade50,
                                                borderRadius:
                                                    BorderRadius.circular(12),
                                                border: Border.all(
                                                    color:
                                                        Colors.green.shade200),
                                              ),
                                              child: Text(
                                                _infoMessage!,
                                                style: TextStyle(
                                                  color: Colors.green.shade900,
                                                  fontSize: 12.5,
                                                ),
                                              ),
                                            ),
                                          ],
                                          const SizedBox(height: 18),
                                          FilledButton(
                                            onPressed:
                                                _submitting ? null : _submit,
                                            style: FilledButton.styleFrom(
                                              backgroundColor: AppTheme.lime,
                                              foregroundColor:
                                                  AppTheme.graphite,
                                              minimumSize:
                                                  const Size.fromHeight(50),
                                              shape: RoundedRectangleBorder(
                                                borderRadius:
                                                    BorderRadius.circular(14),
                                              ),
                                            ),
                                            child: _submitting
                                                ? const QuantumLoader(
                                                    size: 26,
                                                    color: AppTheme.graphite,
                                                  )
                                                : Text(
                                                    _isSignUp
                                                        ? 'Sign Up'
                                                        : 'Sign In',
                                                    style: const TextStyle(
                                                      fontWeight:
                                                          FontWeight.w800,
                                                      fontSize: 15.5,
                                                    ),
                                                  ),
                                          ),
                                          const SizedBox(height: 18),
                                          Row(
                                            children: [
                                              const Expanded(child: Divider()),
                                              Padding(
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                        horizontal: 12),
                                                child: Text(
                                                  'Or continue with',
                                                  style: TextStyle(
                                                    fontSize: 12.5,
                                                    color: muted,
                                                  ),
                                                ),
                                              ),
                                              const Expanded(child: Divider()),
                                            ],
                                          ),
                                          const SizedBox(height: 14),
                                          OutlinedButton.icon(
                                            onPressed: _submitting
                                                ? null
                                                : _continueDemo,
                                            style: OutlinedButton.styleFrom(
                                              minimumSize:
                                                  const Size.fromHeight(46),
                                              shape: RoundedRectangleBorder(
                                                borderRadius:
                                                    BorderRadius.circular(14),
                                              ),
                                            ),
                                            icon: const Icon(
                                              LucideIcons.sparkles,
                                              size: 17,
                                            ),
                                            label: const Text(
                                              'Continue in Demo Mode',
                                              style: TextStyle(
                                                fontWeight: FontWeight.w700,
                                              ),
                                            ),
                                          ),
                                          const SizedBox(height: 20),
                                          Row(
                                            mainAxisAlignment:
                                                MainAxisAlignment.center,
                                            children: [
                                              Text(
                                                _isSignUp
                                                    ? 'Already have an account? '
                                                    : "Don't have an account? ",
                                                style: TextStyle(
                                                  fontSize: 13.5,
                                                  color: muted,
                                                ),
                                              ),
                                              GestureDetector(
                                                onTap: () => setState(() {
                                                  _isSignUp = !_isSignUp;
                                                  _errorMessage = null;
                                                  _infoMessage = null;
                                                }),
                                                child: Text(
                                                  _isSignUp
                                                      ? 'Sign In'
                                                      : 'Sign Up',
                                                  style: TextStyle(
                                                    fontSize: 13.5,
                                                    fontWeight: FontWeight.w800,
                                                    color: linkColor,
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
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ],
        ),
          ),
        ],
      ),
    );
  }
}

class _AuthField extends StatelessWidget {
  const _AuthField({
    required this.controller,
    required this.hint,
    required this.icon,
    this.obscureText = false,
    this.keyboardType,
    this.autofillHints,
    this.suffixIcon,
    this.validator,
  });

  final TextEditingController controller;
  final String hint;
  final IconData icon;
  final bool obscureText;
  final TextInputType? keyboardType;
  final Iterable<String>? autofillHints;
  final Widget? suffixIcon;
  final String? Function(String?)? validator;

  @override
  Widget build(BuildContext context) {
    final dark = AppTheme.isDark(context);
    final muted = AppTheme.mutedText(context);

    return TextFormField(
      controller: controller,
      obscureText: obscureText,
      keyboardType: keyboardType,
      autofillHints: autofillHints,
      validator: validator,
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: TextStyle(color: muted, fontSize: 14),
        filled: true,
        fillColor: dark ? AppTheme.darkBackground : Colors.white,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 14, vertical: 15),
        prefixIcon: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(width: 14),
            Icon(icon, size: 18, color: muted),
            const SizedBox(width: 10),
            Container(
              width: 1,
              height: 18,
              color: muted.withValues(alpha: 0.35),
            ),
            const SizedBox(width: 10),
          ],
        ),
        suffixIcon: suffixIcon,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: muted.withValues(alpha: 0.22)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: muted.withValues(alpha: 0.22)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(
            color: dark ? AppTheme.lime : AppTheme.graphite,
            width: 1.8,
          ),
        ),
      ),
    );
  }
}

class _SmallCheckbox extends StatelessWidget {
  const _SmallCheckbox({
    required this.value,
    required this.onChanged,
  });

  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => onChanged(!value),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        width: 20,
        height: 20,
        decoration: BoxDecoration(
          color: value ? AppTheme.lime : Colors.transparent,
          shape: BoxShape.circle,
          border: Border.all(
            color: value ? AppTheme.graphite : AppTheme.mutedText(context),
            width: 1.5,
          ),
        ),
        child: value
            ? const Icon(LucideIcons.check, size: 13, color: AppTheme.graphite)
            : null,
      ),
    );
  }
}
