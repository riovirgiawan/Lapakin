import 'package:flutter_test/flutter_test.dart';
import 'package:lapakin/main.dart';

void main() {
  testWidgets('Aplikasi Lapakin menampilkan halaman utama', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MainApp());

    expect(find.text('Lapakin'), findsOneWidget);
  });
}