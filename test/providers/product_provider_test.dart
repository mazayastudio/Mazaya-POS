import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:pos_app/models/index.dart';
import 'package:pos_app/providers/product_provider.dart';
import 'package:pos_app/repositories/product_repository.dart';

class MockProductRepository extends Mock implements ProductRepository {}

class FakeProduct extends Fake implements Product {}

void main() {
  setUpAll(() {
    registerFallbackValue(FakeProduct());
  });

  group('ProductProvider Tests', () {
    late MockProductRepository mockRepository;
    late ProductProvider productProvider;

    setUp(() {
      mockRepository = MockProductRepository();
      productProvider = ProductProvider(mockRepository);
    });

    test('loadProducts fetches all products', () async {
      final mockProducts = [
        Product(
          id: 1,
          name: 'Nasi Goreng',
          price: 15000,
          stock: 10,
          category: 'Makanan',
        ),
      ];

      when(() => mockRepository.getAllProducts())
          .thenAnswer((_) async => mockProducts);
      when(() => mockRepository.getCategories())
          .thenAnswer((_) async => ['Makanan']);

      await productProvider.loadProducts();

      expect(productProvider.products.length, 1);
      expect(productProvider.products.first.name, 'Nasi Goreng');
      expect(productProvider.categories.length, 1);
    });

    test('addProduct adds new product', () async {
      final newProduct = Product(
        name: 'Kopi',
        price: 5000,
        stock: 50,
        category: 'Minuman',
      );

      when(() => mockRepository.insertProduct(any()))
          .thenAnswer((_) async => 1);
      when(() => mockRepository.getAllProducts())
          .thenAnswer((_) async => [newProduct]);
      when(() => mockRepository.getCategories())
          .thenAnswer((_) async => ['Minuman']);

      await productProvider.addProduct(newProduct);

      expect(productProvider.products.length, 1);
      expect(productProvider.error, isNull);
    });

    test('deleteProduct removes product', () async {
      when(() => mockRepository.deleteProduct(any()))
          .thenAnswer((_) async => 1);
      when(() => mockRepository.getAllProducts())
          .thenAnswer((_) async => []);
      when(() => mockRepository.getCategories())
          .thenAnswer((_) async => []);

      await productProvider.deleteProduct(1);

      expect(productProvider.products.isEmpty, true);
    });
  });
}
