// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'medication.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$MedicationSchedule {

 String get id; String get localTime; ScheduleRecurrence get recurrenceType; List<int> get weekdays; DateTime get startDate; DateTime? get endDate; bool get active;
/// Create a copy of MedicationSchedule
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MedicationScheduleCopyWith<MedicationSchedule> get copyWith => _$MedicationScheduleCopyWithImpl<MedicationSchedule>(this as MedicationSchedule, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as MedicationSchedule;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is MedicationSchedule&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.localTime, _this.localTime) || other.localTime == _this.localTime)&&(identical(other.recurrenceType, _this.recurrenceType) || other.recurrenceType == _this.recurrenceType)&&const DeepCollectionEquality().equals(other.weekdays, _this.weekdays)&&(identical(other.startDate, _this.startDate) || other.startDate == _this.startDate)&&(identical(other.endDate, _this.endDate) || other.endDate == _this.endDate)&&(identical(other.active, _this.active) || other.active == _this.active));
}


@override
int get hashCode {
  final _this = this as MedicationSchedule;
  return Object.hash(runtimeType,_this.id,_this.localTime,_this.recurrenceType,const DeepCollectionEquality().hash(_this.weekdays),_this.startDate,_this.endDate,_this.active);
}

@override
String toString() {
  final _this = this as MedicationSchedule;
  return 'MedicationSchedule(id: ${_this.id}, localTime: ${_this.localTime}, recurrenceType: ${_this.recurrenceType}, weekdays: ${_this.weekdays}, startDate: ${_this.startDate}, endDate: ${_this.endDate}, active: ${_this.active})';
}


}

/// @nodoc
abstract mixin class $MedicationScheduleCopyWith<$Res>  {
  factory $MedicationScheduleCopyWith(MedicationSchedule value, $Res Function(MedicationSchedule) _then) = _$MedicationScheduleCopyWithImpl;
@useResult
$Res call({
 String id, String localTime, ScheduleRecurrence recurrenceType, List<int> weekdays, DateTime startDate, DateTime? endDate, bool active
});




}
/// @nodoc
class _$MedicationScheduleCopyWithImpl<$Res>
    implements $MedicationScheduleCopyWith<$Res> {
  _$MedicationScheduleCopyWithImpl(this._self, this._then);

  final MedicationSchedule _self;
  final $Res Function(MedicationSchedule) _then;

/// Create a copy of MedicationSchedule
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? localTime = null,Object? recurrenceType = null,Object? weekdays = null,Object? startDate = null,Object? endDate = freezed,Object? active = null,}) {
  return _then(MedicationSchedule(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,localTime: null == localTime ? _self.localTime : localTime // ignore: cast_nullable_to_non_nullable
as String,recurrenceType: null == recurrenceType ? _self.recurrenceType : recurrenceType // ignore: cast_nullable_to_non_nullable
as ScheduleRecurrence,weekdays: null == weekdays ? _self.weekdays : weekdays // ignore: cast_nullable_to_non_nullable
as List<int>,startDate: null == startDate ? _self.startDate : startDate // ignore: cast_nullable_to_non_nullable
as DateTime,endDate: freezed == endDate ? _self.endDate : endDate // ignore: cast_nullable_to_non_nullable
as DateTime?,active: null == active ? _self.active : active // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [MedicationSchedule].
extension MedicationSchedulePatterns on MedicationSchedule {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _MedicationSchedule value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _MedicationSchedule() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _MedicationSchedule value)  $default,){
final _that = this;
switch (_that) {
case _MedicationSchedule():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _MedicationSchedule value)?  $default,){
final _that = this;
switch (_that) {
case _MedicationSchedule() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String localTime,  ScheduleRecurrence recurrenceType,  List<int> weekdays,  DateTime startDate,  DateTime? endDate,  bool active)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _MedicationSchedule() when $default != null:
return $default(_that.id,_that.localTime,_that.recurrenceType,_that.weekdays,_that.startDate,_that.endDate,_that.active);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String localTime,  ScheduleRecurrence recurrenceType,  List<int> weekdays,  DateTime startDate,  DateTime? endDate,  bool active)  $default,) {final _that = this;
switch (_that) {
case _MedicationSchedule():
return $default(_that.id,_that.localTime,_that.recurrenceType,_that.weekdays,_that.startDate,_that.endDate,_that.active);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String localTime,  ScheduleRecurrence recurrenceType,  List<int> weekdays,  DateTime startDate,  DateTime? endDate,  bool active)?  $default,) {final _that = this;
switch (_that) {
case _MedicationSchedule() when $default != null:
return $default(_that.id,_that.localTime,_that.recurrenceType,_that.weekdays,_that.startDate,_that.endDate,_that.active);case _:
  return null;

}
}

}

/// @nodoc


class _MedicationSchedule implements MedicationSchedule {
  const _MedicationSchedule({required this.id, required this.localTime, required this.recurrenceType,  List<int> weekdays = const <int>[], required this.startDate, this.endDate, required this.active}): _weekdays = weekdays;
  

@override final  String id;
@override final  String localTime;
@override final  ScheduleRecurrence recurrenceType;
 final  List<int> _weekdays;
@override@JsonKey() List<int> get weekdays {
  if (_weekdays is EqualUnmodifiableListView) return _weekdays;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_weekdays);
}

@override final  DateTime startDate;
@override final  DateTime? endDate;
@override final  bool active;

/// Create a copy of MedicationSchedule
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$MedicationScheduleCopyWith<_MedicationSchedule> get copyWith => __$MedicationScheduleCopyWithImpl<_MedicationSchedule>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _MedicationSchedule&&(identical(other.id, id) || other.id == id)&&(identical(other.localTime, localTime) || other.localTime == localTime)&&(identical(other.recurrenceType, recurrenceType) || other.recurrenceType == recurrenceType)&&const DeepCollectionEquality().equals(other.weekdays, _weekdays)&&(identical(other.startDate, startDate) || other.startDate == startDate)&&(identical(other.endDate, endDate) || other.endDate == endDate)&&(identical(other.active, active) || other.active == active));
}


@override
int get hashCode {
    return Object.hash(runtimeType,id,localTime,recurrenceType,const DeepCollectionEquality().hash(_weekdays),startDate,endDate,active);
}

@override
String toString() {
    return 'MedicationSchedule(id: $id, localTime: $localTime, recurrenceType: $recurrenceType, weekdays: $weekdays, startDate: $startDate, endDate: $endDate, active: $active)';
}


}

/// @nodoc
abstract mixin class _$MedicationScheduleCopyWith<$Res> implements $MedicationScheduleCopyWith<$Res> {
  factory _$MedicationScheduleCopyWith(_MedicationSchedule value, $Res Function(_MedicationSchedule) _then) = __$MedicationScheduleCopyWithImpl;
@override @useResult
$Res call({
 String id, String localTime, ScheduleRecurrence recurrenceType, List<int> weekdays, DateTime startDate, DateTime? endDate, bool active
});




}
/// @nodoc
class __$MedicationScheduleCopyWithImpl<$Res>
    implements _$MedicationScheduleCopyWith<$Res> {
  __$MedicationScheduleCopyWithImpl(this._self, this._then);

  final _MedicationSchedule _self;
  final $Res Function(_MedicationSchedule) _then;

/// Create a copy of MedicationSchedule
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? localTime = null,Object? recurrenceType = null,Object? weekdays = null,Object? startDate = null,Object? endDate = freezed,Object? active = null,}) {
  return _then(_MedicationSchedule(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,localTime: null == localTime ? _self.localTime : localTime // ignore: cast_nullable_to_non_nullable
as String,recurrenceType: null == recurrenceType ? _self.recurrenceType : recurrenceType // ignore: cast_nullable_to_non_nullable
as ScheduleRecurrence,weekdays: null == weekdays ? _self._weekdays : weekdays // ignore: cast_nullable_to_non_nullable
as List<int>,startDate: null == startDate ? _self.startDate : startDate // ignore: cast_nullable_to_non_nullable
as DateTime,endDate: freezed == endDate ? _self.endDate : endDate // ignore: cast_nullable_to_non_nullable
as DateTime?,active: null == active ? _self.active : active // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

/// @nodoc
mixin _$Medication {

 String get id; String get recipientId; String get name; String get prescribedDosage; String? get instructions; DateTime? get startDate; DateTime? get endDate; String? get photoPath; MedicationStatus get status; List<String> get caregiverUids; List<MedicationSchedule> get schedules; String get createdByUid; DateTime? get createdAt; DateTime? get updatedAt;
/// Create a copy of Medication
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MedicationCopyWith<Medication> get copyWith => _$MedicationCopyWithImpl<Medication>(this as Medication, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as Medication;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Medication&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.recipientId, _this.recipientId) || other.recipientId == _this.recipientId)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.prescribedDosage, _this.prescribedDosage) || other.prescribedDosage == _this.prescribedDosage)&&(identical(other.instructions, _this.instructions) || other.instructions == _this.instructions)&&(identical(other.startDate, _this.startDate) || other.startDate == _this.startDate)&&(identical(other.endDate, _this.endDate) || other.endDate == _this.endDate)&&(identical(other.photoPath, _this.photoPath) || other.photoPath == _this.photoPath)&&(identical(other.status, _this.status) || other.status == _this.status)&&const DeepCollectionEquality().equals(other.caregiverUids, _this.caregiverUids)&&const DeepCollectionEquality().equals(other.schedules, _this.schedules)&&(identical(other.createdByUid, _this.createdByUid) || other.createdByUid == _this.createdByUid)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt)&&(identical(other.updatedAt, _this.updatedAt) || other.updatedAt == _this.updatedAt));
}


@override
int get hashCode {
  final _this = this as Medication;
  return Object.hash(runtimeType,_this.id,_this.recipientId,_this.name,_this.prescribedDosage,_this.instructions,_this.startDate,_this.endDate,_this.photoPath,_this.status,const DeepCollectionEquality().hash(_this.caregiverUids),const DeepCollectionEquality().hash(_this.schedules),_this.createdByUid,_this.createdAt,_this.updatedAt);
}

@override
String toString() {
  final _this = this as Medication;
  return 'Medication(id: ${_this.id}, recipientId: ${_this.recipientId}, name: ${_this.name}, prescribedDosage: ${_this.prescribedDosage}, instructions: ${_this.instructions}, startDate: ${_this.startDate}, endDate: ${_this.endDate}, photoPath: ${_this.photoPath}, status: ${_this.status}, caregiverUids: ${_this.caregiverUids}, schedules: ${_this.schedules}, createdByUid: ${_this.createdByUid}, createdAt: ${_this.createdAt}, updatedAt: ${_this.updatedAt})';
}


}

/// @nodoc
abstract mixin class $MedicationCopyWith<$Res>  {
  factory $MedicationCopyWith(Medication value, $Res Function(Medication) _then) = _$MedicationCopyWithImpl;
@useResult
$Res call({
 String id, String recipientId, String name, String prescribedDosage, String? instructions, DateTime? startDate, DateTime? endDate, String? photoPath, MedicationStatus status, List<String> caregiverUids, List<MedicationSchedule> schedules, String createdByUid, DateTime? createdAt, DateTime? updatedAt
});




}
/// @nodoc
class _$MedicationCopyWithImpl<$Res>
    implements $MedicationCopyWith<$Res> {
  _$MedicationCopyWithImpl(this._self, this._then);

  final Medication _self;
  final $Res Function(Medication) _then;

/// Create a copy of Medication
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? recipientId = null,Object? name = null,Object? prescribedDosage = null,Object? instructions = freezed,Object? startDate = freezed,Object? endDate = freezed,Object? photoPath = freezed,Object? status = null,Object? caregiverUids = null,Object? schedules = null,Object? createdByUid = null,Object? createdAt = freezed,Object? updatedAt = freezed,}) {
  return _then(Medication(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,recipientId: null == recipientId ? _self.recipientId : recipientId // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,prescribedDosage: null == prescribedDosage ? _self.prescribedDosage : prescribedDosage // ignore: cast_nullable_to_non_nullable
as String,instructions: freezed == instructions ? _self.instructions : instructions // ignore: cast_nullable_to_non_nullable
as String?,startDate: freezed == startDate ? _self.startDate : startDate // ignore: cast_nullable_to_non_nullable
as DateTime?,endDate: freezed == endDate ? _self.endDate : endDate // ignore: cast_nullable_to_non_nullable
as DateTime?,photoPath: freezed == photoPath ? _self.photoPath : photoPath // ignore: cast_nullable_to_non_nullable
as String?,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as MedicationStatus,caregiverUids: null == caregiverUids ? _self.caregiverUids : caregiverUids // ignore: cast_nullable_to_non_nullable
as List<String>,schedules: null == schedules ? _self.schedules : schedules // ignore: cast_nullable_to_non_nullable
as List<MedicationSchedule>,createdByUid: null == createdByUid ? _self.createdByUid : createdByUid // ignore: cast_nullable_to_non_nullable
as String,createdAt: freezed == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime?,updatedAt: freezed == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}

}


/// Adds pattern-matching-related methods to [Medication].
extension MedicationPatterns on Medication {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Medication value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Medication() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Medication value)  $default,){
final _that = this;
switch (_that) {
case _Medication():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Medication value)?  $default,){
final _that = this;
switch (_that) {
case _Medication() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String recipientId,  String name,  String prescribedDosage,  String? instructions,  DateTime? startDate,  DateTime? endDate,  String? photoPath,  MedicationStatus status,  List<String> caregiverUids,  List<MedicationSchedule> schedules,  String createdByUid,  DateTime? createdAt,  DateTime? updatedAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Medication() when $default != null:
return $default(_that.id,_that.recipientId,_that.name,_that.prescribedDosage,_that.instructions,_that.startDate,_that.endDate,_that.photoPath,_that.status,_that.caregiverUids,_that.schedules,_that.createdByUid,_that.createdAt,_that.updatedAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String recipientId,  String name,  String prescribedDosage,  String? instructions,  DateTime? startDate,  DateTime? endDate,  String? photoPath,  MedicationStatus status,  List<String> caregiverUids,  List<MedicationSchedule> schedules,  String createdByUid,  DateTime? createdAt,  DateTime? updatedAt)  $default,) {final _that = this;
switch (_that) {
case _Medication():
return $default(_that.id,_that.recipientId,_that.name,_that.prescribedDosage,_that.instructions,_that.startDate,_that.endDate,_that.photoPath,_that.status,_that.caregiverUids,_that.schedules,_that.createdByUid,_that.createdAt,_that.updatedAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String recipientId,  String name,  String prescribedDosage,  String? instructions,  DateTime? startDate,  DateTime? endDate,  String? photoPath,  MedicationStatus status,  List<String> caregiverUids,  List<MedicationSchedule> schedules,  String createdByUid,  DateTime? createdAt,  DateTime? updatedAt)?  $default,) {final _that = this;
switch (_that) {
case _Medication() when $default != null:
return $default(_that.id,_that.recipientId,_that.name,_that.prescribedDosage,_that.instructions,_that.startDate,_that.endDate,_that.photoPath,_that.status,_that.caregiverUids,_that.schedules,_that.createdByUid,_that.createdAt,_that.updatedAt);case _:
  return null;

}
}

}

/// @nodoc


class _Medication extends Medication {
  const _Medication({required this.id, required this.recipientId, required this.name, required this.prescribedDosage, this.instructions, this.startDate, this.endDate, this.photoPath, required this.status, required  List<String> caregiverUids, required  List<MedicationSchedule> schedules, required this.createdByUid, this.createdAt, this.updatedAt}): _caregiverUids = caregiverUids,_schedules = schedules,super._();
  

@override final  String id;
@override final  String recipientId;
@override final  String name;
@override final  String prescribedDosage;
@override final  String? instructions;
@override final  DateTime? startDate;
@override final  DateTime? endDate;
@override final  String? photoPath;
@override final  MedicationStatus status;
 final  List<String> _caregiverUids;
@override List<String> get caregiverUids {
  if (_caregiverUids is EqualUnmodifiableListView) return _caregiverUids;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_caregiverUids);
}

 final  List<MedicationSchedule> _schedules;
@override List<MedicationSchedule> get schedules {
  if (_schedules is EqualUnmodifiableListView) return _schedules;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_schedules);
}

@override final  String createdByUid;
@override final  DateTime? createdAt;
@override final  DateTime? updatedAt;

/// Create a copy of Medication
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$MedicationCopyWith<_Medication> get copyWith => __$MedicationCopyWithImpl<_Medication>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Medication&&(identical(other.id, id) || other.id == id)&&(identical(other.recipientId, recipientId) || other.recipientId == recipientId)&&(identical(other.name, name) || other.name == name)&&(identical(other.prescribedDosage, prescribedDosage) || other.prescribedDosage == prescribedDosage)&&(identical(other.instructions, instructions) || other.instructions == instructions)&&(identical(other.startDate, startDate) || other.startDate == startDate)&&(identical(other.endDate, endDate) || other.endDate == endDate)&&(identical(other.photoPath, photoPath) || other.photoPath == photoPath)&&(identical(other.status, status) || other.status == status)&&const DeepCollectionEquality().equals(other.caregiverUids, _caregiverUids)&&const DeepCollectionEquality().equals(other.schedules, _schedules)&&(identical(other.createdByUid, createdByUid) || other.createdByUid == createdByUid)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt));
}


@override
int get hashCode {
    return Object.hash(runtimeType,id,recipientId,name,prescribedDosage,instructions,startDate,endDate,photoPath,status,const DeepCollectionEquality().hash(_caregiverUids),const DeepCollectionEquality().hash(_schedules),createdByUid,createdAt,updatedAt);
}

@override
String toString() {
    return 'Medication(id: $id, recipientId: $recipientId, name: $name, prescribedDosage: $prescribedDosage, instructions: $instructions, startDate: $startDate, endDate: $endDate, photoPath: $photoPath, status: $status, caregiverUids: $caregiverUids, schedules: $schedules, createdByUid: $createdByUid, createdAt: $createdAt, updatedAt: $updatedAt)';
}


}

/// @nodoc
abstract mixin class _$MedicationCopyWith<$Res> implements $MedicationCopyWith<$Res> {
  factory _$MedicationCopyWith(_Medication value, $Res Function(_Medication) _then) = __$MedicationCopyWithImpl;
@override @useResult
$Res call({
 String id, String recipientId, String name, String prescribedDosage, String? instructions, DateTime? startDate, DateTime? endDate, String? photoPath, MedicationStatus status, List<String> caregiverUids, List<MedicationSchedule> schedules, String createdByUid, DateTime? createdAt, DateTime? updatedAt
});




}
/// @nodoc
class __$MedicationCopyWithImpl<$Res>
    implements _$MedicationCopyWith<$Res> {
  __$MedicationCopyWithImpl(this._self, this._then);

  final _Medication _self;
  final $Res Function(_Medication) _then;

/// Create a copy of Medication
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? recipientId = null,Object? name = null,Object? prescribedDosage = null,Object? instructions = freezed,Object? startDate = freezed,Object? endDate = freezed,Object? photoPath = freezed,Object? status = null,Object? caregiverUids = null,Object? schedules = null,Object? createdByUid = null,Object? createdAt = freezed,Object? updatedAt = freezed,}) {
  return _then(_Medication(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,recipientId: null == recipientId ? _self.recipientId : recipientId // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,prescribedDosage: null == prescribedDosage ? _self.prescribedDosage : prescribedDosage // ignore: cast_nullable_to_non_nullable
as String,instructions: freezed == instructions ? _self.instructions : instructions // ignore: cast_nullable_to_non_nullable
as String?,startDate: freezed == startDate ? _self.startDate : startDate // ignore: cast_nullable_to_non_nullable
as DateTime?,endDate: freezed == endDate ? _self.endDate : endDate // ignore: cast_nullable_to_non_nullable
as DateTime?,photoPath: freezed == photoPath ? _self.photoPath : photoPath // ignore: cast_nullable_to_non_nullable
as String?,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as MedicationStatus,caregiverUids: null == caregiverUids ? _self._caregiverUids : caregiverUids // ignore: cast_nullable_to_non_nullable
as List<String>,schedules: null == schedules ? _self._schedules : schedules // ignore: cast_nullable_to_non_nullable
as List<MedicationSchedule>,createdByUid: null == createdByUid ? _self.createdByUid : createdByUid // ignore: cast_nullable_to_non_nullable
as String,createdAt: freezed == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime?,updatedAt: freezed == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}


}

// dart format on
