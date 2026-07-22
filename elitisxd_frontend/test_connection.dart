import 'package:http/http.dart' as http;

void main() async {
  print('Starting connection test...');
  try {
    final response = await http.get(
      Uri.parse('https://elitisxd.ct.ws/api/movie/trending'),
      headers: {
        'User-Agent': 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/91.0.4472.124 Safari/537.36',
      },
    );
    print('Status code: ${response.statusCode}');
    print('Headers: ${response.headers}');
    print('Body length: ${response.body.length}');
    if (response.body.length < 2000) {
      print('Body: ${response.body}');
    } else {
      print('Body (first 500 chars): ${response.body.substring(0, 500)}');
    }
  } catch (e) {
    print('Error: $e');
  }
}
