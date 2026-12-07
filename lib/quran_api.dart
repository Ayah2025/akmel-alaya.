import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import 'models.dart';

/// Reads surah metadata and Uthmani ayah text from api.alquran.cloud.
class QuranApi {
  static const String _base = 'https://api.alquran.cloud/v1';
  static const Duration _timeout = Duration(seconds: 25);

  Future<Map<String, dynamic>> _get(String path) async {
    final response = await http
        .get(Uri.parse('$_base$path'), headers: const {'Accept': 'application/json'})
        .timeout(_timeout);

    if (response.statusCode != 200) {
      throw Exception('HTTP ${response.statusCode}');
    }

    final decoded = jsonDecode(utf8.decode(response.bodyBytes));
    if (decoded is! Map<String, dynamic>) {
      throw Exception('Unexpected response');
    }
    return decoded;
  }

  Future<List<Surah>> fetchSurahs() async {
    final json = await _get('/surah');
    final data = json['data'];
    if (data is! List) {
      throw Exception('Unexpected surah list');
    }
    return data
        .map((item) => Surah.fromJson(Map<String, dynamic>.from(item as Map)))
        .toList(growable: false);
  }

  Future<List<Ayah>> fetchAyahs(int surahNumber) async {
    final json = await _get('/surah/$surahNumber/quran-uthmani');
    final data = json['data'];
    if (data is! Map) {
      throw Exception('Unexpected surah payload');
    }
    final ayahs = data['ayahs'];
    if (ayahs is! List) {
      throw Exception('No ayahs in payload');
    }
    return ayahs
        .map((item) => Ayah.fromJson(Map<String, dynamic>.from(item as Map)))
        .toList(growable: false);
  }
}
