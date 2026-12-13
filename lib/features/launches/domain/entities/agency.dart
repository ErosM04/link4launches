/// Government agency or private company that builds the rocket.
class Agency {
  final String logoUrl;
  final String name;
  final String type;
  final String countryCode; // cca2, e.g. 'US'
  final String administrator;
  final String description;

  const Agency({
    required this.logoUrl,
    required this.name,
    required this.type,
    required this.countryCode,
    required this.administrator,
    required this.description,
  });

  @override
  bool operator ==(Object other) =>
      other is Agency &&
      other.name == name &&
      other.countryCode == countryCode &&
      other.logoUrl == logoUrl;

  @override
  int get hashCode => Object.hash(name, countryCode, logoUrl);
}
