// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'health_record.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$HealthRecord {

 String get id; String get recipientId; String get title; HealthRecordCategory get category; List<HealthRecordFile> get files; String get createdByUid; String? get appointmentId; DateTime? get recordDate; String? get notes; DateTime? get createdAt; DateTime? get updatedAt;
/// Create a copy of HealthRecord
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$HealthRecordCopyWith<HealthRecord> get copyWith => _$HealthRecordCopyWithImpl<HealthRecord>(this as HealthRecord, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as HealthRecord;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is HealthRecord&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.recipientId, _this.recipientId) || other.recipientId == _this.recipientId)&&(identical(other.title, _this.title) || other.title == _this.title)&&(identical(other.category, _this.category) || other.category == _this.category)&&const DeepCollectionEquality().equals(other.files, _this.files)&&(identical(other.createdByUid, _this.createdByUid) || other.createdByUid == _this.createdByUid)&&(identical(other.appointmentId, _this.appointmentId) || other.appointmentId == _this.appointmentId)&&(identical(other.recordDate, _this.recordDate) || other.recordDate == _this.recordDate)&&(identical(other.notes, _this.notes) || other.notes == _this.notes)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt)&&(identical(other.updatedAt, _this.updatedAt) || other.updatedAt == _this.updatedAt));
}


@override
int get hashCode {
  final _this = this as HealthRecord;
  return Object.hash(runtimeType,_this.id,_this.recipientId,_this.title,_this.category,const DeepCollectionEquality().hash(_this.files),_this.createdByUid,_this.appointmentId,_this.recordDate,_this.notes,_this.createdAt,_this.updatedAt);
}

@override
String toString() {
  final _this = this as HealthRecord;
  return 'HealthRecord(id: ${_this.id}, recipientId: ${_this.recipientId}, title: ${_this.title}, category: ${_this.category}, files: ${_this.files}, createdByUid: ${_this.createdByUid}, appointmentId: ${_this.appointmentId}, recordDate: ${_this.recordDate}, notes: ${_this.notes}, createdAt: ${_this.createdAt}, updatedAt: ${_this.updatedAt})';
}


}

/// @nodoc
abstract mixin class $HealthRecordCopyWith<$Res>  {
  factory $HealthRecordCopyWith(HealthRecord value, $Res Function(HealthRecord) _then) = _$HealthRecordCopyWithImpl;
@useResult
$Res call({
 String id, String recipientId, String title, HealthRecordCategory category, List<HealthRecordFile> files, String createdByUid, String? appointmentId, DateTime? recordDate, String? notes, DateTime? createdAt, DateTime? updatedAt
});




}
/// @nodoc
class _$HealthRecordCopyWithImpl<$Res>
    implements $HealthRecordCopyWith<$Res> {
  _$HealthRecordCopyWithImpl(this._self, this._then);

  final HealthRecord _self;
  final $Res Function(HealthRecord) _then;

/// Create a copy of HealthRecord
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? recipientId = null,Object? title = null,Object? category = null,Object? files = null,Object? createdByUid = null,Object? appointmentId = freezed,Object? recordDate = freezed,Object? notes = freezed,Object? createdAt = freezed,Object? updatedAt = freezed,}) {
  return _then(HealthRecord(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,recipientId: null == recipientId ? _self.recipientId : recipientId // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,category: null == category ? _self.category : category // ignore: cast_nullable_to_non_nullable
as HealthRecordCategory,files: null == files ? _self.files : files // ignore: cast_nullable_to_non_nullable
as List<HealthRecordFile>,createdByUid: null == createdByUid ? _self.createdByUid : createdByUid // ignore: cast_nullable_to_non_nullable
as String,appointmentId: freezed == appointmentId ? _self.appointmentId : appointmentId // ignore: cast_nullable_to_non_nullable
as String?,recordDate: freezed == recordDate ? _self.recordDate : recordDate // ignore: cast_nullable_to_non_nullable
as DateTime?,notes: freezed == notes ? _self.notes : notes // ignore: cast_nullable_to_non_nullable
as String?,createdAt: freezed == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime?,updatedAt: freezed == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}

}


/// Adds pattern-matching-related methods to [HealthRecord].
extension HealthRecordPatterns on HealthRecord {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _HealthRecord value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _HealthRecord() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _HealthRecord value)  $default,){
final _that = this;
switch (_that) {
case _HealthRecord():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _HealthRecord value)?  $default,){
final _that = this;
switch (_that) {
case _HealthRecord() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String recipientId,  String title,  HealthRecordCategory category,  List<HealthRecordFile> files,  String createdByUid,  String? appointmentId,  DateTime? recordDate,  String? notes,  DateTime? createdAt,  DateTime? updatedAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _HealthRecord() when $default != null:
return $default(_that.id,_that.recipientId,_that.title,_that.category,_that.files,_that.createdByUid,_that.appointmentId,_that.recordDate,_that.notes,_that.createdAt,_that.updatedAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String recipientId,  String title,  HealthRecordCategory category,  List<HealthRecordFile> files,  String createdByUid,  String? appointmentId,  DateTime? recordDate,  String? notes,  DateTime? createdAt,  DateTime? updatedAt)  $default,) {final _that = this;
switch (_that) {
case _HealthRecord():
return $default(_that.id,_that.recipientId,_that.title,_that.category,_that.files,_that.createdByUid,_that.appointmentId,_that.recordDate,_that.notes,_that.createdAt,_that.updatedAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String recipientId,  String title,  HealthRecordCategory category,  List<HealthRecordFile> files,  String createdByUid,  String? appointmentId,  DateTime? recordDate,  String? notes,  DateTime? createdAt,  DateTime? updatedAt)?  $default,) {final _that = this;
switch (_that) {
case _HealthRecord() when $default != null:
return $default(_that.id,_that.recipientId,_that.title,_that.category,_that.files,_that.createdByUid,_that.appointmentId,_that.recordDate,_that.notes,_that.createdAt,_that.updatedAt);case _:
  return null;

}
}

}

/// @nodoc


class _HealthRecord extends HealthRecord {
  const _HealthRecord({required this.id, required this.recipientId, required this.title, required this.category, required  List<HealthRecordFile> files, required this.createdByUid, this.appointmentId, this.recordDate, this.notes, this.createdAt, this.updatedAt}): _files = files,super._();
  

@override final  String id;
@override final  String recipientId;
@override final  String title;
@override final  HealthRecordCategory category;
 final  List<HealthRecordFile> _files;
@override List<HealthRecordFile> get files {
  if (_files is EqualUnmodifiableListView) return _files;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_files);
}

@override final  String createdByUid;
@override final  String? appointmentId;
@override final  DateTime? recordDate;
@override final  String? notes;
@override final  DateTime? createdAt;
@override final  DateTime? updatedAt;

/// Create a copy of HealthRecord
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$HealthRecordCopyWith<_HealthRecord> get copyWith => __$HealthRecordCopyWithImpl<_HealthRecord>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _HealthRecord&&(identical(other.id, id) || other.id == id)&&(identical(other.recipientId, recipientId) || other.recipientId == recipientId)&&(identical(other.title, title) || other.title == title)&&(identical(other.category, category) || other.category == category)&&const DeepCollectionEquality().equals(other.files, _files)&&(identical(other.createdByUid, createdByUid) || other.createdByUid == createdByUid)&&(identical(other.appointmentId, appointmentId) || other.appointmentId == appointmentId)&&(identical(other.recordDate, recordDate) || other.recordDate == recordDate)&&(identical(other.notes, notes) || other.notes == notes)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt));
}


@override
int get hashCode {
    return Object.hash(runtimeType,id,recipientId,title,category,const DeepCollectionEquality().hash(_files),createdByUid,appointmentId,recordDate,notes,createdAt,updatedAt);
}

@override
String toString() {
    return 'HealthRecord(id: $id, recipientId: $recipientId, title: $title, category: $category, files: $files, createdByUid: $createdByUid, appointmentId: $appointmentId, recordDate: $recordDate, notes: $notes, createdAt: $createdAt, updatedAt: $updatedAt)';
}


}

/// @nodoc
abstract mixin class _$HealthRecordCopyWith<$Res> implements $HealthRecordCopyWith<$Res> {
  factory _$HealthRecordCopyWith(_HealthRecord value, $Res Function(_HealthRecord) _then) = __$HealthRecordCopyWithImpl;
@override @useResult
$Res call({
 String id, String recipientId, String title, HealthRecordCategory category, List<HealthRecordFile> files, String createdByUid, String? appointmentId, DateTime? recordDate, String? notes, DateTime? createdAt, DateTime? updatedAt
});




}
/// @nodoc
class __$HealthRecordCopyWithImpl<$Res>
    implements _$HealthRecordCopyWith<$Res> {
  __$HealthRecordCopyWithImpl(this._self, this._then);

  final _HealthRecord _self;
  final $Res Function(_HealthRecord) _then;

/// Create a copy of HealthRecord
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? recipientId = null,Object? title = null,Object? category = null,Object? files = null,Object? createdByUid = null,Object? appointmentId = freezed,Object? recordDate = freezed,Object? notes = freezed,Object? createdAt = freezed,Object? updatedAt = freezed,}) {
  return _then(_HealthRecord(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,recipientId: null == recipientId ? _self.recipientId : recipientId // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,category: null == category ? _self.category : category // ignore: cast_nullable_to_non_nullable
as HealthRecordCategory,files: null == files ? _self._files : files // ignore: cast_nullable_to_non_nullable
as List<HealthRecordFile>,createdByUid: null == createdByUid ? _self.createdByUid : createdByUid // ignore: cast_nullable_to_non_nullable
as String,appointmentId: freezed == appointmentId ? _self.appointmentId : appointmentId // ignore: cast_nullable_to_non_nullable
as String?,recordDate: freezed == recordDate ? _self.recordDate : recordDate // ignore: cast_nullable_to_non_nullable
as DateTime?,notes: freezed == notes ? _self.notes : notes // ignore: cast_nullable_to_non_nullable
as String?,createdAt: freezed == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime?,updatedAt: freezed == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}


}

// dart format on
