import 'package:flutter_test/flutter_test.dart';
import 'package:angkringan/main.dart';

void main() {
  testWidgets('Aplikasi kasir tampil', (WidgetTester tester) async {
    await tester.pumpWidget(const AngkringanApp());

    expect(find.text('Kasir Angkringan'), findsOneWidget);
    expect(find.text('Nasi Kucing'), findsOneWidget);
  });
}