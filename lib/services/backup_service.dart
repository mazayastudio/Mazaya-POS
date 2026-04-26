import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart';
import 'package:pos_app/services/database_service.dart';

class BackupService {
  final DatabaseService _databaseService;

  BackupService(this._databaseService);

  Future<String> createBackup() async {
    try {
      final dbPath = await _getDatabasePath();
      final backupDir = await _getBackupDirectory();
      final timestamp = DateTime.now().millisecondsSinceEpoch;
      final backupFile = File(
        join(backupDir.path, 'backup_$timestamp.db'),
      );

      final sourceFile = File(dbPath);
      await sourceFile.copy(backupFile.path);
      return backupFile.path;
    } catch (e) {
      throw Exception('Failed to create backup: $e');
    }
  }

  Future<void> restoreBackup(String backupPath) async {
    try {
      final dbPath = await _getDatabasePath();
      final sourceFile = File(backupPath);

      if (!sourceFile.existsSync()) {
        throw Exception('Backup file not found');
      }

      await _databaseService.close();
      final targetFile = File(dbPath);
      await sourceFile.copy(targetFile.path);
      // Reopen database
      await _databaseService.database;
    } catch (e) {
      throw Exception('Failed to restore backup: $e');
    }
  }

  Future<List<File>> getAllBackups() async {
    try {
      final backupDir = await _getBackupDirectory();
      final files = backupDir
          .listSync()
          .where((f) => f is File && f.path.endsWith('.db'))
          .cast<File>()
          .toList();
      files.sort((a, b) => b.statSync().modified.compareTo(a.statSync().modified));
      return files;
    } catch (e) {
      return [];
    }
  }

  Future<void> deleteBackup(String backupPath) async {
    try {
      final file = File(backupPath);
      if (file.existsSync()) {
        await file.delete();
      }
    } catch (e) {
      throw Exception('Failed to delete backup: $e');
    }
  }

  Future<String> _getDatabasePath() async {
    final directory = await getApplicationDocumentsDirectory();
    final dbDir = Directory('${directory.path}/pos_app_db');
    return join(dbDir.path, 'pos_app.db');
  }

  Future<Directory> _getBackupDirectory() async {
    final directory = await getApplicationDocumentsDirectory();
    final backupDir = Directory('${directory.path}/pos_app_backups');
    if (!backupDir.existsSync()) {
      await backupDir.create(recursive: true);
    }
    return backupDir;
  }
}
