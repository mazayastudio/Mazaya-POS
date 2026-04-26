import 'dart:io';
import 'package:csv/csv.dart';
import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart';
import 'package:pos_app/repositories/product_repository.dart';
import 'package:pos_app/repositories/transaction_repository.dart';

class CsvService {
  final ProductRepository _productRepository;
  final TransactionRepository _transactionRepository;

  CsvService(this._productRepository, this._transactionRepository);

  Future<String> exportProducts() async {
    try {
      final products = await _productRepository.getAllProducts();
      final csvDir = await _getCsvDirectory();
      final timestamp = DateTime.now().millisecondsSinceEpoch;
      final csvFile = File(
        join(csvDir.path, 'products_$timestamp.csv'),
      );

      final rows = <List<String>>[
        ['ID', 'Nama Produk', 'Harga', 'Stok', 'Kategori', 'Tanggal Dibuat'],
      ];

      for (final product in products) {
        rows.add([
          product.id.toString(),
          product.name,
          product.price.toStringAsFixed(2),
          product.stock.toString(),
          product.category,
          DateFormat('yyyy-MM-dd HH:mm:ss').format(product.createdAt ?? DateTime.now()),
        ]);
      }

      final csvContent = const ListToCsvConverter().convert(rows);
      await csvFile.writeAsString(csvContent);
      return csvFile.path;
    } catch (e) {
      throw Exception('Failed to export products: $e');
    }
  }

  Future<String> exportTransactions({
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    try {
      final transactions = startDate != null && endDate != null
          ? await _transactionRepository.getTransactionsByDateRange(startDate, endDate)
          : await _transactionRepository.getAllTransactions();

      final csvDir = await _getCsvDirectory();
      final timestamp = DateTime.now().millisecondsSinceEpoch;
      final csvFile = File(
        join(csvDir.path, 'transactions_$timestamp.csv'),
      );

      final rows = <List<String>>[
        ['ID Transaksi', 'Total', 'Metode Pembayaran', 'Tanggal Waktu', 'Jumlah Item'],
      ];

      for (final transaction in transactions) {
        rows.add([
          transaction.id.toString(),
          transaction.totalAmount.toStringAsFixed(2),
          transaction.paymentMethod,
          DateFormat('yyyy-MM-dd HH:mm:ss').format(transaction.timestamp),
          transaction.items.length.toString(),
        ]);
      }

      final csvContent = const ListToCsvConverter().convert(rows);
      await csvFile.writeAsString(csvContent);
      return csvFile.path;
    } catch (e) {
      throw Exception('Failed to export transactions: $e');
    }
  }

  Future<String> exportTransactionDetails({
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    try {
      final transactions = startDate != null && endDate != null
          ? await _transactionRepository.getTransactionsByDateRange(startDate, endDate)
          : await _transactionRepository.getAllTransactions();

      final csvDir = await _getCsvDirectory();
      final timestamp = DateTime.now().millisecondsSinceEpoch;
      final csvFile = File(
        join(csvDir.path, 'transaction_details_$timestamp.csv'),
      );

      final rows = <List<String>>[
        ['ID Transaksi', 'Nama Produk', 'Jumlah', 'Harga Satuan', 'Subtotal', 'Tanggal'],
      ];

      for (final transaction in transactions) {
        for (final item in transaction.items) {
          rows.add([
            transaction.id.toString(),
            item.productName,
            item.quantity.toString(),
            item.unitPrice.toStringAsFixed(2),
            item.subtotal.toStringAsFixed(2),
            DateFormat('yyyy-MM-dd HH:mm:ss').format(transaction.timestamp),
          ]);
        }
      }

      final csvContent = const ListToCsvConverter().convert(rows);
      await csvFile.writeAsString(csvContent);
      return csvFile.path;
    } catch (e) {
      throw Exception('Failed to export transaction details: $e');
    }
  }

  Future<Directory> _getCsvDirectory() async {
    final directory = await getApplicationDocumentsDirectory();
    final csvDir = Directory('${directory.path}/pos_app_exports');
    if (!csvDir.existsSync()) {
      await csvDir.create(recursive: true);
    }
    return csvDir;
  }
}
