import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:luax/lua.dart';

import '../parameter_exception.dart';
import 'lua_widget.dart';

/// Lua binding for `Image`. Four static methods are registered; `Image:new`
/// is intentionally NOT registered — call one of the four:
///
/// ```lua
/// Image:asset("assets/x.png",     { fit = BoxFit.cover, width = 100 })
/// Image:file("/abs/path/x.png",   { fit = BoxFit.cover })
/// Image:network("https://x/y.png", { fit = BoxFit.cover })
/// Image:memory(<byte string>,    { fit = BoxFit.cover })
/// ```
class LuaImage extends LuaWidget<Image> {
  const LuaImage();

  @override
  String get name => 'Image';

  @override
  String get className => 'ImageClass';

  @override
  Map<String, DartFunction?> get statics => <String, DartFunction?>{
        'asset': _asset,
        'file': _file,
        'network': _network,
        'memory': _memory,
      };

  // `build` is required by the base class but is never called for Image
  // (no `:new` constructor is registered). Throwing here makes accidental
  // misuse loud.
  @override
  Image build(LuaState ls) => throw StateError(
        'Image has no :new constructor; use Image:asset, Image:file, '
        'Image:network, or Image:memory instead.',
      );

  // ---------------------------------------------------------------------
  // Static methods
  // ---------------------------------------------------------------------

  static int _asset(LuaState ls) => _build(ls, _ImageKind.asset);
  static int _file(LuaState ls) => _build(ls, _ImageKind.file);
  static int _network(LuaState ls) => _build(ls, _ImageKind.network);
  static int _memory(LuaState ls) => _build(ls, _ImageKind.memory);

  /// Common parser for all four variants. Stack layout (top → bottom):
  ///   opts table (optional, may be absent)
  ///   path string
  static int _build(LuaState ls, _ImageKind kind) {
    if (ls.getTop() == 0) {
      throw ParameterError(
        name: 'path',
        type: 'nil',
        expected: 'string',
        source: 'Image ${kind.name}',
      );
    }

    // Optional opts table on top of the path.
    BoxFit? fit;
    double? width;
    double? height;
    if (ls.isTable(-1)) {
      final t = ls.getField(-1, 'fit');
      if (t == LuaType.luaNumber) {
        final i = ls.toIntegerX(-1);
        fit = (i != null && i >= 0 && i < BoxFit.values.length)
            ? BoxFit.values[i]
            : null;
      } else if (t != LuaType.luaNil) {
        ls.pop(1);
        throw ParameterError(
          name: 'fit',
          type: ls.typeName(t),
          expected: 'int (BoxFit)',
          source: 'Image ${kind.name}',
        );
      }
      ls.pop(1);

      final w = ls.getField(-1, 'width');
      if (w == LuaType.luaNumber) {
        width = ls.toNumber(-1).toDouble();
      } else if (w != LuaType.luaNil) {
        ls.pop(1);
        throw ParameterError(
          name: 'width',
          type: ls.typeName(w),
          expected: 'number',
          source: 'Image ${kind.name}',
        );
      }
      ls.pop(1);

      final h = ls.getField(-1, 'height');
      if (h == LuaType.luaNumber) {
        height = ls.toNumber(-1).toDouble();
      } else if (h != LuaType.luaNil) {
        ls.pop(1);
        throw ParameterError(
          name: 'height',
          type: ls.typeName(h),
          expected: 'number',
          source: 'Image ${kind.name}',
        );
      }
      ls.pop(1);

      // Pop the opts table so the path string is on top.
      ls.pop(1);
    }

    // Path is now on top of the stack.
    if (!ls.isString(-1)) {
      throw ParameterError(
        name: 'path',
        type: ls.typeName(ls.type(-1)),
        expected: 'string',
        source: 'Image ${kind.name}',
      );
    }
    final String path = ls.toStr(-1) ?? '';
    ls.setTop(0);

    final image = switch (kind) {
      _ImageKind.asset =>
        Image.asset(path, width: width, height: height, fit: fit),
      _ImageKind.file => Image.file(
          File(path),
          width: width,
          height: height,
          fit: fit,
        ),
      _ImageKind.network =>
        Image.network(path, width: width, height: height, fit: fit),
      _ImageKind.memory => Image.memory(
          Uint8List.fromList(path.codeUnits),
          width: width,
          height: height,
          fit: fit,
        ),
    };

    final u = ls.newUserdata<Image>();
    u.data = image;
    ls.getMetatableAux('ImageClass');
    ls.setMetatable(-2);
    return 1;
  }
}

enum _ImageKind { asset, file, network, memory }
