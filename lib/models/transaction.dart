class PosTransaction {
  final int? id;
  final double totalAmount;
  final String paymentMethod;
  final DateTime timestamp;
  final List<TransactionItem> items;

  PosTransaction({
    this.id,
    required this.totalAmount,
    required this.paymentMethod,
    required this.timestamp,
    required this.items,
  });

  factory PosTransaction.fromMap(Map<String, dynamic> map) {
    return PosTransaction(
      id: map['id'] as int?,
      totalAmount: map['total_amount'] as double,
      paymentMethod: map['payment_method'] as String,
      timestamp: DateTime.parse(map['timestamp'] as String),
      items: [],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'total_amount': totalAmount,
      'payment_method': paymentMethod,
      'timestamp': timestamp.toIso8601String(),
    };
  }
}

class TransactionItem {
  final int? id;
  final int? transactionId;
  final int productId;
  final String productName;
  final int quantity;
  final double unitPrice;
  final double subtotal;

  TransactionItem({
    this.id,
    this.transactionId,
    required this.productId,
    required this.productName,
    required this.quantity,
    required this.unitPrice,
    required this.subtotal,
  });

  factory TransactionItem.fromMap(Map<String, dynamic> map) {
    return TransactionItem(
      id: map['id'] as int?,
      transactionId: map['transaction_id'] as int?,
      productId: map['product_id'] as int,
      productName: map['product_name'] as String,
      quantity: map['quantity'] as int,
      unitPrice: map['unit_price'] as double,
      subtotal: map['subtotal'] as double,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      if (transactionId != null) 'transaction_id': transactionId,
      'product_id': productId,
      'product_name': productName,
      'quantity': quantity,
      'unit_price': unitPrice,
      'subtotal': subtotal,
    };
  }
}
