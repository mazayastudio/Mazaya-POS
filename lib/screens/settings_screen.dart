import 'package:flutter/material.dart';
import 'package:pos_app/services/backup_service.dart';
import 'package:pos_app/services/csv_service.dart';
import 'package:pos_app/services/database_service.dart';
import 'package:pos_app/repositories/product_repository.dart';
import 'package:pos_app/repositories/transaction_repository.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({Key? key}) : super(key: key);

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  late BackupService _backupService;
  late CsvService _csvService;

  @override
  void initState() {
    super.initState();
    _initializeServices();
  }

  void _initializeServices() {
    final dbService = DatabaseService();
    final productRepository = ProductRepository(dbService);
    final transactionRepository = TransactionRepository(dbService);

    _backupService = BackupService(dbService);
    _csvService = CsvService(productRepository, transactionRepository);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Pengaturan'),
        elevation: 0,
      ),
      body: ListView(
        padding: const EdgeInsets.symmetric(vertical: 12),
        children: [
          _buildSection(
            title: 'Data & Backup',
            children: [
              _buildTile(
                icon: Icons.backup,
                title: 'Buat Backup',
                subtitle: 'Simpan data database',
                onTap: () => _handleCreateBackup(),
              ),
              _buildTile(
                icon: Icons.restore,
                title: 'Restore Backup',
                subtitle: 'Pulihkan dari backup',
                onTap: () => _handleRestoreBackup(),
              ),
            ],
          ),
          _buildSection(
            title: 'Export Data',
            children: [
              _buildTile(
                icon: Icons.download,
                title: 'Export Produk',
                subtitle: 'Unduh produk ke CSV',
                onTap: () => _handleExportProducts(),
              ),
              _buildTile(
                icon: Icons.download,
                title: 'Export Transaksi',
                subtitle: 'Unduh transaksi ke CSV',
                onTap: () => _handleExportTransactions(),
              ),
              _buildTile(
                icon: Icons.download,
                title: 'Export Detail Transaksi',
                subtitle: 'Unduh detail transaksi ke CSV',
                onTap: () => _handleExportTransactionDetails(),
              ),
            ],
          ),
          _buildSection(
            title: 'Tentang Aplikasi',
            children: [
              _buildTile(
                icon: Icons.info,
                title: 'Versi Aplikasi',
                subtitle: 'v1.0.0',
              ),
              _buildTile(
                icon: Icons.business,
                title: 'POS Offline',
                subtitle: 'Sistem penjualan gratis dan offline-first',
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSection({
    required String title,
    required List<Widget> children,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
          child: Text(
            title,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: Colors.blue[700],
              fontSize: 14,
            ),
          ),
        ),
        ...children,
      ],
    );
  }

  Widget _buildTile({
    required IconData icon,
    required String title,
    required String subtitle,
    VoidCallback? onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
        decoration: BoxDecoration(
          border: Border.all(color: Colors.grey[300]!),
          borderRadius: BorderRadius.circular(8),
        ),
        child: ListTile(
          leading: Icon(icon, color: Colors.blue),
          title: Text(title),
          subtitle: Text(subtitle, style: const TextStyle(fontSize: 12)),
          trailing: onTap != null ? const Icon(Icons.arrow_forward_ios, size: 16) : null,
        ),
      ),
    );
  }

  Future<void> _handleCreateBackup() async {
    try {
      _showLoadingDialog('Membuat backup...');
      final backupPath = await _backupService.createBackup();
      Navigator.pop(context);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Backup berhasil: ${backupPath.split('/').last}'),
          duration: const Duration(seconds: 3),
        ),
      );
    } catch (e) {
      Navigator.pop(context);
      _showErrorDialog('Gagal membuat backup', e.toString());
    }
  }

  Future<void> _handleRestoreBackup() async {
    try {
      final backups = await _backupService.getAllBackups();

      if (!mounted) return;

      if (backups.isEmpty) {
        _showErrorDialog('Tidak ada backup', 'Tidak ada file backup yang tersedia');
        return;
      }

      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Pilih Backup untuk Restore'),
          content: SizedBox(
            width: double.maxFinite,
            child: ListView.separated(
              shrinkWrap: true,
              itemCount: backups.length,
              separatorBuilder: (_, __) => Divider(color: Colors.grey[300]),
              itemBuilder: (context, index) {
                final backup = backups[index];
                return ListTile(
                  title: Text(backup.path.split('/').last),
                  subtitle: Text(
                    backup.statSync().modified.toString().split('.')[0],
                    style: const TextStyle(fontSize: 11),
                  ),
                  onTap: () async {
                    Navigator.pop(context);
                    _showLoadingDialog('Restore backup...');

                    try {
                      await _backupService.restoreBackup(backup.path);
                      Navigator.pop(context);

                      if (!mounted) return;
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Backup berhasil di-restore')),
                      );
                    } catch (e) {
                      Navigator.pop(context);
                      _showErrorDialog('Gagal restore backup', e.toString());
                    }
                  },
                );
              },
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Batal'),
            ),
          ],
        ),
      );
    } catch (e) {
      _showErrorDialog('Gagal membaca backup', e.toString());
    }
  }

  Future<void> _handleExportProducts() async {
    try {
      _showLoadingDialog('Export data produk...');
      await _csvService.exportProducts();
      Navigator.pop(context);

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Produk berhasil diekspor ke CSV')),
      );
    } catch (e) {
      Navigator.pop(context);
      _showErrorDialog('Gagal export produk', e.toString());
    }
  }

  Future<void> _handleExportTransactions() async {
    try {
      _showLoadingDialog('Export data transaksi...');
      await _csvService.exportTransactions();
      Navigator.pop(context);

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Transaksi berhasil diekspor ke CSV')),
      );
    } catch (e) {
      Navigator.pop(context);
      _showErrorDialog('Gagal export transaksi', e.toString());
    }
  }

  Future<void> _handleExportTransactionDetails() async {
    try {
      _showLoadingDialog('Export detail transaksi...');
      await _csvService.exportTransactionDetails();
      Navigator.pop(context);

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Detail transaksi berhasil diekspor ke CSV')),
      );
    } catch (e) {
      Navigator.pop(context);
      _showErrorDialog('Gagal export detail', e.toString());
    }
  }

  void _showLoadingDialog(String message) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        content: Row(
          children: [
            const CircularProgressIndicator(),
            const SizedBox(width: 16),
            Text(message),
          ],
        ),
      ),
    );
  }

  void _showErrorDialog(String title, String message) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }
}
