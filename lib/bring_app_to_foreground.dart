import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// Pulls a Flutter app's own task to the foreground from the background on
/// Android — even when the screen is off or locked.
///
/// The typical use case is a real-time event that must surface a UI without the
/// user touching the device: an incoming VoIP / dispatch call, an alarm, or a
/// critical alert. On a backgrounded or locked Android device the app calls
/// [bringToFront] and its own activity is reordered to the front, the screen is
/// woken, and the UI is shown over the keyguard.
///
/// ## Why this needs a permission
///
/// On Android 12+ (API 31+) a background app cannot bring itself to the
/// foreground by default:
///
/// * A plain `ActivityManager.moveTaskToFront()` from a background callback is
///   silently blocked by Background Activity Launch (BAL) restrictions.
/// * `USE_FULL_SCREEN_INTENT` notifications are auto-denied for non-dialer apps
///   on Android 14+.
///
/// The one mechanism a normal app can rely on is the `SYSTEM_ALERT_WINDOW`
/// ("Display over other apps") permission, which is a hard BAL exemption. With
/// it granted, the app may relaunch its own task from the background, locked or
/// unlocked, on top of whatever else is on screen. The catch is that this
/// permission must be granted manually by the user from a system settings page;
/// there is no inline runtime dialog.
///
/// So the contract is:
///
/// 1. Check the permission with [hasPermission].
/// 2. If it is not granted, send the user to the settings page with
///    [requestPermission] (ideally after showing your own explanation of why).
/// 3. Once granted, call [bringToFront] whenever you need the app on screen.
///
/// ## Platform support
///
/// Android only. On every other platform (iOS, web, desktop) all methods are
/// safe no-ops: [bringToFront] does nothing, and [hasPermission] /
/// [requestPermission] return `false`. iOS has no public task-reorder API;
/// CallKit is the equivalent and is out of scope for this plugin.
///
/// Every method is safe to call on any platform and never throws.
class BringAppToForeground {
  BringAppToForeground._();

  static const MethodChannel _channel =
      MethodChannel('bring_app_to_foreground');

  /// `true` only when running on Android. All public methods short-circuit to a
  /// no-op when this is `false`, so the plugin is safe to call unconditionally.
  static bool get _isAndroid =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  /// Pulls the app's task to the foreground.
  ///
  /// Wakes the screen and shows the app over the lockscreen, then reorders the
  /// app's own task to the front. On Android 12+ this succeeds only when
  /// [hasPermission] is `true` (the "Display over other apps" permission is
  /// granted); without it the OS silently blocks the launch. The call is always
  /// safe — it never throws and is a no-op on non-Android platforms.
  ///
  /// Call this from wherever your background event is handled (a socket
  /// callback, an FCM data message handler, a foreground service, etc.).
  static Future<void> bringToFront() async {
    if (!_isAndroid) return;
    await _channel.invokeMethod<bool>('bringToFront');
  }

  /// Whether the OS will currently allow the foreground pull — i.e. whether the
  /// "Display over other apps" (`SYSTEM_ALERT_WINDOW`) permission is granted.
  ///
  /// Always `false` on non-Android platforms. On Android versions below 6.0
  /// (API 23) the permission is granted at install time, so this returns `true`.
  static Future<bool> hasPermission() async {
    if (!_isAndroid) return false;
    final bool? granted = await _channel.invokeMethod<bool>('hasPermission');
    return granted ?? false;
  }

  /// Opens the system "Display over other apps" settings page so the user can
  /// grant the permission, then returns the permission status.
  ///
  /// Opening the settings page is asynchronous and the user leaves your app to
  /// toggle it, so the returned value reflects the status *before* they return
  /// (typically `false` on the first call). Re-check [hasPermission] once the
  /// user comes back — for example from `didChangeAppLifecycleState` when the
  /// app resumes. See the `example/` app for that pattern.
  ///
  /// No-op that returns `false` on non-Android platforms.
  static Future<bool> requestPermission() async {
    if (!_isAndroid) return false;
    final bool? granted =
        await _channel.invokeMethod<bool>('requestPermission');
    return granted ?? false;
  }
}
