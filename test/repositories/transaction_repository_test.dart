import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:sqflite/sqflite.dart';
import 'package:pos_app/models/index.dart';
import 'package:pos_app/repositories/transaction_repository.dart';
import 'package:pos_app/services/database_service.dart';

class MockDatabase extends Mock implements Database {}

class MockDatabaseService extends Mock implements DatabaseService {}

class MockPosTransaction extends Mock implements PosTransaction {}

void main() {
  group('TransactionRepository Tests', () {
    late MockDatabaseService mockDatabaseService;
    late MockDatabase mockDatabase;
    late TransactionRepository transactionRepository;

    setUp(() {
      mockDatabaseService = MockDatabaseService();
      mockDatabase = MockDatabase();
      transactionRepository = TransactionRepository(mockDatabaseService);

      when(() => mockDatabaseService.database)
          .thenAnswer((_) async => mockDatabase);
    });

    test('getAllTransactions returns list of transactions', () async {
      final mockTransactions = [
        {
          'id': 1,
          'total_amount': 50000.0,
          'payment_method': 'Tunai',
          'timestamp': DateTime.now().toIso8601String(),
        },
      ];

      when(() => mockDatabase.query(
        'transactions',
        orderBy: any(named: 'orderBy'),
      )).thenAnswer((_) async => mockTransactions);

      when(() => mockDatabase.query(
        'transaction_items',
        where: any(named: 'where'),
        whereArgs: any(named: 'whereArgs'),
      )).thenAnswer((_) async => []);

      final result = await transactionRepository.getAllTransactions();

      expect(result, isA<List<PosTransaction>>());
      expect(result.length, 1);
    });

    test('getTransactionCount returns correct count', () async {
      when(() => mockDatabase.rawQuery(any()))
          .thenAnswer((_) async => [
        {'count': 5},
      ]);

      final result = await transactionRepository.getTransactionCount();

      expect(result, 5);
    });

    test('getTotalRevenue returns sum of all transactions', () async {
      when(() => mockDatabase.rawQuery(any()))
          .thenAnswer((_) async => [
        {'total': 250000},
      ]);

      final result = await transactionRepository.getTotalRevenue();

      expect(result, 250000.0);
    });

    test('getRevenueByPaymentMethod returns map of payment methods', () async {
      when(() => mockDatabase.rawQuery(any()))
          .thenAnswer((_) async => [
        {'payment_method': 'Tunai', 'total': 100000},
        {'payment_method': 'Kartu', 'total': 50000},
      ]);

      final result = await transactionRepository.getRevenueByPaymentMethod();

      expect(result, isA<Map<String, double>>());
      expect(result['Tunai'], 100000.0);
      expect(result['Kartu'], 50000.0);
    });

    test('getTopSellingProducts returns top products', () async {
      when(() => mockDatabase.rawQuery(any()))
          .thenAnswer((_) async => [
        {
          'product_name': 'Nasi Goreng',
          'total_quantity': 50,
          'total_revenue': 750000,
        },
      ]);

      final result = await transactionRepository.getTopSellingProducts();

      expect(result, isA<List<Map<String, dynamic>>>());
      expect(result.length, 1);
      expect(result.first['product_name'], 'Nasi Goreng');
    });
  });
}
