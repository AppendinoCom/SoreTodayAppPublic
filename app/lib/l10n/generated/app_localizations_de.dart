// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for German (`de`).
class AppLocalizationsDe extends AppLocalizations {
  AppLocalizationsDe([String locale = 'de']) : super(locale);

  @override
  String get appName => 'Sore Today';

  @override
  String get ppSearchHint => 'Nach Namen suchen';

  @override
  String ppCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Pläne',
      one: '1 Plan',
    );
    return '$_temp0';
  }

  @override
  String ppShowResults(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Pläne zeigen',
      one: '1 Plan zeigen',
      zero: 'Kein Plan passt',
    );
    return '$_temp0';
  }

  @override
  String get ppType => 'Art';

  @override
  String get ppTypePrograms => 'Programme';

  @override
  String get ppTypeOneMuscle => 'Eine Muskelgruppe';

  @override
  String get ppTypeRoutines => 'Routinen';

  @override
  String get ppDays => 'Tage pro Woche';

  @override
  String ppDaysOf(String days) {
    return '$days Tage pro Woche';
  }

  @override
  String ppOr(String first, String last) {
    return '$first oder $last';
  }

  @override
  String get ppFor => 'Für wen';

  @override
  String get ppForAnyone => 'Alle';

  @override
  String get ppForWomen => 'Frauen';

  @override
  String get ppForMen => 'Männer';

  @override
  String get ppMadeForWomen => 'Für Frauen';

  @override
  String get ppMadeForMen => 'Für Männer';

  @override
  String get ppAllLevels => 'Alle Level';

  @override
  String ppLevelRange(String from, String to) {
    return '$from bis $to';
  }

  @override
  String get ppNothingTitle => 'Kein Plan passt zu allem';

  @override
  String ppNothingLeaveOut(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Lass eins davon weg:',
      one: 'Lass das weg:',
    );
    return '$_temp0';
  }

  @override
  String get ppNothingMore =>
      'Versuch einen anderen Namen oder weniger Filter.';

  @override
  String get ppInRoutines => 'In deinen Routinen';

  @override
  String get ppFolderOwned =>
      'Du hast schon Routinen aus diesem Ordner. Fügst du ihn noch einmal hinzu, entsteht eine Kopie, deine bleiben, wie sie sind.';

  @override
  String get ppPlanOwned =>
      'Das hast du schon. Fügst du es noch einmal hinzu, entsteht eine Kopie, deins bleibt, wie es ist.';

  @override
  String ppAddFolder(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Ordner mit $count Routinen hinzufügen',
      one: 'Ordner mit 1 Routine hinzufügen',
    );
    return '$_temp0';
  }

  @override
  String get ppFolderLoadFailed => 'Dieser Ordner konnte nicht gelesen werden.';

  @override
  String get ppAddCopy => 'Weitere Kopie hinzufügen';

  @override
  String ppAddRoutine(String name) {
    return '$name hinzufügen';
  }

  @override
  String bpDaysPerWeek(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Tage pro Woche',
      one: '1 Tag pro Woche',
    );
    return '$_temp0';
  }

  @override
  String bpDaysPerWeekRange(int fewest, int most) {
    return '$fewest–$most Tage pro Woche';
  }

  @override
  String get bpOwned => 'In deinen Programmen';

  @override
  String get bpOwnedNote =>
      'Du hast dieses Programm schon. Deine Kopie behält deine Wochen, Zyklen und Workouts.';

  @override
  String get bpStart => 'Programm starten';

  @override
  String get bpOpen => 'Mein Programm öffnen';

  @override
  String bpWeekOf(String unit, int week, String label) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'Zyklus',
      'other': 'Woche',
    });
    return '$_temp0 $week · $label';
  }

  @override
  String get bpLoadFailed => 'Dieses Programm konnte nicht gelesen werden.';

  @override
  String get weekPlanTitle => 'Wochenplan';

  @override
  String get weekThisWeek => 'Diese Woche';

  @override
  String get weekEdit => 'Plan bearbeiten';

  @override
  String get weekRestDay => 'Ruhetag';

  @override
  String get weekToday => 'Heute';

  @override
  String get weekStart => 'Start';

  @override
  String weekStartRoutine(String routine) {
    return '$routine starten';
  }

  @override
  String get weekDone => 'Erledigt';

  @override
  String get weekDoneToday => 'Heute erledigt';

  @override
  String weekMovedFrom(String day) {
    return 'Verschoben von $day';
  }

  @override
  String weekMovedTo(String day) {
    return 'Verschoben auf $day';
  }

  @override
  String get weekMove => 'Auf anderen Tag verschieben';

  @override
  String weekMoveTitle(String routine) {
    return '$routine verschieben auf';
  }

  @override
  String get weekMoveHere => 'Workout hierher verschieben';

  @override
  String get weekMoveHereTitle => 'Welches Workout?';

  @override
  String get weekMoveHint => 'Ändert nur diese Woche';

  @override
  String get weekUndoMoves => 'Verschieben rückgängig machen';

  @override
  String get weekPlanYourWeek => 'Plane deine Woche';

  @override
  String get weekPlanYourWeekHint =>
      'Gib jedem Trainingstag eine Routine, dann zeigt „Heute“, was dran ist.';

  @override
  String get weekEditorHint =>
      'Wähle für jeden Trainingstag eine Routine; die anderen Tage sind Ruhetage. Verschiebst du ein Workout unter „Heute“, ändert sich nur diese Woche.';

  @override
  String get weekProgramNote =>
      'Du folgst gerade einem Programm, darum zeigt „Heute“ dessen Tage. Der Wochenplan übernimmt, wenn kein Programm läuft oder deins pausiert.';

  @override
  String weekTrainingDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Trainingstage pro Woche',
      one: '1 Trainingstag pro Woche',
      zero: 'Noch keine Trainingstage',
    );
    return '$_temp0';
  }

  @override
  String get weekRoutines => 'Deine Routinen';

  @override
  String get weekNoRoutines =>
      'Erstelle zuerst eine Routine; der Wochenplan besteht aus deinen Routinen.';

  @override
  String get bodyTitle => 'Körpergewicht';

  @override
  String get bodyLatest => 'Aktuell';

  @override
  String get bodyLog => 'Gewicht eintragen';

  @override
  String get bodyLogFirst => 'Körpergewicht eintragen';

  @override
  String get bodyLogFirstHint => 'Verfolge es über die Zeit und bis zum Ziel';

  @override
  String get bodyNewTitle => 'Neue Messung';

  @override
  String get bodyEditTitle => 'Messung bearbeiten';

  @override
  String bodyWeightField(String unit) {
    return 'Gewicht ($unit)';
  }

  @override
  String get bodyDate => 'Datum';

  @override
  String get bodyInvalid => 'Gib ein Gewicht ein';

  @override
  String get bodyReplaces => 'Das ersetzt die Messung von diesem Tag.';

  @override
  String get bodySave => 'Speichern';

  @override
  String get bodyDelete => 'Messung löschen';

  @override
  String get bodyDeleted => 'Messung gelöscht';

  @override
  String get bodyHistory => 'Messungen';

  @override
  String get bodyEmpty => 'Noch keine Messungen.';

  @override
  String get bodyChartNeedsTwo =>
      'Das Diagramm erscheint ab der zweiten Messung.';

  @override
  String get bodyToday => 'Heute';

  @override
  String get bodyYesterday => 'Gestern';

  @override
  String get bodyGoalTitle => 'Zielgewicht';

  @override
  String get bodyGoalHint =>
      'Änderungen zum Ziel hin sind grün, vom Ziel weg gelb.';

  @override
  String get bodyGoalNone => 'Kein Ziel gesetzt';

  @override
  String bodyGoalIs(String weight) {
    return 'Ziel $weight';
  }

  @override
  String bodyGoalLeft(String amount) {
    return 'noch $amount';
  }

  @override
  String get bodyGoalReached => 'erreicht';

  @override
  String get bodyGoalClear => 'Ziel entfernen';

  @override
  String get bodyAreaTitle => 'Körper';

  @override
  String get bodyTabWeight => 'Gewicht';

  @override
  String get bodyTabMeasurements => 'Maße';

  @override
  String get bodyTabPhotos => 'Fotos';

  @override
  String get measureBodyFat => 'Körperfett';

  @override
  String get measureNeck => 'Hals';

  @override
  String get measureShoulders => 'Schultern';

  @override
  String get measureChest => 'Brust';

  @override
  String get measureWaist => 'Taille';

  @override
  String get measureHips => 'Hüfte';

  @override
  String get measureBicepsLeft => 'Bizeps links';

  @override
  String get measureBicepsRight => 'Bizeps rechts';

  @override
  String get measureForearmLeft => 'Unterarm links';

  @override
  String get measureForearmRight => 'Unterarm rechts';

  @override
  String get measureThighLeft => 'Oberschenkel links';

  @override
  String get measureThighRight => 'Oberschenkel rechts';

  @override
  String get measureCalfLeft => 'Wade links';

  @override
  String get measureCalfRight => 'Wade rechts';

  @override
  String get measureLog => 'Maße eintragen';

  @override
  String get measureNewTitle => 'Neue Maße';

  @override
  String get measureNewHint =>
      'Trag ein, was du gemessen hast; den Rest lass leer.';

  @override
  String get measureEditTitle => 'Maß bearbeiten';

  @override
  String get measureEmpty =>
      'Noch keine Maße. Miss ab und zu, um zu sehen, wie sich dein Körper verändert.';

  @override
  String get measureNever => 'Nicht gemessen';

  @override
  String get measureInvalid => 'Gib einen sinnvollen Wert ein';

  @override
  String get measureReplaces => 'Ersetzt, was du an dem Tag eingetragen hast.';

  @override
  String get measureDelete => 'Maß löschen';

  @override
  String get measureDeleted => 'Maß gelöscht';

  @override
  String get measureHistory => 'Verlauf';

  @override
  String get measureChartNeedsTwo =>
      'Das Diagramm erscheint ab der zweiten Messung.';

  @override
  String get photoAdd => 'Foto hinzufügen';

  @override
  String get photoTake => 'Foto aufnehmen';

  @override
  String get photoPick => 'Aus Mediathek wählen';

  @override
  String get photoPrivacy =>
      'Fortschrittsfotos bleiben auf diesem Handy. Sie werden nie hochgeladen, synchronisiert oder in Backups und Exporte dieser App aufgenommen.';

  @override
  String get photoEmpty =>
      'Noch keine Fortschrittsfotos. Mach alle paar Wochen eins, bei gleichem Licht und in gleicher Pose.';

  @override
  String get photoPoseFront => 'Vorne';

  @override
  String get photoPoseSide => 'Seite';

  @override
  String get photoPoseBack => 'Hinten';

  @override
  String get photoPoseNone => 'Keine Pose';

  @override
  String get photoPose => 'Pose';

  @override
  String get photoNewTitle => 'Neues Fortschrittsfoto';

  @override
  String get photoEditTitle => 'Foto';

  @override
  String get photoCompare => 'Vergleichen';

  @override
  String get photoCompareNeedsTwo =>
      'Füge Fotos von zwei verschiedenen Tagen hinzu, um sie zu vergleichen.';

  @override
  String get photoDelete => 'Foto löschen';

  @override
  String get photoDeleteConfirm =>
      'Dieses Foto von deinem Handy löschen? Das lässt sich nicht rückgängig machen.';

  @override
  String get photoCancel => 'Abbrechen';

  @override
  String get photoDeleted => 'Foto gelöscht';

  @override
  String get photoFailed =>
      'Das Foto konnte nicht hinzugefügt werden. Erlaube den Zugriff auf Kamera oder Fotos in den Einstellungen des Handys.';

  @override
  String get healthAppleHealth => 'Apple Health';

  @override
  String get healthConnect => 'Health Connect';

  @override
  String healthSync(String store) {
    return 'Mit $store synchronisieren';
  }

  @override
  String get healthUnavailable => 'Auf diesem Gerät nicht verfügbar.';

  @override
  String get healthNeedsInstall =>
      'Installiere oder aktualisiere Health Connect, um es zu nutzen.';

  @override
  String healthDenied(String store) {
    return 'Kein Zugriff erteilt. Du kannst ihn in $store erlauben.';
  }

  @override
  String get wellnessAllow => 'Schlaf- und Herzdaten erlauben';

  @override
  String get wellnessAllowHint =>
      'Schlaf, HRV, Puls, Atmung, SpO₂, Temperatur. Nur lesen.';

  @override
  String get wellnessDelete => 'Wellnessdaten löschen';

  @override
  String wellnessDeleteHint(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Tage gespeichert',
      one: '$count Tag gespeichert',
      zero: 'Nichts gespeichert',
    );
    return '$_temp0';
  }

  @override
  String get wellnessDeleteTitle => 'Wellnessdaten löschen?';

  @override
  String wellnessDeleteBody(String store) {
    return 'Das entfernt jede gespeicherte Nacht und jeden Check-in von diesem Handy und, wenn du synchronisierst, aus deinem Konto. Deine Workouts und dein Körpergewicht bleiben. $store behält seine eigenen Daten.';
  }

  @override
  String hbUse(String store) {
    return '$store nutzen';
  }

  @override
  String hbUseSub(String store) {
    return 'Lies dein Gewicht aus $store oder trag es hier ein';
  }

  @override
  String hbOffer(String store) {
    return 'Hast du eine Waage oder eine andere App, die in $store speichert? Lies Gewicht, Körperfett und Magermasse von dort. Die Werte bleiben auf diesem Handy.';
  }

  @override
  String hbOn(String store) {
    return 'Gewicht, Körperfett und Magermasse kommen aus $store und bleiben auf diesem Handy. Ein Gewicht, das du hier einträgst, gilt für seinen Tag.';
  }

  @override
  String hbNothing(String store) {
    return 'Aus $store kam nichts. Falls dein Gewicht dort steht, prüf, ob Sore Today es lesen darf: in der Health-App unter deinem Profil, dann Apps.';
  }

  @override
  String hbNothingAndroid(String store) {
    return 'Aus $store kam nichts. Falls dein Gewicht dort steht, prüf in den App-Berechtigungen von $store, ob Sore Today es lesen darf.';
  }

  @override
  String hbNothingSub(String store) {
    return 'Noch nichts in $store. Trag dein Gewicht hier ein';
  }

  @override
  String hbFailed(String store) {
    return '$store konnte nicht geöffnet werden';
  }

  @override
  String hbFrom(String store) {
    return '$store';
  }

  @override
  String hbSheetFromStore(String store) {
    return 'Dieses Gewicht kommt aus $store; ändere oder lösche es dort. Ein Gewicht, das du hier speicherst, ersetzt es für diesen Tag.';
  }

  @override
  String hbStop(String store) {
    return 'Nicht mehr aus $store lesen';
  }

  @override
  String get hbComposition => 'Körperzusammensetzung';

  @override
  String get hbBodyFat => 'Körperfett';

  @override
  String get hbLeanMass => 'Magermasse';

  @override
  String get hbFatMass => 'Fettmasse';

  @override
  String get hbFatMassHint =>
      'Gewicht mal Körperfett, an Tagen mit beiden Werten.';

  @override
  String hbChangeSince(String change, String day) {
    return '$change seit $day';
  }

  @override
  String hbNoneRecent(String day) {
    return '$day · nichts in den letzten 3 Monaten';
  }

  @override
  String get hbReadAll => 'Alles neu einlesen';

  @override
  String hbReadingNow(String store) {
    return '$store wird gelesen …';
  }

  @override
  String get hbReadJustNow => 'Gerade aktualisiert';

  @override
  String get hbReadUnderMinute => 'Vor weniger als einer Minute gelesen';

  @override
  String hbReadMinutesAgo(int minutes) {
    return 'Zuletzt vor $minutes min gelesen';
  }

  @override
  String hbReadHoursAgo(int hours) {
    return 'Zuletzt vor $hours h gelesen';
  }

  @override
  String hbReadOn(String day) {
    return 'Zuletzt gelesen: $day';
  }

  @override
  String hbReadNothingNew(String store) {
    return 'Nichts Neues in $store';
  }

  @override
  String hbReadNew(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count neue Messwerte',
      one: '$count neuer Messwert',
    );
    return '$_temp0';
  }

  @override
  String hbReadFailed(String store) {
    return '$store ließ sich gerade nicht lesen. Zum Wiederholen nach unten ziehen.';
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
    return '$count als unwahrscheinlich ausgelassen';
  }

  @override
  String hbSumTitle(String store, String parts) {
    return 'Aus $store gelesen: $parts';
  }

  @override
  String get remindGroup => 'Plan und Erinnerungen';

  @override
  String get remindWeekPlanHint => 'Eine Routine für jeden Trainingstag';

  @override
  String get remindWorkout => 'Workout-Erinnerung';

  @override
  String get remindWorkoutHint =>
      'An Tagen mit geplantem Workout, das noch nicht begonnen hat';

  @override
  String get remindTime => 'Erinnern um';

  @override
  String get remindDenied =>
      'Mitteilungen für Sore Today sind aus. Erlaube sie in den Systemeinstellungen.';

  @override
  String get remindTitle => 'Zeit fürs Training';

  @override
  String get remindBody => 'Für heute ist ein Workout geplant.';

  @override
  String get remindKeepAwake => 'Bildschirm anlassen';

  @override
  String get ciRemindTitle => 'Morgen-Check-in';

  @override
  String get ciRemindBody => 'Wie fühlst du dich heute? Drei kurze Fragen.';

  @override
  String get ciRemindRow => 'Check-in-Erinnerung';

  @override
  String ciRemindAt(String time) {
    return 'Erinnere mich um $time';
  }

  @override
  String get ciRemindHint =>
      'Eine Mitteilung, solange der Check-in von heute offen ist.';

  @override
  String get ciRemindNeedsCheckIn =>
      'Kommt nur, wenn der tägliche Check-in an ist.';

  @override
  String get remindKeepAwakeHint => 'Solange ein Workout offen ist';

  @override
  String get rtFreeWorkout => 'Freies Workout';

  @override
  String get rtEmptyWorkoutTitle => 'Füge deine erste Übung hinzu';

  @override
  String get rtEmptyWorkoutBody =>
      'Trainiere heute, was du magst. Am Ende kannst du es als Routine behalten.';

  @override
  String get rtReorderExercises => 'Übungen umordnen';

  @override
  String get rtReorder => 'Umordnen';

  @override
  String get rtReorderHint =>
      'Zieh eine Übung dorthin, wo du sie haben willst.';

  @override
  String get rtDiscardWorkout => 'Workout verwerfen';

  @override
  String get workoutPause => 'Workout pausieren';

  @override
  String get workoutResumeAction => 'Workout fortsetzen';

  @override
  String get workoutPaused => 'Pausiert';

  @override
  String get workoutPausedBody => 'Workout-Uhr und Pausentimer stehen still.';

  @override
  String get workoutResume => 'Fortsetzen';

  @override
  String get rtDiscardWorkoutTitle => 'Dieses Workout verwerfen?';

  @override
  String get rtDiscardWorkoutBody =>
      'Alles, was darin eingetragen ist, wird gelöscht.';

  @override
  String get rtSaveAsRoutine => 'Als Routine speichern';

  @override
  String get rtRoutineSaved => 'In deinen Routinen gespeichert';

  @override
  String get rtUpdateRoutine => 'Routine aktualisieren';

  @override
  String get rtUpdateRoutineBody =>
      'Du hast anders trainiert, als die Routine vorgibt.';

  @override
  String get rtRoutineUpdated => 'Routine aktualisiert';

  @override
  String get rtRoutineName => 'Name der Routine';

  @override
  String get rtRoutineNameHint => 'z. B. Oberkörper';

  @override
  String get rtSegmentProgram => 'Programm';

  @override
  String get rtSegmentRoutines => 'Routinen';

  @override
  String get rtNoRoutinesTitle => 'Noch keine Routinen';

  @override
  String get rtNoRoutinesBody =>
      'Eine Routine ist ein Workout, das du wiederholst: Übungen mit ihren Sätzen. Bau deine eigene oder starte mit einer Vorlage.';

  @override
  String get rtNewRoutine => 'Neue Routine';

  @override
  String get rtEditRoutine => 'Routine bearbeiten';

  @override
  String get rtRoutineEmptyBody => 'Füge die Übungen dieser Routine hinzu.';

  @override
  String get rtRoutinesHint =>
      'Tippe auf eine Routine, um sie zu sehen · ziehen zum Umordnen';

  @override
  String get rtBrowseTemplates => 'Fertige Routinen';

  @override
  String get rtStart => 'Start';

  @override
  String get rtStartWorkout => 'Workout starten';

  @override
  String get rtRoutineOptions => 'Optionen der Routine';

  @override
  String get rtNewFolder => 'Neuer Ordner';

  @override
  String get rtFolderName => 'Ordnername';

  @override
  String get rtRenameFolder => 'Ordner umbenennen';

  @override
  String get rtRenameFolderAction => 'Umbenennen';

  @override
  String get rtDeleteFolder => 'Ordner löschen';

  @override
  String rtDeleteFolderTitle(String name) {
    return '$name löschen?';
  }

  @override
  String get rtDeleteFolderBody =>
      'Der Ordner verschwindet; seine Routinen bleiben, ohne Ordner.';

  @override
  String get rtFolderOptions => 'Ordneroptionen';

  @override
  String get rtNotInFolder => 'In keinem Ordner';

  @override
  String get rtMoveToFolder => 'In Ordner verschieben';

  @override
  String get rtNoFolder => 'Kein Ordner';

  @override
  String rtFolderCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Routinen',
      one: '$count Routine',
      zero: 'Leer',
    );
    return '$_temp0';
  }

  @override
  String rtCollapseFolder(String name) {
    return '$name einklappen';
  }

  @override
  String rtExpandFolder(String name) {
    return '$name ausklappen';
  }

  @override
  String get rtFoldersHint =>
      'Tippe auf eine Routine, um sie zu sehen · zieh Routinen und Ordner, um sie umzuordnen oder zu verschieben';

  @override
  String get rtDeleteRoutine => 'Löschen';

  @override
  String rtDeleteRoutineTitle(String name) {
    return '$name löschen?';
  }

  @override
  String get rtDeleteRoutineBody =>
      'Workouts, die du damit gemacht hast, bleiben in deinem Verlauf.';

  @override
  String get rtRoutineNotFound => 'Diese Routine gibt es nicht mehr.';

  @override
  String rtLastTrained(String date) {
    return 'Zuletzt trainiert: $date';
  }

  @override
  String get rtAddToRoutines => 'Zu meinen Routinen hinzufügen';

  @override
  String get rtAddToPrograms => 'Zu meinen Programmen hinzufügen';

  @override
  String rtRoutineAdded(String name) {
    return '$name zu deinen Routinen hinzugefügt';
  }

  @override
  String rtProgramStarted(String name) {
    return '$name ist jetzt dein Programm';
  }

  @override
  String rtDayCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Tage',
      one: '1 Tag',
    );
    return '$_temp0';
  }

  @override
  String get rtStartEmptyWorkout => 'Leeres Workout starten';

  @override
  String get rtTodayTitle => 'Bereit fürs Training?';

  @override
  String get rtMyRoutines => 'Meine Routinen';

  @override
  String get rtAllRoutines => 'Alle Routinen';

  @override
  String get rtWorkoutInProgress => 'Workout läuft';

  @override
  String get rtOtherWorkout => 'Anderes Workout';

  @override
  String get rtOtherWorkoutBody =>
      'Trainiere heute etwas anderes. Dein Programm bleibt, wo es ist.';

  @override
  String get rtOpenWorkoutTitle => 'Ein Workout läuft gerade';

  @override
  String rtOpenWorkoutBody(String name) {
    return '$name ist noch nicht beendet.';
  }

  @override
  String get rtFinishAndStartNew => 'Beenden und neu starten';

  @override
  String get rtContinueWorkout => 'Workout fortsetzen';

  @override
  String get leaveWorkoutTitle => 'Dieses Workout verlassen?';

  @override
  String get leaveWorkoutBody =>
      'Es läuft weiter, bis du es beendest oder verwirfst.';

  @override
  String get keepWorkoutRunning => 'Weiterlaufen lassen';

  @override
  String get workoutInProgressResume => 'Fortsetzen';

  @override
  String get workoutPausedBarTitle => 'Workout pausiert';

  @override
  String get workoutPausedBarOpen => 'Öffnen';

  @override
  String get workoutInProgressBarHint => 'Laufendes Workout öffnen';

  @override
  String rtPausedBodyPlain(String day) {
    return 'Dein Platz bleibt erhalten: Wenn du zurückkommst, ist $day dran.';
  }

  @override
  String get editProgramTitle => 'Programm bearbeiten';

  @override
  String get editDayTitle => 'Tag bearbeiten';

  @override
  String get editEdit => 'Bearbeiten';

  @override
  String get editClose => 'Schließen';

  @override
  String get editDone => 'Fertig';

  @override
  String get editAdd => 'Hinzufügen';

  @override
  String get editCreate => 'Erstellen';

  @override
  String get editSaved => 'Programm gespeichert';

  @override
  String get editFewer => 'Weniger';

  @override
  String get editMore => 'Mehr';

  @override
  String get editDragHandle => 'Zum Umordnen ziehen';

  @override
  String get editDuplicate => 'Duplizieren';

  @override
  String editCopyName(String name) {
    return '$name (Kopie)';
  }

  @override
  String get editDiscard => 'Verwerfen';

  @override
  String get editDiscardTitle => 'Änderungen verwerfen?';

  @override
  String get editDiscardBody =>
      'Was du hier geändert hast, ist nicht gespeichert.';

  @override
  String get unsavedTitle => 'Änderungen speichern?';

  @override
  String get unsavedKeepEditing => 'Weiter bearbeiten';

  @override
  String get editCannotSave =>
      'Das lässt sich noch nicht speichern. Prüf die Namen des Programms und seiner Tage.';

  @override
  String get editNameRequired => 'Gib einen Namen ein.';

  @override
  String get editProblemProgramName => 'Das Programm braucht einen Namen';

  @override
  String get editProblemDayName => 'Jeder Tag braucht einen Namen';

  @override
  String get editProblemNoDays => 'Füge mindestens einen Tag hinzu';

  @override
  String get editDayName => 'Name des Tages';

  @override
  String get editExtraSets => 'Zusatzsätze erlaubt';

  @override
  String get editDayHint =>
      'Tippen für Sätze · halten oder ziehen zum Umordnen · wischen zum Entfernen';

  @override
  String get editDayEmptyTitle => 'Noch keine Übungen';

  @override
  String get editDayEmptyBody => 'Bis du eine hinzufügst, ist das ein Ruhetag.';

  @override
  String get editAddExercise => 'Übung hinzufügen';

  @override
  String get editExerciseOptions => 'Übungsoptionen';

  @override
  String get editSets => 'Sätze bearbeiten';

  @override
  String get editReplaceExercise => 'Übung ersetzen';

  @override
  String get editSupersetWithNext => 'Supersatz mit der nächsten';

  @override
  String get editLeaveSuperset => 'Aus dem Supersatz nehmen';

  @override
  String get editSupersetOptions => 'Supersatz-Optionen';

  @override
  String get editSupersetAdd => 'Übung zum Supersatz hinzufügen';

  @override
  String get editSupersetUnlink => 'Lösen';

  @override
  String get editSupersetRemove => 'Supersatz entfernen';

  @override
  String get editSupersetRemoved => 'Supersatz entfernt.';

  @override
  String get editSupersetHelp =>
      'Je ein Satz jeder Übung nacheinander ist eine Runde, dann kommt die Pause.';

  @override
  String get editRounds => 'Runden';

  @override
  String get editRoundRest => 'Pause nach jeder Runde';

  @override
  String editRoundNumber(int number) {
    return 'Runde $number';
  }

  @override
  String get editAddRound => 'Runde hinzufügen';

  @override
  String get editRemoveRound => 'Runde entfernen';

  @override
  String editSupersetRounds(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Runden',
      one: '$count Runde',
    );
    return '$_temp0';
  }

  @override
  String editSupersetRest(String rest) {
    return '$rest Pause nach jeder Runde';
  }

  @override
  String get editRemoveExercise => 'Entfernen';

  @override
  String editExerciseRemoved(String name) {
    return '$name entfernt';
  }

  @override
  String get editWarmups => 'Aufwärmsätze';

  @override
  String get editAllSets => 'Alle Sätze';

  @override
  String get editAddSet => 'Satz hinzufügen';

  @override
  String get editRemoveSet => 'Satz entfernen';

  @override
  String get editRepsHint => 'Wdh., z. B. 8-12';

  @override
  String get editTimeHint => 'Zeit, z. B. 30 s';

  @override
  String get editTextHint => 'Ziel';

  @override
  String get editRirTooltip => 'Angestrebte Anstrengung (RIR)';

  @override
  String get editRirNone => 'Kein RIR';

  @override
  String get editRirNoneLong => 'Kein RIR-Ziel';

  @override
  String get editRirFailure => 'RIR 0 · bis zum Muskelversagen';

  @override
  String get editRestTooltip => 'Pause nach dem Satz';

  @override
  String get editRestNone => 'Keine Pause festgelegt';

  @override
  String get editIntensityHint =>
      'Kommt nach dem letzten Arbeitssatz: Dropsätze, Teilwiederholungen, Myo-Reps, Halten.';

  @override
  String get editFieldTarget => 'Ziel';

  @override
  String get editPercentAdd => 'Last in % des 1RM';

  @override
  String get editPercentField => '% des 1RM';

  @override
  String get editPercentHint => '75-80';

  @override
  String get editPercentMaxOf => '1RM von';

  @override
  String get editPercentMaxAnother => 'Andere Übung';

  @override
  String editPercentMaxKnown(String weight) {
    return '≈ $weight aus deinen letzten 4 Monaten';
  }

  @override
  String get editPercentMaxUnknown =>
      'Noch nicht bekannt: keine aktuellen Sätze mit höchstens 12 Wdh.';

  @override
  String get editPercentMaxBodyweight =>
      'Übung mit Körpergewicht: Es wird kein Gewicht berechnet';

  @override
  String get editFieldLoad => 'Last';

  @override
  String get editFieldLoadHint => '-25%';

  @override
  String get editFieldRange => 'Bewegungsumfang';

  @override
  String get editFieldRangeHint => 'z. B. gedehnte Hälfte';

  @override
  String get editFieldSeconds => 'Sekunden';

  @override
  String get editFieldPosition => 'Position';

  @override
  String get editFieldPositionHint => 'z. B. gedehnt';

  @override
  String get editFieldTechnique => 'Technik';

  @override
  String get editFieldTechniqueHint => 'z. B. Rest-Pause';

  @override
  String get editNotes => 'Notizen';

  @override
  String get editRestNote => 'Pause in Worten';

  @override
  String get editRestNoteHint => 'z. B. 2–3 min';

  @override
  String get editSlotNote => 'Notiz zu dieser Übung';

  @override
  String get editSlotNoteHint => 'Ein Hinweis zu dieser Übung an diesem Tag';

  @override
  String get editReachTitle => 'Für welche Wochen gilt die Änderung?';

  @override
  String editReachThisWeek(int week) {
    return 'Nur Woche $week';
  }

  @override
  String get editReachThisWeekHint =>
      'Alle anderen Wochen bleiben, wie sie sind.';

  @override
  String editReachFromThisWeek(int week) {
    return 'Ab Woche $week';
  }

  @override
  String editReachFromThisWeekHint(int week, int last) {
    return 'Wochen $week–$last. Die Wochen davor bleiben, wie sie sind.';
  }

  @override
  String get editReachEveryWeek => 'Jede Woche';

  @override
  String editReachEveryWeekHint(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Alle $count Wochen, auch die schon trainierten.',
      one: 'Das ganze Programm.',
    );
    return '$_temp0';
  }

  @override
  String get editReachCycleNote =>
      'Ein neuer Zyklus wiederholt das Programm Woche für Woche so, wie du es hier lässt.';

  @override
  String get editProgramName => 'Name des Programms';

  @override
  String get editProgramNameHint => 'z. B. Oberkörper / Unterkörper';

  @override
  String get editProgramSummary => 'Kurzfassung';

  @override
  String get editProgramSummaryHint => 'Ein, zwei Zeilen über das Programm';

  @override
  String get editProgramDescription => 'Beschreibung';

  @override
  String get editProgramDescriptionHint =>
      'Wie man es trainiert und sich steigert';

  @override
  String get editDays => 'Tage';

  @override
  String editDaysOfWeek(int week) {
    return 'Die Tage, wie sie in Woche $week sind. Tippen öffnet die Übungen.';
  }

  @override
  String get editNoDays => 'Noch keine Tage. Füge den ersten hinzu.';

  @override
  String get editAddDay => 'Tag hinzufügen';

  @override
  String get editDayOptions => 'Tagesoptionen';

  @override
  String get editDayExercises => 'Übungen bearbeiten';

  @override
  String get editDayKept =>
      'An diesem Tag sind Workouts eingetragen, darum bleibt er. Nimm die Übungen heraus, um ihn zum Ruhetag zu machen.';

  @override
  String get editRemoveDay => 'Tag entfernen';

  @override
  String editDayRemoved(String name) {
    return '$name entfernt';
  }

  @override
  String get editPickWeek => 'Andere Woche zeigen';

  @override
  String get editPlanByWeeks => 'Nach Wochen planen';

  @override
  String get editPlanByWeeksBody =>
      'Für einen Plan, der sich von Woche zu Woche ändert: Blöcke, Deloads, Progression. Ohne Wochen ist es einfach eine Reihe von Routinen.';

  @override
  String get editAddWeeks => 'Wochen hinzufügen';

  @override
  String get editAddWeek => 'Woche hinzufügen';

  @override
  String get editWeeksCount => 'Wochen';

  @override
  String get editDaysCount => 'Tage';

  @override
  String get editBlockName => 'Name des Blocks';

  @override
  String get editBlockNameHint => 'z. B. Basis, Deload';

  @override
  String editWholeBlock(int first, int last) {
    return 'Ganzen Block umbenennen (Wochen $first–$last)';
  }

  @override
  String get editWeekNote => 'Notiz zur Woche';

  @override
  String get editWeekNoteHint => 'Worum es in dieser Woche geht';

  @override
  String get editRemoveWeek => 'Woche entfernen';

  @override
  String get editWeekLocked =>
      'Wochen, die du in diesem Zyklus schon trainiert hast, behalten ihren Platz, damit die Einträge bei ihrer Woche bleiben.';

  @override
  String editWeekDuplicated(int week, int copy) {
    return 'Woche $week als Woche $copy kopiert';
  }

  @override
  String editWeekRemoved(int week) {
    return 'Woche $week entfernt';
  }

  @override
  String get editNoSchedule =>
      'Keine festen Tage: Die Tage werden der Reihe nach trainiert, wann immer du trainierst.';

  @override
  String get editSetSchedule => 'Wochentage planen';

  @override
  String get editRemoveSchedule => 'Wochentage entfernen';

  @override
  String editScheduleDay(String weekday) {
    return 'Was trainierst du am $weekday?';
  }

  @override
  String get editReset => 'Auf importierte Fassung zurücksetzen';

  @override
  String get editResetTitle => 'Programm zurücksetzen?';

  @override
  String get editResetBody =>
      'Der Plan wird wieder so, wie er importiert wurde. Deine Einträge bleiben. Gespeichert wird erst, wenn du speicherst.';

  @override
  String get editResetConfirm => 'Zurücksetzen';

  @override
  String get editNewProgram => 'Neues Programm';

  @override
  String get dayPlanned => 'Geplant';

  @override
  String exerciseCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Übungen',
      one: '1 Übung',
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
  String get warmupEmptyBar => 'leere Stange';

  @override
  String get intensityLight => 'leicht';

  @override
  String get intensityModerate => 'mittel';

  @override
  String get intensityHeavy => 'schwer';

  @override
  String tempoLabel(String tempo) {
    return 'Tempo $tempo';
  }

  @override
  String get extraSetsAllowed => 'Zusatzsätze erlaubt';

  @override
  String planRest(String rest) {
    return 'Pause $rest';
  }

  @override
  String get viewPlan => 'Plan ansehen';

  @override
  String pausedSince(String date) {
    return 'Seit $date';
  }

  @override
  String pausedBody(String unit, String day, int week) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'Zyklus',
      'other': 'Woche',
    });
    return 'Dein Platz bleibt erhalten: Wenn du zurückkommst, ist $day in $_temp0 $week dran.';
  }

  @override
  String pausedBodyDone(String unit) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'Durchlauf',
      'other': 'Zyklus',
    });
    return 'Dieser $_temp0 ist beendet. Setz das Programm fort, um den nächsten zu starten.';
  }

  @override
  String get resumeProgram => 'Programm fortsetzen';

  @override
  String cycleLabel(String unit, int cycle) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'Durchlauf',
      'other': 'Zyklus',
    });
    return '$_temp0 $cycle';
  }

  @override
  String cycleDoneSummary(String unit, int done, int total) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'Durchlauf',
      'other': 'Zyklus',
    });
    return '$done von $total Workouts erledigt. Starte den nächsten $_temp0, um das Programm noch einmal zu machen; dieser bleibt in deinem Verlauf.';
  }

  @override
  String startCycle(String unit, int cycle) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'Durchlauf',
      'other': 'Zyklus',
    });
    return '$_temp0 $cycle starten';
  }

  @override
  String lookBack(String unit) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'Durchlauf',
      'other': 'Zyklus',
    });
    return '$_temp0 im Rückblick';
  }

  @override
  String get planOfTheDay => 'Plan des Tages';

  @override
  String moreExercises(int count) {
    return '+ $count weitere';
  }

  @override
  String get thisWeek => 'Diese Woche';

  @override
  String workoutsOf(int done, int total) {
    return '$done/$total';
  }

  @override
  String dayNumber(int number) {
    return 'Tag $number';
  }

  @override
  String weekNote(String unit, int week) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'Zyklus',
      'other': 'Woche',
    });
    return 'Notiz zu $_temp0 $week';
  }

  @override
  String get lastWorkout => 'Letztes Workout';

  @override
  String get dayToday => 'heute';

  @override
  String get dayYesterday => 'gestern';

  @override
  String daysAgo(int days) {
    return 'vor $days Tagen';
  }

  @override
  String programAdded(String program) {
    return '$program zu deinen Programmen hinzugefügt';
  }

  @override
  String get obSkipSetup => 'Einrichtung überspringen';

  @override
  String get obSkip => 'Überspringen';

  @override
  String get obBack => 'Zurück';

  @override
  String get obContinue => 'Weiter';

  @override
  String obProgress(int step, int total) {
    return 'Schritt $step von $total';
  }

  @override
  String get obWelcomeTitle => 'Willkommen bei Sore Today';

  @override
  String get obWelcomeBody =>
      'Dein ganzes Training an einem Ort. Das kannst du hier tun:';

  @override
  String get obWelcomeProgram => 'Einem Programm folgen';

  @override
  String get obWelcomeProgramHint =>
      'Woche für Woche, mit geplanten Sätzen, Wdh. und Anstrengung.';

  @override
  String get obWelcomeRoutines => 'Eigene Routinen bauen';

  @override
  String get obWelcomeRoutinesHint =>
      'Speichere Workouts, die du magst, und starte sie mit einem Tipp.';

  @override
  String get obWelcomeSmart => 'Ein smartes Workout bekommen';

  @override
  String get obWelcomeSmartHint =>
      'Gemacht für das Gym, in dem du bist, und die Muskeln, die erholt sind.';

  @override
  String get obWelcomeProgress => 'Deinen Fortschritt verfolgen';

  @override
  String get obWelcomeProgressHint =>
      'Jeder Satz und Rekord, und wie du stärker wirst.';

  @override
  String get obWelcomeStart => 'Einrichten';

  @override
  String get obWelcomeTime =>
      'Dauert etwa eine Minute. Du kannst später alles ändern.';

  @override
  String get obGoalTitle => 'Was ist dein Hauptziel?';

  @override
  String get obGoalHint =>
      'So können wir dir passende Programme und Workouts vorschlagen.';

  @override
  String get obGoalLoseFat => 'Fett verlieren';

  @override
  String get obGoalLoseFatHint =>
      'Trainiere regelmäßig und halte deine Kraft, während du Fett verlierst.';

  @override
  String get obGoalGeneral => 'Allgemeine Fitness';

  @override
  String get obGoalGeneralHint => 'Fit fühlen, gut bewegen, gesund bleiben.';

  @override
  String get obGoalMuscle => 'Muskeln aufbauen';

  @override
  String get obGoalMuscleHint =>
      'Lass deine Muskeln mit genug Trainingsvolumen wachsen.';

  @override
  String get obGoalStrength => 'Stärker werden';

  @override
  String get obGoalStrengthHint => 'Beweg mehr Gewicht bei den großen Übungen.';

  @override
  String get obExpTitle => 'Wie lange trainierst du schon mit Gewichten?';

  @override
  String get obExpHint =>
      'Damit die Vorschläge auf dem richtigen Niveau beginnen.';

  @override
  String get obExpBeginner => 'Neu dabei';

  @override
  String get obExpBeginnerHint =>
      'Weniger als ein Jahr, oder du fängst heute an.';

  @override
  String get obExpIntermediate => 'Eine Weile';

  @override
  String get obExpIntermediateHint =>
      'Ein bis drei Jahre regelmäßiges Training.';

  @override
  String get obExpAdvanced => 'Viele Jahre';

  @override
  String get obExpAdvancedHint =>
      'Mehr als drei Jahre, und du kennst deine Werte.';

  @override
  String get obDaysTitle =>
      'An wie vielen Tagen pro Woche kannst du trainieren?';

  @override
  String get obDaysHint =>
      'Sei realistisch: Hingehen schlägt den perfekten Plan.';

  @override
  String obDaysCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Tage pro Woche',
      one: '1 Tag pro Woche',
    );
    return '$_temp0';
  }

  @override
  String get obDays2Hint => 'Ganzkörper, zweimal pro Woche';

  @override
  String get obDays3Hint => 'Ein klassischer Einstieg';

  @override
  String get obDays4Hint => 'Ober- und Unterkörper, je zweimal';

  @override
  String get obDays5Hint => 'Mehr Zeit für jeden Muskel';

  @override
  String get obDays6Hint => 'Für alle, die es ernst meinen';

  @override
  String get obPlaceTitle => 'Wo trainierst du?';

  @override
  String get obPlaceHint =>
      'Wir richten dein Gym ein, damit du nur Übungen siehst, die dort möglich sind.';

  @override
  String get obPlaceCommercial => 'Fitnessstudio';

  @override
  String get obPlaceCommercialHint =>
      'Langhanteln, Maschinen, Kabelzüge und Kurzhanteln.';

  @override
  String get obPlaceHome => 'Home-Gym';

  @override
  String get obPlaceHomeHint =>
      'Kurzhanteln, eine Bank, Bänder und eine Klimmzugstange.';

  @override
  String get obPlaceHotel => 'Hotel oder unterwegs';

  @override
  String get obPlaceHotelHint =>
      'Ein kleines Gym mit Kurzhanteln und einer Bank.';

  @override
  String get obPlaceBodyweight => 'Nur Körpergewicht';

  @override
  String get obPlaceBodyweightHint => 'Ganz ohne Geräte.';

  @override
  String get obPlaceFooter =>
      'Du kannst die Ausstattung jederzeit unter Einstellungen → Gyms ändern.';

  @override
  String get obGymNameCommercial => 'Mein Gym';

  @override
  String get obGymNameHome => 'Home-Gym';

  @override
  String get obGymNameHotel => 'Hotel-Gym';

  @override
  String get obGymNameBodyweight => 'Körpergewicht';

  @override
  String get obHistoryTitle => 'Bring deinen Verlauf mit';

  @override
  String get obHistoryHint =>
      'Kommst du von einer anderen App? Nimm deine Workouts mit, dann laufen Rekorde und Fortschritt weiter.';

  @override
  String get srcHevyHow =>
      'Geh in Hevy auf Profile → Settings → Export & Import Data → Export Workouts und sichere die CSV-Datei in „Dateien“.';

  @override
  String get srcStrongHow =>
      'Geh in Strong auf Profile → Settings → Export Strong Data und sichere die CSV-Datei in „Dateien“.';

  @override
  String get srcFitNotesHow =>
      'Geh in FitNotes auf Settings → Spreadsheet Export, exportiere deine Workouts als CSV und sichere die Datei in „Dateien“.';

  @override
  String get srcFitbodHow =>
      'Geh in Fitbod auf Settings → Export Workout Data und sichere die CSV-Datei in „Dateien“.';

  @override
  String get srcSoreToday => 'SoreToday (alte App)';

  @override
  String get srcSoreTodayHow =>
      'Geh in der alten SoreToday-App auf Settings → Export progress und sichere die Datei. Sie bringt dein Programm, deine Einträge und Notizen mit.';

  @override
  String get srcSoreTodayCsvHow =>
      'Geh in Sore Today auf Einstellungen → CSV exportieren und sichere die Datei. Wähle workouts.csv (entpack den Export zuerst, falls er als .zip kam).';

  @override
  String get srcChooseFile => 'Exportdatei wählen';

  @override
  String get srcFresh => 'Ich fange neu an';

  @override
  String get srcFreshHint =>
      'Nichts mitzubringen. Dein Verlauf beginnt mit deinem ersten Workout.';

  @override
  String srcImportedTitle(String app) {
    return 'Aus $app importiert';
  }

  @override
  String srcImportedWorkouts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Workouts',
      one: '1 Workout',
    );
    return '$_temp0';
  }

  @override
  String srcImportedExercises(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count neue Übungen',
      one: '1 neue Übung',
    );
    return '$_temp0';
  }

  @override
  String srcImportedSets(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Sätze',
      one: '1 Satz',
    );
    return '$_temp0';
  }

  @override
  String get srcScreenTitle => 'Aus anderer App importieren';

  @override
  String get srcScreenHint =>
      'Wähle die App, in der deine Workouts sind. Gespeichert wird erst, wenn du geprüft hast, was hereinkommt.';

  @override
  String get obStartTitle => 'Wie willst du starten?';

  @override
  String get obStartHint =>
      'Wähle eins. Der Rest ist unter „Heute“ nur einen Tipp entfernt.';

  @override
  String get obStartProgram => 'Einem fertigen Programm folgen';

  @override
  String get obStartProgramHint =>
      'Wähle einen bewährten Plan, und die App sagt dir jeden Tag, was zu tun ist.';

  @override
  String get obStartSmart => 'Ein smartes Workout bekommen';

  @override
  String get obStartSmartHint =>
      'Jeden Tag ein neues Workout, gebaut aus deinem Gym, Ziel und deiner Erholung.';

  @override
  String get obStartRoutine => 'Eigene Routine bauen';

  @override
  String get obStartRoutineHint =>
      'Wähle deine Übungen und speichere sie als Routine.';

  @override
  String get obStartWorkout => 'Einfach ein Workout starten';

  @override
  String get obStartWorkoutHint =>
      'Starte leer und füge Übungen unterwegs hinzu.';

  @override
  String get todayMorning => 'Guten Morgen';

  @override
  String get todayAfternoon => 'Guten Tag';

  @override
  String get todayEvening => 'Guten Abend';

  @override
  String get todayStatusNew => 'Zeit für dein erstes Workout.';

  @override
  String get todayStatusDone => 'Gut trainiert heute. Erhol dich gut.';

  @override
  String get todayStartTitle => 'Workout starten';

  @override
  String get todayStartBody =>
      'Starte leer und füge Übungen unterwegs hinzu, oder starte unten eine deiner Routinen.';

  @override
  String get gsTitle => 'Erste Schritte';

  @override
  String gsProgress(int done, int total) {
    return '$done von $total erledigt';
  }

  @override
  String get gsHide => 'Ausblenden';

  @override
  String get gsGym => 'Gym einrichten';

  @override
  String get gsGymHint => 'Sieh nur Übungen, die dort möglich sind.';

  @override
  String get gsPlan => 'Programm wählen oder Routine erstellen';

  @override
  String get gsPlanHint => 'Hab einen Plan, den du mit einem Tipp startest.';

  @override
  String get gsImport => 'Verlauf importieren';

  @override
  String get gsImportHint =>
      'Aus Hevy, Strong, FitNotes, Fitbod oder SoreToday.';

  @override
  String get gsWorkout => 'Erstes Workout eintragen';

  @override
  String get gsWorkoutHint =>
      'Starte jetzt eins; Übungen kommen unterwegs dazu.';

  @override
  String get gsDone => 'Fertig';

  @override
  String get rtEmptyTitle => 'Was ist eine Routine?';

  @override
  String get rtEmptyBody =>
      'Ein Workout, das du speicherst: deine Übungen und Sätze, mit einem Tipp startbereit.';

  @override
  String get rtCreateRoutine => 'Routine erstellen';

  @override
  String get settingsSetupAgain => 'Einrichtung wiederholen';

  @override
  String get settingsSetupAgainHint =>
      'Ziel, Gym und Verlauf, wie beim ersten Start.';

  @override
  String get dayNotFound => 'Dieser Tag gehört nicht zum Programm.';

  @override
  String get restDayBody =>
      'Ruhetag. Heute kein Training; Erholung gehört zum Plan.';

  @override
  String finishedOn(String date) {
    return 'Beendet: $date';
  }

  @override
  String startedOn(String date) {
    return 'Begonnen: $date';
  }

  @override
  String setsLoggedTotal(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Sätze eingetragen',
      one: '1 Satz eingetragen',
    );
    return '$_temp0';
  }

  @override
  String get viewInHistory => 'im Verlauf ansehen';

  @override
  String setsLogged(int logged, int planned) {
    return '$logged/$planned Sätze';
  }

  @override
  String supersetLabel(String group) {
    return 'Supersatz $group';
  }

  @override
  String get workingSets => 'Arbeitssätze';

  @override
  String get intensitySets => 'Intensitätssätze';

  @override
  String get trainThisNext => 'Diesen Tag als nächsten trainieren';

  @override
  String get resumeToTrainTitle => 'Das Programm ist pausiert';

  @override
  String get resumeToTrainBody =>
      'Wenn du dieses Workout startest, läuft das Programm weiter.';

  @override
  String get resumeAndStart => 'Fortsetzen und starten';

  @override
  String get actionCancel => 'Abbrechen';

  @override
  String get aboutProgram => 'Über das Programm';

  @override
  String get aboutRoutines => 'Über die Routinen';

  @override
  String programVersion(String version) {
    return 'v$version';
  }

  @override
  String cycleProgress(String unit) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'Durchlauf',
      'other': 'Zyklus',
    });
    return 'Fortschritt im $_temp0';
  }

  @override
  String get intensityTechniques => 'Intensitätstechniken';

  @override
  String get weeklySchedule => 'Wochenübersicht';

  @override
  String weeksTitle(String unit) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'Zyklen',
      'other': 'Wochen',
    });
    return '$_temp0';
  }

  @override
  String get currentWeek => 'Aktuell';

  @override
  String get manageProgram => 'Programm verwalten';

  @override
  String get pauseProgram => 'Programm pausieren';

  @override
  String get pauseProgramHint =>
      'Für eine Auszeit oder Training außerhalb des Programms. Dein Platz bleibt erhalten.';

  @override
  String get resumeProgramHint => 'Mach dort weiter, wo du pausiert hast.';

  @override
  String startCycleHint(String unit) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'Zyklus',
      'other': 'Woche',
    });
    String _temp1 = intl.Intl.selectLogic(unit, {
      'cycle': 'Durchlauf',
      'other': 'Zyklus',
    });
    return 'Das Programm beginnt wieder bei $_temp0 1. Dieser $_temp1 bleibt in deinem Verlauf.';
  }

  @override
  String restartCycle(String unit, int cycle) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'Durchlauf',
      'other': 'Zyklus',
    });
    return '$_temp0 $cycle neu starten';
  }

  @override
  String restartCycleHint(String unit, int count) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'Durchlaufs',
      'other': 'Zyklus',
    });
    String _temp1 = intl.Intl.selectLogic(unit, {
      'cycle': 'Durchlaufs',
      'other': 'Zyklus',
    });
    String _temp2 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Löscht die $count Workouts dieses $_temp0 und beginnt ihn von vorn.',
      one: 'Löscht das 1 Workout dieses $_temp1 und beginnt ihn von vorn.',
    );
    return '$_temp2';
  }

  @override
  String restartCycleNothing(String unit) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'Durchlauf',
      'other': 'Zyklus',
    });
    return 'In diesem $_temp0 ist noch nichts eingetragen.';
  }

  @override
  String get programLibrary => 'Programme';

  @override
  String get programLibraryHint =>
      'Wechsle zu einem anderen Programm oder importiere eins.';

  @override
  String nextCycleTitle(String unit, int cycle) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'Durchlauf',
      'other': 'Zyklus',
    });
    return '$_temp0 $cycle starten?';
  }

  @override
  String nextCycleBody(String unit, int cycle) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'Zyklus',
      'other': 'Woche',
    });
    String _temp1 = intl.Intl.selectLogic(unit, {
      'cycle': 'Durchlauf',
      'other': 'Zyklus',
    });
    return 'Das Programm beginnt wieder bei $_temp0 1. Alles, was du in $_temp1 $cycle eingetragen hast, bleibt in deinem Verlauf.';
  }

  @override
  String get nextCycleConfirm => 'Starten';

  @override
  String restartCycleTitle(String unit, int cycle) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'Durchlauf',
      'other': 'Zyklus',
    });
    return '$_temp0 $cycle neu starten?';
  }

  @override
  String restartCycleBody(String unit, int count) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'Durchlaufs',
      'other': 'Zyklus',
    });
    String _temp1 = intl.Intl.selectLogic(unit, {
      'cycle': 'Durchlaufs',
      'other': 'Zyklus',
    });
    String _temp2 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Alle $count Workouts dieses $_temp0 werden mit allen eingetragenen Sätzen gelöscht.',
      one:
          'Das 1 Workout dieses $_temp1 wird mit allen eingetragenen Sätzen gelöscht.',
    );
    String _temp3 = intl.Intl.selectLogic(unit, {
      'cycle': 'Durchläufe',
      'other': 'Zyklen',
    });
    return '$_temp2 Andere $_temp3 und deine Notizen bleiben. Das lässt sich nicht rückgängig machen.';
  }

  @override
  String get restartCycleConfirm => 'Löschen und neu starten';

  @override
  String get noProgramTitle => 'Noch kein Programm';

  @override
  String get noProgramBody =>
      'Ein Programm plant dein Training Woche für Woche: welche Tage, welche Übungen, wie viele Sätze und wie hart. Wähle ein fertiges, und die App sagt dir jeden Tag, was zu tun ist.';

  @override
  String get noProgramBrowse => 'Programme ansehen';

  @override
  String get importProgram => 'Aus Datei importieren';

  @override
  String get libraryEmpty =>
      'Noch keine Programme auf diesem Gerät. Importiere eine Programmdatei oder einen SoreToday-Export.';

  @override
  String get importNotAProgram =>
      'Diese Datei ist weder ein Programm noch ein SoreToday-Export.';

  @override
  String get programActive => 'Aktiv';

  @override
  String get programOptions => 'Programmoptionen';

  @override
  String get useProgram => 'Dieses Programm nutzen';

  @override
  String get deleteProgram => 'Programm löschen';

  @override
  String switchProgramTitle(String program) {
    return 'Zu $program wechseln?';
  }

  @override
  String switchProgramBody(String current) {
    return '$current behält Zyklus und Einträge, du kannst also jederzeit zurückwechseln.';
  }

  @override
  String get switchProgramBodyFirst => 'Es wird das Programm, dem du folgst.';

  @override
  String get switchProgramConfirm => 'Wechseln';

  @override
  String deleteProgramTitle(String program) {
    return '$program löschen?';
  }

  @override
  String get deleteProgramBody =>
      'Das Programm wird von diesem Gerät entfernt.';

  @override
  String deleteProgramBodyLogged(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Die $count Workouts, die du damit trainiert hast, bleiben',
      one: 'Das 1 Workout, das du damit trainiert hast, bleibt',
    );
    return 'Das Programm und deine Änderungen an seinem Plan werden entfernt. $_temp0 in deinem Verlauf.';
  }

  @override
  String get deleteProgramConfirm => 'Löschen';

  @override
  String weekCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Wochen',
      one: '1 Woche',
    );
    return '$_temp0';
  }

  @override
  String cycleCount(int count, int days) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Zyklen',
      one: '1 Zyklus',
    );
    return '$_temp0 zu $days Tagen';
  }

  @override
  String trainingDayCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Trainingstage',
      one: '1 Trainingstag',
    );
    return '$_temp0';
  }

  @override
  String trainingDayRange(int fewest, int most) {
    return '$fewest–$most Trainingstage';
  }

  @override
  String workoutCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Workouts',
      one: '1 Workout',
    );
    return '$_temp0';
  }

  @override
  String runPosition(int cycle, int week, int weeks) {
    return 'Zyklus $cycle · Woche $week von $weeks';
  }

  @override
  String weekTitle(int week) {
    return 'Woche $week';
  }

  @override
  String get programPaused => 'Programm pausiert';

  @override
  String get restDay => 'Ruhetag';

  @override
  String get startWorkout => 'Workout starten';

  @override
  String get continueWorkout => 'Workout fortsetzen';

  @override
  String get openWorkout => 'Workout öffnen';

  @override
  String get upNext => 'Als Nächstes';

  @override
  String get dayDone => 'Erledigt';

  @override
  String get dayInProgress => 'Läuft';

  @override
  String cycleDoneTitle(String unit) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'Durchlauf',
      'other': 'Zyklus',
    });
    return '$_temp0 beendet';
  }

  @override
  String get importing => 'Import läuft …';

  @override
  String get importNotAnExport => 'Diese Datei ist kein SoreToday-Export.';

  @override
  String get importFailed =>
      'Der Import hat nicht geklappt. Nichts wurde geändert.';

  @override
  String importDone(String program, int workouts, int sets, int notes) {
    return '$program importiert: $workouts Workouts, $sets Sätze, $notes Notizen';
  }

  @override
  String get loadFailed => 'Beim Laden deiner Daten ist etwas schiefgegangen.';

  @override
  String get retry => 'Erneut versuchen';

  @override
  String get plateChangeSettings => 'Stangen und Scheiben ändern';

  @override
  String get settingsDataResultRoutines => 'Routinen';

  @override
  String get settingsDataResultGyms => 'Gyms';

  @override
  String warmupCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Aufwärmsätze',
      one: '1 Aufwärmsatz',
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
      other: '$count Sätze',
      one: '1 Satz',
    );
    return '$_temp0';
  }

  @override
  String rirTarget(String rir) {
    return 'RIR $rir';
  }

  @override
  String get setTypeWarmup => 'Aufwärmen';

  @override
  String get setTypeDrop => 'Dropsatz';

  @override
  String get setTypePartial => 'Partials';

  @override
  String get setTypeHold => 'Halten';

  @override
  String get setTypeMyoRep => 'Myo-Reps';

  @override
  String get setTypeExtension => 'Verlängerung';

  @override
  String ruleTipUp(String step, int reps) {
    return '+$step: alle Sätze mit $reps';
  }

  @override
  String ruleTipDoubleUp(String step, int reps) {
    return '+$step: letzter Satz $reps Wdh.';
  }

  @override
  String get ruleTipClimb => 'gleiches Gewicht, eine Wdh. mehr';

  @override
  String ruleTipHold(int misses, int limit) {
    return 'Wdh. verfehlt, noch mal ($misses von $limit)';
  }

  @override
  String ruleTipReset(int misses) {
    String _temp0 = intl.Intl.pluralLogic(
      misses,
      locale: localeName,
      other: '$misses-mal in Folge verfehlt',
      one: 'Wdh. verfehlt',
    );
    return 'Reset −10 %: $_temp0';
  }

  @override
  String ruleTipRepsUp(int reps) {
    return '+1 Wdh.: alle Sätze mit $reps';
  }

  @override
  String ruleTipRepsHold(int reps) {
    return 'noch mal, jeder Satz auf $reps';
  }

  @override
  String ruleTipTimeUp(int seconds) {
    return '+$seconds s: jeden Satz gehalten';
  }

  @override
  String get ruleTipTimeHold => 'ein Satz war zu kurz, noch mal';

  @override
  String ruleTipTimeReset(int misses) {
    return 'Reset −10 %: $misses-mal in Folge zu kurz';
  }

  @override
  String ruleRepsTarget(int reps) {
    return '$reps Wdh.';
  }

  @override
  String get ruleLabel => 'Progression';

  @override
  String get ruleSheetTitle => 'Progressionsregel';

  @override
  String get ruleRoutineHint =>
      'Für alle Übungen hier; einzelne können ihre eigene haben.';

  @override
  String get ruleNone => 'Klassische Tipps';

  @override
  String get ruleNoneHelp =>
      'Tipps zu jedem Satz: nächstes Gewicht und Wdh. aus deinen besten Sätzen, wie in SoreToday.';

  @override
  String get ruleLinear => 'Linear';

  @override
  String get ruleLinearHelp =>
      'Alle Sätze am Ziel: nächstes Mal einen Schritt schwerer.';

  @override
  String get ruleDouble => 'Doppelte Progression';

  @override
  String get ruleDoubleHelp =>
      'Arbeite dich im Wdh.-Bereich hoch, dann mehr Gewicht und wieder unten anfangen.';

  @override
  String get ruleGreyskull => 'Greyskull LP';

  @override
  String get ruleGreyskullHelp =>
      'Letzter Satz bis zum Maximum; ab 10 Wdh. doppelter Schritt, verfehlt −10 %.';

  @override
  String get ruleTime => 'Zeit steigern';

  @override
  String get ruleTimeHelp =>
      'Jeder Satz die ganze Zeit gehalten: nächstes Mal 5 s länger.';

  @override
  String ruleInheritRoutine(String rule) {
    return 'Wie die Routine: $rule';
  }

  @override
  String ruleInheritDay(String rule) {
    return 'Wie der Tag: $rule';
  }

  @override
  String get ruleInheritHelp => 'Folgt der Regel für alle Übungen.';

  @override
  String get ormTitle => 'Geschätztes 1RM';

  @override
  String ormFrom(String weight, int reps, String date) {
    return 'aus $weight × $reps · $date';
  }

  @override
  String get ormNone => 'Noch kein Satz mit höchstens 12 Wdh.';

  @override
  String get ormCap => 'Über 12 Wdh. keine Schätzung.';

  @override
  String get ormCalculator => 'Rechner';

  @override
  String ormWeight(String unit) {
    return 'Gewicht ($unit)';
  }

  @override
  String get ormReps => 'Wdh.';

  @override
  String ormResult(String weight) {
    return '1RM ≈ $weight';
  }

  @override
  String get ormTable => 'Lasten für 1 bis 12 Wdh.';

  @override
  String ormRepsShort(int reps) {
    return '$reps×';
  }

  @override
  String get tipApply => 'Diesen Vorschlag nutzen';

  @override
  String tipWarmup(int percent) {
    return '$percent % des Arbeitsgewichts';
  }

  @override
  String get tipWarmupHistory => 'dein Aufwärmen vom letzten Mal';

  @override
  String get tipWarmupHistoryScaled => 'dein Aufwärmen, an heute angepasst';

  @override
  String get tipWarmupAdjusted => 'folgt deinem Aufwärmen';

  @override
  String get tipHistoryIncrease => 'letztes Mal obere Wdh.-Zahl';

  @override
  String get tipHistoryDecrease => 'letztes Mal unter dem Bereich';

  @override
  String tipAimHigher(int reps) {
    String _temp0 = intl.Intl.pluralLogic(
      reps,
      locale: localeName,
      other: 'mehr als $reps Wdh.',
      one: 'mehr als 1 Wdh.',
    );
    return '$_temp0';
  }

  @override
  String get tipSynced => 'gleich in jedem Satz';

  @override
  String get tipSessionIncrease => 'letzter Satz war leicht';

  @override
  String get tipSessionTopHit => 'letzter Satz am oberen Ende';

  @override
  String get tipSessionCarry => 'wie dein letzter Satz';

  @override
  String get tipSessionDecrease => 'letzter Satz war zu kurz';

  @override
  String get tipWarmupIncrease => 'starkes Aufwärmen heute';

  @override
  String get tipWarmupDecrease => 'leichteres Aufwärmen heute';

  @override
  String get tipWarmupBased => 'aus dem heutigen Aufwärmen';

  @override
  String tipDeload(int percent) {
    return 'Deload, $percent % vom Üblichen';
  }

  @override
  String get tipReadinessHold => 'wegen Bereitschaft gehalten';

  @override
  String get tipReadinessLighter => 'heute leichter';

  @override
  String tipPercent(String percent, String max) {
    return '$percent % deines Maximums von $max';
  }

  @override
  String percentShare(String percent) {
    return '$percent %';
  }

  @override
  String percentOfMax(String percent) {
    return '$percent % 1RM';
  }

  @override
  String percentOfExercise(String percent, String exercise) {
    return '$percent % von $exercise';
  }

  @override
  String get tipAfterBreak => 'zurück nach einer Auszeit';

  @override
  String tipDerived(int percent) {
    return '$percent % des Arbeitssatzes';
  }

  @override
  String get tipDerivedSame => 'wie der Arbeitssatz';

  @override
  String tipDeloadBanner(String rir) {
    return 'Deload · RIR $rir oder mehr. Heute leichter.';
  }

  @override
  String tipBreakBanner(int days) {
    return '$days Tage seit deinem letzten Workout. Noch nicht steigern.';
  }

  @override
  String get tipReferenceUse => 'Als neue Referenz nutzen';

  @override
  String get tipReferenceUndo => 'Neue Referenz · Rückgängig';

  @override
  String get tipReferenceTitle => 'Heute als neue Referenz nutzen?';

  @override
  String tipReferenceBody(String exercise) {
    return 'Tipps für $exercise zählen ab dem heutigen Workout. Deine älteren Ergebnisse bleiben im Verlauf.';
  }

  @override
  String get tipReferenceConfirm => 'Nutzen';

  @override
  String get weeklyProgressTitle => 'Gegenüber letzter Woche';

  @override
  String weeklyProgressBody(
    int previousWeek,
    String previousWeight,
    int week,
    String weight,
    String change,
  ) {
    return 'Letzter Arbeitssatz, gleicher Tag:\nWoche $previousWeek: $previousWeight\nWoche $week: $weight\nÄnderung: $change';
  }

  @override
  String get refTitle => 'Referenz für den Fortschritt';

  @override
  String get refAll =>
      'Alle deine Workouts zählen für die Tipps und die Werte in leeren Sätzen.';

  @override
  String refFrom(String date) {
    return 'Zählt ab dem Workout vom $date. Frühere Workouts fließen nicht in die Tipps und die Werte in leeren Sätzen ein; sie bleiben im Verlauf.';
  }

  @override
  String get refClear => 'Alle zählen';

  @override
  String get refMove => 'Verschieben';

  @override
  String get refChoose => 'Workout wählen';

  @override
  String get refPickTitle => 'Ab welchem Workout zählen?';

  @override
  String get refPickHint =>
      'Dieses Workout und die danach zählen; frühere werden ignoriert.';

  @override
  String get plateButton => 'Scheiben';

  @override
  String get plateTitle => 'Scheiben';

  @override
  String get plateEzBar => 'SZ-Stange';

  @override
  String get plateSmithBar => 'Multipressenstange';

  @override
  String get plateTrapBar => 'Trap-Bar';

  @override
  String get plateNoBar => 'Keine Stange';

  @override
  String plateSum(String bar, String side) {
    return '$bar + $side pro Seite';
  }

  @override
  String get platePerSide => 'Pro Seite';

  @override
  String get platePerSideDumbbell => 'Pro Seite der Kurzhantel';

  @override
  String get plateNone => 'Keine Scheiben, nur die Stange.';

  @override
  String plateCount(int count, String plate) {
    return '$count × $plate';
  }

  @override
  String plateNotExact(String weight) {
    return '$weight lässt sich mit deinen Scheiben nicht laden.';
  }

  @override
  String plateUnderBar(String weight) {
    return '$weight ist leichter als die leere Stange.';
  }

  @override
  String plateUse(String weight) {
    return '$weight nutzen';
  }

  @override
  String workoutProgress(int done, int total) {
    return '$done von $total Sätzen';
  }

  @override
  String get workoutMenu => 'Workout-Aktionen';

  @override
  String get workoutEmpty => 'Für dieses Workout ist nichts geplant.';

  @override
  String get workoutGone => 'Dieses Workout gibt es nicht mehr.';

  @override
  String get resetWorkout => 'Workout zurücksetzen';

  @override
  String get resetWorkoutTitle => 'Dieses Workout von vorn beginnen?';

  @override
  String get resetWorkoutBody =>
      'Alles, was darin eingetragen, ausgelassen oder getauscht wurde, wird entfernt.';

  @override
  String get summaryTitle => 'Zusammenfassung';

  @override
  String get summaryDuration => 'Zeit';

  @override
  String get summaryVolume => 'Volumen';

  @override
  String get summaryExercises => 'Übungen';

  @override
  String get summarySets => 'Sätze';

  @override
  String summaryRecords(String names) {
    return 'Neue Bestwerte: $names';
  }

  @override
  String get sheetCancel => 'Abbrechen';

  @override
  String get sheetSave => 'Speichern';

  @override
  String get sheetDone => 'Fertig';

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
  String get badgeSkipped => 'Ausgelassen';

  @override
  String get badgeCompleted => 'Erledigt';

  @override
  String get supersetGroupLabel => 'Supersatz';

  @override
  String supersetWithRest(String rest) {
    return 'Supersatz · $rest Pause nach der Runde';
  }

  @override
  String get exerciseMenu => 'Übungsaktionen';

  @override
  String get actionSwap => 'Tauschen';

  @override
  String get actionEquipmentTaken => 'Gerät besetzt';

  @override
  String takenTitle(String equipment) {
    return 'Besetzt: $equipment';
  }

  @override
  String takenSetsToDo(String name, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$name · noch $count Sätze',
      one: '$name · noch 1 Satz',
    );
    return '$_temp0';
  }

  @override
  String get takenLater => 'Später in diesem Workout';

  @override
  String takenDoFirst(String name) {
    return 'Zuerst $name';
  }

  @override
  String takenThenBack(String name) {
    return 'Danach zurück zu $name';
  }

  @override
  String get takenInstead => 'Jetzt etwas anderes';

  @override
  String takenLastTime(String set) {
    return 'letztes Mal $set';
  }

  @override
  String get takenNotDone => 'noch nicht gemacht';

  @override
  String get takenSwapped => 'Für dieses Workout getauscht';

  @override
  String takenMoved(String name, String first) {
    return '$name kommt nach $first';
  }

  @override
  String get actionLogging => 'Eingabe der Sätze';

  @override
  String get actionEditSets => 'Sätze bearbeiten';

  @override
  String get editScopeTitle => 'Diese Änderung behalten für';

  @override
  String get editScopeToday => 'Nur heute';

  @override
  String get editScopeRoutine => 'Heute und die Routine';

  @override
  String get editScopeProgram => 'Heute und spätere Workouts des Programms';

  @override
  String get editScopeProgramDetail =>
      'Spätere Wochen behalten ihre eigenen geplanten Sätze. Ein geändertes RIR-Ziel verschiebt sich in jeder Woche um denselben Schritt; andere Änderungen gelten dort, wo eine Woche dasselbe geplant hat wie heute.';

  @override
  String get actionAddNote => 'Notiz hinzufügen';

  @override
  String get actionVideo => 'Video';

  @override
  String get actionExerciseHistory => 'Verlauf';

  @override
  String get actionSkip => 'Auslassen';

  @override
  String get skipExercise => 'Übung auslassen';

  @override
  String get actionUnskip => 'Doch machen';

  @override
  String get actionCompleteExercise => 'Übung abschließen';

  @override
  String get actionReopenExercise => 'Übung wieder öffnen';

  @override
  String get actionResetExercise => 'Zurücksetzen';

  @override
  String get resetExerciseTitle => 'Diese Übung zurücksetzen?';

  @override
  String get resetExerciseBody =>
      'Ihre eingetragenen Sätze in diesem Workout werden entfernt.';

  @override
  String get actionRemoveFromWorkout => 'Aus dem Workout entfernen';

  @override
  String removeExerciseTitle(String name) {
    return '$name entfernen?';
  }

  @override
  String removeExerciseBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count eingetragene Sätze werden verworfen.',
      one: '$count eingetragener Satz wird verworfen.',
    );
    return '$_temp0 Das Programm behält die Übung.';
  }

  @override
  String get sectionWarmup => 'Aufwärmen';

  @override
  String get sectionWorking => 'Arbeitssätze';

  @override
  String get addSet => 'Satz hinzufügen';

  @override
  String get removeSet => 'Satz entfernen';

  @override
  String get removeSetSwipe => 'Entfernen';

  @override
  String get duplicateSetSwipe => 'Duplizieren';

  @override
  String get setRemoved => 'Satz entfernt';

  @override
  String get nextExercise => 'Nächste Übung';

  @override
  String startRest(String time) {
    return 'Pause $time';
  }

  @override
  String restTaken(String time) {
    return '$time pausiert';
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
    return '$change Gewicht';
  }

  @override
  String holdSecondsIn(int seconds, String position) {
    return '$seconds s halten, $position';
  }

  @override
  String tempoHint(String tempo) {
    return 'Tempo $tempo';
  }

  @override
  String get effortLight => 'leicht';

  @override
  String get effortModerate => 'mittel';

  @override
  String get effortHeavy => 'schwer';

  @override
  String get romPartialStretched => 'Partials in der Dehnung';

  @override
  String get romPartialShortened => 'Partials in der Kontraktion';

  @override
  String get romFull => 'voller Umfang';

  @override
  String get positionStretched => 'gedehnt';

  @override
  String get positionContracted => 'kontrahiert';

  @override
  String get notesPill => 'Notizen';

  @override
  String notesCount(int count) {
    return 'Notizen · $count';
  }

  @override
  String get notesTitle => 'Notizen';

  @override
  String get notesEmpty => 'Noch keine Notizen zu dieser Übung.';

  @override
  String notePosition(int cycle, int week) {
    return 'Zyklus $cycle, Woche $week';
  }

  @override
  String get noteEdited => 'bearbeitet';

  @override
  String get editNote => 'Notiz bearbeiten';

  @override
  String get deleteNote => 'Notiz löschen';

  @override
  String get deleteNoteTitle => 'Diese Notiz löschen?';

  @override
  String get deleteNoteBody => 'Sie lässt sich nicht wiederherstellen.';

  @override
  String get noteHint => 'Wie es lief, eine Geräteeinstellung zum Merken …';

  @override
  String get alternativesPill => 'Alternativen';

  @override
  String get alternativesTitle => 'Übung tauschen';

  @override
  String alternativesFor(String name) {
    return 'Statt $name';
  }

  @override
  String get alternativeCurrent => 'Jetzt';

  @override
  String get alternativeOriginal => 'Programm';

  @override
  String get alternativesEmpty =>
      'Der Plan hat keine Alternativen für diese Übung.';

  @override
  String get swapThisWorkout => 'Dieses Workout';

  @override
  String get swapFromNowOn => 'Ab jetzt immer';

  @override
  String get customExercise => 'Eigene Übung';

  @override
  String get inputWeight => 'Gewicht';

  @override
  String get restKindSet => 'Pause';

  @override
  String get restKindWarmup => 'Aufwärmpause';

  @override
  String get restAlertsTitle => 'Hinweise vom Pausentimer';

  @override
  String get restAlertsBody =>
      'Du bekommst eine Mitteilung, wenn deine Pause vorbei ist, auch wenn die App im Hintergrund ist.';

  @override
  String get restAlertsLater => 'Nicht jetzt';

  @override
  String get restAlertsAllow => 'Einschalten';

  @override
  String get restKindSuperset => 'Supersatz-Pause';

  @override
  String get restShorter => '−15 s';

  @override
  String get restLonger => '+15 s';

  @override
  String get restSkip => 'Überspringen';

  @override
  String get restMinimise => 'Timer verkleinern';

  @override
  String get restExpand => 'Timer zeigen';

  @override
  String get restOverTitle => 'Pause vorbei';

  @override
  String get restRunningTitle => 'Pause läuft';

  @override
  String get restRunningBody => 'Der Timer piept, wenn die Pause vorbei ist.';

  @override
  String get restOverBody => 'Zeit für den nächsten Satz.';

  @override
  String restOverBodyFor(String name) {
    return 'Nächster Satz: $name';
  }

  @override
  String get finishWorkout => 'Workout beenden';

  @override
  String get workoutFinished => 'Workout beendet';

  @override
  String get reopenWorkout => 'Wieder öffnen';

  @override
  String get workoutEdit => 'Bearbeiten';

  @override
  String get workoutEditing => 'Bearbeitung';

  @override
  String get workoutEditDone => 'Fertig';

  @override
  String get workoutTimesAction => 'Datum & Zeit';

  @override
  String get workoutTimesTitle => 'Datum und Dauer';

  @override
  String get workoutTimesHint =>
      'Die Sätze ziehen mit dem Workout um. Verlauf, Rekorde und Tipps zählen es zum neuen Datum.';

  @override
  String get workoutTimesDay => 'Tag';

  @override
  String get workoutTimesStart => 'Beginn';

  @override
  String get workoutTimesDuration => 'Dauer';

  @override
  String get workoutTimesShorter => '5 Minuten kürzer';

  @override
  String get workoutTimesLonger => '5 Minuten länger';

  @override
  String workoutTimesMinutes(int minutes) {
    return '$minutes min';
  }

  @override
  String get freeWorkout => 'Workout';

  @override
  String get columnSet => 'Satz';

  @override
  String get columnTarget => 'Ziel';

  @override
  String get columnLastTime => 'Letztes Mal';

  @override
  String get columnPlan => 'Ziel · zuletzt';

  @override
  String get columnWeight => 'kg';

  @override
  String get columnWeightText => 'Last';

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
  String get columnReps => 'Wdh.';

  @override
  String get columnSeconds => 'Sek.';

  @override
  String get columnRir => 'RIR';

  @override
  String lastTime(String date) {
    return 'Letztes Mal · $date';
  }

  @override
  String lastTimeAt(String date, int week) {
    return 'Letztes Mal · $date · Woche $week';
  }

  @override
  String get firstTime => 'Zum ersten Mal bei dieser Übung';

  @override
  String previousSet(String value) {
    return 'zuletzt $value';
  }

  @override
  String restLabel(String rest) {
    return 'Pause $rest';
  }

  @override
  String yourNote(String date) {
    return 'Deine Notiz · $date';
  }

  @override
  String get outsidePlan => 'Außerhalb des Plans';

  @override
  String get logSet => 'Satz eintragen';

  @override
  String get unlogSet => 'Satz zurücknehmen';

  @override
  String holdSeconds(int seconds) {
    return '$seconds s halten';
  }

  @override
  String get unknownExercise => 'Unbekannte Übung';

  @override
  String get extRowTitle => 'Aus anderer App importieren';

  @override
  String get extRowHint =>
      'Hevy, Strong, FitNotes, Fitbod, eine Sore-Today-CSV oder die alte SoreToday-App';

  @override
  String extPreviewTitle(String app) {
    return 'Aus $app importieren';
  }

  @override
  String extPreviewIntro(String app) {
    return 'Noch ist nichts gespeichert. Prüf, was hereinkommt, dann importiere. Die Workouts kommen ohne Programm herein, unter ihren Namen aus $app.';
  }

  @override
  String get extGroupContents => 'Was hereinkommt';

  @override
  String get extWorkouts => 'Workouts';

  @override
  String get extSets => 'Sätze';

  @override
  String get extDates => 'Zeitraum';

  @override
  String extDateRange(String from, String to) {
    return '$from – $to';
  }

  @override
  String get extMatched => 'Gefundene Übungen';

  @override
  String get extCreated => 'Neue eigene Übungen';

  @override
  String get extWalksGroup => 'Spaziergänge';

  @override
  String get extWalks => 'Spaziergänge mitnehmen';

  @override
  String extWalksHint(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Workouts der Datei sind nur Spaziergänge.',
      one: '1 Workout der Datei ist nur ein Spaziergang.',
    );
    return '$_temp0';
  }

  @override
  String get extUnitGroup => 'Gewichtseinheit';

  @override
  String get extUnitHint =>
      'Die Datei sagt nicht, in welcher Einheit ihre Gewichte sind. Wähle die, in der sie eingetragen wurden.';

  @override
  String get extUnitKg => 'kg';

  @override
  String get extUnitLb => 'lb';

  @override
  String extDistanceNote(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Sätze verlieren ihre Distanz',
      one: '1 Satz verliert seine Distanz',
    );
    return 'Diese App speichert noch keine Distanzen: $_temp0. Gewicht, Wdh. und Zeit kommen mit.';
  }

  @override
  String extSkippedNote(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Zeilen haben',
      one: '1 Zeile hat',
    );
    String _temp1 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'bleiben',
      one: 'bleibt',
    );
    return '$_temp0 kein Datum, keine Übung oder keinen Messwert und $_temp1 draußen.';
  }

  @override
  String extUnmatchedGroup(int count) {
    return 'Nicht in der Bibliothek ($count)';
  }

  @override
  String get extUnmatchedBody =>
      'Jede wird eine eigene Übung. Wenn du weißt, welche Übung es ist, wähle stattdessen diese.';

  @override
  String get extBecomesOwn => 'neue eigene Übung';

  @override
  String extPickedAs(String name) {
    return 'als $name';
  }

  @override
  String get extPick => 'Wählen';

  @override
  String get extUnpick => 'Als eigene Übung behalten';

  @override
  String extImportButton(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Workouts importieren',
      one: '1 Workout importieren',
    );
    return '$_temp0';
  }

  @override
  String extDoneBody(String app) {
    return 'Dein Verlauf aus $app ist jetzt hier.';
  }

  @override
  String get extAdded => 'Neue Workouts';

  @override
  String get extUpdated => 'Schon da, aktualisiert';

  @override
  String get extNewExercises => 'Neue Übungen';

  @override
  String get extErrorTitle => 'Diese Datei lässt sich nicht importieren';

  @override
  String extErrorMissingColumn(String app, String column) {
    return 'Das ist kein Export aus $app: Die Spalte „$column“ fehlt.';
  }

  @override
  String extErrorLooksLike(String other) {
    return 'Das sieht nach einem Export aus $other aus. Wähle stattdessen $other.';
  }

  @override
  String extErrorEmpty(String app) {
    return 'Die Datei ist leer. Exportiere deinen Verlauf noch einmal aus $app.';
  }

  @override
  String extErrorNoSets(String app) {
    return 'Keine Zeile dieses Exports aus $app ist ein Satz mit Datum, Übung und Messwert.';
  }

  @override
  String extErrorUnreadable(String app) {
    return 'Die Datei konnte nicht gelesen werden. Wähle die CSV-Datei, die du aus $app exportiert hast.';
  }

  @override
  String get extErrorAgain => 'Andere Datei wählen';

  @override
  String get extErrorClose => 'Schließen';

  @override
  String get extSaveFailed =>
      'Die Workouts konnten nicht importiert werden. Nichts wurde geändert.';

  @override
  String get shareMenu => 'Mehr';

  @override
  String get shareAction => 'Teilen';

  @override
  String get shareRoutines => 'Routinen teilen …';

  @override
  String get shareProgram => 'Programm teilen';

  @override
  String get shareImport => 'Plandatei importieren';

  @override
  String get shareChooseRoutines => 'Welche Routinen?';

  @override
  String shareChooseButton(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Routinen teilen',
      one: '1 Routine teilen',
      zero: 'Routinen wählen',
    );
    return '$_temp0';
  }

  @override
  String get shareFailed => 'Die Plandatei konnte nicht geteilt werden';

  @override
  String shareImportTitle(String name) {
    return '„$name“ importieren';
  }

  @override
  String get shareImportTitlePlain => 'Diesen Plan importieren';

  @override
  String shareRoutineCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Routinen',
      one: '1 Routine',
    );
    return '$_temp0';
  }

  @override
  String shareProgramCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Programme',
      one: '1 Programm',
    );
    return '$_temp0';
  }

  @override
  String get shareImportBody =>
      'Eine Routine oder ein Programm, das du aus dieser Datei schon hast, wird aktualisiert, der Rest kommt dazu. Sonst ändert sich nichts, und Workouts sind nicht dabei.';

  @override
  String get shareImportButton => 'Importieren';

  @override
  String shareImported(int added, int updated) {
    return 'Plan importiert: $added hinzugefügt, $updated aktualisiert';
  }

  @override
  String get shareNotAPlan => 'Das ist keine Plandatei von Sore Today';

  @override
  String get shareIsBackup =>
      'Das ist ein ganzes Backup. Stell es unter Einstellungen → Daten wieder her.';

  @override
  String get shareNewer =>
      'Dieser Plan stammt aus einer neueren Version der App. Aktualisiere zuerst die App.';

  @override
  String get shareDamaged =>
      'Die Plandatei ist beschädigt und lässt sich nicht lesen';

  @override
  String get shareReadFailed => 'Die Datei konnte nicht gelesen werden';

  @override
  String get shareCardTitle => 'Workout teilen';

  @override
  String get shareCardSquare => 'Quadrat';

  @override
  String get shareCardStory => 'Story';

  @override
  String get shareCardLight => 'Hell';

  @override
  String get shareCardDark => 'Dunkel';

  @override
  String get shareCardHideWeights => 'Gewichte ausblenden';

  @override
  String get shareCardHideBodyWeight => 'Körpergewicht ausblenden';

  @override
  String get shareCardFailed => 'Das Bild konnte nicht geteilt werden';

  @override
  String shareCardBodyWeight(String weight) {
    return 'Körpergewicht $weight';
  }

  @override
  String shareCardSets(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Sätze',
      one: '1 Satz',
    );
    return '$_temp0';
  }

  @override
  String shareCardMore(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '+$count weitere Übungen',
      one: '+1 weitere Übung',
    );
    return '$_temp0';
  }

  @override
  String get shareCardImageLabel => 'Workout-Bild';

  @override
  String get gymSettingsGroup => 'Gym';

  @override
  String get gymSettingsTitle => 'Gyms und Ausstattung';

  @override
  String get gymSettingsNone =>
      'Kein Gym gesetzt: Alle Übungen werden angeboten';

  @override
  String gymEquipmentCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Geräte',
      one: '1 Gerät',
      zero: 'Nur Körpergewicht',
    );
    return '$_temp0';
  }

  @override
  String get gymListTitle => 'Gyms';

  @override
  String get gymListIntro =>
      'Hak ab, was dein Gym hat. Übungen, für die etwas fehlt, werden dir nicht angeboten.';

  @override
  String get gymListEmptyTitle => 'Noch kein Gym';

  @override
  String get gymListEmptyBody =>
      'Füge den Ort hinzu, an dem du trainierst, und hak seine Ausstattung ab.';

  @override
  String get gymAdd => 'Gym hinzufügen';

  @override
  String get gymActive => 'Hier trainierst du';

  @override
  String gymSetActive(String name) {
    return 'Trainieren in: $name';
  }

  @override
  String get gymNone => 'Kein Gym';

  @override
  String get gymNoneHint => 'Alle Übungen werden angeboten';

  @override
  String get gymNew => 'Neues Gym';

  @override
  String get gymEdit => 'Gym bearbeiten';

  @override
  String get gymName => 'Name';

  @override
  String get gymNameHint => 'Zuhause, Fitnessstudio …';

  @override
  String get gymDefaultName => 'Mein Gym';

  @override
  String get gymPresets => 'Starten mit';

  @override
  String get gymPresetCommercial => 'Großes Gym';

  @override
  String get gymPresetCommercialHint => 'Alles';

  @override
  String get gymPresetHome => 'Home-Gym';

  @override
  String get gymPresetHomeHint => 'Kurzhanteln und eine Bank';

  @override
  String get gymPresetBodyweight => 'Körpergewicht';

  @override
  String get gymPresetBodyweightHint => 'Keine Geräte';

  @override
  String get gymEquipment => 'Ausstattung';

  @override
  String gymSelectedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count gewählt',
      one: '$count gewählt',
      zero: 'Nichts gewählt',
    );
    return '$_temp0';
  }

  @override
  String get gymSummaryEmpty =>
      'Noch nichts gewählt, darum passen nur Übungen mit Körpergewicht. Hak unten ab, was dieses Gym hat.';

  @override
  String gymSummaryShowAll(int count) {
    return 'Alle $count zeigen';
  }

  @override
  String get gymSummaryShowLess => 'Weniger zeigen';

  @override
  String gymSummaryMore(int count) {
    return '+$count weitere';
  }

  @override
  String get gymGroupFreeWeights => 'Freie Gewichte';

  @override
  String get gymGroupMachines => 'Maschinen und Kabelzüge';

  @override
  String get gymGroupBodyweight => 'Körpergewicht';

  @override
  String get gymGroupAccessories => 'Zubehör';

  @override
  String gymGroupCount(int selected, int total) {
    return '$selected von $total';
  }

  @override
  String get gymSelectAll => 'Alle wählen';

  @override
  String get gymSelectNone => 'Leeren';

  @override
  String get gymCategoryFreeWeights => 'Freie Gewichte';

  @override
  String get gymCategoryBenchesRacks => 'Bänke und Racks';

  @override
  String get gymCategoryCable => 'Kabelzüge';

  @override
  String get gymCategoryMachines => 'Maschinen';

  @override
  String get gymCategoryBandsSuspension => 'Bänder und Schlingen';

  @override
  String get gymCategoryCardio => 'Cardio';

  @override
  String get gymCategoryAccessories => 'Zubehör';

  @override
  String get gymPresetHotel => 'Hotel';

  @override
  String get gymPresetHotelHint => 'Leichte Kurzhanteln und Cardio';

  @override
  String get gymPresetOutdoors => 'Draußen';

  @override
  String get gymPresetOutdoorsHint => 'Stangen im Park';

  @override
  String get gymSearchHint => 'Ausstattung suchen';

  @override
  String gymSearchNone(String query) {
    return 'Keine Ausstattung passt zu „$query“.';
  }

  @override
  String get gymWeights => 'Gewichte';

  @override
  String get gymWeightsHint =>
      'Welche Gewichte dieses Gym hat, damit Vorschläge darauf gerundet werden.';

  @override
  String get gymWeightDumbbells => 'Kurzhanteln';

  @override
  String get gymWeightKettlebells => 'Kettlebells';

  @override
  String get gymWeightPlates => 'Stange und Scheiben';

  @override
  String get gymWeightStack => 'Gewichtsblöcke';

  @override
  String get gymWeightsUsual => 'Übliche Gewichte';

  @override
  String gymWeightsSummary(int count, String from, String to) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Gewichte',
      one: '1 Gewicht',
    );
    return '$_temp0 · $from–$to';
  }

  @override
  String get gymWeightsPick => 'Tippe auf die Gewichte, die dieses Gym hat.';

  @override
  String get gymWeightsUseUsual => 'Übliche Gewichte nutzen';

  @override
  String get gymWeightsDone => 'Fertig';

  @override
  String get gymPlatesFromSettings => 'Wie in den Einstellungen';

  @override
  String get gymPlatesOwn => 'Dieses Gym hat eigene Stangen und Scheiben';

  @override
  String get gymPlatesOwnHint =>
      'Sonst gelten Stangen und Scheiben aus den Einstellungen.';

  @override
  String get gymPlatesBar => 'Stange';

  @override
  String get gymPlatesSizes => 'Scheiben';

  @override
  String get gymStackFrom => 'Leichtestes';

  @override
  String get gymStackTo => 'Schwerstes';

  @override
  String get gymStackStep => 'Schritt';

  @override
  String gymStackSummary(String from, String to, String step) {
    return '$from–$to, in Schritten von $step';
  }

  @override
  String get gymChipNone => 'Kein Gym';

  @override
  String gymChipLabel(String name) {
    return 'Du trainierst in: $name. Gym wechseln';
  }

  @override
  String get gymSwitchTitle => 'Wo trainierst du?';

  @override
  String get gymManage => 'Gyms verwalten';

  @override
  String get gymNote => 'Notiz';

  @override
  String get gymNoteHint => 'Öffnungszeiten, was fehlt …';

  @override
  String get gymMore => 'Mehr';

  @override
  String get gymDuplicate => 'Duplizieren';

  @override
  String gymCopyName(String name) {
    return '$name (Kopie)';
  }

  @override
  String get gymDelete => 'Gym löschen';

  @override
  String gymDeleteTitle(String name) {
    return '$name löschen?';
  }

  @override
  String get gymDeleteBody =>
      'Deine Workouts bleiben. Nur das Gym und seine Ausstattungsliste verschwinden.';

  @override
  String gymFilterOn(String name) {
    return 'Nur, was hier geht: $name';
  }

  @override
  String gymFilterHidden(int count, String name) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count weitere gehen hier nicht: $name',
      one: '1 weitere geht hier nicht: $name',
    );
    return '$_temp0';
  }

  @override
  String get gymFilterShowAll => 'Alle Übungen zeigen';

  @override
  String gymMissing(String name, String equipment) {
    return 'Fehlt in $name: $equipment.';
  }

  @override
  String gymSuggested(String name) {
    return 'Hier möglich: $name';
  }

  @override
  String get gymSuggestedAny => 'Gleicher Muskel';

  @override
  String get gymSuggestedNone => 'Für diesen Muskel ist hier nichts möglich.';

  @override
  String get gymChooseFromLibrary => 'Aus der Bibliothek wählen';

  @override
  String get gymTrainedBefore => 'Trainiert';

  @override
  String get recTitle => 'Erholung';

  @override
  String get recAllFresh => 'Alles ist erholt';

  @override
  String get recAllFreshBody =>
      'Trainiere, und die Karte zeigt, was Ruhe braucht.';

  @override
  String get recFront => 'Vorne';

  @override
  String get recBack => 'Hinten';

  @override
  String get recLegendTired => 'Müde';

  @override
  String get recLegendFresh => 'Erholt';

  @override
  String get recFresh => 'Erholt';

  @override
  String recReadyIn(String time) {
    return 'erholt in $time';
  }

  @override
  String recDaysHours(int days, int hours) {
    return '$days T. $hours h';
  }

  @override
  String recDays(int days) {
    return '$days T.';
  }

  @override
  String recHours(int hours) {
    return '$hours h';
  }

  @override
  String get recUnderHour => 'unter 1 h';

  @override
  String recPercent(int percent) {
    return '$percent %';
  }

  @override
  String get recReady => 'Bereit fürs Training';

  @override
  String get recResting => 'Braucht Ruhe';

  @override
  String recCardFresh(String muscles) {
    return 'Erholt: $muscles';
  }

  @override
  String recCardTired(String muscles) {
    return 'Noch müde: $muscles';
  }

  @override
  String get recOpenMap => 'Erholungskarte';

  @override
  String get recGenerate => 'Workout generieren';

  @override
  String get recGenerateHint => 'Aus dem, was erholt ist und was dein Gym hat';

  @override
  String get recHowTitle => 'So wird das geschätzt';

  @override
  String get recHowBody =>
      'Harte Sätze ermüden den Zielmuskel einer Übung ganz und die Hilfsmuskeln teilweise. Kleine Muskeln erholen sich in etwa zwei Tagen, große in bis zu vier.';

  @override
  String get genGym => 'Gym';

  @override
  String get genGymNone => 'Kein Gym: alle Übungen';

  @override
  String get genManageGyms => 'Gyms verwalten';

  @override
  String get genMinutes => 'Zeit';

  @override
  String get genFocusAuto => 'Auto';

  @override
  String get genFocusFullBody => 'Ganzkörper';

  @override
  String get genFocusUpper => 'Oberkörper';

  @override
  String get genFocusLower => 'Unterkörper';

  @override
  String get genFocusPush => 'Push';

  @override
  String get genFocusPull => 'Pull';

  @override
  String get genFocusLegs => 'Beine';

  @override
  String get genRirHint =>
      'Arbeitssätze sagen, wie viele Wdh. in Reserve bleiben sollen';

  @override
  String genAutoPicked(String focus) {
    return 'Auto wählt $focus: heute am besten erholt';
  }

  @override
  String genSets(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Sätze',
      one: '1 Satz',
    );
    return '$_temp0';
  }

  @override
  String genAbout(int minutes) {
    return 'etwa $minutes min';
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
      other: '$count Aufwärmsätze',
      one: '1 Aufwärmsatz',
    );
    return '$_temp0';
  }

  @override
  String get genReplace => 'Ersetzen';

  @override
  String get genRemove => 'Entfernen';

  @override
  String genReplaceTitle(String name) {
    return '$name ersetzen';
  }

  @override
  String get genShuffle => 'Mischen';

  @override
  String get genStart => 'Workout starten';

  @override
  String get genStartFailed => 'Das Workout konnte nicht gestartet werden';

  @override
  String get genEmptyTitle => 'Nichts zur Auswahl';

  @override
  String get genEmptyBody =>
      'Dieses Gym hat für diesen Fokus keine Ausstattung. Versuch ein anderes Gym oder einen anderen Fokus.';

  @override
  String genWorkoutName(String focus) {
    return '$focus · generiert';
  }

  @override
  String get settingsGroupAppearance => 'Darstellung';

  @override
  String get settingsGroupUnits => 'Einheiten';

  @override
  String get settingsGroupTimer => 'Pausentimer';

  @override
  String get settingsGroupWorkout => 'Workout';

  @override
  String get settingsGroupPlates => 'Scheibenrechner';

  @override
  String get settingsGroupProgram => 'Programm';

  @override
  String get settingsGroupData => 'Daten';

  @override
  String get settingsGroupAccount => 'Konto';

  @override
  String get settingsGroupAbout => 'Info';

  @override
  String get settingsTheme => 'Design';

  @override
  String get settingsThemeSystem => 'System';

  @override
  String get settingsThemeLight => 'Hell';

  @override
  String get settingsThemeDark => 'Dunkel';

  @override
  String get settingsWeightUnit => 'Gewichtseinheit';

  @override
  String get settingsUnitKg => 'Kilogramm';

  @override
  String get settingsUnitLb => 'Pfund (lb)';

  @override
  String get settingsUnitHint =>
      'Gewichte werden immer in Kilogramm gespeichert und für die Anzeige umgerechnet, ein Wechsel ändert also nie deine Einträge.';

  @override
  String get settingsTimerEnabled => 'Pausentimer';

  @override
  String get settingsTimerEnabledOn =>
      'Startet von selbst, wenn du einen Satz einträgst.';

  @override
  String get settingsTimerEnabledOff => 'Aus. Er startet nie von selbst.';

  @override
  String get settingsTimerStyle => 'Aussehen';

  @override
  String get settingsTimerStyleNormal => 'Karte';

  @override
  String get settingsTimerStyleMini => 'Mini';

  @override
  String get settingsTimerStyleAutomatic => 'Auto';

  @override
  String get settingsTimerStyleNormalHint =>
      'Eine volle Karte unten am Bildschirm.';

  @override
  String get settingsTimerStyleMiniHint => 'Ein kleiner Kreis in der Ecke.';

  @override
  String get settingsTimerStyleAutomaticHint =>
      'Eine Karte, die nach 15 Sekunden zum Kreis schrumpft.';

  @override
  String get settingsTimerBeep => 'Ton';

  @override
  String get settingsTimerBeepOff => 'Aus';

  @override
  String get settingsTimerBeepEnd => 'Ende';

  @override
  String get settingsTimerBeepLast5 => '5 s';

  @override
  String get settingsTimerBeepLast10 => '10 s';

  @override
  String get settingsTimerBeepOffHint => 'Kein Ton.';

  @override
  String get settingsTimerBeepEndHint =>
      'Ein Piepton, wenn die Pause vorbei ist.';

  @override
  String get settingsTimerBeepLast5Hint =>
      'Piept in den letzten 5 Sekunden und am Ende. Bei gesperrtem Handy ertönt nur der Ton am Ende.';

  @override
  String get settingsTimerBeepLast10Hint =>
      'Piept in den letzten 10 Sekunden und am Ende. Bei gesperrtem Handy ertönt nur der Ton am Ende.';

  @override
  String get settingsTimerLockedSilent => 'Mitteilungen erlauben';

  @override
  String get settingsTimerLockedSilentHint =>
      'Mitteilungen sind aus. Eine Pause, die bei gesperrtem Handy oder mit der App im Hintergrund endet, macht darum keinen Ton.';

  @override
  String get settingsTimerLowersAudio => 'Anderen Ton leiser stellen';

  @override
  String get settingsTimerLowersAudioHint =>
      'Stellt Musik oder Podcasts leiser, während der Timer piept.';

  @override
  String get settingsTimerVibration => 'Vibration';

  @override
  String get settingsTimerVibrationHint =>
      'Vibriert, wenn die Pause vorbei ist.';

  @override
  String get settingsExtraSets => 'Zusatzsätze';

  @override
  String get settingsExtraSetsHint =>
      'Arbeitssätze während eines Workouts hinzufügen oder entfernen.';

  @override
  String get settingsProgressTips => 'Tipps zur Steigerung';

  @override
  String get settingsProgressTipsHint =>
      'Vorschläge für Gewicht und Wdh. bei Aufwärm- und Arbeitssätzen.';

  @override
  String get settingsPlatesCalculator => 'Scheibenrechner';

  @override
  String get settingsPlatesCalculatorHint =>
      'Zeigt, welche Scheiben auf jede Seite kommen.';

  @override
  String get settingsPlatesConfig => 'Stangen und Scheiben';

  @override
  String settingsPlatesSummary(String bar, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Scheiben',
      one: '1 Scheibe',
    );
    return 'Stange $bar · $_temp0';
  }

  @override
  String settingsPlatesUnitHint(String unit) {
    return 'Hier ist alles in $unit. Die Einheit änderst du in den Einstellungen.';
  }

  @override
  String get settingsPlatesGroupBars => 'Stangen';

  @override
  String get settingsPlatesBarbell => 'Langhantel';

  @override
  String get settingsPlatesDumbbell => 'Kurzhantelgriff';

  @override
  String get settingsPlatesDumbbellHint =>
      'Der leere Griff einer ladbaren Kurzhantel.';

  @override
  String get settingsPlatesOtherBar => 'Andere Stange';

  @override
  String get settingsPlatesOtherBarHint =>
      'Eine SZ-Stange oder eine kurze Stange.';

  @override
  String get settingsPlatesGroupPlates => 'Scheiben';

  @override
  String get settingsPlatesListHint =>
      'Jede Scheibengröße, die du laden kannst. Tippe auf eine, um sie zu entfernen.';

  @override
  String get settingsPlatesAdd => 'Hinzufügen';

  @override
  String get settingsPlatesAddHint => 'Neue Scheibe';

  @override
  String get settingsPlatesInvalid => 'Gib ein Gewicht über null ein.';

  @override
  String get settingsPlatesDuplicate => 'Diese Scheibe ist schon in der Liste.';

  @override
  String settingsPlatesRemove(String plate) {
    return '$plate entfernen';
  }

  @override
  String get settingsPlatesRestore => 'Standard wiederherstellen';

  @override
  String get settingsShowSchedule => 'Wochenübersicht';

  @override
  String get settingsShowScheduleHint =>
      'Zeigt den Kalender der Trainings- und Ruhetage mit den Tagen einer Woche.';

  @override
  String get settingsDataExport => 'Backup exportieren';

  @override
  String get settingsDataExportHint =>
      'Programme, Übungen, Workouts, Notizen, Einstellungen und Gesundheitsdaten in einer Datei.';

  @override
  String get settingsAutoBackup => 'Automatisches Backup';

  @override
  String settingsAutoBackupOffHint(String store) {
    return 'Aus. Nach jeder Übung und jedem Workout, das du beendest, eine Backup-Datei in einem Ordner deiner Wahl aktualisieren. Sie enthält keine Gesundheitsdaten, keinen Puls und keine Workouts aus $store; „Backup exportieren“ enthält sie.';
  }

  @override
  String settingsAutoBackupOnHint(String folder, String store) {
    return 'An. Nach jeder Übung und jedem Workout, das du beendest, wird die Backup-Datei in $folder aktualisiert. Sie enthält keine Gesundheitsdaten, keinen Puls und keine Workouts aus $store.';
  }

  @override
  String settingsAutoBackupLastSaved(String folder, String store, String when) {
    return 'An. Nach jeder Übung und jedem Workout, das du beendest, wird die Backup-Datei in $folder aktualisiert. Sie enthält keine Gesundheitsdaten, keinen Puls und keine Workouts aus $store. Zuletzt: $when.';
  }

  @override
  String settingsAutoBackupFolderLost(String folder) {
    return '$folder ist nicht mehr erreichbar. Tippe, um den Ordner neu zu wählen.';
  }

  @override
  String settingsAutoBackupFailed(String folder) {
    return 'Das letzte Backup in $folder wurde nicht gespeichert. Tippe, um es erneut zu versuchen.';
  }

  @override
  String get settingsAutoBackupSomeFolder => 'dein Ordner';

  @override
  String get settingsAutoBackupNow => 'Jetzt sichern';

  @override
  String get settingsAutoBackupChangeFolder => 'Anderen Ordner wählen';

  @override
  String get settingsAutoBackupTurnOff => 'Ausschalten';

  @override
  String settingsAutoBackupTurnedOn(String folder) {
    return 'Speicherort für Backups: $folder';
  }

  @override
  String settingsAutoBackupSaved(String folder) {
    return 'Backup gespeichert: $folder';
  }

  @override
  String settingsAutoBackupNotSaved(String folder) {
    return 'Backup nicht gespeichert: $folder';
  }

  @override
  String get settingsAutoBackupNoFolder =>
      'Dieser Ordner ließ sich nicht öffnen';

  @override
  String get settingsAutoBackupTurnedOff =>
      'Automatisches Backup ausgeschaltet';

  @override
  String get settingsDataExportCsv => 'CSV exportieren';

  @override
  String get settingsDataExportCsvHint =>
      'Workouts, Körpergewicht, Maße und Wellnesstage als Tabellendateien.';

  @override
  String get settingsDataExportCsvEmpty => 'Noch nichts zu exportieren';

  @override
  String get settingsDataImport => 'Aus Datei importieren';

  @override
  String get settingsDataImportHint =>
      'Ein Backup von Sore Today oder ein Export aus der alten SoreToday-App.';

  @override
  String get settingsDataDeleteHistory => 'Trainingsverlauf löschen';

  @override
  String get settingsDataDeleteHistoryHint =>
      'Entfernt jedes Workout und jeden eingetragenen Satz.';

  @override
  String get settingsDataDeleteEverything => 'Alles löschen';

  @override
  String get settingsDataDeleteEverythingHint =>
      'Entfernt deine Pläne, Workouts, Körpergewicht, Maße und Wellnessdaten. Die Einstellungen bleiben.';

  @override
  String get settingsDataExportFailed =>
      'Deine Daten konnten nicht exportiert werden';

  @override
  String get settingsDataImportNotRecognised =>
      'Diese Datei ist weder ein Backup von Sore Today noch ein SoreToday-Export';

  @override
  String get settingsDataImportNewer =>
      'Dieses Backup stammt aus einer neueren Version der App. Aktualisiere die App und versuch es noch einmal.';

  @override
  String get settingsDataImportDamaged =>
      'Dieses Backup ist beschädigt und lässt sich nicht lesen. Nichts wurde geändert.';

  @override
  String get settingsDataImportFailed =>
      'Die Datei konnte nicht importiert werden. Nichts wurde geändert.';

  @override
  String get settingsDataImportDoneTitle => 'Import fertig';

  @override
  String get settingsDataImportBackupBody =>
      'Das Backup wurde zu dem hinzugefügt, was schon da ist; was in beiden war, entspricht jetzt dem Backup.';

  @override
  String settingsDataImportLegacyBody(String program) {
    return '$program ist jetzt das Programm, dem du folgst.';
  }

  @override
  String get settingsDataResultPrograms => 'Programme';

  @override
  String get settingsDataResultExercises => 'Übungen';

  @override
  String get settingsDataResultWorkouts => 'Workouts';

  @override
  String get settingsDataResultSets => 'Sätze';

  @override
  String get settingsDataResultNotes => 'Notizen';

  @override
  String get settingsDataResultSettings => 'Übernommene Einstellungen';

  @override
  String settingsDataWarnings(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Punkte zu prüfen',
      one: '1 Punkt zu prüfen',
    );
    return '$_temp0';
  }

  @override
  String get settingsDataDone => 'Fertig';

  @override
  String get settingsDataHistoryDeleted => 'Trainingsverlauf gelöscht';

  @override
  String get settingsDataEverythingDeleted => 'Alle Daten gelöscht';

  @override
  String get settingsDataDeleteFailed =>
      'Löschen nicht möglich. Nichts wurde geändert.';

  @override
  String get settingsDataDeleteHistoryTitle => 'Trainingsverlauf löschen?';

  @override
  String get settingsDataDeleteHistoryBody =>
      'Jedes Workout und jeder eingetragene Satz ist dann endgültig weg. Deine Programme, Übungen, Notizen und Einstellungen bleiben.';

  @override
  String get settingsDataDeleteEverythingTitle => 'Alles löschen?';

  @override
  String get settingsDataDeleteEverythingBody =>
      'Programme, Routinen, Übungen, Workouts, Notizen, Gyms, Körpergewicht, Maße, Fortschrittsfotos und Wellnessdaten sind dann endgültig weg. Nur deine Einstellungen bleiben. Exportiere vorher ein Backup, wenn du sie vielleicht zurückhaben willst; Fotos sind nicht darin.';

  @override
  String get settingsDataConfirmWord => 'LÖSCHEN';

  @override
  String settingsDataConfirmPrompt(String word) {
    return 'Gib zur Bestätigung $word ein';
  }

  @override
  String get settingsDataConfirmCancel => 'Abbrechen';

  @override
  String get settingsDataConfirmDelete => 'Endgültig löschen';

  @override
  String get settingsAccountTitle => 'Anmeldung und Sync';

  @override
  String get settingsAccountBody =>
      'Melde dich an, damit dein Training sicher und auf jedem Gerät gleich ist. Ohne Konto bleibt alles auf diesem Handy.';

  @override
  String get settingsAccountApple => 'Mit Apple anmelden';

  @override
  String get settingsAccountGoogle => 'Mit Google anmelden';

  @override
  String get settingsAccountEmail => 'Mit E-Mail anmelden';

  @override
  String get accountTermsNote =>
      'Mit der Anmeldung stimmst du den Nutzungsbedingungen zu. In der Datenschutzerklärung steht, was gespeichert wird und wie du es löschst.';

  @override
  String accountTermsNoteOther(String name) {
    return 'Mit der Anmeldung stimmst du den Nutzungsbedingungen zu. $name wird von jemand anderem betrieben, frag also dort, wie mit deinen Daten umgegangen wird.';
  }

  @override
  String get accountSignedIn => 'Angemeldet';

  @override
  String get accountSyncNow => 'Jetzt synchronisieren';

  @override
  String get accountSyncing => 'Sync läuft …';

  @override
  String accountLastSynced(String time) {
    return 'Letzter Sync: $time';
  }

  @override
  String get accountNeverSynced => 'Noch nicht synchronisiert';

  @override
  String get accountSyncOffline =>
      'Keine Verbindung. Änderungen warten auf diesem Handy und werden später hochgeladen.';

  @override
  String get accountSyncSignedOut =>
      'Die Sitzung ist abgelaufen. Melde dich wieder an, um weiter zu synchronisieren.';

  @override
  String get accountSyncServer =>
      'Der Server hat die Änderungen nicht angenommen. Sie bleiben auf diesem Handy; versuch es später noch einmal.';

  @override
  String get accountSignOut => 'Abmelden';

  @override
  String get accountSignOutTitle => 'Abmelden?';

  @override
  String get accountSignOutBody =>
      'Deine Daten bleiben auf diesem Handy. Was du abgemeldet änderst, wird hochgeladen, wenn du dich wieder anmeldest.';

  @override
  String get accountDelete => 'Konto löschen';

  @override
  String get accountDeleteTitle => 'Dein Konto löschen?';

  @override
  String get accountDeleteBody =>
      'Dein Konto und alles, was damit synchronisiert wurde, wird endgültig vom Server gelöscht. Was auf diesem Handy ist, bleibt hier.';

  @override
  String get accountDeleteDone => 'Konto gelöscht';

  @override
  String get accountSignInStaysTitle =>
      'Deine Daten sind gelöscht, deine Anmeldung nicht';

  @override
  String accountSignInStaysOurs(String email) {
    return 'Alles in deinem Konto ist weg. Die Anmeldung mit deiner E-Mail-Adresse konnte nicht gelöscht werden. Schreib an $email, und wir löschen sie.';
  }

  @override
  String get accountSignInStaysOther =>
      'Alles in deinem Konto ist weg. Die Anmeldung mit deiner E-Mail-Adresse konnte nicht gelöscht werden. Bitte den Betreiber dieses Servers, sie zu löschen.';

  @override
  String get accountDeleteFailed =>
      'Das Konto konnte nicht gelöscht werden. Versuch es noch einmal, wenn du online bist.';

  @override
  String get accountEmailHint => 'E-Mail';

  @override
  String get accountEmailSend => 'Code senden';

  @override
  String accountEmailSent(String email) {
    return 'Wir haben einen Code an $email geschickt. Gib ihn hier ein oder öffne den Link aus der E-Mail auf diesem Handy.';
  }

  @override
  String get accountCodeHint => 'Code aus der E-Mail';

  @override
  String get accountCodeVerify => 'Anmelden';

  @override
  String get accountSignInWrongCode =>
      'Dieser Code hat nicht funktioniert. Prüf ihn oder fordere einen neuen an.';

  @override
  String get accountSignInOffline =>
      'Keine Verbindung. Versuch es noch einmal, wenn du online bist.';

  @override
  String get accountSignInFailed =>
      'Die Anmeldung hat nicht geklappt. Versuch es noch einmal.';

  @override
  String get accountSwitchTitle =>
      'Auf diesem Handy sind Daten eines anderen Kontos';

  @override
  String get accountSwitchBody =>
      'Das Training auf diesem Handy gehört zu dem Konto, das vorher angemeldet war, und wird nicht mit diesem vermischt. Sichere es zuerst, wenn du es behalten willst, und ersetze es dann durch die Daten dieses Kontos.';

  @override
  String get accountSwitchBackup => 'Zuerst sichern';

  @override
  String get accountSwitchReplace => 'Durch dieses Konto ersetzen';

  @override
  String get accountSwitchCancel => 'Wieder abmelden';

  @override
  String get settingsAboutVersion => 'Version';

  @override
  String settingsAboutVersionValue(String version, String build) {
    return '$version ($build)';
  }

  @override
  String get settingsAboutPrivacy => 'Datenschutzerklärung';

  @override
  String get settingsAboutTerms => 'Nutzungsbedingungen';

  @override
  String get settingsAboutSupport => 'Support';

  @override
  String get settingsAboutHealth => 'Kein Medizinprodukt';

  @override
  String get settingsAboutHealthHint =>
      'Bereitschaft, Erholung und biologisches Alter sind Schätzungen. Frag einen Arzt, bevor du mit dem Training anfängst oder wenn etwas wehtut.';

  @override
  String get settingsAboutLicences => 'Lizenzen';

  @override
  String get settingsAboutLicencesHint => 'Open-Source-Software in dieser App.';

  @override
  String get mediaPlay => 'Animation abspielen';

  @override
  String get mediaPause => 'Animation anhalten';

  @override
  String get mediaShow => 'Bewegung zeigen';

  @override
  String get mediaWrongPicture => 'Falsches Bild?';

  @override
  String get mediaPictureChoose => 'Richtige Übung wählen';

  @override
  String get mediaPictureNone => 'Kein Bild zeigen';

  @override
  String get tabToday => 'Heute';

  @override
  String get tabWorkouts => 'Workouts';

  @override
  String get quickEmpty => 'Leer';

  @override
  String get quickSmart => 'Smart';

  @override
  String get quickCardio => 'Cardio';

  @override
  String get quickEmptyCaption => 'Füll es unterwegs';

  @override
  String quickSmartCaption(String what, int minutes) {
    return '$what · $minutes min';
  }

  @override
  String get wkProgramTitle => 'Programm';

  @override
  String get wkAllPrograms => 'Alle Programme';

  @override
  String planWeek(String unit, int week) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'Zyklus',
      'other': 'Woche',
    });
    return '$_temp0 $week';
  }

  @override
  String wkWeekOf(String unit, int week, int weeks) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'Zyklus',
      'other': 'Woche',
    });
    return '$_temp0 $week von $weeks';
  }

  @override
  String wkDaysAWeek(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Tage pro Woche',
      one: '1 Tag pro Woche',
    );
    return '$_temp0';
  }

  @override
  String wkCycleDone(String unit) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'Durchlauf',
      'other': 'Zyklus',
    });
    return '$_temp0 erledigt';
  }

  @override
  String get wkDayToday => 'Heute';

  @override
  String get wkDayUpNext => 'Als Nächstes';

  @override
  String get wkOpenProgram => 'Programm öffnen';

  @override
  String get wkNoProgramTitle => 'Nach Programm trainieren';

  @override
  String get wkNoProgramBody =>
      'Ein Programm plant deine Wochen: welche Tage, welche Übungen und wie hart. „Heute“ zeigt dir dann jeden Tag.';

  @override
  String get wkRoutinesTitle => 'Meine Routinen';

  @override
  String wkSeeAll(int count) {
    return 'Alle $count ansehen';
  }

  @override
  String wkFolderLine(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Ordner · $count Routinen',
      one: 'Ordner · 1 Routine',
    );
    return '$_temp0';
  }

  @override
  String get wkNoRoutinesLine =>
      'Deine eigenen Workouts, an jedem Tag startbereit.';

  @override
  String get wkPlansTitle => 'Mit einem Plan starten';

  @override
  String get wkReadyMade => 'Fertige Pläne';

  @override
  String get wkReadyMadeSub =>
      'Programme und Routinen zum Hinzufügen und Anpassen';

  @override
  String get wkImport => 'Import';

  @override
  String get wkImportSub => 'Eine Plandatei, ein Programm oder dein Verlauf';

  @override
  String get wkNewProgramSub => 'Deine eigenen Wochen und Tage, von Grund auf';

  @override
  String get wkImportPlanFile => 'Eine Plandatei';

  @override
  String get wkImportPlanFileSub =>
      'Routinen oder ein Programm, das jemand geteilt hat';

  @override
  String get wkImportProgram => 'Ein Programm oder ein SoreToday-Export';

  @override
  String get wkImportProgramSub =>
      'Eine Programmdatei oder alles aus der alten App';

  @override
  String get wkImportHistory => 'Verlauf aus einer anderen App';

  @override
  String get wkImportHistorySub => 'Hevy, Strong, FitNotes oder Fitbod';

  @override
  String get wkSearch => 'Suchen';

  @override
  String get wkSearchHint => 'Routinen und Programme';

  @override
  String wkSearchNothing(String query) {
    return 'Nichts passt zu „$query“';
  }

  @override
  String get wkActiveProgram => 'Läuft gerade';

  @override
  String get progressEmptyTitle => 'Hier siehst du deinen Fortschritt';

  @override
  String get progressEmptyBody =>
      'Diagramme, Rekorde, Muskelvolumen und Erholung füllen sich, während du trainierst. Gewicht und Maße kannst du oben jederzeit eintragen.';

  @override
  String get progressEmptyAction => 'Erstes Workout starten';

  @override
  String gymChipToday(String name) {
    return '$name · heute';
  }

  @override
  String get gymTodayTitle => 'Wo trainierst du heute?';

  @override
  String get gymTodayYours => 'Deine Gyms';

  @override
  String get gymTodayTravelling => 'Heute unterwegs';

  @override
  String gymUsualName(String name) {
    return '$name (üblich)';
  }

  @override
  String gymMakeUsual(String name) {
    return 'Als übliches Gym festlegen: $name';
  }

  @override
  String get gymTravelHotel => 'Hotel-Gym';

  @override
  String get gymTravelOutdoors => 'Park oder draußen';

  @override
  String get gymTravelBodyweight => 'Keine Geräte';

  @override
  String smartTodayMinutes(int minutes) {
    return '~$minutes min';
  }

  @override
  String get smartTodaySetProfile => 'Setz dein Ziel, damit es besser passt';

  @override
  String get smartTodayAdjust => 'Anpassen';

  @override
  String get todayPickDay => 'Anderen Tag wählen';

  @override
  String todayPickDayTitle(String unit, int week) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'Zyklus',
      'other': 'Woche',
    });
    return '$_temp0 $week: Tag wählen';
  }

  @override
  String todayPickDayOption(String day, String status) {
    return '$day · $status';
  }

  @override
  String get todayModeProgram => 'Programm';

  @override
  String get todayModeRoutine => 'Routine';

  @override
  String get todayModeSmart => 'Smart';

  @override
  String get todayNoProgramBody =>
      'Ein Programm plant deine Wochen für dich: welche Tage, welche Übungen und wie hart. Wähle ein fertiges, oder trainiere nach deinen Routinen oder mit einem smarten Workout.';

  @override
  String get todayEmptyWorkoutHint =>
      'Ein leeres Workout beginnt ohne Übungen: Du fügst sie unterwegs hinzu.';

  @override
  String get glanceStrength => 'Kraft';

  @override
  String glanceOf(int done, int total) {
    return '$done von $total';
  }

  @override
  String glanceDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Tage',
      one: 'Tag',
    );
    return '$_temp0';
  }

  @override
  String get glanceMinutes => 'Minuten';

  @override
  String get glanceRecovery => 'Erholung';

  @override
  String get glanceFresh => 'Erholt';

  @override
  String get glanceAllReady => 'alle Muskeln bereit';

  @override
  String get glanceResting => 'noch in Erholung';

  @override
  String get tabProgress => 'Fortschritt';

  @override
  String get tabProfile => 'Profil';

  @override
  String get workoutsHistory => 'Verlauf';

  @override
  String get exLinkLibrary => 'Mit Bibliotheksübung verknüpfen';

  @override
  String get exLinkedLibrary => 'Bibliotheksübung';

  @override
  String get exUnlinkLibrary => 'Verknüpfung lösen';

  @override
  String get exLinkPickLibrary => 'Übung aus der Bibliothek wählen';

  @override
  String get exHistoryAllWorkouts => 'Alle Workouts';

  @override
  String get exHistoryOutsidePrograms => 'Ohne Programm';

  @override
  String get exHistoryAllWeeks => 'Alle Wochen';

  @override
  String get exHistoryFilterTitle => 'Workouts zeigen';

  @override
  String get exHistoryWeekTitle => 'Woche';

  @override
  String exHistoryWeek(int week) {
    return 'Woche $week';
  }

  @override
  String get libMuscleNeck => 'Hals';

  @override
  String get libMuscleFrontDelts => 'Vordere Schulter';

  @override
  String get libMuscleObliques => 'Seitlicher Bauch';

  @override
  String get libMuscleSerratus => 'Sägemuskel';

  @override
  String get libMuscleAbductors => 'Abduktoren';

  @override
  String get libMuscleHipFlexors => 'Hüftbeuger';

  @override
  String get libRegionChest => 'Brust';

  @override
  String get libRegionBack => 'Rücken';

  @override
  String get libRegionShoulders => 'Schultern';

  @override
  String get libRegionArms => 'Arme';

  @override
  String get libRegionCore => 'Rumpf';

  @override
  String get libRegionLegs => 'Beine';

  @override
  String get libRegionCardio => 'Cardio';

  @override
  String get libRegionOther => 'Andere';

  @override
  String get libEqBodyweight => 'Körpergewicht';

  @override
  String get libEqBarbell => 'Langhantel';

  @override
  String get libEqDumbbell => 'Kurzhanteln';

  @override
  String get libEqKettlebell => 'Kettlebell';

  @override
  String get libEqEzBar => 'SZ-Stange';

  @override
  String get libEqTrapBar => 'Trap-Bar';

  @override
  String get libEqCable => 'Kabelzug';

  @override
  String get libEqMachine => 'Maschine';

  @override
  String get libEqSmithMachine => 'Multipresse';

  @override
  String get libEqSledMachine => 'Beinpresse / Hackenschmidt';

  @override
  String get libEqBand => 'Widerstandsband';

  @override
  String get libEqPullUpBar => 'Klimmzugstange';

  @override
  String get libEqDipStation => 'Dip-Holme';

  @override
  String get libEqBench => 'Bank';

  @override
  String get libEqAddedWeight => 'Zusatzgewicht';

  @override
  String get libEqStabilityBall => 'Gymnastikball';

  @override
  String get libEqMedicineBall => 'Medizinball';

  @override
  String get libEqBosu => 'Bosu';

  @override
  String get libEqFoamRoller => 'Faszienrolle';

  @override
  String get libEqAbWheel => 'Bauchroller';

  @override
  String get libEqRope => 'Seil';

  @override
  String get libEqCardioMachine => 'Cardiogerät';

  @override
  String get libEqOther => 'Andere';

  @override
  String get libSourceAll => 'Alle';

  @override
  String get libSourceUsed => 'Genutzt';

  @override
  String get libSourceMine => 'Eigene';

  @override
  String get libSourceLibrary => 'Bibliothek';

  @override
  String get libFilterMuscle => 'Muskel';

  @override
  String get libFilterEquipment => 'Ausstattung';

  @override
  String get libFilterAllMuscles => 'Alle Muskeln';

  @override
  String get libFilterAnyEquipment => 'Alle Geräte';

  @override
  String get libFilterClear => 'Leeren';

  @override
  String get libNoMuscle => 'Keiner';

  @override
  String get libFieldSecondary => 'Trainiert auch';

  @override
  String get libChoose => 'Wählen';

  @override
  String get libDone => 'Fertig';

  @override
  String get libSteps => 'So geht es';

  @override
  String get libNoVideo => 'Noch kein Video';

  @override
  String get libAddVideo => 'Videolink hinzufügen';

  @override
  String get libVideoLink => 'Videolink';

  @override
  String get libVideoSheetBody =>
      'Füg einen YouTube-Link ein, dann bekommt die Übung ihre Vorschau.';

  @override
  String get libVideoHint => 'https://youtu.be/…';

  @override
  String get libVideoRemove => 'Link entfernen';

  @override
  String get libPickerTitle => 'Übung wählen';

  @override
  String get libPickerRecent => 'Zuletzt';

  @override
  String get libPickerOther => 'Andere Übungen';

  @override
  String get libPickerDetails => 'Übungsdetails';

  @override
  String libShowResults(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Übungen zeigen',
      one: '1 Übung zeigen',
      zero: 'Keine Übungen',
    );
    return '$_temp0';
  }

  @override
  String libFilterMuscleCount(int count) {
    return '$count Muskeln';
  }

  @override
  String libFilterEquipmentCount(int count) {
    return 'Ausstattung · $count';
  }

  @override
  String libStepCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Schritte',
      one: '1 Schritt',
    );
    return '$_temp0';
  }

  @override
  String libPickerCreate(String name) {
    return '„$name“ erstellen';
  }

  @override
  String get actionSave => 'Speichern';

  @override
  String get actionDelete => 'Löschen';

  @override
  String get statRecord => 'Persönlicher Rekord';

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
      other: '$count Wdh.',
      one: '1 Wdh.',
    );
    return '$_temp0';
  }

  @override
  String statWorkouts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Workouts',
      one: '1 Workout',
    );
    return '$_temp0';
  }

  @override
  String get statToday => 'Heute';

  @override
  String get statYesterday => 'Gestern';

  @override
  String statDaysAgo(int days) {
    return 'vor $days Tagen';
  }

  @override
  String statCycleWeek(int cycle, int week) {
    return 'Zyklus $cycle · Woche $week';
  }

  @override
  String get muscleChest => 'Brust';

  @override
  String get muscleBack => 'Rücken';

  @override
  String get muscleLats => 'Latissimus';

  @override
  String get muscleMidBack => 'Mittlerer Rücken';

  @override
  String get muscleLowerBack => 'Unterer Rücken';

  @override
  String get muscleTraps => 'Trapez';

  @override
  String get muscleShoulders => 'Schultern';

  @override
  String get muscleSideDelts => 'Seitliche Schulter';

  @override
  String get muscleRearDelts => 'Hintere Schulter';

  @override
  String get muscleBiceps => 'Bizeps';

  @override
  String get muscleTriceps => 'Trizeps';

  @override
  String get muscleForearms => 'Unterarme';

  @override
  String get muscleAbs => 'Bauch';

  @override
  String get muscleGlutes => 'Gesäß';

  @override
  String get muscleQuads => 'Quadrizeps';

  @override
  String get muscleHamstrings => 'Beinbeuger';

  @override
  String get muscleAdductors => 'Adduktoren';

  @override
  String get muscleCalves => 'Waden';

  @override
  String get muscleLegs => 'Beine';

  @override
  String get muscleFullBody => 'Ganzkörper';

  @override
  String get muscleCardio => 'Cardio';

  @override
  String get muscleWeakPoint => 'Schwachstelle';

  @override
  String get muscleOther => 'Andere';

  @override
  String get exSearchHint => 'Übungen suchen';

  @override
  String get exFilterUsed => 'Von mir genutzt';

  @override
  String get exGroupAlphabet => 'A–Z';

  @override
  String get exGroupMuscle => 'Muskel';

  @override
  String exCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Übungen',
      one: '1 Übung',
    );
    return '$_temp0';
  }

  @override
  String get exNeverDone => 'Noch nicht gemacht';

  @override
  String get exOwn => 'Eigene';

  @override
  String get exArchived => 'Gelöscht';

  @override
  String get exAdd => 'Neue Übung';

  @override
  String get exEdit => 'Übung bearbeiten';

  @override
  String get exDelete => 'Übung löschen';

  @override
  String get exFieldName => 'Name';

  @override
  String get exFieldNameHint => 'z. B. Y-Heben am Kabelzug';

  @override
  String get exFieldMuscle => 'Muskelgruppe';

  @override
  String get exFieldPhoto => 'Foto';

  @override
  String get exPhotoChange => 'Ändern';

  @override
  String get exPhotoRemove => 'Entfernen';

  @override
  String get exPhotoNotSaved =>
      'Die Übung ist gespeichert, aber ihr Foto nicht. Füg das Foto noch einmal hinzu.';

  @override
  String get exPhotoShow => 'Foto zeigen';

  @override
  String get exPhotoPrivacy =>
      'Bleibt auf diesem Handy. Es wird nicht synchronisiert und kommt nicht in Backups und Exporte dieser App.';

  @override
  String get exFieldVideo => 'Videolink';

  @override
  String get exFieldVideoHint => 'YouTube-Link (optional)';

  @override
  String get exFieldMeasure => 'Gemessen in';

  @override
  String get exMeasureWeight => 'Gewicht × Wdh.';

  @override
  String get exMeasureTime => 'Zeit';

  @override
  String get exMeasureText => 'Text';

  @override
  String get exMeasureWeightHelp => 'Gewicht und Wiederholungen.';

  @override
  String get exMeasureTimeHelp =>
      'Sekunden statt Wiederholungen, z. B. beim Plank.';

  @override
  String get exMeasureTextHelp =>
      'Ein Wort statt eines Gewichts, z. B. die Farbe eines Bands.';

  @override
  String get exMeasureChoice => 'Liste';

  @override
  String get exMeasureChoiceHelp =>
      'Wähle die Last jedes Satzes aus deiner eigenen Liste, z. B. Bandfarben. Wdh. bleiben Zahlen.';

  @override
  String get choiceValues => 'Werte, der Reihe nach';

  @override
  String get choiceLaterIs => 'Weiter unten in der Liste ist';

  @override
  String get choiceHarder => 'Schwerer';

  @override
  String get choiceEasier => 'Leichter';

  @override
  String get choiceAdd => 'Wert hinzufügen';

  @override
  String get choiceNewHint => 'Neuer Wert, z. B. Grün';

  @override
  String get choiceLabelHint => 'Name';

  @override
  String choiceRemove(String label) {
    return '$label entfernen';
  }

  @override
  String choiceColour(String label) {
    return 'Farbe von $label';
  }

  @override
  String get choiceNoColour => 'Keine Farbe';

  @override
  String get choiceEmpty =>
      'Füge die Werte hinzu, aus denen du wählst, der Reihe nach.';

  @override
  String get choiceUseSaved => 'Liste nutzen';

  @override
  String get choiceSave => 'Liste speichern';

  @override
  String get choiceSaveTitle => 'Diese Liste speichern';

  @override
  String get choiceSaveBody =>
      'Gespeicherte Listen lassen sich in jedem Plan nutzen. Jeder Plan behält seine eigene Kopie.';

  @override
  String get choiceSaveName => 'Name der Liste';

  @override
  String choiceSaved(String name) {
    return 'Gespeichert als $name';
  }

  @override
  String get choiceBuiltIn => 'Eingebaut';

  @override
  String get choiceYourLists => 'Deine Listen';

  @override
  String get choiceResistanceBands => 'Widerstandsbänder (Farben)';

  @override
  String get choiceAssistanceBands => 'Klimmzugbänder zur Hilfe (Farben)';

  @override
  String choiceListSummary(int count, String direction) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Werte',
      one: '$count Wert',
    );
    return '$_temp0 · $direction';
  }

  @override
  String get choiceHarderDown => 'nach unten schwerer';

  @override
  String get choiceEasierDown => 'nach unten leichter';

  @override
  String choiceDeleteSaved(String name) {
    return '$name löschen';
  }

  @override
  String get choicePick => 'Wert wählen';

  @override
  String get choiceNoList =>
      'Diese Übung hat noch keine Liste. Füge die Werte im Plan hinzu.';

  @override
  String get choiceClear => 'Leeren';

  @override
  String choiceTip(int reps, String from, String value) {
    return 'Letztes Mal $reps Wdh. mit $from: Versuch $value';
  }

  @override
  String get choiceRecordHardest => 'Schwerster Wert';

  @override
  String get choiceRecordMostReps => 'Meiste Wdh. je Wert';

  @override
  String get choiceProgressHint =>
      'Schwerster Wert jedes Workouts; höher ist schwerer.';

  @override
  String choiceRepsAt(int reps) {
    return '$reps Wdh.';
  }

  @override
  String get exNameRequired => 'Gib der Übung einen Namen';

  @override
  String get exVideoInvalid => 'Das sieht nicht nach einem Link aus';

  @override
  String exDeleteTitle(String name) {
    return '$name löschen?';
  }

  @override
  String get exDeleteBody =>
      'Sie verschwindet aus der Übungsliste. Workouts, in denen du sie trainiert hast, bleiben, wie sie sind.';

  @override
  String get exEmptyTitle => 'Noch keine Übungen';

  @override
  String get exEmptyBody =>
      'Importiere ein Programm oder füge eine eigene Übung hinzu.';

  @override
  String get exNoMatchTitle => 'Nichts gefunden';

  @override
  String get exNoMatchBody =>
      'Versuch einen anderen Namen oder leere die Filter.';

  @override
  String get exClearFilters => 'Filter leeren';

  @override
  String get exWatchVideo => 'Video ansehen';

  @override
  String get exOpenVideo => 'Video öffnen';

  @override
  String get exCoachNote => 'Aus dem Programm';

  @override
  String get exAlternatives => 'Alternativen';

  @override
  String get exNotes => 'Meine Notizen';

  @override
  String get exAddNote => 'Notiz hinzufügen';

  @override
  String get exEditNote => 'Notiz bearbeiten';

  @override
  String get exNoteHint => 'Sitzhöhe, Griff, worauf du achtest …';

  @override
  String get exNoNotes =>
      'Halte hier Geräteeinstellungen, Griff und Hinweise fürs nächste Mal fest.';

  @override
  String get exNoteEdited => 'bearbeitet';

  @override
  String get exDeleteNote => 'Notiz löschen';

  @override
  String exShowAllNotes(int count) {
    return 'Alle zeigen ($count)';
  }

  @override
  String get exShowLess => 'Weniger zeigen';

  @override
  String get exRecords => 'Rekorde';

  @override
  String get exRecordWeight => 'Schwerstes';

  @override
  String get exRecordOneRm => 'Gesch. 1RM';

  @override
  String get exRecordReps => 'Meiste Wdh.';

  @override
  String get exRecordVolume => 'Bestes Volumen';

  @override
  String get exProgress => 'Fortschritt';

  @override
  String get exChartOneRm => 'Gesch. 1RM';

  @override
  String get exChartTopSet => 'Topsatz';

  @override
  String get exChartVolume => 'Volumen';

  @override
  String get exChartNeedsData =>
      'Trainiere sie noch einmal, dann erscheint hier ein Trend.';

  @override
  String get exChartNoData => 'Noch keine Gewichte eingetragen.';

  @override
  String get exHistory => 'Verlauf';

  @override
  String get exNoHistoryTitle => 'Noch nicht trainiert';

  @override
  String get exNoHistoryBody =>
      'Sobald du diese Übung einträgst, steht hier jeder Satz.';

  @override
  String get histViewWorkouts => 'Workouts';

  @override
  String get histViewCalendar => 'Kalender';

  @override
  String get histViewProgress => 'Fortschritt';

  @override
  String get histThisWeek => 'Diese Woche';

  @override
  String get histThisMonth => 'Dieser Monat';

  @override
  String get histTotal => 'Gesamt';

  @override
  String histRecords(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Rekorde',
      one: '1 Rekord',
    );
    return '$_temp0';
  }

  @override
  String get histUnfinished => 'Nicht beendet';

  @override
  String get histEmptyTitle => 'Noch keine Workouts';

  @override
  String get histEmptyBody =>
      'Jedes beendete Workout erscheint hier, mit Sätzen, Rekorden und deinem Fortschritt über die Zeit.';

  @override
  String get histEmptyImport => 'Frühere Workouts importieren';

  @override
  String get histNoWorkoutThatDay => 'Kein Workout an diesem Tag.';

  @override
  String get histPrevMonth => 'Voriger Monat';

  @override
  String get histNextMonth => 'Nächster Monat';

  @override
  String get histTrainingDays => 'Trainingstage';

  @override
  String get histPerWeek => 'Tage pro Woche';

  @override
  String get histStreak => 'Wochenserie';

  @override
  String get histExercisesTrained => 'Übungen';

  @override
  String get histWeeklyVolume => 'Wochenvolumen';

  @override
  String get histWeeklyVolumeSub => 'Gewicht × Wdh., letzte 12 Wochen';

  @override
  String get histConsistency => 'Regelmäßigkeit';

  @override
  String get histConsistencySub => 'Trainingstage pro Woche';

  @override
  String histDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Tage',
      one: '1 Tag',
    );
    return '$_temp0';
  }

  @override
  String get histMuscleSets => 'Sätze pro Muskelgruppe';

  @override
  String get histRangeThisWeek => 'Diese Woche';

  @override
  String get histRangeLastWeek => 'Letzte Woche';

  @override
  String get histRangeFourWeeks => '4 Wochen';

  @override
  String get histMuscleFourWeeksSub =>
      'Durchschnitt pro Woche über die letzten vier Wochen';

  @override
  String get histMuscleNone => 'Keine Sätze in diesem Zeitraum.';

  @override
  String get actTitle => 'Aktivität';

  @override
  String get actWorkouts => 'Workouts';

  @override
  String get actPerWeek => 'Pro Woche';

  @override
  String get actCurrentRun => 'Aktuelle Serie';

  @override
  String get actLongestRun => 'Längste Serie';

  @override
  String actWeeks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Wochen in Folge',
      one: 'Woche in Folge',
    );
    return '$_temp0';
  }

  @override
  String get actYearEmpty => 'Keine Workouts in diesem Jahr.';

  @override
  String get actTapDay => 'Tippe auf einen Tag, um seine Workouts zu sehen.';

  @override
  String actDaySets(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Arbeitssätze',
      one: '1 Arbeitssatz',
    );
    return '$_temp0';
  }

  @override
  String get actOlderYear => 'Jahr davor';

  @override
  String get actNewerYear => 'Jahr danach';

  @override
  String get actLegendHint => 'Farbe nach Arbeitssätzen';

  @override
  String get actLegendFewer => 'Weniger';

  @override
  String get actLegendMore => 'Mehr';

  @override
  String actCardYear(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Workouts in diesem Jahr',
      one: '1 Workout in diesem Jahr',
    );
    return '$_temp0';
  }

  @override
  String actCardRun(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Wochen in Folge',
      one: '1 Woche in Folge',
      zero: 'Keine laufende Wochenserie',
    );
    return '$_temp0';
  }

  @override
  String get volTitle => 'Muskelvolumen';

  @override
  String get volRangeCustom => 'Eigener';

  @override
  String get volAveragePerWeek => 'Durchschnitt pro Woche';

  @override
  String get volMuscles => 'Muskeln';

  @override
  String get volSetsPerWeek => 'Sätze pro Woche · im Vergleich';

  @override
  String get volRangeHint =>
      'Das helle Band zeigt 10–20 Sätze pro Woche, wo viele Trainierende landen, wenn ein Muskel wachsen soll. Ein Anhaltspunkt, kein Urteil: Was zu dir passt, hängt von deinem Training ab.';

  @override
  String get volNotTrained => 'In diesem Zeitraum nicht trainiert';

  @override
  String get volHowTitle => 'So werden Sätze gezählt';

  @override
  String get volHowBody =>
      'Ein Arbeitssatz zählt als ein Satz für die Hauptmuskeln der Übung und als halber Satz für die Hilfsmuskeln. Dropsätze und andere Sätze, die den vorigen fortsetzen, zählen halb; Aufwärmsätze zählen nicht. Ein Satz bis zum Muskelversagen zählt wie jeder andere.';

  @override
  String get volLegendUnit => 'Sätze pro Woche';

  @override
  String volSourcesTotal(String sets) {
    return '$sets Sätze in diesem Zeitraum';
  }

  @override
  String get volSourcesNone =>
      'Nichts hat diesen Muskel in diesem Zeitraum trainiert.';

  @override
  String get volSourcesExercises => 'Übungen';

  @override
  String get volSourcesWorkouts => 'Workouts';

  @override
  String volSets(String sets) {
    return '$sets Sätze';
  }

  @override
  String get volCardNone => 'Diese Woche noch keine Sätze.';

  @override
  String volCardTop(String muscles) {
    return 'Diese Woche: $muscles';
  }

  @override
  String get histDuration => 'Dauer';

  @override
  String get histSetsLabel => 'Sätze';

  @override
  String get histVolume => 'Volumen';

  @override
  String get histRecordsLabel => 'Rekorde';

  @override
  String get histEditWorkout => 'Workout bearbeiten';

  @override
  String get histDeleteWorkout => 'Workout löschen';

  @override
  String get histDeleteTitle => 'Dieses Workout löschen?';

  @override
  String histDeleteBody(int sets) {
    return 'Alle darin eingetragenen Sätze ($sets) werden mitgelöscht. Das lässt sich nicht rückgängig machen.';
  }

  @override
  String get histNotFound => 'Dieses Workout gibt es nicht mehr.';

  @override
  String get histNoteThatDay => 'Notiz von diesem Tag';

  @override
  String get histWorkoutDeleted => 'Workout gelöscht';

  @override
  String get tabExercises => 'Übungen';

  @override
  String get effortRir => 'RIR';

  @override
  String get effortRpe => 'RPE';

  @override
  String rpeTarget(String rpe) {
    return 'RPE $rpe';
  }

  @override
  String get editRpeTooltip => 'Angestrebte Anstrengung (RPE)';

  @override
  String get editRpeNone => 'Kein RPE';

  @override
  String get editRpeNoneLong => 'Kein RPE-Ziel';

  @override
  String get editRpeFailure => 'RPE 10 · bis zum Muskelversagen';

  @override
  String tipDeloadBannerRpe(String rpe) {
    return 'Deload · höchstens RPE $rpe. Heute leichter.';
  }

  @override
  String get genRpe => 'RPE-Ziele';

  @override
  String get smartTitle => 'Smartes Workout';

  @override
  String get smartTodayCard => 'Was soll ich heute trainieren?';

  @override
  String get smartTodayCardBody =>
      'Ein Training für dein Gym, Ziel und deine Erholung';

  @override
  String get smartChoice => 'Heute';

  @override
  String get smartChoiceAuto => 'Empfohlen';

  @override
  String get smartChoiceMuscles => 'Muskeln wählen';

  @override
  String get smartMusclesTitle => 'Muskeln fürs Training';

  @override
  String get smartMusclesDone => 'Fertig';

  @override
  String get smartMusclesNone => 'Nichts gewählt';

  @override
  String smartMusclesMore(String names, int count) {
    return '$names +$count';
  }

  @override
  String smartWhyAuto(String day) {
    return 'Empfohlen: $day. Erholte Muskeln, für die diese Woche am meisten offen ist';
  }

  @override
  String smartWhySplit(String day) {
    return 'Dran ist: $day';
  }

  @override
  String get smartWhyMuscles => 'Die Muskeln, die du gewählt hast';

  @override
  String smartTargetShort(int percent, int sets, int target) {
    return '$percent % · $sets/$target Sätze';
  }

  @override
  String get smartTargetLegend =>
      '% erholt · Arbeitssätze diese Woche vom Wochenziel';

  @override
  String smartEstimate(int minutes, int available) {
    return 'etwa $minutes von $available min';
  }

  @override
  String get smartSupersets =>
      'Übungen sind zu Supersätzen gepaart, damit die Zeit reicht';

  @override
  String smartLoad(String weight, String unit) {
    return '$weight $unit';
  }

  @override
  String get smartLoadProgression => 'nächster Schritt';

  @override
  String get smartLoadMax => 'aus deinem besten Satz';

  @override
  String get smartLoadRelated => 'aus einer ähnlichen Übung';

  @override
  String get smartLoadStarter => 'erstes Mal, leicht beginnen';

  @override
  String smartFirstNote(String weight) {
    return 'Erstes Mal: Beginn mit etwa $weight und finde ein Gewicht, bei dem zwei Wdh. in Reserve bleiben.';
  }

  @override
  String get smartActions => 'Übungsoptionen';

  @override
  String smartSupersetTag(String group) {
    return 'Supersatz $group';
  }

  @override
  String get smartActionSets => 'Sätze ändern';

  @override
  String get smartActionUp => 'Nach oben';

  @override
  String get smartActionDown => 'Nach unten';

  @override
  String get smartActionLess => 'Seltener empfehlen';

  @override
  String get smartActionNever => 'Nicht mehr empfehlen';

  @override
  String get smartSetsTitle => 'Arbeitssätze';

  @override
  String get smartAdd => 'Übung hinzufügen';

  @override
  String get smartSaveRoutine => 'Als Routine speichern';

  @override
  String get smartSaved => 'In deinen Routinen gespeichert';

  @override
  String smartLessDone(String name) {
    return '$name kommt jetzt seltener';
  }

  @override
  String smartNeverDone(String name) {
    return '$name wird nicht mehr empfohlen';
  }

  @override
  String get smartConditioning => 'Kondition';

  @override
  String smartConditioningLine(int minutes) {
    return '$minutes min Cardio zum Schluss';
  }

  @override
  String get smartCardioWarmUp => 'Cardio zum Aufwärmen';

  @override
  String smartCardioWarmUpLine(int minutes) {
    return '$minutes min locker vor dem Krafttraining';
  }

  @override
  String get smartCardioZone2 => 'Zone-2-Block';

  @override
  String smartCardioZone2Line(int minutes) {
    return '$minutes min locker in Zone 2 zum Schluss';
  }

  @override
  String get smartCardioAdd => 'Cardio hinzufügen';

  @override
  String get smartCardioChoose => 'Cardio in diesem Workout';

  @override
  String get smartCardioAuto => 'Passend zu deinem Ziel';

  @override
  String get smartCardioAutoHint => 'Gewählt nach deinem Ziel und deiner Zeit';

  @override
  String get smartCardioWarmUpHint =>
      'Ein paar lockere Minuten vor der ersten Übung';

  @override
  String get smartCardioFinisherHint =>
      'Kurz und hart nach dem Krafttraining; bei müden Beinen schonender';

  @override
  String get smartCardioZone2Hint =>
      '15 bis 20 lockere Minuten für Ausdauer und Fettabbau';

  @override
  String get smartCardioNone => 'Kein Cardio';

  @override
  String get smartAdaptedTitle =>
      'Der heutige Programmtag, an dieses Gym angepasst';

  @override
  String smartAdaptedBody(String day, String program, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Übungen',
      one: '1 Übung',
    );
    return '$day aus $program: dieselben Muskeln und Sätze, $_temp0 getauscht gegen das, was dieses Gym hat.';
  }

  @override
  String smartAdaptedPaused(String day, String program) {
    return '$day aus $program: Dein Programm ist pausiert, darum wird der Tag als eigenes Workout trainiert.';
  }

  @override
  String smartAdaptedSwap(String from, String to) {
    return '$from → $to';
  }

  @override
  String get smartAdaptedStart => 'Angepassten Tag starten';

  @override
  String get smartProfileHint =>
      'Setz Ziel und Erfahrung für besseres Training';

  @override
  String smartGoal(String goal) {
    return 'Ziel: $goal';
  }

  @override
  String smartWorkoutName(String title) {
    return 'Smart · $title';
  }

  @override
  String get profileTitle => 'Trainingsprofil';

  @override
  String get profileGoal => 'Ziel';

  @override
  String get profileGoalLoseFat => 'Fett verlieren';

  @override
  String get profileGoalGeneralFitness => 'Allgemeine Fitness';

  @override
  String get profileGoalBuildMuscle => 'Muskeln aufbauen';

  @override
  String get profileGoalGetStronger => 'Stärker werden';

  @override
  String get profileLevel => 'Erfahrung';

  @override
  String get profileLevelBeginner => 'Anfänger';

  @override
  String get profileLevelIntermediate => 'Mittelstufe';

  @override
  String get profileLevelAdvanced => 'Fortgeschritten';

  @override
  String get profileDays => 'Tage pro Woche';

  @override
  String get profileMinutes => 'Übliche Dauer';

  @override
  String get profileSplit => 'Split';

  @override
  String get profileSplitAuto => 'Auto';

  @override
  String get profileSplitFullBody => 'Ganzkörper';

  @override
  String get profileSplitUpperLower => 'Oberkörper / Unterkörper';

  @override
  String get profileSplitPushPullLegs => 'Push / Pull / Beine';

  @override
  String profileSplitAutoHint(String split, int days) {
    return 'Auto trainiert $split bei $days Tagen pro Woche';
  }

  @override
  String get profileRir => 'Anstrengungsziele für Arbeitssätze';

  @override
  String get profileRirHint =>
      'Arbeitssätze bekommen ein RIR- (oder RPE-)Ziel. Aufwärmsätze nie.';

  @override
  String get profileVariety => 'Übungsvielfalt';

  @override
  String get profileVarietyLow => 'Gering';

  @override
  String get profileVarietyMedium => 'Mittel';

  @override
  String get profileVarietyHigh => 'Hoch';

  @override
  String get profileVarietyHint =>
      'Gering behält deine üblichen Übungen; hoch wechselt sie von Mal zu Mal';

  @override
  String get profileExercises => 'Übungsvorlieben';

  @override
  String get profileExercisesEmpty =>
      'Markiere Übungen im smarten Workout: Favorit, seltener oder nie.';

  @override
  String get profilePrefFavorite => 'Favorit';

  @override
  String get profilePrefLess => 'Seltener';

  @override
  String get profilePrefNever => 'Nie';

  @override
  String get profilePrefClear => 'Keine Vorliebe';

  @override
  String get profileSettingsGroup => 'Training';

  @override
  String profileSettingsSubtitle(String goal, int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days Tage',
      one: '1 Tag',
    );
    return '$goal · $_temp0 pro Woche';
  }

  @override
  String get settingsDistanceUnit => 'Distanzeinheit';

  @override
  String get settingsDistanceKm => 'Kilometer (km)';

  @override
  String get settingsDistanceMi => 'Meilen (mi)';

  @override
  String get settingsWeightStep => 'Schritt für Gewichtsvorschläge';

  @override
  String get settingsWeightStepUsual => 'Automatisch';

  @override
  String get settingsWeightStepHint =>
      'Vorgeschlagene Gewichte (Aufwärmen, Progression, smarte Workouts, die Watch) werden auf diesen Schritt gerundet, mit 1 kg kommt also nie 17,5 kg heraus. Automatisch nimmt die Gewichte deines Gyms, sonst deine Scheiben, sonst 2,5 kg (5 lb). Gewichte, die dein Gym auflistet, haben weiter Vorrang. Du kannst immer jedes Gewicht eingeben, und deine Einträge ändern sich nie.';

  @override
  String get settingsDistanceHint =>
      'Distanzen werden immer in Metern gespeichert. Bis du eine Einheit wählst, richtet sie sich nach deiner Gewichtseinheit.';

  @override
  String get settingsTrackEffort => 'Anstrengung erfassen (RIR/RPE)';

  @override
  String get settingsTrackEffortOn =>
      'Arbeitssätze fragen nach Wdh. in Reserve, wo der Plan ein Ziel setzt.';

  @override
  String get settingsTrackEffortOff =>
      'Keine Spalte, Ziele oder Fragen zur Anstrengung, weder hier noch auf der Watch. Die Steigerung richtet sich nach Wdh. und Gewicht. Was du früher zur Anstrengung eingetragen hast, bleibt gespeichert.';

  @override
  String get planEffortLabel => 'Anstrengung erfassen (RIR/RPE)';

  @override
  String get planEffortSetting => 'Wie in den Einstellungen';

  @override
  String get planEffortOn => 'An';

  @override
  String get planEffortOff => 'Aus';

  @override
  String get planEffortSettingOnHelp =>
      'Folgt den Einstellungen, wo das Erfassen der Anstrengung an ist.';

  @override
  String get planEffortSettingOffHelp =>
      'Folgt den Einstellungen, wo das Erfassen der Anstrengung aus ist.';

  @override
  String get planEffortOnHelp =>
      'Arbeitssätze zeigen und erfragen hier die Anstrengung, egal was die Einstellungen sagen.';

  @override
  String get planEffortOffHelp =>
      'Hier gibt es keine Ziele oder Fragen zur Anstrengung; die Steigerung richtet sich nach Wdh. und Gewicht. Schon gesetzte Ziele bleiben gespeichert.';

  @override
  String get settingsEffortScale => 'Anstrengungsskala';

  @override
  String get settingsEffortRir => 'RIR';

  @override
  String get settingsEffortRpe => 'RPE';

  @override
  String get settingsEffortHint =>
      'RIR zählt die Wdh., die in Reserve bleiben, RPE bewertet die Anstrengung bis 10: RPE ist 10 minus RIR, also ist RIR 2 gleich RPE 8. Ein Wechsel ändert nur Anzeige und Eingabe, nie deine Einträge.';

  @override
  String get columnTime => 'Zeit';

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
  String get stopwatchStart => 'Stoppuhr starten';

  @override
  String get stopwatchStop => 'Stoppuhr stoppen';

  @override
  String get inputCardio => 'Cardio';

  @override
  String get inputDistance => 'Zeit + Distanz';

  @override
  String get exMeasureDistance => 'Zeit und Distanz';

  @override
  String get exMeasureDistanceHelp =>
      'Cardio wie Laufen, Radfahren oder Rudern; Pace und Tempo werden für dich berechnet.';

  @override
  String get editCardioTimeHint => 'Zeit, z. B. 20:00';

  @override
  String editDistanceHint(String unit) {
    return 'Distanz ($unit)';
  }

  @override
  String get exRecordDistance => 'Weiteste';

  @override
  String get exRecordDuration => 'Längste Zeit';

  @override
  String get exRecordPace => 'Beste Pace';

  @override
  String get exChartDistance => 'Distanz';

  @override
  String get exChartDuration => 'Zeit';

  @override
  String get exChartPace => 'Pace';

  @override
  String get exChartNoCardio => 'Noch keine Zeit oder Distanz eingetragen.';

  @override
  String get summaryDistance => 'Distanz';

  @override
  String get summaryCardioTime => 'Cardiozeit';

  @override
  String get histDistance => 'Distanz';

  @override
  String get webToolsTitle => 'MCP und API';

  @override
  String get webToolsSubtitle =>
      'Assistenten verbinden oder API-Schlüssel erstellen, im Web';

  @override
  String get webToolsFailed =>
      'Die Webseite ließ sich nicht öffnen. Versuch es noch einmal, wenn du online bist.';

  @override
  String get cardioTitle => 'Cardio';

  @override
  String get cardioTodayTitle => 'Cardio heute';

  @override
  String get cardioWeekTitle => 'Diese Woche';

  @override
  String get cardioProgressTitle => 'Cardio-Fortschritt';

  @override
  String get cardioStartSession => 'Einheit starten';

  @override
  String get cardioOptional => 'Optional';

  @override
  String get cardioSettingsTitle => 'Cardio-Einstellungen';

  @override
  String get cardioSettingsOpen => 'Cardio-Einstellungen';

  @override
  String cardioSessionTitle(String type, String modality) {
    return '$type · $modality';
  }

  @override
  String cardioMinutes(int minutes) {
    return '$minutes min';
  }

  @override
  String get cardioModRun => 'Laufen draußen';

  @override
  String get cardioModTreadmill => 'Laufband';

  @override
  String get cardioModRowing => 'Rudergerät';

  @override
  String get cardioModBike => 'Ergometer';

  @override
  String get cardioModAirBike => 'Air Bike';

  @override
  String get cardioModElliptical => 'Crosstrainer';

  @override
  String get cardioModStairs => 'Stepper';

  @override
  String get cardioModSkiErg => 'SkiErg';

  @override
  String get cardioModJumpRope => 'Springseil';

  @override
  String get cardioModWalk => 'Gehen';

  @override
  String get cardioTypeEasy => 'Locker';

  @override
  String get cardioTypeLong => 'Lang';

  @override
  String get cardioTypeTempo => 'Tempo';

  @override
  String get cardioTypeIntervals => 'Intervalle';

  @override
  String get cardioTypeHills => 'Hügel';

  @override
  String get cardioTypeHiit => 'HIIT';

  @override
  String get cardioTypeRecoveryWalk => 'Lockerer Spaziergang';

  @override
  String get cardioTypeRunWalk => 'Laufen/Gehen';

  @override
  String get cardioSegWarmup => 'Aufwärmen';

  @override
  String get cardioSegSteady => 'Gleichmäßig';

  @override
  String get cardioSegWork => 'Intervall';

  @override
  String get cardioSegRecovery => 'Pause';

  @override
  String get cardioSegCooldown => 'Cool-down';

  @override
  String get cardioSegRun => 'Laufen';

  @override
  String get cardioSegWalk => 'Gehen';

  @override
  String cardioEffort(int effort) {
    return 'Anstrengung $effort/10';
  }

  @override
  String cardioZone(int zone) {
    return 'Zone $zone';
  }

  @override
  String cardioIncline(String incline) {
    return '$incline % Steigung';
  }

  @override
  String cardioRepeats(int count, String what) {
    return '$count × $what';
  }

  @override
  String get cardioWhyHard => 'Diese Woche steht eine harte Einheit an.';

  @override
  String get cardioWhyEasy => 'Lockeres Ausdauertraining baut deine Basis auf.';

  @override
  String get cardioWhyLegs =>
      'Deine Beine sind noch müde vom Krafttraining, darum ist heute locker und schont sie.';

  @override
  String get cardioWhyBeforeKey =>
      'Bald steht eine wichtige Aktivität an, darum ist heute locker und schont deine Beine.';

  @override
  String get cardioWhyPlanned => 'Das steht heute in deinem Plan.';

  @override
  String get cardioWhyAfterHard => 'Gestern war hart, darum ist heute locker.';

  @override
  String get cardioWhyWeekDone =>
      'Das Cardio dieser Woche ist erledigt. Das hier ist extra.';

  @override
  String get cardioWhyRunWalk => 'Der nächste Schritt in deinem Lauf-/Gehplan.';

  @override
  String get cardioPacesOwn => 'Pace aus deinen letzten Ergebnissen';

  @override
  String get cardioPacesDefault => 'Anfänger-Pace, bis du einen Lauf einträgst';

  @override
  String get cardioByEffort =>
      'Nach Anstrengung: Trag eine Einheit mit Distanz ein, um eine Pace zu bekommen';

  @override
  String cardioWeekSessions(int done, int total) {
    return '$done von $total Einheiten';
  }

  @override
  String cardioWeekMinutes(int done, int total) {
    return '$done von $total min';
  }

  @override
  String cardioWeekStreak(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Davor $count Wochen in Folge',
      one: 'Davor $count Woche in Folge',
      zero: 'Erste Woche',
    );
    return '$_temp0';
  }

  @override
  String get cardioMixHard => 'Hart';

  @override
  String get cardioMixEasy => 'Locker';

  @override
  String get cardioTrainOn => 'Trainieren mit';

  @override
  String get cardioSuggested => 'Vorgeschlagen';

  @override
  String get cardioGoal => 'Ziel';

  @override
  String get cardioGoalLoseFat => 'Fett verlieren';

  @override
  String get cardioGoalFitness => 'Allgemeine Fitness';

  @override
  String get cardioGoalMuscle => 'Muskeln aufbauen';

  @override
  String get cardioGoalStrength => 'Stärker werden';

  @override
  String get cardioFocus => 'Laufen';

  @override
  String get cardioFocusKeepFit => 'Fit bleiben';

  @override
  String get cardioFocusBeginner => 'Mit Laufen anfangen';

  @override
  String get cardioFocus5k => '5 km';

  @override
  String get cardioFocus10k => '10 km';

  @override
  String get cardioFavouriteAny => 'Egal';

  @override
  String get cardioActivitiesIDo => 'Aktivitäten, die ich mache';

  @override
  String get cardioActivitiesIDoLine =>
      'Nur diese werden vorgeschlagen und geplant. Jede andere kannst du trotzdem selbst starten.';

  @override
  String get cardioActivitiesAll => 'Alle';

  @override
  String cardioActivitiesAllBut(String name) {
    return 'Alle außer $name';
  }

  @override
  String cardioActivitiesCount(int done, int all) {
    return '$done von $all';
  }

  @override
  String get cardioSettingsRowAll => 'Alle Aktivitäten';

  @override
  String cardioSettingsRowCount(int done, int all) {
    return '$done von $all Aktivitäten';
  }

  @override
  String get cardioSave => 'Speichern';

  @override
  String cardioSegmentOf(int index, int total) {
    return 'Abschnitt $index von $total';
  }

  @override
  String cardioNextSegment(String what) {
    return 'Danach: $what';
  }

  @override
  String get cardioLastSegment => 'Letzter Abschnitt';

  @override
  String get cardioTimerStart => 'Start';

  @override
  String get cardioTimerPause => 'Pausieren';

  @override
  String get cardioTimerResume => 'Fortsetzen';

  @override
  String get cardioTimerNext => 'Weiter';

  @override
  String get cardioTimerDone => 'Alle Abschnitte erledigt';

  @override
  String cardioTimerLeft(String time) {
    return 'noch $time';
  }

  @override
  String cardioTimerGo(String distance) {
    return 'Noch $distance';
  }

  @override
  String get cardioDetails => 'Details';

  @override
  String get cardioDetailsTitle => 'Cardio-Details';

  @override
  String get cardioDetailsFor => 'Für';

  @override
  String get cardioWholeSession => 'Ganze Einheit';

  @override
  String cardioSegmentNumber(int index) {
    return 'Abschnitt $index';
  }

  @override
  String get cardioInclineField => 'Steigung %';

  @override
  String get cardioLevelField => 'Stufe';

  @override
  String get cardioCadenceField => 'Kadenz';

  @override
  String get cardioStrokeRateField => 'Schlagzahl';

  @override
  String get cardioHeartRateField => 'Ø Puls';

  @override
  String get cardioCaloriesField => 'Kalorien';

  @override
  String get cardioDetailsSaved => 'Details gespeichert';

  @override
  String get cardioStatsTime => 'Zeit pro Woche';

  @override
  String get cardioStatsDistance => 'Distanz pro Woche';

  @override
  String get cardioStatsPace => 'Pace';

  @override
  String get cardioStatsBest => 'Bestleistungen';

  @override
  String get cardioStatsLongest => 'Längste';

  @override
  String get cardioStatsFarthest => 'Weiteste';

  @override
  String get cardioStatsByModality => 'Nach Art';

  @override
  String cardioStatsSessions(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Einheiten',
      one: '$count Einheit',
    );
    return '$_temp0';
  }

  @override
  String get cardioNoHistory => 'Noch kein Cardio';

  @override
  String get cardioNoHistoryBody =>
      'Mach die heutige Einheit, dann siehst du hier deinen Fortschritt.';

  @override
  String cardioHistoryCardLine(int minutes) {
    return '$minutes min Cardio diese Woche';
  }

  @override
  String get cardioHistoryCardNone => 'Diese Woche noch kein Cardio';

  @override
  String cardioDistanceLabel(String distance) {
    return '$distance';
  }

  @override
  String get cardioHalfMarathon => 'Halbmarathon';

  @override
  String get cardioStartFailed => 'Die Einheit konnte nicht gestartet werden';

  @override
  String get cardioModSwim => 'Schwimmen';

  @override
  String get cardioModCycle => 'Radfahren draußen';

  @override
  String get cardioModHike => 'Wandern';

  @override
  String get cardioModOther => 'Andere Aktivität';

  @override
  String get cardioPacesDefaultSwim =>
      'Anfänger-Pace, bis du eine Schwimmeinheit einträgst';

  @override
  String get cardioElevationField => 'Höhenmeter (m)';

  @override
  String get cardioPoolField => 'Beckenlänge (m)';

  @override
  String get cardioLapsField => 'Bahnen';

  @override
  String get cardioStrokeField => 'Schwimmstil';

  @override
  String get cardioEffortField => 'Anstrengung (1–10)';

  @override
  String get cardioStrokeFreestyle => 'Kraul';

  @override
  String get cardioStrokeBreaststroke => 'Brust';

  @override
  String get cardioStrokeBackstroke => 'Rücken';

  @override
  String get cardioStrokeButterfly => 'Schmetterling';

  @override
  String get cardioStrokeMixed => 'Gemischt';

  @override
  String get cardioLogSession => 'Einheit eintragen';

  @override
  String get cardioLogTitle => 'Einheit eintragen';

  @override
  String get cardioLogActivity => 'Aktivität';

  @override
  String get cardioLogName => 'Was hast du gemacht?';

  @override
  String get cardioLogNameHint => 'Fußball, Tennis, Yoga, Klettern …';

  @override
  String get cardioLogTime => 'Zeit (Minuten oder 1:05:00)';

  @override
  String cardioLogDistance(String unit) {
    return 'Distanz ($unit)';
  }

  @override
  String get cardioLogToday => 'Heute';

  @override
  String get cardioLogYesterday => 'Gestern';

  @override
  String get cardioLogMissing => 'Gib ein, wie lange es gedauert hat.';

  @override
  String get cardioLogNameMissing => 'Gib der Aktivität einen Namen.';

  @override
  String cardioLogSaved(String name) {
    return '$name eingetragen';
  }

  @override
  String get cardioLogFailed =>
      'Die Einheit konnte nicht eingetragen werden. Versuch es noch einmal.';

  @override
  String get tipDeloadBannerPlain => 'Deload · heute leichter.';

  @override
  String tipIntroBanner(String rir) {
    return 'Intro-Woche · RIR $rir oder mehr. Bleib weit weg vom Muskelversagen.';
  }

  @override
  String tipIntroBannerRpe(String rpe) {
    return 'Intro-Woche · höchstens RPE $rpe. Bleib weit weg vom Muskelversagen.';
  }

  @override
  String get tipIntroBannerPlain =>
      'Intro-Woche · bleib weit weg vom Muskelversagen.';

  @override
  String get tipIntro => 'Intro-Woche, keine Steigerung';

  @override
  String rirAtLeast(String rir) {
    return 'RIR $rir+';
  }

  @override
  String rpeAtMost(String rpe) {
    return 'RPE ≤$rpe';
  }

  @override
  String get weekKindTitle => 'Wochentyp';

  @override
  String get weekKindNormal => 'Normal';

  @override
  String get weekKindIntro => 'Intro';

  @override
  String get weekKindDeload => 'Deload';

  @override
  String get weekKindNormalHelp =>
      'Trainiere nach den Anstrengungszielen des Plans. Der Fortschritt wird verfolgt.';

  @override
  String get weekKindIntroHelp =>
      'Eine leichte erste Woche. Bleib deutlich unter dem Anstrengungsziel; nichts zählt als verfehlt, und die Gewichte steigen nicht.';

  @override
  String get weekKindDeloadHelp =>
      'Eine leichtere Woche zum Erholen. Die Gewichte sinken; nichts zählt als verfehlt oder als Rückschritt.';

  @override
  String get weekKindLooksLighter =>
      'Die Ziele dieser Woche sind leichter als in der Woche davor. Ist es ein Deload?';

  @override
  String weekKindThisWeek(String unit) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'Dieser Zyklus',
      'other': 'Diese Woche',
    });
    return '$_temp0';
  }

  @override
  String get historyIntroWeekNote =>
      'In einer Intro-Woche gemacht: zählt nicht als Fortschritt.';

  @override
  String get historyDeloadWeekNote =>
      'In einer Deload-Woche gemacht: zählt nicht als Fortschritt.';

  @override
  String weeklyProgressEasy(String kind) {
    return '$kind-Woche';
  }

  @override
  String get editLoggedSet => 'Satz bearbeiten';

  @override
  String get gpsTrack => 'Mit GPS aufzeichnen';

  @override
  String get gpsTrackWhy =>
      'Misst die Distanz und zeichnet deine Route. Dein Standort wird nur gelesen, solange diese Einheit aufgezeichnet wird, und die Route bleibt auf diesem Handy.';

  @override
  String get gpsAskFailed =>
      'Für die Aufzeichnung mit GPS ist der Zugriff auf den Standort nötig.';

  @override
  String get gpsDenied =>
      'Der Zugriff auf den Standort ist für Sore Today aus. Erlaube ihn in den Einstellungen oder trag die Distanz von Hand ein.';

  @override
  String get gpsReduced =>
      '„Genauer Standort“ ist aus, die Route läge also weit daneben. Schalte ihn in den Einstellungen ein oder trag die Distanz von Hand ein.';

  @override
  String get gpsServicesOff =>
      'Die Ortungsdienste sind auf diesem Handy aus. Schalte sie in den Einstellungen ein oder trag die Distanz von Hand ein.';

  @override
  String get gpsNoBackground =>
      'Dieses Handy zeichnet die Route bei gesperrtem Bildschirm nicht auf. Lass Sore Today offen oder trag die Distanz von Hand ein.';

  @override
  String get gpsLost =>
      'GPS gestoppt: Der Zugriff auf den Standort wurde ausgeschaltet. Trag den Rest von Hand ein.';

  @override
  String get gpsOpenSettings => 'Einstellungen öffnen';

  @override
  String get gpsByHand => 'Von Hand eintragen';

  @override
  String get gpsAutoPause => 'Automatisch pausieren, wenn du stehst';

  @override
  String get gpsAutoPaused => 'Automatisch pausiert';

  @override
  String get gpsWaiting => 'Warte auf GPS …';

  @override
  String get gpsWeak => 'Schwaches GPS-Signal';

  @override
  String get gpsOk => 'GPS';

  @override
  String get gpsDistance => 'Distanz';

  @override
  String get gpsMovingTime => 'Zeit in Bewegung';

  @override
  String get gpsPace => 'Pace';

  @override
  String get gpsAvgPace => 'Ø Pace';

  @override
  String get gpsSpeed => 'Tempo';

  @override
  String get gpsAvgSpeed => 'Ø Tempo';

  @override
  String get gpsClimb => 'Anstieg';

  @override
  String gpsMeters(int meters) {
    return '$meters m';
  }

  @override
  String gpsToGo(String distance) {
    return 'noch $distance';
  }

  @override
  String get gpsNotificationTitle => 'Deine Route wird aufgezeichnet';

  @override
  String get gpsNotificationText => 'Sore Today nutzt GPS für deine Tour.';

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
    return 'Meile $number';
  }

  @override
  String get gpsRoutesTitle => 'GPS-Routen';

  @override
  String gpsRoutesHint(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Routen auf diesem Handy',
      one: '$count Route auf diesem Handy',
      zero: 'Keine Routen auf diesem Handy',
    );
    return '$_temp0. Synchronisiert werden nur Distanz, Zeit, Anstieg und Splits.';
  }

  @override
  String get gpsDeleteRoutes => 'Alle Routen löschen';

  @override
  String get gpsDeleteRoutesBody =>
      'Die Karten deiner Touren werden endgültig von diesem Handy gelöscht. Distanz, Zeit, Anstieg und Splits bleiben in deinem Verlauf.';

  @override
  String get gpsRoutesInBackup => 'Routen in Backups aufnehmen';

  @override
  String get gpsRoutesInBackupHint =>
      'Aus: Ein Backup enthält Distanz, Zeit, Anstieg und Splits, nicht wo du warst.';

  @override
  String get heartRateTitle => 'Puls';

  @override
  String get heartZonesTitle => 'Pulszonen';

  @override
  String get heartZonesAutomatic => 'Automatisch';

  @override
  String get heartZonesManual => 'Eigene';

  @override
  String get heartZonesUnknown => 'Noch nicht bekannt';

  @override
  String get heartZonesUnknownHint =>
      'Verbinde Apple Health für deinen Ruhepuls und trag dein Geburtsjahr oder deinen Maximalpuls ein.';

  @override
  String heartZonesZone2(String range) {
    return 'Zone 2: $range';
  }

  @override
  String heartZoneName(int zone) {
    return 'Zone $zone';
  }

  @override
  String get heartZonesFrom => 'Berechnet aus';

  @override
  String get heartZonesBirthYear => 'Geburtsjahr';

  @override
  String get heartZonesMax => 'Maximalpuls';

  @override
  String get heartZonesMaxHint => 'Leer: aus deinem Alter geschätzt.';

  @override
  String get heartZonesOwn => 'Deine eigenen Zonen';

  @override
  String get heartZonesOwnHint =>
      'Die untersten Schläge pro Minute der Zonen 2 bis 5, z. B. 133,146,159,172. Leer: automatisch.';

  @override
  String get heartZoneAlerts => 'Zonenhinweise auf der Apple Watch';

  @override
  String get heartZoneAlertsHint =>
      'Ein Tippen am Handgelenk nach 20 Sekunden außerhalb der Zielzone eines Abschnitts.';

  @override
  String get devicesTitle => 'Geräte';

  @override
  String get devicesSignalLive => 'Geräte: live';

  @override
  String get devicesSignalTrouble => 'Geräte: keine Antwort';

  @override
  String get devicesSignalOff => 'Geräte: nicht verbunden';

  @override
  String get devicesWatch => 'Apple Watch';

  @override
  String get devicesWatchUses => 'Deine Sätze und der Pausentimer';

  @override
  String get devicesWatchUsesHeart =>
      'Deine Sätze, der Pausentimer und der Puls';

  @override
  String get devicesStrapUses => 'Puls';

  @override
  String get devicesStrapUsesWatch => 'Puls, auch auf deiner Watch';

  @override
  String get devicesLive => 'Live';

  @override
  String get devicesNotResponding => 'Keine Antwort';

  @override
  String get devicesNotRespondingHint =>
      'Die Watch-App ist geschlossen, oder die Watch ist außer Reichweite oder nicht am Handgelenk. Was du dort einträgst, kommt an, sobald sie wieder da ist.';

  @override
  String get devicesNotOpen => 'Nicht geöffnet';

  @override
  String get devicesNotOpenHint =>
      'Öffne die App auf deiner Watch, um diesem Workout dort zu folgen.';

  @override
  String get devicesConnecting => 'Verbinden …';

  @override
  String get devicesNoHeartRate => 'Kein Puls';

  @override
  String get devicesNoHeartRateHint =>
      'Verbunden, aber es kommen keine Schläge an. Befeuchte die Elektroden und prüf, ob der Gurt eng sitzt.';

  @override
  String get devicesLost => 'Verbindung verloren';

  @override
  String get devicesLostHint =>
      'Die Verbindung kommt von selbst zurück. Behalte den Gurt an und in der Nähe deines Handys.';

  @override
  String devicesBpm(int bpm) {
    return '$bpm bpm';
  }

  @override
  String devicesBattery(int percent) {
    return 'Akku $percent %';
  }

  @override
  String get devicesOpenOnWatch => 'Auf Watch öffnen';

  @override
  String get devicesOpenAsked => 'Die Watch soll das Workout jetzt öffnen.';

  @override
  String get devicesOpenFailed => 'Die Watch war nicht erreichbar.';

  @override
  String get devicesStrapSettings => 'Puls-Einstellungen';

  @override
  String get watchLiveTitle => 'Live von der Apple Watch';

  @override
  String get watchLiveWaiting => 'Warte auf Apple Watch …';

  @override
  String get watchLivePause => 'Pausieren';

  @override
  String get watchLiveResume => 'Fortsetzen';

  @override
  String get watchLiveNext => 'Nächster Abschnitt';

  @override
  String get watchLiveEnd => 'Beenden';

  @override
  String watchLiveZone(int zone) {
    return 'ZONE $zone';
  }

  @override
  String watchLiveLeft(String amount) {
    return 'noch $amount';
  }

  @override
  String watchLiveOf(int segment, int segments) {
    return '$segment von $segments';
  }

  @override
  String get watchLivePaused => 'Pausiert';

  @override
  String get watchLiveEstimate => 'gesch.';

  @override
  String get cardioStatsZones => 'Zeit in Pulszonen';

  @override
  String cardioStatsOnTarget(int percent) {
    return '$percent % der geplanten Zonenzeit im Ziel';
  }

  @override
  String get heartRateSourceTitle => 'Pulsquelle';

  @override
  String get heartRateSourceAutomatic => 'Automatisch';

  @override
  String get heartRateSourceWatch => 'Apple Watch';

  @override
  String get heartRateSourceStrap => 'Bluetooth-Gurt';

  @override
  String get heartRateSourceNone => 'Keine';

  @override
  String heartRateUsingStrap(String strap) {
    return 'Nutzt $strap; ohne Gurt die Apple Watch';
  }

  @override
  String get heartRateUsingWatch =>
      'Nutzt die Apple Watch; ein hier gekoppelter Gurt hat Vorrang';

  @override
  String get heartRateUsingWatchOnly =>
      'Nur Apple Watch, auch mit angelegtem Gurt';

  @override
  String heartRateUsingStrapOnly(String strap) {
    return 'Nur $strap; ohne Gurt kein Puls';
  }

  @override
  String get heartRateNoStrap => 'Koppel unten einen Gurt';

  @override
  String get heartRateUsingNone => 'Kein Puls während der Workouts';

  @override
  String get strapTitle => 'Bluetooth-Gurt';

  @override
  String get strapForget => 'Entkoppeln';

  @override
  String get strapFind => 'Gurt suchen';

  @override
  String get strapFindHint =>
      'Polar, Garmin, Wahoo oder jeder übliche Pulsgurt';

  @override
  String get strapConnected => 'Verbunden';

  @override
  String get strapConnecting => 'Verbinden …';

  @override
  String get strapDisconnected => 'Nicht verbunden';

  @override
  String get strapNotUsed => 'Nicht in Gebrauch';

  @override
  String get strapScanFailed =>
      'Bluetooth ist aus oder für Sore Today nicht erlaubt';

  @override
  String get strapSearching => 'Suche … leg den Gurt an, damit er aufwacht';

  @override
  String get strapTapToPair => 'Tippe auf deinen Gurt, um ihn zu koppeln';

  @override
  String strapSignal(int bars) {
    return 'Signal $bars/4';
  }

  @override
  String get watchConflictTitle => 'Workout von der Apple Watch';

  @override
  String watchConflictBody(String name) {
    return 'Auf deiner Watch wurde $name gestartet, während auf diesem Handy ein anderes Workout offen war. Beide behalten oder die Sätze der Watch in das hier offene übernehmen?';
  }

  @override
  String get watchConflictKeepBoth => 'Beide behalten';

  @override
  String get watchConflictMerge => 'Zusammenführen';

  @override
  String get cardioChooseActivity => 'Aktivität wählen';

  @override
  String get cardioChooseActivityLine =>
      'Jede Aktivität, mit Ziel oder einfach so';

  @override
  String cardioGroupAtGym(String gym) {
    return 'Vor Ort: $gym';
  }

  @override
  String get cardioGroupMachines => 'Geräte';

  @override
  String get cardioGroupNoEquipment => 'Keine Geräte nötig';

  @override
  String get cardioGroupElsewhere => 'Nicht in diesem Gym';

  @override
  String get cardioGroupSkipped => 'Nicht in deinen Aktivitäten';

  @override
  String get cardioGroupElsewhereLine =>
      'Trotzdem dabei, falls du gerade woanders bist';

  @override
  String get cardioGoalTitle => 'Ziel';

  @override
  String get cardioGoalNone => 'Kein Ziel';

  @override
  String get cardioGoalTime => 'Zeit';

  @override
  String get cardioGoalDistance => 'Distanz';

  @override
  String get cardioGoalNoneLine => 'Läuft, bis du es beendest.';

  @override
  String get cardioGoalCustom => 'Eigenes';

  @override
  String get cardioGoalMinutesField => 'Minuten';

  @override
  String cardioGoalDistanceField(String unit) {
    return 'Distanz ($unit)';
  }

  @override
  String get cardioGoalInvalid => 'Gib eine Zahl über null ein.';

  @override
  String get cardioGoalStart => 'Start';

  @override
  String get cardioGoalUnmeasuredLine =>
      'Hier misst nichts die Distanz: Beende, wenn dein Gerät sie anzeigt.';

  @override
  String cardioFreeName(String activity, String goal) {
    return '$activity · $goal';
  }

  @override
  String cardioGoalOf(String goal) {
    return 'Ziel $goal';
  }

  @override
  String get cardioGoalOpenLive => 'Kein Ziel: Beende, wann du willst';

  @override
  String get cardioGoalReached => 'Ziel erreicht. Mach weiter oder beende.';

  @override
  String get cardioGoalElapsed => 'Vergangen';

  @override
  String get cardioTimerFinish => 'Beenden';

  @override
  String get cardioGoalDone =>
      'Einheit erledigt. Beende das Workout, um sie zu speichern.';

  @override
  String get cardioSuggestedToday => 'Vorschlag für heute';

  @override
  String get cardioActivitiesTitle => 'Aktivität starten';

  @override
  String get cardioActivitiesLine =>
      'Leg einfach los, setz ein Ziel oder lass dich von der App führen.';

  @override
  String get cardioMoreActivities => 'Mehr Aktivitäten';

  @override
  String get cardioFewerActivities => 'Weniger Aktivitäten';

  @override
  String get cardioWayJustGo => 'Einfach los';

  @override
  String get cardioWayGoal => 'Ziel setzen';

  @override
  String get cardioWayGuided => 'Bauen';

  @override
  String get cardioJustGoLine =>
      'Startet jetzt. Die App misst nur Zeit, Distanz und Puls.';

  @override
  String get cardioJustGoLineNoDistance =>
      'Startet jetzt. Die App misst nur Zeit und Puls.';

  @override
  String get cardioGoalWayLine =>
      'Zeigt, was noch fehlt. Ohne vorgegebene Pace oder Zone.';

  @override
  String get cardioGuidedShorter => 'Kürzer';

  @override
  String get cardioGuidedLonger => 'Länger';

  @override
  String get cardioIntentFatBurn => 'Fettverbrennung';

  @override
  String get cardioIntentEndurance => 'Ausdauer';

  @override
  String get cardioIntentTempo => 'Tempo';

  @override
  String get cardioIntentIntervals => 'Intervalle';

  @override
  String cardioRangeBpm(int low, int high) {
    return '$low–$high bpm';
  }

  @override
  String cardioRangeUpTo(int high) {
    return 'Bis $high bpm';
  }

  @override
  String cardioRangeFrom(int low) {
    return 'Ab $low bpm';
  }

  @override
  String get cardioTalkFull => 'Du kannst in ganzen Sätzen sprechen';

  @override
  String get cardioTalkShort => 'Du kannst in kurzen Sätzen sprechen';

  @override
  String get cardioTalkFew => 'Nur ein paar Worte am Stück';

  @override
  String get cardioTalkNone => 'Zu hart zum Reden';

  @override
  String get cardioRangeWordsNote =>
      'Ohne Pulsquelle oder deine Zonen wird jeder Bereich danach beschrieben, wie er sich anfühlt.';

  @override
  String cardioGuidedName(String intent, int minutes) {
    return '$intent · $minutes min';
  }

  @override
  String get builderStartFrom => 'Starten mit';

  @override
  String get builderTemplateCustom => 'Eigene';

  @override
  String get builderBlocks => 'Blöcke';

  @override
  String builderTotal(String time) {
    return 'Gesamt $time';
  }

  @override
  String get builderAddBlock => 'Block hinzufügen';

  @override
  String get builderIntervalSet => 'Intervallblock';

  @override
  String builderIntervalTitle(int rounds, String work, String rest) {
    return '$rounds × $work / $rest';
  }

  @override
  String get builderWork => 'Intervall';

  @override
  String get builderRest => 'Pause';

  @override
  String get builderRounds => 'Runden';

  @override
  String get builderFewerRounds => 'Weniger Runden';

  @override
  String get builderMoreRounds => 'Mehr Runden';

  @override
  String get builderRestAfterLast => 'Pause nach der letzten Runde';

  @override
  String get builderByTime => 'Zeit';

  @override
  String get builderByDistance => 'Distanz';

  @override
  String get builderTarget => 'Ziel';

  @override
  String builderZone(int zone) {
    return 'Zone $zone';
  }

  @override
  String builderZones(int from, int to) {
    return 'Zonen $from–$to';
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
  String get builderDone => 'Fertig';

  @override
  String get builderRemoveBlock => 'Block entfernen';

  @override
  String builderBlockRemoved(String block) {
    return '$block entfernt';
  }

  @override
  String get builderReorder => 'Zum Umordnen ziehen';

  @override
  String get builderEmpty => 'Füge einen Block hinzu, um die Einheit zu bauen.';

  @override
  String get builderSaveRoutine => 'Als Routine speichern';

  @override
  String builderRoutineSaved(String name) {
    return '$name in Routinen gespeichert';
  }

  @override
  String get builderEditSession => 'Einheit bearbeiten';

  @override
  String get builderEditTitle => 'Cardio-Einheit';

  @override
  String get builderReadinessLow =>
      'Deine Bereitschaft ist heute niedrig: Fettverbrennung und eine kürzere Einheit sind gewählt. Jede andere Vorlage geht auch.';

  @override
  String get cardioTargetLabel => 'Bleib in';

  @override
  String get cardioTargetIn => 'Im Bereich';

  @override
  String get cardioTargetBelow => 'Unter dem Bereich: zieh an';

  @override
  String get cardioTargetAbove => 'Über dem Bereich: nimm raus';

  @override
  String get cardioTargetNoHeart => 'Noch kein Puls';

  @override
  String cardioSegmentLeft(String time) {
    return 'noch $time';
  }

  @override
  String get cardioStrokeNotSet => 'Nicht gesetzt';

  @override
  String get cardioStrokeTitle => 'Schwimmstil';

  @override
  String get cardioStatsActivity => 'Aktivität';

  @override
  String summaryInRange(String intent, int inRange, int total) {
    return '$intent: $inRange von $total min im Bereich';
  }

  @override
  String get pgGoalEyebrow => 'Dein Ziel';

  @override
  String get pgGoalNone => 'Ziel wählen';

  @override
  String get pgGoalNoneHint =>
      '„Fortschritt“ zeigt dann zuerst, was dafür zählt.';

  @override
  String get pgGoalHintBuildMuscle =>
      'Muskeln, die wachsen, und die, die stocken, kommen zuerst.';

  @override
  String get pgGoalHintGetStronger =>
      'Deine Hauptübungen und ihre Entwicklung kommen zuerst.';

  @override
  String get pgGoalHintLoseFat =>
      'Körpergewicht und erhaltene Kraft kommen zuerst.';

  @override
  String get pgGoalHintGeneralFitness =>
      'Regelmäßigkeit und Cardio kommen zuerst.';

  @override
  String get pgGoalChange => 'Ändern';

  @override
  String get pgGoalPick => 'Wählen';

  @override
  String get pvOverview => 'Überblick';

  @override
  String get pvHistory => 'Verlauf';

  @override
  String get pvFirstTitle => 'Hier siehst du deinen Fortschritt';

  @override
  String get pvFirstBody =>
      'Nach ein paar Workouts siehst du, welche Muskeln wachsen, wie sich deine Hauptübungen entwickeln und wie viele Sätze du pro Woche machst.';

  @override
  String get pvFirstAction => 'Erstes Workout starten';

  @override
  String get pvNotEnough => 'Noch nicht genug Daten';

  @override
  String get pvNotEnoughMuscle =>
      'Ein Muskel erscheint, sobald seine Übungen in beiden letzten 4-Wochen-Abschnitten gemacht wurden.';

  @override
  String get pvNotEnoughStrength =>
      'Deine Hauptübungen erscheinen, sobald jede in beiden letzten 4-Wochen-Abschnitten ein paarmal gemacht wurde.';

  @override
  String get pvNotEnoughWeight =>
      'Wieg dich über zwei Wochen ein paarmal, um zu sehen, wohin dein Gewicht geht.';

  @override
  String get pvNotEnoughTraining =>
      'Trainiere noch ein paar Wochen, um mit den Wochen davor zu vergleichen.';

  @override
  String get pvNothingRecent => 'Keine Workouts in 4 Wochen';

  @override
  String get pvNothingRecentBody =>
      'Starte eins, und deine Zahlen gehen von hier aus weiter.';

  @override
  String get pvMuscleGrowing => 'Du wächst';

  @override
  String pvMuscleGrowingBody(int up, int assessed) {
    return 'Mehr Gewicht oder Wdh. bei $up von $assessed Muskeln.';
  }

  @override
  String get pvMuscleHolding => 'Stabil';

  @override
  String pvMuscleHoldingBody(int up, int assessed) {
    return '$up von $assessed Muskeln haben zugelegt; die meisten haben ihre Werte gehalten.';
  }

  @override
  String get pvMuscleSlipping => 'Einige Muskeln haben nachgelassen';

  @override
  String pvMuscleSlippingBody(int down, int assessed) {
    return '$down von $assessed Muskeln haben nachgelassen. Unter „Kraft“ siehst du, welche und warum.';
  }

  @override
  String get pvStrengthUp => 'Du wirst stärker';

  @override
  String pvStrengthUpBody(String change) {
    return 'Deine Hauptübungen haben gegenüber den 4 Wochen davor zugelegt: $change.';
  }

  @override
  String get pvStrengthHolding => 'Kraft bleibt stabil';

  @override
  String pvStrengthHoldingBody(String change) {
    return 'Deine Hauptübungen änderten sich um $change, im Rahmen normaler Tagesform.';
  }

  @override
  String get pvStrengthDown => 'Deine Übungen haben nachgelassen';

  @override
  String pvStrengthDownBody(String change) {
    return 'Deine Hauptübungen änderten sich gegenüber den 4 Wochen davor um $change.';
  }

  @override
  String get pvLosingKept => 'Gewicht sinkt, Kraft bleibt';

  @override
  String pvLosingKeptBody(String rate) {
    return '$rate pro Woche, und deine Hauptübungen halten.';
  }

  @override
  String get pvLosingSlipping => 'Gewicht sinkt, Kraft lässt nach';

  @override
  String pvLosingSlippingBody(String rate) {
    return '$rate pro Woche, aber deine Hauptübungen haben nachgelassen.';
  }

  @override
  String get pvLosing => 'Gewicht sinkt';

  @override
  String pvLosingBody(String rate) {
    return '$rate pro Woche. Deine Hauptübungen erscheinen hier, sobald es ein paar gibt.';
  }

  @override
  String get pvWeightHolding => 'Gewicht bleibt stabil';

  @override
  String get pvWeightGoingUp => 'Gewicht steigt';

  @override
  String pvWeightRateBody(String rate) {
    return '$rate pro Woche in den letzten 4 Wochen.';
  }

  @override
  String get pvTrainingMore => 'Du trainierst öfter';

  @override
  String get pvTrainingSteady => 'Du trainierst gleichmäßig';

  @override
  String get pvTrainingLess => 'Du trainierst seltener';

  @override
  String get pvTrainingBody =>
      'Trainingstage der letzten 4 Wochen gegenüber den 4 davor.';

  @override
  String pvFigWorkouts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Workouts',
      one: 'Workout',
    );
    return '$_temp0';
  }

  @override
  String get pvFigHardSets => 'harte Sätze';

  @override
  String pvFigRecords(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Rekorde',
      one: 'Rekord',
    );
    return '$_temp0';
  }

  @override
  String get pvFigBodyWeight => 'Körpergewicht';

  @override
  String get pvFigPerWeek => 'pro Woche';

  @override
  String get pvWeeklyTitle => 'Trainingstage pro Woche';

  @override
  String get pvWeeklySub => 'Letzte 8 Wochen';

  @override
  String pvWeeklyStreak(int count) {
    return 'Letzte 8 Wochen · $count-Wochen-Serie';
  }

  @override
  String get pvStrength => 'Kraft';

  @override
  String pvMusclesUp(int up, int assessed) {
    return '$up von $assessed Muskeln im Plus';
  }

  @override
  String pvBestGain(String muscle, String change) {
    return 'Größtes Plus: $muscle $change';
  }

  @override
  String pvMuscleWentDown(String muscle, String change) {
    return 'Nachgelassen: $muscle $change.';
  }

  @override
  String get pvStrengthWindow => 'Letzte 4 Wochen gegenüber den 4 davor';

  @override
  String get pvBody => 'Körper';

  @override
  String get pvNoWeighIns => 'Noch keine Messungen';

  @override
  String get pvNoWeighInsSub => 'Trag dein Gewicht ein, um den Trend zu sehen';

  @override
  String get pvLogWeight => 'Gewicht eintragen';

  @override
  String pvRateAWeek(String rate) {
    return '$rate pro Woche';
  }

  @override
  String get pvRateUnknown =>
      'Nach ein paar weiteren Messungen siehst du den Trend';

  @override
  String get pvCardio => 'Cardio';

  @override
  String pvCardioMinutes(int minutes) {
    return '$minutes min diese Woche';
  }

  @override
  String get pvCardioNone => 'Kein Cardio diese Woche';

  @override
  String get pvCardioSub => 'Minuten pro Woche, letzte 8 Wochen';

  @override
  String get pvMore => 'Mehr';

  @override
  String get pvRecovery => 'Erholung';

  @override
  String get pvRecoverySub => 'Wie erholt jeder Muskel ist';

  @override
  String get pvRecords => 'Rekorde';

  @override
  String pvRecordsSub(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count in den letzten 4 Wochen',
      one: '$count in den letzten 4 Wochen',
      zero: 'Keine in den letzten 4 Wochen',
    );
    return '$_temp0';
  }

  @override
  String get pvRecordsEmpty =>
      'Noch keine Rekorde. Sie erscheinen hier, wenn ein Satz deine Bestleistung schlägt.';

  @override
  String get recSearchHint => 'Übungen suchen';

  @override
  String get recLifts => 'Kraftübungen';

  @override
  String get recCardio => 'Cardio';

  @override
  String recNoMatch(String query) {
    return 'Keine Rekorde passen zu „$query“.';
  }

  @override
  String get pvExercises => 'Übungen';

  @override
  String get pvExercisesSub => 'Jede Übung und ihr Verlauf';

  @override
  String get pvRange4w => '4 Wochen';

  @override
  String get pvRange3m => '3 Monate';

  @override
  String get pvRange1y => '1 Jahr';

  @override
  String pvRangeWindow(String range) {
    return '$range gegenüber gleich lang davor ($range)';
  }

  @override
  String pvLiftsSubRange(String window) {
    return 'Geschätztes 1RM, Bestwert: $window';
  }

  @override
  String get pgWindow => 'Letzte 4 Wochen gegenüber den 4 davor';

  @override
  String get pgLastFourWeeks => 'Letzte 4 Wochen';

  @override
  String get pgMuscleTitle => 'Muskelfortschritt';

  @override
  String get pgMuscleEmpty =>
      'Trainiere ein paar Wochen dieselben Übungen, um zu sehen, welche Muskeln vorankommen und welche stocken.';

  @override
  String get pgMuscleGroupAttention => 'Braucht Aufmerksamkeit';

  @override
  String get pgMuscleGroupProgressing => 'Fortschritt';

  @override
  String get pgMuscleGroupHolding => 'Stabil';

  @override
  String get pgMuscleGroupNoData => 'Noch nicht genug Daten';

  @override
  String get pgStatusProgressing => 'Fortschritt';

  @override
  String get pgStatusHolding => 'Stabil';

  @override
  String get pgStatusStagnating => 'Stockt';

  @override
  String get pgStatusDeclining => 'Lässt nach';

  @override
  String get pgStatusNoData => 'Zu wenig Daten';

  @override
  String pgReasonLift(String exercise, String before, String after) {
    return '$exercise: $before → $after';
  }

  @override
  String pgReasonStagnating(String sets) {
    return 'Gleiche Werte bei $sets Sätzen pro Woche';
  }

  @override
  String pgReasonLessWork(String before, String after) {
    return 'Kraft gehalten mit weniger Sätzen ($before → $after pro Woche)';
  }

  @override
  String pgReasonMixed(String up, String down) {
    return '$up hoch, $down runter';
  }

  @override
  String get pgReasonNotRecently => 'In den letzten 4 Wochen nicht trainiert';

  @override
  String get pgReasonTooFew =>
      'Die Übung wurde zu selten gemacht, um zu vergleichen';

  @override
  String get pgReasonNoLoads => 'Keine Gewichte zum Vergleichen eingetragen';

  @override
  String pgSetRir(String set, String rir) {
    return '$set @ $rir RIR';
  }

  @override
  String pgChange(String sign, String percent) {
    return '$sign$percent %';
  }

  @override
  String get pgMuscleSheetLifts => 'Bester Satz jeder Übung, früher → zuletzt';

  @override
  String pgMuscleSheetSets(String before, String after) {
    return 'Sätze pro Woche: $before → $after';
  }

  @override
  String get pgMuscleSheetNote =>
      'Verglichen nach geschätztem 1RM; Wdh. in Reserve zählen mit, wo sie bei jedem Satz eingetragen sind. Aufwärmsätze, Deload- und Intro-Wochen sowie Übungen, die nur in einem der beiden Zeiträume vorkamen, bleiben außen vor.';

  @override
  String get pgVolumeTitle => 'Wochensätze pro Muskel';

  @override
  String get pgVolumeSub =>
      'Letzte 4 Wochen · hell: die 10–20 Sätze, die viele anstreben';

  @override
  String get pgVolumeEmpty => 'Noch keine Sätze in den letzten 4 Wochen.';

  @override
  String get pgLiftsTitle => 'Hauptübungen';

  @override
  String get pgLiftsSub =>
      'Geschätztes 1RM, Bestwert der letzten 4 Wochen gegenüber den 4 davor';

  @override
  String get pgLiftsEmpty =>
      'Mach ein paar Wochen dieselben Übungen, um zu sehen, wie sie sich entwickeln.';

  @override
  String get pgKeptTitle => 'Kraft';

  @override
  String pgKeptYes(String change) {
    return 'Deine Hauptübungen halten ($change)';
  }

  @override
  String pgKeptNo(String change) {
    return 'Deine Hauptübungen haben nachgelassen ($change)';
  }

  @override
  String get pgKeptEmpty =>
      'Trag ein paar Wochen dieselben Übungen ein, um zu sehen, ob deine Kraft hält.';

  @override
  String get pgWeightTitle => 'Trend des Körpergewichts';

  @override
  String pgWeightRate(String amount) {
    return '$amount pro Woche';
  }

  @override
  String pgWeightBasis(int count, int days) {
    return '$count Messungen in $days Tagen';
  }

  @override
  String pgWeightGoalWeeks(String goal, String left, int weeks) {
    return 'Ziel $goal · noch $left · etwa $weeks Wochen bei diesem Tempo';
  }

  @override
  String pgWeightGoalAway(String goal, String left) {
    return 'Ziel $goal · noch $left · du entfernst dich davon';
  }

  @override
  String get pgWeightGoalNone =>
      'Setz ein Zielgewicht, um zu sehen, wie weit es noch ist.';

  @override
  String get pgWeightEmpty =>
      'Wieg dich mindestens 3-mal in 10 Tagen, um dein Tempo zu sehen.';

  @override
  String get pgFatTitle => 'Körperfett';

  @override
  String pgFatValue(String percent) {
    return '$percent %';
  }

  @override
  String pgFatChange(String change, String day) {
    return '$change Punkte seit $day';
  }

  @override
  String get pgFatOne => 'Bisher eine Messung';

  @override
  String get pgLastThreeMonths => 'Letzte 3 Monate';

  @override
  String pgWeightNoneRecent(String weight, String day) {
    return 'Keine Messung in den letzten 4 Wochen. Zuletzt: $weight, $day.';
  }

  @override
  String get pgFatOneRecent => 'Ein Messwert in den letzten 3 Monaten';

  @override
  String pgFatNoneRecent(String day) {
    return 'Zuletzt $day; keiner in den letzten 3 Monaten';
  }

  @override
  String get pgFatEmpty =>
      'Trag deinen Körperfettanteil ein oder lass ihn von Apple Health kommen, um ihn hier zu verfolgen.';

  @override
  String get cardioLiveHeartRate => 'Puls';

  @override
  String get cardioLiveBpm => 'BPM';

  @override
  String get cardioLiveTimeInZone => 'Zeit in Zone';

  @override
  String get cardioLiveAverage => 'Durchschnittspuls';

  @override
  String get cardioLiveElapsed => 'Vergangen';

  @override
  String get cardioLiveFinish => 'Beenden';

  @override
  String get cardioLiveOpen => 'Live-Ansicht';

  @override
  String get cardioLiveMore => 'Distanz, Pace und Abschnitte';

  @override
  String get cardioLiveNoHeart => 'Warte auf den Puls';

  @override
  String cardioLiveSource(String source) {
    return 'Puls von $source';
  }

  @override
  String get cardioLiveZonesAssumed =>
      'Zonen aus einem geschätzten Maximalpuls. Leg in den Einstellungen deine eigenen fest.';

  @override
  String get cardioLiveDistance => 'Distanz';

  @override
  String get cardioLivePace => 'Pace';

  @override
  String get cardioLiveSegment => 'Abschnitt';

  @override
  String get cardioLiveTarget => 'Ziel';

  @override
  String get cardioLiveNotStarted =>
      'Starte die Einheit, um sie live zu sehen.';

  @override
  String cardioLiveZoneRange(int low, int high) {
    return '$low–$high bpm';
  }

  @override
  String get wpTitle => 'Deine Woche';

  @override
  String get wpOpen => 'Deine Woche ansehen';

  @override
  String get wpWelcomeTitle => 'Ein Plan für deine ganze Woche';

  @override
  String get wpWelcomeBody =>
      'Krafttraining, Cardio und Ruhetage so verteilt, dass harte Einheiten sich nicht in die Quere kommen und jeder Muskel Zeit zum Erholen hat.';

  @override
  String get wpWelcomeStrength =>
      'Krafttraining aus deinem Programm, deinen Routinen oder smarten Workouts';

  @override
  String get wpWelcomeCardio =>
      'Cardio, das zu deinem Ziel passt, meist lockere Zone 2';

  @override
  String get wpWelcomeRest => 'Ruhetage dort, wo dein Körper sie braucht';

  @override
  String get wpWelcomeStart => 'Meine Woche planen';

  @override
  String get wpSetupTitle => 'Woche einrichten';

  @override
  String get wpSetupGoal => 'Wofür trainierst du?';

  @override
  String get wpSetupDays => 'Krafttage pro Woche';

  @override
  String get wpSetupRest => 'Mindestens einen Ruhetag behalten';

  @override
  String get wpSetupRestHint =>
      'Schalt das nur aus, wenn du jeden Tag trainieren willst.';

  @override
  String get wpSetupDone => 'Meine Woche zeigen';

  @override
  String get wpProposalNote =>
      'Hier ist ein Plan für den Rest dieser Woche. Schau ihn an, dann nutze ihn. Du kannst später jeden Tag ändern.';

  @override
  String get wpAccept => 'Diesen Plan nutzen';

  @override
  String get wpRegenerate => 'Rest neu planen';

  @override
  String get wpRegenerated => 'Rest der Woche neu geplant';

  @override
  String get wpSettings => 'Planer-Einstellungen';

  @override
  String get wpRestDay => 'Ruhetag';

  @override
  String wpSmartTitle(String focus) {
    return 'Smartes Workout · $focus';
  }

  @override
  String get wpSmartAny => 'Smartes Workout';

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
    return 'Zone $zone';
  }

  @override
  String get wpStatusDone => 'Erledigt';

  @override
  String get wpStatusMissed => 'Verpasst';

  @override
  String get wpTotalsTitle => 'Diese Woche';

  @override
  String get wpTotalsSessions => 'Einheiten';

  @override
  String get wpTotalsSets => 'Kraftsätze';

  @override
  String get wpTotalsCardio => 'Cardio';

  @override
  String get wpTotalsZones => 'Zeit in Zonen';

  @override
  String wpSetsDone(int sets) {
    return '$sets erledigt';
  }

  @override
  String wpMinutesOf(int done, int planned) {
    return '$done von $planned min';
  }

  @override
  String wpZone2Planned(int minutes) {
    return '$minutes min Zone 2 geplant';
  }

  @override
  String wpZonesDone(int z1, int z2, int z3, int z4, int z5) {
    return 'Z1 $z1 · Z2 $z2 · Z3 $z3 · Z4 $z4 · Z5 $z5 min';
  }

  @override
  String get wpStart => 'Start';

  @override
  String get wpMove => 'Auf anderen Tag verschieben';

  @override
  String get wpSwap => 'Mit anderem Tag tauschen';

  @override
  String get wpRemove => 'Aus dem Plan entfernen';

  @override
  String get wpAddStrength => 'Krafttraining hinzufügen';

  @override
  String get wpAddCardio => 'Lockeres Cardio hinzufügen';

  @override
  String get wpMoveTitle => 'Verschieben auf';

  @override
  String get wpSwapTitle => 'Tauschen mit';

  @override
  String get wpRemoved => 'Aus dem Plan entfernt';

  @override
  String get wpNothing => 'Nichts geplant';

  @override
  String wpDidThis(String what) {
    return 'Du hast trainiert: $what';
  }

  @override
  String get wpDidLifting => 'Krafttraining';

  @override
  String wpDidCardio(int minutes) {
    return '$minutes min Cardio';
  }

  @override
  String get wpTodayTitle => 'Plan für heute';

  @override
  String get wpTodayRest => 'Heute ist Ruhetag. Erholung gehört zum Training.';

  @override
  String get wpInviteTitle => 'Plane deine ganze Woche';

  @override
  String get wpInviteBody =>
      'Kraft, Cardio und Ruhe auf einen Blick, passend zu deinem Ziel.';

  @override
  String get wpEasyWeek => 'Leichte Woche deines Programms';

  @override
  String get wpReasonProgramSchedule =>
      'Dein Programm trainiert an diesem Tag.';

  @override
  String get wpReasonProgramNext =>
      'Nächster Tag deines Programms, mit Abstand zum letzten.';

  @override
  String get wpReasonRoutinePlan =>
      'Dein Wochenplan hat diese Routine an diesem Tag.';

  @override
  String get wpReasonSplitRotation =>
      'Nächster Tag deines Splits, mit Abstand zu denselben Muskeln.';

  @override
  String get wpReasonEasyWeek =>
      'Eine leichte Woche deines Programms: Halt es locker.';

  @override
  String get wpReasonZone2Base =>
      'Lockere Zone 2 baut die Basis, die dein Ziel braucht.';

  @override
  String get wpReasonZone2Support =>
      'Kurz und locker: hilft der Erholung, ohne deinem Krafttraining etwas zu nehmen.';

  @override
  String get wpReasonHardSession =>
      'Deine harte Einheit, mit Abstand zu den Beintagen.';

  @override
  String get wpReasonLongSession =>
      'Die lange, lockere Einheit der Woche, an einem Tag ohne Krafttraining.';

  @override
  String get wpReasonRestAfterHard => 'Ruhe nach einem harten Tag.';

  @override
  String get wpReasonRestBeforeHard => 'Ruhe, damit du morgen erholt bist.';

  @override
  String get wpReasonRestDay => 'Ruhe: Erholung gehört zum Training.';

  @override
  String get wpReasonAdded => 'Das hast du hinzugefügt.';

  @override
  String get tsTodayEyebrow => 'Heute';

  @override
  String get tsDoneTitle => 'Fertig für heute';

  @override
  String get tsInProgressTitle => 'Workout läuft';

  @override
  String get tsPartlyTitle => 'Ein Teil von heute ist erledigt';

  @override
  String get tsPlannedTitle => 'Für heute geplant';

  @override
  String get tsRestTitle => 'Heute Ruhetag';

  @override
  String get tsRestBody => 'Erholung gehört zum Training.';

  @override
  String get tsNothingTitle => 'Heute nichts geplant';

  @override
  String get tsNothingBody =>
      'Trainiere, wenn dir danach ist, oder lass es ruhig angehen.';

  @override
  String get tsStillPlanned => 'Heute noch geplant';

  @override
  String tsMinutes(String title, int minutes) {
    return '$title · $minutes min';
  }

  @override
  String get tsSummary => 'Zusammenfassung';

  @override
  String get tsContinue => 'Fortsetzen';

  @override
  String get tsStart => 'Start';

  @override
  String tsMissedYesterday(String what) {
    return 'Gestern verpasst: $what';
  }

  @override
  String get tsUpNext => 'Als Nächstes';

  @override
  String tsUpNextWhen(String when) {
    return 'Als Nächstes · $when';
  }

  @override
  String tsTomorrow(String weekday) {
    return 'Morgen · $weekday';
  }

  @override
  String tsInDays(String weekday, int days) {
    return '$weekday · in $days Tagen';
  }

  @override
  String get tsInSequence => 'Als Nächstes im Programm';

  @override
  String tsRestFirst(String when) {
    return '$when: Ruhetag';
  }

  @override
  String get tsNotToday =>
      'Nicht für heute. Du kannst es früher starten, wenn du willst.';

  @override
  String get tsStartEarly => 'Früher starten';

  @override
  String get tsKindStrength => 'Kraft';

  @override
  String get tsKindCardio => 'Cardio';

  @override
  String get tsKindRest => 'Ruhe';

  @override
  String tsSpot(String unit, int week, int day, String name) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'Zyklus',
      'other': 'Woche',
    });
    return '$_temp0 $week · Tag $day · $name';
  }

  @override
  String tsSpotNoWeek(int day, String name) {
    return 'Tag $day · $name';
  }

  @override
  String tsSpotNoName(String unit, int week, int day) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'Zyklus',
      'other': 'Woche',
    });
    return '$_temp0 $week · Tag $day';
  }

  @override
  String tsSpotDayOnly(int day) {
    return 'Tag $day';
  }

  @override
  String get tsWorkout => 'Workout';

  @override
  String get wpReasonYourPlan =>
      'Dein Plan. Der Rest der Woche wird darum herum geplant.';

  @override
  String get wpStatusSkipped => 'Ausgelassen';

  @override
  String get paAdd => 'Aktivität planen';

  @override
  String get paEditTitle => 'Plan bearbeiten';

  @override
  String get paWhat => 'Was';

  @override
  String get paWhen => 'Wann';

  @override
  String get paToday => 'Heute';

  @override
  String get paTomorrow => 'Morgen';

  @override
  String get paMore => 'Mehr Aktivitäten';

  @override
  String get paMoreTitle => 'Mehr Aktivitäten';

  @override
  String get paMoreCardio => 'Cardio';

  @override
  String get paMoreOther => 'Andere';

  @override
  String get paWhenTitle => 'Tag wählen';

  @override
  String get paChange => 'Ändern';

  @override
  String paDayRelative(String relative, String day) {
    return '$relative · $day';
  }

  @override
  String get paDistance => 'Distanz (km)';

  @override
  String get paDuration => 'Dauer (min)';

  @override
  String paByItsBlocks(int minutes) {
    return '$minutes min, laut Blöcken';
  }

  @override
  String get paRemoveBlocks => 'Blöcke entfernen';

  @override
  String get paHowHard => 'Wie hart';

  @override
  String get paEasy => 'Locker';

  @override
  String get paModerate => 'Mittel';

  @override
  String get paHard => 'Hart';

  @override
  String get paName => 'Name (optional)';

  @override
  String get paSave => 'Speichern';

  @override
  String get paRemove => 'Entfernen';

  @override
  String get paTypeRun => 'Laufen';

  @override
  String get paTypeRide => 'Radfahren';

  @override
  String get paTypeSwim => 'Schwimmen';

  @override
  String get paTypeHike => 'Wandern';

  @override
  String get paTypeSport => 'Sport';

  @override
  String get paTypeStrength => 'Krafttraining';

  @override
  String get paTypeHardDay => 'Anderer harter Tag';

  @override
  String get paTypeRest => 'Ruhetag';

  @override
  String paKm(String what, String km) {
    return '$what · $km km';
  }

  @override
  String paMin(String what, int minutes) {
    return '$what · $minutes min';
  }

  @override
  String get paDone => 'Erledigt';

  @override
  String get paSkip => 'Auslassen';

  @override
  String get paEdit => 'Bearbeiten';

  @override
  String get paNotYet => 'Noch nicht';

  @override
  String paLine(String effort, int minutes) {
    return '$effort · $minutes min';
  }

  @override
  String wpForecast(String legs, String upper) {
    return 'Beine $legs · Oberkörper $upper';
  }

  @override
  String get wpBandFresh => 'erholt';

  @override
  String get wpBandRecovering => 'in Erholung';

  @override
  String get wpBandTired => 'müde';

  @override
  String get ppTitle => 'Ein Vorschlag für dein Programm';

  @override
  String ppSwap(
    String day,
    String title,
    String otherDay,
    String otherTitle,
    String what,
  ) {
    return '$day $title mit $otherDay $otherTitle tauschen: So bleiben 48 Stunden davor frei ($what).';
  }

  @override
  String ppMove(String day, String title, String otherDay, String what) {
    return '$day $title auf $otherDay verschieben: So bleiben 48 Stunden davor frei ($what).';
  }

  @override
  String ppMilderLegs(String day, String title, String what, String when) {
    return '$day $title leichter: ein Satz weniger bei jeder Beinübung, jeder Satz endet eine Wdh. weiter vom Muskelversagen. $what ist $when.';
  }

  @override
  String ppMilderUpper(String day, String title, String what, String when) {
    return '$day $title leichter: ein Satz weniger bei jeder Rücken- und Schulterübung, jeder Satz endet eine Wdh. weiter vom Muskelversagen. $what ist $when.';
  }

  @override
  String ppTaper(
    String day,
    String title,
    int percent,
    String what,
    String when,
  ) {
    return '$day $title leichter vor deinem Wettkampf: $percent % weniger Sätze, gleiche Gewichte. $what ist $when.';
  }

  @override
  String get ppWhenToday => 'heute';

  @override
  String get ppWhenTomorrow => 'morgen';

  @override
  String ppWhenOn(String weekday) {
    return 'am $weekday';
  }

  @override
  String ppWhenIn(int days) {
    return 'in $days Tagen';
  }

  @override
  String get ppAccept => 'Übernehmen';

  @override
  String get ppDecline => 'Nein danke';

  @override
  String get ppAccepted =>
      'Vorschlag übernommen. Dein Programm behält seine eigenen Tage.';

  @override
  String get noticeUndo => 'Rückgängig';

  @override
  String get noticeDismiss => 'Schließen';

  @override
  String smTaper(String what, String when) {
    return 'Weniger Sätze vor deinem Wettkampf: $what $when';
  }

  @override
  String get paMatters => 'Ist es wichtig?';

  @override
  String get paImportanceRoutine => 'Normal';

  @override
  String get paImportanceKey => 'Wichtig';

  @override
  String get paImportanceRace => 'Wettkampf';

  @override
  String get paImportanceRoutineHint =>
      'Teil deiner Woche: Der Plan rückt nur leicht darum herum.';

  @override
  String get paImportanceKeyHint =>
      'Die 48 Stunden davor bleiben frei von schwerem Training für das, was es belastet.';

  @override
  String get paImportanceRaceHint =>
      'Wie „Wichtig“, und dein Krafttraining wird in den zwei Wochen davor leichter.';

  @override
  String paRepeat(String weekday) {
    return 'Jeden $weekday';
  }

  @override
  String paChangeSeries(String weekday) {
    return 'Für jeden $weekday ändern';
  }

  @override
  String get paRemoveOnce => 'Nur diese entfernen';

  @override
  String get paRemoveSeries => 'Diese und alle folgenden entfernen';

  @override
  String get paHowOften => 'Wie oft';

  @override
  String get paOnce => 'Nur an diesem Tag';

  @override
  String get paThisOne => 'Nur diese';

  @override
  String get paLifting => 'Workout';

  @override
  String get paLiftingFree => 'Freies Workout';

  @override
  String get paLiftingSmart => 'Smartes Workout';

  @override
  String get paLiftingTitle => 'Welches Workout';

  @override
  String get paLiftingRoutines => 'Deine Routinen';

  @override
  String get wpPlanDay => 'Diesen Tag planen';

  @override
  String wpPlanOn(String day) {
    return '$day planen';
  }

  @override
  String wpDayOver(String weekday) {
    return 'Dieser Tag ist vorbei. Plane den nächsten $weekday, einmal oder jede Woche.';
  }

  @override
  String get wpWeekThis => 'Diese Woche';

  @override
  String get wpWeekNext => 'Nächste Woche';

  @override
  String get wpWeekLast => 'Letzte Woche';

  @override
  String wpWeekRange(String from, String to) {
    return '$from – $to';
  }

  @override
  String get wpWeekPrevious => 'Vorige Woche';

  @override
  String get wpWeekFollowing => 'Folgende Woche';

  @override
  String get wpBackToThisWeek => 'Zurück zu dieser Woche';

  @override
  String get paWeekly => 'Wöchentlich';

  @override
  String paImportanceLine(String importance, String rest) {
    return '$importance · $rest';
  }

  @override
  String get smAheadTitle => 'Demnächst';

  @override
  String get smAheadNone => 'Nichts geplant für die nächsten drei Tage.';

  @override
  String get smAheadUsed => 'Das heutige Workout berücksichtigt das.';

  @override
  String smReadinessHold(int score) {
    return 'Bereitschaft $score: gleiche Gewichte wie letztes Mal';
  }

  @override
  String smReadinessLighter(int score) {
    return 'Bereitschaft $score: weniger Sätze, keine Steigerung';
  }

  @override
  String smReadinessLighterCardio(int score) {
    return 'Bereitschaft $score: weniger Sätze, keine Steigerung, lockeres Cardio';
  }

  @override
  String get smReadinessHoldPlain => 'Gleiche Gewichte wie letztes Mal';

  @override
  String get smReadinessLighterPlain => 'Weniger Sätze, keine Steigerung';

  @override
  String get smReadinessLighterCardioPlain =>
      'Weniger Sätze, keine Steigerung, lockeres Cardio';

  @override
  String get smReadinessHoldWhy =>
      'Gewichte gehalten, nach deiner Antwort von heute';

  @override
  String get smReadinessLighterWhy =>
      'Heute leichter, nach deiner Antwort von heute';

  @override
  String smWas(String value) {
    return '(war $value)';
  }

  @override
  String smNamesAnd(String first, String last) {
    return '$first und $last';
  }

  @override
  String smHeldNote(String names) {
    return 'Gewichte: Die Progression wollte mehr bei $names; heute bleiben die Gewichte vom letzten Mal.';
  }

  @override
  String smLighterLegs(String what, String when) {
    return 'Leichter für die Beine: $what $when';
  }

  @override
  String smLighterUpper(String what, String when) {
    return 'Leichter für den Oberkörper: $what $when';
  }

  @override
  String smEasyCardio(String what, String when) {
    return 'Cardio bleibt locker: $what $when';
  }

  @override
  String smHarder(String when) {
    return 'Heute etwas mehr: Ruhetag $when';
  }

  @override
  String get smWhenTomorrow => 'morgen';

  @override
  String smWhenOn(String weekday) {
    return 'am $weekday';
  }

  @override
  String get smPlanAsUsual => 'Wie gewohnt planen';

  @override
  String get smFollowPlans => 'Meine Pläne berücksichtigen';

  @override
  String get dtToday => 'Heute';

  @override
  String dtNextLifting(String what, String when) {
    return 'Danach: $what · $when';
  }

  @override
  String get dtTrainAgain => 'Heute noch einmal trainieren';

  @override
  String get dtAgainTitle => 'Zweites Training heute';

  @override
  String get dtAgainBody =>
      'Muskeln, die du heute schon trainiert hast, machen den anderen Platz, außer du wählst sie.';

  @override
  String dtBackToNext(String when) {
    return 'Stattdessen planen für: $when';
  }

  @override
  String dtSessionLine(String name, int minutes) {
    return '$name · $minutes min';
  }

  @override
  String get dtInProgressBody => 'Beende es, bevor du ein anderes startest.';

  @override
  String dtDoneLine(String what) {
    return '$what heute';
  }

  @override
  String dtDoneLineFrom(String what, String store) {
    return '$what heute, aus $store';
  }

  @override
  String dtNextCardio(String when) {
    return 'Nächstes Cardio · $when';
  }

  @override
  String get dtEasyOnly =>
      'Nur lockere Optionen: Die heutige Einheit war hart oder lang.';

  @override
  String get smWhenToday => 'heute';

  @override
  String smNoCardioBlock(String what, String when) {
    return 'Kein Cardio-Block: $what $when';
  }

  @override
  String get cardioWhyEasyAfterToday =>
      'Locker, nach einer harten oder langen Einheit heute.';

  @override
  String get cardioWhyEasyForReadiness =>
      'Locker, weil deine Bereitschaft heute niedrig ist.';

  @override
  String get daTodayInline => 'heute';

  @override
  String daTomorrowInline(String weekday) {
    return 'morgen · $weekday';
  }

  @override
  String get daWhyNoLifting =>
      'Für heute: Du hattest heute noch kein Krafttraining.';

  @override
  String get daWhyNoCardio => 'Für heute: heute noch kein Cardio.';

  @override
  String get daWhyPlanned => 'Für heute: Es steht im heutigen Plan.';

  @override
  String get daWhyWeekNeeds =>
      'Für heute: Das Cardio dieser Woche passt sonst nicht mehr in die übrigen Tage.';

  @override
  String daWhyLifted(String when, String what) {
    return 'Für $when: Heute hast du schon trainiert ($what).';
  }

  @override
  String daWhyLiftedNoCardio(String when, String what) {
    return 'Für $when: Heute hast du schon trainiert ($what), und für heute ist kein Cardio geplant.';
  }

  @override
  String daWhyCardioDone(String when, String what) {
    return 'Für $when: Das heutige Cardio ist schon abgedeckt ($what).';
  }

  @override
  String daWhyCardioDoneFrom(String when, String what, String store) {
    return 'Für $when: Das heutige Cardio ist schon abgedeckt ($what aus $store).';
  }

  @override
  String daWhyCardioCounts(String when, String what) {
    return 'Für $when: Das zählt schon als heutiges Training ($what).';
  }

  @override
  String daWhyCardioCountsFrom(String when, String what, String store) {
    return 'Für $when: Das zählt schon als heutiges Training ($what aus $store).';
  }

  @override
  String get daWhyInProgress =>
      'Ein Workout läuft. Beende es, bevor du ein anderes startest.';

  @override
  String daBasis(String parts) {
    return 'Grundlage: $parts.';
  }

  @override
  String daJoin2(String a, String b) {
    return '$a und $b';
  }

  @override
  String daJoin3(String a, String b, String c) {
    return '$a, $b und $c';
  }

  @override
  String get daPartToday => 'dein heutiges Training';

  @override
  String daPartTodayHealth(String store) {
    return 'dein heutiges Training (auch aus $store)';
  }

  @override
  String get daPartRecovery => 'deine Erholung';

  @override
  String get daPartWeekPlan => 'dein Wochenplan';

  @override
  String get daPartCardioGoal => 'dein wöchentliches Cardio-Ziel';

  @override
  String get daChangeWeekPlan => 'Wochenplan';

  @override
  String get daChangeProfile => 'Trainingsprofil';

  @override
  String get daChangeCardio => 'Cardio-Einstellungen';

  @override
  String get daAddCardio => 'Heute Cardio hinzufügen';

  @override
  String daSeeWorkout(String when) {
    return 'Workout ansehen: $when';
  }

  @override
  String daSeeSession(String when) {
    return 'Einheit ansehen: $when';
  }

  @override
  String get daHideNext => 'Ausblenden';

  @override
  String get daCaptionToday => 'Für heute';

  @override
  String get daCaptionDone => 'Heute erledigt';

  @override
  String get daCaptionInProgress => 'Läuft';

  @override
  String get anTitle => 'Plan-Check';

  @override
  String get anOpen => 'Ganzen Check ansehen';

  @override
  String anCountOnTarget(int count) {
    return '$count im Ziel';
  }

  @override
  String anCountWorthALook(int count) {
    return '$count einen Blick wert';
  }

  @override
  String anCountHoldingBack(int count) {
    return '$count bremsen dich';
  }

  @override
  String get anAllOnTarget => 'Alle Punkte sind im Ziel.';

  @override
  String anCheckedFor(String goal, String level) {
    return 'Geprüft für $goal · $level';
  }

  @override
  String get anChangeProfile => 'Ziel ändern';

  @override
  String get anEmpty =>
      'Füge Übungen hinzu, um zu sehen, wie dieser Plan abschneidet.';

  @override
  String get anSessionNote =>
      'Das ist eine Einheit. Wochenprüfungen brauchen eine ganze Woche: Nimm die Routine in deinen Wochenplan oder ein Programm auf, um sie zu sehen.';

  @override
  String get anStatusOnTarget => 'Im Ziel';

  @override
  String get anStatusWorthALook => 'Einen Blick wert';

  @override
  String get anStatusHoldingBack => 'Bremst dich';

  @override
  String get anGuideline => 'Richtwert';

  @override
  String get anGuidelineNote =>
      'Ein Richtwert, keine Note: Die Forschung gibt dafür keinen festen Standard vor.';

  @override
  String anInWeeks(String weeks) {
    return 'In den Wochen $weeks';
  }

  @override
  String anInWeek(String week) {
    return 'In Woche $week';
  }

  @override
  String get anInEveryWeek => 'In jeder Woche';

  @override
  String anSets(num count, String value) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$value Sätze',
      one: '$value Satz',
    );
    return '$_temp0';
  }

  @override
  String anDays(num count, String value) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$value Tage',
      one: '$value Tag',
    );
    return '$_temp0';
  }

  @override
  String anMinutes(String minutes) {
    return '$minutes min';
  }

  @override
  String anNotClassified(String names) {
    return 'Noch keiner Bewegung zugeordnet: $names. Sie zählen für die Muskeln, nicht für Bewegungsmuster oder Balance.';
  }

  @override
  String get anCheckKeyLift => 'Hauptübungen';

  @override
  String get anCheckMuscleVolume => 'Sätze pro Woche';

  @override
  String get anCheckMuscleFrequency => 'Trainingstage pro Muskel';

  @override
  String get anCheckMovementPatterns => 'Bewegungsmuster';

  @override
  String get anCheckPushPull => 'Push und Pull';

  @override
  String get anCheckQuadHinge => 'Beine: Knie und Hüfte';

  @override
  String get anCheckRepRange => 'Wdh.-Bereiche';

  @override
  String get anCheckBackToBack => 'Tage in Folge';

  @override
  String get anCheckSessionMuscle => 'Sätze pro Muskel und Einheit';

  @override
  String get anCheckSessionWorkload => 'Umfang der Einheit';

  @override
  String get anCheckSessionTime => 'Dauer der Einheit';

  @override
  String get anCheckProgression => 'Progression';

  @override
  String get anCheckDeload => 'Leichtere Wochen';

  @override
  String get anCheckEffort => 'Anstrengungsziele';

  @override
  String get anSectionFindings => 'Das solltest du ansehen';

  @override
  String get anSectionOnTarget => 'Im Ziel';

  @override
  String get anSectionWeeks => 'Wochen';

  @override
  String get anWeeksHint =>
      'Sätze pro Woche, Woche für Woche. Tippe auf eine Woche, um sie zu prüfen.';

  @override
  String anWeekShort(String week) {
    return 'W$week';
  }

  @override
  String get anWeekLighter => 'Leichter';

  @override
  String anShowingWeek(String week) {
    return 'Woche $week';
  }

  @override
  String get anSectionVolume => 'Wochensätze pro Muskel';

  @override
  String get anVolumeHint =>
      'Hinterlegt: der Bereich für dein Ziel. Tippe auf einen Muskel, um zu sehen, was ihn trainiert.';

  @override
  String get anSectionGrid => 'Muskeln nach Tag';

  @override
  String get anGridHint =>
      'Sätze jedes Muskels an jedem Tag. Umrandet: hart an zwei Tagen in Folge.';

  @override
  String get anSectionFigure => 'Sätze am Körper';

  @override
  String get anSectionBalance => 'Balance';

  @override
  String get anBalancePush => 'Push';

  @override
  String get anBalancePull => 'Pull';

  @override
  String get anBalanceKnee => 'Knie';

  @override
  String get anBalanceHip => 'Hüfte';

  @override
  String anBalanceRange(String min, String max, String first, String second) {
    return 'Richtwert: $second beim $min- bis $max-Fachen von $first';
  }

  @override
  String get anSectionPatterns => 'Bewegungsmuster';

  @override
  String get anPatternMissing => 'Keine';

  @override
  String get anSectionReps => 'Wdh.-Bereiche';

  @override
  String get anRepsHeavy => 'Schwer 1–5';

  @override
  String get anRepsModerate => 'Mittel 6–12';

  @override
  String get anRepsLight => 'Leicht 13+';

  @override
  String get anSectionTime => 'Dauer der Einheit';

  @override
  String anTimeBudget(String minutes) {
    return 'Deine Einheiten: $minutes min';
  }

  @override
  String get anTimeNoBudget =>
      'Speichere dein Trainingsprofil, um die Einheiten mit deiner Zeit abzugleichen.';

  @override
  String anDrillTarget(String min, String max) {
    return 'Bereich für dein Ziel: $min–$max Sätze pro Woche';
  }

  @override
  String anDrillEmpty(String muscle) {
    return 'Nichts in diesem Plan trainiert diesen Muskel: $muscle.';
  }

  @override
  String get anDrillHelper => 'Hilfsmuskeln zählen als Teil eines Satzes.';

  @override
  String anDrillPerWeek(String sets) {
    return '$sets pro Woche';
  }

  @override
  String get anPatternSquat => 'Kniebeuge';

  @override
  String get anPatternHinge => 'Hip Hinge';

  @override
  String get anPatternHorizontalPush => 'Horizontales Drücken';

  @override
  String get anPatternVerticalPush => 'Überkopfdrücken';

  @override
  String get anPatternHorizontalPull => 'Rudern';

  @override
  String get anPatternVerticalPull => 'Vertikales Ziehen';

  @override
  String get anLiftSquat => 'Kniebeuge';

  @override
  String get anLiftBench => 'Bankdrücken';

  @override
  String get anLiftDeadlift => 'Kreuzheben';

  @override
  String get anLiftOverhead => 'Überkopfdrücken';

  @override
  String anVolumeTitle(String muscle, String sets) {
    return '$muscle: $sets pro Woche';
  }

  @override
  String anVolumeLow(String min, String max) {
    return 'Unter den $min–$max Sätzen pro Woche, die zu deinem Ziel passen. Bis etwa dorthin bringt jeder weitere Wochensatz mehr Wachstum.';
  }

  @override
  String get anVolumeMissing => 'Nichts im Plan trainiert ihn direkt.';

  @override
  String anVolumeHigh(String min, String max) {
    return 'Über den $min–$max Sätzen pro Woche, die zu deinem Ziel passen. Mehr bringt selten Wachstum und kostet Erholung.';
  }

  @override
  String anFrequencyTitle(String muscle, String days) {
    return '$muscle: $days pro Woche';
  }

  @override
  String anFrequencyBody(String days) {
    return 'Verteilt auf mindestens $days pro Woche bringen dieselben Sätze mehr.';
  }

  @override
  String anSessionMuscleTitle(String muscle, String sets, String day) {
    return '$muscle: $sets ($day)';
  }

  @override
  String anSessionMuscleBody(String sets) {
    return 'Mehr als etwa $sets für einen Muskel pro Einheit bringen kaum noch etwas.';
  }

  @override
  String anBackToBackTitle(String muscle, String day, String nextDay) {
    return '$muscle: $day und $nextDay';
  }

  @override
  String anBackToBackSameTitle(String muscle, String day) {
    return '$muscle: $day, zwei Tage in Folge';
  }

  @override
  String anBackToBackBody(String sets, String nextSets) {
    return '$sets und $nextSets an Tagen in Folge lassen wenig Zeit zum Erholen.';
  }

  @override
  String anPatternTitle(String pattern) {
    return 'Fehlt: $pattern';
  }

  @override
  String get anPatternBody =>
      'Ein Plan, der die Grundbewegungen abdeckt, trainiert den Körper gleichmäßig.';

  @override
  String anPushPullTitle(String push, String pull) {
    return 'Push $push · Pull $pull pro Woche';
  }

  @override
  String get anPushPullBody =>
      'Ein gängiger Richtwert ist etwa so viel Ziehen wie Drücken.';

  @override
  String anQuadHingeTitle(String quad, String hinge) {
    return 'Knie $quad · Hüfte $hinge pro Woche';
  }

  @override
  String get anQuadHingeBody =>
      'Ein gängiger Richtwert hält Hüftarbeit (Hip Hinges, Beinbeugen) nah an der Kniearbeit (Kniebeugen, Ausfallschritte, Beinstrecken).';

  @override
  String anRepsHeavyTitle(String share) {
    return '$share % der Sätze haben 1–5 Wdh.';
  }

  @override
  String get anRepsHeavyBody =>
      'Für dein Ziel sind bei den meisten Sätzen 6 oder mehr Wdh. am besten. Sehr schwere Sätze kosten bei gleichem Wachstum mehr Erholung.';

  @override
  String get anRepsNoHeavyTitle =>
      'Keine schweren Sätze bei den großen Übungen';

  @override
  String anRepsFewHeavyTitle(String share) {
    return '$share % schwere Sätze bei den großen Übungen';
  }

  @override
  String get anRepsStrengthBody =>
      'Kraft wächst am meisten, wenn du schwere Sätze mit 1–5 Wdh. bei den Übungen übst, in denen du stärker werden willst.';

  @override
  String anKeyLiftMissingTitle(String lift) {
    return 'Fehlt: $lift';
  }

  @override
  String get anKeyLiftMissingBody =>
      'Um in einer Übung stärker zu werden, muss der Plan sie üben.';

  @override
  String anKeyLiftTitle(String lift, String sets, String days) {
    return '$lift: $sets, $days pro Woche';
  }

  @override
  String anKeyLiftBody(String sets, String days) {
    return 'Für mehr Kraft: etwa $sets der Übung pro Woche, verteilt auf $days oder mehr.';
  }

  @override
  String anWorkloadTitle(String day, String sets) {
    return '$day: $sets';
  }

  @override
  String anWorkloadBody(String sets) {
    return 'Mehr als etwa $sets pro Einheit: Fokus und Einsatz lassen am Ende nach.';
  }

  @override
  String anTimeTitle(String day, String minutes) {
    return '$day: etwa $minutes';
  }

  @override
  String anTimeBody(String minutes) {
    return 'Länger als die Zeit, die du pro Einheit hast: $minutes.';
  }

  @override
  String get anProgressionTitle => 'Jede Woche ist gleich';

  @override
  String get anProgressionBody =>
      'Von Woche zu Woche ändert sich nichts, und keine Progressionsregel ist gesetzt. Der Plan sagt also nie, wann mehr Gewicht oder Wdh. dran sind.';

  @override
  String anDeloadMissingTitle(String weeks) {
    return '$weeks Wochen ohne leichtere Woche';
  }

  @override
  String get anDeloadMissingBody =>
      'Ab und zu eine leichtere Woche baut Müdigkeit ab, damit sich die harten Wochen weiter lohnen.';

  @override
  String anDeloadHeavyTitle(String week) {
    return 'Woche $week ist kaum leichter';
  }

  @override
  String anDeloadHeavyBody(String share) {
    return 'Sie behält $share % der Sätze einer normalen Woche bei gleicher Anstrengung.';
  }

  @override
  String get anEffortTitle => 'Keine Anstrengungsziele';

  @override
  String get anEffortBody =>
      'Kein Satz sagt, wie hart er sein soll. Die Wochen können also nicht sagen, wann du Gas gibst und wann du rausnimmst.';

  @override
  String get anOnTargetBody => 'Hier gibt es nichts zu ändern.';

  @override
  String anFixAddSets(String sets, String muscle) {
    return '$muscle: etwa $sets pro Woche hinzufügen.';
  }

  @override
  String anFixRemoveSets(String sets, String muscle) {
    return '$muscle: etwa $sets pro Woche herausnehmen.';
  }

  @override
  String anFixSpread(String muscle, String days) {
    return '$muscle: auf $days pro Woche verteilen, also einige Sätze auf einen anderen Tag legen.';
  }

  @override
  String anFixMoveSets(String sets, String muscle, String day) {
    return '$muscle: etwa $sets auf einen anderen Tag verschieben (jetzt $day).';
  }

  @override
  String anFixSpaceDays(String day, String nextDay, String muscle) {
    return 'Leg einen Ruhetag zwischen $day und $nextDay oder nimm diesen Muskel von einem der beiden: $muscle.';
  }

  @override
  String anFixSpaceSameDay(String day, String muscle) {
    return 'Leg einen Ruhetag zwischen $day und den nächsten gleichen Tag oder nimm diesen Muskel von einem der beiden: $muscle.';
  }

  @override
  String get anFixPatternSquat =>
      'Füge Kniebeugen, Beinpresse oder Ausfallschritte hinzu.';

  @override
  String get anFixPatternHinge =>
      'Füge Rumänisches Kreuzheben, Hip Thrusts oder Rückenstrecken hinzu.';

  @override
  String get anFixPatternHorizontalPush =>
      'Füge Bankdrücken, Liegestütze oder Brustpresse hinzu.';

  @override
  String get anFixPatternVerticalPush => 'Füge Überkopfdrücken hinzu.';

  @override
  String get anFixPatternHorizontalPull => 'Füge Rudern hinzu.';

  @override
  String get anFixPatternVerticalPull => 'Füge Klimmzüge oder Latzug hinzu.';

  @override
  String anFixMorePull(String sets) {
    return 'Füge pro Woche etwa $sets Rudern oder Latzug hinzu.';
  }

  @override
  String anFixMorePush(String sets) {
    return 'Füge pro Woche etwa $sets Drücken oder Liegestütze hinzu.';
  }

  @override
  String anFixMoreKnee(String sets) {
    return 'Füge pro Woche etwa $sets Kniebeugen, Ausfallschritte oder Beinstrecken hinzu.';
  }

  @override
  String anFixMoreHip(String sets) {
    return 'Füge pro Woche etwa $sets Hip Hinges oder Beinbeugen hinzu.';
  }

  @override
  String get anFixModerateReps => 'Leg einige Sätze auf 6–12 Wdh.';

  @override
  String get anFixHeavyReps =>
      'Mach einige Sätze der großen Übungen schwer: 1–5 Wdh.';

  @override
  String get anFixLightReps =>
      'Füge einige leichtere Sätze mit 13–20 Wdh. hinzu.';

  @override
  String anFixTrimSets(String sets, String day) {
    return '$day: etwa $sets kürzen oder auf zwei Tage aufteilen.';
  }

  @override
  String anFixTrimMinutes(String minutes, String day) {
    return '$day: etwa $minutes kürzen, mit weniger Sätzen oder kürzeren Pausen.';
  }

  @override
  String get anFixLiftSquat => 'Füge Kniebeugen oder eine nahe Variante hinzu.';

  @override
  String get anFixLiftBench =>
      'Füge Bankdrücken oder eine nahe Variante hinzu.';

  @override
  String get anFixLiftDeadlift =>
      'Füge Kreuzheben oder eine nahe Variante hinzu.';

  @override
  String get anFixLiftOverhead =>
      'Füge Überkopfdrücken oder eine nahe Variante hinzu.';

  @override
  String anFixLiftSets(String sets, String exercise) {
    return '$exercise: auf etwa $sets pro Woche steigern.';
  }

  @override
  String anFixLiftDays(String exercise, String days) {
    return '$exercise: $days pro Woche trainieren.';
  }

  @override
  String get anFixProgression =>
      'Setz eine Progressionsregel oder mach spätere Wochen etwas härter.';

  @override
  String anFixDeload(String weeks) {
    return 'Plane etwa alle $weeks Wochen eine leichtere Woche.';
  }

  @override
  String anFixLightenDeload(String week) {
    return 'Streich in Woche $week etwa ein Drittel der Sätze oder hör weiter vor dem Muskelversagen auf.';
  }

  @override
  String get anFixEffort =>
      'Setz Wdh. in Reserve bei den wichtigsten Arbeitssätzen.';

  @override
  String get anSectionSessionVolume => 'Sätze pro Muskel';

  @override
  String get anSessionVolumeHint =>
      'Sätze jedes Muskels in dieser Einheit. Hinterlegt: bis dorthin, wo mehr Sätze in einer Einheit kaum noch etwas bringen.';

  @override
  String get anWeeksLegend => 'Blasse Balken sind leichtere Wochen.';

  @override
  String anDrillTitle(String muscle, String sets) {
    return '$muscle: $sets pro Woche';
  }

  @override
  String get choiceStepperHint => 'Zum Ändern nach oben oder unten wischen';

  @override
  String get choiceFilter => 'Filter';

  @override
  String choiceFilterLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Filter, $count an',
      one: 'Filter, 1 an',
      zero: 'Filter',
    );
    return '$_temp0';
  }

  @override
  String get choiceShowing => 'Angezeigt';

  @override
  String get choiceReset => 'Zurücksetzen';

  @override
  String get choicePrevious => 'Zurück';

  @override
  String get choiceNext => 'Weiter';

  @override
  String get choiceRangeLightest => 'Leichtestes';

  @override
  String get choiceRangeHeaviest => 'Schwerstes';

  @override
  String get choiceRangeStep => 'In Schritten von';

  @override
  String get choiceRangeAlsoHas => 'Außerdem';

  @override
  String get choiceRangeAdd => 'Gewicht hinzufügen';

  @override
  String choiceRangeRemove(String weight) {
    return '$weight entfernen';
  }

  @override
  String get gymWeightsRange => 'Bereich';

  @override
  String get gymWeightsPickEach => 'Einzeln wählen';

  @override
  String gymDumbbellPairs(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Paar',
      one: '1 Paar',
    );
    return '$_temp0';
  }

  @override
  String gymKettlebellCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Kettlebells',
      one: '1 Kettlebell',
    );
    return '$_temp0';
  }

  @override
  String get gymKettlebellHowMany => 'Wie viele von jeder';

  @override
  String gymWeightTimes(int count) {
    return '×$count';
  }

  @override
  String gymWeightCountOf(String weight) {
    return 'Anzahl von $weight';
  }

  @override
  String get puAvailable => 'Update verfügbar';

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
    return '$program aktualisieren';
  }

  @override
  String get puStays =>
      'Eingetragene Workouts, deine Notizen und von dir gesetzte Videos bleiben. Getauschte Übungen bleiben und bekommen die neuen Sätze.';

  @override
  String get puStaysEdited =>
      'Deine eigenen Änderungen an diesem Plan bleiben. Ebenso eingetragene Workouts, deine Notizen und von dir gesetzte Videos. Getauschte Übungen bleiben und bekommen die neuen Sätze.';

  @override
  String get puLosesEdits =>
      'Deine Kopie und die neue Version lassen sich nicht zusammenführen. Das Update ersetzt deine eigenen Änderungen am Plan. Eingetragene Workouts, deine Notizen, von dir gesetzte Videos und getauschte Übungen, die noch im Plan sind, bleiben.';

  @override
  String get puOwn => 'Nicht in der neuen Version';

  @override
  String get puOwnHint => 'Angehakte Übungen bleiben in deinem Plan.';

  @override
  String get puChanges => 'Was sich ändert';

  @override
  String get puChangesHint =>
      'Nimm bei einer Übung den Haken weg, um sie zu lassen, wie sie ist.';

  @override
  String get puNoChanges =>
      'Keine Übung, kein Satz und keine Notiz liest sich anders.';

  @override
  String get puUpdate => 'Programm aktualisieren';

  @override
  String get puReplace => 'Meine Version ersetzen';

  @override
  String get puReplaceTitle => 'Deine Version ersetzen?';

  @override
  String puReplaceBody(String program) {
    return 'Deine eigenen Änderungen an $program gehen verloren. Das lässt sich nicht rückgängig machen.';
  }

  @override
  String get puKeep => 'Meine Version behalten';

  @override
  String puUpdated(String program) {
    return '$program aktualisiert';
  }

  @override
  String get puNotUpdated =>
      'Der Plan hat sich inzwischen geändert. Nichts wurde aktualisiert.';

  @override
  String get puEveryWeek => 'Jede Woche';

  @override
  String puWeeks(int count, String weeks) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Wochen $weeks',
      one: 'Woche $weeks',
    );
    return '$_temp0';
  }

  @override
  String puFromTo(String what, String from, String to) {
    return '$what $from → $to';
  }

  @override
  String get puWeekCount => 'Wochen';

  @override
  String get puPercent => '% des 1RM';

  @override
  String get puReps => 'Wdh.';

  @override
  String get puWarmups => 'Aufwärmsätze';

  @override
  String get puRest => 'Pause';

  @override
  String get puAdded => 'Hinzugefügt';

  @override
  String get puRemoved => 'Entfernt';

  @override
  String puReplacedBy(String exercise) {
    return 'Ersetzt durch $exercise';
  }

  @override
  String get puRestChanged => 'Pausen ändern sich';

  @override
  String get puWarmupsChanged => 'Aufwärmsätze ändern sich';

  @override
  String get puTechniqueChanged => 'Technik des letzten Satzes ändert sich';

  @override
  String get puSubstitutesChanged => 'Alternativen ändern sich';

  @override
  String get puOtherChanged =>
      'Reihenfolge, Supersätze oder Eingabe ändern sich';

  @override
  String puNotes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Die Notizen zu $count Übungen sind neu formuliert.',
      one: 'Die Notiz zu 1 Übung ist neu formuliert.',
    );
    return '$_temp0';
  }

  @override
  String puVideos(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Die Videos von $count Übungen ändern sich.',
      one: 'Das Video von 1 Übung ändert sich.',
    );
    return '$_temp0';
  }

  @override
  String puRenamed(String from, String to) {
    return '$from heißt jetzt $to.';
  }

  @override
  String bpWeekPager(String unit, int week, int total) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'Zyklus',
      'other': 'Woche',
    });
    return '$_temp0 $week von $total';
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
  String get chartRangeAll => 'Alle';

  @override
  String get bodyChartRangeTooFew =>
      'Weniger als zwei Messungen in diesem Zeitraum. Wähle einen längeren.';

  @override
  String get libFilterShow => 'Zeigen';

  @override
  String libFilterOnlyGym(String gym) {
    return 'Nur, was dieses Gym hat: $gym';
  }

  @override
  String libFilterGymHides(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Blendet $count Übungen aus',
      one: 'Blendet 1 Übung aus',
      zero: 'Blendet hier nichts aus',
    );
    return '$_temp0';
  }

  @override
  String thProgramSpot(String unit, String program, int week, int day) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'Zyklus',
      'other': 'Woche',
    });
    return '$program · $_temp0 $week · Tag $day';
  }

  @override
  String thProgramDay(String program, int day) {
    return '$program · Tag $day';
  }

  @override
  String thWeekDay(String unit, int week, int day) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'Zyklus',
      'other': 'Woche',
    });
    return '$_temp0 $week · Tag $day';
  }

  @override
  String get thPlannedEyebrow => 'Heute geplant';

  @override
  String thAboutMinutes(int minutes) {
    return 'etwa $minutes min';
  }

  @override
  String thMoreExercises(int count) {
    return 'und $count weitere';
  }

  @override
  String thAlsoToday(String what) {
    return 'Heute auch: $what';
  }

  @override
  String get thDoSomethingElse => 'Etwas anderes machen';

  @override
  String get thTrainAnyway => 'Trotzdem trainieren';

  @override
  String get thStart => 'Start';

  @override
  String thInsteadOf(String name) {
    return 'Statt $name';
  }

  @override
  String get thInsteadOfRest => 'Am Ruhetag trainieren';

  @override
  String thStaysPlanned(String name) {
    return '$name bleibt geplant, außer du lässt es aus.';
  }

  @override
  String get thOptSmart => 'Smartes Workout';

  @override
  String get thOptSmartBody => 'Für heute gemacht, aus dem, was erholt ist';

  @override
  String get thOptRoutine => 'Eine Routine';

  @override
  String get thOptRoutineNone => 'Erstelle eine oder starte mit einer Vorlage';

  @override
  String get thOptOtherDay => 'Ein anderer Tag dieser Woche';

  @override
  String get thOptCardio => 'Cardio';

  @override
  String get thOptCardioBody => 'Laufen, Radfahren, Rudern und mehr';

  @override
  String get thOptEmpty => 'Leeres Workout';

  @override
  String get thOptEmptyBody => 'Füge Übungen unterwegs hinzu';

  @override
  String get thOptSkip => 'Diesen Tag auslassen';

  @override
  String thAndMore(String names, int count) {
    return '$names und $count weitere';
  }

  @override
  String get thInProgress => 'Läuft';

  @override
  String thExercisesOf(int done, int total) {
    return '$done von $total Übungen';
  }

  @override
  String thSetsOf(int done, int total) {
    return '$done von $total Sätzen';
  }

  @override
  String get thNext => 'Danach';

  @override
  String thElapsed(int minutes) {
    return '$minutes min';
  }

  @override
  String get thEndWorkout => 'Workout beenden';

  @override
  String get thEndTitle => 'Dieses Workout beenden?';

  @override
  String get thEndBody =>
      'Was du eingetragen hast, bleibt. In der Zusammenfassung kannst du es noch bearbeiten.';

  @override
  String get thEndConfirm => 'Workout beenden';

  @override
  String get dsDoneToday => 'Heute erledigt';

  @override
  String dsTotal(String facts) {
    return 'Gesamt: $facts';
  }

  @override
  String dsSessions(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Einheiten',
      one: '1 Einheit',
    );
    return '$_temp0';
  }

  @override
  String dsRecords(int count, String names) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Rekorde',
      one: '1 Rekord',
    );
    return '$_temp0: $names';
  }

  @override
  String thUpNext(String when) {
    return 'Als Nächstes · $when';
  }

  @override
  String get thRestEyebrow => 'Ruhetag';

  @override
  String get thRestTitle => 'Erhol dich und komm stärker zurück';

  @override
  String get thRestBody =>
      'Erholung gehört zum Training. Schlaf und ein Spaziergang helfen mehr als eine zusätzliche Einheit.';

  @override
  String get thPartLegs => 'Beine';

  @override
  String get thPartPush => 'Brust, Schultern, Trizeps';

  @override
  String get thPartPull => 'Rücken und Bizeps';

  @override
  String get thReadyFresh => 'erholt';

  @override
  String get thReadyAlmost => 'fast erholt';

  @override
  String get thReadyToday => 'später heute bereit';

  @override
  String get thReadyTomorrow => 'morgen bereit';

  @override
  String thReadyOn(String weekday) {
    return 'bereit am $weekday';
  }

  @override
  String get thNothingEyebrow => 'Heute nichts geplant';

  @override
  String get thNothingTitle => 'Trainiere, wenn dir danach ist';

  @override
  String get thStartSmart => 'Smartes Workout starten';

  @override
  String thSmartAbout(String title, int minutes) {
    return '$title · etwa $minutes min';
  }

  @override
  String get thRoutinesTitle => 'Oder eine deiner Routinen';

  @override
  String thAllRoutines(int count) {
    return 'Alle $count';
  }

  @override
  String get thStartEmpty => 'Leeres Workout starten';

  @override
  String get thWelcome => 'Willkommen';

  @override
  String get thFirstTitle => 'Zeit für dein erstes Workout';

  @override
  String get thFirstBody =>
      'Wähle ein fertiges Programm, und „Heute“ zeigt dir jeden Tag, was dran ist.';

  @override
  String get thPickProgram => 'Programm wählen';

  @override
  String thCycleWorkouts(int done, int planned) {
    String _temp0 = intl.Intl.pluralLogic(
      planned,
      locale: localeName,
      other: '$done von $planned Workouts in diesem Zyklus',
      one: '$done von 1 Workout in diesem Zyklus',
    );
    return '$_temp0';
  }

  @override
  String thLiftingDays(int done, int planned) {
    return '$done von $planned Krafttagen';
  }

  @override
  String thLiftingDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Krafttage',
      one: '1 Krafttag',
    );
    return '$_temp0';
  }

  @override
  String thCardioOf(int done, int target) {
    return '$done von $target min Cardio';
  }

  @override
  String thCardioMinutes(int minutes) {
    return '$minutes min Cardio';
  }

  @override
  String get thLegsRecovering => 'Beine in Erholung';

  @override
  String get thLegsFresh => 'Beine erholt';

  @override
  String get thUpperRecovering => 'Oberkörper in Erholung';

  @override
  String get thUpperFresh => 'Oberkörper erholt';

  @override
  String thStripDay(String day, String state) {
    return '$day: $state';
  }

  @override
  String get thStripTrained => 'trainiert';

  @override
  String get thStripLifting => 'Krafttraining geplant';

  @override
  String get thStripCardio => 'Cardio geplant';

  @override
  String get thStripFree => 'nichts geplant';

  @override
  String get cardioYourWeek => 'Deine Woche';

  @override
  String get cardioWeeklyTarget => 'Wochenziel';

  @override
  String get cardioTargetNone => 'Keins';

  @override
  String get cardioNoCardioPlanned => 'Kein Cardio für dich geplant';

  @override
  String get cardioAfterLifting => 'Nach dem Krafttraining';

  @override
  String get cardioAfterLiftingHint =>
      'Ein kurzer, lockerer Block zum Abschluss eines Krafttags';

  @override
  String get cardioStandalone => 'Eigene Einheiten';

  @override
  String get cardioStandaloneHint => 'An Tagen ohne Krafttraining';

  @override
  String get cardioShapeLength => 'Länge';

  @override
  String get cardioShapeActivity => 'Aktivität';

  @override
  String cardioSettingsRowSubtitle(int minutes, String shapes) {
    return '$minutes min pro Woche · $shapes';
  }

  @override
  String get cardioShapesBoth => 'nach dem Krafttraining + eigene Einheiten';

  @override
  String get cardioShapesAfter => 'nach dem Krafttraining';

  @override
  String get cardioShapesStandalone => 'eigene Einheiten';

  @override
  String get cardioSettingsRowNone => 'Kein Cardio geplant';

  @override
  String get wpReasonAfterLifting =>
      'Lockerer Ausklang nach dem Krafttraining: Du bist schon warm, also ohne Aufwärmen.';

  @override
  String get cardioWhyAfterLifting =>
      'Ein kurzer, lockerer Block nach dem heutigen Krafttraining: ohne Aufwärmen, direkt in Zone 2.';

  @override
  String wpPlusCardio(int minutes) {
    return '+ $minutes min Cardio';
  }

  @override
  String get daWhyAfterLifting =>
      'Dein lockerer Block nach dem Krafttraining steht noch aus.';

  @override
  String get gymWeightBands => 'Widerstandsbänder';

  @override
  String get gymBandsUnlisted => 'Nicht aufgelistet · jede Farbe';

  @override
  String gymBandsSummary(int count, String from, String to) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Bänder',
      one: '1 Band',
    );
    return '$_temp0 · $from bis $to';
  }

  @override
  String get gymBandsHint =>
      'Leichtestes zuerst. Zum Umordnen ziehen: Diese Reihenfolge geht vom leichtesten zum schwersten.';

  @override
  String get gymBandsEmpty =>
      'Keine Bänder aufgelistet. Sätze nutzen einfache Farben, bis du deine auflistest.';

  @override
  String get gymBandsStartPower => 'Powerbänder';

  @override
  String get gymBandsStartMini => 'Minibänder';

  @override
  String get gymBandsStartFrom => 'Mit einer üblichen Auswahl starten';

  @override
  String get gymBandAdd => 'Band hinzufügen';

  @override
  String get gymBandsSort => 'Nach Widerstand sortieren';

  @override
  String get gymBandsClear => 'Liste leeren';

  @override
  String gymBandEdit(String band) {
    return '$band bearbeiten';
  }

  @override
  String get gymBandColour => 'Farbe';

  @override
  String get gymBandName => 'Name';

  @override
  String get gymBandNameHint => 'Optional, z. B. Leicht oder 41 mm';

  @override
  String gymBandResistance(String unit) {
    return 'Widerstand ($unit)';
  }

  @override
  String get gymBandResistanceHint =>
      'Optional. Bänder werden mit einem Bereich verkauft; ein Wert reicht.';

  @override
  String get gymBandFrom => 'Von';

  @override
  String get gymBandTo => 'Bis';

  @override
  String get gymBandCount => 'Anzahl';

  @override
  String get gymBandRemove => 'Band entfernen';

  @override
  String gymBandRange(String from, String to) {
    return '$from–$to';
  }

  @override
  String get choiceGymBands => 'Bänder dieses Gyms';

  @override
  String get choiceGymBandsAssist => 'Bänder des Gyms als Hilfe';

  @override
  String get choiceGymBandsResist => 'Bänder des Gyms als Last';

  @override
  String get choiceGymBandsHelp =>
      'Jeder Satz wählt eins der Bänder des Gyms, in dem du trainierst, vom leichtesten zum schwersten. Ein Gym ohne aufgelistete Bänder bietet einfache Farben.';

  @override
  String get bandRoleTitle => 'Das Band';

  @override
  String get bandRoleAssists => 'Hilft';

  @override
  String get bandRoleResists => 'Ist die Last';

  @override
  String get bandRoleAssistsHelp =>
      'Ein leichteres Band ist schwerer; ohne Band ist es am schwersten.';

  @override
  String get bandRoleResistsHelp =>
      'Ein stärkeres Band ist schwerer. Ein Band pro Satz.';

  @override
  String get bandTarget => 'Zielband';

  @override
  String get bandTargetNone => 'Keins';

  @override
  String bandTargetSummary(String band) {
    return 'Band $band';
  }

  @override
  String get choiceUseOwnList => 'Stattdessen eigene Liste nutzen';

  @override
  String bandEstimatedLoad(String weight) {
    return '≈ $weight geschätzt';
  }

  @override
  String get cardioPhaseHaptics => 'Bei Phasenwechsel vibrieren';

  @override
  String get cardioPhaseHapticsHint =>
      'Ein starkes Muster auf Handy und Apple Watch, wenn eine Cardio-Einheit in die nächste Phase wechselt.';

  @override
  String get cardioPhaseCues => 'Phasenwechsel zeigen und hören';

  @override
  String get cardioPhaseCuesHint =>
      'Ein Countdown von 3 Sekunden und ein Hinweis über den ganzen Bildschirm, mit dem Ton des Pausentimers.';

  @override
  String cardioPhaseOf(int phase, int phases) {
    return 'Phase $phase von $phases';
  }

  @override
  String cardioRoundOf(int round, int rounds) {
    return 'Runde $round von $rounds';
  }

  @override
  String get cardioPhaseLeft => 'übrig';

  @override
  String cardioPhaseThen(String phase) {
    return 'Danach $phase';
  }

  @override
  String get cardioPhaseLast => 'Letzte Phase';

  @override
  String get cardioPhaseByHand => 'Danach „Weiter“ antippen';

  @override
  String get cardioPhaseRestart => 'Phase neu starten';

  @override
  String get cardioPhaseRestarted => 'Phase neu gestartet';

  @override
  String get cardioPhaseTimeline => 'Einheit';

  @override
  String cardioPhaseToGo(String time) {
    return 'noch $time';
  }

  @override
  String get cardioPhaseNow => 'Jetzt';

  @override
  String cardioPhaseStartsIn(String phase) {
    return '$phase in';
  }

  @override
  String cardioPhaseStarted(String phase) {
    return 'Jetzt: $phase';
  }

  @override
  String get cardioLiveFullScreen => 'Vollbild';

  @override
  String get cardioLiveFullScreenHint =>
      'Zeit, Distanz und Puls werden beim Beenden im nächsten Satz gespeichert.';

  @override
  String get devicesHeartFrom => 'Puls von';

  @override
  String devicesHeartUsing(String device) {
    return 'Nutzt $device';
  }

  @override
  String devicesHeartFallback(String primary, String device) {
    return '$primary sendet nicht · nutzt $device';
  }

  @override
  String get devicesHeartNone => 'Es kommt kein Puls an';

  @override
  String get devicesHeartInUse => 'Genutzter Puls';

  @override
  String get tabWellness => 'Wellness';

  @override
  String get profileExercisesHint => 'Bibliothek, eigene Übungen, Videos';

  @override
  String get wlRowOff => 'Aus';

  @override
  String get wlRowOn => 'An';

  @override
  String wlRowOnWith(String store) {
    return 'An · $store';
  }

  @override
  String get wlPageOn => 'Alles an einem Ort';

  @override
  String get wlPageOff => 'Aus';

  @override
  String get wlMasterOnHint =>
      'Bereitschaft, Schlaf und Muskelkater unter „Heute“ und der Tab „Wellness“';

  @override
  String get wlMasterOffHint =>
      'Aus: keine Karte unter „Heute“ und kein Tab „Wellness“';

  @override
  String get wlGroupConnections => 'Verbindungen';

  @override
  String get wlGroupToday => 'Unter „Heute“';

  @override
  String get wlGroupTab => 'Im Tab „Wellness“';

  @override
  String get wlGroupSleep => 'Schlaf';

  @override
  String get wlGroupData => 'Daten';

  @override
  String get wlSyncHint =>
      'Schreibt Workouts und Körpergewicht; liest Schlaf- und Herzdaten';

  @override
  String get wlSyncHintOff =>
      'Schreibt weiter deine Workouts und dein Körpergewicht';

  @override
  String get wlAllowAction => 'Erlauben';

  @override
  String get wlSoreness => 'Muskelkater';

  @override
  String get wlSorenessHint => 'Muskeln, die sich noch erholen';

  @override
  String get wlScores => 'Scores für Bereitschaft und Schlaf';

  @override
  String get wlScoresHint => 'Aus blendet beide aus, auch unter „Heute“';

  @override
  String get wlTrainingLoad => 'Trainingslast';

  @override
  String get wlTrainingLoadHint =>
      'Die Belastungsanzeige und die Karte zur Trainingslast';

  @override
  String get wlShownWithActivity =>
      'Erscheint, wenn du Aktivitäten eingetragen oder importiert hast';

  @override
  String get wlMuscleRecovery => 'Muskelerholung';

  @override
  String get wlBiomarkers => 'Biomarker';

  @override
  String get wlBodyWeightOnly => 'Ohne Uhr nur das Körpergewicht';

  @override
  String get wlNeedsWatch => 'Braucht eine Uhr';

  @override
  String get wlSleepGoal => 'Schlafziel';

  @override
  String get wlSleepGoalBody =>
      'Wie viel Schlaf du dir für eine gewöhnliche Nacht vornimmst. Training und Schlafschuld kommen dazu.';

  @override
  String get wlSleepGoalSteps => 'Schritte von 15 min · 6 h bis 10 h';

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
  String get wlDone => 'Fertig';

  @override
  String get wlReadiness => 'Bereitschaft';

  @override
  String get wlSleep => 'Schlaf';

  @override
  String get wlStrain => 'Belastung';

  @override
  String get wlNoData => 'Keine Daten';

  @override
  String get wlNeedsAccess => 'Zugriff nötig';

  @override
  String get wlLearning => 'Lernt noch';

  @override
  String get wlNotScored => 'Noch kein Score';

  @override
  String wlAsleep(String time) {
    return 'Geschlafen $time';
  }

  @override
  String wlLearningCount(int nights, int total) {
    return '$nights/$total';
  }

  @override
  String get wlNoSleepLastNight => 'Keine Schlafdaten für letzte Nacht';

  @override
  String get wlNoSleepThatNight => 'Keine Schlafdaten für diese Nacht';

  @override
  String wlLearningOf(int nights, int total) {
    return 'Lernt, was für dich normal ist: $nights von $total Nächten';
  }

  @override
  String wlStrainPoints(int points) {
    String _temp0 = intl.Intl.pluralLogic(
      points,
      locale: localeName,
      other: '$points Lastpunkte',
      one: '$points Lastpunkt',
    );
    return '$_temp0';
  }

  @override
  String wlStrainSub(int points) {
    String _temp0 = intl.Intl.pluralLogic(
      points,
      locale: localeName,
      other: '$points Punkte',
      one: '$points Punkt',
    );
    return '$_temp0';
  }

  @override
  String get wlNothingYet => 'Heute noch nichts';

  @override
  String get wlRestDay => 'Ein Ruhetag';

  @override
  String get wlAddTitle => 'Schlaf und Bereitschaft hinzufügen';

  @override
  String get wlAddBody =>
      'Jeden Morgen ein Score für Bereitschaft und Schlaf, und an einem schwachen Tag ein leichteres Training zur Wahl.';

  @override
  String wlConnect(String store) {
    return '$store verbinden';
  }

  @override
  String get wlConnectNote =>
      'Nur lesen. In dein Konto geht es nur, wenn du das einschaltest.';

  @override
  String get wlNewTitle => 'Neu: Schlaf und Bereitschaft';

  @override
  String wlNewBody(String store) {
    return 'Deine Workouts werden schon mit $store synchronisiert. Erlaube Schlaf- und Herzdaten, und Sore Today bewertet deine Nacht und deinen Morgen.';
  }

  @override
  String get wlStatusCalibrating => 'Kalibrierung';

  @override
  String get wlStatusBelow => 'Unter Normal';

  @override
  String get wlStatusSteady => 'Stabil';

  @override
  String get wlStatusBuilding => 'Aufbau';

  @override
  String get wlStatusPushing => 'Hoch';

  @override
  String get wlStatusOverreaching => 'Überlastung';

  @override
  String get wlLineCalibrating =>
      'Lernt deine übliche Woche: Das dauert 4 Wochen und 8 Trainingstage.';

  @override
  String get wlLineBelow => 'Weniger als deine übliche Woche.';

  @override
  String get wlLineSteady => 'Du hältst dein Niveau.';

  @override
  String get wlLineBuilding =>
      'Etwas mehr als üblich: Daher kommt der Fortschritt.';

  @override
  String get wlLinePushing =>
      'Eine große Woche; achte auf Schlaf und Bereitschaft.';

  @override
  String get wlLineOverreaching => 'Weit über deiner üblichen Woche.';

  @override
  String wlLoadWeek(int points, String ratio) {
    String _temp0 = intl.Intl.pluralLogic(
      points,
      locale: localeName,
      other: '$points Punkte in 7 Tagen · ×$ratio deiner üblichen Woche',
      one: '$points Punkt in 7 Tagen · ×$ratio deiner üblichen Woche',
    );
    return '$_temp0';
  }

  @override
  String wlLoadWeekPlain(int points) {
    String _temp0 = intl.Intl.pluralLogic(
      points,
      locale: localeName,
      other: '$points Punkte in 7 Tagen',
      one: '$points Punkt in 7 Tagen',
    );
    return '$_temp0';
  }

  @override
  String wlUsualMark(int points) {
    return 'üblich $points';
  }

  @override
  String wlLiftingPoints(int points) {
    return 'Kraft $points';
  }

  @override
  String wlCardioPoints(int points) {
    return 'Cardio $points';
  }

  @override
  String wlLastNight(String from, String to) {
    return 'Letzte Nacht $from – $to';
  }

  @override
  String get wlHrv => 'HRV';

  @override
  String get wlNightHr => 'Nachtpuls';

  @override
  String get wlBreathing => 'Atmung';

  @override
  String get wlSpo2 => 'SpO₂';

  @override
  String get wlTemperature => 'Temperatur';

  @override
  String get wlTimeAsleep => 'Schlafdauer';

  @override
  String get wlBodyWeight => 'Körpergewicht';

  @override
  String get wlVo2max => 'VO₂ max';

  @override
  String get wlSteps => 'Schritte';

  @override
  String get wlActiveEnergy => 'Aktive Energie';

  @override
  String get wlTyped => 'eingetippt';

  @override
  String get wlStrainLoadTitle => 'Belastung und Trainingslast';

  @override
  String wlScaleLine(int points, int reads) {
    return 'Dein üblicher Trainingstag hat $points Punkte, ein solcher Tag ergibt also $reads.';
  }

  @override
  String get wlScaleDefault =>
      'Bis es 6 Trainingstage in 6 Wochen gibt, nutzt die Belastung eine Skala von 75: Ein Tag mit 75 Punkten ergibt 63.';

  @override
  String get wlStrainInfo =>
      'Belastung ist das Training des Tages in Lastpunkten: 3 für jeden Arbeitssatz, 1,5 für einen leichten, und jede Cardiominute nach ihrer Pulszone. Skaliert wird auf deinen üblichen Trainingstag, darum ergibt ein solcher Tag bei den meisten etwa 60.';

  @override
  String get wlLoadInfo =>
      'Die Trainingslast stellt die Lastpunkte der letzten 7 Tage deiner üblichen Woche gegenüber, den letzten 6 Wochen ÷ 6. Sie beschreibt die Woche; sie sagt nichts voraus.';

  @override
  String get wlSessions => 'Heute';

  @override
  String wlHardSets(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count harte Sätze × 3',
      one: '$count harter Satz × 3',
    );
    return '$_temp0';
  }

  @override
  String wlEasySets(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count leichte Sätze × 1,5',
      one: '$count leichter Satz × 1,5',
    );
    return '$_temp0';
  }

  @override
  String wlZoneMinutes(int minutes, int zone, String weight) {
    return '$minutes min in Zone $zone × $weight';
  }

  @override
  String wlCardioMinutes(int minutes, String weight) {
    return '$minutes min × $weight';
  }

  @override
  String get wlLoadPoints => 'Lastpunkte';

  @override
  String wlTotalPoints(int points) {
    return '= $points';
  }

  @override
  String get wlNoTraining => 'Kein Training an diesem Tag.';

  @override
  String wlLoadAgainst(int points, int usual) {
    String _temp0 = intl.Intl.pluralLogic(
      points,
      locale: localeName,
      other:
          '$points Punkte in den letzten 7 Tagen gegenüber $usual in einer üblichen Woche.',
      one:
          '$points Punkt in den letzten 7 Tagen gegenüber $usual in einer üblichen Woche.',
    );
    return '$_temp0';
  }

  @override
  String get wlSixWeeks => '6 Wochen';

  @override
  String get wlBlocks => '7-Tage-Blöcke';

  @override
  String get wlUsualWeek => 'Übliche Woche';

  @override
  String get wlLifting => 'Kraft';

  @override
  String get wlCardio => 'Cardio';

  @override
  String get wlSetsPerMuscle => 'Sätze pro Muskel';

  @override
  String get wlInProgress => 'unter „Fortschritt“';

  @override
  String get wlWorkout => 'Workout';

  @override
  String get wlSorenessOverline => 'MUSKELKATER';

  @override
  String wlRecovering(String muscles) {
    return 'In Erholung: $muscles';
  }

  @override
  String wlFromWorkouts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Aus deinen letzten $count Workouts',
      one: 'Aus deinem letzten Workout',
    );
    return '$_temp0';
  }

  @override
  String get wlExportNote =>
      'Die Datei enthält deine Gesundheitsdaten: Schlaf, Herz, Check-ins und Bereitschaft.';

  @override
  String get wlInfo => 'Was ist das?';

  @override
  String get ciOverline => 'CHECK-IN';

  @override
  String get ciPastOverline => 'KEIN CHECK-IN FÜR DIESEN TAG';

  @override
  String get ciThreeQuestions => 'Drei Fragen';

  @override
  String get ciQuestion => 'Wie fühlst du dich heute Morgen?';

  @override
  String ciPastQuestion(String weekday) {
    return 'Wie hast du dich am Morgen gefühlt ($weekday)?';
  }

  @override
  String get ciBody =>
      'Wie viel Muskelkater du hast, wie erholt und wie gestresst du bist.';

  @override
  String get ciBodyNight =>
      'Wie viel Muskelkater du hast, wie erholt und wie gestresst du bist, und wann du geschlafen hast.';

  @override
  String get ciCheckIn => 'Einchecken';

  @override
  String get ciNotToday => 'Heute nicht';

  @override
  String get ciAdd => 'Check-in hinzufügen';

  @override
  String get ciLeaveEmpty => 'Leer lassen';

  @override
  String get ciSheetTitle => 'Morgen-Check-in';

  @override
  String get ciTodayTitle => 'Check-in von heute';

  @override
  String ciAnsweredAt(String time) {
    return 'beantwortet $time';
  }

  @override
  String get ciChangeAnyTime => 'Du kannst ihn heute jederzeit ändern.';

  @override
  String get ciLastNight => 'Letzte Nacht';

  @override
  String get ciClear => 'Leeren';

  @override
  String get ciBedtime => 'Schlafenszeit';

  @override
  String get ciWakeTime => 'Aufwachzeit';

  @override
  String get ciSetTime => 'Eingeben';

  @override
  String get ciNightHint =>
      'Keine Nacht von der Uhr: Trag ein, wann du geschlafen hast, oder lass es.';

  @override
  String ciInBed(String time) {
    return '$time im Bett';
  }

  @override
  String get ciSleepQuality => 'Schlafqualität';

  @override
  String get ciQualityLow => '1 schlecht';

  @override
  String get ciQualityHigh => '5 super';

  @override
  String get ciSoreness => 'Muskelkater';

  @override
  String get ciSorenessLow => '1 keiner';

  @override
  String get ciSorenessHigh => '5 sehr stark';

  @override
  String get ciRested => 'Erholt';

  @override
  String get ciRestedQuestion => 'Wie erholt fühlst du dich?';

  @override
  String get ciRestedLow => '1 ausgelaugt';

  @override
  String get ciRestedHigh => '5 frisch';

  @override
  String get ciStress => 'Stress';

  @override
  String get ciStressLow => '1 ruhig';

  @override
  String get ciStressHigh => '5 sehr gestresst';

  @override
  String get ciHeart => 'Ruhepuls oder HRV';

  @override
  String get ciOptional => 'optional';

  @override
  String get ciRestingHr => 'Ruhepuls';

  @override
  String get ciBpm => 'bpm';

  @override
  String get ciHrv => 'HRV';

  @override
  String get ciMs => 'ms';

  @override
  String ciRange(int low, int high) {
    return '$low bis $high';
  }

  @override
  String get ciSave => 'Speichern';

  @override
  String get ciConfirmTitle => 'Stimmt das?';

  @override
  String ciConfirmShort(String from, String to, String length) {
    return '$from bis $to sind $length Schlaf. Unter einer Stunde ist selten: Prüf die Aufwachzeit.';
  }

  @override
  String ciConfirmLong(String from, String to, String length) {
    return '$from bis $to sind $length Schlaf. Über 14 Stunden ist selten: Prüf die Schlafenszeit.';
  }

  @override
  String get ciChange => 'Ändern';

  @override
  String get ciConfirmSave => 'Ja, speichern';

  @override
  String get ciAnswersTitle => 'Check-in von heute Morgen';

  @override
  String get ciPastAnswersTitle => 'Check-in von diesem Morgen';

  @override
  String ciOfFive(int value) {
    return '$value von 5';
  }

  @override
  String get ciOfFiveSuffix => ' von 5';

  @override
  String ciNightLine(String from, String to, String length) {
    return 'Eingetragene Nacht $from – $to, $length im Bett';
  }

  @override
  String ciQualityLine(String answer) {
    return 'Qualität $answer';
  }

  @override
  String ciTypedHr(int bpm) {
    return 'Ruhepuls $bpm bpm';
  }

  @override
  String ciTypedHrv(int ms) {
    return 'HRV $ms ms';
  }

  @override
  String ciYouSaid(String answer) {
    return 'Deine Antwort heute Morgen: $answer';
  }

  @override
  String get wlDailyCheckIn => 'Täglicher Check-in';

  @override
  String get wlDailyCheckInHint =>
      'Muskelkater, erholt, gestresst: jeden Morgen drei Tipps';

  @override
  String get wlCheckInShown => 'Check-in';

  @override
  String get wlCheckInShownHint => 'Die Antworten von heute Morgen';

  @override
  String wlSetUpBody(String store) {
    return 'Schalte es Schritt für Schritt ein: was du bekommst, die Verbindung mit $store, der Morgen-Check-in.';
  }

  @override
  String get wlSetUp => 'Wellness einrichten';

  @override
  String get wlSetUpNote =>
      'Früher gesammelte Daten bleiben, bis du sie löschst.';

  @override
  String wlDaysCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Tage',
      one: '$count Tag',
    );
    return '$_temp0';
  }

  @override
  String wlCheckInsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Check-ins',
      one: '$count Check-in',
    );
    return '$_temp0';
  }

  @override
  String wlStoredBoth(String days, String checkIns) {
    return '$days und $checkIns gespeichert';
  }

  @override
  String wlStoredOne(String what) {
    return '$what gespeichert';
  }

  @override
  String get wgWhatTitle => 'Trainiere nach deiner Erholung';

  @override
  String get wgWhatBody =>
      'Sore Today liest deine Nacht und dein Training und sagt dir jeden Morgen, wie hart es sein darf.';

  @override
  String get wgWhatToday => 'Bereitschaft und Muskelkater unter „Heute“';

  @override
  String get wgWhatTodayHint => 'Jeden Morgen, bevor du trainierst';

  @override
  String get wgWhatLighter =>
      'An schwächeren Tagen bietet „Heute“ gehaltene Gewichte, ein leichteres Training oder lockereres Cardio an';

  @override
  String get wgWhatLighterHint =>
      'Du entscheidest, und es gilt nur für diesen Tag';

  @override
  String get wgWhatTab => 'Der Tab „Wellness“';

  @override
  String get wgWhatTabHint => 'Schlaf, Belastung, Energie und deine Trends';

  @override
  String get wgTurnOn => 'Wellness einschalten';

  @override
  String get wgNotNow => 'Nicht jetzt';

  @override
  String get wgConnectBody =>
      'Deine Uhr oder dein Ring zeichnet schon auf, wie du schläfst. Sore Today liest das, um deine Nacht und deinen Morgen zu bewerten.';

  @override
  String get wgReadSleep => 'Schlaf';

  @override
  String get wgReadSleepHint => 'Phasen, Schlafdauer, Schlafenszeit';

  @override
  String get wgReadHeart => 'Herzfrequenzvariabilität und Nachtpuls';

  @override
  String get wgReadHeartHint => 'Gemessen an deinem Normalwert';

  @override
  String get wgReadBody => 'Atmung, SpO₂ und Temperatur';

  @override
  String get wgReadBodyHint => 'Nur zum Warnen, nie als Pluspunkte';

  @override
  String get wgWrites => 'Schreibt deine Workouts und dein Körpergewicht';

  @override
  String get wgWritesHint => 'Wie der Sync es schon tut';

  @override
  String wgConnectNote(String store) {
    return 'Nur lesen. Es bleibt auf diesem Handy, außer du lässt dein Konto es synchronisieren. $store fragt als Nächstes.';
  }

  @override
  String get wgCheckInTitle => 'Check jeden Morgen ein';

  @override
  String get wgCheckInBody =>
      'Wie viel Muskelkater, wie erholt, wie gestresst: drei kurze Fragen. Deine Uhr kann das nicht fühlen.';

  @override
  String get wgCheckInNote =>
      'Keine Uhr? Der Check-in fragt auch, wann du geschlafen hast.';

  @override
  String get wgTurnOnCheckIn => 'Einschalten';

  @override
  String get wgDoneTitle => 'Wellness ist an';

  @override
  String get wgDoneBody =>
      'Belastung und Trainingslast beginnen jetzt mit deinen Einträgen; deine Nächte und Check-ins werden ab heute gespeichert.';

  @override
  String get wgConnected => 'Verbunden';

  @override
  String get wgNotConnected => 'Nicht verbunden';

  @override
  String get wgMorningCheckIn => 'Morgen-Check-in';

  @override
  String get wgSorenessOnToday => 'Muskelkater unter „Heute“';

  @override
  String get wgTabAdded => 'In die Tableiste aufgenommen';

  @override
  String get wgWhere => 'Du kannst das alles unter Profil → Wellness ändern.';

  @override
  String get wgNewOverline => 'NEU';

  @override
  String get wgNewTitle => 'Neu: Wellness';

  @override
  String get wgNewBody =>
      'Hier jeden Morgen deine müden Muskeln, ein täglicher Check-in und der Tab „Wellness“ mit Belastung und Trainingslast.';

  @override
  String get wgSetItUp => 'Einrichten';

  @override
  String get wgNewNote => 'Etwa eine Minute. Später: Profil → Wellness.';

  @override
  String get slGreat => 'Super';

  @override
  String get slGood => 'Gut';

  @override
  String get slFair => 'Mittel';

  @override
  String get slPoor => 'Schlecht';

  @override
  String get slTimeAsleep => 'Schlafdauer';

  @override
  String get slEfficiency => 'Effizienz';

  @override
  String get slContinuity => 'Durchschlafen';

  @override
  String get slDeepSleep => 'Tiefschlaf';

  @override
  String get slRemSleep => 'REM-Schlaf';

  @override
  String get slDip => 'Pulsabfall';

  @override
  String get slBedtimeConsistency => 'Regelmäßige Schlafenszeit';

  @override
  String slWeight(String weight) {
    return '× $weight %';
  }

  @override
  String get slDeep => 'Tief';

  @override
  String get slRem => 'REM';

  @override
  String get slLight => 'Leicht';

  @override
  String get slAwake => 'Wach';

  @override
  String get slLoggedByYou => 'Von dir eingetragen';

  @override
  String slAsleepNeeded(String needed) {
    return 'Schlaf · $needed nötig';
  }

  @override
  String slInBedNeeded(String needed) {
    return 'im Bett · $needed nötig';
  }

  @override
  String slTonight(String time) {
    return 'Heute Nacht: $time';
  }

  @override
  String slDebt(String time) {
    return 'Schuld $time';
  }

  @override
  String slOfNeeded(String asleep, String needed) {
    return '$asleep von $needed nötig';
  }

  @override
  String slInBedOfNeeded(String inBed, String needed) {
    return '$inBed im Bett von $needed nötig';
  }

  @override
  String slEfficiencyValue(int percent) {
    return '$percent % deiner Zeit im Bett';
  }

  @override
  String slAwakenings(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count-mal aufgewacht',
      one: '$count-mal aufgewacht',
      zero: 'Nicht aufgewacht',
    );
    return '$_temp0';
  }

  @override
  String slOf(String value, String target) {
    return '$value von $target';
  }

  @override
  String slDipValue(int percent, int day, int night) {
    return '$percent %: $day bpm am Tag, $night in der Nacht';
  }

  @override
  String slAsleepAt(String time) {
    return 'Eingeschlafen um $time';
  }

  @override
  String slInBedAt(String time) {
    return 'Im Bett um $time';
  }

  @override
  String slNoUsualBedtime(String at) {
    return '$at. Eine übliche Schlafenszeit braucht 3 Nächte in einer Woche';
  }

  @override
  String slAtUsual(String at, String usual) {
    return '$at, wie üblich ($usual)';
  }

  @override
  String slAfterUsual(String at, int minutes, String usual) {
    return '$at, $minutes min später als üblich ($usual)';
  }

  @override
  String slBeforeUsual(String at, int minutes, String usual) {
    return '$at, $minutes min früher als üblich ($usual)';
  }

  @override
  String get slMissingStages =>
      'Für diese Nacht wurden keine Phasen aufgezeichnet, darum bleiben Tief- und REM-Schlaf außen vor.';

  @override
  String get slMissingDip =>
      'Ohne deinen Puls vom Vortag bleibt der Pulsabfall außen vor.';

  @override
  String get slMissingBedtime =>
      'Die regelmäßige Schlafenszeit zählt, sobald 3 der letzten 7 Nächte da sind.';

  @override
  String get slMissingRest => 'Die anderen Teile zählen mehr.';

  @override
  String get slQuality => 'Qualität';

  @override
  String slYouSaid(int quality) {
    return 'Deine Antwort: $quality von 5';
  }

  @override
  String get slBedtime => 'Schlafenszeit';

  @override
  String get slToday => 'Heute';

  @override
  String slBankShort(String time) {
    return '$time zu wenig in den letzten 7 Nächten';
  }

  @override
  String slBankAhead(String time) {
    return '$time im Plus in den letzten 7 Nächten';
  }

  @override
  String get slBankEven => 'Ausgeglichen in den letzten 7 Nächten';

  @override
  String get slBankCaption =>
      'Minuten gegenüber deinem Ziel, die neuesten rechts. Die letzten Nächte zählen am meisten; eine Schuld wird über mehrere Nächte abgebaut.';

  @override
  String slPlus(String time) {
    return '+ $time';
  }

  @override
  String get slYourGoal => 'Dein Ziel';

  @override
  String get slForTraining => 'Für das Training des Tages';

  @override
  String slPoints(int points) {
    String _temp0 = intl.Intl.pluralLogic(
      points,
      locale: localeName,
      other: '$points Punkte',
      one: '$points Punkt',
    );
    return '$_temp0';
  }

  @override
  String get slPayingBack => 'Schuld abbauen';

  @override
  String slQuarterOf(String time) {
    return 'ein Viertel von $time';
  }

  @override
  String get slChangeGoal => 'Schlafziel ändern';

  @override
  String get slLast14 => 'Letzte 14 Nächte';

  @override
  String slGoal(String goal) {
    return 'Ziel $goal';
  }

  @override
  String get slBank => 'Schlafkonto';

  @override
  String get slNeededTonight => 'Nötiger Schlaf heute Nacht';

  @override
  String get slNeededAfter => 'Nötiger Schlaf in der Nacht danach';

  @override
  String get slStages => 'Phasen';

  @override
  String get slContributors => 'Was zählt';

  @override
  String get slLastNight => 'Letzte Nacht';

  @override
  String get slInfo =>
      'Der Schlaf-Score bewertet deinen Hauptschlaf mit bis zu 100 gegenüber dem Schlaf, den du gebraucht hast: Schlafdauer, Effizienz, Aufwachen, Tief- und REM-Schlaf, wie weit dein Puls gefallen ist und wie nah du an deiner üblichen Zeit ins Bett gegangen bist. Eine Nacht, die du im Check-in einträgst, wird nach ihrer Länge, deiner Antwort zur Qualität und deiner Schlafenszeit bewertet.';

  @override
  String get slAsleep => 'Schlaf';

  @override
  String get slInBed => 'im Bett';

  @override
  String slQualityOf(int quality) {
    return '$quality von 5';
  }

  @override
  String get slQualityLabel => 'Qualität';

  @override
  String get slChangeNight => 'Schlafens- oder Aufwachzeit ändern';

  @override
  String get slLoggedNote =>
      'Ohne Uhr oder Ring gibt es keine Phasen, keine Effizienz und keinen Pulsabfall. Eine Nacht, die deine Uhr aufzeichnet, ersetzt immer die eingetragene.';

  @override
  String get slLoggedCaption =>
      'Eine eingetragene Nacht zählt für den nötigen Schlaf und das Schlafkonto wie eine gemessene.';

  @override
  String get slNeedsWatchOrCheckIn => 'Braucht eine Uhr oder den Check-in';

  @override
  String get rdOverline => 'BEREITSCHAFT';

  @override
  String get rdHigh => 'Hoch';

  @override
  String get rdModerate => 'Mittel';

  @override
  String get rdLow => 'Niedrig';

  @override
  String get rdFromWatch => 'Von deiner Uhr';

  @override
  String get rdFromCheckIn => 'Aus deinem Check-in';

  @override
  String get rdFromBoth => 'Von deiner Uhr und aus deinem Check-in';

  @override
  String get rdLearningNormal => 'Lernt, was für dich normal ist';

  @override
  String rdChipHrv(int value) {
    return 'HRV $value';
  }

  @override
  String rdChipNightHr(int value) {
    return 'Nachtpuls $value';
  }

  @override
  String rdChipSleep(int score) {
    return 'Schlaf $score';
  }

  @override
  String get rdAddFeel => 'Trag ein, wie du dich fühlst';

  @override
  String get rdAddFeelBody => 'Drei Tipps; die Bereitschaft rechnet es ein.';

  @override
  String get rdLineBodySignals =>
      'Mehrere Signale liegen außerhalb deines normalen Bereichs. Ein lockerer Tag kann helfen.';

  @override
  String rdLineLowHard(String name) {
    return 'Die Bereitschaft ist niedrig, und $name ist ein hartes Training.';
  }

  @override
  String get rdLineLow =>
      'Die Bereitschaft ist heute niedrig. Ein lockerer Tag passt vielleicht besser.';

  @override
  String get rdLineOverreaching =>
      'Eine sehr große Trainingswoche: weit über deinem Üblichen.';

  @override
  String rdLineSleepDebt(String time) {
    return 'Dir fehlen diese Woche $time Schlaf.';
  }

  @override
  String get rdLineBouncedBack =>
      'Zurück auf „Hoch“ nach zwei schwächeren Tagen.';

  @override
  String get rdLineModerateHold =>
      'Die Bereitschaft ist etwas niedrig. Vielleicht passt es, heute deine Gewichte zu halten.';

  @override
  String rdLineModerate(String name) {
    return 'Die Bereitschaft ist mittel. $name wie geplant.';
  }

  @override
  String get rdLineModerateCardio =>
      'Die Bereitschaft ist mittel. Dein Cardio wie geplant.';

  @override
  String get rdLineModerateFree =>
      'Die Bereitschaft ist mittel. Ein normaler Tag.';

  @override
  String rdLineHigh(String name) {
    return 'Die Bereitschaft ist hoch. Ein guter Tag für $name.';
  }

  @override
  String get rdLineHighFree => 'Die Bereitschaft ist hoch. Genieß den Tag.';

  @override
  String get rdLighterTitle => 'Heute leichter?';

  @override
  String get rdRestTitle => 'Heute lockerer?';

  @override
  String get rdLighterBody =>
      'Ein Satz weniger bei jeder Übung mit drei oder mehr, eine Wdh. mehr in Reserve, wo der Plan RIR vorgibt, keine Steigerung und lockereres Cardio. Nur für heute.';

  @override
  String get rdRestBody =>
      'Ruh dich heute aus, oder behalte die Einheit und mach sie leichter. Dein Plan bleibt, wie er ist.';

  @override
  String get rdGoLighter => 'Leichter machen';

  @override
  String get rdMoveIt => 'Verschieben';

  @override
  String get rdAsPlanned => 'Wie geplant trainieren';

  @override
  String get rdRestToday => 'Heute ausruhen';

  @override
  String rdChoseLighter(String name) {
    return '$name ist heute leichter.';
  }

  @override
  String get rdChoseMoved => 'Auf morgen verschoben.';

  @override
  String get rdChoseRestOnly => 'Heute wird geruht.';

  @override
  String rdChoseRest(String name) {
    return 'Heute wird geruht. $name bleibt in deinem Plan.';
  }

  @override
  String rdLighterNotice(String name) {
    return '$name für heute leichter gemacht';
  }

  @override
  String rdMovedNotice(String name) {
    return '$name auf morgen verschoben';
  }

  @override
  String get rdRestNotice => 'Ruhetag notiert';

  @override
  String get rdCantMove => 'Dieser Tag lässt sich nicht auf morgen verschieben';

  @override
  String get rdHoldTitle => 'Gewichte heute halten?';

  @override
  String get rdHoldBody =>
      'Gleiche Gewichte wie letztes Mal bei jeder Übung. Sätze, Wdh. und Cardio wie geplant. Nur für heute.';

  @override
  String get rdKeepWeights => 'Gewichte halten';

  @override
  String get rdCardioTitle => 'Heute lockereres Cardio?';

  @override
  String rdCardioBody(String name) {
    return '$name in lockerem Tempo (Zone 2) und etwa ein Viertel kürzer. Nur für heute.';
  }

  @override
  String get rdMakeEasier => 'Lockerer machen';

  @override
  String get rdAsPlannedShort => 'Wie geplant';

  @override
  String get rdNoteLearning => 'Was für dich normal ist, wird noch gelernt.';

  @override
  String get rdNoteCheckIn => 'Aus deinem Check-in.';

  @override
  String rdHeldNotice(String name) {
    return '$name: Gewichte für heute gehalten';
  }

  @override
  String get rdCardioNotice => 'Cardio für heute lockerer gemacht';

  @override
  String rdChoseHold(String name) {
    return '$name: gleiche Gewichte wie letztes Mal, nur heute.';
  }

  @override
  String rdChoseCardio(String name) {
    return '$name ist heute lockerer.';
  }

  @override
  String get rdHeldChip => 'Gewichte gehalten';

  @override
  String get rdEasierChip => 'Heute lockerer';

  @override
  String get wlGroupTraining => 'Training';

  @override
  String get rdApplies => 'Änderungen anwenden';

  @override
  String get rdAppliesAsk => 'Jeden Tag fragen';

  @override
  String get rdAppliesAuto => 'Von selbst';

  @override
  String get rdAppliesAutoHint => 'Sobald gelernt ist, was für dich normal ist';

  @override
  String get rdAppliesSheetBody =>
      'Wenn die Bereitschaft gehaltene Gewichte oder ein leichteres Training vorschlägt.';

  @override
  String get rdAppliesAskBody =>
      '„Heute“ fragt einmal; du entscheidest. Es gilt nur für diesen Tag.';

  @override
  String get rdAppliesAutoBody =>
      'Wird angewendet, wenn du das erste Workout des Tages startest, mit „Rückgängig“. Erst wenn gelernt ist, was für dich normal ist (21 Nächte); bis dahin fragt „Heute“.';

  @override
  String rdWorkoutHold(int score) {
    return 'Bereitschaft $score · heute gleiche Gewichte wie letztes Mal.';
  }

  @override
  String rdWorkoutLighter(int score) {
    return 'Bereitschaft $score · heute leichter: ein Satz weniger, keine Steigerung.';
  }

  @override
  String get rdWorkoutHoldPlain => 'Heute gleiche Gewichte wie letztes Mal.';

  @override
  String get rdWorkoutLighterPlain =>
      'Heute leichter: ein Satz weniger, keine Steigerung.';

  @override
  String rdWorkoutEasier(int score) {
    return 'Bereitschaft $score · heute lockereres Cardio: Zone 2, etwa ein Viertel kürzer.';
  }

  @override
  String get rdWorkoutEasierPlain =>
      'Heute lockereres Cardio: Zone 2, etwa ein Viertel kürzer.';

  @override
  String rdEasedIntervals(int rounds, String work, String main, int zone) {
    return 'Heute lockereres Cardio: statt $rounds × $work Intervallen $main gleichmäßig in Zone $zone.';
  }

  @override
  String rdEasedShorter(int zone, String after, String before) {
    return 'Heute lockereres Cardio: Zone $zone, $after statt $before.';
  }

  @override
  String rdEasedWhy(int score, String change) {
    return 'Bereitschaft $score · $change';
  }

  @override
  String rdEasedTitle(int zone) {
    return 'Gleichmäßig · Zone $zone';
  }

  @override
  String get rdKeepOriginal => 'Original behalten';

  @override
  String rdAutoHeldNotice(String name, int score) {
    return '$name: Bereitschaft $score, Gewichte gehalten';
  }

  @override
  String rdAutoLighterNotice(String name, int score) {
    return '$name: Bereitschaft $score, leichter gemacht';
  }

  @override
  String rdAutoEasierNotice(String name, int score) {
    return '$name: Bereitschaft $score, lockerer gemacht';
  }

  @override
  String get rdLighterChip => 'Heute leichter';

  @override
  String rdSubtitle(String date, String from, String to) {
    return '$date · letzte Nacht $from – $to';
  }

  @override
  String get rdWentIntoIt => 'Was hineinfließt';

  @override
  String get rdPartHrv => 'Herzfrequenzvariabilität';

  @override
  String get rdPartNightHr => 'Nachtpuls';

  @override
  String get rdPartSleep => 'Schlaf';

  @override
  String get rdPartBody => 'Körper';

  @override
  String rdWeight(int percent) {
    return '× $percent %';
  }

  @override
  String get rdPts => 'Pkt.';

  @override
  String rdAdds(String points) {
    return 'bringt $points';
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
  String get rdTyped => 'eingetippt';

  @override
  String rdSleepValue(int score, String band) {
    return 'Schlaf-Score $score · $band';
  }

  @override
  String rdBodyValue(int rested, int soreness, int stress) {
    return 'Check-in: erholt $rested, Muskelkater $soreness, Stress $stress';
  }

  @override
  String get rdChange => 'Ändern';

  @override
  String get rdLeftOut => 'ausgelassen';

  @override
  String get rdNoHrvShared => 'Dein Gerät teilt keine HRV';

  @override
  String get rdNoHeart => 'Keine Herzdaten für letzte Nacht';

  @override
  String get rdCheckInOff => 'Täglicher Check-in ist aus';

  @override
  String get rdNoCheckIn => 'Kein Check-in für diesen Tag';

  @override
  String get rdNoSleepScore => 'Kein Schlaf-Score für letzte Nacht';

  @override
  String rdTotalPlain(String exact) {
    return '$exact, keine Warnungen';
  }

  @override
  String rdTotalMinus(String exact, String off) {
    return '$exact – $off';
  }

  @override
  String rdPenaltyLine(String points, int strain) {
    return '$points Abzug für die gestrige Belastung $strain; sie zählt, weil es keine Herzdaten gibt.';
  }

  @override
  String get rdWarnings => 'Warnungen';

  @override
  String rdWarningsOff(String points) {
    return '–$points Punkte';
  }

  @override
  String get rdNoneLastNight => 'Keine letzte Nacht';

  @override
  String get rdNoneBody =>
      'Atmung, Temperatur und SpO₂ blieben in deinem normalen Bereich. Warnungen ziehen immer nur Punkte ab.';

  @override
  String rdBreathing(String value) {
    return 'Atmung $value /min';
  }

  @override
  String rdTemperatureAbove(String value) {
    return 'Temperatur $value °C über deinem Mittel';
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
  String get rdNoHrvNote => 'Aus Puls und Schlaf. Dein Gerät teilt keine HRV.';

  @override
  String get rdLast30 => 'Letzte 30 Tage';

  @override
  String rdAverage(int score) {
    return 'Durchschnitt $score';
  }

  @override
  String get rdLegendHigh => 'Hoch ab 67';

  @override
  String get rdLegendModerate => 'Mittel 34–66';

  @override
  String get rdLegendLow => 'Niedrig unter 34';

  @override
  String get rdNoScore =>
      'Keine Bereitschaft für diesen Tag. Sie braucht deine Herzdaten mit ein paar Wochen an Nächten oder den Morgen-Check-in.';

  @override
  String get rdInfo =>
      'Die Bereitschaft sagt, wie erholt dein Körper heute Morgen ist, gemessen an dem, was für dich normal ist, von 1 bis 100: Herzfrequenzvariabilität, Nachtpuls, der Schlaf-Score der letzten Nacht und dein Check-in, jeweils gewichtet. Atmung, Temperatur und SpO₂ außerhalb deines normalen Bereichs ziehen Punkte ab; sie ist nie ein medizinischer Rat.';

  @override
  String rdTodaysRange(int low, int high) {
    return 'Bereich für heute $low–$high';
  }

  @override
  String rdTodaysRangeUpTo(int high) {
    return 'Bereich für heute bis $high';
  }

  @override
  String rdPlanInRange(int strain) {
    return 'Plan: etwa $strain · im Bereich';
  }

  @override
  String rdPlanAbove(int strain) {
    return 'Plan: etwa $strain · über dem heutigen Bereich';
  }

  @override
  String rdPlanUnder(int strain) {
    return 'Plan: etwa $strain · unter dem Bereich';
  }

  @override
  String rdPlanPlain(int strain) {
    return 'Plan für heute: etwa $strain';
  }

  @override
  String get rdLinePushingNotRecovering =>
      'Eine große Woche, und du erholst dich nicht gut.';

  @override
  String get rdLineOverreachingNotRecovering =>
      'Weit über deiner üblichen Woche, und du erholst dich nicht gut.';

  @override
  String get rdOnToday => 'Bereitschaft';

  @override
  String get rdOnTodayHint => 'Oder die Check-in-Karte, bis du antwortest';

  @override
  String get rdAdjusts => 'Bereitschaft passt dein Training an';

  @override
  String get rdAdjustsHint =>
      'Bietet an schwächeren Tagen gehaltene Gewichte oder ein leichteres Training an';

  @override
  String get enEnergy => 'Energie';

  @override
  String get enNeeds => 'Braucht eine Bereitschaft und eine Aufwachzeit';

  @override
  String get enCheckInAndStress => 'Check-in und Stress';

  @override
  String get enCheckInAndStressHint =>
      'Die Antworten von heute Morgen und die Stresslinie';

  @override
  String get enEstimate => 'Schätzung';

  @override
  String get enNow => 'jetzt';

  @override
  String get enByTonight => 'bis heute Abend';

  @override
  String enCaption(int readiness, String bedtime) {
    return 'Beginnt bei Bereitschaft $readiness. Bis heute Abend: mit dem erledigten und noch geplanten Training, zu deiner üblichen Schlafenszeit, $bedtime.';
  }

  @override
  String enCaptionDone(int readiness, String bedtime) {
    return 'Beginnt bei Bereitschaft $readiness. Bis heute Abend: mit der bisherigen Aktivität von heute, zu deiner üblichen Schlafenszeit, $bedtime.';
  }

  @override
  String enCaptionNoBedtime(int readiness) {
    return 'Beginnt bei Bereitschaft $readiness. „Bis heute Abend“ erscheint, sobald 3 Nächte eine übliche Schlafenszeit ergeben.';
  }

  @override
  String get enInfoIntro =>
      'Eine Schätzung, wie viel gerade noch im Tank ist. Sie beginnt den Tag bei deiner Bereitschaft und sinkt durch vier Dinge:';

  @override
  String get enInfoReadiness => 'Bereitschaft heute Morgen';

  @override
  String get enInfoReadinessSub => 'der Anfang';

  @override
  String get enInfoTraining => 'Training bisher';

  @override
  String enInfoTrainingSub(int strain) {
    return 'Belastung $strain × 0,45';
  }

  @override
  String get enInfoStress => 'Stress';

  @override
  String enInfoStressSub(int answer) {
    return 'Antwort $answer: erst ab 3 gibt es Abzug';
  }

  @override
  String get enInfoStressNone => 'heute kein Check-in: kein Abzug';

  @override
  String get enInfoAwake => 'Wache Stunden';

  @override
  String enInfoAwakeSub(String hours) {
    return '$hours h: 2,5 pro Stunde nach den ersten 8';
  }

  @override
  String enInfoNow(String time) {
    return 'Jetzt, $time';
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
    return '„Bis heute Abend“ ist dieselbe Rechnung zu deiner üblichen Schlafenszeit, $bedtime, mit der Belastung aus dem erledigten und noch geplanten Training: Belastung $strain, also $value.';
  }

  @override
  String enInfoTonightDone(String bedtime, int strain, int value) {
    return '„Bis heute Abend“ ist dieselbe Rechnung zu deiner üblichen Schlafenszeit, $bedtime, mit der Belastung der bisherigen Aktivität von heute: Belastung $strain, also $value.';
  }

  @override
  String get enInfoTonightNone =>
      '„Bis heute Abend“ ist dieselbe Rechnung zu deiner üblichen Schlafenszeit. Dafür braucht es mindestens 3 Nächte mit einer Schlafenszeit.';

  @override
  String get enInfoFoot => 'Eine Schätzung, keine Messung.';

  @override
  String get enGotIt => 'Verstanden';

  @override
  String get enInfoLabel => 'Über Energie';

  @override
  String get stTitle => 'Stress, 14 Tage';

  @override
  String stAverage(String value) {
    return 'Durchschnitt $value · 1 ruhig, 5 sehr gestresst';
  }

  @override
  String get stToday => 'Heute';

  @override
  String stChartLabel(int count, String average) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Stress über 14 Tage: $count Antworten, Durchschnitt $average',
      one: 'Stress über 14 Tage: $count Antwort, Durchschnitt $average',
    );
    return '$_temp0';
  }

  @override
  String get enNeedsCheckIn => 'Braucht den Check-in';

  @override
  String get bmRestingHr => 'Ruhepuls';

  @override
  String get bmHrvTitle => 'Herzfrequenzvariabilität';

  @override
  String get bmBreathingTitle => 'Atemfrequenz';

  @override
  String get bmTyped => 'eingetippt';

  @override
  String get bmLogged => 'eingetragen';

  @override
  String get bmFromCheckIn => 'In deinen Morgen-Check-in eingetippt';

  @override
  String bmSubHrv(String kind) {
    return '$kind, im Schlaf';
  }

  @override
  String get bmSubResting => 'Ruhepuls aus der Gesundheits-App';

  @override
  String get bmSubNight => 'Im Schlaf';

  @override
  String get bmSubTemperatureDeviation =>
      'Im Schlaf, gegenüber dem eigenen Basiswert des Geräts';

  @override
  String get bmSubAsleep => 'Der Hauptschlaf jeder Nacht';

  @override
  String get bmSubHealthStore => 'Aus der Gesundheits-App';

  @override
  String get bmAboutTitle => 'Über diesen Wert';

  @override
  String get bmAboutHrv =>
      'Die HRV schwankt von Nacht zu Nacht mit Schlaf, Training, Reisen und Stress; der Trend sagt mehr als eine Nacht. Apple Health zeichnet SDNN auf und Android RMSSD, vergleich sie darum nur mit deinen eigenen Werten.';

  @override
  String get bmAboutNightHr =>
      'Dein durchschnittlicher Puls im Schlaf oder der Ruhepuls, wenn die Nacht keinen hat. Ein paar Schläge über deinem Normalwert folgen oft auf einen harten Tag, ein spätes Essen oder eine kurze Nacht.';

  @override
  String get bmAboutBreathing =>
      'Atemzüge pro Minute im Schlaf, ein Wert, der bei den meisten gleich bleibt. Eine Nacht deutlich über deinem Normalwert fällt mehr ins Gewicht als der Wert selbst.';

  @override
  String get bmAboutSpo2 =>
      'Wie viel Sauerstoff dein Blut im Schlaf trägt, so wie deine Uhr es misst. Der Wert ändert sich von Nacht zu Nacht wenig, vergleich ihn darum mit deinem eigenen Normalwert.';

  @override
  String get bmAboutTemperature =>
      'Deine Temperatur im Schlaf, so wie die Uhr sie misst. Kleine Änderungen gegenüber deinem Normalwert sagen mehr als der Wert selbst.';

  @override
  String get bmAboutAsleep =>
      'Die Schlafdauer im Hauptschlaf jeder Nacht, von deiner Uhr oder aus der Nacht, die du eingetragen hast. Markiert wird sie nur unter 90 % des Schlafs, den du in dieser Nacht gebraucht hast.';

  @override
  String get bmAboutVo2max =>
      'Eine Schätzung deiner Ausdauer, die deine Uhr aus Gehen, Laufen und Puls erstellt. Sie ändert sich langsam, über Wochen mit Cardio.';

  @override
  String get bmAboutSteps =>
      'Die Schritte jedes Tages, wie die Gesundheits-App sie zählt. Tage schwanken stark, darum sagt der Durchschnitt mehr als ein Tag.';

  @override
  String get bmAboutActiveEnergy =>
      'Die durch Bewegung verbrauchte Energie, ohne Ruheumsatz, wie die Gesundheits-App sie zählt. Tage schwanken stark, darum sagt der Durchschnitt mehr als ein Tag.';

  @override
  String bmSevenDay(String value) {
    return '7 Tage $value';
  }

  @override
  String bmNeeded(String value) {
    return 'nötig $value';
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
      other: 'Noch kein Normalwert · $nights von 7 Tagen',
      one: 'Noch kein Normalwert · $nights von 7 Tagen',
    );
    return '$_temp0';
  }

  @override
  String bmSpanDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Tage',
      one: '$count Tag',
    );
    return '$_temp0';
  }

  @override
  String bmSpanMonths(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Monate',
      one: '$count Monat',
    );
    return '$_temp0';
  }

  @override
  String get bmNoValues => 'Keine Werte in diesem Zeitraum.';

  @override
  String get bmLatest => 'aktuell';

  @override
  String get bmAverage => 'Durchschnitt';

  @override
  String get bmLowest => 'niedrigster';

  @override
  String get bmHighest => 'höchster';

  @override
  String get bmDays => 'Tage';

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
          '$count Tage mit einem Wert, Durchschnitt $average, niedrigster $lowest, höchster $highest',
      one:
          '$count Tag mit einem Wert, Durchschnitt $average, niedrigster $lowest, höchster $highest',
    );
    return '$_temp0';
  }

  @override
  String get bmLegendWeek =>
      'Ein Balken pro Woche: das Mittel ihrer Tage, die Wochen vom neuesten Wert zurückgezählt';

  @override
  String get bmLegendNormal =>
      'Dein Normalwert, wie er an jedem Tag war: Mittel ± 1 SD der 60 Tage davor';

  @override
  String get bmLegendNeeded =>
      'Ab 90 % des Schlafs, den du in dieser Nacht gebraucht hast';

  @override
  String get bmLegendWorse =>
      'Außerhalb deines Normalwerts, auf der schlechteren Seite';

  @override
  String bmSevenDayAverage(String value) {
    return '7-Tage-Durchschnitt $value';
  }

  @override
  String get bmInRange => 'In deinem normalen Bereich';

  @override
  String get bmBelowNormal => 'Unter deinem Normalwert';

  @override
  String get bmAboveNormal => 'Über deinem Normalwert';

  @override
  String get bmEnoughSleep => 'Genug Schlaf';

  @override
  String get bmShortOfSleep => 'Weniger Schlaf als nötig';

  @override
  String get baTitle => 'Biologisches Alter';

  @override
  String get baEstimate => 'Schätzung';

  @override
  String get baSubtitle =>
      'Eine Schätzung aus Schlaf, Herz und Trainingsgewohnheiten';

  @override
  String get baYears => 'Jahre';

  @override
  String get baYr => 'J.';

  @override
  String baYourAge(int age) {
    return 'dein Alter $age';
  }

  @override
  String baUnderAge(String gap, int age) {
    return '$gap Jahre unter deinem Alter von $age';
  }

  @override
  String baOverAge(String gap, int age) {
    return '$gap Jahre über deinem Alter von $age';
  }

  @override
  String baSameAsAge(int age) {
    return 'gleich wie dein Alter von $age';
  }

  @override
  String get baCardFoot =>
      'Aus deinen Schlaf-, Herz- und Trainingsgewohnheiten der letzten 30 Tage.';

  @override
  String baTooLittle(int nights, int needed) {
    String _temp0 = intl.Intl.pluralLogic(
      nights,
      locale: localeName,
      other:
          'Noch zu wenig für eine Schätzung: $nights von $needed Tagen mit einem Schlafwert.',
      one:
          'Noch zu wenig für eine Schätzung: $nights von $needed Tagen mit einem Schlafwert.',
      zero:
          'Noch zu wenig für eine Schätzung: Es braucht $needed Tage mit einem Schlafwert.',
    );
    return '$_temp0';
  }

  @override
  String get baNeedsBirthYear =>
      'Es braucht dein Geburtsjahr. Trag es dort ein, wo deine Pulszonen festgelegt sind.';

  @override
  String get baNeedsBirthYearBody =>
      'Es braucht dein Geburtsjahr. Trag es im Profil unter „Körper“ ein.';

  @override
  String get baNeedsBirthYearShort => 'Braucht dein Geburtsjahr';

  @override
  String get baAddBirthYear => 'Geburtsjahr eintragen';

  @override
  String baHabitsRead(String gap) {
    return 'Deine Gewohnheiten ergeben $gap.';
  }

  @override
  String baBuiltFrom(String nights, String heart, String checkIns) {
    return 'Aus den letzten 30 Tagen: $nights, $heart, $checkIns; Training aus den letzten 14 Tagen.';
  }

  @override
  String baNights(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Nächte',
      one: '$count Nacht',
    );
    return '$_temp0';
  }

  @override
  String baHeartDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Tage mit Herzdaten',
      one: '$count Tag mit Herzdaten',
    );
    return '$_temp0';
  }

  @override
  String baCheckIns(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Check-ins',
      one: '$count Check-in',
    );
    return '$_temp0';
  }

  @override
  String get baWhatMoves => 'Was es bewegt';

  @override
  String get baWillUse => 'Was einfließen wird';

  @override
  String get baLeftOut => 'ausgelassen';

  @override
  String get baActivity => 'Aktivität';

  @override
  String get baStrength => 'Kraft';

  @override
  String get baStress => 'Stress';

  @override
  String baSleepInput(String hours) {
    return '$hours h pro Nacht';
  }

  @override
  String baSleepInRange(String hours) {
    return '$hours h pro Nacht, zwischen 7 und 9';
  }

  @override
  String baHeartInput(String bpm) {
    return '$bpm bpm, Mittel über 30 Tage';
  }

  @override
  String baHrvInput(String ms, String expected, int age) {
    return '$ms ms, mit $age erwartet: $expected';
  }

  @override
  String baActivityInput(String minutes) {
    return '$minutes min Training pro Woche';
  }

  @override
  String baStrengthInput(String days) {
    return '$days Krafttage pro Woche';
  }

  @override
  String get baStrengthOne => '1 Krafttag pro Woche';

  @override
  String get baStrengthNone => 'Keine Krafttage in den letzten 14 Tagen';

  @override
  String baStressInput(String value) {
    return 'Durchschnitt im Check-in $value';
  }

  @override
  String get baNeedsSleep =>
      'Braucht 7 Nächte von einer Uhr oder aus dem Check-in';

  @override
  String get baNeedsHeart =>
      'Braucht eine Uhr oder einen Ruhepuls, im Check-in eingetippt';

  @override
  String get baNeedsHrv => 'Braucht eine Uhr oder HRV, im Check-in eingetippt';

  @override
  String get baNeedsStress => 'Braucht den Check-in';

  @override
  String get baNotEnough => 'Noch zu wenig für eine Schätzung';

  @override
  String baNotEnoughBody(int needed, int have) {
    String _temp0 = intl.Intl.pluralLogic(
      have,
      locale: localeName,
      other:
          'Es braucht mindestens $needed Tage mit einem Schlafwert. Bisher hast du $have.',
      one:
          'Es braucht mindestens $needed Tage mit einem Schlafwert. Bisher hast du $have.',
      zero:
          'Es braucht mindestens $needed Tage mit einem Schlafwert. Du hast keinen: Verbinde eine Gesundheits-App oder trag deine Nacht im Morgen-Check-in ein.',
    );
    return '$_temp0';
  }

  @override
  String get baCheckInEachMorning => 'Check jeden Morgen ein';

  @override
  String get baNotMedical =>
      'Kein medizinischer Wert. Er zeigt, wie sich deine Gewohnheiten entwickeln; über deine Gesundheit sagt er nichts.';

  @override
  String get baInfo =>
      'Dein Kalenderalter plus oder minus ein paar Jahre für jede Gewohnheit: Schlaf, Ruhepuls, HRV für dein Alter, Trainingsminuten, Krafttage und Stress im Check-in, begrenzt auf 12 Jahre in jede Richtung. Es ist eine Schätzung aus deinen Gewohnheiten der letzten Wochen, keine Messung.';

  @override
  String get accountWhatSyncs => 'Was synchronisiert wird';

  @override
  String get accountWhatSyncsBody =>
      'Solange du angemeldet bist: deine Workouts mit dem Puls beim Cardio, Routinen, Programme, Pläne, Übungen, Gyms, Notizen, Einstellungen, Geburtsjahr, Körpergewicht und Maße.';

  @override
  String accountWhatSyncsHealth(String covers) {
    return 'Nur wenn du es einschaltest: Gesundheitsdaten. $covers.';
  }

  @override
  String get accountHealthSync => 'Gesundheitsdaten synchronisieren';

  @override
  String get accountHealthSyncCovers =>
      'Schlaf, Puls, HRV, Atmung, Blutsauerstoff, Temperatur, Schritte, aktive Energie, VO2 max, Scores und Check-ins';

  @override
  String get accountHealthAskTitle => 'Auch Gesundheitsdaten synchronisieren?';

  @override
  String accountHealthAskBody(String store) {
    return 'Dann können deine anderen Geräte und das Web sie zeigen. Es geht um Schlaf, Puls, HRV, Atmung, Blutsauerstoff, Temperatur, Schritte, aktive Energie und VO2 max aus $store, deine Scores und deine Morgen-Check-ins, und alles wird in deinem Konto gespeichert. Du kannst das jederzeit im Profil ändern.';
  }

  @override
  String get accountHealthAskNo => 'Auf diesem Handy behalten';

  @override
  String get accountHealthOffTitle =>
      'Gesundheitsdaten werden nicht mehr synchronisiert';

  @override
  String get accountHealthOffBody =>
      'Was schon in deinem Konto ist, bleibt dort. Um es zu löschen, geh auf Profil, Wellness und tippe auf „Wellnessdaten löschen“. Das löscht sie auch auf diesem Handy.';

  @override
  String get accountHealthOffOpen => 'Zu Wellness';

  @override
  String get fcRow => 'App-Fokus';

  @override
  String get fcWorkouts => 'Workouts';

  @override
  String get fcWorkoutsAndWellness => 'Workouts + Wellness';

  @override
  String get fcWellness => 'Wellness';

  @override
  String get fcSheetBody =>
      'Ändert, was die App zeigt. Deine Daten bleiben, wie sie sind.';

  @override
  String get fcCurrent => 'Aktuell';

  @override
  String get fcWorkoutsHint =>
      'Plane dein Training und trag es ein: Programme, Routinen, Fortschritt.';

  @override
  String get fcWorkoutsPrograms => 'Programme mit Wochen und RIR-Zielen';

  @override
  String get fcWorkoutsSmart => 'Smarte Workouts für dein Gym';

  @override
  String get fcWorkoutsProgress => 'Fortschritt und Rekorde';

  @override
  String get fcAlsoWellness => 'Auch Schlaf und Erholung verfolgen';

  @override
  String get fcAlsoWellnessHint =>
      'Bereitschaft, Schlaf und Energie von deiner Uhr oder aus einem Morgen-Check-in. Fügt den Tab „Wellness“ hinzu.';

  @override
  String get fcKeepWellness => 'Tab „Wellness“ behalten';

  @override
  String get fcKeepWellnessHint =>
      'Bereitschaft, Schlaf und Trends bleiben, wie sie jetzt sind.';

  @override
  String get fcWellnessHint =>
      'Jeden Tag Schlaf, Bereitschaft und Energie, ohne Workouts einzutragen.';

  @override
  String get fcWellnessSleep => 'Schlaf und Schlafenszeit';

  @override
  String get fcWellnessReadiness => 'Bereitschaft aus HRV und Puls';

  @override
  String get fcWellnessCheckIn => 'Ein Morgen-Check-in mit 3 Tipps';

  @override
  String get fcSwitch => 'Wechseln';

  @override
  String get fcConfirmTitle => 'Zu Wellness wechseln?';

  @override
  String get fcConfirmBody =>
      'Die Tabs „Workouts“ und „Fortschritt“ werden ausgeblendet. Deine Workouts, Routinen, Programme und dein Verlauf bleiben gespeichert und werden weiter synchronisiert. Wechsle jederzeit zurück, und alles ist, wo du es gelassen hast.';

  @override
  String get fcConfirmNothingDeleted => 'Es wird nichts gelöscht.';

  @override
  String get fcBusyTitle => 'Ein Workout läuft gerade';

  @override
  String get fcBusyBody =>
      'Beende oder verwirf zuerst das laufende Workout: Es liegt in den Tabs, die ausgeblendet würden.';

  @override
  String get fcBusyOpen => 'Workout öffnen';

  @override
  String get fcBusyClose => 'Schließen';

  @override
  String get fcWellnessIsFocus => 'Wellness ist der Fokus dieser App';

  @override
  String get fcWellnessIsFocusHint =>
      'Immer an, solange der App-Fokus Wellness ist';

  @override
  String get fcChange => 'Ändern';

  @override
  String get fcBodyGroup => 'Körper';

  @override
  String get fcBodyWeight => 'Körpergewicht und Maße';

  @override
  String get fcBodyWeightNone => 'Noch keine Messungen';

  @override
  String get obWelcomeName => 'Sore Today';

  @override
  String get obWelcomeLine =>
      'Trainiere, ruh dich aus und erhol dich nach deinen eigenen Werten.';

  @override
  String get obGetStarted => 'Los geht’s';

  @override
  String get obFocusTitle => 'Was willst du von Sore Today?';

  @override
  String get obFocusNote => 'Du kannst das jederzeit im Profil ändern.';

  @override
  String get obConnectWellnessBody =>
      'Sore Today liest Schlaf, Puls, HRV und Aktivität. Nichts wird zurückgeschrieben.';

  @override
  String get obReadSleep => 'Schlaf';

  @override
  String get obReadSleepHint => 'Phasen, Schlafens- und Aufwachzeit';

  @override
  String get obReadHeart => 'Puls und HRV';

  @override
  String get obReadHeartHint => 'Bereitschaft gegenüber deinem Normalwert';

  @override
  String get obReadActivity => 'Schritte und Workouts';

  @override
  String get obReadActivityHint => 'Aktivität unter „Heute“, Belastung';

  @override
  String get obReadBody => 'Atmung, Sauerstoff, Temperatur';

  @override
  String get obReadBodyHint =>
      'Frühe Warnungen, falls deine Uhr das aufzeichnet';

  @override
  String get obConnectNote =>
      'Die letzten 90 Tage werden einmal gelesen, damit deine Werte mit Verlauf beginnen.';

  @override
  String get obCheckInWellnessBody =>
      'Drei kurze Fragen. Ohne Uhr trag auch deine Schlafenszeit ein: Durch den Check-in kennt Sore Today deine Nacht.';

  @override
  String get obSleepGoalTitle => 'Dein Schlafziel';

  @override
  String get obSleepGoalBody =>
      'Bestimmt, wie viel Schlaf du brauchst, und jeden Abend deine Schlafenszeit.';

  @override
  String get obSleepGoalSteps =>
      '6 bis 10 Stunden, in Schritten von 15 Minuten';

  @override
  String get obSleepGoalNote =>
      'Harte Tage erhöhen deinen Bedarf etwas, darum verlangen manche Nächte mehr als das Ziel.';

  @override
  String get obSleepGoalLess => 'Weniger Schlaf';

  @override
  String get obSleepGoalMore => 'Mehr Schlaf';

  @override
  String get obReadyTitle => 'Alles bereit';

  @override
  String get obReadyBody => 'Hier siehst du, was sich wann füllt.';

  @override
  String get obReadyReading => '90 Tage Schlaf- und Herzdaten werden gelesen';

  @override
  String get obReadyReadingHint => 'Du kannst inzwischen weitermachen';

  @override
  String get obReadyRead => '90 Tage Schlaf- und Herzdaten gelesen';

  @override
  String get obReadyReadHint => 'Dein Verlauf ist da';

  @override
  String get obReadyHealth => 'Schlaf- und Herzdaten';

  @override
  String get obReadyCheckIn => 'Erster Check-in morgen früh';

  @override
  String get obReadyCheckInHint => 'Oder jetzt, um letzte Nacht einzutragen';

  @override
  String get obReadyNormal => 'Dein Normalwert braucht etwa eine Woche';

  @override
  String get obReadyNormalHint =>
      'Ab 7 Nächten vergleicht dich die Bereitschaft mit dir selbst';

  @override
  String get obOpenToday => '„Heute“ öffnen';

  @override
  String get wlSyncHintWellness =>
      'Liest Schlaf-, Herz- und Aktivitätsdaten; fragt, bevor etwas zurückgeschrieben wird';

  @override
  String get wtFirstTitle => 'Dein erster Morgen ist morgen';

  @override
  String get wtFirstBodyWatch =>
      'Trag heute Nacht deine Uhr. Hier siehst du, was sich wann füllt.';

  @override
  String get wtCheckInNow => 'Jetzt einchecken';

  @override
  String get wtNoNightTitle => 'Letzte Nacht ist noch nicht da';

  @override
  String wtNoNightBodyWatch(String store) {
    return 'Sie erscheint, wenn deine Uhr mit $store synchronisiert.';
  }

  @override
  String get wtNoNightBodyCheckIn =>
      'Check ein, um letzte Nacht einzutragen und den Wert von heute zu bekommen.';

  @override
  String get wtSetupEyebrow => 'Erste Schritte';

  @override
  String get wtSetupTitle => 'Wähle, wie Sore Today von deinem Tag erfährt';

  @override
  String get wtSetupBody =>
      'Eins reicht. Beides zusammen ergibt das vollste Bild.';

  @override
  String wtSetupConnect(String store) {
    return '$store verbinden';
  }

  @override
  String get wtSetupConnectHint =>
      'Schlaf, Puls, HRV und Schritte von deiner Uhr oder deinem Handy';

  @override
  String get wtSetupCheckIn => 'Morgen-Check-in einschalten';

  @override
  String get wtSetupCheckInHint =>
      'Drei Tipps am Tag, ohne Uhr auch die Schlafenszeit';

  @override
  String get wtFeelTitle => 'Wie fühlst du dich heute Morgen?';

  @override
  String get wtFeelBody => 'Drei Tipps. Der Wert passt sich an.';

  @override
  String get wtFactSleep => 'Schlaf';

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
  String get wtFactNightHr => 'Nachtpuls';

  @override
  String wtFactNightHrValue(int value) {
    return '$value bpm';
  }

  @override
  String get wtFactRested => 'Erholt';

  @override
  String get wtFactStress => 'Stress';

  @override
  String get wtLineBodySignals =>
      'Dein Körper zeigt Anzeichen von Belastung. Halt den Tag locker und geh früh schlafen.';

  @override
  String get wtLineLow =>
      'Niedrige Bereitschaft. Ein leichter Tag und eine frühe Nacht helfen am meisten.';

  @override
  String get wtLineOverreaching =>
      'Eine große Woche liegt hinter dir. Heute hat Erholung Vorrang.';

  @override
  String wtLineSleepDebt(String time) {
    return 'Dir fehlt Schlaf. Sei möglichst bis $time im Bett.';
  }

  @override
  String get wtLineSleepDebtNoTime =>
      'Dir fehlt Schlaf. Früh ins Bett hilft am meisten.';

  @override
  String get wtLineBouncedBack =>
      'Wieder hoch. Ein guter Tag, um mehr zu geben.';

  @override
  String get wtTonight => 'Heute Nacht';

  @override
  String wtInBedBy(String time) {
    return 'Im Bett bis $time';
  }

  @override
  String wtNeedTonight(String time) {
    return '$time Schlaf';
  }

  @override
  String wtTonightFor(String time) {
    return 'für $time Schlaf';
  }

  @override
  String wtTonightDebt(String time) {
    return 'Schuld $time';
  }

  @override
  String get wtTonightNoDebt => 'keine Schlafschuld';

  @override
  String get wtActivity => 'Aktivität heute';

  @override
  String get wtSteps => 'Schritte';

  @override
  String get wtActiveEnergy => 'Aktive Energie';

  @override
  String get wtKcal => 'kcal';

  @override
  String wtStrainSoFar(int value) {
    return 'Belastung $value';
  }

  @override
  String get wtLogActivity => 'Aktivität eintragen';

  @override
  String get wtBody => 'Körper';

  @override
  String get wtSoreness => 'Muskelkater';

  @override
  String get wtYourCheckIn => 'dein Check-in';

  @override
  String get wtBodyWeight => 'Körpergewicht';

  @override
  String get wtNoWeight => 'Noch keine Messung';

  @override
  String get wtWeek => 'Diese Woche';

  @override
  String get wtWeekKey => 'Punkt: Bereitschaft · Zahl: Stunden Schlaf';

  @override
  String get wtConnectTitle => 'Gemessene Schlaf- und Herzdaten';

  @override
  String wtConnectBody(String store) {
    return 'Verbinde $store, um Schlafphasen, HRV und Schritte von deiner Uhr oder deinem Handy hinzuzufügen.';
  }

  @override
  String get wtConnect => 'Verbinden';

  @override
  String get wtNotNow => 'Nicht jetzt';

  @override
  String get wtOpenTitle => 'Ein Workout ist noch offen';

  @override
  String wtOpenBody(String name) {
    return '$name läuft noch. Beende es, um es in deinem Verlauf zu speichern; Workouts bleiben im Fokus Wellness ausgeblendet.';
  }

  @override
  String get wtTrackLive => 'Im Fokus Workouts live verfolgen';

  @override
  String get wtTonightSetting => 'Heute Nacht';

  @override
  String get wtTonightSettingHint =>
      'Deine Schlafenszeit und Schlafschuld für heute Nacht';

  @override
  String get wtActivitySetting => 'Aktivität heute';

  @override
  String get wtActivitySettingHint =>
      'Schritte, aktive Energie und die heutigen Einheiten';

  @override
  String get wtrOverline => 'Trends und Verlauf';

  @override
  String wtrAverageDays(int days) {
    return '$days-Tage-Durchschnitt';
  }

  @override
  String wtrAverageMonths(int months) {
    return '$months-Monats-Durchschnitt';
  }

  @override
  String wtrNormal(int low, int high) {
    return 'normal $low–$high';
  }

  @override
  String get wtrNoneInRange => 'Keine Tage in diesem Zeitraum';

  @override
  String get wtrOneDay => 'Die Linie beginnt ab einem zweiten Tag';

  @override
  String get wtrSleepScore => 'Schlaf-Score';

  @override
  String wtrActiveDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count aktive Tage',
      one: '$count aktiver Tag',
      zero: 'Kein Training',
    );
    return '$_temp0';
  }

  @override
  String get wtrSleepTiming => 'Schlafzeiten';

  @override
  String get wtrSleepTimingDetail => 'Schlafens- bis Aufwachzeit';

  @override
  String wtrAsleepAgainst(String asleep, String needed) {
    return '$asleep Schlaf · $needed nötig';
  }

  @override
  String get wtrNoNights => 'Keine Nächte in diesem Zeitraum';

  @override
  String wtrBedtimeSpread(int minutes) {
    return 'Schlafenszeit ±$minutes min';
  }

  @override
  String wtrWakeSpread(int minutes) {
    return 'Aufwachen ±$minutes min';
  }

  @override
  String wtrBankShort(String time) {
    return 'Konto $time im Minus';
  }

  @override
  String wtrBankAhead(String time) {
    return 'Konto $time im Plus';
  }

  @override
  String get wtrBankEven => 'Konto ausgeglichen';

  @override
  String get wtrCheckIn => 'Check-in';

  @override
  String get wtrCheckInDetail => '1 = niedrig · 5 = hoch';

  @override
  String get wtrBodyNote => 'Gewicht, Maße, Fotos';

  @override
  String get wtrLatest => 'aktuell';

  @override
  String get wtrDays => 'Tage';

  @override
  String wtrDayScores(String readiness, String sleep) {
    return 'B $readiness · S $sleep';
  }

  @override
  String wtrDayScoresSpoken(String readiness, String sleep) {
    return 'Bereitschaft $readiness, Schlaf $sleep';
  }

  @override
  String get wtrCheckedIn => 'Eingecheckt';

  @override
  String get wtrNoCheckIn => 'Kein Check-in';

  @override
  String wtrShowAll(int count) {
    return 'Alle $count zeigen';
  }

  @override
  String get wtrDaySubtitle => 'Ein Tag aus dem Verlauf';

  @override
  String get wtrActivity => 'Aktivität';

  @override
  String wtrSteps(String steps) {
    return '$steps Schritte';
  }

  @override
  String wtrKcal(String kcal) {
    return '$kcal kcal';
  }

  @override
  String coachManagesPlan(String coach) {
    return '$coach verwaltet deinen Plan';
  }

  @override
  String get coachManagesPlanBody =>
      'Dein Coach ändert deine Programme, Routinen und geplanten Einheiten. Du trägst Workouts ein und gehst wie gewohnt durch das Programm.';

  @override
  String get coachPlanReadOnly => 'Nur dein Coach kann das ändern';

  @override
  String coachChangeNotKept(String coach) {
    return 'Änderung nicht übernommen: $coach verwaltet deinen Plan';
  }

  @override
  String get coachChangeNotKeptNoName =>
      'Änderung nicht übernommen: Dein Coach verwaltet deinen Plan';

  @override
  String get obServerTitle => 'Wo deine Daten liegen';

  @override
  String get obServerHint =>
      'Du kannst das später unter Einstellungen, Konto ändern.';

  @override
  String get serverDeviceOnly => 'Nur auf diesem Gerät';

  @override
  String get serverDeviceOnlyHint =>
      'Kein Konto. Dein Training bleibt auf diesem Handy; eine Backup-Datei hält es sicher.';

  @override
  String get serverDefault => 'Sore-Today-Server';

  @override
  String get serverDefaultHint =>
      'Sync zwischen Geräten, das Web-Portal, MCP und die API. Als Nächstes meldest du dich an.';

  @override
  String get serverOther => 'Anderer Server';

  @override
  String get serverOtherHint =>
      'Ein Sore-Today-Server, den jemand anderes betreibt. Du gibst seine Adresse ein.';

  @override
  String serverOtherCurrent(String name, String host) {
    return '$name · $host';
  }

  @override
  String get serverAddressTitle => 'Serveradresse';

  @override
  String get serverAddressBody =>
      'Die Adresse der API des Servers, wie du sie vom Betreiber bekommen hast.';

  @override
  String get serverAddressHint => 'soretoday.example.com';

  @override
  String get serverAddressCheck => 'Server prüfen';

  @override
  String serverConfirmTitle(String name) {
    return 'Mit $name verbinden?';
  }

  @override
  String serverConfirmBody(String host) {
    return 'Dein Konto und das Training, das du synchronisierst, liegen dann auf $host. Dort meldest du dich als Nächstes an.';
  }

  @override
  String get serverConfirm => 'Verbinden';

  @override
  String get serverBack => 'Zurück';

  @override
  String get serverProblemEmpty => 'Gib die Adresse des Servers ein.';

  @override
  String get serverProblemInvalid => 'Das ist keine Serveradresse.';

  @override
  String get serverProblemInsecure =>
      'Dieser Server nutzt kein https. Es lassen sich nur sichere Server hinzufügen.';

  @override
  String get serverProblemUnreachable =>
      'Unter dieser Adresse hat kein Sore-Today-Server geantwortet.';

  @override
  String get serverProblemTooNew =>
      'Dieser Server braucht eine neuere Version der App. Aktualisiere Sore Today und versuch es noch einmal.';

  @override
  String get serverProblemTooOld =>
      'Auf diesem Server läuft eine Version von Sore Today, die diese App nicht mehr unterstützt.';

  @override
  String get serverProblemNoSignIn =>
      'Auf diesem Server ist keine Anmeldung aus der App möglich.';

  @override
  String serverSwitchTitle(String name) {
    return '$name verlassen?';
  }

  @override
  String serverSwitchBody(String name) {
    return 'Du wirst von $name abgemeldet. Dein Training bleibt auf diesem Handy und geht an den neuen Ort, sobald du dich dort anmeldest.';
  }

  @override
  String serverSwitchToDeviceBody(String name) {
    return 'Du wirst von $name abgemeldet. Dein Training bleibt auf diesem Handy, und nichts wird mehr synchronisiert. Was $name schon hat, bleibt dort.';
  }

  @override
  String get serverSwitch => 'Wechseln';

  @override
  String serverSignInTitle(String name) {
    return 'Bei $name anmelden';
  }

  @override
  String get serverSignInBody =>
      'Dein Training auf diesem Handy wird hochgeladen, sobald du angemeldet bist.';

  @override
  String get serverSignInLater => 'Nicht jetzt';

  @override
  String get accountServerTitle => 'Wo deine Daten liegen';

  @override
  String get serverPageIntro =>
      'Immer nur ein Ort. Beim Wechsel wirst du vom alten Server abgemeldet; dein Training bleibt auf diesem Handy.';

  @override
  String get accountSyncNotAllowed =>
      'Dieses Konto synchronisiert nicht mit diesem Server. Dein Training bleibt auf diesem Handy.';

  @override
  String accountNotAllowedOpen(String name) {
    return 'Kontoseite von $name öffnen';
  }

  @override
  String get shareLinkProgram => 'Link zum Programm';

  @override
  String get shareLinkRoutines => 'Link zu Routinen';

  @override
  String get shareMyLinks => 'Meine Links';

  @override
  String get sharePasteLink => 'Link öffnen';

  @override
  String linkSheetTitle(String name) {
    return 'Link zu „$name“';
  }

  @override
  String get linkMaking => 'Link wird erstellt …';

  @override
  String get linkCopy => 'Kopieren';

  @override
  String get linkCopied => 'Link kopiert';

  @override
  String get linkShare => 'Link teilen';

  @override
  String get linkListed => 'In der öffentlichen Bibliothek listen';

  @override
  String get linkListedOn => 'Alle können ihn in der Bibliothek finden.';

  @override
  String get linkListedOff => 'Nur wer den Link hat, kann ihn öffnen.';

  @override
  String linkSnapshot(String date) {
    return 'Zeigt den Plan vom $date';
  }

  @override
  String get linkRefresh => 'Aktualisieren';

  @override
  String get linkRefreshed => 'Der Link zeigt den Plan, wie er jetzt ist';

  @override
  String get linkRevoke => 'Link widerrufen';

  @override
  String linkRevokeTitle(String name) {
    return 'Link zu „$name“ widerrufen?';
  }

  @override
  String get linkRevokeBody =>
      'Die Seite funktioniert dann für niemanden mehr, der den Link hat. Schon hinzugefügte Pläne bleiben, wo sie sind.';

  @override
  String get linkRevoked => 'Link widerrufen';

  @override
  String get linkNeedsAccount =>
      'Links liegen auf einem Server. Melde dich bei einem Konto an, um einen zu erstellen, oder teile den Plan als Datei.';

  @override
  String get linkNotAllowed =>
      'Dieses Konto darf auf diesem Server nichts veröffentlichen. Du kannst den Plan trotzdem als Datei teilen.';

  @override
  String get linkShareFile => 'Als Datei teilen';

  @override
  String get linkFailed =>
      'Der Link konnte nicht erstellt werden. Prüf deine Verbindung und versuch es noch einmal.';

  @override
  String get linkNotOnServer =>
      'Dieser Plan ist noch nicht auf dem Server. Warte, bis er synchronisiert ist, und versuch es noch einmal.';

  @override
  String get linkQrLabel => 'QR-Code des Links';

  @override
  String get myLinksIntro =>
      'Öffentliche Links zu deinen Plänen. Alle, die einen Link haben, können seine Seite öffnen und den Plan hinzufügen.';

  @override
  String get myLinksEmpty => 'Noch keine Links';

  @override
  String get myLinksListed => 'In der Bibliothek';

  @override
  String get myLinksLinkOnly => 'Nur per Link';

  @override
  String get myLinksFailed => 'Deine Links konnten nicht geladen werden.';

  @override
  String get pasteLinkTitle => 'Geteilten Plan öffnen';

  @override
  String get pasteLinkBody =>
      'Füg den Link ein, den dir jemand geschickt hat. Das geht mit Plänen auf jedem Sore-Today-Server.';

  @override
  String get pasteLinkHint => 'https://…/p/…';

  @override
  String get pasteLinkPaste => 'Einfügen';

  @override
  String get pasteLinkOpen => 'Öffnen';

  @override
  String get pasteLinkInvalid => 'Das ist kein Link zu einem geteilten Plan.';

  @override
  String get sharedPlanTitle => 'Geteilter Plan';

  @override
  String sharedPlanBy(String author) {
    return 'Von $author';
  }

  @override
  String sharedPlanWeeks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Wochen',
      one: '$count Woche',
    );
    return '$_temp0';
  }

  @override
  String get sharedPlanAdd => 'Zu meinen Plänen hinzufügen';

  @override
  String get sharedPlanAddBody =>
      'Eine Kopie kommt zu deinen Plänen dazu. Eine Routine oder ein Programm, das du schon früher über diesen Link hinzugefügt hast, wird aktualisiert.';

  @override
  String get sharedPlanManaged =>
      'Dein Coach verwaltet deinen Plan und fügt darum auch Pläne hinzu. Schick deinem Coach diesen Link.';

  @override
  String get sharedPlanGone =>
      'Dieser Link funktioniert nicht mehr. Er wurde entfernt, oder die Adresse ist falsch geschrieben.';

  @override
  String get sharedPlanUnreachable =>
      'Der Plan konnte nicht geladen werden. Prüf deine Verbindung und versuch es noch einmal.';

  @override
  String get sharedPlanUnsupported =>
      'Dieser Plan braucht eine neuere Version der App.';

  @override
  String get sharedPlanRetry => 'Erneut versuchen';

  @override
  String get sharedPlanReport => 'Diesen Plan melden';

  @override
  String sharedPlanReportByHand(String address) {
    return 'Hier gibt es keine Mail-App. Schreib an $address';
  }

  @override
  String get myLinksProgram => 'Programm';

  @override
  String get myLinksRoutines => 'Routinen';

  @override
  String get linkWhoSees => 'Wer ihn öffnen kann';

  @override
  String dayNoteFrom(String coach) {
    return 'Notiz von $coach';
  }

  @override
  String get dayNoteFromCoach => 'Notiz von deinem Coach';

  @override
  String get dayNoteMarkRead => 'Als gelesen markieren';

  @override
  String get dayNoteRead => 'Gelesen';

  @override
  String get coachModeTitle => 'Ich bin Coach';

  @override
  String get coachModeHint =>
      'Zeigt hier deine Klienten mit Plänen, Mitteilungen und Einladungslinks';

  @override
  String coachModeOnWithClients(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'An, solange du $count Klienten coachst',
      one: 'An, solange du $count Klienten coachst',
    );
    return '$_temp0';
  }

  @override
  String get coachPageTitle => 'Dein Coach';

  @override
  String get coachPageRow => 'Coach';

  @override
  String coachSince(String date) {
    return 'Dein Coach seit $date';
  }

  @override
  String get coachTodayNote => 'Heute';

  @override
  String get coachNoNoteToday => 'Keine Notiz für heute.';

  @override
  String get coachEnd => 'Coaching beenden';

  @override
  String coachEndTitle(String coach) {
    return 'Coaching mit $coach beenden?';
  }

  @override
  String get coachEndBody =>
      'Dein Coach verliert den Zugriff auf dein Training und wird informiert. Dein Plan und deine Workouts bleiben, wie sie sind.';

  @override
  String get coachEnded => 'Coaching beendet';

  @override
  String get coachEndFailed =>
      'Das Coaching konnte nicht beendet werden. Prüf die Verbindung und versuch es noch einmal.';

  @override
  String get inviteTitle => 'Coaching-Einladung';

  @override
  String inviteFrom(String coach) {
    return '$coach will dich coachen';
  }

  @override
  String get inviteBody =>
      'Dein Coach plant deine Workouts und sieht dein Training und dein Körpergewicht. Schlaf, Bereitschaft, Check-ins und Körpermaße bleiben nur für dich.';

  @override
  String get inviteAccept => 'Annehmen';

  @override
  String inviteAccepted(String coach) {
    return '$coach ist jetzt dein Coach';
  }

  @override
  String get inviteInvalid =>
      'Diese Einladung ist nicht mehr gültig. Bitte deinen Coach um einen neuen Link.';

  @override
  String get inviteNeedsAccount =>
      'Melde dich in den Einstellungen bei deinem Konto an, um die Einladung anzunehmen.';

  @override
  String get inviteOwn => 'Das ist dein eigener Einladungslink.';

  @override
  String programStartsOn(String date) {
    return 'Beginnt: $date';
  }

  @override
  String get programNotStarted => 'Programm noch nicht gestartet';

  @override
  String get startProgramNow => 'Jetzt starten';

  @override
  String get startProgramNowHint => 'Beginn stattdessen heute';

  @override
  String linkChooseButton(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Link zu $count Routinen',
      one: 'Link zu 1 Routine',
      zero: 'Routinen wählen',
    );
    return '$_temp0';
  }

  @override
  String myLinksCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Links',
      one: '1 Link',
      zero: 'Links',
    );
    return '$_temp0';
  }

  @override
  String get settingsAboutSource => 'Quellcode';

  @override
  String settingsAboutSourceHint(String address) {
    return 'AGPL-3.0 · $address';
  }

  @override
  String liveRecordNotice(String exercise, String weight) {
    return 'Neuer Rekord · $exercise · $weight';
  }

  @override
  String get liveRecordExercise => 'diese Übung';

  @override
  String get liveRecordMedal => 'Persönlicher Rekord';

  @override
  String get exRepRecords => 'Wdh.-Rekorde';

  @override
  String get exRepRecordsHint =>
      'Das schwerste Gewicht für jede Wdh.-Zahl. Ein Satz zählt für seine Wdh. und jede kleinere Zahl.';

  @override
  String exRepRecordFrom(int reps) {
    return 'aus $reps Wdh.';
  }

  @override
  String get histDoAgain => 'Wiederholen';

  @override
  String get workoutNoteAdd => 'Notiz zu diesem Workout hinzufügen';

  @override
  String get workoutNoteTitle => 'Notiz zum Workout';

  @override
  String get workoutNoteHint => 'Wie es lief, was du nächstes Mal änderst';

  @override
  String get workoutNoteSave => 'Notiz speichern';

  @override
  String get rtRoutineNote => 'Notiz zur Routine';

  @override
  String get rtRoutineNoteHint => 'Steht oben in jedem Workout dieser Routine';

  @override
  String get coachClientsRow => 'Klienten';

  @override
  String coachClientsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Klienten',
      one: '$count Klient',
      zero: 'Noch keine Klienten',
    );
    return '$_temp0';
  }

  @override
  String get coachClientsTitle => 'Klienten';

  @override
  String get coachClientsEmpty =>
      'Noch keine Klienten. Schick einen Einladungslink aus „Coaching“ im Web.';

  @override
  String get coachOffline =>
      'Braucht eine Verbindung. Gezeigt wird, was zuletzt geladen wurde.';

  @override
  String get coachOfflineEmpty =>
      'Braucht eine Verbindung. Deine Klienten werden vom Server deines Kontos geladen.';

  @override
  String get coachActivity => 'Aktivität';

  @override
  String get coachActivityEmpty => 'Nichts in den letzten 14 Tagen.';

  @override
  String coachFeedFinished(String client, String title) {
    return '$client hat $title beendet';
  }

  @override
  String coachFeedMissed(String client, String title) {
    return '$client hat $title verpasst';
  }

  @override
  String get coachFeedMissedSession => 'eine geplante Einheit';

  @override
  String coachRecords(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Rekorde',
      one: '$count Rekord',
    );
    return '$_temp0';
  }

  @override
  String coachLastWorkout(String title, String when) {
    return 'Zuletzt: $title, $when';
  }

  @override
  String get coachNoWorkoutYet => 'Noch kein Workout';

  @override
  String coachWeekDone(int done, int planned) {
    return '$done von $planned diese Woche erledigt';
  }

  @override
  String coachWeekDoneUnplanned(int done) {
    String _temp0 = intl.Intl.pluralLogic(
      done,
      locale: localeName,
      other: '$done Workouts diese Woche',
      one: '$done Workout diese Woche',
      zero: 'Diese Woche nichts gemacht',
    );
    return '$_temp0';
  }

  @override
  String coachProgramWeek(String name, int week, int weeks) {
    return '$name · Woche $week von $weeks';
  }

  @override
  String coachProgramWeekOpen(String name, int week) {
    return '$name · Woche $week';
  }

  @override
  String get coachProgramPaused => 'Pausiert';

  @override
  String get coachProgramEndsSoon => 'Endet bald';

  @override
  String get coachNoProgram => 'Kein Programm aktiv';

  @override
  String get clientThisWeek => 'Diese Woche';

  @override
  String get clientRecentWorkouts => 'Letzte Workouts';

  @override
  String get clientNoRecentWorkouts =>
      'Keine beendeten Workouts in den letzten fünf Wochen.';

  @override
  String get clientWorkoutOpen => 'Nicht beendet';

  @override
  String get clientDayMissed => 'Verpasst';

  @override
  String get clientNoteUnread => 'Noch nicht gelesen';

  @override
  String get clientAddDayNote => 'Notiz hinzufügen';

  @override
  String get clientPrivateNotes => 'Private Notizen';

  @override
  String get clientPrivateNotesHint => 'Nur du siehst diese.';

  @override
  String get clientAddPrivateNote => 'Private Notiz hinzufügen';

  @override
  String get clientNoPrivateNotes => 'Noch keine privaten Notizen.';

  @override
  String dayNoteEditorTitle(String day) {
    return 'Notiz für $day';
  }

  @override
  String dayNoteEditorHint(String client) {
    return 'Was sollte $client für diesen Tag wissen?';
  }

  @override
  String get dayNoteDelete => 'Notiz löschen';

  @override
  String get privateNoteEditorTitle => 'Private Notiz';

  @override
  String get privateNoteEditorHint => 'Nur du siehst diese Notiz';

  @override
  String get privateNoteDelete => 'Notiz löschen';

  @override
  String get coachSaveFailed =>
      'Nicht gespeichert. Prüf die Verbindung und versuch es noch einmal.';

  @override
  String get clientEnd => 'Coaching beenden';

  @override
  String clientEndTitle(String name) {
    return 'Coaching von $name beenden?';
  }

  @override
  String get clientEndBody =>
      'Plan und Training gehören weiter der Person. Du siehst sie nicht mehr, kannst ihren Plan nicht mehr ändern, und sie wird informiert.';

  @override
  String clientEnded(String name) {
    return 'Du coachst $name nicht mehr';
  }

  @override
  String get clientWorkout => 'Workout';

  @override
  String get clientExercise => 'Übung';

  @override
  String get clientExerciseSkipped => 'Ausgelassen';

  @override
  String clientExercises(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Übungen',
      one: '$count Übung',
      zero: 'Keine Übungen',
    );
    return '$_temp0';
  }

  @override
  String get clientNoExercises => 'Keine Übungen';

  @override
  String get clientNoSets => 'Keine Sätze eingetragen';

  @override
  String clientSets(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Sätze',
      one: '$count Satz',
      zero: 'Keine Sätze',
    );
    return '$_temp0';
  }

  @override
  String clientWorkSets(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Arbeitssätze',
      one: '$count Arbeitssatz',
    );
    return '$_temp0';
  }

  @override
  String clientSetRir(String rir) {
    return 'RIR $rir';
  }

  @override
  String get clientRecordHeaviest => 'Schwerstes Gewicht';

  @override
  String get clientRecordOneRepMax => 'Bestes geschätztes 1RM';

  @override
  String get clientRecordReps => 'Meiste Wdh.';

  @override
  String get clientRecordVolume => 'Bestes Volumen einer Einheit';

  @override
  String get clientRecordTime => 'Längste Zeit';

  @override
  String get clientRecordDistance => 'Weiteste Distanz';

  @override
  String get clientMonth => 'Monat';

  @override
  String get clientMonthBack => 'Voriger Monat';

  @override
  String get clientMonthNext => 'Nächster Monat';

  @override
  String get clientLegendDone => 'Erledigt';

  @override
  String get clientLegendNote => 'Notiz';

  @override
  String get clientPlanSession => 'Einheit planen';

  @override
  String get clientPlanTitle => 'Plan';

  @override
  String clientPlanOf(String name) {
    return 'Plan von $name';
  }

  @override
  String get clientPlanLoading => 'Programme und Routinen';

  @override
  String clientPlanCounts(int programs, int routines) {
    String _temp0 = intl.Intl.pluralLogic(
      programs,
      locale: localeName,
      other: '$programs Programme',
      one: '$programs Programm',
      zero: 'Keine Programme',
    );
    String _temp1 = intl.Intl.pluralLogic(
      routines,
      locale: localeName,
      other: '$routines Routinen',
      one: '$routines Routine',
      zero: 'keine Routinen',
    );
    return '$_temp0 · $_temp1';
  }

  @override
  String clientFollowing(String program) {
    return 'Folgt $program';
  }

  @override
  String get clientFollowingNow => 'Läuft gerade';

  @override
  String get clientPrograms => 'Programme';

  @override
  String get clientRoutines => 'Routinen';

  @override
  String get clientNoPrograms => 'Keine Programme';

  @override
  String get clientNoRoutines => 'Keine Routinen';

  @override
  String get clientFolderEmpty => 'Keine Routinen in diesem Ordner';

  @override
  String clientProgramShape(int weeks, int days) {
    String _temp0 = intl.Intl.pluralLogic(
      weeks,
      locale: localeName,
      other: '$weeks Wochen',
      one: '$weeks Woche',
      zero: 'Keine Wochen festgelegt',
    );
    String _temp1 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days Tage',
      one: '$days Tag',
    );
    return '$_temp0 · $_temp1';
  }

  @override
  String get clientPlanEditHint =>
      'Um den Inhalt eines Programms oder einer Routine zu ändern, bearbeite deine eigene Kopie und gib sie noch einmal. Die Kopie des Klienten wird aktualisiert, nicht verdoppelt.';

  @override
  String get clientRemove => 'Aus dem Plan entfernen';

  @override
  String clientRemoveTitle(String name) {
    return '$name entfernen?';
  }

  @override
  String get clientRemoveBody =>
      'Es verschwindet aus dem Plan des Klienten. Damit gemachte Workouts bleiben.';

  @override
  String clientRemoved(String name) {
    return '$name entfernt';
  }

  @override
  String get clientRunTitle => 'Programm';

  @override
  String clientRunCycle(int cycle) {
    return 'Zyklus $cycle';
  }

  @override
  String clientRunStarted(String day) {
    return 'begonnen: $day';
  }

  @override
  String clientRunStarts(String day) {
    return 'beginnt: $day';
  }

  @override
  String get clientRunPaused => 'pausiert';

  @override
  String get clientRunPause => 'Pausieren';

  @override
  String get clientRunResume => 'Fortsetzen';

  @override
  String get clientRunStop => 'Stoppen';

  @override
  String get clientRunPausedDone => 'Programm pausiert';

  @override
  String get clientRunResumed => 'Programm fortgesetzt';

  @override
  String get clientRunStopped => 'Programm gestoppt';

  @override
  String get clientRunStartTitle => 'Programm starten';

  @override
  String get clientRunSwitchTitle => 'Zu anderem Programm wechseln';

  @override
  String get clientRunProgram => 'Programm';

  @override
  String get clientRunStartsOn => 'Beginnt am';

  @override
  String get clientRunRestart => 'Ab Woche 1';

  @override
  String get clientRunStart => 'Starten';

  @override
  String get clientRunSwitch => 'Wechseln';

  @override
  String get clientRunStartedDone => 'Programm gestartet';

  @override
  String get coachAccept => 'Annehmen';

  @override
  String get coachDecline => 'Ablehnen';

  @override
  String get coachAccepted => 'Anfrage angenommen';

  @override
  String get coachDeclined => 'Anfrage abgelehnt';

  @override
  String get coachWithdraw => 'Zurückziehen';

  @override
  String get coachWithdrawn => 'Anfrage zurückgezogen';

  @override
  String get coachRequestsIncoming => 'Anfragen an dich';

  @override
  String get coachRequestsSent => 'Von dir gesendete Anfragen';

  @override
  String coachRequestFrom(String coach) {
    return '$coach will dich coachen';
  }

  @override
  String coachRequestTo(String client) {
    return 'Warten auf Antwort: $client';
  }

  @override
  String get coachRequestExists =>
      'Mit diesem Mitglied gibt es schon eine Anfrage oder Verbindung';

  @override
  String get coachRequestGone => 'Diese Anfrage wurde schon beantwortet';

  @override
  String get coachCycle => 'Du coachst diese Person schon';

  @override
  String get coachMemberNotFound => 'Kein Mitglied hat diese ID';

  @override
  String get coachMemberInvalid => 'Das ist keine Mitglieds-ID';

  @override
  String get coachMemberSelf => 'Das ist deine eigene Mitglieds-ID';

  @override
  String get coachMemberHasCoach => 'Dieses Mitglied hat schon einen Coach';

  @override
  String get coachOfflineChange =>
      'Braucht eine Verbindung. Nichts wurde geändert.';

  @override
  String get coachGivePlan => 'Plan geben';

  @override
  String get coachInvite => 'Einladen';

  @override
  String get coachInviteLink => 'Einladungslink';

  @override
  String get coachInviteLinkHint =>
      'Zeig den QR-Code oder schick den Link. Wer ihn angemeldet öffnet, wird nach dem Bestätigen dein Klient.';

  @override
  String get coachInviteMake => 'Einladungslink erstellen';

  @override
  String get coachInvitesOpen => 'Offene Links';

  @override
  String coachInviteDates(String made, String ends) {
    return 'Erstellt $made · endet $ends';
  }

  @override
  String get coachInviteRevoke => 'Widerrufen';

  @override
  String get coachInviteRevoked => 'Link widerrufen';

  @override
  String get coachInviteMember => 'Per Mitglieds-ID';

  @override
  String get coachInviteMemberHint =>
      'Frag nach der Mitglieds-ID im Profil. Die Anfrage wird in der App oder im Web beantwortet.';

  @override
  String get coachInviteSend => 'Anfrage senden';

  @override
  String get coachInviteSent => 'Anfrage gesendet';

  @override
  String get coachInviteSheetTitle => 'Dein Einladungslink';

  @override
  String coachInviteSheetBody(String day) {
    return 'Funktioniert einmal, bis $day.';
  }

  @override
  String get coachInviteQr => 'QR-Code des Einladungslinks';

  @override
  String get coachNotifications => 'Mitteilungen';

  @override
  String get coachNotificationsEmpty => 'Noch nichts';

  @override
  String get coachReadAll => 'Alle gelesen';

  @override
  String coachUnread(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ungelesen',
      one: '$count ungelesen',
    );
    return '$_temp0';
  }

  @override
  String get coachSomeone => 'Jemand';

  @override
  String coachNoteRequest(String who) {
    return '$who hat dir eine Coaching-Anfrage geschickt';
  }

  @override
  String coachNoteJoined(String who) {
    return '$who ist jetzt dein Klient';
  }

  @override
  String coachNoteDeclined(String who) {
    return '$who hat deine Coaching-Anfrage abgelehnt';
  }

  @override
  String coachNoteCoachEnded(String who) {
    return '$who hat die Coaching-Verbindung beendet';
  }

  @override
  String coachNoteLeft(String who) {
    return '$who hat die Coaching-Verbindung verlassen';
  }

  @override
  String coachNoteFinished(String who, String title) {
    return '$who hat $title beendet';
  }

  @override
  String coachNoteFinishedRecords(String who, String title, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Rekorden',
      one: '$count Rekord',
    );
    return '$who hat $title mit $_temp0 beendet';
  }

  @override
  String get coachNoteAWorkout => 'ein Workout';

  @override
  String get coachNoteOther => 'Neues zum Coaching';

  @override
  String coachPlannedOn(String day) {
    return 'Geplant: $day';
  }

  @override
  String get giveWhat => 'Was';

  @override
  String get giveTo => 'An';

  @override
  String get giveProgram => 'Programm';

  @override
  String get giveRoutines => 'Routinen';

  @override
  String get giveFolder => 'Ordner';

  @override
  String get giveNoPrograms => 'Du hast noch keine eigenen Programme';

  @override
  String get giveNoRoutines => 'Du hast noch keine Routinen';

  @override
  String get giveNoFolders => 'Du hast noch keine Ordner';

  @override
  String get giveAgainHint =>
      'Jeder Klient bekommt eine eigene Kopie. Gibst du dasselbe noch einmal, wird sie aktualisiert.';

  @override
  String giveToClients(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Klienten geben',
      one: '$count Klienten geben',
      zero: 'Klienten wählen',
    );
    return '$_temp0';
  }

  @override
  String giveDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Klienten gegeben',
      one: '$count Klienten gegeben',
    );
    return '$_temp0';
  }

  @override
  String givePrograms(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Programme',
      one: '$count Programm',
    );
    return '$_temp0';
  }

  @override
  String giveRoutinesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Routinen',
      one: '$count Routine',
    );
    return '$_temp0';
  }

  @override
  String giveFolders(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Ordner',
      one: '$count Ordner',
    );
    return '$_temp0';
  }

  @override
  String get giveClose => 'Fertig';

  @override
  String plannedSheetTitle(String day) {
    return 'Plan für $day';
  }

  @override
  String get plannedStrength => 'Kraft';

  @override
  String get plannedCardio => 'Cardio';

  @override
  String get plannedRoutine => 'Routine';

  @override
  String get plannedNoRoutines =>
      'Der Klient hat keine Routinen. Gib ihm eine oder benenne die Einheit unten.';

  @override
  String get plannedCardioType => 'Art';

  @override
  String get plannedTitle => 'Titel';

  @override
  String get plannedMinutes => 'Minuten';

  @override
  String get plannedRemove => 'Einheit entfernen';

  @override
  String get plannedRemoveTitle => 'Diese Einheit entfernen?';

  @override
  String get plannedRemoveBody =>
      'Sie verschwindet aus der Woche des Klienten. Damit schon gemachte Workouts bleiben.';

  @override
  String get plannedRemoved => 'Einheit entfernt';

  @override
  String get plannedSaved => 'Einheit gespeichert';

  @override
  String skipLeftoverTitleOne(String unit, String day, int week) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'Zyklus',
      'other': 'Woche',
    });
    return '$_temp0 $week: $day ist noch offen';
  }

  @override
  String skipLeftoverTitleMany(String unit, int week, int count) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'Zyklus',
      'other': 'Woche',
    });
    return '$_temp0 $week: noch $count Tage offen';
  }

  @override
  String skipLeftoverBody(String unit, String days, int next) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'Zyklus',
      'other': 'Woche',
    });
    return 'Eine neue Woche hat begonnen. Mach jetzt $days oder starte $_temp0 $next.';
  }

  @override
  String skipLeftoverBodyEnd(String days) {
    return 'Eine neue Woche hat begonnen. Mach jetzt $days oder beende das Programm hier.';
  }

  @override
  String skipLeftoverDo(String day) {
    return '$day machen';
  }

  @override
  String skipLeftoverStart(String unit, int week) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'Zyklus',
      'other': 'Woche',
    });
    return '$_temp0 $week starten';
  }

  @override
  String get skipLeftoverFinish => 'Programm beenden';

  @override
  String get skipLeftoverLater => 'Später';

  @override
  String skipNoticeNext(String unit, String days, String day, int week) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'Zyklus',
      'other': 'Woche',
    });
    return '$days ausgelassen. Danach: $_temp0 $week · $day';
  }

  @override
  String skipNoticeEnd(String days) {
    return '$days ausgelassen. Das Programm ist fertig.';
  }

  @override
  String skipNoticeAutoNext(String unit, String days, String day, int week) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'Zyklus',
      'other': 'Woche',
    });
    return 'Eine neue Woche hat begonnen: $days ausgelassen. Danach: $_temp0 $week · $day';
  }

  @override
  String skipNoticeAutoEnd(String days) {
    return 'Eine neue Woche hat begonnen: $days ausgelassen. Das Programm ist fertig.';
  }

  @override
  String skipNoticeCarriedOn(String unit, String day, int week) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'Zyklus',
      'other': 'Woche',
    });
    return '$_temp0 $week geht weiter mit $day.';
  }

  @override
  String get skipButton => 'Auslassen';

  @override
  String skipSheetTitle(String day) {
    return '$day auslassen?';
  }

  @override
  String get skipThisDay => 'Diesen Tag auslassen';

  @override
  String skipRestOfWeek(String unit, int week) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'Zyklus',
      'other': 'Woche',
    });
    return 'Rest von $_temp0 $week auslassen';
  }

  @override
  String skipNextIs(String unit, String day, int week) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'Zyklus',
      'other': 'Woche',
    });
    return 'Danach: $_temp0 $week · $day';
  }

  @override
  String get skipEndsProgram => 'Damit endet das Programm';

  @override
  String get skipDoAnyway => 'Trotzdem machen';

  @override
  String get daySkipped => 'Ausgelassen';

  @override
  String skipAnywayNotice(String day) {
    return '$day ist wieder als Nächstes dran.';
  }

  @override
  String skipWeekSkipped(int count) {
    return '$count ausgelassen';
  }

  @override
  String get settingsWeekLeftover =>
      'Wenn eine Woche endet und Tage offen sind';

  @override
  String get settingsWeekLeftoverAsk => 'Fragen';

  @override
  String get settingsWeekLeftoverAskHint =>
      '„Heute“ fragt, ob du die offenen Tage machen oder die nächste Woche starten willst.';

  @override
  String get settingsWeekLeftoverCarryOn => 'Weitermachen';

  @override
  String get settingsWeekLeftoverCarryOnHint =>
      'Mach weiter, wo du aufgehört hast: Die offenen Tage kommen zuerst, egal was der Kalender sagt.';

  @override
  String get settingsWeekLeftoverNextWeek => 'Nächste Woche';

  @override
  String get settingsWeekLeftoverNextWeekHint =>
      'Starte die nächste Woche: Die offenen Tage werden ausgelassen, sobald eine neue Woche beginnt.';

  @override
  String coachProgramStarts(String name, String day) {
    return '$name · beginnt: $day';
  }

  @override
  String coachFeedSkipped(String name, int week, String day, String program) {
    return '$name hat Woche $week · $day aus $program ausgelassen';
  }

  @override
  String cardioPlanZone(String amount, int zone) {
    return '$amount Zone $zone';
  }

  @override
  String cardioPlanZones(String amount, int from, int to) {
    return '$amount Zonen $from–$to';
  }

  @override
  String cardioBlocksDone(int done, int total) {
    return '$done von $total Blöcken';
  }

  @override
  String cardioBlocksShort(int done, int total) {
    return '$done/$total Blöcke';
  }

  @override
  String cardioRoundsDone(int done, int total) {
    return '$done von $total Runden';
  }

  @override
  String cardioTimeOf(String done, String total) {
    return '$done von $total';
  }

  @override
  String get summaryIntervals => 'Intervalle';

  @override
  String get summaryBlocks => 'Blöcke';

  @override
  String get summaryAvgHeart => 'Ø Puls';

  @override
  String get phaseNotRun => 'Nicht gemacht';

  @override
  String phaseEditTitle(String phase, String planned) {
    return '$phase · geplant $planned';
  }

  @override
  String get phaseHeartField => 'bpm';

  @override
  String get phaseSave => 'Speichern';

  @override
  String cardioBlockOf(int block, int blocks) {
    return 'Block $block von $blocks';
  }

  @override
  String get cardioEndSession => 'Einheit beenden';

  @override
  String get cardioSkipSession => 'Einheit auslassen';

  @override
  String cardioIntervalsDone(int done, int total) {
    return 'Intervalle · $done von $total Runden';
  }

  @override
  String get phaseClear => 'Leeren';

  @override
  String get settingsLanguage => 'Sprache';

  @override
  String get settingsLanguagePhone => 'Wie auf dem Handy';

  @override
  String get obLanguageTitle => 'Welche Sprache möchtest du?';

  @override
  String get obLanguageHint => 'Du kannst sie später im Profil ändern.';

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
    return '$first und $last';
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
  String get heartRateStrap => 'Gurt';

  @override
  String get bandYellow => 'Gelb';

  @override
  String get bandOrange => 'Orange';

  @override
  String get bandRed => 'Rot';

  @override
  String get bandPink => 'Rosa';

  @override
  String get bandPurple => 'Lila';

  @override
  String get bandBlue => 'Blau';

  @override
  String get bandGreen => 'Grün';

  @override
  String get bandBrown => 'Braun';

  @override
  String get bandBlack => 'Schwarz';

  @override
  String get bandGrey => 'Grau';

  @override
  String get bandOther => 'Band';

  @override
  String get eqDumbbell => 'Kurzhanteln';

  @override
  String get eqAdjustableDumbbells => 'Verstellbare Kurzhanteln';

  @override
  String get eqDumbbellHandles => 'Ladbare Kurzhantelgriffe';

  @override
  String get eqBarbell => 'Langhantel';

  @override
  String get eqEzBar => 'SZ-Stange';

  @override
  String get eqTrapBar => 'Trap-Bar';

  @override
  String get eqSafetySquatBar => 'Safety-Squat-Bar';

  @override
  String get eqFixedBarbells => 'Langhanteln mit Festgewicht';

  @override
  String get eqWeightPlates => 'Hantelscheiben';

  @override
  String get eqKettlebell => 'Kettlebells';

  @override
  String get eqMedicineBall => 'Medizinball';

  @override
  String get eqSlamBall => 'Slamball';

  @override
  String get eqSandbag => 'Sandsack';

  @override
  String get eqWeightVest => 'Gewichtsweste';

  @override
  String get eqDipBelt => 'Dipgürtel';

  @override
  String get eqAnkleWeights => 'Fußgewichte';

  @override
  String get eqFlatBench => 'Flachbank';

  @override
  String get eqAdjustableBench => 'Verstellbare Bank';

  @override
  String get eqInclineBench => 'Schrägbank';

  @override
  String get eqDeclineBench => 'Negativbank';

  @override
  String get eqBenchPressStation => 'Bankdrückstation';

  @override
  String get eqPreacherBench => 'Scottbank';

  @override
  String get eqSquatRack => 'Squat-Rack';

  @override
  String get eqPowerRack => 'Power-Rack';

  @override
  String get eqSmithMachine => 'Multipresse';

  @override
  String get eqPullUpBar => 'Klimmzugstange';

  @override
  String get eqDipStation => 'Dip-Station';

  @override
  String get eqCaptainsChair => 'Beinheber-Station';

  @override
  String get eqRomanChair => 'Hyperextension-Bank';

  @override
  String get eqGluteHamDeveloper => 'Glute-Ham-Developer';

  @override
  String get eqLandmine => 'Landmine';

  @override
  String get eqPlyoBox => 'Plyobox';

  @override
  String get eqStepPlatform => 'Stepbrett';

  @override
  String get eqDualCable => 'Doppelter Kabelzugturm';

  @override
  String get eqCableCrossover => 'Cable Crossover';

  @override
  String get eqSingleCable => 'Einzelner Kabelzugturm';

  @override
  String get eqLatPulldown => 'Latzug';

  @override
  String get eqSeatedCableRow => 'Rudern am Kabelzug';

  @override
  String get eqRopeAttachment => 'Trizepsseil';

  @override
  String get eqStraightBarAttachment => 'Gerader Kabelgriff';

  @override
  String get eqVBarAttachment => 'V-Griff';

  @override
  String get eqLatBarAttachment => 'Latstange';

  @override
  String get eqDHandles => 'Einhandgriffe';

  @override
  String get eqAnkleStrap => 'Fußschlaufe';

  @override
  String get eqLegPress => 'Beinpresse';

  @override
  String get eqHackSquat => 'Hackenschmidt';

  @override
  String get eqPendulumSquat => 'Pendulum Squat';

  @override
  String get eqBeltSquat => 'Belt Squat';

  @override
  String get eqLegExtension => 'Beinstrecker';

  @override
  String get eqSeatedLegCurl => 'Beinbeuger sitzend';

  @override
  String get eqLyingLegCurl => 'Beinbeuger liegend';

  @override
  String get eqStandingLegCurl => 'Beinbeuger stehend';

  @override
  String get eqHipAbductor => 'Abduktorenmaschine';

  @override
  String get eqHipAdductor => 'Adduktorenmaschine';

  @override
  String get eqHipThrustMachine => 'Hip-Thrust-Maschine';

  @override
  String get eqGluteKickback => 'Glute-Kickback-Maschine';

  @override
  String get eqStandingCalfRaise => 'Wadenheben stehend';

  @override
  String get eqSeatedCalfRaise => 'Wadenheben sitzend';

  @override
  String get eqChestPress => 'Brustpresse';

  @override
  String get eqInclineChestPress => 'Schrägbrustpresse';

  @override
  String get eqPecDeck => 'Butterfly / Reverse Butterfly';

  @override
  String get eqShoulderPress => 'Schulterpresse';

  @override
  String get eqLateralRaiseMachine => 'Seithebemaschine';

  @override
  String get eqRowMachine => 'Rudermaschine mit Brustpolster';

  @override
  String get eqTBarRow => 'T-Bar-Rudern';

  @override
  String get eqPulldownMachine => 'Latzug mit Scheiben';

  @override
  String get eqPulloverMachine => 'Überzugmaschine';

  @override
  String get eqAssistedPullUp => 'Klimmzug-/Dip-Maschine mit Hilfe';

  @override
  String get eqBicepCurlMachine => 'Bizepsmaschine';

  @override
  String get eqTricepsMachine => 'Trizeps-/Dip-Maschine';

  @override
  String get eqBackExtension => 'Rückenstrecker';

  @override
  String get eqReverseHyper => 'Reverse Hyper';

  @override
  String get eqAbCrunchMachine => 'Bauchmaschine';

  @override
  String get eqRotaryTorso => 'Rumpfrotation';

  @override
  String get eqResistanceBands => 'Widerstandsbänder';

  @override
  String get eqLoopBands => 'Loop-Bänder';

  @override
  String get eqPullUpBands => 'Klimmzugbänder';

  @override
  String get eqSuspensionTrainer => 'Schlingentrainer';

  @override
  String get eqRings => 'Turnringe';

  @override
  String get eqTreadmill => 'Laufband';

  @override
  String get eqRowingMachine => 'Rudergerät';

  @override
  String get eqStationaryBike => 'Ergometer';

  @override
  String get eqRecumbentBike => 'Liegeergometer';

  @override
  String get eqSpinBike => 'Spinning-Bike';

  @override
  String get eqAirBike => 'Air Bike';

  @override
  String get eqElliptical => 'Crosstrainer';

  @override
  String get eqStairClimber => 'Stepper';

  @override
  String get eqSkiErg => 'SkiErg';

  @override
  String get eqArmErgometer => 'Armergometer';

  @override
  String get eqJumpRope => 'Springseil';

  @override
  String get eqPool => 'Schwimmbecken';

  @override
  String get eqAbWheel => 'Bauchroller';

  @override
  String get eqStabilityBall => 'Gymnastikball';

  @override
  String get eqBosu => 'BOSU-Ball';

  @override
  String get eqFoamRoller => 'Faszienrolle';

  @override
  String get eqExerciseMat => 'Trainingsmatte';

  @override
  String get eqSled => 'Gewichtsschlitten';

  @override
  String get eqBattleRopes => 'Battle Ropes';

  @override
  String get eqClimbingRope => 'Kletterseil';

  @override
  String get eqStretchingStrap => 'Dehngurt';

  @override
  String get eqParallettes => 'Parallettes';

  @override
  String get eqHandGripper => 'Handtrainer';

  @override
  String get eqWristRoller => 'Wrist Roller';

  @override
  String get eqTire => 'Reifen';

  @override
  String get eqSledgehammer => 'Vorschlaghammer';

  @override
  String get permCamera =>
      'Fortschrittsfotos und Fotos deiner eigenen Übungen aufnehmen. Sie bleiben auf diesem iPhone und werden nie hochgeladen.';

  @override
  String get permPhotos =>
      'Fortschrittsfotos und Fotos deiner eigenen Übungen auswählen. Sie bleiben auf diesem iPhone und werden nie hochgeladen.';

  @override
  String get permHealthRead =>
      'Körpergewicht, Körperfett und Magermasse lesen, um ihren Trend zu zeigen (bleibt auf diesem iPhone), Workouts aus anderen Apps mit ihrem Puls importieren und Schlaf, Puls, Herzfrequenzvariabilität, Atemfrequenz, Blutsauerstoff, Handgelenktemperatur, Schritte, aktive Energie und VO2 max lesen, um deinen Schlaf und deine Erholung zu bewerten. Wenn du dich anmeldest, werden importierte Workouts mit deinem Konto synchronisiert; Schlaf-, Herz- und Aktivitätsdaten nur, wenn du das einschaltest.';

  @override
  String get permHealthWrite =>
      'Deine beendeten Workouts, mit der Route einer per GPS aufgezeichneten Tour, sowie Körpergewicht und Körperfett in Apple Health speichern.';

  @override
  String get permLocation =>
      'Die Distanz messen und die Route eines Laufs, Spaziergangs, einer Radtour oder Wanderung zeichnen, die du mit GPS aufzeichnen willst. Dein Standort wird nur gelesen, solange diese Einheit aufgezeichnet wird. Die Route wird nicht an unseren Server gesendet; sie kann in Apple Health gespeichert werden.';

  @override
  String get permLocationAlways =>
      'Sore Today fragt nie nach deinem ständigen Standort. Er wird nur gelesen, während eine Tour aufgezeichnet wird, die du mit GPS verfolgen willst, auch bei gesperrtem Bildschirm.';

  @override
  String get permBluetooth =>
      'Den Puls deines Brustgurts oder Armbands während der Workouts lesen.';

  @override
  String get permWatchHealthRead =>
      'Deinen Puls während eines Workouts zeigen.';

  @override
  String get permWatchHealthWrite =>
      'Deine Workouts mit Puls, Kalorien, Distanz und Routen in Apple Health speichern.';

  @override
  String get permWatchLocation =>
      'Route, Distanz und Pace deiner Läufe, Radtouren, Wanderungen und Schwimmeinheiten im Freien aufzeichnen.';

  @override
  String get healthPrivacyTitle => 'So nutzt Sore Today Gesundheitsdaten';

  @override
  String get healthPrivacyReads =>
      'Die App liest Schlaf, Puls, Ruhepuls, Herzfrequenzvariabilität, Atmung, Blutsauerstoff, Hauttemperatur, Schritte, aktive Energie, VO2 max, Körpergewicht, Körperfett, Magermasse und Workouts anderer Apps, um deine Bereitschaft, deine Erholung, deinen Körper und dein Training zu zeigen.';

  @override
  String get healthPrivacyWrites =>
      'Sie schreibt die Workouts, die du beendest, mit Distanz und Route, sowie das Körpergewicht und Körperfett, das du einträgst.';

  @override
  String get healthPrivacyAccount =>
      'Ohne Konto bleibt alles auf diesem Handy. Mit Konto werden Workouts anderer Apps mit deinem Training synchronisiert, Schlaf-, Herz- und Aktivitätsdaten nur, wenn du „Gesundheitsdaten synchronisieren“ einschaltest. Körpergewicht, Körperfett und Magermasse aus Health Connect verlassen dieses Handy nie.';

  @override
  String get healthPrivacyNever =>
      'Die Daten werden nie verkauft und nie für Werbung genutzt.';

  @override
  String get healthPrivacyOpen => 'Datenschutzerklärung lesen';

  @override
  String get healthPrivacyClose => 'Schließen';

  @override
  String get waWarmupsDone => 'Aufwärmen fertig';

  @override
  String get waSkipSet => 'Satz auslassen';

  @override
  String get waAddSet => 'Satz hinzufügen';

  @override
  String get waChangeExercise => 'Übung tauschen';

  @override
  String get waSkipExercise => 'Übung auslassen';

  @override
  String get waCompleteExercise => 'Übung abschließen';

  @override
  String get waEffort => 'Anstrengung';

  @override
  String get waEndWorkout => 'Workout beenden';

  @override
  String get waNotes => 'Notizen';

  @override
  String get waMoreOnIphone => 'Mehr am iPhone';

  @override
  String get waChange => 'Ändern';

  @override
  String get waRepsInReserve => 'Wdh. in Reserve';

  @override
  String get waDone => 'Fertig';

  @override
  String get waSaved => 'Gesichert';

  @override
  String waSavedKm(String km) {
    return 'Gesichert · $km km';
  }

  @override
  String waStartingNow(String name) {
    return '$name beginnt';
  }

  @override
  String waNextIn(String phase) {
    return '$phase in';
  }

  @override
  String get waAboveRange => 'Über Bereich · rausnehmen';

  @override
  String get waBelowRange => 'Unter Bereich · anziehen';

  @override
  String waAboveZone(String zone) {
    return 'Über Zone $zone · rausnehmen';
  }

  @override
  String waBelowZone(String zone) {
    return 'Unter Zone $zone · anziehen';
  }

  @override
  String get waGoalReached => 'Ziel erreicht · weiter oder beenden';

  @override
  String get waPausedOnIphone => 'Am iPhone pausiert';

  @override
  String get waResumed => 'Läuft weiter';

  @override
  String get waPaused => 'Pausiert';

  @override
  String waOf(String index, String count) {
    return '$index von $count';
  }

  @override
  String get waStillGoing => 'Noch dabei?';

  @override
  String get waNothingLogged => 'Seit einer Weile nichts eingetragen.';

  @override
  String get waIphoneUnreachable => 'iPhone nicht erreichbar.';

  @override
  String get waKeepGoing => 'Weitermachen';

  @override
  String get waStopOnWatch => 'Auf Watch stoppen';

  @override
  String get waStopSavesNothing =>
      'Auf der Watch stoppen sichert nichts in Health.';

  @override
  String get waNotConnected => 'iPhone nicht verbunden';

  @override
  String get waNotConnectedKept =>
      'iPhone nicht verbunden. Sätze bleiben auf der Watch.';

  @override
  String waZone(String zone) {
    return 'Zone $zone';
  }

  @override
  String waZoneShort(String zone) {
    return 'Z$zone';
  }

  @override
  String get waInRange => 'Im Bereich';

  @override
  String get waBelow => 'Darunter · anziehen';

  @override
  String get waAbove => 'Darüber · rausnehmen';

  @override
  String get waSuggestedSame => 'Vorschlag · wie letztes Mal';

  @override
  String get waSuggestedOnly => 'Vorschlag · kein letztes Mal';

  @override
  String get waSuggested => 'Vorschlag';

  @override
  String get waLastTime => 'Letztes Mal';

  @override
  String get waEnteredOnPhone => 'Am Handy eingegeben';

  @override
  String get waEnteredOther => 'Andere';

  @override
  String get waEnteredShowOthers =>
      'Am Handy eingegeben. Vorschlag und letztes Mal zeigen';

  @override
  String get waUsePhone => 'Werte vom Handy nutzen';

  @override
  String get waExercises => 'Übungen';

  @override
  String waLast(String values) {
    return 'Zuletzt $values';
  }

  @override
  String get waElapsed => 'Vergangen';

  @override
  String get waVolume => 'Volumen';

  @override
  String get waSets => 'Sätze';

  @override
  String get waHeartRate => 'Puls';

  @override
  String waHeartRateFrom(String source) {
    return 'Puls · $source';
  }

  @override
  String get waBackToSet => 'Zurück zum Satz';

  @override
  String get waReps => 'Wdh.';

  @override
  String get waWeight => 'Gewicht';

  @override
  String get waLoad => 'Last';

  @override
  String get waStopAlert => 'Krone drehen oder tippen zum Stoppen';

  @override
  String get waTimeInZone => 'Zeit in Zone';

  @override
  String get waNextSegment => 'Nächster Abschnitt';

  @override
  String get waLeft => 'Übrig';

  @override
  String get waDistance => 'Distanz';

  @override
  String get waPace => 'Pace';

  @override
  String get waAvgHeartRate => 'Ø Puls';

  @override
  String get waTarget => 'Ziel';

  @override
  String get waPlan => 'Plan';

  @override
  String get waResume => 'Fortsetzen';

  @override
  String get waPause => 'Pausieren';

  @override
  String get waLockWater => 'Wassersperre';

  @override
  String get waZoneAlerts => 'Zonenhinweise';

  @override
  String get waEnd => 'Beenden';

  @override
  String get waSkip => 'Auslassen';

  @override
  String waNextIs(String name) {
    return 'Danach: $name';
  }

  @override
  String get waNothingNext => 'Nichts mehr · letzter Satz fertig';

  @override
  String get waStartingOnIphone => 'Startet am iPhone …';

  @override
  String get waWorkout => 'Workout';

  @override
  String get waOpenOnIphone => 'Am iPhone öffnen';

  @override
  String get waFollow => 'Auf Watch folgen';

  @override
  String get waStart => 'Start';

  @override
  String get waIphoneAway => 'iPhone weg · Sync später';

  @override
  String get waNeedsIphone => 'Braucht iPhone';

  @override
  String get waNoProgramDay => 'Kein Programmtag zum Starten.';

  @override
  String get waStartOnIphone =>
      'Starte ein Workout am iPhone, dann öffnet es sich hier.';

  @override
  String get waOpenApp => 'Öffne Sore Today auf deinem iPhone.';

  @override
  String get waComesFromIphone => 'Das Workout kommt vom iPhone.';

  @override
  String get waNext => 'Danach';

  @override
  String waSetCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Sätze',
      one: '1 Satz',
    );
    return '$_temp0';
  }

  @override
  String waExerciseCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Übungen',
      one: '1 Übung',
    );
    return '$_temp0';
  }

  @override
  String waSegmentCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Abschnitte',
      one: '1 Abschnitt',
    );
    return '$_temp0';
  }

  @override
  String get waTime => 'Zeit';

  @override
  String get waFinishWorkout => 'Workout beenden';

  @override
  String get waDiscard => 'Verwerfen';

  @override
  String get waFinishOffline =>
      'iPhone nicht verbunden: Beenden sichert hier in Health; das iPhone bekommt es, wenn seine App öffnet.';

  @override
  String get waDiscardQuestion => 'Dieses Workout verwerfen?';

  @override
  String get waDiscardWorkout => 'Workout verwerfen';

  @override
  String get waKeepIt => 'Behalten';

  @override
  String get waDiscardNote =>
      'Nichts wird in Health oder auf dem iPhone gesichert.';

  @override
  String get waWhere => 'Wo';

  @override
  String get waPool => 'Becken';

  @override
  String get waOpenWater => 'Freiwasser';

  @override
  String get waOutdoor => 'Draußen';

  @override
  String get waIndoor => 'Drinnen';

  @override
  String get waHowDidItFeel => 'Wie war es?';

  @override
  String get waCardioDone => 'Cardio fertig';

  @override
  String get waCardio => 'Cardio';

  @override
  String waMinutesShort(String count) {
    return '${count}m';
  }

  @override
  String get waPhaseWarmup => 'Aufwärmen';

  @override
  String get waPhaseWork => 'Intervall';

  @override
  String get waPhaseRest => 'Pause';

  @override
  String get waPhaseCooldown => 'Cool-down';

  @override
  String get waPhaseSteady => 'Gleichmäßig';

  @override
  String waWeek(String week) {
    return 'Woche $week';
  }

  @override
  String waSetNumber(String index, String count) {
    return 'Satz $index/$count';
  }

  @override
  String waWarmupNumber(String index, String count) {
    return 'Aufw. $index/$count';
  }

  @override
  String waWarmupNumberShort(String index, String count) {
    return 'A$index/$count';
  }

  @override
  String get waBodyweight => 'BW';

  @override
  String get waTypeSet => 'Satz';

  @override
  String get waTypeWarmup => 'Aufwärmsatz';

  @override
  String get waTypeDrop => 'Dropsatz';

  @override
  String get waTypePartial => 'Partials';

  @override
  String get waTypeHold => 'Halten';

  @override
  String get waTypeMyoRep => 'Myo-Reps';

  @override
  String get waTypeExtra => 'Zusatzsatz';

  @override
  String waSetOf(String kind, String index, String count) {
    return '$kind $index von $count';
  }

  @override
  String waBpm(String bpm) {
    return '$bpm bpm';
  }

  @override
  String waBpmUpTo(String bpm) {
    return 'Bis $bpm bpm';
  }

  @override
  String waBpmFrom(String bpm) {
    return 'Ab $bpm bpm';
  }

  @override
  String get waTalkFull => 'Du kannst in ganzen Sätzen sprechen';

  @override
  String get waTalkShort => 'Du kannst in kurzen Sätzen sprechen';

  @override
  String get waTalkFew => 'Nur ein paar Worte am Stück';

  @override
  String get waTalkNone => 'Zu hart zum Reden';

  @override
  String waRound(String round, String rounds) {
    return 'Runde $round von $rounds';
  }

  @override
  String get waToday => 'Heute';

  @override
  String waTodayIs(String name) {
    return 'Heute: $name';
  }

  @override
  String get waNothingPlanned => 'Kein Workout geplant';

  @override
  String get waWidgetAbout =>
      'Das heutige Workout oder Satz und Pause des laufenden.';

  @override
  String waRestOver(String detail) {
    return 'Pause vorbei · $detail';
  }

  @override
  String get waNotUpdating => 'Keine Updates · App öffnen';

  @override
  String get waSwapOriginal => 'Übung aus dem Plan';

  @override
  String get waSwapPlanned => 'Im Plan';

  @override
  String get waSwapElsewhere => 'Andere Ausstattung';

  @override
  String get waSwapSameMuscle => 'Gleicher Muskel';
}
