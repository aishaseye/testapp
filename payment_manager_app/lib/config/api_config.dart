class ApiConfig {
  // ============ CONFIGURATION BASE ============
  
  // URL de base selon l'environnement
  static const String _baseUrlDev = 'http://10.0.2.2:8000/api'; // Android Emulator 
  static const String _baseUrlDevIOS = 'http://localhost:8000/api'; // iOS Simulator
  static const String _baseUrlProd = 'https://your-production-domain.com/api';

  
  // Environnement actuel (dev, staging, prod)
  static const String environment = String.fromEnvironment('ENV', defaultValue: 'dev');
  
  // URL de base selon l'environnement
  static String get baseUrl {
    switch (environment) {
      case 'prod':
      
      case 'production':
        return _baseUrlProd;
      case 'staging':
        return _baseUrlProd; 
      case 'dev':
      case 'development':
      default:
        return _baseUrlDev;
    }
  }

  // ============ TIMEOUTS ============
  
  static const Duration connectTimeout = Duration(seconds: 60);
  static const Duration receiveTimeout = Duration(seconds: 30);
  static const Duration sendTimeout = Duration(seconds: 30);

  // ============ HEADERS ============
  
  static const Map<String, String> defaultHeaders = {
    'Content-Type': 'application/json',
    'Accept': 'application/json',
  };

  // ============ ENDPOINTS AUTHENTIFICATION ============
  
  static const String authRegister = '/auth/register';
  static const String authLogin = '/auth/login';
  static const String authLogout = '/auth/logout';
  static const String authMe = '/auth/me';
  static const String authRefresh = '/auth/refresh';

  // ============ ENDPOINTS DASHBOARD ============
  
  static const String dashboard = '/dashboard';
  static const String dashboardBalance = '/dashboard/balance';

  // ============ ENDPOINTS PAIEMENTS ============
  
  static const String payments = '/payments';
  static String paymentById(int id) => '/payments/$id';
  static String cancelPayment(int id) => '/payments/$id/cancel';

  // ============ ENDPOINTS TYPES DE PAIEMENT ============
  
  static const String paymentTypes = '/payment-types';
  static String paymentTypeById(int id) => '/payment-types/$id';

  // ============ ENDPOINTS UTILITAIRES ============
  
  static const String health = '/health';

  // ============ PARAMETRES DE REQUETE COMMUNS ============
  
  // Pagination par défaut
  static const int defaultPerPage = 15;
  static const int maxPerPage = 100;

  // ============ CODES DE REPONSE ============
  
  static const int successCode = 200;
  static const int createdCode = 201;
  static const int unauthorizedCode = 401;
  static const int forbiddenCode = 403;
  static const int notFoundCode = 404;
  static const int validationErrorCode = 422;
  static const int serverErrorCode = 500;

  // ============ MESSAGES D'ERREUR ============
  
  static const Map<int, String> errorMessages = {
    400: 'Requête invalide',
    401: 'Session expirée, veuillez vous reconnecter',
    403: 'Accès refusé',
    404: 'Ressource non trouvée',
    422: 'Données invalides',
    500: 'Erreur serveur',
    502: 'Service temporairement indisponible',
    503: 'Service en maintenance',
  };

  // ============ CONFIGURATION DE DEBUG ============
  
  static const bool enableApiLogs = true; // true en dev, false en prod
  static const bool enableDetailedLogs = true;

  // ============ CONFIGURATION FILES ============
  
  static const List<String> allowedImageExtensions = ['jpg', 'jpeg', 'png', 'gif'];
  static const List<String> allowedDocumentExtensions = ['pdf', 'doc', 'docx'];
  static const int maxFileSize = 5 * 1024 * 1024; // 5MB en bytes

  // ============ METHODES UTILITAIRES ============
  
  // URL complète pour un endpoint
  static String fullUrl(String endpoint) => baseUrl + endpoint;

  // Vérifier si on est en développement
  static bool get isDevelopment => environment == 'dev' || environment == 'development';
  
  // Vérifier si on est en production
  static bool get isProduction => environment == 'prod' || environment == 'production';

  // Message d'erreur par code HTTP
  static String getErrorMessage(int statusCode) {
    return errorMessages[statusCode] ?? 'Erreur inconnue ($statusCode)';
  }

  // Construire les paramètres de pagination
  static Map<String, dynamic> paginationParams({
    int page = 1,
    int perPage = defaultPerPage,
  }) {
    return {
      'page': page,
      'per_page': perPage.clamp(1, maxPerPage),
    };
  }

  // Construire les paramètres de filtre pour les paiements
  static Map<String, dynamic> paymentFilterParams({
    int page = 1,
    int perPage = defaultPerPage,
    String? status,
    int? paymentTypeId,
    String? startDate,
    String? endDate,
    int? month,
    int? year,
    String? search,
  }) {
    final params = paginationParams(page: page, perPage: perPage);
    
    if (status != null && status.isNotEmpty) params['status'] = status;
    if (paymentTypeId != null) params['payment_type_id'] = paymentTypeId;
    if (startDate != null && startDate.isNotEmpty) params['start_date'] = startDate;
    if (endDate != null && endDate.isNotEmpty) params['end_date'] = endDate;
    if (month != null) params['month'] = month;
    if (year != null) params['year'] = year;
    if (search != null && search.isNotEmpty) params['search'] = search;
    
    return params;
  }

  // ============ CONFIGURATION DE L'APP ============
  
  static const String appName = 'Payment Manager';
  static const String appVersion = '1.0.0';
  
  // Clés pour SharedPreferences
  static const String tokenKey = 'jwt_token';
  static const String userKey = 'user_data';
  static const String themeKey = 'theme_mode';
  static const String languageKey = 'language';

  // ============ CONFIGURATION CURRENCIES ============
  
  static const String defaultCurrency = 'FCFA';
  static const String currencySymbol = 'FCFA';
  static const String locale = 'fr_FR';
}