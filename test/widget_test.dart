import 'package:flutter_test/flutter_test.dart';
import 'package:pos_app/main.dart';
import 'package:pos_app/services/database_service.dart';

void main() {
  testWidgets('Home screen displays correctly', (WidgetTester tester) async {
    final dbService = DatabaseService();
    await dbService.database;

    await tester.pumpWidget(MyApp(dbService: dbService));
    await tester.pumpAndSettle();

    expect(find.text('Dashboard POS'), findsWidgets);
    expect(find.text('Total Penjualan'), findsWidgets);

    await dbService.close();
  });
}
