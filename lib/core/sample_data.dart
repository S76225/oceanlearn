import '../models/ocean_models.dart';
import 'expanded_lessons.dart';

/// Re-exports the 12 expanded lessons as `sampleLessons` for clean compatibility.
final List<Lesson> sampleLessons = expandedLessons;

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
    distribution: 'Indo-Pacific, Melaka, Terengganu, and Sabah',
    description:
        'Recognised by its narrow pointed beak, the hawksbill turtle helps keep coral reefs healthy by eating sea sponges.',
    threats: 'Illegal tortoiseshell trade, plastic bags, and fishing gear.',
    conservationMethods: 'Protected nesting beaches and CITES trade bans.',
    fact: 'Its sharp beak reaches deep inside coral crevices to feed.',
    sourceReference: 'IUCN Red List (CR); WWF-Malaysia',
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
    distribution: 'Redang, Perhentian, Tioman, and Sabah Turtle Islands',
    description:
        'A flagship species in Malaysian marine parks that keeps seagrass beds trimmed and healthy.',
    threats: 'Bycatch, plastic ingestion, and illegal egg harvesting.',
    conservationMethods: 'Hatcheries and bans on turtle egg sales.',
    fact: 'Adult green sea turtles are mainly herbivores.',
    sourceReference: 'IUCN Red List (EN); Department of Fisheries Malaysia',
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
    distribution: 'Tropical and temperate waters worldwide including Malaysia',
    description:
        'Intelligent, social marine mammals known for playful groups and strong communication skills.',
    threats: 'Fishing nets, underwater noise, and boat strikes.',
    conservationMethods: 'Speed limits in coastal waters and cleaner oceans.',
    fact: 'Dolphins use echolocation sound waves to find food underwater.',
    sourceReference: 'IUCN Red List (LC); NOAA',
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
    distribution: 'Tropical oceans including Sabah and East Coast Malaysia',
    description:
        'The largest living fish in the world. Despite its huge size, it is a gentle filter feeder.',
    threats: 'Bycatch, vessel collisions, and targeted fishing.',
    conservationMethods: 'Protected under Malaysia’s Fisheries Act 1985.',
    fact:
        'Every whale shark has a unique white spot pattern like a fingerprint.',
    sourceReference: 'IUCN Red List (EN); NOAA',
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
    distribution: 'Indo-Pacific coral reefs including Malaysia',
    description:
        'Colourful reef fish famous for living in a safe partnership with sea anemones.',
    threats: 'Coral bleaching and unsustainable aquarium collection.',
    conservationMethods: 'Marine protected areas and captive breeding.',
    fact: 'A mucus layer protects clownfish from anemone stings.',
    sourceReference: 'IUCN Red List (LC)',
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
    distribution: 'All major oceans globally',
    description:
        'The largest animal known to have lived on Earth, growing up to about 30 metres long.',
    threats: 'Ship strikes, ocean noise, and entanglement.',
    conservationMethods: 'Global whaling moratorium and shipping lane shifts.',
    fact: 'A blue whale’s tongue alone can weigh as much as an elephant.',
    sourceReference: 'IUCN Red List (EN); NOAA',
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
    distribution: 'Tropical seas including Sabah and Layang-Layang',
    description:
        'Graceful ocean gliders with wingspans up to 7 metres, occasionally sighted around Sabah.',
    threats: 'Gill-plate fishing and slow reproduction.',
    conservationMethods: 'CITES protection and responsible dive tourism.',
    fact: 'Manta rays have the largest brain-to-body ratio of any fish.',
    sourceReference: 'IUCN Red List (EN)',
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
    distribution: 'Johor islands and Sabah seagrass beds',
    description:
        'Gentle herbivorous marine mammal found in coastal seagrass beds such as Johor and Sabah.',
    threats: 'Seagrass loss, boat strikes, and gillnets.',
    conservationMethods: 'Seagrass sanctuaries and speed limits.',
    fact: 'Dugongs can eat over 30 kg of seagrass in one day.',
    sourceReference: 'IUCN Red List (VU); Department of Fisheries Malaysia',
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
    distribution: 'Tropical Indo-Pacific reefs including Malaysia',
    description:
        'Clever reef animals able to change skin colour and texture quickly to camouflage.',
    threats: 'Reef degradation and local overharvesting.',
    conservationMethods: 'Healthy reef protection.',
    fact: 'Octopuses have three hearts and blue blood.',
    sourceReference: 'IUCN Red List (LC); NOAA',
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
    distribution: 'Warm coastal seas including Southeast Asia',
    description:
        'Translucent pulsing invertebrates often recognised by four horseshoe-shaped rings.',
    threats: 'Balanced predator populations keep blooms in check.',
    conservationMethods: 'Protecting sea turtle and fish predators.',
    fact: 'Jellyfish are about 95% water and have no brain or heart.',
    sourceReference: 'NOAA Ocean Explorer',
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
    distribution: 'Caribbean and western Atlantic reefs',
    description:
        'Large branching hard coral that builds strong wave barriers and shelter for fish.',
    threats: 'Coral bleaching, storms, and disease.',
    conservationMethods: 'Coral nursery restoration.',
    fact: 'Corals are living animals, even though they look like plants.',
    sourceReference: 'IUCN Red List (CR); NOAA',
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
    distribution: 'Sipadan, Redang, Perhentian, and Indo-Pacific reefs',
    description:
        'Shy reef shark easily recognised by the crisp black tips on its fins.',
    threats: 'Shark finning and reef loss.',
    conservationMethods: 'No-take marine parks and awareness.',
    fact:
        'Reef sharks help keep coral reef fish populations healthy and balanced.',
    sourceReference: 'IUCN Red List (VU); Reef Check Malaysia',
    imageUrl: 'https://images.unsplash.com/photo-1560275619-4662e36fa65c?w=900',
    foundInMalaysia: true,
  ),
];

// ── 20 Quiz Questions (10 random chosen per quiz) ───────────────────────────
final List<QuizQuestion> sampleQuizQuestions = [
  const QuizQuestion(
    id: 'q1',
    category: 'SDG 14',
    question: 'Which SDG focuses on Life Below Water?',
    options: ['SDG 10', 'SDG 12', 'SDG 14', 'SDG 15'],
    answerIndex: 2,
    explanation: 'SDG 14 focuses on conserving oceans and marine resources.',
  ),
  const QuizQuestion(
    id: 'q2',
    category: 'Marine Ecosystems',
    question: 'What is the largest animal on Earth?',
    options: ['Great White Shark', 'Blue Whale', 'Elephant', 'Whale Shark'],
    answerIndex: 1,
    explanation: 'The blue whale is the largest known animal on Earth.',
  ),
  const QuizQuestion(
    id: 'q3',
    category: 'Coral Reefs',
    question: 'What are coral reefs mainly built by?',
    options: ['Tiny animals called polyps', 'Seaweed', 'Sand', 'Plastic'],
    answerIndex: 0,
    explanation: 'Hard coral polyps produce limestone skeletons over time.',
  ),
  const QuizQuestion(
    id: 'q4',
    category: 'Coral Reefs',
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
    category: 'Marine Ecosystems',
    question: 'Which of these is a marine mammal?',
    options: ['Clownfish', 'Dolphin', 'Shark', 'Octopus'],
    answerIndex: 1,
    explanation: 'Dolphins breathe air and nurse their young with milk.',
  ),
  const QuizQuestion(
    id: 'q6',
    category: 'Ocean Pollution',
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
    category: 'Marine Biodiversity in Malaysia',
    question: 'What is the largest living fish?',
    options: ['Whale Shark', 'Blue Whale', 'Dolphin', 'Clownfish'],
    answerIndex: 0,
    explanation: 'Whale sharks are fish, whereas blue whales are mammals.',
  ),
  const QuizQuestion(
    id: 'q8',
    category: 'Marine Ecosystems',
    question: 'How do dolphins locate objects underwater?',
    options: ['Photosynthesis', 'Echolocation', 'Evaporation', 'Respiration'],
    answerIndex: 1,
    explanation: 'Dolphins use sound waves and echoes to navigate.',
  ),
  const QuizQuestion(
    id: 'q9',
    category: 'Sustainable Fishing',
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
    category: 'Marine Conservation',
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
    category: 'Ocean Pollution',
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
    category: 'Marine Biodiversity in Malaysia',
    question: 'Which marine biodiversity hotspot includes eastern Sabah?',
    options: ['Coral Triangle', 'Arctic Circle', 'Dead Sea', 'Sahara Basin'],
    answerIndex: 0,
    explanation: 'Eastern Sabah sits in the Coral Triangle.',
  ),
  const QuizQuestion(
    id: 'q13',
    category: 'Marine Ecosystems',
    question: 'How many hearts does an octopus have?',
    options: ['One', 'Two', 'Three', 'Four'],
    answerIndex: 2,
    explanation: 'Octopuses have three hearts pumping blue blood.',
  ),
  const QuizQuestion(
    id: 'q14',
    category: 'Marine Ecosystems',
    question: 'Which marine mammal eats only seagrass?',
    options: ['Orca', 'Dolphin', 'Dugong', 'Blue Whale'],
    answerIndex: 2,
    explanation: 'Dugongs are strictly herbivorous marine mammals.',
  ),
  const QuizQuestion(
    id: 'q15',
    category: 'Coral Reefs',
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
    category: 'Mangrove Forests',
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
    category: 'Marine Ecosystems',
    question: 'Roughly how much of Earth’s surface is covered by oceans?',
    options: ['25%', '50%', '71%', '95%'],
    answerIndex: 2,
    explanation: 'Oceans cover about 71% of our planet.',
  ),
  const QuizQuestion(
    id: 'q18',
    category: 'Endangered Marine Species',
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
    category: 'Coral Reefs',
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
    category: 'Climate Change',
    question: 'What determines the sex of sea turtle hatchlings?',
    options: ['Moon phase', 'Sand temperature', 'Wave height', 'Cloud colour'],
    answerIndex: 1,
    explanation: 'Warmer nest sand tends to produce more female hatchlings.',
  ),
];

// ── 8 Conservation Challenges (Photo Evidence + Admin Approval) ─────────────
final List<ConservationActivity> sampleActivities = [
  const ConservationActivity(
    id: 'activity1',
    title: 'Beach Cleanup',
    category: 'Environment',
    difficulty: 'Medium',
    duration: '1–2 hours',
    points: 50,
    imageUrl:
        'https://images.unsplash.com/photo-1507525428034-b723cf961d3e?w=900',
    description:
        'Help keep beaches clean and protect marine animals from litter.',
    environmentalBenefits:
        'Stops plastics from entering reefs and harming turtles.',
    evidenceInstructions:
        'Upload a clear photo of the collected litter bag at the cleanup site.',
    steps: [
      'Join a supervised beach, river, or park cleanup.',
      'Wear gloves and safe closed shoes.',
      'Collect ordinary litter such as bottles and wrappers.',
      'Avoid sharp or hazardous items.',
      'Dispose of waste in proper bins and take a photo of your effort.',
    ],
  ),
  const ConservationActivity(
    id: 'activity2',
    title: 'Plastic-Free Day',
    category: 'Lifestyle',
    difficulty: 'Easy',
    duration: '1 day',
    points: 30,
    imageUrl:
        'https://images.unsplash.com/photo-1530053969600-caed2596d242?w=900',
    description: 'Avoid single-use plastics for one full day.',
    environmentalBenefits:
        'Cuts demand for disposable plastic bags, cups, and straws.',
    evidenceInstructions:
        'Upload a photo of your reusable bottle, bag, or container kit.',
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
    difficulty: 'Easy',
    duration: '1 day',
    points: 20,
    imageUrl:
        'https://images.unsplash.com/photo-1518837695005-2083093ee35b?w=900',
    description: 'Reduce unnecessary daily water usage at home or hostel.',
    environmentalBenefits:
        'Lowers wastewater discharge and conserves freshwater basins.',
    evidenceInstructions:
        'Upload a photo showing your water-saving action (e.g., reusing rinse water).',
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
    difficulty: 'Easy',
    duration: '1 day',
    points: 20,
    imageUrl:
        'https://images.unsplash.com/photo-1505118380757-91f5f5632de0?w=900',
    description: 'Refill a reusable tumbler instead of buying bottled drinks.',
    environmentalBenefits:
        'Prevents single-use PET bottles from entering waterways.',
    evidenceInstructions:
        'Upload a photo of your reusable bottle at a water dispenser.',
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
    difficulty: 'Easy',
    duration: '1 day',
    points: 20,
    imageUrl:
        'https://images.unsplash.com/photo-1523906834658-6e24ef2386f9?w=900',
    description: 'Use cloth tote bags when shopping for groceries or snacks.',
    environmentalBenefits:
        'Plastic bags mimic jellyfish and choke sea turtles.',
    evidenceInstructions:
        'Upload a photo of your reusable shopping bag in use.',
    steps: [
      'Keep a foldable cloth bag inside your backpack.',
      'Politely decline plastic carrier bags at checkout.',
      'Store reusable bags near your door so you remember them.',
    ],
  ),
  const ConservationActivity(
    id: 'activity6',
    title: 'Recycle Household Waste',
    category: 'Environment',
    difficulty: 'Easy',
    duration: '30 min',
    points: 30,
    imageUrl:
        'https://images.unsplash.com/photo-1532996122724-e3c354a0b15b?w=900',
    description: 'Sort clean paper, plastic, metal, and glass for recycling.',
    environmentalBenefits:
        'Keeps materials in circulation and out of landfills.',
    evidenceInstructions:
        'Upload a photo of your sorted recyclables at the bin.',
    steps: [
      'Rinse empty cans and plastic bottles.',
      'Separate paper, plastic, metal, and glass.',
      'Drop them into your nearest recycling bin.',
    ],
  ),
  const ConservationActivity(
    id: 'activity7',
    title: 'Spread Ocean Awareness',
    category: 'Education',
    difficulty: 'Easy',
    duration: '20 min',
    points: 25,
    imageUrl: 'https://images.unsplash.com/photo-1544551763-46a013bb70d5?w=900',
    description: 'Share one interesting marine conservation fact with others.',
    environmentalBenefits: 'Builds community awareness supporting SDG 14.',
    evidenceInstructions:
        'Upload a photo or screenshot of your poster or awareness post.',
    steps: [
      'Complete any OceanLearn lesson.',
      'Pick one interesting ocean fact.',
      'Share it with a friend, classmate, or family member.',
    ],
  ),
  const ConservationActivity(
    id: 'activity8',
    title: 'Protect Coral Reefs',
    category: 'Conservation',
    difficulty: 'Medium',
    duration: '30 min',
    points: 40,
    imageUrl:
        'https://images.unsplash.com/photo-1583212292454-1fe6229603b7?w=900',
    description:
        'Write a personal Reef-Safe Pledge and learn safe snorkelling habits.',
    environmentalBenefits:
        'Reduces physical and chemical damage to coral reefs.',
    evidenceInstructions: 'Upload a photo of your written Reef-Safe Pledge.',
    steps: [
      'Read the Coral Reefs lesson in OceanLearn.',
      'List three threats facing Malaysian coral reefs.',
      'Write down your personal Reef-Safe Pledge and submit a photo.',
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
