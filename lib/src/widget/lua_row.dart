import 'package:flutter/widgets.dart';
import 'package:luax/lua.dart';

import 'lua_widget.dart';

/// Lua binding for `Row`. Constructor: `Row:new({children, mainAxisAlign,
/// mainAxisSize, crossAxisAlign})`.
class LuaRow extends LuaWidget<Row> {
  const LuaRow();

  @override
  String get name => 'Row';

  @override
  String get className => 'RowClass';

  @override
  Row build(LuaState ls) {
    final args = readFlexArgs(
      ls,
      defaultAlignment: MainAxisAlignment.start,
      defaultSize: MainAxisSize.max,
      defaultCross: CrossAxisAlignment.center,
    );
    ls.setTop(0);
    return Row(
      mainAxisAlignment: args.alignment,
      mainAxisSize: args.size,
      crossAxisAlignment: args.cross,
      children: args.children,
    );
  }
}
