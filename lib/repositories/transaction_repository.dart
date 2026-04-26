import 'package:sqflite/sqflite.dart' as sql;
import 'package:pos_app/models/index.dart';
import 'package:pos_app/services/database_service.dart';

class TransactionRepository {
  final DatabaseService _databaseService;

  TransactionRepository(this._databaseService);

  Future<int> createTransaction(PosTransaction transaction) async {
    final db = await _databaseService.database;
    final txnId = await db.transaction<int>((txn) async {
      final transactionId = await txn.insert(
        'transactions',
        transaction.toMap(),
      );

      for (final item in transaction.items) {
        await txn.insert(
          'transaction_items',
          {
            'transaction_id': transactionId,
            'product_id': item.productId,
            'product_name': item.productName,
            'quantity': item.quantity,
            'unit_price': item.unitPrice,
            'subtotal': item.subtotal,
          },
        );
      }

      return transactionId;
    });
    return txnId;
  }

  Future<PosTransaction?> getTransactionById(int id) async {
    final db = await _databaseService.database;
    final maps = await db.query(
      'transactions',
      where: 'id = ?',
      whereArgs: [id],
    );

    if (maps.isEmpty) return null;

    final transaction = PosTransaction.fromMap(maps.first);
    final itemMaps = await db.query(
      'transaction_items',
      where: 'transaction_id = ?',
      whereArgs: [id],
    );

    final items = itemMaps.map((m) => TransactionItem.fromMap(m)).toList();
    return PosTransaction(
      id: transaction.id,
      totalAmount: transaction.totalAmount,
      paymentMethod: transaction.paymentMethod,
      timestamp: transaction.timestamp,
      items: items,
    );
  }

  Future<List<PosTransaction>> getAllTransactions() async {
    final db = await _databaseService.database;
    final maps = await db.query(
      'transactions',
      orderBy: 'timestamp DESC',
    );

    final transactions = <PosTransaction>[];
    for (final map in maps) {
      final transaction = PosTransaction.fromMap(map);
      final itemMaps = await db.query(
        'transaction_items',
        where: 'transaction_id = ?',
        whereArgs: [transaction.id],
      );
      final items = itemMaps.map((m) => TransactionItem.fromMap(m)).toList();

      transactions.add(
        PosTransaction(
          id: transaction.id,
          totalAmount: transaction.totalAmount,
          paymentMethod: transaction.paymentMethod,
          timestamp: transaction.timestamp,
          items: items,
        ),
      );
    }
    return transactions;
  }

  Future<List<PosTransaction>> getTransactionsByDateRange(
    DateTime startDate,
    DateTime endDate,
  ) async {
    final db = await _databaseService.database;
    final maps = await db.query(
      'transactions',
      where:
          'timestamp >= ? AND timestamp < ?',
      whereArgs: [
        startDate.toIso8601String(),
        endDate.add(Duration(days: 1)).toIso8601String(),
      ],
      orderBy: 'timestamp DESC',
    );

    final transactions = <PosTransaction>[];
    for (final map in maps) {
      final transaction = PosTransaction.fromMap(map);
      final itemMaps = await db.query(
        'transaction_items',
        where: 'transaction_id = ?',
        whereArgs: [transaction.id],
      );
      final items = itemMaps.map((m) => TransactionItem.fromMap(m)).toList();

      transactions.add(
        PosTransaction(
          id: transaction.id,
          totalAmount: transaction.totalAmount,
          paymentMethod: transaction.paymentMethod,
          timestamp: transaction.timestamp,
          items: items,
        ),
      );
    }
    return transactions;
  }

  Future<int> getTransactionCount() async {
    final db = await _databaseService.database;
    final result =
        await db.rawQuery('SELECT COUNT(*) as count FROM transactions');
    return (result.isNotEmpty && result.first['count'] != null)
        ? (result.first['count'] as int)
        : 0;
  }

  Future<double> getTotalRevenue() async {
    final db = await _databaseService.database;
    final result = await db.rawQuery(
      'SELECT SUM(total_amount) as total FROM transactions',
    );
    if (result.isNotEmpty && result.first['total'] != null) {
      return (result.first['total'] as num).toDouble();
    }
    return 0.0;
  }

  Future<double> getTotalRevenueByDateRange(
    DateTime startDate,
    DateTime endDate,
  ) async {
    final db = await _databaseService.database;
    final result = await db.rawQuery(
      'SELECT SUM(total_amount) as total FROM transactions WHERE timestamp >= ? AND timestamp < ?',
      [
        startDate.toIso8601String(),
        endDate.add(Duration(days: 1)).toIso8601String(),
      ],
    );
    if (result.isNotEmpty && result.first['total'] != null) {
      return (result.first['total'] as num).toDouble();
    }
    return 0.0;
  }

  Future<Map<String, double>> getRevenueByPaymentMethod() async {
    final db = await _databaseService.database;
    final result = await db.rawQuery(
      'SELECT payment_method, SUM(total_amount) as total FROM transactions GROUP BY payment_method',
    );
    final map = <String, double>{};
    for (final row in result) {
      map[row['payment_method'] as String] =
          ((row['total'] as num?) ?? 0).toDouble();
    }
    return map;
  }

  Future<List<Map<String, dynamic>>> getTopSellingProducts() async {
    final db = await _databaseService.database;
    final result = await db.rawQuery(
      '''SELECT product_name, SUM(quantity) as total_quantity, SUM(subtotal) as total_revenue
         FROM transaction_items
         GROUP BY product_id, product_name
         ORDER BY total_quantity DESC
         LIMIT 10''',
    );
    return result;
  }
}
