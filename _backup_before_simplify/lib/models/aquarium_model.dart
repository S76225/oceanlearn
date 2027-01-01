import 'package:flutter/material.dart';

/// Collectible creature or decoration inside the Virtual Aquarium.
class AquariumCreature {
  final String id;
  final String name;
  final String scientificName;
  final int requiredPoints;
  final String
  type; // fish, clownfish, coral, turtle, dolphin, shark, whale_shark, manta, badge
  final String funFact;
  final String conservationNote;
  final Color primaryColor;
  final Color accentColor;
  final double depthRatio; // 0.15 (near top) .. 0.85 (near floor)
  final double speed; // animation cycles per loop
  final double size; // visual base size

  const AquariumCreature({
    required this.id,
    required this.name,
    required this.scientificName,
    required this.requiredPoints,
    required this.type,
    required this.funFact,
    required this.conservationNote,
    required this.primaryColor,
    required this.accentColor,
    required this.depthRatio,
    required this.speed,
    required this.size,
  });

  static const List<AquariumCreature> catalog = [
    AquariumCreature(
      id: 'tropical_fish',
      name: 'Small Tropical Fish',
      scientificName: 'Chromis viridis',
      requiredPoints: 0,
      type: 'fish',
      funFact:
          'Green chromis swim in shimmering schools above branching coral heads and dart inside when predators approach.',
      conservationNote:
          'Healthy coral reefs depend on small reef fish to balance algae and nourish larger predators.',
      primaryColor: Color(0xFF38BDF8),
      accentColor: Color(0xFFFDE047),
      depthRatio: 0.30,
      speed: 1.2,
      size: 40,
    ),
    AquariumCreature(
      id: 'clownfish',
      name: 'Clownfish',
      scientificName: 'Amphiprion ocellaris',
      requiredPoints: 20,
      type: 'clownfish',
      funFact:
          'Clownfish produce a special mucus coating that protects them from sea anemone stings.',
      conservationNote:
          'Reducing coral bleaching and avoiding wild reef collection keeps anemone habitats thriving.',
      primaryColor: Color(0xFFFF7A3D),
      accentColor: Color(0xFFFFFFFF),
      depthRatio: 0.62,
      speed: 0.9,
      size: 44,
    ),
    AquariumCreature(
      id: 'coral_decoration',
      name: 'Coral Reef Decoration',
      scientificName: 'Acropora & soft corals',
      requiredPoints: 50,
      type: 'coral',
      funFact:
          'Coral reefs cover less than 1% of the ocean floor yet shelter roughly 25% of all marine species.',
      conservationNote:
          'Never stand on or touch corals while snorkelling; choose reef-safe sunscreen.',
      primaryColor: Color(0xFFFF6B81),
      accentColor: Color(0xFF00C2A8),
      depthRatio: 0.88,
      speed: 0.5,
      size: 90,
    ),
    AquariumCreature(
      id: 'sea_turtle',
      name: 'Sea Turtle',
      scientificName: 'Eretmochelys imbricata',
      requiredPoints: 80,
      type: 'turtle',
      funFact:
          'Hawksbill and Green sea turtles are iconic visitors to Malaysian islands like Redang, Tioman, and Sipadan.',
      conservationNote:
          'Keeping plastic bags out of the ocean prevents turtles from mistaking them for jellyfish.',
      primaryColor: Color(0xFF22C55E),
      accentColor: Color(0xFF14532D),
      depthRatio: 0.44,
      speed: 0.55,
      size: 68,
    ),
    AquariumCreature(
      id: 'dolphin',
      name: 'Bottlenose Dolphin',
      scientificName: 'Tursiops truncatus',
      requiredPoints: 120,
      type: 'dolphin',
      funFact:
          'Dolphins use clicks and echoes (echolocation) to navigate murky waters and locate fish accurately.',
      conservationNote:
          'Lowering underwater boat noise and eliminating ghost fishing nets keeps dolphin pods safe.',
      primaryColor: Color(0xFF93C5FD),
      accentColor: Color(0xFFE0F2FE),
      depthRatio: 0.24,
      speed: 0.85,
      size: 86,
    ),
    AquariumCreature(
      id: 'reef_shark',
      name: 'Blacktip Reef Shark',
      scientificName: 'Carcharhinus melanopterus',
      requiredPoints: 160,
      type: 'shark',
      funFact:
          'Shy and crucial to reef health, blacktip reef sharks are commonly seen patrolling shallow reefs in Borneo.',
      conservationNote:
          'As apex predators, reef sharks prevent overpopulation of weaker fish and keep ecosystems resilient.',
      primaryColor: Color(0xFF64748B),
      accentColor: Color(0xFF0F172A),
      depthRatio: 0.52,
      speed: 0.72,
      size: 96,
    ),
    AquariumCreature(
      id: 'whale_shark',
      name: 'Whale Shark',
      scientificName: 'Rhincodon typus',
      requiredPoints: 200,
      type: 'whale_shark',
      funFact:
          'The largest living fish on Earth is a gentle filter feeder whose white spot pattern is unique like a fingerprint.',
      conservationNote:
          'Protected internationally and in Malaysia; responsible ecotourism requires keeping a respectful distance.',
      primaryColor: Color(0xFF1E3A8A),
      accentColor: Color(0xFFBAE6FD),
      depthRatio: 0.36,
      speed: 0.38,
      size: 132,
    ),
    AquariumCreature(
      id: 'manta_ray',
      name: 'Giant Manta Ray',
      scientificName: 'Mobula birostris',
      requiredPoints: 250,
      type: 'manta',
      funFact:
          'Giant manta rays can span up to 7 metres across and possess the largest brain-to-body ratio of any fish.',
      conservationNote:
          'Classified as Endangered by IUCN due to slow reproduction and gill-plate fishing pressures.',
      primaryColor: Color(0xFF0F172A),
      accentColor: Color(0xFFE2E8F0),
      depthRatio: 0.68,
      speed: 0.45,
      size: 108,
    ),
    AquariumCreature(
      id: 'golden_guardian',
      name: 'Golden Ocean Guardian Badge',
      scientificName: 'SDG 14 Honorary Emblem',
      requiredPoints: 300,
      type: 'badge',
      funFact:
          'Awarded only to dedicated learners who reach 300 verified points across lessons, quizzes, and conservation.',
      conservationNote: 'Thank you for championing SDG 14 – Life Below Water!',
      primaryColor: Color(0xFFFBBF24),
      accentColor: Color(0xFFFEF3C7),
      depthRatio: 0.16,
      speed: 0.3,
      size: 56,
    ),
  ];

  static AquariumCreature? nextLocked(int points) {
    for (final c in catalog) {
      if (points < c.requiredPoints) return c;
    }
    return null;
  }

  static List<AquariumCreature> unlockedFor(int points) {
    return catalog.where((c) => points >= c.requiredPoints).toList();
  }
}
