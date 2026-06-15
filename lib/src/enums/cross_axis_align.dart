import 'package:flutter/widgets.dart';

import '../widget/lua_enum.dart';

/// Lua binding for `CrossAxisAlignment`. Exposes the five alignment values
/// (`start=0`, `end=1`, `center=2`, `stretch=3`, `baseline=4`) as a
/// global Lua table.
class CrossAxisAlignEnum extends LuaEnum<CrossAxisAlignment> {
  const CrossAxisAlignEnum();

  @override
  String get name => 'CrossAxisAlign';

  @override
  List<CrossAxisAlignment> get values => CrossAxisAlignment.values;

  @override
  CrossAxisAlignment get fallback => CrossAxisAlignment.center;
}
