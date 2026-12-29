import 'dart:convert';
import 'package:http/http.dart' as http;

class ApiService {
  static const String baseUrl = 'https://script.google.com/macros/s/AKfycbwblVypLX5TeQH-ytRsIk_KavxRwKH2Dr7amMnPX19ZcqD3BuvSutjml2p2t49VBW7P/exec';

  static Future<List<dynamic>> fetchFoods() async {
    try {
      final response = await http.get(Uri.parse(baseUrl));
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return data is List ? data : [];
      } else {
        return [];
      }
    } catch (e) {
      return [];
    }
  }
}