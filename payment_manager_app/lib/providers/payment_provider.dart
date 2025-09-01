import 'package:flutter/foundation.dart';
import '../services/api_service.dart';
import '../shared/models/payment_model.dart';

class PaymentListData {
  final List<Payment> payments;
  final int currentPage;
  final int totalPages;
  final int totalCount;
  final int perPage;

  PaymentListData({
    required this.payments,
    required this.currentPage,
    required this.totalPages,
    required this.totalCount,
    required this.perPage,
  });

  factory PaymentListData.fromJson(Map<String, dynamic> json) {
    try {
      return PaymentListData(
        payments: (json['data'] as List)
            .map((payment) {
              // Processing payment
              return Payment.fromJson(payment);
            })
            .toList(),
        currentPage: json['current_page'] ?? 1,
        totalPages: json['last_page'] ?? 1,
        totalCount: json['total'] ?? 0,
        perPage: json['per_page'] ?? 15,
      );
    } catch (e, stackTrace) {
      // Error parsing PaymentListData
      rethrow;
    }
  }
}

class PaymentProvider with ChangeNotifier {
  final ApiService _apiService = ApiService();
  
  PaymentListData? _paymentListData;
  List<PaymentType> _paymentTypes = [];
  bool _isLoading = false;
  bool _isLoadingTypes = false;
  String? _error;
  
  // Filtres actuels
  int _currentPage = 1;
  String? _statusFilter;
  int? _paymentTypeFilter;
  String? _startDateFilter;
  String? _endDateFilter;
  int? _monthFilter;
  int? _yearFilter;
  String? _searchFilter;
  
  // Getters
  PaymentListData? get paymentListData => _paymentListData;
  List<Payment> get payments => _paymentListData?.payments ?? [];
  List<PaymentType> get paymentTypes => _paymentTypes;
  bool get isLoading => _isLoading;
  bool get isLoadingTypes => _isLoadingTypes;
  String? get error => _error;
  int get currentPage => _currentPage;
  bool get hasMorePages => _paymentListData != null && _currentPage < _paymentListData!.totalPages;
  
  // Getters pour les filtres
  String? get statusFilter => _statusFilter;
  int? get paymentTypeFilter => _paymentTypeFilter;
  String? get startDateFilter => _startDateFilter;
  String? get endDateFilter => _endDateFilter;
  int? get monthFilter => _monthFilter;
  int? get yearFilter => _yearFilter;
  String? get searchFilter => _searchFilter;

  // Récupérer la liste des paiements
  Future<void> fetchPayments({
    bool refresh = false,
    int? page,
    String? status,
    int? paymentTypeId,
    String? startDate,
    String? endDate,
    int? month,
    int? year,
    String? search,
  }) async {
    if (refresh) {
      _currentPage = 1;
      _paymentListData = null;
    }
    
    // Mettre à jour les filtres
    if (page != null) _currentPage = page;
    if (status != null) _statusFilter = status;
    if (paymentTypeId != null) _paymentTypeFilter = paymentTypeId;
    if (startDate != null) _startDateFilter = startDate;
    if (endDate != null) _endDateFilter = endDate;
    if (month != null) _monthFilter = month;
    if (year != null) _yearFilter = year;
    if (search != null) _searchFilter = search;

    _isLoading = true;
    _error = null;
    notifyListeners();

    final response = await _apiService.getPayments(
      page: _currentPage,
      status: _statusFilter,
      paymentTypeId: _paymentTypeFilter,
      startDate: _startDateFilter,
      endDate: _endDateFilter,
      month: _monthFilter,
      year: _yearFilter,
      search: _searchFilter,
    );
    
    _isLoading = false;
    
    if (response.isSuccess && response.data != null) {
      _paymentListData = PaymentListData.fromJson(response.data!);
      _error = null;
    } else {
      _error = response.error ?? 'Erreur de chargement des paiements';
    }
    
    notifyListeners();
  }

  // Charger la page suivante
  Future<void> loadNextPage() async {
    if (hasMorePages && !_isLoading) {
      await fetchPayments(page: _currentPage + 1);
    }
  }

  // Récupérer un paiement spécifique
  Future<Payment?> fetchPayment(int paymentId) async {
    final response = await _apiService.getPayment(paymentId);
    if (response.isSuccess && response.data != null) {
      return Payment.fromJson(response.data!);
    } else {
      _error = response.error;
      notifyListeners();
      return null;
    }
  }

  // Créer un nouveau paiement
  Future<bool> createPayment({
    required int paymentTypeId,
    required String description,
    required double amount,
    String? attachmentPath,
    Map<String, dynamic>? metadata,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    final response = await _apiService.createPayment(
      paymentTypeId: paymentTypeId,
      description: description,
      amount: amount,
      attachmentPath: attachmentPath,
      metadata: metadata,
    );

    _isLoading = false;
    
    if (response.isSuccess) {
      _error = null;
      // Rafraîchir la liste après création
      await fetchPayments(refresh: true);
      return true;
    } else {
      _error = response.error ?? 'Erreur de création du paiement';
      notifyListeners();
      return false;
    }
  }

  // Annuler un paiement
  Future<bool> cancelPayment(int paymentId) async {
    final response = await _apiService.cancelPayment(paymentId);
    
    if (response.isSuccess) {
      // Rafraîchir la liste après annulation
      await fetchPayments();
      return true;
    } else {
      _error = response.error ?? 'Erreur d\'annulation du paiement';
      notifyListeners();
      return false;
    }
  }

  // Récupérer les types de paiement
  Future<void> fetchPaymentTypes() async {
    _isLoadingTypes = true;
    notifyListeners();

    final response = await _apiService.getPaymentTypes();
    
    _isLoadingTypes = false;
    
    if (response.isSuccess && response.data != null) {
      try {
        _paymentTypes = response.data!.map((type) {
          // Processing payment type
          return PaymentType.fromJson(type);
        }).toList();
        // Successfully parsed payment types
      } catch (e, stackTrace) {
        // Error parsing payment types
        _error = 'Erreur de parsing des types de paiement: $e';
      }
    } else {
      _error = response.error ?? 'Erreur de chargement des types de paiement';
    }
    
    notifyListeners();
  }

  // Réinitialiser les filtres
  void clearFilters() {
    _statusFilter = null;
    _paymentTypeFilter = null;
    _startDateFilter = null;
    _endDateFilter = null;
    _monthFilter = null;
    _yearFilter = null;
    _searchFilter = null;
    _currentPage = 1;
    fetchPayments(refresh: true);
  }

  // Effacer l'erreur
  void clearError() {
    _error = null;
    notifyListeners();
  }

  // Rafraîchir les données
  Future<void> refresh() async {
    await fetchPayments(refresh: true);
  }
}