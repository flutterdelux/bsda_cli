import 'package:freezed_annotation/freezed_annotation.dart';

part 'response_body.freezed.dart';
part 'response_body.g.dart';

@Freezed()
sealed class ResponseBody with _$ResponseBody {
  const ResponseBody._();

  const factory ResponseBody.success({
    required String message,
    Map<String, dynamic>? meta,
    dynamic data,
  }) = _ResponseBodySuccess;

  const factory ResponseBody.error({
    required String message,
    required String code,
    List<String>? errors,
  }) = _ResponseBodyError;

  factory ResponseBody.fromJson(Map<String, dynamic> json) =>
      _$ResponseBodyFromJson(json);

  Map<String, dynamic> toOrderedJson() {
    final rawMap = toJson();

    return {
      if (rawMap.containsKey('message')) 'message': rawMap['message'],
      if (rawMap.containsKey('meta')) 'meta': rawMap['meta'],
      if (rawMap.containsKey('data')) 'data': rawMap['data'],
      if (rawMap.containsKey('code')) 'code': rawMap['code'],
      if (rawMap.containsKey('errors')) 'errors': rawMap['errors'],
    };
  }
}
