import 'package:flutter/widgets.dart';
import 'package:luax/lua.dart';

import 'lua_widget.dart';

/// Lua binding for `Column`. Constructor: `Column:new({children,
/// mainAxisAlign, mainAxisSize, crossAxisAlign})`.
class LuaColumn extends LuaWidget<Column> {
  const LuaColumn();

  @override
  String get name => 'Column';

  @override
  String get className => 'ColumnClass';

  @override
  Column build(LuaState ls) {
    final args = readFlexArgs(
      ls,
      defaultAlignment: MainAxisAlignment.start,
      defaultSize: MainAxisSize.max,
      defaultCross: CrossAxisAlignment.center,
    );
    ls.setTop(0);
    return Column(
      mainAxisAlignment: args.alignment,
      mainAxisSize: args.size,
      crossAxisAlignment: args.cross,
      children: args.children,
    );
  }
}
