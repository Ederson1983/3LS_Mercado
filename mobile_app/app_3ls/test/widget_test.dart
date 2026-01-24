import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:app_3ls/main.dart';

void main() {
  testWidgets('App opens Login screen', (WidgetTester tester) async {
    await tester.pumpWidget(const ProviderScope(child: App()));
    await tester.pumpAndSettle();

    // Deve existir o botão "Entrar" na tela de login
    expect(find.text('Entrar'), findsOneWidget);
  });
}
