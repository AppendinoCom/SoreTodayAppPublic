import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_cs.dart';
import 'app_localizations_de.dart';
import 'app_localizations_en.dart';
import 'app_localizations_es.dart';
import 'app_localizations_fr.dart';
import 'app_localizations_hi.dart';
import 'app_localizations_it.dart';
import 'app_localizations_ja.dart';
import 'app_localizations_ko.dart';
import 'app_localizations_nl.dart';
import 'app_localizations_pl.dart';
import 'app_localizations_pt.dart';
import 'app_localizations_ru.dart';
import 'app_localizations_sk.dart';
import 'app_localizations_tr.dart';
import 'app_localizations_zh.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('cs'),
    Locale('de'),
    Locale('en'),
    Locale('es'),
    Locale('fr'),
    Locale('hi'),
    Locale('it'),
    Locale('ja'),
    Locale('ko'),
    Locale('nl'),
    Locale('pl'),
    Locale('pt'),
    Locale('ru'),
    Locale('sk'),
    Locale('tr'),
    Locale('zh'),
  ];

  /// No description provided for @appName.
  ///
  /// In en, this message translates to:
  /// **'Sore Today'**
  String get appName;

  /// No description provided for @ppSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search by name'**
  String get ppSearchHint;

  /// No description provided for @ppCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{1 plan} other{{count} plans}}'**
  String ppCount(int count);

  /// No description provided for @ppShowResults.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No plan fits} one{Show 1 plan} other{Show {count} plans}}'**
  String ppShowResults(int count);

  /// No description provided for @ppType.
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get ppType;

  /// No description provided for @ppTypePrograms.
  ///
  /// In en, this message translates to:
  /// **'Programs'**
  String get ppTypePrograms;

  /// No description provided for @ppTypeOneMuscle.
  ///
  /// In en, this message translates to:
  /// **'One muscle group'**
  String get ppTypeOneMuscle;

  /// No description provided for @ppTypeRoutines.
  ///
  /// In en, this message translates to:
  /// **'Routines'**
  String get ppTypeRoutines;

  /// No description provided for @ppDays.
  ///
  /// In en, this message translates to:
  /// **'Days a week'**
  String get ppDays;

  /// No description provided for @ppDaysOf.
  ///
  /// In en, this message translates to:
  /// **'{days} days a week'**
  String ppDaysOf(String days);

  /// No description provided for @ppOr.
  ///
  /// In en, this message translates to:
  /// **'{first} or {last}'**
  String ppOr(String first, String last);

  /// No description provided for @ppFor.
  ///
  /// In en, this message translates to:
  /// **'Who it is for'**
  String get ppFor;

  /// No description provided for @ppForAnyone.
  ///
  /// In en, this message translates to:
  /// **'Anyone'**
  String get ppForAnyone;

  /// No description provided for @ppForWomen.
  ///
  /// In en, this message translates to:
  /// **'Women'**
  String get ppForWomen;

  /// No description provided for @ppForMen.
  ///
  /// In en, this message translates to:
  /// **'Men'**
  String get ppForMen;

  /// No description provided for @ppMadeForWomen.
  ///
  /// In en, this message translates to:
  /// **'For women'**
  String get ppMadeForWomen;

  /// No description provided for @ppMadeForMen.
  ///
  /// In en, this message translates to:
  /// **'For men'**
  String get ppMadeForMen;

  /// No description provided for @ppAllLevels.
  ///
  /// In en, this message translates to:
  /// **'All levels'**
  String get ppAllLevels;

  /// No description provided for @ppLevelRange.
  ///
  /// In en, this message translates to:
  /// **'{from} to {to}'**
  String ppLevelRange(String from, String to);

  /// No description provided for @ppNothingTitle.
  ///
  /// In en, this message translates to:
  /// **'No plan fits all of this'**
  String get ppNothingTitle;

  /// No description provided for @ppNothingLeaveOut.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{Leave this out:} other{Leave one of these out:}}'**
  String ppNothingLeaveOut(int count);

  /// No description provided for @ppNothingMore.
  ///
  /// In en, this message translates to:
  /// **'Try another name or fewer filters.'**
  String get ppNothingMore;

  /// No description provided for @ppInRoutines.
  ///
  /// In en, this message translates to:
  /// **'In your routines'**
  String get ppInRoutines;

  /// No description provided for @ppFolderOwned.
  ///
  /// In en, this message translates to:
  /// **'You already have routines from this folder. Adding it again makes a copy and leaves yours as they are.'**
  String get ppFolderOwned;

  /// No description provided for @ppPlanOwned.
  ///
  /// In en, this message translates to:
  /// **'You already have this. Adding it again makes a copy and leaves yours as it is.'**
  String get ppPlanOwned;

  /// No description provided for @ppAddFolder.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{Add folder with 1 routine} other{Add folder with {count} routines}}'**
  String ppAddFolder(int count);

  /// No description provided for @ppFolderLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'This folder could not be read.'**
  String get ppFolderLoadFailed;

  /// No description provided for @ppAddCopy.
  ///
  /// In en, this message translates to:
  /// **'Add another copy'**
  String get ppAddCopy;

  /// No description provided for @ppAddRoutine.
  ///
  /// In en, this message translates to:
  /// **'Add {name}'**
  String ppAddRoutine(String name);

  /// No description provided for @bpDaysPerWeek.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{1 day a week} other{{count} days a week}}'**
  String bpDaysPerWeek(int count);

  /// Days a week of a program whose weeks differ, e.g. 5–6 days a week.
  ///
  /// In en, this message translates to:
  /// **'{fewest}–{most} days a week'**
  String bpDaysPerWeekRange(int fewest, int most);

  /// No description provided for @bpOwned.
  ///
  /// In en, this message translates to:
  /// **'In your programs'**
  String get bpOwned;

  /// No description provided for @bpOwnedNote.
  ///
  /// In en, this message translates to:
  /// **'You already have this program. Your copy keeps your weeks, cycles and workouts.'**
  String get bpOwnedNote;

  /// No description provided for @bpStart.
  ///
  /// In en, this message translates to:
  /// **'Start program'**
  String get bpStart;

  /// No description provided for @bpOpen.
  ///
  /// In en, this message translates to:
  /// **'Open my program'**
  String get bpOpen;

  /// No description provided for @bpWeekOf.
  ///
  /// In en, this message translates to:
  /// **'{unit, select, cycle{Cycle} other{Week}} {week} · {label}'**
  String bpWeekOf(String unit, int week, String label);

  /// No description provided for @bpLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'This program could not be read.'**
  String get bpLoadFailed;

  /// No description provided for @weekPlanTitle.
  ///
  /// In en, this message translates to:
  /// **'Week plan'**
  String get weekPlanTitle;

  /// No description provided for @weekThisWeek.
  ///
  /// In en, this message translates to:
  /// **'This week'**
  String get weekThisWeek;

  /// No description provided for @weekEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit plan'**
  String get weekEdit;

  /// No description provided for @weekRestDay.
  ///
  /// In en, this message translates to:
  /// **'Rest day'**
  String get weekRestDay;

  /// No description provided for @weekToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get weekToday;

  /// No description provided for @weekStart.
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get weekStart;

  /// No description provided for @weekStartRoutine.
  ///
  /// In en, this message translates to:
  /// **'Start {routine}'**
  String weekStartRoutine(String routine);

  /// No description provided for @weekDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get weekDone;

  /// No description provided for @weekDoneToday.
  ///
  /// In en, this message translates to:
  /// **'Done today'**
  String get weekDoneToday;

  /// No description provided for @weekMovedFrom.
  ///
  /// In en, this message translates to:
  /// **'Moved from {day}'**
  String weekMovedFrom(String day);

  /// No description provided for @weekMovedTo.
  ///
  /// In en, this message translates to:
  /// **'Moved to {day}'**
  String weekMovedTo(String day);

  /// No description provided for @weekMove.
  ///
  /// In en, this message translates to:
  /// **'Move to another day'**
  String get weekMove;

  /// No description provided for @weekMoveTitle.
  ///
  /// In en, this message translates to:
  /// **'Move {routine} to'**
  String weekMoveTitle(String routine);

  /// No description provided for @weekMoveHere.
  ///
  /// In en, this message translates to:
  /// **'Move a workout here'**
  String get weekMoveHere;

  /// No description provided for @weekMoveHereTitle.
  ///
  /// In en, this message translates to:
  /// **'Which workout?'**
  String get weekMoveHereTitle;

  /// No description provided for @weekMoveHint.
  ///
  /// In en, this message translates to:
  /// **'Only this week changes'**
  String get weekMoveHint;

  /// No description provided for @weekUndoMoves.
  ///
  /// In en, this message translates to:
  /// **'Undo this week\'s moves'**
  String get weekUndoMoves;

  /// No description provided for @weekPlanYourWeek.
  ///
  /// In en, this message translates to:
  /// **'Plan your week'**
  String get weekPlanYourWeek;

  /// No description provided for @weekPlanYourWeekHint.
  ///
  /// In en, this message translates to:
  /// **'Give your training days a routine each, and Today knows what\'s up.'**
  String get weekPlanYourWeekHint;

  /// No description provided for @weekEditorHint.
  ///
  /// In en, this message translates to:
  /// **'Pick a routine for each day you train; the other days are rest days. Moving a workout on Today changes only that week.'**
  String get weekEditorHint;

  /// No description provided for @weekProgramNote.
  ///
  /// In en, this message translates to:
  /// **'You follow a program now, so Today shows its days. The week plan takes over when no program runs or yours is paused.'**
  String get weekProgramNote;

  /// No description provided for @weekTrainingDays.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No training days yet} one{1 training day a week} other{{count} training days a week}}'**
  String weekTrainingDays(int count);

  /// No description provided for @weekRoutines.
  ///
  /// In en, this message translates to:
  /// **'Your routines'**
  String get weekRoutines;

  /// No description provided for @weekNoRoutines.
  ///
  /// In en, this message translates to:
  /// **'Make a routine first; the week plan is built from your routines.'**
  String get weekNoRoutines;

  /// No description provided for @bodyTitle.
  ///
  /// In en, this message translates to:
  /// **'Body weight'**
  String get bodyTitle;

  /// No description provided for @bodyLatest.
  ///
  /// In en, this message translates to:
  /// **'Latest'**
  String get bodyLatest;

  /// No description provided for @bodyLog.
  ///
  /// In en, this message translates to:
  /// **'Log weight'**
  String get bodyLog;

  /// No description provided for @bodyLogFirst.
  ///
  /// In en, this message translates to:
  /// **'Log your body weight'**
  String get bodyLogFirst;

  /// No description provided for @bodyLogFirstHint.
  ///
  /// In en, this message translates to:
  /// **'Follow it over time and toward a goal'**
  String get bodyLogFirstHint;

  /// No description provided for @bodyNewTitle.
  ///
  /// In en, this message translates to:
  /// **'New weigh-in'**
  String get bodyNewTitle;

  /// No description provided for @bodyEditTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit weigh-in'**
  String get bodyEditTitle;

  /// No description provided for @bodyWeightField.
  ///
  /// In en, this message translates to:
  /// **'Weight ({unit})'**
  String bodyWeightField(String unit);

  /// No description provided for @bodyDate.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get bodyDate;

  /// No description provided for @bodyInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a weight'**
  String get bodyInvalid;

  /// No description provided for @bodyReplaces.
  ///
  /// In en, this message translates to:
  /// **'This replaces the weigh-in of that day.'**
  String get bodyReplaces;

  /// No description provided for @bodySave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get bodySave;

  /// No description provided for @bodyDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete weigh-in'**
  String get bodyDelete;

  /// No description provided for @bodyDeleted.
  ///
  /// In en, this message translates to:
  /// **'Weigh-in deleted'**
  String get bodyDeleted;

  /// No description provided for @bodyHistory.
  ///
  /// In en, this message translates to:
  /// **'Weigh-ins'**
  String get bodyHistory;

  /// No description provided for @bodyEmpty.
  ///
  /// In en, this message translates to:
  /// **'No weigh-ins yet.'**
  String get bodyEmpty;

  /// No description provided for @bodyChartNeedsTwo.
  ///
  /// In en, this message translates to:
  /// **'The chart shows up after the second weigh-in.'**
  String get bodyChartNeedsTwo;

  /// No description provided for @bodyToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get bodyToday;

  /// No description provided for @bodyYesterday.
  ///
  /// In en, this message translates to:
  /// **'Yesterday'**
  String get bodyYesterday;

  /// No description provided for @bodyGoalTitle.
  ///
  /// In en, this message translates to:
  /// **'Goal weight'**
  String get bodyGoalTitle;

  /// No description provided for @bodyGoalHint.
  ///
  /// In en, this message translates to:
  /// **'Changes toward it show in green, away from it in amber.'**
  String get bodyGoalHint;

  /// No description provided for @bodyGoalNone.
  ///
  /// In en, this message translates to:
  /// **'No goal set'**
  String get bodyGoalNone;

  /// No description provided for @bodyGoalIs.
  ///
  /// In en, this message translates to:
  /// **'Goal {weight}'**
  String bodyGoalIs(String weight);

  /// No description provided for @bodyGoalLeft.
  ///
  /// In en, this message translates to:
  /// **'{amount} to go'**
  String bodyGoalLeft(String amount);

  /// No description provided for @bodyGoalReached.
  ///
  /// In en, this message translates to:
  /// **'reached'**
  String get bodyGoalReached;

  /// No description provided for @bodyGoalClear.
  ///
  /// In en, this message translates to:
  /// **'Remove goal'**
  String get bodyGoalClear;

  /// No description provided for @bodyAreaTitle.
  ///
  /// In en, this message translates to:
  /// **'Body'**
  String get bodyAreaTitle;

  /// No description provided for @bodyTabWeight.
  ///
  /// In en, this message translates to:
  /// **'Weight'**
  String get bodyTabWeight;

  /// No description provided for @bodyTabMeasurements.
  ///
  /// In en, this message translates to:
  /// **'Measurements'**
  String get bodyTabMeasurements;

  /// No description provided for @bodyTabPhotos.
  ///
  /// In en, this message translates to:
  /// **'Photos'**
  String get bodyTabPhotos;

  /// No description provided for @measureBodyFat.
  ///
  /// In en, this message translates to:
  /// **'Body fat'**
  String get measureBodyFat;

  /// No description provided for @measureNeck.
  ///
  /// In en, this message translates to:
  /// **'Neck'**
  String get measureNeck;

  /// No description provided for @measureShoulders.
  ///
  /// In en, this message translates to:
  /// **'Shoulders'**
  String get measureShoulders;

  /// No description provided for @measureChest.
  ///
  /// In en, this message translates to:
  /// **'Chest'**
  String get measureChest;

  /// No description provided for @measureWaist.
  ///
  /// In en, this message translates to:
  /// **'Waist'**
  String get measureWaist;

  /// No description provided for @measureHips.
  ///
  /// In en, this message translates to:
  /// **'Hips'**
  String get measureHips;

  /// No description provided for @measureBicepsLeft.
  ///
  /// In en, this message translates to:
  /// **'Left biceps'**
  String get measureBicepsLeft;

  /// No description provided for @measureBicepsRight.
  ///
  /// In en, this message translates to:
  /// **'Right biceps'**
  String get measureBicepsRight;

  /// No description provided for @measureForearmLeft.
  ///
  /// In en, this message translates to:
  /// **'Left forearm'**
  String get measureForearmLeft;

  /// No description provided for @measureForearmRight.
  ///
  /// In en, this message translates to:
  /// **'Right forearm'**
  String get measureForearmRight;

  /// No description provided for @measureThighLeft.
  ///
  /// In en, this message translates to:
  /// **'Left thigh'**
  String get measureThighLeft;

  /// No description provided for @measureThighRight.
  ///
  /// In en, this message translates to:
  /// **'Right thigh'**
  String get measureThighRight;

  /// No description provided for @measureCalfLeft.
  ///
  /// In en, this message translates to:
  /// **'Left calf'**
  String get measureCalfLeft;

  /// No description provided for @measureCalfRight.
  ///
  /// In en, this message translates to:
  /// **'Right calf'**
  String get measureCalfRight;

  /// No description provided for @measureLog.
  ///
  /// In en, this message translates to:
  /// **'Log measurements'**
  String get measureLog;

  /// No description provided for @measureNewTitle.
  ///
  /// In en, this message translates to:
  /// **'New measurements'**
  String get measureNewTitle;

  /// No description provided for @measureNewHint.
  ///
  /// In en, this message translates to:
  /// **'Fill in what you measured; leave the rest blank.'**
  String get measureNewHint;

  /// No description provided for @measureEditTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit measurement'**
  String get measureEditTitle;

  /// No description provided for @measureEmpty.
  ///
  /// In en, this message translates to:
  /// **'No measurements yet. Measure now and then to see how your body changes.'**
  String get measureEmpty;

  /// No description provided for @measureNever.
  ///
  /// In en, this message translates to:
  /// **'Not measured'**
  String get measureNever;

  /// No description provided for @measureInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a sensible value'**
  String get measureInvalid;

  /// No description provided for @measureReplaces.
  ///
  /// In en, this message translates to:
  /// **'Replaces what you logged that day.'**
  String get measureReplaces;

  /// No description provided for @measureDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete measurement'**
  String get measureDelete;

  /// No description provided for @measureDeleted.
  ///
  /// In en, this message translates to:
  /// **'Measurement deleted'**
  String get measureDeleted;

  /// No description provided for @measureHistory.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get measureHistory;

  /// No description provided for @measureChartNeedsTwo.
  ///
  /// In en, this message translates to:
  /// **'The chart shows up after the second measurement.'**
  String get measureChartNeedsTwo;

  /// No description provided for @photoAdd.
  ///
  /// In en, this message translates to:
  /// **'Add photo'**
  String get photoAdd;

  /// No description provided for @photoTake.
  ///
  /// In en, this message translates to:
  /// **'Take a photo'**
  String get photoTake;

  /// No description provided for @photoPick.
  ///
  /// In en, this message translates to:
  /// **'Choose from library'**
  String get photoPick;

  /// No description provided for @photoPrivacy.
  ///
  /// In en, this message translates to:
  /// **'Progress photos stay on this phone. They are never uploaded, synced or put in this app\'s backups and exports.'**
  String get photoPrivacy;

  /// No description provided for @photoEmpty.
  ///
  /// In en, this message translates to:
  /// **'No progress photos yet. Take one in the same light and pose every few weeks.'**
  String get photoEmpty;

  /// No description provided for @photoPoseFront.
  ///
  /// In en, this message translates to:
  /// **'Front'**
  String get photoPoseFront;

  /// No description provided for @photoPoseSide.
  ///
  /// In en, this message translates to:
  /// **'Side'**
  String get photoPoseSide;

  /// No description provided for @photoPoseBack.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get photoPoseBack;

  /// No description provided for @photoPoseNone.
  ///
  /// In en, this message translates to:
  /// **'No pose'**
  String get photoPoseNone;

  /// No description provided for @photoPose.
  ///
  /// In en, this message translates to:
  /// **'Pose'**
  String get photoPose;

  /// No description provided for @photoNewTitle.
  ///
  /// In en, this message translates to:
  /// **'New progress photo'**
  String get photoNewTitle;

  /// No description provided for @photoEditTitle.
  ///
  /// In en, this message translates to:
  /// **'Photo'**
  String get photoEditTitle;

  /// No description provided for @photoCompare.
  ///
  /// In en, this message translates to:
  /// **'Compare'**
  String get photoCompare;

  /// No description provided for @photoCompareNeedsTwo.
  ///
  /// In en, this message translates to:
  /// **'Add photos on two different days to compare them.'**
  String get photoCompareNeedsTwo;

  /// No description provided for @photoDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete photo'**
  String get photoDelete;

  /// No description provided for @photoDeleteConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete this photo from your phone? This cannot be undone.'**
  String get photoDeleteConfirm;

  /// No description provided for @photoCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get photoCancel;

  /// No description provided for @photoDeleted.
  ///
  /// In en, this message translates to:
  /// **'Photo deleted'**
  String get photoDeleted;

  /// No description provided for @photoFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not add the photo. Allow camera or photo access in the phone\'s settings.'**
  String get photoFailed;

  /// No description provided for @healthAppleHealth.
  ///
  /// In en, this message translates to:
  /// **'Apple Health'**
  String get healthAppleHealth;

  /// No description provided for @healthConnect.
  ///
  /// In en, this message translates to:
  /// **'Health Connect'**
  String get healthConnect;

  /// No description provided for @healthSync.
  ///
  /// In en, this message translates to:
  /// **'Sync with {store}'**
  String healthSync(String store);

  /// No description provided for @healthUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Not available on this device.'**
  String get healthUnavailable;

  /// No description provided for @healthNeedsInstall.
  ///
  /// In en, this message translates to:
  /// **'Install or update Health Connect to use it.'**
  String get healthNeedsInstall;

  /// No description provided for @healthDenied.
  ///
  /// In en, this message translates to:
  /// **'No access was granted. You can allow it in {store}.'**
  String healthDenied(String store);

  /// No description provided for @wellnessAllow.
  ///
  /// In en, this message translates to:
  /// **'Allow sleep and heart data'**
  String get wellnessAllow;

  /// No description provided for @wellnessAllowHint.
  ///
  /// In en, this message translates to:
  /// **'Sleep, HRV, heart rate, breathing, SpO₂, temperature. Read only.'**
  String get wellnessAllowHint;

  /// No description provided for @wellnessDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete wellness data'**
  String get wellnessDelete;

  /// No description provided for @wellnessDeleteHint.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Nothing stored} =1{1 day stored} other{{count} days stored}}'**
  String wellnessDeleteHint(int count);

  /// No description provided for @wellnessDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete wellness data?'**
  String get wellnessDeleteTitle;

  /// No description provided for @wellnessDeleteBody.
  ///
  /// In en, this message translates to:
  /// **'This removes every stored night and check-in from this phone and, when you sync, from your account. Your workouts and body weight stay. {store} keeps its own data.'**
  String wellnessDeleteBody(String store);

  /// No description provided for @hbUse.
  ///
  /// In en, this message translates to:
  /// **'Use {store}'**
  String hbUse(String store);

  /// No description provided for @hbUseSub.
  ///
  /// In en, this message translates to:
  /// **'Read your weight from {store}, or log it here'**
  String hbUseSub(String store);

  /// No description provided for @hbOffer.
  ///
  /// In en, this message translates to:
  /// **'Have a scale or another app that saves to {store}? Read your weight, body fat and lean mass from there. They stay on this phone.'**
  String hbOffer(String store);

  /// No description provided for @hbOn.
  ///
  /// In en, this message translates to:
  /// **'Weight, body fat and lean mass come from {store} and stay on this phone. A weight you log here wins its day.'**
  String hbOn(String store);

  /// No description provided for @hbNothing.
  ///
  /// In en, this message translates to:
  /// **'Nothing came from {store}. If it has your weight, check that Sore Today may read it: in the Health app, your profile, then Apps.'**
  String hbNothing(String store);

  /// No description provided for @hbNothingAndroid.
  ///
  /// In en, this message translates to:
  /// **'Nothing came from {store}. If it has your weight, check that Sore Today may read it in {store}\'s app permissions.'**
  String hbNothingAndroid(String store);

  /// No description provided for @hbNothingSub.
  ///
  /// In en, this message translates to:
  /// **'Nothing in {store} yet. Log your weight here'**
  String hbNothingSub(String store);

  /// No description provided for @hbFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not open {store}'**
  String hbFailed(String store);

  /// No description provided for @hbFrom.
  ///
  /// In en, this message translates to:
  /// **'{store}'**
  String hbFrom(String store);

  /// No description provided for @hbSheetFromStore.
  ///
  /// In en, this message translates to:
  /// **'This weight is from {store}; change or delete it there. A weight you save here takes its place for this day.'**
  String hbSheetFromStore(String store);

  /// No description provided for @hbStop.
  ///
  /// In en, this message translates to:
  /// **'Stop reading from {store}'**
  String hbStop(String store);

  /// No description provided for @hbComposition.
  ///
  /// In en, this message translates to:
  /// **'Body composition'**
  String get hbComposition;

  /// No description provided for @hbBodyFat.
  ///
  /// In en, this message translates to:
  /// **'Body fat'**
  String get hbBodyFat;

  /// No description provided for @hbLeanMass.
  ///
  /// In en, this message translates to:
  /// **'Lean mass'**
  String get hbLeanMass;

  /// No description provided for @hbFatMass.
  ///
  /// In en, this message translates to:
  /// **'Fat mass'**
  String get hbFatMass;

  /// No description provided for @hbFatMassHint.
  ///
  /// In en, this message translates to:
  /// **'Weight times body fat, on days that have both.'**
  String get hbFatMassHint;

  /// No description provided for @hbChangeSince.
  ///
  /// In en, this message translates to:
  /// **'{change} since {day}'**
  String hbChangeSince(String change, String day);

  /// No description provided for @hbNoneRecent.
  ///
  /// In en, this message translates to:
  /// **'{day} · none in the last 3 months'**
  String hbNoneRecent(String day);

  /// No description provided for @hbReadAll.
  ///
  /// In en, this message translates to:
  /// **'Read everything again'**
  String get hbReadAll;

  /// No description provided for @hbReadingNow.
  ///
  /// In en, this message translates to:
  /// **'Reading {store}…'**
  String hbReadingNow(String store);

  /// No description provided for @hbReadJustNow.
  ///
  /// In en, this message translates to:
  /// **'Updated just now'**
  String get hbReadJustNow;

  /// No description provided for @hbReadUnderMinute.
  ///
  /// In en, this message translates to:
  /// **'Last read less than a minute ago'**
  String get hbReadUnderMinute;

  /// No description provided for @hbReadMinutesAgo.
  ///
  /// In en, this message translates to:
  /// **'Last read {minutes} min ago'**
  String hbReadMinutesAgo(int minutes);

  /// No description provided for @hbReadHoursAgo.
  ///
  /// In en, this message translates to:
  /// **'Last read {hours} h ago'**
  String hbReadHoursAgo(int hours);

  /// No description provided for @hbReadOn.
  ///
  /// In en, this message translates to:
  /// **'Last read {day}'**
  String hbReadOn(String day);

  /// No description provided for @hbReadNothingNew.
  ///
  /// In en, this message translates to:
  /// **'Nothing new in {store}'**
  String hbReadNothingNew(String store);

  /// No description provided for @hbReadNew.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 new reading} other{{count} new readings}}'**
  String hbReadNew(int count);

  /// No description provided for @hbReadFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t read {store} just now. Pull down to try again.'**
  String hbReadFailed(String store);

  /// No description provided for @hbSumWeight.
  ///
  /// In en, this message translates to:
  /// **'Weight'**
  String get hbSumWeight;

  /// No description provided for @hbSumCount.
  ///
  /// In en, this message translates to:
  /// **'{name} {count}'**
  String hbSumCount(String name, int count);

  /// No description provided for @hbSumRange.
  ///
  /// In en, this message translates to:
  /// **'{name} {count} ({from} – {to})'**
  String hbSumRange(String name, int count, String from, String to);

  /// No description provided for @hbSumLeftOut.
  ///
  /// In en, this message translates to:
  /// **'{count} left out as unlikely'**
  String hbSumLeftOut(int count);

  /// No description provided for @hbSumTitle.
  ///
  /// In en, this message translates to:
  /// **'Read from {store}: {parts}'**
  String hbSumTitle(String store, String parts);

  /// No description provided for @remindGroup.
  ///
  /// In en, this message translates to:
  /// **'Plan and reminders'**
  String get remindGroup;

  /// No description provided for @remindWeekPlanHint.
  ///
  /// In en, this message translates to:
  /// **'A routine for each training day'**
  String get remindWeekPlanHint;

  /// No description provided for @remindWorkout.
  ///
  /// In en, this message translates to:
  /// **'Workout reminder'**
  String get remindWorkout;

  /// No description provided for @remindWorkoutHint.
  ///
  /// In en, this message translates to:
  /// **'On days with a workout planned that hasn\'t started yet'**
  String get remindWorkoutHint;

  /// No description provided for @remindTime.
  ///
  /// In en, this message translates to:
  /// **'Remind at'**
  String get remindTime;

  /// No description provided for @remindDenied.
  ///
  /// In en, this message translates to:
  /// **'Notifications are off for Sore Today. Allow them in the system settings.'**
  String get remindDenied;

  /// No description provided for @remindTitle.
  ///
  /// In en, this message translates to:
  /// **'Time to train'**
  String get remindTitle;

  /// No description provided for @remindBody.
  ///
  /// In en, this message translates to:
  /// **'A workout is planned for today.'**
  String get remindBody;

  /// No description provided for @remindKeepAwake.
  ///
  /// In en, this message translates to:
  /// **'Keep the screen on'**
  String get remindKeepAwake;

  /// No description provided for @ciRemindTitle.
  ///
  /// In en, this message translates to:
  /// **'Morning check-in'**
  String get ciRemindTitle;

  /// No description provided for @ciRemindBody.
  ///
  /// In en, this message translates to:
  /// **'How do you feel today? Three quick questions.'**
  String get ciRemindBody;

  /// No description provided for @ciRemindRow.
  ///
  /// In en, this message translates to:
  /// **'Check-in reminder'**
  String get ciRemindRow;

  /// No description provided for @ciRemindAt.
  ///
  /// In en, this message translates to:
  /// **'Remind me at {time}'**
  String ciRemindAt(String time);

  /// No description provided for @ciRemindHint.
  ///
  /// In en, this message translates to:
  /// **'One notification while today\'s check-in is open.'**
  String get ciRemindHint;

  /// No description provided for @ciRemindNeedsCheckIn.
  ///
  /// In en, this message translates to:
  /// **'Goes off while the daily check-in is on.'**
  String get ciRemindNeedsCheckIn;

  /// No description provided for @remindKeepAwakeHint.
  ///
  /// In en, this message translates to:
  /// **'While a workout is open'**
  String get remindKeepAwakeHint;

  /// No description provided for @rtFreeWorkout.
  ///
  /// In en, this message translates to:
  /// **'Free workout'**
  String get rtFreeWorkout;

  /// No description provided for @rtEmptyWorkoutTitle.
  ///
  /// In en, this message translates to:
  /// **'Add your first exercise'**
  String get rtEmptyWorkoutTitle;

  /// No description provided for @rtEmptyWorkoutBody.
  ///
  /// In en, this message translates to:
  /// **'Train what you like today. When you finish, you can keep it as a routine.'**
  String get rtEmptyWorkoutBody;

  /// No description provided for @rtReorderExercises.
  ///
  /// In en, this message translates to:
  /// **'Reorder exercises'**
  String get rtReorderExercises;

  /// No description provided for @rtReorder.
  ///
  /// In en, this message translates to:
  /// **'Reorder'**
  String get rtReorder;

  /// No description provided for @rtReorderHint.
  ///
  /// In en, this message translates to:
  /// **'Drag an exercise to where you want it.'**
  String get rtReorderHint;

  /// No description provided for @rtDiscardWorkout.
  ///
  /// In en, this message translates to:
  /// **'Discard workout'**
  String get rtDiscardWorkout;

  /// No description provided for @workoutPause.
  ///
  /// In en, this message translates to:
  /// **'Pause workout'**
  String get workoutPause;

  /// No description provided for @workoutResumeAction.
  ///
  /// In en, this message translates to:
  /// **'Resume workout'**
  String get workoutResumeAction;

  /// No description provided for @workoutPaused.
  ///
  /// In en, this message translates to:
  /// **'Paused'**
  String get workoutPaused;

  /// No description provided for @workoutPausedBody.
  ///
  /// In en, this message translates to:
  /// **'The workout clock and the rest timer stand still.'**
  String get workoutPausedBody;

  /// No description provided for @workoutResume.
  ///
  /// In en, this message translates to:
  /// **'Resume'**
  String get workoutResume;

  /// No description provided for @rtDiscardWorkoutTitle.
  ///
  /// In en, this message translates to:
  /// **'Discard this workout?'**
  String get rtDiscardWorkoutTitle;

  /// No description provided for @rtDiscardWorkoutBody.
  ///
  /// In en, this message translates to:
  /// **'Everything logged in it will be deleted.'**
  String get rtDiscardWorkoutBody;

  /// No description provided for @rtSaveAsRoutine.
  ///
  /// In en, this message translates to:
  /// **'Save as routine'**
  String get rtSaveAsRoutine;

  /// No description provided for @rtRoutineSaved.
  ///
  /// In en, this message translates to:
  /// **'Saved to your routines'**
  String get rtRoutineSaved;

  /// No description provided for @rtUpdateRoutine.
  ///
  /// In en, this message translates to:
  /// **'Update routine'**
  String get rtUpdateRoutine;

  /// No description provided for @rtUpdateRoutineBody.
  ///
  /// In en, this message translates to:
  /// **'You trained it differently than the routine says.'**
  String get rtUpdateRoutineBody;

  /// No description provided for @rtRoutineUpdated.
  ///
  /// In en, this message translates to:
  /// **'Routine updated'**
  String get rtRoutineUpdated;

  /// No description provided for @rtRoutineName.
  ///
  /// In en, this message translates to:
  /// **'Routine name'**
  String get rtRoutineName;

  /// No description provided for @rtRoutineNameHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Upper body'**
  String get rtRoutineNameHint;

  /// No description provided for @rtSegmentProgram.
  ///
  /// In en, this message translates to:
  /// **'Program'**
  String get rtSegmentProgram;

  /// No description provided for @rtSegmentRoutines.
  ///
  /// In en, this message translates to:
  /// **'Routines'**
  String get rtSegmentRoutines;

  /// No description provided for @rtNoRoutinesTitle.
  ///
  /// In en, this message translates to:
  /// **'No routines yet'**
  String get rtNoRoutinesTitle;

  /// No description provided for @rtNoRoutinesBody.
  ///
  /// In en, this message translates to:
  /// **'A routine is a workout you repeat: exercises with their sets. Build your own or start from a template.'**
  String get rtNoRoutinesBody;

  /// No description provided for @rtNewRoutine.
  ///
  /// In en, this message translates to:
  /// **'New routine'**
  String get rtNewRoutine;

  /// No description provided for @rtEditRoutine.
  ///
  /// In en, this message translates to:
  /// **'Edit routine'**
  String get rtEditRoutine;

  /// No description provided for @rtRoutineEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Add the exercises this routine is made of.'**
  String get rtRoutineEmptyBody;

  /// No description provided for @rtRoutinesHint.
  ///
  /// In en, this message translates to:
  /// **'Tap a routine to see it · drag to reorder'**
  String get rtRoutinesHint;

  /// No description provided for @rtBrowseTemplates.
  ///
  /// In en, this message translates to:
  /// **'Ready-made routines'**
  String get rtBrowseTemplates;

  /// No description provided for @rtStart.
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get rtStart;

  /// No description provided for @rtStartWorkout.
  ///
  /// In en, this message translates to:
  /// **'Start workout'**
  String get rtStartWorkout;

  /// No description provided for @rtRoutineOptions.
  ///
  /// In en, this message translates to:
  /// **'Routine options'**
  String get rtRoutineOptions;

  /// No description provided for @rtNewFolder.
  ///
  /// In en, this message translates to:
  /// **'New folder'**
  String get rtNewFolder;

  /// No description provided for @rtFolderName.
  ///
  /// In en, this message translates to:
  /// **'Folder name'**
  String get rtFolderName;

  /// No description provided for @rtRenameFolder.
  ///
  /// In en, this message translates to:
  /// **'Rename folder'**
  String get rtRenameFolder;

  /// No description provided for @rtRenameFolderAction.
  ///
  /// In en, this message translates to:
  /// **'Rename'**
  String get rtRenameFolderAction;

  /// No description provided for @rtDeleteFolder.
  ///
  /// In en, this message translates to:
  /// **'Delete folder'**
  String get rtDeleteFolder;

  /// No description provided for @rtDeleteFolderTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete {name}?'**
  String rtDeleteFolderTitle(String name);

  /// No description provided for @rtDeleteFolderBody.
  ///
  /// In en, this message translates to:
  /// **'The folder goes; its routines stay, outside any folder.'**
  String get rtDeleteFolderBody;

  /// No description provided for @rtFolderOptions.
  ///
  /// In en, this message translates to:
  /// **'Folder options'**
  String get rtFolderOptions;

  /// No description provided for @rtNotInFolder.
  ///
  /// In en, this message translates to:
  /// **'Not in a folder'**
  String get rtNotInFolder;

  /// No description provided for @rtMoveToFolder.
  ///
  /// In en, this message translates to:
  /// **'Move to folder'**
  String get rtMoveToFolder;

  /// No description provided for @rtNoFolder.
  ///
  /// In en, this message translates to:
  /// **'No folder'**
  String get rtNoFolder;

  /// No description provided for @rtFolderCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Empty} =1{1 routine} other{{count} routines}}'**
  String rtFolderCount(int count);

  /// No description provided for @rtCollapseFolder.
  ///
  /// In en, this message translates to:
  /// **'Collapse {name}'**
  String rtCollapseFolder(String name);

  /// No description provided for @rtExpandFolder.
  ///
  /// In en, this message translates to:
  /// **'Expand {name}'**
  String rtExpandFolder(String name);

  /// No description provided for @rtFoldersHint.
  ///
  /// In en, this message translates to:
  /// **'Tap a routine to see it · drag routines and folders to reorder or move them'**
  String get rtFoldersHint;

  /// No description provided for @rtDeleteRoutine.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get rtDeleteRoutine;

  /// No description provided for @rtDeleteRoutineTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete {name}?'**
  String rtDeleteRoutineTitle(String name);

  /// No description provided for @rtDeleteRoutineBody.
  ///
  /// In en, this message translates to:
  /// **'Workouts you did with it stay in your history.'**
  String get rtDeleteRoutineBody;

  /// No description provided for @rtRoutineNotFound.
  ///
  /// In en, this message translates to:
  /// **'This routine is no longer here.'**
  String get rtRoutineNotFound;

  /// No description provided for @rtLastTrained.
  ///
  /// In en, this message translates to:
  /// **'Last trained {date}'**
  String rtLastTrained(String date);

  /// No description provided for @rtAddToRoutines.
  ///
  /// In en, this message translates to:
  /// **'Add to my routines'**
  String get rtAddToRoutines;

  /// No description provided for @rtAddToPrograms.
  ///
  /// In en, this message translates to:
  /// **'Add to my programs'**
  String get rtAddToPrograms;

  /// No description provided for @rtRoutineAdded.
  ///
  /// In en, this message translates to:
  /// **'{name} added to your routines'**
  String rtRoutineAdded(String name);

  /// No description provided for @rtProgramStarted.
  ///
  /// In en, this message translates to:
  /// **'{name} is now your program'**
  String rtProgramStarted(String name);

  /// No description provided for @rtDayCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{1 day} other{{count} days}}'**
  String rtDayCount(int count);

  /// No description provided for @rtStartEmptyWorkout.
  ///
  /// In en, this message translates to:
  /// **'Start empty workout'**
  String get rtStartEmptyWorkout;

  /// No description provided for @rtTodayTitle.
  ///
  /// In en, this message translates to:
  /// **'Ready to train?'**
  String get rtTodayTitle;

  /// No description provided for @rtMyRoutines.
  ///
  /// In en, this message translates to:
  /// **'My routines'**
  String get rtMyRoutines;

  /// No description provided for @rtAllRoutines.
  ///
  /// In en, this message translates to:
  /// **'All routines'**
  String get rtAllRoutines;

  /// No description provided for @rtWorkoutInProgress.
  ///
  /// In en, this message translates to:
  /// **'Workout in progress'**
  String get rtWorkoutInProgress;

  /// No description provided for @rtOtherWorkout.
  ///
  /// In en, this message translates to:
  /// **'Other workout'**
  String get rtOtherWorkout;

  /// No description provided for @rtOtherWorkoutBody.
  ///
  /// In en, this message translates to:
  /// **'Train something else today. Your program stays where it is.'**
  String get rtOtherWorkoutBody;

  /// No description provided for @rtOpenWorkoutTitle.
  ///
  /// In en, this message translates to:
  /// **'A workout is in progress'**
  String get rtOpenWorkoutTitle;

  /// No description provided for @rtOpenWorkoutBody.
  ///
  /// In en, this message translates to:
  /// **'{name} is not finished yet.'**
  String rtOpenWorkoutBody(String name);

  /// No description provided for @rtFinishAndStartNew.
  ///
  /// In en, this message translates to:
  /// **'Finish it and start new'**
  String get rtFinishAndStartNew;

  /// No description provided for @rtContinueWorkout.
  ///
  /// In en, this message translates to:
  /// **'Continue workout'**
  String get rtContinueWorkout;

  /// No description provided for @leaveWorkoutTitle.
  ///
  /// In en, this message translates to:
  /// **'Leave this workout?'**
  String get leaveWorkoutTitle;

  /// No description provided for @leaveWorkoutBody.
  ///
  /// In en, this message translates to:
  /// **'It keeps running until you finish or discard it.'**
  String get leaveWorkoutBody;

  /// No description provided for @keepWorkoutRunning.
  ///
  /// In en, this message translates to:
  /// **'Keep workout running'**
  String get keepWorkoutRunning;

  /// No description provided for @workoutInProgressResume.
  ///
  /// In en, this message translates to:
  /// **'Resume'**
  String get workoutInProgressResume;

  /// No description provided for @workoutPausedBarTitle.
  ///
  /// In en, this message translates to:
  /// **'Workout paused'**
  String get workoutPausedBarTitle;

  /// No description provided for @workoutPausedBarOpen.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get workoutPausedBarOpen;

  /// No description provided for @workoutInProgressBarHint.
  ///
  /// In en, this message translates to:
  /// **'Open the workout in progress'**
  String get workoutInProgressBarHint;

  /// No description provided for @rtPausedBodyPlain.
  ///
  /// In en, this message translates to:
  /// **'Your place is kept: {day} is up next when you come back.'**
  String rtPausedBodyPlain(String day);

  /// No description provided for @editProgramTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit program'**
  String get editProgramTitle;

  /// No description provided for @editDayTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit day'**
  String get editDayTitle;

  /// No description provided for @editEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get editEdit;

  /// No description provided for @editClose.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get editClose;

  /// No description provided for @editDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get editDone;

  /// No description provided for @editAdd.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get editAdd;

  /// No description provided for @editCreate.
  ///
  /// In en, this message translates to:
  /// **'Create'**
  String get editCreate;

  /// No description provided for @editSaved.
  ///
  /// In en, this message translates to:
  /// **'Program saved'**
  String get editSaved;

  /// No description provided for @editFewer.
  ///
  /// In en, this message translates to:
  /// **'Fewer'**
  String get editFewer;

  /// No description provided for @editMore.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get editMore;

  /// No description provided for @editDragHandle.
  ///
  /// In en, this message translates to:
  /// **'Drag to reorder'**
  String get editDragHandle;

  /// No description provided for @editDuplicate.
  ///
  /// In en, this message translates to:
  /// **'Duplicate'**
  String get editDuplicate;

  /// No description provided for @editCopyName.
  ///
  /// In en, this message translates to:
  /// **'{name} (copy)'**
  String editCopyName(String name);

  /// No description provided for @editDiscard.
  ///
  /// In en, this message translates to:
  /// **'Discard'**
  String get editDiscard;

  /// No description provided for @editDiscardTitle.
  ///
  /// In en, this message translates to:
  /// **'Discard your changes?'**
  String get editDiscardTitle;

  /// No description provided for @editDiscardBody.
  ///
  /// In en, this message translates to:
  /// **'What you changed here has not been saved.'**
  String get editDiscardBody;

  /// No description provided for @unsavedTitle.
  ///
  /// In en, this message translates to:
  /// **'Save your changes?'**
  String get unsavedTitle;

  /// No description provided for @unsavedKeepEditing.
  ///
  /// In en, this message translates to:
  /// **'Keep editing'**
  String get unsavedKeepEditing;

  /// No description provided for @editCannotSave.
  ///
  /// In en, this message translates to:
  /// **'This cannot be saved yet. Check the names of the program and its days.'**
  String get editCannotSave;

  /// No description provided for @editNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Give it a name.'**
  String get editNameRequired;

  /// No description provided for @editProblemProgramName.
  ///
  /// In en, this message translates to:
  /// **'The program needs a name'**
  String get editProblemProgramName;

  /// No description provided for @editProblemDayName.
  ///
  /// In en, this message translates to:
  /// **'Every day needs a name'**
  String get editProblemDayName;

  /// No description provided for @editProblemNoDays.
  ///
  /// In en, this message translates to:
  /// **'Add at least one day'**
  String get editProblemNoDays;

  /// No description provided for @editDayName.
  ///
  /// In en, this message translates to:
  /// **'Day name'**
  String get editDayName;

  /// No description provided for @editExtraSets.
  ///
  /// In en, this message translates to:
  /// **'Extra sets allowed'**
  String get editExtraSets;

  /// No description provided for @editDayHint.
  ///
  /// In en, this message translates to:
  /// **'Tap for sets · hold or drag to reorder · swipe to remove'**
  String get editDayHint;

  /// No description provided for @editDayEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No exercises yet'**
  String get editDayEmptyTitle;

  /// No description provided for @editDayEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Until you add one this is a rest day.'**
  String get editDayEmptyBody;

  /// No description provided for @editAddExercise.
  ///
  /// In en, this message translates to:
  /// **'Add exercise'**
  String get editAddExercise;

  /// No description provided for @editExerciseOptions.
  ///
  /// In en, this message translates to:
  /// **'Exercise options'**
  String get editExerciseOptions;

  /// No description provided for @editSets.
  ///
  /// In en, this message translates to:
  /// **'Edit sets'**
  String get editSets;

  /// No description provided for @editReplaceExercise.
  ///
  /// In en, this message translates to:
  /// **'Replace exercise'**
  String get editReplaceExercise;

  /// No description provided for @editSupersetWithNext.
  ///
  /// In en, this message translates to:
  /// **'Superset with the next one'**
  String get editSupersetWithNext;

  /// No description provided for @editLeaveSuperset.
  ///
  /// In en, this message translates to:
  /// **'Take out of the superset'**
  String get editLeaveSuperset;

  /// No description provided for @editSupersetOptions.
  ///
  /// In en, this message translates to:
  /// **'Superset options'**
  String get editSupersetOptions;

  /// No description provided for @editSupersetAdd.
  ///
  /// In en, this message translates to:
  /// **'Add exercise to superset'**
  String get editSupersetAdd;

  /// No description provided for @editSupersetUnlink.
  ///
  /// In en, this message translates to:
  /// **'Unlink'**
  String get editSupersetUnlink;

  /// No description provided for @editSupersetRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove superset'**
  String get editSupersetRemove;

  /// No description provided for @editSupersetRemoved.
  ///
  /// In en, this message translates to:
  /// **'Superset removed.'**
  String get editSupersetRemoved;

  /// No description provided for @editSupersetHelp.
  ///
  /// In en, this message translates to:
  /// **'One set of each exercise in turn is a round, then the rest.'**
  String get editSupersetHelp;

  /// No description provided for @editRounds.
  ///
  /// In en, this message translates to:
  /// **'Rounds'**
  String get editRounds;

  /// No description provided for @editRoundRest.
  ///
  /// In en, this message translates to:
  /// **'Rest after each round'**
  String get editRoundRest;

  /// No description provided for @editRoundNumber.
  ///
  /// In en, this message translates to:
  /// **'Round {number}'**
  String editRoundNumber(int number);

  /// No description provided for @editAddRound.
  ///
  /// In en, this message translates to:
  /// **'Add round'**
  String get editAddRound;

  /// No description provided for @editRemoveRound.
  ///
  /// In en, this message translates to:
  /// **'Remove round'**
  String get editRemoveRound;

  /// No description provided for @editSupersetRounds.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 round} other{{count} rounds}}'**
  String editSupersetRounds(int count);

  /// No description provided for @editSupersetRest.
  ///
  /// In en, this message translates to:
  /// **'rest {rest} after each round'**
  String editSupersetRest(String rest);

  /// No description provided for @editRemoveExercise.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get editRemoveExercise;

  /// No description provided for @editExerciseRemoved.
  ///
  /// In en, this message translates to:
  /// **'{name} removed'**
  String editExerciseRemoved(String name);

  /// No description provided for @editWarmups.
  ///
  /// In en, this message translates to:
  /// **'Warm-up sets'**
  String get editWarmups;

  /// No description provided for @editAllSets.
  ///
  /// In en, this message translates to:
  /// **'All sets'**
  String get editAllSets;

  /// No description provided for @editAddSet.
  ///
  /// In en, this message translates to:
  /// **'Add set'**
  String get editAddSet;

  /// No description provided for @editRemoveSet.
  ///
  /// In en, this message translates to:
  /// **'Remove set'**
  String get editRemoveSet;

  /// No description provided for @editRepsHint.
  ///
  /// In en, this message translates to:
  /// **'Reps, e.g. 8-12'**
  String get editRepsHint;

  /// No description provided for @editTimeHint.
  ///
  /// In en, this message translates to:
  /// **'Time, e.g. 30 s'**
  String get editTimeHint;

  /// No description provided for @editTextHint.
  ///
  /// In en, this message translates to:
  /// **'Target'**
  String get editTextHint;

  /// No description provided for @editRirTooltip.
  ///
  /// In en, this message translates to:
  /// **'Effort target (RIR)'**
  String get editRirTooltip;

  /// No description provided for @editRirNone.
  ///
  /// In en, this message translates to:
  /// **'No RIR'**
  String get editRirNone;

  /// No description provided for @editRirNoneLong.
  ///
  /// In en, this message translates to:
  /// **'No RIR target'**
  String get editRirNoneLong;

  /// No description provided for @editRirFailure.
  ///
  /// In en, this message translates to:
  /// **'RIR 0 · to failure'**
  String get editRirFailure;

  /// No description provided for @editRestTooltip.
  ///
  /// In en, this message translates to:
  /// **'Rest after the set'**
  String get editRestTooltip;

  /// No description provided for @editRestNone.
  ///
  /// In en, this message translates to:
  /// **'No rest set'**
  String get editRestNone;

  /// No description provided for @editIntensityHint.
  ///
  /// In en, this message translates to:
  /// **'Added after the last working set: drop sets, partials, myo-reps, holds.'**
  String get editIntensityHint;

  /// No description provided for @editFieldTarget.
  ///
  /// In en, this message translates to:
  /// **'Target'**
  String get editFieldTarget;

  /// No description provided for @editPercentAdd.
  ///
  /// In en, this message translates to:
  /// **'Load in % of 1RM'**
  String get editPercentAdd;

  /// No description provided for @editPercentField.
  ///
  /// In en, this message translates to:
  /// **'% of 1RM'**
  String get editPercentField;

  /// No description provided for @editPercentHint.
  ///
  /// In en, this message translates to:
  /// **'75-80'**
  String get editPercentHint;

  /// No description provided for @editPercentMaxOf.
  ///
  /// In en, this message translates to:
  /// **'1RM of'**
  String get editPercentMaxOf;

  /// No description provided for @editPercentMaxAnother.
  ///
  /// In en, this message translates to:
  /// **'Another exercise'**
  String get editPercentMaxAnother;

  /// No description provided for @editPercentMaxKnown.
  ///
  /// In en, this message translates to:
  /// **'≈ {weight} from your last 4 months'**
  String editPercentMaxKnown(String weight);

  /// No description provided for @editPercentMaxUnknown.
  ///
  /// In en, this message translates to:
  /// **'Not known yet: no recent sets of 12 reps or fewer'**
  String get editPercentMaxUnknown;

  /// No description provided for @editPercentMaxBodyweight.
  ///
  /// In en, this message translates to:
  /// **'Bodyweight exercise: no weight is worked out'**
  String get editPercentMaxBodyweight;

  /// No description provided for @editFieldLoad.
  ///
  /// In en, this message translates to:
  /// **'Load'**
  String get editFieldLoad;

  /// No description provided for @editFieldLoadHint.
  ///
  /// In en, this message translates to:
  /// **'-25%'**
  String get editFieldLoadHint;

  /// No description provided for @editFieldRange.
  ///
  /// In en, this message translates to:
  /// **'Range of motion'**
  String get editFieldRange;

  /// No description provided for @editFieldRangeHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. stretched half'**
  String get editFieldRangeHint;

  /// No description provided for @editFieldSeconds.
  ///
  /// In en, this message translates to:
  /// **'Seconds'**
  String get editFieldSeconds;

  /// No description provided for @editFieldPosition.
  ///
  /// In en, this message translates to:
  /// **'Position'**
  String get editFieldPosition;

  /// No description provided for @editFieldPositionHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. stretched'**
  String get editFieldPositionHint;

  /// No description provided for @editFieldTechnique.
  ///
  /// In en, this message translates to:
  /// **'Technique'**
  String get editFieldTechnique;

  /// No description provided for @editFieldTechniqueHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. rest-pause'**
  String get editFieldTechniqueHint;

  /// No description provided for @editNotes.
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get editNotes;

  /// No description provided for @editRestNote.
  ///
  /// In en, this message translates to:
  /// **'Rest in words'**
  String get editRestNote;

  /// No description provided for @editRestNoteHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. 2–3 min'**
  String get editRestNoteHint;

  /// No description provided for @editSlotNote.
  ///
  /// In en, this message translates to:
  /// **'Note for this exercise'**
  String get editSlotNote;

  /// No description provided for @editSlotNoteHint.
  ///
  /// In en, this message translates to:
  /// **'A cue for this exercise on this day'**
  String get editSlotNoteHint;

  /// No description provided for @editReachTitle.
  ///
  /// In en, this message translates to:
  /// **'Which weeks is this change for?'**
  String get editReachTitle;

  /// No description provided for @editReachThisWeek.
  ///
  /// In en, this message translates to:
  /// **'Only week {week}'**
  String editReachThisWeek(int week);

  /// No description provided for @editReachThisWeekHint.
  ///
  /// In en, this message translates to:
  /// **'Every other week stays as it is.'**
  String get editReachThisWeekHint;

  /// No description provided for @editReachFromThisWeek.
  ///
  /// In en, this message translates to:
  /// **'From week {week} on'**
  String editReachFromThisWeek(int week);

  /// No description provided for @editReachFromThisWeekHint.
  ///
  /// In en, this message translates to:
  /// **'Weeks {week}–{last}. The weeks before stay as they are.'**
  String editReachFromThisWeekHint(int week, int last);

  /// No description provided for @editReachEveryWeek.
  ///
  /// In en, this message translates to:
  /// **'Every week'**
  String get editReachEveryWeek;

  /// No description provided for @editReachEveryWeekHint.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{The whole program.} other{All {count} weeks, the ones already trained too.}}'**
  String editReachEveryWeekHint(int count);

  /// No description provided for @editReachCycleNote.
  ///
  /// In en, this message translates to:
  /// **'A new cycle repeats the program week by week the way you leave it here.'**
  String get editReachCycleNote;

  /// No description provided for @editProgramName.
  ///
  /// In en, this message translates to:
  /// **'Program name'**
  String get editProgramName;

  /// No description provided for @editProgramNameHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Upper / Lower'**
  String get editProgramNameHint;

  /// No description provided for @editProgramSummary.
  ///
  /// In en, this message translates to:
  /// **'Summary'**
  String get editProgramSummary;

  /// No description provided for @editProgramSummaryHint.
  ///
  /// In en, this message translates to:
  /// **'One or two lines about the program'**
  String get editProgramSummaryHint;

  /// No description provided for @editProgramDescription.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get editProgramDescription;

  /// No description provided for @editProgramDescriptionHint.
  ///
  /// In en, this message translates to:
  /// **'How to run it, how to progress'**
  String get editProgramDescriptionHint;

  /// No description provided for @editDays.
  ///
  /// In en, this message translates to:
  /// **'Days'**
  String get editDays;

  /// No description provided for @editDaysOfWeek.
  ///
  /// In en, this message translates to:
  /// **'The days as they are in week {week}. A tap opens the exercises.'**
  String editDaysOfWeek(int week);

  /// No description provided for @editNoDays.
  ///
  /// In en, this message translates to:
  /// **'No days yet. Add the first one.'**
  String get editNoDays;

  /// No description provided for @editAddDay.
  ///
  /// In en, this message translates to:
  /// **'Add day'**
  String get editAddDay;

  /// No description provided for @editDayOptions.
  ///
  /// In en, this message translates to:
  /// **'Day options'**
  String get editDayOptions;

  /// No description provided for @editDayExercises.
  ///
  /// In en, this message translates to:
  /// **'Edit exercises'**
  String get editDayExercises;

  /// No description provided for @editDayKept.
  ///
  /// In en, this message translates to:
  /// **'This day has workouts logged, so it stays. Take its exercises out to make it a rest day.'**
  String get editDayKept;

  /// No description provided for @editRemoveDay.
  ///
  /// In en, this message translates to:
  /// **'Remove day'**
  String get editRemoveDay;

  /// No description provided for @editDayRemoved.
  ///
  /// In en, this message translates to:
  /// **'{name} removed'**
  String editDayRemoved(String name);

  /// No description provided for @editPickWeek.
  ///
  /// In en, this message translates to:
  /// **'Show another week'**
  String get editPickWeek;

  /// No description provided for @editPlanByWeeks.
  ///
  /// In en, this message translates to:
  /// **'Plan by weeks'**
  String get editPlanByWeeks;

  /// No description provided for @editPlanByWeeksBody.
  ///
  /// In en, this message translates to:
  /// **'For a plan that changes from week to week: blocks, deloads, progression. Without weeks it is a plain set of routines.'**
  String get editPlanByWeeksBody;

  /// No description provided for @editAddWeeks.
  ///
  /// In en, this message translates to:
  /// **'Add weeks'**
  String get editAddWeeks;

  /// No description provided for @editAddWeek.
  ///
  /// In en, this message translates to:
  /// **'Add week'**
  String get editAddWeek;

  /// No description provided for @editWeeksCount.
  ///
  /// In en, this message translates to:
  /// **'Weeks'**
  String get editWeeksCount;

  /// No description provided for @editDaysCount.
  ///
  /// In en, this message translates to:
  /// **'Days'**
  String get editDaysCount;

  /// No description provided for @editBlockName.
  ///
  /// In en, this message translates to:
  /// **'Block name'**
  String get editBlockName;

  /// No description provided for @editBlockNameHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Base, Deload'**
  String get editBlockNameHint;

  /// No description provided for @editWholeBlock.
  ///
  /// In en, this message translates to:
  /// **'Rename the whole block (weeks {first}–{last})'**
  String editWholeBlock(int first, int last);

  /// No description provided for @editWeekNote.
  ///
  /// In en, this message translates to:
  /// **'Note for the week'**
  String get editWeekNote;

  /// No description provided for @editWeekNoteHint.
  ///
  /// In en, this message translates to:
  /// **'What this week is about'**
  String get editWeekNoteHint;

  /// No description provided for @editRemoveWeek.
  ///
  /// In en, this message translates to:
  /// **'Remove week'**
  String get editRemoveWeek;

  /// No description provided for @editWeekLocked.
  ///
  /// In en, this message translates to:
  /// **'Weeks you already trained in this cycle keep their place, so the log stays with its week.'**
  String get editWeekLocked;

  /// No description provided for @editWeekDuplicated.
  ///
  /// In en, this message translates to:
  /// **'Week {week} copied as week {copy}'**
  String editWeekDuplicated(int week, int copy);

  /// No description provided for @editWeekRemoved.
  ///
  /// In en, this message translates to:
  /// **'Week {week} removed'**
  String editWeekRemoved(int week);

  /// No description provided for @editNoSchedule.
  ///
  /// In en, this message translates to:
  /// **'No fixed days: the days are trained in their order, whenever you train.'**
  String get editNoSchedule;

  /// No description provided for @editSetSchedule.
  ///
  /// In en, this message translates to:
  /// **'Plan the days of the week'**
  String get editSetSchedule;

  /// No description provided for @editRemoveSchedule.
  ///
  /// In en, this message translates to:
  /// **'Remove the schedule'**
  String get editRemoveSchedule;

  /// No description provided for @editScheduleDay.
  ///
  /// In en, this message translates to:
  /// **'What to train on {weekday}'**
  String editScheduleDay(String weekday);

  /// No description provided for @editReset.
  ///
  /// In en, this message translates to:
  /// **'Reset to the imported version'**
  String get editReset;

  /// No description provided for @editResetTitle.
  ///
  /// In en, this message translates to:
  /// **'Reset the program?'**
  String get editResetTitle;

  /// No description provided for @editResetBody.
  ///
  /// In en, this message translates to:
  /// **'The plan goes back to how it was imported. Your log stays. Nothing is stored until you save.'**
  String get editResetBody;

  /// No description provided for @editResetConfirm.
  ///
  /// In en, this message translates to:
  /// **'Reset'**
  String get editResetConfirm;

  /// No description provided for @editNewProgram.
  ///
  /// In en, this message translates to:
  /// **'New program'**
  String get editNewProgram;

  /// No description provided for @dayPlanned.
  ///
  /// In en, this message translates to:
  /// **'Planned'**
  String get dayPlanned;

  /// No description provided for @exerciseCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{1 exercise} other{{count} exercises}}'**
  String exerciseCount(int count);

  /// No description provided for @aboutMinutes.
  ///
  /// In en, this message translates to:
  /// **'≈ {minutes} min'**
  String aboutMinutes(int minutes);

  /// No description provided for @restSeconds.
  ///
  /// In en, this message translates to:
  /// **'{seconds} s'**
  String restSeconds(int seconds);

  /// No description provided for @restMinutes.
  ///
  /// In en, this message translates to:
  /// **'{minutes} min'**
  String restMinutes(String minutes);

  /// No description provided for @durationMinutes.
  ///
  /// In en, this message translates to:
  /// **'{minutes} min'**
  String durationMinutes(int minutes);

  /// No description provided for @durationHours.
  ///
  /// In en, this message translates to:
  /// **'{hours} h {minutes} min'**
  String durationHours(int hours, String minutes);

  /// The load of a first warm-up set: the barbell without plates.
  ///
  /// In en, this message translates to:
  /// **'empty bar'**
  String get warmupEmptyBar;

  /// No description provided for @intensityLight.
  ///
  /// In en, this message translates to:
  /// **'light'**
  String get intensityLight;

  /// No description provided for @intensityModerate.
  ///
  /// In en, this message translates to:
  /// **'moderate'**
  String get intensityModerate;

  /// No description provided for @intensityHeavy.
  ///
  /// In en, this message translates to:
  /// **'heavy'**
  String get intensityHeavy;

  /// No description provided for @tempoLabel.
  ///
  /// In en, this message translates to:
  /// **'tempo {tempo}'**
  String tempoLabel(String tempo);

  /// No description provided for @extraSetsAllowed.
  ///
  /// In en, this message translates to:
  /// **'extra sets allowed'**
  String get extraSetsAllowed;

  /// No description provided for @planRest.
  ///
  /// In en, this message translates to:
  /// **'rest {rest}'**
  String planRest(String rest);

  /// No description provided for @viewPlan.
  ///
  /// In en, this message translates to:
  /// **'View plan'**
  String get viewPlan;

  /// No description provided for @pausedSince.
  ///
  /// In en, this message translates to:
  /// **'Since {date}'**
  String pausedSince(String date);

  /// No description provided for @pausedBody.
  ///
  /// In en, this message translates to:
  /// **'Your place is kept: {day} in {unit, select, cycle{cycle} other{week}} {week} is up next when you come back.'**
  String pausedBody(String unit, String day, int week);

  /// No description provided for @pausedBodyDone.
  ///
  /// In en, this message translates to:
  /// **'This {unit, select, cycle{run} other{cycle}} is finished. Resume the program to start the next one.'**
  String pausedBodyDone(String unit);

  /// No description provided for @resumeProgram.
  ///
  /// In en, this message translates to:
  /// **'Resume program'**
  String get resumeProgram;

  /// No description provided for @cycleLabel.
  ///
  /// In en, this message translates to:
  /// **'{unit, select, cycle{Run} other{Cycle}} {cycle}'**
  String cycleLabel(String unit, int cycle);

  /// No description provided for @cycleDoneSummary.
  ///
  /// In en, this message translates to:
  /// **'{done} of {total} workouts done. Start the next {unit, select, cycle{run} other{cycle}} to run the program again; this one stays in your history.'**
  String cycleDoneSummary(String unit, int done, int total);

  /// No description provided for @startCycle.
  ///
  /// In en, this message translates to:
  /// **'Start {unit, select, cycle{run} other{cycle}} {cycle}'**
  String startCycle(String unit, int cycle);

  /// No description provided for @lookBack.
  ///
  /// In en, this message translates to:
  /// **'Look back at the {unit, select, cycle{run} other{cycle}}'**
  String lookBack(String unit);

  /// No description provided for @planOfTheDay.
  ///
  /// In en, this message translates to:
  /// **'Plan of the day'**
  String get planOfTheDay;

  /// No description provided for @moreExercises.
  ///
  /// In en, this message translates to:
  /// **'+ {count} more'**
  String moreExercises(int count);

  /// No description provided for @thisWeek.
  ///
  /// In en, this message translates to:
  /// **'This week'**
  String get thisWeek;

  /// No description provided for @workoutsOf.
  ///
  /// In en, this message translates to:
  /// **'{done}/{total}'**
  String workoutsOf(int done, int total);

  /// No description provided for @dayNumber.
  ///
  /// In en, this message translates to:
  /// **'Day {number}'**
  String dayNumber(int number);

  /// No description provided for @weekNote.
  ///
  /// In en, this message translates to:
  /// **'Note for {unit, select, cycle{cycle} other{week}} {week}'**
  String weekNote(String unit, int week);

  /// No description provided for @lastWorkout.
  ///
  /// In en, this message translates to:
  /// **'Last workout'**
  String get lastWorkout;

  /// No description provided for @dayToday.
  ///
  /// In en, this message translates to:
  /// **'today'**
  String get dayToday;

  /// No description provided for @dayYesterday.
  ///
  /// In en, this message translates to:
  /// **'yesterday'**
  String get dayYesterday;

  /// No description provided for @daysAgo.
  ///
  /// In en, this message translates to:
  /// **'{days} days ago'**
  String daysAgo(int days);

  /// No description provided for @programAdded.
  ///
  /// In en, this message translates to:
  /// **'{program} added to your programs'**
  String programAdded(String program);

  /// No description provided for @obSkipSetup.
  ///
  /// In en, this message translates to:
  /// **'Skip setup'**
  String get obSkipSetup;

  /// No description provided for @obSkip.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get obSkip;

  /// No description provided for @obBack.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get obBack;

  /// No description provided for @obContinue.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get obContinue;

  /// No description provided for @obProgress.
  ///
  /// In en, this message translates to:
  /// **'Step {step} of {total}'**
  String obProgress(int step, int total);

  /// No description provided for @obWelcomeTitle.
  ///
  /// In en, this message translates to:
  /// **'Welcome to Sore Today'**
  String get obWelcomeTitle;

  /// No description provided for @obWelcomeBody.
  ///
  /// In en, this message translates to:
  /// **'Your training, all in one place. Here is what you can do:'**
  String get obWelcomeBody;

  /// No description provided for @obWelcomeProgram.
  ///
  /// In en, this message translates to:
  /// **'Follow a program'**
  String get obWelcomeProgram;

  /// No description provided for @obWelcomeProgramHint.
  ///
  /// In en, this message translates to:
  /// **'Week by week, with sets, reps and effort planned for you.'**
  String get obWelcomeProgramHint;

  /// No description provided for @obWelcomeRoutines.
  ///
  /// In en, this message translates to:
  /// **'Build your own routines'**
  String get obWelcomeRoutines;

  /// No description provided for @obWelcomeRoutinesHint.
  ///
  /// In en, this message translates to:
  /// **'Save the workouts you like and start them in one tap.'**
  String get obWelcomeRoutinesHint;

  /// No description provided for @obWelcomeSmart.
  ///
  /// In en, this message translates to:
  /// **'Get a smart workout'**
  String get obWelcomeSmart;

  /// No description provided for @obWelcomeSmartHint.
  ///
  /// In en, this message translates to:
  /// **'Made for the gym you are in and the muscles that are rested.'**
  String get obWelcomeSmartHint;

  /// No description provided for @obWelcomeProgress.
  ///
  /// In en, this message translates to:
  /// **'Track your progress'**
  String get obWelcomeProgress;

  /// No description provided for @obWelcomeProgressHint.
  ///
  /// In en, this message translates to:
  /// **'Every set and record, and how you get stronger.'**
  String get obWelcomeProgressHint;

  /// No description provided for @obWelcomeStart.
  ///
  /// In en, this message translates to:
  /// **'Let\'s set you up'**
  String get obWelcomeStart;

  /// No description provided for @obWelcomeTime.
  ///
  /// In en, this message translates to:
  /// **'Takes about a minute. You can change everything later.'**
  String get obWelcomeTime;

  /// No description provided for @obGoalTitle.
  ///
  /// In en, this message translates to:
  /// **'What is your main goal?'**
  String get obGoalTitle;

  /// No description provided for @obGoalHint.
  ///
  /// In en, this message translates to:
  /// **'It helps us suggest the right programs and workouts.'**
  String get obGoalHint;

  /// No description provided for @obGoalLoseFat.
  ///
  /// In en, this message translates to:
  /// **'Lose fat'**
  String get obGoalLoseFat;

  /// No description provided for @obGoalLoseFatHint.
  ///
  /// In en, this message translates to:
  /// **'Train regularly and keep your strength while you lean out.'**
  String get obGoalLoseFatHint;

  /// No description provided for @obGoalGeneral.
  ///
  /// In en, this message translates to:
  /// **'General fitness'**
  String get obGoalGeneral;

  /// No description provided for @obGoalGeneralHint.
  ///
  /// In en, this message translates to:
  /// **'Feel fit, move well and stay healthy.'**
  String get obGoalGeneralHint;

  /// No description provided for @obGoalMuscle.
  ///
  /// In en, this message translates to:
  /// **'Build muscle'**
  String get obGoalMuscle;

  /// No description provided for @obGoalMuscleHint.
  ///
  /// In en, this message translates to:
  /// **'Grow your muscles with enough training volume.'**
  String get obGoalMuscleHint;

  /// No description provided for @obGoalStrength.
  ///
  /// In en, this message translates to:
  /// **'Get stronger'**
  String get obGoalStrength;

  /// No description provided for @obGoalStrengthHint.
  ///
  /// In en, this message translates to:
  /// **'Lift heavier on the big lifts.'**
  String get obGoalStrengthHint;

  /// No description provided for @obExpTitle.
  ///
  /// In en, this message translates to:
  /// **'How long have you been lifting?'**
  String get obExpTitle;

  /// No description provided for @obExpHint.
  ///
  /// In en, this message translates to:
  /// **'So that suggestions start at the right level.'**
  String get obExpHint;

  /// No description provided for @obExpBeginner.
  ///
  /// In en, this message translates to:
  /// **'New to it'**
  String get obExpBeginner;

  /// No description provided for @obExpBeginnerHint.
  ///
  /// In en, this message translates to:
  /// **'Less than a year, or starting today.'**
  String get obExpBeginnerHint;

  /// No description provided for @obExpIntermediate.
  ///
  /// In en, this message translates to:
  /// **'A while'**
  String get obExpIntermediate;

  /// No description provided for @obExpIntermediateHint.
  ///
  /// In en, this message translates to:
  /// **'One to three years of regular training.'**
  String get obExpIntermediateHint;

  /// No description provided for @obExpAdvanced.
  ///
  /// In en, this message translates to:
  /// **'Many years'**
  String get obExpAdvanced;

  /// No description provided for @obExpAdvancedHint.
  ///
  /// In en, this message translates to:
  /// **'More than three years, and you know your numbers.'**
  String get obExpAdvancedHint;

  /// No description provided for @obDaysTitle.
  ///
  /// In en, this message translates to:
  /// **'How many days a week can you train?'**
  String get obDaysTitle;

  /// No description provided for @obDaysHint.
  ///
  /// In en, this message translates to:
  /// **'Be realistic: showing up beats a perfect plan.'**
  String get obDaysHint;

  /// No description provided for @obDaysCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{1 day a week} other{{count} days a week}}'**
  String obDaysCount(int count);

  /// No description provided for @obDays2Hint.
  ///
  /// In en, this message translates to:
  /// **'Full body, twice a week'**
  String get obDays2Hint;

  /// No description provided for @obDays3Hint.
  ///
  /// In en, this message translates to:
  /// **'A classic place to start'**
  String get obDays3Hint;

  /// No description provided for @obDays4Hint.
  ///
  /// In en, this message translates to:
  /// **'Upper and lower body, twice each'**
  String get obDays4Hint;

  /// No description provided for @obDays5Hint.
  ///
  /// In en, this message translates to:
  /// **'More time for every muscle'**
  String get obDays5Hint;

  /// No description provided for @obDays6Hint.
  ///
  /// In en, this message translates to:
  /// **'For the very committed'**
  String get obDays6Hint;

  /// No description provided for @obPlaceTitle.
  ///
  /// In en, this message translates to:
  /// **'Where do you train?'**
  String get obPlaceTitle;

  /// No description provided for @obPlaceHint.
  ///
  /// In en, this message translates to:
  /// **'We set up your gym, so you only see exercises you can do there.'**
  String get obPlaceHint;

  /// No description provided for @obPlaceCommercial.
  ///
  /// In en, this message translates to:
  /// **'Commercial gym'**
  String get obPlaceCommercial;

  /// No description provided for @obPlaceCommercialHint.
  ///
  /// In en, this message translates to:
  /// **'Barbells, machines, cables and dumbbells.'**
  String get obPlaceCommercialHint;

  /// No description provided for @obPlaceHome.
  ///
  /// In en, this message translates to:
  /// **'Home gym'**
  String get obPlaceHome;

  /// No description provided for @obPlaceHomeHint.
  ///
  /// In en, this message translates to:
  /// **'Dumbbells, a bench, bands and a pull-up bar.'**
  String get obPlaceHomeHint;

  /// No description provided for @obPlaceHotel.
  ///
  /// In en, this message translates to:
  /// **'Hotel or travel'**
  String get obPlaceHotel;

  /// No description provided for @obPlaceHotelHint.
  ///
  /// In en, this message translates to:
  /// **'A small gym with dumbbells and a bench.'**
  String get obPlaceHotelHint;

  /// No description provided for @obPlaceBodyweight.
  ///
  /// In en, this message translates to:
  /// **'Bodyweight only'**
  String get obPlaceBodyweight;

  /// No description provided for @obPlaceBodyweightHint.
  ///
  /// In en, this message translates to:
  /// **'No equipment at all.'**
  String get obPlaceBodyweightHint;

  /// No description provided for @obPlaceFooter.
  ///
  /// In en, this message translates to:
  /// **'You can change the equipment any time in Settings → Gyms.'**
  String get obPlaceFooter;

  /// No description provided for @obGymNameCommercial.
  ///
  /// In en, this message translates to:
  /// **'My gym'**
  String get obGymNameCommercial;

  /// No description provided for @obGymNameHome.
  ///
  /// In en, this message translates to:
  /// **'Home gym'**
  String get obGymNameHome;

  /// No description provided for @obGymNameHotel.
  ///
  /// In en, this message translates to:
  /// **'Hotel gym'**
  String get obGymNameHotel;

  /// No description provided for @obGymNameBodyweight.
  ///
  /// In en, this message translates to:
  /// **'Bodyweight'**
  String get obGymNameBodyweight;

  /// No description provided for @obHistoryTitle.
  ///
  /// In en, this message translates to:
  /// **'Bring your history'**
  String get obHistoryTitle;

  /// No description provided for @obHistoryHint.
  ///
  /// In en, this message translates to:
  /// **'Coming from another app? Bring your workouts along, so your records and progress carry over.'**
  String get obHistoryHint;

  /// No description provided for @srcHevyHow.
  ///
  /// In en, this message translates to:
  /// **'In Hevy, go to Profile → Settings → Export & Import Data → Export Workouts, and save the CSV file to Files.'**
  String get srcHevyHow;

  /// No description provided for @srcStrongHow.
  ///
  /// In en, this message translates to:
  /// **'In Strong, go to Profile → Settings → Export Strong Data, and save the CSV file to Files.'**
  String get srcStrongHow;

  /// No description provided for @srcFitNotesHow.
  ///
  /// In en, this message translates to:
  /// **'In FitNotes, go to Settings → Spreadsheet Export and export your workouts as CSV, then save the file to Files.'**
  String get srcFitNotesHow;

  /// No description provided for @srcFitbodHow.
  ///
  /// In en, this message translates to:
  /// **'In Fitbod, go to Settings → Export Workout Data, and save the CSV file to Files.'**
  String get srcFitbodHow;

  /// No description provided for @srcSoreToday.
  ///
  /// In en, this message translates to:
  /// **'SoreToday (old app)'**
  String get srcSoreToday;

  /// No description provided for @srcSoreTodayHow.
  ///
  /// In en, this message translates to:
  /// **'In the old SoreToday app, go to Settings → Export progress and save the file. It brings your program, log and notes.'**
  String get srcSoreTodayHow;

  /// No description provided for @srcSoreTodayCsvHow.
  ///
  /// In en, this message translates to:
  /// **'In Sore Today, go to Settings → Export CSV and save the file. Choose workouts.csv (unzip the export first if it came as a .zip).'**
  String get srcSoreTodayCsvHow;

  /// No description provided for @srcChooseFile.
  ///
  /// In en, this message translates to:
  /// **'Choose export file'**
  String get srcChooseFile;

  /// No description provided for @srcFresh.
  ///
  /// In en, this message translates to:
  /// **'I\'m starting fresh'**
  String get srcFresh;

  /// No description provided for @srcFreshHint.
  ///
  /// In en, this message translates to:
  /// **'Nothing to bring. Your log starts with your first workout.'**
  String get srcFreshHint;

  /// No description provided for @srcImportedTitle.
  ///
  /// In en, this message translates to:
  /// **'Imported from {app}'**
  String srcImportedTitle(String app);

  /// No description provided for @srcImportedWorkouts.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{1 workout} other{{count} workouts}}'**
  String srcImportedWorkouts(int count);

  /// No description provided for @srcImportedExercises.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{1 new exercise} other{{count} new exercises}}'**
  String srcImportedExercises(int count);

  /// No description provided for @srcImportedSets.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{1 set} other{{count} sets}}'**
  String srcImportedSets(int count);

  /// No description provided for @srcScreenTitle.
  ///
  /// In en, this message translates to:
  /// **'Import from another app'**
  String get srcScreenTitle;

  /// No description provided for @srcScreenHint.
  ///
  /// In en, this message translates to:
  /// **'Pick the app your workouts are in. Nothing is saved until you have checked what comes in.'**
  String get srcScreenHint;

  /// No description provided for @obStartTitle.
  ///
  /// In en, this message translates to:
  /// **'How do you want to start?'**
  String get obStartTitle;

  /// No description provided for @obStartHint.
  ///
  /// In en, this message translates to:
  /// **'Pick one. The others stay a tap away on Today.'**
  String get obStartHint;

  /// No description provided for @obStartProgram.
  ///
  /// In en, this message translates to:
  /// **'Follow a ready-made program'**
  String get obStartProgram;

  /// No description provided for @obStartProgramHint.
  ///
  /// In en, this message translates to:
  /// **'Pick a proven plan and the app tells you what to do each day.'**
  String get obStartProgramHint;

  /// No description provided for @obStartSmart.
  ///
  /// In en, this message translates to:
  /// **'Get a smart workout'**
  String get obStartSmart;

  /// No description provided for @obStartSmartHint.
  ///
  /// In en, this message translates to:
  /// **'A fresh workout each day, built from your gym, goal and recovery.'**
  String get obStartSmartHint;

  /// No description provided for @obStartRoutine.
  ///
  /// In en, this message translates to:
  /// **'Build my own routine'**
  String get obStartRoutine;

  /// No description provided for @obStartRoutineHint.
  ///
  /// In en, this message translates to:
  /// **'Choose your exercises and save them as a routine.'**
  String get obStartRoutineHint;

  /// No description provided for @obStartWorkout.
  ///
  /// In en, this message translates to:
  /// **'Just start a workout'**
  String get obStartWorkout;

  /// No description provided for @obStartWorkoutHint.
  ///
  /// In en, this message translates to:
  /// **'Start empty and add exercises as you go.'**
  String get obStartWorkoutHint;

  /// No description provided for @todayMorning.
  ///
  /// In en, this message translates to:
  /// **'Good morning'**
  String get todayMorning;

  /// No description provided for @todayAfternoon.
  ///
  /// In en, this message translates to:
  /// **'Good afternoon'**
  String get todayAfternoon;

  /// No description provided for @todayEvening.
  ///
  /// In en, this message translates to:
  /// **'Good evening'**
  String get todayEvening;

  /// No description provided for @todayStatusNew.
  ///
  /// In en, this message translates to:
  /// **'Let\'s get your first workout in.'**
  String get todayStatusNew;

  /// No description provided for @todayStatusDone.
  ///
  /// In en, this message translates to:
  /// **'Nice work today. Rest well.'**
  String get todayStatusDone;

  /// No description provided for @todayStartTitle.
  ///
  /// In en, this message translates to:
  /// **'Start a workout'**
  String get todayStartTitle;

  /// No description provided for @todayStartBody.
  ///
  /// In en, this message translates to:
  /// **'Start empty and add exercises as you go, or start one of your routines below.'**
  String get todayStartBody;

  /// No description provided for @gsTitle.
  ///
  /// In en, this message translates to:
  /// **'Get started'**
  String get gsTitle;

  /// No description provided for @gsProgress.
  ///
  /// In en, this message translates to:
  /// **'{done} of {total} done'**
  String gsProgress(int done, int total);

  /// No description provided for @gsHide.
  ///
  /// In en, this message translates to:
  /// **'Hide'**
  String get gsHide;

  /// No description provided for @gsGym.
  ///
  /// In en, this message translates to:
  /// **'Set up your gym'**
  String get gsGym;

  /// No description provided for @gsGymHint.
  ///
  /// In en, this message translates to:
  /// **'See only exercises you can do there.'**
  String get gsGymHint;

  /// No description provided for @gsPlan.
  ///
  /// In en, this message translates to:
  /// **'Pick a program or create a routine'**
  String get gsPlan;

  /// No description provided for @gsPlanHint.
  ///
  /// In en, this message translates to:
  /// **'Have a plan ready to start in one tap.'**
  String get gsPlanHint;

  /// No description provided for @gsImport.
  ///
  /// In en, this message translates to:
  /// **'Import your history'**
  String get gsImport;

  /// No description provided for @gsImportHint.
  ///
  /// In en, this message translates to:
  /// **'From Hevy, Strong, FitNotes, Fitbod or SoreToday.'**
  String get gsImportHint;

  /// No description provided for @gsWorkout.
  ///
  /// In en, this message translates to:
  /// **'Log your first workout'**
  String get gsWorkout;

  /// No description provided for @gsWorkoutHint.
  ///
  /// In en, this message translates to:
  /// **'Start one now; add exercises as you go.'**
  String get gsWorkoutHint;

  /// No description provided for @gsDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get gsDone;

  /// No description provided for @rtEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'What is a routine?'**
  String get rtEmptyTitle;

  /// No description provided for @rtEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'A workout you save: your exercises and sets, ready to start in one tap.'**
  String get rtEmptyBody;

  /// No description provided for @rtCreateRoutine.
  ///
  /// In en, this message translates to:
  /// **'Create routine'**
  String get rtCreateRoutine;

  /// No description provided for @settingsSetupAgain.
  ///
  /// In en, this message translates to:
  /// **'Run the setup again'**
  String get settingsSetupAgain;

  /// No description provided for @settingsSetupAgainHint.
  ///
  /// In en, this message translates to:
  /// **'Goal, gym and history, as on the first start.'**
  String get settingsSetupAgainHint;

  /// No description provided for @dayNotFound.
  ///
  /// In en, this message translates to:
  /// **'This day is not part of the program.'**
  String get dayNotFound;

  /// No description provided for @restDayBody.
  ///
  /// In en, this message translates to:
  /// **'Rest day. Nothing to train; recovery is part of the plan.'**
  String get restDayBody;

  /// No description provided for @finishedOn.
  ///
  /// In en, this message translates to:
  /// **'Finished {date}'**
  String finishedOn(String date);

  /// No description provided for @startedOn.
  ///
  /// In en, this message translates to:
  /// **'Started {date}'**
  String startedOn(String date);

  /// No description provided for @setsLoggedTotal.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{1 set logged} other{{count} sets logged}}'**
  String setsLoggedTotal(int count);

  /// No description provided for @viewInHistory.
  ///
  /// In en, this message translates to:
  /// **'view in history'**
  String get viewInHistory;

  /// No description provided for @setsLogged.
  ///
  /// In en, this message translates to:
  /// **'{logged}/{planned} sets'**
  String setsLogged(int logged, int planned);

  /// No description provided for @supersetLabel.
  ///
  /// In en, this message translates to:
  /// **'Superset {group}'**
  String supersetLabel(String group);

  /// No description provided for @workingSets.
  ///
  /// In en, this message translates to:
  /// **'Working sets'**
  String get workingSets;

  /// No description provided for @intensitySets.
  ///
  /// In en, this message translates to:
  /// **'Intensity sets'**
  String get intensitySets;

  /// No description provided for @trainThisNext.
  ///
  /// In en, this message translates to:
  /// **'Train this day next'**
  String get trainThisNext;

  /// No description provided for @resumeToTrainTitle.
  ///
  /// In en, this message translates to:
  /// **'The program is paused'**
  String get resumeToTrainTitle;

  /// No description provided for @resumeToTrainBody.
  ///
  /// In en, this message translates to:
  /// **'Starting this workout resumes the program.'**
  String get resumeToTrainBody;

  /// No description provided for @resumeAndStart.
  ///
  /// In en, this message translates to:
  /// **'Resume and start'**
  String get resumeAndStart;

  /// No description provided for @actionCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get actionCancel;

  /// No description provided for @aboutProgram.
  ///
  /// In en, this message translates to:
  /// **'About the program'**
  String get aboutProgram;

  /// No description provided for @aboutRoutines.
  ///
  /// In en, this message translates to:
  /// **'About the routines'**
  String get aboutRoutines;

  /// No description provided for @programVersion.
  ///
  /// In en, this message translates to:
  /// **'v{version}'**
  String programVersion(String version);

  /// No description provided for @cycleProgress.
  ///
  /// In en, this message translates to:
  /// **'{unit, select, cycle{Run} other{Cycle}} progress'**
  String cycleProgress(String unit);

  /// No description provided for @intensityTechniques.
  ///
  /// In en, this message translates to:
  /// **'Intensity techniques'**
  String get intensityTechniques;

  /// No description provided for @weeklySchedule.
  ///
  /// In en, this message translates to:
  /// **'Weekly schedule'**
  String get weeklySchedule;

  /// No description provided for @weeksTitle.
  ///
  /// In en, this message translates to:
  /// **'{unit, select, cycle{Cycles} other{Weeks}}'**
  String weeksTitle(String unit);

  /// No description provided for @currentWeek.
  ///
  /// In en, this message translates to:
  /// **'Current'**
  String get currentWeek;

  /// No description provided for @manageProgram.
  ///
  /// In en, this message translates to:
  /// **'Manage program'**
  String get manageProgram;

  /// No description provided for @pauseProgram.
  ///
  /// In en, this message translates to:
  /// **'Pause program'**
  String get pauseProgram;

  /// No description provided for @pauseProgramHint.
  ///
  /// In en, this message translates to:
  /// **'For a break or training outside the program. Your place is kept.'**
  String get pauseProgramHint;

  /// No description provided for @resumeProgramHint.
  ///
  /// In en, this message translates to:
  /// **'Go on from where you paused.'**
  String get resumeProgramHint;

  /// No description provided for @startCycleHint.
  ///
  /// In en, this message translates to:
  /// **'Runs the program again from {unit, select, cycle{cycle} other{week}} 1. This {unit, select, cycle{run} other{cycle}} stays in your history.'**
  String startCycleHint(String unit);

  /// No description provided for @restartCycle.
  ///
  /// In en, this message translates to:
  /// **'Restart {unit, select, cycle{run} other{cycle}} {cycle}'**
  String restartCycle(String unit, int cycle);

  /// No description provided for @restartCycleHint.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{Deletes the 1 workout of this {unit, select, cycle{run} other{cycle}} and starts it over.} other{Deletes the {count} workouts of this {unit, select, cycle{run} other{cycle}} and starts it over.}}'**
  String restartCycleHint(String unit, int count);

  /// No description provided for @restartCycleNothing.
  ///
  /// In en, this message translates to:
  /// **'Nothing is logged in this {unit, select, cycle{run} other{cycle}} yet.'**
  String restartCycleNothing(String unit);

  /// No description provided for @programLibrary.
  ///
  /// In en, this message translates to:
  /// **'Programs'**
  String get programLibrary;

  /// No description provided for @programLibraryHint.
  ///
  /// In en, this message translates to:
  /// **'Switch to another program or import one.'**
  String get programLibraryHint;

  /// No description provided for @nextCycleTitle.
  ///
  /// In en, this message translates to:
  /// **'Start {unit, select, cycle{run} other{cycle}} {cycle}?'**
  String nextCycleTitle(String unit, int cycle);

  /// No description provided for @nextCycleBody.
  ///
  /// In en, this message translates to:
  /// **'The program starts again from {unit, select, cycle{cycle} other{week}} 1. Everything you logged in {unit, select, cycle{run} other{cycle}} {cycle} stays in your history.'**
  String nextCycleBody(String unit, int cycle);

  /// No description provided for @nextCycleConfirm.
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get nextCycleConfirm;

  /// No description provided for @restartCycleTitle.
  ///
  /// In en, this message translates to:
  /// **'Restart {unit, select, cycle{run} other{cycle}} {cycle}?'**
  String restartCycleTitle(String unit, int cycle);

  /// No description provided for @restartCycleBody.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{The 1 workout of this {unit, select, cycle{run} other{cycle}} is deleted with every set logged in it.} other{All {count} workouts of this {unit, select, cycle{run} other{cycle}} are deleted with every set logged in them.}} Other {unit, select, cycle{runs} other{cycles}} and your notes stay. This cannot be undone.'**
  String restartCycleBody(String unit, int count);

  /// No description provided for @restartCycleConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete and restart'**
  String get restartCycleConfirm;

  /// No description provided for @noProgramTitle.
  ///
  /// In en, this message translates to:
  /// **'No program yet'**
  String get noProgramTitle;

  /// No description provided for @noProgramBody.
  ///
  /// In en, this message translates to:
  /// **'A program plans your training week by week: which days, which exercises, how many sets and how hard. Pick a ready-made one and the app tells you what to do each day.'**
  String get noProgramBody;

  /// No description provided for @noProgramBrowse.
  ///
  /// In en, this message translates to:
  /// **'Browse programs'**
  String get noProgramBrowse;

  /// No description provided for @importProgram.
  ///
  /// In en, this message translates to:
  /// **'Import from file'**
  String get importProgram;

  /// No description provided for @libraryEmpty.
  ///
  /// In en, this message translates to:
  /// **'No programs on this device yet. Import a program file or a SoreToday export.'**
  String get libraryEmpty;

  /// No description provided for @importNotAProgram.
  ///
  /// In en, this message translates to:
  /// **'This file is neither a program nor a SoreToday export.'**
  String get importNotAProgram;

  /// No description provided for @programActive.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get programActive;

  /// No description provided for @programOptions.
  ///
  /// In en, this message translates to:
  /// **'Program options'**
  String get programOptions;

  /// No description provided for @useProgram.
  ///
  /// In en, this message translates to:
  /// **'Use this program'**
  String get useProgram;

  /// No description provided for @deleteProgram.
  ///
  /// In en, this message translates to:
  /// **'Delete program'**
  String get deleteProgram;

  /// No description provided for @switchProgramTitle.
  ///
  /// In en, this message translates to:
  /// **'Switch to {program}?'**
  String switchProgramTitle(String program);

  /// No description provided for @switchProgramBody.
  ///
  /// In en, this message translates to:
  /// **'{current} keeps its cycle and its log, so you can switch back any time.'**
  String switchProgramBody(String current);

  /// No description provided for @switchProgramBodyFirst.
  ///
  /// In en, this message translates to:
  /// **'It becomes the program you follow.'**
  String get switchProgramBodyFirst;

  /// No description provided for @switchProgramConfirm.
  ///
  /// In en, this message translates to:
  /// **'Switch'**
  String get switchProgramConfirm;

  /// No description provided for @deleteProgramTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete {program}?'**
  String deleteProgramTitle(String program);

  /// No description provided for @deleteProgramBody.
  ///
  /// In en, this message translates to:
  /// **'The program is removed from this device.'**
  String get deleteProgramBody;

  /// No description provided for @deleteProgramBodyLogged.
  ///
  /// In en, this message translates to:
  /// **'The program and your changes to its plan are removed. {count, plural, one{The 1 workout you trained in it stays} other{The {count} workouts you trained in it stay}} in your history.'**
  String deleteProgramBodyLogged(int count);

  /// No description provided for @deleteProgramConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get deleteProgramConfirm;

  /// No description provided for @weekCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{1 week} other{{count} weeks}}'**
  String weekCount(int count);

  /// Length of a program whose weeks are not calendar weeks, e.g. 10 cycles of 10 days.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{1 cycle} other{{count} cycles}} of {days} days'**
  String cycleCount(int count, int days);

  /// No description provided for @trainingDayCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{1 training day} other{{count} training days}}'**
  String trainingDayCount(int count);

  /// Training days of a program whose weeks differ, e.g. 5–6 training days.
  ///
  /// In en, this message translates to:
  /// **'{fewest}–{most} training days'**
  String trainingDayRange(int fewest, int most);

  /// No description provided for @workoutCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{1 workout} other{{count} workouts}}'**
  String workoutCount(int count);

  /// No description provided for @runPosition.
  ///
  /// In en, this message translates to:
  /// **'Cycle {cycle} · Week {week} of {weeks}'**
  String runPosition(int cycle, int week, int weeks);

  /// No description provided for @weekTitle.
  ///
  /// In en, this message translates to:
  /// **'Week {week}'**
  String weekTitle(int week);

  /// No description provided for @programPaused.
  ///
  /// In en, this message translates to:
  /// **'Program paused'**
  String get programPaused;

  /// No description provided for @restDay.
  ///
  /// In en, this message translates to:
  /// **'Rest day'**
  String get restDay;

  /// No description provided for @startWorkout.
  ///
  /// In en, this message translates to:
  /// **'Start workout'**
  String get startWorkout;

  /// No description provided for @continueWorkout.
  ///
  /// In en, this message translates to:
  /// **'Continue workout'**
  String get continueWorkout;

  /// No description provided for @openWorkout.
  ///
  /// In en, this message translates to:
  /// **'Open workout'**
  String get openWorkout;

  /// No description provided for @upNext.
  ///
  /// In en, this message translates to:
  /// **'Up next'**
  String get upNext;

  /// No description provided for @dayDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get dayDone;

  /// No description provided for @dayInProgress.
  ///
  /// In en, this message translates to:
  /// **'In progress'**
  String get dayInProgress;

  /// No description provided for @cycleDoneTitle.
  ///
  /// In en, this message translates to:
  /// **'{unit, select, cycle{Run} other{Cycle}} finished'**
  String cycleDoneTitle(String unit);

  /// No description provided for @importing.
  ///
  /// In en, this message translates to:
  /// **'Importing…'**
  String get importing;

  /// No description provided for @importNotAnExport.
  ///
  /// In en, this message translates to:
  /// **'This file is not a SoreToday export.'**
  String get importNotAnExport;

  /// No description provided for @importFailed.
  ///
  /// In en, this message translates to:
  /// **'The import did not go through. Nothing was changed.'**
  String get importFailed;

  /// No description provided for @importDone.
  ///
  /// In en, this message translates to:
  /// **'Imported {program}: {workouts} workouts, {sets} sets, {notes} notes'**
  String importDone(String program, int workouts, int sets, int notes);

  /// No description provided for @loadFailed.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong while loading your data.'**
  String get loadFailed;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get retry;

  /// No description provided for @plateChangeSettings.
  ///
  /// In en, this message translates to:
  /// **'Change bars and plates'**
  String get plateChangeSettings;

  /// No description provided for @settingsDataResultRoutines.
  ///
  /// In en, this message translates to:
  /// **'Routines'**
  String get settingsDataResultRoutines;

  /// No description provided for @settingsDataResultGyms.
  ///
  /// In en, this message translates to:
  /// **'Gyms'**
  String get settingsDataResultGyms;

  /// No description provided for @warmupCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{1 warm-up} other{{count} warm-ups}}'**
  String warmupCount(int count);

  /// No description provided for @setsTimesReps.
  ///
  /// In en, this message translates to:
  /// **'{count} × {reps}'**
  String setsTimesReps(int count, String reps);

  /// No description provided for @setCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{1 set} other{{count} sets}}'**
  String setCount(int count);

  /// No description provided for @rirTarget.
  ///
  /// In en, this message translates to:
  /// **'RIR {rir}'**
  String rirTarget(String rir);

  /// No description provided for @setTypeWarmup.
  ///
  /// In en, this message translates to:
  /// **'Warm-up'**
  String get setTypeWarmup;

  /// No description provided for @setTypeDrop.
  ///
  /// In en, this message translates to:
  /// **'Drop set'**
  String get setTypeDrop;

  /// No description provided for @setTypePartial.
  ///
  /// In en, this message translates to:
  /// **'Partials'**
  String get setTypePartial;

  /// No description provided for @setTypeHold.
  ///
  /// In en, this message translates to:
  /// **'Hold'**
  String get setTypeHold;

  /// No description provided for @setTypeMyoRep.
  ///
  /// In en, this message translates to:
  /// **'Myo-reps'**
  String get setTypeMyoRep;

  /// No description provided for @setTypeExtension.
  ///
  /// In en, this message translates to:
  /// **'Extension'**
  String get setTypeExtension;

  /// No description provided for @ruleTipUp.
  ///
  /// In en, this message translates to:
  /// **'+{step}: all sets hit {reps}'**
  String ruleTipUp(String step, int reps);

  /// No description provided for @ruleTipDoubleUp.
  ///
  /// In en, this message translates to:
  /// **'+{step}: last set {reps} reps'**
  String ruleTipDoubleUp(String step, int reps);

  /// No description provided for @ruleTipClimb.
  ///
  /// In en, this message translates to:
  /// **'same weight, one more rep'**
  String get ruleTipClimb;

  /// No description provided for @ruleTipHold.
  ///
  /// In en, this message translates to:
  /// **'missed reps, again ({misses} of {limit})'**
  String ruleTipHold(int misses, int limit);

  /// No description provided for @ruleTipReset.
  ///
  /// In en, this message translates to:
  /// **'reset −10 %: {misses, plural, one{missed reps} other{{misses} misses in a row}}'**
  String ruleTipReset(int misses);

  /// No description provided for @ruleTipRepsUp.
  ///
  /// In en, this message translates to:
  /// **'+1 rep: all sets hit {reps}'**
  String ruleTipRepsUp(int reps);

  /// No description provided for @ruleTipRepsHold.
  ///
  /// In en, this message translates to:
  /// **'again, every set to {reps}'**
  String ruleTipRepsHold(int reps);

  /// No description provided for @ruleTipTimeUp.
  ///
  /// In en, this message translates to:
  /// **'+{seconds} s: held every set'**
  String ruleTipTimeUp(int seconds);

  /// No description provided for @ruleTipTimeHold.
  ///
  /// In en, this message translates to:
  /// **'a set came up short, again'**
  String get ruleTipTimeHold;

  /// No description provided for @ruleTipTimeReset.
  ///
  /// In en, this message translates to:
  /// **'reset −10 %: {misses} short in a row'**
  String ruleTipTimeReset(int misses);

  /// No description provided for @ruleRepsTarget.
  ///
  /// In en, this message translates to:
  /// **'{reps} reps'**
  String ruleRepsTarget(int reps);

  /// No description provided for @ruleLabel.
  ///
  /// In en, this message translates to:
  /// **'Progression'**
  String get ruleLabel;

  /// No description provided for @ruleSheetTitle.
  ///
  /// In en, this message translates to:
  /// **'Progression rule'**
  String get ruleSheetTitle;

  /// No description provided for @ruleRoutineHint.
  ///
  /// In en, this message translates to:
  /// **'For every exercise here; one can follow its own.'**
  String get ruleRoutineHint;

  /// No description provided for @ruleNone.
  ///
  /// In en, this message translates to:
  /// **'Classic tips'**
  String get ruleNone;

  /// No description provided for @ruleNoneHelp.
  ///
  /// In en, this message translates to:
  /// **'Tips on every set: next weight and reps from your best sets, as in SoreToday.'**
  String get ruleNoneHelp;

  /// No description provided for @ruleLinear.
  ///
  /// In en, this message translates to:
  /// **'Linear'**
  String get ruleLinear;

  /// No description provided for @ruleLinearHelp.
  ///
  /// In en, this message translates to:
  /// **'All sets hit the target: one step heavier next time.'**
  String get ruleLinearHelp;

  /// No description provided for @ruleDouble.
  ///
  /// In en, this message translates to:
  /// **'Double progression'**
  String get ruleDouble;

  /// No description provided for @ruleDoubleHelp.
  ///
  /// In en, this message translates to:
  /// **'Climb the rep range, then add weight and start at the bottom.'**
  String get ruleDoubleHelp;

  /// No description provided for @ruleGreyskull.
  ///
  /// In en, this message translates to:
  /// **'Greyskull LP'**
  String get ruleGreyskull;

  /// No description provided for @ruleGreyskullHelp.
  ///
  /// In en, this message translates to:
  /// **'Last set to the max; 10+ reps is a double step, a miss −10 %.'**
  String get ruleGreyskullHelp;

  /// No description provided for @ruleTime.
  ///
  /// In en, this message translates to:
  /// **'Add time'**
  String get ruleTime;

  /// No description provided for @ruleTimeHelp.
  ///
  /// In en, this message translates to:
  /// **'Every set held the whole time: 5 s longer next time.'**
  String get ruleTimeHelp;

  /// No description provided for @ruleInheritRoutine.
  ///
  /// In en, this message translates to:
  /// **'Like the routine: {rule}'**
  String ruleInheritRoutine(String rule);

  /// No description provided for @ruleInheritDay.
  ///
  /// In en, this message translates to:
  /// **'Like the day: {rule}'**
  String ruleInheritDay(String rule);

  /// No description provided for @ruleInheritHelp.
  ///
  /// In en, this message translates to:
  /// **'Follows the rule set for all exercises.'**
  String get ruleInheritHelp;

  /// No description provided for @ormTitle.
  ///
  /// In en, this message translates to:
  /// **'Estimated 1RM'**
  String get ormTitle;

  /// No description provided for @ormFrom.
  ///
  /// In en, this message translates to:
  /// **'from {weight} × {reps} · {date}'**
  String ormFrom(String weight, int reps, String date);

  /// No description provided for @ormNone.
  ///
  /// In en, this message translates to:
  /// **'No set of 12 reps or fewer yet.'**
  String get ormNone;

  /// No description provided for @ormCap.
  ///
  /// In en, this message translates to:
  /// **'No estimate above 12 reps.'**
  String get ormCap;

  /// No description provided for @ormCalculator.
  ///
  /// In en, this message translates to:
  /// **'Calculator'**
  String get ormCalculator;

  /// No description provided for @ormWeight.
  ///
  /// In en, this message translates to:
  /// **'Weight ({unit})'**
  String ormWeight(String unit);

  /// No description provided for @ormReps.
  ///
  /// In en, this message translates to:
  /// **'Reps'**
  String get ormReps;

  /// No description provided for @ormResult.
  ///
  /// In en, this message translates to:
  /// **'1RM ≈ {weight}'**
  String ormResult(String weight);

  /// No description provided for @ormTable.
  ///
  /// In en, this message translates to:
  /// **'Loads for 1 to 12 reps'**
  String get ormTable;

  /// No description provided for @ormRepsShort.
  ///
  /// In en, this message translates to:
  /// **'{reps}×'**
  String ormRepsShort(int reps);

  /// No description provided for @tipApply.
  ///
  /// In en, this message translates to:
  /// **'Use this suggestion'**
  String get tipApply;

  /// No description provided for @tipWarmup.
  ///
  /// In en, this message translates to:
  /// **'{percent}% of working weight'**
  String tipWarmup(int percent);

  /// No description provided for @tipWarmupHistory.
  ///
  /// In en, this message translates to:
  /// **'your warm-up last time'**
  String get tipWarmupHistory;

  /// No description provided for @tipWarmupHistoryScaled.
  ///
  /// In en, this message translates to:
  /// **'your warm-up, scaled to today'**
  String get tipWarmupHistoryScaled;

  /// No description provided for @tipWarmupAdjusted.
  ///
  /// In en, this message translates to:
  /// **'follows your warm-up'**
  String get tipWarmupAdjusted;

  /// No description provided for @tipHistoryIncrease.
  ///
  /// In en, this message translates to:
  /// **'top reps last time'**
  String get tipHistoryIncrease;

  /// No description provided for @tipHistoryDecrease.
  ///
  /// In en, this message translates to:
  /// **'under the range last time'**
  String get tipHistoryDecrease;

  /// No description provided for @tipAimHigher.
  ///
  /// In en, this message translates to:
  /// **'{reps, plural, one{more than 1 rep} other{more than {reps} reps}}'**
  String tipAimHigher(int reps);

  /// No description provided for @tipSynced.
  ///
  /// In en, this message translates to:
  /// **'same on every set'**
  String get tipSynced;

  /// No description provided for @tipSessionIncrease.
  ///
  /// In en, this message translates to:
  /// **'last set was light'**
  String get tipSessionIncrease;

  /// No description provided for @tipSessionTopHit.
  ///
  /// In en, this message translates to:
  /// **'last set hit the top'**
  String get tipSessionTopHit;

  /// No description provided for @tipSessionCarry.
  ///
  /// In en, this message translates to:
  /// **'same as your last set'**
  String get tipSessionCarry;

  /// No description provided for @tipSessionDecrease.
  ///
  /// In en, this message translates to:
  /// **'last set fell short'**
  String get tipSessionDecrease;

  /// No description provided for @tipWarmupIncrease.
  ///
  /// In en, this message translates to:
  /// **'strong warm-ups today'**
  String get tipWarmupIncrease;

  /// No description provided for @tipWarmupDecrease.
  ///
  /// In en, this message translates to:
  /// **'lighter warm-ups today'**
  String get tipWarmupDecrease;

  /// No description provided for @tipWarmupBased.
  ///
  /// In en, this message translates to:
  /// **'from today\'s warm-ups'**
  String get tipWarmupBased;

  /// No description provided for @tipDeload.
  ///
  /// In en, this message translates to:
  /// **'deload, {percent}% of usual'**
  String tipDeload(int percent);

  /// Under a suggested weight kept at last time's for the day's Readiness.
  ///
  /// In en, this message translates to:
  /// **'kept for Readiness'**
  String get tipReadinessHold;

  /// Under a suggested weight made a little lighter for a low Readiness day.
  ///
  /// In en, this message translates to:
  /// **'lighter today'**
  String get tipReadinessLighter;

  /// Why a weight is suggested: the plan's percentage of the lifter's one-rep max, e.g. 75% of your 120 kg max.
  ///
  /// In en, this message translates to:
  /// **'{percent}% of your {max} max'**
  String tipPercent(String percent, String max);

  /// No description provided for @percentShare.
  ///
  /// In en, this message translates to:
  /// **'{percent}%'**
  String percentShare(String percent);

  /// A planned load while the lifter's one-rep max is not known.
  ///
  /// In en, this message translates to:
  /// **'{percent}% 1RM'**
  String percentOfMax(String percent);

  /// A planned load counted from the one-rep max of another exercise.
  ///
  /// In en, this message translates to:
  /// **'{percent}% of {exercise}'**
  String percentOfExercise(String percent, String exercise);

  /// No description provided for @tipAfterBreak.
  ///
  /// In en, this message translates to:
  /// **'back from a break'**
  String get tipAfterBreak;

  /// No description provided for @tipDerived.
  ///
  /// In en, this message translates to:
  /// **'{percent}% of working set'**
  String tipDerived(int percent);

  /// No description provided for @tipDerivedSame.
  ///
  /// In en, this message translates to:
  /// **'same as working set'**
  String get tipDerivedSame;

  /// No description provided for @tipDeloadBanner.
  ///
  /// In en, this message translates to:
  /// **'Deload · RIR {rir} or more. Go lighter today.'**
  String tipDeloadBanner(String rir);

  /// No description provided for @tipBreakBanner.
  ///
  /// In en, this message translates to:
  /// **'{days} days since your last workout. Don\'t add weight yet.'**
  String tipBreakBanner(int days);

  /// No description provided for @tipReferenceUse.
  ///
  /// In en, this message translates to:
  /// **'Use as new reference'**
  String get tipReferenceUse;

  /// No description provided for @tipReferenceUndo.
  ///
  /// In en, this message translates to:
  /// **'New reference · Undo'**
  String get tipReferenceUndo;

  /// No description provided for @tipReferenceTitle.
  ///
  /// In en, this message translates to:
  /// **'Use today as the new reference?'**
  String get tipReferenceTitle;

  /// No description provided for @tipReferenceBody.
  ///
  /// In en, this message translates to:
  /// **'Tips for {exercise} will count from today\'s workout on. Your older results stay in the history.'**
  String tipReferenceBody(String exercise);

  /// No description provided for @tipReferenceConfirm.
  ///
  /// In en, this message translates to:
  /// **'Use'**
  String get tipReferenceConfirm;

  /// No description provided for @weeklyProgressTitle.
  ///
  /// In en, this message translates to:
  /// **'Against last week'**
  String get weeklyProgressTitle;

  /// No description provided for @weeklyProgressBody.
  ///
  /// In en, this message translates to:
  /// **'Last working set, same day:\nWeek {previousWeek}: {previousWeight}\nWeek {week}: {weight}\nChange: {change}'**
  String weeklyProgressBody(
    int previousWeek,
    String previousWeight,
    int week,
    String weight,
    String change,
  );

  /// No description provided for @refTitle.
  ///
  /// In en, this message translates to:
  /// **'Progress reference'**
  String get refTitle;

  /// No description provided for @refAll.
  ///
  /// In en, this message translates to:
  /// **'All your workouts count for the tips and the values shown in empty sets.'**
  String get refAll;

  /// No description provided for @refFrom.
  ///
  /// In en, this message translates to:
  /// **'Counts from the workout of {date}. Earlier workouts are left out of the tips and the values shown in empty sets; they stay in the history.'**
  String refFrom(String date);

  /// No description provided for @refClear.
  ///
  /// In en, this message translates to:
  /// **'Count all'**
  String get refClear;

  /// No description provided for @refMove.
  ///
  /// In en, this message translates to:
  /// **'Move'**
  String get refMove;

  /// No description provided for @refChoose.
  ///
  /// In en, this message translates to:
  /// **'Choose workout'**
  String get refChoose;

  /// No description provided for @refPickTitle.
  ///
  /// In en, this message translates to:
  /// **'Count from which workout?'**
  String get refPickTitle;

  /// No description provided for @refPickHint.
  ///
  /// In en, this message translates to:
  /// **'This workout and the ones after it count; earlier ones are ignored.'**
  String get refPickHint;

  /// No description provided for @plateButton.
  ///
  /// In en, this message translates to:
  /// **'Plates'**
  String get plateButton;

  /// No description provided for @plateTitle.
  ///
  /// In en, this message translates to:
  /// **'Plates'**
  String get plateTitle;

  /// No description provided for @plateEzBar.
  ///
  /// In en, this message translates to:
  /// **'EZ bar'**
  String get plateEzBar;

  /// No description provided for @plateSmithBar.
  ///
  /// In en, this message translates to:
  /// **'Smith machine bar'**
  String get plateSmithBar;

  /// No description provided for @plateTrapBar.
  ///
  /// In en, this message translates to:
  /// **'Trap bar'**
  String get plateTrapBar;

  /// No description provided for @plateNoBar.
  ///
  /// In en, this message translates to:
  /// **'No bar'**
  String get plateNoBar;

  /// No description provided for @plateSum.
  ///
  /// In en, this message translates to:
  /// **'{bar} + {side} a side'**
  String plateSum(String bar, String side);

  /// No description provided for @platePerSide.
  ///
  /// In en, this message translates to:
  /// **'Per side'**
  String get platePerSide;

  /// No description provided for @platePerSideDumbbell.
  ///
  /// In en, this message translates to:
  /// **'Per side of the dumbbell'**
  String get platePerSideDumbbell;

  /// No description provided for @plateNone.
  ///
  /// In en, this message translates to:
  /// **'No plates, just the bar.'**
  String get plateNone;

  /// No description provided for @plateCount.
  ///
  /// In en, this message translates to:
  /// **'{count} × {plate}'**
  String plateCount(int count, String plate);

  /// No description provided for @plateNotExact.
  ///
  /// In en, this message translates to:
  /// **'{weight} can\'t be loaded with your plates.'**
  String plateNotExact(String weight);

  /// No description provided for @plateUnderBar.
  ///
  /// In en, this message translates to:
  /// **'{weight} is lighter than the empty bar.'**
  String plateUnderBar(String weight);

  /// No description provided for @plateUse.
  ///
  /// In en, this message translates to:
  /// **'Use {weight}'**
  String plateUse(String weight);

  /// No description provided for @workoutProgress.
  ///
  /// In en, this message translates to:
  /// **'{done} of {total} sets'**
  String workoutProgress(int done, int total);

  /// No description provided for @workoutMenu.
  ///
  /// In en, this message translates to:
  /// **'Workout actions'**
  String get workoutMenu;

  /// No description provided for @workoutEmpty.
  ///
  /// In en, this message translates to:
  /// **'Nothing is planned for this workout.'**
  String get workoutEmpty;

  /// No description provided for @workoutGone.
  ///
  /// In en, this message translates to:
  /// **'This workout no longer exists.'**
  String get workoutGone;

  /// No description provided for @resetWorkout.
  ///
  /// In en, this message translates to:
  /// **'Reset workout'**
  String get resetWorkout;

  /// No description provided for @resetWorkoutTitle.
  ///
  /// In en, this message translates to:
  /// **'Start this workout over?'**
  String get resetWorkoutTitle;

  /// No description provided for @resetWorkoutBody.
  ///
  /// In en, this message translates to:
  /// **'Everything logged, skipped or swapped in it will be removed.'**
  String get resetWorkoutBody;

  /// No description provided for @summaryTitle.
  ///
  /// In en, this message translates to:
  /// **'Summary'**
  String get summaryTitle;

  /// No description provided for @summaryDuration.
  ///
  /// In en, this message translates to:
  /// **'Time'**
  String get summaryDuration;

  /// No description provided for @summaryVolume.
  ///
  /// In en, this message translates to:
  /// **'Volume'**
  String get summaryVolume;

  /// No description provided for @summaryExercises.
  ///
  /// In en, this message translates to:
  /// **'Exercises'**
  String get summaryExercises;

  /// No description provided for @summarySets.
  ///
  /// In en, this message translates to:
  /// **'Sets'**
  String get summarySets;

  /// No description provided for @summaryRecords.
  ///
  /// In en, this message translates to:
  /// **'New best: {names}'**
  String summaryRecords(String names);

  /// No description provided for @sheetCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get sheetCancel;

  /// No description provided for @sheetSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get sheetSave;

  /// No description provided for @sheetDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get sheetDone;

  /// No description provided for @setsDone.
  ///
  /// In en, this message translates to:
  /// **'{done}/{total}'**
  String setsDone(int done, int total);

  /// No description provided for @badgeAlternative.
  ///
  /// In en, this message translates to:
  /// **'Alt'**
  String get badgeAlternative;

  /// No description provided for @badgeSuperset.
  ///
  /// In en, this message translates to:
  /// **'SS {position}/{total}'**
  String badgeSuperset(int position, int total);

  /// No description provided for @badgeSkipped.
  ///
  /// In en, this message translates to:
  /// **'Skipped'**
  String get badgeSkipped;

  /// No description provided for @badgeCompleted.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get badgeCompleted;

  /// No description provided for @supersetGroupLabel.
  ///
  /// In en, this message translates to:
  /// **'Superset'**
  String get supersetGroupLabel;

  /// No description provided for @supersetWithRest.
  ///
  /// In en, this message translates to:
  /// **'Superset · rest {rest} after the round'**
  String supersetWithRest(String rest);

  /// No description provided for @exerciseMenu.
  ///
  /// In en, this message translates to:
  /// **'Exercise actions'**
  String get exerciseMenu;

  /// No description provided for @actionSwap.
  ///
  /// In en, this message translates to:
  /// **'Swap'**
  String get actionSwap;

  /// No description provided for @actionEquipmentTaken.
  ///
  /// In en, this message translates to:
  /// **'Equipment taken'**
  String get actionEquipmentTaken;

  /// No description provided for @takenTitle.
  ///
  /// In en, this message translates to:
  /// **'{equipment} taken'**
  String takenTitle(String equipment);

  /// No description provided for @takenSetsToDo.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{{name} · 1 set to do} other{{name} · {count} sets to do}}'**
  String takenSetsToDo(String name, int count);

  /// No description provided for @takenLater.
  ///
  /// In en, this message translates to:
  /// **'Later in this workout'**
  String get takenLater;

  /// No description provided for @takenDoFirst.
  ///
  /// In en, this message translates to:
  /// **'Do {name} first'**
  String takenDoFirst(String name);

  /// No description provided for @takenThenBack.
  ///
  /// In en, this message translates to:
  /// **'Then back to {name}'**
  String takenThenBack(String name);

  /// No description provided for @takenInstead.
  ///
  /// In en, this message translates to:
  /// **'Something else now'**
  String get takenInstead;

  /// No description provided for @takenLastTime.
  ///
  /// In en, this message translates to:
  /// **'last time {set}'**
  String takenLastTime(String set);

  /// No description provided for @takenNotDone.
  ///
  /// In en, this message translates to:
  /// **'not done yet'**
  String get takenNotDone;

  /// No description provided for @takenSwapped.
  ///
  /// In en, this message translates to:
  /// **'Swapped for this workout'**
  String get takenSwapped;

  /// No description provided for @takenMoved.
  ///
  /// In en, this message translates to:
  /// **'{name} comes after {first}'**
  String takenMoved(String name, String first);

  /// No description provided for @actionLogging.
  ///
  /// In en, this message translates to:
  /// **'How sets are logged'**
  String get actionLogging;

  /// No description provided for @actionEditSets.
  ///
  /// In en, this message translates to:
  /// **'Edit sets'**
  String get actionEditSets;

  /// No description provided for @editScopeTitle.
  ///
  /// In en, this message translates to:
  /// **'Keep this change for'**
  String get editScopeTitle;

  /// No description provided for @editScopeToday.
  ///
  /// In en, this message translates to:
  /// **'Today only'**
  String get editScopeToday;

  /// No description provided for @editScopeRoutine.
  ///
  /// In en, this message translates to:
  /// **'Today and the routine'**
  String get editScopeRoutine;

  /// No description provided for @editScopeProgram.
  ///
  /// In en, this message translates to:
  /// **'Today and later workouts of the program'**
  String get editScopeProgram;

  /// No description provided for @editScopeProgramDetail.
  ///
  /// In en, this message translates to:
  /// **'Later weeks keep their own planned sets. A changed RIR target moves by the same step in each week; other changes apply where a week planned the same as today.'**
  String get editScopeProgramDetail;

  /// No description provided for @actionAddNote.
  ///
  /// In en, this message translates to:
  /// **'Add note'**
  String get actionAddNote;

  /// No description provided for @actionVideo.
  ///
  /// In en, this message translates to:
  /// **'Video'**
  String get actionVideo;

  /// Exercise menu in a workout: opens every earlier workout of the exercise.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get actionExerciseHistory;

  /// No description provided for @actionSkip.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get actionSkip;

  /// No description provided for @skipExercise.
  ///
  /// In en, this message translates to:
  /// **'Skip exercise'**
  String get skipExercise;

  /// No description provided for @actionUnskip.
  ///
  /// In en, this message translates to:
  /// **'Do it after all'**
  String get actionUnskip;

  /// No description provided for @actionCompleteExercise.
  ///
  /// In en, this message translates to:
  /// **'Complete exercise'**
  String get actionCompleteExercise;

  /// No description provided for @actionReopenExercise.
  ///
  /// In en, this message translates to:
  /// **'Reopen exercise'**
  String get actionReopenExercise;

  /// No description provided for @actionResetExercise.
  ///
  /// In en, this message translates to:
  /// **'Reset'**
  String get actionResetExercise;

  /// No description provided for @resetExerciseTitle.
  ///
  /// In en, this message translates to:
  /// **'Reset this exercise?'**
  String get resetExerciseTitle;

  /// No description provided for @resetExerciseBody.
  ///
  /// In en, this message translates to:
  /// **'Its logged sets in this workout will be removed.'**
  String get resetExerciseBody;

  /// No description provided for @actionRemoveFromWorkout.
  ///
  /// In en, this message translates to:
  /// **'Remove from workout'**
  String get actionRemoveFromWorkout;

  /// No description provided for @removeExerciseTitle.
  ///
  /// In en, this message translates to:
  /// **'Remove {name}?'**
  String removeExerciseTitle(String name);

  /// No description provided for @removeExerciseBody.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 logged set will be discarded.} other{{count} logged sets will be discarded.}} The program keeps the exercise.'**
  String removeExerciseBody(int count);

  /// No description provided for @sectionWarmup.
  ///
  /// In en, this message translates to:
  /// **'Warm-up'**
  String get sectionWarmup;

  /// No description provided for @sectionWorking.
  ///
  /// In en, this message translates to:
  /// **'Working sets'**
  String get sectionWorking;

  /// No description provided for @addSet.
  ///
  /// In en, this message translates to:
  /// **'Add set'**
  String get addSet;

  /// No description provided for @removeSet.
  ///
  /// In en, this message translates to:
  /// **'Remove set'**
  String get removeSet;

  /// No description provided for @removeSetSwipe.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get removeSetSwipe;

  /// Behind a set row swiped to the right: a copy of the set goes in after it.
  ///
  /// In en, this message translates to:
  /// **'Duplicate'**
  String get duplicateSetSwipe;

  /// No description provided for @setRemoved.
  ///
  /// In en, this message translates to:
  /// **'Set removed'**
  String get setRemoved;

  /// No description provided for @nextExercise.
  ///
  /// In en, this message translates to:
  /// **'Next exercise'**
  String get nextExercise;

  /// No description provided for @startRest.
  ///
  /// In en, this message translates to:
  /// **'Rest {time}'**
  String startRest(String time);

  /// No description provided for @restTaken.
  ///
  /// In en, this message translates to:
  /// **'rested {time}'**
  String restTaken(String time);

  /// No description provided for @secondsShort.
  ///
  /// In en, this message translates to:
  /// **'{seconds} s'**
  String secondsShort(int seconds);

  /// No description provided for @minutesShort.
  ///
  /// In en, this message translates to:
  /// **'{minutes} min'**
  String minutesShort(int minutes);

  /// No description provided for @minutesClock.
  ///
  /// In en, this message translates to:
  /// **'{time} min'**
  String minutesClock(String time);

  /// No description provided for @hoursMinutesShort.
  ///
  /// In en, this message translates to:
  /// **'{hours} h {minutes} min'**
  String hoursMinutesShort(int hours, String minutes);

  /// No description provided for @weightChangeHint.
  ///
  /// In en, this message translates to:
  /// **'{change} weight'**
  String weightChangeHint(String change);

  /// No description provided for @holdSecondsIn.
  ///
  /// In en, this message translates to:
  /// **'{seconds} s hold, {position}'**
  String holdSecondsIn(int seconds, String position);

  /// No description provided for @tempoHint.
  ///
  /// In en, this message translates to:
  /// **'tempo {tempo}'**
  String tempoHint(String tempo);

  /// No description provided for @effortLight.
  ///
  /// In en, this message translates to:
  /// **'light'**
  String get effortLight;

  /// No description provided for @effortModerate.
  ///
  /// In en, this message translates to:
  /// **'moderate'**
  String get effortModerate;

  /// No description provided for @effortHeavy.
  ///
  /// In en, this message translates to:
  /// **'heavy'**
  String get effortHeavy;

  /// No description provided for @romPartialStretched.
  ///
  /// In en, this message translates to:
  /// **'partials in the stretch'**
  String get romPartialStretched;

  /// No description provided for @romPartialShortened.
  ///
  /// In en, this message translates to:
  /// **'partials in the squeeze'**
  String get romPartialShortened;

  /// No description provided for @romFull.
  ///
  /// In en, this message translates to:
  /// **'full range'**
  String get romFull;

  /// No description provided for @positionStretched.
  ///
  /// In en, this message translates to:
  /// **'stretched'**
  String get positionStretched;

  /// No description provided for @positionContracted.
  ///
  /// In en, this message translates to:
  /// **'contracted'**
  String get positionContracted;

  /// No description provided for @notesPill.
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get notesPill;

  /// No description provided for @notesCount.
  ///
  /// In en, this message translates to:
  /// **'Notes · {count}'**
  String notesCount(int count);

  /// No description provided for @notesTitle.
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get notesTitle;

  /// No description provided for @notesEmpty.
  ///
  /// In en, this message translates to:
  /// **'No notes on this exercise yet.'**
  String get notesEmpty;

  /// No description provided for @notePosition.
  ///
  /// In en, this message translates to:
  /// **'cycle {cycle}, week {week}'**
  String notePosition(int cycle, int week);

  /// No description provided for @noteEdited.
  ///
  /// In en, this message translates to:
  /// **'edited'**
  String get noteEdited;

  /// No description provided for @editNote.
  ///
  /// In en, this message translates to:
  /// **'Edit note'**
  String get editNote;

  /// No description provided for @deleteNote.
  ///
  /// In en, this message translates to:
  /// **'Delete note'**
  String get deleteNote;

  /// No description provided for @deleteNoteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete this note?'**
  String get deleteNoteTitle;

  /// No description provided for @deleteNoteBody.
  ///
  /// In en, this message translates to:
  /// **'It cannot be brought back.'**
  String get deleteNoteBody;

  /// No description provided for @noteHint.
  ///
  /// In en, this message translates to:
  /// **'How it went, a machine setting to remember…'**
  String get noteHint;

  /// No description provided for @alternativesPill.
  ///
  /// In en, this message translates to:
  /// **'Alternatives'**
  String get alternativesPill;

  /// No description provided for @alternativesTitle.
  ///
  /// In en, this message translates to:
  /// **'Swap exercise'**
  String get alternativesTitle;

  /// No description provided for @alternativesFor.
  ///
  /// In en, this message translates to:
  /// **'Instead of {name}'**
  String alternativesFor(String name);

  /// No description provided for @alternativeCurrent.
  ///
  /// In en, this message translates to:
  /// **'Now'**
  String get alternativeCurrent;

  /// No description provided for @alternativeOriginal.
  ///
  /// In en, this message translates to:
  /// **'Program'**
  String get alternativeOriginal;

  /// No description provided for @alternativesEmpty.
  ///
  /// In en, this message translates to:
  /// **'The plan has no alternatives for this exercise.'**
  String get alternativesEmpty;

  /// No description provided for @swapThisWorkout.
  ///
  /// In en, this message translates to:
  /// **'This workout'**
  String get swapThisWorkout;

  /// No description provided for @swapFromNowOn.
  ///
  /// In en, this message translates to:
  /// **'From now on'**
  String get swapFromNowOn;

  /// No description provided for @customExercise.
  ///
  /// In en, this message translates to:
  /// **'Custom exercise'**
  String get customExercise;

  /// No description provided for @inputWeight.
  ///
  /// In en, this message translates to:
  /// **'Weight'**
  String get inputWeight;

  /// No description provided for @restKindSet.
  ///
  /// In en, this message translates to:
  /// **'Rest'**
  String get restKindSet;

  /// No description provided for @restKindWarmup.
  ///
  /// In en, this message translates to:
  /// **'Warm-up rest'**
  String get restKindWarmup;

  /// No description provided for @restAlertsTitle.
  ///
  /// In en, this message translates to:
  /// **'Rest timer alerts'**
  String get restAlertsTitle;

  /// No description provided for @restAlertsBody.
  ///
  /// In en, this message translates to:
  /// **'Get a notification when your rest is over, even with the app in the background.'**
  String get restAlertsBody;

  /// No description provided for @restAlertsLater.
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get restAlertsLater;

  /// No description provided for @restAlertsAllow.
  ///
  /// In en, this message translates to:
  /// **'Turn on'**
  String get restAlertsAllow;

  /// No description provided for @restKindSuperset.
  ///
  /// In en, this message translates to:
  /// **'Superset rest'**
  String get restKindSuperset;

  /// No description provided for @restShorter.
  ///
  /// In en, this message translates to:
  /// **'−15 s'**
  String get restShorter;

  /// No description provided for @restLonger.
  ///
  /// In en, this message translates to:
  /// **'+15 s'**
  String get restLonger;

  /// No description provided for @restSkip.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get restSkip;

  /// No description provided for @restMinimise.
  ///
  /// In en, this message translates to:
  /// **'Shrink timer'**
  String get restMinimise;

  /// No description provided for @restExpand.
  ///
  /// In en, this message translates to:
  /// **'Show timer'**
  String get restExpand;

  /// No description provided for @restOverTitle.
  ///
  /// In en, this message translates to:
  /// **'Rest is over'**
  String get restOverTitle;

  /// No description provided for @restRunningTitle.
  ///
  /// In en, this message translates to:
  /// **'Resting'**
  String get restRunningTitle;

  /// No description provided for @restRunningBody.
  ///
  /// In en, this message translates to:
  /// **'The timer beeps when the rest is over.'**
  String get restRunningBody;

  /// No description provided for @restOverBody.
  ///
  /// In en, this message translates to:
  /// **'Time for the next set.'**
  String get restOverBody;

  /// No description provided for @restOverBodyFor.
  ///
  /// In en, this message translates to:
  /// **'Next set: {name}'**
  String restOverBodyFor(String name);

  /// No description provided for @finishWorkout.
  ///
  /// In en, this message translates to:
  /// **'Finish workout'**
  String get finishWorkout;

  /// No description provided for @workoutFinished.
  ///
  /// In en, this message translates to:
  /// **'Workout finished'**
  String get workoutFinished;

  /// No description provided for @reopenWorkout.
  ///
  /// In en, this message translates to:
  /// **'Reopen'**
  String get reopenWorkout;

  /// No description provided for @workoutEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get workoutEdit;

  /// No description provided for @workoutEditing.
  ///
  /// In en, this message translates to:
  /// **'Editing'**
  String get workoutEditing;

  /// No description provided for @workoutEditDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get workoutEditDone;

  /// No description provided for @workoutTimesAction.
  ///
  /// In en, this message translates to:
  /// **'Date & time'**
  String get workoutTimesAction;

  /// No description provided for @workoutTimesTitle.
  ///
  /// In en, this message translates to:
  /// **'Date and duration'**
  String get workoutTimesTitle;

  /// No description provided for @workoutTimesHint.
  ///
  /// In en, this message translates to:
  /// **'The sets move with the workout. History, records and tips count it at the new date.'**
  String get workoutTimesHint;

  /// No description provided for @workoutTimesDay.
  ///
  /// In en, this message translates to:
  /// **'Day'**
  String get workoutTimesDay;

  /// No description provided for @workoutTimesStart.
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get workoutTimesStart;

  /// No description provided for @workoutTimesDuration.
  ///
  /// In en, this message translates to:
  /// **'Duration'**
  String get workoutTimesDuration;

  /// No description provided for @workoutTimesShorter.
  ///
  /// In en, this message translates to:
  /// **'5 minutes shorter'**
  String get workoutTimesShorter;

  /// No description provided for @workoutTimesLonger.
  ///
  /// In en, this message translates to:
  /// **'5 minutes longer'**
  String get workoutTimesLonger;

  /// No description provided for @workoutTimesMinutes.
  ///
  /// In en, this message translates to:
  /// **'{minutes} min'**
  String workoutTimesMinutes(int minutes);

  /// No description provided for @freeWorkout.
  ///
  /// In en, this message translates to:
  /// **'Workout'**
  String get freeWorkout;

  /// No description provided for @columnSet.
  ///
  /// In en, this message translates to:
  /// **'Set'**
  String get columnSet;

  /// Head of the target column of a set table that has a column of its own for last time
  ///
  /// In en, this message translates to:
  /// **'Target'**
  String get columnTarget;

  /// Head of the column with what was done in the set last time
  ///
  /// In en, this message translates to:
  /// **'Last time'**
  String get columnLastTime;

  /// No description provided for @columnPlan.
  ///
  /// In en, this message translates to:
  /// **'Target · last'**
  String get columnPlan;

  /// No description provided for @columnWeight.
  ///
  /// In en, this message translates to:
  /// **'kg'**
  String get columnWeight;

  /// No description provided for @columnWeightText.
  ///
  /// In en, this message translates to:
  /// **'Load'**
  String get columnWeightText;

  /// Weight column of a bodyweight exercise: the weight added to the body, in the lifter's unit (+kg).
  ///
  /// In en, this message translates to:
  /// **'+{unit}'**
  String columnAddedWeight(String unit);

  /// Short for bodyweight: a bodyweight exercise done with no added weight, as in BW × 12.
  ///
  /// In en, this message translates to:
  /// **'BW'**
  String get bodyweightLoad;

  /// A bodyweight exercise done with added weight, as in BW +10 × 8.
  ///
  /// In en, this message translates to:
  /// **'BW +{load}'**
  String bodyweightPlus(String load);

  /// No description provided for @columnReps.
  ///
  /// In en, this message translates to:
  /// **'Reps'**
  String get columnReps;

  /// No description provided for @columnSeconds.
  ///
  /// In en, this message translates to:
  /// **'Sec'**
  String get columnSeconds;

  /// No description provided for @columnRir.
  ///
  /// In en, this message translates to:
  /// **'RIR'**
  String get columnRir;

  /// No description provided for @lastTime.
  ///
  /// In en, this message translates to:
  /// **'Last time · {date}'**
  String lastTime(String date);

  /// No description provided for @lastTimeAt.
  ///
  /// In en, this message translates to:
  /// **'Last time · {date} · week {week}'**
  String lastTimeAt(String date, int week);

  /// No description provided for @firstTime.
  ///
  /// In en, this message translates to:
  /// **'First time on this exercise'**
  String get firstTime;

  /// No description provided for @previousSet.
  ///
  /// In en, this message translates to:
  /// **'last {value}'**
  String previousSet(String value);

  /// No description provided for @restLabel.
  ///
  /// In en, this message translates to:
  /// **'Rest {rest}'**
  String restLabel(String rest);

  /// No description provided for @yourNote.
  ///
  /// In en, this message translates to:
  /// **'Your note · {date}'**
  String yourNote(String date);

  /// No description provided for @outsidePlan.
  ///
  /// In en, this message translates to:
  /// **'Outside the plan'**
  String get outsidePlan;

  /// No description provided for @logSet.
  ///
  /// In en, this message translates to:
  /// **'Log set'**
  String get logSet;

  /// No description provided for @unlogSet.
  ///
  /// In en, this message translates to:
  /// **'Take set back'**
  String get unlogSet;

  /// No description provided for @holdSeconds.
  ///
  /// In en, this message translates to:
  /// **'{seconds} s hold'**
  String holdSeconds(int seconds);

  /// No description provided for @unknownExercise.
  ///
  /// In en, this message translates to:
  /// **'Unknown exercise'**
  String get unknownExercise;

  /// No description provided for @extRowTitle.
  ///
  /// In en, this message translates to:
  /// **'Import from another app'**
  String get extRowTitle;

  /// No description provided for @extRowHint.
  ///
  /// In en, this message translates to:
  /// **'Hevy, Strong, FitNotes, Fitbod, a Sore Today CSV or the old SoreToday app'**
  String get extRowHint;

  /// No description provided for @extPreviewTitle.
  ///
  /// In en, this message translates to:
  /// **'Import from {app}'**
  String extPreviewTitle(String app);

  /// No description provided for @extPreviewIntro.
  ///
  /// In en, this message translates to:
  /// **'Nothing is saved yet. Check what comes in, then import. The workouts come in outside any program, under their names in {app}.'**
  String extPreviewIntro(String app);

  /// No description provided for @extGroupContents.
  ///
  /// In en, this message translates to:
  /// **'What comes in'**
  String get extGroupContents;

  /// No description provided for @extWorkouts.
  ///
  /// In en, this message translates to:
  /// **'Workouts'**
  String get extWorkouts;

  /// No description provided for @extSets.
  ///
  /// In en, this message translates to:
  /// **'Sets'**
  String get extSets;

  /// No description provided for @extDates.
  ///
  /// In en, this message translates to:
  /// **'Dates'**
  String get extDates;

  /// No description provided for @extDateRange.
  ///
  /// In en, this message translates to:
  /// **'{from} – {to}'**
  String extDateRange(String from, String to);

  /// No description provided for @extMatched.
  ///
  /// In en, this message translates to:
  /// **'Exercises found'**
  String get extMatched;

  /// No description provided for @extCreated.
  ///
  /// In en, this message translates to:
  /// **'New exercises of your own'**
  String get extCreated;

  /// No description provided for @extWalksGroup.
  ///
  /// In en, this message translates to:
  /// **'Walks'**
  String get extWalksGroup;

  /// No description provided for @extWalks.
  ///
  /// In en, this message translates to:
  /// **'Include walks'**
  String get extWalks;

  /// No description provided for @extWalksHint.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{1 workout of the file is only a walk.} other{{count} workouts of the file are only a walk.}}'**
  String extWalksHint(int count);

  /// No description provided for @extUnitGroup.
  ///
  /// In en, this message translates to:
  /// **'Weight unit'**
  String get extUnitGroup;

  /// No description provided for @extUnitHint.
  ///
  /// In en, this message translates to:
  /// **'The file does not say which unit its weights are in. Pick the one they were logged in.'**
  String get extUnitHint;

  /// No description provided for @extUnitKg.
  ///
  /// In en, this message translates to:
  /// **'kg'**
  String get extUnitKg;

  /// No description provided for @extUnitLb.
  ///
  /// In en, this message translates to:
  /// **'lb'**
  String get extUnitLb;

  /// No description provided for @extDistanceNote.
  ///
  /// In en, this message translates to:
  /// **'This app does not keep distances yet: {count, plural, one{1 set loses its distance} other{{count} sets lose their distance}}. Weight, reps and time come in.'**
  String extDistanceNote(int count);

  /// No description provided for @extSkippedNote.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{1 row has} other{{count} rows have}} no date, no exercise or nothing measured and stays out.'**
  String extSkippedNote(int count);

  /// No description provided for @extUnmatchedGroup.
  ///
  /// In en, this message translates to:
  /// **'Not found in the library ({count})'**
  String extUnmatchedGroup(int count);

  /// No description provided for @extUnmatchedBody.
  ///
  /// In en, this message translates to:
  /// **'Each becomes an exercise of your own. Where you know which exercise it is, pick it instead.'**
  String get extUnmatchedBody;

  /// No description provided for @extBecomesOwn.
  ///
  /// In en, this message translates to:
  /// **'new exercise of your own'**
  String get extBecomesOwn;

  /// No description provided for @extPickedAs.
  ///
  /// In en, this message translates to:
  /// **'as {name}'**
  String extPickedAs(String name);

  /// No description provided for @extPick.
  ///
  /// In en, this message translates to:
  /// **'Pick'**
  String get extPick;

  /// No description provided for @extUnpick.
  ///
  /// In en, this message translates to:
  /// **'Keep as my own exercise'**
  String get extUnpick;

  /// No description provided for @extImportButton.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{Import 1 workout} other{Import {count} workouts}}'**
  String extImportButton(int count);

  /// No description provided for @extDoneBody.
  ///
  /// In en, this message translates to:
  /// **'Your {app} history is in your log.'**
  String extDoneBody(String app);

  /// No description provided for @extAdded.
  ///
  /// In en, this message translates to:
  /// **'New workouts'**
  String get extAdded;

  /// No description provided for @extUpdated.
  ///
  /// In en, this message translates to:
  /// **'Already here, updated'**
  String get extUpdated;

  /// No description provided for @extNewExercises.
  ///
  /// In en, this message translates to:
  /// **'New exercises'**
  String get extNewExercises;

  /// No description provided for @extErrorTitle.
  ///
  /// In en, this message translates to:
  /// **'This file can\'t be imported'**
  String get extErrorTitle;

  /// No description provided for @extErrorMissingColumn.
  ///
  /// In en, this message translates to:
  /// **'This is not a {app} export: the column “{column}” is missing.'**
  String extErrorMissingColumn(String app, String column);

  /// No description provided for @extErrorLooksLike.
  ///
  /// In en, this message translates to:
  /// **'It looks like an export from {other}. Choose {other} instead.'**
  String extErrorLooksLike(String other);

  /// No description provided for @extErrorEmpty.
  ///
  /// In en, this message translates to:
  /// **'The file is empty. Export your history from {app} again.'**
  String extErrorEmpty(String app);

  /// No description provided for @extErrorNoSets.
  ///
  /// In en, this message translates to:
  /// **'No row of this {app} export is a set with a date, an exercise and something measured.'**
  String extErrorNoSets(String app);

  /// No description provided for @extErrorUnreadable.
  ///
  /// In en, this message translates to:
  /// **'The file could not be read. Pick the CSV file exported from {app}.'**
  String extErrorUnreadable(String app);

  /// No description provided for @extErrorAgain.
  ///
  /// In en, this message translates to:
  /// **'Choose another file'**
  String get extErrorAgain;

  /// No description provided for @extErrorClose.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get extErrorClose;

  /// No description provided for @extSaveFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not import the workouts. Nothing was changed.'**
  String get extSaveFailed;

  /// No description provided for @shareMenu.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get shareMenu;

  /// No description provided for @shareAction.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get shareAction;

  /// No description provided for @shareRoutines.
  ///
  /// In en, this message translates to:
  /// **'Share routines…'**
  String get shareRoutines;

  /// No description provided for @shareProgram.
  ///
  /// In en, this message translates to:
  /// **'Share program'**
  String get shareProgram;

  /// No description provided for @shareImport.
  ///
  /// In en, this message translates to:
  /// **'Import a plan file'**
  String get shareImport;

  /// No description provided for @shareChooseRoutines.
  ///
  /// In en, this message translates to:
  /// **'Which routines?'**
  String get shareChooseRoutines;

  /// No description provided for @shareChooseButton.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Choose routines} one{Share 1 routine} other{Share {count} routines}}'**
  String shareChooseButton(int count);

  /// No description provided for @shareFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not share the plan file'**
  String get shareFailed;

  /// No description provided for @shareImportTitle.
  ///
  /// In en, this message translates to:
  /// **'Import “{name}”'**
  String shareImportTitle(String name);

  /// No description provided for @shareImportTitlePlain.
  ///
  /// In en, this message translates to:
  /// **'Import this plan'**
  String get shareImportTitlePlain;

  /// No description provided for @shareRoutineCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{1 routine} other{{count} routines}}'**
  String shareRoutineCount(int count);

  /// No description provided for @shareProgramCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{1 program} other{{count} programs}}'**
  String shareProgramCount(int count);

  /// No description provided for @shareImportBody.
  ///
  /// In en, this message translates to:
  /// **'A routine or program you already have from this file is updated to it, the rest is added. Nothing else changes, and no workouts come with it.'**
  String get shareImportBody;

  /// No description provided for @shareImportButton.
  ///
  /// In en, this message translates to:
  /// **'Import'**
  String get shareImportButton;

  /// No description provided for @shareImported.
  ///
  /// In en, this message translates to:
  /// **'Plan imported: {added} added, {updated} updated'**
  String shareImported(int added, int updated);

  /// No description provided for @shareNotAPlan.
  ///
  /// In en, this message translates to:
  /// **'This is not a Sore Today plan file'**
  String get shareNotAPlan;

  /// No description provided for @shareIsBackup.
  ///
  /// In en, this message translates to:
  /// **'This is a whole backup. Restore it in Settings → Data.'**
  String get shareIsBackup;

  /// No description provided for @shareNewer.
  ///
  /// In en, this message translates to:
  /// **'This plan comes from a newer version of the app. Update the app first.'**
  String get shareNewer;

  /// No description provided for @shareDamaged.
  ///
  /// In en, this message translates to:
  /// **'The plan file is damaged and cannot be read'**
  String get shareDamaged;

  /// No description provided for @shareReadFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not read the file'**
  String get shareReadFailed;

  /// No description provided for @shareCardTitle.
  ///
  /// In en, this message translates to:
  /// **'Share workout'**
  String get shareCardTitle;

  /// No description provided for @shareCardSquare.
  ///
  /// In en, this message translates to:
  /// **'Square'**
  String get shareCardSquare;

  /// No description provided for @shareCardStory.
  ///
  /// In en, this message translates to:
  /// **'Story'**
  String get shareCardStory;

  /// No description provided for @shareCardLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get shareCardLight;

  /// No description provided for @shareCardDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get shareCardDark;

  /// No description provided for @shareCardHideWeights.
  ///
  /// In en, this message translates to:
  /// **'Hide weights'**
  String get shareCardHideWeights;

  /// No description provided for @shareCardHideBodyWeight.
  ///
  /// In en, this message translates to:
  /// **'Hide body weight'**
  String get shareCardHideBodyWeight;

  /// No description provided for @shareCardFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not share the image'**
  String get shareCardFailed;

  /// No description provided for @shareCardBodyWeight.
  ///
  /// In en, this message translates to:
  /// **'Body weight {weight}'**
  String shareCardBodyWeight(String weight);

  /// No description provided for @shareCardSets.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{1 set} other{{count} sets}}'**
  String shareCardSets(int count);

  /// No description provided for @shareCardMore.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{+1 more exercise} other{+{count} more exercises}}'**
  String shareCardMore(int count);

  /// No description provided for @shareCardImageLabel.
  ///
  /// In en, this message translates to:
  /// **'Workout image'**
  String get shareCardImageLabel;

  /// No description provided for @gymSettingsGroup.
  ///
  /// In en, this message translates to:
  /// **'Gym'**
  String get gymSettingsGroup;

  /// No description provided for @gymSettingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Gyms and equipment'**
  String get gymSettingsTitle;

  /// No description provided for @gymSettingsNone.
  ///
  /// In en, this message translates to:
  /// **'No gym set: every exercise is offered'**
  String get gymSettingsNone;

  /// No description provided for @gymEquipmentCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Bodyweight only} one{1 piece of equipment} other{{count} pieces of equipment}}'**
  String gymEquipmentCount(int count);

  /// No description provided for @gymListTitle.
  ///
  /// In en, this message translates to:
  /// **'Gyms'**
  String get gymListTitle;

  /// No description provided for @gymListIntro.
  ///
  /// In en, this message translates to:
  /// **'Tick what your gym has. Exercises it has no equipment for stay out of your way.'**
  String get gymListIntro;

  /// No description provided for @gymListEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No gym yet'**
  String get gymListEmptyTitle;

  /// No description provided for @gymListEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Add the place you train at and tick its equipment.'**
  String get gymListEmptyBody;

  /// No description provided for @gymAdd.
  ///
  /// In en, this message translates to:
  /// **'Add gym'**
  String get gymAdd;

  /// No description provided for @gymActive.
  ///
  /// In en, this message translates to:
  /// **'Training here'**
  String get gymActive;

  /// No description provided for @gymSetActive.
  ///
  /// In en, this message translates to:
  /// **'Train at {name}'**
  String gymSetActive(String name);

  /// No description provided for @gymNone.
  ///
  /// In en, this message translates to:
  /// **'No gym'**
  String get gymNone;

  /// No description provided for @gymNoneHint.
  ///
  /// In en, this message translates to:
  /// **'Every exercise is offered'**
  String get gymNoneHint;

  /// No description provided for @gymNew.
  ///
  /// In en, this message translates to:
  /// **'New gym'**
  String get gymNew;

  /// No description provided for @gymEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit gym'**
  String get gymEdit;

  /// No description provided for @gymName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get gymName;

  /// No description provided for @gymNameHint.
  ///
  /// In en, this message translates to:
  /// **'Home, Fitness centre…'**
  String get gymNameHint;

  /// No description provided for @gymDefaultName.
  ///
  /// In en, this message translates to:
  /// **'My gym'**
  String get gymDefaultName;

  /// No description provided for @gymPresets.
  ///
  /// In en, this message translates to:
  /// **'Start from'**
  String get gymPresets;

  /// No description provided for @gymPresetCommercial.
  ///
  /// In en, this message translates to:
  /// **'Large gym'**
  String get gymPresetCommercial;

  /// No description provided for @gymPresetCommercialHint.
  ///
  /// In en, this message translates to:
  /// **'Everything'**
  String get gymPresetCommercialHint;

  /// No description provided for @gymPresetHome.
  ///
  /// In en, this message translates to:
  /// **'Home gym'**
  String get gymPresetHome;

  /// No description provided for @gymPresetHomeHint.
  ///
  /// In en, this message translates to:
  /// **'Dumbbells and a bench'**
  String get gymPresetHomeHint;

  /// No description provided for @gymPresetBodyweight.
  ///
  /// In en, this message translates to:
  /// **'Bodyweight'**
  String get gymPresetBodyweight;

  /// No description provided for @gymPresetBodyweightHint.
  ///
  /// In en, this message translates to:
  /// **'No equipment'**
  String get gymPresetBodyweightHint;

  /// No description provided for @gymEquipment.
  ///
  /// In en, this message translates to:
  /// **'Equipment'**
  String get gymEquipment;

  /// No description provided for @gymSelectedCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{None selected} other{{count} selected}}'**
  String gymSelectedCount(int count);

  /// No description provided for @gymSummaryEmpty.
  ///
  /// In en, this message translates to:
  /// **'Nothing selected yet, so only bodyweight exercises fit. Tick what this gym has below.'**
  String get gymSummaryEmpty;

  /// No description provided for @gymSummaryShowAll.
  ///
  /// In en, this message translates to:
  /// **'Show all {count}'**
  String gymSummaryShowAll(int count);

  /// No description provided for @gymSummaryShowLess.
  ///
  /// In en, this message translates to:
  /// **'Show less'**
  String get gymSummaryShowLess;

  /// No description provided for @gymSummaryMore.
  ///
  /// In en, this message translates to:
  /// **'+{count} more'**
  String gymSummaryMore(int count);

  /// No description provided for @gymGroupFreeWeights.
  ///
  /// In en, this message translates to:
  /// **'Free weights'**
  String get gymGroupFreeWeights;

  /// No description provided for @gymGroupMachines.
  ///
  /// In en, this message translates to:
  /// **'Machines and cables'**
  String get gymGroupMachines;

  /// No description provided for @gymGroupBodyweight.
  ///
  /// In en, this message translates to:
  /// **'Bodyweight'**
  String get gymGroupBodyweight;

  /// No description provided for @gymGroupAccessories.
  ///
  /// In en, this message translates to:
  /// **'Accessories'**
  String get gymGroupAccessories;

  /// No description provided for @gymGroupCount.
  ///
  /// In en, this message translates to:
  /// **'{selected} of {total}'**
  String gymGroupCount(int selected, int total);

  /// No description provided for @gymSelectAll.
  ///
  /// In en, this message translates to:
  /// **'Select all'**
  String get gymSelectAll;

  /// No description provided for @gymSelectNone.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get gymSelectNone;

  /// No description provided for @gymCategoryFreeWeights.
  ///
  /// In en, this message translates to:
  /// **'Free weights'**
  String get gymCategoryFreeWeights;

  /// No description provided for @gymCategoryBenchesRacks.
  ///
  /// In en, this message translates to:
  /// **'Benches and racks'**
  String get gymCategoryBenchesRacks;

  /// No description provided for @gymCategoryCable.
  ///
  /// In en, this message translates to:
  /// **'Cables'**
  String get gymCategoryCable;

  /// No description provided for @gymCategoryMachines.
  ///
  /// In en, this message translates to:
  /// **'Machines'**
  String get gymCategoryMachines;

  /// No description provided for @gymCategoryBandsSuspension.
  ///
  /// In en, this message translates to:
  /// **'Bands and suspension'**
  String get gymCategoryBandsSuspension;

  /// No description provided for @gymCategoryCardio.
  ///
  /// In en, this message translates to:
  /// **'Cardio'**
  String get gymCategoryCardio;

  /// No description provided for @gymCategoryAccessories.
  ///
  /// In en, this message translates to:
  /// **'Accessories'**
  String get gymCategoryAccessories;

  /// No description provided for @gymPresetHotel.
  ///
  /// In en, this message translates to:
  /// **'Hotel'**
  String get gymPresetHotel;

  /// No description provided for @gymPresetHotelHint.
  ///
  /// In en, this message translates to:
  /// **'Light dumbbells and cardio'**
  String get gymPresetHotelHint;

  /// No description provided for @gymPresetOutdoors.
  ///
  /// In en, this message translates to:
  /// **'Outdoors'**
  String get gymPresetOutdoors;

  /// No description provided for @gymPresetOutdoorsHint.
  ///
  /// In en, this message translates to:
  /// **'Bars in a park'**
  String get gymPresetOutdoorsHint;

  /// No description provided for @gymSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search equipment'**
  String get gymSearchHint;

  /// No description provided for @gymSearchNone.
  ///
  /// In en, this message translates to:
  /// **'No equipment matches “{query}”.'**
  String gymSearchNone(String query);

  /// No description provided for @gymWeights.
  ///
  /// In en, this message translates to:
  /// **'Weights'**
  String get gymWeights;

  /// No description provided for @gymWeightsHint.
  ///
  /// In en, this message translates to:
  /// **'Which weights this gym has, so suggestions round to them.'**
  String get gymWeightsHint;

  /// No description provided for @gymWeightDumbbells.
  ///
  /// In en, this message translates to:
  /// **'Dumbbells'**
  String get gymWeightDumbbells;

  /// No description provided for @gymWeightKettlebells.
  ///
  /// In en, this message translates to:
  /// **'Kettlebells'**
  String get gymWeightKettlebells;

  /// No description provided for @gymWeightPlates.
  ///
  /// In en, this message translates to:
  /// **'Bar and plates'**
  String get gymWeightPlates;

  /// No description provided for @gymWeightStack.
  ///
  /// In en, this message translates to:
  /// **'Machine stacks'**
  String get gymWeightStack;

  /// No description provided for @gymWeightsUsual.
  ///
  /// In en, this message translates to:
  /// **'Usual set'**
  String get gymWeightsUsual;

  /// No description provided for @gymWeightsSummary.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{1 weight} other{{count} weights}} · {from}–{to}'**
  String gymWeightsSummary(int count, String from, String to);

  /// No description provided for @gymWeightsPick.
  ///
  /// In en, this message translates to:
  /// **'Tap the weights this gym has.'**
  String get gymWeightsPick;

  /// No description provided for @gymWeightsUseUsual.
  ///
  /// In en, this message translates to:
  /// **'Use the usual set'**
  String get gymWeightsUseUsual;

  /// No description provided for @gymWeightsDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get gymWeightsDone;

  /// No description provided for @gymPlatesFromSettings.
  ///
  /// In en, this message translates to:
  /// **'As in Settings'**
  String get gymPlatesFromSettings;

  /// No description provided for @gymPlatesOwn.
  ///
  /// In en, this message translates to:
  /// **'This gym has its own bar and plates'**
  String get gymPlatesOwn;

  /// No description provided for @gymPlatesOwnHint.
  ///
  /// In en, this message translates to:
  /// **'Otherwise the bars and plates from Settings are used.'**
  String get gymPlatesOwnHint;

  /// No description provided for @gymPlatesBar.
  ///
  /// In en, this message translates to:
  /// **'Bar'**
  String get gymPlatesBar;

  /// No description provided for @gymPlatesSizes.
  ///
  /// In en, this message translates to:
  /// **'Plates'**
  String get gymPlatesSizes;

  /// No description provided for @gymStackFrom.
  ///
  /// In en, this message translates to:
  /// **'Lightest'**
  String get gymStackFrom;

  /// No description provided for @gymStackTo.
  ///
  /// In en, this message translates to:
  /// **'Heaviest'**
  String get gymStackTo;

  /// No description provided for @gymStackStep.
  ///
  /// In en, this message translates to:
  /// **'Step'**
  String get gymStackStep;

  /// No description provided for @gymStackSummary.
  ///
  /// In en, this message translates to:
  /// **'{from}–{to}, steps of {step}'**
  String gymStackSummary(String from, String to, String step);

  /// No description provided for @gymChipNone.
  ///
  /// In en, this message translates to:
  /// **'No gym'**
  String get gymChipNone;

  /// No description provided for @gymChipLabel.
  ///
  /// In en, this message translates to:
  /// **'Training at {name}. Change gym'**
  String gymChipLabel(String name);

  /// No description provided for @gymSwitchTitle.
  ///
  /// In en, this message translates to:
  /// **'Where are you training?'**
  String get gymSwitchTitle;

  /// No description provided for @gymManage.
  ///
  /// In en, this message translates to:
  /// **'Manage gyms'**
  String get gymManage;

  /// No description provided for @gymNote.
  ///
  /// In en, this message translates to:
  /// **'Note'**
  String get gymNote;

  /// No description provided for @gymNoteHint.
  ///
  /// In en, this message translates to:
  /// **'Opening hours, what is missing…'**
  String get gymNoteHint;

  /// No description provided for @gymMore.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get gymMore;

  /// No description provided for @gymDuplicate.
  ///
  /// In en, this message translates to:
  /// **'Duplicate'**
  String get gymDuplicate;

  /// No description provided for @gymCopyName.
  ///
  /// In en, this message translates to:
  /// **'{name} (copy)'**
  String gymCopyName(String name);

  /// No description provided for @gymDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete gym'**
  String get gymDelete;

  /// No description provided for @gymDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete {name}?'**
  String gymDeleteTitle(String name);

  /// No description provided for @gymDeleteBody.
  ///
  /// In en, this message translates to:
  /// **'Your workouts stay. Only the gym and its equipment list go.'**
  String get gymDeleteBody;

  /// No description provided for @gymFilterOn.
  ///
  /// In en, this message translates to:
  /// **'Only what {name} allows'**
  String gymFilterOn(String name);

  /// No description provided for @gymFilterHidden.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{1 more outside {name}} other{{count} more outside {name}}}'**
  String gymFilterHidden(int count, String name);

  /// No description provided for @gymFilterShowAll.
  ///
  /// In en, this message translates to:
  /// **'Show all exercises'**
  String get gymFilterShowAll;

  /// No description provided for @gymMissing.
  ///
  /// In en, this message translates to:
  /// **'{name} has no {equipment}.'**
  String gymMissing(String name, String equipment);

  /// No description provided for @gymSuggested.
  ///
  /// In en, this message translates to:
  /// **'Possible at {name}'**
  String gymSuggested(String name);

  /// No description provided for @gymSuggestedAny.
  ///
  /// In en, this message translates to:
  /// **'Same muscle'**
  String get gymSuggestedAny;

  /// No description provided for @gymSuggestedNone.
  ///
  /// In en, this message translates to:
  /// **'Nothing for this muscle is possible here.'**
  String get gymSuggestedNone;

  /// No description provided for @gymChooseFromLibrary.
  ///
  /// In en, this message translates to:
  /// **'Choose from library'**
  String get gymChooseFromLibrary;

  /// No description provided for @gymTrainedBefore.
  ///
  /// In en, this message translates to:
  /// **'Trained'**
  String get gymTrainedBefore;

  /// No description provided for @recTitle.
  ///
  /// In en, this message translates to:
  /// **'Recovery'**
  String get recTitle;

  /// No description provided for @recAllFresh.
  ///
  /// In en, this message translates to:
  /// **'Everything is fresh'**
  String get recAllFresh;

  /// No description provided for @recAllFreshBody.
  ///
  /// In en, this message translates to:
  /// **'Train and the map shows what needs rest.'**
  String get recAllFreshBody;

  /// No description provided for @recFront.
  ///
  /// In en, this message translates to:
  /// **'Front'**
  String get recFront;

  /// No description provided for @recBack.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get recBack;

  /// No description provided for @recLegendTired.
  ///
  /// In en, this message translates to:
  /// **'Tired'**
  String get recLegendTired;

  /// No description provided for @recLegendFresh.
  ///
  /// In en, this message translates to:
  /// **'Fresh'**
  String get recLegendFresh;

  /// No description provided for @recFresh.
  ///
  /// In en, this message translates to:
  /// **'Fresh'**
  String get recFresh;

  /// No description provided for @recReadyIn.
  ///
  /// In en, this message translates to:
  /// **'fresh in {time}'**
  String recReadyIn(String time);

  /// No description provided for @recDaysHours.
  ///
  /// In en, this message translates to:
  /// **'{days} d {hours} h'**
  String recDaysHours(int days, int hours);

  /// No description provided for @recDays.
  ///
  /// In en, this message translates to:
  /// **'{days} d'**
  String recDays(int days);

  /// No description provided for @recHours.
  ///
  /// In en, this message translates to:
  /// **'{hours} h'**
  String recHours(int hours);

  /// No description provided for @recUnderHour.
  ///
  /// In en, this message translates to:
  /// **'under 1 h'**
  String get recUnderHour;

  /// No description provided for @recPercent.
  ///
  /// In en, this message translates to:
  /// **'{percent} %'**
  String recPercent(int percent);

  /// No description provided for @recReady.
  ///
  /// In en, this message translates to:
  /// **'Ready to train'**
  String get recReady;

  /// No description provided for @recResting.
  ///
  /// In en, this message translates to:
  /// **'Needs rest'**
  String get recResting;

  /// No description provided for @recCardFresh.
  ///
  /// In en, this message translates to:
  /// **'Fresh: {muscles}'**
  String recCardFresh(String muscles);

  /// No description provided for @recCardTired.
  ///
  /// In en, this message translates to:
  /// **'Recovering: {muscles}'**
  String recCardTired(String muscles);

  /// No description provided for @recOpenMap.
  ///
  /// In en, this message translates to:
  /// **'Recovery map'**
  String get recOpenMap;

  /// No description provided for @recGenerate.
  ///
  /// In en, this message translates to:
  /// **'Generate workout'**
  String get recGenerate;

  /// No description provided for @recGenerateHint.
  ///
  /// In en, this message translates to:
  /// **'From what is fresh and what your gym has'**
  String get recGenerateHint;

  /// No description provided for @recHowTitle.
  ///
  /// In en, this message translates to:
  /// **'How this is estimated'**
  String get recHowTitle;

  /// No description provided for @recHowBody.
  ///
  /// In en, this message translates to:
  /// **'Hard sets tire the muscle an exercise targets fully and its helpers partly. Small muscles recover in about two days, large ones in up to four.'**
  String get recHowBody;

  /// No description provided for @genGym.
  ///
  /// In en, this message translates to:
  /// **'Gym'**
  String get genGym;

  /// No description provided for @genGymNone.
  ///
  /// In en, this message translates to:
  /// **'No gym: all exercises'**
  String get genGymNone;

  /// No description provided for @genManageGyms.
  ///
  /// In en, this message translates to:
  /// **'Manage gyms'**
  String get genManageGyms;

  /// No description provided for @genMinutes.
  ///
  /// In en, this message translates to:
  /// **'Time'**
  String get genMinutes;

  /// No description provided for @genFocusAuto.
  ///
  /// In en, this message translates to:
  /// **'Auto'**
  String get genFocusAuto;

  /// No description provided for @genFocusFullBody.
  ///
  /// In en, this message translates to:
  /// **'Full body'**
  String get genFocusFullBody;

  /// No description provided for @genFocusUpper.
  ///
  /// In en, this message translates to:
  /// **'Upper'**
  String get genFocusUpper;

  /// No description provided for @genFocusLower.
  ///
  /// In en, this message translates to:
  /// **'Lower'**
  String get genFocusLower;

  /// No description provided for @genFocusPush.
  ///
  /// In en, this message translates to:
  /// **'Push'**
  String get genFocusPush;

  /// No description provided for @genFocusPull.
  ///
  /// In en, this message translates to:
  /// **'Pull'**
  String get genFocusPull;

  /// No description provided for @genFocusLegs.
  ///
  /// In en, this message translates to:
  /// **'Legs'**
  String get genFocusLegs;

  /// No description provided for @genRirHint.
  ///
  /// In en, this message translates to:
  /// **'Working sets say how many reps to leave in reserve'**
  String get genRirHint;

  /// No description provided for @genAutoPicked.
  ///
  /// In en, this message translates to:
  /// **'Auto chose {focus}: the freshest today'**
  String genAutoPicked(String focus);

  /// No description provided for @genSets.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{1 set} other{{count} sets}}'**
  String genSets(int count);

  /// No description provided for @genAbout.
  ///
  /// In en, this message translates to:
  /// **'about {minutes} min'**
  String genAbout(int minutes);

  /// No description provided for @genSetsLine.
  ///
  /// In en, this message translates to:
  /// **'{sets} × {reps}'**
  String genSetsLine(int sets, String reps);

  /// No description provided for @genWarmups.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{1 warm-up} other{{count} warm-ups}}'**
  String genWarmups(int count);

  /// No description provided for @genReplace.
  ///
  /// In en, this message translates to:
  /// **'Replace'**
  String get genReplace;

  /// No description provided for @genRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get genRemove;

  /// No description provided for @genReplaceTitle.
  ///
  /// In en, this message translates to:
  /// **'Replace {name}'**
  String genReplaceTitle(String name);

  /// No description provided for @genShuffle.
  ///
  /// In en, this message translates to:
  /// **'Shuffle'**
  String get genShuffle;

  /// No description provided for @genStart.
  ///
  /// In en, this message translates to:
  /// **'Start workout'**
  String get genStart;

  /// No description provided for @genStartFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not start the workout'**
  String get genStartFailed;

  /// No description provided for @genEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'Nothing to choose from'**
  String get genEmptyTitle;

  /// No description provided for @genEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'This gym has no equipment for this focus. Try another gym or focus.'**
  String get genEmptyBody;

  /// No description provided for @genWorkoutName.
  ///
  /// In en, this message translates to:
  /// **'{focus} · generated'**
  String genWorkoutName(String focus);

  /// No description provided for @settingsGroupAppearance.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get settingsGroupAppearance;

  /// No description provided for @settingsGroupUnits.
  ///
  /// In en, this message translates to:
  /// **'Units'**
  String get settingsGroupUnits;

  /// No description provided for @settingsGroupTimer.
  ///
  /// In en, this message translates to:
  /// **'Rest timer'**
  String get settingsGroupTimer;

  /// No description provided for @settingsGroupWorkout.
  ///
  /// In en, this message translates to:
  /// **'Workout'**
  String get settingsGroupWorkout;

  /// No description provided for @settingsGroupPlates.
  ///
  /// In en, this message translates to:
  /// **'Plates calculator'**
  String get settingsGroupPlates;

  /// No description provided for @settingsGroupProgram.
  ///
  /// In en, this message translates to:
  /// **'Program'**
  String get settingsGroupProgram;

  /// No description provided for @settingsGroupData.
  ///
  /// In en, this message translates to:
  /// **'Data'**
  String get settingsGroupData;

  /// No description provided for @settingsGroupAccount.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get settingsGroupAccount;

  /// No description provided for @settingsGroupAbout.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get settingsGroupAbout;

  /// No description provided for @settingsTheme.
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get settingsTheme;

  /// No description provided for @settingsThemeSystem.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get settingsThemeSystem;

  /// No description provided for @settingsThemeLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get settingsThemeLight;

  /// No description provided for @settingsThemeDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get settingsThemeDark;

  /// No description provided for @settingsWeightUnit.
  ///
  /// In en, this message translates to:
  /// **'Weight unit'**
  String get settingsWeightUnit;

  /// No description provided for @settingsUnitKg.
  ///
  /// In en, this message translates to:
  /// **'Kilograms'**
  String get settingsUnitKg;

  /// No description provided for @settingsUnitLb.
  ///
  /// In en, this message translates to:
  /// **'Pounds'**
  String get settingsUnitLb;

  /// No description provided for @settingsUnitHint.
  ///
  /// In en, this message translates to:
  /// **'Weights are always stored in kilograms and converted for display, so switching never changes your log.'**
  String get settingsUnitHint;

  /// No description provided for @settingsTimerEnabled.
  ///
  /// In en, this message translates to:
  /// **'Rest timer'**
  String get settingsTimerEnabled;

  /// No description provided for @settingsTimerEnabledOn.
  ///
  /// In en, this message translates to:
  /// **'Starts by itself when you log a set.'**
  String get settingsTimerEnabledOn;

  /// No description provided for @settingsTimerEnabledOff.
  ///
  /// In en, this message translates to:
  /// **'Off. It never starts by itself.'**
  String get settingsTimerEnabledOff;

  /// No description provided for @settingsTimerStyle.
  ///
  /// In en, this message translates to:
  /// **'Look'**
  String get settingsTimerStyle;

  /// No description provided for @settingsTimerStyleNormal.
  ///
  /// In en, this message translates to:
  /// **'Card'**
  String get settingsTimerStyleNormal;

  /// No description provided for @settingsTimerStyleMini.
  ///
  /// In en, this message translates to:
  /// **'Mini'**
  String get settingsTimerStyleMini;

  /// No description provided for @settingsTimerStyleAutomatic.
  ///
  /// In en, this message translates to:
  /// **'Auto'**
  String get settingsTimerStyleAutomatic;

  /// No description provided for @settingsTimerStyleNormalHint.
  ///
  /// In en, this message translates to:
  /// **'A full card at the bottom of the screen.'**
  String get settingsTimerStyleNormalHint;

  /// No description provided for @settingsTimerStyleMiniHint.
  ///
  /// In en, this message translates to:
  /// **'A small circle in the corner.'**
  String get settingsTimerStyleMiniHint;

  /// No description provided for @settingsTimerStyleAutomaticHint.
  ///
  /// In en, this message translates to:
  /// **'A card that shrinks to a circle after 15 seconds.'**
  String get settingsTimerStyleAutomaticHint;

  /// No description provided for @settingsTimerBeep.
  ///
  /// In en, this message translates to:
  /// **'Sound'**
  String get settingsTimerBeep;

  /// No description provided for @settingsTimerBeepOff.
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get settingsTimerBeepOff;

  /// No description provided for @settingsTimerBeepEnd.
  ///
  /// In en, this message translates to:
  /// **'End'**
  String get settingsTimerBeepEnd;

  /// No description provided for @settingsTimerBeepLast5.
  ///
  /// In en, this message translates to:
  /// **'5 s'**
  String get settingsTimerBeepLast5;

  /// No description provided for @settingsTimerBeepLast10.
  ///
  /// In en, this message translates to:
  /// **'10 s'**
  String get settingsTimerBeepLast10;

  /// No description provided for @settingsTimerBeepOffHint.
  ///
  /// In en, this message translates to:
  /// **'No sound.'**
  String get settingsTimerBeepOffHint;

  /// No description provided for @settingsTimerBeepEndHint.
  ///
  /// In en, this message translates to:
  /// **'One beep when the rest is over.'**
  String get settingsTimerBeepEndHint;

  /// No description provided for @settingsTimerBeepLast5Hint.
  ///
  /// In en, this message translates to:
  /// **'Beeps through the last 5 seconds and at the end. With the phone locked, only the end beep sounds.'**
  String get settingsTimerBeepLast5Hint;

  /// No description provided for @settingsTimerBeepLast10Hint.
  ///
  /// In en, this message translates to:
  /// **'Beeps through the last 10 seconds and at the end. With the phone locked, only the end beep sounds.'**
  String get settingsTimerBeepLast10Hint;

  /// No description provided for @settingsTimerLockedSilent.
  ///
  /// In en, this message translates to:
  /// **'Allow notifications'**
  String get settingsTimerLockedSilent;

  /// No description provided for @settingsTimerLockedSilentHint.
  ///
  /// In en, this message translates to:
  /// **'Notifications are off, so a rest that ends while the phone is locked or the app is in the background makes no sound.'**
  String get settingsTimerLockedSilentHint;

  /// No description provided for @settingsTimerLowersAudio.
  ///
  /// In en, this message translates to:
  /// **'Lower other audio'**
  String get settingsTimerLowersAudio;

  /// No description provided for @settingsTimerLowersAudioHint.
  ///
  /// In en, this message translates to:
  /// **'Turns music or podcasts down while the timer beeps.'**
  String get settingsTimerLowersAudioHint;

  /// No description provided for @settingsTimerVibration.
  ///
  /// In en, this message translates to:
  /// **'Vibration'**
  String get settingsTimerVibration;

  /// No description provided for @settingsTimerVibrationHint.
  ///
  /// In en, this message translates to:
  /// **'Vibrates when the rest is over.'**
  String get settingsTimerVibrationHint;

  /// No description provided for @settingsExtraSets.
  ///
  /// In en, this message translates to:
  /// **'Extra sets'**
  String get settingsExtraSets;

  /// No description provided for @settingsExtraSetsHint.
  ///
  /// In en, this message translates to:
  /// **'Add or remove working sets during a workout.'**
  String get settingsExtraSetsHint;

  /// No description provided for @settingsProgressTips.
  ///
  /// In en, this message translates to:
  /// **'Progress tips'**
  String get settingsProgressTips;

  /// No description provided for @settingsProgressTipsHint.
  ///
  /// In en, this message translates to:
  /// **'Weight and rep suggestions for warm-up and working sets.'**
  String get settingsProgressTipsHint;

  /// No description provided for @settingsPlatesCalculator.
  ///
  /// In en, this message translates to:
  /// **'Plates calculator'**
  String get settingsPlatesCalculator;

  /// No description provided for @settingsPlatesCalculatorHint.
  ///
  /// In en, this message translates to:
  /// **'Shows which plates to load on each side.'**
  String get settingsPlatesCalculatorHint;

  /// No description provided for @settingsPlatesConfig.
  ///
  /// In en, this message translates to:
  /// **'Bars and plates'**
  String get settingsPlatesConfig;

  /// No description provided for @settingsPlatesSummary.
  ///
  /// In en, this message translates to:
  /// **'{bar} bar · {count, plural, one{1 plate} other{{count} plates}}'**
  String settingsPlatesSummary(String bar, int count);

  /// No description provided for @settingsPlatesUnitHint.
  ///
  /// In en, this message translates to:
  /// **'Everything here is in {unit}. You change the unit in Settings.'**
  String settingsPlatesUnitHint(String unit);

  /// No description provided for @settingsPlatesGroupBars.
  ///
  /// In en, this message translates to:
  /// **'Bars'**
  String get settingsPlatesGroupBars;

  /// No description provided for @settingsPlatesBarbell.
  ///
  /// In en, this message translates to:
  /// **'Barbell'**
  String get settingsPlatesBarbell;

  /// No description provided for @settingsPlatesDumbbell.
  ///
  /// In en, this message translates to:
  /// **'Dumbbell handle'**
  String get settingsPlatesDumbbell;

  /// No description provided for @settingsPlatesDumbbellHint.
  ///
  /// In en, this message translates to:
  /// **'The empty handle of one loadable dumbbell.'**
  String get settingsPlatesDumbbellHint;

  /// No description provided for @settingsPlatesOtherBar.
  ///
  /// In en, this message translates to:
  /// **'Other bar'**
  String get settingsPlatesOtherBar;

  /// No description provided for @settingsPlatesOtherBarHint.
  ///
  /// In en, this message translates to:
  /// **'An EZ bar or a short bar.'**
  String get settingsPlatesOtherBarHint;

  /// No description provided for @settingsPlatesGroupPlates.
  ///
  /// In en, this message translates to:
  /// **'Plates'**
  String get settingsPlatesGroupPlates;

  /// No description provided for @settingsPlatesListHint.
  ///
  /// In en, this message translates to:
  /// **'Every plate size you can load. Tap one to remove it.'**
  String get settingsPlatesListHint;

  /// No description provided for @settingsPlatesAdd.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get settingsPlatesAdd;

  /// No description provided for @settingsPlatesAddHint.
  ///
  /// In en, this message translates to:
  /// **'New plate'**
  String get settingsPlatesAddHint;

  /// No description provided for @settingsPlatesInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a weight above zero.'**
  String get settingsPlatesInvalid;

  /// No description provided for @settingsPlatesDuplicate.
  ///
  /// In en, this message translates to:
  /// **'This plate is already in the list.'**
  String get settingsPlatesDuplicate;

  /// No description provided for @settingsPlatesRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove {plate}'**
  String settingsPlatesRemove(String plate);

  /// No description provided for @settingsPlatesRestore.
  ///
  /// In en, this message translates to:
  /// **'Restore defaults'**
  String get settingsPlatesRestore;

  /// No description provided for @settingsShowSchedule.
  ///
  /// In en, this message translates to:
  /// **'Weekly schedule'**
  String get settingsShowSchedule;

  /// No description provided for @settingsShowScheduleHint.
  ///
  /// In en, this message translates to:
  /// **'Shows the calendar of training and rest days with a week\'s days.'**
  String get settingsShowScheduleHint;

  /// No description provided for @settingsDataExport.
  ///
  /// In en, this message translates to:
  /// **'Export a backup'**
  String get settingsDataExport;

  /// No description provided for @settingsDataExportHint.
  ///
  /// In en, this message translates to:
  /// **'Programs, exercises, workouts, notes, settings and health data in one file.'**
  String get settingsDataExportHint;

  /// No description provided for @settingsAutoBackup.
  ///
  /// In en, this message translates to:
  /// **'Automatic backup'**
  String get settingsAutoBackup;

  /// No description provided for @settingsAutoBackupOffHint.
  ///
  /// In en, this message translates to:
  /// **'Off. After every exercise and every workout you finish, update one backup file in a folder you choose. It leaves out health data, heart rate and workouts from {store}; Export a backup has them.'**
  String settingsAutoBackupOffHint(String store);

  /// No description provided for @settingsAutoBackupOnHint.
  ///
  /// In en, this message translates to:
  /// **'On. After every exercise and every workout you finish, the backup file in {folder} is updated. It leaves out health data, heart rate and workouts from {store}.'**
  String settingsAutoBackupOnHint(String folder, String store);

  /// No description provided for @settingsAutoBackupLastSaved.
  ///
  /// In en, this message translates to:
  /// **'On. After every exercise and every workout you finish, the backup file in {folder} is updated. It leaves out health data, heart rate and workouts from {store}. Last at {when}.'**
  String settingsAutoBackupLastSaved(String folder, String store, String when);

  /// No description provided for @settingsAutoBackupFolderLost.
  ///
  /// In en, this message translates to:
  /// **'Can\'t reach {folder} any more. Tap to choose the folder again.'**
  String settingsAutoBackupFolderLost(String folder);

  /// No description provided for @settingsAutoBackupFailed.
  ///
  /// In en, this message translates to:
  /// **'The last backup to {folder} didn\'t save. Tap to try again.'**
  String settingsAutoBackupFailed(String folder);

  /// No description provided for @settingsAutoBackupSomeFolder.
  ///
  /// In en, this message translates to:
  /// **'your folder'**
  String get settingsAutoBackupSomeFolder;

  /// No description provided for @settingsAutoBackupNow.
  ///
  /// In en, this message translates to:
  /// **'Back up now'**
  String get settingsAutoBackupNow;

  /// No description provided for @settingsAutoBackupChangeFolder.
  ///
  /// In en, this message translates to:
  /// **'Choose another folder'**
  String get settingsAutoBackupChangeFolder;

  /// No description provided for @settingsAutoBackupTurnOff.
  ///
  /// In en, this message translates to:
  /// **'Turn off'**
  String get settingsAutoBackupTurnOff;

  /// No description provided for @settingsAutoBackupTurnedOn.
  ///
  /// In en, this message translates to:
  /// **'Backups will be saved to {folder}'**
  String settingsAutoBackupTurnedOn(String folder);

  /// No description provided for @settingsAutoBackupSaved.
  ///
  /// In en, this message translates to:
  /// **'Backup saved to {folder}'**
  String settingsAutoBackupSaved(String folder);

  /// No description provided for @settingsAutoBackupNotSaved.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t save the backup to {folder}'**
  String settingsAutoBackupNotSaved(String folder);

  /// No description provided for @settingsAutoBackupNoFolder.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t open that folder'**
  String get settingsAutoBackupNoFolder;

  /// No description provided for @settingsAutoBackupTurnedOff.
  ///
  /// In en, this message translates to:
  /// **'Automatic backup turned off'**
  String get settingsAutoBackupTurnedOff;

  /// No description provided for @settingsDataExportCsv.
  ///
  /// In en, this message translates to:
  /// **'Export CSV'**
  String get settingsDataExportCsv;

  /// No description provided for @settingsDataExportCsvHint.
  ///
  /// In en, this message translates to:
  /// **'Workouts, body weight, measurements and wellness days as spreadsheet files.'**
  String get settingsDataExportCsvHint;

  /// No description provided for @settingsDataExportCsvEmpty.
  ///
  /// In en, this message translates to:
  /// **'Nothing to export yet'**
  String get settingsDataExportCsvEmpty;

  /// No description provided for @settingsDataImport.
  ///
  /// In en, this message translates to:
  /// **'Import from a file'**
  String get settingsDataImport;

  /// No description provided for @settingsDataImportHint.
  ///
  /// In en, this message translates to:
  /// **'A Sore Today backup or an export from the old SoreToday app.'**
  String get settingsDataImportHint;

  /// No description provided for @settingsDataDeleteHistory.
  ///
  /// In en, this message translates to:
  /// **'Delete training history'**
  String get settingsDataDeleteHistory;

  /// No description provided for @settingsDataDeleteHistoryHint.
  ///
  /// In en, this message translates to:
  /// **'Removes every workout and logged set.'**
  String get settingsDataDeleteHistoryHint;

  /// No description provided for @settingsDataDeleteEverything.
  ///
  /// In en, this message translates to:
  /// **'Delete everything'**
  String get settingsDataDeleteEverything;

  /// No description provided for @settingsDataDeleteEverythingHint.
  ///
  /// In en, this message translates to:
  /// **'Removes your plans, workouts, body weight, measurements and Wellness data. Settings stay.'**
  String get settingsDataDeleteEverythingHint;

  /// No description provided for @settingsDataExportFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not export your data'**
  String get settingsDataExportFailed;

  /// No description provided for @settingsDataImportNotRecognised.
  ///
  /// In en, this message translates to:
  /// **'This file is neither a Sore Today backup nor a SoreToday export'**
  String get settingsDataImportNotRecognised;

  /// No description provided for @settingsDataImportNewer.
  ///
  /// In en, this message translates to:
  /// **'This backup comes from a newer version of the app. Update the app and try again.'**
  String get settingsDataImportNewer;

  /// No description provided for @settingsDataImportDamaged.
  ///
  /// In en, this message translates to:
  /// **'This backup is damaged and cannot be read. Nothing was changed.'**
  String get settingsDataImportDamaged;

  /// No description provided for @settingsDataImportFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not import the file. Nothing was changed.'**
  String get settingsDataImportFailed;

  /// No description provided for @settingsDataImportDoneTitle.
  ///
  /// In en, this message translates to:
  /// **'Import finished'**
  String get settingsDataImportDoneTitle;

  /// No description provided for @settingsDataImportBackupBody.
  ///
  /// In en, this message translates to:
  /// **'The backup was added to what is already here; whatever both had now matches the backup.'**
  String get settingsDataImportBackupBody;

  /// No description provided for @settingsDataImportLegacyBody.
  ///
  /// In en, this message translates to:
  /// **'{program} is now the program you follow.'**
  String settingsDataImportLegacyBody(String program);

  /// No description provided for @settingsDataResultPrograms.
  ///
  /// In en, this message translates to:
  /// **'Programs'**
  String get settingsDataResultPrograms;

  /// No description provided for @settingsDataResultExercises.
  ///
  /// In en, this message translates to:
  /// **'Exercises'**
  String get settingsDataResultExercises;

  /// No description provided for @settingsDataResultWorkouts.
  ///
  /// In en, this message translates to:
  /// **'Workouts'**
  String get settingsDataResultWorkouts;

  /// No description provided for @settingsDataResultSets.
  ///
  /// In en, this message translates to:
  /// **'Sets'**
  String get settingsDataResultSets;

  /// No description provided for @settingsDataResultNotes.
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get settingsDataResultNotes;

  /// No description provided for @settingsDataResultSettings.
  ///
  /// In en, this message translates to:
  /// **'Settings taken over'**
  String get settingsDataResultSettings;

  /// No description provided for @settingsDataWarnings.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{1 thing to check} other{{count} things to check}}'**
  String settingsDataWarnings(int count);

  /// No description provided for @settingsDataDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get settingsDataDone;

  /// No description provided for @settingsDataHistoryDeleted.
  ///
  /// In en, this message translates to:
  /// **'Training history deleted'**
  String get settingsDataHistoryDeleted;

  /// No description provided for @settingsDataEverythingDeleted.
  ///
  /// In en, this message translates to:
  /// **'All data deleted'**
  String get settingsDataEverythingDeleted;

  /// No description provided for @settingsDataDeleteFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not delete. Nothing was changed.'**
  String get settingsDataDeleteFailed;

  /// No description provided for @settingsDataDeleteHistoryTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete training history?'**
  String get settingsDataDeleteHistoryTitle;

  /// No description provided for @settingsDataDeleteHistoryBody.
  ///
  /// In en, this message translates to:
  /// **'Every workout and logged set will be gone for good. Your programs, exercises, notes and settings stay.'**
  String get settingsDataDeleteHistoryBody;

  /// No description provided for @settingsDataDeleteEverythingTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete everything?'**
  String get settingsDataDeleteEverythingTitle;

  /// No description provided for @settingsDataDeleteEverythingBody.
  ///
  /// In en, this message translates to:
  /// **'Programs, routines, exercises, workouts, notes, gyms, body weight, measurements, progress photos and Wellness data will be gone for good. Only your settings stay. Export a backup first if you may want them back; photos are not in it.'**
  String get settingsDataDeleteEverythingBody;

  /// No description provided for @settingsDataConfirmWord.
  ///
  /// In en, this message translates to:
  /// **'DELETE'**
  String get settingsDataConfirmWord;

  /// No description provided for @settingsDataConfirmPrompt.
  ///
  /// In en, this message translates to:
  /// **'Type {word} to confirm'**
  String settingsDataConfirmPrompt(String word);

  /// No description provided for @settingsDataConfirmCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get settingsDataConfirmCancel;

  /// No description provided for @settingsDataConfirmDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete for good'**
  String get settingsDataConfirmDelete;

  /// No description provided for @settingsAccountTitle.
  ///
  /// In en, this message translates to:
  /// **'Sign-in and sync'**
  String get settingsAccountTitle;

  /// No description provided for @settingsAccountBody.
  ///
  /// In en, this message translates to:
  /// **'Sign in to keep your training safe and the same on every device. Without an account everything stays on this phone.'**
  String get settingsAccountBody;

  /// No description provided for @settingsAccountApple.
  ///
  /// In en, this message translates to:
  /// **'Sign in with Apple'**
  String get settingsAccountApple;

  /// No description provided for @settingsAccountGoogle.
  ///
  /// In en, this message translates to:
  /// **'Sign in with Google'**
  String get settingsAccountGoogle;

  /// No description provided for @settingsAccountEmail.
  ///
  /// In en, this message translates to:
  /// **'Sign in with e-mail'**
  String get settingsAccountEmail;

  /// No description provided for @accountTermsNote.
  ///
  /// In en, this message translates to:
  /// **'By signing in you agree to the Terms of use. The Privacy policy says what is kept and how to delete it.'**
  String get accountTermsNote;

  /// No description provided for @accountTermsNoteOther.
  ///
  /// In en, this message translates to:
  /// **'By signing in you agree to the Terms of use. {name} is run by somebody else, so ask them how they treat your data.'**
  String accountTermsNoteOther(String name);

  /// No description provided for @accountSignedIn.
  ///
  /// In en, this message translates to:
  /// **'Signed in'**
  String get accountSignedIn;

  /// No description provided for @accountSyncNow.
  ///
  /// In en, this message translates to:
  /// **'Sync now'**
  String get accountSyncNow;

  /// No description provided for @accountSyncing.
  ///
  /// In en, this message translates to:
  /// **'Syncing…'**
  String get accountSyncing;

  /// No description provided for @accountLastSynced.
  ///
  /// In en, this message translates to:
  /// **'Last synced {time}'**
  String accountLastSynced(String time);

  /// No description provided for @accountNeverSynced.
  ///
  /// In en, this message translates to:
  /// **'Not synced yet'**
  String get accountNeverSynced;

  /// No description provided for @accountSyncOffline.
  ///
  /// In en, this message translates to:
  /// **'No connection. Changes wait on this phone and go up later.'**
  String get accountSyncOffline;

  /// No description provided for @accountSyncSignedOut.
  ///
  /// In en, this message translates to:
  /// **'The session ran out. Sign in again to keep syncing.'**
  String get accountSyncSignedOut;

  /// No description provided for @accountSyncServer.
  ///
  /// In en, this message translates to:
  /// **'The server did not take the changes. They stay on this phone; try again later.'**
  String get accountSyncServer;

  /// No description provided for @accountSignOut.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get accountSignOut;

  /// No description provided for @accountSignOutTitle.
  ///
  /// In en, this message translates to:
  /// **'Sign out?'**
  String get accountSignOutTitle;

  /// No description provided for @accountSignOutBody.
  ///
  /// In en, this message translates to:
  /// **'Your data stays on this phone. What you change while signed out goes up when you sign in again.'**
  String get accountSignOutBody;

  /// No description provided for @accountDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete account'**
  String get accountDelete;

  /// No description provided for @accountDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete your account?'**
  String get accountDeleteTitle;

  /// No description provided for @accountDeleteBody.
  ///
  /// In en, this message translates to:
  /// **'Your account and everything synced to it are deleted from the server for good. What is on this phone stays here.'**
  String get accountDeleteBody;

  /// No description provided for @accountDeleteDone.
  ///
  /// In en, this message translates to:
  /// **'Account deleted'**
  String get accountDeleteDone;

  /// No description provided for @accountSignInStaysTitle.
  ///
  /// In en, this message translates to:
  /// **'Your data is deleted, your sign-in is not'**
  String get accountSignInStaysTitle;

  /// No description provided for @accountSignInStaysOurs.
  ///
  /// In en, this message translates to:
  /// **'Everything in your account is gone. The sign-in with your e-mail address could not be deleted. Write to {email} and we delete it.'**
  String accountSignInStaysOurs(String email);

  /// No description provided for @accountSignInStaysOther.
  ///
  /// In en, this message translates to:
  /// **'Everything in your account is gone. The sign-in with your e-mail address could not be deleted. Ask whoever runs this server to delete it.'**
  String get accountSignInStaysOther;

  /// No description provided for @accountDeleteFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not delete the account. Try again when you are online.'**
  String get accountDeleteFailed;

  /// No description provided for @accountEmailHint.
  ///
  /// In en, this message translates to:
  /// **'E-mail'**
  String get accountEmailHint;

  /// No description provided for @accountEmailSend.
  ///
  /// In en, this message translates to:
  /// **'Send code'**
  String get accountEmailSend;

  /// No description provided for @accountEmailSent.
  ///
  /// In en, this message translates to:
  /// **'We sent a code to {email}. Enter it here, or open the link in the e-mail on this phone.'**
  String accountEmailSent(String email);

  /// No description provided for @accountCodeHint.
  ///
  /// In en, this message translates to:
  /// **'Code from the e-mail'**
  String get accountCodeHint;

  /// No description provided for @accountCodeVerify.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get accountCodeVerify;

  /// No description provided for @accountSignInWrongCode.
  ///
  /// In en, this message translates to:
  /// **'That code did not work. Check it or ask for a new one.'**
  String get accountSignInWrongCode;

  /// No description provided for @accountSignInOffline.
  ///
  /// In en, this message translates to:
  /// **'No connection. Try again when you are online.'**
  String get accountSignInOffline;

  /// No description provided for @accountSignInFailed.
  ///
  /// In en, this message translates to:
  /// **'Signing in did not work. Try again.'**
  String get accountSignInFailed;

  /// No description provided for @accountSwitchTitle.
  ///
  /// In en, this message translates to:
  /// **'This phone holds another account\'s data'**
  String get accountSwitchTitle;

  /// No description provided for @accountSwitchBody.
  ///
  /// In en, this message translates to:
  /// **'The training on this phone belongs to the account that was signed in before, and it is not mixed into this one. Back it up first if you want to keep it, then replace it with this account\'s data.'**
  String get accountSwitchBody;

  /// No description provided for @accountSwitchBackup.
  ///
  /// In en, this message translates to:
  /// **'Back up first'**
  String get accountSwitchBackup;

  /// No description provided for @accountSwitchReplace.
  ///
  /// In en, this message translates to:
  /// **'Replace with this account'**
  String get accountSwitchReplace;

  /// No description provided for @accountSwitchCancel.
  ///
  /// In en, this message translates to:
  /// **'Sign out again'**
  String get accountSwitchCancel;

  /// No description provided for @settingsAboutVersion.
  ///
  /// In en, this message translates to:
  /// **'Version'**
  String get settingsAboutVersion;

  /// No description provided for @settingsAboutVersionValue.
  ///
  /// In en, this message translates to:
  /// **'{version} ({build})'**
  String settingsAboutVersionValue(String version, String build);

  /// No description provided for @settingsAboutPrivacy.
  ///
  /// In en, this message translates to:
  /// **'Privacy policy'**
  String get settingsAboutPrivacy;

  /// No description provided for @settingsAboutTerms.
  ///
  /// In en, this message translates to:
  /// **'Terms of use'**
  String get settingsAboutTerms;

  /// No description provided for @settingsAboutSupport.
  ///
  /// In en, this message translates to:
  /// **'Support'**
  String get settingsAboutSupport;

  /// No description provided for @settingsAboutHealth.
  ///
  /// In en, this message translates to:
  /// **'Not a medical device'**
  String get settingsAboutHealth;

  /// No description provided for @settingsAboutHealthHint.
  ///
  /// In en, this message translates to:
  /// **'Readiness, recovery and biological age are estimates. Ask a doctor before you start training, or when something hurts.'**
  String get settingsAboutHealthHint;

  /// No description provided for @settingsAboutLicences.
  ///
  /// In en, this message translates to:
  /// **'Licences'**
  String get settingsAboutLicences;

  /// No description provided for @settingsAboutLicencesHint.
  ///
  /// In en, this message translates to:
  /// **'Open-source software in this app.'**
  String get settingsAboutLicencesHint;

  /// No description provided for @mediaPlay.
  ///
  /// In en, this message translates to:
  /// **'Play animation'**
  String get mediaPlay;

  /// No description provided for @mediaPause.
  ///
  /// In en, this message translates to:
  /// **'Pause animation'**
  String get mediaPause;

  /// No description provided for @mediaShow.
  ///
  /// In en, this message translates to:
  /// **'Show the movement'**
  String get mediaShow;

  /// No description provided for @mediaWrongPicture.
  ///
  /// In en, this message translates to:
  /// **'Wrong picture?'**
  String get mediaWrongPicture;

  /// No description provided for @mediaPictureChoose.
  ///
  /// In en, this message translates to:
  /// **'Choose the right exercise'**
  String get mediaPictureChoose;

  /// No description provided for @mediaPictureNone.
  ///
  /// In en, this message translates to:
  /// **'Show no picture'**
  String get mediaPictureNone;

  /// No description provided for @tabToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get tabToday;

  /// No description provided for @tabWorkouts.
  ///
  /// In en, this message translates to:
  /// **'Workouts'**
  String get tabWorkouts;

  /// No description provided for @quickEmpty.
  ///
  /// In en, this message translates to:
  /// **'Empty'**
  String get quickEmpty;

  /// No description provided for @quickSmart.
  ///
  /// In en, this message translates to:
  /// **'Smart'**
  String get quickSmart;

  /// No description provided for @quickCardio.
  ///
  /// In en, this message translates to:
  /// **'Cardio'**
  String get quickCardio;

  /// No description provided for @quickEmptyCaption.
  ///
  /// In en, this message translates to:
  /// **'Add as you go'**
  String get quickEmptyCaption;

  /// No description provided for @quickSmartCaption.
  ///
  /// In en, this message translates to:
  /// **'{what} · {minutes} min'**
  String quickSmartCaption(String what, int minutes);

  /// No description provided for @wkProgramTitle.
  ///
  /// In en, this message translates to:
  /// **'Program'**
  String get wkProgramTitle;

  /// No description provided for @wkAllPrograms.
  ///
  /// In en, this message translates to:
  /// **'All programs'**
  String get wkAllPrograms;

  /// A week of a program; a program on a cycle of its own, such as ten days, counts cycles instead. The unit of this and other messages is 'cycle' or 'week'.
  ///
  /// In en, this message translates to:
  /// **'{unit, select, cycle{Cycle} other{Week}} {week}'**
  String planWeek(String unit, int week);

  /// No description provided for @wkWeekOf.
  ///
  /// In en, this message translates to:
  /// **'{unit, select, cycle{Cycle} other{Week}} {week} of {weeks}'**
  String wkWeekOf(String unit, int week, int weeks);

  /// No description provided for @wkDaysAWeek.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{1 day a week} other{{count} days a week}}'**
  String wkDaysAWeek(int count);

  /// No description provided for @wkCycleDone.
  ///
  /// In en, this message translates to:
  /// **'{unit, select, cycle{Run} other{Cycle}} done'**
  String wkCycleDone(String unit);

  /// No description provided for @wkDayToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get wkDayToday;

  /// No description provided for @wkDayUpNext.
  ///
  /// In en, this message translates to:
  /// **'Up next'**
  String get wkDayUpNext;

  /// No description provided for @wkOpenProgram.
  ///
  /// In en, this message translates to:
  /// **'Open program'**
  String get wkOpenProgram;

  /// No description provided for @wkNoProgramTitle.
  ///
  /// In en, this message translates to:
  /// **'Train by a program'**
  String get wkNoProgramTitle;

  /// No description provided for @wkNoProgramBody.
  ///
  /// In en, this message translates to:
  /// **'A program plans your weeks: which days, which exercises and how hard. Today then shows each day for you.'**
  String get wkNoProgramBody;

  /// No description provided for @wkRoutinesTitle.
  ///
  /// In en, this message translates to:
  /// **'My routines'**
  String get wkRoutinesTitle;

  /// No description provided for @wkSeeAll.
  ///
  /// In en, this message translates to:
  /// **'See all {count}'**
  String wkSeeAll(int count);

  /// No description provided for @wkFolderLine.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{Folder · 1 routine} other{Folder · {count} routines}}'**
  String wkFolderLine(int count);

  /// No description provided for @wkNoRoutinesLine.
  ///
  /// In en, this message translates to:
  /// **'Your own workouts to start any day.'**
  String get wkNoRoutinesLine;

  /// No description provided for @wkPlansTitle.
  ///
  /// In en, this message translates to:
  /// **'Start from a plan'**
  String get wkPlansTitle;

  /// No description provided for @wkReadyMade.
  ///
  /// In en, this message translates to:
  /// **'Ready-made plans'**
  String get wkReadyMade;

  /// No description provided for @wkReadyMadeSub.
  ///
  /// In en, this message translates to:
  /// **'Programs and routines to add and make your own'**
  String get wkReadyMadeSub;

  /// No description provided for @wkImport.
  ///
  /// In en, this message translates to:
  /// **'Import'**
  String get wkImport;

  /// No description provided for @wkImportSub.
  ///
  /// In en, this message translates to:
  /// **'A plan file, a program or your history'**
  String get wkImportSub;

  /// No description provided for @wkNewProgramSub.
  ///
  /// In en, this message translates to:
  /// **'Your own weeks and days, built from scratch'**
  String get wkNewProgramSub;

  /// No description provided for @wkImportPlanFile.
  ///
  /// In en, this message translates to:
  /// **'A plan file'**
  String get wkImportPlanFile;

  /// No description provided for @wkImportPlanFileSub.
  ///
  /// In en, this message translates to:
  /// **'Routines or a program someone shared'**
  String get wkImportPlanFileSub;

  /// No description provided for @wkImportProgram.
  ///
  /// In en, this message translates to:
  /// **'A program or a SoreToday export'**
  String get wkImportProgram;

  /// No description provided for @wkImportProgramSub.
  ///
  /// In en, this message translates to:
  /// **'A program file, or everything from the old app'**
  String get wkImportProgramSub;

  /// No description provided for @wkImportHistory.
  ///
  /// In en, this message translates to:
  /// **'History from another app'**
  String get wkImportHistory;

  /// No description provided for @wkImportHistorySub.
  ///
  /// In en, this message translates to:
  /// **'Hevy, Strong, FitNotes or Fitbod'**
  String get wkImportHistorySub;

  /// No description provided for @wkSearch.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get wkSearch;

  /// No description provided for @wkSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Routines and programs'**
  String get wkSearchHint;

  /// No description provided for @wkSearchNothing.
  ///
  /// In en, this message translates to:
  /// **'Nothing matches “{query}”'**
  String wkSearchNothing(String query);

  /// No description provided for @wkActiveProgram.
  ///
  /// In en, this message translates to:
  /// **'Following now'**
  String get wkActiveProgram;

  /// No description provided for @progressEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'Your progress shows here'**
  String get progressEmptyTitle;

  /// No description provided for @progressEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Charts, records, muscle volume and recovery fill in as you train. Log your weight and measurements above any time.'**
  String get progressEmptyBody;

  /// No description provided for @progressEmptyAction.
  ///
  /// In en, this message translates to:
  /// **'Start your first workout'**
  String get progressEmptyAction;

  /// No description provided for @gymChipToday.
  ///
  /// In en, this message translates to:
  /// **'{name} · today'**
  String gymChipToday(String name);

  /// No description provided for @gymTodayTitle.
  ///
  /// In en, this message translates to:
  /// **'Where do you train today?'**
  String get gymTodayTitle;

  /// No description provided for @gymTodayYours.
  ///
  /// In en, this message translates to:
  /// **'Your gyms'**
  String get gymTodayYours;

  /// No description provided for @gymTodayTravelling.
  ///
  /// In en, this message translates to:
  /// **'Travelling today'**
  String get gymTodayTravelling;

  /// No description provided for @gymUsualName.
  ///
  /// In en, this message translates to:
  /// **'{name} (usual)'**
  String gymUsualName(String name);

  /// No description provided for @gymMakeUsual.
  ///
  /// In en, this message translates to:
  /// **'Make {name} your usual gym'**
  String gymMakeUsual(String name);

  /// No description provided for @gymTravelHotel.
  ///
  /// In en, this message translates to:
  /// **'Hotel gym'**
  String get gymTravelHotel;

  /// No description provided for @gymTravelOutdoors.
  ///
  /// In en, this message translates to:
  /// **'Park or outdoors'**
  String get gymTravelOutdoors;

  /// No description provided for @gymTravelBodyweight.
  ///
  /// In en, this message translates to:
  /// **'No equipment'**
  String get gymTravelBodyweight;

  /// No description provided for @smartTodayMinutes.
  ///
  /// In en, this message translates to:
  /// **'~{minutes} min'**
  String smartTodayMinutes(int minutes);

  /// No description provided for @smartTodaySetProfile.
  ///
  /// In en, this message translates to:
  /// **'Set your goal for a better fit'**
  String get smartTodaySetProfile;

  /// No description provided for @smartTodayAdjust.
  ///
  /// In en, this message translates to:
  /// **'Adjust'**
  String get smartTodayAdjust;

  /// No description provided for @todayPickDay.
  ///
  /// In en, this message translates to:
  /// **'Pick another day'**
  String get todayPickDay;

  /// No description provided for @todayPickDayTitle.
  ///
  /// In en, this message translates to:
  /// **'{unit, select, cycle{Cycle} other{Week}} {week}: pick a day'**
  String todayPickDayTitle(String unit, int week);

  /// No description provided for @todayPickDayOption.
  ///
  /// In en, this message translates to:
  /// **'{day} · {status}'**
  String todayPickDayOption(String day, String status);

  /// No description provided for @todayModeProgram.
  ///
  /// In en, this message translates to:
  /// **'Program'**
  String get todayModeProgram;

  /// No description provided for @todayModeRoutine.
  ///
  /// In en, this message translates to:
  /// **'Routine'**
  String get todayModeRoutine;

  /// No description provided for @todayModeSmart.
  ///
  /// In en, this message translates to:
  /// **'Smart'**
  String get todayModeSmart;

  /// No description provided for @todayNoProgramBody.
  ///
  /// In en, this message translates to:
  /// **'A program plans your weeks for you: which days, which exercises and how hard. Pick a ready-made one, or train by your routines or a Smart workout instead.'**
  String get todayNoProgramBody;

  /// No description provided for @todayEmptyWorkoutHint.
  ///
  /// In en, this message translates to:
  /// **'An empty workout starts with no exercises: add them as you go.'**
  String get todayEmptyWorkoutHint;

  /// No description provided for @glanceStrength.
  ///
  /// In en, this message translates to:
  /// **'Strength'**
  String get glanceStrength;

  /// No description provided for @glanceOf.
  ///
  /// In en, this message translates to:
  /// **'{done} of {total}'**
  String glanceOf(int done, int total);

  /// No description provided for @glanceDays.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{day} other{days}}'**
  String glanceDays(int count);

  /// No description provided for @glanceMinutes.
  ///
  /// In en, this message translates to:
  /// **'minutes'**
  String get glanceMinutes;

  /// No description provided for @glanceRecovery.
  ///
  /// In en, this message translates to:
  /// **'Recovery'**
  String get glanceRecovery;

  /// No description provided for @glanceFresh.
  ///
  /// In en, this message translates to:
  /// **'Fresh'**
  String get glanceFresh;

  /// No description provided for @glanceAllReady.
  ///
  /// In en, this message translates to:
  /// **'all muscles ready'**
  String get glanceAllReady;

  /// No description provided for @glanceResting.
  ///
  /// In en, this message translates to:
  /// **'still recovering'**
  String get glanceResting;

  /// No description provided for @tabProgress.
  ///
  /// In en, this message translates to:
  /// **'Progress'**
  String get tabProgress;

  /// No description provided for @tabProfile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get tabProfile;

  /// No description provided for @workoutsHistory.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get workoutsHistory;

  /// No description provided for @exLinkLibrary.
  ///
  /// In en, this message translates to:
  /// **'Link to library exercise'**
  String get exLinkLibrary;

  /// No description provided for @exLinkedLibrary.
  ///
  /// In en, this message translates to:
  /// **'Library exercise'**
  String get exLinkedLibrary;

  /// No description provided for @exUnlinkLibrary.
  ///
  /// In en, this message translates to:
  /// **'Unlink'**
  String get exUnlinkLibrary;

  /// No description provided for @exLinkPickLibrary.
  ///
  /// In en, this message translates to:
  /// **'Pick an exercise from the library'**
  String get exLinkPickLibrary;

  /// No description provided for @exHistoryAllWorkouts.
  ///
  /// In en, this message translates to:
  /// **'All workouts'**
  String get exHistoryAllWorkouts;

  /// No description provided for @exHistoryOutsidePrograms.
  ///
  /// In en, this message translates to:
  /// **'Outside a program'**
  String get exHistoryOutsidePrograms;

  /// No description provided for @exHistoryAllWeeks.
  ///
  /// In en, this message translates to:
  /// **'All weeks'**
  String get exHistoryAllWeeks;

  /// No description provided for @exHistoryFilterTitle.
  ///
  /// In en, this message translates to:
  /// **'Show workouts'**
  String get exHistoryFilterTitle;

  /// No description provided for @exHistoryWeekTitle.
  ///
  /// In en, this message translates to:
  /// **'Week'**
  String get exHistoryWeekTitle;

  /// No description provided for @exHistoryWeek.
  ///
  /// In en, this message translates to:
  /// **'Week {week}'**
  String exHistoryWeek(int week);

  /// No description provided for @libMuscleNeck.
  ///
  /// In en, this message translates to:
  /// **'Neck'**
  String get libMuscleNeck;

  /// No description provided for @libMuscleFrontDelts.
  ///
  /// In en, this message translates to:
  /// **'Front delts'**
  String get libMuscleFrontDelts;

  /// No description provided for @libMuscleObliques.
  ///
  /// In en, this message translates to:
  /// **'Obliques'**
  String get libMuscleObliques;

  /// No description provided for @libMuscleSerratus.
  ///
  /// In en, this message translates to:
  /// **'Serratus'**
  String get libMuscleSerratus;

  /// No description provided for @libMuscleAbductors.
  ///
  /// In en, this message translates to:
  /// **'Abductors'**
  String get libMuscleAbductors;

  /// No description provided for @libMuscleHipFlexors.
  ///
  /// In en, this message translates to:
  /// **'Hip flexors'**
  String get libMuscleHipFlexors;

  /// No description provided for @libRegionChest.
  ///
  /// In en, this message translates to:
  /// **'Chest'**
  String get libRegionChest;

  /// No description provided for @libRegionBack.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get libRegionBack;

  /// No description provided for @libRegionShoulders.
  ///
  /// In en, this message translates to:
  /// **'Shoulders'**
  String get libRegionShoulders;

  /// No description provided for @libRegionArms.
  ///
  /// In en, this message translates to:
  /// **'Arms'**
  String get libRegionArms;

  /// No description provided for @libRegionCore.
  ///
  /// In en, this message translates to:
  /// **'Core'**
  String get libRegionCore;

  /// No description provided for @libRegionLegs.
  ///
  /// In en, this message translates to:
  /// **'Legs'**
  String get libRegionLegs;

  /// No description provided for @libRegionCardio.
  ///
  /// In en, this message translates to:
  /// **'Cardio'**
  String get libRegionCardio;

  /// No description provided for @libRegionOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get libRegionOther;

  /// No description provided for @libEqBodyweight.
  ///
  /// In en, this message translates to:
  /// **'Bodyweight'**
  String get libEqBodyweight;

  /// No description provided for @libEqBarbell.
  ///
  /// In en, this message translates to:
  /// **'Barbell'**
  String get libEqBarbell;

  /// No description provided for @libEqDumbbell.
  ///
  /// In en, this message translates to:
  /// **'Dumbbells'**
  String get libEqDumbbell;

  /// No description provided for @libEqKettlebell.
  ///
  /// In en, this message translates to:
  /// **'Kettlebell'**
  String get libEqKettlebell;

  /// No description provided for @libEqEzBar.
  ///
  /// In en, this message translates to:
  /// **'EZ bar'**
  String get libEqEzBar;

  /// No description provided for @libEqTrapBar.
  ///
  /// In en, this message translates to:
  /// **'Trap bar'**
  String get libEqTrapBar;

  /// No description provided for @libEqCable.
  ///
  /// In en, this message translates to:
  /// **'Cable'**
  String get libEqCable;

  /// No description provided for @libEqMachine.
  ///
  /// In en, this message translates to:
  /// **'Machine'**
  String get libEqMachine;

  /// No description provided for @libEqSmithMachine.
  ///
  /// In en, this message translates to:
  /// **'Smith machine'**
  String get libEqSmithMachine;

  /// No description provided for @libEqSledMachine.
  ///
  /// In en, this message translates to:
  /// **'Leg press / hack sled'**
  String get libEqSledMachine;

  /// No description provided for @libEqBand.
  ///
  /// In en, this message translates to:
  /// **'Resistance band'**
  String get libEqBand;

  /// No description provided for @libEqPullUpBar.
  ///
  /// In en, this message translates to:
  /// **'Pull-up bar'**
  String get libEqPullUpBar;

  /// No description provided for @libEqDipStation.
  ///
  /// In en, this message translates to:
  /// **'Dip bars'**
  String get libEqDipStation;

  /// No description provided for @libEqBench.
  ///
  /// In en, this message translates to:
  /// **'Bench'**
  String get libEqBench;

  /// No description provided for @libEqAddedWeight.
  ///
  /// In en, this message translates to:
  /// **'Added weight'**
  String get libEqAddedWeight;

  /// No description provided for @libEqStabilityBall.
  ///
  /// In en, this message translates to:
  /// **'Stability ball'**
  String get libEqStabilityBall;

  /// No description provided for @libEqMedicineBall.
  ///
  /// In en, this message translates to:
  /// **'Medicine ball'**
  String get libEqMedicineBall;

  /// No description provided for @libEqBosu.
  ///
  /// In en, this message translates to:
  /// **'Bosu'**
  String get libEqBosu;

  /// No description provided for @libEqFoamRoller.
  ///
  /// In en, this message translates to:
  /// **'Foam roller'**
  String get libEqFoamRoller;

  /// No description provided for @libEqAbWheel.
  ///
  /// In en, this message translates to:
  /// **'Ab wheel'**
  String get libEqAbWheel;

  /// No description provided for @libEqRope.
  ///
  /// In en, this message translates to:
  /// **'Rope'**
  String get libEqRope;

  /// No description provided for @libEqCardioMachine.
  ///
  /// In en, this message translates to:
  /// **'Cardio machine'**
  String get libEqCardioMachine;

  /// No description provided for @libEqOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get libEqOther;

  /// No description provided for @libSourceAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get libSourceAll;

  /// No description provided for @libSourceUsed.
  ///
  /// In en, this message translates to:
  /// **'Used'**
  String get libSourceUsed;

  /// No description provided for @libSourceMine.
  ///
  /// In en, this message translates to:
  /// **'Mine'**
  String get libSourceMine;

  /// No description provided for @libSourceLibrary.
  ///
  /// In en, this message translates to:
  /// **'Library'**
  String get libSourceLibrary;

  /// No description provided for @libFilterMuscle.
  ///
  /// In en, this message translates to:
  /// **'Muscle'**
  String get libFilterMuscle;

  /// No description provided for @libFilterEquipment.
  ///
  /// In en, this message translates to:
  /// **'Equipment'**
  String get libFilterEquipment;

  /// No description provided for @libFilterAllMuscles.
  ///
  /// In en, this message translates to:
  /// **'All muscles'**
  String get libFilterAllMuscles;

  /// No description provided for @libFilterAnyEquipment.
  ///
  /// In en, this message translates to:
  /// **'All equipment'**
  String get libFilterAnyEquipment;

  /// No description provided for @libFilterClear.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get libFilterClear;

  /// No description provided for @libNoMuscle.
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get libNoMuscle;

  /// No description provided for @libFieldSecondary.
  ///
  /// In en, this message translates to:
  /// **'Also works'**
  String get libFieldSecondary;

  /// No description provided for @libChoose.
  ///
  /// In en, this message translates to:
  /// **'Choose'**
  String get libChoose;

  /// No description provided for @libDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get libDone;

  /// No description provided for @libSteps.
  ///
  /// In en, this message translates to:
  /// **'How to do it'**
  String get libSteps;

  /// No description provided for @libNoVideo.
  ///
  /// In en, this message translates to:
  /// **'No video yet'**
  String get libNoVideo;

  /// No description provided for @libAddVideo.
  ///
  /// In en, this message translates to:
  /// **'Add video link'**
  String get libAddVideo;

  /// No description provided for @libVideoLink.
  ///
  /// In en, this message translates to:
  /// **'Video link'**
  String get libVideoLink;

  /// No description provided for @libVideoSheetBody.
  ///
  /// In en, this message translates to:
  /// **'Paste a YouTube link and the exercise gets its preview.'**
  String get libVideoSheetBody;

  /// No description provided for @libVideoHint.
  ///
  /// In en, this message translates to:
  /// **'https://youtu.be/…'**
  String get libVideoHint;

  /// No description provided for @libVideoRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove link'**
  String get libVideoRemove;

  /// No description provided for @libPickerTitle.
  ///
  /// In en, this message translates to:
  /// **'Choose exercise'**
  String get libPickerTitle;

  /// No description provided for @libPickerRecent.
  ///
  /// In en, this message translates to:
  /// **'Recent'**
  String get libPickerRecent;

  /// No description provided for @libPickerOther.
  ///
  /// In en, this message translates to:
  /// **'Other exercises'**
  String get libPickerOther;

  /// No description provided for @libPickerDetails.
  ///
  /// In en, this message translates to:
  /// **'Exercise details'**
  String get libPickerDetails;

  /// No description provided for @libShowResults.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No exercises} one{Show 1 exercise} other{Show {count} exercises}}'**
  String libShowResults(int count);

  /// No description provided for @libFilterMuscleCount.
  ///
  /// In en, this message translates to:
  /// **'{count} muscles'**
  String libFilterMuscleCount(int count);

  /// No description provided for @libFilterEquipmentCount.
  ///
  /// In en, this message translates to:
  /// **'Equipment · {count}'**
  String libFilterEquipmentCount(int count);

  /// No description provided for @libStepCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{1 step} other{{count} steps}}'**
  String libStepCount(int count);

  /// No description provided for @libPickerCreate.
  ///
  /// In en, this message translates to:
  /// **'Create “{name}”'**
  String libPickerCreate(String name);

  /// No description provided for @actionSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get actionSave;

  /// No description provided for @actionDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get actionDelete;

  /// No description provided for @statRecord.
  ///
  /// In en, this message translates to:
  /// **'Personal record'**
  String get statRecord;

  /// No description provided for @statMinutes.
  ///
  /// In en, this message translates to:
  /// **'{minutes} min'**
  String statMinutes(int minutes);

  /// No description provided for @statHoursMinutes.
  ///
  /// In en, this message translates to:
  /// **'{hours} h {minutes} min'**
  String statHoursMinutes(int hours, String minutes);

  /// No description provided for @statReps.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{1 rep} other{{count} reps}}'**
  String statReps(int count);

  /// No description provided for @statWorkouts.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{1 workout} other{{count} workouts}}'**
  String statWorkouts(int count);

  /// No description provided for @statToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get statToday;

  /// No description provided for @statYesterday.
  ///
  /// In en, this message translates to:
  /// **'Yesterday'**
  String get statYesterday;

  /// No description provided for @statDaysAgo.
  ///
  /// In en, this message translates to:
  /// **'{days} days ago'**
  String statDaysAgo(int days);

  /// No description provided for @statCycleWeek.
  ///
  /// In en, this message translates to:
  /// **'Cycle {cycle} · Week {week}'**
  String statCycleWeek(int cycle, int week);

  /// No description provided for @muscleChest.
  ///
  /// In en, this message translates to:
  /// **'Chest'**
  String get muscleChest;

  /// No description provided for @muscleBack.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get muscleBack;

  /// No description provided for @muscleLats.
  ///
  /// In en, this message translates to:
  /// **'Lats'**
  String get muscleLats;

  /// No description provided for @muscleMidBack.
  ///
  /// In en, this message translates to:
  /// **'Mid back'**
  String get muscleMidBack;

  /// No description provided for @muscleLowerBack.
  ///
  /// In en, this message translates to:
  /// **'Lower back'**
  String get muscleLowerBack;

  /// No description provided for @muscleTraps.
  ///
  /// In en, this message translates to:
  /// **'Traps'**
  String get muscleTraps;

  /// No description provided for @muscleShoulders.
  ///
  /// In en, this message translates to:
  /// **'Shoulders'**
  String get muscleShoulders;

  /// No description provided for @muscleSideDelts.
  ///
  /// In en, this message translates to:
  /// **'Side delts'**
  String get muscleSideDelts;

  /// No description provided for @muscleRearDelts.
  ///
  /// In en, this message translates to:
  /// **'Rear delts'**
  String get muscleRearDelts;

  /// No description provided for @muscleBiceps.
  ///
  /// In en, this message translates to:
  /// **'Biceps'**
  String get muscleBiceps;

  /// No description provided for @muscleTriceps.
  ///
  /// In en, this message translates to:
  /// **'Triceps'**
  String get muscleTriceps;

  /// No description provided for @muscleForearms.
  ///
  /// In en, this message translates to:
  /// **'Forearms'**
  String get muscleForearms;

  /// No description provided for @muscleAbs.
  ///
  /// In en, this message translates to:
  /// **'Abs'**
  String get muscleAbs;

  /// No description provided for @muscleGlutes.
  ///
  /// In en, this message translates to:
  /// **'Glutes'**
  String get muscleGlutes;

  /// No description provided for @muscleQuads.
  ///
  /// In en, this message translates to:
  /// **'Quads'**
  String get muscleQuads;

  /// No description provided for @muscleHamstrings.
  ///
  /// In en, this message translates to:
  /// **'Hamstrings'**
  String get muscleHamstrings;

  /// No description provided for @muscleAdductors.
  ///
  /// In en, this message translates to:
  /// **'Adductors'**
  String get muscleAdductors;

  /// No description provided for @muscleCalves.
  ///
  /// In en, this message translates to:
  /// **'Calves'**
  String get muscleCalves;

  /// No description provided for @muscleLegs.
  ///
  /// In en, this message translates to:
  /// **'Legs'**
  String get muscleLegs;

  /// No description provided for @muscleFullBody.
  ///
  /// In en, this message translates to:
  /// **'Full body'**
  String get muscleFullBody;

  /// No description provided for @muscleCardio.
  ///
  /// In en, this message translates to:
  /// **'Cardio'**
  String get muscleCardio;

  /// No description provided for @muscleWeakPoint.
  ///
  /// In en, this message translates to:
  /// **'Weak point'**
  String get muscleWeakPoint;

  /// No description provided for @muscleOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get muscleOther;

  /// No description provided for @exSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search exercises'**
  String get exSearchHint;

  /// No description provided for @exFilterUsed.
  ///
  /// In en, this message translates to:
  /// **'Used by me'**
  String get exFilterUsed;

  /// No description provided for @exGroupAlphabet.
  ///
  /// In en, this message translates to:
  /// **'A–Z'**
  String get exGroupAlphabet;

  /// No description provided for @exGroupMuscle.
  ///
  /// In en, this message translates to:
  /// **'Muscle'**
  String get exGroupMuscle;

  /// No description provided for @exCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{1 exercise} other{{count} exercises}}'**
  String exCount(int count);

  /// No description provided for @exNeverDone.
  ///
  /// In en, this message translates to:
  /// **'Not done yet'**
  String get exNeverDone;

  /// No description provided for @exOwn.
  ///
  /// In en, this message translates to:
  /// **'Own'**
  String get exOwn;

  /// No description provided for @exArchived.
  ///
  /// In en, this message translates to:
  /// **'Deleted'**
  String get exArchived;

  /// No description provided for @exAdd.
  ///
  /// In en, this message translates to:
  /// **'New exercise'**
  String get exAdd;

  /// No description provided for @exEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit exercise'**
  String get exEdit;

  /// No description provided for @exDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete exercise'**
  String get exDelete;

  /// No description provided for @exFieldName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get exFieldName;

  /// No description provided for @exFieldNameHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Cable Y raise'**
  String get exFieldNameHint;

  /// No description provided for @exFieldMuscle.
  ///
  /// In en, this message translates to:
  /// **'Muscle group'**
  String get exFieldMuscle;

  /// No description provided for @exFieldPhoto.
  ///
  /// In en, this message translates to:
  /// **'Photo'**
  String get exFieldPhoto;

  /// No description provided for @exPhotoChange.
  ///
  /// In en, this message translates to:
  /// **'Change'**
  String get exPhotoChange;

  /// No description provided for @exPhotoRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get exPhotoRemove;

  /// No description provided for @exPhotoNotSaved.
  ///
  /// In en, this message translates to:
  /// **'The exercise is saved, but not its photo. Try adding the photo again.'**
  String get exPhotoNotSaved;

  /// No description provided for @exPhotoShow.
  ///
  /// In en, this message translates to:
  /// **'Show the photo'**
  String get exPhotoShow;

  /// No description provided for @exPhotoPrivacy.
  ///
  /// In en, this message translates to:
  /// **'Stays on this phone. It is not synced or put in this app\'s backups and exports.'**
  String get exPhotoPrivacy;

  /// No description provided for @exFieldVideo.
  ///
  /// In en, this message translates to:
  /// **'Video link'**
  String get exFieldVideo;

  /// No description provided for @exFieldVideoHint.
  ///
  /// In en, this message translates to:
  /// **'YouTube link (optional)'**
  String get exFieldVideoHint;

  /// No description provided for @exFieldMeasure.
  ///
  /// In en, this message translates to:
  /// **'Measured by'**
  String get exFieldMeasure;

  /// No description provided for @exMeasureWeight.
  ///
  /// In en, this message translates to:
  /// **'Weight × reps'**
  String get exMeasureWeight;

  /// No description provided for @exMeasureTime.
  ///
  /// In en, this message translates to:
  /// **'Time'**
  String get exMeasureTime;

  /// No description provided for @exMeasureText.
  ///
  /// In en, this message translates to:
  /// **'Text'**
  String get exMeasureText;

  /// No description provided for @exMeasureWeightHelp.
  ///
  /// In en, this message translates to:
  /// **'Weight and repetitions.'**
  String get exMeasureWeightHelp;

  /// No description provided for @exMeasureTimeHelp.
  ///
  /// In en, this message translates to:
  /// **'Seconds instead of repetitions, e.g. a plank.'**
  String get exMeasureTimeHelp;

  /// No description provided for @exMeasureTextHelp.
  ///
  /// In en, this message translates to:
  /// **'A word instead of a weight, e.g. the colour of a band.'**
  String get exMeasureTextHelp;

  /// No description provided for @exMeasureChoice.
  ///
  /// In en, this message translates to:
  /// **'List'**
  String get exMeasureChoice;

  /// No description provided for @exMeasureChoiceHelp.
  ///
  /// In en, this message translates to:
  /// **'Pick each set\'s load from your own list, e.g. band colours. Reps stay numbers.'**
  String get exMeasureChoiceHelp;

  /// No description provided for @choiceValues.
  ///
  /// In en, this message translates to:
  /// **'Values, in order'**
  String get choiceValues;

  /// No description provided for @choiceLaterIs.
  ///
  /// In en, this message translates to:
  /// **'Further down the list is'**
  String get choiceLaterIs;

  /// No description provided for @choiceHarder.
  ///
  /// In en, this message translates to:
  /// **'Harder'**
  String get choiceHarder;

  /// No description provided for @choiceEasier.
  ///
  /// In en, this message translates to:
  /// **'Easier'**
  String get choiceEasier;

  /// No description provided for @choiceAdd.
  ///
  /// In en, this message translates to:
  /// **'Add value'**
  String get choiceAdd;

  /// No description provided for @choiceNewHint.
  ///
  /// In en, this message translates to:
  /// **'New value, e.g. Green'**
  String get choiceNewHint;

  /// No description provided for @choiceLabelHint.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get choiceLabelHint;

  /// No description provided for @choiceRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove {label}'**
  String choiceRemove(String label);

  /// No description provided for @choiceColour.
  ///
  /// In en, this message translates to:
  /// **'Colour of {label}'**
  String choiceColour(String label);

  /// No description provided for @choiceNoColour.
  ///
  /// In en, this message translates to:
  /// **'No colour'**
  String get choiceNoColour;

  /// No description provided for @choiceEmpty.
  ///
  /// In en, this message translates to:
  /// **'Add the values you pick from, in order.'**
  String get choiceEmpty;

  /// No description provided for @choiceUseSaved.
  ///
  /// In en, this message translates to:
  /// **'Use a list'**
  String get choiceUseSaved;

  /// No description provided for @choiceSave.
  ///
  /// In en, this message translates to:
  /// **'Save list'**
  String get choiceSave;

  /// No description provided for @choiceSaveTitle.
  ///
  /// In en, this message translates to:
  /// **'Save this list'**
  String get choiceSaveTitle;

  /// No description provided for @choiceSaveBody.
  ///
  /// In en, this message translates to:
  /// **'Saved lists can be used in any plan. Each plan keeps its own copy.'**
  String get choiceSaveBody;

  /// No description provided for @choiceSaveName.
  ///
  /// In en, this message translates to:
  /// **'List name'**
  String get choiceSaveName;

  /// No description provided for @choiceSaved.
  ///
  /// In en, this message translates to:
  /// **'Saved as {name}'**
  String choiceSaved(String name);

  /// No description provided for @choiceBuiltIn.
  ///
  /// In en, this message translates to:
  /// **'Built in'**
  String get choiceBuiltIn;

  /// No description provided for @choiceYourLists.
  ///
  /// In en, this message translates to:
  /// **'Your lists'**
  String get choiceYourLists;

  /// No description provided for @choiceResistanceBands.
  ///
  /// In en, this message translates to:
  /// **'Resistance bands (colours)'**
  String get choiceResistanceBands;

  /// No description provided for @choiceAssistanceBands.
  ///
  /// In en, this message translates to:
  /// **'Assistance bands (colours)'**
  String get choiceAssistanceBands;

  /// No description provided for @choiceListSummary.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 value} other{{count} values}} · {direction}'**
  String choiceListSummary(int count, String direction);

  /// No description provided for @choiceHarderDown.
  ///
  /// In en, this message translates to:
  /// **'harder down the list'**
  String get choiceHarderDown;

  /// No description provided for @choiceEasierDown.
  ///
  /// In en, this message translates to:
  /// **'easier down the list'**
  String get choiceEasierDown;

  /// No description provided for @choiceDeleteSaved.
  ///
  /// In en, this message translates to:
  /// **'Delete {name}'**
  String choiceDeleteSaved(String name);

  /// No description provided for @choicePick.
  ///
  /// In en, this message translates to:
  /// **'Pick a value'**
  String get choicePick;

  /// No description provided for @choiceNoList.
  ///
  /// In en, this message translates to:
  /// **'This exercise has no list yet. Add values in the plan.'**
  String get choiceNoList;

  /// No description provided for @choiceClear.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get choiceClear;

  /// No description provided for @choiceTip.
  ///
  /// In en, this message translates to:
  /// **'{reps} reps at {from} last time: try {value}'**
  String choiceTip(int reps, String from, String value);

  /// No description provided for @choiceRecordHardest.
  ///
  /// In en, this message translates to:
  /// **'Hardest value'**
  String get choiceRecordHardest;

  /// No description provided for @choiceRecordMostReps.
  ///
  /// In en, this message translates to:
  /// **'Most reps by value'**
  String get choiceRecordMostReps;

  /// No description provided for @choiceProgressHint.
  ///
  /// In en, this message translates to:
  /// **'Hardest value of each workout; higher is harder.'**
  String get choiceProgressHint;

  /// No description provided for @choiceRepsAt.
  ///
  /// In en, this message translates to:
  /// **'{reps} reps'**
  String choiceRepsAt(int reps);

  /// No description provided for @exNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Give the exercise a name'**
  String get exNameRequired;

  /// No description provided for @exVideoInvalid.
  ///
  /// In en, this message translates to:
  /// **'This does not look like a link'**
  String get exVideoInvalid;

  /// No description provided for @exDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete {name}?'**
  String exDeleteTitle(String name);

  /// No description provided for @exDeleteBody.
  ///
  /// In en, this message translates to:
  /// **'It leaves the exercise list. Workouts you trained it in stay as they are.'**
  String get exDeleteBody;

  /// No description provided for @exEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No exercises yet'**
  String get exEmptyTitle;

  /// No description provided for @exEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Import a program or add an exercise of your own.'**
  String get exEmptyBody;

  /// No description provided for @exNoMatchTitle.
  ///
  /// In en, this message translates to:
  /// **'Nothing found'**
  String get exNoMatchTitle;

  /// No description provided for @exNoMatchBody.
  ///
  /// In en, this message translates to:
  /// **'Try another name or clear the filters.'**
  String get exNoMatchBody;

  /// No description provided for @exClearFilters.
  ///
  /// In en, this message translates to:
  /// **'Clear filters'**
  String get exClearFilters;

  /// No description provided for @exWatchVideo.
  ///
  /// In en, this message translates to:
  /// **'Watch video'**
  String get exWatchVideo;

  /// No description provided for @exOpenVideo.
  ///
  /// In en, this message translates to:
  /// **'Open video'**
  String get exOpenVideo;

  /// No description provided for @exCoachNote.
  ///
  /// In en, this message translates to:
  /// **'From the program'**
  String get exCoachNote;

  /// No description provided for @exAlternatives.
  ///
  /// In en, this message translates to:
  /// **'Alternatives'**
  String get exAlternatives;

  /// No description provided for @exNotes.
  ///
  /// In en, this message translates to:
  /// **'My notes'**
  String get exNotes;

  /// No description provided for @exAddNote.
  ///
  /// In en, this message translates to:
  /// **'Add note'**
  String get exAddNote;

  /// No description provided for @exEditNote.
  ///
  /// In en, this message translates to:
  /// **'Edit note'**
  String get exEditNote;

  /// No description provided for @exNoteHint.
  ///
  /// In en, this message translates to:
  /// **'Seat height, grip, what to watch…'**
  String get exNoteHint;

  /// No description provided for @exNoNotes.
  ///
  /// In en, this message translates to:
  /// **'Keep your machine settings, grip and cues for next time here.'**
  String get exNoNotes;

  /// No description provided for @exNoteEdited.
  ///
  /// In en, this message translates to:
  /// **'edited'**
  String get exNoteEdited;

  /// No description provided for @exDeleteNote.
  ///
  /// In en, this message translates to:
  /// **'Delete note'**
  String get exDeleteNote;

  /// No description provided for @exShowAllNotes.
  ///
  /// In en, this message translates to:
  /// **'Show all ({count})'**
  String exShowAllNotes(int count);

  /// No description provided for @exShowLess.
  ///
  /// In en, this message translates to:
  /// **'Show less'**
  String get exShowLess;

  /// No description provided for @exRecords.
  ///
  /// In en, this message translates to:
  /// **'Records'**
  String get exRecords;

  /// No description provided for @exRecordWeight.
  ///
  /// In en, this message translates to:
  /// **'Heaviest'**
  String get exRecordWeight;

  /// No description provided for @exRecordOneRm.
  ///
  /// In en, this message translates to:
  /// **'Est. 1RM'**
  String get exRecordOneRm;

  /// No description provided for @exRecordReps.
  ///
  /// In en, this message translates to:
  /// **'Most reps'**
  String get exRecordReps;

  /// No description provided for @exRecordVolume.
  ///
  /// In en, this message translates to:
  /// **'Best volume'**
  String get exRecordVolume;

  /// No description provided for @exProgress.
  ///
  /// In en, this message translates to:
  /// **'Progress'**
  String get exProgress;

  /// No description provided for @exChartOneRm.
  ///
  /// In en, this message translates to:
  /// **'Est. 1RM'**
  String get exChartOneRm;

  /// No description provided for @exChartTopSet.
  ///
  /// In en, this message translates to:
  /// **'Top set'**
  String get exChartTopSet;

  /// No description provided for @exChartVolume.
  ///
  /// In en, this message translates to:
  /// **'Volume'**
  String get exChartVolume;

  /// No description provided for @exChartNeedsData.
  ///
  /// In en, this message translates to:
  /// **'Train it once more and a trend shows here.'**
  String get exChartNeedsData;

  /// No description provided for @exChartNoData.
  ///
  /// In en, this message translates to:
  /// **'No weights logged yet.'**
  String get exChartNoData;

  /// No description provided for @exHistory.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get exHistory;

  /// No description provided for @exNoHistoryTitle.
  ///
  /// In en, this message translates to:
  /// **'Not trained yet'**
  String get exNoHistoryTitle;

  /// No description provided for @exNoHistoryBody.
  ///
  /// In en, this message translates to:
  /// **'Once you log this exercise, every set shows up here.'**
  String get exNoHistoryBody;

  /// No description provided for @histViewWorkouts.
  ///
  /// In en, this message translates to:
  /// **'Workouts'**
  String get histViewWorkouts;

  /// No description provided for @histViewCalendar.
  ///
  /// In en, this message translates to:
  /// **'Calendar'**
  String get histViewCalendar;

  /// No description provided for @histViewProgress.
  ///
  /// In en, this message translates to:
  /// **'Progress'**
  String get histViewProgress;

  /// No description provided for @histThisWeek.
  ///
  /// In en, this message translates to:
  /// **'This week'**
  String get histThisWeek;

  /// No description provided for @histThisMonth.
  ///
  /// In en, this message translates to:
  /// **'This month'**
  String get histThisMonth;

  /// No description provided for @histTotal.
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get histTotal;

  /// No description provided for @histRecords.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{1 record} other{{count} records}}'**
  String histRecords(int count);

  /// No description provided for @histUnfinished.
  ///
  /// In en, this message translates to:
  /// **'Not finished'**
  String get histUnfinished;

  /// No description provided for @histEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No workouts yet'**
  String get histEmptyTitle;

  /// No description provided for @histEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Every workout you finish shows up here, with its sets, records and your progress over time.'**
  String get histEmptyBody;

  /// No description provided for @histEmptyImport.
  ///
  /// In en, this message translates to:
  /// **'Import past workouts'**
  String get histEmptyImport;

  /// No description provided for @histNoWorkoutThatDay.
  ///
  /// In en, this message translates to:
  /// **'No workout on this day.'**
  String get histNoWorkoutThatDay;

  /// No description provided for @histPrevMonth.
  ///
  /// In en, this message translates to:
  /// **'Previous month'**
  String get histPrevMonth;

  /// No description provided for @histNextMonth.
  ///
  /// In en, this message translates to:
  /// **'Next month'**
  String get histNextMonth;

  /// No description provided for @histTrainingDays.
  ///
  /// In en, this message translates to:
  /// **'Training days'**
  String get histTrainingDays;

  /// No description provided for @histPerWeek.
  ///
  /// In en, this message translates to:
  /// **'Days per week'**
  String get histPerWeek;

  /// No description provided for @histStreak.
  ///
  /// In en, this message translates to:
  /// **'Week streak'**
  String get histStreak;

  /// No description provided for @histExercisesTrained.
  ///
  /// In en, this message translates to:
  /// **'Exercises'**
  String get histExercisesTrained;

  /// No description provided for @histWeeklyVolume.
  ///
  /// In en, this message translates to:
  /// **'Weekly volume'**
  String get histWeeklyVolume;

  /// No description provided for @histWeeklyVolumeSub.
  ///
  /// In en, this message translates to:
  /// **'Weight × reps, last 12 weeks'**
  String get histWeeklyVolumeSub;

  /// No description provided for @histConsistency.
  ///
  /// In en, this message translates to:
  /// **'Consistency'**
  String get histConsistency;

  /// No description provided for @histConsistencySub.
  ///
  /// In en, this message translates to:
  /// **'Training days per week'**
  String get histConsistencySub;

  /// No description provided for @histDays.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{1 day} other{{count} days}}'**
  String histDays(int count);

  /// No description provided for @histMuscleSets.
  ///
  /// In en, this message translates to:
  /// **'Sets per muscle group'**
  String get histMuscleSets;

  /// No description provided for @histRangeThisWeek.
  ///
  /// In en, this message translates to:
  /// **'This week'**
  String get histRangeThisWeek;

  /// No description provided for @histRangeLastWeek.
  ///
  /// In en, this message translates to:
  /// **'Last week'**
  String get histRangeLastWeek;

  /// No description provided for @histRangeFourWeeks.
  ///
  /// In en, this message translates to:
  /// **'4 weeks'**
  String get histRangeFourWeeks;

  /// No description provided for @histMuscleFourWeeksSub.
  ///
  /// In en, this message translates to:
  /// **'Average per week over the last four weeks'**
  String get histMuscleFourWeeksSub;

  /// No description provided for @histMuscleNone.
  ///
  /// In en, this message translates to:
  /// **'No sets in this period.'**
  String get histMuscleNone;

  /// No description provided for @actTitle.
  ///
  /// In en, this message translates to:
  /// **'Activity'**
  String get actTitle;

  /// No description provided for @actWorkouts.
  ///
  /// In en, this message translates to:
  /// **'Workouts'**
  String get actWorkouts;

  /// No description provided for @actPerWeek.
  ///
  /// In en, this message translates to:
  /// **'Per week'**
  String get actPerWeek;

  /// No description provided for @actCurrentRun.
  ///
  /// In en, this message translates to:
  /// **'Current run'**
  String get actCurrentRun;

  /// No description provided for @actLongestRun.
  ///
  /// In en, this message translates to:
  /// **'Longest run'**
  String get actLongestRun;

  /// No description provided for @actWeeks.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{week in a row} other{weeks in a row}}'**
  String actWeeks(int count);

  /// No description provided for @actYearEmpty.
  ///
  /// In en, this message translates to:
  /// **'No workouts in this year.'**
  String get actYearEmpty;

  /// No description provided for @actTapDay.
  ///
  /// In en, this message translates to:
  /// **'Tap a day on the map to see its workouts.'**
  String get actTapDay;

  /// No description provided for @actDaySets.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{1 work set} other{{count} work sets}}'**
  String actDaySets(int count);

  /// No description provided for @actOlderYear.
  ///
  /// In en, this message translates to:
  /// **'Year before'**
  String get actOlderYear;

  /// No description provided for @actNewerYear.
  ///
  /// In en, this message translates to:
  /// **'Year after'**
  String get actNewerYear;

  /// No description provided for @actLegendHint.
  ///
  /// In en, this message translates to:
  /// **'Shaded by work sets'**
  String get actLegendHint;

  /// No description provided for @actLegendFewer.
  ///
  /// In en, this message translates to:
  /// **'Fewer'**
  String get actLegendFewer;

  /// No description provided for @actLegendMore.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get actLegendMore;

  /// No description provided for @actCardYear.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{1 workout this year} other{{count} workouts this year}}'**
  String actCardYear(int count);

  /// No description provided for @actCardRun.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No run of weeks going} one{1 week in a row} other{{count} weeks in a row}}'**
  String actCardRun(int count);

  /// No description provided for @volTitle.
  ///
  /// In en, this message translates to:
  /// **'Muscle volume'**
  String get volTitle;

  /// No description provided for @volRangeCustom.
  ///
  /// In en, this message translates to:
  /// **'Custom'**
  String get volRangeCustom;

  /// No description provided for @volAveragePerWeek.
  ///
  /// In en, this message translates to:
  /// **'average per week'**
  String get volAveragePerWeek;

  /// No description provided for @volMuscles.
  ///
  /// In en, this message translates to:
  /// **'Muscles'**
  String get volMuscles;

  /// No description provided for @volSetsPerWeek.
  ///
  /// In en, this message translates to:
  /// **'sets a week · vs before'**
  String get volSetsPerWeek;

  /// No description provided for @volRangeHint.
  ///
  /// In en, this message translates to:
  /// **'The light band marks 10–20 sets a week, where many lifters land when they want a muscle to grow. A guide, not a verdict: what suits you depends on your training.'**
  String get volRangeHint;

  /// No description provided for @volNotTrained.
  ///
  /// In en, this message translates to:
  /// **'Not trained in this period'**
  String get volNotTrained;

  /// No description provided for @volHowTitle.
  ///
  /// In en, this message translates to:
  /// **'How sets are counted'**
  String get volHowTitle;

  /// No description provided for @volHowBody.
  ///
  /// In en, this message translates to:
  /// **'A working set counts as one set for the exercise\'s main muscles and as half a set for the muscles that help. Drop sets and other sets that continue the one before count half; warm-ups do not count. A set to failure counts like any other.'**
  String get volHowBody;

  /// No description provided for @volLegendUnit.
  ///
  /// In en, this message translates to:
  /// **'sets a week'**
  String get volLegendUnit;

  /// No description provided for @volSourcesTotal.
  ///
  /// In en, this message translates to:
  /// **'{sets} sets in this period'**
  String volSourcesTotal(String sets);

  /// No description provided for @volSourcesNone.
  ///
  /// In en, this message translates to:
  /// **'Nothing trained this muscle in this period.'**
  String get volSourcesNone;

  /// No description provided for @volSourcesExercises.
  ///
  /// In en, this message translates to:
  /// **'Exercises'**
  String get volSourcesExercises;

  /// No description provided for @volSourcesWorkouts.
  ///
  /// In en, this message translates to:
  /// **'Workouts'**
  String get volSourcesWorkouts;

  /// No description provided for @volSets.
  ///
  /// In en, this message translates to:
  /// **'{sets} sets'**
  String volSets(String sets);

  /// No description provided for @volCardNone.
  ///
  /// In en, this message translates to:
  /// **'No sets this week yet.'**
  String get volCardNone;

  /// No description provided for @volCardTop.
  ///
  /// In en, this message translates to:
  /// **'This week: {muscles}'**
  String volCardTop(String muscles);

  /// No description provided for @histDuration.
  ///
  /// In en, this message translates to:
  /// **'Duration'**
  String get histDuration;

  /// No description provided for @histSetsLabel.
  ///
  /// In en, this message translates to:
  /// **'Sets'**
  String get histSetsLabel;

  /// No description provided for @histVolume.
  ///
  /// In en, this message translates to:
  /// **'Volume'**
  String get histVolume;

  /// No description provided for @histRecordsLabel.
  ///
  /// In en, this message translates to:
  /// **'Records'**
  String get histRecordsLabel;

  /// No description provided for @histEditWorkout.
  ///
  /// In en, this message translates to:
  /// **'Edit workout'**
  String get histEditWorkout;

  /// No description provided for @histDeleteWorkout.
  ///
  /// In en, this message translates to:
  /// **'Delete workout'**
  String get histDeleteWorkout;

  /// No description provided for @histDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete this workout?'**
  String get histDeleteTitle;

  /// No description provided for @histDeleteBody.
  ///
  /// In en, this message translates to:
  /// **'All sets logged in it ({sets}) are deleted too. This cannot be undone.'**
  String histDeleteBody(int sets);

  /// No description provided for @histNotFound.
  ///
  /// In en, this message translates to:
  /// **'This workout is no longer here.'**
  String get histNotFound;

  /// No description provided for @histNoteThatDay.
  ///
  /// In en, this message translates to:
  /// **'Note from that day'**
  String get histNoteThatDay;

  /// No description provided for @histWorkoutDeleted.
  ///
  /// In en, this message translates to:
  /// **'Workout deleted'**
  String get histWorkoutDeleted;

  /// No description provided for @tabExercises.
  ///
  /// In en, this message translates to:
  /// **'Exercises'**
  String get tabExercises;

  /// No description provided for @effortRir.
  ///
  /// In en, this message translates to:
  /// **'RIR'**
  String get effortRir;

  /// No description provided for @effortRpe.
  ///
  /// In en, this message translates to:
  /// **'RPE'**
  String get effortRpe;

  /// No description provided for @rpeTarget.
  ///
  /// In en, this message translates to:
  /// **'RPE {rpe}'**
  String rpeTarget(String rpe);

  /// No description provided for @editRpeTooltip.
  ///
  /// In en, this message translates to:
  /// **'Effort target (RPE)'**
  String get editRpeTooltip;

  /// No description provided for @editRpeNone.
  ///
  /// In en, this message translates to:
  /// **'No RPE'**
  String get editRpeNone;

  /// No description provided for @editRpeNoneLong.
  ///
  /// In en, this message translates to:
  /// **'No RPE target'**
  String get editRpeNoneLong;

  /// No description provided for @editRpeFailure.
  ///
  /// In en, this message translates to:
  /// **'RPE 10 · to failure'**
  String get editRpeFailure;

  /// No description provided for @tipDeloadBannerRpe.
  ///
  /// In en, this message translates to:
  /// **'Deload · RPE {rpe} at most. Go lighter today.'**
  String tipDeloadBannerRpe(String rpe);

  /// No description provided for @genRpe.
  ///
  /// In en, this message translates to:
  /// **'RPE targets'**
  String get genRpe;

  /// No description provided for @smartTitle.
  ///
  /// In en, this message translates to:
  /// **'Smart workout'**
  String get smartTitle;

  /// No description provided for @smartTodayCard.
  ///
  /// In en, this message translates to:
  /// **'What should I train today?'**
  String get smartTodayCard;

  /// No description provided for @smartTodayCardBody.
  ///
  /// In en, this message translates to:
  /// **'A session for your gym, goal and recovery'**
  String get smartTodayCardBody;

  /// No description provided for @smartChoice.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get smartChoice;

  /// No description provided for @smartChoiceAuto.
  ///
  /// In en, this message translates to:
  /// **'Recommended'**
  String get smartChoiceAuto;

  /// No description provided for @smartChoiceMuscles.
  ///
  /// In en, this message translates to:
  /// **'Pick muscles'**
  String get smartChoiceMuscles;

  /// No description provided for @smartMusclesTitle.
  ///
  /// In en, this message translates to:
  /// **'Muscles to train'**
  String get smartMusclesTitle;

  /// No description provided for @smartMusclesDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get smartMusclesDone;

  /// No description provided for @smartMusclesNone.
  ///
  /// In en, this message translates to:
  /// **'None picked'**
  String get smartMusclesNone;

  /// No description provided for @smartMusclesMore.
  ///
  /// In en, this message translates to:
  /// **'{names} +{count}'**
  String smartMusclesMore(String names, int count);

  /// No description provided for @smartWhyAuto.
  ///
  /// In en, this message translates to:
  /// **'Recommended {day}: fresh muscles with the most left to do this week'**
  String smartWhyAuto(String day);

  /// No description provided for @smartWhySplit.
  ///
  /// In en, this message translates to:
  /// **'Your {day} day'**
  String smartWhySplit(String day);

  /// No description provided for @smartWhyMuscles.
  ///
  /// In en, this message translates to:
  /// **'The muscles you picked'**
  String get smartWhyMuscles;

  /// Compact target muscle line: recovery percent, then work sets done this week of the weekly target.
  ///
  /// In en, this message translates to:
  /// **'{percent}% · {sets}/{target} sets'**
  String smartTargetShort(int percent, int sets, int target);

  /// No description provided for @smartTargetLegend.
  ///
  /// In en, this message translates to:
  /// **'% recovered · work sets this week of the weekly target'**
  String get smartTargetLegend;

  /// No description provided for @smartEstimate.
  ///
  /// In en, this message translates to:
  /// **'about {minutes} of {available} min'**
  String smartEstimate(int minutes, int available);

  /// No description provided for @smartSupersets.
  ///
  /// In en, this message translates to:
  /// **'Lifts are paired in supersets to fit the time'**
  String get smartSupersets;

  /// No description provided for @smartLoad.
  ///
  /// In en, this message translates to:
  /// **'{weight} {unit}'**
  String smartLoad(String weight, String unit);

  /// No description provided for @smartLoadProgression.
  ///
  /// In en, this message translates to:
  /// **'next step'**
  String get smartLoadProgression;

  /// No description provided for @smartLoadMax.
  ///
  /// In en, this message translates to:
  /// **'from your best set'**
  String get smartLoadMax;

  /// No description provided for @smartLoadRelated.
  ///
  /// In en, this message translates to:
  /// **'from a similar lift'**
  String get smartLoadRelated;

  /// No description provided for @smartLoadStarter.
  ///
  /// In en, this message translates to:
  /// **'first time, start light'**
  String get smartLoadStarter;

  /// No description provided for @smartFirstNote.
  ///
  /// In en, this message translates to:
  /// **'First time: start around {weight} and find a weight that leaves two reps in reserve.'**
  String smartFirstNote(String weight);

  /// No description provided for @smartActions.
  ///
  /// In en, this message translates to:
  /// **'Exercise options'**
  String get smartActions;

  /// No description provided for @smartSupersetTag.
  ///
  /// In en, this message translates to:
  /// **'Superset {group}'**
  String smartSupersetTag(String group);

  /// No description provided for @smartActionSets.
  ///
  /// In en, this message translates to:
  /// **'Change sets'**
  String get smartActionSets;

  /// No description provided for @smartActionUp.
  ///
  /// In en, this message translates to:
  /// **'Move up'**
  String get smartActionUp;

  /// No description provided for @smartActionDown.
  ///
  /// In en, this message translates to:
  /// **'Move down'**
  String get smartActionDown;

  /// No description provided for @smartActionLess.
  ///
  /// In en, this message translates to:
  /// **'Recommend less'**
  String get smartActionLess;

  /// No description provided for @smartActionNever.
  ///
  /// In en, this message translates to:
  /// **'Don\'t recommend again'**
  String get smartActionNever;

  /// No description provided for @smartSetsTitle.
  ///
  /// In en, this message translates to:
  /// **'Working sets'**
  String get smartSetsTitle;

  /// No description provided for @smartAdd.
  ///
  /// In en, this message translates to:
  /// **'Add exercise'**
  String get smartAdd;

  /// No description provided for @smartSaveRoutine.
  ///
  /// In en, this message translates to:
  /// **'Save as routine'**
  String get smartSaveRoutine;

  /// No description provided for @smartSaved.
  ///
  /// In en, this message translates to:
  /// **'Saved to your routines'**
  String get smartSaved;

  /// No description provided for @smartLessDone.
  ///
  /// In en, this message translates to:
  /// **'{name} will come up less often'**
  String smartLessDone(String name);

  /// No description provided for @smartNeverDone.
  ///
  /// In en, this message translates to:
  /// **'{name} won\'t be recommended again'**
  String smartNeverDone(String name);

  /// No description provided for @smartConditioning.
  ///
  /// In en, this message translates to:
  /// **'Conditioning'**
  String get smartConditioning;

  /// No description provided for @smartConditioningLine.
  ///
  /// In en, this message translates to:
  /// **'{minutes} min of cardio to finish'**
  String smartConditioningLine(int minutes);

  /// No description provided for @smartCardioWarmUp.
  ///
  /// In en, this message translates to:
  /// **'Warm-up cardio'**
  String get smartCardioWarmUp;

  /// No description provided for @smartCardioWarmUpLine.
  ///
  /// In en, this message translates to:
  /// **'{minutes} min easy before lifting'**
  String smartCardioWarmUpLine(int minutes);

  /// No description provided for @smartCardioZone2.
  ///
  /// In en, this message translates to:
  /// **'Zone 2 block'**
  String get smartCardioZone2;

  /// No description provided for @smartCardioZone2Line.
  ///
  /// In en, this message translates to:
  /// **'{minutes} min easy in zone 2 to finish'**
  String smartCardioZone2Line(int minutes);

  /// No description provided for @smartCardioAdd.
  ///
  /// In en, this message translates to:
  /// **'Add cardio'**
  String get smartCardioAdd;

  /// No description provided for @smartCardioChoose.
  ///
  /// In en, this message translates to:
  /// **'Cardio in this workout'**
  String get smartCardioChoose;

  /// No description provided for @smartCardioAuto.
  ///
  /// In en, this message translates to:
  /// **'Suggested for your goal'**
  String get smartCardioAuto;

  /// No description provided for @smartCardioAutoHint.
  ///
  /// In en, this message translates to:
  /// **'Picked from your goal and the time you have'**
  String get smartCardioAutoHint;

  /// No description provided for @smartCardioWarmUpHint.
  ///
  /// In en, this message translates to:
  /// **'A few easy minutes before the first lift'**
  String get smartCardioWarmUpHint;

  /// No description provided for @smartCardioFinisherHint.
  ///
  /// In en, this message translates to:
  /// **'Short and hard after lifting; easy on tired legs'**
  String get smartCardioFinisherHint;

  /// No description provided for @smartCardioZone2Hint.
  ///
  /// In en, this message translates to:
  /// **'15 to 20 easy minutes for endurance and fat loss'**
  String get smartCardioZone2Hint;

  /// No description provided for @smartCardioNone.
  ///
  /// In en, this message translates to:
  /// **'No cardio'**
  String get smartCardioNone;

  /// No description provided for @smartAdaptedTitle.
  ///
  /// In en, this message translates to:
  /// **'Today\'s program day, adapted to this gym'**
  String get smartAdaptedTitle;

  /// No description provided for @smartAdaptedBody.
  ///
  /// In en, this message translates to:
  /// **'{day} of {program}: the same muscles and sets, {count, plural, one{1 exercise} other{{count} exercises}} swapped for what this gym has.'**
  String smartAdaptedBody(String day, String program, int count);

  /// No description provided for @smartAdaptedPaused.
  ///
  /// In en, this message translates to:
  /// **'{day} of {program}: your program is paused, so the day is trained as a workout of its own.'**
  String smartAdaptedPaused(String day, String program);

  /// No description provided for @smartAdaptedSwap.
  ///
  /// In en, this message translates to:
  /// **'{from} → {to}'**
  String smartAdaptedSwap(String from, String to);

  /// No description provided for @smartAdaptedStart.
  ///
  /// In en, this message translates to:
  /// **'Start adapted day'**
  String get smartAdaptedStart;

  /// No description provided for @smartProfileHint.
  ///
  /// In en, this message translates to:
  /// **'Set your goal and experience for better sessions'**
  String get smartProfileHint;

  /// No description provided for @smartGoal.
  ///
  /// In en, this message translates to:
  /// **'Goal: {goal}'**
  String smartGoal(String goal);

  /// No description provided for @smartWorkoutName.
  ///
  /// In en, this message translates to:
  /// **'Smart · {title}'**
  String smartWorkoutName(String title);

  /// No description provided for @profileTitle.
  ///
  /// In en, this message translates to:
  /// **'Training profile'**
  String get profileTitle;

  /// No description provided for @profileGoal.
  ///
  /// In en, this message translates to:
  /// **'Goal'**
  String get profileGoal;

  /// No description provided for @profileGoalLoseFat.
  ///
  /// In en, this message translates to:
  /// **'Lose fat'**
  String get profileGoalLoseFat;

  /// No description provided for @profileGoalGeneralFitness.
  ///
  /// In en, this message translates to:
  /// **'General fitness'**
  String get profileGoalGeneralFitness;

  /// No description provided for @profileGoalBuildMuscle.
  ///
  /// In en, this message translates to:
  /// **'Build muscle'**
  String get profileGoalBuildMuscle;

  /// No description provided for @profileGoalGetStronger.
  ///
  /// In en, this message translates to:
  /// **'Get stronger'**
  String get profileGoalGetStronger;

  /// No description provided for @profileLevel.
  ///
  /// In en, this message translates to:
  /// **'Experience'**
  String get profileLevel;

  /// No description provided for @profileLevelBeginner.
  ///
  /// In en, this message translates to:
  /// **'Beginner'**
  String get profileLevelBeginner;

  /// No description provided for @profileLevelIntermediate.
  ///
  /// In en, this message translates to:
  /// **'Intermediate'**
  String get profileLevelIntermediate;

  /// No description provided for @profileLevelAdvanced.
  ///
  /// In en, this message translates to:
  /// **'Advanced'**
  String get profileLevelAdvanced;

  /// No description provided for @profileDays.
  ///
  /// In en, this message translates to:
  /// **'Days per week'**
  String get profileDays;

  /// No description provided for @profileMinutes.
  ///
  /// In en, this message translates to:
  /// **'Usual session'**
  String get profileMinutes;

  /// No description provided for @profileSplit.
  ///
  /// In en, this message translates to:
  /// **'Split'**
  String get profileSplit;

  /// No description provided for @profileSplitAuto.
  ///
  /// In en, this message translates to:
  /// **'Auto'**
  String get profileSplitAuto;

  /// No description provided for @profileSplitFullBody.
  ///
  /// In en, this message translates to:
  /// **'Full body'**
  String get profileSplitFullBody;

  /// No description provided for @profileSplitUpperLower.
  ///
  /// In en, this message translates to:
  /// **'Upper / lower'**
  String get profileSplitUpperLower;

  /// No description provided for @profileSplitPushPullLegs.
  ///
  /// In en, this message translates to:
  /// **'Push / pull / legs'**
  String get profileSplitPushPullLegs;

  /// No description provided for @profileSplitAutoHint.
  ///
  /// In en, this message translates to:
  /// **'Auto trains {split} at {days} days a week'**
  String profileSplitAutoHint(String split, int days);

  /// No description provided for @profileRir.
  ///
  /// In en, this message translates to:
  /// **'Effort targets on working sets'**
  String get profileRir;

  /// No description provided for @profileRirHint.
  ///
  /// In en, this message translates to:
  /// **'Working sets get a target RIR (or RPE). Warm-ups never do.'**
  String get profileRirHint;

  /// No description provided for @profileVariety.
  ///
  /// In en, this message translates to:
  /// **'Exercise variety'**
  String get profileVariety;

  /// No description provided for @profileVarietyLow.
  ///
  /// In en, this message translates to:
  /// **'Low'**
  String get profileVarietyLow;

  /// No description provided for @profileVarietyMedium.
  ///
  /// In en, this message translates to:
  /// **'Medium'**
  String get profileVarietyMedium;

  /// No description provided for @profileVarietyHigh.
  ///
  /// In en, this message translates to:
  /// **'High'**
  String get profileVarietyHigh;

  /// No description provided for @profileVarietyHint.
  ///
  /// In en, this message translates to:
  /// **'Low keeps your usual lifts; high changes them from session to session'**
  String get profileVarietyHint;

  /// No description provided for @profileExercises.
  ///
  /// In en, this message translates to:
  /// **'Exercise preferences'**
  String get profileExercises;

  /// No description provided for @profileExercisesEmpty.
  ///
  /// In en, this message translates to:
  /// **'Mark exercises from the Smart workout: favourite, less often or never.'**
  String get profileExercisesEmpty;

  /// No description provided for @profilePrefFavorite.
  ///
  /// In en, this message translates to:
  /// **'Favourite'**
  String get profilePrefFavorite;

  /// No description provided for @profilePrefLess.
  ///
  /// In en, this message translates to:
  /// **'Less often'**
  String get profilePrefLess;

  /// No description provided for @profilePrefNever.
  ///
  /// In en, this message translates to:
  /// **'Never'**
  String get profilePrefNever;

  /// No description provided for @profilePrefClear.
  ///
  /// In en, this message translates to:
  /// **'No preference'**
  String get profilePrefClear;

  /// No description provided for @profileSettingsGroup.
  ///
  /// In en, this message translates to:
  /// **'Training'**
  String get profileSettingsGroup;

  /// No description provided for @profileSettingsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'{goal} · {days, plural, one{1 day} other{{days} days}} a week'**
  String profileSettingsSubtitle(String goal, int days);

  /// No description provided for @settingsDistanceUnit.
  ///
  /// In en, this message translates to:
  /// **'Distance unit'**
  String get settingsDistanceUnit;

  /// No description provided for @settingsDistanceKm.
  ///
  /// In en, this message translates to:
  /// **'Kilometres (km)'**
  String get settingsDistanceKm;

  /// No description provided for @settingsDistanceMi.
  ///
  /// In en, this message translates to:
  /// **'Miles (mi)'**
  String get settingsDistanceMi;

  /// No description provided for @settingsWeightStep.
  ///
  /// In en, this message translates to:
  /// **'Suggested weight step'**
  String get settingsWeightStep;

  /// No description provided for @settingsWeightStepUsual.
  ///
  /// In en, this message translates to:
  /// **'Automatic'**
  String get settingsWeightStepUsual;

  /// No description provided for @settingsWeightStepHint.
  ///
  /// In en, this message translates to:
  /// **'Suggested weights (warm-ups, progression, Smart workouts, the watch) are rounded to this step, so with 1 kg they never name 17.5 kg. Automatic uses your gym\'s weights, else your plates, else 2.5 kg (5 lb). Weights your gym lists still win. You can always type any weight, and your log never changes.'**
  String get settingsWeightStepHint;

  /// No description provided for @settingsDistanceHint.
  ///
  /// In en, this message translates to:
  /// **'Distances are always stored in metres. Until you pick a unit, it follows your weight unit.'**
  String get settingsDistanceHint;

  /// No description provided for @settingsTrackEffort.
  ///
  /// In en, this message translates to:
  /// **'Track effort (RIR/RPE)'**
  String get settingsTrackEffort;

  /// No description provided for @settingsTrackEffortOn.
  ///
  /// In en, this message translates to:
  /// **'Working sets ask for reps in reserve where the plan sets a target.'**
  String get settingsTrackEffortOn;

  /// No description provided for @settingsTrackEffortOff.
  ///
  /// In en, this message translates to:
  /// **'No effort column, targets or questions, here or on the watch. Progress goes by reps and weight. Effort you logged before stays saved.'**
  String get settingsTrackEffortOff;

  /// No description provided for @planEffortLabel.
  ///
  /// In en, this message translates to:
  /// **'Effort tracking (RIR/RPE)'**
  String get planEffortLabel;

  /// No description provided for @planEffortSetting.
  ///
  /// In en, this message translates to:
  /// **'As in Settings'**
  String get planEffortSetting;

  /// No description provided for @planEffortOn.
  ///
  /// In en, this message translates to:
  /// **'On'**
  String get planEffortOn;

  /// No description provided for @planEffortOff.
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get planEffortOff;

  /// No description provided for @planEffortSettingOnHelp.
  ///
  /// In en, this message translates to:
  /// **'Follows Settings, where effort tracking is on.'**
  String get planEffortSettingOnHelp;

  /// No description provided for @planEffortSettingOffHelp.
  ///
  /// In en, this message translates to:
  /// **'Follows Settings, where effort tracking is off.'**
  String get planEffortSettingOffHelp;

  /// No description provided for @planEffortOnHelp.
  ///
  /// In en, this message translates to:
  /// **'Working sets show and ask for effort here, whatever Settings say.'**
  String get planEffortOnHelp;

  /// No description provided for @planEffortOffHelp.
  ///
  /// In en, this message translates to:
  /// **'No effort targets or questions here; progress goes by reps and weight. Targets already set stay saved.'**
  String get planEffortOffHelp;

  /// No description provided for @settingsEffortScale.
  ///
  /// In en, this message translates to:
  /// **'Effort scale'**
  String get settingsEffortScale;

  /// No description provided for @settingsEffortRir.
  ///
  /// In en, this message translates to:
  /// **'RIR'**
  String get settingsEffortRir;

  /// No description provided for @settingsEffortRpe.
  ///
  /// In en, this message translates to:
  /// **'RPE'**
  String get settingsEffortRpe;

  /// No description provided for @settingsEffortHint.
  ///
  /// In en, this message translates to:
  /// **'RIR counts the reps left in reserve, RPE rates the effort out of 10: RPE is 10 minus RIR, so RIR 2 is RPE 8. Switching only changes how effort is shown and typed, never your log.'**
  String get settingsEffortHint;

  /// No description provided for @columnTime.
  ///
  /// In en, this message translates to:
  /// **'Time'**
  String get columnTime;

  /// No description provided for @cardioPace.
  ///
  /// In en, this message translates to:
  /// **'{pace} /{unit}'**
  String cardioPace(String pace, String unit);

  /// No description provided for @cardioSpeed.
  ///
  /// In en, this message translates to:
  /// **'{speed} {unit}/h'**
  String cardioSpeed(String speed, String unit);

  /// No description provided for @cardioTimeHint.
  ///
  /// In en, this message translates to:
  /// **'mm:ss'**
  String get cardioTimeHint;

  /// No description provided for @stopwatchStart.
  ///
  /// In en, this message translates to:
  /// **'Start stopwatch'**
  String get stopwatchStart;

  /// No description provided for @stopwatchStop.
  ///
  /// In en, this message translates to:
  /// **'Stop stopwatch'**
  String get stopwatchStop;

  /// No description provided for @inputCardio.
  ///
  /// In en, this message translates to:
  /// **'Cardio'**
  String get inputCardio;

  /// No description provided for @inputDistance.
  ///
  /// In en, this message translates to:
  /// **'Time + distance'**
  String get inputDistance;

  /// No description provided for @exMeasureDistance.
  ///
  /// In en, this message translates to:
  /// **'Time and distance'**
  String get exMeasureDistance;

  /// No description provided for @exMeasureDistanceHelp.
  ///
  /// In en, this message translates to:
  /// **'Cardio such as a run, a ride or a row; pace and speed are worked out for you.'**
  String get exMeasureDistanceHelp;

  /// No description provided for @editCardioTimeHint.
  ///
  /// In en, this message translates to:
  /// **'Time, e.g. 20:00'**
  String get editCardioTimeHint;

  /// No description provided for @editDistanceHint.
  ///
  /// In en, this message translates to:
  /// **'Distance ({unit})'**
  String editDistanceHint(String unit);

  /// No description provided for @exRecordDistance.
  ///
  /// In en, this message translates to:
  /// **'Farthest'**
  String get exRecordDistance;

  /// No description provided for @exRecordDuration.
  ///
  /// In en, this message translates to:
  /// **'Longest time'**
  String get exRecordDuration;

  /// No description provided for @exRecordPace.
  ///
  /// In en, this message translates to:
  /// **'Best pace'**
  String get exRecordPace;

  /// No description provided for @exChartDistance.
  ///
  /// In en, this message translates to:
  /// **'Distance'**
  String get exChartDistance;

  /// No description provided for @exChartDuration.
  ///
  /// In en, this message translates to:
  /// **'Time'**
  String get exChartDuration;

  /// No description provided for @exChartPace.
  ///
  /// In en, this message translates to:
  /// **'Pace'**
  String get exChartPace;

  /// No description provided for @exChartNoCardio.
  ///
  /// In en, this message translates to:
  /// **'No time or distance logged yet.'**
  String get exChartNoCardio;

  /// No description provided for @summaryDistance.
  ///
  /// In en, this message translates to:
  /// **'Distance'**
  String get summaryDistance;

  /// No description provided for @summaryCardioTime.
  ///
  /// In en, this message translates to:
  /// **'Cardio time'**
  String get summaryCardioTime;

  /// No description provided for @histDistance.
  ///
  /// In en, this message translates to:
  /// **'Distance'**
  String get histDistance;

  /// No description provided for @webToolsTitle.
  ///
  /// In en, this message translates to:
  /// **'MCP and API'**
  String get webToolsTitle;

  /// No description provided for @webToolsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Connect an assistant or make an API key, on the web'**
  String get webToolsSubtitle;

  /// No description provided for @webToolsFailed.
  ///
  /// In en, this message translates to:
  /// **'The web page did not open. Try again when you are online.'**
  String get webToolsFailed;

  /// No description provided for @cardioTitle.
  ///
  /// In en, this message translates to:
  /// **'Cardio'**
  String get cardioTitle;

  /// No description provided for @cardioTodayTitle.
  ///
  /// In en, this message translates to:
  /// **'Today\'s cardio'**
  String get cardioTodayTitle;

  /// No description provided for @cardioWeekTitle.
  ///
  /// In en, this message translates to:
  /// **'This week'**
  String get cardioWeekTitle;

  /// No description provided for @cardioProgressTitle.
  ///
  /// In en, this message translates to:
  /// **'Cardio progress'**
  String get cardioProgressTitle;

  /// No description provided for @cardioStartSession.
  ///
  /// In en, this message translates to:
  /// **'Start session'**
  String get cardioStartSession;

  /// No description provided for @cardioOptional.
  ///
  /// In en, this message translates to:
  /// **'Optional'**
  String get cardioOptional;

  /// No description provided for @cardioSettingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Cardio settings'**
  String get cardioSettingsTitle;

  /// No description provided for @cardioSettingsOpen.
  ///
  /// In en, this message translates to:
  /// **'Cardio settings'**
  String get cardioSettingsOpen;

  /// No description provided for @cardioSessionTitle.
  ///
  /// In en, this message translates to:
  /// **'{type} · {modality}'**
  String cardioSessionTitle(String type, String modality);

  /// No description provided for @cardioMinutes.
  ///
  /// In en, this message translates to:
  /// **'{minutes} min'**
  String cardioMinutes(int minutes);

  /// No description provided for @cardioModRun.
  ///
  /// In en, this message translates to:
  /// **'Run outside'**
  String get cardioModRun;

  /// No description provided for @cardioModTreadmill.
  ///
  /// In en, this message translates to:
  /// **'Treadmill'**
  String get cardioModTreadmill;

  /// No description provided for @cardioModRowing.
  ///
  /// In en, this message translates to:
  /// **'Rowing machine'**
  String get cardioModRowing;

  /// No description provided for @cardioModBike.
  ///
  /// In en, this message translates to:
  /// **'Stationary bike'**
  String get cardioModBike;

  /// No description provided for @cardioModAirBike.
  ///
  /// In en, this message translates to:
  /// **'Air bike'**
  String get cardioModAirBike;

  /// No description provided for @cardioModElliptical.
  ///
  /// In en, this message translates to:
  /// **'Elliptical'**
  String get cardioModElliptical;

  /// No description provided for @cardioModStairs.
  ///
  /// In en, this message translates to:
  /// **'Stair climber'**
  String get cardioModStairs;

  /// No description provided for @cardioModSkiErg.
  ///
  /// In en, this message translates to:
  /// **'Ski erg'**
  String get cardioModSkiErg;

  /// No description provided for @cardioModJumpRope.
  ///
  /// In en, this message translates to:
  /// **'Jump rope'**
  String get cardioModJumpRope;

  /// No description provided for @cardioModWalk.
  ///
  /// In en, this message translates to:
  /// **'Walk'**
  String get cardioModWalk;

  /// No description provided for @cardioTypeEasy.
  ///
  /// In en, this message translates to:
  /// **'Easy'**
  String get cardioTypeEasy;

  /// No description provided for @cardioTypeLong.
  ///
  /// In en, this message translates to:
  /// **'Long'**
  String get cardioTypeLong;

  /// No description provided for @cardioTypeTempo.
  ///
  /// In en, this message translates to:
  /// **'Tempo'**
  String get cardioTypeTempo;

  /// No description provided for @cardioTypeIntervals.
  ///
  /// In en, this message translates to:
  /// **'Intervals'**
  String get cardioTypeIntervals;

  /// No description provided for @cardioTypeHills.
  ///
  /// In en, this message translates to:
  /// **'Hills'**
  String get cardioTypeHills;

  /// No description provided for @cardioTypeHiit.
  ///
  /// In en, this message translates to:
  /// **'HIIT'**
  String get cardioTypeHiit;

  /// No description provided for @cardioTypeRecoveryWalk.
  ///
  /// In en, this message translates to:
  /// **'Recovery walk'**
  String get cardioTypeRecoveryWalk;

  /// No description provided for @cardioTypeRunWalk.
  ///
  /// In en, this message translates to:
  /// **'Run/walk'**
  String get cardioTypeRunWalk;

  /// No description provided for @cardioSegWarmup.
  ///
  /// In en, this message translates to:
  /// **'Warm-up'**
  String get cardioSegWarmup;

  /// No description provided for @cardioSegSteady.
  ///
  /// In en, this message translates to:
  /// **'Steady'**
  String get cardioSegSteady;

  /// No description provided for @cardioSegWork.
  ///
  /// In en, this message translates to:
  /// **'Work'**
  String get cardioSegWork;

  /// No description provided for @cardioSegRecovery.
  ///
  /// In en, this message translates to:
  /// **'Rest'**
  String get cardioSegRecovery;

  /// No description provided for @cardioSegCooldown.
  ///
  /// In en, this message translates to:
  /// **'Cool-down'**
  String get cardioSegCooldown;

  /// No description provided for @cardioSegRun.
  ///
  /// In en, this message translates to:
  /// **'Run'**
  String get cardioSegRun;

  /// No description provided for @cardioSegWalk.
  ///
  /// In en, this message translates to:
  /// **'Walk'**
  String get cardioSegWalk;

  /// No description provided for @cardioEffort.
  ///
  /// In en, this message translates to:
  /// **'Effort {effort}/10'**
  String cardioEffort(int effort);

  /// No description provided for @cardioZone.
  ///
  /// In en, this message translates to:
  /// **'Zone {zone}'**
  String cardioZone(int zone);

  /// No description provided for @cardioIncline.
  ///
  /// In en, this message translates to:
  /// **'{incline} % incline'**
  String cardioIncline(String incline);

  /// No description provided for @cardioRepeats.
  ///
  /// In en, this message translates to:
  /// **'{count} × {what}'**
  String cardioRepeats(int count, String what);

  /// No description provided for @cardioWhyHard.
  ///
  /// In en, this message translates to:
  /// **'A hard session is due this week.'**
  String get cardioWhyHard;

  /// No description provided for @cardioWhyEasy.
  ///
  /// In en, this message translates to:
  /// **'Easy aerobic work builds your base.'**
  String get cardioWhyEasy;

  /// No description provided for @cardioWhyLegs.
  ///
  /// In en, this message translates to:
  /// **'Your legs are still tired from lifting, so today is easy and spares them.'**
  String get cardioWhyLegs;

  /// No description provided for @cardioWhyBeforeKey.
  ///
  /// In en, this message translates to:
  /// **'An activity that matters is coming up, so today is easy and spares your legs.'**
  String get cardioWhyBeforeKey;

  /// No description provided for @cardioWhyPlanned.
  ///
  /// In en, this message translates to:
  /// **'It\'s in your plan for today.'**
  String get cardioWhyPlanned;

  /// No description provided for @cardioWhyAfterHard.
  ///
  /// In en, this message translates to:
  /// **'Yesterday was hard, so today is easy.'**
  String get cardioWhyAfterHard;

  /// No description provided for @cardioWhyWeekDone.
  ///
  /// In en, this message translates to:
  /// **'This week\'s cardio is done. This one is extra.'**
  String get cardioWhyWeekDone;

  /// No description provided for @cardioWhyRunWalk.
  ///
  /// In en, this message translates to:
  /// **'The next step of your run/walk plan.'**
  String get cardioWhyRunWalk;

  /// No description provided for @cardioPacesOwn.
  ///
  /// In en, this message translates to:
  /// **'Paces from your recent results'**
  String get cardioPacesOwn;

  /// No description provided for @cardioPacesDefault.
  ///
  /// In en, this message translates to:
  /// **'Beginner paces until you log a run'**
  String get cardioPacesDefault;

  /// No description provided for @cardioByEffort.
  ///
  /// In en, this message translates to:
  /// **'Go by effort: log a session with a distance to get paces'**
  String get cardioByEffort;

  /// No description provided for @cardioWeekSessions.
  ///
  /// In en, this message translates to:
  /// **'{done} of {total} sessions'**
  String cardioWeekSessions(int done, int total);

  /// No description provided for @cardioWeekMinutes.
  ///
  /// In en, this message translates to:
  /// **'{done} of {total} min'**
  String cardioWeekMinutes(int done, int total);

  /// No description provided for @cardioWeekStreak.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{First week} =1{1 week in a row before this} other{{count} weeks in a row before this}}'**
  String cardioWeekStreak(int count);

  /// No description provided for @cardioMixHard.
  ///
  /// In en, this message translates to:
  /// **'Hard'**
  String get cardioMixHard;

  /// No description provided for @cardioMixEasy.
  ///
  /// In en, this message translates to:
  /// **'Easy'**
  String get cardioMixEasy;

  /// No description provided for @cardioTrainOn.
  ///
  /// In en, this message translates to:
  /// **'Train on'**
  String get cardioTrainOn;

  /// No description provided for @cardioSuggested.
  ///
  /// In en, this message translates to:
  /// **'Suggested'**
  String get cardioSuggested;

  /// No description provided for @cardioGoal.
  ///
  /// In en, this message translates to:
  /// **'Goal'**
  String get cardioGoal;

  /// No description provided for @cardioGoalLoseFat.
  ///
  /// In en, this message translates to:
  /// **'Lose fat'**
  String get cardioGoalLoseFat;

  /// No description provided for @cardioGoalFitness.
  ///
  /// In en, this message translates to:
  /// **'General fitness'**
  String get cardioGoalFitness;

  /// No description provided for @cardioGoalMuscle.
  ///
  /// In en, this message translates to:
  /// **'Build muscle'**
  String get cardioGoalMuscle;

  /// No description provided for @cardioGoalStrength.
  ///
  /// In en, this message translates to:
  /// **'Get stronger'**
  String get cardioGoalStrength;

  /// No description provided for @cardioFocus.
  ///
  /// In en, this message translates to:
  /// **'Running'**
  String get cardioFocus;

  /// No description provided for @cardioFocusKeepFit.
  ///
  /// In en, this message translates to:
  /// **'Keep me fit'**
  String get cardioFocusKeepFit;

  /// No description provided for @cardioFocusBeginner.
  ///
  /// In en, this message translates to:
  /// **'Start running'**
  String get cardioFocusBeginner;

  /// No description provided for @cardioFocus5k.
  ///
  /// In en, this message translates to:
  /// **'5 km'**
  String get cardioFocus5k;

  /// No description provided for @cardioFocus10k.
  ///
  /// In en, this message translates to:
  /// **'10 km'**
  String get cardioFocus10k;

  /// No description provided for @cardioFavouriteAny.
  ///
  /// In en, this message translates to:
  /// **'Any'**
  String get cardioFavouriteAny;

  /// No description provided for @cardioActivitiesIDo.
  ///
  /// In en, this message translates to:
  /// **'Activities I do'**
  String get cardioActivitiesIDo;

  /// No description provided for @cardioActivitiesIDoLine.
  ///
  /// In en, this message translates to:
  /// **'Only these are suggested and planned. You can still start any other by hand.'**
  String get cardioActivitiesIDoLine;

  /// No description provided for @cardioActivitiesAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get cardioActivitiesAll;

  /// No description provided for @cardioActivitiesAllBut.
  ///
  /// In en, this message translates to:
  /// **'All but {name}'**
  String cardioActivitiesAllBut(String name);

  /// No description provided for @cardioActivitiesCount.
  ///
  /// In en, this message translates to:
  /// **'{done} of {all}'**
  String cardioActivitiesCount(int done, int all);

  /// No description provided for @cardioSettingsRowAll.
  ///
  /// In en, this message translates to:
  /// **'All activities'**
  String get cardioSettingsRowAll;

  /// No description provided for @cardioSettingsRowCount.
  ///
  /// In en, this message translates to:
  /// **'{done} of {all} activities'**
  String cardioSettingsRowCount(int done, int all);

  /// No description provided for @cardioSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get cardioSave;

  /// No description provided for @cardioSegmentOf.
  ///
  /// In en, this message translates to:
  /// **'Segment {index} of {total}'**
  String cardioSegmentOf(int index, int total);

  /// No description provided for @cardioNextSegment.
  ///
  /// In en, this message translates to:
  /// **'Next: {what}'**
  String cardioNextSegment(String what);

  /// No description provided for @cardioLastSegment.
  ///
  /// In en, this message translates to:
  /// **'Last segment'**
  String get cardioLastSegment;

  /// No description provided for @cardioTimerStart.
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get cardioTimerStart;

  /// No description provided for @cardioTimerPause.
  ///
  /// In en, this message translates to:
  /// **'Pause'**
  String get cardioTimerPause;

  /// No description provided for @cardioTimerResume.
  ///
  /// In en, this message translates to:
  /// **'Resume'**
  String get cardioTimerResume;

  /// No description provided for @cardioTimerNext.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get cardioTimerNext;

  /// No description provided for @cardioTimerDone.
  ///
  /// In en, this message translates to:
  /// **'All segments done'**
  String get cardioTimerDone;

  /// No description provided for @cardioTimerLeft.
  ///
  /// In en, this message translates to:
  /// **'{time} left'**
  String cardioTimerLeft(String time);

  /// No description provided for @cardioTimerGo.
  ///
  /// In en, this message translates to:
  /// **'Go {distance}'**
  String cardioTimerGo(String distance);

  /// No description provided for @cardioDetails.
  ///
  /// In en, this message translates to:
  /// **'Details'**
  String get cardioDetails;

  /// No description provided for @cardioDetailsTitle.
  ///
  /// In en, this message translates to:
  /// **'Cardio details'**
  String get cardioDetailsTitle;

  /// No description provided for @cardioDetailsFor.
  ///
  /// In en, this message translates to:
  /// **'For'**
  String get cardioDetailsFor;

  /// No description provided for @cardioWholeSession.
  ///
  /// In en, this message translates to:
  /// **'Whole session'**
  String get cardioWholeSession;

  /// No description provided for @cardioSegmentNumber.
  ///
  /// In en, this message translates to:
  /// **'Segment {index}'**
  String cardioSegmentNumber(int index);

  /// No description provided for @cardioInclineField.
  ///
  /// In en, this message translates to:
  /// **'Incline %'**
  String get cardioInclineField;

  /// No description provided for @cardioLevelField.
  ///
  /// In en, this message translates to:
  /// **'Level'**
  String get cardioLevelField;

  /// No description provided for @cardioCadenceField.
  ///
  /// In en, this message translates to:
  /// **'Cadence'**
  String get cardioCadenceField;

  /// No description provided for @cardioStrokeRateField.
  ///
  /// In en, this message translates to:
  /// **'Stroke rate'**
  String get cardioStrokeRateField;

  /// No description provided for @cardioHeartRateField.
  ///
  /// In en, this message translates to:
  /// **'Avg heart rate'**
  String get cardioHeartRateField;

  /// No description provided for @cardioCaloriesField.
  ///
  /// In en, this message translates to:
  /// **'Calories'**
  String get cardioCaloriesField;

  /// No description provided for @cardioDetailsSaved.
  ///
  /// In en, this message translates to:
  /// **'Details saved'**
  String get cardioDetailsSaved;

  /// No description provided for @cardioStatsTime.
  ///
  /// In en, this message translates to:
  /// **'Time per week'**
  String get cardioStatsTime;

  /// No description provided for @cardioStatsDistance.
  ///
  /// In en, this message translates to:
  /// **'Distance per week'**
  String get cardioStatsDistance;

  /// No description provided for @cardioStatsPace.
  ///
  /// In en, this message translates to:
  /// **'Pace'**
  String get cardioStatsPace;

  /// No description provided for @cardioStatsBest.
  ///
  /// In en, this message translates to:
  /// **'Best efforts'**
  String get cardioStatsBest;

  /// No description provided for @cardioStatsLongest.
  ///
  /// In en, this message translates to:
  /// **'Longest'**
  String get cardioStatsLongest;

  /// No description provided for @cardioStatsFarthest.
  ///
  /// In en, this message translates to:
  /// **'Farthest'**
  String get cardioStatsFarthest;

  /// No description provided for @cardioStatsByModality.
  ///
  /// In en, this message translates to:
  /// **'By kind'**
  String get cardioStatsByModality;

  /// No description provided for @cardioStatsSessions.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 session} other{{count} sessions}}'**
  String cardioStatsSessions(int count);

  /// No description provided for @cardioNoHistory.
  ///
  /// In en, this message translates to:
  /// **'No cardio yet'**
  String get cardioNoHistory;

  /// No description provided for @cardioNoHistoryBody.
  ///
  /// In en, this message translates to:
  /// **'Do today\'s session and your progress shows here.'**
  String get cardioNoHistoryBody;

  /// No description provided for @cardioHistoryCardLine.
  ///
  /// In en, this message translates to:
  /// **'{minutes} min of cardio this week'**
  String cardioHistoryCardLine(int minutes);

  /// No description provided for @cardioHistoryCardNone.
  ///
  /// In en, this message translates to:
  /// **'No cardio this week yet'**
  String get cardioHistoryCardNone;

  /// No description provided for @cardioDistanceLabel.
  ///
  /// In en, this message translates to:
  /// **'{distance}'**
  String cardioDistanceLabel(String distance);

  /// No description provided for @cardioHalfMarathon.
  ///
  /// In en, this message translates to:
  /// **'Half marathon'**
  String get cardioHalfMarathon;

  /// No description provided for @cardioStartFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not start the session'**
  String get cardioStartFailed;

  /// No description provided for @cardioModSwim.
  ///
  /// In en, this message translates to:
  /// **'Swim'**
  String get cardioModSwim;

  /// No description provided for @cardioModCycle.
  ///
  /// In en, this message translates to:
  /// **'Ride outside'**
  String get cardioModCycle;

  /// No description provided for @cardioModHike.
  ///
  /// In en, this message translates to:
  /// **'Hike'**
  String get cardioModHike;

  /// No description provided for @cardioModOther.
  ///
  /// In en, this message translates to:
  /// **'Other activity'**
  String get cardioModOther;

  /// No description provided for @cardioPacesDefaultSwim.
  ///
  /// In en, this message translates to:
  /// **'Beginner paces until you log a swim'**
  String get cardioPacesDefaultSwim;

  /// No description provided for @cardioElevationField.
  ///
  /// In en, this message translates to:
  /// **'Elevation gain (m)'**
  String get cardioElevationField;

  /// No description provided for @cardioPoolField.
  ///
  /// In en, this message translates to:
  /// **'Pool length (m)'**
  String get cardioPoolField;

  /// No description provided for @cardioLapsField.
  ///
  /// In en, this message translates to:
  /// **'Lengths'**
  String get cardioLapsField;

  /// No description provided for @cardioStrokeField.
  ///
  /// In en, this message translates to:
  /// **'Stroke'**
  String get cardioStrokeField;

  /// No description provided for @cardioEffortField.
  ///
  /// In en, this message translates to:
  /// **'Effort (1–10)'**
  String get cardioEffortField;

  /// No description provided for @cardioStrokeFreestyle.
  ///
  /// In en, this message translates to:
  /// **'Freestyle'**
  String get cardioStrokeFreestyle;

  /// No description provided for @cardioStrokeBreaststroke.
  ///
  /// In en, this message translates to:
  /// **'Breaststroke'**
  String get cardioStrokeBreaststroke;

  /// No description provided for @cardioStrokeBackstroke.
  ///
  /// In en, this message translates to:
  /// **'Backstroke'**
  String get cardioStrokeBackstroke;

  /// No description provided for @cardioStrokeButterfly.
  ///
  /// In en, this message translates to:
  /// **'Butterfly'**
  String get cardioStrokeButterfly;

  /// No description provided for @cardioStrokeMixed.
  ///
  /// In en, this message translates to:
  /// **'Mixed'**
  String get cardioStrokeMixed;

  /// No description provided for @cardioLogSession.
  ///
  /// In en, this message translates to:
  /// **'Log a session'**
  String get cardioLogSession;

  /// No description provided for @cardioLogTitle.
  ///
  /// In en, this message translates to:
  /// **'Log a session'**
  String get cardioLogTitle;

  /// No description provided for @cardioLogActivity.
  ///
  /// In en, this message translates to:
  /// **'Activity'**
  String get cardioLogActivity;

  /// No description provided for @cardioLogName.
  ///
  /// In en, this message translates to:
  /// **'What did you do?'**
  String get cardioLogName;

  /// No description provided for @cardioLogNameHint.
  ///
  /// In en, this message translates to:
  /// **'Football, tennis, yoga, climbing…'**
  String get cardioLogNameHint;

  /// No description provided for @cardioLogTime.
  ///
  /// In en, this message translates to:
  /// **'Time (minutes, or 1:05:00)'**
  String get cardioLogTime;

  /// No description provided for @cardioLogDistance.
  ///
  /// In en, this message translates to:
  /// **'Distance ({unit})'**
  String cardioLogDistance(String unit);

  /// No description provided for @cardioLogToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get cardioLogToday;

  /// No description provided for @cardioLogYesterday.
  ///
  /// In en, this message translates to:
  /// **'Yesterday'**
  String get cardioLogYesterday;

  /// No description provided for @cardioLogMissing.
  ///
  /// In en, this message translates to:
  /// **'Enter how long it took.'**
  String get cardioLogMissing;

  /// No description provided for @cardioLogNameMissing.
  ///
  /// In en, this message translates to:
  /// **'Name the activity.'**
  String get cardioLogNameMissing;

  /// No description provided for @cardioLogSaved.
  ///
  /// In en, this message translates to:
  /// **'{name} logged'**
  String cardioLogSaved(String name);

  /// No description provided for @cardioLogFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not log the session. Try again.'**
  String get cardioLogFailed;

  /// No description provided for @tipDeloadBannerPlain.
  ///
  /// In en, this message translates to:
  /// **'Deload · go lighter today.'**
  String get tipDeloadBannerPlain;

  /// No description provided for @tipIntroBanner.
  ///
  /// In en, this message translates to:
  /// **'Intro week · RIR {rir} or more. Stay well short of failure.'**
  String tipIntroBanner(String rir);

  /// No description provided for @tipIntroBannerRpe.
  ///
  /// In en, this message translates to:
  /// **'Intro week · RPE {rpe} at most. Stay well short of failure.'**
  String tipIntroBannerRpe(String rpe);

  /// No description provided for @tipIntroBannerPlain.
  ///
  /// In en, this message translates to:
  /// **'Intro week · stay well short of failure.'**
  String get tipIntroBannerPlain;

  /// No description provided for @tipIntro.
  ///
  /// In en, this message translates to:
  /// **'intro week, no increase'**
  String get tipIntro;

  /// No description provided for @rirAtLeast.
  ///
  /// In en, this message translates to:
  /// **'RIR {rir}+'**
  String rirAtLeast(String rir);

  /// No description provided for @rpeAtMost.
  ///
  /// In en, this message translates to:
  /// **'RPE ≤{rpe}'**
  String rpeAtMost(String rpe);

  /// No description provided for @weekKindTitle.
  ///
  /// In en, this message translates to:
  /// **'Week type'**
  String get weekKindTitle;

  /// No description provided for @weekKindNormal.
  ///
  /// In en, this message translates to:
  /// **'Normal'**
  String get weekKindNormal;

  /// No description provided for @weekKindIntro.
  ///
  /// In en, this message translates to:
  /// **'Intro'**
  String get weekKindIntro;

  /// No description provided for @weekKindDeload.
  ///
  /// In en, this message translates to:
  /// **'Deload'**
  String get weekKindDeload;

  /// No description provided for @weekKindNormalHelp.
  ///
  /// In en, this message translates to:
  /// **'Train to the plan\'s effort targets. Progress is tracked.'**
  String get weekKindNormalHelp;

  /// No description provided for @weekKindIntroHelp.
  ///
  /// In en, this message translates to:
  /// **'An easy first week. Stay well short of the effort target; nothing counts as missed and weights don\'t go up.'**
  String get weekKindIntroHelp;

  /// No description provided for @weekKindDeloadHelp.
  ///
  /// In en, this message translates to:
  /// **'A lighter week to recover. Weights drop; nothing counts as missed or as a step back.'**
  String get weekKindDeloadHelp;

  /// No description provided for @weekKindLooksLighter.
  ///
  /// In en, this message translates to:
  /// **'This week\'s targets are lighter than the week before. Is it a deload?'**
  String get weekKindLooksLighter;

  /// No description provided for @weekKindThisWeek.
  ///
  /// In en, this message translates to:
  /// **'This {unit, select, cycle{cycle} other{week}}'**
  String weekKindThisWeek(String unit);

  /// No description provided for @historyIntroWeekNote.
  ///
  /// In en, this message translates to:
  /// **'Done in an intro week: not counted as progress.'**
  String get historyIntroWeekNote;

  /// No description provided for @historyDeloadWeekNote.
  ///
  /// In en, this message translates to:
  /// **'Done in a deload week: not counted as progress.'**
  String get historyDeloadWeekNote;

  /// No description provided for @weeklyProgressEasy.
  ///
  /// In en, this message translates to:
  /// **'{kind} week'**
  String weeklyProgressEasy(String kind);

  /// No description provided for @editLoggedSet.
  ///
  /// In en, this message translates to:
  /// **'Edit set'**
  String get editLoggedSet;

  /// No description provided for @gpsTrack.
  ///
  /// In en, this message translates to:
  /// **'Track with GPS'**
  String get gpsTrack;

  /// No description provided for @gpsTrackWhy.
  ///
  /// In en, this message translates to:
  /// **'Measures distance and draws your route. Your location is read only while this session records, and the route stays on this phone.'**
  String get gpsTrackWhy;

  /// No description provided for @gpsAskFailed.
  ///
  /// In en, this message translates to:
  /// **'Location access is needed to track with GPS.'**
  String get gpsAskFailed;

  /// No description provided for @gpsDenied.
  ///
  /// In en, this message translates to:
  /// **'Location access is off for Sore Today. Allow it in Settings, or log the distance by hand.'**
  String get gpsDenied;

  /// No description provided for @gpsReduced.
  ///
  /// In en, this message translates to:
  /// **'Precise Location is off, so the route would be far out. Turn it on in Settings, or log the distance by hand.'**
  String get gpsReduced;

  /// No description provided for @gpsServicesOff.
  ///
  /// In en, this message translates to:
  /// **'Location Services are off on this phone. Turn them on in Settings, or log the distance by hand.'**
  String get gpsServicesOff;

  /// No description provided for @gpsNoBackground.
  ///
  /// In en, this message translates to:
  /// **'This phone won\'t record the route with the screen locked. Keep Sore Today open, or log the distance by hand.'**
  String get gpsNoBackground;

  /// No description provided for @gpsLost.
  ///
  /// In en, this message translates to:
  /// **'GPS stopped: location access was turned off. Log the rest by hand.'**
  String get gpsLost;

  /// No description provided for @gpsOpenSettings.
  ///
  /// In en, this message translates to:
  /// **'Open Settings'**
  String get gpsOpenSettings;

  /// No description provided for @gpsByHand.
  ///
  /// In en, this message translates to:
  /// **'Log by hand'**
  String get gpsByHand;

  /// No description provided for @gpsAutoPause.
  ///
  /// In en, this message translates to:
  /// **'Auto-pause when you stop'**
  String get gpsAutoPause;

  /// No description provided for @gpsAutoPaused.
  ///
  /// In en, this message translates to:
  /// **'Auto-paused'**
  String get gpsAutoPaused;

  /// No description provided for @gpsWaiting.
  ///
  /// In en, this message translates to:
  /// **'Waiting for GPS…'**
  String get gpsWaiting;

  /// No description provided for @gpsWeak.
  ///
  /// In en, this message translates to:
  /// **'Weak GPS signal'**
  String get gpsWeak;

  /// No description provided for @gpsOk.
  ///
  /// In en, this message translates to:
  /// **'GPS'**
  String get gpsOk;

  /// No description provided for @gpsDistance.
  ///
  /// In en, this message translates to:
  /// **'Distance'**
  String get gpsDistance;

  /// No description provided for @gpsMovingTime.
  ///
  /// In en, this message translates to:
  /// **'Moving time'**
  String get gpsMovingTime;

  /// No description provided for @gpsPace.
  ///
  /// In en, this message translates to:
  /// **'Pace'**
  String get gpsPace;

  /// No description provided for @gpsAvgPace.
  ///
  /// In en, this message translates to:
  /// **'Avg pace'**
  String get gpsAvgPace;

  /// No description provided for @gpsSpeed.
  ///
  /// In en, this message translates to:
  /// **'Speed'**
  String get gpsSpeed;

  /// No description provided for @gpsAvgSpeed.
  ///
  /// In en, this message translates to:
  /// **'Avg speed'**
  String get gpsAvgSpeed;

  /// No description provided for @gpsClimb.
  ///
  /// In en, this message translates to:
  /// **'Climb'**
  String get gpsClimb;

  /// No description provided for @gpsMeters.
  ///
  /// In en, this message translates to:
  /// **'{meters} m'**
  String gpsMeters(int meters);

  /// No description provided for @gpsToGo.
  ///
  /// In en, this message translates to:
  /// **'{distance} to go'**
  String gpsToGo(String distance);

  /// No description provided for @gpsNotificationTitle.
  ///
  /// In en, this message translates to:
  /// **'Recording your route'**
  String get gpsNotificationTitle;

  /// No description provided for @gpsNotificationText.
  ///
  /// In en, this message translates to:
  /// **'Sore Today is using GPS for your outing.'**
  String get gpsNotificationText;

  /// No description provided for @gpsRoute.
  ///
  /// In en, this message translates to:
  /// **'Route'**
  String get gpsRoute;

  /// No description provided for @gpsSplits.
  ///
  /// In en, this message translates to:
  /// **'Splits'**
  String get gpsSplits;

  /// No description provided for @gpsSplitKm.
  ///
  /// In en, this message translates to:
  /// **'Km {number}'**
  String gpsSplitKm(int number);

  /// No description provided for @gpsSplitMile.
  ///
  /// In en, this message translates to:
  /// **'Mile {number}'**
  String gpsSplitMile(int number);

  /// No description provided for @gpsRoutesTitle.
  ///
  /// In en, this message translates to:
  /// **'GPS routes'**
  String get gpsRoutesTitle;

  /// No description provided for @gpsRoutesHint.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No routes on this phone} =1{1 route on this phone} other{{count} routes on this phone}}. Only distance, time, climb and splits are synced.'**
  String gpsRoutesHint(int count);

  /// No description provided for @gpsDeleteRoutes.
  ///
  /// In en, this message translates to:
  /// **'Delete all routes'**
  String get gpsDeleteRoutes;

  /// No description provided for @gpsDeleteRoutesBody.
  ///
  /// In en, this message translates to:
  /// **'The maps of your outings are deleted from this phone for good. Their distance, time, climb and splits stay in your history.'**
  String get gpsDeleteRoutesBody;

  /// No description provided for @gpsRoutesInBackup.
  ///
  /// In en, this message translates to:
  /// **'Include routes in backups'**
  String get gpsRoutesInBackup;

  /// No description provided for @gpsRoutesInBackupHint.
  ///
  /// In en, this message translates to:
  /// **'Off: a backup keeps distance, time, climb and splits, not where you went.'**
  String get gpsRoutesInBackupHint;

  /// No description provided for @heartRateTitle.
  ///
  /// In en, this message translates to:
  /// **'Heart rate'**
  String get heartRateTitle;

  /// No description provided for @heartZonesTitle.
  ///
  /// In en, this message translates to:
  /// **'Heart-rate zones'**
  String get heartZonesTitle;

  /// No description provided for @heartZonesAutomatic.
  ///
  /// In en, this message translates to:
  /// **'Automatic'**
  String get heartZonesAutomatic;

  /// No description provided for @heartZonesManual.
  ///
  /// In en, this message translates to:
  /// **'Your own'**
  String get heartZonesManual;

  /// No description provided for @heartZonesUnknown.
  ///
  /// In en, this message translates to:
  /// **'Not known yet'**
  String get heartZonesUnknown;

  /// No description provided for @heartZonesUnknownHint.
  ///
  /// In en, this message translates to:
  /// **'Connect Apple Health for your resting heart rate and add your year of birth or maximum heart rate.'**
  String get heartZonesUnknownHint;

  /// No description provided for @heartZonesZone2.
  ///
  /// In en, this message translates to:
  /// **'Zone 2: {range}'**
  String heartZonesZone2(String range);

  /// No description provided for @heartZoneName.
  ///
  /// In en, this message translates to:
  /// **'Zone {zone}'**
  String heartZoneName(int zone);

  /// No description provided for @heartZonesFrom.
  ///
  /// In en, this message translates to:
  /// **'Worked out from'**
  String get heartZonesFrom;

  /// No description provided for @heartZonesBirthYear.
  ///
  /// In en, this message translates to:
  /// **'Year of birth'**
  String get heartZonesBirthYear;

  /// No description provided for @heartZonesMax.
  ///
  /// In en, this message translates to:
  /// **'Maximum heart rate'**
  String get heartZonesMax;

  /// No description provided for @heartZonesMaxHint.
  ///
  /// In en, this message translates to:
  /// **'Empty: estimated from your age.'**
  String get heartZonesMaxHint;

  /// No description provided for @heartZonesOwn.
  ///
  /// In en, this message translates to:
  /// **'Your own zones'**
  String get heartZonesOwn;

  /// No description provided for @heartZonesOwnHint.
  ///
  /// In en, this message translates to:
  /// **'The lowest beats per minute of zones 2 to 5, e.g. 133,146,159,172. Empty: automatic.'**
  String get heartZonesOwnHint;

  /// No description provided for @heartZoneAlerts.
  ///
  /// In en, this message translates to:
  /// **'Zone alerts on Apple Watch'**
  String get heartZoneAlerts;

  /// No description provided for @heartZoneAlertsHint.
  ///
  /// In en, this message translates to:
  /// **'A tap on the wrist after 20 seconds outside a segment\'s target zone.'**
  String get heartZoneAlertsHint;

  /// No description provided for @devicesTitle.
  ///
  /// In en, this message translates to:
  /// **'Devices'**
  String get devicesTitle;

  /// No description provided for @devicesSignalLive.
  ///
  /// In en, this message translates to:
  /// **'Devices: live'**
  String get devicesSignalLive;

  /// No description provided for @devicesSignalTrouble.
  ///
  /// In en, this message translates to:
  /// **'Devices: not responding'**
  String get devicesSignalTrouble;

  /// No description provided for @devicesSignalOff.
  ///
  /// In en, this message translates to:
  /// **'Devices: not connected'**
  String get devicesSignalOff;

  /// No description provided for @devicesWatch.
  ///
  /// In en, this message translates to:
  /// **'Apple Watch'**
  String get devicesWatch;

  /// No description provided for @devicesWatchUses.
  ///
  /// In en, this message translates to:
  /// **'Your sets and the rest timer'**
  String get devicesWatchUses;

  /// No description provided for @devicesWatchUsesHeart.
  ///
  /// In en, this message translates to:
  /// **'Your sets, the rest timer and heart rate'**
  String get devicesWatchUsesHeart;

  /// No description provided for @devicesStrapUses.
  ///
  /// In en, this message translates to:
  /// **'Heart rate'**
  String get devicesStrapUses;

  /// No description provided for @devicesStrapUsesWatch.
  ///
  /// In en, this message translates to:
  /// **'Heart rate, also on your watch'**
  String get devicesStrapUsesWatch;

  /// No description provided for @devicesLive.
  ///
  /// In en, this message translates to:
  /// **'Live'**
  String get devicesLive;

  /// No description provided for @devicesNotResponding.
  ///
  /// In en, this message translates to:
  /// **'Not responding'**
  String get devicesNotResponding;

  /// No description provided for @devicesNotRespondingHint.
  ///
  /// In en, this message translates to:
  /// **'The watch app is closed, or the watch is out of range or off your wrist. What you log there arrives once it\'s back.'**
  String get devicesNotRespondingHint;

  /// No description provided for @devicesNotOpen.
  ///
  /// In en, this message translates to:
  /// **'Not open'**
  String get devicesNotOpen;

  /// No description provided for @devicesNotOpenHint.
  ///
  /// In en, this message translates to:
  /// **'Open the app on your watch to follow this workout there.'**
  String get devicesNotOpenHint;

  /// No description provided for @devicesConnecting.
  ///
  /// In en, this message translates to:
  /// **'Connecting…'**
  String get devicesConnecting;

  /// No description provided for @devicesNoHeartRate.
  ///
  /// In en, this message translates to:
  /// **'No heart rate'**
  String get devicesNoHeartRate;

  /// No description provided for @devicesNoHeartRateHint.
  ///
  /// In en, this message translates to:
  /// **'Connected, but no beats are coming in. Wet the pads and check the strap sits snugly.'**
  String get devicesNoHeartRateHint;

  /// No description provided for @devicesLost.
  ///
  /// In en, this message translates to:
  /// **'Connection lost'**
  String get devicesLost;

  /// No description provided for @devicesLostHint.
  ///
  /// In en, this message translates to:
  /// **'It reconnects by itself. Keep the strap on and near your phone.'**
  String get devicesLostHint;

  /// No description provided for @devicesBpm.
  ///
  /// In en, this message translates to:
  /// **'{bpm} bpm'**
  String devicesBpm(int bpm);

  /// No description provided for @devicesBattery.
  ///
  /// In en, this message translates to:
  /// **'Battery {percent}%'**
  String devicesBattery(int percent);

  /// No description provided for @devicesOpenOnWatch.
  ///
  /// In en, this message translates to:
  /// **'Open on watch'**
  String get devicesOpenOnWatch;

  /// No description provided for @devicesOpenAsked.
  ///
  /// In en, this message translates to:
  /// **'Asked the watch to open the workout.'**
  String get devicesOpenAsked;

  /// No description provided for @devicesOpenFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t reach the watch.'**
  String get devicesOpenFailed;

  /// No description provided for @devicesStrapSettings.
  ///
  /// In en, this message translates to:
  /// **'Heart rate settings'**
  String get devicesStrapSettings;

  /// No description provided for @watchLiveTitle.
  ///
  /// In en, this message translates to:
  /// **'Live from Apple Watch'**
  String get watchLiveTitle;

  /// No description provided for @watchLiveWaiting.
  ///
  /// In en, this message translates to:
  /// **'Waiting for Apple Watch…'**
  String get watchLiveWaiting;

  /// No description provided for @watchLivePause.
  ///
  /// In en, this message translates to:
  /// **'Pause'**
  String get watchLivePause;

  /// No description provided for @watchLiveResume.
  ///
  /// In en, this message translates to:
  /// **'Resume'**
  String get watchLiveResume;

  /// No description provided for @watchLiveNext.
  ///
  /// In en, this message translates to:
  /// **'Next segment'**
  String get watchLiveNext;

  /// No description provided for @watchLiveEnd.
  ///
  /// In en, this message translates to:
  /// **'End'**
  String get watchLiveEnd;

  /// No description provided for @watchLiveZone.
  ///
  /// In en, this message translates to:
  /// **'ZONE {zone}'**
  String watchLiveZone(int zone);

  /// No description provided for @watchLiveLeft.
  ///
  /// In en, this message translates to:
  /// **'{amount} left'**
  String watchLiveLeft(String amount);

  /// No description provided for @watchLiveOf.
  ///
  /// In en, this message translates to:
  /// **'{segment} of {segments}'**
  String watchLiveOf(int segment, int segments);

  /// No description provided for @watchLivePaused.
  ///
  /// In en, this message translates to:
  /// **'Paused'**
  String get watchLivePaused;

  /// No description provided for @watchLiveEstimate.
  ///
  /// In en, this message translates to:
  /// **'est.'**
  String get watchLiveEstimate;

  /// No description provided for @cardioStatsZones.
  ///
  /// In en, this message translates to:
  /// **'Time in heart-rate zones'**
  String get cardioStatsZones;

  /// No description provided for @cardioStatsOnTarget.
  ///
  /// In en, this message translates to:
  /// **'{percent}% of planned zone time on target'**
  String cardioStatsOnTarget(int percent);

  /// No description provided for @heartRateSourceTitle.
  ///
  /// In en, this message translates to:
  /// **'Heart-rate source'**
  String get heartRateSourceTitle;

  /// No description provided for @heartRateSourceAutomatic.
  ///
  /// In en, this message translates to:
  /// **'Automatic'**
  String get heartRateSourceAutomatic;

  /// No description provided for @heartRateSourceWatch.
  ///
  /// In en, this message translates to:
  /// **'Apple Watch'**
  String get heartRateSourceWatch;

  /// No description provided for @heartRateSourceStrap.
  ///
  /// In en, this message translates to:
  /// **'Bluetooth strap'**
  String get heartRateSourceStrap;

  /// No description provided for @heartRateSourceNone.
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get heartRateSourceNone;

  /// No description provided for @heartRateUsingStrap.
  ///
  /// In en, this message translates to:
  /// **'Using {strap}; Apple Watch when the strap is off'**
  String heartRateUsingStrap(String strap);

  /// No description provided for @heartRateUsingWatch.
  ///
  /// In en, this message translates to:
  /// **'Using Apple Watch; a strap paired here comes first'**
  String get heartRateUsingWatch;

  /// No description provided for @heartRateUsingWatchOnly.
  ///
  /// In en, this message translates to:
  /// **'Only Apple Watch, even with a strap on'**
  String get heartRateUsingWatchOnly;

  /// No description provided for @heartRateUsingStrapOnly.
  ///
  /// In en, this message translates to:
  /// **'Only {strap}; no heart rate when it is off'**
  String heartRateUsingStrapOnly(String strap);

  /// No description provided for @heartRateNoStrap.
  ///
  /// In en, this message translates to:
  /// **'Pair a strap below'**
  String get heartRateNoStrap;

  /// No description provided for @heartRateUsingNone.
  ///
  /// In en, this message translates to:
  /// **'No heart rate during workouts'**
  String get heartRateUsingNone;

  /// No description provided for @strapTitle.
  ///
  /// In en, this message translates to:
  /// **'Bluetooth strap'**
  String get strapTitle;

  /// No description provided for @strapForget.
  ///
  /// In en, this message translates to:
  /// **'Forget'**
  String get strapForget;

  /// No description provided for @strapFind.
  ///
  /// In en, this message translates to:
  /// **'Find a strap'**
  String get strapFind;

  /// No description provided for @strapFindHint.
  ///
  /// In en, this message translates to:
  /// **'Polar, Garmin, Wahoo or any standard heart-rate strap'**
  String get strapFindHint;

  /// No description provided for @strapConnected.
  ///
  /// In en, this message translates to:
  /// **'Connected'**
  String get strapConnected;

  /// No description provided for @strapConnecting.
  ///
  /// In en, this message translates to:
  /// **'Connecting…'**
  String get strapConnecting;

  /// No description provided for @strapDisconnected.
  ///
  /// In en, this message translates to:
  /// **'Not connected'**
  String get strapDisconnected;

  /// No description provided for @strapNotUsed.
  ///
  /// In en, this message translates to:
  /// **'Not in use'**
  String get strapNotUsed;

  /// No description provided for @strapScanFailed.
  ///
  /// In en, this message translates to:
  /// **'Bluetooth is off or not allowed for Sore Today'**
  String get strapScanFailed;

  /// No description provided for @strapSearching.
  ///
  /// In en, this message translates to:
  /// **'Searching… put the strap on so it wakes up'**
  String get strapSearching;

  /// No description provided for @strapTapToPair.
  ///
  /// In en, this message translates to:
  /// **'Tap your strap to pair it'**
  String get strapTapToPair;

  /// No description provided for @strapSignal.
  ///
  /// In en, this message translates to:
  /// **'Signal {bars}/4'**
  String strapSignal(int bars);

  /// No description provided for @watchConflictTitle.
  ///
  /// In en, this message translates to:
  /// **'Workout from Apple Watch'**
  String get watchConflictTitle;

  /// No description provided for @watchConflictBody.
  ///
  /// In en, this message translates to:
  /// **'Your watch started {name} while this phone had another workout open. Keep both workouts, or put the watch\'s sets into the one open here?'**
  String watchConflictBody(String name);

  /// No description provided for @watchConflictKeepBoth.
  ///
  /// In en, this message translates to:
  /// **'Keep both'**
  String get watchConflictKeepBoth;

  /// No description provided for @watchConflictMerge.
  ///
  /// In en, this message translates to:
  /// **'Merge'**
  String get watchConflictMerge;

  /// No description provided for @cardioChooseActivity.
  ///
  /// In en, this message translates to:
  /// **'Choose activity'**
  String get cardioChooseActivity;

  /// No description provided for @cardioChooseActivityLine.
  ///
  /// In en, this message translates to:
  /// **'Any activity, with a goal or just going'**
  String get cardioChooseActivityLine;

  /// No description provided for @cardioGroupAtGym.
  ///
  /// In en, this message translates to:
  /// **'At {gym}'**
  String cardioGroupAtGym(String gym);

  /// No description provided for @cardioGroupMachines.
  ///
  /// In en, this message translates to:
  /// **'Machines'**
  String get cardioGroupMachines;

  /// No description provided for @cardioGroupNoEquipment.
  ///
  /// In en, this message translates to:
  /// **'No equipment needed'**
  String get cardioGroupNoEquipment;

  /// No description provided for @cardioGroupElsewhere.
  ///
  /// In en, this message translates to:
  /// **'Not at this gym'**
  String get cardioGroupElsewhere;

  /// No description provided for @cardioGroupSkipped.
  ///
  /// In en, this message translates to:
  /// **'Not in your activities'**
  String get cardioGroupSkipped;

  /// No description provided for @cardioGroupElsewhereLine.
  ///
  /// In en, this message translates to:
  /// **'Offered anyway, for when you are somewhere else'**
  String get cardioGroupElsewhereLine;

  /// No description provided for @cardioGoalTitle.
  ///
  /// In en, this message translates to:
  /// **'Goal'**
  String get cardioGoalTitle;

  /// No description provided for @cardioGoalNone.
  ///
  /// In en, this message translates to:
  /// **'No goal'**
  String get cardioGoalNone;

  /// No description provided for @cardioGoalTime.
  ///
  /// In en, this message translates to:
  /// **'Time'**
  String get cardioGoalTime;

  /// No description provided for @cardioGoalDistance.
  ///
  /// In en, this message translates to:
  /// **'Distance'**
  String get cardioGoalDistance;

  /// No description provided for @cardioGoalNoneLine.
  ///
  /// In en, this message translates to:
  /// **'Runs until you end it.'**
  String get cardioGoalNoneLine;

  /// No description provided for @cardioGoalCustom.
  ///
  /// In en, this message translates to:
  /// **'Custom'**
  String get cardioGoalCustom;

  /// No description provided for @cardioGoalMinutesField.
  ///
  /// In en, this message translates to:
  /// **'Minutes'**
  String get cardioGoalMinutesField;

  /// No description provided for @cardioGoalDistanceField.
  ///
  /// In en, this message translates to:
  /// **'Distance ({unit})'**
  String cardioGoalDistanceField(String unit);

  /// No description provided for @cardioGoalInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a number above zero.'**
  String get cardioGoalInvalid;

  /// No description provided for @cardioGoalStart.
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get cardioGoalStart;

  /// No description provided for @cardioGoalUnmeasuredLine.
  ///
  /// In en, this message translates to:
  /// **'Nothing measures the distance here: end when your machine shows it.'**
  String get cardioGoalUnmeasuredLine;

  /// No description provided for @cardioFreeName.
  ///
  /// In en, this message translates to:
  /// **'{activity} · {goal}'**
  String cardioFreeName(String activity, String goal);

  /// No description provided for @cardioGoalOf.
  ///
  /// In en, this message translates to:
  /// **'Goal {goal}'**
  String cardioGoalOf(String goal);

  /// No description provided for @cardioGoalOpenLive.
  ///
  /// In en, this message translates to:
  /// **'No goal: end when you like'**
  String get cardioGoalOpenLive;

  /// No description provided for @cardioGoalReached.
  ///
  /// In en, this message translates to:
  /// **'Goal reached. Keep going or finish.'**
  String get cardioGoalReached;

  /// No description provided for @cardioGoalElapsed.
  ///
  /// In en, this message translates to:
  /// **'Elapsed'**
  String get cardioGoalElapsed;

  /// No description provided for @cardioTimerFinish.
  ///
  /// In en, this message translates to:
  /// **'Finish'**
  String get cardioTimerFinish;

  /// No description provided for @cardioGoalDone.
  ///
  /// In en, this message translates to:
  /// **'Session done. Finish the workout to save it.'**
  String get cardioGoalDone;

  /// No description provided for @cardioSuggestedToday.
  ///
  /// In en, this message translates to:
  /// **'Suggested for today'**
  String get cardioSuggestedToday;

  /// No description provided for @cardioActivitiesTitle.
  ///
  /// In en, this message translates to:
  /// **'Start an activity'**
  String get cardioActivitiesTitle;

  /// No description provided for @cardioActivitiesLine.
  ///
  /// In en, this message translates to:
  /// **'Just go, set a goal or let the app guide you.'**
  String get cardioActivitiesLine;

  /// No description provided for @cardioMoreActivities.
  ///
  /// In en, this message translates to:
  /// **'More activities'**
  String get cardioMoreActivities;

  /// No description provided for @cardioFewerActivities.
  ///
  /// In en, this message translates to:
  /// **'Fewer activities'**
  String get cardioFewerActivities;

  /// No description provided for @cardioWayJustGo.
  ///
  /// In en, this message translates to:
  /// **'Just go'**
  String get cardioWayJustGo;

  /// No description provided for @cardioWayGoal.
  ///
  /// In en, this message translates to:
  /// **'Set a goal'**
  String get cardioWayGoal;

  /// No description provided for @cardioWayGuided.
  ///
  /// In en, this message translates to:
  /// **'Build'**
  String get cardioWayGuided;

  /// No description provided for @cardioJustGoLine.
  ///
  /// In en, this message translates to:
  /// **'Starts now. The app only measures your time, distance and heart rate.'**
  String get cardioJustGoLine;

  /// No description provided for @cardioJustGoLineNoDistance.
  ///
  /// In en, this message translates to:
  /// **'Starts now. The app only measures your time and heart rate.'**
  String get cardioJustGoLineNoDistance;

  /// No description provided for @cardioGoalWayLine.
  ///
  /// In en, this message translates to:
  /// **'Shows what is left. No pace or zone to keep.'**
  String get cardioGoalWayLine;

  /// No description provided for @cardioGuidedShorter.
  ///
  /// In en, this message translates to:
  /// **'Shorter'**
  String get cardioGuidedShorter;

  /// No description provided for @cardioGuidedLonger.
  ///
  /// In en, this message translates to:
  /// **'Longer'**
  String get cardioGuidedLonger;

  /// No description provided for @cardioIntentFatBurn.
  ///
  /// In en, this message translates to:
  /// **'Fat burn'**
  String get cardioIntentFatBurn;

  /// No description provided for @cardioIntentEndurance.
  ///
  /// In en, this message translates to:
  /// **'Endurance'**
  String get cardioIntentEndurance;

  /// No description provided for @cardioIntentTempo.
  ///
  /// In en, this message translates to:
  /// **'Tempo'**
  String get cardioIntentTempo;

  /// No description provided for @cardioIntentIntervals.
  ///
  /// In en, this message translates to:
  /// **'Intervals'**
  String get cardioIntentIntervals;

  /// No description provided for @cardioRangeBpm.
  ///
  /// In en, this message translates to:
  /// **'{low}–{high} bpm'**
  String cardioRangeBpm(int low, int high);

  /// No description provided for @cardioRangeUpTo.
  ///
  /// In en, this message translates to:
  /// **'Up to {high} bpm'**
  String cardioRangeUpTo(int high);

  /// No description provided for @cardioRangeFrom.
  ///
  /// In en, this message translates to:
  /// **'{low} bpm and up'**
  String cardioRangeFrom(int low);

  /// No description provided for @cardioTalkFull.
  ///
  /// In en, this message translates to:
  /// **'You can speak in full sentences'**
  String get cardioTalkFull;

  /// No description provided for @cardioTalkShort.
  ///
  /// In en, this message translates to:
  /// **'You can speak in short sentences'**
  String get cardioTalkShort;

  /// No description provided for @cardioTalkFew.
  ///
  /// In en, this message translates to:
  /// **'Only a few words at a time'**
  String get cardioTalkFew;

  /// No description provided for @cardioTalkNone.
  ///
  /// In en, this message translates to:
  /// **'Too hard to talk'**
  String get cardioTalkNone;

  /// No description provided for @cardioRangeWordsNote.
  ///
  /// In en, this message translates to:
  /// **'Without a heart-rate source or your zones, each range is said by how it feels.'**
  String get cardioRangeWordsNote;

  /// No description provided for @cardioGuidedName.
  ///
  /// In en, this message translates to:
  /// **'{intent} · {minutes} min'**
  String cardioGuidedName(String intent, int minutes);

  /// No description provided for @builderStartFrom.
  ///
  /// In en, this message translates to:
  /// **'Start from'**
  String get builderStartFrom;

  /// No description provided for @builderTemplateCustom.
  ///
  /// In en, this message translates to:
  /// **'Custom'**
  String get builderTemplateCustom;

  /// No description provided for @builderBlocks.
  ///
  /// In en, this message translates to:
  /// **'Blocks'**
  String get builderBlocks;

  /// No description provided for @builderTotal.
  ///
  /// In en, this message translates to:
  /// **'Total {time}'**
  String builderTotal(String time);

  /// No description provided for @builderAddBlock.
  ///
  /// In en, this message translates to:
  /// **'Add block'**
  String get builderAddBlock;

  /// No description provided for @builderIntervalSet.
  ///
  /// In en, this message translates to:
  /// **'Interval set'**
  String get builderIntervalSet;

  /// No description provided for @builderIntervalTitle.
  ///
  /// In en, this message translates to:
  /// **'{rounds} × {work} / {rest}'**
  String builderIntervalTitle(int rounds, String work, String rest);

  /// No description provided for @builderWork.
  ///
  /// In en, this message translates to:
  /// **'Work'**
  String get builderWork;

  /// No description provided for @builderRest.
  ///
  /// In en, this message translates to:
  /// **'Rest'**
  String get builderRest;

  /// No description provided for @builderRounds.
  ///
  /// In en, this message translates to:
  /// **'Rounds'**
  String get builderRounds;

  /// No description provided for @builderFewerRounds.
  ///
  /// In en, this message translates to:
  /// **'Fewer rounds'**
  String get builderFewerRounds;

  /// No description provided for @builderMoreRounds.
  ///
  /// In en, this message translates to:
  /// **'More rounds'**
  String get builderMoreRounds;

  /// No description provided for @builderRestAfterLast.
  ///
  /// In en, this message translates to:
  /// **'Rest after last round'**
  String get builderRestAfterLast;

  /// No description provided for @builderByTime.
  ///
  /// In en, this message translates to:
  /// **'Time'**
  String get builderByTime;

  /// No description provided for @builderByDistance.
  ///
  /// In en, this message translates to:
  /// **'Distance'**
  String get builderByDistance;

  /// No description provided for @builderTarget.
  ///
  /// In en, this message translates to:
  /// **'Target'**
  String get builderTarget;

  /// No description provided for @builderZone.
  ///
  /// In en, this message translates to:
  /// **'Zone {zone}'**
  String builderZone(int zone);

  /// No description provided for @builderZones.
  ///
  /// In en, this message translates to:
  /// **'Zones {from}–{to}'**
  String builderZones(int from, int to);

  /// No description provided for @builderZoneChip.
  ///
  /// In en, this message translates to:
  /// **'Z{zone}'**
  String builderZoneChip(int zone);

  /// No description provided for @builderZonesChip.
  ///
  /// In en, this message translates to:
  /// **'Z{from}–{to}'**
  String builderZonesChip(int from, int to);

  /// No description provided for @builderDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get builderDone;

  /// No description provided for @builderRemoveBlock.
  ///
  /// In en, this message translates to:
  /// **'Remove block'**
  String get builderRemoveBlock;

  /// No description provided for @builderBlockRemoved.
  ///
  /// In en, this message translates to:
  /// **'{block} removed'**
  String builderBlockRemoved(String block);

  /// No description provided for @builderReorder.
  ///
  /// In en, this message translates to:
  /// **'Drag to reorder'**
  String get builderReorder;

  /// No description provided for @builderEmpty.
  ///
  /// In en, this message translates to:
  /// **'Add a block to build the session.'**
  String get builderEmpty;

  /// No description provided for @builderSaveRoutine.
  ///
  /// In en, this message translates to:
  /// **'Save as routine'**
  String get builderSaveRoutine;

  /// No description provided for @builderRoutineSaved.
  ///
  /// In en, this message translates to:
  /// **'{name} saved to routines'**
  String builderRoutineSaved(String name);

  /// No description provided for @builderEditSession.
  ///
  /// In en, this message translates to:
  /// **'Edit session'**
  String get builderEditSession;

  /// No description provided for @builderEditTitle.
  ///
  /// In en, this message translates to:
  /// **'Cardio session'**
  String get builderEditTitle;

  /// No description provided for @builderReadinessLow.
  ///
  /// In en, this message translates to:
  /// **'Readiness is low today: Fat burn and a shorter session are picked. Any template still works.'**
  String get builderReadinessLow;

  /// No description provided for @cardioTargetLabel.
  ///
  /// In en, this message translates to:
  /// **'Stay in'**
  String get cardioTargetLabel;

  /// No description provided for @cardioTargetIn.
  ///
  /// In en, this message translates to:
  /// **'In range'**
  String get cardioTargetIn;

  /// No description provided for @cardioTargetBelow.
  ///
  /// In en, this message translates to:
  /// **'Below range: pick it up'**
  String get cardioTargetBelow;

  /// No description provided for @cardioTargetAbove.
  ///
  /// In en, this message translates to:
  /// **'Above range: ease off'**
  String get cardioTargetAbove;

  /// No description provided for @cardioTargetNoHeart.
  ///
  /// In en, this message translates to:
  /// **'No heart rate yet'**
  String get cardioTargetNoHeart;

  /// No description provided for @cardioSegmentLeft.
  ///
  /// In en, this message translates to:
  /// **'{time} left'**
  String cardioSegmentLeft(String time);

  /// No description provided for @cardioStrokeNotSet.
  ///
  /// In en, this message translates to:
  /// **'Not set'**
  String get cardioStrokeNotSet;

  /// No description provided for @cardioStrokeTitle.
  ///
  /// In en, this message translates to:
  /// **'Stroke'**
  String get cardioStrokeTitle;

  /// No description provided for @cardioStatsActivity.
  ///
  /// In en, this message translates to:
  /// **'Activity'**
  String get cardioStatsActivity;

  /// No description provided for @summaryInRange.
  ///
  /// In en, this message translates to:
  /// **'{intent}: {inRange} of {total} min in range'**
  String summaryInRange(String intent, int inRange, int total);

  /// No description provided for @pgGoalEyebrow.
  ///
  /// In en, this message translates to:
  /// **'Your goal'**
  String get pgGoalEyebrow;

  /// No description provided for @pgGoalNone.
  ///
  /// In en, this message translates to:
  /// **'Pick a goal'**
  String get pgGoalNone;

  /// No description provided for @pgGoalNoneHint.
  ///
  /// In en, this message translates to:
  /// **'Progress puts first what matters for it.'**
  String get pgGoalNoneHint;

  /// No description provided for @pgGoalHintBuildMuscle.
  ///
  /// In en, this message translates to:
  /// **'Muscles that grow and those that stall come first.'**
  String get pgGoalHintBuildMuscle;

  /// No description provided for @pgGoalHintGetStronger.
  ///
  /// In en, this message translates to:
  /// **'Your main lifts and how they move come first.'**
  String get pgGoalHintGetStronger;

  /// No description provided for @pgGoalHintLoseFat.
  ///
  /// In en, this message translates to:
  /// **'Body weight and kept strength come first.'**
  String get pgGoalHintLoseFat;

  /// No description provided for @pgGoalHintGeneralFitness.
  ///
  /// In en, this message translates to:
  /// **'Consistency and cardio come first.'**
  String get pgGoalHintGeneralFitness;

  /// No description provided for @pgGoalChange.
  ///
  /// In en, this message translates to:
  /// **'Change'**
  String get pgGoalChange;

  /// No description provided for @pgGoalPick.
  ///
  /// In en, this message translates to:
  /// **'Pick'**
  String get pgGoalPick;

  /// No description provided for @pvOverview.
  ///
  /// In en, this message translates to:
  /// **'Overview'**
  String get pvOverview;

  /// No description provided for @pvHistory.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get pvHistory;

  /// No description provided for @pvFirstTitle.
  ///
  /// In en, this message translates to:
  /// **'Your progress shows here'**
  String get pvFirstTitle;

  /// No description provided for @pvFirstBody.
  ///
  /// In en, this message translates to:
  /// **'After a few workouts you see which muscles grow, how your key lifts move and your weekly sets.'**
  String get pvFirstBody;

  /// No description provided for @pvFirstAction.
  ///
  /// In en, this message translates to:
  /// **'Start your first workout'**
  String get pvFirstAction;

  /// No description provided for @pvNotEnough.
  ///
  /// In en, this message translates to:
  /// **'Not enough data yet'**
  String get pvNotEnough;

  /// No description provided for @pvNotEnoughMuscle.
  ///
  /// In en, this message translates to:
  /// **'A muscle shows once its lifts were done in both of the last two 4-week stretches.'**
  String get pvNotEnoughMuscle;

  /// No description provided for @pvNotEnoughStrength.
  ///
  /// In en, this message translates to:
  /// **'Your key lifts show once each was done a few times in both of the last two 4-week stretches.'**
  String get pvNotEnoughStrength;

  /// No description provided for @pvNotEnoughWeight.
  ///
  /// In en, this message translates to:
  /// **'Weigh in a few times over two weeks to see where your weight goes.'**
  String get pvNotEnoughWeight;

  /// No description provided for @pvNotEnoughTraining.
  ///
  /// In en, this message translates to:
  /// **'Train a few more weeks to compare with the weeks before.'**
  String get pvNotEnoughTraining;

  /// No description provided for @pvNothingRecent.
  ///
  /// In en, this message translates to:
  /// **'No workouts in 4 weeks'**
  String get pvNothingRecent;

  /// No description provided for @pvNothingRecentBody.
  ///
  /// In en, this message translates to:
  /// **'Start one and your numbers pick up from here.'**
  String get pvNothingRecentBody;

  /// No description provided for @pvMuscleGrowing.
  ///
  /// In en, this message translates to:
  /// **'You\'re growing'**
  String get pvMuscleGrowing;

  /// No description provided for @pvMuscleGrowingBody.
  ///
  /// In en, this message translates to:
  /// **'More weight or reps on {up} of {assessed} muscles.'**
  String pvMuscleGrowingBody(int up, int assessed);

  /// No description provided for @pvMuscleHolding.
  ///
  /// In en, this message translates to:
  /// **'Holding steady'**
  String get pvMuscleHolding;

  /// No description provided for @pvMuscleHoldingBody.
  ///
  /// In en, this message translates to:
  /// **'{up} of {assessed} muscles went up; most held their numbers.'**
  String pvMuscleHoldingBody(int up, int assessed);

  /// No description provided for @pvMuscleSlipping.
  ///
  /// In en, this message translates to:
  /// **'Some muscles slipped'**
  String get pvMuscleSlipping;

  /// No description provided for @pvMuscleSlippingBody.
  ///
  /// In en, this message translates to:
  /// **'{down} of {assessed} muscles went down. Strength shows which and why.'**
  String pvMuscleSlippingBody(int down, int assessed);

  /// No description provided for @pvStrengthUp.
  ///
  /// In en, this message translates to:
  /// **'You\'re getting stronger'**
  String get pvStrengthUp;

  /// No description provided for @pvStrengthUpBody.
  ///
  /// In en, this message translates to:
  /// **'Your key lifts went up {change} against the 4 weeks before.'**
  String pvStrengthUpBody(String change);

  /// No description provided for @pvStrengthHolding.
  ///
  /// In en, this message translates to:
  /// **'Strength is holding'**
  String get pvStrengthHolding;

  /// No description provided for @pvStrengthHoldingBody.
  ///
  /// In en, this message translates to:
  /// **'Your key lifts moved {change}, within a normal day\'s swing.'**
  String pvStrengthHoldingBody(String change);

  /// No description provided for @pvStrengthDown.
  ///
  /// In en, this message translates to:
  /// **'Your lifts went down'**
  String get pvStrengthDown;

  /// No description provided for @pvStrengthDownBody.
  ///
  /// In en, this message translates to:
  /// **'Your key lifts changed {change} against the 4 weeks before.'**
  String pvStrengthDownBody(String change);

  /// No description provided for @pvLosingKept.
  ///
  /// In en, this message translates to:
  /// **'Losing weight, strength kept'**
  String get pvLosingKept;

  /// No description provided for @pvLosingKeptBody.
  ///
  /// In en, this message translates to:
  /// **'{rate} a week, and your key lifts held.'**
  String pvLosingKeptBody(String rate);

  /// No description provided for @pvLosingSlipping.
  ///
  /// In en, this message translates to:
  /// **'Losing weight, lifts slipping'**
  String get pvLosingSlipping;

  /// No description provided for @pvLosingSlippingBody.
  ///
  /// In en, this message translates to:
  /// **'{rate} a week, but your key lifts went down.'**
  String pvLosingSlippingBody(String rate);

  /// No description provided for @pvLosing.
  ///
  /// In en, this message translates to:
  /// **'Losing weight'**
  String get pvLosing;

  /// No description provided for @pvLosingBody.
  ///
  /// In en, this message translates to:
  /// **'{rate} a week. Your key lifts show here once there are a few.'**
  String pvLosingBody(String rate);

  /// No description provided for @pvWeightHolding.
  ///
  /// In en, this message translates to:
  /// **'Weight is holding'**
  String get pvWeightHolding;

  /// No description provided for @pvWeightGoingUp.
  ///
  /// In en, this message translates to:
  /// **'Weight is going up'**
  String get pvWeightGoingUp;

  /// No description provided for @pvWeightRateBody.
  ///
  /// In en, this message translates to:
  /// **'{rate} a week over the last 4 weeks.'**
  String pvWeightRateBody(String rate);

  /// No description provided for @pvTrainingMore.
  ///
  /// In en, this message translates to:
  /// **'Training more often'**
  String get pvTrainingMore;

  /// No description provided for @pvTrainingSteady.
  ///
  /// In en, this message translates to:
  /// **'Training steadily'**
  String get pvTrainingSteady;

  /// No description provided for @pvTrainingLess.
  ///
  /// In en, this message translates to:
  /// **'Training less often'**
  String get pvTrainingLess;

  /// No description provided for @pvTrainingBody.
  ///
  /// In en, this message translates to:
  /// **'Training days of the last 4 weeks against the 4 before.'**
  String get pvTrainingBody;

  /// No description provided for @pvFigWorkouts.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{workout} other{workouts}}'**
  String pvFigWorkouts(int count);

  /// No description provided for @pvFigHardSets.
  ///
  /// In en, this message translates to:
  /// **'hard sets'**
  String get pvFigHardSets;

  /// No description provided for @pvFigRecords.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{record} other{records}}'**
  String pvFigRecords(int count);

  /// No description provided for @pvFigBodyWeight.
  ///
  /// In en, this message translates to:
  /// **'body weight'**
  String get pvFigBodyWeight;

  /// No description provided for @pvFigPerWeek.
  ///
  /// In en, this message translates to:
  /// **'a week'**
  String get pvFigPerWeek;

  /// No description provided for @pvWeeklyTitle.
  ///
  /// In en, this message translates to:
  /// **'Training days a week'**
  String get pvWeeklyTitle;

  /// No description provided for @pvWeeklySub.
  ///
  /// In en, this message translates to:
  /// **'Last 8 weeks'**
  String get pvWeeklySub;

  /// No description provided for @pvWeeklyStreak.
  ///
  /// In en, this message translates to:
  /// **'Last 8 weeks · {count}-week streak'**
  String pvWeeklyStreak(int count);

  /// No description provided for @pvStrength.
  ///
  /// In en, this message translates to:
  /// **'Strength'**
  String get pvStrength;

  /// No description provided for @pvMusclesUp.
  ///
  /// In en, this message translates to:
  /// **'{up} of {assessed} muscles up'**
  String pvMusclesUp(int up, int assessed);

  /// No description provided for @pvBestGain.
  ///
  /// In en, this message translates to:
  /// **'Best gain: {muscle} {change}'**
  String pvBestGain(String muscle, String change);

  /// No description provided for @pvMuscleWentDown.
  ///
  /// In en, this message translates to:
  /// **'{muscle} went down: {change}.'**
  String pvMuscleWentDown(String muscle, String change);

  /// No description provided for @pvStrengthWindow.
  ///
  /// In en, this message translates to:
  /// **'Last 4 weeks against the 4 before'**
  String get pvStrengthWindow;

  /// No description provided for @pvBody.
  ///
  /// In en, this message translates to:
  /// **'Body'**
  String get pvBody;

  /// No description provided for @pvNoWeighIns.
  ///
  /// In en, this message translates to:
  /// **'No weigh-ins yet'**
  String get pvNoWeighIns;

  /// No description provided for @pvNoWeighInsSub.
  ///
  /// In en, this message translates to:
  /// **'Log your weight to see its trend'**
  String get pvNoWeighInsSub;

  /// No description provided for @pvLogWeight.
  ///
  /// In en, this message translates to:
  /// **'Log weight'**
  String get pvLogWeight;

  /// No description provided for @pvRateAWeek.
  ///
  /// In en, this message translates to:
  /// **'{rate} a week'**
  String pvRateAWeek(String rate);

  /// No description provided for @pvRateUnknown.
  ///
  /// In en, this message translates to:
  /// **'A few more weigh-ins show the trend'**
  String get pvRateUnknown;

  /// No description provided for @pvCardio.
  ///
  /// In en, this message translates to:
  /// **'Cardio'**
  String get pvCardio;

  /// No description provided for @pvCardioMinutes.
  ///
  /// In en, this message translates to:
  /// **'{minutes} min this week'**
  String pvCardioMinutes(int minutes);

  /// No description provided for @pvCardioNone.
  ///
  /// In en, this message translates to:
  /// **'No cardio this week'**
  String get pvCardioNone;

  /// No description provided for @pvCardioSub.
  ///
  /// In en, this message translates to:
  /// **'Minutes a week, last 8 weeks'**
  String get pvCardioSub;

  /// No description provided for @pvMore.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get pvMore;

  /// No description provided for @pvRecovery.
  ///
  /// In en, this message translates to:
  /// **'Recovery'**
  String get pvRecovery;

  /// No description provided for @pvRecoverySub.
  ///
  /// In en, this message translates to:
  /// **'How rested each muscle is'**
  String get pvRecoverySub;

  /// No description provided for @pvRecords.
  ///
  /// In en, this message translates to:
  /// **'Records'**
  String get pvRecords;

  /// No description provided for @pvRecordsSub.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{None in the last 4 weeks} =1{1 in the last 4 weeks} other{{count} in the last 4 weeks}}'**
  String pvRecordsSub(int count);

  /// No description provided for @pvRecordsEmpty.
  ///
  /// In en, this message translates to:
  /// **'No records yet. They show here when a set beats your best.'**
  String get pvRecordsEmpty;

  /// No description provided for @recSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search exercises'**
  String get recSearchHint;

  /// No description provided for @recLifts.
  ///
  /// In en, this message translates to:
  /// **'Lifts'**
  String get recLifts;

  /// No description provided for @recCardio.
  ///
  /// In en, this message translates to:
  /// **'Cardio'**
  String get recCardio;

  /// No description provided for @recNoMatch.
  ///
  /// In en, this message translates to:
  /// **'No records match “{query}”.'**
  String recNoMatch(String query);

  /// No description provided for @pvExercises.
  ///
  /// In en, this message translates to:
  /// **'Exercises'**
  String get pvExercises;

  /// No description provided for @pvExercisesSub.
  ///
  /// In en, this message translates to:
  /// **'Every lift and its history'**
  String get pvExercisesSub;

  /// No description provided for @pvRange4w.
  ///
  /// In en, this message translates to:
  /// **'4 weeks'**
  String get pvRange4w;

  /// No description provided for @pvRange3m.
  ///
  /// In en, this message translates to:
  /// **'3 months'**
  String get pvRange3m;

  /// No description provided for @pvRange1y.
  ///
  /// In en, this message translates to:
  /// **'1 year'**
  String get pvRange1y;

  /// No description provided for @pvRangeWindow.
  ///
  /// In en, this message translates to:
  /// **'{range} against the {range} before'**
  String pvRangeWindow(String range);

  /// No description provided for @pvLiftsSubRange.
  ///
  /// In en, this message translates to:
  /// **'Estimated one-rep max, best of {window}'**
  String pvLiftsSubRange(String window);

  /// No description provided for @pgWindow.
  ///
  /// In en, this message translates to:
  /// **'Last 4 weeks against the 4 before'**
  String get pgWindow;

  /// No description provided for @pgLastFourWeeks.
  ///
  /// In en, this message translates to:
  /// **'Last 4 weeks'**
  String get pgLastFourWeeks;

  /// No description provided for @pgMuscleTitle.
  ///
  /// In en, this message translates to:
  /// **'Muscle progress'**
  String get pgMuscleTitle;

  /// No description provided for @pgMuscleEmpty.
  ///
  /// In en, this message translates to:
  /// **'Train the same exercises for a few weeks to see which muscles progress and which stall.'**
  String get pgMuscleEmpty;

  /// No description provided for @pgMuscleGroupAttention.
  ///
  /// In en, this message translates to:
  /// **'Needs attention'**
  String get pgMuscleGroupAttention;

  /// No description provided for @pgMuscleGroupProgressing.
  ///
  /// In en, this message translates to:
  /// **'Progressing'**
  String get pgMuscleGroupProgressing;

  /// No description provided for @pgMuscleGroupHolding.
  ///
  /// In en, this message translates to:
  /// **'Holding'**
  String get pgMuscleGroupHolding;

  /// No description provided for @pgMuscleGroupNoData.
  ///
  /// In en, this message translates to:
  /// **'Not enough data yet'**
  String get pgMuscleGroupNoData;

  /// No description provided for @pgStatusProgressing.
  ///
  /// In en, this message translates to:
  /// **'Progressing'**
  String get pgStatusProgressing;

  /// No description provided for @pgStatusHolding.
  ///
  /// In en, this message translates to:
  /// **'Holding'**
  String get pgStatusHolding;

  /// No description provided for @pgStatusStagnating.
  ///
  /// In en, this message translates to:
  /// **'Stagnating'**
  String get pgStatusStagnating;

  /// No description provided for @pgStatusDeclining.
  ///
  /// In en, this message translates to:
  /// **'Declining'**
  String get pgStatusDeclining;

  /// No description provided for @pgStatusNoData.
  ///
  /// In en, this message translates to:
  /// **'Not enough data'**
  String get pgStatusNoData;

  /// No description provided for @pgReasonLift.
  ///
  /// In en, this message translates to:
  /// **'{exercise}: {before} → {after}'**
  String pgReasonLift(String exercise, String before, String after);

  /// No description provided for @pgReasonStagnating.
  ///
  /// In en, this message translates to:
  /// **'Same numbers on {sets} sets a week'**
  String pgReasonStagnating(String sets);

  /// No description provided for @pgReasonLessWork.
  ///
  /// In en, this message translates to:
  /// **'Strength held on fewer sets ({before} → {after} a week)'**
  String pgReasonLessWork(String before, String after);

  /// No description provided for @pgReasonMixed.
  ///
  /// In en, this message translates to:
  /// **'{up} up, {down} down'**
  String pgReasonMixed(String up, String down);

  /// No description provided for @pgReasonNotRecently.
  ///
  /// In en, this message translates to:
  /// **'Not trained in the last 4 weeks'**
  String get pgReasonNotRecently;

  /// No description provided for @pgReasonTooFew.
  ///
  /// In en, this message translates to:
  /// **'Too few sessions of the same exercise to compare'**
  String get pgReasonTooFew;

  /// No description provided for @pgReasonNoLoads.
  ///
  /// In en, this message translates to:
  /// **'No weights logged to compare'**
  String get pgReasonNoLoads;

  /// No description provided for @pgSetRir.
  ///
  /// In en, this message translates to:
  /// **'{set} @ {rir} RIR'**
  String pgSetRir(String set, String rir);

  /// No description provided for @pgChange.
  ///
  /// In en, this message translates to:
  /// **'{sign}{percent}%'**
  String pgChange(String sign, String percent);

  /// No description provided for @pgMuscleSheetLifts.
  ///
  /// In en, this message translates to:
  /// **'Best set of each exercise, earlier → recent'**
  String get pgMuscleSheetLifts;

  /// No description provided for @pgMuscleSheetSets.
  ///
  /// In en, this message translates to:
  /// **'Sets a week: {before} → {after}'**
  String pgMuscleSheetSets(String before, String after);

  /// No description provided for @pgMuscleSheetNote.
  ///
  /// In en, this message translates to:
  /// **'Compared by estimated one-rep max, reps in reserve counted where logged on every set. Warm-ups, deload and intro weeks, and exercises done in only one of the two periods are left out.'**
  String get pgMuscleSheetNote;

  /// No description provided for @pgVolumeTitle.
  ///
  /// In en, this message translates to:
  /// **'Weekly sets per muscle'**
  String get pgVolumeTitle;

  /// No description provided for @pgVolumeSub.
  ///
  /// In en, this message translates to:
  /// **'Last 4 weeks · shaded: the 10–20 sets many lifters aim for'**
  String get pgVolumeSub;

  /// No description provided for @pgVolumeEmpty.
  ///
  /// In en, this message translates to:
  /// **'No sets in the last 4 weeks yet.'**
  String get pgVolumeEmpty;

  /// No description provided for @pgLiftsTitle.
  ///
  /// In en, this message translates to:
  /// **'Key lifts'**
  String get pgLiftsTitle;

  /// No description provided for @pgLiftsSub.
  ///
  /// In en, this message translates to:
  /// **'Estimated one-rep max, best of the last 4 weeks against the 4 before'**
  String get pgLiftsSub;

  /// No description provided for @pgLiftsEmpty.
  ///
  /// In en, this message translates to:
  /// **'Do the same lifts for a few weeks to see how they move.'**
  String get pgLiftsEmpty;

  /// No description provided for @pgKeptTitle.
  ///
  /// In en, this message translates to:
  /// **'Strength'**
  String get pgKeptTitle;

  /// No description provided for @pgKeptYes.
  ///
  /// In en, this message translates to:
  /// **'Your key lifts held ({change})'**
  String pgKeptYes(String change);

  /// No description provided for @pgKeptNo.
  ///
  /// In en, this message translates to:
  /// **'Your key lifts dropped ({change})'**
  String pgKeptNo(String change);

  /// No description provided for @pgKeptEmpty.
  ///
  /// In en, this message translates to:
  /// **'Log the same lifts for a few weeks to see whether your strength holds.'**
  String get pgKeptEmpty;

  /// No description provided for @pgWeightTitle.
  ///
  /// In en, this message translates to:
  /// **'Body weight trend'**
  String get pgWeightTitle;

  /// No description provided for @pgWeightRate.
  ///
  /// In en, this message translates to:
  /// **'{amount} a week'**
  String pgWeightRate(String amount);

  /// No description provided for @pgWeightBasis.
  ///
  /// In en, this message translates to:
  /// **'{count} weigh-ins over {days} days'**
  String pgWeightBasis(int count, int days);

  /// No description provided for @pgWeightGoalWeeks.
  ///
  /// In en, this message translates to:
  /// **'Goal {goal} · {left} to go · about {weeks} weeks at this pace'**
  String pgWeightGoalWeeks(String goal, String left, int weeks);

  /// No description provided for @pgWeightGoalAway.
  ///
  /// In en, this message translates to:
  /// **'Goal {goal} · {left} to go · moving away from it'**
  String pgWeightGoalAway(String goal, String left);

  /// No description provided for @pgWeightGoalNone.
  ///
  /// In en, this message translates to:
  /// **'Set a goal weight to see how far you are.'**
  String get pgWeightGoalNone;

  /// No description provided for @pgWeightEmpty.
  ///
  /// In en, this message translates to:
  /// **'Weigh in at least 3 times over 10 days to see your rate.'**
  String get pgWeightEmpty;

  /// No description provided for @pgFatTitle.
  ///
  /// In en, this message translates to:
  /// **'Body fat'**
  String get pgFatTitle;

  /// No description provided for @pgFatValue.
  ///
  /// In en, this message translates to:
  /// **'{percent}%'**
  String pgFatValue(String percent);

  /// No description provided for @pgFatChange.
  ///
  /// In en, this message translates to:
  /// **'{change} points since {day}'**
  String pgFatChange(String change, String day);

  /// No description provided for @pgFatOne.
  ///
  /// In en, this message translates to:
  /// **'One measurement so far'**
  String get pgFatOne;

  /// No description provided for @pgLastThreeMonths.
  ///
  /// In en, this message translates to:
  /// **'Last 3 months'**
  String get pgLastThreeMonths;

  /// No description provided for @pgWeightNoneRecent.
  ///
  /// In en, this message translates to:
  /// **'No weigh-in in the last 4 weeks. Latest: {weight}, {day}.'**
  String pgWeightNoneRecent(String weight, String day);

  /// No description provided for @pgFatOneRecent.
  ///
  /// In en, this message translates to:
  /// **'One reading in the last 3 months'**
  String get pgFatOneRecent;

  /// No description provided for @pgFatNoneRecent.
  ///
  /// In en, this message translates to:
  /// **'Latest {day}; none in the last 3 months'**
  String pgFatNoneRecent(String day);

  /// No description provided for @pgFatEmpty.
  ///
  /// In en, this message translates to:
  /// **'Add a body fat measurement, or let Apple Health bring it, to follow it here.'**
  String get pgFatEmpty;

  /// No description provided for @cardioLiveHeartRate.
  ///
  /// In en, this message translates to:
  /// **'Heart Rate'**
  String get cardioLiveHeartRate;

  /// No description provided for @cardioLiveBpm.
  ///
  /// In en, this message translates to:
  /// **'BPM'**
  String get cardioLiveBpm;

  /// No description provided for @cardioLiveTimeInZone.
  ///
  /// In en, this message translates to:
  /// **'Time In Zone'**
  String get cardioLiveTimeInZone;

  /// No description provided for @cardioLiveAverage.
  ///
  /// In en, this message translates to:
  /// **'Average Heart Rate'**
  String get cardioLiveAverage;

  /// No description provided for @cardioLiveElapsed.
  ///
  /// In en, this message translates to:
  /// **'Elapsed'**
  String get cardioLiveElapsed;

  /// No description provided for @cardioLiveFinish.
  ///
  /// In en, this message translates to:
  /// **'Finish'**
  String get cardioLiveFinish;

  /// No description provided for @cardioLiveOpen.
  ///
  /// In en, this message translates to:
  /// **'Live view'**
  String get cardioLiveOpen;

  /// No description provided for @cardioLiveMore.
  ///
  /// In en, this message translates to:
  /// **'Distance, pace and segments'**
  String get cardioLiveMore;

  /// No description provided for @cardioLiveNoHeart.
  ///
  /// In en, this message translates to:
  /// **'Waiting for heart rate'**
  String get cardioLiveNoHeart;

  /// No description provided for @cardioLiveSource.
  ///
  /// In en, this message translates to:
  /// **'Heart rate from {source}'**
  String cardioLiveSource(String source);

  /// No description provided for @cardioLiveZonesAssumed.
  ///
  /// In en, this message translates to:
  /// **'Zones from an estimated maximum heart rate. Set your own in Settings.'**
  String get cardioLiveZonesAssumed;

  /// No description provided for @cardioLiveDistance.
  ///
  /// In en, this message translates to:
  /// **'Distance'**
  String get cardioLiveDistance;

  /// No description provided for @cardioLivePace.
  ///
  /// In en, this message translates to:
  /// **'Pace'**
  String get cardioLivePace;

  /// No description provided for @cardioLiveSegment.
  ///
  /// In en, this message translates to:
  /// **'Segment'**
  String get cardioLiveSegment;

  /// No description provided for @cardioLiveTarget.
  ///
  /// In en, this message translates to:
  /// **'Target'**
  String get cardioLiveTarget;

  /// No description provided for @cardioLiveNotStarted.
  ///
  /// In en, this message translates to:
  /// **'Start the session to see it live.'**
  String get cardioLiveNotStarted;

  /// No description provided for @cardioLiveZoneRange.
  ///
  /// In en, this message translates to:
  /// **'{low}–{high} bpm'**
  String cardioLiveZoneRange(int low, int high);

  /// No description provided for @wpTitle.
  ///
  /// In en, this message translates to:
  /// **'Your week'**
  String get wpTitle;

  /// No description provided for @wpOpen.
  ///
  /// In en, this message translates to:
  /// **'See your week'**
  String get wpOpen;

  /// No description provided for @wpWelcomeTitle.
  ///
  /// In en, this message translates to:
  /// **'One plan for your whole week'**
  String get wpWelcomeTitle;

  /// No description provided for @wpWelcomeBody.
  ///
  /// In en, this message translates to:
  /// **'Lifting, cardio and rest days placed so hard sessions don\'t collide and every muscle gets time to recover.'**
  String get wpWelcomeBody;

  /// No description provided for @wpWelcomeStrength.
  ///
  /// In en, this message translates to:
  /// **'Lifting from your program, your routines or Smart workouts'**
  String get wpWelcomeStrength;

  /// No description provided for @wpWelcomeCardio.
  ///
  /// In en, this message translates to:
  /// **'Cardio that fits your goal, mostly easy zone 2'**
  String get wpWelcomeCardio;

  /// No description provided for @wpWelcomeRest.
  ///
  /// In en, this message translates to:
  /// **'Rest days where your body needs them'**
  String get wpWelcomeRest;

  /// No description provided for @wpWelcomeStart.
  ///
  /// In en, this message translates to:
  /// **'Plan my week'**
  String get wpWelcomeStart;

  /// No description provided for @wpSetupTitle.
  ///
  /// In en, this message translates to:
  /// **'Set up your week'**
  String get wpSetupTitle;

  /// No description provided for @wpSetupGoal.
  ///
  /// In en, this message translates to:
  /// **'What do you train for?'**
  String get wpSetupGoal;

  /// No description provided for @wpSetupDays.
  ///
  /// In en, this message translates to:
  /// **'Lifting days a week'**
  String get wpSetupDays;

  /// No description provided for @wpSetupRest.
  ///
  /// In en, this message translates to:
  /// **'Keep at least one rest day'**
  String get wpSetupRest;

  /// No description provided for @wpSetupRestHint.
  ///
  /// In en, this message translates to:
  /// **'Turn it off only if you want to train every day.'**
  String get wpSetupRestHint;

  /// No description provided for @wpSetupDone.
  ///
  /// In en, this message translates to:
  /// **'Show my week'**
  String get wpSetupDone;

  /// No description provided for @wpProposalNote.
  ///
  /// In en, this message translates to:
  /// **'Here is a plan for the rest of this week. Look it over, then use it. You can change any day later.'**
  String get wpProposalNote;

  /// No description provided for @wpAccept.
  ///
  /// In en, this message translates to:
  /// **'Use this plan'**
  String get wpAccept;

  /// No description provided for @wpRegenerate.
  ///
  /// In en, this message translates to:
  /// **'Plan the rest again'**
  String get wpRegenerate;

  /// No description provided for @wpRegenerated.
  ///
  /// In en, this message translates to:
  /// **'Rest of the week planned again'**
  String get wpRegenerated;

  /// No description provided for @wpSettings.
  ///
  /// In en, this message translates to:
  /// **'Planner settings'**
  String get wpSettings;

  /// No description provided for @wpRestDay.
  ///
  /// In en, this message translates to:
  /// **'Rest day'**
  String get wpRestDay;

  /// No description provided for @wpSmartTitle.
  ///
  /// In en, this message translates to:
  /// **'Smart workout · {focus}'**
  String wpSmartTitle(String focus);

  /// No description provided for @wpSmartAny.
  ///
  /// In en, this message translates to:
  /// **'Smart workout'**
  String get wpSmartAny;

  /// No description provided for @wpCardioTitle.
  ///
  /// In en, this message translates to:
  /// **'{type} · {modality}'**
  String wpCardioTitle(String type, String modality);

  /// No description provided for @wpMinutes.
  ///
  /// In en, this message translates to:
  /// **'{minutes} min'**
  String wpMinutes(int minutes);

  /// No description provided for @wpZone.
  ///
  /// In en, this message translates to:
  /// **'zone {zone}'**
  String wpZone(int zone);

  /// No description provided for @wpStatusDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get wpStatusDone;

  /// No description provided for @wpStatusMissed.
  ///
  /// In en, this message translates to:
  /// **'Missed'**
  String get wpStatusMissed;

  /// No description provided for @wpTotalsTitle.
  ///
  /// In en, this message translates to:
  /// **'This week'**
  String get wpTotalsTitle;

  /// No description provided for @wpTotalsSessions.
  ///
  /// In en, this message translates to:
  /// **'Sessions'**
  String get wpTotalsSessions;

  /// No description provided for @wpTotalsSets.
  ///
  /// In en, this message translates to:
  /// **'Strength sets'**
  String get wpTotalsSets;

  /// No description provided for @wpTotalsCardio.
  ///
  /// In en, this message translates to:
  /// **'Cardio'**
  String get wpTotalsCardio;

  /// No description provided for @wpTotalsZones.
  ///
  /// In en, this message translates to:
  /// **'Time in zones'**
  String get wpTotalsZones;

  /// No description provided for @wpSetsDone.
  ///
  /// In en, this message translates to:
  /// **'{sets} done'**
  String wpSetsDone(int sets);

  /// No description provided for @wpMinutesOf.
  ///
  /// In en, this message translates to:
  /// **'{done} of {planned} min'**
  String wpMinutesOf(int done, int planned);

  /// No description provided for @wpZone2Planned.
  ///
  /// In en, this message translates to:
  /// **'{minutes} min of zone 2 planned'**
  String wpZone2Planned(int minutes);

  /// No description provided for @wpZonesDone.
  ///
  /// In en, this message translates to:
  /// **'Z1 {z1} · Z2 {z2} · Z3 {z3} · Z4 {z4} · Z5 {z5} min'**
  String wpZonesDone(int z1, int z2, int z3, int z4, int z5);

  /// No description provided for @wpStart.
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get wpStart;

  /// No description provided for @wpMove.
  ///
  /// In en, this message translates to:
  /// **'Move to another day'**
  String get wpMove;

  /// No description provided for @wpSwap.
  ///
  /// In en, this message translates to:
  /// **'Swap with another day'**
  String get wpSwap;

  /// No description provided for @wpRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove from the plan'**
  String get wpRemove;

  /// No description provided for @wpAddStrength.
  ///
  /// In en, this message translates to:
  /// **'Add lifting'**
  String get wpAddStrength;

  /// No description provided for @wpAddCardio.
  ///
  /// In en, this message translates to:
  /// **'Add easy cardio'**
  String get wpAddCardio;

  /// No description provided for @wpMoveTitle.
  ///
  /// In en, this message translates to:
  /// **'Move to'**
  String get wpMoveTitle;

  /// No description provided for @wpSwapTitle.
  ///
  /// In en, this message translates to:
  /// **'Swap with'**
  String get wpSwapTitle;

  /// No description provided for @wpRemoved.
  ///
  /// In en, this message translates to:
  /// **'Removed from the plan'**
  String get wpRemoved;

  /// No description provided for @wpNothing.
  ///
  /// In en, this message translates to:
  /// **'Nothing planned'**
  String get wpNothing;

  /// No description provided for @wpDidThis.
  ///
  /// In en, this message translates to:
  /// **'You trained: {what}'**
  String wpDidThis(String what);

  /// No description provided for @wpDidLifting.
  ///
  /// In en, this message translates to:
  /// **'lifting'**
  String get wpDidLifting;

  /// No description provided for @wpDidCardio.
  ///
  /// In en, this message translates to:
  /// **'{minutes} min cardio'**
  String wpDidCardio(int minutes);

  /// No description provided for @wpTodayTitle.
  ///
  /// In en, this message translates to:
  /// **'Today\'s plan'**
  String get wpTodayTitle;

  /// No description provided for @wpTodayRest.
  ///
  /// In en, this message translates to:
  /// **'Rest day today. Recovery is part of training.'**
  String get wpTodayRest;

  /// No description provided for @wpInviteTitle.
  ///
  /// In en, this message translates to:
  /// **'Plan your whole week'**
  String get wpInviteTitle;

  /// No description provided for @wpInviteBody.
  ///
  /// In en, this message translates to:
  /// **'Strength, cardio and rest in one view, made for your goal.'**
  String get wpInviteBody;

  /// No description provided for @wpEasyWeek.
  ///
  /// In en, this message translates to:
  /// **'Easy week of your program'**
  String get wpEasyWeek;

  /// No description provided for @wpReasonProgramSchedule.
  ///
  /// In en, this message translates to:
  /// **'Your program trains on this day.'**
  String get wpReasonProgramSchedule;

  /// No description provided for @wpReasonProgramNext.
  ///
  /// In en, this message translates to:
  /// **'Next day of your program, spaced from the last one.'**
  String get wpReasonProgramNext;

  /// No description provided for @wpReasonRoutinePlan.
  ///
  /// In en, this message translates to:
  /// **'Your week plan has this routine on this day.'**
  String get wpReasonRoutinePlan;

  /// No description provided for @wpReasonSplitRotation.
  ///
  /// In en, this message translates to:
  /// **'Next day of your split, away from the same muscles.'**
  String get wpReasonSplitRotation;

  /// No description provided for @wpReasonEasyWeek.
  ///
  /// In en, this message translates to:
  /// **'An easy week of your program: keep it light.'**
  String get wpReasonEasyWeek;

  /// No description provided for @wpReasonZone2Base.
  ///
  /// In en, this message translates to:
  /// **'Easy zone 2 builds the base your goal needs.'**
  String get wpReasonZone2Base;

  /// No description provided for @wpReasonZone2Support.
  ///
  /// In en, this message translates to:
  /// **'Short and easy: helps recovery without taking from your lifting.'**
  String get wpReasonZone2Support;

  /// No description provided for @wpReasonHardSession.
  ///
  /// In en, this message translates to:
  /// **'Your hard session, kept away from leg days.'**
  String get wpReasonHardSession;

  /// No description provided for @wpReasonLongSession.
  ///
  /// In en, this message translates to:
  /// **'The week\'s long easy session, on a day without lifting.'**
  String get wpReasonLongSession;

  /// No description provided for @wpReasonRestAfterHard.
  ///
  /// In en, this message translates to:
  /// **'Rest after a hard day.'**
  String get wpReasonRestAfterHard;

  /// No description provided for @wpReasonRestBeforeHard.
  ///
  /// In en, this message translates to:
  /// **'Rest so you are fresh for tomorrow.'**
  String get wpReasonRestBeforeHard;

  /// No description provided for @wpReasonRestDay.
  ///
  /// In en, this message translates to:
  /// **'Rest: recovery is part of training.'**
  String get wpReasonRestDay;

  /// No description provided for @wpReasonAdded.
  ///
  /// In en, this message translates to:
  /// **'You added this.'**
  String get wpReasonAdded;

  /// No description provided for @tsTodayEyebrow.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get tsTodayEyebrow;

  /// No description provided for @tsDoneTitle.
  ///
  /// In en, this message translates to:
  /// **'Done for today'**
  String get tsDoneTitle;

  /// No description provided for @tsInProgressTitle.
  ///
  /// In en, this message translates to:
  /// **'Workout in progress'**
  String get tsInProgressTitle;

  /// No description provided for @tsPartlyTitle.
  ///
  /// In en, this message translates to:
  /// **'Part of today is done'**
  String get tsPartlyTitle;

  /// No description provided for @tsPlannedTitle.
  ///
  /// In en, this message translates to:
  /// **'Planned for today'**
  String get tsPlannedTitle;

  /// No description provided for @tsRestTitle.
  ///
  /// In en, this message translates to:
  /// **'Rest day today'**
  String get tsRestTitle;

  /// No description provided for @tsRestBody.
  ///
  /// In en, this message translates to:
  /// **'Recovery is part of training.'**
  String get tsRestBody;

  /// No description provided for @tsNothingTitle.
  ///
  /// In en, this message translates to:
  /// **'Nothing planned today'**
  String get tsNothingTitle;

  /// No description provided for @tsNothingBody.
  ///
  /// In en, this message translates to:
  /// **'Train if you feel like it, or take it easy.'**
  String get tsNothingBody;

  /// No description provided for @tsStillPlanned.
  ///
  /// In en, this message translates to:
  /// **'Still planned today'**
  String get tsStillPlanned;

  /// No description provided for @tsMinutes.
  ///
  /// In en, this message translates to:
  /// **'{title} · {minutes} min'**
  String tsMinutes(String title, int minutes);

  /// No description provided for @tsSummary.
  ///
  /// In en, this message translates to:
  /// **'Summary'**
  String get tsSummary;

  /// No description provided for @tsContinue.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get tsContinue;

  /// No description provided for @tsStart.
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get tsStart;

  /// No description provided for @tsMissedYesterday.
  ///
  /// In en, this message translates to:
  /// **'Missed yesterday: {what}'**
  String tsMissedYesterday(String what);

  /// No description provided for @tsUpNext.
  ///
  /// In en, this message translates to:
  /// **'Up next'**
  String get tsUpNext;

  /// No description provided for @tsUpNextWhen.
  ///
  /// In en, this message translates to:
  /// **'Up next · {when}'**
  String tsUpNextWhen(String when);

  /// No description provided for @tsTomorrow.
  ///
  /// In en, this message translates to:
  /// **'Tomorrow · {weekday}'**
  String tsTomorrow(String weekday);

  /// No description provided for @tsInDays.
  ///
  /// In en, this message translates to:
  /// **'{weekday} · in {days} days'**
  String tsInDays(String weekday, int days);

  /// No description provided for @tsInSequence.
  ///
  /// In en, this message translates to:
  /// **'Next in your program'**
  String get tsInSequence;

  /// No description provided for @tsRestFirst.
  ///
  /// In en, this message translates to:
  /// **'{when}: rest day'**
  String tsRestFirst(String when);

  /// No description provided for @tsNotToday.
  ///
  /// In en, this message translates to:
  /// **'Not for today. You can start it early if you want.'**
  String get tsNotToday;

  /// No description provided for @tsStartEarly.
  ///
  /// In en, this message translates to:
  /// **'Start early'**
  String get tsStartEarly;

  /// No description provided for @tsKindStrength.
  ///
  /// In en, this message translates to:
  /// **'Strength'**
  String get tsKindStrength;

  /// No description provided for @tsKindCardio.
  ///
  /// In en, this message translates to:
  /// **'Cardio'**
  String get tsKindCardio;

  /// No description provided for @tsKindRest.
  ///
  /// In en, this message translates to:
  /// **'Rest'**
  String get tsKindRest;

  /// No description provided for @tsSpot.
  ///
  /// In en, this message translates to:
  /// **'{unit, select, cycle{Cycle} other{Week}} {week} · Day {day} · {name}'**
  String tsSpot(String unit, int week, int day, String name);

  /// No description provided for @tsSpotNoWeek.
  ///
  /// In en, this message translates to:
  /// **'Day {day} · {name}'**
  String tsSpotNoWeek(int day, String name);

  /// No description provided for @tsSpotNoName.
  ///
  /// In en, this message translates to:
  /// **'{unit, select, cycle{Cycle} other{Week}} {week} · Day {day}'**
  String tsSpotNoName(String unit, int week, int day);

  /// No description provided for @tsSpotDayOnly.
  ///
  /// In en, this message translates to:
  /// **'Day {day}'**
  String tsSpotDayOnly(int day);

  /// No description provided for @tsWorkout.
  ///
  /// In en, this message translates to:
  /// **'Workout'**
  String get tsWorkout;

  /// No description provided for @wpReasonYourPlan.
  ///
  /// In en, this message translates to:
  /// **'Your plan. The rest of the week is planned around it.'**
  String get wpReasonYourPlan;

  /// No description provided for @wpStatusSkipped.
  ///
  /// In en, this message translates to:
  /// **'Skipped'**
  String get wpStatusSkipped;

  /// No description provided for @paAdd.
  ///
  /// In en, this message translates to:
  /// **'Plan an activity'**
  String get paAdd;

  /// No description provided for @paEditTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit your plan'**
  String get paEditTitle;

  /// No description provided for @paWhat.
  ///
  /// In en, this message translates to:
  /// **'What'**
  String get paWhat;

  /// No description provided for @paWhen.
  ///
  /// In en, this message translates to:
  /// **'When'**
  String get paWhen;

  /// No description provided for @paToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get paToday;

  /// No description provided for @paTomorrow.
  ///
  /// In en, this message translates to:
  /// **'Tomorrow'**
  String get paTomorrow;

  /// No description provided for @paMore.
  ///
  /// In en, this message translates to:
  /// **'More activities'**
  String get paMore;

  /// No description provided for @paMoreTitle.
  ///
  /// In en, this message translates to:
  /// **'More activities'**
  String get paMoreTitle;

  /// No description provided for @paMoreCardio.
  ///
  /// In en, this message translates to:
  /// **'Cardio'**
  String get paMoreCardio;

  /// No description provided for @paMoreOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get paMoreOther;

  /// No description provided for @paWhenTitle.
  ///
  /// In en, this message translates to:
  /// **'Pick a day'**
  String get paWhenTitle;

  /// No description provided for @paChange.
  ///
  /// In en, this message translates to:
  /// **'Change'**
  String get paChange;

  /// No description provided for @paDayRelative.
  ///
  /// In en, this message translates to:
  /// **'{relative} · {day}'**
  String paDayRelative(String relative, String day);

  /// No description provided for @paDistance.
  ///
  /// In en, this message translates to:
  /// **'Distance (km)'**
  String get paDistance;

  /// No description provided for @paDuration.
  ///
  /// In en, this message translates to:
  /// **'Duration (min)'**
  String get paDuration;

  /// No description provided for @paByItsBlocks.
  ///
  /// In en, this message translates to:
  /// **'{minutes} min, by its blocks'**
  String paByItsBlocks(int minutes);

  /// No description provided for @paRemoveBlocks.
  ///
  /// In en, this message translates to:
  /// **'Remove the blocks'**
  String get paRemoveBlocks;

  /// No description provided for @paHowHard.
  ///
  /// In en, this message translates to:
  /// **'How hard'**
  String get paHowHard;

  /// No description provided for @paEasy.
  ///
  /// In en, this message translates to:
  /// **'Easy'**
  String get paEasy;

  /// No description provided for @paModerate.
  ///
  /// In en, this message translates to:
  /// **'Moderate'**
  String get paModerate;

  /// No description provided for @paHard.
  ///
  /// In en, this message translates to:
  /// **'Hard'**
  String get paHard;

  /// No description provided for @paName.
  ///
  /// In en, this message translates to:
  /// **'Name (optional)'**
  String get paName;

  /// No description provided for @paSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get paSave;

  /// No description provided for @paRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get paRemove;

  /// No description provided for @paTypeRun.
  ///
  /// In en, this message translates to:
  /// **'Run'**
  String get paTypeRun;

  /// No description provided for @paTypeRide.
  ///
  /// In en, this message translates to:
  /// **'Ride'**
  String get paTypeRide;

  /// No description provided for @paTypeSwim.
  ///
  /// In en, this message translates to:
  /// **'Swim'**
  String get paTypeSwim;

  /// No description provided for @paTypeHike.
  ///
  /// In en, this message translates to:
  /// **'Hike'**
  String get paTypeHike;

  /// No description provided for @paTypeSport.
  ///
  /// In en, this message translates to:
  /// **'Sport'**
  String get paTypeSport;

  /// No description provided for @paTypeStrength.
  ///
  /// In en, this message translates to:
  /// **'Strength session'**
  String get paTypeStrength;

  /// No description provided for @paTypeHardDay.
  ///
  /// In en, this message translates to:
  /// **'Other hard day'**
  String get paTypeHardDay;

  /// No description provided for @paTypeRest.
  ///
  /// In en, this message translates to:
  /// **'Rest day'**
  String get paTypeRest;

  /// No description provided for @paKm.
  ///
  /// In en, this message translates to:
  /// **'{what} · {km} km'**
  String paKm(String what, String km);

  /// No description provided for @paMin.
  ///
  /// In en, this message translates to:
  /// **'{what} · {minutes} min'**
  String paMin(String what, int minutes);

  /// No description provided for @paDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get paDone;

  /// No description provided for @paSkip.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get paSkip;

  /// No description provided for @paEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get paEdit;

  /// No description provided for @paNotYet.
  ///
  /// In en, this message translates to:
  /// **'Not yet'**
  String get paNotYet;

  /// No description provided for @paLine.
  ///
  /// In en, this message translates to:
  /// **'{effort} · {minutes} min'**
  String paLine(String effort, int minutes);

  /// No description provided for @wpForecast.
  ///
  /// In en, this message translates to:
  /// **'Legs {legs} · Upper body {upper}'**
  String wpForecast(String legs, String upper);

  /// No description provided for @wpBandFresh.
  ///
  /// In en, this message translates to:
  /// **'fresh'**
  String get wpBandFresh;

  /// No description provided for @wpBandRecovering.
  ///
  /// In en, this message translates to:
  /// **'recovering'**
  String get wpBandRecovering;

  /// No description provided for @wpBandTired.
  ///
  /// In en, this message translates to:
  /// **'tired'**
  String get wpBandTired;

  /// No description provided for @ppTitle.
  ///
  /// In en, this message translates to:
  /// **'A suggestion for your program'**
  String get ppTitle;

  /// No description provided for @ppSwap.
  ///
  /// In en, this message translates to:
  /// **'Swap {day} {title} with {otherDay} {otherTitle}: keeps 48 hours before your {what} free.'**
  String ppSwap(
    String day,
    String title,
    String otherDay,
    String otherTitle,
    String what,
  );

  /// No description provided for @ppMove.
  ///
  /// In en, this message translates to:
  /// **'Move {day} {title} to {otherDay}: keeps 48 hours before your {what} free.'**
  String ppMove(String day, String title, String otherDay, String what);

  /// No description provided for @ppMilderLegs.
  ///
  /// In en, this message translates to:
  /// **'Lighter {day} {title}: one set fewer on each leg lift, each stopped a rep further from failure. Your {what} is {when}.'**
  String ppMilderLegs(String day, String title, String what, String when);

  /// No description provided for @ppMilderUpper.
  ///
  /// In en, this message translates to:
  /// **'Lighter {day} {title}: one set fewer on each back and shoulder lift, each stopped a rep further from failure. Your {what} is {when}.'**
  String ppMilderUpper(String day, String title, String what, String when);

  /// No description provided for @ppTaper.
  ///
  /// In en, this message translates to:
  /// **'Lighter {day} {title} before your race: {percent}% fewer sets, same weights. Your {what} is {when}.'**
  String ppTaper(
    String day,
    String title,
    int percent,
    String what,
    String when,
  );

  /// No description provided for @ppWhenToday.
  ///
  /// In en, this message translates to:
  /// **'today'**
  String get ppWhenToday;

  /// No description provided for @ppWhenTomorrow.
  ///
  /// In en, this message translates to:
  /// **'tomorrow'**
  String get ppWhenTomorrow;

  /// No description provided for @ppWhenOn.
  ///
  /// In en, this message translates to:
  /// **'on {weekday}'**
  String ppWhenOn(String weekday);

  /// No description provided for @ppWhenIn.
  ///
  /// In en, this message translates to:
  /// **'in {days} days'**
  String ppWhenIn(int days);

  /// No description provided for @ppAccept.
  ///
  /// In en, this message translates to:
  /// **'Accept'**
  String get ppAccept;

  /// No description provided for @ppDecline.
  ///
  /// In en, this message translates to:
  /// **'No thanks'**
  String get ppDecline;

  /// No description provided for @ppAccepted.
  ///
  /// In en, this message translates to:
  /// **'Suggestion applied. Your program keeps its own schedule.'**
  String get ppAccepted;

  /// No description provided for @noticeUndo.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get noticeUndo;

  /// No description provided for @noticeDismiss.
  ///
  /// In en, this message translates to:
  /// **'Dismiss'**
  String get noticeDismiss;

  /// No description provided for @smTaper.
  ///
  /// In en, this message translates to:
  /// **'Fewer sets before your race: {what} {when}'**
  String smTaper(String what, String when);

  /// No description provided for @paMatters.
  ///
  /// In en, this message translates to:
  /// **'Does it matter?'**
  String get paMatters;

  /// No description provided for @paImportanceRoutine.
  ///
  /// In en, this message translates to:
  /// **'Routine'**
  String get paImportanceRoutine;

  /// No description provided for @paImportanceKey.
  ///
  /// In en, this message translates to:
  /// **'Key'**
  String get paImportanceKey;

  /// No description provided for @paImportanceRace.
  ///
  /// In en, this message translates to:
  /// **'Race'**
  String get paImportanceRace;

  /// No description provided for @paImportanceRoutineHint.
  ///
  /// In en, this message translates to:
  /// **'Part of your week: the plan only nudges around it.'**
  String get paImportanceRoutineHint;

  /// No description provided for @paImportanceKeyHint.
  ///
  /// In en, this message translates to:
  /// **'The 48 hours before it stay free of heavy work for what it loads.'**
  String get paImportanceKeyHint;

  /// No description provided for @paImportanceRaceHint.
  ///
  /// In en, this message translates to:
  /// **'As a key one, and your lifting gets lighter in the two weeks before it.'**
  String get paImportanceRaceHint;

  /// No description provided for @paRepeat.
  ///
  /// In en, this message translates to:
  /// **'Every {weekday}'**
  String paRepeat(String weekday);

  /// No description provided for @paChangeSeries.
  ///
  /// In en, this message translates to:
  /// **'Change it every {weekday}'**
  String paChangeSeries(String weekday);

  /// No description provided for @paRemoveOnce.
  ///
  /// In en, this message translates to:
  /// **'Remove just this one'**
  String get paRemoveOnce;

  /// No description provided for @paRemoveSeries.
  ///
  /// In en, this message translates to:
  /// **'Remove this and all following'**
  String get paRemoveSeries;

  /// No description provided for @paHowOften.
  ///
  /// In en, this message translates to:
  /// **'How often'**
  String get paHowOften;

  /// No description provided for @paOnce.
  ///
  /// In en, this message translates to:
  /// **'Just this day'**
  String get paOnce;

  /// No description provided for @paThisOne.
  ///
  /// In en, this message translates to:
  /// **'Just this one'**
  String get paThisOne;

  /// No description provided for @paLifting.
  ///
  /// In en, this message translates to:
  /// **'Workout'**
  String get paLifting;

  /// No description provided for @paLiftingFree.
  ///
  /// In en, this message translates to:
  /// **'Free workout'**
  String get paLiftingFree;

  /// No description provided for @paLiftingSmart.
  ///
  /// In en, this message translates to:
  /// **'Smart workout'**
  String get paLiftingSmart;

  /// No description provided for @paLiftingTitle.
  ///
  /// In en, this message translates to:
  /// **'Which workout'**
  String get paLiftingTitle;

  /// No description provided for @paLiftingRoutines.
  ///
  /// In en, this message translates to:
  /// **'Your routines'**
  String get paLiftingRoutines;

  /// No description provided for @wpPlanDay.
  ///
  /// In en, this message translates to:
  /// **'Plan this day'**
  String get wpPlanDay;

  /// No description provided for @wpPlanOn.
  ///
  /// In en, this message translates to:
  /// **'Plan {day}'**
  String wpPlanOn(String day);

  /// No description provided for @wpDayOver.
  ///
  /// In en, this message translates to:
  /// **'This day is over. Plan the next {weekday}, once or every week.'**
  String wpDayOver(String weekday);

  /// No description provided for @wpWeekThis.
  ///
  /// In en, this message translates to:
  /// **'This week'**
  String get wpWeekThis;

  /// No description provided for @wpWeekNext.
  ///
  /// In en, this message translates to:
  /// **'Next week'**
  String get wpWeekNext;

  /// No description provided for @wpWeekLast.
  ///
  /// In en, this message translates to:
  /// **'Last week'**
  String get wpWeekLast;

  /// No description provided for @wpWeekRange.
  ///
  /// In en, this message translates to:
  /// **'{from} – {to}'**
  String wpWeekRange(String from, String to);

  /// No description provided for @wpWeekPrevious.
  ///
  /// In en, this message translates to:
  /// **'Previous week'**
  String get wpWeekPrevious;

  /// No description provided for @wpWeekFollowing.
  ///
  /// In en, this message translates to:
  /// **'Following week'**
  String get wpWeekFollowing;

  /// No description provided for @wpBackToThisWeek.
  ///
  /// In en, this message translates to:
  /// **'Back to this week'**
  String get wpBackToThisWeek;

  /// No description provided for @paWeekly.
  ///
  /// In en, this message translates to:
  /// **'Weekly'**
  String get paWeekly;

  /// No description provided for @paImportanceLine.
  ///
  /// In en, this message translates to:
  /// **'{importance} · {rest}'**
  String paImportanceLine(String importance, String rest);

  /// No description provided for @smAheadTitle.
  ///
  /// In en, this message translates to:
  /// **'Coming up'**
  String get smAheadTitle;

  /// No description provided for @smAheadNone.
  ///
  /// In en, this message translates to:
  /// **'Nothing planned for the next three days.'**
  String get smAheadNone;

  /// No description provided for @smAheadUsed.
  ///
  /// In en, this message translates to:
  /// **'Today\'s workout takes these into account.'**
  String get smAheadUsed;

  /// No description provided for @smReadinessHold.
  ///
  /// In en, this message translates to:
  /// **'Readiness {score}: same weights as last time'**
  String smReadinessHold(int score);

  /// No description provided for @smReadinessLighter.
  ///
  /// In en, this message translates to:
  /// **'Readiness {score}: fewer sets, no added weight'**
  String smReadinessLighter(int score);

  /// No description provided for @smReadinessLighterCardio.
  ///
  /// In en, this message translates to:
  /// **'Readiness {score}: fewer sets, no added weight, easy cardio'**
  String smReadinessLighterCardio(int score);

  /// No description provided for @smReadinessHoldPlain.
  ///
  /// In en, this message translates to:
  /// **'Same weights as last time'**
  String get smReadinessHoldPlain;

  /// No description provided for @smReadinessLighterPlain.
  ///
  /// In en, this message translates to:
  /// **'Fewer sets, no added weight'**
  String get smReadinessLighterPlain;

  /// No description provided for @smReadinessLighterCardioPlain.
  ///
  /// In en, this message translates to:
  /// **'Fewer sets, no added weight, easy cardio'**
  String get smReadinessLighterCardioPlain;

  /// No description provided for @smReadinessHoldWhy.
  ///
  /// In en, this message translates to:
  /// **'Weights kept, your answer for today'**
  String get smReadinessHoldWhy;

  /// No description provided for @smReadinessLighterWhy.
  ///
  /// In en, this message translates to:
  /// **'Lighter today, your answer for today'**
  String get smReadinessLighterWhy;

  /// No description provided for @smWas.
  ///
  /// In en, this message translates to:
  /// **'(was {value})'**
  String smWas(String value);

  /// No description provided for @smNamesAnd.
  ///
  /// In en, this message translates to:
  /// **'{first} and {last}'**
  String smNamesAnd(String first, String last);

  /// No description provided for @smHeldNote.
  ///
  /// In en, this message translates to:
  /// **'Weights: the progression asked for more on {names}; last time\'s weights stay today.'**
  String smHeldNote(String names);

  /// No description provided for @smLighterLegs.
  ///
  /// In en, this message translates to:
  /// **'Lighter on legs: {what} {when}'**
  String smLighterLegs(String what, String when);

  /// No description provided for @smLighterUpper.
  ///
  /// In en, this message translates to:
  /// **'Lighter on the upper body: {what} {when}'**
  String smLighterUpper(String what, String when);

  /// No description provided for @smEasyCardio.
  ///
  /// In en, this message translates to:
  /// **'Cardio stays easy: {what} {when}'**
  String smEasyCardio(String what, String when);

  /// No description provided for @smHarder.
  ///
  /// In en, this message translates to:
  /// **'A little more today: rest day {when}'**
  String smHarder(String when);

  /// No description provided for @smWhenTomorrow.
  ///
  /// In en, this message translates to:
  /// **'tomorrow'**
  String get smWhenTomorrow;

  /// No description provided for @smWhenOn.
  ///
  /// In en, this message translates to:
  /// **'on {weekday}'**
  String smWhenOn(String weekday);

  /// No description provided for @smPlanAsUsual.
  ///
  /// In en, this message translates to:
  /// **'Plan as usual'**
  String get smPlanAsUsual;

  /// No description provided for @smFollowPlans.
  ///
  /// In en, this message translates to:
  /// **'Take my plans into account'**
  String get smFollowPlans;

  /// No description provided for @dtToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get dtToday;

  /// No description provided for @dtNextLifting.
  ///
  /// In en, this message translates to:
  /// **'Next: {what} · {when}'**
  String dtNextLifting(String what, String when);

  /// No description provided for @dtTrainAgain.
  ///
  /// In en, this message translates to:
  /// **'Train again today'**
  String get dtTrainAgain;

  /// No description provided for @dtAgainTitle.
  ///
  /// In en, this message translates to:
  /// **'Second session today'**
  String get dtAgainTitle;

  /// No description provided for @dtAgainBody.
  ///
  /// In en, this message translates to:
  /// **'Muscles you trained earlier today give way to the others, unless you pick them.'**
  String get dtAgainBody;

  /// No description provided for @dtBackToNext.
  ///
  /// In en, this message translates to:
  /// **'Plan it for {when} instead'**
  String dtBackToNext(String when);

  /// No description provided for @dtSessionLine.
  ///
  /// In en, this message translates to:
  /// **'{name} · {minutes} min'**
  String dtSessionLine(String name, int minutes);

  /// No description provided for @dtInProgressBody.
  ///
  /// In en, this message translates to:
  /// **'Finish it before you start another one.'**
  String get dtInProgressBody;

  /// No description provided for @dtDoneLine.
  ///
  /// In en, this message translates to:
  /// **'{what} today'**
  String dtDoneLine(String what);

  /// No description provided for @dtDoneLineFrom.
  ///
  /// In en, this message translates to:
  /// **'{what} today, from {store}'**
  String dtDoneLineFrom(String what, String store);

  /// No description provided for @dtNextCardio.
  ///
  /// In en, this message translates to:
  /// **'Next cardio · {when}'**
  String dtNextCardio(String when);

  /// No description provided for @dtEasyOnly.
  ///
  /// In en, this message translates to:
  /// **'Easy options only: today\'s session was hard or long.'**
  String get dtEasyOnly;

  /// No description provided for @smWhenToday.
  ///
  /// In en, this message translates to:
  /// **'today'**
  String get smWhenToday;

  /// No description provided for @smNoCardioBlock.
  ///
  /// In en, this message translates to:
  /// **'No cardio block: {what} {when}'**
  String smNoCardioBlock(String what, String when);

  /// No description provided for @cardioWhyEasyAfterToday.
  ///
  /// In en, this message translates to:
  /// **'Easy, after a hard or long session earlier today.'**
  String get cardioWhyEasyAfterToday;

  /// No description provided for @cardioWhyEasyForReadiness.
  ///
  /// In en, this message translates to:
  /// **'Easy, because Readiness is low today.'**
  String get cardioWhyEasyForReadiness;

  /// No description provided for @daTodayInline.
  ///
  /// In en, this message translates to:
  /// **'today'**
  String get daTodayInline;

  /// No description provided for @daTomorrowInline.
  ///
  /// In en, this message translates to:
  /// **'tomorrow · {weekday}'**
  String daTomorrowInline(String weekday);

  /// No description provided for @daWhyNoLifting.
  ///
  /// In en, this message translates to:
  /// **'For today: you haven\'t lifted yet today.'**
  String get daWhyNoLifting;

  /// No description provided for @daWhyNoCardio.
  ///
  /// In en, this message translates to:
  /// **'For today: no cardio yet today.'**
  String get daWhyNoCardio;

  /// No description provided for @daWhyPlanned.
  ///
  /// In en, this message translates to:
  /// **'For today: it\'s on today\'s plan.'**
  String get daWhyPlanned;

  /// No description provided for @daWhyWeekNeeds.
  ///
  /// In en, this message translates to:
  /// **'For today: this week\'s cardio won\'t fit into the days left otherwise.'**
  String get daWhyWeekNeeds;

  /// No description provided for @daWhyLifted.
  ///
  /// In en, this message translates to:
  /// **'For {when}: you already trained {what} today.'**
  String daWhyLifted(String when, String what);

  /// No description provided for @daWhyLiftedNoCardio.
  ///
  /// In en, this message translates to:
  /// **'For {when}: you trained {what} today and no cardio is planned for today.'**
  String daWhyLiftedNoCardio(String when, String what);

  /// No description provided for @daWhyCardioDone.
  ///
  /// In en, this message translates to:
  /// **'For {when}: today\'s {what} already covers today\'s cardio.'**
  String daWhyCardioDone(String when, String what);

  /// No description provided for @daWhyCardioDoneFrom.
  ///
  /// In en, this message translates to:
  /// **'For {when}: today\'s {what} from {store} already covers today\'s cardio.'**
  String daWhyCardioDoneFrom(String when, String what, String store);

  /// No description provided for @daWhyCardioCounts.
  ///
  /// In en, this message translates to:
  /// **'For {when}: today\'s {what} already counts as today\'s training.'**
  String daWhyCardioCounts(String when, String what);

  /// No description provided for @daWhyCardioCountsFrom.
  ///
  /// In en, this message translates to:
  /// **'For {when}: today\'s {what} from {store} already counts as today\'s training.'**
  String daWhyCardioCountsFrom(String when, String what, String store);

  /// No description provided for @daWhyInProgress.
  ///
  /// In en, this message translates to:
  /// **'A workout is in progress. Finish it before you start another one.'**
  String get daWhyInProgress;

  /// No description provided for @daBasis.
  ///
  /// In en, this message translates to:
  /// **'Based on {parts}.'**
  String daBasis(String parts);

  /// No description provided for @daJoin2.
  ///
  /// In en, this message translates to:
  /// **'{a} and {b}'**
  String daJoin2(String a, String b);

  /// No description provided for @daJoin3.
  ///
  /// In en, this message translates to:
  /// **'{a}, {b} and {c}'**
  String daJoin3(String a, String b, String c);

  /// No description provided for @daPartToday.
  ///
  /// In en, this message translates to:
  /// **'what you trained today'**
  String get daPartToday;

  /// No description provided for @daPartTodayHealth.
  ///
  /// In en, this message translates to:
  /// **'what you trained today ({store} included)'**
  String daPartTodayHealth(String store);

  /// No description provided for @daPartRecovery.
  ///
  /// In en, this message translates to:
  /// **'your recovery'**
  String get daPartRecovery;

  /// No description provided for @daPartWeekPlan.
  ///
  /// In en, this message translates to:
  /// **'your week plan'**
  String get daPartWeekPlan;

  /// No description provided for @daPartCardioGoal.
  ///
  /// In en, this message translates to:
  /// **'your weekly cardio goal'**
  String get daPartCardioGoal;

  /// No description provided for @daChangeWeekPlan.
  ///
  /// In en, this message translates to:
  /// **'Week plan'**
  String get daChangeWeekPlan;

  /// No description provided for @daChangeProfile.
  ///
  /// In en, this message translates to:
  /// **'Training profile'**
  String get daChangeProfile;

  /// No description provided for @daChangeCardio.
  ///
  /// In en, this message translates to:
  /// **'Cardio settings'**
  String get daChangeCardio;

  /// No description provided for @daAddCardio.
  ///
  /// In en, this message translates to:
  /// **'Add cardio today'**
  String get daAddCardio;

  /// No description provided for @daSeeWorkout.
  ///
  /// In en, this message translates to:
  /// **'See the workout for {when}'**
  String daSeeWorkout(String when);

  /// No description provided for @daSeeSession.
  ///
  /// In en, this message translates to:
  /// **'See the session for {when}'**
  String daSeeSession(String when);

  /// No description provided for @daHideNext.
  ///
  /// In en, this message translates to:
  /// **'Hide it'**
  String get daHideNext;

  /// No description provided for @daCaptionToday.
  ///
  /// In en, this message translates to:
  /// **'For today'**
  String get daCaptionToday;

  /// No description provided for @daCaptionDone.
  ///
  /// In en, this message translates to:
  /// **'Done today'**
  String get daCaptionDone;

  /// No description provided for @daCaptionInProgress.
  ///
  /// In en, this message translates to:
  /// **'In progress'**
  String get daCaptionInProgress;

  /// No description provided for @anTitle.
  ///
  /// In en, this message translates to:
  /// **'Plan check'**
  String get anTitle;

  /// No description provided for @anOpen.
  ///
  /// In en, this message translates to:
  /// **'See the full check'**
  String get anOpen;

  /// No description provided for @anCountOnTarget.
  ///
  /// In en, this message translates to:
  /// **'{count} on target'**
  String anCountOnTarget(int count);

  /// No description provided for @anCountWorthALook.
  ///
  /// In en, this message translates to:
  /// **'{count} worth a look'**
  String anCountWorthALook(int count);

  /// No description provided for @anCountHoldingBack.
  ///
  /// In en, this message translates to:
  /// **'{count} holding you back'**
  String anCountHoldingBack(int count);

  /// No description provided for @anAllOnTarget.
  ///
  /// In en, this message translates to:
  /// **'Every check is on target.'**
  String get anAllOnTarget;

  /// No description provided for @anCheckedFor.
  ///
  /// In en, this message translates to:
  /// **'Checked for {goal} · {level}'**
  String anCheckedFor(String goal, String level);

  /// No description provided for @anChangeProfile.
  ///
  /// In en, this message translates to:
  /// **'Change goal'**
  String get anChangeProfile;

  /// No description provided for @anEmpty.
  ///
  /// In en, this message translates to:
  /// **'Add exercises to see how this plan measures up.'**
  String get anEmpty;

  /// No description provided for @anSessionNote.
  ///
  /// In en, this message translates to:
  /// **'This is one session. Weekly checks need a whole week: put the routine in your week plan or a program to see them.'**
  String get anSessionNote;

  /// No description provided for @anStatusOnTarget.
  ///
  /// In en, this message translates to:
  /// **'On target'**
  String get anStatusOnTarget;

  /// No description provided for @anStatusWorthALook.
  ///
  /// In en, this message translates to:
  /// **'Worth a look'**
  String get anStatusWorthALook;

  /// No description provided for @anStatusHoldingBack.
  ///
  /// In en, this message translates to:
  /// **'Holding you back'**
  String get anStatusHoldingBack;

  /// No description provided for @anGuideline.
  ///
  /// In en, this message translates to:
  /// **'Guideline'**
  String get anGuideline;

  /// No description provided for @anGuidelineNote.
  ///
  /// In en, this message translates to:
  /// **'A guideline, not a grade: research sets no firm standard for this.'**
  String get anGuidelineNote;

  /// No description provided for @anInWeeks.
  ///
  /// In en, this message translates to:
  /// **'In weeks {weeks}'**
  String anInWeeks(String weeks);

  /// No description provided for @anInWeek.
  ///
  /// In en, this message translates to:
  /// **'In week {week}'**
  String anInWeek(String week);

  /// No description provided for @anInEveryWeek.
  ///
  /// In en, this message translates to:
  /// **'In every week'**
  String get anInEveryWeek;

  /// No description provided for @anSets.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{{value} set} other{{value} sets}}'**
  String anSets(num count, String value);

  /// No description provided for @anDays.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{{value} day} other{{value} days}}'**
  String anDays(num count, String value);

  /// No description provided for @anMinutes.
  ///
  /// In en, this message translates to:
  /// **'{minutes} min'**
  String anMinutes(String minutes);

  /// No description provided for @anNotClassified.
  ///
  /// In en, this message translates to:
  /// **'Not sorted by movement yet: {names}. They count toward muscles, not toward patterns or balance.'**
  String anNotClassified(String names);

  /// No description provided for @anCheckKeyLift.
  ///
  /// In en, this message translates to:
  /// **'Main lifts'**
  String get anCheckKeyLift;

  /// No description provided for @anCheckMuscleVolume.
  ///
  /// In en, this message translates to:
  /// **'Weekly sets'**
  String get anCheckMuscleVolume;

  /// No description provided for @anCheckMuscleFrequency.
  ///
  /// In en, this message translates to:
  /// **'Training days per muscle'**
  String get anCheckMuscleFrequency;

  /// No description provided for @anCheckMovementPatterns.
  ///
  /// In en, this message translates to:
  /// **'Movement patterns'**
  String get anCheckMovementPatterns;

  /// No description provided for @anCheckPushPull.
  ///
  /// In en, this message translates to:
  /// **'Push and pull'**
  String get anCheckPushPull;

  /// No description provided for @anCheckQuadHinge.
  ///
  /// In en, this message translates to:
  /// **'Legs: knees and hips'**
  String get anCheckQuadHinge;

  /// No description provided for @anCheckRepRange.
  ///
  /// In en, this message translates to:
  /// **'Rep ranges'**
  String get anCheckRepRange;

  /// No description provided for @anCheckBackToBack.
  ///
  /// In en, this message translates to:
  /// **'Days in a row'**
  String get anCheckBackToBack;

  /// No description provided for @anCheckSessionMuscle.
  ///
  /// In en, this message translates to:
  /// **'Sets per muscle per session'**
  String get anCheckSessionMuscle;

  /// No description provided for @anCheckSessionWorkload.
  ///
  /// In en, this message translates to:
  /// **'Session size'**
  String get anCheckSessionWorkload;

  /// No description provided for @anCheckSessionTime.
  ///
  /// In en, this message translates to:
  /// **'Session time'**
  String get anCheckSessionTime;

  /// No description provided for @anCheckProgression.
  ///
  /// In en, this message translates to:
  /// **'Progression'**
  String get anCheckProgression;

  /// No description provided for @anCheckDeload.
  ///
  /// In en, this message translates to:
  /// **'Lighter weeks'**
  String get anCheckDeload;

  /// No description provided for @anCheckEffort.
  ///
  /// In en, this message translates to:
  /// **'Effort targets'**
  String get anCheckEffort;

  /// No description provided for @anSectionFindings.
  ///
  /// In en, this message translates to:
  /// **'What to look at'**
  String get anSectionFindings;

  /// No description provided for @anSectionOnTarget.
  ///
  /// In en, this message translates to:
  /// **'On target'**
  String get anSectionOnTarget;

  /// No description provided for @anSectionWeeks.
  ///
  /// In en, this message translates to:
  /// **'Weeks'**
  String get anSectionWeeks;

  /// No description provided for @anWeeksHint.
  ///
  /// In en, this message translates to:
  /// **'Sets a week in each week. Tap a week to check it.'**
  String get anWeeksHint;

  /// No description provided for @anWeekShort.
  ///
  /// In en, this message translates to:
  /// **'W{week}'**
  String anWeekShort(String week);

  /// No description provided for @anWeekLighter.
  ///
  /// In en, this message translates to:
  /// **'Lighter'**
  String get anWeekLighter;

  /// No description provided for @anShowingWeek.
  ///
  /// In en, this message translates to:
  /// **'Week {week}'**
  String anShowingWeek(String week);

  /// No description provided for @anSectionVolume.
  ///
  /// In en, this message translates to:
  /// **'Weekly sets per muscle'**
  String get anSectionVolume;

  /// No description provided for @anVolumeHint.
  ///
  /// In en, this message translates to:
  /// **'Shaded: the range for your goal. Tap a muscle to see what feeds it.'**
  String get anVolumeHint;

  /// No description provided for @anSectionGrid.
  ///
  /// In en, this message translates to:
  /// **'Muscles by day'**
  String get anSectionGrid;

  /// No description provided for @anGridHint.
  ///
  /// In en, this message translates to:
  /// **'Sets of each muscle on each day. Outlined: hard on two days in a row.'**
  String get anGridHint;

  /// No description provided for @anSectionFigure.
  ///
  /// In en, this message translates to:
  /// **'Sets on the body'**
  String get anSectionFigure;

  /// No description provided for @anSectionBalance.
  ///
  /// In en, this message translates to:
  /// **'Balance'**
  String get anSectionBalance;

  /// No description provided for @anBalancePush.
  ///
  /// In en, this message translates to:
  /// **'Push'**
  String get anBalancePush;

  /// No description provided for @anBalancePull.
  ///
  /// In en, this message translates to:
  /// **'Pull'**
  String get anBalancePull;

  /// No description provided for @anBalanceKnee.
  ///
  /// In en, this message translates to:
  /// **'Knees'**
  String get anBalanceKnee;

  /// No description provided for @anBalanceHip.
  ///
  /// In en, this message translates to:
  /// **'Hips'**
  String get anBalanceHip;

  /// No description provided for @anBalanceRange.
  ///
  /// In en, this message translates to:
  /// **'Guideline: {second} at {min}–{max} times {first}'**
  String anBalanceRange(String min, String max, String first, String second);

  /// No description provided for @anSectionPatterns.
  ///
  /// In en, this message translates to:
  /// **'Movement patterns'**
  String get anSectionPatterns;

  /// No description provided for @anPatternMissing.
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get anPatternMissing;

  /// No description provided for @anSectionReps.
  ///
  /// In en, this message translates to:
  /// **'Rep ranges'**
  String get anSectionReps;

  /// No description provided for @anRepsHeavy.
  ///
  /// In en, this message translates to:
  /// **'Heavy 1–5'**
  String get anRepsHeavy;

  /// No description provided for @anRepsModerate.
  ///
  /// In en, this message translates to:
  /// **'Moderate 6–12'**
  String get anRepsModerate;

  /// No description provided for @anRepsLight.
  ///
  /// In en, this message translates to:
  /// **'Light 13+'**
  String get anRepsLight;

  /// No description provided for @anSectionTime.
  ///
  /// In en, this message translates to:
  /// **'Session time'**
  String get anSectionTime;

  /// No description provided for @anTimeBudget.
  ///
  /// In en, this message translates to:
  /// **'Your sessions: {minutes} min'**
  String anTimeBudget(String minutes);

  /// No description provided for @anTimeNoBudget.
  ///
  /// In en, this message translates to:
  /// **'Save your training profile to check sessions against your time.'**
  String get anTimeNoBudget;

  /// No description provided for @anDrillTarget.
  ///
  /// In en, this message translates to:
  /// **'Range for your goal: {min}–{max} sets a week'**
  String anDrillTarget(String min, String max);

  /// No description provided for @anDrillEmpty.
  ///
  /// In en, this message translates to:
  /// **'Nothing in this plan trains {muscle}.'**
  String anDrillEmpty(String muscle);

  /// No description provided for @anDrillHelper.
  ///
  /// In en, this message translates to:
  /// **'Helper muscles count part of a set.'**
  String get anDrillHelper;

  /// No description provided for @anDrillPerWeek.
  ///
  /// In en, this message translates to:
  /// **'{sets} a week'**
  String anDrillPerWeek(String sets);

  /// No description provided for @anPatternSquat.
  ///
  /// In en, this message translates to:
  /// **'Squat'**
  String get anPatternSquat;

  /// No description provided for @anPatternHinge.
  ///
  /// In en, this message translates to:
  /// **'Hip hinge'**
  String get anPatternHinge;

  /// No description provided for @anPatternHorizontalPush.
  ///
  /// In en, this message translates to:
  /// **'Horizontal push'**
  String get anPatternHorizontalPush;

  /// No description provided for @anPatternVerticalPush.
  ///
  /// In en, this message translates to:
  /// **'Overhead push'**
  String get anPatternVerticalPush;

  /// No description provided for @anPatternHorizontalPull.
  ///
  /// In en, this message translates to:
  /// **'Row'**
  String get anPatternHorizontalPull;

  /// No description provided for @anPatternVerticalPull.
  ///
  /// In en, this message translates to:
  /// **'Vertical pull'**
  String get anPatternVerticalPull;

  /// No description provided for @anLiftSquat.
  ///
  /// In en, this message translates to:
  /// **'Squat'**
  String get anLiftSquat;

  /// No description provided for @anLiftBench.
  ///
  /// In en, this message translates to:
  /// **'Bench press'**
  String get anLiftBench;

  /// No description provided for @anLiftDeadlift.
  ///
  /// In en, this message translates to:
  /// **'Deadlift'**
  String get anLiftDeadlift;

  /// No description provided for @anLiftOverhead.
  ///
  /// In en, this message translates to:
  /// **'Overhead press'**
  String get anLiftOverhead;

  /// No description provided for @anVolumeTitle.
  ///
  /// In en, this message translates to:
  /// **'{muscle}: {sets} a week'**
  String anVolumeTitle(String muscle, String sets);

  /// No description provided for @anVolumeLow.
  ///
  /// In en, this message translates to:
  /// **'Below the {min}–{max} sets a week that suit your goal. Growth keeps rising with weekly sets up to about there.'**
  String anVolumeLow(String min, String max);

  /// No description provided for @anVolumeMissing.
  ///
  /// In en, this message translates to:
  /// **'Nothing in the plan trains it directly.'**
  String get anVolumeMissing;

  /// No description provided for @anVolumeHigh.
  ///
  /// In en, this message translates to:
  /// **'Above the {min}–{max} sets a week that suit your goal. More rarely adds growth and costs recovery.'**
  String anVolumeHigh(String min, String max);

  /// No description provided for @anFrequencyTitle.
  ///
  /// In en, this message translates to:
  /// **'{muscle}: {days} a week'**
  String anFrequencyTitle(String muscle, String days);

  /// No description provided for @anFrequencyBody.
  ///
  /// In en, this message translates to:
  /// **'Spread over at least {days} a week, the same sets count for more.'**
  String anFrequencyBody(String days);

  /// No description provided for @anSessionMuscleTitle.
  ///
  /// In en, this message translates to:
  /// **'{muscle}: {sets} on {day}'**
  String anSessionMuscleTitle(String muscle, String sets, String day);

  /// No description provided for @anSessionMuscleBody.
  ///
  /// In en, this message translates to:
  /// **'Past about {sets} for one muscle in a session, more sets add little.'**
  String anSessionMuscleBody(String sets);

  /// No description provided for @anBackToBackTitle.
  ///
  /// In en, this message translates to:
  /// **'{muscle} on {day} and {nextDay}'**
  String anBackToBackTitle(String muscle, String day, String nextDay);

  /// No description provided for @anBackToBackSameTitle.
  ///
  /// In en, this message translates to:
  /// **'{muscle} on {day}, two days in a row'**
  String anBackToBackSameTitle(String muscle, String day);

  /// No description provided for @anBackToBackBody.
  ///
  /// In en, this message translates to:
  /// **'{sets} and {nextSets} on days in a row leave it little time to recover.'**
  String anBackToBackBody(String sets, String nextSets);

  /// No description provided for @anPatternTitle.
  ///
  /// In en, this message translates to:
  /// **'No {pattern}'**
  String anPatternTitle(String pattern);

  /// No description provided for @anPatternBody.
  ///
  /// In en, this message translates to:
  /// **'A plan that covers the basic movements trains the body evenly.'**
  String get anPatternBody;

  /// No description provided for @anPushPullTitle.
  ///
  /// In en, this message translates to:
  /// **'Push {push} · pull {pull} a week'**
  String anPushPullTitle(String push, String pull);

  /// No description provided for @anPushPullBody.
  ///
  /// In en, this message translates to:
  /// **'A common guideline is about as much pulling as pushing.'**
  String get anPushPullBody;

  /// No description provided for @anQuadHingeTitle.
  ///
  /// In en, this message translates to:
  /// **'Knees {quad} · hips {hinge} a week'**
  String anQuadHingeTitle(String quad, String hinge);

  /// No description provided for @anQuadHingeBody.
  ///
  /// In en, this message translates to:
  /// **'A common guideline keeps hip work (hinges, leg curls) close to knee work (squats, lunges, leg extensions).'**
  String get anQuadHingeBody;

  /// No description provided for @anRepsHeavyTitle.
  ///
  /// In en, this message translates to:
  /// **'{share}% of sets are 1–5 reps'**
  String anRepsHeavyTitle(String share);

  /// No description provided for @anRepsHeavyBody.
  ///
  /// In en, this message translates to:
  /// **'For your goal most sets do best at 6 reps or more. Very heavy sets cost more recovery for the same growth.'**
  String get anRepsHeavyBody;

  /// No description provided for @anRepsNoHeavyTitle.
  ///
  /// In en, this message translates to:
  /// **'No heavy sets on the big lifts'**
  String get anRepsNoHeavyTitle;

  /// No description provided for @anRepsFewHeavyTitle.
  ///
  /// In en, this message translates to:
  /// **'{share}% heavy sets on the big lifts'**
  String anRepsFewHeavyTitle(String share);

  /// No description provided for @anRepsStrengthBody.
  ///
  /// In en, this message translates to:
  /// **'Strength grows most from practising heavy sets of 1–5 reps on the lifts you want to get stronger at.'**
  String get anRepsStrengthBody;

  /// No description provided for @anKeyLiftMissingTitle.
  ///
  /// In en, this message translates to:
  /// **'No {lift}'**
  String anKeyLiftMissingTitle(String lift);

  /// No description provided for @anKeyLiftMissingBody.
  ///
  /// In en, this message translates to:
  /// **'To get stronger at a lift, the plan needs to practise it.'**
  String get anKeyLiftMissingBody;

  /// No description provided for @anKeyLiftTitle.
  ///
  /// In en, this message translates to:
  /// **'{lift}: {sets} on {days} a week'**
  String anKeyLiftTitle(String lift, String sets, String days);

  /// No description provided for @anKeyLiftBody.
  ///
  /// In en, this message translates to:
  /// **'Strength rises with about {sets} a week of the lift, spread over {days} or more.'**
  String anKeyLiftBody(String sets, String days);

  /// No description provided for @anWorkloadTitle.
  ///
  /// In en, this message translates to:
  /// **'{day}: {sets}'**
  String anWorkloadTitle(String day, String sets);

  /// No description provided for @anWorkloadBody.
  ///
  /// In en, this message translates to:
  /// **'Past about {sets} in a session, focus and effort fade in the last ones.'**
  String anWorkloadBody(String sets);

  /// No description provided for @anTimeTitle.
  ///
  /// In en, this message translates to:
  /// **'{day}: about {minutes}'**
  String anTimeTitle(String day, String minutes);

  /// No description provided for @anTimeBody.
  ///
  /// In en, this message translates to:
  /// **'Longer than the {minutes} you have for a session.'**
  String anTimeBody(String minutes);

  /// No description provided for @anProgressionTitle.
  ///
  /// In en, this message translates to:
  /// **'Every week is the same'**
  String get anProgressionTitle;

  /// No description provided for @anProgressionBody.
  ///
  /// In en, this message translates to:
  /// **'Nothing changes from week to week and no progression rule is set, so the plan never says when to add weight or reps.'**
  String get anProgressionBody;

  /// No description provided for @anDeloadMissingTitle.
  ///
  /// In en, this message translates to:
  /// **'{weeks} weeks without a lighter week'**
  String anDeloadMissingTitle(String weeks);

  /// No description provided for @anDeloadMissingBody.
  ///
  /// In en, this message translates to:
  /// **'A lighter week now and then lets fatigue clear, so the hard weeks keep paying off.'**
  String get anDeloadMissingBody;

  /// No description provided for @anDeloadHeavyTitle.
  ///
  /// In en, this message translates to:
  /// **'Week {week} is barely lighter'**
  String anDeloadHeavyTitle(String week);

  /// No description provided for @anDeloadHeavyBody.
  ///
  /// In en, this message translates to:
  /// **'It keeps {share}% of a normal week\'s sets at the same effort.'**
  String anDeloadHeavyBody(String share);

  /// No description provided for @anEffortTitle.
  ///
  /// In en, this message translates to:
  /// **'No effort targets'**
  String get anEffortTitle;

  /// No description provided for @anEffortBody.
  ///
  /// In en, this message translates to:
  /// **'No set says how hard to go, so the weeks can\'t say when to push and when to ease off.'**
  String get anEffortBody;

  /// No description provided for @anOnTargetBody.
  ///
  /// In en, this message translates to:
  /// **'Nothing to change here.'**
  String get anOnTargetBody;

  /// No description provided for @anFixAddSets.
  ///
  /// In en, this message translates to:
  /// **'Add about {sets} for {muscle} a week.'**
  String anFixAddSets(String sets, String muscle);

  /// No description provided for @anFixRemoveSets.
  ///
  /// In en, this message translates to:
  /// **'Take out about {sets} for {muscle} a week.'**
  String anFixRemoveSets(String sets, String muscle);

  /// No description provided for @anFixSpread.
  ///
  /// In en, this message translates to:
  /// **'Train {muscle} on {days} a week: move some of its sets to another day.'**
  String anFixSpread(String muscle, String days);

  /// No description provided for @anFixMoveSets.
  ///
  /// In en, this message translates to:
  /// **'Move about {sets} for {muscle} from {day} to another day.'**
  String anFixMoveSets(String sets, String muscle, String day);

  /// No description provided for @anFixSpaceDays.
  ///
  /// In en, this message translates to:
  /// **'Put a rest day between {day} and {nextDay}, or move the {muscle} work off one of them.'**
  String anFixSpaceDays(String day, String nextDay, String muscle);

  /// No description provided for @anFixSpaceSameDay.
  ///
  /// In en, this message translates to:
  /// **'Put a rest day between one {day} and the next, or move the {muscle} work off one of them.'**
  String anFixSpaceSameDay(String day, String muscle);

  /// No description provided for @anFixPatternSquat.
  ///
  /// In en, this message translates to:
  /// **'Add a squat, leg press or lunge.'**
  String get anFixPatternSquat;

  /// No description provided for @anFixPatternHinge.
  ///
  /// In en, this message translates to:
  /// **'Add a Romanian deadlift, hip thrust or back extension.'**
  String get anFixPatternHinge;

  /// No description provided for @anFixPatternHorizontalPush.
  ///
  /// In en, this message translates to:
  /// **'Add a bench press, push-up or chest press.'**
  String get anFixPatternHorizontalPush;

  /// No description provided for @anFixPatternVerticalPush.
  ///
  /// In en, this message translates to:
  /// **'Add an overhead press.'**
  String get anFixPatternVerticalPush;

  /// No description provided for @anFixPatternHorizontalPull.
  ///
  /// In en, this message translates to:
  /// **'Add a row.'**
  String get anFixPatternHorizontalPull;

  /// No description provided for @anFixPatternVerticalPull.
  ///
  /// In en, this message translates to:
  /// **'Add a pull-up or pulldown.'**
  String get anFixPatternVerticalPull;

  /// No description provided for @anFixMorePull.
  ///
  /// In en, this message translates to:
  /// **'Add about {sets} of rows or pulldowns a week.'**
  String anFixMorePull(String sets);

  /// No description provided for @anFixMorePush.
  ///
  /// In en, this message translates to:
  /// **'Add about {sets} of presses or push-ups a week.'**
  String anFixMorePush(String sets);

  /// No description provided for @anFixMoreKnee.
  ///
  /// In en, this message translates to:
  /// **'Add about {sets} of squats, lunges or leg extensions a week.'**
  String anFixMoreKnee(String sets);

  /// No description provided for @anFixMoreHip.
  ///
  /// In en, this message translates to:
  /// **'Add about {sets} of hinges or leg curls a week.'**
  String anFixMoreHip(String sets);

  /// No description provided for @anFixModerateReps.
  ///
  /// In en, this message translates to:
  /// **'Move some sets to 6–12 reps.'**
  String get anFixModerateReps;

  /// No description provided for @anFixHeavyReps.
  ///
  /// In en, this message translates to:
  /// **'Make some sets of the big lifts heavy: 1–5 reps.'**
  String get anFixHeavyReps;

  /// No description provided for @anFixLightReps.
  ///
  /// In en, this message translates to:
  /// **'Add some lighter sets of 13–20 reps.'**
  String get anFixLightReps;

  /// No description provided for @anFixTrimSets.
  ///
  /// In en, this message translates to:
  /// **'Trim about {sets} from {day}, or split it over two days.'**
  String anFixTrimSets(String sets, String day);

  /// No description provided for @anFixTrimMinutes.
  ///
  /// In en, this message translates to:
  /// **'Trim about {minutes} from {day}: fewer sets or shorter rests.'**
  String anFixTrimMinutes(String minutes, String day);

  /// No description provided for @anFixLiftSquat.
  ///
  /// In en, this message translates to:
  /// **'Add a squat or a close variation.'**
  String get anFixLiftSquat;

  /// No description provided for @anFixLiftBench.
  ///
  /// In en, this message translates to:
  /// **'Add a bench press or a close variation.'**
  String get anFixLiftBench;

  /// No description provided for @anFixLiftDeadlift.
  ///
  /// In en, this message translates to:
  /// **'Add a deadlift or a close variation.'**
  String get anFixLiftDeadlift;

  /// No description provided for @anFixLiftOverhead.
  ///
  /// In en, this message translates to:
  /// **'Add an overhead press or a close variation.'**
  String get anFixLiftOverhead;

  /// No description provided for @anFixLiftSets.
  ///
  /// In en, this message translates to:
  /// **'Build {exercise} up to about {sets} a week.'**
  String anFixLiftSets(String sets, String exercise);

  /// No description provided for @anFixLiftDays.
  ///
  /// In en, this message translates to:
  /// **'Train {exercise} on {days} a week.'**
  String anFixLiftDays(String exercise, String days);

  /// No description provided for @anFixProgression.
  ///
  /// In en, this message translates to:
  /// **'Set a progression rule, or make later weeks a little harder.'**
  String get anFixProgression;

  /// No description provided for @anFixDeload.
  ///
  /// In en, this message translates to:
  /// **'Plan a lighter week about every {weeks} weeks.'**
  String anFixDeload(String weeks);

  /// No description provided for @anFixLightenDeload.
  ///
  /// In en, this message translates to:
  /// **'In week {week}, cut sets by about a third or stop further from failure.'**
  String anFixLightenDeload(String week);

  /// No description provided for @anFixEffort.
  ///
  /// In en, this message translates to:
  /// **'Set reps in reserve on the main work sets.'**
  String get anFixEffort;

  /// No description provided for @anSectionSessionVolume.
  ///
  /// In en, this message translates to:
  /// **'Sets per muscle'**
  String get anSectionSessionVolume;

  /// No description provided for @anSessionVolumeHint.
  ///
  /// In en, this message translates to:
  /// **'Sets of each muscle in this session. Shaded: up to where more sets in one session add little.'**
  String get anSessionVolumeHint;

  /// No description provided for @anWeeksLegend.
  ///
  /// In en, this message translates to:
  /// **'Pale bars are lighter weeks.'**
  String get anWeeksLegend;

  /// No description provided for @anDrillTitle.
  ///
  /// In en, this message translates to:
  /// **'{muscle}: {sets} a week'**
  String anDrillTitle(String muscle, String sets);

  /// No description provided for @choiceStepperHint.
  ///
  /// In en, this message translates to:
  /// **'Swipe up or down to change'**
  String get choiceStepperHint;

  /// No description provided for @choiceFilter.
  ///
  /// In en, this message translates to:
  /// **'Filter'**
  String get choiceFilter;

  /// No description provided for @choiceFilterLabel.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Filter} one{Filter, 1 on} other{Filter, {count} on}}'**
  String choiceFilterLabel(int count);

  /// No description provided for @choiceShowing.
  ///
  /// In en, this message translates to:
  /// **'Showing'**
  String get choiceShowing;

  /// No description provided for @choiceReset.
  ///
  /// In en, this message translates to:
  /// **'Reset'**
  String get choiceReset;

  /// No description provided for @choicePrevious.
  ///
  /// In en, this message translates to:
  /// **'Previous'**
  String get choicePrevious;

  /// No description provided for @choiceNext.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get choiceNext;

  /// No description provided for @choiceRangeLightest.
  ///
  /// In en, this message translates to:
  /// **'Lightest'**
  String get choiceRangeLightest;

  /// No description provided for @choiceRangeHeaviest.
  ///
  /// In en, this message translates to:
  /// **'Heaviest'**
  String get choiceRangeHeaviest;

  /// No description provided for @choiceRangeStep.
  ///
  /// In en, this message translates to:
  /// **'Steps of'**
  String get choiceRangeStep;

  /// No description provided for @choiceRangeAlsoHas.
  ///
  /// In en, this message translates to:
  /// **'Also has'**
  String get choiceRangeAlsoHas;

  /// No description provided for @choiceRangeAdd.
  ///
  /// In en, this message translates to:
  /// **'Add a weight'**
  String get choiceRangeAdd;

  /// No description provided for @choiceRangeRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove {weight}'**
  String choiceRangeRemove(String weight);

  /// No description provided for @gymWeightsRange.
  ///
  /// In en, this message translates to:
  /// **'Range'**
  String get gymWeightsRange;

  /// No description provided for @gymWeightsPickEach.
  ///
  /// In en, this message translates to:
  /// **'Pick each'**
  String get gymWeightsPickEach;

  /// No description provided for @gymDumbbellPairs.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{1 pair} other{{count} pairs}}'**
  String gymDumbbellPairs(int count);

  /// No description provided for @gymKettlebellCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{1 kettlebell} other{{count} kettlebells}}'**
  String gymKettlebellCount(int count);

  /// No description provided for @gymKettlebellHowMany.
  ///
  /// In en, this message translates to:
  /// **'How many of each'**
  String get gymKettlebellHowMany;

  /// No description provided for @gymWeightTimes.
  ///
  /// In en, this message translates to:
  /// **'×{count}'**
  String gymWeightTimes(int count);

  /// No description provided for @gymWeightCountOf.
  ///
  /// In en, this message translates to:
  /// **'How many of {weight}'**
  String gymWeightCountOf(String weight);

  /// No description provided for @puAvailable.
  ///
  /// In en, this message translates to:
  /// **'Update available'**
  String get puAvailable;

  /// No description provided for @puVersions.
  ///
  /// In en, this message translates to:
  /// **'Version {from} → {to}'**
  String puVersions(String from, String to);

  /// No description provided for @puVersionTo.
  ///
  /// In en, this message translates to:
  /// **'Version {to}'**
  String puVersionTo(String to);

  /// No description provided for @puTitle.
  ///
  /// In en, this message translates to:
  /// **'Update {program}'**
  String puTitle(String program);

  /// No description provided for @puStays.
  ///
  /// In en, this message translates to:
  /// **'Logged workouts, your notes and videos you set stay. Exercises you swapped stay and get the new sets.'**
  String get puStays;

  /// No description provided for @puStaysEdited.
  ///
  /// In en, this message translates to:
  /// **'Your own changes to this plan stay. So do logged workouts, your notes and videos you set. Exercises you swapped stay and get the new sets.'**
  String get puStaysEdited;

  /// No description provided for @puLosesEdits.
  ///
  /// In en, this message translates to:
  /// **'Your copy and the new version cannot be combined. Updating replaces your own changes to the plan. Logged workouts, your notes, videos you set and swaps of exercises that are still in the plan stay.'**
  String get puLosesEdits;

  /// No description provided for @puOwn.
  ///
  /// In en, this message translates to:
  /// **'Not in the new version'**
  String get puOwn;

  /// No description provided for @puOwnHint.
  ///
  /// In en, this message translates to:
  /// **'Ticked exercises stay in your plan.'**
  String get puOwnHint;

  /// No description provided for @puChanges.
  ///
  /// In en, this message translates to:
  /// **'What changes'**
  String get puChanges;

  /// No description provided for @puChangesHint.
  ///
  /// In en, this message translates to:
  /// **'Untick an exercise to leave it as it is.'**
  String get puChangesHint;

  /// No description provided for @puNoChanges.
  ///
  /// In en, this message translates to:
  /// **'No exercise, set or note reads differently.'**
  String get puNoChanges;

  /// No description provided for @puUpdate.
  ///
  /// In en, this message translates to:
  /// **'Update program'**
  String get puUpdate;

  /// No description provided for @puReplace.
  ///
  /// In en, this message translates to:
  /// **'Replace my version'**
  String get puReplace;

  /// No description provided for @puReplaceTitle.
  ///
  /// In en, this message translates to:
  /// **'Replace your version?'**
  String get puReplaceTitle;

  /// No description provided for @puReplaceBody.
  ///
  /// In en, this message translates to:
  /// **'Your own changes to {program} are lost. This cannot be undone.'**
  String puReplaceBody(String program);

  /// No description provided for @puKeep.
  ///
  /// In en, this message translates to:
  /// **'Keep my version'**
  String get puKeep;

  /// No description provided for @puUpdated.
  ///
  /// In en, this message translates to:
  /// **'{program} updated'**
  String puUpdated(String program);

  /// No description provided for @puNotUpdated.
  ///
  /// In en, this message translates to:
  /// **'The plan changed in the meantime. Nothing was updated.'**
  String get puNotUpdated;

  /// No description provided for @puEveryWeek.
  ///
  /// In en, this message translates to:
  /// **'Every week'**
  String get puEveryWeek;

  /// No description provided for @puWeeks.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{Week {weeks}} other{Weeks {weeks}}}'**
  String puWeeks(int count, String weeks);

  /// No description provided for @puFromTo.
  ///
  /// In en, this message translates to:
  /// **'{what} {from} → {to}'**
  String puFromTo(String what, String from, String to);

  /// No description provided for @puWeekCount.
  ///
  /// In en, this message translates to:
  /// **'Weeks'**
  String get puWeekCount;

  /// No description provided for @puPercent.
  ///
  /// In en, this message translates to:
  /// **'% of 1RM'**
  String get puPercent;

  /// No description provided for @puReps.
  ///
  /// In en, this message translates to:
  /// **'Reps'**
  String get puReps;

  /// No description provided for @puWarmups.
  ///
  /// In en, this message translates to:
  /// **'Warm-ups'**
  String get puWarmups;

  /// No description provided for @puRest.
  ///
  /// In en, this message translates to:
  /// **'Rest'**
  String get puRest;

  /// No description provided for @puAdded.
  ///
  /// In en, this message translates to:
  /// **'Added'**
  String get puAdded;

  /// No description provided for @puRemoved.
  ///
  /// In en, this message translates to:
  /// **'Removed'**
  String get puRemoved;

  /// No description provided for @puReplacedBy.
  ///
  /// In en, this message translates to:
  /// **'Replaced by {exercise}'**
  String puReplacedBy(String exercise);

  /// No description provided for @puRestChanged.
  ///
  /// In en, this message translates to:
  /// **'Rest changes'**
  String get puRestChanged;

  /// No description provided for @puWarmupsChanged.
  ///
  /// In en, this message translates to:
  /// **'Warm-up sets change'**
  String get puWarmupsChanged;

  /// No description provided for @puTechniqueChanged.
  ///
  /// In en, this message translates to:
  /// **'Last-set technique changes'**
  String get puTechniqueChanged;

  /// No description provided for @puSubstitutesChanged.
  ///
  /// In en, this message translates to:
  /// **'Substitutions change'**
  String get puSubstitutesChanged;

  /// No description provided for @puOtherChanged.
  ///
  /// In en, this message translates to:
  /// **'Order, superset or logging changes'**
  String get puOtherChanged;

  /// No description provided for @puNotes.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{The note on 1 exercise is reworded.} other{The notes on {count} exercises are reworded.}}'**
  String puNotes(int count);

  /// No description provided for @puVideos.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{The video of 1 exercise changes.} other{The videos of {count} exercises change.}}'**
  String puVideos(int count);

  /// No description provided for @puRenamed.
  ///
  /// In en, this message translates to:
  /// **'{from} is now called {to}.'**
  String puRenamed(String from, String to);

  /// No description provided for @bpWeekPager.
  ///
  /// In en, this message translates to:
  /// **'{unit, select, cycle{Cycle} other{Week}} {week} of {total}'**
  String bpWeekPager(String unit, int week, int total);

  /// No description provided for @chartRange1M.
  ///
  /// In en, this message translates to:
  /// **'1M'**
  String get chartRange1M;

  /// No description provided for @chartRange3M.
  ///
  /// In en, this message translates to:
  /// **'3M'**
  String get chartRange3M;

  /// No description provided for @chartRange6M.
  ///
  /// In en, this message translates to:
  /// **'6M'**
  String get chartRange6M;

  /// No description provided for @chartRange1Y.
  ///
  /// In en, this message translates to:
  /// **'1Y'**
  String get chartRange1Y;

  /// No description provided for @chartRangeAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get chartRangeAll;

  /// No description provided for @bodyChartRangeTooFew.
  ///
  /// In en, this message translates to:
  /// **'Fewer than two weigh-ins in this range. Pick a longer one.'**
  String get bodyChartRangeTooFew;

  /// No description provided for @libFilterShow.
  ///
  /// In en, this message translates to:
  /// **'Show'**
  String get libFilterShow;

  /// No description provided for @libFilterOnlyGym.
  ///
  /// In en, this message translates to:
  /// **'Only what {gym} has'**
  String libFilterOnlyGym(String gym);

  /// No description provided for @libFilterGymHides.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Hides nothing here} one{Hides 1 exercise} other{Hides {count} exercises}}'**
  String libFilterGymHides(int count);

  /// No description provided for @thProgramSpot.
  ///
  /// In en, this message translates to:
  /// **'{program} · {unit, select, cycle{Cycle} other{Week}} {week} · Day {day}'**
  String thProgramSpot(String unit, String program, int week, int day);

  /// No description provided for @thProgramDay.
  ///
  /// In en, this message translates to:
  /// **'{program} · Day {day}'**
  String thProgramDay(String program, int day);

  /// No description provided for @thWeekDay.
  ///
  /// In en, this message translates to:
  /// **'{unit, select, cycle{Cycle} other{Week}} {week} · Day {day}'**
  String thWeekDay(String unit, int week, int day);

  /// No description provided for @thPlannedEyebrow.
  ///
  /// In en, this message translates to:
  /// **'Planned today'**
  String get thPlannedEyebrow;

  /// No description provided for @thAboutMinutes.
  ///
  /// In en, this message translates to:
  /// **'about {minutes} min'**
  String thAboutMinutes(int minutes);

  /// No description provided for @thMoreExercises.
  ///
  /// In en, this message translates to:
  /// **'and {count} more'**
  String thMoreExercises(int count);

  /// No description provided for @thAlsoToday.
  ///
  /// In en, this message translates to:
  /// **'Also today: {what}'**
  String thAlsoToday(String what);

  /// No description provided for @thDoSomethingElse.
  ///
  /// In en, this message translates to:
  /// **'Do something else'**
  String get thDoSomethingElse;

  /// No description provided for @thTrainAnyway.
  ///
  /// In en, this message translates to:
  /// **'Train anyway'**
  String get thTrainAnyway;

  /// No description provided for @thStart.
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get thStart;

  /// No description provided for @thInsteadOf.
  ///
  /// In en, this message translates to:
  /// **'Instead of {name}'**
  String thInsteadOf(String name);

  /// No description provided for @thInsteadOfRest.
  ///
  /// In en, this message translates to:
  /// **'Train on your rest day'**
  String get thInsteadOfRest;

  /// No description provided for @thStaysPlanned.
  ///
  /// In en, this message translates to:
  /// **'{name} stays planned unless you skip it.'**
  String thStaysPlanned(String name);

  /// No description provided for @thOptSmart.
  ///
  /// In en, this message translates to:
  /// **'Smart workout'**
  String get thOptSmart;

  /// No description provided for @thOptSmartBody.
  ///
  /// In en, this message translates to:
  /// **'Made for today from what is fresh'**
  String get thOptSmartBody;

  /// No description provided for @thOptRoutine.
  ///
  /// In en, this message translates to:
  /// **'A routine'**
  String get thOptRoutine;

  /// No description provided for @thOptRoutineNone.
  ///
  /// In en, this message translates to:
  /// **'Create one, or start from a template'**
  String get thOptRoutineNone;

  /// No description provided for @thOptOtherDay.
  ///
  /// In en, this message translates to:
  /// **'Another day of this week'**
  String get thOptOtherDay;

  /// No description provided for @thOptCardio.
  ///
  /// In en, this message translates to:
  /// **'Cardio'**
  String get thOptCardio;

  /// No description provided for @thOptCardioBody.
  ///
  /// In en, this message translates to:
  /// **'Run, ride, row and more'**
  String get thOptCardioBody;

  /// No description provided for @thOptEmpty.
  ///
  /// In en, this message translates to:
  /// **'Empty workout'**
  String get thOptEmpty;

  /// No description provided for @thOptEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Add exercises as you go'**
  String get thOptEmptyBody;

  /// No description provided for @thOptSkip.
  ///
  /// In en, this message translates to:
  /// **'Skip this day'**
  String get thOptSkip;

  /// No description provided for @thAndMore.
  ///
  /// In en, this message translates to:
  /// **'{names} and {count} more'**
  String thAndMore(String names, int count);

  /// No description provided for @thInProgress.
  ///
  /// In en, this message translates to:
  /// **'In progress'**
  String get thInProgress;

  /// No description provided for @thExercisesOf.
  ///
  /// In en, this message translates to:
  /// **'{done} of {total} exercises'**
  String thExercisesOf(int done, int total);

  /// No description provided for @thSetsOf.
  ///
  /// In en, this message translates to:
  /// **'{done} of {total} sets'**
  String thSetsOf(int done, int total);

  /// No description provided for @thNext.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get thNext;

  /// No description provided for @thElapsed.
  ///
  /// In en, this message translates to:
  /// **'{minutes} min'**
  String thElapsed(int minutes);

  /// No description provided for @thEndWorkout.
  ///
  /// In en, this message translates to:
  /// **'End workout'**
  String get thEndWorkout;

  /// No description provided for @thEndTitle.
  ///
  /// In en, this message translates to:
  /// **'End this workout?'**
  String get thEndTitle;

  /// No description provided for @thEndBody.
  ///
  /// In en, this message translates to:
  /// **'What you logged is kept. You can still edit it from the summary.'**
  String get thEndBody;

  /// No description provided for @thEndConfirm.
  ///
  /// In en, this message translates to:
  /// **'End workout'**
  String get thEndConfirm;

  /// No description provided for @dsDoneToday.
  ///
  /// In en, this message translates to:
  /// **'Done today'**
  String get dsDoneToday;

  /// No description provided for @dsTotal.
  ///
  /// In en, this message translates to:
  /// **'Total: {facts}'**
  String dsTotal(String facts);

  /// No description provided for @dsSessions.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{1 session} other{{count} sessions}}'**
  String dsSessions(int count);

  /// No description provided for @dsRecords.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{1 record} other{{count} records}}: {names}'**
  String dsRecords(int count, String names);

  /// No description provided for @thUpNext.
  ///
  /// In en, this message translates to:
  /// **'Up next · {when}'**
  String thUpNext(String when);

  /// No description provided for @thRestEyebrow.
  ///
  /// In en, this message translates to:
  /// **'Rest day'**
  String get thRestEyebrow;

  /// No description provided for @thRestTitle.
  ///
  /// In en, this message translates to:
  /// **'Recover and come back stronger'**
  String get thRestTitle;

  /// No description provided for @thRestBody.
  ///
  /// In en, this message translates to:
  /// **'Recovery is part of training. Sleep and a walk help more than an extra session.'**
  String get thRestBody;

  /// No description provided for @thPartLegs.
  ///
  /// In en, this message translates to:
  /// **'Legs'**
  String get thPartLegs;

  /// No description provided for @thPartPush.
  ///
  /// In en, this message translates to:
  /// **'Chest, shoulders, triceps'**
  String get thPartPush;

  /// No description provided for @thPartPull.
  ///
  /// In en, this message translates to:
  /// **'Back and biceps'**
  String get thPartPull;

  /// No description provided for @thReadyFresh.
  ///
  /// In en, this message translates to:
  /// **'fresh'**
  String get thReadyFresh;

  /// No description provided for @thReadyAlmost.
  ///
  /// In en, this message translates to:
  /// **'almost fresh'**
  String get thReadyAlmost;

  /// No description provided for @thReadyToday.
  ///
  /// In en, this message translates to:
  /// **'ready later today'**
  String get thReadyToday;

  /// No description provided for @thReadyTomorrow.
  ///
  /// In en, this message translates to:
  /// **'ready tomorrow'**
  String get thReadyTomorrow;

  /// No description provided for @thReadyOn.
  ///
  /// In en, this message translates to:
  /// **'ready {weekday}'**
  String thReadyOn(String weekday);

  /// No description provided for @thNothingEyebrow.
  ///
  /// In en, this message translates to:
  /// **'Nothing planned today'**
  String get thNothingEyebrow;

  /// No description provided for @thNothingTitle.
  ///
  /// In en, this message translates to:
  /// **'Train if you feel like it'**
  String get thNothingTitle;

  /// No description provided for @thStartSmart.
  ///
  /// In en, this message translates to:
  /// **'Start Smart workout'**
  String get thStartSmart;

  /// No description provided for @thSmartAbout.
  ///
  /// In en, this message translates to:
  /// **'{title} · about {minutes} min'**
  String thSmartAbout(String title, int minutes);

  /// No description provided for @thRoutinesTitle.
  ///
  /// In en, this message translates to:
  /// **'Or one of your routines'**
  String get thRoutinesTitle;

  /// No description provided for @thAllRoutines.
  ///
  /// In en, this message translates to:
  /// **'All {count}'**
  String thAllRoutines(int count);

  /// No description provided for @thStartEmpty.
  ///
  /// In en, this message translates to:
  /// **'Start an empty workout'**
  String get thStartEmpty;

  /// No description provided for @thWelcome.
  ///
  /// In en, this message translates to:
  /// **'Welcome'**
  String get thWelcome;

  /// No description provided for @thFirstTitle.
  ///
  /// In en, this message translates to:
  /// **'Let\'s get your first workout in'**
  String get thFirstTitle;

  /// No description provided for @thFirstBody.
  ///
  /// In en, this message translates to:
  /// **'Pick a ready-made program and Today will show what to train each day.'**
  String get thFirstBody;

  /// No description provided for @thPickProgram.
  ///
  /// In en, this message translates to:
  /// **'Pick a program'**
  String get thPickProgram;

  /// The tally of a program on a cycle that is not seven days long, in place of the lifting days of the week.
  ///
  /// In en, this message translates to:
  /// **'{planned, plural, one{{done} of 1 workout this cycle} other{{done} of {planned} workouts this cycle}}'**
  String thCycleWorkouts(int done, int planned);

  /// No description provided for @thLiftingDays.
  ///
  /// In en, this message translates to:
  /// **'{done} of {planned} lifting days'**
  String thLiftingDays(int done, int planned);

  /// No description provided for @thLiftingDone.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{1 lifting day} other{{count} lifting days}}'**
  String thLiftingDone(int count);

  /// No description provided for @thCardioOf.
  ///
  /// In en, this message translates to:
  /// **'{done} of {target} min cardio'**
  String thCardioOf(int done, int target);

  /// No description provided for @thCardioMinutes.
  ///
  /// In en, this message translates to:
  /// **'{minutes} min cardio'**
  String thCardioMinutes(int minutes);

  /// No description provided for @thLegsRecovering.
  ///
  /// In en, this message translates to:
  /// **'Legs recovering'**
  String get thLegsRecovering;

  /// No description provided for @thLegsFresh.
  ///
  /// In en, this message translates to:
  /// **'Legs fresh'**
  String get thLegsFresh;

  /// No description provided for @thUpperRecovering.
  ///
  /// In en, this message translates to:
  /// **'Upper body recovering'**
  String get thUpperRecovering;

  /// No description provided for @thUpperFresh.
  ///
  /// In en, this message translates to:
  /// **'Upper body fresh'**
  String get thUpperFresh;

  /// No description provided for @thStripDay.
  ///
  /// In en, this message translates to:
  /// **'{day}: {state}'**
  String thStripDay(String day, String state);

  /// No description provided for @thStripTrained.
  ///
  /// In en, this message translates to:
  /// **'trained'**
  String get thStripTrained;

  /// No description provided for @thStripLifting.
  ///
  /// In en, this message translates to:
  /// **'lifting planned'**
  String get thStripLifting;

  /// No description provided for @thStripCardio.
  ///
  /// In en, this message translates to:
  /// **'cardio planned'**
  String get thStripCardio;

  /// No description provided for @thStripFree.
  ///
  /// In en, this message translates to:
  /// **'nothing planned'**
  String get thStripFree;

  /// No description provided for @cardioYourWeek.
  ///
  /// In en, this message translates to:
  /// **'Your week'**
  String get cardioYourWeek;

  /// No description provided for @cardioWeeklyTarget.
  ///
  /// In en, this message translates to:
  /// **'Weekly target'**
  String get cardioWeeklyTarget;

  /// No description provided for @cardioTargetNone.
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get cardioTargetNone;

  /// No description provided for @cardioNoCardioPlanned.
  ///
  /// In en, this message translates to:
  /// **'No cardio planned for you'**
  String get cardioNoCardioPlanned;

  /// No description provided for @cardioAfterLifting.
  ///
  /// In en, this message translates to:
  /// **'After lifting'**
  String get cardioAfterLifting;

  /// No description provided for @cardioAfterLiftingHint.
  ///
  /// In en, this message translates to:
  /// **'A short easy block to end a lifting day'**
  String get cardioAfterLiftingHint;

  /// No description provided for @cardioStandalone.
  ///
  /// In en, this message translates to:
  /// **'Standalone sessions'**
  String get cardioStandalone;

  /// No description provided for @cardioStandaloneHint.
  ///
  /// In en, this message translates to:
  /// **'On days without lifting'**
  String get cardioStandaloneHint;

  /// No description provided for @cardioShapeLength.
  ///
  /// In en, this message translates to:
  /// **'Length'**
  String get cardioShapeLength;

  /// No description provided for @cardioShapeActivity.
  ///
  /// In en, this message translates to:
  /// **'Activity'**
  String get cardioShapeActivity;

  /// No description provided for @cardioSettingsRowSubtitle.
  ///
  /// In en, this message translates to:
  /// **'{minutes} min a week · {shapes}'**
  String cardioSettingsRowSubtitle(int minutes, String shapes);

  /// No description provided for @cardioShapesBoth.
  ///
  /// In en, this message translates to:
  /// **'after lifting + standalone'**
  String get cardioShapesBoth;

  /// No description provided for @cardioShapesAfter.
  ///
  /// In en, this message translates to:
  /// **'after lifting'**
  String get cardioShapesAfter;

  /// No description provided for @cardioShapesStandalone.
  ///
  /// In en, this message translates to:
  /// **'standalone'**
  String get cardioShapesStandalone;

  /// No description provided for @cardioSettingsRowNone.
  ///
  /// In en, this message translates to:
  /// **'No cardio planned'**
  String get cardioSettingsRowNone;

  /// No description provided for @wpReasonAfterLifting.
  ///
  /// In en, this message translates to:
  /// **'An easy cool-down after lifting: you are already warm, so no warm-up.'**
  String get wpReasonAfterLifting;

  /// No description provided for @cardioWhyAfterLifting.
  ///
  /// In en, this message translates to:
  /// **'A short easy block after today\'s lifting: no warm-up, straight into zone 2.'**
  String get cardioWhyAfterLifting;

  /// No description provided for @wpPlusCardio.
  ///
  /// In en, this message translates to:
  /// **'+ {minutes} min cardio'**
  String wpPlusCardio(int minutes);

  /// No description provided for @daWhyAfterLifting.
  ///
  /// In en, this message translates to:
  /// **'Your easy block after lifting is still to do.'**
  String get daWhyAfterLifting;

  /// No description provided for @gymWeightBands.
  ///
  /// In en, this message translates to:
  /// **'Resistance bands'**
  String get gymWeightBands;

  /// No description provided for @gymBandsUnlisted.
  ///
  /// In en, this message translates to:
  /// **'Not listed · any colour'**
  String get gymBandsUnlisted;

  /// No description provided for @gymBandsSummary.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{1 band} other{{count} bands}} · {from} to {to}'**
  String gymBandsSummary(int count, String from, String to);

  /// No description provided for @gymBandsHint.
  ///
  /// In en, this message translates to:
  /// **'Lightest first. Drag to reorder: this order is the ladder from easiest to hardest.'**
  String get gymBandsHint;

  /// No description provided for @gymBandsEmpty.
  ///
  /// In en, this message translates to:
  /// **'No bands listed. Sets pick from plain colours until you list yours.'**
  String get gymBandsEmpty;

  /// No description provided for @gymBandsStartPower.
  ///
  /// In en, this message translates to:
  /// **'Power bands'**
  String get gymBandsStartPower;

  /// No description provided for @gymBandsStartMini.
  ///
  /// In en, this message translates to:
  /// **'Mini bands'**
  String get gymBandsStartMini;

  /// No description provided for @gymBandsStartFrom.
  ///
  /// In en, this message translates to:
  /// **'Start from a common set'**
  String get gymBandsStartFrom;

  /// No description provided for @gymBandAdd.
  ///
  /// In en, this message translates to:
  /// **'Add a band'**
  String get gymBandAdd;

  /// No description provided for @gymBandsSort.
  ///
  /// In en, this message translates to:
  /// **'Sort by resistance'**
  String get gymBandsSort;

  /// No description provided for @gymBandsClear.
  ///
  /// In en, this message translates to:
  /// **'Clear the list'**
  String get gymBandsClear;

  /// No description provided for @gymBandEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit {band}'**
  String gymBandEdit(String band);

  /// No description provided for @gymBandColour.
  ///
  /// In en, this message translates to:
  /// **'Colour'**
  String get gymBandColour;

  /// No description provided for @gymBandName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get gymBandName;

  /// No description provided for @gymBandNameHint.
  ///
  /// In en, this message translates to:
  /// **'Optional, e.g. Light or 41 mm'**
  String get gymBandNameHint;

  /// No description provided for @gymBandResistance.
  ///
  /// In en, this message translates to:
  /// **'Resistance ({unit})'**
  String gymBandResistance(String unit);

  /// No description provided for @gymBandResistanceHint.
  ///
  /// In en, this message translates to:
  /// **'Optional. Bands are sold as a range; one value is fine.'**
  String get gymBandResistanceHint;

  /// No description provided for @gymBandFrom.
  ///
  /// In en, this message translates to:
  /// **'From'**
  String get gymBandFrom;

  /// No description provided for @gymBandTo.
  ///
  /// In en, this message translates to:
  /// **'To'**
  String get gymBandTo;

  /// No description provided for @gymBandCount.
  ///
  /// In en, this message translates to:
  /// **'How many'**
  String get gymBandCount;

  /// No description provided for @gymBandRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove band'**
  String get gymBandRemove;

  /// No description provided for @gymBandRange.
  ///
  /// In en, this message translates to:
  /// **'{from}–{to}'**
  String gymBandRange(String from, String to);

  /// No description provided for @choiceGymBands.
  ///
  /// In en, this message translates to:
  /// **'This gym\'s bands'**
  String get choiceGymBands;

  /// No description provided for @choiceGymBandsAssist.
  ///
  /// In en, this message translates to:
  /// **'Gym\'s bands, assisting'**
  String get choiceGymBandsAssist;

  /// No description provided for @choiceGymBandsResist.
  ///
  /// In en, this message translates to:
  /// **'Gym\'s bands as the load'**
  String get choiceGymBandsResist;

  /// No description provided for @choiceGymBandsHelp.
  ///
  /// In en, this message translates to:
  /// **'Each set picks one of the bands of the gym you train at, lightest to heaviest. A gym without listed bands offers plain colours.'**
  String get choiceGymBandsHelp;

  /// No description provided for @bandRoleTitle.
  ///
  /// In en, this message translates to:
  /// **'The band'**
  String get bandRoleTitle;

  /// No description provided for @bandRoleAssists.
  ///
  /// In en, this message translates to:
  /// **'Assists'**
  String get bandRoleAssists;

  /// No description provided for @bandRoleResists.
  ///
  /// In en, this message translates to:
  /// **'Is the load'**
  String get bandRoleResists;

  /// No description provided for @bandRoleAssistsHelp.
  ///
  /// In en, this message translates to:
  /// **'A lighter band is harder; no band is hardest.'**
  String get bandRoleAssistsHelp;

  /// No description provided for @bandRoleResistsHelp.
  ///
  /// In en, this message translates to:
  /// **'A heavier band is harder. One band per set.'**
  String get bandRoleResistsHelp;

  /// No description provided for @bandTarget.
  ///
  /// In en, this message translates to:
  /// **'Target band'**
  String get bandTarget;

  /// No description provided for @bandTargetNone.
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get bandTargetNone;

  /// No description provided for @bandTargetSummary.
  ///
  /// In en, this message translates to:
  /// **'{band} band'**
  String bandTargetSummary(String band);

  /// No description provided for @choiceUseOwnList.
  ///
  /// In en, this message translates to:
  /// **'Use an own list instead'**
  String get choiceUseOwnList;

  /// No description provided for @bandEstimatedLoad.
  ///
  /// In en, this message translates to:
  /// **'≈ {weight} estimated'**
  String bandEstimatedLoad(String weight);

  /// No description provided for @cardioPhaseHaptics.
  ///
  /// In en, this message translates to:
  /// **'Vibrate on phase change'**
  String get cardioPhaseHaptics;

  /// No description provided for @cardioPhaseHapticsHint.
  ///
  /// In en, this message translates to:
  /// **'A strong pattern on the phone and Apple Watch when a cardio session moves to its next phase.'**
  String get cardioPhaseHapticsHint;

  /// No description provided for @cardioPhaseCues.
  ///
  /// In en, this message translates to:
  /// **'Show and sound phase changes'**
  String get cardioPhaseCues;

  /// No description provided for @cardioPhaseCuesHint.
  ///
  /// In en, this message translates to:
  /// **'A 3-second countdown and a full-screen banner, with the rest timer\'s sound.'**
  String get cardioPhaseCuesHint;

  /// No description provided for @cardioPhaseOf.
  ///
  /// In en, this message translates to:
  /// **'Phase {phase} of {phases}'**
  String cardioPhaseOf(int phase, int phases);

  /// No description provided for @cardioRoundOf.
  ///
  /// In en, this message translates to:
  /// **'Round {round} of {rounds}'**
  String cardioRoundOf(int round, int rounds);

  /// No description provided for @cardioPhaseLeft.
  ///
  /// In en, this message translates to:
  /// **'left'**
  String get cardioPhaseLeft;

  /// No description provided for @cardioPhaseThen.
  ///
  /// In en, this message translates to:
  /// **'Then {phase}'**
  String cardioPhaseThen(String phase);

  /// No description provided for @cardioPhaseLast.
  ///
  /// In en, this message translates to:
  /// **'Last phase'**
  String get cardioPhaseLast;

  /// No description provided for @cardioPhaseByHand.
  ///
  /// In en, this message translates to:
  /// **'Tap Next when done'**
  String get cardioPhaseByHand;

  /// No description provided for @cardioPhaseRestart.
  ///
  /// In en, this message translates to:
  /// **'Restart phase'**
  String get cardioPhaseRestart;

  /// No description provided for @cardioPhaseRestarted.
  ///
  /// In en, this message translates to:
  /// **'Phase restarted'**
  String get cardioPhaseRestarted;

  /// No description provided for @cardioPhaseTimeline.
  ///
  /// In en, this message translates to:
  /// **'Session'**
  String get cardioPhaseTimeline;

  /// No description provided for @cardioPhaseToGo.
  ///
  /// In en, this message translates to:
  /// **'{time} to go'**
  String cardioPhaseToGo(String time);

  /// No description provided for @cardioPhaseNow.
  ///
  /// In en, this message translates to:
  /// **'Now'**
  String get cardioPhaseNow;

  /// No description provided for @cardioPhaseStartsIn.
  ///
  /// In en, this message translates to:
  /// **'{phase} in'**
  String cardioPhaseStartsIn(String phase);

  /// No description provided for @cardioPhaseStarted.
  ///
  /// In en, this message translates to:
  /// **'Now: {phase}'**
  String cardioPhaseStarted(String phase);

  /// No description provided for @cardioLiveFullScreen.
  ///
  /// In en, this message translates to:
  /// **'Full screen'**
  String get cardioLiveFullScreen;

  /// No description provided for @cardioLiveFullScreenHint.
  ///
  /// In en, this message translates to:
  /// **'Time, distance and heart rate are saved on the next set when you finish.'**
  String get cardioLiveFullScreenHint;

  /// No description provided for @devicesHeartFrom.
  ///
  /// In en, this message translates to:
  /// **'Heart rate from'**
  String get devicesHeartFrom;

  /// No description provided for @devicesHeartUsing.
  ///
  /// In en, this message translates to:
  /// **'Using {device}'**
  String devicesHeartUsing(String device);

  /// No description provided for @devicesHeartFallback.
  ///
  /// In en, this message translates to:
  /// **'{primary} is not sending · using {device}'**
  String devicesHeartFallback(String primary, String device);

  /// No description provided for @devicesHeartNone.
  ///
  /// In en, this message translates to:
  /// **'No heart rate coming in'**
  String get devicesHeartNone;

  /// No description provided for @devicesHeartInUse.
  ///
  /// In en, this message translates to:
  /// **'Heart rate in use'**
  String get devicesHeartInUse;

  /// No description provided for @tabWellness.
  ///
  /// In en, this message translates to:
  /// **'Wellness'**
  String get tabWellness;

  /// No description provided for @profileExercisesHint.
  ///
  /// In en, this message translates to:
  /// **'Library, your own exercises, videos'**
  String get profileExercisesHint;

  /// No description provided for @wlRowOff.
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get wlRowOff;

  /// No description provided for @wlRowOn.
  ///
  /// In en, this message translates to:
  /// **'On'**
  String get wlRowOn;

  /// No description provided for @wlRowOnWith.
  ///
  /// In en, this message translates to:
  /// **'On · {store}'**
  String wlRowOnWith(String store);

  /// No description provided for @wlPageOn.
  ///
  /// In en, this message translates to:
  /// **'All of it in one place'**
  String get wlPageOn;

  /// No description provided for @wlPageOff.
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get wlPageOff;

  /// No description provided for @wlMasterOnHint.
  ///
  /// In en, this message translates to:
  /// **'Readiness, sleep and soreness on Today, and the Wellness tab'**
  String get wlMasterOnHint;

  /// No description provided for @wlMasterOffHint.
  ///
  /// In en, this message translates to:
  /// **'Off: no card on Today and no Wellness tab'**
  String get wlMasterOffHint;

  /// No description provided for @wlGroupConnections.
  ///
  /// In en, this message translates to:
  /// **'Connections'**
  String get wlGroupConnections;

  /// No description provided for @wlGroupToday.
  ///
  /// In en, this message translates to:
  /// **'On Today'**
  String get wlGroupToday;

  /// No description provided for @wlGroupTab.
  ///
  /// In en, this message translates to:
  /// **'On the Wellness tab'**
  String get wlGroupTab;

  /// No description provided for @wlGroupSleep.
  ///
  /// In en, this message translates to:
  /// **'Sleep'**
  String get wlGroupSleep;

  /// No description provided for @wlGroupData.
  ///
  /// In en, this message translates to:
  /// **'Data'**
  String get wlGroupData;

  /// No description provided for @wlSyncHint.
  ///
  /// In en, this message translates to:
  /// **'Writes workouts and body weight; reads sleep and heart data'**
  String get wlSyncHint;

  /// No description provided for @wlSyncHintOff.
  ///
  /// In en, this message translates to:
  /// **'Still writes your workouts and body weight'**
  String get wlSyncHintOff;

  /// No description provided for @wlAllowAction.
  ///
  /// In en, this message translates to:
  /// **'Allow'**
  String get wlAllowAction;

  /// No description provided for @wlSoreness.
  ///
  /// In en, this message translates to:
  /// **'Soreness'**
  String get wlSoreness;

  /// No description provided for @wlSorenessHint.
  ///
  /// In en, this message translates to:
  /// **'Muscles still recovering'**
  String get wlSorenessHint;

  /// No description provided for @wlScores.
  ///
  /// In en, this message translates to:
  /// **'Readiness and Sleep scores'**
  String get wlScores;

  /// No description provided for @wlScoresHint.
  ///
  /// In en, this message translates to:
  /// **'Off hides both, on Today too'**
  String get wlScoresHint;

  /// No description provided for @wlTrainingLoad.
  ///
  /// In en, this message translates to:
  /// **'Training load'**
  String get wlTrainingLoad;

  /// No description provided for @wlTrainingLoadHint.
  ///
  /// In en, this message translates to:
  /// **'The Strain dial and the load card'**
  String get wlTrainingLoadHint;

  /// No description provided for @wlShownWithActivity.
  ///
  /// In en, this message translates to:
  /// **'Shown when you have logged or imported activity'**
  String get wlShownWithActivity;

  /// No description provided for @wlMuscleRecovery.
  ///
  /// In en, this message translates to:
  /// **'Muscle recovery'**
  String get wlMuscleRecovery;

  /// No description provided for @wlBiomarkers.
  ///
  /// In en, this message translates to:
  /// **'Biomarkers'**
  String get wlBiomarkers;

  /// No description provided for @wlBodyWeightOnly.
  ///
  /// In en, this message translates to:
  /// **'Body weight only, without a watch'**
  String get wlBodyWeightOnly;

  /// No description provided for @wlNeedsWatch.
  ///
  /// In en, this message translates to:
  /// **'Needs a watch'**
  String get wlNeedsWatch;

  /// No description provided for @wlSleepGoal.
  ///
  /// In en, this message translates to:
  /// **'Sleep goal'**
  String get wlSleepGoal;

  /// No description provided for @wlSleepGoalBody.
  ///
  /// In en, this message translates to:
  /// **'How much sleep you aim for on an ordinary night. Training and sleep debt add to it.'**
  String get wlSleepGoalBody;

  /// No description provided for @wlSleepGoalSteps.
  ///
  /// In en, this message translates to:
  /// **'15 min steps · 6 h to 10 h'**
  String get wlSleepGoalSteps;

  /// No description provided for @wlHours.
  ///
  /// In en, this message translates to:
  /// **'{hours} h'**
  String wlHours(int hours);

  /// No description provided for @wlHoursMinutes.
  ///
  /// In en, this message translates to:
  /// **'{hours} h {minutes}'**
  String wlHoursMinutes(int hours, String minutes);

  /// No description provided for @wlDuration.
  ///
  /// In en, this message translates to:
  /// **'{hours} h {minutes} min'**
  String wlDuration(int hours, String minutes);

  /// No description provided for @wlMinutes.
  ///
  /// In en, this message translates to:
  /// **'{minutes} min'**
  String wlMinutes(int minutes);

  /// No description provided for @wlDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get wlDone;

  /// No description provided for @wlReadiness.
  ///
  /// In en, this message translates to:
  /// **'Readiness'**
  String get wlReadiness;

  /// No description provided for @wlSleep.
  ///
  /// In en, this message translates to:
  /// **'Sleep'**
  String get wlSleep;

  /// No description provided for @wlStrain.
  ///
  /// In en, this message translates to:
  /// **'Strain'**
  String get wlStrain;

  /// No description provided for @wlNoData.
  ///
  /// In en, this message translates to:
  /// **'No data'**
  String get wlNoData;

  /// No description provided for @wlNeedsAccess.
  ///
  /// In en, this message translates to:
  /// **'Needs access'**
  String get wlNeedsAccess;

  /// No description provided for @wlLearning.
  ///
  /// In en, this message translates to:
  /// **'Learning'**
  String get wlLearning;

  /// No description provided for @wlNotScored.
  ///
  /// In en, this message translates to:
  /// **'Not scored yet'**
  String get wlNotScored;

  /// No description provided for @wlAsleep.
  ///
  /// In en, this message translates to:
  /// **'Asleep {time}'**
  String wlAsleep(String time);

  /// No description provided for @wlLearningCount.
  ///
  /// In en, this message translates to:
  /// **'{nights}/{total}'**
  String wlLearningCount(int nights, int total);

  /// No description provided for @wlNoSleepLastNight.
  ///
  /// In en, this message translates to:
  /// **'No sleep data for last night'**
  String get wlNoSleepLastNight;

  /// No description provided for @wlNoSleepThatNight.
  ///
  /// In en, this message translates to:
  /// **'No sleep data for that night'**
  String get wlNoSleepThatNight;

  /// No description provided for @wlLearningOf.
  ///
  /// In en, this message translates to:
  /// **'Learning your normal: {nights} of {total} nights'**
  String wlLearningOf(int nights, int total);

  /// No description provided for @wlStrainPoints.
  ///
  /// In en, this message translates to:
  /// **'{points, plural, =1{1 load point} other{{points} load points}}'**
  String wlStrainPoints(int points);

  /// No description provided for @wlStrainSub.
  ///
  /// In en, this message translates to:
  /// **'{points, plural, =1{1 point} other{{points} points}}'**
  String wlStrainSub(int points);

  /// No description provided for @wlNothingYet.
  ///
  /// In en, this message translates to:
  /// **'Nothing yet today'**
  String get wlNothingYet;

  /// No description provided for @wlRestDay.
  ///
  /// In en, this message translates to:
  /// **'A rest day'**
  String get wlRestDay;

  /// No description provided for @wlAddTitle.
  ///
  /// In en, this message translates to:
  /// **'Add Sleep and Readiness'**
  String get wlAddTitle;

  /// No description provided for @wlAddBody.
  ///
  /// In en, this message translates to:
  /// **'A Readiness and a Sleep score each morning, and a lighter session offered on a low day.'**
  String get wlAddBody;

  /// No description provided for @wlConnect.
  ///
  /// In en, this message translates to:
  /// **'Connect {store}'**
  String wlConnect(String store);

  /// No description provided for @wlConnectNote.
  ///
  /// In en, this message translates to:
  /// **'Read only. Goes to your account only if you turn that on.'**
  String get wlConnectNote;

  /// No description provided for @wlNewTitle.
  ///
  /// In en, this message translates to:
  /// **'New: Sleep and Readiness'**
  String get wlNewTitle;

  /// No description provided for @wlNewBody.
  ///
  /// In en, this message translates to:
  /// **'Your workouts already sync with {store}. Allow sleep and heart data and Sore Today scores your night and your morning.'**
  String wlNewBody(String store);

  /// No description provided for @wlStatusCalibrating.
  ///
  /// In en, this message translates to:
  /// **'Calibrating'**
  String get wlStatusCalibrating;

  /// No description provided for @wlStatusBelow.
  ///
  /// In en, this message translates to:
  /// **'Below usual'**
  String get wlStatusBelow;

  /// No description provided for @wlStatusSteady.
  ///
  /// In en, this message translates to:
  /// **'Steady'**
  String get wlStatusSteady;

  /// No description provided for @wlStatusBuilding.
  ///
  /// In en, this message translates to:
  /// **'Building'**
  String get wlStatusBuilding;

  /// No description provided for @wlStatusPushing.
  ///
  /// In en, this message translates to:
  /// **'Pushing'**
  String get wlStatusPushing;

  /// No description provided for @wlStatusOverreaching.
  ///
  /// In en, this message translates to:
  /// **'Overreaching'**
  String get wlStatusOverreaching;

  /// No description provided for @wlLineCalibrating.
  ///
  /// In en, this message translates to:
  /// **'Learning your usual week: it takes 4 weeks and 8 training days.'**
  String get wlLineCalibrating;

  /// No description provided for @wlLineBelow.
  ///
  /// In en, this message translates to:
  /// **'Less than your usual week.'**
  String get wlLineBelow;

  /// No description provided for @wlLineSteady.
  ///
  /// In en, this message translates to:
  /// **'Holding your level.'**
  String get wlLineSteady;

  /// No description provided for @wlLineBuilding.
  ///
  /// In en, this message translates to:
  /// **'A little more than usual: where progress comes from.'**
  String get wlLineBuilding;

  /// No description provided for @wlLinePushing.
  ///
  /// In en, this message translates to:
  /// **'A big week; watch your sleep and Readiness.'**
  String get wlLinePushing;

  /// No description provided for @wlLineOverreaching.
  ///
  /// In en, this message translates to:
  /// **'Far above your usual week.'**
  String get wlLineOverreaching;

  /// No description provided for @wlLoadWeek.
  ///
  /// In en, this message translates to:
  /// **'{points, plural, =1{1 point in 7 days · ×{ratio} your usual week} other{{points} points in 7 days · ×{ratio} your usual week}}'**
  String wlLoadWeek(int points, String ratio);

  /// No description provided for @wlLoadWeekPlain.
  ///
  /// In en, this message translates to:
  /// **'{points, plural, =1{1 point in 7 days} other{{points} points in 7 days}}'**
  String wlLoadWeekPlain(int points);

  /// No description provided for @wlUsualMark.
  ///
  /// In en, this message translates to:
  /// **'usual {points}'**
  String wlUsualMark(int points);

  /// No description provided for @wlLiftingPoints.
  ///
  /// In en, this message translates to:
  /// **'Lifting {points}'**
  String wlLiftingPoints(int points);

  /// No description provided for @wlCardioPoints.
  ///
  /// In en, this message translates to:
  /// **'Cardio {points}'**
  String wlCardioPoints(int points);

  /// No description provided for @wlLastNight.
  ///
  /// In en, this message translates to:
  /// **'Last night {from} – {to}'**
  String wlLastNight(String from, String to);

  /// No description provided for @wlHrv.
  ///
  /// In en, this message translates to:
  /// **'HRV'**
  String get wlHrv;

  /// No description provided for @wlNightHr.
  ///
  /// In en, this message translates to:
  /// **'Night heart rate'**
  String get wlNightHr;

  /// No description provided for @wlBreathing.
  ///
  /// In en, this message translates to:
  /// **'Breathing'**
  String get wlBreathing;

  /// No description provided for @wlSpo2.
  ///
  /// In en, this message translates to:
  /// **'SpO₂'**
  String get wlSpo2;

  /// No description provided for @wlTemperature.
  ///
  /// In en, this message translates to:
  /// **'Temperature'**
  String get wlTemperature;

  /// No description provided for @wlTimeAsleep.
  ///
  /// In en, this message translates to:
  /// **'Time asleep'**
  String get wlTimeAsleep;

  /// No description provided for @wlBodyWeight.
  ///
  /// In en, this message translates to:
  /// **'Body weight'**
  String get wlBodyWeight;

  /// No description provided for @wlVo2max.
  ///
  /// In en, this message translates to:
  /// **'VO₂ max'**
  String get wlVo2max;

  /// No description provided for @wlSteps.
  ///
  /// In en, this message translates to:
  /// **'Steps'**
  String get wlSteps;

  /// No description provided for @wlActiveEnergy.
  ///
  /// In en, this message translates to:
  /// **'Active energy'**
  String get wlActiveEnergy;

  /// No description provided for @wlTyped.
  ///
  /// In en, this message translates to:
  /// **'typed'**
  String get wlTyped;

  /// No description provided for @wlStrainLoadTitle.
  ///
  /// In en, this message translates to:
  /// **'Strain and load'**
  String get wlStrainLoadTitle;

  /// No description provided for @wlScaleLine.
  ///
  /// In en, this message translates to:
  /// **'Your usual training day is {points} points, so a day like it reads as {reads}.'**
  String wlScaleLine(int points, int reads);

  /// No description provided for @wlScaleDefault.
  ///
  /// In en, this message translates to:
  /// **'Until there are 6 training days in 6 weeks, Strain uses a scale of 75: a day of 75 points reads as 63.'**
  String get wlScaleDefault;

  /// No description provided for @wlStrainInfo.
  ///
  /// In en, this message translates to:
  /// **'Strain is the day\'s training in load points: 3 for each working set, 1.5 for an easy one, and each cardio minute by its heart-rate zone. It is scaled to your own usual training day, so for most lifters a day like it reads as about 60.'**
  String get wlStrainInfo;

  /// No description provided for @wlLoadInfo.
  ///
  /// In en, this message translates to:
  /// **'Training load is the last 7 days of load points against your usual week, the last 6 weeks ÷ 6. It describes the week; it does not predict anything.'**
  String get wlLoadInfo;

  /// No description provided for @wlSessions.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get wlSessions;

  /// No description provided for @wlHardSets.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 hard set × 3} other{{count} hard sets × 3}}'**
  String wlHardSets(int count);

  /// No description provided for @wlEasySets.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 easy set × 1.5} other{{count} easy sets × 1.5}}'**
  String wlEasySets(int count);

  /// No description provided for @wlZoneMinutes.
  ///
  /// In en, this message translates to:
  /// **'{minutes} min in zone {zone} × {weight}'**
  String wlZoneMinutes(int minutes, int zone, String weight);

  /// No description provided for @wlCardioMinutes.
  ///
  /// In en, this message translates to:
  /// **'{minutes} min × {weight}'**
  String wlCardioMinutes(int minutes, String weight);

  /// No description provided for @wlLoadPoints.
  ///
  /// In en, this message translates to:
  /// **'Load points'**
  String get wlLoadPoints;

  /// No description provided for @wlTotalPoints.
  ///
  /// In en, this message translates to:
  /// **'= {points}'**
  String wlTotalPoints(int points);

  /// No description provided for @wlNoTraining.
  ///
  /// In en, this message translates to:
  /// **'No training this day.'**
  String get wlNoTraining;

  /// No description provided for @wlLoadAgainst.
  ///
  /// In en, this message translates to:
  /// **'{points, plural, =1{1 point in the last 7 days against a usual week of {usual}.} other{{points} points in the last 7 days against a usual week of {usual}.}}'**
  String wlLoadAgainst(int points, int usual);

  /// No description provided for @wlSixWeeks.
  ///
  /// In en, this message translates to:
  /// **'6 weeks'**
  String get wlSixWeeks;

  /// No description provided for @wlBlocks.
  ///
  /// In en, this message translates to:
  /// **'7-day blocks'**
  String get wlBlocks;

  /// No description provided for @wlUsualWeek.
  ///
  /// In en, this message translates to:
  /// **'Usual week'**
  String get wlUsualWeek;

  /// No description provided for @wlLifting.
  ///
  /// In en, this message translates to:
  /// **'Lifting'**
  String get wlLifting;

  /// No description provided for @wlCardio.
  ///
  /// In en, this message translates to:
  /// **'Cardio'**
  String get wlCardio;

  /// No description provided for @wlSetsPerMuscle.
  ///
  /// In en, this message translates to:
  /// **'Sets per muscle'**
  String get wlSetsPerMuscle;

  /// No description provided for @wlInProgress.
  ///
  /// In en, this message translates to:
  /// **'in Progress'**
  String get wlInProgress;

  /// No description provided for @wlWorkout.
  ///
  /// In en, this message translates to:
  /// **'Workout'**
  String get wlWorkout;

  /// No description provided for @wlSorenessOverline.
  ///
  /// In en, this message translates to:
  /// **'SORENESS'**
  String get wlSorenessOverline;

  /// No description provided for @wlRecovering.
  ///
  /// In en, this message translates to:
  /// **'Recovering: {muscles}'**
  String wlRecovering(String muscles);

  /// No description provided for @wlFromWorkouts.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{From your last workout} other{From your last {count} workouts}}'**
  String wlFromWorkouts(int count);

  /// No description provided for @wlExportNote.
  ///
  /// In en, this message translates to:
  /// **'The file holds your health data: sleep, heart, check-ins and Readiness.'**
  String get wlExportNote;

  /// No description provided for @wlInfo.
  ///
  /// In en, this message translates to:
  /// **'What is this?'**
  String get wlInfo;

  /// No description provided for @ciOverline.
  ///
  /// In en, this message translates to:
  /// **'CHECK-IN'**
  String get ciOverline;

  /// No description provided for @ciPastOverline.
  ///
  /// In en, this message translates to:
  /// **'NO CHECK-IN FOR THIS DAY'**
  String get ciPastOverline;

  /// No description provided for @ciThreeQuestions.
  ///
  /// In en, this message translates to:
  /// **'Three questions'**
  String get ciThreeQuestions;

  /// No description provided for @ciQuestion.
  ///
  /// In en, this message translates to:
  /// **'How do you feel this morning?'**
  String get ciQuestion;

  /// No description provided for @ciPastQuestion.
  ///
  /// In en, this message translates to:
  /// **'How did you feel on {weekday} morning?'**
  String ciPastQuestion(String weekday);

  /// No description provided for @ciBody.
  ///
  /// In en, this message translates to:
  /// **'How sore, how rested and how stressed you feel.'**
  String get ciBody;

  /// No description provided for @ciBodyNight.
  ///
  /// In en, this message translates to:
  /// **'How sore, how rested and how stressed you feel, and when you slept.'**
  String get ciBodyNight;

  /// No description provided for @ciCheckIn.
  ///
  /// In en, this message translates to:
  /// **'Check in'**
  String get ciCheckIn;

  /// No description provided for @ciNotToday.
  ///
  /// In en, this message translates to:
  /// **'Not today'**
  String get ciNotToday;

  /// No description provided for @ciAdd.
  ///
  /// In en, this message translates to:
  /// **'Add check-in'**
  String get ciAdd;

  /// No description provided for @ciLeaveEmpty.
  ///
  /// In en, this message translates to:
  /// **'Leave empty'**
  String get ciLeaveEmpty;

  /// No description provided for @ciSheetTitle.
  ///
  /// In en, this message translates to:
  /// **'Morning check-in'**
  String get ciSheetTitle;

  /// No description provided for @ciTodayTitle.
  ///
  /// In en, this message translates to:
  /// **'Today\'s check-in'**
  String get ciTodayTitle;

  /// No description provided for @ciAnsweredAt.
  ///
  /// In en, this message translates to:
  /// **'answered {time}'**
  String ciAnsweredAt(String time);

  /// No description provided for @ciChangeAnyTime.
  ///
  /// In en, this message translates to:
  /// **'Change it any time today.'**
  String get ciChangeAnyTime;

  /// No description provided for @ciLastNight.
  ///
  /// In en, this message translates to:
  /// **'Last night'**
  String get ciLastNight;

  /// No description provided for @ciClear.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get ciClear;

  /// No description provided for @ciBedtime.
  ///
  /// In en, this message translates to:
  /// **'Bedtime'**
  String get ciBedtime;

  /// No description provided for @ciWakeTime.
  ///
  /// In en, this message translates to:
  /// **'Wake time'**
  String get ciWakeTime;

  /// No description provided for @ciSetTime.
  ///
  /// In en, this message translates to:
  /// **'Set'**
  String get ciSetTime;

  /// No description provided for @ciNightHint.
  ///
  /// In en, this message translates to:
  /// **'No watch night: add when you slept, or leave it.'**
  String get ciNightHint;

  /// No description provided for @ciInBed.
  ///
  /// In en, this message translates to:
  /// **'{time} in bed'**
  String ciInBed(String time);

  /// No description provided for @ciSleepQuality.
  ///
  /// In en, this message translates to:
  /// **'Sleep quality'**
  String get ciSleepQuality;

  /// No description provided for @ciQualityLow.
  ///
  /// In en, this message translates to:
  /// **'1 poor'**
  String get ciQualityLow;

  /// No description provided for @ciQualityHigh.
  ///
  /// In en, this message translates to:
  /// **'5 great'**
  String get ciQualityHigh;

  /// No description provided for @ciSoreness.
  ///
  /// In en, this message translates to:
  /// **'Soreness'**
  String get ciSoreness;

  /// No description provided for @ciSorenessLow.
  ///
  /// In en, this message translates to:
  /// **'1 none'**
  String get ciSorenessLow;

  /// No description provided for @ciSorenessHigh.
  ///
  /// In en, this message translates to:
  /// **'5 very sore'**
  String get ciSorenessHigh;

  /// No description provided for @ciRested.
  ///
  /// In en, this message translates to:
  /// **'Rested'**
  String get ciRested;

  /// No description provided for @ciRestedQuestion.
  ///
  /// In en, this message translates to:
  /// **'How rested do you feel?'**
  String get ciRestedQuestion;

  /// No description provided for @ciRestedLow.
  ///
  /// In en, this message translates to:
  /// **'1 drained'**
  String get ciRestedLow;

  /// No description provided for @ciRestedHigh.
  ///
  /// In en, this message translates to:
  /// **'5 fresh'**
  String get ciRestedHigh;

  /// No description provided for @ciStress.
  ///
  /// In en, this message translates to:
  /// **'Stress'**
  String get ciStress;

  /// No description provided for @ciStressLow.
  ///
  /// In en, this message translates to:
  /// **'1 calm'**
  String get ciStressLow;

  /// No description provided for @ciStressHigh.
  ///
  /// In en, this message translates to:
  /// **'5 very stressed'**
  String get ciStressHigh;

  /// No description provided for @ciHeart.
  ///
  /// In en, this message translates to:
  /// **'Resting heart rate or HRV'**
  String get ciHeart;

  /// No description provided for @ciOptional.
  ///
  /// In en, this message translates to:
  /// **'optional'**
  String get ciOptional;

  /// No description provided for @ciRestingHr.
  ///
  /// In en, this message translates to:
  /// **'Resting heart rate'**
  String get ciRestingHr;

  /// No description provided for @ciBpm.
  ///
  /// In en, this message translates to:
  /// **'bpm'**
  String get ciBpm;

  /// No description provided for @ciHrv.
  ///
  /// In en, this message translates to:
  /// **'HRV'**
  String get ciHrv;

  /// No description provided for @ciMs.
  ///
  /// In en, this message translates to:
  /// **'ms'**
  String get ciMs;

  /// No description provided for @ciRange.
  ///
  /// In en, this message translates to:
  /// **'{low} to {high}'**
  String ciRange(int low, int high);

  /// No description provided for @ciSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get ciSave;

  /// No description provided for @ciConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Is that right?'**
  String get ciConfirmTitle;

  /// No description provided for @ciConfirmShort.
  ///
  /// In en, this message translates to:
  /// **'{from} to {to} is {length} of sleep. Under an hour is rare: check the wake time.'**
  String ciConfirmShort(String from, String to, String length);

  /// No description provided for @ciConfirmLong.
  ///
  /// In en, this message translates to:
  /// **'{from} to {to} is {length} of sleep. Over 14 hours is rare: check the bedtime.'**
  String ciConfirmLong(String from, String to, String length);

  /// No description provided for @ciChange.
  ///
  /// In en, this message translates to:
  /// **'Change'**
  String get ciChange;

  /// No description provided for @ciConfirmSave.
  ///
  /// In en, this message translates to:
  /// **'Yes, save it'**
  String get ciConfirmSave;

  /// No description provided for @ciAnswersTitle.
  ///
  /// In en, this message translates to:
  /// **'This morning\'s check-in'**
  String get ciAnswersTitle;

  /// No description provided for @ciPastAnswersTitle.
  ///
  /// In en, this message translates to:
  /// **'That morning\'s check-in'**
  String get ciPastAnswersTitle;

  /// No description provided for @ciOfFive.
  ///
  /// In en, this message translates to:
  /// **'{value} of 5'**
  String ciOfFive(int value);

  /// No description provided for @ciOfFiveSuffix.
  ///
  /// In en, this message translates to:
  /// **' of 5'**
  String get ciOfFiveSuffix;

  /// No description provided for @ciNightLine.
  ///
  /// In en, this message translates to:
  /// **'Logged night {from} – {to}, {length} in bed'**
  String ciNightLine(String from, String to, String length);

  /// No description provided for @ciQualityLine.
  ///
  /// In en, this message translates to:
  /// **'quality {answer}'**
  String ciQualityLine(String answer);

  /// No description provided for @ciTypedHr.
  ///
  /// In en, this message translates to:
  /// **'Resting heart rate {bpm} bpm'**
  String ciTypedHr(int bpm);

  /// No description provided for @ciTypedHrv.
  ///
  /// In en, this message translates to:
  /// **'HRV {ms} ms'**
  String ciTypedHrv(int ms);

  /// No description provided for @ciYouSaid.
  ///
  /// In en, this message translates to:
  /// **'You said {answer} this morning'**
  String ciYouSaid(String answer);

  /// No description provided for @wlDailyCheckIn.
  ///
  /// In en, this message translates to:
  /// **'Daily check-in'**
  String get wlDailyCheckIn;

  /// No description provided for @wlDailyCheckInHint.
  ///
  /// In en, this message translates to:
  /// **'Sore, rested, stressed: three taps each morning'**
  String get wlDailyCheckInHint;

  /// No description provided for @wlCheckInShown.
  ///
  /// In en, this message translates to:
  /// **'Check-in'**
  String get wlCheckInShown;

  /// No description provided for @wlCheckInShownHint.
  ///
  /// In en, this message translates to:
  /// **'This morning\'s answers'**
  String get wlCheckInShownHint;

  /// No description provided for @wlSetUpBody.
  ///
  /// In en, this message translates to:
  /// **'Turn it on step by step: what you get, connecting {store}, the morning check-in.'**
  String wlSetUpBody(String store);

  /// No description provided for @wlSetUp.
  ///
  /// In en, this message translates to:
  /// **'Set up Wellness'**
  String get wlSetUp;

  /// No description provided for @wlSetUpNote.
  ///
  /// In en, this message translates to:
  /// **'Data collected before stays until you delete it.'**
  String get wlSetUpNote;

  /// No description provided for @wlDaysCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 day} other{{count} days}}'**
  String wlDaysCount(int count);

  /// No description provided for @wlCheckInsCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 check-in} other{{count} check-ins}}'**
  String wlCheckInsCount(int count);

  /// No description provided for @wlStoredBoth.
  ///
  /// In en, this message translates to:
  /// **'{days} and {checkIns} stored'**
  String wlStoredBoth(String days, String checkIns);

  /// No description provided for @wlStoredOne.
  ///
  /// In en, this message translates to:
  /// **'{what} stored'**
  String wlStoredOne(String what);

  /// No description provided for @wgWhatTitle.
  ///
  /// In en, this message translates to:
  /// **'Train by how you recovered'**
  String get wgWhatTitle;

  /// No description provided for @wgWhatBody.
  ///
  /// In en, this message translates to:
  /// **'Sore Today reads your night and your training and tells you each morning how hard to go.'**
  String get wgWhatBody;

  /// No description provided for @wgWhatToday.
  ///
  /// In en, this message translates to:
  /// **'Readiness and soreness on Today'**
  String get wgWhatToday;

  /// No description provided for @wgWhatTodayHint.
  ///
  /// In en, this message translates to:
  /// **'Every morning, before you train'**
  String get wgWhatTodayHint;

  /// No description provided for @wgWhatLighter.
  ///
  /// In en, this message translates to:
  /// **'On a lower day, Today offers held weights, a lighter session or easier cardio'**
  String get wgWhatLighter;

  /// No description provided for @wgWhatLighterHint.
  ///
  /// In en, this message translates to:
  /// **'You choose, and it lasts that day only'**
  String get wgWhatLighterHint;

  /// No description provided for @wgWhatTab.
  ///
  /// In en, this message translates to:
  /// **'The Wellness tab'**
  String get wgWhatTab;

  /// No description provided for @wgWhatTabHint.
  ///
  /// In en, this message translates to:
  /// **'Sleep, strain, energy and your trends'**
  String get wgWhatTabHint;

  /// No description provided for @wgTurnOn.
  ///
  /// In en, this message translates to:
  /// **'Turn on Wellness'**
  String get wgTurnOn;

  /// No description provided for @wgNotNow.
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get wgNotNow;

  /// No description provided for @wgConnectBody.
  ///
  /// In en, this message translates to:
  /// **'Your watch or ring already records how you sleep. Sore Today reads it to score your night and your morning.'**
  String get wgConnectBody;

  /// No description provided for @wgReadSleep.
  ///
  /// In en, this message translates to:
  /// **'Sleep'**
  String get wgReadSleep;

  /// No description provided for @wgReadSleepHint.
  ///
  /// In en, this message translates to:
  /// **'Stages, time asleep, bedtime'**
  String get wgReadSleepHint;

  /// No description provided for @wgReadHeart.
  ///
  /// In en, this message translates to:
  /// **'Heart rate variability and night heart rate'**
  String get wgReadHeart;

  /// No description provided for @wgReadHeartHint.
  ///
  /// In en, this message translates to:
  /// **'Against your own normal'**
  String get wgReadHeartHint;

  /// No description provided for @wgReadBody.
  ///
  /// In en, this message translates to:
  /// **'Breathing, SpO₂ and temperature'**
  String get wgReadBody;

  /// No description provided for @wgReadBodyHint.
  ///
  /// In en, this message translates to:
  /// **'Only to warn, never to add'**
  String get wgReadBodyHint;

  /// No description provided for @wgWrites.
  ///
  /// In en, this message translates to:
  /// **'Writes your workouts and body weight'**
  String get wgWrites;

  /// No description provided for @wgWritesHint.
  ///
  /// In en, this message translates to:
  /// **'As the sync does today'**
  String get wgWritesHint;

  /// No description provided for @wgConnectNote.
  ///
  /// In en, this message translates to:
  /// **'Read only. It stays on this phone unless you let your account sync it. {store} asks next.'**
  String wgConnectNote(String store);

  /// No description provided for @wgCheckInTitle.
  ///
  /// In en, this message translates to:
  /// **'Check in each morning'**
  String get wgCheckInTitle;

  /// No description provided for @wgCheckInBody.
  ///
  /// In en, this message translates to:
  /// **'How sore, how rested, how stressed: three quick questions. Your watch cannot feel that.'**
  String get wgCheckInBody;

  /// No description provided for @wgCheckInNote.
  ///
  /// In en, this message translates to:
  /// **'No watch? The check-in asks when you slept too.'**
  String get wgCheckInNote;

  /// No description provided for @wgTurnOnCheckIn.
  ///
  /// In en, this message translates to:
  /// **'Turn on'**
  String get wgTurnOnCheckIn;

  /// No description provided for @wgDoneTitle.
  ///
  /// In en, this message translates to:
  /// **'Wellness is on'**
  String get wgDoneTitle;

  /// No description provided for @wgDoneBody.
  ///
  /// In en, this message translates to:
  /// **'Strain and training load start from your log now; your nights and check-ins are kept from today.'**
  String get wgDoneBody;

  /// No description provided for @wgConnected.
  ///
  /// In en, this message translates to:
  /// **'Connected'**
  String get wgConnected;

  /// No description provided for @wgNotConnected.
  ///
  /// In en, this message translates to:
  /// **'Not connected'**
  String get wgNotConnected;

  /// No description provided for @wgMorningCheckIn.
  ///
  /// In en, this message translates to:
  /// **'Morning check-in'**
  String get wgMorningCheckIn;

  /// No description provided for @wgSorenessOnToday.
  ///
  /// In en, this message translates to:
  /// **'Soreness on Today'**
  String get wgSorenessOnToday;

  /// No description provided for @wgTabAdded.
  ///
  /// In en, this message translates to:
  /// **'Added to the tab bar'**
  String get wgTabAdded;

  /// No description provided for @wgWhere.
  ///
  /// In en, this message translates to:
  /// **'Change any of this in Profile → Wellness.'**
  String get wgWhere;

  /// No description provided for @wgNewOverline.
  ///
  /// In en, this message translates to:
  /// **'NEW'**
  String get wgNewOverline;

  /// No description provided for @wgNewTitle.
  ///
  /// In en, this message translates to:
  /// **'New: Wellness'**
  String get wgNewTitle;

  /// No description provided for @wgNewBody.
  ///
  /// In en, this message translates to:
  /// **'Your sore muscles here each morning, a daily check-in, and the Wellness tab with strain and training load.'**
  String get wgNewBody;

  /// No description provided for @wgSetItUp.
  ///
  /// In en, this message translates to:
  /// **'Set it up'**
  String get wgSetItUp;

  /// No description provided for @wgNewNote.
  ///
  /// In en, this message translates to:
  /// **'About a minute. Later: Profile → Wellness.'**
  String get wgNewNote;

  /// No description provided for @slGreat.
  ///
  /// In en, this message translates to:
  /// **'Great'**
  String get slGreat;

  /// No description provided for @slGood.
  ///
  /// In en, this message translates to:
  /// **'Good'**
  String get slGood;

  /// No description provided for @slFair.
  ///
  /// In en, this message translates to:
  /// **'Fair'**
  String get slFair;

  /// No description provided for @slPoor.
  ///
  /// In en, this message translates to:
  /// **'Poor'**
  String get slPoor;

  /// No description provided for @slTimeAsleep.
  ///
  /// In en, this message translates to:
  /// **'Time asleep'**
  String get slTimeAsleep;

  /// No description provided for @slEfficiency.
  ///
  /// In en, this message translates to:
  /// **'Efficiency'**
  String get slEfficiency;

  /// No description provided for @slContinuity.
  ///
  /// In en, this message translates to:
  /// **'Continuity'**
  String get slContinuity;

  /// No description provided for @slDeepSleep.
  ///
  /// In en, this message translates to:
  /// **'Deep sleep'**
  String get slDeepSleep;

  /// No description provided for @slRemSleep.
  ///
  /// In en, this message translates to:
  /// **'REM sleep'**
  String get slRemSleep;

  /// No description provided for @slDip.
  ///
  /// In en, this message translates to:
  /// **'Heart rate dip'**
  String get slDip;

  /// No description provided for @slBedtimeConsistency.
  ///
  /// In en, this message translates to:
  /// **'Bedtime consistency'**
  String get slBedtimeConsistency;

  /// No description provided for @slWeight.
  ///
  /// In en, this message translates to:
  /// **'× {weight}%'**
  String slWeight(String weight);

  /// No description provided for @slDeep.
  ///
  /// In en, this message translates to:
  /// **'Deep'**
  String get slDeep;

  /// No description provided for @slRem.
  ///
  /// In en, this message translates to:
  /// **'REM'**
  String get slRem;

  /// No description provided for @slLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get slLight;

  /// No description provided for @slAwake.
  ///
  /// In en, this message translates to:
  /// **'Awake'**
  String get slAwake;

  /// No description provided for @slLoggedByYou.
  ///
  /// In en, this message translates to:
  /// **'Logged by you'**
  String get slLoggedByYou;

  /// No description provided for @slAsleepNeeded.
  ///
  /// In en, this message translates to:
  /// **'asleep · {needed} needed'**
  String slAsleepNeeded(String needed);

  /// No description provided for @slInBedNeeded.
  ///
  /// In en, this message translates to:
  /// **'in bed · {needed} needed'**
  String slInBedNeeded(String needed);

  /// No description provided for @slTonight.
  ///
  /// In en, this message translates to:
  /// **'Tonight: {time}'**
  String slTonight(String time);

  /// No description provided for @slDebt.
  ///
  /// In en, this message translates to:
  /// **'Debt {time}'**
  String slDebt(String time);

  /// No description provided for @slOfNeeded.
  ///
  /// In en, this message translates to:
  /// **'{asleep} of {needed} needed'**
  String slOfNeeded(String asleep, String needed);

  /// No description provided for @slInBedOfNeeded.
  ///
  /// In en, this message translates to:
  /// **'{inBed} in bed of {needed} needed'**
  String slInBedOfNeeded(String inBed, String needed);

  /// No description provided for @slEfficiencyValue.
  ///
  /// In en, this message translates to:
  /// **'{percent} % of your time in bed'**
  String slEfficiencyValue(int percent);

  /// No description provided for @slAwakenings.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No awakenings} =1{1 awakening} other{{count} awakenings}}'**
  String slAwakenings(int count);

  /// No description provided for @slOf.
  ///
  /// In en, this message translates to:
  /// **'{value} of {target}'**
  String slOf(String value, String target);

  /// No description provided for @slDipValue.
  ///
  /// In en, this message translates to:
  /// **'{percent} %: {day} bpm by day, {night} at night'**
  String slDipValue(int percent, int day, int night);

  /// No description provided for @slAsleepAt.
  ///
  /// In en, this message translates to:
  /// **'Asleep at {time}'**
  String slAsleepAt(String time);

  /// No description provided for @slInBedAt.
  ///
  /// In en, this message translates to:
  /// **'In bed at {time}'**
  String slInBedAt(String time);

  /// No description provided for @slNoUsualBedtime.
  ///
  /// In en, this message translates to:
  /// **'{at}. A usual bedtime needs 3 nights in a week'**
  String slNoUsualBedtime(String at);

  /// No description provided for @slAtUsual.
  ///
  /// In en, this message translates to:
  /// **'{at}, your usual {usual}'**
  String slAtUsual(String at, String usual);

  /// No description provided for @slAfterUsual.
  ///
  /// In en, this message translates to:
  /// **'{at}, {minutes} min after your usual {usual}'**
  String slAfterUsual(String at, int minutes, String usual);

  /// No description provided for @slBeforeUsual.
  ///
  /// In en, this message translates to:
  /// **'{at}, {minutes} min before your usual {usual}'**
  String slBeforeUsual(String at, int minutes, String usual);

  /// No description provided for @slMissingStages.
  ///
  /// In en, this message translates to:
  /// **'No stages were recorded for this night, so deep and REM sleep are left out.'**
  String get slMissingStages;

  /// No description provided for @slMissingDip.
  ///
  /// In en, this message translates to:
  /// **'Without your heart rate of the day before, the heart rate dip is left out.'**
  String get slMissingDip;

  /// No description provided for @slMissingBedtime.
  ///
  /// In en, this message translates to:
  /// **'Bedtime consistency starts once 3 of the last 7 nights are in.'**
  String get slMissingBedtime;

  /// No description provided for @slMissingRest.
  ///
  /// In en, this message translates to:
  /// **'The other parts count for more.'**
  String get slMissingRest;

  /// No description provided for @slQuality.
  ///
  /// In en, this message translates to:
  /// **'Quality'**
  String get slQuality;

  /// No description provided for @slYouSaid.
  ///
  /// In en, this message translates to:
  /// **'You said {quality} of 5'**
  String slYouSaid(int quality);

  /// No description provided for @slBedtime.
  ///
  /// In en, this message translates to:
  /// **'Bedtime'**
  String get slBedtime;

  /// No description provided for @slToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get slToday;

  /// No description provided for @slBankShort.
  ///
  /// In en, this message translates to:
  /// **'{time} short over the last 7 nights'**
  String slBankShort(String time);

  /// No description provided for @slBankAhead.
  ///
  /// In en, this message translates to:
  /// **'{time} ahead over the last 7 nights'**
  String slBankAhead(String time);

  /// No description provided for @slBankEven.
  ///
  /// In en, this message translates to:
  /// **'Even over the last 7 nights'**
  String get slBankEven;

  /// No description provided for @slBankCaption.
  ///
  /// In en, this message translates to:
  /// **'Minutes against your goal, newest on the right. Recent nights count most; a debt is paid back over several nights.'**
  String get slBankCaption;

  /// No description provided for @slPlus.
  ///
  /// In en, this message translates to:
  /// **'+ {time}'**
  String slPlus(String time);

  /// No description provided for @slYourGoal.
  ///
  /// In en, this message translates to:
  /// **'Your goal'**
  String get slYourGoal;

  /// No description provided for @slForTraining.
  ///
  /// In en, this message translates to:
  /// **'For the day\'s training'**
  String get slForTraining;

  /// No description provided for @slPoints.
  ///
  /// In en, this message translates to:
  /// **'{points, plural, =1{1 point} other{{points} points}}'**
  String slPoints(int points);

  /// No description provided for @slPayingBack.
  ///
  /// In en, this message translates to:
  /// **'Paying back debt'**
  String get slPayingBack;

  /// No description provided for @slQuarterOf.
  ///
  /// In en, this message translates to:
  /// **'a quarter of {time}'**
  String slQuarterOf(String time);

  /// No description provided for @slChangeGoal.
  ///
  /// In en, this message translates to:
  /// **'Change sleep goal'**
  String get slChangeGoal;

  /// No description provided for @slLast14.
  ///
  /// In en, this message translates to:
  /// **'Last 14 nights'**
  String get slLast14;

  /// No description provided for @slGoal.
  ///
  /// In en, this message translates to:
  /// **'goal {goal}'**
  String slGoal(String goal);

  /// No description provided for @slBank.
  ///
  /// In en, this message translates to:
  /// **'Sleep bank'**
  String get slBank;

  /// No description provided for @slNeededTonight.
  ///
  /// In en, this message translates to:
  /// **'Sleep needed tonight'**
  String get slNeededTonight;

  /// No description provided for @slNeededAfter.
  ///
  /// In en, this message translates to:
  /// **'Sleep needed the night after'**
  String get slNeededAfter;

  /// No description provided for @slStages.
  ///
  /// In en, this message translates to:
  /// **'Stages'**
  String get slStages;

  /// No description provided for @slContributors.
  ///
  /// In en, this message translates to:
  /// **'Contributors'**
  String get slContributors;

  /// No description provided for @slLastNight.
  ///
  /// In en, this message translates to:
  /// **'Last night'**
  String get slLastNight;

  /// No description provided for @slInfo.
  ///
  /// In en, this message translates to:
  /// **'Sleep scores your main sleep out of 100 against the sleep you needed: time asleep, efficiency, awakenings, deep and REM sleep, how far your heart rate fell and how close you went to bed to your usual time. A night you log in the check-in is scored from its length, your quality answer and your bedtime.'**
  String get slInfo;

  /// No description provided for @slAsleep.
  ///
  /// In en, this message translates to:
  /// **'asleep'**
  String get slAsleep;

  /// No description provided for @slInBed.
  ///
  /// In en, this message translates to:
  /// **'in bed'**
  String get slInBed;

  /// No description provided for @slQualityOf.
  ///
  /// In en, this message translates to:
  /// **'{quality} of 5'**
  String slQualityOf(int quality);

  /// No description provided for @slQualityLabel.
  ///
  /// In en, this message translates to:
  /// **'quality'**
  String get slQualityLabel;

  /// No description provided for @slChangeNight.
  ///
  /// In en, this message translates to:
  /// **'Change bedtime or wake time'**
  String get slChangeNight;

  /// No description provided for @slLoggedNote.
  ///
  /// In en, this message translates to:
  /// **'No stages, efficiency or heart rate dip without a watch or ring. A night your watch records always replaces the one you logged.'**
  String get slLoggedNote;

  /// No description provided for @slLoggedCaption.
  ///
  /// In en, this message translates to:
  /// **'A logged night counts like a measured one for sleep needed and the sleep bank.'**
  String get slLoggedCaption;

  /// No description provided for @slNeedsWatchOrCheckIn.
  ///
  /// In en, this message translates to:
  /// **'Needs a watch or the check-in'**
  String get slNeedsWatchOrCheckIn;

  /// No description provided for @rdOverline.
  ///
  /// In en, this message translates to:
  /// **'READINESS'**
  String get rdOverline;

  /// No description provided for @rdHigh.
  ///
  /// In en, this message translates to:
  /// **'High'**
  String get rdHigh;

  /// No description provided for @rdModerate.
  ///
  /// In en, this message translates to:
  /// **'Moderate'**
  String get rdModerate;

  /// No description provided for @rdLow.
  ///
  /// In en, this message translates to:
  /// **'Low'**
  String get rdLow;

  /// No description provided for @rdFromWatch.
  ///
  /// In en, this message translates to:
  /// **'From your watch'**
  String get rdFromWatch;

  /// No description provided for @rdFromCheckIn.
  ///
  /// In en, this message translates to:
  /// **'From your check-in'**
  String get rdFromCheckIn;

  /// No description provided for @rdFromBoth.
  ///
  /// In en, this message translates to:
  /// **'From your watch and your check-in'**
  String get rdFromBoth;

  /// No description provided for @rdLearningNormal.
  ///
  /// In en, this message translates to:
  /// **'Learning your normal'**
  String get rdLearningNormal;

  /// No description provided for @rdChipHrv.
  ///
  /// In en, this message translates to:
  /// **'HRV {value}'**
  String rdChipHrv(int value);

  /// No description provided for @rdChipNightHr.
  ///
  /// In en, this message translates to:
  /// **'Night HR {value}'**
  String rdChipNightHr(int value);

  /// No description provided for @rdChipSleep.
  ///
  /// In en, this message translates to:
  /// **'Sleep {score}'**
  String rdChipSleep(int score);

  /// No description provided for @rdAddFeel.
  ///
  /// In en, this message translates to:
  /// **'Add how you feel'**
  String get rdAddFeel;

  /// No description provided for @rdAddFeelBody.
  ///
  /// In en, this message translates to:
  /// **'Three taps; Readiness takes it in.'**
  String get rdAddFeelBody;

  /// No description provided for @rdLineBodySignals.
  ///
  /// In en, this message translates to:
  /// **'Several signals are outside your normal range. An easy day may help.'**
  String get rdLineBodySignals;

  /// No description provided for @rdLineLowHard.
  ///
  /// In en, this message translates to:
  /// **'Readiness is low and {name} is a hard session.'**
  String rdLineLowHard(String name);

  /// No description provided for @rdLineLow.
  ///
  /// In en, this message translates to:
  /// **'Readiness is low today. An easy day may suit you.'**
  String get rdLineLow;

  /// No description provided for @rdLineOverreaching.
  ///
  /// In en, this message translates to:
  /// **'A very big training week: far above your usual.'**
  String get rdLineOverreaching;

  /// No description provided for @rdLineSleepDebt.
  ///
  /// In en, this message translates to:
  /// **'You are {time} short on sleep this week.'**
  String rdLineSleepDebt(String time);

  /// No description provided for @rdLineBouncedBack.
  ///
  /// In en, this message translates to:
  /// **'Back to High after two lower days.'**
  String get rdLineBouncedBack;

  /// No description provided for @rdLineModerateHold.
  ///
  /// In en, this message translates to:
  /// **'Readiness is a little low. Keeping your weights today may suit it.'**
  String get rdLineModerateHold;

  /// No description provided for @rdLineModerate.
  ///
  /// In en, this message translates to:
  /// **'Readiness is moderate. {name} as planned.'**
  String rdLineModerate(String name);

  /// No description provided for @rdLineModerateCardio.
  ///
  /// In en, this message translates to:
  /// **'Readiness is moderate. Your cardio as planned.'**
  String get rdLineModerateCardio;

  /// No description provided for @rdLineModerateFree.
  ///
  /// In en, this message translates to:
  /// **'Readiness is moderate. A normal day.'**
  String get rdLineModerateFree;

  /// No description provided for @rdLineHigh.
  ///
  /// In en, this message translates to:
  /// **'Readiness is high. A good day for {name}.'**
  String rdLineHigh(String name);

  /// No description provided for @rdLineHighFree.
  ///
  /// In en, this message translates to:
  /// **'Readiness is high. Enjoy the day.'**
  String get rdLineHighFree;

  /// No description provided for @rdLighterTitle.
  ///
  /// In en, this message translates to:
  /// **'Lighter today?'**
  String get rdLighterTitle;

  /// No description provided for @rdRestTitle.
  ///
  /// In en, this message translates to:
  /// **'Easier today?'**
  String get rdRestTitle;

  /// No description provided for @rdLighterBody.
  ///
  /// In en, this message translates to:
  /// **'One set fewer on each exercise with three or more, one more rep in reserve where the plan sets RIR, no added weight, and easier cardio. Just for today.'**
  String get rdLighterBody;

  /// No description provided for @rdRestBody.
  ///
  /// In en, this message translates to:
  /// **'Rest today, or keep the session and make it lighter. Your plan stays as it is.'**
  String get rdRestBody;

  /// No description provided for @rdGoLighter.
  ///
  /// In en, this message translates to:
  /// **'Go lighter'**
  String get rdGoLighter;

  /// No description provided for @rdMoveIt.
  ///
  /// In en, this message translates to:
  /// **'Move it'**
  String get rdMoveIt;

  /// No description provided for @rdAsPlanned.
  ///
  /// In en, this message translates to:
  /// **'Train as planned'**
  String get rdAsPlanned;

  /// No description provided for @rdRestToday.
  ///
  /// In en, this message translates to:
  /// **'Rest today'**
  String get rdRestToday;

  /// No description provided for @rdChoseLighter.
  ///
  /// In en, this message translates to:
  /// **'{name} is lighter today.'**
  String rdChoseLighter(String name);

  /// No description provided for @rdChoseMoved.
  ///
  /// In en, this message translates to:
  /// **'Moved to tomorrow.'**
  String get rdChoseMoved;

  /// No description provided for @rdChoseRestOnly.
  ///
  /// In en, this message translates to:
  /// **'Resting today.'**
  String get rdChoseRestOnly;

  /// No description provided for @rdChoseRest.
  ///
  /// In en, this message translates to:
  /// **'Resting today. {name} stays in your plan.'**
  String rdChoseRest(String name);

  /// No description provided for @rdLighterNotice.
  ///
  /// In en, this message translates to:
  /// **'{name} made lighter for today'**
  String rdLighterNotice(String name);

  /// No description provided for @rdMovedNotice.
  ///
  /// In en, this message translates to:
  /// **'{name} moved to tomorrow'**
  String rdMovedNotice(String name);

  /// No description provided for @rdRestNotice.
  ///
  /// In en, this message translates to:
  /// **'Rest day noted'**
  String get rdRestNotice;

  /// No description provided for @rdCantMove.
  ///
  /// In en, this message translates to:
  /// **'This day can\'t be moved to tomorrow'**
  String get rdCantMove;

  /// No description provided for @rdHoldTitle.
  ///
  /// In en, this message translates to:
  /// **'Keep your weights today?'**
  String get rdHoldTitle;

  /// No description provided for @rdHoldBody.
  ///
  /// In en, this message translates to:
  /// **'Same weights as last time on every lift. Sets, reps and cardio as planned. Just for today.'**
  String get rdHoldBody;

  /// No description provided for @rdKeepWeights.
  ///
  /// In en, this message translates to:
  /// **'Keep weights'**
  String get rdKeepWeights;

  /// No description provided for @rdCardioTitle.
  ///
  /// In en, this message translates to:
  /// **'Easier cardio today?'**
  String get rdCardioTitle;

  /// No description provided for @rdCardioBody.
  ///
  /// In en, this message translates to:
  /// **'{name} at an easy pace (zone 2) and about a quarter shorter. Just for today.'**
  String rdCardioBody(String name);

  /// No description provided for @rdMakeEasier.
  ///
  /// In en, this message translates to:
  /// **'Make it easier'**
  String get rdMakeEasier;

  /// No description provided for @rdAsPlannedShort.
  ///
  /// In en, this message translates to:
  /// **'As planned'**
  String get rdAsPlannedShort;

  /// No description provided for @rdNoteLearning.
  ///
  /// In en, this message translates to:
  /// **'Your normal is still being learned.'**
  String get rdNoteLearning;

  /// No description provided for @rdNoteCheckIn.
  ///
  /// In en, this message translates to:
  /// **'From your check-in.'**
  String get rdNoteCheckIn;

  /// No description provided for @rdHeldNotice.
  ///
  /// In en, this message translates to:
  /// **'{name}: weights kept for today'**
  String rdHeldNotice(String name);

  /// No description provided for @rdCardioNotice.
  ///
  /// In en, this message translates to:
  /// **'Cardio made easier for today'**
  String get rdCardioNotice;

  /// No description provided for @rdChoseHold.
  ///
  /// In en, this message translates to:
  /// **'{name}: same weights as last time, today only.'**
  String rdChoseHold(String name);

  /// No description provided for @rdChoseCardio.
  ///
  /// In en, this message translates to:
  /// **'{name} is easier today.'**
  String rdChoseCardio(String name);

  /// No description provided for @rdHeldChip.
  ///
  /// In en, this message translates to:
  /// **'Weights kept'**
  String get rdHeldChip;

  /// No description provided for @rdEasierChip.
  ///
  /// In en, this message translates to:
  /// **'Easier today'**
  String get rdEasierChip;

  /// No description provided for @wlGroupTraining.
  ///
  /// In en, this message translates to:
  /// **'Training'**
  String get wlGroupTraining;

  /// No description provided for @rdApplies.
  ///
  /// In en, this message translates to:
  /// **'Apply changes'**
  String get rdApplies;

  /// No description provided for @rdAppliesAsk.
  ///
  /// In en, this message translates to:
  /// **'Ask each day'**
  String get rdAppliesAsk;

  /// No description provided for @rdAppliesAuto.
  ///
  /// In en, this message translates to:
  /// **'On its own'**
  String get rdAppliesAuto;

  /// No description provided for @rdAppliesAutoHint.
  ///
  /// In en, this message translates to:
  /// **'Once your normal is learned'**
  String get rdAppliesAutoHint;

  /// No description provided for @rdAppliesSheetBody.
  ///
  /// In en, this message translates to:
  /// **'When Readiness suggests held weights or a lighter session.'**
  String get rdAppliesSheetBody;

  /// No description provided for @rdAppliesAskBody.
  ///
  /// In en, this message translates to:
  /// **'Today asks once; you choose. It lasts that day only.'**
  String get rdAppliesAskBody;

  /// No description provided for @rdAppliesAutoBody.
  ///
  /// In en, this message translates to:
  /// **'Applied when you start the day\'s first workout, with Undo. Only once your normal is learned (21 nights); until then Today asks.'**
  String get rdAppliesAutoBody;

  /// Banner at the top of a workout kept at last time's weights for the day's Readiness.
  ///
  /// In en, this message translates to:
  /// **'Readiness {score} · same weights as last time today.'**
  String rdWorkoutHold(int score);

  /// Banner at the top of a workout made lighter for the day's Readiness.
  ///
  /// In en, this message translates to:
  /// **'Readiness {score} · lighter today: one set fewer, no added weight.'**
  String rdWorkoutLighter(int score);

  /// No description provided for @rdWorkoutHoldPlain.
  ///
  /// In en, this message translates to:
  /// **'Same weights as last time today.'**
  String get rdWorkoutHoldPlain;

  /// No description provided for @rdWorkoutLighterPlain.
  ///
  /// In en, this message translates to:
  /// **'Lighter today: one set fewer, no added weight.'**
  String get rdWorkoutLighterPlain;

  /// Banner at the top of a cardio workout made easier for the day's Readiness.
  ///
  /// In en, this message translates to:
  /// **'Readiness {score} · easier cardio today: zone 2, about a quarter shorter.'**
  String rdWorkoutEasier(int score);

  /// No description provided for @rdWorkoutEasierPlain.
  ///
  /// In en, this message translates to:
  /// **'Easier cardio today: zone 2, about a quarter shorter.'**
  String get rdWorkoutEasierPlain;

  /// Banner at the top of a cardio workout whose intervals were eased to one steady part for the day's Readiness.
  ///
  /// In en, this message translates to:
  /// **'Easier cardio today: {rounds} × {work} intervals replaced by {main} steady in zone {zone}.'**
  String rdEasedIntervals(int rounds, String work, String main, int zone);

  /// Banner at the top of a cardio workout eased to zone 2 and shortened for the day's Readiness.
  ///
  /// In en, this message translates to:
  /// **'Easier cardio today: zone {zone}, {after} instead of {before}.'**
  String rdEasedShorter(int zone, String after, String before);

  /// The eased cardio banner with the morning's Readiness score as the reason.
  ///
  /// In en, this message translates to:
  /// **'Readiness {score} · {change}'**
  String rdEasedWhy(int score, String change);

  /// Title of a cardio workout whose intervals were eased to one steady part for the day's Readiness.
  ///
  /// In en, this message translates to:
  /// **'Steady · zone {zone}'**
  String rdEasedTitle(int zone);

  /// No description provided for @rdKeepOriginal.
  ///
  /// In en, this message translates to:
  /// **'Keep original'**
  String get rdKeepOriginal;

  /// Notice when the day's Readiness kept the weights of a workout on its own as it started.
  ///
  /// In en, this message translates to:
  /// **'{name}: Readiness {score}, weights kept'**
  String rdAutoHeldNotice(String name, int score);

  /// Notice when the day's Readiness made a workout lighter on its own as it started.
  ///
  /// In en, this message translates to:
  /// **'{name}: Readiness {score}, made lighter'**
  String rdAutoLighterNotice(String name, int score);

  /// Notice when the day's Readiness made a cardio workout easier on its own as it started.
  ///
  /// In en, this message translates to:
  /// **'{name}: Readiness {score}, made easier'**
  String rdAutoEasierNotice(String name, int score);

  /// No description provided for @rdLighterChip.
  ///
  /// In en, this message translates to:
  /// **'Lighter today'**
  String get rdLighterChip;

  /// No description provided for @rdSubtitle.
  ///
  /// In en, this message translates to:
  /// **'{date} · last night {from} – {to}'**
  String rdSubtitle(String date, String from, String to);

  /// No description provided for @rdWentIntoIt.
  ///
  /// In en, this message translates to:
  /// **'What went into it'**
  String get rdWentIntoIt;

  /// No description provided for @rdPartHrv.
  ///
  /// In en, this message translates to:
  /// **'Heart rate variability'**
  String get rdPartHrv;

  /// No description provided for @rdPartNightHr.
  ///
  /// In en, this message translates to:
  /// **'Night heart rate'**
  String get rdPartNightHr;

  /// No description provided for @rdPartSleep.
  ///
  /// In en, this message translates to:
  /// **'Sleep'**
  String get rdPartSleep;

  /// No description provided for @rdPartBody.
  ///
  /// In en, this message translates to:
  /// **'Body'**
  String get rdPartBody;

  /// No description provided for @rdWeight.
  ///
  /// In en, this message translates to:
  /// **'× {percent}%'**
  String rdWeight(int percent);

  /// No description provided for @rdPts.
  ///
  /// In en, this message translates to:
  /// **'pts'**
  String get rdPts;

  /// No description provided for @rdAdds.
  ///
  /// In en, this message translates to:
  /// **'adds {points}'**
  String rdAdds(String points);

  /// No description provided for @rdHrvValue.
  ///
  /// In en, this message translates to:
  /// **'{ms} ms {kind} · normal {low}–{high} ms'**
  String rdHrvValue(int ms, String kind, int low, int high);

  /// No description provided for @rdHrValue.
  ///
  /// In en, this message translates to:
  /// **'{bpm} bpm · normal {low}–{high} bpm'**
  String rdHrValue(int bpm, int low, int high);

  /// No description provided for @rdTyped.
  ///
  /// In en, this message translates to:
  /// **'typed'**
  String get rdTyped;

  /// No description provided for @rdSleepValue.
  ///
  /// In en, this message translates to:
  /// **'Sleep score {score} · {band}'**
  String rdSleepValue(int score, String band);

  /// No description provided for @rdBodyValue.
  ///
  /// In en, this message translates to:
  /// **'Check-in: rested {rested}, soreness {soreness}, stress {stress}'**
  String rdBodyValue(int rested, int soreness, int stress);

  /// No description provided for @rdChange.
  ///
  /// In en, this message translates to:
  /// **'Change'**
  String get rdChange;

  /// No description provided for @rdLeftOut.
  ///
  /// In en, this message translates to:
  /// **'left out'**
  String get rdLeftOut;

  /// No description provided for @rdNoHrvShared.
  ///
  /// In en, this message translates to:
  /// **'Your device does not share HRV'**
  String get rdNoHrvShared;

  /// No description provided for @rdNoHeart.
  ///
  /// In en, this message translates to:
  /// **'No heart data for last night'**
  String get rdNoHeart;

  /// No description provided for @rdCheckInOff.
  ///
  /// In en, this message translates to:
  /// **'Daily check-in is off'**
  String get rdCheckInOff;

  /// No description provided for @rdNoCheckIn.
  ///
  /// In en, this message translates to:
  /// **'No check-in for this day'**
  String get rdNoCheckIn;

  /// No description provided for @rdNoSleepScore.
  ///
  /// In en, this message translates to:
  /// **'No sleep score for last night'**
  String get rdNoSleepScore;

  /// No description provided for @rdTotalPlain.
  ///
  /// In en, this message translates to:
  /// **'{exact}, no warnings'**
  String rdTotalPlain(String exact);

  /// No description provided for @rdTotalMinus.
  ///
  /// In en, this message translates to:
  /// **'{exact} – {off}'**
  String rdTotalMinus(String exact, String off);

  /// No description provided for @rdPenaltyLine.
  ///
  /// In en, this message translates to:
  /// **'{points} off for yesterday\'s Strain {strain}, counted because there is no heart data.'**
  String rdPenaltyLine(String points, int strain);

  /// No description provided for @rdWarnings.
  ///
  /// In en, this message translates to:
  /// **'Warnings'**
  String get rdWarnings;

  /// No description provided for @rdWarningsOff.
  ///
  /// In en, this message translates to:
  /// **'–{points} points'**
  String rdWarningsOff(String points);

  /// No description provided for @rdNoneLastNight.
  ///
  /// In en, this message translates to:
  /// **'None last night'**
  String get rdNoneLastNight;

  /// No description provided for @rdNoneBody.
  ///
  /// In en, this message translates to:
  /// **'Breathing, temperature and SpO₂ stayed in your normal range. Warnings only ever take points off.'**
  String get rdNoneBody;

  /// No description provided for @rdBreathing.
  ///
  /// In en, this message translates to:
  /// **'Breathing {value} /min'**
  String rdBreathing(String value);

  /// No description provided for @rdTemperatureAbove.
  ///
  /// In en, this message translates to:
  /// **'Temperature {value} °C above your mean'**
  String rdTemperatureAbove(String value);

  /// No description provided for @rdSpo2.
  ///
  /// In en, this message translates to:
  /// **'SpO₂ {value} %'**
  String rdSpo2(String value);

  /// No description provided for @rdNormalRange.
  ///
  /// In en, this message translates to:
  /// **'normal {low}–{high}'**
  String rdNormalRange(String low, String high);

  /// No description provided for @rdNoHrvNote.
  ///
  /// In en, this message translates to:
  /// **'Based on heart rate and sleep. Your device does not share HRV.'**
  String get rdNoHrvNote;

  /// No description provided for @rdLast30.
  ///
  /// In en, this message translates to:
  /// **'Last 30 days'**
  String get rdLast30;

  /// No description provided for @rdAverage.
  ///
  /// In en, this message translates to:
  /// **'average {score}'**
  String rdAverage(int score);

  /// No description provided for @rdLegendHigh.
  ///
  /// In en, this message translates to:
  /// **'High 67+'**
  String get rdLegendHigh;

  /// No description provided for @rdLegendModerate.
  ///
  /// In en, this message translates to:
  /// **'Moderate 34–66'**
  String get rdLegendModerate;

  /// No description provided for @rdLegendLow.
  ///
  /// In en, this message translates to:
  /// **'Low under 34'**
  String get rdLegendLow;

  /// No description provided for @rdNoScore.
  ///
  /// In en, this message translates to:
  /// **'No Readiness for this day. It needs your heart data with a few weeks of nights, or the morning check-in.'**
  String get rdNoScore;

  /// No description provided for @rdInfo.
  ///
  /// In en, this message translates to:
  /// **'Readiness says how recovered your body is this morning against your own normal, from 1 to 100: heart rate variability, night heart rate, last night\'s Sleep score and your check-in, each weighted. Breathing, temperature and SpO₂ outside your normal take points off; it is never medical advice.'**
  String get rdInfo;

  /// No description provided for @rdTodaysRange.
  ///
  /// In en, this message translates to:
  /// **'Today\'s range {low}–{high}'**
  String rdTodaysRange(int low, int high);

  /// No description provided for @rdTodaysRangeUpTo.
  ///
  /// In en, this message translates to:
  /// **'Today\'s range up to {high}'**
  String rdTodaysRangeUpTo(int high);

  /// No description provided for @rdPlanInRange.
  ///
  /// In en, this message translates to:
  /// **'Plan: about {strain} · in range'**
  String rdPlanInRange(int strain);

  /// No description provided for @rdPlanAbove.
  ///
  /// In en, this message translates to:
  /// **'Plan: about {strain} · above today\'s range'**
  String rdPlanAbove(int strain);

  /// No description provided for @rdPlanUnder.
  ///
  /// In en, this message translates to:
  /// **'Plan: about {strain} · under range'**
  String rdPlanUnder(int strain);

  /// No description provided for @rdPlanPlain.
  ///
  /// In en, this message translates to:
  /// **'Today\'s plan: about {strain}'**
  String rdPlanPlain(int strain);

  /// No description provided for @rdLinePushingNotRecovering.
  ///
  /// In en, this message translates to:
  /// **'A big week, and you are not recovering well.'**
  String get rdLinePushingNotRecovering;

  /// No description provided for @rdLineOverreachingNotRecovering.
  ///
  /// In en, this message translates to:
  /// **'Far above your usual week, and you are not recovering well.'**
  String get rdLineOverreachingNotRecovering;

  /// No description provided for @rdOnToday.
  ///
  /// In en, this message translates to:
  /// **'Readiness'**
  String get rdOnToday;

  /// No description provided for @rdOnTodayHint.
  ///
  /// In en, this message translates to:
  /// **'Or the check-in card until you answer'**
  String get rdOnTodayHint;

  /// No description provided for @rdAdjusts.
  ///
  /// In en, this message translates to:
  /// **'Readiness adjusts your training'**
  String get rdAdjusts;

  /// No description provided for @rdAdjustsHint.
  ///
  /// In en, this message translates to:
  /// **'Offers held weights or a lighter session on a lower day'**
  String get rdAdjustsHint;

  /// No description provided for @enEnergy.
  ///
  /// In en, this message translates to:
  /// **'Energy'**
  String get enEnergy;

  /// No description provided for @enNeeds.
  ///
  /// In en, this message translates to:
  /// **'Needs a Readiness and a wake time'**
  String get enNeeds;

  /// No description provided for @enCheckInAndStress.
  ///
  /// In en, this message translates to:
  /// **'Check-in and stress'**
  String get enCheckInAndStress;

  /// No description provided for @enCheckInAndStressHint.
  ///
  /// In en, this message translates to:
  /// **'This morning\'s answers and the stress line'**
  String get enCheckInAndStressHint;

  /// No description provided for @enEstimate.
  ///
  /// In en, this message translates to:
  /// **'Estimate'**
  String get enEstimate;

  /// No description provided for @enNow.
  ///
  /// In en, this message translates to:
  /// **'now'**
  String get enNow;

  /// No description provided for @enByTonight.
  ///
  /// In en, this message translates to:
  /// **'by tonight'**
  String get enByTonight;

  /// No description provided for @enCaption.
  ///
  /// In en, this message translates to:
  /// **'Starts at Readiness {readiness}. By tonight: with the training done and any still planned, at your usual bedtime, {bedtime}.'**
  String enCaption(int readiness, String bedtime);

  /// No description provided for @enCaptionDone.
  ///
  /// In en, this message translates to:
  /// **'Starts at Readiness {readiness}. By tonight: with today\'s activity so far, at your usual bedtime, {bedtime}.'**
  String enCaptionDone(int readiness, String bedtime);

  /// No description provided for @enCaptionNoBedtime.
  ///
  /// In en, this message translates to:
  /// **'Starts at Readiness {readiness}. By tonight appears once 3 nights give a usual bedtime.'**
  String enCaptionNoBedtime(int readiness);

  /// No description provided for @enInfoIntro.
  ///
  /// In en, this message translates to:
  /// **'An estimate of what is left in the tank right now. It starts the day at your Readiness and goes down with four things:'**
  String get enInfoIntro;

  /// No description provided for @enInfoReadiness.
  ///
  /// In en, this message translates to:
  /// **'Readiness this morning'**
  String get enInfoReadiness;

  /// No description provided for @enInfoReadinessSub.
  ///
  /// In en, this message translates to:
  /// **'the start'**
  String get enInfoReadinessSub;

  /// No description provided for @enInfoTraining.
  ///
  /// In en, this message translates to:
  /// **'Training so far'**
  String get enInfoTraining;

  /// No description provided for @enInfoTrainingSub.
  ///
  /// In en, this message translates to:
  /// **'Strain {strain} × 0.45'**
  String enInfoTrainingSub(int strain);

  /// No description provided for @enInfoStress.
  ///
  /// In en, this message translates to:
  /// **'Stress'**
  String get enInfoStress;

  /// No description provided for @enInfoStressSub.
  ///
  /// In en, this message translates to:
  /// **'answer {answer}: only 3 and up take points'**
  String enInfoStressSub(int answer);

  /// No description provided for @enInfoStressNone.
  ///
  /// In en, this message translates to:
  /// **'no check-in today: nothing taken'**
  String get enInfoStressNone;

  /// No description provided for @enInfoAwake.
  ///
  /// In en, this message translates to:
  /// **'Hours awake'**
  String get enInfoAwake;

  /// No description provided for @enInfoAwakeSub.
  ///
  /// In en, this message translates to:
  /// **'{hours} h: 2.5 an hour after the first 8'**
  String enInfoAwakeSub(String hours);

  /// No description provided for @enInfoNow.
  ///
  /// In en, this message translates to:
  /// **'Now, {time}'**
  String enInfoNow(String time);

  /// No description provided for @enInfoTotal.
  ///
  /// In en, this message translates to:
  /// **'= {value}'**
  String enInfoTotal(int value);

  /// No description provided for @enInfoMinus.
  ///
  /// In en, this message translates to:
  /// **'−{value}'**
  String enInfoMinus(String value);

  /// No description provided for @enInfoTonight.
  ///
  /// In en, this message translates to:
  /// **'By tonight is the same sum at your usual bedtime, {bedtime}, with the Strain of what you trained and what is still planned: Strain {strain}, so {value}.'**
  String enInfoTonight(String bedtime, int strain, int value);

  /// No description provided for @enInfoTonightDone.
  ///
  /// In en, this message translates to:
  /// **'By tonight is the same sum at your usual bedtime, {bedtime}, with the Strain of today\'s activity so far: Strain {strain}, so {value}.'**
  String enInfoTonightDone(String bedtime, int strain, int value);

  /// No description provided for @enInfoTonightNone.
  ///
  /// In en, this message translates to:
  /// **'By tonight is the same sum at your usual bedtime. It needs at least 3 nights with a bedtime.'**
  String get enInfoTonightNone;

  /// No description provided for @enInfoFoot.
  ///
  /// In en, this message translates to:
  /// **'An estimate, not a measurement.'**
  String get enInfoFoot;

  /// No description provided for @enGotIt.
  ///
  /// In en, this message translates to:
  /// **'Got it'**
  String get enGotIt;

  /// No description provided for @enInfoLabel.
  ///
  /// In en, this message translates to:
  /// **'About Energy'**
  String get enInfoLabel;

  /// No description provided for @stTitle.
  ///
  /// In en, this message translates to:
  /// **'Stress, 14 days'**
  String get stTitle;

  /// No description provided for @stAverage.
  ///
  /// In en, this message translates to:
  /// **'average {value} · 1 calm, 5 very stressed'**
  String stAverage(String value);

  /// No description provided for @stToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get stToday;

  /// No description provided for @stChartLabel.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Stress over 14 days: 1 answer, average {average}} other{Stress over 14 days: {count} answers, average {average}}}'**
  String stChartLabel(int count, String average);

  /// No description provided for @enNeedsCheckIn.
  ///
  /// In en, this message translates to:
  /// **'Needs the check-in'**
  String get enNeedsCheckIn;

  /// No description provided for @bmRestingHr.
  ///
  /// In en, this message translates to:
  /// **'Resting heart rate'**
  String get bmRestingHr;

  /// No description provided for @bmHrvTitle.
  ///
  /// In en, this message translates to:
  /// **'Heart rate variability'**
  String get bmHrvTitle;

  /// No description provided for @bmBreathingTitle.
  ///
  /// In en, this message translates to:
  /// **'Breathing rate'**
  String get bmBreathingTitle;

  /// No description provided for @bmTyped.
  ///
  /// In en, this message translates to:
  /// **'typed'**
  String get bmTyped;

  /// No description provided for @bmLogged.
  ///
  /// In en, this message translates to:
  /// **'logged'**
  String get bmLogged;

  /// No description provided for @bmFromCheckIn.
  ///
  /// In en, this message translates to:
  /// **'Typed into your morning check-in'**
  String get bmFromCheckIn;

  /// No description provided for @bmSubHrv.
  ///
  /// In en, this message translates to:
  /// **'{kind}, during sleep'**
  String bmSubHrv(String kind);

  /// No description provided for @bmSubResting.
  ///
  /// In en, this message translates to:
  /// **'Resting heart rate from the health store'**
  String get bmSubResting;

  /// No description provided for @bmSubNight.
  ///
  /// In en, this message translates to:
  /// **'During sleep'**
  String get bmSubNight;

  /// No description provided for @bmSubTemperatureDeviation.
  ///
  /// In en, this message translates to:
  /// **'During sleep, against the device\'s own baseline'**
  String get bmSubTemperatureDeviation;

  /// No description provided for @bmSubAsleep.
  ///
  /// In en, this message translates to:
  /// **'The main sleep of each night'**
  String get bmSubAsleep;

  /// No description provided for @bmSubHealthStore.
  ///
  /// In en, this message translates to:
  /// **'From the health store'**
  String get bmSubHealthStore;

  /// No description provided for @bmAboutTitle.
  ///
  /// In en, this message translates to:
  /// **'About this number'**
  String get bmAboutTitle;

  /// No description provided for @bmAboutHrv.
  ///
  /// In en, this message translates to:
  /// **'HRV moves from night to night with sleep, training, travel and stress; the trend tells more than one night. Apple Health records SDNN and Android records RMSSD, so compare it only with your own.'**
  String get bmAboutHrv;

  /// No description provided for @bmAboutNightHr.
  ///
  /// In en, this message translates to:
  /// **'Your average heart rate while asleep, or the resting heart rate when the night has none. A few beats over your normal often follows a hard day, a late meal or a short night.'**
  String get bmAboutNightHr;

  /// No description provided for @bmAboutBreathing.
  ///
  /// In en, this message translates to:
  /// **'Breaths a minute while asleep, a number that stays steady for most people. A night well over your normal stands out more than the number itself.'**
  String get bmAboutBreathing;

  /// No description provided for @bmAboutSpo2.
  ///
  /// In en, this message translates to:
  /// **'How much oxygen your blood carries while asleep, as your watch measures it. It moves little from night to night, so compare it with your own normal.'**
  String get bmAboutSpo2;

  /// No description provided for @bmAboutTemperature.
  ///
  /// In en, this message translates to:
  /// **'Your temperature while asleep, as the watch measures it. Small changes against your own normal tell more than the number itself.'**
  String get bmAboutTemperature;

  /// No description provided for @bmAboutAsleep.
  ///
  /// In en, this message translates to:
  /// **'The time asleep in the main sleep of each night, from your watch or the night you logged. It is marked only under 90 % of the sleep you needed that night.'**
  String get bmAboutAsleep;

  /// No description provided for @bmAboutVo2max.
  ///
  /// In en, this message translates to:
  /// **'An estimate of your aerobic fitness, made by your watch from walks, runs and heart rate. It moves slowly, over weeks of cardio.'**
  String get bmAboutVo2max;

  /// No description provided for @bmAboutSteps.
  ///
  /// In en, this message translates to:
  /// **'The steps of each day, as the health store counts them. Days vary a lot, so the average says more than one day.'**
  String get bmAboutSteps;

  /// No description provided for @bmAboutActiveEnergy.
  ///
  /// In en, this message translates to:
  /// **'The energy burned by moving, rest left out, as the health store counts it. Days vary a lot, so the average says more than one day.'**
  String get bmAboutActiveEnergy;

  /// No description provided for @bmSevenDay.
  ///
  /// In en, this message translates to:
  /// **'7-day {value}'**
  String bmSevenDay(String value);

  /// No description provided for @bmNeeded.
  ///
  /// In en, this message translates to:
  /// **'needed {value}'**
  String bmNeeded(String value);

  /// No description provided for @bmNormal.
  ///
  /// In en, this message translates to:
  /// **'normal {range}'**
  String bmNormal(String range);

  /// No description provided for @bmNoNormalYet.
  ///
  /// In en, this message translates to:
  /// **'{nights, plural, =1{No normal yet · 1 of 7 days} other{No normal yet · {nights} of 7 days}}'**
  String bmNoNormalYet(int nights);

  /// No description provided for @bmSpanDays.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 day} other{{count} days}}'**
  String bmSpanDays(int count);

  /// No description provided for @bmSpanMonths.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 month} other{{count} months}}'**
  String bmSpanMonths(int count);

  /// No description provided for @bmNoValues.
  ///
  /// In en, this message translates to:
  /// **'No values in this range.'**
  String get bmNoValues;

  /// No description provided for @bmLatest.
  ///
  /// In en, this message translates to:
  /// **'latest'**
  String get bmLatest;

  /// No description provided for @bmAverage.
  ///
  /// In en, this message translates to:
  /// **'average'**
  String get bmAverage;

  /// No description provided for @bmLowest.
  ///
  /// In en, this message translates to:
  /// **'lowest'**
  String get bmLowest;

  /// No description provided for @bmHighest.
  ///
  /// In en, this message translates to:
  /// **'highest'**
  String get bmHighest;

  /// No description provided for @bmDays.
  ///
  /// In en, this message translates to:
  /// **'days'**
  String get bmDays;

  /// No description provided for @bmChartLabel.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 day with a value, average {average}, lowest {lowest}, highest {highest}} other{{count} days with a value, average {average}, lowest {lowest}, highest {highest}}}'**
  String bmChartLabel(int count, String average, String lowest, String highest);

  /// No description provided for @bmLegendWeek.
  ///
  /// In en, this message translates to:
  /// **'One bar a week: the mean of its days, weeks counted back from the latest'**
  String get bmLegendWeek;

  /// No description provided for @bmLegendNormal.
  ///
  /// In en, this message translates to:
  /// **'Your normal as it stood each day: mean ± 1 sd of the 60 days before'**
  String get bmLegendNormal;

  /// No description provided for @bmLegendNeeded.
  ///
  /// In en, this message translates to:
  /// **'From 90 % of the sleep you needed that night'**
  String get bmLegendNeeded;

  /// No description provided for @bmLegendWorse.
  ///
  /// In en, this message translates to:
  /// **'Outside your normal, on the worse side'**
  String get bmLegendWorse;

  /// No description provided for @bmSevenDayAverage.
  ///
  /// In en, this message translates to:
  /// **'7-day average {value}'**
  String bmSevenDayAverage(String value);

  /// No description provided for @bmInRange.
  ///
  /// In en, this message translates to:
  /// **'In your normal range'**
  String get bmInRange;

  /// No description provided for @bmBelowNormal.
  ///
  /// In en, this message translates to:
  /// **'Below your normal'**
  String get bmBelowNormal;

  /// No description provided for @bmAboveNormal.
  ///
  /// In en, this message translates to:
  /// **'Above your normal'**
  String get bmAboveNormal;

  /// No description provided for @bmEnoughSleep.
  ///
  /// In en, this message translates to:
  /// **'Enough sleep'**
  String get bmEnoughSleep;

  /// No description provided for @bmShortOfSleep.
  ///
  /// In en, this message translates to:
  /// **'Short of sleep needed'**
  String get bmShortOfSleep;

  /// No description provided for @baTitle.
  ///
  /// In en, this message translates to:
  /// **'Biological age'**
  String get baTitle;

  /// No description provided for @baEstimate.
  ///
  /// In en, this message translates to:
  /// **'Estimate'**
  String get baEstimate;

  /// No description provided for @baSubtitle.
  ///
  /// In en, this message translates to:
  /// **'An estimate from your sleep, heart and training habits'**
  String get baSubtitle;

  /// No description provided for @baYears.
  ///
  /// In en, this message translates to:
  /// **'years'**
  String get baYears;

  /// No description provided for @baYr.
  ///
  /// In en, this message translates to:
  /// **'yr'**
  String get baYr;

  /// No description provided for @baYourAge.
  ///
  /// In en, this message translates to:
  /// **'your age {age}'**
  String baYourAge(int age);

  /// No description provided for @baUnderAge.
  ///
  /// In en, this message translates to:
  /// **'{gap} years under your age of {age}'**
  String baUnderAge(String gap, int age);

  /// No description provided for @baOverAge.
  ///
  /// In en, this message translates to:
  /// **'{gap} years over your age of {age}'**
  String baOverAge(String gap, int age);

  /// No description provided for @baSameAsAge.
  ///
  /// In en, this message translates to:
  /// **'the same as your age of {age}'**
  String baSameAsAge(int age);

  /// No description provided for @baCardFoot.
  ///
  /// In en, this message translates to:
  /// **'From your sleep, heart and training habits of the last 30 days.'**
  String get baCardFoot;

  /// No description provided for @baTooLittle.
  ///
  /// In en, this message translates to:
  /// **'{nights, plural, =0{Not enough to estimate yet: it needs {needed} days with a sleep value.} =1{Not enough to estimate yet: 1 of {needed} days with a sleep value.} other{Not enough to estimate yet: {nights} of {needed} days with a sleep value.}}'**
  String baTooLittle(int nights, int needed);

  /// No description provided for @baNeedsBirthYear.
  ///
  /// In en, this message translates to:
  /// **'It needs your birth year. Add it where your heart rate zones are set.'**
  String get baNeedsBirthYear;

  /// No description provided for @baNeedsBirthYearBody.
  ///
  /// In en, this message translates to:
  /// **'It needs your birth year. Add it in Profile, under Body.'**
  String get baNeedsBirthYearBody;

  /// No description provided for @baNeedsBirthYearShort.
  ///
  /// In en, this message translates to:
  /// **'Needs your birth year'**
  String get baNeedsBirthYearShort;

  /// No description provided for @baAddBirthYear.
  ///
  /// In en, this message translates to:
  /// **'Add your birth year'**
  String get baAddBirthYear;

  /// No description provided for @baHabitsRead.
  ///
  /// In en, this message translates to:
  /// **'Your habits read as {gap}.'**
  String baHabitsRead(String gap);

  /// No description provided for @baBuiltFrom.
  ///
  /// In en, this message translates to:
  /// **'Built from the last 30 days: {nights}, {heart}, {checkIns}; training from the last 14 days.'**
  String baBuiltFrom(String nights, String heart, String checkIns);

  /// No description provided for @baNights.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 night} other{{count} nights}}'**
  String baNights(int count);

  /// No description provided for @baHeartDays.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 day of heart data} other{{count} days of heart data}}'**
  String baHeartDays(int count);

  /// No description provided for @baCheckIns.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 check-in} other{{count} check-ins}}'**
  String baCheckIns(int count);

  /// No description provided for @baWhatMoves.
  ///
  /// In en, this message translates to:
  /// **'What moves it'**
  String get baWhatMoves;

  /// No description provided for @baWillUse.
  ///
  /// In en, this message translates to:
  /// **'What it will use'**
  String get baWillUse;

  /// No description provided for @baLeftOut.
  ///
  /// In en, this message translates to:
  /// **'left out'**
  String get baLeftOut;

  /// No description provided for @baActivity.
  ///
  /// In en, this message translates to:
  /// **'Activity'**
  String get baActivity;

  /// No description provided for @baStrength.
  ///
  /// In en, this message translates to:
  /// **'Strength'**
  String get baStrength;

  /// No description provided for @baStress.
  ///
  /// In en, this message translates to:
  /// **'Stress'**
  String get baStress;

  /// No description provided for @baSleepInput.
  ///
  /// In en, this message translates to:
  /// **'{hours} h a night'**
  String baSleepInput(String hours);

  /// No description provided for @baSleepInRange.
  ///
  /// In en, this message translates to:
  /// **'{hours} h a night, between 7 and 9'**
  String baSleepInRange(String hours);

  /// No description provided for @baHeartInput.
  ///
  /// In en, this message translates to:
  /// **'{bpm} bpm, 30-day mean'**
  String baHeartInput(String bpm);

  /// No description provided for @baHrvInput.
  ///
  /// In en, this message translates to:
  /// **'{ms} ms against {expected} expected at {age}'**
  String baHrvInput(String ms, String expected, int age);

  /// No description provided for @baActivityInput.
  ///
  /// In en, this message translates to:
  /// **'{minutes} min of training a week'**
  String baActivityInput(String minutes);

  /// No description provided for @baStrengthInput.
  ///
  /// In en, this message translates to:
  /// **'Lifting {days} days a week'**
  String baStrengthInput(String days);

  /// No description provided for @baStrengthOne.
  ///
  /// In en, this message translates to:
  /// **'Lifting 1 day a week'**
  String get baStrengthOne;

  /// No description provided for @baStrengthNone.
  ///
  /// In en, this message translates to:
  /// **'No lifting days in the last 14'**
  String get baStrengthNone;

  /// No description provided for @baStressInput.
  ///
  /// In en, this message translates to:
  /// **'Check-in average {value}'**
  String baStressInput(String value);

  /// No description provided for @baNeedsSleep.
  ///
  /// In en, this message translates to:
  /// **'Needs 7 nights from a watch or the check-in'**
  String get baNeedsSleep;

  /// No description provided for @baNeedsHeart.
  ///
  /// In en, this message translates to:
  /// **'Needs a watch, or a resting heart rate typed into the check-in'**
  String get baNeedsHeart;

  /// No description provided for @baNeedsHrv.
  ///
  /// In en, this message translates to:
  /// **'Needs a watch, or HRV typed into the check-in'**
  String get baNeedsHrv;

  /// No description provided for @baNeedsStress.
  ///
  /// In en, this message translates to:
  /// **'Needs the check-in'**
  String get baNeedsStress;

  /// No description provided for @baNotEnough.
  ///
  /// In en, this message translates to:
  /// **'Not enough to estimate yet'**
  String get baNotEnough;

  /// No description provided for @baNotEnoughBody.
  ///
  /// In en, this message translates to:
  /// **'{have, plural, =0{It needs at least {needed} days with a sleep value. You have none: connect a health store or log your night in the morning check-in.} =1{It needs at least {needed} days with a sleep value. You have 1 so far.} other{It needs at least {needed} days with a sleep value. You have {have} so far.}}'**
  String baNotEnoughBody(int needed, int have);

  /// No description provided for @baCheckInEachMorning.
  ///
  /// In en, this message translates to:
  /// **'Check in each morning'**
  String get baCheckInEachMorning;

  /// No description provided for @baNotMedical.
  ///
  /// In en, this message translates to:
  /// **'Not a medical number. It shows how your habits move; it says nothing about your health.'**
  String get baNotMedical;

  /// No description provided for @baInfo.
  ///
  /// In en, this message translates to:
  /// **'Your calendar age plus a few years for each habit: sleep, resting heart rate, HRV for your age, minutes of training, days of lifting and check-in stress, held within 12 years either way. It is an estimate from your habits of the last weeks, not a measurement.'**
  String get baInfo;

  /// No description provided for @accountWhatSyncs.
  ///
  /// In en, this message translates to:
  /// **'What syncs'**
  String get accountWhatSyncs;

  /// No description provided for @accountWhatSyncsBody.
  ///
  /// In en, this message translates to:
  /// **'While you are signed in: your workouts with the heart rate of cardio, routines, programs, plans, exercises, gyms, notes, settings, birth year, body weight and measurements.'**
  String get accountWhatSyncsBody;

  /// No description provided for @accountWhatSyncsHealth.
  ///
  /// In en, this message translates to:
  /// **'Only if you turn it on: health data. {covers}.'**
  String accountWhatSyncsHealth(String covers);

  /// No description provided for @accountHealthSync.
  ///
  /// In en, this message translates to:
  /// **'Sync health data'**
  String get accountHealthSync;

  /// No description provided for @accountHealthSyncCovers.
  ///
  /// In en, this message translates to:
  /// **'Sleep, heart rate, HRV, breathing, blood oxygen, temperature, steps, active energy, VO2 max, scores and check-ins'**
  String get accountHealthSyncCovers;

  /// No description provided for @accountHealthAskTitle.
  ///
  /// In en, this message translates to:
  /// **'Sync health data too?'**
  String get accountHealthAskTitle;

  /// No description provided for @accountHealthAskBody.
  ///
  /// In en, this message translates to:
  /// **'Your other devices and the web can then show it. It covers sleep, heart rate, HRV, breathing, blood oxygen, temperature, steps, active energy and VO2 max from {store}, your scores and your morning check-ins, and is stored in your account. You can change this any time in Profile.'**
  String accountHealthAskBody(String store);

  /// No description provided for @accountHealthAskNo.
  ///
  /// In en, this message translates to:
  /// **'Keep it on this phone'**
  String get accountHealthAskNo;

  /// No description provided for @accountHealthOffTitle.
  ///
  /// In en, this message translates to:
  /// **'Health data no longer syncs'**
  String get accountHealthOffTitle;

  /// No description provided for @accountHealthOffBody.
  ///
  /// In en, this message translates to:
  /// **'What is already in your account stays there. To delete it, go to Profile, Wellness and tap Delete wellness data. That deletes it on this phone too.'**
  String get accountHealthOffBody;

  /// No description provided for @accountHealthOffOpen.
  ///
  /// In en, this message translates to:
  /// **'Go to Wellness'**
  String get accountHealthOffOpen;

  /// No description provided for @fcRow.
  ///
  /// In en, this message translates to:
  /// **'App focus'**
  String get fcRow;

  /// No description provided for @fcWorkouts.
  ///
  /// In en, this message translates to:
  /// **'Workouts'**
  String get fcWorkouts;

  /// No description provided for @fcWorkoutsAndWellness.
  ///
  /// In en, this message translates to:
  /// **'Workouts + Wellness'**
  String get fcWorkoutsAndWellness;

  /// No description provided for @fcWellness.
  ///
  /// In en, this message translates to:
  /// **'Wellness'**
  String get fcWellness;

  /// No description provided for @fcSheetBody.
  ///
  /// In en, this message translates to:
  /// **'Changes what the app shows. Your data stays as it is.'**
  String get fcSheetBody;

  /// No description provided for @fcCurrent.
  ///
  /// In en, this message translates to:
  /// **'Current'**
  String get fcCurrent;

  /// No description provided for @fcWorkoutsHint.
  ///
  /// In en, this message translates to:
  /// **'Plan and log your training: programs, routines, progress.'**
  String get fcWorkoutsHint;

  /// No description provided for @fcWorkoutsPrograms.
  ///
  /// In en, this message translates to:
  /// **'Programs with weeks and RIR targets'**
  String get fcWorkoutsPrograms;

  /// No description provided for @fcWorkoutsSmart.
  ///
  /// In en, this message translates to:
  /// **'Smart workouts for your gym'**
  String get fcWorkoutsSmart;

  /// No description provided for @fcWorkoutsProgress.
  ///
  /// In en, this message translates to:
  /// **'Progress and records'**
  String get fcWorkoutsProgress;

  /// No description provided for @fcAlsoWellness.
  ///
  /// In en, this message translates to:
  /// **'Also track sleep and recovery'**
  String get fcAlsoWellness;

  /// No description provided for @fcAlsoWellnessHint.
  ///
  /// In en, this message translates to:
  /// **'Readiness, sleep and energy from your watch or a morning check-in. Adds a Wellness tab.'**
  String get fcAlsoWellnessHint;

  /// No description provided for @fcKeepWellness.
  ///
  /// In en, this message translates to:
  /// **'Keep the Wellness tab'**
  String get fcKeepWellness;

  /// No description provided for @fcKeepWellnessHint.
  ///
  /// In en, this message translates to:
  /// **'Readiness, sleep and trends stay as they are now.'**
  String get fcKeepWellnessHint;

  /// No description provided for @fcWellnessHint.
  ///
  /// In en, this message translates to:
  /// **'Sleep, readiness and energy each day, without logging workouts.'**
  String get fcWellnessHint;

  /// No description provided for @fcWellnessSleep.
  ///
  /// In en, this message translates to:
  /// **'Sleep and bedtime'**
  String get fcWellnessSleep;

  /// No description provided for @fcWellnessReadiness.
  ///
  /// In en, this message translates to:
  /// **'Readiness from HRV and heart rate'**
  String get fcWellnessReadiness;

  /// No description provided for @fcWellnessCheckIn.
  ///
  /// In en, this message translates to:
  /// **'A 3-tap morning check-in'**
  String get fcWellnessCheckIn;

  /// No description provided for @fcSwitch.
  ///
  /// In en, this message translates to:
  /// **'Switch'**
  String get fcSwitch;

  /// No description provided for @fcConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Switch to Wellness?'**
  String get fcConfirmTitle;

  /// No description provided for @fcConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'The Workouts and Progress tabs will be hidden. Your workouts, routines, programs and history stay saved and keep syncing. Switch back any time and everything is where you left it.'**
  String get fcConfirmBody;

  /// No description provided for @fcConfirmNothingDeleted.
  ///
  /// In en, this message translates to:
  /// **'Nothing is deleted.'**
  String get fcConfirmNothingDeleted;

  /// No description provided for @fcBusyTitle.
  ///
  /// In en, this message translates to:
  /// **'A workout is in progress'**
  String get fcBusyTitle;

  /// No description provided for @fcBusyBody.
  ///
  /// In en, this message translates to:
  /// **'Finish or discard the workout in progress first: it lives in the tabs that would be hidden.'**
  String get fcBusyBody;

  /// No description provided for @fcBusyOpen.
  ///
  /// In en, this message translates to:
  /// **'Open workout'**
  String get fcBusyOpen;

  /// No description provided for @fcBusyClose.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get fcBusyClose;

  /// No description provided for @fcWellnessIsFocus.
  ///
  /// In en, this message translates to:
  /// **'Wellness is this app\'s focus'**
  String get fcWellnessIsFocus;

  /// No description provided for @fcWellnessIsFocusHint.
  ///
  /// In en, this message translates to:
  /// **'Always on while the app focus is Wellness'**
  String get fcWellnessIsFocusHint;

  /// No description provided for @fcChange.
  ///
  /// In en, this message translates to:
  /// **'Change'**
  String get fcChange;

  /// No description provided for @fcBodyGroup.
  ///
  /// In en, this message translates to:
  /// **'Body'**
  String get fcBodyGroup;

  /// No description provided for @fcBodyWeight.
  ///
  /// In en, this message translates to:
  /// **'Body weight and measurements'**
  String get fcBodyWeight;

  /// No description provided for @fcBodyWeightNone.
  ///
  /// In en, this message translates to:
  /// **'No weigh-ins yet'**
  String get fcBodyWeightNone;

  /// No description provided for @obWelcomeName.
  ///
  /// In en, this message translates to:
  /// **'Sore Today'**
  String get obWelcomeName;

  /// No description provided for @obWelcomeLine.
  ///
  /// In en, this message translates to:
  /// **'Train, rest and recover by your own numbers.'**
  String get obWelcomeLine;

  /// No description provided for @obGetStarted.
  ///
  /// In en, this message translates to:
  /// **'Get started'**
  String get obGetStarted;

  /// No description provided for @obFocusTitle.
  ///
  /// In en, this message translates to:
  /// **'What do you want from Sore Today?'**
  String get obFocusTitle;

  /// No description provided for @obFocusNote.
  ///
  /// In en, this message translates to:
  /// **'You can change this any time in Profile.'**
  String get obFocusNote;

  /// No description provided for @obConnectWellnessBody.
  ///
  /// In en, this message translates to:
  /// **'Sore Today reads your sleep, heart rate, HRV and activity. Nothing is written back.'**
  String get obConnectWellnessBody;

  /// No description provided for @obReadSleep.
  ///
  /// In en, this message translates to:
  /// **'Sleep'**
  String get obReadSleep;

  /// No description provided for @obReadSleepHint.
  ///
  /// In en, this message translates to:
  /// **'Stages, bedtime and wake time'**
  String get obReadSleepHint;

  /// No description provided for @obReadHeart.
  ///
  /// In en, this message translates to:
  /// **'Heart rate and HRV'**
  String get obReadHeart;

  /// No description provided for @obReadHeartHint.
  ///
  /// In en, this message translates to:
  /// **'Readiness against your own normal'**
  String get obReadHeartHint;

  /// No description provided for @obReadActivity.
  ///
  /// In en, this message translates to:
  /// **'Steps and workouts'**
  String get obReadActivity;

  /// No description provided for @obReadActivityHint.
  ///
  /// In en, this message translates to:
  /// **'Activity on Today, Strain'**
  String get obReadActivityHint;

  /// No description provided for @obReadBody.
  ///
  /// In en, this message translates to:
  /// **'Breathing, oxygen, temperature'**
  String get obReadBody;

  /// No description provided for @obReadBodyHint.
  ///
  /// In en, this message translates to:
  /// **'Early warnings, if your watch records them'**
  String get obReadBodyHint;

  /// No description provided for @obConnectNote.
  ///
  /// In en, this message translates to:
  /// **'The last 90 days are read once, so your numbers start with history.'**
  String get obConnectNote;

  /// No description provided for @obCheckInWellnessBody.
  ///
  /// In en, this message translates to:
  /// **'Three quick questions. Without a watch, add your bedtime too: the check-in is how Sore Today knows your night.'**
  String get obCheckInWellnessBody;

  /// No description provided for @obSleepGoalTitle.
  ///
  /// In en, this message translates to:
  /// **'Your sleep goal'**
  String get obSleepGoalTitle;

  /// No description provided for @obSleepGoalBody.
  ///
  /// In en, this message translates to:
  /// **'Sets how much sleep you need and your bedtime each evening.'**
  String get obSleepGoalBody;

  /// No description provided for @obSleepGoalSteps.
  ///
  /// In en, this message translates to:
  /// **'6 to 10 hours, in 15-minute steps'**
  String get obSleepGoalSteps;

  /// No description provided for @obSleepGoalNote.
  ///
  /// In en, this message translates to:
  /// **'Hard days add a little to what you need, so some nights ask for more than the goal.'**
  String get obSleepGoalNote;

  /// No description provided for @obSleepGoalLess.
  ///
  /// In en, this message translates to:
  /// **'Less sleep'**
  String get obSleepGoalLess;

  /// No description provided for @obSleepGoalMore.
  ///
  /// In en, this message translates to:
  /// **'More sleep'**
  String get obSleepGoalMore;

  /// No description provided for @obReadyTitle.
  ///
  /// In en, this message translates to:
  /// **'You\'re set'**
  String get obReadyTitle;

  /// No description provided for @obReadyBody.
  ///
  /// In en, this message translates to:
  /// **'Here is what fills in, and when.'**
  String get obReadyBody;

  /// No description provided for @obReadyReading.
  ///
  /// In en, this message translates to:
  /// **'Reading 90 days of sleep and heart data'**
  String get obReadyReading;

  /// No description provided for @obReadyReadingHint.
  ///
  /// In en, this message translates to:
  /// **'You can go on meanwhile'**
  String get obReadyReadingHint;

  /// No description provided for @obReadyRead.
  ///
  /// In en, this message translates to:
  /// **'90 days of sleep and heart data read'**
  String get obReadyRead;

  /// No description provided for @obReadyReadHint.
  ///
  /// In en, this message translates to:
  /// **'Your history is in'**
  String get obReadyReadHint;

  /// No description provided for @obReadyHealth.
  ///
  /// In en, this message translates to:
  /// **'Sleep and heart data'**
  String get obReadyHealth;

  /// No description provided for @obReadyCheckIn.
  ///
  /// In en, this message translates to:
  /// **'First check-in tomorrow morning'**
  String get obReadyCheckIn;

  /// No description provided for @obReadyCheckInHint.
  ///
  /// In en, this message translates to:
  /// **'Or now, to log last night'**
  String get obReadyCheckInHint;

  /// No description provided for @obReadyNormal.
  ///
  /// In en, this message translates to:
  /// **'Your normal takes about a week'**
  String get obReadyNormal;

  /// No description provided for @obReadyNormalHint.
  ///
  /// In en, this message translates to:
  /// **'Readiness compares you with yourself, from 7 nights on'**
  String get obReadyNormalHint;

  /// No description provided for @obOpenToday.
  ///
  /// In en, this message translates to:
  /// **'Open Today'**
  String get obOpenToday;

  /// No description provided for @wlSyncHintWellness.
  ///
  /// In en, this message translates to:
  /// **'Reads sleep, heart and activity data; asks before writing anything back'**
  String get wlSyncHintWellness;

  /// No description provided for @wtFirstTitle.
  ///
  /// In en, this message translates to:
  /// **'Your first morning is tomorrow'**
  String get wtFirstTitle;

  /// No description provided for @wtFirstBodyWatch.
  ///
  /// In en, this message translates to:
  /// **'Wear your watch tonight. Here is what fills in, and when.'**
  String get wtFirstBodyWatch;

  /// No description provided for @wtCheckInNow.
  ///
  /// In en, this message translates to:
  /// **'Check in now'**
  String get wtCheckInNow;

  /// No description provided for @wtNoNightTitle.
  ///
  /// In en, this message translates to:
  /// **'Last night isn\'t in yet'**
  String get wtNoNightTitle;

  /// No description provided for @wtNoNightBodyWatch.
  ///
  /// In en, this message translates to:
  /// **'It fills in when your watch syncs with {store}.'**
  String wtNoNightBodyWatch(String store);

  /// No description provided for @wtNoNightBodyCheckIn.
  ///
  /// In en, this message translates to:
  /// **'Check in to log last night and get today\'s number.'**
  String get wtNoNightBodyCheckIn;

  /// No description provided for @wtSetupEyebrow.
  ///
  /// In en, this message translates to:
  /// **'Get started'**
  String get wtSetupEyebrow;

  /// No description provided for @wtSetupTitle.
  ///
  /// In en, this message translates to:
  /// **'Choose how Sore Today learns about your day'**
  String get wtSetupTitle;

  /// No description provided for @wtSetupBody.
  ///
  /// In en, this message translates to:
  /// **'Either is enough. Both give the fullest picture.'**
  String get wtSetupBody;

  /// No description provided for @wtSetupConnect.
  ///
  /// In en, this message translates to:
  /// **'Connect {store}'**
  String wtSetupConnect(String store);

  /// No description provided for @wtSetupConnectHint.
  ///
  /// In en, this message translates to:
  /// **'Sleep, heart rate, HRV and steps from your watch or phone'**
  String get wtSetupConnectHint;

  /// No description provided for @wtSetupCheckIn.
  ///
  /// In en, this message translates to:
  /// **'Turn on the morning check-in'**
  String get wtSetupCheckIn;

  /// No description provided for @wtSetupCheckInHint.
  ///
  /// In en, this message translates to:
  /// **'Three taps a day, bedtime too without a watch'**
  String get wtSetupCheckInHint;

  /// No description provided for @wtFeelTitle.
  ///
  /// In en, this message translates to:
  /// **'How do you feel this morning?'**
  String get wtFeelTitle;

  /// No description provided for @wtFeelBody.
  ///
  /// In en, this message translates to:
  /// **'Three taps. The number updates.'**
  String get wtFeelBody;

  /// No description provided for @wtFactSleep.
  ///
  /// In en, this message translates to:
  /// **'Sleep'**
  String get wtFactSleep;

  /// No description provided for @wtFactSleepValue.
  ///
  /// In en, this message translates to:
  /// **'{score} · {time}'**
  String wtFactSleepValue(int score, String time);

  /// No description provided for @wtFactHrv.
  ///
  /// In en, this message translates to:
  /// **'HRV'**
  String get wtFactHrv;

  /// No description provided for @wtFactHrvValue.
  ///
  /// In en, this message translates to:
  /// **'{value} ms'**
  String wtFactHrvValue(int value);

  /// No description provided for @wtFactNightHr.
  ///
  /// In en, this message translates to:
  /// **'Night HR'**
  String get wtFactNightHr;

  /// No description provided for @wtFactNightHrValue.
  ///
  /// In en, this message translates to:
  /// **'{value} bpm'**
  String wtFactNightHrValue(int value);

  /// No description provided for @wtFactRested.
  ///
  /// In en, this message translates to:
  /// **'Rested'**
  String get wtFactRested;

  /// No description provided for @wtFactStress.
  ///
  /// In en, this message translates to:
  /// **'Stress'**
  String get wtFactStress;

  /// No description provided for @wtLineBodySignals.
  ///
  /// In en, this message translates to:
  /// **'Your body is signalling strain. Keep today easy and sleep early.'**
  String get wtLineBodySignals;

  /// No description provided for @wtLineLow.
  ///
  /// In en, this message translates to:
  /// **'Low readiness. A light day and an early night help most.'**
  String get wtLineLow;

  /// No description provided for @wtLineOverreaching.
  ///
  /// In en, this message translates to:
  /// **'A big week behind you. Recovery is the priority today.'**
  String get wtLineOverreaching;

  /// No description provided for @wtLineSleepDebt.
  ///
  /// In en, this message translates to:
  /// **'You\'re short on sleep. Aim for bed by {time}.'**
  String wtLineSleepDebt(String time);

  /// No description provided for @wtLineSleepDebtNoTime.
  ///
  /// In en, this message translates to:
  /// **'You\'re short on sleep. An early night helps most.'**
  String get wtLineSleepDebtNoTime;

  /// No description provided for @wtLineBouncedBack.
  ///
  /// In en, this message translates to:
  /// **'Back to high. A good day for a harder effort.'**
  String get wtLineBouncedBack;

  /// No description provided for @wtTonight.
  ///
  /// In en, this message translates to:
  /// **'Tonight'**
  String get wtTonight;

  /// No description provided for @wtInBedBy.
  ///
  /// In en, this message translates to:
  /// **'In bed by {time}'**
  String wtInBedBy(String time);

  /// No description provided for @wtNeedTonight.
  ///
  /// In en, this message translates to:
  /// **'{time} of sleep'**
  String wtNeedTonight(String time);

  /// No description provided for @wtTonightFor.
  ///
  /// In en, this message translates to:
  /// **'for {time} of sleep'**
  String wtTonightFor(String time);

  /// No description provided for @wtTonightDebt.
  ///
  /// In en, this message translates to:
  /// **'debt {time}'**
  String wtTonightDebt(String time);

  /// No description provided for @wtTonightNoDebt.
  ///
  /// In en, this message translates to:
  /// **'no sleep debt'**
  String get wtTonightNoDebt;

  /// No description provided for @wtActivity.
  ///
  /// In en, this message translates to:
  /// **'Activity today'**
  String get wtActivity;

  /// No description provided for @wtSteps.
  ///
  /// In en, this message translates to:
  /// **'Steps'**
  String get wtSteps;

  /// No description provided for @wtActiveEnergy.
  ///
  /// In en, this message translates to:
  /// **'Active energy'**
  String get wtActiveEnergy;

  /// No description provided for @wtKcal.
  ///
  /// In en, this message translates to:
  /// **'kcal'**
  String get wtKcal;

  /// No description provided for @wtStrainSoFar.
  ///
  /// In en, this message translates to:
  /// **'Strain {value}'**
  String wtStrainSoFar(int value);

  /// No description provided for @wtLogActivity.
  ///
  /// In en, this message translates to:
  /// **'Log an activity'**
  String get wtLogActivity;

  /// No description provided for @wtBody.
  ///
  /// In en, this message translates to:
  /// **'Body'**
  String get wtBody;

  /// No description provided for @wtSoreness.
  ///
  /// In en, this message translates to:
  /// **'Soreness'**
  String get wtSoreness;

  /// No description provided for @wtYourCheckIn.
  ///
  /// In en, this message translates to:
  /// **'your check-in'**
  String get wtYourCheckIn;

  /// No description provided for @wtBodyWeight.
  ///
  /// In en, this message translates to:
  /// **'Body weight'**
  String get wtBodyWeight;

  /// No description provided for @wtNoWeight.
  ///
  /// In en, this message translates to:
  /// **'No weigh-in yet'**
  String get wtNoWeight;

  /// No description provided for @wtWeek.
  ///
  /// In en, this message translates to:
  /// **'This week'**
  String get wtWeek;

  /// No description provided for @wtWeekKey.
  ///
  /// In en, this message translates to:
  /// **'Dot: Readiness · number: hours asleep'**
  String get wtWeekKey;

  /// No description provided for @wtConnectTitle.
  ///
  /// In en, this message translates to:
  /// **'Measured sleep and heart data'**
  String get wtConnectTitle;

  /// No description provided for @wtConnectBody.
  ///
  /// In en, this message translates to:
  /// **'Connect {store} to add sleep stages, HRV and steps from your watch or phone.'**
  String wtConnectBody(String store);

  /// No description provided for @wtConnect.
  ///
  /// In en, this message translates to:
  /// **'Connect'**
  String get wtConnect;

  /// No description provided for @wtNotNow.
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get wtNotNow;

  /// No description provided for @wtOpenTitle.
  ///
  /// In en, this message translates to:
  /// **'A workout is still open'**
  String get wtOpenTitle;

  /// No description provided for @wtOpenBody.
  ///
  /// In en, this message translates to:
  /// **'{name} is in progress. End it to save it to your history; workouts stay hidden in Wellness focus.'**
  String wtOpenBody(String name);

  /// No description provided for @wtTrackLive.
  ///
  /// In en, this message translates to:
  /// **'Track it live in Workouts focus'**
  String get wtTrackLive;

  /// No description provided for @wtTonightSetting.
  ///
  /// In en, this message translates to:
  /// **'Tonight'**
  String get wtTonightSetting;

  /// No description provided for @wtTonightSettingHint.
  ///
  /// In en, this message translates to:
  /// **'Your bedtime and sleep debt for tonight'**
  String get wtTonightSettingHint;

  /// No description provided for @wtActivitySetting.
  ///
  /// In en, this message translates to:
  /// **'Activity today'**
  String get wtActivitySetting;

  /// No description provided for @wtActivitySettingHint.
  ///
  /// In en, this message translates to:
  /// **'Steps, active energy and today\'s sessions'**
  String get wtActivitySettingHint;

  /// No description provided for @wtrOverline.
  ///
  /// In en, this message translates to:
  /// **'Trends and history'**
  String get wtrOverline;

  /// No description provided for @wtrAverageDays.
  ///
  /// In en, this message translates to:
  /// **'{days}-day average'**
  String wtrAverageDays(int days);

  /// No description provided for @wtrAverageMonths.
  ///
  /// In en, this message translates to:
  /// **'{months}-month average'**
  String wtrAverageMonths(int months);

  /// No description provided for @wtrNormal.
  ///
  /// In en, this message translates to:
  /// **'normal {low}–{high}'**
  String wtrNormal(int low, int high);

  /// No description provided for @wtrNoneInRange.
  ///
  /// In en, this message translates to:
  /// **'No days in this range'**
  String get wtrNoneInRange;

  /// No description provided for @wtrOneDay.
  ///
  /// In en, this message translates to:
  /// **'The line starts with a second day'**
  String get wtrOneDay;

  /// No description provided for @wtrSleepScore.
  ///
  /// In en, this message translates to:
  /// **'Sleep score'**
  String get wtrSleepScore;

  /// No description provided for @wtrActiveDays.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No training} =1{1 active day} other{{count} active days}}'**
  String wtrActiveDays(int count);

  /// No description provided for @wtrSleepTiming.
  ///
  /// In en, this message translates to:
  /// **'Sleep timing'**
  String get wtrSleepTiming;

  /// No description provided for @wtrSleepTimingDetail.
  ///
  /// In en, this message translates to:
  /// **'bedtime to wake time'**
  String get wtrSleepTimingDetail;

  /// No description provided for @wtrAsleepAgainst.
  ///
  /// In en, this message translates to:
  /// **'{asleep} asleep · {needed} needed'**
  String wtrAsleepAgainst(String asleep, String needed);

  /// No description provided for @wtrNoNights.
  ///
  /// In en, this message translates to:
  /// **'No nights in this range'**
  String get wtrNoNights;

  /// No description provided for @wtrBedtimeSpread.
  ///
  /// In en, this message translates to:
  /// **'Bedtime ±{minutes} min'**
  String wtrBedtimeSpread(int minutes);

  /// No description provided for @wtrWakeSpread.
  ///
  /// In en, this message translates to:
  /// **'Wake ±{minutes} min'**
  String wtrWakeSpread(int minutes);

  /// No description provided for @wtrBankShort.
  ///
  /// In en, this message translates to:
  /// **'Bank {time} short'**
  String wtrBankShort(String time);

  /// No description provided for @wtrBankAhead.
  ///
  /// In en, this message translates to:
  /// **'Bank {time} ahead'**
  String wtrBankAhead(String time);

  /// No description provided for @wtrBankEven.
  ///
  /// In en, this message translates to:
  /// **'Bank even'**
  String get wtrBankEven;

  /// No description provided for @wtrCheckIn.
  ///
  /// In en, this message translates to:
  /// **'Check-in'**
  String get wtrCheckIn;

  /// No description provided for @wtrCheckInDetail.
  ///
  /// In en, this message translates to:
  /// **'1 = low · 5 = high'**
  String get wtrCheckInDetail;

  /// No description provided for @wtrBodyNote.
  ///
  /// In en, this message translates to:
  /// **'Weight, measurements, photos'**
  String get wtrBodyNote;

  /// No description provided for @wtrLatest.
  ///
  /// In en, this message translates to:
  /// **'latest'**
  String get wtrLatest;

  /// No description provided for @wtrDays.
  ///
  /// In en, this message translates to:
  /// **'Days'**
  String get wtrDays;

  /// No description provided for @wtrDayScores.
  ///
  /// In en, this message translates to:
  /// **'R {readiness} · S {sleep}'**
  String wtrDayScores(String readiness, String sleep);

  /// No description provided for @wtrDayScoresSpoken.
  ///
  /// In en, this message translates to:
  /// **'Readiness {readiness}, Sleep {sleep}'**
  String wtrDayScoresSpoken(String readiness, String sleep);

  /// No description provided for @wtrCheckedIn.
  ///
  /// In en, this message translates to:
  /// **'Checked in'**
  String get wtrCheckedIn;

  /// No description provided for @wtrNoCheckIn.
  ///
  /// In en, this message translates to:
  /// **'No check-in'**
  String get wtrNoCheckIn;

  /// No description provided for @wtrShowAll.
  ///
  /// In en, this message translates to:
  /// **'Show all {count}'**
  String wtrShowAll(int count);

  /// No description provided for @wtrDaySubtitle.
  ///
  /// In en, this message translates to:
  /// **'A day from the history'**
  String get wtrDaySubtitle;

  /// No description provided for @wtrActivity.
  ///
  /// In en, this message translates to:
  /// **'Activity'**
  String get wtrActivity;

  /// No description provided for @wtrSteps.
  ///
  /// In en, this message translates to:
  /// **'{steps} steps'**
  String wtrSteps(String steps);

  /// No description provided for @wtrKcal.
  ///
  /// In en, this message translates to:
  /// **'{kcal} kcal'**
  String wtrKcal(String kcal);

  /// No description provided for @coachManagesPlan.
  ///
  /// In en, this message translates to:
  /// **'{coach} manages your plan'**
  String coachManagesPlan(String coach);

  /// No description provided for @coachManagesPlanBody.
  ///
  /// In en, this message translates to:
  /// **'Your coach changes your programs, routines and planned sessions. You log workouts and move through the program as usual.'**
  String get coachManagesPlanBody;

  /// No description provided for @coachPlanReadOnly.
  ///
  /// In en, this message translates to:
  /// **'Only your coach can change this'**
  String get coachPlanReadOnly;

  /// No description provided for @coachChangeNotKept.
  ///
  /// In en, this message translates to:
  /// **'Change not kept: {coach} manages your plan'**
  String coachChangeNotKept(String coach);

  /// No description provided for @coachChangeNotKeptNoName.
  ///
  /// In en, this message translates to:
  /// **'Change not kept: your coach manages your plan'**
  String get coachChangeNotKeptNoName;

  /// No description provided for @obServerTitle.
  ///
  /// In en, this message translates to:
  /// **'Where your data lives'**
  String get obServerTitle;

  /// No description provided for @obServerHint.
  ///
  /// In en, this message translates to:
  /// **'You can change this later in Settings, Account.'**
  String get obServerHint;

  /// No description provided for @serverDeviceOnly.
  ///
  /// In en, this message translates to:
  /// **'This device only'**
  String get serverDeviceOnly;

  /// No description provided for @serverDeviceOnlyHint.
  ///
  /// In en, this message translates to:
  /// **'No account. Your training stays on this phone; a backup file keeps it safe.'**
  String get serverDeviceOnlyHint;

  /// No description provided for @serverDefault.
  ///
  /// In en, this message translates to:
  /// **'Sore Today server'**
  String get serverDefault;

  /// No description provided for @serverDefaultHint.
  ///
  /// In en, this message translates to:
  /// **'Sync across devices, the web portal, MCP and the API. You sign in next.'**
  String get serverDefaultHint;

  /// No description provided for @serverOther.
  ///
  /// In en, this message translates to:
  /// **'Another server'**
  String get serverOther;

  /// No description provided for @serverOtherHint.
  ///
  /// In en, this message translates to:
  /// **'A Sore Today server someone else runs. You enter its address.'**
  String get serverOtherHint;

  /// No description provided for @serverOtherCurrent.
  ///
  /// In en, this message translates to:
  /// **'{name} · {host}'**
  String serverOtherCurrent(String name, String host);

  /// No description provided for @serverAddressTitle.
  ///
  /// In en, this message translates to:
  /// **'Server address'**
  String get serverAddressTitle;

  /// No description provided for @serverAddressBody.
  ///
  /// In en, this message translates to:
  /// **'The address of the server\'s API, as its operator gave it to you.'**
  String get serverAddressBody;

  /// No description provided for @serverAddressHint.
  ///
  /// In en, this message translates to:
  /// **'soretoday.example.com'**
  String get serverAddressHint;

  /// No description provided for @serverAddressCheck.
  ///
  /// In en, this message translates to:
  /// **'Check server'**
  String get serverAddressCheck;

  /// No description provided for @serverConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Connect to {name}?'**
  String serverConfirmTitle(String name);

  /// No description provided for @serverConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'{host} will hold your account and the training you sync. You sign in there next.'**
  String serverConfirmBody(String host);

  /// No description provided for @serverConfirm.
  ///
  /// In en, this message translates to:
  /// **'Connect'**
  String get serverConfirm;

  /// No description provided for @serverBack.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get serverBack;

  /// No description provided for @serverProblemEmpty.
  ///
  /// In en, this message translates to:
  /// **'Enter the server\'s address.'**
  String get serverProblemEmpty;

  /// No description provided for @serverProblemInvalid.
  ///
  /// In en, this message translates to:
  /// **'This is not a server address.'**
  String get serverProblemInvalid;

  /// No description provided for @serverProblemInsecure.
  ///
  /// In en, this message translates to:
  /// **'This server does not use https. Only secure servers can be added.'**
  String get serverProblemInsecure;

  /// No description provided for @serverProblemUnreachable.
  ///
  /// In en, this message translates to:
  /// **'No Sore Today server answered at this address.'**
  String get serverProblemUnreachable;

  /// No description provided for @serverProblemTooNew.
  ///
  /// In en, this message translates to:
  /// **'This server needs a newer version of the app. Update Sore Today and try again.'**
  String get serverProblemTooNew;

  /// No description provided for @serverProblemTooOld.
  ///
  /// In en, this message translates to:
  /// **'This server runs a version of Sore Today this app no longer supports.'**
  String get serverProblemTooOld;

  /// No description provided for @serverProblemNoSignIn.
  ///
  /// In en, this message translates to:
  /// **'This server does not let the app sign in.'**
  String get serverProblemNoSignIn;

  /// No description provided for @serverSwitchTitle.
  ///
  /// In en, this message translates to:
  /// **'Leave {name}?'**
  String serverSwitchTitle(String name);

  /// No description provided for @serverSwitchBody.
  ///
  /// In en, this message translates to:
  /// **'You are signed out of {name}. Your training stays on this phone and goes to the new place once you sign in there.'**
  String serverSwitchBody(String name);

  /// No description provided for @serverSwitchToDeviceBody.
  ///
  /// In en, this message translates to:
  /// **'You are signed out of {name}. Your training stays on this phone, and nothing more is synced. What {name} already holds stays there.'**
  String serverSwitchToDeviceBody(String name);

  /// No description provided for @serverSwitch.
  ///
  /// In en, this message translates to:
  /// **'Switch'**
  String get serverSwitch;

  /// No description provided for @serverSignInTitle.
  ///
  /// In en, this message translates to:
  /// **'Sign in to {name}'**
  String serverSignInTitle(String name);

  /// No description provided for @serverSignInBody.
  ///
  /// In en, this message translates to:
  /// **'Your training on this phone goes up once you are in.'**
  String get serverSignInBody;

  /// No description provided for @serverSignInLater.
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get serverSignInLater;

  /// No description provided for @accountServerTitle.
  ///
  /// In en, this message translates to:
  /// **'Where your data lives'**
  String get accountServerTitle;

  /// No description provided for @serverPageIntro.
  ///
  /// In en, this message translates to:
  /// **'One place at a time. Switching signs you out of the old server; your training stays on this phone.'**
  String get serverPageIntro;

  /// No description provided for @accountSyncNotAllowed.
  ///
  /// In en, this message translates to:
  /// **'This account does not sync to this server. Your training stays on this phone.'**
  String get accountSyncNotAllowed;

  /// No description provided for @accountNotAllowedOpen.
  ///
  /// In en, this message translates to:
  /// **'Open the account page of {name}'**
  String accountNotAllowedOpen(String name);

  /// No description provided for @shareLinkProgram.
  ///
  /// In en, this message translates to:
  /// **'Link to program'**
  String get shareLinkProgram;

  /// No description provided for @shareLinkRoutines.
  ///
  /// In en, this message translates to:
  /// **'Link to routines'**
  String get shareLinkRoutines;

  /// No description provided for @shareMyLinks.
  ///
  /// In en, this message translates to:
  /// **'My links'**
  String get shareMyLinks;

  /// No description provided for @sharePasteLink.
  ///
  /// In en, this message translates to:
  /// **'Open a link'**
  String get sharePasteLink;

  /// No description provided for @linkSheetTitle.
  ///
  /// In en, this message translates to:
  /// **'Link to “{name}”'**
  String linkSheetTitle(String name);

  /// No description provided for @linkMaking.
  ///
  /// In en, this message translates to:
  /// **'Making the link…'**
  String get linkMaking;

  /// No description provided for @linkCopy.
  ///
  /// In en, this message translates to:
  /// **'Copy'**
  String get linkCopy;

  /// No description provided for @linkCopied.
  ///
  /// In en, this message translates to:
  /// **'Link copied'**
  String get linkCopied;

  /// No description provided for @linkShare.
  ///
  /// In en, this message translates to:
  /// **'Share link'**
  String get linkShare;

  /// No description provided for @linkListed.
  ///
  /// In en, this message translates to:
  /// **'List in the public library'**
  String get linkListed;

  /// No description provided for @linkListedOn.
  ///
  /// In en, this message translates to:
  /// **'Anyone can find it in the library.'**
  String get linkListedOn;

  /// No description provided for @linkListedOff.
  ///
  /// In en, this message translates to:
  /// **'Only people with the link can open it.'**
  String get linkListedOff;

  /// No description provided for @linkSnapshot.
  ///
  /// In en, this message translates to:
  /// **'Shows the plan as it was on {date}'**
  String linkSnapshot(String date);

  /// No description provided for @linkRefresh.
  ///
  /// In en, this message translates to:
  /// **'Refresh'**
  String get linkRefresh;

  /// No description provided for @linkRefreshed.
  ///
  /// In en, this message translates to:
  /// **'The link shows the plan as it is now'**
  String get linkRefreshed;

  /// No description provided for @linkRevoke.
  ///
  /// In en, this message translates to:
  /// **'Revoke link'**
  String get linkRevoke;

  /// No description provided for @linkRevokeTitle.
  ///
  /// In en, this message translates to:
  /// **'Revoke the link to “{name}”?'**
  String linkRevokeTitle(String name);

  /// No description provided for @linkRevokeBody.
  ///
  /// In en, this message translates to:
  /// **'The page stops working for everyone who has the link. Plans already added stay where they are.'**
  String get linkRevokeBody;

  /// No description provided for @linkRevoked.
  ///
  /// In en, this message translates to:
  /// **'Link revoked'**
  String get linkRevoked;

  /// No description provided for @linkNeedsAccount.
  ///
  /// In en, this message translates to:
  /// **'Links live on a server. Sign in to an account to make one, or share the plan as a file.'**
  String get linkNeedsAccount;

  /// No description provided for @linkNotAllowed.
  ///
  /// In en, this message translates to:
  /// **'This account may not publish on this server. You can still share the plan as a file.'**
  String get linkNotAllowed;

  /// No description provided for @linkShareFile.
  ///
  /// In en, this message translates to:
  /// **'Share as a file'**
  String get linkShareFile;

  /// No description provided for @linkFailed.
  ///
  /// In en, this message translates to:
  /// **'The link could not be made. Check your connection and try again.'**
  String get linkFailed;

  /// No description provided for @linkNotOnServer.
  ///
  /// In en, this message translates to:
  /// **'This plan is not on the server yet. Wait until it syncs and try again.'**
  String get linkNotOnServer;

  /// No description provided for @linkQrLabel.
  ///
  /// In en, this message translates to:
  /// **'QR code of the link'**
  String get linkQrLabel;

  /// No description provided for @myLinksIntro.
  ///
  /// In en, this message translates to:
  /// **'Public links to your plans. Anyone with a link can open its page and add the plan.'**
  String get myLinksIntro;

  /// No description provided for @myLinksEmpty.
  ///
  /// In en, this message translates to:
  /// **'No links yet'**
  String get myLinksEmpty;

  /// No description provided for @myLinksListed.
  ///
  /// In en, this message translates to:
  /// **'In the library'**
  String get myLinksListed;

  /// No description provided for @myLinksLinkOnly.
  ///
  /// In en, this message translates to:
  /// **'Link only'**
  String get myLinksLinkOnly;

  /// No description provided for @myLinksFailed.
  ///
  /// In en, this message translates to:
  /// **'Your links could not be loaded.'**
  String get myLinksFailed;

  /// No description provided for @pasteLinkTitle.
  ///
  /// In en, this message translates to:
  /// **'Open a shared plan'**
  String get pasteLinkTitle;

  /// No description provided for @pasteLinkBody.
  ///
  /// In en, this message translates to:
  /// **'Paste the link someone sent you. It works for a plan on any Sore Today server.'**
  String get pasteLinkBody;

  /// No description provided for @pasteLinkHint.
  ///
  /// In en, this message translates to:
  /// **'https://…/p/…'**
  String get pasteLinkHint;

  /// No description provided for @pasteLinkPaste.
  ///
  /// In en, this message translates to:
  /// **'Paste'**
  String get pasteLinkPaste;

  /// No description provided for @pasteLinkOpen.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get pasteLinkOpen;

  /// No description provided for @pasteLinkInvalid.
  ///
  /// In en, this message translates to:
  /// **'This is not a link to a shared plan.'**
  String get pasteLinkInvalid;

  /// No description provided for @sharedPlanTitle.
  ///
  /// In en, this message translates to:
  /// **'Shared plan'**
  String get sharedPlanTitle;

  /// No description provided for @sharedPlanBy.
  ///
  /// In en, this message translates to:
  /// **'By {author}'**
  String sharedPlanBy(String author);

  /// No description provided for @sharedPlanWeeks.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 week} other{{count} weeks}}'**
  String sharedPlanWeeks(int count);

  /// No description provided for @sharedPlanAdd.
  ///
  /// In en, this message translates to:
  /// **'Add to my plans'**
  String get sharedPlanAdd;

  /// No description provided for @sharedPlanAddBody.
  ///
  /// In en, this message translates to:
  /// **'A copy is added next to your plans. A routine or program you added from this link before is updated.'**
  String get sharedPlanAddBody;

  /// No description provided for @sharedPlanManaged.
  ///
  /// In en, this message translates to:
  /// **'Your coach manages your plan, so they add plans to it. Send them this link.'**
  String get sharedPlanManaged;

  /// No description provided for @sharedPlanGone.
  ///
  /// In en, this message translates to:
  /// **'This link no longer works. Its owner took it down, or the address is mistyped.'**
  String get sharedPlanGone;

  /// No description provided for @sharedPlanUnreachable.
  ///
  /// In en, this message translates to:
  /// **'The plan could not be loaded. Check your connection and try again.'**
  String get sharedPlanUnreachable;

  /// No description provided for @sharedPlanUnsupported.
  ///
  /// In en, this message translates to:
  /// **'This plan needs a newer version of the app.'**
  String get sharedPlanUnsupported;

  /// No description provided for @sharedPlanRetry.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get sharedPlanRetry;

  /// No description provided for @sharedPlanReport.
  ///
  /// In en, this message translates to:
  /// **'Report this plan'**
  String get sharedPlanReport;

  /// No description provided for @sharedPlanReportByHand.
  ///
  /// In en, this message translates to:
  /// **'No mail app here. Write to {address}'**
  String sharedPlanReportByHand(String address);

  /// No description provided for @myLinksProgram.
  ///
  /// In en, this message translates to:
  /// **'Program'**
  String get myLinksProgram;

  /// No description provided for @myLinksRoutines.
  ///
  /// In en, this message translates to:
  /// **'Routines'**
  String get myLinksRoutines;

  /// No description provided for @linkWhoSees.
  ///
  /// In en, this message translates to:
  /// **'Who can open it'**
  String get linkWhoSees;

  /// No description provided for @dayNoteFrom.
  ///
  /// In en, this message translates to:
  /// **'Note from {coach}'**
  String dayNoteFrom(String coach);

  /// No description provided for @dayNoteFromCoach.
  ///
  /// In en, this message translates to:
  /// **'Note from your coach'**
  String get dayNoteFromCoach;

  /// No description provided for @dayNoteMarkRead.
  ///
  /// In en, this message translates to:
  /// **'Mark as read'**
  String get dayNoteMarkRead;

  /// No description provided for @dayNoteRead.
  ///
  /// In en, this message translates to:
  /// **'Read'**
  String get dayNoteRead;

  /// No description provided for @coachModeTitle.
  ///
  /// In en, this message translates to:
  /// **'I\'m a coach'**
  String get coachModeTitle;

  /// No description provided for @coachModeHint.
  ///
  /// In en, this message translates to:
  /// **'Shows your clients here, with their plans, notifications and invite links'**
  String get coachModeHint;

  /// No description provided for @coachModeOnWithClients.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{On while you coach 1 client} other{On while you coach {count} clients}}'**
  String coachModeOnWithClients(int count);

  /// No description provided for @coachPageTitle.
  ///
  /// In en, this message translates to:
  /// **'Your coach'**
  String get coachPageTitle;

  /// No description provided for @coachPageRow.
  ///
  /// In en, this message translates to:
  /// **'Coach'**
  String get coachPageRow;

  /// No description provided for @coachSince.
  ///
  /// In en, this message translates to:
  /// **'Your coach since {date}'**
  String coachSince(String date);

  /// No description provided for @coachTodayNote.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get coachTodayNote;

  /// No description provided for @coachNoNoteToday.
  ///
  /// In en, this message translates to:
  /// **'No note for today.'**
  String get coachNoNoteToday;

  /// No description provided for @coachEnd.
  ///
  /// In en, this message translates to:
  /// **'End coaching'**
  String get coachEnd;

  /// No description provided for @coachEndTitle.
  ///
  /// In en, this message translates to:
  /// **'End coaching with {coach}?'**
  String coachEndTitle(String coach);

  /// No description provided for @coachEndBody.
  ///
  /// In en, this message translates to:
  /// **'Your coach loses access to your training and is told. Your plan and workouts stay as they are.'**
  String get coachEndBody;

  /// No description provided for @coachEnded.
  ///
  /// In en, this message translates to:
  /// **'Coaching ended'**
  String get coachEnded;

  /// No description provided for @coachEndFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not end coaching. Check the connection and try again.'**
  String get coachEndFailed;

  /// No description provided for @inviteTitle.
  ///
  /// In en, this message translates to:
  /// **'Coaching invite'**
  String get inviteTitle;

  /// No description provided for @inviteFrom.
  ///
  /// In en, this message translates to:
  /// **'{coach} wants to coach you'**
  String inviteFrom(String coach);

  /// No description provided for @inviteBody.
  ///
  /// In en, this message translates to:
  /// **'Your coach plans your workouts and sees your training and body weight. Sleep, readiness, check-ins and body measurements stay private to you.'**
  String get inviteBody;

  /// No description provided for @inviteAccept.
  ///
  /// In en, this message translates to:
  /// **'Accept'**
  String get inviteAccept;

  /// No description provided for @inviteAccepted.
  ///
  /// In en, this message translates to:
  /// **'{coach} is now your coach'**
  String inviteAccepted(String coach);

  /// No description provided for @inviteInvalid.
  ///
  /// In en, this message translates to:
  /// **'This invite is no longer valid. Ask your coach for a new link.'**
  String get inviteInvalid;

  /// No description provided for @inviteNeedsAccount.
  ///
  /// In en, this message translates to:
  /// **'Sign in to your account in Settings to accept the invite.'**
  String get inviteNeedsAccount;

  /// No description provided for @inviteOwn.
  ///
  /// In en, this message translates to:
  /// **'This is your own invite link.'**
  String get inviteOwn;

  /// A run started for a later day (by a coach or on the web), before that day.
  ///
  /// In en, this message translates to:
  /// **'Starts {date}'**
  String programStartsOn(String date);

  /// No description provided for @programNotStarted.
  ///
  /// In en, this message translates to:
  /// **'Program not started yet'**
  String get programNotStarted;

  /// No description provided for @startProgramNow.
  ///
  /// In en, this message translates to:
  /// **'Start now'**
  String get startProgramNow;

  /// No description provided for @startProgramNowHint.
  ///
  /// In en, this message translates to:
  /// **'Begin it today instead'**
  String get startProgramNowHint;

  /// No description provided for @linkChooseButton.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Choose routines} one{Link 1 routine} other{Link {count} routines}}'**
  String linkChooseButton(int count);

  /// No description provided for @myLinksCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Links} one{1 link} other{{count} links}}'**
  String myLinksCount(int count);

  /// No description provided for @settingsAboutSource.
  ///
  /// In en, this message translates to:
  /// **'Source code'**
  String get settingsAboutSource;

  /// Where the source code of the server's version is, which the AGPL licence offers every user.
  ///
  /// In en, this message translates to:
  /// **'AGPL-3.0 · {address}'**
  String settingsAboutSourceHint(String address);

  /// Shown the moment a set is heavier than the lifter ever lifted on the exercise.
  ///
  /// In en, this message translates to:
  /// **'New record · {exercise} · {weight}'**
  String liveRecordNotice(String exercise, String weight);

  /// No description provided for @liveRecordExercise.
  ///
  /// In en, this message translates to:
  /// **'this exercise'**
  String get liveRecordExercise;

  /// No description provided for @liveRecordMedal.
  ///
  /// In en, this message translates to:
  /// **'Personal record'**
  String get liveRecordMedal;

  /// No description provided for @exRepRecords.
  ///
  /// In en, this message translates to:
  /// **'Rep records'**
  String get exRepRecords;

  /// No description provided for @exRepRecordsHint.
  ///
  /// In en, this message translates to:
  /// **'The heaviest weight done for each number of reps. A set counts for its reps and every lower count.'**
  String get exRepRecordsHint;

  /// The set behind a rep record had more reps than the row, e.g. 'from 5 reps'.
  ///
  /// In en, this message translates to:
  /// **'from {reps} reps'**
  String exRepRecordFrom(int reps);

  /// Button on a past workout: starts a new free workout with the same exercises and sets.
  ///
  /// In en, this message translates to:
  /// **'Do again'**
  String get histDoAgain;

  /// No description provided for @workoutNoteAdd.
  ///
  /// In en, this message translates to:
  /// **'Add a note on this workout'**
  String get workoutNoteAdd;

  /// No description provided for @workoutNoteTitle.
  ///
  /// In en, this message translates to:
  /// **'Workout note'**
  String get workoutNoteTitle;

  /// No description provided for @workoutNoteHint.
  ///
  /// In en, this message translates to:
  /// **'How it went, what to change next time'**
  String get workoutNoteHint;

  /// No description provided for @workoutNoteSave.
  ///
  /// In en, this message translates to:
  /// **'Save note'**
  String get workoutNoteSave;

  /// No description provided for @rtRoutineNote.
  ///
  /// In en, this message translates to:
  /// **'Routine note'**
  String get rtRoutineNote;

  /// No description provided for @rtRoutineNoteHint.
  ///
  /// In en, this message translates to:
  /// **'Shown at the top of every workout of this routine'**
  String get rtRoutineNoteHint;

  /// No description provided for @coachClientsRow.
  ///
  /// In en, this message translates to:
  /// **'Clients'**
  String get coachClientsRow;

  /// No description provided for @coachClientsCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No clients yet} =1{1 client} other{{count} clients}}'**
  String coachClientsCount(int count);

  /// No description provided for @coachClientsTitle.
  ///
  /// In en, this message translates to:
  /// **'Clients'**
  String get coachClientsTitle;

  /// No description provided for @coachClientsEmpty.
  ///
  /// In en, this message translates to:
  /// **'No clients yet. Send an invite link from Coaching on the web.'**
  String get coachClientsEmpty;

  /// No description provided for @coachOffline.
  ///
  /// In en, this message translates to:
  /// **'Needs a connection. Showing what was loaded last.'**
  String get coachOffline;

  /// No description provided for @coachOfflineEmpty.
  ///
  /// In en, this message translates to:
  /// **'Needs a connection. Your clients load from your account\'s server.'**
  String get coachOfflineEmpty;

  /// No description provided for @coachActivity.
  ///
  /// In en, this message translates to:
  /// **'Activity'**
  String get coachActivity;

  /// No description provided for @coachActivityEmpty.
  ///
  /// In en, this message translates to:
  /// **'Nothing in the last 14 days.'**
  String get coachActivityEmpty;

  /// No description provided for @coachFeedFinished.
  ///
  /// In en, this message translates to:
  /// **'{client} finished {title}'**
  String coachFeedFinished(String client, String title);

  /// No description provided for @coachFeedMissed.
  ///
  /// In en, this message translates to:
  /// **'{client} missed {title}'**
  String coachFeedMissed(String client, String title);

  /// No description provided for @coachFeedMissedSession.
  ///
  /// In en, this message translates to:
  /// **'a planned session'**
  String get coachFeedMissedSession;

  /// No description provided for @coachRecords.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 record} other{{count} records}}'**
  String coachRecords(int count);

  /// No description provided for @coachLastWorkout.
  ///
  /// In en, this message translates to:
  /// **'Last: {title}, {when}'**
  String coachLastWorkout(String title, String when);

  /// No description provided for @coachNoWorkoutYet.
  ///
  /// In en, this message translates to:
  /// **'No workout yet'**
  String get coachNoWorkoutYet;

  /// No description provided for @coachWeekDone.
  ///
  /// In en, this message translates to:
  /// **'{done} of {planned} done this week'**
  String coachWeekDone(int done, int planned);

  /// No description provided for @coachWeekDoneUnplanned.
  ///
  /// In en, this message translates to:
  /// **'{done, plural, =0{Nothing done this week} =1{1 workout this week} other{{done} workouts this week}}'**
  String coachWeekDoneUnplanned(int done);

  /// No description provided for @coachProgramWeek.
  ///
  /// In en, this message translates to:
  /// **'{name} · week {week} of {weeks}'**
  String coachProgramWeek(String name, int week, int weeks);

  /// No description provided for @coachProgramWeekOpen.
  ///
  /// In en, this message translates to:
  /// **'{name} · week {week}'**
  String coachProgramWeekOpen(String name, int week);

  /// No description provided for @coachProgramPaused.
  ///
  /// In en, this message translates to:
  /// **'Paused'**
  String get coachProgramPaused;

  /// No description provided for @coachProgramEndsSoon.
  ///
  /// In en, this message translates to:
  /// **'Ends soon'**
  String get coachProgramEndsSoon;

  /// No description provided for @coachNoProgram.
  ///
  /// In en, this message translates to:
  /// **'No program running'**
  String get coachNoProgram;

  /// No description provided for @clientThisWeek.
  ///
  /// In en, this message translates to:
  /// **'This week'**
  String get clientThisWeek;

  /// No description provided for @clientRecentWorkouts.
  ///
  /// In en, this message translates to:
  /// **'Recent workouts'**
  String get clientRecentWorkouts;

  /// No description provided for @clientNoRecentWorkouts.
  ///
  /// In en, this message translates to:
  /// **'No finished workouts in the last five weeks.'**
  String get clientNoRecentWorkouts;

  /// No description provided for @clientWorkoutOpen.
  ///
  /// In en, this message translates to:
  /// **'Not finished'**
  String get clientWorkoutOpen;

  /// No description provided for @clientDayMissed.
  ///
  /// In en, this message translates to:
  /// **'Missed'**
  String get clientDayMissed;

  /// No description provided for @clientNoteUnread.
  ///
  /// In en, this message translates to:
  /// **'Not read yet'**
  String get clientNoteUnread;

  /// No description provided for @clientAddDayNote.
  ///
  /// In en, this message translates to:
  /// **'Add note'**
  String get clientAddDayNote;

  /// No description provided for @clientPrivateNotes.
  ///
  /// In en, this message translates to:
  /// **'Private notes'**
  String get clientPrivateNotes;

  /// No description provided for @clientPrivateNotesHint.
  ///
  /// In en, this message translates to:
  /// **'Only you see these.'**
  String get clientPrivateNotesHint;

  /// No description provided for @clientAddPrivateNote.
  ///
  /// In en, this message translates to:
  /// **'Add a private note'**
  String get clientAddPrivateNote;

  /// No description provided for @clientNoPrivateNotes.
  ///
  /// In en, this message translates to:
  /// **'No private notes yet.'**
  String get clientNoPrivateNotes;

  /// No description provided for @dayNoteEditorTitle.
  ///
  /// In en, this message translates to:
  /// **'Note for {day}'**
  String dayNoteEditorTitle(String day);

  /// No description provided for @dayNoteEditorHint.
  ///
  /// In en, this message translates to:
  /// **'What should {client} know for this day?'**
  String dayNoteEditorHint(String client);

  /// No description provided for @dayNoteDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete note'**
  String get dayNoteDelete;

  /// No description provided for @privateNoteEditorTitle.
  ///
  /// In en, this message translates to:
  /// **'Private note'**
  String get privateNoteEditorTitle;

  /// No description provided for @privateNoteEditorHint.
  ///
  /// In en, this message translates to:
  /// **'Only you see this note'**
  String get privateNoteEditorHint;

  /// No description provided for @privateNoteDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete note'**
  String get privateNoteDelete;

  /// No description provided for @coachSaveFailed.
  ///
  /// In en, this message translates to:
  /// **'Not saved. Check the connection and try again.'**
  String get coachSaveFailed;

  /// No description provided for @clientEnd.
  ///
  /// In en, this message translates to:
  /// **'End coaching'**
  String get clientEnd;

  /// No description provided for @clientEndTitle.
  ///
  /// In en, this message translates to:
  /// **'End coaching {name}?'**
  String clientEndTitle(String name);

  /// No description provided for @clientEndBody.
  ///
  /// In en, this message translates to:
  /// **'Their plan and training stay theirs. You no longer see them or change their plan, and they are told.'**
  String get clientEndBody;

  /// No description provided for @clientEnded.
  ///
  /// In en, this message translates to:
  /// **'You no longer coach {name}'**
  String clientEnded(String name);

  /// No description provided for @clientWorkout.
  ///
  /// In en, this message translates to:
  /// **'Workout'**
  String get clientWorkout;

  /// No description provided for @clientExercise.
  ///
  /// In en, this message translates to:
  /// **'Exercise'**
  String get clientExercise;

  /// No description provided for @clientExerciseSkipped.
  ///
  /// In en, this message translates to:
  /// **'Skipped'**
  String get clientExerciseSkipped;

  /// No description provided for @clientExercises.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No exercises} =1{1 exercise} other{{count} exercises}}'**
  String clientExercises(int count);

  /// No description provided for @clientNoExercises.
  ///
  /// In en, this message translates to:
  /// **'No exercises'**
  String get clientNoExercises;

  /// No description provided for @clientNoSets.
  ///
  /// In en, this message translates to:
  /// **'No sets logged'**
  String get clientNoSets;

  /// No description provided for @clientSets.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No sets} =1{1 set} other{{count} sets}}'**
  String clientSets(int count);

  /// No description provided for @clientWorkSets.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 work set} other{{count} work sets}}'**
  String clientWorkSets(int count);

  /// No description provided for @clientSetRir.
  ///
  /// In en, this message translates to:
  /// **'RIR {rir}'**
  String clientSetRir(String rir);

  /// No description provided for @clientRecordHeaviest.
  ///
  /// In en, this message translates to:
  /// **'Heaviest weight'**
  String get clientRecordHeaviest;

  /// No description provided for @clientRecordOneRepMax.
  ///
  /// In en, this message translates to:
  /// **'Best estimated 1RM'**
  String get clientRecordOneRepMax;

  /// No description provided for @clientRecordReps.
  ///
  /// In en, this message translates to:
  /// **'Most reps'**
  String get clientRecordReps;

  /// No description provided for @clientRecordVolume.
  ///
  /// In en, this message translates to:
  /// **'Best session volume'**
  String get clientRecordVolume;

  /// No description provided for @clientRecordTime.
  ///
  /// In en, this message translates to:
  /// **'Longest time'**
  String get clientRecordTime;

  /// No description provided for @clientRecordDistance.
  ///
  /// In en, this message translates to:
  /// **'Longest distance'**
  String get clientRecordDistance;

  /// No description provided for @clientMonth.
  ///
  /// In en, this message translates to:
  /// **'Month'**
  String get clientMonth;

  /// No description provided for @clientMonthBack.
  ///
  /// In en, this message translates to:
  /// **'Previous month'**
  String get clientMonthBack;

  /// No description provided for @clientMonthNext.
  ///
  /// In en, this message translates to:
  /// **'Next month'**
  String get clientMonthNext;

  /// No description provided for @clientLegendDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get clientLegendDone;

  /// No description provided for @clientLegendNote.
  ///
  /// In en, this message translates to:
  /// **'Note'**
  String get clientLegendNote;

  /// No description provided for @clientPlanSession.
  ///
  /// In en, this message translates to:
  /// **'Plan a session'**
  String get clientPlanSession;

  /// No description provided for @clientPlanTitle.
  ///
  /// In en, this message translates to:
  /// **'Plan'**
  String get clientPlanTitle;

  /// No description provided for @clientPlanOf.
  ///
  /// In en, this message translates to:
  /// **'{name}\'s plan'**
  String clientPlanOf(String name);

  /// No description provided for @clientPlanLoading.
  ///
  /// In en, this message translates to:
  /// **'Programs and routines'**
  String get clientPlanLoading;

  /// No description provided for @clientPlanCounts.
  ///
  /// In en, this message translates to:
  /// **'{programs, plural, =0{No programs} =1{1 program} other{{programs} programs}} · {routines, plural, =0{no routines} =1{1 routine} other{{routines} routines}}'**
  String clientPlanCounts(int programs, int routines);

  /// No description provided for @clientFollowing.
  ///
  /// In en, this message translates to:
  /// **'Following {program}'**
  String clientFollowing(String program);

  /// No description provided for @clientFollowingNow.
  ///
  /// In en, this message translates to:
  /// **'Following now'**
  String get clientFollowingNow;

  /// No description provided for @clientPrograms.
  ///
  /// In en, this message translates to:
  /// **'Programs'**
  String get clientPrograms;

  /// No description provided for @clientRoutines.
  ///
  /// In en, this message translates to:
  /// **'Routines'**
  String get clientRoutines;

  /// No description provided for @clientNoPrograms.
  ///
  /// In en, this message translates to:
  /// **'No programs'**
  String get clientNoPrograms;

  /// No description provided for @clientNoRoutines.
  ///
  /// In en, this message translates to:
  /// **'No routines'**
  String get clientNoRoutines;

  /// No description provided for @clientFolderEmpty.
  ///
  /// In en, this message translates to:
  /// **'No routines in this folder'**
  String get clientFolderEmpty;

  /// No description provided for @clientProgramShape.
  ///
  /// In en, this message translates to:
  /// **'{weeks, plural, =0{No weeks set} =1{1 week} other{{weeks} weeks}} · {days, plural, =1{1 day} other{{days} days}}'**
  String clientProgramShape(int weeks, int days);

  /// No description provided for @clientPlanEditHint.
  ///
  /// In en, this message translates to:
  /// **'To change what a program or routine holds, edit your own copy and give it again. The client\'s copy is updated, not doubled.'**
  String get clientPlanEditHint;

  /// No description provided for @clientRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove from plan'**
  String get clientRemove;

  /// No description provided for @clientRemoveTitle.
  ///
  /// In en, this message translates to:
  /// **'Remove {name}?'**
  String clientRemoveTitle(String name);

  /// No description provided for @clientRemoveBody.
  ///
  /// In en, this message translates to:
  /// **'It leaves the client\'s plan. Their workouts done from it stay.'**
  String get clientRemoveBody;

  /// No description provided for @clientRemoved.
  ///
  /// In en, this message translates to:
  /// **'{name} removed'**
  String clientRemoved(String name);

  /// No description provided for @clientRunTitle.
  ///
  /// In en, this message translates to:
  /// **'Program'**
  String get clientRunTitle;

  /// No description provided for @clientRunCycle.
  ///
  /// In en, this message translates to:
  /// **'Cycle {cycle}'**
  String clientRunCycle(int cycle);

  /// No description provided for @clientRunStarted.
  ///
  /// In en, this message translates to:
  /// **'started {day}'**
  String clientRunStarted(String day);

  /// No description provided for @clientRunStarts.
  ///
  /// In en, this message translates to:
  /// **'starts {day}'**
  String clientRunStarts(String day);

  /// No description provided for @clientRunPaused.
  ///
  /// In en, this message translates to:
  /// **'paused'**
  String get clientRunPaused;

  /// No description provided for @clientRunPause.
  ///
  /// In en, this message translates to:
  /// **'Pause'**
  String get clientRunPause;

  /// No description provided for @clientRunResume.
  ///
  /// In en, this message translates to:
  /// **'Resume'**
  String get clientRunResume;

  /// No description provided for @clientRunStop.
  ///
  /// In en, this message translates to:
  /// **'Stop'**
  String get clientRunStop;

  /// No description provided for @clientRunPausedDone.
  ///
  /// In en, this message translates to:
  /// **'Program paused'**
  String get clientRunPausedDone;

  /// No description provided for @clientRunResumed.
  ///
  /// In en, this message translates to:
  /// **'Program resumed'**
  String get clientRunResumed;

  /// No description provided for @clientRunStopped.
  ///
  /// In en, this message translates to:
  /// **'Program stopped'**
  String get clientRunStopped;

  /// No description provided for @clientRunStartTitle.
  ///
  /// In en, this message translates to:
  /// **'Start a program'**
  String get clientRunStartTitle;

  /// No description provided for @clientRunSwitchTitle.
  ///
  /// In en, this message translates to:
  /// **'Switch to another program'**
  String get clientRunSwitchTitle;

  /// No description provided for @clientRunProgram.
  ///
  /// In en, this message translates to:
  /// **'Program'**
  String get clientRunProgram;

  /// No description provided for @clientRunStartsOn.
  ///
  /// In en, this message translates to:
  /// **'Starts on'**
  String get clientRunStartsOn;

  /// No description provided for @clientRunRestart.
  ///
  /// In en, this message translates to:
  /// **'From week 1'**
  String get clientRunRestart;

  /// No description provided for @clientRunStart.
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get clientRunStart;

  /// No description provided for @clientRunSwitch.
  ///
  /// In en, this message translates to:
  /// **'Switch'**
  String get clientRunSwitch;

  /// No description provided for @clientRunStartedDone.
  ///
  /// In en, this message translates to:
  /// **'Program started'**
  String get clientRunStartedDone;

  /// No description provided for @coachAccept.
  ///
  /// In en, this message translates to:
  /// **'Accept'**
  String get coachAccept;

  /// No description provided for @coachDecline.
  ///
  /// In en, this message translates to:
  /// **'Decline'**
  String get coachDecline;

  /// No description provided for @coachAccepted.
  ///
  /// In en, this message translates to:
  /// **'Request accepted'**
  String get coachAccepted;

  /// No description provided for @coachDeclined.
  ///
  /// In en, this message translates to:
  /// **'Request declined'**
  String get coachDeclined;

  /// No description provided for @coachWithdraw.
  ///
  /// In en, this message translates to:
  /// **'Withdraw'**
  String get coachWithdraw;

  /// No description provided for @coachWithdrawn.
  ///
  /// In en, this message translates to:
  /// **'Request withdrawn'**
  String get coachWithdrawn;

  /// No description provided for @coachRequestsIncoming.
  ///
  /// In en, this message translates to:
  /// **'Requests to you'**
  String get coachRequestsIncoming;

  /// No description provided for @coachRequestsSent.
  ///
  /// In en, this message translates to:
  /// **'Requests you sent'**
  String get coachRequestsSent;

  /// No description provided for @coachRequestFrom.
  ///
  /// In en, this message translates to:
  /// **'{coach} wants to coach you'**
  String coachRequestFrom(String coach);

  /// No description provided for @coachRequestTo.
  ///
  /// In en, this message translates to:
  /// **'Waiting for {client} to answer'**
  String coachRequestTo(String client);

  /// No description provided for @coachRequestExists.
  ///
  /// In en, this message translates to:
  /// **'A request or link with this member exists already'**
  String get coachRequestExists;

  /// No description provided for @coachRequestGone.
  ///
  /// In en, this message translates to:
  /// **'This request was already answered'**
  String get coachRequestGone;

  /// No description provided for @coachCycle.
  ///
  /// In en, this message translates to:
  /// **'You coach this person already'**
  String get coachCycle;

  /// No description provided for @coachMemberNotFound.
  ///
  /// In en, this message translates to:
  /// **'No member has that ID'**
  String get coachMemberNotFound;

  /// No description provided for @coachMemberInvalid.
  ///
  /// In en, this message translates to:
  /// **'That is not a member ID'**
  String get coachMemberInvalid;

  /// No description provided for @coachMemberSelf.
  ///
  /// In en, this message translates to:
  /// **'That is your own member ID'**
  String get coachMemberSelf;

  /// No description provided for @coachMemberHasCoach.
  ///
  /// In en, this message translates to:
  /// **'This member has a coach already'**
  String get coachMemberHasCoach;

  /// No description provided for @coachOfflineChange.
  ///
  /// In en, this message translates to:
  /// **'Needs a connection. Nothing was changed.'**
  String get coachOfflineChange;

  /// No description provided for @coachGivePlan.
  ///
  /// In en, this message translates to:
  /// **'Give a plan'**
  String get coachGivePlan;

  /// No description provided for @coachInvite.
  ///
  /// In en, this message translates to:
  /// **'Invite'**
  String get coachInvite;

  /// No description provided for @coachInviteLink.
  ///
  /// In en, this message translates to:
  /// **'Invite link'**
  String get coachInviteLink;

  /// No description provided for @coachInviteLinkHint.
  ///
  /// In en, this message translates to:
  /// **'Show the QR code or send the link. Whoever opens it while signed in becomes your client after confirming.'**
  String get coachInviteLinkHint;

  /// No description provided for @coachInviteMake.
  ///
  /// In en, this message translates to:
  /// **'Make an invite link'**
  String get coachInviteMake;

  /// No description provided for @coachInvitesOpen.
  ///
  /// In en, this message translates to:
  /// **'Open links'**
  String get coachInvitesOpen;

  /// No description provided for @coachInviteDates.
  ///
  /// In en, this message translates to:
  /// **'Made {made} · ends {ends}'**
  String coachInviteDates(String made, String ends);

  /// No description provided for @coachInviteRevoke.
  ///
  /// In en, this message translates to:
  /// **'Revoke'**
  String get coachInviteRevoke;

  /// No description provided for @coachInviteRevoked.
  ///
  /// In en, this message translates to:
  /// **'Link revoked'**
  String get coachInviteRevoked;

  /// No description provided for @coachInviteMember.
  ///
  /// In en, this message translates to:
  /// **'By member ID'**
  String get coachInviteMember;

  /// No description provided for @coachInviteMemberHint.
  ///
  /// In en, this message translates to:
  /// **'Ask the lifter for the member ID in their Profile. They answer the request in the app or on the web.'**
  String get coachInviteMemberHint;

  /// No description provided for @coachInviteSend.
  ///
  /// In en, this message translates to:
  /// **'Send request'**
  String get coachInviteSend;

  /// No description provided for @coachInviteSent.
  ///
  /// In en, this message translates to:
  /// **'Request sent'**
  String get coachInviteSent;

  /// No description provided for @coachInviteSheetTitle.
  ///
  /// In en, this message translates to:
  /// **'Your invite link'**
  String get coachInviteSheetTitle;

  /// No description provided for @coachInviteSheetBody.
  ///
  /// In en, this message translates to:
  /// **'Works once, until {day}.'**
  String coachInviteSheetBody(String day);

  /// No description provided for @coachInviteQr.
  ///
  /// In en, this message translates to:
  /// **'QR code of the invite link'**
  String get coachInviteQr;

  /// No description provided for @coachNotifications.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get coachNotifications;

  /// No description provided for @coachNotificationsEmpty.
  ///
  /// In en, this message translates to:
  /// **'Nothing yet'**
  String get coachNotificationsEmpty;

  /// No description provided for @coachReadAll.
  ///
  /// In en, this message translates to:
  /// **'Mark all read'**
  String get coachReadAll;

  /// No description provided for @coachUnread.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 unread} other{{count} unread}}'**
  String coachUnread(int count);

  /// No description provided for @coachSomeone.
  ///
  /// In en, this message translates to:
  /// **'Someone'**
  String get coachSomeone;

  /// No description provided for @coachNoteRequest.
  ///
  /// In en, this message translates to:
  /// **'{who} sent you a coaching request'**
  String coachNoteRequest(String who);

  /// No description provided for @coachNoteJoined.
  ///
  /// In en, this message translates to:
  /// **'{who} joined as your client'**
  String coachNoteJoined(String who);

  /// No description provided for @coachNoteDeclined.
  ///
  /// In en, this message translates to:
  /// **'{who} declined your coaching request'**
  String coachNoteDeclined(String who);

  /// No description provided for @coachNoteCoachEnded.
  ///
  /// In en, this message translates to:
  /// **'{who} ended the coaching link'**
  String coachNoteCoachEnded(String who);

  /// No description provided for @coachNoteLeft.
  ///
  /// In en, this message translates to:
  /// **'{who} left the coaching link'**
  String coachNoteLeft(String who);

  /// No description provided for @coachNoteFinished.
  ///
  /// In en, this message translates to:
  /// **'{who} finished {title}'**
  String coachNoteFinished(String who, String title);

  /// No description provided for @coachNoteFinishedRecords.
  ///
  /// In en, this message translates to:
  /// **'{who} finished {title} with {count, plural, =1{1 record} other{{count} records}}'**
  String coachNoteFinishedRecords(String who, String title, int count);

  /// No description provided for @coachNoteAWorkout.
  ///
  /// In en, this message translates to:
  /// **'a workout'**
  String get coachNoteAWorkout;

  /// No description provided for @coachNoteOther.
  ///
  /// In en, this message translates to:
  /// **'Coaching update'**
  String get coachNoteOther;

  /// No description provided for @coachPlannedOn.
  ///
  /// In en, this message translates to:
  /// **'Planned {day}'**
  String coachPlannedOn(String day);

  /// No description provided for @giveWhat.
  ///
  /// In en, this message translates to:
  /// **'What'**
  String get giveWhat;

  /// No description provided for @giveTo.
  ///
  /// In en, this message translates to:
  /// **'To'**
  String get giveTo;

  /// No description provided for @giveProgram.
  ///
  /// In en, this message translates to:
  /// **'Program'**
  String get giveProgram;

  /// No description provided for @giveRoutines.
  ///
  /// In en, this message translates to:
  /// **'Routines'**
  String get giveRoutines;

  /// No description provided for @giveFolder.
  ///
  /// In en, this message translates to:
  /// **'Folder'**
  String get giveFolder;

  /// No description provided for @giveNoPrograms.
  ///
  /// In en, this message translates to:
  /// **'You have no programs of your own yet'**
  String get giveNoPrograms;

  /// No description provided for @giveNoRoutines.
  ///
  /// In en, this message translates to:
  /// **'You have no routines yet'**
  String get giveNoRoutines;

  /// No description provided for @giveNoFolders.
  ///
  /// In en, this message translates to:
  /// **'You have no folders yet'**
  String get giveNoFolders;

  /// No description provided for @giveAgainHint.
  ///
  /// In en, this message translates to:
  /// **'Each client gets their own copy. Giving the same again updates it.'**
  String get giveAgainHint;

  /// No description provided for @giveToClients.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Choose clients} =1{Give to 1 client} other{Give to {count} clients}}'**
  String giveToClients(int count);

  /// No description provided for @giveDone.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Given to 1 client} other{Given to {count} clients}}'**
  String giveDone(int count);

  /// No description provided for @givePrograms.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 program} other{{count} programs}}'**
  String givePrograms(int count);

  /// No description provided for @giveRoutinesCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 routine} other{{count} routines}}'**
  String giveRoutinesCount(int count);

  /// No description provided for @giveFolders.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 folder} other{{count} folders}}'**
  String giveFolders(int count);

  /// No description provided for @giveClose.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get giveClose;

  /// No description provided for @plannedSheetTitle.
  ///
  /// In en, this message translates to:
  /// **'Plan for {day}'**
  String plannedSheetTitle(String day);

  /// No description provided for @plannedStrength.
  ///
  /// In en, this message translates to:
  /// **'Strength'**
  String get plannedStrength;

  /// No description provided for @plannedCardio.
  ///
  /// In en, this message translates to:
  /// **'Cardio'**
  String get plannedCardio;

  /// No description provided for @plannedRoutine.
  ///
  /// In en, this message translates to:
  /// **'Routine'**
  String get plannedRoutine;

  /// No description provided for @plannedNoRoutines.
  ///
  /// In en, this message translates to:
  /// **'The client has no routines. Give one, or name the session below.'**
  String get plannedNoRoutines;

  /// No description provided for @plannedCardioType.
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get plannedCardioType;

  /// No description provided for @plannedTitle.
  ///
  /// In en, this message translates to:
  /// **'Title'**
  String get plannedTitle;

  /// No description provided for @plannedMinutes.
  ///
  /// In en, this message translates to:
  /// **'Minutes'**
  String get plannedMinutes;

  /// No description provided for @plannedRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove session'**
  String get plannedRemove;

  /// No description provided for @plannedRemoveTitle.
  ///
  /// In en, this message translates to:
  /// **'Remove this session?'**
  String get plannedRemoveTitle;

  /// No description provided for @plannedRemoveBody.
  ///
  /// In en, this message translates to:
  /// **'It leaves the client\'s week. Workouts already done from it stay.'**
  String get plannedRemoveBody;

  /// No description provided for @plannedRemoved.
  ///
  /// In en, this message translates to:
  /// **'Session removed'**
  String get plannedRemoved;

  /// No description provided for @plannedSaved.
  ///
  /// In en, this message translates to:
  /// **'Session saved'**
  String get plannedSaved;

  /// No description provided for @skipLeftoverTitleOne.
  ///
  /// In en, this message translates to:
  /// **'{unit, select, cycle{Cycle} other{Week}} {week} has {day} left'**
  String skipLeftoverTitleOne(String unit, String day, int week);

  /// No description provided for @skipLeftoverTitleMany.
  ///
  /// In en, this message translates to:
  /// **'{unit, select, cycle{Cycle} other{Week}} {week} has {count} days left'**
  String skipLeftoverTitleMany(String unit, int week, int count);

  /// No description provided for @skipLeftoverBody.
  ///
  /// In en, this message translates to:
  /// **'A new week has started. Do {days} now, or start {unit, select, cycle{cycle} other{week}} {next}.'**
  String skipLeftoverBody(String unit, String days, int next);

  /// No description provided for @skipLeftoverBodyEnd.
  ///
  /// In en, this message translates to:
  /// **'A new week has started. Do {days} now, or finish the program here.'**
  String skipLeftoverBodyEnd(String days);

  /// No description provided for @skipLeftoverDo.
  ///
  /// In en, this message translates to:
  /// **'Do {day}'**
  String skipLeftoverDo(String day);

  /// No description provided for @skipLeftoverStart.
  ///
  /// In en, this message translates to:
  /// **'Start {unit, select, cycle{cycle} other{week}} {week}'**
  String skipLeftoverStart(String unit, int week);

  /// No description provided for @skipLeftoverFinish.
  ///
  /// In en, this message translates to:
  /// **'Finish the program'**
  String get skipLeftoverFinish;

  /// No description provided for @skipLeftoverLater.
  ///
  /// In en, this message translates to:
  /// **'Later'**
  String get skipLeftoverLater;

  /// No description provided for @skipNoticeNext.
  ///
  /// In en, this message translates to:
  /// **'{days} skipped. Next: {unit, select, cycle{Cycle} other{Week}} {week} · {day}'**
  String skipNoticeNext(String unit, String days, String day, int week);

  /// No description provided for @skipNoticeEnd.
  ///
  /// In en, this message translates to:
  /// **'{days} skipped. The program is done.'**
  String skipNoticeEnd(String days);

  /// No description provided for @skipNoticeAutoNext.
  ///
  /// In en, this message translates to:
  /// **'A new week started: {days} skipped. Next: {unit, select, cycle{Cycle} other{Week}} {week} · {day}'**
  String skipNoticeAutoNext(String unit, String days, String day, int week);

  /// No description provided for @skipNoticeAutoEnd.
  ///
  /// In en, this message translates to:
  /// **'A new week started: {days} skipped. The program is done.'**
  String skipNoticeAutoEnd(String days);

  /// No description provided for @skipNoticeCarriedOn.
  ///
  /// In en, this message translates to:
  /// **'{unit, select, cycle{Cycle} other{Week}} {week} goes on with {day}.'**
  String skipNoticeCarriedOn(String unit, String day, int week);

  /// No description provided for @skipButton.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get skipButton;

  /// No description provided for @skipSheetTitle.
  ///
  /// In en, this message translates to:
  /// **'Skip {day}?'**
  String skipSheetTitle(String day);

  /// No description provided for @skipThisDay.
  ///
  /// In en, this message translates to:
  /// **'Skip this day'**
  String get skipThisDay;

  /// No description provided for @skipRestOfWeek.
  ///
  /// In en, this message translates to:
  /// **'Skip the rest of {unit, select, cycle{cycle} other{week}} {week}'**
  String skipRestOfWeek(String unit, int week);

  /// No description provided for @skipNextIs.
  ///
  /// In en, this message translates to:
  /// **'Next: {unit, select, cycle{Cycle} other{Week}} {week} · {day}'**
  String skipNextIs(String unit, String day, int week);

  /// No description provided for @skipEndsProgram.
  ///
  /// In en, this message translates to:
  /// **'That ends the program'**
  String get skipEndsProgram;

  /// No description provided for @skipDoAnyway.
  ///
  /// In en, this message translates to:
  /// **'Do it anyway'**
  String get skipDoAnyway;

  /// No description provided for @daySkipped.
  ///
  /// In en, this message translates to:
  /// **'Skipped'**
  String get daySkipped;

  /// No description provided for @skipAnywayNotice.
  ///
  /// In en, this message translates to:
  /// **'{day} is up next again.'**
  String skipAnywayNotice(String day);

  /// No description provided for @skipWeekSkipped.
  ///
  /// In en, this message translates to:
  /// **'{count} skipped'**
  String skipWeekSkipped(int count);

  /// No description provided for @settingsWeekLeftover.
  ///
  /// In en, this message translates to:
  /// **'When a week ends with days left'**
  String get settingsWeekLeftover;

  /// No description provided for @settingsWeekLeftoverAsk.
  ///
  /// In en, this message translates to:
  /// **'Ask me'**
  String get settingsWeekLeftoverAsk;

  /// No description provided for @settingsWeekLeftoverAskHint.
  ///
  /// In en, this message translates to:
  /// **'Today asks whether to do the days left or start the next week.'**
  String get settingsWeekLeftoverAskHint;

  /// No description provided for @settingsWeekLeftoverCarryOn.
  ///
  /// In en, this message translates to:
  /// **'Carry on'**
  String get settingsWeekLeftoverCarryOn;

  /// No description provided for @settingsWeekLeftoverCarryOnHint.
  ///
  /// In en, this message translates to:
  /// **'Carry on where you left off: the days left come first, whatever the calendar says.'**
  String get settingsWeekLeftoverCarryOnHint;

  /// No description provided for @settingsWeekLeftoverNextWeek.
  ///
  /// In en, this message translates to:
  /// **'Next week'**
  String get settingsWeekLeftoverNextWeek;

  /// No description provided for @settingsWeekLeftoverNextWeekHint.
  ///
  /// In en, this message translates to:
  /// **'Start the next week: the days left are skipped once a new week begins.'**
  String get settingsWeekLeftoverNextWeekHint;

  /// No description provided for @coachProgramStarts.
  ///
  /// In en, this message translates to:
  /// **'{name} · starts {day}'**
  String coachProgramStarts(String name, String day);

  /// No description provided for @coachFeedSkipped.
  ///
  /// In en, this message translates to:
  /// **'{name} skipped Week {week} · {day} of {program}'**
  String coachFeedSkipped(String name, int week, String day, String program);

  /// No description provided for @cardioPlanZone.
  ///
  /// In en, this message translates to:
  /// **'{amount} zone {zone}'**
  String cardioPlanZone(String amount, int zone);

  /// No description provided for @cardioPlanZones.
  ///
  /// In en, this message translates to:
  /// **'{amount} zones {from}–{to}'**
  String cardioPlanZones(String amount, int from, int to);

  /// No description provided for @cardioBlocksDone.
  ///
  /// In en, this message translates to:
  /// **'{done} of {total} blocks'**
  String cardioBlocksDone(int done, int total);

  /// No description provided for @cardioBlocksShort.
  ///
  /// In en, this message translates to:
  /// **'{done}/{total} blocks'**
  String cardioBlocksShort(int done, int total);

  /// No description provided for @cardioRoundsDone.
  ///
  /// In en, this message translates to:
  /// **'{done} of {total} rounds'**
  String cardioRoundsDone(int done, int total);

  /// No description provided for @cardioTimeOf.
  ///
  /// In en, this message translates to:
  /// **'{done} of {total}'**
  String cardioTimeOf(String done, String total);

  /// No description provided for @summaryIntervals.
  ///
  /// In en, this message translates to:
  /// **'Intervals'**
  String get summaryIntervals;

  /// No description provided for @summaryBlocks.
  ///
  /// In en, this message translates to:
  /// **'Blocks'**
  String get summaryBlocks;

  /// No description provided for @summaryAvgHeart.
  ///
  /// In en, this message translates to:
  /// **'Avg heart rate'**
  String get summaryAvgHeart;

  /// No description provided for @phaseNotRun.
  ///
  /// In en, this message translates to:
  /// **'Not run'**
  String get phaseNotRun;

  /// No description provided for @phaseEditTitle.
  ///
  /// In en, this message translates to:
  /// **'{phase} · planned {planned}'**
  String phaseEditTitle(String phase, String planned);

  /// No description provided for @phaseHeartField.
  ///
  /// In en, this message translates to:
  /// **'bpm'**
  String get phaseHeartField;

  /// No description provided for @phaseSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get phaseSave;

  /// No description provided for @cardioBlockOf.
  ///
  /// In en, this message translates to:
  /// **'Block {block} of {blocks}'**
  String cardioBlockOf(int block, int blocks);

  /// No description provided for @cardioEndSession.
  ///
  /// In en, this message translates to:
  /// **'End session'**
  String get cardioEndSession;

  /// No description provided for @cardioSkipSession.
  ///
  /// In en, this message translates to:
  /// **'Skip session'**
  String get cardioSkipSession;

  /// No description provided for @cardioIntervalsDone.
  ///
  /// In en, this message translates to:
  /// **'Intervals · {done} of {total} rounds'**
  String cardioIntervalsDone(int done, int total);

  /// No description provided for @phaseClear.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get phaseClear;

  /// No description provided for @settingsLanguage.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get settingsLanguage;

  /// No description provided for @settingsLanguagePhone.
  ///
  /// In en, this message translates to:
  /// **'Same as phone'**
  String get settingsLanguagePhone;

  /// No description provided for @obLanguageTitle.
  ///
  /// In en, this message translates to:
  /// **'Which language do you want?'**
  String get obLanguageTitle;

  /// No description provided for @obLanguageHint.
  ///
  /// In en, this message translates to:
  /// **'You can change it later in Profile.'**
  String get obLanguageHint;

  /// No description provided for @unitKg.
  ///
  /// In en, this message translates to:
  /// **'kg'**
  String get unitKg;

  /// No description provided for @unitLb.
  ///
  /// In en, this message translates to:
  /// **'lb'**
  String get unitLb;

  /// No description provided for @unitKm.
  ///
  /// In en, this message translates to:
  /// **'km'**
  String get unitKm;

  /// No description provided for @unitMi.
  ///
  /// In en, this message translates to:
  /// **'mi'**
  String get unitMi;

  /// No description provided for @unitMeters.
  ///
  /// In en, this message translates to:
  /// **'{count} m'**
  String unitMeters(String count);

  /// The end of a list: Upper B, Lower B and Arms.
  ///
  /// In en, this message translates to:
  /// **'{first} and {last}'**
  String listAnd(String first, String last);

  /// No description provided for @heartRateBelow.
  ///
  /// In en, this message translates to:
  /// **'<{bpm} bpm'**
  String heartRateBelow(String bpm);

  /// No description provided for @heartRateFrom.
  ///
  /// In en, this message translates to:
  /// **'{bpm}+ bpm'**
  String heartRateFrom(String bpm);

  /// No description provided for @heartRateStrap.
  ///
  /// In en, this message translates to:
  /// **'Strap'**
  String get heartRateStrap;

  /// No description provided for @bandYellow.
  ///
  /// In en, this message translates to:
  /// **'Yellow'**
  String get bandYellow;

  /// No description provided for @bandOrange.
  ///
  /// In en, this message translates to:
  /// **'Orange'**
  String get bandOrange;

  /// No description provided for @bandRed.
  ///
  /// In en, this message translates to:
  /// **'Red'**
  String get bandRed;

  /// No description provided for @bandPink.
  ///
  /// In en, this message translates to:
  /// **'Pink'**
  String get bandPink;

  /// No description provided for @bandPurple.
  ///
  /// In en, this message translates to:
  /// **'Purple'**
  String get bandPurple;

  /// No description provided for @bandBlue.
  ///
  /// In en, this message translates to:
  /// **'Blue'**
  String get bandBlue;

  /// No description provided for @bandGreen.
  ///
  /// In en, this message translates to:
  /// **'Green'**
  String get bandGreen;

  /// No description provided for @bandBrown.
  ///
  /// In en, this message translates to:
  /// **'Brown'**
  String get bandBrown;

  /// No description provided for @bandBlack.
  ///
  /// In en, this message translates to:
  /// **'Black'**
  String get bandBlack;

  /// No description provided for @bandGrey.
  ///
  /// In en, this message translates to:
  /// **'Grey'**
  String get bandGrey;

  /// No description provided for @bandOther.
  ///
  /// In en, this message translates to:
  /// **'Band'**
  String get bandOther;

  /// No description provided for @eqDumbbell.
  ///
  /// In en, this message translates to:
  /// **'Dumbbells'**
  String get eqDumbbell;

  /// No description provided for @eqAdjustableDumbbells.
  ///
  /// In en, this message translates to:
  /// **'Adjustable dumbbells'**
  String get eqAdjustableDumbbells;

  /// No description provided for @eqDumbbellHandles.
  ///
  /// In en, this message translates to:
  /// **'Loadable dumbbell handles'**
  String get eqDumbbellHandles;

  /// No description provided for @eqBarbell.
  ///
  /// In en, this message translates to:
  /// **'Barbell'**
  String get eqBarbell;

  /// No description provided for @eqEzBar.
  ///
  /// In en, this message translates to:
  /// **'EZ curl bar'**
  String get eqEzBar;

  /// No description provided for @eqTrapBar.
  ///
  /// In en, this message translates to:
  /// **'Trap bar'**
  String get eqTrapBar;

  /// No description provided for @eqSafetySquatBar.
  ///
  /// In en, this message translates to:
  /// **'Safety squat bar'**
  String get eqSafetySquatBar;

  /// No description provided for @eqFixedBarbells.
  ///
  /// In en, this message translates to:
  /// **'Fixed-weight barbells'**
  String get eqFixedBarbells;

  /// No description provided for @eqWeightPlates.
  ///
  /// In en, this message translates to:
  /// **'Weight plates'**
  String get eqWeightPlates;

  /// No description provided for @eqKettlebell.
  ///
  /// In en, this message translates to:
  /// **'Kettlebells'**
  String get eqKettlebell;

  /// No description provided for @eqMedicineBall.
  ///
  /// In en, this message translates to:
  /// **'Medicine ball'**
  String get eqMedicineBall;

  /// No description provided for @eqSlamBall.
  ///
  /// In en, this message translates to:
  /// **'Slam ball'**
  String get eqSlamBall;

  /// No description provided for @eqSandbag.
  ///
  /// In en, this message translates to:
  /// **'Sandbag'**
  String get eqSandbag;

  /// No description provided for @eqWeightVest.
  ///
  /// In en, this message translates to:
  /// **'Weight vest'**
  String get eqWeightVest;

  /// No description provided for @eqDipBelt.
  ///
  /// In en, this message translates to:
  /// **'Dip belt'**
  String get eqDipBelt;

  /// No description provided for @eqAnkleWeights.
  ///
  /// In en, this message translates to:
  /// **'Ankle weights'**
  String get eqAnkleWeights;

  /// No description provided for @eqFlatBench.
  ///
  /// In en, this message translates to:
  /// **'Flat bench'**
  String get eqFlatBench;

  /// No description provided for @eqAdjustableBench.
  ///
  /// In en, this message translates to:
  /// **'Adjustable bench'**
  String get eqAdjustableBench;

  /// No description provided for @eqInclineBench.
  ///
  /// In en, this message translates to:
  /// **'Incline bench'**
  String get eqInclineBench;

  /// No description provided for @eqDeclineBench.
  ///
  /// In en, this message translates to:
  /// **'Decline bench'**
  String get eqDeclineBench;

  /// No description provided for @eqBenchPressStation.
  ///
  /// In en, this message translates to:
  /// **'Bench press station'**
  String get eqBenchPressStation;

  /// No description provided for @eqPreacherBench.
  ///
  /// In en, this message translates to:
  /// **'Preacher bench'**
  String get eqPreacherBench;

  /// No description provided for @eqSquatRack.
  ///
  /// In en, this message translates to:
  /// **'Squat rack'**
  String get eqSquatRack;

  /// No description provided for @eqPowerRack.
  ///
  /// In en, this message translates to:
  /// **'Power rack'**
  String get eqPowerRack;

  /// No description provided for @eqSmithMachine.
  ///
  /// In en, this message translates to:
  /// **'Smith machine'**
  String get eqSmithMachine;

  /// No description provided for @eqPullUpBar.
  ///
  /// In en, this message translates to:
  /// **'Pull-up bar'**
  String get eqPullUpBar;

  /// No description provided for @eqDipStation.
  ///
  /// In en, this message translates to:
  /// **'Dip station'**
  String get eqDipStation;

  /// No description provided for @eqCaptainsChair.
  ///
  /// In en, this message translates to:
  /// **'Captain\'s chair'**
  String get eqCaptainsChair;

  /// No description provided for @eqRomanChair.
  ///
  /// In en, this message translates to:
  /// **'Hyperextension bench'**
  String get eqRomanChair;

  /// No description provided for @eqGluteHamDeveloper.
  ///
  /// In en, this message translates to:
  /// **'Glute-ham developer'**
  String get eqGluteHamDeveloper;

  /// No description provided for @eqLandmine.
  ///
  /// In en, this message translates to:
  /// **'Landmine'**
  String get eqLandmine;

  /// No description provided for @eqPlyoBox.
  ///
  /// In en, this message translates to:
  /// **'Plyo box'**
  String get eqPlyoBox;

  /// No description provided for @eqStepPlatform.
  ///
  /// In en, this message translates to:
  /// **'Step platform'**
  String get eqStepPlatform;

  /// No description provided for @eqDualCable.
  ///
  /// In en, this message translates to:
  /// **'Dual adjustable pulley'**
  String get eqDualCable;

  /// No description provided for @eqCableCrossover.
  ///
  /// In en, this message translates to:
  /// **'Cable crossover'**
  String get eqCableCrossover;

  /// No description provided for @eqSingleCable.
  ///
  /// In en, this message translates to:
  /// **'Single cable column'**
  String get eqSingleCable;

  /// No description provided for @eqLatPulldown.
  ///
  /// In en, this message translates to:
  /// **'Lat pulldown'**
  String get eqLatPulldown;

  /// No description provided for @eqSeatedCableRow.
  ///
  /// In en, this message translates to:
  /// **'Seated cable row'**
  String get eqSeatedCableRow;

  /// No description provided for @eqRopeAttachment.
  ///
  /// In en, this message translates to:
  /// **'Rope attachment'**
  String get eqRopeAttachment;

  /// No description provided for @eqStraightBarAttachment.
  ///
  /// In en, this message translates to:
  /// **'Straight bar attachment'**
  String get eqStraightBarAttachment;

  /// No description provided for @eqVBarAttachment.
  ///
  /// In en, this message translates to:
  /// **'V-bar attachment'**
  String get eqVBarAttachment;

  /// No description provided for @eqLatBarAttachment.
  ///
  /// In en, this message translates to:
  /// **'Lat bar attachment'**
  String get eqLatBarAttachment;

  /// No description provided for @eqDHandles.
  ///
  /// In en, this message translates to:
  /// **'D-handles'**
  String get eqDHandles;

  /// No description provided for @eqAnkleStrap.
  ///
  /// In en, this message translates to:
  /// **'Ankle strap'**
  String get eqAnkleStrap;

  /// No description provided for @eqLegPress.
  ///
  /// In en, this message translates to:
  /// **'Leg press'**
  String get eqLegPress;

  /// No description provided for @eqHackSquat.
  ///
  /// In en, this message translates to:
  /// **'Hack squat'**
  String get eqHackSquat;

  /// No description provided for @eqPendulumSquat.
  ///
  /// In en, this message translates to:
  /// **'Pendulum squat'**
  String get eqPendulumSquat;

  /// No description provided for @eqBeltSquat.
  ///
  /// In en, this message translates to:
  /// **'Belt squat'**
  String get eqBeltSquat;

  /// No description provided for @eqLegExtension.
  ///
  /// In en, this message translates to:
  /// **'Leg extension'**
  String get eqLegExtension;

  /// No description provided for @eqSeatedLegCurl.
  ///
  /// In en, this message translates to:
  /// **'Seated leg curl'**
  String get eqSeatedLegCurl;

  /// No description provided for @eqLyingLegCurl.
  ///
  /// In en, this message translates to:
  /// **'Lying leg curl'**
  String get eqLyingLegCurl;

  /// No description provided for @eqStandingLegCurl.
  ///
  /// In en, this message translates to:
  /// **'Standing leg curl'**
  String get eqStandingLegCurl;

  /// No description provided for @eqHipAbductor.
  ///
  /// In en, this message translates to:
  /// **'Hip abductor'**
  String get eqHipAbductor;

  /// No description provided for @eqHipAdductor.
  ///
  /// In en, this message translates to:
  /// **'Hip adductor'**
  String get eqHipAdductor;

  /// No description provided for @eqHipThrustMachine.
  ///
  /// In en, this message translates to:
  /// **'Hip thrust machine'**
  String get eqHipThrustMachine;

  /// No description provided for @eqGluteKickback.
  ///
  /// In en, this message translates to:
  /// **'Glute kickback machine'**
  String get eqGluteKickback;

  /// No description provided for @eqStandingCalfRaise.
  ///
  /// In en, this message translates to:
  /// **'Standing calf raise'**
  String get eqStandingCalfRaise;

  /// No description provided for @eqSeatedCalfRaise.
  ///
  /// In en, this message translates to:
  /// **'Seated calf raise'**
  String get eqSeatedCalfRaise;

  /// No description provided for @eqChestPress.
  ///
  /// In en, this message translates to:
  /// **'Chest press'**
  String get eqChestPress;

  /// No description provided for @eqInclineChestPress.
  ///
  /// In en, this message translates to:
  /// **'Incline chest press'**
  String get eqInclineChestPress;

  /// No description provided for @eqPecDeck.
  ///
  /// In en, this message translates to:
  /// **'Pec deck / rear delt fly'**
  String get eqPecDeck;

  /// No description provided for @eqShoulderPress.
  ///
  /// In en, this message translates to:
  /// **'Shoulder press'**
  String get eqShoulderPress;

  /// No description provided for @eqLateralRaiseMachine.
  ///
  /// In en, this message translates to:
  /// **'Lateral raise machine'**
  String get eqLateralRaiseMachine;

  /// No description provided for @eqRowMachine.
  ///
  /// In en, this message translates to:
  /// **'Chest-supported row machine'**
  String get eqRowMachine;

  /// No description provided for @eqTBarRow.
  ///
  /// In en, this message translates to:
  /// **'T-bar row'**
  String get eqTBarRow;

  /// No description provided for @eqPulldownMachine.
  ///
  /// In en, this message translates to:
  /// **'Plate-loaded pulldown'**
  String get eqPulldownMachine;

  /// No description provided for @eqPulloverMachine.
  ///
  /// In en, this message translates to:
  /// **'Pullover machine'**
  String get eqPulloverMachine;

  /// No description provided for @eqAssistedPullUp.
  ///
  /// In en, this message translates to:
  /// **'Assisted pull-up / dip'**
  String get eqAssistedPullUp;

  /// No description provided for @eqBicepCurlMachine.
  ///
  /// In en, this message translates to:
  /// **'Bicep curl machine'**
  String get eqBicepCurlMachine;

  /// No description provided for @eqTricepsMachine.
  ///
  /// In en, this message translates to:
  /// **'Triceps / dip machine'**
  String get eqTricepsMachine;

  /// No description provided for @eqBackExtension.
  ///
  /// In en, this message translates to:
  /// **'Back extension machine'**
  String get eqBackExtension;

  /// No description provided for @eqReverseHyper.
  ///
  /// In en, this message translates to:
  /// **'Reverse hyper'**
  String get eqReverseHyper;

  /// No description provided for @eqAbCrunchMachine.
  ///
  /// In en, this message translates to:
  /// **'Ab crunch machine'**
  String get eqAbCrunchMachine;

  /// No description provided for @eqRotaryTorso.
  ///
  /// In en, this message translates to:
  /// **'Rotary torso'**
  String get eqRotaryTorso;

  /// No description provided for @eqResistanceBands.
  ///
  /// In en, this message translates to:
  /// **'Resistance bands'**
  String get eqResistanceBands;

  /// No description provided for @eqLoopBands.
  ///
  /// In en, this message translates to:
  /// **'Loop bands'**
  String get eqLoopBands;

  /// No description provided for @eqPullUpBands.
  ///
  /// In en, this message translates to:
  /// **'Pull-up assist bands'**
  String get eqPullUpBands;

  /// No description provided for @eqSuspensionTrainer.
  ///
  /// In en, this message translates to:
  /// **'Suspension trainer'**
  String get eqSuspensionTrainer;

  /// No description provided for @eqRings.
  ///
  /// In en, this message translates to:
  /// **'Gymnastic rings'**
  String get eqRings;

  /// No description provided for @eqTreadmill.
  ///
  /// In en, this message translates to:
  /// **'Treadmill'**
  String get eqTreadmill;

  /// No description provided for @eqRowingMachine.
  ///
  /// In en, this message translates to:
  /// **'Rowing machine'**
  String get eqRowingMachine;

  /// No description provided for @eqStationaryBike.
  ///
  /// In en, this message translates to:
  /// **'Stationary bike'**
  String get eqStationaryBike;

  /// No description provided for @eqRecumbentBike.
  ///
  /// In en, this message translates to:
  /// **'Recumbent bike'**
  String get eqRecumbentBike;

  /// No description provided for @eqSpinBike.
  ///
  /// In en, this message translates to:
  /// **'Spin bike'**
  String get eqSpinBike;

  /// No description provided for @eqAirBike.
  ///
  /// In en, this message translates to:
  /// **'Air bike'**
  String get eqAirBike;

  /// No description provided for @eqElliptical.
  ///
  /// In en, this message translates to:
  /// **'Elliptical'**
  String get eqElliptical;

  /// No description provided for @eqStairClimber.
  ///
  /// In en, this message translates to:
  /// **'Stair climber'**
  String get eqStairClimber;

  /// No description provided for @eqSkiErg.
  ///
  /// In en, this message translates to:
  /// **'Ski erg'**
  String get eqSkiErg;

  /// No description provided for @eqArmErgometer.
  ///
  /// In en, this message translates to:
  /// **'Arm ergometer'**
  String get eqArmErgometer;

  /// No description provided for @eqJumpRope.
  ///
  /// In en, this message translates to:
  /// **'Jump rope'**
  String get eqJumpRope;

  /// No description provided for @eqPool.
  ///
  /// In en, this message translates to:
  /// **'Swimming pool'**
  String get eqPool;

  /// No description provided for @eqAbWheel.
  ///
  /// In en, this message translates to:
  /// **'Ab wheel'**
  String get eqAbWheel;

  /// No description provided for @eqStabilityBall.
  ///
  /// In en, this message translates to:
  /// **'Stability ball'**
  String get eqStabilityBall;

  /// No description provided for @eqBosu.
  ///
  /// In en, this message translates to:
  /// **'BOSU ball'**
  String get eqBosu;

  /// No description provided for @eqFoamRoller.
  ///
  /// In en, this message translates to:
  /// **'Foam roller'**
  String get eqFoamRoller;

  /// No description provided for @eqExerciseMat.
  ///
  /// In en, this message translates to:
  /// **'Exercise mat'**
  String get eqExerciseMat;

  /// No description provided for @eqSled.
  ///
  /// In en, this message translates to:
  /// **'Push sled'**
  String get eqSled;

  /// No description provided for @eqBattleRopes.
  ///
  /// In en, this message translates to:
  /// **'Battle ropes'**
  String get eqBattleRopes;

  /// No description provided for @eqClimbingRope.
  ///
  /// In en, this message translates to:
  /// **'Climbing rope'**
  String get eqClimbingRope;

  /// No description provided for @eqStretchingStrap.
  ///
  /// In en, this message translates to:
  /// **'Stretching strap'**
  String get eqStretchingStrap;

  /// No description provided for @eqParallettes.
  ///
  /// In en, this message translates to:
  /// **'Parallettes'**
  String get eqParallettes;

  /// No description provided for @eqHandGripper.
  ///
  /// In en, this message translates to:
  /// **'Hand gripper'**
  String get eqHandGripper;

  /// No description provided for @eqWristRoller.
  ///
  /// In en, this message translates to:
  /// **'Wrist roller'**
  String get eqWristRoller;

  /// No description provided for @eqTire.
  ///
  /// In en, this message translates to:
  /// **'Tire'**
  String get eqTire;

  /// No description provided for @eqSledgehammer.
  ///
  /// In en, this message translates to:
  /// **'Sledgehammer'**
  String get eqSledgehammer;

  /// iOS permission question.
  ///
  /// In en, this message translates to:
  /// **'Take progress photos and photos of your own exercises. They stay on this iPhone and are never uploaded.'**
  String get permCamera;

  /// No description provided for @permPhotos.
  ///
  /// In en, this message translates to:
  /// **'Choose progress photos and photos of your own exercises. They stay on this iPhone and are never uploaded.'**
  String get permPhotos;

  /// No description provided for @permHealthRead.
  ///
  /// In en, this message translates to:
  /// **'Read your body weight, body fat and lean mass to show their trend (kept on this iPhone), import workouts from other apps with their heart rate, and read your sleep, heart rate, heart rate variability, breathing rate, blood oxygen, wrist temperature, steps, active energy and VO2 max to score your sleep and how recovered you are. If you sign in, imported workouts sync to your account; sleep, heart and activity data only if you turn that on.'**
  String get permHealthRead;

  /// No description provided for @permHealthWrite.
  ///
  /// In en, this message translates to:
  /// **'Save your finished workouts, with the route of an outing you tracked with GPS, body weight and body fat in Apple Health.'**
  String get permHealthWrite;

  /// No description provided for @permLocation.
  ///
  /// In en, this message translates to:
  /// **'Measure the distance and draw the route of a run, walk, ride or hike you choose to track with GPS. Your location is read only while that session records. The route is not sent to our server; it can be saved to Apple Health.'**
  String get permLocation;

  /// No description provided for @permLocationAlways.
  ///
  /// In en, this message translates to:
  /// **'Sore Today never asks for your location all the time. It reads it only while an outing you chose to track with GPS records, including with the screen locked.'**
  String get permLocationAlways;

  /// No description provided for @permBluetooth.
  ///
  /// In en, this message translates to:
  /// **'Read the heart rate of your chest strap or armband during workouts.'**
  String get permBluetooth;

  /// No description provided for @permWatchHealthRead.
  ///
  /// In en, this message translates to:
  /// **'Show your heart rate during a workout.'**
  String get permWatchHealthRead;

  /// No description provided for @permWatchHealthWrite.
  ///
  /// In en, this message translates to:
  /// **'Save your workouts with heart rate, calories, distance and routes in Apple Health.'**
  String get permWatchHealthWrite;

  /// No description provided for @permWatchLocation.
  ///
  /// In en, this message translates to:
  /// **'Record the route, distance and pace of your outdoor runs, rides, hikes and swims.'**
  String get permWatchLocation;

  /// No description provided for @healthPrivacyTitle.
  ///
  /// In en, this message translates to:
  /// **'How Sore Today uses health data'**
  String get healthPrivacyTitle;

  /// No description provided for @healthPrivacyReads.
  ///
  /// In en, this message translates to:
  /// **'It reads sleep, heart rate, resting heart rate, heart rate variability, breathing, blood oxygen, skin temperature, steps, active energy, VO2 max, body weight, body fat, lean mass and workouts of other apps, to show your readiness, recovery, body and training.'**
  String get healthPrivacyReads;

  /// No description provided for @healthPrivacyWrites.
  ///
  /// In en, this message translates to:
  /// **'It writes the workouts you finish, with their distance and route, and the body weight and body fat you log.'**
  String get healthPrivacyWrites;

  /// No description provided for @healthPrivacyAccount.
  ///
  /// In en, this message translates to:
  /// **'Without an account, all of it stays on this phone. With one, workouts of other apps sync with your training, and sleep, heart and activity data only if you turn on Sync health data. Body weight, body fat and lean mass read from Health Connect never leave this phone.'**
  String get healthPrivacyAccount;

  /// No description provided for @healthPrivacyNever.
  ///
  /// In en, this message translates to:
  /// **'It is never sold and never used for advertising.'**
  String get healthPrivacyNever;

  /// No description provided for @healthPrivacyOpen.
  ///
  /// In en, this message translates to:
  /// **'Read the privacy policy'**
  String get healthPrivacyOpen;

  /// No description provided for @healthPrivacyClose.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get healthPrivacyClose;

  /// No description provided for @waWarmupsDone.
  ///
  /// In en, this message translates to:
  /// **'Warm-ups done'**
  String get waWarmupsDone;

  /// No description provided for @waSkipSet.
  ///
  /// In en, this message translates to:
  /// **'Skip set'**
  String get waSkipSet;

  /// No description provided for @waAddSet.
  ///
  /// In en, this message translates to:
  /// **'Add a set'**
  String get waAddSet;

  /// No description provided for @waChangeExercise.
  ///
  /// In en, this message translates to:
  /// **'Change exercise'**
  String get waChangeExercise;

  /// No description provided for @waSkipExercise.
  ///
  /// In en, this message translates to:
  /// **'Skip exercise'**
  String get waSkipExercise;

  /// No description provided for @waCompleteExercise.
  ///
  /// In en, this message translates to:
  /// **'Complete exercise'**
  String get waCompleteExercise;

  /// No description provided for @waEffort.
  ///
  /// In en, this message translates to:
  /// **'Effort'**
  String get waEffort;

  /// No description provided for @waEndWorkout.
  ///
  /// In en, this message translates to:
  /// **'End workout'**
  String get waEndWorkout;

  /// No description provided for @waNotes.
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get waNotes;

  /// No description provided for @waMoreOnIphone.
  ///
  /// In en, this message translates to:
  /// **'More on iPhone'**
  String get waMoreOnIphone;

  /// No description provided for @waChange.
  ///
  /// In en, this message translates to:
  /// **'Change'**
  String get waChange;

  /// No description provided for @waRepsInReserve.
  ///
  /// In en, this message translates to:
  /// **'Reps in reserve'**
  String get waRepsInReserve;

  /// No description provided for @waDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get waDone;

  /// No description provided for @waSaved.
  ///
  /// In en, this message translates to:
  /// **'Saved'**
  String get waSaved;

  /// No description provided for @waSavedKm.
  ///
  /// In en, this message translates to:
  /// **'Saved · {km} km'**
  String waSavedKm(String km);

  /// No description provided for @waStartingNow.
  ///
  /// In en, this message translates to:
  /// **'{name} starting'**
  String waStartingNow(String name);

  /// Countdown to the next phase of a cardio session: Rest in (3, 2, 1 follow).
  ///
  /// In en, this message translates to:
  /// **'{phase} in'**
  String waNextIn(String phase);

  /// No description provided for @waAboveRange.
  ///
  /// In en, this message translates to:
  /// **'Above range · ease off'**
  String get waAboveRange;

  /// No description provided for @waBelowRange.
  ///
  /// In en, this message translates to:
  /// **'Below range · pick it up'**
  String get waBelowRange;

  /// No description provided for @waAboveZone.
  ///
  /// In en, this message translates to:
  /// **'Above zone {zone} · ease off'**
  String waAboveZone(String zone);

  /// No description provided for @waBelowZone.
  ///
  /// In en, this message translates to:
  /// **'Below zone {zone} · pick it up'**
  String waBelowZone(String zone);

  /// No description provided for @waGoalReached.
  ///
  /// In en, this message translates to:
  /// **'Goal reached · keep going or end'**
  String get waGoalReached;

  /// No description provided for @waPausedOnIphone.
  ///
  /// In en, this message translates to:
  /// **'Paused on iPhone'**
  String get waPausedOnIphone;

  /// No description provided for @waResumed.
  ///
  /// In en, this message translates to:
  /// **'Resumed'**
  String get waResumed;

  /// No description provided for @waPaused.
  ///
  /// In en, this message translates to:
  /// **'Paused'**
  String get waPaused;

  /// Where it stands: 2 of 6.
  ///
  /// In en, this message translates to:
  /// **'{index} of {count}'**
  String waOf(String index, String count);

  /// No description provided for @waStillGoing.
  ///
  /// In en, this message translates to:
  /// **'Still going?'**
  String get waStillGoing;

  /// No description provided for @waNothingLogged.
  ///
  /// In en, this message translates to:
  /// **'Nothing logged for a while.'**
  String get waNothingLogged;

  /// No description provided for @waIphoneUnreachable.
  ///
  /// In en, this message translates to:
  /// **'iPhone not reachable.'**
  String get waIphoneUnreachable;

  /// No description provided for @waKeepGoing.
  ///
  /// In en, this message translates to:
  /// **'Keep going'**
  String get waKeepGoing;

  /// No description provided for @waStopOnWatch.
  ///
  /// In en, this message translates to:
  /// **'Stop on watch'**
  String get waStopOnWatch;

  /// No description provided for @waStopSavesNothing.
  ///
  /// In en, this message translates to:
  /// **'Stop on watch saves nothing to Health.'**
  String get waStopSavesNothing;

  /// No description provided for @waNotConnected.
  ///
  /// In en, this message translates to:
  /// **'iPhone not connected'**
  String get waNotConnected;

  /// No description provided for @waNotConnectedKept.
  ///
  /// In en, this message translates to:
  /// **'iPhone not connected. Sets are kept on the watch.'**
  String get waNotConnectedKept;

  /// No description provided for @waZone.
  ///
  /// In en, this message translates to:
  /// **'Zone {zone}'**
  String waZone(String zone);

  /// No description provided for @waZoneShort.
  ///
  /// In en, this message translates to:
  /// **'Z{zone}'**
  String waZoneShort(String zone);

  /// No description provided for @waInRange.
  ///
  /// In en, this message translates to:
  /// **'In range'**
  String get waInRange;

  /// No description provided for @waBelow.
  ///
  /// In en, this message translates to:
  /// **'Below · pick it up'**
  String get waBelow;

  /// No description provided for @waAbove.
  ///
  /// In en, this message translates to:
  /// **'Above · ease off'**
  String get waAbove;

  /// No description provided for @waSuggestedSame.
  ///
  /// In en, this message translates to:
  /// **'Suggested · same as last time'**
  String get waSuggestedSame;

  /// No description provided for @waSuggestedOnly.
  ///
  /// In en, this message translates to:
  /// **'Suggested · no last time'**
  String get waSuggestedOnly;

  /// No description provided for @waSuggested.
  ///
  /// In en, this message translates to:
  /// **'Suggested'**
  String get waSuggested;

  /// No description provided for @waLastTime.
  ///
  /// In en, this message translates to:
  /// **'Last time'**
  String get waLastTime;

  /// No description provided for @waEnteredOnPhone.
  ///
  /// In en, this message translates to:
  /// **'Entered on phone'**
  String get waEnteredOnPhone;

  /// Shows the other starting values.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get waEnteredOther;

  /// No description provided for @waEnteredShowOthers.
  ///
  /// In en, this message translates to:
  /// **'Entered on phone. Show suggested and last time'**
  String get waEnteredShowOthers;

  /// No description provided for @waUsePhone.
  ///
  /// In en, this message translates to:
  /// **'Use what\'s on phone'**
  String get waUsePhone;

  /// No description provided for @waExercises.
  ///
  /// In en, this message translates to:
  /// **'Exercises'**
  String get waExercises;

  /// No description provided for @waLast.
  ///
  /// In en, this message translates to:
  /// **'Last {values}'**
  String waLast(String values);

  /// No description provided for @waElapsed.
  ///
  /// In en, this message translates to:
  /// **'Elapsed'**
  String get waElapsed;

  /// No description provided for @waVolume.
  ///
  /// In en, this message translates to:
  /// **'Volume'**
  String get waVolume;

  /// No description provided for @waSets.
  ///
  /// In en, this message translates to:
  /// **'Sets'**
  String get waSets;

  /// No description provided for @waHeartRate.
  ///
  /// In en, this message translates to:
  /// **'Heart rate'**
  String get waHeartRate;

  /// No description provided for @waHeartRateFrom.
  ///
  /// In en, this message translates to:
  /// **'Heart rate · {source}'**
  String waHeartRateFrom(String source);

  /// No description provided for @waBackToSet.
  ///
  /// In en, this message translates to:
  /// **'Back to the set'**
  String get waBackToSet;

  /// No description provided for @waReps.
  ///
  /// In en, this message translates to:
  /// **'Reps'**
  String get waReps;

  /// No description provided for @waWeight.
  ///
  /// In en, this message translates to:
  /// **'Weight'**
  String get waWeight;

  /// What the set is done with: a weight or a band.
  ///
  /// In en, this message translates to:
  /// **'Load'**
  String get waLoad;

  /// No description provided for @waStopAlert.
  ///
  /// In en, this message translates to:
  /// **'Turn Crown or tap to stop'**
  String get waStopAlert;

  /// No description provided for @waTimeInZone.
  ///
  /// In en, this message translates to:
  /// **'Time in zone'**
  String get waTimeInZone;

  /// No description provided for @waNextSegment.
  ///
  /// In en, this message translates to:
  /// **'Next segment'**
  String get waNextSegment;

  /// Label over the time or distance left.
  ///
  /// In en, this message translates to:
  /// **'Left'**
  String get waLeft;

  /// No description provided for @waDistance.
  ///
  /// In en, this message translates to:
  /// **'Distance'**
  String get waDistance;

  /// No description provided for @waPace.
  ///
  /// In en, this message translates to:
  /// **'Pace'**
  String get waPace;

  /// No description provided for @waAvgHeartRate.
  ///
  /// In en, this message translates to:
  /// **'Avg heart rate'**
  String get waAvgHeartRate;

  /// No description provided for @waTarget.
  ///
  /// In en, this message translates to:
  /// **'Target'**
  String get waTarget;

  /// No description provided for @waPlan.
  ///
  /// In en, this message translates to:
  /// **'Plan'**
  String get waPlan;

  /// No description provided for @waResume.
  ///
  /// In en, this message translates to:
  /// **'Resume'**
  String get waResume;

  /// No description provided for @waPause.
  ///
  /// In en, this message translates to:
  /// **'Pause'**
  String get waPause;

  /// The Apple Watch function that locks the screen in water.
  ///
  /// In en, this message translates to:
  /// **'Lock water'**
  String get waLockWater;

  /// No description provided for @waZoneAlerts.
  ///
  /// In en, this message translates to:
  /// **'Zone alerts'**
  String get waZoneAlerts;

  /// No description provided for @waEnd.
  ///
  /// In en, this message translates to:
  /// **'End'**
  String get waEnd;

  /// No description provided for @waSkip.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get waSkip;

  /// No description provided for @waNextIs.
  ///
  /// In en, this message translates to:
  /// **'Next: {name}'**
  String waNextIs(String name);

  /// No description provided for @waNothingNext.
  ///
  /// In en, this message translates to:
  /// **'Nothing next · last set done'**
  String get waNothingNext;

  /// No description provided for @waStartingOnIphone.
  ///
  /// In en, this message translates to:
  /// **'Starting on iPhone…'**
  String get waStartingOnIphone;

  /// No description provided for @waWorkout.
  ///
  /// In en, this message translates to:
  /// **'Workout'**
  String get waWorkout;

  /// No description provided for @waOpenOnIphone.
  ///
  /// In en, this message translates to:
  /// **'Open on iPhone'**
  String get waOpenOnIphone;

  /// No description provided for @waFollow.
  ///
  /// In en, this message translates to:
  /// **'Follow on watch'**
  String get waFollow;

  /// No description provided for @waStart.
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get waStart;

  /// No description provided for @waIphoneAway.
  ///
  /// In en, this message translates to:
  /// **'iPhone away · syncs later'**
  String get waIphoneAway;

  /// No description provided for @waNeedsIphone.
  ///
  /// In en, this message translates to:
  /// **'Needs iPhone'**
  String get waNeedsIphone;

  /// No description provided for @waNoProgramDay.
  ///
  /// In en, this message translates to:
  /// **'No program day to start.'**
  String get waNoProgramDay;

  /// No description provided for @waStartOnIphone.
  ///
  /// In en, this message translates to:
  /// **'Start a workout on your iPhone and it opens here.'**
  String get waStartOnIphone;

  /// No description provided for @waOpenApp.
  ///
  /// In en, this message translates to:
  /// **'Open Sore Today on your iPhone.'**
  String get waOpenApp;

  /// No description provided for @waComesFromIphone.
  ///
  /// In en, this message translates to:
  /// **'The workout comes from the iPhone.'**
  String get waComesFromIphone;

  /// No description provided for @waNext.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get waNext;

  /// No description provided for @waSetCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{1 set} other{{count} sets}}'**
  String waSetCount(int count);

  /// No description provided for @waExerciseCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{1 exercise} other{{count} exercises}}'**
  String waExerciseCount(int count);

  /// No description provided for @waSegmentCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{1 segment} other{{count} segments}}'**
  String waSegmentCount(int count);

  /// No description provided for @waTime.
  ///
  /// In en, this message translates to:
  /// **'Time'**
  String get waTime;

  /// No description provided for @waFinishWorkout.
  ///
  /// In en, this message translates to:
  /// **'Finish workout'**
  String get waFinishWorkout;

  /// No description provided for @waDiscard.
  ///
  /// In en, this message translates to:
  /// **'Discard'**
  String get waDiscard;

  /// No description provided for @waFinishOffline.
  ///
  /// In en, this message translates to:
  /// **'iPhone not connected: Finish saves to Health here; the iPhone gets it when its app opens.'**
  String get waFinishOffline;

  /// No description provided for @waDiscardQuestion.
  ///
  /// In en, this message translates to:
  /// **'Discard this workout?'**
  String get waDiscardQuestion;

  /// No description provided for @waDiscardWorkout.
  ///
  /// In en, this message translates to:
  /// **'Discard workout'**
  String get waDiscardWorkout;

  /// No description provided for @waKeepIt.
  ///
  /// In en, this message translates to:
  /// **'Keep it'**
  String get waKeepIt;

  /// No description provided for @waDiscardNote.
  ///
  /// In en, this message translates to:
  /// **'Nothing is saved to Health or the iPhone.'**
  String get waDiscardNote;

  /// No description provided for @waWhere.
  ///
  /// In en, this message translates to:
  /// **'Where'**
  String get waWhere;

  /// No description provided for @waPool.
  ///
  /// In en, this message translates to:
  /// **'Pool'**
  String get waPool;

  /// No description provided for @waOpenWater.
  ///
  /// In en, this message translates to:
  /// **'Open water'**
  String get waOpenWater;

  /// No description provided for @waOutdoor.
  ///
  /// In en, this message translates to:
  /// **'Outdoor'**
  String get waOutdoor;

  /// No description provided for @waIndoor.
  ///
  /// In en, this message translates to:
  /// **'Indoor'**
  String get waIndoor;

  /// No description provided for @waHowDidItFeel.
  ///
  /// In en, this message translates to:
  /// **'How did it feel?'**
  String get waHowDidItFeel;

  /// No description provided for @waCardioDone.
  ///
  /// In en, this message translates to:
  /// **'Cardio done'**
  String get waCardioDone;

  /// No description provided for @waCardio.
  ///
  /// In en, this message translates to:
  /// **'Cardio'**
  String get waCardio;

  /// Minutes in a zone, very short.
  ///
  /// In en, this message translates to:
  /// **'{count}m'**
  String waMinutesShort(String count);

  /// No description provided for @waPhaseWarmup.
  ///
  /// In en, this message translates to:
  /// **'Warm-up'**
  String get waPhaseWarmup;

  /// The hard part of an interval.
  ///
  /// In en, this message translates to:
  /// **'Work'**
  String get waPhaseWork;

  /// No description provided for @waPhaseRest.
  ///
  /// In en, this message translates to:
  /// **'Rest'**
  String get waPhaseRest;

  /// No description provided for @waPhaseCooldown.
  ///
  /// In en, this message translates to:
  /// **'Cool-down'**
  String get waPhaseCooldown;

  /// A cardio part at an even pace.
  ///
  /// In en, this message translates to:
  /// **'Steady'**
  String get waPhaseSteady;

  /// No description provided for @waWeek.
  ///
  /// In en, this message translates to:
  /// **'Week {week}'**
  String waWeek(String week);

  /// No description provided for @waSetNumber.
  ///
  /// In en, this message translates to:
  /// **'Set {index}/{count}'**
  String waSetNumber(String index, String count);

  /// No description provided for @waWarmupNumber.
  ///
  /// In en, this message translates to:
  /// **'Warm-up {index}/{count}'**
  String waWarmupNumber(String index, String count);

  /// The first letter of Warm-up.
  ///
  /// In en, this message translates to:
  /// **'W{index}/{count}'**
  String waWarmupNumberShort(String index, String count);

  /// Short for bodyweight.
  ///
  /// In en, this message translates to:
  /// **'BW'**
  String get waBodyweight;

  /// No description provided for @waTypeSet.
  ///
  /// In en, this message translates to:
  /// **'Set'**
  String get waTypeSet;

  /// No description provided for @waTypeWarmup.
  ///
  /// In en, this message translates to:
  /// **'Warm-up'**
  String get waTypeWarmup;

  /// No description provided for @waTypeDrop.
  ///
  /// In en, this message translates to:
  /// **'Drop set'**
  String get waTypeDrop;

  /// No description provided for @waTypePartial.
  ///
  /// In en, this message translates to:
  /// **'Partials'**
  String get waTypePartial;

  /// A set held at the end (static hold).
  ///
  /// In en, this message translates to:
  /// **'Hold'**
  String get waTypeHold;

  /// No description provided for @waTypeMyoRep.
  ///
  /// In en, this message translates to:
  /// **'Myo-rep'**
  String get waTypeMyoRep;

  /// No description provided for @waTypeExtra.
  ///
  /// In en, this message translates to:
  /// **'Extra set'**
  String get waTypeExtra;

  /// No description provided for @waSetOf.
  ///
  /// In en, this message translates to:
  /// **'{kind} {index} of {count}'**
  String waSetOf(String kind, String index, String count);

  /// No description provided for @waBpm.
  ///
  /// In en, this message translates to:
  /// **'{bpm} bpm'**
  String waBpm(String bpm);

  /// No description provided for @waBpmUpTo.
  ///
  /// In en, this message translates to:
  /// **'Up to {bpm} bpm'**
  String waBpmUpTo(String bpm);

  /// No description provided for @waBpmFrom.
  ///
  /// In en, this message translates to:
  /// **'{bpm} bpm and up'**
  String waBpmFrom(String bpm);

  /// No description provided for @waTalkFull.
  ///
  /// In en, this message translates to:
  /// **'You can speak in full sentences'**
  String get waTalkFull;

  /// No description provided for @waTalkShort.
  ///
  /// In en, this message translates to:
  /// **'You can speak in short sentences'**
  String get waTalkShort;

  /// No description provided for @waTalkFew.
  ///
  /// In en, this message translates to:
  /// **'Only a few words at a time'**
  String get waTalkFew;

  /// No description provided for @waTalkNone.
  ///
  /// In en, this message translates to:
  /// **'Too hard to talk'**
  String get waTalkNone;

  /// No description provided for @waRound.
  ///
  /// In en, this message translates to:
  /// **'Round {round} of {rounds}'**
  String waRound(String round, String rounds);

  /// No description provided for @waToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get waToday;

  /// No description provided for @waTodayIs.
  ///
  /// In en, this message translates to:
  /// **'Today: {name}'**
  String waTodayIs(String name);

  /// No description provided for @waNothingPlanned.
  ///
  /// In en, this message translates to:
  /// **'No workout planned'**
  String get waNothingPlanned;

  /// No description provided for @waWidgetAbout.
  ///
  /// In en, this message translates to:
  /// **'Today\'s workout, or the set and rest of the one in progress.'**
  String get waWidgetAbout;

  /// No description provided for @waRestOver.
  ///
  /// In en, this message translates to:
  /// **'Rest over · {detail}'**
  String waRestOver(String detail);

  /// No description provided for @waNotUpdating.
  ///
  /// In en, this message translates to:
  /// **'Not updating · Open the app'**
  String get waNotUpdating;

  /// No description provided for @waSwapOriginal.
  ///
  /// In en, this message translates to:
  /// **'The plan’s exercise'**
  String get waSwapOriginal;

  /// No description provided for @waSwapPlanned.
  ///
  /// In en, this message translates to:
  /// **'In the plan'**
  String get waSwapPlanned;

  /// No description provided for @waSwapElsewhere.
  ///
  /// In en, this message translates to:
  /// **'Other equipment'**
  String get waSwapElsewhere;

  /// No description provided for @waSwapSameMuscle.
  ///
  /// In en, this message translates to:
  /// **'Same muscle'**
  String get waSwapSameMuscle;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>[
    'cs',
    'de',
    'en',
    'es',
    'fr',
    'hi',
    'it',
    'ja',
    'ko',
    'nl',
    'pl',
    'pt',
    'ru',
    'sk',
    'tr',
    'zh',
  ].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'cs':
      return AppLocalizationsCs();
    case 'de':
      return AppLocalizationsDe();
    case 'en':
      return AppLocalizationsEn();
    case 'es':
      return AppLocalizationsEs();
    case 'fr':
      return AppLocalizationsFr();
    case 'hi':
      return AppLocalizationsHi();
    case 'it':
      return AppLocalizationsIt();
    case 'ja':
      return AppLocalizationsJa();
    case 'ko':
      return AppLocalizationsKo();
    case 'nl':
      return AppLocalizationsNl();
    case 'pl':
      return AppLocalizationsPl();
    case 'pt':
      return AppLocalizationsPt();
    case 'ru':
      return AppLocalizationsRu();
    case 'sk':
      return AppLocalizationsSk();
    case 'tr':
      return AppLocalizationsTr();
    case 'zh':
      return AppLocalizationsZh();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
