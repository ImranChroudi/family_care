// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'family_invitation.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$FamilyInvitation {

 String get id; String get email; String get role; InvitationStatus get status; DateTime? get expiresAt; DateTime? get createdAt;
/// Create a copy of FamilyInvitation
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$FamilyInvitationCopyWith<FamilyInvitation> get copyWith => _$FamilyInvitationCopyWithImpl<FamilyInvitation>(this as FamilyInvitation, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as FamilyInvitation;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is FamilyInvitation&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.email, _this.email) || other.email == _this.email)&&(identical(other.role, _this.role) || other.role == _this.role)&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.expiresAt, _this.expiresAt) || other.expiresAt == _this.expiresAt)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt));
}


@override
int get hashCode {
  final _this = this as FamilyInvitation;
  return Object.hash(runtimeType,_this.id,_this.email,_this.role,_this.status,_this.expiresAt,_this.createdAt);
}

@override
String toString() {
  final _this = this as FamilyInvitation;
  return 'FamilyInvitation(id: ${_this.id}, email: ${_this.email}, role: ${_this.role}, status: ${_this.status}, expiresAt: ${_this.expiresAt}, createdAt: ${_this.createdAt})';
}


}

/// @nodoc
abstract mixin class $FamilyInvitationCopyWith<$Res>  {
  factory $FamilyInvitationCopyWith(FamilyInvitation value, $Res Function(FamilyInvitation) _then) = _$FamilyInvitationCopyWithImpl;
@useResult
$Res call({
 String id, String email, String role, InvitationStatus status, DateTime? expiresAt, DateTime? createdAt
});




}
/// @nodoc
class _$FamilyInvitationCopyWithImpl<$Res>
    implements $FamilyInvitationCopyWith<$Res> {
  _$FamilyInvitationCopyWithImpl(this._self, this._then);

  final FamilyInvitation _self;
  final $Res Function(FamilyInvitation) _then;

/// Create a copy of FamilyInvitation
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? email = null,Object? role = null,Object? status = null,Object? expiresAt = freezed,Object? createdAt = freezed,}) {
  return _then(FamilyInvitation(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,email: null == email ? _self.email : email // ignore: cast_nullable_to_non_nullable
as String,role: null == role ? _self.role : role // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as InvitationStatus,expiresAt: freezed == expiresAt ? _self.expiresAt : expiresAt // ignore: cast_nullable_to_non_nullable
as DateTime?,createdAt: freezed == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}

}


/// Adds pattern-matching-related methods to [FamilyInvitation].
extension FamilyInvitationPatterns on FamilyInvitation {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _FamilyInvitation value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _FamilyInvitation() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _FamilyInvitation value)  $default,){
final _that = this;
switch (_that) {
case _FamilyInvitation():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _FamilyInvitation value)?  $default,){
final _that = this;
switch (_that) {
case _FamilyInvitation() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String email,  String role,  InvitationStatus status,  DateTime? expiresAt,  DateTime? createdAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _FamilyInvitation() when $default != null:
return $default(_that.id,_that.email,_that.role,_that.status,_that.expiresAt,_that.createdAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String email,  String role,  InvitationStatus status,  DateTime? expiresAt,  DateTime? createdAt)  $default,) {final _that = this;
switch (_that) {
case _FamilyInvitation():
return $default(_that.id,_that.email,_that.role,_that.status,_that.expiresAt,_that.createdAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String email,  String role,  InvitationStatus status,  DateTime? expiresAt,  DateTime? createdAt)?  $default,) {final _that = this;
switch (_that) {
case _FamilyInvitation() when $default != null:
return $default(_that.id,_that.email,_that.role,_that.status,_that.expiresAt,_that.createdAt);case _:
  return null;

}
}

}

/// @nodoc


class _FamilyInvitation implements FamilyInvitation {
  const _FamilyInvitation({required this.id, required this.email, required this.role, required this.status, this.expiresAt, this.createdAt});
  

@override final  String id;
@override final  String email;
@override final  String role;
@override final  InvitationStatus status;
@override final  DateTime? expiresAt;
@override final  DateTime? createdAt;

/// Create a copy of FamilyInvitation
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$FamilyInvitationCopyWith<_FamilyInvitation> get copyWith => __$FamilyInvitationCopyWithImpl<_FamilyInvitation>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _FamilyInvitation&&(identical(other.id, id) || other.id == id)&&(identical(other.email, email) || other.email == email)&&(identical(other.role, role) || other.role == role)&&(identical(other.status, status) || other.status == status)&&(identical(other.expiresAt, expiresAt) || other.expiresAt == expiresAt)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt));
}


@override
int get hashCode {
    return Object.hash(runtimeType,id,email,role,status,expiresAt,createdAt);
}

@override
String toString() {
    return 'FamilyInvitation(id: $id, email: $email, role: $role, status: $status, expiresAt: $expiresAt, createdAt: $createdAt)';
}


}

/// @nodoc
abstract mixin class _$FamilyInvitationCopyWith<$Res> implements $FamilyInvitationCopyWith<$Res> {
  factory _$FamilyInvitationCopyWith(_FamilyInvitation value, $Res Function(_FamilyInvitation) _then) = __$FamilyInvitationCopyWithImpl;
@override @useResult
$Res call({
 String id, String email, String role, InvitationStatus status, DateTime? expiresAt, DateTime? createdAt
});




}
/// @nodoc
class __$FamilyInvitationCopyWithImpl<$Res>
    implements _$FamilyInvitationCopyWith<$Res> {
  __$FamilyInvitationCopyWithImpl(this._self, this._then);

  final _FamilyInvitation _self;
  final $Res Function(_FamilyInvitation) _then;

/// Create a copy of FamilyInvitation
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? email = null,Object? role = null,Object? status = null,Object? expiresAt = freezed,Object? createdAt = freezed,}) {
  return _then(_FamilyInvitation(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,email: null == email ? _self.email : email // ignore: cast_nullable_to_non_nullable
as String,role: null == role ? _self.role : role // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as InvitationStatus,expiresAt: freezed == expiresAt ? _self.expiresAt : expiresAt // ignore: cast_nullable_to_non_nullable
as DateTime?,createdAt: freezed == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}


}

// dart format on
