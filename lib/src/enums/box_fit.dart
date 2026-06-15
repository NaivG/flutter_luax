import 'package:flutter/painting.dart';

import '../widget/lua_enum.dart';

/// Lua binding for `BoxFit`. Exposes the seven BoxFit values as a global
/// Lua table. Numeric ordering matches `BoxFit.values` — see
/// `dart:ui` for the canonical index layout.
class BoxFitEnum extends LuaEnum<BoxFit> {
  const BoxFitEnum();

  @override
  String get name => 'BoxFit';

  @override
  List<BoxFit> get values => BoxFit.values;

  @override
  BoxFit get fallback => BoxFit.fill;
}
