import 'package:flutter_test/flutter_test.dart';
import 'package:docente_app/main.dart';

void main() {
  testWidgets('Carga la pantalla principal', (WidgetTester tester) async {
    // Construye nuestra app y ejecuta un frame.
    await tester.pumpWidget(const MyApp());

    // Verifica que se carga el texto "Sistema de Tareas"
    expect(find.text('Sistema de Tareas'), findsOneWidget);
  });
}