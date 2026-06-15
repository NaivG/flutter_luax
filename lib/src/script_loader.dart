import 'package:flutter/services.dart' show rootBundle;
import 'package:http/http.dart' as http;

/// Async helper for loading Lua source from a Flutter asset or a URL.
///
/// This is the entry point for "remote-script-driven UI" workflows: fetch
/// a `.lua` file from a CDN, `doString` it, and you've updated the UI
/// without shipping a new app binary.
class LuaxScriptLoader {
  LuaxScriptLoader._();

  /// Load a Lua script bundled in the app's assets.
  ///
  /// The asset must be declared in the consuming app's `pubspec.yaml`
  /// under `flutter.assets`. The returned [Future] resolves with the raw
  /// Lua source as a UTF-8 string.
  static Future<String> fromAsset(String path) => rootBundle.loadString(path);

  /// Fetch a Lua script from a URL.
  ///
  /// The HTTP GET request is performed with the `package:http` default
  /// client — no timeout, no retries, no caching. Throws [LuaxScriptException]
  /// if the response status is not 200.
  static Future<String> fromUrl(Uri uri) async {
    final res = await http.get(uri);
    if (res.statusCode != 200) {
      throw LuaxScriptException(
        'Failed to load $uri: HTTP ${res.statusCode}',
      );
    }
    return res.body;
  }
}

/// Thrown by [LuaxScriptLoader.fromUrl] when the remote response is
/// non-200, or by callers when an asset lookup fails.
class LuaxScriptException implements Exception {
  LuaxScriptException(this.message);

  final String message;

  @override
  String toString() => 'LuaxScriptException: $message';
}
