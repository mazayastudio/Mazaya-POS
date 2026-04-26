import 'package:flutter/foundation.dart';
import 'package:pos_app/models/index.dart';
import 'package:pos_app/repositories/transaction_repository.dart';
import 'package:pos_app/repositories/product_repository.dart';

class TransactionProvider extends ChangeNotifier {
  final TransactionRepository _repository;
  final ProductRepository _productRepository;

  TransactionProvider(this._repository, this._productRepository);

  List<TransactionItem> _currentCart = [];
  List<PosTransaction> _transactions = [];
  bool _isLoading = false;
  String? _error;
  double _totalRevenue = 0;

  List<TransactionItem> get currentCart => _currentCart;
  List<PosTransaction> get transactions => _transactions;
  bool get isLoading => _isLoading;
  String? get error => _error;
  double get totalRevenue => _totalRevenue;
  double get cartTotal => _currentCart.fold(0, (sum, item) => sum + item.subtotal);

  void addToCart(Product product, int quantity) {
    try {
      final productId = product.id ?? 0;
      final existingItemIndex = _currentCart.indexWhere((item) => item.productId == productId);

      if (existingItemIndex != -1) {
        final existingItem = _currentCart[existingItemIndex];
        _currentCart[existingItemIndex] = TransactionItem(
          id: existingItem.id,
          transactionId: existingItem.transactionId,
          productId: productId,
          productName: product.name,
          quantity: existingItem.quantity + quantity,
          unitPrice: product.price,
          subtotal: (existingItem.quantity + quantity) * product.price,
        );
      } else {
        _currentCart.add(
          TransactionItem(
            productId: productId,
            productName: product.name,
            quantity: quantity,
            unitPrice: product.price,
            subtotal: quantity * product.price,
          ),
        );
      }
      _error = null;
    } catch (e) {
      _error = e.toString();
    }
    notifyListeners();
  }

  void removeFromCart(int productId) {
    _currentCart.removeWhere((item) => item.productId == productId);
    _error = null;
    notifyListeners();
  }

  void updateCartItemQuantity(int productId, int quantity) {
    final itemIndex = _currentCart.indexWhere((item) => item.productId == productId);
    if (itemIndex != -1) {
      final item = _currentCart[itemIndex];
      _currentCart[itemIndex] = TransactionItem(
        id: item.id,
        transactionId: item.transactionId,
        productId: item.productId,
        productName: item.productName,
        quantity: quantity,
        unitPrice: item.unitPrice,
        subtotal: quantity * item.unitPrice,
      );
    }
    notifyListeners();
  }

  void clearCart() {
    _currentCart = [];
    _error = null;
    notifyListeners();
  }

  Future<void> checkout(String paymentMethod) async {
    if (_currentCart.isEmpty) {
      _error = 'Keranjang kosong';
      notifyListeners();
      return;
    }

    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final transaction = PosTransaction(
        totalAmount: cartTotal,
        paymentMethod: paymentMethod,
        timestamp: DateTime.now(),
        items: _currentCart,
      );

      await _repository.createTransaction(transaction);

      for (final item in _currentCart) {
        await _productRepository.decreaseStock(item.productId, item.quantity);
      }

      _currentCart = [];
      await loadTransactions();
      _error = null;
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadTransactions() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _transactions = await _repository.getAllTransactions();
      _totalRevenue = await _repository.getTotalRevenue();
      _error = null;
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<List<PosTransaction>> getTransactionsByDateRange(
    DateTime startDate,
    DateTime endDate,
  ) async {
    try {
      return await _repository.getTransactionsByDateRange(startDate, endDate);
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return [];
    }
  }

  Future<Map<String, double>> getRevenueByPaymentMethod() async {
    try {
      return await _repository.getRevenueByPaymentMethod();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return {};
    }
  }

  Future<List<Map<String, dynamic>>> getTopSellingProducts() async {
    try {
      return await _repository.getTopSellingProducts();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return [];
    }
  }
}
