import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:pos_app/providers/product_provider.dart';
import 'package:pos_app/providers/transaction_provider.dart';
import 'package:pos_app/models/index.dart';

class POSScreen extends StatefulWidget {
  const POSScreen({Key? key}) : super(key: key);

  @override
  State<POSScreen> createState() => _POSScreenState();
}

class _POSScreenState extends State<POSScreen> {
  String _selectedCategory = '';
  int _selectedQuantity = 1;

  @override
  void initState() {
    super.initState();
    context.read<ProductProvider>().loadProducts();
  }

  @override
  Widget build(BuildContext context) {
    final isMobile = MediaQuery.of(context).size.width < 600;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Transaksi Penjualan'),
        elevation: 0,
      ),
      body: isMobile ? _buildMobileLayout() : _buildTabletLayout(),
    );
  }

  Widget _buildMobileLayout() {
    return DefaultTabController(
      length: 2,
      child: Column(
        children: [
          TabBar(
            tabs: const [
              Tab(text: 'Produk'),
              Tab(text: 'Keranjang'),
            ],
          ),
          Expanded(
            child: TabBarView(
              children: [
                _buildProductsList(),
                _buildCart(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTabletLayout() {
    return Row(
      children: [
        Expanded(
          flex: 2,
          child: _buildProductsList(),
        ),
        Expanded(
          flex: 1,
          child: _buildCart(),
        ),
      ],
    );
  }

  Widget _buildProductsList() {
    return Consumer<ProductProvider>(
      builder: (context, productProvider, _) {
        if (productProvider.isLoading) {
          return const Center(child: CircularProgressIndicator());
        }

        return Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(12),
              child: _buildCategoryFilter(productProvider),
            ),
            Expanded(
              child: _buildProductsGrid(productProvider),
            ),
          ],
        );
      },
    );
  }

  Widget _buildCategoryFilter(ProductProvider productProvider) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          FilterChip(
            label: const Text('Semua'),
            selected: _selectedCategory.isEmpty,
            onSelected: (selected) {
              setState(() {
                _selectedCategory = '';
              });
            },
          ),
          const SizedBox(width: 8),
          ...productProvider.categories.map(
            (category) => Padding(
              padding: const EdgeInsets.only(right: 8),
              child: FilterChip(
                label: Text(category),
                selected: _selectedCategory == category,
                onSelected: (selected) {
                  setState(() {
                    _selectedCategory = selected ? category : '';
                  });
                },
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProductsGrid(ProductProvider productProvider) {
    final products = _selectedCategory.isEmpty
        ? productProvider.products
        : productProvider.getProductsByCategory(_selectedCategory);

    return GridView.builder(
      padding: const EdgeInsets.all(12),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: MediaQuery.of(context).size.width < 600 ? 2 : 3,
        mainAxisSpacing: 12,
        crossAxisSpacing: 12,
        childAspectRatio: 0.75,
      ),
      itemCount: products.length,
      itemBuilder: (context, index) {
        final product = products[index];
        final isOutOfStock = product.stock <= 0;

        return GestureDetector(
          onTap: isOutOfStock
              ? null
              : () => _showAddToCartDialog(product),
          child: Container(
            decoration: BoxDecoration(
              border: Border.all(
                color: isOutOfStock ? Colors.grey[300]! : Colors.blue[300]!,
              ),
              borderRadius: BorderRadius.circular(8),
              color: isOutOfStock ? Colors.grey[100] : Colors.white,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Container(
                    color: Colors.blue[50],
                    child: Center(
                      child: Icon(
                        Icons.fastfood,
                        size: 48,
                        color: isOutOfStock ? Colors.grey[400] : Colors.blue,
                      ),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        product.name,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Rp ${product.price.toStringAsFixed(0)}',
                        style: TextStyle(
                          color: Colors.green[700],
                          fontWeight: FontWeight.bold,
                          fontSize: 11,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Stok: ${product.stock}',
                        style: TextStyle(
                          color: product.stock < 10 ? Colors.orange : Colors.grey[600],
                          fontSize: 10,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showAddToCartDialog(Product product) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(product.name),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Harga: Rp ${product.price.toStringAsFixed(0)}'),
            const SizedBox(height: 16),
            Row(
              children: [
                const Text('Jumlah:'),
                const SizedBox(width: 12),
                Expanded(
                  child: TextField(
                    keyboardType: TextInputType.number,
                    onChanged: (value) {
                      setState(() {
                        _selectedQuantity = int.tryParse(value) ?? 1;
                      });
                    },
                    decoration: InputDecoration(
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(4),
                      ),
                      hintText: '1',
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () {
              context
                  .read<TransactionProvider>()
                  .addToCart(product, _selectedQuantity);
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Ditambahkan ke keranjang')),
              );
            },
            child: const Text('Tambah'),
          ),
        ],
      ),
    );
  }

  Widget _buildCart() {
    return Consumer<TransactionProvider>(
      builder: (context, transactionProvider, _) {
        return Column(
          children: [
            Expanded(
              child: transactionProvider.currentCart.isEmpty
                  ? Center(
                      child: Text(
                        'Keranjang kosong',
                        style: TextStyle(color: Colors.grey[600]),
                      ),
                    )
                  : ListView.separated(
                      itemCount: transactionProvider.currentCart.length,
                      separatorBuilder: (_, __) =>
                          Divider(color: Colors.grey[300]),
                      itemBuilder: (context, index) {
                        final item = transactionProvider.currentCart[index];
                        return Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          child: Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      item.productName,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    Text(
                                      '${item.quantity} x Rp ${item.unitPrice.toStringAsFixed(0)}',
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: Colors.grey[600],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  Text(
                                    'Rp ${item.subtotal.toStringAsFixed(0)}',
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      color: Colors.green,
                                    ),
                                  ),
                                  IconButton(
                                    icon: const Icon(Icons.delete),
                                    iconSize: 18,
                                    onPressed: () {
                                      transactionProvider
                                          .removeFromCart(item.productId);
                                    },
                                  ),
                                ],
                              ),
                            ],
                          ),
                        );
                      },
                    ),
            ),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                border: Border(top: BorderSide(color: Colors.grey[300]!)),
              ),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Total:',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      Text(
                        'Rp ${transactionProvider.cartTotal.toStringAsFixed(0)}',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                          color: Colors.green,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: transactionProvider.currentCart.isEmpty
                          ? null
                          : () => _showPaymentDialog(context, transactionProvider),
                      child: const Text('Checkout'),
                    ),
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }

  void _showPaymentDialog(
    BuildContext context,
    TransactionProvider transactionProvider,
  ) {
    String selectedMethod = 'Tunai';
    double change = 0;
    final amountController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: const Text('Metode Pembayaran'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Total: Rp ${transactionProvider.cartTotal.toStringAsFixed(0)}',
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
              ),
              const SizedBox(height: 16),
              const Text('Pilih Metode:'),
              const SizedBox(height: 8),
              ...[
                'Tunai',
                'Kartu Kredit',
                'E-wallet',
              ].map(
                (method) => RadioListTile<String>(
                  title: Text(method),
                  value: method,
                  groupValue: selectedMethod,
                  onChanged: (value) {
                    setState(() {
                      selectedMethod = value ?? 'Tunai';
                    });
                  },
                ),
              ),
              if (selectedMethod == 'Tunai') ...[
                const SizedBox(height: 12),
                TextField(
                  controller: amountController,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    labelText: 'Jumlah Pembayaran',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                  onChanged: (value) {
                    final amount = double.tryParse(value) ?? 0;
                    setState(() {
                      change = amount - transactionProvider.cartTotal;
                    });
                  },
                ),
                const SizedBox(height: 8),
                if (change != 0)
                  Text(
                    'Kembalian: Rp ${change.toStringAsFixed(0)}',
                    style: TextStyle(
                      color: change >= 0 ? Colors.green : Colors.red,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
              ],
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Batal'),
            ),
            ElevatedButton(
              onPressed: () {
                if (selectedMethod == 'Tunai') {
                  final amount = double.tryParse(amountController.text) ?? 0;
                  if (amount < transactionProvider.cartTotal) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Pembayaran kurang')),
                    );
                    return;
                  }
                }
                transactionProvider.checkout(selectedMethod);
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Transaksi berhasil')),
                );
              },
              child: const Text('Proses'),
            ),
          ],
        ),
      ),
    );
  }
}
