/// Thrown when a widget binding receives an argument of the wrong Lua type.
///
/// Carries the field name, the actual type, the expected type, and a hint
/// about which binding produced the error, so the message is actionable
/// without forcing the caller to look up a stack trace.
class ParameterError implements Exception {
  ParameterError({
    required this.name,
    required this.type,
    required this.expected,
    required this.source,
  });

  final String name;
  final String type;
  final String expected;
  final String source;

  @override
  String toString() =>
      'ParameterError(in $source: $name expected $expected, got $type)';
}
