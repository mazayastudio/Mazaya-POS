import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:pos_app/models/index.dart';
import 'package:pos_app/providers/transaction_provider.dart';
import 'package:pos_app/repositories/transaction_repository.dart';
import 'package:pos_app/repositories/product_repository.dart';

class MockTransactionRepository extends Mock implements TransactionRepository {}

class MockProductRepository extends Mock implements ProductRepository {}

void main() {
  group('TransactionProvider Tests', () {
    late MockTransactionRepository mockTransactionRepository;
    late MockProductRepository mockProductRepository;
    late TransactionProvider transactionProvider;

    setUp(() {
      mockTransactionRepository = MockTransactionRepository();
      mockProductRepository = MockProductRepository();
      transactionProvider = TransactionProvider(
        mockTransactionRepository,
        mockProductRepository,
      );
    });

    test('addToCart adds product to cart', () {
      final product = Product(
        id: 1,
        name: 'Nasi Goreng',
        price: 15000,
        stock: 10,
        category: 'Makanan',
      );

      transactionProvider.addToCart(product, 2);

      expect(transactionProvider.currentCart.length, 1);
      expect(transactionProvider.currentCart.first.quantity, 2);
      expect(transactionProvider.cartTotal, 30000);
    });

    test('removeFromCart removes product from cart', () {
      final product = Product(
        id: 1,
        name: 'Nasi Goreng',
        price: 15000,
        stock: 10,
        category: 'Makanan',
      );

      transactionProvider.addToCart(product, 2);
      expect(transactionProvider.currentCart.length, 1);

      transactionProvider.removeFromCart(1);

      expect(transactionProvider.currentCart.isEmpty, true);
    });

    test('updateCartItemQuantity updates quantity', () {
      final product = Product(
        id: 1,
        name: 'Nasi Goreng',
        price: 15000,
        stock: 10,
        category: 'Makanan',
      );

      transactionProvider.addToCart(product, 2);
      transactionProvider.updateCartItemQuantity(1, 5);

      expect(transactionProvider.currentCart.first.quantity, 5);
      expect(transactionProvider.cartTotal, 75000);
    });

    test('clearCart empties the cart', () {
      final product = Product(
        id: 1,
        name: 'Nasi Goreng',
        price: 15000,
        stock: 10,
        category: 'Makanan',
      );

      transactionProvider.addToCart(product, 2);
      transactionProvider.clearCart();

      expect(transactionProvider.currentCart.isEmpty, true);
    });

    test('cartTotal calculates correctly', () {
      final product1 = Product(
        id: 1,
        name: 'Nasi Goreng',
        price: 15000,
        stock: 10,
        category: 'Makanan',
      );
      final product2 = Product(
        id: 2,
        name: 'Kopi',
        price: 5000,
        stock: 50,
        category: 'Minuman',
      );

      transactionProvider.addToCart(product1, 2);
      transactionProvider.addToCart(product2, 3);

      expect(transactionProvider.cartTotal, 45000);
    });

    test('loadTransactions fetches all transactions', () async {
      final mockTransactions = <PosTransaction>[];

      when(() => mockTransactionRepository.getAllTransactions())
          .thenAnswer((_) async => mockTransactions);
      when(() => mockTransactionRepository.getTotalRevenue())
          .thenAnswer((_) async => 0.0);

      await transactionProvider.loadTransactions();

      expect(transactionProvider.transactions, mockTransactions);
    });
  });
}
