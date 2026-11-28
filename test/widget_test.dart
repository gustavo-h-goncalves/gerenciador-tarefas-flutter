import 'package:flutter_test/flutter_test.dart';
import 'package:gerenciador_tarefas/main.dart';

void main() {
  testWidgets('O aplicativo abre na tela de login', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MyApp());

    expect(find.text('Bem-vindo!'), findsOneWidget);
    expect(find.text('Entrar'), findsOneWidget);
    expect(find.text('E-mail'), findsOneWidget);
  });
}
