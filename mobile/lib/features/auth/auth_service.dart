import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../core/network/rdrps_live_service.dart';

class AuthSession {
  const AuthSession({
    required this.userId,
    required this.email,
    required this.fullName,
    required this.role,
    required this.accessToken,
    this.teamName,
    this.isDemo = false,
  });

  final String userId;
  final String email;
  final String fullName;
  final String role;
  final String accessToken;
  final String? teamName;
  final bool isDemo;
}

class AuthResult {
  const AuthResult({this.session, this.error, this.infoMessage});

  final AuthSession? session;
  final String? error;
  final String? infoMessage;

  bool get isSuccess => session != null && error == null;
}

class AuthService {
  static AuthSession? currentSession;

  static const _localAccounts = <String,
      ({
        String password,
        String fullName,
        String role,
        String userId,
        String? teamName,
      })>{
    'citizen@raastacare.pk': (
      password: 'citizen123',
      fullName: 'Haseeb Ahmad',
      role: 'citizen',
      userId: 'local-citizen-1',
      teamName: null,
    ),
    'admin@raastacare.pk': (
      password: 'admin123',
      fullName: 'Ayesha Khan',
      role: 'admin',
      userId: 'local-admin-1',
      teamName: null,
    ),
    'supervisor@raastacare.pk': (
      password: 'super123',
      fullName: 'Bilal Tariq',
      role: 'supervisor',
      userId: 'local-supervisor-1',
      teamName: null,
    ),
    'crew@raastacare.pk': (
      password: 'crew123',
      fullName: 'Usman Ali',
      role: 'crew',
      userId: 'local-crew-alpha',
      teamName: 'Alpha Road Crew',
    ),
    'alpha@raastacare.pk': (
      password: 'alpha123',
      fullName: 'Usman Ali',
      role: 'crew',
      userId: 'local-crew-alpha',
      teamName: 'Alpha Road Crew',
    ),
    'beta@raastacare.pk': (
      password: 'beta123',
      fullName: 'Tariq Mehmood',
      role: 'crew',
      userId: 'local-crew-beta',
      teamName: 'Beta Asphalt Team',
    ),
    'gamma@raastacare.pk': (
      password: 'gamma123',
      fullName: 'Kamran Shah',
      role: 'crew',
      userId: 'local-crew-gamma',
      teamName: 'Gamma Maintenance',
    ),
    'planner@raastacare.pk': (
      password: 'planner123',
      fullName: 'Sana Malik',
      role: 'planner',
      userId: 'local-planner-1',
      teamName: null,
    ),
  };

  static Future<AuthResult> signIn({
    required String email,
    required String password,
  }) async {
    final normalizedEmail = email.trim().toLowerCase();
    final local = _localAccounts[normalizedEmail];
    if (local != null) {
      if (password != local.password) {
        return const AuthResult(error: 'Invalid email or password.');
      }
      final session = AuthSession(
        userId: local.userId,
        email: normalizedEmail,
        fullName: local.fullName,
        role: local.role,
        accessToken: 'local-session',
        teamName: local.teamName,
        isDemo: false,
      );
      currentSession = session;
      return AuthResult(session: session);
    }

    if (!RdrpsLiveService.hasSupabaseConfig) {
      return const AuthResult(error: 'Invalid email or password.');
    }

    try {
      final res = await http
          .post(
            Uri.parse(
              '${RdrpsLiveService.supabaseUrl}/auth/v1/token?grant_type=password',
            ),
            headers: {
              'apikey': RdrpsLiveService.supabaseAnonKey,
              'Content-Type': 'application/json',
            },
            body: jsonEncode({
              'email': email.trim(),
              'password': password,
            }),
          )
          .timeout(const Duration(seconds: 10));

      final body = jsonDecode(res.body) as Map<String, dynamic>;
      if (res.statusCode != 200) {
        final msg = (body['error_description'] ??
                body['msg'] ??
                body['message'] ??
                'Invalid email or password')
            .toString();
        return AuthResult(error: msg);
      }

      final accessToken = body['access_token'] as String? ?? '';
      final user = (body['user'] as Map<String, dynamic>?) ?? const {};
      final userId = user['id'] as String? ?? '';
      final userEmail = user['email'] as String? ?? email.trim();
      final userMeta =
          (user['user_metadata'] as Map<String, dynamic>?) ?? const {};

      final profile = await _fetchProfile(userId, accessToken);
      final session = AuthSession(
        userId: userId,
        email: userEmail,
        fullName: profile?['full_name'] as String? ??
            userMeta['full_name'] as String? ??
            userEmail,
        role: profile?['role'] as String? ?? 'citizen',
        accessToken: accessToken,
      );

      currentSession = session;
      return AuthResult(session: session);
    } catch (_) {
      return const AuthResult(
        error: 'Could not reach authentication server. Check your connection.',
      );
    }
  }

  static Future<AuthResult> signUp({
    required String fullName,
    required String email,
    required String password,
  }) async {
    if (!RdrpsLiveService.hasSupabaseConfig) {
      final session = AuthSession(
        userId: 'local-citizen-${DateTime.now().millisecondsSinceEpoch}',
        email: email.trim().toLowerCase(),
        fullName: fullName.trim().isEmpty ? 'Citizen User' : fullName.trim(),
        role: 'citizen',
        accessToken: 'local-session',
        isDemo: false,
      );
      currentSession = session;
      return AuthResult(session: session);
    }

    try {
      final res = await http
          .post(
            Uri.parse('${RdrpsLiveService.supabaseUrl}/auth/v1/signup'),
            headers: {
              'apikey': RdrpsLiveService.supabaseAnonKey,
              'Content-Type': 'application/json',
            },
            body: jsonEncode({
              'email': email.trim(),
              'password': password,
              'data': {
                'full_name': fullName.trim(),
              },
            }),
          )
          .timeout(const Duration(seconds: 10));

      final body = jsonDecode(res.body) as Map<String, dynamic>;
      if (res.statusCode != 200 && res.statusCode != 201) {
        final msg = (body['msg'] ??
                body['error_description'] ??
                body['message'] ??
                'Could not create account')
            .toString();
        return AuthResult(error: msg);
      }

      final accessToken = body['access_token'] as String?;
      final user = (body['user'] as Map<String, dynamic>?) ?? body;
      final userId = user['id'] as String? ?? '';

      if (accessToken == null || accessToken.isEmpty) {
        return const AuthResult(
          infoMessage:
              'Account created! Please check your email to confirm your address, then log in.',
        );
      }

      final session = AuthSession(
        userId: userId,
        email: email.trim(),
        fullName: fullName.trim(),
        role: 'citizen',
        accessToken: accessToken,
      );
      currentSession = session;
      return AuthResult(session: session);
    } catch (_) {
      return AuthResult(
        session: _buildLocalDemoSession(email: email, fullName: fullName),
      );
    }
  }

  static AuthSession _buildLocalDemoSession({
    required String email,
    String? fullName,
  }) {
    final trimmedEmail = email.trim();
    final derivedName = (fullName != null && fullName.trim().isNotEmpty)
        ? fullName.trim()
        : trimmedEmail
            .split('@')
            .first
            .replaceAll(RegExp(r'[._-]+'), ' ')
            .trim();
    final displayName = derivedName.isEmpty
        ? 'Citizen User'
        : derivedName
            .split(' ')
            .where((p) => p.isNotEmpty)
            .map((p) => p[0].toUpperCase() + p.substring(1))
            .join(' ');
    final session = AuthSession(
      userId: 'demo-user',
      email: trimmedEmail.isEmpty ? 'demo@raastacare.local' : trimmedEmail,
      fullName: displayName,
      role: 'citizen',
      accessToken: '',
      isDemo: true,
    );
    currentSession = session;
    return session;
  }

  static AuthSession enterDemoMode() {
    const session = AuthSession(
      userId: 'demo-user',
      email: 'demo@raastacare.local',
      fullName: 'Demo User',
      role: 'citizen',
      accessToken: '',
      isDemo: true,
    );
    currentSession = session;
    return session;
  }

  static void signOut() {
    currentSession = null;
  }

  static Future<Map<String, dynamic>?> _fetchProfile(
    String userId,
    String accessToken,
  ) async {
    if (userId.isEmpty || accessToken.isEmpty) return null;
    try {
      final res = await http
          .get(
            Uri.parse(
              '${RdrpsLiveService.supabaseUrl}/rest/v1/profiles?id=eq.$userId&select=full_name,role&limit=1',
            ),
            headers: {
              'apikey': RdrpsLiveService.supabaseAnonKey,
              'Authorization': 'Bearer $accessToken',
            },
          )
          .timeout(const Duration(seconds: 5));

      if (res.statusCode == 200) {
        final list = jsonDecode(res.body) as List;
        if (list.isNotEmpty && list.first is Map<String, dynamic>) {
          return list.first as Map<String, dynamic>;
        }
      }
    } catch (_) {
      // Fall back to default citizen metadata
    }
    return null;
  }
}
