class Guide {
  final String id;
  final String name;
  final int tier;
  final String spot; // one-liner shown on the home screen
  final String whatItIs;
  final String howToSpot;
  final String howToCreate;
  final String commonMistake;
  final List<String> examples;

  const Guide({
    required this.id,
    required this.name,
    required this.tier,
    required this.spot,
    required this.whatItIs,
    required this.howToSpot,
    required this.howToCreate,
    required this.commonMistake,
    required this.examples,
  });
}

const List<Guide> kGuides = [
  Guide(
    id: 'rule_of_thirds',
    name: 'Rule of Thirds',
    tier: 1,
    spot: 'Any clear subject — move it off-centre to a power point.',
    whatItIs:
        'Divide the frame into a 3×3 grid. Place your subject on one of the four intersection points (power points) where the lines cross.',
    howToSpot:
        'This works in almost every scene. Any time you have one clear subject — a person, an animal, a tree, a building — you have a rule-of-thirds moment. If the horizon is dead-centre, that\'s a signal to use this.',
    howToCreate:
        'Move until your subject sits on a power point. In portraits, put the eyes on the top horizontal line. In landscapes, drop the horizon to the bottom line for dramatic sky, or lift it to the top for foreground detail. For moving subjects, place them on the third they\'re heading toward — leave space in front.',
    commonMistake:
        'Placing the subject on a line but not on an intersection. Intersections read stronger than lines alone. Also: centring the horizon in every landscape shot.',
    examples: [
      'A person on the left power point, looking right — open space ahead of their gaze',
      'Landscape: horizon on the bottom third, dramatic sky filling two-thirds of the frame',
      'A single tree on the right third in a wide snowy field',
    ],
  ),
  Guide(
    id: 'leading_lines',
    name: 'Leading Lines',
    tier: 1,
    spot: 'A road, fence, or river with something worth seeing at the far end.',
    whatItIs:
        'A line that enters from the frame edge — often a bottom corner — and pulls the viewer\'s eye toward your subject. The line does the work of guiding attention.',
    howToSpot:
        'Train yourself to look down first: roads, footpaths, fences, rivers, railway tracks, cracks, rows of trees. Also look for architectural lines: kerbs, building edges, staircases, corridors. The signal: you can see a line AND something at the far end of it.',
    howToCreate:
        'Position yourself so the line enters a bottom corner and runs toward your subject. Get lower than feels natural — low angles make foreground lines more dramatic. If no clear line exists, look for implied ones: a row of people, a series of lamp posts, repeated shapes.',
    commonMistake:
        'Standing too high and shooting straight ahead, which flattens lines into horizontal bands rather than receding diagonals. Getting low is the single biggest improvement.',
    examples: [
      'A country road entering bottom-left, curving to a lone figure in the distance',
      'A corridor with tiles converging to a door at the far end',
      'A fence line running diagonally across a field toward a sunset',
    ],
  ),
  Guide(
    id: 'diagonal_lines',
    name: 'Diagonal Lines',
    tier: 1,
    spot: 'Anything cutting across the frame at a slant — not horizontal, not vertical.',
    whatItIs:
        'A slanted line that cuts across the frame at an angle. Diagonals add energy and movement; horizontal and vertical lines feel static by comparison.',
    howToSpot:
        'Look for slant specifically: a tilted tree, a raised arm, road paint, a leaning ladder, a hillside slope, a staircase railing, building edges at a corner. Diagonals are everywhere once you train your eye to look for slant rather than just lines.',
    howToCreate:
        'Get low and close to a foreground object, then adjust your angle until something slants corner to corner. Wide-angle close-up shots naturally stretch foreground objects into diagonal pointers. You can tilt the camera (Dutch angle) — but only when a real slanted line exists in the scene.',
    commonMistake:
        'Confusing diagonal lines with just tilting the camera. Tilting without a real slanted line in the scene produces a crooked shot, not a dynamic one. The diagonal must exist in the content, not just in the camera angle.',
    examples: [
      'Railway tracks cutting diagonally from bottom-right to top-left across the frame',
      'A person\'s arm raised and pointing diagonally across the frame',
      'A row of sunflowers leaning together in the wind',
    ],
  ),
  Guide(
    id: 'negative_space',
    name: 'Negative Space',
    tier: 2,
    spot: 'One clear subject + a large plain area — sky, wall, or still water.',
    whatItIs:
        'Everything in the frame that isn\'t your subject. More empty space around a small subject often makes it feel more powerful, not less.',
    howToSpot:
        'You need two ingredients: a clear simple subject and a clean uncluttered area. Look for scenes where the background is one flat colour or texture — a clear sky, still water, a whitewashed wall, fog. The signal: can you see your subject AND a large area of nothing?',
    howToCreate:
        'Get low and aim upward — sky becomes your negative space. Move so a plain wall is behind your subject instead of a busy background. Tighten or loosen framing until roughly two-thirds of the frame is empty and one-third holds the subject. Place the subject on a power point so the emptiness reads as intentional.',
    commonMistake:
        'Centring the subject in the middle of the empty space. This kills the tension. The subject should be off to one side with the emptiness stretching away from it.',
    examples: [
      'A single bird in flight against a flat grey sky, placed in the bottom-left third',
      'A person sitting on a beach, dwarfed by open sea filling two-thirds of the frame',
      'A coffee cup on a white table shot from above — lots of white all around it',
    ],
  ),
  Guide(
    id: 'frame_within_frame',
    name: 'Frame Within a Frame',
    tier: 2,
    spot: 'An arch, doorway, window, or gap you can see your subject through.',
    whatItIs:
        'Using an element in the scene to form a secondary border around your main subject. The outer frame draws the eye inward and adds depth.',
    howToSpot:
        'Look for archways, doorways, windows, tunnels, gaps between trees, overhanging branches, cave openings, holes in walls. In urban settings: doorframes, scaffolding framing a building, alleyways. In nature: two trees forming a gap, a rock arch. The signal: can you stand so your subject is visible through an opening?',
    howToCreate:
        'Position yourself so the framing element surrounds your subject in the background. The outer frame doesn\'t need to be in sharp focus — letting it blur keeps the subject sharp while adding depth. For doorways: shoot from inside looking out, place your subject in the lit exterior.',
    commonMistake:
        'The outer frame and the subject fighting for attention. The inner subject should be the clear winner — sharper, brighter, or more central within the frame element.',
    examples: [
      'A bridge arch with a rowing boat visible below in the opening',
      'Two trees whose canopies form a natural arch over a winding path',
      'A person photographed through an open window from outside',
    ],
  ),
  Guide(
    id: 'foreground_depth',
    name: 'Foreground / Depth',
    tier: 2,
    spot: 'Something interesting close to your feet AND something interesting far away.',
    whatItIs:
        'Placing elements at three distances — foreground, midground, background — so the flat image reads as three-dimensional. The eye travels through the layers.',
    howToSpot:
        'Look for scenes where something interesting exists close to you AND far away. A wildflower near your feet with mountains behind it. Fallen leaves with a forest path receding. The signal: "there is stuff both close and far."',
    howToCreate:
        'The most important move is to get low. Getting low brings the foreground element into the frame without cutting off the background. Choose a foreground element with texture, colour, or shape — it needs to earn its place. Frame so it doesn\'t block the mid or background completely.',
    commonMistake:
        'Shooting from standing height and losing the foreground entirely, or choosing a boring foreground (bare dirt, featureless grass) that adds clutter rather than depth.',
    examples: [
      'Lavender in sharp focus filling the foreground, a stone cottage soft in the distance',
      'Wet pebbles on a beach in the bottom third, a pier receding into fog behind',
      'A person\'s feet and shadow in the foreground, a busy market stretching behind them',
    ],
  ),
  Guide(
    id: 'triangular',
    name: 'Triangular Composition',
    tier: 3,
    spot: 'Three distinct elements you can connect into a triangle.',
    whatItIs:
        'Three points of interest in the frame form a triangle — either three separate subjects, or points within a single subject (two eyes and a nose, two hands and a face). The triangle guides the eye on a circuit.',
    howToSpot:
        'Any group of three: three people, three objects on a surface, three buildings, three candles. Also look for triangular shapes in architecture — gabled roofs, pyramid forms, mountain peaks. The signal: can you find three distinct elements and connect them into a three-cornered shape?',
    howToCreate:
        'In group shots, position one person slightly higher or closer than the other two — that creates natural triangular geometry. Shoot from below a pointed shape so it forms a triangle pointing up (stable) or tilts (dynamic). In flat scenes, move your feet until three elements form a triangle rather than a line.',
    commonMistake:
        'Making the triangle too symmetrical and obvious. An equilateral triangle can feel rigid. Scalene triangles (unequal sides, one corner higher) tend to read as more interesting and natural.',
    examples: [
      'Three friends — one slightly in front and higher, two behind on either side',
      'A mountain peak pointing upward with its base filling the bottom corners of the frame',
      'Three candles of different heights on a table, arranged asymmetrically',
    ],
  ),
  Guide(
    id: 'symmetry',
    name: 'Symmetry / Reflection',
    tier: 2,
    spot: 'Still water, a centred building, a long tunnel — anything that mirrors itself.',
    whatItIs:
        'The frame splits into two halves that mirror each other — either in the scene itself or via a reflection in water, glass, or a mirror.',
    howToSpot:
        'Look for: still water (lakes, puddles, glass-smooth rivers), glass buildings, mirrors, tiled corridors, long tunnels, archways, bridges, church interiors, faces front-on. The signal: if you folded this image down the middle, would the two halves match?',
    howToCreate:
        'For architectural symmetry, find the exact centre line and position yourself dead-on with the camera level — any tilt breaks it. For reflections in water, get your camera as low to the surface as possible. For a deliberate break, include one small off-symmetry element to give the eye somewhere to land.',
    commonMistake:
        'Shooting slightly off-centre without realising it, so the symmetry reads as an accident rather than an intention. Check you\'re truly centred — or consciously break symmetry rather than half-breaking it.',
    examples: [
      'A mountain reflected in a glass-calm lake, horizon exactly at the centre',
      'A long tiled corridor with doors receding symmetrically to a vanishing point',
      'A cathedral interior shot from the centre aisle, arches mirroring on both sides',
    ],
  ),
  Guide(
    id: 'fill_the_frame',
    name: 'Fill the Frame',
    tier: 2,
    spot: 'A subject with interesting detail up close — get in and fill edge to edge.',
    whatItIs:
        'Move close enough that your subject fills the entire frame, edge to edge. All visual noise disappears. The subject becomes everything.',
    howToSpot:
        'Any time your subject has surface texture, expression, or detail worth showing close up: a flower, a face, a textured wall, food, fabric, an animal\'s eye. The signal: "if I moved closer, what would I see?" If the answer is something good, fill the frame.',
    howToCreate:
        'Move your feet first — physically getting closer is usually better than zooming. Get close enough that the subject bleeds off all four edges. It\'s fine to cut off the top of someone\'s head, the edge of a flower, the corner of an object — partial inclusion often looks more deliberate than leaving thin slivers of background.',
    commonMistake:
        'Stopping short of truly filling the frame. Most people get close then pull back five percent, leaving a thin ring of background that adds nothing. Commit: let the edges get cut off.',
    examples: [
      'A sunflower filling the entire frame, petals cropped at all four edges',
      'A person\'s face — eyes in the top third, chin at the bottom, forehead cut off',
      'Old brick wall texture filling the frame entirely — no sky, no subject, just texture',
    ],
  ),
  Guide(
    id: 'rule_of_odds',
    name: 'Rule of Odds',
    tier: 2,
    spot: 'Count your subjects. If the number is even, include or drop one.',
    whatItIs:
        'Odd numbers of subjects (3, 5, 7) read as more visually pleasing than even numbers. Two subjects bounce the eye back and forth with no resolution; three give it a middle point to rest on.',
    howToSpot:
        'Any time you\'re shooting a group or collection: people, flowers, objects on a surface, boats in a harbour, candles, fruit at a market. The signal: "how many are there?" If the answer is even, consider reframing to include or exclude one.',
    howToCreate:
        'In still life or food photography, arrange three objects rather than two or four. When shooting a couple, look for a third element — a child, a dog, a prop. When shooting a group of four, reframe to show three. In nature, zoom in on three flowers from a bunch rather than two.',
    commonMistake:
        'Forcing an unnatural grouping just to hit an odd number. The rule serves the shot — if two subjects genuinely belong together and a third would look crowded, leave it as two.',
    examples: [
      'Three terracotta pots of different sizes arranged on a doorstep',
      'Five fishing boats reflected in a harbour at dusk',
      'Three women laughing — one in sharp focus, two softly blurred behind her',
    ],
  ),
  Guide(
    id: 'phi_grid',
    name: 'Phi Grid',
    tier: 3,
    spot: 'Like rule of thirds, but your subject feels too close to the edge at a strict third.',
    whatItIs:
        'A grid that divides the frame at 38% and 62% instead of 33% and 67%. The centre box is tighter. Place your subject on the intersections or lines, same as thirds — but the result feels slightly more central and contained.',
    howToSpot:
        'Same opportunities as rule of thirds: any scene with one clear subject. The phi grid tends to suit subjects that feel too pushed to the edge at the strict thirds position. If thirds places your subject uncomfortably close to the frame edge, try phi — it pulls everything slightly inward.',
    howToCreate:
        'Use it exactly as you\'d use rule of thirds: subject on an intersection. The practical difference is subtle. Most photographers use it as a fine-tuning tool after mastering thirds — "this shot feels slightly off in thirds, let me try the phi grid."',
    commonMistake:
        'Treating phi as superior to thirds, or expecting it to produce automatically better photos. Research explicitly rejects this — it\'s a tool with a slightly different feel, not a magic improvement.',
    examples: [
      'A portrait with the subject\'s nearest eye on a phi-grid intersection',
      'A lighthouse on the phi vertical line with the sea filling the wider section',
      'A still-life scene with the main object placed on a phi intersection',
    ],
  ),
  Guide(
    id: 'golden_spiral',
    name: 'Golden Spiral',
    tier: 3,
    spot: 'A curving line — river, staircase, coastline — with something at its tight end.',
    whatItIs:
        'A curve that spirals inward to one corner of the frame. Your main subject sits in the tight curl; the flow of the scene follows the curve outward.',
    howToSpot:
        'Hunt for curves: a winding river, a spiral staircase, a curled-up cat, a coastline bending away, a rose viewed from above, the curve of a road bending into the distance, a harbour wall curving around boats. The signal: "is there a natural curve here, and is there something interesting at its tight end?"',
    howToCreate:
        'Change your position until a curving element in the scene mirrors the spiral — the curve sweeps outward from your subject. You may need to shoot from a high angle (staircases) or low angle (winding paths). The spiral can be flipped or rotated to match the direction of the natural curve in your scene.',
    commonMistake:
        'Forcing the spiral onto a scene that doesn\'t have a natural curve. The spiral is genuinely rare in the wild. If you don\'t see a curve, use rule of thirds instead — don\'t try to retrofit the spiral where it doesn\'t fit.',
    examples: [
      'A spiral staircase shot from directly above, the handrail forming the spiral',
      'A winding coastal path photographed from high above, curling toward a walker below',
      'A rose photographed from above, the petals\' natural spiral clearly visible',
    ],
  ),
];
