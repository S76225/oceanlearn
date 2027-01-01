import '../models/ocean_models.dart';

/// Bundled educational content used as initial fallback when Firestore is empty
/// or temporarily offline.

// ── 8 Lessons across 6 focus topics ─────────────────────────────────────────
final List<Lesson> sampleLessons = [
  const Lesson(
    id: 'lesson1',
    title: 'Marine Ecosystems',
    category: 'Marine Ecosystems',
    duration: '5 min',
    points: 10,
    imageUrl: 'https://images.unsplash.com/photo-1546026423-cc4642628d2b?w=900',
    description: 'Discover the living world beneath the ocean surface.',
    content:
        'A marine ecosystem consists of living organisms and their surrounding saltwater environment.\n\n'
        'Major marine ecosystems include coral reefs, mangrove forests, seagrass meadows, and the deep ocean.\n\n'
        'WHY THEY MATTER\n'
        '• Produce oxygen through tiny phytoplankton.\n'
        '• Provide homes for millions of marine species.\n'
        '• Help regulate Earth’s climate.\n'
        '• Protect coastal communities from strong waves.\n\n'
        'HOW WE CAN HELP\n'
        'Reduce plastic waste, keep beaches clean, and support marine protected areas.',
  ),
  const Lesson(
    id: 'lesson2',
    title: 'Coral Reefs',
    category: 'Coral Reefs',
    duration: '6 min',
    points: 10,
    imageUrl:
        'https://images.unsplash.com/photo-1583212292454-1fe6229603b7?w=900',
    description:
        'Explore the colourful underwater cities built by coral polyps.',
    content:
        'Coral reefs are built by tiny animals called coral polyps that secrete limestone skeletons.\n\n'
        'Even though reefs cover less than 1% of the ocean floor, they shelter roughly 25% of marine life.\n\n'
        'CORAL BLEACHING\n'
        'When seawater becomes too warm, corals lose the tiny algae living inside their tissues and turn white.\n\n'
        'REEF-SAFE HABITS\n'
        '• Never stand on or touch corals.\n'
        '• Do not litter on beaches or in the sea.\n'
        '• Choose reef-safe sunscreen when swimming.',
  ),
  const Lesson(
    id: 'lesson3',
    title: 'Ocean Pollution',
    category: 'Ocean Pollution',
    duration: '6 min',
    points: 10,
    imageUrl:
        'https://images.unsplash.com/photo-1518837695005-2083093ee35b?w=900',
    description: 'Learn how plastic waste and runoff harm ocean wildlife.',
    content:
        'Ocean pollution happens when harmful waste enters rivers and seas.\n\n'
        'COMMON TYPES\n'
        '• Single-use plastics and bottles.\n'
        '• Discarded fishing nets.\n'
        '• Chemical waste and oil spills.\n'
        '• Untreated sewage and farm runoff.\n\n'
        'EFFECTS ON MARINE LIFE\n'
        'Sea turtles can mistake floating plastic bags for jellyfish, and fish can ingest tiny microplastics.\n\n'
        'PREVENTION\n'
        'Carry reusable bags and bottles, recycle waste properly, and join beach cleanups.',
  ),
  const Lesson(
    id: 'lesson4',
    title: 'Marine Conservation & SDG 14',
    category: 'Marine Conservation',
    duration: '5 min',
    points: 10,
    imageUrl: 'https://images.unsplash.com/photo-1544551763-46a013bb70d5?w=900',
    description: 'Learn how people protect oceans under SDG 14.',
    content:
        'Marine conservation protects ocean habitats and endangered species.\n\n'
        'SDG 14 – LIFE BELOW WATER\n'
        'United Nations Sustainable Development Goal 14 aims to conserve and sustainably use oceans, seas, and marine resources.\n\n'
        'SIMPLE CONSERVATION METHODS\n'
        '• Creating marine protected areas.\n'
        '• Encouraging sustainable fishing.\n'
        '• Protecting nesting beaches for turtles.\n'
        '• Reducing daily plastic and water waste.',
  ),
  const Lesson(
    id: 'lesson5',
    title: 'Climate Change & Oceans',
    category: 'Climate Change',
    duration: '5 min',
    points: 10,
    imageUrl: 'https://images.unsplash.com/photo-1559827260-dc66d52bef19?w=900',
    description: 'Understand how warming seas affect marine habitats.',
    content:
        'The ocean absorbs most of the extra heat trapped by greenhouse gases.\n\n'
        'KEY IMPACTS\n'
        '• Rising water temperatures trigger coral bleaching.\n'
        '• Melting ice causes rising sea levels.\n'
        '• Absorbed carbon dioxide slowly makes seawater more acidic.\n\n'
        'WHAT STUDENTS CAN DO\n'
        'Save electricity, use public transport when possible, and spread awareness about ocean protection.',
  ),
  const Lesson(
    id: 'lesson6',
    title: 'Malaysia & The Coral Triangle',
    category: 'Marine Biodiversity in Malaysia',
    duration: '6 min',
    points: 10,
    imageUrl:
        'https://images.unsplash.com/photo-1507525428034-b723cf961d3e?w=900',
    description:
        'Discover Malaysia’s rich coral reefs and coastal marine parks.',
    content:
        'Eastern Sabah lies inside the Coral Triangle—one of the richest marine biodiversity regions on Earth.\n\n'
        'FAMOUS MALAYSIAN MARINE PARKS\n'
        '• Pulau Redang and Pulau Perhentian (Terengganu)\n'
        '• Pulau Tioman (Pahang)\n'
        '• Sipadan Island Park and Tun Mustapha Park (Sabah)\n\n'
        'HOW TO BE A RESPONSIBLE VISITOR\n'
        'Pack out your rubbish, respect wildlife distances, and never buy turtle eggs or coral souvenirs.',
  ),
  const Lesson(
    id: 'lesson7',
    title: 'Mangroves & Seagrass Beds',
    category: 'Marine Ecosystems',
    duration: '5 min',
    points: 10,
    imageUrl:
        'https://images.unsplash.com/photo-1505118380757-91f5f5632de0?w=900',
    description: 'Explore coastal nurseries that shelter young marine life.',
    content:
        'Mangrove roots and seagrass meadows calm waves and create safe nurseries for baby fish, crabs, and prawns.\n\n'
        'Matang Mangrove Forest Reserve in Perak is famous worldwide for sustainable mangrove management since 1902.\n\n'
        'Dugongs also depend almost entirely on healthy seagrass beds for food.',
  ),
  const Lesson(
    id: 'lesson8',
    title: 'Protecting Malaysia’s Sea Turtles',
    category: 'Marine Biodiversity in Malaysia',
    duration: '5 min',
    points: 10,
    imageUrl:
        'https://images.unsplash.com/photo-1437622368342-7a3d73a34c8f?w=900',
    description: 'Learn how local conservationists protect endangered turtles.',
    content:
        'Green, Hawksbill, Olive Ridley, and Leatherback sea turtles have historically visited Malaysian shores.\n\n'
        'MAIN THREATS\n'
        '• Plastic bags mistaken for jellyfish.\n'
        '• Illegal egg harvesting.\n'
        '• Fishing net entanglement.\n\n'
        'Never buy or consume turtle eggs, and keep nesting beaches dark and clean.',
  ),
];

// ── 12 Marine Species (with Malaysian marine life) ──────────────────────────
final List<Species> sampleSpecies = [
  const Species(
    id: 'species1',
    name: 'Hawksbill Turtle',
    scientificName: 'Eretmochelys imbricata',
    category: 'Turtle',
    status: 'Critically Endangered',
    habitat: 'Tropical coral reefs and lagoons',
    diet: 'Sea sponges and marine invertebrates',
    description:
        'Recognised by its narrow pointed beak, the hawksbill turtle helps keep coral reefs healthy by eating sea sponges.',
    fact: 'Its sharp beak reaches deep inside coral crevices to feed.',
    imageUrl:
        'https://images.unsplash.com/photo-1437622368342-7a3d73a34c8f?w=900',
    foundInMalaysia: true,
  ),
  const Species(
    id: 'species2',
    name: 'Green Sea Turtle',
    scientificName: 'Chelonia mydas',
    category: 'Turtle',
    status: 'Endangered',
    habitat: 'Seagrass meadows and coral reefs',
    diet: 'Seagrass and algae as adults',
    description:
        'A flagship species in Redang, Tioman, and Sabah Turtle Islands that keeps seagrass beds trimmed and healthy.',
    fact: 'Adult green sea turtles are mainly herbivores.',
    imageUrl:
        'https://images.unsplash.com/photo-1591025207163-942350e47dd2?w=900',
    foundInMalaysia: true,
  ),
  const Species(
    id: 'species3',
    name: 'Bottlenose Dolphin',
    scientificName: 'Tursiops truncatus',
    category: 'Mammal',
    status: 'Least Concern',
    habitat: 'Coastal and offshore ocean waters',
    diet: 'Fish, squid, and small crustaceans',
    description:
        'Intelligent, social marine mammals known for playful groups and strong communication skills.',
    fact: 'Dolphins use echolocation sound waves to find food underwater.',
    imageUrl:
        'https://images.unsplash.com/photo-1570481662006-a3a1374699e8?w=900',
    foundInMalaysia: true,
  ),
  const Species(
    id: 'species4',
    name: 'Whale Shark',
    scientificName: 'Rhincodon typus',
    category: 'Shark & Ray',
    status: 'Endangered',
    habitat: 'Warm tropical open oceans',
    diet: 'Plankton and small schooling fish',
    description:
        'The largest living fish in the world. Despite its huge size, it is a gentle filter feeder.',
    fact:
        'Every whale shark has a unique white spot pattern like a fingerprint.',
    imageUrl: 'https://images.unsplash.com/photo-1560275619-4662e36fa65c?w=900',
    foundInMalaysia: true,
  ),
  const Species(
    id: 'species5',
    name: 'Clownfish',
    scientificName: 'Amphiprion ocellaris',
    category: 'Fish',
    status: 'Least Concern',
    habitat: 'Coral reefs and sea anemones',
    diet: 'Algae and tiny invertebrates',
    description:
        'Colourful reef fish famous for living in a safe partnership with sea anemones.',
    fact: 'A mucus layer protects clownfish from anemone stings.',
    imageUrl: 'https://images.unsplash.com/photo-1546026423-cc4642628d2b?w=900',
    foundInMalaysia: true,
  ),
  const Species(
    id: 'species6',
    name: 'Blue Whale',
    scientificName: 'Balaenoptera musculus',
    category: 'Mammal',
    status: 'Endangered',
    habitat: 'Deep open oceans worldwide',
    diet: 'Mainly tiny shrimp-like krill',
    description:
        'The largest animal known to have lived on Earth, growing up to about 30 metres long.',
    fact: 'A blue whale’s tongue alone can weigh as much as an elephant.',
    imageUrl:
        'https://images.unsplash.com/photo-1518399681705-1c1a55e5e883?w=900',
    foundInMalaysia: false,
  ),
  const Species(
    id: 'species7',
    name: 'Giant Manta Ray',
    scientificName: 'Mobula birostris',
    category: 'Shark & Ray',
    status: 'Endangered',
    habitat: 'Tropical offshore waters and reefs',
    diet: 'Plankton filtered through gill plates',
    description:
        'Graceful ocean gliders with wingspans up to 7 metres, occasionally sighted around Sabah.',
    fact: 'Manta rays have the largest brain-to-body ratio of any fish.',
    imageUrl: 'https://images.unsplash.com/photo-1544551763-46a013bb70d5?w=900',
    foundInMalaysia: true,
  ),
  const Species(
    id: 'species8',
    name: 'Dugong',
    scientificName: 'Dugong dugon',
    category: 'Mammal',
    status: 'Vulnerable',
    habitat: 'Warm shallow seagrass meadows',
    diet: 'Strictly seagrass',
    description:
        'Gentle herbivorous marine mammal found in coastal seagrass beds such as Johor and Sabah.',
    fact: 'Dugongs can eat over 30 kg of seagrass in one day.',
    imageUrl:
        'https://images.unsplash.com/photo-1507525428034-b723cf961d3e?w=900',
    foundInMalaysia: true,
  ),
  const Species(
    id: 'species9',
    name: 'Common Reef Octopus',
    scientificName: 'Octopus cyanea',
    category: 'Invertebrate',
    status: 'Least Concern',
    habitat: 'Coral reefs and rocky crevices',
    diet: 'Crabs, shrimp, and shellfish',
    description:
        'Clever reef animals able to change skin colour and texture quickly to camouflage.',
    fact: 'Octopuses have three hearts and blue blood.',
    imageUrl: 'https://images.unsplash.com/photo-1545671913-b89ac1b4ac10?w=900',
    foundInMalaysia: true,
  ),
  const Species(
    id: 'species10',
    name: 'Moon Jellyfish',
    scientificName: 'Aurelia aurita',
    category: 'Invertebrate',
    status: 'Least Concern',
    habitat: 'Coastal waters worldwide',
    diet: 'Plankton and tiny marine organisms',
    description:
        'Translucent pulsing invertebrates often recognised by four horseshoe-shaped rings.',
    fact: 'Jellyfish are about 95% water and have no brain or heart.',
    imageUrl:
        'https://images.unsplash.com/photo-1508185140592-283327020902?w=900',
    foundInMalaysia: true,
  ),
  const Species(
    id: 'species11',
    name: 'Elkhorn Coral',
    scientificName: 'Acropora palmata',
    category: 'Coral',
    status: 'Critically Endangered',
    habitat: 'Shallow sunlit coral reefs',
    diet: 'Plankton and nutrients from algae',
    description:
        'Large branching hard coral that builds strong wave barriers and shelter for fish.',
    fact: 'Corals are living animals, even though they look like plants.',
    imageUrl:
        'https://images.unsplash.com/photo-1583212292454-1fe6229603b7?w=900',
    foundInMalaysia: false,
  ),
  const Species(
    id: 'species12',
    name: 'Blacktip Reef Shark',
    scientificName: 'Carcharhinus melanopterus',
    category: 'Shark & Ray',
    status: 'Vulnerable',
    habitat: 'Shallow coral reef flats and lagoons',
    diet: 'Small fish, squid, and crabs',
    description:
        'Shy reef shark easily recognised by the crisp black tips on its fins.',
    fact:
        'Reef sharks help keep coral reef fish populations healthy and balanced.',
    imageUrl: 'https://images.unsplash.com/photo-1560275619-4662e36fa65c?w=900',
    foundInMalaysia: true,
  ),
];

// ── 20 Quiz Questions (10 random chosen per quiz) ───────────────────────────
final List<QuizQuestion> sampleQuizQuestions = [
  const QuizQuestion(
    id: 'q1',
    question: 'Which SDG focuses on Life Below Water?',
    options: ['SDG 10', 'SDG 12', 'SDG 14', 'SDG 15'],
    answerIndex: 2,
    explanation: 'SDG 14 focuses on conserving oceans and marine resources.',
  ),
  const QuizQuestion(
    id: 'q2',
    question: 'What is the largest animal on Earth?',
    options: ['Great White Shark', 'Blue Whale', 'Elephant', 'Whale Shark'],
    answerIndex: 1,
    explanation: 'The blue whale is the largest known animal on Earth.',
  ),
  const QuizQuestion(
    id: 'q3',
    question: 'What are coral reefs mainly built by?',
    options: ['Tiny animals called polyps', 'Seaweed', 'Sand', 'Plastic'],
    answerIndex: 0,
    explanation: 'Hard coral polyps produce limestone skeletons over time.',
  ),
  const QuizQuestion(
    id: 'q4',
    question: 'What can cause coral bleaching?',
    options: [
      'Moonlight',
      'Clean water',
      'Small fish',
      'High ocean temperatures',
    ],
    answerIndex: 3,
    explanation: 'Heat stress causes corals to lose their helpful algae.',
  ),
  const QuizQuestion(
    id: 'q5',
    question: 'Which of these is a marine mammal?',
    options: ['Clownfish', 'Dolphin', 'Shark', 'Octopus'],
    answerIndex: 1,
    explanation: 'Dolphins breathe air and nurse their young with milk.',
  ),
  const QuizQuestion(
    id: 'q6',
    question: 'Which action helps reduce plastic pollution?',
    options: [
      'Throwing rubbish into rivers',
      'Using more plastic bags',
      'Using reusable bottles',
      'Leaving rubbish on beaches',
    ],
    answerIndex: 2,
    explanation: 'Reusable bottles reduce single-use plastic waste.',
  ),
  const QuizQuestion(
    id: 'q7',
    question: 'What is the largest living fish?',
    options: ['Whale Shark', 'Blue Whale', 'Dolphin', 'Clownfish'],
    answerIndex: 0,
    explanation: 'Whale sharks are fish, whereas blue whales are mammals.',
  ),
  const QuizQuestion(
    id: 'q8',
    question: 'How do dolphins locate objects underwater?',
    options: ['Photosynthesis', 'Echolocation', 'Evaporation', 'Respiration'],
    answerIndex: 1,
    explanation: 'Dolphins use sound waves and echoes to navigate.',
  ),
  const QuizQuestion(
    id: 'q9',
    question: 'What is overfishing?',
    options: [
      'Protecting marine species',
      'Cleaning the ocean',
      'Growing coral reefs',
      'Catching fish faster than populations recover',
    ],
    answerIndex: 3,
    explanation: 'Overfishing reduces fish numbers and disrupts food webs.',
  ),
  const QuizQuestion(
    id: 'q10',
    question: 'Which activity supports marine conservation?',
    options: [
      'Participating in beach cleanups',
      'Standing on coral reefs',
      'Dumping chemicals into rivers',
      'Collecting turtle eggs',
    ],
    answerIndex: 0,
    explanation: 'Beach cleanups stop rubbish from washing into the sea.',
  ),
  const QuizQuestion(
    id: 'q11',
    question: 'Why are floating plastic bags dangerous to sea turtles?',
    options: [
      'They look like jellyfish underwater',
      'They freeze seawater',
      'They make water salty',
      'They grow seaweed',
    ],
    answerIndex: 0,
    explanation: 'Turtles often mistake floating plastic bags for food.',
  ),
  const QuizQuestion(
    id: 'q12',
    question: 'Which marine biodiversity hotspot includes eastern Sabah?',
    options: ['Coral Triangle', 'Arctic Circle', 'Dead Sea', 'Sahara Basin'],
    answerIndex: 0,
    explanation: 'Eastern Sabah sits in the Coral Triangle.',
  ),
  const QuizQuestion(
    id: 'q13',
    question: 'How many hearts does an octopus have?',
    options: ['One', 'Two', 'Three', 'Four'],
    answerIndex: 2,
    explanation: 'Octopuses have three hearts pumping blue blood.',
  ),
  const QuizQuestion(
    id: 'q14',
    question: 'Which marine mammal eats only seagrass?',
    options: ['Orca', 'Dolphin', 'Dugong', 'Blue Whale'],
    answerIndex: 2,
    explanation: 'Dugongs are strictly herbivorous marine mammals.',
  ),
  const QuizQuestion(
    id: 'q15',
    question: 'What protects clownfish from sea anemone stings?',
    options: [
      'Hard shell',
      'Protective mucus layer',
      'Thick fur',
      'Sharp teeth',
    ],
    answerIndex: 1,
    explanation: 'Their mucus coat keeps anemones from stinging them.',
  ),
  const QuizQuestion(
    id: 'q16',
    question: 'Which Malaysian forest in Perak protects coastal mangroves?',
    options: [
      'Matang Mangrove Forest Reserve',
      'Cameron Highlands',
      'Genting Highlands',
      'Penang Hill',
    ],
    answerIndex: 0,
    explanation: 'Matang has been sustainably managed since 1902.',
  ),
  const QuizQuestion(
    id: 'q17',
    question: 'Roughly how much of Earth’s surface is covered by oceans?',
    options: ['25%', '50%', '71%', '95%'],
    answerIndex: 2,
    explanation: 'Oceans cover about 71% of our planet.',
  ),
  const QuizQuestion(
    id: 'q18',
    question: 'What is the conservation status of the Hawksbill Turtle?',
    options: [
      'Least Concern',
      'Near Threatened',
      'Critically Endangered',
      'Safe',
    ],
    answerIndex: 2,
    explanation:
        'Hawksbill turtles are Critically Endangered on the IUCN Red List.',
  ),
  const QuizQuestion(
    id: 'q19',
    question: 'Which habit is safest when snorkelling near coral reefs?',
    options: [
      'Standing on corals to rest',
      'Floating calmly without touching reefs',
      'Breaking coral souvenirs',
      'Feeding wild fish bread',
    ],
    answerIndex: 1,
    explanation: 'Touching or standing on coral damages living polyps.',
  ),
  const QuizQuestion(
    id: 'q20',
    question: 'What determines the sex of sea turtle hatchlings?',
    options: ['Moon phase', 'Sand temperature', 'Wave height', 'Cloud colour'],
    answerIndex: 1,
    explanation: 'Warmer nest sand tends to produce more female hatchlings.',
  ),
];

// ── 7 Simple Conservation Activities (self-reported) ────────────────────────
final List<ConservationActivity> sampleActivities = [
  const ConservationActivity(
    id: 'activity1',
    title: 'Beach Cleanup',
    category: 'Environment',
    points: 50,
    imageUrl:
        'https://images.unsplash.com/photo-1507525428034-b723cf961d3e?w=900',
    description:
        'Help keep beaches clean and protect marine animals from litter.',
    steps: [
      'Join a supervised beach, river, or park cleanup.',
      'Wear gloves and safe closed shoes.',
      'Collect ordinary litter such as bottles and wrappers.',
      'Avoid sharp or hazardous items.',
      'Dispose of waste in proper bins.',
    ],
  ),
  const ConservationActivity(
    id: 'activity2',
    title: 'Plastic-Free Day',
    category: 'Lifestyle',
    points: 30,
    imageUrl:
        'https://images.unsplash.com/photo-1530053969600-caed2596d242?w=900',
    description: 'Avoid single-use plastics for one full day.',
    steps: [
      'Carry a reusable water bottle.',
      'Bring a reusable shopping bag.',
      'Say no to disposable plastic straws.',
      'Use reusable food containers when buying meals.',
    ],
  ),
  const ConservationActivity(
    id: 'activity3',
    title: 'Save Water',
    category: 'Lifestyle',
    points: 20,
    imageUrl:
        'https://images.unsplash.com/photo-1518837695005-2083093ee35b?w=900',
    description: 'Reduce unnecessary daily water usage at home or hostel.',
    steps: [
      'Turn off the tap while brushing your teeth.',
      'Take shorter showers.',
      'Check taps for leaks.',
      'Reuse rinse water for watering plants.',
    ],
  ),
  const ConservationActivity(
    id: 'activity4',
    title: 'Bring Your Own Bottle',
    category: 'Lifestyle',
    points: 20,
    imageUrl:
        'https://images.unsplash.com/photo-1505118380757-91f5f5632de0?w=900',
    description: 'Refill a reusable tumbler instead of buying bottled drinks.',
    steps: [
      'Pack your reusable bottle before class or outings.',
      'Use water refill stations instead of buying plastic bottles.',
      'Encourage friends to bring their own bottles too.',
    ],
  ),
  const ConservationActivity(
    id: 'activity5',
    title: 'Reduce Plastic Bags',
    category: 'Lifestyle',
    points: 20,
    imageUrl:
        'https://images.unsplash.com/photo-1523906834658-6e24ef2386f9?w=900',
    description: 'Use cloth tote bags when shopping for groceries or snacks.',
    steps: [
      'Keep a foldable cloth bag inside your backpack.',
      'Politely decline plastic carrier bags at checkout.',
      'Store reusable bags near your door so you remember them.',
    ],
  ),
  const ConservationActivity(
    id: 'activity6',
    title: 'Spread Ocean Awareness',
    category: 'Education',
    points: 25,
    imageUrl: 'https://images.unsplash.com/photo-1544551763-46a013bb70d5?w=900',
    description: 'Share one interesting marine conservation fact with others.',
    steps: [
      'Complete any OceanLearn lesson.',
      'Pick one interesting ocean fact.',
      'Share it with a friend, classmate, or family member.',
    ],
  ),
  const ConservationActivity(
    id: 'activity7',
    title: 'Recycle Household Waste',
    category: 'Environment',
    points: 25,
    imageUrl:
        'https://images.unsplash.com/photo-1532996122724-e3c354a0b15b?w=900',
    description: 'Sort clean paper, plastic, metal, and glass for recycling.',
    steps: [
      'Rinse empty cans and plastic bottles.',
      'Separate paper, plastic, metal, and glass.',
      'Drop them into your nearest recycling bin.',
    ],
  ),
];

// ── Ocean Facts of the Day ──────────────────────────────────────────────────
const List<String> oceanFacts = [
  'The ocean produces more than half of Earth’s oxygen through tiny drifting phytoplankton.',
  'Coral reefs cover less than 1% of the ocean floor yet shelter about 25% of marine life.',
  'Eastern Sabah sits in the Coral Triangle, home to over 75% of known coral species.',
  'Every whale shark has a unique spot pattern that scientists use like a fingerprint.',
  'Octopuses have three hearts and blue copper-based blood.',
  'Dugongs are strictly herbivorous and eat seagrass in coastal beds.',
  'Bottlenose dolphins use echolocation sound waves to locate fish underwater.',
];

String getDailyOceanFact() {
  final day =
      DateTime.now().difference(DateTime(DateTime.now().year, 1, 1)).inDays;
  return oceanFacts[day.abs() % oceanFacts.length];
}
