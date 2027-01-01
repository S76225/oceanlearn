import '../../models/challenge_model.dart';

/// 10 real-world conservation challenges supporting SDG 14.
/// Preserves the original 5 activities and expands to 10.
final List<ChallengeModel> seedChallenges = [
  const ChallengeModel(
    id: 'activity1',
    title: 'Beach Cleanup',
    category: 'Environment',
    difficulty: 'Medium',
    duration: '1–2 hours',
    points: 50,
    imageUrl:
        'https://images.unsplash.com/photo-1507525428034-b723cf961d3e?w=900',
    description:
        'Remove coastal litter safely before tides carry harmful plastics into marine habitats.',
    environmentalBenefits:
        'Prevents entanglement and plastic ingestion by sea turtles, seabirds, and reef fish.',
    steps: [
      'Join a supervised beach, river, or lakeside cleanup.',
      'Wear protective gloves and closed footwear.',
      'Collect ordinary litter such as bottles, wrappers, and caps safely.',
      'Avoid touching sharp glass, needles, or hazardous items.',
      'Sort recyclables where facilities exist and dispose of waste properly.',
      'Snap a photo of your collected bag and submit for admin review.',
    ],
  ),
  const ChallengeModel(
    id: 'activity2',
    title: 'Plastic-Free Day',
    category: 'Lifestyle',
    difficulty: 'Easy',
    duration: '1 day',
    points: 30,
    imageUrl:
        'https://images.unsplash.com/photo-1530053969600-caed2596d242?w=900',
    description:
        'Spend one full day refusing single-use plastic bags, straws, cups, and takeaway cutlery.',
    environmentalBenefits:
        'Reduces disposable plastic production and stops lightweight packaging from entering waterways.',
    steps: [
      'Pack a reusable bottle and food container before leaving home.',
      'Carry a cloth tote bag for errands.',
      'Order drinks without plastic straws.',
      'Avoid individually wrapped snacks where alternatives exist.',
      'Upload a photo of your reusable kit and reflect on what was easiest or hardest.',
    ],
  ),
  const ChallengeModel(
    id: 'activity3',
    title: 'Save Water',
    category: 'Lifestyle',
    difficulty: 'Easy',
    duration: '1 day',
    points: 20,
    imageUrl:
        'https://images.unsplash.com/photo-1518837695005-2083093ee35b?w=900',
    description:
        'Cut unnecessary freshwater consumption to ease strain on river basins flowing to the sea.',
    environmentalBenefits:
        'Lowers wastewater discharge and conserves energy used to pump and treat municipal water.',
    steps: [
      'Turn off the tap while brushing your teeth and soaping hands.',
      'Limit showers to around 5 minutes.',
      'Check household taps and toilets for drips.',
      'Reuse rinse water from washing vegetables to water plants.',
      'Submit a brief note or photo evidence of your water-saving step.',
    ],
  ),
  const ChallengeModel(
    id: 'challenge_own_bottle',
    title: 'Bring Your Own Bottle',
    category: 'Lifestyle',
    difficulty: 'Easy',
    duration: '3 days',
    points: 20,
    imageUrl:
        'https://images.unsplash.com/photo-1505118380757-91f5f5632de0?w=900',
    description:
        'Refill a reusable tumbler or bottle across campus or work for three consecutive days.',
    environmentalBenefits:
        'Each student carrying a bottle avoids hundreds of disposable PET bottles every year.',
    steps: [
      'Choose a durable stainless steel or BPA-free reusable bottle.',
      'Use campus or public water dispensers instead of buying bottled drinks.',
      'Track how many disposable bottles you skipped in Eco Impact Tracker.',
      'Share a photo of your bottle at a refill station.',
    ],
  ),
  const ChallengeModel(
    id: 'challenge_reduce_bags',
    title: 'Reduce Plastic Bags',
    category: 'Lifestyle',
    difficulty: 'Easy',
    duration: '3 days',
    points: 20,
    imageUrl:
        'https://images.unsplash.com/photo-1523906834658-6e24ef2386f9?w=900',
    description:
        'Say no to disposable shopping bags on every grocery or convenience store visit.',
    environmentalBenefits:
        'Plastic bags mimic jellyfish underwater and remain one of the biggest choking hazards for turtles.',
    steps: [
      'Keep a foldable reusable bag in your backpack or car.',
      'Politely decline plastic carrier bags at checkout.',
      'Use loose produce bags or carry small single items by hand.',
      'Submit photo proof of your reusable shopping haul.',
    ],
  ),
  const ChallengeModel(
    id: 'challenge_recycle_waste',
    title: 'Recycle Household Waste',
    category: 'Environment',
    difficulty: 'Easy',
    duration: '1 hour',
    points: 25,
    imageUrl:
        'https://images.unsplash.com/photo-1532996122724-e3c354a0b15b?w=900',
    description:
        'Separate clean paper, glass, aluminium cans, and recyclable plastics at home or your hostel.',
    environmentalBenefits:
        'Keeps valuable materials in circulation and reduces landfill leachate entering rivers.',
    steps: [
      'Rinse empty bottles, cans, and food tins so recyclables stay clean.',
      'Group items into paper, plastic, metal, and glass.',
      'Bring them to your campus or neighbourhood recycling bin.',
      'Photograph the sorted items at the recycling drop-off point.',
    ],
  ),
  const ChallengeModel(
    id: 'activity4',
    title: 'Spread Ocean Awareness',
    category: 'Education',
    difficulty: 'Easy',
    duration: '15–30 minutes',
    points: 25,
    imageUrl: 'https://images.unsplash.com/photo-1544551763-46a013bb70d5?w=900',
    description:
        'Educate friends, classmates, or family using verified facts from OceanLearn.',
    environmentalBenefits:
        'Inspires collective behavioural change beyond one individual.',
    steps: [
      'Complete at least one OceanLearn lesson.',
      'Pick one key marine conservation fact or Malaysian species.',
      'Create a concise poster, slide, or social media story sharing it.',
      'Upload a screenshot or photo of your awareness effort.',
    ],
  ),
  const ChallengeModel(
    id: 'challenge_seafood',
    title: 'Sustainable Seafood Awareness',
    category: 'Conservation',
    difficulty: 'Medium',
    duration: '30 minutes',
    points: 30,
    imageUrl: 'https://images.unsplash.com/photo-1546026423-cc4642628d2b?w=900',
    description:
        'Research the seafood you regularly eat and pledge to avoid threatened species.',
    environmentalBenefits:
        'Reduces market demand for overfished reef fish, sharks, and destructive trawling.',
    steps: [
      'Read the "Choosing Sustainable Seafood" lesson.',
      'Check a reliable seafood guide (such as WWF-Malaysia or MSC).',
      'Identify two sustainable swaps and two species to avoid.',
      'Write a short reflection and upload your notes or guide photo.',
    ],
  ),
  const ChallengeModel(
    id: 'activity5',
    title: 'Protect Coral Reefs',
    category: 'Conservation',
    difficulty: 'Medium',
    duration: '30 minutes',
    points: 40,
    imageUrl:
        'https://images.unsplash.com/photo-1583212292454-1fe6229603b7?w=900',
    description:
        'Learn and share reef-safe snorkelling and coastal protection habits.',
    environmentalBenefits:
        'Prevents direct physical damage and chemical stress to fragile coral reef colonies.',
    steps: [
      'Complete both Coral Reefs lessons in OceanLearn.',
      'List three threats facing Malaysian coral reefs.',
      'Write a personal Reef-Safe Pledge for future beach trips.',
      'Submit your pledge card photo and reflection.',
    ],
  ),
  const ChallengeModel(
    id: 'challenge_seven_day',
    title: 'Seven-Day Ocean Challenge',
    category: 'Conservation',
    difficulty: 'Hard',
    duration: '7 days',
    points: 60,
    imageUrl: 'https://images.unsplash.com/photo-1559827260-dc66d52bef19?w=900',
    description:
        'Commit to one measurable ocean-friendly habit every day for an entire week.',
    environmentalBenefits:
        'Builds lasting eco-habits across plastics, water conservation, energy, and advocacy.',
    steps: [
      'Day 1: Carry a reusable water bottle.',
      'Day 2: Zero disposable plastic bags.',
      'Day 3: Take a 5-minute water-saving shower.',
      'Day 4: Complete a lesson & quiz in OceanLearn.',
      'Day 5: Sort household recyclables.',
      'Day 6: Share a Malaysian marine species fact.',
      'Day 7: Reflect on your week and submit a collage photo of your actions.',
    ],
  ),
];

/// Daily rotating ocean facts (automatically picked by day-of-year).
const List<String> dailyOceanFacts = [
  'The ocean produces more than half of Earth’s oxygen—mostly from microscopic phytoplankton drifting in sunlit surface waters.',
  'Coral reefs occupy less than 1% of the ocean floor yet shelter approximately 25% of all known marine species.',
  'Eastern Sabah sits in the Coral Triangle, home to over 75% of the world’s known coral species.',
  'Every whale shark carries a unique white spot pattern behind its gills—scientists identify individuals like fingerprints.',
  'A single mature Hawksbill turtle helps keep coral reefs healthy by eating sea sponges that would otherwise smother corals.',
  'Mangrove forests in Matang, Perak act as natural flood shields and nurseries for young fish and prawns.',
  'Octopuses have three hearts and blue copper-based blood that transports oxygen efficiently in cool water.',
  'Giant clams filter coastal seawater and can live for more than 100 years in healthy tropical reefs.',
  'Warmer nesting beach sand causes more sea turtle hatchlings to develop as females.',
  'Parrotfish scrape algae off coral reefs and excrete fine white sand that helps form tropical beaches.',
  'The ocean has absorbed over 90% of the excess heat trapped by human greenhouse gas emissions.',
  'Bottlenose dolphins use signature whistles much like personal names to identify one another in murky water.',
  'Dugongs are the only strictly herbivorous marine mammals and can eat over 30 kg of seagrass a day.',
  'Healthy coral reefs can reduce up to 97% of wave energy before it reaches vulnerable coastal towns.',
];

/// Returns today's deterministic daily ocean fact based on calendar day-of-year.
String getDailyOceanFact([DateTime? now]) {
  final date = now ?? DateTime.now();
  final dayOfYear = date.difference(DateTime(date.year, 1, 1)).inDays;
  return dailyOceanFacts[dayOfYear.abs() % dailyOceanFacts.length];
}
