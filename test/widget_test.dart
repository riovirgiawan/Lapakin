import 'package:flutter_test/flutter_test.dart';
import 'package:lapakin/main.dart';

void main() {
  testWidgets('Aplikasi menampilkan pesan jika konfigurasi Supabase belum tersedia', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MainApp());

    expect(
      find.text('Konfigurasi Supabase belum tersedia.'),
      findsOneWidget,
    );
  });
}
