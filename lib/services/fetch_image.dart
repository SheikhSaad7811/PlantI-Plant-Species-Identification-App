import 'dart:typed_data';
import 'package:http/http.dart' as http;

Future<Uint8List> fetchImageBytes(String url) async {
  try {
    final response = await http.get(Uri.parse(url));
    print('Response: $response');
    print('Response status code: ${response.statusCode}');
    if (response.statusCode == 200) {
      return response.bodyBytes; // Convert response to raw image bytes
    } else {
      throw Exception('Failed to load image');
    }
  } catch (e) {
    throw Exception('Error fetching image: $e');
  }
}
