
import 'package:flutter_test/flutter_test.dart';
import 'package:consulta_paises/main.dart';

void main() {
  testWidgets('La aplicación inicia correctamente',
      (WidgetTester tester) async {
    await tester.pumpWidget(const MiAplicacion());

    expect(find.text('World Countries'), findsOneWidget);
  });
}
