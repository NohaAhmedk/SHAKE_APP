## Shake

Shake is a Flutter app that shows a motivational quote whenever you physically shake your phone. It uses a platform channel to detect accelerometer-based shake events on Android and streams them to Flutter, updating the UI with a smooth animation and custom fonts.

### Features
- **Shake detection** via Android accelerometer
- **Live updates** using `EventChannel`
- **Start/stop listening** via `MethodChannel`
- **Animated UI** and Google Fonts styling

### Tech Stack
- **Flutter** (Dart)
- **Android** native (Kotlin, sensors API)
- Platform channels: `EventChannel` and `MethodChannel`

---

## Quick Start

### Prerequisites
- Flutter SDK installed (`flutter --version`)
- Android Studio or command-line Android toolchain (SDK/NDK as required)
- Xcode (optional, for iOS/macOS)

### Install dependencies
```bash
flutter pub get
```

### Run (Android)
```bash
flutter run -d android
```

### Run (iOS)
```bash
flutter run -d ios
```

### Run (Web)
```bash
flutter run -d chrome
```

### Build releases
```bash
# Android APK
flutter build apk --release

# Android AppBundle
flutter build appbundle --release

# iOS (requires codesigning setup)
flutter build ios --release
```

---

## How It Works

### Flutter side
The main screen `ShakeQuoteScreen` (see `lib/shake_qoute.dart`) listens to an `EventChannel` and toggles listening via a `MethodChannel`:

- Event channel name: `shake_event_channel`
- Method channel name: `shake_method_channel`
- Methods supported: `startListening`, `stopListening`

When a `"SHAKE_DETECTED"` event arrives, the app picks a random quote and updates the UI with a fade animation.

### Android side
The Android implementation is in `android/app/src/main/kotlin/com/example/shake/MainActivity.kt` and:
- Registers an `EventChannel` to stream shake events
- Registers a `MethodChannel` to start/stop the accelerometer listener
- Uses `SensorManager` and `SensorEventListener` to detect shakes with a threshold

No special runtime permissions are required for the accelerometer.

---

## Project Structure
```
lib/
  main.dart               # App entry, routes to ShakeQuoteScreen
  shake_qoute.dart        # UI + platform channel integration
android/
  app/src/.../MainActivity.kt  # Shake detection + channels
ios/
  Runner/...
```

---

## Development Tips
- Use a physical Android device for realistic shake detection
- If using an emulator, you can simulate accelerometer changes, but results vary
- Hot reload works normally for Dart code; native changes require a rebuild

### Troubleshooting
- If channels don’t respond, ensure the Dart channel names match Kotlin constants:
  - `shake_event_channel`
  - `shake_method_channel`
- If Gradle sync fails, open `android/` in Android Studio and let it resolve SDKs
- Clear builds if behavior is stale:
  ```bash
  flutter clean && flutter pub get
  ```

---

## License
This project is provided as-is without warranty. Add a license of your choice if distributing.
