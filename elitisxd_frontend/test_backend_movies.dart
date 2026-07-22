import 'dart:convert';
import 'dart:typed_data';
import 'package:http/http.dart' as http;
import 'package:encrypt/encrypt.dart' as enc;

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

Future<void> main() async {
  const userAgent = 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/91.0.4472.124 Safari/537.36';
  
  print('Step 1: Handshake with trending endpoint to get challenge');
  final initialRes = await http.get(
    Uri.parse('https://elitisxd.ct.ws/api/movie/trending'),
    headers: {'User-Agent': userAgent},
  );
  
  final htmlBody = initialRes.body;
  if (!htmlBody.contains('toNumbers')) {
    print('No challenge detected! Body: $htmlBody');
    return;
  }
  
  print('Challenge detected. Parsing variables...');
  final regexA = RegExp(r'a\s*=\s*toNumbers\(\s*"([a-f0-9]+)"\s*\)');
  final regexB = RegExp(r'b\s*=\s*toNumbers\(\s*"([a-f0-9]+)"\s*\)');
  final regexC = RegExp(r'c\s*=\s*toNumbers\(\s*"([a-f0-9]+)"\s*\)');

  final matchA = regexA.firstMatch(htmlBody);
  final matchB = regexB.firstMatch(htmlBody);
  final matchC = regexC.firstMatch(htmlBody);

  if (matchA == null || matchB == null || matchC == null) {
    print('Failed to parse challenge variables.');
    return;
  }

  final hexA = matchA.group(1)!;
  final hexB = matchB.group(1)!;
  final hexC = matchC.group(1)!;

  final aBytes = _hexToBytes(hexA);
  final bBytes = _hexToBytes(hexB);
  final cBytes = _hexToBytes(hexC);

  final key = enc.Key(aBytes);
  final iv = enc.IV(bBytes);
  final encrypter = enc.Encrypter(enc.AES(key, mode: enc.AESMode.cbc, padding: null));
  
  final decryptedBytes = encrypter.decryptBytes(enc.Encrypted(cBytes), iv: iv);
  final cookieVal = _bytesToHex(decryptedBytes);
  
  print('Cookie resolved: $cookieVal');
  
  final headers = {
    'User-Agent': userAgent,
    'Cookie': '__test=$cookieVal',
  };
  
  // Test Endpoints
  final eps = [
    '/movie/trending',
    '/movie/popular',
    '/movie/upcoming',
    '/movie/detail?id=550',
  ];
  
  for (final ep in eps) {
    print('\nRequesting endpoint: $ep...');
    // Add a small delay to avoid 429
    await Future.delayed(const Duration(seconds: 3));
    try {
      final res = await http.get(
        Uri.parse('https://elitisxd.ct.ws/api$ep'),
        headers: headers,
      );
      print('Status: ${res.statusCode}');
      if (res.body.length < 500) {
        print('Body: ${res.body}');
      } else {
        print('Body (first 500): ${res.body.substring(0, 500)}');
      }
    } catch (e) {
      print('Request failed: $e');
    }
  }
}
