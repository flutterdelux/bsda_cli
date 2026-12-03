import 'package:freezed_annotation/freezed_annotation.dart';

part 'token_meta.freezed.dart';
part 'token_meta.g.dart';

@freezed
abstract class TokenMeta with _$TokenMeta {
  const factory TokenMeta({
    required String accessToken,
    required String refreshToken,
    required String tokenType,
    required int expiresIn,
  }) = _TokenMeta;

  factory TokenMeta.fromJson(Map<String, dynamic> json) =>
      _$TokenMetaFromJson(json);
}
