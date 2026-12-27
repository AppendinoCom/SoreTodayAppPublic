// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Dutch Flemish (`nl`).
class AppLocalizationsNl extends AppLocalizations {
  AppLocalizationsNl([String locale = 'nl']) : super(locale);

  @override
  String get appName => 'Sore Today';

  @override
  String get ppSearchHint => 'Zoek op naam';

  @override
  String ppCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count plannen',
      one: '1 plan',
    );
    return '$_temp0';
  }

  @override
  String ppShowResults(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Toon $count plannen',
      one: 'Toon 1 plan',
      zero: 'Geen plan past',
    );
    return '$_temp0';
  }

  @override
  String get ppType => 'Type';

  @override
  String get ppTypePrograms => 'Programma’s';

  @override
  String get ppTypeOneMuscle => 'Eén spiergroep';

  @override
  String get ppTypeRoutines => 'Routines';

  @override
  String get ppDays => 'Dagen per week';

  @override
  String ppDaysOf(String days) {
    return '$days dagen per week';
  }

  @override
  String ppOr(String first, String last) {
    return '$first of $last';
  }

  @override
  String get ppFor => 'Voor wie het is';

  @override
  String get ppForAnyone => 'Iedereen';

  @override
  String get ppForWomen => 'Vrouwen';

  @override
  String get ppForMen => 'Mannen';

  @override
  String get ppMadeForWomen => 'Voor vrouwen';

  @override
  String get ppMadeForMen => 'Voor mannen';

  @override
  String get ppAllLevels => 'Alle niveaus';

  @override
  String ppLevelRange(String from, String to) {
    return '$from tot $to';
  }

  @override
  String get ppNothingTitle => 'Geen plan past bij dit alles';

  @override
  String ppNothingLeaveOut(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Laat een van deze weg:',
      one: 'Laat dit weg:',
    );
    return '$_temp0';
  }

  @override
  String get ppNothingMore => 'Probeer een andere naam of minder filters.';

  @override
  String get ppInRoutines => 'In je routines';

  @override
  String get ppFolderOwned =>
      'Je hebt al routines uit deze map. Nog eens toevoegen maakt een kopie en laat die van jou zoals ze zijn.';

  @override
  String get ppPlanOwned =>
      'Je hebt dit al. Nog eens toevoegen maakt een kopie en laat die van jou zoals hij is.';

  @override
  String ppAddFolder(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Map met $count routines toevoegen',
      one: 'Map met 1 routine toevoegen',
    );
    return '$_temp0';
  }

  @override
  String get ppFolderLoadFailed => 'Deze map kon niet worden gelezen.';

  @override
  String get ppAddCopy => 'Nog een kopie toevoegen';

  @override
  String ppAddRoutine(String name) {
    return '$name toevoegen';
  }

  @override
  String bpDaysPerWeek(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dagen per week',
      one: '1 dag per week',
    );
    return '$_temp0';
  }

  @override
  String bpDaysPerWeekRange(int fewest, int most) {
    return '$fewest–$most dagen per week';
  }

  @override
  String get bpOwned => 'In je programma’s';

  @override
  String get bpOwnedNote =>
      'Je hebt dit programma al. Je kopie behoudt je weken, cycli en trainingen.';

  @override
  String get bpStart => 'Programma starten';

  @override
  String get bpOpen => 'Mijn programma openen';

  @override
  String bpWeekOf(String unit, int week, String label) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'Cyclus',
      'other': 'Week',
    });
    return '$_temp0 $week · $label';
  }

  @override
  String get bpLoadFailed => 'Dit programma kon niet worden gelezen.';

  @override
  String get weekPlanTitle => 'Weekplan';

  @override
  String get weekThisWeek => 'Deze week';

  @override
  String get weekEdit => 'Plan bewerken';

  @override
  String get weekRestDay => 'Rustdag';

  @override
  String get weekToday => 'Vandaag';

  @override
  String get weekStart => 'Start';

  @override
  String weekStartRoutine(String routine) {
    return '$routine starten';
  }

  @override
  String get weekDone => 'Klaar';

  @override
  String get weekDoneToday => 'Vandaag gedaan';

  @override
  String weekMovedFrom(String day) {
    return 'Verplaatst van $day';
  }

  @override
  String weekMovedTo(String day) {
    return 'Verplaatst naar $day';
  }

  @override
  String get weekMove => 'Naar een andere dag';

  @override
  String weekMoveTitle(String routine) {
    return '$routine verplaatsen naar';
  }

  @override
  String get weekMoveHere => 'Training hierheen verplaatsen';

  @override
  String get weekMoveHereTitle => 'Welke training?';

  @override
  String get weekMoveHint => 'Alleen deze week verandert';

  @override
  String get weekUndoMoves => 'Verplaatsingen van deze week ongedaan maken';

  @override
  String get weekPlanYourWeek => 'Plan je week';

  @override
  String get weekPlanYourWeekHint =>
      'Geef je trainingsdagen elk een routine en Vandaag weet wat er aan de beurt is.';

  @override
  String get weekEditorHint =>
      'Kies een routine voor elke dag dat je traint; de andere dagen zijn rustdagen. Een training verplaatsen op Vandaag verandert alleen die week.';

  @override
  String get weekProgramNote =>
      'Je volgt nu een programma, dus Vandaag toont de dagen daarvan. Het weekplan neemt het over als er geen programma loopt of dat van jou gepauzeerd is.';

  @override
  String weekTrainingDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count trainingsdagen per week',
      one: '1 trainingsdag per week',
      zero: 'Nog geen trainingsdagen',
    );
    return '$_temp0';
  }

  @override
  String get weekRoutines => 'Je routines';

  @override
  String get weekNoRoutines =>
      'Maak eerst een routine; het weekplan bestaat uit je routines.';

  @override
  String get bodyTitle => 'Lichaamsgewicht';

  @override
  String get bodyLatest => 'Laatste';

  @override
  String get bodyLog => 'Gewicht loggen';

  @override
  String get bodyLogFirst => 'Log je lichaamsgewicht';

  @override
  String get bodyLogFirstHint => 'Volg het door de tijd en richting een doel';

  @override
  String get bodyNewTitle => 'Nieuwe weging';

  @override
  String get bodyEditTitle => 'Weging bewerken';

  @override
  String bodyWeightField(String unit) {
    return 'Gewicht ($unit)';
  }

  @override
  String get bodyDate => 'Datum';

  @override
  String get bodyInvalid => 'Voer een gewicht in';

  @override
  String get bodyReplaces => 'Dit vervangt de weging van die dag.';

  @override
  String get bodySave => 'Opslaan';

  @override
  String get bodyDelete => 'Weging verwijderen';

  @override
  String get bodyDeleted => 'Weging verwijderd';

  @override
  String get bodyHistory => 'Wegingen';

  @override
  String get bodyEmpty => 'Nog geen wegingen.';

  @override
  String get bodyChartNeedsTwo => 'De grafiek verschijnt na de tweede weging.';

  @override
  String get bodyToday => 'Vandaag';

  @override
  String get bodyYesterday => 'Gisteren';

  @override
  String get bodyGoalTitle => 'Streefgewicht';

  @override
  String get bodyGoalHint =>
      'Veranderingen ernaartoe zijn groen, ervandaan oranje.';

  @override
  String get bodyGoalNone => 'Geen doel ingesteld';

  @override
  String bodyGoalIs(String weight) {
    return 'Doel $weight';
  }

  @override
  String bodyGoalLeft(String amount) {
    return 'nog $amount';
  }

  @override
  String get bodyGoalReached => 'bereikt';

  @override
  String get bodyGoalClear => 'Doel verwijderen';

  @override
  String get bodyAreaTitle => 'Lichaam';

  @override
  String get bodyTabWeight => 'Gewicht';

  @override
  String get bodyTabMeasurements => 'Metingen';

  @override
  String get bodyTabPhotos => 'Foto’s';

  @override
  String get measureBodyFat => 'Lichaamsvet';

  @override
  String get measureNeck => 'Nek';

  @override
  String get measureShoulders => 'Schouders';

  @override
  String get measureChest => 'Borst';

  @override
  String get measureWaist => 'Taille';

  @override
  String get measureHips => 'Heupen';

  @override
  String get measureBicepsLeft => 'Linkerbiceps';

  @override
  String get measureBicepsRight => 'Rechterbiceps';

  @override
  String get measureForearmLeft => 'Linkeronderarm';

  @override
  String get measureForearmRight => 'Rechteronderarm';

  @override
  String get measureThighLeft => 'Linkerdijbeen';

  @override
  String get measureThighRight => 'Rechterdijbeen';

  @override
  String get measureCalfLeft => 'Linkerkuit';

  @override
  String get measureCalfRight => 'Rechterkuit';

  @override
  String get measureLog => 'Metingen loggen';

  @override
  String get measureNewTitle => 'Nieuwe metingen';

  @override
  String get measureNewHint => 'Vul in wat je hebt gemeten; laat de rest leeg.';

  @override
  String get measureEditTitle => 'Meting bewerken';

  @override
  String get measureEmpty =>
      'Nog geen metingen. Meet af en toe om te zien hoe je lichaam verandert.';

  @override
  String get measureNever => 'Niet gemeten';

  @override
  String get measureInvalid => 'Voer een realistische waarde in';

  @override
  String get measureReplaces => 'Vervangt wat je die dag hebt gelogd.';

  @override
  String get measureDelete => 'Meting verwijderen';

  @override
  String get measureDeleted => 'Meting verwijderd';

  @override
  String get measureHistory => 'Geschiedenis';

  @override
  String get measureChartNeedsTwo =>
      'De grafiek verschijnt na de tweede meting.';

  @override
  String get photoAdd => 'Foto toevoegen';

  @override
  String get photoTake => 'Foto maken';

  @override
  String get photoPick => 'Kies uit bibliotheek';

  @override
  String get photoPrivacy =>
      'Voortgangsfoto’s blijven op deze telefoon. Ze worden nooit geüpload of gesynchroniseerd en zitten niet in back-ups en exports van deze app.';

  @override
  String get photoEmpty =>
      'Nog geen voortgangsfoto’s. Maak er om de paar weken een in hetzelfde licht en dezelfde pose.';

  @override
  String get photoPoseFront => 'Voorkant';

  @override
  String get photoPoseSide => 'Zijkant';

  @override
  String get photoPoseBack => 'Achterkant';

  @override
  String get photoPoseNone => 'Geen pose';

  @override
  String get photoPose => 'Pose';

  @override
  String get photoNewTitle => 'Nieuwe voortgangsfoto';

  @override
  String get photoEditTitle => 'Foto';

  @override
  String get photoCompare => 'Vergelijken';

  @override
  String get photoCompareNeedsTwo =>
      'Voeg foto’s van twee verschillende dagen toe om ze te vergelijken.';

  @override
  String get photoDelete => 'Foto verwijderen';

  @override
  String get photoDeleteConfirm =>
      'Deze foto van je telefoon verwijderen? Dit kan niet ongedaan worden gemaakt.';

  @override
  String get photoCancel => 'Annuleren';

  @override
  String get photoDeleted => 'Foto verwijderd';

  @override
  String get photoFailed =>
      'Foto toevoegen is niet gelukt. Geef toegang tot camera of foto’s in de instellingen van je telefoon.';

  @override
  String get healthAppleHealth => 'Apple Health';

  @override
  String get healthConnect => 'Health Connect';

  @override
  String healthSync(String store) {
    return 'Synchroniseren met $store';
  }

  @override
  String get healthUnavailable => 'Niet beschikbaar op dit apparaat.';

  @override
  String get healthNeedsInstall =>
      'Installeer of update Health Connect om het te gebruiken.';

  @override
  String healthDenied(String store) {
    return 'Er is geen toegang gegeven. Je kunt dit toestaan in $store.';
  }

  @override
  String get wellnessAllow => 'Slaap- en hartgegevens toestaan';

  @override
  String get wellnessAllowHint =>
      'Slaap, HRV, hartslag, ademhaling, SpO₂, temperatuur. Alleen lezen.';

  @override
  String get wellnessDelete => 'Wellnessgegevens verwijderen';

  @override
  String wellnessDeleteHint(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dagen opgeslagen',
      one: '1 dag opgeslagen',
      zero: 'Niets opgeslagen',
    );
    return '$_temp0';
  }

  @override
  String get wellnessDeleteTitle => 'Wellnessgegevens verwijderen?';

  @override
  String wellnessDeleteBody(String store) {
    return 'Dit verwijdert elke opgeslagen nacht en check-in van deze telefoon en, als je synchroniseert, uit je account. Je trainingen en lichaamsgewicht blijven. $store houdt zijn eigen gegevens.';
  }

  @override
  String hbUse(String store) {
    return '$store gebruiken';
  }

  @override
  String hbUseSub(String store) {
    return 'Lees je gewicht uit $store of log het hier';
  }

  @override
  String hbOffer(String store) {
    return 'Heb je een weegschaal of andere app die opslaat in $store? Lees daar je gewicht, lichaamsvet en vetvrije massa uit. Ze blijven op deze telefoon.';
  }

  @override
  String hbOn(String store) {
    return 'Gewicht, lichaamsvet en vetvrije massa komen uit $store en blijven op deze telefoon. Een gewicht dat je hier logt, gaat voor op die dag.';
  }

  @override
  String hbNothing(String store) {
    return 'Er kwam niets uit $store. Als je gewicht daar staat, controleer dan of Sore Today het mag lezen: in de Gezondheid-app, je profiel, dan Apps.';
  }

  @override
  String hbNothingAndroid(String store) {
    return 'Er kwam niets uit $store. Als je gewicht daar staat, controleer dan of Sore Today het mag lezen in de app-machtigingen van $store.';
  }

  @override
  String hbNothingSub(String store) {
    return 'Nog niets in $store. Log je gewicht hier';
  }

  @override
  String hbFailed(String store) {
    return '$store openen is niet gelukt';
  }

  @override
  String hbFrom(String store) {
    return '$store';
  }

  @override
  String hbSheetFromStore(String store) {
    return 'Dit gewicht komt uit $store; wijzig of verwijder het daar. Een gewicht dat je hier opslaat, komt er voor deze dag voor in de plaats.';
  }

  @override
  String hbStop(String store) {
    return 'Stoppen met lezen uit $store';
  }

  @override
  String get hbComposition => 'Lichaamssamenstelling';

  @override
  String get hbBodyFat => 'Lichaamsvet';

  @override
  String get hbLeanMass => 'Vetvrije massa';

  @override
  String get hbFatMass => 'Vetmassa';

  @override
  String get hbFatMassHint => 'Gewicht maal lichaamsvet, op dagen met allebei.';

  @override
  String hbChangeSince(String change, String day) {
    return '$change sinds $day';
  }

  @override
  String hbNoneRecent(String day) {
    return '$day · geen in de laatste 3 maanden';
  }

  @override
  String get hbReadAll => 'Alles opnieuw lezen';

  @override
  String hbReadingNow(String store) {
    return '$store wordt gelezen…';
  }

  @override
  String get hbReadJustNow => 'Net bijgewerkt';

  @override
  String get hbReadUnderMinute => 'Minder dan een minuut geleden gelezen';

  @override
  String hbReadMinutesAgo(int minutes) {
    return '$minutes min geleden gelezen';
  }

  @override
  String hbReadHoursAgo(int hours) {
    return '$hours u geleden gelezen';
  }

  @override
  String hbReadOn(String day) {
    return 'Laatst gelezen $day';
  }

  @override
  String hbReadNothingNew(String store) {
    return 'Niets nieuws in $store';
  }

  @override
  String hbReadNew(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count nieuwe waarden',
      one: '1 nieuwe waarde',
    );
    return '$_temp0';
  }

  @override
  String hbReadFailed(String store) {
    return '$store kon nu niet worden gelezen. Trek omlaag om het opnieuw te proberen.';
  }

  @override
  String get hbSumWeight => 'Gewicht';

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
    return '$count weggelaten als onwaarschijnlijk';
  }

  @override
  String hbSumTitle(String store, String parts) {
    return 'Gelezen uit $store: $parts';
  }

  @override
  String get remindGroup => 'Plan en herinneringen';

  @override
  String get remindWeekPlanHint => 'Een routine voor elke trainingsdag';

  @override
  String get remindWorkout => 'Trainingsherinnering';

  @override
  String get remindWorkoutHint =>
      'Op dagen met een geplande training die nog niet begonnen is';

  @override
  String get remindTime => 'Herinneren om';

  @override
  String get remindDenied =>
      'Meldingen staan uit voor Sore Today. Sta ze toe in de systeeminstellingen.';

  @override
  String get remindTitle => 'Tijd om te trainen';

  @override
  String get remindBody => 'Er staat vandaag een training gepland.';

  @override
  String get remindKeepAwake => 'Scherm aan houden';

  @override
  String get ciRemindTitle => 'Ochtendcheck-in';

  @override
  String get ciRemindBody => 'Hoe voel je je vandaag? Drie snelle vragen.';

  @override
  String get ciRemindRow => 'Herinnering voor check-in';

  @override
  String ciRemindAt(String time) {
    return 'Herinner me om $time';
  }

  @override
  String get ciRemindHint =>
      'Eén melding zolang de check-in van vandaag openstaat.';

  @override
  String get ciRemindNeedsCheckIn =>
      'Werkt alleen als de dagelijkse check-in aanstaat.';

  @override
  String get remindKeepAwakeHint => 'Zolang een training openstaat';

  @override
  String get rtFreeWorkout => 'Vrije training';

  @override
  String get rtEmptyWorkoutTitle => 'Voeg je eerste oefening toe';

  @override
  String get rtEmptyWorkoutBody =>
      'Train vandaag wat je wilt. Als je klaar bent, kun je het als routine bewaren.';

  @override
  String get rtReorderExercises => 'Volgorde oefeningen wijzigen';

  @override
  String get rtReorder => 'Volgorde wijzigen';

  @override
  String get rtReorderHint => 'Sleep een oefening naar de plek die je wilt.';

  @override
  String get rtDiscardWorkout => 'Training weggooien';

  @override
  String get workoutPause => 'Training pauzeren';

  @override
  String get workoutResumeAction => 'Training hervatten';

  @override
  String get workoutPaused => 'Gepauzeerd';

  @override
  String get workoutPausedBody =>
      'De trainingsklok en de rusttimer staan stil.';

  @override
  String get workoutResume => 'Hervatten';

  @override
  String get rtDiscardWorkoutTitle => 'Deze training weggooien?';

  @override
  String get rtDiscardWorkoutBody =>
      'Alles wat erin is gelogd, wordt verwijderd.';

  @override
  String get rtSaveAsRoutine => 'Als routine opslaan';

  @override
  String get rtRoutineSaved => 'Opgeslagen in je routines';

  @override
  String get rtUpdateRoutine => 'Routine bijwerken';

  @override
  String get rtUpdateRoutineBody =>
      'Je hebt anders getraind dan de routine zegt.';

  @override
  String get rtRoutineUpdated => 'Routine bijgewerkt';

  @override
  String get rtRoutineName => 'Naam van routine';

  @override
  String get rtRoutineNameHint => 'bijv. Bovenlichaam';

  @override
  String get rtSegmentProgram => 'Programma';

  @override
  String get rtSegmentRoutines => 'Routines';

  @override
  String get rtNoRoutinesTitle => 'Nog geen routines';

  @override
  String get rtNoRoutinesBody =>
      'Een routine is een training die je herhaalt: oefeningen met hun sets. Bouw je eigen routine of begin met een sjabloon.';

  @override
  String get rtNewRoutine => 'Nieuwe routine';

  @override
  String get rtEditRoutine => 'Routine bewerken';

  @override
  String get rtRoutineEmptyBody => 'Voeg de oefeningen van deze routine toe.';

  @override
  String get rtRoutinesHint =>
      'Tik op een routine om hem te zien · sleep voor volgorde';

  @override
  String get rtBrowseTemplates => 'Kant-en-klare routines';

  @override
  String get rtStart => 'Start';

  @override
  String get rtStartWorkout => 'Training starten';

  @override
  String get rtRoutineOptions => 'Routine-opties';

  @override
  String get rtNewFolder => 'Nieuwe map';

  @override
  String get rtFolderName => 'Mapnaam';

  @override
  String get rtRenameFolder => 'Map hernoemen';

  @override
  String get rtRenameFolderAction => 'Hernoemen';

  @override
  String get rtDeleteFolder => 'Map verwijderen';

  @override
  String rtDeleteFolderTitle(String name) {
    return '$name verwijderen?';
  }

  @override
  String get rtDeleteFolderBody =>
      'De map gaat weg; de routines blijven, buiten een map.';

  @override
  String get rtFolderOptions => 'Mapopties';

  @override
  String get rtNotInFolder => 'Niet in een map';

  @override
  String get rtMoveToFolder => 'Naar map verplaatsen';

  @override
  String get rtNoFolder => 'Geen map';

  @override
  String rtFolderCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count routines',
      one: '1 routine',
      zero: 'Leeg',
    );
    return '$_temp0';
  }

  @override
  String rtCollapseFolder(String name) {
    return '$name inklappen';
  }

  @override
  String rtExpandFolder(String name) {
    return '$name uitklappen';
  }

  @override
  String get rtFoldersHint =>
      'Tik op een routine om hem te zien · sleep routines en mappen om ze te ordenen of te verplaatsen';

  @override
  String get rtDeleteRoutine => 'Verwijderen';

  @override
  String rtDeleteRoutineTitle(String name) {
    return '$name verwijderen?';
  }

  @override
  String get rtDeleteRoutineBody =>
      'Trainingen die je ermee deed, blijven in je geschiedenis.';

  @override
  String get rtRoutineNotFound => 'Deze routine is er niet meer.';

  @override
  String rtLastTrained(String date) {
    return 'Laatst getraind $date';
  }

  @override
  String get rtAddToRoutines => 'Aan mijn routines toevoegen';

  @override
  String get rtAddToPrograms => 'Aan mijn programma’s toevoegen';

  @override
  String rtRoutineAdded(String name) {
    return '$name toegevoegd aan je routines';
  }

  @override
  String rtProgramStarted(String name) {
    return '$name is nu je programma';
  }

  @override
  String rtDayCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dagen',
      one: '1 dag',
    );
    return '$_temp0';
  }

  @override
  String get rtStartEmptyWorkout => 'Lege training starten';

  @override
  String get rtTodayTitle => 'Klaar om te trainen?';

  @override
  String get rtMyRoutines => 'Mijn routines';

  @override
  String get rtAllRoutines => 'Alle routines';

  @override
  String get rtWorkoutInProgress => 'Training bezig';

  @override
  String get rtOtherWorkout => 'Andere training';

  @override
  String get rtOtherWorkoutBody =>
      'Train vandaag iets anders. Je programma blijft waar het is.';

  @override
  String get rtOpenWorkoutTitle => 'Er is een training bezig';

  @override
  String rtOpenWorkoutBody(String name) {
    return '$name is nog niet afgerond.';
  }

  @override
  String get rtFinishAndStartNew => 'Afronden en nieuwe starten';

  @override
  String get rtContinueWorkout => 'Verder trainen';

  @override
  String get leaveWorkoutTitle => 'Deze training verlaten?';

  @override
  String get leaveWorkoutBody =>
      'Hij loopt door tot je hem afrondt of weggooit.';

  @override
  String get keepWorkoutRunning => 'Training laten lopen';

  @override
  String get workoutInProgressResume => 'Hervatten';

  @override
  String get workoutPausedBarTitle => 'Training gepauzeerd';

  @override
  String get workoutPausedBarOpen => 'Openen';

  @override
  String get workoutInProgressBarHint => 'Lopende training openen';

  @override
  String rtPausedBodyPlain(String day) {
    return 'Je plek is bewaard: $day is aan de beurt als je terugkomt.';
  }

  @override
  String get editProgramTitle => 'Programma bewerken';

  @override
  String get editDayTitle => 'Dag bewerken';

  @override
  String get editEdit => 'Bewerken';

  @override
  String get editClose => 'Sluiten';

  @override
  String get editDone => 'Klaar';

  @override
  String get editAdd => 'Toevoegen';

  @override
  String get editCreate => 'Maken';

  @override
  String get editSaved => 'Programma opgeslagen';

  @override
  String get editFewer => 'Minder';

  @override
  String get editMore => 'Meer';

  @override
  String get editDragHandle => 'Sleep voor volgorde';

  @override
  String get editDuplicate => 'Dupliceren';

  @override
  String editCopyName(String name) {
    return '$name (kopie)';
  }

  @override
  String get editDiscard => 'Weggooien';

  @override
  String get editDiscardTitle => 'Je wijzigingen weggooien?';

  @override
  String get editDiscardBody =>
      'Wat je hier hebt gewijzigd, is niet opgeslagen.';

  @override
  String get unsavedTitle => 'Je wijzigingen opslaan?';

  @override
  String get unsavedKeepEditing => 'Verder bewerken';

  @override
  String get editCannotSave =>
      'Dit kan nog niet worden opgeslagen. Controleer de namen van het programma en de dagen.';

  @override
  String get editNameRequired => 'Geef het een naam.';

  @override
  String get editProblemProgramName => 'Het programma heeft een naam nodig';

  @override
  String get editProblemDayName => 'Elke dag heeft een naam nodig';

  @override
  String get editProblemNoDays => 'Voeg minstens één dag toe';

  @override
  String get editDayName => 'Naam van dag';

  @override
  String get editExtraSets => 'Extra sets toegestaan';

  @override
  String get editDayHint =>
      'Tik voor sets · houd vast of sleep voor volgorde · veeg om te verwijderen';

  @override
  String get editDayEmptyTitle => 'Nog geen oefeningen';

  @override
  String get editDayEmptyBody => 'Tot je er een toevoegt, is dit een rustdag.';

  @override
  String get editAddExercise => 'Oefening toevoegen';

  @override
  String get editExerciseOptions => 'Oefeningsopties';

  @override
  String get editSets => 'Sets bewerken';

  @override
  String get editReplaceExercise => 'Oefening vervangen';

  @override
  String get editSupersetWithNext => 'Superset met de volgende';

  @override
  String get editLeaveSuperset => 'Uit de superset halen';

  @override
  String get editSupersetOptions => 'Supersetopties';

  @override
  String get editSupersetAdd => 'Oefening aan superset toevoegen';

  @override
  String get editSupersetUnlink => 'Loskoppelen';

  @override
  String get editSupersetRemove => 'Superset verwijderen';

  @override
  String get editSupersetRemoved => 'Superset verwijderd.';

  @override
  String get editSupersetHelp =>
      'Van elke oefening om de beurt één set is een ronde, daarna de rust.';

  @override
  String get editRounds => 'Rondes';

  @override
  String get editRoundRest => 'Rust na elke ronde';

  @override
  String editRoundNumber(int number) {
    return 'Ronde $number';
  }

  @override
  String get editAddRound => 'Ronde toevoegen';

  @override
  String get editRemoveRound => 'Ronde verwijderen';

  @override
  String editSupersetRounds(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count rondes',
      one: '1 ronde',
    );
    return '$_temp0';
  }

  @override
  String editSupersetRest(String rest) {
    return '$rest rust na elke ronde';
  }

  @override
  String get editRemoveExercise => 'Verwijderen';

  @override
  String editExerciseRemoved(String name) {
    return '$name verwijderd';
  }

  @override
  String get editWarmups => 'Warming-upsets';

  @override
  String get editAllSets => 'Alle sets';

  @override
  String get editAddSet => 'Set toevoegen';

  @override
  String get editRemoveSet => 'Set verwijderen';

  @override
  String get editRepsHint => 'Herhalingen, bijv. 8-12';

  @override
  String get editTimeHint => 'Tijd, bijv. 30 s';

  @override
  String get editTextHint => 'Doel';

  @override
  String get editRirTooltip => 'Intensiteitsdoel (RIR)';

  @override
  String get editRirNone => 'Geen RIR';

  @override
  String get editRirNoneLong => 'Geen RIR-doel';

  @override
  String get editRirFailure => 'RIR 0 · tot falen';

  @override
  String get editRestTooltip => 'Rust na de set';

  @override
  String get editRestNone => 'Geen rust ingesteld';

  @override
  String get editIntensityHint =>
      'Toegevoegd na de laatste werkset: dropsets, partials, myo-reps, holds.';

  @override
  String get editFieldTarget => 'Doel';

  @override
  String get editPercentAdd => 'Gewicht in % van 1RM';

  @override
  String get editPercentField => '% van 1RM';

  @override
  String get editPercentHint => '75-80';

  @override
  String get editPercentMaxOf => '1RM van';

  @override
  String get editPercentMaxAnother => 'Een andere oefening';

  @override
  String editPercentMaxKnown(String weight) {
    return '≈ $weight uit je laatste 4 maanden';
  }

  @override
  String get editPercentMaxUnknown =>
      'Nog niet bekend: geen recente sets van 12 herhalingen of minder';

  @override
  String get editPercentMaxBodyweight =>
      'Oefening met eigen gewicht: er wordt geen gewicht berekend';

  @override
  String get editFieldLoad => 'Gewicht';

  @override
  String get editFieldLoadHint => '-25%';

  @override
  String get editFieldRange => 'Bewegingsbereik';

  @override
  String get editFieldRangeHint => 'bijv. gestrekte helft';

  @override
  String get editFieldSeconds => 'Seconden';

  @override
  String get editFieldPosition => 'Positie';

  @override
  String get editFieldPositionHint => 'bijv. op rek';

  @override
  String get editFieldTechnique => 'Techniek';

  @override
  String get editFieldTechniqueHint => 'bijv. rest-pause';

  @override
  String get editNotes => 'Notities';

  @override
  String get editRestNote => 'Rust in woorden';

  @override
  String get editRestNoteHint => 'bijv. 2–3 min';

  @override
  String get editSlotNote => 'Notitie bij deze oefening';

  @override
  String get editSlotNoteHint =>
      'Een aandachtspunt voor deze oefening op deze dag';

  @override
  String get editReachTitle => 'Voor welke weken is deze wijziging?';

  @override
  String editReachThisWeek(int week) {
    return 'Alleen week $week';
  }

  @override
  String get editReachThisWeekHint => 'Elke andere week blijft zoals hij is.';

  @override
  String editReachFromThisWeek(int week) {
    return 'Vanaf week $week';
  }

  @override
  String editReachFromThisWeekHint(int week, int last) {
    return 'Weken $week–$last. De weken ervoor blijven zoals ze zijn.';
  }

  @override
  String get editReachEveryWeek => 'Elke week';

  @override
  String editReachEveryWeekHint(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Alle $count weken, ook die al getraind zijn.',
      one: 'Het hele programma.',
    );
    return '$_temp0';
  }

  @override
  String get editReachCycleNote =>
      'Een nieuwe cyclus herhaalt het programma week voor week zoals je het hier achterlaat.';

  @override
  String get editProgramName => 'Naam van programma';

  @override
  String get editProgramNameHint => 'bijv. Boven / Onder';

  @override
  String get editProgramSummary => 'Samenvatting';

  @override
  String get editProgramSummaryHint => 'Een of twee regels over het programma';

  @override
  String get editProgramDescription => 'Beschrijving';

  @override
  String get editProgramDescriptionHint =>
      'Hoe je het uitvoert, hoe je opbouwt';

  @override
  String get editDays => 'Dagen';

  @override
  String editDaysOfWeek(int week) {
    return 'De dagen zoals ze zijn in week $week. Een tik opent de oefeningen.';
  }

  @override
  String get editNoDays => 'Nog geen dagen. Voeg de eerste toe.';

  @override
  String get editAddDay => 'Dag toevoegen';

  @override
  String get editDayOptions => 'Dagopties';

  @override
  String get editDayExercises => 'Oefeningen bewerken';

  @override
  String get editDayKept =>
      'Op deze dag zijn trainingen gelogd, dus hij blijft. Haal de oefeningen eruit om er een rustdag van te maken.';

  @override
  String get editRemoveDay => 'Dag verwijderen';

  @override
  String editDayRemoved(String name) {
    return '$name verwijderd';
  }

  @override
  String get editPickWeek => 'Andere week tonen';

  @override
  String get editPlanByWeeks => 'Plannen per week';

  @override
  String get editPlanByWeeksBody =>
      'Voor een plan dat van week tot week verandert: blokken, deloads, progressie. Zonder weken is het een gewone set routines.';

  @override
  String get editAddWeeks => 'Weken toevoegen';

  @override
  String get editAddWeek => 'Week toevoegen';

  @override
  String get editWeeksCount => 'Weken';

  @override
  String get editDaysCount => 'Dagen';

  @override
  String get editBlockName => 'Naam van blok';

  @override
  String get editBlockNameHint => 'bijv. Basis, Deload';

  @override
  String editWholeBlock(int first, int last) {
    return 'Hele blok hernoemen (weken $first–$last)';
  }

  @override
  String get editWeekNote => 'Notitie voor de week';

  @override
  String get editWeekNoteHint => 'Waar deze week om draait';

  @override
  String get editRemoveWeek => 'Week verwijderen';

  @override
  String get editWeekLocked =>
      'Weken die je in deze cyclus al hebt getraind, houden hun plek, zodat het log bij zijn week blijft.';

  @override
  String editWeekDuplicated(int week, int copy) {
    return 'Week $week gekopieerd als week $copy';
  }

  @override
  String editWeekRemoved(int week) {
    return 'Week $week verwijderd';
  }

  @override
  String get editNoSchedule =>
      'Geen vaste dagen: je traint de dagen op volgorde, wanneer je ook traint.';

  @override
  String get editSetSchedule => 'Weekdagen plannen';

  @override
  String get editRemoveSchedule => 'Schema verwijderen';

  @override
  String editScheduleDay(String weekday) {
    return 'Wat train je op $weekday';
  }

  @override
  String get editReset => 'Terug naar geïmporteerde versie';

  @override
  String get editResetTitle => 'Programma resetten?';

  @override
  String get editResetBody =>
      'Het plan gaat terug naar hoe het is geïmporteerd. Je log blijft. Er wordt niets bewaard tot je opslaat.';

  @override
  String get editResetConfirm => 'Resetten';

  @override
  String get editNewProgram => 'Nieuw programma';

  @override
  String get dayPlanned => 'Gepland';

  @override
  String exerciseCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count oefeningen',
      one: '1 oefening',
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
    return '$hours u $minutes min';
  }

  @override
  String get warmupEmptyBar => 'lege stang';

  @override
  String get intensityLight => 'licht';

  @override
  String get intensityModerate => 'matig';

  @override
  String get intensityHeavy => 'zwaar';

  @override
  String tempoLabel(String tempo) {
    return 'tempo $tempo';
  }

  @override
  String get extraSetsAllowed => 'extra sets toegestaan';

  @override
  String planRest(String rest) {
    return 'rust $rest';
  }

  @override
  String get viewPlan => 'Plan bekijken';

  @override
  String pausedSince(String date) {
    return 'Sinds $date';
  }

  @override
  String pausedBody(String unit, String day, int week) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'cyclus',
      'other': 'week',
    });
    return 'Je plek is bewaard: $day in $_temp0 $week is aan de beurt als je terugkomt.';
  }

  @override
  String pausedBodyDone(String unit) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'doorloop',
      'other': 'cyclus',
    });
    return 'Deze $_temp0 is klaar. Hervat het programma om de volgende te starten.';
  }

  @override
  String get resumeProgram => 'Programma hervatten';

  @override
  String cycleLabel(String unit, int cycle) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'Doorloop',
      'other': 'Cyclus',
    });
    return '$_temp0 $cycle';
  }

  @override
  String cycleDoneSummary(String unit, int done, int total) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'doorloop',
      'other': 'cyclus',
    });
    return '$done van $total trainingen gedaan. Start de volgende $_temp0 om het programma opnieuw te doen; deze blijft in je geschiedenis.';
  }

  @override
  String startCycle(String unit, int cycle) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'Doorloop',
      'other': 'Cyclus',
    });
    return '$_temp0 $cycle starten';
  }

  @override
  String lookBack(String unit) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'doorloop',
      'other': 'cyclus',
    });
    return 'Terugkijken op de $_temp0';
  }

  @override
  String get planOfTheDay => 'Plan van de dag';

  @override
  String moreExercises(int count) {
    return '+ $count meer';
  }

  @override
  String get thisWeek => 'Deze week';

  @override
  String workoutsOf(int done, int total) {
    return '$done/$total';
  }

  @override
  String dayNumber(int number) {
    return 'Dag $number';
  }

  @override
  String weekNote(String unit, int week) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'cyclus',
      'other': 'week',
    });
    return 'Notitie voor $_temp0 $week';
  }

  @override
  String get lastWorkout => 'Laatste training';

  @override
  String get dayToday => 'vandaag';

  @override
  String get dayYesterday => 'gisteren';

  @override
  String daysAgo(int days) {
    return '$days dagen geleden';
  }

  @override
  String programAdded(String program) {
    return '$program toegevoegd aan je programma’s';
  }

  @override
  String get obSkipSetup => 'Instellen overslaan';

  @override
  String get obSkip => 'Overslaan';

  @override
  String get obBack => 'Terug';

  @override
  String get obContinue => 'Verder';

  @override
  String obProgress(int step, int total) {
    return 'Stap $step van $total';
  }

  @override
  String get obWelcomeTitle => 'Welkom bij Sore Today';

  @override
  String get obWelcomeBody =>
      'Al je training op één plek. Dit kun je hier doen:';

  @override
  String get obWelcomeProgram => 'Een programma volgen';

  @override
  String get obWelcomeProgramHint =>
      'Week voor week, met geplande sets, herhalingen en intensiteit.';

  @override
  String get obWelcomeRoutines => 'Je eigen routines bouwen';

  @override
  String get obWelcomeRoutinesHint =>
      'Bewaar trainingen die je fijn vindt en start ze met één tik.';

  @override
  String get obWelcomeSmart => 'Een slimme training krijgen';

  @override
  String get obWelcomeSmartHint =>
      'Gemaakt voor de gym waar je bent en de spieren die uitgerust zijn.';

  @override
  String get obWelcomeProgress => 'Je voortgang volgen';

  @override
  String get obWelcomeProgressHint =>
      'Elke set en elk record, en hoe je sterker wordt.';

  @override
  String get obWelcomeStart => 'Laten we beginnen';

  @override
  String get obWelcomeTime =>
      'Duurt ongeveer een minuut. Je kunt alles later wijzigen.';

  @override
  String get obGoalTitle => 'Wat is je hoofddoel?';

  @override
  String get obGoalHint =>
      'Zo kunnen we de juiste programma’s en trainingen voorstellen.';

  @override
  String get obGoalLoseFat => 'Vet verliezen';

  @override
  String get obGoalLoseFatHint =>
      'Train regelmatig en behoud je kracht terwijl je droger wordt.';

  @override
  String get obGoalGeneral => 'Algemene fitheid';

  @override
  String get obGoalGeneralHint => 'Voel je fit, beweeg goed en blijf gezond.';

  @override
  String get obGoalMuscle => 'Spieren opbouwen';

  @override
  String get obGoalMuscleHint =>
      'Laat je spieren groeien met genoeg trainingsvolume.';

  @override
  String get obGoalStrength => 'Sterker worden';

  @override
  String get obGoalStrengthHint => 'Til zwaarder op de grote lifts.';

  @override
  String get obExpTitle => 'Hoelang doe je al aan krachttraining?';

  @override
  String get obExpHint => 'Zo beginnen voorstellen op het juiste niveau.';

  @override
  String get obExpBeginner => 'Net begonnen';

  @override
  String get obExpBeginnerHint => 'Minder dan een jaar, of vanaf vandaag.';

  @override
  String get obExpIntermediate => 'Een tijdje';

  @override
  String get obExpIntermediateHint => 'Een tot drie jaar regelmatig getraind.';

  @override
  String get obExpAdvanced => 'Vele jaren';

  @override
  String get obExpAdvancedHint => 'Meer dan drie jaar, en je kent je cijfers.';

  @override
  String get obDaysTitle => 'Hoeveel dagen per week kun je trainen?';

  @override
  String get obDaysHint =>
      'Wees realistisch: komen opdagen wint van een perfect plan.';

  @override
  String obDaysCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dagen per week',
      one: '1 dag per week',
    );
    return '$_temp0';
  }

  @override
  String get obDays2Hint => 'Hele lichaam, twee keer per week';

  @override
  String get obDays3Hint => 'Een klassiek begin';

  @override
  String get obDays4Hint => 'Boven- en onderlichaam, elk twee keer';

  @override
  String get obDays5Hint => 'Meer tijd voor elke spier';

  @override
  String get obDays6Hint => 'Voor wie er echt voor gaat';

  @override
  String get obPlaceTitle => 'Waar train je?';

  @override
  String get obPlaceHint =>
      'We stellen je gym in, zodat je alleen oefeningen ziet die je daar kunt doen.';

  @override
  String get obPlaceCommercial => 'Grote gym';

  @override
  String get obPlaceCommercialHint =>
      'Barbells, machines, kabels en dumbbells.';

  @override
  String get obPlaceHome => 'Thuisgym';

  @override
  String get obPlaceHomeHint =>
      'Dumbbells, een bank, banden en een optrekstang.';

  @override
  String get obPlaceHotel => 'Hotel of op reis';

  @override
  String get obPlaceHotelHint => 'Een kleine gym met dumbbells en een bank.';

  @override
  String get obPlaceBodyweight => 'Alleen eigen gewicht';

  @override
  String get obPlaceBodyweightHint => 'Helemaal geen materiaal.';

  @override
  String get obPlaceFooter =>
      'Je kunt het materiaal altijd wijzigen in Instellingen → Gyms.';

  @override
  String get obGymNameCommercial => 'Mijn gym';

  @override
  String get obGymNameHome => 'Thuisgym';

  @override
  String get obGymNameHotel => 'Hotelgym';

  @override
  String get obGymNameBodyweight => 'Eigen gewicht';

  @override
  String get obHistoryTitle => 'Neem je geschiedenis mee';

  @override
  String get obHistoryHint =>
      'Kom je van een andere app? Neem je trainingen mee, dan lopen je records en voortgang door.';

  @override
  String get srcHevyHow =>
      'Ga in Hevy naar Profile → Settings → Export & Import Data → Export Workouts en bewaar het CSV-bestand in Bestanden.';

  @override
  String get srcStrongHow =>
      'Ga in Strong naar Profile → Settings → Export Strong Data en bewaar het CSV-bestand in Bestanden.';

  @override
  String get srcFitNotesHow =>
      'Ga in FitNotes naar Settings → Spreadsheet Export, exporteer je trainingen als CSV en bewaar het bestand in Bestanden.';

  @override
  String get srcFitbodHow =>
      'Ga in Fitbod naar Settings → Export Workout Data en bewaar het CSV-bestand in Bestanden.';

  @override
  String get srcSoreToday => 'SoreToday (oude app)';

  @override
  String get srcSoreTodayHow =>
      'Ga in de oude SoreToday-app naar Settings → Export progress en bewaar het bestand. Je programma, log en notities komen mee.';

  @override
  String get srcSoreTodayCsvHow =>
      'Ga in Sore Today naar Instellingen → CSV exporteren en bewaar het bestand. Kies workouts.csv (pak de export eerst uit als hij als .zip kwam).';

  @override
  String get srcChooseFile => 'Exportbestand kiezen';

  @override
  String get srcFresh => 'Ik begin opnieuw';

  @override
  String get srcFreshHint =>
      'Niets om mee te nemen. Je log begint met je eerste training.';

  @override
  String srcImportedTitle(String app) {
    return 'Geïmporteerd uit $app';
  }

  @override
  String srcImportedWorkouts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count trainingen',
      one: '1 training',
    );
    return '$_temp0';
  }

  @override
  String srcImportedExercises(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count nieuwe oefeningen',
      one: '1 nieuwe oefening',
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
  String get srcScreenTitle => 'Importeren uit een andere app';

  @override
  String get srcScreenHint =>
      'Kies de app waar je trainingen in staan. Er wordt niets opgeslagen tot je hebt gecontroleerd wat er binnenkomt.';

  @override
  String get obStartTitle => 'Hoe wil je beginnen?';

  @override
  String get obStartHint =>
      'Kies er een. De andere blijven één tik weg op Vandaag.';

  @override
  String get obStartProgram => 'Een kant-en-klaar programma volgen';

  @override
  String get obStartProgramHint =>
      'Kies een bewezen plan en de app zegt je elke dag wat je moet doen.';

  @override
  String get obStartSmart => 'Een slimme training krijgen';

  @override
  String get obStartSmartHint =>
      'Elke dag een nieuwe training op basis van je gym, doel en herstel.';

  @override
  String get obStartRoutine => 'Mijn eigen routine bouwen';

  @override
  String get obStartRoutineHint =>
      'Kies je oefeningen en bewaar ze als routine.';

  @override
  String get obStartWorkout => 'Gewoon een training starten';

  @override
  String get obStartWorkoutHint =>
      'Begin leeg en voeg onderweg oefeningen toe.';

  @override
  String get todayMorning => 'Goedemorgen';

  @override
  String get todayAfternoon => 'Goedemiddag';

  @override
  String get todayEvening => 'Goedenavond';

  @override
  String get todayStatusNew => 'Tijd voor je eerste training.';

  @override
  String get todayStatusDone => 'Goed gewerkt vandaag. Rust lekker uit.';

  @override
  String get todayStartTitle => 'Een training starten';

  @override
  String get todayStartBody =>
      'Begin leeg en voeg onderweg oefeningen toe, of start hieronder een van je routines.';

  @override
  String get gsTitle => 'Aan de slag';

  @override
  String gsProgress(int done, int total) {
    return '$done van $total gedaan';
  }

  @override
  String get gsHide => 'Verbergen';

  @override
  String get gsGym => 'Stel je gym in';

  @override
  String get gsGymHint => 'Zie alleen oefeningen die je daar kunt doen.';

  @override
  String get gsPlan => 'Kies een programma of maak een routine';

  @override
  String get gsPlanHint => 'Heb een plan klaar om met één tik te starten.';

  @override
  String get gsImport => 'Importeer je geschiedenis';

  @override
  String get gsImportHint => 'Uit Hevy, Strong, FitNotes, Fitbod of SoreToday.';

  @override
  String get gsWorkout => 'Log je eerste training';

  @override
  String get gsWorkoutHint => 'Start er nu een; voeg onderweg oefeningen toe.';

  @override
  String get gsDone => 'Klaar';

  @override
  String get rtEmptyTitle => 'Wat is een routine?';

  @override
  String get rtEmptyBody =>
      'Een training die je bewaart: je oefeningen en sets, met één tik te starten.';

  @override
  String get rtCreateRoutine => 'Routine maken';

  @override
  String get settingsSetupAgain => 'Instellen opnieuw doen';

  @override
  String get settingsSetupAgainHint =>
      'Doel, gym en geschiedenis, zoals bij de eerste start.';

  @override
  String get dayNotFound => 'Deze dag hoort niet bij het programma.';

  @override
  String get restDayBody =>
      'Rustdag. Niets te trainen; herstel hoort bij het plan.';

  @override
  String finishedOn(String date) {
    return 'Afgerond $date';
  }

  @override
  String startedOn(String date) {
    return 'Gestart $date';
  }

  @override
  String setsLoggedTotal(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count sets gelogd',
      one: '1 set gelogd',
    );
    return '$_temp0';
  }

  @override
  String get viewInHistory => 'bekijk in geschiedenis';

  @override
  String setsLogged(int logged, int planned) {
    return '$logged/$planned sets';
  }

  @override
  String supersetLabel(String group) {
    return 'Superset $group';
  }

  @override
  String get workingSets => 'Werksets';

  @override
  String get intensitySets => 'Intensiteitssets';

  @override
  String get trainThisNext => 'Deze dag als volgende trainen';

  @override
  String get resumeToTrainTitle => 'Het programma is gepauzeerd';

  @override
  String get resumeToTrainBody => 'Deze training starten hervat het programma.';

  @override
  String get resumeAndStart => 'Hervatten en starten';

  @override
  String get actionCancel => 'Annuleren';

  @override
  String get aboutProgram => 'Over het programma';

  @override
  String get aboutRoutines => 'Over de routines';

  @override
  String programVersion(String version) {
    return 'v$version';
  }

  @override
  String cycleProgress(String unit) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'doorloop',
      'other': 'cyclus',
    });
    return 'Voortgang van $_temp0';
  }

  @override
  String get intensityTechniques => 'Intensiteitstechnieken';

  @override
  String get weeklySchedule => 'Weekschema';

  @override
  String weeksTitle(String unit) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'Cycli',
      'other': 'Weken',
    });
    return '$_temp0';
  }

  @override
  String get currentWeek => 'Huidig';

  @override
  String get manageProgram => 'Programma beheren';

  @override
  String get pauseProgram => 'Programma pauzeren';

  @override
  String get pauseProgramHint =>
      'Voor een pauze of training buiten het programma. Je plek blijft bewaard.';

  @override
  String get resumeProgramHint => 'Ga verder waar je pauzeerde.';

  @override
  String startCycleHint(String unit) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'cyclus',
      'other': 'week',
    });
    String _temp1 = intl.Intl.selectLogic(unit, {
      'cycle': 'doorloop',
      'other': 'cyclus',
    });
    return 'Doet het programma opnieuw vanaf $_temp0 1. Deze $_temp1 blijft in je geschiedenis.';
  }

  @override
  String restartCycle(String unit, int cycle) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'Doorloop',
      'other': 'Cyclus',
    });
    return '$_temp0 $cycle opnieuw beginnen';
  }

  @override
  String restartCycleHint(String unit, int count) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'doorloop',
      'other': 'cyclus',
    });
    String _temp1 = intl.Intl.selectLogic(unit, {
      'cycle': 'doorloop',
      'other': 'cyclus',
    });
    String _temp2 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Verwijdert de $count trainingen van deze $_temp0 en begint opnieuw.',
      one: 'Verwijdert de 1 training van deze $_temp1 en begint opnieuw.',
    );
    return '$_temp2';
  }

  @override
  String restartCycleNothing(String unit) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'doorloop',
      'other': 'cyclus',
    });
    return 'Nog niets gelogd in deze $_temp0.';
  }

  @override
  String get programLibrary => 'Programma’s';

  @override
  String get programLibraryHint =>
      'Wissel naar een ander programma of importeer er een.';

  @override
  String nextCycleTitle(String unit, int cycle) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'Doorloop',
      'other': 'Cyclus',
    });
    return '$_temp0 $cycle starten?';
  }

  @override
  String nextCycleBody(String unit, int cycle) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'cyclus',
      'other': 'week',
    });
    String _temp1 = intl.Intl.selectLogic(unit, {
      'cycle': 'doorloop',
      'other': 'cyclus',
    });
    return 'Het programma begint opnieuw vanaf $_temp0 1. Alles wat je in $_temp1 $cycle hebt gelogd, blijft in je geschiedenis.';
  }

  @override
  String get nextCycleConfirm => 'Start';

  @override
  String restartCycleTitle(String unit, int cycle) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'Doorloop',
      'other': 'Cyclus',
    });
    return '$_temp0 $cycle opnieuw beginnen?';
  }

  @override
  String restartCycleBody(String unit, int count) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'doorloop',
      'other': 'cyclus',
    });
    String _temp1 = intl.Intl.selectLogic(unit, {
      'cycle': 'doorloop',
      'other': 'cyclus',
    });
    String _temp2 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Alle $count trainingen van deze $_temp0 worden verwijderd met elke set die erin gelogd is.',
      one:
          'De 1 training van deze $_temp1 wordt verwijderd met elke set die erin gelogd is.',
    );
    String _temp3 = intl.Intl.selectLogic(unit, {
      'cycle': 'doorlopen',
      'other': 'cycli',
    });
    return '$_temp2 Andere $_temp3 en je notities blijven. Dit kan niet ongedaan worden gemaakt.';
  }

  @override
  String get restartCycleConfirm => 'Verwijderen en opnieuw beginnen';

  @override
  String get noProgramTitle => 'Nog geen programma';

  @override
  String get noProgramBody =>
      'Een programma plant je training week voor week: welke dagen, welke oefeningen, hoeveel sets en hoe zwaar. Kies een kant-en-klaar programma en de app zegt je elke dag wat je moet doen.';

  @override
  String get noProgramBrowse => 'Programma’s bekijken';

  @override
  String get importProgram => 'Importeren uit bestand';

  @override
  String get libraryEmpty =>
      'Nog geen programma’s op dit apparaat. Importeer een programmabestand of een export uit SoreToday.';

  @override
  String get importNotAProgram =>
      'Dit bestand is geen programma en geen export uit SoreToday.';

  @override
  String get programActive => 'Actief';

  @override
  String get programOptions => 'Programma-opties';

  @override
  String get useProgram => 'Dit programma gebruiken';

  @override
  String get deleteProgram => 'Programma verwijderen';

  @override
  String switchProgramTitle(String program) {
    return 'Wisselen naar $program?';
  }

  @override
  String switchProgramBody(String current) {
    return '$current houdt zijn cyclus en log, dus je kunt altijd terug.';
  }

  @override
  String get switchProgramBodyFirst => 'Dit wordt het programma dat je volgt.';

  @override
  String get switchProgramConfirm => 'Wisselen';

  @override
  String deleteProgramTitle(String program) {
    return '$program verwijderen?';
  }

  @override
  String get deleteProgramBody =>
      'Het programma wordt van dit apparaat verwijderd.';

  @override
  String deleteProgramBodyLogged(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'De $count trainingen die je erin deed, blijven',
      one: 'De 1 training die je erin deed, blijft',
    );
    return 'Het programma en je wijzigingen in het plan worden verwijderd. $_temp0 in je geschiedenis.';
  }

  @override
  String get deleteProgramConfirm => 'Verwijderen';

  @override
  String weekCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count weken',
      one: '1 week',
    );
    return '$_temp0';
  }

  @override
  String cycleCount(int count, int days) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count cycli',
      one: '1 cyclus',
    );
    return '$_temp0 van $days dagen';
  }

  @override
  String trainingDayCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count trainingsdagen',
      one: '1 trainingsdag',
    );
    return '$_temp0';
  }

  @override
  String trainingDayRange(int fewest, int most) {
    return '$fewest–$most trainingsdagen';
  }

  @override
  String workoutCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count trainingen',
      one: '1 training',
    );
    return '$_temp0';
  }

  @override
  String runPosition(int cycle, int week, int weeks) {
    return 'Cyclus $cycle · Week $week van $weeks';
  }

  @override
  String weekTitle(int week) {
    return 'Week $week';
  }

  @override
  String get programPaused => 'Programma gepauzeerd';

  @override
  String get restDay => 'Rustdag';

  @override
  String get startWorkout => 'Training starten';

  @override
  String get continueWorkout => 'Verder trainen';

  @override
  String get openWorkout => 'Training openen';

  @override
  String get upNext => 'Hierna';

  @override
  String get dayDone => 'Klaar';

  @override
  String get dayInProgress => 'Bezig';

  @override
  String cycleDoneTitle(String unit) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'Doorloop',
      'other': 'Cyclus',
    });
    return '$_temp0 afgerond';
  }

  @override
  String get importing => 'Importeren…';

  @override
  String get importNotAnExport => 'Dit bestand is geen export uit SoreToday.';

  @override
  String get importFailed => 'De import is niet gelukt. Er is niets gewijzigd.';

  @override
  String importDone(String program, int workouts, int sets, int notes) {
    return '$program geïmporteerd: $workouts trainingen, $sets sets, $notes notities';
  }

  @override
  String get loadFailed => 'Er ging iets mis bij het laden van je gegevens.';

  @override
  String get retry => 'Opnieuw proberen';

  @override
  String get plateChangeSettings => 'Stangen en schijven wijzigen';

  @override
  String get settingsDataResultRoutines => 'Routines';

  @override
  String get settingsDataResultGyms => 'Gyms';

  @override
  String warmupCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count warming-ups',
      one: '1 warming-up',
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
  String get setTypeWarmup => 'Warming-up';

  @override
  String get setTypeDrop => 'Dropset';

  @override
  String get setTypePartial => 'Partials';

  @override
  String get setTypeHold => 'Hold';

  @override
  String get setTypeMyoRep => 'Myo-reps';

  @override
  String get setTypeExtension => 'Verlenging';

  @override
  String ruleTipUp(String step, int reps) {
    return '+$step: alle sets haalden $reps';
  }

  @override
  String ruleTipDoubleUp(String step, int reps) {
    return '+$step: laatste set $reps herhalingen';
  }

  @override
  String get ruleTipClimb => 'zelfde gewicht, één herhaling meer';

  @override
  String ruleTipHold(int misses, int limit) {
    return 'herhalingen gemist, nog eens ($misses van $limit)';
  }

  @override
  String ruleTipReset(int misses) {
    String _temp0 = intl.Intl.pluralLogic(
      misses,
      locale: localeName,
      other: '$misses keer gemist op rij',
      one: 'herhalingen gemist',
    );
    return 'reset −10%: $_temp0';
  }

  @override
  String ruleTipRepsUp(int reps) {
    return '+1 herh.: alle sets haalden $reps';
  }

  @override
  String ruleTipRepsHold(int reps) {
    return 'nog eens, elke set naar $reps';
  }

  @override
  String ruleTipTimeUp(int seconds) {
    return '+$seconds s: elke set volgehouden';
  }

  @override
  String get ruleTipTimeHold => 'een set was te kort, nog eens';

  @override
  String ruleTipTimeReset(int misses) {
    return 'reset −10%: $misses te kort op rij';
  }

  @override
  String ruleRepsTarget(int reps) {
    return '$reps herh.';
  }

  @override
  String get ruleLabel => 'Progressie';

  @override
  String get ruleSheetTitle => 'Progressieregel';

  @override
  String get ruleRoutineHint =>
      'Voor elke oefening hier; een oefening kan ook een eigen regel volgen.';

  @override
  String get ruleNone => 'Klassieke tips';

  @override
  String get ruleNoneHelp =>
      'Tips bij elke set: volgend gewicht en herhalingen op basis van je beste sets, zoals in SoreToday.';

  @override
  String get ruleLinear => 'Lineair';

  @override
  String get ruleLinearHelp =>
      'Alle sets halen het doel: volgende keer één stap zwaarder.';

  @override
  String get ruleDouble => 'Dubbele progressie';

  @override
  String get ruleDoubleHelp =>
      'Klim door het herhalingsbereik, voeg dan gewicht toe en begin onderaan.';

  @override
  String get ruleGreyskull => 'Greyskull LP';

  @override
  String get ruleGreyskullHelp =>
      'Laatste set tot het maximum; 10+ herhalingen is een dubbele stap, gemist is −10%.';

  @override
  String get ruleTime => 'Tijd toevoegen';

  @override
  String get ruleTimeHelp =>
      'Elke set de hele tijd volgehouden: volgende keer 5 s langer.';

  @override
  String ruleInheritRoutine(String rule) {
    return 'Zoals de routine: $rule';
  }

  @override
  String ruleInheritDay(String rule) {
    return 'Zoals de dag: $rule';
  }

  @override
  String get ruleInheritHelp =>
      'Volgt de regel die voor alle oefeningen geldt.';

  @override
  String get ormTitle => 'Geschatte 1RM';

  @override
  String ormFrom(String weight, int reps, String date) {
    return 'van $weight × $reps · $date';
  }

  @override
  String get ormNone => 'Nog geen set van 12 herhalingen of minder.';

  @override
  String get ormCap => 'Geen schatting boven 12 herhalingen.';

  @override
  String get ormCalculator => 'Calculator';

  @override
  String ormWeight(String unit) {
    return 'Gewicht ($unit)';
  }

  @override
  String get ormReps => 'Herhalingen';

  @override
  String ormResult(String weight) {
    return '1RM ≈ $weight';
  }

  @override
  String get ormTable => 'Gewichten voor 1 tot 12 herhalingen';

  @override
  String ormRepsShort(int reps) {
    return '$reps×';
  }

  @override
  String get tipApply => 'Deze suggestie gebruiken';

  @override
  String tipWarmup(int percent) {
    return '$percent% van werkgewicht';
  }

  @override
  String get tipWarmupHistory => 'je warming-up van vorige keer';

  @override
  String get tipWarmupHistoryScaled => 'je warming-up, aangepast aan vandaag';

  @override
  String get tipWarmupAdjusted => 'volgt je warming-up';

  @override
  String get tipHistoryIncrease => 'vorige keer maximale herhalingen';

  @override
  String get tipHistoryDecrease => 'vorige keer onder het bereik';

  @override
  String tipAimHigher(int reps) {
    String _temp0 = intl.Intl.pluralLogic(
      reps,
      locale: localeName,
      other: 'meer dan $reps herhalingen',
      one: 'meer dan 1 herhaling',
    );
    return '$_temp0';
  }

  @override
  String get tipSynced => 'gelijk bij elke set';

  @override
  String get tipSessionIncrease => 'laatste set was licht';

  @override
  String get tipSessionTopHit => 'laatste set haalde de top';

  @override
  String get tipSessionCarry => 'zelfde als je laatste set';

  @override
  String get tipSessionDecrease => 'laatste set kwam tekort';

  @override
  String get tipWarmupIncrease => 'sterke warming-ups vandaag';

  @override
  String get tipWarmupDecrease => 'lichtere warming-ups vandaag';

  @override
  String get tipWarmupBased => 'op basis van de warming-ups van vandaag';

  @override
  String tipDeload(int percent) {
    return 'deload, $percent% van normaal';
  }

  @override
  String get tipReadinessHold => 'behouden vanwege Gereedheid';

  @override
  String get tipReadinessLighter => 'vandaag lichter';

  @override
  String tipPercent(String percent, String max) {
    return '$percent% van je max van $max';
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
    return '$percent% van $exercise';
  }

  @override
  String get tipAfterBreak => 'terug na een pauze';

  @override
  String tipDerived(int percent) {
    return '$percent% van werkset';
  }

  @override
  String get tipDerivedSame => 'zelfde als werkset';

  @override
  String tipDeloadBanner(String rir) {
    return 'Deload · RIR $rir of meer. Doe het vandaag rustiger.';
  }

  @override
  String tipBreakBanner(int days) {
    return '$days dagen sinds je laatste training. Voeg nog geen gewicht toe.';
  }

  @override
  String get tipReferenceUse => 'Als nieuwe referentie gebruiken';

  @override
  String get tipReferenceUndo => 'Nieuwe referentie · Ongedaan maken';

  @override
  String get tipReferenceTitle => 'Vandaag als nieuwe referentie gebruiken?';

  @override
  String tipReferenceBody(String exercise) {
    return 'Tips voor $exercise tellen vanaf de training van vandaag. Je oudere resultaten blijven in de geschiedenis.';
  }

  @override
  String get tipReferenceConfirm => 'Gebruiken';

  @override
  String get weeklyProgressTitle => 'Vergeleken met vorige week';

  @override
  String weeklyProgressBody(
    int previousWeek,
    String previousWeight,
    int week,
    String weight,
    String change,
  ) {
    return 'Laatste werkset, zelfde dag:\nWeek $previousWeek: $previousWeight\nWeek $week: $weight\nVerschil: $change';
  }

  @override
  String get refTitle => 'Voortgangsreferentie';

  @override
  String get refAll =>
      'Al je trainingen tellen mee voor de tips en de waarden in lege sets.';

  @override
  String refFrom(String date) {
    return 'Telt vanaf de training van $date. Eerdere trainingen tellen niet mee voor de tips en de waarden in lege sets; ze blijven in de geschiedenis.';
  }

  @override
  String get refClear => 'Alles meetellen';

  @override
  String get refMove => 'Verplaatsen';

  @override
  String get refChoose => 'Training kiezen';

  @override
  String get refPickTitle => 'Vanaf welke training tellen?';

  @override
  String get refPickHint =>
      'Deze training en die erna tellen mee; eerdere worden genegeerd.';

  @override
  String get plateButton => 'Schijven';

  @override
  String get plateTitle => 'Schijven';

  @override
  String get plateEzBar => 'EZ-stang';

  @override
  String get plateSmithBar => 'Smith machine-stang';

  @override
  String get plateTrapBar => 'Trap bar';

  @override
  String get plateNoBar => 'Geen stang';

  @override
  String plateSum(String bar, String side) {
    return '$bar + $side per kant';
  }

  @override
  String get platePerSide => 'Per kant';

  @override
  String get platePerSideDumbbell => 'Per kant van de dumbbell';

  @override
  String get plateNone => 'Geen schijven, alleen de stang.';

  @override
  String plateCount(int count, String plate) {
    return '$count × $plate';
  }

  @override
  String plateNotExact(String weight) {
    return '$weight kun je niet laden met jouw schijven.';
  }

  @override
  String plateUnderBar(String weight) {
    return '$weight is lichter dan de lege stang.';
  }

  @override
  String plateUse(String weight) {
    return '$weight gebruiken';
  }

  @override
  String workoutProgress(int done, int total) {
    return '$done van $total sets';
  }

  @override
  String get workoutMenu => 'Trainingsacties';

  @override
  String get workoutEmpty => 'Voor deze training is niets gepland.';

  @override
  String get workoutGone => 'Deze training bestaat niet meer.';

  @override
  String get resetWorkout => 'Training resetten';

  @override
  String get resetWorkoutTitle => 'Deze training opnieuw beginnen?';

  @override
  String get resetWorkoutBody =>
      'Alles wat erin gelogd, overgeslagen of gewisseld is, wordt verwijderd.';

  @override
  String get summaryTitle => 'Samenvatting';

  @override
  String get summaryDuration => 'Tijd';

  @override
  String get summaryVolume => 'Volume';

  @override
  String get summaryExercises => 'Oefeningen';

  @override
  String get summarySets => 'Sets';

  @override
  String summaryRecords(String names) {
    return 'Nieuw beste: $names';
  }

  @override
  String get sheetCancel => 'Annuleren';

  @override
  String get sheetSave => 'Opslaan';

  @override
  String get sheetDone => 'Klaar';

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
  String get badgeSkipped => 'Overgeslagen';

  @override
  String get badgeCompleted => 'Voltooid';

  @override
  String get supersetGroupLabel => 'Superset';

  @override
  String supersetWithRest(String rest) {
    return 'Superset · $rest rust na de ronde';
  }

  @override
  String get exerciseMenu => 'Oefeningsacties';

  @override
  String get actionSwap => 'Wisselen';

  @override
  String get actionEquipmentTaken => 'Materiaal bezet';

  @override
  String takenTitle(String equipment) {
    return '$equipment bezet';
  }

  @override
  String takenSetsToDo(String name, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$name · nog $count sets',
      one: '$name · nog 1 set',
    );
    return '$_temp0';
  }

  @override
  String get takenLater => 'Later in deze training';

  @override
  String takenDoFirst(String name) {
    return 'Eerst $name';
  }

  @override
  String takenThenBack(String name) {
    return 'Daarna terug naar $name';
  }

  @override
  String get takenInstead => 'Nu iets anders';

  @override
  String takenLastTime(String set) {
    return 'vorige keer $set';
  }

  @override
  String get takenNotDone => 'nog niet gedaan';

  @override
  String get takenSwapped => 'Gewisseld voor deze training';

  @override
  String takenMoved(String name, String first) {
    return '$name komt na $first';
  }

  @override
  String get actionLogging => 'Hoe sets worden gelogd';

  @override
  String get actionEditSets => 'Sets bewerken';

  @override
  String get editScopeTitle => 'Deze wijziging bewaren voor';

  @override
  String get editScopeToday => 'Alleen vandaag';

  @override
  String get editScopeRoutine => 'Vandaag en de routine';

  @override
  String get editScopeProgram =>
      'Vandaag en latere trainingen van het programma';

  @override
  String get editScopeProgramDetail =>
      'Latere weken houden hun eigen geplande sets. Een gewijzigd RIR-doel schuift elke week met dezelfde stap mee; andere wijzigingen gelden waar een week hetzelfde plande als vandaag.';

  @override
  String get actionAddNote => 'Notitie toevoegen';

  @override
  String get actionVideo => 'Video';

  @override
  String get actionExerciseHistory => 'Geschiedenis';

  @override
  String get actionSkip => 'Overslaan';

  @override
  String get skipExercise => 'Oefening overslaan';

  @override
  String get actionUnskip => 'Toch doen';

  @override
  String get actionCompleteExercise => 'Oefening voltooien';

  @override
  String get actionReopenExercise => 'Oefening heropenen';

  @override
  String get actionResetExercise => 'Resetten';

  @override
  String get resetExerciseTitle => 'Deze oefening resetten?';

  @override
  String get resetExerciseBody =>
      'De gelogde sets in deze training worden verwijderd.';

  @override
  String get actionRemoveFromWorkout => 'Uit training verwijderen';

  @override
  String removeExerciseTitle(String name) {
    return '$name verwijderen?';
  }

  @override
  String removeExerciseBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count gelogde sets worden weggegooid.',
      one: '1 gelogde set wordt weggegooid.',
    );
    return '$_temp0 Het programma houdt de oefening.';
  }

  @override
  String get sectionWarmup => 'Warming-up';

  @override
  String get sectionWorking => 'Werksets';

  @override
  String get addSet => 'Set toevoegen';

  @override
  String get removeSet => 'Set verwijderen';

  @override
  String get removeSetSwipe => 'Verwijderen';

  @override
  String get duplicateSetSwipe => 'Dupliceren';

  @override
  String get setRemoved => 'Set verwijderd';

  @override
  String get nextExercise => 'Volgende oefening';

  @override
  String startRest(String time) {
    return 'Rust $time';
  }

  @override
  String restTaken(String time) {
    return '$time gerust';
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
    return '$hours u $minutes min';
  }

  @override
  String weightChangeHint(String change) {
    return '$change gewicht';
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
  String get effortLight => 'licht';

  @override
  String get effortModerate => 'matig';

  @override
  String get effortHeavy => 'zwaar';

  @override
  String get romPartialStretched => 'partials op rek';

  @override
  String get romPartialShortened => 'partials in de samentrekking';

  @override
  String get romFull => 'volledig bereik';

  @override
  String get positionStretched => 'op rek';

  @override
  String get positionContracted => 'samengetrokken';

  @override
  String get notesPill => 'Notities';

  @override
  String notesCount(int count) {
    return 'Notities · $count';
  }

  @override
  String get notesTitle => 'Notities';

  @override
  String get notesEmpty => 'Nog geen notities bij deze oefening.';

  @override
  String notePosition(int cycle, int week) {
    return 'cyclus $cycle, week $week';
  }

  @override
  String get noteEdited => 'bewerkt';

  @override
  String get editNote => 'Notitie bewerken';

  @override
  String get deleteNote => 'Notitie verwijderen';

  @override
  String get deleteNoteTitle => 'Deze notitie verwijderen?';

  @override
  String get deleteNoteBody => 'Je kunt hem niet terughalen.';

  @override
  String get noteHint =>
      'Hoe het ging, een machine-instelling om te onthouden…';

  @override
  String get alternativesPill => 'Alternatieven';

  @override
  String get alternativesTitle => 'Oefening wisselen';

  @override
  String alternativesFor(String name) {
    return 'In plaats van $name';
  }

  @override
  String get alternativeCurrent => 'Nu';

  @override
  String get alternativeOriginal => 'Programma';

  @override
  String get alternativesEmpty =>
      'Het plan heeft geen alternatieven voor deze oefening.';

  @override
  String get swapThisWorkout => 'Deze training';

  @override
  String get swapFromNowOn => 'Vanaf nu';

  @override
  String get customExercise => 'Eigen oefening';

  @override
  String get inputWeight => 'Gewicht';

  @override
  String get restKindSet => 'Rust';

  @override
  String get restKindWarmup => 'Rust na warming-up';

  @override
  String get restAlertsTitle => 'Meldingen van rusttimer';

  @override
  String get restAlertsBody =>
      'Krijg een melding als je rust voorbij is, ook met de app op de achtergrond.';

  @override
  String get restAlertsLater => 'Niet nu';

  @override
  String get restAlertsAllow => 'Aanzetten';

  @override
  String get restKindSuperset => 'Supersetrust';

  @override
  String get restShorter => '−15 s';

  @override
  String get restLonger => '+15 s';

  @override
  String get restSkip => 'Overslaan';

  @override
  String get restMinimise => 'Timer verkleinen';

  @override
  String get restExpand => 'Timer tonen';

  @override
  String get restOverTitle => 'Rust is voorbij';

  @override
  String get restRunningTitle => 'Rust';

  @override
  String get restRunningBody => 'De timer piept als de rust voorbij is.';

  @override
  String get restOverBody => 'Tijd voor de volgende set.';

  @override
  String restOverBodyFor(String name) {
    return 'Volgende set: $name';
  }

  @override
  String get finishWorkout => 'Training afronden';

  @override
  String get workoutFinished => 'Training afgerond';

  @override
  String get reopenWorkout => 'Heropenen';

  @override
  String get workoutEdit => 'Bewerken';

  @override
  String get workoutEditing => 'Bewerken';

  @override
  String get workoutEditDone => 'Klaar';

  @override
  String get workoutTimesAction => 'Datum en tijd';

  @override
  String get workoutTimesTitle => 'Datum en duur';

  @override
  String get workoutTimesHint =>
      'De sets verhuizen mee met de training. Geschiedenis, records en tips tellen hem op de nieuwe datum.';

  @override
  String get workoutTimesDay => 'Dag';

  @override
  String get workoutTimesStart => 'Start';

  @override
  String get workoutTimesDuration => 'Duur';

  @override
  String get workoutTimesShorter => '5 minuten korter';

  @override
  String get workoutTimesLonger => '5 minuten langer';

  @override
  String workoutTimesMinutes(int minutes) {
    return '$minutes min';
  }

  @override
  String get freeWorkout => 'Training';

  @override
  String get columnSet => 'Set';

  @override
  String get columnTarget => 'Doel';

  @override
  String get columnLastTime => 'Vorige keer';

  @override
  String get columnPlan => 'Doel · vorige';

  @override
  String get columnWeight => 'kg';

  @override
  String get columnWeightText => 'Gewicht';

  @override
  String columnAddedWeight(String unit) {
    return '+$unit';
  }

  @override
  String get bodyweightLoad => 'EG';

  @override
  String bodyweightPlus(String load) {
    return 'EG +$load';
  }

  @override
  String get columnReps => 'Herh.';

  @override
  String get columnSeconds => 'Sec';

  @override
  String get columnRir => 'RIR';

  @override
  String lastTime(String date) {
    return 'Vorige keer · $date';
  }

  @override
  String lastTimeAt(String date, int week) {
    return 'Vorige keer · $date · week $week';
  }

  @override
  String get firstTime => 'Eerste keer met deze oefening';

  @override
  String previousSet(String value) {
    return 'vorige $value';
  }

  @override
  String restLabel(String rest) {
    return 'Rust $rest';
  }

  @override
  String yourNote(String date) {
    return 'Jouw notitie · $date';
  }

  @override
  String get outsidePlan => 'Buiten het plan';

  @override
  String get logSet => 'Set loggen';

  @override
  String get unlogSet => 'Set terughalen';

  @override
  String holdSeconds(int seconds) {
    return '$seconds s hold';
  }

  @override
  String get unknownExercise => 'Onbekende oefening';

  @override
  String get extRowTitle => 'Importeren uit een andere app';

  @override
  String get extRowHint =>
      'Hevy, Strong, FitNotes, Fitbod, een CSV uit Sore Today of de oude SoreToday-app';

  @override
  String extPreviewTitle(String app) {
    return 'Importeren uit $app';
  }

  @override
  String extPreviewIntro(String app) {
    return 'Er is nog niets opgeslagen. Controleer wat er binnenkomt en importeer dan. De trainingen komen binnen buiten elk programma, onder hun namen uit $app.';
  }

  @override
  String get extGroupContents => 'Wat er binnenkomt';

  @override
  String get extWorkouts => 'Trainingen';

  @override
  String get extSets => 'Sets';

  @override
  String get extDates => 'Datums';

  @override
  String extDateRange(String from, String to) {
    return '$from – $to';
  }

  @override
  String get extMatched => 'Gevonden oefeningen';

  @override
  String get extCreated => 'Nieuwe eigen oefeningen';

  @override
  String get extWalksGroup => 'Wandelingen';

  @override
  String get extWalks => 'Wandelingen meenemen';

  @override
  String extWalksHint(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count trainingen in het bestand zijn alleen een wandeling.',
      one: '1 training in het bestand is alleen een wandeling.',
    );
    return '$_temp0';
  }

  @override
  String get extUnitGroup => 'Gewichtseenheid';

  @override
  String get extUnitHint =>
      'Het bestand zegt niet in welke eenheid de gewichten staan. Kies die waarin ze zijn gelogd.';

  @override
  String get extUnitKg => 'kg';

  @override
  String get extUnitLb => 'lb';

  @override
  String extDistanceNote(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count sets verliezen hun afstand',
      one: '1 set verliest zijn afstand',
    );
    return 'Deze app bewaart nog geen afstanden: $_temp0. Gewicht, herhalingen en tijd komen wel mee.';
  }

  @override
  String extSkippedNote(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count rijen hebben',
      one: '1 rij heeft',
    );
    return '$_temp0 geen datum, geen oefening of niets gemeten en blijft buiten de import.';
  }

  @override
  String extUnmatchedGroup(int count) {
    return 'Niet gevonden in de bibliotheek ($count)';
  }

  @override
  String get extUnmatchedBody =>
      'Elk wordt een eigen oefening. Weet je welke oefening het is, kies die dan.';

  @override
  String get extBecomesOwn => 'nieuwe eigen oefening';

  @override
  String extPickedAs(String name) {
    return 'als $name';
  }

  @override
  String get extPick => 'Kiezen';

  @override
  String get extUnpick => 'Als eigen oefening houden';

  @override
  String extImportButton(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count trainingen importeren',
      one: '1 training importeren',
    );
    return '$_temp0';
  }

  @override
  String extDoneBody(String app) {
    return 'Je geschiedenis uit $app staat in je log.';
  }

  @override
  String get extAdded => 'Nieuwe trainingen';

  @override
  String get extUpdated => 'Al hier, bijgewerkt';

  @override
  String get extNewExercises => 'Nieuwe oefeningen';

  @override
  String get extErrorTitle => 'Dit bestand kan niet worden geïmporteerd';

  @override
  String extErrorMissingColumn(String app, String column) {
    return 'Dit is geen export uit $app: de kolom “$column” ontbreekt.';
  }

  @override
  String extErrorLooksLike(String other) {
    return 'Het lijkt op een export uit $other. Kies in plaats daarvan $other.';
  }

  @override
  String extErrorEmpty(String app) {
    return 'Het bestand is leeg. Exporteer je geschiedenis opnieuw uit $app.';
  }

  @override
  String extErrorNoSets(String app) {
    return 'Geen enkele rij van deze export uit $app is een set met een datum, een oefening en een meting.';
  }

  @override
  String extErrorUnreadable(String app) {
    return 'Het bestand kon niet worden gelezen. Kies het CSV-bestand dat uit $app is geëxporteerd.';
  }

  @override
  String get extErrorAgain => 'Ander bestand kiezen';

  @override
  String get extErrorClose => 'Sluiten';

  @override
  String get extSaveFailed =>
      'De trainingen konden niet worden geïmporteerd. Er is niets gewijzigd.';

  @override
  String get shareMenu => 'Meer';

  @override
  String get shareAction => 'Delen';

  @override
  String get shareRoutines => 'Routines delen…';

  @override
  String get shareProgram => 'Programma delen';

  @override
  String get shareImport => 'Planbestand importeren';

  @override
  String get shareChooseRoutines => 'Welke routines?';

  @override
  String shareChooseButton(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count routines delen',
      one: '1 routine delen',
      zero: 'Kies routines',
    );
    return '$_temp0';
  }

  @override
  String get shareFailed => 'Het planbestand kon niet worden gedeeld';

  @override
  String shareImportTitle(String name) {
    return '“$name” importeren';
  }

  @override
  String get shareImportTitlePlain => 'Dit plan importeren';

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
      other: '$count programma’s',
      one: '1 programma',
    );
    return '$_temp0';
  }

  @override
  String get shareImportBody =>
      'Een routine of programma dat je al uit dit bestand hebt, wordt bijgewerkt; de rest wordt toegevoegd. Verder verandert er niets, en er komen geen trainingen mee.';

  @override
  String get shareImportButton => 'Importeren';

  @override
  String shareImported(int added, int updated) {
    return 'Plan geïmporteerd: $added toegevoegd, $updated bijgewerkt';
  }

  @override
  String get shareNotAPlan => 'Dit is geen planbestand van Sore Today';

  @override
  String get shareIsBackup =>
      'Dit is een volledige back-up. Zet hem terug in Instellingen → Gegevens.';

  @override
  String get shareNewer =>
      'Dit plan komt uit een nieuwere versie van de app. Werk eerst de app bij.';

  @override
  String get shareDamaged =>
      'Het planbestand is beschadigd en kan niet worden gelezen';

  @override
  String get shareReadFailed => 'Het bestand kon niet worden gelezen';

  @override
  String get shareCardTitle => 'Training delen';

  @override
  String get shareCardSquare => 'Vierkant';

  @override
  String get shareCardStory => 'Story';

  @override
  String get shareCardLight => 'Licht';

  @override
  String get shareCardDark => 'Donker';

  @override
  String get shareCardHideWeights => 'Gewichten verbergen';

  @override
  String get shareCardHideBodyWeight => 'Lichaamsgewicht verbergen';

  @override
  String get shareCardFailed => 'De afbeelding kon niet worden gedeeld';

  @override
  String shareCardBodyWeight(String weight) {
    return 'Lichaamsgewicht $weight';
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
      other: '+$count oefeningen meer',
      one: '+1 oefening meer',
    );
    return '$_temp0';
  }

  @override
  String get shareCardImageLabel => 'Trainingsafbeelding';

  @override
  String get gymSettingsGroup => 'Gym';

  @override
  String get gymSettingsTitle => 'Gyms en materiaal';

  @override
  String get gymSettingsNone =>
      'Geen gym ingesteld: elke oefening wordt aangeboden';

  @override
  String gymEquipmentCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count stuks materiaal',
      one: '1 stuk materiaal',
      zero: 'Alleen eigen gewicht',
    );
    return '$_temp0';
  }

  @override
  String get gymListTitle => 'Gyms';

  @override
  String get gymListIntro =>
      'Vink aan wat je gym heeft. Oefeningen waarvoor het materiaal ontbreekt, zitten je dan niet in de weg.';

  @override
  String get gymListEmptyTitle => 'Nog geen gym';

  @override
  String get gymListEmptyBody =>
      'Voeg de plek toe waar je traint en vink het materiaal aan.';

  @override
  String get gymAdd => 'Gym toevoegen';

  @override
  String get gymActive => 'Hier train je';

  @override
  String gymSetActive(String name) {
    return 'Trainen bij $name';
  }

  @override
  String get gymNone => 'Geen gym';

  @override
  String get gymNoneHint => 'Elke oefening wordt aangeboden';

  @override
  String get gymNew => 'Nieuwe gym';

  @override
  String get gymEdit => 'Gym bewerken';

  @override
  String get gymName => 'Naam';

  @override
  String get gymNameHint => 'Thuis, Fitnesscentrum…';

  @override
  String get gymDefaultName => 'Mijn gym';

  @override
  String get gymPresets => 'Beginnen met';

  @override
  String get gymPresetCommercial => 'Grote gym';

  @override
  String get gymPresetCommercialHint => 'Alles';

  @override
  String get gymPresetHome => 'Thuisgym';

  @override
  String get gymPresetHomeHint => 'Dumbbells en een bank';

  @override
  String get gymPresetBodyweight => 'Eigen gewicht';

  @override
  String get gymPresetBodyweightHint => 'Geen materiaal';

  @override
  String get gymEquipment => 'Materiaal';

  @override
  String gymSelectedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count gekozen',
      one: '$count gekozen',
      zero: 'Niets gekozen',
    );
    return '$_temp0';
  }

  @override
  String get gymSummaryEmpty =>
      'Nog niets gekozen, dus alleen oefeningen met eigen gewicht passen. Vink hieronder aan wat deze gym heeft.';

  @override
  String gymSummaryShowAll(int count) {
    return 'Alle $count tonen';
  }

  @override
  String get gymSummaryShowLess => 'Minder tonen';

  @override
  String gymSummaryMore(int count) {
    return '+$count meer';
  }

  @override
  String get gymGroupFreeWeights => 'Losse gewichten';

  @override
  String get gymGroupMachines => 'Machines en kabels';

  @override
  String get gymGroupBodyweight => 'Eigen gewicht';

  @override
  String get gymGroupAccessories => 'Accessoires';

  @override
  String gymGroupCount(int selected, int total) {
    return '$selected van $total';
  }

  @override
  String get gymSelectAll => 'Alles selecteren';

  @override
  String get gymSelectNone => 'Wissen';

  @override
  String get gymCategoryFreeWeights => 'Losse gewichten';

  @override
  String get gymCategoryBenchesRacks => 'Banken en rekken';

  @override
  String get gymCategoryCable => 'Kabels';

  @override
  String get gymCategoryMachines => 'Machines';

  @override
  String get gymCategoryBandsSuspension => 'Banden en suspension';

  @override
  String get gymCategoryCardio => 'Cardio';

  @override
  String get gymCategoryAccessories => 'Accessoires';

  @override
  String get gymPresetHotel => 'Hotel';

  @override
  String get gymPresetHotelHint => 'Lichte dumbbells en cardio';

  @override
  String get gymPresetOutdoors => 'Buiten';

  @override
  String get gymPresetOutdoorsHint => 'Stangen in een park';

  @override
  String get gymSearchHint => 'Materiaal zoeken';

  @override
  String gymSearchNone(String query) {
    return 'Geen materiaal gevonden voor “$query”.';
  }

  @override
  String get gymWeights => 'Gewichten';

  @override
  String get gymWeightsHint =>
      'Welke gewichten deze gym heeft, zodat suggesties daarop afronden.';

  @override
  String get gymWeightDumbbells => 'Dumbbells';

  @override
  String get gymWeightKettlebells => 'Kettlebells';

  @override
  String get gymWeightPlates => 'Stang en schijven';

  @override
  String get gymWeightStack => 'Gewichtstapels van machines';

  @override
  String get gymWeightsUsual => 'Gebruikelijke set';

  @override
  String gymWeightsSummary(int count, String from, String to) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count gewichten',
      one: '1 gewicht',
    );
    return '$_temp0 · $from–$to';
  }

  @override
  String get gymWeightsPick => 'Tik op de gewichten die deze gym heeft.';

  @override
  String get gymWeightsUseUsual => 'Gebruikelijke set gebruiken';

  @override
  String get gymWeightsDone => 'Klaar';

  @override
  String get gymPlatesFromSettings => 'Zoals in Instellingen';

  @override
  String get gymPlatesOwn => 'Deze gym heeft een eigen stang en schijven';

  @override
  String get gymPlatesOwnHint =>
      'Anders gelden de stangen en schijven uit Instellingen.';

  @override
  String get gymPlatesBar => 'Stang';

  @override
  String get gymPlatesSizes => 'Schijven';

  @override
  String get gymStackFrom => 'Lichtste';

  @override
  String get gymStackTo => 'Zwaarste';

  @override
  String get gymStackStep => 'Stap';

  @override
  String gymStackSummary(String from, String to, String step) {
    return '$from–$to, stappen van $step';
  }

  @override
  String get gymChipNone => 'Geen gym';

  @override
  String gymChipLabel(String name) {
    return 'Je traint bij $name. Gym wijzigen';
  }

  @override
  String get gymSwitchTitle => 'Waar train je?';

  @override
  String get gymManage => 'Gyms beheren';

  @override
  String get gymNote => 'Notitie';

  @override
  String get gymNoteHint => 'Openingstijden, wat er ontbreekt…';

  @override
  String get gymMore => 'Meer';

  @override
  String get gymDuplicate => 'Dupliceren';

  @override
  String gymCopyName(String name) {
    return '$name (kopie)';
  }

  @override
  String get gymDelete => 'Gym verwijderen';

  @override
  String gymDeleteTitle(String name) {
    return '$name verwijderen?';
  }

  @override
  String get gymDeleteBody =>
      'Je trainingen blijven. Alleen de gym en zijn materiaallijst verdwijnen.';

  @override
  String gymFilterOn(String name) {
    return 'Alleen wat bij $name kan';
  }

  @override
  String gymFilterHidden(int count, String name) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Nog $count buiten $name',
      one: 'Nog 1 buiten $name',
    );
    return '$_temp0';
  }

  @override
  String get gymFilterShowAll => 'Alle oefeningen tonen';

  @override
  String gymMissing(String name, String equipment) {
    return '$name heeft geen $equipment.';
  }

  @override
  String gymSuggested(String name) {
    return 'Mogelijk bij $name';
  }

  @override
  String get gymSuggestedAny => 'Zelfde spier';

  @override
  String get gymSuggestedNone => 'Voor deze spier kan hier niets.';

  @override
  String get gymChooseFromLibrary => 'Kies uit bibliotheek';

  @override
  String get gymTrainedBefore => 'Getraind';

  @override
  String get recTitle => 'Herstel';

  @override
  String get recAllFresh => 'Alles is uitgerust';

  @override
  String get recAllFreshBody =>
      'Train en de kaart laat zien wat rust nodig heeft.';

  @override
  String get recFront => 'Voorkant';

  @override
  String get recBack => 'Achterkant';

  @override
  String get recLegendTired => 'Moe';

  @override
  String get recLegendFresh => 'Uitgerust';

  @override
  String get recFresh => 'Uitgerust';

  @override
  String recReadyIn(String time) {
    return 'uitgerust over $time';
  }

  @override
  String recDaysHours(int days, int hours) {
    return '$days d $hours u';
  }

  @override
  String recDays(int days) {
    return '$days d';
  }

  @override
  String recHours(int hours) {
    return '$hours u';
  }

  @override
  String get recUnderHour => 'minder dan 1 u';

  @override
  String recPercent(int percent) {
    return '$percent%';
  }

  @override
  String get recReady => 'Klaar om te trainen';

  @override
  String get recResting => 'Heeft rust nodig';

  @override
  String recCardFresh(String muscles) {
    return 'Uitgerust: $muscles';
  }

  @override
  String recCardTired(String muscles) {
    return 'Herstelt: $muscles';
  }

  @override
  String get recOpenMap => 'Herstelkaart';

  @override
  String get recGenerate => 'Training genereren';

  @override
  String get recGenerateHint => 'Uit wat uitgerust is en wat je gym heeft';

  @override
  String get recHowTitle => 'Hoe dit wordt geschat';

  @override
  String get recHowBody =>
      'Zware sets vermoeien de doelspier van een oefening volledig en de hulpspieren deels. Kleine spieren herstellen in ongeveer twee dagen, grote in hooguit vier.';

  @override
  String get genGym => 'Gym';

  @override
  String get genGymNone => 'Geen gym: alle oefeningen';

  @override
  String get genManageGyms => 'Gyms beheren';

  @override
  String get genMinutes => 'Tijd';

  @override
  String get genFocusAuto => 'Auto';

  @override
  String get genFocusFullBody => 'Hele lichaam';

  @override
  String get genFocusUpper => 'Boven';

  @override
  String get genFocusLower => 'Onder';

  @override
  String get genFocusPush => 'Push';

  @override
  String get genFocusPull => 'Pull';

  @override
  String get genFocusLegs => 'Benen';

  @override
  String get genRirHint =>
      'Werksets zeggen hoeveel herhalingen je in reserve houdt';

  @override
  String genAutoPicked(String focus) {
    return 'Auto koos $focus: vandaag het best uitgerust';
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
    return 'ongeveer $minutes min';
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
      other: '$count warming-ups',
      one: '1 warming-up',
    );
    return '$_temp0';
  }

  @override
  String get genReplace => 'Vervangen';

  @override
  String get genRemove => 'Verwijderen';

  @override
  String genReplaceTitle(String name) {
    return '$name vervangen';
  }

  @override
  String get genShuffle => 'Husselen';

  @override
  String get genStart => 'Training starten';

  @override
  String get genStartFailed => 'De training kon niet worden gestart';

  @override
  String get genEmptyTitle => 'Niets om uit te kiezen';

  @override
  String get genEmptyBody =>
      'Deze gym heeft geen materiaal voor deze focus. Probeer een andere gym of focus.';

  @override
  String genWorkoutName(String focus) {
    return '$focus · gegenereerd';
  }

  @override
  String get settingsGroupAppearance => 'Weergave';

  @override
  String get settingsGroupUnits => 'Eenheden';

  @override
  String get settingsGroupTimer => 'Rusttimer';

  @override
  String get settingsGroupWorkout => 'Training';

  @override
  String get settingsGroupPlates => 'Schijvencalculator';

  @override
  String get settingsGroupProgram => 'Programma';

  @override
  String get settingsGroupData => 'Gegevens';

  @override
  String get settingsGroupAccount => 'Account';

  @override
  String get settingsGroupAbout => 'Over';

  @override
  String get settingsTheme => 'Thema';

  @override
  String get settingsThemeSystem => 'Systeem';

  @override
  String get settingsThemeLight => 'Licht';

  @override
  String get settingsThemeDark => 'Donker';

  @override
  String get settingsWeightUnit => 'Gewichtseenheid';

  @override
  String get settingsUnitKg => 'Kilogram';

  @override
  String get settingsUnitLb => 'Pond';

  @override
  String get settingsUnitHint =>
      'Gewichten worden altijd in kilogram bewaard en voor weergave omgerekend, dus wisselen verandert je log nooit.';

  @override
  String get settingsTimerEnabled => 'Rusttimer';

  @override
  String get settingsTimerEnabledOn => 'Start vanzelf als je een set logt.';

  @override
  String get settingsTimerEnabledOff => 'Uit. Start nooit vanzelf.';

  @override
  String get settingsTimerStyle => 'Uiterlijk';

  @override
  String get settingsTimerStyleNormal => 'Kaart';

  @override
  String get settingsTimerStyleMini => 'Mini';

  @override
  String get settingsTimerStyleAutomatic => 'Auto';

  @override
  String get settingsTimerStyleNormalHint =>
      'Een volledige kaart onder in het scherm.';

  @override
  String get settingsTimerStyleMiniHint => 'Een kleine cirkel in de hoek.';

  @override
  String get settingsTimerStyleAutomaticHint =>
      'Een kaart die na 15 seconden krimpt tot een cirkel.';

  @override
  String get settingsTimerBeep => 'Geluid';

  @override
  String get settingsTimerBeepOff => 'Uit';

  @override
  String get settingsTimerBeepEnd => 'Einde';

  @override
  String get settingsTimerBeepLast5 => '5 s';

  @override
  String get settingsTimerBeepLast10 => '10 s';

  @override
  String get settingsTimerBeepOffHint => 'Geen geluid.';

  @override
  String get settingsTimerBeepEndHint => 'Eén piep als de rust voorbij is.';

  @override
  String get settingsTimerBeepLast5Hint =>
      'Piept de laatste 5 seconden en aan het einde. Met vergrendelde telefoon klinkt alleen de eindpiep.';

  @override
  String get settingsTimerBeepLast10Hint =>
      'Piept de laatste 10 seconden en aan het einde. Met vergrendelde telefoon klinkt alleen de eindpiep.';

  @override
  String get settingsTimerLockedSilent => 'Meldingen toestaan';

  @override
  String get settingsTimerLockedSilentHint =>
      'Meldingen staan uit, dus een rust die eindigt met vergrendelde telefoon of met de app op de achtergrond maakt geen geluid.';

  @override
  String get settingsTimerLowersAudio => 'Ander geluid zachter';

  @override
  String get settingsTimerLowersAudioHint =>
      'Zet muziek of podcasts zachter terwijl de timer piept.';

  @override
  String get settingsTimerVibration => 'Trillen';

  @override
  String get settingsTimerVibrationHint => 'Trilt als de rust voorbij is.';

  @override
  String get settingsExtraSets => 'Extra sets';

  @override
  String get settingsExtraSetsHint =>
      'Voeg werksets toe of haal ze weg tijdens een training.';

  @override
  String get settingsProgressTips => 'Voortgangstips';

  @override
  String get settingsProgressTipsHint =>
      'Suggesties voor gewicht en herhalingen bij warming-up- en werksets.';

  @override
  String get settingsPlatesCalculator => 'Schijvencalculator';

  @override
  String get settingsPlatesCalculatorHint =>
      'Toont welke schijven je aan elke kant laadt.';

  @override
  String get settingsPlatesConfig => 'Stangen en schijven';

  @override
  String settingsPlatesSummary(String bar, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count schijven',
      one: '1 schijf',
    );
    return '$bar stang · $_temp0';
  }

  @override
  String settingsPlatesUnitHint(String unit) {
    return 'Alles hier is in $unit. De eenheid wijzig je in Instellingen.';
  }

  @override
  String get settingsPlatesGroupBars => 'Stangen';

  @override
  String get settingsPlatesBarbell => 'Rechte stang';

  @override
  String get settingsPlatesDumbbell => 'Dumbbellstang';

  @override
  String get settingsPlatesDumbbellHint =>
      'De lege stang van één laadbare dumbbell.';

  @override
  String get settingsPlatesOtherBar => 'Andere stang';

  @override
  String get settingsPlatesOtherBarHint => 'Een EZ-stang of een korte stang.';

  @override
  String get settingsPlatesGroupPlates => 'Schijven';

  @override
  String get settingsPlatesListHint =>
      'Elke schijfmaat die je kunt laden. Tik erop om hem te verwijderen.';

  @override
  String get settingsPlatesAdd => 'Toevoegen';

  @override
  String get settingsPlatesAddHint => 'Nieuwe schijf';

  @override
  String get settingsPlatesInvalid => 'Voer een gewicht boven nul in.';

  @override
  String get settingsPlatesDuplicate => 'Deze schijf staat al in de lijst.';

  @override
  String settingsPlatesRemove(String plate) {
    return '$plate verwijderen';
  }

  @override
  String get settingsPlatesRestore => 'Standaard herstellen';

  @override
  String get settingsShowSchedule => 'Weekschema';

  @override
  String get settingsShowScheduleHint =>
      'Toont de kalender van trainings- en rustdagen met de dagen van een week.';

  @override
  String get settingsDataExport => 'Back-up exporteren';

  @override
  String get settingsDataExportHint =>
      'Programma’s, oefeningen, trainingen, notities, instellingen en gezondheidsgegevens in één bestand.';

  @override
  String get settingsAutoBackup => 'Automatische back-up';

  @override
  String settingsAutoBackupOffHint(String store) {
    return 'Uit. Werk na elke oefening en elke training die je afrondt één back-upbestand bij in een map die je kiest. Gezondheidsgegevens, hartslag en trainingen uit $store zitten er niet in; Back-up exporteren heeft ze wel.';
  }

  @override
  String settingsAutoBackupOnHint(String folder, String store) {
    return 'Aan. Na elke oefening en elke training die je afrondt, wordt het back-upbestand in $folder bijgewerkt. Gezondheidsgegevens, hartslag en trainingen uit $store zitten er niet in.';
  }

  @override
  String settingsAutoBackupLastSaved(String folder, String store, String when) {
    return 'Aan. Na elke oefening en elke training die je afrondt, wordt het back-upbestand in $folder bijgewerkt. Gezondheidsgegevens, hartslag en trainingen uit $store zitten er niet in. Laatst om $when.';
  }

  @override
  String settingsAutoBackupFolderLost(String folder) {
    return '$folder is niet meer bereikbaar. Tik om de map opnieuw te kiezen.';
  }

  @override
  String settingsAutoBackupFailed(String folder) {
    return 'De laatste back-up naar $folder is niet opgeslagen. Tik om het opnieuw te proberen.';
  }

  @override
  String get settingsAutoBackupSomeFolder => 'je map';

  @override
  String get settingsAutoBackupNow => 'Nu back-up maken';

  @override
  String get settingsAutoBackupChangeFolder => 'Andere map kiezen';

  @override
  String get settingsAutoBackupTurnOff => 'Uitzetten';

  @override
  String settingsAutoBackupTurnedOn(String folder) {
    return 'Back-ups worden opgeslagen in $folder';
  }

  @override
  String settingsAutoBackupSaved(String folder) {
    return 'Back-up opgeslagen in $folder';
  }

  @override
  String settingsAutoBackupNotSaved(String folder) {
    return 'De back-up kon niet worden opgeslagen in $folder';
  }

  @override
  String get settingsAutoBackupNoFolder => 'Die map kon niet worden geopend';

  @override
  String get settingsAutoBackupTurnedOff => 'Automatische back-up uitgezet';

  @override
  String get settingsDataExportCsv => 'CSV exporteren';

  @override
  String get settingsDataExportCsvHint =>
      'Trainingen, lichaamsgewicht, metingen en wellnessdagen als spreadsheetbestanden.';

  @override
  String get settingsDataExportCsvEmpty => 'Nog niets om te exporteren';

  @override
  String get settingsDataImport => 'Importeren uit een bestand';

  @override
  String get settingsDataImportHint =>
      'Een back-up van Sore Today of een export uit de oude SoreToday-app.';

  @override
  String get settingsDataDeleteHistory => 'Trainingsgeschiedenis verwijderen';

  @override
  String get settingsDataDeleteHistoryHint =>
      'Verwijdert elke training en gelogde set.';

  @override
  String get settingsDataDeleteEverything => 'Alles verwijderen';

  @override
  String get settingsDataDeleteEverythingHint =>
      'Verwijdert je plannen, trainingen, lichaamsgewicht, metingen en Wellnessgegevens. Instellingen blijven.';

  @override
  String get settingsDataExportFailed =>
      'Je gegevens konden niet worden geëxporteerd';

  @override
  String get settingsDataImportNotRecognised =>
      'Dit bestand is geen back-up van Sore Today en geen export uit SoreToday';

  @override
  String get settingsDataImportNewer =>
      'Deze back-up komt uit een nieuwere versie van de app. Werk de app bij en probeer het opnieuw.';

  @override
  String get settingsDataImportDamaged =>
      'Deze back-up is beschadigd en kan niet worden gelezen. Er is niets gewijzigd.';

  @override
  String get settingsDataImportFailed =>
      'Het bestand kon niet worden geïmporteerd. Er is niets gewijzigd.';

  @override
  String get settingsDataImportDoneTitle => 'Import klaar';

  @override
  String get settingsDataImportBackupBody =>
      'De back-up is toegevoegd aan wat hier al stond; wat in beide zat, komt nu overeen met de back-up.';

  @override
  String settingsDataImportLegacyBody(String program) {
    return '$program is nu het programma dat je volgt.';
  }

  @override
  String get settingsDataResultPrograms => 'Programma’s';

  @override
  String get settingsDataResultExercises => 'Oefeningen';

  @override
  String get settingsDataResultWorkouts => 'Trainingen';

  @override
  String get settingsDataResultSets => 'Sets';

  @override
  String get settingsDataResultNotes => 'Notities';

  @override
  String get settingsDataResultSettings => 'Overgenomen instellingen';

  @override
  String settingsDataWarnings(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count punten om te controleren',
      one: '1 punt om te controleren',
    );
    return '$_temp0';
  }

  @override
  String get settingsDataDone => 'Klaar';

  @override
  String get settingsDataHistoryDeleted => 'Trainingsgeschiedenis verwijderd';

  @override
  String get settingsDataEverythingDeleted => 'Alle gegevens verwijderd';

  @override
  String get settingsDataDeleteFailed =>
      'Verwijderen is niet gelukt. Er is niets gewijzigd.';

  @override
  String get settingsDataDeleteHistoryTitle =>
      'Trainingsgeschiedenis verwijderen?';

  @override
  String get settingsDataDeleteHistoryBody =>
      'Elke training en gelogde set is dan voorgoed weg. Je programma’s, oefeningen, notities en instellingen blijven.';

  @override
  String get settingsDataDeleteEverythingTitle => 'Alles verwijderen?';

  @override
  String get settingsDataDeleteEverythingBody =>
      'Programma’s, routines, oefeningen, trainingen, notities, gyms, lichaamsgewicht, metingen, voortgangsfoto’s en Wellnessgegevens zijn dan voorgoed weg. Alleen je instellingen blijven. Exporteer eerst een back-up als je ze misschien terug wilt; foto’s zitten daar niet in.';

  @override
  String get settingsDataConfirmWord => 'WISSEN';

  @override
  String settingsDataConfirmPrompt(String word) {
    return 'Typ $word om te bevestigen';
  }

  @override
  String get settingsDataConfirmCancel => 'Annuleren';

  @override
  String get settingsDataConfirmDelete => 'Voorgoed verwijderen';

  @override
  String get settingsAccountTitle => 'Inloggen en synchroniseren';

  @override
  String get settingsAccountBody =>
      'Log in om je training veilig en op elk apparaat gelijk te houden. Zonder account blijft alles op deze telefoon.';

  @override
  String get settingsAccountApple => 'Inloggen met Apple';

  @override
  String get settingsAccountGoogle => 'Inloggen met Google';

  @override
  String get settingsAccountEmail => 'Inloggen met e-mail';

  @override
  String get accountTermsNote =>
      'Door in te loggen ga je akkoord met de Gebruiksvoorwaarden. In het Privacybeleid staat wat we bewaren en hoe je het verwijdert.';

  @override
  String accountTermsNoteOther(String name) {
    return 'Door in te loggen ga je akkoord met de Gebruiksvoorwaarden. $name wordt door iemand anders beheerd, dus vraag hun hoe ze met je gegevens omgaan.';
  }

  @override
  String get accountSignedIn => 'Ingelogd';

  @override
  String get accountSyncNow => 'Nu synchroniseren';

  @override
  String get accountSyncing => 'Synchroniseren…';

  @override
  String accountLastSynced(String time) {
    return 'Laatst gesynchroniseerd $time';
  }

  @override
  String get accountNeverSynced => 'Nog niet gesynchroniseerd';

  @override
  String get accountSyncOffline =>
      'Geen verbinding. Wijzigingen wachten op deze telefoon en gaan later omhoog.';

  @override
  String get accountSyncSignedOut =>
      'De sessie is verlopen. Log opnieuw in om te blijven synchroniseren.';

  @override
  String get accountSyncServer =>
      'De server nam de wijzigingen niet aan. Ze blijven op deze telefoon; probeer het later opnieuw.';

  @override
  String get accountSignOut => 'Uitloggen';

  @override
  String get accountSignOutTitle => 'Uitloggen?';

  @override
  String get accountSignOutBody =>
      'Je gegevens blijven op deze telefoon. Wat je uitgelogd wijzigt, gaat omhoog als je weer inlogt.';

  @override
  String get accountDelete => 'Account verwijderen';

  @override
  String get accountDeleteTitle => 'Je account verwijderen?';

  @override
  String get accountDeleteBody =>
      'Je account en alles wat ermee is gesynchroniseerd, worden voorgoed van de server verwijderd. Wat op deze telefoon staat, blijft hier.';

  @override
  String get accountDeleteDone => 'Account verwijderd';

  @override
  String get accountSignInStaysTitle =>
      'Je gegevens zijn verwijderd, je login niet';

  @override
  String accountSignInStaysOurs(String email) {
    return 'Alles in je account is weg. De login met je e-mailadres kon niet worden verwijderd. Schrijf naar $email en wij verwijderen hem.';
  }

  @override
  String get accountSignInStaysOther =>
      'Alles in je account is weg. De login met je e-mailadres kon niet worden verwijderd. Vraag de beheerder van deze server om dat te doen.';

  @override
  String get accountDeleteFailed =>
      'Het account kon niet worden verwijderd. Probeer het opnieuw als je online bent.';

  @override
  String get accountEmailHint => 'E-mail';

  @override
  String get accountEmailSend => 'Code sturen';

  @override
  String accountEmailSent(String email) {
    return 'We hebben een code gestuurd naar $email. Voer hem hier in of open de link in de e-mail op deze telefoon.';
  }

  @override
  String get accountCodeHint => 'Code uit de e-mail';

  @override
  String get accountCodeVerify => 'Inloggen';

  @override
  String get accountSignInWrongCode =>
      'Die code werkte niet. Controleer hem of vraag een nieuwe aan.';

  @override
  String get accountSignInOffline =>
      'Geen verbinding. Probeer het opnieuw als je online bent.';

  @override
  String get accountSignInFailed =>
      'Inloggen is niet gelukt. Probeer het opnieuw.';

  @override
  String get accountSwitchTitle =>
      'Op deze telefoon staan gegevens van een ander account';

  @override
  String get accountSwitchBody =>
      'De training op deze telefoon hoort bij het account dat eerder was ingelogd en wordt niet met dit account gemengd. Maak er eerst een back-up van als je hem wilt houden, en vervang hem dan door de gegevens van dit account.';

  @override
  String get accountSwitchBackup => 'Eerst back-up maken';

  @override
  String get accountSwitchReplace => 'Vervangen door dit account';

  @override
  String get accountSwitchCancel => 'Weer uitloggen';

  @override
  String get settingsAboutVersion => 'Versie';

  @override
  String settingsAboutVersionValue(String version, String build) {
    return '$version ($build)';
  }

  @override
  String get settingsAboutPrivacy => 'Privacybeleid';

  @override
  String get settingsAboutTerms => 'Gebruiksvoorwaarden';

  @override
  String get settingsAboutSupport => 'Ondersteuning';

  @override
  String get settingsAboutHealth => 'Geen medisch hulpmiddel';

  @override
  String get settingsAboutHealthHint =>
      'Gereedheid, herstel en biologische leeftijd zijn schattingen. Vraag een arts voordat je begint met trainen, of als iets pijn doet.';

  @override
  String get settingsAboutLicences => 'Licenties';

  @override
  String get settingsAboutLicencesHint => 'Opensourcesoftware in deze app.';

  @override
  String get mediaPlay => 'Animatie afspelen';

  @override
  String get mediaPause => 'Animatie pauzeren';

  @override
  String get mediaShow => 'Beweging tonen';

  @override
  String get mediaWrongPicture => 'Verkeerd plaatje?';

  @override
  String get mediaPictureChoose => 'De juiste oefening kiezen';

  @override
  String get mediaPictureNone => 'Geen plaatje tonen';

  @override
  String get tabToday => 'Vandaag';

  @override
  String get tabWorkouts => 'Trainingen';

  @override
  String get quickEmpty => 'Leeg';

  @override
  String get quickSmart => 'Slim';

  @override
  String get quickCardio => 'Cardio';

  @override
  String get quickEmptyCaption => 'Vul onderweg aan';

  @override
  String quickSmartCaption(String what, int minutes) {
    return '$what · $minutes min';
  }

  @override
  String get wkProgramTitle => 'Programma';

  @override
  String get wkAllPrograms => 'Alle programma’s';

  @override
  String planWeek(String unit, int week) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'Cyclus',
      'other': 'Week',
    });
    return '$_temp0 $week';
  }

  @override
  String wkWeekOf(String unit, int week, int weeks) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'Cyclus',
      'other': 'Week',
    });
    return '$_temp0 $week van $weeks';
  }

  @override
  String wkDaysAWeek(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dagen per week',
      one: '1 dag per week',
    );
    return '$_temp0';
  }

  @override
  String wkCycleDone(String unit) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'Doorloop',
      'other': 'Cyclus',
    });
    return '$_temp0 klaar';
  }

  @override
  String get wkDayToday => 'Vandaag';

  @override
  String get wkDayUpNext => 'Hierna';

  @override
  String get wkOpenProgram => 'Programma openen';

  @override
  String get wkNoProgramTitle => 'Train met een programma';

  @override
  String get wkNoProgramBody =>
      'Een programma plant je weken: welke dagen, welke oefeningen en hoe zwaar. Vandaag laat dan elke dag voor je zien.';

  @override
  String get wkRoutinesTitle => 'Mijn routines';

  @override
  String wkSeeAll(int count) {
    return 'Alle $count bekijken';
  }

  @override
  String wkFolderLine(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Map · $count routines',
      one: 'Map · 1 routine',
    );
    return '$_temp0';
  }

  @override
  String get wkNoRoutinesLine => 'Je eigen trainingen, te starten op elke dag.';

  @override
  String get wkPlansTitle => 'Begin met een plan';

  @override
  String get wkReadyMade => 'Kant-en-klare plannen';

  @override
  String get wkReadyMadeSub =>
      'Programma’s en routines om toe te voegen en eigen te maken';

  @override
  String get wkImport => 'Importeren';

  @override
  String get wkImportSub => 'Een planbestand, een programma of je geschiedenis';

  @override
  String get wkNewProgramSub => 'Je eigen weken en dagen, vanaf nul opgebouwd';

  @override
  String get wkImportPlanFile => 'Een planbestand';

  @override
  String get wkImportPlanFileSub =>
      'Routines of een programma dat iemand deelde';

  @override
  String get wkImportProgram => 'Een programma of export uit SoreToday';

  @override
  String get wkImportProgramSub =>
      'Een programmabestand, of alles uit de oude app';

  @override
  String get wkImportHistory => 'Geschiedenis uit een andere app';

  @override
  String get wkImportHistorySub => 'Hevy, Strong, FitNotes of Fitbod';

  @override
  String get wkSearch => 'Zoeken';

  @override
  String get wkSearchHint => 'Routines en programma’s';

  @override
  String wkSearchNothing(String query) {
    return 'Niets gevonden voor “$query”';
  }

  @override
  String get wkActiveProgram => 'Volg je nu';

  @override
  String get progressEmptyTitle => 'Hier zie je je voortgang';

  @override
  String get progressEmptyBody =>
      'Grafieken, records, spiervolume en herstel vullen zich terwijl je traint. Log je gewicht en metingen hierboven wanneer je wilt.';

  @override
  String get progressEmptyAction => 'Start je eerste training';

  @override
  String gymChipToday(String name) {
    return '$name · vandaag';
  }

  @override
  String get gymTodayTitle => 'Waar train je vandaag?';

  @override
  String get gymTodayYours => 'Je gyms';

  @override
  String get gymTodayTravelling => 'Vandaag op reis';

  @override
  String gymUsualName(String name) {
    return '$name (vast)';
  }

  @override
  String gymMakeUsual(String name) {
    return '$name als vaste gym instellen';
  }

  @override
  String get gymTravelHotel => 'Hotelgym';

  @override
  String get gymTravelOutdoors => 'Park of buiten';

  @override
  String get gymTravelBodyweight => 'Geen materiaal';

  @override
  String smartTodayMinutes(int minutes) {
    return '~$minutes min';
  }

  @override
  String get smartTodaySetProfile => 'Stel je doel in, dan past het beter';

  @override
  String get smartTodayAdjust => 'Aanpassen';

  @override
  String get todayPickDay => 'Andere dag kiezen';

  @override
  String todayPickDayTitle(String unit, int week) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'Cyclus',
      'other': 'Week',
    });
    return '$_temp0 $week: kies een dag';
  }

  @override
  String todayPickDayOption(String day, String status) {
    return '$day · $status';
  }

  @override
  String get todayModeProgram => 'Programma';

  @override
  String get todayModeRoutine => 'Routine';

  @override
  String get todayModeSmart => 'Slim';

  @override
  String get todayNoProgramBody =>
      'Een programma plant je weken voor je: welke dagen, welke oefeningen en hoe zwaar. Kies een kant-en-klaar programma, of train met je routines of een Slimme training.';

  @override
  String get todayEmptyWorkoutHint =>
      'Een lege training begint zonder oefeningen: voeg ze onderweg toe.';

  @override
  String get glanceStrength => 'Kracht';

  @override
  String glanceOf(int done, int total) {
    return '$done van $total';
  }

  @override
  String glanceDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'dagen',
      one: 'dag',
    );
    return '$_temp0';
  }

  @override
  String get glanceMinutes => 'minuten';

  @override
  String get glanceRecovery => 'Herstel';

  @override
  String get glanceFresh => 'Uitgerust';

  @override
  String get glanceAllReady => 'alle spieren klaar';

  @override
  String get glanceResting => 'nog in herstel';

  @override
  String get tabProgress => 'Voortgang';

  @override
  String get tabProfile => 'Profiel';

  @override
  String get workoutsHistory => 'Geschiedenis';

  @override
  String get exLinkLibrary => 'Koppel aan oefening uit bibliotheek';

  @override
  String get exLinkedLibrary => 'Oefening uit bibliotheek';

  @override
  String get exUnlinkLibrary => 'Loskoppelen';

  @override
  String get exLinkPickLibrary => 'Kies een oefening uit de bibliotheek';

  @override
  String get exHistoryAllWorkouts => 'Alle trainingen';

  @override
  String get exHistoryOutsidePrograms => 'Buiten een programma';

  @override
  String get exHistoryAllWeeks => 'Alle weken';

  @override
  String get exHistoryFilterTitle => 'Trainingen tonen';

  @override
  String get exHistoryWeekTitle => 'Week';

  @override
  String exHistoryWeek(int week) {
    return 'Week $week';
  }

  @override
  String get libMuscleNeck => 'Nek';

  @override
  String get libMuscleFrontDelts => 'Voorste schouders';

  @override
  String get libMuscleObliques => 'Schuine buikspieren';

  @override
  String get libMuscleSerratus => 'Serratus';

  @override
  String get libMuscleAbductors => 'Abductoren';

  @override
  String get libMuscleHipFlexors => 'Heupbuigers';

  @override
  String get libRegionChest => 'Borst';

  @override
  String get libRegionBack => 'Rug';

  @override
  String get libRegionShoulders => 'Schouders';

  @override
  String get libRegionArms => 'Armen';

  @override
  String get libRegionCore => 'Core';

  @override
  String get libRegionLegs => 'Benen';

  @override
  String get libRegionCardio => 'Cardio';

  @override
  String get libRegionOther => 'Overig';

  @override
  String get libEqBodyweight => 'Eigen gewicht';

  @override
  String get libEqBarbell => 'Barbell';

  @override
  String get libEqDumbbell => 'Dumbbells';

  @override
  String get libEqKettlebell => 'Kettlebell';

  @override
  String get libEqEzBar => 'EZ-stang';

  @override
  String get libEqTrapBar => 'Trap bar';

  @override
  String get libEqCable => 'Kabel';

  @override
  String get libEqMachine => 'Machine';

  @override
  String get libEqSmithMachine => 'Smith machine';

  @override
  String get libEqSledMachine => 'Leg press / hack squat';

  @override
  String get libEqBand => 'Weerstandsband';

  @override
  String get libEqPullUpBar => 'Optrekstang';

  @override
  String get libEqDipStation => 'Dipstangen';

  @override
  String get libEqBench => 'Bank';

  @override
  String get libEqAddedWeight => 'Extra gewicht';

  @override
  String get libEqStabilityBall => 'Fitnessbal';

  @override
  String get libEqMedicineBall => 'Medicijnbal';

  @override
  String get libEqBosu => 'Bosu';

  @override
  String get libEqFoamRoller => 'Foamroller';

  @override
  String get libEqAbWheel => 'Ab wheel';

  @override
  String get libEqRope => 'Touw';

  @override
  String get libEqCardioMachine => 'Cardiomachine';

  @override
  String get libEqOther => 'Overig';

  @override
  String get libSourceAll => 'Alles';

  @override
  String get libSourceUsed => 'Gebruikt';

  @override
  String get libSourceMine => 'Van mij';

  @override
  String get libSourceLibrary => 'Bibliotheek';

  @override
  String get libFilterMuscle => 'Spier';

  @override
  String get libFilterEquipment => 'Materiaal';

  @override
  String get libFilterAllMuscles => 'Alle spieren';

  @override
  String get libFilterAnyEquipment => 'Al het materiaal';

  @override
  String get libFilterClear => 'Wissen';

  @override
  String get libNoMuscle => 'Geen';

  @override
  String get libFieldSecondary => 'Traint ook';

  @override
  String get libChoose => 'Kiezen';

  @override
  String get libDone => 'Klaar';

  @override
  String get libSteps => 'Zo doe je het';

  @override
  String get libNoVideo => 'Nog geen video';

  @override
  String get libAddVideo => 'Videolink toevoegen';

  @override
  String get libVideoLink => 'Videolink';

  @override
  String get libVideoSheetBody =>
      'Plak een YouTube-link en de oefening krijgt een voorbeeld.';

  @override
  String get libVideoHint => 'https://youtu.be/…';

  @override
  String get libVideoRemove => 'Link verwijderen';

  @override
  String get libPickerTitle => 'Oefening kiezen';

  @override
  String get libPickerRecent => 'Recent';

  @override
  String get libPickerOther => 'Andere oefeningen';

  @override
  String get libPickerDetails => 'Details van oefening';

  @override
  String libShowResults(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Toon $count oefeningen',
      one: 'Toon 1 oefening',
      zero: 'Geen oefeningen',
    );
    return '$_temp0';
  }

  @override
  String libFilterMuscleCount(int count) {
    return '$count spieren';
  }

  @override
  String libFilterEquipmentCount(int count) {
    return 'Materiaal · $count';
  }

  @override
  String libStepCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count stappen',
      one: '1 stap',
    );
    return '$_temp0';
  }

  @override
  String libPickerCreate(String name) {
    return '“$name” maken';
  }

  @override
  String get actionSave => 'Opslaan';

  @override
  String get actionDelete => 'Verwijderen';

  @override
  String get statRecord => 'Persoonlijk record';

  @override
  String statMinutes(int minutes) {
    return '$minutes min';
  }

  @override
  String statHoursMinutes(int hours, String minutes) {
    return '$hours u $minutes min';
  }

  @override
  String statReps(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count herhalingen',
      one: '1 herhaling',
    );
    return '$_temp0';
  }

  @override
  String statWorkouts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count trainingen',
      one: '1 training',
    );
    return '$_temp0';
  }

  @override
  String get statToday => 'Vandaag';

  @override
  String get statYesterday => 'Gisteren';

  @override
  String statDaysAgo(int days) {
    return '$days dagen geleden';
  }

  @override
  String statCycleWeek(int cycle, int week) {
    return 'Cyclus $cycle · Week $week';
  }

  @override
  String get muscleChest => 'Borst';

  @override
  String get muscleBack => 'Rug';

  @override
  String get muscleLats => 'Lats';

  @override
  String get muscleMidBack => 'Middenrug';

  @override
  String get muscleLowerBack => 'Onderrug';

  @override
  String get muscleTraps => 'Traps';

  @override
  String get muscleShoulders => 'Schouders';

  @override
  String get muscleSideDelts => 'Zijdelingse schouders';

  @override
  String get muscleRearDelts => 'Achterste schouders';

  @override
  String get muscleBiceps => 'Biceps';

  @override
  String get muscleTriceps => 'Triceps';

  @override
  String get muscleForearms => 'Onderarmen';

  @override
  String get muscleAbs => 'Buikspieren';

  @override
  String get muscleGlutes => 'Bilspieren';

  @override
  String get muscleQuads => 'Quadriceps';

  @override
  String get muscleHamstrings => 'Hamstrings';

  @override
  String get muscleAdductors => 'Adductoren';

  @override
  String get muscleCalves => 'Kuiten';

  @override
  String get muscleLegs => 'Benen';

  @override
  String get muscleFullBody => 'Hele lichaam';

  @override
  String get muscleCardio => 'Cardio';

  @override
  String get muscleWeakPoint => 'Zwak punt';

  @override
  String get muscleOther => 'Overig';

  @override
  String get exSearchHint => 'Oefeningen zoeken';

  @override
  String get exFilterUsed => 'Door mij gebruikt';

  @override
  String get exGroupAlphabet => 'A–Z';

  @override
  String get exGroupMuscle => 'Spier';

  @override
  String exCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count oefeningen',
      one: '1 oefening',
    );
    return '$_temp0';
  }

  @override
  String get exNeverDone => 'Nog niet gedaan';

  @override
  String get exOwn => 'Eigen';

  @override
  String get exArchived => 'Verwijderd';

  @override
  String get exAdd => 'Nieuwe oefening';

  @override
  String get exEdit => 'Oefening bewerken';

  @override
  String get exDelete => 'Oefening verwijderen';

  @override
  String get exFieldName => 'Naam';

  @override
  String get exFieldNameHint => 'bijv. Y-raise met kabel';

  @override
  String get exFieldMuscle => 'Spiergroep';

  @override
  String get exFieldPhoto => 'Foto';

  @override
  String get exPhotoChange => 'Wijzigen';

  @override
  String get exPhotoRemove => 'Verwijderen';

  @override
  String get exPhotoNotSaved =>
      'De oefening is opgeslagen, maar de foto niet. Probeer de foto opnieuw toe te voegen.';

  @override
  String get exPhotoShow => 'Foto tonen';

  @override
  String get exPhotoPrivacy =>
      'Blijft op deze telefoon. Wordt niet gesynchroniseerd en zit niet in back-ups en exports van deze app.';

  @override
  String get exFieldVideo => 'Videolink';

  @override
  String get exFieldVideoHint => 'YouTube-link (optioneel)';

  @override
  String get exFieldMeasure => 'Gemeten in';

  @override
  String get exMeasureWeight => 'Gewicht × herhalingen';

  @override
  String get exMeasureTime => 'Tijd';

  @override
  String get exMeasureText => 'Tekst';

  @override
  String get exMeasureWeightHelp => 'Gewicht en herhalingen.';

  @override
  String get exMeasureTimeHelp =>
      'Seconden in plaats van herhalingen, bijv. een plank.';

  @override
  String get exMeasureTextHelp =>
      'Een woord in plaats van een gewicht, bijv. de kleur van een band.';

  @override
  String get exMeasureChoice => 'Lijst';

  @override
  String get exMeasureChoiceHelp =>
      'Kies het gewicht van elke set uit je eigen lijst, bijv. bandkleuren. Herhalingen blijven getallen.';

  @override
  String get choiceValues => 'Waarden, op volgorde';

  @override
  String get choiceLaterIs => 'Verder in de lijst is';

  @override
  String get choiceHarder => 'Zwaarder';

  @override
  String get choiceEasier => 'Lichter';

  @override
  String get choiceAdd => 'Waarde toevoegen';

  @override
  String get choiceNewHint => 'Nieuwe waarde, bijv. Groen';

  @override
  String get choiceLabelHint => 'Naam';

  @override
  String choiceRemove(String label) {
    return '$label verwijderen';
  }

  @override
  String choiceColour(String label) {
    return 'Kleur van $label';
  }

  @override
  String get choiceNoColour => 'Geen kleur';

  @override
  String get choiceEmpty =>
      'Voeg de waarden toe waaruit je kiest, op volgorde.';

  @override
  String get choiceUseSaved => 'Lijst gebruiken';

  @override
  String get choiceSave => 'Lijst opslaan';

  @override
  String get choiceSaveTitle => 'Deze lijst opslaan';

  @override
  String get choiceSaveBody =>
      'Opgeslagen lijsten kun je in elk plan gebruiken. Elk plan houdt een eigen kopie.';

  @override
  String get choiceSaveName => 'Naam van lijst';

  @override
  String choiceSaved(String name) {
    return 'Opgeslagen als $name';
  }

  @override
  String get choiceBuiltIn => 'Ingebouwd';

  @override
  String get choiceYourLists => 'Je lijsten';

  @override
  String get choiceResistanceBands => 'Weerstandsbanden (kleuren)';

  @override
  String get choiceAssistanceBands => 'Hulpbanden (kleuren)';

  @override
  String choiceListSummary(int count, String direction) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count waarden',
      one: '1 waarde',
    );
    return '$_temp0 · $direction';
  }

  @override
  String get choiceHarderDown => 'zwaarder verder in de lijst';

  @override
  String get choiceEasierDown => 'lichter verder in de lijst';

  @override
  String choiceDeleteSaved(String name) {
    return '$name verwijderen';
  }

  @override
  String get choicePick => 'Kies een waarde';

  @override
  String get choiceNoList =>
      'Deze oefening heeft nog geen lijst. Voeg waarden toe in het plan.';

  @override
  String get choiceClear => 'Wissen';

  @override
  String choiceTip(int reps, String from, String value) {
    return 'Vorige keer $reps herhalingen op $from: probeer $value';
  }

  @override
  String get choiceRecordHardest => 'Zwaarste waarde';

  @override
  String get choiceRecordMostReps => 'Meeste herhalingen per waarde';

  @override
  String get choiceProgressHint =>
      'Zwaarste waarde van elke training; hoger is zwaarder.';

  @override
  String choiceRepsAt(int reps) {
    return '$reps herh.';
  }

  @override
  String get exNameRequired => 'Geef de oefening een naam';

  @override
  String get exVideoInvalid => 'Dit lijkt geen link';

  @override
  String exDeleteTitle(String name) {
    return '$name verwijderen?';
  }

  @override
  String get exDeleteBody =>
      'Hij verdwijnt uit de oefeningenlijst. Trainingen waarin je hem deed, blijven zoals ze zijn.';

  @override
  String get exEmptyTitle => 'Nog geen oefeningen';

  @override
  String get exEmptyBody =>
      'Importeer een programma of voeg een eigen oefening toe.';

  @override
  String get exNoMatchTitle => 'Niets gevonden';

  @override
  String get exNoMatchBody => 'Probeer een andere naam of wis de filters.';

  @override
  String get exClearFilters => 'Filters wissen';

  @override
  String get exWatchVideo => 'Video bekijken';

  @override
  String get exOpenVideo => 'Video openen';

  @override
  String get exCoachNote => 'Uit het programma';

  @override
  String get exAlternatives => 'Alternatieven';

  @override
  String get exNotes => 'Mijn notities';

  @override
  String get exAddNote => 'Notitie toevoegen';

  @override
  String get exEditNote => 'Notitie bewerken';

  @override
  String get exNoteHint => 'Zithoogte, grip, waar je op let…';

  @override
  String get exNoNotes =>
      'Bewaar hier je machine-instellingen, grip en aandachtspunten voor de volgende keer.';

  @override
  String get exNoteEdited => 'bewerkt';

  @override
  String get exDeleteNote => 'Notitie verwijderen';

  @override
  String exShowAllNotes(int count) {
    return 'Alles tonen ($count)';
  }

  @override
  String get exShowLess => 'Minder tonen';

  @override
  String get exRecords => 'Records';

  @override
  String get exRecordWeight => 'Zwaarste gewicht';

  @override
  String get exRecordOneRm => 'Geschatte 1RM';

  @override
  String get exRecordReps => 'Meeste herhalingen';

  @override
  String get exRecordVolume => 'Beste volume';

  @override
  String get exProgress => 'Voortgang';

  @override
  String get exChartOneRm => 'Geschatte 1RM';

  @override
  String get exChartTopSet => 'Topset';

  @override
  String get exChartVolume => 'Volume';

  @override
  String get exChartNeedsData =>
      'Train hem nog een keer en hier verschijnt een trend.';

  @override
  String get exChartNoData => 'Nog geen gewichten gelogd.';

  @override
  String get exHistory => 'Geschiedenis';

  @override
  String get exNoHistoryTitle => 'Nog niet getraind';

  @override
  String get exNoHistoryBody =>
      'Zodra je deze oefening logt, verschijnt elke set hier.';

  @override
  String get histViewWorkouts => 'Trainingen';

  @override
  String get histViewCalendar => 'Kalender';

  @override
  String get histViewProgress => 'Voortgang';

  @override
  String get histThisWeek => 'Deze week';

  @override
  String get histThisMonth => 'Deze maand';

  @override
  String get histTotal => 'Totaal';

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
  String get histUnfinished => 'Niet afgerond';

  @override
  String get histEmptyTitle => 'Nog geen trainingen';

  @override
  String get histEmptyBody =>
      'Elke training die je afrondt verschijnt hier, met sets, records en je voortgang door de tijd.';

  @override
  String get histEmptyImport => 'Eerdere trainingen importeren';

  @override
  String get histNoWorkoutThatDay => 'Geen training op deze dag.';

  @override
  String get histPrevMonth => 'Vorige maand';

  @override
  String get histNextMonth => 'Volgende maand';

  @override
  String get histTrainingDays => 'Trainingsdagen';

  @override
  String get histPerWeek => 'Dagen per week';

  @override
  String get histStreak => 'Weken op rij';

  @override
  String get histExercisesTrained => 'Oefeningen';

  @override
  String get histWeeklyVolume => 'Weekvolume';

  @override
  String get histWeeklyVolumeSub => 'Gewicht × herhalingen, laatste 12 weken';

  @override
  String get histConsistency => 'Regelmaat';

  @override
  String get histConsistencySub => 'Trainingsdagen per week';

  @override
  String histDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dagen',
      one: '1 dag',
    );
    return '$_temp0';
  }

  @override
  String get histMuscleSets => 'Sets per spiergroep';

  @override
  String get histRangeThisWeek => 'Deze week';

  @override
  String get histRangeLastWeek => 'Vorige week';

  @override
  String get histRangeFourWeeks => '4 weken';

  @override
  String get histMuscleFourWeeksSub =>
      'Gemiddelde per week over de laatste vier weken';

  @override
  String get histMuscleNone => 'Geen sets in deze periode.';

  @override
  String get actTitle => 'Activiteit';

  @override
  String get actWorkouts => 'Trainingen';

  @override
  String get actPerWeek => 'Per week';

  @override
  String get actCurrentRun => 'Huidige reeks';

  @override
  String get actLongestRun => 'Langste reeks';

  @override
  String actWeeks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'weken op rij',
      one: 'week op rij',
    );
    return '$_temp0';
  }

  @override
  String get actYearEmpty => 'Geen trainingen in dit jaar.';

  @override
  String get actTapDay =>
      'Tik op een dag op de kaart om de trainingen te zien.';

  @override
  String actDaySets(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count werksets',
      one: '1 werkset',
    );
    return '$_temp0';
  }

  @override
  String get actOlderYear => 'Jaar ervoor';

  @override
  String get actNewerYear => 'Jaar erna';

  @override
  String get actLegendHint => 'Tint op basis van werksets';

  @override
  String get actLegendFewer => 'Minder';

  @override
  String get actLegendMore => 'Meer';

  @override
  String actCardYear(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count trainingen dit jaar',
      one: '1 training dit jaar',
    );
    return '$_temp0';
  }

  @override
  String actCardRun(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count weken op rij',
      one: '1 week op rij',
      zero: 'Nog geen weken op rij',
    );
    return '$_temp0';
  }

  @override
  String get volTitle => 'Spiervolume';

  @override
  String get volRangeCustom => 'Aangepast';

  @override
  String get volAveragePerWeek => 'gemiddelde per week';

  @override
  String get volMuscles => 'Spieren';

  @override
  String get volSetsPerWeek => 'sets per week · t.o.v. eerder';

  @override
  String get volRangeHint =>
      'De lichte band markeert 10–20 sets per week, waar veel sporters uitkomen als ze een spier willen laten groeien. Een richtlijn, geen oordeel: wat bij je past, hangt af van je training.';

  @override
  String get volNotTrained => 'Niet getraind in deze periode';

  @override
  String get volHowTitle => 'Hoe sets worden geteld';

  @override
  String get volHowBody =>
      'Een werkset telt als één set voor de hoofdspieren van de oefening en als een halve set voor de spieren die helpen. Dropsets en andere sets die op de vorige doorgaan, tellen half; warming-ups tellen niet. Een set tot falen telt als elke andere.';

  @override
  String get volLegendUnit => 'sets per week';

  @override
  String volSourcesTotal(String sets) {
    return '$sets sets in deze periode';
  }

  @override
  String get volSourcesNone => 'Niets trainde deze spier in deze periode.';

  @override
  String get volSourcesExercises => 'Oefeningen';

  @override
  String get volSourcesWorkouts => 'Trainingen';

  @override
  String volSets(String sets) {
    return '$sets sets';
  }

  @override
  String get volCardNone => 'Deze week nog geen sets.';

  @override
  String volCardTop(String muscles) {
    return 'Deze week: $muscles';
  }

  @override
  String get histDuration => 'Duur';

  @override
  String get histSetsLabel => 'Sets';

  @override
  String get histVolume => 'Volume';

  @override
  String get histRecordsLabel => 'Records';

  @override
  String get histEditWorkout => 'Training bewerken';

  @override
  String get histDeleteWorkout => 'Training verwijderen';

  @override
  String get histDeleteTitle => 'Deze training verwijderen?';

  @override
  String histDeleteBody(int sets) {
    return 'Alle sets die erin zijn gelogd ($sets) worden ook verwijderd. Dit kan niet ongedaan worden gemaakt.';
  }

  @override
  String get histNotFound => 'Deze training is er niet meer.';

  @override
  String get histNoteThatDay => 'Notitie van die dag';

  @override
  String get histWorkoutDeleted => 'Training verwijderd';

  @override
  String get tabExercises => 'Oefeningen';

  @override
  String get effortRir => 'RIR';

  @override
  String get effortRpe => 'RPE';

  @override
  String rpeTarget(String rpe) {
    return 'RPE $rpe';
  }

  @override
  String get editRpeTooltip => 'Intensiteitsdoel (RPE)';

  @override
  String get editRpeNone => 'Geen RPE';

  @override
  String get editRpeNoneLong => 'Geen RPE-doel';

  @override
  String get editRpeFailure => 'RPE 10 · tot falen';

  @override
  String tipDeloadBannerRpe(String rpe) {
    return 'Deload · RPE hooguit $rpe. Doe het vandaag rustiger.';
  }

  @override
  String get genRpe => 'RPE-doelen';

  @override
  String get smartTitle => 'Slimme training';

  @override
  String get smartTodayCard => 'Wat moet ik vandaag trainen?';

  @override
  String get smartTodayCardBody => 'Een training voor je gym, doel en herstel';

  @override
  String get smartChoice => 'Vandaag';

  @override
  String get smartChoiceAuto => 'Aanbevolen';

  @override
  String get smartChoiceMuscles => 'Spieren kiezen';

  @override
  String get smartMusclesTitle => 'Spieren om te trainen';

  @override
  String get smartMusclesDone => 'Klaar';

  @override
  String get smartMusclesNone => 'Niets gekozen';

  @override
  String smartMusclesMore(String names, int count) {
    return '$names +$count';
  }

  @override
  String smartWhyAuto(String day) {
    return 'Aanbevolen $day: uitgeruste spieren die deze week nog het meest te doen hebben';
  }

  @override
  String smartWhySplit(String day) {
    return 'Je dag: $day';
  }

  @override
  String get smartWhyMuscles => 'De spieren die je koos';

  @override
  String smartTargetShort(int percent, int sets, int target) {
    return '$percent% · $sets/$target sets';
  }

  @override
  String get smartTargetLegend =>
      '% hersteld · werksets deze week van het weekdoel';

  @override
  String smartEstimate(int minutes, int available) {
    return 'ongeveer $minutes van $available min';
  }

  @override
  String get smartSupersets =>
      'Oefeningen zijn in supersets gekoppeld om binnen de tijd te passen';

  @override
  String smartLoad(String weight, String unit) {
    return '$weight $unit';
  }

  @override
  String get smartLoadProgression => 'volgende stap';

  @override
  String get smartLoadMax => 'uit je beste set';

  @override
  String get smartLoadRelated => 'uit een vergelijkbare lift';

  @override
  String get smartLoadStarter => 'eerste keer, begin licht';

  @override
  String smartFirstNote(String weight) {
    return 'Eerste keer: begin rond $weight en zoek een gewicht waarbij je twee herhalingen overhoudt.';
  }

  @override
  String get smartActions => 'Oefeningsopties';

  @override
  String smartSupersetTag(String group) {
    return 'Superset $group';
  }

  @override
  String get smartActionSets => 'Sets wijzigen';

  @override
  String get smartActionUp => 'Omhoog';

  @override
  String get smartActionDown => 'Omlaag';

  @override
  String get smartActionLess => 'Minder aanbevelen';

  @override
  String get smartActionNever => 'Niet meer aanbevelen';

  @override
  String get smartSetsTitle => 'Werksets';

  @override
  String get smartAdd => 'Oefening toevoegen';

  @override
  String get smartSaveRoutine => 'Als routine opslaan';

  @override
  String get smartSaved => 'Opgeslagen in je routines';

  @override
  String smartLessDone(String name) {
    return '$name komt minder vaak langs';
  }

  @override
  String smartNeverDone(String name) {
    return '$name wordt niet meer aanbevolen';
  }

  @override
  String get smartConditioning => 'Conditie';

  @override
  String smartConditioningLine(int minutes) {
    return '$minutes min cardio als afsluiter';
  }

  @override
  String get smartCardioWarmUp => 'Cardio als warming-up';

  @override
  String smartCardioWarmUpLine(int minutes) {
    return '$minutes min rustig vóór de krachttraining';
  }

  @override
  String get smartCardioZone2 => 'Zone 2-blok';

  @override
  String smartCardioZone2Line(int minutes) {
    return '$minutes min rustig in zone 2 als afsluiter';
  }

  @override
  String get smartCardioAdd => 'Cardio toevoegen';

  @override
  String get smartCardioChoose => 'Cardio in deze training';

  @override
  String get smartCardioAuto => 'Voorgesteld voor je doel';

  @override
  String get smartCardioAutoHint => 'Gekozen op basis van je doel en je tijd';

  @override
  String get smartCardioWarmUpHint =>
      'Een paar rustige minuten vóór de eerste lift';

  @override
  String get smartCardioFinisherHint =>
      'Kort en zwaar na krachttraining; spaart vermoeide benen';

  @override
  String get smartCardioZone2Hint =>
      '15 tot 20 rustige minuten voor uithoudingsvermogen en vetverlies';

  @override
  String get smartCardioNone => 'Geen cardio';

  @override
  String get smartAdaptedTitle =>
      'Programmadag van vandaag, aangepast aan deze gym';

  @override
  String smartAdaptedBody(String day, String program, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count oefeningen',
      one: '1 oefening',
    );
    return '$day van $program: dezelfde spieren en sets, $_temp0 gewisseld voor wat deze gym heeft.';
  }

  @override
  String smartAdaptedPaused(String day, String program) {
    return '$day van $program: je programma is gepauzeerd, dus de dag telt als losse training.';
  }

  @override
  String smartAdaptedSwap(String from, String to) {
    return '$from → $to';
  }

  @override
  String get smartAdaptedStart => 'Aangepaste dag starten';

  @override
  String get smartProfileHint =>
      'Stel je doel en ervaring in voor betere trainingen';

  @override
  String smartGoal(String goal) {
    return 'Doel: $goal';
  }

  @override
  String smartWorkoutName(String title) {
    return 'Slim · $title';
  }

  @override
  String get profileTitle => 'Trainingsprofiel';

  @override
  String get profileGoal => 'Doel';

  @override
  String get profileGoalLoseFat => 'Vet verliezen';

  @override
  String get profileGoalGeneralFitness => 'Algemene fitheid';

  @override
  String get profileGoalBuildMuscle => 'Spieren opbouwen';

  @override
  String get profileGoalGetStronger => 'Sterker worden';

  @override
  String get profileLevel => 'Ervaring';

  @override
  String get profileLevelBeginner => 'Beginner';

  @override
  String get profileLevelIntermediate => 'Gemiddeld';

  @override
  String get profileLevelAdvanced => 'Gevorderd';

  @override
  String get profileDays => 'Dagen per week';

  @override
  String get profileMinutes => 'Gebruikelijke training';

  @override
  String get profileSplit => 'Split';

  @override
  String get profileSplitAuto => 'Auto';

  @override
  String get profileSplitFullBody => 'Hele lichaam';

  @override
  String get profileSplitUpperLower => 'Boven / onder';

  @override
  String get profileSplitPushPullLegs => 'Push / pull / benen';

  @override
  String profileSplitAutoHint(String split, int days) {
    return 'Auto traint $split bij $days dagen per week';
  }

  @override
  String get profileRir => 'Intensiteitsdoelen op werksets';

  @override
  String get profileRirHint =>
      'Werksets krijgen een RIR-doel (of RPE). Warming-ups nooit.';

  @override
  String get profileVariety => 'Variatie in oefeningen';

  @override
  String get profileVarietyLow => 'Laag';

  @override
  String get profileVarietyMedium => 'Gemiddeld';

  @override
  String get profileVarietyHigh => 'Hoog';

  @override
  String get profileVarietyHint =>
      'Laag houdt je vaste lifts; hoog wisselt ze van training tot training';

  @override
  String get profileExercises => 'Voorkeuren voor oefeningen';

  @override
  String get profileExercisesEmpty =>
      'Markeer oefeningen in de Slimme training: favoriet, minder vaak of nooit.';

  @override
  String get profilePrefFavorite => 'Favoriet';

  @override
  String get profilePrefLess => 'Minder vaak';

  @override
  String get profilePrefNever => 'Nooit';

  @override
  String get profilePrefClear => 'Geen voorkeur';

  @override
  String get profileSettingsGroup => 'Training';

  @override
  String profileSettingsSubtitle(String goal, int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days dagen',
      one: '1 dag',
    );
    return '$goal · $_temp0 per week';
  }

  @override
  String get settingsDistanceUnit => 'Afstandseenheid';

  @override
  String get settingsDistanceKm => 'Kilometer (km)';

  @override
  String get settingsDistanceMi => 'Mijl (mi)';

  @override
  String get settingsWeightStep => 'Stap van voorgesteld gewicht';

  @override
  String get settingsWeightStepUsual => 'Automatisch';

  @override
  String get settingsWeightStepHint =>
      'Voorgestelde gewichten (warming-ups, progressie, Slimme trainingen, het horloge) worden op deze stap afgerond, dus met 1 kg zie je nooit 17,5 kg. Automatisch gebruikt de gewichten van je gym, anders je schijven, anders 2,5 kg (5 lb). Gewichten uit de lijst van je gym gaan altijd voor. Je kunt altijd elk gewicht typen, en je log verandert nooit.';

  @override
  String get settingsDistanceHint =>
      'Afstanden worden altijd in meters bewaard. Tot je een eenheid kiest, volgt die je gewichtseenheid.';

  @override
  String get settingsTrackEffort => 'Intensiteit bijhouden (RIR/RPE)';

  @override
  String get settingsTrackEffortOn =>
      'Werksets vragen naar herhalingen in reserve waar het plan een doel stelt.';

  @override
  String get settingsTrackEffortOff =>
      'Geen intensiteitskolom, doelen of vragen, hier en op het horloge. Voortgang gaat op herhalingen en gewicht. Eerder gelogde intensiteit blijft bewaard.';

  @override
  String get planEffortLabel => 'Intensiteit bijhouden (RIR/RPE)';

  @override
  String get planEffortSetting => 'Zoals in Instellingen';

  @override
  String get planEffortOn => 'Aan';

  @override
  String get planEffortOff => 'Uit';

  @override
  String get planEffortSettingOnHelp =>
      'Volgt Instellingen, waar intensiteit bijhouden aanstaat.';

  @override
  String get planEffortSettingOffHelp =>
      'Volgt Instellingen, waar intensiteit bijhouden uitstaat.';

  @override
  String get planEffortOnHelp =>
      'Werksets tonen hier intensiteit en vragen ernaar, wat Instellingen ook zegt.';

  @override
  String get planEffortOffHelp =>
      'Hier geen intensiteitsdoelen of -vragen; voortgang gaat op herhalingen en gewicht. Al ingestelde doelen blijven bewaard.';

  @override
  String get settingsEffortScale => 'Intensiteitsschaal';

  @override
  String get settingsEffortRir => 'RIR';

  @override
  String get settingsEffortRpe => 'RPE';

  @override
  String get settingsEffortHint =>
      'RIR telt de herhalingen in reserve, RPE geeft de intensiteit een cijfer tot 10: RPE is 10 min RIR, dus RIR 2 is RPE 8. Wisselen verandert alleen hoe je intensiteit ziet en invoert, nooit je log.';

  @override
  String get columnTime => 'Tijd';

  @override
  String cardioPace(String pace, String unit) {
    return '$pace /$unit';
  }

  @override
  String cardioSpeed(String speed, String unit) {
    return '$speed $unit/u';
  }

  @override
  String get cardioTimeHint => 'mm:ss';

  @override
  String get stopwatchStart => 'Stopwatch starten';

  @override
  String get stopwatchStop => 'Stopwatch stoppen';

  @override
  String get inputCardio => 'Cardio';

  @override
  String get inputDistance => 'Tijd + afstand';

  @override
  String get exMeasureDistance => 'Tijd en afstand';

  @override
  String get exMeasureDistanceHelp =>
      'Cardio zoals hardlopen, fietsen of roeien; tempo en snelheid worden voor je berekend.';

  @override
  String get editCardioTimeHint => 'Tijd, bijv. 20:00';

  @override
  String editDistanceHint(String unit) {
    return 'Afstand ($unit)';
  }

  @override
  String get exRecordDistance => 'Verste';

  @override
  String get exRecordDuration => 'Langste tijd';

  @override
  String get exRecordPace => 'Beste tempo';

  @override
  String get exChartDistance => 'Afstand';

  @override
  String get exChartDuration => 'Tijd';

  @override
  String get exChartPace => 'Tempo';

  @override
  String get exChartNoCardio => 'Nog geen tijd of afstand gelogd.';

  @override
  String get summaryDistance => 'Afstand';

  @override
  String get summaryCardioTime => 'Cardiotijd';

  @override
  String get histDistance => 'Afstand';

  @override
  String get webToolsTitle => 'MCP en API';

  @override
  String get webToolsSubtitle =>
      'Koppel een assistent of maak een API-sleutel, op het web';

  @override
  String get webToolsFailed =>
      'De webpagina ging niet open. Probeer het opnieuw als je online bent.';

  @override
  String get cardioTitle => 'Cardio';

  @override
  String get cardioTodayTitle => 'Cardio van vandaag';

  @override
  String get cardioWeekTitle => 'Deze week';

  @override
  String get cardioProgressTitle => 'Cardiovoortgang';

  @override
  String get cardioStartSession => 'Sessie starten';

  @override
  String get cardioOptional => 'Optioneel';

  @override
  String get cardioSettingsTitle => 'Cardio-instellingen';

  @override
  String get cardioSettingsOpen => 'Cardio-instellingen';

  @override
  String cardioSessionTitle(String type, String modality) {
    return '$type · $modality';
  }

  @override
  String cardioMinutes(int minutes) {
    return '$minutes min';
  }

  @override
  String get cardioModRun => 'Buiten hardlopen';

  @override
  String get cardioModTreadmill => 'Loopband';

  @override
  String get cardioModRowing => 'Roeimachine';

  @override
  String get cardioModBike => 'Hometrainer';

  @override
  String get cardioModAirBike => 'Air bike';

  @override
  String get cardioModElliptical => 'Crosstrainer';

  @override
  String get cardioModStairs => 'Traploper';

  @override
  String get cardioModSkiErg => 'SkiErg';

  @override
  String get cardioModJumpRope => 'Springtouw';

  @override
  String get cardioModWalk => 'Wandelen';

  @override
  String get cardioTypeEasy => 'Rustig';

  @override
  String get cardioTypeLong => 'Lang';

  @override
  String get cardioTypeTempo => 'Tempo';

  @override
  String get cardioTypeIntervals => 'Intervallen';

  @override
  String get cardioTypeHills => 'Heuvels';

  @override
  String get cardioTypeHiit => 'HIIT';

  @override
  String get cardioTypeRecoveryWalk => 'Herstelwandeling';

  @override
  String get cardioTypeRunWalk => 'Lopen/wandelen';

  @override
  String get cardioSegWarmup => 'Warming-up';

  @override
  String get cardioSegSteady => 'Gelijkmatig';

  @override
  String get cardioSegWork => 'Werk';

  @override
  String get cardioSegRecovery => 'Rust';

  @override
  String get cardioSegCooldown => 'Coolingdown';

  @override
  String get cardioSegRun => 'Hardlopen';

  @override
  String get cardioSegWalk => 'Wandelen';

  @override
  String cardioEffort(int effort) {
    return 'Intensiteit $effort/10';
  }

  @override
  String cardioZone(int zone) {
    return 'Zone $zone';
  }

  @override
  String cardioIncline(String incline) {
    return '$incline% helling';
  }

  @override
  String cardioRepeats(int count, String what) {
    return '$count × $what';
  }

  @override
  String get cardioWhyHard => 'Deze week is er een zware sessie aan de beurt.';

  @override
  String get cardioWhyEasy => 'Rustig aeroob werk bouwt je basis op.';

  @override
  String get cardioWhyLegs =>
      'Je benen zijn nog moe van de krachttraining, dus vandaag is rustig en spaart ze.';

  @override
  String get cardioWhyBeforeKey =>
      'Er komt een belangrijke activiteit aan, dus vandaag is rustig en spaart je benen.';

  @override
  String get cardioWhyPlanned => 'Het staat vandaag in je plan.';

  @override
  String get cardioWhyAfterHard => 'Gisteren was zwaar, dus vandaag is rustig.';

  @override
  String get cardioWhyWeekDone =>
      'De cardio van deze week is gedaan. Deze is extra.';

  @override
  String get cardioWhyRunWalk => 'De volgende stap van je plan lopen/wandelen.';

  @override
  String get cardioPacesOwn => 'Tempo’s uit je recente resultaten';

  @override
  String get cardioPacesDefault => 'Beginnerstempo’s tot je een loop logt';

  @override
  String get cardioByEffort =>
      'Ga op intensiteit: log een sessie met een afstand om tempo’s te krijgen';

  @override
  String cardioWeekSessions(int done, int total) {
    return '$done van $total sessies';
  }

  @override
  String cardioWeekMinutes(int done, int total) {
    return '$done van $total min';
  }

  @override
  String cardioWeekStreak(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Hiervoor $count weken op rij',
      one: 'Hiervoor 1 week op rij',
      zero: 'Eerste week',
    );
    return '$_temp0';
  }

  @override
  String get cardioMixHard => 'Zwaar';

  @override
  String get cardioMixEasy => 'Rustig';

  @override
  String get cardioTrainOn => 'Trainen op';

  @override
  String get cardioSuggested => 'Voorgesteld';

  @override
  String get cardioGoal => 'Doel';

  @override
  String get cardioGoalLoseFat => 'Vet verliezen';

  @override
  String get cardioGoalFitness => 'Algemene fitheid';

  @override
  String get cardioGoalMuscle => 'Spieren opbouwen';

  @override
  String get cardioGoalStrength => 'Sterker worden';

  @override
  String get cardioFocus => 'Hardlopen';

  @override
  String get cardioFocusKeepFit => 'Fit blijven';

  @override
  String get cardioFocusBeginner => 'Beginnen met lopen';

  @override
  String get cardioFocus5k => '5 km';

  @override
  String get cardioFocus10k => '10 km';

  @override
  String get cardioFavouriteAny => 'Maakt niet uit';

  @override
  String get cardioActivitiesIDo => 'Activiteiten die ik doe';

  @override
  String get cardioActivitiesIDoLine =>
      'Alleen deze worden voorgesteld en gepland. Elke andere kun je nog steeds zelf starten.';

  @override
  String get cardioActivitiesAll => 'Alles';

  @override
  String cardioActivitiesAllBut(String name) {
    return 'Alles behalve $name';
  }

  @override
  String cardioActivitiesCount(int done, int all) {
    return '$done van $all';
  }

  @override
  String get cardioSettingsRowAll => 'Alle activiteiten';

  @override
  String cardioSettingsRowCount(int done, int all) {
    return '$done van $all activiteiten';
  }

  @override
  String get cardioSave => 'Opslaan';

  @override
  String cardioSegmentOf(int index, int total) {
    return 'Segment $index van $total';
  }

  @override
  String cardioNextSegment(String what) {
    return 'Hierna: $what';
  }

  @override
  String get cardioLastSegment => 'Laatste segment';

  @override
  String get cardioTimerStart => 'Start';

  @override
  String get cardioTimerPause => 'Pauze';

  @override
  String get cardioTimerResume => 'Hervatten';

  @override
  String get cardioTimerNext => 'Volgende';

  @override
  String get cardioTimerDone => 'Alle segmenten gedaan';

  @override
  String cardioTimerLeft(String time) {
    return 'nog $time';
  }

  @override
  String cardioTimerGo(String distance) {
    return 'Doe $distance';
  }

  @override
  String get cardioDetails => 'Details';

  @override
  String get cardioDetailsTitle => 'Cardiodetails';

  @override
  String get cardioDetailsFor => 'Voor';

  @override
  String get cardioWholeSession => 'Hele sessie';

  @override
  String cardioSegmentNumber(int index) {
    return 'Segment $index';
  }

  @override
  String get cardioInclineField => 'Helling %';

  @override
  String get cardioLevelField => 'Niveau';

  @override
  String get cardioCadenceField => 'Cadans';

  @override
  String get cardioStrokeRateField => 'Slagfrequentie';

  @override
  String get cardioHeartRateField => 'Gem. hartslag';

  @override
  String get cardioCaloriesField => 'Calorieën';

  @override
  String get cardioDetailsSaved => 'Details opgeslagen';

  @override
  String get cardioStatsTime => 'Tijd per week';

  @override
  String get cardioStatsDistance => 'Afstand per week';

  @override
  String get cardioStatsPace => 'Tempo';

  @override
  String get cardioStatsBest => 'Beste prestaties';

  @override
  String get cardioStatsLongest => 'Langste';

  @override
  String get cardioStatsFarthest => 'Verste';

  @override
  String get cardioStatsByModality => 'Per soort';

  @override
  String cardioStatsSessions(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count sessies',
      one: '1 sessie',
    );
    return '$_temp0';
  }

  @override
  String get cardioNoHistory => 'Nog geen cardio';

  @override
  String get cardioNoHistoryBody =>
      'Doe de sessie van vandaag en je voortgang verschijnt hier.';

  @override
  String cardioHistoryCardLine(int minutes) {
    return '$minutes min cardio deze week';
  }

  @override
  String get cardioHistoryCardNone => 'Deze week nog geen cardio';

  @override
  String cardioDistanceLabel(String distance) {
    return '$distance';
  }

  @override
  String get cardioHalfMarathon => 'Halve marathon';

  @override
  String get cardioStartFailed => 'De sessie kon niet worden gestart';

  @override
  String get cardioModSwim => 'Zwemmen';

  @override
  String get cardioModCycle => 'Buiten fietsen';

  @override
  String get cardioModHike => 'Hiken';

  @override
  String get cardioModOther => 'Andere activiteit';

  @override
  String get cardioPacesDefaultSwim =>
      'Beginnerstempo’s tot je een zwemsessie logt';

  @override
  String get cardioElevationField => 'Hoogtemeters (m)';

  @override
  String get cardioPoolField => 'Lengte van bad (m)';

  @override
  String get cardioLapsField => 'Banen';

  @override
  String get cardioStrokeField => 'Slag';

  @override
  String get cardioEffortField => 'Intensiteit (1–10)';

  @override
  String get cardioStrokeFreestyle => 'Borstcrawl';

  @override
  String get cardioStrokeBreaststroke => 'Schoolslag';

  @override
  String get cardioStrokeBackstroke => 'Rugslag';

  @override
  String get cardioStrokeButterfly => 'Vlinderslag';

  @override
  String get cardioStrokeMixed => 'Gemengd';

  @override
  String get cardioLogSession => 'Sessie loggen';

  @override
  String get cardioLogTitle => 'Sessie loggen';

  @override
  String get cardioLogActivity => 'Activiteit';

  @override
  String get cardioLogName => 'Wat heb je gedaan?';

  @override
  String get cardioLogNameHint => 'Voetbal, tennis, yoga, klimmen…';

  @override
  String get cardioLogTime => 'Tijd (minuten, of 1:05:00)';

  @override
  String cardioLogDistance(String unit) {
    return 'Afstand ($unit)';
  }

  @override
  String get cardioLogToday => 'Vandaag';

  @override
  String get cardioLogYesterday => 'Gisteren';

  @override
  String get cardioLogMissing => 'Vul in hoelang het duurde.';

  @override
  String get cardioLogNameMissing => 'Geef de activiteit een naam.';

  @override
  String cardioLogSaved(String name) {
    return '$name gelogd';
  }

  @override
  String get cardioLogFailed =>
      'De sessie kon niet worden gelogd. Probeer het opnieuw.';

  @override
  String get tipDeloadBannerPlain => 'Deload · doe het vandaag rustiger.';

  @override
  String tipIntroBanner(String rir) {
    return 'Introweek · RIR $rir of meer. Blijf ruim onder falen.';
  }

  @override
  String tipIntroBannerRpe(String rpe) {
    return 'Introweek · RPE hooguit $rpe. Blijf ruim onder falen.';
  }

  @override
  String get tipIntroBannerPlain => 'Introweek · blijf ruim onder falen.';

  @override
  String get tipIntro => 'introweek, geen verhoging';

  @override
  String rirAtLeast(String rir) {
    return 'RIR $rir+';
  }

  @override
  String rpeAtMost(String rpe) {
    return 'RPE ≤$rpe';
  }

  @override
  String get weekKindTitle => 'Weektype';

  @override
  String get weekKindNormal => 'Normaal';

  @override
  String get weekKindIntro => 'Intro';

  @override
  String get weekKindDeload => 'Deload';

  @override
  String get weekKindNormalHelp =>
      'Train volgens de intensiteitsdoelen van het plan. Voortgang wordt bijgehouden.';

  @override
  String get weekKindIntroHelp =>
      'Een rustige eerste week. Blijf ruim onder het intensiteitsdoel; niets telt als gemist en gewichten gaan niet omhoog.';

  @override
  String get weekKindDeloadHelp =>
      'Een lichtere week om te herstellen. Gewichten gaan omlaag; niets telt als gemist of als stap terug.';

  @override
  String get weekKindLooksLighter =>
      'De doelen van deze week zijn lichter dan vorige week. Is het een deload?';

  @override
  String weekKindThisWeek(String unit) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'cyclus',
      'other': 'week',
    });
    return 'Deze $_temp0';
  }

  @override
  String get historyIntroWeekNote =>
      'Gedaan in een introweek: telt niet als voortgang.';

  @override
  String get historyDeloadWeekNote =>
      'Gedaan in een deloadweek: telt niet als voortgang.';

  @override
  String weeklyProgressEasy(String kind) {
    return '$kind week';
  }

  @override
  String get editLoggedSet => 'Set bewerken';

  @override
  String get gpsTrack => 'Volgen met gps';

  @override
  String get gpsTrackWhy =>
      'Meet de afstand en tekent je route. Je locatie wordt alleen gelezen terwijl deze sessie opneemt, en de route blijft op deze telefoon.';

  @override
  String get gpsAskFailed =>
      'Voor volgen met gps is toegang tot je locatie nodig.';

  @override
  String get gpsDenied =>
      'Locatietoegang staat uit voor Sore Today. Sta het toe in Instellingen, of log de afstand zelf.';

  @override
  String get gpsReduced =>
      'Exacte locatie staat uit, dus de route zou ver ernaast zitten. Zet het aan in Instellingen, of log de afstand zelf.';

  @override
  String get gpsServicesOff =>
      'Locatievoorzieningen staan uit op deze telefoon. Zet ze aan in Instellingen, of log de afstand zelf.';

  @override
  String get gpsNoBackground =>
      'Deze telefoon neemt de route niet op met vergrendeld scherm. Houd Sore Today open, of log de afstand zelf.';

  @override
  String get gpsLost =>
      'Gps gestopt: locatietoegang is uitgezet. Log de rest zelf.';

  @override
  String get gpsOpenSettings => 'Instellingen openen';

  @override
  String get gpsByHand => 'Zelf loggen';

  @override
  String get gpsAutoPause => 'Automatisch pauzeren als je stopt';

  @override
  String get gpsAutoPaused => 'Automatisch gepauzeerd';

  @override
  String get gpsWaiting => 'Wachten op gps…';

  @override
  String get gpsWeak => 'Zwak gps-signaal';

  @override
  String get gpsOk => 'Gps';

  @override
  String get gpsDistance => 'Afstand';

  @override
  String get gpsMovingTime => 'Tijd in beweging';

  @override
  String get gpsPace => 'Tempo';

  @override
  String get gpsAvgPace => 'Gem. tempo';

  @override
  String get gpsSpeed => 'Snelheid';

  @override
  String get gpsAvgSpeed => 'Gem. snelheid';

  @override
  String get gpsClimb => 'Stijging';

  @override
  String gpsMeters(int meters) {
    return '$meters m';
  }

  @override
  String gpsToGo(String distance) {
    return 'nog $distance';
  }

  @override
  String get gpsNotificationTitle => 'Je route wordt opgenomen';

  @override
  String get gpsNotificationText =>
      'Sore Today gebruikt gps voor je activiteit.';

  @override
  String get gpsRoute => 'Route';

  @override
  String get gpsSplits => 'Tussentijden';

  @override
  String gpsSplitKm(int number) {
    return 'Km $number';
  }

  @override
  String gpsSplitMile(int number) {
    return 'Mijl $number';
  }

  @override
  String get gpsRoutesTitle => 'Gps-routes';

  @override
  String gpsRoutesHint(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count routes op deze telefoon',
      one: '1 route op deze telefoon',
      zero: 'Geen routes op deze telefoon',
    );
    return '$_temp0. Alleen afstand, tijd, stijging en tussentijden worden gesynchroniseerd.';
  }

  @override
  String get gpsDeleteRoutes => 'Alle routes verwijderen';

  @override
  String get gpsDeleteRoutesBody =>
      'De kaarten van je activiteiten worden voorgoed van deze telefoon verwijderd. Afstand, tijd, stijging en tussentijden blijven in je geschiedenis.';

  @override
  String get gpsRoutesInBackup => 'Routes in back-ups opnemen';

  @override
  String get gpsRoutesInBackupHint =>
      'Uit: een back-up bevat afstand, tijd, stijging en tussentijden, niet waar je was.';

  @override
  String get heartRateTitle => 'Hartslag';

  @override
  String get heartZonesTitle => 'Hartslagzones';

  @override
  String get heartZonesAutomatic => 'Automatisch';

  @override
  String get heartZonesManual => 'Eigen';

  @override
  String get heartZonesUnknown => 'Nog niet bekend';

  @override
  String get heartZonesUnknownHint =>
      'Koppel Apple Health voor je rusthartslag en voeg je geboortejaar of maximale hartslag toe.';

  @override
  String heartZonesZone2(String range) {
    return 'Zone 2: $range';
  }

  @override
  String heartZoneName(int zone) {
    return 'Zone $zone';
  }

  @override
  String get heartZonesFrom => 'Berekend uit';

  @override
  String get heartZonesBirthYear => 'Geboortejaar';

  @override
  String get heartZonesMax => 'Maximale hartslag';

  @override
  String get heartZonesMaxHint => 'Leeg: geschat uit je leeftijd.';

  @override
  String get heartZonesOwn => 'Je eigen zones';

  @override
  String get heartZonesOwnHint =>
      'De laagste slagen per minuut van zones 2 tot 5, bijv. 133,146,159,172. Leeg: automatisch.';

  @override
  String get heartZoneAlerts => 'Zonemeldingen op Apple Watch';

  @override
  String get heartZoneAlertsHint =>
      'Een tik op je pols na 20 seconden buiten de doelzone van een segment.';

  @override
  String get devicesTitle => 'Apparaten';

  @override
  String get devicesSignalLive => 'Apparaten: live';

  @override
  String get devicesSignalTrouble => 'Apparaten: reageren niet';

  @override
  String get devicesSignalOff => 'Apparaten: niet verbonden';

  @override
  String get devicesWatch => 'Apple Watch';

  @override
  String get devicesWatchUses => 'Je sets en de rusttimer';

  @override
  String get devicesWatchUsesHeart => 'Je sets, de rusttimer en hartslag';

  @override
  String get devicesStrapUses => 'Hartslag';

  @override
  String get devicesStrapUsesWatch => 'Hartslag, ook op je horloge';

  @override
  String get devicesLive => 'Live';

  @override
  String get devicesNotResponding => 'Reageert niet';

  @override
  String get devicesNotRespondingHint =>
      'De horloge-app is gesloten, of het horloge is buiten bereik of niet om je pols. Wat je daar logt, komt binnen zodra het terug is.';

  @override
  String get devicesNotOpen => 'Niet open';

  @override
  String get devicesNotOpenHint =>
      'Open de app op je horloge om deze training daar te volgen.';

  @override
  String get devicesConnecting => 'Verbinden…';

  @override
  String get devicesNoHeartRate => 'Geen hartslag';

  @override
  String get devicesNoHeartRateHint =>
      'Verbonden, maar er komt geen hartslag binnen. Maak de contactvlakken nat en controleer of de band goed aansluit.';

  @override
  String get devicesLost => 'Verbinding verbroken';

  @override
  String get devicesLostHint =>
      'Hij verbindt vanzelf opnieuw. Houd de band om en dicht bij je telefoon.';

  @override
  String devicesBpm(int bpm) {
    return '$bpm bpm';
  }

  @override
  String devicesBattery(int percent) {
    return 'Batterij $percent%';
  }

  @override
  String get devicesOpenOnWatch => 'Openen op horloge';

  @override
  String get devicesOpenAsked =>
      'Het horloge is gevraagd de training te openen.';

  @override
  String get devicesOpenFailed => 'Het horloge was niet bereikbaar.';

  @override
  String get devicesStrapSettings => 'Hartslaginstellingen';

  @override
  String get watchLiveTitle => 'Live van Apple Watch';

  @override
  String get watchLiveWaiting => 'Wachten op Apple Watch…';

  @override
  String get watchLivePause => 'Pauze';

  @override
  String get watchLiveResume => 'Hervatten';

  @override
  String get watchLiveNext => 'Volgend segment';

  @override
  String get watchLiveEnd => 'Stop';

  @override
  String watchLiveZone(int zone) {
    return 'ZONE $zone';
  }

  @override
  String watchLiveLeft(String amount) {
    return 'nog $amount';
  }

  @override
  String watchLiveOf(int segment, int segments) {
    return '$segment van $segments';
  }

  @override
  String get watchLivePaused => 'Gepauzeerd';

  @override
  String get watchLiveEstimate => 'gesch.';

  @override
  String get cardioStatsZones => 'Tijd in hartslagzones';

  @override
  String cardioStatsOnTarget(int percent) {
    return '$percent% van geplande zonetijd op doel';
  }

  @override
  String get heartRateSourceTitle => 'Bron van hartslag';

  @override
  String get heartRateSourceAutomatic => 'Automatisch';

  @override
  String get heartRateSourceWatch => 'Apple Watch';

  @override
  String get heartRateSourceStrap => 'Bluetooth-band';

  @override
  String get heartRateSourceNone => 'Geen';

  @override
  String heartRateUsingStrap(String strap) {
    return 'Gebruikt $strap; Apple Watch als de band af is';
  }

  @override
  String get heartRateUsingWatch =>
      'Gebruikt Apple Watch; een hier gekoppelde band gaat voor';

  @override
  String get heartRateUsingWatchOnly =>
      'Alleen Apple Watch, ook met een band om';

  @override
  String heartRateUsingStrapOnly(String strap) {
    return 'Alleen $strap; geen hartslag als hij af is';
  }

  @override
  String get heartRateNoStrap => 'Koppel hieronder een band';

  @override
  String get heartRateUsingNone => 'Geen hartslag tijdens trainingen';

  @override
  String get strapTitle => 'Bluetooth-band';

  @override
  String get strapForget => 'Vergeten';

  @override
  String get strapFind => 'Band zoeken';

  @override
  String get strapFindHint =>
      'Polar, Garmin, Wahoo of elke standaard hartslagband';

  @override
  String get strapConnected => 'Verbonden';

  @override
  String get strapConnecting => 'Verbinden…';

  @override
  String get strapDisconnected => 'Niet verbonden';

  @override
  String get strapNotUsed => 'Niet in gebruik';

  @override
  String get strapScanFailed =>
      'Bluetooth staat uit of is niet toegestaan voor Sore Today';

  @override
  String get strapSearching => 'Zoeken… doe de band om zodat hij wakker wordt';

  @override
  String get strapTapToPair => 'Tik op je band om hem te koppelen';

  @override
  String strapSignal(int bars) {
    return 'Signaal $bars/4';
  }

  @override
  String get watchConflictTitle => 'Training van Apple Watch';

  @override
  String watchConflictBody(String name) {
    return 'Je horloge startte $name terwijl op deze telefoon een andere training openstond. Beide trainingen houden, of de sets van het horloge in de training zetten die hier openstaat?';
  }

  @override
  String get watchConflictKeepBoth => 'Beide houden';

  @override
  String get watchConflictMerge => 'Samenvoegen';

  @override
  String get cardioChooseActivity => 'Activiteit kiezen';

  @override
  String get cardioChooseActivityLine =>
      'Elke activiteit, met een doel of gewoon gaan';

  @override
  String cardioGroupAtGym(String gym) {
    return 'Bij $gym';
  }

  @override
  String get cardioGroupMachines => 'Machines';

  @override
  String get cardioGroupNoEquipment => 'Geen materiaal nodig';

  @override
  String get cardioGroupElsewhere => 'Niet in deze gym';

  @override
  String get cardioGroupSkipped => 'Niet bij je activiteiten';

  @override
  String get cardioGroupElsewhereLine =>
      'Toch aangeboden, voor als je ergens anders bent';

  @override
  String get cardioGoalTitle => 'Doel';

  @override
  String get cardioGoalNone => 'Geen doel';

  @override
  String get cardioGoalTime => 'Tijd';

  @override
  String get cardioGoalDistance => 'Afstand';

  @override
  String get cardioGoalNoneLine => 'Loopt tot je stopt.';

  @override
  String get cardioGoalCustom => 'Aangepast';

  @override
  String get cardioGoalMinutesField => 'Minuten';

  @override
  String cardioGoalDistanceField(String unit) {
    return 'Afstand ($unit)';
  }

  @override
  String get cardioGoalInvalid => 'Voer een getal boven nul in.';

  @override
  String get cardioGoalStart => 'Start';

  @override
  String get cardioGoalUnmeasuredLine =>
      'Niets meet hier de afstand: stop als je machine hem aangeeft.';

  @override
  String cardioFreeName(String activity, String goal) {
    return '$activity · $goal';
  }

  @override
  String cardioGoalOf(String goal) {
    return 'Doel $goal';
  }

  @override
  String get cardioGoalOpenLive => 'Geen doel: stop wanneer je wilt';

  @override
  String get cardioGoalReached => 'Doel bereikt. Ga door of rond af.';

  @override
  String get cardioGoalElapsed => 'Verstreken';

  @override
  String get cardioTimerFinish => 'Afronden';

  @override
  String get cardioGoalDone =>
      'Sessie klaar. Rond de training af om hem op te slaan.';

  @override
  String get cardioSuggestedToday => 'Voorgesteld voor vandaag';

  @override
  String get cardioActivitiesTitle => 'Activiteit starten';

  @override
  String get cardioActivitiesLine =>
      'Gewoon gaan, een doel stellen of je laten leiden door de app.';

  @override
  String get cardioMoreActivities => 'Meer activiteiten';

  @override
  String get cardioFewerActivities => 'Minder activiteiten';

  @override
  String get cardioWayJustGo => 'Gewoon gaan';

  @override
  String get cardioWayGoal => 'Doel stellen';

  @override
  String get cardioWayGuided => 'Bouwen';

  @override
  String get cardioJustGoLine =>
      'Start nu. De app meet alleen je tijd, afstand en hartslag.';

  @override
  String get cardioJustGoLineNoDistance =>
      'Start nu. De app meet alleen je tijd en hartslag.';

  @override
  String get cardioGoalWayLine =>
      'Toont wat er nog over is. Geen tempo of zone om aan te houden.';

  @override
  String get cardioGuidedShorter => 'Korter';

  @override
  String get cardioGuidedLonger => 'Langer';

  @override
  String get cardioIntentFatBurn => 'Vetverbranding';

  @override
  String get cardioIntentEndurance => 'Uithouding';

  @override
  String get cardioIntentTempo => 'Tempo';

  @override
  String get cardioIntentIntervals => 'Intervallen';

  @override
  String cardioRangeBpm(int low, int high) {
    return '$low–$high bpm';
  }

  @override
  String cardioRangeUpTo(int high) {
    return 'Tot $high bpm';
  }

  @override
  String cardioRangeFrom(int low) {
    return 'Vanaf $low bpm';
  }

  @override
  String get cardioTalkFull => 'Je kunt in hele zinnen praten';

  @override
  String get cardioTalkShort => 'Je kunt in korte zinnen praten';

  @override
  String get cardioTalkFew => 'Maar een paar woorden tegelijk';

  @override
  String get cardioTalkNone => 'Te zwaar om te praten';

  @override
  String get cardioRangeWordsNote =>
      'Zonder hartslagbron of je zones wordt elk bereik beschreven op gevoel.';

  @override
  String cardioGuidedName(String intent, int minutes) {
    return '$intent · $minutes min';
  }

  @override
  String get builderStartFrom => 'Beginnen met';

  @override
  String get builderTemplateCustom => 'Aangepast';

  @override
  String get builderBlocks => 'Blokken';

  @override
  String builderTotal(String time) {
    return 'Totaal $time';
  }

  @override
  String get builderAddBlock => 'Blok toevoegen';

  @override
  String get builderIntervalSet => 'Intervalset';

  @override
  String builderIntervalTitle(int rounds, String work, String rest) {
    return '$rounds × $work / $rest';
  }

  @override
  String get builderWork => 'Werk';

  @override
  String get builderRest => 'Rust';

  @override
  String get builderRounds => 'Rondes';

  @override
  String get builderFewerRounds => 'Minder rondes';

  @override
  String get builderMoreRounds => 'Meer rondes';

  @override
  String get builderRestAfterLast => 'Rust na laatste ronde';

  @override
  String get builderByTime => 'Tijd';

  @override
  String get builderByDistance => 'Afstand';

  @override
  String get builderTarget => 'Doel';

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
  String get builderDone => 'Klaar';

  @override
  String get builderRemoveBlock => 'Blok verwijderen';

  @override
  String builderBlockRemoved(String block) {
    return '$block verwijderd';
  }

  @override
  String get builderReorder => 'Sleep voor volgorde';

  @override
  String get builderEmpty => 'Voeg een blok toe om de sessie te bouwen.';

  @override
  String get builderSaveRoutine => 'Als routine opslaan';

  @override
  String builderRoutineSaved(String name) {
    return '$name opgeslagen in routines';
  }

  @override
  String get builderEditSession => 'Sessie bewerken';

  @override
  String get builderEditTitle => 'Cardiosessie';

  @override
  String get builderReadinessLow =>
      'Je Gereedheid is vandaag laag: Vetverbranding en een kortere sessie zijn gekozen. Elk sjabloon werkt nog steeds.';

  @override
  String get cardioTargetLabel => 'Blijf in';

  @override
  String get cardioTargetIn => 'Binnen bereik';

  @override
  String get cardioTargetBelow => 'Onder bereik: ga harder';

  @override
  String get cardioTargetAbove => 'Boven bereik: doe rustiger';

  @override
  String get cardioTargetNoHeart => 'Nog geen hartslag';

  @override
  String cardioSegmentLeft(String time) {
    return 'nog $time';
  }

  @override
  String get cardioStrokeNotSet => 'Niet ingesteld';

  @override
  String get cardioStrokeTitle => 'Slag';

  @override
  String get cardioStatsActivity => 'Activiteit';

  @override
  String summaryInRange(String intent, int inRange, int total) {
    return '$intent: $inRange van $total min binnen bereik';
  }

  @override
  String get pgGoalEyebrow => 'Je doel';

  @override
  String get pgGoalNone => 'Kies een doel';

  @override
  String get pgGoalNoneHint => 'Voortgang zet voorop wat ervoor telt.';

  @override
  String get pgGoalHintBuildMuscle =>
      'Spieren die groeien en spieren die stilvallen staan voorop.';

  @override
  String get pgGoalHintGetStronger =>
      'Je hoofdlifts en hoe ze bewegen staan voorop.';

  @override
  String get pgGoalHintLoseFat =>
      'Lichaamsgewicht en behouden kracht staan voorop.';

  @override
  String get pgGoalHintGeneralFitness => 'Regelmaat en cardio staan voorop.';

  @override
  String get pgGoalChange => 'Wijzigen';

  @override
  String get pgGoalPick => 'Kiezen';

  @override
  String get pvOverview => 'Overzicht';

  @override
  String get pvHistory => 'Geschiedenis';

  @override
  String get pvFirstTitle => 'Hier zie je je voortgang';

  @override
  String get pvFirstBody =>
      'Na een paar trainingen zie je welke spieren groeien, hoe je belangrijkste lifts bewegen en je sets per week.';

  @override
  String get pvFirstAction => 'Start je eerste training';

  @override
  String get pvNotEnough => 'Nog niet genoeg gegevens';

  @override
  String get pvNotEnoughMuscle =>
      'Een spier verschijnt zodra de lifts ervoor in beide laatste periodes van 4 weken zijn gedaan.';

  @override
  String get pvNotEnoughStrength =>
      'Je belangrijkste lifts verschijnen zodra elk een paar keer is gedaan in beide laatste periodes van 4 weken.';

  @override
  String get pvNotEnoughWeight =>
      'Weeg je in twee weken een paar keer om te zien waar je gewicht heen gaat.';

  @override
  String get pvNotEnoughTraining =>
      'Train nog een paar weken om te vergelijken met de weken ervoor.';

  @override
  String get pvNothingRecent => 'Geen trainingen in 4 weken';

  @override
  String get pvNothingRecentBody =>
      'Start er een en je cijfers gaan vanaf hier verder.';

  @override
  String get pvMuscleGrowing => 'Je groeit';

  @override
  String pvMuscleGrowingBody(int up, int assessed) {
    return 'Meer gewicht of herhalingen bij $up van $assessed spieren.';
  }

  @override
  String get pvMuscleHolding => 'Je houdt stand';

  @override
  String pvMuscleHoldingBody(int up, int assessed) {
    return '$up van $assessed spieren gingen omhoog; de meeste hielden hun cijfers vast.';
  }

  @override
  String get pvMuscleSlipping => 'Sommige spieren zakten terug';

  @override
  String pvMuscleSlippingBody(int down, int assessed) {
    return '$down van $assessed spieren gingen omlaag. Kracht toont welke en waarom.';
  }

  @override
  String get pvStrengthUp => 'Je wordt sterker';

  @override
  String pvStrengthUpBody(String change) {
    return 'Je belangrijkste lifts gingen $change omhoog t.o.v. de 4 weken ervoor.';
  }

  @override
  String get pvStrengthHolding => 'Je kracht houdt stand';

  @override
  String pvStrengthHoldingBody(String change) {
    return 'Je belangrijkste lifts bewogen $change, binnen een normale dagschommeling.';
  }

  @override
  String get pvStrengthDown => 'Je lifts gingen omlaag';

  @override
  String pvStrengthDownBody(String change) {
    return 'Je belangrijkste lifts veranderden $change t.o.v. de 4 weken ervoor.';
  }

  @override
  String get pvLosingKept => 'Je valt af en houdt je kracht';

  @override
  String pvLosingKeptBody(String rate) {
    return '$rate per week, en je belangrijkste lifts hielden stand.';
  }

  @override
  String get pvLosingSlipping => 'Je valt af, maar je lifts zakken';

  @override
  String pvLosingSlippingBody(String rate) {
    return '$rate per week, maar je belangrijkste lifts gingen omlaag.';
  }

  @override
  String get pvLosing => 'Je valt af';

  @override
  String pvLosingBody(String rate) {
    return '$rate per week. Je belangrijkste lifts verschijnen hier zodra er een paar zijn.';
  }

  @override
  String get pvWeightHolding => 'Je gewicht blijft gelijk';

  @override
  String get pvWeightGoingUp => 'Je gewicht gaat omhoog';

  @override
  String pvWeightRateBody(String rate) {
    return '$rate per week over de laatste 4 weken.';
  }

  @override
  String get pvTrainingMore => 'Je traint vaker';

  @override
  String get pvTrainingSteady => 'Je traint regelmatig';

  @override
  String get pvTrainingLess => 'Je traint minder vaak';

  @override
  String get pvTrainingBody =>
      'Trainingsdagen van de laatste 4 weken t.o.v. de 4 ervoor.';

  @override
  String pvFigWorkouts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'trainingen',
      one: 'training',
    );
    return '$_temp0';
  }

  @override
  String get pvFigHardSets => 'zware sets';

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
  String get pvFigBodyWeight => 'lichaamsgewicht';

  @override
  String get pvFigPerWeek => 'per week';

  @override
  String get pvWeeklyTitle => 'Trainingsdagen per week';

  @override
  String get pvWeeklySub => 'Laatste 8 weken';

  @override
  String pvWeeklyStreak(int count) {
    return 'Laatste 8 weken · $count weken op rij';
  }

  @override
  String get pvStrength => 'Kracht';

  @override
  String pvMusclesUp(int up, int assessed) {
    return '$up van $assessed spieren omhoog';
  }

  @override
  String pvBestGain(String muscle, String change) {
    return 'Grootste winst: $muscle $change';
  }

  @override
  String pvMuscleWentDown(String muscle, String change) {
    return '$muscle ging omlaag: $change.';
  }

  @override
  String get pvStrengthWindow => 'Laatste 4 weken t.o.v. de 4 ervoor';

  @override
  String get pvBody => 'Lichaam';

  @override
  String get pvNoWeighIns => 'Nog geen wegingen';

  @override
  String get pvNoWeighInsSub => 'Log je gewicht om de trend te zien';

  @override
  String get pvLogWeight => 'Gewicht loggen';

  @override
  String pvRateAWeek(String rate) {
    return '$rate per week';
  }

  @override
  String get pvRateUnknown => 'Nog een paar wegingen en je ziet de trend';

  @override
  String get pvCardio => 'Cardio';

  @override
  String pvCardioMinutes(int minutes) {
    return '$minutes min deze week';
  }

  @override
  String get pvCardioNone => 'Geen cardio deze week';

  @override
  String get pvCardioSub => 'Minuten per week, laatste 8 weken';

  @override
  String get pvMore => 'Meer';

  @override
  String get pvRecovery => 'Herstel';

  @override
  String get pvRecoverySub => 'Hoe uitgerust elke spier is';

  @override
  String get pvRecords => 'Records';

  @override
  String pvRecordsSub(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count in de laatste 4 weken',
      one: '1 in de laatste 4 weken',
      zero: 'Geen in de laatste 4 weken',
    );
    return '$_temp0';
  }

  @override
  String get pvRecordsEmpty =>
      'Nog geen records. Ze verschijnen hier als een set je beste verslaat.';

  @override
  String get recSearchHint => 'Oefeningen zoeken';

  @override
  String get recLifts => 'Lifts';

  @override
  String get recCardio => 'Cardio';

  @override
  String recNoMatch(String query) {
    return 'Geen records gevonden voor “$query”.';
  }

  @override
  String get pvExercises => 'Oefeningen';

  @override
  String get pvExercisesSub => 'Elke lift en zijn geschiedenis';

  @override
  String get pvRange4w => '4 weken';

  @override
  String get pvRange3m => '3 maanden';

  @override
  String get pvRange1y => '1 jaar';

  @override
  String pvRangeWindow(String range) {
    return '$range t.o.v. de $range ervoor';
  }

  @override
  String pvLiftsSubRange(String window) {
    return 'Geschatte 1RM, beste van $window';
  }

  @override
  String get pgWindow => 'Laatste 4 weken t.o.v. de 4 ervoor';

  @override
  String get pgLastFourWeeks => 'Laatste 4 weken';

  @override
  String get pgMuscleTitle => 'Spiervoortgang';

  @override
  String get pgMuscleEmpty =>
      'Train een paar weken dezelfde oefeningen om te zien welke spieren vooruitgaan en welke stilvallen.';

  @override
  String get pgMuscleGroupAttention => 'Vraagt aandacht';

  @override
  String get pgMuscleGroupProgressing => 'Gaat vooruit';

  @override
  String get pgMuscleGroupHolding => 'Houdt stand';

  @override
  String get pgMuscleGroupNoData => 'Nog niet genoeg gegevens';

  @override
  String get pgStatusProgressing => 'Gaat vooruit';

  @override
  String get pgStatusHolding => 'Houdt stand';

  @override
  String get pgStatusStagnating => 'Staat stil';

  @override
  String get pgStatusDeclining => 'Gaat achteruit';

  @override
  String get pgStatusNoData => 'Niet genoeg gegevens';

  @override
  String pgReasonLift(String exercise, String before, String after) {
    return '$exercise: $before → $after';
  }

  @override
  String pgReasonStagnating(String sets) {
    return 'Zelfde cijfers bij $sets sets per week';
  }

  @override
  String pgReasonLessWork(String before, String after) {
    return 'Kracht behouden met minder sets ($before → $after per week)';
  }

  @override
  String pgReasonMixed(String up, String down) {
    return '$up omhoog, $down omlaag';
  }

  @override
  String get pgReasonNotRecently => 'Niet getraind in de laatste 4 weken';

  @override
  String get pgReasonTooFew =>
      'Te weinig trainingen met dezelfde oefening om te vergelijken';

  @override
  String get pgReasonNoLoads => 'Geen gewichten gelogd om te vergelijken';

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
      'Beste set van elke oefening, eerder → recent';

  @override
  String pgMuscleSheetSets(String before, String after) {
    return 'Sets per week: $before → $after';
  }

  @override
  String get pgMuscleSheetNote =>
      'Vergeleken op geschatte 1RM; herhalingen in reserve tellen mee waar ze bij elke set zijn gelogd. Warming-ups, deload- en introweken en oefeningen die maar in een van de twee periodes zijn gedaan, tellen niet mee.';

  @override
  String get pgVolumeTitle => 'Sets per week per spier';

  @override
  String get pgVolumeSub =>
      'Laatste 4 weken · gearceerd: de 10–20 sets waar veel sporters op mikken';

  @override
  String get pgVolumeEmpty => 'Nog geen sets in de laatste 4 weken.';

  @override
  String get pgLiftsTitle => 'Belangrijkste lifts';

  @override
  String get pgLiftsSub =>
      'Geschatte 1RM, beste van de laatste 4 weken t.o.v. de 4 ervoor';

  @override
  String get pgLiftsEmpty =>
      'Doe een paar weken dezelfde lifts om te zien hoe ze bewegen.';

  @override
  String get pgKeptTitle => 'Kracht';

  @override
  String pgKeptYes(String change) {
    return 'Je belangrijkste lifts hielden stand ($change)';
  }

  @override
  String pgKeptNo(String change) {
    return 'Je belangrijkste lifts zakten ($change)';
  }

  @override
  String get pgKeptEmpty =>
      'Log een paar weken dezelfde lifts om te zien of je kracht standhoudt.';

  @override
  String get pgWeightTitle => 'Trend van lichaamsgewicht';

  @override
  String pgWeightRate(String amount) {
    return '$amount per week';
  }

  @override
  String pgWeightBasis(int count, int days) {
    return '$count wegingen in $days dagen';
  }

  @override
  String pgWeightGoalWeeks(String goal, String left, int weeks) {
    return 'Doel $goal · nog $left · ongeveer $weeks weken in dit tempo';
  }

  @override
  String pgWeightGoalAway(String goal, String left) {
    return 'Doel $goal · nog $left · je beweegt ervan weg';
  }

  @override
  String get pgWeightGoalNone =>
      'Stel een streefgewicht in om te zien hoe ver je bent.';

  @override
  String get pgWeightEmpty =>
      'Weeg je minstens 3 keer in 10 dagen om je tempo te zien.';

  @override
  String get pgFatTitle => 'Lichaamsvet';

  @override
  String pgFatValue(String percent) {
    return '$percent%';
  }

  @override
  String pgFatChange(String change, String day) {
    return '$change punten sinds $day';
  }

  @override
  String get pgFatOne => 'Tot nu toe één meting';

  @override
  String get pgLastThreeMonths => 'Laatste 3 maanden';

  @override
  String pgWeightNoneRecent(String weight, String day) {
    return 'Geen weging in de laatste 4 weken. Laatste: $weight, $day.';
  }

  @override
  String get pgFatOneRecent => 'Eén waarde in de laatste 3 maanden';

  @override
  String pgFatNoneRecent(String day) {
    return 'Laatste $day; geen in de laatste 3 maanden';
  }

  @override
  String get pgFatEmpty =>
      'Voeg een meting van je lichaamsvet toe, of haal hem uit Apple Health, om het hier te volgen.';

  @override
  String get cardioLiveHeartRate => 'Hartslag';

  @override
  String get cardioLiveBpm => 'BPM';

  @override
  String get cardioLiveTimeInZone => 'Tijd in zone';

  @override
  String get cardioLiveAverage => 'Gemiddelde hartslag';

  @override
  String get cardioLiveElapsed => 'Verstreken';

  @override
  String get cardioLiveFinish => 'Afronden';

  @override
  String get cardioLiveOpen => 'Liveweergave';

  @override
  String get cardioLiveMore => 'Afstand, tempo en segmenten';

  @override
  String get cardioLiveNoHeart => 'Wachten op hartslag';

  @override
  String cardioLiveSource(String source) {
    return 'Hartslag van $source';
  }

  @override
  String get cardioLiveZonesAssumed =>
      'Zones uit een geschatte maximale hartslag. Stel je eigen zones in bij Instellingen.';

  @override
  String get cardioLiveDistance => 'Afstand';

  @override
  String get cardioLivePace => 'Tempo';

  @override
  String get cardioLiveSegment => 'Segment';

  @override
  String get cardioLiveTarget => 'Doel';

  @override
  String get cardioLiveNotStarted => 'Start de sessie om hem live te zien.';

  @override
  String cardioLiveZoneRange(int low, int high) {
    return '$low–$high bpm';
  }

  @override
  String get wpTitle => 'Je week';

  @override
  String get wpOpen => 'Je week bekijken';

  @override
  String get wpWelcomeTitle => 'Eén plan voor je hele week';

  @override
  String get wpWelcomeBody =>
      'Krachttraining, cardio en rustdagen zo verdeeld dat zware sessies niet botsen en elke spier tijd krijgt om te herstellen.';

  @override
  String get wpWelcomeStrength =>
      'Krachttraining uit je programma, je routines of Slimme trainingen';

  @override
  String get wpWelcomeCardio =>
      'Cardio die bij je doel past, vooral rustig in zone 2';

  @override
  String get wpWelcomeRest => 'Rustdagen waar je lichaam ze nodig heeft';

  @override
  String get wpWelcomeStart => 'Mijn week plannen';

  @override
  String get wpSetupTitle => 'Stel je week in';

  @override
  String get wpSetupGoal => 'Waar train je voor?';

  @override
  String get wpSetupDays => 'Krachtdagen per week';

  @override
  String get wpSetupRest => 'Minstens één rustdag houden';

  @override
  String get wpSetupRestHint =>
      'Zet dit alleen uit als je elke dag wilt trainen.';

  @override
  String get wpSetupDone => 'Mijn week tonen';

  @override
  String get wpProposalNote =>
      'Hier is een plan voor de rest van deze week. Bekijk het en gebruik het dan. Je kunt elke dag later wijzigen.';

  @override
  String get wpAccept => 'Dit plan gebruiken';

  @override
  String get wpRegenerate => 'De rest opnieuw plannen';

  @override
  String get wpRegenerated => 'Rest van de week opnieuw gepland';

  @override
  String get wpSettings => 'Planner-instellingen';

  @override
  String get wpRestDay => 'Rustdag';

  @override
  String wpSmartTitle(String focus) {
    return 'Slimme training · $focus';
  }

  @override
  String get wpSmartAny => 'Slimme training';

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
  String get wpStatusDone => 'Klaar';

  @override
  String get wpStatusMissed => 'Gemist';

  @override
  String get wpTotalsTitle => 'Deze week';

  @override
  String get wpTotalsSessions => 'Sessies';

  @override
  String get wpTotalsSets => 'Krachtsets';

  @override
  String get wpTotalsCardio => 'Cardio';

  @override
  String get wpTotalsZones => 'Tijd in zones';

  @override
  String wpSetsDone(int sets) {
    return '$sets gedaan';
  }

  @override
  String wpMinutesOf(int done, int planned) {
    return '$done van $planned min';
  }

  @override
  String wpZone2Planned(int minutes) {
    return '$minutes min zone 2 gepland';
  }

  @override
  String wpZonesDone(int z1, int z2, int z3, int z4, int z5) {
    return 'Z1 $z1 · Z2 $z2 · Z3 $z3 · Z4 $z4 · Z5 $z5 min';
  }

  @override
  String get wpStart => 'Start';

  @override
  String get wpMove => 'Naar een andere dag';

  @override
  String get wpSwap => 'Ruilen met een andere dag';

  @override
  String get wpRemove => 'Uit het plan halen';

  @override
  String get wpAddStrength => 'Krachttraining toevoegen';

  @override
  String get wpAddCardio => 'Rustige cardio toevoegen';

  @override
  String get wpMoveTitle => 'Verplaatsen naar';

  @override
  String get wpSwapTitle => 'Ruilen met';

  @override
  String get wpRemoved => 'Uit het plan gehaald';

  @override
  String get wpNothing => 'Niets gepland';

  @override
  String wpDidThis(String what) {
    return 'Je trainde: $what';
  }

  @override
  String get wpDidLifting => 'krachttraining';

  @override
  String wpDidCardio(int minutes) {
    return '$minutes min cardio';
  }

  @override
  String get wpTodayTitle => 'Plan van vandaag';

  @override
  String get wpTodayRest => 'Vandaag rustdag. Herstel hoort bij training.';

  @override
  String get wpInviteTitle => 'Plan je hele week';

  @override
  String get wpInviteBody =>
      'Kracht, cardio en rust in één overzicht, gemaakt voor je doel.';

  @override
  String get wpEasyWeek => 'Rustige week van je programma';

  @override
  String get wpReasonProgramSchedule => 'Je programma traint op deze dag.';

  @override
  String get wpReasonProgramNext =>
      'Volgende dag van je programma, met ruimte na de vorige.';

  @override
  String get wpReasonRoutinePlan =>
      'Je weekplan heeft deze routine op deze dag.';

  @override
  String get wpReasonSplitRotation =>
      'Volgende dag van je split, niet vlak na dezelfde spieren.';

  @override
  String get wpReasonEasyWeek =>
      'Een rustige week van je programma: houd het licht.';

  @override
  String get wpReasonZone2Base =>
      'Rustige zone 2 bouwt de basis die je doel nodig heeft.';

  @override
  String get wpReasonZone2Support =>
      'Kort en rustig: helpt je herstel zonder ten koste te gaan van je krachttraining.';

  @override
  String get wpReasonHardSession =>
      'Je zware sessie, uit de buurt van beendagen.';

  @override
  String get wpReasonLongSession =>
      'De lange rustige sessie van de week, op een dag zonder krachttraining.';

  @override
  String get wpReasonRestAfterHard => 'Rust na een zware dag.';

  @override
  String get wpReasonRestBeforeHard => 'Rust zodat je morgen fris bent.';

  @override
  String get wpReasonRestDay => 'Rust: herstel hoort bij training.';

  @override
  String get wpReasonAdded => 'Door jou toegevoegd.';

  @override
  String get tsTodayEyebrow => 'Vandaag';

  @override
  String get tsDoneTitle => 'Klaar voor vandaag';

  @override
  String get tsInProgressTitle => 'Training bezig';

  @override
  String get tsPartlyTitle => 'Een deel van vandaag is gedaan';

  @override
  String get tsPlannedTitle => 'Gepland voor vandaag';

  @override
  String get tsRestTitle => 'Vandaag rustdag';

  @override
  String get tsRestBody => 'Herstel hoort bij training.';

  @override
  String get tsNothingTitle => 'Vandaag niets gepland';

  @override
  String get tsNothingBody => 'Train als je zin hebt, of doe rustig aan.';

  @override
  String get tsStillPlanned => 'Nog gepland vandaag';

  @override
  String tsMinutes(String title, int minutes) {
    return '$title · $minutes min';
  }

  @override
  String get tsSummary => 'Samenvatting';

  @override
  String get tsContinue => 'Verder';

  @override
  String get tsStart => 'Start';

  @override
  String tsMissedYesterday(String what) {
    return 'Gisteren gemist: $what';
  }

  @override
  String get tsUpNext => 'Hierna';

  @override
  String tsUpNextWhen(String when) {
    return 'Hierna · $when';
  }

  @override
  String tsTomorrow(String weekday) {
    return 'Morgen · $weekday';
  }

  @override
  String tsInDays(String weekday, int days) {
    return '$weekday · over $days dagen';
  }

  @override
  String get tsInSequence => 'Volgende in je programma';

  @override
  String tsRestFirst(String when) {
    return '$when: rustdag';
  }

  @override
  String get tsNotToday =>
      'Niet voor vandaag. Je kunt eerder beginnen als je wilt.';

  @override
  String get tsStartEarly => 'Eerder starten';

  @override
  String get tsKindStrength => 'Kracht';

  @override
  String get tsKindCardio => 'Cardio';

  @override
  String get tsKindRest => 'Rust';

  @override
  String tsSpot(String unit, int week, int day, String name) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'Cyclus',
      'other': 'Week',
    });
    return '$_temp0 $week · Dag $day · $name';
  }

  @override
  String tsSpotNoWeek(int day, String name) {
    return 'Dag $day · $name';
  }

  @override
  String tsSpotNoName(String unit, int week, int day) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'Cyclus',
      'other': 'Week',
    });
    return '$_temp0 $week · Dag $day';
  }

  @override
  String tsSpotDayOnly(int day) {
    return 'Dag $day';
  }

  @override
  String get tsWorkout => 'Training';

  @override
  String get wpReasonYourPlan =>
      'Je eigen plan. De rest van de week wordt eromheen gepland.';

  @override
  String get wpStatusSkipped => 'Overgeslagen';

  @override
  String get paAdd => 'Activiteit plannen';

  @override
  String get paEditTitle => 'Je plan bewerken';

  @override
  String get paWhat => 'Wat';

  @override
  String get paWhen => 'Wanneer';

  @override
  String get paToday => 'Vandaag';

  @override
  String get paTomorrow => 'Morgen';

  @override
  String get paMore => 'Meer activiteiten';

  @override
  String get paMoreTitle => 'Meer activiteiten';

  @override
  String get paMoreCardio => 'Cardio';

  @override
  String get paMoreOther => 'Overig';

  @override
  String get paWhenTitle => 'Kies een dag';

  @override
  String get paChange => 'Wijzigen';

  @override
  String paDayRelative(String relative, String day) {
    return '$relative · $day';
  }

  @override
  String get paDistance => 'Afstand (km)';

  @override
  String get paDuration => 'Duur (min)';

  @override
  String paByItsBlocks(int minutes) {
    return '$minutes min, volgens de blokken';
  }

  @override
  String get paRemoveBlocks => 'De blokken verwijderen';

  @override
  String get paHowHard => 'Hoe zwaar';

  @override
  String get paEasy => 'Rustig';

  @override
  String get paModerate => 'Matig';

  @override
  String get paHard => 'Zwaar';

  @override
  String get paName => 'Naam (optioneel)';

  @override
  String get paSave => 'Opslaan';

  @override
  String get paRemove => 'Verwijderen';

  @override
  String get paTypeRun => 'Hardlopen';

  @override
  String get paTypeRide => 'Fietsen';

  @override
  String get paTypeSwim => 'Zwemmen';

  @override
  String get paTypeHike => 'Hiken';

  @override
  String get paTypeSport => 'Sport';

  @override
  String get paTypeStrength => 'Krachttraining';

  @override
  String get paTypeHardDay => 'Andere zware dag';

  @override
  String get paTypeRest => 'Rustdag';

  @override
  String paKm(String what, String km) {
    return '$what · $km km';
  }

  @override
  String paMin(String what, int minutes) {
    return '$what · $minutes min';
  }

  @override
  String get paDone => 'Klaar';

  @override
  String get paSkip => 'Overslaan';

  @override
  String get paEdit => 'Bewerken';

  @override
  String get paNotYet => 'Nog niet';

  @override
  String paLine(String effort, int minutes) {
    return '$effort · $minutes min';
  }

  @override
  String wpForecast(String legs, String upper) {
    return 'Benen $legs · Bovenlichaam $upper';
  }

  @override
  String get wpBandFresh => 'uitgerust';

  @override
  String get wpBandRecovering => 'herstelt';

  @override
  String get wpBandTired => 'moe';

  @override
  String get ppTitle => 'Een voorstel voor je programma';

  @override
  String ppSwap(
    String day,
    String title,
    String otherDay,
    String otherTitle,
    String what,
  ) {
    return 'Ruil $day $title met $otherDay $otherTitle: zo blijven de 48 uur vóór $what vrij.';
  }

  @override
  String ppMove(String day, String title, String otherDay, String what) {
    return 'Verplaats $day $title naar $otherDay: zo blijven de 48 uur vóór $what vrij.';
  }

  @override
  String ppMilderLegs(String day, String title, String what, String when) {
    return 'Lichtere $day $title: één set minder bij elke beenoefening, en elke set stopt een herhaling verder van falen. $what is $when.';
  }

  @override
  String ppMilderUpper(String day, String title, String what, String when) {
    return 'Lichtere $day $title: één set minder bij elke rug- en schouderoefening, en elke set stopt een herhaling verder van falen. $what is $when.';
  }

  @override
  String ppTaper(
    String day,
    String title,
    int percent,
    String what,
    String when,
  ) {
    return 'Lichtere $day $title vóór je wedstrijd: $percent% minder sets, zelfde gewichten. $what is $when.';
  }

  @override
  String get ppWhenToday => 'vandaag';

  @override
  String get ppWhenTomorrow => 'morgen';

  @override
  String ppWhenOn(String weekday) {
    return '$weekday';
  }

  @override
  String ppWhenIn(int days) {
    return 'over $days dagen';
  }

  @override
  String get ppAccept => 'Accepteren';

  @override
  String get ppDecline => 'Nee, bedankt';

  @override
  String get ppAccepted =>
      'Voorstel toegepast. Je programma houdt zijn eigen schema.';

  @override
  String get noticeUndo => 'Ongedaan maken';

  @override
  String get noticeDismiss => 'Sluiten';

  @override
  String smTaper(String what, String when) {
    return 'Minder sets vóór je wedstrijd: $what $when';
  }

  @override
  String get paMatters => 'Is het belangrijk?';

  @override
  String get paImportanceRoutine => 'Routine';

  @override
  String get paImportanceKey => 'Belangrijk';

  @override
  String get paImportanceRace => 'Wedstrijd';

  @override
  String get paImportanceRoutineHint =>
      'Deel van je week: het plan schuift er alleen een beetje omheen.';

  @override
  String get paImportanceKeyHint =>
      'De 48 uur ervoor blijven vrij van zwaar werk voor wat het belast.';

  @override
  String get paImportanceRaceHint =>
      'Zoals een belangrijke, en je krachttraining wordt lichter in de twee weken ervoor.';

  @override
  String paRepeat(String weekday) {
    return 'Elke $weekday';
  }

  @override
  String paChangeSeries(String weekday) {
    return 'Elke $weekday wijzigen';
  }

  @override
  String get paRemoveOnce => 'Alleen deze verwijderen';

  @override
  String get paRemoveSeries => 'Deze en alle volgende verwijderen';

  @override
  String get paHowOften => 'Hoe vaak';

  @override
  String get paOnce => 'Alleen deze dag';

  @override
  String get paThisOne => 'Alleen deze';

  @override
  String get paLifting => 'Training';

  @override
  String get paLiftingFree => 'Vrije training';

  @override
  String get paLiftingSmart => 'Slimme training';

  @override
  String get paLiftingTitle => 'Welke training';

  @override
  String get paLiftingRoutines => 'Je routines';

  @override
  String get wpPlanDay => 'Deze dag plannen';

  @override
  String wpPlanOn(String day) {
    return '$day plannen';
  }

  @override
  String wpDayOver(String weekday) {
    return 'Deze dag is voorbij. Plan de volgende $weekday, eenmalig of elke week.';
  }

  @override
  String get wpWeekThis => 'Deze week';

  @override
  String get wpWeekNext => 'Volgende week';

  @override
  String get wpWeekLast => 'Vorige week';

  @override
  String wpWeekRange(String from, String to) {
    return '$from – $to';
  }

  @override
  String get wpWeekPrevious => 'Vorige week';

  @override
  String get wpWeekFollowing => 'Week erna';

  @override
  String get wpBackToThisWeek => 'Terug naar deze week';

  @override
  String get paWeekly => 'Wekelijks';

  @override
  String paImportanceLine(String importance, String rest) {
    return '$importance · $rest';
  }

  @override
  String get smAheadTitle => 'Binnenkort';

  @override
  String get smAheadNone => 'De komende drie dagen is er niets gepland.';

  @override
  String get smAheadUsed => 'De training van vandaag houdt hier rekening mee.';

  @override
  String smReadinessHold(int score) {
    return 'Gereedheid $score: zelfde gewichten als vorige keer';
  }

  @override
  String smReadinessLighter(int score) {
    return 'Gereedheid $score: minder sets, geen extra gewicht';
  }

  @override
  String smReadinessLighterCardio(int score) {
    return 'Gereedheid $score: minder sets, geen extra gewicht, rustige cardio';
  }

  @override
  String get smReadinessHoldPlain => 'Zelfde gewichten als vorige keer';

  @override
  String get smReadinessLighterPlain => 'Minder sets, geen extra gewicht';

  @override
  String get smReadinessLighterCardioPlain =>
      'Minder sets, geen extra gewicht, rustige cardio';

  @override
  String get smReadinessHoldWhy =>
      'Gewichten behouden, jouw antwoord voor vandaag';

  @override
  String get smReadinessLighterWhy =>
      'Vandaag lichter, jouw antwoord voor vandaag';

  @override
  String smWas(String value) {
    return '(was $value)';
  }

  @override
  String smNamesAnd(String first, String last) {
    return '$first en $last';
  }

  @override
  String smHeldNote(String names) {
    return 'Gewichten: de progressie vroeg meer bij $names; vandaag blijven de gewichten van vorige keer.';
  }

  @override
  String smLighterLegs(String what, String when) {
    return 'Lichter voor de benen: $what $when';
  }

  @override
  String smLighterUpper(String what, String when) {
    return 'Lichter voor het bovenlichaam: $what $when';
  }

  @override
  String smEasyCardio(String what, String when) {
    return 'Cardio blijft rustig: $what $when';
  }

  @override
  String smHarder(String when) {
    return 'Vandaag iets meer: rustdag $when';
  }

  @override
  String get smWhenTomorrow => 'morgen';

  @override
  String smWhenOn(String weekday) {
    return '$weekday';
  }

  @override
  String get smPlanAsUsual => 'Plannen zoals gewoonlijk';

  @override
  String get smFollowPlans => 'Houd rekening met mijn plannen';

  @override
  String get dtToday => 'Vandaag';

  @override
  String dtNextLifting(String what, String when) {
    return 'Hierna: $what · $when';
  }

  @override
  String get dtTrainAgain => 'Vandaag nog eens trainen';

  @override
  String get dtAgainTitle => 'Tweede training vandaag';

  @override
  String get dtAgainBody =>
      'Spieren die je vandaag al trainde, maken plaats voor de andere, tenzij je ze kiest.';

  @override
  String dtBackToNext(String when) {
    return 'Plan het liever voor $when';
  }

  @override
  String dtSessionLine(String name, int minutes) {
    return '$name · $minutes min';
  }

  @override
  String get dtInProgressBody => 'Rond hem af voordat je een nieuwe start.';

  @override
  String dtDoneLine(String what) {
    return '$what vandaag';
  }

  @override
  String dtDoneLineFrom(String what, String store) {
    return '$what vandaag, uit $store';
  }

  @override
  String dtNextCardio(String when) {
    return 'Volgende cardio · $when';
  }

  @override
  String get dtEasyOnly =>
      'Alleen rustige opties: de sessie van vandaag was zwaar of lang.';

  @override
  String get smWhenToday => 'vandaag';

  @override
  String smNoCardioBlock(String what, String when) {
    return 'Geen cardioblok: $what $when';
  }

  @override
  String get cardioWhyEasyAfterToday =>
      'Rustig, na een zware of lange sessie eerder vandaag.';

  @override
  String get cardioWhyEasyForReadiness =>
      'Rustig, omdat je Gereedheid vandaag laag is.';

  @override
  String get daTodayInline => 'vandaag';

  @override
  String daTomorrowInline(String weekday) {
    return 'morgen · $weekday';
  }

  @override
  String get daWhyNoLifting =>
      'Voor vandaag: je hebt vandaag nog geen krachttraining gedaan.';

  @override
  String get daWhyNoCardio => 'Voor vandaag: vandaag nog geen cardio.';

  @override
  String get daWhyPlanned => 'Voor vandaag: het staat in het plan van vandaag.';

  @override
  String get daWhyWeekNeeds =>
      'Voor vandaag: anders past de cardio van deze week niet in de dagen die over zijn.';

  @override
  String daWhyLifted(String when, String what) {
    return 'Voor $when: je trainde vandaag al $what.';
  }

  @override
  String daWhyLiftedNoCardio(String when, String what) {
    return 'Voor $when: je trainde vandaag $what en er staat vandaag geen cardio gepland.';
  }

  @override
  String daWhyCardioDone(String when, String what) {
    return 'Voor $when: $what van vandaag dekt de cardio van vandaag al.';
  }

  @override
  String daWhyCardioDoneFrom(String when, String what, String store) {
    return 'Voor $when: $what van vandaag uit $store dekt de cardio van vandaag al.';
  }

  @override
  String daWhyCardioCounts(String when, String what) {
    return 'Voor $when: $what van vandaag telt al als training van vandaag.';
  }

  @override
  String daWhyCardioCountsFrom(String when, String what, String store) {
    return 'Voor $when: $what van vandaag uit $store telt al als training van vandaag.';
  }

  @override
  String get daWhyInProgress =>
      'Er is een training bezig. Rond hem af voordat je een nieuwe start.';

  @override
  String daBasis(String parts) {
    return 'Op basis van $parts.';
  }

  @override
  String daJoin2(String a, String b) {
    return '$a en $b';
  }

  @override
  String daJoin3(String a, String b, String c) {
    return '$a, $b en $c';
  }

  @override
  String get daPartToday => 'wat je vandaag trainde';

  @override
  String daPartTodayHealth(String store) {
    return 'wat je vandaag trainde (inclusief $store)';
  }

  @override
  String get daPartRecovery => 'je herstel';

  @override
  String get daPartWeekPlan => 'je weekplan';

  @override
  String get daPartCardioGoal => 'je wekelijkse cardiodoel';

  @override
  String get daChangeWeekPlan => 'Weekplan';

  @override
  String get daChangeProfile => 'Trainingsprofiel';

  @override
  String get daChangeCardio => 'Cardio-instellingen';

  @override
  String get daAddCardio => 'Vandaag cardio toevoegen';

  @override
  String daSeeWorkout(String when) {
    return 'Bekijk de training voor $when';
  }

  @override
  String daSeeSession(String when) {
    return 'Bekijk de sessie voor $when';
  }

  @override
  String get daHideNext => 'Verbergen';

  @override
  String get daCaptionToday => 'Voor vandaag';

  @override
  String get daCaptionDone => 'Vandaag gedaan';

  @override
  String get daCaptionInProgress => 'Bezig';

  @override
  String get anTitle => 'Plancheck';

  @override
  String get anOpen => 'Volledige check bekijken';

  @override
  String anCountOnTarget(int count) {
    return '$count op doel';
  }

  @override
  String anCountWorthALook(int count) {
    return '$count het bekijken waard';
  }

  @override
  String anCountHoldingBack(int count) {
    return '$count remt je af';
  }

  @override
  String get anAllOnTarget => 'Elke check is op doel.';

  @override
  String anCheckedFor(String goal, String level) {
    return 'Gecheckt voor $goal · $level';
  }

  @override
  String get anChangeProfile => 'Doel wijzigen';

  @override
  String get anEmpty =>
      'Voeg oefeningen toe om te zien hoe dit plan ervoor staat.';

  @override
  String get anSessionNote =>
      'Dit is één training. Wekelijkse checks hebben een hele week nodig: zet de routine in je weekplan of een programma om ze te zien.';

  @override
  String get anStatusOnTarget => 'Op doel';

  @override
  String get anStatusWorthALook => 'Het bekijken waard';

  @override
  String get anStatusHoldingBack => 'Remt je af';

  @override
  String get anGuideline => 'Richtlijn';

  @override
  String get anGuidelineNote =>
      'Een richtlijn, geen cijfer: onderzoek geeft hiervoor geen vaste norm.';

  @override
  String anInWeeks(String weeks) {
    return 'In weken $weeks';
  }

  @override
  String anInWeek(String week) {
    return 'In week $week';
  }

  @override
  String get anInEveryWeek => 'In elke week';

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
      other: '$value dagen',
      one: '$value dag',
    );
    return '$_temp0';
  }

  @override
  String anMinutes(String minutes) {
    return '$minutes min';
  }

  @override
  String anNotClassified(String names) {
    return 'Nog niet ingedeeld op beweging: $names. Ze tellen mee voor spieren, niet voor patronen of balans.';
  }

  @override
  String get anCheckKeyLift => 'Hoofdlifts';

  @override
  String get anCheckMuscleVolume => 'Sets per week';

  @override
  String get anCheckMuscleFrequency => 'Trainingsdagen per spier';

  @override
  String get anCheckMovementPatterns => 'Bewegingspatronen';

  @override
  String get anCheckPushPull => 'Push en pull';

  @override
  String get anCheckQuadHinge => 'Benen: knieën en heupen';

  @override
  String get anCheckRepRange => 'Herhalingsbereiken';

  @override
  String get anCheckBackToBack => 'Dagen achter elkaar';

  @override
  String get anCheckSessionMuscle => 'Sets per spier per training';

  @override
  String get anCheckSessionWorkload => 'Omvang van training';

  @override
  String get anCheckSessionTime => 'Trainingstijd';

  @override
  String get anCheckProgression => 'Progressie';

  @override
  String get anCheckDeload => 'Lichtere weken';

  @override
  String get anCheckEffort => 'Intensiteitsdoelen';

  @override
  String get anSectionFindings => 'Waar je naar kunt kijken';

  @override
  String get anSectionOnTarget => 'Op doel';

  @override
  String get anSectionWeeks => 'Weken';

  @override
  String get anWeeksHint =>
      'Sets per week in elke week. Tik op een week om hem te checken.';

  @override
  String anWeekShort(String week) {
    return 'W$week';
  }

  @override
  String get anWeekLighter => 'Lichter';

  @override
  String anShowingWeek(String week) {
    return 'Week $week';
  }

  @override
  String get anSectionVolume => 'Sets per week per spier';

  @override
  String get anVolumeHint =>
      'Gearceerd: het bereik voor je doel. Tik op een spier om te zien wat eraan bijdraagt.';

  @override
  String get anSectionGrid => 'Spieren per dag';

  @override
  String get anGridHint =>
      'Sets van elke spier op elke dag. Omlijnd: zwaar op twee dagen achter elkaar.';

  @override
  String get anSectionFigure => 'Sets op het lichaam';

  @override
  String get anSectionBalance => 'Balans';

  @override
  String get anBalancePush => 'Push';

  @override
  String get anBalancePull => 'Pull';

  @override
  String get anBalanceKnee => 'Knieën';

  @override
  String get anBalanceHip => 'Heupen';

  @override
  String anBalanceRange(String min, String max, String first, String second) {
    return 'Richtlijn: $second op $min–$max keer $first';
  }

  @override
  String get anSectionPatterns => 'Bewegingspatronen';

  @override
  String get anPatternMissing => 'Ontbreekt';

  @override
  String get anSectionReps => 'Herhalingsbereiken';

  @override
  String get anRepsHeavy => 'Zwaar 1–5';

  @override
  String get anRepsModerate => 'Matig 6–12';

  @override
  String get anRepsLight => 'Licht 13+';

  @override
  String get anSectionTime => 'Trainingstijd';

  @override
  String anTimeBudget(String minutes) {
    return 'Je trainingen: $minutes min';
  }

  @override
  String get anTimeNoBudget =>
      'Sla je trainingsprofiel op om trainingen met je tijd te vergelijken.';

  @override
  String anDrillTarget(String min, String max) {
    return 'Bereik voor je doel: $min–$max sets per week';
  }

  @override
  String anDrillEmpty(String muscle) {
    return 'Niets in dit plan traint $muscle.';
  }

  @override
  String get anDrillHelper => 'Hulpspieren tellen voor een deel van een set.';

  @override
  String anDrillPerWeek(String sets) {
    return '$sets per week';
  }

  @override
  String get anPatternSquat => 'Squat';

  @override
  String get anPatternHinge => 'Hip hinge';

  @override
  String get anPatternHorizontalPush => 'Horizontale push';

  @override
  String get anPatternVerticalPush => 'Overhead push';

  @override
  String get anPatternHorizontalPull => 'Row';

  @override
  String get anPatternVerticalPull => 'Verticale pull';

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
    return '$muscle: $sets per week';
  }

  @override
  String anVolumeLow(String min, String max) {
    return 'Onder de $min–$max sets per week die bij je doel passen. Groei neemt met sets per week toe tot ongeveer daar.';
  }

  @override
  String get anVolumeMissing => 'Niets in het plan traint hem direct.';

  @override
  String anVolumeHigh(String min, String max) {
    return 'Boven de $min–$max sets per week die bij je doel passen. Meer geeft zelden extra groei en kost herstel.';
  }

  @override
  String anFrequencyTitle(String muscle, String days) {
    return '$muscle: $days per week';
  }

  @override
  String anFrequencyBody(String days) {
    return 'Verdeeld over minstens $days per week leveren dezelfde sets meer op.';
  }

  @override
  String anSessionMuscleTitle(String muscle, String sets, String day) {
    return '$muscle: $sets op $day';
  }

  @override
  String anSessionMuscleBody(String sets) {
    return 'Boven ongeveer $sets voor één spier in een training voegen meer sets weinig toe.';
  }

  @override
  String anBackToBackTitle(String muscle, String day, String nextDay) {
    return '$muscle op $day en $nextDay';
  }

  @override
  String anBackToBackSameTitle(String muscle, String day) {
    return '$muscle op $day, twee dagen achter elkaar';
  }

  @override
  String anBackToBackBody(String sets, String nextSets) {
    return '$sets en $nextSets op dagen achter elkaar geven hem weinig tijd om te herstellen.';
  }

  @override
  String anPatternTitle(String pattern) {
    return 'Geen $pattern';
  }

  @override
  String get anPatternBody =>
      'Een plan met de basisbewegingen traint het lichaam gelijkmatig.';

  @override
  String anPushPullTitle(String push, String pull) {
    return 'Push $push · pull $pull per week';
  }

  @override
  String get anPushPullBody =>
      'Een gangbare richtlijn is ongeveer evenveel pull als push.';

  @override
  String anQuadHingeTitle(String quad, String hinge) {
    return 'Knieën $quad · heupen $hinge per week';
  }

  @override
  String get anQuadHingeBody =>
      'Een gangbare richtlijn houdt heupwerk (hinges, leg curls) dicht bij kniewerk (squats, lunges, leg extensions).';

  @override
  String anRepsHeavyTitle(String share) {
    return '$share% van de sets is 1–5 herhalingen';
  }

  @override
  String get anRepsHeavyBody =>
      'Voor je doel werken de meeste sets het best met 6 herhalingen of meer. Heel zware sets kosten meer herstel voor dezelfde groei.';

  @override
  String get anRepsNoHeavyTitle => 'Geen zware sets op de grote lifts';

  @override
  String anRepsFewHeavyTitle(String share) {
    return '$share% zware sets op de grote lifts';
  }

  @override
  String get anRepsStrengthBody =>
      'Kracht groeit het meest door zware sets van 1–5 herhalingen te oefenen op de lifts waarin je sterker wilt worden.';

  @override
  String anKeyLiftMissingTitle(String lift) {
    return 'Geen $lift';
  }

  @override
  String get anKeyLiftMissingBody =>
      'Om sterker te worden in een lift, moet het plan hem oefenen.';

  @override
  String anKeyLiftTitle(String lift, String sets, String days) {
    return '$lift: $sets op $days per week';
  }

  @override
  String anKeyLiftBody(String sets, String days) {
    return 'Kracht neemt toe met ongeveer $sets van de lift per week, verdeeld over $days of meer.';
  }

  @override
  String anWorkloadTitle(String day, String sets) {
    return '$day: $sets';
  }

  @override
  String anWorkloadBody(String sets) {
    return 'Boven ongeveer $sets in een training zakken focus en intensiteit in de laatste sets.';
  }

  @override
  String anTimeTitle(String day, String minutes) {
    return '$day: ongeveer $minutes';
  }

  @override
  String anTimeBody(String minutes) {
    return 'Langer dan de $minutes die je voor een training hebt.';
  }

  @override
  String get anProgressionTitle => 'Elke week is hetzelfde';

  @override
  String get anProgressionBody =>
      'Er verandert niets van week tot week en er is geen progressieregel, dus het plan zegt nooit wanneer je gewicht of herhalingen toevoegt.';

  @override
  String anDeloadMissingTitle(String weeks) {
    return '$weeks weken zonder lichtere week';
  }

  @override
  String get anDeloadMissingBody =>
      'Af en toe een lichtere week laat vermoeidheid zakken, zodat de zware weken blijven lonen.';

  @override
  String anDeloadHeavyTitle(String week) {
    return 'Week $week is nauwelijks lichter';
  }

  @override
  String anDeloadHeavyBody(String share) {
    return 'Hij houdt $share% van de sets van een normale week, met dezelfde intensiteit.';
  }

  @override
  String get anEffortTitle => 'Geen intensiteitsdoelen';

  @override
  String get anEffortBody =>
      'Geen enkele set zegt hoe zwaar je gaat, dus de weken kunnen niet zeggen wanneer je doorpakt en wanneer je gas terugneemt.';

  @override
  String get anOnTargetBody => 'Hier hoeft niets te veranderen.';

  @override
  String anFixAddSets(String sets, String muscle) {
    return 'Voeg ongeveer $sets per week toe voor $muscle.';
  }

  @override
  String anFixRemoveSets(String sets, String muscle) {
    return 'Haal ongeveer $sets per week weg voor $muscle.';
  }

  @override
  String anFixSpread(String muscle, String days) {
    return 'Train $muscle op $days per week: verplaats een deel van de sets naar een andere dag.';
  }

  @override
  String anFixMoveSets(String sets, String muscle, String day) {
    return 'Verplaats ongeveer $sets voor $muscle van $day naar een andere dag.';
  }

  @override
  String anFixSpaceDays(String day, String nextDay, String muscle) {
    return 'Zet een rustdag tussen $day en $nextDay, of haal $muscle van een van beide weg.';
  }

  @override
  String anFixSpaceSameDay(String day, String muscle) {
    return 'Zet een rustdag tussen de ene $day en de volgende, of haal $muscle van een van beide weg.';
  }

  @override
  String get anFixPatternSquat => 'Voeg een squat, leg press of lunge toe.';

  @override
  String get anFixPatternHinge =>
      'Voeg een Romanian deadlift, hip thrust of back extension toe.';

  @override
  String get anFixPatternHorizontalPush =>
      'Voeg een bench press, push-up of chest press toe.';

  @override
  String get anFixPatternVerticalPush => 'Voeg een overhead press toe.';

  @override
  String get anFixPatternHorizontalPull => 'Voeg een row toe.';

  @override
  String get anFixPatternVerticalPull => 'Voeg een pull-up of pulldown toe.';

  @override
  String anFixMorePull(String sets) {
    return 'Voeg per week ongeveer $sets rows of pulldowns toe.';
  }

  @override
  String anFixMorePush(String sets) {
    return 'Voeg per week ongeveer $sets presses of push-ups toe.';
  }

  @override
  String anFixMoreKnee(String sets) {
    return 'Voeg per week ongeveer $sets squats, lunges of leg extensions toe.';
  }

  @override
  String anFixMoreHip(String sets) {
    return 'Voeg per week ongeveer $sets hinges of leg curls toe.';
  }

  @override
  String get anFixModerateReps =>
      'Breng een deel van de sets naar 6–12 herhalingen.';

  @override
  String get anFixHeavyReps =>
      'Maak een deel van de sets op de grote lifts zwaar: 1–5 herhalingen.';

  @override
  String get anFixLightReps =>
      'Voeg wat lichtere sets van 13–20 herhalingen toe.';

  @override
  String anFixTrimSets(String sets, String day) {
    return 'Haal ongeveer $sets weg bij $day, of verdeel hem over twee dagen.';
  }

  @override
  String anFixTrimMinutes(String minutes, String day) {
    return 'Haal ongeveer $minutes weg bij $day: minder sets of kortere rust.';
  }

  @override
  String get anFixLiftSquat => 'Voeg een squat of nauwe variant toe.';

  @override
  String get anFixLiftBench => 'Voeg een bench press of nauwe variant toe.';

  @override
  String get anFixLiftDeadlift => 'Voeg een deadlift of nauwe variant toe.';

  @override
  String get anFixLiftOverhead =>
      'Voeg een overhead press of nauwe variant toe.';

  @override
  String anFixLiftSets(String sets, String exercise) {
    return 'Bouw $exercise op tot ongeveer $sets per week.';
  }

  @override
  String anFixLiftDays(String exercise, String days) {
    return 'Train $exercise op $days per week.';
  }

  @override
  String get anFixProgression =>
      'Stel een progressieregel in, of maak latere weken iets zwaarder.';

  @override
  String anFixDeload(String weeks) {
    return 'Plan ongeveer elke $weeks weken een lichtere week.';
  }

  @override
  String anFixLightenDeload(String week) {
    return 'Schrap in week $week ongeveer een derde van de sets, of stop verder van falen.';
  }

  @override
  String get anFixEffort =>
      'Stel herhalingen in reserve in op de belangrijkste werksets.';

  @override
  String get anSectionSessionVolume => 'Sets per spier';

  @override
  String get anSessionVolumeHint =>
      'Sets van elke spier in deze training. Gearceerd: tot waar meer sets in één training weinig toevoegen.';

  @override
  String get anWeeksLegend => 'Bleke balken zijn lichtere weken.';

  @override
  String anDrillTitle(String muscle, String sets) {
    return '$muscle: $sets per week';
  }

  @override
  String get choiceStepperHint => 'Veeg omhoog of omlaag om te wijzigen';

  @override
  String get choiceFilter => 'Filter';

  @override
  String choiceFilterLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Filter, $count aan',
      one: 'Filter, 1 aan',
      zero: 'Filter',
    );
    return '$_temp0';
  }

  @override
  String get choiceShowing => 'Getoond';

  @override
  String get choiceReset => 'Resetten';

  @override
  String get choicePrevious => 'Vorige';

  @override
  String get choiceNext => 'Volgende';

  @override
  String get choiceRangeLightest => 'Lichtste';

  @override
  String get choiceRangeHeaviest => 'Zwaarste';

  @override
  String get choiceRangeStep => 'Stappen van';

  @override
  String get choiceRangeAlsoHas => 'Heeft ook';

  @override
  String get choiceRangeAdd => 'Gewicht toevoegen';

  @override
  String choiceRangeRemove(String weight) {
    return '$weight verwijderen';
  }

  @override
  String get gymWeightsRange => 'Bereik';

  @override
  String get gymWeightsPickEach => 'Los kiezen';

  @override
  String gymDumbbellPairs(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count paar',
      one: '1 paar',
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
  String get gymKettlebellHowMany => 'Hoeveel van elk';

  @override
  String gymWeightTimes(int count) {
    return '×$count';
  }

  @override
  String gymWeightCountOf(String weight) {
    return 'Hoeveel van $weight';
  }

  @override
  String get puAvailable => 'Update beschikbaar';

  @override
  String puVersions(String from, String to) {
    return 'Versie $from → $to';
  }

  @override
  String puVersionTo(String to) {
    return 'Versie $to';
  }

  @override
  String puTitle(String program) {
    return '$program bijwerken';
  }

  @override
  String get puStays =>
      'Gelogde trainingen, je notities en video’s die je hebt ingesteld blijven. Oefeningen die je hebt gewisseld blijven en krijgen de nieuwe sets.';

  @override
  String get puStaysEdited =>
      'Je eigen wijzigingen in dit plan blijven. Gelogde trainingen, je notities en video’s die je hebt ingesteld ook. Oefeningen die je hebt gewisseld blijven en krijgen de nieuwe sets.';

  @override
  String get puLosesEdits =>
      'Je kopie en de nieuwe versie kunnen niet worden gecombineerd. Bijwerken vervangt je eigen wijzigingen in het plan. Gelogde trainingen, je notities, video’s die je hebt ingesteld en wissels van oefeningen die nog in het plan staan, blijven.';

  @override
  String get puOwn => 'Niet in de nieuwe versie';

  @override
  String get puOwnHint => 'Aangevinkte oefeningen blijven in je plan.';

  @override
  String get puChanges => 'Wat er verandert';

  @override
  String get puChangesHint =>
      'Vink een oefening uit om hem te laten zoals hij is.';

  @override
  String get puNoChanges => 'Geen oefening, set of notitie is anders.';

  @override
  String get puUpdate => 'Programma bijwerken';

  @override
  String get puReplace => 'Mijn versie vervangen';

  @override
  String get puReplaceTitle => 'Je versie vervangen?';

  @override
  String puReplaceBody(String program) {
    return 'Je eigen wijzigingen in $program gaan verloren. Dit kan niet ongedaan worden gemaakt.';
  }

  @override
  String get puKeep => 'Mijn versie houden';

  @override
  String puUpdated(String program) {
    return '$program bijgewerkt';
  }

  @override
  String get puNotUpdated =>
      'Het plan is intussen veranderd. Er is niets bijgewerkt.';

  @override
  String get puEveryWeek => 'Elke week';

  @override
  String puWeeks(int count, String weeks) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Weken $weeks',
      one: 'Week $weeks',
    );
    return '$_temp0';
  }

  @override
  String puFromTo(String what, String from, String to) {
    return '$what $from → $to';
  }

  @override
  String get puWeekCount => 'Weken';

  @override
  String get puPercent => '% van 1RM';

  @override
  String get puReps => 'Herhalingen';

  @override
  String get puWarmups => 'Warming-ups';

  @override
  String get puRest => 'Rust';

  @override
  String get puAdded => 'Toegevoegd';

  @override
  String get puRemoved => 'Verwijderd';

  @override
  String puReplacedBy(String exercise) {
    return 'Vervangen door $exercise';
  }

  @override
  String get puRestChanged => 'Rust verandert';

  @override
  String get puWarmupsChanged => 'Warming-upsets veranderen';

  @override
  String get puTechniqueChanged => 'Techniek van laatste set verandert';

  @override
  String get puSubstitutesChanged => 'Vervangende oefeningen veranderen';

  @override
  String get puOtherChanged => 'Volgorde, superset of loggen verandert';

  @override
  String puNotes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'De notities bij $count oefeningen zijn herschreven.',
      one: 'De notitie bij 1 oefening is herschreven.',
    );
    return '$_temp0';
  }

  @override
  String puVideos(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'De video’s van $count oefeningen veranderen.',
      one: 'De video van 1 oefening verandert.',
    );
    return '$_temp0';
  }

  @override
  String puRenamed(String from, String to) {
    return '$from heet nu $to.';
  }

  @override
  String bpWeekPager(String unit, int week, int total) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'Cyclus',
      'other': 'Week',
    });
    return '$_temp0 $week van $total';
  }

  @override
  String get chartRange1M => '1M';

  @override
  String get chartRange3M => '3M';

  @override
  String get chartRange6M => '6M';

  @override
  String get chartRange1Y => '1J';

  @override
  String get chartRangeAll => 'Alles';

  @override
  String get bodyChartRangeTooFew =>
      'Minder dan twee wegingen in dit bereik. Kies een langer bereik.';

  @override
  String get libFilterShow => 'Tonen';

  @override
  String libFilterOnlyGym(String gym) {
    return 'Alleen wat $gym heeft';
  }

  @override
  String libFilterGymHides(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Verbergt $count oefeningen',
      one: 'Verbergt 1 oefening',
      zero: 'Verbergt hier niets',
    );
    return '$_temp0';
  }

  @override
  String thProgramSpot(String unit, String program, int week, int day) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'Cyclus',
      'other': 'Week',
    });
    return '$program · $_temp0 $week · Dag $day';
  }

  @override
  String thProgramDay(String program, int day) {
    return '$program · Dag $day';
  }

  @override
  String thWeekDay(String unit, int week, int day) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'Cyclus',
      'other': 'Week',
    });
    return '$_temp0 $week · Dag $day';
  }

  @override
  String get thPlannedEyebrow => 'Vandaag gepland';

  @override
  String thAboutMinutes(int minutes) {
    return 'ongeveer $minutes min';
  }

  @override
  String thMoreExercises(int count) {
    return 'en nog $count';
  }

  @override
  String thAlsoToday(String what) {
    return 'Vandaag ook: $what';
  }

  @override
  String get thDoSomethingElse => 'Iets anders doen';

  @override
  String get thTrainAnyway => 'Toch trainen';

  @override
  String get thStart => 'Start';

  @override
  String thInsteadOf(String name) {
    return 'In plaats van $name';
  }

  @override
  String get thInsteadOfRest => 'Trainen op je rustdag';

  @override
  String thStaysPlanned(String name) {
    return '$name blijft gepland, tenzij je hem overslaat.';
  }

  @override
  String get thOptSmart => 'Slimme training';

  @override
  String get thOptSmartBody => 'Voor vandaag gemaakt uit wat uitgerust is';

  @override
  String get thOptRoutine => 'Een routine';

  @override
  String get thOptRoutineNone => 'Maak er een, of begin met een sjabloon';

  @override
  String get thOptOtherDay => 'Een andere dag van deze week';

  @override
  String get thOptCardio => 'Cardio';

  @override
  String get thOptCardioBody => 'Hardlopen, fietsen, roeien en meer';

  @override
  String get thOptEmpty => 'Lege training';

  @override
  String get thOptEmptyBody => 'Voeg onderweg oefeningen toe';

  @override
  String get thOptSkip => 'Deze dag overslaan';

  @override
  String thAndMore(String names, int count) {
    return '$names en nog $count';
  }

  @override
  String get thInProgress => 'Bezig';

  @override
  String thExercisesOf(int done, int total) {
    return '$done van $total oefeningen';
  }

  @override
  String thSetsOf(int done, int total) {
    return '$done van $total sets';
  }

  @override
  String get thNext => 'Volgende';

  @override
  String thElapsed(int minutes) {
    return '$minutes min';
  }

  @override
  String get thEndWorkout => 'Training beëindigen';

  @override
  String get thEndTitle => 'Deze training beëindigen?';

  @override
  String get thEndBody =>
      'Wat je hebt gelogd, blijft bewaard. Je kunt het nog bewerken vanuit de samenvatting.';

  @override
  String get thEndConfirm => 'Training beëindigen';

  @override
  String get dsDoneToday => 'Vandaag gedaan';

  @override
  String dsTotal(String facts) {
    return 'Totaal: $facts';
  }

  @override
  String dsSessions(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count trainingen',
      one: '1 training',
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
    return 'Hierna · $when';
  }

  @override
  String get thRestEyebrow => 'Rustdag';

  @override
  String get thRestTitle => 'Herstel en kom sterker terug';

  @override
  String get thRestBody =>
      'Herstel hoort bij training. Slaap en een wandeling helpen meer dan een extra training.';

  @override
  String get thPartLegs => 'Benen';

  @override
  String get thPartPush => 'Borst, schouders, triceps';

  @override
  String get thPartPull => 'Rug en biceps';

  @override
  String get thReadyFresh => 'uitgerust';

  @override
  String get thReadyAlmost => 'bijna uitgerust';

  @override
  String get thReadyToday => 'later vandaag klaar';

  @override
  String get thReadyTomorrow => 'morgen klaar';

  @override
  String thReadyOn(String weekday) {
    return '$weekday klaar';
  }

  @override
  String get thNothingEyebrow => 'Vandaag niets gepland';

  @override
  String get thNothingTitle => 'Train als je zin hebt';

  @override
  String get thStartSmart => 'Slimme training starten';

  @override
  String thSmartAbout(String title, int minutes) {
    return '$title · ongeveer $minutes min';
  }

  @override
  String get thRoutinesTitle => 'Of een van je routines';

  @override
  String thAllRoutines(int count) {
    return 'Alle $count';
  }

  @override
  String get thStartEmpty => 'Een lege training starten';

  @override
  String get thWelcome => 'Welkom';

  @override
  String get thFirstTitle => 'Tijd voor je eerste training';

  @override
  String get thFirstBody =>
      'Kies een kant-en-klaar programma en Vandaag laat elke dag zien wat je traint.';

  @override
  String get thPickProgram => 'Programma kiezen';

  @override
  String thCycleWorkouts(int done, int planned) {
    String _temp0 = intl.Intl.pluralLogic(
      planned,
      locale: localeName,
      other: '$done van $planned trainingen deze cyclus',
      one: '$done van 1 training deze cyclus',
    );
    return '$_temp0';
  }

  @override
  String thLiftingDays(int done, int planned) {
    return '$done van $planned krachtdagen';
  }

  @override
  String thLiftingDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count krachtdagen',
      one: '1 krachtdag',
    );
    return '$_temp0';
  }

  @override
  String thCardioOf(int done, int target) {
    return '$done van $target min cardio';
  }

  @override
  String thCardioMinutes(int minutes) {
    return '$minutes min cardio';
  }

  @override
  String get thLegsRecovering => 'Benen herstellen';

  @override
  String get thLegsFresh => 'Benen uitgerust';

  @override
  String get thUpperRecovering => 'Bovenlichaam herstelt';

  @override
  String get thUpperFresh => 'Bovenlichaam uitgerust';

  @override
  String thStripDay(String day, String state) {
    return '$day: $state';
  }

  @override
  String get thStripTrained => 'getraind';

  @override
  String get thStripLifting => 'krachttraining gepland';

  @override
  String get thStripCardio => 'cardio gepland';

  @override
  String get thStripFree => 'niets gepland';

  @override
  String get cardioYourWeek => 'Je week';

  @override
  String get cardioWeeklyTarget => 'Weekdoel';

  @override
  String get cardioTargetNone => 'Geen doel';

  @override
  String get cardioNoCardioPlanned => 'Er wordt geen cardio voor je gepland';

  @override
  String get cardioAfterLifting => 'Na krachttraining';

  @override
  String get cardioAfterLiftingHint =>
      'Een kort rustig blok als afsluiter van een krachtdag';

  @override
  String get cardioStandalone => 'Losse sessies';

  @override
  String get cardioStandaloneHint => 'Op dagen zonder krachttraining';

  @override
  String get cardioShapeLength => 'Lengte';

  @override
  String get cardioShapeActivity => 'Activiteit';

  @override
  String cardioSettingsRowSubtitle(int minutes, String shapes) {
    return '$minutes min per week · $shapes';
  }

  @override
  String get cardioShapesBoth => 'na krachttraining + los';

  @override
  String get cardioShapesAfter => 'na krachttraining';

  @override
  String get cardioShapesStandalone => 'los';

  @override
  String get cardioSettingsRowNone => 'Geen cardio gepland';

  @override
  String get wpReasonAfterLifting =>
      'Een rustige coolingdown na krachttraining: je bent al warm, dus geen warming-up.';

  @override
  String get cardioWhyAfterLifting =>
      'Een kort rustig blok na de krachttraining van vandaag: geen warming-up, meteen zone 2.';

  @override
  String wpPlusCardio(int minutes) {
    return '+ $minutes min cardio';
  }

  @override
  String get daWhyAfterLifting =>
      'Je rustige blok na de krachttraining staat nog open.';

  @override
  String get gymWeightBands => 'Weerstandsbanden';

  @override
  String get gymBandsUnlisted => 'Geen lijst · elke kleur';

  @override
  String gymBandsSummary(int count, String from, String to) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count banden',
      one: '1 band',
    );
    return '$_temp0 · $from tot $to';
  }

  @override
  String get gymBandsHint =>
      'Lichtste eerst. Sleep om te ordenen: deze volgorde is de ladder van lichtst naar zwaarst.';

  @override
  String get gymBandsEmpty =>
      'Geen banden in de lijst. Sets kiezen uit gewone kleuren tot je die van jou toevoegt.';

  @override
  String get gymBandsStartPower => 'Powerbands';

  @override
  String get gymBandsStartMini => 'Minibands';

  @override
  String get gymBandsStartFrom => 'Begin met een gangbare set';

  @override
  String get gymBandAdd => 'Band toevoegen';

  @override
  String get gymBandsSort => 'Sorteren op weerstand';

  @override
  String get gymBandsClear => 'Lijst wissen';

  @override
  String gymBandEdit(String band) {
    return '$band bewerken';
  }

  @override
  String get gymBandColour => 'Kleur';

  @override
  String get gymBandName => 'Naam';

  @override
  String get gymBandNameHint => 'Optioneel, bijv. Licht of 41 mm';

  @override
  String gymBandResistance(String unit) {
    return 'Weerstand ($unit)';
  }

  @override
  String get gymBandResistanceHint =>
      'Optioneel. Banden worden met een bereik verkocht; één waarde is genoeg.';

  @override
  String get gymBandFrom => 'Van';

  @override
  String get gymBandTo => 'Tot';

  @override
  String get gymBandCount => 'Hoeveel';

  @override
  String get gymBandRemove => 'Band verwijderen';

  @override
  String gymBandRange(String from, String to) {
    return '$from–$to';
  }

  @override
  String get choiceGymBands => 'Banden van deze gym';

  @override
  String get choiceGymBandsAssist => 'Banden van de gym, als hulp';

  @override
  String get choiceGymBandsResist => 'Banden van de gym als gewicht';

  @override
  String get choiceGymBandsHelp =>
      'Elke set kiest een van de banden van de gym waar je traint, van licht naar zwaar. Een gym zonder lijst biedt gewone kleuren.';

  @override
  String get bandRoleTitle => 'De band';

  @override
  String get bandRoleAssists => 'Helpt';

  @override
  String get bandRoleResists => 'Is het gewicht';

  @override
  String get bandRoleAssistsHelp =>
      'Een lichtere band is zwaarder; geen band is het zwaarst.';

  @override
  String get bandRoleResistsHelp =>
      'Een zwaardere band is zwaarder. Eén band per set.';

  @override
  String get bandTarget => 'Doelband';

  @override
  String get bandTargetNone => 'Geen';

  @override
  String bandTargetSummary(String band) {
    return 'band $band';
  }

  @override
  String get choiceUseOwnList => 'Liever een eigen lijst gebruiken';

  @override
  String bandEstimatedLoad(String weight) {
    return '≈ $weight geschat';
  }

  @override
  String get cardioPhaseHaptics => 'Trillen bij fasewissel';

  @override
  String get cardioPhaseHapticsHint =>
      'Een sterk patroon op de telefoon en Apple Watch als een cardiosessie naar de volgende fase gaat.';

  @override
  String get cardioPhaseCues => 'Fasewissels tonen en laten horen';

  @override
  String get cardioPhaseCuesHint =>
      'Aftellen in 3 seconden en een melding op het hele scherm, met het geluid van de rusttimer.';

  @override
  String cardioPhaseOf(int phase, int phases) {
    return 'Fase $phase van $phases';
  }

  @override
  String cardioRoundOf(int round, int rounds) {
    return 'Ronde $round van $rounds';
  }

  @override
  String get cardioPhaseLeft => 'over';

  @override
  String cardioPhaseThen(String phase) {
    return 'Daarna $phase';
  }

  @override
  String get cardioPhaseLast => 'Laatste fase';

  @override
  String get cardioPhaseByHand => 'Tik op Volgende als je klaar bent';

  @override
  String get cardioPhaseRestart => 'Fase opnieuw';

  @override
  String get cardioPhaseRestarted => 'Fase opnieuw gestart';

  @override
  String get cardioPhaseTimeline => 'Sessie';

  @override
  String cardioPhaseToGo(String time) {
    return 'nog $time';
  }

  @override
  String get cardioPhaseNow => 'Nu';

  @override
  String cardioPhaseStartsIn(String phase) {
    return '$phase over';
  }

  @override
  String cardioPhaseStarted(String phase) {
    return 'Nu: $phase';
  }

  @override
  String get cardioLiveFullScreen => 'Volledig scherm';

  @override
  String get cardioLiveFullScreenHint =>
      'Tijd, afstand en hartslag worden bij afronden in de volgende set opgeslagen.';

  @override
  String get devicesHeartFrom => 'Hartslag van';

  @override
  String devicesHeartUsing(String device) {
    return 'Gebruikt $device';
  }

  @override
  String devicesHeartFallback(String primary, String device) {
    return '$primary stuurt niets · gebruikt $device';
  }

  @override
  String get devicesHeartNone => 'Er komt geen hartslag binnen';

  @override
  String get devicesHeartInUse => 'Gebruikte hartslag';

  @override
  String get tabWellness => 'Wellness';

  @override
  String get profileExercisesHint =>
      'Bibliotheek, je eigen oefeningen, video’s';

  @override
  String get wlRowOff => 'Uit';

  @override
  String get wlRowOn => 'Aan';

  @override
  String wlRowOnWith(String store) {
    return 'Aan · $store';
  }

  @override
  String get wlPageOn => 'Alles op één plek';

  @override
  String get wlPageOff => 'Uit';

  @override
  String get wlMasterOnHint =>
      'Gereedheid, slaap en spierpijn op Vandaag, en het tabblad Wellness';

  @override
  String get wlMasterOffHint =>
      'Uit: geen kaart op Vandaag en geen tabblad Wellness';

  @override
  String get wlGroupConnections => 'Koppelingen';

  @override
  String get wlGroupToday => 'Op Vandaag';

  @override
  String get wlGroupTab => 'Op het tabblad Wellness';

  @override
  String get wlGroupSleep => 'Slaap';

  @override
  String get wlGroupData => 'Gegevens';

  @override
  String get wlSyncHint =>
      'Schrijft trainingen en lichaamsgewicht; leest slaap- en hartgegevens';

  @override
  String get wlSyncHintOff =>
      'Schrijft nog steeds je trainingen en lichaamsgewicht';

  @override
  String get wlAllowAction => 'Toestaan';

  @override
  String get wlSoreness => 'Spierpijn';

  @override
  String get wlSorenessHint => 'Spieren die nog herstellen';

  @override
  String get wlScores => 'Scores voor Gereedheid en Slaap';

  @override
  String get wlScoresHint => 'Uit verbergt beide, ook op Vandaag';

  @override
  String get wlTrainingLoad => 'Trainingsbelasting';

  @override
  String get wlTrainingLoadHint => 'De Inspanning-meter en de belastingkaart';

  @override
  String get wlShownWithActivity =>
      'Zichtbaar als je activiteit hebt gelogd of geïmporteerd';

  @override
  String get wlMuscleRecovery => 'Spierherstel';

  @override
  String get wlBiomarkers => 'Biomarkers';

  @override
  String get wlBodyWeightOnly => 'Alleen lichaamsgewicht, zonder horloge';

  @override
  String get wlNeedsWatch => 'Horloge nodig';

  @override
  String get wlSleepGoal => 'Slaapdoel';

  @override
  String get wlSleepGoalBody =>
      'Hoeveel slaap je op een gewone nacht wilt. Training en slaapschuld komen erbij.';

  @override
  String get wlSleepGoalSteps => 'Stappen van 15 min · 6 u tot 10 u';

  @override
  String wlHours(int hours) {
    return '$hours u';
  }

  @override
  String wlHoursMinutes(int hours, String minutes) {
    return '$hours u $minutes';
  }

  @override
  String wlDuration(int hours, String minutes) {
    return '$hours u $minutes min';
  }

  @override
  String wlMinutes(int minutes) {
    return '$minutes min';
  }

  @override
  String get wlDone => 'Klaar';

  @override
  String get wlReadiness => 'Gereedheid';

  @override
  String get wlSleep => 'Slaap';

  @override
  String get wlStrain => 'Inspanning';

  @override
  String get wlNoData => 'Geen gegevens';

  @override
  String get wlNeedsAccess => 'Toegang nodig';

  @override
  String get wlLearning => 'Leert nog';

  @override
  String get wlNotScored => 'Nog geen score';

  @override
  String wlAsleep(String time) {
    return '$time geslapen';
  }

  @override
  String wlLearningCount(int nights, int total) {
    return '$nights/$total';
  }

  @override
  String get wlNoSleepLastNight => 'Geen slaapgegevens voor afgelopen nacht';

  @override
  String get wlNoSleepThatNight => 'Geen slaapgegevens voor die nacht';

  @override
  String wlLearningOf(int nights, int total) {
    return 'Leert je normaal kennen: $nights van $total nachten';
  }

  @override
  String wlStrainPoints(int points) {
    String _temp0 = intl.Intl.pluralLogic(
      points,
      locale: localeName,
      other: '$points belastingpunten',
      one: '1 belastingpunt',
    );
    return '$_temp0';
  }

  @override
  String wlStrainSub(int points) {
    String _temp0 = intl.Intl.pluralLogic(
      points,
      locale: localeName,
      other: '$points punten',
      one: '1 punt',
    );
    return '$_temp0';
  }

  @override
  String get wlNothingYet => 'Vandaag nog niets';

  @override
  String get wlRestDay => 'Een rustdag';

  @override
  String get wlAddTitle => 'Slaap en Gereedheid toevoegen';

  @override
  String get wlAddBody =>
      'Elke ochtend een score voor Gereedheid en Slaap, en op een mindere dag een lichtere training als aanbod.';

  @override
  String wlConnect(String store) {
    return '$store koppelen';
  }

  @override
  String get wlConnectNote =>
      'Alleen lezen. Gaat alleen naar je account als je dat aanzet.';

  @override
  String get wlNewTitle => 'Nieuw: Slaap en Gereedheid';

  @override
  String wlNewBody(String store) {
    return 'Je trainingen synchroniseren al met $store. Sta slaap- en hartgegevens toe en Sore Today geeft je nacht en je ochtend een score.';
  }

  @override
  String get wlStatusCalibrating => 'Kalibreert';

  @override
  String get wlStatusBelow => 'Onder normaal';

  @override
  String get wlStatusSteady => 'Stabiel';

  @override
  String get wlStatusBuilding => 'Opbouw';

  @override
  String get wlStatusPushing => 'Doorpakken';

  @override
  String get wlStatusOverreaching => 'Overbelast';

  @override
  String get wlLineCalibrating =>
      'Leert je normale week kennen: dat duurt 4 weken en 8 trainingsdagen.';

  @override
  String get wlLineBelow => 'Minder dan je normale week.';

  @override
  String get wlLineSteady => 'Je houdt je niveau vast.';

  @override
  String get wlLineBuilding =>
      'Iets meer dan normaal: daar komt vooruitgang vandaan.';

  @override
  String get wlLinePushing => 'Een grote week; let op je slaap en Gereedheid.';

  @override
  String get wlLineOverreaching => 'Ver boven je normale week.';

  @override
  String wlLoadWeek(int points, String ratio) {
    String _temp0 = intl.Intl.pluralLogic(
      points,
      locale: localeName,
      other: '$points punten in 7 dagen · ×$ratio je normale week',
      one: '1 punt in 7 dagen · ×$ratio je normale week',
    );
    return '$_temp0';
  }

  @override
  String wlLoadWeekPlain(int points) {
    String _temp0 = intl.Intl.pluralLogic(
      points,
      locale: localeName,
      other: '$points punten in 7 dagen',
      one: '1 punt in 7 dagen',
    );
    return '$_temp0';
  }

  @override
  String wlUsualMark(int points) {
    return 'normaal $points';
  }

  @override
  String wlLiftingPoints(int points) {
    return 'Krachttraining $points';
  }

  @override
  String wlCardioPoints(int points) {
    return 'Cardio $points';
  }

  @override
  String wlLastNight(String from, String to) {
    return 'Afgelopen nacht $from – $to';
  }

  @override
  String get wlHrv => 'HRV';

  @override
  String get wlNightHr => 'Hartslag ’s nachts';

  @override
  String get wlBreathing => 'Ademhaling';

  @override
  String get wlSpo2 => 'SpO₂';

  @override
  String get wlTemperature => 'Temperatuur';

  @override
  String get wlTimeAsleep => 'Slaaptijd';

  @override
  String get wlBodyWeight => 'Lichaamsgewicht';

  @override
  String get wlVo2max => 'VO₂ max';

  @override
  String get wlSteps => 'Stappen';

  @override
  String get wlActiveEnergy => 'Actieve energie';

  @override
  String get wlTyped => 'ingevoerd';

  @override
  String get wlStrainLoadTitle => 'Inspanning en belasting';

  @override
  String wlScaleLine(int points, int reads) {
    return 'Je normale trainingsdag is $points punten, dus zo’n dag geeft $reads.';
  }

  @override
  String get wlScaleDefault =>
      'Tot er 6 trainingsdagen in 6 weken zijn, gebruikt Inspanning een schaal van 75: een dag van 75 punten geeft 63.';

  @override
  String get wlStrainInfo =>
      'Inspanning is de training van de dag in belastingpunten: 3 voor elke werkset, 1,5 voor een lichte, en elke minuut cardio naar hartslagzone. De schaal volgt je eigen normale trainingsdag, dus bij de meeste sporters geeft zo’n dag ongeveer 60.';

  @override
  String get wlLoadInfo =>
      'Trainingsbelasting is de laatste 7 dagen aan belastingpunten t.o.v. je normale week, de laatste 6 weken ÷ 6. Het beschrijft de week; het voorspelt niets.';

  @override
  String get wlSessions => 'Vandaag';

  @override
  String wlHardSets(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count zware sets × 3',
      one: '1 zware set × 3',
    );
    return '$_temp0';
  }

  @override
  String wlEasySets(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count lichte sets × 1,5',
      one: '1 lichte set × 1,5',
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
  String get wlLoadPoints => 'Belastingpunten';

  @override
  String wlTotalPoints(int points) {
    return '= $points';
  }

  @override
  String get wlNoTraining => 'Geen training op deze dag.';

  @override
  String wlLoadAgainst(int points, int usual) {
    String _temp0 = intl.Intl.pluralLogic(
      points,
      locale: localeName,
      other:
          '$points punten in de laatste 7 dagen t.o.v. een normale week van $usual.',
      one: '1 punt in de laatste 7 dagen t.o.v. een normale week van $usual.',
    );
    return '$_temp0';
  }

  @override
  String get wlSixWeeks => '6 weken';

  @override
  String get wlBlocks => 'Blokken van 7 dagen';

  @override
  String get wlUsualWeek => 'Normale week';

  @override
  String get wlLifting => 'Krachttraining';

  @override
  String get wlCardio => 'Cardio';

  @override
  String get wlSetsPerMuscle => 'Sets per spier';

  @override
  String get wlInProgress => 'in Voortgang';

  @override
  String get wlWorkout => 'Training';

  @override
  String get wlSorenessOverline => 'SPIERPIJN';

  @override
  String wlRecovering(String muscles) {
    return 'Herstelt: $muscles';
  }

  @override
  String wlFromWorkouts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Uit je laatste $count trainingen',
      one: 'Uit je laatste training',
    );
    return '$_temp0';
  }

  @override
  String get wlExportNote =>
      'Het bestand bevat je gezondheidsgegevens: slaap, hart, check-ins en Gereedheid.';

  @override
  String get wlInfo => 'Wat is dit?';

  @override
  String get ciOverline => 'CHECK-IN';

  @override
  String get ciPastOverline => 'GEEN CHECK-IN VOOR DEZE DAG';

  @override
  String get ciThreeQuestions => 'Drie vragen';

  @override
  String get ciQuestion => 'Hoe voel je je vanochtend?';

  @override
  String ciPastQuestion(String weekday) {
    return 'Hoe voelde je je ${weekday}ochtend?';
  }

  @override
  String get ciBody =>
      'Hoeveel spierpijn je hebt, hoe uitgerust en hoe gestrest je je voelt.';

  @override
  String get ciBodyNight =>
      'Hoeveel spierpijn je hebt, hoe uitgerust en hoe gestrest je je voelt, en wanneer je sliep.';

  @override
  String get ciCheckIn => 'Inchecken';

  @override
  String get ciNotToday => 'Vandaag niet';

  @override
  String get ciAdd => 'Check-in toevoegen';

  @override
  String get ciLeaveEmpty => 'Leeg laten';

  @override
  String get ciSheetTitle => 'Ochtendcheck-in';

  @override
  String get ciTodayTitle => 'Check-in van vandaag';

  @override
  String ciAnsweredAt(String time) {
    return 'beantwoord $time';
  }

  @override
  String get ciChangeAnyTime => 'Je kunt hem vandaag altijd wijzigen.';

  @override
  String get ciLastNight => 'Afgelopen nacht';

  @override
  String get ciClear => 'Wissen';

  @override
  String get ciBedtime => 'Bedtijd';

  @override
  String get ciWakeTime => 'Opgestaan';

  @override
  String get ciSetTime => 'Instellen';

  @override
  String get ciNightHint =>
      'Geen nacht van een horloge: vul in wanneer je sliep, of laat het zo.';

  @override
  String ciInBed(String time) {
    return '$time in bed';
  }

  @override
  String get ciSleepQuality => 'Slaapkwaliteit';

  @override
  String get ciQualityLow => '1 slecht';

  @override
  String get ciQualityHigh => '5 heerlijk';

  @override
  String get ciSoreness => 'Spierpijn';

  @override
  String get ciSorenessLow => '1 geen';

  @override
  String get ciSorenessHigh => '5 heel veel';

  @override
  String get ciRested => 'Uitgerust';

  @override
  String get ciRestedQuestion => 'Hoe uitgerust voel je je?';

  @override
  String get ciRestedLow => '1 uitgeput';

  @override
  String get ciRestedHigh => '5 fris';

  @override
  String get ciStress => 'Stress';

  @override
  String get ciStressLow => '1 rustig';

  @override
  String get ciStressHigh => '5 erg gestrest';

  @override
  String get ciHeart => 'Rusthartslag of HRV';

  @override
  String get ciOptional => 'optioneel';

  @override
  String get ciRestingHr => 'Rusthartslag';

  @override
  String get ciBpm => 'bpm';

  @override
  String get ciHrv => 'HRV';

  @override
  String get ciMs => 'ms';

  @override
  String ciRange(int low, int high) {
    return '$low tot $high';
  }

  @override
  String get ciSave => 'Opslaan';

  @override
  String get ciConfirmTitle => 'Klopt dat?';

  @override
  String ciConfirmShort(String from, String to, String length) {
    return '$from tot $to is $length slaap. Minder dan een uur is zeldzaam: controleer wanneer je opstond.';
  }

  @override
  String ciConfirmLong(String from, String to, String length) {
    return '$from tot $to is $length slaap. Meer dan 14 uur is zeldzaam: controleer de bedtijd.';
  }

  @override
  String get ciChange => 'Wijzigen';

  @override
  String get ciConfirmSave => 'Ja, opslaan';

  @override
  String get ciAnswersTitle => 'Check-in van vanochtend';

  @override
  String get ciPastAnswersTitle => 'Check-in van die ochtend';

  @override
  String ciOfFive(int value) {
    return '$value van 5';
  }

  @override
  String get ciOfFiveSuffix => ' van 5';

  @override
  String ciNightLine(String from, String to, String length) {
    return 'Gelogde nacht $from – $to, $length in bed';
  }

  @override
  String ciQualityLine(String answer) {
    return 'kwaliteit $answer';
  }

  @override
  String ciTypedHr(int bpm) {
    return 'Rusthartslag $bpm bpm';
  }

  @override
  String ciTypedHrv(int ms) {
    return 'HRV $ms ms';
  }

  @override
  String ciYouSaid(String answer) {
    return 'Je antwoord vanochtend: $answer';
  }

  @override
  String get wlDailyCheckIn => 'Dagelijkse check-in';

  @override
  String get wlDailyCheckInHint =>
      'Spierpijn, uitgerust, stress: drie tikken elke ochtend';

  @override
  String get wlCheckInShown => 'Check-in';

  @override
  String get wlCheckInShownHint => 'De antwoorden van vanochtend';

  @override
  String wlSetUpBody(String store) {
    return 'Zet het stap voor stap aan: wat je krijgt, $store koppelen, de ochtendcheck-in.';
  }

  @override
  String get wlSetUp => 'Wellness instellen';

  @override
  String get wlSetUpNote =>
      'Eerder verzamelde gegevens blijven tot je ze verwijdert.';

  @override
  String wlDaysCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dagen',
      one: '1 dag',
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
    return '$days en $checkIns opgeslagen';
  }

  @override
  String wlStoredOne(String what) {
    return '$what opgeslagen';
  }

  @override
  String get wgWhatTitle => 'Train naar hoe je bent hersteld';

  @override
  String get wgWhatBody =>
      'Sore Today leest je nacht en je training en zegt je elke ochtend hoe hard je kunt gaan.';

  @override
  String get wgWhatToday => 'Gereedheid en spierpijn op Vandaag';

  @override
  String get wgWhatTodayHint => 'Elke ochtend, voordat je traint';

  @override
  String get wgWhatLighter =>
      'Op een mindere dag biedt Vandaag gelijke gewichten, een lichtere training of rustigere cardio aan';

  @override
  String get wgWhatLighterHint => 'Jij kiest, en het geldt alleen die dag';

  @override
  String get wgWhatTab => 'Het tabblad Wellness';

  @override
  String get wgWhatTabHint => 'Slaap, inspanning, energie en je trends';

  @override
  String get wgTurnOn => 'Wellness aanzetten';

  @override
  String get wgNotNow => 'Niet nu';

  @override
  String get wgConnectBody =>
      'Je horloge of ring houdt al bij hoe je slaapt. Sore Today leest dat om je nacht en je ochtend een score te geven.';

  @override
  String get wgReadSleep => 'Slaap';

  @override
  String get wgReadSleepHint => 'Fasen, slaaptijd, bedtijd';

  @override
  String get wgReadHeart => 'Hartslagvariabiliteit en hartslag ’s nachts';

  @override
  String get wgReadHeartHint => 'T.o.v. je eigen normaal';

  @override
  String get wgReadBody => 'Ademhaling, SpO₂ en temperatuur';

  @override
  String get wgReadBodyHint => 'Alleen als waarschuwing, nooit als plus';

  @override
  String get wgWrites => 'Schrijft je trainingen en lichaamsgewicht';

  @override
  String get wgWritesHint => 'Zoals de synchronisatie nu al doet';

  @override
  String wgConnectNote(String store) {
    return 'Alleen lezen. Het blijft op deze telefoon, tenzij je je account laat synchroniseren. Hierna vraagt $store het.';
  }

  @override
  String get wgCheckInTitle => 'Check elke ochtend in';

  @override
  String get wgCheckInBody =>
      'Hoeveel spierpijn, hoe uitgerust, hoe gestrest: drie snelle vragen. Dat voelt je horloge niet.';

  @override
  String get wgCheckInNote =>
      'Geen horloge? De check-in vraagt ook wanneer je sliep.';

  @override
  String get wgTurnOnCheckIn => 'Aanzetten';

  @override
  String get wgDoneTitle => 'Wellness staat aan';

  @override
  String get wgDoneBody =>
      'Inspanning en trainingsbelasting beginnen nu uit je log; je nachten en check-ins worden vanaf vandaag bewaard.';

  @override
  String get wgConnected => 'Verbonden';

  @override
  String get wgNotConnected => 'Niet verbonden';

  @override
  String get wgMorningCheckIn => 'Ochtendcheck-in';

  @override
  String get wgSorenessOnToday => 'Spierpijn op Vandaag';

  @override
  String get wgTabAdded => 'Toegevoegd aan de tabbalk';

  @override
  String get wgWhere => 'Wijzig dit in Profiel → Wellness.';

  @override
  String get wgNewOverline => 'NIEUW';

  @override
  String get wgNewTitle => 'Nieuw: Wellness';

  @override
  String get wgNewBody =>
      'Elke ochtend hier je spierpijn, een dagelijkse check-in, en het tabblad Wellness met inspanning en trainingsbelasting.';

  @override
  String get wgSetItUp => 'Instellen';

  @override
  String get wgNewNote => 'Ongeveer een minuut. Later: Profiel → Wellness.';

  @override
  String get slGreat => 'Uitstekend';

  @override
  String get slGood => 'Goed';

  @override
  String get slFair => 'Redelijk';

  @override
  String get slPoor => 'Slecht';

  @override
  String get slTimeAsleep => 'Slaaptijd';

  @override
  String get slEfficiency => 'Efficiëntie';

  @override
  String get slContinuity => 'Continuïteit';

  @override
  String get slDeepSleep => 'Diepe slaap';

  @override
  String get slRemSleep => 'Remslaap';

  @override
  String get slDip => 'Hartslagdaling';

  @override
  String get slBedtimeConsistency => 'Regelmaat van bedtijd';

  @override
  String slWeight(String weight) {
    return '× $weight%';
  }

  @override
  String get slDeep => 'Diep';

  @override
  String get slRem => 'Rem';

  @override
  String get slLight => 'Licht';

  @override
  String get slAwake => 'Wakker';

  @override
  String get slLoggedByYou => 'Door jou gelogd';

  @override
  String slAsleepNeeded(String needed) {
    return 'geslapen · $needed nodig';
  }

  @override
  String slInBedNeeded(String needed) {
    return 'in bed · $needed nodig';
  }

  @override
  String slTonight(String time) {
    return 'Vannacht: $time';
  }

  @override
  String slDebt(String time) {
    return 'Schuld $time';
  }

  @override
  String slOfNeeded(String asleep, String needed) {
    return '$asleep van $needed nodig';
  }

  @override
  String slInBedOfNeeded(String inBed, String needed) {
    return '$inBed in bed van $needed nodig';
  }

  @override
  String slEfficiencyValue(int percent) {
    return '$percent% van je tijd in bed';
  }

  @override
  String slAwakenings(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count keer wakker',
      one: '1 keer wakker',
      zero: 'Niet wakker geworden',
    );
    return '$_temp0';
  }

  @override
  String slOf(String value, String target) {
    return '$value van $target';
  }

  @override
  String slDipValue(int percent, int day, int night) {
    return '$percent%: $day bpm overdag, $night ’s nachts';
  }

  @override
  String slAsleepAt(String time) {
    return 'In slaap om $time';
  }

  @override
  String slInBedAt(String time) {
    return 'In bed om $time';
  }

  @override
  String slNoUsualBedtime(String at) {
    return '$at. Een vaste bedtijd heeft 3 nachten in een week nodig';
  }

  @override
  String slAtUsual(String at, String usual) {
    return '$at, je gebruikelijke $usual';
  }

  @override
  String slAfterUsual(String at, int minutes, String usual) {
    return '$at, $minutes min na je gebruikelijke $usual';
  }

  @override
  String slBeforeUsual(String at, int minutes, String usual) {
    return '$at, $minutes min vóór je gebruikelijke $usual';
  }

  @override
  String get slMissingStages =>
      'Voor deze nacht zijn geen fasen vastgelegd, dus diepe slaap en remslaap tellen niet mee.';

  @override
  String get slMissingDip =>
      'Zonder je hartslag van de dag ervoor telt de hartslagdaling niet mee.';

  @override
  String get slMissingBedtime =>
      'Regelmaat van bedtijd begint zodra 3 van de laatste 7 nachten binnen zijn.';

  @override
  String get slMissingRest => 'De andere onderdelen tellen zwaarder.';

  @override
  String get slQuality => 'Kwaliteit';

  @override
  String slYouSaid(int quality) {
    return 'Je gaf $quality van 5';
  }

  @override
  String get slBedtime => 'Bedtijd';

  @override
  String get slToday => 'Vandaag';

  @override
  String slBankShort(String time) {
    return '$time tekort over de laatste 7 nachten';
  }

  @override
  String slBankAhead(String time) {
    return '$time voor over de laatste 7 nachten';
  }

  @override
  String get slBankEven => 'In balans over de laatste 7 nachten';

  @override
  String get slBankCaption =>
      'Minuten t.o.v. je doel, nieuwste rechts. Recente nachten tellen het zwaarst; een schuld los je over meerdere nachten af.';

  @override
  String slPlus(String time) {
    return '+ $time';
  }

  @override
  String get slYourGoal => 'Je doel';

  @override
  String get slForTraining => 'Voor de training van die dag';

  @override
  String slPoints(int points) {
    String _temp0 = intl.Intl.pluralLogic(
      points,
      locale: localeName,
      other: '$points punten',
      one: '1 punt',
    );
    return '$_temp0';
  }

  @override
  String get slPayingBack => 'Schuld aflossen';

  @override
  String slQuarterOf(String time) {
    return 'een kwart van $time';
  }

  @override
  String get slChangeGoal => 'Slaapdoel wijzigen';

  @override
  String get slLast14 => 'Laatste 14 nachten';

  @override
  String slGoal(String goal) {
    return 'doel $goal';
  }

  @override
  String get slBank => 'Slaapbank';

  @override
  String get slNeededTonight => 'Slaap nodig vannacht';

  @override
  String get slNeededAfter => 'Slaap nodig de nacht erna';

  @override
  String get slStages => 'Fasen';

  @override
  String get slContributors => 'Wat meetelt';

  @override
  String get slLastNight => 'Afgelopen nacht';

  @override
  String get slInfo =>
      'Slaap geeft je hoofdslaap een score tot 100 t.o.v. de slaap die je nodig had: slaaptijd, efficiëntie, keren wakker, diepe slaap en remslaap, hoe ver je hartslag daalde en hoe dicht je bedtijd bij je gebruikelijke tijd lag. Een nacht die je in de check-in logt, krijgt een score op basis van de lengte, je antwoord over kwaliteit en je bedtijd.';

  @override
  String get slAsleep => 'geslapen';

  @override
  String get slInBed => 'in bed';

  @override
  String slQualityOf(int quality) {
    return '$quality van 5';
  }

  @override
  String get slQualityLabel => 'kwaliteit';

  @override
  String get slChangeNight => 'Bedtijd of opstaan wijzigen';

  @override
  String get slLoggedNote =>
      'Zonder horloge of ring geen fasen, efficiëntie of hartslagdaling. Een nacht die je horloge vastlegt, vervangt altijd de nacht die je logde.';

  @override
  String get slLoggedCaption =>
      'Een gelogde nacht telt net zo mee als een gemeten nacht voor benodigde slaap en de slaapbank.';

  @override
  String get slNeedsWatchOrCheckIn => 'Horloge of check-in nodig';

  @override
  String get rdOverline => 'GEREEDHEID';

  @override
  String get rdHigh => 'Hoog';

  @override
  String get rdModerate => 'Gemiddeld';

  @override
  String get rdLow => 'Laag';

  @override
  String get rdFromWatch => 'Van je horloge';

  @override
  String get rdFromCheckIn => 'Uit je check-in';

  @override
  String get rdFromBoth => 'Van je horloge en je check-in';

  @override
  String get rdLearningNormal => 'Leert je normaal kennen';

  @override
  String rdChipHrv(int value) {
    return 'HRV $value';
  }

  @override
  String rdChipNightHr(int value) {
    return 'Nachthartslag $value';
  }

  @override
  String rdChipSleep(int score) {
    return 'Slaap $score';
  }

  @override
  String get rdAddFeel => 'Voeg toe hoe je je voelt';

  @override
  String get rdAddFeelBody => 'Drie tikken; Gereedheid neemt het mee.';

  @override
  String get rdLineBodySignals =>
      'Meerdere signalen vallen buiten je normale bereik. Een rustige dag kan helpen.';

  @override
  String rdLineLowHard(String name) {
    return 'Je Gereedheid is laag en $name is een zware training.';
  }

  @override
  String get rdLineLow =>
      'Je Gereedheid is vandaag laag. Een rustige dag kan je goeddoen.';

  @override
  String get rdLineOverreaching =>
      'Een heel grote trainingsweek: ver boven je normale week.';

  @override
  String rdLineSleepDebt(String time) {
    return 'Je komt deze week $time slaap tekort.';
  }

  @override
  String get rdLineBouncedBack => 'Weer Hoog na twee mindere dagen.';

  @override
  String get rdLineModerateHold =>
      'Je Gereedheid is iets laag. Je gewichten gelijk houden past daar vandaag bij.';

  @override
  String rdLineModerate(String name) {
    return 'Je Gereedheid is gemiddeld. $name zoals gepland.';
  }

  @override
  String get rdLineModerateCardio =>
      'Je Gereedheid is gemiddeld. Je cardio zoals gepland.';

  @override
  String get rdLineModerateFree =>
      'Je Gereedheid is gemiddeld. Een gewone dag.';

  @override
  String rdLineHigh(String name) {
    return 'Je Gereedheid is hoog. Een goede dag voor $name.';
  }

  @override
  String get rdLineHighFree => 'Je Gereedheid is hoog. Geniet van de dag.';

  @override
  String get rdLighterTitle => 'Vandaag lichter?';

  @override
  String get rdRestTitle => 'Vandaag rustiger?';

  @override
  String get rdLighterBody =>
      'Eén set minder bij elke oefening met drie of meer sets, één herhaling meer in reserve waar het plan RIR stelt, geen extra gewicht en rustigere cardio. Alleen vandaag.';

  @override
  String get rdRestBody =>
      'Rust vandaag, of houd de training en maak hem lichter. Je plan blijft zoals het is.';

  @override
  String get rdGoLighter => 'Lichter doen';

  @override
  String get rdMoveIt => 'Verplaatsen';

  @override
  String get rdAsPlanned => 'Trainen zoals gepland';

  @override
  String get rdRestToday => 'Vandaag rusten';

  @override
  String rdChoseLighter(String name) {
    return '$name is vandaag lichter.';
  }

  @override
  String get rdChoseMoved => 'Verplaatst naar morgen.';

  @override
  String get rdChoseRestOnly => 'Vandaag rust.';

  @override
  String rdChoseRest(String name) {
    return 'Vandaag rust. $name blijft in je plan.';
  }

  @override
  String rdLighterNotice(String name) {
    return '$name lichter gemaakt voor vandaag';
  }

  @override
  String rdMovedNotice(String name) {
    return '$name verplaatst naar morgen';
  }

  @override
  String get rdRestNotice => 'Rustdag genoteerd';

  @override
  String get rdCantMove => 'Deze dag kan niet naar morgen';

  @override
  String get rdHoldTitle => 'Vandaag je gewichten gelijk houden?';

  @override
  String get rdHoldBody =>
      'Zelfde gewichten als vorige keer bij elke lift. Sets, herhalingen en cardio zoals gepland. Alleen vandaag.';

  @override
  String get rdKeepWeights => 'Gewichten houden';

  @override
  String get rdCardioTitle => 'Vandaag rustigere cardio?';

  @override
  String rdCardioBody(String name) {
    return '$name in een rustig tempo (zone 2) en ongeveer een kwart korter. Alleen vandaag.';
  }

  @override
  String get rdMakeEasier => 'Rustiger maken';

  @override
  String get rdAsPlannedShort => 'Zoals gepland';

  @override
  String get rdNoteLearning => 'Je normaal wordt nog geleerd.';

  @override
  String get rdNoteCheckIn => 'Uit je check-in.';

  @override
  String rdHeldNotice(String name) {
    return '$name: gewichten gelijk voor vandaag';
  }

  @override
  String get rdCardioNotice => 'Cardio rustiger gemaakt voor vandaag';

  @override
  String rdChoseHold(String name) {
    return '$name: zelfde gewichten als vorige keer, alleen vandaag.';
  }

  @override
  String rdChoseCardio(String name) {
    return '$name is vandaag rustiger.';
  }

  @override
  String get rdHeldChip => 'Gewichten gelijk';

  @override
  String get rdEasierChip => 'Vandaag rustiger';

  @override
  String get wlGroupTraining => 'Training';

  @override
  String get rdApplies => 'Aanpassingen toepassen';

  @override
  String get rdAppliesAsk => 'Elke dag vragen';

  @override
  String get rdAppliesAuto => 'Vanzelf';

  @override
  String get rdAppliesAutoHint => 'Zodra je normaal bekend is';

  @override
  String get rdAppliesSheetBody =>
      'Als Gereedheid gelijke gewichten of een lichtere training voorstelt.';

  @override
  String get rdAppliesAskBody =>
      'Vandaag vraagt het één keer; jij kiest. Het geldt alleen die dag.';

  @override
  String get rdAppliesAutoBody =>
      'Wordt toegepast als je de eerste training van de dag start, met Ongedaan maken. Pas als je normaal bekend is (21 nachten); tot die tijd vraagt Vandaag het.';

  @override
  String rdWorkoutHold(int score) {
    return 'Gereedheid $score · vandaag zelfde gewichten als vorige keer.';
  }

  @override
  String rdWorkoutLighter(int score) {
    return 'Gereedheid $score · vandaag lichter: één set minder, geen extra gewicht.';
  }

  @override
  String get rdWorkoutHoldPlain => 'Vandaag zelfde gewichten als vorige keer.';

  @override
  String get rdWorkoutLighterPlain =>
      'Vandaag lichter: één set minder, geen extra gewicht.';

  @override
  String rdWorkoutEasier(int score) {
    return 'Gereedheid $score · vandaag rustigere cardio: zone 2, ongeveer een kwart korter.';
  }

  @override
  String get rdWorkoutEasierPlain =>
      'Vandaag rustigere cardio: zone 2, ongeveer een kwart korter.';

  @override
  String rdEasedIntervals(int rounds, String work, String main, int zone) {
    return 'Vandaag rustigere cardio: $rounds × $work intervallen vervangen door $main gelijkmatig in zone $zone.';
  }

  @override
  String rdEasedShorter(int zone, String after, String before) {
    return 'Vandaag rustigere cardio: zone $zone, $after in plaats van $before.';
  }

  @override
  String rdEasedWhy(int score, String change) {
    return 'Gereedheid $score · $change';
  }

  @override
  String rdEasedTitle(int zone) {
    return 'Gelijkmatig · zone $zone';
  }

  @override
  String get rdKeepOriginal => 'Origineel houden';

  @override
  String rdAutoHeldNotice(String name, int score) {
    return '$name: Gereedheid $score, gewichten gelijk';
  }

  @override
  String rdAutoLighterNotice(String name, int score) {
    return '$name: Gereedheid $score, lichter gemaakt';
  }

  @override
  String rdAutoEasierNotice(String name, int score) {
    return '$name: Gereedheid $score, rustiger gemaakt';
  }

  @override
  String get rdLighterChip => 'Vandaag lichter';

  @override
  String rdSubtitle(String date, String from, String to) {
    return '$date · afgelopen nacht $from – $to';
  }

  @override
  String get rdWentIntoIt => 'Wat erin meetelt';

  @override
  String get rdPartHrv => 'Hartslagvariabiliteit';

  @override
  String get rdPartNightHr => 'Hartslag ’s nachts';

  @override
  String get rdPartSleep => 'Slaap';

  @override
  String get rdPartBody => 'Lichaam';

  @override
  String rdWeight(int percent) {
    return '× $percent%';
  }

  @override
  String get rdPts => 'ptn';

  @override
  String rdAdds(String points) {
    return 'geeft $points';
  }

  @override
  String rdHrvValue(int ms, String kind, int low, int high) {
    return '$ms ms $kind · normaal $low–$high ms';
  }

  @override
  String rdHrValue(int bpm, int low, int high) {
    return '$bpm bpm · normaal $low–$high bpm';
  }

  @override
  String get rdTyped => 'ingevoerd';

  @override
  String rdSleepValue(int score, String band) {
    return 'Slaapscore $score · $band';
  }

  @override
  String rdBodyValue(int rested, int soreness, int stress) {
    return 'Check-in: uitgerust $rested, spierpijn $soreness, stress $stress';
  }

  @override
  String get rdChange => 'Wijzigen';

  @override
  String get rdLeftOut => 'niet meegeteld';

  @override
  String get rdNoHrvShared => 'Je apparaat deelt geen HRV';

  @override
  String get rdNoHeart => 'Geen hartgegevens voor afgelopen nacht';

  @override
  String get rdCheckInOff => 'Dagelijkse check-in staat uit';

  @override
  String get rdNoCheckIn => 'Geen check-in voor deze dag';

  @override
  String get rdNoSleepScore => 'Geen slaapscore voor afgelopen nacht';

  @override
  String rdTotalPlain(String exact) {
    return '$exact, geen waarschuwingen';
  }

  @override
  String rdTotalMinus(String exact, String off) {
    return '$exact – $off';
  }

  @override
  String rdPenaltyLine(String points, int strain) {
    return '$points eraf voor de Inspanning $strain van gisteren, meegeteld omdat er geen hartgegevens zijn.';
  }

  @override
  String get rdWarnings => 'Waarschuwingen';

  @override
  String rdWarningsOff(String points) {
    return '–$points punten';
  }

  @override
  String get rdNoneLastNight => 'Geen afgelopen nacht';

  @override
  String get rdNoneBody =>
      'Ademhaling, temperatuur en SpO₂ bleven in je normale bereik. Waarschuwingen halen er alleen punten af.';

  @override
  String rdBreathing(String value) {
    return 'Ademhaling $value /min';
  }

  @override
  String rdTemperatureAbove(String value) {
    return 'Temperatuur $value °C boven je gemiddelde';
  }

  @override
  String rdSpo2(String value) {
    return 'SpO₂ $value%';
  }

  @override
  String rdNormalRange(String low, String high) {
    return 'normaal $low–$high';
  }

  @override
  String get rdNoHrvNote =>
      'Op basis van hartslag en slaap. Je apparaat deelt geen HRV.';

  @override
  String get rdLast30 => 'Laatste 30 dagen';

  @override
  String rdAverage(int score) {
    return 'gemiddeld $score';
  }

  @override
  String get rdLegendHigh => 'Hoog 67+';

  @override
  String get rdLegendModerate => 'Gemiddeld 34–66';

  @override
  String get rdLegendLow => 'Laag onder 34';

  @override
  String get rdNoScore =>
      'Geen Gereedheid voor deze dag. Daarvoor zijn je hartgegevens met een paar weken aan nachten nodig, of de ochtendcheck-in.';

  @override
  String get rdInfo =>
      'Gereedheid zegt hoe hersteld je lichaam vanochtend is t.o.v. je eigen normaal, van 1 tot 100: hartslagvariabiliteit, hartslag ’s nachts, de Slaapscore van afgelopen nacht en je check-in, elk met een eigen gewicht. Ademhaling, temperatuur en SpO₂ buiten je normaal halen er punten af; het is nooit medisch advies.';

  @override
  String rdTodaysRange(int low, int high) {
    return 'Bereik van vandaag $low–$high';
  }

  @override
  String rdTodaysRangeUpTo(int high) {
    return 'Bereik van vandaag tot $high';
  }

  @override
  String rdPlanInRange(int strain) {
    return 'Plan: ongeveer $strain · binnen bereik';
  }

  @override
  String rdPlanAbove(int strain) {
    return 'Plan: ongeveer $strain · boven het bereik van vandaag';
  }

  @override
  String rdPlanUnder(int strain) {
    return 'Plan: ongeveer $strain · onder bereik';
  }

  @override
  String rdPlanPlain(int strain) {
    return 'Plan van vandaag: ongeveer $strain';
  }

  @override
  String get rdLinePushingNotRecovering =>
      'Een grote week, en je herstelt niet goed.';

  @override
  String get rdLineOverreachingNotRecovering =>
      'Ver boven je normale week, en je herstelt niet goed.';

  @override
  String get rdOnToday => 'Gereedheid';

  @override
  String get rdOnTodayHint => 'Of de check-inkaart tot je antwoordt';

  @override
  String get rdAdjusts => 'Gereedheid past je training aan';

  @override
  String get rdAdjustsHint =>
      'Biedt op een mindere dag gelijke gewichten of een lichtere training aan';

  @override
  String get enEnergy => 'Energie';

  @override
  String get enNeeds => 'Gereedheid en opstaantijd nodig';

  @override
  String get enCheckInAndStress => 'Check-in en stress';

  @override
  String get enCheckInAndStressHint =>
      'De antwoorden van vanochtend en de stresslijn';

  @override
  String get enEstimate => 'Schatting';

  @override
  String get enNow => 'nu';

  @override
  String get enByTonight => 'tegen vanavond';

  @override
  String enCaption(int readiness, String bedtime) {
    return 'Begint bij Gereedheid $readiness. Tegen vanavond: met de gedane en nog geplande training, op je gebruikelijke bedtijd, $bedtime.';
  }

  @override
  String enCaptionDone(int readiness, String bedtime) {
    return 'Begint bij Gereedheid $readiness. Tegen vanavond: met de activiteit van vandaag tot nu toe, op je gebruikelijke bedtijd, $bedtime.';
  }

  @override
  String enCaptionNoBedtime(int readiness) {
    return 'Begint bij Gereedheid $readiness. Tegen vanavond verschijnt zodra 3 nachten een gebruikelijke bedtijd geven.';
  }

  @override
  String get enInfoIntro =>
      'Een schatting van wat er nu nog in de tank zit. De dag begint op je Gereedheid en daalt door vier dingen:';

  @override
  String get enInfoReadiness => 'Gereedheid vanochtend';

  @override
  String get enInfoReadinessSub => 'het begin';

  @override
  String get enInfoTraining => 'Training tot nu toe';

  @override
  String enInfoTrainingSub(int strain) {
    return 'Inspanning $strain × 0,45';
  }

  @override
  String get enInfoStress => 'Stress';

  @override
  String enInfoStressSub(int answer) {
    return 'antwoord $answer: alleen 3 en hoger kost punten';
  }

  @override
  String get enInfoStressNone => 'geen check-in vandaag: niets eraf';

  @override
  String get enInfoAwake => 'Uren wakker';

  @override
  String enInfoAwakeSub(String hours) {
    return '$hours u: 2,5 per uur na de eerste 8';
  }

  @override
  String enInfoNow(String time) {
    return 'Nu, $time';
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
    return 'Tegen vanavond is dezelfde som op je gebruikelijke bedtijd, $bedtime, met de Inspanning van wat je trainde en wat nog gepland is: Inspanning $strain, dus $value.';
  }

  @override
  String enInfoTonightDone(String bedtime, int strain, int value) {
    return 'Tegen vanavond is dezelfde som op je gebruikelijke bedtijd, $bedtime, met de Inspanning van de activiteit van vandaag tot nu toe: Inspanning $strain, dus $value.';
  }

  @override
  String get enInfoTonightNone =>
      'Tegen vanavond is dezelfde som op je gebruikelijke bedtijd. Daar zijn minstens 3 nachten met een bedtijd voor nodig.';

  @override
  String get enInfoFoot => 'Een schatting, geen meting.';

  @override
  String get enGotIt => 'Begrepen';

  @override
  String get enInfoLabel => 'Over Energie';

  @override
  String get stTitle => 'Stress, 14 dagen';

  @override
  String stAverage(String value) {
    return 'gemiddeld $value · 1 rustig, 5 erg gestrest';
  }

  @override
  String get stToday => 'Vandaag';

  @override
  String stChartLabel(int count, String average) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Stress over 14 dagen: $count antwoorden, gemiddeld $average',
      one: 'Stress over 14 dagen: 1 antwoord, gemiddeld $average',
    );
    return '$_temp0';
  }

  @override
  String get enNeedsCheckIn => 'Check-in nodig';

  @override
  String get bmRestingHr => 'Rusthartslag';

  @override
  String get bmHrvTitle => 'Hartslagvariabiliteit';

  @override
  String get bmBreathingTitle => 'Ademfrequentie';

  @override
  String get bmTyped => 'ingevoerd';

  @override
  String get bmLogged => 'gelogd';

  @override
  String get bmFromCheckIn => 'Ingevoerd in je ochtendcheck-in';

  @override
  String bmSubHrv(String kind) {
    return '$kind, tijdens slaap';
  }

  @override
  String get bmSubResting => 'Rusthartslag uit de gezondheidsgegevens';

  @override
  String get bmSubNight => 'Tijdens slaap';

  @override
  String get bmSubTemperatureDeviation =>
      'Tijdens slaap, t.o.v. de basislijn van het apparaat';

  @override
  String get bmSubAsleep => 'De hoofdslaap van elke nacht';

  @override
  String get bmSubHealthStore => 'Uit de gezondheidsgegevens';

  @override
  String get bmAboutTitle => 'Over dit getal';

  @override
  String get bmAboutHrv =>
      'HRV verschilt van nacht tot nacht door slaap, training, reizen en stress; de trend zegt meer dan één nacht. Apple Health legt SDNN vast en Android RMSSD, dus vergelijk het alleen met jezelf.';

  @override
  String get bmAboutNightHr =>
      'Je gemiddelde hartslag tijdens je slaap, of de rusthartslag als de nacht er geen heeft. Een paar slagen boven je normaal volgt vaak op een zware dag, een late maaltijd of een korte nacht.';

  @override
  String get bmAboutBreathing =>
      'Ademhalingen per minuut tijdens je slaap, een getal dat bij de meeste mensen stabiel blijft. Een nacht ruim boven je normaal valt meer op dan het getal zelf.';

  @override
  String get bmAboutSpo2 =>
      'Hoeveel zuurstof je bloed vervoert tijdens je slaap, zoals je horloge het meet. Het verschilt weinig van nacht tot nacht, dus vergelijk het met je eigen normaal.';

  @override
  String get bmAboutTemperature =>
      'Je temperatuur tijdens je slaap, zoals het horloge die meet. Kleine verschillen met je eigen normaal zeggen meer dan het getal zelf.';

  @override
  String get bmAboutAsleep =>
      'De slaaptijd in de hoofdslaap van elke nacht, van je horloge of de nacht die je logde. Hij wordt alleen gemarkeerd onder 90% van de slaap die je die nacht nodig had.';

  @override
  String get bmAboutVo2max =>
      'Een schatting van je aerobe conditie, die je horloge maakt uit wandelen, hardlopen en hartslag. Hij verandert langzaam, over weken cardio.';

  @override
  String get bmAboutSteps =>
      'De stappen van elke dag, zoals de gezondheidsgegevens ze tellen. Dagen verschillen veel, dus het gemiddelde zegt meer dan één dag.';

  @override
  String get bmAboutActiveEnergy =>
      'De energie die je met bewegen verbrandt, zonder rust, zoals de gezondheidsgegevens die tellen. Dagen verschillen veel, dus het gemiddelde zegt meer dan één dag.';

  @override
  String bmSevenDay(String value) {
    return '7 dagen: $value';
  }

  @override
  String bmNeeded(String value) {
    return 'nodig $value';
  }

  @override
  String bmNormal(String range) {
    return 'normaal $range';
  }

  @override
  String bmNoNormalYet(int nights) {
    String _temp0 = intl.Intl.pluralLogic(
      nights,
      locale: localeName,
      other: 'Nog geen normaal · $nights van 7 dagen',
      one: 'Nog geen normaal · 1 van 7 dagen',
    );
    return '$_temp0';
  }

  @override
  String bmSpanDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dagen',
      one: '1 dag',
    );
    return '$_temp0';
  }

  @override
  String bmSpanMonths(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count maanden',
      one: '1 maand',
    );
    return '$_temp0';
  }

  @override
  String get bmNoValues => 'Geen waarden in dit bereik.';

  @override
  String get bmLatest => 'laatste';

  @override
  String get bmAverage => 'gemiddeld';

  @override
  String get bmLowest => 'laagste';

  @override
  String get bmHighest => 'hoogste';

  @override
  String get bmDays => 'dagen';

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
          '$count dagen met een waarde, gemiddeld $average, laagste $lowest, hoogste $highest',
      one:
          '1 dag met een waarde, gemiddeld $average, laagste $lowest, hoogste $highest',
    );
    return '$_temp0';
  }

  @override
  String get bmLegendWeek =>
      'Eén balk per week: het gemiddelde van de dagen, weken teruggeteld vanaf de laatste';

  @override
  String get bmLegendNormal =>
      'Je normaal zoals het elke dag was: gemiddelde ± 1 sd van de 60 dagen ervoor';

  @override
  String get bmLegendNeeded =>
      'Vanaf 90% van de slaap die je die nacht nodig had';

  @override
  String get bmLegendWorse => 'Buiten je normaal, aan de slechtere kant';

  @override
  String bmSevenDayAverage(String value) {
    return '7-daags gemiddelde $value';
  }

  @override
  String get bmInRange => 'In je normale bereik';

  @override
  String get bmBelowNormal => 'Onder je normaal';

  @override
  String get bmAboveNormal => 'Boven je normaal';

  @override
  String get bmEnoughSleep => 'Genoeg slaap';

  @override
  String get bmShortOfSleep => 'Minder slaap dan nodig';

  @override
  String get baTitle => 'Biologische leeftijd';

  @override
  String get baEstimate => 'Schatting';

  @override
  String get baSubtitle =>
      'Een schatting uit je slaap, hart en trainingsgewoonten';

  @override
  String get baYears => 'jaar';

  @override
  String get baYr => 'jr';

  @override
  String baYourAge(int age) {
    return 'je leeftijd $age';
  }

  @override
  String baUnderAge(String gap, int age) {
    return '$gap jaar onder je leeftijd van $age';
  }

  @override
  String baOverAge(String gap, int age) {
    return '$gap jaar boven je leeftijd van $age';
  }

  @override
  String baSameAsAge(int age) {
    return 'gelijk aan je leeftijd van $age';
  }

  @override
  String get baCardFoot =>
      'Uit je slaap, hart en trainingsgewoonten van de laatste 30 dagen.';

  @override
  String baTooLittle(int nights, int needed) {
    String _temp0 = intl.Intl.pluralLogic(
      nights,
      locale: localeName,
      other:
          'Nog te weinig voor een schatting: $nights van $needed dagen met een slaapwaarde.',
      one:
          'Nog te weinig voor een schatting: 1 van $needed dagen met een slaapwaarde.',
      zero:
          'Nog te weinig voor een schatting: er zijn $needed dagen met een slaapwaarde nodig.',
    );
    return '$_temp0';
  }

  @override
  String get baNeedsBirthYear =>
      'Je geboortejaar is nodig. Voeg het toe waar je hartslagzones staan.';

  @override
  String get baNeedsBirthYearBody =>
      'Je geboortejaar is nodig. Voeg het toe in Profiel, onder Lichaam.';

  @override
  String get baNeedsBirthYearShort => 'Geboortejaar nodig';

  @override
  String get baAddBirthYear => 'Geboortejaar toevoegen';

  @override
  String baHabitsRead(String gap) {
    return 'Je gewoonten geven $gap.';
  }

  @override
  String baBuiltFrom(String nights, String heart, String checkIns) {
    return 'Uit de laatste 30 dagen: $nights, $heart, $checkIns; training uit de laatste 14 dagen.';
  }

  @override
  String baNights(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count nachten',
      one: '1 nacht',
    );
    return '$_temp0';
  }

  @override
  String baHeartDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dagen met hartgegevens',
      one: '1 dag met hartgegevens',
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
  String get baWhatMoves => 'Wat het beweegt';

  @override
  String get baWillUse => 'Wat het gebruikt';

  @override
  String get baLeftOut => 'niet meegeteld';

  @override
  String get baActivity => 'Activiteit';

  @override
  String get baStrength => 'Krachttraining';

  @override
  String get baStress => 'Stress';

  @override
  String baSleepInput(String hours) {
    return '$hours u per nacht';
  }

  @override
  String baSleepInRange(String hours) {
    return '$hours u per nacht, tussen 7 en 9';
  }

  @override
  String baHeartInput(String bpm) {
    return '$bpm bpm, gemiddelde van 30 dagen';
  }

  @override
  String baHrvInput(String ms, String expected, int age) {
    return '$ms ms t.o.v. $expected verwacht bij $age jaar';
  }

  @override
  String baActivityInput(String minutes) {
    return '$minutes min training per week';
  }

  @override
  String baStrengthInput(String days) {
    return '$days krachtdagen per week';
  }

  @override
  String get baStrengthOne => '1 krachtdag per week';

  @override
  String get baStrengthNone => 'Geen krachtdagen in de laatste 14';

  @override
  String baStressInput(String value) {
    return 'Gemiddelde check-in $value';
  }

  @override
  String get baNeedsSleep => '7 nachten van een horloge of de check-in nodig';

  @override
  String get baNeedsHeart =>
      'Horloge nodig, of een rusthartslag ingevoerd in de check-in';

  @override
  String get baNeedsHrv => 'Horloge nodig, of HRV ingevoerd in de check-in';

  @override
  String get baNeedsStress => 'Check-in nodig';

  @override
  String get baNotEnough => 'Nog te weinig voor een schatting';

  @override
  String baNotEnoughBody(int needed, int have) {
    String _temp0 = intl.Intl.pluralLogic(
      have,
      locale: localeName,
      other:
          'Er zijn minstens $needed dagen met een slaapwaarde nodig. Je hebt er tot nu toe $have.',
      one:
          'Er zijn minstens $needed dagen met een slaapwaarde nodig. Je hebt er tot nu toe 1.',
      zero:
          'Er zijn minstens $needed dagen met een slaapwaarde nodig. Je hebt er geen: koppel gezondheidsgegevens of log je nacht in de ochtendcheck-in.',
    );
    return '$_temp0';
  }

  @override
  String get baCheckInEachMorning => 'Check elke ochtend in';

  @override
  String get baNotMedical =>
      'Geen medisch getal. Het toont hoe je gewoonten veranderen; het zegt niets over je gezondheid.';

  @override
  String get baInfo =>
      'Je kalenderleeftijd plus of min een paar jaar voor elke gewoonte: slaap, rusthartslag, HRV voor je leeftijd, minuten training, krachtdagen en stress uit de check-in, binnen 12 jaar naar beide kanten. Het is een schatting uit je gewoonten van de laatste weken, geen meting.';

  @override
  String get accountWhatSyncs => 'Wat er synchroniseert';

  @override
  String get accountWhatSyncsBody =>
      'Zolang je bent ingelogd: je trainingen met de hartslag van cardio, routines, programma’s, plannen, oefeningen, gyms, notities, instellingen, geboortejaar, lichaamsgewicht en metingen.';

  @override
  String accountWhatSyncsHealth(String covers) {
    return 'Alleen als je het aanzet: gezondheidsgegevens. $covers.';
  }

  @override
  String get accountHealthSync => 'Gezondheidsgegevens synchroniseren';

  @override
  String get accountHealthSyncCovers =>
      'Slaap, hartslag, HRV, ademhaling, zuurstof in het bloed, temperatuur, stappen, actieve energie, VO₂ max, scores en check-ins';

  @override
  String get accountHealthAskTitle => 'Ook gezondheidsgegevens synchroniseren?';

  @override
  String accountHealthAskBody(String store) {
    return 'Je andere apparaten en het web kunnen ze dan tonen. Het gaat om slaap, hartslag, HRV, ademhaling, zuurstof in het bloed, temperatuur, stappen, actieve energie en VO₂ max uit $store, je scores en je ochtendcheck-ins, en het wordt bewaard in je account. Je kunt dit altijd wijzigen in Profiel.';
  }

  @override
  String get accountHealthAskNo => 'Op deze telefoon houden';

  @override
  String get accountHealthOffTitle =>
      'Gezondheidsgegevens synchroniseren niet meer';

  @override
  String get accountHealthOffBody =>
      'Wat al in je account staat, blijft daar. Om het te verwijderen, ga je naar Profiel → Wellness en tik je op Wellnessgegevens verwijderen. Dat verwijdert het ook van deze telefoon.';

  @override
  String get accountHealthOffOpen => 'Naar Wellness';

  @override
  String get fcRow => 'Focus van de app';

  @override
  String get fcWorkouts => 'Trainingen';

  @override
  String get fcWorkoutsAndWellness => 'Trainingen + Wellness';

  @override
  String get fcWellness => 'Wellness';

  @override
  String get fcSheetBody =>
      'Verandert wat de app toont. Je gegevens blijven zoals ze zijn.';

  @override
  String get fcCurrent => 'Huidig';

  @override
  String get fcWorkoutsHint =>
      'Plan en log je training: programma’s, routines, voortgang.';

  @override
  String get fcWorkoutsPrograms => 'Programma’s met weken en RIR-doelen';

  @override
  String get fcWorkoutsSmart => 'Slimme trainingen voor je gym';

  @override
  String get fcWorkoutsProgress => 'Voortgang en records';

  @override
  String get fcAlsoWellness => 'Ook slaap en herstel volgen';

  @override
  String get fcAlsoWellnessHint =>
      'Gereedheid, slaap en energie van je horloge of een ochtendcheck-in. Voegt een tabblad Wellness toe.';

  @override
  String get fcKeepWellness => 'Tabblad Wellness houden';

  @override
  String get fcKeepWellnessHint =>
      'Gereedheid, slaap en trends blijven zoals ze nu zijn.';

  @override
  String get fcWellnessHint =>
      'Elke dag slaap, gereedheid en energie, zonder trainingen te loggen.';

  @override
  String get fcWellnessSleep => 'Slaap en bedtijd';

  @override
  String get fcWellnessReadiness => 'Gereedheid uit HRV en hartslag';

  @override
  String get fcWellnessCheckIn => 'Een ochtendcheck-in in 3 tikken';

  @override
  String get fcSwitch => 'Wisselen';

  @override
  String get fcConfirmTitle => 'Overstappen op Wellness?';

  @override
  String get fcConfirmBody =>
      'De tabbladen Trainingen en Voortgang worden verborgen. Je trainingen, routines, programma’s en geschiedenis blijven bewaard en blijven synchroniseren. Je kunt altijd terug en alles staat waar je het achterliet.';

  @override
  String get fcConfirmNothingDeleted => 'Er wordt niets verwijderd.';

  @override
  String get fcBusyTitle => 'Er is een training bezig';

  @override
  String get fcBusyBody =>
      'Rond de lopende training eerst af of gooi hem weg: hij hoort bij de tabbladen die worden verborgen.';

  @override
  String get fcBusyOpen => 'Training openen';

  @override
  String get fcBusyClose => 'Sluiten';

  @override
  String get fcWellnessIsFocus => 'Wellness is de focus van deze app';

  @override
  String get fcWellnessIsFocusHint =>
      'Altijd aan zolang de focus van de app Wellness is';

  @override
  String get fcChange => 'Wijzigen';

  @override
  String get fcBodyGroup => 'Lichaam';

  @override
  String get fcBodyWeight => 'Lichaamsgewicht en metingen';

  @override
  String get fcBodyWeightNone => 'Nog geen wegingen';

  @override
  String get obWelcomeName => 'Sore Today';

  @override
  String get obWelcomeLine => 'Train, rust en herstel op je eigen cijfers.';

  @override
  String get obGetStarted => 'Aan de slag';

  @override
  String get obFocusTitle => 'Wat wil je met Sore Today?';

  @override
  String get obFocusNote => 'Je kunt dit altijd wijzigen in Profiel.';

  @override
  String get obConnectWellnessBody =>
      'Sore Today leest je slaap, hartslag, HRV en activiteit. Er wordt niets teruggeschreven.';

  @override
  String get obReadSleep => 'Slaap';

  @override
  String get obReadSleepHint => 'Fasen, bedtijd en opstaan';

  @override
  String get obReadHeart => 'Hartslag en HRV';

  @override
  String get obReadHeartHint => 'Gereedheid t.o.v. je eigen normaal';

  @override
  String get obReadActivity => 'Stappen en trainingen';

  @override
  String get obReadActivityHint => 'Activiteit op Vandaag, Inspanning';

  @override
  String get obReadBody => 'Ademhaling, zuurstof, temperatuur';

  @override
  String get obReadBodyHint =>
      'Vroege waarschuwingen, als je horloge ze vastlegt';

  @override
  String get obConnectNote =>
      'De laatste 90 dagen worden één keer gelezen, zodat je cijfers met geschiedenis beginnen.';

  @override
  String get obCheckInWellnessBody =>
      'Drie snelle vragen. Voeg zonder horloge ook je bedtijd toe: via de check-in kent Sore Today je nacht.';

  @override
  String get obSleepGoalTitle => 'Je slaapdoel';

  @override
  String get obSleepGoalBody =>
      'Bepaalt hoeveel slaap je nodig hebt en je bedtijd elke avond.';

  @override
  String get obSleepGoalSteps => '6 tot 10 uur, in stappen van 15 minuten';

  @override
  String get obSleepGoalNote =>
      'Zware dagen voegen iets toe aan wat je nodig hebt, dus sommige nachten vragen meer dan het doel.';

  @override
  String get obSleepGoalLess => 'Minder slaap';

  @override
  String get obSleepGoalMore => 'Meer slaap';

  @override
  String get obReadyTitle => 'Je bent klaar';

  @override
  String get obReadyBody => 'Dit wordt ingevuld, en wanneer.';

  @override
  String get obReadyReading => '90 dagen slaap- en hartgegevens worden gelezen';

  @override
  String get obReadyReadingHint => 'Je kunt intussen verder';

  @override
  String get obReadyRead => '90 dagen slaap- en hartgegevens gelezen';

  @override
  String get obReadyReadHint => 'Je geschiedenis staat erin';

  @override
  String get obReadyHealth => 'Slaap- en hartgegevens';

  @override
  String get obReadyCheckIn => 'Eerste check-in morgenochtend';

  @override
  String get obReadyCheckInHint => 'Of nu, om afgelopen nacht te loggen';

  @override
  String get obReadyNormal => 'Je normaal leren kost ongeveer een week';

  @override
  String get obReadyNormalHint =>
      'Gereedheid vergelijkt je met jezelf, vanaf 7 nachten';

  @override
  String get obOpenToday => 'Vandaag openen';

  @override
  String get wlSyncHintWellness =>
      'Leest slaap-, hart- en activiteitsgegevens; vraagt het voordat er iets wordt teruggeschreven';

  @override
  String get wtFirstTitle => 'Je eerste ochtend is morgen';

  @override
  String get wtFirstBodyWatch =>
      'Draag je horloge vannacht. Dit wordt ingevuld, en wanneer.';

  @override
  String get wtCheckInNow => 'Nu inchecken';

  @override
  String get wtNoNightTitle => 'Afgelopen nacht is nog niet binnen';

  @override
  String wtNoNightBodyWatch(String store) {
    return 'Hij komt binnen als je horloge met $store synchroniseert.';
  }

  @override
  String get wtNoNightBodyCheckIn =>
      'Check in om afgelopen nacht te loggen en je cijfer van vandaag te krijgen.';

  @override
  String get wtSetupEyebrow => 'Aan de slag';

  @override
  String get wtSetupTitle => 'Kies hoe Sore Today je dag leert kennen';

  @override
  String get wtSetupBody =>
      'Eén is genoeg. Samen geven ze het volledigste beeld.';

  @override
  String wtSetupConnect(String store) {
    return '$store koppelen';
  }

  @override
  String get wtSetupConnectHint =>
      'Slaap, hartslag, HRV en stappen van je horloge of telefoon';

  @override
  String get wtSetupCheckIn => 'Ochtendcheck-in aanzetten';

  @override
  String get wtSetupCheckInHint =>
      'Drie tikken per dag, zonder horloge ook je bedtijd';

  @override
  String get wtFeelTitle => 'Hoe voel je je vanochtend?';

  @override
  String get wtFeelBody => 'Drie tikken. Het cijfer wordt bijgewerkt.';

  @override
  String get wtFactSleep => 'Slaap';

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
  String get wtFactNightHr => 'Nachthartslag';

  @override
  String wtFactNightHrValue(int value) {
    return '$value bpm';
  }

  @override
  String get wtFactRested => 'Uitgerust';

  @override
  String get wtFactStress => 'Stress';

  @override
  String get wtLineBodySignals =>
      'Je lichaam geeft tekenen van belasting. Houd het vandaag rustig en ga vroeg slapen.';

  @override
  String get wtLineLow =>
      'Lage gereedheid. Een lichte dag en vroeg naar bed helpen het meest.';

  @override
  String get wtLineOverreaching =>
      'Een grote week achter je. Herstel gaat vandaag voor.';

  @override
  String wtLineSleepDebt(String time) {
    return 'Je komt slaap tekort. Probeer om $time in bed te liggen.';
  }

  @override
  String get wtLineSleepDebtNoTime =>
      'Je komt slaap tekort. Vroeg naar bed helpt het meest.';

  @override
  String get wtLineBouncedBack => 'Weer hoog. Een goede dag om harder te gaan.';

  @override
  String get wtTonight => 'Vannacht';

  @override
  String wtInBedBy(String time) {
    return 'In bed om $time';
  }

  @override
  String wtNeedTonight(String time) {
    return '$time slaap';
  }

  @override
  String wtTonightFor(String time) {
    return 'voor $time slaap';
  }

  @override
  String wtTonightDebt(String time) {
    return 'schuld $time';
  }

  @override
  String get wtTonightNoDebt => 'geen slaapschuld';

  @override
  String get wtActivity => 'Activiteit vandaag';

  @override
  String get wtSteps => 'Stappen';

  @override
  String get wtActiveEnergy => 'Actieve energie';

  @override
  String get wtKcal => 'kcal';

  @override
  String wtStrainSoFar(int value) {
    return 'Inspanning $value';
  }

  @override
  String get wtLogActivity => 'Activiteit loggen';

  @override
  String get wtBody => 'Lichaam';

  @override
  String get wtSoreness => 'Spierpijn';

  @override
  String get wtYourCheckIn => 'je check-in';

  @override
  String get wtBodyWeight => 'Lichaamsgewicht';

  @override
  String get wtNoWeight => 'Nog geen weging';

  @override
  String get wtWeek => 'Deze week';

  @override
  String get wtWeekKey => 'Stip: Gereedheid · getal: uren slaap';

  @override
  String get wtConnectTitle => 'Gemeten slaap- en hartgegevens';

  @override
  String wtConnectBody(String store) {
    return 'Koppel $store om slaapfasen, HRV en stappen van je horloge of telefoon toe te voegen.';
  }

  @override
  String get wtConnect => 'Koppelen';

  @override
  String get wtNotNow => 'Niet nu';

  @override
  String get wtOpenTitle => 'Er staat nog een training open';

  @override
  String wtOpenBody(String name) {
    return '$name is bezig. Beëindig hem om hem in je geschiedenis op te slaan; in de focus Wellness blijven trainingen verborgen.';
  }

  @override
  String get wtTrackLive => 'Volg het live in de focus Trainingen';

  @override
  String get wtTonightSetting => 'Vannacht';

  @override
  String get wtTonightSettingHint => 'Je bedtijd en slaapschuld voor vannacht';

  @override
  String get wtActivitySetting => 'Activiteit vandaag';

  @override
  String get wtActivitySettingHint =>
      'Stappen, actieve energie en de sessies van vandaag';

  @override
  String get wtrOverline => 'Trends en geschiedenis';

  @override
  String wtrAverageDays(int days) {
    return 'Gemiddelde over $days dagen';
  }

  @override
  String wtrAverageMonths(int months) {
    return 'Gemiddelde over $months maanden';
  }

  @override
  String wtrNormal(int low, int high) {
    return 'normaal $low–$high';
  }

  @override
  String get wtrNoneInRange => 'Geen dagen in dit bereik';

  @override
  String get wtrOneDay => 'De lijn begint bij een tweede dag';

  @override
  String get wtrSleepScore => 'Slaapscore';

  @override
  String wtrActiveDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count actieve dagen',
      one: '1 actieve dag',
      zero: 'Geen training',
    );
    return '$_temp0';
  }

  @override
  String get wtrSleepTiming => 'Slaaptijden';

  @override
  String get wtrSleepTimingDetail => 'van bedtijd tot opstaan';

  @override
  String wtrAsleepAgainst(String asleep, String needed) {
    return '$asleep geslapen · $needed nodig';
  }

  @override
  String get wtrNoNights => 'Geen nachten in dit bereik';

  @override
  String wtrBedtimeSpread(int minutes) {
    return 'Bedtijd ±$minutes min';
  }

  @override
  String wtrWakeSpread(int minutes) {
    return 'Opstaan ±$minutes min';
  }

  @override
  String wtrBankShort(String time) {
    return 'Slaapbank $time tekort';
  }

  @override
  String wtrBankAhead(String time) {
    return 'Slaapbank $time voor';
  }

  @override
  String get wtrBankEven => 'Slaapbank in balans';

  @override
  String get wtrCheckIn => 'Check-in';

  @override
  String get wtrCheckInDetail => '1 = laag · 5 = hoog';

  @override
  String get wtrBodyNote => 'Gewicht, metingen, foto’s';

  @override
  String get wtrLatest => 'laatste';

  @override
  String get wtrDays => 'Dagen';

  @override
  String wtrDayScores(String readiness, String sleep) {
    return 'G $readiness · S $sleep';
  }

  @override
  String wtrDayScoresSpoken(String readiness, String sleep) {
    return 'Gereedheid $readiness, Slaap $sleep';
  }

  @override
  String get wtrCheckedIn => 'Ingecheckt';

  @override
  String get wtrNoCheckIn => 'Geen check-in';

  @override
  String wtrShowAll(int count) {
    return 'Alle $count tonen';
  }

  @override
  String get wtrDaySubtitle => 'Een dag uit de geschiedenis';

  @override
  String get wtrActivity => 'Activiteit';

  @override
  String wtrSteps(String steps) {
    return '$steps stappen';
  }

  @override
  String wtrKcal(String kcal) {
    return '$kcal kcal';
  }

  @override
  String coachManagesPlan(String coach) {
    return '$coach beheert je plan';
  }

  @override
  String get coachManagesPlanBody =>
      'Je coach wijzigt je programma’s, routines en geplande trainingen. Jij logt trainingen en doorloopt het programma zoals altijd.';

  @override
  String get coachPlanReadOnly => 'Alleen je coach kan dit wijzigen';

  @override
  String coachChangeNotKept(String coach) {
    return 'Wijziging niet bewaard: $coach beheert je plan';
  }

  @override
  String get coachChangeNotKeptNoName =>
      'Wijziging niet bewaard: je coach beheert je plan';

  @override
  String get obServerTitle => 'Waar je gegevens staan';

  @override
  String get obServerHint =>
      'Je kunt dit later wijzigen in Instellingen, Account.';

  @override
  String get serverDeviceOnly => 'Alleen dit apparaat';

  @override
  String get serverDeviceOnlyHint =>
      'Geen account. Je training blijft op deze telefoon; een back-upbestand houdt hem veilig.';

  @override
  String get serverDefault => 'Sore Today-server';

  @override
  String get serverDefaultHint =>
      'Synchroniseren tussen apparaten, het webportaal, MCP en de API. Hierna log je in.';

  @override
  String get serverOther => 'Andere server';

  @override
  String get serverOtherHint =>
      'Een Sore Today-server die iemand anders beheert. Je voert het adres in.';

  @override
  String serverOtherCurrent(String name, String host) {
    return '$name · $host';
  }

  @override
  String get serverAddressTitle => 'Serveradres';

  @override
  String get serverAddressBody =>
      'Het adres van de API van de server, zoals de beheerder het je gaf.';

  @override
  String get serverAddressHint => 'soretoday.example.com';

  @override
  String get serverAddressCheck => 'Server controleren';

  @override
  String serverConfirmTitle(String name) {
    return 'Verbinden met $name?';
  }

  @override
  String serverConfirmBody(String host) {
    return 'Op $host komen je account en de training die je synchroniseert. Hierna log je daar in.';
  }

  @override
  String get serverConfirm => 'Koppelen';

  @override
  String get serverBack => 'Terug';

  @override
  String get serverProblemEmpty => 'Voer het adres van de server in.';

  @override
  String get serverProblemInvalid => 'Dit is geen serveradres.';

  @override
  String get serverProblemInsecure =>
      'Deze server gebruikt geen https. Alleen beveiligde servers kunnen worden toegevoegd.';

  @override
  String get serverProblemUnreachable =>
      'Op dit adres antwoordde geen Sore Today-server.';

  @override
  String get serverProblemTooNew =>
      'Deze server heeft een nieuwere versie van de app nodig. Werk Sore Today bij en probeer het opnieuw.';

  @override
  String get serverProblemTooOld =>
      'Op deze server draait een versie van Sore Today die deze app niet meer ondersteunt.';

  @override
  String get serverProblemNoSignIn => 'Deze server laat de app niet inloggen.';

  @override
  String serverSwitchTitle(String name) {
    return '$name verlaten?';
  }

  @override
  String serverSwitchBody(String name) {
    return 'Je wordt uitgelogd bij $name. Je training blijft op deze telefoon en gaat naar de nieuwe plek zodra je daar inlogt.';
  }

  @override
  String serverSwitchToDeviceBody(String name) {
    return 'Je wordt uitgelogd bij $name. Je training blijft op deze telefoon en er wordt niets meer gesynchroniseerd. Wat $name al heeft, blijft daar.';
  }

  @override
  String get serverSwitch => 'Wisselen';

  @override
  String serverSignInTitle(String name) {
    return 'Inloggen bij $name';
  }

  @override
  String get serverSignInBody =>
      'Je training op deze telefoon gaat omhoog zodra je bent ingelogd.';

  @override
  String get serverSignInLater => 'Niet nu';

  @override
  String get accountServerTitle => 'Waar je gegevens staan';

  @override
  String get serverPageIntro =>
      'Eén plek tegelijk. Wisselen logt je uit bij de oude server; je training blijft op deze telefoon.';

  @override
  String get accountSyncNotAllowed =>
      'Dit account synchroniseert niet met deze server. Je training blijft op deze telefoon.';

  @override
  String accountNotAllowedOpen(String name) {
    return 'Accountpagina van $name openen';
  }

  @override
  String get shareLinkProgram => 'Link naar programma';

  @override
  String get shareLinkRoutines => 'Link naar routines';

  @override
  String get shareMyLinks => 'Mijn links';

  @override
  String get sharePasteLink => 'Link openen';

  @override
  String linkSheetTitle(String name) {
    return 'Link naar “$name”';
  }

  @override
  String get linkMaking => 'Link wordt gemaakt…';

  @override
  String get linkCopy => 'Kopiëren';

  @override
  String get linkCopied => 'Link gekopieerd';

  @override
  String get linkShare => 'Link delen';

  @override
  String get linkListed => 'In de openbare bibliotheek zetten';

  @override
  String get linkListedOn => 'Iedereen kan hem in de bibliotheek vinden.';

  @override
  String get linkListedOff => 'Alleen mensen met de link kunnen hem openen.';

  @override
  String linkSnapshot(String date) {
    return 'Toont het plan zoals het was op $date';
  }

  @override
  String get linkRefresh => 'Vernieuwen';

  @override
  String get linkRefreshed => 'De link toont het plan zoals het nu is';

  @override
  String get linkRevoke => 'Link intrekken';

  @override
  String linkRevokeTitle(String name) {
    return 'De link naar “$name” intrekken?';
  }

  @override
  String get linkRevokeBody =>
      'De pagina werkt niet meer voor iedereen die de link heeft. Al toegevoegde plannen blijven waar ze zijn.';

  @override
  String get linkRevoked => 'Link ingetrokken';

  @override
  String get linkNeedsAccount =>
      'Links staan op een server. Log in op een account om er een te maken, of deel het plan als bestand.';

  @override
  String get linkNotAllowed =>
      'Dit account mag niet publiceren op deze server. Je kunt het plan nog steeds als bestand delen.';

  @override
  String get linkShareFile => 'Als bestand delen';

  @override
  String get linkFailed =>
      'De link kon niet worden gemaakt. Controleer je verbinding en probeer het opnieuw.';

  @override
  String get linkNotOnServer =>
      'Dit plan staat nog niet op de server. Wacht tot het is gesynchroniseerd en probeer het opnieuw.';

  @override
  String get linkQrLabel => 'QR-code van de link';

  @override
  String get myLinksIntro =>
      'Openbare links naar je plannen. Iedereen met een link kan de pagina openen en het plan toevoegen.';

  @override
  String get myLinksEmpty => 'Nog geen links';

  @override
  String get myLinksListed => 'In de bibliotheek';

  @override
  String get myLinksLinkOnly => 'Alleen link';

  @override
  String get myLinksFailed => 'Je links konden niet worden geladen.';

  @override
  String get pasteLinkTitle => 'Gedeeld plan openen';

  @override
  String get pasteLinkBody =>
      'Plak de link die iemand je stuurde. Het werkt voor een plan op elke Sore Today-server.';

  @override
  String get pasteLinkHint => 'https://…/p/…';

  @override
  String get pasteLinkPaste => 'Plakken';

  @override
  String get pasteLinkOpen => 'Openen';

  @override
  String get pasteLinkInvalid => 'Dit is geen link naar een gedeeld plan.';

  @override
  String get sharedPlanTitle => 'Gedeeld plan';

  @override
  String sharedPlanBy(String author) {
    return 'Door $author';
  }

  @override
  String sharedPlanWeeks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count weken',
      one: '1 week',
    );
    return '$_temp0';
  }

  @override
  String get sharedPlanAdd => 'Aan mijn plannen toevoegen';

  @override
  String get sharedPlanAddBody =>
      'Er komt een kopie bij je plannen. Een routine of programma dat je eerder via deze link toevoegde, wordt bijgewerkt.';

  @override
  String get sharedPlanManaged =>
      'Je coach beheert je plan en voegt er dus de plannen aan toe. Stuur je coach deze link.';

  @override
  String get sharedPlanGone =>
      'Deze link werkt niet meer. De eigenaar heeft hem weggehaald, of er zit een typfout in het adres.';

  @override
  String get sharedPlanUnreachable =>
      'Het plan kon niet worden geladen. Controleer je verbinding en probeer het opnieuw.';

  @override
  String get sharedPlanUnsupported =>
      'Dit plan heeft een nieuwere versie van de app nodig.';

  @override
  String get sharedPlanRetry => 'Opnieuw proberen';

  @override
  String get sharedPlanReport => 'Dit plan melden';

  @override
  String sharedPlanReportByHand(String address) {
    return 'Geen mail-app gevonden. Schrijf naar $address';
  }

  @override
  String get myLinksProgram => 'Programma';

  @override
  String get myLinksRoutines => 'Routines';

  @override
  String get linkWhoSees => 'Wie hem kan openen';

  @override
  String dayNoteFrom(String coach) {
    return 'Notitie van $coach';
  }

  @override
  String get dayNoteFromCoach => 'Notitie van je coach';

  @override
  String get dayNoteMarkRead => 'Als gelezen markeren';

  @override
  String get dayNoteRead => 'Gelezen';

  @override
  String get coachModeTitle => 'Ik ben coach';

  @override
  String get coachModeHint =>
      'Toont hier je klanten, met hun plannen, meldingen en uitnodigingslinks';

  @override
  String coachModeOnWithClients(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Aan zolang je $count klanten coacht',
      one: 'Aan zolang je 1 klant coacht',
    );
    return '$_temp0';
  }

  @override
  String get coachPageTitle => 'Je coach';

  @override
  String get coachPageRow => 'Coach';

  @override
  String coachSince(String date) {
    return 'Je coach sinds $date';
  }

  @override
  String get coachTodayNote => 'Vandaag';

  @override
  String get coachNoNoteToday => 'Geen notitie voor vandaag.';

  @override
  String get coachEnd => 'Coaching beëindigen';

  @override
  String coachEndTitle(String coach) {
    return 'Coaching met $coach beëindigen?';
  }

  @override
  String get coachEndBody =>
      'Je coach heeft geen toegang meer tot je training en krijgt bericht. Je plan en trainingen blijven zoals ze zijn.';

  @override
  String get coachEnded => 'Coaching beëindigd';

  @override
  String get coachEndFailed =>
      'De coaching kon niet worden beëindigd. Controleer de verbinding en probeer het opnieuw.';

  @override
  String get inviteTitle => 'Uitnodiging voor coaching';

  @override
  String inviteFrom(String coach) {
    return '$coach wil je coachen';
  }

  @override
  String get inviteBody =>
      'Je coach plant je trainingen en ziet je training en lichaamsgewicht. Slaap, gereedheid, check-ins en lichaamsmetingen blijven privé.';

  @override
  String get inviteAccept => 'Accepteren';

  @override
  String inviteAccepted(String coach) {
    return '$coach is nu je coach';
  }

  @override
  String get inviteInvalid =>
      'Deze uitnodiging is niet meer geldig. Vraag je coach om een nieuwe link.';

  @override
  String get inviteNeedsAccount =>
      'Log in op je account in Instellingen om de uitnodiging te accepteren.';

  @override
  String get inviteOwn => 'Dit is je eigen uitnodigingslink.';

  @override
  String programStartsOn(String date) {
    return 'Begint $date';
  }

  @override
  String get programNotStarted => 'Programma nog niet begonnen';

  @override
  String get startProgramNow => 'Nu starten';

  @override
  String get startProgramNowHint => 'Begin er vandaag al aan';

  @override
  String linkChooseButton(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Link naar $count routines',
      one: 'Link naar 1 routine',
      zero: 'Kies routines',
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
  String get settingsAboutSource => 'Broncode';

  @override
  String settingsAboutSourceHint(String address) {
    return 'AGPL-3.0 · $address';
  }

  @override
  String liveRecordNotice(String exercise, String weight) {
    return 'Nieuw record · $exercise · $weight';
  }

  @override
  String get liveRecordExercise => 'deze oefening';

  @override
  String get liveRecordMedal => 'Persoonlijk record';

  @override
  String get exRepRecords => 'Records per herhaling';

  @override
  String get exRepRecordsHint =>
      'Het zwaarste gewicht voor elk aantal herhalingen. Een set telt voor zijn herhalingen en elk lager aantal.';

  @override
  String exRepRecordFrom(int reps) {
    return 'uit $reps herh.';
  }

  @override
  String get histDoAgain => 'Nog eens doen';

  @override
  String get workoutNoteAdd => 'Notitie bij deze training toevoegen';

  @override
  String get workoutNoteTitle => 'Trainingsnotitie';

  @override
  String get workoutNoteHint =>
      'Hoe het ging, wat je volgende keer anders doet';

  @override
  String get workoutNoteSave => 'Notitie opslaan';

  @override
  String get rtRoutineNote => 'Routinenotitie';

  @override
  String get rtRoutineNoteHint =>
      'Staat bovenaan elke training van deze routine';

  @override
  String get coachClientsRow => 'Klanten';

  @override
  String coachClientsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count klanten',
      one: '1 klant',
      zero: 'Nog geen klanten',
    );
    return '$_temp0';
  }

  @override
  String get coachClientsTitle => 'Klanten';

  @override
  String get coachClientsEmpty =>
      'Nog geen klanten. Stuur een uitnodigingslink via Coaching op het web.';

  @override
  String get coachOffline =>
      'Geen verbinding. Je ziet wat het laatst is geladen.';

  @override
  String get coachOfflineEmpty =>
      'Geen verbinding. Je klanten worden geladen van de server van je account.';

  @override
  String get coachActivity => 'Activiteit';

  @override
  String get coachActivityEmpty => 'Niets in de laatste 14 dagen.';

  @override
  String coachFeedFinished(String client, String title) {
    return '$client heeft $title afgerond';
  }

  @override
  String coachFeedMissed(String client, String title) {
    return '$client heeft $title gemist';
  }

  @override
  String get coachFeedMissedSession => 'een geplande training';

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
    return 'Laatste: $title, $when';
  }

  @override
  String get coachNoWorkoutYet => 'Nog geen training';

  @override
  String coachWeekDone(int done, int planned) {
    return '$done van $planned gedaan deze week';
  }

  @override
  String coachWeekDoneUnplanned(int done) {
    String _temp0 = intl.Intl.pluralLogic(
      done,
      locale: localeName,
      other: '$done trainingen deze week',
      one: '1 training deze week',
      zero: 'Deze week niets gedaan',
    );
    return '$_temp0';
  }

  @override
  String coachProgramWeek(String name, int week, int weeks) {
    return '$name · week $week van $weeks';
  }

  @override
  String coachProgramWeekOpen(String name, int week) {
    return '$name · week $week';
  }

  @override
  String get coachProgramPaused => 'Gepauzeerd';

  @override
  String get coachProgramEndsSoon => 'Eindigt binnenkort';

  @override
  String get coachNoProgram => 'Er loopt geen programma';

  @override
  String get clientThisWeek => 'Deze week';

  @override
  String get clientRecentWorkouts => 'Recente trainingen';

  @override
  String get clientNoRecentWorkouts =>
      'Geen afgeronde trainingen in de laatste vijf weken.';

  @override
  String get clientWorkoutOpen => 'Niet afgerond';

  @override
  String get clientDayMissed => 'Gemist';

  @override
  String get clientNoteUnread => 'Nog niet gelezen';

  @override
  String get clientAddDayNote => 'Notitie toevoegen';

  @override
  String get clientPrivateNotes => 'Privénotities';

  @override
  String get clientPrivateNotesHint => 'Alleen jij ziet deze.';

  @override
  String get clientAddPrivateNote => 'Privénotitie toevoegen';

  @override
  String get clientNoPrivateNotes => 'Nog geen privénotities.';

  @override
  String dayNoteEditorTitle(String day) {
    return 'Notitie voor $day';
  }

  @override
  String dayNoteEditorHint(String client) {
    return 'Wat moet $client voor deze dag weten?';
  }

  @override
  String get dayNoteDelete => 'Notitie verwijderen';

  @override
  String get privateNoteEditorTitle => 'Privénotitie';

  @override
  String get privateNoteEditorHint => 'Alleen jij ziet deze notitie';

  @override
  String get privateNoteDelete => 'Notitie verwijderen';

  @override
  String get coachSaveFailed =>
      'Niet opgeslagen. Controleer de verbinding en probeer het opnieuw.';

  @override
  String get clientEnd => 'Coaching beëindigen';

  @override
  String clientEndTitle(String name) {
    return 'Coaching van $name beëindigen?';
  }

  @override
  String get clientEndBody =>
      'Plan en training blijven van de klant. Jij ziet ze niet meer en kunt het plan niet meer wijzigen, en de klant krijgt bericht.';

  @override
  String clientEnded(String name) {
    return 'Je coacht $name niet meer';
  }

  @override
  String get clientWorkout => 'Training';

  @override
  String get clientExercise => 'Oefening';

  @override
  String get clientExerciseSkipped => 'Overgeslagen';

  @override
  String clientExercises(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count oefeningen',
      one: '1 oefening',
      zero: 'Geen oefeningen',
    );
    return '$_temp0';
  }

  @override
  String get clientNoExercises => 'Geen oefeningen';

  @override
  String get clientNoSets => 'Geen sets gelogd';

  @override
  String clientSets(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count sets',
      one: '1 set',
      zero: 'Geen sets',
    );
    return '$_temp0';
  }

  @override
  String clientWorkSets(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count werksets',
      one: '1 werkset',
    );
    return '$_temp0';
  }

  @override
  String clientSetRir(String rir) {
    return 'RIR $rir';
  }

  @override
  String get clientRecordHeaviest => 'Zwaarste gewicht';

  @override
  String get clientRecordOneRepMax => 'Beste geschatte 1RM';

  @override
  String get clientRecordReps => 'Meeste herhalingen';

  @override
  String get clientRecordVolume => 'Beste volume in een training';

  @override
  String get clientRecordTime => 'Langste tijd';

  @override
  String get clientRecordDistance => 'Langste afstand';

  @override
  String get clientMonth => 'Maand';

  @override
  String get clientMonthBack => 'Vorige maand';

  @override
  String get clientMonthNext => 'Volgende maand';

  @override
  String get clientLegendDone => 'Klaar';

  @override
  String get clientLegendNote => 'Notitie';

  @override
  String get clientPlanSession => 'Training plannen';

  @override
  String get clientPlanTitle => 'Plan';

  @override
  String clientPlanOf(String name) {
    return 'Plan van $name';
  }

  @override
  String get clientPlanLoading => 'Programma’s en routines';

  @override
  String clientPlanCounts(int programs, int routines) {
    String _temp0 = intl.Intl.pluralLogic(
      programs,
      locale: localeName,
      other: '$programs programma’s',
      one: '1 programma',
      zero: 'Geen programma’s',
    );
    String _temp1 = intl.Intl.pluralLogic(
      routines,
      locale: localeName,
      other: '$routines routines',
      one: '1 routine',
      zero: 'geen routines',
    );
    return '$_temp0 · $_temp1';
  }

  @override
  String clientFollowing(String program) {
    return 'Volgt $program';
  }

  @override
  String get clientFollowingNow => 'Volg je nu';

  @override
  String get clientPrograms => 'Programma’s';

  @override
  String get clientRoutines => 'Routines';

  @override
  String get clientNoPrograms => 'Geen programma’s';

  @override
  String get clientNoRoutines => 'Geen routines';

  @override
  String get clientFolderEmpty => 'Geen routines in deze map';

  @override
  String clientProgramShape(int weeks, int days) {
    String _temp0 = intl.Intl.pluralLogic(
      weeks,
      locale: localeName,
      other: '$weeks weken',
      one: '1 week',
      zero: 'Geen weken ingesteld',
    );
    String _temp1 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days dagen',
      one: '1 dag',
    );
    return '$_temp0 · $_temp1';
  }

  @override
  String get clientPlanEditHint =>
      'Wil je de inhoud van een programma of routine wijzigen, bewerk dan je eigen kopie en geef die opnieuw. De kopie van de klant wordt bijgewerkt, niet verdubbeld.';

  @override
  String get clientRemove => 'Uit plan verwijderen';

  @override
  String clientRemoveTitle(String name) {
    return '$name verwijderen?';
  }

  @override
  String get clientRemoveBody =>
      'Het verdwijnt uit het plan van de klant. Trainingen die ermee zijn gedaan, blijven.';

  @override
  String clientRemoved(String name) {
    return '$name verwijderd';
  }

  @override
  String get clientRunTitle => 'Programma';

  @override
  String clientRunCycle(int cycle) {
    return 'Cyclus $cycle';
  }

  @override
  String clientRunStarted(String day) {
    return 'begonnen $day';
  }

  @override
  String clientRunStarts(String day) {
    return 'begint $day';
  }

  @override
  String get clientRunPaused => 'gepauzeerd';

  @override
  String get clientRunPause => 'Pauze';

  @override
  String get clientRunResume => 'Hervatten';

  @override
  String get clientRunStop => 'Stoppen';

  @override
  String get clientRunPausedDone => 'Programma gepauzeerd';

  @override
  String get clientRunResumed => 'Programma hervat';

  @override
  String get clientRunStopped => 'Programma gestopt';

  @override
  String get clientRunStartTitle => 'Programma starten';

  @override
  String get clientRunSwitchTitle => 'Wisselen naar een ander programma';

  @override
  String get clientRunProgram => 'Programma';

  @override
  String get clientRunStartsOn => 'Begint op';

  @override
  String get clientRunRestart => 'Vanaf week 1';

  @override
  String get clientRunStart => 'Start';

  @override
  String get clientRunSwitch => 'Wisselen';

  @override
  String get clientRunStartedDone => 'Programma gestart';

  @override
  String get coachAccept => 'Accepteren';

  @override
  String get coachDecline => 'Afwijzen';

  @override
  String get coachAccepted => 'Verzoek geaccepteerd';

  @override
  String get coachDeclined => 'Verzoek afgewezen';

  @override
  String get coachWithdraw => 'Intrekken';

  @override
  String get coachWithdrawn => 'Verzoek ingetrokken';

  @override
  String get coachRequestsIncoming => 'Verzoeken aan jou';

  @override
  String get coachRequestsSent => 'Verzoeken die je stuurde';

  @override
  String coachRequestFrom(String coach) {
    return '$coach wil je coachen';
  }

  @override
  String coachRequestTo(String client) {
    return 'Wacht op antwoord van $client';
  }

  @override
  String get coachRequestExists =>
      'Er bestaat al een verzoek of koppeling met dit lid';

  @override
  String get coachRequestGone => 'Dit verzoek is al beantwoord';

  @override
  String get coachCycle => 'Je coacht deze persoon al';

  @override
  String get coachMemberNotFound => 'Geen lid heeft die ID';

  @override
  String get coachMemberInvalid => 'Dat is geen lid-ID';

  @override
  String get coachMemberSelf => 'Dat is je eigen lid-ID';

  @override
  String get coachMemberHasCoach => 'Dit lid heeft al een coach';

  @override
  String get coachOfflineChange => 'Geen verbinding. Er is niets gewijzigd.';

  @override
  String get coachGivePlan => 'Plan geven';

  @override
  String get coachInvite => 'Uitnodigen';

  @override
  String get coachInviteLink => 'Uitnodigingslink';

  @override
  String get coachInviteLinkHint =>
      'Toon de QR-code of stuur de link. Wie hem ingelogd opent, wordt na bevestiging je klant.';

  @override
  String get coachInviteMake => 'Uitnodigingslink maken';

  @override
  String get coachInvitesOpen => 'Open links';

  @override
  String coachInviteDates(String made, String ends) {
    return 'Gemaakt $made · eindigt $ends';
  }

  @override
  String get coachInviteRevoke => 'Intrekken';

  @override
  String get coachInviteRevoked => 'Link ingetrokken';

  @override
  String get coachInviteMember => 'Op lid-ID';

  @override
  String get coachInviteMemberHint =>
      'Vraag de sporter om de lid-ID in hun Profiel. Ze beantwoorden het verzoek in de app of op het web.';

  @override
  String get coachInviteSend => 'Verzoek sturen';

  @override
  String get coachInviteSent => 'Verzoek verstuurd';

  @override
  String get coachInviteSheetTitle => 'Je uitnodigingslink';

  @override
  String coachInviteSheetBody(String day) {
    return 'Werkt één keer, tot $day.';
  }

  @override
  String get coachInviteQr => 'QR-code van de uitnodigingslink';

  @override
  String get coachNotifications => 'Meldingen';

  @override
  String get coachNotificationsEmpty => 'Nog niets';

  @override
  String get coachReadAll => 'Alles als gelezen markeren';

  @override
  String coachUnread(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ongelezen',
      one: '1 ongelezen',
    );
    return '$_temp0';
  }

  @override
  String get coachSomeone => 'Iemand';

  @override
  String coachNoteRequest(String who) {
    return '$who stuurde je een coachingverzoek';
  }

  @override
  String coachNoteJoined(String who) {
    return '$who is nu je klant';
  }

  @override
  String coachNoteDeclined(String who) {
    return '$who heeft je coachingverzoek afgewezen';
  }

  @override
  String coachNoteCoachEnded(String who) {
    return '$who heeft de coaching beëindigd';
  }

  @override
  String coachNoteLeft(String who) {
    return '$who is uit de coaching gestapt';
  }

  @override
  String coachNoteFinished(String who, String title) {
    return '$who heeft $title afgerond';
  }

  @override
  String coachNoteFinishedRecords(String who, String title, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count records',
      one: '1 record',
    );
    return '$who heeft $title afgerond met $_temp0';
  }

  @override
  String get coachNoteAWorkout => 'een training';

  @override
  String get coachNoteOther => 'Update over coaching';

  @override
  String coachPlannedOn(String day) {
    return 'Gepland $day';
  }

  @override
  String get giveWhat => 'Wat';

  @override
  String get giveTo => 'Aan';

  @override
  String get giveProgram => 'Programma';

  @override
  String get giveRoutines => 'Routines';

  @override
  String get giveFolder => 'Map';

  @override
  String get giveNoPrograms => 'Je hebt nog geen eigen programma’s';

  @override
  String get giveNoRoutines => 'Je hebt nog geen routines';

  @override
  String get giveNoFolders => 'Je hebt nog geen mappen';

  @override
  String get giveAgainHint =>
      'Elke klant krijgt een eigen kopie. Geef je hetzelfde nog eens, dan wordt die bijgewerkt.';

  @override
  String giveToClients(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Aan $count klanten geven',
      one: 'Aan 1 klant geven',
      zero: 'Kies klanten',
    );
    return '$_temp0';
  }

  @override
  String giveDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Aan $count klanten gegeven',
      one: 'Aan 1 klant gegeven',
    );
    return '$_temp0';
  }

  @override
  String givePrograms(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count programma’s',
      one: '1 programma',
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
      other: '$count mappen',
      one: '1 map',
    );
    return '$_temp0';
  }

  @override
  String get giveClose => 'Klaar';

  @override
  String plannedSheetTitle(String day) {
    return 'Plan voor $day';
  }

  @override
  String get plannedStrength => 'Kracht';

  @override
  String get plannedCardio => 'Cardio';

  @override
  String get plannedRoutine => 'Routine';

  @override
  String get plannedNoRoutines =>
      'De klant heeft geen routines. Geef er een, of geef de training hieronder een naam.';

  @override
  String get plannedCardioType => 'Type';

  @override
  String get plannedTitle => 'Titel';

  @override
  String get plannedMinutes => 'Minuten';

  @override
  String get plannedRemove => 'Training verwijderen';

  @override
  String get plannedRemoveTitle => 'Deze training verwijderen?';

  @override
  String get plannedRemoveBody =>
      'Hij verdwijnt uit de week van de klant. Trainingen die er al mee zijn gedaan, blijven.';

  @override
  String get plannedRemoved => 'Training verwijderd';

  @override
  String get plannedSaved => 'Training opgeslagen';

  @override
  String skipLeftoverTitleOne(String unit, String day, int week) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'Cyclus',
      'other': 'Week',
    });
    return '$_temp0 $week: $day staat nog open';
  }

  @override
  String skipLeftoverTitleMany(String unit, int week, int count) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'Cyclus',
      'other': 'Week',
    });
    return '$_temp0 $week: nog $count dagen open';
  }

  @override
  String skipLeftoverBody(String unit, String days, int next) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'cyclus',
      'other': 'week',
    });
    return 'Er is een nieuwe week begonnen. Doe $days nu, of start $_temp0 $next.';
  }

  @override
  String skipLeftoverBodyEnd(String days) {
    return 'Er is een nieuwe week begonnen. Doe $days nu, of rond het programma hier af.';
  }

  @override
  String skipLeftoverDo(String day) {
    return '$day doen';
  }

  @override
  String skipLeftoverStart(String unit, int week) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'Cyclus',
      'other': 'Week',
    });
    return '$_temp0 $week starten';
  }

  @override
  String get skipLeftoverFinish => 'Programma afronden';

  @override
  String get skipLeftoverLater => 'Later';

  @override
  String skipNoticeNext(String unit, String days, String day, int week) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'Cyclus',
      'other': 'Week',
    });
    return '$days overgeslagen. Hierna: $_temp0 $week · $day';
  }

  @override
  String skipNoticeEnd(String days) {
    return '$days overgeslagen. Het programma is klaar.';
  }

  @override
  String skipNoticeAutoNext(String unit, String days, String day, int week) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'Cyclus',
      'other': 'Week',
    });
    return 'Er is een nieuwe week begonnen: $days overgeslagen. Hierna: $_temp0 $week · $day';
  }

  @override
  String skipNoticeAutoEnd(String days) {
    return 'Er is een nieuwe week begonnen: $days overgeslagen. Het programma is klaar.';
  }

  @override
  String skipNoticeCarriedOn(String unit, String day, int week) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'Cyclus',
      'other': 'Week',
    });
    return '$_temp0 $week gaat verder met $day.';
  }

  @override
  String get skipButton => 'Overslaan';

  @override
  String skipSheetTitle(String day) {
    return '$day overslaan?';
  }

  @override
  String get skipThisDay => 'Deze dag overslaan';

  @override
  String skipRestOfWeek(String unit, int week) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'cyclus',
      'other': 'week',
    });
    return 'Rest van $_temp0 $week overslaan';
  }

  @override
  String skipNextIs(String unit, String day, int week) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'Cyclus',
      'other': 'Week',
    });
    return 'Hierna: $_temp0 $week · $day';
  }

  @override
  String get skipEndsProgram => 'Daarmee eindigt het programma';

  @override
  String get skipDoAnyway => 'Toch doen';

  @override
  String get daySkipped => 'Overgeslagen';

  @override
  String skipAnywayNotice(String day) {
    return '$day is weer aan de beurt.';
  }

  @override
  String skipWeekSkipped(int count) {
    return '$count overgeslagen';
  }

  @override
  String get settingsWeekLeftover => 'Als een week eindigt met open dagen';

  @override
  String get settingsWeekLeftoverAsk => 'Vraag het mij';

  @override
  String get settingsWeekLeftoverAskHint =>
      'Vandaag vraagt of je de open dagen doet of de volgende week start.';

  @override
  String get settingsWeekLeftoverCarryOn => 'Doorgaan';

  @override
  String get settingsWeekLeftoverCarryOnHint =>
      'Ga verder waar je was: de open dagen komen eerst, wat de kalender ook zegt.';

  @override
  String get settingsWeekLeftoverNextWeek => 'Volgende week';

  @override
  String get settingsWeekLeftoverNextWeekHint =>
      'Start de volgende week: open dagen worden overgeslagen zodra een nieuwe week begint.';

  @override
  String coachProgramStarts(String name, String day) {
    return '$name · begint $day';
  }

  @override
  String coachFeedSkipped(String name, int week, String day, String program) {
    return '$name sloeg Week $week · $day van $program over';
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
    return '$done van $total blokken';
  }

  @override
  String cardioBlocksShort(int done, int total) {
    return '$done/$total blokken';
  }

  @override
  String cardioRoundsDone(int done, int total) {
    return '$done van $total rondes';
  }

  @override
  String cardioTimeOf(String done, String total) {
    return '$done van $total';
  }

  @override
  String get summaryIntervals => 'Intervallen';

  @override
  String get summaryBlocks => 'Blokken';

  @override
  String get summaryAvgHeart => 'Gem. hartslag';

  @override
  String get phaseNotRun => 'Niet gedaan';

  @override
  String phaseEditTitle(String phase, String planned) {
    return '$phase · gepland $planned';
  }

  @override
  String get phaseHeartField => 'bpm';

  @override
  String get phaseSave => 'Opslaan';

  @override
  String cardioBlockOf(int block, int blocks) {
    return 'Blok $block van $blocks';
  }

  @override
  String get cardioEndSession => 'Sessie beëindigen';

  @override
  String get cardioSkipSession => 'Sessie overslaan';

  @override
  String cardioIntervalsDone(int done, int total) {
    return 'Intervallen · $done van $total rondes';
  }

  @override
  String get phaseClear => 'Wissen';

  @override
  String get settingsLanguage => 'Taal';

  @override
  String get settingsLanguagePhone => 'Zelfde als telefoon';

  @override
  String get obLanguageTitle => 'Welke taal wil je?';

  @override
  String get obLanguageHint => 'Je kunt dit later wijzigen in Profiel.';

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
    return '$first en $last';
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
  String get heartRateStrap => 'Band';

  @override
  String get bandYellow => 'Geel';

  @override
  String get bandOrange => 'Oranje';

  @override
  String get bandRed => 'Rood';

  @override
  String get bandPink => 'Roze';

  @override
  String get bandPurple => 'Paars';

  @override
  String get bandBlue => 'Blauw';

  @override
  String get bandGreen => 'Groen';

  @override
  String get bandBrown => 'Bruin';

  @override
  String get bandBlack => 'Zwart';

  @override
  String get bandGrey => 'Grijs';

  @override
  String get bandOther => 'Band';

  @override
  String get eqDumbbell => 'Dumbbells';

  @override
  String get eqAdjustableDumbbells => 'Verstelbare dumbbells';

  @override
  String get eqDumbbellHandles => 'Laadbare dumbbellstangen';

  @override
  String get eqBarbell => 'Barbell';

  @override
  String get eqEzBar => 'EZ-curlstang';

  @override
  String get eqTrapBar => 'Trap bar';

  @override
  String get eqSafetySquatBar => 'Safety squat bar';

  @override
  String get eqFixedBarbells => 'Barbells met vast gewicht';

  @override
  String get eqWeightPlates => 'Gewichtsschijven';

  @override
  String get eqKettlebell => 'Kettlebells';

  @override
  String get eqMedicineBall => 'Medicijnbal';

  @override
  String get eqSlamBall => 'Slam ball';

  @override
  String get eqSandbag => 'Sandbag';

  @override
  String get eqWeightVest => 'Gewichtsvest';

  @override
  String get eqDipBelt => 'Dip belt';

  @override
  String get eqAnkleWeights => 'Enkelgewichten';

  @override
  String get eqFlatBench => 'Vlakke bank';

  @override
  String get eqAdjustableBench => 'Verstelbare bank';

  @override
  String get eqInclineBench => 'Schuine bank';

  @override
  String get eqDeclineBench => 'Decline bank';

  @override
  String get eqBenchPressStation => 'Bench press-station';

  @override
  String get eqPreacherBench => 'Preacher bench';

  @override
  String get eqSquatRack => 'Squatrek';

  @override
  String get eqPowerRack => 'Power rack';

  @override
  String get eqSmithMachine => 'Smith machine';

  @override
  String get eqPullUpBar => 'Optrekstang';

  @override
  String get eqDipStation => 'Dipstation';

  @override
  String get eqCaptainsChair => 'Captain’s chair';

  @override
  String get eqRomanChair => 'Hyperextension bank';

  @override
  String get eqGluteHamDeveloper => 'Glute-ham developer';

  @override
  String get eqLandmine => 'Landmine';

  @override
  String get eqPlyoBox => 'Plyobox';

  @override
  String get eqStepPlatform => 'Stepplatform';

  @override
  String get eqDualCable => 'Dubbele verstelbare kabel';

  @override
  String get eqCableCrossover => 'Cable crossover';

  @override
  String get eqSingleCable => 'Enkel kabelstation';

  @override
  String get eqLatPulldown => 'Lat pulldown';

  @override
  String get eqSeatedCableRow => 'Zittende kabelrow';

  @override
  String get eqRopeAttachment => 'Touw voor kabel';

  @override
  String get eqStraightBarAttachment => 'Rechte stang voor kabel';

  @override
  String get eqVBarAttachment => 'V-bar voor kabel';

  @override
  String get eqLatBarAttachment => 'Lat pulldown-stang';

  @override
  String get eqDHandles => 'D-handgrepen';

  @override
  String get eqAnkleStrap => 'Enkelband';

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
  String get eqSeatedLegCurl => 'Zittende leg curl';

  @override
  String get eqLyingLegCurl => 'Liggende leg curl';

  @override
  String get eqStandingLegCurl => 'Staande leg curl';

  @override
  String get eqHipAbductor => 'Abductormachine';

  @override
  String get eqHipAdductor => 'Adductormachine';

  @override
  String get eqHipThrustMachine => 'Hip thrust-machine';

  @override
  String get eqGluteKickback => 'Glute kickback-machine';

  @override
  String get eqStandingCalfRaise => 'Staande calf raise';

  @override
  String get eqSeatedCalfRaise => 'Zittende calf raise';

  @override
  String get eqChestPress => 'Chest press';

  @override
  String get eqInclineChestPress => 'Incline chest press';

  @override
  String get eqPecDeck => 'Pec deck / rear delt fly';

  @override
  String get eqShoulderPress => 'Shoulder press';

  @override
  String get eqLateralRaiseMachine => 'Lateral raise-machine';

  @override
  String get eqRowMachine => 'Rowmachine met borststeun';

  @override
  String get eqTBarRow => 'T-bar row';

  @override
  String get eqPulldownMachine => 'Pulldown met schijven';

  @override
  String get eqPulloverMachine => 'Pullover-machine';

  @override
  String get eqAssistedPullUp => 'Assisted pull-up / dip';

  @override
  String get eqBicepCurlMachine => 'Bicep curl-machine';

  @override
  String get eqTricepsMachine => 'Triceps- / dipmachine';

  @override
  String get eqBackExtension => 'Back extension-machine';

  @override
  String get eqReverseHyper => 'Reverse hyper';

  @override
  String get eqAbCrunchMachine => 'Ab crunch-machine';

  @override
  String get eqRotaryTorso => 'Rotary torso';

  @override
  String get eqResistanceBands => 'Weerstandsbanden';

  @override
  String get eqLoopBands => 'Loopbands';

  @override
  String get eqPullUpBands => 'Pull-up-hulpbanden';

  @override
  String get eqSuspensionTrainer => 'Suspension trainer';

  @override
  String get eqRings => 'Turnringen';

  @override
  String get eqTreadmill => 'Loopband';

  @override
  String get eqRowingMachine => 'Roeimachine';

  @override
  String get eqStationaryBike => 'Hometrainer';

  @override
  String get eqRecumbentBike => 'Ligfiets (hometrainer)';

  @override
  String get eqSpinBike => 'Spinbike';

  @override
  String get eqAirBike => 'Air bike';

  @override
  String get eqElliptical => 'Crosstrainer';

  @override
  String get eqStairClimber => 'Traploper';

  @override
  String get eqSkiErg => 'SkiErg';

  @override
  String get eqArmErgometer => 'Armergometer';

  @override
  String get eqJumpRope => 'Springtouw';

  @override
  String get eqPool => 'Zwembad';

  @override
  String get eqAbWheel => 'Ab wheel';

  @override
  String get eqStabilityBall => 'Fitnessbal';

  @override
  String get eqBosu => 'BOSU-bal';

  @override
  String get eqFoamRoller => 'Foamroller';

  @override
  String get eqExerciseMat => 'Fitnessmat';

  @override
  String get eqSled => 'Duwslee';

  @override
  String get eqBattleRopes => 'Battle ropes';

  @override
  String get eqClimbingRope => 'Klimtouw';

  @override
  String get eqStretchingStrap => 'Stretchband';

  @override
  String get eqParallettes => 'Parallettes';

  @override
  String get eqHandGripper => 'Handknijper';

  @override
  String get eqWristRoller => 'Polsroller';

  @override
  String get eqTire => 'Tractorband';

  @override
  String get eqSledgehammer => 'Voorhamer';

  @override
  String get permCamera =>
      'Maak voortgangsfoto’s en foto’s van je eigen oefeningen. Ze blijven op deze iPhone en worden nooit geüpload.';

  @override
  String get permPhotos =>
      'Kies voortgangsfoto’s en foto’s van je eigen oefeningen. Ze blijven op deze iPhone en worden nooit geüpload.';

  @override
  String get permHealthRead =>
      'Leest je lichaamsgewicht, lichaamsvet en vetvrije massa om de trend te tonen (blijft op deze iPhone), importeert trainingen uit andere apps met hun hartslag, en leest je slaap, hartslag, hartslagvariabiliteit, ademfrequentie, zuurstof in het bloed, polstemperatuur, stappen, actieve energie en VO₂ max om je slaap en je herstel een score te geven. Als je inlogt, synchroniseren geïmporteerde trainingen met je account; slaap-, hart- en activiteitsgegevens alleen als je dat aanzet.';

  @override
  String get permHealthWrite =>
      'Bewaart je afgeronde trainingen, met de route van een activiteit die je met gps volgde, je lichaamsgewicht en je lichaamsvet in Apple Health.';

  @override
  String get permLocation =>
      'Meet de afstand en tekent de route van een loop, wandeling, rit of hike die je met gps wilt volgen. Je locatie wordt alleen gelezen terwijl die sessie opneemt. De route wordt niet naar onze server gestuurd; hij kan in Apple Health worden bewaard.';

  @override
  String get permLocationAlways =>
      'Sore Today vraagt nooit de hele tijd om je locatie. Hij wordt alleen gelezen terwijl een activiteit opneemt die je met gps wilt volgen, ook met vergrendeld scherm.';

  @override
  String get permBluetooth =>
      'Leest de hartslag van je borstband of armband tijdens trainingen.';

  @override
  String get permWatchHealthRead => 'Toont je hartslag tijdens een training.';

  @override
  String get permWatchHealthWrite =>
      'Bewaart je trainingen met hartslag, calorieën, afstand en routes in Apple Health.';

  @override
  String get permWatchLocation =>
      'Neemt de route, de afstand en het tempo op als je buiten hardloopt, fietst, hiket of zwemt.';

  @override
  String get healthPrivacyTitle =>
      'Hoe Sore Today gezondheidsgegevens gebruikt';

  @override
  String get healthPrivacyReads =>
      'De app leest slaap, hartslag, rusthartslag, hartslagvariabiliteit, ademhaling, zuurstof in het bloed, huidtemperatuur, stappen, actieve energie, VO₂ max, lichaamsgewicht, lichaamsvet, vetvrije massa en trainingen uit andere apps, om je gereedheid, herstel, lichaam en training te tonen.';

  @override
  String get healthPrivacyWrites =>
      'De app schrijft de trainingen die je afrondt, met afstand en route, en het lichaamsgewicht en het lichaamsvet die je logt.';

  @override
  String get healthPrivacyAccount =>
      'Zonder account blijft alles op deze telefoon. Met een account synchroniseren trainingen uit andere apps mee met je training, en slaap-, hart- en activiteitsgegevens alleen als je Gezondheidsgegevens synchroniseren aanzet. Lichaamsgewicht, lichaamsvet en vetvrije massa uit Health Connect verlaten deze telefoon nooit.';

  @override
  String get healthPrivacyNever =>
      'De gegevens worden nooit verkocht en nooit voor reclame gebruikt.';

  @override
  String get healthPrivacyOpen => 'Lees het privacybeleid';

  @override
  String get healthPrivacyClose => 'Sluiten';

  @override
  String get waWarmupsDone => 'Warming-ups klaar';

  @override
  String get waSkipSet => 'Set overslaan';

  @override
  String get waAddSet => 'Set toevoegen';

  @override
  String get waChangeExercise => 'Oefening wijzigen';

  @override
  String get waSkipExercise => 'Oefening overslaan';

  @override
  String get waCompleteExercise => 'Oefening voltooien';

  @override
  String get waEffort => 'Intensiteit';

  @override
  String get waEndWorkout => 'Training beëindigen';

  @override
  String get waNotes => 'Notities';

  @override
  String get waMoreOnIphone => 'Meer op iPhone';

  @override
  String get waChange => 'Wijzigen';

  @override
  String get waRepsInReserve => 'Herh. in reserve';

  @override
  String get waDone => 'Klaar';

  @override
  String get waSaved => 'Bewaard';

  @override
  String waSavedKm(String km) {
    return 'Bewaard · $km km';
  }

  @override
  String waStartingNow(String name) {
    return '$name start';
  }

  @override
  String waNextIn(String phase) {
    return '$phase over';
  }

  @override
  String get waAboveRange => 'Boven bereik · rustiger';

  @override
  String get waBelowRange => 'Onder bereik · harder';

  @override
  String waAboveZone(String zone) {
    return 'Boven zone $zone · rustiger';
  }

  @override
  String waBelowZone(String zone) {
    return 'Onder zone $zone · harder';
  }

  @override
  String get waGoalReached => 'Doel bereikt · ga door of stop';

  @override
  String get waPausedOnIphone => 'Gepauzeerd op iPhone';

  @override
  String get waResumed => 'Hervat';

  @override
  String get waPaused => 'Gepauzeerd';

  @override
  String waOf(String index, String count) {
    return '$index van $count';
  }

  @override
  String get waStillGoing => 'Nog bezig?';

  @override
  String get waNothingLogged => 'Al een tijd niets gelogd.';

  @override
  String get waIphoneUnreachable => 'iPhone niet bereikbaar.';

  @override
  String get waKeepGoing => 'Ga door';

  @override
  String get waStopOnWatch => 'Stop op horloge';

  @override
  String get waStopSavesNothing =>
      'Stoppen op horloge bewaart niets in Gezondheid.';

  @override
  String get waNotConnected => 'iPhone niet verbonden';

  @override
  String get waNotConnectedKept =>
      'iPhone niet verbonden. Sets blijven op het horloge.';

  @override
  String waZone(String zone) {
    return 'Zone $zone';
  }

  @override
  String waZoneShort(String zone) {
    return 'Z$zone';
  }

  @override
  String get waInRange => 'Binnen bereik';

  @override
  String get waBelow => 'Onder · harder';

  @override
  String get waAbove => 'Boven · rustiger';

  @override
  String get waSuggestedSame => 'Suggestie · zelfde als vorige keer';

  @override
  String get waSuggestedOnly => 'Suggestie · geen vorige keer';

  @override
  String get waSuggested => 'Voorgesteld';

  @override
  String get waLastTime => 'Vorige keer';

  @override
  String get waEnteredOnPhone => 'Ingevoerd op telefoon';

  @override
  String get waEnteredOther => 'Overig';

  @override
  String get waEnteredShowOthers =>
      'Ingevoerd op telefoon. Toon suggestie en vorige keer';

  @override
  String get waUsePhone => 'Gebruik telefoon';

  @override
  String get waExercises => 'Oefeningen';

  @override
  String waLast(String values) {
    return 'Vorige $values';
  }

  @override
  String get waElapsed => 'Verstreken';

  @override
  String get waVolume => 'Volume';

  @override
  String get waSets => 'Sets';

  @override
  String get waHeartRate => 'Hartslag';

  @override
  String waHeartRateFrom(String source) {
    return 'Hartslag · $source';
  }

  @override
  String get waBackToSet => 'Terug naar de set';

  @override
  String get waReps => 'Herhalingen';

  @override
  String get waWeight => 'Gewicht';

  @override
  String get waLoad => 'Gewicht';

  @override
  String get waStopAlert => 'Draai aan Crown of tik om te stoppen';

  @override
  String get waTimeInZone => 'Tijd in zone';

  @override
  String get waNextSegment => 'Volgend segment';

  @override
  String get waLeft => 'Over';

  @override
  String get waDistance => 'Afstand';

  @override
  String get waPace => 'Tempo';

  @override
  String get waAvgHeartRate => 'Gem. hartslag';

  @override
  String get waTarget => 'Doel';

  @override
  String get waPlan => 'Plan';

  @override
  String get waResume => 'Hervatten';

  @override
  String get waPause => 'Pauze';

  @override
  String get waLockWater => 'Waterslot';

  @override
  String get waZoneAlerts => 'Zonemeldingen';

  @override
  String get waEnd => 'Stop';

  @override
  String get waSkip => 'Overslaan';

  @override
  String waNextIs(String name) {
    return 'Hierna: $name';
  }

  @override
  String get waNothingNext => 'Niets meer · laatste set klaar';

  @override
  String get waStartingOnIphone => 'Start op iPhone…';

  @override
  String get waWorkout => 'Training';

  @override
  String get waOpenOnIphone => 'Open op iPhone';

  @override
  String get waFollow => 'Volg op horloge';

  @override
  String get waStart => 'Start';

  @override
  String get waIphoneAway => 'iPhone weg · synct later';

  @override
  String get waNeedsIphone => 'iPhone nodig';

  @override
  String get waNoProgramDay => 'Geen programmadag om te starten.';

  @override
  String get waStartOnIphone =>
      'Start een training op je iPhone en hij opent hier.';

  @override
  String get waOpenApp => 'Open Sore Today op je iPhone.';

  @override
  String get waComesFromIphone => 'De training komt van de iPhone.';

  @override
  String get waNext => 'Volgende';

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
      other: '$count oefeningen',
      one: '1 oefening',
    );
    return '$_temp0';
  }

  @override
  String waSegmentCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count segmenten',
      one: '1 segment',
    );
    return '$_temp0';
  }

  @override
  String get waTime => 'Tijd';

  @override
  String get waFinishWorkout => 'Training afronden';

  @override
  String get waDiscard => 'Weggooien';

  @override
  String get waFinishOffline =>
      'iPhone niet verbonden: Afronden bewaart hier in Gezondheid; de iPhone krijgt het als de app daar opent.';

  @override
  String get waDiscardQuestion => 'Deze training weggooien?';

  @override
  String get waDiscardWorkout => 'Training weggooien';

  @override
  String get waKeepIt => 'Houden';

  @override
  String get waDiscardNote =>
      'Er wordt niets bewaard in Gezondheid of op de iPhone.';

  @override
  String get waWhere => 'Waar';

  @override
  String get waPool => 'Zwembad';

  @override
  String get waOpenWater => 'Open water';

  @override
  String get waOutdoor => 'Buiten';

  @override
  String get waIndoor => 'Binnen';

  @override
  String get waHowDidItFeel => 'Hoe voelde het?';

  @override
  String get waCardioDone => 'Cardio klaar';

  @override
  String get waCardio => 'Cardio';

  @override
  String waMinutesShort(String count) {
    return '${count}m';
  }

  @override
  String get waPhaseWarmup => 'Warming-up';

  @override
  String get waPhaseWork => 'Werk';

  @override
  String get waPhaseRest => 'Rust';

  @override
  String get waPhaseCooldown => 'Coolingdown';

  @override
  String get waPhaseSteady => 'Gelijkmatig';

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
    return 'Warming-up $index/$count';
  }

  @override
  String waWarmupNumberShort(String index, String count) {
    return 'W$index/$count';
  }

  @override
  String get waBodyweight => 'EG';

  @override
  String get waTypeSet => 'Set';

  @override
  String get waTypeWarmup => 'Warming-up';

  @override
  String get waTypeDrop => 'Dropset';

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
    return '$kind $index van $count';
  }

  @override
  String waBpm(String bpm) {
    return '$bpm bpm';
  }

  @override
  String waBpmUpTo(String bpm) {
    return 'Tot $bpm bpm';
  }

  @override
  String waBpmFrom(String bpm) {
    return 'Vanaf $bpm bpm';
  }

  @override
  String get waTalkFull => 'Je kunt in hele zinnen praten';

  @override
  String get waTalkShort => 'Je kunt in korte zinnen praten';

  @override
  String get waTalkFew => 'Maar een paar woorden tegelijk';

  @override
  String get waTalkNone => 'Te zwaar om te praten';

  @override
  String waRound(String round, String rounds) {
    return 'Ronde $round van $rounds';
  }

  @override
  String get waToday => 'Vandaag';

  @override
  String waTodayIs(String name) {
    return 'Vandaag: $name';
  }

  @override
  String get waNothingPlanned => 'Geen training gepland';

  @override
  String get waWidgetAbout =>
      'De training van vandaag, of de set en rust van de lopende training.';

  @override
  String waRestOver(String detail) {
    return 'Rust voorbij · $detail';
  }

  @override
  String get waNotUpdating => 'Werkt niet bij · Open de app';

  @override
  String get waSwapOriginal => 'De oefening uit het plan';

  @override
  String get waSwapPlanned => 'In het plan';

  @override
  String get waSwapElsewhere => 'Ander materiaal';

  @override
  String get waSwapSameMuscle => 'Zelfde spier';
}
