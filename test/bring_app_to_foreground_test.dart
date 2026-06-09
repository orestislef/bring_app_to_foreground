import 'package:bring_app_to_foreground/bring_app_to_foreground.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const MethodChannel channel = MethodChannel('bring_app_to_foreground');
  final List<MethodCall> log = <MethodCall>[];

  void mockHandler({required bool permissionGranted}) {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (MethodCall call) async {
      log.add(call);
      switch (call.method) {
        case 'hasPermission':
        case 'requestPermission':
          return permissionGranted;
        case 'bringToFront':
          return true;
        default:
          return null;
      }
    });
  }

  setUp(() {
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    log.clear();
  });

  tearDown(() {
    debugDefaultTargetPlatformOverride = null;
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, null);
  });

  test('hasPermission forwards the native result', () async {
    mockHandler(permissionGranted: true);
    expect(await BringAppToForeground.hasPermission(), isTrue);
    expect(log.single.method, 'hasPermission');
  });

  test('requestPermission forwards the native result', () async {
    mockHandler(permissionGranted: false);
    expect(await BringAppToForeground.requestPermission(), isFalse);
    expect(log.single.method, 'requestPermission');
  });

  test('bringToFront invokes the bringToFront method', () async {
    mockHandler(permissionGranted: true);
    await BringAppToForeground.bringToFront();
    expect(log.single.method, 'bringToFront');
  });

  test('methods are no-ops and never touch the channel off Android', () async {
    debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
    mockHandler(permissionGranted: true);

    expect(await BringAppToForeground.hasPermission(), isFalse);
    expect(await BringAppToForeground.requestPermission(), isFalse);
    await BringAppToForeground.bringToFront();

    expect(log, isEmpty);
  });
}
