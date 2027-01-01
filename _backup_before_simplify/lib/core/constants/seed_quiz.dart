import '../../models/quiz_model.dart';

/// 55 interactive quiz questions across categories and Easy / Medium / Hard levels.
/// Includes all 10 original OceanLearn quiz questions.
final List<QuizQuestionModel> seedQuizQuestions = [
  // ── Original 10 & General / Marine Conservation ─────────────────────────
  const QuizQuestionModel(
    id: 'q1',
    question: 'Which SDG focuses on Life Below Water?',
    options: ['SDG 10', 'SDG 12', 'SDG 14', 'SDG 15'],
    answerIndex: 2,
    explanation:
        'SDG 14 focuses on conserving oceans, seas, and marine resources.',
    category: 'Marine Conservation',
    difficulty: 'Easy',
  ),
  const QuizQuestionModel(
    id: 'q2',
    question: 'What is the largest animal known to have lived on Earth?',
    options: [
      'Great White Shark',
      'Blue Whale',
      'African Elephant',
      'Whale Shark',
    ],
    answerIndex: 1,
    explanation: 'The blue whale can reach roughly 30 metres in length.',
    category: 'Marine Ecosystems',
    difficulty: 'Easy',
  ),
  const QuizQuestionModel(
    id: 'q3',
    question: 'What are coral reefs mainly built by?',
    options: [
      'Tiny animals called polyps',
      'Seaweed',
      'Volcanic sand',
      'Drifting plastic',
    ],
    answerIndex: 0,
    explanation:
        'Hard coral polyps secrete calcium carbonate skeletons over centuries.',
    category: 'Coral Reefs',
    difficulty: 'Easy',
  ),
  const QuizQuestionModel(
    id: 'q4',
    question: 'What is a primary cause of coral bleaching?',
    options: [
      'Moonlight',
      'Clean water',
      'Small reef fish',
      'Abnormally high ocean temperatures',
    ],
    answerIndex: 3,
    explanation:
        'Heat stress causes corals to expel their symbiotic algae and turn white.',
    category: 'Coral Reefs',
    difficulty: 'Easy',
  ),
  const QuizQuestionModel(
    id: 'q5',
    question: 'Which of these is a marine mammal?',
    options: [
      'Clownfish',
      'Bottlenose Dolphin',
      'Blacktip Reef Shark',
      'Octopus',
    ],
    answerIndex: 1,
    explanation:
        'Dolphins breathe air with lungs and nurse their young with milk.',
    category: 'Marine Ecosystems',
    difficulty: 'Easy',
  ),
  const QuizQuestionModel(
    id: 'q6',
    question:
        'Which everyday action best helps reduce ocean plastic pollution?',
    options: [
      'Throwing rubbish into rivers',
      'Using extra plastic bags',
      'Carrying reusable water bottles',
      'Leaving snacks on beaches',
    ],
    answerIndex: 2,
    explanation:
        'Reusable bottles reduce the single-use plastic waste entering waterways.',
    category: 'Ocean Pollution',
    difficulty: 'Easy',
  ),
  const QuizQuestionModel(
    id: 'q7',
    question: 'What is the largest living fish in the world?',
    options: ['Whale Shark', 'Blue Whale', 'Dolphin', 'Clownfish'],
    answerIndex: 0,
    explanation:
        'Whale sharks are the largest living fish; blue whales are mammals.',
    category: 'Malaysian Marine Life',
    difficulty: 'Easy',
  ),
  const QuizQuestionModel(
    id: 'q8',
    question: 'How do dolphins locate objects and prey underwater?',
    options: ['Photosynthesis', 'Echolocation', 'Evaporation', 'Respiration'],
    answerIndex: 1,
    explanation:
        'Dolphins emit clicking sound waves and interpret the returning echoes.',
    category: 'Marine Ecosystems',
    difficulty: 'Easy',
  ),
  const QuizQuestionModel(
    id: 'q9',
    question: 'What is overfishing?',
    options: [
      'Protecting endangered marine species',
      'Cleaning rubbish from reefs',
      'Growing coral nurseries',
      'Catching fish faster than populations can recover',
    ],
    answerIndex: 3,
    explanation:
        'Overfishing depletes stocks and destabilises marine food webs.',
    category: 'Marine Conservation',
    difficulty: 'Easy',
  ),
  const QuizQuestionModel(
    id: 'q10',
    question: 'Which activity actively supports marine conservation?',
    options: [
      'Participating in beach cleanups',
      'Standing on coral reefs',
      'Pouring chemicals into drains',
      'Buying turtle eggs',
    ],
    answerIndex: 0,
    explanation:
        'Beach cleanups remove harmful debris before tides wash it offshore.',
    category: 'Marine Conservation',
    difficulty: 'Easy',
  ),

  // ── Marine Ecosystems (11–20) ───────────────────────────────────────────
  const QuizQuestionModel(
    id: 'q11',
    question:
        'Approximately what percentage of Earth’s surface is covered by oceans?',
    options: ['35%', '52%', '71%', '90%'],
    answerIndex: 2,
    explanation: 'Oceans cover about 71% of Earth’s surface.',
    category: 'Marine Ecosystems',
    difficulty: 'Easy',
  ),
  const QuizQuestionModel(
    id: 'q12',
    question:
        'Which microscopic organisms generate roughly half of Earth’s oxygen?',
    options: ['Phytoplankton', 'Sea stars', 'Barnacles', 'Tube worms'],
    answerIndex: 0,
    explanation:
        'Marine phytoplankton perform photosynthesis at vast global scale.',
    category: 'Marine Ecosystems',
    difficulty: 'Medium',
  ),
  const QuizQuestionModel(
    id: 'q13',
    question: 'What is "blue carbon"?',
    options: [
      'Carbon dioxide inside plastic bottles',
      'Carbon stored by coastal ecosystems like mangroves and seagrasses',
      'Dark ink produced by octopuses',
      'Fuel used by cargo ships',
    ],
    answerIndex: 1,
    explanation:
        'Mangroves, seagrasses, and salt marshes lock large amounts of carbon in sediments.',
    category: 'Marine Ecosystems',
    difficulty: 'Medium',
  ),
  const QuizQuestionModel(
    id: 'q14',
    question: 'Which marine mammal is strictly herbivorous?',
    options: ['Orca', 'Bottlenose dolphin', 'Dugong', 'Blue whale'],
    answerIndex: 2,
    explanation: 'Dugongs feed exclusively on coastal seagrass meadows.',
    category: 'Marine Ecosystems',
    difficulty: 'Medium',
  ),
  const QuizQuestionModel(
    id: 'q15',
    question: 'What happens during ocean acidification?',
    options: [
      'Ocean pH drops as seawater absorbs atmospheric CO₂',
      'Water turns into freshwater',
      'Sea levels rapidly fall',
      'Coral skeletons grow thicker overnight',
    ],
    answerIndex: 0,
    explanation:
        'Dissolved CO₂ forms carbonic acid, making it harder for shells and corals to form.',
    category: 'Marine Ecosystems',
    difficulty: 'Hard',
  ),
  const QuizQuestionModel(
    id: 'q16',
    question: 'How many hearts does an octopus have?',
    options: ['One', 'Two', 'Three', 'Four'],
    answerIndex: 2,
    explanation:
        'Two branchial hearts pump blood through the gills, and one pumps it to the body.',
    category: 'Marine Ecosystems',
    difficulty: 'Medium',
  ),
  const QuizQuestionModel(
    id: 'q17',
    question:
        'Which animal is famous for males carrying fertilized eggs in a brood pouch?',
    options: ['Lionfish', 'Seahorse', 'Parrotfish', 'Sea urchin'],
    answerIndex: 1,
    explanation:
        'Male seahorses shelter eggs in their pouch until baby fry emerge.',
    category: 'Marine Ecosystems',
    difficulty: 'Easy',
  ),
  const QuizQuestionModel(
    id: 'q18',
    question:
        'Roughly what share of excess global heat from greenhouse gases has the ocean absorbed?',
    options: ['10%', '30%', '60%', 'Over 90%'],
    answerIndex: 3,
    explanation:
        'The ocean acts as Earth’s primary heat buffer, absorbing over 90% of excess heat.',
    category: 'Marine Ecosystems',
    difficulty: 'Hard',
  ),
  const QuizQuestionModel(
    id: 'q19',
    question: 'Why do mangrove roots help coastal fisheries?',
    options: [
      'They freeze seawater',
      'They provide calm nurseries protecting juvenile fish and prawns',
      'They repel all plankton',
      'They increase storm wave height',
    ],
    answerIndex: 1,
    explanation:
        'Tangled mangrove prop roots shelter young fish from large predators.',
    category: 'Marine Ecosystems',
    difficulty: 'Easy',
  ),
  const QuizQuestionModel(
    id: 'q20',
    question:
        'Which chemical ion do corals and clams need less of when seawater acidifies?',
    options: ['Carbonate ions', 'Chloride ions', 'Helium ions', 'Sodium ions'],
    answerIndex: 0,
    explanation:
        'Lower pH reduces available carbonate ions needed to build calcium carbonate.',
    category: 'Marine Ecosystems',
    difficulty: 'Hard',
  ),

  // ── Coral Reefs (21–30) ─────────────────────────────────────────────────
  const QuizQuestionModel(
    id: 'q21',
    question:
        'What are the microscopic algae living inside coral polyps called?',
    options: ['Kelp', 'Zooxanthellae', 'Sea lettuce', 'Moss'],
    answerIndex: 1,
    explanation:
        'Zooxanthellae photosynthesize and supply corals with vital nutrients and colour.',
    category: 'Coral Reefs',
    difficulty: 'Medium',
  ),
  const QuizQuestionModel(
    id: 'q22',
    question:
        'Roughly what percentage of marine species depend on coral reefs?',
    options: ['1%', '5%', '25%', '90%'],
    answerIndex: 2,
    explanation:
        'Coral reefs cover under 1% of the seafloor yet shelter about 25% of marine life.',
    category: 'Coral Reefs',
    difficulty: 'Medium',
  ),
  const QuizQuestionModel(
    id: 'q23',
    question:
        'By up to how much can healthy coral reefs reduce incoming wave energy?',
    options: ['10%', '35%', '60%', 'Up to 97%'],
    answerIndex: 3,
    explanation:
        'Complex reef structures absorb wave energy and protect coastlines from erosion.',
    category: 'Coral Reefs',
    difficulty: 'Hard',
  ),
  const QuizQuestionModel(
    id: 'q24',
    question:
        'Which reef fish helps produce white beach sand while grazing algae?',
    options: ['Parrotfish', 'Lionfish', 'Whale shark', 'Tuna'],
    answerIndex: 0,
    explanation:
        'Parrotfish scrape algae and rock with beak-like teeth, excreting fine coral sand.',
    category: 'Coral Reefs',
    difficulty: 'Medium',
  ),
  const QuizQuestionModel(
    id: 'q25',
    question: 'Are bleached corals always immediately dead?',
    options: [
      'Yes, they die within seconds',
      'No, they can recover if water cools and stays clean quickly',
      'They turn into sand immediately',
      'They swim away',
    ],
    answerIndex: 1,
    explanation:
        'Bleached corals are stressed and starved, but can regain algae if heat stress eases.',
    category: 'Coral Reefs',
    difficulty: 'Medium',
  ),
  const QuizQuestionModel(
    id: 'q26',
    question: 'What mineral forms the hard skeleton of reef-building corals?',
    options: ['Quartz', 'Iron oxide', 'Calcium carbonate', 'Sodium chloride'],
    answerIndex: 2,
    explanation: 'Polyps secrete calcium carbonate limestone skeletons.',
    category: 'Coral Reefs',
    difficulty: 'Hard',
  ),
  const QuizQuestionModel(
    id: 'q27',
    question: 'What protects clownfish from sea anemone stings?',
    options: [
      'Heavy scales',
      'A protective mucus layer',
      'Shell armour',
      'Fast swimming only',
    ],
    answerIndex: 1,
    explanation:
        'Special surface mucus prevents host anemone stinging cells from firing.',
    category: 'Coral Reefs',
    difficulty: 'Easy',
  ),
  const QuizQuestionModel(
    id: 'q28',
    question:
        'Which fish is a rare predator of destructive crown-of-thorns starfish?',
    options: ['Clownfish', 'Seahorse', 'Napoleon wrasse', 'Sardine'],
    answerIndex: 2,
    explanation:
        'Napoleon (humphead) wrasse help control crown-of-thorns starfish outbreaks.',
    category: 'Coral Reefs',
    difficulty: 'Hard',
  ),
  const QuizQuestionModel(
    id: 'q29',
    question: 'What should snorkellers always avoid doing near coral reefs?',
    options: [
      'Floating calmly horizontally',
      'Standing on or touching corals',
      'Observing fish from a respectful distance',
      'Using reef-safe mineral sunscreen',
    ],
    answerIndex: 1,
    explanation:
        'Even light contact damages fragile coral tissue and opens it to infection.',
    category: 'Coral Reefs',
    difficulty: 'Easy',
  ),
  const QuizQuestionModel(
    id: 'q30',
    question: 'How does the Hawksbill turtle help keep coral reefs healthy?',
    options: [
      'By breaking branching corals',
      'By grazing sea sponges that compete with corals for space',
      'By eating parrotfish',
      'By stirring deep sand over reefs',
    ],
    answerIndex: 1,
    explanation:
        'Controlling fast-growing sponges helps corals colonize sunlit reef rock.',
    category: 'Coral Reefs',
    difficulty: 'Medium',
  ),

  // ── Ocean Pollution (31–39) ─────────────────────────────────────────────
  const QuizQuestionModel(
    id: 'q31',
    question: 'Plastic pieces smaller than 5 millimetres are known as:',
    options: ['Bioplastics', 'Microplastics', 'Algal blooms', 'Kelp spores'],
    answerIndex: 1,
    explanation:
        'Microplastics come from degraded litter, synthetic laundry fibres, and microbeads.',
    category: 'Ocean Pollution',
    difficulty: 'Easy',
  ),
  const QuizQuestionModel(
    id: 'q32',
    question: 'Why are floating plastic bags especially deadly to sea turtles?',
    options: [
      'They look like jellyfish underwater',
      'They freeze the ocean surface',
      'They attract whales',
      'They dissolve coral rock',
    ],
    answerIndex: 0,
    explanation:
        'Sea turtles frequently mistake clear floating bags for jellyfish prey.',
    category: 'Ocean Pollution',
    difficulty: 'Easy',
  ),
  const QuizQuestionModel(
    id: 'q33',
    question: 'What are "ghost nets"?',
    options: [
      'Invisible plankton nets used by scientists',
      'Abandoned or lost fishing nets that keep trapping marine life',
      'Biodegradable coconut fibre mats',
      'Safety barriers for swimmers',
    ],
    answerIndex: 1,
    explanation:
        'Discarded fishing gear drifts and entangles turtles, dolphins, and fish for years.',
    category: 'Ocean Pollution',
    difficulty: 'Medium',
  ),
  const QuizQuestionModel(
    id: 'q34',
    question: 'Excess fertilizer runoff from farms can trigger:',
    options: [
      'Algal blooms and low-oxygen dead zones',
      'Cleaner coral water',
      'Lower ocean temperatures',
      'Instant glacier growth',
    ],
    answerIndex: 0,
    explanation:
        'Nutrient overload sparks algae booms; decomposition consumes dissolved oxygen.',
    category: 'Ocean Pollution',
    difficulty: 'Medium',
  ),
  const QuizQuestionModel(
    id: 'q35',
    question:
        'How do most land-based plastics travel from inland cities to the sea?',
    options: [
      'Through rivers and storm drains',
      'Underground lava',
      'Mountain snowfall',
      'Evaporation',
    ],
    answerIndex: 0,
    explanation:
        'Stormwater drains carry roadside litter directly into streams, rivers, and coasts.',
    category: 'Ocean Pollution',
    difficulty: 'Easy',
  ),
  const QuizQuestionModel(
    id: 'q36',
    question:
        'Which item releases tiny synthetic microfibres during household washing?',
    options: [
      'Cotton towel',
      'Polyester fleece jacket',
      'Wooden spoon',
      'Glass bottle',
    ],
    answerIndex: 1,
    explanation:
        'Synthetic textiles like polyester shed microscopic plastic fibres in laundry water.',
    category: 'Ocean Pollution',
    difficulty: 'Hard',
  ),
  const QuizQuestionModel(
    id: 'q37',
    question:
        'Which sunscreen type is generally considered gentler on coral reefs?',
    options: [
      'Oxybenzone-heavy spray',
      'Non-nano zinc oxide mineral sunscreen',
      'Petroleum jelly',
      'Oil-based tanning lotion',
    ],
    answerIndex: 1,
    explanation:
        'Reef-safe mineral sunscreens avoid harsh chemical UV filters linked to coral stress.',
    category: 'Ocean Pollution',
    difficulty: 'Medium',
  ),
  const QuizQuestionModel(
    id: 'q38',
    question:
        'What term describes chemical toxins increasing in concentration up a food chain?',
    options: [
      'Evaporation',
      'Biomagnification',
      'Echolocation',
      'Desalination',
    ],
    answerIndex: 1,
    explanation:
        'Top predators accumulate higher concentrations of persistent pollutants from prey.',
    category: 'Ocean Pollution',
    difficulty: 'Hard',
  ),
  const QuizQuestionModel(
    id: 'q39',
    question:
        'What happens to plastic debris exposed to sunlight and waves over time?',
    options: [
      'It vanishes harmlessly in a week',
      'It fragments into smaller microplastics',
      'It turns into nutritious algae',
      'It becomes calcium carbonate',
    ],
    answerIndex: 1,
    explanation: 'Conventional plastics fragment rather than fully biodegrade.',
    category: 'Ocean Pollution',
    difficulty: 'Easy',
  ),

  // ── Marine Conservation (40–47) ─────────────────────────────────────────
  const QuizQuestionModel(
    id: 'q40',
    question: 'What is the global "30 by 30" ocean conservation target?',
    options: [
      'Build 30 new harbours by 2030',
      'Protect 30% of ocean areas by 2030',
      'Reduce fish catches to 30 fish per town',
      'Plant 30 trees per beach',
    ],
    answerIndex: 1,
    explanation:
        'The Kunming-Montreal Global Biodiversity Framework sets a 30% protection goal.',
    category: 'Marine Conservation',
    difficulty: 'Hard',
  ),
  const QuizQuestionModel(
    id: 'q41',
    question:
        'What is accidental capture of non-target animals in fishing nets called?',
    options: ['Aquaculture', 'Bycatch', 'Spillover', 'Bleaching'],
    answerIndex: 1,
    explanation:
        'Bycatch harms turtles, dolphins, sharks, and juvenile fish unintentionally.',
    category: 'Marine Conservation',
    difficulty: 'Medium',
  ),
  const QuizQuestionModel(
    id: 'q42',
    question:
        'What is the "spillover effect" inside a Marine Protected Area (MPA)?',
    options: [
      'Oil leaking from boats',
      'Thriving fish populations moving outward to replenish nearby fisheries',
      'Plastic washing out of rivers',
      'Seaweed drying on beaches',
    ],
    answerIndex: 1,
    explanation:
        'Well-protected zones allow fish to grow larger and boost surrounding catches.',
    category: 'Marine Conservation',
    difficulty: 'Hard',
  ),
  const QuizQuestionModel(
    id: 'q43',
    question: 'Why do Turtle Excluder Devices (TEDs) help conservation?',
    options: [
      'They brighten night beaches',
      'They let trapped turtles escape safely from trawl nets',
      'They attract turtles to fishing boats',
      'They feed turtles jellyfish',
    ],
    answerIndex: 1,
    explanation:
        'TED escape hatches dramatically reduce drowning of turtles in shrimp trawls.',
    category: 'Marine Conservation',
    difficulty: 'Medium',
  ),
  const QuizQuestionModel(
    id: 'q44',
    question:
        'Which independent certification label indicates sustainable wild-caught seafood?',
    options: ['MSC', 'HTTP', 'PDF', 'GPS'],
    answerIndex: 0,
    explanation:
        'The Marine Stewardship Council (MSC) certifies well-managed wild fisheries.',
    category: 'Marine Conservation',
    difficulty: 'Medium',
  ),
  const QuizQuestionModel(
    id: 'q45',
    question:
        'How does artificial beachfront lighting affect sea turtle hatchlings?',
    options: [
      'It helps them swim faster',
      'It disorients them away from the moonlit ocean',
      'It cools their eggs',
      'It scares away all crabs permanently',
    ],
    answerIndex: 1,
    explanation:
        'Hatchlings naturally crawl toward the brightest horizon—the moonlit sea.',
    category: 'Marine Conservation',
    difficulty: 'Medium',
  ),
  const QuizQuestionModel(
    id: 'q46',
    question:
        'What is the benefit of dive boats using mooring buoys instead of anchors?',
    options: [
      'Faster fuel burn',
      'Prevents heavy anchors from crushing coral reefs',
      'Attracts sharks',
      'Lowers water clarity',
    ],
    answerIndex: 1,
    explanation:
        'Permanent moorings eliminate repeated anchor chain destruction.',
    category: 'Marine Conservation',
    difficulty: 'Easy',
  ),
  const QuizQuestionModel(
    id: 'q47',
    question:
        'Which international treaty restricts global trade in endangered species like hawksbill turtles?',
    options: ['FIFA', 'CITES', 'UNESCO Sports', 'WTO Textiles'],
    answerIndex: 1,
    explanation:
        'CITES regulates and bans international trade in threatened wildlife.',
    category: 'Marine Conservation',
    difficulty: 'Hard',
  ),

  // ── Malaysian Marine Life (48–55) ───────────────────────────────────────
  const QuizQuestionModel(
    id: 'q48',
    question: 'Which biodiversity-rich marine region includes eastern Sabah?',
    options: [
      'The Coral Triangle',
      'The Arctic Circle',
      'The Dead Sea',
      'The Baltic Basin',
    ],
    answerIndex: 0,
    explanation:
        'Eastern Sabah sits within the Coral Triangle, holding unmatched coral diversity.',
    category: 'Malaysian Marine Life',
    difficulty: 'Easy',
  ),
  const QuizQuestionModel(
    id: 'q49',
    question:
        'Which Malaysian mangrove forest in Perak has been sustainably managed since 1902?',
    options: [
      'Matang Mangrove Forest Reserve',
      'Taman Negara',
      'Cameron Highlands',
      'Mount Kinabalu',
    ],
    answerIndex: 0,
    explanation:
        'Matang Mangrove Forest Reserve is a world-renowned example of mangrove management.',
    category: 'Malaysian Marine Life',
    difficulty: 'Medium',
  ),
  const QuizQuestionModel(
    id: 'q50',
    question:
        'What is the IUCN Red List conservation status of the Hawksbill Turtle?',
    options: [
      'Least Concern',
      'Near Threatened',
      'Critically Endangered',
      'Data Deficient',
    ],
    answerIndex: 2,
    explanation:
        'Hawksbill turtles face severe global pressures and are Critically Endangered.',
    category: 'Malaysian Marine Life',
    difficulty: 'Medium',
  ),
  const QuizQuestionModel(
    id: 'q51',
    question:
        'Which giant Sabah marine park spans nearly 900,000 hectares of diverse ocean habitats?',
    options: [
      'Tun Mustapha Park',
      'Kuala Lumpur Bird Park',
      'Putrajaya Lake',
      'Langkawi Sky Bridge',
    ],
    answerIndex: 0,
    explanation:
        'Tun Mustapha Park in northern Sabah protects reefs, mangroves, and sea turtles.',
    category: 'Malaysian Marine Life',
    difficulty: 'Hard',
  ),
  const QuizQuestionModel(
    id: 'q52',
    question:
        'What determines whether sea turtle hatchlings develop into males or females?',
    options: [
      'Wave height',
      'Sand temperature in the nest',
      'Moon phase',
      'Salinity of rain',
    ],
    answerIndex: 1,
    explanation: 'Warmer nest sand tends to produce more female hatchlings.',
    category: 'Malaysian Marine Life',
    difficulty: 'Medium',
  ),
  const QuizQuestionModel(
    id: 'q53',
    question:
        'Which iconic Malaysian reef organism acts as a natural seawater bio-filter?',
    options: [
      'Giant Clam (Tridacna gigas)',
      'Plastic bottle',
      'Iron anchor',
      'Speedboat propeller',
    ],
    answerIndex: 0,
    explanation:
        'Giant clams filter suspended particles while hosting symbiotic algae.',
    category: 'Malaysian Marine Life',
    difficulty: 'Easy',
  ),
  const QuizQuestionModel(
    id: 'q54',
    question:
        'Which Malaysian island off Terengganu historically hosted famous Leatherback nesting beaches?',
    options: [
      'Rantau Abang',
      'Penang Hill',
      'Genting Highlands',
      'Fraser’s Hill',
    ],
    answerIndex: 0,
    explanation:
        'Rantau Abang in Terengganu was once globally famous for leatherback turtle nesting.',
    category: 'Malaysian Marine Life',
    difficulty: 'Hard',
  ),
  const QuizQuestionModel(
    id: 'q55',
    question:
        'Which shark species is commonly spotted patrolling shallow reefs in Borneo and is classified Vulnerable?',
    options: ['Blacktip Reef Shark', 'Whale', 'Dugong', 'Blue Tang'],
    answerIndex: 0,
    explanation:
        'Blacktip reef sharks keep reef ecosystems balanced and are Vulnerable on IUCN.',
    category: 'Malaysian Marine Life',
    difficulty: 'Easy',
  ),
];
