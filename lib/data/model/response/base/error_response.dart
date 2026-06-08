/// errors : [{"code":"l_name","message":"The last name field is required."},{"code":"password","message":"The password field is required."}]

class ErrorResponse {
  List<Errors>? _errors;

  List<Errors>? get errors => _errors;

  ErrorResponse({
      List<Errors>? errors}){
    _errors = errors;
}

  ErrorResponse.fromJson(dynamic json) {
    _errors = [];
    if (json is! Map) return;

    if (json["errors"] != null) {
      json["errors"].forEach((v) {
        _errors!.add(Errors.fromJson(v));
      });
    }

    if (json["message"] != null &&
        json["message"].toString().trim().isNotEmpty) {
      _errors!.add(Errors(
        code: 'message',
        message: json["message"].toString(),
      ));
    }

    json.forEach((key, value) {
      final code = key.toString();
      if (value is String &&
          value.trim().isNotEmpty &&
          (code.contains('-') || code.startsWith('auth'))) {
        final exists = _errors!.any((error) => error.message == value);
        if (!exists) {
          _errors!.add(Errors(code: code, message: value));
        }
      }
    });
  }

  Map<String, dynamic> toJson() {
    var map = <String, dynamic>{};
    if (_errors != null) {
      map["errors"] = _errors!.map((v) => v.toJson()).toList();
    }
    return map;
  }

}

/// code : "l_name"
/// message : "The last name field is required."

class Errors {
  String? _code;
  String? _message;

  String? get code => _code;
  String? get message => _message;

  Errors({
      String? code, 
      String? message}){
    _code = code;
    _message = message;
}

  Errors.fromJson(dynamic json) {
    _code = json["code"];
    _message = json["message"];
  }

  Map<String, dynamic> toJson() {
    var map = <String, dynamic>{};
    map["code"] = _code;
    map["message"] = _message;
    return map;
  }

}