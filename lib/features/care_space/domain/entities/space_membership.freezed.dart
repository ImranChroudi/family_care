// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'space_membership.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$SpaceMembership {

 String get spaceId; String get spaceName; SpaceRole get role;
/// Create a copy of SpaceMembership
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SpaceMembershipCopyWith<SpaceMembership> get copyWith => _$SpaceMembershipCopyWithImpl<SpaceMembership>(this as SpaceMembership, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as SpaceMembership;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SpaceMembership&&(identical(other.spaceId, _this.spaceId) || other.spaceId == _this.spaceId)&&(identical(other.spaceName, _this.spaceName) || other.spaceName == _this.spaceName)&&(identical(other.role, _this.role) || other.role == _this.role));
}


@override
int get hashCode {
  final _this = this as SpaceMembership;
  return Object.hash(runtimeType,_this.spaceId,_this.spaceName,_this.role);
}

@override
String toString() {
  final _this = this as SpaceMembership;
  return 'SpaceMembership(spaceId: ${_this.spaceId}, spaceName: ${_this.spaceName}, role: ${_this.role})';
}


}

/// @nodoc
abstract mixin class $SpaceMembershipCopyWith<$Res>  {
  factory $SpaceMembershipCopyWith(SpaceMembership value, $Res Function(SpaceMembership) _then) = _$SpaceMembershipCopyWithImpl;
@useResult
$Res call({
 String spaceId, String spaceName, SpaceRole role
});




}
/// @nodoc
class _$SpaceMembershipCopyWithImpl<$Res>
    implements $SpaceMembershipCopyWith<$Res> {
  _$SpaceMembershipCopyWithImpl(this._self, this._then);

  final SpaceMembership _self;
  final $Res Function(SpaceMembership) _then;

/// Create a copy of SpaceMembership
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? spaceId = null,Object? spaceName = null,Object? role = null,}) {
  return _then(SpaceMembership(
spaceId: null == spaceId ? _self.spaceId : spaceId // ignore: cast_nullable_to_non_nullable
as String,spaceName: null == spaceName ? _self.spaceName : spaceName // ignore: cast_nullable_to_non_nullable
as String,role: null == role ? _self.role : role // ignore: cast_nullable_to_non_nullable
as SpaceRole,
  ));
}

}


/// Adds pattern-matching-related methods to [SpaceMembership].
extension SpaceMembershipPatterns on SpaceMembership {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SpaceMembership value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SpaceMembership() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SpaceMembership value)  $default,){
final _that = this;
switch (_that) {
case _SpaceMembership():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SpaceMembership value)?  $default,){
final _that = this;
switch (_that) {
case _SpaceMembership() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String spaceId,  String spaceName,  SpaceRole role)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SpaceMembership() when $default != null:
return $default(_that.spaceId,_that.spaceName,_that.role);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String spaceId,  String spaceName,  SpaceRole role)  $default,) {final _that = this;
switch (_that) {
case _SpaceMembership():
return $default(_that.spaceId,_that.spaceName,_that.role);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String spaceId,  String spaceName,  SpaceRole role)?  $default,) {final _that = this;
switch (_that) {
case _SpaceMembership() when $default != null:
return $default(_that.spaceId,_that.spaceName,_that.role);case _:
  return null;

}
}

}

/// @nodoc


class _SpaceMembership implements SpaceMembership {
  const _SpaceMembership({required this.spaceId, required this.spaceName, required this.role});
  

@override final  String spaceId;
@override final  String spaceName;
@override final  SpaceRole role;

/// Create a copy of SpaceMembership
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SpaceMembershipCopyWith<_SpaceMembership> get copyWith => __$SpaceMembershipCopyWithImpl<_SpaceMembership>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _SpaceMembership&&(identical(other.spaceId, spaceId) || other.spaceId == spaceId)&&(identical(other.spaceName, spaceName) || other.spaceName == spaceName)&&(identical(other.role, role) || other.role == role));
}


@override
int get hashCode {
    return Object.hash(runtimeType,spaceId,spaceName,role);
}

@override
String toString() {
    return 'SpaceMembership(spaceId: $spaceId, spaceName: $spaceName, role: $role)';
}


}

/// @nodoc
abstract mixin class _$SpaceMembershipCopyWith<$Res> implements $SpaceMembershipCopyWith<$Res> {
  factory _$SpaceMembershipCopyWith(_SpaceMembership value, $Res Function(_SpaceMembership) _then) = __$SpaceMembershipCopyWithImpl;
@override @useResult
$Res call({
 String spaceId, String spaceName, SpaceRole role
});




}
/// @nodoc
class __$SpaceMembershipCopyWithImpl<$Res>
    implements _$SpaceMembershipCopyWith<$Res> {
  __$SpaceMembershipCopyWithImpl(this._self, this._then);

  final _SpaceMembership _self;
  final $Res Function(_SpaceMembership) _then;

/// Create a copy of SpaceMembership
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? spaceId = null,Object? spaceName = null,Object? role = null,}) {
  return _then(_SpaceMembership(
spaceId: null == spaceId ? _self.spaceId : spaceId // ignore: cast_nullable_to_non_nullable
as String,spaceName: null == spaceName ? _self.spaceName : spaceName // ignore: cast_nullable_to_non_nullable
as String,role: null == role ? _self.role : role // ignore: cast_nullable_to_non_nullable
as SpaceRole,
  ));
}


}

// dart format on
