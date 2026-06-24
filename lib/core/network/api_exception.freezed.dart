// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'api_exception.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$ApiException {





@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ApiException);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'ApiException()';
}


}

/// @nodoc
class $ApiExceptionCopyWith<$Res>  {
$ApiExceptionCopyWith(ApiException _, $Res Function(ApiException) __);
}


/// Adds pattern-matching-related methods to [ApiException].
extension ApiExceptionPatterns on ApiException {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( NetworkApiException value)?  network,TResult Function( TimeoutApiException value)?  timeout,TResult Function( ServerApiException value)?  server,TResult Function( UnknownApiException value)?  unknown,required TResult orElse(),}){
final _that = this;
switch (_that) {
case NetworkApiException() when network != null:
return network(_that);case TimeoutApiException() when timeout != null:
return timeout(_that);case ServerApiException() when server != null:
return server(_that);case UnknownApiException() when unknown != null:
return unknown(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( NetworkApiException value)  network,required TResult Function( TimeoutApiException value)  timeout,required TResult Function( ServerApiException value)  server,required TResult Function( UnknownApiException value)  unknown,}){
final _that = this;
switch (_that) {
case NetworkApiException():
return network(_that);case TimeoutApiException():
return timeout(_that);case ServerApiException():
return server(_that);case UnknownApiException():
return unknown(_that);}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( NetworkApiException value)?  network,TResult? Function( TimeoutApiException value)?  timeout,TResult? Function( ServerApiException value)?  server,TResult? Function( UnknownApiException value)?  unknown,}){
final _that = this;
switch (_that) {
case NetworkApiException() when network != null:
return network(_that);case TimeoutApiException() when timeout != null:
return timeout(_that);case ServerApiException() when server != null:
return server(_that);case UnknownApiException() when unknown != null:
return unknown(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  network,TResult Function()?  timeout,TResult Function( int statusCode,  ApiErrorType errorType,  String? message,  Map<String, String>? fieldErrors)?  server,TResult Function( Object? cause)?  unknown,required TResult orElse(),}) {final _that = this;
switch (_that) {
case NetworkApiException() when network != null:
return network();case TimeoutApiException() when timeout != null:
return timeout();case ServerApiException() when server != null:
return server(_that.statusCode,_that.errorType,_that.message,_that.fieldErrors);case UnknownApiException() when unknown != null:
return unknown(_that.cause);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  network,required TResult Function()  timeout,required TResult Function( int statusCode,  ApiErrorType errorType,  String? message,  Map<String, String>? fieldErrors)  server,required TResult Function( Object? cause)  unknown,}) {final _that = this;
switch (_that) {
case NetworkApiException():
return network();case TimeoutApiException():
return timeout();case ServerApiException():
return server(_that.statusCode,_that.errorType,_that.message,_that.fieldErrors);case UnknownApiException():
return unknown(_that.cause);}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  network,TResult? Function()?  timeout,TResult? Function( int statusCode,  ApiErrorType errorType,  String? message,  Map<String, String>? fieldErrors)?  server,TResult? Function( Object? cause)?  unknown,}) {final _that = this;
switch (_that) {
case NetworkApiException() when network != null:
return network();case TimeoutApiException() when timeout != null:
return timeout();case ServerApiException() when server != null:
return server(_that.statusCode,_that.errorType,_that.message,_that.fieldErrors);case UnknownApiException() when unknown != null:
return unknown(_that.cause);case _:
  return null;

}
}

}

/// @nodoc


class NetworkApiException implements ApiException {
  const NetworkApiException();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is NetworkApiException);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'ApiException.network()';
}


}




/// @nodoc


class TimeoutApiException implements ApiException {
  const TimeoutApiException();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is TimeoutApiException);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'ApiException.timeout()';
}


}




/// @nodoc


class ServerApiException implements ApiException {
  const ServerApiException({required this.statusCode, required this.errorType, this.message, final  Map<String, String>? fieldErrors}): _fieldErrors = fieldErrors;
  

 final  int statusCode;
 final  ApiErrorType errorType;
 final  String? message;
 final  Map<String, String>? _fieldErrors;
 Map<String, String>? get fieldErrors {
  final value = _fieldErrors;
  if (value == null) return null;
  if (_fieldErrors is EqualUnmodifiableMapView) return _fieldErrors;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(value);
}


/// Create a copy of ApiException
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ServerApiExceptionCopyWith<ServerApiException> get copyWith => _$ServerApiExceptionCopyWithImpl<ServerApiException>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ServerApiException&&(identical(other.statusCode, statusCode) || other.statusCode == statusCode)&&(identical(other.errorType, errorType) || other.errorType == errorType)&&(identical(other.message, message) || other.message == message)&&const DeepCollectionEquality().equals(other._fieldErrors, _fieldErrors));
}


@override
int get hashCode => Object.hash(runtimeType,statusCode,errorType,message,const DeepCollectionEquality().hash(_fieldErrors));

@override
String toString() {
  return 'ApiException.server(statusCode: $statusCode, errorType: $errorType, message: $message, fieldErrors: $fieldErrors)';
}


}

/// @nodoc
abstract mixin class $ServerApiExceptionCopyWith<$Res> implements $ApiExceptionCopyWith<$Res> {
  factory $ServerApiExceptionCopyWith(ServerApiException value, $Res Function(ServerApiException) _then) = _$ServerApiExceptionCopyWithImpl;
@useResult
$Res call({
 int statusCode, ApiErrorType errorType, String? message, Map<String, String>? fieldErrors
});




}
/// @nodoc
class _$ServerApiExceptionCopyWithImpl<$Res>
    implements $ServerApiExceptionCopyWith<$Res> {
  _$ServerApiExceptionCopyWithImpl(this._self, this._then);

  final ServerApiException _self;
  final $Res Function(ServerApiException) _then;

/// Create a copy of ApiException
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? statusCode = null,Object? errorType = null,Object? message = freezed,Object? fieldErrors = freezed,}) {
  return _then(ServerApiException(
statusCode: null == statusCode ? _self.statusCode : statusCode // ignore: cast_nullable_to_non_nullable
as int,errorType: null == errorType ? _self.errorType : errorType // ignore: cast_nullable_to_non_nullable
as ApiErrorType,message: freezed == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String?,fieldErrors: freezed == fieldErrors ? _self._fieldErrors : fieldErrors // ignore: cast_nullable_to_non_nullable
as Map<String, String>?,
  ));
}


}

/// @nodoc


class UnknownApiException implements ApiException {
  const UnknownApiException({this.cause});
  

 final  Object? cause;

/// Create a copy of ApiException
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$UnknownApiExceptionCopyWith<UnknownApiException> get copyWith => _$UnknownApiExceptionCopyWithImpl<UnknownApiException>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is UnknownApiException&&const DeepCollectionEquality().equals(other.cause, cause));
}


@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(cause));

@override
String toString() {
  return 'ApiException.unknown(cause: $cause)';
}


}

/// @nodoc
abstract mixin class $UnknownApiExceptionCopyWith<$Res> implements $ApiExceptionCopyWith<$Res> {
  factory $UnknownApiExceptionCopyWith(UnknownApiException value, $Res Function(UnknownApiException) _then) = _$UnknownApiExceptionCopyWithImpl;
@useResult
$Res call({
 Object? cause
});




}
/// @nodoc
class _$UnknownApiExceptionCopyWithImpl<$Res>
    implements $UnknownApiExceptionCopyWith<$Res> {
  _$UnknownApiExceptionCopyWithImpl(this._self, this._then);

  final UnknownApiException _self;
  final $Res Function(UnknownApiException) _then;

/// Create a copy of ApiException
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? cause = freezed,}) {
  return _then(UnknownApiException(
cause: freezed == cause ? _self.cause : cause ,
  ));
}


}

// dart format on
