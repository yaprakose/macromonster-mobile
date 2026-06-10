import 'package:flutter_test/flutter_test.dart';
import 'package:macromonster_mobile/main.dart';

void main() {
  testWidgets('MacroMonster starts on login screen', (tester) async {
    await tester.pumpWidget(const MacroMonsterApp());

    expect(find.text('MacroMonster'), findsOneWidget);
    expect(find.text('Login'), findsOneWidget);
    expect(find.text('Create account'), findsOneWidget);
  });
}
