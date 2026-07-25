// Basic smoke test: the app boots and shows the login screen (no saved token).
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:sadaqa_admin/main.dart';

void main() {
  testWidgets('App boots to the login screen', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(const SadaqaAdminApp());
    await tester.pumpAndSettle();

    expect(find.text('تسجيل الدخول'), findsOneWidget);
  });
}
