/// Marine species profile stored in Cloud Firestore `marine_species`.
class SpeciesModel {
  final String id;
  final String name;
  final String scientificName;
  final String
  category; // Turtle, Fish, Mammal, Shark & Ray, Invertebrate, Coral
  final String status; // IUCN status
  final String habitat;
  final String diet;
  final String lifespan;
  final String distribution;
  final bool foundInMalaysia;
  final String imageUrl;
  final String description;
  final String threats;
  final String conservationMethods;
  final String fact;
  final String sourceReference;

  const SpeciesModel({
    required this.id,
    required this.name,
    required this.scientificName,
    required this.category,
    required this.status,
    required this.habitat,
    required this.diet,
    this.lifespan = 'Varies / Not well documented',
    required this.distribution,
    this.foundInMalaysia = false,
    required this.imageUrl,
    required this.description,
    required this.threats,
    required this.conservationMethods,
    required this.fact,
    required this.sourceReference,
  });

  factory SpeciesModel.fromMap(Map<String, dynamic> map, String id) {
    return SpeciesModel(
      id: id,
      name: map['name'] as String? ?? '',
      scientificName: map['scientificName'] as String? ?? '',
      category: map['category'] as String? ?? 'Fish',
      status: map['status'] as String? ?? 'Least Concern',
      habitat: map['habitat'] as String? ?? '',
      diet: map['diet'] as String? ?? '',
      lifespan: map['lifespan'] as String? ?? 'Varies / Not well documented',
      distribution:
          map['distribution'] as String? ?? 'Tropical & coastal waters',
      foundInMalaysia: map['foundInMalaysia'] as bool? ?? false,
      imageUrl: map['imageUrl'] as String? ?? map['image'] as String? ?? '',
      description: map['description'] as String? ?? '',
      threats: map['threats'] as String? ?? '',
      conservationMethods:
          map['conservationMethods'] as String? ??
          'Marine protected areas, pollution reduction, and sustainable fishing.',
      fact: map['fact'] as String? ?? '',
      sourceReference:
          map['sourceReference'] as String? ?? 'IUCN Red List / NOAA',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'scientificName': scientificName,
      'category': category,
      'status': status,
      'habitat': habitat,
      'diet': diet,
      'lifespan': lifespan,
      'distribution': distribution,
      'foundInMalaysia': foundInMalaysia,
      'imageUrl': imageUrl,
      'image': imageUrl,
      'description': description,
      'threats': threats,
      'conservationMethods': conservationMethods,
      'fact': fact,
      'sourceReference': sourceReference,
    };
  }
}
