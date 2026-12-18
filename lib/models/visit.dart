import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:isar_plus/isar_plus.dart' hide id;
part 'visit.freezed.dart';
part 'visit.g.dart';

@freezed
@collection
abstract class Visit with _$Visit {
  const Visit._();
  const factory Visit({
    required String id,
    required String shop,
    required String outcome,
    required String note,
    required int createdAt,
    String? photo,
    double? latitude,
    double? longitude,
    @Default(false) bool synced,
    @Default(false) bool pinned,
  }) = _Visit;
}
