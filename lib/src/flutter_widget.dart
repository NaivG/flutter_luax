import 'package:flutter/widgets.dart';
import 'package:luax/lua.dart';

import 'enums/box_fit.dart';
import 'enums/cross_axis_align.dart';
import 'enums/main_axis_align.dart';
import 'enums/main_axis_size.dart';
import 'widget/lua_enum.dart';
import 'widget/lua_widget.dart';
import 'widget/lua_app_bar.dart';
import 'widget/lua_column.dart';
import 'widget/lua_container.dart';
import 'widget/lua_elevated_button.dart';
import 'widget/lua_gesture_detector.dart';
import 'widget/lua_image.dart';
import 'widget/lua_list_view.dart';
import 'widget/lua_row.dart';
import 'widget/lua_scaffold.dart';
import 'widget/lua_text.dart';

/// Registry of Flutter widgets and enums exposed to Lua scripts.
///
/// Use [open] to register every binding on a [LuaState]. After that, Lua
/// can construct widgets like `Scaffold:new({...})` and enums can be
/// referenced as tables (`MainAxisAlign.center`).
///
/// Use [findViewByName] to render a top-level Lua function as a Flutter
/// widget — typical usage is to define `function getContent() ... end`
/// in your Lua script and call `findViewByName(ls, 'getContent')` from
/// your `build` method.
class FlutterWidget {
  FlutterWidget._();

  /// All widget bindings registered by [open]. Order is not significant.
  static const List<LuaWidget<dynamic>> _widgetBindings = <LuaWidget<dynamic>>[
    LuaText(),
    LuaContainer(),
    LuaScaffold(),
    LuaAppBar(),
    LuaElevatedButton(),
    LuaListView(),
    LuaImage(),
    LuaRow(),
    LuaColumn(),
    LuaGestureDetector(),
  ];

  /// All enum bindings registered by [open]. Order is not significant.
  static const List<LuaEnum<dynamic>> _enumBindings = <LuaEnum<dynamic>>[
    MainAxisSizeEnum(),
    MainAxisAlignEnum(),
    CrossAxisAlignEnum(),
    BoxFitEnum(),
  ];

  /// Register every widget and enum binding on [ls].
  static void open(LuaState ls) {
    for (final b in _widgetBindings) {
      b.require(ls);
    }
    for (final e in _enumBindings) {
      e.require(ls);
    }
  }

  /// Look up the global Lua function [name], call it with no arguments,
  /// and return the resulting widget (a [Userdata] unwrapped).
  ///
  /// Throws [StateError] if [name] is not a function, or if the function
  /// does not return a widget userdata.
  static T findViewByName<T extends Widget>(LuaState ls, String name) {
    final t = ls.getGlobal(name);
    if (t != LuaType.luaFunction) {
      throw StateError(
        'FlutterWidget.findViewByName: "$name" is not a Lua function '
        '(got ${ls.typeName(t)}).',
      );
    }
    ls.pCall(0, 1, 0);
    if (!ls.isUserdata(-1)) {
      ls.setTop(0);
      throw StateError(
        'FlutterWidget.findViewByName: Lua function "$name" did not return '
        'a widget userdata.',
      );
    }
    final w = ls.toUserdata<T>(-1)?.data;
    ls.setTop(0);
    if (w == null) {
      throw StateError(
        'FlutterWidget.findViewByName: Lua function "$name" did not return '
        'a widget userdata.',
      );
    }
    return w;
  }
}
