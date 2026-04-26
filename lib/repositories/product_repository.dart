import 'package:sqflite/sqflite.dart';
import 'package:pos_app/models/index.dart';
import 'package:pos_app/services/database_service.dart';

class ProductRepository {
  final DatabaseService _databaseService;

  ProductRepository(this._databaseService);

  Future<List<Product>> getAllProducts() async {
    final db = await _databaseService.database;
    final maps = await db.query('products', orderBy: 'category, name');
    return List.generate(
      maps.length,
      (i) => Product.fromMap(maps[i]),
    );
  }

  Future<Product?> getProductById(int id) async {
    final db = await _databaseService.database;
    final maps = await db.query(
      'products',
      where: 'id = ?',
      whereArgs: [id],
    );

    if (maps.isEmpty) return null;
    return Product.fromMap(maps.first);
  }

  Future<List<Product>> getProductsByCategory(String category) async {
    final db = await _databaseService.database;
    final maps = await db.query(
      'products',
      where: 'category = ?',
      whereArgs: [category],
      orderBy: 'name',
    );
    return List.generate(
      maps.length,
      (i) => Product.fromMap(maps[i]),
    );
  }

  Future<List<String>> getCategories() async {
    final db = await _databaseService.database;
    final maps = await db.rawQuery(
      'SELECT DISTINCT category FROM products ORDER BY category',
    );
    return maps.map((m) => m['category'] as String).toList();
  }

  Future<int> insertProduct(Product product) async {
    final db = await _databaseService.database;
    return db.insert(
      'products',
      product.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<int> updateProduct(Product product) async {
    final db = await _databaseService.database;
    return db.update(
      'products',
      product.toMap(),
      where: 'id = ?',
      whereArgs: [product.id],
    );
  }

  Future<int> deleteProduct(int id) async {
    final db = await _databaseService.database;
    return db.delete(
      'products',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<int> updateStock(int productId, int newStock) async {
    final db = await _databaseService.database;
    return db.update(
      'products',
      {'stock': newStock},
      where: 'id = ?',
      whereArgs: [productId],
    );
  }

  Future<void> decreaseStock(int productId, int quantity) async {
    final product = await getProductById(productId);
    if (product != null) {
      final newStock = product.stock - quantity;
      await updateStock(productId, newStock);
    }
  }
}
