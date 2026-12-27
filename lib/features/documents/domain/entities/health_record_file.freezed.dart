// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'health_record_file.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$HealthRecordFile {

 String get fileId; String get storagePath; String get originalName; String get contentType; int get sizeBytes; String get uploadedByUid; DateTime get uploadedAt;
/// Create a copy of HealthRecordFile
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$HealthRecordFileCopyWith<HealthRecordFile> get copyWith => _$HealthRecordFileCopyWithImpl<HealthRecordFile>(this as HealthRecordFile, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as HealthRecordFile;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is HealthRecordFile&&(identical(other.fileId, _this.fileId) || other.fileId == _this.fileId)&&(identical(other.storagePath, _this.storagePath) || other.storagePath == _this.storagePath)&&(identical(other.originalName, _this.originalName) || other.originalName == _this.originalName)&&(identical(other.contentType, _this.contentType) || other.contentType == _this.contentType)&&(identical(other.sizeBytes, _this.sizeBytes) || other.sizeBytes == _this.sizeBytes)&&(identical(other.uploadedByUid, _this.uploadedByUid) || other.uploadedByUid == _this.uploadedByUid)&&(identical(other.uploadedAt, _this.uploadedAt) || other.uploadedAt == _this.uploadedAt));
}


@override
int get hashCode {
  final _this = this as HealthRecordFile;
  return Object.hash(runtimeType,_this.fileId,_this.storagePath,_this.originalName,_this.contentType,_this.sizeBytes,_this.uploadedByUid,_this.uploadedAt);
}

@override
String toString() {
  final _this = this as HealthRecordFile;
  return 'HealthRecordFile(fileId: ${_this.fileId}, storagePath: ${_this.storagePath}, originalName: ${_this.originalName}, contentType: ${_this.contentType}, sizeBytes: ${_this.sizeBytes}, uploadedByUid: ${_this.uploadedByUid}, uploadedAt: ${_this.uploadedAt})';
}


}

/// @nodoc
abstract mixin class $HealthRecordFileCopyWith<$Res>  {
  factory $HealthRecordFileCopyWith(HealthRecordFile value, $Res Function(HealthRecordFile) _then) = _$HealthRecordFileCopyWithImpl;
@useResult
$Res call({
 String fileId, String storagePath, String originalName, String contentType, int sizeBytes, String uploadedByUid, DateTime uploadedAt
});




}
/// @nodoc
class _$HealthRecordFileCopyWithImpl<$Res>
    implements $HealthRecordFileCopyWith<$Res> {
  _$HealthRecordFileCopyWithImpl(this._self, this._then);

  final HealthRecordFile _self;
  final $Res Function(HealthRecordFile) _then;

/// Create a copy of HealthRecordFile
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? fileId = null,Object? storagePath = null,Object? originalName = null,Object? contentType = null,Object? sizeBytes = null,Object? uploadedByUid = null,Object? uploadedAt = null,}) {
  return _then(HealthRecordFile(
fileId: null == fileId ? _self.fileId : fileId // ignore: cast_nullable_to_non_nullable
as String,storagePath: null == storagePath ? _self.storagePath : storagePath // ignore: cast_nullable_to_non_nullable
as String,originalName: null == originalName ? _self.originalName : originalName // ignore: cast_nullable_to_non_nullable
as String,contentType: null == contentType ? _self.contentType : contentType // ignore: cast_nullable_to_non_nullable
as String,sizeBytes: null == sizeBytes ? _self.sizeBytes : sizeBytes // ignore: cast_nullable_to_non_nullable
as int,uploadedByUid: null == uploadedByUid ? _self.uploadedByUid : uploadedByUid // ignore: cast_nullable_to_non_nullable
as String,uploadedAt: null == uploadedAt ? _self.uploadedAt : uploadedAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}

}


/// Adds pattern-matching-related methods to [HealthRecordFile].
extension HealthRecordFilePatterns on HealthRecordFile {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _HealthRecordFile value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _HealthRecordFile() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _HealthRecordFile value)  $default,){
final _that = this;
switch (_that) {
case _HealthRecordFile():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _HealthRecordFile value)?  $default,){
final _that = this;
switch (_that) {
case _HealthRecordFile() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String fileId,  String storagePath,  String originalName,  String contentType,  int sizeBytes,  String uploadedByUid,  DateTime uploadedAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _HealthRecordFile() when $default != null:
return $default(_that.fileId,_that.storagePath,_that.originalName,_that.contentType,_that.sizeBytes,_that.uploadedByUid,_that.uploadedAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String fileId,  String storagePath,  String originalName,  String contentType,  int sizeBytes,  String uploadedByUid,  DateTime uploadedAt)  $default,) {final _that = this;
switch (_that) {
case _HealthRecordFile():
return $default(_that.fileId,_that.storagePath,_that.originalName,_that.contentType,_that.sizeBytes,_that.uploadedByUid,_that.uploadedAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String fileId,  String storagePath,  String originalName,  String contentType,  int sizeBytes,  String uploadedByUid,  DateTime uploadedAt)?  $default,) {final _that = this;
switch (_that) {
case _HealthRecordFile() when $default != null:
return $default(_that.fileId,_that.storagePath,_that.originalName,_that.contentType,_that.sizeBytes,_that.uploadedByUid,_that.uploadedAt);case _:
  return null;

}
}

}

/// @nodoc


class _HealthRecordFile extends HealthRecordFile {
  const _HealthRecordFile({required this.fileId, required this.storagePath, required this.originalName, required this.contentType, required this.sizeBytes, required this.uploadedByUid, required this.uploadedAt}): super._();
  

@override final  String fileId;
@override final  String storagePath;
@override final  String originalName;
@override final  String contentType;
@override final  int sizeBytes;
@override final  String uploadedByUid;
@override final  DateTime uploadedAt;

/// Create a copy of HealthRecordFile
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$HealthRecordFileCopyWith<_HealthRecordFile> get copyWith => __$HealthRecordFileCopyWithImpl<_HealthRecordFile>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _HealthRecordFile&&(identical(other.fileId, fileId) || other.fileId == fileId)&&(identical(other.storagePath, storagePath) || other.storagePath == storagePath)&&(identical(other.originalName, originalName) || other.originalName == originalName)&&(identical(other.contentType, contentType) || other.contentType == contentType)&&(identical(other.sizeBytes, sizeBytes) || other.sizeBytes == sizeBytes)&&(identical(other.uploadedByUid, uploadedByUid) || other.uploadedByUid == uploadedByUid)&&(identical(other.uploadedAt, uploadedAt) || other.uploadedAt == uploadedAt));
}


@override
int get hashCode {
    return Object.hash(runtimeType,fileId,storagePath,originalName,contentType,sizeBytes,uploadedByUid,uploadedAt);
}

@override
String toString() {
    return 'HealthRecordFile(fileId: $fileId, storagePath: $storagePath, originalName: $originalName, contentType: $contentType, sizeBytes: $sizeBytes, uploadedByUid: $uploadedByUid, uploadedAt: $uploadedAt)';
}


}

/// @nodoc
abstract mixin class _$HealthRecordFileCopyWith<$Res> implements $HealthRecordFileCopyWith<$Res> {
  factory _$HealthRecordFileCopyWith(_HealthRecordFile value, $Res Function(_HealthRecordFile) _then) = __$HealthRecordFileCopyWithImpl;
@override @useResult
$Res call({
 String fileId, String storagePath, String originalName, String contentType, int sizeBytes, String uploadedByUid, DateTime uploadedAt
});




}
/// @nodoc
class __$HealthRecordFileCopyWithImpl<$Res>
    implements _$HealthRecordFileCopyWith<$Res> {
  __$HealthRecordFileCopyWithImpl(this._self, this._then);

  final _HealthRecordFile _self;
  final $Res Function(_HealthRecordFile) _then;

/// Create a copy of HealthRecordFile
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? fileId = null,Object? storagePath = null,Object? originalName = null,Object? contentType = null,Object? sizeBytes = null,Object? uploadedByUid = null,Object? uploadedAt = null,}) {
  return _then(_HealthRecordFile(
fileId: null == fileId ? _self.fileId : fileId // ignore: cast_nullable_to_non_nullable
as String,storagePath: null == storagePath ? _self.storagePath : storagePath // ignore: cast_nullable_to_non_nullable
as String,originalName: null == originalName ? _self.originalName : originalName // ignore: cast_nullable_to_non_nullable
as String,contentType: null == contentType ? _self.contentType : contentType // ignore: cast_nullable_to_non_nullable
as String,sizeBytes: null == sizeBytes ? _self.sizeBytes : sizeBytes // ignore: cast_nullable_to_non_nullable
as int,uploadedByUid: null == uploadedByUid ? _self.uploadedByUid : uploadedByUid // ignore: cast_nullable_to_non_nullable
as String,uploadedAt: null == uploadedAt ? _self.uploadedAt : uploadedAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}


}

// dart format on
