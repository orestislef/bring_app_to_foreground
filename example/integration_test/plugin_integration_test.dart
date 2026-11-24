// Basic Flutter integration test.
//
// Integration tests run in a full Flutter application, so they can exercise the
// host side of the plugin, unlike Dart unit tests. See
// https://flutter.dev/to/integration-testing
//
// Run with: flutter test integration_test (on a connected Android device).

import 'package:bring_app_to_foreground/bring_app_to_foreground.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('hasPermission returns a boolean without throwing', (
    WidgetTester tester,
  ) async {
    // The actual value depends on whether the user granted the overlay
    // permission; we only assert the call completes and returns a bool.
    final bool granted = await BringAppToForeground.hasPermission();
    expect(granted, isA<bool>());
  });
}
