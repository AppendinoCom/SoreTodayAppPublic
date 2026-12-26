/// Names Fitbod gives its exercises, with the library entry each one
/// means, where matching by words finds none or the wrong one. `null`
/// is an exercise the library does not have, although another of its
/// entries has nearly the same name. Only names whose movement and
/// equipment are both known are here; Fitbod's `Calf Raise` is not, as it
/// is logged with and without a weight. Extend this table to match more.
const fitbodNames = <String, String?>{
  'Walking': 'Walk',
  'Cable Row': 'Cable Seated Row',
  'Dumbbell Row': 'Dumbbell One Arm Bent-Over Row',
  'TRX Row': 'Suspended Row',
  'Upright Row': 'Barbell Upright Row',
  'Wide Grip Lat Pulldown': 'Cable Bar Lateral Pulldown',
  'V-Bar Pulldown': 'Cable Lateral Pulldown with V-Bar',
  'Single Arm Lat Pulldown': 'Cable One Arm Pulldown',
  'Dumbbell Back Fly': 'Dumbbell Reverse Fly',
  'Cable Rear Delt Fly': 'Cable Standing Cross-Over High Reverse Fly',
  'Cable Face Pull': 'Cable Standing Rear Delt Row (With Rope)',
  'Barbell Shoulder Press': 'Barbell Standing Wide Military Press',
  'Seated Barbell Shoulder Press': 'Barbell Seated Overhead Press',
  'Standing Dumbbell Shoulder Press': 'Dumbbell Standing Overhead Press',
  'Front Plate Raise': 'Weighted Front Raise',
  'Cable Crossover Fly': 'Cable Standing Fly',
  'Push Up on Knees': 'Kneeling Push-Up',
  'Tricep Push Up': 'Close-Grip Push-Up',
  'Bench Dip': 'Bench Dip (Knees Bent)',
  'Cable Tricep Pushdown': 'Cable Pushdown',
  'Cable Rope Tricep Extension': 'Cable Pushdown (With Rope Attachment)',
  'Cable Rope Overhead Triceps Extension':
      'Cable Overhead Triceps Extension (Rope Attachment)',
  'EZ-Bar Overhead Tricep Extension': 'EZ Barbell Seated Triceps Extension',
  'Dumbbell Tricep Extension': 'Dumbbell Seated Triceps Extension',
  'Dumbbell Skullcrusher': 'Dumbbell Lying Triceps Extension',
  'Cable Bicep Curl': 'Cable Curl',
  'Barbell Bicep Drag Curl': 'Barbell Drag Curl',
  'Reverse Dumbbell Curl': 'Dumbbell Standing Reverse Curl',
  'Lunge': 'Forward Lunge',
  'Bulgarian Split Squat': 'Dumbbell Single Leg Split Squat',
  'Dumbbell Bulgarian Split Squat': 'Dumbbell Single Leg Split Squat',
  'Lying Hamstrings Curl': 'Machine Lying Leg Curl',
  'Stiff-Legged Barbell Good Morning': 'Barbell Stiff Leg Good Morning',
  'Hip Thrust': 'Glute Bridge Two Legs on Bench',
  'Barbell Hip Thrust': 'Barbell Glute Bridge Two Legs on Bench',
  'Single Leg Glute Bridge': 'Single Leg Bridge with Outstretched Leg',
  'Smith Machine Calf Raise': 'Smith Machine Standing Leg Calf Raise',
  'Standing Machine Calf Press': 'Machine Standing Calf Raise',
  'Ab Crunch Machine': 'Machine Seated Crunch',
  'Exercise Ball Crunch': 'Crunch (On Stability Ball)',
  // The library's name for the bicycle crunch on the floor.
  'Bicycle Crunch': 'Air Bike',
  'Leg Pull-In': 'Leg Pull In Flat Bench',
  'Side Plank': 'Side Bridge (v2)',
  'Stability Ball Hyperextension': 'Back Extension on Exercise Ball',
  // Both with a barbell, which the library has only with dumbbells.
  'Push Press': null,
  'Clean': null,
};
