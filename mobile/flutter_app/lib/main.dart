import 'dart:io';

import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:webview_flutter_android/webview_flutter_android.dart';
import 'package:file_selector/file_selector.dart';

/// The hosted VM Manager page. Requires GitHub Pages to be enabled on the
/// repository (Settings -> Pages -> Deploy from branch -> main).
/// To bundle the page inside the app instead (no hosting needed), see
/// README.md -> "Offline mode".
const String kAppUrl =
    'https://ahmedamribrahim54-sudo.github.io/Vm-for-mobile/vm.html';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const VmManagerApp());
}

class VmManagerApp extends StatelessWidget {
  const VmManagerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'VM Manager',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF007AFF)),
      ),
      home: const VmScreen(),
    );
  }
}

class VmScreen extends StatefulWidget {
  const VmScreen({super.key});

  @override
  State<VmScreen> createState() => _VmScreenState();
}

class _VmScreenState extends State<VmScreen> {
  late final WebViewController _controller;
  bool _loading = true;
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setBackgroundColor(const Color(0xFF000000))
      ..setNavigationDelegate(
        NavigationDelegate(
          onPageFinished: (_) {
            if (mounted) {
              setState(() {
                _loading = false;
                _failed = false;
              });
            }
          },
          onWebResourceError: (err) {
            // Only treat main-frame failures as fatal.
            if (err.isForMainFrame ?? false) {
              if (mounted) {
                setState(() {
                  _failed = true;
                  _loading = false;
                });
              }
            }
          },
        ),
      )
      ..loadRequest(Uri.parse(kAppUrl));

    if (_controller.platform is AndroidWebViewController) {
      final android = _controller.platform as AndroidWebViewController;
      android.setOnShowFileSelector(_pickIso);
    }
  }

  /// Android file chooser for the VM page's <input type="file"> (ISO picking).
  Future<List<String>> _pickIso(FileSelectorParams params) async {
    const typeGroup = XTypeGroup(
      label: 'Disk images',
      extensions: <String>['iso', 'img', 'bin'],
    );
    final XFile? file = await openFile(acceptedTypeGroups: <XTypeGroup>[typeGroup]);
    return file == null ? <String>[] : <String>[file.path];
  }

  Future<void> _reload() async {
    setState(() {
      _loading = true;
      _failed = false;
    });
    await _controller.loadRequest(Uri.parse(kAppUrl));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: <Widget>[
          WebViewWidget(controller: _controller),
          if (_loading && !_failed)
            const Center(child: CircularProgressIndicator()),
          if (_failed)
            Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    const Icon(Icons.cloud_off, size: 48),
                    const SizedBox(height: 12),
                    const Text(
                      'Could not load the VM Manager page.\n'
                      'Check your internet connection and that GitHub Pages is enabled.',
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 16),
                    FilledButton.icon(
                      onPressed: _reload,
                      icon: const Icon(Icons.refresh),
                      label: const Text('Retry'),
                    ),
                  ],
                ),
              ),
            ),
          // Pull the status bar out of the black VM canvas on notched phones.
          if (Platform.isAndroid)
            SafeArea(
              top: true,
              bottom: false,
              child: Container(height: 0),
            ),
        ],
      ),
    );
  }
}
