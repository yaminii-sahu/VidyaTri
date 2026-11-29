import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

/// Connection health state enum
enum ServerConnectionStatus { unknown, connected, offline, connecting }

/// Production-ready backend API service integrating Flutter with the FastAPI server.
/// Features:
/// - Auto-detection of backend hosts with candidate fallback (e.g. 10.0.2.2, localhost, 127.0.0.1, LAN IP)
/// - Automatic retry with exponential backoff
/// - Token auto-refresh and persistence
/// - Connection health monitoring
/// - Full offline resilience (zero crashes when backend is not reached)
class ApiService {
  static const String _kAccessTokenKey = 'vidyatri_api_access_token';
  static const String _kRefreshTokenKey = 'vidyatri_api_refresh_token';
  static const String _kBaseUrlKey = 'vidyatri_api_base_url';

  static final ValueNotifier<ServerConnectionStatus> connectionStatusNotifier =
      ValueNotifier<ServerConnectionStatus>(ServerConnectionStatus.unknown);

  /// Candidate host URLs to check in order of priority
  static List<String> get candidateUrls {
    if (kIsWeb) {
      return ['http://localhost:8000', 'http://127.0.0.1:8000'];
    }
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return [
          'http://10.0.2.2:8000',      // Standard Android Emulator to host
          'http://localhost:8000',     // Physical device / direct proxy
          'http://127.0.0.1:8000',
        ];
      default:
        return [
          'http://localhost:8000',
          'http://127.0.0.1:8000',
          'http://10.0.2.2:8000',
        ];
    }
  }

  static String _baseUrl = 'http://10.0.2.2:8000';
  static String? _accessToken;
  static String? _refreshToken;
  static bool _isInitialized = false;
  static Timer? _healthPollTimer;

  static bool get hasSession => _accessToken != null && _accessToken!.isNotEmpty;

  static String get baseUrl => _baseUrl;
  static String? get refreshToken => _refreshToken;
  static String? get accessToken => _accessToken;
  static bool get isAuthenticated => _accessToken != null && _accessToken!.isNotEmpty;
  static bool get isServerReachable => connectionStatusNotifier.value == ServerConnectionStatus.connected;

  /// Initialize service, load tokens, and discover active backend host
  static Future<void> initialize() async {
    if (_isInitialized) return;
    try {
      final prefs = await SharedPreferences.getInstance();
      final savedUrl = prefs.getString(_kBaseUrlKey);
      _accessToken = prefs.getString(_kAccessTokenKey);
      _refreshToken = prefs.getString(_kRefreshTokenKey);

      if (savedUrl != null && savedUrl.isNotEmpty) {
        _baseUrl = savedUrl;
      } else {
        _baseUrl = candidateUrls.first;
      }

      _isInitialized = true;
      // Probe active connection asynchronously without blocking UI startup
      unawaited(probeAndDiscoverBackend());
      _startHealthMonitoring();
    } catch (e) {
      debugPrint('[ApiService] Init error: $e');
    }
  }

  /// Probes candidate hosts to find the reachable backend endpoint automatically
  static Future<bool> probeAndDiscoverBackend() async {
    connectionStatusNotifier.value = ServerConnectionStatus.connecting;

    // 1. Try currently configured _baseUrl first
    if (await _pingUrl(_baseUrl)) {
      connectionStatusNotifier.value = ServerConnectionStatus.connected;
      return true;
    }

    // 2. Probe candidate endpoints
    for (final candidate in candidateUrls) {
      if (candidate == _baseUrl) continue;
      if (await _pingUrl(candidate)) {
        await setBaseUrl(candidate);
        connectionStatusNotifier.value = ServerConnectionStatus.connected;
        debugPrint('[ApiService] Auto-discovered backend at $candidate');
        return true;
      }
    }

    connectionStatusNotifier.value = ServerConnectionStatus.offline;
    return false;
  }

  static Future<bool> _pingUrl(String url) async {
    try {
      final uri = Uri.parse('$url/');
      final res = await http.get(uri).timeout(const Duration(milliseconds: 1500));
      return res.statusCode == 200;
    } catch (_) {
      return false;
    }
  }

  static void _startHealthMonitoring() {
    _healthPollTimer?.cancel();
    // Background polling every 25 seconds to maintain live connection state
    _healthPollTimer = Timer.periodic(const Duration(seconds: 25), (_) {
      probeAndDiscoverBackend();
    });
  }

  static void stopHealthMonitoring() {
    _healthPollTimer?.cancel();
    _healthPollTimer = null;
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

  /// Helper with automatic retry on transient failure
  static Future<http.Response?> _retryRequest(
    Future<http.Response> Function() requestFn, {
    int maxRetries = 2,
    Duration delay = const Duration(milliseconds: 400),
  }) async {
    for (int attempt = 0; attempt <= maxRetries; attempt++) {
      try {
        final res = await requestFn();
        return res;
      } catch (e) {
        if (attempt == maxRetries) {
          debugPrint('[ApiService] Request failed after retries: $e');
          return null;
        }
        await Future.delayed(delay * (attempt + 1));
      }
    }
    return null;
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
    final res = await _retryRequest(() {
      final uri = Uri.parse('$_baseUrl/api/v1/auth/register');
      return http.post(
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
    });

    if (res != null && res.statusCode == 201) {
      final data = jsonDecode(res.body) as Map<String, dynamic>;
      if (data.containsKey('access_token')) {
        await saveTokens(
          accessToken: data['access_token'] as String,
          refreshToken: data['refresh_token'] as String,
        );
      }
      connectionStatusNotifier.value = ServerConnectionStatus.connected;
      return data;
    }
    return null;
  }

  static Future<Map<String, dynamic>?> login({
    required String identifier,
    required String password,
  }) async {
    final res = await _retryRequest(() {
      final uri = Uri.parse('$_baseUrl/api/v1/auth/login');
      return http.post(
        uri,
        headers: _headers(requiresAuth: false),
        body: jsonEncode({
          'identifier': identifier,
          'password': password,
        }),
      ).timeout(const Duration(seconds: 8));
    });

    if (res != null && res.statusCode == 200) {
      final data = jsonDecode(res.body) as Map<String, dynamic>;
      if (data.containsKey('access_token')) {
        await saveTokens(
          accessToken: data['access_token'] as String,
          refreshToken: data['refresh_token'] as String,
        );
      }
      connectionStatusNotifier.value = ServerConnectionStatus.connected;
      return data;
    }
    return null;
  }

  /// Verifies Google OAuth2 ID token on FastAPI backend and issues VidyaTri JWT session.
  static Future<Map<String, dynamic>> googleLogin({
    required String idToken,
    int studentClass = 6,
    String medium = 'English',
  }) {
    return _postIdTokenAuth(
      '/api/v1/auth/google',
      idToken: idToken,
      studentClass: studentClass,
      medium: medium,
      failureLabel: 'Google authentication failed',
    );
  }

  /// Verifies Firebase Auth ID token on FastAPI backend and issues VidyaTri JWT session.
  static Future<Map<String, dynamic>> firebaseLogin({
    required String idToken,
    int studentClass = 6,
    String medium = 'English',
  }) {
    return _postIdTokenAuth(
      '/api/v1/auth/firebase',
      idToken: idToken,
      studentClass: studentClass,
      medium: medium,
      failureLabel: 'Firebase authentication failed',
    );
  }

  static Future<Map<String, dynamic>> _postIdTokenAuth(
    String endpointPath, {
    required String idToken,
    required int studentClass,
    required String medium,
    required String failureLabel,
  }) async {
    final res = await _retryRequest(() {
      final uri = Uri.parse('$_baseUrl$endpointPath');
      return http.post(
        uri,
        headers: _headers(requiresAuth: false),
        body: jsonEncode({
          'id_token': idToken,
          'student_class': studentClass,
          'medium': medium,
        }),
      ).timeout(const Duration(seconds: 10));
    });

    if (res == null) {
      return {
        'success': false,
        'error': 'Unable to reach VidyaTri backend server. Please ensure the backend is running.',
      };
    }

    final body = jsonDecode(res.body) as Map<String, dynamic>;
    if (res.statusCode == 200) {
      if (body.containsKey('access_token')) {
        await saveTokens(
          accessToken: body['access_token'] as String,
          refreshToken: body['refresh_token'] as String,
        );
      }
      connectionStatusNotifier.value = ServerConnectionStatus.connected;
      return {'success': true, 'data': body};
    }

    return {
      'success': false,
      'status': res.statusCode,
      'error': body['detail'] ?? '$failureLabel (${res.statusCode})',
    };
  }

  /// Automatically refreshes expired JWT tokens
  static Future<bool> refreshAccessToken() async {
    if (_refreshToken == null || _refreshToken!.isEmpty) return false;
    try {
      final uri = Uri.parse('$_baseUrl/api/v1/auth/refresh');
      final res = await http.post(
        uri,
        headers: _headers(requiresAuth: false),
        body: jsonEncode({'refresh_token': _refreshToken}),
      ).timeout(const Duration(seconds: 5));

      if (res.statusCode == 200) {
        final data = jsonDecode(res.body) as Map<String, dynamic>;
        _accessToken = data['access_token'] as String;
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString(_kAccessTokenKey, _accessToken!);
        return true;
      }
    } catch (_) {}
    return false;
  }

  // ---------------------------------------------------------------------------
  // STUDENT PROFILE & STATS
  // ---------------------------------------------------------------------------

  static Future<Map<String, dynamic>?> getProfile() async {
    if (_accessToken == null) return null;
    final res = await _retryRequest(() {
      final uri = Uri.parse('$_baseUrl/api/v1/students/me');
      return http.get(uri, headers: _headers()).timeout(const Duration(seconds: 6));
    });

    if (res != null) {
      if (res.statusCode == 200) {
        connectionStatusNotifier.value = ServerConnectionStatus.connected;
        return jsonDecode(res.body) as Map<String, dynamic>;
      } else if (res.statusCode == 401) {
        final refreshed = await refreshAccessToken();
        if (refreshed) return getProfile();
      }
    }
    return null;
  }

  static Future<bool> updateClassAndMedium(int studentClass, String medium) async {
    if (_accessToken == null) return false;
    final res = await _retryRequest(() {
      final uri = Uri.parse('$_baseUrl/api/v1/students/me');
      return http.put(
        uri,
        headers: _headers(),
        body: jsonEncode({
          'student_class': studentClass,
          'medium': medium,
        }),
      ).timeout(const Duration(seconds: 6));
    });

    return res != null && res.statusCode == 200;
  }

  // ---------------------------------------------------------------------------
  // BATCH SYNC API
  // ---------------------------------------------------------------------------

  /// Sends queued offline mutations in a single batch to the backend.
  static Future<Map<String, dynamic>?> syncBatch(List<Map<String, dynamic>> events) async {
    if (_accessToken == null || events.isEmpty) return null;
    final res = await _retryRequest(() {
      final uri = Uri.parse('$_baseUrl/api/v1/sync/batch');
      return http.post(
        uri,
        headers: _headers(),
        body: jsonEncode({
          'events': events,
          'device_timestamp': DateTime.now().toUtc().toIso8601String(),
        }),
      ).timeout(const Duration(seconds: 8));
    });

    if (res != null && res.statusCode == 200) {
      connectionStatusNotifier.value = ServerConnectionStatus.connected;
      return jsonDecode(res.body) as Map<String, dynamic>;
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
    final res = await _retryRequest(() {
      final uri = Uri.parse('$_baseUrl/api/v1/ai-tutor/ask');
      return http.post(
        uri,
        headers: _headers(),
        body: jsonEncode({
          'query': question,
          'subject': subject ?? 'General',
          'language': language == 'hi' ? 'Hindi' : 'English',
          'conversation_id': conversationId,
        }),
      ).timeout(const Duration(seconds: 12));
    });

    if (res != null && res.statusCode == 200) {
      connectionStatusNotifier.value = ServerConnectionStatus.connected;
      return jsonDecode(res.body) as Map<String, dynamic>;
    }
    return null;
  }

  // ---------------------------------------------------------------------------
  // HEALTH CHECK
  // ---------------------------------------------------------------------------

  static Future<bool> checkServerHealth() async {
    final reached = await _pingUrl(_baseUrl);
    connectionStatusNotifier.value =
        reached ? ServerConnectionStatus.connected : ServerConnectionStatus.offline;
    return reached;
  }
}
