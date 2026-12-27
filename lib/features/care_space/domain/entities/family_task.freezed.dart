// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'family_task.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$FamilyTask {

 String get id; String get title; FamilyTaskStatus get status; String get createdByUid; String? get description; String? get assignedToUid; DateTime? get dueAt; String? get completedByUid; DateTime? get completedAt; DateTime? get createdAt; DateTime? get updatedAt;
/// Create a copy of FamilyTask
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$FamilyTaskCopyWith<FamilyTask> get copyWith => _$FamilyTaskCopyWithImpl<FamilyTask>(this as FamilyTask, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as FamilyTask;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is FamilyTask&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.title, _this.title) || other.title == _this.title)&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.createdByUid, _this.createdByUid) || other.createdByUid == _this.createdByUid)&&(identical(other.description, _this.description) || other.description == _this.description)&&(identical(other.assignedToUid, _this.assignedToUid) || other.assignedToUid == _this.assignedToUid)&&(identical(other.dueAt, _this.dueAt) || other.dueAt == _this.dueAt)&&(identical(other.completedByUid, _this.completedByUid) || other.completedByUid == _this.completedByUid)&&(identical(other.completedAt, _this.completedAt) || other.completedAt == _this.completedAt)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt)&&(identical(other.updatedAt, _this.updatedAt) || other.updatedAt == _this.updatedAt));
}


@override
int get hashCode {
  final _this = this as FamilyTask;
  return Object.hash(runtimeType,_this.id,_this.title,_this.status,_this.createdByUid,_this.description,_this.assignedToUid,_this.dueAt,_this.completedByUid,_this.completedAt,_this.createdAt,_this.updatedAt);
}

@override
String toString() {
  final _this = this as FamilyTask;
  return 'FamilyTask(id: ${_this.id}, title: ${_this.title}, status: ${_this.status}, createdByUid: ${_this.createdByUid}, description: ${_this.description}, assignedToUid: ${_this.assignedToUid}, dueAt: ${_this.dueAt}, completedByUid: ${_this.completedByUid}, completedAt: ${_this.completedAt}, createdAt: ${_this.createdAt}, updatedAt: ${_this.updatedAt})';
}


}

/// @nodoc
abstract mixin class $FamilyTaskCopyWith<$Res>  {
  factory $FamilyTaskCopyWith(FamilyTask value, $Res Function(FamilyTask) _then) = _$FamilyTaskCopyWithImpl;
@useResult
$Res call({
 String id, String title, FamilyTaskStatus status, String createdByUid, String? description, String? assignedToUid, DateTime? dueAt, String? completedByUid, DateTime? completedAt, DateTime? createdAt, DateTime? updatedAt
});




}
/// @nodoc
class _$FamilyTaskCopyWithImpl<$Res>
    implements $FamilyTaskCopyWith<$Res> {
  _$FamilyTaskCopyWithImpl(this._self, this._then);

  final FamilyTask _self;
  final $Res Function(FamilyTask) _then;

/// Create a copy of FamilyTask
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? title = null,Object? status = null,Object? createdByUid = null,Object? description = freezed,Object? assignedToUid = freezed,Object? dueAt = freezed,Object? completedByUid = freezed,Object? completedAt = freezed,Object? createdAt = freezed,Object? updatedAt = freezed,}) {
  return _then(FamilyTask(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as FamilyTaskStatus,createdByUid: null == createdByUid ? _self.createdByUid : createdByUid // ignore: cast_nullable_to_non_nullable
as String,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,assignedToUid: freezed == assignedToUid ? _self.assignedToUid : assignedToUid // ignore: cast_nullable_to_non_nullable
as String?,dueAt: freezed == dueAt ? _self.dueAt : dueAt // ignore: cast_nullable_to_non_nullable
as DateTime?,completedByUid: freezed == completedByUid ? _self.completedByUid : completedByUid // ignore: cast_nullable_to_non_nullable
as String?,completedAt: freezed == completedAt ? _self.completedAt : completedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,createdAt: freezed == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime?,updatedAt: freezed == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}

}


/// Adds pattern-matching-related methods to [FamilyTask].
extension FamilyTaskPatterns on FamilyTask {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _FamilyTask value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _FamilyTask() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _FamilyTask value)  $default,){
final _that = this;
switch (_that) {
case _FamilyTask():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _FamilyTask value)?  $default,){
final _that = this;
switch (_that) {
case _FamilyTask() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String title,  FamilyTaskStatus status,  String createdByUid,  String? description,  String? assignedToUid,  DateTime? dueAt,  String? completedByUid,  DateTime? completedAt,  DateTime? createdAt,  DateTime? updatedAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _FamilyTask() when $default != null:
return $default(_that.id,_that.title,_that.status,_that.createdByUid,_that.description,_that.assignedToUid,_that.dueAt,_that.completedByUid,_that.completedAt,_that.createdAt,_that.updatedAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String title,  FamilyTaskStatus status,  String createdByUid,  String? description,  String? assignedToUid,  DateTime? dueAt,  String? completedByUid,  DateTime? completedAt,  DateTime? createdAt,  DateTime? updatedAt)  $default,) {final _that = this;
switch (_that) {
case _FamilyTask():
return $default(_that.id,_that.title,_that.status,_that.createdByUid,_that.description,_that.assignedToUid,_that.dueAt,_that.completedByUid,_that.completedAt,_that.createdAt,_that.updatedAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String title,  FamilyTaskStatus status,  String createdByUid,  String? description,  String? assignedToUid,  DateTime? dueAt,  String? completedByUid,  DateTime? completedAt,  DateTime? createdAt,  DateTime? updatedAt)?  $default,) {final _that = this;
switch (_that) {
case _FamilyTask() when $default != null:
return $default(_that.id,_that.title,_that.status,_that.createdByUid,_that.description,_that.assignedToUid,_that.dueAt,_that.completedByUid,_that.completedAt,_that.createdAt,_that.updatedAt);case _:
  return null;

}
}

}

/// @nodoc


class _FamilyTask extends FamilyTask {
  const _FamilyTask({required this.id, required this.title, required this.status, required this.createdByUid, this.description, this.assignedToUid, this.dueAt, this.completedByUid, this.completedAt, this.createdAt, this.updatedAt}): super._();
  

@override final  String id;
@override final  String title;
@override final  FamilyTaskStatus status;
@override final  String createdByUid;
@override final  String? description;
@override final  String? assignedToUid;
@override final  DateTime? dueAt;
@override final  String? completedByUid;
@override final  DateTime? completedAt;
@override final  DateTime? createdAt;
@override final  DateTime? updatedAt;

/// Create a copy of FamilyTask
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$FamilyTaskCopyWith<_FamilyTask> get copyWith => __$FamilyTaskCopyWithImpl<_FamilyTask>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _FamilyTask&&(identical(other.id, id) || other.id == id)&&(identical(other.title, title) || other.title == title)&&(identical(other.status, status) || other.status == status)&&(identical(other.createdByUid, createdByUid) || other.createdByUid == createdByUid)&&(identical(other.description, description) || other.description == description)&&(identical(other.assignedToUid, assignedToUid) || other.assignedToUid == assignedToUid)&&(identical(other.dueAt, dueAt) || other.dueAt == dueAt)&&(identical(other.completedByUid, completedByUid) || other.completedByUid == completedByUid)&&(identical(other.completedAt, completedAt) || other.completedAt == completedAt)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt));
}


@override
int get hashCode {
    return Object.hash(runtimeType,id,title,status,createdByUid,description,assignedToUid,dueAt,completedByUid,completedAt,createdAt,updatedAt);
}

@override
String toString() {
    return 'FamilyTask(id: $id, title: $title, status: $status, createdByUid: $createdByUid, description: $description, assignedToUid: $assignedToUid, dueAt: $dueAt, completedByUid: $completedByUid, completedAt: $completedAt, createdAt: $createdAt, updatedAt: $updatedAt)';
}


}

/// @nodoc
abstract mixin class _$FamilyTaskCopyWith<$Res> implements $FamilyTaskCopyWith<$Res> {
  factory _$FamilyTaskCopyWith(_FamilyTask value, $Res Function(_FamilyTask) _then) = __$FamilyTaskCopyWithImpl;
@override @useResult
$Res call({
 String id, String title, FamilyTaskStatus status, String createdByUid, String? description, String? assignedToUid, DateTime? dueAt, String? completedByUid, DateTime? completedAt, DateTime? createdAt, DateTime? updatedAt
});




}
/// @nodoc
class __$FamilyTaskCopyWithImpl<$Res>
    implements _$FamilyTaskCopyWith<$Res> {
  __$FamilyTaskCopyWithImpl(this._self, this._then);

  final _FamilyTask _self;
  final $Res Function(_FamilyTask) _then;

/// Create a copy of FamilyTask
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? title = null,Object? status = null,Object? createdByUid = null,Object? description = freezed,Object? assignedToUid = freezed,Object? dueAt = freezed,Object? completedByUid = freezed,Object? completedAt = freezed,Object? createdAt = freezed,Object? updatedAt = freezed,}) {
  return _then(_FamilyTask(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as FamilyTaskStatus,createdByUid: null == createdByUid ? _self.createdByUid : createdByUid // ignore: cast_nullable_to_non_nullable
as String,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,assignedToUid: freezed == assignedToUid ? _self.assignedToUid : assignedToUid // ignore: cast_nullable_to_non_nullable
as String?,dueAt: freezed == dueAt ? _self.dueAt : dueAt // ignore: cast_nullable_to_non_nullable
as DateTime?,completedByUid: freezed == completedByUid ? _self.completedByUid : completedByUid // ignore: cast_nullable_to_non_nullable
as String?,completedAt: freezed == completedAt ? _self.completedAt : completedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,createdAt: freezed == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime?,updatedAt: freezed == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}


}

// dart format on
