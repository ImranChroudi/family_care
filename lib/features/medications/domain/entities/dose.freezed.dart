// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'dose.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$Dose {

 String get id; String get medicationId; String get scheduleId; String get recipientId; String get medicationName; String get prescribedDosage; List<String> get caregiverUids; DateTime get scheduledAt; String get localDate; DoseStatus get status; String? get confirmedByUid; DateTime? get confirmedAt;
/// Create a copy of Dose
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DoseCopyWith<Dose> get copyWith => _$DoseCopyWithImpl<Dose>(this as Dose, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as Dose;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Dose&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.medicationId, _this.medicationId) || other.medicationId == _this.medicationId)&&(identical(other.scheduleId, _this.scheduleId) || other.scheduleId == _this.scheduleId)&&(identical(other.recipientId, _this.recipientId) || other.recipientId == _this.recipientId)&&(identical(other.medicationName, _this.medicationName) || other.medicationName == _this.medicationName)&&(identical(other.prescribedDosage, _this.prescribedDosage) || other.prescribedDosage == _this.prescribedDosage)&&const DeepCollectionEquality().equals(other.caregiverUids, _this.caregiverUids)&&(identical(other.scheduledAt, _this.scheduledAt) || other.scheduledAt == _this.scheduledAt)&&(identical(other.localDate, _this.localDate) || other.localDate == _this.localDate)&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.confirmedByUid, _this.confirmedByUid) || other.confirmedByUid == _this.confirmedByUid)&&(identical(other.confirmedAt, _this.confirmedAt) || other.confirmedAt == _this.confirmedAt));
}


@override
int get hashCode {
  final _this = this as Dose;
  return Object.hash(runtimeType,_this.id,_this.medicationId,_this.scheduleId,_this.recipientId,_this.medicationName,_this.prescribedDosage,const DeepCollectionEquality().hash(_this.caregiverUids),_this.scheduledAt,_this.localDate,_this.status,_this.confirmedByUid,_this.confirmedAt);
}

@override
String toString() {
  final _this = this as Dose;
  return 'Dose(id: ${_this.id}, medicationId: ${_this.medicationId}, scheduleId: ${_this.scheduleId}, recipientId: ${_this.recipientId}, medicationName: ${_this.medicationName}, prescribedDosage: ${_this.prescribedDosage}, caregiverUids: ${_this.caregiverUids}, scheduledAt: ${_this.scheduledAt}, localDate: ${_this.localDate}, status: ${_this.status}, confirmedByUid: ${_this.confirmedByUid}, confirmedAt: ${_this.confirmedAt})';
}


}

/// @nodoc
abstract mixin class $DoseCopyWith<$Res>  {
  factory $DoseCopyWith(Dose value, $Res Function(Dose) _then) = _$DoseCopyWithImpl;
@useResult
$Res call({
 String id, String medicationId, String scheduleId, String recipientId, String medicationName, String prescribedDosage, List<String> caregiverUids, DateTime scheduledAt, String localDate, DoseStatus status, String? confirmedByUid, DateTime? confirmedAt
});




}
/// @nodoc
class _$DoseCopyWithImpl<$Res>
    implements $DoseCopyWith<$Res> {
  _$DoseCopyWithImpl(this._self, this._then);

  final Dose _self;
  final $Res Function(Dose) _then;

/// Create a copy of Dose
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? medicationId = null,Object? scheduleId = null,Object? recipientId = null,Object? medicationName = null,Object? prescribedDosage = null,Object? caregiverUids = null,Object? scheduledAt = null,Object? localDate = null,Object? status = null,Object? confirmedByUid = freezed,Object? confirmedAt = freezed,}) {
  return _then(Dose(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,medicationId: null == medicationId ? _self.medicationId : medicationId // ignore: cast_nullable_to_non_nullable
as String,scheduleId: null == scheduleId ? _self.scheduleId : scheduleId // ignore: cast_nullable_to_non_nullable
as String,recipientId: null == recipientId ? _self.recipientId : recipientId // ignore: cast_nullable_to_non_nullable
as String,medicationName: null == medicationName ? _self.medicationName : medicationName // ignore: cast_nullable_to_non_nullable
as String,prescribedDosage: null == prescribedDosage ? _self.prescribedDosage : prescribedDosage // ignore: cast_nullable_to_non_nullable
as String,caregiverUids: null == caregiverUids ? _self.caregiverUids : caregiverUids // ignore: cast_nullable_to_non_nullable
as List<String>,scheduledAt: null == scheduledAt ? _self.scheduledAt : scheduledAt // ignore: cast_nullable_to_non_nullable
as DateTime,localDate: null == localDate ? _self.localDate : localDate // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as DoseStatus,confirmedByUid: freezed == confirmedByUid ? _self.confirmedByUid : confirmedByUid // ignore: cast_nullable_to_non_nullable
as String?,confirmedAt: freezed == confirmedAt ? _self.confirmedAt : confirmedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}

}


/// Adds pattern-matching-related methods to [Dose].
extension DosePatterns on Dose {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Dose value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Dose() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Dose value)  $default,){
final _that = this;
switch (_that) {
case _Dose():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Dose value)?  $default,){
final _that = this;
switch (_that) {
case _Dose() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String medicationId,  String scheduleId,  String recipientId,  String medicationName,  String prescribedDosage,  List<String> caregiverUids,  DateTime scheduledAt,  String localDate,  DoseStatus status,  String? confirmedByUid,  DateTime? confirmedAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Dose() when $default != null:
return $default(_that.id,_that.medicationId,_that.scheduleId,_that.recipientId,_that.medicationName,_that.prescribedDosage,_that.caregiverUids,_that.scheduledAt,_that.localDate,_that.status,_that.confirmedByUid,_that.confirmedAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String medicationId,  String scheduleId,  String recipientId,  String medicationName,  String prescribedDosage,  List<String> caregiverUids,  DateTime scheduledAt,  String localDate,  DoseStatus status,  String? confirmedByUid,  DateTime? confirmedAt)  $default,) {final _that = this;
switch (_that) {
case _Dose():
return $default(_that.id,_that.medicationId,_that.scheduleId,_that.recipientId,_that.medicationName,_that.prescribedDosage,_that.caregiverUids,_that.scheduledAt,_that.localDate,_that.status,_that.confirmedByUid,_that.confirmedAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String medicationId,  String scheduleId,  String recipientId,  String medicationName,  String prescribedDosage,  List<String> caregiverUids,  DateTime scheduledAt,  String localDate,  DoseStatus status,  String? confirmedByUid,  DateTime? confirmedAt)?  $default,) {final _that = this;
switch (_that) {
case _Dose() when $default != null:
return $default(_that.id,_that.medicationId,_that.scheduleId,_that.recipientId,_that.medicationName,_that.prescribedDosage,_that.caregiverUids,_that.scheduledAt,_that.localDate,_that.status,_that.confirmedByUid,_that.confirmedAt);case _:
  return null;

}
}

}

/// @nodoc


class _Dose implements Dose {
  const _Dose({required this.id, required this.medicationId, required this.scheduleId, required this.recipientId, required this.medicationName, required this.prescribedDosage, required  List<String> caregiverUids, required this.scheduledAt, required this.localDate, required this.status, this.confirmedByUid, this.confirmedAt}): _caregiverUids = caregiverUids;
  

@override final  String id;
@override final  String medicationId;
@override final  String scheduleId;
@override final  String recipientId;
@override final  String medicationName;
@override final  String prescribedDosage;
 final  List<String> _caregiverUids;
@override List<String> get caregiverUids {
  if (_caregiverUids is EqualUnmodifiableListView) return _caregiverUids;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_caregiverUids);
}

@override final  DateTime scheduledAt;
@override final  String localDate;
@override final  DoseStatus status;
@override final  String? confirmedByUid;
@override final  DateTime? confirmedAt;

/// Create a copy of Dose
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$DoseCopyWith<_Dose> get copyWith => __$DoseCopyWithImpl<_Dose>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Dose&&(identical(other.id, id) || other.id == id)&&(identical(other.medicationId, medicationId) || other.medicationId == medicationId)&&(identical(other.scheduleId, scheduleId) || other.scheduleId == scheduleId)&&(identical(other.recipientId, recipientId) || other.recipientId == recipientId)&&(identical(other.medicationName, medicationName) || other.medicationName == medicationName)&&(identical(other.prescribedDosage, prescribedDosage) || other.prescribedDosage == prescribedDosage)&&const DeepCollectionEquality().equals(other.caregiverUids, _caregiverUids)&&(identical(other.scheduledAt, scheduledAt) || other.scheduledAt == scheduledAt)&&(identical(other.localDate, localDate) || other.localDate == localDate)&&(identical(other.status, status) || other.status == status)&&(identical(other.confirmedByUid, confirmedByUid) || other.confirmedByUid == confirmedByUid)&&(identical(other.confirmedAt, confirmedAt) || other.confirmedAt == confirmedAt));
}


@override
int get hashCode {
    return Object.hash(runtimeType,id,medicationId,scheduleId,recipientId,medicationName,prescribedDosage,const DeepCollectionEquality().hash(_caregiverUids),scheduledAt,localDate,status,confirmedByUid,confirmedAt);
}

@override
String toString() {
    return 'Dose(id: $id, medicationId: $medicationId, scheduleId: $scheduleId, recipientId: $recipientId, medicationName: $medicationName, prescribedDosage: $prescribedDosage, caregiverUids: $caregiverUids, scheduledAt: $scheduledAt, localDate: $localDate, status: $status, confirmedByUid: $confirmedByUid, confirmedAt: $confirmedAt)';
}


}

/// @nodoc
abstract mixin class _$DoseCopyWith<$Res> implements $DoseCopyWith<$Res> {
  factory _$DoseCopyWith(_Dose value, $Res Function(_Dose) _then) = __$DoseCopyWithImpl;
@override @useResult
$Res call({
 String id, String medicationId, String scheduleId, String recipientId, String medicationName, String prescribedDosage, List<String> caregiverUids, DateTime scheduledAt, String localDate, DoseStatus status, String? confirmedByUid, DateTime? confirmedAt
});




}
/// @nodoc
class __$DoseCopyWithImpl<$Res>
    implements _$DoseCopyWith<$Res> {
  __$DoseCopyWithImpl(this._self, this._then);

  final _Dose _self;
  final $Res Function(_Dose) _then;

/// Create a copy of Dose
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? medicationId = null,Object? scheduleId = null,Object? recipientId = null,Object? medicationName = null,Object? prescribedDosage = null,Object? caregiverUids = null,Object? scheduledAt = null,Object? localDate = null,Object? status = null,Object? confirmedByUid = freezed,Object? confirmedAt = freezed,}) {
  return _then(_Dose(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,medicationId: null == medicationId ? _self.medicationId : medicationId // ignore: cast_nullable_to_non_nullable
as String,scheduleId: null == scheduleId ? _self.scheduleId : scheduleId // ignore: cast_nullable_to_non_nullable
as String,recipientId: null == recipientId ? _self.recipientId : recipientId // ignore: cast_nullable_to_non_nullable
as String,medicationName: null == medicationName ? _self.medicationName : medicationName // ignore: cast_nullable_to_non_nullable
as String,prescribedDosage: null == prescribedDosage ? _self.prescribedDosage : prescribedDosage // ignore: cast_nullable_to_non_nullable
as String,caregiverUids: null == caregiverUids ? _self._caregiverUids : caregiverUids // ignore: cast_nullable_to_non_nullable
as List<String>,scheduledAt: null == scheduledAt ? _self.scheduledAt : scheduledAt // ignore: cast_nullable_to_non_nullable
as DateTime,localDate: null == localDate ? _self.localDate : localDate // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as DoseStatus,confirmedByUid: freezed == confirmedByUid ? _self.confirmedByUid : confirmedByUid // ignore: cast_nullable_to_non_nullable
as String?,confirmedAt: freezed == confirmedAt ? _self.confirmedAt : confirmedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}


}

// dart format on
