import 'dart:async';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../utils/constants.dart';

class ApiService {
  static String? _token;
  static const Duration _requestTimeout = Duration(seconds: 15);

  // Headers
  static Map<String, String> get _headers {
    final headers = {'Content-Type': 'application/json'};

    if (_token != null) {
      headers['Authorization'] = 'Bearer $_token';
    }

    return headers;
  }

  // Initialiser le token depuis le stockage
  static Future<void> initToken() async {
    final prefs = await SharedPreferences.getInstance();
    _token = prefs.getString('auth_token');
  }

  // Sauvegarder le token
  static Future<void> saveToken(String token) async {
    _token = token;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('auth_token', token);
  }

  // Supprimer le token
  static Future<void> deleteToken() async {
    _token = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('auth_token');
  }

  // GET request
  static Future<Map<String, dynamic>> get(String endpoint) async {
    try {
      final response = await http
          .get(
            Uri.parse('${ApiConstants.baseUrl}$endpoint'),
            headers: _headers,
          )
          .timeout(_requestTimeout);

      return _handleResponse(response);
    } on http.ClientException catch (_) {
      throw Exception(
          'Impossible de joindre le serveur. Vérifiez que le backend est démarré.');
    } on TimeoutException catch (_) {
      throw Exception('Le serveur ne répond pas. Vérifiez votre connexion.');
    } on Exception {
      rethrow;
    } catch (e) {
      throw Exception('Erreur réseau: ${e.toString()}');
    }
  }

  // POST request
  static Future<Map<String, dynamic>> post(
    String endpoint,
    Map<String, dynamic> body,
  ) async {
    try {
      final response = await http
          .post(
            Uri.parse('${ApiConstants.baseUrl}$endpoint'),
            headers: _headers,
            body: jsonEncode(body),
          )
          .timeout(_requestTimeout);

      return _handleResponse(response);
    } on http.ClientException catch (_) {
      throw Exception(
          'Impossible de joindre le serveur. Vérifiez que le backend est démarré.');
    } on TimeoutException catch (_) {
      throw Exception('Le serveur ne répond pas. Vérifiez votre connexion.');
    } on Exception {
      rethrow;
    } catch (e) {
      throw Exception('Erreur réseau: ${e.toString()}');
    }
  }

  // PUT request
  static Future<Map<String, dynamic>> put(
    String endpoint,
    Map<String, dynamic> body,
  ) async {
    try {
      final response = await http
          .put(
            Uri.parse('${ApiConstants.baseUrl}$endpoint'),
            headers: _headers,
            body: jsonEncode(body),
          )
          .timeout(_requestTimeout);

      return _handleResponse(response);
    } on http.ClientException catch (_) {
      throw Exception(
          'Impossible de joindre le serveur. Vérifiez que le backend est démarré.');
    } on TimeoutException catch (_) {
      throw Exception('Le serveur ne répond pas. Vérifiez votre connexion.');
    } on Exception {
      rethrow;
    } catch (e) {
      throw Exception('Erreur réseau: ${e.toString()}');
    }
  }

  // DELETE request
  static Future<Map<String, dynamic>> delete(String endpoint) async {
    try {
      final response = await http
          .delete(
            Uri.parse('${ApiConstants.baseUrl}$endpoint'),
            headers: _headers,
          )
          .timeout(_requestTimeout);

      return _handleResponse(response);
    } on http.ClientException catch (_) {
      throw Exception(
          'Impossible de joindre le serveur. Vérifiez que le backend est démarré.');
    } on TimeoutException catch (_) {
      throw Exception('Le serveur ne répond pas. Vérifiez votre connexion.');
    } on Exception {
      rethrow;
    } catch (e) {
      throw Exception('Erreur réseau: ${e.toString()}');
    }
  }

  // Gérer la réponse
  static Map<String, dynamic> _handleResponse(http.Response response) {
    if (response.statusCode >= 200 && response.statusCode < 300) {
      if (response.body.isEmpty) {
        return {'success': true};
      }
      final decoded = jsonDecode(response.body);
      if (decoded is Map<String, dynamic>) {
        return decoded;
      }
      return {'data': decoded};
    } else {
      try {
        final error = jsonDecode(response.body);
        if (error is Map<String, dynamic>) {
          final message = error['message'];
          if (message is String) {
            throw Exception(message);
          }
          if (message is List && message.isNotEmpty) {
            throw Exception(message.join(', '));
          }
        }
      } catch (_) {}
      throw Exception('Erreur HTTP ${response.statusCode}');
    }
  }
}
