import 'package:flutter/widgets.dart';
import 'package:luax/lua.dart';

import '../parameter_exception.dart';
import 'lua_widget.dart';

/// Lua binding for `Text`. Constructor: `Text:new(string)`.
class LuaText extends LuaWidget<Text> {
  const LuaText();

  @override
  String get name => 'Text';

  @override
  String get className => 'TextClass';

  @override
  Text build(LuaState ls) {
    // Read the top of the stack, not arg 1. For `Text:new("hi")` the
    // implicit `Text` self is at position 1; "hi" is at the top.
    final t = ls.type(-1);
    if (t != LuaType.luaString) {
      ls.setTop(0);
      throw ParameterError(
        name: 'arg',
        type: ls.typeName(t),
        expected: 'string',
        source: 'Text build',
      );
    }
    final s = ls.toStr(-1) ?? '';
    ls.setTop(0);
    return Text(s);
  }
}
