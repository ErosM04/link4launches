import 'rocket.dart';

/// A single launch shown in the home page and in the launch detail page.
class Launch {
  final String name;
  final String status;
  final String net; // ISO-8601 timestamp
  final String imageUrl;
  final String missionDescription;
  final String padMapUrl;
  final Rocket rocket;

  const Launch({
    required this.name,
    required this.status,
    required this.net,
    required this.imageUrl,
    required this.missionDescription,
    required this.padMapUrl,
    required this.rocket,
  });

  @override
  bool operator ==(Object other) =>
      other is Launch &&
      other.name == name &&
      other.status == status &&
      other.net == net &&
      other.rocket == rocket;

  @override
  int get hashCode => Object.hash(name, status, net, rocket);
}
