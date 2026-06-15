import 'package:flutter/foundation.dart';
import 'package:luax/lua.dart';

/// Exposes the `flutter.*` global library to Lua.
///
/// Currently registers a single function:
///
/// - `flutter.debugPrint(s)` — equivalent to `dart:ui`'s [debugPrint].
///
/// Call [open] once after creating a [LuaState] (typically right after
/// `ls.openLibs()`) and before executing any Lua source that may touch
/// the `flutter` global.
class FlutterLua {
  FlutterLua._();

  static final Map<String, DartFunction> _registry = <String, DartFunction>{
    'debugPrint': _debugPrintWrap,
  };

  static int _openFlutterLib(LuaState ls) {
    ls.newLib(_registry);
    return 1;
  }

  /// Register the `flutter` global library on [ls].
  static void open(LuaState ls) {
    ls.requireF('flutter', _openFlutterLib, true);
    ls.pop(1);
  }

  static int _debugPrintWrap(LuaState ls) {
    final s = ls.checkString(1);
    debugPrint(s);
    return 0;
  }
}
