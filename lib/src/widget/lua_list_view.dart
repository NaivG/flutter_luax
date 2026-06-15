import 'package:flutter/material.dart';
import 'package:luax/lua.dart';

import '../parameter_exception.dart';
import 'lua_widget.dart';

/// Lua binding for `ListView`. Constructor:
///
/// ```lua
/// ListView:new({
///   children         = { ... },
///   scrollDirection  = 1,    -- 0 = horizontal, 1 = vertical (default)
///   padding          = 8,
/// })
/// ```
class LuaListView extends LuaWidget<ListView> {
  const LuaListView();

  @override
  String get name => 'ListView';

  @override
  String get className => 'ListViewClass';

  @override
  ListView build(LuaState ls) {
    final children = readChildren(ls, 'children');

    var axis = Axis.vertical;
    final t = ls.getField(-1, 'scrollDirection');
    if (t == LuaType.luaNumber) {
      final i = ls.toIntegerX(-1);
      if (i != null && i >= 0 && i < Axis.values.length) {
        axis = Axis.values[i];
      } else {
        ls.pop(1);
        throw ParameterError(
          name: 'scrollDirection',
          type: 'int $i',
          expected: '0 (horizontal) or 1 (vertical)',
          source: 'ListView build',
        );
      }
    } else if (t != LuaType.luaNil) {
      ls.pop(1);
      throw ParameterError(
        name: 'scrollDirection',
        type: ls.typeName(t),
        expected: 'int',
        source: 'ListView build',
      );
    }
    ls.pop(1);

    EdgeInsets? padding;
    final p = ls.getField(-1, 'padding');
    if (p == LuaType.luaNumber) {
      padding = EdgeInsets.all(ls.toNumber(-1).toDouble());
    } else if (p != LuaType.luaNil) {
      ls.pop(1);
      throw ParameterError(
        name: 'padding',
        type: ls.typeName(p),
        expected: 'number',
        source: 'ListView build',
      );
    }
    ls.pop(1);

    ls.setTop(0);
    return ListView(
      scrollDirection: axis,
      padding: padding,
      children: children,
    );
  }
}
