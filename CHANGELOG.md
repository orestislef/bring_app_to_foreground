## 0.1.0

- Initial release.
- `BringAppToForeground.bringToFront()` — pull the app's own task to the
  foreground from the background on Android, waking the screen and showing over
  the lockscreen.
- `BringAppToForeground.hasPermission()` — check the "Display over other apps"
  (`SYSTEM_ALERT_WINDOW`) permission.
- `BringAppToForeground.requestPermission()` — open the system settings page to
  grant it.
- Android-only; all methods are safe no-ops on other platforms.
- `SYSTEM_ALERT_WINDOW` is declared in the plugin manifest and merges into the
  host app automatically.
