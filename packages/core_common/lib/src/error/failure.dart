import 'package:freezed_annotation/freezed_annotation.dart';

part 'failure.freezed.dart';

@freezed
sealed class Failure with _$Failure {
  const Failure._();

  const factory Failure.network({
    @Default('No network connection. Working offline from cache.')
    String message,
  }) = NetworkFailure;

  const factory Failure.server({
    @Default('Temporary server error occurred. Please try again.')
    String message,
    int? statusCode,
  }) = ServerFailure;

  const factory Failure.unauthorized({
    @Default('Invalid credentials or session expired.') String message,
  }) = UnauthorizedFailure;

  const factory Failure.permissionDenied({
    @Default('You do not have permission to perform this action.')
    String message,
  }) = PermissionDeniedFailure;

  const factory Failure.conflict({
    @Default('This record was updated on the server while you were offline.')
    String message,
    Object? serverData,
  }) = ConflictFailure;

  const factory Failure.validation({
    required String message,
  }) = ValidationFailure;

  const factory Failure.cache({
    @Default('Local storage error occurred.') String message,
  }) = CacheFailure;
}
