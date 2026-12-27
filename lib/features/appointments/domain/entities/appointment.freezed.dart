// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'appointment.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$Appointment {

 String get id; String get recipientId; String get title; DateTime get startsAt; String get timeZone; List<String> get caregiverUids; AppointmentStatus get status; String get createdByUid; String? get clinicianName; String? get location; String? get notes; String? get completedByUid; DateTime? get completedAt; DateTime? get createdAt; DateTime? get updatedAt;
/// Create a copy of Appointment
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AppointmentCopyWith<Appointment> get copyWith => _$AppointmentCopyWithImpl<Appointment>(this as Appointment, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as Appointment;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Appointment&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.recipientId, _this.recipientId) || other.recipientId == _this.recipientId)&&(identical(other.title, _this.title) || other.title == _this.title)&&(identical(other.startsAt, _this.startsAt) || other.startsAt == _this.startsAt)&&(identical(other.timeZone, _this.timeZone) || other.timeZone == _this.timeZone)&&const DeepCollectionEquality().equals(other.caregiverUids, _this.caregiverUids)&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.createdByUid, _this.createdByUid) || other.createdByUid == _this.createdByUid)&&(identical(other.clinicianName, _this.clinicianName) || other.clinicianName == _this.clinicianName)&&(identical(other.location, _this.location) || other.location == _this.location)&&(identical(other.notes, _this.notes) || other.notes == _this.notes)&&(identical(other.completedByUid, _this.completedByUid) || other.completedByUid == _this.completedByUid)&&(identical(other.completedAt, _this.completedAt) || other.completedAt == _this.completedAt)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt)&&(identical(other.updatedAt, _this.updatedAt) || other.updatedAt == _this.updatedAt));
}


@override
int get hashCode {
  final _this = this as Appointment;
  return Object.hash(runtimeType,_this.id,_this.recipientId,_this.title,_this.startsAt,_this.timeZone,const DeepCollectionEquality().hash(_this.caregiverUids),_this.status,_this.createdByUid,_this.clinicianName,_this.location,_this.notes,_this.completedByUid,_this.completedAt,_this.createdAt,_this.updatedAt);
}

@override
String toString() {
  final _this = this as Appointment;
  return 'Appointment(id: ${_this.id}, recipientId: ${_this.recipientId}, title: ${_this.title}, startsAt: ${_this.startsAt}, timeZone: ${_this.timeZone}, caregiverUids: ${_this.caregiverUids}, status: ${_this.status}, createdByUid: ${_this.createdByUid}, clinicianName: ${_this.clinicianName}, location: ${_this.location}, notes: ${_this.notes}, completedByUid: ${_this.completedByUid}, completedAt: ${_this.completedAt}, createdAt: ${_this.createdAt}, updatedAt: ${_this.updatedAt})';
}


}

/// @nodoc
abstract mixin class $AppointmentCopyWith<$Res>  {
  factory $AppointmentCopyWith(Appointment value, $Res Function(Appointment) _then) = _$AppointmentCopyWithImpl;
@useResult
$Res call({
 String id, String recipientId, String title, DateTime startsAt, String timeZone, List<String> caregiverUids, AppointmentStatus status, String createdByUid, String? clinicianName, String? location, String? notes, String? completedByUid, DateTime? completedAt, DateTime? createdAt, DateTime? updatedAt
});




}
/// @nodoc
class _$AppointmentCopyWithImpl<$Res>
    implements $AppointmentCopyWith<$Res> {
  _$AppointmentCopyWithImpl(this._self, this._then);

  final Appointment _self;
  final $Res Function(Appointment) _then;

/// Create a copy of Appointment
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? recipientId = null,Object? title = null,Object? startsAt = null,Object? timeZone = null,Object? caregiverUids = null,Object? status = null,Object? createdByUid = null,Object? clinicianName = freezed,Object? location = freezed,Object? notes = freezed,Object? completedByUid = freezed,Object? completedAt = freezed,Object? createdAt = freezed,Object? updatedAt = freezed,}) {
  return _then(Appointment(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,recipientId: null == recipientId ? _self.recipientId : recipientId // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,startsAt: null == startsAt ? _self.startsAt : startsAt // ignore: cast_nullable_to_non_nullable
as DateTime,timeZone: null == timeZone ? _self.timeZone : timeZone // ignore: cast_nullable_to_non_nullable
as String,caregiverUids: null == caregiverUids ? _self.caregiverUids : caregiverUids // ignore: cast_nullable_to_non_nullable
as List<String>,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as AppointmentStatus,createdByUid: null == createdByUid ? _self.createdByUid : createdByUid // ignore: cast_nullable_to_non_nullable
as String,clinicianName: freezed == clinicianName ? _self.clinicianName : clinicianName // ignore: cast_nullable_to_non_nullable
as String?,location: freezed == location ? _self.location : location // ignore: cast_nullable_to_non_nullable
as String?,notes: freezed == notes ? _self.notes : notes // ignore: cast_nullable_to_non_nullable
as String?,completedByUid: freezed == completedByUid ? _self.completedByUid : completedByUid // ignore: cast_nullable_to_non_nullable
as String?,completedAt: freezed == completedAt ? _self.completedAt : completedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,createdAt: freezed == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime?,updatedAt: freezed == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}

}


/// Adds pattern-matching-related methods to [Appointment].
extension AppointmentPatterns on Appointment {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Appointment value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Appointment() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Appointment value)  $default,){
final _that = this;
switch (_that) {
case _Appointment():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Appointment value)?  $default,){
final _that = this;
switch (_that) {
case _Appointment() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String recipientId,  String title,  DateTime startsAt,  String timeZone,  List<String> caregiverUids,  AppointmentStatus status,  String createdByUid,  String? clinicianName,  String? location,  String? notes,  String? completedByUid,  DateTime? completedAt,  DateTime? createdAt,  DateTime? updatedAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Appointment() when $default != null:
return $default(_that.id,_that.recipientId,_that.title,_that.startsAt,_that.timeZone,_that.caregiverUids,_that.status,_that.createdByUid,_that.clinicianName,_that.location,_that.notes,_that.completedByUid,_that.completedAt,_that.createdAt,_that.updatedAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String recipientId,  String title,  DateTime startsAt,  String timeZone,  List<String> caregiverUids,  AppointmentStatus status,  String createdByUid,  String? clinicianName,  String? location,  String? notes,  String? completedByUid,  DateTime? completedAt,  DateTime? createdAt,  DateTime? updatedAt)  $default,) {final _that = this;
switch (_that) {
case _Appointment():
return $default(_that.id,_that.recipientId,_that.title,_that.startsAt,_that.timeZone,_that.caregiverUids,_that.status,_that.createdByUid,_that.clinicianName,_that.location,_that.notes,_that.completedByUid,_that.completedAt,_that.createdAt,_that.updatedAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String recipientId,  String title,  DateTime startsAt,  String timeZone,  List<String> caregiverUids,  AppointmentStatus status,  String createdByUid,  String? clinicianName,  String? location,  String? notes,  String? completedByUid,  DateTime? completedAt,  DateTime? createdAt,  DateTime? updatedAt)?  $default,) {final _that = this;
switch (_that) {
case _Appointment() when $default != null:
return $default(_that.id,_that.recipientId,_that.title,_that.startsAt,_that.timeZone,_that.caregiverUids,_that.status,_that.createdByUid,_that.clinicianName,_that.location,_that.notes,_that.completedByUid,_that.completedAt,_that.createdAt,_that.updatedAt);case _:
  return null;

}
}

}

/// @nodoc


class _Appointment extends Appointment {
  const _Appointment({required this.id, required this.recipientId, required this.title, required this.startsAt, required this.timeZone, required  List<String> caregiverUids, required this.status, required this.createdByUid, this.clinicianName, this.location, this.notes, this.completedByUid, this.completedAt, this.createdAt, this.updatedAt}): _caregiverUids = caregiverUids,super._();
  

@override final  String id;
@override final  String recipientId;
@override final  String title;
@override final  DateTime startsAt;
@override final  String timeZone;
 final  List<String> _caregiverUids;
@override List<String> get caregiverUids {
  if (_caregiverUids is EqualUnmodifiableListView) return _caregiverUids;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_caregiverUids);
}

@override final  AppointmentStatus status;
@override final  String createdByUid;
@override final  String? clinicianName;
@override final  String? location;
@override final  String? notes;
@override final  String? completedByUid;
@override final  DateTime? completedAt;
@override final  DateTime? createdAt;
@override final  DateTime? updatedAt;

/// Create a copy of Appointment
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AppointmentCopyWith<_Appointment> get copyWith => __$AppointmentCopyWithImpl<_Appointment>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Appointment&&(identical(other.id, id) || other.id == id)&&(identical(other.recipientId, recipientId) || other.recipientId == recipientId)&&(identical(other.title, title) || other.title == title)&&(identical(other.startsAt, startsAt) || other.startsAt == startsAt)&&(identical(other.timeZone, timeZone) || other.timeZone == timeZone)&&const DeepCollectionEquality().equals(other.caregiverUids, _caregiverUids)&&(identical(other.status, status) || other.status == status)&&(identical(other.createdByUid, createdByUid) || other.createdByUid == createdByUid)&&(identical(other.clinicianName, clinicianName) || other.clinicianName == clinicianName)&&(identical(other.location, location) || other.location == location)&&(identical(other.notes, notes) || other.notes == notes)&&(identical(other.completedByUid, completedByUid) || other.completedByUid == completedByUid)&&(identical(other.completedAt, completedAt) || other.completedAt == completedAt)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt));
}


@override
int get hashCode {
    return Object.hash(runtimeType,id,recipientId,title,startsAt,timeZone,const DeepCollectionEquality().hash(_caregiverUids),status,createdByUid,clinicianName,location,notes,completedByUid,completedAt,createdAt,updatedAt);
}

@override
String toString() {
    return 'Appointment(id: $id, recipientId: $recipientId, title: $title, startsAt: $startsAt, timeZone: $timeZone, caregiverUids: $caregiverUids, status: $status, createdByUid: $createdByUid, clinicianName: $clinicianName, location: $location, notes: $notes, completedByUid: $completedByUid, completedAt: $completedAt, createdAt: $createdAt, updatedAt: $updatedAt)';
}


}

/// @nodoc
abstract mixin class _$AppointmentCopyWith<$Res> implements $AppointmentCopyWith<$Res> {
  factory _$AppointmentCopyWith(_Appointment value, $Res Function(_Appointment) _then) = __$AppointmentCopyWithImpl;
@override @useResult
$Res call({
 String id, String recipientId, String title, DateTime startsAt, String timeZone, List<String> caregiverUids, AppointmentStatus status, String createdByUid, String? clinicianName, String? location, String? notes, String? completedByUid, DateTime? completedAt, DateTime? createdAt, DateTime? updatedAt
});




}
/// @nodoc
class __$AppointmentCopyWithImpl<$Res>
    implements _$AppointmentCopyWith<$Res> {
  __$AppointmentCopyWithImpl(this._self, this._then);

  final _Appointment _self;
  final $Res Function(_Appointment) _then;

/// Create a copy of Appointment
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? recipientId = null,Object? title = null,Object? startsAt = null,Object? timeZone = null,Object? caregiverUids = null,Object? status = null,Object? createdByUid = null,Object? clinicianName = freezed,Object? location = freezed,Object? notes = freezed,Object? completedByUid = freezed,Object? completedAt = freezed,Object? createdAt = freezed,Object? updatedAt = freezed,}) {
  return _then(_Appointment(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,recipientId: null == recipientId ? _self.recipientId : recipientId // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,startsAt: null == startsAt ? _self.startsAt : startsAt // ignore: cast_nullable_to_non_nullable
as DateTime,timeZone: null == timeZone ? _self.timeZone : timeZone // ignore: cast_nullable_to_non_nullable
as String,caregiverUids: null == caregiverUids ? _self._caregiverUids : caregiverUids // ignore: cast_nullable_to_non_nullable
as List<String>,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as AppointmentStatus,createdByUid: null == createdByUid ? _self.createdByUid : createdByUid // ignore: cast_nullable_to_non_nullable
as String,clinicianName: freezed == clinicianName ? _self.clinicianName : clinicianName // ignore: cast_nullable_to_non_nullable
as String?,location: freezed == location ? _self.location : location // ignore: cast_nullable_to_non_nullable
as String?,notes: freezed == notes ? _self.notes : notes // ignore: cast_nullable_to_non_nullable
as String?,completedByUid: freezed == completedByUid ? _self.completedByUid : completedByUid // ignore: cast_nullable_to_non_nullable
as String?,completedAt: freezed == completedAt ? _self.completedAt : completedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,createdAt: freezed == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime?,updatedAt: freezed == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}


}

// dart format on
