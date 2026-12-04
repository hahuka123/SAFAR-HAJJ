import 'package:flutter_test/flutter_test.dart';
import 'package:safar_mobile/app/safar_app.dart';

void main() {
  testWidgets('Foundation screen renders planned roles', (WidgetTester tester) async {
    await tester.pumpWidget(const SafarApp());

    expect(find.text('SAFAR Mobile Foundation'), findsOneWidget);
    expect(find.text('Rancangan Role Pengguna'), findsOneWidget);
  });
}
