# VM Manager — Flutter app (iOS + Android)

One Flutter codebase that runs the VM Manager on both Apple and Android by
embedding the web app in a native WebView (webview_flutter).

## Requirements

- [Flutter SDK](https://docs.flutter.dev/get-started/install) 3.x
- Xcode + CocoaPods (iOS build), Android Studio / SDK (Android build)
- GitHub Pages enabled on this repository — the app loads
  `https://ahmedamribrahim54-sudo.github.io/Vm-for-mobile/vm.html`
  (Settings → Pages → Deploy from a branch → `main` / root)

## Build & run

```bash
cd mobile/flutter_app
flutter create . --platforms=ios,android --org com.example --project-name vm_manager
flutter pub get
flutter run            # on a connected device or simulator
```

`flutter create .` generates the `android/` and `ios/` platform folders around
the source in this folder (it is safe to run in this existing directory; it
will not overwrite `lib/main.dart` or `pubspec.yaml`).

### Android: internet permission

Edit `android/app/src/main/AndroidManifest.xml` and make sure this is present
(just inside `<manifest>`, above `<application>`):

```xml
<uses-permission android:name="android.permission.INTERNET"/>
```

### iOS: nothing extra

WKWebView supports WebAssembly and IndexedDB, so v86 and saved VMs persist
inside the app. ISO file picking uses the native document picker
(webview_flutter ≥ 4.4 with webview_flutter_wkwebview ≥ 3.13).

## ISO picking

- **Android**: wired through `setOnShowFileSelector` → `file_selector`
  (`.iso`, `.img`, `.bin`).
- **iOS**: handled natively by the WebView's document picker.

## Offline mode (optional)

The v86 engine itself is fetched from a CDN by the page, so first launch needs
internet. To bundle the page itself (not the CDN engine) into the app:

1. Copy `../../vm.html` to `assets/vm.html`.
2. In `pubspec.yaml` add:

```yaml
flutter:
  assets:
    - assets/vm.html
```

3. In `lib/main.dart` replace the `loadRequest(...)` call with:

```dart
..loadFlutterAsset('assets/vm.html')
```

## Persistence

Saved VMs, ISOs, sparse disks and save states live in the WebView's IndexedDB
storage — they persist across app restarts on both platforms.
