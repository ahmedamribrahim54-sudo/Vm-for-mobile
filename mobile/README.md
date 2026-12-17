# VM Manager — Mobile apps

Two wrappers run the same VM Manager web app (`vm.html` at the repository root)
inside a native WebView on phones:

| Folder | Platform | Stack |
|---|---|---|
| `flutter_app/` | **iOS + Android** (one codebase) | Flutter + `webview_flutter` |
| `ios_swift/` | iOS (native, lighter) | Swift / SwiftUI + `WKWebView` |

Both load the hosted page:
`https://ahmedamribrahim54-sudo.github.io/Vm-for-mobile/vm.html`

**Prerequisite:** enable GitHub Pages on this repository
(Settings → Pages → Deploy from a branch → `main`, folder `/ (root)`).
Without it both apps will show their offline/retry screen.

## Why a WebView?

The VM engine (v86) is a WebAssembly x86 emulator — it runs in browser
engines: WebKit on iOS, Chromium's WebView on Android. Wrapping the page in a
WebView gives a real app icon, fullscreen chrome, and persistent storage
(IndexedDB), while reusing the entire web app: VM profiles, ISO library,
1 TB sparse disks, save states, and the touch controls
(tap = click, drag = pointer, long-press / two-finger tap = right-click).

A fully native port (no WebView) would require porting v86 off WebAssembly —
not practical; a WebView wrapper is the standard approach for WASM apps on
mobile.

## See also

- `flutter_app/README.md` — build steps, Android internet permission, offline mode
- `ios_swift/README.md` — Xcode setup steps
