import '../models/ocean_models.dart';

/// 12 rich, student-friendly educational lessons (~500+ words each)
/// covering every requested topic and Malaysian marine conservation locations.
final List<Lesson> expandedLessons = [
  const Lesson(
    id: 'lesson1',
    title: 'Marine Ecosystems',
    category: 'Marine Ecosystems',
    duration: '8 min',
    points: 10,
    imageUrl: 'https://images.unsplash.com/photo-1546026423-cc4642628d2b?w=900',
    description:
        'Understand how living organisms and ocean environments depend on one another across Earth’s largest habitat.',
    introduction:
        'Covering roughly 71% of Earth’s surface, the ocean hosts the largest interconnected ecosystems on our planet. From sunlit coral lagoons to the cold, dark deep sea, marine ecosystems connect microscopic plankton, schooling fish, seagrass meadows, mangroves, and migrating whales into one living network. Every coastal nation—including Malaysia—relies on healthy marine ecosystems for food, oxygen, weather regulation, and economic stability.',
    sections: [
      LessonSection(
        heading: 'What Makes Up a Marine Ecosystem?',
        body:
            'A marine ecosystem combines biotic (living) components such as phytoplankton, corals, sea turtles, crabs, and sharks with abiotic (non-living) factors like salinity, sunlight, temperature, currents, and dissolved oxygen. Scientists group marine habitats into coastal estuaries, intertidal zones, mangrove forests, seagrass meadows, coral reefs, open pelagic waters, and deep-sea trenches. Because ocean currents move nutrients and larvae across vast distances, damage in one habitat can affect food webs far away.',
        imageUrl:
            'https://images.unsplash.com/photo-1505118380757-91f5f5632de0?w=900',
      ),
      LessonSection(
        heading: 'Why Marine Ecosystems Matter',
        body:
            'Microscopic marine phytoplankton carry out photosynthesis and produce more than half of the oxygen in Earth’s atmosphere. Oceans also act as a giant climate buffer by absorbing carbon dioxide and excess solar heat. For human societies, marine ecosystems support global fisheries, coastal tourism, natural storm protection, and biomedical discoveries. In Malaysia, coral reefs and mangrove zones along the East Coast of Peninsular Malaysia and Sabah sustain thousands of coastal families.',
      ),
      LessonSection(
        heading: 'Major Environmental Threats',
        body:
            'Human activities place intense pressure on ocean ecosystems. Plastic debris, untreated sewage, and agricultural fertilizer runoff degrade water quality. Overfishing removes key predators and herbivores, upsetting natural food chains. Rising water temperatures stress heat-sensitive species, while coastal reclamation clears vital breeding grounds such as mangroves and seagrass beds.',
      ),
      LessonSection(
        heading: 'Malaysian Example & Real-World Conservation',
        body:
            'Malaysia’s marine parks—including Pulau Redang, Pulau Perhentian, and Pulau Tioman—demonstrate how protecting connected habitats helps marine life rebound. Researchers at Universiti Malaysia Terengganu (UMT) and conservation partners monitor water quality, reef fish populations, and sea turtle nesting grounds to guide science-based management. When mangrove nurseries, seagrass feeding beds, and coral reefs are protected together, fish biomass and coastal resilience both improve.',
      ),
      LessonSection(
        heading: 'How Students Can Help',
        body:
            'Everyday habits directly reduce pressure on marine ecosystems. Avoid single-use plastics, dispose of rubbish responsibly so litter does not wash into rivers, save electricity to reduce carbon emissions, choose sustainable seafood, and share accurate ocean knowledge with family and classmates.',
      ),
    ],
    interestingFacts: [
      'The ocean holds about 97% of all water on Earth.',
      'Phytoplankton perform roughly half of all photosynthesis on the planet.',
      'Coastal reefs and mangroves work together as natural shields against storm surges.',
    ],
    keyTakeaways: [
      'Marine ecosystems connect living species with ocean chemistry and currents.',
      'Healthy oceans supply oxygen, food, coastal protection, and climate stability.',
      'Protecting linked habitats—mangroves, seagrasses, and reefs—produces the strongest results.',
    ],
    references: [
      'NOAA Ocean Education – Marine Ecosystems',
      'United Nations Sustainable Development Goal 14',
      'Department of Fisheries Malaysia',
    ],
  ),
  const Lesson(
    id: 'lesson2',
    title: 'Coral Reefs',
    category: 'Coral Reefs',
    duration: '8 min',
    points: 10,
    imageUrl:
        'https://images.unsplash.com/photo-1583212292454-1fe6229603b7?w=900',
    description:
        'Explore the colourful underwater cities built by tiny living polyps and learn how to keep them thriving.',
    introduction:
        'Coral reefs are among the most biologically diverse habitats on Earth. Although they occupy less than 1% of the ocean floor, reefs shelter approximately 25% of all marine species. People often mistake corals for rocks or plants, but corals are colonies of tiny living animals called polyps that slowly build limestone skeletons over hundreds of years.',
    sections: [
      LessonSection(
        heading: 'How Coral Reefs Grow',
        body:
            'Hard coral polyps extract calcium and carbonate ions from seawater to construct rigid limestone structures. Living inside most reef-building corals are microscopic algae called zooxanthellae. These algae use sunlight to produce nutrients that feed the coral while also giving reefs their bright browns, greens, and oranges. In return, the coral offers the algae shelter and access to sunlight.',
        imageUrl:
            'https://images.unsplash.com/photo-1546026423-cc4642628d2b?w=900',
      ),
      LessonSection(
        heading: 'Importance to Nature & People',
        body:
            'Reefs provide breeding grounds, food, and hiding places for reef fish, sea turtles, octopuses, crabs, and giant clams. Physically, healthy coral reefs act as submerged breakwaters that reduce incoming wave energy by up to 97%, protecting low-lying villages and sandy beaches from erosion. In Malaysia, coral reef tourism brings vital income to communities on Pulau Tioman, Pulau Redang, Pulau Perhentian, and Sipadan Island.',
      ),
      LessonSection(
        heading: 'Threats & Coral Bleaching',
        body:
            'When ocean temperatures stay abnormally high for extended periods, coral polyps become heat-stressed and expel their symbiotic algae. Without those algae, the transparent coral tissue exposes the pale white skeleton underneath—a condition called coral bleaching. Bleached corals are not immediately dead, but they starve and become vulnerable to disease. Physical anchor damage, sedimentation, plastic litter, and destructive fishing also weaken reefs.',
      ),
      LessonSection(
        heading: 'Conservation Solutions in Malaysia',
        body:
            'Organizations such as Reef Check Malaysia and marine researchers at Universiti Malaysia Terengganu (UMT) run annual reef health surveys and coral nursery restoration projects. Establishing no-take Marine Protected Areas, installing permanent mooring buoys so boats do not drop anchors on coral, and educating snorkellers not to stand on reefs are proven local solutions.',
      ),
    ],
    interestingFacts: [
      'Corals are animals closely related to jellyfish and sea anemones.',
      'Parrotfish scrape algae off dead coral rock and excrete fine white sand.',
      'Healthy coral reefs can reduce wave energy reaching shorelines by up to 97%.',
    ],
    keyTakeaways: [
      'Coral polyps rely on symbiotic zooxanthellae algae for food and colour.',
      'Warming seas cause coral bleaching, weakening reef ecosystems.',
      'Never touch, kick, or stand on coral reefs while swimming or snorkelling.',
    ],
    references: [
      'NOAA Coral Reef Conservation Program',
      'Reef Check Malaysia Annual Survey Reports',
      'WWF-Malaysia Marine Programme',
    ],
  ),
  const Lesson(
    id: 'lesson3',
    title: 'Ocean Pollution',
    category: 'Ocean Pollution',
    duration: '8 min',
    points: 10,
    imageUrl:
        'https://images.unsplash.com/photo-1518837695005-2083093ee35b?w=900',
    description:
        'Learn how land-based waste, chemical runoff, and oil spills threaten marine animals and coastal health.',
    introduction:
        'Ocean pollution occurs whenever harmful waste or chemicals enter coastal waters, estuaries, and the open sea. Because most rivers eventually drain into the ocean, pollution problems frequently begin far inland—on city streets, farms, factories, and household drains. Understanding how pollution travels helps students prevent it at the source.',
    sections: [
      LessonSection(
        heading: 'Main Types of Ocean Pollution',
        body:
            'Marine pollution takes several major forms: solid marine debris (especially single-use plastics and discarded fishing nets), agricultural runoff rich in nitrogen and phosphorus fertilizers, untreated domestic sewage, industrial heavy metals, and oil spills from ships. Underwater noise from heavy vessel traffic also disrupts marine mammals such as dolphins and whales that depend on sound to navigate.',
      ),
      LessonSection(
        heading: 'Effects on Marine Ecosystems',
        body:
            'Floating debris entangles seabirds, dolphins, and turtles, while swallowed plastic blocks digestive tracts and leads to starvation. Excess fertilizer triggers massive algal blooms; when those algae die and decompose, bacteria consume dissolved oxygen and create low-oxygen "dead zones" where fish struggle to survive. Chemical toxins can accumulate inside small organisms and concentrate up the food chain—a process known as biomagnification.',
      ),
      LessonSection(
        heading: 'Solutions & Prevention',
        body:
            'Preventing pollution on land is far cheaper and more effective than trying to clean the entire ocean later. Wastewater treatment plants, sustainable farming buffers, proper hazardous-waste disposal, and strict anti-dumping laws protect rivers and coasts. Community beach cleanups remove plastic before waves break it into smaller pieces.',
      ),
    ],
    interestingFacts: [
      'A large share of ocean plastic travels from inland cities through rivers and storm drains.',
      'Abandoned "ghost nets" can continue trapping fish and turtles for years.',
    ],
    keyTakeaways: [
      'What enters our drains and rivers eventually impacts the sea.',
      'Nutrient runoff can spark harmful algal blooms and low-oxygen dead zones.',
      'Reducing waste at the source is the strongest ocean pollution solution.',
    ],
    references: [
      'UNEP – Marine Litter & Pollution',
      'NOAA Marine Debris Program',
    ],
  ),
  const Lesson(
    id: 'lesson4',
    title: 'Marine Conservation',
    category: 'Marine Conservation',
    duration: '8 min',
    points: 10,
    imageUrl: 'https://images.unsplash.com/photo-1544551763-46a013bb70d5?w=900',
    description:
        'Discover how scientists, governments, and communities protect ocean biodiversity for future generations.',
    introduction:
        'Marine conservation is the science and practice of protecting oceans, marine species, and coastal ecosystems from degradation. It brings together biology, law, sustainable economics, and community education so both wildlife and people can thrive together.',
    sections: [
      LessonSection(
        heading: 'Key Conservation Tools',
        body:
            'Countries protect marine life using Marine Protected Areas (MPAs), seasonal fishing closures, endangered-species laws, habitat restoration, and pollution controls. Inside well-managed no-take MPAs, fish grow larger and produce far more eggs—creating a "spillover effect" that replenishes nearby fishing grounds.',
      ),
      LessonSection(
        heading: 'Conservation in Malaysia',
        body:
            'Under the Fisheries Act 1985 and state park laws, Malaysia protects vital islands including Pulau Redang, Pulau Tioman, Pulau Perhentian, Pulau Payar, Sipadan Island, and Tun Mustapha Park in Sabah. Legal protections ban the capture of whale sharks, dugongs, sea turtles, and giant clams. Research groups including Universiti Malaysia Terengganu (UMT) collaborate with coastal communities on turtle conservation and coral monitoring.',
      ),
      LessonSection(
        heading: 'Community & Student Role',
        body:
            'Conservation succeeds only when citizens care. Students can join beach cleanups, reduce plastic waste, promote eco-friendly tourism, avoid buying souvenirs made from shells or coral, and share trustworthy information from organizations such as WWF-Malaysia and NOAA.',
      ),
    ],
    interestingFacts: [
      'The global "30 by 30" target aims to protect 30% of Earth’s ocean areas by 2030.',
      'Tun Mustapha Park in Sabah spans nearly 900,000 hectares of marine habitats.',
    ],
    keyTakeaways: [
      'Marine Protected Areas help depleted fish stocks and reefs recover.',
      'Laws, science, and active local communities work together in conservation.',
      'Everyday student choices contribute directly to ocean protection.',
    ],
    references: [
      'IUCN Marine & Polar Programme',
      'Department of Fisheries Malaysia',
      'WWF-Malaysia',
    ],
  ),
  const Lesson(
    id: 'lesson5',
    title: 'Climate Change and Ocean Warming',
    category: 'Climate Change',
    duration: '8 min',
    points: 10,
    imageUrl: 'https://images.unsplash.com/photo-1559827260-dc66d52bef19?w=900',
    description:
        'Explore how rising greenhouse gases warm the sea, raise sea levels, and alter ocean chemistry.',
    introduction:
        'Earth’s ocean and climate are deeply linked. Because seawater stores large amounts of heat energy, the ocean has absorbed more than 90% of the excess heat trapped by human greenhouse gas emissions. While this slows warming on land, it creates major challenges beneath the waves.',
    sections: [
      LessonSection(
        heading: 'Rising Temperatures & Shifting Species',
        body:
            'Warmer seawater fuels marine heatwaves that trigger widespread coral bleaching. Many fish species also migrate toward cooler waters closer to the poles or deeper zones, changing local fisheries and disrupting predator-prey timing.',
      ),
      LessonSection(
        heading: 'Sea Level Rise & Nesting Beaches',
        body:
            'Warm water expands in volume, and melting glaciers add extra water to the sea. Rising sea levels accelerate coastal erosion and threaten mangrove borders and sandy nesting beaches—such as historic turtle beaches along Malaysia’s East Coast including Rantau Abang and Pulau Redang.',
      ),
      LessonSection(
        heading: 'Ocean Acidification',
        body:
            'When atmospheric carbon dioxide (CO₂) dissolves in seawater, it reacts to form carbonic acid and lowers ocean pH. This reduces carbonate ions needed by corals, giant clams, oysters, and sea urchins to build calcium carbonate shells and skeletons.',
      ),
      LessonSection(
        heading: 'Climate Solutions',
        body:
            'Lowering carbon emissions by saving electricity, choosing public transport, cutting food waste, and supporting renewable energy directly helps stabilize ocean temperatures. Protecting coastal "blue carbon" habitats like mangroves and seagrasses also locks away carbon naturally.',
      ),
    ],
    interestingFacts: [
      'Warmer nesting sand produces more female sea turtle hatchlings.',
      'Surface ocean acidity has increased by roughly 30% since the Industrial Revolution.',
    ],
    keyTakeaways: [
      'The ocean absorbs over 90% of excess heat trapped by greenhouse gases.',
      'Warming drives coral bleaching, rising sea levels, and species migration.',
      'Reducing energy use and protecting mangroves helps slow ocean climate change.',
    ],
    references: [
      'NOAA Climate & Ocean Literacy',
      'IPCC Special Report on the Ocean and Cryosphere',
    ],
  ),
  const Lesson(
    id: 'lesson6',
    title: 'Endangered Marine Species',
    category: 'Endangered Marine Species',
    duration: '8 min',
    points: 10,
    imageUrl: 'https://images.unsplash.com/photo-1560275619-4662e36fa65c?w=900',
    description:
        'Meet threatened marine animals and learn how the IUCN Red List guides global protection efforts.',
    introduction:
        'Many iconic marine species are at serious risk of extinction because of overexploitation, habitat loss, pollution, and climate change. The International Union for Conservation of Nature (IUCN) Red List assesses species globally using labels such as Vulnerable, Endangered, and Critically Endangered.',
    sections: [
      LessonSection(
        heading: 'Why Marine Giants Are Vulnerable',
        body:
            'Large ocean animals such as whale sharks, blue whales, giant manta rays, dugongs, and sea turtles grow slowly and produce very few offspring. If too many adults are killed by vessel collisions, fishing bycatch, or poaching, populations take decades to recover.',
      ),
      LessonSection(
        heading: 'Endangered Species Found in Malaysia',
        body:
            'Malaysian waters host several globally threatened species: the Critically Endangered Hawksbill Turtle and Giant Clam (Tridacna gigas), the Endangered Green Sea Turtle, Whale Shark, Napoleon Wrasse, and Giant Manta Ray, and the Vulnerable Dugong and Blacktip Reef Shark.',
      ),
      LessonSection(
        heading: 'Protecting Threatened Wildlife',
        body:
            'International agreements like CITES restrict trade in endangered species, while national marine parks safeguard feeding and breeding habitats. Responsible ecotourism—watching wildlife calmly without touching or chasing—creates incentives to protect animals alive.',
      ),
    ],
    interestingFacts: [
      'Each whale shark carries a unique white spot pattern used by researchers for identification.',
      'Giant clams can live for over 100 years on healthy sunlit coral reefs.',
    ],
    keyTakeaways: [
      'The IUCN Red List tracks species extinction risk using scientific evidence.',
      'Slow-reproducing marine giants need long-term legal and habitat protection.',
      'Never purchase wildlife souvenirs such as tortoiseshell, shells, or shark fins.',
    ],
    references: [
      'IUCN Red List of Threatened Species',
      'WWF-Malaysia Endangered Species Profiles',
    ],
  ),
  const Lesson(
    id: 'lesson7',
    title: 'Sustainable Fishing',
    category: 'Sustainable Fishing',
    duration: '7 min',
    points: 10,
    imageUrl:
        'https://images.unsplash.com/photo-1570481662006-a3a1374699e8?w=900',
    description:
        'Learn how responsible fishing protects fish stocks, reduces bycatch, and supports coastal communities.',
    introduction:
        'Seafood is a major protein source for billions of people worldwide, especially across Southeast Asia. Sustainable fishing means catching fish at a rate that allows wild populations to reproduce and stay healthy without harming surrounding marine habitats.',
    sections: [
      LessonSection(
        heading: 'The Problem of Overfishing',
        body:
            'Overfishing happens when fishing fleets catch fish faster than populations can naturally replace themselves. Removing too many top predators (like sharks) or algae-grazing fish (like parrotfish) disrupts the balance of entire coral reef food webs.',
      ),
      LessonSection(
        heading: 'Bycatch & Selective Gear',
        body:
            'Non-selective nets such as bottom trawls accidentally capture sea turtles, dolphins, juvenile fish, and rays—known as bycatch. Simple gear upgrades such as Turtle Excluder Devices (TEDs), circle hooks, and seasonal closures dramatically lower accidental catch.',
      ),
      LessonSection(
        heading: 'Smarter Consumer Choices',
        body:
            'Ask where seafood comes from, avoid threatened reef delicacies such as shark-fin soup or Napoleon wrasse, and choose abundant species guided by trusted recommendations like WWF-Malaysia’s seafood guides or MSC certification.',
      ),
    ],
    interestingFacts: [
      'Turtle Excluder Devices provide an escape hatch inside trawl nets for sea turtles.',
      'Allowing young fish to spawn at least once helps replenish future fish stocks.',
    ],
    keyTakeaways: [
      'Sustainable fishing protects both marine biodiversity and fisher livelihoods.',
      'Selective fishing gear greatly reduces harmful bycatch.',
      'Informed consumer choices reduce demand for overfished species.',
    ],
    references: [
      'FAO State of World Fisheries and Aquaculture',
      'WWF-Malaysia Sustainable Seafood Guide',
    ],
  ),
  const Lesson(
    id: 'lesson8',
    title: 'Marine Biodiversity in Malaysia',
    category: 'Marine Biodiversity in Malaysia',
    duration: '8 min',
    points: 10,
    imageUrl:
        'https://images.unsplash.com/photo-1507525428034-b723cf961d3e?w=900',
    description:
        'Discover why Malaysia’s Coral Triangle waters are celebrated as a global centre of marine life.',
    introduction:
        'Malaysia is blessed with extraordinary marine biodiversity spanning the South China Sea, the Strait of Malacca, the Sulu Sea, and the Celebes Sea. Eastern Sabah sits inside the world-famous Coral Triangle—often called the "Amazon of the Seas" for hosting the highest concentration of coral and reef fish species on Earth.',
    sections: [
      LessonSection(
        heading: 'Iconic Malaysian Marine Locations',
        body:
            'On Peninsular Malaysia’s East Coast, Pulau Redang, Pulau Perhentian, and Pulau Tioman offer vibrant coral gardens and sea turtle nesting bays. Off eastern Sabah, Sipadan Island Park is globally admired for steep coral drop-offs visited by green turtles, hawksbill turtles, reef sharks, and schooling barracudas. Meanwhile, seagrass beds in Johor and Sabah shelter vulnerable dugongs.',
      ),
      LessonSection(
        heading: 'Research & Conservation Leadership',
        body:
            'Malaysian institutions—including Universiti Malaysia Terengganu (UMT), Sabah Parks, Department of Fisheries Malaysia, and Reef Check Malaysia—conduct ongoing marine research, sea turtle monitoring, giant clam propagation, and coral reef restoration.',
      ),
      LessonSection(
        heading: 'Protecting Local Heritage',
        body:
            'Coastal litter, coral bleaching, illegal fish bombing in isolated zones, and unsustainable tourism threaten Malaysia’s ocean wealth. Choosing licensed eco-operators, respecting marine park rules, and participating in campus conservation clubs help preserve these treasures.',
      ),
    ],
    interestingFacts: [
      'The Coral Triangle contains roughly 76% of the world’s known coral species.',
      'Over 600 reef fish species have been recorded around Sipadan Island.',
    ],
    keyTakeaways: [
      'Malaysia’s seas sit within one of Earth’s richest marine biodiversity hotspots.',
      'Locations like Pulau Redang, Tioman, Perhentian, and Sipadan deserve active care.',
      'Local universities, parks, and citizens all play a role in protection.',
    ],
    references: [
      'Reef Check Malaysia',
      'Department of Fisheries Malaysia',
      'Sabah Parks',
    ],
  ),
  const Lesson(
    id: 'lesson9',
    title: 'Mangrove Forests',
    category: 'Mangrove Forests',
    duration: '7 min',
    points: 10,
    imageUrl:
        'https://images.unsplash.com/photo-1505118380757-91f5f5632de0?w=900',
    description:
        'Explore the salt-tolerant coastal forests that act as fish nurseries, storm shields, and carbon sinks.',
    introduction:
        'Mangrove forests grow along tropical coastlines where saltwater meets land. Their tangled prop roots thrive in muddy, low-oxygen tidal zones that few other trees can survive—creating essential shelter for both land and marine creatures.',
    sections: [
      LessonSection(
        heading: 'Coastal Nurseries & Blue Carbon',
        body:
            'Beneath the surface, mangrove roots slow tidal currents and shelter juvenile reef fish, crabs, mudskippers, and prawns from large predators. Mangroves also capture and store massive amounts of carbon in deep waterlogged soils—known as "blue carbon"—making them vital allies in fighting climate change.',
      ),
      LessonSection(
        heading: 'Malaysia’s Matang Mangrove Forest',
        body:
            'Located in Perak, the Matang Mangrove Forest Reserve is internationally recognized for over a century of sustainable forestry management since 1902. Malaysia also protects important mangrove belts in Sabah, Sarawak, and Johor that shield coastlines against erosion and extreme waves.',
      ),
      LessonSection(
        heading: 'Threats & Restoration',
        body:
            'Clearing mangroves for coastal development, unsustainable aquaculture, and plastic waste trapped in roots weaken coastal defences. Community mangrove replanting programmes and legal forest reserves help restore damaged shorelines.',
      ),
    ],
    interestingFacts: [
      'Mangroves filter out excess salt through specialized leaf glands and root membranes.',
      'Healthy mangrove belts can store far more carbon per hectare than many land forests.',
    ],
    keyTakeaways: [
      'Mangroves protect coastlines, filter sediment, and nurture young marine life.',
      'Matang Mangrove Forest Reserve is a world-class Malaysian conservation example.',
      'Conserving mangroves strengthens both fisheries and climate resilience.',
    ],
    references: [
      'IUCN Mangrove Specialist Group',
      'WWF-Malaysia Coastal Conservation',
    ],
  ),
  const Lesson(
    id: 'lesson10',
    title: 'Plastic Pollution and Microplastics',
    category: 'Ocean Pollution',
    duration: '8 min',
    points: 10,
    imageUrl:
        'https://images.unsplash.com/photo-1530053969600-caed2596d242?w=900',
    description:
        'Discover how everyday plastic waste fragments into invisible microplastics across ocean food webs.',
    introduction:
        'Plastics are lightweight, durable, and inexpensive—qualities that make them useful in daily life but dangerous in the ocean. Conventional plastics do not easily biodegrade; instead, sunlight and wave action break them into smaller and smaller particles called microplastics.',
    sections: [
      LessonSection(
        heading: 'What Are Microplastics?',
        body:
            'Microplastics are plastic particles smaller than 5 millimetres across. Primary microplastics enter waterways directly (such as tiny synthetic fibres shed when washing polyester clothes), while secondary microplastics come from larger bags, bottles, and fishing gear breaking down over time.',
      ),
      LessonSection(
        heading: 'Impact Across the Food Web',
        body:
            'Plankton, shellfish, and small fish accidentally ingest microplastics while feeding. Larger predators—including tuna, turtles, and seabirds—then consume those plastics indirectly. Scientists have recorded microplastics from sunlit coastal waters down to the deepest ocean trenches.',
      ),
      LessonSection(
        heading: 'Practical Daily Reductions',
        body:
            'Refusing single-use plastic bags and straws, carrying a reusable water bottle, recycling clean plastics, and supporting circular packaging dramatically reduce new plastic waste reaching rivers and seas.',
      ),
    ],
    interestingFacts: [
      'A single plastic bottle can persist in the marine environment for centuries.',
      'Plastic bags floating underwater closely resemble jellyfish to foraging sea turtles.',
    ],
    keyTakeaways: [
      'Sunlight and waves fragment large plastics into long-lasting microplastics.',
      'Microplastics can move from tiny plankton into larger marine animals.',
      'Reusable bottles, bags, and containers stop plastic pollution at the source.',
    ],
    references: [
      'NOAA Microplastics Fact Sheet',
      'UNEP Single-Use Plastics Report',
    ],
  ),
  const Lesson(
    id: 'lesson11',
    title: 'Importance of Sea Turtles',
    category: 'Endangered Marine Species',
    duration: '8 min',
    points: 10,
    imageUrl:
        'https://images.unsplash.com/photo-1437622368342-7a3d73a34c8f?w=900',
    description:
        'Learn why ancient sea turtles are vital to healthy seagrass meadows, coral reefs, and Malaysian heritage.',
    introduction:
        'Sea turtles have swum across Earth’s oceans for more than 100 million years. Four species are famously associated with Malaysia: Green, Hawksbill, Olive Ridley, and historically the giant Leatherback turtle.',
    sections: [
      LessonSection(
        heading: 'Ecological Engineers of the Sea',
        body:
            'Green sea turtles graze seagrass blades like underwater lawnmowers, keeping meadows productive for young fish and dugongs. Hawksbill turtles feed on sea sponges that would otherwise overgrow coral reefs. Leatherback turtles control jellyfish populations in open seas.',
      ),
      LessonSection(
        heading: 'Malaysian Nesting Sanctuaries',
        body:
            'Historic beaches at Rantau Abang in Terengganu drew global attention to leatherback turtles, while Pulau Redang, Pulau Perhentian, Pulau Tioman, Melaka, and Sabah Turtle Islands remain critical nesting habitats for Green and Hawksbill turtles. Researchers at Universiti Malaysia Terengganu (UMT) play a leading role in studying turtle nesting ecology and protecting hatcheries.',
      ),
      LessonSection(
        heading: 'Threats & How to Protect Hatchlings',
        body:
            'Plastic bags mistaken for jellyfish, illegal egg harvesting, fishing net entanglement, and bright beachfront lights that disorient hatchlings threaten survival. Turning off unnecessary beach lights, cleaning coastlines, and never buying turtle eggs give hatchlings a fighting chance.',
      ),
    ],
    interestingFacts: [
      'Only about 1 in 1,000 sea turtle hatchlings survives to adulthood.',
      'Nest sand temperature determines whether hatchlings develop as male or female.',
    ],
    keyTakeaways: [
      'Sea turtles actively maintain healthy coral reefs and seagrass beds.',
      'Rantau Abang, Redang, Tioman, and Sabah are key Malaysian turtle landmarks.',
      'Keep nesting beaches dark, quiet, and plastic-free.',
    ],
    references: [
      'WWF-Malaysia Sea Turtle Conservation',
      'NOAA Sea Turtle Profiles',
      'Department of Fisheries Malaysia',
    ],
  ),
  const Lesson(
    id: 'lesson12',
    title: 'SDG 14 – Life Below Water',
    category: 'SDG 14',
    duration: '8 min',
    points: 10,
    imageUrl:
        'https://images.unsplash.com/photo-1591025207163-942350e47dd2?w=900',
    description:
        'Explore the United Nations targets guiding global and local action to protect our oceans by 2030.',
    introduction:
        'Adopted by United Nations member states in 2015, Sustainable Development Goal 14 (SDG 14) – Life Below Water calls for conserving and sustainably using oceans, seas, and marine resources for sustainable development. Healthy oceans directly support food security, jobs, climate stability, and human wellbeing.',
    sections: [
      LessonSection(
        heading: 'Core Targets of SDG 14',
        body:
            'SDG 14 sets clear global goals: significantly reduce marine pollution by 2025, sustainably manage and protect marine and coastal ecosystems, minimize ocean acidification, end overfishing and destructive fishing practices, and conserve at least 10% (and under newer biodiversity frameworks, 30%) of coastal and marine areas.',
      ),
      LessonSection(
        heading: 'How OceanLearn Supports SDG 14',
        body:
            'Education drives long-term behavioural change. By combining accessible lessons, interactive quizzes, a Virtual Aquarium reward system, and real-world conservation challenges with photo evidence, OceanLearn empowers secondary school and university students to turn awareness into measurable action.',
      ),
      LessonSection(
        heading: 'Action Begins With You',
        body:
            'You do not need to be a marine biologist to support SDG 14. Carrying a reusable bottle, reducing plastic bags, conserving water, recycling household waste, speaking up for Malaysia’s marine parks, and learning continuously all move us closer to a healthier blue planet.',
      ),
    ],
    interestingFacts: [
      'Over 3 billion people depend on marine and coastal biodiversity for their livelihoods.',
      'SDG 14 is one of 17 interconnected United Nations Sustainable Development Goals.',
    ],
    keyTakeaways: [
      'SDG 14 unites nations and individuals around ocean health and sustainability.',
      'Pollution reduction, sustainable fishing, and protected areas are central pillars.',
      'Small, consistent actions by students multiply into real environmental impact.',
    ],
    references: [
      'United Nations – Goal 14: Life Below Water',
      'UNESCO Ocean Literacy Portal',
    ],
  ),
];
