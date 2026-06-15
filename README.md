# flutter_luax

Flutter widget bindings for [Luax](https://github.com/NaivG/Luax). Lets Flutter apps dynamically update and generate their UI from local or remote Lua scripts — useful for cases where the UI changes frequently and you want to push updates without rebuilding the app.

This package is a streamlined, base-class-driven reimagining of [flutter_lua_dardo](https://github.com/arcticfox1919/flutter_lua_dardo).
It targets Luax and adds a script loader for the common "fetch a `.lua` file from a URL" workflow.

> Status: early experimental. The widget set is intentionally small. Pull requests adding more bindings (TextField, Slider, Theme, navigation, etc.) are welcome — see "Adding a widget" below.

## Usage

### 1. Add the dependency

`pubspec.yaml` of your Flutter app:

```yaml
dependencies:
  flutter_luax:
    git: https://github.com/NaivG/flutter_luax
```

(Once Luax is published to pub.dev the dependency will be a regular `flutter_luax: ^0.1.0`.)

### 2. Write a Lua UI

```lua
-- assets/demo.lua
function getContent()
  return Scaffold:new({
    appBar = AppBar:new({ title = Text:new("Luax demo") }),
    body = Container:new({
      padding = 16,
      alignment = 4, -- Alignment.center
      child = ElevatedButton:new({
        onPressed = function() flutter.debugPrint("clicked") end,
        child = Text:new("Press me"),
      }),
    }),
  })
end

function getContentAlt()
  return ListView:new({
    children = {
      Text:new("Item 1"),
      Text:new("Item 2"),
      Text:new("Item 3"),
    },
  })
end
```

### 3. Wire it up in Flutter

```dart
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_luax/flutter_luax.dart';
import 'package:luax/lua.dart';

class MyApp extends StatefulWidget {
  const MyApp({super.key});
  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  LuaState? _ls;
  bool _alt = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      // Try a remote script first, fall back to a bundled asset.
      final src = await LuaxScriptLoader.fromUrl(
            Uri.parse('https://example.com/ui.lua'),
          )
          .catchError((_) => rootBundle.loadString('assets/demo.lua'));

      final ls = LuaState.newState();
      ls.openLibs();
      FlutterLua.open(ls);
      FlutterWidget.open(ls);
      ls.doString(src);
      setState(() => _ls = ls);
    } catch (e) {
      setState(() => _error = e.toString());
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_error != null) return Text(_error!);
    final ls = _ls;
    if (ls == null) return const CircularProgressIndicator();
    return FlutterWidget.findViewByName<Widget>(
      ls,
      _alt ? 'getContentAlt' : 'getContent',
    );
  }
}
```

## API

### `FlutterLua.open(LuaState ls)`

Registers the `flutter.*` global library. Currently exposes:

- `flutter.debugPrint(s)` — equivalent to `dart:ui`'s `debugPrint`.

### `FlutterWidget.open(LuaState ls)`

Registers every widget and enum table the package knows about. See "Exposed
widgets" below for the full list.

### `FlutterWidget.findViewByName<T extends Widget>(ls, name)`

Looks up a global Lua function by `name`, calls it with no arguments, and
returns the resulting `Widget` (a `Userdata<T>` unwrapped). Throws if the
function is missing or does not return a widget.

### `LuaxScriptLoader.fromUrl(Uri uri)` / `LuaxScriptLoader.fromAsset(String path)`

Async helpers that return the Lua source as a `Future<String>`. `fromUrl` is
a thin wrapper over `package:http`; `fromAsset` uses Flutter's `rootBundle`.

## Exposed widgets

| Lua name | Constructor | Notes |
| --- | --- | --- |
| `Text` | `Text:new(string)` | |
| `Container` | `Container:new({padding, margin, color, alignment, width, height, child})` | padding/margin = EdgeInsets, alignment = int index |
| `Scaffold` | `Scaffold:new({appBar, body, floatingActionButton, backgroundColor})` | |
| `AppBar` | `AppBar:new({title, actions})` | |
| `ElevatedButton` | `ElevatedButton:new({onPressed=fn, child})` | `onPressed` is a Lua function |
| `ListView` | `ListView:new({children, scrollDirection, padding})` | `scrollDirection`: 0 = horizontal, 1 = vertical |
| `Image` | `Image:asset(path, opts?)` / `:file(path, opts?)` / `:network(url, opts?)` / `:memory(bytes, opts?)` | opts: `{fit, width, height}` |
| `Row` | `Row:new({children, mainAxisAlign, mainAxisSize, crossAxisAlign})` | |
| `Column` | `Column:new({children, ...})` | |
| `GestureDetector` | `GestureDetector:new({onTap=fn, child})` | `onTap` is a Lua function |

### Enum tables

| Lua name | Dart enum |
| --- | --- |
| `MainAxisSize` | `MainAxisSize` (`min=0`, `max=1`) |
| `MainAxisAlign` | `MainAxisAlignment` (`start=0`, `end=1`, `center=2`, `spaceBetween=3`, `spaceAround=4`, `spaceEvenly=5`) |
| `CrossAxisAlign` | `CrossAxisAlignment` (`start=0`, `end=1`, `center=2`, `stretch=3`, `baseline=4`) |
| `BoxFit` | `BoxFit` (7 values; see `dart:ui` for ordering) |

Each enum is a table whose values are integers — pass them to the relevant
widget field as numbers (e.g. `mainAxisAlign = MainAxisAlign.center`).

## Adding a widget

A widget binding is a small subclass of `LuaWidget<T>`:

```dart
import 'package:flutter/widgets.dart';
import 'package:flutter_luax/src/widget/lua_widget.dart';
import 'package:luax/lua.dart';

class LuaCenter extends LuaWidget<Center> {
  @override
  String get name => 'Center';
  @override
  String get className => 'CenterClass';

  @override
  Center build(LuaState ls) {
    final args = ls.getTop() > 0 ? ls.getField(-1, 'child') : LuaType.luaNil;
    Widget? child;
    if (args == LuaType.luaUserdata) {
      child = ls.toUserdata<Widget>(-1).data as Widget;
    }
    ls.setTop(0);
    return Center(child: child);
  }
}
```

Then register it in `FlutterWidget.open(ls)`. For enum-like types, extend
`LuaEnum<T extends Enum>`.

## Differences from `flutter_lua_dardo`

- Built on `luax`, not `lua_dardo`.
- Material widgets included: `Scaffold`, `AppBar`, `ElevatedButton`,
  `ListView`, `Container`.
- `LuaWidget<T>` and `LuaEnum<T>` base classes cut new widget bindings down
  to ~10–30 lines.
- `LuaxScriptLoader` ships with the package for remote-script workflows.

## License

Apache 2.0. See [LICENSE](LICENSE).

## Credits

References:

- [luax](https://github.com/NaivG/luax)
- [flutter_lua_dardo](https://github.com/arcticfox1919/flutter_lua_dardo)

Contributors:

- [NaivG](https://github.com/NaivG)