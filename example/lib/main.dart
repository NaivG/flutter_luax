import 'package:flutter/material.dart';
import 'package:flutter_luax/flutter_luax.dart';
import 'package:luax/lua.dart';

void main() => runApp(const MyApp());

/// Minimal demo of `flutter_luax`.
///
/// The app loads a Lua UI from a public URL (gist or raw GitHub), falling
/// back to the bundled `assets/demo.lua` if the network call fails. The
/// FAB toggles between two top-level Lua functions to demonstrate
/// re-rendering from a different Lua entry point.
class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  /// Public URL to fetch a remote Lua UI from. Swap this for a gist or
  /// raw GitHub URL to test the remote-script workflow. Set to null to
  /// always fall back to the bundled asset.
  static const Uri? _remoteUrl = null;

  LuaState? _ls;
  bool _alt = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final src = await _fetchScript();
      final ls = LuaState.newState();
      ls.openLibs();
      FlutterLua.open(ls);
      FlutterWidget.open(ls);
      ls.doString(src);
      if (!mounted) return;
      setState(() => _ls = ls);
    } catch (e, st) {
      debugPrint('flutter_luax example failed: $e\n$st');
      if (!mounted) return;
      setState(() => _error = e.toString());
    }
  }

  Future<String> _fetchScript() async {
    const url = _remoteUrl;
    if (url != null) {
      try {
        return await LuaxScriptLoader.fromUrl(url);
      } catch (e) {
        debugPrint('Remote load failed, falling back to asset: $e');
      }
    }
    return LuaxScriptLoader.fromAsset('assets/demo.lua');
  }

  @override
  Widget build(BuildContext context) {
    if (_error != null) {
      return MaterialApp(
        home: Scaffold(
          body: Center(child: Text('Error: $_error')),
        ),
      );
    }
    final ls = _ls;
    if (ls == null) {
      return const MaterialApp(
        home: Scaffold(body: Center(child: CircularProgressIndicator())),
      );
    }
    return MaterialApp(
      home: Scaffold(
        // The Lua-defined content goes in the body, while the FAB stays
        // in the host so the user always has a way to swap content.
        body: SafeArea(
          child: FlutterWidget.findViewByName<Widget>(
            ls,
            _alt ? 'getContentAlt' : 'getContent',
          ),
        ),
        floatingActionButton: FloatingActionButton(
          onPressed: () => setState(() => _alt = !_alt),
          tooltip: 'Swap Lua function',
          child: const Icon(Icons.swap_horiz),
        ),
      ),
    );
  }
}
