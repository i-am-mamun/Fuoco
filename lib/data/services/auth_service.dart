import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/user_model.dart';
import '../local_storage/local_storage.dart';
import '../network/api_endpoints.dart';
import '../network/api_exception.dart';
import '../network/network_service.dart';

/// Handles all authentication-related HTTP calls.
///
/// Inject via [authServiceProvider]:
/// ```dart
/// final authService = ref.read(authServiceProvider);
/// final user = await authService.loginWithEmail('a@b.com', 'pass');
/// ```
class AuthService {
  const AuthService(this._dio);

  final Dio _dio;

  // ──────────────────────────────────────────────
  // Login
  // ──────────────────────────────────────────────

  /// Authenticates with email + password.
  ///
  /// Persists the returned JWT via [LocalStorage.saveToken] so subsequent
  /// requests are automatically authorized.
  ///
  /// Throws a typed [ApiException] on failure.
  Future<UserModel> loginWithEmail({
    required String email,
    required String password,
  }) async {
    try {
      final response = await _dio.post(
        ApiEndpoints.login,
        data: {'email': email, 'password': password},
      );

      final data = response.data as Map<String, dynamic>;
      final token = data['accessToken'] as String? ??
          data['access_token'] as String? ??
          data['token'] as String?;

      if (token == null || token.isEmpty) {
        throw const UnauthorizedException(
            'Login succeeded but no token was returned.');
      }

      await LocalStorage.saveToken(token);
      return UserModel.fromJson(
          data['user'] as Map<String, dynamic>? ?? data);
    } on DioException catch (e) {
      throw (e.error is ApiException)
          ? e.error as ApiException
          : ApiExceptionMapper.fromDioException(e);
    } on ApiException {
      rethrow;
    } catch (e) {
      throw UnknownApiException('Login failed: $e');
    }
  }

  // ──────────────────────────────────────────────
  // Registration
  // ──────────────────────────────────────────────

  /// Creates a new account.
  ///
  /// On success, persists the token and returns the created [UserModel].
  Future<UserModel> registerWithEmail({
    required String name,
    required String email,
    required String password,
    required String phoneNumber,
  }) async {
    try {
      final response = await _dio.post(
        ApiEndpoints.register,
        data: {
          'name': name,
          'email': email,
          'password': password,
          'phoneNumber': phoneNumber,
        },
      );

      final data = response.data as Map<String, dynamic>;
      final token = data['accessToken'] as String? ??
          data['access_token'] as String? ??
          data['token'] as String?;

      if (token != null && token.isNotEmpty) {
        await LocalStorage.saveToken(token);
      }

      return UserModel.fromJson(
          data['user'] as Map<String, dynamic>? ?? data);
    } on DioException catch (e) {
      throw (e.error is ApiException)
          ? e.error as ApiException
          : ApiExceptionMapper.fromDioException(e);
    } on ApiException {
      rethrow;
    } catch (e) {
      throw UnknownApiException('Registration failed: $e');
    }
  }

  // ──────────────────────────────────────────────
  // Profile
  // ──────────────────────────────────────────────

  /// Fetches the currently authenticated user's profile.
  ///
  /// Returns `null` if no token is stored (user not logged in).
  Future<UserModel?> getCurrentUser() async {
    final token = await LocalStorage.getToken();
    if (token == null || token.isEmpty) return null;

    try {
      final response = await _dio.get(ApiEndpoints.profile);
      final data = response.data as Map<String, dynamic>;
      return UserModel.fromJson(
          data['user'] as Map<String, dynamic>? ?? data);
    } on DioException catch (e) {
      throw (e.error is ApiException)
          ? e.error as ApiException
          : ApiExceptionMapper.fromDioException(e);
    } on ApiException {
      rethrow;
    } catch (e) {
      throw UnknownApiException('Failed to fetch profile: $e');
    }
  }

  /// Updates the user's profile fields.
  Future<UserModel> updateProfile({
    String? name,
    String? phoneNumber,
    String? photoUrl,
  }) async {
    try {
      final response = await _dio.patch(
        ApiEndpoints.profile,
        data: {
          if (name != null) 'name': name,
          if (phoneNumber != null) 'phoneNumber': phoneNumber,
          if (photoUrl != null) 'photoUrl': photoUrl,
        },
      );
      final data = response.data as Map<String, dynamic>;
      return UserModel.fromJson(
          data['user'] as Map<String, dynamic>? ?? data);
    } on DioException catch (e) {
      throw (e.error is ApiException)
          ? e.error as ApiException
          : ApiExceptionMapper.fromDioException(e);
    } on ApiException {
      rethrow;
    } catch (e) {
      throw UnknownApiException('Failed to update profile: $e');
    }
  }

  // ──────────────────────────────────────────────
  // Google Sign-In (backend token verification)
  // ──────────────────────────────────────────────

  /// Verifies a Google ID token with your backend and returns the user.
  ///
  /// ### Typical Flow
  /// 1. Use `google_sign_in` package on the client to obtain an ID token.
  /// 2. Pass that token here — the backend verifies it with Google and
  ///    creates or retrieves the user account.
  ///
  /// ```dart
  /// final googleUser = await GoogleSignIn().signIn();
  /// final auth = await googleUser!.authentication;
  /// final user = await authService.signInWithGoogle(auth.idToken!);
  /// ```
  Future<UserModel> signInWithGoogle(String googleIdToken) async {
    try {
      final response = await _dio.post(
        '/auth/google',
        data: {'idToken': googleIdToken},
      );

      final data = response.data as Map<String, dynamic>;
      final token = data['accessToken'] as String? ??
          data['access_token'] as String? ??
          data['token'] as String?;

      if (token != null && token.isNotEmpty) {
        await LocalStorage.saveToken(token);
      }

      return UserModel.fromJson(
          data['user'] as Map<String, dynamic>? ?? data);
    } on DioException catch (e) {
      throw (e.error is ApiException)
          ? e.error as ApiException
          : ApiExceptionMapper.fromDioException(e);
    } on ApiException {
      rethrow;
    } catch (e) {
      throw UnknownApiException('Google sign-in failed: $e');
    }
  }

  // ──────────────────────────────────────────────
  // Logout
  // ──────────────────────────────────────────────

  /// Clears the local token. Optionally calls a server-side logout endpoint.
  Future<void> signOut() async {
    try {
      // Fire-and-forget — we log out locally even if the server call fails.
      await _dio.post('/auth/logout').catchError((_) {});
    } finally {
      await LocalStorage.clearToken();
    }
  }
}

// ──────────────────────────────────────────────────────────────────────────────
// Riverpod provider
// ──────────────────────────────────────────────────────────────────────────────

/// Provides [AuthService] with the shared [NetworkService] injected.
final authServiceProvider = Provider<AuthService>((ref) {
  return AuthService(NetworkService.instance.dio);
});
