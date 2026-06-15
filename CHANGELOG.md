## 0.1.0

- Initial release of `flutter_luax`.
- Widget bindings: `Text`, `Container`, `Scaffold`, `AppBar`, `ElevatedButton`,
  `ListView`, `Image` (asset/file/network/memory), `Row`, `Column`,
  `GestureDetector`.
- Enum bindings: `MainAxisSize`, `MainAxisAlign`, `CrossAxisAlign`, `BoxFit`.
- `LuaxScriptLoader` with `fromUrl(Uri)` and `fromAsset(String)` helpers for
  remote-script-driven UI updates.
- Base classes `LuaWidget<T>` and `LuaEnum<T>` to streamline future widget
  bindings.
