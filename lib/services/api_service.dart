import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../models/pet_models.dart';

/// Layanan REST API untuk menghubungkan MyPetCare dengan backend Node.js + MySQL.
class ApiService {
  ApiService._();
  static final ApiService instance = ApiService._();

  /// Bisa diatur dengan --dart-define=API_BASE_URL=http://host:3000.
  /// Default: 10.0.2.2 untuk emulator Android, localhost untuk Web/Desktop.
  static const String _customBaseUrl = String.fromEnvironment('API_BASE_URL');

  static String get baseUrl {
    if (_customBaseUrl.isNotEmpty) return _customBaseUrl;
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      return 'http://10.0.2.2:3000';
    }
    return 'http://localhost:3000';
  }

  String? _token;
  bool get hasToken => _token != null && _token!.isNotEmpty;

  Future<({String name, String email})?> loadSession() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('auth_token');
    final name = prefs.getString('parent_name');
    final email = prefs.getString('parent_email');
    if (token == null || token.isEmpty || name == null || email == null) {
      return null;
    }
    _token = token;
    return (name: name, email: email);
  }

  Future<void> saveSession(String token, String name, String email) async {
    _token = token;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('auth_token', token);
    await prefs.setString('parent_name', name);
    await prefs.setString('parent_email', email);
  }

  Future<void> clearSession() async {
    _token = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('auth_token');
    await prefs.remove('parent_name');
    await prefs.remove('parent_email');
  }

  Map<String, String> get _headers => {
        'Content-Type': 'application/json',
        if (_token != null) 'Authorization': 'Bearer $_token',
      };

  Future<Map<String, dynamic>> login(String email, String password) async {
    final res = await http.post(
      Uri.parse('$baseUrl/api/auth/login'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'email': email, 'password': password}),
    );
    final data = jsonDecode(res.body) as Map<String, dynamic>;
    if (res.statusCode != 200) {
      throw Exception(data['message'] ?? 'Login gagal.');
    }
    final user = data['user'] as Map<String, dynamic>;
    await saveSession(
      data['token'].toString(),
      user['name'].toString(),
      user['email'].toString(),
    );
    return user;
  }

  Future<Map<String, dynamic>> register(
    String name,
    String email,
    String password,
  ) async {
    final res = await http.post(
      Uri.parse('$baseUrl/api/auth/register'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'name': name, 'email': email, 'password': password}),
    );
    final data = jsonDecode(res.body) as Map<String, dynamic>;
    if (res.statusCode != 201) {
      throw Exception(data['message'] ?? 'Pendaftaran gagal.');
    }
    final user = data['user'] as Map<String, dynamic>;
    await saveSession(
      data['token'].toString(),
      user['name'].toString(),
      user['email'].toString(),
    );
    return user;
  }

  Future<List<PetProfile>> fetchPets() async {
    final res = await http.get(
      Uri.parse('$baseUrl/api/pets'),
      headers: _headers,
    );
    if (res.statusCode != 200) {
      throw Exception('Gagal memuat data hewan (${res.statusCode}).');
    }
    final list = jsonDecode(res.body) as List;
    return list
        .map((e) => PetProfile.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<String> createPet({
    required String name,
    required String species,
    required String breed,
    required IconData icon,
    required DateTime birthDate,
    required DateTime careDate,
    required bool isSterilized,
  }) async {
    final res = await http.post(
      Uri.parse('$baseUrl/api/pets'),
      headers: _headers,
      body: jsonEncode({
        'name': name,
        'species': species,
        'breed': breed,
        'iconKey': AppIconMapper.toKey(icon),
        'birthDate': birthDate.toIso8601String(),
        'careDate': careDate.toIso8601String(),
        'isSterilized': isSterilized,
      }),
    );
    if (res.statusCode != 201) {
      throw Exception('Gagal menyimpan hewan baru.');
    }
    return jsonDecode(res.body)['id'].toString();
  }

  Future<void> updatePet(
    String id, {
    required String name,
    required String species,
    required String breed,
    required IconData icon,
    required DateTime birthDate,
    required DateTime careDate,
    required bool isSterilized,
  }) async {
    final res = await http.put(
      Uri.parse('$baseUrl/api/pets/$id'),
      headers: _headers,
      body: jsonEncode({
        'name': name,
        'species': species,
        'breed': breed,
        'iconKey': AppIconMapper.toKey(icon),
        'birthDate': birthDate.toIso8601String(),
        'careDate': careDate.toIso8601String(),
        'isSterilized': isSterilized,
      }),
    );
    if (res.statusCode != 200) {
      throw Exception('Gagal memperbarui profil hewan.');
    }
  }

  Future<WeightRecord> addWeight(String petId, double kg) async {
    final res = await http.post(
      Uri.parse('$baseUrl/api/pets/$petId/weights'),
      headers: _headers,
      body: jsonEncode({'kg': kg}),
    );
    if (res.statusCode != 201) {
      throw Exception('Gagal mencatat berat badan.');
    }
    return WeightRecord.fromJson(jsonDecode(res.body) as Map<String, dynamic>);
  }

  Future<ReminderItem> addReminder(
    String petId, {
    required String title,
    required String detail,
    required String time,
    required ReminderType type,
    required bool syncToCalendar,
  }) async {
    final res = await http
        .post(
          Uri.parse('$baseUrl/api/pets/$petId/reminders'),
          headers: _headers,
          body: jsonEncode({
            'title': title,
            'detail': detail,
            'time': time,
            'type': type.name,
            'syncToCalendar': syncToCalendar,
          }),
        )
        .timeout(const Duration(seconds: 15));
    if (res.statusCode != 201) {
      throw Exception(
        'Gagal menambah pengingat (HTTP ${res.statusCode}). ${_responseMessage(res.body)}',
      );
    }
    return ReminderItem.fromJson(jsonDecode(res.body) as Map<String, dynamic>);
  }

  Future<void> toggleReminder(String reminderId) async {
    final res = await http.patch(
      Uri.parse('$baseUrl/api/reminders/$reminderId/toggle'),
      headers: _headers,
    );
    if (res.statusCode != 200) {
      throw Exception('Gagal memperbarui status pengingat.');
    }
  }

  Future<void> addCalendarEvent(
    String petId, {
    required int day,
    required String title,
    required String time,
    required ReminderType type,
    required bool syncToCalendar,
  }) async {
    final res = await http
        .post(
          Uri.parse('$baseUrl/api/pets/$petId/events'),
          headers: _headers,
          body: jsonEncode({
            'day': day,
            'title': title,
            'time': time,
            'type': type.name,
            'syncToCalendar': syncToCalendar,
          }),
        )
        .timeout(const Duration(seconds: 15));
    if (res.statusCode != 201) {
      throw Exception(
        'Gagal menambah agenda kalender (HTTP ${res.statusCode}). ${_responseMessage(res.body)}',
      );
    }
  }

  String _responseMessage(String body) {
    try {
      final decoded = jsonDecode(body);
      if (decoded is Map<String, dynamic> && decoded['message'] != null) {
        return decoded['message'].toString();
      }
    } catch (_) {
      // Abaikan body non-JSON dan tampilkan status HTTP saja.
    }
    return '';
  }

  Future<ActivityPhoto> uploadPhoto(
    String petId, {
    required String title,
    required String tag,
    required DateTime capturedAt,
    String? filePath,
    Uint8List? imageBytes,
  }) async {
    final req = http.MultipartRequest(
      'POST',
      Uri.parse('$baseUrl/api/pets/$petId/photos'),
    );
    if (_token != null) req.headers['Authorization'] = 'Bearer $_token';
    req.fields['title'] = title;
    req.fields['tag'] = tag;
    req.fields['capturedAt'] = capturedAt.toIso8601String();
    if (kIsWeb && imageBytes != null) {
      req.files.add(http.MultipartFile.fromBytes(
        'photo',
        imageBytes,
        filename: 'gallery-${DateTime.now().millisecondsSinceEpoch}.jpg',
      ));
    } else if (filePath != null && !kIsWeb) {
      req.files.add(await http.MultipartFile.fromPath('photo', filePath));
    }
    final streamed = await req.send();
    final body = await streamed.stream.bytesToString();
    if (streamed.statusCode != 201) {
      throw Exception('Gagal mengunggah foto.');
    }
    return ActivityPhoto.fromJson(jsonDecode(body) as Map<String, dynamic>);
  }

  Future<ActivityPhoto> updatePhoto(
    String photoId, {
    required String title,
    required String tag,
    required DateTime capturedAt,
  }) async {
    final res = await http.patch(
      Uri.parse('$baseUrl/api/photos/$photoId'),
      headers: _headers,
      body: jsonEncode({
        'title': title,
        'tag': tag,
        'capturedAt': capturedAt.toIso8601String(),
      }),
    );
    if (res.statusCode != 200) {
      throw Exception('Gagal mengubah foto (HTTP ${res.statusCode}).');
    }
    return ActivityPhoto.fromJson(jsonDecode(res.body) as Map<String, dynamic>);
  }

  Future<void> deletePhoto(String photoId) async {
    final res = await http.delete(
      Uri.parse('$baseUrl/api/photos/$photoId'),
      headers: _headers,
    );
    if (res.statusCode != 200) {
      throw Exception('Gagal menghapus foto (HTTP ${res.statusCode}).');
    }
  }

  Future<List<VetClinic>> fetchClinics() async {
    final res = await http.get(Uri.parse('$baseUrl/api/clinics'));
    if (res.statusCode != 200) {
      throw Exception('Gagal memuat daftar klinik.');
    }
    final list = jsonDecode(res.body) as List;
    return list
        .map((e) => VetClinic.fromJson(e as Map<String, dynamic>))
        .toList();
  }
}
