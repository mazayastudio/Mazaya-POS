import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:pos_app/services/database_service.dart';
import 'package:pos_app/repositories/product_repository.dart';
import 'package:pos_app/repositories/transaction_repository.dart';
import 'package:pos_app/providers/product_provider.dart';
import 'package:pos_app/providers/transaction_provider.dart';
import 'package:pos_app/screens/home_screen.dart';
import 'package:pos_app/screens/pos_screen.dart';
import 'package:pos_app/screens/products_screen.dart';
import 'package:pos_app/screens/reports_screen.dart';
import 'package:pos_app/screens/settings_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final dbService = DatabaseService();
  await dbService.database;
  runApp(MyApp(dbService: dbService));
}

class MyApp extends StatelessWidget {
  final DatabaseService dbService;

  const MyApp({required this.dbService, Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider<DatabaseService>.value(value: dbService),
        Provider<ProductRepository>(
          create: (_) => ProductRepository(dbService),
        ),
        Provider<TransactionRepository>(
          create: (_) => TransactionRepository(dbService),
        ),
        ChangeNotifierProvider(
          create: (context) => ProductProvider(context.read<ProductRepository>()),
        ),
        ChangeNotifierProvider(
          create: (context) => TransactionProvider(
            context.read<TransactionRepository>(),
            context.read<ProductRepository>(),
          ),
        ),
      ],
      child: MaterialApp(
        title: 'POS Offline',
        theme: ThemeData(
          useMaterial3: true,
          colorScheme: ColorScheme.fromSeed(
            seedColor: Colors.blue,
            brightness: Brightness.light,
          ),
          appBarTheme: AppBarTheme(
            backgroundColor: Colors.blue[700],
            foregroundColor: Colors.white,
            elevation: 2,
          ),
        ),
        home: const HomeScreen(),
        routes: {
          '/': (context) => const HomeScreen(),
          '/pos': (context) => const POSScreen(),
          '/products': (context) => const ProductsScreen(),
          '/reports': (context) => const ReportsScreen(),
          '/settings': (context) => const SettingsScreen(),
        },
        debugShowCheckedModeBanner: false,
      ),
    );
  }
}
