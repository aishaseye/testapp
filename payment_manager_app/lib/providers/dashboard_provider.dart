import 'package:flutter/foundation.dart';
import '../services/api_service.dart';

class DashboardData {
  final Map<String, dynamic> stats;
  final List<Map<String, dynamic>> recentPayments;
  final List<Map<String, dynamic>> monthlySpending;
  final List<Map<String, dynamic>> paymentTypeBreakdown;

  DashboardData({
    required this.stats,
    required this.recentPayments,
    required this.monthlySpending,
    required this.paymentTypeBreakdown,
  });

  factory DashboardData.fromJson(Map<String, dynamic> json) {
    return DashboardData(
      stats: json['stats'] ?? {},
      recentPayments: List<Map<String, dynamic>>.from(json['recent_payments'] ?? []),
      monthlySpending: List<Map<String, dynamic>>.from(json['monthly_spending'] ?? []),
      paymentTypeBreakdown: List<Map<String, dynamic>>.from(json['payment_type_breakdown'] ?? []),
    );
  }
}

class DashboardProvider with ChangeNotifier {
  final ApiService _apiService = ApiService();
  
  DashboardData? _dashboardData;
  bool _isLoading = false;
  String? _error;
  
  // Getters
  DashboardData? get dashboardData => _dashboardData;
  bool get isLoading => _isLoading;
  String? get error => _error;

  // Récupérer les données du dashboard
  Future<void> fetchDashboard() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    final response = await _apiService.getDashboard();
    
    _isLoading = false;
    
    if (response.isSuccess && response.data != null) {
      _dashboardData = DashboardData.fromJson(response.data!);
      _error = null;
    } else {
      _error = response.error ?? 'Erreur de chargement du dashboard';
    }
    
    notifyListeners();
  }

  // Rafraîchir les données
  Future<void> refresh() async {
    await fetchDashboard();
  }

  // Récupérer seulement le solde
  Future<String?> fetchBalance() async {
    final response = await _apiService.getBalance();
    if (response.isSuccess) {
      return response.data;
    } else {
      _error = response.error;
      notifyListeners();
      return null;
    }
  }

  // Effacer l'erreur
  void clearError() {
    _error = null;
    notifyListeners();
  }
}