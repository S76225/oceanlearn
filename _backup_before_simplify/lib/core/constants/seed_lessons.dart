import '../../models/lesson_model.dart';

/// 16 curated educational lessons covering all 8 OceanLearn categories.
/// Preserves and expands the original 5 lessons from content.dart.
/// Safe to import into Cloud Firestore using document IDs (idempotent).
final List<LessonModel> seedLessons = [
  // ── 1. Marine Ecosystems (2) ─────────────────────────────────────────────
  const LessonModel(
    id: 'lesson1',
    title: 'Introduction to Marine Ecosystems',
    category: 'Marine Ecosystems',
    duration: '5 min',
    difficulty: 'Beginner',
    points: 10,
    imageUrl: 'https://images.unsplash.com/photo-1546026423-cc4642628d2b?w=900',
    description:
        'Discover the interconnected zones and organisms living beneath the ocean surface.',
    relatedQuizCategory: 'Marine Ecosystems',
    sourceReference: 'NOAA Ocean Education; UNEP',
    sections: [
      LessonSection(
        heading: 'What Is a Marine Ecosystem?',
        body:
            'A marine ecosystem consists of living organisms—such as fish, plankton, corals, and marine mammals—interacting with their surrounding saltwater environment. Major marine ecosystems include coral reefs, mangrove forests, seagrass meadows, estuaries, and the deep sea.',
      ),
      LessonSection(
        heading: 'Why Marine Ecosystems Matter',
        body:
            'Marine ecosystems produce more than half of Earth’s oxygen through microscopic phytoplankton, regulate global climate by absorbing heat and carbon dioxide, shelter extraordinary biodiversity, provide food security for billions of people, and buffer coastal communities against storms.',
      ),
      LessonSection(
        heading: 'Major Threats & How You Can Help',
        body:
            'Pollution, warming seas, overfishing, and coastal habitat loss weaken ecosystem balance. Everyday actions such as reducing single-use plastics, supporting marine protected areas, and choosing sustainable seafood directly protect these vital habitats.',
      ),
    ],
    interestingFacts: [
      'Oceans cover about 71% of Earth’s surface and contain 97% of the planet’s water.',
      'Phytoplankton perform roughly half of all photosynthesis on Earth.',
    ],
    keyTakeaway:
        'Healthy marine ecosystems sustain Earth’s climate, biodiversity, and human coastal livelihoods.',
  ),
  const LessonModel(
    id: 'lesson_mangroves',
    title: 'Mangroves and Seagrass Meadows',
    category: 'Marine Ecosystems',
    duration: '6 min',
    difficulty: 'Intermediate',
    points: 10,
    imageUrl:
        'https://images.unsplash.com/photo-1507525428034-b723cf961d3e?w=900',
    description:
        'Explore the vital coastal nurseries that store blue carbon and protect shorelines.',
    relatedQuizCategory: 'Marine Ecosystems',
    sourceReference: 'IUCN; Jabatan Perhutanan Semenanjung Malaysia',
    sections: [
      LessonSection(
        heading: 'Coastal Nurseries',
        body:
            'Mangrove roots and dense seagrass blades trap sediment and slow wave energy, forming safe nurseries for juvenile reef fish, prawns, crabs, and sea turtles. In Malaysia, vast mangrove belts along Matang in Perak and Sabah’s coastlines support thriving local fisheries.',
      ),
      LessonSection(
        heading: 'Blue Carbon Powerhouses',
        body:
            'Although they occupy a small fraction of the coast, mangroves and seagrasses sequester organic carbon in waterlogged sediments at rates far higher per hectare than most terrestrial forests.',
      ),
      LessonSection(
        heading: 'Protecting Coastal Buffers',
        body:
            'Unsustainable land clearing and coastal pollution fragment these habitats. Community replanting programmes and legal mangrove reserves help coastal towns withstand erosion and extreme tides.',
      ),
    ],
    interestingFacts: [
      'Matang Mangrove Forest Reserve in Perak has been sustainably managed since 1902.',
      'Dugongs rely almost exclusively on healthy seagrass meadows for food.',
    ],
    keyTakeaway:
        'Mangroves and seagrasses act as natural flood defences, fish nurseries, and carbon sinks.',
  ),

  // ── 2. Coral Reefs (2) ──────────────────────────────────────────────────
  const LessonModel(
    id: 'lesson2',
    title: 'Coral Reefs: Cities of the Sea',
    category: 'Coral Reefs',
    duration: '6 min',
    difficulty: 'Beginner',
    points: 10,
    imageUrl:
        'https://images.unsplash.com/photo-1583212292454-1fe6229603b7?w=900',
    description:
        'Explore the colourful limestone cities built by tiny living coral polyps.',
    relatedQuizCategory: 'Coral Reefs',
    sourceReference:
        'NOAA Coral Reef Conservation Program; Reef Check Malaysia',
    sections: [
      LessonSection(
        heading: 'Tiny Architects',
        body:
            'Coral reefs are built over centuries by tiny animals called coral polyps. Hard corals secrete calcium carbonate skeletons that form intricate three-dimensional shelters supporting roughly 25% of all marine species.',
      ),
      LessonSection(
        heading: 'Symbiosis With Zooxanthellae',
        body:
            'Most reef-building corals host microscopic algae called zooxanthellae inside their tissues. The algae convert sunlight into energy that feeds the coral, while also giving reefs their vibrant colours.',
      ),
      LessonSection(
        heading: 'Reef-Safe Behaviour',
        body:
            'Never stand on, kick, or touch corals while swimming or snorkelling. Maintain neutral buoyancy, avoid littering, and pick reef-safe mineral sunscreens whenever entering coastal waters.',
      ),
    ],
    interestingFacts: [
      'Coral polyps are animals closely related to jellyfish and sea anemones.',
      'Healthy coral reefs reduce wave energy reaching shorelines by up to 97%.',
    ],
    keyTakeaway:
        'Coral reefs are living animal ecosystems that shelter a quarter of marine life.',
  ),
  const LessonModel(
    id: 'lesson_bleaching',
    title: 'Understanding Coral Bleaching',
    category: 'Coral Reefs',
    duration: '6 min',
    difficulty: 'Intermediate',
    points: 10,
    imageUrl: 'https://images.unsplash.com/photo-1559827260-dc66d52bef19?w=900',
    description:
        'Learn why heat stress turns vibrant corals white and how reefs can recover.',
    relatedQuizCategory: 'Coral Reefs',
    sourceReference: 'NOAA Coral Reef Watch; Reef Check Malaysia',
    sections: [
      LessonSection(
        heading: 'Why Corals Turn White',
        body:
            'When ocean water stays abnormally warm for weeks, corals become stressed and expel their symbiotic algae. Without those algae, the transparent coral tissue reveals the stark white skeleton underneath—a process known as coral bleaching.',
      ),
      LessonSection(
        heading: 'Can Bleached Corals Survive?',
        body:
            'Bleached corals are not immediately dead, but they lose their primary food source and become vulnerable to disease and starvation. If temperatures drop quickly and water remains clean, corals can regain algae and slowly recover.',
      ),
      LessonSection(
        heading: 'Monitoring & Restoration',
        body:
            'Organisations such as Reef Check Malaysia monitor reef health across Redang, Tioman, Perhentian, and Sabah, while coral nurseries cultivate heat-resilient fragments to rehabilitate damaged zones.',
      ),
    ],
    interestingFacts: [
      'Even a 1–2°C rise above normal summer temperatures can trigger bleaching.',
      'Herbivorous fish like parrotfish graze algae so young corals can settle and grow.',
    ],
    keyTakeaway:
        'Lowering heat stress and local pollution gives stressed coral reefs a fighting chance to recover.',
  ),

  // ── 3. Ocean Pollution (2) ──────────────────────────────────────────────
  const LessonModel(
    id: 'lesson3',
    title: 'Ocean Pollution & Marine Plastics',
    category: 'Ocean Pollution',
    duration: '7 min',
    difficulty: 'Beginner',
    points: 10,
    imageUrl:
        'https://images.unsplash.com/photo-1518837695005-2083093ee35b?w=900',
    description:
        'Learn how plastic debris, chemicals, and runoff harm marine animals and food chains.',
    relatedQuizCategory: 'Ocean Pollution',
    sourceReference: 'UNEP Marine Litter Report; NOAA Marine Debris Program',
    sections: [
      LessonSection(
        heading: 'Types of Ocean Pollution',
        body:
            'Harmful substances enter the sea through single-use plastics, abandoned fishing gear ("ghost nets"), oil spills, industrial chemicals, agricultural fertilizer runoff, and untreated sewage.',
      ),
      LessonSection(
        heading: 'Impacts on Marine Wildlife',
        body:
            'Sea turtles often mistake floating plastic bags for jellyfish, seabirds ingest bright bottle caps, and dolphins or seals become entangled in discarded fishing lines. Over time, plastics break into tiny microplastics ingested across the food web.',
      ),
      LessonSection(
        heading: 'Prevention Starts on Land',
        body:
            'Because rivers carry inland litter to the sea, choosing reusable bottles, skipping disposable cutlery, sorting recyclables, and joining beach cleanups directly prevent ocean debris.',
      ),
    ],
    interestingFacts: [
      'Floating plastic bags closely resemble jellyfish underwater to foraging sea turtles.',
      'Abandoned fishing nets can continue trapping marine life for decades.',
    ],
    keyTakeaway:
        'Preventing single-use plastic waste on land is the fastest way to keep oceans clean.',
  ),
  const LessonModel(
    id: 'lesson_microplastics',
    title: 'Microplastics & Chemical Runoff',
    category: 'Ocean Pollution',
    duration: '7 min',
    difficulty: 'Advanced',
    points: 10,
    imageUrl:
        'https://images.unsplash.com/photo-1530053969600-caed2596d242?w=900',
    description:
        'Examine invisible pollutants entering seafood webs and triggering algal blooms.',
    relatedQuizCategory: 'Ocean Pollution',
    sourceReference: 'NOAA; IOC-UNESCO',
    sections: [
      LessonSection(
        heading: 'Hidden Microplastics',
        body:
            'Microplastics are plastic particles smaller than 5 millimetres. They come from larger plastics breaking down in sunlight and waves, synthetic clothing fibres released in laundry, and industrial microbeads.',
      ),
      LessonSection(
        heading: 'Nutrient Runoff & Dead Zones',
        body:
            'Excess nitrogen and phosphorus fertilizers wash from farms into coastal waters, fuelling massive algal blooms. When those algae die and decompose, bacteria consume dissolved oxygen and create low-oxygen "dead zones".',
      ),
      LessonSection(
        heading: 'Smarter Everyday Choices',
        body:
            'Washing synthetic garments less harshly, choosing natural fibres when practical, avoiding harsh household chemicals down drains, and supporting proper waste infrastructure lower invisible ocean pollution.',
      ),
    ],
    interestingFacts: [
      'Microplastics have been documented from surface currents to the deepest ocean trenches.',
      'Healthy wetland buffers filter excess nutrients before rivers reach the sea.',
    ],
    keyTakeaway:
        'What goes down our drains and rivers eventually shapes coastal water quality.',
  ),

  // ── 4. Marine Conservation (2) ──────────────────────────────────────────
  const LessonModel(
    id: 'lesson4',
    title: 'Marine Conservation & SDG 14',
    category: 'Marine Conservation',
    duration: '6 min',
    difficulty: 'Beginner',
    points: 10,
    imageUrl: 'https://images.unsplash.com/photo-1544551763-46a013bb70d5?w=900',
    description:
        'Discover how global goals and marine protected areas safeguard our blue planet.',
    relatedQuizCategory: 'Marine Conservation',
    sourceReference: 'United Nations SDG 14; IUCN',
    sections: [
      LessonSection(
        heading: 'What Is SDG 14?',
        body:
            'United Nations Sustainable Development Goal 14—Life Below Water—calls on nations, communities, and individuals to conserve and sustainably use the oceans, seas, and marine resources.',
      ),
      LessonSection(
        heading: 'Core Conservation Tools',
        body:
            'Scientists and governments protect biodiversity through Marine Protected Areas (MPAs), fishing quotas, endangered-species legislation, habitat restoration, pollution reduction, and public education.',
      ),
      LessonSection(
        heading: 'Youth & Community Action',
        body:
            'Students can participate in citizen science surveys, coastal cleanups, school awareness campaigns, and sustainable consumption habits that ripple into wider community change.',
      ),
    ],
    interestingFacts: [
      'The global Kunming-Montreal target aims to protect 30% of ocean areas by 2030.',
      'Well-enforced MPAs allow fish biomass inside reserves to rebound substantially.',
    ],
    keyTakeaway:
        'SDG 14 turns scientific knowledge into collective policies and everyday stewardship.',
  ),
  const LessonModel(
    id: 'lesson_mpas',
    title: 'Marine Parks & Protected Areas',
    category: 'Marine Conservation',
    duration: '6 min',
    difficulty: 'Intermediate',
    points: 10,
    imageUrl:
        'https://images.unsplash.com/photo-1484291470158-b8f8d608850d?w=900',
    description:
        'See how no-take zones restore fish populations and support responsible ecotourism.',
    relatedQuizCategory: 'Marine Conservation',
    sourceReference: 'Department of Fisheries Malaysia; Sabah Parks',
    sections: [
      LessonSection(
        heading: 'How Marine Parks Work',
        body:
            'Marine parks limit destructive activities such as trawling, anchor damage, and coral collection. When fish grow larger and older inside protected zones, their larvae spill over to replenish neighbouring fisheries.',
      ),
      LessonSection(
        heading: 'Malaysian Marine Parks',
        body:
            'Malaysia safeguards dozens of islands including Pulau Redang, Pulau Tioman, Pulau Perhentian, Pulau Payar, Sipadan Island Park, and Tun Mustapha Park—protecting critical turtle nesting beaches and coral triangles.',
      ),
      LessonSection(
        heading: 'Responsible Visiting',
        body:
            'Follow park guidelines, pack out every scrap of waste, respect wildlife viewing distances, and never purchase souvenirs made from shells, coral, or tortoiseshell.',
      ),
    ],
    interestingFacts: [
      'Tun Mustapha Park in Sabah spans nearly 900,000 hectares of diverse marine habitats.',
      'Responsible dive operators use mooring buoys instead of dropping anchors on coral.',
    ],
    keyTakeaway:
        'Marine parks benefit both ocean wildlife and sustainable local tourism.',
  ),

  // ── 5. Climate Change (2) ───────────────────────────────────────────────
  const LessonModel(
    id: 'lesson5',
    title: 'Climate Change & Warming Oceans',
    category: 'Climate Change',
    duration: '5 min',
    difficulty: 'Beginner',
    points: 10,
    imageUrl: 'https://images.unsplash.com/photo-1559827260-dc66d52bef19?w=900',
    description:
        'Understand how rising global temperatures transform marine life and sea levels.',
    relatedQuizCategory: 'Marine Ecosystems',
    sourceReference: 'IPCC Ocean Report; NOAA',
    sections: [
      LessonSection(
        heading: 'The Ocean as a Heat Sink',
        body:
            'The ocean has absorbed over 90% of the excess heat trapped by greenhouse gases. While this slows atmospheric warming, it drives coral bleaching, marine heatwaves, and shifting fish migration routes.',
      ),
      LessonSection(
        heading: 'Sea Level Rise',
        body:
            'Warm water expands in volume, and melting glaciers and ice sheets add freshwater to the sea. Rising sea levels threaten low-lying coastal villages, turtle nesting beaches, and mangrove edges.',
      ),
      LessonSection(
        heading: 'Actions That Lower Emissions',
        body:
            'Saving electricity, walking or using public transport, cutting food waste, and protecting coastal blue-carbon ecosystems all reduce the carbon load warming our oceans.',
      ),
    ],
    interestingFacts: [
      'Sand temperature determines the sex of sea turtle hatchlings—warmer nests produce more females.',
      'Seawater expands slightly as it warms, accounting for a major share of sea-level rise.',
    ],
    keyTakeaway:
        'Climate action on land directly stabilizes ocean temperatures and coastal habitats.',
  ),
  const LessonModel(
    id: 'lesson_acidification',
    title: 'Ocean Acidification Explained',
    category: 'Climate Change',
    duration: '7 min',
    difficulty: 'Advanced',
    points: 10,
    imageUrl:
        'https://images.unsplash.com/photo-1518399681705-1c1a55e5e883?w=900',
    description:
        'Discover how absorbed carbon dioxide changes seawater chemistry for shelled organisms.',
    relatedQuizCategory: 'Marine Ecosystems',
    sourceReference: 'NOAA Ocean Acidification Program; UNESCO',
    sections: [
      LessonSection(
        heading: 'The Chemistry Change',
        body:
            'When atmospheric carbon dioxide (CO₂) dissolves into seawater, it reacts to form carbonic acid, lowering ocean pH and reducing carbonate ions. This gradual shift is called ocean acidification.',
      ),
      LessonSection(
        heading: 'Impact on Shells & Skeletons',
        body:
            'Corals, clams, sea urchins, oysters, and tiny planktonic pteropods require carbonate ions to build calcium carbonate shells and skeletons. More acidic water makes shell-building harder and slows reef growth.',
      ),
      LessonSection(
        heading: 'Local Buffering',
        body:
            'Reducing local CO₂ emissions and restoring seagrass meadows—which absorb dissolved CO₂ during daylight—help buffer coastal organisms against rapid chemistry swings.',
      ),
    ],
    interestingFacts: [
      'Since the Industrial Revolution, surface ocean acidity has increased by roughly 30%.',
      'Seagrass beds can locally raise seawater pH while photosynthesizing.',
    ],
    keyTakeaway:
        'Cutting carbon emissions protects both global climate and the chemistry of marine life.',
  ),

  // ── 6. Endangered Marine Species (2) ────────────────────────────────────
  const LessonModel(
    id: 'lesson_turtles',
    title: 'Sea Turtles of Our Oceans',
    category: 'Endangered Marine Species',
    duration: '6 min',
    difficulty: 'Beginner',
    points: 10,
    imageUrl:
        'https://images.unsplash.com/photo-1437622368342-7a3d73a34c8f?w=900',
    description:
        'Learn why ancient sea turtles face critical threats and how hatcheries protect them.',
    relatedQuizCategory: 'Malaysian Marine Life',
    sourceReference: 'IUCN Red List; WWF-Malaysia',
    sections: [
      LessonSection(
        heading: 'Ancient Ocean Navigators',
        body:
            'Sea turtles have roamed Earth’s oceans for over 100 million years. Four species nest in Malaysia: Green, Hawksbill, Olive Ridley, and historically the Leatherback turtle.',
      ),
      LessonSection(
        heading: 'Why They Are Endangered',
        body:
            'Poaching of eggs, accidental capture in fishing nets (bycatch), plastic ingestion, artificial beachfront lights that disorient hatchlings, and coastal erosion have sharply reduced populations.',
      ),
      LessonSection(
        heading: 'How Conservationists Protect Them',
        body:
            'Protected nesting beaches, community turtle wardens, turtle excluder devices on nets, and dark-sky beach policies help hatchlings safely reach the ocean.',
      ),
    ],
    interestingFacts: [
      'Hawksbill turtles eat sea sponges that would otherwise smother coral reefs.',
      'Only about 1 in 1,000 sea turtle hatchlings survives to adulthood in the wild.',
    ],
    keyTakeaway:
        'Keeping beaches dark, clean, and disturbance-free gives sea turtle hatchlings a future.',
  ),
  const LessonModel(
    id: 'lesson_giants',
    title: 'Protecting Gentle Ocean Giants',
    category: 'Endangered Marine Species',
    duration: '6 min',
    difficulty: 'Intermediate',
    points: 10,
    imageUrl: 'https://images.unsplash.com/photo-1560275619-4662e36fa65c?w=900',
    description:
        'Meet whale sharks, blue whales, dugongs, and giant manta rays facing human pressures.',
    relatedQuizCategory: 'Marine Conservation',
    sourceReference: 'IUCN Red List; NOAA Fisheries',
    sections: [
      LessonSection(
        heading: 'Why Giants Need Special Care',
        body:
            'Large marine animals such as blue whales, whale sharks, dugongs, and giant manta rays grow slowly and produce very few offspring. Even modest losses from fishing or ship strikes take decades to recover.',
      ),
      LessonSection(
        heading: 'Threats on Migration Routes',
        body:
            'Vessel collisions, underwater engine noise, entanglements, habitat loss, and demand for shark fins or gill plates endanger wide-ranging ocean megafauna.',
      ),
      LessonSection(
        heading: 'Ecotourism Done Right',
        body:
            'Well-regulated marine wildlife watching creates stronger economic incentives to keep animals alive than to harvest them—provided visitors stay calm, never touch wildlife, and maintain safe distances.',
      ),
    ],
    interestingFacts: [
      'Blue whales can weigh over 150 tonnes yet survive mainly on tiny shrimp-like krill.',
      'Dugongs are the only strictly herbivorous marine mammals.',
    ],
    keyTakeaway:
        'Slow-reproducing marine giants rely on international protection and respectful boating.',
  ),

  // ── 7. Sustainable Fishing (2) ──────────────────────────────────────────
  const LessonModel(
    id: 'lesson_overfishing',
    title: 'Overfishing & Bycatch Challenges',
    category: 'Sustainable Fishing',
    duration: '6 min',
    difficulty: 'Intermediate',
    points: 10,
    imageUrl:
        'https://images.unsplash.com/photo-1570481662006-a3a1374699e8?w=900',
    description:
        'Understand how catching fish faster than stocks replenish disrupts ocean food webs.',
    relatedQuizCategory: 'Marine Conservation',
    sourceReference: 'FAO State of World Fisheries; WWF',
    sections: [
      LessonSection(
        heading: 'What Is Overfishing?',
        body:
            'Overfishing occurs when vessels catch fish faster than wild populations can reproduce and replace themselves. Removing top predators or key grazing fish can destabilise an entire food web.',
      ),
      LessonSection(
        heading: 'The Problem of Bycatch',
        body:
            'Non-selective gear like bottom trawls and long drift nets accidentally trap turtles, dolphins, sharks, and juvenile fish that are discarded dead or injured.',
      ),
      LessonSection(
        heading: 'Smarter Fishing Gear',
        body:
            'Selective hook-and-line fishing, circle hooks, turtle excluder devices, and enforced seasonal closures dramatically lower accidental catch while allowing fisheries to thrive long term.',
      ),
    ],
    interestingFacts: [
      'Allowing juvenile fish to spawn at least once before harvest greatly strengthens fish stocks.',
      'Sustainable fisheries secure food and livelihoods for millions of coastal families.',
    ],
    keyTakeaway:
        'Catching fish responsibly today protects food security and biodiversity tomorrow.',
  ),
  const LessonModel(
    id: 'lesson_seafood',
    title: 'Choosing Sustainable Seafood',
    category: 'Sustainable Fishing',
    duration: '5 min',
    difficulty: 'Beginner',
    points: 10,
    imageUrl:
        'https://images.unsplash.com/photo-1505118380757-91f5f5632de0?w=900',
    description:
        'Practical tips for students and families to make ocean-friendly dining choices.',
    relatedQuizCategory: 'Marine Conservation',
    sourceReference: 'WWF-Malaysia Seafood Guide; MSC',
    sections: [
      LessonSection(
        heading: 'Why Consumer Choices Matter',
        body:
            'Every meal sends a market signal. Choosing abundant, responsibly caught or certified farmed seafood reduces pressure on vulnerable reef fish like Napoleon wrasse and sharks.',
      ),
      LessonSection(
        heading: 'Simple Questions to Ask',
        body:
            'When buying seafood, ask: What species is this? Where did it come from? Was it caught with destructive gear like trawling or cyanide? Avoid shark-fin soup and endangered reef delicacies.',
      ),
      LessonSection(
        heading: 'Look for Trusted Labels',
        body:
            'Independent certifications such as MSC (wild-caught) and ASC (responsibly farmed), alongside local guides like WWF-Malaysia’s seafood recommendations, simplify eco-friendly shopping.',
      ),
    ],
    interestingFacts: [
      'Eating lower-trophic species like sardines and mackerel generally carries a smaller ecological footprint.',
      'Avoiding juvenile fish allows populations to replenish naturally.',
    ],
    keyTakeaway:
        'Asking where your seafood comes from empowers sustainable fishers and healthy oceans.',
  ),

  // ── 8. Marine Biodiversity in Malaysia (2) ──────────────────────────────
  const LessonModel(
    id: 'lesson_coral_triangle',
    title: 'Malaysia & The Coral Triangle',
    category: 'Marine Biodiversity in Malaysia',
    duration: '7 min',
    difficulty: 'Intermediate',
    points: 10,
    imageUrl: 'https://images.unsplash.com/photo-1546026423-cc4642628d2b?w=900',
    description:
        'Explore why Sabah and Peninsular Malaysia’s reefs rank among the world’s richest.',
    relatedQuizCategory: 'Malaysian Marine Life',
    sourceReference: 'Reef Check Malaysia; Department of Fisheries Malaysia',
    sections: [
      LessonSection(
        heading: 'Global Centre of Marine Diversity',
        body:
            'Eastern Sabah sits within the Coral Triangle—often called the "Amazon of the Seas". Malaysian waters shelter over 500 coral species, thousands of reef fish, sea turtles, manta rays, and rare seagrass dugongs.',
      ),
      LessonSection(
        heading: 'Iconic Malaysian Dive Sites',
        body:
            'From the vertical coral walls of Sipadan and Mabul in Sabah to Redang, Perhentian, and Tioman off the East Coast, Malaysia’s seas support vibrant marine tourism and local communities.',
      ),
      LessonSection(
        heading: 'Local Threats to Watch',
        body:
            'Rapid coastal development, marine litter, coral bleaching, and illegal fish bombing in isolated pockets demand strong enforcement and informed citizen support.',
      ),
    ],
    interestingFacts: [
      'Over 600 species of reef fish have been recorded around Sipadan Island alone.',
      'The Coral Triangle hosts roughly 76% of the world’s known coral species.',
    ],
    keyTakeaway:
        'Malaysia holds globally precious marine biodiversity worth protecting for future generations.',
  ),
  const LessonModel(
    id: 'lesson_malaysia_conservation',
    title: 'Saving Malaysia’s Endangered Species',
    category: 'Marine Biodiversity in Malaysia',
    duration: '6 min',
    difficulty: 'Intermediate',
    points: 10,
    imageUrl:
        'https://images.unsplash.com/photo-1437622368342-7a3d73a34c8f?w=900',
    description:
        'Learn about local efforts safeguarding dugongs, turtles, giant clams, and sharks.',
    relatedQuizCategory: 'Malaysian Marine Life',
    sourceReference: 'WWF-Malaysia; Sabah Parks; Marine Park Malaysia',
    sections: [
      LessonSection(
        heading: 'Flagship Malaysian Species',
        body:
            'Malaysia’s seas are home to vulnerable dugongs in Johor and Sabah, nesting Hawksbill and Green turtles in Terengganu and Melaka, endangered whale sharks, and towering giant clams.',
      ),
      LessonSection(
        heading: 'Conservation in Action',
        body:
            'Under the Fisheries Act 1985 and state enactments, whale sharks, sea turtles, dugongs, and giant clams receive legal protection. Research hubs like Pulau Gaya’s Marine Ecology Research Centre also propagate giant clams.',
      ),
      LessonSection(
        heading: 'How Students Can Contribute',
        body:
            'Never buy turtle eggs or shell souvenirs, participate in campus sustainability clubs, share verified conservation facts, and volunteer with local reef or beach cleanup programmes.',
      ),
    ],
    interestingFacts: [
      'Purchasing or selling turtle eggs is banned in several Malaysian states including Terengganu and Sabah.',
      'Giant clams help filter coastal seawater and house symbiotic algae inside their colourful mantles.',
    ],
    keyTakeaway:
        'Protecting Malaysia’s signature marine species takes laws, science, and active youth voices.',
  ),
];
