import 'package:equatable/equatable.dart';

/// Pure domain entity representing a location locality.
class LocationEntity extends Equatable {
  /// Null for an area the customer typed because it is not in the list.
  final int? id;
  final String displayName;

  const LocationEntity({
    required this.id,
    required this.displayName,
  });

  /// "Andheri West" in "Andheri West, Mumbai, Maharashtra".
  String get name => displayName.split(',').first.trim();

  /// "Mumbai · Maharashtra" in "Andheri West, Mumbai, Maharashtra".
  String get region =>
      displayName.split(',').skip(1).map((part) => part.trim()).join(' · ');

  @override
  List<Object?> get props => [id, displayName];
}
