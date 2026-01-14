import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:spabuisiness/src/constants/constants.dart';
import 'package:spabuisiness/src/utils/logger.dart';
import 'package:spabuisiness/translation/drawer_tr.dart';

class SPAHttpClient {
  static final SPAHttpClient _instance = SPAHttpClient._internal();

  factory SPAHttpClient() => _instance;

  SPAHttpClient._internal();

  final String baseUrl = "$apiurl/api";
  late String authToken;

  SharedPreferences? _prefs;

  Future<void> initialize() async {
    _prefs = await SharedPreferences.getInstance();
    authToken = _prefs!.getString('authToken') ?? '';
  }

  Future<http.Response> get(String path, {Map<String, String>? headers}) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl$path'),
        headers: _buildHeaders(headers),
      );
      return response;
    } catch (e) {
      DevLogger.log('Exception occurred during GET request: $e');
      rethrow;
    }
  }

  Future<http.Response> post(String path,
      {Map<String, String>? headers,
      dynamic body,
      bool includeUserIdInBody = false}) async {
    if (includeUserIdInBody) {
      if (body != null && body is Map) {
        if (!body.containsKey('id')) {
          body['id'] = _prefs!.getString('id')?.toString() ?? '';
        }
      } else {
        body = {
          'id': _prefs!.getString('id')?.toString() ?? '',
        };
      }
    }
    try {
      final response = await http.post(
        Uri.parse('$baseUrl$path'),
        headers: _buildHeaders(headers),
        body: body,
      );
      return response;
    } catch (e) {
      DevLogger.log('Exception occurred during POST request: $e');
      rethrow;
    }
  }

  Map<String, String> _buildHeaders(Map<String, String>? headers) {
    final Map<String, String> defaultHeaders = {
      // 'Content-Type': 'application/json',
      'Accept': 'application/json',
    };

    if (authToken.isNotEmpty) {
      defaultHeaders['Authorization'] = 'Bearer $authToken';
    }

    if (headers != null) {
      defaultHeaders.addAll(headers);
    }

    return defaultHeaders;
  }
}
