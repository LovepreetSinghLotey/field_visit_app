// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'visit.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$Visit {

 String get id; String get shop; String get outcome; String get note; int get createdAt; String? get photo; double? get latitude; double? get longitude; bool get synced; bool get pinned;
/// Create a copy of Visit
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$VisitCopyWith<Visit> get copyWith => _$VisitCopyWithImpl<Visit>(this as Visit, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as Visit;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Visit&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.shop, _this.shop) || other.shop == _this.shop)&&(identical(other.outcome, _this.outcome) || other.outcome == _this.outcome)&&(identical(other.note, _this.note) || other.note == _this.note)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt)&&(identical(other.photo, _this.photo) || other.photo == _this.photo)&&(identical(other.latitude, _this.latitude) || other.latitude == _this.latitude)&&(identical(other.longitude, _this.longitude) || other.longitude == _this.longitude)&&(identical(other.synced, _this.synced) || other.synced == _this.synced)&&(identical(other.pinned, _this.pinned) || other.pinned == _this.pinned));
}


@override
int get hashCode {
  final _this = this as Visit;
  return Object.hash(runtimeType,_this.id,_this.shop,_this.outcome,_this.note,_this.createdAt,_this.photo,_this.latitude,_this.longitude,_this.synced,_this.pinned);
}

@override
String toString() {
  final _this = this as Visit;
  return 'Visit(id: ${_this.id}, shop: ${_this.shop}, outcome: ${_this.outcome}, note: ${_this.note}, createdAt: ${_this.createdAt}, photo: ${_this.photo}, latitude: ${_this.latitude}, longitude: ${_this.longitude}, synced: ${_this.synced}, pinned: ${_this.pinned})';
}


}

/// @nodoc
abstract mixin class $VisitCopyWith<$Res>  {
  factory $VisitCopyWith(Visit value, $Res Function(Visit) _then) = _$VisitCopyWithImpl;
@useResult
$Res call({
 String id, String shop, String outcome, String note, int createdAt, String? photo, double? latitude, double? longitude, bool synced, bool pinned
});




}
/// @nodoc
class _$VisitCopyWithImpl<$Res>
    implements $VisitCopyWith<$Res> {
  _$VisitCopyWithImpl(this._self, this._then);

  final Visit _self;
  final $Res Function(Visit) _then;

/// Create a copy of Visit
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? shop = null,Object? outcome = null,Object? note = null,Object? createdAt = null,Object? photo = freezed,Object? latitude = freezed,Object? longitude = freezed,Object? synced = null,Object? pinned = null,}) {
  return _then(Visit(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,shop: null == shop ? _self.shop : shop // ignore: cast_nullable_to_non_nullable
as String,outcome: null == outcome ? _self.outcome : outcome // ignore: cast_nullable_to_non_nullable
as String,note: null == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as String,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as int,photo: freezed == photo ? _self.photo : photo // ignore: cast_nullable_to_non_nullable
as String?,latitude: freezed == latitude ? _self.latitude : latitude // ignore: cast_nullable_to_non_nullable
as double?,longitude: freezed == longitude ? _self.longitude : longitude // ignore: cast_nullable_to_non_nullable
as double?,synced: null == synced ? _self.synced : synced // ignore: cast_nullable_to_non_nullable
as bool,pinned: null == pinned ? _self.pinned : pinned // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [Visit].
extension VisitPatterns on Visit {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Visit value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Visit() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Visit value)  $default,){
final _that = this;
switch (_that) {
case _Visit():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Visit value)?  $default,){
final _that = this;
switch (_that) {
case _Visit() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String shop,  String outcome,  String note,  int createdAt,  String? photo,  double? latitude,  double? longitude,  bool synced,  bool pinned)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Visit() when $default != null:
return $default(_that.id,_that.shop,_that.outcome,_that.note,_that.createdAt,_that.photo,_that.latitude,_that.longitude,_that.synced,_that.pinned);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String shop,  String outcome,  String note,  int createdAt,  String? photo,  double? latitude,  double? longitude,  bool synced,  bool pinned)  $default,) {final _that = this;
switch (_that) {
case _Visit():
return $default(_that.id,_that.shop,_that.outcome,_that.note,_that.createdAt,_that.photo,_that.latitude,_that.longitude,_that.synced,_that.pinned);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String shop,  String outcome,  String note,  int createdAt,  String? photo,  double? latitude,  double? longitude,  bool synced,  bool pinned)?  $default,) {final _that = this;
switch (_that) {
case _Visit() when $default != null:
return $default(_that.id,_that.shop,_that.outcome,_that.note,_that.createdAt,_that.photo,_that.latitude,_that.longitude,_that.synced,_that.pinned);case _:
  return null;

}
}

}

/// @nodoc


class _Visit extends Visit {
  const _Visit({required this.id, required this.shop, required this.outcome, required this.note, required this.createdAt, this.photo, this.latitude, this.longitude, this.synced = false, this.pinned = false}): super._();
  

@override final  String id;
@override final  String shop;
@override final  String outcome;
@override final  String note;
@override final  int createdAt;
@override final  String? photo;
@override final  double? latitude;
@override final  double? longitude;
@override@JsonKey() final  bool synced;
@override@JsonKey() final  bool pinned;

/// Create a copy of Visit
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$VisitCopyWith<_Visit> get copyWith => __$VisitCopyWithImpl<_Visit>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Visit&&(identical(other.id, id) || other.id == id)&&(identical(other.shop, shop) || other.shop == shop)&&(identical(other.outcome, outcome) || other.outcome == outcome)&&(identical(other.note, note) || other.note == note)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.photo, photo) || other.photo == photo)&&(identical(other.latitude, latitude) || other.latitude == latitude)&&(identical(other.longitude, longitude) || other.longitude == longitude)&&(identical(other.synced, synced) || other.synced == synced)&&(identical(other.pinned, pinned) || other.pinned == pinned));
}


@override
int get hashCode {
    return Object.hash(runtimeType,id,shop,outcome,note,createdAt,photo,latitude,longitude,synced,pinned);
}

@override
String toString() {
    return 'Visit(id: $id, shop: $shop, outcome: $outcome, note: $note, createdAt: $createdAt, photo: $photo, latitude: $latitude, longitude: $longitude, synced: $synced, pinned: $pinned)';
}


}

/// @nodoc
abstract mixin class _$VisitCopyWith<$Res> implements $VisitCopyWith<$Res> {
  factory _$VisitCopyWith(_Visit value, $Res Function(_Visit) _then) = __$VisitCopyWithImpl;
@override @useResult
$Res call({
 String id, String shop, String outcome, String note, int createdAt, String? photo, double? latitude, double? longitude, bool synced, bool pinned
});




}
/// @nodoc
class __$VisitCopyWithImpl<$Res>
    implements _$VisitCopyWith<$Res> {
  __$VisitCopyWithImpl(this._self, this._then);

  final _Visit _self;
  final $Res Function(_Visit) _then;

/// Create a copy of Visit
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? shop = null,Object? outcome = null,Object? note = null,Object? createdAt = null,Object? photo = freezed,Object? latitude = freezed,Object? longitude = freezed,Object? synced = null,Object? pinned = null,}) {
  return _then(_Visit(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,shop: null == shop ? _self.shop : shop // ignore: cast_nullable_to_non_nullable
as String,outcome: null == outcome ? _self.outcome : outcome // ignore: cast_nullable_to_non_nullable
as String,note: null == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as String,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as int,photo: freezed == photo ? _self.photo : photo // ignore: cast_nullable_to_non_nullable
as String?,latitude: freezed == latitude ? _self.latitude : latitude // ignore: cast_nullable_to_non_nullable
as double?,longitude: freezed == longitude ? _self.longitude : longitude // ignore: cast_nullable_to_non_nullable
as double?,synced: null == synced ? _self.synced : synced // ignore: cast_nullable_to_non_nullable
as bool,pinned: null == pinned ? _self.pinned : pinned // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

// dart format on
