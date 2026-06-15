import 'package:flutter/material.dart';
import 'package:luax/lua.dart';

import 'lua_widget.dart';

/// Lua binding for `ElevatedButton`. Constructor:
///
/// ```lua
/// ElevatedButton:new({
///   onPressed = function() flutter.debugPrint("clicked") end,
///   child     = Text:new("Press me"),
/// })
/// ```
class LuaElevatedButton extends LuaWidget<ElevatedButton> {
  const LuaElevatedButton();

  @override
  String get name => 'ElevatedButton';

  @override
  String get className => 'ElevatedButtonClass';

  @override
  ElevatedButton build(LuaState ls) {
    final onPressedRef = readFunctionRef(ls, 'onPressed');
    final child = readChild(ls, 'child');
    ls.setTop(0);

    return ElevatedButton(
      onPressed: onPressedRef == -1
          ? null
          : () {
              ls.rawGetI(luaRegistryIndex, onPressedRef);
              ls.pCall(0, 0, 0);
              ls.pop(1);
            },
      child: child,
    );
  }
}
