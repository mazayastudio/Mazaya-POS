import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:sqflite/sqflite.dart';
import 'package:pos_app/models/index.dart';
import 'package:pos_app/repositories/product_repository.dart';
import 'package:pos_app/services/database_service.dart';

class MockDatabase extends Mock implements Database {}

class MockDatabaseService extends Mock implements DatabaseService {}

void main() {
  group('ProductRepository Tests', () {
    late MockDatabaseService mockDatabaseService;
    late MockDatabase mockDatabase;
    late ProductRepository productRepository;

    setUp(() {
      mockDatabaseService = MockDatabaseService();
      mockDatabase = MockDatabase();
      productRepository = ProductRepository(mockDatabaseService);

      when(() => mockDatabaseService.database)
          .thenAnswer((_) async => mockDatabase);
    });

    test('getAllProducts returns list of products', () async {
      final mockProducts = [
        {
          'id': 1,
          'name': 'Nasi Goreng',
          'price': 15000.0,
          'stock': 10,
          'category': 'Makanan',
          'created_at': DateTime.now().toIso8601String(),
        },
      ];

      when(() => mockDatabase.query('products', orderBy: 'category, name'))
          .thenAnswer((_) async => mockProducts);

      final result = await productRepository.getAllProducts();

      expect(result, isA<List<Product>>());
      expect(result.length, 1);
      expect(result.first.name, 'Nasi Goreng');
      verify(() => mockDatabase.query('products', orderBy: 'category, name')).called(1);
    });

    test('getProductById returns correct product', () async {
      final mockProduct = {
        'id': 1,
        'name': 'Kopi',
        'price': 5000.0,
        'stock': 50,
        'category': 'Minuman',
        'created_at': DateTime.now().toIso8601String(),
      };

      when(() => mockDatabase.query(
        'products',
        where: any(named: 'where'),
        whereArgs: any(named: 'whereArgs'),
      )).thenAnswer((_) async => [mockProduct]);

      final result = await productRepository.getProductById(1);

      expect(result, isNotNull);
      expect(result!.name, 'Kopi');
    });

    test('insertProduct adds product to database', () async {
      final product = Product(
        name: 'Mie Goreng',
        price: 12000,
        stock: 20,
        category: 'Makanan',
      );

      when(() => mockDatabase.insert(
        'products',
        any(),
        conflictAlgorithm: any(named: 'conflictAlgorithm'),
      )).thenAnswer((_) async => 1);

      final result = await productRepository.insertProduct(product);

      expect(result, 1);
      verify(() => mockDatabase.insert(
        'products',
        any(),
        conflictAlgorithm: ConflictAlgorithm.replace,
      )).called(1);
    });

    test('updateStock updates product stock', () async {
      when(() => mockDatabase.update(
        'products',
        any(),
        where: any(named: 'where'),
        whereArgs: any(named: 'whereArgs'),
      )).thenAnswer((_) async => 1);

      final result = await productRepository.updateStock(1, 15);

      expect(result, 1);
    });

    test('deleteProduct removes product from database', () async {
      when(() => mockDatabase.delete(
        'products',
        where: any(named: 'where'),
        whereArgs: any(named: 'whereArgs'),
      )).thenAnswer((_) async => 1);

      final result = await productRepository.deleteProduct(1);

      expect(result, 1);
    });
  });
}
