import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../config/api_config.dart';

class ApiService {
  late http.Client _client;
  String? _token;

  static final ApiService _instance = ApiService._internal();
  factory ApiService() => _instance;

  ApiService._internal() {
    _client = http.Client();
    _loadToken();
  }

  // Charger le token depuis SharedPreferences
  Future<void> _loadToken() async {
    final prefs = await SharedPreferences.getInstance();
    _token = prefs.getString(ApiConfig.tokenKey);
    // Token loaded
  }

  // Sauvegarder le token dans SharedPreferences
  Future<void> _saveToken(String token) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(ApiConfig.tokenKey, token);
    _token = token;
    // Token saved
  }

  // Supprimer le token
  Future<void> _removeToken() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(ApiConfig.tokenKey);
    _token = null;
    // Token removed
  }

  // Getter pour vérifier si l'utilisateur est connecté
  bool get isAuthenticated => _token != null;
  String? get token => _token;

  // Construire les headers par défaut
  Map<String, String> _buildHeaders([Map<String, String>? additionalHeaders]) {
    final headers = <String, String>{};
    
    // Ajouter les headers par défaut d'ApiConfig s'ils sont de type String
    ApiConfig.defaultHeaders.forEach((key, value) {
      if (value is String) {
        headers[key] = value;
      }
    });
    
    if (_token != null) {
      headers['Authorization'] = 'Bearer $_token';
    }
    
    if (additionalHeaders != null) {
      headers.addAll(additionalHeaders);
    }
    
    return headers;
  }

  // Construire l'URL complète
  String _buildUrl(String endpoint) {
    return '${ApiConfig.baseUrl}$endpoint';
  }

  // Log de la requête
  void _logRequest(String method, String url, Map<String, String> headers, dynamic body) {
    // Request details logged
  }

  // Log de la réponse
  void _logResponse(http.Response response) {
    // Response logged
  }

  // Log d'erreur
  void _logError(dynamic error) {
    // Error logged
  }

  // Méthode GET générique
  Future<http.Response> _get(String endpoint, {Map<String, String>? queryParameters}) async {
    final uri = Uri.parse(_buildUrl(endpoint));
    final uriWithQuery = queryParameters != null 
        ? uri.replace(queryParameters: queryParameters)
        : uri;
    
    final headers = _buildHeaders();
    _logRequest('GET', uriWithQuery.toString(), headers, null);
    
    try {
      final response = await _client.get(
        uriWithQuery,
        headers: headers,
      ).timeout(ApiConfig.receiveTimeout);
      
      _logResponse(response);
      return response;
    } catch (e) {
      _logError(e);
      rethrow;
    }
  }

  // Méthode POST générique
  Future<http.Response> _post(String endpoint, {dynamic body}) async {
    final url = _buildUrl(endpoint);
    final headers = _buildHeaders({'Content-Type': 'application/json'});
    final jsonBody = body != null ? jsonEncode(body) : null;
    
    _logRequest('POST', url, headers, jsonBody);
    
    try {
      final response = await _client.post(
        Uri.parse(url),
        headers: headers,
        body: jsonBody,
      ).timeout(ApiConfig.receiveTimeout);
      
      _logResponse(response);
      return response;
    } catch (e) {
      _logError(e);
      rethrow;
    }
  }

  // Méthode POST multipart pour les fichiers
  Future<http.Response> _postMultipart(String endpoint, Map<String, String> fields, {String? filePath, String? fileField}) async {
    final url = _buildUrl(endpoint);
    final headers = _buildHeaders();
    
    final request = http.MultipartRequest('POST', Uri.parse(url));
    request.headers.addAll(headers);
    request.fields.addAll(fields);
    
    if (filePath != null && fileField != null) {
      request.files.add(await http.MultipartFile.fromPath(fileField, filePath));
    }
    
    _logRequest('POST (multipart)', url, headers, fields);
    
    try {
      final streamedResponse = await request.send().timeout(ApiConfig.receiveTimeout);
      final response = await http.Response.fromStream(streamedResponse);
      
      _logResponse(response);
      return response;
    } catch (e) {
      _logError(e);
      rethrow;
    }
  }

  // Méthode PATCH générique
  Future<http.Response> _patch(String endpoint, {dynamic body}) async {
    final url = _buildUrl(endpoint);
    final headers = _buildHeaders({'Content-Type': 'application/json'});
    final jsonBody = body != null ? jsonEncode(body) : null;
    
    _logRequest('PATCH', url, headers, jsonBody);
    
    try {
      final response = await _client.patch(
        Uri.parse(url),
        headers: headers,
        body: jsonBody,
      ).timeout(ApiConfig.receiveTimeout);
      
      _logResponse(response);
      return response;
    } catch (e) {
      _logError(e);
      rethrow;
    }
  }

  // ============ AUTHENTIFICATION ============

  Future<ApiResponse<Map<String, dynamic>>> register({
    required String name,
    required String email,
    required String password,
    required String passwordConfirmation,
  }) async {
    try {
      final response = await _post(ApiConfig.authRegister, body: {
        'name': name,
        'email': email,
        'password': password,
        'password_confirmation': passwordConfirmation,
      });

      final data = jsonDecode(response.body);
      
      if (response.statusCode == 200 && data['success']) {
        await _saveToken(data['access_token']);
        return ApiResponse.success(data);
      } else {
        return ApiResponse.error(data['message'] ?? 'Erreur d\'inscription');
      }
    } catch (e) {
      return _handleError(e);
    }
  }

  Future<ApiResponse<Map<String, dynamic>>> login({
    required String email,
    required String password,
  }) async {
    try {
      final response = await _post(ApiConfig.authLogin, body: {
        'email': email,
        'password': password,
      });

      final data = jsonDecode(response.body);
      
      if (response.statusCode == 200 && data['success']) {
        await _saveToken(data['access_token']);
        return ApiResponse.success(data);
      } else {
        return ApiResponse.error(data['message'] ?? 'Erreur de connexion');
      }
    } catch (e) {
      return _handleError(e);
    }
  }

  Future<ApiResponse<void>> logout() async {
    try {
      await _post(ApiConfig.authLogout);
      await _removeToken();
      return ApiResponse.success(null);
    } catch (e) {
      await _removeToken(); // Supprimer le token même en cas d'erreur
      return _handleError(e);
    }
  }

  Future<ApiResponse<Map<String, dynamic>>> getProfile() async {
    try {
      final response = await _get(ApiConfig.authMe);
      final data = jsonDecode(response.body);
      
      if (response.statusCode == 200 && data['success']) {
        return ApiResponse.success(data);
      } else {
        return ApiResponse.error(data['message'] ?? 'Erreur de profil');
      }
    } catch (e) {
      return _handleError(e);
    }
  }

  // ============ DASHBOARD ============

  Future<ApiResponse<Map<String, dynamic>>> getDashboard() async {
    try {
      final response = await _get(ApiConfig.dashboard);
      final data = jsonDecode(response.body);
      
      if (response.statusCode == 200 && data['success']) {
        return ApiResponse.success(data['data']);
      } else {
        return ApiResponse.error(data['message'] ?? 'Erreur de dashboard');
      }
    } catch (e) {
      return _handleError(e);
    }
  }

  Future<ApiResponse<String>> getBalance() async {
    try {
      final response = await _get(ApiConfig.dashboardBalance);
      final data = jsonDecode(response.body);
      
      if (response.statusCode == 200 && data['success']) {
        return ApiResponse.success(data['balance'].toString());
      } else {
        return ApiResponse.error(data['message'] ?? 'Erreur de solde');
      }
    } catch (e) {
      return _handleError(e);
    }
  }

  // ============ PAIEMENTS ============

  Future<ApiResponse<Map<String, dynamic>>> getPayments({
    int page = 1,
    int perPage = 15,
    String? status,
    int? paymentTypeId,
    String? startDate,
    String? endDate,
    int? month,
    int? year,
    String? search,
  }) async {
    try {
      final queryParameters = <String, String>{
        'page': page.toString(),
        'per_page': perPage.toString(),
      };

      if (status != null) queryParameters['status'] = status;
      if (paymentTypeId != null) queryParameters['payment_type_id'] = paymentTypeId.toString();
      if (startDate != null) queryParameters['start_date'] = startDate;
      if (endDate != null) queryParameters['end_date'] = endDate;
      if (month != null) queryParameters['month'] = month.toString();
      if (year != null) queryParameters['year'] = year.toString();
      if (search != null) queryParameters['search'] = search;

      final response = await _get(ApiConfig.payments, queryParameters: queryParameters);
      final data = jsonDecode(response.body);
      
      if (response.statusCode == 200 && data['success']) {
        return ApiResponse.success(data['data']);
      } else {
        return ApiResponse.error(data['message'] ?? 'Erreur de récupération des paiements');
      }
    } catch (e) {
      return _handleError(e);
    }
  }

  Future<ApiResponse<Map<String, dynamic>>> createPayment({
    required int paymentTypeId,
    required String description,
    required double amount,
    String? attachmentPath,
    Map<String, dynamic>? metadata,
  }) async {
    try {
      final fields = <String, String>{
        'payment_type_id': paymentTypeId.toString(),
        'description': description,
        'amount': amount.toString(),
      };

      if (metadata != null) {
        fields['metadata'] = jsonEncode(metadata);
      }

      final response = await _postMultipart(
        ApiConfig.payments, 
        fields, 
        filePath: attachmentPath, 
        fileField: 'attachment'
      );

      final data = jsonDecode(response.body);
      
      // Debug logs pour identifier le problème
      // Status and response logged
      
      // Laravel peut renvoyer 200 ou 201 pour les créations réussies
      if ((response.statusCode == 200 || response.statusCode == 201) && data['success'] == true) {
        return ApiResponse.success(data['data'] ?? data);
      } else {
        return ApiResponse.error(data['message'] ?? 'Erreur de création du paiement');
      }
    } catch (e) {
      return _handleError(e);
    }
  }

  Future<ApiResponse<Map<String, dynamic>>> getPayment(int paymentId) async {
    try {
      final response = await _get(ApiConfig.paymentById(paymentId));
      final data = jsonDecode(response.body);
      
      if (response.statusCode == 200 && data['success']) {
        return ApiResponse.success(data['data']);
      } else {
        return ApiResponse.error(data['message'] ?? 'Erreur de récupération du paiement');
      }
    } catch (e) {
      return _handleError(e);
    }
  }

  Future<ApiResponse<void>> cancelPayment(int paymentId) async {
    try {
      final response = await _patch(ApiConfig.cancelPayment(paymentId));
      final data = jsonDecode(response.body);
      
      if (response.statusCode == 200 && data['success']) {
        return ApiResponse.success(null);
      } else {
        return ApiResponse.error(data['message'] ?? 'Erreur d\'annulation du paiement');
      }
    } catch (e) {
      return _handleError(e);
    }
  }

  // ============ TYPES DE PAIEMENT ============

  Future<ApiResponse<List<Map<String, dynamic>>>> getPaymentTypes() async {
    try {
      final response = await _get(ApiConfig.paymentTypes);
      final data = jsonDecode(response.body);
      
      if (response.statusCode == 200 && data['success']) {
        return ApiResponse.success(List<Map<String, dynamic>>.from(data['data']));
      } else {
        return ApiResponse.error(data['message'] ?? 'Erreur de récupération des types de paiement');
      }
    } catch (e) {
      return _handleError(e);
    }
  }

  // ============ GESTION D'ERREURS ============

  ApiResponse<T> _handleError<T>(dynamic error) {
    if (error is http.Response) {
      try {
        final data = jsonDecode(error.body);
        if (data is Map<String, dynamic>) {
          if (data.containsKey('errors')) {
            // Erreurs de validation Laravel
            final errors = data['errors'] as Map<String, dynamic>;
            final errorMessages = <String>[];
            errors.forEach((key, value) {
              if (value is List) {
                errorMessages.addAll(value.cast<String>());
              }
            });
            return ApiResponse.error(errorMessages.join(', '));
          } else if (data.containsKey('message')) {
            return ApiResponse.error(data['message']);
          }
        }
      } catch (e) {
        // Failed to decode error response
      }
      
      switch (error.statusCode) {
        case 401:
          _removeToken(); // Token invalide, supprimer
          return ApiResponse.error('Session expirée, veuillez vous reconnecter');
        case 403:
          return ApiResponse.error('Accès refusé');
        case 404:
          return ApiResponse.error('Ressource non trouvée');
        case 422:
          return ApiResponse.error('Données invalides');
        case 500:
          return ApiResponse.error('Erreur serveur');
        default:
          return ApiResponse.error('Erreur HTTP ${error.statusCode}');
      }
    } else {
      // Erreurs de connexion
      if (error is SocketException) {
        // SocketException details logged
        if (error.message.contains('Connection refused')) {
          return ApiResponse.error('Serveur non accessible. Vérifiez que le serveur fonctionne sur ${ApiConfig.baseUrl}');
        } else if (error.message.contains('Network is unreachable')) {
          return ApiResponse.error('Réseau non accessible. Vérifiez votre connexion internet');
        } else {
          return ApiResponse.error('Erreur de connexion: ${error.message}');
        }
      } else if (error is TimeoutException) {
        // TimeoutException details logged
        return ApiResponse.error('Délai de connexion dépassé (${ApiConfig.receiveTimeout.inSeconds}s). Serveur trop lent ou non accessible.');
      } else if (error is http.ClientException) {
        // ClientException logged
        return ApiResponse.error('Erreur de client HTTP: ${error.message}');
      } else {
        // Unknown error type
        return ApiResponse.error('Erreur de réseau: $error');
      }
    }
  }

  // Nettoyer les ressources
  void dispose() {
    _client.close();
  }
}

// Classe pour encapsuler les réponses API
class ApiResponse<T> {
  final bool success;
  final T? data;
  final String? error;

  ApiResponse.success(this.data) : success = true, error = null;
  ApiResponse.error(this.error) : success = false, data = null;

  bool get isSuccess => success;
  bool get isError => !success;
}