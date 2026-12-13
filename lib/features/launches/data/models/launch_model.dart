import '../../domain/entities/agency.dart';
import '../../domain/entities/launch.dart';
import '../../domain/entities/rocket.dart';

/// Maps Launch Library 2 JSON to domain entities and back to cache JSON.
class LaunchModel {
  final String name;
  final String status;
  final String net;
  final String imageUrl;
  final String missionDescription;
  final String padMapUrl;
  final RocketModel rocket;

  const LaunchModel({
    required this.name,
    required this.status,
    required this.net,
    required this.imageUrl,
    required this.missionDescription,
    required this.padMapUrl,
    required this.rocket,
  });

  factory LaunchModel.fromJson(Map<String, dynamic> json) {
    final rocketJson = _map(json['rocket']);
    final configuration = _map(rocketJson['configuration']);
    final data = _map(configuration['data']);
    final manufacturer = _map(data['manufacturer']);

    return LaunchModel(
      name: _string(json['name']),
      status: _string(_map(json['status'])['abbrev']),
      net: _string(json['net']),
      imageUrl: _string(json['image']),
      missionDescription: _string(_map(json['mission'])['description']),
      padMapUrl: _string(_map(json['pad'])['map_url']),
      rocket: RocketModel(
        id: _string(configuration['id']),
        url: _string(configuration['url']),
        name: _string(configuration['name']),
        fullName: _string(configuration['full_name']),
        imageUrl: _string(data['image_url']).isNotEmpty
            ? _string(data['image_url'])
            : _string(configuration['image_url']),
        description: _string(data['description']).isNotEmpty
            ? _string(data['description'])
            : _string(configuration['description']),
        height: _int(data['length']),
        maxStages: _int(data['max_stage']),
        liftoffThrust: _int(data['to_thrust']),
        liftoffMass: _int(data['launch_mass']),
        leoCapacity: _int(data['leo_capacity']),
        gtoCapacity: _int(data['gto_capacity']),
        successfulLaunches: _int(data['successful_launches']),
        failedLaunches: _int(data['failed_launches']),
        manufacturer: AgencyModel(
          logoUrl: _string(manufacturer['logo_url']),
          name: _string(manufacturer['name']),
          type: _string(manufacturer['type']),
          countryCode: _string(manufacturer['country_code']),
          administrator: _string(manufacturer['administrator']),
          description: _string(manufacturer['description']),
        ),
      ),
    );
  }

  Launch toEntity() => Launch(
        name: name,
        status: status,
        net: net,
        imageUrl: imageUrl,
        missionDescription: missionDescription,
        padMapUrl: padMapUrl,
        rocket: rocket.toEntity(),
      );

  /// Serializes back to the same nested shape consumed by [fromJson].
  Map<String, dynamic> toJson() => {
        'name': name,
        'status': {'abbrev': status},
        'net': net,
        'image': imageUrl,
        'mission': {'description': missionDescription},
        'pad': {'map_url': padMapUrl},
        'rocket': {
          'configuration': {
            'id': rocket.id,
            'url': rocket.url,
            'name': rocket.name,
            'full_name': rocket.fullName,
            'image_url': rocket.imageUrl,
            'data': {
              'image_url': rocket.imageUrl,
              'description': rocket.description,
              'length': rocket.height,
              'max_stage': rocket.maxStages,
              'to_thrust': rocket.liftoffThrust,
              'launch_mass': rocket.liftoffMass,
              'leo_capacity': rocket.leoCapacity,
              'gto_capacity': rocket.gtoCapacity,
              'successful_launches': rocket.successfulLaunches,
              'failed_launches': rocket.failedLaunches,
              'manufacturer': {
                'logo_url': rocket.manufacturer.logoUrl,
                'name': rocket.manufacturer.name,
                'type': rocket.manufacturer.type,
                'country_code': rocket.manufacturer.countryCode,
                'administrator': rocket.manufacturer.administrator,
                'description': rocket.manufacturer.description,
              },
            },
          },
        },
      };
}

class RocketModel {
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
  final AgencyModel manufacturer;

  const RocketModel({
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

  Rocket toEntity() => Rocket(
        id: id,
        url: url,
        name: name,
        fullName: fullName,
        imageUrl: imageUrl,
        description: description,
        height: height,
        maxStages: maxStages,
        liftoffThrust: liftoffThrust,
        liftoffMass: liftoffMass,
        leoCapacity: leoCapacity,
        gtoCapacity: gtoCapacity,
        successfulLaunches: successfulLaunches,
        failedLaunches: failedLaunches,
        manufacturer: manufacturer.toEntity(),
      );
}

class AgencyModel {
  final String logoUrl;
  final String name;
  final String type;
  final String countryCode;
  final String administrator;
  final String description;

  const AgencyModel({
    required this.logoUrl,
    required this.name,
    required this.type,
    required this.countryCode,
    required this.administrator,
    required this.description,
  });

  Agency toEntity() => Agency(
        logoUrl: logoUrl,
        name: name,
        type: type,
        countryCode: countryCode,
        administrator: administrator,
        description: description,
      );
}

Map<String, dynamic> _map(dynamic value) =>
    value is Map ? Map<String, dynamic>.from(value) : const {};

String _string(dynamic value) => value?.toString() ?? '';

int _int(dynamic value) {
  if (value is num) return value.toInt();
  final text = value?.toString() ?? '';
  if (text.isEmpty) return -1;
  final dot = text.indexOf('.');
  return int.tryParse(dot == -1 ? text : text.substring(0, dot)) ?? -1;
}
