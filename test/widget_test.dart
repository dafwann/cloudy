import 'package:flutter_test/flutter_test.dart';
import 'package:cloudy/main.dart';

void main() {
  testWidgets('Menampilkan teks Cloudy pada home sementara', (tester) async {
    await tester.pumpWidget(const CloudyApp());
    expect(find.text('Cloudy'), findsOneWidget);
  });
}
