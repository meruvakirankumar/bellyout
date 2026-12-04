import '../models/models.dart';

// ===== EXERCISE DATABASE =====
const exercises = <Exercise>[
  Exercise(
    id: 'crunches',
    name: 'Crunches',
    emoji: '🏋️',
    target: MuscleTarget.upperAbs,
    durationSeconds: 30,
    caloriesBurned: 8,
    description:
        'The classic crunch targets your upper abdominals. Focus on lifting your shoulders off the ground using your core, not your neck.',
    steps: [
      'Lie on your back with knees bent and feet flat on the floor.',
      'Place your hands behind your head or across your chest.',
      'Engage your core and lift your shoulders 4-6 inches off the ground.',
      'Squeeze at the top for 1 second.',
      'Slowly lower back down with control.',
    ],
    tip:
        'Keep a fist-sized gap between your chin and chest. Don\'t pull on your neck!',
  ),
  Exercise(
    id: 'bicycle-crunches',
    name: 'Bicycle Crunches',
    emoji: '🚴',
    target: MuscleTarget.obliques,
    durationSeconds: 30,
    caloriesBurned: 10,
    description:
        'One of the best exercises for targeting the obliques and love handles. The twisting motion engages the entire core.',
    steps: [
      'Lie on your back with hands behind your head.',
      'Lift both legs off the ground, knees at 90 degrees.',
      'Bring your right elbow toward your left knee while extending your right leg.',
      'Alternate sides in a smooth pedaling motion.',
      'Keep your lower back pressed to the floor throughout.',
    ],
    tip:
        'Go slow! Speed reduces effectiveness. Focus on the rotation of your torso.',
  ),
  Exercise(
    id: 'russian-twists',
    name: 'Russian Twists',
    emoji: '🔄',
    target: MuscleTarget.obliques,
    durationSeconds: 30,
    caloriesBurned: 9,
    description:
        'A powerful rotational exercise that targets the obliques — the muscles along your waistline responsible for love handles.',
    steps: [
      'Sit on the floor with knees bent, feet slightly elevated.',
      'Lean back slightly to engage your core (45-degree angle).',
      'Clasp your hands together in front of your chest.',
      'Rotate your torso to the right, then to the left.',
      'Each rotation to both sides counts as one rep.',
    ],
    tip:
        'For more intensity, hold a water bottle. Keep your back straight, not rounded.',
  ),
  Exercise(
    id: 'mountain-climbers',
    name: 'Mountain Climbers',
    emoji: '⛰️',
    target: MuscleTarget.fullCore,
    durationSeconds: 30,
    caloriesBurned: 12,
    description:
        'A compound exercise that works your entire core while providing intense cardio to maximize fat burning.',
    steps: [
      'Start in a high plank position, hands under shoulders.',
      'Drive your right knee toward your chest.',
      'Quickly switch legs, driving your left knee in.',
      'Continue alternating at a rapid pace.',
      'Keep your hips level — don\'t let them bounce up.',
    ],
    tip:
        'Keep your core tight and back flat. The faster you go, the more calories you burn!',
  ),
  Exercise(
    id: 'plank',
    name: 'Plank Hold',
    emoji: '🧱',
    target: MuscleTarget.fullCore,
    durationSeconds: 45,
    caloriesBurned: 7,
    description:
        'The king of core exercises. Engages your entire midsection isometrically, building endurance and stability.',
    steps: [
      'Start face down on the floor.',
      'Place your forearms on the ground, elbows under shoulders.',
      'Lift your body off the ground, forming a straight line.',
      'Engage your core by pulling your belly button to your spine.',
      'Hold the position without letting your hips sag or pike.',
    ],
    tip:
        'Squeeze your glutes and quads. If your form breaks, take a brief rest and resume.',
  ),
  Exercise(
    id: 'side-plank',
    name: 'Side Plank',
    emoji: '📐',
    target: MuscleTarget.obliques,
    durationSeconds: 25,
    caloriesBurned: 6,
    description:
        'Directly targets the obliques and helps create definition along your waistline. Essential for love handle reduction.',
    steps: [
      'Lie on your side with forearm on ground, elbow under shoulder.',
      'Stack your feet on top of each other.',
      'Lift your hips off the ground, creating a straight line.',
      'Hold the position, keeping your core engaged.',
      'Switch to the other side after half the time.',
    ],
    tip:
        'Don\'t let your hips drop. Push your bottom hip toward the ceiling.',
  ),
  Exercise(
    id: 'leg-raises',
    name: 'Leg Raises',
    emoji: '🦵',
    target: MuscleTarget.lowerAbs,
    durationSeconds: 30,
    caloriesBurned: 8,
    description:
        'Targets the lower abdominals — the stubborn area below the belly button.',
    steps: [
      'Lie flat on your back with legs extended.',
      'Place your hands under your hips for support.',
      'Keeping legs straight, slowly raise them to 90 degrees.',
      'Lower your legs back down slowly, stopping just above the floor.',
      'Don\'t let your feet touch the ground between reps.',
    ],
    tip:
        'The slower you lower your legs, the more effective it is.',
  ),
  Exercise(
    id: 'flutter-kicks',
    name: 'Flutter Kicks',
    emoji: '🏊',
    target: MuscleTarget.lowerAbs,
    durationSeconds: 30,
    caloriesBurned: 9,
    description:
        'Rapid alternating leg movements that torch the lower abs while keeping constant tension on your core.',
    steps: [
      'Lie on your back with legs extended and hands under your hips.',
      'Lift both legs about 6 inches off the ground.',
      'Alternate kicking your legs up and down in a small, controlled motion.',
      'Keep your core tight and lower back pressed to the floor.',
      'Continue the flutter motion for the full duration.',
    ],
    tip:
        'Keep your lower back glued to the floor. If it lifts, raise your legs slightly higher.',
  ),
  Exercise(
    id: 'dead-bug',
    name: 'Dead Bug',
    emoji: '🐛',
    target: MuscleTarget.fullCore,
    durationSeconds: 30,
    caloriesBurned: 7,
    description:
        'An anti-extension exercise that teaches core stability. Great for all levels.',
    steps: [
      'Lie on your back with arms extended toward the ceiling.',
      'Bend your knees at 90 degrees, shins parallel to the floor.',
      'Slowly lower your right arm and left leg toward the floor.',
      'Return to start and repeat with the opposite arm and leg.',
      'Keep your lower back pressed firmly into the floor.',
    ],
    tip:
        'Think about pulling your ribs down and flattening your back. Move slowly.',
  ),
  Exercise(
    id: 'heel-touches',
    name: 'Heel Touches',
    emoji: '👟',
    target: MuscleTarget.obliques,
    durationSeconds: 30,
    caloriesBurned: 7,
    description:
        'A beginner-friendly oblique exercise. The side-bending motion targets love handles directly.',
    steps: [
      'Lie on your back with knees bent and feet flat on the floor.',
      'Arms by your sides, palms facing down.',
      'Lift your shoulders slightly off the ground.',
      'Reach your right hand toward your right heel by bending sideways.',
      'Alternate sides in a smooth rocking motion.',
    ],
    tip:
        'Keep your upper back off the ground the entire time.',
  ),
  Exercise(
    id: 'woodchoppers',
    name: 'Woodchoppers',
    emoji: '🪓',
    target: MuscleTarget.obliques,
    durationSeconds: 30,
    caloriesBurned: 10,
    description:
        'A dynamic rotational movement that engages the obliques through their full range of motion.',
    steps: [
      'Stand with feet shoulder-width apart.',
      'Clasp your hands together (or hold a weight).',
      'Rotate your torso and bring hands from high right to low left.',
      'Control the movement using your core, not your arms.',
      'Complete half reps on one side, then switch.',
    ],
    tip:
        'The power comes from your core rotation, not your arms.',
  ),
  Exercise(
    id: 'burpees',
    name: 'Burpees',
    emoji: '💥',
    target: MuscleTarget.cardio,
    durationSeconds: 30,
    caloriesBurned: 15,
    description:
        'The ultimate calorie-burning exercise. Works your entire body and skyrockets your heart rate.',
    steps: [
      'Stand with feet shoulder-width apart.',
      'Drop into a squat and place hands on the floor.',
      'Jump your feet back into a plank position.',
      'Perform a push-up (optional for beginners).',
      'Jump your feet back to your hands and explode upward.',
    ],
    tip: 'Focus on form over speed. Modify by stepping back instead of jumping if needed.',
  ),
  Exercise(
    id: 'high-knees',
    name: 'High Knees',
    emoji: '🏃',
    target: MuscleTarget.cardio,
    durationSeconds: 30,
    caloriesBurned: 12,
    description:
        'A high-intensity cardio exercise that also engages your lower abs with each knee drive.',
    steps: [
      'Stand tall with feet hip-width apart.',
      'Drive your right knee up toward your chest.',
      'Quickly switch to the left knee.',
      'Continue alternating at a jogging or sprinting pace.',
      'Pump your arms for momentum and balance.',
    ],
    tip: 'Get your knees up to hip height for maximum core engagement.',
  ),
  Exercise(
    id: 'plank-hip-dips',
    name: 'Plank Hip Dips',
    emoji: '🔀',
    target: MuscleTarget.obliques,
    durationSeconds: 30,
    caloriesBurned: 9,
    description:
        'A plank variation that adds rotational movement to target the obliques and melt love handles.',
    steps: [
      'Get into a forearm plank position.',
      'Rotate your hips to the right, dipping toward the floor.',
      'Return to center.',
      'Rotate your hips to the left, dipping toward the floor.',
      'Continue alternating sides with controlled movement.',
    ],
    tip: 'Don\'t let your hips touch the ground. Range of motion matters more than speed.',
  ),
  Exercise(
    id: 'reverse-crunches',
    name: 'Reverse Crunches',
    emoji: '🔃',
    target: MuscleTarget.lowerAbs,
    durationSeconds: 30,
    caloriesBurned: 8,
    description:
        'Targets the lower portion of the abs by curling the hips off the floor.',
    steps: [
      'Lie on your back with hands by your sides.',
      'Bend your knees and lift them over your hips.',
      'Curl your hips off the floor, bringing knees toward your chest.',
      'Slowly lower your hips back to the starting position.',
      'Focus on using your lower abs, not momentum.',
    ],
    tip: 'The movement is small but powerful. Control the curl with your abs.',
  ),
  Exercise(
    id: 'toe-touches',
    name: 'Toe Touches',
    emoji: '🤸',
    target: MuscleTarget.upperAbs,
    durationSeconds: 30,
    caloriesBurned: 8,
    description:
        'An effective upper ab exercise with maximum contraction at the top.',
    steps: [
      'Lie on your back with legs extended straight up toward the ceiling.',
      'Extend your arms toward the ceiling.',
      'Crunch up and reach your fingers toward your toes.',
      'Hold the top position for a brief squeeze.',
      'Lower back down with control.',
    ],
    tip: 'Exhale forcefully as you reach up — this helps activate deep core muscles.',
  ),
  Exercise(
    id: 'v-ups',
    name: 'V-Ups',
    emoji: '✌️',
    target: MuscleTarget.fullCore,
    durationSeconds: 25,
    caloriesBurned: 10,
    description:
        'An advanced full core exercise where your body forms a V-shape at the top.',
    steps: [
      'Lie flat on your back with arms extended overhead.',
      'Simultaneously lift your legs and upper body off the ground.',
      'Reach your hands toward your toes at the top.',
      'Your body should form a V-shape at peak contraction.',
      'Lower everything back down with control.',
    ],
    tip: 'If too hard, try bending your knees (modified V-ups) until you build strength.',
  ),
  Exercise(
    id: 'jumping-jacks',
    name: 'Jumping Jacks',
    emoji: '⭐',
    target: MuscleTarget.cardio,
    durationSeconds: 30,
    caloriesBurned: 10,
    description:
        'A classic cardio warmup that elevates your heart rate and prepares your body for core work.',
    steps: [
      'Stand with feet together and arms by your sides.',
      'Jump your feet out wide while raising arms overhead.',
      'Jump back to the starting position.',
      'Maintain a steady, rhythmic pace.',
      'Land softly on the balls of your feet.',
    ],
    tip: 'Keep your core engaged throughout for extra ab activation.',
  ),
];

Exercise getExerciseById(String id) =>
    exercises.firstWhere((e) => e.id == id);

// ===== WORKOUT PLANS =====
const workouts = <Workout>[
  Workout(
    id: 'belly-blaster',
    name: 'Belly Blaster',
    emoji: '🎯',
    difficulty: Difficulty.beginner,
    description: 'A focused routine targeting the abdominal muscles from every angle.',
    estimatedMinutes: 15,
    exerciseIds: ['crunches', 'leg-raises', 'flutter-kicks', 'plank', 'toe-touches', 'reverse-crunches'],
    quickId: 'belly',
  ),
  Workout(
    id: 'love-handle-killer',
    name: 'Love Handle Killer',
    emoji: '🔄',
    difficulty: Difficulty.beginner,
    description: 'Specifically designed to target the obliques — the muscles that define your waistline.',
    estimatedMinutes: 12,
    exerciseIds: ['bicycle-crunches', 'russian-twists', 'heel-touches', 'side-plank', 'plank-hip-dips'],
    quickId: 'love',
  ),
  Workout(
    id: 'hiit-core-burn',
    name: 'HIIT Core Burn',
    emoji: '⚡',
    difficulty: Difficulty.intermediate,
    description: 'High intensity intervals mixing cardio and core for maximum calorie burn.',
    estimatedMinutes: 20,
    exerciseIds: ['mountain-climbers', 'bicycle-crunches', 'burpees', 'plank', 'high-knees', 'russian-twists', 'v-ups', 'jumping-jacks'],
    quickId: 'hiit',
  ),
  Workout(
    id: 'full-core-assault',
    name: 'Full Core Assault',
    emoji: '🔥',
    difficulty: Difficulty.advanced,
    description: 'The ultimate 30-minute core workout hitting every part of your midsection.',
    estimatedMinutes: 30,
    exerciseIds: ['jumping-jacks', 'crunches', 'bicycle-crunches', 'mountain-climbers', 'leg-raises', 'russian-twists', 'plank', 'burpees', 'flutter-kicks', 'plank-hip-dips', 'v-ups', 'woodchoppers', 'high-knees', 'toe-touches'],
    quickId: 'full',
  ),
  Workout(
    id: 'morning-core',
    name: 'Morning Core Wake-Up',
    emoji: '🌅',
    difficulty: Difficulty.beginner,
    description: 'A gentle but effective morning routine to activate your core.',
    estimatedMinutes: 10,
    exerciseIds: ['dead-bug', 'heel-touches', 'plank', 'crunches'],
  ),
  Workout(
    id: 'oblique-destroyer',
    name: 'Oblique Destroyer',
    emoji: '💀',
    difficulty: Difficulty.advanced,
    description: 'Advanced workout laser-focused on obliques. Serious love handle elimination.',
    estimatedMinutes: 20,
    exerciseIds: ['bicycle-crunches', 'russian-twists', 'side-plank', 'woodchoppers', 'plank-hip-dips', 'heel-touches', 'v-ups'],
  ),
  Workout(
    id: 'lower-belly-fix',
    name: 'Lower Belly Fix',
    emoji: '⬇️',
    difficulty: Difficulty.intermediate,
    description: 'Targets the stubborn lower abdominal area with proven exercises.',
    estimatedMinutes: 15,
    exerciseIds: ['leg-raises', 'flutter-kicks', 'reverse-crunches', 'mountain-climbers', 'dead-bug', 'high-knees'],
  ),
  Workout(
    id: 'tabata-core',
    name: 'Tabata Core Blast',
    emoji: '💣',
    difficulty: Difficulty.advanced,
    description: 'Tabata-style 20-on/10-off intervals for extreme calorie burn.',
    estimatedMinutes: 16,
    exerciseIds: ['mountain-climbers', 'bicycle-crunches', 'burpees', 'russian-twists', 'high-knees', 'plank-hip-dips', 'v-ups', 'flutter-kicks'],
  ),
];

// ===== ACHIEVEMENTS =====
final achievements = <Achievement>[
  Achievement(id: 'first', name: 'First Step', icon: '👣', description: 'Complete your first workout', condition: (p) => p.totalWorkouts >= 1),
  Achievement(id: '5w', name: 'Dedicated', icon: '⭐', description: 'Complete 5 workouts', condition: (p) => p.totalWorkouts >= 5),
  Achievement(id: '10w', name: 'Committed', icon: '🏅', description: 'Complete 10 workouts', condition: (p) => p.totalWorkouts >= 10),
  Achievement(id: '25w', name: 'Warrior', icon: '⚔️', description: 'Complete 25 workouts', condition: (p) => p.totalWorkouts >= 25),
  Achievement(id: '50w', name: 'Legend', icon: '👑', description: 'Complete 50 workouts', condition: (p) => p.totalWorkouts >= 50),
  Achievement(id: 's3', name: 'On Fire', icon: '🔥', description: '3-day streak', condition: (p) => p.bestStreak >= 3),
  Achievement(id: 's7', name: 'Unstoppable', icon: '💎', description: '7-day streak', condition: (p) => p.bestStreak >= 7),
  Achievement(id: 's14', name: 'Machine', icon: '🤖', description: '14-day streak', condition: (p) => p.bestStreak >= 14),
  Achievement(id: 's30', name: 'Immortal', icon: '🏆', description: '30-day streak', condition: (p) => p.bestStreak >= 30),
  Achievement(id: 'c500', name: 'Calorie Crusher', icon: '🔥', description: 'Burn 500 calories', condition: (p) => p.totalCalories >= 500),
  Achievement(id: 'c2k', name: 'Inferno', icon: '🌋', description: 'Burn 2000 calories', condition: (p) => p.totalCalories >= 2000),
  Achievement(id: 'm120', name: 'Time Master', icon: '⏰', description: '120 total minutes', condition: (p) => p.totalMinutes >= 120),
];

// ===== MOTIVATION QUOTES =====
const motivationQuotes = [
  "Abs are made in the kitchen and revealed in the gym. You're doing the gym part — keep going! 💪",
  "Every rep brings you closer to your goal. The only bad workout is the one that didn't happen.",
  "Your love handles don't stand a chance against your determination. 🔥",
  "Consistency beats intensity. Show up every day, even if it's just for 10 minutes.",
  "The pain you feel today will be the strength you feel tomorrow.",
  "A 30-minute workout is 2% of your day. No excuses.",
  "Sweat is just fat crying. Make it weep! 💧",
  "Strong core, strong life. Everything connects through your center.",
  "You're one workout away from a better mood. Let's get it! 😤",
  "Discipline is choosing between what you want now and what you want most.",
];
