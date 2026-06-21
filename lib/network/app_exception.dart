class AppException implements Exception {
  AppException([this._message, this._description, this._code]);

  final String? _message;
  final String? _description;
  final int? _code;

  @override
  String toString() => _message ?? '';

  String? get prefix => _description;

  String? get message => _message;

  int? get code => _code;
}
