import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:pos_app/providers/product_provider.dart';
import 'package:pos_app/providers/transaction_provider.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({Key? key}) : super(key: key);

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  void initState() {
    super.initState();
    _loadData();
  }

  void _loadData() {
    context.read<ProductProvider>().loadProducts();
    context.read<TransactionProvider>().loadTransactions();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Dashboard POS'),
        elevation: 0,
      ),
      body: RefreshIndicator(
        onRefresh: () async => _loadData(),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildSummaryCards(),
              const SizedBox(height: 24),
              _buildQuickActions(),
              const SizedBox(height: 24),
              _buildRecentTransactions(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSummaryCards() {
    return Consumer<TransactionProvider>(
      builder: (context, transactionProvider, _) {
        return GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 16,
          crossAxisSpacing: 16,
          children: [
            _buildSummaryCard(
              title: 'Total Penjualan',
              value: transactionProvider.transactions.length.toString(),
              icon: Icons.shopping_cart,
              color: Colors.blue,
            ),
            _buildSummaryCard(
              title: 'Pendapatan',
              value: 'Rp ${transactionProvider.totalRevenue.toStringAsFixed(0)}',
              icon: Icons.attach_money,
              color: Colors.green,
            ),
            Consumer<ProductProvider>(
              builder: (context, productProvider, _) {
                final lowStockCount = productProvider.products
                    .where((p) => p.stock < 10)
                    .length;
                return _buildSummaryCard(
                  title: 'Stok Rendah',
                  value: lowStockCount.toString(),
                  icon: Icons.warning,
                  color: Colors.orange,
                );
              },
            ),
            _buildSummaryCard(
              title: 'Produk Aktif',
              value:
                  context.read<ProductProvider>().products.length.toString(),
              icon: Icons.inventory,
              color: Colors.purple,
            ),
          ],
        );
      },
    );
  }

  Widget _buildSummaryCard({
    required String title,
    required String value,
    required IconData icon,
    required Color color,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        border: Border.all(color: color, width: 1),
        borderRadius: BorderRadius.circular(12),
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: color, size: 32),
          const SizedBox(height: 12),
          Text(
            title,
            style: TextStyle(color: Colors.grey[700], fontSize: 12),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(
              color: color,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildQuickActions() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Aksi Cepat',
          style: Theme.of(context).textTheme.titleLarge,
        ),
        const SizedBox(height: 12),
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 12,
          crossAxisSpacing: 12,
          children: [
            _buildActionButton(
              icon: Icons.add_shopping_cart,
              label: 'Transaksi Baru',
              onTap: () => Navigator.pushNamed(context, '/pos'),
            ),
            _buildActionButton(
              icon: Icons.inventory_2,
              label: 'Kelola Produk',
              onTap: () => Navigator.pushNamed(context, '/products'),
            ),
            _buildActionButton(
              icon: Icons.bar_chart,
              label: 'Laporan',
              onTap: () => Navigator.pushNamed(context, '/reports'),
            ),
            _buildActionButton(
              icon: Icons.settings,
              label: 'Pengaturan',
              onTap: () => Navigator.pushNamed(context, '/settings'),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildActionButton({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: Colors.grey[100],
          border: Border.all(color: Colors.grey[300]!),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: Colors.blue, size: 28),
            const SizedBox(height: 8),
            Text(
              label,
              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRecentTransactions() {
    return Consumer<TransactionProvider>(
      builder: (context, transactionProvider, _) {
        final recentTransactions =
            transactionProvider.transactions.take(5).toList();

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Transaksi Terbaru',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 12),
            if (recentTransactions.isEmpty)
              Center(
                child: Padding(
                  padding: const EdgeInsets.all(32),
                  child: Text(
                    'Belum ada transaksi',
                    style: TextStyle(color: Colors.grey[600]),
                  ),
                ),
              )
            else
              ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: recentTransactions.length,
                separatorBuilder: (_, __) => Divider(color: Colors.grey[300]),
                itemBuilder: (context, index) {
                  final transaction = recentTransactions[index];
                  return ListTile(
                    leading: Icon(
                      Icons.receipt,
                      color: Colors.blue[300],
                    ),
                    title: Text('Rp ${transaction.totalAmount.toStringAsFixed(0)}'),
                    subtitle: Text(transaction.paymentMethod),
                    trailing: Text(
                      '${transaction.items.length} item',
                      style: const TextStyle(fontSize: 12),
                    ),
                  );
                },
              ),
          ],
        );
      },
    );
  }
}
