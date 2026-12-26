// Small files in the documented shape of each app's export, written by
// hand for the tests. No real export is in them.

/// Hevy in kilograms: a warm-up with an RPE that must be dropped, a drop
/// set, a set to failure, a timed plank, a run with a distance, and an
/// exercise name with a comma inside quotes.
const hevyKg = '''
"title","start_time","end_time","description","exercise_title","superset_id","exercise_notes","set_index","set_type","weight_kg","reps","distance_km","duration_seconds","rpe"
"Push Day","7 Mar 2024, 18:20","7 Mar 2024, 19:35","Felt strong","Bench Press (Barbell)",,"Pause on chest",0,"warmup",60,10,,,7
"Push Day","7 Mar 2024, 18:20","7 Mar 2024, 19:35","Felt strong","Bench Press (Barbell)",,"Pause on chest",1,"normal",100,5,,,8.5
"Push Day","7 Mar 2024, 18:20","7 Mar 2024, 19:35","Felt strong","Bench Press (Barbell)",,"Pause on chest",2,"failure",100,4,,,
"Push Day","7 Mar 2024, 18:20","7 Mar 2024, 19:35","Felt strong","Bench Press (Barbell)",,"Pause on chest",3,"dropset",80,8,,,
"Push Day","7 Mar 2024, 18:20","7 Mar 2024, 19:35","Felt strong","Plank",,,0,"normal",,,,60,
"Push Day","7 Mar 2024, 18:20","7 Mar 2024, 19:35","Felt strong","Zercher Hold, Heavy",,,0,"normal",80,,,30,
"Easy Run","9 Mar 2024, 07:05","9 Mar 2024, 07:40",,"Running",,,0,"normal",,,5.2,1800,
''';

/// Hevy for a lifter in pounds.
const hevyLb = '''
title,start_time,end_time,description,exercise_title,superset_id,exercise_notes,set_index,set_type,weight_lbs,reps,distance_miles,duration_seconds,rpe
Legs,"2024-03-08 17:00:00","2024-03-08 18:00:00",,Squat (Barbell),,,0,normal,225,5,,,
Legs,"2024-03-08 17:00:00","2024-03-08 18:00:00",,Squat (Barbell),,,1,normal,225,5,,,
''';

/// Strong as older apps write it: commas, the lifter's units, a duration
/// like `1h 5m`, `W`, `D` and `F` set orders and the same exercise twice.
const strongOld = '''
Date,Workout Name,Duration,Exercise Name,Set Order,Weight,Reps,Distance,Seconds,Notes,Workout Notes,RPE
2023-01-15 08:30:00,Upper A,1h 5m,Overhead Press (Barbell),W,45,10,0,0,,Gym was busy,
2023-01-15 08:30:00,Upper A,1h 5m,Overhead Press (Barbell),1,95,5,0,0,Grindy,Gym was busy,9
2023-01-15 08:30:00,Upper A,1h 5m,Overhead Press (Barbell),D,65,10,0,0,,Gym was busy,
2023-01-15 08:30:00,Upper A,1h 5m,Pull Up,1,0,8,0,0,,Gym was busy,
2023-01-15 08:30:00,Upper A,1h 5m,Pull Up,F,0,6,0,0,,Gym was busy,
2023-01-15 08:30:00,Upper A,1h 5m,Overhead Press (Barbell),2,95,5,0,0,,Gym was busy,
2023-01-17 18:00:00,Lower A,45m,Deadlift (Barbell),1,315,3,0,0,,,
''';

/// Strong as newer apps write it: semicolons, numbered workouts, units in
/// the column names, the duration in seconds and rows that are no set.
const strongNew = '''
"Workout #";"Date";"Workout Name";"Duration (sec)";"Exercise Name";"Set Order";"Weight (kg)";"Reps";"RPE";"Distance (meters)";"Seconds";"Notes";"Workout Notes"
"1";"2024-05-02 07:00:00";"Morning";"3600";"Bench Press (Barbell)";"Note";"";"";"";"";"";"Elbows in";""
"1";"2024-05-02 07:00:00";"Morning";"3600";"Bench Press (Barbell)";"1";"82,5";"8";"8";"";"";"";""
"1";"2024-05-02 07:00:00";"Morning";"3600";"Bench Press (Barbell)";"Rest Timer";"";"";"";"";"120";"";""
"1";"2024-05-02 07:00:00";"Morning";"3600";"Rowing (Machine)";"1";"";"";"";"2000";"480";"";""
''';

/// FitNotes on Android: a unit on every row, mixed kg and lbs, the time
/// of a set as `H:MM:SS` and a comment on a set.
const fitNotesAndroid = '''
Date,Exercise,Category,Weight,Weight Unit,Reps,Distance,Distance Unit,Time,Comment
2020-12-30,Flat Barbell Bench Press,Chest,100.0,kgs,5,,,,
2020-12-30,Flat Barbell Bench Press,Chest,225.0,lbs,3,,,,Felt heavy
2020-12-30,Hanging Knee Raise,Abs,,,12,,,,
2020-12-30,Treadmill,Cardio,,,,3.0,km,0:20:00,
2020-12-31,Plank,Abs,,,,,,0:01:30,
2020-12-31,,Abs,,,10,,,,
''';

/// An older FitNotes on Android: the unit in the weight column's name.
const fitNotesAndroidOld = '''
Date,Exercise,Category,Weight (lbs),Reps,Distance,Distance Unit,Time
2019-06-01,Barbell Curl,Biceps,65,10,,,
''';

/// FitNotes 2 on iOS: both weight columns, notes and a kind of set.
const fitNotesIos = '''
Date,Exercise,Category,Weight (kg),Weight (lbs),Reps,Distance,Distance Unit,Time,Notes,Kind
2024-03-07,Cable Fly,Chest,10,22.05,15,,,,,Warm Up
2024-03-07,Cable Fly,Chest,20,44.09,12,,,,Slow negatives,Working
2024-03-07,Cable Fly,Chest,15,33.07,10,,,,,Drop Set
''';

/// Fitbod: two trainings and two walks its phone counted.
const fitbod = '''
Date,Exercise,Reps,Weight(kg),Duration(s),Distance(m),Incline,Resistance,isWarmup,Note,multiplier
2021-06-04 17:00:00 +0000,Dumbbell Row, 10,22.5,0.0,0.0,0.0,0.0,false,, 2.0
2021-06-03 06:30:11 +0000,Walking, 0,0.0,1200.0,1534.2748,0.0,0.0,false,, 0.0
2021-06-02 12:10:40 +0000,Walking, 0,0.0,640.0,812.5,0.0,0.0,false,, 0.0
2021-06-01 16:40:09 +0000,Cable Row, 12,30.0,0.0,0.0,0.0,0.0,true,, 1.0
2021-06-01 16:40:09 +0000,Cable Row, 8,55.0,0.0,0.0,0.0,0.0,false,, 1.0
2021-06-01 16:40:09 +0000,Jumping Jack, 40,0.0,60.0,0.0,0.0,0.0,false,, 1.0
''';
