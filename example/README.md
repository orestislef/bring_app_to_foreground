# bring_app_to_foreground example

A one-screen app that shows the full flow:

1. **Check permission** shows whether "Display over other apps" is granted.
2. **Grant permission** opens the system settings page for it.
3. **Bring to front in 5s** starts a countdown. Press Home, and when it hits
   zero the app comes back to the foreground on its own.

The status is re-checked every time the app resumes, so it updates as soon as
you come back from the settings page.

Run it on an Android device or emulator:

```sh
flutter run
```

See [`lib/main.dart`](lib/main.dart) for the code.
