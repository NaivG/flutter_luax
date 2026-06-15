import 'package:luax/lua.dart';

/// Base class for binding a Dart enum to a Lua table.
///
/// Subclasses declare [name] (Lua global), [values] (the enum's
/// `values` list), and [fallback] (value returned for out-of-range
/// indices). The base class handles table construction and registration.
///
/// Example:
///
/// ```dart
/// class MainAxisSizeEnum extends LuaEnum<MainAxisSize> {
///   const MainAxisSizeEnum();
///   @override String get name      => 'MainAxisSize';
///   @override List<MainAxisSize> get values => MainAxisSize.values;
///   @override MainAxisSize get fallback => MainAxisSize.max;
/// }
/// ```
abstract class LuaEnum<T extends Enum> {
  const LuaEnum();

  /// Lua global name (e.g. `"MainAxisSize"`).
  String get name;

  /// The full enum value list, in declaration order.
  List<T> get values;

  /// Returned when a Lua-side index is missing or out of range.
  T get fallback;

  /// Convert a Lua integer back into a Dart enum value. Returns [fallback]
  /// if [idx] is null, negative, or out of range.
  T fromIndex(int? idx) {
    if (idx == null || idx < 0 || idx >= values.length) return fallback;
    return values[idx];
  }

  /// Register this enum as a Lua global table. Each value `v` at index
  /// `i` is exposed as a numeric field keyed by `v.name`.
  void require(LuaState ls) {
    ls.newTable();
    for (var i = 0; i < values.length; i++) {
      ls.pushInteger(i);
      ls.setField(-2, values[i].name);
    }
    ls.setGlobal(name);
  }
}
