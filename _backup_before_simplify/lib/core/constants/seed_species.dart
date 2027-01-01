import '../../models/species_model.dart';

/// 20 scientifically accurate marine species with IUCN Red List statuses.
/// Special emphasis is placed on Malaysian marine biodiversity.
final List<SpeciesModel> seedSpecies = [
  const SpeciesModel(
    id: 'species_green_turtle',
    name: 'Green Sea Turtle',
    scientificName: 'Chelonia mydas',
    category: 'Turtle',
    status: 'Endangered',
    habitat: 'Tropical coastal seagrass meadows and coral reefs',
    diet: 'Primarily seagrass and marine algae as adults',
    lifespan: '60–70 years or more in the wild',
    distribution:
        'Tropical and subtropical oceans; nests in Redang, Tioman, and Sabah Turtle Islands',
    foundInMalaysia: true,
    imageUrl:
        'https://images.unsplash.com/photo-1591025207163-942350e47dd2?w=900',
    description:
        'Named for the greenish colour of the fat beneath its shell, the green sea turtle is a flagship grazer that keeps seagrass beds healthy and productive.',
    threats:
        'Bycatch in fishing nets, illegal egg harvesting, coastal development, plastic ingestion, and climate change affecting nest temperatures.',
    conservationMethods:
        'Protected nesting sanctuaries in Terengganu and Sabah, turtle excluder devices, and bans on turtle egg sales.',
    fact:
        'Adult green sea turtles are the only primarily herbivorous sea turtles.',
    sourceReference: 'IUCN Red List (EN); WWF-Malaysia; NOAA',
  ),
  const SpeciesModel(
    id: 'species1',
    name: 'Hawksbill Turtle',
    scientificName: 'Eretmochelys imbricata',
    category: 'Turtle',
    status: 'Critically Endangered',
    habitat: 'Tropical coral reefs and rocky lagoons',
    diet: 'Sea sponges and marine invertebrates',
    lifespan: '30–50 years (estimated)',
    distribution:
        'Indo-Pacific, Atlantic & Indian oceans; nests in Melaka, Terengganu, and Sabah',
    foundInMalaysia: true,
    imageUrl:
        'https://images.unsplash.com/photo-1437622368342-7a3d73a34c8f?w=900',
    description:
        'Recognised by its narrow pointed beak and overlapping amber shell plates, the hawksbill turtle plays a vital role in keeping coral reefs clear of fast-growing sponges.',
    threats:
        'Illegal wildlife trade (tortoiseshell), plastic pollution, fishing gear entanglement, and coral reef degradation.',
    conservationMethods:
        'International CITES Appendix I trade ban, protected nesting beaches, and anti-poaching patrols.',
    fact:
        'Its narrow beak reaches deep inside coral crevices to graze sea sponges.',
    sourceReference: 'IUCN Red List (CR); NOAA Fisheries',
  ),
  const SpeciesModel(
    id: 'species_leatherback',
    name: 'Leatherback Turtle',
    scientificName: 'Dermochelys coriacea',
    category: 'Turtle',
    status: 'Vulnerable',
    habitat: 'Open oceanic waters and deep pelagic zones',
    diet: 'Almost exclusively jellyfish and soft-bodied tunicates',
    lifespan: '45–50 years (estimated; exact lifespan uncertain)',
    distribution:
        'Global oceans from tropical to sub-polar seas; historically nested in Rantau Abang, Terengganu',
    foundInMalaysia: true,
    imageUrl:
        'https://images.unsplash.com/photo-1518467166778-b88f373ffec7?w=900',
    description:
        'The largest living turtle species possesses a flexible, leathery shell with longitudinal ridges instead of hard bony scutes, allowing remarkably deep dives.',
    threats:
        'Plastic bags mistaken for jellyfish, longline bycatch, egg harvesting, and beach habitat loss.',
    conservationMethods:
        'Reducing single-use plastic bags, circle hooks in pelagic fisheries, and international nesting beach agreements.',
    fact:
        'Leatherbacks can dive deeper than 1,000 metres in search of jellyfish.',
    sourceReference:
        'IUCN Red List (VU); NOAA; Department of Fisheries Malaysia',
  ),
  const SpeciesModel(
    id: 'species4',
    name: 'Clownfish',
    scientificName: 'Amphiprion ocellaris',
    category: 'Fish',
    status: 'Least Concern',
    habitat: 'Shallow coral reefs living among host sea anemones',
    diet: 'Planktonic crustaceans, algae, and small invertebrates',
    lifespan: '6–10 years in the wild',
    distribution:
        'Eastern Indian Ocean and Western Pacific, widely seen across Malaysian coral reefs',
    foundInMalaysia: true,
    imageUrl: 'https://images.unsplash.com/photo-1546026423-cc4642628d2b?w=900',
    description:
        'Iconic orange-and-white reef fish living in a mutualistic partnership with stinging sea anemones, defending them from predators in exchange for shelter.',
    threats:
        'Coral bleaching, reef habitat destruction, and unsustainable wild aquarium collection.',
    conservationMethods:
        'Marine protected areas and captive-bred aquarium fish programmes.',
    fact:
        'A protective mucus layer prevents host sea anemones from stinging clownfish.',
    sourceReference: 'IUCN Red List (LC); FishBase',
  ),
  const SpeciesModel(
    id: 'species3',
    name: 'Whale Shark',
    scientificName: 'Rhincodon typus',
    category: 'Shark & Ray',
    status: 'Endangered',
    habitat: 'Warm tropical open oceans and coastal upwelling zones',
    diet: 'Plankton, fish eggs, krill, and small schooling fish',
    lifespan: '70–100 years (estimated)',
    distribution:
        'Circumglobal tropical seas; sighted off Sabah, Layang-Layang, and Terengganu',
    foundInMalaysia: true,
    imageUrl: 'https://images.unsplash.com/photo-1560275619-4662e36fa65c?w=900',
    description:
        'The largest living fish on Earth is a calm, slow-moving filter feeder decorated with pale spots and stripes unique to every individual.',
    threats:
        'Targeted fishing, bycatch, vessel collisions, and marine plastic ingestion.',
    conservationMethods:
        'Legal protection in Malaysia under the Fisheries Act 1985 and strict ecotourism viewing guidelines.',
    fact:
        'Scientists identify individual whale sharks using the spot pattern behind their gills like a fingerprint.',
    sourceReference:
        'IUCN Red List (EN); NOAA; Department of Fisheries Malaysia',
  ),
  const SpeciesModel(
    id: 'species2',
    name: 'Bottlenose Dolphin',
    scientificName: 'Tursiops truncatus',
    category: 'Mammal',
    status: 'Least Concern',
    habitat: 'Coastal waters, bays, estuaries, and offshore seas',
    diet: 'Fish, squid, and small crustaceans',
    lifespan: '40–50 years (wild females sometimes longer)',
    distribution:
        'Temperate and tropical oceans worldwide including Malaysian waters',
    foundInMalaysia: true,
    imageUrl:
        'https://images.unsplash.com/photo-1570481662006-a3a1374699e8?w=900',
    description:
        'Highly social and intelligent marine mammals known for playful pods, cooperative hunting, and signature whistles.',
    threats:
        'Fishing net entanglement, underwater boat noise, chemical pollution, and habitat loss.',
    conservationMethods:
        'Pingers on fishing nets, vessel speed limits in coastal habitats, and water quality controls.',
    fact: 'Each dolphin develops a unique signature whistle used like a name.',
    sourceReference: 'IUCN Red List (LC); NOAA Fisheries',
  ),
  const SpeciesModel(
    id: 'species5',
    name: 'Blue Whale',
    scientificName: 'Balaenoptera musculus',
    category: 'Mammal',
    status: 'Endangered',
    habitat: 'Deep open oceans and cold productive feeding waters',
    diet: 'Almost exclusively krill',
    lifespan: '80–90 years (estimated)',
    distribution:
        'All major oceans from polar feeding zones to tropical breeding regions',
    foundInMalaysia: false,
    imageUrl:
        'https://images.unsplash.com/photo-1518399681705-1c1a55e5e883?w=900',
    description:
        'The largest animal known to have lived on Earth, reaching up to 30 metres long and emitting powerful low-frequency calls that travel hundreds of kilometres.',
    threats:
        'Ship strikes, ocean noise masking communication, fishing gear entanglement, and climate impacts on krill.',
    conservationMethods:
        'International whaling moratorium, rerouted shipping lanes, and marine noise monitoring.',
    fact: 'A blue whale’s tongue alone can weigh as much as an elephant.',
    sourceReference: 'IUCN Red List (EN); NOAA Fisheries',
  ),
  const SpeciesModel(
    id: 'species_manta_ray',
    name: 'Giant Manta Ray',
    scientificName: 'Mobula birostris',
    category: 'Shark & Ray',
    status: 'Endangered',
    habitat: 'Productive tropical offshore waters, seamounts, and reefs',
    diet: 'Zooplankton filtered through specialized gill plates',
    lifespan: '40+ years (estimated)',
    distribution:
        'Tropical and subtropical oceans worldwide; observed in Sabah & Layang-Layang',
    foundInMalaysia: true,
    imageUrl: 'https://images.unsplash.com/photo-1544551763-46a013bb70d5?w=900',
    description:
        'Graceful ocean gliders with wingspans up to 7 metres, renowned for intelligence and acrobatic leaps above the ocean surface.',
    threats:
        'Fishing for gill plates, slow reproduction rate, entanglement, and microplastic ingestion.',
    conservationMethods:
        'CITES Appendix II listing, national ray protection laws, and manta sanctuary tourism.',
    fact:
        'Manta rays possess the largest brain-to-body ratio of all known fish.',
    sourceReference: 'IUCN Red List (EN); Manta Trust',
  ),
  const SpeciesModel(
    id: 'species_seahorse',
    name: 'Spotted Seahorse',
    scientificName: 'Hippocampus kuda',
    category: 'Fish',
    status: 'Vulnerable',
    habitat: 'Seagrass meadows, mangrove roots, and sheltered estuaries',
    diet: 'Tiny shrimp and planktonic crustaceans',
    lifespan: '1–5 years (varies by species and habitat)',
    distribution:
        'Indo-Pacific region including Johor, Pulau Pinang, and Sabah seagrass beds',
    foundInMalaysia: true,
    imageUrl:
        'https://images.unsplash.com/photo-1583212292454-1fe6229603b7?w=900',
    description:
        'Unusual upright-swimming fish with prehensile tails that grip seagrass blades. Males carry fertilized eggs in a specialized brood pouch until birth.',
    threats:
        'Seagrass and mangrove loss, bottom trawling bycatch, and unsustainable trade.',
    conservationMethods:
        'Seagrass habitat conservation, CITES trade regulation, and community monitoring like Save Our Seahorses Malaysia.',
    fact:
        'Male seahorses undergo pregnancy and give birth to dozens of tiny fry.',
    sourceReference: 'IUCN Red List (VU); Save Our Seahorses Malaysia',
  ),
  const SpeciesModel(
    id: 'species_octopus',
    name: 'Common Reef Octopus',
    scientificName: 'Octopus cyanea',
    category: 'Invertebrate',
    status: 'Least Concern',
    habitat: 'Coral reefs, rocky crevices, and rubble flats',
    diet: 'Crabs, bivalves, shrimp, and small reef fish',
    lifespan: '1–2 years',
    distribution: 'Tropical Indo-Pacific coral reefs including Malaysia',
    foundInMalaysia: true,
    imageUrl: 'https://images.unsplash.com/photo-1545671913-b89ac1b4ac10?w=900',
    description:
        'Remarkably clever cephalopods capable of instantly transforming skin colour, pattern, and texture to vanish against reef surfaces.',
    threats:
        'Overharvesting in some local reefs, coral habitat degradation, and water pollution.',
    conservationMethods:
        'Seasonal reef closures and sustainable small-scale fisheries management.',
    fact: 'Octopuses have three hearts and blue copper-based blood.',
    sourceReference: 'IUCN Red List (LC); NOAA',
  ),
  const SpeciesModel(
    id: 'species_jellyfish',
    name: 'Moon Jellyfish',
    scientificName: 'Aurelia aurita',
    category: 'Invertebrate',
    status: 'Least Concern',
    habitat: 'Coastal and pelagic waters worldwide',
    diet: 'Plankton, tiny molluscs, and fish larvae',
    lifespan: 'Approximately 1 year in adult medusa stage',
    distribution: 'Warm and temperate coastal seas including Southeast Asia',
    foundInMalaysia: true,
    imageUrl:
        'https://images.unsplash.com/photo-1508185140592-283327020902?w=900',
    description:
        'Translucent pulsing invertebrates identifiable by four horseshoe-shaped gonads visible through the top of their saucer-like bell.',
    threats:
        'Not currently threatened; booming populations can signal overfishing or warming coastal waters.',
    conservationMethods:
        'Maintaining balanced fish predators such as sea turtles and sunfish.',
    fact:
        'Moon jellyfish are composed of roughly 95% water and have no brain or heart.',
    sourceReference: 'NOAA Ocean Explorer',
  ),
  const SpeciesModel(
    id: 'species_dugong',
    name: 'Dugong',
    scientificName: 'Dugong dugon',
    category: 'Mammal',
    status: 'Vulnerable',
    habitat: 'Warm shallow coastal seagrass meadows',
    diet: 'Strictly seagrass',
    lifespan: 'Up to 70 years',
    distribution:
        'Indo-West Pacific coastal waters including Johor islands and Sabah',
    foundInMalaysia: true,
    imageUrl:
        'https://images.unsplash.com/photo-1507525428034-b723cf961d3e?w=900',
    description:
        'Gentle herbivorous marine mammal often nicknamed the "sea cow", with a whale-like fluke tail and bristled snout adapted for uprooting seagrass.',
    threats:
        'Loss of seagrass beds from coastal reclamation, boat strikes, and gillnet entanglement.',
    conservationMethods:
        'Seagrass sanctuary mapping (e.g., Sibu-Tinggi islands in Johor) and speed restrictions.',
    fact: 'Dugongs can consume up to 30–40 kg of seagrass in a single day.',
    sourceReference: 'IUCN Red List (VU); Department of Fisheries Malaysia',
  ),
  const SpeciesModel(
    id: 'species_blacktip_shark',
    name: 'Blacktip Reef Shark',
    scientificName: 'Carcharhinus melanopterus',
    category: 'Shark & Ray',
    status: 'Vulnerable',
    habitat: 'Shallow coral reef flats and sandy lagoons',
    diet: 'Small reef fish, squid, octopus, and crustaceans',
    lifespan: '13–15 years (estimated up to 25)',
    distribution:
        'Tropical Indo-Pacific reefs; commonly spotted around Sipadan, Perhentian, and Redang',
    foundInMalaysia: true,
    imageUrl: 'https://images.unsplash.com/photo-1560275619-4662e36fa65c?w=900',
    description:
        'Sleek, shy reef sharks easily recognised by the crisp black tips edged in white on their dorsal and tail fins.',
    threats:
        'Targeted shark fishing, habitat destruction, and low reproductive rates.',
    conservationMethods:
        'No-take marine parks and shark conservation awareness campaigns.',
    fact:
        'Healthy reef shark populations help keep coral reef food webs balanced.',
    sourceReference: 'IUCN Red List (VU); Reef Check Malaysia',
  ),
  const SpeciesModel(
    id: 'species_napoleon_wrasse',
    name: 'Napoleon (Humphead) Wrasse',
    scientificName: 'Cheilinus undulatus',
    category: 'Fish',
    status: 'Endangered',
    habitat: 'Outer coral reef slopes, channels, and drop-offs',
    diet:
        'Hard-shelled molluscs, crabs, sea urchins, and crown-of-thorns starfish',
    lifespan: 'Up to 30+ years',
    distribution:
        'Indo-Pacific coral reefs including Sabah and East Coast Malaysia',
    foundInMalaysia: true,
    imageUrl: 'https://images.unsplash.com/photo-1546026423-cc4642628d2b?w=900',
    description:
        'One of the largest reef fish, recognisable by thick fleshy lips and a prominent forehead hump that grows with age.',
    threats:
        'High demand in the live reef food fish trade and slow sexual maturity.',
    conservationMethods:
        'CITES Appendix II trade limits and export bans in protected areas.',
    fact:
        'It is one of the very few predators that eats destructive crown-of-thorns starfish.',
    sourceReference: 'IUCN Red List (EN); WWF-Malaysia',
  ),
  const SpeciesModel(
    id: 'species_giant_clam',
    name: 'Giant Clam',
    scientificName: 'Tridacna gigas',
    category: 'Invertebrate',
    status: 'Critically Endangered',
    habitat: 'Shallow sunlit coral reefs and lagoons',
    diet: 'Filter-feeds plankton and receives nutrients from symbiotic algae',
    lifespan: 'Up to 100 years or more',
    distribution:
        'South Pacific and Southeast Asia including Sabah marine parks',
    foundInMalaysia: true,
    imageUrl: 'https://images.unsplash.com/photo-1559827260-dc66d52bef19?w=900',
    description:
        'The largest living bivalve mollusc, growing over a metre long with iridescent mantles coloured by symbiotic algae.',
    threats:
        'Overharvesting for meat and ornamental shells, warming oceans, and sedimentation.',
    conservationMethods:
        'Hatchery propagation centres such as Pulau Gaya’s Marine Ecology Research Centre in Sabah.',
    fact:
        'Giant clams act as natural bio-filters that improve coastal water clarity.',
    sourceReference: 'IUCN Red List (CR, 2024 reassessment); MERC Sabah',
  ),
  const SpeciesModel(
    id: 'species_sea_star',
    name: 'Blue Sea Star',
    scientificName: 'Linckia laevigata',
    category: 'Invertebrate',
    status: 'Least Concern',
    habitat: 'Shallow coral reef slopes and seagrass edges',
    diet: 'Microbial films, algae, and organic detritus',
    lifespan: 'Estimated 10–15 years (varies by habitat)',
    distribution: 'Tropical Indo-Pacific reefs including Malaysia',
    foundInMalaysia: true,
    imageUrl:
        'https://images.unsplash.com/photo-1518837695005-2083093ee35b?w=900',
    description:
        'Bright cobalt-blue starfish with five rounded arms that crawl slowly over sunlit reefs feeding on microscopic reef films.',
    threats:
        'Collected for dried marine souvenirs and sensitive to handling stress out of water.',
    conservationMethods:
        'Educating tourists never to lift sea stars out of the water or purchase dried specimens.',
    fact:
        'Sea stars can regenerate a lost arm if the central disc remains intact.',
    sourceReference: 'NOAA; Reef Check Malaysia',
  ),
  const SpeciesModel(
    id: 'species_lionfish',
    name: 'Red Lionfish',
    scientificName: 'Pterois volitans',
    category: 'Fish',
    status: 'Least Concern',
    habitat: 'Coral reef crevices, ledges, and rocky overhangs',
    diet: 'Small reef fish and shrimp',
    lifespan: '10–15 years',
    distribution:
        'Native to Indo-Pacific (including Malaysia); invasive in Atlantic/Caribbean',
    foundInMalaysia: true,
    imageUrl: 'https://images.unsplash.com/photo-1546026423-cc4642628d2b?w=900',
    description:
        'Striking striped fish armed with venomous dorsal fin spines used strictly for defence against predators.',
    threats:
        'Native Indo-Pacific populations are stable; however, outside its native range it disrupts local reef fish.',
    conservationMethods:
        'Responsible diving practices and preventing accidental aquarium releases worldwide.',
    fact:
        'Lionfish fan out their pectoral fins to corner prey before swallowing it whole.',
    sourceReference: 'IUCN Red List (LC); NOAA',
  ),
  const SpeciesModel(
    id: 'species_parrotfish',
    name: 'Blue-barred Parrotfish',
    scientificName: 'Scarus ghobban',
    category: 'Fish',
    status: 'Least Concern',
    habitat: 'Shallow coral reefs, lagoons, and reef slopes',
    diet: 'Algae scraped off coral rock and dead reef surfaces',
    lifespan: 'Up to 10–15 years (varies by species)',
    distribution: 'Indo-Pacific tropical reefs including Malaysia',
    foundInMalaysia: true,
    imageUrl:
        'https://images.unsplash.com/photo-1583212292454-1fe6229603b7?w=900',
    description:
        'Colourful reef grazers with fused beak-like teeth that scrape algae away so baby corals can settle and grow.',
    threats: 'Overfishing via spearfishing and reef habitat degradation.',
    conservationMethods:
        'Promoting sustainable reef fisheries that protect herbivorous grazers.',
    fact:
        'Parrotfish excrete fine white coral sand that helps build tropical island beaches.',
    sourceReference: 'IUCN Red List (LC); NOAA Coral Reef Program',
  ),
  const SpeciesModel(
    id: 'species6',
    name: 'Elkhorn Coral',
    scientificName: 'Acropora palmata',
    category: 'Coral',
    status: 'Critically Endangered',
    habitat: 'Shallow high-energy tropical coral reefs',
    diet: 'Symbiotic algae nutrients and planktonic organisms',
    lifespan: 'Colonies can live for hundreds of years',
    distribution: 'Caribbean Sea and western Atlantic shallow reefs',
    foundInMalaysia: false,
    imageUrl:
        'https://images.unsplash.com/photo-1583212292454-1fe6229603b7?w=900',
    description:
        'Large branching reef-building coral resembling elk antlers that forms critical coastal wave barriers and fish shelters.',
    threats:
        'Coral bleaching, white-band disease, intense storms, and ocean acidification.',
    conservationMethods:
        'Coral nursery outplanting, water-quality improvements, and climate mitigation.',
    fact:
        'Corals are living animals, even though their colonies resemble underwater trees.',
    sourceReference: 'IUCN Red List (CR); NOAA Fisheries',
  ),
  const SpeciesModel(
    id: 'species_sea_urchin',
    name: 'Long-spined Sea Urchin',
    scientificName: 'Diadema setosum',
    category: 'Invertebrate',
    status: 'Least Concern',
    habitat: 'Coral reef flats, rubble zones, and seagrass edges',
    diet: 'Benthic algae and organic detritus',
    lifespan: '4–8 years (estimated)',
    distribution: 'Indo-Pacific coral reefs including Malaysia',
    foundInMalaysia: true,
    imageUrl: 'https://images.unsplash.com/photo-1559827260-dc66d52bef19?w=900',
    description:
        'Spiny nocturnal grazer easily identified by five bright white spots and a vivid orange ring around its central anus.',
    threats:
        'Pollution, coastal sedimentation, and occasional mass-mortality disease events.',
    conservationMethods:
        'Protecting reef herbivores and maintaining clean coastal water quality.',
    fact:
        'Grazing urchins prevent fast-growing seaweed from overrunning coral reefs.',
    sourceReference: 'Reef Check Malaysia; IUCN/WoRMS',
  ),
];
