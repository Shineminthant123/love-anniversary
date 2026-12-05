import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:love_anniversary/main.dart';

void main() {
  testWidgets('Welcome screen renders couple names and unlock button',
      (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});

    await tester.pumpWidget(const LoveAnniversaryApp(enableOnlineSync: false));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    expect(find.text('ပါးပါး ❤️ ခလေးလေး'), findsOneWidget);
    expect(find.text('ဖွင့်ကြည့်မယ် ❤️'), findsOneWidget);

    await tester.tap(find.text('ဖွင့်ကြည့်မယ် ❤️'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    expect(find.text('တို့နှစ်ယောက် 💕'), findsOneWidget);
  });
}
