import 'package:flutter/widgets.dart';
import 'package:luax/lua.dart';

import '../parameter_exception.dart';

/// Base class for binding a Flutter widget to a Lua constructor.
///
/// Subclasses declare the [name] (Lua global), the [className] (Lua
/// metatable), and a [build] function that reads arguments off the stack
/// and returns the widget. Everything else — metatable wiring, `:new`
/// dispatch, userdata wrapping, registration — is handled here.
///
/// Example:
///
/// ```dart
/// class LuaText extends LuaWidget<Text> {
///   const LuaText();
///   @override String get name      => 'Text';
///   @override String get className => 'TextClass';
///   @override Text build(LuaState ls) => Text(ls.checkString(1));
/// }
/// ```
abstract class LuaWidget<T extends Widget> {
  const LuaWidget();

  /// Lua global name (e.g. `"Text"`, `"Row"`, `"Container"`).
  String get name;

  /// Lua class metatable name (e.g. `"TextClass"`). Used to attach
  /// metatable-backed userdata so `obj:method()` resolves correctly.
  String get className;

  /// Metatable members (instance methods). Empty by default.
  Map<String, DartFunction?> get members => const {};

  /// Static methods on the class table. Defaults to a single `:new`.
  ///
  /// Override to expose multiple constructors (e.g. `Image:asset`,
  /// `Image:file`, `Image:network`, `Image:memory`) and drop `:new`.
  Map<String, DartFunction?> get statics => <String, DartFunction?>{
        'new': _newWrap,
      };

  /// Read constructor arguments off the stack and build a [T].
  ///
  /// The top of the stack is the argument (typically a Lua table, but
  /// `Text:new("foo")` passes a bare string). Use [setTop] to clear the
  /// stack before returning, since argument reads can leave values pushed.
  T build(LuaState ls);

  /// Default `:new` dispatcher. Reads the argument table, calls [build],
  /// wraps the result in userdata, and attaches the class metatable.
  int _newWrap(LuaState ls) {
    if (ls.getTop() == 0) {
      throw ParameterError(
        name: 'args',
        type: 'nil',
        expected: 'table or string',
        source: '$runtimeType new',
      );
    }
    final widget = build(ls);
    final u = ls.newUserdata<T>();
    u.data = widget;
    ls.getMetatableAux(className);
    ls.setMetatable(-2);
    return 1;
  }

  int _openLib(LuaState ls) {
    ls.newMetatable(className);
    ls.pushValue(-1);
    ls.setField(-2, '__index');
    ls.setFuncs(members, 0);
    ls.newLib(statics);
    // Stack is now [metatable, libTable]. Discard the metatable so the
    // caller's single-value return only sees the lib table.
    ls.remove(-2);
    return 1;
  }

  /// Register this widget as a Lua global.
  void require(LuaState ls) {
    ls.requireF(name, _openLib, true);
    ls.pop(1);
  }
}

/// Result of parsing a flex-style argument table ({children, mainAxis*,
/// crossAxis*}). Used by `LuaRow` and `LuaColumn`.
class FlexArgs {
  const FlexArgs({
    required this.children,
    required this.alignment,
    required this.size,
    required this.cross,
  });

  final List<Widget> children;
  final MainAxisAlignment alignment;
  final MainAxisSize size;
  final CrossAxisAlignment cross;
}

/// Reads the standard flex argument table from the top of the stack and
/// returns parsed values. Assumes the top of the stack is a table.
///
/// Pops any leftover values before returning. The table itself is left
/// on the stack for the caller to clean up.
FlexArgs readFlexArgs(
  LuaState ls, {
  required MainAxisAlignment defaultAlignment,
  required MainAxisSize defaultSize,
  required CrossAxisAlignment defaultCross,
}) {
  final children = <Widget>[];
  var alignment = defaultAlignment;
  var size = defaultSize;
  var cross = defaultCross;

  // mainAxisSize
  var t = ls.getField(-1, 'mainAxisSize');
  if (t == LuaType.luaNumber) {
    final i = ls.toIntegerX(-1);
    size = i != null && i >= 0 && i < MainAxisSize.values.length
        ? MainAxisSize.values[i]
        : defaultSize;
  } else if (t != LuaType.luaNil) {
    throw ParameterError(
      name: 'mainAxisSize',
      type: ls.typeName(t),
      expected: 'int',
      source: 'flex',
    );
  }
  ls.pop(1);

  // mainAxisAlign
  t = ls.getField(-1, 'mainAxisAlign');
  if (t == LuaType.luaNumber) {
    final i = ls.toIntegerX(-1);
    alignment = i != null && i >= 0 && i < MainAxisAlignment.values.length
        ? MainAxisAlignment.values[i]
        : defaultAlignment;
  } else if (t != LuaType.luaNil) {
    throw ParameterError(
      name: 'mainAxisAlign',
      type: ls.typeName(t),
      expected: 'int',
      source: 'flex',
    );
  }
  ls.pop(1);

  // crossAxisAlign
  t = ls.getField(-1, 'crossAxisAlign');
  if (t == LuaType.luaNumber) {
    final i = ls.toIntegerX(-1);
    cross = i != null && i >= 0 && i < CrossAxisAlignment.values.length
        ? CrossAxisAlignment.values[i]
        : defaultCross;
  } else if (t != LuaType.luaNil) {
    throw ParameterError(
      name: 'crossAxisAlign',
      type: ls.typeName(t),
      expected: 'int',
      source: 'flex',
    );
  }
  ls.pop(1);

  // children
  t = ls.getField(-1, 'children');
  if (t == LuaType.luaTable) {
    final len = ls.len2(-1) ?? 0;
    for (var i = 1; i <= len; i++) {
      final ct = ls.rawGetI(-1, i);
      if (ct == LuaType.luaUserdata) {
        final w = ls.toUserdata<Widget>(-1)?.data;
        if (w != null) children.add(w);
      }
      ls.pop(1);
    }
  } else if (t != LuaType.luaNil) {
    throw ParameterError(
      name: 'children',
      type: ls.typeName(t),
      expected: 'List',
      source: 'flex',
    );
  }
  ls.pop(1);

  return FlexArgs(
    children: children,
    alignment: alignment,
    size: size,
    cross: cross,
  );
}

/// Reads a child widget field from the table on top of the stack.
/// Pops the field value. Returns `null` if the field is absent or not a
/// widget userdata.
Widget? readChild(LuaState ls, String key) {
  final t = ls.getField(-1, key);
  Widget? result;
  if (t == LuaType.luaUserdata) {
    result = ls.toUserdata<Widget>(-1)?.data as Widget?;
  } else if (t != LuaType.luaNil) {
    ls.pop(1);
    throw ParameterError(
      name: key,
      type: ls.typeName(t),
      expected: 'Widget',
      source: 'child',
    );
  }
  ls.pop(1);
  return result;
}

/// Reads a list of widget children from the table on top of the stack.
/// Pops the field value. Returns an empty list if absent.
List<Widget> readChildren(LuaState ls, String key) {
  final t = ls.getField(-1, key);
  if (t == LuaType.luaNil) {
    ls.pop(1);
    return const <Widget>[];
  }
  if (t != LuaType.luaTable) {
    ls.pop(1);
    throw ParameterError(
      name: key,
      type: ls.typeName(t),
      expected: 'List',
      source: 'children',
    );
  }
  final result = <Widget>[];
  final len = ls.len2(-1) ?? 0;
  for (var i = 1; i <= len; i++) {
    final ct = ls.rawGetI(-1, i);
    if (ct == LuaType.luaUserdata) {
      final w = ls.toUserdata<Widget>(-1)?.data;
      if (w != null) result.add(w);
    }
    ls.pop(1);
  }
  ls.pop(1);
  return result;
}

/// Reads a Lua function field and stores it in the Lua registry, returning
/// its reference id. Returns -1 if the field is absent.
int readFunctionRef(LuaState ls, String key) {
  final t = ls.getField(-1, key);
  if (t == LuaType.luaFunction) {
    return ls.ref(luaRegistryIndex);
  }
  if (t != LuaType.luaNil) {
    ls.pop(1);
    throw ParameterError(
      name: key,
      type: ls.typeName(t),
      expected: 'Function',
      source: 'callback',
    );
  }
  ls.pop(1);
  return -1;
}
