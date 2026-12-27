// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'care_recipient.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$CareRecipient {

 String get id; String get fullName; String get relationshipLabel; String get timeZone;
/// Create a copy of CareRecipient
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CareRecipientCopyWith<CareRecipient> get copyWith => _$CareRecipientCopyWithImpl<CareRecipient>(this as CareRecipient, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as CareRecipient;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CareRecipient&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.fullName, _this.fullName) || other.fullName == _this.fullName)&&(identical(other.relationshipLabel, _this.relationshipLabel) || other.relationshipLabel == _this.relationshipLabel)&&(identical(other.timeZone, _this.timeZone) || other.timeZone == _this.timeZone));
}


@override
int get hashCode {
  final _this = this as CareRecipient;
  return Object.hash(runtimeType,_this.id,_this.fullName,_this.relationshipLabel,_this.timeZone);
}

@override
String toString() {
  final _this = this as CareRecipient;
  return 'CareRecipient(id: ${_this.id}, fullName: ${_this.fullName}, relationshipLabel: ${_this.relationshipLabel}, timeZone: ${_this.timeZone})';
}


}

/// @nodoc
abstract mixin class $CareRecipientCopyWith<$Res>  {
  factory $CareRecipientCopyWith(CareRecipient value, $Res Function(CareRecipient) _then) = _$CareRecipientCopyWithImpl;
@useResult
$Res call({
 String id, String fullName, String relationshipLabel, String timeZone
});




}
/// @nodoc
class _$CareRecipientCopyWithImpl<$Res>
    implements $CareRecipientCopyWith<$Res> {
  _$CareRecipientCopyWithImpl(this._self, this._then);

  final CareRecipient _self;
  final $Res Function(CareRecipient) _then;

/// Create a copy of CareRecipient
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? fullName = null,Object? relationshipLabel = null,Object? timeZone = null,}) {
  return _then(CareRecipient(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,fullName: null == fullName ? _self.fullName : fullName // ignore: cast_nullable_to_non_nullable
as String,relationshipLabel: null == relationshipLabel ? _self.relationshipLabel : relationshipLabel // ignore: cast_nullable_to_non_nullable
as String,timeZone: null == timeZone ? _self.timeZone : timeZone // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [CareRecipient].
extension CareRecipientPatterns on CareRecipient {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _CareRecipient value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _CareRecipient() when $default != null:
return $default(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _CareRecipient value)  $default,){
final _that = this;
switch (_that) {
case _CareRecipient():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _CareRecipient value)?  $default,){
final _that = this;
switch (_that) {
case _CareRecipient() when $default != null:
return $default(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String fullName,  String relationshipLabel,  String timeZone)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _CareRecipient() when $default != null:
return $default(_that.id,_that.fullName,_that.relationshipLabel,_that.timeZone);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String fullName,  String relationshipLabel,  String timeZone)  $default,) {final _that = this;
switch (_that) {
case _CareRecipient():
return $default(_that.id,_that.fullName,_that.relationshipLabel,_that.timeZone);case _:
  throw StateError('Unexpected subclass');

}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String fullName,  String relationshipLabel,  String timeZone)?  $default,) {final _that = this;
switch (_that) {
case _CareRecipient() when $default != null:
return $default(_that.id,_that.fullName,_that.relationshipLabel,_that.timeZone);case _:
  return null;

}
}

}

/// @nodoc


class _CareRecipient implements CareRecipient {
  const _CareRecipient({required this.id, required this.fullName, required this.relationshipLabel, this.timeZone = defaultRecipientTimeZone});
  

@override final  String id;
@override final  String fullName;
@override final  String relationshipLabel;
@override@JsonKey() final  String timeZone;

/// Create a copy of CareRecipient
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CareRecipientCopyWith<_CareRecipient> get copyWith => __$CareRecipientCopyWithImpl<_CareRecipient>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _CareRecipient&&(identical(other.id, id) || other.id == id)&&(identical(other.fullName, fullName) || other.fullName == fullName)&&(identical(other.relationshipLabel, relationshipLabel) || other.relationshipLabel == relationshipLabel)&&(identical(other.timeZone, timeZone) || other.timeZone == timeZone));
}


@override
int get hashCode {
    return Object.hash(runtimeType,id,fullName,relationshipLabel,timeZone);
}

@override
String toString() {
    return 'CareRecipient(id: $id, fullName: $fullName, relationshipLabel: $relationshipLabel, timeZone: $timeZone)';
}


}

/// @nodoc
abstract mixin class _$CareRecipientCopyWith<$Res> implements $CareRecipientCopyWith<$Res> {
  factory _$CareRecipientCopyWith(_CareRecipient value, $Res Function(_CareRecipient) _then) = __$CareRecipientCopyWithImpl;
@override @useResult
$Res call({
 String id, String fullName, String relationshipLabel, String timeZone
});




}
/// @nodoc
class __$CareRecipientCopyWithImpl<$Res>
    implements _$CareRecipientCopyWith<$Res> {
  __$CareRecipientCopyWithImpl(this._self, this._then);

  final _CareRecipient _self;
  final $Res Function(_CareRecipient) _then;

/// Create a copy of CareRecipient
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? fullName = null,Object? relationshipLabel = null,Object? timeZone = null,}) {
  return _then(_CareRecipient(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,fullName: null == fullName ? _self.fullName : fullName // ignore: cast_nullable_to_non_nullable
as String,relationshipLabel: null == relationshipLabel ? _self.relationshipLabel : relationshipLabel // ignore: cast_nullable_to_non_nullable
as String,timeZone: null == timeZone ? _self.timeZone : timeZone // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
