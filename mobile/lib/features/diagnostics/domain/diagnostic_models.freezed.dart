// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'diagnostic_models.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$DeviceSelection {

 String get brand; String get model; bool get isManualEntry;
/// Create a copy of DeviceSelection
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DeviceSelectionCopyWith<DeviceSelection> get copyWith => _$DeviceSelectionCopyWithImpl<DeviceSelection>(this as DeviceSelection, _$identity);

  /// Serializes this DeviceSelection to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as DeviceSelection;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is DeviceSelection&&(identical(other.brand, _this.brand) || other.brand == _this.brand)&&(identical(other.model, _this.model) || other.model == _this.model)&&(identical(other.isManualEntry, _this.isManualEntry) || other.isManualEntry == _this.isManualEntry));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as DeviceSelection;
  return Object.hash(runtimeType,_this.brand,_this.model,_this.isManualEntry);
}

@override
String toString() {
  final _this = this as DeviceSelection;
  return 'DeviceSelection(brand: ${_this.brand}, model: ${_this.model}, isManualEntry: ${_this.isManualEntry})';
}


}

/// @nodoc
abstract mixin class $DeviceSelectionCopyWith<$Res>  {
  factory $DeviceSelectionCopyWith(DeviceSelection value, $Res Function(DeviceSelection) _then) = _$DeviceSelectionCopyWithImpl;
@useResult
$Res call({
 String brand, String model, bool isManualEntry
});




}
/// @nodoc
class _$DeviceSelectionCopyWithImpl<$Res>
    implements $DeviceSelectionCopyWith<$Res> {
  _$DeviceSelectionCopyWithImpl(this._self, this._then);

  final DeviceSelection _self;
  final $Res Function(DeviceSelection) _then;

/// Create a copy of DeviceSelection
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? brand = null,Object? model = null,Object? isManualEntry = null,}) {
  return _then(DeviceSelection(
brand: null == brand ? _self.brand : brand // ignore: cast_nullable_to_non_nullable
as String,model: null == model ? _self.model : model // ignore: cast_nullable_to_non_nullable
as String,isManualEntry: null == isManualEntry ? _self.isManualEntry : isManualEntry // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [DeviceSelection].
extension DeviceSelectionPatterns on DeviceSelection {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _DeviceSelection value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _DeviceSelection() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _DeviceSelection value)  $default,){
final _that = this;
switch (_that) {
case _DeviceSelection():
return $default(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _DeviceSelection value)?  $default,){
final _that = this;
switch (_that) {
case _DeviceSelection() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String brand,  String model,  bool isManualEntry)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _DeviceSelection() when $default != null:
return $default(_that.brand,_that.model,_that.isManualEntry);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String brand,  String model,  bool isManualEntry)  $default,) {final _that = this;
switch (_that) {
case _DeviceSelection():
return $default(_that.brand,_that.model,_that.isManualEntry);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String brand,  String model,  bool isManualEntry)?  $default,) {final _that = this;
switch (_that) {
case _DeviceSelection() when $default != null:
return $default(_that.brand,_that.model,_that.isManualEntry);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _DeviceSelection implements DeviceSelection {
  const _DeviceSelection({required this.brand, required this.model, this.isManualEntry = false});
  factory _DeviceSelection.fromJson(Map<String, dynamic> json) => _$DeviceSelectionFromJson(json);

@override final  String brand;
@override final  String model;
@override@JsonKey() final  bool isManualEntry;

/// Create a copy of DeviceSelection
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$DeviceSelectionCopyWith<_DeviceSelection> get copyWith => __$DeviceSelectionCopyWithImpl<_DeviceSelection>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$DeviceSelectionToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _DeviceSelection&&(identical(other.brand, brand) || other.brand == brand)&&(identical(other.model, model) || other.model == model)&&(identical(other.isManualEntry, isManualEntry) || other.isManualEntry == isManualEntry));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,brand,model,isManualEntry);
}

@override
String toString() {
    return 'DeviceSelection(brand: $brand, model: $model, isManualEntry: $isManualEntry)';
}


}

/// @nodoc
abstract mixin class _$DeviceSelectionCopyWith<$Res> implements $DeviceSelectionCopyWith<$Res> {
  factory _$DeviceSelectionCopyWith(_DeviceSelection value, $Res Function(_DeviceSelection) _then) = __$DeviceSelectionCopyWithImpl;
@override @useResult
$Res call({
 String brand, String model, bool isManualEntry
});




}
/// @nodoc
class __$DeviceSelectionCopyWithImpl<$Res>
    implements _$DeviceSelectionCopyWith<$Res> {
  __$DeviceSelectionCopyWithImpl(this._self, this._then);

  final _DeviceSelection _self;
  final $Res Function(_DeviceSelection) _then;

/// Create a copy of DeviceSelection
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? brand = null,Object? model = null,Object? isManualEntry = null,}) {
  return _then(_DeviceSelection(
brand: null == brand ? _self.brand : brand // ignore: cast_nullable_to_non_nullable
as String,model: null == model ? _self.model : model // ignore: cast_nullable_to_non_nullable
as String,isManualEntry: null == isManualEntry ? _self.isManualEntry : isManualEntry // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}


/// @nodoc
mixin _$SafetyHazardItem {

 String get id; String get title; String get subtitle; bool get isCritical;
/// Create a copy of SafetyHazardItem
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SafetyHazardItemCopyWith<SafetyHazardItem> get copyWith => _$SafetyHazardItemCopyWithImpl<SafetyHazardItem>(this as SafetyHazardItem, _$identity);

  /// Serializes this SafetyHazardItem to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as SafetyHazardItem;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SafetyHazardItem&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.title, _this.title) || other.title == _this.title)&&(identical(other.subtitle, _this.subtitle) || other.subtitle == _this.subtitle)&&(identical(other.isCritical, _this.isCritical) || other.isCritical == _this.isCritical));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as SafetyHazardItem;
  return Object.hash(runtimeType,_this.id,_this.title,_this.subtitle,_this.isCritical);
}

@override
String toString() {
  final _this = this as SafetyHazardItem;
  return 'SafetyHazardItem(id: ${_this.id}, title: ${_this.title}, subtitle: ${_this.subtitle}, isCritical: ${_this.isCritical})';
}


}

/// @nodoc
abstract mixin class $SafetyHazardItemCopyWith<$Res>  {
  factory $SafetyHazardItemCopyWith(SafetyHazardItem value, $Res Function(SafetyHazardItem) _then) = _$SafetyHazardItemCopyWithImpl;
@useResult
$Res call({
 String id, String title, String subtitle, bool isCritical
});




}
/// @nodoc
class _$SafetyHazardItemCopyWithImpl<$Res>
    implements $SafetyHazardItemCopyWith<$Res> {
  _$SafetyHazardItemCopyWithImpl(this._self, this._then);

  final SafetyHazardItem _self;
  final $Res Function(SafetyHazardItem) _then;

/// Create a copy of SafetyHazardItem
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? title = null,Object? subtitle = null,Object? isCritical = null,}) {
  return _then(SafetyHazardItem(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,subtitle: null == subtitle ? _self.subtitle : subtitle // ignore: cast_nullable_to_non_nullable
as String,isCritical: null == isCritical ? _self.isCritical : isCritical // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [SafetyHazardItem].
extension SafetyHazardItemPatterns on SafetyHazardItem {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SafetyHazardItem value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SafetyHazardItem() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SafetyHazardItem value)  $default,){
final _that = this;
switch (_that) {
case _SafetyHazardItem():
return $default(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SafetyHazardItem value)?  $default,){
final _that = this;
switch (_that) {
case _SafetyHazardItem() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String title,  String subtitle,  bool isCritical)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SafetyHazardItem() when $default != null:
return $default(_that.id,_that.title,_that.subtitle,_that.isCritical);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String title,  String subtitle,  bool isCritical)  $default,) {final _that = this;
switch (_that) {
case _SafetyHazardItem():
return $default(_that.id,_that.title,_that.subtitle,_that.isCritical);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String title,  String subtitle,  bool isCritical)?  $default,) {final _that = this;
switch (_that) {
case _SafetyHazardItem() when $default != null:
return $default(_that.id,_that.title,_that.subtitle,_that.isCritical);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _SafetyHazardItem implements SafetyHazardItem {
  const _SafetyHazardItem({required this.id, required this.title, required this.subtitle, this.isCritical = false});
  factory _SafetyHazardItem.fromJson(Map<String, dynamic> json) => _$SafetyHazardItemFromJson(json);

@override final  String id;
@override final  String title;
@override final  String subtitle;
@override@JsonKey() final  bool isCritical;

/// Create a copy of SafetyHazardItem
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SafetyHazardItemCopyWith<_SafetyHazardItem> get copyWith => __$SafetyHazardItemCopyWithImpl<_SafetyHazardItem>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$SafetyHazardItemToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _SafetyHazardItem&&(identical(other.id, id) || other.id == id)&&(identical(other.title, title) || other.title == title)&&(identical(other.subtitle, subtitle) || other.subtitle == subtitle)&&(identical(other.isCritical, isCritical) || other.isCritical == isCritical));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,title,subtitle,isCritical);
}

@override
String toString() {
    return 'SafetyHazardItem(id: $id, title: $title, subtitle: $subtitle, isCritical: $isCritical)';
}


}

/// @nodoc
abstract mixin class _$SafetyHazardItemCopyWith<$Res> implements $SafetyHazardItemCopyWith<$Res> {
  factory _$SafetyHazardItemCopyWith(_SafetyHazardItem value, $Res Function(_SafetyHazardItem) _then) = __$SafetyHazardItemCopyWithImpl;
@override @useResult
$Res call({
 String id, String title, String subtitle, bool isCritical
});




}
/// @nodoc
class __$SafetyHazardItemCopyWithImpl<$Res>
    implements _$SafetyHazardItemCopyWith<$Res> {
  __$SafetyHazardItemCopyWithImpl(this._self, this._then);

  final _SafetyHazardItem _self;
  final $Res Function(_SafetyHazardItem) _then;

/// Create a copy of SafetyHazardItem
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? title = null,Object? subtitle = null,Object? isCritical = null,}) {
  return _then(_SafetyHazardItem(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,subtitle: null == subtitle ? _self.subtitle : subtitle // ignore: cast_nullable_to_non_nullable
as String,isCritical: null == isCritical ? _self.isCritical : isCritical // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}


/// @nodoc
mixin _$DiagnosticFinding {

 String get ruleId; String get probableCause; String get severity; List<String> get recommendedChecks;
/// Create a copy of DiagnosticFinding
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DiagnosticFindingCopyWith<DiagnosticFinding> get copyWith => _$DiagnosticFindingCopyWithImpl<DiagnosticFinding>(this as DiagnosticFinding, _$identity);

  /// Serializes this DiagnosticFinding to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as DiagnosticFinding;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is DiagnosticFinding&&(identical(other.ruleId, _this.ruleId) || other.ruleId == _this.ruleId)&&(identical(other.probableCause, _this.probableCause) || other.probableCause == _this.probableCause)&&(identical(other.severity, _this.severity) || other.severity == _this.severity)&&const DeepCollectionEquality().equals(other.recommendedChecks, _this.recommendedChecks));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as DiagnosticFinding;
  return Object.hash(runtimeType,_this.ruleId,_this.probableCause,_this.severity,const DeepCollectionEquality().hash(_this.recommendedChecks));
}

@override
String toString() {
  final _this = this as DiagnosticFinding;
  return 'DiagnosticFinding(ruleId: ${_this.ruleId}, probableCause: ${_this.probableCause}, severity: ${_this.severity}, recommendedChecks: ${_this.recommendedChecks})';
}


}

/// @nodoc
abstract mixin class $DiagnosticFindingCopyWith<$Res>  {
  factory $DiagnosticFindingCopyWith(DiagnosticFinding value, $Res Function(DiagnosticFinding) _then) = _$DiagnosticFindingCopyWithImpl;
@useResult
$Res call({
 String ruleId, String probableCause, String severity, List<String> recommendedChecks
});




}
/// @nodoc
class _$DiagnosticFindingCopyWithImpl<$Res>
    implements $DiagnosticFindingCopyWith<$Res> {
  _$DiagnosticFindingCopyWithImpl(this._self, this._then);

  final DiagnosticFinding _self;
  final $Res Function(DiagnosticFinding) _then;

/// Create a copy of DiagnosticFinding
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? ruleId = null,Object? probableCause = null,Object? severity = null,Object? recommendedChecks = null,}) {
  return _then(DiagnosticFinding(
ruleId: null == ruleId ? _self.ruleId : ruleId // ignore: cast_nullable_to_non_nullable
as String,probableCause: null == probableCause ? _self.probableCause : probableCause // ignore: cast_nullable_to_non_nullable
as String,severity: null == severity ? _self.severity : severity // ignore: cast_nullable_to_non_nullable
as String,recommendedChecks: null == recommendedChecks ? _self.recommendedChecks : recommendedChecks // ignore: cast_nullable_to_non_nullable
as List<String>,
  ));
}

}


/// Adds pattern-matching-related methods to [DiagnosticFinding].
extension DiagnosticFindingPatterns on DiagnosticFinding {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _DiagnosticFinding value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _DiagnosticFinding() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _DiagnosticFinding value)  $default,){
final _that = this;
switch (_that) {
case _DiagnosticFinding():
return $default(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _DiagnosticFinding value)?  $default,){
final _that = this;
switch (_that) {
case _DiagnosticFinding() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String ruleId,  String probableCause,  String severity,  List<String> recommendedChecks)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _DiagnosticFinding() when $default != null:
return $default(_that.ruleId,_that.probableCause,_that.severity,_that.recommendedChecks);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String ruleId,  String probableCause,  String severity,  List<String> recommendedChecks)  $default,) {final _that = this;
switch (_that) {
case _DiagnosticFinding():
return $default(_that.ruleId,_that.probableCause,_that.severity,_that.recommendedChecks);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String ruleId,  String probableCause,  String severity,  List<String> recommendedChecks)?  $default,) {final _that = this;
switch (_that) {
case _DiagnosticFinding() when $default != null:
return $default(_that.ruleId,_that.probableCause,_that.severity,_that.recommendedChecks);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _DiagnosticFinding implements DiagnosticFinding {
  const _DiagnosticFinding({required this.ruleId, required this.probableCause, required this.severity,  List<String> recommendedChecks = const <String>[]}): _recommendedChecks = recommendedChecks;
  factory _DiagnosticFinding.fromJson(Map<String, dynamic> json) => _$DiagnosticFindingFromJson(json);

@override final  String ruleId;
@override final  String probableCause;
@override final  String severity;
 final  List<String> _recommendedChecks;
@override@JsonKey() List<String> get recommendedChecks {
  if (_recommendedChecks is EqualUnmodifiableListView) return _recommendedChecks;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_recommendedChecks);
}


/// Create a copy of DiagnosticFinding
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$DiagnosticFindingCopyWith<_DiagnosticFinding> get copyWith => __$DiagnosticFindingCopyWithImpl<_DiagnosticFinding>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$DiagnosticFindingToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _DiagnosticFinding&&(identical(other.ruleId, ruleId) || other.ruleId == ruleId)&&(identical(other.probableCause, probableCause) || other.probableCause == probableCause)&&(identical(other.severity, severity) || other.severity == severity)&&const DeepCollectionEquality().equals(other.recommendedChecks, _recommendedChecks));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,ruleId,probableCause,severity,const DeepCollectionEquality().hash(_recommendedChecks));
}

@override
String toString() {
    return 'DiagnosticFinding(ruleId: $ruleId, probableCause: $probableCause, severity: $severity, recommendedChecks: $recommendedChecks)';
}


}

/// @nodoc
abstract mixin class _$DiagnosticFindingCopyWith<$Res> implements $DiagnosticFindingCopyWith<$Res> {
  factory _$DiagnosticFindingCopyWith(_DiagnosticFinding value, $Res Function(_DiagnosticFinding) _then) = __$DiagnosticFindingCopyWithImpl;
@override @useResult
$Res call({
 String ruleId, String probableCause, String severity, List<String> recommendedChecks
});




}
/// @nodoc
class __$DiagnosticFindingCopyWithImpl<$Res>
    implements _$DiagnosticFindingCopyWith<$Res> {
  __$DiagnosticFindingCopyWithImpl(this._self, this._then);

  final _DiagnosticFinding _self;
  final $Res Function(_DiagnosticFinding) _then;

/// Create a copy of DiagnosticFinding
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? ruleId = null,Object? probableCause = null,Object? severity = null,Object? recommendedChecks = null,}) {
  return _then(_DiagnosticFinding(
ruleId: null == ruleId ? _self.ruleId : ruleId // ignore: cast_nullable_to_non_nullable
as String,probableCause: null == probableCause ? _self.probableCause : probableCause // ignore: cast_nullable_to_non_nullable
as String,severity: null == severity ? _self.severity : severity // ignore: cast_nullable_to_non_nullable
as String,recommendedChecks: null == recommendedChecks ? _self._recommendedChecks : recommendedChecks // ignore: cast_nullable_to_non_nullable
as List<String>,
  ));
}


}


/// @nodoc
mixin _$DiagnosticReportData {

 String get id; DateTime get createdAt; DeviceSelection get device; DiagnosticInputMode get inputMode; bool get safetyCheckPassed; DiagnosticSessionStatus get status; List<String> get confirmedObservations; List<DiagnosticFinding> get possibleFaults; List<String> get triggeredHazards; String get userNotes; bool get excludePhotosOnExport; bool get isSamplePreview; String? get serviceNotice;
/// Create a copy of DiagnosticReportData
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DiagnosticReportDataCopyWith<DiagnosticReportData> get copyWith => _$DiagnosticReportDataCopyWithImpl<DiagnosticReportData>(this as DiagnosticReportData, _$identity);

  /// Serializes this DiagnosticReportData to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as DiagnosticReportData;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is DiagnosticReportData&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt)&&(identical(other.device, _this.device) || other.device == _this.device)&&(identical(other.inputMode, _this.inputMode) || other.inputMode == _this.inputMode)&&(identical(other.safetyCheckPassed, _this.safetyCheckPassed) || other.safetyCheckPassed == _this.safetyCheckPassed)&&(identical(other.status, _this.status) || other.status == _this.status)&&const DeepCollectionEquality().equals(other.confirmedObservations, _this.confirmedObservations)&&const DeepCollectionEquality().equals(other.possibleFaults, _this.possibleFaults)&&const DeepCollectionEquality().equals(other.triggeredHazards, _this.triggeredHazards)&&(identical(other.userNotes, _this.userNotes) || other.userNotes == _this.userNotes)&&(identical(other.excludePhotosOnExport, _this.excludePhotosOnExport) || other.excludePhotosOnExport == _this.excludePhotosOnExport)&&(identical(other.isSamplePreview, _this.isSamplePreview) || other.isSamplePreview == _this.isSamplePreview)&&(identical(other.serviceNotice, _this.serviceNotice) || other.serviceNotice == _this.serviceNotice));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as DiagnosticReportData;
  return Object.hash(runtimeType,_this.id,_this.createdAt,_this.device,_this.inputMode,_this.safetyCheckPassed,_this.status,const DeepCollectionEquality().hash(_this.confirmedObservations),const DeepCollectionEquality().hash(_this.possibleFaults),const DeepCollectionEquality().hash(_this.triggeredHazards),_this.userNotes,_this.excludePhotosOnExport,_this.isSamplePreview,_this.serviceNotice);
}

@override
String toString() {
  final _this = this as DiagnosticReportData;
  return 'DiagnosticReportData(id: ${_this.id}, createdAt: ${_this.createdAt}, device: ${_this.device}, inputMode: ${_this.inputMode}, safetyCheckPassed: ${_this.safetyCheckPassed}, status: ${_this.status}, confirmedObservations: ${_this.confirmedObservations}, possibleFaults: ${_this.possibleFaults}, triggeredHazards: ${_this.triggeredHazards}, userNotes: ${_this.userNotes}, excludePhotosOnExport: ${_this.excludePhotosOnExport}, isSamplePreview: ${_this.isSamplePreview}, serviceNotice: ${_this.serviceNotice})';
}


}

/// @nodoc
abstract mixin class $DiagnosticReportDataCopyWith<$Res>  {
  factory $DiagnosticReportDataCopyWith(DiagnosticReportData value, $Res Function(DiagnosticReportData) _then) = _$DiagnosticReportDataCopyWithImpl;
@useResult
$Res call({
 String id, DateTime createdAt, DeviceSelection device, DiagnosticInputMode inputMode, bool safetyCheckPassed, DiagnosticSessionStatus status, List<String> confirmedObservations, List<DiagnosticFinding> possibleFaults, List<String> triggeredHazards, String userNotes, bool excludePhotosOnExport, bool isSamplePreview, String? serviceNotice
});


$DeviceSelectionCopyWith<$Res> get device;

}
/// @nodoc
class _$DiagnosticReportDataCopyWithImpl<$Res>
    implements $DiagnosticReportDataCopyWith<$Res> {
  _$DiagnosticReportDataCopyWithImpl(this._self, this._then);

  final DiagnosticReportData _self;
  final $Res Function(DiagnosticReportData) _then;

/// Create a copy of DiagnosticReportData
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? createdAt = null,Object? device = null,Object? inputMode = null,Object? safetyCheckPassed = null,Object? status = null,Object? confirmedObservations = null,Object? possibleFaults = null,Object? triggeredHazards = null,Object? userNotes = null,Object? excludePhotosOnExport = null,Object? isSamplePreview = null,Object? serviceNotice = freezed,}) {
  return _then(DiagnosticReportData(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,device: null == device ? _self.device : device // ignore: cast_nullable_to_non_nullable
as DeviceSelection,inputMode: null == inputMode ? _self.inputMode : inputMode // ignore: cast_nullable_to_non_nullable
as DiagnosticInputMode,safetyCheckPassed: null == safetyCheckPassed ? _self.safetyCheckPassed : safetyCheckPassed // ignore: cast_nullable_to_non_nullable
as bool,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as DiagnosticSessionStatus,confirmedObservations: null == confirmedObservations ? _self.confirmedObservations : confirmedObservations // ignore: cast_nullable_to_non_nullable
as List<String>,possibleFaults: null == possibleFaults ? _self.possibleFaults : possibleFaults // ignore: cast_nullable_to_non_nullable
as List<DiagnosticFinding>,triggeredHazards: null == triggeredHazards ? _self.triggeredHazards : triggeredHazards // ignore: cast_nullable_to_non_nullable
as List<String>,userNotes: null == userNotes ? _self.userNotes : userNotes // ignore: cast_nullable_to_non_nullable
as String,excludePhotosOnExport: null == excludePhotosOnExport ? _self.excludePhotosOnExport : excludePhotosOnExport // ignore: cast_nullable_to_non_nullable
as bool,isSamplePreview: null == isSamplePreview ? _self.isSamplePreview : isSamplePreview // ignore: cast_nullable_to_non_nullable
as bool,serviceNotice: freezed == serviceNotice ? _self.serviceNotice : serviceNotice // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}
/// Create a copy of DiagnosticReportData
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$DeviceSelectionCopyWith<$Res> get device {
  
  return $DeviceSelectionCopyWith<$Res>(_self.device, (value) {
    return _then(_self.copyWith(device: value));
  });
}
}


/// Adds pattern-matching-related methods to [DiagnosticReportData].
extension DiagnosticReportDataPatterns on DiagnosticReportData {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _DiagnosticReportData value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _DiagnosticReportData() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _DiagnosticReportData value)  $default,){
final _that = this;
switch (_that) {
case _DiagnosticReportData():
return $default(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _DiagnosticReportData value)?  $default,){
final _that = this;
switch (_that) {
case _DiagnosticReportData() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  DateTime createdAt,  DeviceSelection device,  DiagnosticInputMode inputMode,  bool safetyCheckPassed,  DiagnosticSessionStatus status,  List<String> confirmedObservations,  List<DiagnosticFinding> possibleFaults,  List<String> triggeredHazards,  String userNotes,  bool excludePhotosOnExport,  bool isSamplePreview,  String? serviceNotice)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _DiagnosticReportData() when $default != null:
return $default(_that.id,_that.createdAt,_that.device,_that.inputMode,_that.safetyCheckPassed,_that.status,_that.confirmedObservations,_that.possibleFaults,_that.triggeredHazards,_that.userNotes,_that.excludePhotosOnExport,_that.isSamplePreview,_that.serviceNotice);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  DateTime createdAt,  DeviceSelection device,  DiagnosticInputMode inputMode,  bool safetyCheckPassed,  DiagnosticSessionStatus status,  List<String> confirmedObservations,  List<DiagnosticFinding> possibleFaults,  List<String> triggeredHazards,  String userNotes,  bool excludePhotosOnExport,  bool isSamplePreview,  String? serviceNotice)  $default,) {final _that = this;
switch (_that) {
case _DiagnosticReportData():
return $default(_that.id,_that.createdAt,_that.device,_that.inputMode,_that.safetyCheckPassed,_that.status,_that.confirmedObservations,_that.possibleFaults,_that.triggeredHazards,_that.userNotes,_that.excludePhotosOnExport,_that.isSamplePreview,_that.serviceNotice);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  DateTime createdAt,  DeviceSelection device,  DiagnosticInputMode inputMode,  bool safetyCheckPassed,  DiagnosticSessionStatus status,  List<String> confirmedObservations,  List<DiagnosticFinding> possibleFaults,  List<String> triggeredHazards,  String userNotes,  bool excludePhotosOnExport,  bool isSamplePreview,  String? serviceNotice)?  $default,) {final _that = this;
switch (_that) {
case _DiagnosticReportData() when $default != null:
return $default(_that.id,_that.createdAt,_that.device,_that.inputMode,_that.safetyCheckPassed,_that.status,_that.confirmedObservations,_that.possibleFaults,_that.triggeredHazards,_that.userNotes,_that.excludePhotosOnExport,_that.isSamplePreview,_that.serviceNotice);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _DiagnosticReportData implements DiagnosticReportData {
  const _DiagnosticReportData({required this.id, required this.createdAt, required this.device, required this.inputMode, required this.safetyCheckPassed, required this.status,  List<String> confirmedObservations = const <String>[],  List<DiagnosticFinding> possibleFaults = const <DiagnosticFinding>[],  List<String> triggeredHazards = const <String>[], this.userNotes = '', this.excludePhotosOnExport = false, this.isSamplePreview = false, this.serviceNotice}): _confirmedObservations = confirmedObservations,_possibleFaults = possibleFaults,_triggeredHazards = triggeredHazards;
  factory _DiagnosticReportData.fromJson(Map<String, dynamic> json) => _$DiagnosticReportDataFromJson(json);

@override final  String id;
@override final  DateTime createdAt;
@override final  DeviceSelection device;
@override final  DiagnosticInputMode inputMode;
@override final  bool safetyCheckPassed;
@override final  DiagnosticSessionStatus status;
 final  List<String> _confirmedObservations;
@override@JsonKey() List<String> get confirmedObservations {
  if (_confirmedObservations is EqualUnmodifiableListView) return _confirmedObservations;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_confirmedObservations);
}

 final  List<DiagnosticFinding> _possibleFaults;
@override@JsonKey() List<DiagnosticFinding> get possibleFaults {
  if (_possibleFaults is EqualUnmodifiableListView) return _possibleFaults;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_possibleFaults);
}

 final  List<String> _triggeredHazards;
@override@JsonKey() List<String> get triggeredHazards {
  if (_triggeredHazards is EqualUnmodifiableListView) return _triggeredHazards;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_triggeredHazards);
}

@override@JsonKey() final  String userNotes;
@override@JsonKey() final  bool excludePhotosOnExport;
@override@JsonKey() final  bool isSamplePreview;
@override final  String? serviceNotice;

/// Create a copy of DiagnosticReportData
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$DiagnosticReportDataCopyWith<_DiagnosticReportData> get copyWith => __$DiagnosticReportDataCopyWithImpl<_DiagnosticReportData>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$DiagnosticReportDataToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _DiagnosticReportData&&(identical(other.id, id) || other.id == id)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.device, device) || other.device == device)&&(identical(other.inputMode, inputMode) || other.inputMode == inputMode)&&(identical(other.safetyCheckPassed, safetyCheckPassed) || other.safetyCheckPassed == safetyCheckPassed)&&(identical(other.status, status) || other.status == status)&&const DeepCollectionEquality().equals(other.confirmedObservations, _confirmedObservations)&&const DeepCollectionEquality().equals(other.possibleFaults, _possibleFaults)&&const DeepCollectionEquality().equals(other.triggeredHazards, _triggeredHazards)&&(identical(other.userNotes, userNotes) || other.userNotes == userNotes)&&(identical(other.excludePhotosOnExport, excludePhotosOnExport) || other.excludePhotosOnExport == excludePhotosOnExport)&&(identical(other.isSamplePreview, isSamplePreview) || other.isSamplePreview == isSamplePreview)&&(identical(other.serviceNotice, serviceNotice) || other.serviceNotice == serviceNotice));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,createdAt,device,inputMode,safetyCheckPassed,status,const DeepCollectionEquality().hash(_confirmedObservations),const DeepCollectionEquality().hash(_possibleFaults),const DeepCollectionEquality().hash(_triggeredHazards),userNotes,excludePhotosOnExport,isSamplePreview,serviceNotice);
}

@override
String toString() {
    return 'DiagnosticReportData(id: $id, createdAt: $createdAt, device: $device, inputMode: $inputMode, safetyCheckPassed: $safetyCheckPassed, status: $status, confirmedObservations: $confirmedObservations, possibleFaults: $possibleFaults, triggeredHazards: $triggeredHazards, userNotes: $userNotes, excludePhotosOnExport: $excludePhotosOnExport, isSamplePreview: $isSamplePreview, serviceNotice: $serviceNotice)';
}


}

/// @nodoc
abstract mixin class _$DiagnosticReportDataCopyWith<$Res> implements $DiagnosticReportDataCopyWith<$Res> {
  factory _$DiagnosticReportDataCopyWith(_DiagnosticReportData value, $Res Function(_DiagnosticReportData) _then) = __$DiagnosticReportDataCopyWithImpl;
@override @useResult
$Res call({
 String id, DateTime createdAt, DeviceSelection device, DiagnosticInputMode inputMode, bool safetyCheckPassed, DiagnosticSessionStatus status, List<String> confirmedObservations, List<DiagnosticFinding> possibleFaults, List<String> triggeredHazards, String userNotes, bool excludePhotosOnExport, bool isSamplePreview, String? serviceNotice
});


@override $DeviceSelectionCopyWith<$Res> get device;

}
/// @nodoc
class __$DiagnosticReportDataCopyWithImpl<$Res>
    implements _$DiagnosticReportDataCopyWith<$Res> {
  __$DiagnosticReportDataCopyWithImpl(this._self, this._then);

  final _DiagnosticReportData _self;
  final $Res Function(_DiagnosticReportData) _then;

/// Create a copy of DiagnosticReportData
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? createdAt = null,Object? device = null,Object? inputMode = null,Object? safetyCheckPassed = null,Object? status = null,Object? confirmedObservations = null,Object? possibleFaults = null,Object? triggeredHazards = null,Object? userNotes = null,Object? excludePhotosOnExport = null,Object? isSamplePreview = null,Object? serviceNotice = freezed,}) {
  return _then(_DiagnosticReportData(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,device: null == device ? _self.device : device // ignore: cast_nullable_to_non_nullable
as DeviceSelection,inputMode: null == inputMode ? _self.inputMode : inputMode // ignore: cast_nullable_to_non_nullable
as DiagnosticInputMode,safetyCheckPassed: null == safetyCheckPassed ? _self.safetyCheckPassed : safetyCheckPassed // ignore: cast_nullable_to_non_nullable
as bool,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as DiagnosticSessionStatus,confirmedObservations: null == confirmedObservations ? _self._confirmedObservations : confirmedObservations // ignore: cast_nullable_to_non_nullable
as List<String>,possibleFaults: null == possibleFaults ? _self._possibleFaults : possibleFaults // ignore: cast_nullable_to_non_nullable
as List<DiagnosticFinding>,triggeredHazards: null == triggeredHazards ? _self._triggeredHazards : triggeredHazards // ignore: cast_nullable_to_non_nullable
as List<String>,userNotes: null == userNotes ? _self.userNotes : userNotes // ignore: cast_nullable_to_non_nullable
as String,excludePhotosOnExport: null == excludePhotosOnExport ? _self.excludePhotosOnExport : excludePhotosOnExport // ignore: cast_nullable_to_non_nullable
as bool,isSamplePreview: null == isSamplePreview ? _self.isSamplePreview : isSamplePreview // ignore: cast_nullable_to_non_nullable
as bool,serviceNotice: freezed == serviceNotice ? _self.serviceNotice : serviceNotice // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

/// Create a copy of DiagnosticReportData
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$DeviceSelectionCopyWith<$Res> get device {
  
  return $DeviceSelectionCopyWith<$Res>(_self.device, (value) {
    return _then(_self.copyWith(device: value));
  });
}
}

// dart format on
