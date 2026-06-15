import 'package:flutter/widgets.dart';
import 'package:luax/lua.dart';

import '../parameter_exception.dart';
import 'lua_widget.dart';

/// Lua binding for `Container`. Constructor:
///
/// ```lua
/// Container:new({
///   padding   = 16,             -- number => EdgeInsets.all(n)
///   padding   = {l=8, t=8, r=8, b=8},  -- table => EdgeInsets.fromLTRB
///   margin    = <same as padding>,
///   color     = 0xFF0000FF,     -- ARGB int
///   alignment = 4,              -- Alignment index
///   width     = 100,
///   height    = 50,
///   child     = <widget>,
/// })
/// ```
class LuaContainer extends LuaWidget<Container> {
  const LuaContainer();

  @override
  String get name => 'Container';

  @override
  String get className => 'ContainerClass';

  @override
  Container build(LuaState ls) {
    EdgeInsets? padding;
    EdgeInsets? margin;
    Color? color;
    AlignmentGeometry? alignment;
    double? width;
    double? height;
    Widget? child;

    var t = ls.getField(-1, 'padding');
    if (t == LuaType.luaNumber) {
      padding = EdgeInsets.all(ls.toNumber(-1).toDouble());
    } else if (t == LuaType.luaTable) {
      padding = _readEdgeInsets(ls);
    } else if (t != LuaType.luaNil) {
      ls.pop(1);
      throw ParameterError(
        name: 'padding',
        type: ls.typeName(t),
        expected: 'number or {l, t, r, b}',
        source: 'Container build',
      );
    }
    ls.pop(1);

    t = ls.getField(-1, 'margin');
    if (t == LuaType.luaNumber) {
      margin = EdgeInsets.all(ls.toNumber(-1).toDouble());
    } else if (t == LuaType.luaTable) {
      margin = _readEdgeInsets(ls);
    } else if (t != LuaType.luaNil) {
      ls.pop(1);
      throw ParameterError(
        name: 'margin',
        type: ls.typeName(t),
        expected: 'number or {l, t, r, b}',
        source: 'Container build',
      );
    }
    ls.pop(1);

    t = ls.getField(-1, 'color');
    if (t == LuaType.luaNumber) {
      color = Color(ls.toInteger(-1));
    } else if (t != LuaType.luaNil) {
      ls.pop(1);
      throw ParameterError(
        name: 'color',
        type: ls.typeName(t),
        expected: 'int (ARGB)',
        source: 'Container build',
      );
    }
    ls.pop(1);

    t = ls.getField(-1, 'alignment');
    if (t == LuaType.luaNumber) {
      alignment = _alignmentFromIndex(ls.toIntegerX(-1));
    } else if (t != LuaType.luaNil) {
      ls.pop(1);
      throw ParameterError(
        name: 'alignment',
        type: ls.typeName(t),
        expected: 'int (0..8)',
        source: 'Container build',
      );
    }
    ls.pop(1);

    t = ls.getField(-1, 'width');
    if (t == LuaType.luaNumber) {
      width = ls.toNumber(-1).toDouble();
    } else if (t != LuaType.luaNil) {
      ls.pop(1);
      throw ParameterError(
        name: 'width',
        type: ls.typeName(t),
        expected: 'number',
        source: 'Container build',
      );
    }
    ls.pop(1);

    t = ls.getField(-1, 'height');
    if (t == LuaType.luaNumber) {
      height = ls.toNumber(-1).toDouble();
    } else if (t != LuaType.luaNil) {
      ls.pop(1);
      throw ParameterError(
        name: 'height',
        type: ls.typeName(t),
        expected: 'number',
        source: 'Container build',
      );
    }
    ls.pop(1);

    child = readChild(ls, 'child');
    ls.setTop(0);

    return Container(
      padding: padding,
      margin: margin,
      color: color,
      alignment: alignment,
      width: width,
      height: height,
      child: child,
    );
  }

  /// Reads an EdgeInsets from a table on top of the stack. The table is
  /// expected to contain `l`, `t`, `r`, `b` numeric fields. The table
  /// itself is left on the stack.
  EdgeInsets _readEdgeInsets(LuaState ls) {
    double readSide(String k) {
      final t = ls.getField(-1, k);
      if (t == LuaType.luaNumber) {
        final v = ls.toNumber(-1).toDouble();
        ls.pop(1);
        return v;
      }
      ls.pop(1);
      return 0;
    }

    final l = readSide('l');
    final t = readSide('t');
    final r = readSide('r');
    final b = readSide('b');
    return EdgeInsets.fromLTRB(l, t, r, b);
  }
}

/// Maps a 0..8 integer to one of the nine [Alignment] static constants.
Alignment _alignmentFromIndex(int? i) {
  switch (i) {
    case 0:
      return Alignment.topLeft;
    case 1:
      return Alignment.topCenter;
    case 2:
      return Alignment.topRight;
    case 3:
      return Alignment.centerLeft;
    case 4:
      return Alignment.center;
    case 5:
      return Alignment.centerRight;
    case 6:
      return Alignment.bottomLeft;
    case 7:
      return Alignment.bottomCenter;
    case 8:
      return Alignment.bottomRight;
    default:
      return Alignment.center;
  }
}
