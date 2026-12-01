import 'package:flutter_test/flutter_test.dart';
import 'package:cloudy/main.dart';

void main() {
  testWidgets('SplashScreen menampilkan nama aplikasi Cloudy', (tester) async {
    await tester.pumpWidget(const CloudyApp());
    expect(find.text('Cloudy'), findsOneWidget);
    await tester.pump(const Duration(seconds: 2));
  });
}
