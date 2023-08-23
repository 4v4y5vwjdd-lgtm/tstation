/// Type for nullable parameters for copyWith functions
///
/// Reference:
///   - https://github.com/brianegan/flutter_redux/issues/40
///   - https://stackoverflow.com/a/71732563
class Optional<T> {
  final T? _value;

  const Optional(this._value);

  T? get value => _value;
}
