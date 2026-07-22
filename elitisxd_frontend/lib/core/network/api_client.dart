import 'dart:convert';
import 'dart:typed_data';
import 'package:http/http.dart' as http;
import 'package:encrypt/encrypt.dart' as enc;
import '../../config/api_config.dart';
import '../../utils/storage.dart';
import '../exceptions/app_exception.dart';

/// A robust HTTP client that automatically handles InfinityFree's security challenge
/// by parsing, decrypting, and storing the required `__test` cookie.
class ApiClient {
  final http.Client _client = http.Client();
  
  static const String _userAgent =
      'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/91.0.4472.124 Safari/537.36';

  // ─── HTTP Methods ──────────────────────────────────────────
  
  Future<dynamic> get(String path, {Map<String, String>? headers}) async {
    return _sendWithChallengeBypass(() => _rawGet(path, headers));
  }

  Future<dynamic> post(String path, {Map<String, String>? headers, Object? body}) async {
    return _sendWithChallengeBypass(() => _rawPost(path, headers, body));
  }

  Future<dynamic> put(String path, {Map<String, String>? headers, Object? body}) async {
    return _sendWithChallengeBypass(() => _rawPut(path, headers, body));
  }

  Future<dynamic> delete(String path, {Map<String, String>? headers, Object? body}) async {
    return _sendWithChallengeBypass(() => _rawDelete(path, headers, body));
  }

  Future<dynamic> multipartPost(
    String path, {
    required String fileField,
    required String filePath,
    Map<String, String>? fields,
  }) async {
    return _sendWithChallengeBypass(() => _rawMultipartPost(
          path,
          fileField: fileField,
          filePath: filePath,
          fields: fields,
        ));
  }

  // ─── Raw Network Requests ──────────────────────────────────

  Future<http.Response> _rawGet(String path, Map<String, String>? headers) async {
    final uri = _buildUri(path);
    final fullHeaders = await _buildHeaders(headers);

    print('GET REQUEST URL: $uri');

    return _client.get(uri, headers: fullHeaders);
  }

  Future<http.Response> _rawPost(
    String path,
    Map<String, String>? headers,
    Object? body,
  ) async {
    final uri = _buildUri(path);

    print('POST REQUEST URL: $uri');

    final fullHeaders = await _buildHeaders(
      headers,
      isJson: body != null,
    );

    final bodyStr = body != null ? jsonEncode(body) : null;

    final response = await _client.post(
      uri,
      headers: fullHeaders,
      body: bodyStr,
    );

    print("STATUS: ${response.statusCode}");
    print("BODY: ${response.body}");

    return response;
  }
  Future<http.Response> _rawPut(String path, Map<String, String>? headers, Object? body) async {
    final uri = _buildUri(path);
    final fullHeaders = await _buildHeaders(headers, isJson: body != null);
    final bodyStr = body != null ? jsonEncode(body) : null;
    return _client.put(uri, headers: fullHeaders, body: bodyStr);
  }

  Future<http.Response> _rawDelete(
    String path,
    Map<String, String>? headers,
    Object? body,
  ) async {
    final uri = _buildUri(path);

    print('DELETE REQUEST URL: $uri');

    final fullHeaders = await _buildHeaders(
      headers,
      isJson: body != null,
    );

    final bodyStr = body != null ? jsonEncode(body) : null;

    final response = await _client.delete(
      uri,
      headers: fullHeaders,
      body: bodyStr,
    );

    print('DELETE STATUS: ${response.statusCode}');
    print('DELETE BODY: ${response.body}');

    return response;
  }

  Future<http.Response> _rawMultipartPost(
    String path, {
    required String fileField,
    required String filePath,
    Map<String, String>? fields,
  }) async {
    final uri = _buildUri(path);
    print('MULTIPART POST REQUEST URL: $uri');

    final request = http.MultipartRequest('POST', uri);

    // Reuse headers
    request.headers['User-Agent'] = _userAgent;
    request.headers['Accept'] = 'application/json';

    // Inject bypass cookie if available
    final cookie = await AppStorage.getCookie();
    if (cookie != null && cookie.isNotEmpty) {
      request.headers['Cookie'] = '__test=$cookie';
    }

    // Inject JWT auth token if available
    final token = await AppStorage.getToken();
    if (token != null && token.isNotEmpty) {
      request.headers['Authorization'] = 'Bearer $token';
    }

    // Add optional text fields if provided
    if (fields != null) {
      request.fields.addAll(fields);
    }

    // Add the image file
    request.files.add(
      await http.MultipartFile.fromPath(
        fileField,
        filePath,
      ),
    );

    final streamedResponse = await _client.send(request);
    final response = await http.Response.fromStream(streamedResponse);

    print("MULTIPART STATUS: ${response.statusCode}");
    print("MULTIPART BODY: ${response.body}");

    return response;
  }
  // ─── Challenge Bypass Wrapper ──────────────────────────────

  Future<dynamic> _sendWithChallengeBypass(Future<http.Response> Function() requestFn) async {
    try {
      var response = await requestFn();
      
      // Check if it's the InfinityFree JS security challenge
      if (response.statusCode == 200 && _isChallengeResponse(response.body)) {
        print('ApiClient: JS challenge detected. Resolving challenge...');
        final success = await _resolveAndSaveChallengeCookie(response.body);
        if (success) {
          // Re-send the request with the new cookie
          print('ApiClient: Challenge resolved. Retrying request...');
          response = await requestFn();
        } else {
          throw NetworkException('Gagal memverifikasi proteksi browser backend.');
        }
      }

      return _processResponse(response);
    } catch (e) {
      if (e is AppException) rethrow;
      throw NetworkException(e.toString());
    }
  }

  // ─── Helpers ───────────────────────────────────────────────

  Uri _buildUri(String path) {
    final baseUrl = ApiConfig.phpBaseUrl;
    // Handle if path is already a full URL or absolute path
    if (path.startsWith('http://') || path.startsWith('https://')) {
      return Uri.parse(path);
    }
    
    // Ensure base URL and path connect properly
    final urlStr = baseUrl.endsWith('/') || path.startsWith('/')
        ? '$baseUrl$path'
        : '$baseUrl/$path';
    return Uri.parse(urlStr);
  }

  Future<Map<String, String>> _buildHeaders(Map<String, String>? customHeaders, {bool isJson = false}) async {
    final headers = <String, String>{};
    
    // Default User-Agent is mandatory to pass InfinityFree checks
    headers['User-Agent'] = _userAgent;
    
    if (isJson) {
      headers['Content-Type'] = 'application/json';
    }

    // Inject bypass cookie if available
    final cookie = await AppStorage.getCookie();
    if (cookie != null && cookie.isNotEmpty) {
      headers['Cookie'] = '__test=$cookie';
    }

    // Inject JWT auth token if available
    final token = await AppStorage.getToken();
    if (token != null && token.isNotEmpty) {
      headers['Authorization'] = 'Bearer $token';
    }

    // Add any customized headers
    if (customHeaders != null) {
      headers.addAll(customHeaders);
    }

    return headers;
  }

  bool _isChallengeResponse(String body) {
    return body.contains('toNumbers') && body.contains('slowAES') && body.contains('__test');
  }

  Future<bool> _resolveAndSaveChallengeCookie(String htmlBody) async {
    try {
      final regexA = RegExp(r'a\s*=\s*toNumbers\(\s*"([a-f0-9]+)"\s*\)');
      final regexB = RegExp(r'b\s*=\s*toNumbers\(\s*"([a-f0-9]+)"\s*\)');
      final regexC = RegExp(r'c\s*=\s*toNumbers\(\s*"([a-f0-9]+)"\s*\)');

      final matchA = regexA.firstMatch(htmlBody);
      final matchB = regexB.firstMatch(htmlBody);
      final matchC = regexC.firstMatch(htmlBody);

      if (matchA == null || matchB == null || matchC == null) {
        print('ApiClient: Could not parse challenge variables from HTML.');
        return false;
      }

      final hexA = matchA.group(1)!;
      final hexB = matchB.group(1)!;
      final hexC = matchC.group(1)!;

      // Perform AES decryption
      final aBytes = _hexToBytes(hexA);
      final bBytes = _hexToBytes(hexB);
      final cBytes = _hexToBytes(hexC);

      final key = enc.Key(aBytes);
      final iv = enc.IV(bBytes);
      final encrypter = enc.Encrypter(enc.AES(key, mode: enc.AESMode.cbc, padding: null));
      
      final decryptedBytes = encrypter.decryptBytes(enc.Encrypted(cBytes), iv: iv);
      final cookieVal = _bytesToHex(decryptedBytes);
      
      print('ApiClient: Challenge solved! Cookie value = $cookieVal');
      await AppStorage.saveCookie(cookieVal);
      return true;
    } catch (e) {
      print('ApiClient: Error solving challenge: $e');
      return false;
    }
  }

  dynamic _processResponse(http.Response response) {
    final int statusCode = response.statusCode;
    
    // Handle redirects or unauthorized redirects
    if (statusCode == 302 || statusCode == 301) {
      final location = response.headers['location'];
      if (location != null && location.contains('errors/403')) {
        throw AuthException('Akses ditolak (403). Silakan login kembali.');
      }
    }

    if (statusCode >= 200 && statusCode < 300) {
      if (response.body.isEmpty) return null;
      try {
        return jsonDecode(response.body);
      } catch (_) {
        return response.body; // Return raw body if not JSON
      }
    }

    // Error handling
    String message = 'Terjadi kesalahan sistem';
    try {
      final Map<String, dynamic> decoded = jsonDecode(response.body);
      if (decoded.containsKey('message')) {
        message = decoded['message'];
      }
    } catch (_) {}

    if (statusCode == 401) {
      throw AuthException(message);
    } else if (statusCode >= 500) {
      throw ServerException('$message ($statusCode)');
    } else {
      throw AppException(message, 'Request Error ($statusCode): ');
    }
  }

  Uint8List _hexToBytes(String hex) {
    final length = hex.length ~/ 2;
    final bytes = Uint8List(length);
    for (var i = 0; i < length; i++) {
      bytes[i] = int.parse(hex.substring(i * 2, i * 2 + 2), radix: 16);
    }
    return bytes;
  }

  String _bytesToHex(List<int> bytes) {
    return bytes.map((b) => b.toRadixString(16).padLeft(2, '0')).join('').toLowerCase();
  }
}
