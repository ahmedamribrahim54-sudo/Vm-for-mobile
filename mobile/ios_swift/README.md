# VM Manager — native iOS app (Swift / SwiftUI)

A minimal SwiftUI app that runs the VM Manager in a WKWebView.

## Requirements

- macOS with Xcode 15+
- GitHub Pages enabled on this repository — the app loads
  `https://ahmedamribrahim54-sudo.github.io/Vm-for-mobile/vm.html`
  (Settings → Pages → Deploy from a branch → `main` / root)

## Xcode setup

1. Xcode → **File → New → Project → iOS App**
   - Name: `VMManager`, Interface: **SwiftUI**, Language: **Swift**
2. Delete the generated `ContentView.swift` and the boilerplate inside
   `VMManagerApp.swift`.
3. Drag the two files from this folder into the project navigator
   (check "Copy items if needed" and your app target):
   - `VMManagerApp.swift`
   - `WebViewScreen.swift`
4. Select the app target → **Signing & Capabilities** → pick your team.
5. Run on a simulator or device (⌘R).

## Notes

- WKWebView supports WebAssembly and IndexedDB, so v86 runs and saved VMs
  persist across app restarts.
- ISO picking (`<input type="file">`) is wired to the native document picker
  via `runOpenPanelWith`.
- The app needs internet on first launch — the v86 engine is fetched from a
  CDN by the page itself.
- If you want the whole page bundled offline, add `vm.html` to the target as a
  resource and replace `appURL` loading with
  `webView.loadFileURL(Bundle.main.url(forResource: "vm", withExtension: "html")!, allowingReadAccessTo: ...)`.
