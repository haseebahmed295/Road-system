import 'package:flutter/material.dart';

import 'theme.dart';
import '../core/widgets/quantum_loader.dart';
import '../features/auth/auth_screen.dart';
import '../features/auth/auth_service.dart';
import '../features/dashboard/dashboard_screen.dart';

class RdrpsApp extends StatefulWidget {
  const RdrpsApp({super.key, this.skipAuth = false});

  final bool skipAuth;

  @override
  State<RdrpsApp> createState() => _RdrpsAppState();
}

class _RdrpsAppState extends State<RdrpsApp> {
  AuthSession? _session;
  ThemeMode _themeMode = ThemeMode.light;
  late bool _showSplash;

  @override
  void initState() {
    super.initState();
    _showSplash = !widget.skipAuth;
    if (_showSplash) {
      Future<void>.delayed(const Duration(milliseconds: 1650), () {
        if (mounted) {
          setState(() => _showSplash = false);
        }
      });
    }
  }

  void _toggleTheme() {
    setState(() {
      _themeMode =
          _themeMode == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark;
    });
  }

  @override
  Widget build(BuildContext context) {
    final isAuthenticated = widget.skipAuth || _session != null;
    return MaterialApp(
      title: 'RaastaCare',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: _themeMode,
      home: AnimatedSwitcher(
        duration: const Duration(milliseconds: 360),
        child: _showSplash
            ? const _SplashScreen(key: ValueKey('splash'))
            : isAuthenticated
                ? DashboardScreen(
                    key: const ValueKey('dashboard'),
                    session: _session,
                    themeMode: _themeMode,
                    onToggleTheme: _toggleTheme,
                    onSignOut: () {
                      AuthService.signOut();
                      setState(() => _session = null);
                    },
                  )
                : AuthScreen(
                    key: const ValueKey('auth'),
                    themeMode: _themeMode,
                    onToggleTheme: _toggleTheme,
                    onAuthenticated: (session) =>
                        setState(() => _session = session),
                  ),
      ),
    );
  }
}

class _SplashScreen extends StatelessWidget {
  const _SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final dark = AppTheme.isDark(context);
    final bg = dark ? AppTheme.darkBackground : AppTheme.stone;
    final loaderColor = dark ? AppTheme.lime : Colors.black;

    return Scaffold(
      backgroundColor: bg,
      body: Stack(
        fit: StackFit.expand,
        children: [
          Positioned(
            top: -70,
            left: -60,
            child: Container(
              width: 220,
              height: 220,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: const Color(0xFF144A35)
                    .withValues(alpha: dark ? 0.22 : 0.08),
              ),
            ),
          ),
          Positioned(
            bottom: -90,
            right: -60,
            child: Container(
              width: 260,
              height: 260,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppTheme.lime.withValues(alpha: dark ? 0.14 : 0.26),
              ),
            ),
          ),
          Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: Image.asset(
                        'assets/branding/rdrps_logo.png',
                        width: 40,
                        height: 40,
                        fit: BoxFit.cover,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Text.rich(
                      TextSpan(
                        style: const TextStyle(
                          fontSize: 30,
                          fontWeight: FontWeight.w900,
                          letterSpacing: -0.6,
                        ),
                        children: [
                          TextSpan(
                            text: 'Raasta',
                            style: TextStyle(
                              color: dark ? AppTheme.lime : AppTheme.graphite,
                            ),
                          ),
                          TextSpan(
                            text: 'Care',
                            style: TextStyle(
                              color: dark
                                  ? AppTheme.stone
                                  : const Color(0xFF36724A),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 28),
                QuantumLoader(
                  size: 45,
                  speed: const Duration(milliseconds: 1750),
                  color: loaderColor,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
