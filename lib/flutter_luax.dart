/// Minimal Flutter widget bindings for [Luax](https://github.com/NaivG/Luax).
///
/// The public API is intentionally small:
///
/// - [FlutterLua.open] — register `flutter.*` globals (currently just
///   `flutter.debugPrint`).
/// - [FlutterWidget.open] — register every widget + enum binding.
/// - [FlutterWidget.findViewByName] — call a Lua function and unwrap the
///   resulting widget for use in `build`.
/// - [LuaxScriptLoader] — async helpers to load Lua source from a
///   bundled asset or a remote URL.
library;

export 'src/flutter_lua.dart';
export 'src/flutter_widget.dart';
export 'src/script_loader.dart';
