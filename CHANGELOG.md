## 0.1.4

- A screenshot for the pub.dev listing.
- The example app shows the permission state as a card. The plugin itself is unchanged.

## 0.1.3

- The example app moved from `package:flutter/material.dart`, deprecated in
  Flutter 3.47, to the `material_ui` package. It now needs Dart 3.13 and
  Flutter 3.47.
- The plugin itself does not use Material and is unchanged. Its Dart and
  Flutter requirements stay the same.
- The example's Android build moved to Gradle 9.5.0, AGP 9.3.1 and Kotlin
  2.4.20. Current Flutter refuses to build it with Gradle 9.1.0.
- Dependencies at their latest versions.

## 0.1.2

- `bringToFront()` now returns `Future<bool>`: `true` when the launch was handed
  to Android, `false` when there was no attached Activity or it failed.
  Existing `await bringToFront();` calls keep working.
- No method throws anymore, even when the plugin is not registered (for example
  in a background isolate) or the platform side fails. They return `false`.
- `requestPermission()` now also works when no Activity is attached by opening
  the settings page from the application context.
- Removed the pre-Android 6.0 permission check. `minSdk` is 24, so it never ran.
- Rewrote the README and API docs: clearer usage, correct Android version
  details, a section on asking for the permission.
- Cleaned up the example app's README and pubspec.

## 0.1.1

- Shorten the package description to pub.dev's recommended length.
- Document requirements and limitations: manual user grant of the overlay
  permission, the need for a background waker when the process is killed, and the
  attached-Activity requirement. No API changes.

## 0.1.0

- Initial release.
- `BringAppToForeground.bringToFront()` brings the app's own task to the
  foreground from the background on Android, waking the screen and showing over
  the lockscreen.
- `BringAppToForeground.hasPermission()` checks the "Display over other apps"
  (`SYSTEM_ALERT_WINDOW`) permission.
- `BringAppToForeground.requestPermission()` opens the system settings page to
  grant it.
- Android only; all methods are safe no-ops on other platforms.
- `SYSTEM_ALERT_WINDOW` is declared in the plugin manifest and merges into the
  host app automatically.
