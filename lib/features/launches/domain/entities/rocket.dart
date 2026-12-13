import 'agency.dart';

/// Rocket configuration used by a launch.
class Rocket {
  final String id;
  final String url;
  final String name;
  final String fullName;
  final String imageUrl;
  final String description;
  final int height;
  final int maxStages;
  final int liftoffThrust;
  final int liftoffMass;
  final int leoCapacity;
  final int gtoCapacity;
  final int successfulLaunches;
  final int failedLaunches;
  final Agency manufacturer;

  const Rocket({
    required this.id,
    required this.url,
    required this.name,
    required this.fullName,
    required this.imageUrl,
    required this.description,
    required this.height,
    required this.maxStages,
    required this.liftoffThrust,
    required this.liftoffMass,
    required this.leoCapacity,
    required this.gtoCapacity,
    required this.successfulLaunches,
    required this.failedLaunches,
    required this.manufacturer,
  });

  @override
  bool operator ==(Object other) =>
      other is Rocket &&
      other.id == id &&
      other.name == name &&
      other.manufacturer == manufacturer;

  @override
  int get hashCode => Object.hash(id, name, manufacturer);
}
