import 'package:flutter/widgets.dart';

import '../widget/lua_enum.dart';

/// Lua binding for `MainAxisAlignment`. Exposes the six alignment values
/// (`start=0`, `end=1`, `center=2`, `spaceBetween=3`, `spaceAround=4`,
/// `spaceEvenly=5`) as a global Lua table.
class MainAxisAlignEnum extends LuaEnum<MainAxisAlignment> {
  const MainAxisAlignEnum();

  @override
  String get name => 'MainAxisAlign';

  @override
  List<MainAxisAlignment> get values => MainAxisAlignment.values;

  @override
  MainAxisAlignment get fallback => MainAxisAlignment.start;
}
