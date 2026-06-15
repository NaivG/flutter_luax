import 'package:flutter/material.dart';
import 'package:luax/lua.dart';

import 'lua_widget.dart';

/// Lua binding for `Scaffold`. Constructor:
///
/// ```lua
/// Scaffold:new({
///   appBar              = AppBar:new({...}),
///   body                = <widget>,
///   floatingActionButton = <widget>,
///   backgroundColor     = 0xFF202020,
/// })
/// ```
class LuaScaffold extends LuaWidget<Scaffold> {
  const LuaScaffold();

  @override
  String get name => 'Scaffold';

  @override
  String get className => 'ScaffoldClass';

  @override
  Scaffold build(LuaState ls) {
    final appBar = readChild(ls, 'appBar') as PreferredSizeWidget?;
    final body = readChild(ls, 'body');
    final fab = readChild(ls, 'floatingActionButton');

    Color? bg;
    final t = ls.getField(-1, 'backgroundColor');
    if (t == LuaType.luaNumber) {
      bg = Color(ls.toInteger(-1));
    } else if (t != LuaType.luaNil) {
      ls.pop(1);
    }
    ls.pop(1);

    ls.setTop(0);
    return Scaffold(
      appBar: appBar,
      body: body,
      floatingActionButton: fab,
      backgroundColor: bg,
    );
  }
}
