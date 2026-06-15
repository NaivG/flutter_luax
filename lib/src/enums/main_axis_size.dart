import 'package:flutter/widgets.dart';

import '../widget/lua_enum.dart';

/// Lua binding for `MainAxisSize`. Exposes `MainAxisSize.min = 0` and
/// `MainAxisSize.max = 1` as a global Lua table.
class MainAxisSizeEnum extends LuaEnum<MainAxisSize> {
  const MainAxisSizeEnum();

  @override
  String get name => 'MainAxisSize';

  @override
  List<MainAxisSize> get values => MainAxisSize.values;

  @override
  MainAxisSize get fallback => MainAxisSize.max;
}
