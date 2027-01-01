// ==========================================
// OCEANLEARN - EDUCATIONAL CONTENT
// ==========================================

// LEARNING MATERIALS

final List<Map<String, dynamic>> lessons = [
  {
    'id': 'lesson1',
    'title': 'Marine Ecosystem',
    'category': 'Ecosystem',
    'duration': '5 min',
    'points': 10,
    'image': 'https://images.unsplash.com/photo-1546026423-cc4642628d2b?w=900',
    'description': 'Discover the amazing world beneath the ocean.',
    'content': '''
A marine ecosystem consists of living organisms and their surrounding ocean environment.

Marine ecosystems include coral reefs, mangrove forests, seagrass beds and the deep ocean.

IMPORTANCE OF MARINE ECOSYSTEMS

• Provide habitats for marine species.

• Support biodiversity.

• Help regulate Earth's climate.

• Provide food and income for humans.

• Protect coastal communities.

THREATS

Marine ecosystems are threatened by pollution, climate change, overfishing and habitat destruction.

HOW CAN WE HELP?

Reduce plastic waste, protect marine habitats and practise sustainable fishing.
''',
  },

  {
    'id': 'lesson2',
    'title': 'Coral Reefs',
    'category': 'Biodiversity',
    'duration': '6 min',
    'points': 10,
    'image':
        'https://images.unsplash.com/photo-1583212292454-1fe6229603b7?w=900',
    'description': 'Explore the colourful underwater cities of marine life.',
    'content': '''
Coral reefs are underwater structures built by tiny animals called coral polyps.

They provide shelter and food for thousands of marine species.

WHY ARE CORAL REEFS IMPORTANT?

• Support marine biodiversity.

• Protect shorelines from waves.

• Support tourism and fisheries.

CORAL BLEACHING

When ocean temperatures become too high, corals may lose the algae living inside their tissues.

This causes corals to turn white and become more vulnerable to disease and starvation.

HOW TO PROTECT CORAL REEFS

• Avoid touching corals.

• Never stand on coral reefs.

• Reduce ocean pollution.

• Support marine conservation programmes.
''',
  },

  {
    'id': 'lesson3',
    'title': 'Ocean Pollution',
    'category': 'Pollution',
    'duration': '7 min',
    'points': 10,
    'image':
        'https://images.unsplash.com/photo-1518837695005-2083093ee35b?w=900',
    'description': 'Learn how pollution affects our oceans.',
    'content': '''
Ocean pollution occurs when harmful substances enter marine environments.

TYPES OF OCEAN POLLUTION

• Plastic pollution

• Oil spills

• Chemical waste

• Agricultural runoff

• Sewage pollution

EFFECTS OF POLLUTION

Marine animals may accidentally consume plastic waste or become trapped in discarded fishing equipment.

Pollution can also damage coral reefs and reduce water quality.

PREVENTION

• Use reusable shopping bags.

• Reduce single-use plastics.

• Dispose of rubbish correctly.

• Participate in beach cleanups.
''',
  },

  {
    'id': 'lesson4',
    'title': 'Marine Conservation',
    'category': 'Conservation',
    'duration': '8 min',
    'points': 10,
    'image': 'https://images.unsplash.com/photo-1544551763-46a013bb70d5?w=900',
    'description': 'Discover how we can protect marine environments.',
    'content': '''
Marine conservation focuses on protecting oceans, marine species and their natural habitats.

CONSERVATION METHODS

• Establishing marine protected areas.

• Encouraging sustainable fishing.

• Protecting endangered species.

• Restoring damaged marine habitats.

• Reducing marine pollution.

SDG 14 - LIFE BELOW WATER

Sustainable Development Goal 14 aims to conserve and sustainably use oceans, seas and marine resources.

Everyone can contribute to marine conservation through responsible daily activities.

Small actions can create meaningful environmental changes.
''',
  },

  {
    'id': 'lesson5',
    'title': 'Climate Change',
    'category': 'Climate',
    'duration': '5 min',
    'points': 10,
    'image': 'https://images.unsplash.com/photo-1559827260-dc66d52bef19?w=900',
    'description': 'Understand how climate change affects marine life.',
    'content': '''
Climate change is causing major changes in ocean environments.

RISING OCEAN TEMPERATURES

Warmer ocean temperatures can cause coral bleaching and affect marine animal migration.

SEA LEVEL RISE

Melting land ice and expanding seawater contribute to rising sea levels.

OCEAN ACIDIFICATION

The ocean absorbs carbon dioxide from the atmosphere, which changes seawater chemistry.

This can make it harder for some marine organisms to build shells and skeletons.

WHAT CAN WE DO?

• Save electricity.

• Reduce carbon emissions.

• Use public transportation.

• Protect coastal ecosystems.
''',
  },
];

// ==========================================
// MARINE SPECIES
// ==========================================

final List<Map<String, dynamic>> marineSpecies = [
  {
    'id': 'species1',
    'name': 'Hawksbill Turtle',
    'scientificName': 'Eretmochelys imbricata',
    'category': 'Reptile',
    'status': 'Critically Endangered',
    'habitat': 'Tropical coral reefs',
    'diet': 'Sea sponges and marine invertebrates',
    'image':
        'https://images.unsplash.com/photo-1437622368342-7a3d73a34c8f?w=900',
    'description':
        'Hawksbill turtles are recognised by their narrow, '
        'pointed beaks. They play an important role in '
        'maintaining healthy coral reef ecosystems.',
    'threats':
        'Illegal wildlife trade, plastic pollution, '
        'fishing equipment and habitat destruction.',
    'fact':
        'Hawksbill turtles can use their narrow beaks '
        'to reach food inside coral reef crevices.',
  },

  {
    'id': 'species2',
    'name': 'Bottlenose Dolphin',
    'scientificName': 'Tursiops truncatus',
    'category': 'Mammal',
    'status': 'Least Concern',
    'habitat': 'Coastal and offshore waters',
    'diet': 'Fish, squid and crustaceans',
    'image':
        'https://images.unsplash.com/photo-1570481662006-a3a1374699e8?w=900',
    'description':
        'Bottlenose dolphins are intelligent marine mammals '
        'known for their social behaviour and communication.',
    'threats':
        'Fishing nets, water pollution, underwater '
        'noise and boat collisions.',
    'fact':
        'Dolphins use echolocation to locate objects '
        'and find food underwater.',
  },

  {
    'id': 'species3',
    'name': 'Whale Shark',
    'scientificName': 'Rhincodon typus',
    'category': 'Fish',
    'status': 'Endangered',
    'habitat': 'Warm tropical oceans',
    'diet': 'Plankton and small fish',
    'image': 'https://images.unsplash.com/photo-1560275619-4662e36fa65c?w=900',
    'description':
        'The whale shark is the largest living fish '
        'in the world. Despite its enormous size, '
        'it is a gentle filter feeder.',
    'threats':
        'Overfishing, vessel collisions and '
        'marine pollution.',
    'fact': 'Each whale shark has a unique pattern of spots.',
  },

  {
    'id': 'species4',
    'name': 'Clownfish',
    'scientificName': 'Amphiprion ocellaris',
    'category': 'Fish',
    'status': 'Least Concern',
    'habitat': 'Coral reefs and sea anemones',
    'diet': 'Algae and small invertebrates',
    'image': 'https://images.unsplash.com/photo-1546026423-cc4642628d2b?w=900',
    'description':
        'Clownfish are small colourful fish that '
        'live among the tentacles of sea anemones.',
    'threats':
        'Coral reef destruction, climate change '
        'and unsustainable aquarium collection.',
    'fact':
        'Clownfish have a protective mucus layer '
        'that helps them live among anemone tentacles.',
  },

  {
    'id': 'species5',
    'name': 'Blue Whale',
    'scientificName': 'Balaenoptera musculus',
    'category': 'Mammal',
    'status': 'Endangered',
    'habitat': 'Open oceans',
    'diet': 'Krill',
    'image':
        'https://images.unsplash.com/photo-1518399681705-1c1a55e5e883?w=900',
    'description':
        'The blue whale is the largest animal known '
        'to have lived on Earth.',
    'threats':
        'Ship collisions, underwater noise '
        'and climate change.',
    'fact':
        'An adult blue whale can grow to approximately '
        '30 metres in length.',
  },

  {
    'id': 'species6',
    'name': 'Elkhorn Coral',
    'scientificName': 'Acropora palmata',
    'category': 'Coral',
    'status': 'Critically Endangered',
    'habitat': 'Shallow Caribbean reefs',
    'diet': 'Plankton and nutrients from algae',
    'image':
        'https://images.unsplash.com/photo-1583212292454-1fe6229603b7?w=900',
    'description':
        'Elkhorn coral forms large branching structures '
        'that provide shelter for marine organisms.',
    'threats':
        'Coral bleaching, disease, storms '
        'and rising ocean temperatures.',
    'fact':
        'Corals are animals, even though they '
        'may look like plants.',
  },
];

// ==========================================
// QUIZ QUESTIONS
// ==========================================

final List<Map<String, dynamic>> quizQuestions = [
  {
    'question': 'Which SDG focuses on Life Below Water?',
    'options': ['SDG 10', 'SDG 12', 'SDG 14', 'SDG 15'],
    'answer': 2,
    'explanation': 'SDG 14 focuses on conserving oceans and marine resources.',
  },

  {
    'question': 'What is the largest animal on Earth?',
    'options': ['Great White Shark', 'Blue Whale', 'Elephant', 'Whale Shark'],
    'answer': 1,
    'explanation': 'The blue whale is the largest known animal on Earth.',
  },

  {
    'question': 'What are coral reefs mainly built by?',
    'options': ['Tiny animals called polyps', 'Seaweed', 'Sand', 'Plastic'],
    'answer': 0,
    'explanation': 'Hard coral polyps produce limestone skeletons.',
  },

  {
    'question': 'What can cause coral bleaching?',
    'options': [
      'Moonlight',
      'Clean water',
      'Small fish',
      'High ocean temperatures',
    ],
    'answer': 3,
    'explanation': 'Heat stress can cause corals to lose their algae.',
  },

  {
    'question': 'Which of these is a marine mammal?',
    'options': ['Clownfish', 'Dolphin', 'Shark', 'Octopus'],
    'answer': 1,
    'explanation': 'Dolphins breathe air and feed their young with milk.',
  },

  {
    'question': 'Which action helps reduce plastic pollution?',
    'options': [
      'Throwing rubbish into rivers',
      'Using more plastic bags',
      'Using reusable bottles',
      'Leaving rubbish on beaches',
    ],
    'answer': 2,
    'explanation': 'Reusable bottles reduce single-use plastic waste.',
  },

  {
    'question': 'What is the largest living fish?',
    'options': ['Whale Shark', 'Blue Whale', 'Dolphin', 'Clownfish'],
    'answer': 0,
    'explanation': 'Whale sharks are the largest living fish.',
  },

  {
    'question': 'How do dolphins locate objects underwater?',
    'options': ['Photosynthesis', 'Echolocation', 'Evaporation', 'Respiration'],
    'answer': 1,
    'explanation': 'Dolphins use sound waves and echoes to locate objects.',
  },

  {
    'question': 'What is overfishing?',
    'options': [
      'Protecting marine species',
      'Cleaning the ocean',
      'Growing coral reefs',
      'Catching fish faster than populations recover',
    ],
    'answer': 3,
    'explanation':
        'Overfishing reduces fish populations and disrupts ecosystems.',
  },

  {
    'question': 'Which activity supports marine conservation?',
    'options': [
      'Participating in beach cleanups',
      'Breaking coral reefs',
      'Dumping chemicals into rivers',
      'Collecting endangered turtles',
    ],
    'answer': 0,
    'explanation':
        'Beach cleanups help remove waste from coastal environments.',
  },
];

// ==========================================
// CONSERVATION ACTIVITIES
// ==========================================

final List<Map<String, dynamic>> activities = [
  {
    'id': 'activity1',
    'title': 'Beach Cleanup',
    'category': 'Environment',
    'points': 50,
    'duration': '30 minutes',
    'image':
        'https://images.unsplash.com/photo-1507525428034-b723cf961d3e?w=900',
    'description': 'Help keep beaches clean and protect marine animals.',
    'steps': [
      'Join a supervised beach cleanup.',
      'Wear gloves and suitable footwear.',
      'Collect ordinary litter safely.',
      'Avoid sharp or hazardous objects.',
      'Dispose of waste correctly.',
    ],
  },

  {
    'id': 'activity2',
    'title': 'Plastic-Free Day',
    'category': 'Lifestyle',
    'points': 30,
    'duration': '1 day',
    'image':
        'https://images.unsplash.com/photo-1530053969600-caed2596d242?w=900',
    'description': 'Reduce your daily use of single-use plastics.',
    'steps': [
      'Bring a reusable water bottle.',
      'Use reusable shopping bags.',
      'Avoid disposable plastic straws.',
      'Use reusable food containers.',
      'Record your plastic-free activities.',
    ],
  },

  {
    'id': 'activity3',
    'title': 'Save Water',
    'category': 'Lifestyle',
    'points': 20,
    'duration': '1 day',
    'image':
        'https://images.unsplash.com/photo-1518837695005-2083093ee35b?w=900',
    'description': 'Reduce unnecessary water consumption.',
    'steps': [
      'Turn off taps while brushing your teeth.',
      'Take shorter showers.',
      'Check for leaking taps.',
      'Reuse water where appropriate.',
    ],
  },

  {
    'id': 'activity4',
    'title': 'Spread Ocean Awareness',
    'category': 'Education',
    'points': 25,
    'duration': '15 minutes',
    'image': 'https://images.unsplash.com/photo-1544551763-46a013bb70d5?w=900',
    'description': 'Share marine conservation knowledge with others.',
    'steps': [
      'Complete one OceanLearn lesson.',
      'Choose an interesting marine fact.',
      'Share it with a friend or family member.',
      'Encourage them to protect the ocean.',
    ],
  },

  {
    'id': 'activity5',
    'title': 'Protect Coral Reefs',
    'category': 'Conservation',
    'points': 40,
    'duration': '20 minutes',
    'image':
        'https://images.unsplash.com/photo-1583212292454-1fe6229603b7?w=900',
    'description': 'Learn responsible behaviour around coral reefs.',
    'steps': [
      'Read the coral reef lesson.',
      'Identify three threats to coral reefs.',
      'Learn safe snorkelling practices.',
      'Share coral protection tips with others.',
    ],
  },
];

// ==========================================
// ACHIEVEMENTS
// ==========================================

final List<Map<String, dynamic>> achievements = [
  {
    'title': 'First Dive',
    'description': 'Earn your first 10 points.',
    'requiredPoints': 10,
    'icon': '🌊',
  },
  {
    'title': 'Ocean Explorer',
    'description': 'Earn 50 points.',
    'requiredPoints': 50,
    'icon': '🐠',
  },
  {
    'title': 'Marine Guardian',
    'description': 'Earn 100 points.',
    'requiredPoints': 100,
    'icon': '🐢',
  },
  {
    'title': 'Ocean Hero',
    'description': 'Earn 150 points.',
    'requiredPoints': 150,
    'icon': '🐬',
  },
  {
    'title': 'Ocean Master',
    'description': 'Earn 200 points.',
    'requiredPoints': 200,
    'icon': '🏆',
  },
];
