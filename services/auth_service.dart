import 'package:supabase_flutter/supabase_flutter.dart';

class AuthResult {
  final bool isParent;
  final String userIdentifier;
  final bool requiresEmailConfirmation;
  final String? message;

  const AuthResult({
    required this.isParent,
    required this.userIdentifier,
    this.requiresEmailConfirmation = false,
    this.message,
  });
}

abstract class AuthService {
  bool get isCloudAuthEnabled;
  String? get currentUserId;

  Future<AuthResult> authenticateParent({
    required String email,
    required String password,
    required bool isSignUp,
  });

  Future<AuthResult> authenticateStudent({
    required String identifier,
    required String pin,
  });

  AuthResult continueAsDemo({required bool isParent});

  Future<void> signOut();
}

class SupabaseAuthService implements AuthService {
  final SupabaseClient? _client;

  SupabaseAuthService({SupabaseClient? client}) : _client = client;

  SupabaseClient? get _resolvedClient {
    if (_client != null) return _client;
    try {
      return Supabase.instance.client;
    } catch (_) {
      return null;
    }
  }

  @override
  bool get isCloudAuthEnabled => _resolvedClient != null;

  @override
  String? get currentUserId => _resolvedClient?.auth.currentUser?.id;

  @override
  Future<AuthResult> authenticateParent({
    required String email,
    required String password,
    required bool isSignUp,
  }) async {
    final trimmedEmail = email.trim();
    final client = _resolvedClient;

    if (client == null) {
      return AuthResult(isParent: true, userIdentifier: trimmedEmail);
    }

    if (isSignUp) {
      final response = await client.auth.signUp(
        email: trimmedEmail,
        password: password,
      );
      if (response.session == null && response.user != null) {
        return AuthResult(
          isParent: true,
          userIdentifier: trimmedEmail,
          requiresEmailConfirmation: true,
          message: 'Check your email to confirm your account, then sign in.',
        );
      }
    } else {
      await client.auth.signInWithPassword(
        email: trimmedEmail,
        password: password,
      );
    }

    return AuthResult(isParent: true, userIdentifier: trimmedEmail);
  }

  @override
  Future<AuthResult> authenticateStudent({
    required String identifier,
    required String pin,
  }) async {
    // Student profile / PIN validation can be backed by a family code or RPC when ready.
    return AuthResult(isParent: false, userIdentifier: identifier.trim());
  }

  @override
  AuthResult continueAsDemo({required bool isParent}) {
    return AuthResult(
      isParent: isParent,
      userIdentifier: isParent ? 'Parent Demo' : 'Leo',
    );
  }

  @override
  Future<void> signOut() async {
    final client = _resolvedClient;
    if (client == null) return;
    try {
      await client.auth.signOut();
    } catch (_) {}
  }
}
