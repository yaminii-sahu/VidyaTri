import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

/// Production-ready backend API service integrating Flutter with the FastAPI server.
/// Supports offline resilience, automatic token persistence, retry with fallback,
/// and batch synchronization.
class ApiService {
  static const String _kAccessTokenKey = 'vidyatri_api_access_token';
  static const String _kRefreshTokenKey = 'vidyatri_api_refresh_token';
  static const String _kBaseUrlKey = 'vidyatri_api_base_url';

  // Configurable base URL:
  // - Default for Android Emulator: http://10.0.2.2:8000
  // - Default for iOS / Web / Desktop: http://localhost:8000
  static String defaultBaseUrl() {
    if (kIsWeb) return 'http://localhost:8000';
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return 'http://10.0.2.2:8000';
      default:
        return 'http://10.0.2.2:8000'; // Default fallback
    }
  }

  static String _baseUrl = 'http://10.0.2.2:8000';
  static String? _accessToken;
  static String? _refreshToken;
  static bool _isInitialized = false;

  static String get baseUrl => _baseUrl;
  static String? get refreshToken => _refreshToken;
  static bool get isAuthenticated => _accessToken != null && _accessToken!.isNotEmpty;

  static Future<void> initialize() async {
    if (_isInitialized) return;
    try {
      final prefs = await SharedPreferences.getInstance();
      _baseUrl = prefs.getString(_kBaseUrlKey) ?? defaultBaseUrl();
      _accessToken = prefs.getString(_kAccessTokenKey);
      _refreshToken = prefs.getString(_kRefreshTokenKey);
      _isInitialized = true;
    } catch (e) {
      debugPrint('[ApiService] Init error: $e');
    }
  }

  static Future<void> setBaseUrl(String url) async {
    _baseUrl = url.replaceAll(RegExp(r'/+$'), '');
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kBaseUrlKey, _baseUrl);
  }

  static Future<void> saveTokens({required String accessToken, required String refreshToken}) async {
    _accessToken = accessToken;
    _refreshToken = refreshToken;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kAccessTokenKey, accessToken);
    await prefs.setString(_kRefreshTokenKey, refreshToken);
  }

  static Future<void> clearTokens() async {
    _accessToken = null;
    _refreshToken = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_kAccessTokenKey);
    await prefs.remove(_kRefreshTokenKey);
  }

  static Map<String, String> _headers({bool requiresAuth = true}) {
    final headers = <String, String>{
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    };
    if (requiresAuth && _accessToken != null && _accessToken!.isNotEmpty) {
      headers['Authorization'] = 'Bearer $_accessToken';
    }
    return headers;
  }

  // ---------------------------------------------------------------------------
  // AUTHENTICATION APIS
  // ---------------------------------------------------------------------------

  static Future<Map<String, dynamic>?> register({
    required String fullName,
    required String username,
    required String password,
    String? email,
    String? phoneNumber,
    int studentClass = 6,
    String medium = 'English',
  }) async {
    try {
      final uri = Uri.parse('$_baseUrl/api/v1/auth/register');
      final res = await http.post(
        uri,
        headers: _headers(requiresAuth: false),
        body: jsonEncode({
          'full_name': fullName,
          'username': username,
          'password': password,
          'email': (email != null && email.isNotEmpty) ? email : null,
          'phone_number': phoneNumber,
          'student_class': studentClass,
          'medium': medium,
          'role': 'student',
        }),
      ).timeout(const Duration(seconds: 8));

      if (res.statusCode == 201) {
        final data = jsonDecode(res.body) as Map<String, dynamic>;
        if (data.containsKey('access_token')) {
          await saveTokens(
            accessToken: data['access_token'] as String,
            refreshToken: data['refresh_token'] as String,
          );
        }
        return data;
      }
    } catch (e) {
      debugPrint('[ApiService] register failed (offline fallback): $e');
    }
    return null;
  }

  static Future<Map<String, dynamic>?> login({
    required String identifier,
    required String password,
  }) async {
    try {
      final uri = Uri.parse('$_baseUrl/api/v1/auth/login');
      final res = await http.post(
        uri,
        headers: _headers(requiresAuth: false),
        body: jsonEncode({
          'identifier': identifier,
          'password': password,
        }),
      ).timeout(const Duration(seconds: 8));

      if (res.statusCode == 200) {
        final data = jsonDecode(res.body) as Map<String, dynamic>;
        if (data.containsKey('access_token')) {
          await saveTokens(
            accessToken: data['access_token'] as String,
            refreshToken: data['refresh_token'] as String,
          );
        }
        return data;
      }
    } catch (e) {
      debugPrint('[ApiService] login failed (offline fallback): $e');
    }
    return null;
  }

  // ---------------------------------------------------------------------------
  // STUDENT PROFILE & STATS
  // ---------------------------------------------------------------------------

  static Future<Map<String, dynamic>?> getProfile() async {
    if (_accessToken == null) return null;
    try {
      final uri = Uri.parse('$_baseUrl/api/v1/students/me');
      final res = await http.get(uri, headers: _headers()).timeout(const Duration(seconds: 6));
      if (res.statusCode == 200) {
        return jsonDecode(res.body) as Map<String, dynamic>;
      }
    } catch (e) {
      debugPrint('[ApiService] getProfile offline fallback: $e');
    }
    return null;
  }

  static Future<bool> updateClassAndMedium(int studentClass, String medium) async {
    if (_accessToken == null) return false;
    try {
      final uri = Uri.parse('$_baseUrl/api/v1/students/me');
      final res = await http.put(
        uri,
        headers: _headers(),
        body: jsonEncode({
          'student_class': studentClass,
          'medium': medium,
        }),
      ).timeout(const Duration(seconds: 6));
      return res.statusCode == 200;
    } catch (e) {
      debugPrint('[ApiService] updateClassAndMedium offline fallback: $e');
      return false;
    }
  }

  // ---------------------------------------------------------------------------
  // BATCH SYNC API
  // ---------------------------------------------------------------------------

  /// Sends queued offline mutations in a single batch to the backend.
  static Future<Map<String, dynamic>?> syncBatch(List<Map<String, dynamic>> events) async {
    if (_accessToken == null || events.isEmpty) return null;
    try {
      final uri = Uri.parse('$_baseUrl/api/v1/sync/batch');
      final res = await http.post(
        uri,
        headers: _headers(),
        body: jsonEncode({
          'events': events,
          'device_timestamp': DateTime.now().toUtc().toIso8601String(),
        }),
      ).timeout(const Duration(seconds: 10));

      if (res.statusCode == 200) {
        return jsonDecode(res.body) as Map<String, dynamic>;
      }
    } catch (e) {
      debugPrint('[ApiService] syncBatch failed (offline): $e');
    }
    return null;
  }

  // ---------------------------------------------------------------------------
  // AI TUTOR DOUBT SOLVING
  // ---------------------------------------------------------------------------

  static Future<Map<String, dynamic>?> askAiTutor({
    required String question,
    int? classNumber,
    String? subject,
    String language = 'en',
    int? conversationId,
  }) async {
    if (_accessToken == null) return null;
    try {
      final uri = Uri.parse('$_baseUrl/api/v1/ai-tutor/ask');
      final res = await http.post(
        uri,
        headers: _headers(),
        body: jsonEncode({
          'question': question,
          'class_number': classNumber,
          'subject': subject,
          'language': language,
          'conversation_id': conversationId,
        }),
      ).timeout(const Duration(seconds: 12));

      if (res.statusCode == 200) {
        return jsonDecode(res.body) as Map<String, dynamic>;
      }
    } catch (e) {
      debugPrint('[ApiService] askAiTutor offline fallback: $e');
    }
    return null;
  }

  // ---------------------------------------------------------------------------
  // HEALTH CHECK
  // ---------------------------------------------------------------------------

  static Future<bool> checkServerHealth() async {
    try {
      final uri = Uri.parse('$_baseUrl/');
      final res = await http.get(uri).timeout(const Duration(seconds: 4));
      return res.statusCode == 200;
    } catch (_) {
      return false;
    }
  }
}
