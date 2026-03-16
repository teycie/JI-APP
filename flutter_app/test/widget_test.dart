import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:flutter_app/main.dart';

void main() {
  testWidgets('shows diary lock screen on first launch', (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    final DiaryAppState appState = DiaryAppState();
    await appState.initialize();

    await tester.pumpWidget(DiaryApp(appState: appState));

    expect(find.text('Create Your Diary Lock'), findsOneWidget);
    expect(find.text('Passcode'), findsOneWidget);
  });
}
