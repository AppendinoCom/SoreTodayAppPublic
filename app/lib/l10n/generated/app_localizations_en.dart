// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'Sore Today';

  @override
  String get ppSearchHint => 'Search by name';

  @override
  String ppCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count plans',
      one: '1 plan',
    );
    return '$_temp0';
  }

  @override
  String ppShowResults(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Show $count plans',
      one: 'Show 1 plan',
      zero: 'No plan fits',
    );
    return '$_temp0';
  }

  @override
  String get ppType => 'Type';

  @override
  String get ppTypePrograms => 'Programs';

  @override
  String get ppTypeOneMuscle => 'One muscle group';

  @override
  String get ppTypeRoutines => 'Routines';

  @override
  String get ppDays => 'Days a week';

  @override
  String ppDaysOf(String days) {
    return '$days days a week';
  }

  @override
  String ppOr(String first, String last) {
    return '$first or $last';
  }

  @override
  String get ppFor => 'Who it is for';

  @override
  String get ppForAnyone => 'Anyone';

  @override
  String get ppForWomen => 'Women';

  @override
  String get ppForMen => 'Men';

  @override
  String get ppMadeForWomen => 'For women';

  @override
  String get ppMadeForMen => 'For men';

  @override
  String get ppAllLevels => 'All levels';

  @override
  String ppLevelRange(String from, String to) {
    return '$from to $to';
  }

  @override
  String get ppNothingTitle => 'No plan fits all of this';

  @override
  String ppNothingLeaveOut(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Leave one of these out:',
      one: 'Leave this out:',
    );
    return '$_temp0';
  }

  @override
  String get ppNothingMore => 'Try another name or fewer filters.';

  @override
  String get ppInRoutines => 'In your routines';

  @override
  String get ppFolderOwned =>
      'You already have routines from this folder. Adding it again makes a copy and leaves yours as they are.';

  @override
  String get ppPlanOwned =>
      'You already have this. Adding it again makes a copy and leaves yours as it is.';

  @override
  String ppAddFolder(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Add folder with $count routines',
      one: 'Add folder with 1 routine',
    );
    return '$_temp0';
  }

  @override
  String get ppFolderLoadFailed => 'This folder could not be read.';

  @override
  String get ppAddCopy => 'Add another copy';

  @override
  String ppAddRoutine(String name) {
    return 'Add $name';
  }

  @override
  String bpDaysPerWeek(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days a week',
      one: '1 day a week',
    );
    return '$_temp0';
  }

  @override
  String bpDaysPerWeekRange(int fewest, int most) {
    return '$fewest–$most days a week';
  }

  @override
  String get bpOwned => 'In your programs';

  @override
  String get bpOwnedNote =>
      'You already have this program. Your copy keeps your weeks, cycles and workouts.';

  @override
  String get bpStart => 'Start program';

  @override
  String get bpOpen => 'Open my program';

  @override
  String bpWeekOf(String unit, int week, String label) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'Cycle',
      'other': 'Week',
    });
    return '$_temp0 $week · $label';
  }

  @override
  String get bpLoadFailed => 'This program could not be read.';

  @override
  String get weekPlanTitle => 'Week plan';

  @override
  String get weekThisWeek => 'This week';

  @override
  String get weekEdit => 'Edit plan';

  @override
  String get weekRestDay => 'Rest day';

  @override
  String get weekToday => 'Today';

  @override
  String get weekStart => 'Start';

  @override
  String weekStartRoutine(String routine) {
    return 'Start $routine';
  }

  @override
  String get weekDone => 'Done';

  @override
  String get weekDoneToday => 'Done today';

  @override
  String weekMovedFrom(String day) {
    return 'Moved from $day';
  }

  @override
  String weekMovedTo(String day) {
    return 'Moved to $day';
  }

  @override
  String get weekMove => 'Move to another day';

  @override
  String weekMoveTitle(String routine) {
    return 'Move $routine to';
  }

  @override
  String get weekMoveHere => 'Move a workout here';

  @override
  String get weekMoveHereTitle => 'Which workout?';

  @override
  String get weekMoveHint => 'Only this week changes';

  @override
  String get weekUndoMoves => 'Undo this week\'s moves';

  @override
  String get weekPlanYourWeek => 'Plan your week';

  @override
  String get weekPlanYourWeekHint =>
      'Give your training days a routine each, and Today knows what\'s up.';

  @override
  String get weekEditorHint =>
      'Pick a routine for each day you train; the other days are rest days. Moving a workout on Today changes only that week.';

  @override
  String get weekProgramNote =>
      'You follow a program now, so Today shows its days. The week plan takes over when no program runs or yours is paused.';

  @override
  String weekTrainingDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count training days a week',
      one: '1 training day a week',
      zero: 'No training days yet',
    );
    return '$_temp0';
  }

  @override
  String get weekRoutines => 'Your routines';

  @override
  String get weekNoRoutines =>
      'Make a routine first; the week plan is built from your routines.';

  @override
  String get bodyTitle => 'Body weight';

  @override
  String get bodyLatest => 'Latest';

  @override
  String get bodyLog => 'Log weight';

  @override
  String get bodyLogFirst => 'Log your body weight';

  @override
  String get bodyLogFirstHint => 'Follow it over time and toward a goal';

  @override
  String get bodyNewTitle => 'New weigh-in';

  @override
  String get bodyEditTitle => 'Edit weigh-in';

  @override
  String bodyWeightField(String unit) {
    return 'Weight ($unit)';
  }

  @override
  String get bodyDate => 'Date';

  @override
  String get bodyInvalid => 'Enter a weight';

  @override
  String get bodyReplaces => 'This replaces the weigh-in of that day.';

  @override
  String get bodySave => 'Save';

  @override
  String get bodyDelete => 'Delete weigh-in';

  @override
  String get bodyDeleted => 'Weigh-in deleted';

  @override
  String get bodyHistory => 'Weigh-ins';

  @override
  String get bodyEmpty => 'No weigh-ins yet.';

  @override
  String get bodyChartNeedsTwo =>
      'The chart shows up after the second weigh-in.';

  @override
  String get bodyToday => 'Today';

  @override
  String get bodyYesterday => 'Yesterday';

  @override
  String get bodyGoalTitle => 'Goal weight';

  @override
  String get bodyGoalHint =>
      'Changes toward it show in green, away from it in amber.';

  @override
  String get bodyGoalNone => 'No goal set';

  @override
  String bodyGoalIs(String weight) {
    return 'Goal $weight';
  }

  @override
  String bodyGoalLeft(String amount) {
    return '$amount to go';
  }

  @override
  String get bodyGoalReached => 'reached';

  @override
  String get bodyGoalClear => 'Remove goal';

  @override
  String get bodyAreaTitle => 'Body';

  @override
  String get bodyTabWeight => 'Weight';

  @override
  String get bodyTabMeasurements => 'Measurements';

  @override
  String get bodyTabPhotos => 'Photos';

  @override
  String get measureBodyFat => 'Body fat';

  @override
  String get measureNeck => 'Neck';

  @override
  String get measureShoulders => 'Shoulders';

  @override
  String get measureChest => 'Chest';

  @override
  String get measureWaist => 'Waist';

  @override
  String get measureHips => 'Hips';

  @override
  String get measureBicepsLeft => 'Left biceps';

  @override
  String get measureBicepsRight => 'Right biceps';

  @override
  String get measureForearmLeft => 'Left forearm';

  @override
  String get measureForearmRight => 'Right forearm';

  @override
  String get measureThighLeft => 'Left thigh';

  @override
  String get measureThighRight => 'Right thigh';

  @override
  String get measureCalfLeft => 'Left calf';

  @override
  String get measureCalfRight => 'Right calf';

  @override
  String get measureLog => 'Log measurements';

  @override
  String get measureNewTitle => 'New measurements';

  @override
  String get measureNewHint =>
      'Fill in what you measured; leave the rest blank.';

  @override
  String get measureEditTitle => 'Edit measurement';

  @override
  String get measureEmpty =>
      'No measurements yet. Measure now and then to see how your body changes.';

  @override
  String get measureNever => 'Not measured';

  @override
  String get measureInvalid => 'Enter a sensible value';

  @override
  String get measureReplaces => 'Replaces what you logged that day.';

  @override
  String get measureDelete => 'Delete measurement';

  @override
  String get measureDeleted => 'Measurement deleted';

  @override
  String get measureHistory => 'History';

  @override
  String get measureChartNeedsTwo =>
      'The chart shows up after the second measurement.';

  @override
  String get photoAdd => 'Add photo';

  @override
  String get photoTake => 'Take a photo';

  @override
  String get photoPick => 'Choose from library';

  @override
  String get photoPrivacy =>
      'Progress photos stay on this phone. They are never uploaded, synced or put in this app\'s backups and exports.';

  @override
  String get photoEmpty =>
      'No progress photos yet. Take one in the same light and pose every few weeks.';

  @override
  String get photoPoseFront => 'Front';

  @override
  String get photoPoseSide => 'Side';

  @override
  String get photoPoseBack => 'Back';

  @override
  String get photoPoseNone => 'No pose';

  @override
  String get photoPose => 'Pose';

  @override
  String get photoNewTitle => 'New progress photo';

  @override
  String get photoEditTitle => 'Photo';

  @override
  String get photoCompare => 'Compare';

  @override
  String get photoCompareNeedsTwo =>
      'Add photos on two different days to compare them.';

  @override
  String get photoDelete => 'Delete photo';

  @override
  String get photoDeleteConfirm =>
      'Delete this photo from your phone? This cannot be undone.';

  @override
  String get photoCancel => 'Cancel';

  @override
  String get photoDeleted => 'Photo deleted';

  @override
  String get photoFailed =>
      'Could not add the photo. Allow camera or photo access in the phone\'s settings.';

  @override
  String get healthAppleHealth => 'Apple Health';

  @override
  String get healthConnect => 'Health Connect';

  @override
  String healthSync(String store) {
    return 'Sync with $store';
  }

  @override
  String get healthUnavailable => 'Not available on this device.';

  @override
  String get healthNeedsInstall =>
      'Install or update Health Connect to use it.';

  @override
  String healthDenied(String store) {
    return 'No access was granted. You can allow it in $store.';
  }

  @override
  String get wellnessAllow => 'Allow sleep and heart data';

  @override
  String get wellnessAllowHint =>
      'Sleep, HRV, heart rate, breathing, SpO₂, temperature. Read only.';

  @override
  String get wellnessDelete => 'Delete wellness data';

  @override
  String wellnessDeleteHint(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days stored',
      one: '1 day stored',
      zero: 'Nothing stored',
    );
    return '$_temp0';
  }

  @override
  String get wellnessDeleteTitle => 'Delete wellness data?';

  @override
  String wellnessDeleteBody(String store) {
    return 'This removes every stored night and check-in from this phone and, when you sync, from your account. Your workouts and body weight stay. $store keeps its own data.';
  }

  @override
  String hbUse(String store) {
    return 'Use $store';
  }

  @override
  String hbUseSub(String store) {
    return 'Read your weight from $store, or log it here';
  }

  @override
  String hbOffer(String store) {
    return 'Have a scale or another app that saves to $store? Read your weight, body fat and lean mass from there. They stay on this phone.';
  }

  @override
  String hbOn(String store) {
    return 'Weight, body fat and lean mass come from $store and stay on this phone. A weight you log here wins its day.';
  }

  @override
  String hbNothing(String store) {
    return 'Nothing came from $store. If it has your weight, check that Sore Today may read it: in the Health app, your profile, then Apps.';
  }

  @override
  String hbNothingAndroid(String store) {
    return 'Nothing came from $store. If it has your weight, check that Sore Today may read it in $store\'s app permissions.';
  }

  @override
  String hbNothingSub(String store) {
    return 'Nothing in $store yet. Log your weight here';
  }

  @override
  String hbFailed(String store) {
    return 'Could not open $store';
  }

  @override
  String hbFrom(String store) {
    return '$store';
  }

  @override
  String hbSheetFromStore(String store) {
    return 'This weight is from $store; change or delete it there. A weight you save here takes its place for this day.';
  }

  @override
  String hbStop(String store) {
    return 'Stop reading from $store';
  }

  @override
  String get hbComposition => 'Body composition';

  @override
  String get hbBodyFat => 'Body fat';

  @override
  String get hbLeanMass => 'Lean mass';

  @override
  String get hbFatMass => 'Fat mass';

  @override
  String get hbFatMassHint => 'Weight times body fat, on days that have both.';

  @override
  String hbChangeSince(String change, String day) {
    return '$change since $day';
  }

  @override
  String hbNoneRecent(String day) {
    return '$day · none in the last 3 months';
  }

  @override
  String get hbReadAll => 'Read everything again';

  @override
  String hbReadingNow(String store) {
    return 'Reading $store…';
  }

  @override
  String get hbReadJustNow => 'Updated just now';

  @override
  String get hbReadUnderMinute => 'Last read less than a minute ago';

  @override
  String hbReadMinutesAgo(int minutes) {
    return 'Last read $minutes min ago';
  }

  @override
  String hbReadHoursAgo(int hours) {
    return 'Last read $hours h ago';
  }

  @override
  String hbReadOn(String day) {
    return 'Last read $day';
  }

  @override
  String hbReadNothingNew(String store) {
    return 'Nothing new in $store';
  }

  @override
  String hbReadNew(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count new readings',
      one: '1 new reading',
    );
    return '$_temp0';
  }

  @override
  String hbReadFailed(String store) {
    return 'Couldn\'t read $store just now. Pull down to try again.';
  }

  @override
  String get hbSumWeight => 'Weight';

  @override
  String hbSumCount(String name, int count) {
    return '$name $count';
  }

  @override
  String hbSumRange(String name, int count, String from, String to) {
    return '$name $count ($from – $to)';
  }

  @override
  String hbSumLeftOut(int count) {
    return '$count left out as unlikely';
  }

  @override
  String hbSumTitle(String store, String parts) {
    return 'Read from $store: $parts';
  }

  @override
  String get remindGroup => 'Plan and reminders';

  @override
  String get remindWeekPlanHint => 'A routine for each training day';

  @override
  String get remindWorkout => 'Workout reminder';

  @override
  String get remindWorkoutHint =>
      'On days with a workout planned that hasn\'t started yet';

  @override
  String get remindTime => 'Remind at';

  @override
  String get remindDenied =>
      'Notifications are off for Sore Today. Allow them in the system settings.';

  @override
  String get remindTitle => 'Time to train';

  @override
  String get remindBody => 'A workout is planned for today.';

  @override
  String get remindKeepAwake => 'Keep the screen on';

  @override
  String get ciRemindTitle => 'Morning check-in';

  @override
  String get ciRemindBody => 'How do you feel today? Three quick questions.';

  @override
  String get ciRemindRow => 'Check-in reminder';

  @override
  String ciRemindAt(String time) {
    return 'Remind me at $time';
  }

  @override
  String get ciRemindHint =>
      'One notification while today\'s check-in is open.';

  @override
  String get ciRemindNeedsCheckIn => 'Goes off while the daily check-in is on.';

  @override
  String get remindKeepAwakeHint => 'While a workout is open';

  @override
  String get rtFreeWorkout => 'Free workout';

  @override
  String get rtEmptyWorkoutTitle => 'Add your first exercise';

  @override
  String get rtEmptyWorkoutBody =>
      'Train what you like today. When you finish, you can keep it as a routine.';

  @override
  String get rtReorderExercises => 'Reorder exercises';

  @override
  String get rtReorder => 'Reorder';

  @override
  String get rtReorderHint => 'Drag an exercise to where you want it.';

  @override
  String get rtDiscardWorkout => 'Discard workout';

  @override
  String get workoutPause => 'Pause workout';

  @override
  String get workoutResumeAction => 'Resume workout';

  @override
  String get workoutPaused => 'Paused';

  @override
  String get workoutPausedBody =>
      'The workout clock and the rest timer stand still.';

  @override
  String get workoutResume => 'Resume';

  @override
  String get rtDiscardWorkoutTitle => 'Discard this workout?';

  @override
  String get rtDiscardWorkoutBody => 'Everything logged in it will be deleted.';

  @override
  String get rtSaveAsRoutine => 'Save as routine';

  @override
  String get rtRoutineSaved => 'Saved to your routines';

  @override
  String get rtUpdateRoutine => 'Update routine';

  @override
  String get rtUpdateRoutineBody =>
      'You trained it differently than the routine says.';

  @override
  String get rtRoutineUpdated => 'Routine updated';

  @override
  String get rtRoutineName => 'Routine name';

  @override
  String get rtRoutineNameHint => 'e.g. Upper body';

  @override
  String get rtSegmentProgram => 'Program';

  @override
  String get rtSegmentRoutines => 'Routines';

  @override
  String get rtNoRoutinesTitle => 'No routines yet';

  @override
  String get rtNoRoutinesBody =>
      'A routine is a workout you repeat: exercises with their sets. Build your own or start from a template.';

  @override
  String get rtNewRoutine => 'New routine';

  @override
  String get rtEditRoutine => 'Edit routine';

  @override
  String get rtRoutineEmptyBody => 'Add the exercises this routine is made of.';

  @override
  String get rtRoutinesHint => 'Tap a routine to see it · drag to reorder';

  @override
  String get rtBrowseTemplates => 'Ready-made routines';

  @override
  String get rtStart => 'Start';

  @override
  String get rtStartWorkout => 'Start workout';

  @override
  String get rtRoutineOptions => 'Routine options';

  @override
  String get rtNewFolder => 'New folder';

  @override
  String get rtFolderName => 'Folder name';

  @override
  String get rtRenameFolder => 'Rename folder';

  @override
  String get rtRenameFolderAction => 'Rename';

  @override
  String get rtDeleteFolder => 'Delete folder';

  @override
  String rtDeleteFolderTitle(String name) {
    return 'Delete $name?';
  }

  @override
  String get rtDeleteFolderBody =>
      'The folder goes; its routines stay, outside any folder.';

  @override
  String get rtFolderOptions => 'Folder options';

  @override
  String get rtNotInFolder => 'Not in a folder';

  @override
  String get rtMoveToFolder => 'Move to folder';

  @override
  String get rtNoFolder => 'No folder';

  @override
  String rtFolderCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count routines',
      one: '1 routine',
      zero: 'Empty',
    );
    return '$_temp0';
  }

  @override
  String rtCollapseFolder(String name) {
    return 'Collapse $name';
  }

  @override
  String rtExpandFolder(String name) {
    return 'Expand $name';
  }

  @override
  String get rtFoldersHint =>
      'Tap a routine to see it · drag routines and folders to reorder or move them';

  @override
  String get rtDeleteRoutine => 'Delete';

  @override
  String rtDeleteRoutineTitle(String name) {
    return 'Delete $name?';
  }

  @override
  String get rtDeleteRoutineBody =>
      'Workouts you did with it stay in your history.';

  @override
  String get rtRoutineNotFound => 'This routine is no longer here.';

  @override
  String rtLastTrained(String date) {
    return 'Last trained $date';
  }

  @override
  String get rtAddToRoutines => 'Add to my routines';

  @override
  String get rtAddToPrograms => 'Add to my programs';

  @override
  String rtRoutineAdded(String name) {
    return '$name added to your routines';
  }

  @override
  String rtProgramStarted(String name) {
    return '$name is now your program';
  }

  @override
  String rtDayCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days',
      one: '1 day',
    );
    return '$_temp0';
  }

  @override
  String get rtStartEmptyWorkout => 'Start empty workout';

  @override
  String get rtTodayTitle => 'Ready to train?';

  @override
  String get rtMyRoutines => 'My routines';

  @override
  String get rtAllRoutines => 'All routines';

  @override
  String get rtWorkoutInProgress => 'Workout in progress';

  @override
  String get rtOtherWorkout => 'Other workout';

  @override
  String get rtOtherWorkoutBody =>
      'Train something else today. Your program stays where it is.';

  @override
  String get rtOpenWorkoutTitle => 'A workout is in progress';

  @override
  String rtOpenWorkoutBody(String name) {
    return '$name is not finished yet.';
  }

  @override
  String get rtFinishAndStartNew => 'Finish it and start new';

  @override
  String get rtContinueWorkout => 'Continue workout';

  @override
  String get leaveWorkoutTitle => 'Leave this workout?';

  @override
  String get leaveWorkoutBody =>
      'It keeps running until you finish or discard it.';

  @override
  String get keepWorkoutRunning => 'Keep workout running';

  @override
  String get workoutInProgressResume => 'Resume';

  @override
  String get workoutPausedBarTitle => 'Workout paused';

  @override
  String get workoutPausedBarOpen => 'Open';

  @override
  String get workoutInProgressBarHint => 'Open the workout in progress';

  @override
  String rtPausedBodyPlain(String day) {
    return 'Your place is kept: $day is up next when you come back.';
  }

  @override
  String get editProgramTitle => 'Edit program';

  @override
  String get editDayTitle => 'Edit day';

  @override
  String get editEdit => 'Edit';

  @override
  String get editClose => 'Close';

  @override
  String get editDone => 'Done';

  @override
  String get editAdd => 'Add';

  @override
  String get editCreate => 'Create';

  @override
  String get editSaved => 'Program saved';

  @override
  String get editFewer => 'Fewer';

  @override
  String get editMore => 'More';

  @override
  String get editDragHandle => 'Drag to reorder';

  @override
  String get editDuplicate => 'Duplicate';

  @override
  String editCopyName(String name) {
    return '$name (copy)';
  }

  @override
  String get editDiscard => 'Discard';

  @override
  String get editDiscardTitle => 'Discard your changes?';

  @override
  String get editDiscardBody => 'What you changed here has not been saved.';

  @override
  String get unsavedTitle => 'Save your changes?';

  @override
  String get unsavedKeepEditing => 'Keep editing';

  @override
  String get editCannotSave =>
      'This cannot be saved yet. Check the names of the program and its days.';

  @override
  String get editNameRequired => 'Give it a name.';

  @override
  String get editProblemProgramName => 'The program needs a name';

  @override
  String get editProblemDayName => 'Every day needs a name';

  @override
  String get editProblemNoDays => 'Add at least one day';

  @override
  String get editDayName => 'Day name';

  @override
  String get editExtraSets => 'Extra sets allowed';

  @override
  String get editDayHint =>
      'Tap for sets · hold or drag to reorder · swipe to remove';

  @override
  String get editDayEmptyTitle => 'No exercises yet';

  @override
  String get editDayEmptyBody => 'Until you add one this is a rest day.';

  @override
  String get editAddExercise => 'Add exercise';

  @override
  String get editExerciseOptions => 'Exercise options';

  @override
  String get editSets => 'Edit sets';

  @override
  String get editReplaceExercise => 'Replace exercise';

  @override
  String get editSupersetWithNext => 'Superset with the next one';

  @override
  String get editLeaveSuperset => 'Take out of the superset';

  @override
  String get editSupersetOptions => 'Superset options';

  @override
  String get editSupersetAdd => 'Add exercise to superset';

  @override
  String get editSupersetUnlink => 'Unlink';

  @override
  String get editSupersetRemove => 'Remove superset';

  @override
  String get editSupersetRemoved => 'Superset removed.';

  @override
  String get editSupersetHelp =>
      'One set of each exercise in turn is a round, then the rest.';

  @override
  String get editRounds => 'Rounds';

  @override
  String get editRoundRest => 'Rest after each round';

  @override
  String editRoundNumber(int number) {
    return 'Round $number';
  }

  @override
  String get editAddRound => 'Add round';

  @override
  String get editRemoveRound => 'Remove round';

  @override
  String editSupersetRounds(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count rounds',
      one: '1 round',
    );
    return '$_temp0';
  }

  @override
  String editSupersetRest(String rest) {
    return 'rest $rest after each round';
  }

  @override
  String get editRemoveExercise => 'Remove';

  @override
  String editExerciseRemoved(String name) {
    return '$name removed';
  }

  @override
  String get editWarmups => 'Warm-up sets';

  @override
  String get editAllSets => 'All sets';

  @override
  String get editAddSet => 'Add set';

  @override
  String get editRemoveSet => 'Remove set';

  @override
  String get editRepsHint => 'Reps, e.g. 8-12';

  @override
  String get editTimeHint => 'Time, e.g. 30 s';

  @override
  String get editTextHint => 'Target';

  @override
  String get editRirTooltip => 'Effort target (RIR)';

  @override
  String get editRirNone => 'No RIR';

  @override
  String get editRirNoneLong => 'No RIR target';

  @override
  String get editRirFailure => 'RIR 0 · to failure';

  @override
  String get editRestTooltip => 'Rest after the set';

  @override
  String get editRestNone => 'No rest set';

  @override
  String get editIntensityHint =>
      'Added after the last working set: drop sets, partials, myo-reps, holds.';

  @override
  String get editFieldTarget => 'Target';

  @override
  String get editPercentAdd => 'Load in % of 1RM';

  @override
  String get editPercentField => '% of 1RM';

  @override
  String get editPercentHint => '75-80';

  @override
  String get editPercentMaxOf => '1RM of';

  @override
  String get editPercentMaxAnother => 'Another exercise';

  @override
  String editPercentMaxKnown(String weight) {
    return '≈ $weight from your last 4 months';
  }

  @override
  String get editPercentMaxUnknown =>
      'Not known yet: no recent sets of 12 reps or fewer';

  @override
  String get editPercentMaxBodyweight =>
      'Bodyweight exercise: no weight is worked out';

  @override
  String get editFieldLoad => 'Load';

  @override
  String get editFieldLoadHint => '-25%';

  @override
  String get editFieldRange => 'Range of motion';

  @override
  String get editFieldRangeHint => 'e.g. stretched half';

  @override
  String get editFieldSeconds => 'Seconds';

  @override
  String get editFieldPosition => 'Position';

  @override
  String get editFieldPositionHint => 'e.g. stretched';

  @override
  String get editFieldTechnique => 'Technique';

  @override
  String get editFieldTechniqueHint => 'e.g. rest-pause';

  @override
  String get editNotes => 'Notes';

  @override
  String get editRestNote => 'Rest in words';

  @override
  String get editRestNoteHint => 'e.g. 2–3 min';

  @override
  String get editSlotNote => 'Note for this exercise';

  @override
  String get editSlotNoteHint => 'A cue for this exercise on this day';

  @override
  String get editReachTitle => 'Which weeks is this change for?';

  @override
  String editReachThisWeek(int week) {
    return 'Only week $week';
  }

  @override
  String get editReachThisWeekHint => 'Every other week stays as it is.';

  @override
  String editReachFromThisWeek(int week) {
    return 'From week $week on';
  }

  @override
  String editReachFromThisWeekHint(int week, int last) {
    return 'Weeks $week–$last. The weeks before stay as they are.';
  }

  @override
  String get editReachEveryWeek => 'Every week';

  @override
  String editReachEveryWeekHint(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'All $count weeks, the ones already trained too.',
      one: 'The whole program.',
    );
    return '$_temp0';
  }

  @override
  String get editReachCycleNote =>
      'A new cycle repeats the program week by week the way you leave it here.';

  @override
  String get editProgramName => 'Program name';

  @override
  String get editProgramNameHint => 'e.g. Upper / Lower';

  @override
  String get editProgramSummary => 'Summary';

  @override
  String get editProgramSummaryHint => 'One or two lines about the program';

  @override
  String get editProgramDescription => 'Description';

  @override
  String get editProgramDescriptionHint => 'How to run it, how to progress';

  @override
  String get editDays => 'Days';

  @override
  String editDaysOfWeek(int week) {
    return 'The days as they are in week $week. A tap opens the exercises.';
  }

  @override
  String get editNoDays => 'No days yet. Add the first one.';

  @override
  String get editAddDay => 'Add day';

  @override
  String get editDayOptions => 'Day options';

  @override
  String get editDayExercises => 'Edit exercises';

  @override
  String get editDayKept =>
      'This day has workouts logged, so it stays. Take its exercises out to make it a rest day.';

  @override
  String get editRemoveDay => 'Remove day';

  @override
  String editDayRemoved(String name) {
    return '$name removed';
  }

  @override
  String get editPickWeek => 'Show another week';

  @override
  String get editPlanByWeeks => 'Plan by weeks';

  @override
  String get editPlanByWeeksBody =>
      'For a plan that changes from week to week: blocks, deloads, progression. Without weeks it is a plain set of routines.';

  @override
  String get editAddWeeks => 'Add weeks';

  @override
  String get editAddWeek => 'Add week';

  @override
  String get editWeeksCount => 'Weeks';

  @override
  String get editDaysCount => 'Days';

  @override
  String get editBlockName => 'Block name';

  @override
  String get editBlockNameHint => 'e.g. Base, Deload';

  @override
  String editWholeBlock(int first, int last) {
    return 'Rename the whole block (weeks $first–$last)';
  }

  @override
  String get editWeekNote => 'Note for the week';

  @override
  String get editWeekNoteHint => 'What this week is about';

  @override
  String get editRemoveWeek => 'Remove week';

  @override
  String get editWeekLocked =>
      'Weeks you already trained in this cycle keep their place, so the log stays with its week.';

  @override
  String editWeekDuplicated(int week, int copy) {
    return 'Week $week copied as week $copy';
  }

  @override
  String editWeekRemoved(int week) {
    return 'Week $week removed';
  }

  @override
  String get editNoSchedule =>
      'No fixed days: the days are trained in their order, whenever you train.';

  @override
  String get editSetSchedule => 'Plan the days of the week';

  @override
  String get editRemoveSchedule => 'Remove the schedule';

  @override
  String editScheduleDay(String weekday) {
    return 'What to train on $weekday';
  }

  @override
  String get editReset => 'Reset to the imported version';

  @override
  String get editResetTitle => 'Reset the program?';

  @override
  String get editResetBody =>
      'The plan goes back to how it was imported. Your log stays. Nothing is stored until you save.';

  @override
  String get editResetConfirm => 'Reset';

  @override
  String get editNewProgram => 'New program';

  @override
  String get dayPlanned => 'Planned';

  @override
  String exerciseCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count exercises',
      one: '1 exercise',
    );
    return '$_temp0';
  }

  @override
  String aboutMinutes(int minutes) {
    return '≈ $minutes min';
  }

  @override
  String restSeconds(int seconds) {
    return '$seconds s';
  }

  @override
  String restMinutes(String minutes) {
    return '$minutes min';
  }

  @override
  String durationMinutes(int minutes) {
    return '$minutes min';
  }

  @override
  String durationHours(int hours, String minutes) {
    return '$hours h $minutes min';
  }

  @override
  String get warmupEmptyBar => 'empty bar';

  @override
  String get intensityLight => 'light';

  @override
  String get intensityModerate => 'moderate';

  @override
  String get intensityHeavy => 'heavy';

  @override
  String tempoLabel(String tempo) {
    return 'tempo $tempo';
  }

  @override
  String get extraSetsAllowed => 'extra sets allowed';

  @override
  String planRest(String rest) {
    return 'rest $rest';
  }

  @override
  String get viewPlan => 'View plan';

  @override
  String pausedSince(String date) {
    return 'Since $date';
  }

  @override
  String pausedBody(String unit, String day, int week) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'cycle',
      'other': 'week',
    });
    return 'Your place is kept: $day in $_temp0 $week is up next when you come back.';
  }

  @override
  String pausedBodyDone(String unit) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'run',
      'other': 'cycle',
    });
    return 'This $_temp0 is finished. Resume the program to start the next one.';
  }

  @override
  String get resumeProgram => 'Resume program';

  @override
  String cycleLabel(String unit, int cycle) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'Run',
      'other': 'Cycle',
    });
    return '$_temp0 $cycle';
  }

  @override
  String cycleDoneSummary(String unit, int done, int total) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'run',
      'other': 'cycle',
    });
    return '$done of $total workouts done. Start the next $_temp0 to run the program again; this one stays in your history.';
  }

  @override
  String startCycle(String unit, int cycle) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'run',
      'other': 'cycle',
    });
    return 'Start $_temp0 $cycle';
  }

  @override
  String lookBack(String unit) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'run',
      'other': 'cycle',
    });
    return 'Look back at the $_temp0';
  }

  @override
  String get planOfTheDay => 'Plan of the day';

  @override
  String moreExercises(int count) {
    return '+ $count more';
  }

  @override
  String get thisWeek => 'This week';

  @override
  String workoutsOf(int done, int total) {
    return '$done/$total';
  }

  @override
  String dayNumber(int number) {
    return 'Day $number';
  }

  @override
  String weekNote(String unit, int week) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'cycle',
      'other': 'week',
    });
    return 'Note for $_temp0 $week';
  }

  @override
  String get lastWorkout => 'Last workout';

  @override
  String get dayToday => 'today';

  @override
  String get dayYesterday => 'yesterday';

  @override
  String daysAgo(int days) {
    return '$days days ago';
  }

  @override
  String programAdded(String program) {
    return '$program added to your programs';
  }

  @override
  String get obSkipSetup => 'Skip setup';

  @override
  String get obSkip => 'Skip';

  @override
  String get obBack => 'Back';

  @override
  String get obContinue => 'Continue';

  @override
  String obProgress(int step, int total) {
    return 'Step $step of $total';
  }

  @override
  String get obWelcomeTitle => 'Welcome to Sore Today';

  @override
  String get obWelcomeBody =>
      'Your training, all in one place. Here is what you can do:';

  @override
  String get obWelcomeProgram => 'Follow a program';

  @override
  String get obWelcomeProgramHint =>
      'Week by week, with sets, reps and effort planned for you.';

  @override
  String get obWelcomeRoutines => 'Build your own routines';

  @override
  String get obWelcomeRoutinesHint =>
      'Save the workouts you like and start them in one tap.';

  @override
  String get obWelcomeSmart => 'Get a smart workout';

  @override
  String get obWelcomeSmartHint =>
      'Made for the gym you are in and the muscles that are rested.';

  @override
  String get obWelcomeProgress => 'Track your progress';

  @override
  String get obWelcomeProgressHint =>
      'Every set and record, and how you get stronger.';

  @override
  String get obWelcomeStart => 'Let\'s set you up';

  @override
  String get obWelcomeTime =>
      'Takes about a minute. You can change everything later.';

  @override
  String get obGoalTitle => 'What is your main goal?';

  @override
  String get obGoalHint =>
      'It helps us suggest the right programs and workouts.';

  @override
  String get obGoalLoseFat => 'Lose fat';

  @override
  String get obGoalLoseFatHint =>
      'Train regularly and keep your strength while you lean out.';

  @override
  String get obGoalGeneral => 'General fitness';

  @override
  String get obGoalGeneralHint => 'Feel fit, move well and stay healthy.';

  @override
  String get obGoalMuscle => 'Build muscle';

  @override
  String get obGoalMuscleHint =>
      'Grow your muscles with enough training volume.';

  @override
  String get obGoalStrength => 'Get stronger';

  @override
  String get obGoalStrengthHint => 'Lift heavier on the big lifts.';

  @override
  String get obExpTitle => 'How long have you been lifting?';

  @override
  String get obExpHint => 'So that suggestions start at the right level.';

  @override
  String get obExpBeginner => 'New to it';

  @override
  String get obExpBeginnerHint => 'Less than a year, or starting today.';

  @override
  String get obExpIntermediate => 'A while';

  @override
  String get obExpIntermediateHint => 'One to three years of regular training.';

  @override
  String get obExpAdvanced => 'Many years';

  @override
  String get obExpAdvancedHint =>
      'More than three years, and you know your numbers.';

  @override
  String get obDaysTitle => 'How many days a week can you train?';

  @override
  String get obDaysHint => 'Be realistic: showing up beats a perfect plan.';

  @override
  String obDaysCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days a week',
      one: '1 day a week',
    );
    return '$_temp0';
  }

  @override
  String get obDays2Hint => 'Full body, twice a week';

  @override
  String get obDays3Hint => 'A classic place to start';

  @override
  String get obDays4Hint => 'Upper and lower body, twice each';

  @override
  String get obDays5Hint => 'More time for every muscle';

  @override
  String get obDays6Hint => 'For the very committed';

  @override
  String get obPlaceTitle => 'Where do you train?';

  @override
  String get obPlaceHint =>
      'We set up your gym, so you only see exercises you can do there.';

  @override
  String get obPlaceCommercial => 'Commercial gym';

  @override
  String get obPlaceCommercialHint =>
      'Barbells, machines, cables and dumbbells.';

  @override
  String get obPlaceHome => 'Home gym';

  @override
  String get obPlaceHomeHint => 'Dumbbells, a bench, bands and a pull-up bar.';

  @override
  String get obPlaceHotel => 'Hotel or travel';

  @override
  String get obPlaceHotelHint => 'A small gym with dumbbells and a bench.';

  @override
  String get obPlaceBodyweight => 'Bodyweight only';

  @override
  String get obPlaceBodyweightHint => 'No equipment at all.';

  @override
  String get obPlaceFooter =>
      'You can change the equipment any time in Settings → Gyms.';

  @override
  String get obGymNameCommercial => 'My gym';

  @override
  String get obGymNameHome => 'Home gym';

  @override
  String get obGymNameHotel => 'Hotel gym';

  @override
  String get obGymNameBodyweight => 'Bodyweight';

  @override
  String get obHistoryTitle => 'Bring your history';

  @override
  String get obHistoryHint =>
      'Coming from another app? Bring your workouts along, so your records and progress carry over.';

  @override
  String get srcHevyHow =>
      'In Hevy, go to Profile → Settings → Export & Import Data → Export Workouts, and save the CSV file to Files.';

  @override
  String get srcStrongHow =>
      'In Strong, go to Profile → Settings → Export Strong Data, and save the CSV file to Files.';

  @override
  String get srcFitNotesHow =>
      'In FitNotes, go to Settings → Spreadsheet Export and export your workouts as CSV, then save the file to Files.';

  @override
  String get srcFitbodHow =>
      'In Fitbod, go to Settings → Export Workout Data, and save the CSV file to Files.';

  @override
  String get srcSoreToday => 'SoreToday (old app)';

  @override
  String get srcSoreTodayHow =>
      'In the old SoreToday app, go to Settings → Export progress and save the file. It brings your program, log and notes.';

  @override
  String get srcSoreTodayCsvHow =>
      'In Sore Today, go to Settings → Export CSV and save the file. Choose workouts.csv (unzip the export first if it came as a .zip).';

  @override
  String get srcChooseFile => 'Choose export file';

  @override
  String get srcFresh => 'I\'m starting fresh';

  @override
  String get srcFreshHint =>
      'Nothing to bring. Your log starts with your first workout.';

  @override
  String srcImportedTitle(String app) {
    return 'Imported from $app';
  }

  @override
  String srcImportedWorkouts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count workouts',
      one: '1 workout',
    );
    return '$_temp0';
  }

  @override
  String srcImportedExercises(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count new exercises',
      one: '1 new exercise',
    );
    return '$_temp0';
  }

  @override
  String srcImportedSets(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count sets',
      one: '1 set',
    );
    return '$_temp0';
  }

  @override
  String get srcScreenTitle => 'Import from another app';

  @override
  String get srcScreenHint =>
      'Pick the app your workouts are in. Nothing is saved until you have checked what comes in.';

  @override
  String get obStartTitle => 'How do you want to start?';

  @override
  String get obStartHint => 'Pick one. The others stay a tap away on Today.';

  @override
  String get obStartProgram => 'Follow a ready-made program';

  @override
  String get obStartProgramHint =>
      'Pick a proven plan and the app tells you what to do each day.';

  @override
  String get obStartSmart => 'Get a smart workout';

  @override
  String get obStartSmartHint =>
      'A fresh workout each day, built from your gym, goal and recovery.';

  @override
  String get obStartRoutine => 'Build my own routine';

  @override
  String get obStartRoutineHint =>
      'Choose your exercises and save them as a routine.';

  @override
  String get obStartWorkout => 'Just start a workout';

  @override
  String get obStartWorkoutHint => 'Start empty and add exercises as you go.';

  @override
  String get todayMorning => 'Good morning';

  @override
  String get todayAfternoon => 'Good afternoon';

  @override
  String get todayEvening => 'Good evening';

  @override
  String get todayStatusNew => 'Let\'s get your first workout in.';

  @override
  String get todayStatusDone => 'Nice work today. Rest well.';

  @override
  String get todayStartTitle => 'Start a workout';

  @override
  String get todayStartBody =>
      'Start empty and add exercises as you go, or start one of your routines below.';

  @override
  String get gsTitle => 'Get started';

  @override
  String gsProgress(int done, int total) {
    return '$done of $total done';
  }

  @override
  String get gsHide => 'Hide';

  @override
  String get gsGym => 'Set up your gym';

  @override
  String get gsGymHint => 'See only exercises you can do there.';

  @override
  String get gsPlan => 'Pick a program or create a routine';

  @override
  String get gsPlanHint => 'Have a plan ready to start in one tap.';

  @override
  String get gsImport => 'Import your history';

  @override
  String get gsImportHint =>
      'From Hevy, Strong, FitNotes, Fitbod or SoreToday.';

  @override
  String get gsWorkout => 'Log your first workout';

  @override
  String get gsWorkoutHint => 'Start one now; add exercises as you go.';

  @override
  String get gsDone => 'Done';

  @override
  String get rtEmptyTitle => 'What is a routine?';

  @override
  String get rtEmptyBody =>
      'A workout you save: your exercises and sets, ready to start in one tap.';

  @override
  String get rtCreateRoutine => 'Create routine';

  @override
  String get settingsSetupAgain => 'Run the setup again';

  @override
  String get settingsSetupAgainHint =>
      'Goal, gym and history, as on the first start.';

  @override
  String get dayNotFound => 'This day is not part of the program.';

  @override
  String get restDayBody =>
      'Rest day. Nothing to train; recovery is part of the plan.';

  @override
  String finishedOn(String date) {
    return 'Finished $date';
  }

  @override
  String startedOn(String date) {
    return 'Started $date';
  }

  @override
  String setsLoggedTotal(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count sets logged',
      one: '1 set logged',
    );
    return '$_temp0';
  }

  @override
  String get viewInHistory => 'view in history';

  @override
  String setsLogged(int logged, int planned) {
    return '$logged/$planned sets';
  }

  @override
  String supersetLabel(String group) {
    return 'Superset $group';
  }

  @override
  String get workingSets => 'Working sets';

  @override
  String get intensitySets => 'Intensity sets';

  @override
  String get trainThisNext => 'Train this day next';

  @override
  String get resumeToTrainTitle => 'The program is paused';

  @override
  String get resumeToTrainBody => 'Starting this workout resumes the program.';

  @override
  String get resumeAndStart => 'Resume and start';

  @override
  String get actionCancel => 'Cancel';

  @override
  String get aboutProgram => 'About the program';

  @override
  String get aboutRoutines => 'About the routines';

  @override
  String programVersion(String version) {
    return 'v$version';
  }

  @override
  String cycleProgress(String unit) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'Run',
      'other': 'Cycle',
    });
    return '$_temp0 progress';
  }

  @override
  String get intensityTechniques => 'Intensity techniques';

  @override
  String get weeklySchedule => 'Weekly schedule';

  @override
  String weeksTitle(String unit) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'Cycles',
      'other': 'Weeks',
    });
    return '$_temp0';
  }

  @override
  String get currentWeek => 'Current';

  @override
  String get manageProgram => 'Manage program';

  @override
  String get pauseProgram => 'Pause program';

  @override
  String get pauseProgramHint =>
      'For a break or training outside the program. Your place is kept.';

  @override
  String get resumeProgramHint => 'Go on from where you paused.';

  @override
  String startCycleHint(String unit) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'cycle',
      'other': 'week',
    });
    String _temp1 = intl.Intl.selectLogic(unit, {
      'cycle': 'run',
      'other': 'cycle',
    });
    return 'Runs the program again from $_temp0 1. This $_temp1 stays in your history.';
  }

  @override
  String restartCycle(String unit, int cycle) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'run',
      'other': 'cycle',
    });
    return 'Restart $_temp0 $cycle';
  }

  @override
  String restartCycleHint(String unit, int count) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'run',
      'other': 'cycle',
    });
    String _temp1 = intl.Intl.selectLogic(unit, {
      'cycle': 'run',
      'other': 'cycle',
    });
    String _temp2 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Deletes the $count workouts of this $_temp0 and starts it over.',
      one: 'Deletes the 1 workout of this $_temp1 and starts it over.',
    );
    return '$_temp2';
  }

  @override
  String restartCycleNothing(String unit) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'run',
      'other': 'cycle',
    });
    return 'Nothing is logged in this $_temp0 yet.';
  }

  @override
  String get programLibrary => 'Programs';

  @override
  String get programLibraryHint => 'Switch to another program or import one.';

  @override
  String nextCycleTitle(String unit, int cycle) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'run',
      'other': 'cycle',
    });
    return 'Start $_temp0 $cycle?';
  }

  @override
  String nextCycleBody(String unit, int cycle) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'cycle',
      'other': 'week',
    });
    String _temp1 = intl.Intl.selectLogic(unit, {
      'cycle': 'run',
      'other': 'cycle',
    });
    return 'The program starts again from $_temp0 1. Everything you logged in $_temp1 $cycle stays in your history.';
  }

  @override
  String get nextCycleConfirm => 'Start';

  @override
  String restartCycleTitle(String unit, int cycle) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'run',
      'other': 'cycle',
    });
    return 'Restart $_temp0 $cycle?';
  }

  @override
  String restartCycleBody(String unit, int count) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'run',
      'other': 'cycle',
    });
    String _temp1 = intl.Intl.selectLogic(unit, {
      'cycle': 'run',
      'other': 'cycle',
    });
    String _temp2 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'All $count workouts of this $_temp0 are deleted with every set logged in them.',
      one:
          'The 1 workout of this $_temp1 is deleted with every set logged in it.',
    );
    String _temp3 = intl.Intl.selectLogic(unit, {
      'cycle': 'runs',
      'other': 'cycles',
    });
    return '$_temp2 Other $_temp3 and your notes stay. This cannot be undone.';
  }

  @override
  String get restartCycleConfirm => 'Delete and restart';

  @override
  String get noProgramTitle => 'No program yet';

  @override
  String get noProgramBody =>
      'A program plans your training week by week: which days, which exercises, how many sets and how hard. Pick a ready-made one and the app tells you what to do each day.';

  @override
  String get noProgramBrowse => 'Browse programs';

  @override
  String get importProgram => 'Import from file';

  @override
  String get libraryEmpty =>
      'No programs on this device yet. Import a program file or a SoreToday export.';

  @override
  String get importNotAProgram =>
      'This file is neither a program nor a SoreToday export.';

  @override
  String get programActive => 'Active';

  @override
  String get programOptions => 'Program options';

  @override
  String get useProgram => 'Use this program';

  @override
  String get deleteProgram => 'Delete program';

  @override
  String switchProgramTitle(String program) {
    return 'Switch to $program?';
  }

  @override
  String switchProgramBody(String current) {
    return '$current keeps its cycle and its log, so you can switch back any time.';
  }

  @override
  String get switchProgramBodyFirst => 'It becomes the program you follow.';

  @override
  String get switchProgramConfirm => 'Switch';

  @override
  String deleteProgramTitle(String program) {
    return 'Delete $program?';
  }

  @override
  String get deleteProgramBody => 'The program is removed from this device.';

  @override
  String deleteProgramBodyLogged(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'The $count workouts you trained in it stay',
      one: 'The 1 workout you trained in it stays',
    );
    return 'The program and your changes to its plan are removed. $_temp0 in your history.';
  }

  @override
  String get deleteProgramConfirm => 'Delete';

  @override
  String weekCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count weeks',
      one: '1 week',
    );
    return '$_temp0';
  }

  @override
  String cycleCount(int count, int days) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count cycles',
      one: '1 cycle',
    );
    return '$_temp0 of $days days';
  }

  @override
  String trainingDayCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count training days',
      one: '1 training day',
    );
    return '$_temp0';
  }

  @override
  String trainingDayRange(int fewest, int most) {
    return '$fewest–$most training days';
  }

  @override
  String workoutCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count workouts',
      one: '1 workout',
    );
    return '$_temp0';
  }

  @override
  String runPosition(int cycle, int week, int weeks) {
    return 'Cycle $cycle · Week $week of $weeks';
  }

  @override
  String weekTitle(int week) {
    return 'Week $week';
  }

  @override
  String get programPaused => 'Program paused';

  @override
  String get restDay => 'Rest day';

  @override
  String get startWorkout => 'Start workout';

  @override
  String get continueWorkout => 'Continue workout';

  @override
  String get openWorkout => 'Open workout';

  @override
  String get upNext => 'Up next';

  @override
  String get dayDone => 'Done';

  @override
  String get dayInProgress => 'In progress';

  @override
  String cycleDoneTitle(String unit) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'Run',
      'other': 'Cycle',
    });
    return '$_temp0 finished';
  }

  @override
  String get importing => 'Importing…';

  @override
  String get importNotAnExport => 'This file is not a SoreToday export.';

  @override
  String get importFailed =>
      'The import did not go through. Nothing was changed.';

  @override
  String importDone(String program, int workouts, int sets, int notes) {
    return 'Imported $program: $workouts workouts, $sets sets, $notes notes';
  }

  @override
  String get loadFailed => 'Something went wrong while loading your data.';

  @override
  String get retry => 'Try again';

  @override
  String get plateChangeSettings => 'Change bars and plates';

  @override
  String get settingsDataResultRoutines => 'Routines';

  @override
  String get settingsDataResultGyms => 'Gyms';

  @override
  String warmupCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count warm-ups',
      one: '1 warm-up',
    );
    return '$_temp0';
  }

  @override
  String setsTimesReps(int count, String reps) {
    return '$count × $reps';
  }

  @override
  String setCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count sets',
      one: '1 set',
    );
    return '$_temp0';
  }

  @override
  String rirTarget(String rir) {
    return 'RIR $rir';
  }

  @override
  String get setTypeWarmup => 'Warm-up';

  @override
  String get setTypeDrop => 'Drop set';

  @override
  String get setTypePartial => 'Partials';

  @override
  String get setTypeHold => 'Hold';

  @override
  String get setTypeMyoRep => 'Myo-reps';

  @override
  String get setTypeExtension => 'Extension';

  @override
  String ruleTipUp(String step, int reps) {
    return '+$step: all sets hit $reps';
  }

  @override
  String ruleTipDoubleUp(String step, int reps) {
    return '+$step: last set $reps reps';
  }

  @override
  String get ruleTipClimb => 'same weight, one more rep';

  @override
  String ruleTipHold(int misses, int limit) {
    return 'missed reps, again ($misses of $limit)';
  }

  @override
  String ruleTipReset(int misses) {
    String _temp0 = intl.Intl.pluralLogic(
      misses,
      locale: localeName,
      other: '$misses misses in a row',
      one: 'missed reps',
    );
    return 'reset −10 %: $_temp0';
  }

  @override
  String ruleTipRepsUp(int reps) {
    return '+1 rep: all sets hit $reps';
  }

  @override
  String ruleTipRepsHold(int reps) {
    return 'again, every set to $reps';
  }

  @override
  String ruleTipTimeUp(int seconds) {
    return '+$seconds s: held every set';
  }

  @override
  String get ruleTipTimeHold => 'a set came up short, again';

  @override
  String ruleTipTimeReset(int misses) {
    return 'reset −10 %: $misses short in a row';
  }

  @override
  String ruleRepsTarget(int reps) {
    return '$reps reps';
  }

  @override
  String get ruleLabel => 'Progression';

  @override
  String get ruleSheetTitle => 'Progression rule';

  @override
  String get ruleRoutineHint =>
      'For every exercise here; one can follow its own.';

  @override
  String get ruleNone => 'Classic tips';

  @override
  String get ruleNoneHelp =>
      'Tips on every set: next weight and reps from your best sets, as in SoreToday.';

  @override
  String get ruleLinear => 'Linear';

  @override
  String get ruleLinearHelp =>
      'All sets hit the target: one step heavier next time.';

  @override
  String get ruleDouble => 'Double progression';

  @override
  String get ruleDoubleHelp =>
      'Climb the rep range, then add weight and start at the bottom.';

  @override
  String get ruleGreyskull => 'Greyskull LP';

  @override
  String get ruleGreyskullHelp =>
      'Last set to the max; 10+ reps is a double step, a miss −10 %.';

  @override
  String get ruleTime => 'Add time';

  @override
  String get ruleTimeHelp =>
      'Every set held the whole time: 5 s longer next time.';

  @override
  String ruleInheritRoutine(String rule) {
    return 'Like the routine: $rule';
  }

  @override
  String ruleInheritDay(String rule) {
    return 'Like the day: $rule';
  }

  @override
  String get ruleInheritHelp => 'Follows the rule set for all exercises.';

  @override
  String get ormTitle => 'Estimated 1RM';

  @override
  String ormFrom(String weight, int reps, String date) {
    return 'from $weight × $reps · $date';
  }

  @override
  String get ormNone => 'No set of 12 reps or fewer yet.';

  @override
  String get ormCap => 'No estimate above 12 reps.';

  @override
  String get ormCalculator => 'Calculator';

  @override
  String ormWeight(String unit) {
    return 'Weight ($unit)';
  }

  @override
  String get ormReps => 'Reps';

  @override
  String ormResult(String weight) {
    return '1RM ≈ $weight';
  }

  @override
  String get ormTable => 'Loads for 1 to 12 reps';

  @override
  String ormRepsShort(int reps) {
    return '$reps×';
  }

  @override
  String get tipApply => 'Use this suggestion';

  @override
  String tipWarmup(int percent) {
    return '$percent% of working weight';
  }

  @override
  String get tipWarmupHistory => 'your warm-up last time';

  @override
  String get tipWarmupHistoryScaled => 'your warm-up, scaled to today';

  @override
  String get tipWarmupAdjusted => 'follows your warm-up';

  @override
  String get tipHistoryIncrease => 'top reps last time';

  @override
  String get tipHistoryDecrease => 'under the range last time';

  @override
  String tipAimHigher(int reps) {
    String _temp0 = intl.Intl.pluralLogic(
      reps,
      locale: localeName,
      other: 'more than $reps reps',
      one: 'more than 1 rep',
    );
    return '$_temp0';
  }

  @override
  String get tipSynced => 'same on every set';

  @override
  String get tipSessionIncrease => 'last set was light';

  @override
  String get tipSessionTopHit => 'last set hit the top';

  @override
  String get tipSessionCarry => 'same as your last set';

  @override
  String get tipSessionDecrease => 'last set fell short';

  @override
  String get tipWarmupIncrease => 'strong warm-ups today';

  @override
  String get tipWarmupDecrease => 'lighter warm-ups today';

  @override
  String get tipWarmupBased => 'from today\'s warm-ups';

  @override
  String tipDeload(int percent) {
    return 'deload, $percent% of usual';
  }

  @override
  String get tipReadinessHold => 'kept for Readiness';

  @override
  String get tipReadinessLighter => 'lighter today';

  @override
  String tipPercent(String percent, String max) {
    return '$percent% of your $max max';
  }

  @override
  String percentShare(String percent) {
    return '$percent%';
  }

  @override
  String percentOfMax(String percent) {
    return '$percent% 1RM';
  }

  @override
  String percentOfExercise(String percent, String exercise) {
    return '$percent% of $exercise';
  }

  @override
  String get tipAfterBreak => 'back from a break';

  @override
  String tipDerived(int percent) {
    return '$percent% of working set';
  }

  @override
  String get tipDerivedSame => 'same as working set';

  @override
  String tipDeloadBanner(String rir) {
    return 'Deload · RIR $rir or more. Go lighter today.';
  }

  @override
  String tipBreakBanner(int days) {
    return '$days days since your last workout. Don\'t add weight yet.';
  }

  @override
  String get tipReferenceUse => 'Use as new reference';

  @override
  String get tipReferenceUndo => 'New reference · Undo';

  @override
  String get tipReferenceTitle => 'Use today as the new reference?';

  @override
  String tipReferenceBody(String exercise) {
    return 'Tips for $exercise will count from today\'s workout on. Your older results stay in the history.';
  }

  @override
  String get tipReferenceConfirm => 'Use';

  @override
  String get weeklyProgressTitle => 'Against last week';

  @override
  String weeklyProgressBody(
    int previousWeek,
    String previousWeight,
    int week,
    String weight,
    String change,
  ) {
    return 'Last working set, same day:\nWeek $previousWeek: $previousWeight\nWeek $week: $weight\nChange: $change';
  }

  @override
  String get refTitle => 'Progress reference';

  @override
  String get refAll =>
      'All your workouts count for the tips and the values shown in empty sets.';

  @override
  String refFrom(String date) {
    return 'Counts from the workout of $date. Earlier workouts are left out of the tips and the values shown in empty sets; they stay in the history.';
  }

  @override
  String get refClear => 'Count all';

  @override
  String get refMove => 'Move';

  @override
  String get refChoose => 'Choose workout';

  @override
  String get refPickTitle => 'Count from which workout?';

  @override
  String get refPickHint =>
      'This workout and the ones after it count; earlier ones are ignored.';

  @override
  String get plateButton => 'Plates';

  @override
  String get plateTitle => 'Plates';

  @override
  String get plateEzBar => 'EZ bar';

  @override
  String get plateSmithBar => 'Smith machine bar';

  @override
  String get plateTrapBar => 'Trap bar';

  @override
  String get plateNoBar => 'No bar';

  @override
  String plateSum(String bar, String side) {
    return '$bar + $side a side';
  }

  @override
  String get platePerSide => 'Per side';

  @override
  String get platePerSideDumbbell => 'Per side of the dumbbell';

  @override
  String get plateNone => 'No plates, just the bar.';

  @override
  String plateCount(int count, String plate) {
    return '$count × $plate';
  }

  @override
  String plateNotExact(String weight) {
    return '$weight can\'t be loaded with your plates.';
  }

  @override
  String plateUnderBar(String weight) {
    return '$weight is lighter than the empty bar.';
  }

  @override
  String plateUse(String weight) {
    return 'Use $weight';
  }

  @override
  String workoutProgress(int done, int total) {
    return '$done of $total sets';
  }

  @override
  String get workoutMenu => 'Workout actions';

  @override
  String get workoutEmpty => 'Nothing is planned for this workout.';

  @override
  String get workoutGone => 'This workout no longer exists.';

  @override
  String get resetWorkout => 'Reset workout';

  @override
  String get resetWorkoutTitle => 'Start this workout over?';

  @override
  String get resetWorkoutBody =>
      'Everything logged, skipped or swapped in it will be removed.';

  @override
  String get summaryTitle => 'Summary';

  @override
  String get summaryDuration => 'Time';

  @override
  String get summaryVolume => 'Volume';

  @override
  String get summaryExercises => 'Exercises';

  @override
  String get summarySets => 'Sets';

  @override
  String summaryRecords(String names) {
    return 'New best: $names';
  }

  @override
  String get sheetCancel => 'Cancel';

  @override
  String get sheetSave => 'Save';

  @override
  String get sheetDone => 'Done';

  @override
  String setsDone(int done, int total) {
    return '$done/$total';
  }

  @override
  String get badgeAlternative => 'Alt';

  @override
  String badgeSuperset(int position, int total) {
    return 'SS $position/$total';
  }

  @override
  String get badgeSkipped => 'Skipped';

  @override
  String get badgeCompleted => 'Completed';

  @override
  String get supersetGroupLabel => 'Superset';

  @override
  String supersetWithRest(String rest) {
    return 'Superset · rest $rest after the round';
  }

  @override
  String get exerciseMenu => 'Exercise actions';

  @override
  String get actionSwap => 'Swap';

  @override
  String get actionEquipmentTaken => 'Equipment taken';

  @override
  String takenTitle(String equipment) {
    return '$equipment taken';
  }

  @override
  String takenSetsToDo(String name, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$name · $count sets to do',
      one: '$name · 1 set to do',
    );
    return '$_temp0';
  }

  @override
  String get takenLater => 'Later in this workout';

  @override
  String takenDoFirst(String name) {
    return 'Do $name first';
  }

  @override
  String takenThenBack(String name) {
    return 'Then back to $name';
  }

  @override
  String get takenInstead => 'Something else now';

  @override
  String takenLastTime(String set) {
    return 'last time $set';
  }

  @override
  String get takenNotDone => 'not done yet';

  @override
  String get takenSwapped => 'Swapped for this workout';

  @override
  String takenMoved(String name, String first) {
    return '$name comes after $first';
  }

  @override
  String get actionLogging => 'How sets are logged';

  @override
  String get actionEditSets => 'Edit sets';

  @override
  String get editScopeTitle => 'Keep this change for';

  @override
  String get editScopeToday => 'Today only';

  @override
  String get editScopeRoutine => 'Today and the routine';

  @override
  String get editScopeProgram => 'Today and later workouts of the program';

  @override
  String get editScopeProgramDetail =>
      'Later weeks keep their own planned sets. A changed RIR target moves by the same step in each week; other changes apply where a week planned the same as today.';

  @override
  String get actionAddNote => 'Add note';

  @override
  String get actionVideo => 'Video';

  @override
  String get actionExerciseHistory => 'History';

  @override
  String get actionSkip => 'Skip';

  @override
  String get skipExercise => 'Skip exercise';

  @override
  String get actionUnskip => 'Do it after all';

  @override
  String get actionCompleteExercise => 'Complete exercise';

  @override
  String get actionReopenExercise => 'Reopen exercise';

  @override
  String get actionResetExercise => 'Reset';

  @override
  String get resetExerciseTitle => 'Reset this exercise?';

  @override
  String get resetExerciseBody =>
      'Its logged sets in this workout will be removed.';

  @override
  String get actionRemoveFromWorkout => 'Remove from workout';

  @override
  String removeExerciseTitle(String name) {
    return 'Remove $name?';
  }

  @override
  String removeExerciseBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count logged sets will be discarded.',
      one: '1 logged set will be discarded.',
    );
    return '$_temp0 The program keeps the exercise.';
  }

  @override
  String get sectionWarmup => 'Warm-up';

  @override
  String get sectionWorking => 'Working sets';

  @override
  String get addSet => 'Add set';

  @override
  String get removeSet => 'Remove set';

  @override
  String get removeSetSwipe => 'Remove';

  @override
  String get duplicateSetSwipe => 'Duplicate';

  @override
  String get setRemoved => 'Set removed';

  @override
  String get nextExercise => 'Next exercise';

  @override
  String startRest(String time) {
    return 'Rest $time';
  }

  @override
  String restTaken(String time) {
    return 'rested $time';
  }

  @override
  String secondsShort(int seconds) {
    return '$seconds s';
  }

  @override
  String minutesShort(int minutes) {
    return '$minutes min';
  }

  @override
  String minutesClock(String time) {
    return '$time min';
  }

  @override
  String hoursMinutesShort(int hours, String minutes) {
    return '$hours h $minutes min';
  }

  @override
  String weightChangeHint(String change) {
    return '$change weight';
  }

  @override
  String holdSecondsIn(int seconds, String position) {
    return '$seconds s hold, $position';
  }

  @override
  String tempoHint(String tempo) {
    return 'tempo $tempo';
  }

  @override
  String get effortLight => 'light';

  @override
  String get effortModerate => 'moderate';

  @override
  String get effortHeavy => 'heavy';

  @override
  String get romPartialStretched => 'partials in the stretch';

  @override
  String get romPartialShortened => 'partials in the squeeze';

  @override
  String get romFull => 'full range';

  @override
  String get positionStretched => 'stretched';

  @override
  String get positionContracted => 'contracted';

  @override
  String get notesPill => 'Notes';

  @override
  String notesCount(int count) {
    return 'Notes · $count';
  }

  @override
  String get notesTitle => 'Notes';

  @override
  String get notesEmpty => 'No notes on this exercise yet.';

  @override
  String notePosition(int cycle, int week) {
    return 'cycle $cycle, week $week';
  }

  @override
  String get noteEdited => 'edited';

  @override
  String get editNote => 'Edit note';

  @override
  String get deleteNote => 'Delete note';

  @override
  String get deleteNoteTitle => 'Delete this note?';

  @override
  String get deleteNoteBody => 'It cannot be brought back.';

  @override
  String get noteHint => 'How it went, a machine setting to remember…';

  @override
  String get alternativesPill => 'Alternatives';

  @override
  String get alternativesTitle => 'Swap exercise';

  @override
  String alternativesFor(String name) {
    return 'Instead of $name';
  }

  @override
  String get alternativeCurrent => 'Now';

  @override
  String get alternativeOriginal => 'Program';

  @override
  String get alternativesEmpty =>
      'The plan has no alternatives for this exercise.';

  @override
  String get swapThisWorkout => 'This workout';

  @override
  String get swapFromNowOn => 'From now on';

  @override
  String get customExercise => 'Custom exercise';

  @override
  String get inputWeight => 'Weight';

  @override
  String get restKindSet => 'Rest';

  @override
  String get restKindWarmup => 'Warm-up rest';

  @override
  String get restAlertsTitle => 'Rest timer alerts';

  @override
  String get restAlertsBody =>
      'Get a notification when your rest is over, even with the app in the background.';

  @override
  String get restAlertsLater => 'Not now';

  @override
  String get restAlertsAllow => 'Turn on';

  @override
  String get restKindSuperset => 'Superset rest';

  @override
  String get restShorter => '−15 s';

  @override
  String get restLonger => '+15 s';

  @override
  String get restSkip => 'Skip';

  @override
  String get restMinimise => 'Shrink timer';

  @override
  String get restExpand => 'Show timer';

  @override
  String get restOverTitle => 'Rest is over';

  @override
  String get restRunningTitle => 'Resting';

  @override
  String get restRunningBody => 'The timer beeps when the rest is over.';

  @override
  String get restOverBody => 'Time for the next set.';

  @override
  String restOverBodyFor(String name) {
    return 'Next set: $name';
  }

  @override
  String get finishWorkout => 'Finish workout';

  @override
  String get workoutFinished => 'Workout finished';

  @override
  String get reopenWorkout => 'Reopen';

  @override
  String get workoutEdit => 'Edit';

  @override
  String get workoutEditing => 'Editing';

  @override
  String get workoutEditDone => 'Done';

  @override
  String get workoutTimesAction => 'Date & time';

  @override
  String get workoutTimesTitle => 'Date and duration';

  @override
  String get workoutTimesHint =>
      'The sets move with the workout. History, records and tips count it at the new date.';

  @override
  String get workoutTimesDay => 'Day';

  @override
  String get workoutTimesStart => 'Start';

  @override
  String get workoutTimesDuration => 'Duration';

  @override
  String get workoutTimesShorter => '5 minutes shorter';

  @override
  String get workoutTimesLonger => '5 minutes longer';

  @override
  String workoutTimesMinutes(int minutes) {
    return '$minutes min';
  }

  @override
  String get freeWorkout => 'Workout';

  @override
  String get columnSet => 'Set';

  @override
  String get columnTarget => 'Target';

  @override
  String get columnLastTime => 'Last time';

  @override
  String get columnPlan => 'Target · last';

  @override
  String get columnWeight => 'kg';

  @override
  String get columnWeightText => 'Load';

  @override
  String columnAddedWeight(String unit) {
    return '+$unit';
  }

  @override
  String get bodyweightLoad => 'BW';

  @override
  String bodyweightPlus(String load) {
    return 'BW +$load';
  }

  @override
  String get columnReps => 'Reps';

  @override
  String get columnSeconds => 'Sec';

  @override
  String get columnRir => 'RIR';

  @override
  String lastTime(String date) {
    return 'Last time · $date';
  }

  @override
  String lastTimeAt(String date, int week) {
    return 'Last time · $date · week $week';
  }

  @override
  String get firstTime => 'First time on this exercise';

  @override
  String previousSet(String value) {
    return 'last $value';
  }

  @override
  String restLabel(String rest) {
    return 'Rest $rest';
  }

  @override
  String yourNote(String date) {
    return 'Your note · $date';
  }

  @override
  String get outsidePlan => 'Outside the plan';

  @override
  String get logSet => 'Log set';

  @override
  String get unlogSet => 'Take set back';

  @override
  String holdSeconds(int seconds) {
    return '$seconds s hold';
  }

  @override
  String get unknownExercise => 'Unknown exercise';

  @override
  String get extRowTitle => 'Import from another app';

  @override
  String get extRowHint =>
      'Hevy, Strong, FitNotes, Fitbod, a Sore Today CSV or the old SoreToday app';

  @override
  String extPreviewTitle(String app) {
    return 'Import from $app';
  }

  @override
  String extPreviewIntro(String app) {
    return 'Nothing is saved yet. Check what comes in, then import. The workouts come in outside any program, under their names in $app.';
  }

  @override
  String get extGroupContents => 'What comes in';

  @override
  String get extWorkouts => 'Workouts';

  @override
  String get extSets => 'Sets';

  @override
  String get extDates => 'Dates';

  @override
  String extDateRange(String from, String to) {
    return '$from – $to';
  }

  @override
  String get extMatched => 'Exercises found';

  @override
  String get extCreated => 'New exercises of your own';

  @override
  String get extWalksGroup => 'Walks';

  @override
  String get extWalks => 'Include walks';

  @override
  String extWalksHint(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count workouts of the file are only a walk.',
      one: '1 workout of the file is only a walk.',
    );
    return '$_temp0';
  }

  @override
  String get extUnitGroup => 'Weight unit';

  @override
  String get extUnitHint =>
      'The file does not say which unit its weights are in. Pick the one they were logged in.';

  @override
  String get extUnitKg => 'kg';

  @override
  String get extUnitLb => 'lb';

  @override
  String extDistanceNote(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count sets lose their distance',
      one: '1 set loses its distance',
    );
    return 'This app does not keep distances yet: $_temp0. Weight, reps and time come in.';
  }

  @override
  String extSkippedNote(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count rows have',
      one: '1 row has',
    );
    return '$_temp0 no date, no exercise or nothing measured and stays out.';
  }

  @override
  String extUnmatchedGroup(int count) {
    return 'Not found in the library ($count)';
  }

  @override
  String get extUnmatchedBody =>
      'Each becomes an exercise of your own. Where you know which exercise it is, pick it instead.';

  @override
  String get extBecomesOwn => 'new exercise of your own';

  @override
  String extPickedAs(String name) {
    return 'as $name';
  }

  @override
  String get extPick => 'Pick';

  @override
  String get extUnpick => 'Keep as my own exercise';

  @override
  String extImportButton(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Import $count workouts',
      one: 'Import 1 workout',
    );
    return '$_temp0';
  }

  @override
  String extDoneBody(String app) {
    return 'Your $app history is in your log.';
  }

  @override
  String get extAdded => 'New workouts';

  @override
  String get extUpdated => 'Already here, updated';

  @override
  String get extNewExercises => 'New exercises';

  @override
  String get extErrorTitle => 'This file can\'t be imported';

  @override
  String extErrorMissingColumn(String app, String column) {
    return 'This is not a $app export: the column “$column” is missing.';
  }

  @override
  String extErrorLooksLike(String other) {
    return 'It looks like an export from $other. Choose $other instead.';
  }

  @override
  String extErrorEmpty(String app) {
    return 'The file is empty. Export your history from $app again.';
  }

  @override
  String extErrorNoSets(String app) {
    return 'No row of this $app export is a set with a date, an exercise and something measured.';
  }

  @override
  String extErrorUnreadable(String app) {
    return 'The file could not be read. Pick the CSV file exported from $app.';
  }

  @override
  String get extErrorAgain => 'Choose another file';

  @override
  String get extErrorClose => 'Close';

  @override
  String get extSaveFailed =>
      'Could not import the workouts. Nothing was changed.';

  @override
  String get shareMenu => 'More';

  @override
  String get shareAction => 'Share';

  @override
  String get shareRoutines => 'Share routines…';

  @override
  String get shareProgram => 'Share program';

  @override
  String get shareImport => 'Import a plan file';

  @override
  String get shareChooseRoutines => 'Which routines?';

  @override
  String shareChooseButton(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Share $count routines',
      one: 'Share 1 routine',
      zero: 'Choose routines',
    );
    return '$_temp0';
  }

  @override
  String get shareFailed => 'Could not share the plan file';

  @override
  String shareImportTitle(String name) {
    return 'Import “$name”';
  }

  @override
  String get shareImportTitlePlain => 'Import this plan';

  @override
  String shareRoutineCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count routines',
      one: '1 routine',
    );
    return '$_temp0';
  }

  @override
  String shareProgramCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count programs',
      one: '1 program',
    );
    return '$_temp0';
  }

  @override
  String get shareImportBody =>
      'A routine or program you already have from this file is updated to it, the rest is added. Nothing else changes, and no workouts come with it.';

  @override
  String get shareImportButton => 'Import';

  @override
  String shareImported(int added, int updated) {
    return 'Plan imported: $added added, $updated updated';
  }

  @override
  String get shareNotAPlan => 'This is not a Sore Today plan file';

  @override
  String get shareIsBackup =>
      'This is a whole backup. Restore it in Settings → Data.';

  @override
  String get shareNewer =>
      'This plan comes from a newer version of the app. Update the app first.';

  @override
  String get shareDamaged => 'The plan file is damaged and cannot be read';

  @override
  String get shareReadFailed => 'Could not read the file';

  @override
  String get shareCardTitle => 'Share workout';

  @override
  String get shareCardSquare => 'Square';

  @override
  String get shareCardStory => 'Story';

  @override
  String get shareCardLight => 'Light';

  @override
  String get shareCardDark => 'Dark';

  @override
  String get shareCardHideWeights => 'Hide weights';

  @override
  String get shareCardHideBodyWeight => 'Hide body weight';

  @override
  String get shareCardFailed => 'Could not share the image';

  @override
  String shareCardBodyWeight(String weight) {
    return 'Body weight $weight';
  }

  @override
  String shareCardSets(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count sets',
      one: '1 set',
    );
    return '$_temp0';
  }

  @override
  String shareCardMore(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '+$count more exercises',
      one: '+1 more exercise',
    );
    return '$_temp0';
  }

  @override
  String get shareCardImageLabel => 'Workout image';

  @override
  String get gymSettingsGroup => 'Gym';

  @override
  String get gymSettingsTitle => 'Gyms and equipment';

  @override
  String get gymSettingsNone => 'No gym set: every exercise is offered';

  @override
  String gymEquipmentCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pieces of equipment',
      one: '1 piece of equipment',
      zero: 'Bodyweight only',
    );
    return '$_temp0';
  }

  @override
  String get gymListTitle => 'Gyms';

  @override
  String get gymListIntro =>
      'Tick what your gym has. Exercises it has no equipment for stay out of your way.';

  @override
  String get gymListEmptyTitle => 'No gym yet';

  @override
  String get gymListEmptyBody =>
      'Add the place you train at and tick its equipment.';

  @override
  String get gymAdd => 'Add gym';

  @override
  String get gymActive => 'Training here';

  @override
  String gymSetActive(String name) {
    return 'Train at $name';
  }

  @override
  String get gymNone => 'No gym';

  @override
  String get gymNoneHint => 'Every exercise is offered';

  @override
  String get gymNew => 'New gym';

  @override
  String get gymEdit => 'Edit gym';

  @override
  String get gymName => 'Name';

  @override
  String get gymNameHint => 'Home, Fitness centre…';

  @override
  String get gymDefaultName => 'My gym';

  @override
  String get gymPresets => 'Start from';

  @override
  String get gymPresetCommercial => 'Large gym';

  @override
  String get gymPresetCommercialHint => 'Everything';

  @override
  String get gymPresetHome => 'Home gym';

  @override
  String get gymPresetHomeHint => 'Dumbbells and a bench';

  @override
  String get gymPresetBodyweight => 'Bodyweight';

  @override
  String get gymPresetBodyweightHint => 'No equipment';

  @override
  String get gymEquipment => 'Equipment';

  @override
  String gymSelectedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count selected',
      zero: 'None selected',
    );
    return '$_temp0';
  }

  @override
  String get gymSummaryEmpty =>
      'Nothing selected yet, so only bodyweight exercises fit. Tick what this gym has below.';

  @override
  String gymSummaryShowAll(int count) {
    return 'Show all $count';
  }

  @override
  String get gymSummaryShowLess => 'Show less';

  @override
  String gymSummaryMore(int count) {
    return '+$count more';
  }

  @override
  String get gymGroupFreeWeights => 'Free weights';

  @override
  String get gymGroupMachines => 'Machines and cables';

  @override
  String get gymGroupBodyweight => 'Bodyweight';

  @override
  String get gymGroupAccessories => 'Accessories';

  @override
  String gymGroupCount(int selected, int total) {
    return '$selected of $total';
  }

  @override
  String get gymSelectAll => 'Select all';

  @override
  String get gymSelectNone => 'Clear';

  @override
  String get gymCategoryFreeWeights => 'Free weights';

  @override
  String get gymCategoryBenchesRacks => 'Benches and racks';

  @override
  String get gymCategoryCable => 'Cables';

  @override
  String get gymCategoryMachines => 'Machines';

  @override
  String get gymCategoryBandsSuspension => 'Bands and suspension';

  @override
  String get gymCategoryCardio => 'Cardio';

  @override
  String get gymCategoryAccessories => 'Accessories';

  @override
  String get gymPresetHotel => 'Hotel';

  @override
  String get gymPresetHotelHint => 'Light dumbbells and cardio';

  @override
  String get gymPresetOutdoors => 'Outdoors';

  @override
  String get gymPresetOutdoorsHint => 'Bars in a park';

  @override
  String get gymSearchHint => 'Search equipment';

  @override
  String gymSearchNone(String query) {
    return 'No equipment matches “$query”.';
  }

  @override
  String get gymWeights => 'Weights';

  @override
  String get gymWeightsHint =>
      'Which weights this gym has, so suggestions round to them.';

  @override
  String get gymWeightDumbbells => 'Dumbbells';

  @override
  String get gymWeightKettlebells => 'Kettlebells';

  @override
  String get gymWeightPlates => 'Bar and plates';

  @override
  String get gymWeightStack => 'Machine stacks';

  @override
  String get gymWeightsUsual => 'Usual set';

  @override
  String gymWeightsSummary(int count, String from, String to) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count weights',
      one: '1 weight',
    );
    return '$_temp0 · $from–$to';
  }

  @override
  String get gymWeightsPick => 'Tap the weights this gym has.';

  @override
  String get gymWeightsUseUsual => 'Use the usual set';

  @override
  String get gymWeightsDone => 'Done';

  @override
  String get gymPlatesFromSettings => 'As in Settings';

  @override
  String get gymPlatesOwn => 'This gym has its own bar and plates';

  @override
  String get gymPlatesOwnHint =>
      'Otherwise the bars and plates from Settings are used.';

  @override
  String get gymPlatesBar => 'Bar';

  @override
  String get gymPlatesSizes => 'Plates';

  @override
  String get gymStackFrom => 'Lightest';

  @override
  String get gymStackTo => 'Heaviest';

  @override
  String get gymStackStep => 'Step';

  @override
  String gymStackSummary(String from, String to, String step) {
    return '$from–$to, steps of $step';
  }

  @override
  String get gymChipNone => 'No gym';

  @override
  String gymChipLabel(String name) {
    return 'Training at $name. Change gym';
  }

  @override
  String get gymSwitchTitle => 'Where are you training?';

  @override
  String get gymManage => 'Manage gyms';

  @override
  String get gymNote => 'Note';

  @override
  String get gymNoteHint => 'Opening hours, what is missing…';

  @override
  String get gymMore => 'More';

  @override
  String get gymDuplicate => 'Duplicate';

  @override
  String gymCopyName(String name) {
    return '$name (copy)';
  }

  @override
  String get gymDelete => 'Delete gym';

  @override
  String gymDeleteTitle(String name) {
    return 'Delete $name?';
  }

  @override
  String get gymDeleteBody =>
      'Your workouts stay. Only the gym and its equipment list go.';

  @override
  String gymFilterOn(String name) {
    return 'Only what $name allows';
  }

  @override
  String gymFilterHidden(int count, String name) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count more outside $name',
      one: '1 more outside $name',
    );
    return '$_temp0';
  }

  @override
  String get gymFilterShowAll => 'Show all exercises';

  @override
  String gymMissing(String name, String equipment) {
    return '$name has no $equipment.';
  }

  @override
  String gymSuggested(String name) {
    return 'Possible at $name';
  }

  @override
  String get gymSuggestedAny => 'Same muscle';

  @override
  String get gymSuggestedNone => 'Nothing for this muscle is possible here.';

  @override
  String get gymChooseFromLibrary => 'Choose from library';

  @override
  String get gymTrainedBefore => 'Trained';

  @override
  String get recTitle => 'Recovery';

  @override
  String get recAllFresh => 'Everything is fresh';

  @override
  String get recAllFreshBody => 'Train and the map shows what needs rest.';

  @override
  String get recFront => 'Front';

  @override
  String get recBack => 'Back';

  @override
  String get recLegendTired => 'Tired';

  @override
  String get recLegendFresh => 'Fresh';

  @override
  String get recFresh => 'Fresh';

  @override
  String recReadyIn(String time) {
    return 'fresh in $time';
  }

  @override
  String recDaysHours(int days, int hours) {
    return '$days d $hours h';
  }

  @override
  String recDays(int days) {
    return '$days d';
  }

  @override
  String recHours(int hours) {
    return '$hours h';
  }

  @override
  String get recUnderHour => 'under 1 h';

  @override
  String recPercent(int percent) {
    return '$percent %';
  }

  @override
  String get recReady => 'Ready to train';

  @override
  String get recResting => 'Needs rest';

  @override
  String recCardFresh(String muscles) {
    return 'Fresh: $muscles';
  }

  @override
  String recCardTired(String muscles) {
    return 'Recovering: $muscles';
  }

  @override
  String get recOpenMap => 'Recovery map';

  @override
  String get recGenerate => 'Generate workout';

  @override
  String get recGenerateHint => 'From what is fresh and what your gym has';

  @override
  String get recHowTitle => 'How this is estimated';

  @override
  String get recHowBody =>
      'Hard sets tire the muscle an exercise targets fully and its helpers partly. Small muscles recover in about two days, large ones in up to four.';

  @override
  String get genGym => 'Gym';

  @override
  String get genGymNone => 'No gym: all exercises';

  @override
  String get genManageGyms => 'Manage gyms';

  @override
  String get genMinutes => 'Time';

  @override
  String get genFocusAuto => 'Auto';

  @override
  String get genFocusFullBody => 'Full body';

  @override
  String get genFocusUpper => 'Upper';

  @override
  String get genFocusLower => 'Lower';

  @override
  String get genFocusPush => 'Push';

  @override
  String get genFocusPull => 'Pull';

  @override
  String get genFocusLegs => 'Legs';

  @override
  String get genRirHint => 'Working sets say how many reps to leave in reserve';

  @override
  String genAutoPicked(String focus) {
    return 'Auto chose $focus: the freshest today';
  }

  @override
  String genSets(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count sets',
      one: '1 set',
    );
    return '$_temp0';
  }

  @override
  String genAbout(int minutes) {
    return 'about $minutes min';
  }

  @override
  String genSetsLine(int sets, String reps) {
    return '$sets × $reps';
  }

  @override
  String genWarmups(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count warm-ups',
      one: '1 warm-up',
    );
    return '$_temp0';
  }

  @override
  String get genReplace => 'Replace';

  @override
  String get genRemove => 'Remove';

  @override
  String genReplaceTitle(String name) {
    return 'Replace $name';
  }

  @override
  String get genShuffle => 'Shuffle';

  @override
  String get genStart => 'Start workout';

  @override
  String get genStartFailed => 'Could not start the workout';

  @override
  String get genEmptyTitle => 'Nothing to choose from';

  @override
  String get genEmptyBody =>
      'This gym has no equipment for this focus. Try another gym or focus.';

  @override
  String genWorkoutName(String focus) {
    return '$focus · generated';
  }

  @override
  String get settingsGroupAppearance => 'Appearance';

  @override
  String get settingsGroupUnits => 'Units';

  @override
  String get settingsGroupTimer => 'Rest timer';

  @override
  String get settingsGroupWorkout => 'Workout';

  @override
  String get settingsGroupPlates => 'Plates calculator';

  @override
  String get settingsGroupProgram => 'Program';

  @override
  String get settingsGroupData => 'Data';

  @override
  String get settingsGroupAccount => 'Account';

  @override
  String get settingsGroupAbout => 'About';

  @override
  String get settingsTheme => 'Theme';

  @override
  String get settingsThemeSystem => 'System';

  @override
  String get settingsThemeLight => 'Light';

  @override
  String get settingsThemeDark => 'Dark';

  @override
  String get settingsWeightUnit => 'Weight unit';

  @override
  String get settingsUnitKg => 'Kilograms';

  @override
  String get settingsUnitLb => 'Pounds';

  @override
  String get settingsUnitHint =>
      'Weights are always stored in kilograms and converted for display, so switching never changes your log.';

  @override
  String get settingsTimerEnabled => 'Rest timer';

  @override
  String get settingsTimerEnabledOn => 'Starts by itself when you log a set.';

  @override
  String get settingsTimerEnabledOff => 'Off. It never starts by itself.';

  @override
  String get settingsTimerStyle => 'Look';

  @override
  String get settingsTimerStyleNormal => 'Card';

  @override
  String get settingsTimerStyleMini => 'Mini';

  @override
  String get settingsTimerStyleAutomatic => 'Auto';

  @override
  String get settingsTimerStyleNormalHint =>
      'A full card at the bottom of the screen.';

  @override
  String get settingsTimerStyleMiniHint => 'A small circle in the corner.';

  @override
  String get settingsTimerStyleAutomaticHint =>
      'A card that shrinks to a circle after 15 seconds.';

  @override
  String get settingsTimerBeep => 'Sound';

  @override
  String get settingsTimerBeepOff => 'Off';

  @override
  String get settingsTimerBeepEnd => 'End';

  @override
  String get settingsTimerBeepLast5 => '5 s';

  @override
  String get settingsTimerBeepLast10 => '10 s';

  @override
  String get settingsTimerBeepOffHint => 'No sound.';

  @override
  String get settingsTimerBeepEndHint => 'One beep when the rest is over.';

  @override
  String get settingsTimerBeepLast5Hint =>
      'Beeps through the last 5 seconds and at the end. With the phone locked, only the end beep sounds.';

  @override
  String get settingsTimerBeepLast10Hint =>
      'Beeps through the last 10 seconds and at the end. With the phone locked, only the end beep sounds.';

  @override
  String get settingsTimerLockedSilent => 'Allow notifications';

  @override
  String get settingsTimerLockedSilentHint =>
      'Notifications are off, so a rest that ends while the phone is locked or the app is in the background makes no sound.';

  @override
  String get settingsTimerLowersAudio => 'Lower other audio';

  @override
  String get settingsTimerLowersAudioHint =>
      'Turns music or podcasts down while the timer beeps.';

  @override
  String get settingsTimerVibration => 'Vibration';

  @override
  String get settingsTimerVibrationHint => 'Vibrates when the rest is over.';

  @override
  String get settingsExtraSets => 'Extra sets';

  @override
  String get settingsExtraSetsHint =>
      'Add or remove working sets during a workout.';

  @override
  String get settingsProgressTips => 'Progress tips';

  @override
  String get settingsProgressTipsHint =>
      'Weight and rep suggestions for warm-up and working sets.';

  @override
  String get settingsPlatesCalculator => 'Plates calculator';

  @override
  String get settingsPlatesCalculatorHint =>
      'Shows which plates to load on each side.';

  @override
  String get settingsPlatesConfig => 'Bars and plates';

  @override
  String settingsPlatesSummary(String bar, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count plates',
      one: '1 plate',
    );
    return '$bar bar · $_temp0';
  }

  @override
  String settingsPlatesUnitHint(String unit) {
    return 'Everything here is in $unit. You change the unit in Settings.';
  }

  @override
  String get settingsPlatesGroupBars => 'Bars';

  @override
  String get settingsPlatesBarbell => 'Barbell';

  @override
  String get settingsPlatesDumbbell => 'Dumbbell handle';

  @override
  String get settingsPlatesDumbbellHint =>
      'The empty handle of one loadable dumbbell.';

  @override
  String get settingsPlatesOtherBar => 'Other bar';

  @override
  String get settingsPlatesOtherBarHint => 'An EZ bar or a short bar.';

  @override
  String get settingsPlatesGroupPlates => 'Plates';

  @override
  String get settingsPlatesListHint =>
      'Every plate size you can load. Tap one to remove it.';

  @override
  String get settingsPlatesAdd => 'Add';

  @override
  String get settingsPlatesAddHint => 'New plate';

  @override
  String get settingsPlatesInvalid => 'Enter a weight above zero.';

  @override
  String get settingsPlatesDuplicate => 'This plate is already in the list.';

  @override
  String settingsPlatesRemove(String plate) {
    return 'Remove $plate';
  }

  @override
  String get settingsPlatesRestore => 'Restore defaults';

  @override
  String get settingsShowSchedule => 'Weekly schedule';

  @override
  String get settingsShowScheduleHint =>
      'Shows the calendar of training and rest days with a week\'s days.';

  @override
  String get settingsDataExport => 'Export a backup';

  @override
  String get settingsDataExportHint =>
      'Programs, exercises, workouts, notes, settings and health data in one file.';

  @override
  String get settingsAutoBackup => 'Automatic backup';

  @override
  String settingsAutoBackupOffHint(String store) {
    return 'Off. After every exercise and every workout you finish, update one backup file in a folder you choose. It leaves out health data, heart rate and workouts from $store; Export a backup has them.';
  }

  @override
  String settingsAutoBackupOnHint(String folder, String store) {
    return 'On. After every exercise and every workout you finish, the backup file in $folder is updated. It leaves out health data, heart rate and workouts from $store.';
  }

  @override
  String settingsAutoBackupLastSaved(String folder, String store, String when) {
    return 'On. After every exercise and every workout you finish, the backup file in $folder is updated. It leaves out health data, heart rate and workouts from $store. Last at $when.';
  }

  @override
  String settingsAutoBackupFolderLost(String folder) {
    return 'Can\'t reach $folder any more. Tap to choose the folder again.';
  }

  @override
  String settingsAutoBackupFailed(String folder) {
    return 'The last backup to $folder didn\'t save. Tap to try again.';
  }

  @override
  String get settingsAutoBackupSomeFolder => 'your folder';

  @override
  String get settingsAutoBackupNow => 'Back up now';

  @override
  String get settingsAutoBackupChangeFolder => 'Choose another folder';

  @override
  String get settingsAutoBackupTurnOff => 'Turn off';

  @override
  String settingsAutoBackupTurnedOn(String folder) {
    return 'Backups will be saved to $folder';
  }

  @override
  String settingsAutoBackupSaved(String folder) {
    return 'Backup saved to $folder';
  }

  @override
  String settingsAutoBackupNotSaved(String folder) {
    return 'Couldn\'t save the backup to $folder';
  }

  @override
  String get settingsAutoBackupNoFolder => 'Couldn\'t open that folder';

  @override
  String get settingsAutoBackupTurnedOff => 'Automatic backup turned off';

  @override
  String get settingsDataExportCsv => 'Export CSV';

  @override
  String get settingsDataExportCsvHint =>
      'Workouts, body weight, measurements and wellness days as spreadsheet files.';

  @override
  String get settingsDataExportCsvEmpty => 'Nothing to export yet';

  @override
  String get settingsDataImport => 'Import from a file';

  @override
  String get settingsDataImportHint =>
      'A Sore Today backup or an export from the old SoreToday app.';

  @override
  String get settingsDataDeleteHistory => 'Delete training history';

  @override
  String get settingsDataDeleteHistoryHint =>
      'Removes every workout and logged set.';

  @override
  String get settingsDataDeleteEverything => 'Delete everything';

  @override
  String get settingsDataDeleteEverythingHint =>
      'Removes your plans, workouts, body weight, measurements and Wellness data. Settings stay.';

  @override
  String get settingsDataExportFailed => 'Could not export your data';

  @override
  String get settingsDataImportNotRecognised =>
      'This file is neither a Sore Today backup nor a SoreToday export';

  @override
  String get settingsDataImportNewer =>
      'This backup comes from a newer version of the app. Update the app and try again.';

  @override
  String get settingsDataImportDamaged =>
      'This backup is damaged and cannot be read. Nothing was changed.';

  @override
  String get settingsDataImportFailed =>
      'Could not import the file. Nothing was changed.';

  @override
  String get settingsDataImportDoneTitle => 'Import finished';

  @override
  String get settingsDataImportBackupBody =>
      'The backup was added to what is already here; whatever both had now matches the backup.';

  @override
  String settingsDataImportLegacyBody(String program) {
    return '$program is now the program you follow.';
  }

  @override
  String get settingsDataResultPrograms => 'Programs';

  @override
  String get settingsDataResultExercises => 'Exercises';

  @override
  String get settingsDataResultWorkouts => 'Workouts';

  @override
  String get settingsDataResultSets => 'Sets';

  @override
  String get settingsDataResultNotes => 'Notes';

  @override
  String get settingsDataResultSettings => 'Settings taken over';

  @override
  String settingsDataWarnings(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count things to check',
      one: '1 thing to check',
    );
    return '$_temp0';
  }

  @override
  String get settingsDataDone => 'Done';

  @override
  String get settingsDataHistoryDeleted => 'Training history deleted';

  @override
  String get settingsDataEverythingDeleted => 'All data deleted';

  @override
  String get settingsDataDeleteFailed =>
      'Could not delete. Nothing was changed.';

  @override
  String get settingsDataDeleteHistoryTitle => 'Delete training history?';

  @override
  String get settingsDataDeleteHistoryBody =>
      'Every workout and logged set will be gone for good. Your programs, exercises, notes and settings stay.';

  @override
  String get settingsDataDeleteEverythingTitle => 'Delete everything?';

  @override
  String get settingsDataDeleteEverythingBody =>
      'Programs, routines, exercises, workouts, notes, gyms, body weight, measurements, progress photos and Wellness data will be gone for good. Only your settings stay. Export a backup first if you may want them back; photos are not in it.';

  @override
  String get settingsDataConfirmWord => 'DELETE';

  @override
  String settingsDataConfirmPrompt(String word) {
    return 'Type $word to confirm';
  }

  @override
  String get settingsDataConfirmCancel => 'Cancel';

  @override
  String get settingsDataConfirmDelete => 'Delete for good';

  @override
  String get settingsAccountTitle => 'Sign-in and sync';

  @override
  String get settingsAccountBody =>
      'Sign in to keep your training safe and the same on every device. Without an account everything stays on this phone.';

  @override
  String get settingsAccountApple => 'Sign in with Apple';

  @override
  String get settingsAccountGoogle => 'Sign in with Google';

  @override
  String get settingsAccountEmail => 'Sign in with e-mail';

  @override
  String get accountTermsNote =>
      'By signing in you agree to the Terms of use. The Privacy policy says what is kept and how to delete it.';

  @override
  String accountTermsNoteOther(String name) {
    return 'By signing in you agree to the Terms of use. $name is run by somebody else, so ask them how they treat your data.';
  }

  @override
  String get accountSignedIn => 'Signed in';

  @override
  String get accountSyncNow => 'Sync now';

  @override
  String get accountSyncing => 'Syncing…';

  @override
  String accountLastSynced(String time) {
    return 'Last synced $time';
  }

  @override
  String get accountNeverSynced => 'Not synced yet';

  @override
  String get accountSyncOffline =>
      'No connection. Changes wait on this phone and go up later.';

  @override
  String get accountSyncSignedOut =>
      'The session ran out. Sign in again to keep syncing.';

  @override
  String get accountSyncServer =>
      'The server did not take the changes. They stay on this phone; try again later.';

  @override
  String get accountSignOut => 'Sign out';

  @override
  String get accountSignOutTitle => 'Sign out?';

  @override
  String get accountSignOutBody =>
      'Your data stays on this phone. What you change while signed out goes up when you sign in again.';

  @override
  String get accountDelete => 'Delete account';

  @override
  String get accountDeleteTitle => 'Delete your account?';

  @override
  String get accountDeleteBody =>
      'Your account and everything synced to it are deleted from the server for good. What is on this phone stays here.';

  @override
  String get accountDeleteDone => 'Account deleted';

  @override
  String get accountSignInStaysTitle =>
      'Your data is deleted, your sign-in is not';

  @override
  String accountSignInStaysOurs(String email) {
    return 'Everything in your account is gone. The sign-in with your e-mail address could not be deleted. Write to $email and we delete it.';
  }

  @override
  String get accountSignInStaysOther =>
      'Everything in your account is gone. The sign-in with your e-mail address could not be deleted. Ask whoever runs this server to delete it.';

  @override
  String get accountDeleteFailed =>
      'Could not delete the account. Try again when you are online.';

  @override
  String get accountEmailHint => 'E-mail';

  @override
  String get accountEmailSend => 'Send code';

  @override
  String accountEmailSent(String email) {
    return 'We sent a code to $email. Enter it here, or open the link in the e-mail on this phone.';
  }

  @override
  String get accountCodeHint => 'Code from the e-mail';

  @override
  String get accountCodeVerify => 'Sign in';

  @override
  String get accountSignInWrongCode =>
      'That code did not work. Check it or ask for a new one.';

  @override
  String get accountSignInOffline =>
      'No connection. Try again when you are online.';

  @override
  String get accountSignInFailed => 'Signing in did not work. Try again.';

  @override
  String get accountSwitchTitle => 'This phone holds another account\'s data';

  @override
  String get accountSwitchBody =>
      'The training on this phone belongs to the account that was signed in before, and it is not mixed into this one. Back it up first if you want to keep it, then replace it with this account\'s data.';

  @override
  String get accountSwitchBackup => 'Back up first';

  @override
  String get accountSwitchReplace => 'Replace with this account';

  @override
  String get accountSwitchCancel => 'Sign out again';

  @override
  String get settingsAboutVersion => 'Version';

  @override
  String settingsAboutVersionValue(String version, String build) {
    return '$version ($build)';
  }

  @override
  String get settingsAboutPrivacy => 'Privacy policy';

  @override
  String get settingsAboutTerms => 'Terms of use';

  @override
  String get settingsAboutSupport => 'Support';

  @override
  String get settingsAboutHealth => 'Not a medical device';

  @override
  String get settingsAboutHealthHint =>
      'Readiness, recovery and biological age are estimates. Ask a doctor before you start training, or when something hurts.';

  @override
  String get settingsAboutLicences => 'Licences';

  @override
  String get settingsAboutLicencesHint => 'Open-source software in this app.';

  @override
  String get mediaPlay => 'Play animation';

  @override
  String get mediaPause => 'Pause animation';

  @override
  String get mediaShow => 'Show the movement';

  @override
  String get mediaWrongPicture => 'Wrong picture?';

  @override
  String get mediaPictureChoose => 'Choose the right exercise';

  @override
  String get mediaPictureNone => 'Show no picture';

  @override
  String get tabToday => 'Today';

  @override
  String get tabWorkouts => 'Workouts';

  @override
  String get quickEmpty => 'Empty';

  @override
  String get quickSmart => 'Smart';

  @override
  String get quickCardio => 'Cardio';

  @override
  String get quickEmptyCaption => 'Add as you go';

  @override
  String quickSmartCaption(String what, int minutes) {
    return '$what · $minutes min';
  }

  @override
  String get wkProgramTitle => 'Program';

  @override
  String get wkAllPrograms => 'All programs';

  @override
  String planWeek(String unit, int week) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'Cycle',
      'other': 'Week',
    });
    return '$_temp0 $week';
  }

  @override
  String wkWeekOf(String unit, int week, int weeks) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'Cycle',
      'other': 'Week',
    });
    return '$_temp0 $week of $weeks';
  }

  @override
  String wkDaysAWeek(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days a week',
      one: '1 day a week',
    );
    return '$_temp0';
  }

  @override
  String wkCycleDone(String unit) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'Run',
      'other': 'Cycle',
    });
    return '$_temp0 done';
  }

  @override
  String get wkDayToday => 'Today';

  @override
  String get wkDayUpNext => 'Up next';

  @override
  String get wkOpenProgram => 'Open program';

  @override
  String get wkNoProgramTitle => 'Train by a program';

  @override
  String get wkNoProgramBody =>
      'A program plans your weeks: which days, which exercises and how hard. Today then shows each day for you.';

  @override
  String get wkRoutinesTitle => 'My routines';

  @override
  String wkSeeAll(int count) {
    return 'See all $count';
  }

  @override
  String wkFolderLine(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Folder · $count routines',
      one: 'Folder · 1 routine',
    );
    return '$_temp0';
  }

  @override
  String get wkNoRoutinesLine => 'Your own workouts to start any day.';

  @override
  String get wkPlansTitle => 'Start from a plan';

  @override
  String get wkReadyMade => 'Ready-made plans';

  @override
  String get wkReadyMadeSub => 'Programs and routines to add and make your own';

  @override
  String get wkImport => 'Import';

  @override
  String get wkImportSub => 'A plan file, a program or your history';

  @override
  String get wkNewProgramSub => 'Your own weeks and days, built from scratch';

  @override
  String get wkImportPlanFile => 'A plan file';

  @override
  String get wkImportPlanFileSub => 'Routines or a program someone shared';

  @override
  String get wkImportProgram => 'A program or a SoreToday export';

  @override
  String get wkImportProgramSub =>
      'A program file, or everything from the old app';

  @override
  String get wkImportHistory => 'History from another app';

  @override
  String get wkImportHistorySub => 'Hevy, Strong, FitNotes or Fitbod';

  @override
  String get wkSearch => 'Search';

  @override
  String get wkSearchHint => 'Routines and programs';

  @override
  String wkSearchNothing(String query) {
    return 'Nothing matches “$query”';
  }

  @override
  String get wkActiveProgram => 'Following now';

  @override
  String get progressEmptyTitle => 'Your progress shows here';

  @override
  String get progressEmptyBody =>
      'Charts, records, muscle volume and recovery fill in as you train. Log your weight and measurements above any time.';

  @override
  String get progressEmptyAction => 'Start your first workout';

  @override
  String gymChipToday(String name) {
    return '$name · today';
  }

  @override
  String get gymTodayTitle => 'Where do you train today?';

  @override
  String get gymTodayYours => 'Your gyms';

  @override
  String get gymTodayTravelling => 'Travelling today';

  @override
  String gymUsualName(String name) {
    return '$name (usual)';
  }

  @override
  String gymMakeUsual(String name) {
    return 'Make $name your usual gym';
  }

  @override
  String get gymTravelHotel => 'Hotel gym';

  @override
  String get gymTravelOutdoors => 'Park or outdoors';

  @override
  String get gymTravelBodyweight => 'No equipment';

  @override
  String smartTodayMinutes(int minutes) {
    return '~$minutes min';
  }

  @override
  String get smartTodaySetProfile => 'Set your goal for a better fit';

  @override
  String get smartTodayAdjust => 'Adjust';

  @override
  String get todayPickDay => 'Pick another day';

  @override
  String todayPickDayTitle(String unit, int week) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'Cycle',
      'other': 'Week',
    });
    return '$_temp0 $week: pick a day';
  }

  @override
  String todayPickDayOption(String day, String status) {
    return '$day · $status';
  }

  @override
  String get todayModeProgram => 'Program';

  @override
  String get todayModeRoutine => 'Routine';

  @override
  String get todayModeSmart => 'Smart';

  @override
  String get todayNoProgramBody =>
      'A program plans your weeks for you: which days, which exercises and how hard. Pick a ready-made one, or train by your routines or a Smart workout instead.';

  @override
  String get todayEmptyWorkoutHint =>
      'An empty workout starts with no exercises: add them as you go.';

  @override
  String get glanceStrength => 'Strength';

  @override
  String glanceOf(int done, int total) {
    return '$done of $total';
  }

  @override
  String glanceDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'days',
      one: 'day',
    );
    return '$_temp0';
  }

  @override
  String get glanceMinutes => 'minutes';

  @override
  String get glanceRecovery => 'Recovery';

  @override
  String get glanceFresh => 'Fresh';

  @override
  String get glanceAllReady => 'all muscles ready';

  @override
  String get glanceResting => 'still recovering';

  @override
  String get tabProgress => 'Progress';

  @override
  String get tabProfile => 'Profile';

  @override
  String get workoutsHistory => 'History';

  @override
  String get exLinkLibrary => 'Link to library exercise';

  @override
  String get exLinkedLibrary => 'Library exercise';

  @override
  String get exUnlinkLibrary => 'Unlink';

  @override
  String get exLinkPickLibrary => 'Pick an exercise from the library';

  @override
  String get exHistoryAllWorkouts => 'All workouts';

  @override
  String get exHistoryOutsidePrograms => 'Outside a program';

  @override
  String get exHistoryAllWeeks => 'All weeks';

  @override
  String get exHistoryFilterTitle => 'Show workouts';

  @override
  String get exHistoryWeekTitle => 'Week';

  @override
  String exHistoryWeek(int week) {
    return 'Week $week';
  }

  @override
  String get libMuscleNeck => 'Neck';

  @override
  String get libMuscleFrontDelts => 'Front delts';

  @override
  String get libMuscleObliques => 'Obliques';

  @override
  String get libMuscleSerratus => 'Serratus';

  @override
  String get libMuscleAbductors => 'Abductors';

  @override
  String get libMuscleHipFlexors => 'Hip flexors';

  @override
  String get libRegionChest => 'Chest';

  @override
  String get libRegionBack => 'Back';

  @override
  String get libRegionShoulders => 'Shoulders';

  @override
  String get libRegionArms => 'Arms';

  @override
  String get libRegionCore => 'Core';

  @override
  String get libRegionLegs => 'Legs';

  @override
  String get libRegionCardio => 'Cardio';

  @override
  String get libRegionOther => 'Other';

  @override
  String get libEqBodyweight => 'Bodyweight';

  @override
  String get libEqBarbell => 'Barbell';

  @override
  String get libEqDumbbell => 'Dumbbells';

  @override
  String get libEqKettlebell => 'Kettlebell';

  @override
  String get libEqEzBar => 'EZ bar';

  @override
  String get libEqTrapBar => 'Trap bar';

  @override
  String get libEqCable => 'Cable';

  @override
  String get libEqMachine => 'Machine';

  @override
  String get libEqSmithMachine => 'Smith machine';

  @override
  String get libEqSledMachine => 'Leg press / hack sled';

  @override
  String get libEqBand => 'Resistance band';

  @override
  String get libEqPullUpBar => 'Pull-up bar';

  @override
  String get libEqDipStation => 'Dip bars';

  @override
  String get libEqBench => 'Bench';

  @override
  String get libEqAddedWeight => 'Added weight';

  @override
  String get libEqStabilityBall => 'Stability ball';

  @override
  String get libEqMedicineBall => 'Medicine ball';

  @override
  String get libEqBosu => 'Bosu';

  @override
  String get libEqFoamRoller => 'Foam roller';

  @override
  String get libEqAbWheel => 'Ab wheel';

  @override
  String get libEqRope => 'Rope';

  @override
  String get libEqCardioMachine => 'Cardio machine';

  @override
  String get libEqOther => 'Other';

  @override
  String get libSourceAll => 'All';

  @override
  String get libSourceUsed => 'Used';

  @override
  String get libSourceMine => 'Mine';

  @override
  String get libSourceLibrary => 'Library';

  @override
  String get libFilterMuscle => 'Muscle';

  @override
  String get libFilterEquipment => 'Equipment';

  @override
  String get libFilterAllMuscles => 'All muscles';

  @override
  String get libFilterAnyEquipment => 'All equipment';

  @override
  String get libFilterClear => 'Clear';

  @override
  String get libNoMuscle => 'None';

  @override
  String get libFieldSecondary => 'Also works';

  @override
  String get libChoose => 'Choose';

  @override
  String get libDone => 'Done';

  @override
  String get libSteps => 'How to do it';

  @override
  String get libNoVideo => 'No video yet';

  @override
  String get libAddVideo => 'Add video link';

  @override
  String get libVideoLink => 'Video link';

  @override
  String get libVideoSheetBody =>
      'Paste a YouTube link and the exercise gets its preview.';

  @override
  String get libVideoHint => 'https://youtu.be/…';

  @override
  String get libVideoRemove => 'Remove link';

  @override
  String get libPickerTitle => 'Choose exercise';

  @override
  String get libPickerRecent => 'Recent';

  @override
  String get libPickerOther => 'Other exercises';

  @override
  String get libPickerDetails => 'Exercise details';

  @override
  String libShowResults(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Show $count exercises',
      one: 'Show 1 exercise',
      zero: 'No exercises',
    );
    return '$_temp0';
  }

  @override
  String libFilterMuscleCount(int count) {
    return '$count muscles';
  }

  @override
  String libFilterEquipmentCount(int count) {
    return 'Equipment · $count';
  }

  @override
  String libStepCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count steps',
      one: '1 step',
    );
    return '$_temp0';
  }

  @override
  String libPickerCreate(String name) {
    return 'Create “$name”';
  }

  @override
  String get actionSave => 'Save';

  @override
  String get actionDelete => 'Delete';

  @override
  String get statRecord => 'Personal record';

  @override
  String statMinutes(int minutes) {
    return '$minutes min';
  }

  @override
  String statHoursMinutes(int hours, String minutes) {
    return '$hours h $minutes min';
  }

  @override
  String statReps(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count reps',
      one: '1 rep',
    );
    return '$_temp0';
  }

  @override
  String statWorkouts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count workouts',
      one: '1 workout',
    );
    return '$_temp0';
  }

  @override
  String get statToday => 'Today';

  @override
  String get statYesterday => 'Yesterday';

  @override
  String statDaysAgo(int days) {
    return '$days days ago';
  }

  @override
  String statCycleWeek(int cycle, int week) {
    return 'Cycle $cycle · Week $week';
  }

  @override
  String get muscleChest => 'Chest';

  @override
  String get muscleBack => 'Back';

  @override
  String get muscleLats => 'Lats';

  @override
  String get muscleMidBack => 'Mid back';

  @override
  String get muscleLowerBack => 'Lower back';

  @override
  String get muscleTraps => 'Traps';

  @override
  String get muscleShoulders => 'Shoulders';

  @override
  String get muscleSideDelts => 'Side delts';

  @override
  String get muscleRearDelts => 'Rear delts';

  @override
  String get muscleBiceps => 'Biceps';

  @override
  String get muscleTriceps => 'Triceps';

  @override
  String get muscleForearms => 'Forearms';

  @override
  String get muscleAbs => 'Abs';

  @override
  String get muscleGlutes => 'Glutes';

  @override
  String get muscleQuads => 'Quads';

  @override
  String get muscleHamstrings => 'Hamstrings';

  @override
  String get muscleAdductors => 'Adductors';

  @override
  String get muscleCalves => 'Calves';

  @override
  String get muscleLegs => 'Legs';

  @override
  String get muscleFullBody => 'Full body';

  @override
  String get muscleCardio => 'Cardio';

  @override
  String get muscleWeakPoint => 'Weak point';

  @override
  String get muscleOther => 'Other';

  @override
  String get exSearchHint => 'Search exercises';

  @override
  String get exFilterUsed => 'Used by me';

  @override
  String get exGroupAlphabet => 'A–Z';

  @override
  String get exGroupMuscle => 'Muscle';

  @override
  String exCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count exercises',
      one: '1 exercise',
    );
    return '$_temp0';
  }

  @override
  String get exNeverDone => 'Not done yet';

  @override
  String get exOwn => 'Own';

  @override
  String get exArchived => 'Deleted';

  @override
  String get exAdd => 'New exercise';

  @override
  String get exEdit => 'Edit exercise';

  @override
  String get exDelete => 'Delete exercise';

  @override
  String get exFieldName => 'Name';

  @override
  String get exFieldNameHint => 'e.g. Cable Y raise';

  @override
  String get exFieldMuscle => 'Muscle group';

  @override
  String get exFieldPhoto => 'Photo';

  @override
  String get exPhotoChange => 'Change';

  @override
  String get exPhotoRemove => 'Remove';

  @override
  String get exPhotoNotSaved =>
      'The exercise is saved, but not its photo. Try adding the photo again.';

  @override
  String get exPhotoShow => 'Show the photo';

  @override
  String get exPhotoPrivacy =>
      'Stays on this phone. It is not synced or put in this app\'s backups and exports.';

  @override
  String get exFieldVideo => 'Video link';

  @override
  String get exFieldVideoHint => 'YouTube link (optional)';

  @override
  String get exFieldMeasure => 'Measured by';

  @override
  String get exMeasureWeight => 'Weight × reps';

  @override
  String get exMeasureTime => 'Time';

  @override
  String get exMeasureText => 'Text';

  @override
  String get exMeasureWeightHelp => 'Weight and repetitions.';

  @override
  String get exMeasureTimeHelp =>
      'Seconds instead of repetitions, e.g. a plank.';

  @override
  String get exMeasureTextHelp =>
      'A word instead of a weight, e.g. the colour of a band.';

  @override
  String get exMeasureChoice => 'List';

  @override
  String get exMeasureChoiceHelp =>
      'Pick each set\'s load from your own list, e.g. band colours. Reps stay numbers.';

  @override
  String get choiceValues => 'Values, in order';

  @override
  String get choiceLaterIs => 'Further down the list is';

  @override
  String get choiceHarder => 'Harder';

  @override
  String get choiceEasier => 'Easier';

  @override
  String get choiceAdd => 'Add value';

  @override
  String get choiceNewHint => 'New value, e.g. Green';

  @override
  String get choiceLabelHint => 'Name';

  @override
  String choiceRemove(String label) {
    return 'Remove $label';
  }

  @override
  String choiceColour(String label) {
    return 'Colour of $label';
  }

  @override
  String get choiceNoColour => 'No colour';

  @override
  String get choiceEmpty => 'Add the values you pick from, in order.';

  @override
  String get choiceUseSaved => 'Use a list';

  @override
  String get choiceSave => 'Save list';

  @override
  String get choiceSaveTitle => 'Save this list';

  @override
  String get choiceSaveBody =>
      'Saved lists can be used in any plan. Each plan keeps its own copy.';

  @override
  String get choiceSaveName => 'List name';

  @override
  String choiceSaved(String name) {
    return 'Saved as $name';
  }

  @override
  String get choiceBuiltIn => 'Built in';

  @override
  String get choiceYourLists => 'Your lists';

  @override
  String get choiceResistanceBands => 'Resistance bands (colours)';

  @override
  String get choiceAssistanceBands => 'Assistance bands (colours)';

  @override
  String choiceListSummary(int count, String direction) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count values',
      one: '1 value',
    );
    return '$_temp0 · $direction';
  }

  @override
  String get choiceHarderDown => 'harder down the list';

  @override
  String get choiceEasierDown => 'easier down the list';

  @override
  String choiceDeleteSaved(String name) {
    return 'Delete $name';
  }

  @override
  String get choicePick => 'Pick a value';

  @override
  String get choiceNoList =>
      'This exercise has no list yet. Add values in the plan.';

  @override
  String get choiceClear => 'Clear';

  @override
  String choiceTip(int reps, String from, String value) {
    return '$reps reps at $from last time: try $value';
  }

  @override
  String get choiceRecordHardest => 'Hardest value';

  @override
  String get choiceRecordMostReps => 'Most reps by value';

  @override
  String get choiceProgressHint =>
      'Hardest value of each workout; higher is harder.';

  @override
  String choiceRepsAt(int reps) {
    return '$reps reps';
  }

  @override
  String get exNameRequired => 'Give the exercise a name';

  @override
  String get exVideoInvalid => 'This does not look like a link';

  @override
  String exDeleteTitle(String name) {
    return 'Delete $name?';
  }

  @override
  String get exDeleteBody =>
      'It leaves the exercise list. Workouts you trained it in stay as they are.';

  @override
  String get exEmptyTitle => 'No exercises yet';

  @override
  String get exEmptyBody => 'Import a program or add an exercise of your own.';

  @override
  String get exNoMatchTitle => 'Nothing found';

  @override
  String get exNoMatchBody => 'Try another name or clear the filters.';

  @override
  String get exClearFilters => 'Clear filters';

  @override
  String get exWatchVideo => 'Watch video';

  @override
  String get exOpenVideo => 'Open video';

  @override
  String get exCoachNote => 'From the program';

  @override
  String get exAlternatives => 'Alternatives';

  @override
  String get exNotes => 'My notes';

  @override
  String get exAddNote => 'Add note';

  @override
  String get exEditNote => 'Edit note';

  @override
  String get exNoteHint => 'Seat height, grip, what to watch…';

  @override
  String get exNoNotes =>
      'Keep your machine settings, grip and cues for next time here.';

  @override
  String get exNoteEdited => 'edited';

  @override
  String get exDeleteNote => 'Delete note';

  @override
  String exShowAllNotes(int count) {
    return 'Show all ($count)';
  }

  @override
  String get exShowLess => 'Show less';

  @override
  String get exRecords => 'Records';

  @override
  String get exRecordWeight => 'Heaviest';

  @override
  String get exRecordOneRm => 'Est. 1RM';

  @override
  String get exRecordReps => 'Most reps';

  @override
  String get exRecordVolume => 'Best volume';

  @override
  String get exProgress => 'Progress';

  @override
  String get exChartOneRm => 'Est. 1RM';

  @override
  String get exChartTopSet => 'Top set';

  @override
  String get exChartVolume => 'Volume';

  @override
  String get exChartNeedsData => 'Train it once more and a trend shows here.';

  @override
  String get exChartNoData => 'No weights logged yet.';

  @override
  String get exHistory => 'History';

  @override
  String get exNoHistoryTitle => 'Not trained yet';

  @override
  String get exNoHistoryBody =>
      'Once you log this exercise, every set shows up here.';

  @override
  String get histViewWorkouts => 'Workouts';

  @override
  String get histViewCalendar => 'Calendar';

  @override
  String get histViewProgress => 'Progress';

  @override
  String get histThisWeek => 'This week';

  @override
  String get histThisMonth => 'This month';

  @override
  String get histTotal => 'Total';

  @override
  String histRecords(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count records',
      one: '1 record',
    );
    return '$_temp0';
  }

  @override
  String get histUnfinished => 'Not finished';

  @override
  String get histEmptyTitle => 'No workouts yet';

  @override
  String get histEmptyBody =>
      'Every workout you finish shows up here, with its sets, records and your progress over time.';

  @override
  String get histEmptyImport => 'Import past workouts';

  @override
  String get histNoWorkoutThatDay => 'No workout on this day.';

  @override
  String get histPrevMonth => 'Previous month';

  @override
  String get histNextMonth => 'Next month';

  @override
  String get histTrainingDays => 'Training days';

  @override
  String get histPerWeek => 'Days per week';

  @override
  String get histStreak => 'Week streak';

  @override
  String get histExercisesTrained => 'Exercises';

  @override
  String get histWeeklyVolume => 'Weekly volume';

  @override
  String get histWeeklyVolumeSub => 'Weight × reps, last 12 weeks';

  @override
  String get histConsistency => 'Consistency';

  @override
  String get histConsistencySub => 'Training days per week';

  @override
  String histDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days',
      one: '1 day',
    );
    return '$_temp0';
  }

  @override
  String get histMuscleSets => 'Sets per muscle group';

  @override
  String get histRangeThisWeek => 'This week';

  @override
  String get histRangeLastWeek => 'Last week';

  @override
  String get histRangeFourWeeks => '4 weeks';

  @override
  String get histMuscleFourWeeksSub =>
      'Average per week over the last four weeks';

  @override
  String get histMuscleNone => 'No sets in this period.';

  @override
  String get actTitle => 'Activity';

  @override
  String get actWorkouts => 'Workouts';

  @override
  String get actPerWeek => 'Per week';

  @override
  String get actCurrentRun => 'Current run';

  @override
  String get actLongestRun => 'Longest run';

  @override
  String actWeeks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'weeks in a row',
      one: 'week in a row',
    );
    return '$_temp0';
  }

  @override
  String get actYearEmpty => 'No workouts in this year.';

  @override
  String get actTapDay => 'Tap a day on the map to see its workouts.';

  @override
  String actDaySets(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count work sets',
      one: '1 work set',
    );
    return '$_temp0';
  }

  @override
  String get actOlderYear => 'Year before';

  @override
  String get actNewerYear => 'Year after';

  @override
  String get actLegendHint => 'Shaded by work sets';

  @override
  String get actLegendFewer => 'Fewer';

  @override
  String get actLegendMore => 'More';

  @override
  String actCardYear(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count workouts this year',
      one: '1 workout this year',
    );
    return '$_temp0';
  }

  @override
  String actCardRun(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count weeks in a row',
      one: '1 week in a row',
      zero: 'No run of weeks going',
    );
    return '$_temp0';
  }

  @override
  String get volTitle => 'Muscle volume';

  @override
  String get volRangeCustom => 'Custom';

  @override
  String get volAveragePerWeek => 'average per week';

  @override
  String get volMuscles => 'Muscles';

  @override
  String get volSetsPerWeek => 'sets a week · vs before';

  @override
  String get volRangeHint =>
      'The light band marks 10–20 sets a week, where many lifters land when they want a muscle to grow. A guide, not a verdict: what suits you depends on your training.';

  @override
  String get volNotTrained => 'Not trained in this period';

  @override
  String get volHowTitle => 'How sets are counted';

  @override
  String get volHowBody =>
      'A working set counts as one set for the exercise\'s main muscles and as half a set for the muscles that help. Drop sets and other sets that continue the one before count half; warm-ups do not count. A set to failure counts like any other.';

  @override
  String get volLegendUnit => 'sets a week';

  @override
  String volSourcesTotal(String sets) {
    return '$sets sets in this period';
  }

  @override
  String get volSourcesNone => 'Nothing trained this muscle in this period.';

  @override
  String get volSourcesExercises => 'Exercises';

  @override
  String get volSourcesWorkouts => 'Workouts';

  @override
  String volSets(String sets) {
    return '$sets sets';
  }

  @override
  String get volCardNone => 'No sets this week yet.';

  @override
  String volCardTop(String muscles) {
    return 'This week: $muscles';
  }

  @override
  String get histDuration => 'Duration';

  @override
  String get histSetsLabel => 'Sets';

  @override
  String get histVolume => 'Volume';

  @override
  String get histRecordsLabel => 'Records';

  @override
  String get histEditWorkout => 'Edit workout';

  @override
  String get histDeleteWorkout => 'Delete workout';

  @override
  String get histDeleteTitle => 'Delete this workout?';

  @override
  String histDeleteBody(int sets) {
    return 'All sets logged in it ($sets) are deleted too. This cannot be undone.';
  }

  @override
  String get histNotFound => 'This workout is no longer here.';

  @override
  String get histNoteThatDay => 'Note from that day';

  @override
  String get histWorkoutDeleted => 'Workout deleted';

  @override
  String get tabExercises => 'Exercises';

  @override
  String get effortRir => 'RIR';

  @override
  String get effortRpe => 'RPE';

  @override
  String rpeTarget(String rpe) {
    return 'RPE $rpe';
  }

  @override
  String get editRpeTooltip => 'Effort target (RPE)';

  @override
  String get editRpeNone => 'No RPE';

  @override
  String get editRpeNoneLong => 'No RPE target';

  @override
  String get editRpeFailure => 'RPE 10 · to failure';

  @override
  String tipDeloadBannerRpe(String rpe) {
    return 'Deload · RPE $rpe at most. Go lighter today.';
  }

  @override
  String get genRpe => 'RPE targets';

  @override
  String get smartTitle => 'Smart workout';

  @override
  String get smartTodayCard => 'What should I train today?';

  @override
  String get smartTodayCardBody => 'A session for your gym, goal and recovery';

  @override
  String get smartChoice => 'Today';

  @override
  String get smartChoiceAuto => 'Recommended';

  @override
  String get smartChoiceMuscles => 'Pick muscles';

  @override
  String get smartMusclesTitle => 'Muscles to train';

  @override
  String get smartMusclesDone => 'Done';

  @override
  String get smartMusclesNone => 'None picked';

  @override
  String smartMusclesMore(String names, int count) {
    return '$names +$count';
  }

  @override
  String smartWhyAuto(String day) {
    return 'Recommended $day: fresh muscles with the most left to do this week';
  }

  @override
  String smartWhySplit(String day) {
    return 'Your $day day';
  }

  @override
  String get smartWhyMuscles => 'The muscles you picked';

  @override
  String smartTargetShort(int percent, int sets, int target) {
    return '$percent% · $sets/$target sets';
  }

  @override
  String get smartTargetLegend =>
      '% recovered · work sets this week of the weekly target';

  @override
  String smartEstimate(int minutes, int available) {
    return 'about $minutes of $available min';
  }

  @override
  String get smartSupersets => 'Lifts are paired in supersets to fit the time';

  @override
  String smartLoad(String weight, String unit) {
    return '$weight $unit';
  }

  @override
  String get smartLoadProgression => 'next step';

  @override
  String get smartLoadMax => 'from your best set';

  @override
  String get smartLoadRelated => 'from a similar lift';

  @override
  String get smartLoadStarter => 'first time, start light';

  @override
  String smartFirstNote(String weight) {
    return 'First time: start around $weight and find a weight that leaves two reps in reserve.';
  }

  @override
  String get smartActions => 'Exercise options';

  @override
  String smartSupersetTag(String group) {
    return 'Superset $group';
  }

  @override
  String get smartActionSets => 'Change sets';

  @override
  String get smartActionUp => 'Move up';

  @override
  String get smartActionDown => 'Move down';

  @override
  String get smartActionLess => 'Recommend less';

  @override
  String get smartActionNever => 'Don\'t recommend again';

  @override
  String get smartSetsTitle => 'Working sets';

  @override
  String get smartAdd => 'Add exercise';

  @override
  String get smartSaveRoutine => 'Save as routine';

  @override
  String get smartSaved => 'Saved to your routines';

  @override
  String smartLessDone(String name) {
    return '$name will come up less often';
  }

  @override
  String smartNeverDone(String name) {
    return '$name won\'t be recommended again';
  }

  @override
  String get smartConditioning => 'Conditioning';

  @override
  String smartConditioningLine(int minutes) {
    return '$minutes min of cardio to finish';
  }

  @override
  String get smartCardioWarmUp => 'Warm-up cardio';

  @override
  String smartCardioWarmUpLine(int minutes) {
    return '$minutes min easy before lifting';
  }

  @override
  String get smartCardioZone2 => 'Zone 2 block';

  @override
  String smartCardioZone2Line(int minutes) {
    return '$minutes min easy in zone 2 to finish';
  }

  @override
  String get smartCardioAdd => 'Add cardio';

  @override
  String get smartCardioChoose => 'Cardio in this workout';

  @override
  String get smartCardioAuto => 'Suggested for your goal';

  @override
  String get smartCardioAutoHint =>
      'Picked from your goal and the time you have';

  @override
  String get smartCardioWarmUpHint =>
      'A few easy minutes before the first lift';

  @override
  String get smartCardioFinisherHint =>
      'Short and hard after lifting; easy on tired legs';

  @override
  String get smartCardioZone2Hint =>
      '15 to 20 easy minutes for endurance and fat loss';

  @override
  String get smartCardioNone => 'No cardio';

  @override
  String get smartAdaptedTitle => 'Today\'s program day, adapted to this gym';

  @override
  String smartAdaptedBody(String day, String program, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count exercises',
      one: '1 exercise',
    );
    return '$day of $program: the same muscles and sets, $_temp0 swapped for what this gym has.';
  }

  @override
  String smartAdaptedPaused(String day, String program) {
    return '$day of $program: your program is paused, so the day is trained as a workout of its own.';
  }

  @override
  String smartAdaptedSwap(String from, String to) {
    return '$from → $to';
  }

  @override
  String get smartAdaptedStart => 'Start adapted day';

  @override
  String get smartProfileHint =>
      'Set your goal and experience for better sessions';

  @override
  String smartGoal(String goal) {
    return 'Goal: $goal';
  }

  @override
  String smartWorkoutName(String title) {
    return 'Smart · $title';
  }

  @override
  String get profileTitle => 'Training profile';

  @override
  String get profileGoal => 'Goal';

  @override
  String get profileGoalLoseFat => 'Lose fat';

  @override
  String get profileGoalGeneralFitness => 'General fitness';

  @override
  String get profileGoalBuildMuscle => 'Build muscle';

  @override
  String get profileGoalGetStronger => 'Get stronger';

  @override
  String get profileLevel => 'Experience';

  @override
  String get profileLevelBeginner => 'Beginner';

  @override
  String get profileLevelIntermediate => 'Intermediate';

  @override
  String get profileLevelAdvanced => 'Advanced';

  @override
  String get profileDays => 'Days per week';

  @override
  String get profileMinutes => 'Usual session';

  @override
  String get profileSplit => 'Split';

  @override
  String get profileSplitAuto => 'Auto';

  @override
  String get profileSplitFullBody => 'Full body';

  @override
  String get profileSplitUpperLower => 'Upper / lower';

  @override
  String get profileSplitPushPullLegs => 'Push / pull / legs';

  @override
  String profileSplitAutoHint(String split, int days) {
    return 'Auto trains $split at $days days a week';
  }

  @override
  String get profileRir => 'Effort targets on working sets';

  @override
  String get profileRirHint =>
      'Working sets get a target RIR (or RPE). Warm-ups never do.';

  @override
  String get profileVariety => 'Exercise variety';

  @override
  String get profileVarietyLow => 'Low';

  @override
  String get profileVarietyMedium => 'Medium';

  @override
  String get profileVarietyHigh => 'High';

  @override
  String get profileVarietyHint =>
      'Low keeps your usual lifts; high changes them from session to session';

  @override
  String get profileExercises => 'Exercise preferences';

  @override
  String get profileExercisesEmpty =>
      'Mark exercises from the Smart workout: favourite, less often or never.';

  @override
  String get profilePrefFavorite => 'Favourite';

  @override
  String get profilePrefLess => 'Less often';

  @override
  String get profilePrefNever => 'Never';

  @override
  String get profilePrefClear => 'No preference';

  @override
  String get profileSettingsGroup => 'Training';

  @override
  String profileSettingsSubtitle(String goal, int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days days',
      one: '1 day',
    );
    return '$goal · $_temp0 a week';
  }

  @override
  String get settingsDistanceUnit => 'Distance unit';

  @override
  String get settingsDistanceKm => 'Kilometres (km)';

  @override
  String get settingsDistanceMi => 'Miles (mi)';

  @override
  String get settingsWeightStep => 'Suggested weight step';

  @override
  String get settingsWeightStepUsual => 'Automatic';

  @override
  String get settingsWeightStepHint =>
      'Suggested weights (warm-ups, progression, Smart workouts, the watch) are rounded to this step, so with 1 kg they never name 17.5 kg. Automatic uses your gym\'s weights, else your plates, else 2.5 kg (5 lb). Weights your gym lists still win. You can always type any weight, and your log never changes.';

  @override
  String get settingsDistanceHint =>
      'Distances are always stored in metres. Until you pick a unit, it follows your weight unit.';

  @override
  String get settingsTrackEffort => 'Track effort (RIR/RPE)';

  @override
  String get settingsTrackEffortOn =>
      'Working sets ask for reps in reserve where the plan sets a target.';

  @override
  String get settingsTrackEffortOff =>
      'No effort column, targets or questions, here or on the watch. Progress goes by reps and weight. Effort you logged before stays saved.';

  @override
  String get planEffortLabel => 'Effort tracking (RIR/RPE)';

  @override
  String get planEffortSetting => 'As in Settings';

  @override
  String get planEffortOn => 'On';

  @override
  String get planEffortOff => 'Off';

  @override
  String get planEffortSettingOnHelp =>
      'Follows Settings, where effort tracking is on.';

  @override
  String get planEffortSettingOffHelp =>
      'Follows Settings, where effort tracking is off.';

  @override
  String get planEffortOnHelp =>
      'Working sets show and ask for effort here, whatever Settings say.';

  @override
  String get planEffortOffHelp =>
      'No effort targets or questions here; progress goes by reps and weight. Targets already set stay saved.';

  @override
  String get settingsEffortScale => 'Effort scale';

  @override
  String get settingsEffortRir => 'RIR';

  @override
  String get settingsEffortRpe => 'RPE';

  @override
  String get settingsEffortHint =>
      'RIR counts the reps left in reserve, RPE rates the effort out of 10: RPE is 10 minus RIR, so RIR 2 is RPE 8. Switching only changes how effort is shown and typed, never your log.';

  @override
  String get columnTime => 'Time';

  @override
  String cardioPace(String pace, String unit) {
    return '$pace /$unit';
  }

  @override
  String cardioSpeed(String speed, String unit) {
    return '$speed $unit/h';
  }

  @override
  String get cardioTimeHint => 'mm:ss';

  @override
  String get stopwatchStart => 'Start stopwatch';

  @override
  String get stopwatchStop => 'Stop stopwatch';

  @override
  String get inputCardio => 'Cardio';

  @override
  String get inputDistance => 'Time + distance';

  @override
  String get exMeasureDistance => 'Time and distance';

  @override
  String get exMeasureDistanceHelp =>
      'Cardio such as a run, a ride or a row; pace and speed are worked out for you.';

  @override
  String get editCardioTimeHint => 'Time, e.g. 20:00';

  @override
  String editDistanceHint(String unit) {
    return 'Distance ($unit)';
  }

  @override
  String get exRecordDistance => 'Farthest';

  @override
  String get exRecordDuration => 'Longest time';

  @override
  String get exRecordPace => 'Best pace';

  @override
  String get exChartDistance => 'Distance';

  @override
  String get exChartDuration => 'Time';

  @override
  String get exChartPace => 'Pace';

  @override
  String get exChartNoCardio => 'No time or distance logged yet.';

  @override
  String get summaryDistance => 'Distance';

  @override
  String get summaryCardioTime => 'Cardio time';

  @override
  String get histDistance => 'Distance';

  @override
  String get webToolsTitle => 'MCP and API';

  @override
  String get webToolsSubtitle =>
      'Connect an assistant or make an API key, on the web';

  @override
  String get webToolsFailed =>
      'The web page did not open. Try again when you are online.';

  @override
  String get cardioTitle => 'Cardio';

  @override
  String get cardioTodayTitle => 'Today\'s cardio';

  @override
  String get cardioWeekTitle => 'This week';

  @override
  String get cardioProgressTitle => 'Cardio progress';

  @override
  String get cardioStartSession => 'Start session';

  @override
  String get cardioOptional => 'Optional';

  @override
  String get cardioSettingsTitle => 'Cardio settings';

  @override
  String get cardioSettingsOpen => 'Cardio settings';

  @override
  String cardioSessionTitle(String type, String modality) {
    return '$type · $modality';
  }

  @override
  String cardioMinutes(int minutes) {
    return '$minutes min';
  }

  @override
  String get cardioModRun => 'Run outside';

  @override
  String get cardioModTreadmill => 'Treadmill';

  @override
  String get cardioModRowing => 'Rowing machine';

  @override
  String get cardioModBike => 'Stationary bike';

  @override
  String get cardioModAirBike => 'Air bike';

  @override
  String get cardioModElliptical => 'Elliptical';

  @override
  String get cardioModStairs => 'Stair climber';

  @override
  String get cardioModSkiErg => 'Ski erg';

  @override
  String get cardioModJumpRope => 'Jump rope';

  @override
  String get cardioModWalk => 'Walk';

  @override
  String get cardioTypeEasy => 'Easy';

  @override
  String get cardioTypeLong => 'Long';

  @override
  String get cardioTypeTempo => 'Tempo';

  @override
  String get cardioTypeIntervals => 'Intervals';

  @override
  String get cardioTypeHills => 'Hills';

  @override
  String get cardioTypeHiit => 'HIIT';

  @override
  String get cardioTypeRecoveryWalk => 'Recovery walk';

  @override
  String get cardioTypeRunWalk => 'Run/walk';

  @override
  String get cardioSegWarmup => 'Warm-up';

  @override
  String get cardioSegSteady => 'Steady';

  @override
  String get cardioSegWork => 'Work';

  @override
  String get cardioSegRecovery => 'Rest';

  @override
  String get cardioSegCooldown => 'Cool-down';

  @override
  String get cardioSegRun => 'Run';

  @override
  String get cardioSegWalk => 'Walk';

  @override
  String cardioEffort(int effort) {
    return 'Effort $effort/10';
  }

  @override
  String cardioZone(int zone) {
    return 'Zone $zone';
  }

  @override
  String cardioIncline(String incline) {
    return '$incline % incline';
  }

  @override
  String cardioRepeats(int count, String what) {
    return '$count × $what';
  }

  @override
  String get cardioWhyHard => 'A hard session is due this week.';

  @override
  String get cardioWhyEasy => 'Easy aerobic work builds your base.';

  @override
  String get cardioWhyLegs =>
      'Your legs are still tired from lifting, so today is easy and spares them.';

  @override
  String get cardioWhyBeforeKey =>
      'An activity that matters is coming up, so today is easy and spares your legs.';

  @override
  String get cardioWhyPlanned => 'It\'s in your plan for today.';

  @override
  String get cardioWhyAfterHard => 'Yesterday was hard, so today is easy.';

  @override
  String get cardioWhyWeekDone =>
      'This week\'s cardio is done. This one is extra.';

  @override
  String get cardioWhyRunWalk => 'The next step of your run/walk plan.';

  @override
  String get cardioPacesOwn => 'Paces from your recent results';

  @override
  String get cardioPacesDefault => 'Beginner paces until you log a run';

  @override
  String get cardioByEffort =>
      'Go by effort: log a session with a distance to get paces';

  @override
  String cardioWeekSessions(int done, int total) {
    return '$done of $total sessions';
  }

  @override
  String cardioWeekMinutes(int done, int total) {
    return '$done of $total min';
  }

  @override
  String cardioWeekStreak(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count weeks in a row before this',
      one: '1 week in a row before this',
      zero: 'First week',
    );
    return '$_temp0';
  }

  @override
  String get cardioMixHard => 'Hard';

  @override
  String get cardioMixEasy => 'Easy';

  @override
  String get cardioTrainOn => 'Train on';

  @override
  String get cardioSuggested => 'Suggested';

  @override
  String get cardioGoal => 'Goal';

  @override
  String get cardioGoalLoseFat => 'Lose fat';

  @override
  String get cardioGoalFitness => 'General fitness';

  @override
  String get cardioGoalMuscle => 'Build muscle';

  @override
  String get cardioGoalStrength => 'Get stronger';

  @override
  String get cardioFocus => 'Running';

  @override
  String get cardioFocusKeepFit => 'Keep me fit';

  @override
  String get cardioFocusBeginner => 'Start running';

  @override
  String get cardioFocus5k => '5 km';

  @override
  String get cardioFocus10k => '10 km';

  @override
  String get cardioFavouriteAny => 'Any';

  @override
  String get cardioActivitiesIDo => 'Activities I do';

  @override
  String get cardioActivitiesIDoLine =>
      'Only these are suggested and planned. You can still start any other by hand.';

  @override
  String get cardioActivitiesAll => 'All';

  @override
  String cardioActivitiesAllBut(String name) {
    return 'All but $name';
  }

  @override
  String cardioActivitiesCount(int done, int all) {
    return '$done of $all';
  }

  @override
  String get cardioSettingsRowAll => 'All activities';

  @override
  String cardioSettingsRowCount(int done, int all) {
    return '$done of $all activities';
  }

  @override
  String get cardioSave => 'Save';

  @override
  String cardioSegmentOf(int index, int total) {
    return 'Segment $index of $total';
  }

  @override
  String cardioNextSegment(String what) {
    return 'Next: $what';
  }

  @override
  String get cardioLastSegment => 'Last segment';

  @override
  String get cardioTimerStart => 'Start';

  @override
  String get cardioTimerPause => 'Pause';

  @override
  String get cardioTimerResume => 'Resume';

  @override
  String get cardioTimerNext => 'Next';

  @override
  String get cardioTimerDone => 'All segments done';

  @override
  String cardioTimerLeft(String time) {
    return '$time left';
  }

  @override
  String cardioTimerGo(String distance) {
    return 'Go $distance';
  }

  @override
  String get cardioDetails => 'Details';

  @override
  String get cardioDetailsTitle => 'Cardio details';

  @override
  String get cardioDetailsFor => 'For';

  @override
  String get cardioWholeSession => 'Whole session';

  @override
  String cardioSegmentNumber(int index) {
    return 'Segment $index';
  }

  @override
  String get cardioInclineField => 'Incline %';

  @override
  String get cardioLevelField => 'Level';

  @override
  String get cardioCadenceField => 'Cadence';

  @override
  String get cardioStrokeRateField => 'Stroke rate';

  @override
  String get cardioHeartRateField => 'Avg heart rate';

  @override
  String get cardioCaloriesField => 'Calories';

  @override
  String get cardioDetailsSaved => 'Details saved';

  @override
  String get cardioStatsTime => 'Time per week';

  @override
  String get cardioStatsDistance => 'Distance per week';

  @override
  String get cardioStatsPace => 'Pace';

  @override
  String get cardioStatsBest => 'Best efforts';

  @override
  String get cardioStatsLongest => 'Longest';

  @override
  String get cardioStatsFarthest => 'Farthest';

  @override
  String get cardioStatsByModality => 'By kind';

  @override
  String cardioStatsSessions(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count sessions',
      one: '1 session',
    );
    return '$_temp0';
  }

  @override
  String get cardioNoHistory => 'No cardio yet';

  @override
  String get cardioNoHistoryBody =>
      'Do today\'s session and your progress shows here.';

  @override
  String cardioHistoryCardLine(int minutes) {
    return '$minutes min of cardio this week';
  }

  @override
  String get cardioHistoryCardNone => 'No cardio this week yet';

  @override
  String cardioDistanceLabel(String distance) {
    return '$distance';
  }

  @override
  String get cardioHalfMarathon => 'Half marathon';

  @override
  String get cardioStartFailed => 'Could not start the session';

  @override
  String get cardioModSwim => 'Swim';

  @override
  String get cardioModCycle => 'Ride outside';

  @override
  String get cardioModHike => 'Hike';

  @override
  String get cardioModOther => 'Other activity';

  @override
  String get cardioPacesDefaultSwim => 'Beginner paces until you log a swim';

  @override
  String get cardioElevationField => 'Elevation gain (m)';

  @override
  String get cardioPoolField => 'Pool length (m)';

  @override
  String get cardioLapsField => 'Lengths';

  @override
  String get cardioStrokeField => 'Stroke';

  @override
  String get cardioEffortField => 'Effort (1–10)';

  @override
  String get cardioStrokeFreestyle => 'Freestyle';

  @override
  String get cardioStrokeBreaststroke => 'Breaststroke';

  @override
  String get cardioStrokeBackstroke => 'Backstroke';

  @override
  String get cardioStrokeButterfly => 'Butterfly';

  @override
  String get cardioStrokeMixed => 'Mixed';

  @override
  String get cardioLogSession => 'Log a session';

  @override
  String get cardioLogTitle => 'Log a session';

  @override
  String get cardioLogActivity => 'Activity';

  @override
  String get cardioLogName => 'What did you do?';

  @override
  String get cardioLogNameHint => 'Football, tennis, yoga, climbing…';

  @override
  String get cardioLogTime => 'Time (minutes, or 1:05:00)';

  @override
  String cardioLogDistance(String unit) {
    return 'Distance ($unit)';
  }

  @override
  String get cardioLogToday => 'Today';

  @override
  String get cardioLogYesterday => 'Yesterday';

  @override
  String get cardioLogMissing => 'Enter how long it took.';

  @override
  String get cardioLogNameMissing => 'Name the activity.';

  @override
  String cardioLogSaved(String name) {
    return '$name logged';
  }

  @override
  String get cardioLogFailed => 'Could not log the session. Try again.';

  @override
  String get tipDeloadBannerPlain => 'Deload · go lighter today.';

  @override
  String tipIntroBanner(String rir) {
    return 'Intro week · RIR $rir or more. Stay well short of failure.';
  }

  @override
  String tipIntroBannerRpe(String rpe) {
    return 'Intro week · RPE $rpe at most. Stay well short of failure.';
  }

  @override
  String get tipIntroBannerPlain => 'Intro week · stay well short of failure.';

  @override
  String get tipIntro => 'intro week, no increase';

  @override
  String rirAtLeast(String rir) {
    return 'RIR $rir+';
  }

  @override
  String rpeAtMost(String rpe) {
    return 'RPE ≤$rpe';
  }

  @override
  String get weekKindTitle => 'Week type';

  @override
  String get weekKindNormal => 'Normal';

  @override
  String get weekKindIntro => 'Intro';

  @override
  String get weekKindDeload => 'Deload';

  @override
  String get weekKindNormalHelp =>
      'Train to the plan\'s effort targets. Progress is tracked.';

  @override
  String get weekKindIntroHelp =>
      'An easy first week. Stay well short of the effort target; nothing counts as missed and weights don\'t go up.';

  @override
  String get weekKindDeloadHelp =>
      'A lighter week to recover. Weights drop; nothing counts as missed or as a step back.';

  @override
  String get weekKindLooksLighter =>
      'This week\'s targets are lighter than the week before. Is it a deload?';

  @override
  String weekKindThisWeek(String unit) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'cycle',
      'other': 'week',
    });
    return 'This $_temp0';
  }

  @override
  String get historyIntroWeekNote =>
      'Done in an intro week: not counted as progress.';

  @override
  String get historyDeloadWeekNote =>
      'Done in a deload week: not counted as progress.';

  @override
  String weeklyProgressEasy(String kind) {
    return '$kind week';
  }

  @override
  String get editLoggedSet => 'Edit set';

  @override
  String get gpsTrack => 'Track with GPS';

  @override
  String get gpsTrackWhy =>
      'Measures distance and draws your route. Your location is read only while this session records, and the route stays on this phone.';

  @override
  String get gpsAskFailed => 'Location access is needed to track with GPS.';

  @override
  String get gpsDenied =>
      'Location access is off for Sore Today. Allow it in Settings, or log the distance by hand.';

  @override
  String get gpsReduced =>
      'Precise Location is off, so the route would be far out. Turn it on in Settings, or log the distance by hand.';

  @override
  String get gpsServicesOff =>
      'Location Services are off on this phone. Turn them on in Settings, or log the distance by hand.';

  @override
  String get gpsNoBackground =>
      'This phone won\'t record the route with the screen locked. Keep Sore Today open, or log the distance by hand.';

  @override
  String get gpsLost =>
      'GPS stopped: location access was turned off. Log the rest by hand.';

  @override
  String get gpsOpenSettings => 'Open Settings';

  @override
  String get gpsByHand => 'Log by hand';

  @override
  String get gpsAutoPause => 'Auto-pause when you stop';

  @override
  String get gpsAutoPaused => 'Auto-paused';

  @override
  String get gpsWaiting => 'Waiting for GPS…';

  @override
  String get gpsWeak => 'Weak GPS signal';

  @override
  String get gpsOk => 'GPS';

  @override
  String get gpsDistance => 'Distance';

  @override
  String get gpsMovingTime => 'Moving time';

  @override
  String get gpsPace => 'Pace';

  @override
  String get gpsAvgPace => 'Avg pace';

  @override
  String get gpsSpeed => 'Speed';

  @override
  String get gpsAvgSpeed => 'Avg speed';

  @override
  String get gpsClimb => 'Climb';

  @override
  String gpsMeters(int meters) {
    return '$meters m';
  }

  @override
  String gpsToGo(String distance) {
    return '$distance to go';
  }

  @override
  String get gpsNotificationTitle => 'Recording your route';

  @override
  String get gpsNotificationText => 'Sore Today is using GPS for your outing.';

  @override
  String get gpsRoute => 'Route';

  @override
  String get gpsSplits => 'Splits';

  @override
  String gpsSplitKm(int number) {
    return 'Km $number';
  }

  @override
  String gpsSplitMile(int number) {
    return 'Mile $number';
  }

  @override
  String get gpsRoutesTitle => 'GPS routes';

  @override
  String gpsRoutesHint(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count routes on this phone',
      one: '1 route on this phone',
      zero: 'No routes on this phone',
    );
    return '$_temp0. Only distance, time, climb and splits are synced.';
  }

  @override
  String get gpsDeleteRoutes => 'Delete all routes';

  @override
  String get gpsDeleteRoutesBody =>
      'The maps of your outings are deleted from this phone for good. Their distance, time, climb and splits stay in your history.';

  @override
  String get gpsRoutesInBackup => 'Include routes in backups';

  @override
  String get gpsRoutesInBackupHint =>
      'Off: a backup keeps distance, time, climb and splits, not where you went.';

  @override
  String get heartRateTitle => 'Heart rate';

  @override
  String get heartZonesTitle => 'Heart-rate zones';

  @override
  String get heartZonesAutomatic => 'Automatic';

  @override
  String get heartZonesManual => 'Your own';

  @override
  String get heartZonesUnknown => 'Not known yet';

  @override
  String get heartZonesUnknownHint =>
      'Connect Apple Health for your resting heart rate and add your year of birth or maximum heart rate.';

  @override
  String heartZonesZone2(String range) {
    return 'Zone 2: $range';
  }

  @override
  String heartZoneName(int zone) {
    return 'Zone $zone';
  }

  @override
  String get heartZonesFrom => 'Worked out from';

  @override
  String get heartZonesBirthYear => 'Year of birth';

  @override
  String get heartZonesMax => 'Maximum heart rate';

  @override
  String get heartZonesMaxHint => 'Empty: estimated from your age.';

  @override
  String get heartZonesOwn => 'Your own zones';

  @override
  String get heartZonesOwnHint =>
      'The lowest beats per minute of zones 2 to 5, e.g. 133,146,159,172. Empty: automatic.';

  @override
  String get heartZoneAlerts => 'Zone alerts on Apple Watch';

  @override
  String get heartZoneAlertsHint =>
      'A tap on the wrist after 20 seconds outside a segment\'s target zone.';

  @override
  String get devicesTitle => 'Devices';

  @override
  String get devicesSignalLive => 'Devices: live';

  @override
  String get devicesSignalTrouble => 'Devices: not responding';

  @override
  String get devicesSignalOff => 'Devices: not connected';

  @override
  String get devicesWatch => 'Apple Watch';

  @override
  String get devicesWatchUses => 'Your sets and the rest timer';

  @override
  String get devicesWatchUsesHeart =>
      'Your sets, the rest timer and heart rate';

  @override
  String get devicesStrapUses => 'Heart rate';

  @override
  String get devicesStrapUsesWatch => 'Heart rate, also on your watch';

  @override
  String get devicesLive => 'Live';

  @override
  String get devicesNotResponding => 'Not responding';

  @override
  String get devicesNotRespondingHint =>
      'The watch app is closed, or the watch is out of range or off your wrist. What you log there arrives once it\'s back.';

  @override
  String get devicesNotOpen => 'Not open';

  @override
  String get devicesNotOpenHint =>
      'Open the app on your watch to follow this workout there.';

  @override
  String get devicesConnecting => 'Connecting…';

  @override
  String get devicesNoHeartRate => 'No heart rate';

  @override
  String get devicesNoHeartRateHint =>
      'Connected, but no beats are coming in. Wet the pads and check the strap sits snugly.';

  @override
  String get devicesLost => 'Connection lost';

  @override
  String get devicesLostHint =>
      'It reconnects by itself. Keep the strap on and near your phone.';

  @override
  String devicesBpm(int bpm) {
    return '$bpm bpm';
  }

  @override
  String devicesBattery(int percent) {
    return 'Battery $percent%';
  }

  @override
  String get devicesOpenOnWatch => 'Open on watch';

  @override
  String get devicesOpenAsked => 'Asked the watch to open the workout.';

  @override
  String get devicesOpenFailed => 'Couldn\'t reach the watch.';

  @override
  String get devicesStrapSettings => 'Heart rate settings';

  @override
  String get watchLiveTitle => 'Live from Apple Watch';

  @override
  String get watchLiveWaiting => 'Waiting for Apple Watch…';

  @override
  String get watchLivePause => 'Pause';

  @override
  String get watchLiveResume => 'Resume';

  @override
  String get watchLiveNext => 'Next segment';

  @override
  String get watchLiveEnd => 'End';

  @override
  String watchLiveZone(int zone) {
    return 'ZONE $zone';
  }

  @override
  String watchLiveLeft(String amount) {
    return '$amount left';
  }

  @override
  String watchLiveOf(int segment, int segments) {
    return '$segment of $segments';
  }

  @override
  String get watchLivePaused => 'Paused';

  @override
  String get watchLiveEstimate => 'est.';

  @override
  String get cardioStatsZones => 'Time in heart-rate zones';

  @override
  String cardioStatsOnTarget(int percent) {
    return '$percent% of planned zone time on target';
  }

  @override
  String get heartRateSourceTitle => 'Heart-rate source';

  @override
  String get heartRateSourceAutomatic => 'Automatic';

  @override
  String get heartRateSourceWatch => 'Apple Watch';

  @override
  String get heartRateSourceStrap => 'Bluetooth strap';

  @override
  String get heartRateSourceNone => 'None';

  @override
  String heartRateUsingStrap(String strap) {
    return 'Using $strap; Apple Watch when the strap is off';
  }

  @override
  String get heartRateUsingWatch =>
      'Using Apple Watch; a strap paired here comes first';

  @override
  String get heartRateUsingWatchOnly =>
      'Only Apple Watch, even with a strap on';

  @override
  String heartRateUsingStrapOnly(String strap) {
    return 'Only $strap; no heart rate when it is off';
  }

  @override
  String get heartRateNoStrap => 'Pair a strap below';

  @override
  String get heartRateUsingNone => 'No heart rate during workouts';

  @override
  String get strapTitle => 'Bluetooth strap';

  @override
  String get strapForget => 'Forget';

  @override
  String get strapFind => 'Find a strap';

  @override
  String get strapFindHint =>
      'Polar, Garmin, Wahoo or any standard heart-rate strap';

  @override
  String get strapConnected => 'Connected';

  @override
  String get strapConnecting => 'Connecting…';

  @override
  String get strapDisconnected => 'Not connected';

  @override
  String get strapNotUsed => 'Not in use';

  @override
  String get strapScanFailed =>
      'Bluetooth is off or not allowed for Sore Today';

  @override
  String get strapSearching => 'Searching… put the strap on so it wakes up';

  @override
  String get strapTapToPair => 'Tap your strap to pair it';

  @override
  String strapSignal(int bars) {
    return 'Signal $bars/4';
  }

  @override
  String get watchConflictTitle => 'Workout from Apple Watch';

  @override
  String watchConflictBody(String name) {
    return 'Your watch started $name while this phone had another workout open. Keep both workouts, or put the watch\'s sets into the one open here?';
  }

  @override
  String get watchConflictKeepBoth => 'Keep both';

  @override
  String get watchConflictMerge => 'Merge';

  @override
  String get cardioChooseActivity => 'Choose activity';

  @override
  String get cardioChooseActivityLine =>
      'Any activity, with a goal or just going';

  @override
  String cardioGroupAtGym(String gym) {
    return 'At $gym';
  }

  @override
  String get cardioGroupMachines => 'Machines';

  @override
  String get cardioGroupNoEquipment => 'No equipment needed';

  @override
  String get cardioGroupElsewhere => 'Not at this gym';

  @override
  String get cardioGroupSkipped => 'Not in your activities';

  @override
  String get cardioGroupElsewhereLine =>
      'Offered anyway, for when you are somewhere else';

  @override
  String get cardioGoalTitle => 'Goal';

  @override
  String get cardioGoalNone => 'No goal';

  @override
  String get cardioGoalTime => 'Time';

  @override
  String get cardioGoalDistance => 'Distance';

  @override
  String get cardioGoalNoneLine => 'Runs until you end it.';

  @override
  String get cardioGoalCustom => 'Custom';

  @override
  String get cardioGoalMinutesField => 'Minutes';

  @override
  String cardioGoalDistanceField(String unit) {
    return 'Distance ($unit)';
  }

  @override
  String get cardioGoalInvalid => 'Enter a number above zero.';

  @override
  String get cardioGoalStart => 'Start';

  @override
  String get cardioGoalUnmeasuredLine =>
      'Nothing measures the distance here: end when your machine shows it.';

  @override
  String cardioFreeName(String activity, String goal) {
    return '$activity · $goal';
  }

  @override
  String cardioGoalOf(String goal) {
    return 'Goal $goal';
  }

  @override
  String get cardioGoalOpenLive => 'No goal: end when you like';

  @override
  String get cardioGoalReached => 'Goal reached. Keep going or finish.';

  @override
  String get cardioGoalElapsed => 'Elapsed';

  @override
  String get cardioTimerFinish => 'Finish';

  @override
  String get cardioGoalDone => 'Session done. Finish the workout to save it.';

  @override
  String get cardioSuggestedToday => 'Suggested for today';

  @override
  String get cardioActivitiesTitle => 'Start an activity';

  @override
  String get cardioActivitiesLine =>
      'Just go, set a goal or let the app guide you.';

  @override
  String get cardioMoreActivities => 'More activities';

  @override
  String get cardioFewerActivities => 'Fewer activities';

  @override
  String get cardioWayJustGo => 'Just go';

  @override
  String get cardioWayGoal => 'Set a goal';

  @override
  String get cardioWayGuided => 'Build';

  @override
  String get cardioJustGoLine =>
      'Starts now. The app only measures your time, distance and heart rate.';

  @override
  String get cardioJustGoLineNoDistance =>
      'Starts now. The app only measures your time and heart rate.';

  @override
  String get cardioGoalWayLine =>
      'Shows what is left. No pace or zone to keep.';

  @override
  String get cardioGuidedShorter => 'Shorter';

  @override
  String get cardioGuidedLonger => 'Longer';

  @override
  String get cardioIntentFatBurn => 'Fat burn';

  @override
  String get cardioIntentEndurance => 'Endurance';

  @override
  String get cardioIntentTempo => 'Tempo';

  @override
  String get cardioIntentIntervals => 'Intervals';

  @override
  String cardioRangeBpm(int low, int high) {
    return '$low–$high bpm';
  }

  @override
  String cardioRangeUpTo(int high) {
    return 'Up to $high bpm';
  }

  @override
  String cardioRangeFrom(int low) {
    return '$low bpm and up';
  }

  @override
  String get cardioTalkFull => 'You can speak in full sentences';

  @override
  String get cardioTalkShort => 'You can speak in short sentences';

  @override
  String get cardioTalkFew => 'Only a few words at a time';

  @override
  String get cardioTalkNone => 'Too hard to talk';

  @override
  String get cardioRangeWordsNote =>
      'Without a heart-rate source or your zones, each range is said by how it feels.';

  @override
  String cardioGuidedName(String intent, int minutes) {
    return '$intent · $minutes min';
  }

  @override
  String get builderStartFrom => 'Start from';

  @override
  String get builderTemplateCustom => 'Custom';

  @override
  String get builderBlocks => 'Blocks';

  @override
  String builderTotal(String time) {
    return 'Total $time';
  }

  @override
  String get builderAddBlock => 'Add block';

  @override
  String get builderIntervalSet => 'Interval set';

  @override
  String builderIntervalTitle(int rounds, String work, String rest) {
    return '$rounds × $work / $rest';
  }

  @override
  String get builderWork => 'Work';

  @override
  String get builderRest => 'Rest';

  @override
  String get builderRounds => 'Rounds';

  @override
  String get builderFewerRounds => 'Fewer rounds';

  @override
  String get builderMoreRounds => 'More rounds';

  @override
  String get builderRestAfterLast => 'Rest after last round';

  @override
  String get builderByTime => 'Time';

  @override
  String get builderByDistance => 'Distance';

  @override
  String get builderTarget => 'Target';

  @override
  String builderZone(int zone) {
    return 'Zone $zone';
  }

  @override
  String builderZones(int from, int to) {
    return 'Zones $from–$to';
  }

  @override
  String builderZoneChip(int zone) {
    return 'Z$zone';
  }

  @override
  String builderZonesChip(int from, int to) {
    return 'Z$from–$to';
  }

  @override
  String get builderDone => 'Done';

  @override
  String get builderRemoveBlock => 'Remove block';

  @override
  String builderBlockRemoved(String block) {
    return '$block removed';
  }

  @override
  String get builderReorder => 'Drag to reorder';

  @override
  String get builderEmpty => 'Add a block to build the session.';

  @override
  String get builderSaveRoutine => 'Save as routine';

  @override
  String builderRoutineSaved(String name) {
    return '$name saved to routines';
  }

  @override
  String get builderEditSession => 'Edit session';

  @override
  String get builderEditTitle => 'Cardio session';

  @override
  String get builderReadinessLow =>
      'Readiness is low today: Fat burn and a shorter session are picked. Any template still works.';

  @override
  String get cardioTargetLabel => 'Stay in';

  @override
  String get cardioTargetIn => 'In range';

  @override
  String get cardioTargetBelow => 'Below range: pick it up';

  @override
  String get cardioTargetAbove => 'Above range: ease off';

  @override
  String get cardioTargetNoHeart => 'No heart rate yet';

  @override
  String cardioSegmentLeft(String time) {
    return '$time left';
  }

  @override
  String get cardioStrokeNotSet => 'Not set';

  @override
  String get cardioStrokeTitle => 'Stroke';

  @override
  String get cardioStatsActivity => 'Activity';

  @override
  String summaryInRange(String intent, int inRange, int total) {
    return '$intent: $inRange of $total min in range';
  }

  @override
  String get pgGoalEyebrow => 'Your goal';

  @override
  String get pgGoalNone => 'Pick a goal';

  @override
  String get pgGoalNoneHint => 'Progress puts first what matters for it.';

  @override
  String get pgGoalHintBuildMuscle =>
      'Muscles that grow and those that stall come first.';

  @override
  String get pgGoalHintGetStronger =>
      'Your main lifts and how they move come first.';

  @override
  String get pgGoalHintLoseFat => 'Body weight and kept strength come first.';

  @override
  String get pgGoalHintGeneralFitness => 'Consistency and cardio come first.';

  @override
  String get pgGoalChange => 'Change';

  @override
  String get pgGoalPick => 'Pick';

  @override
  String get pvOverview => 'Overview';

  @override
  String get pvHistory => 'History';

  @override
  String get pvFirstTitle => 'Your progress shows here';

  @override
  String get pvFirstBody =>
      'After a few workouts you see which muscles grow, how your key lifts move and your weekly sets.';

  @override
  String get pvFirstAction => 'Start your first workout';

  @override
  String get pvNotEnough => 'Not enough data yet';

  @override
  String get pvNotEnoughMuscle =>
      'A muscle shows once its lifts were done in both of the last two 4-week stretches.';

  @override
  String get pvNotEnoughStrength =>
      'Your key lifts show once each was done a few times in both of the last two 4-week stretches.';

  @override
  String get pvNotEnoughWeight =>
      'Weigh in a few times over two weeks to see where your weight goes.';

  @override
  String get pvNotEnoughTraining =>
      'Train a few more weeks to compare with the weeks before.';

  @override
  String get pvNothingRecent => 'No workouts in 4 weeks';

  @override
  String get pvNothingRecentBody =>
      'Start one and your numbers pick up from here.';

  @override
  String get pvMuscleGrowing => 'You\'re growing';

  @override
  String pvMuscleGrowingBody(int up, int assessed) {
    return 'More weight or reps on $up of $assessed muscles.';
  }

  @override
  String get pvMuscleHolding => 'Holding steady';

  @override
  String pvMuscleHoldingBody(int up, int assessed) {
    return '$up of $assessed muscles went up; most held their numbers.';
  }

  @override
  String get pvMuscleSlipping => 'Some muscles slipped';

  @override
  String pvMuscleSlippingBody(int down, int assessed) {
    return '$down of $assessed muscles went down. Strength shows which and why.';
  }

  @override
  String get pvStrengthUp => 'You\'re getting stronger';

  @override
  String pvStrengthUpBody(String change) {
    return 'Your key lifts went up $change against the 4 weeks before.';
  }

  @override
  String get pvStrengthHolding => 'Strength is holding';

  @override
  String pvStrengthHoldingBody(String change) {
    return 'Your key lifts moved $change, within a normal day\'s swing.';
  }

  @override
  String get pvStrengthDown => 'Your lifts went down';

  @override
  String pvStrengthDownBody(String change) {
    return 'Your key lifts changed $change against the 4 weeks before.';
  }

  @override
  String get pvLosingKept => 'Losing weight, strength kept';

  @override
  String pvLosingKeptBody(String rate) {
    return '$rate a week, and your key lifts held.';
  }

  @override
  String get pvLosingSlipping => 'Losing weight, lifts slipping';

  @override
  String pvLosingSlippingBody(String rate) {
    return '$rate a week, but your key lifts went down.';
  }

  @override
  String get pvLosing => 'Losing weight';

  @override
  String pvLosingBody(String rate) {
    return '$rate a week. Your key lifts show here once there are a few.';
  }

  @override
  String get pvWeightHolding => 'Weight is holding';

  @override
  String get pvWeightGoingUp => 'Weight is going up';

  @override
  String pvWeightRateBody(String rate) {
    return '$rate a week over the last 4 weeks.';
  }

  @override
  String get pvTrainingMore => 'Training more often';

  @override
  String get pvTrainingSteady => 'Training steadily';

  @override
  String get pvTrainingLess => 'Training less often';

  @override
  String get pvTrainingBody =>
      'Training days of the last 4 weeks against the 4 before.';

  @override
  String pvFigWorkouts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'workouts',
      one: 'workout',
    );
    return '$_temp0';
  }

  @override
  String get pvFigHardSets => 'hard sets';

  @override
  String pvFigRecords(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'records',
      one: 'record',
    );
    return '$_temp0';
  }

  @override
  String get pvFigBodyWeight => 'body weight';

  @override
  String get pvFigPerWeek => 'a week';

  @override
  String get pvWeeklyTitle => 'Training days a week';

  @override
  String get pvWeeklySub => 'Last 8 weeks';

  @override
  String pvWeeklyStreak(int count) {
    return 'Last 8 weeks · $count-week streak';
  }

  @override
  String get pvStrength => 'Strength';

  @override
  String pvMusclesUp(int up, int assessed) {
    return '$up of $assessed muscles up';
  }

  @override
  String pvBestGain(String muscle, String change) {
    return 'Best gain: $muscle $change';
  }

  @override
  String pvMuscleWentDown(String muscle, String change) {
    return '$muscle went down: $change.';
  }

  @override
  String get pvStrengthWindow => 'Last 4 weeks against the 4 before';

  @override
  String get pvBody => 'Body';

  @override
  String get pvNoWeighIns => 'No weigh-ins yet';

  @override
  String get pvNoWeighInsSub => 'Log your weight to see its trend';

  @override
  String get pvLogWeight => 'Log weight';

  @override
  String pvRateAWeek(String rate) {
    return '$rate a week';
  }

  @override
  String get pvRateUnknown => 'A few more weigh-ins show the trend';

  @override
  String get pvCardio => 'Cardio';

  @override
  String pvCardioMinutes(int minutes) {
    return '$minutes min this week';
  }

  @override
  String get pvCardioNone => 'No cardio this week';

  @override
  String get pvCardioSub => 'Minutes a week, last 8 weeks';

  @override
  String get pvMore => 'More';

  @override
  String get pvRecovery => 'Recovery';

  @override
  String get pvRecoverySub => 'How rested each muscle is';

  @override
  String get pvRecords => 'Records';

  @override
  String pvRecordsSub(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count in the last 4 weeks',
      one: '1 in the last 4 weeks',
      zero: 'None in the last 4 weeks',
    );
    return '$_temp0';
  }

  @override
  String get pvRecordsEmpty =>
      'No records yet. They show here when a set beats your best.';

  @override
  String get recSearchHint => 'Search exercises';

  @override
  String get recLifts => 'Lifts';

  @override
  String get recCardio => 'Cardio';

  @override
  String recNoMatch(String query) {
    return 'No records match “$query”.';
  }

  @override
  String get pvExercises => 'Exercises';

  @override
  String get pvExercisesSub => 'Every lift and its history';

  @override
  String get pvRange4w => '4 weeks';

  @override
  String get pvRange3m => '3 months';

  @override
  String get pvRange1y => '1 year';

  @override
  String pvRangeWindow(String range) {
    return '$range against the $range before';
  }

  @override
  String pvLiftsSubRange(String window) {
    return 'Estimated one-rep max, best of $window';
  }

  @override
  String get pgWindow => 'Last 4 weeks against the 4 before';

  @override
  String get pgLastFourWeeks => 'Last 4 weeks';

  @override
  String get pgMuscleTitle => 'Muscle progress';

  @override
  String get pgMuscleEmpty =>
      'Train the same exercises for a few weeks to see which muscles progress and which stall.';

  @override
  String get pgMuscleGroupAttention => 'Needs attention';

  @override
  String get pgMuscleGroupProgressing => 'Progressing';

  @override
  String get pgMuscleGroupHolding => 'Holding';

  @override
  String get pgMuscleGroupNoData => 'Not enough data yet';

  @override
  String get pgStatusProgressing => 'Progressing';

  @override
  String get pgStatusHolding => 'Holding';

  @override
  String get pgStatusStagnating => 'Stagnating';

  @override
  String get pgStatusDeclining => 'Declining';

  @override
  String get pgStatusNoData => 'Not enough data';

  @override
  String pgReasonLift(String exercise, String before, String after) {
    return '$exercise: $before → $after';
  }

  @override
  String pgReasonStagnating(String sets) {
    return 'Same numbers on $sets sets a week';
  }

  @override
  String pgReasonLessWork(String before, String after) {
    return 'Strength held on fewer sets ($before → $after a week)';
  }

  @override
  String pgReasonMixed(String up, String down) {
    return '$up up, $down down';
  }

  @override
  String get pgReasonNotRecently => 'Not trained in the last 4 weeks';

  @override
  String get pgReasonTooFew =>
      'Too few sessions of the same exercise to compare';

  @override
  String get pgReasonNoLoads => 'No weights logged to compare';

  @override
  String pgSetRir(String set, String rir) {
    return '$set @ $rir RIR';
  }

  @override
  String pgChange(String sign, String percent) {
    return '$sign$percent%';
  }

  @override
  String get pgMuscleSheetLifts =>
      'Best set of each exercise, earlier → recent';

  @override
  String pgMuscleSheetSets(String before, String after) {
    return 'Sets a week: $before → $after';
  }

  @override
  String get pgMuscleSheetNote =>
      'Compared by estimated one-rep max, reps in reserve counted where logged on every set. Warm-ups, deload and intro weeks, and exercises done in only one of the two periods are left out.';

  @override
  String get pgVolumeTitle => 'Weekly sets per muscle';

  @override
  String get pgVolumeSub =>
      'Last 4 weeks · shaded: the 10–20 sets many lifters aim for';

  @override
  String get pgVolumeEmpty => 'No sets in the last 4 weeks yet.';

  @override
  String get pgLiftsTitle => 'Key lifts';

  @override
  String get pgLiftsSub =>
      'Estimated one-rep max, best of the last 4 weeks against the 4 before';

  @override
  String get pgLiftsEmpty =>
      'Do the same lifts for a few weeks to see how they move.';

  @override
  String get pgKeptTitle => 'Strength';

  @override
  String pgKeptYes(String change) {
    return 'Your key lifts held ($change)';
  }

  @override
  String pgKeptNo(String change) {
    return 'Your key lifts dropped ($change)';
  }

  @override
  String get pgKeptEmpty =>
      'Log the same lifts for a few weeks to see whether your strength holds.';

  @override
  String get pgWeightTitle => 'Body weight trend';

  @override
  String pgWeightRate(String amount) {
    return '$amount a week';
  }

  @override
  String pgWeightBasis(int count, int days) {
    return '$count weigh-ins over $days days';
  }

  @override
  String pgWeightGoalWeeks(String goal, String left, int weeks) {
    return 'Goal $goal · $left to go · about $weeks weeks at this pace';
  }

  @override
  String pgWeightGoalAway(String goal, String left) {
    return 'Goal $goal · $left to go · moving away from it';
  }

  @override
  String get pgWeightGoalNone => 'Set a goal weight to see how far you are.';

  @override
  String get pgWeightEmpty =>
      'Weigh in at least 3 times over 10 days to see your rate.';

  @override
  String get pgFatTitle => 'Body fat';

  @override
  String pgFatValue(String percent) {
    return '$percent%';
  }

  @override
  String pgFatChange(String change, String day) {
    return '$change points since $day';
  }

  @override
  String get pgFatOne => 'One measurement so far';

  @override
  String get pgLastThreeMonths => 'Last 3 months';

  @override
  String pgWeightNoneRecent(String weight, String day) {
    return 'No weigh-in in the last 4 weeks. Latest: $weight, $day.';
  }

  @override
  String get pgFatOneRecent => 'One reading in the last 3 months';

  @override
  String pgFatNoneRecent(String day) {
    return 'Latest $day; none in the last 3 months';
  }

  @override
  String get pgFatEmpty =>
      'Add a body fat measurement, or let Apple Health bring it, to follow it here.';

  @override
  String get cardioLiveHeartRate => 'Heart Rate';

  @override
  String get cardioLiveBpm => 'BPM';

  @override
  String get cardioLiveTimeInZone => 'Time In Zone';

  @override
  String get cardioLiveAverage => 'Average Heart Rate';

  @override
  String get cardioLiveElapsed => 'Elapsed';

  @override
  String get cardioLiveFinish => 'Finish';

  @override
  String get cardioLiveOpen => 'Live view';

  @override
  String get cardioLiveMore => 'Distance, pace and segments';

  @override
  String get cardioLiveNoHeart => 'Waiting for heart rate';

  @override
  String cardioLiveSource(String source) {
    return 'Heart rate from $source';
  }

  @override
  String get cardioLiveZonesAssumed =>
      'Zones from an estimated maximum heart rate. Set your own in Settings.';

  @override
  String get cardioLiveDistance => 'Distance';

  @override
  String get cardioLivePace => 'Pace';

  @override
  String get cardioLiveSegment => 'Segment';

  @override
  String get cardioLiveTarget => 'Target';

  @override
  String get cardioLiveNotStarted => 'Start the session to see it live.';

  @override
  String cardioLiveZoneRange(int low, int high) {
    return '$low–$high bpm';
  }

  @override
  String get wpTitle => 'Your week';

  @override
  String get wpOpen => 'See your week';

  @override
  String get wpWelcomeTitle => 'One plan for your whole week';

  @override
  String get wpWelcomeBody =>
      'Lifting, cardio and rest days placed so hard sessions don\'t collide and every muscle gets time to recover.';

  @override
  String get wpWelcomeStrength =>
      'Lifting from your program, your routines or Smart workouts';

  @override
  String get wpWelcomeCardio =>
      'Cardio that fits your goal, mostly easy zone 2';

  @override
  String get wpWelcomeRest => 'Rest days where your body needs them';

  @override
  String get wpWelcomeStart => 'Plan my week';

  @override
  String get wpSetupTitle => 'Set up your week';

  @override
  String get wpSetupGoal => 'What do you train for?';

  @override
  String get wpSetupDays => 'Lifting days a week';

  @override
  String get wpSetupRest => 'Keep at least one rest day';

  @override
  String get wpSetupRestHint =>
      'Turn it off only if you want to train every day.';

  @override
  String get wpSetupDone => 'Show my week';

  @override
  String get wpProposalNote =>
      'Here is a plan for the rest of this week. Look it over, then use it. You can change any day later.';

  @override
  String get wpAccept => 'Use this plan';

  @override
  String get wpRegenerate => 'Plan the rest again';

  @override
  String get wpRegenerated => 'Rest of the week planned again';

  @override
  String get wpSettings => 'Planner settings';

  @override
  String get wpRestDay => 'Rest day';

  @override
  String wpSmartTitle(String focus) {
    return 'Smart workout · $focus';
  }

  @override
  String get wpSmartAny => 'Smart workout';

  @override
  String wpCardioTitle(String type, String modality) {
    return '$type · $modality';
  }

  @override
  String wpMinutes(int minutes) {
    return '$minutes min';
  }

  @override
  String wpZone(int zone) {
    return 'zone $zone';
  }

  @override
  String get wpStatusDone => 'Done';

  @override
  String get wpStatusMissed => 'Missed';

  @override
  String get wpTotalsTitle => 'This week';

  @override
  String get wpTotalsSessions => 'Sessions';

  @override
  String get wpTotalsSets => 'Strength sets';

  @override
  String get wpTotalsCardio => 'Cardio';

  @override
  String get wpTotalsZones => 'Time in zones';

  @override
  String wpSetsDone(int sets) {
    return '$sets done';
  }

  @override
  String wpMinutesOf(int done, int planned) {
    return '$done of $planned min';
  }

  @override
  String wpZone2Planned(int minutes) {
    return '$minutes min of zone 2 planned';
  }

  @override
  String wpZonesDone(int z1, int z2, int z3, int z4, int z5) {
    return 'Z1 $z1 · Z2 $z2 · Z3 $z3 · Z4 $z4 · Z5 $z5 min';
  }

  @override
  String get wpStart => 'Start';

  @override
  String get wpMove => 'Move to another day';

  @override
  String get wpSwap => 'Swap with another day';

  @override
  String get wpRemove => 'Remove from the plan';

  @override
  String get wpAddStrength => 'Add lifting';

  @override
  String get wpAddCardio => 'Add easy cardio';

  @override
  String get wpMoveTitle => 'Move to';

  @override
  String get wpSwapTitle => 'Swap with';

  @override
  String get wpRemoved => 'Removed from the plan';

  @override
  String get wpNothing => 'Nothing planned';

  @override
  String wpDidThis(String what) {
    return 'You trained: $what';
  }

  @override
  String get wpDidLifting => 'lifting';

  @override
  String wpDidCardio(int minutes) {
    return '$minutes min cardio';
  }

  @override
  String get wpTodayTitle => 'Today\'s plan';

  @override
  String get wpTodayRest => 'Rest day today. Recovery is part of training.';

  @override
  String get wpInviteTitle => 'Plan your whole week';

  @override
  String get wpInviteBody =>
      'Strength, cardio and rest in one view, made for your goal.';

  @override
  String get wpEasyWeek => 'Easy week of your program';

  @override
  String get wpReasonProgramSchedule => 'Your program trains on this day.';

  @override
  String get wpReasonProgramNext =>
      'Next day of your program, spaced from the last one.';

  @override
  String get wpReasonRoutinePlan =>
      'Your week plan has this routine on this day.';

  @override
  String get wpReasonSplitRotation =>
      'Next day of your split, away from the same muscles.';

  @override
  String get wpReasonEasyWeek => 'An easy week of your program: keep it light.';

  @override
  String get wpReasonZone2Base =>
      'Easy zone 2 builds the base your goal needs.';

  @override
  String get wpReasonZone2Support =>
      'Short and easy: helps recovery without taking from your lifting.';

  @override
  String get wpReasonHardSession =>
      'Your hard session, kept away from leg days.';

  @override
  String get wpReasonLongSession =>
      'The week\'s long easy session, on a day without lifting.';

  @override
  String get wpReasonRestAfterHard => 'Rest after a hard day.';

  @override
  String get wpReasonRestBeforeHard => 'Rest so you are fresh for tomorrow.';

  @override
  String get wpReasonRestDay => 'Rest: recovery is part of training.';

  @override
  String get wpReasonAdded => 'You added this.';

  @override
  String get tsTodayEyebrow => 'Today';

  @override
  String get tsDoneTitle => 'Done for today';

  @override
  String get tsInProgressTitle => 'Workout in progress';

  @override
  String get tsPartlyTitle => 'Part of today is done';

  @override
  String get tsPlannedTitle => 'Planned for today';

  @override
  String get tsRestTitle => 'Rest day today';

  @override
  String get tsRestBody => 'Recovery is part of training.';

  @override
  String get tsNothingTitle => 'Nothing planned today';

  @override
  String get tsNothingBody => 'Train if you feel like it, or take it easy.';

  @override
  String get tsStillPlanned => 'Still planned today';

  @override
  String tsMinutes(String title, int minutes) {
    return '$title · $minutes min';
  }

  @override
  String get tsSummary => 'Summary';

  @override
  String get tsContinue => 'Continue';

  @override
  String get tsStart => 'Start';

  @override
  String tsMissedYesterday(String what) {
    return 'Missed yesterday: $what';
  }

  @override
  String get tsUpNext => 'Up next';

  @override
  String tsUpNextWhen(String when) {
    return 'Up next · $when';
  }

  @override
  String tsTomorrow(String weekday) {
    return 'Tomorrow · $weekday';
  }

  @override
  String tsInDays(String weekday, int days) {
    return '$weekday · in $days days';
  }

  @override
  String get tsInSequence => 'Next in your program';

  @override
  String tsRestFirst(String when) {
    return '$when: rest day';
  }

  @override
  String get tsNotToday => 'Not for today. You can start it early if you want.';

  @override
  String get tsStartEarly => 'Start early';

  @override
  String get tsKindStrength => 'Strength';

  @override
  String get tsKindCardio => 'Cardio';

  @override
  String get tsKindRest => 'Rest';

  @override
  String tsSpot(String unit, int week, int day, String name) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'Cycle',
      'other': 'Week',
    });
    return '$_temp0 $week · Day $day · $name';
  }

  @override
  String tsSpotNoWeek(int day, String name) {
    return 'Day $day · $name';
  }

  @override
  String tsSpotNoName(String unit, int week, int day) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'Cycle',
      'other': 'Week',
    });
    return '$_temp0 $week · Day $day';
  }

  @override
  String tsSpotDayOnly(int day) {
    return 'Day $day';
  }

  @override
  String get tsWorkout => 'Workout';

  @override
  String get wpReasonYourPlan =>
      'Your plan. The rest of the week is planned around it.';

  @override
  String get wpStatusSkipped => 'Skipped';

  @override
  String get paAdd => 'Plan an activity';

  @override
  String get paEditTitle => 'Edit your plan';

  @override
  String get paWhat => 'What';

  @override
  String get paWhen => 'When';

  @override
  String get paToday => 'Today';

  @override
  String get paTomorrow => 'Tomorrow';

  @override
  String get paMore => 'More activities';

  @override
  String get paMoreTitle => 'More activities';

  @override
  String get paMoreCardio => 'Cardio';

  @override
  String get paMoreOther => 'Other';

  @override
  String get paWhenTitle => 'Pick a day';

  @override
  String get paChange => 'Change';

  @override
  String paDayRelative(String relative, String day) {
    return '$relative · $day';
  }

  @override
  String get paDistance => 'Distance (km)';

  @override
  String get paDuration => 'Duration (min)';

  @override
  String paByItsBlocks(int minutes) {
    return '$minutes min, by its blocks';
  }

  @override
  String get paRemoveBlocks => 'Remove the blocks';

  @override
  String get paHowHard => 'How hard';

  @override
  String get paEasy => 'Easy';

  @override
  String get paModerate => 'Moderate';

  @override
  String get paHard => 'Hard';

  @override
  String get paName => 'Name (optional)';

  @override
  String get paSave => 'Save';

  @override
  String get paRemove => 'Remove';

  @override
  String get paTypeRun => 'Run';

  @override
  String get paTypeRide => 'Ride';

  @override
  String get paTypeSwim => 'Swim';

  @override
  String get paTypeHike => 'Hike';

  @override
  String get paTypeSport => 'Sport';

  @override
  String get paTypeStrength => 'Strength session';

  @override
  String get paTypeHardDay => 'Other hard day';

  @override
  String get paTypeRest => 'Rest day';

  @override
  String paKm(String what, String km) {
    return '$what · $km km';
  }

  @override
  String paMin(String what, int minutes) {
    return '$what · $minutes min';
  }

  @override
  String get paDone => 'Done';

  @override
  String get paSkip => 'Skip';

  @override
  String get paEdit => 'Edit';

  @override
  String get paNotYet => 'Not yet';

  @override
  String paLine(String effort, int minutes) {
    return '$effort · $minutes min';
  }

  @override
  String wpForecast(String legs, String upper) {
    return 'Legs $legs · Upper body $upper';
  }

  @override
  String get wpBandFresh => 'fresh';

  @override
  String get wpBandRecovering => 'recovering';

  @override
  String get wpBandTired => 'tired';

  @override
  String get ppTitle => 'A suggestion for your program';

  @override
  String ppSwap(
    String day,
    String title,
    String otherDay,
    String otherTitle,
    String what,
  ) {
    return 'Swap $day $title with $otherDay $otherTitle: keeps 48 hours before your $what free.';
  }

  @override
  String ppMove(String day, String title, String otherDay, String what) {
    return 'Move $day $title to $otherDay: keeps 48 hours before your $what free.';
  }

  @override
  String ppMilderLegs(String day, String title, String what, String when) {
    return 'Lighter $day $title: one set fewer on each leg lift, each stopped a rep further from failure. Your $what is $when.';
  }

  @override
  String ppMilderUpper(String day, String title, String what, String when) {
    return 'Lighter $day $title: one set fewer on each back and shoulder lift, each stopped a rep further from failure. Your $what is $when.';
  }

  @override
  String ppTaper(
    String day,
    String title,
    int percent,
    String what,
    String when,
  ) {
    return 'Lighter $day $title before your race: $percent% fewer sets, same weights. Your $what is $when.';
  }

  @override
  String get ppWhenToday => 'today';

  @override
  String get ppWhenTomorrow => 'tomorrow';

  @override
  String ppWhenOn(String weekday) {
    return 'on $weekday';
  }

  @override
  String ppWhenIn(int days) {
    return 'in $days days';
  }

  @override
  String get ppAccept => 'Accept';

  @override
  String get ppDecline => 'No thanks';

  @override
  String get ppAccepted =>
      'Suggestion applied. Your program keeps its own schedule.';

  @override
  String get noticeUndo => 'Undo';

  @override
  String get noticeDismiss => 'Dismiss';

  @override
  String smTaper(String what, String when) {
    return 'Fewer sets before your race: $what $when';
  }

  @override
  String get paMatters => 'Does it matter?';

  @override
  String get paImportanceRoutine => 'Routine';

  @override
  String get paImportanceKey => 'Key';

  @override
  String get paImportanceRace => 'Race';

  @override
  String get paImportanceRoutineHint =>
      'Part of your week: the plan only nudges around it.';

  @override
  String get paImportanceKeyHint =>
      'The 48 hours before it stay free of heavy work for what it loads.';

  @override
  String get paImportanceRaceHint =>
      'As a key one, and your lifting gets lighter in the two weeks before it.';

  @override
  String paRepeat(String weekday) {
    return 'Every $weekday';
  }

  @override
  String paChangeSeries(String weekday) {
    return 'Change it every $weekday';
  }

  @override
  String get paRemoveOnce => 'Remove just this one';

  @override
  String get paRemoveSeries => 'Remove this and all following';

  @override
  String get paHowOften => 'How often';

  @override
  String get paOnce => 'Just this day';

  @override
  String get paThisOne => 'Just this one';

  @override
  String get paLifting => 'Workout';

  @override
  String get paLiftingFree => 'Free workout';

  @override
  String get paLiftingSmart => 'Smart workout';

  @override
  String get paLiftingTitle => 'Which workout';

  @override
  String get paLiftingRoutines => 'Your routines';

  @override
  String get wpPlanDay => 'Plan this day';

  @override
  String wpPlanOn(String day) {
    return 'Plan $day';
  }

  @override
  String wpDayOver(String weekday) {
    return 'This day is over. Plan the next $weekday, once or every week.';
  }

  @override
  String get wpWeekThis => 'This week';

  @override
  String get wpWeekNext => 'Next week';

  @override
  String get wpWeekLast => 'Last week';

  @override
  String wpWeekRange(String from, String to) {
    return '$from – $to';
  }

  @override
  String get wpWeekPrevious => 'Previous week';

  @override
  String get wpWeekFollowing => 'Following week';

  @override
  String get wpBackToThisWeek => 'Back to this week';

  @override
  String get paWeekly => 'Weekly';

  @override
  String paImportanceLine(String importance, String rest) {
    return '$importance · $rest';
  }

  @override
  String get smAheadTitle => 'Coming up';

  @override
  String get smAheadNone => 'Nothing planned for the next three days.';

  @override
  String get smAheadUsed => 'Today\'s workout takes these into account.';

  @override
  String smReadinessHold(int score) {
    return 'Readiness $score: same weights as last time';
  }

  @override
  String smReadinessLighter(int score) {
    return 'Readiness $score: fewer sets, no added weight';
  }

  @override
  String smReadinessLighterCardio(int score) {
    return 'Readiness $score: fewer sets, no added weight, easy cardio';
  }

  @override
  String get smReadinessHoldPlain => 'Same weights as last time';

  @override
  String get smReadinessLighterPlain => 'Fewer sets, no added weight';

  @override
  String get smReadinessLighterCardioPlain =>
      'Fewer sets, no added weight, easy cardio';

  @override
  String get smReadinessHoldWhy => 'Weights kept, your answer for today';

  @override
  String get smReadinessLighterWhy => 'Lighter today, your answer for today';

  @override
  String smWas(String value) {
    return '(was $value)';
  }

  @override
  String smNamesAnd(String first, String last) {
    return '$first and $last';
  }

  @override
  String smHeldNote(String names) {
    return 'Weights: the progression asked for more on $names; last time\'s weights stay today.';
  }

  @override
  String smLighterLegs(String what, String when) {
    return 'Lighter on legs: $what $when';
  }

  @override
  String smLighterUpper(String what, String when) {
    return 'Lighter on the upper body: $what $when';
  }

  @override
  String smEasyCardio(String what, String when) {
    return 'Cardio stays easy: $what $when';
  }

  @override
  String smHarder(String when) {
    return 'A little more today: rest day $when';
  }

  @override
  String get smWhenTomorrow => 'tomorrow';

  @override
  String smWhenOn(String weekday) {
    return 'on $weekday';
  }

  @override
  String get smPlanAsUsual => 'Plan as usual';

  @override
  String get smFollowPlans => 'Take my plans into account';

  @override
  String get dtToday => 'Today';

  @override
  String dtNextLifting(String what, String when) {
    return 'Next: $what · $when';
  }

  @override
  String get dtTrainAgain => 'Train again today';

  @override
  String get dtAgainTitle => 'Second session today';

  @override
  String get dtAgainBody =>
      'Muscles you trained earlier today give way to the others, unless you pick them.';

  @override
  String dtBackToNext(String when) {
    return 'Plan it for $when instead';
  }

  @override
  String dtSessionLine(String name, int minutes) {
    return '$name · $minutes min';
  }

  @override
  String get dtInProgressBody => 'Finish it before you start another one.';

  @override
  String dtDoneLine(String what) {
    return '$what today';
  }

  @override
  String dtDoneLineFrom(String what, String store) {
    return '$what today, from $store';
  }

  @override
  String dtNextCardio(String when) {
    return 'Next cardio · $when';
  }

  @override
  String get dtEasyOnly =>
      'Easy options only: today\'s session was hard or long.';

  @override
  String get smWhenToday => 'today';

  @override
  String smNoCardioBlock(String what, String when) {
    return 'No cardio block: $what $when';
  }

  @override
  String get cardioWhyEasyAfterToday =>
      'Easy, after a hard or long session earlier today.';

  @override
  String get cardioWhyEasyForReadiness =>
      'Easy, because Readiness is low today.';

  @override
  String get daTodayInline => 'today';

  @override
  String daTomorrowInline(String weekday) {
    return 'tomorrow · $weekday';
  }

  @override
  String get daWhyNoLifting => 'For today: you haven\'t lifted yet today.';

  @override
  String get daWhyNoCardio => 'For today: no cardio yet today.';

  @override
  String get daWhyPlanned => 'For today: it\'s on today\'s plan.';

  @override
  String get daWhyWeekNeeds =>
      'For today: this week\'s cardio won\'t fit into the days left otherwise.';

  @override
  String daWhyLifted(String when, String what) {
    return 'For $when: you already trained $what today.';
  }

  @override
  String daWhyLiftedNoCardio(String when, String what) {
    return 'For $when: you trained $what today and no cardio is planned for today.';
  }

  @override
  String daWhyCardioDone(String when, String what) {
    return 'For $when: today\'s $what already covers today\'s cardio.';
  }

  @override
  String daWhyCardioDoneFrom(String when, String what, String store) {
    return 'For $when: today\'s $what from $store already covers today\'s cardio.';
  }

  @override
  String daWhyCardioCounts(String when, String what) {
    return 'For $when: today\'s $what already counts as today\'s training.';
  }

  @override
  String daWhyCardioCountsFrom(String when, String what, String store) {
    return 'For $when: today\'s $what from $store already counts as today\'s training.';
  }

  @override
  String get daWhyInProgress =>
      'A workout is in progress. Finish it before you start another one.';

  @override
  String daBasis(String parts) {
    return 'Based on $parts.';
  }

  @override
  String daJoin2(String a, String b) {
    return '$a and $b';
  }

  @override
  String daJoin3(String a, String b, String c) {
    return '$a, $b and $c';
  }

  @override
  String get daPartToday => 'what you trained today';

  @override
  String daPartTodayHealth(String store) {
    return 'what you trained today ($store included)';
  }

  @override
  String get daPartRecovery => 'your recovery';

  @override
  String get daPartWeekPlan => 'your week plan';

  @override
  String get daPartCardioGoal => 'your weekly cardio goal';

  @override
  String get daChangeWeekPlan => 'Week plan';

  @override
  String get daChangeProfile => 'Training profile';

  @override
  String get daChangeCardio => 'Cardio settings';

  @override
  String get daAddCardio => 'Add cardio today';

  @override
  String daSeeWorkout(String when) {
    return 'See the workout for $when';
  }

  @override
  String daSeeSession(String when) {
    return 'See the session for $when';
  }

  @override
  String get daHideNext => 'Hide it';

  @override
  String get daCaptionToday => 'For today';

  @override
  String get daCaptionDone => 'Done today';

  @override
  String get daCaptionInProgress => 'In progress';

  @override
  String get anTitle => 'Plan check';

  @override
  String get anOpen => 'See the full check';

  @override
  String anCountOnTarget(int count) {
    return '$count on target';
  }

  @override
  String anCountWorthALook(int count) {
    return '$count worth a look';
  }

  @override
  String anCountHoldingBack(int count) {
    return '$count holding you back';
  }

  @override
  String get anAllOnTarget => 'Every check is on target.';

  @override
  String anCheckedFor(String goal, String level) {
    return 'Checked for $goal · $level';
  }

  @override
  String get anChangeProfile => 'Change goal';

  @override
  String get anEmpty => 'Add exercises to see how this plan measures up.';

  @override
  String get anSessionNote =>
      'This is one session. Weekly checks need a whole week: put the routine in your week plan or a program to see them.';

  @override
  String get anStatusOnTarget => 'On target';

  @override
  String get anStatusWorthALook => 'Worth a look';

  @override
  String get anStatusHoldingBack => 'Holding you back';

  @override
  String get anGuideline => 'Guideline';

  @override
  String get anGuidelineNote =>
      'A guideline, not a grade: research sets no firm standard for this.';

  @override
  String anInWeeks(String weeks) {
    return 'In weeks $weeks';
  }

  @override
  String anInWeek(String week) {
    return 'In week $week';
  }

  @override
  String get anInEveryWeek => 'In every week';

  @override
  String anSets(num count, String value) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$value sets',
      one: '$value set',
    );
    return '$_temp0';
  }

  @override
  String anDays(num count, String value) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$value days',
      one: '$value day',
    );
    return '$_temp0';
  }

  @override
  String anMinutes(String minutes) {
    return '$minutes min';
  }

  @override
  String anNotClassified(String names) {
    return 'Not sorted by movement yet: $names. They count toward muscles, not toward patterns or balance.';
  }

  @override
  String get anCheckKeyLift => 'Main lifts';

  @override
  String get anCheckMuscleVolume => 'Weekly sets';

  @override
  String get anCheckMuscleFrequency => 'Training days per muscle';

  @override
  String get anCheckMovementPatterns => 'Movement patterns';

  @override
  String get anCheckPushPull => 'Push and pull';

  @override
  String get anCheckQuadHinge => 'Legs: knees and hips';

  @override
  String get anCheckRepRange => 'Rep ranges';

  @override
  String get anCheckBackToBack => 'Days in a row';

  @override
  String get anCheckSessionMuscle => 'Sets per muscle per session';

  @override
  String get anCheckSessionWorkload => 'Session size';

  @override
  String get anCheckSessionTime => 'Session time';

  @override
  String get anCheckProgression => 'Progression';

  @override
  String get anCheckDeload => 'Lighter weeks';

  @override
  String get anCheckEffort => 'Effort targets';

  @override
  String get anSectionFindings => 'What to look at';

  @override
  String get anSectionOnTarget => 'On target';

  @override
  String get anSectionWeeks => 'Weeks';

  @override
  String get anWeeksHint => 'Sets a week in each week. Tap a week to check it.';

  @override
  String anWeekShort(String week) {
    return 'W$week';
  }

  @override
  String get anWeekLighter => 'Lighter';

  @override
  String anShowingWeek(String week) {
    return 'Week $week';
  }

  @override
  String get anSectionVolume => 'Weekly sets per muscle';

  @override
  String get anVolumeHint =>
      'Shaded: the range for your goal. Tap a muscle to see what feeds it.';

  @override
  String get anSectionGrid => 'Muscles by day';

  @override
  String get anGridHint =>
      'Sets of each muscle on each day. Outlined: hard on two days in a row.';

  @override
  String get anSectionFigure => 'Sets on the body';

  @override
  String get anSectionBalance => 'Balance';

  @override
  String get anBalancePush => 'Push';

  @override
  String get anBalancePull => 'Pull';

  @override
  String get anBalanceKnee => 'Knees';

  @override
  String get anBalanceHip => 'Hips';

  @override
  String anBalanceRange(String min, String max, String first, String second) {
    return 'Guideline: $second at $min–$max times $first';
  }

  @override
  String get anSectionPatterns => 'Movement patterns';

  @override
  String get anPatternMissing => 'None';

  @override
  String get anSectionReps => 'Rep ranges';

  @override
  String get anRepsHeavy => 'Heavy 1–5';

  @override
  String get anRepsModerate => 'Moderate 6–12';

  @override
  String get anRepsLight => 'Light 13+';

  @override
  String get anSectionTime => 'Session time';

  @override
  String anTimeBudget(String minutes) {
    return 'Your sessions: $minutes min';
  }

  @override
  String get anTimeNoBudget =>
      'Save your training profile to check sessions against your time.';

  @override
  String anDrillTarget(String min, String max) {
    return 'Range for your goal: $min–$max sets a week';
  }

  @override
  String anDrillEmpty(String muscle) {
    return 'Nothing in this plan trains $muscle.';
  }

  @override
  String get anDrillHelper => 'Helper muscles count part of a set.';

  @override
  String anDrillPerWeek(String sets) {
    return '$sets a week';
  }

  @override
  String get anPatternSquat => 'Squat';

  @override
  String get anPatternHinge => 'Hip hinge';

  @override
  String get anPatternHorizontalPush => 'Horizontal push';

  @override
  String get anPatternVerticalPush => 'Overhead push';

  @override
  String get anPatternHorizontalPull => 'Row';

  @override
  String get anPatternVerticalPull => 'Vertical pull';

  @override
  String get anLiftSquat => 'Squat';

  @override
  String get anLiftBench => 'Bench press';

  @override
  String get anLiftDeadlift => 'Deadlift';

  @override
  String get anLiftOverhead => 'Overhead press';

  @override
  String anVolumeTitle(String muscle, String sets) {
    return '$muscle: $sets a week';
  }

  @override
  String anVolumeLow(String min, String max) {
    return 'Below the $min–$max sets a week that suit your goal. Growth keeps rising with weekly sets up to about there.';
  }

  @override
  String get anVolumeMissing => 'Nothing in the plan trains it directly.';

  @override
  String anVolumeHigh(String min, String max) {
    return 'Above the $min–$max sets a week that suit your goal. More rarely adds growth and costs recovery.';
  }

  @override
  String anFrequencyTitle(String muscle, String days) {
    return '$muscle: $days a week';
  }

  @override
  String anFrequencyBody(String days) {
    return 'Spread over at least $days a week, the same sets count for more.';
  }

  @override
  String anSessionMuscleTitle(String muscle, String sets, String day) {
    return '$muscle: $sets on $day';
  }

  @override
  String anSessionMuscleBody(String sets) {
    return 'Past about $sets for one muscle in a session, more sets add little.';
  }

  @override
  String anBackToBackTitle(String muscle, String day, String nextDay) {
    return '$muscle on $day and $nextDay';
  }

  @override
  String anBackToBackSameTitle(String muscle, String day) {
    return '$muscle on $day, two days in a row';
  }

  @override
  String anBackToBackBody(String sets, String nextSets) {
    return '$sets and $nextSets on days in a row leave it little time to recover.';
  }

  @override
  String anPatternTitle(String pattern) {
    return 'No $pattern';
  }

  @override
  String get anPatternBody =>
      'A plan that covers the basic movements trains the body evenly.';

  @override
  String anPushPullTitle(String push, String pull) {
    return 'Push $push · pull $pull a week';
  }

  @override
  String get anPushPullBody =>
      'A common guideline is about as much pulling as pushing.';

  @override
  String anQuadHingeTitle(String quad, String hinge) {
    return 'Knees $quad · hips $hinge a week';
  }

  @override
  String get anQuadHingeBody =>
      'A common guideline keeps hip work (hinges, leg curls) close to knee work (squats, lunges, leg extensions).';

  @override
  String anRepsHeavyTitle(String share) {
    return '$share% of sets are 1–5 reps';
  }

  @override
  String get anRepsHeavyBody =>
      'For your goal most sets do best at 6 reps or more. Very heavy sets cost more recovery for the same growth.';

  @override
  String get anRepsNoHeavyTitle => 'No heavy sets on the big lifts';

  @override
  String anRepsFewHeavyTitle(String share) {
    return '$share% heavy sets on the big lifts';
  }

  @override
  String get anRepsStrengthBody =>
      'Strength grows most from practising heavy sets of 1–5 reps on the lifts you want to get stronger at.';

  @override
  String anKeyLiftMissingTitle(String lift) {
    return 'No $lift';
  }

  @override
  String get anKeyLiftMissingBody =>
      'To get stronger at a lift, the plan needs to practise it.';

  @override
  String anKeyLiftTitle(String lift, String sets, String days) {
    return '$lift: $sets on $days a week';
  }

  @override
  String anKeyLiftBody(String sets, String days) {
    return 'Strength rises with about $sets a week of the lift, spread over $days or more.';
  }

  @override
  String anWorkloadTitle(String day, String sets) {
    return '$day: $sets';
  }

  @override
  String anWorkloadBody(String sets) {
    return 'Past about $sets in a session, focus and effort fade in the last ones.';
  }

  @override
  String anTimeTitle(String day, String minutes) {
    return '$day: about $minutes';
  }

  @override
  String anTimeBody(String minutes) {
    return 'Longer than the $minutes you have for a session.';
  }

  @override
  String get anProgressionTitle => 'Every week is the same';

  @override
  String get anProgressionBody =>
      'Nothing changes from week to week and no progression rule is set, so the plan never says when to add weight or reps.';

  @override
  String anDeloadMissingTitle(String weeks) {
    return '$weeks weeks without a lighter week';
  }

  @override
  String get anDeloadMissingBody =>
      'A lighter week now and then lets fatigue clear, so the hard weeks keep paying off.';

  @override
  String anDeloadHeavyTitle(String week) {
    return 'Week $week is barely lighter';
  }

  @override
  String anDeloadHeavyBody(String share) {
    return 'It keeps $share% of a normal week\'s sets at the same effort.';
  }

  @override
  String get anEffortTitle => 'No effort targets';

  @override
  String get anEffortBody =>
      'No set says how hard to go, so the weeks can\'t say when to push and when to ease off.';

  @override
  String get anOnTargetBody => 'Nothing to change here.';

  @override
  String anFixAddSets(String sets, String muscle) {
    return 'Add about $sets for $muscle a week.';
  }

  @override
  String anFixRemoveSets(String sets, String muscle) {
    return 'Take out about $sets for $muscle a week.';
  }

  @override
  String anFixSpread(String muscle, String days) {
    return 'Train $muscle on $days a week: move some of its sets to another day.';
  }

  @override
  String anFixMoveSets(String sets, String muscle, String day) {
    return 'Move about $sets for $muscle from $day to another day.';
  }

  @override
  String anFixSpaceDays(String day, String nextDay, String muscle) {
    return 'Put a rest day between $day and $nextDay, or move the $muscle work off one of them.';
  }

  @override
  String anFixSpaceSameDay(String day, String muscle) {
    return 'Put a rest day between one $day and the next, or move the $muscle work off one of them.';
  }

  @override
  String get anFixPatternSquat => 'Add a squat, leg press or lunge.';

  @override
  String get anFixPatternHinge =>
      'Add a Romanian deadlift, hip thrust or back extension.';

  @override
  String get anFixPatternHorizontalPush =>
      'Add a bench press, push-up or chest press.';

  @override
  String get anFixPatternVerticalPush => 'Add an overhead press.';

  @override
  String get anFixPatternHorizontalPull => 'Add a row.';

  @override
  String get anFixPatternVerticalPull => 'Add a pull-up or pulldown.';

  @override
  String anFixMorePull(String sets) {
    return 'Add about $sets of rows or pulldowns a week.';
  }

  @override
  String anFixMorePush(String sets) {
    return 'Add about $sets of presses or push-ups a week.';
  }

  @override
  String anFixMoreKnee(String sets) {
    return 'Add about $sets of squats, lunges or leg extensions a week.';
  }

  @override
  String anFixMoreHip(String sets) {
    return 'Add about $sets of hinges or leg curls a week.';
  }

  @override
  String get anFixModerateReps => 'Move some sets to 6–12 reps.';

  @override
  String get anFixHeavyReps =>
      'Make some sets of the big lifts heavy: 1–5 reps.';

  @override
  String get anFixLightReps => 'Add some lighter sets of 13–20 reps.';

  @override
  String anFixTrimSets(String sets, String day) {
    return 'Trim about $sets from $day, or split it over two days.';
  }

  @override
  String anFixTrimMinutes(String minutes, String day) {
    return 'Trim about $minutes from $day: fewer sets or shorter rests.';
  }

  @override
  String get anFixLiftSquat => 'Add a squat or a close variation.';

  @override
  String get anFixLiftBench => 'Add a bench press or a close variation.';

  @override
  String get anFixLiftDeadlift => 'Add a deadlift or a close variation.';

  @override
  String get anFixLiftOverhead => 'Add an overhead press or a close variation.';

  @override
  String anFixLiftSets(String sets, String exercise) {
    return 'Build $exercise up to about $sets a week.';
  }

  @override
  String anFixLiftDays(String exercise, String days) {
    return 'Train $exercise on $days a week.';
  }

  @override
  String get anFixProgression =>
      'Set a progression rule, or make later weeks a little harder.';

  @override
  String anFixDeload(String weeks) {
    return 'Plan a lighter week about every $weeks weeks.';
  }

  @override
  String anFixLightenDeload(String week) {
    return 'In week $week, cut sets by about a third or stop further from failure.';
  }

  @override
  String get anFixEffort => 'Set reps in reserve on the main work sets.';

  @override
  String get anSectionSessionVolume => 'Sets per muscle';

  @override
  String get anSessionVolumeHint =>
      'Sets of each muscle in this session. Shaded: up to where more sets in one session add little.';

  @override
  String get anWeeksLegend => 'Pale bars are lighter weeks.';

  @override
  String anDrillTitle(String muscle, String sets) {
    return '$muscle: $sets a week';
  }

  @override
  String get choiceStepperHint => 'Swipe up or down to change';

  @override
  String get choiceFilter => 'Filter';

  @override
  String choiceFilterLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Filter, $count on',
      one: 'Filter, 1 on',
      zero: 'Filter',
    );
    return '$_temp0';
  }

  @override
  String get choiceShowing => 'Showing';

  @override
  String get choiceReset => 'Reset';

  @override
  String get choicePrevious => 'Previous';

  @override
  String get choiceNext => 'Next';

  @override
  String get choiceRangeLightest => 'Lightest';

  @override
  String get choiceRangeHeaviest => 'Heaviest';

  @override
  String get choiceRangeStep => 'Steps of';

  @override
  String get choiceRangeAlsoHas => 'Also has';

  @override
  String get choiceRangeAdd => 'Add a weight';

  @override
  String choiceRangeRemove(String weight) {
    return 'Remove $weight';
  }

  @override
  String get gymWeightsRange => 'Range';

  @override
  String get gymWeightsPickEach => 'Pick each';

  @override
  String gymDumbbellPairs(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pairs',
      one: '1 pair',
    );
    return '$_temp0';
  }

  @override
  String gymKettlebellCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count kettlebells',
      one: '1 kettlebell',
    );
    return '$_temp0';
  }

  @override
  String get gymKettlebellHowMany => 'How many of each';

  @override
  String gymWeightTimes(int count) {
    return '×$count';
  }

  @override
  String gymWeightCountOf(String weight) {
    return 'How many of $weight';
  }

  @override
  String get puAvailable => 'Update available';

  @override
  String puVersions(String from, String to) {
    return 'Version $from → $to';
  }

  @override
  String puVersionTo(String to) {
    return 'Version $to';
  }

  @override
  String puTitle(String program) {
    return 'Update $program';
  }

  @override
  String get puStays =>
      'Logged workouts, your notes and videos you set stay. Exercises you swapped stay and get the new sets.';

  @override
  String get puStaysEdited =>
      'Your own changes to this plan stay. So do logged workouts, your notes and videos you set. Exercises you swapped stay and get the new sets.';

  @override
  String get puLosesEdits =>
      'Your copy and the new version cannot be combined. Updating replaces your own changes to the plan. Logged workouts, your notes, videos you set and swaps of exercises that are still in the plan stay.';

  @override
  String get puOwn => 'Not in the new version';

  @override
  String get puOwnHint => 'Ticked exercises stay in your plan.';

  @override
  String get puChanges => 'What changes';

  @override
  String get puChangesHint => 'Untick an exercise to leave it as it is.';

  @override
  String get puNoChanges => 'No exercise, set or note reads differently.';

  @override
  String get puUpdate => 'Update program';

  @override
  String get puReplace => 'Replace my version';

  @override
  String get puReplaceTitle => 'Replace your version?';

  @override
  String puReplaceBody(String program) {
    return 'Your own changes to $program are lost. This cannot be undone.';
  }

  @override
  String get puKeep => 'Keep my version';

  @override
  String puUpdated(String program) {
    return '$program updated';
  }

  @override
  String get puNotUpdated =>
      'The plan changed in the meantime. Nothing was updated.';

  @override
  String get puEveryWeek => 'Every week';

  @override
  String puWeeks(int count, String weeks) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Weeks $weeks',
      one: 'Week $weeks',
    );
    return '$_temp0';
  }

  @override
  String puFromTo(String what, String from, String to) {
    return '$what $from → $to';
  }

  @override
  String get puWeekCount => 'Weeks';

  @override
  String get puPercent => '% of 1RM';

  @override
  String get puReps => 'Reps';

  @override
  String get puWarmups => 'Warm-ups';

  @override
  String get puRest => 'Rest';

  @override
  String get puAdded => 'Added';

  @override
  String get puRemoved => 'Removed';

  @override
  String puReplacedBy(String exercise) {
    return 'Replaced by $exercise';
  }

  @override
  String get puRestChanged => 'Rest changes';

  @override
  String get puWarmupsChanged => 'Warm-up sets change';

  @override
  String get puTechniqueChanged => 'Last-set technique changes';

  @override
  String get puSubstitutesChanged => 'Substitutions change';

  @override
  String get puOtherChanged => 'Order, superset or logging changes';

  @override
  String puNotes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'The notes on $count exercises are reworded.',
      one: 'The note on 1 exercise is reworded.',
    );
    return '$_temp0';
  }

  @override
  String puVideos(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'The videos of $count exercises change.',
      one: 'The video of 1 exercise changes.',
    );
    return '$_temp0';
  }

  @override
  String puRenamed(String from, String to) {
    return '$from is now called $to.';
  }

  @override
  String bpWeekPager(String unit, int week, int total) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'Cycle',
      'other': 'Week',
    });
    return '$_temp0 $week of $total';
  }

  @override
  String get chartRange1M => '1M';

  @override
  String get chartRange3M => '3M';

  @override
  String get chartRange6M => '6M';

  @override
  String get chartRange1Y => '1Y';

  @override
  String get chartRangeAll => 'All';

  @override
  String get bodyChartRangeTooFew =>
      'Fewer than two weigh-ins in this range. Pick a longer one.';

  @override
  String get libFilterShow => 'Show';

  @override
  String libFilterOnlyGym(String gym) {
    return 'Only what $gym has';
  }

  @override
  String libFilterGymHides(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Hides $count exercises',
      one: 'Hides 1 exercise',
      zero: 'Hides nothing here',
    );
    return '$_temp0';
  }

  @override
  String thProgramSpot(String unit, String program, int week, int day) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'Cycle',
      'other': 'Week',
    });
    return '$program · $_temp0 $week · Day $day';
  }

  @override
  String thProgramDay(String program, int day) {
    return '$program · Day $day';
  }

  @override
  String thWeekDay(String unit, int week, int day) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'Cycle',
      'other': 'Week',
    });
    return '$_temp0 $week · Day $day';
  }

  @override
  String get thPlannedEyebrow => 'Planned today';

  @override
  String thAboutMinutes(int minutes) {
    return 'about $minutes min';
  }

  @override
  String thMoreExercises(int count) {
    return 'and $count more';
  }

  @override
  String thAlsoToday(String what) {
    return 'Also today: $what';
  }

  @override
  String get thDoSomethingElse => 'Do something else';

  @override
  String get thTrainAnyway => 'Train anyway';

  @override
  String get thStart => 'Start';

  @override
  String thInsteadOf(String name) {
    return 'Instead of $name';
  }

  @override
  String get thInsteadOfRest => 'Train on your rest day';

  @override
  String thStaysPlanned(String name) {
    return '$name stays planned unless you skip it.';
  }

  @override
  String get thOptSmart => 'Smart workout';

  @override
  String get thOptSmartBody => 'Made for today from what is fresh';

  @override
  String get thOptRoutine => 'A routine';

  @override
  String get thOptRoutineNone => 'Create one, or start from a template';

  @override
  String get thOptOtherDay => 'Another day of this week';

  @override
  String get thOptCardio => 'Cardio';

  @override
  String get thOptCardioBody => 'Run, ride, row and more';

  @override
  String get thOptEmpty => 'Empty workout';

  @override
  String get thOptEmptyBody => 'Add exercises as you go';

  @override
  String get thOptSkip => 'Skip this day';

  @override
  String thAndMore(String names, int count) {
    return '$names and $count more';
  }

  @override
  String get thInProgress => 'In progress';

  @override
  String thExercisesOf(int done, int total) {
    return '$done of $total exercises';
  }

  @override
  String thSetsOf(int done, int total) {
    return '$done of $total sets';
  }

  @override
  String get thNext => 'Next';

  @override
  String thElapsed(int minutes) {
    return '$minutes min';
  }

  @override
  String get thEndWorkout => 'End workout';

  @override
  String get thEndTitle => 'End this workout?';

  @override
  String get thEndBody =>
      'What you logged is kept. You can still edit it from the summary.';

  @override
  String get thEndConfirm => 'End workout';

  @override
  String get dsDoneToday => 'Done today';

  @override
  String dsTotal(String facts) {
    return 'Total: $facts';
  }

  @override
  String dsSessions(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count sessions',
      one: '1 session',
    );
    return '$_temp0';
  }

  @override
  String dsRecords(int count, String names) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count records',
      one: '1 record',
    );
    return '$_temp0: $names';
  }

  @override
  String thUpNext(String when) {
    return 'Up next · $when';
  }

  @override
  String get thRestEyebrow => 'Rest day';

  @override
  String get thRestTitle => 'Recover and come back stronger';

  @override
  String get thRestBody =>
      'Recovery is part of training. Sleep and a walk help more than an extra session.';

  @override
  String get thPartLegs => 'Legs';

  @override
  String get thPartPush => 'Chest, shoulders, triceps';

  @override
  String get thPartPull => 'Back and biceps';

  @override
  String get thReadyFresh => 'fresh';

  @override
  String get thReadyAlmost => 'almost fresh';

  @override
  String get thReadyToday => 'ready later today';

  @override
  String get thReadyTomorrow => 'ready tomorrow';

  @override
  String thReadyOn(String weekday) {
    return 'ready $weekday';
  }

  @override
  String get thNothingEyebrow => 'Nothing planned today';

  @override
  String get thNothingTitle => 'Train if you feel like it';

  @override
  String get thStartSmart => 'Start Smart workout';

  @override
  String thSmartAbout(String title, int minutes) {
    return '$title · about $minutes min';
  }

  @override
  String get thRoutinesTitle => 'Or one of your routines';

  @override
  String thAllRoutines(int count) {
    return 'All $count';
  }

  @override
  String get thStartEmpty => 'Start an empty workout';

  @override
  String get thWelcome => 'Welcome';

  @override
  String get thFirstTitle => 'Let\'s get your first workout in';

  @override
  String get thFirstBody =>
      'Pick a ready-made program and Today will show what to train each day.';

  @override
  String get thPickProgram => 'Pick a program';

  @override
  String thCycleWorkouts(int done, int planned) {
    String _temp0 = intl.Intl.pluralLogic(
      planned,
      locale: localeName,
      other: '$done of $planned workouts this cycle',
      one: '$done of 1 workout this cycle',
    );
    return '$_temp0';
  }

  @override
  String thLiftingDays(int done, int planned) {
    return '$done of $planned lifting days';
  }

  @override
  String thLiftingDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count lifting days',
      one: '1 lifting day',
    );
    return '$_temp0';
  }

  @override
  String thCardioOf(int done, int target) {
    return '$done of $target min cardio';
  }

  @override
  String thCardioMinutes(int minutes) {
    return '$minutes min cardio';
  }

  @override
  String get thLegsRecovering => 'Legs recovering';

  @override
  String get thLegsFresh => 'Legs fresh';

  @override
  String get thUpperRecovering => 'Upper body recovering';

  @override
  String get thUpperFresh => 'Upper body fresh';

  @override
  String thStripDay(String day, String state) {
    return '$day: $state';
  }

  @override
  String get thStripTrained => 'trained';

  @override
  String get thStripLifting => 'lifting planned';

  @override
  String get thStripCardio => 'cardio planned';

  @override
  String get thStripFree => 'nothing planned';

  @override
  String get cardioYourWeek => 'Your week';

  @override
  String get cardioWeeklyTarget => 'Weekly target';

  @override
  String get cardioTargetNone => 'None';

  @override
  String get cardioNoCardioPlanned => 'No cardio planned for you';

  @override
  String get cardioAfterLifting => 'After lifting';

  @override
  String get cardioAfterLiftingHint =>
      'A short easy block to end a lifting day';

  @override
  String get cardioStandalone => 'Standalone sessions';

  @override
  String get cardioStandaloneHint => 'On days without lifting';

  @override
  String get cardioShapeLength => 'Length';

  @override
  String get cardioShapeActivity => 'Activity';

  @override
  String cardioSettingsRowSubtitle(int minutes, String shapes) {
    return '$minutes min a week · $shapes';
  }

  @override
  String get cardioShapesBoth => 'after lifting + standalone';

  @override
  String get cardioShapesAfter => 'after lifting';

  @override
  String get cardioShapesStandalone => 'standalone';

  @override
  String get cardioSettingsRowNone => 'No cardio planned';

  @override
  String get wpReasonAfterLifting =>
      'An easy cool-down after lifting: you are already warm, so no warm-up.';

  @override
  String get cardioWhyAfterLifting =>
      'A short easy block after today\'s lifting: no warm-up, straight into zone 2.';

  @override
  String wpPlusCardio(int minutes) {
    return '+ $minutes min cardio';
  }

  @override
  String get daWhyAfterLifting =>
      'Your easy block after lifting is still to do.';

  @override
  String get gymWeightBands => 'Resistance bands';

  @override
  String get gymBandsUnlisted => 'Not listed · any colour';

  @override
  String gymBandsSummary(int count, String from, String to) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count bands',
      one: '1 band',
    );
    return '$_temp0 · $from to $to';
  }

  @override
  String get gymBandsHint =>
      'Lightest first. Drag to reorder: this order is the ladder from easiest to hardest.';

  @override
  String get gymBandsEmpty =>
      'No bands listed. Sets pick from plain colours until you list yours.';

  @override
  String get gymBandsStartPower => 'Power bands';

  @override
  String get gymBandsStartMini => 'Mini bands';

  @override
  String get gymBandsStartFrom => 'Start from a common set';

  @override
  String get gymBandAdd => 'Add a band';

  @override
  String get gymBandsSort => 'Sort by resistance';

  @override
  String get gymBandsClear => 'Clear the list';

  @override
  String gymBandEdit(String band) {
    return 'Edit $band';
  }

  @override
  String get gymBandColour => 'Colour';

  @override
  String get gymBandName => 'Name';

  @override
  String get gymBandNameHint => 'Optional, e.g. Light or 41 mm';

  @override
  String gymBandResistance(String unit) {
    return 'Resistance ($unit)';
  }

  @override
  String get gymBandResistanceHint =>
      'Optional. Bands are sold as a range; one value is fine.';

  @override
  String get gymBandFrom => 'From';

  @override
  String get gymBandTo => 'To';

  @override
  String get gymBandCount => 'How many';

  @override
  String get gymBandRemove => 'Remove band';

  @override
  String gymBandRange(String from, String to) {
    return '$from–$to';
  }

  @override
  String get choiceGymBands => 'This gym\'s bands';

  @override
  String get choiceGymBandsAssist => 'Gym\'s bands, assisting';

  @override
  String get choiceGymBandsResist => 'Gym\'s bands as the load';

  @override
  String get choiceGymBandsHelp =>
      'Each set picks one of the bands of the gym you train at, lightest to heaviest. A gym without listed bands offers plain colours.';

  @override
  String get bandRoleTitle => 'The band';

  @override
  String get bandRoleAssists => 'Assists';

  @override
  String get bandRoleResists => 'Is the load';

  @override
  String get bandRoleAssistsHelp =>
      'A lighter band is harder; no band is hardest.';

  @override
  String get bandRoleResistsHelp =>
      'A heavier band is harder. One band per set.';

  @override
  String get bandTarget => 'Target band';

  @override
  String get bandTargetNone => 'None';

  @override
  String bandTargetSummary(String band) {
    return '$band band';
  }

  @override
  String get choiceUseOwnList => 'Use an own list instead';

  @override
  String bandEstimatedLoad(String weight) {
    return '≈ $weight estimated';
  }

  @override
  String get cardioPhaseHaptics => 'Vibrate on phase change';

  @override
  String get cardioPhaseHapticsHint =>
      'A strong pattern on the phone and Apple Watch when a cardio session moves to its next phase.';

  @override
  String get cardioPhaseCues => 'Show and sound phase changes';

  @override
  String get cardioPhaseCuesHint =>
      'A 3-second countdown and a full-screen banner, with the rest timer\'s sound.';

  @override
  String cardioPhaseOf(int phase, int phases) {
    return 'Phase $phase of $phases';
  }

  @override
  String cardioRoundOf(int round, int rounds) {
    return 'Round $round of $rounds';
  }

  @override
  String get cardioPhaseLeft => 'left';

  @override
  String cardioPhaseThen(String phase) {
    return 'Then $phase';
  }

  @override
  String get cardioPhaseLast => 'Last phase';

  @override
  String get cardioPhaseByHand => 'Tap Next when done';

  @override
  String get cardioPhaseRestart => 'Restart phase';

  @override
  String get cardioPhaseRestarted => 'Phase restarted';

  @override
  String get cardioPhaseTimeline => 'Session';

  @override
  String cardioPhaseToGo(String time) {
    return '$time to go';
  }

  @override
  String get cardioPhaseNow => 'Now';

  @override
  String cardioPhaseStartsIn(String phase) {
    return '$phase in';
  }

  @override
  String cardioPhaseStarted(String phase) {
    return 'Now: $phase';
  }

  @override
  String get cardioLiveFullScreen => 'Full screen';

  @override
  String get cardioLiveFullScreenHint =>
      'Time, distance and heart rate are saved on the next set when you finish.';

  @override
  String get devicesHeartFrom => 'Heart rate from';

  @override
  String devicesHeartUsing(String device) {
    return 'Using $device';
  }

  @override
  String devicesHeartFallback(String primary, String device) {
    return '$primary is not sending · using $device';
  }

  @override
  String get devicesHeartNone => 'No heart rate coming in';

  @override
  String get devicesHeartInUse => 'Heart rate in use';

  @override
  String get tabWellness => 'Wellness';

  @override
  String get profileExercisesHint => 'Library, your own exercises, videos';

  @override
  String get wlRowOff => 'Off';

  @override
  String get wlRowOn => 'On';

  @override
  String wlRowOnWith(String store) {
    return 'On · $store';
  }

  @override
  String get wlPageOn => 'All of it in one place';

  @override
  String get wlPageOff => 'Off';

  @override
  String get wlMasterOnHint =>
      'Readiness, sleep and soreness on Today, and the Wellness tab';

  @override
  String get wlMasterOffHint => 'Off: no card on Today and no Wellness tab';

  @override
  String get wlGroupConnections => 'Connections';

  @override
  String get wlGroupToday => 'On Today';

  @override
  String get wlGroupTab => 'On the Wellness tab';

  @override
  String get wlGroupSleep => 'Sleep';

  @override
  String get wlGroupData => 'Data';

  @override
  String get wlSyncHint =>
      'Writes workouts and body weight; reads sleep and heart data';

  @override
  String get wlSyncHintOff => 'Still writes your workouts and body weight';

  @override
  String get wlAllowAction => 'Allow';

  @override
  String get wlSoreness => 'Soreness';

  @override
  String get wlSorenessHint => 'Muscles still recovering';

  @override
  String get wlScores => 'Readiness and Sleep scores';

  @override
  String get wlScoresHint => 'Off hides both, on Today too';

  @override
  String get wlTrainingLoad => 'Training load';

  @override
  String get wlTrainingLoadHint => 'The Strain dial and the load card';

  @override
  String get wlShownWithActivity =>
      'Shown when you have logged or imported activity';

  @override
  String get wlMuscleRecovery => 'Muscle recovery';

  @override
  String get wlBiomarkers => 'Biomarkers';

  @override
  String get wlBodyWeightOnly => 'Body weight only, without a watch';

  @override
  String get wlNeedsWatch => 'Needs a watch';

  @override
  String get wlSleepGoal => 'Sleep goal';

  @override
  String get wlSleepGoalBody =>
      'How much sleep you aim for on an ordinary night. Training and sleep debt add to it.';

  @override
  String get wlSleepGoalSteps => '15 min steps · 6 h to 10 h';

  @override
  String wlHours(int hours) {
    return '$hours h';
  }

  @override
  String wlHoursMinutes(int hours, String minutes) {
    return '$hours h $minutes';
  }

  @override
  String wlDuration(int hours, String minutes) {
    return '$hours h $minutes min';
  }

  @override
  String wlMinutes(int minutes) {
    return '$minutes min';
  }

  @override
  String get wlDone => 'Done';

  @override
  String get wlReadiness => 'Readiness';

  @override
  String get wlSleep => 'Sleep';

  @override
  String get wlStrain => 'Strain';

  @override
  String get wlNoData => 'No data';

  @override
  String get wlNeedsAccess => 'Needs access';

  @override
  String get wlLearning => 'Learning';

  @override
  String get wlNotScored => 'Not scored yet';

  @override
  String wlAsleep(String time) {
    return 'Asleep $time';
  }

  @override
  String wlLearningCount(int nights, int total) {
    return '$nights/$total';
  }

  @override
  String get wlNoSleepLastNight => 'No sleep data for last night';

  @override
  String get wlNoSleepThatNight => 'No sleep data for that night';

  @override
  String wlLearningOf(int nights, int total) {
    return 'Learning your normal: $nights of $total nights';
  }

  @override
  String wlStrainPoints(int points) {
    String _temp0 = intl.Intl.pluralLogic(
      points,
      locale: localeName,
      other: '$points load points',
      one: '1 load point',
    );
    return '$_temp0';
  }

  @override
  String wlStrainSub(int points) {
    String _temp0 = intl.Intl.pluralLogic(
      points,
      locale: localeName,
      other: '$points points',
      one: '1 point',
    );
    return '$_temp0';
  }

  @override
  String get wlNothingYet => 'Nothing yet today';

  @override
  String get wlRestDay => 'A rest day';

  @override
  String get wlAddTitle => 'Add Sleep and Readiness';

  @override
  String get wlAddBody =>
      'A Readiness and a Sleep score each morning, and a lighter session offered on a low day.';

  @override
  String wlConnect(String store) {
    return 'Connect $store';
  }

  @override
  String get wlConnectNote =>
      'Read only. Goes to your account only if you turn that on.';

  @override
  String get wlNewTitle => 'New: Sleep and Readiness';

  @override
  String wlNewBody(String store) {
    return 'Your workouts already sync with $store. Allow sleep and heart data and Sore Today scores your night and your morning.';
  }

  @override
  String get wlStatusCalibrating => 'Calibrating';

  @override
  String get wlStatusBelow => 'Below usual';

  @override
  String get wlStatusSteady => 'Steady';

  @override
  String get wlStatusBuilding => 'Building';

  @override
  String get wlStatusPushing => 'Pushing';

  @override
  String get wlStatusOverreaching => 'Overreaching';

  @override
  String get wlLineCalibrating =>
      'Learning your usual week: it takes 4 weeks and 8 training days.';

  @override
  String get wlLineBelow => 'Less than your usual week.';

  @override
  String get wlLineSteady => 'Holding your level.';

  @override
  String get wlLineBuilding =>
      'A little more than usual: where progress comes from.';

  @override
  String get wlLinePushing => 'A big week; watch your sleep and Readiness.';

  @override
  String get wlLineOverreaching => 'Far above your usual week.';

  @override
  String wlLoadWeek(int points, String ratio) {
    String _temp0 = intl.Intl.pluralLogic(
      points,
      locale: localeName,
      other: '$points points in 7 days · ×$ratio your usual week',
      one: '1 point in 7 days · ×$ratio your usual week',
    );
    return '$_temp0';
  }

  @override
  String wlLoadWeekPlain(int points) {
    String _temp0 = intl.Intl.pluralLogic(
      points,
      locale: localeName,
      other: '$points points in 7 days',
      one: '1 point in 7 days',
    );
    return '$_temp0';
  }

  @override
  String wlUsualMark(int points) {
    return 'usual $points';
  }

  @override
  String wlLiftingPoints(int points) {
    return 'Lifting $points';
  }

  @override
  String wlCardioPoints(int points) {
    return 'Cardio $points';
  }

  @override
  String wlLastNight(String from, String to) {
    return 'Last night $from – $to';
  }

  @override
  String get wlHrv => 'HRV';

  @override
  String get wlNightHr => 'Night heart rate';

  @override
  String get wlBreathing => 'Breathing';

  @override
  String get wlSpo2 => 'SpO₂';

  @override
  String get wlTemperature => 'Temperature';

  @override
  String get wlTimeAsleep => 'Time asleep';

  @override
  String get wlBodyWeight => 'Body weight';

  @override
  String get wlVo2max => 'VO₂ max';

  @override
  String get wlSteps => 'Steps';

  @override
  String get wlActiveEnergy => 'Active energy';

  @override
  String get wlTyped => 'typed';

  @override
  String get wlStrainLoadTitle => 'Strain and load';

  @override
  String wlScaleLine(int points, int reads) {
    return 'Your usual training day is $points points, so a day like it reads as $reads.';
  }

  @override
  String get wlScaleDefault =>
      'Until there are 6 training days in 6 weeks, Strain uses a scale of 75: a day of 75 points reads as 63.';

  @override
  String get wlStrainInfo =>
      'Strain is the day\'s training in load points: 3 for each working set, 1.5 for an easy one, and each cardio minute by its heart-rate zone. It is scaled to your own usual training day, so for most lifters a day like it reads as about 60.';

  @override
  String get wlLoadInfo =>
      'Training load is the last 7 days of load points against your usual week, the last 6 weeks ÷ 6. It describes the week; it does not predict anything.';

  @override
  String get wlSessions => 'Today';

  @override
  String wlHardSets(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count hard sets × 3',
      one: '1 hard set × 3',
    );
    return '$_temp0';
  }

  @override
  String wlEasySets(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count easy sets × 1.5',
      one: '1 easy set × 1.5',
    );
    return '$_temp0';
  }

  @override
  String wlZoneMinutes(int minutes, int zone, String weight) {
    return '$minutes min in zone $zone × $weight';
  }

  @override
  String wlCardioMinutes(int minutes, String weight) {
    return '$minutes min × $weight';
  }

  @override
  String get wlLoadPoints => 'Load points';

  @override
  String wlTotalPoints(int points) {
    return '= $points';
  }

  @override
  String get wlNoTraining => 'No training this day.';

  @override
  String wlLoadAgainst(int points, int usual) {
    String _temp0 = intl.Intl.pluralLogic(
      points,
      locale: localeName,
      other:
          '$points points in the last 7 days against a usual week of $usual.',
      one: '1 point in the last 7 days against a usual week of $usual.',
    );
    return '$_temp0';
  }

  @override
  String get wlSixWeeks => '6 weeks';

  @override
  String get wlBlocks => '7-day blocks';

  @override
  String get wlUsualWeek => 'Usual week';

  @override
  String get wlLifting => 'Lifting';

  @override
  String get wlCardio => 'Cardio';

  @override
  String get wlSetsPerMuscle => 'Sets per muscle';

  @override
  String get wlInProgress => 'in Progress';

  @override
  String get wlWorkout => 'Workout';

  @override
  String get wlSorenessOverline => 'SORENESS';

  @override
  String wlRecovering(String muscles) {
    return 'Recovering: $muscles';
  }

  @override
  String wlFromWorkouts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'From your last $count workouts',
      one: 'From your last workout',
    );
    return '$_temp0';
  }

  @override
  String get wlExportNote =>
      'The file holds your health data: sleep, heart, check-ins and Readiness.';

  @override
  String get wlInfo => 'What is this?';

  @override
  String get ciOverline => 'CHECK-IN';

  @override
  String get ciPastOverline => 'NO CHECK-IN FOR THIS DAY';

  @override
  String get ciThreeQuestions => 'Three questions';

  @override
  String get ciQuestion => 'How do you feel this morning?';

  @override
  String ciPastQuestion(String weekday) {
    return 'How did you feel on $weekday morning?';
  }

  @override
  String get ciBody => 'How sore, how rested and how stressed you feel.';

  @override
  String get ciBodyNight =>
      'How sore, how rested and how stressed you feel, and when you slept.';

  @override
  String get ciCheckIn => 'Check in';

  @override
  String get ciNotToday => 'Not today';

  @override
  String get ciAdd => 'Add check-in';

  @override
  String get ciLeaveEmpty => 'Leave empty';

  @override
  String get ciSheetTitle => 'Morning check-in';

  @override
  String get ciTodayTitle => 'Today\'s check-in';

  @override
  String ciAnsweredAt(String time) {
    return 'answered $time';
  }

  @override
  String get ciChangeAnyTime => 'Change it any time today.';

  @override
  String get ciLastNight => 'Last night';

  @override
  String get ciClear => 'Clear';

  @override
  String get ciBedtime => 'Bedtime';

  @override
  String get ciWakeTime => 'Wake time';

  @override
  String get ciSetTime => 'Set';

  @override
  String get ciNightHint => 'No watch night: add when you slept, or leave it.';

  @override
  String ciInBed(String time) {
    return '$time in bed';
  }

  @override
  String get ciSleepQuality => 'Sleep quality';

  @override
  String get ciQualityLow => '1 poor';

  @override
  String get ciQualityHigh => '5 great';

  @override
  String get ciSoreness => 'Soreness';

  @override
  String get ciSorenessLow => '1 none';

  @override
  String get ciSorenessHigh => '5 very sore';

  @override
  String get ciRested => 'Rested';

  @override
  String get ciRestedQuestion => 'How rested do you feel?';

  @override
  String get ciRestedLow => '1 drained';

  @override
  String get ciRestedHigh => '5 fresh';

  @override
  String get ciStress => 'Stress';

  @override
  String get ciStressLow => '1 calm';

  @override
  String get ciStressHigh => '5 very stressed';

  @override
  String get ciHeart => 'Resting heart rate or HRV';

  @override
  String get ciOptional => 'optional';

  @override
  String get ciRestingHr => 'Resting heart rate';

  @override
  String get ciBpm => 'bpm';

  @override
  String get ciHrv => 'HRV';

  @override
  String get ciMs => 'ms';

  @override
  String ciRange(int low, int high) {
    return '$low to $high';
  }

  @override
  String get ciSave => 'Save';

  @override
  String get ciConfirmTitle => 'Is that right?';

  @override
  String ciConfirmShort(String from, String to, String length) {
    return '$from to $to is $length of sleep. Under an hour is rare: check the wake time.';
  }

  @override
  String ciConfirmLong(String from, String to, String length) {
    return '$from to $to is $length of sleep. Over 14 hours is rare: check the bedtime.';
  }

  @override
  String get ciChange => 'Change';

  @override
  String get ciConfirmSave => 'Yes, save it';

  @override
  String get ciAnswersTitle => 'This morning\'s check-in';

  @override
  String get ciPastAnswersTitle => 'That morning\'s check-in';

  @override
  String ciOfFive(int value) {
    return '$value of 5';
  }

  @override
  String get ciOfFiveSuffix => ' of 5';

  @override
  String ciNightLine(String from, String to, String length) {
    return 'Logged night $from – $to, $length in bed';
  }

  @override
  String ciQualityLine(String answer) {
    return 'quality $answer';
  }

  @override
  String ciTypedHr(int bpm) {
    return 'Resting heart rate $bpm bpm';
  }

  @override
  String ciTypedHrv(int ms) {
    return 'HRV $ms ms';
  }

  @override
  String ciYouSaid(String answer) {
    return 'You said $answer this morning';
  }

  @override
  String get wlDailyCheckIn => 'Daily check-in';

  @override
  String get wlDailyCheckInHint =>
      'Sore, rested, stressed: three taps each morning';

  @override
  String get wlCheckInShown => 'Check-in';

  @override
  String get wlCheckInShownHint => 'This morning\'s answers';

  @override
  String wlSetUpBody(String store) {
    return 'Turn it on step by step: what you get, connecting $store, the morning check-in.';
  }

  @override
  String get wlSetUp => 'Set up Wellness';

  @override
  String get wlSetUpNote => 'Data collected before stays until you delete it.';

  @override
  String wlDaysCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days',
      one: '1 day',
    );
    return '$_temp0';
  }

  @override
  String wlCheckInsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count check-ins',
      one: '1 check-in',
    );
    return '$_temp0';
  }

  @override
  String wlStoredBoth(String days, String checkIns) {
    return '$days and $checkIns stored';
  }

  @override
  String wlStoredOne(String what) {
    return '$what stored';
  }

  @override
  String get wgWhatTitle => 'Train by how you recovered';

  @override
  String get wgWhatBody =>
      'Sore Today reads your night and your training and tells you each morning how hard to go.';

  @override
  String get wgWhatToday => 'Readiness and soreness on Today';

  @override
  String get wgWhatTodayHint => 'Every morning, before you train';

  @override
  String get wgWhatLighter =>
      'On a lower day, Today offers held weights, a lighter session or easier cardio';

  @override
  String get wgWhatLighterHint => 'You choose, and it lasts that day only';

  @override
  String get wgWhatTab => 'The Wellness tab';

  @override
  String get wgWhatTabHint => 'Sleep, strain, energy and your trends';

  @override
  String get wgTurnOn => 'Turn on Wellness';

  @override
  String get wgNotNow => 'Not now';

  @override
  String get wgConnectBody =>
      'Your watch or ring already records how you sleep. Sore Today reads it to score your night and your morning.';

  @override
  String get wgReadSleep => 'Sleep';

  @override
  String get wgReadSleepHint => 'Stages, time asleep, bedtime';

  @override
  String get wgReadHeart => 'Heart rate variability and night heart rate';

  @override
  String get wgReadHeartHint => 'Against your own normal';

  @override
  String get wgReadBody => 'Breathing, SpO₂ and temperature';

  @override
  String get wgReadBodyHint => 'Only to warn, never to add';

  @override
  String get wgWrites => 'Writes your workouts and body weight';

  @override
  String get wgWritesHint => 'As the sync does today';

  @override
  String wgConnectNote(String store) {
    return 'Read only. It stays on this phone unless you let your account sync it. $store asks next.';
  }

  @override
  String get wgCheckInTitle => 'Check in each morning';

  @override
  String get wgCheckInBody =>
      'How sore, how rested, how stressed: three quick questions. Your watch cannot feel that.';

  @override
  String get wgCheckInNote => 'No watch? The check-in asks when you slept too.';

  @override
  String get wgTurnOnCheckIn => 'Turn on';

  @override
  String get wgDoneTitle => 'Wellness is on';

  @override
  String get wgDoneBody =>
      'Strain and training load start from your log now; your nights and check-ins are kept from today.';

  @override
  String get wgConnected => 'Connected';

  @override
  String get wgNotConnected => 'Not connected';

  @override
  String get wgMorningCheckIn => 'Morning check-in';

  @override
  String get wgSorenessOnToday => 'Soreness on Today';

  @override
  String get wgTabAdded => 'Added to the tab bar';

  @override
  String get wgWhere => 'Change any of this in Profile → Wellness.';

  @override
  String get wgNewOverline => 'NEW';

  @override
  String get wgNewTitle => 'New: Wellness';

  @override
  String get wgNewBody =>
      'Your sore muscles here each morning, a daily check-in, and the Wellness tab with strain and training load.';

  @override
  String get wgSetItUp => 'Set it up';

  @override
  String get wgNewNote => 'About a minute. Later: Profile → Wellness.';

  @override
  String get slGreat => 'Great';

  @override
  String get slGood => 'Good';

  @override
  String get slFair => 'Fair';

  @override
  String get slPoor => 'Poor';

  @override
  String get slTimeAsleep => 'Time asleep';

  @override
  String get slEfficiency => 'Efficiency';

  @override
  String get slContinuity => 'Continuity';

  @override
  String get slDeepSleep => 'Deep sleep';

  @override
  String get slRemSleep => 'REM sleep';

  @override
  String get slDip => 'Heart rate dip';

  @override
  String get slBedtimeConsistency => 'Bedtime consistency';

  @override
  String slWeight(String weight) {
    return '× $weight%';
  }

  @override
  String get slDeep => 'Deep';

  @override
  String get slRem => 'REM';

  @override
  String get slLight => 'Light';

  @override
  String get slAwake => 'Awake';

  @override
  String get slLoggedByYou => 'Logged by you';

  @override
  String slAsleepNeeded(String needed) {
    return 'asleep · $needed needed';
  }

  @override
  String slInBedNeeded(String needed) {
    return 'in bed · $needed needed';
  }

  @override
  String slTonight(String time) {
    return 'Tonight: $time';
  }

  @override
  String slDebt(String time) {
    return 'Debt $time';
  }

  @override
  String slOfNeeded(String asleep, String needed) {
    return '$asleep of $needed needed';
  }

  @override
  String slInBedOfNeeded(String inBed, String needed) {
    return '$inBed in bed of $needed needed';
  }

  @override
  String slEfficiencyValue(int percent) {
    return '$percent % of your time in bed';
  }

  @override
  String slAwakenings(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count awakenings',
      one: '1 awakening',
      zero: 'No awakenings',
    );
    return '$_temp0';
  }

  @override
  String slOf(String value, String target) {
    return '$value of $target';
  }

  @override
  String slDipValue(int percent, int day, int night) {
    return '$percent %: $day bpm by day, $night at night';
  }

  @override
  String slAsleepAt(String time) {
    return 'Asleep at $time';
  }

  @override
  String slInBedAt(String time) {
    return 'In bed at $time';
  }

  @override
  String slNoUsualBedtime(String at) {
    return '$at. A usual bedtime needs 3 nights in a week';
  }

  @override
  String slAtUsual(String at, String usual) {
    return '$at, your usual $usual';
  }

  @override
  String slAfterUsual(String at, int minutes, String usual) {
    return '$at, $minutes min after your usual $usual';
  }

  @override
  String slBeforeUsual(String at, int minutes, String usual) {
    return '$at, $minutes min before your usual $usual';
  }

  @override
  String get slMissingStages =>
      'No stages were recorded for this night, so deep and REM sleep are left out.';

  @override
  String get slMissingDip =>
      'Without your heart rate of the day before, the heart rate dip is left out.';

  @override
  String get slMissingBedtime =>
      'Bedtime consistency starts once 3 of the last 7 nights are in.';

  @override
  String get slMissingRest => 'The other parts count for more.';

  @override
  String get slQuality => 'Quality';

  @override
  String slYouSaid(int quality) {
    return 'You said $quality of 5';
  }

  @override
  String get slBedtime => 'Bedtime';

  @override
  String get slToday => 'Today';

  @override
  String slBankShort(String time) {
    return '$time short over the last 7 nights';
  }

  @override
  String slBankAhead(String time) {
    return '$time ahead over the last 7 nights';
  }

  @override
  String get slBankEven => 'Even over the last 7 nights';

  @override
  String get slBankCaption =>
      'Minutes against your goal, newest on the right. Recent nights count most; a debt is paid back over several nights.';

  @override
  String slPlus(String time) {
    return '+ $time';
  }

  @override
  String get slYourGoal => 'Your goal';

  @override
  String get slForTraining => 'For the day\'s training';

  @override
  String slPoints(int points) {
    String _temp0 = intl.Intl.pluralLogic(
      points,
      locale: localeName,
      other: '$points points',
      one: '1 point',
    );
    return '$_temp0';
  }

  @override
  String get slPayingBack => 'Paying back debt';

  @override
  String slQuarterOf(String time) {
    return 'a quarter of $time';
  }

  @override
  String get slChangeGoal => 'Change sleep goal';

  @override
  String get slLast14 => 'Last 14 nights';

  @override
  String slGoal(String goal) {
    return 'goal $goal';
  }

  @override
  String get slBank => 'Sleep bank';

  @override
  String get slNeededTonight => 'Sleep needed tonight';

  @override
  String get slNeededAfter => 'Sleep needed the night after';

  @override
  String get slStages => 'Stages';

  @override
  String get slContributors => 'Contributors';

  @override
  String get slLastNight => 'Last night';

  @override
  String get slInfo =>
      'Sleep scores your main sleep out of 100 against the sleep you needed: time asleep, efficiency, awakenings, deep and REM sleep, how far your heart rate fell and how close you went to bed to your usual time. A night you log in the check-in is scored from its length, your quality answer and your bedtime.';

  @override
  String get slAsleep => 'asleep';

  @override
  String get slInBed => 'in bed';

  @override
  String slQualityOf(int quality) {
    return '$quality of 5';
  }

  @override
  String get slQualityLabel => 'quality';

  @override
  String get slChangeNight => 'Change bedtime or wake time';

  @override
  String get slLoggedNote =>
      'No stages, efficiency or heart rate dip without a watch or ring. A night your watch records always replaces the one you logged.';

  @override
  String get slLoggedCaption =>
      'A logged night counts like a measured one for sleep needed and the sleep bank.';

  @override
  String get slNeedsWatchOrCheckIn => 'Needs a watch or the check-in';

  @override
  String get rdOverline => 'READINESS';

  @override
  String get rdHigh => 'High';

  @override
  String get rdModerate => 'Moderate';

  @override
  String get rdLow => 'Low';

  @override
  String get rdFromWatch => 'From your watch';

  @override
  String get rdFromCheckIn => 'From your check-in';

  @override
  String get rdFromBoth => 'From your watch and your check-in';

  @override
  String get rdLearningNormal => 'Learning your normal';

  @override
  String rdChipHrv(int value) {
    return 'HRV $value';
  }

  @override
  String rdChipNightHr(int value) {
    return 'Night HR $value';
  }

  @override
  String rdChipSleep(int score) {
    return 'Sleep $score';
  }

  @override
  String get rdAddFeel => 'Add how you feel';

  @override
  String get rdAddFeelBody => 'Three taps; Readiness takes it in.';

  @override
  String get rdLineBodySignals =>
      'Several signals are outside your normal range. An easy day may help.';

  @override
  String rdLineLowHard(String name) {
    return 'Readiness is low and $name is a hard session.';
  }

  @override
  String get rdLineLow => 'Readiness is low today. An easy day may suit you.';

  @override
  String get rdLineOverreaching =>
      'A very big training week: far above your usual.';

  @override
  String rdLineSleepDebt(String time) {
    return 'You are $time short on sleep this week.';
  }

  @override
  String get rdLineBouncedBack => 'Back to High after two lower days.';

  @override
  String get rdLineModerateHold =>
      'Readiness is a little low. Keeping your weights today may suit it.';

  @override
  String rdLineModerate(String name) {
    return 'Readiness is moderate. $name as planned.';
  }

  @override
  String get rdLineModerateCardio =>
      'Readiness is moderate. Your cardio as planned.';

  @override
  String get rdLineModerateFree => 'Readiness is moderate. A normal day.';

  @override
  String rdLineHigh(String name) {
    return 'Readiness is high. A good day for $name.';
  }

  @override
  String get rdLineHighFree => 'Readiness is high. Enjoy the day.';

  @override
  String get rdLighterTitle => 'Lighter today?';

  @override
  String get rdRestTitle => 'Easier today?';

  @override
  String get rdLighterBody =>
      'One set fewer on each exercise with three or more, one more rep in reserve where the plan sets RIR, no added weight, and easier cardio. Just for today.';

  @override
  String get rdRestBody =>
      'Rest today, or keep the session and make it lighter. Your plan stays as it is.';

  @override
  String get rdGoLighter => 'Go lighter';

  @override
  String get rdMoveIt => 'Move it';

  @override
  String get rdAsPlanned => 'Train as planned';

  @override
  String get rdRestToday => 'Rest today';

  @override
  String rdChoseLighter(String name) {
    return '$name is lighter today.';
  }

  @override
  String get rdChoseMoved => 'Moved to tomorrow.';

  @override
  String get rdChoseRestOnly => 'Resting today.';

  @override
  String rdChoseRest(String name) {
    return 'Resting today. $name stays in your plan.';
  }

  @override
  String rdLighterNotice(String name) {
    return '$name made lighter for today';
  }

  @override
  String rdMovedNotice(String name) {
    return '$name moved to tomorrow';
  }

  @override
  String get rdRestNotice => 'Rest day noted';

  @override
  String get rdCantMove => 'This day can\'t be moved to tomorrow';

  @override
  String get rdHoldTitle => 'Keep your weights today?';

  @override
  String get rdHoldBody =>
      'Same weights as last time on every lift. Sets, reps and cardio as planned. Just for today.';

  @override
  String get rdKeepWeights => 'Keep weights';

  @override
  String get rdCardioTitle => 'Easier cardio today?';

  @override
  String rdCardioBody(String name) {
    return '$name at an easy pace (zone 2) and about a quarter shorter. Just for today.';
  }

  @override
  String get rdMakeEasier => 'Make it easier';

  @override
  String get rdAsPlannedShort => 'As planned';

  @override
  String get rdNoteLearning => 'Your normal is still being learned.';

  @override
  String get rdNoteCheckIn => 'From your check-in.';

  @override
  String rdHeldNotice(String name) {
    return '$name: weights kept for today';
  }

  @override
  String get rdCardioNotice => 'Cardio made easier for today';

  @override
  String rdChoseHold(String name) {
    return '$name: same weights as last time, today only.';
  }

  @override
  String rdChoseCardio(String name) {
    return '$name is easier today.';
  }

  @override
  String get rdHeldChip => 'Weights kept';

  @override
  String get rdEasierChip => 'Easier today';

  @override
  String get wlGroupTraining => 'Training';

  @override
  String get rdApplies => 'Apply changes';

  @override
  String get rdAppliesAsk => 'Ask each day';

  @override
  String get rdAppliesAuto => 'On its own';

  @override
  String get rdAppliesAutoHint => 'Once your normal is learned';

  @override
  String get rdAppliesSheetBody =>
      'When Readiness suggests held weights or a lighter session.';

  @override
  String get rdAppliesAskBody =>
      'Today asks once; you choose. It lasts that day only.';

  @override
  String get rdAppliesAutoBody =>
      'Applied when you start the day\'s first workout, with Undo. Only once your normal is learned (21 nights); until then Today asks.';

  @override
  String rdWorkoutHold(int score) {
    return 'Readiness $score · same weights as last time today.';
  }

  @override
  String rdWorkoutLighter(int score) {
    return 'Readiness $score · lighter today: one set fewer, no added weight.';
  }

  @override
  String get rdWorkoutHoldPlain => 'Same weights as last time today.';

  @override
  String get rdWorkoutLighterPlain =>
      'Lighter today: one set fewer, no added weight.';

  @override
  String rdWorkoutEasier(int score) {
    return 'Readiness $score · easier cardio today: zone 2, about a quarter shorter.';
  }

  @override
  String get rdWorkoutEasierPlain =>
      'Easier cardio today: zone 2, about a quarter shorter.';

  @override
  String rdEasedIntervals(int rounds, String work, String main, int zone) {
    return 'Easier cardio today: $rounds × $work intervals replaced by $main steady in zone $zone.';
  }

  @override
  String rdEasedShorter(int zone, String after, String before) {
    return 'Easier cardio today: zone $zone, $after instead of $before.';
  }

  @override
  String rdEasedWhy(int score, String change) {
    return 'Readiness $score · $change';
  }

  @override
  String rdEasedTitle(int zone) {
    return 'Steady · zone $zone';
  }

  @override
  String get rdKeepOriginal => 'Keep original';

  @override
  String rdAutoHeldNotice(String name, int score) {
    return '$name: Readiness $score, weights kept';
  }

  @override
  String rdAutoLighterNotice(String name, int score) {
    return '$name: Readiness $score, made lighter';
  }

  @override
  String rdAutoEasierNotice(String name, int score) {
    return '$name: Readiness $score, made easier';
  }

  @override
  String get rdLighterChip => 'Lighter today';

  @override
  String rdSubtitle(String date, String from, String to) {
    return '$date · last night $from – $to';
  }

  @override
  String get rdWentIntoIt => 'What went into it';

  @override
  String get rdPartHrv => 'Heart rate variability';

  @override
  String get rdPartNightHr => 'Night heart rate';

  @override
  String get rdPartSleep => 'Sleep';

  @override
  String get rdPartBody => 'Body';

  @override
  String rdWeight(int percent) {
    return '× $percent%';
  }

  @override
  String get rdPts => 'pts';

  @override
  String rdAdds(String points) {
    return 'adds $points';
  }

  @override
  String rdHrvValue(int ms, String kind, int low, int high) {
    return '$ms ms $kind · normal $low–$high ms';
  }

  @override
  String rdHrValue(int bpm, int low, int high) {
    return '$bpm bpm · normal $low–$high bpm';
  }

  @override
  String get rdTyped => 'typed';

  @override
  String rdSleepValue(int score, String band) {
    return 'Sleep score $score · $band';
  }

  @override
  String rdBodyValue(int rested, int soreness, int stress) {
    return 'Check-in: rested $rested, soreness $soreness, stress $stress';
  }

  @override
  String get rdChange => 'Change';

  @override
  String get rdLeftOut => 'left out';

  @override
  String get rdNoHrvShared => 'Your device does not share HRV';

  @override
  String get rdNoHeart => 'No heart data for last night';

  @override
  String get rdCheckInOff => 'Daily check-in is off';

  @override
  String get rdNoCheckIn => 'No check-in for this day';

  @override
  String get rdNoSleepScore => 'No sleep score for last night';

  @override
  String rdTotalPlain(String exact) {
    return '$exact, no warnings';
  }

  @override
  String rdTotalMinus(String exact, String off) {
    return '$exact – $off';
  }

  @override
  String rdPenaltyLine(String points, int strain) {
    return '$points off for yesterday\'s Strain $strain, counted because there is no heart data.';
  }

  @override
  String get rdWarnings => 'Warnings';

  @override
  String rdWarningsOff(String points) {
    return '–$points points';
  }

  @override
  String get rdNoneLastNight => 'None last night';

  @override
  String get rdNoneBody =>
      'Breathing, temperature and SpO₂ stayed in your normal range. Warnings only ever take points off.';

  @override
  String rdBreathing(String value) {
    return 'Breathing $value /min';
  }

  @override
  String rdTemperatureAbove(String value) {
    return 'Temperature $value °C above your mean';
  }

  @override
  String rdSpo2(String value) {
    return 'SpO₂ $value %';
  }

  @override
  String rdNormalRange(String low, String high) {
    return 'normal $low–$high';
  }

  @override
  String get rdNoHrvNote =>
      'Based on heart rate and sleep. Your device does not share HRV.';

  @override
  String get rdLast30 => 'Last 30 days';

  @override
  String rdAverage(int score) {
    return 'average $score';
  }

  @override
  String get rdLegendHigh => 'High 67+';

  @override
  String get rdLegendModerate => 'Moderate 34–66';

  @override
  String get rdLegendLow => 'Low under 34';

  @override
  String get rdNoScore =>
      'No Readiness for this day. It needs your heart data with a few weeks of nights, or the morning check-in.';

  @override
  String get rdInfo =>
      'Readiness says how recovered your body is this morning against your own normal, from 1 to 100: heart rate variability, night heart rate, last night\'s Sleep score and your check-in, each weighted. Breathing, temperature and SpO₂ outside your normal take points off; it is never medical advice.';

  @override
  String rdTodaysRange(int low, int high) {
    return 'Today\'s range $low–$high';
  }

  @override
  String rdTodaysRangeUpTo(int high) {
    return 'Today\'s range up to $high';
  }

  @override
  String rdPlanInRange(int strain) {
    return 'Plan: about $strain · in range';
  }

  @override
  String rdPlanAbove(int strain) {
    return 'Plan: about $strain · above today\'s range';
  }

  @override
  String rdPlanUnder(int strain) {
    return 'Plan: about $strain · under range';
  }

  @override
  String rdPlanPlain(int strain) {
    return 'Today\'s plan: about $strain';
  }

  @override
  String get rdLinePushingNotRecovering =>
      'A big week, and you are not recovering well.';

  @override
  String get rdLineOverreachingNotRecovering =>
      'Far above your usual week, and you are not recovering well.';

  @override
  String get rdOnToday => 'Readiness';

  @override
  String get rdOnTodayHint => 'Or the check-in card until you answer';

  @override
  String get rdAdjusts => 'Readiness adjusts your training';

  @override
  String get rdAdjustsHint =>
      'Offers held weights or a lighter session on a lower day';

  @override
  String get enEnergy => 'Energy';

  @override
  String get enNeeds => 'Needs a Readiness and a wake time';

  @override
  String get enCheckInAndStress => 'Check-in and stress';

  @override
  String get enCheckInAndStressHint =>
      'This morning\'s answers and the stress line';

  @override
  String get enEstimate => 'Estimate';

  @override
  String get enNow => 'now';

  @override
  String get enByTonight => 'by tonight';

  @override
  String enCaption(int readiness, String bedtime) {
    return 'Starts at Readiness $readiness. By tonight: with the training done and any still planned, at your usual bedtime, $bedtime.';
  }

  @override
  String enCaptionDone(int readiness, String bedtime) {
    return 'Starts at Readiness $readiness. By tonight: with today\'s activity so far, at your usual bedtime, $bedtime.';
  }

  @override
  String enCaptionNoBedtime(int readiness) {
    return 'Starts at Readiness $readiness. By tonight appears once 3 nights give a usual bedtime.';
  }

  @override
  String get enInfoIntro =>
      'An estimate of what is left in the tank right now. It starts the day at your Readiness and goes down with four things:';

  @override
  String get enInfoReadiness => 'Readiness this morning';

  @override
  String get enInfoReadinessSub => 'the start';

  @override
  String get enInfoTraining => 'Training so far';

  @override
  String enInfoTrainingSub(int strain) {
    return 'Strain $strain × 0.45';
  }

  @override
  String get enInfoStress => 'Stress';

  @override
  String enInfoStressSub(int answer) {
    return 'answer $answer: only 3 and up take points';
  }

  @override
  String get enInfoStressNone => 'no check-in today: nothing taken';

  @override
  String get enInfoAwake => 'Hours awake';

  @override
  String enInfoAwakeSub(String hours) {
    return '$hours h: 2.5 an hour after the first 8';
  }

  @override
  String enInfoNow(String time) {
    return 'Now, $time';
  }

  @override
  String enInfoTotal(int value) {
    return '= $value';
  }

  @override
  String enInfoMinus(String value) {
    return '−$value';
  }

  @override
  String enInfoTonight(String bedtime, int strain, int value) {
    return 'By tonight is the same sum at your usual bedtime, $bedtime, with the Strain of what you trained and what is still planned: Strain $strain, so $value.';
  }

  @override
  String enInfoTonightDone(String bedtime, int strain, int value) {
    return 'By tonight is the same sum at your usual bedtime, $bedtime, with the Strain of today\'s activity so far: Strain $strain, so $value.';
  }

  @override
  String get enInfoTonightNone =>
      'By tonight is the same sum at your usual bedtime. It needs at least 3 nights with a bedtime.';

  @override
  String get enInfoFoot => 'An estimate, not a measurement.';

  @override
  String get enGotIt => 'Got it';

  @override
  String get enInfoLabel => 'About Energy';

  @override
  String get stTitle => 'Stress, 14 days';

  @override
  String stAverage(String value) {
    return 'average $value · 1 calm, 5 very stressed';
  }

  @override
  String get stToday => 'Today';

  @override
  String stChartLabel(int count, String average) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Stress over 14 days: $count answers, average $average',
      one: 'Stress over 14 days: 1 answer, average $average',
    );
    return '$_temp0';
  }

  @override
  String get enNeedsCheckIn => 'Needs the check-in';

  @override
  String get bmRestingHr => 'Resting heart rate';

  @override
  String get bmHrvTitle => 'Heart rate variability';

  @override
  String get bmBreathingTitle => 'Breathing rate';

  @override
  String get bmTyped => 'typed';

  @override
  String get bmLogged => 'logged';

  @override
  String get bmFromCheckIn => 'Typed into your morning check-in';

  @override
  String bmSubHrv(String kind) {
    return '$kind, during sleep';
  }

  @override
  String get bmSubResting => 'Resting heart rate from the health store';

  @override
  String get bmSubNight => 'During sleep';

  @override
  String get bmSubTemperatureDeviation =>
      'During sleep, against the device\'s own baseline';

  @override
  String get bmSubAsleep => 'The main sleep of each night';

  @override
  String get bmSubHealthStore => 'From the health store';

  @override
  String get bmAboutTitle => 'About this number';

  @override
  String get bmAboutHrv =>
      'HRV moves from night to night with sleep, training, travel and stress; the trend tells more than one night. Apple Health records SDNN and Android records RMSSD, so compare it only with your own.';

  @override
  String get bmAboutNightHr =>
      'Your average heart rate while asleep, or the resting heart rate when the night has none. A few beats over your normal often follows a hard day, a late meal or a short night.';

  @override
  String get bmAboutBreathing =>
      'Breaths a minute while asleep, a number that stays steady for most people. A night well over your normal stands out more than the number itself.';

  @override
  String get bmAboutSpo2 =>
      'How much oxygen your blood carries while asleep, as your watch measures it. It moves little from night to night, so compare it with your own normal.';

  @override
  String get bmAboutTemperature =>
      'Your temperature while asleep, as the watch measures it. Small changes against your own normal tell more than the number itself.';

  @override
  String get bmAboutAsleep =>
      'The time asleep in the main sleep of each night, from your watch or the night you logged. It is marked only under 90 % of the sleep you needed that night.';

  @override
  String get bmAboutVo2max =>
      'An estimate of your aerobic fitness, made by your watch from walks, runs and heart rate. It moves slowly, over weeks of cardio.';

  @override
  String get bmAboutSteps =>
      'The steps of each day, as the health store counts them. Days vary a lot, so the average says more than one day.';

  @override
  String get bmAboutActiveEnergy =>
      'The energy burned by moving, rest left out, as the health store counts it. Days vary a lot, so the average says more than one day.';

  @override
  String bmSevenDay(String value) {
    return '7-day $value';
  }

  @override
  String bmNeeded(String value) {
    return 'needed $value';
  }

  @override
  String bmNormal(String range) {
    return 'normal $range';
  }

  @override
  String bmNoNormalYet(int nights) {
    String _temp0 = intl.Intl.pluralLogic(
      nights,
      locale: localeName,
      other: 'No normal yet · $nights of 7 days',
      one: 'No normal yet · 1 of 7 days',
    );
    return '$_temp0';
  }

  @override
  String bmSpanDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days',
      one: '1 day',
    );
    return '$_temp0';
  }

  @override
  String bmSpanMonths(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count months',
      one: '1 month',
    );
    return '$_temp0';
  }

  @override
  String get bmNoValues => 'No values in this range.';

  @override
  String get bmLatest => 'latest';

  @override
  String get bmAverage => 'average';

  @override
  String get bmLowest => 'lowest';

  @override
  String get bmHighest => 'highest';

  @override
  String get bmDays => 'days';

  @override
  String bmChartLabel(
    int count,
    String average,
    String lowest,
    String highest,
  ) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count days with a value, average $average, lowest $lowest, highest $highest',
      one:
          '1 day with a value, average $average, lowest $lowest, highest $highest',
    );
    return '$_temp0';
  }

  @override
  String get bmLegendWeek =>
      'One bar a week: the mean of its days, weeks counted back from the latest';

  @override
  String get bmLegendNormal =>
      'Your normal as it stood each day: mean ± 1 sd of the 60 days before';

  @override
  String get bmLegendNeeded => 'From 90 % of the sleep you needed that night';

  @override
  String get bmLegendWorse => 'Outside your normal, on the worse side';

  @override
  String bmSevenDayAverage(String value) {
    return '7-day average $value';
  }

  @override
  String get bmInRange => 'In your normal range';

  @override
  String get bmBelowNormal => 'Below your normal';

  @override
  String get bmAboveNormal => 'Above your normal';

  @override
  String get bmEnoughSleep => 'Enough sleep';

  @override
  String get bmShortOfSleep => 'Short of sleep needed';

  @override
  String get baTitle => 'Biological age';

  @override
  String get baEstimate => 'Estimate';

  @override
  String get baSubtitle =>
      'An estimate from your sleep, heart and training habits';

  @override
  String get baYears => 'years';

  @override
  String get baYr => 'yr';

  @override
  String baYourAge(int age) {
    return 'your age $age';
  }

  @override
  String baUnderAge(String gap, int age) {
    return '$gap years under your age of $age';
  }

  @override
  String baOverAge(String gap, int age) {
    return '$gap years over your age of $age';
  }

  @override
  String baSameAsAge(int age) {
    return 'the same as your age of $age';
  }

  @override
  String get baCardFoot =>
      'From your sleep, heart and training habits of the last 30 days.';

  @override
  String baTooLittle(int nights, int needed) {
    String _temp0 = intl.Intl.pluralLogic(
      nights,
      locale: localeName,
      other:
          'Not enough to estimate yet: $nights of $needed days with a sleep value.',
      one: 'Not enough to estimate yet: 1 of $needed days with a sleep value.',
      zero:
          'Not enough to estimate yet: it needs $needed days with a sleep value.',
    );
    return '$_temp0';
  }

  @override
  String get baNeedsBirthYear =>
      'It needs your birth year. Add it where your heart rate zones are set.';

  @override
  String get baNeedsBirthYearBody =>
      'It needs your birth year. Add it in Profile, under Body.';

  @override
  String get baNeedsBirthYearShort => 'Needs your birth year';

  @override
  String get baAddBirthYear => 'Add your birth year';

  @override
  String baHabitsRead(String gap) {
    return 'Your habits read as $gap.';
  }

  @override
  String baBuiltFrom(String nights, String heart, String checkIns) {
    return 'Built from the last 30 days: $nights, $heart, $checkIns; training from the last 14 days.';
  }

  @override
  String baNights(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count nights',
      one: '1 night',
    );
    return '$_temp0';
  }

  @override
  String baHeartDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days of heart data',
      one: '1 day of heart data',
    );
    return '$_temp0';
  }

  @override
  String baCheckIns(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count check-ins',
      one: '1 check-in',
    );
    return '$_temp0';
  }

  @override
  String get baWhatMoves => 'What moves it';

  @override
  String get baWillUse => 'What it will use';

  @override
  String get baLeftOut => 'left out';

  @override
  String get baActivity => 'Activity';

  @override
  String get baStrength => 'Strength';

  @override
  String get baStress => 'Stress';

  @override
  String baSleepInput(String hours) {
    return '$hours h a night';
  }

  @override
  String baSleepInRange(String hours) {
    return '$hours h a night, between 7 and 9';
  }

  @override
  String baHeartInput(String bpm) {
    return '$bpm bpm, 30-day mean';
  }

  @override
  String baHrvInput(String ms, String expected, int age) {
    return '$ms ms against $expected expected at $age';
  }

  @override
  String baActivityInput(String minutes) {
    return '$minutes min of training a week';
  }

  @override
  String baStrengthInput(String days) {
    return 'Lifting $days days a week';
  }

  @override
  String get baStrengthOne => 'Lifting 1 day a week';

  @override
  String get baStrengthNone => 'No lifting days in the last 14';

  @override
  String baStressInput(String value) {
    return 'Check-in average $value';
  }

  @override
  String get baNeedsSleep => 'Needs 7 nights from a watch or the check-in';

  @override
  String get baNeedsHeart =>
      'Needs a watch, or a resting heart rate typed into the check-in';

  @override
  String get baNeedsHrv => 'Needs a watch, or HRV typed into the check-in';

  @override
  String get baNeedsStress => 'Needs the check-in';

  @override
  String get baNotEnough => 'Not enough to estimate yet';

  @override
  String baNotEnoughBody(int needed, int have) {
    String _temp0 = intl.Intl.pluralLogic(
      have,
      locale: localeName,
      other:
          'It needs at least $needed days with a sleep value. You have $have so far.',
      one:
          'It needs at least $needed days with a sleep value. You have 1 so far.',
      zero:
          'It needs at least $needed days with a sleep value. You have none: connect a health store or log your night in the morning check-in.',
    );
    return '$_temp0';
  }

  @override
  String get baCheckInEachMorning => 'Check in each morning';

  @override
  String get baNotMedical =>
      'Not a medical number. It shows how your habits move; it says nothing about your health.';

  @override
  String get baInfo =>
      'Your calendar age plus a few years for each habit: sleep, resting heart rate, HRV for your age, minutes of training, days of lifting and check-in stress, held within 12 years either way. It is an estimate from your habits of the last weeks, not a measurement.';

  @override
  String get accountWhatSyncs => 'What syncs';

  @override
  String get accountWhatSyncsBody =>
      'While you are signed in: your workouts with the heart rate of cardio, routines, programs, plans, exercises, gyms, notes, settings, birth year, body weight and measurements.';

  @override
  String accountWhatSyncsHealth(String covers) {
    return 'Only if you turn it on: health data. $covers.';
  }

  @override
  String get accountHealthSync => 'Sync health data';

  @override
  String get accountHealthSyncCovers =>
      'Sleep, heart rate, HRV, breathing, blood oxygen, temperature, steps, active energy, VO2 max, scores and check-ins';

  @override
  String get accountHealthAskTitle => 'Sync health data too?';

  @override
  String accountHealthAskBody(String store) {
    return 'Your other devices and the web can then show it. It covers sleep, heart rate, HRV, breathing, blood oxygen, temperature, steps, active energy and VO2 max from $store, your scores and your morning check-ins, and is stored in your account. You can change this any time in Profile.';
  }

  @override
  String get accountHealthAskNo => 'Keep it on this phone';

  @override
  String get accountHealthOffTitle => 'Health data no longer syncs';

  @override
  String get accountHealthOffBody =>
      'What is already in your account stays there. To delete it, go to Profile, Wellness and tap Delete wellness data. That deletes it on this phone too.';

  @override
  String get accountHealthOffOpen => 'Go to Wellness';

  @override
  String get fcRow => 'App focus';

  @override
  String get fcWorkouts => 'Workouts';

  @override
  String get fcWorkoutsAndWellness => 'Workouts + Wellness';

  @override
  String get fcWellness => 'Wellness';

  @override
  String get fcSheetBody =>
      'Changes what the app shows. Your data stays as it is.';

  @override
  String get fcCurrent => 'Current';

  @override
  String get fcWorkoutsHint =>
      'Plan and log your training: programs, routines, progress.';

  @override
  String get fcWorkoutsPrograms => 'Programs with weeks and RIR targets';

  @override
  String get fcWorkoutsSmart => 'Smart workouts for your gym';

  @override
  String get fcWorkoutsProgress => 'Progress and records';

  @override
  String get fcAlsoWellness => 'Also track sleep and recovery';

  @override
  String get fcAlsoWellnessHint =>
      'Readiness, sleep and energy from your watch or a morning check-in. Adds a Wellness tab.';

  @override
  String get fcKeepWellness => 'Keep the Wellness tab';

  @override
  String get fcKeepWellnessHint =>
      'Readiness, sleep and trends stay as they are now.';

  @override
  String get fcWellnessHint =>
      'Sleep, readiness and energy each day, without logging workouts.';

  @override
  String get fcWellnessSleep => 'Sleep and bedtime';

  @override
  String get fcWellnessReadiness => 'Readiness from HRV and heart rate';

  @override
  String get fcWellnessCheckIn => 'A 3-tap morning check-in';

  @override
  String get fcSwitch => 'Switch';

  @override
  String get fcConfirmTitle => 'Switch to Wellness?';

  @override
  String get fcConfirmBody =>
      'The Workouts and Progress tabs will be hidden. Your workouts, routines, programs and history stay saved and keep syncing. Switch back any time and everything is where you left it.';

  @override
  String get fcConfirmNothingDeleted => 'Nothing is deleted.';

  @override
  String get fcBusyTitle => 'A workout is in progress';

  @override
  String get fcBusyBody =>
      'Finish or discard the workout in progress first: it lives in the tabs that would be hidden.';

  @override
  String get fcBusyOpen => 'Open workout';

  @override
  String get fcBusyClose => 'Close';

  @override
  String get fcWellnessIsFocus => 'Wellness is this app\'s focus';

  @override
  String get fcWellnessIsFocusHint =>
      'Always on while the app focus is Wellness';

  @override
  String get fcChange => 'Change';

  @override
  String get fcBodyGroup => 'Body';

  @override
  String get fcBodyWeight => 'Body weight and measurements';

  @override
  String get fcBodyWeightNone => 'No weigh-ins yet';

  @override
  String get obWelcomeName => 'Sore Today';

  @override
  String get obWelcomeLine => 'Train, rest and recover by your own numbers.';

  @override
  String get obGetStarted => 'Get started';

  @override
  String get obFocusTitle => 'What do you want from Sore Today?';

  @override
  String get obFocusNote => 'You can change this any time in Profile.';

  @override
  String get obConnectWellnessBody =>
      'Sore Today reads your sleep, heart rate, HRV and activity. Nothing is written back.';

  @override
  String get obReadSleep => 'Sleep';

  @override
  String get obReadSleepHint => 'Stages, bedtime and wake time';

  @override
  String get obReadHeart => 'Heart rate and HRV';

  @override
  String get obReadHeartHint => 'Readiness against your own normal';

  @override
  String get obReadActivity => 'Steps and workouts';

  @override
  String get obReadActivityHint => 'Activity on Today, Strain';

  @override
  String get obReadBody => 'Breathing, oxygen, temperature';

  @override
  String get obReadBodyHint => 'Early warnings, if your watch records them';

  @override
  String get obConnectNote =>
      'The last 90 days are read once, so your numbers start with history.';

  @override
  String get obCheckInWellnessBody =>
      'Three quick questions. Without a watch, add your bedtime too: the check-in is how Sore Today knows your night.';

  @override
  String get obSleepGoalTitle => 'Your sleep goal';

  @override
  String get obSleepGoalBody =>
      'Sets how much sleep you need and your bedtime each evening.';

  @override
  String get obSleepGoalSteps => '6 to 10 hours, in 15-minute steps';

  @override
  String get obSleepGoalNote =>
      'Hard days add a little to what you need, so some nights ask for more than the goal.';

  @override
  String get obSleepGoalLess => 'Less sleep';

  @override
  String get obSleepGoalMore => 'More sleep';

  @override
  String get obReadyTitle => 'You\'re set';

  @override
  String get obReadyBody => 'Here is what fills in, and when.';

  @override
  String get obReadyReading => 'Reading 90 days of sleep and heart data';

  @override
  String get obReadyReadingHint => 'You can go on meanwhile';

  @override
  String get obReadyRead => '90 days of sleep and heart data read';

  @override
  String get obReadyReadHint => 'Your history is in';

  @override
  String get obReadyHealth => 'Sleep and heart data';

  @override
  String get obReadyCheckIn => 'First check-in tomorrow morning';

  @override
  String get obReadyCheckInHint => 'Or now, to log last night';

  @override
  String get obReadyNormal => 'Your normal takes about a week';

  @override
  String get obReadyNormalHint =>
      'Readiness compares you with yourself, from 7 nights on';

  @override
  String get obOpenToday => 'Open Today';

  @override
  String get wlSyncHintWellness =>
      'Reads sleep, heart and activity data; asks before writing anything back';

  @override
  String get wtFirstTitle => 'Your first morning is tomorrow';

  @override
  String get wtFirstBodyWatch =>
      'Wear your watch tonight. Here is what fills in, and when.';

  @override
  String get wtCheckInNow => 'Check in now';

  @override
  String get wtNoNightTitle => 'Last night isn\'t in yet';

  @override
  String wtNoNightBodyWatch(String store) {
    return 'It fills in when your watch syncs with $store.';
  }

  @override
  String get wtNoNightBodyCheckIn =>
      'Check in to log last night and get today\'s number.';

  @override
  String get wtSetupEyebrow => 'Get started';

  @override
  String get wtSetupTitle => 'Choose how Sore Today learns about your day';

  @override
  String get wtSetupBody => 'Either is enough. Both give the fullest picture.';

  @override
  String wtSetupConnect(String store) {
    return 'Connect $store';
  }

  @override
  String get wtSetupConnectHint =>
      'Sleep, heart rate, HRV and steps from your watch or phone';

  @override
  String get wtSetupCheckIn => 'Turn on the morning check-in';

  @override
  String get wtSetupCheckInHint =>
      'Three taps a day, bedtime too without a watch';

  @override
  String get wtFeelTitle => 'How do you feel this morning?';

  @override
  String get wtFeelBody => 'Three taps. The number updates.';

  @override
  String get wtFactSleep => 'Sleep';

  @override
  String wtFactSleepValue(int score, String time) {
    return '$score · $time';
  }

  @override
  String get wtFactHrv => 'HRV';

  @override
  String wtFactHrvValue(int value) {
    return '$value ms';
  }

  @override
  String get wtFactNightHr => 'Night HR';

  @override
  String wtFactNightHrValue(int value) {
    return '$value bpm';
  }

  @override
  String get wtFactRested => 'Rested';

  @override
  String get wtFactStress => 'Stress';

  @override
  String get wtLineBodySignals =>
      'Your body is signalling strain. Keep today easy and sleep early.';

  @override
  String get wtLineLow =>
      'Low readiness. A light day and an early night help most.';

  @override
  String get wtLineOverreaching =>
      'A big week behind you. Recovery is the priority today.';

  @override
  String wtLineSleepDebt(String time) {
    return 'You\'re short on sleep. Aim for bed by $time.';
  }

  @override
  String get wtLineSleepDebtNoTime =>
      'You\'re short on sleep. An early night helps most.';

  @override
  String get wtLineBouncedBack =>
      'Back to high. A good day for a harder effort.';

  @override
  String get wtTonight => 'Tonight';

  @override
  String wtInBedBy(String time) {
    return 'In bed by $time';
  }

  @override
  String wtNeedTonight(String time) {
    return '$time of sleep';
  }

  @override
  String wtTonightFor(String time) {
    return 'for $time of sleep';
  }

  @override
  String wtTonightDebt(String time) {
    return 'debt $time';
  }

  @override
  String get wtTonightNoDebt => 'no sleep debt';

  @override
  String get wtActivity => 'Activity today';

  @override
  String get wtSteps => 'Steps';

  @override
  String get wtActiveEnergy => 'Active energy';

  @override
  String get wtKcal => 'kcal';

  @override
  String wtStrainSoFar(int value) {
    return 'Strain $value';
  }

  @override
  String get wtLogActivity => 'Log an activity';

  @override
  String get wtBody => 'Body';

  @override
  String get wtSoreness => 'Soreness';

  @override
  String get wtYourCheckIn => 'your check-in';

  @override
  String get wtBodyWeight => 'Body weight';

  @override
  String get wtNoWeight => 'No weigh-in yet';

  @override
  String get wtWeek => 'This week';

  @override
  String get wtWeekKey => 'Dot: Readiness · number: hours asleep';

  @override
  String get wtConnectTitle => 'Measured sleep and heart data';

  @override
  String wtConnectBody(String store) {
    return 'Connect $store to add sleep stages, HRV and steps from your watch or phone.';
  }

  @override
  String get wtConnect => 'Connect';

  @override
  String get wtNotNow => 'Not now';

  @override
  String get wtOpenTitle => 'A workout is still open';

  @override
  String wtOpenBody(String name) {
    return '$name is in progress. End it to save it to your history; workouts stay hidden in Wellness focus.';
  }

  @override
  String get wtTrackLive => 'Track it live in Workouts focus';

  @override
  String get wtTonightSetting => 'Tonight';

  @override
  String get wtTonightSettingHint => 'Your bedtime and sleep debt for tonight';

  @override
  String get wtActivitySetting => 'Activity today';

  @override
  String get wtActivitySettingHint =>
      'Steps, active energy and today\'s sessions';

  @override
  String get wtrOverline => 'Trends and history';

  @override
  String wtrAverageDays(int days) {
    return '$days-day average';
  }

  @override
  String wtrAverageMonths(int months) {
    return '$months-month average';
  }

  @override
  String wtrNormal(int low, int high) {
    return 'normal $low–$high';
  }

  @override
  String get wtrNoneInRange => 'No days in this range';

  @override
  String get wtrOneDay => 'The line starts with a second day';

  @override
  String get wtrSleepScore => 'Sleep score';

  @override
  String wtrActiveDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count active days',
      one: '1 active day',
      zero: 'No training',
    );
    return '$_temp0';
  }

  @override
  String get wtrSleepTiming => 'Sleep timing';

  @override
  String get wtrSleepTimingDetail => 'bedtime to wake time';

  @override
  String wtrAsleepAgainst(String asleep, String needed) {
    return '$asleep asleep · $needed needed';
  }

  @override
  String get wtrNoNights => 'No nights in this range';

  @override
  String wtrBedtimeSpread(int minutes) {
    return 'Bedtime ±$minutes min';
  }

  @override
  String wtrWakeSpread(int minutes) {
    return 'Wake ±$minutes min';
  }

  @override
  String wtrBankShort(String time) {
    return 'Bank $time short';
  }

  @override
  String wtrBankAhead(String time) {
    return 'Bank $time ahead';
  }

  @override
  String get wtrBankEven => 'Bank even';

  @override
  String get wtrCheckIn => 'Check-in';

  @override
  String get wtrCheckInDetail => '1 = low · 5 = high';

  @override
  String get wtrBodyNote => 'Weight, measurements, photos';

  @override
  String get wtrLatest => 'latest';

  @override
  String get wtrDays => 'Days';

  @override
  String wtrDayScores(String readiness, String sleep) {
    return 'R $readiness · S $sleep';
  }

  @override
  String wtrDayScoresSpoken(String readiness, String sleep) {
    return 'Readiness $readiness, Sleep $sleep';
  }

  @override
  String get wtrCheckedIn => 'Checked in';

  @override
  String get wtrNoCheckIn => 'No check-in';

  @override
  String wtrShowAll(int count) {
    return 'Show all $count';
  }

  @override
  String get wtrDaySubtitle => 'A day from the history';

  @override
  String get wtrActivity => 'Activity';

  @override
  String wtrSteps(String steps) {
    return '$steps steps';
  }

  @override
  String wtrKcal(String kcal) {
    return '$kcal kcal';
  }

  @override
  String coachManagesPlan(String coach) {
    return '$coach manages your plan';
  }

  @override
  String get coachManagesPlanBody =>
      'Your coach changes your programs, routines and planned sessions. You log workouts and move through the program as usual.';

  @override
  String get coachPlanReadOnly => 'Only your coach can change this';

  @override
  String coachChangeNotKept(String coach) {
    return 'Change not kept: $coach manages your plan';
  }

  @override
  String get coachChangeNotKeptNoName =>
      'Change not kept: your coach manages your plan';

  @override
  String get obServerTitle => 'Where your data lives';

  @override
  String get obServerHint => 'You can change this later in Settings, Account.';

  @override
  String get serverDeviceOnly => 'This device only';

  @override
  String get serverDeviceOnlyHint =>
      'No account. Your training stays on this phone; a backup file keeps it safe.';

  @override
  String get serverDefault => 'Sore Today server';

  @override
  String get serverDefaultHint =>
      'Sync across devices, the web portal, MCP and the API. You sign in next.';

  @override
  String get serverOther => 'Another server';

  @override
  String get serverOtherHint =>
      'A Sore Today server someone else runs. You enter its address.';

  @override
  String serverOtherCurrent(String name, String host) {
    return '$name · $host';
  }

  @override
  String get serverAddressTitle => 'Server address';

  @override
  String get serverAddressBody =>
      'The address of the server\'s API, as its operator gave it to you.';

  @override
  String get serverAddressHint => 'soretoday.example.com';

  @override
  String get serverAddressCheck => 'Check server';

  @override
  String serverConfirmTitle(String name) {
    return 'Connect to $name?';
  }

  @override
  String serverConfirmBody(String host) {
    return '$host will hold your account and the training you sync. You sign in there next.';
  }

  @override
  String get serverConfirm => 'Connect';

  @override
  String get serverBack => 'Back';

  @override
  String get serverProblemEmpty => 'Enter the server\'s address.';

  @override
  String get serverProblemInvalid => 'This is not a server address.';

  @override
  String get serverProblemInsecure =>
      'This server does not use https. Only secure servers can be added.';

  @override
  String get serverProblemUnreachable =>
      'No Sore Today server answered at this address.';

  @override
  String get serverProblemTooNew =>
      'This server needs a newer version of the app. Update Sore Today and try again.';

  @override
  String get serverProblemTooOld =>
      'This server runs a version of Sore Today this app no longer supports.';

  @override
  String get serverProblemNoSignIn =>
      'This server does not let the app sign in.';

  @override
  String serverSwitchTitle(String name) {
    return 'Leave $name?';
  }

  @override
  String serverSwitchBody(String name) {
    return 'You are signed out of $name. Your training stays on this phone and goes to the new place once you sign in there.';
  }

  @override
  String serverSwitchToDeviceBody(String name) {
    return 'You are signed out of $name. Your training stays on this phone, and nothing more is synced. What $name already holds stays there.';
  }

  @override
  String get serverSwitch => 'Switch';

  @override
  String serverSignInTitle(String name) {
    return 'Sign in to $name';
  }

  @override
  String get serverSignInBody =>
      'Your training on this phone goes up once you are in.';

  @override
  String get serverSignInLater => 'Not now';

  @override
  String get accountServerTitle => 'Where your data lives';

  @override
  String get serverPageIntro =>
      'One place at a time. Switching signs you out of the old server; your training stays on this phone.';

  @override
  String get accountSyncNotAllowed =>
      'This account does not sync to this server. Your training stays on this phone.';

  @override
  String accountNotAllowedOpen(String name) {
    return 'Open the account page of $name';
  }

  @override
  String get shareLinkProgram => 'Link to program';

  @override
  String get shareLinkRoutines => 'Link to routines';

  @override
  String get shareMyLinks => 'My links';

  @override
  String get sharePasteLink => 'Open a link';

  @override
  String linkSheetTitle(String name) {
    return 'Link to “$name”';
  }

  @override
  String get linkMaking => 'Making the link…';

  @override
  String get linkCopy => 'Copy';

  @override
  String get linkCopied => 'Link copied';

  @override
  String get linkShare => 'Share link';

  @override
  String get linkListed => 'List in the public library';

  @override
  String get linkListedOn => 'Anyone can find it in the library.';

  @override
  String get linkListedOff => 'Only people with the link can open it.';

  @override
  String linkSnapshot(String date) {
    return 'Shows the plan as it was on $date';
  }

  @override
  String get linkRefresh => 'Refresh';

  @override
  String get linkRefreshed => 'The link shows the plan as it is now';

  @override
  String get linkRevoke => 'Revoke link';

  @override
  String linkRevokeTitle(String name) {
    return 'Revoke the link to “$name”?';
  }

  @override
  String get linkRevokeBody =>
      'The page stops working for everyone who has the link. Plans already added stay where they are.';

  @override
  String get linkRevoked => 'Link revoked';

  @override
  String get linkNeedsAccount =>
      'Links live on a server. Sign in to an account to make one, or share the plan as a file.';

  @override
  String get linkNotAllowed =>
      'This account may not publish on this server. You can still share the plan as a file.';

  @override
  String get linkShareFile => 'Share as a file';

  @override
  String get linkFailed =>
      'The link could not be made. Check your connection and try again.';

  @override
  String get linkNotOnServer =>
      'This plan is not on the server yet. Wait until it syncs and try again.';

  @override
  String get linkQrLabel => 'QR code of the link';

  @override
  String get myLinksIntro =>
      'Public links to your plans. Anyone with a link can open its page and add the plan.';

  @override
  String get myLinksEmpty => 'No links yet';

  @override
  String get myLinksListed => 'In the library';

  @override
  String get myLinksLinkOnly => 'Link only';

  @override
  String get myLinksFailed => 'Your links could not be loaded.';

  @override
  String get pasteLinkTitle => 'Open a shared plan';

  @override
  String get pasteLinkBody =>
      'Paste the link someone sent you. It works for a plan on any Sore Today server.';

  @override
  String get pasteLinkHint => 'https://…/p/…';

  @override
  String get pasteLinkPaste => 'Paste';

  @override
  String get pasteLinkOpen => 'Open';

  @override
  String get pasteLinkInvalid => 'This is not a link to a shared plan.';

  @override
  String get sharedPlanTitle => 'Shared plan';

  @override
  String sharedPlanBy(String author) {
    return 'By $author';
  }

  @override
  String sharedPlanWeeks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count weeks',
      one: '1 week',
    );
    return '$_temp0';
  }

  @override
  String get sharedPlanAdd => 'Add to my plans';

  @override
  String get sharedPlanAddBody =>
      'A copy is added next to your plans. A routine or program you added from this link before is updated.';

  @override
  String get sharedPlanManaged =>
      'Your coach manages your plan, so they add plans to it. Send them this link.';

  @override
  String get sharedPlanGone =>
      'This link no longer works. Its owner took it down, or the address is mistyped.';

  @override
  String get sharedPlanUnreachable =>
      'The plan could not be loaded. Check your connection and try again.';

  @override
  String get sharedPlanUnsupported =>
      'This plan needs a newer version of the app.';

  @override
  String get sharedPlanRetry => 'Try again';

  @override
  String get sharedPlanReport => 'Report this plan';

  @override
  String sharedPlanReportByHand(String address) {
    return 'No mail app here. Write to $address';
  }

  @override
  String get myLinksProgram => 'Program';

  @override
  String get myLinksRoutines => 'Routines';

  @override
  String get linkWhoSees => 'Who can open it';

  @override
  String dayNoteFrom(String coach) {
    return 'Note from $coach';
  }

  @override
  String get dayNoteFromCoach => 'Note from your coach';

  @override
  String get dayNoteMarkRead => 'Mark as read';

  @override
  String get dayNoteRead => 'Read';

  @override
  String get coachModeTitle => 'I\'m a coach';

  @override
  String get coachModeHint =>
      'Shows your clients here, with their plans, notifications and invite links';

  @override
  String coachModeOnWithClients(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'On while you coach $count clients',
      one: 'On while you coach 1 client',
    );
    return '$_temp0';
  }

  @override
  String get coachPageTitle => 'Your coach';

  @override
  String get coachPageRow => 'Coach';

  @override
  String coachSince(String date) {
    return 'Your coach since $date';
  }

  @override
  String get coachTodayNote => 'Today';

  @override
  String get coachNoNoteToday => 'No note for today.';

  @override
  String get coachEnd => 'End coaching';

  @override
  String coachEndTitle(String coach) {
    return 'End coaching with $coach?';
  }

  @override
  String get coachEndBody =>
      'Your coach loses access to your training and is told. Your plan and workouts stay as they are.';

  @override
  String get coachEnded => 'Coaching ended';

  @override
  String get coachEndFailed =>
      'Could not end coaching. Check the connection and try again.';

  @override
  String get inviteTitle => 'Coaching invite';

  @override
  String inviteFrom(String coach) {
    return '$coach wants to coach you';
  }

  @override
  String get inviteBody =>
      'Your coach plans your workouts and sees your training and body weight. Sleep, readiness, check-ins and body measurements stay private to you.';

  @override
  String get inviteAccept => 'Accept';

  @override
  String inviteAccepted(String coach) {
    return '$coach is now your coach';
  }

  @override
  String get inviteInvalid =>
      'This invite is no longer valid. Ask your coach for a new link.';

  @override
  String get inviteNeedsAccount =>
      'Sign in to your account in Settings to accept the invite.';

  @override
  String get inviteOwn => 'This is your own invite link.';

  @override
  String programStartsOn(String date) {
    return 'Starts $date';
  }

  @override
  String get programNotStarted => 'Program not started yet';

  @override
  String get startProgramNow => 'Start now';

  @override
  String get startProgramNowHint => 'Begin it today instead';

  @override
  String linkChooseButton(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Link $count routines',
      one: 'Link 1 routine',
      zero: 'Choose routines',
    );
    return '$_temp0';
  }

  @override
  String myLinksCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count links',
      one: '1 link',
      zero: 'Links',
    );
    return '$_temp0';
  }

  @override
  String get settingsAboutSource => 'Source code';

  @override
  String settingsAboutSourceHint(String address) {
    return 'AGPL-3.0 · $address';
  }

  @override
  String liveRecordNotice(String exercise, String weight) {
    return 'New record · $exercise · $weight';
  }

  @override
  String get liveRecordExercise => 'this exercise';

  @override
  String get liveRecordMedal => 'Personal record';

  @override
  String get exRepRecords => 'Rep records';

  @override
  String get exRepRecordsHint =>
      'The heaviest weight done for each number of reps. A set counts for its reps and every lower count.';

  @override
  String exRepRecordFrom(int reps) {
    return 'from $reps reps';
  }

  @override
  String get histDoAgain => 'Do again';

  @override
  String get workoutNoteAdd => 'Add a note on this workout';

  @override
  String get workoutNoteTitle => 'Workout note';

  @override
  String get workoutNoteHint => 'How it went, what to change next time';

  @override
  String get workoutNoteSave => 'Save note';

  @override
  String get rtRoutineNote => 'Routine note';

  @override
  String get rtRoutineNoteHint =>
      'Shown at the top of every workout of this routine';

  @override
  String get coachClientsRow => 'Clients';

  @override
  String coachClientsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count clients',
      one: '1 client',
      zero: 'No clients yet',
    );
    return '$_temp0';
  }

  @override
  String get coachClientsTitle => 'Clients';

  @override
  String get coachClientsEmpty =>
      'No clients yet. Send an invite link from Coaching on the web.';

  @override
  String get coachOffline =>
      'Needs a connection. Showing what was loaded last.';

  @override
  String get coachOfflineEmpty =>
      'Needs a connection. Your clients load from your account\'s server.';

  @override
  String get coachActivity => 'Activity';

  @override
  String get coachActivityEmpty => 'Nothing in the last 14 days.';

  @override
  String coachFeedFinished(String client, String title) {
    return '$client finished $title';
  }

  @override
  String coachFeedMissed(String client, String title) {
    return '$client missed $title';
  }

  @override
  String get coachFeedMissedSession => 'a planned session';

  @override
  String coachRecords(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count records',
      one: '1 record',
    );
    return '$_temp0';
  }

  @override
  String coachLastWorkout(String title, String when) {
    return 'Last: $title, $when';
  }

  @override
  String get coachNoWorkoutYet => 'No workout yet';

  @override
  String coachWeekDone(int done, int planned) {
    return '$done of $planned done this week';
  }

  @override
  String coachWeekDoneUnplanned(int done) {
    String _temp0 = intl.Intl.pluralLogic(
      done,
      locale: localeName,
      other: '$done workouts this week',
      one: '1 workout this week',
      zero: 'Nothing done this week',
    );
    return '$_temp0';
  }

  @override
  String coachProgramWeek(String name, int week, int weeks) {
    return '$name · week $week of $weeks';
  }

  @override
  String coachProgramWeekOpen(String name, int week) {
    return '$name · week $week';
  }

  @override
  String get coachProgramPaused => 'Paused';

  @override
  String get coachProgramEndsSoon => 'Ends soon';

  @override
  String get coachNoProgram => 'No program running';

  @override
  String get clientThisWeek => 'This week';

  @override
  String get clientRecentWorkouts => 'Recent workouts';

  @override
  String get clientNoRecentWorkouts =>
      'No finished workouts in the last five weeks.';

  @override
  String get clientWorkoutOpen => 'Not finished';

  @override
  String get clientDayMissed => 'Missed';

  @override
  String get clientNoteUnread => 'Not read yet';

  @override
  String get clientAddDayNote => 'Add note';

  @override
  String get clientPrivateNotes => 'Private notes';

  @override
  String get clientPrivateNotesHint => 'Only you see these.';

  @override
  String get clientAddPrivateNote => 'Add a private note';

  @override
  String get clientNoPrivateNotes => 'No private notes yet.';

  @override
  String dayNoteEditorTitle(String day) {
    return 'Note for $day';
  }

  @override
  String dayNoteEditorHint(String client) {
    return 'What should $client know for this day?';
  }

  @override
  String get dayNoteDelete => 'Delete note';

  @override
  String get privateNoteEditorTitle => 'Private note';

  @override
  String get privateNoteEditorHint => 'Only you see this note';

  @override
  String get privateNoteDelete => 'Delete note';

  @override
  String get coachSaveFailed =>
      'Not saved. Check the connection and try again.';

  @override
  String get clientEnd => 'End coaching';

  @override
  String clientEndTitle(String name) {
    return 'End coaching $name?';
  }

  @override
  String get clientEndBody =>
      'Their plan and training stay theirs. You no longer see them or change their plan, and they are told.';

  @override
  String clientEnded(String name) {
    return 'You no longer coach $name';
  }

  @override
  String get clientWorkout => 'Workout';

  @override
  String get clientExercise => 'Exercise';

  @override
  String get clientExerciseSkipped => 'Skipped';

  @override
  String clientExercises(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count exercises',
      one: '1 exercise',
      zero: 'No exercises',
    );
    return '$_temp0';
  }

  @override
  String get clientNoExercises => 'No exercises';

  @override
  String get clientNoSets => 'No sets logged';

  @override
  String clientSets(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count sets',
      one: '1 set',
      zero: 'No sets',
    );
    return '$_temp0';
  }

  @override
  String clientWorkSets(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count work sets',
      one: '1 work set',
    );
    return '$_temp0';
  }

  @override
  String clientSetRir(String rir) {
    return 'RIR $rir';
  }

  @override
  String get clientRecordHeaviest => 'Heaviest weight';

  @override
  String get clientRecordOneRepMax => 'Best estimated 1RM';

  @override
  String get clientRecordReps => 'Most reps';

  @override
  String get clientRecordVolume => 'Best session volume';

  @override
  String get clientRecordTime => 'Longest time';

  @override
  String get clientRecordDistance => 'Longest distance';

  @override
  String get clientMonth => 'Month';

  @override
  String get clientMonthBack => 'Previous month';

  @override
  String get clientMonthNext => 'Next month';

  @override
  String get clientLegendDone => 'Done';

  @override
  String get clientLegendNote => 'Note';

  @override
  String get clientPlanSession => 'Plan a session';

  @override
  String get clientPlanTitle => 'Plan';

  @override
  String clientPlanOf(String name) {
    return '$name\'s plan';
  }

  @override
  String get clientPlanLoading => 'Programs and routines';

  @override
  String clientPlanCounts(int programs, int routines) {
    String _temp0 = intl.Intl.pluralLogic(
      programs,
      locale: localeName,
      other: '$programs programs',
      one: '1 program',
      zero: 'No programs',
    );
    String _temp1 = intl.Intl.pluralLogic(
      routines,
      locale: localeName,
      other: '$routines routines',
      one: '1 routine',
      zero: 'no routines',
    );
    return '$_temp0 · $_temp1';
  }

  @override
  String clientFollowing(String program) {
    return 'Following $program';
  }

  @override
  String get clientFollowingNow => 'Following now';

  @override
  String get clientPrograms => 'Programs';

  @override
  String get clientRoutines => 'Routines';

  @override
  String get clientNoPrograms => 'No programs';

  @override
  String get clientNoRoutines => 'No routines';

  @override
  String get clientFolderEmpty => 'No routines in this folder';

  @override
  String clientProgramShape(int weeks, int days) {
    String _temp0 = intl.Intl.pluralLogic(
      weeks,
      locale: localeName,
      other: '$weeks weeks',
      one: '1 week',
      zero: 'No weeks set',
    );
    String _temp1 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days days',
      one: '1 day',
    );
    return '$_temp0 · $_temp1';
  }

  @override
  String get clientPlanEditHint =>
      'To change what a program or routine holds, edit your own copy and give it again. The client\'s copy is updated, not doubled.';

  @override
  String get clientRemove => 'Remove from plan';

  @override
  String clientRemoveTitle(String name) {
    return 'Remove $name?';
  }

  @override
  String get clientRemoveBody =>
      'It leaves the client\'s plan. Their workouts done from it stay.';

  @override
  String clientRemoved(String name) {
    return '$name removed';
  }

  @override
  String get clientRunTitle => 'Program';

  @override
  String clientRunCycle(int cycle) {
    return 'Cycle $cycle';
  }

  @override
  String clientRunStarted(String day) {
    return 'started $day';
  }

  @override
  String clientRunStarts(String day) {
    return 'starts $day';
  }

  @override
  String get clientRunPaused => 'paused';

  @override
  String get clientRunPause => 'Pause';

  @override
  String get clientRunResume => 'Resume';

  @override
  String get clientRunStop => 'Stop';

  @override
  String get clientRunPausedDone => 'Program paused';

  @override
  String get clientRunResumed => 'Program resumed';

  @override
  String get clientRunStopped => 'Program stopped';

  @override
  String get clientRunStartTitle => 'Start a program';

  @override
  String get clientRunSwitchTitle => 'Switch to another program';

  @override
  String get clientRunProgram => 'Program';

  @override
  String get clientRunStartsOn => 'Starts on';

  @override
  String get clientRunRestart => 'From week 1';

  @override
  String get clientRunStart => 'Start';

  @override
  String get clientRunSwitch => 'Switch';

  @override
  String get clientRunStartedDone => 'Program started';

  @override
  String get coachAccept => 'Accept';

  @override
  String get coachDecline => 'Decline';

  @override
  String get coachAccepted => 'Request accepted';

  @override
  String get coachDeclined => 'Request declined';

  @override
  String get coachWithdraw => 'Withdraw';

  @override
  String get coachWithdrawn => 'Request withdrawn';

  @override
  String get coachRequestsIncoming => 'Requests to you';

  @override
  String get coachRequestsSent => 'Requests you sent';

  @override
  String coachRequestFrom(String coach) {
    return '$coach wants to coach you';
  }

  @override
  String coachRequestTo(String client) {
    return 'Waiting for $client to answer';
  }

  @override
  String get coachRequestExists =>
      'A request or link with this member exists already';

  @override
  String get coachRequestGone => 'This request was already answered';

  @override
  String get coachCycle => 'You coach this person already';

  @override
  String get coachMemberNotFound => 'No member has that ID';

  @override
  String get coachMemberInvalid => 'That is not a member ID';

  @override
  String get coachMemberSelf => 'That is your own member ID';

  @override
  String get coachMemberHasCoach => 'This member has a coach already';

  @override
  String get coachOfflineChange => 'Needs a connection. Nothing was changed.';

  @override
  String get coachGivePlan => 'Give a plan';

  @override
  String get coachInvite => 'Invite';

  @override
  String get coachInviteLink => 'Invite link';

  @override
  String get coachInviteLinkHint =>
      'Show the QR code or send the link. Whoever opens it while signed in becomes your client after confirming.';

  @override
  String get coachInviteMake => 'Make an invite link';

  @override
  String get coachInvitesOpen => 'Open links';

  @override
  String coachInviteDates(String made, String ends) {
    return 'Made $made · ends $ends';
  }

  @override
  String get coachInviteRevoke => 'Revoke';

  @override
  String get coachInviteRevoked => 'Link revoked';

  @override
  String get coachInviteMember => 'By member ID';

  @override
  String get coachInviteMemberHint =>
      'Ask the lifter for the member ID in their Profile. They answer the request in the app or on the web.';

  @override
  String get coachInviteSend => 'Send request';

  @override
  String get coachInviteSent => 'Request sent';

  @override
  String get coachInviteSheetTitle => 'Your invite link';

  @override
  String coachInviteSheetBody(String day) {
    return 'Works once, until $day.';
  }

  @override
  String get coachInviteQr => 'QR code of the invite link';

  @override
  String get coachNotifications => 'Notifications';

  @override
  String get coachNotificationsEmpty => 'Nothing yet';

  @override
  String get coachReadAll => 'Mark all read';

  @override
  String coachUnread(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count unread',
      one: '1 unread',
    );
    return '$_temp0';
  }

  @override
  String get coachSomeone => 'Someone';

  @override
  String coachNoteRequest(String who) {
    return '$who sent you a coaching request';
  }

  @override
  String coachNoteJoined(String who) {
    return '$who joined as your client';
  }

  @override
  String coachNoteDeclined(String who) {
    return '$who declined your coaching request';
  }

  @override
  String coachNoteCoachEnded(String who) {
    return '$who ended the coaching link';
  }

  @override
  String coachNoteLeft(String who) {
    return '$who left the coaching link';
  }

  @override
  String coachNoteFinished(String who, String title) {
    return '$who finished $title';
  }

  @override
  String coachNoteFinishedRecords(String who, String title, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count records',
      one: '1 record',
    );
    return '$who finished $title with $_temp0';
  }

  @override
  String get coachNoteAWorkout => 'a workout';

  @override
  String get coachNoteOther => 'Coaching update';

  @override
  String coachPlannedOn(String day) {
    return 'Planned $day';
  }

  @override
  String get giveWhat => 'What';

  @override
  String get giveTo => 'To';

  @override
  String get giveProgram => 'Program';

  @override
  String get giveRoutines => 'Routines';

  @override
  String get giveFolder => 'Folder';

  @override
  String get giveNoPrograms => 'You have no programs of your own yet';

  @override
  String get giveNoRoutines => 'You have no routines yet';

  @override
  String get giveNoFolders => 'You have no folders yet';

  @override
  String get giveAgainHint =>
      'Each client gets their own copy. Giving the same again updates it.';

  @override
  String giveToClients(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Give to $count clients',
      one: 'Give to 1 client',
      zero: 'Choose clients',
    );
    return '$_temp0';
  }

  @override
  String giveDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Given to $count clients',
      one: 'Given to 1 client',
    );
    return '$_temp0';
  }

  @override
  String givePrograms(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count programs',
      one: '1 program',
    );
    return '$_temp0';
  }

  @override
  String giveRoutinesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count routines',
      one: '1 routine',
    );
    return '$_temp0';
  }

  @override
  String giveFolders(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count folders',
      one: '1 folder',
    );
    return '$_temp0';
  }

  @override
  String get giveClose => 'Done';

  @override
  String plannedSheetTitle(String day) {
    return 'Plan for $day';
  }

  @override
  String get plannedStrength => 'Strength';

  @override
  String get plannedCardio => 'Cardio';

  @override
  String get plannedRoutine => 'Routine';

  @override
  String get plannedNoRoutines =>
      'The client has no routines. Give one, or name the session below.';

  @override
  String get plannedCardioType => 'Type';

  @override
  String get plannedTitle => 'Title';

  @override
  String get plannedMinutes => 'Minutes';

  @override
  String get plannedRemove => 'Remove session';

  @override
  String get plannedRemoveTitle => 'Remove this session?';

  @override
  String get plannedRemoveBody =>
      'It leaves the client\'s week. Workouts already done from it stay.';

  @override
  String get plannedRemoved => 'Session removed';

  @override
  String get plannedSaved => 'Session saved';

  @override
  String skipLeftoverTitleOne(String unit, String day, int week) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'Cycle',
      'other': 'Week',
    });
    return '$_temp0 $week has $day left';
  }

  @override
  String skipLeftoverTitleMany(String unit, int week, int count) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'Cycle',
      'other': 'Week',
    });
    return '$_temp0 $week has $count days left';
  }

  @override
  String skipLeftoverBody(String unit, String days, int next) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'cycle',
      'other': 'week',
    });
    return 'A new week has started. Do $days now, or start $_temp0 $next.';
  }

  @override
  String skipLeftoverBodyEnd(String days) {
    return 'A new week has started. Do $days now, or finish the program here.';
  }

  @override
  String skipLeftoverDo(String day) {
    return 'Do $day';
  }

  @override
  String skipLeftoverStart(String unit, int week) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'cycle',
      'other': 'week',
    });
    return 'Start $_temp0 $week';
  }

  @override
  String get skipLeftoverFinish => 'Finish the program';

  @override
  String get skipLeftoverLater => 'Later';

  @override
  String skipNoticeNext(String unit, String days, String day, int week) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'Cycle',
      'other': 'Week',
    });
    return '$days skipped. Next: $_temp0 $week · $day';
  }

  @override
  String skipNoticeEnd(String days) {
    return '$days skipped. The program is done.';
  }

  @override
  String skipNoticeAutoNext(String unit, String days, String day, int week) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'Cycle',
      'other': 'Week',
    });
    return 'A new week started: $days skipped. Next: $_temp0 $week · $day';
  }

  @override
  String skipNoticeAutoEnd(String days) {
    return 'A new week started: $days skipped. The program is done.';
  }

  @override
  String skipNoticeCarriedOn(String unit, String day, int week) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'Cycle',
      'other': 'Week',
    });
    return '$_temp0 $week goes on with $day.';
  }

  @override
  String get skipButton => 'Skip';

  @override
  String skipSheetTitle(String day) {
    return 'Skip $day?';
  }

  @override
  String get skipThisDay => 'Skip this day';

  @override
  String skipRestOfWeek(String unit, int week) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'cycle',
      'other': 'week',
    });
    return 'Skip the rest of $_temp0 $week';
  }

  @override
  String skipNextIs(String unit, String day, int week) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'Cycle',
      'other': 'Week',
    });
    return 'Next: $_temp0 $week · $day';
  }

  @override
  String get skipEndsProgram => 'That ends the program';

  @override
  String get skipDoAnyway => 'Do it anyway';

  @override
  String get daySkipped => 'Skipped';

  @override
  String skipAnywayNotice(String day) {
    return '$day is up next again.';
  }

  @override
  String skipWeekSkipped(int count) {
    return '$count skipped';
  }

  @override
  String get settingsWeekLeftover => 'When a week ends with days left';

  @override
  String get settingsWeekLeftoverAsk => 'Ask me';

  @override
  String get settingsWeekLeftoverAskHint =>
      'Today asks whether to do the days left or start the next week.';

  @override
  String get settingsWeekLeftoverCarryOn => 'Carry on';

  @override
  String get settingsWeekLeftoverCarryOnHint =>
      'Carry on where you left off: the days left come first, whatever the calendar says.';

  @override
  String get settingsWeekLeftoverNextWeek => 'Next week';

  @override
  String get settingsWeekLeftoverNextWeekHint =>
      'Start the next week: the days left are skipped once a new week begins.';

  @override
  String coachProgramStarts(String name, String day) {
    return '$name · starts $day';
  }

  @override
  String coachFeedSkipped(String name, int week, String day, String program) {
    return '$name skipped Week $week · $day of $program';
  }

  @override
  String cardioPlanZone(String amount, int zone) {
    return '$amount zone $zone';
  }

  @override
  String cardioPlanZones(String amount, int from, int to) {
    return '$amount zones $from–$to';
  }

  @override
  String cardioBlocksDone(int done, int total) {
    return '$done of $total blocks';
  }

  @override
  String cardioBlocksShort(int done, int total) {
    return '$done/$total blocks';
  }

  @override
  String cardioRoundsDone(int done, int total) {
    return '$done of $total rounds';
  }

  @override
  String cardioTimeOf(String done, String total) {
    return '$done of $total';
  }

  @override
  String get summaryIntervals => 'Intervals';

  @override
  String get summaryBlocks => 'Blocks';

  @override
  String get summaryAvgHeart => 'Avg heart rate';

  @override
  String get phaseNotRun => 'Not run';

  @override
  String phaseEditTitle(String phase, String planned) {
    return '$phase · planned $planned';
  }

  @override
  String get phaseHeartField => 'bpm';

  @override
  String get phaseSave => 'Save';

  @override
  String cardioBlockOf(int block, int blocks) {
    return 'Block $block of $blocks';
  }

  @override
  String get cardioEndSession => 'End session';

  @override
  String get cardioSkipSession => 'Skip session';

  @override
  String cardioIntervalsDone(int done, int total) {
    return 'Intervals · $done of $total rounds';
  }

  @override
  String get phaseClear => 'Clear';

  @override
  String get settingsLanguage => 'Language';

  @override
  String get settingsLanguagePhone => 'Same as phone';

  @override
  String get obLanguageTitle => 'Which language do you want?';

  @override
  String get obLanguageHint => 'You can change it later in Profile.';

  @override
  String get unitKg => 'kg';

  @override
  String get unitLb => 'lb';

  @override
  String get unitKm => 'km';

  @override
  String get unitMi => 'mi';

  @override
  String unitMeters(String count) {
    return '$count m';
  }

  @override
  String listAnd(String first, String last) {
    return '$first and $last';
  }

  @override
  String heartRateBelow(String bpm) {
    return '<$bpm bpm';
  }

  @override
  String heartRateFrom(String bpm) {
    return '$bpm+ bpm';
  }

  @override
  String get heartRateStrap => 'Strap';

  @override
  String get bandYellow => 'Yellow';

  @override
  String get bandOrange => 'Orange';

  @override
  String get bandRed => 'Red';

  @override
  String get bandPink => 'Pink';

  @override
  String get bandPurple => 'Purple';

  @override
  String get bandBlue => 'Blue';

  @override
  String get bandGreen => 'Green';

  @override
  String get bandBrown => 'Brown';

  @override
  String get bandBlack => 'Black';

  @override
  String get bandGrey => 'Grey';

  @override
  String get bandOther => 'Band';

  @override
  String get eqDumbbell => 'Dumbbells';

  @override
  String get eqAdjustableDumbbells => 'Adjustable dumbbells';

  @override
  String get eqDumbbellHandles => 'Loadable dumbbell handles';

  @override
  String get eqBarbell => 'Barbell';

  @override
  String get eqEzBar => 'EZ curl bar';

  @override
  String get eqTrapBar => 'Trap bar';

  @override
  String get eqSafetySquatBar => 'Safety squat bar';

  @override
  String get eqFixedBarbells => 'Fixed-weight barbells';

  @override
  String get eqWeightPlates => 'Weight plates';

  @override
  String get eqKettlebell => 'Kettlebells';

  @override
  String get eqMedicineBall => 'Medicine ball';

  @override
  String get eqSlamBall => 'Slam ball';

  @override
  String get eqSandbag => 'Sandbag';

  @override
  String get eqWeightVest => 'Weight vest';

  @override
  String get eqDipBelt => 'Dip belt';

  @override
  String get eqAnkleWeights => 'Ankle weights';

  @override
  String get eqFlatBench => 'Flat bench';

  @override
  String get eqAdjustableBench => 'Adjustable bench';

  @override
  String get eqInclineBench => 'Incline bench';

  @override
  String get eqDeclineBench => 'Decline bench';

  @override
  String get eqBenchPressStation => 'Bench press station';

  @override
  String get eqPreacherBench => 'Preacher bench';

  @override
  String get eqSquatRack => 'Squat rack';

  @override
  String get eqPowerRack => 'Power rack';

  @override
  String get eqSmithMachine => 'Smith machine';

  @override
  String get eqPullUpBar => 'Pull-up bar';

  @override
  String get eqDipStation => 'Dip station';

  @override
  String get eqCaptainsChair => 'Captain\'s chair';

  @override
  String get eqRomanChair => 'Hyperextension bench';

  @override
  String get eqGluteHamDeveloper => 'Glute-ham developer';

  @override
  String get eqLandmine => 'Landmine';

  @override
  String get eqPlyoBox => 'Plyo box';

  @override
  String get eqStepPlatform => 'Step platform';

  @override
  String get eqDualCable => 'Dual adjustable pulley';

  @override
  String get eqCableCrossover => 'Cable crossover';

  @override
  String get eqSingleCable => 'Single cable column';

  @override
  String get eqLatPulldown => 'Lat pulldown';

  @override
  String get eqSeatedCableRow => 'Seated cable row';

  @override
  String get eqRopeAttachment => 'Rope attachment';

  @override
  String get eqStraightBarAttachment => 'Straight bar attachment';

  @override
  String get eqVBarAttachment => 'V-bar attachment';

  @override
  String get eqLatBarAttachment => 'Lat bar attachment';

  @override
  String get eqDHandles => 'D-handles';

  @override
  String get eqAnkleStrap => 'Ankle strap';

  @override
  String get eqLegPress => 'Leg press';

  @override
  String get eqHackSquat => 'Hack squat';

  @override
  String get eqPendulumSquat => 'Pendulum squat';

  @override
  String get eqBeltSquat => 'Belt squat';

  @override
  String get eqLegExtension => 'Leg extension';

  @override
  String get eqSeatedLegCurl => 'Seated leg curl';

  @override
  String get eqLyingLegCurl => 'Lying leg curl';

  @override
  String get eqStandingLegCurl => 'Standing leg curl';

  @override
  String get eqHipAbductor => 'Hip abductor';

  @override
  String get eqHipAdductor => 'Hip adductor';

  @override
  String get eqHipThrustMachine => 'Hip thrust machine';

  @override
  String get eqGluteKickback => 'Glute kickback machine';

  @override
  String get eqStandingCalfRaise => 'Standing calf raise';

  @override
  String get eqSeatedCalfRaise => 'Seated calf raise';

  @override
  String get eqChestPress => 'Chest press';

  @override
  String get eqInclineChestPress => 'Incline chest press';

  @override
  String get eqPecDeck => 'Pec deck / rear delt fly';

  @override
  String get eqShoulderPress => 'Shoulder press';

  @override
  String get eqLateralRaiseMachine => 'Lateral raise machine';

  @override
  String get eqRowMachine => 'Chest-supported row machine';

  @override
  String get eqTBarRow => 'T-bar row';

  @override
  String get eqPulldownMachine => 'Plate-loaded pulldown';

  @override
  String get eqPulloverMachine => 'Pullover machine';

  @override
  String get eqAssistedPullUp => 'Assisted pull-up / dip';

  @override
  String get eqBicepCurlMachine => 'Bicep curl machine';

  @override
  String get eqTricepsMachine => 'Triceps / dip machine';

  @override
  String get eqBackExtension => 'Back extension machine';

  @override
  String get eqReverseHyper => 'Reverse hyper';

  @override
  String get eqAbCrunchMachine => 'Ab crunch machine';

  @override
  String get eqRotaryTorso => 'Rotary torso';

  @override
  String get eqResistanceBands => 'Resistance bands';

  @override
  String get eqLoopBands => 'Loop bands';

  @override
  String get eqPullUpBands => 'Pull-up assist bands';

  @override
  String get eqSuspensionTrainer => 'Suspension trainer';

  @override
  String get eqRings => 'Gymnastic rings';

  @override
  String get eqTreadmill => 'Treadmill';

  @override
  String get eqRowingMachine => 'Rowing machine';

  @override
  String get eqStationaryBike => 'Stationary bike';

  @override
  String get eqRecumbentBike => 'Recumbent bike';

  @override
  String get eqSpinBike => 'Spin bike';

  @override
  String get eqAirBike => 'Air bike';

  @override
  String get eqElliptical => 'Elliptical';

  @override
  String get eqStairClimber => 'Stair climber';

  @override
  String get eqSkiErg => 'Ski erg';

  @override
  String get eqArmErgometer => 'Arm ergometer';

  @override
  String get eqJumpRope => 'Jump rope';

  @override
  String get eqPool => 'Swimming pool';

  @override
  String get eqAbWheel => 'Ab wheel';

  @override
  String get eqStabilityBall => 'Stability ball';

  @override
  String get eqBosu => 'BOSU ball';

  @override
  String get eqFoamRoller => 'Foam roller';

  @override
  String get eqExerciseMat => 'Exercise mat';

  @override
  String get eqSled => 'Push sled';

  @override
  String get eqBattleRopes => 'Battle ropes';

  @override
  String get eqClimbingRope => 'Climbing rope';

  @override
  String get eqStretchingStrap => 'Stretching strap';

  @override
  String get eqParallettes => 'Parallettes';

  @override
  String get eqHandGripper => 'Hand gripper';

  @override
  String get eqWristRoller => 'Wrist roller';

  @override
  String get eqTire => 'Tire';

  @override
  String get eqSledgehammer => 'Sledgehammer';

  @override
  String get permCamera =>
      'Take progress photos and photos of your own exercises. They stay on this iPhone and are never uploaded.';

  @override
  String get permPhotos =>
      'Choose progress photos and photos of your own exercises. They stay on this iPhone and are never uploaded.';

  @override
  String get permHealthRead =>
      'Read your body weight, body fat and lean mass to show their trend (kept on this iPhone), import workouts from other apps with their heart rate, and read your sleep, heart rate, heart rate variability, breathing rate, blood oxygen, wrist temperature, steps, active energy and VO2 max to score your sleep and how recovered you are. If you sign in, imported workouts sync to your account; sleep, heart and activity data only if you turn that on.';

  @override
  String get permHealthWrite =>
      'Save your finished workouts, with the route of an outing you tracked with GPS, body weight and body fat in Apple Health.';

  @override
  String get permLocation =>
      'Measure the distance and draw the route of a run, walk, ride or hike you choose to track with GPS. Your location is read only while that session records. The route is not sent to our server; it can be saved to Apple Health.';

  @override
  String get permLocationAlways =>
      'Sore Today never asks for your location all the time. It reads it only while an outing you chose to track with GPS records, including with the screen locked.';

  @override
  String get permBluetooth =>
      'Read the heart rate of your chest strap or armband during workouts.';

  @override
  String get permWatchHealthRead => 'Show your heart rate during a workout.';

  @override
  String get permWatchHealthWrite =>
      'Save your workouts with heart rate, calories, distance and routes in Apple Health.';

  @override
  String get permWatchLocation =>
      'Record the route, distance and pace of your outdoor runs, rides, hikes and swims.';

  @override
  String get healthPrivacyTitle => 'How Sore Today uses health data';

  @override
  String get healthPrivacyReads =>
      'It reads sleep, heart rate, resting heart rate, heart rate variability, breathing, blood oxygen, skin temperature, steps, active energy, VO2 max, body weight, body fat, lean mass and workouts of other apps, to show your readiness, recovery, body and training.';

  @override
  String get healthPrivacyWrites =>
      'It writes the workouts you finish, with their distance and route, and the body weight and body fat you log.';

  @override
  String get healthPrivacyAccount =>
      'Without an account, all of it stays on this phone. With one, workouts of other apps sync with your training, and sleep, heart and activity data only if you turn on Sync health data. Body weight, body fat and lean mass read from Health Connect never leave this phone.';

  @override
  String get healthPrivacyNever =>
      'It is never sold and never used for advertising.';

  @override
  String get healthPrivacyOpen => 'Read the privacy policy';

  @override
  String get healthPrivacyClose => 'Close';

  @override
  String get waWarmupsDone => 'Warm-ups done';

  @override
  String get waSkipSet => 'Skip set';

  @override
  String get waAddSet => 'Add a set';

  @override
  String get waChangeExercise => 'Change exercise';

  @override
  String get waSkipExercise => 'Skip exercise';

  @override
  String get waCompleteExercise => 'Complete exercise';

  @override
  String get waEffort => 'Effort';

  @override
  String get waEndWorkout => 'End workout';

  @override
  String get waNotes => 'Notes';

  @override
  String get waMoreOnIphone => 'More on iPhone';

  @override
  String get waChange => 'Change';

  @override
  String get waRepsInReserve => 'Reps in reserve';

  @override
  String get waDone => 'Done';

  @override
  String get waSaved => 'Saved';

  @override
  String waSavedKm(String km) {
    return 'Saved · $km km';
  }

  @override
  String waStartingNow(String name) {
    return '$name starting';
  }

  @override
  String waNextIn(String phase) {
    return '$phase in';
  }

  @override
  String get waAboveRange => 'Above range · ease off';

  @override
  String get waBelowRange => 'Below range · pick it up';

  @override
  String waAboveZone(String zone) {
    return 'Above zone $zone · ease off';
  }

  @override
  String waBelowZone(String zone) {
    return 'Below zone $zone · pick it up';
  }

  @override
  String get waGoalReached => 'Goal reached · keep going or end';

  @override
  String get waPausedOnIphone => 'Paused on iPhone';

  @override
  String get waResumed => 'Resumed';

  @override
  String get waPaused => 'Paused';

  @override
  String waOf(String index, String count) {
    return '$index of $count';
  }

  @override
  String get waStillGoing => 'Still going?';

  @override
  String get waNothingLogged => 'Nothing logged for a while.';

  @override
  String get waIphoneUnreachable => 'iPhone not reachable.';

  @override
  String get waKeepGoing => 'Keep going';

  @override
  String get waStopOnWatch => 'Stop on watch';

  @override
  String get waStopSavesNothing => 'Stop on watch saves nothing to Health.';

  @override
  String get waNotConnected => 'iPhone not connected';

  @override
  String get waNotConnectedKept =>
      'iPhone not connected. Sets are kept on the watch.';

  @override
  String waZone(String zone) {
    return 'Zone $zone';
  }

  @override
  String waZoneShort(String zone) {
    return 'Z$zone';
  }

  @override
  String get waInRange => 'In range';

  @override
  String get waBelow => 'Below · pick it up';

  @override
  String get waAbove => 'Above · ease off';

  @override
  String get waSuggestedSame => 'Suggested · same as last time';

  @override
  String get waSuggestedOnly => 'Suggested · no last time';

  @override
  String get waSuggested => 'Suggested';

  @override
  String get waLastTime => 'Last time';

  @override
  String get waEnteredOnPhone => 'Entered on phone';

  @override
  String get waEnteredOther => 'Other';

  @override
  String get waEnteredShowOthers =>
      'Entered on phone. Show suggested and last time';

  @override
  String get waUsePhone => 'Use what\'s on phone';

  @override
  String get waExercises => 'Exercises';

  @override
  String waLast(String values) {
    return 'Last $values';
  }

  @override
  String get waElapsed => 'Elapsed';

  @override
  String get waVolume => 'Volume';

  @override
  String get waSets => 'Sets';

  @override
  String get waHeartRate => 'Heart rate';

  @override
  String waHeartRateFrom(String source) {
    return 'Heart rate · $source';
  }

  @override
  String get waBackToSet => 'Back to the set';

  @override
  String get waReps => 'Reps';

  @override
  String get waWeight => 'Weight';

  @override
  String get waLoad => 'Load';

  @override
  String get waStopAlert => 'Turn Crown or tap to stop';

  @override
  String get waTimeInZone => 'Time in zone';

  @override
  String get waNextSegment => 'Next segment';

  @override
  String get waLeft => 'Left';

  @override
  String get waDistance => 'Distance';

  @override
  String get waPace => 'Pace';

  @override
  String get waAvgHeartRate => 'Avg heart rate';

  @override
  String get waTarget => 'Target';

  @override
  String get waPlan => 'Plan';

  @override
  String get waResume => 'Resume';

  @override
  String get waPause => 'Pause';

  @override
  String get waLockWater => 'Lock water';

  @override
  String get waZoneAlerts => 'Zone alerts';

  @override
  String get waEnd => 'End';

  @override
  String get waSkip => 'Skip';

  @override
  String waNextIs(String name) {
    return 'Next: $name';
  }

  @override
  String get waNothingNext => 'Nothing next · last set done';

  @override
  String get waStartingOnIphone => 'Starting on iPhone…';

  @override
  String get waWorkout => 'Workout';

  @override
  String get waOpenOnIphone => 'Open on iPhone';

  @override
  String get waFollow => 'Follow on watch';

  @override
  String get waStart => 'Start';

  @override
  String get waIphoneAway => 'iPhone away · syncs later';

  @override
  String get waNeedsIphone => 'Needs iPhone';

  @override
  String get waNoProgramDay => 'No program day to start.';

  @override
  String get waStartOnIphone =>
      'Start a workout on your iPhone and it opens here.';

  @override
  String get waOpenApp => 'Open Sore Today on your iPhone.';

  @override
  String get waComesFromIphone => 'The workout comes from the iPhone.';

  @override
  String get waNext => 'Next';

  @override
  String waSetCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count sets',
      one: '1 set',
    );
    return '$_temp0';
  }

  @override
  String waExerciseCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count exercises',
      one: '1 exercise',
    );
    return '$_temp0';
  }

  @override
  String waSegmentCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count segments',
      one: '1 segment',
    );
    return '$_temp0';
  }

  @override
  String get waTime => 'Time';

  @override
  String get waFinishWorkout => 'Finish workout';

  @override
  String get waDiscard => 'Discard';

  @override
  String get waFinishOffline =>
      'iPhone not connected: Finish saves to Health here; the iPhone gets it when its app opens.';

  @override
  String get waDiscardQuestion => 'Discard this workout?';

  @override
  String get waDiscardWorkout => 'Discard workout';

  @override
  String get waKeepIt => 'Keep it';

  @override
  String get waDiscardNote => 'Nothing is saved to Health or the iPhone.';

  @override
  String get waWhere => 'Where';

  @override
  String get waPool => 'Pool';

  @override
  String get waOpenWater => 'Open water';

  @override
  String get waOutdoor => 'Outdoor';

  @override
  String get waIndoor => 'Indoor';

  @override
  String get waHowDidItFeel => 'How did it feel?';

  @override
  String get waCardioDone => 'Cardio done';

  @override
  String get waCardio => 'Cardio';

  @override
  String waMinutesShort(String count) {
    return '${count}m';
  }

  @override
  String get waPhaseWarmup => 'Warm-up';

  @override
  String get waPhaseWork => 'Work';

  @override
  String get waPhaseRest => 'Rest';

  @override
  String get waPhaseCooldown => 'Cool-down';

  @override
  String get waPhaseSteady => 'Steady';

  @override
  String waWeek(String week) {
    return 'Week $week';
  }

  @override
  String waSetNumber(String index, String count) {
    return 'Set $index/$count';
  }

  @override
  String waWarmupNumber(String index, String count) {
    return 'Warm-up $index/$count';
  }

  @override
  String waWarmupNumberShort(String index, String count) {
    return 'W$index/$count';
  }

  @override
  String get waBodyweight => 'BW';

  @override
  String get waTypeSet => 'Set';

  @override
  String get waTypeWarmup => 'Warm-up';

  @override
  String get waTypeDrop => 'Drop set';

  @override
  String get waTypePartial => 'Partials';

  @override
  String get waTypeHold => 'Hold';

  @override
  String get waTypeMyoRep => 'Myo-rep';

  @override
  String get waTypeExtra => 'Extra set';

  @override
  String waSetOf(String kind, String index, String count) {
    return '$kind $index of $count';
  }

  @override
  String waBpm(String bpm) {
    return '$bpm bpm';
  }

  @override
  String waBpmUpTo(String bpm) {
    return 'Up to $bpm bpm';
  }

  @override
  String waBpmFrom(String bpm) {
    return '$bpm bpm and up';
  }

  @override
  String get waTalkFull => 'You can speak in full sentences';

  @override
  String get waTalkShort => 'You can speak in short sentences';

  @override
  String get waTalkFew => 'Only a few words at a time';

  @override
  String get waTalkNone => 'Too hard to talk';

  @override
  String waRound(String round, String rounds) {
    return 'Round $round of $rounds';
  }

  @override
  String get waToday => 'Today';

  @override
  String waTodayIs(String name) {
    return 'Today: $name';
  }

  @override
  String get waNothingPlanned => 'No workout planned';

  @override
  String get waWidgetAbout =>
      'Today\'s workout, or the set and rest of the one in progress.';

  @override
  String waRestOver(String detail) {
    return 'Rest over · $detail';
  }

  @override
  String get waNotUpdating => 'Not updating · Open the app';

  @override
  String get waSwapOriginal => 'The plan’s exercise';

  @override
  String get waSwapPlanned => 'In the plan';

  @override
  String get waSwapElsewhere => 'Other equipment';

  @override
  String get waSwapSameMuscle => 'Same muscle';
}
