// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Czech (`cs`).
class AppLocalizationsCs extends AppLocalizations {
  AppLocalizationsCs([String locale = 'cs']) : super(locale);

  @override
  String get appName => 'Sore Today';

  @override
  String get ppSearchHint => 'Hledat podle názvu';

  @override
  String ppCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count plánů',
      many: '$count plánů',
      few: '$count plány',
      one: '1 plán',
    );
    return '$_temp0';
  }

  @override
  String ppShowResults(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Zobrazit $count plánů',
      many: 'Zobrazit $count plánů',
      few: 'Zobrazit $count plány',
      one: 'Zobrazit 1 plán',
      zero: 'Nevyhovuje žádný plán',
    );
    return '$_temp0';
  }

  @override
  String get ppType => 'Typ';

  @override
  String get ppTypePrograms => 'Programy';

  @override
  String get ppTypeOneMuscle => 'Jedna svalová partie';

  @override
  String get ppTypeRoutines => 'Rutiny';

  @override
  String get ppDays => 'Dní v týdnu';

  @override
  String ppDaysOf(String days) {
    return '$days dní v týdnu';
  }

  @override
  String ppOr(String first, String last) {
    return '$first nebo $last';
  }

  @override
  String get ppFor => 'Pro koho';

  @override
  String get ppForAnyone => 'Pro každého';

  @override
  String get ppForWomen => 'Ženy';

  @override
  String get ppForMen => 'Muži';

  @override
  String get ppMadeForWomen => 'Pro ženy';

  @override
  String get ppMadeForMen => 'Pro muže';

  @override
  String get ppAllLevels => 'Všechny úrovně';

  @override
  String ppLevelRange(String from, String to) {
    return '$from až $to';
  }

  @override
  String get ppNothingTitle => 'Všemu najednou nevyhovuje žádný plán';

  @override
  String ppNothingLeaveOut(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Vynech jeden z těchto filtrů:',
      many: 'Vynech jeden z těchto filtrů:',
      few: 'Vynech jeden z těchto filtrů:',
      one: 'Vynech tento filtr:',
    );
    return '$_temp0';
  }

  @override
  String get ppNothingMore => 'Zkus jiný název nebo méně filtrů.';

  @override
  String get ppInRoutines => 'Ve tvých rutinách';

  @override
  String get ppFolderOwned =>
      'Rutiny z této složky už máš. Dalším přidáním vznikne kopie a tvoje zůstanou, jak jsou.';

  @override
  String get ppPlanOwned =>
      'Tohle už máš. Dalším přidáním vznikne kopie a tvoje verze zůstane, jak je.';

  @override
  String ppAddFolder(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Přidat složku s $count rutinami',
      many: 'Přidat složku s $count rutinami',
      few: 'Přidat složku s $count rutinami',
      one: 'Přidat složku s 1 rutinou',
    );
    return '$_temp0';
  }

  @override
  String get ppFolderLoadFailed => 'Tuto složku se nepodařilo načíst.';

  @override
  String get ppAddCopy => 'Přidat další kopii';

  @override
  String ppAddRoutine(String name) {
    return 'Přidat $name';
  }

  @override
  String bpDaysPerWeek(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dní v týdnu',
      many: '$count dní v týdnu',
      few: '$count dny v týdnu',
      one: '1 den v týdnu',
    );
    return '$_temp0';
  }

  @override
  String bpDaysPerWeekRange(int fewest, int most) {
    return '$fewest–$most dní v týdnu';
  }

  @override
  String get bpOwned => 'Ve tvých programech';

  @override
  String get bpOwnedNote =>
      'Tento program už máš. Tvoje kopie si nechává tvoje týdny, cykly a tréninky.';

  @override
  String get bpStart => 'Začít program';

  @override
  String get bpOpen => 'Otevřít můj program';

  @override
  String bpWeekOf(String unit, int week, String label) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'Cyklus',
      'other': 'Týden',
    });
    return '$_temp0 $week · $label';
  }

  @override
  String get bpLoadFailed => 'Tento program se nepodařilo načíst.';

  @override
  String get weekPlanTitle => 'Týdenní plán';

  @override
  String get weekThisWeek => 'Tento týden';

  @override
  String get weekEdit => 'Upravit plán';

  @override
  String get weekRestDay => 'Den volna';

  @override
  String get weekToday => 'Dnes';

  @override
  String get weekStart => 'Začít';

  @override
  String weekStartRoutine(String routine) {
    return 'Začít: $routine';
  }

  @override
  String get weekDone => 'Hotovo';

  @override
  String get weekDoneToday => 'Dnes hotovo';

  @override
  String weekMovedFrom(String day) {
    return 'Přesunuto z: $day';
  }

  @override
  String weekMovedTo(String day) {
    return 'Přesunuto na: $day';
  }

  @override
  String get weekMove => 'Přesunout na jiný den';

  @override
  String weekMoveTitle(String routine) {
    return 'Přesunout na jiný den: $routine';
  }

  @override
  String get weekMoveHere => 'Přesunout trénink sem';

  @override
  String get weekMoveHereTitle => 'Který trénink?';

  @override
  String get weekMoveHint => 'Změní se jen tento týden';

  @override
  String get weekUndoMoves => 'Vrátit přesuny tohoto týdne';

  @override
  String get weekPlanYourWeek => 'Naplánuj si týden';

  @override
  String get weekPlanYourWeekHint =>
      'Přiřaď každému tréninkovému dni rutinu a obrazovka Dnes bude vědět, co je na řadě.';

  @override
  String get weekEditorHint =>
      'Vyber rutinu pro každý den, kdy trénuješ; ostatní dny jsou volné. Přesun tréninku na obrazovce Dnes změní jen daný týden.';

  @override
  String get weekProgramNote =>
      'Teď jedeš podle programu, takže Dnes ukazuje jeho dny. Týdenní plán převezme řízení, když žádný program neběží nebo je ten tvůj pozastavený.';

  @override
  String weekTrainingDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tréninkových dní v týdnu',
      many: '$count tréninkových dní v týdnu',
      few: '$count tréninkové dny v týdnu',
      one: '1 tréninkový den v týdnu',
      zero: 'Zatím žádné tréninkové dny',
    );
    return '$_temp0';
  }

  @override
  String get weekRoutines => 'Tvoje rutiny';

  @override
  String get weekNoRoutines =>
      'Nejdřív si vytvoř rutinu; týdenní plán se skládá z tvých rutin.';

  @override
  String get bodyTitle => 'Tělesná váha';

  @override
  String get bodyLatest => 'Poslední';

  @override
  String get bodyLog => 'Zapsat váhu';

  @override
  String get bodyLogFirst => 'Zapiš si tělesnou váhu';

  @override
  String get bodyLogFirstHint => 'Sleduj ji v čase i na cestě k cíli';

  @override
  String get bodyNewTitle => 'Nové vážení';

  @override
  String get bodyEditTitle => 'Upravit vážení';

  @override
  String bodyWeightField(String unit) {
    return 'Váha ($unit)';
  }

  @override
  String get bodyDate => 'Datum';

  @override
  String get bodyInvalid => 'Zadej váhu';

  @override
  String get bodyReplaces => 'Nahradí vážení z toho dne.';

  @override
  String get bodySave => 'Uložit';

  @override
  String get bodyDelete => 'Smazat vážení';

  @override
  String get bodyDeleted => 'Vážení smazáno';

  @override
  String get bodyHistory => 'Vážení';

  @override
  String get bodyEmpty => 'Zatím žádná vážení.';

  @override
  String get bodyChartNeedsTwo => 'Graf se objeví po druhém vážení.';

  @override
  String get bodyToday => 'Dnes';

  @override
  String get bodyYesterday => 'Včera';

  @override
  String get bodyGoalTitle => 'Cílová váha';

  @override
  String get bodyGoalHint =>
      'Změny směrem k cíli jsou zelené, směrem od něj oranžové.';

  @override
  String get bodyGoalNone => 'Bez cíle';

  @override
  String bodyGoalIs(String weight) {
    return 'Cíl $weight';
  }

  @override
  String bodyGoalLeft(String amount) {
    return 'zbývá $amount';
  }

  @override
  String get bodyGoalReached => 'splněno';

  @override
  String get bodyGoalClear => 'Odebrat cíl';

  @override
  String get bodyAreaTitle => 'Tělo';

  @override
  String get bodyTabWeight => 'Váha';

  @override
  String get bodyTabMeasurements => 'Míry';

  @override
  String get bodyTabPhotos => 'Fotky';

  @override
  String get measureBodyFat => 'Tělesný tuk';

  @override
  String get measureNeck => 'Krk';

  @override
  String get measureShoulders => 'Ramena';

  @override
  String get measureChest => 'Hrudník';

  @override
  String get measureWaist => 'Pas';

  @override
  String get measureHips => 'Boky';

  @override
  String get measureBicepsLeft => 'Levý biceps';

  @override
  String get measureBicepsRight => 'Pravý biceps';

  @override
  String get measureForearmLeft => 'Levé předloktí';

  @override
  String get measureForearmRight => 'Pravé předloktí';

  @override
  String get measureThighLeft => 'Levé stehno';

  @override
  String get measureThighRight => 'Pravé stehno';

  @override
  String get measureCalfLeft => 'Levé lýtko';

  @override
  String get measureCalfRight => 'Pravé lýtko';

  @override
  String get measureLog => 'Zapsat míry';

  @override
  String get measureNewTitle => 'Nové míry';

  @override
  String get measureNewHint => 'Vyplň, co máš změřené; zbytek nech prázdný.';

  @override
  String get measureEditTitle => 'Upravit měření';

  @override
  String get measureEmpty =>
      'Zatím žádné míry. Občas se změř, ať vidíš, jak se tvoje tělo mění.';

  @override
  String get measureNever => 'Nezměřeno';

  @override
  String get measureInvalid => 'Zadej rozumnou hodnotu';

  @override
  String get measureReplaces => 'Nahradí záznam z toho dne.';

  @override
  String get measureDelete => 'Smazat měření';

  @override
  String get measureDeleted => 'Měření smazáno';

  @override
  String get measureHistory => 'Historie';

  @override
  String get measureChartNeedsTwo => 'Graf se objeví po druhém měření.';

  @override
  String get photoAdd => 'Přidat fotku';

  @override
  String get photoTake => 'Vyfotit';

  @override
  String get photoPick => 'Vybrat z galerie';

  @override
  String get photoPrivacy =>
      'Fotky pokroku zůstávají v tomto telefonu. Nikdy se nenahrávají, nesynchronizují ani nedávají do záloh a exportů této aplikace.';

  @override
  String get photoEmpty =>
      'Zatím žádné fotky pokroku. Vyfoť se jednou za pár týdnů ve stejném světle a póze.';

  @override
  String get photoPoseFront => 'Zepředu';

  @override
  String get photoPoseSide => 'Z boku';

  @override
  String get photoPoseBack => 'Zezadu';

  @override
  String get photoPoseNone => 'Bez pózy';

  @override
  String get photoPose => 'Póza';

  @override
  String get photoNewTitle => 'Nová fotka pokroku';

  @override
  String get photoEditTitle => 'Fotka';

  @override
  String get photoCompare => 'Porovnat';

  @override
  String get photoCompareNeedsTwo =>
      'Pro porovnání přidej fotky ze dvou různých dní.';

  @override
  String get photoDelete => 'Smazat fotku';

  @override
  String get photoDeleteConfirm =>
      'Smazat tuto fotku z telefonu? Nejde to vrátit.';

  @override
  String get photoCancel => 'Zrušit';

  @override
  String get photoDeleted => 'Fotka smazána';

  @override
  String get photoFailed =>
      'Fotku se nepodařilo přidat. Povol přístup k fotoaparátu nebo fotkám v nastavení telefonu.';

  @override
  String get healthAppleHealth => 'Apple Health';

  @override
  String get healthConnect => 'Health Connect';

  @override
  String healthSync(String store) {
    return 'Synchronizovat s $store';
  }

  @override
  String get healthUnavailable => 'Na tomto zařízení není k dispozici.';

  @override
  String get healthNeedsInstall =>
      'Nainstaluj nebo aktualizuj Health Connect, ať ho lze používat.';

  @override
  String healthDenied(String store) {
    return 'Přístup nebyl povolen. Povolit ho můžeš v $store.';
  }

  @override
  String get wellnessAllow => 'Povolit data o spánku a srdci';

  @override
  String get wellnessAllowHint =>
      'Spánek, HRV, tep, dýchání, SpO₂, teplota. Pouze čtení.';

  @override
  String get wellnessDelete => 'Smazat data Wellness';

  @override
  String wellnessDeleteHint(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Uloženo $count dní',
      many: 'Uloženo $count dní',
      few: 'Uloženy $count dny',
      one: 'Uložen 1 den',
      zero: 'Nic uloženého',
    );
    return '$_temp0';
  }

  @override
  String get wellnessDeleteTitle => 'Smazat data Wellness?';

  @override
  String wellnessDeleteBody(String store) {
    return 'Smaže všechny uložené noci a check-iny z tohoto telefonu a při synchronizaci i z tvého účtu. Tréninky a tělesná váha zůstanou. $store si nechává vlastní data.';
  }

  @override
  String hbUse(String store) {
    return 'Používat $store';
  }

  @override
  String hbUseSub(String store) {
    return 'Načítej váhu z $store, nebo ji zapisuj tady';
  }

  @override
  String hbOffer(String store) {
    return 'Máš chytrou váhu nebo jinou aplikaci, která ukládá do $store? Načítej odtud váhu, tělesný tuk a hmotu bez tuku. Zůstanou v tomto telefonu.';
  }

  @override
  String hbOn(String store) {
    return 'Váha, tělesný tuk a hmota bez tuku přicházejí z $store a zůstávají v tomto telefonu. Váha zapsaná tady má pro daný den přednost.';
  }

  @override
  String hbNothing(String store) {
    return 'Z $store nic nepřišlo. Pokud tam váhu máš, ověř, že ji Sore Today smí číst: v aplikaci Zdraví otevři svůj profil a pak Aplikace.';
  }

  @override
  String hbNothingAndroid(String store) {
    return 'Z $store nic nepřišlo. Pokud tam váhu máš, ověř v oprávněních aplikací v $store, že ji Sore Today smí číst.';
  }

  @override
  String hbNothingSub(String store) {
    return 'V $store zatím nic není. Zapiš váhu tady';
  }

  @override
  String hbFailed(String store) {
    return '$store se nepodařilo otevřít';
  }

  @override
  String hbFrom(String store) {
    return '$store';
  }

  @override
  String hbSheetFromStore(String store) {
    return 'Tato váha je z $store; změň ji nebo smaž tam. Váha uložená tady ji pro tento den nahradí.';
  }

  @override
  String hbStop(String store) {
    return 'Přestat načítat z $store';
  }

  @override
  String get hbComposition => 'Složení těla';

  @override
  String get hbBodyFat => 'Tělesný tuk';

  @override
  String get hbLeanMass => 'Hmota bez tuku';

  @override
  String get hbFatMass => 'Tuková hmota';

  @override
  String get hbFatMassHint =>
      'Váha krát tělesný tuk, ve dnech, kdy jsou obě hodnoty.';

  @override
  String hbChangeSince(String change, String day) {
    return '$change od $day';
  }

  @override
  String hbNoneRecent(String day) {
    return '$day · za poslední 3 měsíce nic';
  }

  @override
  String get hbReadAll => 'Načíst vše znovu';

  @override
  String hbReadingNow(String store) {
    return 'Načítání z $store…';
  }

  @override
  String get hbReadJustNow => 'Právě aktualizováno';

  @override
  String get hbReadUnderMinute => 'Naposledy načteno před méně než minutou';

  @override
  String hbReadMinutesAgo(int minutes) {
    return 'Naposledy načteno před $minutes min';
  }

  @override
  String hbReadHoursAgo(int hours) {
    return 'Naposledy načteno před $hours h';
  }

  @override
  String hbReadOn(String day) {
    return 'Naposledy načteno $day';
  }

  @override
  String hbReadNothingNew(String store) {
    return 'V $store není nic nového';
  }

  @override
  String hbReadNew(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count nových údajů',
      many: '$count nových údajů',
      few: '$count nové údaje',
      one: '1 nový údaj',
    );
    return '$_temp0';
  }

  @override
  String hbReadFailed(String store) {
    return '$store se teď nepodařilo načíst. Zkus to znovu potažením dolů.';
  }

  @override
  String get hbSumWeight => 'Váha';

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
    return '$count vynecháno jako nepravděpodobné';
  }

  @override
  String hbSumTitle(String store, String parts) {
    return 'Načteno z $store: $parts';
  }

  @override
  String get remindGroup => 'Plán a připomínky';

  @override
  String get remindWeekPlanHint => 'Rutina pro každý tréninkový den';

  @override
  String get remindWorkout => 'Připomínka tréninku';

  @override
  String get remindWorkoutHint =>
      'Ve dnech s naplánovaným tréninkem, který ještě nezačal';

  @override
  String get remindTime => 'Připomenout v';

  @override
  String get remindDenied =>
      'Oznámení pro Sore Today jsou vypnutá. Povol je v nastavení systému.';

  @override
  String get remindTitle => 'Čas na trénink';

  @override
  String get remindBody => 'Na dnešek máš naplánovaný trénink.';

  @override
  String get remindKeepAwake => 'Nezhasínat displej';

  @override
  String get ciRemindTitle => 'Ranní check-in';

  @override
  String get ciRemindBody => 'Jak se dnes cítíš? Tři rychlé otázky.';

  @override
  String get ciRemindRow => 'Připomínka check-inu';

  @override
  String ciRemindAt(String time) {
    return 'Připomenout v $time';
  }

  @override
  String get ciRemindHint =>
      'Jedno oznámení, dokud není dnešní check-in hotový.';

  @override
  String get ciRemindNeedsCheckIn => 'Funguje, když je denní check-in zapnutý.';

  @override
  String get remindKeepAwakeHint => 'Když je otevřený trénink';

  @override
  String get rtFreeWorkout => 'Volný trénink';

  @override
  String get rtEmptyWorkoutTitle => 'Přidej první cvik';

  @override
  String get rtEmptyWorkoutBody =>
      'Trénuj dnes, co chceš. Na konci si to můžeš nechat jako rutinu.';

  @override
  String get rtReorderExercises => 'Změnit pořadí cviků';

  @override
  String get rtReorder => 'Změnit pořadí';

  @override
  String get rtReorderHint => 'Přetáhni cvik tam, kam ho chceš.';

  @override
  String get rtDiscardWorkout => 'Zahodit trénink';

  @override
  String get workoutPause => 'Pozastavit trénink';

  @override
  String get workoutResumeAction => 'Pokračovat v tréninku';

  @override
  String get workoutPaused => 'Pozastaveno';

  @override
  String get workoutPausedBody => 'Hodiny tréninku i časovač pauzy stojí.';

  @override
  String get workoutResume => 'Pokračovat';

  @override
  String get rtDiscardWorkoutTitle => 'Zahodit tento trénink?';

  @override
  String get rtDiscardWorkoutBody => 'Všechno, co je v něm zapsané, se smaže.';

  @override
  String get rtSaveAsRoutine => 'Uložit jako rutinu';

  @override
  String get rtRoutineSaved => 'Uloženo do tvých rutin';

  @override
  String get rtUpdateRoutine => 'Aktualizovat rutinu';

  @override
  String get rtUpdateRoutineBody => 'Trénink proběhl jinak, než říká rutina.';

  @override
  String get rtRoutineUpdated => 'Rutina aktualizována';

  @override
  String get rtRoutineName => 'Název rutiny';

  @override
  String get rtRoutineNameHint => 'např. Horní polovina';

  @override
  String get rtSegmentProgram => 'Program';

  @override
  String get rtSegmentRoutines => 'Rutiny';

  @override
  String get rtNoRoutinesTitle => 'Zatím žádné rutiny';

  @override
  String get rtNoRoutinesBody =>
      'Rutina je trénink, který opakuješ: cviky a jejich série. Sestav si vlastní, nebo začni od šablony.';

  @override
  String get rtNewRoutine => 'Nová rutina';

  @override
  String get rtEditRoutine => 'Upravit rutinu';

  @override
  String get rtRoutineEmptyBody => 'Přidej cviky, ze kterých se rutina skládá.';

  @override
  String get rtRoutinesHint =>
      'Klepnutím rutinu zobrazíš · přetažením změníš pořadí';

  @override
  String get rtBrowseTemplates => 'Hotové rutiny';

  @override
  String get rtStart => 'Začít';

  @override
  String get rtStartWorkout => 'Začít trénink';

  @override
  String get rtRoutineOptions => 'Možnosti rutiny';

  @override
  String get rtNewFolder => 'Nová složka';

  @override
  String get rtFolderName => 'Název složky';

  @override
  String get rtRenameFolder => 'Přejmenovat složku';

  @override
  String get rtRenameFolderAction => 'Přejmenovat';

  @override
  String get rtDeleteFolder => 'Smazat složku';

  @override
  String rtDeleteFolderTitle(String name) {
    return 'Smazat $name?';
  }

  @override
  String get rtDeleteFolderBody =>
      'Složka zmizí; její rutiny zůstanou mimo složky.';

  @override
  String get rtFolderOptions => 'Možnosti složky';

  @override
  String get rtNotInFolder => 'Mimo složky';

  @override
  String get rtMoveToFolder => 'Přesunout do složky';

  @override
  String get rtNoFolder => 'Bez složky';

  @override
  String rtFolderCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count rutin',
      many: '$count rutin',
      few: '$count rutiny',
      one: '1 rutina',
      zero: 'Prázdná',
    );
    return '$_temp0';
  }

  @override
  String rtCollapseFolder(String name) {
    return 'Sbalit $name';
  }

  @override
  String rtExpandFolder(String name) {
    return 'Rozbalit $name';
  }

  @override
  String get rtFoldersHint =>
      'Klepnutím rutinu zobrazíš · přetažením změníš pořadí nebo přesuneš rutiny a složky';

  @override
  String get rtDeleteRoutine => 'Smazat';

  @override
  String rtDeleteRoutineTitle(String name) {
    return 'Smazat $name?';
  }

  @override
  String get rtDeleteRoutineBody => 'Tréninky podle ní zůstanou v historii.';

  @override
  String get rtRoutineNotFound => 'Tato rutina už tu není.';

  @override
  String rtLastTrained(String date) {
    return 'Naposledy $date';
  }

  @override
  String get rtAddToRoutines => 'Přidat do mých rutin';

  @override
  String get rtAddToPrograms => 'Přidat do mých programů';

  @override
  String rtRoutineAdded(String name) {
    return 'Přidáno do tvých rutin: $name';
  }

  @override
  String rtProgramStarted(String name) {
    return 'Tvůj program je teď $name';
  }

  @override
  String rtDayCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dní',
      many: '$count dní',
      few: '$count dny',
      one: '1 den',
    );
    return '$_temp0';
  }

  @override
  String get rtStartEmptyWorkout => 'Začít prázdný trénink';

  @override
  String get rtTodayTitle => 'Jdeme trénovat?';

  @override
  String get rtMyRoutines => 'Moje rutiny';

  @override
  String get rtAllRoutines => 'Všechny rutiny';

  @override
  String get rtWorkoutInProgress => 'Probíhající trénink';

  @override
  String get rtOtherWorkout => 'Jiný trénink';

  @override
  String get rtOtherWorkoutBody =>
      'Trénuj dnes něco jiného. Tvůj program zůstane, kde je.';

  @override
  String get rtOpenWorkoutTitle => 'Trénink právě probíhá';

  @override
  String rtOpenWorkoutBody(String name) {
    return '$name ještě není dokončený.';
  }

  @override
  String get rtFinishAndStartNew => 'Dokončit a začít nový';

  @override
  String get rtContinueWorkout => 'Pokračovat v tréninku';

  @override
  String get leaveWorkoutTitle => 'Odejít z tohoto tréninku?';

  @override
  String get leaveWorkoutBody =>
      'Poběží dál, dokud ho nedokončíš nebo nezahodíš.';

  @override
  String get keepWorkoutRunning => 'Nechat trénink běžet';

  @override
  String get workoutInProgressResume => 'Pokračovat';

  @override
  String get workoutPausedBarTitle => 'Trénink pozastaven';

  @override
  String get workoutPausedBarOpen => 'Otevřít';

  @override
  String get workoutInProgressBarHint => 'Otevřít probíhající trénink';

  @override
  String rtPausedBodyPlain(String day) {
    return 'Tvoje místo zůstává: až se vrátíš, je na řadě $day.';
  }

  @override
  String get editProgramTitle => 'Upravit program';

  @override
  String get editDayTitle => 'Upravit den';

  @override
  String get editEdit => 'Upravit';

  @override
  String get editClose => 'Zavřít';

  @override
  String get editDone => 'Hotovo';

  @override
  String get editAdd => 'Přidat';

  @override
  String get editCreate => 'Vytvořit';

  @override
  String get editSaved => 'Program uložen';

  @override
  String get editFewer => 'Méně';

  @override
  String get editMore => 'Více';

  @override
  String get editDragHandle => 'Přetažením změníš pořadí';

  @override
  String get editDuplicate => 'Duplikovat';

  @override
  String editCopyName(String name) {
    return '$name (kopie)';
  }

  @override
  String get editDiscard => 'Zahodit';

  @override
  String get editDiscardTitle => 'Zahodit změny?';

  @override
  String get editDiscardBody => 'Změny na této obrazovce nejsou uložené.';

  @override
  String get unsavedTitle => 'Uložit změny?';

  @override
  String get unsavedKeepEditing => 'Upravovat dál';

  @override
  String get editCannotSave =>
      'Zatím to nejde uložit. Zkontroluj názvy programu a jeho dní.';

  @override
  String get editNameRequired => 'Zadej název.';

  @override
  String get editProblemProgramName => 'Program potřebuje název';

  @override
  String get editProblemDayName => 'Každý den potřebuje název';

  @override
  String get editProblemNoDays => 'Přidej alespoň jeden den';

  @override
  String get editDayName => 'Název dne';

  @override
  String get editExtraSets => 'Série navíc povoleny';

  @override
  String get editDayHint =>
      'Klepni pro série · podrž nebo přetáhni pro pořadí · přejeď pro odebrání';

  @override
  String get editDayEmptyTitle => 'Zatím žádné cviky';

  @override
  String get editDayEmptyBody => 'Dokud nějaký nepřidáš, je to den volna.';

  @override
  String get editAddExercise => 'Přidat cvik';

  @override
  String get editExerciseOptions => 'Možnosti cviku';

  @override
  String get editSets => 'Upravit série';

  @override
  String get editReplaceExercise => 'Vyměnit cvik';

  @override
  String get editSupersetWithNext => 'Supersérie s dalším';

  @override
  String get editLeaveSuperset => 'Vyjmout ze supersérie';

  @override
  String get editSupersetOptions => 'Možnosti supersérie';

  @override
  String get editSupersetAdd => 'Přidat cvik do supersérie';

  @override
  String get editSupersetUnlink => 'Rozpojit';

  @override
  String get editSupersetRemove => 'Zrušit supersérii';

  @override
  String get editSupersetRemoved => 'Supersérie zrušena.';

  @override
  String get editSupersetHelp =>
      'Po jedné sérii každého cviku za sebou je jedno kolo, pak pauza.';

  @override
  String get editRounds => 'Kola';

  @override
  String get editRoundRest => 'Pauza po každém kole';

  @override
  String editRoundNumber(int number) {
    return 'Kolo $number';
  }

  @override
  String get editAddRound => 'Přidat kolo';

  @override
  String get editRemoveRound => 'Odebrat kolo';

  @override
  String editSupersetRounds(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count kol',
      many: '$count kol',
      few: '$count kola',
      one: '1 kolo',
    );
    return '$_temp0';
  }

  @override
  String editSupersetRest(String rest) {
    return 'pauza $rest po každém kole';
  }

  @override
  String get editRemoveExercise => 'Odebrat';

  @override
  String editExerciseRemoved(String name) {
    return 'Odebráno: $name';
  }

  @override
  String get editWarmups => 'Zahřívací série';

  @override
  String get editAllSets => 'Všechny série';

  @override
  String get editAddSet => 'Přidat sérii';

  @override
  String get editRemoveSet => 'Odebrat sérii';

  @override
  String get editRepsHint => 'Opak., např. 8-12';

  @override
  String get editTimeHint => 'Čas, např. 30 s';

  @override
  String get editTextHint => 'Cíl';

  @override
  String get editRirTooltip => 'Cílové úsilí (RIR)';

  @override
  String get editRirNone => 'Bez RIR';

  @override
  String get editRirNoneLong => 'Bez cíle RIR';

  @override
  String get editRirFailure => 'RIR 0 · do selhání';

  @override
  String get editRestTooltip => 'Pauza po sérii';

  @override
  String get editRestNone => 'Pauza nenastavena';

  @override
  String get editIntensityHint =>
      'Přidává se po poslední pracovní sérii: drop sety, částečná opakování, myo-reps, výdrže.';

  @override
  String get editFieldTarget => 'Cíl';

  @override
  String get editPercentAdd => 'Zátěž v % 1RM';

  @override
  String get editPercentField => '% 1RM';

  @override
  String get editPercentHint => '75-80';

  @override
  String get editPercentMaxOf => '1RM cviku';

  @override
  String get editPercentMaxAnother => 'Jiný cvik';

  @override
  String editPercentMaxKnown(String weight) {
    return '≈ $weight z posledních 4 měsíců';
  }

  @override
  String get editPercentMaxUnknown =>
      'Zatím neznámé: chybí nedávné série do 12 opakování';

  @override
  String get editPercentMaxBodyweight =>
      'Cvik s vlastní váhou: váha se nepočítá';

  @override
  String get editFieldLoad => 'Zátěž';

  @override
  String get editFieldLoadHint => '-25%';

  @override
  String get editFieldRange => 'Rozsah pohybu';

  @override
  String get editFieldRangeHint => 'např. půlka v protažení';

  @override
  String get editFieldSeconds => 'Sekundy';

  @override
  String get editFieldPosition => 'Poloha';

  @override
  String get editFieldPositionHint => 'např. protažení';

  @override
  String get editFieldTechnique => 'Technika';

  @override
  String get editFieldTechniqueHint => 'např. rest-pause';

  @override
  String get editNotes => 'Poznámky';

  @override
  String get editRestNote => 'Pauza slovy';

  @override
  String get editRestNoteHint => 'např. 2–3 min';

  @override
  String get editSlotNote => 'Poznámka k cviku';

  @override
  String get editSlotNoteHint => 'Pokyn k tomuto cviku v tento den';

  @override
  String get editReachTitle => 'Pro které týdny změna platí?';

  @override
  String editReachThisWeek(int week) {
    return 'Jen týden $week';
  }

  @override
  String get editReachThisWeekHint =>
      'Všechny ostatní týdny zůstanou, jak jsou.';

  @override
  String editReachFromThisWeek(int week) {
    return 'Od týdne $week dál';
  }

  @override
  String editReachFromThisWeekHint(int week, int last) {
    return 'Týdny $week–$last. Předchozí zůstanou, jak jsou.';
  }

  @override
  String get editReachEveryWeek => 'Každý týden';

  @override
  String editReachEveryWeekHint(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Všech $count týdnů, i ty už odtrénované.',
      many: 'Všech $count týdnů, i ty už odtrénované.',
      few: 'Všechny $count týdny, i ty už odtrénované.',
      one: 'Celý program.',
    );
    return '$_temp0';
  }

  @override
  String get editReachCycleNote =>
      'Nový cyklus zopakuje program týden po týdnu tak, jak ho tu necháš.';

  @override
  String get editProgramName => 'Název programu';

  @override
  String get editProgramNameHint => 'např. Horní / dolní polovina';

  @override
  String get editProgramSummary => 'Souhrn';

  @override
  String get editProgramSummaryHint => 'Jedna nebo dvě věty o programu';

  @override
  String get editProgramDescription => 'Popis';

  @override
  String get editProgramDescriptionHint =>
      'Jak podle něj jet a jak se zlepšovat';

  @override
  String get editDays => 'Dny';

  @override
  String editDaysOfWeek(int week) {
    return 'Dny tak, jak jsou v týdnu $week. Klepnutím otevřeš cviky.';
  }

  @override
  String get editNoDays => 'Zatím žádné dny. Přidej první.';

  @override
  String get editAddDay => 'Přidat den';

  @override
  String get editDayOptions => 'Možnosti dne';

  @override
  String get editDayExercises => 'Upravit cviky';

  @override
  String get editDayKept =>
      'Tento den má zapsané tréninky, proto zůstává. Odeber z něj cviky a bude z něj den volna.';

  @override
  String get editRemoveDay => 'Odebrat den';

  @override
  String editDayRemoved(String name) {
    return 'Odebráno: $name';
  }

  @override
  String get editPickWeek => 'Zobrazit jiný týden';

  @override
  String get editPlanByWeeks => 'Plánovat po týdnech';

  @override
  String get editPlanByWeeksBody =>
      'Pro plán, který se týden od týdne mění: bloky, deloady, progrese. Bez týdnů je to obyčejná sada rutin.';

  @override
  String get editAddWeeks => 'Přidat týdny';

  @override
  String get editAddWeek => 'Přidat týden';

  @override
  String get editWeeksCount => 'Týdny';

  @override
  String get editDaysCount => 'Dny';

  @override
  String get editBlockName => 'Název bloku';

  @override
  String get editBlockNameHint => 'např. Základ, Deload';

  @override
  String editWholeBlock(int first, int last) {
    return 'Přejmenovat celý blok (týdny $first–$last)';
  }

  @override
  String get editWeekNote => 'Poznámka k týdnu';

  @override
  String get editWeekNoteHint => 'O čem tento týden je';

  @override
  String get editRemoveWeek => 'Odebrat týden';

  @override
  String get editWeekLocked =>
      'Týdny, které už máš v tomto cyklu odtrénované, si drží místo, aby záznamy zůstaly u svého týdne.';

  @override
  String editWeekDuplicated(int week, int copy) {
    return 'Týden $week zkopírován jako týden $copy';
  }

  @override
  String editWeekRemoved(int week) {
    return 'Týden $week odebrán';
  }

  @override
  String get editNoSchedule =>
      'Bez pevných dní: dny jedeš v pořadí, kdykoli trénuješ.';

  @override
  String get editSetSchedule => 'Naplánovat dny v týdnu';

  @override
  String get editRemoveSchedule => 'Odebrat rozvrh';

  @override
  String editScheduleDay(String weekday) {
    return 'Co trénovat: $weekday';
  }

  @override
  String get editReset => 'Vrátit importovanou verzi';

  @override
  String get editResetTitle => 'Resetovat program?';

  @override
  String get editResetBody =>
      'Plán se vrátí do podoby z importu. Tvoje záznamy zůstanou. Nic se neuloží, dokud nedáš Uložit.';

  @override
  String get editResetConfirm => 'Resetovat';

  @override
  String get editNewProgram => 'Nový program';

  @override
  String get dayPlanned => 'Naplánováno';

  @override
  String exerciseCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count cviků',
      many: '$count cviků',
      few: '$count cviky',
      one: '1 cvik',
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
  String get warmupEmptyBar => 'prázdná osa';

  @override
  String get intensityLight => 'lehce';

  @override
  String get intensityModerate => 'středně';

  @override
  String get intensityHeavy => 'těžce';

  @override
  String tempoLabel(String tempo) {
    return 'tempo $tempo';
  }

  @override
  String get extraSetsAllowed => 'série navíc povoleny';

  @override
  String planRest(String rest) {
    return 'pauza $rest';
  }

  @override
  String get viewPlan => 'Zobrazit plán';

  @override
  String pausedSince(String date) {
    return 'Od $date';
  }

  @override
  String pausedBody(String unit, String day, int week) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'cyklus',
      'other': 'týden',
    });
    return 'Tvoje místo zůstává: až se vrátíš, je na řadě $day, $_temp0 $week.';
  }

  @override
  String pausedBodyDone(String unit) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'průchod',
      'other': 'cyklus',
    });
    return 'Tento $_temp0 je dokončený. Obnov program a začni další.';
  }

  @override
  String get resumeProgram => 'Obnovit program';

  @override
  String cycleLabel(String unit, int cycle) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'Průchod',
      'other': 'Cyklus',
    });
    return '$_temp0 $cycle';
  }

  @override
  String cycleDoneSummary(String unit, int done, int total) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'průchod',
      'other': 'cyklus',
    });
    return 'Hotové tréninky: $done z $total. Začni další $_temp0 a jeď program znovu; tento zůstane v historii.';
  }

  @override
  String startCycle(String unit, int cycle) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'průchod',
      'other': 'cyklus',
    });
    return 'Začít $_temp0 $cycle';
  }

  @override
  String lookBack(String unit) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'průchodem',
      'other': 'cyklem',
    });
    return 'Ohlédnout se za tímto $_temp0';
  }

  @override
  String get planOfTheDay => 'Plán dne';

  @override
  String moreExercises(int count) {
    return '+ další $count';
  }

  @override
  String get thisWeek => 'Tento týden';

  @override
  String workoutsOf(int done, int total) {
    return '$done/$total';
  }

  @override
  String dayNumber(int number) {
    return 'Den $number';
  }

  @override
  String weekNote(String unit, int week) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'cyklus',
      'other': 'týden',
    });
    return 'Poznámka: $_temp0 $week';
  }

  @override
  String get lastWorkout => 'Poslední trénink';

  @override
  String get dayToday => 'dnes';

  @override
  String get dayYesterday => 'včera';

  @override
  String daysAgo(int days) {
    return 'před $days dny';
  }

  @override
  String programAdded(String program) {
    return 'Přidáno do tvých programů: $program';
  }

  @override
  String get obSkipSetup => 'Přeskočit nastavení';

  @override
  String get obSkip => 'Přeskočit';

  @override
  String get obBack => 'Zpět';

  @override
  String get obContinue => 'Pokračovat';

  @override
  String obProgress(int step, int total) {
    return 'Krok $step z $total';
  }

  @override
  String get obWelcomeTitle => 'Vítej v Sore Today';

  @override
  String get obWelcomeBody =>
      'Celý tvůj trénink na jednom místě. Tohle tu můžeš dělat:';

  @override
  String get obWelcomeProgram => 'Jeď podle programu';

  @override
  String get obWelcomeProgramHint =>
      'Týden po týdnu, s naplánovanými sériemi, opakováními i úsilím.';

  @override
  String get obWelcomeRoutines => 'Sestav si vlastní rutiny';

  @override
  String get obWelcomeRoutinesHint =>
      'Ulož si oblíbené tréninky a začni je jedním klepnutím.';

  @override
  String get obWelcomeSmart => 'Dostaň chytrý trénink';

  @override
  String get obWelcomeSmartHint =>
      'Pro posilovnu, ve které jsi, a svaly, které jsou odpočaté.';

  @override
  String get obWelcomeProgress => 'Sleduj svůj pokrok';

  @override
  String get obWelcomeProgressHint =>
      'Každá série a rekord a jak ti roste síla.';

  @override
  String get obWelcomeStart => 'Jdeme na to';

  @override
  String get obWelcomeTime =>
      'Zabere to asi minutu. Všechno můžeš později změnit.';

  @override
  String get obGoalTitle => 'Jaký je tvůj hlavní cíl?';

  @override
  String get obGoalHint =>
      'Podle něj ti doporučíme správné programy a tréninky.';

  @override
  String get obGoalLoseFat => 'Spálit tuk';

  @override
  String get obGoalLoseFatHint =>
      'Trénuj pravidelně a udrž si při hubnutí sílu.';

  @override
  String get obGoalGeneral => 'Celková kondice';

  @override
  String get obGoalGeneralHint => 'Být fit, dobře se hýbat a mít pevné zdraví.';

  @override
  String get obGoalMuscle => 'Nabrat svaly';

  @override
  String get obGoalMuscleHint =>
      'Nech svaly růst s dostatečným objemem tréninku.';

  @override
  String get obGoalStrength => 'Zesílit';

  @override
  String get obGoalStrengthHint => 'Zvedej víc v hlavních cvicích.';

  @override
  String get obExpTitle => 'Jak dlouho posiluješ?';

  @override
  String get obExpHint => 'Aby doporučení začala na správné úrovni.';

  @override
  String get obExpBeginner => 'Začínám';

  @override
  String get obExpBeginnerHint => 'Méně než rok, nebo začínám dnes.';

  @override
  String get obExpIntermediate => 'Už nějakou dobu';

  @override
  String get obExpIntermediateHint =>
      'Jeden až tři roky pravidelného tréninku.';

  @override
  String get obExpAdvanced => 'Mnoho let';

  @override
  String get obExpAdvancedHint => 'Více než tři roky a svoje čísla znáš.';

  @override
  String get obDaysTitle => 'Kolik dní v týdnu můžeš trénovat?';

  @override
  String get obDaysHint =>
      'Počítej s realitou: pravidelnost je víc než dokonalý plán.';

  @override
  String obDaysCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dní v týdnu',
      many: '$count dní v týdnu',
      few: '$count dny v týdnu',
      one: '1 den v týdnu',
    );
    return '$_temp0';
  }

  @override
  String get obDays2Hint => 'Celé tělo, dvakrát týdně';

  @override
  String get obDays3Hint => 'Klasika pro začátek';

  @override
  String get obDays4Hint => 'Horní a dolní polovina, každá dvakrát';

  @override
  String get obDays5Hint => 'Víc času na každý sval';

  @override
  String get obDays6Hint => 'Pro opravdu odhodlané';

  @override
  String get obPlaceTitle => 'Kde trénuješ?';

  @override
  String get obPlaceHint =>
      'Nastavíme tvoji posilovnu, takže uvidíš jen cviky, které tam jdou dělat.';

  @override
  String get obPlaceCommercial => 'Komerční posilovna';

  @override
  String get obPlaceCommercialHint => 'Činky, stroje, kladky a jednoručky.';

  @override
  String get obPlaceHome => 'Domácí posilovna';

  @override
  String get obPlaceHomeHint => 'Jednoručky, lavice, gumy a hrazda.';

  @override
  String get obPlaceHotel => 'Hotel nebo cesty';

  @override
  String get obPlaceHotelHint => 'Malá posilovna s jednoručkami a lavicí.';

  @override
  String get obPlaceBodyweight => 'Jen vlastní váha';

  @override
  String get obPlaceBodyweightHint => 'Úplně bez vybavení.';

  @override
  String get obPlaceFooter =>
      'Vybavení můžeš kdykoli změnit v Nastavení → Posilovny.';

  @override
  String get obGymNameCommercial => 'Moje posilovna';

  @override
  String get obGymNameHome => 'Domácí posilovna';

  @override
  String get obGymNameHotel => 'Hotelová posilovna';

  @override
  String get obGymNameBodyweight => 'Vlastní váha';

  @override
  String get obHistoryTitle => 'Přines si svou historii';

  @override
  String get obHistoryHint =>
      'Přecházíš z jiné aplikace? Vezmi si tréninky s sebou, ať rekordy a pokrok pokračují.';

  @override
  String get srcHevyHow =>
      'V Hevy otevři Profile → Settings → Export & Import Data → Export Workouts a ulož soubor CSV do Souborů.';

  @override
  String get srcStrongHow =>
      'Ve Strong otevři Profile → Settings → Export Strong Data a ulož soubor CSV do Souborů.';

  @override
  String get srcFitNotesHow =>
      'Ve FitNotes otevři Settings → Spreadsheet Export, vyexportuj tréninky jako CSV a soubor ulož do Souborů.';

  @override
  String get srcFitbodHow =>
      'Ve Fitbod otevři Settings → Export Workout Data a ulož soubor CSV do Souborů.';

  @override
  String get srcSoreToday => 'SoreToday (stará aplikace)';

  @override
  String get srcSoreTodayHow =>
      'Ve staré aplikaci SoreToday otevři Settings → Export progress a soubor ulož. Přenese tvůj program, záznamy i poznámky.';

  @override
  String get srcSoreTodayCsvHow =>
      'V Sore Today otevři Nastavení → Exportovat CSV a soubor ulož. Vyber workouts.csv (pokud máš .zip, nejdřív ho rozbal).';

  @override
  String get srcChooseFile => 'Vybrat soubor exportu';

  @override
  String get srcFresh => 'Začínám od nuly';

  @override
  String get srcFreshHint =>
      'Není co přenášet. Záznamy začnou prvním tréninkem.';

  @override
  String srcImportedTitle(String app) {
    return 'Importováno z $app';
  }

  @override
  String srcImportedWorkouts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tréninků',
      many: '$count tréninků',
      few: '$count tréninky',
      one: '1 trénink',
    );
    return '$_temp0';
  }

  @override
  String srcImportedExercises(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count nových cviků',
      many: '$count nových cviků',
      few: '$count nové cviky',
      one: '1 nový cvik',
    );
    return '$_temp0';
  }

  @override
  String srcImportedSets(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count sérií',
      many: '$count sérií',
      few: '$count série',
      one: '1 série',
    );
    return '$_temp0';
  }

  @override
  String get srcScreenTitle => 'Importovat z jiné aplikace';

  @override
  String get srcScreenHint =>
      'Vyber aplikaci, ve které máš tréninky. Nic se neuloží, dokud nezkontroluješ, co přijde.';

  @override
  String get obStartTitle => 'Jak chceš začít?';

  @override
  String get obStartHint =>
      'Vyber jednu možnost. Ostatní zůstanou na jedno klepnutí na obrazovce Dnes.';

  @override
  String get obStartProgram => 'Jet podle hotového programu';

  @override
  String get obStartProgramHint =>
      'Vyber osvědčený plán a aplikace ti každý den řekne, co dělat.';

  @override
  String get obStartSmart => 'Dostaň chytrý trénink';

  @override
  String get obStartSmartHint =>
      'Každý den nový trénink podle posilovny, cíle a regenerace.';

  @override
  String get obStartRoutine => 'Sestavit vlastní rutinu';

  @override
  String get obStartRoutineHint => 'Vyber cviky a ulož je jako rutinu.';

  @override
  String get obStartWorkout => 'Prostě začít trénink';

  @override
  String get obStartWorkoutHint => 'Začni prázdný a cviky přidávej průběžně.';

  @override
  String get todayMorning => 'Dobré ráno';

  @override
  String get todayAfternoon => 'Dobré odpoledne';

  @override
  String get todayEvening => 'Dobrý večer';

  @override
  String get todayStatusNew => 'Pojďme na tvůj první trénink.';

  @override
  String get todayStatusDone => 'Dnes dobrá práce. Teď odpočívej.';

  @override
  String get todayStartTitle => 'Začít trénink';

  @override
  String get todayStartBody =>
      'Začni prázdný a cviky přidávej průběžně, nebo spusť jednu ze svých rutin níže.';

  @override
  String get gsTitle => 'První kroky';

  @override
  String gsProgress(int done, int total) {
    return 'Hotovo $done z $total';
  }

  @override
  String get gsHide => 'Skrýt';

  @override
  String get gsGym => 'Nastav si posilovnu';

  @override
  String get gsGymHint => 'Uvidíš jen cviky, které tam jdou dělat.';

  @override
  String get gsPlan => 'Vyber program nebo vytvoř rutinu';

  @override
  String get gsPlanHint => 'Měj plán připravený na jedno klepnutí.';

  @override
  String get gsImport => 'Importuj svou historii';

  @override
  String get gsImportHint => 'Z Hevy, Strong, FitNotes, Fitbod nebo SoreToday.';

  @override
  String get gsWorkout => 'Zapiš první trénink';

  @override
  String get gsWorkoutHint => 'Začni hned a cviky přidávej průběžně.';

  @override
  String get gsDone => 'Hotovo';

  @override
  String get rtEmptyTitle => 'Co je rutina?';

  @override
  String get rtEmptyBody =>
      'Trénink, který si uložíš: tvoje cviky a série, připravené na jedno klepnutí.';

  @override
  String get rtCreateRoutine => 'Vytvořit rutinu';

  @override
  String get settingsSetupAgain => 'Spustit nastavení znovu';

  @override
  String get settingsSetupAgainHint =>
      'Cíl, posilovna a historie, jako při prvním spuštění.';

  @override
  String get dayNotFound => 'Tento den do programu nepatří.';

  @override
  String get restDayBody =>
      'Den volna. Není co trénovat; regenerace je součást plánu.';

  @override
  String finishedOn(String date) {
    return 'Dokončeno $date';
  }

  @override
  String startedOn(String date) {
    return 'Začalo $date';
  }

  @override
  String setsLoggedTotal(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Zapsáno $count sérií',
      many: 'Zapsáno $count sérií',
      few: 'Zapsány $count série',
      one: 'Zapsána 1 série',
    );
    return '$_temp0';
  }

  @override
  String get viewInHistory => 'zobrazit v historii';

  @override
  String setsLogged(int logged, int planned) {
    return 'Série $logged/$planned';
  }

  @override
  String supersetLabel(String group) {
    return 'Supersérie $group';
  }

  @override
  String get workingSets => 'Pracovní série';

  @override
  String get intensitySets => 'Intenzifikační série';

  @override
  String get trainThisNext => 'Trénovat tento den jako další';

  @override
  String get resumeToTrainTitle => 'Program je pozastavený';

  @override
  String get resumeToTrainBody => 'Začátkem tohoto tréninku se program obnoví.';

  @override
  String get resumeAndStart => 'Obnovit a začít';

  @override
  String get actionCancel => 'Zrušit';

  @override
  String get aboutProgram => 'O programu';

  @override
  String get aboutRoutines => 'O rutinách';

  @override
  String programVersion(String version) {
    return 'v$version';
  }

  @override
  String cycleProgress(String unit) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'průchod',
      'other': 'cyklus',
    });
    return 'Postup: $_temp0';
  }

  @override
  String get intensityTechniques => 'Intenzifikační techniky';

  @override
  String get weeklySchedule => 'Týdenní rozvrh';

  @override
  String weeksTitle(String unit) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'Cykly',
      'other': 'Týdny',
    });
    return '$_temp0';
  }

  @override
  String get currentWeek => 'Aktuální';

  @override
  String get manageProgram => 'Spravovat program';

  @override
  String get pauseProgram => 'Pozastavit program';

  @override
  String get pauseProgramHint =>
      'Na pauzu nebo trénink mimo program. Tvoje místo zůstane.';

  @override
  String get resumeProgramHint =>
      'Pokračovat od místa, kde byl program pozastaven.';

  @override
  String startCycleHint(String unit) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'cyklus',
      'other': 'týden',
    });
    String _temp1 = intl.Intl.selectLogic(unit, {
      'cycle': 'průchod',
      'other': 'cyklus',
    });
    return 'Spustí program znovu od začátku: $_temp0 1. Tento $_temp1 zůstane v historii.';
  }

  @override
  String restartCycle(String unit, int cycle) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'průchod',
      'other': 'cyklus',
    });
    return 'Začít znovu $_temp0 $cycle';
  }

  @override
  String restartCycleHint(String unit, int count) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'průchod',
      'other': 'cyklus',
    });
    String _temp1 = intl.Intl.selectLogic(unit, {
      'cycle': 'průchod',
      'other': 'cyklus',
    });
    String _temp2 = intl.Intl.selectLogic(unit, {
      'cycle': 'průchod',
      'other': 'cyklus',
    });
    String _temp3 = intl.Intl.selectLogic(unit, {
      'cycle': 'průchod',
      'other': 'cyklus',
    });
    String _temp4 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Smaže $count tréninků, které obsahuje tento $_temp0, a začne ho znovu.',
      many:
          'Smaže $count tréninků, které obsahuje tento $_temp1, a začne ho znovu.',
      few:
          'Smaže $count tréninky, které obsahuje tento $_temp2, a začne ho znovu.',
      one: 'Smaže 1 trénink, který obsahuje tento $_temp3, a začne ho znovu.',
    );
    return '$_temp4';
  }

  @override
  String restartCycleNothing(String unit) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'průchod',
      'other': 'cyklus',
    });
    return 'Tento $_temp0 zatím nemá žádné záznamy.';
  }

  @override
  String get programLibrary => 'Programy';

  @override
  String get programLibraryHint =>
      'Přepni na jiný program nebo nějaký importuj.';

  @override
  String nextCycleTitle(String unit, int cycle) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'průchod',
      'other': 'cyklus',
    });
    return 'Začít $_temp0 $cycle?';
  }

  @override
  String nextCycleBody(String unit, int cycle) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'cyklus',
      'other': 'týden',
    });
    String _temp1 = intl.Intl.selectLogic(unit, {
      'cycle': 'průchod',
      'other': 'cyklus',
    });
    return 'Program začne znovu: $_temp0 1. Vše, co obsahuje $_temp1 $cycle, zůstane v historii.';
  }

  @override
  String get nextCycleConfirm => 'Začít';

  @override
  String restartCycleTitle(String unit, int cycle) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'průchod',
      'other': 'cyklus',
    });
    return 'Začít znovu $_temp0 $cycle?';
  }

  @override
  String restartCycleBody(String unit, int count) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'průchod',
      'other': 'cyklus',
    });
    String _temp1 = intl.Intl.selectLogic(unit, {
      'cycle': 'průchod',
      'other': 'cyklus',
    });
    String _temp2 = intl.Intl.selectLogic(unit, {
      'cycle': 'průchod',
      'other': 'cyklus',
    });
    String _temp3 = intl.Intl.selectLogic(unit, {
      'cycle': 'průchod',
      'other': 'cyklus',
    });
    String _temp4 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count tréninků, které obsahuje tento $_temp0, se smaže i se všemi sériemi.',
      many:
          '$count tréninků, které obsahuje tento $_temp1, se smaže i se všemi sériemi.',
      few:
          '$count tréninky, které obsahuje tento $_temp2, se smažou i se všemi sériemi.',
      one:
          '1 trénink, který obsahuje tento $_temp3, se smaže i se všemi sériemi.',
    );
    String _temp5 = intl.Intl.selectLogic(unit, {
      'cycle': 'průchody',
      'other': 'cykly',
    });
    return '$_temp4 Ostatní $_temp5 a tvoje poznámky zůstanou. Nejde to vrátit.';
  }

  @override
  String get restartCycleConfirm => 'Smazat a začít znovu';

  @override
  String get noProgramTitle => 'Zatím žádný program';

  @override
  String get noProgramBody =>
      'Program plánuje trénink týden po týdnu: které dny, které cviky, kolik sérií a jak těžce. Vyber hotový a aplikace ti každý den řekne, co dělat.';

  @override
  String get noProgramBrowse => 'Procházet programy';

  @override
  String get importProgram => 'Importovat ze souboru';

  @override
  String get libraryEmpty =>
      'V tomto zařízení zatím nejsou programy. Importuj soubor programu nebo export ze SoreToday.';

  @override
  String get importNotAProgram =>
      'Tento soubor není program ani export ze SoreToday.';

  @override
  String get programActive => 'Aktivní';

  @override
  String get programOptions => 'Možnosti programu';

  @override
  String get useProgram => 'Používat tento program';

  @override
  String get deleteProgram => 'Smazat program';

  @override
  String switchProgramTitle(String program) {
    return 'Přepnout na $program?';
  }

  @override
  String switchProgramBody(String current) {
    return '$current si nechá svůj cyklus i záznamy, takže se můžeš kdykoli vrátit.';
  }

  @override
  String get switchProgramBodyFirst => 'Bude to program, podle kterého jedeš.';

  @override
  String get switchProgramConfirm => 'Přepnout';

  @override
  String deleteProgramTitle(String program) {
    return 'Smazat $program?';
  }

  @override
  String get deleteProgramBody => 'Program se odebere z tohoto zařízení.';

  @override
  String deleteProgramBodyLogged(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tréninků z něj zůstane',
      many: '$count tréninků z něj zůstane',
      few: '$count tréninky z něj zůstanou',
      one: '1 trénink z něj zůstane',
    );
    return 'Program a tvoje změny v jeho plánu se odeberou. $_temp0 v historii.';
  }

  @override
  String get deleteProgramConfirm => 'Smazat';

  @override
  String weekCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count týdnů',
      many: '$count týdnů',
      few: '$count týdny',
      one: '1 týden',
    );
    return '$_temp0';
  }

  @override
  String cycleCount(int count, int days) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count cyklů',
      many: '$count cyklů',
      few: '$count cykly',
      one: '1 cyklus',
    );
    return '$_temp0, délka ve dnech: $days';
  }

  @override
  String trainingDayCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tréninkových dní',
      many: '$count tréninkových dní',
      few: '$count tréninkové dny',
      one: '1 tréninkový den',
    );
    return '$_temp0';
  }

  @override
  String trainingDayRange(int fewest, int most) {
    return '$fewest–$most tréninkových dní';
  }

  @override
  String workoutCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tréninků',
      many: '$count tréninků',
      few: '$count tréninky',
      one: '1 trénink',
    );
    return '$_temp0';
  }

  @override
  String runPosition(int cycle, int week, int weeks) {
    return 'Cyklus $cycle · Týden $week z $weeks';
  }

  @override
  String weekTitle(int week) {
    return 'Týden $week';
  }

  @override
  String get programPaused => 'Program pozastaven';

  @override
  String get restDay => 'Den volna';

  @override
  String get startWorkout => 'Začít trénink';

  @override
  String get continueWorkout => 'Pokračovat v tréninku';

  @override
  String get openWorkout => 'Otevřít trénink';

  @override
  String get upNext => 'Na řadě';

  @override
  String get dayDone => 'Hotovo';

  @override
  String get dayInProgress => 'Probíhá';

  @override
  String cycleDoneTitle(String unit) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'Průchod',
      'other': 'Cyklus',
    });
    return '$_temp0 dokončen';
  }

  @override
  String get importing => 'Importování…';

  @override
  String get importNotAnExport => 'Tento soubor není export ze SoreToday.';

  @override
  String get importFailed => 'Import se nepodařil. Nic se nezměnilo.';

  @override
  String importDone(String program, int workouts, int sets, int notes) {
    return 'Importováno $program: tréninky $workouts, série $sets, poznámky $notes';
  }

  @override
  String get loadFailed => 'Při načítání dat se něco pokazilo.';

  @override
  String get retry => 'Zkusit znovu';

  @override
  String get plateChangeSettings => 'Změnit osy a kotouče';

  @override
  String get settingsDataResultRoutines => 'Rutiny';

  @override
  String get settingsDataResultGyms => 'Posilovny';

  @override
  String warmupCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count zahřívacích',
      many: '$count zahřívacích',
      few: '$count zahřívací',
      one: '1 zahřívací',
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
      other: '$count sérií',
      many: '$count sérií',
      few: '$count série',
      one: '1 série',
    );
    return '$_temp0';
  }

  @override
  String rirTarget(String rir) {
    return 'RIR $rir';
  }

  @override
  String get setTypeWarmup => 'Rozcvička';

  @override
  String get setTypeDrop => 'Drop set';

  @override
  String get setTypePartial => 'Částečná';

  @override
  String get setTypeHold => 'Výdrž';

  @override
  String get setTypeMyoRep => 'Myo-reps';

  @override
  String get setTypeExtension => 'Prodloužení';

  @override
  String ruleTipUp(String step, int reps) {
    return '+$step: všechny série na $reps';
  }

  @override
  String ruleTipDoubleUp(String step, int reps) {
    return '+$step: poslední série $reps opak.';
  }

  @override
  String get ruleTipClimb => 'stejná váha, o jedno opakování víc';

  @override
  String ruleTipHold(int misses, int limit) {
    return 'chyběla opakování, znovu ($misses z $limit)';
  }

  @override
  String ruleTipReset(int misses) {
    String _temp0 = intl.Intl.pluralLogic(
      misses,
      locale: localeName,
      other: 'chyběla opakování $misses× za sebou',
      many: 'chyběla opakování $misses× za sebou',
      few: 'chyběla opakování $misses× za sebou',
      one: 'chyběla opakování',
    );
    return 'reset −10 %: $_temp0';
  }

  @override
  String ruleTipRepsUp(int reps) {
    return '+1 opak.: všechny série na $reps';
  }

  @override
  String ruleTipRepsHold(int reps) {
    return 'znovu, každá série na $reps';
  }

  @override
  String ruleTipTimeUp(int seconds) {
    return '+$seconds s: plný čas v každé sérii';
  }

  @override
  String get ruleTipTimeHold => 'některá série byla kratší, znovu';

  @override
  String ruleTipTimeReset(int misses) {
    return 'reset −10 %: $misses× za sebou kratší';
  }

  @override
  String ruleRepsTarget(int reps) {
    return '$reps opak.';
  }

  @override
  String get ruleLabel => 'Progrese';

  @override
  String get ruleSheetTitle => 'Pravidlo progrese';

  @override
  String get ruleRoutineHint =>
      'Pro všechny cviky tady; každý může mít i vlastní.';

  @override
  String get ruleNone => 'Klasické tipy';

  @override
  String get ruleNoneHelp =>
      'Tipy u každé série: další váha a opakování podle tvých nejlepších sérií, jako v SoreToday.';

  @override
  String get ruleLinear => 'Lineární';

  @override
  String get ruleLinearHelp => 'Všechny série splní cíl: příště o krok těžší.';

  @override
  String get ruleDouble => 'Dvojitá progrese';

  @override
  String get ruleDoubleHelp =>
      'Šplhej v rozsahu opakování, pak přidej váhu a začni zase dole.';

  @override
  String get ruleGreyskull => 'Greyskull LP';

  @override
  String get ruleGreyskullHelp =>
      'Poslední série na maximum; 10+ opakování je dvojitý krok, neúspěch −10 %.';

  @override
  String get ruleTime => 'Přidávat čas';

  @override
  String get ruleTimeHelp => 'Každá série vydrží celý čas: příště o 5 s déle.';

  @override
  String ruleInheritRoutine(String rule) {
    return 'Jako rutina: $rule';
  }

  @override
  String ruleInheritDay(String rule) {
    return 'Jako den: $rule';
  }

  @override
  String get ruleInheritHelp => 'Řídí se pravidlem pro všechny cviky.';

  @override
  String get ormTitle => 'Odhad 1RM';

  @override
  String ormFrom(String weight, int reps, String date) {
    return 'z $weight × $reps · $date';
  }

  @override
  String get ormNone => 'Zatím žádná série do 12 opakování.';

  @override
  String get ormCap => 'Nad 12 opakování se neodhaduje.';

  @override
  String get ormCalculator => 'Kalkulačka';

  @override
  String ormWeight(String unit) {
    return 'Váha ($unit)';
  }

  @override
  String get ormReps => 'Opakování';

  @override
  String ormResult(String weight) {
    return '1RM ≈ $weight';
  }

  @override
  String get ormTable => 'Zátěže pro 1 až 12 opakování';

  @override
  String ormRepsShort(int reps) {
    return '$reps×';
  }

  @override
  String get tipApply => 'Použít tento návrh';

  @override
  String tipWarmup(int percent) {
    return '$percent % pracovní váhy';
  }

  @override
  String get tipWarmupHistory => 'tvoje poslední rozcvička';

  @override
  String get tipWarmupHistoryScaled => 'tvoje rozcvička přepočtená na dnešek';

  @override
  String get tipWarmupAdjusted => 'podle tvé rozcvičky';

  @override
  String get tipHistoryIncrease => 'minule horní hranice opakování';

  @override
  String get tipHistoryDecrease => 'minule pod rozsahem';

  @override
  String tipAimHigher(int reps) {
    String _temp0 = intl.Intl.pluralLogic(
      reps,
      locale: localeName,
      other: 'víc než $reps opakování',
      many: 'víc než $reps opakování',
      few: 'víc než $reps opakování',
      one: 'víc než 1 opakování',
    );
    return '$_temp0';
  }

  @override
  String get tipSynced => 'stejně v každé sérii';

  @override
  String get tipSessionIncrease => 'poslední série byla lehká';

  @override
  String get tipSessionTopHit => 'poslední série na horní hranici';

  @override
  String get tipSessionCarry => 'jako tvoje poslední série';

  @override
  String get tipSessionDecrease => 'poslední série nestačila';

  @override
  String get tipWarmupIncrease => 'dnes silná rozcvička';

  @override
  String get tipWarmupDecrease => 'dnes lehčí rozcvička';

  @override
  String get tipWarmupBased => 'z dnešní rozcvičky';

  @override
  String tipDeload(int percent) {
    return 'deload, $percent % obvyklého';
  }

  @override
  String get tipReadinessHold => 'beze změny kvůli Připravenosti';

  @override
  String get tipReadinessLighter => 'dnes lehčeji';

  @override
  String tipPercent(String percent, String max) {
    return '$percent % tvého maxima $max';
  }

  @override
  String percentShare(String percent) {
    return '$percent %';
  }

  @override
  String percentOfMax(String percent) {
    return '$percent % 1RM';
  }

  @override
  String percentOfExercise(String percent, String exercise) {
    return '$percent % · $exercise';
  }

  @override
  String get tipAfterBreak => 'návrat po pauze';

  @override
  String tipDerived(int percent) {
    return '$percent % pracovní série';
  }

  @override
  String get tipDerivedSame => 'stejně jako pracovní série';

  @override
  String tipDeloadBanner(String rir) {
    return 'Deload · RIR $rir nebo víc. Dnes lehčeji.';
  }

  @override
  String tipBreakBanner(int days) {
    return 'Dní od posledního tréninku: $days. Zatím nepřidávej váhu.';
  }

  @override
  String get tipReferenceUse => 'Nastavit jako nový výchozí bod';

  @override
  String get tipReferenceUndo => 'Nový výchozí bod · Zpět';

  @override
  String get tipReferenceTitle => 'Nastavit dnešek jako nový výchozí bod?';

  @override
  String tipReferenceBody(String exercise) {
    return 'Tipy pro $exercise se budou počítat od dnešního tréninku. Starší výsledky zůstanou v historii.';
  }

  @override
  String get tipReferenceConfirm => 'Použít';

  @override
  String get weeklyProgressTitle => 'Proti minulému týdnu';

  @override
  String weeklyProgressBody(
    int previousWeek,
    String previousWeight,
    int week,
    String weight,
    String change,
  ) {
    return 'Poslední pracovní série, stejný den:\nTýden $previousWeek: $previousWeight\nTýden $week: $weight\nZměna: $change';
  }

  @override
  String get refTitle => 'Výchozí bod pokroku';

  @override
  String get refAll =>
      'Do tipů a hodnot v prázdných sériích se počítají všechny tréninky.';

  @override
  String refFrom(String date) {
    return 'Počítá se od tréninku z $date. Dřívější tréninky se do tipů a hodnot v prázdných sériích nepočítají; v historii zůstávají.';
  }

  @override
  String get refClear => 'Počítat vše';

  @override
  String get refMove => 'Přesunout';

  @override
  String get refChoose => 'Vybrat trénink';

  @override
  String get refPickTitle => 'Od kterého tréninku počítat?';

  @override
  String get refPickHint =>
      'Počítá se tento trénink a všechny po něm; dřívější se ignorují.';

  @override
  String get plateButton => 'Kotouče';

  @override
  String get plateTitle => 'Kotouče';

  @override
  String get plateEzBar => 'EZ osa';

  @override
  String get plateSmithBar => 'Osa multipressu';

  @override
  String get plateTrapBar => 'Trap bar';

  @override
  String get plateNoBar => 'Bez osy';

  @override
  String plateSum(String bar, String side) {
    return '$bar + $side na stranu';
  }

  @override
  String get platePerSide => 'Na stranu';

  @override
  String get platePerSideDumbbell => 'Na stranu jednoručky';

  @override
  String get plateNone => 'Bez kotoučů, jen osa.';

  @override
  String plateCount(int count, String plate) {
    return '$count × $plate';
  }

  @override
  String plateNotExact(String weight) {
    return '$weight z tvých kotoučů nesložíš.';
  }

  @override
  String plateUnderBar(String weight) {
    return '$weight je méně než prázdná osa.';
  }

  @override
  String plateUse(String weight) {
    return 'Použít $weight';
  }

  @override
  String workoutProgress(int done, int total) {
    return 'Série: $done z $total';
  }

  @override
  String get workoutMenu => 'Akce tréninku';

  @override
  String get workoutEmpty => 'Pro tento trénink není nic naplánováno.';

  @override
  String get workoutGone => 'Tento trénink už neexistuje.';

  @override
  String get resetWorkout => 'Resetovat trénink';

  @override
  String get resetWorkoutTitle => 'Začít tento trénink znovu?';

  @override
  String get resetWorkoutBody =>
      'Všechno, co je v něm zapsané, přeskočené nebo vyměněné, se odebere.';

  @override
  String get summaryTitle => 'Souhrn';

  @override
  String get summaryDuration => 'Čas';

  @override
  String get summaryVolume => 'Objem';

  @override
  String get summaryExercises => 'Cviky';

  @override
  String get summarySets => 'Série';

  @override
  String summaryRecords(String names) {
    return 'Nové maximum: $names';
  }

  @override
  String get sheetCancel => 'Zrušit';

  @override
  String get sheetSave => 'Uložit';

  @override
  String get sheetDone => 'Hotovo';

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
  String get badgeSkipped => 'Přeskočeno';

  @override
  String get badgeCompleted => 'Dokončeno';

  @override
  String get supersetGroupLabel => 'Supersérie';

  @override
  String supersetWithRest(String rest) {
    return 'Supersérie · pauza $rest po kole';
  }

  @override
  String get exerciseMenu => 'Akce cviku';

  @override
  String get actionSwap => 'Vyměnit';

  @override
  String get actionEquipmentTaken => 'Vybavení je obsazené';

  @override
  String takenTitle(String equipment) {
    return 'Obsazeno: $equipment';
  }

  @override
  String takenSetsToDo(String name, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'zbývá $count sérií',
      many: 'zbývá $count sérií',
      few: 'zbývají $count série',
      one: 'zbývá 1 série',
    );
    return '$name · $_temp0';
  }

  @override
  String get takenLater => 'Později v tomto tréninku';

  @override
  String takenDoFirst(String name) {
    return 'Nejdřív $name';
  }

  @override
  String takenThenBack(String name) {
    return 'Pak zpět na $name';
  }

  @override
  String get takenInstead => 'Teď něco jiného';

  @override
  String takenLastTime(String set) {
    return 'minule $set';
  }

  @override
  String get takenNotDone => 'ještě nehotovo';

  @override
  String get takenSwapped => 'Vyměněno pro tento trénink';

  @override
  String takenMoved(String name, String first) {
    return '$name přijde na řadu po $first';
  }

  @override
  String get actionLogging => 'Jak se série zapisují';

  @override
  String get actionEditSets => 'Upravit série';

  @override
  String get editScopeTitle => 'Kde změnu ponechat';

  @override
  String get editScopeToday => 'Jen dnes';

  @override
  String get editScopeRoutine => 'Dnes a v rutině';

  @override
  String get editScopeProgram => 'Dnes a v dalších trénincích programu';

  @override
  String get editScopeProgramDetail =>
      'Pozdější týdny si nechají vlastní naplánované série. Změněný cíl RIR se v každém týdnu posune o stejný krok; ostatní změny platí tam, kde měl týden stejný plán jako dnešek.';

  @override
  String get actionAddNote => 'Přidat poznámku';

  @override
  String get actionVideo => 'Video';

  @override
  String get actionExerciseHistory => 'Historie';

  @override
  String get actionSkip => 'Přeskočit';

  @override
  String get skipExercise => 'Přeskočit cvik';

  @override
  String get actionUnskip => 'Přece jen odcvičit';

  @override
  String get actionCompleteExercise => 'Dokončit cvik';

  @override
  String get actionReopenExercise => 'Znovu otevřít cvik';

  @override
  String get actionResetExercise => 'Resetovat';

  @override
  String get resetExerciseTitle => 'Resetovat tento cvik?';

  @override
  String get resetExerciseBody =>
      'Jeho zapsané série v tomto tréninku se odeberou.';

  @override
  String get actionRemoveFromWorkout => 'Odebrat z tréninku';

  @override
  String removeExerciseTitle(String name) {
    return 'Odebrat $name?';
  }

  @override
  String removeExerciseBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count zapsaných sérií se zahodí.',
      many: '$count zapsaných sérií se zahodí.',
      few: '$count zapsané série se zahodí.',
      one: '1 zapsaná série se zahodí.',
    );
    return '$_temp0 V programu cvik zůstane.';
  }

  @override
  String get sectionWarmup => 'Rozcvička';

  @override
  String get sectionWorking => 'Pracovní série';

  @override
  String get addSet => 'Přidat sérii';

  @override
  String get removeSet => 'Odebrat sérii';

  @override
  String get removeSetSwipe => 'Odebrat';

  @override
  String get duplicateSetSwipe => 'Duplikovat';

  @override
  String get setRemoved => 'Série odebrána';

  @override
  String get nextExercise => 'Další cvik';

  @override
  String startRest(String time) {
    return 'Pauza $time';
  }

  @override
  String restTaken(String time) {
    return 'pauza $time';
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
    return '$change váhy';
  }

  @override
  String holdSecondsIn(int seconds, String position) {
    return '$seconds s výdrž, $position';
  }

  @override
  String tempoHint(String tempo) {
    return 'tempo $tempo';
  }

  @override
  String get effortLight => 'lehce';

  @override
  String get effortModerate => 'středně';

  @override
  String get effortHeavy => 'těžce';

  @override
  String get romPartialStretched => 'částečná v protažení';

  @override
  String get romPartialShortened => 'částečná ve stažení';

  @override
  String get romFull => 'plný rozsah';

  @override
  String get positionStretched => 'protažení';

  @override
  String get positionContracted => 'stažení';

  @override
  String get notesPill => 'Poznámky';

  @override
  String notesCount(int count) {
    return 'Poznámky · $count';
  }

  @override
  String get notesTitle => 'Poznámky';

  @override
  String get notesEmpty => 'K tomuto cviku zatím nejsou poznámky.';

  @override
  String notePosition(int cycle, int week) {
    return 'cyklus $cycle, týden $week';
  }

  @override
  String get noteEdited => 'upraveno';

  @override
  String get editNote => 'Upravit poznámku';

  @override
  String get deleteNote => 'Smazat poznámku';

  @override
  String get deleteNoteTitle => 'Smazat tuto poznámku?';

  @override
  String get deleteNoteBody => 'Nepůjde obnovit.';

  @override
  String get noteHint =>
      'Jak to šlo, nastavení stroje, které si chceš pamatovat…';

  @override
  String get alternativesPill => 'Alternativy';

  @override
  String get alternativesTitle => 'Vyměnit cvik';

  @override
  String alternativesFor(String name) {
    return 'Místo $name';
  }

  @override
  String get alternativeCurrent => 'Teď';

  @override
  String get alternativeOriginal => 'Program';

  @override
  String get alternativesEmpty => 'Plán nemá pro tento cvik alternativy.';

  @override
  String get swapThisWorkout => 'Jen tento trénink';

  @override
  String get swapFromNowOn => 'Odteď vždy';

  @override
  String get customExercise => 'Vlastní cvik';

  @override
  String get inputWeight => 'Váha';

  @override
  String get restKindSet => 'Pauza';

  @override
  String get restKindWarmup => 'Pauza po rozcvičce';

  @override
  String get restAlertsTitle => 'Upozornění na pauzu';

  @override
  String get restAlertsBody =>
      'Dostaneš oznámení, když pauza skončí, i když je aplikace na pozadí.';

  @override
  String get restAlertsLater => 'Teď ne';

  @override
  String get restAlertsAllow => 'Zapnout';

  @override
  String get restKindSuperset => 'Pauza v supersérii';

  @override
  String get restShorter => '−15 s';

  @override
  String get restLonger => '+15 s';

  @override
  String get restSkip => 'Přeskočit';

  @override
  String get restMinimise => 'Zmenšit časovač';

  @override
  String get restExpand => 'Zobrazit časovač';

  @override
  String get restOverTitle => 'Konec pauzy';

  @override
  String get restRunningTitle => 'Pauza běží';

  @override
  String get restRunningBody => 'Až pauza skončí, časovač pípne.';

  @override
  String get restOverBody => 'Čas na další sérii.';

  @override
  String restOverBodyFor(String name) {
    return 'Další série: $name';
  }

  @override
  String get finishWorkout => 'Dokončit trénink';

  @override
  String get workoutFinished => 'Trénink dokončen';

  @override
  String get reopenWorkout => 'Znovu otevřít';

  @override
  String get workoutEdit => 'Upravit';

  @override
  String get workoutEditing => 'Úpravy';

  @override
  String get workoutEditDone => 'Hotovo';

  @override
  String get workoutTimesAction => 'Datum a čas';

  @override
  String get workoutTimesTitle => 'Datum a délka';

  @override
  String get workoutTimesHint =>
      'Série se přesunou s tréninkem. Historie, rekordy a tipy ho počítají k novému datu.';

  @override
  String get workoutTimesDay => 'Den';

  @override
  String get workoutTimesStart => 'Začít';

  @override
  String get workoutTimesDuration => 'Délka';

  @override
  String get workoutTimesShorter => 'O 5 minut kratší';

  @override
  String get workoutTimesLonger => 'O 5 minut delší';

  @override
  String workoutTimesMinutes(int minutes) {
    return '$minutes min';
  }

  @override
  String get freeWorkout => 'Trénink';

  @override
  String get columnSet => 'Série';

  @override
  String get columnTarget => 'Cíl';

  @override
  String get columnLastTime => 'Minule';

  @override
  String get columnPlan => 'Cíl · minule';

  @override
  String get columnWeight => 'kg';

  @override
  String get columnWeightText => 'Zátěž';

  @override
  String columnAddedWeight(String unit) {
    return '+$unit';
  }

  @override
  String get bodyweightLoad => 'VV';

  @override
  String bodyweightPlus(String load) {
    return 'VV +$load';
  }

  @override
  String get columnReps => 'Opak.';

  @override
  String get columnSeconds => 'Sek.';

  @override
  String get columnRir => 'RIR';

  @override
  String lastTime(String date) {
    return 'Minule · $date';
  }

  @override
  String lastTimeAt(String date, int week) {
    return 'Minule · $date · týden $week';
  }

  @override
  String get firstTime => 'Tento cvik poprvé';

  @override
  String previousSet(String value) {
    return 'minule $value';
  }

  @override
  String restLabel(String rest) {
    return 'Pauza $rest';
  }

  @override
  String yourNote(String date) {
    return 'Tvoje poznámka · $date';
  }

  @override
  String get outsidePlan => 'Mimo plán';

  @override
  String get logSet => 'Zapsat sérii';

  @override
  String get unlogSet => 'Vrátit sérii';

  @override
  String holdSeconds(int seconds) {
    return '$seconds s výdrž';
  }

  @override
  String get unknownExercise => 'Neznámý cvik';

  @override
  String get extRowTitle => 'Importovat z jiné aplikace';

  @override
  String get extRowHint =>
      'Hevy, Strong, FitNotes, Fitbod, CSV ze Sore Today nebo stará aplikace SoreToday';

  @override
  String extPreviewTitle(String app) {
    return 'Import z $app';
  }

  @override
  String extPreviewIntro(String app) {
    return 'Zatím se nic neuložilo. Zkontroluj, co přijde, a pak importuj. Tréninky přijdou mimo programy, pod názvy z $app.';
  }

  @override
  String get extGroupContents => 'Co přijde';

  @override
  String get extWorkouts => 'Tréninky';

  @override
  String get extSets => 'Série';

  @override
  String get extDates => 'Období';

  @override
  String extDateRange(String from, String to) {
    return '$from – $to';
  }

  @override
  String get extMatched => 'Nalezené cviky';

  @override
  String get extCreated => 'Nové vlastní cviky';

  @override
  String get extWalksGroup => 'Chůze';

  @override
  String get extWalks => 'Zahrnout chůzi';

  @override
  String extWalksHint(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tréninků v souboru je jen chůze.',
      many: '$count tréninků v souboru je jen chůze.',
      few: '$count tréninky v souboru jsou jen chůze.',
      one: '1 trénink v souboru je jen chůze.',
    );
    return '$_temp0';
  }

  @override
  String get extUnitGroup => 'Jednotka váhy';

  @override
  String get extUnitHint =>
      'Soubor neříká, v jaké jednotce jsou váhy. Vyber tu, ve které byly zapsané.';

  @override
  String get extUnitKg => 'kg';

  @override
  String get extUnitLb => 'lb';

  @override
  String extDistanceNote(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count sérií o vzdálenost přijde',
      many: '$count sérií o vzdálenost přijde',
      few: '$count série o vzdálenost přijdou',
      one: '1 série o vzdálenost přijde',
    );
    return 'Tato aplikace zatím neukládá vzdálenosti: $_temp0. Váha, opakování a čas se přenesou.';
  }

  @override
  String extSkippedNote(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count řádků',
      many: '$count řádků',
      few: '$count řádky',
      one: '1 řádek',
    );
    return '$_temp0 bez data, cviku nebo naměřené hodnoty se vynechá.';
  }

  @override
  String extUnmatchedGroup(int count) {
    return 'Nenalezeno v knihovně ($count)';
  }

  @override
  String get extUnmatchedBody =>
      'Z každého se stane tvůj vlastní cvik. Pokud víš, který cvik to je, vyber ho.';

  @override
  String get extBecomesOwn => 'nový vlastní cvik';

  @override
  String extPickedAs(String name) {
    return 'jako $name';
  }

  @override
  String get extPick => 'Vybrat';

  @override
  String get extUnpick => 'Nechat jako vlastní cvik';

  @override
  String extImportButton(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Importovat $count tréninků',
      many: 'Importovat $count tréninků',
      few: 'Importovat $count tréninky',
      one: 'Importovat 1 trénink',
    );
    return '$_temp0';
  }

  @override
  String extDoneBody(String app) {
    return 'Tvoje historie z $app je v záznamech.';
  }

  @override
  String get extAdded => 'Nové tréninky';

  @override
  String get extUpdated => 'Už tu byly, aktualizováno';

  @override
  String get extNewExercises => 'Nové cviky';

  @override
  String get extErrorTitle => 'Tento soubor nejde importovat';

  @override
  String extErrorMissingColumn(String app, String column) {
    return 'Tohle není export z $app: chybí sloupec „$column“.';
  }

  @override
  String extErrorLooksLike(String other) {
    return 'Vypadá to jako export z $other. Vyber místo toho $other.';
  }

  @override
  String extErrorEmpty(String app) {
    return 'Soubor je prázdný. Vyexportuj historii z $app znovu.';
  }

  @override
  String extErrorNoSets(String app) {
    return 'Žádný řádek tohoto exportu z $app není série s datem, cvikem a naměřenou hodnotou.';
  }

  @override
  String extErrorUnreadable(String app) {
    return 'Soubor se nepodařilo přečíst. Vyber soubor CSV vyexportovaný z $app.';
  }

  @override
  String get extErrorAgain => 'Vybrat jiný soubor';

  @override
  String get extErrorClose => 'Zavřít';

  @override
  String get extSaveFailed =>
      'Tréninky se nepodařilo importovat. Nic se nezměnilo.';

  @override
  String get shareMenu => 'Více';

  @override
  String get shareAction => 'Sdílet';

  @override
  String get shareRoutines => 'Sdílet rutiny…';

  @override
  String get shareProgram => 'Sdílet program';

  @override
  String get shareImport => 'Importovat soubor plánu';

  @override
  String get shareChooseRoutines => 'Které rutiny?';

  @override
  String shareChooseButton(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Sdílet $count rutin',
      many: 'Sdílet $count rutin',
      few: 'Sdílet $count rutiny',
      one: 'Sdílet 1 rutinu',
      zero: 'Vyber rutiny',
    );
    return '$_temp0';
  }

  @override
  String get shareFailed => 'Soubor plánu se nepodařilo sdílet';

  @override
  String shareImportTitle(String name) {
    return 'Importovat „$name“';
  }

  @override
  String get shareImportTitlePlain => 'Importovat tento plán';

  @override
  String shareRoutineCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count rutin',
      many: '$count rutin',
      few: '$count rutiny',
      one: '1 rutina',
    );
    return '$_temp0';
  }

  @override
  String shareProgramCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count programů',
      many: '$count programů',
      few: '$count programy',
      one: '1 program',
    );
    return '$_temp0';
  }

  @override
  String get shareImportBody =>
      'Rutina nebo program, které už z tohoto souboru máš, se podle něj aktualizují, zbytek se přidá. Nic jiného se nezmění a žádné tréninky s tím nepřijdou.';

  @override
  String get shareImportButton => 'Importovat';

  @override
  String shareImported(int added, int updated) {
    return 'Plán importován: přidáno $added, aktualizováno $updated';
  }

  @override
  String get shareNotAPlan => 'Tohle není soubor plánu Sore Today';

  @override
  String get shareIsBackup =>
      'Tohle je celá záloha. Obnov ji v Nastavení → Data.';

  @override
  String get shareNewer =>
      'Tento plán je z novější verze aplikace. Nejdřív aplikaci aktualizuj.';

  @override
  String get shareDamaged => 'Soubor plánu je poškozený a nejde přečíst';

  @override
  String get shareReadFailed => 'Soubor se nepodařilo přečíst';

  @override
  String get shareCardTitle => 'Sdílet trénink';

  @override
  String get shareCardSquare => 'Čtverec';

  @override
  String get shareCardStory => 'Příběh';

  @override
  String get shareCardLight => 'Světlý';

  @override
  String get shareCardDark => 'Tmavý';

  @override
  String get shareCardHideWeights => 'Skrýt váhy';

  @override
  String get shareCardHideBodyWeight => 'Skrýt tělesnou váhu';

  @override
  String get shareCardFailed => 'Obrázek se nepodařilo sdílet';

  @override
  String shareCardBodyWeight(String weight) {
    return 'Tělesná váha $weight';
  }

  @override
  String shareCardSets(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count sérií',
      many: '$count sérií',
      few: '$count série',
      one: '1 série',
    );
    return '$_temp0';
  }

  @override
  String shareCardMore(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '+$count dalších cviků',
      many: '+$count dalších cviků',
      few: '+$count další cviky',
      one: '+1 další cvik',
    );
    return '$_temp0';
  }

  @override
  String get shareCardImageLabel => 'Obrázek tréninku';

  @override
  String get gymSettingsGroup => 'Posilovna';

  @override
  String get gymSettingsTitle => 'Posilovny a vybavení';

  @override
  String get gymSettingsNone =>
      'Posilovna nenastavena: nabízejí se všechny cviky';

  @override
  String gymEquipmentCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count kusů vybavení',
      many: '$count kusů vybavení',
      few: '$count kusy vybavení',
      one: '1 kus vybavení',
      zero: 'Jen vlastní váha',
    );
    return '$_temp0';
  }

  @override
  String get gymListTitle => 'Posilovny';

  @override
  String get gymListIntro =>
      'Zaškrtni, co tvoje posilovna má. Cviky, na které nemá vybavení, se ti nebudou plést do cesty.';

  @override
  String get gymListEmptyTitle => 'Zatím žádná posilovna';

  @override
  String get gymListEmptyBody =>
      'Přidej místo, kde trénuješ, a zaškrtni jeho vybavení.';

  @override
  String get gymAdd => 'Přidat posilovnu';

  @override
  String get gymActive => 'Trénuješ tady';

  @override
  String gymSetActive(String name) {
    return 'Trénovat v: $name';
  }

  @override
  String get gymNone => 'Bez posilovny';

  @override
  String get gymNoneHint => 'Nabízejí se všechny cviky';

  @override
  String get gymNew => 'Nová posilovna';

  @override
  String get gymEdit => 'Upravit posilovnu';

  @override
  String get gymName => 'Název';

  @override
  String get gymNameHint => 'Doma, fitness centrum…';

  @override
  String get gymDefaultName => 'Moje posilovna';

  @override
  String get gymPresets => 'Začít od';

  @override
  String get gymPresetCommercial => 'Velká posilovna';

  @override
  String get gymPresetCommercialHint => 'Všechno';

  @override
  String get gymPresetHome => 'Domácí posilovna';

  @override
  String get gymPresetHomeHint => 'Jednoručky a lavice';

  @override
  String get gymPresetBodyweight => 'Vlastní váha';

  @override
  String get gymPresetBodyweightHint => 'Bez vybavení';

  @override
  String get gymEquipment => 'Vybavení';

  @override
  String gymSelectedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Vybráno $count',
      many: 'Vybráno $count',
      few: 'Vybráno $count',
      one: 'Vybráno $count',
      zero: 'Nic nevybráno',
    );
    return '$_temp0';
  }

  @override
  String get gymSummaryEmpty =>
      'Zatím není nic vybráno, takže se hodí jen cviky s vlastní váhou. Níže zaškrtni, co tato posilovna má.';

  @override
  String gymSummaryShowAll(int count) {
    return 'Zobrazit vše ($count)';
  }

  @override
  String get gymSummaryShowLess => 'Zobrazit méně';

  @override
  String gymSummaryMore(int count) {
    return '+$count dalších';
  }

  @override
  String get gymGroupFreeWeights => 'Volné váhy';

  @override
  String get gymGroupMachines => 'Stroje a kladky';

  @override
  String get gymGroupBodyweight => 'Vlastní váha';

  @override
  String get gymGroupAccessories => 'Doplňky';

  @override
  String gymGroupCount(int selected, int total) {
    return '$selected z $total';
  }

  @override
  String get gymSelectAll => 'Vybrat vše';

  @override
  String get gymSelectNone => 'Vymazat';

  @override
  String get gymCategoryFreeWeights => 'Volné váhy';

  @override
  String get gymCategoryBenchesRacks => 'Lavice a stojany';

  @override
  String get gymCategoryCable => 'Kladky';

  @override
  String get gymCategoryMachines => 'Stroje';

  @override
  String get gymCategoryBandsSuspension => 'Gumy a závěsné systémy';

  @override
  String get gymCategoryCardio => 'Kardio';

  @override
  String get gymCategoryAccessories => 'Doplňky';

  @override
  String get gymPresetHotel => 'Hotel';

  @override
  String get gymPresetHotelHint => 'Lehké jednoručky a kardio';

  @override
  String get gymPresetOutdoors => 'Venku';

  @override
  String get gymPresetOutdoorsHint => 'Hrazdy v parku';

  @override
  String get gymSearchHint => 'Hledat vybavení';

  @override
  String gymSearchNone(String query) {
    return 'Dotazu „$query“ neodpovídá žádné vybavení.';
  }

  @override
  String get gymWeights => 'Váhy';

  @override
  String get gymWeightsHint =>
      'Jaké váhy tato posilovna má, aby se na ně návrhy zaokrouhlovaly.';

  @override
  String get gymWeightDumbbells => 'Jednoručky';

  @override
  String get gymWeightKettlebells => 'Kettlebelly';

  @override
  String get gymWeightPlates => 'Osa a kotouče';

  @override
  String get gymWeightStack => 'Závaží strojů';

  @override
  String get gymWeightsUsual => 'Obvyklá sada';

  @override
  String gymWeightsSummary(int count, String from, String to) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count vah',
      many: '$count vah',
      few: '$count váhy',
      one: '1 váha',
    );
    return '$_temp0 · $from–$to';
  }

  @override
  String get gymWeightsPick => 'Klepni na váhy, které tato posilovna má.';

  @override
  String get gymWeightsUseUsual => 'Použít obvyklou sadu';

  @override
  String get gymWeightsDone => 'Hotovo';

  @override
  String get gymPlatesFromSettings => 'Jako v Nastavení';

  @override
  String get gymPlatesOwn => 'Tato posilovna má vlastní osu a kotouče';

  @override
  String get gymPlatesOwnHint => 'Jinak se použijí osy a kotouče z Nastavení.';

  @override
  String get gymPlatesBar => 'Osa';

  @override
  String get gymPlatesSizes => 'Kotouče';

  @override
  String get gymStackFrom => 'Nejlehčí';

  @override
  String get gymStackTo => 'Nejtěžší';

  @override
  String get gymStackStep => 'Krok';

  @override
  String gymStackSummary(String from, String to, String step) {
    return '$from–$to, po $step';
  }

  @override
  String get gymChipNone => 'Bez posilovny';

  @override
  String gymChipLabel(String name) {
    return 'Trénuješ v: $name. Změnit posilovnu';
  }

  @override
  String get gymSwitchTitle => 'Kde trénuješ?';

  @override
  String get gymManage => 'Spravovat posilovny';

  @override
  String get gymNote => 'Poznámka';

  @override
  String get gymNoteHint => 'Otevírací doba, co chybí…';

  @override
  String get gymMore => 'Více';

  @override
  String get gymDuplicate => 'Duplikovat';

  @override
  String gymCopyName(String name) {
    return '$name (kopie)';
  }

  @override
  String get gymDelete => 'Smazat posilovnu';

  @override
  String gymDeleteTitle(String name) {
    return 'Smazat $name?';
  }

  @override
  String get gymDeleteBody =>
      'Tvoje tréninky zůstanou. Zmizí jen posilovna a seznam jejího vybavení.';

  @override
  String gymFilterOn(String name) {
    return 'Jen co umožňuje $name';
  }

  @override
  String gymFilterHidden(int count, String name) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Ještě $count mimo $name',
      many: 'Ještě $count mimo $name',
      few: 'Ještě $count mimo $name',
      one: 'Ještě 1 mimo $name',
    );
    return '$_temp0';
  }

  @override
  String get gymFilterShowAll => 'Zobrazit všechny cviky';

  @override
  String gymMissing(String name, String equipment) {
    return '$name nemá: $equipment.';
  }

  @override
  String gymSuggested(String name) {
    return 'Jde dělat v: $name';
  }

  @override
  String get gymSuggestedAny => 'Stejný sval';

  @override
  String get gymSuggestedNone => 'Na tento sval tu nic nejde.';

  @override
  String get gymChooseFromLibrary => 'Vybrat z galerie';

  @override
  String get gymTrainedBefore => 'Už trénováno';

  @override
  String get recTitle => 'Regenerace';

  @override
  String get recAllFresh => 'Vše je odpočaté';

  @override
  String get recAllFreshBody => 'Trénuj a mapa ukáže, co potřebuje odpočinek.';

  @override
  String get recFront => 'Zepředu';

  @override
  String get recBack => 'Zezadu';

  @override
  String get recLegendTired => 'Unavené';

  @override
  String get recLegendFresh => 'Odpočaté';

  @override
  String get recFresh => 'Odpočaté';

  @override
  String recReadyIn(String time) {
    return 'odpočaté za $time';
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
  String get recUnderHour => 'do 1 h';

  @override
  String recPercent(int percent) {
    return '$percent %';
  }

  @override
  String get recReady => 'Připraveno k tréninku';

  @override
  String get recResting => 'Potřebuje odpočinek';

  @override
  String recCardFresh(String muscles) {
    return 'Odpočaté: $muscles';
  }

  @override
  String recCardTired(String muscles) {
    return 'Regeneruje se: $muscles';
  }

  @override
  String get recOpenMap => 'Mapa regenerace';

  @override
  String get recGenerate => 'Vygenerovat trénink';

  @override
  String get recGenerateHint =>
      'Z toho, co je odpočaté a co má tvoje posilovna';

  @override
  String get recHowTitle => 'Jak se to odhaduje';

  @override
  String get recHowBody =>
      'Těžké série unaví naplno sval, na který cvik míří, a částečně pomocné svaly. Malé svaly se zregenerují asi za dva dny, velké až za čtyři.';

  @override
  String get genGym => 'Posilovna';

  @override
  String get genGymNone => 'Bez posilovny: všechny cviky';

  @override
  String get genManageGyms => 'Spravovat posilovny';

  @override
  String get genMinutes => 'Čas';

  @override
  String get genFocusAuto => 'Auto';

  @override
  String get genFocusFullBody => 'Celé tělo';

  @override
  String get genFocusUpper => 'Horní polovina';

  @override
  String get genFocusLower => 'Dolní polovina';

  @override
  String get genFocusPush => 'Push';

  @override
  String get genFocusPull => 'Pull';

  @override
  String get genFocusLegs => 'Nohy';

  @override
  String get genRirHint =>
      'Pracovní série říkají, kolik opakování nechat v rezervě';

  @override
  String genAutoPicked(String focus) {
    return 'Auto vybralo: $focus, dnes nejodpočatější';
  }

  @override
  String genSets(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count sérií',
      many: '$count sérií',
      few: '$count série',
      one: '1 série',
    );
    return '$_temp0';
  }

  @override
  String genAbout(int minutes) {
    return 'asi $minutes min';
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
      other: '$count zahřívacích',
      many: '$count zahřívacích',
      few: '$count zahřívací',
      one: '1 zahřívací',
    );
    return '$_temp0';
  }

  @override
  String get genReplace => 'Vyměnit';

  @override
  String get genRemove => 'Odebrat';

  @override
  String genReplaceTitle(String name) {
    return 'Vyměnit $name';
  }

  @override
  String get genShuffle => 'Zamíchat';

  @override
  String get genStart => 'Začít trénink';

  @override
  String get genStartFailed => 'Trénink se nepodařilo začít';

  @override
  String get genEmptyTitle => 'Není z čeho vybírat';

  @override
  String get genEmptyBody =>
      'Tato posilovna nemá na toto zaměření vybavení. Zkus jinou posilovnu nebo zaměření.';

  @override
  String genWorkoutName(String focus) {
    return '$focus · vygenerováno';
  }

  @override
  String get settingsGroupAppearance => 'Vzhled';

  @override
  String get settingsGroupUnits => 'Jednotky';

  @override
  String get settingsGroupTimer => 'Časovač pauzy';

  @override
  String get settingsGroupWorkout => 'Trénink';

  @override
  String get settingsGroupPlates => 'Kalkulačka kotoučů';

  @override
  String get settingsGroupProgram => 'Program';

  @override
  String get settingsGroupData => 'Data';

  @override
  String get settingsGroupAccount => 'Účet';

  @override
  String get settingsGroupAbout => 'O aplikaci';

  @override
  String get settingsTheme => 'Motiv';

  @override
  String get settingsThemeSystem => 'Systém';

  @override
  String get settingsThemeLight => 'Světlý';

  @override
  String get settingsThemeDark => 'Tmavý';

  @override
  String get settingsWeightUnit => 'Jednotka váhy';

  @override
  String get settingsUnitKg => 'Kilogramy';

  @override
  String get settingsUnitLb => 'Libry';

  @override
  String get settingsUnitHint =>
      'Váhy se vždy ukládají v kilogramech a pro zobrazení se přepočítají, takže přepnutí tvoje záznamy nezmění.';

  @override
  String get settingsTimerEnabled => 'Časovač pauzy';

  @override
  String get settingsTimerEnabledOn => 'Spustí se sám, když zapíšeš sérii.';

  @override
  String get settingsTimerEnabledOff => 'Vypnuto. Sám se nikdy nespustí.';

  @override
  String get settingsTimerStyle => 'Vzhled';

  @override
  String get settingsTimerStyleNormal => 'Karta';

  @override
  String get settingsTimerStyleMini => 'Mini';

  @override
  String get settingsTimerStyleAutomatic => 'Auto';

  @override
  String get settingsTimerStyleNormalHint => 'Celá karta dole na obrazovce.';

  @override
  String get settingsTimerStyleMiniHint => 'Malý kroužek v rohu.';

  @override
  String get settingsTimerStyleAutomaticHint =>
      'Karta, která se po 15 sekundách zmenší na kroužek.';

  @override
  String get settingsTimerBeep => 'Zvuk';

  @override
  String get settingsTimerBeepOff => 'Vyp.';

  @override
  String get settingsTimerBeepEnd => 'Konec';

  @override
  String get settingsTimerBeepLast5 => '5 s';

  @override
  String get settingsTimerBeepLast10 => '10 s';

  @override
  String get settingsTimerBeepOffHint => 'Bez zvuku.';

  @override
  String get settingsTimerBeepEndHint => 'Jedno pípnutí na konci pauzy.';

  @override
  String get settingsTimerBeepLast5Hint =>
      'Pípá posledních 5 sekund a na konci. Se zamčeným telefonem zazní jen konec.';

  @override
  String get settingsTimerBeepLast10Hint =>
      'Pípá posledních 10 sekund a na konci. Se zamčeným telefonem zazní jen konec.';

  @override
  String get settingsTimerLockedSilent => 'Povolit oznámení';

  @override
  String get settingsTimerLockedSilentHint =>
      'Oznámení jsou vypnutá, takže konec pauzy při zamčeném telefonu nebo s aplikací na pozadí neuslyšíš.';

  @override
  String get settingsTimerLowersAudio => 'Ztlumit ostatní zvuk';

  @override
  String get settingsTimerLowersAudioHint =>
      'Když časovač pípá, ztiší hudbu nebo podcasty.';

  @override
  String get settingsTimerVibration => 'Vibrace';

  @override
  String get settingsTimerVibrationHint => 'Zavibruje, když pauza skončí.';

  @override
  String get settingsExtraSets => 'Série navíc';

  @override
  String get settingsExtraSetsHint =>
      'Během tréninku můžeš přidávat a odebírat pracovní série.';

  @override
  String get settingsProgressTips => 'Tipy k progresi';

  @override
  String get settingsProgressTipsHint =>
      'Návrhy váhy a opakování pro zahřívací a pracovní série.';

  @override
  String get settingsPlatesCalculator => 'Kalkulačka kotoučů';

  @override
  String get settingsPlatesCalculatorHint =>
      'Ukáže, které kotouče dát na každou stranu.';

  @override
  String get settingsPlatesConfig => 'Osy a kotouče';

  @override
  String settingsPlatesSummary(String bar, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count kotoučů',
      many: '$count kotoučů',
      few: '$count kotouče',
      one: '1 kotouč',
    );
    return 'Osa $bar · $_temp0';
  }

  @override
  String settingsPlatesUnitHint(String unit) {
    return 'Všechno je tu v $unit. Jednotku změníš v Nastavení.';
  }

  @override
  String get settingsPlatesGroupBars => 'Osy';

  @override
  String get settingsPlatesBarbell => 'Rovná osa';

  @override
  String get settingsPlatesDumbbell => 'Osa jednoručky';

  @override
  String get settingsPlatesDumbbellHint =>
      'Prázdná osa jedné nakládací jednoručky.';

  @override
  String get settingsPlatesOtherBar => 'Jiná osa';

  @override
  String get settingsPlatesOtherBarHint => 'EZ osa nebo krátká osa.';

  @override
  String get settingsPlatesGroupPlates => 'Kotouče';

  @override
  String get settingsPlatesListHint =>
      'Všechny kotouče, které můžeš naložit. Klepnutím kotouč odebereš.';

  @override
  String get settingsPlatesAdd => 'Přidat';

  @override
  String get settingsPlatesAddHint => 'Nový kotouč';

  @override
  String get settingsPlatesInvalid => 'Zadej váhu větší než nula.';

  @override
  String get settingsPlatesDuplicate => 'Tento kotouč už v seznamu je.';

  @override
  String settingsPlatesRemove(String plate) {
    return 'Odebrat $plate';
  }

  @override
  String get settingsPlatesRestore => 'Obnovit výchozí';

  @override
  String get settingsShowSchedule => 'Týdenní rozvrh';

  @override
  String get settingsShowScheduleHint =>
      'U dní týdne ukáže kalendář tréninkových a volných dní.';

  @override
  String get settingsDataExport => 'Exportovat zálohu';

  @override
  String get settingsDataExportHint =>
      'Programy, cviky, tréninky, poznámky, nastavení a zdravotní data v jednom souboru.';

  @override
  String get settingsAutoBackup => 'Automatická záloha';

  @override
  String settingsAutoBackupOffHint(String store) {
    return 'Vypnuto. Po každém dokončeném cviku a tréninku aktualizuje jeden soubor zálohy ve složce, kterou vybereš. Neobsahuje zdravotní data, tep a tréninky z $store; ty má Exportovat zálohu.';
  }

  @override
  String settingsAutoBackupOnHint(String folder, String store) {
    return 'Zapnuto. Po každém dokončeném cviku a tréninku se aktualizuje soubor zálohy ve složce $folder. Neobsahuje zdravotní data, tep a tréninky z $store.';
  }

  @override
  String settingsAutoBackupLastSaved(String folder, String store, String when) {
    return 'Zapnuto. Po každém dokončeném cviku a tréninku se aktualizuje soubor zálohy ve složce $folder. Neobsahuje zdravotní data, tep a tréninky z $store. Naposledy $when.';
  }

  @override
  String settingsAutoBackupFolderLost(String folder) {
    return 'Složka $folder už není dostupná. Klepni a vyber ji znovu.';
  }

  @override
  String settingsAutoBackupFailed(String folder) {
    return 'Poslední záloha do složky $folder se neuložila. Klepni a zkus to znovu.';
  }

  @override
  String get settingsAutoBackupSomeFolder => 'tvoje složka';

  @override
  String get settingsAutoBackupNow => 'Zálohovat teď';

  @override
  String get settingsAutoBackupChangeFolder => 'Vybrat jinou složku';

  @override
  String get settingsAutoBackupTurnOff => 'Vypnout';

  @override
  String settingsAutoBackupTurnedOn(String folder) {
    return 'Zálohy se budou ukládat do složky $folder';
  }

  @override
  String settingsAutoBackupSaved(String folder) {
    return 'Záloha uložena do složky $folder';
  }

  @override
  String settingsAutoBackupNotSaved(String folder) {
    return 'Zálohu se nepodařilo uložit do složky $folder';
  }

  @override
  String get settingsAutoBackupNoFolder => 'Složku se nepodařilo otevřít';

  @override
  String get settingsAutoBackupTurnedOff => 'Automatická záloha vypnuta';

  @override
  String get settingsDataExportCsv => 'Exportovat CSV';

  @override
  String get settingsDataExportCsvHint =>
      'Tréninky, tělesná váha, míry a dny Wellness jako tabulkové soubory.';

  @override
  String get settingsDataExportCsvEmpty => 'Zatím není co exportovat';

  @override
  String get settingsDataImport => 'Importovat ze souboru';

  @override
  String get settingsDataImportHint =>
      'Záloha Sore Today nebo export ze staré aplikace SoreToday.';

  @override
  String get settingsDataDeleteHistory => 'Smazat historii tréninků';

  @override
  String get settingsDataDeleteHistoryHint =>
      'Odebere všechny tréninky a zapsané série.';

  @override
  String get settingsDataDeleteEverything => 'Smazat všechno';

  @override
  String get settingsDataDeleteEverythingHint =>
      'Odebere plány, tréninky, tělesnou váhu, míry a data Wellness. Nastavení zůstane.';

  @override
  String get settingsDataExportFailed => 'Data se nepodařilo exportovat';

  @override
  String get settingsDataImportNotRecognised =>
      'Tento soubor není záloha Sore Today ani export ze SoreToday';

  @override
  String get settingsDataImportNewer =>
      'Tato záloha je z novější verze aplikace. Aktualizuj aplikaci a zkus to znovu.';

  @override
  String get settingsDataImportDamaged =>
      'Tato záloha je poškozená a nejde přečíst. Nic se nezměnilo.';

  @override
  String get settingsDataImportFailed =>
      'Soubor se nepodařilo importovat. Nic se nezměnilo.';

  @override
  String get settingsDataImportDoneTitle => 'Import dokončen';

  @override
  String get settingsDataImportBackupBody =>
      'Záloha se přidala k tomu, co tu už je; co bylo na obou místech, teď odpovídá záloze.';

  @override
  String settingsDataImportLegacyBody(String program) {
    return 'Teď jedeš podle programu $program.';
  }

  @override
  String get settingsDataResultPrograms => 'Programy';

  @override
  String get settingsDataResultExercises => 'Cviky';

  @override
  String get settingsDataResultWorkouts => 'Tréninky';

  @override
  String get settingsDataResultSets => 'Série';

  @override
  String get settingsDataResultNotes => 'Poznámky';

  @override
  String get settingsDataResultSettings => 'Nastavení převzato';

  @override
  String settingsDataWarnings(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count věcí ke kontrole',
      many: '$count věcí ke kontrole',
      few: '$count věci ke kontrole',
      one: '1 věc ke kontrole',
    );
    return '$_temp0';
  }

  @override
  String get settingsDataDone => 'Hotovo';

  @override
  String get settingsDataHistoryDeleted => 'Historie tréninků smazána';

  @override
  String get settingsDataEverythingDeleted => 'Všechna data smazána';

  @override
  String get settingsDataDeleteFailed =>
      'Smazání se nepodařilo. Nic se nezměnilo.';

  @override
  String get settingsDataDeleteHistoryTitle => 'Smazat historii tréninků?';

  @override
  String get settingsDataDeleteHistoryBody =>
      'Všechny tréninky a zapsané série zmizí navždy. Programy, cviky, poznámky a nastavení zůstanou.';

  @override
  String get settingsDataDeleteEverythingTitle => 'Smazat všechno?';

  @override
  String get settingsDataDeleteEverythingBody =>
      'Programy, rutiny, cviky, tréninky, poznámky, posilovny, tělesná váha, míry, fotky pokroku a data Wellness zmizí navždy. Zůstane jen nastavení. Pokud je možná budeš chtít zpátky, nejdřív exportuj zálohu; fotky v ní nejsou.';

  @override
  String get settingsDataConfirmWord => 'SMAZAT';

  @override
  String settingsDataConfirmPrompt(String word) {
    return 'Pro potvrzení napiš $word';
  }

  @override
  String get settingsDataConfirmCancel => 'Zrušit';

  @override
  String get settingsDataConfirmDelete => 'Smazat navždy';

  @override
  String get settingsAccountTitle => 'Přihlášení a synchronizace';

  @override
  String get settingsAccountBody =>
      'Přihlas se, ať máš trénink v bezpečí a stejný na všech zařízeních. Bez účtu zůstává všechno v tomto telefonu.';

  @override
  String get settingsAccountApple => 'Přihlásit se přes Apple';

  @override
  String get settingsAccountGoogle => 'Přihlásit se přes Google';

  @override
  String get settingsAccountEmail => 'Přihlásit se e-mailem';

  @override
  String get accountTermsNote =>
      'Přihlášením souhlasíš s Podmínkami používání. Zásady ochrany soukromí říkají, co se uchovává a jak to smazat.';

  @override
  String accountTermsNoteOther(String name) {
    return 'Přihlášením souhlasíš s Podmínkami používání. $name provozuje někdo jiný, proto se tam zeptej, jak s tvými daty zachází.';
  }

  @override
  String get accountSignedIn => 'Přihlášeno';

  @override
  String get accountSyncNow => 'Synchronizovat teď';

  @override
  String get accountSyncing => 'Synchronizace…';

  @override
  String accountLastSynced(String time) {
    return 'Naposledy synchronizováno $time';
  }

  @override
  String get accountNeverSynced => 'Zatím nesynchronizováno';

  @override
  String get accountSyncOffline =>
      'Bez připojení. Změny čekají v tomto telefonu a odešlou se později.';

  @override
  String get accountSyncSignedOut =>
      'Přihlášení vypršelo. Přihlas se znovu, ať synchronizace pokračuje.';

  @override
  String get accountSyncServer =>
      'Server změny nepřijal. Zůstávají v tomto telefonu; zkus to později.';

  @override
  String get accountSignOut => 'Odhlásit se';

  @override
  String get accountSignOutTitle => 'Odhlásit se?';

  @override
  String get accountSignOutBody =>
      'Data zůstanou v tomto telefonu. Změny provedené po odhlášení se odešlou, až se znovu přihlásíš.';

  @override
  String get accountDelete => 'Smazat účet';

  @override
  String get accountDeleteTitle => 'Smazat účet?';

  @override
  String get accountDeleteBody =>
      'Tvůj účet a vše, co je s ním synchronizované, se navždy smaže ze serveru. Co je v tomto telefonu, tu zůstane.';

  @override
  String get accountDeleteDone => 'Účet smazán';

  @override
  String get accountSignInStaysTitle => 'Data jsou smazaná, přihlášení ne';

  @override
  String accountSignInStaysOurs(String email) {
    return 'Vše z tvého účtu je pryč. Přihlášení s tvou e-mailovou adresou se nepodařilo smazat. Napiš na $email a smažeme ho.';
  }

  @override
  String get accountSignInStaysOther =>
      'Vše z tvého účtu je pryč. Přihlášení s tvou e-mailovou adresou se nepodařilo smazat. Požádej o to toho, kdo tento server provozuje.';

  @override
  String get accountDeleteFailed =>
      'Účet se nepodařilo smazat. Zkus to znovu, až bude připojení.';

  @override
  String get accountEmailHint => 'E-mail';

  @override
  String get accountEmailSend => 'Poslat kód';

  @override
  String accountEmailSent(String email) {
    return 'Poslali jsme kód na $email. Zadej ho tady, nebo otevři odkaz z e-mailu v tomto telefonu.';
  }

  @override
  String get accountCodeHint => 'Kód z e-mailu';

  @override
  String get accountCodeVerify => 'Přihlásit se';

  @override
  String get accountSignInWrongCode =>
      'Tento kód nefungoval. Zkontroluj ho, nebo si vyžádej nový.';

  @override
  String get accountSignInOffline =>
      'Bez připojení. Zkus to znovu, až budeš online.';

  @override
  String get accountSignInFailed => 'Přihlášení se nepodařilo. Zkus to znovu.';

  @override
  String get accountSwitchTitle => 'V tomto telefonu jsou data jiného účtu';

  @override
  String get accountSwitchBody =>
      'Tréninky v tomto telefonu patří účtu, který tu byl přihlášený předtím, a s tímto se nesmíchají. Pokud si je chceš nechat, nejdřív je zálohuj a pak je nahraď daty tohoto účtu.';

  @override
  String get accountSwitchBackup => 'Nejdřív zálohovat';

  @override
  String get accountSwitchReplace => 'Nahradit tímto účtem';

  @override
  String get accountSwitchCancel => 'Zase se odhlásit';

  @override
  String get settingsAboutVersion => 'Verze';

  @override
  String settingsAboutVersionValue(String version, String build) {
    return '$version ($build)';
  }

  @override
  String get settingsAboutPrivacy => 'Ochrana soukromí';

  @override
  String get settingsAboutTerms => 'Podmínky používání';

  @override
  String get settingsAboutSupport => 'Podpora';

  @override
  String get settingsAboutHealth => 'Není to zdravotnický prostředek';

  @override
  String get settingsAboutHealthHint =>
      'Připravenost, regenerace a biologický věk jsou odhady. Než začneš trénovat, nebo když tě něco bolí, poraď se s lékařem.';

  @override
  String get settingsAboutLicences => 'Licence';

  @override
  String get settingsAboutLicencesHint =>
      'Open source software v této aplikaci.';

  @override
  String get mediaPlay => 'Přehrát animaci';

  @override
  String get mediaPause => 'Pozastavit animaci';

  @override
  String get mediaShow => 'Ukázat pohyb';

  @override
  String get mediaWrongPicture => 'Špatný obrázek?';

  @override
  String get mediaPictureChoose => 'Vyber správný cvik';

  @override
  String get mediaPictureNone => 'Nezobrazovat obrázek';

  @override
  String get tabToday => 'Dnes';

  @override
  String get tabWorkouts => 'Tréninky';

  @override
  String get quickEmpty => 'Prázdný';

  @override
  String get quickSmart => 'Chytrý';

  @override
  String get quickCardio => 'Kardio';

  @override
  String get quickEmptyCaption => 'Přidávej průběžně';

  @override
  String quickSmartCaption(String what, int minutes) {
    return '$what · $minutes min';
  }

  @override
  String get wkProgramTitle => 'Program';

  @override
  String get wkAllPrograms => 'Všechny programy';

  @override
  String planWeek(String unit, int week) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'Cyklus',
      'other': 'Týden',
    });
    return '$_temp0 $week';
  }

  @override
  String wkWeekOf(String unit, int week, int weeks) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'Cyklus',
      'other': 'Týden',
    });
    return '$_temp0 $week z $weeks';
  }

  @override
  String wkDaysAWeek(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dní v týdnu',
      many: '$count dní v týdnu',
      few: '$count dny v týdnu',
      one: '1 den v týdnu',
    );
    return '$_temp0';
  }

  @override
  String wkCycleDone(String unit) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'Průchod',
      'other': 'Cyklus',
    });
    return '$_temp0 hotov';
  }

  @override
  String get wkDayToday => 'Dnes';

  @override
  String get wkDayUpNext => 'Na řadě';

  @override
  String get wkOpenProgram => 'Otevřít program';

  @override
  String get wkNoProgramTitle => 'Trénuj podle programu';

  @override
  String get wkNoProgramBody =>
      'Program plánuje tvoje týdny: které dny, které cviky a jak těžce. Obrazovka Dnes ti pak ukáže každý den.';

  @override
  String get wkRoutinesTitle => 'Moje rutiny';

  @override
  String wkSeeAll(int count) {
    return 'Zobrazit vše ($count)';
  }

  @override
  String wkFolderLine(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Složka · $count rutin',
      many: 'Složka · $count rutin',
      few: 'Složka · $count rutiny',
      one: 'Složka · 1 rutina',
    );
    return '$_temp0';
  }

  @override
  String get wkNoRoutinesLine => 'Tvoje vlastní tréninky na kterýkoli den.';

  @override
  String get wkPlansTitle => 'Začni od plánu';

  @override
  String get wkReadyMade => 'Hotové plány';

  @override
  String get wkReadyMadeSub => 'Programy a rutiny, které si přidáš a upravíš';

  @override
  String get wkImport => 'Importovat';

  @override
  String get wkImportSub => 'Soubor plánu, program nebo tvoje historie';

  @override
  String get wkNewProgramSub => 'Vlastní týdny a dny, sestavené od nuly';

  @override
  String get wkImportPlanFile => 'Soubor plánu';

  @override
  String get wkImportPlanFileSub => 'Rutiny nebo program, které někdo sdílel';

  @override
  String get wkImportProgram => 'Program nebo export ze SoreToday';

  @override
  String get wkImportProgramSub =>
      'Soubor programu, nebo všechno ze staré aplikace';

  @override
  String get wkImportHistory => 'Historie z jiné aplikace';

  @override
  String get wkImportHistorySub => 'Hevy, Strong, FitNotes nebo Fitbod';

  @override
  String get wkSearch => 'Hledat';

  @override
  String get wkSearchHint => 'Rutiny a programy';

  @override
  String wkSearchNothing(String query) {
    return 'Dotazu „$query“ nic neodpovídá';
  }

  @override
  String get wkActiveProgram => 'Právě jedeš';

  @override
  String get progressEmptyTitle => 'Tady uvidíš svůj pokrok';

  @override
  String get progressEmptyBody =>
      'Grafy, rekordy, objem na svaly a regenerace se plní, jak trénuješ. Váhu a míry si můžeš nahoře zapsat kdykoli.';

  @override
  String get progressEmptyAction => 'Začít první trénink';

  @override
  String gymChipToday(String name) {
    return '$name · dnes';
  }

  @override
  String get gymTodayTitle => 'Kde dnes trénuješ?';

  @override
  String get gymTodayYours => 'Tvoje posilovny';

  @override
  String get gymTodayTravelling => 'Dnes na cestách';

  @override
  String gymUsualName(String name) {
    return '$name (obvykle)';
  }

  @override
  String gymMakeUsual(String name) {
    return 'Nastavit jako obvyklou posilovnu: $name';
  }

  @override
  String get gymTravelHotel => 'Hotelová posilovna';

  @override
  String get gymTravelOutdoors => 'Park nebo venku';

  @override
  String get gymTravelBodyweight => 'Bez vybavení';

  @override
  String smartTodayMinutes(int minutes) {
    return '~$minutes min';
  }

  @override
  String get smartTodaySetProfile => 'Nastav si cíl, ať trénink lépe sedne';

  @override
  String get smartTodayAdjust => 'Přizpůsobit';

  @override
  String get todayPickDay => 'Vybrat jiný den';

  @override
  String todayPickDayTitle(String unit, int week) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'Cyklus',
      'other': 'Týden',
    });
    return '$_temp0 $week: vyber den';
  }

  @override
  String todayPickDayOption(String day, String status) {
    return '$day · $status';
  }

  @override
  String get todayModeProgram => 'Program';

  @override
  String get todayModeRoutine => 'Rutina';

  @override
  String get todayModeSmart => 'Chytrý';

  @override
  String get todayNoProgramBody =>
      'Program ti plánuje týdny: které dny, které cviky a jak těžce. Vyber hotový, nebo místo toho trénuj podle svých rutin či chytrého tréninku.';

  @override
  String get todayEmptyWorkoutHint =>
      'Prázdný trénink začíná bez cviků: přidáváš je průběžně.';

  @override
  String get glanceStrength => 'Síla';

  @override
  String glanceOf(int done, int total) {
    return '$done z $total';
  }

  @override
  String glanceDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'dní',
      many: 'dní',
      few: 'dny',
      one: 'den',
    );
    return '$_temp0';
  }

  @override
  String get glanceMinutes => 'minut';

  @override
  String get glanceRecovery => 'Regenerace';

  @override
  String get glanceFresh => 'Odpočaté';

  @override
  String get glanceAllReady => 'všechny svaly připravené';

  @override
  String get glanceResting => 'ještě se regeneruje';

  @override
  String get tabProgress => 'Pokrok';

  @override
  String get tabProfile => 'Profil';

  @override
  String get workoutsHistory => 'Historie';

  @override
  String get exLinkLibrary => 'Propojit s cvikem z knihovny';

  @override
  String get exLinkedLibrary => 'Cvik z knihovny';

  @override
  String get exUnlinkLibrary => 'Rozpojit';

  @override
  String get exLinkPickLibrary => 'Vyber cvik z knihovny';

  @override
  String get exHistoryAllWorkouts => 'Všechny tréninky';

  @override
  String get exHistoryOutsidePrograms => 'Mimo program';

  @override
  String get exHistoryAllWeeks => 'Všechny týdny';

  @override
  String get exHistoryFilterTitle => 'Zobrazit tréninky';

  @override
  String get exHistoryWeekTitle => 'Týden';

  @override
  String exHistoryWeek(int week) {
    return 'Týden $week';
  }

  @override
  String get libMuscleNeck => 'Krk';

  @override
  String get libMuscleFrontDelts => 'Přední ramena';

  @override
  String get libMuscleObliques => 'Šikmé břišní';

  @override
  String get libMuscleSerratus => 'Pilovité svaly';

  @override
  String get libMuscleAbductors => 'Abduktory';

  @override
  String get libMuscleHipFlexors => 'Ohybače kyčle';

  @override
  String get libRegionChest => 'Hrudník';

  @override
  String get libRegionBack => 'Záda';

  @override
  String get libRegionShoulders => 'Ramena';

  @override
  String get libRegionArms => 'Paže';

  @override
  String get libRegionCore => 'Střed těla';

  @override
  String get libRegionLegs => 'Nohy';

  @override
  String get libRegionCardio => 'Kardio';

  @override
  String get libRegionOther => 'Ostatní';

  @override
  String get libEqBodyweight => 'Vlastní váha';

  @override
  String get libEqBarbell => 'Velká činka';

  @override
  String get libEqDumbbell => 'Jednoručky';

  @override
  String get libEqKettlebell => 'Kettlebell';

  @override
  String get libEqEzBar => 'EZ osa';

  @override
  String get libEqTrapBar => 'Trap bar';

  @override
  String get libEqCable => 'Kladka';

  @override
  String get libEqMachine => 'Stroj';

  @override
  String get libEqSmithMachine => 'Multipress';

  @override
  String get libEqSledMachine => 'Leg press / hack';

  @override
  String get libEqBand => 'Odporová guma';

  @override
  String get libEqPullUpBar => 'Hrazda';

  @override
  String get libEqDipStation => 'Bradla';

  @override
  String get libEqBench => 'Lavice';

  @override
  String get libEqAddedWeight => 'Přidaná váha';

  @override
  String get libEqStabilityBall => 'Gymnastický míč';

  @override
  String get libEqMedicineBall => 'Medicinbal';

  @override
  String get libEqBosu => 'Bosu';

  @override
  String get libEqFoamRoller => 'Pěnový válec';

  @override
  String get libEqAbWheel => 'Posilovací kolečko';

  @override
  String get libEqRope => 'Lano';

  @override
  String get libEqCardioMachine => 'Kardio stroj';

  @override
  String get libEqOther => 'Ostatní';

  @override
  String get libSourceAll => 'Vše';

  @override
  String get libSourceUsed => 'Použité';

  @override
  String get libSourceMine => 'Moje';

  @override
  String get libSourceLibrary => 'Knihovna';

  @override
  String get libFilterMuscle => 'Sval';

  @override
  String get libFilterEquipment => 'Vybavení';

  @override
  String get libFilterAllMuscles => 'Všechny svaly';

  @override
  String get libFilterAnyEquipment => 'Veškeré vybavení';

  @override
  String get libFilterClear => 'Vymazat';

  @override
  String get libNoMuscle => 'Žádný';

  @override
  String get libFieldSecondary => 'Zapojuje také';

  @override
  String get libChoose => 'Vybrat';

  @override
  String get libDone => 'Hotovo';

  @override
  String get libSteps => 'Jak na to';

  @override
  String get libNoVideo => 'Zatím bez videa';

  @override
  String get libAddVideo => 'Přidat odkaz na video';

  @override
  String get libVideoLink => 'Odkaz na video';

  @override
  String get libVideoSheetBody =>
      'Vlož odkaz na YouTube a cvik dostane náhled.';

  @override
  String get libVideoHint => 'https://youtu.be/…';

  @override
  String get libVideoRemove => 'Odebrat odkaz';

  @override
  String get libPickerTitle => 'Vybrat cvik';

  @override
  String get libPickerRecent => 'Nedávné';

  @override
  String get libPickerOther => 'Ostatní cviky';

  @override
  String get libPickerDetails => 'Detail cviku';

  @override
  String libShowResults(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Zobrazit $count cviků',
      many: 'Zobrazit $count cviků',
      few: 'Zobrazit $count cviky',
      one: 'Zobrazit 1 cvik',
      zero: 'Žádné cviky',
    );
    return '$_temp0';
  }

  @override
  String libFilterMuscleCount(int count) {
    return 'Svaly: $count';
  }

  @override
  String libFilterEquipmentCount(int count) {
    return 'Vybavení · $count';
  }

  @override
  String libStepCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count kroků',
      many: '$count kroků',
      few: '$count kroky',
      one: '1 krok',
    );
    return '$_temp0';
  }

  @override
  String libPickerCreate(String name) {
    return 'Vytvořit „$name“';
  }

  @override
  String get actionSave => 'Uložit';

  @override
  String get actionDelete => 'Smazat';

  @override
  String get statRecord => 'Osobní rekord';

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
      other: '$count opakování',
      many: '$count opakování',
      few: '$count opakování',
      one: '1 opakování',
    );
    return '$_temp0';
  }

  @override
  String statWorkouts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tréninků',
      many: '$count tréninků',
      few: '$count tréninky',
      one: '1 trénink',
    );
    return '$_temp0';
  }

  @override
  String get statToday => 'Dnes';

  @override
  String get statYesterday => 'Včera';

  @override
  String statDaysAgo(int days) {
    return 'před $days dny';
  }

  @override
  String statCycleWeek(int cycle, int week) {
    return 'Cyklus $cycle · Týden $week';
  }

  @override
  String get muscleChest => 'Hrudník';

  @override
  String get muscleBack => 'Záda';

  @override
  String get muscleLats => 'Široké svaly';

  @override
  String get muscleMidBack => 'Střed zad';

  @override
  String get muscleLowerBack => 'Spodní záda';

  @override
  String get muscleTraps => 'Trapézy';

  @override
  String get muscleShoulders => 'Ramena';

  @override
  String get muscleSideDelts => 'Boční ramena';

  @override
  String get muscleRearDelts => 'Zadní ramena';

  @override
  String get muscleBiceps => 'Biceps';

  @override
  String get muscleTriceps => 'Triceps';

  @override
  String get muscleForearms => 'Předloktí';

  @override
  String get muscleAbs => 'Břicho';

  @override
  String get muscleGlutes => 'Hýždě';

  @override
  String get muscleQuads => 'Přední stehna';

  @override
  String get muscleHamstrings => 'Zadní stehna';

  @override
  String get muscleAdductors => 'Adduktory';

  @override
  String get muscleCalves => 'Lýtka';

  @override
  String get muscleLegs => 'Nohy';

  @override
  String get muscleFullBody => 'Celé tělo';

  @override
  String get muscleCardio => 'Kardio';

  @override
  String get muscleWeakPoint => 'Slabina';

  @override
  String get muscleOther => 'Ostatní';

  @override
  String get exSearchHint => 'Hledat cviky';

  @override
  String get exFilterUsed => 'Použité mnou';

  @override
  String get exGroupAlphabet => 'A–Z';

  @override
  String get exGroupMuscle => 'Sval';

  @override
  String exCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count cviků',
      many: '$count cviků',
      few: '$count cviky',
      one: '1 cvik',
    );
    return '$_temp0';
  }

  @override
  String get exNeverDone => 'Zatím necvičené';

  @override
  String get exOwn => 'Vlastní';

  @override
  String get exArchived => 'Smazané';

  @override
  String get exAdd => 'Nový cvik';

  @override
  String get exEdit => 'Upravit cvik';

  @override
  String get exDelete => 'Smazat cvik';

  @override
  String get exFieldName => 'Název';

  @override
  String get exFieldNameHint => 'např. Upažování Y na kladce';

  @override
  String get exFieldMuscle => 'Svalová partie';

  @override
  String get exFieldPhoto => 'Fotka';

  @override
  String get exPhotoChange => 'Změnit';

  @override
  String get exPhotoRemove => 'Odebrat';

  @override
  String get exPhotoNotSaved =>
      'Cvik je uložený, ale bez fotky. Zkus fotku přidat znovu.';

  @override
  String get exPhotoShow => 'Zobrazit fotku';

  @override
  String get exPhotoPrivacy =>
      'Zůstává v tomto telefonu. Nesynchronizuje se ani se nedává do záloh a exportů této aplikace.';

  @override
  String get exFieldVideo => 'Odkaz na video';

  @override
  String get exFieldVideoHint => 'Odkaz na YouTube (nepovinné)';

  @override
  String get exFieldMeasure => 'Měří se podle';

  @override
  String get exMeasureWeight => 'Váha × opak.';

  @override
  String get exMeasureTime => 'Čas';

  @override
  String get exMeasureText => 'Text';

  @override
  String get exMeasureWeightHelp => 'Váha a opakování.';

  @override
  String get exMeasureTimeHelp => 'Sekundy místo opakování, např. plank.';

  @override
  String get exMeasureTextHelp => 'Slovo místo váhy, např. barva gumy.';

  @override
  String get exMeasureChoice => 'Seznam';

  @override
  String get exMeasureChoiceHelp =>
      'Zátěž každé série vybíráš z vlastního seznamu, např. barvy gum. Opakování zůstávají čísly.';

  @override
  String get choiceValues => 'Hodnoty v pořadí';

  @override
  String get choiceLaterIs => 'Níže v seznamu je to';

  @override
  String get choiceHarder => 'Těžší';

  @override
  String get choiceEasier => 'Lehčí';

  @override
  String get choiceAdd => 'Přidat hodnotu';

  @override
  String get choiceNewHint => 'Nová hodnota, např. Zelená';

  @override
  String get choiceLabelHint => 'Název';

  @override
  String choiceRemove(String label) {
    return 'Odebrat $label';
  }

  @override
  String choiceColour(String label) {
    return 'Barva: $label';
  }

  @override
  String get choiceNoColour => 'Bez barvy';

  @override
  String get choiceEmpty =>
      'Přidej v pořadí hodnoty, ze kterých budeš vybírat.';

  @override
  String get choiceUseSaved => 'Použít seznam';

  @override
  String get choiceSave => 'Uložit seznam';

  @override
  String get choiceSaveTitle => 'Uložit tento seznam';

  @override
  String get choiceSaveBody =>
      'Uložené seznamy jde použít v každém plánu. Každý plán má vlastní kopii.';

  @override
  String get choiceSaveName => 'Název seznamu';

  @override
  String choiceSaved(String name) {
    return 'Uloženo jako $name';
  }

  @override
  String get choiceBuiltIn => 'Vestavěné';

  @override
  String get choiceYourLists => 'Tvoje seznamy';

  @override
  String get choiceResistanceBands => 'Odporové gumy (barvy)';

  @override
  String get choiceAssistanceBands => 'Dopomocné gumy (barvy)';

  @override
  String choiceListSummary(int count, String direction) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count hodnot',
      many: '$count hodnot',
      few: '$count hodnoty',
      one: '1 hodnota',
    );
    return '$_temp0 · $direction';
  }

  @override
  String get choiceHarderDown => 'níže je těžší';

  @override
  String get choiceEasierDown => 'níže je lehčí';

  @override
  String choiceDeleteSaved(String name) {
    return 'Smazat $name';
  }

  @override
  String get choicePick => 'Vyber hodnotu';

  @override
  String get choiceNoList =>
      'Tento cvik ještě nemá seznam. Přidej hodnoty v plánu.';

  @override
  String get choiceClear => 'Vymazat';

  @override
  String choiceTip(int reps, String from, String value) {
    return 'Minule $reps opak. s $from: zkus $value';
  }

  @override
  String get choiceRecordHardest => 'Nejtěžší hodnota';

  @override
  String get choiceRecordMostReps => 'Nejvíc opakování podle hodnoty';

  @override
  String get choiceProgressHint =>
      'Nejtěžší hodnota z každého tréninku; výš znamená těžší.';

  @override
  String choiceRepsAt(int reps) {
    return '$reps opak.';
  }

  @override
  String get exNameRequired => 'Pojmenuj cvik';

  @override
  String get exVideoInvalid => 'Tohle nevypadá jako odkaz';

  @override
  String exDeleteTitle(String name) {
    return 'Smazat $name?';
  }

  @override
  String get exDeleteBody =>
      'Zmizí ze seznamu cviků. Tréninky, ve kterých byl, zůstanou, jak jsou.';

  @override
  String get exEmptyTitle => 'Zatím žádné cviky';

  @override
  String get exEmptyBody => 'Importuj program nebo přidej vlastní cvik.';

  @override
  String get exNoMatchTitle => 'Nic nenalezeno';

  @override
  String get exNoMatchBody => 'Zkus jiný název nebo zruš filtry.';

  @override
  String get exClearFilters => 'Zrušit filtry';

  @override
  String get exWatchVideo => 'Přehrát video';

  @override
  String get exOpenVideo => 'Otevřít video';

  @override
  String get exCoachNote => 'Z programu';

  @override
  String get exAlternatives => 'Alternativy';

  @override
  String get exNotes => 'Moje poznámky';

  @override
  String get exAddNote => 'Přidat poznámku';

  @override
  String get exEditNote => 'Upravit poznámku';

  @override
  String get exNoteHint => 'Výška sedačky, úchop, na co si dát pozor…';

  @override
  String get exNoNotes =>
      'Poznamenej si sem na příště nastavení stroje, úchop a pokyny.';

  @override
  String get exNoteEdited => 'upraveno';

  @override
  String get exDeleteNote => 'Smazat poznámku';

  @override
  String exShowAllNotes(int count) {
    return 'Zobrazit vše ($count)';
  }

  @override
  String get exShowLess => 'Zobrazit méně';

  @override
  String get exRecords => 'Rekordy';

  @override
  String get exRecordWeight => 'Nejvyšší váha';

  @override
  String get exRecordOneRm => 'Odhad 1RM';

  @override
  String get exRecordReps => 'Nejvíc opak.';

  @override
  String get exRecordVolume => 'Nejlepší objem';

  @override
  String get exProgress => 'Pokrok';

  @override
  String get exChartOneRm => 'Odhad 1RM';

  @override
  String get exChartTopSet => 'Nejtěžší série';

  @override
  String get exChartVolume => 'Objem';

  @override
  String get exChartNeedsData => 'Odcvič ho ještě jednou a uvidíš tu trend.';

  @override
  String get exChartNoData => 'Zatím žádné zapsané váhy.';

  @override
  String get exHistory => 'Historie';

  @override
  String get exNoHistoryTitle => 'Zatím netrénováno';

  @override
  String get exNoHistoryBody =>
      'Jakmile tento cvik zapíšeš, uvidíš tu každou sérii.';

  @override
  String get histViewWorkouts => 'Tréninky';

  @override
  String get histViewCalendar => 'Kalendář';

  @override
  String get histViewProgress => 'Pokrok';

  @override
  String get histThisWeek => 'Tento týden';

  @override
  String get histThisMonth => 'Tento měsíc';

  @override
  String get histTotal => 'Celkem';

  @override
  String histRecords(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count rekordů',
      many: '$count rekordů',
      few: '$count rekordy',
      one: '1 rekord',
    );
    return '$_temp0';
  }

  @override
  String get histUnfinished => 'Nedokončeno';

  @override
  String get histEmptyTitle => 'Zatím žádné tréninky';

  @override
  String get histEmptyBody =>
      'Uvidíš tu každý dokončený trénink se sériemi, rekordy a pokrokem v čase.';

  @override
  String get histEmptyImport => 'Importovat starší tréninky';

  @override
  String get histNoWorkoutThatDay => 'V tento den žádný trénink.';

  @override
  String get histPrevMonth => 'Předchozí měsíc';

  @override
  String get histNextMonth => 'Další měsíc';

  @override
  String get histTrainingDays => 'Tréninkové dny';

  @override
  String get histPerWeek => 'Dní v týdnu';

  @override
  String get histStreak => 'Týdny v řadě';

  @override
  String get histExercisesTrained => 'Cviky';

  @override
  String get histWeeklyVolume => 'Týdenní objem';

  @override
  String get histWeeklyVolumeSub => 'Váha × opakování, posledních 12 týdnů';

  @override
  String get histConsistency => 'Pravidelnost';

  @override
  String get histConsistencySub => 'Tréninkové dny v týdnu';

  @override
  String histDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dní',
      many: '$count dní',
      few: '$count dny',
      one: '1 den',
    );
    return '$_temp0';
  }

  @override
  String get histMuscleSets => 'Série na svalovou partii';

  @override
  String get histRangeThisWeek => 'Tento týden';

  @override
  String get histRangeLastWeek => 'Minulý týden';

  @override
  String get histRangeFourWeeks => '4 týdny';

  @override
  String get histMuscleFourWeeksSub => 'Týdenní průměr za poslední čtyři týdny';

  @override
  String get histMuscleNone => 'V tomto období žádné série.';

  @override
  String get actTitle => 'Aktivita';

  @override
  String get actWorkouts => 'Tréninky';

  @override
  String get actPerWeek => 'Týdně';

  @override
  String get actCurrentRun => 'Současná šňůra';

  @override
  String get actLongestRun => 'Nejdelší šňůra';

  @override
  String actWeeks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'týdnů v řadě',
      many: 'týdnů v řadě',
      few: 'týdny v řadě',
      one: 'týden v řadě',
    );
    return '$_temp0';
  }

  @override
  String get actYearEmpty => 'V tomto roce žádné tréninky.';

  @override
  String get actTapDay => 'Klepni na den v mapě a uvidíš jeho tréninky.';

  @override
  String actDaySets(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pracovních sérií',
      many: '$count pracovních sérií',
      few: '$count pracovní série',
      one: '1 pracovní série',
    );
    return '$_temp0';
  }

  @override
  String get actOlderYear => 'O rok zpět';

  @override
  String get actNewerYear => 'O rok dál';

  @override
  String get actLegendHint => 'Odstín podle pracovních sérií';

  @override
  String get actLegendFewer => 'Méně';

  @override
  String get actLegendMore => 'Více';

  @override
  String actCardYear(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tréninků letos',
      many: '$count tréninků letos',
      few: '$count tréninky letos',
      one: '1 trénink letos',
    );
    return '$_temp0';
  }

  @override
  String actCardRun(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count týdnů v řadě',
      many: '$count týdnů v řadě',
      few: '$count týdny v řadě',
      one: '1 týden v řadě',
      zero: 'Žádná šňůra týdnů',
    );
    return '$_temp0';
  }

  @override
  String get volTitle => 'Objem na svaly';

  @override
  String get volRangeCustom => 'Vlastní';

  @override
  String get volAveragePerWeek => 'týdenní průměr';

  @override
  String get volMuscles => 'Svaly';

  @override
  String get volSetsPerWeek => 'sérií týdně · proti předchozímu období';

  @override
  String get volRangeHint =>
      'Světlý pás značí 10–20 sérií týdně, kde končí mnoho cvičenců, když chtějí, aby sval rostl. Je to vodítko, ne verdikt: co ti sedí, záleží na tvém tréninku.';

  @override
  String get volNotTrained => 'V tomto období netrénováno';

  @override
  String get volHowTitle => 'Jak se počítají série';

  @override
  String get volHowBody =>
      'Pracovní série se počítá jako jedna série pro hlavní svaly cviku a jako půl série pro pomocné. Drop sety a další série, které navazují na předchozí, se počítají za půl; rozcvička se nepočítá. Série do selhání se počítá jako každá jiná.';

  @override
  String get volLegendUnit => 'sérií týdně';

  @override
  String volSourcesTotal(String sets) {
    return 'Série v tomto období: $sets';
  }

  @override
  String get volSourcesNone => 'V tomto období nic tento sval netrénovalo.';

  @override
  String get volSourcesExercises => 'Cviky';

  @override
  String get volSourcesWorkouts => 'Tréninky';

  @override
  String volSets(String sets) {
    return 'Série: $sets';
  }

  @override
  String get volCardNone => 'Tento týden zatím žádné série.';

  @override
  String volCardTop(String muscles) {
    return 'Tento týden: $muscles';
  }

  @override
  String get histDuration => 'Délka';

  @override
  String get histSetsLabel => 'Série';

  @override
  String get histVolume => 'Objem';

  @override
  String get histRecordsLabel => 'Rekordy';

  @override
  String get histEditWorkout => 'Upravit trénink';

  @override
  String get histDeleteWorkout => 'Smazat trénink';

  @override
  String get histDeleteTitle => 'Smazat tento trénink?';

  @override
  String histDeleteBody(int sets) {
    return 'Smažou se i všechny série v něm zapsané ($sets). Nejde to vrátit.';
  }

  @override
  String get histNotFound => 'Tento trénink už tu není.';

  @override
  String get histNoteThatDay => 'Poznámka z toho dne';

  @override
  String get histWorkoutDeleted => 'Trénink smazán';

  @override
  String get tabExercises => 'Cviky';

  @override
  String get effortRir => 'RIR';

  @override
  String get effortRpe => 'RPE';

  @override
  String rpeTarget(String rpe) {
    return 'RPE $rpe';
  }

  @override
  String get editRpeTooltip => 'Cílové úsilí (RPE)';

  @override
  String get editRpeNone => 'Bez RPE';

  @override
  String get editRpeNoneLong => 'Bez cíle RPE';

  @override
  String get editRpeFailure => 'RPE 10 · do selhání';

  @override
  String tipDeloadBannerRpe(String rpe) {
    return 'Deload · RPE nejvýš $rpe. Dnes lehčeji.';
  }

  @override
  String get genRpe => 'Cíle RPE';

  @override
  String get smartTitle => 'Chytrý trénink';

  @override
  String get smartTodayCard => 'Co mám dnes trénovat?';

  @override
  String get smartTodayCardBody =>
      'Trénink podle tvé posilovny, cíle a regenerace';

  @override
  String get smartChoice => 'Dnes';

  @override
  String get smartChoiceAuto => 'Doporučeno';

  @override
  String get smartChoiceMuscles => 'Vybrat svaly';

  @override
  String get smartMusclesTitle => 'Svaly k tréninku';

  @override
  String get smartMusclesDone => 'Hotovo';

  @override
  String get smartMusclesNone => 'Nic nevybráno';

  @override
  String smartMusclesMore(String names, int count) {
    return '$names +$count';
  }

  @override
  String smartWhyAuto(String day) {
    return 'Doporučeno: $day. Odpočaté svaly, kterým tento týden zbývá nejvíc';
  }

  @override
  String smartWhySplit(String day) {
    return 'Tvůj den: $day';
  }

  @override
  String get smartWhyMuscles => 'Svaly podle tvého výběru';

  @override
  String smartTargetShort(int percent, int sets, int target) {
    return '$percent % · série $sets/$target';
  }

  @override
  String get smartTargetLegend =>
      '% regenerace · pracovní série tento týden z týdenního cíle';

  @override
  String smartEstimate(int minutes, int available) {
    return 'asi $minutes z $available min';
  }

  @override
  String get smartSupersets =>
      'Cviky jsou spojené do supersérií, aby se vešly do času';

  @override
  String smartLoad(String weight, String unit) {
    return '$weight $unit';
  }

  @override
  String get smartLoadProgression => 'další krok';

  @override
  String get smartLoadMax => 'z tvé nejlepší série';

  @override
  String get smartLoadRelated => 'z podobného cviku';

  @override
  String get smartLoadStarter => 'poprvé, začni zlehka';

  @override
  String smartFirstNote(String weight) {
    return 'Poprvé: začni kolem $weight a najdi váhu, která ti nechá dvě opakování v rezervě.';
  }

  @override
  String get smartActions => 'Možnosti cviku';

  @override
  String smartSupersetTag(String group) {
    return 'Supersérie $group';
  }

  @override
  String get smartActionSets => 'Změnit série';

  @override
  String get smartActionUp => 'Posunout nahoru';

  @override
  String get smartActionDown => 'Posunout dolů';

  @override
  String get smartActionLess => 'Doporučovat méně';

  @override
  String get smartActionNever => 'Už nedoporučovat';

  @override
  String get smartSetsTitle => 'Pracovní série';

  @override
  String get smartAdd => 'Přidat cvik';

  @override
  String get smartSaveRoutine => 'Uložit jako rutinu';

  @override
  String get smartSaved => 'Uloženo do tvých rutin';

  @override
  String smartLessDone(String name) {
    return '$name se bude objevovat méně často';
  }

  @override
  String smartNeverDone(String name) {
    return '$name se už nebude doporučovat';
  }

  @override
  String get smartConditioning => 'Kondice';

  @override
  String smartConditioningLine(int minutes) {
    return '$minutes min kardia na závěr';
  }

  @override
  String get smartCardioWarmUp => 'Kardio na zahřátí';

  @override
  String smartCardioWarmUpLine(int minutes) {
    return '$minutes min zlehka před posilováním';
  }

  @override
  String get smartCardioZone2 => 'Blok v zóně 2';

  @override
  String smartCardioZone2Line(int minutes) {
    return '$minutes min zlehka v zóně 2 na závěr';
  }

  @override
  String get smartCardioAdd => 'Přidat kardio';

  @override
  String get smartCardioChoose => 'Kardio v tomto tréninku';

  @override
  String get smartCardioAuto => 'Doporučeno pro tvůj cíl';

  @override
  String get smartCardioAutoHint => 'Vybráno podle cíle a času, který máš';

  @override
  String get smartCardioWarmUpHint => 'Pár lehkých minut před prvním cvikem';

  @override
  String get smartCardioFinisherHint =>
      'Krátce a naplno po posilování; zlehka, když jsou nohy unavené';

  @override
  String get smartCardioZone2Hint =>
      '15 až 20 lehkých minut na vytrvalost a spalování tuku';

  @override
  String get smartCardioNone => 'Bez kardia';

  @override
  String get smartAdaptedTitle =>
      'Dnešní den programu přizpůsobený této posilovně';

  @override
  String smartAdaptedBody(String day, String program, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count cviků vyměněno',
      many: '$count cviků vyměněno',
      few: '$count cviky vyměněny',
      one: '1 cvik vyměněn',
    );
    return '$day z programu $program: stejné svaly i série, $_temp0 podle toho, co tato posilovna má.';
  }

  @override
  String smartAdaptedPaused(String day, String program) {
    return '$day z programu $program: program je pozastavený, takže se den trénuje jako samostatný trénink.';
  }

  @override
  String smartAdaptedSwap(String from, String to) {
    return '$from → $to';
  }

  @override
  String get smartAdaptedStart => 'Začít přizpůsobený den';

  @override
  String get smartProfileHint => 'Nastav cíl a zkušenosti pro lepší tréninky';

  @override
  String smartGoal(String goal) {
    return 'Cíl: $goal';
  }

  @override
  String smartWorkoutName(String title) {
    return 'Chytrý · $title';
  }

  @override
  String get profileTitle => 'Tréninkový profil';

  @override
  String get profileGoal => 'Cíl';

  @override
  String get profileGoalLoseFat => 'Spálit tuk';

  @override
  String get profileGoalGeneralFitness => 'Celková kondice';

  @override
  String get profileGoalBuildMuscle => 'Nabrat svaly';

  @override
  String get profileGoalGetStronger => 'Zesílit';

  @override
  String get profileLevel => 'Zkušenosti';

  @override
  String get profileLevelBeginner => 'Začátečník';

  @override
  String get profileLevelIntermediate => 'Mírně pokročilý';

  @override
  String get profileLevelAdvanced => 'Pokročilý';

  @override
  String get profileDays => 'Dní v týdnu';

  @override
  String get profileMinutes => 'Obvyklý trénink';

  @override
  String get profileSplit => 'Split';

  @override
  String get profileSplitAuto => 'Auto';

  @override
  String get profileSplitFullBody => 'Celé tělo';

  @override
  String get profileSplitUpperLower => 'Horní / dolní polovina';

  @override
  String get profileSplitPushPullLegs => 'Push / pull / nohy';

  @override
  String profileSplitAutoHint(String split, int days) {
    return 'Auto při $days dnech v týdnu volí $split';
  }

  @override
  String get profileRir => 'Cíle úsilí u pracovních sérií';

  @override
  String get profileRirHint =>
      'Pracovní série dostanou cíl RIR (nebo RPE). Rozcvička nikdy.';

  @override
  String get profileVariety => 'Obměna cviků';

  @override
  String get profileVarietyLow => 'Malá';

  @override
  String get profileVarietyMedium => 'Střední';

  @override
  String get profileVarietyHigh => 'Velká';

  @override
  String get profileVarietyHint =>
      'Malá drží tvoje obvyklé cviky; velká je mění trénink od tréninku';

  @override
  String get profileExercises => 'Preference cviků';

  @override
  String get profileExercisesEmpty =>
      'Označuj cviky v chytrém tréninku: oblíbené, méně často nebo nikdy.';

  @override
  String get profilePrefFavorite => 'Oblíbené';

  @override
  String get profilePrefLess => 'Méně často';

  @override
  String get profilePrefNever => 'Nikdy';

  @override
  String get profilePrefClear => 'Bez preference';

  @override
  String get profileSettingsGroup => 'Trénink';

  @override
  String profileSettingsSubtitle(String goal, int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days dní',
      many: '$days dní',
      few: '$days dny',
      one: '1 den',
    );
    return '$goal · $_temp0 v týdnu';
  }

  @override
  String get settingsDistanceUnit => 'Jednotka vzdálenosti';

  @override
  String get settingsDistanceKm => 'Kilometry (km)';

  @override
  String get settingsDistanceMi => 'Míle (mi)';

  @override
  String get settingsWeightStep => 'Krok navrhované váhy';

  @override
  String get settingsWeightStepUsual => 'Automaticky';

  @override
  String get settingsWeightStepHint =>
      'Navrhované váhy (rozcvička, progrese, chytré tréninky, hodinky) se zaokrouhlují na tento krok, takže s krokem 1 kg nikdy neuvidíš 17,5 kg. Automaticky použije váhy tvé posilovny, jinak tvoje kotouče, jinak 2,5 kg (5 lb). Váhy ze seznamu posilovny mají stejně přednost. Vždy můžeš zadat libovolnou váhu a tvoje záznamy se nikdy nezmění.';

  @override
  String get settingsDistanceHint =>
      'Vzdálenosti se vždy ukládají v metrech. Dokud jednotku nevybereš, řídí se jednotkou váhy.';

  @override
  String get settingsTrackEffort => 'Sledovat úsilí (RIR/RPE)';

  @override
  String get settingsTrackEffortOn =>
      'Pracovní série se ptají na opakování v rezervě tam, kde má plán cíl.';

  @override
  String get settingsTrackEffortOff =>
      'Žádný sloupec úsilí, cíle ani otázky, tady ani na hodinkách. Pokrok se řídí opakováními a váhou. Dříve zapsané úsilí zůstává uložené.';

  @override
  String get planEffortLabel => 'Sledování úsilí (RIR/RPE)';

  @override
  String get planEffortSetting => 'Jako v Nastavení';

  @override
  String get planEffortOn => 'Zap.';

  @override
  String get planEffortOff => 'Vyp.';

  @override
  String get planEffortSettingOnHelp =>
      'Podle Nastavení, kde je sledování úsilí zapnuté.';

  @override
  String get planEffortSettingOffHelp =>
      'Podle Nastavení, kde je sledování úsilí vypnuté.';

  @override
  String get planEffortOnHelp =>
      'Pracovní série tu úsilí ukazují a ptají se na něj bez ohledu na Nastavení.';

  @override
  String get planEffortOffHelp =>
      'Žádné cíle ani otázky na úsilí; pokrok se řídí opakováními a váhou. Už nastavené cíle zůstanou uložené.';

  @override
  String get settingsEffortScale => 'Stupnice úsilí';

  @override
  String get settingsEffortRir => 'RIR';

  @override
  String get settingsEffortRpe => 'RPE';

  @override
  String get settingsEffortHint =>
      'RIR počítá opakování v rezervě, RPE hodnotí úsilí na stupnici do 10: RPE je 10 minus RIR, takže RIR 2 je RPE 8. Přepnutí mění jen zobrazení a zadávání úsilí, nikdy tvoje záznamy.';

  @override
  String get columnTime => 'Čas';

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
  String get stopwatchStart => 'Spustit stopky';

  @override
  String get stopwatchStop => 'Zastavit stopky';

  @override
  String get inputCardio => 'Kardio';

  @override
  String get inputDistance => 'Čas + vzdálenost';

  @override
  String get exMeasureDistance => 'Čas a vzdálenost';

  @override
  String get exMeasureDistanceHelp =>
      'Kardio jako běh, kolo nebo veslování; tempo a rychlost se spočítají samy.';

  @override
  String get editCardioTimeHint => 'Čas, např. 20:00';

  @override
  String editDistanceHint(String unit) {
    return 'Vzdálenost ($unit)';
  }

  @override
  String get exRecordDistance => 'Nejdál';

  @override
  String get exRecordDuration => 'Nejdelší čas';

  @override
  String get exRecordPace => 'Nejlepší tempo';

  @override
  String get exChartDistance => 'Vzdálenost';

  @override
  String get exChartDuration => 'Čas';

  @override
  String get exChartPace => 'Tempo';

  @override
  String get exChartNoCardio => 'Zatím žádný čas ani vzdálenost.';

  @override
  String get summaryDistance => 'Vzdálenost';

  @override
  String get summaryCardioTime => 'Čas kardia';

  @override
  String get histDistance => 'Vzdálenost';

  @override
  String get webToolsTitle => 'MCP a API';

  @override
  String get webToolsSubtitle =>
      'Připojit asistenta nebo vytvořit klíč API, na webu';

  @override
  String get webToolsFailed =>
      'Webová stránka se neotevřela. Zkus to znovu, až budeš online.';

  @override
  String get cardioTitle => 'Kardio';

  @override
  String get cardioTodayTitle => 'Dnešní kardio';

  @override
  String get cardioWeekTitle => 'Tento týden';

  @override
  String get cardioProgressTitle => 'Pokrok v kardiu';

  @override
  String get cardioStartSession => 'Začít lekci';

  @override
  String get cardioOptional => 'Nepovinné';

  @override
  String get cardioSettingsTitle => 'Nastavení kardia';

  @override
  String get cardioSettingsOpen => 'Nastavení kardia';

  @override
  String cardioSessionTitle(String type, String modality) {
    return '$type · $modality';
  }

  @override
  String cardioMinutes(int minutes) {
    return '$minutes min';
  }

  @override
  String get cardioModRun => 'Běh venku';

  @override
  String get cardioModTreadmill => 'Běžecký pás';

  @override
  String get cardioModRowing => 'Veslařský trenažér';

  @override
  String get cardioModBike => 'Rotoped';

  @override
  String get cardioModAirBike => 'Air bike';

  @override
  String get cardioModElliptical => 'Eliptical';

  @override
  String get cardioModStairs => 'Schody';

  @override
  String get cardioModSkiErg => 'Ski erg';

  @override
  String get cardioModJumpRope => 'Švihadlo';

  @override
  String get cardioModWalk => 'Chůze';

  @override
  String get cardioTypeEasy => 'Zlehka';

  @override
  String get cardioTypeLong => 'Dlouhé';

  @override
  String get cardioTypeTempo => 'Tempo';

  @override
  String get cardioTypeIntervals => 'Intervaly';

  @override
  String get cardioTypeHills => 'Kopce';

  @override
  String get cardioTypeHiit => 'HIIT';

  @override
  String get cardioTypeRecoveryWalk => 'Regenerační chůze';

  @override
  String get cardioTypeRunWalk => 'Běh/chůze';

  @override
  String get cardioSegWarmup => 'Rozcvička';

  @override
  String get cardioSegSteady => 'Rovnoměrně';

  @override
  String get cardioSegWork => 'Práce';

  @override
  String get cardioSegRecovery => 'Pauza';

  @override
  String get cardioSegCooldown => 'Zklidnění';

  @override
  String get cardioSegRun => 'Běh';

  @override
  String get cardioSegWalk => 'Chůze';

  @override
  String cardioEffort(int effort) {
    return 'Úsilí $effort/10';
  }

  @override
  String cardioZone(int zone) {
    return 'Zóna $zone';
  }

  @override
  String cardioIncline(String incline) {
    return 'sklon $incline %';
  }

  @override
  String cardioRepeats(int count, String what) {
    return '$count × $what';
  }

  @override
  String get cardioWhyHard => 'Tento týden je na řadě těžká lekce.';

  @override
  String get cardioWhyEasy => 'Lehká aerobní práce ti buduje základ.';

  @override
  String get cardioWhyLegs =>
      'Nohy máš ještě unavené z posilování, takže dnes zlehka a šetrně k nim.';

  @override
  String get cardioWhyBeforeKey =>
      'Blíží se důležitá aktivita, takže dnes zlehka a šetrně k nohám.';

  @override
  String get cardioWhyPlanned => 'Máš to dnes v plánu.';

  @override
  String get cardioWhyAfterHard => 'Včerejšek byl těžký, takže dnes zlehka.';

  @override
  String get cardioWhyWeekDone =>
      'Kardio na tento týden je hotové. Tohle je navíc.';

  @override
  String get cardioWhyRunWalk => 'Další krok tvého plánu běh/chůze.';

  @override
  String get cardioPacesOwn => 'Tempa podle tvých nedávných výsledků';

  @override
  String get cardioPacesDefault => 'Tempa pro začátečníky, dokud nezapíšeš běh';

  @override
  String get cardioByEffort =>
      'Řiď se úsilím: zapiš lekci se vzdáleností a dostaneš tempa';

  @override
  String cardioWeekSessions(int done, int total) {
    return 'Lekce: $done z $total';
  }

  @override
  String cardioWeekMinutes(int done, int total) {
    return '$done z $total min';
  }

  @override
  String cardioWeekStreak(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Před tím $count týdnů v řadě',
      many: 'Před tím $count týdnů v řadě',
      few: 'Před tím $count týdny v řadě',
      one: 'Před tím 1 týden v řadě',
      zero: 'První týden',
    );
    return '$_temp0';
  }

  @override
  String get cardioMixHard => 'Těžce';

  @override
  String get cardioMixEasy => 'Zlehka';

  @override
  String get cardioTrainOn => 'Trénovat na';

  @override
  String get cardioSuggested => 'Doporučeno';

  @override
  String get cardioGoal => 'Cíl';

  @override
  String get cardioGoalLoseFat => 'Spálit tuk';

  @override
  String get cardioGoalFitness => 'Celková kondice';

  @override
  String get cardioGoalMuscle => 'Nabrat svaly';

  @override
  String get cardioGoalStrength => 'Zesílit';

  @override
  String get cardioFocus => 'Běhání';

  @override
  String get cardioFocusKeepFit => 'Udržet kondici';

  @override
  String get cardioFocusBeginner => 'Začít běhat';

  @override
  String get cardioFocus5k => '5 km';

  @override
  String get cardioFocus10k => '10 km';

  @override
  String get cardioFavouriteAny => 'Libovolná';

  @override
  String get cardioActivitiesIDo => 'Aktivity, které dělám';

  @override
  String get cardioActivitiesIDoLine =>
      'Navrhují a plánují se jen tyto. Každou jinou můžeš pořád začít ručně.';

  @override
  String get cardioActivitiesAll => 'Vše';

  @override
  String cardioActivitiesAllBut(String name) {
    return 'Vše kromě: $name';
  }

  @override
  String cardioActivitiesCount(int done, int all) {
    return '$done z $all';
  }

  @override
  String get cardioSettingsRowAll => 'Všechny aktivity';

  @override
  String cardioSettingsRowCount(int done, int all) {
    return 'Aktivity: $done z $all';
  }

  @override
  String get cardioSave => 'Uložit';

  @override
  String cardioSegmentOf(int index, int total) {
    return 'Úsek $index z $total';
  }

  @override
  String cardioNextSegment(String what) {
    return 'Další: $what';
  }

  @override
  String get cardioLastSegment => 'Poslední úsek';

  @override
  String get cardioTimerStart => 'Začít';

  @override
  String get cardioTimerPause => 'Pozastavit';

  @override
  String get cardioTimerResume => 'Pokračovat';

  @override
  String get cardioTimerNext => 'Další';

  @override
  String get cardioTimerDone => 'Všechny úseky hotové';

  @override
  String cardioTimerLeft(String time) {
    return 'zbývá $time';
  }

  @override
  String cardioTimerGo(String distance) {
    return 'Zvládni $distance';
  }

  @override
  String get cardioDetails => 'Detaily';

  @override
  String get cardioDetailsTitle => 'Detaily kardia';

  @override
  String get cardioDetailsFor => 'Pro';

  @override
  String get cardioWholeSession => 'Celá lekce';

  @override
  String cardioSegmentNumber(int index) {
    return 'Úsek $index';
  }

  @override
  String get cardioInclineField => 'Sklon %';

  @override
  String get cardioLevelField => 'Úroveň';

  @override
  String get cardioCadenceField => 'Kadence';

  @override
  String get cardioStrokeRateField => 'Tempo záběrů';

  @override
  String get cardioHeartRateField => 'Prům. tep';

  @override
  String get cardioCaloriesField => 'Kalorie';

  @override
  String get cardioDetailsSaved => 'Detaily uloženy';

  @override
  String get cardioStatsTime => 'Čas za týden';

  @override
  String get cardioStatsDistance => 'Vzdálenost za týden';

  @override
  String get cardioStatsPace => 'Tempo';

  @override
  String get cardioStatsBest => 'Nejlepší výkony';

  @override
  String get cardioStatsLongest => 'Nejdelší';

  @override
  String get cardioStatsFarthest => 'Nejdál';

  @override
  String get cardioStatsByModality => 'Podle druhu';

  @override
  String cardioStatsSessions(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count lekcí',
      many: '$count lekcí',
      few: '$count lekce',
      one: '1 lekce',
    );
    return '$_temp0';
  }

  @override
  String get cardioNoHistory => 'Zatím žádné kardio';

  @override
  String get cardioNoHistoryBody =>
      'Odcvič dnešní lekci a uvidíš tu svůj pokrok.';

  @override
  String cardioHistoryCardLine(int minutes) {
    return '$minutes min kardia tento týden';
  }

  @override
  String get cardioHistoryCardNone => 'Tento týden zatím žádné kardio';

  @override
  String cardioDistanceLabel(String distance) {
    return '$distance';
  }

  @override
  String get cardioHalfMarathon => 'Půlmaraton';

  @override
  String get cardioStartFailed => 'Lekci se nepodařilo začít';

  @override
  String get cardioModSwim => 'Plavání';

  @override
  String get cardioModCycle => 'Kolo venku';

  @override
  String get cardioModHike => 'Túra';

  @override
  String get cardioModOther => 'Jiná aktivita';

  @override
  String get cardioPacesDefaultSwim =>
      'Tempa pro začátečníky, dokud nezapíšeš plavání';

  @override
  String get cardioElevationField => 'Převýšení (m)';

  @override
  String get cardioPoolField => 'Délka bazénu (m)';

  @override
  String get cardioLapsField => 'Bazény';

  @override
  String get cardioStrokeField => 'Styl';

  @override
  String get cardioEffortField => 'Úsilí (1–10)';

  @override
  String get cardioStrokeFreestyle => 'Kraul';

  @override
  String get cardioStrokeBreaststroke => 'Prsa';

  @override
  String get cardioStrokeBackstroke => 'Znak';

  @override
  String get cardioStrokeButterfly => 'Motýlek';

  @override
  String get cardioStrokeMixed => 'Smíšený';

  @override
  String get cardioLogSession => 'Zapsat lekci';

  @override
  String get cardioLogTitle => 'Zapsat lekci';

  @override
  String get cardioLogActivity => 'Aktivita';

  @override
  String get cardioLogName => 'Co to bylo za aktivitu?';

  @override
  String get cardioLogNameHint => 'Fotbal, tenis, jóga, lezení…';

  @override
  String get cardioLogTime => 'Čas (minuty, nebo 1:05:00)';

  @override
  String cardioLogDistance(String unit) {
    return 'Vzdálenost ($unit)';
  }

  @override
  String get cardioLogToday => 'Dnes';

  @override
  String get cardioLogYesterday => 'Včera';

  @override
  String get cardioLogMissing => 'Zadej, jak dlouho to trvalo.';

  @override
  String get cardioLogNameMissing => 'Pojmenuj aktivitu.';

  @override
  String cardioLogSaved(String name) {
    return 'Zapsáno: $name';
  }

  @override
  String get cardioLogFailed => 'Lekci se nepodařilo zapsat. Zkus to znovu.';

  @override
  String get tipDeloadBannerPlain => 'Deload · dnes lehčeji.';

  @override
  String tipIntroBanner(String rir) {
    return 'Úvodní týden · RIR $rir nebo víc. Drž se daleko od selhání.';
  }

  @override
  String tipIntroBannerRpe(String rpe) {
    return 'Úvodní týden · RPE nejvýš $rpe. Drž se daleko od selhání.';
  }

  @override
  String get tipIntroBannerPlain => 'Úvodní týden · drž se daleko od selhání.';

  @override
  String get tipIntro => 'úvodní týden, bez přidávání';

  @override
  String rirAtLeast(String rir) {
    return 'RIR $rir+';
  }

  @override
  String rpeAtMost(String rpe) {
    return 'RPE ≤$rpe';
  }

  @override
  String get weekKindTitle => 'Typ týdne';

  @override
  String get weekKindNormal => 'Běžný';

  @override
  String get weekKindIntro => 'Úvodní';

  @override
  String get weekKindDeload => 'Deload';

  @override
  String get weekKindNormalHelp =>
      'Trénuj podle cílů úsilí v plánu. Pokrok se sleduje.';

  @override
  String get weekKindIntroHelp =>
      'Lehký první týden. Zůstaň dost pod cílovým úsilím; nic se nepočítá jako neúspěch a váhy nerostou.';

  @override
  String get weekKindDeloadHelp =>
      'Lehčí týden na regeneraci. Váhy klesnou; nic se nepočítá jako neúspěch ani krok zpět.';

  @override
  String get weekKindLooksLighter =>
      'Cíle tohoto týdne jsou lehčí než předchozí týden. Je to deload?';

  @override
  String weekKindThisWeek(String unit) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'cyklus',
      'other': 'týden',
    });
    return 'Tento $_temp0';
  }

  @override
  String get historyIntroWeekNote =>
      'Odcvičeno v úvodním týdnu: do pokroku se nepočítá.';

  @override
  String get historyDeloadWeekNote =>
      'Odcvičeno v deloadovém týdnu: do pokroku se nepočítá.';

  @override
  String weeklyProgressEasy(String kind) {
    return 'Týden: $kind';
  }

  @override
  String get editLoggedSet => 'Upravit sérii';

  @override
  String get gpsTrack => 'Sledovat přes GPS';

  @override
  String get gpsTrackWhy =>
      'Měří vzdálenost a kreslí trasu. Poloha se čte jen během záznamu této lekce a trasa zůstává v tomto telefonu.';

  @override
  String get gpsAskFailed => 'Sledování přes GPS potřebuje přístup k poloze.';

  @override
  String get gpsDenied =>
      'Přístup k poloze je pro Sore Today vypnutý. Povol ho v Nastavení, nebo vzdálenost zapiš ručně.';

  @override
  String get gpsReduced =>
      'Přesná poloha je vypnutá, takže by trasa byla hodně mimo. Zapni ji v Nastavení, nebo vzdálenost zapiš ručně.';

  @override
  String get gpsServicesOff =>
      'Polohové služby jsou v tomto telefonu vypnuté. Zapni je v Nastavení, nebo vzdálenost zapiš ručně.';

  @override
  String get gpsNoBackground =>
      'Tento telefon nezaznamená trasu se zamčeným displejem. Nech Sore Today otevřené, nebo vzdálenost zapiš ručně.';

  @override
  String get gpsLost =>
      'GPS se zastavilo: přístup k poloze byl vypnut. Zbytek zapiš ručně.';

  @override
  String get gpsOpenSettings => 'Otevřít Nastavení';

  @override
  String get gpsByHand => 'Zapsat ručně';

  @override
  String get gpsAutoPause => 'Automaticky pozastavit, když stojíš';

  @override
  String get gpsAutoPaused => 'Automaticky pozastaveno';

  @override
  String get gpsWaiting => 'Čeká se na GPS…';

  @override
  String get gpsWeak => 'Slabý signál GPS';

  @override
  String get gpsOk => 'GPS';

  @override
  String get gpsDistance => 'Vzdálenost';

  @override
  String get gpsMovingTime => 'Čas v pohybu';

  @override
  String get gpsPace => 'Tempo';

  @override
  String get gpsAvgPace => 'Prům. tempo';

  @override
  String get gpsSpeed => 'Rychlost';

  @override
  String get gpsAvgSpeed => 'Prům. rychlost';

  @override
  String get gpsClimb => 'Převýšení';

  @override
  String gpsMeters(int meters) {
    return '$meters m';
  }

  @override
  String gpsToGo(String distance) {
    return 'zbývá $distance';
  }

  @override
  String get gpsNotificationTitle => 'Zaznamenává se trasa';

  @override
  String get gpsNotificationText => 'Sore Today používá pro tvou aktivitu GPS.';

  @override
  String get gpsRoute => 'Trasa';

  @override
  String get gpsSplits => 'Mezičasy';

  @override
  String gpsSplitKm(int number) {
    return 'Km $number';
  }

  @override
  String gpsSplitMile(int number) {
    return 'Míle $number';
  }

  @override
  String get gpsRoutesTitle => 'Trasy GPS';

  @override
  String gpsRoutesHint(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tras v tomto telefonu',
      many: '$count tras v tomto telefonu',
      few: '$count trasy v tomto telefonu',
      one: '1 trasa v tomto telefonu',
      zero: 'V tomto telefonu nejsou žádné trasy',
    );
    return '$_temp0. Synchronizuje se jen vzdálenost, čas, převýšení a mezičasy.';
  }

  @override
  String get gpsDeleteRoutes => 'Smazat všechny trasy';

  @override
  String get gpsDeleteRoutesBody =>
      'Mapy tvých aktivit se z tohoto telefonu navždy smažou. Vzdálenost, čas, převýšení a mezičasy zůstanou v historii.';

  @override
  String get gpsRoutesInBackup => 'Zahrnout trasy do záloh';

  @override
  String get gpsRoutesInBackupHint =>
      'Vypnuto: záloha obsahuje vzdálenost, čas, převýšení a mezičasy, ne místa.';

  @override
  String get heartRateTitle => 'Tep';

  @override
  String get heartZonesTitle => 'Tepové zóny';

  @override
  String get heartZonesAutomatic => 'Automaticky';

  @override
  String get heartZonesManual => 'Vlastní';

  @override
  String get heartZonesUnknown => 'Zatím neznámé';

  @override
  String get heartZonesUnknownHint =>
      'Připoj Apple Health kvůli klidovému tepu a přidej rok narození nebo maximální tep.';

  @override
  String heartZonesZone2(String range) {
    return 'Zóna 2: $range';
  }

  @override
  String heartZoneName(int zone) {
    return 'Zóna $zone';
  }

  @override
  String get heartZonesFrom => 'Spočítáno z';

  @override
  String get heartZonesBirthYear => 'Rok narození';

  @override
  String get heartZonesMax => 'Maximální tep';

  @override
  String get heartZonesMaxHint => 'Prázdné: odhad podle věku.';

  @override
  String get heartZonesOwn => 'Vlastní zóny';

  @override
  String get heartZonesOwnHint =>
      'Nejnižší tep zón 2 až 5, např. 133,146,159,172. Prázdné: automaticky.';

  @override
  String get heartZoneAlerts => 'Upozornění na zóny na Apple Watch';

  @override
  String get heartZoneAlertsHint =>
      'Klepnutí na zápěstí po 20 sekundách mimo cílovou zónu úseku.';

  @override
  String get devicesTitle => 'Zařízení';

  @override
  String get devicesSignalLive => 'Zařízení: živě';

  @override
  String get devicesSignalTrouble => 'Zařízení: neodpovídají';

  @override
  String get devicesSignalOff => 'Zařízení: nepřipojeno';

  @override
  String get devicesWatch => 'Apple Watch';

  @override
  String get devicesWatchUses => 'Tvoje série a časovač pauzy';

  @override
  String get devicesWatchUsesHeart => 'Tvoje série, časovač pauzy a tep';

  @override
  String get devicesStrapUses => 'Tep';

  @override
  String get devicesStrapUsesWatch => 'Tep, i na hodinkách';

  @override
  String get devicesLive => 'Živě';

  @override
  String get devicesNotResponding => 'Neodpovídá';

  @override
  String get devicesNotRespondingHint =>
      'Aplikace na hodinkách je zavřená, nebo jsou hodinky mimo dosah či sundané. Co na nich zapíšeš, dorazí po obnovení spojení.';

  @override
  String get devicesNotOpen => 'Není otevřená';

  @override
  String get devicesNotOpenHint =>
      'Otevři aplikaci na hodinkách a sleduj trénink tam.';

  @override
  String get devicesConnecting => 'Připojování…';

  @override
  String get devicesNoHeartRate => 'Žádný tep';

  @override
  String get devicesNoHeartRateHint =>
      'Připojeno, ale nepřichází žádný tep. Navlhči elektrody a zkontroluj, že pás dobře sedí.';

  @override
  String get devicesLost => 'Spojení ztraceno';

  @override
  String get devicesLostHint =>
      'Připojí se samo. Nech si pás na sobě a telefon poblízku.';

  @override
  String devicesBpm(int bpm) {
    return '$bpm tepů/min';
  }

  @override
  String devicesBattery(int percent) {
    return 'Baterie $percent %';
  }

  @override
  String get devicesOpenOnWatch => 'Otevřít na hodinkách';

  @override
  String get devicesOpenAsked => 'Hodinky dostaly žádost o otevření tréninku.';

  @override
  String get devicesOpenFailed => 'Hodinky nejsou dostupné.';

  @override
  String get devicesStrapSettings => 'Nastavení tepu';

  @override
  String get watchLiveTitle => 'Živě z Apple Watch';

  @override
  String get watchLiveWaiting => 'Čeká se na Apple Watch…';

  @override
  String get watchLivePause => 'Pozastavit';

  @override
  String get watchLiveResume => 'Pokračovat';

  @override
  String get watchLiveNext => 'Další úsek';

  @override
  String get watchLiveEnd => 'Ukončit';

  @override
  String watchLiveZone(int zone) {
    return 'ZÓNA $zone';
  }

  @override
  String watchLiveLeft(String amount) {
    return 'zbývá $amount';
  }

  @override
  String watchLiveOf(int segment, int segments) {
    return '$segment z $segments';
  }

  @override
  String get watchLivePaused => 'Pozastaveno';

  @override
  String get watchLiveEstimate => 'odh.';

  @override
  String get cardioStatsZones => 'Čas v tepových zónách';

  @override
  String cardioStatsOnTarget(int percent) {
    return '$percent % plánovaného času v zónách podle cíle';
  }

  @override
  String get heartRateSourceTitle => 'Zdroj tepu';

  @override
  String get heartRateSourceAutomatic => 'Automaticky';

  @override
  String get heartRateSourceWatch => 'Apple Watch';

  @override
  String get heartRateSourceStrap => 'Hrudní pás Bluetooth';

  @override
  String get heartRateSourceNone => 'Žádný';

  @override
  String heartRateUsingStrap(String strap) {
    return 'Používá se $strap; bez pásu Apple Watch';
  }

  @override
  String get heartRateUsingWatch =>
      'Používá se Apple Watch; pás spárovaný tady má přednost';

  @override
  String get heartRateUsingWatchOnly => 'Jen Apple Watch, i s nasazeným pásem';

  @override
  String heartRateUsingStrapOnly(String strap) {
    return 'Jen $strap; bez něj žádný tep';
  }

  @override
  String get heartRateNoStrap => 'Spáruj pás níže';

  @override
  String get heartRateUsingNone => 'Během tréninku bez tepu';

  @override
  String get strapTitle => 'Hrudní pás Bluetooth';

  @override
  String get strapForget => 'Zapomenout';

  @override
  String get strapFind => 'Najít pás';

  @override
  String get strapFindHint =>
      'Polar, Garmin, Wahoo nebo jakýkoli standardní hrudní pás';

  @override
  String get strapConnected => 'Připojeno';

  @override
  String get strapConnecting => 'Připojování…';

  @override
  String get strapDisconnected => 'Nepřipojeno';

  @override
  String get strapNotUsed => 'Nepoužívá se';

  @override
  String get strapScanFailed =>
      'Bluetooth je vypnutý nebo pro Sore Today nepovolený';

  @override
  String get strapSearching => 'Hledá se… nasaď si pás, aby se probudil';

  @override
  String get strapTapToPair => 'Klepnutím na svůj pás ho spáruješ';

  @override
  String strapSignal(int bars) {
    return 'Signál $bars/4';
  }

  @override
  String get watchConflictTitle => 'Trénink z Apple Watch';

  @override
  String watchConflictBody(String name) {
    return 'Hodinky začaly trénink $name, zatímco byl v telefonu otevřený jiný. Nechat oba, nebo vložit série z hodinek do toho, který je otevřený tady?';
  }

  @override
  String get watchConflictKeepBoth => 'Nechat oba';

  @override
  String get watchConflictMerge => 'Sloučit';

  @override
  String get cardioChooseActivity => 'Vyber aktivitu';

  @override
  String get cardioChooseActivityLine => 'Jakákoli aktivita, s cílem i bez';

  @override
  String cardioGroupAtGym(String gym) {
    return 'V: $gym';
  }

  @override
  String get cardioGroupMachines => 'Stroje';

  @override
  String get cardioGroupNoEquipment => 'Bez vybavení';

  @override
  String get cardioGroupElsewhere => 'V této posilovně nejde';

  @override
  String get cardioGroupSkipped => 'Mimo tvoje aktivity';

  @override
  String get cardioGroupElsewhereLine =>
      'Nabízí se i tak, když jsi někde jinde';

  @override
  String get cardioGoalTitle => 'Cíl';

  @override
  String get cardioGoalNone => 'Bez cíle';

  @override
  String get cardioGoalTime => 'Čas';

  @override
  String get cardioGoalDistance => 'Vzdálenost';

  @override
  String get cardioGoalNoneLine => 'Běží, dokud neskončíš.';

  @override
  String get cardioGoalCustom => 'Vlastní';

  @override
  String get cardioGoalMinutesField => 'Minuty';

  @override
  String cardioGoalDistanceField(String unit) {
    return 'Vzdálenost ($unit)';
  }

  @override
  String get cardioGoalInvalid => 'Zadej číslo větší než nula.';

  @override
  String get cardioGoalStart => 'Začít';

  @override
  String get cardioGoalUnmeasuredLine =>
      'Vzdálenost tu nic neměří: ukonči, až ji ukáže tvůj stroj.';

  @override
  String cardioFreeName(String activity, String goal) {
    return '$activity · $goal';
  }

  @override
  String cardioGoalOf(String goal) {
    return 'Cíl $goal';
  }

  @override
  String get cardioGoalOpenLive => 'Bez cíle: ukonči, kdy chceš';

  @override
  String get cardioGoalReached => 'Cíl splněn. Pokračuj, nebo skonči.';

  @override
  String get cardioGoalElapsed => 'Uplynulo';

  @override
  String get cardioTimerFinish => 'Dokončit';

  @override
  String get cardioGoalDone => 'Lekce hotová. Dokonči trénink a uloží se.';

  @override
  String get cardioSuggestedToday => 'Doporučeno na dnešek';

  @override
  String get cardioActivitiesTitle => 'Začít aktivitu';

  @override
  String get cardioActivitiesLine =>
      'Prostě vyraz, dej si cíl, nebo se nech vést aplikací.';

  @override
  String get cardioMoreActivities => 'Více aktivit';

  @override
  String get cardioFewerActivities => 'Méně aktivit';

  @override
  String get cardioWayJustGo => 'Prostě vyrazit';

  @override
  String get cardioWayGoal => 'Dát si cíl';

  @override
  String get cardioWayGuided => 'Sestavit';

  @override
  String get cardioJustGoLine =>
      'Začíná hned. Aplikace jen měří čas, vzdálenost a tep.';

  @override
  String get cardioJustGoLineNoDistance =>
      'Začíná hned. Aplikace jen měří čas a tep.';

  @override
  String get cardioGoalWayLine =>
      'Ukazuje, kolik zbývá. Žádné tempo ani zóna k držení.';

  @override
  String get cardioGuidedShorter => 'Kratší';

  @override
  String get cardioGuidedLonger => 'Delší';

  @override
  String get cardioIntentFatBurn => 'Spalování tuku';

  @override
  String get cardioIntentEndurance => 'Vytrvalost';

  @override
  String get cardioIntentTempo => 'Tempo';

  @override
  String get cardioIntentIntervals => 'Intervaly';

  @override
  String cardioRangeBpm(int low, int high) {
    return '$low–$high tepů/min';
  }

  @override
  String cardioRangeUpTo(int high) {
    return 'Do $high tepů/min';
  }

  @override
  String cardioRangeFrom(int low) {
    return 'Od $low tepů/min';
  }

  @override
  String get cardioTalkFull => 'Zvládneš mluvit v celých větách';

  @override
  String get cardioTalkShort => 'Zvládneš mluvit v krátkých větách';

  @override
  String get cardioTalkFew => 'Jen pár slov najednou';

  @override
  String get cardioTalkNone => 'Na mluvení moc těžké';

  @override
  String get cardioRangeWordsNote =>
      'Bez zdroje tepu nebo tvých zón je každý rozsah popsaný pocitem.';

  @override
  String cardioGuidedName(String intent, int minutes) {
    return '$intent · $minutes min';
  }

  @override
  String get builderStartFrom => 'Začít od';

  @override
  String get builderTemplateCustom => 'Vlastní';

  @override
  String get builderBlocks => 'Bloky';

  @override
  String builderTotal(String time) {
    return 'Celkem $time';
  }

  @override
  String get builderAddBlock => 'Přidat blok';

  @override
  String get builderIntervalSet => 'Sada intervalů';

  @override
  String builderIntervalTitle(int rounds, String work, String rest) {
    return '$rounds × $work / $rest';
  }

  @override
  String get builderWork => 'Práce';

  @override
  String get builderRest => 'Pauza';

  @override
  String get builderRounds => 'Kola';

  @override
  String get builderFewerRounds => 'Méně kol';

  @override
  String get builderMoreRounds => 'Více kol';

  @override
  String get builderRestAfterLast => 'Pauza po posledním kole';

  @override
  String get builderByTime => 'Čas';

  @override
  String get builderByDistance => 'Vzdálenost';

  @override
  String get builderTarget => 'Cíl';

  @override
  String builderZone(int zone) {
    return 'Zóna $zone';
  }

  @override
  String builderZones(int from, int to) {
    return 'Zóny $from–$to';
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
  String get builderDone => 'Hotovo';

  @override
  String get builderRemoveBlock => 'Odebrat blok';

  @override
  String builderBlockRemoved(String block) {
    return 'Odebráno: $block';
  }

  @override
  String get builderReorder => 'Přetažením změníš pořadí';

  @override
  String get builderEmpty => 'Přidej blok a sestav lekci.';

  @override
  String get builderSaveRoutine => 'Uložit jako rutinu';

  @override
  String builderRoutineSaved(String name) {
    return 'Uloženo do rutin: $name';
  }

  @override
  String get builderEditSession => 'Upravit lekci';

  @override
  String get builderEditTitle => 'Kardio lekce';

  @override
  String get builderReadinessLow =>
      'Připravenost je dnes nízká: vybráno je Spalování tuku a kratší lekce. Kteroukoli šablonu můžeš použít i tak.';

  @override
  String get cardioTargetLabel => 'Drž';

  @override
  String get cardioTargetIn => 'V rozsahu';

  @override
  String get cardioTargetBelow => 'Pod rozsahem: přidej';

  @override
  String get cardioTargetAbove => 'Nad rozsahem: uber';

  @override
  String get cardioTargetNoHeart => 'Zatím žádný tep';

  @override
  String cardioSegmentLeft(String time) {
    return 'zbývá $time';
  }

  @override
  String get cardioStrokeNotSet => 'Nenastaveno';

  @override
  String get cardioStrokeTitle => 'Styl';

  @override
  String get cardioStatsActivity => 'Aktivita';

  @override
  String summaryInRange(String intent, int inRange, int total) {
    return '$intent: $inRange z $total min v rozsahu';
  }

  @override
  String get pgGoalEyebrow => 'Tvůj cíl';

  @override
  String get pgGoalNone => 'Vyber cíl';

  @override
  String get pgGoalNoneHint => 'Pokrok ukáže nejdřív to, na čem u něj záleží.';

  @override
  String get pgGoalHintBuildMuscle =>
      'Nejdřív svaly, které rostou, a ty, které stagnují.';

  @override
  String get pgGoalHintGetStronger =>
      'Nejdřív tvoje hlavní cviky a jejich vývoj.';

  @override
  String get pgGoalHintLoseFat => 'Nejdřív tělesná váha a udržená síla.';

  @override
  String get pgGoalHintGeneralFitness => 'Nejdřív pravidelnost a kardio.';

  @override
  String get pgGoalChange => 'Změnit';

  @override
  String get pgGoalPick => 'Vybrat';

  @override
  String get pvOverview => 'Přehled';

  @override
  String get pvHistory => 'Historie';

  @override
  String get pvFirstTitle => 'Tady uvidíš svůj pokrok';

  @override
  String get pvFirstBody =>
      'Po pár trénincích uvidíš, které svaly rostou, jak se vyvíjejí hlavní cviky a kolik sérií týdně děláš.';

  @override
  String get pvFirstAction => 'Začít první trénink';

  @override
  String get pvNotEnough => 'Zatím málo dat';

  @override
  String get pvNotEnoughMuscle =>
      'Sval se ukáže, až budou jeho cviky odcvičené v obou posledních čtyřtýdenních obdobích.';

  @override
  String get pvNotEnoughStrength =>
      'Hlavní cviky se ukážou, až bude každý několikrát odcvičený v obou posledních čtyřtýdenních obdobích.';

  @override
  String get pvNotEnoughWeight =>
      'Několikrát se během dvou týdnů zvaž a uvidíš, kam váha směřuje.';

  @override
  String get pvNotEnoughTraining =>
      'Trénuj ještě pár týdnů, ať je co porovnat s předchozími.';

  @override
  String get pvNothingRecent => '4 týdny bez tréninku';

  @override
  String get pvNothingRecentBody =>
      'Začni jeden a tvoje čísla se odtud zase rozjedou.';

  @override
  String get pvMuscleGrowing => 'Rosteš';

  @override
  String pvMuscleGrowingBody(int up, int assessed) {
    return 'Vyšší váha nebo víc opakování: svaly $up z $assessed.';
  }

  @override
  String get pvMuscleHolding => 'Držíš se';

  @override
  String pvMuscleHoldingBody(int up, int assessed) {
    return 'Nahoru šly svaly: $up z $assessed; většina si čísla udržela.';
  }

  @override
  String get pvMuscleSlipping => 'Některé svaly oslabily';

  @override
  String pvMuscleSlippingBody(int down, int assessed) {
    return 'Dolů šly svaly: $down z $assessed. Které a proč, ukáže Síla.';
  }

  @override
  String get pvStrengthUp => 'Sílíš';

  @override
  String pvStrengthUpBody(String change) {
    return 'Tvoje hlavní cviky: $change proti předchozím 4 týdnům.';
  }

  @override
  String get pvStrengthHolding => 'Síla se drží';

  @override
  String pvStrengthHoldingBody(String change) {
    return 'Tvoje hlavní cviky: $change, v mezích běžného kolísání.';
  }

  @override
  String get pvStrengthDown => 'Výkony šly dolů';

  @override
  String pvStrengthDownBody(String change) {
    return 'Tvoje hlavní cviky: $change proti předchozím 4 týdnům.';
  }

  @override
  String get pvLosingKept => 'Váha klesá, síla drží';

  @override
  String pvLosingKeptBody(String rate) {
    return '$rate týdně a hlavní cviky se drží.';
  }

  @override
  String get pvLosingSlipping => 'Váha klesá, výkony taky';

  @override
  String pvLosingSlippingBody(String rate) {
    return '$rate týdně, ale hlavní cviky šly dolů.';
  }

  @override
  String get pvLosing => 'Váha klesá';

  @override
  String pvLosingBody(String rate) {
    return '$rate týdně. Hlavní cviky se tu ukážou, až jich pár bude.';
  }

  @override
  String get pvWeightHolding => 'Váha se drží';

  @override
  String get pvWeightGoingUp => 'Váha roste';

  @override
  String pvWeightRateBody(String rate) {
    return '$rate týdně za poslední 4 týdny.';
  }

  @override
  String get pvTrainingMore => 'Trénuješ častěji';

  @override
  String get pvTrainingSteady => 'Trénuješ pravidelně';

  @override
  String get pvTrainingLess => 'Trénuješ méně často';

  @override
  String get pvTrainingBody =>
      'Tréninkové dny za poslední 4 týdny proti předchozím 4.';

  @override
  String pvFigWorkouts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'tréninků',
      many: 'tréninků',
      few: 'tréninky',
      one: 'trénink',
    );
    return '$_temp0';
  }

  @override
  String get pvFigHardSets => 'těžké série';

  @override
  String pvFigRecords(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'rekordů',
      many: 'rekordů',
      few: 'rekordy',
      one: 'rekord',
    );
    return '$_temp0';
  }

  @override
  String get pvFigBodyWeight => 'tělesná váha';

  @override
  String get pvFigPerWeek => 'týdně';

  @override
  String get pvWeeklyTitle => 'Tréninkové dny v týdnu';

  @override
  String get pvWeeklySub => 'Posledních 8 týdnů';

  @override
  String pvWeeklyStreak(int count) {
    return 'Posledních 8 týdnů · v řadě: $count';
  }

  @override
  String get pvStrength => 'Síla';

  @override
  String pvMusclesUp(int up, int assessed) {
    return 'Svaly nahoru: $up z $assessed';
  }

  @override
  String pvBestGain(String muscle, String change) {
    return 'Největší zlepšení: $muscle $change';
  }

  @override
  String pvMuscleWentDown(String muscle, String change) {
    return 'Pokles: $muscle, $change.';
  }

  @override
  String get pvStrengthWindow => 'Poslední 4 týdny proti předchozím 4';

  @override
  String get pvBody => 'Tělo';

  @override
  String get pvNoWeighIns => 'Zatím žádná vážení';

  @override
  String get pvNoWeighInsSub => 'Zapiš si váhu a uvidíš její trend';

  @override
  String get pvLogWeight => 'Zapsat váhu';

  @override
  String pvRateAWeek(String rate) {
    return '$rate týdně';
  }

  @override
  String get pvRateUnknown => 'Ještě pár vážení a ukáže se trend';

  @override
  String get pvCardio => 'Kardio';

  @override
  String pvCardioMinutes(int minutes) {
    return '$minutes min tento týden';
  }

  @override
  String get pvCardioNone => 'Tento týden bez kardia';

  @override
  String get pvCardioSub => 'Minuty týdně, posledních 8 týdnů';

  @override
  String get pvMore => 'Více';

  @override
  String get pvRecovery => 'Regenerace';

  @override
  String get pvRecoverySub => 'Jak je který sval odpočatý';

  @override
  String get pvRecords => 'Rekordy';

  @override
  String pvRecordsSub(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count za poslední 4 týdny',
      many: '$count za poslední 4 týdny',
      few: '$count za poslední 4 týdny',
      one: '$count za poslední 4 týdny',
      zero: 'Za poslední 4 týdny žádné',
    );
    return '$_temp0';
  }

  @override
  String get pvRecordsEmpty =>
      'Zatím žádné rekordy. Objeví se tu, až série překoná tvoje maximum.';

  @override
  String get recSearchHint => 'Hledat cviky';

  @override
  String get recLifts => 'Cviky';

  @override
  String get recCardio => 'Kardio';

  @override
  String recNoMatch(String query) {
    return 'Dotazu „$query“ neodpovídají žádné rekordy.';
  }

  @override
  String get pvExercises => 'Cviky';

  @override
  String get pvExercisesSub => 'Každý cvik a jeho historie';

  @override
  String get pvRange4w => '4 týdny';

  @override
  String get pvRange3m => '3 měsíce';

  @override
  String get pvRange1y => '1 rok';

  @override
  String pvRangeWindow(String range) {
    return '$range proti předchozímu období ($range)';
  }

  @override
  String pvLiftsSubRange(String window) {
    return 'Odhad 1RM, nejlepší za období: $window';
  }

  @override
  String get pgWindow => 'Poslední 4 týdny proti předchozím 4';

  @override
  String get pgLastFourWeeks => 'Poslední 4 týdny';

  @override
  String get pgMuscleTitle => 'Pokrok svalů';

  @override
  String get pgMuscleEmpty =>
      'Trénuj pár týdnů stejné cviky a uvidíš, které svaly se zlepšují a které stagnují.';

  @override
  String get pgMuscleGroupAttention => 'Vyžaduje pozornost';

  @override
  String get pgMuscleGroupProgressing => 'Zlepšuje se';

  @override
  String get pgMuscleGroupHolding => 'Drží se';

  @override
  String get pgMuscleGroupNoData => 'Zatím málo dat';

  @override
  String get pgStatusProgressing => 'Zlepšuje se';

  @override
  String get pgStatusHolding => 'Drží se';

  @override
  String get pgStatusStagnating => 'Stagnuje';

  @override
  String get pgStatusDeclining => 'Klesá';

  @override
  String get pgStatusNoData => 'Málo dat';

  @override
  String pgReasonLift(String exercise, String before, String after) {
    return '$exercise: $before → $after';
  }

  @override
  String pgReasonStagnating(String sets) {
    return 'Stejná čísla, sérií týdně: $sets';
  }

  @override
  String pgReasonLessWork(String before, String after) {
    return 'Síla udržena s méně sériemi ($before → $after týdně)';
  }

  @override
  String pgReasonMixed(String up, String down) {
    return '$up nahoru, $down dolů';
  }

  @override
  String get pgReasonNotRecently => 'Poslední 4 týdny netrénováno';

  @override
  String get pgReasonTooFew => 'Málo tréninků stejného cviku na porovnání';

  @override
  String get pgReasonNoLoads => 'Žádné zapsané váhy na porovnání';

  @override
  String pgSetRir(String set, String rir) {
    return '$set @ $rir RIR';
  }

  @override
  String pgChange(String sign, String percent) {
    return '$sign$percent %';
  }

  @override
  String get pgMuscleSheetLifts =>
      'Nejlepší série každého cviku, dříve → nedávno';

  @override
  String pgMuscleSheetSets(String before, String after) {
    return 'Série týdně: $before → $after';
  }

  @override
  String get pgMuscleSheetNote =>
      'Porovnává se odhad 1RM, s opakováními v rezervě tam, kde jsou zapsaná u každé série. Rozcvička, deloadové a úvodní týdny a cviky odcvičené jen v jednom z obou období se vynechávají.';

  @override
  String get pgVolumeTitle => 'Série týdně na sval';

  @override
  String get pgVolumeSub =>
      'Poslední 4 týdny · stínovaně: 10–20 sérií, na které míří mnoho cvičenců';

  @override
  String get pgVolumeEmpty => 'Za poslední 4 týdny zatím žádné série.';

  @override
  String get pgLiftsTitle => 'Hlavní cviky';

  @override
  String get pgLiftsSub =>
      'Odhad 1RM, nejlepší za poslední 4 týdny proti předchozím 4';

  @override
  String get pgLiftsEmpty =>
      'Dělej pár týdnů stejné cviky a uvidíš, jak se vyvíjejí.';

  @override
  String get pgKeptTitle => 'Síla';

  @override
  String pgKeptYes(String change) {
    return 'Hlavní cviky se udržely ($change)';
  }

  @override
  String pgKeptNo(String change) {
    return 'Hlavní cviky klesly ($change)';
  }

  @override
  String get pgKeptEmpty =>
      'Zapisuj pár týdnů stejné cviky a uvidíš, jestli se síla drží.';

  @override
  String get pgWeightTitle => 'Trend tělesné váhy';

  @override
  String pgWeightRate(String amount) {
    return '$amount týdně';
  }

  @override
  String pgWeightBasis(int count, int days) {
    return 'Vážení: $count, dní: $days';
  }

  @override
  String pgWeightGoalWeeks(String goal, String left, int weeks) {
    return 'Cíl $goal · zbývá $left · tímto tempem asi $weeks týd.';
  }

  @override
  String pgWeightGoalAway(String goal, String left) {
    return 'Cíl $goal · zbývá $left · vzdaluješ se od něj';
  }

  @override
  String get pgWeightGoalNone => 'Nastav cílovou váhu a uvidíš, kolik zbývá.';

  @override
  String get pgWeightEmpty =>
      'Zvaž se alespoň 3× během 10 dní a uvidíš tempo změny.';

  @override
  String get pgFatTitle => 'Tělesný tuk';

  @override
  String pgFatValue(String percent) {
    return '$percent %';
  }

  @override
  String pgFatChange(String change, String day) {
    return '$change bodu od $day';
  }

  @override
  String get pgFatOne => 'Zatím jedno měření';

  @override
  String get pgLastThreeMonths => 'Poslední 3 měsíce';

  @override
  String pgWeightNoneRecent(String weight, String day) {
    return 'Za poslední 4 týdny žádné vážení. Poslední: $weight, $day.';
  }

  @override
  String get pgFatOneRecent => 'Jeden údaj za poslední 3 měsíce';

  @override
  String pgFatNoneRecent(String day) {
    return 'Naposledy $day; za poslední 3 měsíce žádný';
  }

  @override
  String get pgFatEmpty =>
      'Přidej měření tělesného tuku, nebo ho nech přijít z Apple Health, a sleduj ho tady.';

  @override
  String get cardioLiveHeartRate => 'Tep';

  @override
  String get cardioLiveBpm => 'TEP/MIN';

  @override
  String get cardioLiveTimeInZone => 'Čas v zóně';

  @override
  String get cardioLiveAverage => 'Průměrný tep';

  @override
  String get cardioLiveElapsed => 'Uplynulo';

  @override
  String get cardioLiveFinish => 'Dokončit';

  @override
  String get cardioLiveOpen => 'Živé zobrazení';

  @override
  String get cardioLiveMore => 'Vzdálenost, tempo a úseky';

  @override
  String get cardioLiveNoHeart => 'Čeká se na tep';

  @override
  String cardioLiveSource(String source) {
    return 'Tep z: $source';
  }

  @override
  String get cardioLiveZonesAssumed =>
      'Zóny z odhadnutého maximálního tepu. Vlastní si nastavíš v Nastavení.';

  @override
  String get cardioLiveDistance => 'Vzdálenost';

  @override
  String get cardioLivePace => 'Tempo';

  @override
  String get cardioLiveSegment => 'Úsek';

  @override
  String get cardioLiveTarget => 'Cíl';

  @override
  String get cardioLiveNotStarted => 'Začni lekci a uvidíš ji živě.';

  @override
  String cardioLiveZoneRange(int low, int high) {
    return '$low–$high tepů/min';
  }

  @override
  String get wpTitle => 'Tvůj týden';

  @override
  String get wpOpen => 'Zobrazit svůj týden';

  @override
  String get wpWelcomeTitle => 'Jeden plán na celý týden';

  @override
  String get wpWelcomeBody =>
      'Posilování, kardio a dny volna poskládané tak, aby se těžké tréninky nesrážely a každý sval měl čas na regeneraci.';

  @override
  String get wpWelcomeStrength =>
      'Posilování z programu, rutin nebo chytrých tréninků';

  @override
  String get wpWelcomeCardio =>
      'Kardio podle tvého cíle, většinou lehká zóna 2';

  @override
  String get wpWelcomeRest => 'Dny volna tam, kde je tělo potřebuje';

  @override
  String get wpWelcomeStart => 'Naplánovat můj týden';

  @override
  String get wpSetupTitle => 'Nastav si týden';

  @override
  String get wpSetupGoal => 'Na co trénuješ?';

  @override
  String get wpSetupDays => 'Dny posilování v týdnu';

  @override
  String get wpSetupRest => 'Nechat alespoň jeden den volna';

  @override
  String get wpSetupRestHint =>
      'Vypni jen tehdy, když chceš trénovat každý den.';

  @override
  String get wpSetupDone => 'Zobrazit můj týden';

  @override
  String get wpProposalNote =>
      'Tady je plán na zbytek týdne. Projdi si ho a pak ho použij. Každý den můžeš později změnit.';

  @override
  String get wpAccept => 'Použít tento plán';

  @override
  String get wpRegenerate => 'Naplánovat zbytek znovu';

  @override
  String get wpRegenerated => 'Zbytek týdne naplánován znovu';

  @override
  String get wpSettings => 'Nastavení plánovače';

  @override
  String get wpRestDay => 'Den volna';

  @override
  String wpSmartTitle(String focus) {
    return 'Chytrý trénink · $focus';
  }

  @override
  String get wpSmartAny => 'Chytrý trénink';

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
    return 'zóna $zone';
  }

  @override
  String get wpStatusDone => 'Hotovo';

  @override
  String get wpStatusMissed => 'Vynecháno';

  @override
  String get wpTotalsTitle => 'Tento týden';

  @override
  String get wpTotalsSessions => 'Lekce';

  @override
  String get wpTotalsSets => 'Silové série';

  @override
  String get wpTotalsCardio => 'Kardio';

  @override
  String get wpTotalsZones => 'Čas v zónách';

  @override
  String wpSetsDone(int sets) {
    return 'hotovo: $sets';
  }

  @override
  String wpMinutesOf(int done, int planned) {
    return '$done z $planned min';
  }

  @override
  String wpZone2Planned(int minutes) {
    return 'Naplánováno $minutes min v zóně 2';
  }

  @override
  String wpZonesDone(int z1, int z2, int z3, int z4, int z5) {
    return 'Z1 $z1 · Z2 $z2 · Z3 $z3 · Z4 $z4 · Z5 $z5 min';
  }

  @override
  String get wpStart => 'Začít';

  @override
  String get wpMove => 'Přesunout na jiný den';

  @override
  String get wpSwap => 'Prohodit s jiným dnem';

  @override
  String get wpRemove => 'Odebrat z plánu';

  @override
  String get wpAddStrength => 'Přidat posilování';

  @override
  String get wpAddCardio => 'Přidat lehké kardio';

  @override
  String get wpMoveTitle => 'Přesunout na';

  @override
  String get wpSwapTitle => 'Prohodit s';

  @override
  String get wpRemoved => 'Odebráno z plánu';

  @override
  String get wpNothing => 'Nic v plánu';

  @override
  String wpDidThis(String what) {
    return 'Hotovo: $what';
  }

  @override
  String get wpDidLifting => 'posilování';

  @override
  String wpDidCardio(int minutes) {
    return '$minutes min kardia';
  }

  @override
  String get wpTodayTitle => 'Dnešní plán';

  @override
  String get wpTodayRest =>
      'Dnes je den volna. Regenerace je součást tréninku.';

  @override
  String get wpInviteTitle => 'Naplánuj si celý týden';

  @override
  String get wpInviteBody =>
      'Síla, kardio a odpočinek v jednom přehledu, podle tvého cíle.';

  @override
  String get wpEasyWeek => 'Lehký týden tvého programu';

  @override
  String get wpReasonProgramSchedule => 'Tvůj program má na tento den trénink.';

  @override
  String get wpReasonProgramNext =>
      'Další den programu, s odstupem od posledního.';

  @override
  String get wpReasonRoutinePlan => 'Týdenní plán má na tento den tuto rutinu.';

  @override
  String get wpReasonSplitRotation =>
      'Další den splitu, dál od stejných svalů.';

  @override
  String get wpReasonEasyWeek => 'Lehký týden programu: drž to zlehka.';

  @override
  String get wpReasonZone2Base =>
      'Lehká zóna 2 buduje základ, který tvůj cíl potřebuje.';

  @override
  String get wpReasonZone2Support =>
      'Krátce a zlehka: pomáhá regeneraci a posilování nic nebere.';

  @override
  String get wpReasonHardSession => 'Tvoje těžká lekce, daleko od dnů nohou.';

  @override
  String get wpReasonLongSession =>
      'Dlouhá lehká lekce týdne, v den bez posilování.';

  @override
  String get wpReasonRestAfterHard => 'Odpočinek po těžkém dni.';

  @override
  String get wpReasonRestBeforeHard => 'Odpočinek, ať máš na zítřek síly.';

  @override
  String get wpReasonRestDay => 'Odpočinek: regenerace je součást tréninku.';

  @override
  String get wpReasonAdded => 'Přidáno tebou.';

  @override
  String get tsTodayEyebrow => 'Dnes';

  @override
  String get tsDoneTitle => 'Pro dnešek hotovo';

  @override
  String get tsInProgressTitle => 'Probíhající trénink';

  @override
  String get tsPartlyTitle => 'Část dneška je hotová';

  @override
  String get tsPlannedTitle => 'Plán na dnešek';

  @override
  String get tsRestTitle => 'Dnes je den volna';

  @override
  String get tsRestBody => 'Regenerace je součást tréninku.';

  @override
  String get tsNothingTitle => 'Dnes nic v plánu';

  @override
  String get tsNothingBody => 'Jestli máš chuť, trénuj, nebo si dej klid.';

  @override
  String get tsStillPlanned => 'Dnes ještě v plánu';

  @override
  String tsMinutes(String title, int minutes) {
    return '$title · $minutes min';
  }

  @override
  String get tsSummary => 'Souhrn';

  @override
  String get tsContinue => 'Pokračovat';

  @override
  String get tsStart => 'Začít';

  @override
  String tsMissedYesterday(String what) {
    return 'Včera vynecháno: $what';
  }

  @override
  String get tsUpNext => 'Na řadě';

  @override
  String tsUpNextWhen(String when) {
    return 'Na řadě · $when';
  }

  @override
  String tsTomorrow(String weekday) {
    return 'Zítra · $weekday';
  }

  @override
  String tsInDays(String weekday, int days) {
    return '$weekday · za $days dní';
  }

  @override
  String get tsInSequence => 'Další v programu';

  @override
  String tsRestFirst(String when) {
    return '$when: den volna';
  }

  @override
  String get tsNotToday => 'Není na dnešek. Jestli chceš, můžeš začít dřív.';

  @override
  String get tsStartEarly => 'Začít dřív';

  @override
  String get tsKindStrength => 'Silový';

  @override
  String get tsKindCardio => 'Kardio';

  @override
  String get tsKindRest => 'Odpočinek';

  @override
  String tsSpot(String unit, int week, int day, String name) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'Cyklus',
      'other': 'Týden',
    });
    return '$_temp0 $week · Den $day · $name';
  }

  @override
  String tsSpotNoWeek(int day, String name) {
    return 'Den $day · $name';
  }

  @override
  String tsSpotNoName(String unit, int week, int day) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'Cyklus',
      'other': 'Týden',
    });
    return '$_temp0 $week · Den $day';
  }

  @override
  String tsSpotDayOnly(int day) {
    return 'Den $day';
  }

  @override
  String get tsWorkout => 'Trénink';

  @override
  String get wpReasonYourPlan =>
      'Tvůj plán. Zbytek týdne je naplánovaný kolem něj.';

  @override
  String get wpStatusSkipped => 'Přeskočeno';

  @override
  String get paAdd => 'Naplánovat aktivitu';

  @override
  String get paEditTitle => 'Upravit plán';

  @override
  String get paWhat => 'Co';

  @override
  String get paWhen => 'Kdy';

  @override
  String get paToday => 'Dnes';

  @override
  String get paTomorrow => 'Zítra';

  @override
  String get paMore => 'Více aktivit';

  @override
  String get paMoreTitle => 'Více aktivit';

  @override
  String get paMoreCardio => 'Kardio';

  @override
  String get paMoreOther => 'Ostatní';

  @override
  String get paWhenTitle => 'Vyber den';

  @override
  String get paChange => 'Změnit';

  @override
  String paDayRelative(String relative, String day) {
    return '$relative · $day';
  }

  @override
  String get paDistance => 'Vzdálenost (km)';

  @override
  String get paDuration => 'Délka (min)';

  @override
  String paByItsBlocks(int minutes) {
    return '$minutes min, podle bloků';
  }

  @override
  String get paRemoveBlocks => 'Odebrat bloky';

  @override
  String get paHowHard => 'Jak těžce';

  @override
  String get paEasy => 'Zlehka';

  @override
  String get paModerate => 'Středně';

  @override
  String get paHard => 'Těžce';

  @override
  String get paName => 'Název (nepovinné)';

  @override
  String get paSave => 'Uložit';

  @override
  String get paRemove => 'Odebrat';

  @override
  String get paTypeRun => 'Běh';

  @override
  String get paTypeRide => 'Kolo';

  @override
  String get paTypeSwim => 'Plavání';

  @override
  String get paTypeHike => 'Túra';

  @override
  String get paTypeSport => 'Sport';

  @override
  String get paTypeStrength => 'Silový trénink';

  @override
  String get paTypeHardDay => 'Jiný těžký den';

  @override
  String get paTypeRest => 'Den volna';

  @override
  String paKm(String what, String km) {
    return '$what · $km km';
  }

  @override
  String paMin(String what, int minutes) {
    return '$what · $minutes min';
  }

  @override
  String get paDone => 'Hotovo';

  @override
  String get paSkip => 'Přeskočit';

  @override
  String get paEdit => 'Upravit';

  @override
  String get paNotYet => 'Zatím ne';

  @override
  String paLine(String effort, int minutes) {
    return '$effort · $minutes min';
  }

  @override
  String wpForecast(String legs, String upper) {
    return 'Nohy: $legs · Horní polovina: $upper';
  }

  @override
  String get wpBandFresh => 'v plné síle';

  @override
  String get wpBandRecovering => 'v regeneraci';

  @override
  String get wpBandTired => 'únava';

  @override
  String get ppTitle => 'Návrh pro tvůj program';

  @override
  String ppSwap(
    String day,
    String title,
    String otherDay,
    String otherTitle,
    String what,
  ) {
    return 'Prohodit $day $title a $otherDay $otherTitle: před aktivitou $what zůstane 48 hodin volno.';
  }

  @override
  String ppMove(String day, String title, String otherDay, String what) {
    return 'Přesunout $day $title na $otherDay: před aktivitou $what zůstane 48 hodin volno.';
  }

  @override
  String ppMilderLegs(String day, String title, String what, String when) {
    return 'Lehčí $day $title: o sérii méně u každého cviku na nohy, každá o opakování dál od selhání. $what: $when.';
  }

  @override
  String ppMilderUpper(String day, String title, String what, String when) {
    return 'Lehčí $day $title: o sérii méně u každého cviku na záda a ramena, každá o opakování dál od selhání. $what: $when.';
  }

  @override
  String ppTaper(
    String day,
    String title,
    int percent,
    String what,
    String when,
  ) {
    return 'Lehčí $day $title před závodem: o $percent % méně sérií, stejné váhy. $what: $when.';
  }

  @override
  String get ppWhenToday => 'dnes';

  @override
  String get ppWhenTomorrow => 'zítra';

  @override
  String ppWhenOn(String weekday) {
    return '$weekday';
  }

  @override
  String ppWhenIn(int days) {
    return 'za $days dní';
  }

  @override
  String get ppAccept => 'Přijmout';

  @override
  String get ppDecline => 'Ne, díky';

  @override
  String get ppAccepted => 'Návrh použit. Program si nechává vlastní rozvrh.';

  @override
  String get noticeUndo => 'Vrátit';

  @override
  String get noticeDismiss => 'Zavřít';

  @override
  String smTaper(String what, String when) {
    return 'Méně sérií před závodem: $what, $when';
  }

  @override
  String get paMatters => 'Záleží ti na tom?';

  @override
  String get paImportanceRoutine => 'Běžná';

  @override
  String get paImportanceKey => 'Klíčová';

  @override
  String get paImportanceRace => 'Závod';

  @override
  String get paImportanceRoutineHint =>
      'Součást tvého týdne: plán se jí přizpůsobí jen lehce.';

  @override
  String get paImportanceKeyHint =>
      '48 hodin před ní zůstane bez těžké práce pro to, co zatěžuje.';

  @override
  String get paImportanceRaceHint =>
      'Jako klíčová, a navíc se posilování poslední dva týdny před ní odlehčí.';

  @override
  String paRepeat(String weekday) {
    return 'Každý týden: $weekday';
  }

  @override
  String paChangeSeries(String weekday) {
    return 'Změnit každý týden: $weekday';
  }

  @override
  String get paRemoveOnce => 'Odebrat jen tuto';

  @override
  String get paRemoveSeries => 'Odebrat tuto a všechny další';

  @override
  String get paHowOften => 'Jak často';

  @override
  String get paOnce => 'Jen tento den';

  @override
  String get paThisOne => 'Jen tuto';

  @override
  String get paLifting => 'Trénink';

  @override
  String get paLiftingFree => 'Volný trénink';

  @override
  String get paLiftingSmart => 'Chytrý trénink';

  @override
  String get paLiftingTitle => 'Který trénink';

  @override
  String get paLiftingRoutines => 'Tvoje rutiny';

  @override
  String get wpPlanDay => 'Naplánovat tento den';

  @override
  String wpPlanOn(String day) {
    return 'Naplánovat: $day';
  }

  @override
  String wpDayOver(String weekday) {
    return 'Tento den už skončil. Naplánuj další ($weekday), jednou nebo každý týden.';
  }

  @override
  String get wpWeekThis => 'Tento týden';

  @override
  String get wpWeekNext => 'Příští týden';

  @override
  String get wpWeekLast => 'Minulý týden';

  @override
  String wpWeekRange(String from, String to) {
    return '$from – $to';
  }

  @override
  String get wpWeekPrevious => 'Předchozí týden';

  @override
  String get wpWeekFollowing => 'Následující týden';

  @override
  String get wpBackToThisWeek => 'Zpět na tento týden';

  @override
  String get paWeekly => 'Týdně';

  @override
  String paImportanceLine(String importance, String rest) {
    return '$importance · $rest';
  }

  @override
  String get smAheadTitle => 'Blíží se';

  @override
  String get smAheadNone => 'Na příští tři dny není nic v plánu.';

  @override
  String get smAheadUsed => 'Dnešní trénink s tím počítá.';

  @override
  String smReadinessHold(int score) {
    return 'Připravenost $score: stejné váhy jako minule';
  }

  @override
  String smReadinessLighter(int score) {
    return 'Připravenost $score: méně sérií, bez přidané váhy';
  }

  @override
  String smReadinessLighterCardio(int score) {
    return 'Připravenost $score: méně sérií, bez přidané váhy, lehké kardio';
  }

  @override
  String get smReadinessHoldPlain => 'Stejné váhy jako minule';

  @override
  String get smReadinessLighterPlain => 'Méně sérií, bez přidané váhy';

  @override
  String get smReadinessLighterCardioPlain =>
      'Méně sérií, bez přidané váhy, lehké kardio';

  @override
  String get smReadinessHoldWhy => 'Váhy beze změny, tvoje volba na dnešek';

  @override
  String get smReadinessLighterWhy => 'Dnes lehčeji, tvoje volba na dnešek';

  @override
  String smWas(String value) {
    return '(bylo $value)';
  }

  @override
  String smNamesAnd(String first, String last) {
    return '$first a $last';
  }

  @override
  String smHeldNote(String names) {
    return 'Váhy: progrese chtěla víc ($names); dnes zůstávají váhy z minula.';
  }

  @override
  String smLighterLegs(String what, String when) {
    return 'Lehčeji na nohy: $what, $when';
  }

  @override
  String smLighterUpper(String what, String when) {
    return 'Lehčeji na horní polovinu: $what, $when';
  }

  @override
  String smEasyCardio(String what, String when) {
    return 'Kardio zůstává lehké: $what, $when';
  }

  @override
  String smHarder(String when) {
    return 'Dnes o něco víc: den volna $when';
  }

  @override
  String get smWhenTomorrow => 'zítra';

  @override
  String smWhenOn(String weekday) {
    return '$weekday';
  }

  @override
  String get smPlanAsUsual => 'Plánovat jako obvykle';

  @override
  String get smFollowPlans => 'Brát v úvahu moje plány';

  @override
  String get dtToday => 'Dnes';

  @override
  String dtNextLifting(String what, String when) {
    return 'Další: $what · $when';
  }

  @override
  String get dtTrainAgain => 'Trénovat dnes znovu';

  @override
  String get dtAgainTitle => 'Druhá lekce dnes';

  @override
  String get dtAgainBody =>
      'Svaly, které už dnes byly na řadě, dají přednost ostatním, pokud je nevybereš ručně.';

  @override
  String dtBackToNext(String when) {
    return 'Naplánovat místo toho na $when';
  }

  @override
  String dtSessionLine(String name, int minutes) {
    return '$name · $minutes min';
  }

  @override
  String get dtInProgressBody => 'Dokonči ho, než začneš další.';

  @override
  String dtDoneLine(String what) {
    return '$what dnes';
  }

  @override
  String dtDoneLineFrom(String what, String store) {
    return '$what dnes, z $store';
  }

  @override
  String dtNextCardio(String when) {
    return 'Další kardio · $when';
  }

  @override
  String get dtEasyOnly =>
      'Jen lehké možnosti: dnešní lekce byla těžká nebo dlouhá.';

  @override
  String get smWhenToday => 'dnes';

  @override
  String smNoCardioBlock(String what, String when) {
    return 'Bez bloku kardia: $what, $when';
  }

  @override
  String get cardioWhyEasyAfterToday =>
      'Zlehka, po těžké nebo dlouhé lekci dřív dnes.';

  @override
  String get cardioWhyEasyForReadiness =>
      'Zlehka, protože Připravenost je dnes nízká.';

  @override
  String get daTodayInline => 'dnes';

  @override
  String daTomorrowInline(String weekday) {
    return 'zítra · $weekday';
  }

  @override
  String get daWhyNoLifting => 'Na dnešek: dnes ještě nebylo posilování.';

  @override
  String get daWhyNoCardio => 'Na dnešek: dnes ještě nebylo kardio.';

  @override
  String get daWhyPlanned => 'Na dnešek: je v dnešním plánu.';

  @override
  String get daWhyWeekNeeds =>
      'Na dnešek: jinak se kardio tohoto týdne do zbývajících dní nevejde.';

  @override
  String daWhyLifted(String when, String what) {
    return 'Na $when: dnes už proběhl trénink ($what).';
  }

  @override
  String daWhyLiftedNoCardio(String when, String what) {
    return 'Na $when: dnes proběhl trénink ($what) a kardio na dnešek v plánu není.';
  }

  @override
  String daWhyCardioDone(String when, String what) {
    return 'Na $when: $what už dnešní kardio pokrývá.';
  }

  @override
  String daWhyCardioDoneFrom(String when, String what, String store) {
    return 'Na $when: $what z $store už dnešní kardio pokrývá.';
  }

  @override
  String daWhyCardioCounts(String when, String what) {
    return 'Na $when: $what se už počítá jako dnešní trénink.';
  }

  @override
  String daWhyCardioCountsFrom(String when, String what, String store) {
    return 'Na $when: $what z $store se už počítá jako dnešní trénink.';
  }

  @override
  String get daWhyInProgress =>
      'Trénink právě probíhá. Dokonči ho, než začneš další.';

  @override
  String daBasis(String parts) {
    return 'Vychází z: $parts.';
  }

  @override
  String daJoin2(String a, String b) {
    return '$a a $b';
  }

  @override
  String daJoin3(String a, String b, String c) {
    return '$a, $b a $c';
  }

  @override
  String get daPartToday => 'dnešní trénink';

  @override
  String daPartTodayHealth(String store) {
    return 'dnešní trénink (včetně $store)';
  }

  @override
  String get daPartRecovery => 'tvoje regenerace';

  @override
  String get daPartWeekPlan => 'tvůj týdenní plán';

  @override
  String get daPartCardioGoal => 'tvůj týdenní cíl kardia';

  @override
  String get daChangeWeekPlan => 'Týdenní plán';

  @override
  String get daChangeProfile => 'Tréninkový profil';

  @override
  String get daChangeCardio => 'Nastavení kardia';

  @override
  String get daAddCardio => 'Přidat kardio na dnešek';

  @override
  String daSeeWorkout(String when) {
    return 'Zobrazit trénink na $when';
  }

  @override
  String daSeeSession(String when) {
    return 'Zobrazit lekci na $when';
  }

  @override
  String get daHideNext => 'Skrýt';

  @override
  String get daCaptionToday => 'Na dnešek';

  @override
  String get daCaptionDone => 'Dnes hotovo';

  @override
  String get daCaptionInProgress => 'Probíhá';

  @override
  String get anTitle => 'Kontrola plánu';

  @override
  String get anOpen => 'Zobrazit celou kontrolu';

  @override
  String anCountOnTarget(int count) {
    return 'podle cíle: $count';
  }

  @override
  String anCountWorthALook(int count) {
    return 'stojí za pohled: $count';
  }

  @override
  String anCountHoldingBack(int count) {
    return 'brzdí tě: $count';
  }

  @override
  String get anAllOnTarget => 'Všechno je podle cíle.';

  @override
  String anCheckedFor(String goal, String level) {
    return 'Kontrola pro: $goal · $level';
  }

  @override
  String get anChangeProfile => 'Změnit cíl';

  @override
  String get anEmpty => 'Přidej cviky a uvidíš, jak na tom plán je.';

  @override
  String get anSessionNote =>
      'Tohle je jeden trénink. Týdenní kontroly potřebují celý týden: dej rutinu do týdenního plánu nebo programu a uvidíš je.';

  @override
  String get anStatusOnTarget => 'Podle cíle';

  @override
  String get anStatusWorthALook => 'Stojí za pohled';

  @override
  String get anStatusHoldingBack => 'Brzdí tě';

  @override
  String get anGuideline => 'Vodítko';

  @override
  String get anGuidelineNote =>
      'Vodítko, ne známka: výzkum pro tohle nemá pevnou normu.';

  @override
  String anInWeeks(String weeks) {
    return 'V týdnech $weeks';
  }

  @override
  String anInWeek(String week) {
    return 'V týdnu $week';
  }

  @override
  String get anInEveryWeek => 'V každém týdnu';

  @override
  String anSets(num count, String value) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$value sérií',
      many: '$value série',
      few: '$value série',
      one: '$value série',
    );
    return '$_temp0';
  }

  @override
  String anDays(num count, String value) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$value dní',
      many: '$value dne',
      few: '$value dny',
      one: '$value den',
    );
    return '$_temp0';
  }

  @override
  String anMinutes(String minutes) {
    return '$minutes min';
  }

  @override
  String anNotClassified(String names) {
    return 'Zatím nezařazeno podle pohybu: $names. Počítá se ke svalům, ne ke vzorům ani rovnováze.';
  }

  @override
  String get anCheckKeyLift => 'Hlavní cviky';

  @override
  String get anCheckMuscleVolume => 'Série týdně';

  @override
  String get anCheckMuscleFrequency => 'Tréninkové dny na sval';

  @override
  String get anCheckMovementPatterns => 'Pohybové vzory';

  @override
  String get anCheckPushPull => 'Push a pull';

  @override
  String get anCheckQuadHinge => 'Nohy: kolena a kyčle';

  @override
  String get anCheckRepRange => 'Rozsahy opakování';

  @override
  String get anCheckBackToBack => 'Dny po sobě';

  @override
  String get anCheckSessionMuscle => 'Série na sval v jednom tréninku';

  @override
  String get anCheckSessionWorkload => 'Velikost tréninku';

  @override
  String get anCheckSessionTime => 'Délka tréninku';

  @override
  String get anCheckProgression => 'Progrese';

  @override
  String get anCheckDeload => 'Lehčí týdny';

  @override
  String get anCheckEffort => 'Cíle úsilí';

  @override
  String get anSectionFindings => 'Na co se podívat';

  @override
  String get anSectionOnTarget => 'Podle cíle';

  @override
  String get anSectionWeeks => 'Týdny';

  @override
  String get anWeeksHint =>
      'Série týdně v každém týdnu. Klepnutím týden zkontroluješ.';

  @override
  String anWeekShort(String week) {
    return 'T$week';
  }

  @override
  String get anWeekLighter => 'Lehčí';

  @override
  String anShowingWeek(String week) {
    return 'Týden $week';
  }

  @override
  String get anSectionVolume => 'Série týdně na sval';

  @override
  String get anVolumeHint =>
      'Stínovaně: rozsah pro tvůj cíl. Klepni na sval a uvidíš, co ho zatěžuje.';

  @override
  String get anSectionGrid => 'Svaly podle dní';

  @override
  String get anGridHint =>
      'Série každého svalu v každý den. Orámované: těžce dva dny po sobě.';

  @override
  String get anSectionFigure => 'Série na postavě';

  @override
  String get anSectionBalance => 'Rovnováha';

  @override
  String get anBalancePush => 'Push';

  @override
  String get anBalancePull => 'Pull';

  @override
  String get anBalanceKnee => 'Kolena';

  @override
  String get anBalanceHip => 'Kyčle';

  @override
  String anBalanceRange(String min, String max, String first, String second) {
    return 'Vodítko: $second na $min–${max}násobku $first';
  }

  @override
  String get anSectionPatterns => 'Pohybové vzory';

  @override
  String get anPatternMissing => 'Chybí';

  @override
  String get anSectionReps => 'Rozsahy opakování';

  @override
  String get anRepsHeavy => 'Těžké 1–5';

  @override
  String get anRepsModerate => 'Střední 6–12';

  @override
  String get anRepsLight => 'Lehké 13+';

  @override
  String get anSectionTime => 'Délka tréninku';

  @override
  String anTimeBudget(String minutes) {
    return 'Tvoje tréninky: $minutes min';
  }

  @override
  String get anTimeNoBudget =>
      'Ulož si tréninkový profil a tréninky se porovnají s tvým časem.';

  @override
  String anDrillTarget(String min, String max) {
    return 'Rozsah pro tvůj cíl: $min–$max sérií týdně';
  }

  @override
  String anDrillEmpty(String muscle) {
    return 'Nic v tomto plánu netrénuje: $muscle.';
  }

  @override
  String get anDrillHelper => 'Pomocné svaly se počítají jako část série.';

  @override
  String anDrillPerWeek(String sets) {
    return '$sets týdně';
  }

  @override
  String get anPatternSquat => 'Dřep';

  @override
  String get anPatternHinge => 'Ohyb v kyčlích';

  @override
  String get anPatternHorizontalPush => 'Horizontální tlak';

  @override
  String get anPatternVerticalPush => 'Tlak nad hlavu';

  @override
  String get anPatternHorizontalPull => 'Veslování';

  @override
  String get anPatternVerticalPull => 'Vertikální tah';

  @override
  String get anLiftSquat => 'Dřep';

  @override
  String get anLiftBench => 'Bench press';

  @override
  String get anLiftDeadlift => 'Mrtvý tah';

  @override
  String get anLiftOverhead => 'Tlak nad hlavu';

  @override
  String anVolumeTitle(String muscle, String sets) {
    return '$muscle: $sets týdně';
  }

  @override
  String anVolumeLow(String min, String max) {
    return 'Pod $min–$max sériemi týdně, které sedí tvému cíli. Zhruba do té úrovně růst s počtem sérií stoupá.';
  }

  @override
  String get anVolumeMissing => 'Nic v plánu ho netrénuje přímo.';

  @override
  String anVolumeHigh(String min, String max) {
    return 'Nad $min–$max sériemi týdně, které sedí tvému cíli. Víc už málokdy přidá růst a stojí regeneraci.';
  }

  @override
  String anFrequencyTitle(String muscle, String days) {
    return '$muscle: $days v týdnu';
  }

  @override
  String anFrequencyBody(String days) {
    return 'Stejné série přinesou víc, když je v týdnu rozložíš. Aspoň na: $days.';
  }

  @override
  String anSessionMuscleTitle(String muscle, String sets, String day) {
    return '$muscle: $sets, $day';
  }

  @override
  String anSessionMuscleBody(String sets) {
    return 'Když má jeden sval v tréninku víc než $sets, další série už přidají málo.';
  }

  @override
  String anBackToBackTitle(String muscle, String day, String nextDay) {
    return '$muscle: $day a $nextDay';
  }

  @override
  String anBackToBackSameTitle(String muscle, String day) {
    return '$muscle: $day, dva dny po sobě';
  }

  @override
  String anBackToBackBody(String sets, String nextSets) {
    return '$sets a $nextSets den po dni nechávají málo času na regeneraci.';
  }

  @override
  String anPatternTitle(String pattern) {
    return 'Chybí: $pattern';
  }

  @override
  String get anPatternBody =>
      'Plán, který pokryje základní pohyby, trénuje tělo rovnoměrně.';

  @override
  String anPushPullTitle(String push, String pull) {
    return 'Push $push · pull $pull týdně';
  }

  @override
  String get anPushPullBody =>
      'Běžné vodítko je zhruba stejně tahů jako tlaků.';

  @override
  String anQuadHingeTitle(String quad, String hinge) {
    return 'Kolena $quad · kyčle $hinge týdně';
  }

  @override
  String get anQuadHingeBody =>
      'Běžné vodítko je mít práci na kyčle (mrtvé tahy, zakopávání) blízko práci na kolena (dřepy, výpady, předkopávání).';

  @override
  String anRepsHeavyTitle(String share) {
    return '$share % sérií má 1–5 opakování';
  }

  @override
  String get anRepsHeavyBody =>
      'Pro tvůj cíl funguje většina sérií nejlépe od 6 opakování. Velmi těžké série stojí při stejném růstu víc regenerace.';

  @override
  String get anRepsNoHeavyTitle => 'Žádné těžké série v hlavních cvicích';

  @override
  String anRepsFewHeavyTitle(String share) {
    return '$share % těžkých sérií v hlavních cvicích';
  }

  @override
  String get anRepsStrengthBody =>
      'Síla roste nejvíc z těžkých sérií po 1–5 opakováních v cvicích, ve kterých chceš zesílit.';

  @override
  String anKeyLiftMissingTitle(String lift) {
    return 'Chybí: $lift';
  }

  @override
  String get anKeyLiftMissingBody =>
      'Aby v cviku síla rostla, plán ho musí trénovat.';

  @override
  String anKeyLiftTitle(String lift, String sets, String days) {
    return '$lift: $sets, $days v týdnu';
  }

  @override
  String anKeyLiftBody(String sets, String days) {
    return 'Síla roste zhruba při $sets daného cviku týdně, rozložených aspoň na $days.';
  }

  @override
  String anWorkloadTitle(String day, String sets) {
    return '$day: $sets';
  }

  @override
  String anWorkloadBody(String sets) {
    return 'Když má trénink víc než $sets, soustředění i úsilí v posledních klesají.';
  }

  @override
  String anTimeTitle(String day, String minutes) {
    return '$day: asi $minutes';
  }

  @override
  String anTimeBody(String minutes) {
    return 'Déle než $minutes, které na trénink máš.';
  }

  @override
  String get anProgressionTitle => 'Každý týden je stejný';

  @override
  String get anProgressionBody =>
      'Týden od týdne se nic nemění a pravidlo progrese není nastavené, takže plán nikdy neřekne, kdy přidat váhu nebo opakování.';

  @override
  String anDeloadMissingTitle(String weeks) {
    return 'Týdnů bez lehčího týdne: $weeks';
  }

  @override
  String get anDeloadMissingBody =>
      'Lehčí týden jednou za čas nechá odeznít únavu, takže se těžké týdny dál vyplácejí.';

  @override
  String anDeloadHeavyTitle(String week) {
    return 'Týden $week je sotva lehčí';
  }

  @override
  String anDeloadHeavyBody(String share) {
    return 'Nechává $share % sérií běžného týdne při stejném úsilí.';
  }

  @override
  String get anEffortTitle => 'Žádné cíle úsilí';

  @override
  String get anEffortBody =>
      'Žádná série neříká, jak těžce jet, takže týdny neumějí říct, kdy přidat a kdy ubrat.';

  @override
  String get anOnTargetBody => 'Tady není co měnit.';

  @override
  String anFixAddSets(String sets, String muscle) {
    return 'Přidej týdně asi $sets ($muscle).';
  }

  @override
  String anFixRemoveSets(String sets, String muscle) {
    return 'Uber týdně asi $sets ($muscle).';
  }

  @override
  String anFixSpread(String muscle, String days) {
    return 'Trénuj $muscle $days v týdnu: přesuň část sérií na jiný den.';
  }

  @override
  String anFixMoveSets(String sets, String muscle, String day) {
    return 'Přesuň asi $sets ($muscle) na jiný den než $day.';
  }

  @override
  String anFixSpaceDays(String day, String nextDay, String muscle) {
    return 'Dej mezi $day a $nextDay den volna, nebo z jednoho z nich přesuň práci na tento sval ($muscle).';
  }

  @override
  String anFixSpaceSameDay(String day, String muscle) {
    return 'Dej mezi dva dny $day den volna, nebo z jednoho z nich přesuň práci na tento sval ($muscle).';
  }

  @override
  String get anFixPatternSquat => 'Přidej dřep, leg press nebo výpad.';

  @override
  String get anFixPatternHinge =>
      'Přidej rumunský mrtvý tah, hip thrust nebo hyperextenzi.';

  @override
  String get anFixPatternHorizontalPush =>
      'Přidej bench press, kliky nebo tlak na prsa na stroji.';

  @override
  String get anFixPatternVerticalPush => 'Přidej tlak nad hlavu.';

  @override
  String get anFixPatternHorizontalPull => 'Přidej veslování.';

  @override
  String get anFixPatternVerticalPull => 'Přidej shyby nebo stahování kladky.';

  @override
  String anFixMorePull(String sets) {
    return 'Přidej týdně asi $sets veslování nebo stahování kladky.';
  }

  @override
  String anFixMorePush(String sets) {
    return 'Přidej týdně asi $sets tlaků nebo kliků.';
  }

  @override
  String anFixMoreKnee(String sets) {
    return 'Přidej týdně asi $sets dřepů, výpadů nebo předkopávání.';
  }

  @override
  String anFixMoreHip(String sets) {
    return 'Přidej týdně asi $sets mrtvých tahů nebo zakopávání.';
  }

  @override
  String get anFixModerateReps => 'Dej některé série na 6–12 opakování.';

  @override
  String get anFixHeavyReps =>
      'Udělej některé série hlavních cviků těžké: 1–5 opakování.';

  @override
  String get anFixLightReps => 'Přidej pár lehčích sérií po 13–20 opakováních.';

  @override
  String anFixTrimSets(String sets, String day) {
    return 'Uber asi $sets ($day), nebo je rozděl do dvou dní.';
  }

  @override
  String anFixTrimMinutes(String minutes, String day) {
    return 'Zkrať asi o $minutes ($day): méně sérií nebo kratší pauzy.';
  }

  @override
  String get anFixLiftSquat => 'Přidej dřep nebo jeho blízkou variantu.';

  @override
  String get anFixLiftBench => 'Přidej bench press nebo jeho blízkou variantu.';

  @override
  String get anFixLiftDeadlift =>
      'Přidej mrtvý tah nebo jeho blízkou variantu.';

  @override
  String get anFixLiftOverhead =>
      'Přidej tlak nad hlavu nebo jeho blízkou variantu.';

  @override
  String anFixLiftSets(String sets, String exercise) {
    return '$exercise: dostaň se asi na $sets týdně.';
  }

  @override
  String anFixLiftDays(String exercise, String days) {
    return '$exercise: trénuj $days v týdnu.';
  }

  @override
  String get anFixProgression =>
      'Nastav pravidlo progrese, nebo udělej pozdější týdny o něco těžší.';

  @override
  String anFixDeload(String weeks) {
    return 'Naplánuj lehčí týden zhruba jednou za $weeks týd.';
  }

  @override
  String anFixLightenDeload(String week) {
    return 'V týdnu $week uber asi třetinu sérií, nebo konči dál od selhání.';
  }

  @override
  String get anFixEffort =>
      'Nastav opakování v rezervě u hlavních pracovních sérií.';

  @override
  String get anSectionSessionVolume => 'Série na sval';

  @override
  String get anSessionVolumeHint =>
      'Série každého svalu v tomto tréninku. Stínovaně: po hranici, kde další série v jednom tréninku přidají málo.';

  @override
  String get anWeeksLegend => 'Světlé sloupce jsou lehčí týdny.';

  @override
  String anDrillTitle(String muscle, String sets) {
    return '$muscle: $sets týdně';
  }

  @override
  String get choiceStepperHint => 'Přejetím nahoru nebo dolů změníš hodnotu';

  @override
  String get choiceFilter => 'Filtr';

  @override
  String choiceFilterLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Filtr, $count aktivních',
      many: 'Filtr, $count aktivních',
      few: 'Filtr, $count aktivní',
      one: 'Filtr, 1 aktivní',
      zero: 'Filtr',
    );
    return '$_temp0';
  }

  @override
  String get choiceShowing => 'Zobrazeno';

  @override
  String get choiceReset => 'Resetovat';

  @override
  String get choicePrevious => 'Předchozí';

  @override
  String get choiceNext => 'Další';

  @override
  String get choiceRangeLightest => 'Nejlehčí';

  @override
  String get choiceRangeHeaviest => 'Nejtěžší';

  @override
  String get choiceRangeStep => 'Po';

  @override
  String get choiceRangeAlsoHas => 'Má také';

  @override
  String get choiceRangeAdd => 'Přidat váhu';

  @override
  String choiceRangeRemove(String weight) {
    return 'Odebrat $weight';
  }

  @override
  String get gymWeightsRange => 'Rozsah';

  @override
  String get gymWeightsPickEach => 'Vybrat jednotlivě';

  @override
  String gymDumbbellPairs(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count párů',
      many: '$count párů',
      few: '$count páry',
      one: '1 pár',
    );
    return '$_temp0';
  }

  @override
  String gymKettlebellCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count kettlebellů',
      many: '$count kettlebellů',
      few: '$count kettlebelly',
      one: '1 kettlebell',
    );
    return '$_temp0';
  }

  @override
  String get gymKettlebellHowMany => 'Kolik kusů od každého';

  @override
  String gymWeightTimes(int count) {
    return '×$count';
  }

  @override
  String gymWeightCountOf(String weight) {
    return 'Kolik kusů $weight';
  }

  @override
  String get puAvailable => 'K dispozici je aktualizace';

  @override
  String puVersions(String from, String to) {
    return 'Verze $from → $to';
  }

  @override
  String puVersionTo(String to) {
    return 'Verze $to';
  }

  @override
  String puTitle(String program) {
    return 'Aktualizovat $program';
  }

  @override
  String get puStays =>
      'Zapsané tréninky, tvoje poznámky a nastavená videa zůstanou. Vyměněné cviky zůstanou a dostanou nové série.';

  @override
  String get puStaysEdited =>
      'Tvoje vlastní změny v plánu zůstanou. Stejně tak zapsané tréninky, poznámky a nastavená videa. Vyměněné cviky zůstanou a dostanou nové série.';

  @override
  String get puLosesEdits =>
      'Tvoji kopii a novou verzi nejde spojit. Aktualizace nahradí tvoje změny v plánu. Zapsané tréninky, poznámky, nastavená videa a výměny cviků, které v plánu zůstávají, se zachovají.';

  @override
  String get puOwn => 'V nové verzi není';

  @override
  String get puOwnHint => 'Zaškrtnuté cviky zůstanou v plánu.';

  @override
  String get puChanges => 'Co se změní';

  @override
  String get puChangesHint => 'Zruš zaškrtnutí cviku, který má zůstat, jak je.';

  @override
  String get puNoChanges => 'Žádný cvik, série ani poznámka se nemění.';

  @override
  String get puUpdate => 'Aktualizovat program';

  @override
  String get puReplace => 'Nahradit moji verzi';

  @override
  String get puReplaceTitle => 'Nahradit tvoji verzi?';

  @override
  String puReplaceBody(String program) {
    return 'Tvoje změny v programu $program zmizí. Nejde to vrátit.';
  }

  @override
  String get puKeep => 'Nechat moji verzi';

  @override
  String puUpdated(String program) {
    return '$program aktualizován';
  }

  @override
  String get puNotUpdated => 'Plán se mezitím změnil. Nic se neaktualizovalo.';

  @override
  String get puEveryWeek => 'Každý týden';

  @override
  String puWeeks(int count, String weeks) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Týdny $weeks',
      many: 'Týdny $weeks',
      few: 'Týdny $weeks',
      one: 'Týden $weeks',
    );
    return '$_temp0';
  }

  @override
  String puFromTo(String what, String from, String to) {
    return '$what $from → $to';
  }

  @override
  String get puWeekCount => 'Týdny';

  @override
  String get puPercent => '% 1RM';

  @override
  String get puReps => 'Opakování';

  @override
  String get puWarmups => 'Rozcvičky';

  @override
  String get puRest => 'Pauza';

  @override
  String get puAdded => 'Přidáno';

  @override
  String get puRemoved => 'Odebráno';

  @override
  String puReplacedBy(String exercise) {
    return 'Nahrazeno: $exercise';
  }

  @override
  String get puRestChanged => 'Mění se pauza';

  @override
  String get puWarmupsChanged => 'Mění se zahřívací série';

  @override
  String get puTechniqueChanged => 'Mění se technika poslední série';

  @override
  String get puSubstitutesChanged => 'Mění se náhradní cviky';

  @override
  String get puOtherChanged => 'Mění se pořadí, supersérie nebo zápis';

  @override
  String puNotes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Poznámky u $count cviků mají nové znění.',
      many: 'Poznámky u $count cviků mají nové znění.',
      few: 'Poznámky u $count cviků mají nové znění.',
      one: 'Poznámka u 1 cviku má nové znění.',
    );
    return '$_temp0';
  }

  @override
  String puVideos(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Mění se videa u $count cviků.',
      many: 'Mění se videa u $count cviků.',
      few: 'Mění se videa u $count cviků.',
      one: 'Mění se video u 1 cviku.',
    );
    return '$_temp0';
  }

  @override
  String puRenamed(String from, String to) {
    return '$from se teď jmenuje $to.';
  }

  @override
  String bpWeekPager(String unit, int week, int total) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'Cyklus',
      'other': 'Týden',
    });
    return '$_temp0 $week z $total';
  }

  @override
  String get chartRange1M => '1M';

  @override
  String get chartRange3M => '3M';

  @override
  String get chartRange6M => '6M';

  @override
  String get chartRange1Y => '1R';

  @override
  String get chartRangeAll => 'Vše';

  @override
  String get bodyChartRangeTooFew =>
      'V tomto rozsahu jsou méně než dvě vážení. Vyber delší.';

  @override
  String get libFilterShow => 'Zobrazit';

  @override
  String libFilterOnlyGym(String gym) {
    return 'Jen co má $gym';
  }

  @override
  String libFilterGymHides(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Skrývá $count cviků',
      many: 'Skrývá $count cviků',
      few: 'Skrývá $count cviky',
      one: 'Skrývá 1 cvik',
      zero: 'Nic tu neskrývá',
    );
    return '$_temp0';
  }

  @override
  String thProgramSpot(String unit, String program, int week, int day) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'Cyklus',
      'other': 'Týden',
    });
    return '$program · $_temp0 $week · Den $day';
  }

  @override
  String thProgramDay(String program, int day) {
    return '$program · Den $day';
  }

  @override
  String thWeekDay(String unit, int week, int day) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'Cyklus',
      'other': 'Týden',
    });
    return '$_temp0 $week · Den $day';
  }

  @override
  String get thPlannedEyebrow => 'Plán na dnešek';

  @override
  String thAboutMinutes(int minutes) {
    return 'asi $minutes min';
  }

  @override
  String thMoreExercises(int count) {
    return 'a další: $count';
  }

  @override
  String thAlsoToday(String what) {
    return 'Dnes také: $what';
  }

  @override
  String get thDoSomethingElse => 'Dělat něco jiného';

  @override
  String get thTrainAnyway => 'Přesto trénovat';

  @override
  String get thStart => 'Začít';

  @override
  String thInsteadOf(String name) {
    return 'Místo $name';
  }

  @override
  String get thInsteadOfRest => 'Trénovat v den volna';

  @override
  String thStaysPlanned(String name) {
    return '$name zůstane v plánu, dokud ho nepřeskočíš.';
  }

  @override
  String get thOptSmart => 'Chytrý trénink';

  @override
  String get thOptSmartBody => 'Sestavený na dnešek z toho, co je odpočaté';

  @override
  String get thOptRoutine => 'Rutina';

  @override
  String get thOptRoutineNone => 'Vytvoř ji, nebo začni od šablony';

  @override
  String get thOptOtherDay => 'Jiný den tohoto týdne';

  @override
  String get thOptCardio => 'Kardio';

  @override
  String get thOptCardioBody => 'Běh, kolo, veslování a další';

  @override
  String get thOptEmpty => 'Prázdný trénink';

  @override
  String get thOptEmptyBody => 'Cviky přidávej průběžně';

  @override
  String get thOptSkip => 'Přeskočit tento den';

  @override
  String thAndMore(String names, int count) {
    return '$names a další: $count';
  }

  @override
  String get thInProgress => 'Probíhá';

  @override
  String thExercisesOf(int done, int total) {
    return 'Cviky: $done z $total';
  }

  @override
  String thSetsOf(int done, int total) {
    return 'Série: $done z $total';
  }

  @override
  String get thNext => 'Další';

  @override
  String thElapsed(int minutes) {
    return '$minutes min';
  }

  @override
  String get thEndWorkout => 'Ukončit trénink';

  @override
  String get thEndTitle => 'Ukončit tento trénink?';

  @override
  String get thEndBody =>
      'Co je zapsané, zůstane. V souhrnu to můžeš ještě upravit.';

  @override
  String get thEndConfirm => 'Ukončit trénink';

  @override
  String get dsDoneToday => 'Dnes hotovo';

  @override
  String dsTotal(String facts) {
    return 'Celkem: $facts';
  }

  @override
  String dsSessions(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tréninků',
      many: '$count tréninků',
      few: '$count tréninky',
      one: '1 trénink',
    );
    return '$_temp0';
  }

  @override
  String dsRecords(int count, String names) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count rekordů',
      many: '$count rekordů',
      few: '$count rekordy',
      one: '1 rekord',
    );
    return '$_temp0: $names';
  }

  @override
  String thUpNext(String when) {
    return 'Na řadě · $when';
  }

  @override
  String get thRestEyebrow => 'Den volna';

  @override
  String get thRestTitle => 'Odpočiň si a vrať se silnější';

  @override
  String get thRestBody =>
      'Regenerace je součást tréninku. Spánek a procházka pomůžou víc než trénink navíc.';

  @override
  String get thPartLegs => 'Nohy';

  @override
  String get thPartPush => 'Hrudník, ramena, triceps';

  @override
  String get thPartPull => 'Záda a biceps';

  @override
  String get thReadyFresh => 'odpočaté';

  @override
  String get thReadyAlmost => 'skoro odpočaté';

  @override
  String get thReadyToday => 'dnes později připravené';

  @override
  String get thReadyTomorrow => 'zítra připravené';

  @override
  String thReadyOn(String weekday) {
    return 'připravené: $weekday';
  }

  @override
  String get thNothingEyebrow => 'Dnes nic v plánu';

  @override
  String get thNothingTitle => 'Trénuj, jestli máš chuť';

  @override
  String get thStartSmart => 'Začít chytrý trénink';

  @override
  String thSmartAbout(String title, int minutes) {
    return '$title · asi $minutes min';
  }

  @override
  String get thRoutinesTitle => 'Nebo jedna z tvých rutin';

  @override
  String thAllRoutines(int count) {
    return 'Všechny ($count)';
  }

  @override
  String get thStartEmpty => 'Začít prázdný trénink';

  @override
  String get thWelcome => 'Vítej';

  @override
  String get thFirstTitle => 'Pojďme na tvůj první trénink';

  @override
  String get thFirstBody =>
      'Vyber hotový program a obrazovka Dnes ti každý den ukáže, co trénovat.';

  @override
  String get thPickProgram => 'Vybrat program';

  @override
  String thCycleWorkouts(int done, int planned) {
    String _temp0 = intl.Intl.pluralLogic(
      planned,
      locale: localeName,
      other: 'Tréninky v tomto cyklu: $done z $planned',
      many: 'Tréninky v tomto cyklu: $done z $planned',
      few: 'Tréninky v tomto cyklu: $done z $planned',
      one: 'Tréninky v tomto cyklu: $done z 1',
    );
    return '$_temp0';
  }

  @override
  String thLiftingDays(int done, int planned) {
    return 'Dny posilování: $done z $planned';
  }

  @override
  String thLiftingDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dní posilování',
      many: '$count dní posilování',
      few: '$count dny posilování',
      one: '1 den posilování',
    );
    return '$_temp0';
  }

  @override
  String thCardioOf(int done, int target) {
    return '$done z $target min kardia';
  }

  @override
  String thCardioMinutes(int minutes) {
    return '$minutes min kardia';
  }

  @override
  String get thLegsRecovering => 'Nohy se regenerují';

  @override
  String get thLegsFresh => 'Nohy odpočaté';

  @override
  String get thUpperRecovering => 'Horní polovina se regeneruje';

  @override
  String get thUpperFresh => 'Horní polovina odpočatá';

  @override
  String thStripDay(String day, String state) {
    return '$day: $state';
  }

  @override
  String get thStripTrained => 'odtrénováno';

  @override
  String get thStripLifting => 'posilování v plánu';

  @override
  String get thStripCardio => 'kardio v plánu';

  @override
  String get thStripFree => 'nic v plánu';

  @override
  String get cardioYourWeek => 'Tvůj týden';

  @override
  String get cardioWeeklyTarget => 'Týdenní cíl';

  @override
  String get cardioTargetNone => 'Bez cíle';

  @override
  String get cardioNoCardioPlanned => 'Kardio se neplánuje';

  @override
  String get cardioAfterLifting => 'Po posilování';

  @override
  String get cardioAfterLiftingHint =>
      'Krátký lehký blok na konec dne posilování';

  @override
  String get cardioStandalone => 'Samostatné kardio';

  @override
  String get cardioStandaloneHint => 'Ve dnech bez posilování';

  @override
  String get cardioShapeLength => 'Délka';

  @override
  String get cardioShapeActivity => 'Aktivita';

  @override
  String cardioSettingsRowSubtitle(int minutes, String shapes) {
    return '$minutes min týdně · $shapes';
  }

  @override
  String get cardioShapesBoth => 'po posilování + samostatně';

  @override
  String get cardioShapesAfter => 'po posilování';

  @override
  String get cardioShapesStandalone => 'samostatně';

  @override
  String get cardioSettingsRowNone => 'Bez plánovaného kardia';

  @override
  String get wpReasonAfterLifting =>
      'Lehké zklidnění po posilování: tělo už je zahřáté, takže bez rozcvičky.';

  @override
  String get cardioWhyAfterLifting =>
      'Krátký lehký blok po dnešním posilování: bez rozcvičky, rovnou do zóny 2.';

  @override
  String wpPlusCardio(int minutes) {
    return '+ $minutes min kardia';
  }

  @override
  String get daWhyAfterLifting => 'Lehký blok po posilování tě ještě čeká.';

  @override
  String get gymWeightBands => 'Odporové gumy';

  @override
  String get gymBandsUnlisted => 'Bez seznamu · libovolná barva';

  @override
  String gymBandsSummary(int count, String from, String to) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count gum',
      many: '$count gum',
      few: '$count gumy',
      one: '1 guma',
    );
    return '$_temp0 · $from až $to';
  }

  @override
  String get gymBandsHint =>
      'Od nejlehčí. Pořadí změníš přetažením: je to žebříček od nejlehčí po nejtěžší.';

  @override
  String get gymBandsEmpty =>
      'Žádné gumy v seznamu. Dokud je nepřidáš, série vybírají z obyčejných barev.';

  @override
  String get gymBandsStartPower => 'Power bandy';

  @override
  String get gymBandsStartMini => 'Mini bandy';

  @override
  String get gymBandsStartFrom => 'Začít od běžné sady';

  @override
  String get gymBandAdd => 'Přidat gumu';

  @override
  String get gymBandsSort => 'Seřadit podle odporu';

  @override
  String get gymBandsClear => 'Vymazat seznam';

  @override
  String gymBandEdit(String band) {
    return 'Upravit $band';
  }

  @override
  String get gymBandColour => 'Barva';

  @override
  String get gymBandName => 'Název';

  @override
  String get gymBandNameHint => 'Nepovinné, např. Lehká nebo 41 mm';

  @override
  String gymBandResistance(String unit) {
    return 'Odpor ($unit)';
  }

  @override
  String get gymBandResistanceHint =>
      'Nepovinné. Gumy se prodávají s rozsahem; stačí i jedna hodnota.';

  @override
  String get gymBandFrom => 'Od';

  @override
  String get gymBandTo => 'Do';

  @override
  String get gymBandCount => 'Kolik kusů';

  @override
  String get gymBandRemove => 'Odebrat gumu';

  @override
  String gymBandRange(String from, String to) {
    return '$from–$to';
  }

  @override
  String get choiceGymBands => 'Gumy této posilovny';

  @override
  String get choiceGymBandsAssist => 'Gumy posilovny jako dopomoc';

  @override
  String get choiceGymBandsResist => 'Gumy posilovny jako zátěž';

  @override
  String get choiceGymBandsHelp =>
      'V každé sérii vybereš jednu z gum posilovny, kde trénuješ, od nejlehčí po nejtěžší. Posilovna bez seznamu gum nabízí obyčejné barvy.';

  @override
  String get bandRoleTitle => 'Guma';

  @override
  String get bandRoleAssists => 'Dopomáhá';

  @override
  String get bandRoleResists => 'Je zátěž';

  @override
  String get bandRoleAssistsHelp =>
      'Lehčí guma je těžší; bez gumy je to nejtěžší.';

  @override
  String get bandRoleResistsHelp =>
      'Silnější guma je těžší. Jedna guma na sérii.';

  @override
  String get bandTarget => 'Cílová guma';

  @override
  String get bandTargetNone => 'Žádná';

  @override
  String bandTargetSummary(String band) {
    return 'guma: $band';
  }

  @override
  String get choiceUseOwnList => 'Použít vlastní seznam';

  @override
  String bandEstimatedLoad(String weight) {
    return '≈ $weight odhadem';
  }

  @override
  String get cardioPhaseHaptics => 'Vibrace při změně fáze';

  @override
  String get cardioPhaseHapticsHint =>
      'Silný signál v telefonu a na Apple Watch, když kardio přejde do další fáze.';

  @override
  String get cardioPhaseCues => 'Ukázat a ozvučit změny fází';

  @override
  String get cardioPhaseCuesHint =>
      'Odpočet 3 sekundy a oznámení přes celou obrazovku se zvukem časovače pauzy.';

  @override
  String cardioPhaseOf(int phase, int phases) {
    return 'Fáze $phase z $phases';
  }

  @override
  String cardioRoundOf(int round, int rounds) {
    return 'Kolo $round z $rounds';
  }

  @override
  String get cardioPhaseLeft => 'zbývá';

  @override
  String cardioPhaseThen(String phase) {
    return 'Pak $phase';
  }

  @override
  String get cardioPhaseLast => 'Poslední fáze';

  @override
  String get cardioPhaseByHand => 'Až budeš mít hotovo, klepni na Další';

  @override
  String get cardioPhaseRestart => 'Restartovat fázi';

  @override
  String get cardioPhaseRestarted => 'Fáze restartována';

  @override
  String get cardioPhaseTimeline => 'Průběh';

  @override
  String cardioPhaseToGo(String time) {
    return 'zbývá $time';
  }

  @override
  String get cardioPhaseNow => 'Teď';

  @override
  String cardioPhaseStartsIn(String phase) {
    return '$phase za';
  }

  @override
  String cardioPhaseStarted(String phase) {
    return 'Teď: $phase';
  }

  @override
  String get cardioLiveFullScreen => 'Celá obrazovka';

  @override
  String get cardioLiveFullScreenHint =>
      'Čas, vzdálenost a tep se po dokončení uloží do další série.';

  @override
  String get devicesHeartFrom => 'Tep z';

  @override
  String devicesHeartUsing(String device) {
    return 'Používá se $device';
  }

  @override
  String devicesHeartFallback(String primary, String device) {
    return '$primary nic neposílá · používá se $device';
  }

  @override
  String get devicesHeartNone => 'Žádný tep nepřichází';

  @override
  String get devicesHeartInUse => 'Používaný zdroj tepu';

  @override
  String get tabWellness => 'Wellness';

  @override
  String get profileExercisesHint => 'Knihovna, vlastní cviky, videa';

  @override
  String get wlRowOff => 'Vyp.';

  @override
  String get wlRowOn => 'Zap.';

  @override
  String wlRowOnWith(String store) {
    return 'Zap. · $store';
  }

  @override
  String get wlPageOn => 'Všechno na jednom místě';

  @override
  String get wlPageOff => 'Vyp.';

  @override
  String get wlMasterOnHint =>
      'Připravenost, spánek a svalovka na obrazovce Dnes a karta Wellness';

  @override
  String get wlMasterOffHint =>
      'Vypnuto: bez přehledu na obrazovce Dnes a bez karty Wellness';

  @override
  String get wlGroupConnections => 'Propojení';

  @override
  String get wlGroupToday => 'Na obrazovce Dnes';

  @override
  String get wlGroupTab => 'Na kartě Wellness';

  @override
  String get wlGroupSleep => 'Spánek';

  @override
  String get wlGroupData => 'Data';

  @override
  String get wlSyncHint =>
      'Zapisuje tréninky a tělesnou váhu; čte spánek a data o srdci';

  @override
  String get wlSyncHintOff => 'Tréninky a tělesnou váhu zapisuje dál';

  @override
  String get wlAllowAction => 'Povolit';

  @override
  String get wlSoreness => 'Svalovka';

  @override
  String get wlSorenessHint => 'Svaly, které se ještě regenerují';

  @override
  String get wlScores => 'Skóre Připravenosti a Spánku';

  @override
  String get wlScoresHint => 'Vypnutím se skryjí obě, i na obrazovce Dnes';

  @override
  String get wlTrainingLoad => 'Tréninková zátěž';

  @override
  String get wlTrainingLoadHint => 'Ukazatel Námahy a karta zátěže';

  @override
  String get wlShownWithActivity =>
      'Ukáže se, když máš zapsanou nebo importovanou aktivitu';

  @override
  String get wlMuscleRecovery => 'Regenerace svalů';

  @override
  String get wlBiomarkers => 'Biomarkery';

  @override
  String get wlBodyWeightOnly => 'Jen tělesná váha, bez hodinek';

  @override
  String get wlNeedsWatch => 'Potřebuje hodinky';

  @override
  String get wlSleepGoal => 'Cíl spánku';

  @override
  String get wlSleepGoalBody =>
      'Kolik chceš v běžnou noc spát. Trénink a spánkový dluh k tomu přidávají.';

  @override
  String get wlSleepGoalSteps => 'Po 15 min · 6 h až 10 h';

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
  String get wlDone => 'Hotovo';

  @override
  String get wlReadiness => 'Připravenost';

  @override
  String get wlSleep => 'Spánek';

  @override
  String get wlStrain => 'Námaha';

  @override
  String get wlNoData => 'Žádná data';

  @override
  String get wlNeedsAccess => 'Potřebuje přístup';

  @override
  String get wlLearning => 'Učí se';

  @override
  String get wlNotScored => 'Zatím bez skóre';

  @override
  String wlAsleep(String time) {
    return 'Spánek $time';
  }

  @override
  String wlLearningCount(int nights, int total) {
    return '$nights/$total';
  }

  @override
  String get wlNoSleepLastNight => 'Z minulé noci chybí data o spánku';

  @override
  String get wlNoSleepThatNight => 'Z té noci chybí data o spánku';

  @override
  String wlLearningOf(int nights, int total) {
    return 'Poznáváme tvoji normu: noci $nights z $total';
  }

  @override
  String wlStrainPoints(int points) {
    String _temp0 = intl.Intl.pluralLogic(
      points,
      locale: localeName,
      other: '$points bodů zátěže',
      many: '$points bodů zátěže',
      few: '$points body zátěže',
      one: '1 bod zátěže',
    );
    return '$_temp0';
  }

  @override
  String wlStrainSub(int points) {
    String _temp0 = intl.Intl.pluralLogic(
      points,
      locale: localeName,
      other: '$points bodů',
      many: '$points bodů',
      few: '$points body',
      one: '1 bod',
    );
    return '$_temp0';
  }

  @override
  String get wlNothingYet => 'Dnes zatím nic';

  @override
  String get wlRestDay => 'Den volna';

  @override
  String get wlAddTitle => 'Přidat Spánek a Připravenost';

  @override
  String get wlAddBody =>
      'Každé ráno skóre Připravenosti a Spánku a ve slabší den nabídka lehčího tréninku.';

  @override
  String wlConnect(String store) {
    return 'Připojit $store';
  }

  @override
  String get wlConnectNote =>
      'Jen čtení. Do tvého účtu to jde, jen když to zapneš.';

  @override
  String get wlNewTitle => 'Nové: Spánek a Připravenost';

  @override
  String wlNewBody(String store) {
    return 'Tvoje tréninky se už synchronizují s $store. Povol data o spánku a srdci a Sore Today ohodnotí tvoji noc i ráno.';
  }

  @override
  String get wlStatusCalibrating => 'Kalibrace';

  @override
  String get wlStatusBelow => 'Pod obvyklým';

  @override
  String get wlStatusSteady => 'Stabilní';

  @override
  String get wlStatusBuilding => 'Budování';

  @override
  String get wlStatusPushing => 'Naplno';

  @override
  String get wlStatusOverreaching => 'Přetížení';

  @override
  String get wlLineCalibrating =>
      'Poznáváme tvůj obvyklý týden: trvá to 4 týdny a 8 tréninkových dní.';

  @override
  String get wlLineBelow => 'Méně než tvůj obvyklý týden.';

  @override
  String get wlLineSteady => 'Držíš si úroveň.';

  @override
  String get wlLineBuilding => 'O něco víc než obvykle: odtud přichází pokrok.';

  @override
  String get wlLinePushing => 'Velký týden; hlídej si spánek a Připravenost.';

  @override
  String get wlLineOverreaching => 'Daleko nad tvým obvyklým týdnem.';

  @override
  String wlLoadWeek(int points, String ratio) {
    String _temp0 = intl.Intl.pluralLogic(
      points,
      locale: localeName,
      other: '$points bodů za 7 dní · ×$ratio tvého obvyklého týdne',
      many: '$points bodů za 7 dní · ×$ratio tvého obvyklého týdne',
      few: '$points body za 7 dní · ×$ratio tvého obvyklého týdne',
      one: '1 bod za 7 dní · ×$ratio tvého obvyklého týdne',
    );
    return '$_temp0';
  }

  @override
  String wlLoadWeekPlain(int points) {
    String _temp0 = intl.Intl.pluralLogic(
      points,
      locale: localeName,
      other: '$points bodů za 7 dní',
      many: '$points bodů za 7 dní',
      few: '$points body za 7 dní',
      one: '1 bod za 7 dní',
    );
    return '$_temp0';
  }

  @override
  String wlUsualMark(int points) {
    return 'obvykle $points';
  }

  @override
  String wlLiftingPoints(int points) {
    return 'Posilování $points';
  }

  @override
  String wlCardioPoints(int points) {
    return 'Kardio $points';
  }

  @override
  String wlLastNight(String from, String to) {
    return 'Minulá noc $from – $to';
  }

  @override
  String get wlHrv => 'HRV';

  @override
  String get wlNightHr => 'Noční tep';

  @override
  String get wlBreathing => 'Dýchání';

  @override
  String get wlSpo2 => 'SpO₂';

  @override
  String get wlTemperature => 'Teplota';

  @override
  String get wlTimeAsleep => 'Doba spánku';

  @override
  String get wlBodyWeight => 'Tělesná váha';

  @override
  String get wlVo2max => 'VO₂ max';

  @override
  String get wlSteps => 'Kroky';

  @override
  String get wlActiveEnergy => 'Aktivní energie';

  @override
  String get wlTyped => 'zadáno';

  @override
  String get wlStrainLoadTitle => 'Námaha a zátěž';

  @override
  String wlScaleLine(int points, int reads) {
    return 'Tvůj obvyklý tréninkový den má bodů: $points. Podobný den tedy ukáže $reads.';
  }

  @override
  String get wlScaleDefault =>
      'Dokud nebude 6 tréninkových dní za 6 týdnů, používá Námaha stupnici 75: den se 75 body ukáže 63.';

  @override
  String get wlStrainInfo =>
      'Námaha je dnešní trénink v bodech zátěže: 3 za každou pracovní sérii, 1,5 za lehkou a každá minuta kardia podle tepové zóny. Přepočítává se na tvůj obvyklý tréninkový den, takže u většiny lidí podobný den ukáže asi 60.';

  @override
  String get wlLoadInfo =>
      'Tréninková zátěž je posledních 7 dní bodů zátěže proti tvému obvyklému týdnu, tedy posledním 6 týdnům ÷ 6. Popisuje týden; nic nepředpovídá.';

  @override
  String get wlSessions => 'Dnes';

  @override
  String wlHardSets(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count těžkých sérií × 3',
      many: '$count těžkých sérií × 3',
      few: '$count těžké série × 3',
      one: '1 těžká série × 3',
    );
    return '$_temp0';
  }

  @override
  String wlEasySets(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count lehkých sérií × 1,5',
      many: '$count lehkých sérií × 1,5',
      few: '$count lehké série × 1,5',
      one: '1 lehká série × 1,5',
    );
    return '$_temp0';
  }

  @override
  String wlZoneMinutes(int minutes, int zone, String weight) {
    return '$minutes min v zóně $zone × $weight';
  }

  @override
  String wlCardioMinutes(int minutes, String weight) {
    return '$minutes min × $weight';
  }

  @override
  String get wlLoadPoints => 'Body zátěže';

  @override
  String wlTotalPoints(int points) {
    return '= $points';
  }

  @override
  String get wlNoTraining => 'V tento den žádný trénink.';

  @override
  String wlLoadAgainst(int points, int usual) {
    String _temp0 = intl.Intl.pluralLogic(
      points,
      locale: localeName,
      other: '$points bodů za posledních 7 dní proti obvyklému týdnu ($usual).',
      many: '$points bodů za posledních 7 dní proti obvyklému týdnu ($usual).',
      few: '$points body za posledních 7 dní proti obvyklému týdnu ($usual).',
      one: '1 bod za posledních 7 dní proti obvyklému týdnu ($usual).',
    );
    return '$_temp0';
  }

  @override
  String get wlSixWeeks => '6 týdnů';

  @override
  String get wlBlocks => '7denní bloky';

  @override
  String get wlUsualWeek => 'Obvyklý týden';

  @override
  String get wlLifting => 'Posilování';

  @override
  String get wlCardio => 'Kardio';

  @override
  String get wlSetsPerMuscle => 'Série na sval';

  @override
  String get wlInProgress => 'v Pokroku';

  @override
  String get wlWorkout => 'Trénink';

  @override
  String get wlSorenessOverline => 'SVALOVKA';

  @override
  String wlRecovering(String muscles) {
    return 'Regeneruje se: $muscles';
  }

  @override
  String wlFromWorkouts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Z posledních $count tréninků',
      many: 'Z posledních $count tréninků',
      few: 'Z posledních $count tréninků',
      one: 'Z posledního tréninku',
    );
    return '$_temp0';
  }

  @override
  String get wlExportNote =>
      'Soubor obsahuje tvoje zdravotní data: spánek, srdce, check-iny a Připravenost.';

  @override
  String get wlInfo => 'Co je to?';

  @override
  String get ciOverline => 'CHECK-IN';

  @override
  String get ciPastOverline => 'PRO TENTO DEN ŽÁDNÝ CHECK-IN';

  @override
  String get ciThreeQuestions => 'Tři otázky';

  @override
  String get ciQuestion => 'Jak se dnes ráno cítíš?';

  @override
  String ciPastQuestion(String weekday) {
    return 'Jaké bylo ráno? ($weekday)';
  }

  @override
  String get ciBody => 'Jakou máš svalovku, odpočinutost a stres.';

  @override
  String get ciBodyNight =>
      'Jakou máš svalovku, odpočinutost a stres a kdy byl spánek.';

  @override
  String get ciCheckIn => 'Udělat check-in';

  @override
  String get ciNotToday => 'Dnes ne';

  @override
  String get ciAdd => 'Přidat check-in';

  @override
  String get ciLeaveEmpty => 'Nechat prázdné';

  @override
  String get ciSheetTitle => 'Ranní check-in';

  @override
  String get ciTodayTitle => 'Dnešní check-in';

  @override
  String ciAnsweredAt(String time) {
    return 'vyplněno $time';
  }

  @override
  String get ciChangeAnyTime => 'Dnes to můžeš kdykoli změnit.';

  @override
  String get ciLastNight => 'Minulá noc';

  @override
  String get ciClear => 'Vymazat';

  @override
  String get ciBedtime => 'Usnutí';

  @override
  String get ciWakeTime => 'Probuzení';

  @override
  String get ciSetTime => 'Nastavit';

  @override
  String get ciNightHint =>
      'Noc z hodinek chybí: přidej časy spánku, nebo to nech být.';

  @override
  String ciInBed(String time) {
    return '$time v posteli';
  }

  @override
  String get ciSleepQuality => 'Kvalita spánku';

  @override
  String get ciQualityLow => '1 špatná';

  @override
  String get ciQualityHigh => '5 skvělá';

  @override
  String get ciSoreness => 'Svalovka';

  @override
  String get ciSorenessLow => '1 žádná';

  @override
  String get ciSorenessHigh => '5 velmi silná';

  @override
  String get ciRested => 'Odpočinutost';

  @override
  String get ciRestedQuestion => 'Jak odpočatě se cítíš?';

  @override
  String get ciRestedLow => '1 bez energie';

  @override
  String get ciRestedHigh => '5 plno energie';

  @override
  String get ciStress => 'Stres';

  @override
  String get ciStressLow => '1 klid';

  @override
  String get ciStressHigh => '5 velký stres';

  @override
  String get ciHeart => 'Klidový tep nebo HRV';

  @override
  String get ciOptional => 'nepovinné';

  @override
  String get ciRestingHr => 'Klidový tep';

  @override
  String get ciBpm => 'tepů/min';

  @override
  String get ciHrv => 'HRV';

  @override
  String get ciMs => 'ms';

  @override
  String ciRange(int low, int high) {
    return '$low až $high';
  }

  @override
  String get ciSave => 'Uložit';

  @override
  String get ciConfirmTitle => 'Je to správně?';

  @override
  String ciConfirmShort(String from, String to, String length) {
    return 'Od $from do $to je $length spánku. Méně než hodina je vzácnost: zkontroluj čas probuzení.';
  }

  @override
  String ciConfirmLong(String from, String to, String length) {
    return 'Od $from do $to je $length spánku. Více než 14 hodin je vzácnost: zkontroluj čas usnutí.';
  }

  @override
  String get ciChange => 'Změnit';

  @override
  String get ciConfirmSave => 'Ano, uložit';

  @override
  String get ciAnswersTitle => 'Check-in z dnešního rána';

  @override
  String get ciPastAnswersTitle => 'Check-in z toho rána';

  @override
  String ciOfFive(int value) {
    return '$value z 5';
  }

  @override
  String get ciOfFiveSuffix => ' z 5';

  @override
  String ciNightLine(String from, String to, String length) {
    return 'Zapsaná noc $from – $to, $length v posteli';
  }

  @override
  String ciQualityLine(String answer) {
    return 'kvalita $answer';
  }

  @override
  String ciTypedHr(int bpm) {
    return 'Klidový tep $bpm tepů/min';
  }

  @override
  String ciTypedHrv(int ms) {
    return 'HRV $ms ms';
  }

  @override
  String ciYouSaid(String answer) {
    return 'Dnes ráno tvoje odpověď: $answer';
  }

  @override
  String get wlDailyCheckIn => 'Denní check-in';

  @override
  String get wlDailyCheckInHint =>
      'Svalovka, odpočinutost, stres: tři klepnutí každé ráno';

  @override
  String get wlCheckInShown => 'Check-in';

  @override
  String get wlCheckInShownHint => 'Odpovědi z dnešního rána';

  @override
  String wlSetUpBody(String store) {
    return 'Zapni to krok za krokem: co získáš, připojení $store, ranní check-in.';
  }

  @override
  String get wlSetUp => 'Nastavit Wellness';

  @override
  String get wlSetUpNote => 'Dříve nasbíraná data zůstanou, dokud je nesmažeš.';

  @override
  String wlDaysCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dní',
      many: '$count dní',
      few: '$count dny',
      one: '1 den',
    );
    return '$_temp0';
  }

  @override
  String wlCheckInsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count check-inů',
      many: '$count check-inů',
      few: '$count check-iny',
      one: '1 check-in',
    );
    return '$_temp0';
  }

  @override
  String wlStoredBoth(String days, String checkIns) {
    return 'Uloženo: $days a $checkIns';
  }

  @override
  String wlStoredOne(String what) {
    return 'Uloženo: $what';
  }

  @override
  String get wgWhatTitle => 'Trénuj podle své regenerace';

  @override
  String get wgWhatBody =>
      'Sore Today přečte tvoji noc a trénink a každé ráno ti řekne, jak moc zabrat.';

  @override
  String get wgWhatToday => 'Připravenost a svalovka na obrazovce Dnes';

  @override
  String get wgWhatTodayHint => 'Každé ráno, než začneš trénovat';

  @override
  String get wgWhatLighter =>
      'Ve slabší den Dnes nabídne stejné váhy, lehčí trénink nebo lehčí kardio';

  @override
  String get wgWhatLighterHint => 'Rozhoduješ ty a platí to jen pro ten den';

  @override
  String get wgWhatTab => 'Karta Wellness';

  @override
  String get wgWhatTabHint => 'Spánek, námaha, energie a tvoje trendy';

  @override
  String get wgTurnOn => 'Zapnout Wellness';

  @override
  String get wgNotNow => 'Teď ne';

  @override
  String get wgConnectBody =>
      'Hodinky nebo prsten už tvůj spánek zaznamenávají. Sore Today je přečte a ohodnotí tvoji noc i ráno.';

  @override
  String get wgReadSleep => 'Spánek';

  @override
  String get wgReadSleepHint => 'Fáze, doba spánku, usnutí';

  @override
  String get wgReadHeart => 'Variabilita tepu a noční tep';

  @override
  String get wgReadHeartHint => 'Proti tvé vlastní normě';

  @override
  String get wgReadBody => 'Dýchání, SpO₂ a teplota';

  @override
  String get wgReadBodyHint => 'Jen jako varování, nikdy jako plus';

  @override
  String get wgWrites => 'Zapisuje tvoje tréninky a tělesnou váhu';

  @override
  String get wgWritesHint => 'Stejně jako dnešní synchronizace';

  @override
  String wgConnectNote(String store) {
    return 'Jen čtení. Zůstane to v tomto telefonu, pokud účtu nepovolíš synchronizaci. Teď se zeptá $store.';
  }

  @override
  String get wgCheckInTitle => 'Dělej check-in každé ráno';

  @override
  String get wgCheckInBody =>
      'Svalovka, odpočinutost, stres: tři rychlé otázky. Tohle hodinky necítí.';

  @override
  String get wgCheckInNote =>
      'Nemáš hodinky? Check-in se zeptá i na časy spánku.';

  @override
  String get wgTurnOnCheckIn => 'Zapnout';

  @override
  String get wgDoneTitle => 'Wellness je zapnuté';

  @override
  String get wgDoneBody =>
      'Námaha a tréninková zátěž se teď počítají z tvých záznamů; noci a check-iny se ukládají ode dneška.';

  @override
  String get wgConnected => 'Připojeno';

  @override
  String get wgNotConnected => 'Nepřipojeno';

  @override
  String get wgMorningCheckIn => 'Ranní check-in';

  @override
  String get wgSorenessOnToday => 'Svalovka na obrazovce Dnes';

  @override
  String get wgTabAdded => 'Přidáno do lišty karet';

  @override
  String get wgWhere => 'Cokoli z toho změníš v Profil → Wellness.';

  @override
  String get wgNewOverline => 'NOVÉ';

  @override
  String get wgNewTitle => 'Nové: Wellness';

  @override
  String get wgNewBody =>
      'Každé ráno tu uvidíš bolavé svaly, denní check-in a na kartě Wellness námahu a tréninkovou zátěž.';

  @override
  String get wgSetItUp => 'Nastavit';

  @override
  String get wgNewNote => 'Asi minuta. Později: Profil → Wellness.';

  @override
  String get slGreat => 'Skvělé';

  @override
  String get slGood => 'Dobré';

  @override
  String get slFair => 'Ucházející';

  @override
  String get slPoor => 'Slabé';

  @override
  String get slTimeAsleep => 'Doba spánku';

  @override
  String get slEfficiency => 'Efektivita';

  @override
  String get slContinuity => 'Souvislost';

  @override
  String get slDeepSleep => 'Hluboký spánek';

  @override
  String get slRemSleep => 'REM spánek';

  @override
  String get slDip => 'Pokles tepu';

  @override
  String get slBedtimeConsistency => 'Pravidelnost usínání';

  @override
  String slWeight(String weight) {
    return '× $weight %';
  }

  @override
  String get slDeep => 'Hluboký';

  @override
  String get slRem => 'REM';

  @override
  String get slLight => 'Lehký';

  @override
  String get slAwake => 'Vzhůru';

  @override
  String get slLoggedByYou => 'Zapsáno tebou';

  @override
  String slAsleepNeeded(String needed) {
    return 'spánku · potřeba $needed';
  }

  @override
  String slInBedNeeded(String needed) {
    return 'v posteli · potřeba $needed';
  }

  @override
  String slTonight(String time) {
    return 'Dnes v noci: $time';
  }

  @override
  String slDebt(String time) {
    return 'Dluh $time';
  }

  @override
  String slOfNeeded(String asleep, String needed) {
    return '$asleep z potřebných $needed';
  }

  @override
  String slInBedOfNeeded(String inBed, String needed) {
    return '$inBed v posteli z potřebných $needed';
  }

  @override
  String slEfficiencyValue(int percent) {
    return '$percent % času v posteli';
  }

  @override
  String slAwakenings(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count probuzení',
      many: '$count probuzení',
      few: '$count probuzení',
      one: '1 probuzení',
      zero: 'Bez probuzení',
    );
    return '$_temp0';
  }

  @override
  String slOf(String value, String target) {
    return '$value z $target';
  }

  @override
  String slDipValue(int percent, int day, int night) {
    return '$percent %: $day tepů/min ve dne, $night v noci';
  }

  @override
  String slAsleepAt(String time) {
    return 'Usnutí v $time';
  }

  @override
  String slInBedAt(String time) {
    return 'V posteli od $time';
  }

  @override
  String slNoUsualBedtime(String at) {
    return '$at. Obvyklý čas potřebuje 3 noci v týdnu';
  }

  @override
  String slAtUsual(String at, String usual) {
    return '$at, obvykle $usual';
  }

  @override
  String slAfterUsual(String at, int minutes, String usual) {
    return '$at, o $minutes min později než obvykle ($usual)';
  }

  @override
  String slBeforeUsual(String at, int minutes, String usual) {
    return '$at, o $minutes min dřív než obvykle ($usual)';
  }

  @override
  String get slMissingStages =>
      'Pro tuto noc nejsou zaznamenané fáze, takže hluboký a REM spánek se vynechávají.';

  @override
  String get slMissingDip =>
      'Bez tepu z předchozího dne se pokles tepu vynechává.';

  @override
  String get slMissingBedtime =>
      'Pravidelnost usínání začne, až budou data ze 3 z posledních 7 nocí.';

  @override
  String get slMissingRest => 'Ostatní části se počítají víc.';

  @override
  String get slQuality => 'Kvalita';

  @override
  String slYouSaid(int quality) {
    return 'Tvoje hodnocení: $quality z 5';
  }

  @override
  String get slBedtime => 'Usnutí';

  @override
  String get slToday => 'Dnes';

  @override
  String slBankShort(String time) {
    return 'za posledních 7 nocí chybí $time';
  }

  @override
  String slBankAhead(String time) {
    return 'za posledních 7 nocí $time navíc';
  }

  @override
  String get slBankEven => 'Za posledních 7 nocí vyrovnáno';

  @override
  String get slBankCaption =>
      'Minuty proti tvému cíli, nejnovější vpravo. Nedávné noci se počítají nejvíc; dluh se splácí několik nocí.';

  @override
  String slPlus(String time) {
    return '+ $time';
  }

  @override
  String get slYourGoal => 'Tvůj cíl';

  @override
  String get slForTraining => 'Za trénink toho dne';

  @override
  String slPoints(int points) {
    String _temp0 = intl.Intl.pluralLogic(
      points,
      locale: localeName,
      other: '$points bodů',
      many: '$points bodů',
      few: '$points body',
      one: '1 bod',
    );
    return '$_temp0';
  }

  @override
  String get slPayingBack => 'Splácení dluhu';

  @override
  String slQuarterOf(String time) {
    return 'čtvrtina z $time';
  }

  @override
  String get slChangeGoal => 'Změnit cíl spánku';

  @override
  String get slLast14 => 'Posledních 14 nocí';

  @override
  String slGoal(String goal) {
    return 'cíl $goal';
  }

  @override
  String get slBank => 'Spánková banka';

  @override
  String get slNeededTonight => 'Potřebný spánek dnes v noci';

  @override
  String get slNeededAfter => 'Potřebný spánek další noc';

  @override
  String get slStages => 'Fáze';

  @override
  String get slContributors => 'Co přispívá';

  @override
  String get slLastNight => 'Minulá noc';

  @override
  String get slInfo =>
      'Spánek hodnotí tvůj hlavní spánek na stupnici do 100 proti tomu, kolik spánku potřebuješ: doba spánku, efektivita, probuzení, hluboký a REM spánek, o kolik klesl tep a jak blízko obvyklému času šlo usnutí. Noc zapsaná v check-inu se hodnotí podle délky, tvého hodnocení kvality a času usnutí.';

  @override
  String get slAsleep => 'spánku';

  @override
  String get slInBed => 'v posteli';

  @override
  String slQualityOf(int quality) {
    return '$quality z 5';
  }

  @override
  String get slQualityLabel => 'kvalita';

  @override
  String get slChangeNight => 'Změnit čas usnutí nebo probuzení';

  @override
  String get slLoggedNote =>
      'Bez hodinek nebo prstenu nejsou fáze, efektivita ani pokles tepu. Noc zaznamenaná hodinkami vždy nahradí tu, kterou zapíšeš.';

  @override
  String get slLoggedCaption =>
      'Zapsaná noc se do potřebného spánku a spánkové banky počítá stejně jako změřená.';

  @override
  String get slNeedsWatchOrCheckIn => 'Potřebuje hodinky nebo check-in';

  @override
  String get rdOverline => 'PŘIPRAVENOST';

  @override
  String get rdHigh => 'Vysoká';

  @override
  String get rdModerate => 'Střední';

  @override
  String get rdLow => 'Nízká';

  @override
  String get rdFromWatch => 'Z hodinek';

  @override
  String get rdFromCheckIn => 'Z check-inu';

  @override
  String get rdFromBoth => 'Z hodinek a check-inu';

  @override
  String get rdLearningNormal => 'Poznáváme tvoji normu';

  @override
  String rdChipHrv(int value) {
    return 'HRV $value';
  }

  @override
  String rdChipNightHr(int value) {
    return 'Noční tep $value';
  }

  @override
  String rdChipSleep(int score) {
    return 'Spánek $score';
  }

  @override
  String get rdAddFeel => 'Přidej, jak se cítíš';

  @override
  String get rdAddFeelBody => 'Tři klepnutí; Připravenost s tím počítá.';

  @override
  String get rdLineBodySignals =>
      'Několik signálů je mimo tvoji normu. Lehčí den může pomoct.';

  @override
  String rdLineLowHard(String name) {
    return 'Připravenost je nízká a $name je těžký trénink.';
  }

  @override
  String get rdLineLow =>
      'Připravenost je dnes nízká. Lehčí den ti může prospět.';

  @override
  String get rdLineOverreaching =>
      'Velmi velký tréninkový týden: daleko nad obvyklým.';

  @override
  String rdLineSleepDebt(String time) {
    return 'Tento týden ti chybí $time spánku.';
  }

  @override
  String get rdLineBouncedBack => 'Po dvou slabších dnech zase Vysoká.';

  @override
  String get rdLineModerateHold =>
      'Připravenost je trochu nízká. Dnes bude dobré nechat váhy stejné.';

  @override
  String rdLineModerate(String name) {
    return 'Připravenost je střední. $name podle plánu.';
  }

  @override
  String get rdLineModerateCardio =>
      'Připravenost je střední. Kardio podle plánu.';

  @override
  String get rdLineModerateFree => 'Připravenost je střední. Běžný den.';

  @override
  String rdLineHigh(String name) {
    return 'Připravenost je vysoká. Dobrý den na $name.';
  }

  @override
  String get rdLineHighFree => 'Připravenost je vysoká. Užij si den.';

  @override
  String get rdLighterTitle => 'Dnes lehčeji?';

  @override
  String get rdRestTitle => 'Dnes volněji?';

  @override
  String get rdLighterBody =>
      'O sérii méně u cviků se třemi a více, o opakování v rezervě víc tam, kde plán určuje RIR, bez přidané váhy a lehčí kardio. Jen pro dnešek.';

  @override
  String get rdRestBody =>
      'Dnes si odpočiň, nebo trénink nech a zlehči ho. Plán zůstává, jak je.';

  @override
  String get rdGoLighter => 'Zlehčit';

  @override
  String get rdMoveIt => 'Přesunout';

  @override
  String get rdAsPlanned => 'Trénovat podle plánu';

  @override
  String get rdRestToday => 'Dnes odpočívat';

  @override
  String rdChoseLighter(String name) {
    return '$name: dnes lehčeji.';
  }

  @override
  String get rdChoseMoved => 'Přesunuto na zítra.';

  @override
  String get rdChoseRestOnly => 'Dnes odpočinek.';

  @override
  String rdChoseRest(String name) {
    return 'Dnes odpočinek. $name zůstává v plánu.';
  }

  @override
  String rdLighterNotice(String name) {
    return '$name: pro dnešek zlehčeno';
  }

  @override
  String rdMovedNotice(String name) {
    return '$name: přesunuto na zítra';
  }

  @override
  String get rdRestNotice => 'Den volna zapsán';

  @override
  String get rdCantMove => 'Tento den nejde přesunout na zítra';

  @override
  String get rdHoldTitle => 'Nechat dnes stejné váhy?';

  @override
  String get rdHoldBody =>
      'U všech cviků stejné váhy jako minule. Série, opakování a kardio podle plánu. Jen pro dnešek.';

  @override
  String get rdKeepWeights => 'Nechat váhy';

  @override
  String get rdCardioTitle => 'Dnes lehčí kardio?';

  @override
  String rdCardioBody(String name) {
    return '$name v lehkém tempu (zóna 2) a asi o čtvrtinu kratší. Jen pro dnešek.';
  }

  @override
  String get rdMakeEasier => 'Udělat lehčí';

  @override
  String get rdAsPlannedShort => 'Podle plánu';

  @override
  String get rdNoteLearning => 'Tvoji normu ještě poznáváme.';

  @override
  String get rdNoteCheckIn => 'Z tvého check-inu.';

  @override
  String rdHeldNotice(String name) {
    return '$name: váhy pro dnešek beze změny';
  }

  @override
  String get rdCardioNotice => 'Kardio pro dnešek zlehčeno';

  @override
  String rdChoseHold(String name) {
    return '$name: stejné váhy jako minule, jen dnes.';
  }

  @override
  String rdChoseCardio(String name) {
    return '$name: dnes volněji.';
  }

  @override
  String get rdHeldChip => 'Váhy beze změny';

  @override
  String get rdEasierChip => 'Dnes volněji';

  @override
  String get wlGroupTraining => 'Trénink';

  @override
  String get rdApplies => 'Použití změn';

  @override
  String get rdAppliesAsk => 'Ptát se každý den';

  @override
  String get rdAppliesAuto => 'Automaticky';

  @override
  String get rdAppliesAutoHint => 'Až poznáme tvoji normu';

  @override
  String get rdAppliesSheetBody =>
      'Když Připravenost navrhne stejné váhy nebo lehčí trénink.';

  @override
  String get rdAppliesAskBody =>
      'Obrazovka Dnes se zeptá jednou; vybereš si. Platí to jen ten den.';

  @override
  String get rdAppliesAutoBody =>
      'Použije se, když začneš první trénink dne, s možností Vrátit. Až poznáme tvoji normu (21 nocí); do té doby se Dnes ptá.';

  @override
  String rdWorkoutHold(int score) {
    return 'Připravenost $score · dnes stejné váhy jako minule.';
  }

  @override
  String rdWorkoutLighter(int score) {
    return 'Připravenost $score · dnes lehčeji: o sérii méně, bez přidané váhy.';
  }

  @override
  String get rdWorkoutHoldPlain => 'Dnes stejné váhy jako minule.';

  @override
  String get rdWorkoutLighterPlain =>
      'Dnes lehčeji: o sérii méně, bez přidané váhy.';

  @override
  String rdWorkoutEasier(int score) {
    return 'Připravenost $score · dnes lehčí kardio: zóna 2, asi o čtvrtinu kratší.';
  }

  @override
  String get rdWorkoutEasierPlain =>
      'Dnes lehčí kardio: zóna 2, asi o čtvrtinu kratší.';

  @override
  String rdEasedIntervals(int rounds, String work, String main, int zone) {
    return 'Dnes lehčí kardio: místo intervalů $rounds × $work rovnoměrně $main v zóně $zone.';
  }

  @override
  String rdEasedShorter(int zone, String after, String before) {
    return 'Dnes lehčí kardio: zóna $zone, $after místo $before.';
  }

  @override
  String rdEasedWhy(int score, String change) {
    return 'Připravenost $score · $change';
  }

  @override
  String rdEasedTitle(int zone) {
    return 'Rovnoměrně · zóna $zone';
  }

  @override
  String get rdKeepOriginal => 'Nechat původní';

  @override
  String rdAutoHeldNotice(String name, int score) {
    return '$name: Připravenost $score, váhy beze změny';
  }

  @override
  String rdAutoLighterNotice(String name, int score) {
    return '$name: Připravenost $score, zlehčeno';
  }

  @override
  String rdAutoEasierNotice(String name, int score) {
    return '$name: Připravenost $score, lehčí kardio';
  }

  @override
  String get rdLighterChip => 'Dnes lehčeji';

  @override
  String rdSubtitle(String date, String from, String to) {
    return '$date · minulá noc $from – $to';
  }

  @override
  String get rdWentIntoIt => 'Co se do toho počítá';

  @override
  String get rdPartHrv => 'Variabilita tepu';

  @override
  String get rdPartNightHr => 'Noční tep';

  @override
  String get rdPartSleep => 'Spánek';

  @override
  String get rdPartBody => 'Tělo';

  @override
  String rdWeight(int percent) {
    return '× $percent %';
  }

  @override
  String get rdPts => 'b.';

  @override
  String rdAdds(String points) {
    return 'přidává $points';
  }

  @override
  String rdHrvValue(int ms, String kind, int low, int high) {
    return '$ms ms $kind · norma $low–$high ms';
  }

  @override
  String rdHrValue(int bpm, int low, int high) {
    return '$bpm tepů/min · norma $low–$high tepů/min';
  }

  @override
  String get rdTyped => 'zadáno';

  @override
  String rdSleepValue(int score, String band) {
    return 'Skóre spánku $score · $band';
  }

  @override
  String rdBodyValue(int rested, int soreness, int stress) {
    return 'Check-in: odpočinutost $rested, svalovka $soreness, stres $stress';
  }

  @override
  String get rdChange => 'Změnit';

  @override
  String get rdLeftOut => 'vynecháno';

  @override
  String get rdNoHrvShared => 'Tvoje zařízení nesdílí HRV';

  @override
  String get rdNoHeart => 'Z minulé noci chybí data o srdci';

  @override
  String get rdCheckInOff => 'Denní check-in je vypnutý';

  @override
  String get rdNoCheckIn => 'Pro tento den není check-in';

  @override
  String get rdNoSleepScore => 'Z minulé noci chybí skóre spánku';

  @override
  String rdTotalPlain(String exact) {
    return '$exact, bez varování';
  }

  @override
  String rdTotalMinus(String exact, String off) {
    return '$exact – $off';
  }

  @override
  String rdPenaltyLine(String points, int strain) {
    return '$points dolů za včerejší Námahu $strain, protože chybí data o srdci.';
  }

  @override
  String get rdWarnings => 'Varování';

  @override
  String rdWarningsOff(String points) {
    return '–$points b.';
  }

  @override
  String get rdNoneLastNight => 'Minulou noc žádná';

  @override
  String get rdNoneBody =>
      'Dýchání, teplota a SpO₂ zůstaly v tvé normě. Varování body jen ubírají.';

  @override
  String rdBreathing(String value) {
    return 'Dýchání $value/min';
  }

  @override
  String rdTemperatureAbove(String value) {
    return 'Teplota $value °C nad tvým průměrem';
  }

  @override
  String rdSpo2(String value) {
    return 'SpO₂ $value %';
  }

  @override
  String rdNormalRange(String low, String high) {
    return 'norma $low–$high';
  }

  @override
  String get rdNoHrvNote => 'Podle tepu a spánku. Tvoje zařízení nesdílí HRV.';

  @override
  String get rdLast30 => 'Posledních 30 dní';

  @override
  String rdAverage(int score) {
    return 'průměr $score';
  }

  @override
  String get rdLegendHigh => 'Vysoká 67+';

  @override
  String get rdLegendModerate => 'Střední 34–66';

  @override
  String get rdLegendLow => 'Nízká pod 34';

  @override
  String get rdNoScore =>
      'Pro tento den není Připravenost. Potřebuje data o srdci s několika týdny nocí, nebo ranní check-in.';

  @override
  String get rdInfo =>
      'Připravenost říká, jak je dnes ráno tvoje tělo zregenerované proti tvé vlastní normě, od 1 do 100: variabilita tepu, noční tep, skóre posledního spánku a check-in, každé se svou vahou. Dýchání, teplota a SpO₂ mimo normu body ubírají; nikdy nejde o lékařskou radu.';

  @override
  String rdTodaysRange(int low, int high) {
    return 'Dnešní rozsah $low–$high';
  }

  @override
  String rdTodaysRangeUpTo(int high) {
    return 'Dnešní rozsah do $high';
  }

  @override
  String rdPlanInRange(int strain) {
    return 'Plán: asi $strain · v rozsahu';
  }

  @override
  String rdPlanAbove(int strain) {
    return 'Plán: asi $strain · nad dnešním rozsahem';
  }

  @override
  String rdPlanUnder(int strain) {
    return 'Plán: asi $strain · pod rozsahem';
  }

  @override
  String rdPlanPlain(int strain) {
    return 'Dnešní plán: asi $strain';
  }

  @override
  String get rdLinePushingNotRecovering =>
      'Velký týden a regenerace za ním zaostává.';

  @override
  String get rdLineOverreachingNotRecovering =>
      'Daleko nad obvyklým týdnem a regenerace za ním zaostává.';

  @override
  String get rdOnToday => 'Připravenost';

  @override
  String get rdOnTodayHint => 'Nebo karta check-inu, dokud neodpovíš';

  @override
  String get rdAdjusts => 'Připravenost upravuje trénink';

  @override
  String get rdAdjustsHint =>
      'Ve slabší den nabídne stejné váhy nebo lehčí trénink';

  @override
  String get enEnergy => 'Energie';

  @override
  String get enNeeds => 'Potřebuje Připravenost a čas probuzení';

  @override
  String get enCheckInAndStress => 'Check-in a stres';

  @override
  String get enCheckInAndStressHint =>
      'Odpovědi z dnešního rána a křivka stresu';

  @override
  String get enEstimate => 'Odhad';

  @override
  String get enNow => 'teď';

  @override
  String get enByTonight => 'do večera';

  @override
  String enCaption(int readiness, String bedtime) {
    return 'Začíná na Připravenosti $readiness. Do večera: po odcvičeném i ještě naplánovaném tréninku, v tvém obvyklém čase usnutí, $bedtime.';
  }

  @override
  String enCaptionDone(int readiness, String bedtime) {
    return 'Začíná na Připravenosti $readiness. Do večera: po dosavadní dnešní aktivitě, v tvém obvyklém čase usnutí, $bedtime.';
  }

  @override
  String enCaptionNoBedtime(int readiness) {
    return 'Začíná na Připravenosti $readiness. Do večera se ukáže, až 3 noci dají obvyklý čas usnutí.';
  }

  @override
  String get enInfoIntro =>
      'Odhad toho, kolik ti právě zbývá v nádrži. Den začíná na tvé Připravenosti a klesá kvůli čtyřem věcem:';

  @override
  String get enInfoReadiness => 'Dnešní ranní Připravenost';

  @override
  String get enInfoReadinessSub => 'začátek';

  @override
  String get enInfoTraining => 'Dosavadní trénink';

  @override
  String enInfoTrainingSub(int strain) {
    return 'Námaha $strain × 0,45';
  }

  @override
  String get enInfoStress => 'Stres';

  @override
  String enInfoStressSub(int answer) {
    return 'odpověď $answer: body ubírá až od 3';
  }

  @override
  String get enInfoStressNone => 'dnes bez check-inu: nic se neubralo';

  @override
  String get enInfoAwake => 'Hodiny vzhůru';

  @override
  String enInfoAwakeSub(String hours) {
    return '$hours h: 2,5 za hodinu po prvních 8';
  }

  @override
  String enInfoNow(String time) {
    return 'Teď, $time';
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
    return 'Do večera je stejný výpočet v tvém obvyklém čase usnutí, $bedtime, s Námahou za to, co je odcvičené a co je ještě v plánu: Námaha $strain, tedy $value.';
  }

  @override
  String enInfoTonightDone(String bedtime, int strain, int value) {
    return 'Do večera je stejný výpočet v tvém obvyklém čase usnutí, $bedtime, s Námahou za dosavadní dnešní aktivitu: Námaha $strain, tedy $value.';
  }

  @override
  String get enInfoTonightNone =>
      'Do večera je stejný výpočet v tvém obvyklém čase usnutí. Potřebuje alespoň 3 noci s časem usnutí.';

  @override
  String get enInfoFoot => 'Odhad, ne měření.';

  @override
  String get enGotIt => 'Rozumím';

  @override
  String get enInfoLabel => 'O Energii';

  @override
  String get stTitle => 'Stres, 14 dní';

  @override
  String stAverage(String value) {
    return 'průměr $value · 1 klid, 5 velký stres';
  }

  @override
  String get stToday => 'Dnes';

  @override
  String stChartLabel(int count, String average) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Stres za 14 dní: $count odpovědí, průměr $average',
      many: 'Stres za 14 dní: $count odpovědí, průměr $average',
      few: 'Stres za 14 dní: $count odpovědi, průměr $average',
      one: 'Stres za 14 dní: 1 odpověď, průměr $average',
    );
    return '$_temp0';
  }

  @override
  String get enNeedsCheckIn => 'Potřebuje check-in';

  @override
  String get bmRestingHr => 'Klidový tep';

  @override
  String get bmHrvTitle => 'Variabilita tepu';

  @override
  String get bmBreathingTitle => 'Dechová frekvence';

  @override
  String get bmTyped => 'zadáno';

  @override
  String get bmLogged => 'zapsáno';

  @override
  String get bmFromCheckIn => 'Zadáno v ranním check-inu';

  @override
  String bmSubHrv(String kind) {
    return '$kind, během spánku';
  }

  @override
  String get bmSubResting => 'Klidový tep ze zdravotních dat';

  @override
  String get bmSubNight => 'Během spánku';

  @override
  String get bmSubTemperatureDeviation =>
      'Během spánku, proti vlastní normě zařízení';

  @override
  String get bmSubAsleep => 'Hlavní spánek každé noci';

  @override
  String get bmSubHealthStore => 'Ze zdravotních dat';

  @override
  String get bmAboutTitle => 'O tomto čísle';

  @override
  String get bmAboutHrv =>
      'HRV se noc od noci mění podle spánku, tréninku, cestování a stresu; trend řekne víc než jedna noc. Apple Health zaznamenává SDNN a Android RMSSD, proto ho porovnávej jen se svým.';

  @override
  String get bmAboutNightHr =>
      'Tvůj průměrný tep ve spánku, nebo klidový tep, když ho noc nemá. Pár tepů nad normou často znamená těžký den, pozdní jídlo nebo krátkou noc.';

  @override
  String get bmAboutBreathing =>
      'Počet dechů za minutu ve spánku, u většiny lidí stálé číslo. Noc výrazně nad normou řekne víc než číslo samo.';

  @override
  String get bmAboutSpo2 =>
      'Kolik kyslíku nese krev ve spánku, jak ho měří hodinky. Noc od noci se mění málo, proto ho porovnávej s vlastní normou.';

  @override
  String get bmAboutTemperature =>
      'Tvoje teplota ve spánku, jak ji měří hodinky. Malé změny proti vlastní normě řeknou víc než číslo samo.';

  @override
  String get bmAboutAsleep =>
      'Doba hlavního spánku každé noci, z hodinek nebo z noci, kterou zapíšeš. Označí se jen pod 90 % spánku, který byl tu noc potřeba.';

  @override
  String get bmAboutVo2max =>
      'Odhad tvé aerobní kondice, který hodinky dělají z chůze, běhů a tepu. Mění se pomalu, během týdnů kardia.';

  @override
  String get bmAboutSteps =>
      'Kroky každého dne podle zdravotních dat. Dny se hodně liší, takže průměr řekne víc než jeden den.';

  @override
  String get bmAboutActiveEnergy =>
      'Energie spálená pohybem, bez klidové, podle zdravotních dat. Dny se hodně liší, takže průměr řekne víc než jeden den.';

  @override
  String bmSevenDay(String value) {
    return '7 dní: $value';
  }

  @override
  String bmNeeded(String value) {
    return 'potřeba $value';
  }

  @override
  String bmNormal(String range) {
    return 'norma $range';
  }

  @override
  String bmNoNormalYet(int nights) {
    String _temp0 = intl.Intl.pluralLogic(
      nights,
      locale: localeName,
      other: 'Zatím bez normy · $nights ze 7 dní',
      many: 'Zatím bez normy · $nights ze 7 dní',
      few: 'Zatím bez normy · $nights ze 7 dní',
      one: 'Zatím bez normy · 1 ze 7 dní',
    );
    return '$_temp0';
  }

  @override
  String bmSpanDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dní',
      many: '$count dní',
      few: '$count dny',
      one: '1 den',
    );
    return '$_temp0';
  }

  @override
  String bmSpanMonths(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count měsíců',
      many: '$count měsíců',
      few: '$count měsíce',
      one: '1 měsíc',
    );
    return '$_temp0';
  }

  @override
  String get bmNoValues => 'V tomto rozsahu nejsou žádné hodnoty.';

  @override
  String get bmLatest => 'poslední';

  @override
  String get bmAverage => 'průměr';

  @override
  String get bmLowest => 'nejnižší';

  @override
  String get bmHighest => 'nejvyšší';

  @override
  String get bmDays => 'dní';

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
          '$count dní s hodnotou, průměr $average, nejnižší $lowest, nejvyšší $highest',
      many:
          '$count dní s hodnotou, průměr $average, nejnižší $lowest, nejvyšší $highest',
      few:
          '$count dny s hodnotou, průměr $average, nejnižší $lowest, nejvyšší $highest',
      one:
          '1 den s hodnotou, průměr $average, nejnižší $lowest, nejvyšší $highest',
    );
    return '$_temp0';
  }

  @override
  String get bmLegendWeek =>
      'Jeden sloupec za týden: průměr jeho dní, týdny počítané zpět od posledního';

  @override
  String get bmLegendNormal =>
      'Tvoje norma v daný den: průměr ± 1 směr. odch. z předchozích 60 dní';

  @override
  String get bmLegendNeeded => 'Od 90 % spánku potřebného tu noc';

  @override
  String get bmLegendWorse => 'Mimo normu, na horší straně';

  @override
  String bmSevenDayAverage(String value) {
    return 'průměr 7 dní $value';
  }

  @override
  String get bmInRange => 'V tvé normě';

  @override
  String get bmBelowNormal => 'Pod tvou normou';

  @override
  String get bmAboveNormal => 'Nad tvou normou';

  @override
  String get bmEnoughSleep => 'Dost spánku';

  @override
  String get bmShortOfSleep => 'Méně spánku, než je potřeba';

  @override
  String get baTitle => 'Biologický věk';

  @override
  String get baEstimate => 'Odhad';

  @override
  String get baSubtitle => 'Odhad podle spánku, srdce a tréninkových návyků';

  @override
  String get baYears => 'let';

  @override
  String get baYr => 'l.';

  @override
  String baYourAge(int age) {
    return 'tvůj věk $age';
  }

  @override
  String baUnderAge(String gap, int age) {
    return '$gap l. pod tvým věkem ($age)';
  }

  @override
  String baOverAge(String gap, int age) {
    return '$gap l. nad tvým věkem ($age)';
  }

  @override
  String baSameAsAge(int age) {
    return 'stejný jako tvůj věk ($age)';
  }

  @override
  String get baCardFoot =>
      'Podle spánku, srdce a tréninkových návyků za posledních 30 dní.';

  @override
  String baTooLittle(int nights, int needed) {
    String _temp0 = intl.Intl.pluralLogic(
      nights,
      locale: localeName,
      other:
          'Na odhad je zatím málo dat: $nights z $needed dní s hodnotou spánku.',
      many:
          'Na odhad je zatím málo dat: $nights z $needed dní s hodnotou spánku.',
      few:
          'Na odhad je zatím málo dat: $nights z $needed dní s hodnotou spánku.',
      one: 'Na odhad je zatím málo dat: 1 z $needed dní s hodnotou spánku.',
      zero:
          'Na odhad je zatím málo dat: potřebuje dny s hodnotou spánku, celkem $needed.',
    );
    return '$_temp0';
  }

  @override
  String get baNeedsBirthYear =>
      'Potřebuje rok narození. Přidej ho tam, kde nastavuješ tepové zóny.';

  @override
  String get baNeedsBirthYearBody =>
      'Potřebuje rok narození. Přidej ho v Profilu, v části Tělo.';

  @override
  String get baNeedsBirthYearShort => 'Potřebuje rok narození';

  @override
  String get baAddBirthYear => 'Přidat rok narození';

  @override
  String baHabitsRead(String gap) {
    return 'Výsledek tvých návyků: $gap.';
  }

  @override
  String baBuiltFrom(String nights, String heart, String checkIns) {
    return 'Z posledních 30 dní: $nights, $heart, $checkIns; trénink za posledních 14 dní.';
  }

  @override
  String baNights(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count nocí',
      many: '$count nocí',
      few: '$count noci',
      one: '1 noc',
    );
    return '$_temp0';
  }

  @override
  String baHeartDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dní dat o srdci',
      many: '$count dní dat o srdci',
      few: '$count dny dat o srdci',
      one: '1 den dat o srdci',
    );
    return '$_temp0';
  }

  @override
  String baCheckIns(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count check-inů',
      many: '$count check-inů',
      few: '$count check-iny',
      one: '1 check-in',
    );
    return '$_temp0';
  }

  @override
  String get baWhatMoves => 'Co ho mění';

  @override
  String get baWillUse => 'Co se použije';

  @override
  String get baLeftOut => 'vynecháno';

  @override
  String get baActivity => 'Aktivita';

  @override
  String get baStrength => 'Silový trénink';

  @override
  String get baStress => 'Stres';

  @override
  String baSleepInput(String hours) {
    return '$hours h za noc';
  }

  @override
  String baSleepInRange(String hours) {
    return '$hours h za noc, mezi 7 a 9';
  }

  @override
  String baHeartInput(String bpm) {
    return '$bpm tepů/min, průměr 30 dní';
  }

  @override
  String baHrvInput(String ms, String expected, int age) {
    return '$ms ms proti očekávaným $expected ve věku $age';
  }

  @override
  String baActivityInput(String minutes) {
    return '$minutes min tréninku týdně';
  }

  @override
  String baStrengthInput(String days) {
    return 'Dny posilování v týdnu: $days';
  }

  @override
  String get baStrengthOne => '1 den posilování v týdnu';

  @override
  String get baStrengthNone => 'Za posledních 14 dní žádné posilování';

  @override
  String baStressInput(String value) {
    return 'Průměr check-inů $value';
  }

  @override
  String get baNeedsSleep => 'Potřebuje 7 nocí z hodinek nebo check-inu';

  @override
  String get baNeedsHeart =>
      'Potřebuje hodinky nebo klidový tep zadaný v check-inu';

  @override
  String get baNeedsHrv => 'Potřebuje hodinky nebo HRV zadané v check-inu';

  @override
  String get baNeedsStress => 'Potřebuje check-in';

  @override
  String get baNotEnough => 'Na odhad je zatím málo dat';

  @override
  String baNotEnoughBody(int needed, int have) {
    String _temp0 = intl.Intl.pluralLogic(
      have,
      locale: localeName,
      other:
          'Potřebuje dny s hodnotou spánku, alespoň $needed. Zatím máš $have.',
      many:
          'Potřebuje dny s hodnotou spánku, alespoň $needed. Zatím máš $have.',
      few: 'Potřebuje dny s hodnotou spánku, alespoň $needed. Zatím máš $have.',
      one: 'Potřebuje dny s hodnotou spánku, alespoň $needed. Zatím máš 1.',
      zero:
          'Potřebuje dny s hodnotou spánku, alespoň $needed. Zatím nemáš žádný: připoj zdravotní data, nebo zapiš noc v ranním check-inu.',
    );
    return '$_temp0';
  }

  @override
  String get baCheckInEachMorning => 'Dělej check-in každé ráno';

  @override
  String get baNotMedical =>
      'Není to lékařský údaj. Ukazuje, jak se mění tvoje návyky; o tvém zdraví nic neříká.';

  @override
  String get baInfo =>
      'Tvůj věk podle kalendáře plus nebo minus pár let za každý návyk: spánek, klidový tep, HRV na tvůj věk, minuty tréninku, dny posilování a stres z check-inů, nejvýš 12 let na obě strany. Je to odhad z návyků posledních týdnů, ne měření.';

  @override
  String get accountWhatSyncs => 'Co se synchronizuje';

  @override
  String get accountWhatSyncsBody =>
      'Když máš přihlášený účet: tréninky včetně tepu z kardia, rutiny, programy, plány, cviky, posilovny, poznámky, nastavení, rok narození, tělesná váha a míry.';

  @override
  String accountWhatSyncsHealth(String covers) {
    return 'Jen když to zapneš: zdravotní data. $covers.';
  }

  @override
  String get accountHealthSync => 'Synchronizovat zdravotní data';

  @override
  String get accountHealthSyncCovers =>
      'Spánek, tep, HRV, dýchání, okysličení krve, teplota, kroky, aktivní energie, VO₂ max, skóre a check-iny';

  @override
  String get accountHealthAskTitle => 'Synchronizovat i zdravotní data?';

  @override
  String accountHealthAskBody(String store) {
    return 'Tvoje další zařízení a web je pak můžou zobrazit. Jde o spánek, tep, HRV, dýchání, okysličení krve, teplotu, kroky, aktivní energii a VO₂ max ze zdroje $store, tvoje skóre a ranní check-iny; ukládají se do tvého účtu. Kdykoli to změníš v Profilu.';
  }

  @override
  String get accountHealthAskNo => 'Nechat v tomto telefonu';

  @override
  String get accountHealthOffTitle => 'Zdravotní data se už nesynchronizují';

  @override
  String get accountHealthOffBody =>
      'Co už ve tvém účtu je, tam zůstane. Smažeš to v Profil → Wellness klepnutím na Smazat data Wellness. Smaže se to i v tomto telefonu.';

  @override
  String get accountHealthOffOpen => 'Přejít na Wellness';

  @override
  String get fcRow => 'Zaměření appky';

  @override
  String get fcWorkouts => 'Tréninky';

  @override
  String get fcWorkoutsAndWellness => 'Tréninky + Wellness';

  @override
  String get fcWellness => 'Wellness';

  @override
  String get fcSheetBody =>
      'Změní, co appka ukazuje. Tvoje data zůstanou, jak jsou.';

  @override
  String get fcCurrent => 'Aktuální';

  @override
  String get fcWorkoutsHint =>
      'Plánuj a zapisuj trénink: programy, rutiny, pokrok.';

  @override
  String get fcWorkoutsPrograms => 'Programy s týdny a cíli RIR';

  @override
  String get fcWorkoutsSmart => 'Chytré tréninky pro tvoji posilovnu';

  @override
  String get fcWorkoutsProgress => 'Pokrok a rekordy';

  @override
  String get fcAlsoWellness => 'Sledovat i spánek a regeneraci';

  @override
  String get fcAlsoWellnessHint =>
      'Připravenost, spánek a energie z hodinek nebo ranního check-inu. Přidá kartu Wellness.';

  @override
  String get fcKeepWellness => 'Nechat kartu Wellness';

  @override
  String get fcKeepWellnessHint =>
      'Připravenost, spánek a trendy zůstanou jako teď.';

  @override
  String get fcWellnessHint =>
      'Spánek, připravenost a energie každý den, bez zapisování tréninků.';

  @override
  String get fcWellnessSleep => 'Spánek a čas usnutí';

  @override
  String get fcWellnessReadiness => 'Připravenost z HRV a tepu';

  @override
  String get fcWellnessCheckIn => 'Ranní check-in na 3 klepnutí';

  @override
  String get fcSwitch => 'Přepnout';

  @override
  String get fcConfirmTitle => 'Přepnout na Wellness?';

  @override
  String get fcConfirmBody =>
      'Karty Tréninky a Pokrok se skryjí. Tvoje tréninky, rutiny, programy a historie zůstanou uložené a dál se synchronizují. Kdykoli přepneš zpět, všechno bude na svém místě.';

  @override
  String get fcConfirmNothingDeleted => 'Nic se nesmaže.';

  @override
  String get fcBusyTitle => 'Trénink právě probíhá';

  @override
  String get fcBusyBody =>
      'Nejdřív dokonči nebo zahoď rozdělaný trénink: patří do karet, které by se skryly.';

  @override
  String get fcBusyOpen => 'Otevřít trénink';

  @override
  String get fcBusyClose => 'Zavřít';

  @override
  String get fcWellnessIsFocus => 'Appka je zaměřená na Wellness';

  @override
  String get fcWellnessIsFocusHint =>
      'Vždy zapnuto, dokud je appka zaměřená na Wellness';

  @override
  String get fcChange => 'Změnit';

  @override
  String get fcBodyGroup => 'Tělo';

  @override
  String get fcBodyWeight => 'Tělesná váha a míry';

  @override
  String get fcBodyWeightNone => 'Zatím žádná vážení';

  @override
  String get obWelcomeName => 'Sore Today';

  @override
  String get obWelcomeLine =>
      'Trénuj, odpočívej a regeneruj podle vlastních čísel.';

  @override
  String get obGetStarted => 'První kroky';

  @override
  String get obFocusTitle => 'Co chceš od Sore Today?';

  @override
  String get obFocusNote => 'Kdykoli to změníš v Profilu.';

  @override
  String get obConnectWellnessBody =>
      'Sore Today čte tvůj spánek, tep, HRV a aktivitu. Nic se nezapisuje zpět.';

  @override
  String get obReadSleep => 'Spánek';

  @override
  String get obReadSleepHint => 'Fáze, čas usnutí a probuzení';

  @override
  String get obReadHeart => 'Tep a HRV';

  @override
  String get obReadHeartHint => 'Připravenost proti tvé vlastní normě';

  @override
  String get obReadActivity => 'Kroky a tréninky';

  @override
  String get obReadActivityHint => 'Aktivita na obrazovce Dnes, Námaha';

  @override
  String get obReadBody => 'Dýchání, kyslík, teplota';

  @override
  String get obReadBodyHint =>
      'Včasná varování, pokud je hodinky zaznamenávají';

  @override
  String get obConnectNote =>
      'Jednou se načte posledních 90 dní, takže tvoje čísla začnou s historií.';

  @override
  String get obCheckInWellnessBody =>
      'Tři rychlé otázky. Bez hodinek přidej i čas usnutí: Sore Today zná tvoji noc právě z check-inu.';

  @override
  String get obSleepGoalTitle => 'Tvůj cíl spánku';

  @override
  String get obSleepGoalBody =>
      'Určuje, kolik spánku potřebuješ a kdy jít večer spát.';

  @override
  String get obSleepGoalSteps => '6 až 10 hodin, po 15 minutách';

  @override
  String get obSleepGoalNote =>
      'Těžké dny potřebu trochu zvyšují, takže některé noci chtějí víc než cíl.';

  @override
  String get obSleepGoalLess => 'Méně spánku';

  @override
  String get obSleepGoalMore => 'Více spánku';

  @override
  String get obReadyTitle => 'Hotovo, můžeš začít';

  @override
  String get obReadyBody => 'Co se kdy doplní.';

  @override
  String get obReadyReading => 'Načítá se 90 dní dat o spánku a srdci';

  @override
  String get obReadyReadingHint => 'Mezitím můžeš pokračovat';

  @override
  String get obReadyRead => 'Načteno 90 dní dat o spánku a srdci';

  @override
  String get obReadyReadHint => 'Tvoje historie je tady';

  @override
  String get obReadyHealth => 'Data o spánku a srdci';

  @override
  String get obReadyCheckIn => 'První check-in zítra ráno';

  @override
  String get obReadyCheckInHint => 'Nebo hned, pro zápis minulé noci';

  @override
  String get obReadyNormal => 'Poznat tvoji normu trvá asi týden';

  @override
  String get obReadyNormalHint =>
      'Připravenost tě porovnává s tvými vlastními hodnotami, od 7 nocí';

  @override
  String get obOpenToday => 'Otevřít Dnes';

  @override
  String get wlSyncHintWellness =>
      'Čte data o spánku, srdci a aktivitě; než něco zapíše zpět, zeptá se';

  @override
  String get wtFirstTitle => 'Tvoje první ráno je zítra';

  @override
  String get wtFirstBodyWatch => 'Vezmi si na noc hodinky. Co se kdy doplní:';

  @override
  String get wtCheckInNow => 'Udělat check-in teď';

  @override
  String get wtNoNightTitle => 'Minulá noc tu ještě není';

  @override
  String wtNoNightBodyWatch(String store) {
    return 'Doplní se, až se hodinky synchronizují s $store.';
  }

  @override
  String get wtNoNightBodyCheckIn =>
      'Udělej check-in, zapiš minulou noc a dostaneš dnešní číslo.';

  @override
  String get wtSetupEyebrow => 'První kroky';

  @override
  String get wtSetupTitle => 'Vyber, jak se Sore Today dozví o tvém dni';

  @override
  String get wtSetupBody => 'Stačí jedno. Obojí dá nejúplnější obraz.';

  @override
  String wtSetupConnect(String store) {
    return 'Připojit $store';
  }

  @override
  String get wtSetupConnectHint =>
      'Spánek, tep, HRV a kroky z hodinek nebo telefonu';

  @override
  String get wtSetupCheckIn => 'Zapnout ranní check-in';

  @override
  String get wtSetupCheckInHint =>
      'Tři klepnutí denně, bez hodinek i čas usnutí';

  @override
  String get wtFeelTitle => 'Jak se dnes ráno cítíš?';

  @override
  String get wtFeelBody => 'Tři klepnutí. Číslo se přepočítá.';

  @override
  String get wtFactSleep => 'Spánek';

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
  String get wtFactNightHr => 'Noční tep';

  @override
  String wtFactNightHrValue(int value) {
    return '$value tepů/min';
  }

  @override
  String get wtFactRested => 'Odpočinutost';

  @override
  String get wtFactStress => 'Stres';

  @override
  String get wtLineBodySignals =>
      'Tělo hlásí únavu. Dnes zvolni a jdi brzy spát.';

  @override
  String get wtLineLow =>
      'Nízká připravenost. Nejvíc pomůže lehký den a jít brzy spát.';

  @override
  String get wtLineOverreaching =>
      'Máš za sebou velký týden. Dnes má přednost regenerace.';

  @override
  String wtLineSleepDebt(String time) {
    return 'Chybí ti spánek. Zkus být v posteli do $time.';
  }

  @override
  String get wtLineSleepDebtNoTime =>
      'Chybí ti spánek. Nejvíc pomůže jít brzy spát.';

  @override
  String get wtLineBouncedBack => 'Zase vysoká. Dobrý den na větší úsilí.';

  @override
  String get wtTonight => 'Dnes v noci';

  @override
  String wtInBedBy(String time) {
    return 'V posteli do $time';
  }

  @override
  String wtNeedTonight(String time) {
    return '$time spánku';
  }

  @override
  String wtTonightFor(String time) {
    return 'na $time spánku';
  }

  @override
  String wtTonightDebt(String time) {
    return 'dluh $time';
  }

  @override
  String get wtTonightNoDebt => 'bez spánkového dluhu';

  @override
  String get wtActivity => 'Dnešní aktivita';

  @override
  String get wtSteps => 'Kroky';

  @override
  String get wtActiveEnergy => 'Aktivní energie';

  @override
  String get wtKcal => 'kcal';

  @override
  String wtStrainSoFar(int value) {
    return 'Námaha $value';
  }

  @override
  String get wtLogActivity => 'Zapsat aktivitu';

  @override
  String get wtBody => 'Tělo';

  @override
  String get wtSoreness => 'Svalovka';

  @override
  String get wtYourCheckIn => 'tvůj check-in';

  @override
  String get wtBodyWeight => 'Tělesná váha';

  @override
  String get wtNoWeight => 'Zatím bez vážení';

  @override
  String get wtWeek => 'Tento týden';

  @override
  String get wtWeekKey => 'Tečka: Připravenost · číslo: hodiny spánku';

  @override
  String get wtConnectTitle => 'Změřená data o spánku a srdci';

  @override
  String wtConnectBody(String store) {
    return 'Připoj $store a přidej fáze spánku, HRV a kroky z hodinek nebo telefonu.';
  }

  @override
  String get wtConnect => 'Připojit';

  @override
  String get wtNotNow => 'Teď ne';

  @override
  String get wtOpenTitle => 'Trénink je ještě otevřený';

  @override
  String wtOpenBody(String name) {
    return '$name běží. Ukonči ho, ať se uloží do historie; v zaměření Wellness jsou tréninky skryté.';
  }

  @override
  String get wtTrackLive => 'Sleduj živě v zaměření Tréninky';

  @override
  String get wtTonightSetting => 'Dnes v noci';

  @override
  String get wtTonightSettingHint =>
      'Tvůj čas usnutí a spánkový dluh pro dnešní noc';

  @override
  String get wtActivitySetting => 'Dnešní aktivita';

  @override
  String get wtActivitySettingHint =>
      'Kroky, aktivní energie a dnešní tréninky';

  @override
  String get wtrOverline => 'Trendy a historie';

  @override
  String wtrAverageDays(int days) {
    return 'Průměr za $days dní';
  }

  @override
  String wtrAverageMonths(int months) {
    return 'Průměr za $months měs.';
  }

  @override
  String wtrNormal(int low, int high) {
    return 'norma $low–$high';
  }

  @override
  String get wtrNoneInRange => 'V tomto rozsahu nejsou žádné dny';

  @override
  String get wtrOneDay => 'Čára začne druhým dnem';

  @override
  String get wtrSleepScore => 'Skóre spánku';

  @override
  String wtrActiveDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count aktivních dní',
      many: '$count aktivních dní',
      few: '$count aktivní dny',
      one: '1 aktivní den',
      zero: 'Bez tréninku',
    );
    return '$_temp0';
  }

  @override
  String get wtrSleepTiming => 'Časy spánku';

  @override
  String get wtrSleepTimingDetail => 'od usnutí do probuzení';

  @override
  String wtrAsleepAgainst(String asleep, String needed) {
    return '$asleep spánku · potřeba $needed';
  }

  @override
  String get wtrNoNights => 'V tomto rozsahu nejsou žádné noci';

  @override
  String wtrBedtimeSpread(int minutes) {
    return 'Usnutí ±$minutes min';
  }

  @override
  String wtrWakeSpread(int minutes) {
    return 'Probuzení ±$minutes min';
  }

  @override
  String wtrBankShort(String time) {
    return 'V bance chybí $time';
  }

  @override
  String wtrBankAhead(String time) {
    return 'V bance je $time navíc';
  }

  @override
  String get wtrBankEven => 'Banka vyrovnaná';

  @override
  String get wtrCheckIn => 'Check-in';

  @override
  String get wtrCheckInDetail => '1 = nízké · 5 = vysoké';

  @override
  String get wtrBodyNote => 'Váha, míry, fotky';

  @override
  String get wtrLatest => 'poslední';

  @override
  String get wtrDays => 'Dny';

  @override
  String wtrDayScores(String readiness, String sleep) {
    return 'P $readiness · S $sleep';
  }

  @override
  String wtrDayScoresSpoken(String readiness, String sleep) {
    return 'Připravenost $readiness, Spánek $sleep';
  }

  @override
  String get wtrCheckedIn => 'Check-in hotový';

  @override
  String get wtrNoCheckIn => 'Bez check-inu';

  @override
  String wtrShowAll(int count) {
    return 'Zobrazit vše ($count)';
  }

  @override
  String get wtrDaySubtitle => 'Den z historie';

  @override
  String get wtrActivity => 'Aktivita';

  @override
  String wtrSteps(String steps) {
    return 'Kroky: $steps';
  }

  @override
  String wtrKcal(String kcal) {
    return '$kcal kcal';
  }

  @override
  String coachManagesPlan(String coach) {
    return 'Tvůj plán řídí $coach';
  }

  @override
  String get coachManagesPlanBody =>
      'Programy, rutiny a naplánované tréninky ti mění trenér. Ty zapisuješ tréninky a postupuješ programem jako obvykle.';

  @override
  String get coachPlanReadOnly => 'Změnit to může jen tvůj trenér';

  @override
  String coachChangeNotKept(String coach) {
    return 'Změna se neuložila: tvůj plán řídí $coach';
  }

  @override
  String get coachChangeNotKeptNoName =>
      'Změna se neuložila: tvůj plán řídí trenér';

  @override
  String get obServerTitle => 'Kde jsou tvoje data';

  @override
  String get obServerHint => 'Později to změníš v Nastavení, Účet.';

  @override
  String get serverDeviceOnly => 'Jen toto zařízení';

  @override
  String get serverDeviceOnlyHint =>
      'Bez účtu. Tvoje tréninky zůstanou v tomto telefonu; v bezpečí je udrží soubor zálohy.';

  @override
  String get serverDefault => 'Server Sore Today';

  @override
  String get serverDefaultHint =>
      'Synchronizace mezi zařízeními, webový portál, MCP a API. V dalším kroku se přihlásíš.';

  @override
  String get serverOther => 'Jiný server';

  @override
  String get serverOtherHint =>
      'Server Sore Today, který provozuje někdo jiný. Zadáš jeho adresu.';

  @override
  String serverOtherCurrent(String name, String host) {
    return '$name · $host';
  }

  @override
  String get serverAddressTitle => 'Adresa serveru';

  @override
  String get serverAddressBody =>
      'Adresa API serveru, jak ti ji dal jeho provozovatel.';

  @override
  String get serverAddressHint => 'soretoday.example.com';

  @override
  String get serverAddressCheck => 'Ověřit server';

  @override
  String serverConfirmTitle(String name) {
    return 'Připojit k $name?';
  }

  @override
  String serverConfirmBody(String host) {
    return 'Na $host bude tvůj účet a tréninky, které synchronizuješ. V dalším kroku se tam přihlásíš.';
  }

  @override
  String get serverConfirm => 'Připojit';

  @override
  String get serverBack => 'Zpět';

  @override
  String get serverProblemEmpty => 'Zadej adresu serveru.';

  @override
  String get serverProblemInvalid => 'Tohle není adresa serveru.';

  @override
  String get serverProblemInsecure =>
      'Tento server nepoužívá https. Přidat jdou jen zabezpečené servery.';

  @override
  String get serverProblemUnreachable =>
      'Na této adrese žádný server Sore Today neodpověděl.';

  @override
  String get serverProblemTooNew =>
      'Tento server potřebuje novější verzi appky. Aktualizuj Sore Today a zkus to znovu.';

  @override
  String get serverProblemTooOld =>
      'Na tomto serveru běží verze Sore Today, kterou tato appka už nepodporuje.';

  @override
  String get serverProblemNoSignIn =>
      'Tento server appce nedovoluje přihlášení.';

  @override
  String serverSwitchTitle(String name) {
    return 'Opustit $name?';
  }

  @override
  String serverSwitchBody(String name) {
    return 'Odhlásíš se z $name. Tvoje tréninky zůstanou v tomto telefonu a na nové místo se přenesou, až se tam přihlásíš.';
  }

  @override
  String serverSwitchToDeviceBody(String name) {
    return 'Odhlásíš se z $name. Tvoje tréninky zůstanou v tomto telefonu a nic dalšího se nesynchronizuje. Co už $name má, tam zůstane.';
  }

  @override
  String get serverSwitch => 'Přepnout';

  @override
  String serverSignInTitle(String name) {
    return 'Přihlásit se k $name';
  }

  @override
  String get serverSignInBody =>
      'Tréninky z tohoto telefonu se nahrají po přihlášení.';

  @override
  String get serverSignInLater => 'Teď ne';

  @override
  String get accountServerTitle => 'Kde jsou tvoje data';

  @override
  String get serverPageIntro =>
      'Vždy jen jedno místo. Přepnutím se odhlásíš ze starého serveru; tvoje tréninky zůstanou v tomto telefonu.';

  @override
  String get accountSyncNotAllowed =>
      'Tento účet se s tímto serverem nesynchronizuje. Tvoje tréninky zůstanou v tomto telefonu.';

  @override
  String accountNotAllowedOpen(String name) {
    return 'Otevřít stránku účtu na $name';
  }

  @override
  String get shareLinkProgram => 'Odkaz na program';

  @override
  String get shareLinkRoutines => 'Odkaz na rutiny';

  @override
  String get shareMyLinks => 'Moje odkazy';

  @override
  String get sharePasteLink => 'Otevřít odkaz';

  @override
  String linkSheetTitle(String name) {
    return 'Odkaz na „$name“';
  }

  @override
  String get linkMaking => 'Vytváří se odkaz…';

  @override
  String get linkCopy => 'Kopírovat';

  @override
  String get linkCopied => 'Odkaz zkopírován';

  @override
  String get linkShare => 'Sdílet odkaz';

  @override
  String get linkListed => 'Uvést ve veřejné knihovně';

  @override
  String get linkListedOn => 'Kdokoli ho najde v knihovně.';

  @override
  String get linkListedOff => 'Otevřou ho jen lidé, kteří mají odkaz.';

  @override
  String linkSnapshot(String date) {
    return 'Ukazuje plán ke dni $date';
  }

  @override
  String get linkRefresh => 'Aktualizovat';

  @override
  String get linkRefreshed => 'Odkaz teď ukazuje aktuální podobu plánu';

  @override
  String get linkRevoke => 'Zrušit odkaz';

  @override
  String linkRevokeTitle(String name) {
    return 'Zrušit odkaz na „$name“?';
  }

  @override
  String get linkRevokeBody =>
      'Stránka přestane fungovat všem, kdo odkaz mají. Už přidané plány zůstanou, kde jsou.';

  @override
  String get linkRevoked => 'Odkaz zrušen';

  @override
  String get linkNeedsAccount =>
      'Odkazy jsou na serveru. Přihlas se k účtu a vytvoř ho, nebo sdílej plán jako soubor.';

  @override
  String get linkNotAllowed =>
      'Tento účet nesmí na tomto serveru publikovat. Plán můžeš dál sdílet jako soubor.';

  @override
  String get linkShareFile => 'Sdílet jako soubor';

  @override
  String get linkFailed =>
      'Odkaz se nepodařilo vytvořit. Zkontroluj připojení a zkus to znovu.';

  @override
  String get linkNotOnServer =>
      'Tento plán ještě není na serveru. Počkej, až se synchronizuje, a zkus to znovu.';

  @override
  String get linkQrLabel => 'QR kód odkazu';

  @override
  String get myLinksIntro =>
      'Veřejné odkazy na tvoje plány. Kdo má odkaz, může otevřít jeho stránku a plán si přidat.';

  @override
  String get myLinksEmpty => 'Zatím žádné odkazy';

  @override
  String get myLinksListed => 'V knihovně';

  @override
  String get myLinksLinkOnly => 'Jen odkaz';

  @override
  String get myLinksFailed => 'Tvoje odkazy se nepodařilo načíst.';

  @override
  String get pasteLinkTitle => 'Otevřít sdílený plán';

  @override
  String get pasteLinkBody =>
      'Vlož odkaz, který ti někdo poslal. Funguje pro plán na kterémkoli serveru Sore Today.';

  @override
  String get pasteLinkHint => 'https://…/p/…';

  @override
  String get pasteLinkPaste => 'Vložit';

  @override
  String get pasteLinkOpen => 'Otevřít';

  @override
  String get pasteLinkInvalid => 'Tohle není odkaz na sdílený plán.';

  @override
  String get sharedPlanTitle => 'Sdílený plán';

  @override
  String sharedPlanBy(String author) {
    return 'Autor: $author';
  }

  @override
  String sharedPlanWeeks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count týdnů',
      many: '$count týdnů',
      few: '$count týdny',
      one: '1 týden',
    );
    return '$_temp0';
  }

  @override
  String get sharedPlanAdd => 'Přidat k mým plánům';

  @override
  String get sharedPlanAddBody =>
      'K tvým plánům se přidá kopie. Rutina nebo program, které už z tohoto odkazu máš, se aktualizují.';

  @override
  String get sharedPlanManaged =>
      'Tvůj plán řídí trenér, a tak do něj plány přidává on. Pošli mu tento odkaz.';

  @override
  String get sharedPlanGone =>
      'Tento odkaz už nefunguje. Jeho vlastník ho zrušil, nebo je v adrese překlep.';

  @override
  String get sharedPlanUnreachable =>
      'Plán se nepodařilo načíst. Zkontroluj připojení a zkus to znovu.';

  @override
  String get sharedPlanUnsupported =>
      'Tento plán potřebuje novější verzi appky.';

  @override
  String get sharedPlanRetry => 'Zkusit znovu';

  @override
  String get sharedPlanReport => 'Nahlásit tento plán';

  @override
  String sharedPlanReportByHand(String address) {
    return 'Není tu žádná appka na e-mail. Napiš na $address';
  }

  @override
  String get myLinksProgram => 'Program';

  @override
  String get myLinksRoutines => 'Rutiny';

  @override
  String get linkWhoSees => 'Kdo ho může otevřít';

  @override
  String dayNoteFrom(String coach) {
    return 'Poznámka: $coach';
  }

  @override
  String get dayNoteFromCoach => 'Poznámka od trenéra';

  @override
  String get dayNoteMarkRead => 'Označit jako přečtené';

  @override
  String get dayNoteRead => 'Přečteno';

  @override
  String get coachModeTitle => 'Trénuji ostatní';

  @override
  String get coachModeHint =>
      'Ukáže tu tvoje klienty, jejich plány, oznámení a odkazy s pozvánkou';

  @override
  String coachModeOnWithClients(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Zapnuto, dokud trénuješ $count klientů',
      many: 'Zapnuto, dokud trénuješ $count klientů',
      few: 'Zapnuto, dokud trénuješ $count klienty',
      one: 'Zapnuto, dokud trénuješ 1 klienta',
    );
    return '$_temp0';
  }

  @override
  String get coachPageTitle => 'Tvůj trenér';

  @override
  String get coachPageRow => 'Trenér';

  @override
  String coachSince(String date) {
    return 'Tvůj trenér od $date';
  }

  @override
  String get coachTodayNote => 'Dnes';

  @override
  String get coachNoNoteToday => 'Pro dnešek žádná poznámka.';

  @override
  String get coachEnd => 'Ukončit spolupráci';

  @override
  String coachEndTitle(String coach) {
    return 'Ukončit spolupráci s $coach?';
  }

  @override
  String get coachEndBody =>
      'Trenér ztratí přístup k tvým tréninkům a dozví se to. Tvůj plán a tréninky zůstanou, jak jsou.';

  @override
  String get coachEnded => 'Spolupráce ukončena';

  @override
  String get coachEndFailed =>
      'Spolupráci se nepodařilo ukončit. Zkontroluj připojení a zkus to znovu.';

  @override
  String get inviteTitle => 'Pozvánka od trenéra';

  @override
  String inviteFrom(String coach) {
    return '$coach tě chce trénovat';
  }

  @override
  String get inviteBody =>
      'Trenér ti plánuje tréninky a vidí je i s tělesnou váhou. Spánek, připravenost, check-iny a tělesné míry zůstanou jen tvoje.';

  @override
  String get inviteAccept => 'Přijmout';

  @override
  String inviteAccepted(String coach) {
    return 'Tvůj trenér je teď $coach';
  }

  @override
  String get inviteInvalid =>
      'Tato pozvánka už neplatí. Požádej trenéra o nový odkaz.';

  @override
  String get inviteNeedsAccount =>
      'Pozvánku přijmeš, až se v Nastavení přihlásíš ke svému účtu.';

  @override
  String get inviteOwn => 'Tohle je tvůj vlastní odkaz s pozvánkou.';

  @override
  String programStartsOn(String date) {
    return 'Začíná $date';
  }

  @override
  String get programNotStarted => 'Program ještě nezačal';

  @override
  String get startProgramNow => 'Začít teď';

  @override
  String get startProgramNowHint => 'Začít už dnes';

  @override
  String linkChooseButton(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Vytvořit odkaz na $count rutin',
      many: 'Vytvořit odkaz na $count rutin',
      few: 'Vytvořit odkaz na $count rutiny',
      one: 'Vytvořit odkaz na 1 rutinu',
      zero: 'Vyber rutiny',
    );
    return '$_temp0';
  }

  @override
  String myLinksCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count odkazů',
      many: '$count odkazů',
      few: '$count odkazy',
      one: '1 odkaz',
      zero: 'Odkazy',
    );
    return '$_temp0';
  }

  @override
  String get settingsAboutSource => 'Zdrojový kód';

  @override
  String settingsAboutSourceHint(String address) {
    return 'AGPL-3.0 · $address';
  }

  @override
  String liveRecordNotice(String exercise, String weight) {
    return 'Nový rekord · $exercise · $weight';
  }

  @override
  String get liveRecordExercise => 'tento cvik';

  @override
  String get liveRecordMedal => 'Osobní rekord';

  @override
  String get exRepRecords => 'Rekordy podle opakování';

  @override
  String get exRepRecordsHint =>
      'Nejvyšší váha pro každý počet opakování. Série se počítá pro svůj počet i pro všechny nižší.';

  @override
  String exRepRecordFrom(int reps) {
    return 'ze série na $reps opak.';
  }

  @override
  String get histDoAgain => 'Zopakovat';

  @override
  String get workoutNoteAdd => 'Přidat poznámku k tréninku';

  @override
  String get workoutNoteTitle => 'Poznámka k tréninku';

  @override
  String get workoutNoteHint => 'Jak to šlo, co příště změnit';

  @override
  String get workoutNoteSave => 'Uložit poznámku';

  @override
  String get rtRoutineNote => 'Poznámka k rutině';

  @override
  String get rtRoutineNoteHint =>
      'Ukáže se nahoře v každém tréninku této rutiny';

  @override
  String get coachClientsRow => 'Klienti';

  @override
  String coachClientsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count klientů',
      many: '$count klientů',
      few: '$count klienti',
      one: '1 klient',
      zero: 'Zatím žádní klienti',
    );
    return '$_temp0';
  }

  @override
  String get coachClientsTitle => 'Klienti';

  @override
  String get coachClientsEmpty =>
      'Zatím žádní klienti. Odkaz s pozvánkou pošli z části Trenér na webu.';

  @override
  String get coachOffline =>
      'Chybí připojení. Ukazuje se, co se načetlo naposledy.';

  @override
  String get coachOfflineEmpty =>
      'Chybí připojení. Klienti se načítají ze serveru tvého účtu.';

  @override
  String get coachActivity => 'Aktivita';

  @override
  String get coachActivityEmpty => 'Za posledních 14 dní nic.';

  @override
  String coachFeedFinished(String client, String title) {
    return '$client: hotovo, $title';
  }

  @override
  String coachFeedMissed(String client, String title) {
    return '$client: vynecháno, $title';
  }

  @override
  String get coachFeedMissedSession => 'naplánovaný trénink';

  @override
  String coachRecords(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count rekordů',
      many: '$count rekordů',
      few: '$count rekordy',
      one: '1 rekord',
    );
    return '$_temp0';
  }

  @override
  String coachLastWorkout(String title, String when) {
    return 'Naposledy: $title, $when';
  }

  @override
  String get coachNoWorkoutYet => 'Zatím žádný trénink';

  @override
  String coachWeekDone(int done, int planned) {
    return 'Tento týden hotovo $done z $planned';
  }

  @override
  String coachWeekDoneUnplanned(int done) {
    String _temp0 = intl.Intl.pluralLogic(
      done,
      locale: localeName,
      other: '$done tréninků tento týden',
      many: '$done tréninků tento týden',
      few: '$done tréninky tento týden',
      one: '1 trénink tento týden',
      zero: 'Tento týden zatím nic',
    );
    return '$_temp0';
  }

  @override
  String coachProgramWeek(String name, int week, int weeks) {
    return '$name · týden $week z $weeks';
  }

  @override
  String coachProgramWeekOpen(String name, int week) {
    return '$name · týden $week';
  }

  @override
  String get coachProgramPaused => 'Pozastaveno';

  @override
  String get coachProgramEndsSoon => 'Brzy končí';

  @override
  String get coachNoProgram => 'Neběží žádný program';

  @override
  String get clientThisWeek => 'Tento týden';

  @override
  String get clientRecentWorkouts => 'Poslední tréninky';

  @override
  String get clientNoRecentWorkouts =>
      'Za posledních pět týdnů žádné dokončené tréninky.';

  @override
  String get clientWorkoutOpen => 'Nedokončeno';

  @override
  String get clientDayMissed => 'Vynecháno';

  @override
  String get clientNoteUnread => 'Zatím nepřečteno';

  @override
  String get clientAddDayNote => 'Přidat poznámku';

  @override
  String get clientPrivateNotes => 'Soukromé poznámky';

  @override
  String get clientPrivateNotesHint => 'Vidíš je jen ty.';

  @override
  String get clientAddPrivateNote => 'Přidat soukromou poznámku';

  @override
  String get clientNoPrivateNotes => 'Zatím žádné soukromé poznámky.';

  @override
  String dayNoteEditorTitle(String day) {
    return 'Poznámka na $day';
  }

  @override
  String dayNoteEditorHint(String client) {
    return 'Co má $client pro tento den vědět?';
  }

  @override
  String get dayNoteDelete => 'Smazat poznámku';

  @override
  String get privateNoteEditorTitle => 'Soukromá poznámka';

  @override
  String get privateNoteEditorHint => 'Tuto poznámku vidíš jen ty';

  @override
  String get privateNoteDelete => 'Smazat poznámku';

  @override
  String get coachSaveFailed =>
      'Neuloženo. Zkontroluj připojení a zkus to znovu.';

  @override
  String get clientEnd => 'Ukončit spolupráci';

  @override
  String clientEndTitle(String name) {
    return 'Ukončit spolupráci? ($name)';
  }

  @override
  String get clientEndBody =>
      'Plán i tréninky zůstanou klientovi. Ty je už neuvidíš ani mu nezměníš plán a klient se to dozví.';

  @override
  String clientEnded(String name) {
    return 'Spolupráce ukončena: $name';
  }

  @override
  String get clientWorkout => 'Trénink';

  @override
  String get clientExercise => 'Cvik';

  @override
  String get clientExerciseSkipped => 'Přeskočeno';

  @override
  String clientExercises(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count cviků',
      many: '$count cviků',
      few: '$count cviky',
      one: '1 cvik',
      zero: 'Žádné cviky',
    );
    return '$_temp0';
  }

  @override
  String get clientNoExercises => 'Žádné cviky';

  @override
  String get clientNoSets => 'Žádné zapsané série';

  @override
  String clientSets(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count sérií',
      many: '$count sérií',
      few: '$count série',
      one: '1 série',
      zero: 'Žádné série',
    );
    return '$_temp0';
  }

  @override
  String clientWorkSets(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pracovních sérií',
      many: '$count pracovních sérií',
      few: '$count pracovní série',
      one: '1 pracovní série',
    );
    return '$_temp0';
  }

  @override
  String clientSetRir(String rir) {
    return 'RIR $rir';
  }

  @override
  String get clientRecordHeaviest => 'Nejvyšší váha';

  @override
  String get clientRecordOneRepMax => 'Nejlepší odhad 1RM';

  @override
  String get clientRecordReps => 'Nejvíc opak.';

  @override
  String get clientRecordVolume => 'Nejvyšší objem tréninku';

  @override
  String get clientRecordTime => 'Nejdelší čas';

  @override
  String get clientRecordDistance => 'Nejdelší vzdálenost';

  @override
  String get clientMonth => 'Měsíc';

  @override
  String get clientMonthBack => 'Předchozí měsíc';

  @override
  String get clientMonthNext => 'Další měsíc';

  @override
  String get clientLegendDone => 'Hotovo';

  @override
  String get clientLegendNote => 'Poznámka';

  @override
  String get clientPlanSession => 'Naplánovat trénink';

  @override
  String get clientPlanTitle => 'Plán';

  @override
  String clientPlanOf(String name) {
    return 'Plán: $name';
  }

  @override
  String get clientPlanLoading => 'Programy a rutiny';

  @override
  String clientPlanCounts(int programs, int routines) {
    String _temp0 = intl.Intl.pluralLogic(
      programs,
      locale: localeName,
      other: '$programs programů',
      many: '$programs programů',
      few: '$programs programy',
      one: '1 program',
      zero: 'Žádné programy',
    );
    String _temp1 = intl.Intl.pluralLogic(
      routines,
      locale: localeName,
      other: '$routines rutin',
      many: '$routines rutin',
      few: '$routines rutiny',
      one: '1 rutina',
      zero: 'žádné rutiny',
    );
    return '$_temp0 · $_temp1';
  }

  @override
  String clientFollowing(String program) {
    return 'Běží $program';
  }

  @override
  String get clientFollowingNow => 'Právě jedeš';

  @override
  String get clientPrograms => 'Programy';

  @override
  String get clientRoutines => 'Rutiny';

  @override
  String get clientNoPrograms => 'Žádné programy';

  @override
  String get clientNoRoutines => 'Žádné rutiny';

  @override
  String get clientFolderEmpty => 'V této složce nejsou žádné rutiny';

  @override
  String clientProgramShape(int weeks, int days) {
    String _temp0 = intl.Intl.pluralLogic(
      weeks,
      locale: localeName,
      other: '$weeks týdnů',
      many: '$weeks týdnů',
      few: '$weeks týdny',
      one: '1 týden',
      zero: 'Týdny nenastavené',
    );
    String _temp1 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days dní',
      many: '$days dní',
      few: '$days dny',
      one: '1 den',
    );
    return '$_temp0 · $_temp1';
  }

  @override
  String get clientPlanEditHint =>
      'Chceš-li změnit obsah programu nebo rutiny, uprav svoji kopii a dej ji klientovi znovu. Jeho kopie se aktualizuje, nezdvojí se.';

  @override
  String get clientRemove => 'Odebrat z plánu';

  @override
  String clientRemoveTitle(String name) {
    return 'Odebrat $name?';
  }

  @override
  String get clientRemoveBody =>
      'Zmizí z plánu klienta. Tréninky podle něj zůstanou.';

  @override
  String clientRemoved(String name) {
    return 'Odebráno: $name';
  }

  @override
  String get clientRunTitle => 'Program';

  @override
  String clientRunCycle(int cycle) {
    return 'Cyklus $cycle';
  }

  @override
  String clientRunStarted(String day) {
    return 'začátek $day';
  }

  @override
  String clientRunStarts(String day) {
    return 'začne $day';
  }

  @override
  String get clientRunPaused => 'pozastaveno';

  @override
  String get clientRunPause => 'Pozastavit';

  @override
  String get clientRunResume => 'Pokračovat';

  @override
  String get clientRunStop => 'Ukončit';

  @override
  String get clientRunPausedDone => 'Program pozastaven';

  @override
  String get clientRunResumed => 'Program pokračuje';

  @override
  String get clientRunStopped => 'Program ukončen';

  @override
  String get clientRunStartTitle => 'Začít program';

  @override
  String get clientRunSwitchTitle => 'Přepnout na jiný program';

  @override
  String get clientRunProgram => 'Program';

  @override
  String get clientRunStartsOn => 'Začátek';

  @override
  String get clientRunRestart => 'Od 1. týdne';

  @override
  String get clientRunStart => 'Začít';

  @override
  String get clientRunSwitch => 'Přepnout';

  @override
  String get clientRunStartedDone => 'Program začal';

  @override
  String get coachAccept => 'Přijmout';

  @override
  String get coachDecline => 'Odmítnout';

  @override
  String get coachAccepted => 'Žádost přijata';

  @override
  String get coachDeclined => 'Žádost odmítnuta';

  @override
  String get coachWithdraw => 'Stáhnout';

  @override
  String get coachWithdrawn => 'Žádost stažena';

  @override
  String get coachRequestsIncoming => 'Žádosti pro tebe';

  @override
  String get coachRequestsSent => 'Odeslané žádosti';

  @override
  String coachRequestFrom(String coach) {
    return '$coach tě chce trénovat';
  }

  @override
  String coachRequestTo(String client) {
    return 'Čeká se na odpověď: $client';
  }

  @override
  String get coachRequestExists =>
      'Žádost nebo spolupráce s tímto členem už existuje';

  @override
  String get coachRequestGone => 'Tato žádost už je vyřízená';

  @override
  String get coachCycle => 'Tuto osobu už trénuješ';

  @override
  String get coachMemberNotFound => 'Žádný člen toto ID nemá';

  @override
  String get coachMemberInvalid => 'Tohle není ID člena';

  @override
  String get coachMemberSelf => 'Tohle je tvoje vlastní ID člena';

  @override
  String get coachMemberHasCoach => 'Tento člen už trenéra má';

  @override
  String get coachOfflineChange => 'Chybí připojení. Nic se nezměnilo.';

  @override
  String get coachGivePlan => 'Dát plán';

  @override
  String get coachInvite => 'Pozvat';

  @override
  String get coachInviteLink => 'Odkaz s pozvánkou';

  @override
  String get coachInviteLinkHint =>
      'Ukaž QR kód nebo pošli odkaz. Kdo ho otevře s přihlášeným účtem, stane se po potvrzení tvým klientem.';

  @override
  String get coachInviteMake => 'Vytvořit odkaz s pozvánkou';

  @override
  String get coachInvitesOpen => 'Otevřené odkazy';

  @override
  String coachInviteDates(String made, String ends) {
    return 'Vytvořeno $made · končí $ends';
  }

  @override
  String get coachInviteRevoke => 'Zrušit';

  @override
  String get coachInviteRevoked => 'Odkaz zrušen';

  @override
  String get coachInviteMember => 'Podle ID člena';

  @override
  String get coachInviteMemberHint =>
      'Požádej klienta o ID člena z jeho Profilu. Na žádost odpoví v appce nebo na webu.';

  @override
  String get coachInviteSend => 'Poslat žádost';

  @override
  String get coachInviteSent => 'Žádost odeslána';

  @override
  String get coachInviteSheetTitle => 'Tvůj odkaz s pozvánkou';

  @override
  String coachInviteSheetBody(String day) {
    return 'Platí jednou, do $day.';
  }

  @override
  String get coachInviteQr => 'QR kód odkazu s pozvánkou';

  @override
  String get coachNotifications => 'Oznámení';

  @override
  String get coachNotificationsEmpty => 'Zatím nic';

  @override
  String get coachReadAll => 'Označit vše jako přečtené';

  @override
  String coachUnread(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count nepřečtených',
      many: '$count nepřečtených',
      few: '$count nepřečtená',
      one: '1 nepřečtené',
    );
    return '$_temp0';
  }

  @override
  String get coachSomeone => 'Někdo';

  @override
  String coachNoteRequest(String who) {
    return '$who ti posílá žádost o spolupráci';
  }

  @override
  String coachNoteJoined(String who) {
    return 'Nový klient: $who';
  }

  @override
  String coachNoteDeclined(String who) {
    return '$who odmítá tvoji žádost o spolupráci';
  }

  @override
  String coachNoteCoachEnded(String who) {
    return '$who končí spolupráci';
  }

  @override
  String coachNoteLeft(String who) {
    return '$who odchází ze spolupráce';
  }

  @override
  String coachNoteFinished(String who, String title) {
    return '$who: hotovo, $title';
  }

  @override
  String coachNoteFinishedRecords(String who, String title, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count rekordů',
      many: '$count rekordů',
      few: '$count rekordy',
      one: '1 rekord',
    );
    return '$who: hotovo, $title, $_temp0';
  }

  @override
  String get coachNoteAWorkout => 'trénink';

  @override
  String get coachNoteOther => 'Novinka od trenéra';

  @override
  String coachPlannedOn(String day) {
    return 'V plánu $day';
  }

  @override
  String get giveWhat => 'Co';

  @override
  String get giveTo => 'Komu';

  @override
  String get giveProgram => 'Program';

  @override
  String get giveRoutines => 'Rutiny';

  @override
  String get giveFolder => 'Složka';

  @override
  String get giveNoPrograms => 'Zatím nemáš žádné vlastní programy';

  @override
  String get giveNoRoutines => 'Zatím nemáš žádné rutiny';

  @override
  String get giveNoFolders => 'Zatím nemáš žádné složky';

  @override
  String get giveAgainHint =>
      'Každý klient dostane svoji kopii. Když mu dáš totéž znovu, aktualizuje se.';

  @override
  String giveToClients(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Dát $count klientům',
      many: 'Dát $count klientům',
      few: 'Dát $count klientům',
      one: 'Dát 1 klientovi',
      zero: 'Vyber klienty',
    );
    return '$_temp0';
  }

  @override
  String giveDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Předáno $count klientům',
      many: 'Předáno $count klientům',
      few: 'Předáno $count klientům',
      one: 'Předáno 1 klientovi',
    );
    return '$_temp0';
  }

  @override
  String givePrograms(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count programů',
      many: '$count programů',
      few: '$count programy',
      one: '1 program',
    );
    return '$_temp0';
  }

  @override
  String giveRoutinesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count rutin',
      many: '$count rutin',
      few: '$count rutiny',
      one: '1 rutina',
    );
    return '$_temp0';
  }

  @override
  String giveFolders(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count složek',
      many: '$count složek',
      few: '$count složky',
      one: '1 složka',
    );
    return '$_temp0';
  }

  @override
  String get giveClose => 'Hotovo';

  @override
  String plannedSheetTitle(String day) {
    return 'Plán na $day';
  }

  @override
  String get plannedStrength => 'Silový';

  @override
  String get plannedCardio => 'Kardio';

  @override
  String get plannedRoutine => 'Rutina';

  @override
  String get plannedNoRoutines =>
      'Klient nemá žádné rutiny. Dej mu nějakou, nebo trénink pojmenuj níže.';

  @override
  String get plannedCardioType => 'Typ';

  @override
  String get plannedTitle => 'Název';

  @override
  String get plannedMinutes => 'Minuty';

  @override
  String get plannedRemove => 'Odebrat trénink';

  @override
  String get plannedRemoveTitle => 'Odebrat tento trénink?';

  @override
  String get plannedRemoveBody =>
      'Zmizí z týdne klienta. Už odcvičené tréninky podle něj zůstanou.';

  @override
  String get plannedRemoved => 'Trénink odebrán';

  @override
  String get plannedSaved => 'Trénink uložen';

  @override
  String skipLeftoverTitleOne(String unit, String day, int week) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'Cyklus',
      'other': 'Týden',
    });
    return '$_temp0 $week: zbývá $day';
  }

  @override
  String skipLeftoverTitleMany(String unit, int week, int count) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'Cyklus',
      'other': 'Týden',
    });
    return '$_temp0 $week, zbývající dny: $count';
  }

  @override
  String skipLeftoverBody(String unit, String days, int next) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'cyklus',
      'other': 'týden',
    });
    return 'Začal nový týden. Odcvič teď $days, nebo začni $_temp0 $next.';
  }

  @override
  String skipLeftoverBodyEnd(String days) {
    return 'Začal nový týden. Odcvič teď $days, nebo tady program ukonči.';
  }

  @override
  String skipLeftoverDo(String day) {
    return 'Odcvičit $day';
  }

  @override
  String skipLeftoverStart(String unit, int week) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'cyklus',
      'other': 'týden',
    });
    return 'Začít $_temp0 $week';
  }

  @override
  String get skipLeftoverFinish => 'Ukončit program';

  @override
  String get skipLeftoverLater => 'Později';

  @override
  String skipNoticeNext(String unit, String days, String day, int week) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'Cyklus',
      'other': 'Týden',
    });
    return 'Přeskočeno: $days. Další: $_temp0 $week · $day';
  }

  @override
  String skipNoticeEnd(String days) {
    return 'Přeskočeno: $days. Program je hotový.';
  }

  @override
  String skipNoticeAutoNext(String unit, String days, String day, int week) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'Cyklus',
      'other': 'Týden',
    });
    return 'Začal nový týden, přeskočeno: $days. Další: $_temp0 $week · $day';
  }

  @override
  String skipNoticeAutoEnd(String days) {
    return 'Začal nový týden, přeskočeno: $days. Program je hotový.';
  }

  @override
  String skipNoticeCarriedOn(String unit, String day, int week) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'Cyklus',
      'other': 'Týden',
    });
    return '$_temp0 $week pokračuje: $day.';
  }

  @override
  String get skipButton => 'Přeskočit';

  @override
  String skipSheetTitle(String day) {
    return 'Přeskočit $day?';
  }

  @override
  String get skipThisDay => 'Přeskočit tento den';

  @override
  String skipRestOfWeek(String unit, int week) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'cyklus',
      'other': 'týden',
    });
    return 'Přeskočit zbytek: $_temp0 $week';
  }

  @override
  String skipNextIs(String unit, String day, int week) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'Cyklus',
      'other': 'Týden',
    });
    return 'Další: $_temp0 $week · $day';
  }

  @override
  String get skipEndsProgram => 'Tím program skončí';

  @override
  String get skipDoAnyway => 'Přesto odcvičit';

  @override
  String get daySkipped => 'Přeskočeno';

  @override
  String skipAnywayNotice(String day) {
    return 'Znovu na řadě: $day.';
  }

  @override
  String skipWeekSkipped(int count) {
    return 'Přeskočeno: $count';
  }

  @override
  String get settingsWeekLeftover => 'Když týden skončí a zbývají dny';

  @override
  String get settingsWeekLeftoverAsk => 'Zeptat se';

  @override
  String get settingsWeekLeftoverAskHint =>
      'Obrazovka Dnes se zeptá, jestli odcvičit zbývající dny, nebo začít další týden.';

  @override
  String get settingsWeekLeftoverCarryOn => 'Pokračovat';

  @override
  String get settingsWeekLeftoverCarryOnHint =>
      'Pokračuješ tam, kde to skončilo: zbývající dny jdou první, ať je v kalendáři cokoli.';

  @override
  String get settingsWeekLeftoverNextWeek => 'Příští týden';

  @override
  String get settingsWeekLeftoverNextWeekHint =>
      'Začne další týden: zbývající dny se přeskočí, jakmile začne nový týden.';

  @override
  String coachProgramStarts(String name, String day) {
    return '$name · začne $day';
  }

  @override
  String coachFeedSkipped(String name, int week, String day, String program) {
    return '$name: přeskočeno, týden $week · $day, $program';
  }

  @override
  String cardioPlanZone(String amount, int zone) {
    return '$amount zóna $zone';
  }

  @override
  String cardioPlanZones(String amount, int from, int to) {
    return '$amount zóny $from–$to';
  }

  @override
  String cardioBlocksDone(int done, int total) {
    return 'Bloky: $done z $total';
  }

  @override
  String cardioBlocksShort(int done, int total) {
    return 'Bloky: $done/$total';
  }

  @override
  String cardioRoundsDone(int done, int total) {
    return 'Kola: $done z $total';
  }

  @override
  String cardioTimeOf(String done, String total) {
    return '$done z $total';
  }

  @override
  String get summaryIntervals => 'Intervaly';

  @override
  String get summaryBlocks => 'Bloky';

  @override
  String get summaryAvgHeart => 'Prům. tep';

  @override
  String get phaseNotRun => 'Neproběhlo';

  @override
  String phaseEditTitle(String phase, String planned) {
    return '$phase · plán $planned';
  }

  @override
  String get phaseHeartField => 'tepů/min';

  @override
  String get phaseSave => 'Uložit';

  @override
  String cardioBlockOf(int block, int blocks) {
    return 'Blok $block z $blocks';
  }

  @override
  String get cardioEndSession => 'Ukončit lekci';

  @override
  String get cardioSkipSession => 'Přeskočit lekci';

  @override
  String cardioIntervalsDone(int done, int total) {
    return 'Intervaly · kola $done z $total';
  }

  @override
  String get phaseClear => 'Vymazat';

  @override
  String get settingsLanguage => 'Jazyk';

  @override
  String get settingsLanguagePhone => 'Jako v telefonu';

  @override
  String get obLanguageTitle => 'Který jazyk chceš?';

  @override
  String get obLanguageHint => 'Později ho změníš v Profilu.';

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
    return '$first a $last';
  }

  @override
  String heartRateBelow(String bpm) {
    return '<$bpm tepů/min';
  }

  @override
  String heartRateFrom(String bpm) {
    return '$bpm+ tepů/min';
  }

  @override
  String get heartRateStrap => 'Pás';

  @override
  String get bandYellow => 'Žlutá';

  @override
  String get bandOrange => 'Oranžová';

  @override
  String get bandRed => 'Červená';

  @override
  String get bandPink => 'Růžová';

  @override
  String get bandPurple => 'Fialová';

  @override
  String get bandBlue => 'Modrá';

  @override
  String get bandGreen => 'Zelená';

  @override
  String get bandBrown => 'Hnědá';

  @override
  String get bandBlack => 'Černá';

  @override
  String get bandGrey => 'Šedá';

  @override
  String get bandOther => 'Guma';

  @override
  String get eqDumbbell => 'Jednoručky';

  @override
  String get eqAdjustableDumbbells => 'Nastavitelné jednoručky';

  @override
  String get eqDumbbellHandles => 'Nakládací jednoručky';

  @override
  String get eqBarbell => 'Velká činka';

  @override
  String get eqEzBar => 'EZ osa';

  @override
  String get eqTrapBar => 'Trap bar';

  @override
  String get eqSafetySquatBar => 'Osa safety squat';

  @override
  String get eqFixedBarbells => 'Osy s pevnou váhou';

  @override
  String get eqWeightPlates => 'Kotouče';

  @override
  String get eqKettlebell => 'Kettlebelly';

  @override
  String get eqMedicineBall => 'Medicinbal';

  @override
  String get eqSlamBall => 'Slam ball';

  @override
  String get eqSandbag => 'Sandbag';

  @override
  String get eqWeightVest => 'Zátěžová vesta';

  @override
  String get eqDipBelt => 'Opasek na dipy';

  @override
  String get eqAnkleWeights => 'Závaží na kotníky';

  @override
  String get eqFlatBench => 'Rovná lavička';

  @override
  String get eqAdjustableBench => 'Nastavitelná lavička';

  @override
  String get eqInclineBench => 'Šikmá lavička';

  @override
  String get eqDeclineBench => 'Lavička hlavou dolů';

  @override
  String get eqBenchPressStation => 'Lavička na benchpress';

  @override
  String get eqPreacherBench => 'Scottova lavička';

  @override
  String get eqSquatRack => 'Stojan na dřepy';

  @override
  String get eqPowerRack => 'Power rack';

  @override
  String get eqSmithMachine => 'Multipress';

  @override
  String get eqPullUpBar => 'Hrazda';

  @override
  String get eqDipStation => 'Bradla na dipy';

  @override
  String get eqCaptainsChair => 'Římská židle (zvedání nohou)';

  @override
  String get eqRomanChair => 'Lavička na hyperextenze';

  @override
  String get eqGluteHamDeveloper => 'GHD lavička';

  @override
  String get eqLandmine => 'Landmine';

  @override
  String get eqPlyoBox => 'Plyo box';

  @override
  String get eqStepPlatform => 'Step';

  @override
  String get eqDualCable => 'Dvojitá nastavitelná kladka';

  @override
  String get eqCableCrossover => 'Protisměrné kladky';

  @override
  String get eqSingleCable => 'Jednoduchá kladka';

  @override
  String get eqLatPulldown => 'Horní kladka';

  @override
  String get eqSeatedCableRow => 'Veslování na spodní kladce';

  @override
  String get eqRopeAttachment => 'Lano na kladku';

  @override
  String get eqStraightBarAttachment => 'Rovný adaptér';

  @override
  String get eqVBarAttachment => 'V adaptér';

  @override
  String get eqLatBarAttachment => 'Široká tyč na horní kladku';

  @override
  String get eqDHandles => 'D úchyty';

  @override
  String get eqAnkleStrap => 'Popruh na kotník';

  @override
  String get eqLegPress => 'Leg press';

  @override
  String get eqHackSquat => 'Hacken dřep';

  @override
  String get eqPendulumSquat => 'Pendulum dřep';

  @override
  String get eqBeltSquat => 'Belt squat';

  @override
  String get eqLegExtension => 'Předkopávání';

  @override
  String get eqSeatedLegCurl => 'Zakopávání v sedě';

  @override
  String get eqLyingLegCurl => 'Zakopávání vleže';

  @override
  String get eqStandingLegCurl => 'Zakopávání ve stoje';

  @override
  String get eqHipAbductor => 'Stroj na abduktory';

  @override
  String get eqHipAdductor => 'Stroj na adduktory';

  @override
  String get eqHipThrustMachine => 'Stroj na hip thrust';

  @override
  String get eqGluteKickback => 'Stroj na zanožování';

  @override
  String get eqStandingCalfRaise => 'Výpony ve stoje (stroj)';

  @override
  String get eqSeatedCalfRaise => 'Výpony v sedě (stroj)';

  @override
  String get eqChestPress => 'Tlak na hrudník (stroj)';

  @override
  String get eqInclineChestPress => 'Šikmý tlak na hrudník (stroj)';

  @override
  String get eqPecDeck => 'Peck deck / zadní ramena';

  @override
  String get eqShoulderPress => 'Tlak na ramena (stroj)';

  @override
  String get eqLateralRaiseMachine => 'Upažování (stroj)';

  @override
  String get eqRowMachine => 'Veslování s oporou hrudníku (stroj)';

  @override
  String get eqTBarRow => 'T-bar veslování';

  @override
  String get eqPulldownMachine => 'Stahování na kotouče (stroj)';

  @override
  String get eqPulloverMachine => 'Stroj na pullover';

  @override
  String get eqAssistedPullUp => 'Asistované shyby / dipy';

  @override
  String get eqBicepCurlMachine => 'Bicepsový stroj';

  @override
  String get eqTricepsMachine => 'Stroj na triceps / dipy';

  @override
  String get eqBackExtension => 'Stroj na záda (extenze)';

  @override
  String get eqReverseHyper => 'Reverse hyper';

  @override
  String get eqAbCrunchMachine => 'Stroj na zkracovačky';

  @override
  String get eqRotaryTorso => 'Rotace trupu (stroj)';

  @override
  String get eqResistanceBands => 'Odporové gumy';

  @override
  String get eqLoopBands => 'Smyčkové gumy';

  @override
  String get eqPullUpBands => 'Gumy na dopomoc u shybů';

  @override
  String get eqSuspensionTrainer => 'Závěsný systém (TRX)';

  @override
  String get eqRings => 'Gymnastické kruhy';

  @override
  String get eqTreadmill => 'Běžecký pás';

  @override
  String get eqRowingMachine => 'Veslařský trenažér';

  @override
  String get eqStationaryBike => 'Rotoped';

  @override
  String get eqRecumbentBike => 'Ležaté kolo (recumbent)';

  @override
  String get eqSpinBike => 'Spinningové kolo';

  @override
  String get eqAirBike => 'Air bike';

  @override
  String get eqElliptical => 'Eliptical';

  @override
  String get eqStairClimber => 'Schody';

  @override
  String get eqSkiErg => 'Ski erg';

  @override
  String get eqArmErgometer => 'Ruční ergometr';

  @override
  String get eqJumpRope => 'Švihadlo';

  @override
  String get eqPool => 'Bazén';

  @override
  String get eqAbWheel => 'Posilovací kolečko';

  @override
  String get eqStabilityBall => 'Gymnastický míč';

  @override
  String get eqBosu => 'BOSU';

  @override
  String get eqFoamRoller => 'Pěnový válec';

  @override
  String get eqExerciseMat => 'Podložka na cvičení';

  @override
  String get eqSled => 'Tlačné sáně';

  @override
  String get eqBattleRopes => 'Battle ropes';

  @override
  String get eqClimbingRope => 'Šplhací lano';

  @override
  String get eqStretchingStrap => 'Protahovací popruh';

  @override
  String get eqParallettes => 'Paraletky';

  @override
  String get eqHandGripper => 'Posilovač stisku';

  @override
  String get eqWristRoller => 'Navíječ na zápěstí';

  @override
  String get eqTire => 'Pneumatika';

  @override
  String get eqSledgehammer => 'Palice';

  @override
  String get permCamera =>
      'Focení postupových fotek a fotek vlastních cviků. Zůstávají v tomto iPhonu a nikdy se nikam nenahrávají.';

  @override
  String get permPhotos =>
      'Výběr postupových fotek a fotek vlastních cviků. Zůstávají v tomto iPhonu a nikdy se nikam nenahrávají.';

  @override
  String get permHealthRead =>
      'Čte tělesnou váhu, tělesný tuk a beztukovou hmotu, aby ukázala jejich vývoj (zůstává v tomto iPhonu), importuje tréninky z jiných aplikací včetně tepu a čte spánek, tep, variabilitu tepu, dechovou frekvenci, okysličení krve, teplotu zápěstí, kroky, aktivní energii a VO₂ max, aby ohodnotila tvůj spánek a regeneraci. Když se přihlásíš, importované tréninky se synchronizují s tvým účtem; data o spánku, srdci a aktivitě jen tehdy, když to zapneš.';

  @override
  String get permHealthWrite =>
      'Ukládá do Apple Health dokončené tréninky, včetně trasy aktivity sledované přes GPS, tělesnou váhu a tělesný tuk.';

  @override
  String get permLocation =>
      'Měří vzdálenost a kreslí trasu běhu, chůze, jízdy nebo túry, u které zvolíš sledování přes GPS. Poloha se čte jen během záznamu této aktivity. Trasa se neposílá na náš server; lze ji uložit do Apple Health.';

  @override
  String get permLocationAlways =>
      'Sore Today nikdy nežádá o tvoji polohu nepřetržitě. Čte ji jen během záznamu aktivity, u které zvolíš sledování přes GPS, i se zamčenou obrazovkou.';

  @override
  String get permBluetooth =>
      'Čte tep z hrudního pásu nebo pásku na paži během tréninku.';

  @override
  String get permWatchHealthRead => 'Ukazuje tvůj tep během tréninku.';

  @override
  String get permWatchHealthWrite =>
      'Ukládá tréninky s tepem, kaloriemi, vzdáleností a trasami do Apple Health.';

  @override
  String get permWatchLocation =>
      'Zaznamenává trasu, vzdálenost a tempo tvých venkovních běhů, jízd, túr a plavání.';

  @override
  String get healthPrivacyTitle => 'Jak Sore Today používá zdravotní data';

  @override
  String get healthPrivacyReads =>
      'Čte spánek, tep, klidový tep, variabilitu tepu, dýchání, okysličení krve, teplotu kůže, kroky, aktivní energii, VO₂ max, tělesnou váhu, tělesný tuk, beztukovou hmotu a tréninky z jiných aplikací, aby ukázala tvoji připravenost, regeneraci, tělo a trénink.';

  @override
  String get healthPrivacyWrites =>
      'Zapisuje tréninky, které dokončíš, včetně vzdálenosti a trasy, a tělesnou váhu a tělesný tuk, které zapíšeš.';

  @override
  String get healthPrivacyAccount =>
      'Bez účtu to všechno zůstává v tomto telefonu. S účtem se tréninky z jiných aplikací synchronizují s tvými tréninky a data o spánku, srdci a aktivitě jen tehdy, když zapneš Synchronizovat zdravotní data. Tělesná váha, tělesný tuk a beztuková hmota načtené z Health Connect tento telefon nikdy neopustí.';

  @override
  String get healthPrivacyNever =>
      'Data se nikdy neprodávají a nikdy se nepoužívají k reklamě.';

  @override
  String get healthPrivacyOpen => 'Přečíst zásady ochrany soukromí';

  @override
  String get healthPrivacyClose => 'Zavřít';

  @override
  String get waWarmupsDone => 'Rozcvičky hotové';

  @override
  String get waSkipSet => 'Přeskočit sérii';

  @override
  String get waAddSet => 'Přidat sérii';

  @override
  String get waChangeExercise => 'Změnit cvik';

  @override
  String get waSkipExercise => 'Přeskočit cvik';

  @override
  String get waCompleteExercise => 'Dokončit cvik';

  @override
  String get waEffort => 'Úsilí';

  @override
  String get waEndWorkout => 'Ukončit trénink';

  @override
  String get waNotes => 'Poznámky';

  @override
  String get waMoreOnIphone => 'Více v iPhonu';

  @override
  String get waChange => 'Změnit';

  @override
  String get waRepsInReserve => 'Opakování v rezervě';

  @override
  String get waDone => 'Hotovo';

  @override
  String get waSaved => 'Uloženo';

  @override
  String waSavedKm(String km) {
    return 'Uloženo · $km km';
  }

  @override
  String waStartingNow(String name) {
    return 'Začíná $name';
  }

  @override
  String waNextIn(String phase) {
    return '$phase za';
  }

  @override
  String get waAboveRange => 'Nad rozsahem · zvolni';

  @override
  String get waBelowRange => 'Pod rozsahem · přidej';

  @override
  String waAboveZone(String zone) {
    return 'Nad zónou $zone · zvolni';
  }

  @override
  String waBelowZone(String zone) {
    return 'Pod zónou $zone · přidej';
  }

  @override
  String get waGoalReached => 'Cíl splněn · pokračuj, nebo ukonči';

  @override
  String get waPausedOnIphone => 'Pauza na iPhonu';

  @override
  String get waResumed => 'Pokračuje se';

  @override
  String get waPaused => 'Pozastaveno';

  @override
  String waOf(String index, String count) {
    return '$index z $count';
  }

  @override
  String get waStillGoing => 'Ještě cvičíš?';

  @override
  String get waNothingLogged => 'Delší dobu žádný zápis.';

  @override
  String get waIphoneUnreachable => 'iPhone není dostupný.';

  @override
  String get waKeepGoing => 'Pokračovat';

  @override
  String get waStopOnWatch => 'Zastavit na hodinkách';

  @override
  String get waStopSavesNothing =>
      'Zastavení na hodinkách do Zdraví nic neuloží.';

  @override
  String get waNotConnected => 'iPhone nepřipojen';

  @override
  String get waNotConnectedKept =>
      'iPhone nepřipojen. Série zůstávají v hodinkách.';

  @override
  String waZone(String zone) {
    return 'Zóna $zone';
  }

  @override
  String waZoneShort(String zone) {
    return 'Z$zone';
  }

  @override
  String get waInRange => 'V rozsahu';

  @override
  String get waBelow => 'Pod · přidej';

  @override
  String get waAbove => 'Nad · zvolni';

  @override
  String get waSuggestedSame => 'Návrh · stejné jako minule';

  @override
  String get waSuggestedOnly => 'Návrh · bez minula';

  @override
  String get waSuggested => 'Doporučeno';

  @override
  String get waLastTime => 'Minule';

  @override
  String get waEnteredOnPhone => 'Zadáno v telefonu';

  @override
  String get waEnteredOther => 'Ostatní';

  @override
  String get waEnteredShowOthers => 'Zadáno v telefonu. Ukázat návrh a minule';

  @override
  String get waUsePhone => 'Použít z telefonu';

  @override
  String get waExercises => 'Cviky';

  @override
  String waLast(String values) {
    return 'Minule $values';
  }

  @override
  String get waElapsed => 'Uplynulo';

  @override
  String get waVolume => 'Objem';

  @override
  String get waSets => 'Série';

  @override
  String get waHeartRate => 'Tep';

  @override
  String waHeartRateFrom(String source) {
    return 'Tep · $source';
  }

  @override
  String get waBackToSet => 'Zpět k sérii';

  @override
  String get waReps => 'Opakování';

  @override
  String get waWeight => 'Váha';

  @override
  String get waLoad => 'Zátěž';

  @override
  String get waStopAlert => 'Zastav korunkou nebo klepnutím';

  @override
  String get waTimeInZone => 'Čas v zóně';

  @override
  String get waNextSegment => 'Další úsek';

  @override
  String get waLeft => 'Zbývá';

  @override
  String get waDistance => 'Vzdálenost';

  @override
  String get waPace => 'Tempo';

  @override
  String get waAvgHeartRate => 'Prům. tep';

  @override
  String get waTarget => 'Cíl';

  @override
  String get waPlan => 'Plán';

  @override
  String get waResume => 'Pokračovat';

  @override
  String get waPause => 'Pozastavit';

  @override
  String get waLockWater => 'Zámek vody';

  @override
  String get waZoneAlerts => 'Upozornění na zóny';

  @override
  String get waEnd => 'Ukončit';

  @override
  String get waSkip => 'Přeskočit';

  @override
  String waNextIs(String name) {
    return 'Další: $name';
  }

  @override
  String get waNothingNext => 'Nic dalšího · poslední série hotová';

  @override
  String get waStartingOnIphone => 'Začíná na iPhonu…';

  @override
  String get waWorkout => 'Trénink';

  @override
  String get waOpenOnIphone => 'Otevřít na iPhonu';

  @override
  String get waFollow => 'Sledovat na hodinkách';

  @override
  String get waStart => 'Začít';

  @override
  String get waIphoneAway => 'iPhone mimo dosah · sync později';

  @override
  String get waNeedsIphone => 'Vyžaduje iPhone';

  @override
  String get waNoProgramDay => 'Žádný den programu k zahájení.';

  @override
  String get waStartOnIphone => 'Začni trénink na iPhonu a otevře se tady.';

  @override
  String get waOpenApp => 'Otevři Sore Today na iPhonu.';

  @override
  String get waComesFromIphone => 'Trénink přichází z iPhonu.';

  @override
  String get waNext => 'Další';

  @override
  String waSetCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count sérií',
      many: '$count sérií',
      few: '$count série',
      one: '1 série',
    );
    return '$_temp0';
  }

  @override
  String waExerciseCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count cviků',
      many: '$count cviků',
      few: '$count cviky',
      one: '1 cvik',
    );
    return '$_temp0';
  }

  @override
  String waSegmentCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count úseků',
      many: '$count úseků',
      few: '$count úseky',
      one: '1 úsek',
    );
    return '$_temp0';
  }

  @override
  String get waTime => 'Čas';

  @override
  String get waFinishWorkout => 'Dokončit trénink';

  @override
  String get waDiscard => 'Zahodit';

  @override
  String get waFinishOffline =>
      'iPhone nepřipojen: Dokončit uloží do Zdraví tady; iPhone to dostane, až se jeho appka otevře.';

  @override
  String get waDiscardQuestion => 'Zahodit tento trénink?';

  @override
  String get waDiscardWorkout => 'Zahodit trénink';

  @override
  String get waKeepIt => 'Nechat';

  @override
  String get waDiscardNote => 'Do Zdraví ani do iPhonu se nic neuloží.';

  @override
  String get waWhere => 'Kde';

  @override
  String get waPool => 'Bazén';

  @override
  String get waOpenWater => 'Otevřená voda';

  @override
  String get waOutdoor => 'Venku';

  @override
  String get waIndoor => 'Uvnitř';

  @override
  String get waHowDidItFeel => 'Jaké to bylo?';

  @override
  String get waCardioDone => 'Kardio hotové';

  @override
  String get waCardio => 'Kardio';

  @override
  String waMinutesShort(String count) {
    return '${count}m';
  }

  @override
  String get waPhaseWarmup => 'Rozcvička';

  @override
  String get waPhaseWork => 'Práce';

  @override
  String get waPhaseRest => 'Pauza';

  @override
  String get waPhaseCooldown => 'Zklidnění';

  @override
  String get waPhaseSteady => 'Rovnoměrně';

  @override
  String waWeek(String week) {
    return 'Týden $week';
  }

  @override
  String waSetNumber(String index, String count) {
    return 'Série $index/$count';
  }

  @override
  String waWarmupNumber(String index, String count) {
    return 'Rozcvička $index/$count';
  }

  @override
  String waWarmupNumberShort(String index, String count) {
    return 'R$index/$count';
  }

  @override
  String get waBodyweight => 'VV';

  @override
  String get waTypeSet => 'Série';

  @override
  String get waTypeWarmup => 'Rozcvička';

  @override
  String get waTypeDrop => 'Drop set';

  @override
  String get waTypePartial => 'Částečná';

  @override
  String get waTypeHold => 'Výdrž';

  @override
  String get waTypeMyoRep => 'Myo-rep';

  @override
  String get waTypeExtra => 'Série navíc';

  @override
  String waSetOf(String kind, String index, String count) {
    return '$kind $index z $count';
  }

  @override
  String waBpm(String bpm) {
    return '$bpm tepů/min';
  }

  @override
  String waBpmUpTo(String bpm) {
    return 'Do $bpm tepů/min';
  }

  @override
  String waBpmFrom(String bpm) {
    return 'Od $bpm tepů/min';
  }

  @override
  String get waTalkFull => 'Zvládneš mluvit v celých větách';

  @override
  String get waTalkShort => 'Zvládneš mluvit v krátkých větách';

  @override
  String get waTalkFew => 'Jen pár slov najednou';

  @override
  String get waTalkNone => 'Na mluvení moc těžké';

  @override
  String waRound(String round, String rounds) {
    return 'Kolo $round z $rounds';
  }

  @override
  String get waToday => 'Dnes';

  @override
  String waTodayIs(String name) {
    return 'Dnes: $name';
  }

  @override
  String get waNothingPlanned => 'Žádný trénink v plánu';

  @override
  String get waWidgetAbout =>
      'Dnešní trénink, nebo série a pauza rozdělaného tréninku.';

  @override
  String waRestOver(String detail) {
    return 'Konec pauzy · $detail';
  }

  @override
  String get waNotUpdating => 'Neaktualizuje se · Otevři appku';

  @override
  String get waSwapOriginal => 'Cvik z plánu';

  @override
  String get waSwapPlanned => 'V plánu';

  @override
  String get waSwapElsewhere => 'Jiné vybavení';

  @override
  String get waSwapSameMuscle => 'Stejný sval';
}
