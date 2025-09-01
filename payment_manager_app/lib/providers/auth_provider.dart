import 'package:flutter/foundation.dart';
import '../services/api_service.dart';
import '../shared/models/user_model.dart';

enum AuthStatus { initial, loading, authenticated, unauthenticated }

class AuthProvider with ChangeNotifier {
  final ApiService _apiService = ApiService();
  
  AuthStatus _status = AuthStatus.initial;
  User? _user;
  String? _error;
  
  // Getters
  AuthStatus get status => _status;
  User? get user => _user;
  String? get error => _error;
  bool get isAuthenticated => _status == AuthStatus.authenticated && _user != null;
  bool get isLoading => _status == AuthStatus.loading;

  // Initialiser l'état d'authentification
  Future<void> initialize() async {
    if (_apiService.isAuthenticated) {
      _status = AuthStatus.loading;
      notifyListeners();
      
      final response = await _apiService.getProfile();
      if (response.isSuccess && response.data != null) {
        try {
          final userData = response.data!['user'];
          if (userData != null) {
            _user = User.fromJson(userData);
            _status = AuthStatus.authenticated;
            _error = null;
          } else {
            _status = AuthStatus.unauthenticated;
            _error = 'Données utilisateur manquantes';
          }
        } catch (e) {
          // Error parsing profile data
          _status = AuthStatus.unauthenticated;
          _error = 'Erreur de données utilisateur';
        }
      } else {
        _status = AuthStatus.unauthenticated;
        _error = response.error;
      }
    } else {
      _status = AuthStatus.unauthenticated;
    }
    notifyListeners();
  }

  // Inscription
  Future<bool> register({
    required String name,
    required String email,
    required String password,
    required String passwordConfirmation,
  }) async {
    _status = AuthStatus.loading;
    _error = null;
    notifyListeners();

    final response = await _apiService.register(
      name: name,
      email: email,
      password: password,
      passwordConfirmation: passwordConfirmation,
    );

    if (response.isSuccess && response.data != null) {
      try {
        final userData = response.data!['user'];
        if (userData != null) {
          _user = User.fromJson(userData);
          _status = AuthStatus.authenticated;
          _error = null;
          notifyListeners();
          return true;
        } else {
          _status = AuthStatus.unauthenticated;
          _error = 'Données utilisateur manquantes dans la réponse';
          notifyListeners();
          return false;
        }
      } catch (e) {
        // Error parsing registration user data
        _status = AuthStatus.unauthenticated;
        _error = 'Erreur de données utilisateur: $e';
        notifyListeners();
        return false;
      }
    } else {
      _status = AuthStatus.unauthenticated;
      _error = response.error ?? 'Erreur d\'inscription';
      notifyListeners();
      return false;
    }
  }

  // Connexion
  Future<bool> login({
    required String email,
    required String password,
  }) async {
    // Login called with credentials
    
    _status = AuthStatus.loading;
    _error = null;
    notifyListeners();
    // Status set to loading
    final response = await _apiService.login(
      email: email,
      password: password,
    );

    // ApiService response received

    if (response.isSuccess && response.data != null) {
      // Login successful, parsing user data
      try {
        final userData = response.data!['user'];
        // User data extracted from response
        if (userData != null) {
          _user = User.fromJson(userData);
          // User parsed successfully
          _status = AuthStatus.authenticated;
          _error = null;
          notifyListeners();
          // Status set to authenticated
          return true;
        } else {
          // User data is null in response
          _status = AuthStatus.unauthenticated;
          _error = 'Données utilisateur manquantes dans la réponse';
          notifyListeners();
          return false;
        }
      } catch (e, stackTrace) {
        // Error parsing user data
        _status = AuthStatus.unauthenticated;
        _error = 'Erreur de données utilisateur: $e';
        notifyListeners();
        return false;
      }
    } else {
      // Login failed
      _status = AuthStatus.unauthenticated;
      _error = response.error ?? 'Erreur de connexion';
      notifyListeners();
      // Status set to unauthenticated
      return false;
    }
  }

  // Déconnexion
  Future<void> logout() async {
    _status = AuthStatus.loading;
    notifyListeners();

    await _apiService.logout();
    
    _user = null;
    _status = AuthStatus.unauthenticated;
    _error = null;
    notifyListeners();
  }

  // Rafraîchir le profil utilisateur
  Future<void> refreshUser() async {
    if (_status != AuthStatus.authenticated) return;

    final response = await _apiService.getProfile();
    if (response.isSuccess && response.data != null) {
      try {
        final userData = response.data!['user'];
        if (userData != null) {
          _user = User.fromJson(userData);
          notifyListeners();
        }
      } catch (e) {
        // Error refreshing user data
      }
    }
  }

  // Effacer l'erreur
  void clearError() {
    _error = null;
    notifyListeners();
  }
}