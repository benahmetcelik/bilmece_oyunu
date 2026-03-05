import 'package:flutter_test/flutter_test.dart';
import 'package:bilmece_oyunu/main.dart';

void main() {
  testWidgets('Uygulama açılıyor ve Oyun sekmesi görünüyor', (WidgetTester tester) async {
    await tester.pumpWidget(const BilmeceApp());
    await tester.pumpAndSettle();

    expect(find.text('Oyun'), findsOneWidget);
    expect(find.text('Liderlik'), findsOneWidget);
    expect(find.text('Profil'), findsOneWidget);
  });
}
