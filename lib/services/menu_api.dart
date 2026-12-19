import 'dart:convert';

import 'package:http/http.dart' as http;

const _apiBaseUrl = String.fromEnvironment(
  'API_BASE_URL',
  defaultValue: 'https://lccbackend-production.up.railway.app',
);

class MenuData {
  final List<String> flavors;
  final List<String> hours;

  const MenuData({required this.flavors, required this.hours});

  factory MenuData.fromJson(Map<String, dynamic> json) {
    return MenuData(
      flavors: _readStringList(json['flavors'], 'flavors'),
      hours: _readStringList(json['hours'], 'hours'),
    );
  }

  static List<String> _readStringList(Object? value, String field) {
    if (value is! List || value.any((item) => item is! String)) {
      throw FormatException('The menu response has an invalid $field list.');
    }
    return value.cast<String>();
  }
}

class MenuApi {
  MenuApi({http.Client? client})
    : _client = client ?? http.Client(),
      _baseUri = Uri.parse(_apiBaseUrl.replaceFirst(RegExp(r'/$'), ''));

  final http.Client _client;
  final Uri _baseUri;

  Future<MenuData> getMenu() async {
    final response = await _client.get(_baseUri.resolve('/api/menu'));
    _requireSuccess(response);
    return MenuData.fromJson(jsonDecode(response.body) as Map<String, dynamic>);
  }

  Future<String> login(String username, String password) async {
    final response = await _client.post(
      _baseUri.resolve('/api/admin/login'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'username': username, 'password': password}),
    );
    _requireSuccess(response);
    return (jsonDecode(response.body) as Map<String, dynamic>)['token']
        as String;
  }

  Future<void> updateFlavors(String token, List<String> flavors) async {
    final response = await _client.put(
      _baseUri.resolve('/api/admin/flavors'),
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
      },
      body: jsonEncode({'flavors': flavors}),
    );
    _requireSuccess(response);
  }

  void _requireSuccess(http.Response response) {
    if (response.statusCode < 200 || response.statusCode >= 300) {
      String message = 'Request failed (${response.statusCode}).';
      try {
        final body = jsonDecode(response.body);
        if (body is Map<String, dynamic> && body['error'] is String) {
          message = body['error'] as String;
        }
      } on FormatException {
        // Keep the status-based message when the server response is not JSON.
      }
      throw Exception(message);
    }
  }
}
