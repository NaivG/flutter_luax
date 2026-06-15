import 'package:flutter/material.dart';
import 'package:luax/lua.dart';

import 'lua_widget.dart';

/// Lua binding for `AppBar`. Constructor:
///
/// ```lua
/// AppBar:new({
///   title   = Text:new("Hello"),
///   actions = { Icon:new(...), Icon:new(...) },
/// })
/// ```
class LuaAppBar extends LuaWidget<AppBar> {
  const LuaAppBar();

  @override
  String get name => 'AppBar';

  @override
  String get className => 'AppBarClass';

  @override
  AppBar build(LuaState ls) {
    final title = readChild(ls, 'title');
    final actions = readChildren(ls, 'actions');
    ls.setTop(0);
    return AppBar(
      title: title,
      actions: actions.isEmpty ? null : actions.cast<Widget>(),
    );
  }
}
