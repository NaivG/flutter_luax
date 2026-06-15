import 'package:flutter/widgets.dart';
import 'package:luax/lua.dart';

import 'lua_widget.dart';

/// Lua binding for `GestureDetector`. Constructor:
///
/// ```lua
/// GestureDetector:new({
///   onTap = function() flutter.debugPrint("tapped") end,
///   child = Text:new("click me"),
/// })
/// ```
///
/// Exposes a single instance method, `:id()`, which returns the identity
/// hash code of the underlying widget.
class LuaGestureDetector extends LuaWidget<GestureDetector> {
  const LuaGestureDetector();

  @override
  String get name => 'GestureDetector';

  @override
  String get className => 'GestureDetectorClass';

  @override
  Map<String, DartFunction?> get members => <String, DartFunction?>{
        'id': _id,
      };

  static int _id(LuaState ls) {
    final w = ls.toUserdata<Widget>(1)?.data;
    ls.pushInteger(identityHashCode(w));
    return 1;
  }

  @override
  GestureDetector build(LuaState ls) {
    final onTapRef = readFunctionRef(ls, 'onTap');
    final child = readChild(ls, 'child');
    ls.setTop(0);

    return GestureDetector(
      onTap: onTapRef == -1
          ? null
          : () {
              ls.rawGetI(luaRegistryIndex, onTapRef);
              ls.pCall(0, 0, 0);
              ls.pop(1);
            },
      child: child,
    );
  }
}
