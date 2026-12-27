// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Slovak (`sk`).
class AppLocalizationsSk extends AppLocalizations {
  AppLocalizationsSk([String locale = 'sk']) : super(locale);

  @override
  String get appName => 'Sore Today';

  @override
  String get ppSearchHint => 'Hľadať podľa názvu';

  @override
  String ppCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count plánov',
      many: '$count plánov',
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
      other: 'Zobraziť $count plánov',
      many: 'Zobraziť $count plánov',
      few: 'Zobraziť $count plány',
      one: 'Zobraziť 1 plán',
      zero: 'Nevyhovuje žiadny plán',
    );
    return '$_temp0';
  }

  @override
  String get ppType => 'Typ';

  @override
  String get ppTypePrograms => 'Programy';

  @override
  String get ppTypeOneMuscle => 'Jedna svalová partia';

  @override
  String get ppTypeRoutines => 'Rutiny';

  @override
  String get ppDays => 'Dni v týždni';

  @override
  String ppDaysOf(String days) {
    return 'Dni v týždni: $days';
  }

  @override
  String ppOr(String first, String last) {
    return '$first alebo $last';
  }

  @override
  String get ppFor => 'Pre koho je';

  @override
  String get ppForAnyone => 'Pre každého';

  @override
  String get ppForWomen => 'Ženy';

  @override
  String get ppForMen => 'Muži';

  @override
  String get ppMadeForWomen => 'Pre ženy';

  @override
  String get ppMadeForMen => 'Pre mužov';

  @override
  String get ppAllLevels => 'Všetky úrovne';

  @override
  String ppLevelRange(String from, String to) {
    return '$from až $to';
  }

  @override
  String get ppNothingTitle => 'Tomuto všetkému nevyhovuje žiadny plán';

  @override
  String ppNothingLeaveOut(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Vynechaj jeden z týchto filtrov:',
      many: 'Vynechaj jeden z týchto filtrov:',
      few: 'Vynechaj jeden z týchto filtrov:',
      one: 'Vynechaj tento filter:',
    );
    return '$_temp0';
  }

  @override
  String get ppNothingMore => 'Skús iný názov alebo menej filtrov.';

  @override
  String get ppInRoutines => 'V tvojich rutinách';

  @override
  String get ppFolderOwned =>
      'Rutiny z tohto priečinka už máš. Ďalším pridaním vznikne kópia a tvoje zostanú, ako sú.';

  @override
  String get ppPlanOwned =>
      'Toto už máš. Ďalším pridaním vznikne kópia a tvoje zostane, ako je.';

  @override
  String ppAddFolder(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Pridať priečinok s $count rutinami',
      many: 'Pridať priečinok s $count rutinami',
      few: 'Pridať priečinok s $count rutinami',
      one: 'Pridať priečinok s 1 rutinou',
    );
    return '$_temp0';
  }

  @override
  String get ppFolderLoadFailed => 'Tento priečinok sa nepodarilo načítať.';

  @override
  String get ppAddCopy => 'Pridať ďalšiu kópiu';

  @override
  String ppAddRoutine(String name) {
    return 'Pridať $name';
  }

  @override
  String bpDaysPerWeek(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dní v týždni',
      many: '$count dní v týždni',
      few: '$count dni v týždni',
      one: '1 deň v týždni',
    );
    return '$_temp0';
  }

  @override
  String bpDaysPerWeekRange(int fewest, int most) {
    return '$fewest–$most dní v týždni';
  }

  @override
  String get bpOwned => 'V tvojich programoch';

  @override
  String get bpOwnedNote =>
      'Tento program už máš. Tvoja kópia si drží týždne, cykly a tréningy.';

  @override
  String get bpStart => 'Začať program';

  @override
  String get bpOpen => 'Otvoriť môj program';

  @override
  String bpWeekOf(String unit, int week, String label) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'Cyklus',
      'other': 'Týždeň',
    });
    return '$_temp0 $week · $label';
  }

  @override
  String get bpLoadFailed => 'Tento program sa nepodarilo načítať.';

  @override
  String get weekPlanTitle => 'Plán týždňa';

  @override
  String get weekThisWeek => 'Tento týždeň';

  @override
  String get weekEdit => 'Upraviť plán';

  @override
  String get weekRestDay => 'Deň voľna';

  @override
  String get weekToday => 'Dnes';

  @override
  String get weekStart => 'Začať';

  @override
  String weekStartRoutine(String routine) {
    return 'Začať $routine';
  }

  @override
  String get weekDone => 'Hotovo';

  @override
  String get weekDoneToday => 'Dnes hotovo';

  @override
  String weekMovedFrom(String day) {
    return 'Presunuté z $day';
  }

  @override
  String weekMovedTo(String day) {
    return 'Presunuté na $day';
  }

  @override
  String get weekMove => 'Presunúť na iný deň';

  @override
  String weekMoveTitle(String routine) {
    return 'Presunúť $routine na';
  }

  @override
  String get weekMoveHere => 'Presunúť sem tréning';

  @override
  String get weekMoveHereTitle => 'Ktorý tréning?';

  @override
  String get weekMoveHint => 'Zmení sa len tento týždeň';

  @override
  String get weekUndoMoves => 'Vrátiť presuny tohto týždňa';

  @override
  String get weekPlanYourWeek => 'Naplánuj si týždeň';

  @override
  String get weekPlanYourWeekHint =>
      'Daj každému tréningovému dňu rutinu a Dnes bude vedieť, čo je na rade.';

  @override
  String get weekEditorHint =>
      'Vyber rutinu pre každý deň, keď trénuješ; ostatné dni sú voľno. Presun tréningu na obrazovke Dnes zmení len daný týždeň.';

  @override
  String get weekProgramNote =>
      'Teraz ideš podľa programu, takže Dnes ukazuje jeho dni. Plán týždňa nastúpi, keď žiadny program nebeží alebo je pozastavený.';

  @override
  String weekTrainingDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tréningových dní v týždni',
      many: '$count tréningových dní v týždni',
      few: '$count tréningové dni v týždni',
      one: '1 tréningový deň v týždni',
      zero: 'Zatiaľ žiadne tréningové dni',
    );
    return '$_temp0';
  }

  @override
  String get weekRoutines => 'Tvoje rutiny';

  @override
  String get weekNoRoutines =>
      'Najprv si vytvor rutinu; plán týždňa sa skladá z tvojich rutín.';

  @override
  String get bodyTitle => 'Telesná váha';

  @override
  String get bodyLatest => 'Posledná';

  @override
  String get bodyLog => 'Zapísať váhu';

  @override
  String get bodyLogFirst => 'Zapíš svoju telesnú váhu';

  @override
  String get bodyLogFirstHint => 'Sleduj ju v čase aj na ceste k cieľu';

  @override
  String get bodyNewTitle => 'Nové váženie';

  @override
  String get bodyEditTitle => 'Upraviť váženie';

  @override
  String bodyWeightField(String unit) {
    return 'Váha ($unit)';
  }

  @override
  String get bodyDate => 'Dátum';

  @override
  String get bodyInvalid => 'Zadaj váhu';

  @override
  String get bodyReplaces => 'Nahradí váženie z toho dňa.';

  @override
  String get bodySave => 'Uložiť';

  @override
  String get bodyDelete => 'Vymazať váženie';

  @override
  String get bodyDeleted => 'Váženie vymazané';

  @override
  String get bodyHistory => 'Váženia';

  @override
  String get bodyEmpty => 'Zatiaľ žiadne váženia.';

  @override
  String get bodyChartNeedsTwo => 'Graf sa ukáže po druhom vážení.';

  @override
  String get bodyToday => 'Dnes';

  @override
  String get bodyYesterday => 'Včera';

  @override
  String get bodyGoalTitle => 'Cieľová váha';

  @override
  String get bodyGoalHint => 'Zmeny smerom k nej sú zelené, od nej jantárové.';

  @override
  String get bodyGoalNone => 'Bez cieľa';

  @override
  String bodyGoalIs(String weight) {
    return 'Cieľ $weight';
  }

  @override
  String bodyGoalLeft(String amount) {
    return 'zostáva $amount';
  }

  @override
  String get bodyGoalReached => 'splnené';

  @override
  String get bodyGoalClear => 'Odstrániť cieľ';

  @override
  String get bodyAreaTitle => 'Telo';

  @override
  String get bodyTabWeight => 'Váha';

  @override
  String get bodyTabMeasurements => 'Miery';

  @override
  String get bodyTabPhotos => 'Fotky';

  @override
  String get measureBodyFat => 'Telesný tuk';

  @override
  String get measureNeck => 'Krk';

  @override
  String get measureShoulders => 'Ramená';

  @override
  String get measureChest => 'Hrudník';

  @override
  String get measureWaist => 'Pás';

  @override
  String get measureHips => 'Boky';

  @override
  String get measureBicepsLeft => 'Ľavý biceps';

  @override
  String get measureBicepsRight => 'Pravý biceps';

  @override
  String get measureForearmLeft => 'Ľavé predlaktie';

  @override
  String get measureForearmRight => 'Pravé predlaktie';

  @override
  String get measureThighLeft => 'Ľavé stehno';

  @override
  String get measureThighRight => 'Pravé stehno';

  @override
  String get measureCalfLeft => 'Ľavé lýtko';

  @override
  String get measureCalfRight => 'Pravé lýtko';

  @override
  String get measureLog => 'Zapísať miery';

  @override
  String get measureNewTitle => 'Nové miery';

  @override
  String get measureNewHint => 'Vyplň, čo máš zmerané; zvyšok nechaj prázdny.';

  @override
  String get measureEditTitle => 'Upraviť meranie';

  @override
  String get measureEmpty =>
      'Zatiaľ žiadne miery. Zmeraj sa z času na čas a uvidíš, ako sa telo mení.';

  @override
  String get measureNever => 'Nezmerané';

  @override
  String get measureInvalid => 'Zadaj zmysluplnú hodnotu';

  @override
  String get measureReplaces => 'Nahradí, čo je z toho dňa zapísané.';

  @override
  String get measureDelete => 'Vymazať meranie';

  @override
  String get measureDeleted => 'Meranie vymazané';

  @override
  String get measureHistory => 'História';

  @override
  String get measureChartNeedsTwo => 'Graf sa ukáže po druhom meraní.';

  @override
  String get photoAdd => 'Pridať fotku';

  @override
  String get photoTake => 'Odfotiť';

  @override
  String get photoPick => 'Vybrať z galérie';

  @override
  String get photoPrivacy =>
      'Fotky pokroku zostávajú v tomto telefóne. Nikdy sa nenahrávajú, nesynchronizujú ani nie sú v zálohách a exportoch tejto appky.';

  @override
  String get photoEmpty =>
      'Zatiaľ žiadne fotky pokroku. Odfoť sa každých pár týždňov v rovnakom svetle a póze.';

  @override
  String get photoPoseFront => 'Spredu';

  @override
  String get photoPoseSide => 'Zboku';

  @override
  String get photoPoseBack => 'Zozadu';

  @override
  String get photoPoseNone => 'Bez pózy';

  @override
  String get photoPose => 'Póza';

  @override
  String get photoNewTitle => 'Nová fotka pokroku';

  @override
  String get photoEditTitle => 'Fotka';

  @override
  String get photoCompare => 'Porovnať';

  @override
  String get photoCompareNeedsTwo =>
      'Na porovnanie pridaj fotky z dvoch rôznych dní.';

  @override
  String get photoDelete => 'Vymazať fotku';

  @override
  String get photoDeleteConfirm =>
      'Vymazať túto fotku z telefónu? Nedá sa to vrátiť.';

  @override
  String get photoCancel => 'Zrušiť';

  @override
  String get photoDeleted => 'Fotka vymazaná';

  @override
  String get photoFailed =>
      'Fotku sa nepodarilo pridať. Povoľ prístup ku kamere alebo fotkám v nastaveniach telefónu.';

  @override
  String get healthAppleHealth => 'Apple Health';

  @override
  String get healthConnect => 'Health Connect';

  @override
  String healthSync(String store) {
    return 'Synchronizovať s $store';
  }

  @override
  String get healthUnavailable => 'V tomto zariadení nie je k dispozícii.';

  @override
  String get healthNeedsInstall =>
      'Nainštaluj alebo aktualizuj Health Connect.';

  @override
  String healthDenied(String store) {
    return 'Prístup nebol udelený. Môžeš ho povoliť v $store.';
  }

  @override
  String get wellnessAllow => 'Povoliť dáta o spánku a srdci';

  @override
  String get wellnessAllowHint =>
      'Spánok, HRV, tep, dýchanie, SpO₂, teplota. Len na čítanie.';

  @override
  String get wellnessDelete => 'Vymazať dáta Wellness';

  @override
  String wellnessDeleteHint(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count uložených dní',
      many: '$count uložených dní',
      few: '$count uložené dni',
      one: '1 uložený deň',
      zero: 'Nič uložené',
    );
    return '$_temp0';
  }

  @override
  String get wellnessDeleteTitle => 'Vymazať dáta Wellness?';

  @override
  String wellnessDeleteBody(String store) {
    return 'Z tohto telefónu a pri synchronizácii aj z tvojho účtu zmizne každá uložená noc a každý check-in. Tréningy a telesná váha zostanú. $store si svoje dáta ponechá.';
  }

  @override
  String hbUse(String store) {
    return 'Používať $store';
  }

  @override
  String hbUseSub(String store) {
    return 'Čítaj váhu z $store alebo ju zapisuj tu';
  }

  @override
  String hbOffer(String store) {
    return 'Máš váhu alebo inú appku, ktorá ukladá do $store? Čítaj odtiaľ váhu, telesný tuk a beztukovú hmotu. Zostanú v tomto telefóne.';
  }

  @override
  String hbOn(String store) {
    return 'Váha, telesný tuk a beztuková hmota sú z $store a zostávajú v tomto telefóne. Váha zapísaná tu má v daný deň prednosť.';
  }

  @override
  String hbNothing(String store) {
    return 'Z $store nič neprišlo. Ak tam tvoja váha je, over, či ju Sore Today smie čítať: v appke Zdravie, tvoj profil, potom Appky.';
  }

  @override
  String hbNothingAndroid(String store) {
    return 'Z $store nič neprišlo. Ak tam tvoja váha je, over, či ju Sore Today smie čítať v povoleniach appiek v $store.';
  }

  @override
  String hbNothingSub(String store) {
    return 'V $store zatiaľ nič nie je. Zapíš váhu tu';
  }

  @override
  String hbFailed(String store) {
    return 'Nepodarilo sa otvoriť $store';
  }

  @override
  String hbFrom(String store) {
    return '$store';
  }

  @override
  String hbSheetFromStore(String store) {
    return 'Táto váha je z $store; zmeň alebo vymaž ju tam. Váha uložená tu ju pre tento deň nahradí.';
  }

  @override
  String hbStop(String store) {
    return 'Prestať čítať z $store';
  }

  @override
  String get hbComposition => 'Zloženie tela';

  @override
  String get hbBodyFat => 'Telesný tuk';

  @override
  String get hbLeanMass => 'Beztuková hmota';

  @override
  String get hbFatMass => 'Tuková hmota';

  @override
  String get hbFatMassHint =>
      'Váha krát telesný tuk, v dňoch, ktoré majú oboje.';

  @override
  String hbChangeSince(String change, String day) {
    return '$change od $day';
  }

  @override
  String hbNoneRecent(String day) {
    return '$day · za posledné 3 mesiace nič';
  }

  @override
  String get hbReadAll => 'Načítať všetko znova';

  @override
  String hbReadingNow(String store) {
    return 'Číta sa $store…';
  }

  @override
  String get hbReadJustNow => 'Práve aktualizované';

  @override
  String get hbReadUnderMinute => 'Načítané pred menej ako minútou';

  @override
  String hbReadMinutesAgo(int minutes) {
    return 'Načítané pred $minutes min';
  }

  @override
  String hbReadHoursAgo(int hours) {
    return 'Načítané pred $hours h';
  }

  @override
  String hbReadOn(String day) {
    return 'Načítané $day';
  }

  @override
  String hbReadNothingNew(String store) {
    return 'V $store nie je nič nové';
  }

  @override
  String hbReadNew(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count nových hodnôt',
      many: '$count nových hodnôt',
      few: '$count nové hodnoty',
      one: '1 nová hodnota',
    );
    return '$_temp0';
  }

  @override
  String hbReadFailed(String store) {
    return '$store sa teraz nepodarilo načítať. Potiahni nadol a skús to znova.';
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
    return 'vynechané ako nepravdepodobné: $count';
  }

  @override
  String hbSumTitle(String store, String parts) {
    return 'Načítané z $store: $parts';
  }

  @override
  String get remindGroup => 'Plán a pripomienky';

  @override
  String get remindWeekPlanHint => 'Rutina na každý tréningový deň';

  @override
  String get remindWorkout => 'Pripomienka tréningu';

  @override
  String get remindWorkoutHint =>
      'V dňoch s naplánovaným tréningom, ktorý ešte nezačal';

  @override
  String get remindTime => 'Pripomenúť o';

  @override
  String get remindDenied =>
      'Upozornenia sú pre Sore Today vypnuté. Povoľ ich v nastaveniach systému.';

  @override
  String get remindTitle => 'Čas na tréning';

  @override
  String get remindBody => 'Na dnes je naplánovaný tréning.';

  @override
  String get remindKeepAwake => 'Nechať displej zapnutý';

  @override
  String get ciRemindTitle => 'Ranný check-in';

  @override
  String get ciRemindBody => 'Ako sa dnes cítiš? Tri rýchle otázky.';

  @override
  String get ciRemindRow => 'Pripomienka check-inu';

  @override
  String ciRemindAt(String time) {
    return 'Pripomenúť o $time';
  }

  @override
  String get ciRemindHint => 'Jedno upozornenie, kým dnešný check-in čaká.';

  @override
  String get ciRemindNeedsCheckIn =>
      'Chodí, len keď je zapnutý denný check-in.';

  @override
  String get remindKeepAwakeHint => 'Kým je otvorený tréning';

  @override
  String get rtFreeWorkout => 'Voľný tréning';

  @override
  String get rtEmptyWorkoutTitle => 'Pridaj prvý cvik';

  @override
  String get rtEmptyWorkoutBody =>
      'Trénuj dnes, čo chceš. Po dokončení si to môžeš nechať ako rutinu.';

  @override
  String get rtReorderExercises => 'Zmeniť poradie cvikov';

  @override
  String get rtReorder => 'Zmeniť poradie';

  @override
  String get rtReorderHint => 'Potiahni cvik tam, kde ho chceš mať.';

  @override
  String get rtDiscardWorkout => 'Zahodiť tréning';

  @override
  String get workoutPause => 'Pozastaviť tréning';

  @override
  String get workoutResumeAction => 'Pokračovať v tréningu';

  @override
  String get workoutPaused => 'Pozastavené';

  @override
  String get workoutPausedBody => 'Hodiny tréningu aj časovač pauzy stoja.';

  @override
  String get workoutResume => 'Pokračovať';

  @override
  String get rtDiscardWorkoutTitle => 'Zahodiť tento tréning?';

  @override
  String get rtDiscardWorkoutBody => 'Vymaže sa všetko, čo je v ňom zapísané.';

  @override
  String get rtSaveAsRoutine => 'Uložiť ako rutinu';

  @override
  String get rtRoutineSaved => 'Uložené do tvojich rutín';

  @override
  String get rtUpdateRoutine => 'Aktualizovať rutinu';

  @override
  String get rtUpdateRoutineBody => 'Tréning bol iný, než hovorí rutina.';

  @override
  String get rtRoutineUpdated => 'Rutina aktualizovaná';

  @override
  String get rtRoutineName => 'Názov rutiny';

  @override
  String get rtRoutineNameHint => 'napr. Horná časť tela';

  @override
  String get rtSegmentProgram => 'Program';

  @override
  String get rtSegmentRoutines => 'Rutiny';

  @override
  String get rtNoRoutinesTitle => 'Zatiaľ žiadne rutiny';

  @override
  String get rtNoRoutinesBody =>
      'Rutina je tréning, ktorý opakuješ: cviky a ich série. Zostav si vlastnú alebo začni od šablóny.';

  @override
  String get rtNewRoutine => 'Nová rutina';

  @override
  String get rtEditRoutine => 'Upraviť rutinu';

  @override
  String get rtRoutineEmptyBody => 'Pridaj cviky, z ktorých sa rutina skladá.';

  @override
  String get rtRoutinesHint =>
      'Ťuknutím rutinu otvoríš · potiahnutím zmeníš poradie';

  @override
  String get rtBrowseTemplates => 'Hotové rutiny';

  @override
  String get rtStart => 'Začať';

  @override
  String get rtStartWorkout => 'Začať tréning';

  @override
  String get rtRoutineOptions => 'Možnosti rutiny';

  @override
  String get rtNewFolder => 'Nový priečinok';

  @override
  String get rtFolderName => 'Názov priečinka';

  @override
  String get rtRenameFolder => 'Premenovať priečinok';

  @override
  String get rtRenameFolderAction => 'Premenovať';

  @override
  String get rtDeleteFolder => 'Vymazať priečinok';

  @override
  String rtDeleteFolderTitle(String name) {
    return 'Vymazať $name?';
  }

  @override
  String get rtDeleteFolderBody =>
      'Priečinok zmizne; jeho rutiny zostanú mimo priečinkov.';

  @override
  String get rtFolderOptions => 'Možnosti priečinka';

  @override
  String get rtNotInFolder => 'Mimo priečinka';

  @override
  String get rtMoveToFolder => 'Presunúť do priečinka';

  @override
  String get rtNoFolder => 'Bez priečinka';

  @override
  String rtFolderCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count rutín',
      many: '$count rutín',
      few: '$count rutiny',
      one: '1 rutina',
      zero: 'Prázdny',
    );
    return '$_temp0';
  }

  @override
  String rtCollapseFolder(String name) {
    return 'Zbaliť $name';
  }

  @override
  String rtExpandFolder(String name) {
    return 'Rozbaliť $name';
  }

  @override
  String get rtFoldersHint =>
      'Ťuknutím rutinu otvoríš · potiahnutím zmeníš poradie rutín a priečinkov alebo ich presunieš';

  @override
  String get rtDeleteRoutine => 'Vymazať';

  @override
  String rtDeleteRoutineTitle(String name) {
    return 'Vymazať $name?';
  }

  @override
  String get rtDeleteRoutineBody => 'Tréningy podľa nej zostanú v histórii.';

  @override
  String get rtRoutineNotFound => 'Táto rutina tu už nie je.';

  @override
  String rtLastTrained(String date) {
    return 'Naposledy $date';
  }

  @override
  String get rtAddToRoutines => 'Pridať k mojim rutinám';

  @override
  String get rtAddToPrograms => 'Pridať k mojim programom';

  @override
  String rtRoutineAdded(String name) {
    return '$name: pridané k tvojim rutinám';
  }

  @override
  String rtProgramStarted(String name) {
    return 'Tvoj program je teraz $name';
  }

  @override
  String rtDayCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dní',
      many: '$count dní',
      few: '$count dni',
      one: '1 deň',
    );
    return '$_temp0';
  }

  @override
  String get rtStartEmptyWorkout => 'Začať prázdny tréning';

  @override
  String get rtTodayTitle => 'Ideme trénovať?';

  @override
  String get rtMyRoutines => 'Moje rutiny';

  @override
  String get rtAllRoutines => 'Všetky rutiny';

  @override
  String get rtWorkoutInProgress => 'Prebieha tréning';

  @override
  String get rtOtherWorkout => 'Iný tréning';

  @override
  String get rtOtherWorkoutBody =>
      'Daj si dnes niečo iné. Program zostane tam, kde je.';

  @override
  String get rtOpenWorkoutTitle => 'Tréning už prebieha';

  @override
  String rtOpenWorkoutBody(String name) {
    return '$name ešte nie je dokončený.';
  }

  @override
  String get rtFinishAndStartNew => 'Dokončiť ho a začať nový';

  @override
  String get rtContinueWorkout => 'Pokračovať v tréningu';

  @override
  String get leaveWorkoutTitle => 'Odísť z tohto tréningu?';

  @override
  String get leaveWorkoutBody =>
      'Beží ďalej, kým ho nedokončíš alebo nezahodíš.';

  @override
  String get keepWorkoutRunning => 'Nechať tréning bežať';

  @override
  String get workoutInProgressResume => 'Pokračovať';

  @override
  String get workoutPausedBarTitle => 'Tréning pozastavený';

  @override
  String get workoutPausedBarOpen => 'Otvoriť';

  @override
  String get workoutInProgressBarHint => 'Otvoriť prebiehajúci tréning';

  @override
  String rtPausedBodyPlain(String day) {
    return 'Tvoje miesto čaká: po návrate je na rade $day.';
  }

  @override
  String get editProgramTitle => 'Upraviť program';

  @override
  String get editDayTitle => 'Upraviť deň';

  @override
  String get editEdit => 'Upraviť';

  @override
  String get editClose => 'Zavrieť';

  @override
  String get editDone => 'Hotovo';

  @override
  String get editAdd => 'Pridať';

  @override
  String get editCreate => 'Vytvoriť';

  @override
  String get editSaved => 'Program uložený';

  @override
  String get editFewer => 'Menej';

  @override
  String get editMore => 'Viac';

  @override
  String get editDragHandle => 'Potiahnutím zmeníš poradie';

  @override
  String get editDuplicate => 'Duplikovať';

  @override
  String editCopyName(String name) {
    return '$name (kópia)';
  }

  @override
  String get editDiscard => 'Zahodiť';

  @override
  String get editDiscardTitle => 'Zahodiť zmeny?';

  @override
  String get editDiscardBody => 'Zmeny, ktoré tu máš, nie sú uložené.';

  @override
  String get unsavedTitle => 'Uložiť zmeny?';

  @override
  String get unsavedKeepEditing => 'Upravovať ďalej';

  @override
  String get editCannotSave =>
      'Zatiaľ sa to nedá uložiť. Skontroluj názvy programu a jeho dní.';

  @override
  String get editNameRequired => 'Daj tomu názov.';

  @override
  String get editProblemProgramName => 'Program potrebuje názov';

  @override
  String get editProblemDayName => 'Každý deň potrebuje názov';

  @override
  String get editProblemNoDays => 'Pridaj aspoň jeden deň';

  @override
  String get editDayName => 'Názov dňa';

  @override
  String get editExtraSets => 'Série navyše povolené';

  @override
  String get editDayHint =>
      'Ťuknutím otvoríš série · podržaním alebo ťahaním zmeníš poradie · potiahnutím nabok odstrániš';

  @override
  String get editDayEmptyTitle => 'Zatiaľ žiadne cviky';

  @override
  String get editDayEmptyBody => 'Kým nejaký nepridáš, je to deň voľna.';

  @override
  String get editAddExercise => 'Pridať cvik';

  @override
  String get editExerciseOptions => 'Možnosti cviku';

  @override
  String get editSets => 'Upraviť série';

  @override
  String get editReplaceExercise => 'Vymeniť cvik';

  @override
  String get editSupersetWithNext => 'Superséria s ďalším';

  @override
  String get editLeaveSuperset => 'Vybrať zo supersérie';

  @override
  String get editSupersetOptions => 'Možnosti supersérie';

  @override
  String get editSupersetAdd => 'Pridať cvik do supersérie';

  @override
  String get editSupersetUnlink => 'Rozpojiť';

  @override
  String get editSupersetRemove => 'Zrušiť supersériu';

  @override
  String get editSupersetRemoved => 'Superséria zrušená.';

  @override
  String get editSupersetHelp =>
      'Jedna séria z každého cviku za sebou je kolo, potom pauza.';

  @override
  String get editRounds => 'Kolá';

  @override
  String get editRoundRest => 'Pauza po každom kole';

  @override
  String editRoundNumber(int number) {
    return 'Kolo $number';
  }

  @override
  String get editAddRound => 'Pridať kolo';

  @override
  String get editRemoveRound => 'Odobrať kolo';

  @override
  String editSupersetRounds(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count kôl',
      many: '$count kôl',
      few: '$count kolá',
      one: '1 kolo',
    );
    return '$_temp0';
  }

  @override
  String editSupersetRest(String rest) {
    return 'pauza $rest po každom kole';
  }

  @override
  String get editRemoveExercise => 'Odstrániť';

  @override
  String editExerciseRemoved(String name) {
    return '$name: odstránené';
  }

  @override
  String get editWarmups => 'Zahrievacie série';

  @override
  String get editAllSets => 'Všetky série';

  @override
  String get editAddSet => 'Pridať sériu';

  @override
  String get editRemoveSet => 'Odobrať sériu';

  @override
  String get editRepsHint => 'Opakovania, napr. 8-12';

  @override
  String get editTimeHint => 'Čas, napr. 30 s';

  @override
  String get editTextHint => 'Cieľ';

  @override
  String get editRirTooltip => 'Cieľové úsilie (RIR)';

  @override
  String get editRirNone => 'Bez RIR';

  @override
  String get editRirNoneLong => 'Bez cieľa RIR';

  @override
  String get editRirFailure => 'RIR 0 · do zlyhania';

  @override
  String get editRestTooltip => 'Pauza po sérii';

  @override
  String get editRestNone => 'Pauza nenastavená';

  @override
  String get editIntensityHint =>
      'Pridá sa po poslednej pracovnej sérii: drop sety, čiastočné opakovania, myo-reps, výdrže.';

  @override
  String get editFieldTarget => 'Cieľ';

  @override
  String get editPercentAdd => 'Záťaž v % z 1RM';

  @override
  String get editPercentField => '% z 1RM';

  @override
  String get editPercentHint => '75-80';

  @override
  String get editPercentMaxOf => '1RM cviku';

  @override
  String get editPercentMaxAnother => 'Iný cvik';

  @override
  String editPercentMaxKnown(String weight) {
    return '≈ $weight z posledných 4 mesiacov';
  }

  @override
  String get editPercentMaxUnknown =>
      'Zatiaľ neznáme: žiadne nedávne série do 12 opakovaní';

  @override
  String get editPercentMaxBodyweight =>
      'Cvik s vlastnou váhou: záťaž sa nepočíta';

  @override
  String get editFieldLoad => 'Záťaž';

  @override
  String get editFieldLoadHint => '-25%';

  @override
  String get editFieldRange => 'Rozsah pohybu';

  @override
  String get editFieldRangeHint => 'napr. polovica v natiahnutí';

  @override
  String get editFieldSeconds => 'Sekundy';

  @override
  String get editFieldPosition => 'Poloha';

  @override
  String get editFieldPositionHint => 'napr. v natiahnutí';

  @override
  String get editFieldTechnique => 'Technika';

  @override
  String get editFieldTechniqueHint => 'napr. rest-pause';

  @override
  String get editNotes => 'Poznámky';

  @override
  String get editRestNote => 'Pauza slovami';

  @override
  String get editRestNoteHint => 'napr. 2–3 min';

  @override
  String get editSlotNote => 'Poznámka k tomuto cviku';

  @override
  String get editSlotNoteHint => 'Na čo pri tomto cviku v tento deň myslieť';

  @override
  String get editReachTitle => 'Pre ktoré týždne je táto zmena?';

  @override
  String editReachThisWeek(int week) {
    return 'Len týždeň $week';
  }

  @override
  String get editReachThisWeekHint => 'Ostatné týždne zostanú, ako sú.';

  @override
  String editReachFromThisWeek(int week) {
    return 'Od týždňa $week ďalej';
  }

  @override
  String editReachFromThisWeekHint(int week, int last) {
    return 'Týždne $week–$last. Týždne predtým zostanú, ako sú.';
  }

  @override
  String get editReachEveryWeek => 'Každý týždeň';

  @override
  String editReachEveryWeekHint(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Všetkých $count týždňov, aj tie už odtrénované.',
      many: 'Všetkých $count týždňov, aj tie už odtrénované.',
      few: 'Všetky $count týždne, aj tie už odtrénované.',
      one: 'Celý program.',
    );
    return '$_temp0';
  }

  @override
  String get editReachCycleNote =>
      'Nový cyklus zopakuje program týždeň po týždni tak, ako ho tu necháš.';

  @override
  String get editProgramName => 'Názov programu';

  @override
  String get editProgramNameHint => 'napr. Horná / Dolná';

  @override
  String get editProgramSummary => 'Zhrnutie';

  @override
  String get editProgramSummaryHint => 'Jeden či dva riadky o programe';

  @override
  String get editProgramDescription => 'Popis';

  @override
  String get editProgramDescriptionHint => 'Ako ho cvičiť, ako pridávať';

  @override
  String get editDays => 'Dni';

  @override
  String editDaysOfWeek(int week) {
    return 'Dni tak, ako sú v týždni $week. Ťuknutím otvoríš cviky.';
  }

  @override
  String get editNoDays => 'Zatiaľ žiadne dni. Pridaj prvý.';

  @override
  String get editAddDay => 'Pridať deň';

  @override
  String get editDayOptions => 'Možnosti dňa';

  @override
  String get editDayExercises => 'Upraviť cviky';

  @override
  String get editDayKept =>
      'V tomto dni sú zapísané tréningy, preto zostáva. Ak z neho chceš deň voľna, vyber z neho cviky.';

  @override
  String get editRemoveDay => 'Odstrániť deň';

  @override
  String editDayRemoved(String name) {
    return '$name: odstránené';
  }

  @override
  String get editPickWeek => 'Zobraziť iný týždeň';

  @override
  String get editPlanByWeeks => 'Plánovať po týždňoch';

  @override
  String get editPlanByWeeksBody =>
      'Pre plán, ktorý sa z týždňa na týždeň mení: bloky, deloady, progresia. Bez týždňov je to jednoduchá sada rutín.';

  @override
  String get editAddWeeks => 'Pridať týždne';

  @override
  String get editAddWeek => 'Pridať týždeň';

  @override
  String get editWeeksCount => 'Týždne';

  @override
  String get editDaysCount => 'Dni';

  @override
  String get editBlockName => 'Názov bloku';

  @override
  String get editBlockNameHint => 'napr. Základ, Deload';

  @override
  String editWholeBlock(int first, int last) {
    return 'Premenovať celý blok (týždne $first–$last)';
  }

  @override
  String get editWeekNote => 'Poznámka k týždňu';

  @override
  String get editWeekNoteHint => 'O čom je tento týždeň';

  @override
  String get editRemoveWeek => 'Odstrániť týždeň';

  @override
  String get editWeekLocked =>
      'Týždne, ktoré máš v tomto cykle odtrénované, zostávajú na mieste, aby záznamy sedeli k svojmu týždňu.';

  @override
  String editWeekDuplicated(int week, int copy) {
    return 'Týždeň $week skopírovaný ako týždeň $copy';
  }

  @override
  String editWeekRemoved(int week) {
    return 'Týždeň $week odstránený';
  }

  @override
  String get editNoSchedule =>
      'Bez pevných dní: dni idú po poradí, kedykoľvek trénuješ.';

  @override
  String get editSetSchedule => 'Naplánovať dni v týždni';

  @override
  String get editRemoveSchedule => 'Odstrániť rozvrh';

  @override
  String editScheduleDay(String weekday) {
    return 'Čo trénovať: $weekday';
  }

  @override
  String get editReset => 'Vrátiť importovanú verziu';

  @override
  String get editResetTitle => 'Resetovať program?';

  @override
  String get editResetBody =>
      'Plán sa vráti do podoby, v akej bol importovaný. Záznamy zostanú. Nič sa neuloží, kým neťukneš na Uložiť.';

  @override
  String get editResetConfirm => 'Resetovať';

  @override
  String get editNewProgram => 'Nový program';

  @override
  String get dayPlanned => 'V pláne';

  @override
  String exerciseCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count cvikov',
      many: '$count cvikov',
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
  String get warmupEmptyBar => 'prázdna os';

  @override
  String get intensityLight => 'ľahko';

  @override
  String get intensityModerate => 'stredne';

  @override
  String get intensityHeavy => 'ťažko';

  @override
  String tempoLabel(String tempo) {
    return 'tempo $tempo';
  }

  @override
  String get extraSetsAllowed => 'série navyše povolené';

  @override
  String planRest(String rest) {
    return 'pauza $rest';
  }

  @override
  String get viewPlan => 'Zobraziť plán';

  @override
  String pausedSince(String date) {
    return 'Od $date';
  }

  @override
  String pausedBody(String unit, String day, int week) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'cyklus',
      'other': 'týždeň',
    });
    return 'Tvoje miesto čaká: po návrate je na rade $day, $_temp0 $week.';
  }

  @override
  String pausedBodyDone(String unit) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'priechod',
      'other': 'cyklus',
    });
    return 'Tento $_temp0 je hotový. Ďalší začneš, keď budeš v programe pokračovať.';
  }

  @override
  String get resumeProgram => 'Pokračovať v programe';

  @override
  String cycleLabel(String unit, int cycle) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'Priechod',
      'other': 'Cyklus',
    });
    return '$_temp0 $cycle';
  }

  @override
  String cycleDoneSummary(String unit, int done, int total) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'priechod',
      'other': 'cyklus',
    });
    return 'Hotové tréningy: $done z $total. Ak chceš ísť program znova, začni ďalší $_temp0; tento zostane v histórii.';
  }

  @override
  String startCycle(String unit, int cycle) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'priechod',
      'other': 'cyklus',
    });
    return 'Začať $_temp0 $cycle';
  }

  @override
  String lookBack(String unit) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'priechod',
      'other': 'cyklus',
    });
    return 'Pozrieť si $_temp0 spätne';
  }

  @override
  String get planOfTheDay => 'Plán na deň';

  @override
  String moreExercises(int count) {
    return '+ ďalšie: $count';
  }

  @override
  String get thisWeek => 'Tento týždeň';

  @override
  String workoutsOf(int done, int total) {
    return '$done/$total';
  }

  @override
  String dayNumber(int number) {
    return 'Deň $number';
  }

  @override
  String weekNote(String unit, int week) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'cyklus',
      'other': 'týždeň',
    });
    return 'Poznámka: $_temp0 $week';
  }

  @override
  String get lastWorkout => 'Posledný tréning';

  @override
  String get dayToday => 'dnes';

  @override
  String get dayYesterday => 'včera';

  @override
  String daysAgo(int days) {
    return 'pred $days dňami';
  }

  @override
  String programAdded(String program) {
    return '$program: pridané k tvojim programom';
  }

  @override
  String get obSkipSetup => 'Preskočiť nastavenie';

  @override
  String get obSkip => 'Preskočiť';

  @override
  String get obBack => 'Späť';

  @override
  String get obContinue => 'Pokračovať';

  @override
  String obProgress(int step, int total) {
    return 'Krok $step z $total';
  }

  @override
  String get obWelcomeTitle => 'Vitaj v Sore Today';

  @override
  String get obWelcomeBody =>
      'Celý tvoj tréning na jednom mieste. Čo tu môžeš robiť:';

  @override
  String get obWelcomeProgram => 'Ísť podľa programu';

  @override
  String get obWelcomeProgramHint =>
      'Týždeň po týždni, s naplánovanými sériami, opakovaniami a úsilím.';

  @override
  String get obWelcomeRoutines => 'Zostaviť si vlastné rutiny';

  @override
  String get obWelcomeRoutinesHint =>
      'Ulož si obľúbené tréningy a začínaj ich jedným ťuknutím.';

  @override
  String get obWelcomeSmart => 'Dostať smart tréning';

  @override
  String get obWelcomeSmartHint =>
      'Pre gym, kde práve trénuješ, a svaly, ktoré sú oddýchnuté.';

  @override
  String get obWelcomeProgress => 'Sledovať pokrok';

  @override
  String get obWelcomeProgressHint =>
      'Každá séria, každý rekord a tvoj rast sily.';

  @override
  String get obWelcomeStart => 'Poďme to nastaviť';

  @override
  String get obWelcomeTime =>
      'Zaberie to asi minútu. Všetko môžeš neskôr zmeniť.';

  @override
  String get obGoalTitle => 'Aký je tvoj hlavný cieľ?';

  @override
  String get obGoalHint =>
      'Pomôže nám to navrhnúť správne programy a tréningy.';

  @override
  String get obGoalLoseFat => 'Spáliť tuk';

  @override
  String get obGoalLoseFatHint =>
      'Trénuj pravidelne a udrž si silu, kým chudneš.';

  @override
  String get obGoalGeneral => 'Celková kondícia';

  @override
  String get obGoalGeneralHint => 'Cíť sa fit, hýb sa dobre a zostaň v zdraví.';

  @override
  String get obGoalMuscle => 'Nabrať svaly';

  @override
  String get obGoalMuscleHint =>
      'Nechaj svaly rásť s dostatočným objemom tréningu.';

  @override
  String get obGoalStrength => 'Zosilnieť';

  @override
  String get obGoalStrengthHint => 'Dvíhaj viac vo veľkých cvikoch.';

  @override
  String get obExpTitle => 'Ako dlho posilňuješ?';

  @override
  String get obExpHint => 'Aby návrhy začali na správnej úrovni.';

  @override
  String get obExpBeginner => 'Začínam';

  @override
  String get obExpBeginnerHint => 'Menej ako rok, alebo od dneška.';

  @override
  String get obExpIntermediate => 'Nejaký čas';

  @override
  String get obExpIntermediateHint =>
      'Jeden až tri roky pravidelného tréningu.';

  @override
  String get obExpAdvanced => 'Veľa rokov';

  @override
  String get obExpAdvancedHint => 'Viac ako tri roky a svoje čísla poznáš.';

  @override
  String get obDaysTitle => 'Koľko dní v týždni môžeš trénovať?';

  @override
  String get obDaysHint =>
      'Odhadni to reálne: pravidelnosť je viac než dokonalý plán.';

  @override
  String obDaysCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dní v týždni',
      many: '$count dní v týždni',
      few: '$count dni v týždni',
      one: '1 deň v týždni',
    );
    return '$_temp0';
  }

  @override
  String get obDays2Hint => 'Celé telo, dvakrát do týždňa';

  @override
  String get obDays3Hint => 'Klasika na začiatok';

  @override
  String get obDays4Hint => 'Horná a dolná časť tela, každá dvakrát';

  @override
  String get obDays5Hint => 'Viac času na každý sval';

  @override
  String get obDays6Hint => 'Pre tých, čo to myslia vážne';

  @override
  String get obPlaceTitle => 'Kde trénuješ?';

  @override
  String get obPlaceHint =>
      'Nastavíme tvoj gym, takže uvidíš len cviky, ktoré sa tam dajú robiť.';

  @override
  String get obPlaceCommercial => 'Bežný gym';

  @override
  String get obPlaceCommercialHint => 'Osi, stroje, kladky a jednoručky.';

  @override
  String get obPlaceHome => 'Domáci gym';

  @override
  String get obPlaceHomeHint => 'Jednoručky, lavička, gumy a hrazda.';

  @override
  String get obPlaceHotel => 'Hotel alebo cesty';

  @override
  String get obPlaceHotelHint => 'Malý gym s jednoručkami a lavičkou.';

  @override
  String get obPlaceBodyweight => 'Len vlastná váha';

  @override
  String get obPlaceBodyweightHint => 'Úplne bez vybavenia.';

  @override
  String get obPlaceFooter =>
      'Vybavenie môžeš kedykoľvek zmeniť v Nastavenia → Gymy.';

  @override
  String get obGymNameCommercial => 'Môj gym';

  @override
  String get obGymNameHome => 'Domáci gym';

  @override
  String get obGymNameHotel => 'Hotelový gym';

  @override
  String get obGymNameBodyweight => 'Vlastná váha';

  @override
  String get obHistoryTitle => 'Prenes si históriu';

  @override
  String get obHistoryHint =>
      'Prichádzaš z inej appky? Vezmi si tréningy so sebou, nech rekordy a pokrok pokračujú.';

  @override
  String get srcHevyHow =>
      'V Hevy choď do Profile → Settings → Export & Import Data → Export Workouts a ulož súbor CSV do Súborov.';

  @override
  String get srcStrongHow =>
      'V Strong choď do Profile → Settings → Export Strong Data a ulož súbor CSV do Súborov.';

  @override
  String get srcFitNotesHow =>
      'Vo FitNotes choď do Settings → Spreadsheet Export, exportuj tréningy ako CSV a ulož súbor do Súborov.';

  @override
  String get srcFitbodHow =>
      'Vo Fitbode choď do Settings → Export Workout Data a ulož súbor CSV do Súborov.';

  @override
  String get srcSoreToday => 'SoreToday (stará appka)';

  @override
  String get srcSoreTodayHow =>
      'V starej appke SoreToday choď do Settings → Export progress a ulož súbor. Prenesie program, záznamy aj poznámky.';

  @override
  String get srcSoreTodayCsvHow =>
      'V Sore Today choď do Nastavenia → Exportovať CSV a ulož súbor. Vyber workouts.csv (ak export prišiel ako .zip, najprv ho rozbaľ).';

  @override
  String get srcChooseFile => 'Vybrať súbor exportu';

  @override
  String get srcFresh => 'Začínam odznova';

  @override
  String get srcFreshHint =>
      'Nemám čo preniesť. Záznamy začnú prvým tréningom.';

  @override
  String srcImportedTitle(String app) {
    return 'Importované z $app';
  }

  @override
  String srcImportedWorkouts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tréningov',
      many: '$count tréningov',
      few: '$count tréningy',
      one: '1 tréning',
    );
    return '$_temp0';
  }

  @override
  String srcImportedExercises(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count nových cvikov',
      many: '$count nových cvikov',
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
      one: '1 séria',
    );
    return '$_temp0';
  }

  @override
  String get srcScreenTitle => 'Import z inej appky';

  @override
  String get srcScreenHint =>
      'Vyber appku, v ktorej máš tréningy. Nič sa neuloží, kým neskontroluješ, čo príde.';

  @override
  String get obStartTitle => 'Ako chceš začať?';

  @override
  String get obStartHint =>
      'Vyber si jedno. Ostatné sú na obrazovke Dnes vždy po ruke.';

  @override
  String get obStartProgram => 'Ísť podľa hotového programu';

  @override
  String get obStartProgramHint =>
      'Vyber si osvedčený plán a appka ti každý deň povie, čo robiť.';

  @override
  String get obStartSmart => 'Dostať smart tréning';

  @override
  String get obStartSmartHint =>
      'Každý deň nový tréning podľa tvojho gymu, cieľa a regenerácie.';

  @override
  String get obStartRoutine => 'Zostaviť si vlastnú rutinu';

  @override
  String get obStartRoutineHint => 'Vyber cviky a ulož si ich ako rutinu.';

  @override
  String get obStartWorkout => 'Jednoducho začať tréning';

  @override
  String get obStartWorkoutHint =>
      'Začni s prázdnym a cviky pridávaj priebežne.';

  @override
  String get todayMorning => 'Dobré ráno';

  @override
  String get todayAfternoon => 'Dobrý deň';

  @override
  String get todayEvening => 'Dobrý večer';

  @override
  String get todayStatusNew => 'Poďme na tvoj prvý tréning.';

  @override
  String get todayStatusDone => 'Dnes dobrá práca. Poriadne si oddýchni.';

  @override
  String get todayStartTitle => 'Začať tréning';

  @override
  String get todayStartBody =>
      'Začni s prázdnym a cviky pridávaj priebežne, alebo spusti niektorú zo svojich rutín nižšie.';

  @override
  String get gsTitle => 'Prvé kroky';

  @override
  String gsProgress(int done, int total) {
    return 'Hotovo $done z $total';
  }

  @override
  String get gsHide => 'Skryť';

  @override
  String get gsGym => 'Nastav svoj gym';

  @override
  String get gsGymHint => 'Uvidíš len cviky, ktoré sa tam dajú robiť.';

  @override
  String get gsPlan => 'Vyber program alebo vytvor rutinu';

  @override
  String get gsPlanHint => 'Plán pripravený na jedno ťuknutie.';

  @override
  String get gsImport => 'Importuj svoju históriu';

  @override
  String get gsImportHint =>
      'Z Hevy, Strong, FitNotes, Fitbodu alebo SoreToday.';

  @override
  String get gsWorkout => 'Zapíš prvý tréning';

  @override
  String get gsWorkoutHint => 'Začni hneď; cviky pridávaj priebežne.';

  @override
  String get gsDone => 'Hotovo';

  @override
  String get rtEmptyTitle => 'Čo je rutina?';

  @override
  String get rtEmptyBody =>
      'Tréning, ktorý si uložíš: tvoje cviky a série, pripravené na jedno ťuknutie.';

  @override
  String get rtCreateRoutine => 'Vytvoriť rutinu';

  @override
  String get settingsSetupAgain => 'Spustiť nastavenie znova';

  @override
  String get settingsSetupAgainHint =>
      'Cieľ, gym a história ako pri prvom spustení.';

  @override
  String get dayNotFound => 'Tento deň nie je súčasťou programu.';

  @override
  String get restDayBody =>
      'Deň voľna. Nič na tréning; regenerácia patrí k plánu.';

  @override
  String finishedOn(String date) {
    return 'Dokončené $date';
  }

  @override
  String startedOn(String date) {
    return 'Začaté $date';
  }

  @override
  String setsLoggedTotal(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count zapísaných sérií',
      many: '$count zapísaných sérií',
      few: '$count zapísané série',
      one: '1 zapísaná séria',
    );
    return '$_temp0';
  }

  @override
  String get viewInHistory => 'zobraziť v histórii';

  @override
  String setsLogged(int logged, int planned) {
    return 'Série: $logged/$planned';
  }

  @override
  String supersetLabel(String group) {
    return 'Superséria $group';
  }

  @override
  String get workingSets => 'Pracovné série';

  @override
  String get intensitySets => 'Intenzívne série';

  @override
  String get trainThisNext => 'Trénovať tento deň ako ďalší';

  @override
  String get resumeToTrainTitle => 'Program je pozastavený';

  @override
  String get resumeToTrainBody =>
      'Začatím tohto tréningu sa program znova spustí.';

  @override
  String get resumeAndStart => 'Pokračovať a začať';

  @override
  String get actionCancel => 'Zrušiť';

  @override
  String get aboutProgram => 'O programe';

  @override
  String get aboutRoutines => 'O rutinách';

  @override
  String programVersion(String version) {
    return 'v$version';
  }

  @override
  String cycleProgress(String unit) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'priechod',
      'other': 'cyklus',
    });
    return 'Priebeh: $_temp0';
  }

  @override
  String get intensityTechniques => 'Intenzifikačné techniky';

  @override
  String get weeklySchedule => 'Týždenný rozvrh';

  @override
  String weeksTitle(String unit) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'Cykly',
      'other': 'Týždne',
    });
    return '$_temp0';
  }

  @override
  String get currentWeek => 'Aktuálny';

  @override
  String get manageProgram => 'Spravovať program';

  @override
  String get pauseProgram => 'Pozastaviť program';

  @override
  String get pauseProgramHint =>
      'Na prestávku alebo tréning mimo programu. Tvoje miesto čaká.';

  @override
  String get resumeProgramHint => 'Pokračuj tam, kde sa to zastavilo.';

  @override
  String startCycleHint(String unit) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'cyklus',
      'other': 'týždeň',
    });
    String _temp1 = intl.Intl.selectLogic(unit, {
      'cycle': 'priechod',
      'other': 'cyklus',
    });
    return 'Spustí program znova od začiatku: $_temp0 1. Tento $_temp1 zostane v histórii.';
  }

  @override
  String restartCycle(String unit, int cycle) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'priechod',
      'other': 'cyklus',
    });
    return 'Reštartovať $_temp0 $cycle';
  }

  @override
  String restartCycleHint(String unit, int count) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'priechod',
      'other': 'cyklus',
    });
    String _temp1 = intl.Intl.selectLogic(unit, {
      'cycle': 'priechod',
      'other': 'cyklus',
    });
    String _temp2 = intl.Intl.selectLogic(unit, {
      'cycle': 'priechod',
      'other': 'cyklus',
    });
    String _temp3 = intl.Intl.selectLogic(unit, {
      'cycle': 'priechod',
      'other': 'cyklus',
    });
    String _temp4 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Vymaže $count tréningov, ktoré má tento $_temp0, a začne ho odznova.',
      many:
          'Vymaže $count tréningov, ktoré má tento $_temp1, a začne ho odznova.',
      few:
          'Vymaže $count tréningy, ktoré má tento $_temp2, a začne ho odznova.',
      one: 'Vymaže 1 tréning, ktorý má tento $_temp3, a začne ho odznova.',
    );
    return '$_temp4';
  }

  @override
  String restartCycleNothing(String unit) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'priechod',
      'other': 'cyklus',
    });
    return 'Tento $_temp0 zatiaľ nemá nič zapísané.';
  }

  @override
  String get programLibrary => 'Programy';

  @override
  String get programLibraryHint => 'Prepni na iný program alebo ho importuj.';

  @override
  String nextCycleTitle(String unit, int cycle) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'priechod',
      'other': 'cyklus',
    });
    return 'Začať $_temp0 $cycle?';
  }

  @override
  String nextCycleBody(String unit, int cycle) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'cyklus',
      'other': 'týždeň',
    });
    String _temp1 = intl.Intl.selectLogic(unit, {
      'cycle': 'priechod',
      'other': 'cyklus',
    });
    return 'Program začne znova od začiatku: $_temp0 1. Všetko, čo má zapísané $_temp1 $cycle, zostane v histórii.';
  }

  @override
  String get nextCycleConfirm => 'Začať';

  @override
  String restartCycleTitle(String unit, int cycle) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'priechod',
      'other': 'cyklus',
    });
    return 'Reštartovať $_temp0 $cycle?';
  }

  @override
  String restartCycleBody(String unit, int count) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'priechod',
      'other': 'cyklus',
    });
    String _temp1 = intl.Intl.selectLogic(unit, {
      'cycle': 'priechod',
      'other': 'cyklus',
    });
    String _temp2 = intl.Intl.selectLogic(unit, {
      'cycle': 'priechod',
      'other': 'cyklus',
    });
    String _temp3 = intl.Intl.selectLogic(unit, {
      'cycle': 'priechod',
      'other': 'cyklus',
    });
    String _temp4 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Vymaže sa všetkých $count tréningov, ktoré má tento $_temp0, so všetkými zapísanými sériami.',
      many:
          'Vymaže sa všetkých $count tréningov, ktoré má tento $_temp1, so všetkými zapísanými sériami.',
      few:
          'Vymažú sa všetky $count tréningy, ktoré má tento $_temp2, so všetkými zapísanými sériami.',
      one:
          'Vymaže sa 1 tréning, ktorý má tento $_temp3, so všetkými zapísanými sériami.',
    );
    String _temp5 = intl.Intl.selectLogic(unit, {
      'cycle': 'priechody',
      'other': 'cykly',
    });
    return '$_temp4 Ostatné $_temp5 a tvoje poznámky zostanú. Nedá sa to vrátiť.';
  }

  @override
  String get restartCycleConfirm => 'Vymazať a reštartovať';

  @override
  String get noProgramTitle => 'Zatiaľ žiadny program';

  @override
  String get noProgramBody =>
      'Program plánuje tréning týždeň po týždni: ktoré dni, ktoré cviky, koľko sérií a ako ťažko. Vyber si hotový a appka ti každý deň povie, čo robiť.';

  @override
  String get noProgramBrowse => 'Prezrieť programy';

  @override
  String get importProgram => 'Importovať zo súboru';

  @override
  String get libraryEmpty =>
      'V tomto zariadení zatiaľ nie sú programy. Importuj súbor s programom alebo export zo SoreToday.';

  @override
  String get importNotAProgram =>
      'Tento súbor nie je program ani export zo SoreToday.';

  @override
  String get programActive => 'Aktívny';

  @override
  String get programOptions => 'Možnosti programu';

  @override
  String get useProgram => 'Používať tento program';

  @override
  String get deleteProgram => 'Vymazať program';

  @override
  String switchProgramTitle(String program) {
    return 'Prepnúť na $program?';
  }

  @override
  String switchProgramBody(String current) {
    return '$current si drží cyklus aj záznamy, takže sa môžeš kedykoľvek vrátiť.';
  }

  @override
  String get switchProgramBodyFirst =>
      'Stane sa programom, podľa ktorého ideš.';

  @override
  String get switchProgramConfirm => 'Prepnúť';

  @override
  String deleteProgramTitle(String program) {
    return 'Vymazať $program?';
  }

  @override
  String get deleteProgramBody => 'Program sa odstráni z tohto zariadenia.';

  @override
  String deleteProgramBodyLogged(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tréningov z neho zostane v histórii.',
      many: '$count tréningov z neho zostane v histórii.',
      few: '$count tréningy z neho zostanú v histórii.',
      one: '1 tréning z neho zostane v histórii.',
    );
    return 'Program aj tvoje zmeny v jeho pláne sa odstránia. $_temp0';
  }

  @override
  String get deleteProgramConfirm => 'Vymazať';

  @override
  String weekCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count týždňov',
      many: '$count týždňov',
      few: '$count týždne',
      one: '1 týždeň',
    );
    return '$_temp0';
  }

  @override
  String cycleCount(int count, int days) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count cyklov',
      many: '$count cyklov',
      few: '$count cykly',
      one: '1 cyklus',
    );
    return '$_temp0, dni v cykle: $days';
  }

  @override
  String trainingDayCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tréningových dní',
      many: '$count tréningových dní',
      few: '$count tréningové dni',
      one: '1 tréningový deň',
    );
    return '$_temp0';
  }

  @override
  String trainingDayRange(int fewest, int most) {
    return '$fewest–$most tréningových dní';
  }

  @override
  String workoutCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tréningov',
      many: '$count tréningov',
      few: '$count tréningy',
      one: '1 tréning',
    );
    return '$_temp0';
  }

  @override
  String runPosition(int cycle, int week, int weeks) {
    return 'Cyklus $cycle · Týždeň $week z $weeks';
  }

  @override
  String weekTitle(int week) {
    return 'Týždeň $week';
  }

  @override
  String get programPaused => 'Program pozastavený';

  @override
  String get restDay => 'Deň voľna';

  @override
  String get startWorkout => 'Začať tréning';

  @override
  String get continueWorkout => 'Pokračovať v tréningu';

  @override
  String get openWorkout => 'Otvoriť tréning';

  @override
  String get upNext => 'Na rade';

  @override
  String get dayDone => 'Hotovo';

  @override
  String get dayInProgress => 'Prebieha';

  @override
  String cycleDoneTitle(String unit) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'Priechod',
      'other': 'Cyklus',
    });
    return '$_temp0 dokončený';
  }

  @override
  String get importing => 'Importuje sa…';

  @override
  String get importNotAnExport => 'Tento súbor nie je export zo SoreToday.';

  @override
  String get importFailed => 'Import sa nepodaril. Nič sa nezmenilo.';

  @override
  String importDone(String program, int workouts, int sets, int notes) {
    return '$program: importované. Tréningy: $workouts, série: $sets, poznámky: $notes';
  }

  @override
  String get loadFailed => 'Pri načítaní tvojich dát sa niečo pokazilo.';

  @override
  String get retry => 'Skúsiť znova';

  @override
  String get plateChangeSettings => 'Zmeniť osi a kotúče';

  @override
  String get settingsDataResultRoutines => 'Rutiny';

  @override
  String get settingsDataResultGyms => 'Gymy';

  @override
  String warmupCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count rozcvičiek',
      many: '$count rozcvičiek',
      few: '$count rozcvičky',
      one: '1 rozcvička',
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
      one: '1 séria',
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
  String get setTypePartial => 'Čiastočné opak.';

  @override
  String get setTypeHold => 'Výdrž';

  @override
  String get setTypeMyoRep => 'Myo-reps';

  @override
  String get setTypeExtension => 'Predĺženie';

  @override
  String ruleTipUp(String step, int reps) {
    return '+$step: všetky série na $reps';
  }

  @override
  String ruleTipDoubleUp(String step, int reps) {
    return '+$step: posledná séria, opakovania: $reps';
  }

  @override
  String get ruleTipClimb => 'rovnaká váha, o opakovanie viac';

  @override
  String ruleTipHold(int misses, int limit) {
    return 'chýbali opakovania, znova ($misses z $limit)';
  }

  @override
  String ruleTipReset(int misses) {
    String _temp0 = intl.Intl.pluralLogic(
      misses,
      locale: localeName,
      other: '$misses neúspechov za sebou',
      many: '$misses neúspechov za sebou',
      few: '$misses neúspechy za sebou',
      one: 'chýbali opakovania',
    );
    return 'reset −10 %: $_temp0';
  }

  @override
  String ruleTipRepsUp(int reps) {
    return '+1 opak.: všetky série na $reps';
  }

  @override
  String ruleTipRepsHold(int reps) {
    return 'znova, každá séria na $reps';
  }

  @override
  String ruleTipTimeUp(int seconds) {
    return '+$seconds s: každá séria vydržaná';
  }

  @override
  String get ruleTipTimeHold => 'jedna séria bola krátka, znova';

  @override
  String ruleTipTimeReset(int misses) {
    return 'reset −10 %: krátke série za sebou: $misses';
  }

  @override
  String ruleRepsTarget(int reps) {
    return '$reps opak.';
  }

  @override
  String get ruleLabel => 'Progresia';

  @override
  String get ruleSheetTitle => 'Pravidlo progresie';

  @override
  String get ruleRoutineHint =>
      'Pre všetky cviky v rutine; jednotlivý cvik môže mať vlastné.';

  @override
  String get ruleNone => 'Klasické tipy';

  @override
  String get ruleNoneHelp =>
      'Tipy pri každej sérii: ďalšia váha a opakovania podľa tvojich najlepších sérií, ako v SoreToday.';

  @override
  String get ruleLinear => 'Lineárna';

  @override
  String get ruleLinearHelp =>
      'Všetky série splnili cieľ: nabudúce o krok viac.';

  @override
  String get ruleDouble => 'Dvojitá progresia';

  @override
  String get ruleDoubleHelp =>
      'Stúpaj v rozsahu opakovaní, potom pridaj váhu a začni odspodu.';

  @override
  String get ruleGreyskull => 'Greyskull LP';

  @override
  String get ruleGreyskullHelp =>
      'Posledná séria na maximum; 10+ opakovaní je dvojitý krok, neúspech −10 %.';

  @override
  String get ruleTime => 'Pridávať čas';

  @override
  String get ruleTimeHelp =>
      'Každá séria vydržaná celý čas: nabudúce o 5 s dlhšie.';

  @override
  String ruleInheritRoutine(String rule) {
    return 'Ako rutina: $rule';
  }

  @override
  String ruleInheritDay(String rule) {
    return 'Ako deň: $rule';
  }

  @override
  String get ruleInheritHelp => 'Riadi sa pravidlom pre všetky cviky.';

  @override
  String get ormTitle => 'Odhad 1RM';

  @override
  String ormFrom(String weight, int reps, String date) {
    return 'z $weight × $reps · $date';
  }

  @override
  String get ormNone => 'Zatiaľ žiadna séria do 12 opakovaní.';

  @override
  String get ormCap => 'Nad 12 opakovaní sa neodhaduje.';

  @override
  String get ormCalculator => 'Kalkulačka';

  @override
  String ormWeight(String unit) {
    return 'Váha ($unit)';
  }

  @override
  String get ormReps => 'Opakovania';

  @override
  String ormResult(String weight) {
    return '1RM ≈ $weight';
  }

  @override
  String get ormTable => 'Záťaže na 1 až 12 opakovaní';

  @override
  String ormRepsShort(int reps) {
    return '$reps×';
  }

  @override
  String get tipApply => 'Použiť tento návrh';

  @override
  String tipWarmup(int percent) {
    return '$percent % pracovnej váhy';
  }

  @override
  String get tipWarmupHistory => 'tvoja minulá rozcvička';

  @override
  String get tipWarmupHistoryScaled => 'tvoja rozcvička, prepočítaná na dnešok';

  @override
  String get tipWarmupAdjusted => 'podľa tvojej rozcvičky';

  @override
  String get tipHistoryIncrease => 'minule najvyšší počet opakovaní';

  @override
  String get tipHistoryDecrease => 'minule pod rozsahom';

  @override
  String tipAimHigher(int reps) {
    String _temp0 = intl.Intl.pluralLogic(
      reps,
      locale: localeName,
      other: 'viac ako $reps opakovaní',
      many: 'viac ako $reps opakovaní',
      few: 'viac ako $reps opakovania',
      one: 'viac ako 1 opakovanie',
    );
    return '$_temp0';
  }

  @override
  String get tipSynced => 'rovnako v každej sérii';

  @override
  String get tipSessionIncrease => 'posledná séria bola ľahká';

  @override
  String get tipSessionTopHit => 'posledná séria na hornej hranici';

  @override
  String get tipSessionCarry => 'rovnako ako posledná séria';

  @override
  String get tipSessionDecrease => 'posledná séria nevyšla';

  @override
  String get tipWarmupIncrease => 'dnes silné rozcvičky';

  @override
  String get tipWarmupDecrease => 'dnes ľahšie rozcvičky';

  @override
  String get tipWarmupBased => 'podľa dnešných rozcvičiek';

  @override
  String tipDeload(int percent) {
    return 'deload, $percent % bežnej váhy';
  }

  @override
  String get tipReadinessHold => 'nezmenené kvôli Pripravenosti';

  @override
  String get tipReadinessLighter => 'dnes ľahšie';

  @override
  String tipPercent(String percent, String max) {
    return '$percent % z tvojho maxima $max';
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
    return '$percent % cviku $exercise';
  }

  @override
  String get tipAfterBreak => 'návrat po prestávke';

  @override
  String tipDerived(int percent) {
    return '$percent % pracovnej série';
  }

  @override
  String get tipDerivedSame => 'rovnako ako pracovná séria';

  @override
  String tipDeloadBanner(String rir) {
    return 'Deload · RIR $rir alebo viac. Dnes zvoľni.';
  }

  @override
  String tipBreakBanner(int days) {
    return 'Od posledného tréningu ubehlo $days dní. Váhu ešte nepridávaj.';
  }

  @override
  String get tipReferenceUse => 'Použiť ako nový základ';

  @override
  String get tipReferenceUndo => 'Nový základ · Vrátiť';

  @override
  String get tipReferenceTitle => 'Použiť dnešok ako nový základ?';

  @override
  String tipReferenceBody(String exercise) {
    return 'Tipy pre $exercise sa budú počítať od dnešného tréningu. Staršie výsledky zostanú v histórii.';
  }

  @override
  String get tipReferenceConfirm => 'Použiť';

  @override
  String get weeklyProgressTitle => 'Oproti minulému týždňu';

  @override
  String weeklyProgressBody(
    int previousWeek,
    String previousWeight,
    int week,
    String weight,
    String change,
  ) {
    return 'Posledná pracovná séria, rovnaký deň:\nTýždeň $previousWeek: $previousWeight\nTýždeň $week: $weight\nZmena: $change';
  }

  @override
  String get refTitle => 'Základ pokroku';

  @override
  String get refAll =>
      'Do tipov a hodnôt v prázdnych sériách sa počítajú všetky tvoje tréningy.';

  @override
  String refFrom(String date) {
    return 'Počíta sa od tréningu $date. Skoršie tréningy sa do tipov a hodnôt v prázdnych sériách neberú; v histórii zostanú.';
  }

  @override
  String get refClear => 'Počítať všetky';

  @override
  String get refMove => 'Presunúť';

  @override
  String get refChoose => 'Vybrať tréning';

  @override
  String get refPickTitle => 'Od ktorého tréningu počítať?';

  @override
  String get refPickHint =>
      'Počíta sa tento tréning a všetky po ňom; skoršie sa ignorujú.';

  @override
  String get plateButton => 'Kotúče';

  @override
  String get plateTitle => 'Kotúče';

  @override
  String get plateEzBar => 'EZ os';

  @override
  String get plateSmithBar => 'Os multipressu';

  @override
  String get plateTrapBar => 'Trap bar';

  @override
  String get plateNoBar => 'Bez osi';

  @override
  String plateSum(String bar, String side) {
    return '$bar + $side na stranu';
  }

  @override
  String get platePerSide => 'Na stranu';

  @override
  String get platePerSideDumbbell => 'Na stranu jednoručky';

  @override
  String get plateNone => 'Bez kotúčov, len os.';

  @override
  String plateCount(int count, String plate) {
    return '$count × $plate';
  }

  @override
  String plateNotExact(String weight) {
    return '$weight sa s tvojimi kotúčmi nedá naložiť.';
  }

  @override
  String plateUnderBar(String weight) {
    return '$weight je menej ako prázdna os.';
  }

  @override
  String plateUse(String weight) {
    return 'Použiť $weight';
  }

  @override
  String workoutProgress(int done, int total) {
    return 'Série: $done z $total';
  }

  @override
  String get workoutMenu => 'Akcie tréningu';

  @override
  String get workoutEmpty => 'Pre tento tréning nie je nič naplánované.';

  @override
  String get workoutGone => 'Tento tréning už neexistuje.';

  @override
  String get resetWorkout => 'Resetovať tréning';

  @override
  String get resetWorkoutTitle => 'Začať tento tréning odznova?';

  @override
  String get resetWorkoutBody =>
      'Odstráni sa všetko, čo je v ňom zapísané, preskočené alebo vymenené.';

  @override
  String get summaryTitle => 'Zhrnutie';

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
  String get sheetCancel => 'Zrušiť';

  @override
  String get sheetSave => 'Uložiť';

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
  String get badgeSkipped => 'Preskočené';

  @override
  String get badgeCompleted => 'Dokončené';

  @override
  String get supersetGroupLabel => 'Superséria';

  @override
  String supersetWithRest(String rest) {
    return 'Superséria · pauza $rest po kole';
  }

  @override
  String get exerciseMenu => 'Akcie cviku';

  @override
  String get actionSwap => 'Vymeniť';

  @override
  String get actionEquipmentTaken => 'Vybavenie je obsadené';

  @override
  String takenTitle(String equipment) {
    return 'Obsadené: $equipment';
  }

  @override
  String takenSetsToDo(String name, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$name · zostáva $count sérií',
      many: '$name · zostáva $count sérií',
      few: '$name · zostávajú $count série',
      one: '$name · zostáva 1 séria',
    );
    return '$_temp0';
  }

  @override
  String get takenLater => 'Neskôr v tomto tréningu';

  @override
  String takenDoFirst(String name) {
    return 'Najprv $name';
  }

  @override
  String takenThenBack(String name) {
    return 'Potom späť na $name';
  }

  @override
  String get takenInstead => 'Teraz niečo iné';

  @override
  String takenLastTime(String set) {
    return 'minule $set';
  }

  @override
  String get takenNotDone => 'zatiaľ neodcvičené';

  @override
  String get takenSwapped => 'Vymenené pre tento tréning';

  @override
  String takenMoved(String name, String first) {
    return '$name príde po $first';
  }

  @override
  String get actionLogging => 'Ako sa zapisujú série';

  @override
  String get actionEditSets => 'Upraviť série';

  @override
  String get editScopeTitle => 'Zachovať túto zmenu pre';

  @override
  String get editScopeToday => 'Len dnes';

  @override
  String get editScopeRoutine => 'Dnes a rutina';

  @override
  String get editScopeProgram => 'Dnes a ďalšie tréningy programu';

  @override
  String get editScopeProgramDetail =>
      'Ďalšie týždne si nechajú svoje naplánované série. Zmenený cieľ RIR sa v každom týždni posunie o rovnaký krok; ostatné zmeny platia tam, kde mal týždeň v pláne to isté ako dnes.';

  @override
  String get actionAddNote => 'Pridať poznámku';

  @override
  String get actionVideo => 'Video';

  @override
  String get actionExerciseHistory => 'História';

  @override
  String get actionSkip => 'Preskočiť';

  @override
  String get skipExercise => 'Preskočiť cvik';

  @override
  String get actionUnskip => 'Predsa odcvičiť';

  @override
  String get actionCompleteExercise => 'Dokončiť cvik';

  @override
  String get actionReopenExercise => 'Znova otvoriť cvik';

  @override
  String get actionResetExercise => 'Resetovať';

  @override
  String get resetExerciseTitle => 'Resetovať tento cvik?';

  @override
  String get resetExerciseBody =>
      'Jeho zapísané série v tomto tréningu sa odstránia.';

  @override
  String get actionRemoveFromWorkout => 'Odstrániť z tréningu';

  @override
  String removeExerciseTitle(String name) {
    return 'Odstrániť $name?';
  }

  @override
  String removeExerciseBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Zahodí sa $count zapísaných sérií.',
      many: 'Zahodí sa $count zapísaných sérií.',
      few: 'Zahodia sa $count zapísané série.',
      one: 'Zahodí sa 1 zapísaná séria.',
    );
    return '$_temp0 V programe cvik zostane.';
  }

  @override
  String get sectionWarmup => 'Rozcvička';

  @override
  String get sectionWorking => 'Pracovné série';

  @override
  String get addSet => 'Pridať sériu';

  @override
  String get removeSet => 'Odobrať sériu';

  @override
  String get removeSetSwipe => 'Odstrániť';

  @override
  String get duplicateSetSwipe => 'Duplikovať';

  @override
  String get setRemoved => 'Séria odstránená';

  @override
  String get nextExercise => 'Ďalší cvik';

  @override
  String startRest(String time) {
    return 'Pauza $time';
  }

  @override
  String restTaken(String time) {
    return 'pauza trvala $time';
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
    return 'váha $change';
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
  String get effortLight => 'ľahko';

  @override
  String get effortModerate => 'stredne';

  @override
  String get effortHeavy => 'ťažko';

  @override
  String get romPartialStretched => 'čiastočné opakovania v natiahnutí';

  @override
  String get romPartialShortened => 'čiastočné opakovania v stiahnutí';

  @override
  String get romFull => 'plný rozsah';

  @override
  String get positionStretched => 'v natiahnutí';

  @override
  String get positionContracted => 'v stiahnutí';

  @override
  String get notesPill => 'Poznámky';

  @override
  String notesCount(int count) {
    return 'Poznámky · $count';
  }

  @override
  String get notesTitle => 'Poznámky';

  @override
  String get notesEmpty => 'K tomuto cviku zatiaľ nie sú poznámky.';

  @override
  String notePosition(int cycle, int week) {
    return 'cyklus $cycle, týždeň $week';
  }

  @override
  String get noteEdited => 'upravené';

  @override
  String get editNote => 'Upraviť poznámku';

  @override
  String get deleteNote => 'Vymazať poznámku';

  @override
  String get deleteNoteTitle => 'Vymazať túto poznámku?';

  @override
  String get deleteNoteBody => 'Nedá sa to vrátiť.';

  @override
  String get noteHint => 'Ako to šlo, nastavenie stroja, čo si zapamätať…';

  @override
  String get alternativesPill => 'Alternatívy';

  @override
  String get alternativesTitle => 'Vymeniť cvik';

  @override
  String alternativesFor(String name) {
    return 'Namiesto $name';
  }

  @override
  String get alternativeCurrent => 'Teraz';

  @override
  String get alternativeOriginal => 'Program';

  @override
  String get alternativesEmpty =>
      'Plán nemá pre tento cvik žiadne alternatívy.';

  @override
  String get swapThisWorkout => 'Tento tréning';

  @override
  String get swapFromNowOn => 'Odteraz stále';

  @override
  String get customExercise => 'Vlastný cvik';

  @override
  String get inputWeight => 'Váha';

  @override
  String get restKindSet => 'Pauza';

  @override
  String get restKindWarmup => 'Pauza po rozcvičke';

  @override
  String get restAlertsTitle => 'Upozornenia časovača pauzy';

  @override
  String get restAlertsBody =>
      'Dostaneš upozornenie, keď pauza skončí, aj s appkou na pozadí.';

  @override
  String get restAlertsLater => 'Teraz nie';

  @override
  String get restAlertsAllow => 'Zapnúť';

  @override
  String get restKindSuperset => 'Pauza v supersérii';

  @override
  String get restShorter => '−15 s';

  @override
  String get restLonger => '+15 s';

  @override
  String get restSkip => 'Preskočiť';

  @override
  String get restMinimise => 'Zmenšiť časovač';

  @override
  String get restExpand => 'Zobraziť časovač';

  @override
  String get restOverTitle => 'Pauza skončila';

  @override
  String get restRunningTitle => 'Pauza';

  @override
  String get restRunningBody => 'Časovač pípne, keď pauza skončí.';

  @override
  String get restOverBody => 'Čas na ďalšiu sériu.';

  @override
  String restOverBodyFor(String name) {
    return 'Ďalšia séria: $name';
  }

  @override
  String get finishWorkout => 'Dokončiť tréning';

  @override
  String get workoutFinished => 'Tréning dokončený';

  @override
  String get reopenWorkout => 'Znova otvoriť';

  @override
  String get workoutEdit => 'Upraviť';

  @override
  String get workoutEditing => 'Úprava';

  @override
  String get workoutEditDone => 'Hotovo';

  @override
  String get workoutTimesAction => 'Dátum a čas';

  @override
  String get workoutTimesTitle => 'Dátum a trvanie';

  @override
  String get workoutTimesHint =>
      'Série sa presunú s tréningom. História, rekordy a tipy ho budú počítať k novému dátumu.';

  @override
  String get workoutTimesDay => 'Deň';

  @override
  String get workoutTimesStart => 'Začať';

  @override
  String get workoutTimesDuration => 'Trvanie';

  @override
  String get workoutTimesShorter => 'O 5 minút kratšie';

  @override
  String get workoutTimesLonger => 'O 5 minút dlhšie';

  @override
  String workoutTimesMinutes(int minutes) {
    return '$minutes min';
  }

  @override
  String get freeWorkout => 'Tréning';

  @override
  String get columnSet => 'Séria';

  @override
  String get columnTarget => 'Cieľ';

  @override
  String get columnLastTime => 'Minule';

  @override
  String get columnPlan => 'Cieľ · minule';

  @override
  String get columnWeight => 'kg';

  @override
  String get columnWeightText => 'Záťaž';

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
    return 'Minule · $date · týždeň $week';
  }

  @override
  String get firstTime => 'Tento cvik robíš prvýkrát';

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
    return 'Tvoja poznámka · $date';
  }

  @override
  String get outsidePlan => 'Mimo plánu';

  @override
  String get logSet => 'Zapísať sériu';

  @override
  String get unlogSet => 'Vrátiť sériu';

  @override
  String holdSeconds(int seconds) {
    return '$seconds s výdrž';
  }

  @override
  String get unknownExercise => 'Neznámy cvik';

  @override
  String get extRowTitle => 'Import z inej appky';

  @override
  String get extRowHint =>
      'Hevy, Strong, FitNotes, Fitbod, CSV zo Sore Today alebo stará appka SoreToday';

  @override
  String extPreviewTitle(String app) {
    return 'Import z $app';
  }

  @override
  String extPreviewIntro(String app) {
    return 'Zatiaľ nie je nič uložené. Skontroluj, čo príde, a potom importuj. Tréningy prídu mimo programov, pod názvami z $app.';
  }

  @override
  String get extGroupContents => 'Čo príde';

  @override
  String get extWorkouts => 'Tréningy';

  @override
  String get extSets => 'Série';

  @override
  String get extDates => 'Dátumy';

  @override
  String extDateRange(String from, String to) {
    return '$from – $to';
  }

  @override
  String get extMatched => 'Nájdené cviky';

  @override
  String get extCreated => 'Nové vlastné cviky';

  @override
  String get extWalksGroup => 'Prechádzky';

  @override
  String get extWalks => 'Zahrnúť prechádzky';

  @override
  String extWalksHint(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tréningov v súbore sú len prechádzky.',
      many: '$count tréningov v súbore sú len prechádzky.',
      few: '$count tréningy v súbore sú len prechádzky.',
      one: '1 tréning v súbore je len prechádzka.',
    );
    return '$_temp0';
  }

  @override
  String get extUnitGroup => 'Jednotka váhy';

  @override
  String get extUnitHint =>
      'Súbor nehovorí, v akej jednotke sú váhy. Vyber tú, v ktorej sú zapísané.';

  @override
  String get extUnitKg => 'kg';

  @override
  String get extUnitLb => 'lb';

  @override
  String extDistanceNote(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count sérií príde o vzdialenosť',
      many: '$count sérií príde o vzdialenosť',
      few: '$count série prídu o vzdialenosť',
      one: '1 séria príde o vzdialenosť',
    );
    return 'Táto appka zatiaľ neukladá vzdialenosti: $_temp0. Váha, opakovania a čas sa prenesú.';
  }

  @override
  String extSkippedNote(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count riadkov nemá',
      many: '$count riadkov nemá',
      few: '$count riadky nemajú',
      one: '1 riadok nemá',
    );
    return '$_temp0 dátum, cvik ani nameranú hodnotu, preto sa vynechá.';
  }

  @override
  String extUnmatchedGroup(int count) {
    return 'Nenájdené v knižnici ($count)';
  }

  @override
  String get extUnmatchedBody =>
      'Z každého bude tvoj vlastný cvik. Ak vieš, o ktorý cvik ide, vyber ho.';

  @override
  String get extBecomesOwn => 'nový vlastný cvik';

  @override
  String extPickedAs(String name) {
    return 'ako $name';
  }

  @override
  String get extPick => 'Vybrať';

  @override
  String get extUnpick => 'Nechať ako vlastný cvik';

  @override
  String extImportButton(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Importovať $count tréningov',
      many: 'Importovať $count tréningov',
      few: 'Importovať $count tréningy',
      one: 'Importovať 1 tréning',
    );
    return '$_temp0';
  }

  @override
  String extDoneBody(String app) {
    return 'Tvoja história z $app je v záznamoch.';
  }

  @override
  String get extAdded => 'Nové tréningy';

  @override
  String get extUpdated => 'Už tu boli, aktualizované';

  @override
  String get extNewExercises => 'Nové cviky';

  @override
  String get extErrorTitle => 'Tento súbor sa nedá importovať';

  @override
  String extErrorMissingColumn(String app, String column) {
    return 'Toto nie je export z $app: chýba stĺpec „$column“.';
  }

  @override
  String extErrorLooksLike(String other) {
    return 'Vyzerá to ako export z $other. Vyber teda $other.';
  }

  @override
  String extErrorEmpty(String app) {
    return 'Súbor je prázdny. Exportuj históriu z $app znova.';
  }

  @override
  String extErrorNoSets(String app) {
    return 'Žiadny riadok tohto exportu z $app nie je séria s dátumom, cvikom a nameranou hodnotou.';
  }

  @override
  String extErrorUnreadable(String app) {
    return 'Súbor sa nepodarilo prečítať. Vyber súbor CSV exportovaný z $app.';
  }

  @override
  String get extErrorAgain => 'Vybrať iný súbor';

  @override
  String get extErrorClose => 'Zavrieť';

  @override
  String get extSaveFailed =>
      'Tréningy sa nepodarilo importovať. Nič sa nezmenilo.';

  @override
  String get shareMenu => 'Viac';

  @override
  String get shareAction => 'Zdieľať';

  @override
  String get shareRoutines => 'Zdieľať rutiny…';

  @override
  String get shareProgram => 'Zdieľať program';

  @override
  String get shareImport => 'Importovať súbor s plánom';

  @override
  String get shareChooseRoutines => 'Ktoré rutiny?';

  @override
  String shareChooseButton(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Zdieľať $count rutín',
      many: 'Zdieľať $count rutín',
      few: 'Zdieľať $count rutiny',
      one: 'Zdieľať 1 rutinu',
      zero: 'Vyber rutiny',
    );
    return '$_temp0';
  }

  @override
  String get shareFailed => 'Súbor s plánom sa nepodarilo zdieľať';

  @override
  String shareImportTitle(String name) {
    return 'Importovať „$name“';
  }

  @override
  String get shareImportTitlePlain => 'Importovať tento plán';

  @override
  String shareRoutineCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count rutín',
      many: '$count rutín',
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
      other: '$count programov',
      many: '$count programov',
      few: '$count programy',
      one: '1 program',
    );
    return '$_temp0';
  }

  @override
  String get shareImportBody =>
      'Rutina alebo program, ktoré už z tohto súboru máš, sa podľa neho aktualizujú, zvyšok sa pridá. Nič iné sa nemení a žiadne tréningy s ním neprídu.';

  @override
  String get shareImportButton => 'Importovať';

  @override
  String shareImported(int added, int updated) {
    return 'Plán importovaný: pridané $added, aktualizované $updated';
  }

  @override
  String get shareNotAPlan => 'Toto nie je súbor s plánom Sore Today';

  @override
  String get shareIsBackup =>
      'Toto je celá záloha. Obnov ju v Nastavenia → Dáta.';

  @override
  String get shareNewer =>
      'Tento plán je z novšej verzie appky. Najprv ju aktualizuj.';

  @override
  String get shareDamaged => 'Súbor s plánom je poškodený a nedá sa prečítať';

  @override
  String get shareReadFailed => 'Súbor sa nepodarilo prečítať';

  @override
  String get shareCardTitle => 'Zdieľať tréning';

  @override
  String get shareCardSquare => 'Štvorec';

  @override
  String get shareCardStory => 'Story';

  @override
  String get shareCardLight => 'Svetlý';

  @override
  String get shareCardDark => 'Tmavý';

  @override
  String get shareCardHideWeights => 'Skryť váhy';

  @override
  String get shareCardHideBodyWeight => 'Skryť telesnú váhu';

  @override
  String get shareCardFailed => 'Obrázok sa nepodarilo zdieľať';

  @override
  String shareCardBodyWeight(String weight) {
    return 'Telesná váha $weight';
  }

  @override
  String shareCardSets(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count sérií',
      many: '$count sérií',
      few: '$count série',
      one: '1 séria',
    );
    return '$_temp0';
  }

  @override
  String shareCardMore(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '+$count ďalších cvikov',
      many: '+$count ďalších cvikov',
      few: '+$count ďalšie cviky',
      one: '+1 ďalší cvik',
    );
    return '$_temp0';
  }

  @override
  String get shareCardImageLabel => 'Obrázok tréningu';

  @override
  String get gymSettingsGroup => 'Gym';

  @override
  String get gymSettingsTitle => 'Gymy a vybavenie';

  @override
  String get gymSettingsNone => 'Bez gymu: ponúkajú sa všetky cviky';

  @override
  String gymEquipmentCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count kusov vybavenia',
      many: '$count kusov vybavenia',
      few: '$count kusy vybavenia',
      one: '1 kus vybavenia',
      zero: 'Len vlastná váha',
    );
    return '$_temp0';
  }

  @override
  String get gymListTitle => 'Gymy';

  @override
  String get gymListIntro =>
      'Označ, čo tvoj gym má. Cviky, na ktoré nemá vybavenie, ti nebudú zavadzať.';

  @override
  String get gymListEmptyTitle => 'Zatiaľ žiadny gym';

  @override
  String get gymListEmptyBody =>
      'Pridaj miesto, kde trénuješ, a označ jeho vybavenie.';

  @override
  String get gymAdd => 'Pridať gym';

  @override
  String get gymActive => 'Tu trénuješ';

  @override
  String gymSetActive(String name) {
    return 'Trénovať v $name';
  }

  @override
  String get gymNone => 'Bez gymu';

  @override
  String get gymNoneHint => 'Ponúkajú sa všetky cviky';

  @override
  String get gymNew => 'Nový gym';

  @override
  String get gymEdit => 'Upraviť gym';

  @override
  String get gymName => 'Názov';

  @override
  String get gymNameHint => 'Doma, Fitness centrum…';

  @override
  String get gymDefaultName => 'Môj gym';

  @override
  String get gymPresets => 'Začať od';

  @override
  String get gymPresetCommercial => 'Veľký gym';

  @override
  String get gymPresetCommercialHint => 'Všetko';

  @override
  String get gymPresetHome => 'Domáci gym';

  @override
  String get gymPresetHomeHint => 'Jednoručky a lavička';

  @override
  String get gymPresetBodyweight => 'Vlastná váha';

  @override
  String get gymPresetBodyweightHint => 'Bez vybavenia';

  @override
  String get gymEquipment => 'Vybavenie';

  @override
  String gymSelectedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Vybrané: $count',
      many: 'Vybrané: $count',
      few: 'Vybrané: $count',
      one: 'Vybrané: $count',
      zero: 'Nič vybrané',
    );
    return '$_temp0';
  }

  @override
  String get gymSummaryEmpty =>
      'Zatiaľ nič vybrané, preto sedia len cviky s vlastnou váhou. Nižšie označ, čo tento gym má.';

  @override
  String gymSummaryShowAll(int count) {
    return 'Zobraziť všetko ($count)';
  }

  @override
  String get gymSummaryShowLess => 'Zobraziť menej';

  @override
  String gymSummaryMore(int count) {
    return '+$count ďalších';
  }

  @override
  String get gymGroupFreeWeights => 'Voľné váhy';

  @override
  String get gymGroupMachines => 'Stroje a kladky';

  @override
  String get gymGroupBodyweight => 'Vlastná váha';

  @override
  String get gymGroupAccessories => 'Doplnky';

  @override
  String gymGroupCount(int selected, int total) {
    return '$selected z $total';
  }

  @override
  String get gymSelectAll => 'Vybrať všetko';

  @override
  String get gymSelectNone => 'Vymazať';

  @override
  String get gymCategoryFreeWeights => 'Voľné váhy';

  @override
  String get gymCategoryBenchesRacks => 'Lavičky a stojany';

  @override
  String get gymCategoryCable => 'Kladky';

  @override
  String get gymCategoryMachines => 'Stroje';

  @override
  String get gymCategoryBandsSuspension => 'Gumy a závesné systémy';

  @override
  String get gymCategoryCardio => 'Kardio';

  @override
  String get gymCategoryAccessories => 'Doplnky';

  @override
  String get gymPresetHotel => 'Hotel';

  @override
  String get gymPresetHotelHint => 'Ľahké jednoručky a kardio';

  @override
  String get gymPresetOutdoors => 'Vonku';

  @override
  String get gymPresetOutdoorsHint => 'Hrazdy v parku';

  @override
  String get gymSearchHint => 'Hľadať vybavenie';

  @override
  String gymSearchNone(String query) {
    return 'Pre „$query“ sa žiadne vybavenie nenašlo.';
  }

  @override
  String get gymWeights => 'Váhy';

  @override
  String get gymWeightsHint =>
      'Aké váhy tento gym má, aby sa na ne návrhy zaokrúhľovali.';

  @override
  String get gymWeightDumbbells => 'Jednoručky';

  @override
  String get gymWeightKettlebells => 'Kettlebelly';

  @override
  String get gymWeightPlates => 'Os a kotúče';

  @override
  String get gymWeightStack => 'Závažia strojov';

  @override
  String get gymWeightsUsual => 'Bežná sada';

  @override
  String gymWeightsSummary(int count, String from, String to) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count váh',
      many: '$count váh',
      few: '$count váhy',
      one: '1 váha',
    );
    return '$_temp0 · $from–$to';
  }

  @override
  String get gymWeightsPick => 'Ťukni na váhy, ktoré tento gym má.';

  @override
  String get gymWeightsUseUsual => 'Použiť bežnú sadu';

  @override
  String get gymWeightsDone => 'Hotovo';

  @override
  String get gymPlatesFromSettings => 'Ako v Nastaveniach';

  @override
  String get gymPlatesOwn => 'Tento gym má vlastnú os a kotúče';

  @override
  String get gymPlatesOwnHint => 'Inak sa použijú osi a kotúče z Nastavení.';

  @override
  String get gymPlatesBar => 'Os';

  @override
  String get gymPlatesSizes => 'Kotúče';

  @override
  String get gymStackFrom => 'Najľahšie';

  @override
  String get gymStackTo => 'Najťažšie';

  @override
  String get gymStackStep => 'Krok';

  @override
  String gymStackSummary(String from, String to, String step) {
    return '$from–$to, po $step';
  }

  @override
  String get gymChipNone => 'Bez gymu';

  @override
  String gymChipLabel(String name) {
    return 'Trénuješ v $name. Zmeniť gym';
  }

  @override
  String get gymSwitchTitle => 'Kde trénuješ?';

  @override
  String get gymManage => 'Spravovať gymy';

  @override
  String get gymNote => 'Poznámka';

  @override
  String get gymNoteHint => 'Otváracie hodiny, čo tu chýba…';

  @override
  String get gymMore => 'Viac';

  @override
  String get gymDuplicate => 'Duplikovať';

  @override
  String gymCopyName(String name) {
    return '$name (kópia)';
  }

  @override
  String get gymDelete => 'Vymazať gym';

  @override
  String gymDeleteTitle(String name) {
    return 'Vymazať $name?';
  }

  @override
  String get gymDeleteBody =>
      'Tréningy zostanú. Zmizne len gym a zoznam jeho vybavenia.';

  @override
  String gymFilterOn(String name) {
    return 'Len čo umožňuje $name';
  }

  @override
  String gymFilterHidden(int count, String name) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ďalších mimo $name',
      many: '$count ďalších mimo $name',
      few: '$count ďalšie mimo $name',
      one: '1 ďalší mimo $name',
    );
    return '$_temp0';
  }

  @override
  String get gymFilterShowAll => 'Zobraziť všetky cviky';

  @override
  String gymMissing(String name, String equipment) {
    return '$name – chýba $equipment.';
  }

  @override
  String gymSuggested(String name) {
    return 'Možné v $name';
  }

  @override
  String get gymSuggestedAny => 'Rovnaký sval';

  @override
  String get gymSuggestedNone => 'Na tento sval sa tu nedá nič robiť.';

  @override
  String get gymChooseFromLibrary => 'Vybrať z galérie';

  @override
  String get gymTrainedBefore => 'Odtrénované';

  @override
  String get recTitle => 'Regenerácia';

  @override
  String get recAllFresh => 'Všetko je oddýchnuté';

  @override
  String get recAllFreshBody =>
      'Zatrénuj si a mapa ukáže, čo potrebuje oddych.';

  @override
  String get recFront => 'Spredu';

  @override
  String get recBack => 'Zozadu';

  @override
  String get recLegendTired => 'Unavené';

  @override
  String get recLegendFresh => 'Oddýchnuté';

  @override
  String get recFresh => 'Oddýchnuté';

  @override
  String recReadyIn(String time) {
    return 'oddýchnuté o $time';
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
  String get recUnderHour => 'menej ako 1 h';

  @override
  String recPercent(int percent) {
    return '$percent %';
  }

  @override
  String get recReady => 'Pripravené na tréning';

  @override
  String get recResting => 'Potrebuje oddych';

  @override
  String recCardFresh(String muscles) {
    return 'Oddýchnuté: $muscles';
  }

  @override
  String recCardTired(String muscles) {
    return 'Regeneruje sa: $muscles';
  }

  @override
  String get recOpenMap => 'Mapa regenerácie';

  @override
  String get recGenerate => 'Vytvoriť tréning';

  @override
  String get recGenerateHint => 'Podľa toho, čo je oddýchnuté a čo má tvoj gym';

  @override
  String get recHowTitle => 'Ako sa to odhaduje';

  @override
  String get recHowBody =>
      'Ťažké série unavia cieľový sval cviku naplno a pomocné svaly čiastočne. Malé svaly sa zregenerujú asi za dva dni, veľké najviac za štyri.';

  @override
  String get genGym => 'Gym';

  @override
  String get genGymNone => 'Bez gymu: všetky cviky';

  @override
  String get genManageGyms => 'Spravovať gymy';

  @override
  String get genMinutes => 'Čas';

  @override
  String get genFocusAuto => 'Auto';

  @override
  String get genFocusFullBody => 'Celé telo';

  @override
  String get genFocusUpper => 'Horná časť';

  @override
  String get genFocusLower => 'Dolná časť';

  @override
  String get genFocusPush => 'Push';

  @override
  String get genFocusPull => 'Pull';

  @override
  String get genFocusLegs => 'Nohy';

  @override
  String get genRirHint =>
      'Pracovné série hovoria, koľko opakovaní nechať v rezerve';

  @override
  String genAutoPicked(String focus) {
    return 'Auto: $focus, dnes najviac oddýchnuté';
  }

  @override
  String genSets(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count sérií',
      many: '$count sérií',
      few: '$count série',
      one: '1 séria',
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
      other: '$count rozcvičiek',
      many: '$count rozcvičiek',
      few: '$count rozcvičky',
      one: '1 rozcvička',
    );
    return '$_temp0';
  }

  @override
  String get genReplace => 'Vymeniť';

  @override
  String get genRemove => 'Odstrániť';

  @override
  String genReplaceTitle(String name) {
    return 'Vymeniť $name';
  }

  @override
  String get genShuffle => 'Premiešať';

  @override
  String get genStart => 'Začať tréning';

  @override
  String get genStartFailed => 'Tréning sa nepodarilo začať';

  @override
  String get genEmptyTitle => 'Nie je z čoho vyberať';

  @override
  String get genEmptyBody =>
      'Tento gym nemá na toto zameranie vybavenie. Skús iný gym alebo zameranie.';

  @override
  String genWorkoutName(String focus) {
    return '$focus · vytvorené';
  }

  @override
  String get settingsGroupAppearance => 'Vzhľad';

  @override
  String get settingsGroupUnits => 'Jednotky';

  @override
  String get settingsGroupTimer => 'Časovač pauzy';

  @override
  String get settingsGroupWorkout => 'Tréning';

  @override
  String get settingsGroupPlates => 'Kalkulačka kotúčov';

  @override
  String get settingsGroupProgram => 'Program';

  @override
  String get settingsGroupData => 'Dáta';

  @override
  String get settingsGroupAccount => 'Účet';

  @override
  String get settingsGroupAbout => 'O appke';

  @override
  String get settingsTheme => 'Motív';

  @override
  String get settingsThemeSystem => 'Podľa systému';

  @override
  String get settingsThemeLight => 'Svetlý';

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
      'Váhy sa vždy ukladajú v kilogramoch a na zobrazenie sa prepočítajú, takže prepnutie nikdy nezmení tvoje záznamy.';

  @override
  String get settingsTimerEnabled => 'Časovač pauzy';

  @override
  String get settingsTimerEnabledOn => 'Spustí sa sám, keď zapíšeš sériu.';

  @override
  String get settingsTimerEnabledOff => 'Vypnutý. Sám sa nikdy nespustí.';

  @override
  String get settingsTimerStyle => 'Podoba';

  @override
  String get settingsTimerStyleNormal => 'Karta';

  @override
  String get settingsTimerStyleMini => 'Mini';

  @override
  String get settingsTimerStyleAutomatic => 'Auto';

  @override
  String get settingsTimerStyleNormalHint => 'Veľká karta dole na obrazovke.';

  @override
  String get settingsTimerStyleMiniHint => 'Malý kruh v rohu.';

  @override
  String get settingsTimerStyleAutomaticHint =>
      'Karta, ktorá sa po 15 sekundách zmenší na kruh.';

  @override
  String get settingsTimerBeep => 'Zvuk';

  @override
  String get settingsTimerBeepOff => 'Vypnuté';

  @override
  String get settingsTimerBeepEnd => 'Koniec';

  @override
  String get settingsTimerBeepLast5 => '5 s';

  @override
  String get settingsTimerBeepLast10 => '10 s';

  @override
  String get settingsTimerBeepOffHint => 'Bez zvuku.';

  @override
  String get settingsTimerBeepEndHint => 'Jedno pípnutie, keď pauza skončí.';

  @override
  String get settingsTimerBeepLast5Hint =>
      'Pípa posledných 5 sekúnd a na konci. Pri zamknutom telefóne zaznie len pípnutie na konci.';

  @override
  String get settingsTimerBeepLast10Hint =>
      'Pípa posledných 10 sekúnd a na konci. Pri zamknutom telefóne zaznie len pípnutie na konci.';

  @override
  String get settingsTimerLockedSilent => 'Povoliť upozornenia';

  @override
  String get settingsTimerLockedSilentHint =>
      'Upozornenia sú vypnuté, takže pauza, ktorá skončí pri zamknutom telefóne alebo s appkou na pozadí, nevydá žiadny zvuk.';

  @override
  String get settingsTimerLowersAudio => 'Stíšiť iný zvuk';

  @override
  String get settingsTimerLowersAudioHint =>
      'Pri pípaní časovača stíši hudbu alebo podcasty.';

  @override
  String get settingsTimerVibration => 'Vibrácie';

  @override
  String get settingsTimerVibrationHint => 'Zavibruje, keď pauza skončí.';

  @override
  String get settingsExtraSets => 'Série navyše';

  @override
  String get settingsExtraSetsHint =>
      'Pridávaj alebo uberaj pracovné série počas tréningu.';

  @override
  String get settingsProgressTips => 'Tipy na pokrok';

  @override
  String get settingsProgressTipsHint =>
      'Návrhy váhy a opakovaní pre rozcvičky a pracovné série.';

  @override
  String get settingsPlatesCalculator => 'Kalkulačka kotúčov';

  @override
  String get settingsPlatesCalculatorHint =>
      'Ukáže, ktoré kotúče naložiť na každú stranu.';

  @override
  String get settingsPlatesConfig => 'Osi a kotúče';

  @override
  String settingsPlatesSummary(String bar, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count kotúčov',
      many: '$count kotúčov',
      few: '$count kotúče',
      one: '1 kotúč',
    );
    return 'os $bar · $_temp0';
  }

  @override
  String settingsPlatesUnitHint(String unit) {
    return 'Všetko tu je v $unit. Jednotku zmeníš v Nastaveniach.';
  }

  @override
  String get settingsPlatesGroupBars => 'Osi';

  @override
  String get settingsPlatesBarbell => 'Rovná os';

  @override
  String get settingsPlatesDumbbell => 'Os jednoručky';

  @override
  String get settingsPlatesDumbbellHint =>
      'Prázdna os jednej nakladacej jednoručky.';

  @override
  String get settingsPlatesOtherBar => 'Iná os';

  @override
  String get settingsPlatesOtherBarHint => 'EZ os alebo krátka os.';

  @override
  String get settingsPlatesGroupPlates => 'Kotúče';

  @override
  String get settingsPlatesListHint =>
      'Všetky veľkosti kotúčov, ktoré môžeš naložiť. Ťuknutím kotúč odstrániš.';

  @override
  String get settingsPlatesAdd => 'Pridať';

  @override
  String get settingsPlatesAddHint => 'Nový kotúč';

  @override
  String get settingsPlatesInvalid => 'Zadaj váhu väčšiu ako nula.';

  @override
  String get settingsPlatesDuplicate => 'Tento kotúč už v zozname je.';

  @override
  String settingsPlatesRemove(String plate) {
    return 'Odstrániť $plate';
  }

  @override
  String get settingsPlatesRestore => 'Obnoviť predvolené';

  @override
  String get settingsShowSchedule => 'Týždenný rozvrh';

  @override
  String get settingsShowScheduleHint =>
      'Ukáže kalendár tréningových dní a dní voľna s dňami týždňa.';

  @override
  String get settingsDataExport => 'Exportovať zálohu';

  @override
  String get settingsDataExportHint =>
      'Programy, cviky, tréningy, poznámky, nastavenia a zdravotné dáta v jednom súbore.';

  @override
  String get settingsAutoBackup => 'Automatická záloha';

  @override
  String settingsAutoBackupOffHint(String store) {
    return 'Vypnutá. Po každom dokončenom cviku a tréningu aktualizuje jeden súbor zálohy v priečinku, ktorý vyberieš. Vynecháva zdravotné dáta, tep a tréningy z $store; tie sú v Exportovať zálohu.';
  }

  @override
  String settingsAutoBackupOnHint(String folder, String store) {
    return 'Zapnutá. Po každom dokončenom cviku a tréningu sa aktualizuje súbor zálohy v $folder. Vynecháva zdravotné dáta, tep a tréningy z $store.';
  }

  @override
  String settingsAutoBackupLastSaved(String folder, String store, String when) {
    return 'Zapnutá. Po každom dokončenom cviku a tréningu sa aktualizuje súbor zálohy v $folder. Vynecháva zdravotné dáta, tep a tréningy z $store. Naposledy $when.';
  }

  @override
  String settingsAutoBackupFolderLost(String folder) {
    return 'Priečinok $folder už nie je dostupný. Ťukni a vyber ho znova.';
  }

  @override
  String settingsAutoBackupFailed(String folder) {
    return 'Posledná záloha do $folder sa neuložila. Ťukni a skús to znova.';
  }

  @override
  String get settingsAutoBackupSomeFolder => 'tvoj priečinok';

  @override
  String get settingsAutoBackupNow => 'Zálohovať teraz';

  @override
  String get settingsAutoBackupChangeFolder => 'Vybrať iný priečinok';

  @override
  String get settingsAutoBackupTurnOff => 'Vypnúť';

  @override
  String settingsAutoBackupTurnedOn(String folder) {
    return 'Zálohy sa budú ukladať do $folder';
  }

  @override
  String settingsAutoBackupSaved(String folder) {
    return 'Záloha uložená do $folder';
  }

  @override
  String settingsAutoBackupNotSaved(String folder) {
    return 'Zálohu sa nepodarilo uložiť do $folder';
  }

  @override
  String get settingsAutoBackupNoFolder =>
      'Tento priečinok sa nepodarilo otvoriť';

  @override
  String get settingsAutoBackupTurnedOff => 'Automatická záloha vypnutá';

  @override
  String get settingsDataExportCsv => 'Exportovať CSV';

  @override
  String get settingsDataExportCsvHint =>
      'Tréningy, telesná váha, miery a dni Wellness ako tabuľkové súbory.';

  @override
  String get settingsDataExportCsvEmpty => 'Zatiaľ nie je čo exportovať';

  @override
  String get settingsDataImport => 'Importovať zo súboru';

  @override
  String get settingsDataImportHint =>
      'Záloha Sore Today alebo export zo starej appky SoreToday.';

  @override
  String get settingsDataDeleteHistory => 'Vymazať históriu tréningov';

  @override
  String get settingsDataDeleteHistoryHint =>
      'Odstráni každý tréning a zapísanú sériu.';

  @override
  String get settingsDataDeleteEverything => 'Vymazať všetko';

  @override
  String get settingsDataDeleteEverythingHint =>
      'Odstráni plány, tréningy, telesnú váhu, miery a dáta Wellness. Nastavenia zostanú.';

  @override
  String get settingsDataExportFailed => 'Dáta sa nepodarilo exportovať';

  @override
  String get settingsDataImportNotRecognised =>
      'Tento súbor nie je záloha Sore Today ani export zo SoreToday';

  @override
  String get settingsDataImportNewer =>
      'Táto záloha je z novšej verzie appky. Aktualizuj appku a skús to znova.';

  @override
  String get settingsDataImportDamaged =>
      'Táto záloha je poškodená a nedá sa prečítať. Nič sa nezmenilo.';

  @override
  String get settingsDataImportFailed =>
      'Súbor sa nepodarilo importovať. Nič sa nezmenilo.';

  @override
  String get settingsDataImportDoneTitle => 'Import dokončený';

  @override
  String get settingsDataImportBackupBody =>
      'Záloha sa pridala k tomu, čo tu už je; čo bolo v oboch, teraz zodpovedá zálohe.';

  @override
  String settingsDataImportLegacyBody(String program) {
    return 'Tvoj program je teraz $program.';
  }

  @override
  String get settingsDataResultPrograms => 'Programy';

  @override
  String get settingsDataResultExercises => 'Cviky';

  @override
  String get settingsDataResultWorkouts => 'Tréningy';

  @override
  String get settingsDataResultSets => 'Série';

  @override
  String get settingsDataResultNotes => 'Poznámky';

  @override
  String get settingsDataResultSettings => 'Prevzaté nastavenia';

  @override
  String settingsDataWarnings(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count vecí na kontrolu',
      many: '$count vecí na kontrolu',
      few: '$count veci na kontrolu',
      one: '1 vec na kontrolu',
    );
    return '$_temp0';
  }

  @override
  String get settingsDataDone => 'Hotovo';

  @override
  String get settingsDataHistoryDeleted => 'História tréningov vymazaná';

  @override
  String get settingsDataEverythingDeleted => 'Všetky dáta vymazané';

  @override
  String get settingsDataDeleteFailed =>
      'Nepodarilo sa vymazať. Nič sa nezmenilo.';

  @override
  String get settingsDataDeleteHistoryTitle => 'Vymazať históriu tréningov?';

  @override
  String get settingsDataDeleteHistoryBody =>
      'Každý tréning a zapísaná séria navždy zmizne. Programy, cviky, poznámky a nastavenia zostanú.';

  @override
  String get settingsDataDeleteEverythingTitle => 'Vymazať všetko?';

  @override
  String get settingsDataDeleteEverythingBody =>
      'Programy, rutiny, cviky, tréningy, poznámky, gymy, telesná váha, miery, fotky pokroku a dáta Wellness navždy zmiznú. Zostanú len nastavenia. Ak ich možno budeš chcieť späť, najprv exportuj zálohu; fotky v nej nie sú.';

  @override
  String get settingsDataConfirmWord => 'VYMAZAŤ';

  @override
  String settingsDataConfirmPrompt(String word) {
    return 'Na potvrdenie napíš $word';
  }

  @override
  String get settingsDataConfirmCancel => 'Zrušiť';

  @override
  String get settingsDataConfirmDelete => 'Navždy vymazať';

  @override
  String get settingsAccountTitle => 'Prihlásenie a synchronizácia';

  @override
  String get settingsAccountBody =>
      'Prihlás sa a tvoj tréning bude v bezpečí a rovnaký na každom zariadení. Bez účtu všetko zostáva v tomto telefóne.';

  @override
  String get settingsAccountApple => 'Prihlásiť sa cez Apple';

  @override
  String get settingsAccountGoogle => 'Prihlásiť sa cez Google';

  @override
  String get settingsAccountEmail => 'Prihlásiť sa e-mailom';

  @override
  String get accountTermsNote =>
      'Prihlásením súhlasíš s Podmienkami používania. Zásady ochrany súkromia hovoria, čo sa uchováva a ako to vymazať.';

  @override
  String accountTermsNoteOther(String name) {
    return 'Prihlásením súhlasíš s Podmienkami používania. $name prevádzkuje niekto iný, preto sa ho opýtaj, ako zaobchádza s tvojimi dátami.';
  }

  @override
  String get accountSignedIn => 'Prihlásený účet';

  @override
  String get accountSyncNow => 'Synchronizovať teraz';

  @override
  String get accountSyncing => 'Synchronizuje sa…';

  @override
  String accountLastSynced(String time) {
    return 'Naposledy synchronizované $time';
  }

  @override
  String get accountNeverSynced => 'Zatiaľ nesynchronizované';

  @override
  String get accountSyncOffline =>
      'Bez pripojenia. Zmeny čakajú v tomto telefóne a nahrajú sa neskôr.';

  @override
  String get accountSyncSignedOut =>
      'Prihlásenie vypršalo. Prihlás sa znova a synchronizácia bude pokračovať.';

  @override
  String get accountSyncServer =>
      'Server zmeny neprijal. Zostávajú v tomto telefóne; skús to neskôr.';

  @override
  String get accountSignOut => 'Odhlásiť sa';

  @override
  String get accountSignOutTitle => 'Odhlásiť sa?';

  @override
  String get accountSignOutBody =>
      'Tvoje dáta zostanú v tomto telefóne. Čo zmeníš počas odhlásenia, nahrá sa po ďalšom prihlásení.';

  @override
  String get accountDelete => 'Vymazať účet';

  @override
  String get accountDeleteTitle => 'Vymazať tvoj účet?';

  @override
  String get accountDeleteBody =>
      'Tvoj účet a všetko, čo sa doň synchronizovalo, sa zo servera navždy vymaže. Čo je v tomto telefóne, zostane tu.';

  @override
  String get accountDeleteDone => 'Účet vymazaný';

  @override
  String get accountSignInStaysTitle =>
      'Tvoje dáta sú vymazané, prihlásenie nie';

  @override
  String accountSignInStaysOurs(String email) {
    return 'Všetko v tvojom účte je preč. Prihlásenie s tvojou e-mailovou adresou sa nepodarilo vymazať. Napíš na $email a vymažeme ho.';
  }

  @override
  String get accountSignInStaysOther =>
      'Všetko v tvojom účte je preč. Prihlásenie s tvojou e-mailovou adresou sa nepodarilo vymazať. Požiadaj o to prevádzkovateľa tohto servera.';

  @override
  String get accountDeleteFailed =>
      'Účet sa nepodarilo vymazať. Skús to znova, keď budeš online.';

  @override
  String get accountEmailHint => 'E-mail';

  @override
  String get accountEmailSend => 'Poslať kód';

  @override
  String accountEmailSent(String email) {
    return 'Poslali sme kód na $email. Zadaj ho tu alebo otvor odkaz z e-mailu v tomto telefóne.';
  }

  @override
  String get accountCodeHint => 'Kód z e-mailu';

  @override
  String get accountCodeVerify => 'Prihlásiť sa';

  @override
  String get accountSignInWrongCode =>
      'Tento kód nefungoval. Skontroluj ho alebo si vyžiadaj nový.';

  @override
  String get accountSignInOffline =>
      'Bez pripojenia. Skús to znova, keď budeš online.';

  @override
  String get accountSignInFailed => 'Prihlásenie sa nepodarilo. Skús to znova.';

  @override
  String get accountSwitchTitle => 'V tomto telefóne sú dáta iného účtu';

  @override
  String get accountSwitchBody =>
      'Tréningy v tomto telefóne patria účtu, ktorý bol prihlásený predtým, a s týmto sa nemiešajú. Ak ich chceš nechať, najprv ich zálohuj a potom ich nahraď dátami tohto účtu.';

  @override
  String get accountSwitchBackup => 'Najprv zálohovať';

  @override
  String get accountSwitchReplace => 'Nahradiť týmto účtom';

  @override
  String get accountSwitchCancel => 'Znova sa odhlásiť';

  @override
  String get settingsAboutVersion => 'Verzia';

  @override
  String settingsAboutVersionValue(String version, String build) {
    return '$version ($build)';
  }

  @override
  String get settingsAboutPrivacy => 'Zásady ochrany súkromia';

  @override
  String get settingsAboutTerms => 'Podmienky používania';

  @override
  String get settingsAboutSupport => 'Podpora';

  @override
  String get settingsAboutHealth => 'Nie je to zdravotnícka pomôcka';

  @override
  String get settingsAboutHealthHint =>
      'Pripravenosť, regenerácia a biologický vek sú odhady. Skôr než začneš trénovať, alebo keď ťa niečo bolí, poraď sa s lekárom.';

  @override
  String get settingsAboutLicences => 'Licencie';

  @override
  String get settingsAboutLicencesHint =>
      'Softvér s otvoreným kódom v tejto appke.';

  @override
  String get mediaPlay => 'Prehrať animáciu';

  @override
  String get mediaPause => 'Pozastaviť animáciu';

  @override
  String get mediaShow => 'Zobraziť pohyb';

  @override
  String get mediaWrongPicture => 'Nesprávny obrázok?';

  @override
  String get mediaPictureChoose => 'Vyber správny cvik';

  @override
  String get mediaPictureNone => 'Nezobrazovať obrázok';

  @override
  String get tabToday => 'Dnes';

  @override
  String get tabWorkouts => 'Tréningy';

  @override
  String get quickEmpty => 'Prázdny';

  @override
  String get quickSmart => 'Smart';

  @override
  String get quickCardio => 'Kardio';

  @override
  String get quickEmptyCaption => 'Pridávaj priebežne';

  @override
  String quickSmartCaption(String what, int minutes) {
    return '$what · $minutes min';
  }

  @override
  String get wkProgramTitle => 'Program';

  @override
  String get wkAllPrograms => 'Všetky programy';

  @override
  String planWeek(String unit, int week) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'Cyklus',
      'other': 'Týždeň',
    });
    return '$_temp0 $week';
  }

  @override
  String wkWeekOf(String unit, int week, int weeks) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'Cyklus',
      'other': 'Týždeň',
    });
    return '$_temp0 $week z $weeks';
  }

  @override
  String wkDaysAWeek(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dní v týždni',
      many: '$count dní v týždni',
      few: '$count dni v týždni',
      one: '1 deň v týždni',
    );
    return '$_temp0';
  }

  @override
  String wkCycleDone(String unit) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'Priechod',
      'other': 'Cyklus',
    });
    return '$_temp0 hotový';
  }

  @override
  String get wkDayToday => 'Dnes';

  @override
  String get wkDayUpNext => 'Na rade';

  @override
  String get wkOpenProgram => 'Otvoriť program';

  @override
  String get wkNoProgramTitle => 'Trénuj podľa programu';

  @override
  String get wkNoProgramBody =>
      'Program ti plánuje týždne: ktoré dni, ktoré cviky a ako ťažko. Dnes ti potom ukáže každý deň.';

  @override
  String get wkRoutinesTitle => 'Moje rutiny';

  @override
  String wkSeeAll(int count) {
    return 'Zobraziť všetky ($count)';
  }

  @override
  String wkFolderLine(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Priečinok · $count rutín',
      many: 'Priečinok · $count rutín',
      few: 'Priečinok · $count rutiny',
      one: 'Priečinok · 1 rutina',
    );
    return '$_temp0';
  }

  @override
  String get wkNoRoutinesLine => 'Tvoje vlastné tréningy na ktorýkoľvek deň.';

  @override
  String get wkPlansTitle => 'Začať od plánu';

  @override
  String get wkReadyMade => 'Hotové plány';

  @override
  String get wkReadyMadeSub =>
      'Programy a rutiny, ktoré si pridáš a upravíš podľa seba';

  @override
  String get wkImport => 'Importovať';

  @override
  String get wkImportSub => 'Súbor s plánom, program alebo tvoja história';

  @override
  String get wkNewProgramSub => 'Vlastné týždne a dni, od nuly';

  @override
  String get wkImportPlanFile => 'Súbor s plánom';

  @override
  String get wkImportPlanFileSub =>
      'Rutiny alebo program, ktoré niekto zdieľal';

  @override
  String get wkImportProgram => 'Program alebo export zo SoreToday';

  @override
  String get wkImportProgramSub =>
      'Súbor s programom alebo všetko zo starej appky';

  @override
  String get wkImportHistory => 'História z inej appky';

  @override
  String get wkImportHistorySub => 'Hevy, Strong, FitNotes alebo Fitbod';

  @override
  String get wkSearch => 'Hľadať';

  @override
  String get wkSearchHint => 'Rutiny a programy';

  @override
  String wkSearchNothing(String query) {
    return 'Pre „$query“ sa nič nenašlo';
  }

  @override
  String get wkActiveProgram => 'Teraz ideš podľa';

  @override
  String get progressEmptyTitle => 'Tu sa ukáže tvoj pokrok';

  @override
  String get progressEmptyBody =>
      'Grafy, rekordy, objem svalov a regenerácia sa dopĺňajú, ako trénuješ. Váhu a miery si môžeš hore zapísať kedykoľvek.';

  @override
  String get progressEmptyAction => 'Začni prvý tréning';

  @override
  String gymChipToday(String name) {
    return '$name · dnes';
  }

  @override
  String get gymTodayTitle => 'Kde dnes trénuješ?';

  @override
  String get gymTodayYours => 'Tvoje gymy';

  @override
  String get gymTodayTravelling => 'Dnes na cestách';

  @override
  String gymUsualName(String name) {
    return '$name (zvyčajný)';
  }

  @override
  String gymMakeUsual(String name) {
    return 'Nastaviť $name ako zvyčajný gym';
  }

  @override
  String get gymTravelHotel => 'Hotelový gym';

  @override
  String get gymTravelOutdoors => 'Park alebo vonku';

  @override
  String get gymTravelBodyweight => 'Bez vybavenia';

  @override
  String smartTodayMinutes(int minutes) {
    return '~$minutes min';
  }

  @override
  String get smartTodaySetProfile => 'Nastav si cieľ, nech ti to lepšie sadne';

  @override
  String get smartTodayAdjust => 'Upraviť';

  @override
  String get todayPickDay => 'Vybrať iný deň';

  @override
  String todayPickDayTitle(String unit, int week) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'Cyklus',
      'other': 'Týždeň',
    });
    return '$_temp0 $week: vyber deň';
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
  String get todayModeSmart => 'Smart';

  @override
  String get todayNoProgramBody =>
      'Program ti plánuje týždne: ktoré dni, ktoré cviky a ako ťažko. Vyber si hotový, alebo trénuj podľa svojich rutín či so Smart tréningom.';

  @override
  String get todayEmptyWorkoutHint =>
      'Prázdny tréning začína bez cvikov: pridávaj ich priebežne.';

  @override
  String get glanceStrength => 'Posilňovanie';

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
      few: 'dni',
      one: 'deň',
    );
    return '$_temp0';
  }

  @override
  String get glanceMinutes => 'minút';

  @override
  String get glanceRecovery => 'Regenerácia';

  @override
  String get glanceFresh => 'Oddýchnuté';

  @override
  String get glanceAllReady => 'všetky svaly pripravené';

  @override
  String get glanceResting => 'ešte sa regenerujú';

  @override
  String get tabProgress => 'Pokrok';

  @override
  String get tabProfile => 'Profil';

  @override
  String get workoutsHistory => 'História';

  @override
  String get exLinkLibrary => 'Prepojiť s cvikom z knižnice';

  @override
  String get exLinkedLibrary => 'Cvik z knižnice';

  @override
  String get exUnlinkLibrary => 'Rozpojiť';

  @override
  String get exLinkPickLibrary => 'Vyber cvik z knižnice';

  @override
  String get exHistoryAllWorkouts => 'Všetky tréningy';

  @override
  String get exHistoryOutsidePrograms => 'Mimo programu';

  @override
  String get exHistoryAllWeeks => 'Všetky týždne';

  @override
  String get exHistoryFilterTitle => 'Zobraziť tréningy';

  @override
  String get exHistoryWeekTitle => 'Týždeň';

  @override
  String exHistoryWeek(int week) {
    return 'Týždeň $week';
  }

  @override
  String get libMuscleNeck => 'Krk';

  @override
  String get libMuscleFrontDelts => 'Predné ramená';

  @override
  String get libMuscleObliques => 'Šikmé brušné svaly';

  @override
  String get libMuscleSerratus => 'Pílovitý sval';

  @override
  String get libMuscleAbductors => 'Abduktory';

  @override
  String get libMuscleHipFlexors => 'Ohýbače bedra';

  @override
  String get libRegionChest => 'Hrudník';

  @override
  String get libRegionBack => 'Chrbát';

  @override
  String get libRegionShoulders => 'Ramená';

  @override
  String get libRegionArms => 'Ruky';

  @override
  String get libRegionCore => 'Stred tela';

  @override
  String get libRegionLegs => 'Nohy';

  @override
  String get libRegionCardio => 'Kardio';

  @override
  String get libRegionOther => 'Iné';

  @override
  String get libEqBodyweight => 'Vlastná váha';

  @override
  String get libEqBarbell => 'Veľká činka';

  @override
  String get libEqDumbbell => 'Jednoručky';

  @override
  String get libEqKettlebell => 'Kettlebell';

  @override
  String get libEqEzBar => 'EZ os';

  @override
  String get libEqTrapBar => 'Trap bar';

  @override
  String get libEqCable => 'Kladka';

  @override
  String get libEqMachine => 'Stroj';

  @override
  String get libEqSmithMachine => 'Multipress';

  @override
  String get libEqSledMachine => 'Leg press / hacken drep';

  @override
  String get libEqBand => 'Odporová guma';

  @override
  String get libEqPullUpBar => 'Hrazda';

  @override
  String get libEqDipStation => 'Bradlá';

  @override
  String get libEqBench => 'Lavička';

  @override
  String get libEqAddedWeight => 'Pridaná záťaž';

  @override
  String get libEqStabilityBall => 'Fit lopta';

  @override
  String get libEqMedicineBall => 'Medicinbal';

  @override
  String get libEqBosu => 'Bosu';

  @override
  String get libEqFoamRoller => 'Penový valec';

  @override
  String get libEqAbWheel => 'Koliesko na brucho';

  @override
  String get libEqRope => 'Lano';

  @override
  String get libEqCardioMachine => 'Kardio stroj';

  @override
  String get libEqOther => 'Iné';

  @override
  String get libSourceAll => 'Všetko';

  @override
  String get libSourceUsed => 'Použité';

  @override
  String get libSourceMine => 'Moje';

  @override
  String get libSourceLibrary => 'Knižnica';

  @override
  String get libFilterMuscle => 'Sval';

  @override
  String get libFilterEquipment => 'Vybavenie';

  @override
  String get libFilterAllMuscles => 'Všetky svaly';

  @override
  String get libFilterAnyEquipment => 'Všetko vybavenie';

  @override
  String get libFilterClear => 'Vymazať';

  @override
  String get libNoMuscle => 'Žiadny';

  @override
  String get libFieldSecondary => 'Zapája aj';

  @override
  String get libChoose => 'Vybrať';

  @override
  String get libDone => 'Hotovo';

  @override
  String get libSteps => 'Ako na to';

  @override
  String get libNoVideo => 'Zatiaľ bez videa';

  @override
  String get libAddVideo => 'Pridať odkaz na video';

  @override
  String get libVideoLink => 'Odkaz na video';

  @override
  String get libVideoSheetBody => 'Vlož odkaz z YouTube a cvik dostane náhľad.';

  @override
  String get libVideoHint => 'https://youtu.be/…';

  @override
  String get libVideoRemove => 'Odstrániť odkaz';

  @override
  String get libPickerTitle => 'Vybrať cvik';

  @override
  String get libPickerRecent => 'Nedávne';

  @override
  String get libPickerOther => 'Ostatné cviky';

  @override
  String get libPickerDetails => 'Detail cviku';

  @override
  String libShowResults(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Zobraziť $count cvikov',
      many: 'Zobraziť $count cvikov',
      few: 'Zobraziť $count cviky',
      one: 'Zobraziť 1 cvik',
      zero: 'Žiadne cviky',
    );
    return '$_temp0';
  }

  @override
  String libFilterMuscleCount(int count) {
    return 'Svaly: $count';
  }

  @override
  String libFilterEquipmentCount(int count) {
    return 'Vybavenie · $count';
  }

  @override
  String libStepCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count krokov',
      many: '$count krokov',
      few: '$count kroky',
      one: '1 krok',
    );
    return '$_temp0';
  }

  @override
  String libPickerCreate(String name) {
    return 'Vytvoriť „$name“';
  }

  @override
  String get actionSave => 'Uložiť';

  @override
  String get actionDelete => 'Vymazať';

  @override
  String get statRecord => 'Osobný rekord';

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
      other: '$count opakovaní',
      many: '$count opakovaní',
      few: '$count opakovania',
      one: '1 opakovanie',
    );
    return '$_temp0';
  }

  @override
  String statWorkouts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tréningov',
      many: '$count tréningov',
      few: '$count tréningy',
      one: '1 tréning',
    );
    return '$_temp0';
  }

  @override
  String get statToday => 'Dnes';

  @override
  String get statYesterday => 'Včera';

  @override
  String statDaysAgo(int days) {
    return 'pred $days dňami';
  }

  @override
  String statCycleWeek(int cycle, int week) {
    return 'Cyklus $cycle · Týždeň $week';
  }

  @override
  String get muscleChest => 'Hrudník';

  @override
  String get muscleBack => 'Chrbát';

  @override
  String get muscleLats => 'Široký sval chrbta';

  @override
  String get muscleMidBack => 'Stred chrbta';

  @override
  String get muscleLowerBack => 'Spodný chrbát';

  @override
  String get muscleTraps => 'Trapézy';

  @override
  String get muscleShoulders => 'Ramená';

  @override
  String get muscleSideDelts => 'Bočné ramená';

  @override
  String get muscleRearDelts => 'Zadné ramená';

  @override
  String get muscleBiceps => 'Biceps';

  @override
  String get muscleTriceps => 'Triceps';

  @override
  String get muscleForearms => 'Predlaktia';

  @override
  String get muscleAbs => 'Brucho';

  @override
  String get muscleGlutes => 'Zadok';

  @override
  String get muscleQuads => 'Predné stehná';

  @override
  String get muscleHamstrings => 'Zadné stehná';

  @override
  String get muscleAdductors => 'Adduktory';

  @override
  String get muscleCalves => 'Lýtka';

  @override
  String get muscleLegs => 'Nohy';

  @override
  String get muscleFullBody => 'Celé telo';

  @override
  String get muscleCardio => 'Kardio';

  @override
  String get muscleWeakPoint => 'Slabé miesto';

  @override
  String get muscleOther => 'Iné';

  @override
  String get exSearchHint => 'Hľadať cviky';

  @override
  String get exFilterUsed => 'Mnou použité';

  @override
  String get exGroupAlphabet => 'A – Z';

  @override
  String get exGroupMuscle => 'Sval';

  @override
  String exCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count cvikov',
      many: '$count cvikov',
      few: '$count cviky',
      one: '1 cvik',
    );
    return '$_temp0';
  }

  @override
  String get exNeverDone => 'Zatiaľ neodcvičené';

  @override
  String get exOwn => 'Vlastný';

  @override
  String get exArchived => 'Vymazané';

  @override
  String get exAdd => 'Nový cvik';

  @override
  String get exEdit => 'Upraviť cvik';

  @override
  String get exDelete => 'Vymazať cvik';

  @override
  String get exFieldName => 'Názov';

  @override
  String get exFieldNameHint => 'napr. Y na kladke';

  @override
  String get exFieldMuscle => 'Svalová partia';

  @override
  String get exFieldPhoto => 'Fotka';

  @override
  String get exPhotoChange => 'Zmeniť';

  @override
  String get exPhotoRemove => 'Odstrániť';

  @override
  String get exPhotoNotSaved =>
      'Cvik je uložený, ale jeho fotka nie. Skús fotku pridať znova.';

  @override
  String get exPhotoShow => 'Zobraziť fotku';

  @override
  String get exPhotoPrivacy =>
      'Zostáva v tomto telefóne. Nesynchronizuje sa ani nie je v zálohách a exportoch tejto appky.';

  @override
  String get exFieldVideo => 'Odkaz na video';

  @override
  String get exFieldVideoHint => 'Odkaz na YouTube (nepovinné)';

  @override
  String get exFieldMeasure => 'Meria sa';

  @override
  String get exMeasureWeight => 'Váha × opakovania';

  @override
  String get exMeasureTime => 'Čas';

  @override
  String get exMeasureText => 'Text';

  @override
  String get exMeasureWeightHelp => 'Váha a opakovania.';

  @override
  String get exMeasureTimeHelp => 'Sekundy namiesto opakovaní, napr. plank.';

  @override
  String get exMeasureTextHelp => 'Slovo namiesto váhy, napr. farba gumy.';

  @override
  String get exMeasureChoice => 'Zoznam';

  @override
  String get exMeasureChoiceHelp =>
      'Záťaž každej série vyberáš z vlastného zoznamu, napr. farby gúm. Opakovania zostanú číslom.';

  @override
  String get choiceValues => 'Hodnoty, v poradí';

  @override
  String get choiceLaterIs => 'Nižšie v zozname je to';

  @override
  String get choiceHarder => 'Ťažšie';

  @override
  String get choiceEasier => 'Ľahšie';

  @override
  String get choiceAdd => 'Pridať hodnotu';

  @override
  String get choiceNewHint => 'Nová hodnota, napr. Zelená';

  @override
  String get choiceLabelHint => 'Názov';

  @override
  String choiceRemove(String label) {
    return 'Odstrániť $label';
  }

  @override
  String choiceColour(String label) {
    return 'Farba: $label';
  }

  @override
  String get choiceNoColour => 'Bez farby';

  @override
  String get choiceEmpty => 'Pridaj hodnoty, z ktorých vyberáš, v poradí.';

  @override
  String get choiceUseSaved => 'Použiť zoznam';

  @override
  String get choiceSave => 'Uložiť zoznam';

  @override
  String get choiceSaveTitle => 'Uložiť tento zoznam';

  @override
  String get choiceSaveBody =>
      'Uložené zoznamy môžeš použiť v ktoromkoľvek pláne. Každý plán má svoju kópiu.';

  @override
  String get choiceSaveName => 'Názov zoznamu';

  @override
  String choiceSaved(String name) {
    return 'Uložené ako $name';
  }

  @override
  String get choiceBuiltIn => 'Vstavané';

  @override
  String get choiceYourLists => 'Tvoje zoznamy';

  @override
  String get choiceResistanceBands => 'Odporové gumy (farby)';

  @override
  String get choiceAssistanceBands => 'Gumy na dopomoc (farby)';

  @override
  String choiceListSummary(int count, String direction) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count hodnôt',
      many: '$count hodnôt',
      few: '$count hodnoty',
      one: '1 hodnota',
    );
    return '$_temp0 · $direction';
  }

  @override
  String get choiceHarderDown => 'nižšie v zozname ťažšie';

  @override
  String get choiceEasierDown => 'nižšie v zozname ľahšie';

  @override
  String choiceDeleteSaved(String name) {
    return 'Vymazať $name';
  }

  @override
  String get choicePick => 'Vyber hodnotu';

  @override
  String get choiceNoList =>
      'Tento cvik zatiaľ nemá zoznam. Pridaj hodnoty v pláne.';

  @override
  String get choiceClear => 'Vymazať';

  @override
  String choiceTip(int reps, String from, String value) {
    return 'Minule $reps opak. pri $from: skús $value';
  }

  @override
  String get choiceRecordHardest => 'Najťažšia hodnota';

  @override
  String get choiceRecordMostReps => 'Najviac opakovaní podľa hodnoty';

  @override
  String get choiceProgressHint =>
      'Najťažšia hodnota každého tréningu; vyššie je ťažšie.';

  @override
  String choiceRepsAt(int reps) {
    return '$reps opak.';
  }

  @override
  String get exNameRequired => 'Daj cviku názov';

  @override
  String get exVideoInvalid => 'Toto nevyzerá ako odkaz';

  @override
  String exDeleteTitle(String name) {
    return 'Vymazať $name?';
  }

  @override
  String get exDeleteBody =>
      'Zmizne zo zoznamu cvikov. Tréningy, v ktorých bol, zostanú, ako sú.';

  @override
  String get exEmptyTitle => 'Zatiaľ žiadne cviky';

  @override
  String get exEmptyBody => 'Importuj program alebo pridaj vlastný cvik.';

  @override
  String get exNoMatchTitle => 'Nič sa nenašlo';

  @override
  String get exNoMatchBody => 'Skús iný názov alebo zruš filtre.';

  @override
  String get exClearFilters => 'Zrušiť filtre';

  @override
  String get exWatchVideo => 'Pozrieť video';

  @override
  String get exOpenVideo => 'Otvoriť video';

  @override
  String get exCoachNote => 'Z programu';

  @override
  String get exAlternatives => 'Alternatívy';

  @override
  String get exNotes => 'Moje poznámky';

  @override
  String get exAddNote => 'Pridať poznámku';

  @override
  String get exEditNote => 'Upraviť poznámku';

  @override
  String get exNoteHint => 'Výška sedadla, úchop, na čo dávať pozor…';

  @override
  String get exNoNotes =>
      'Sem si zapíš nastavenie stroja, úchop a na čo myslieť nabudúce.';

  @override
  String get exNoteEdited => 'upravené';

  @override
  String get exDeleteNote => 'Vymazať poznámku';

  @override
  String exShowAllNotes(int count) {
    return 'Zobraziť všetky ($count)';
  }

  @override
  String get exShowLess => 'Zobraziť menej';

  @override
  String get exRecords => 'Rekordy';

  @override
  String get exRecordWeight => 'Najvyššia váha';

  @override
  String get exRecordOneRm => 'Odhad 1RM';

  @override
  String get exRecordReps => 'Najviac opakovaní';

  @override
  String get exRecordVolume => 'Najvyšší objem';

  @override
  String get exProgress => 'Pokrok';

  @override
  String get exChartOneRm => 'Odhad 1RM';

  @override
  String get exChartTopSet => 'Najťažšia séria';

  @override
  String get exChartVolume => 'Objem';

  @override
  String get exChartNeedsData => 'Odcvič to ešte raz a uvidíš tu trend.';

  @override
  String get exChartNoData => 'Zatiaľ žiadne zapísané váhy.';

  @override
  String get exHistory => 'História';

  @override
  String get exNoHistoryTitle => 'Zatiaľ neodcvičené';

  @override
  String get exNoHistoryBody =>
      'Keď tento cvik zapíšeš, ukáže sa tu každá séria.';

  @override
  String get histViewWorkouts => 'Tréningy';

  @override
  String get histViewCalendar => 'Kalendár';

  @override
  String get histViewProgress => 'Pokrok';

  @override
  String get histThisWeek => 'Tento týždeň';

  @override
  String get histThisMonth => 'Tento mesiac';

  @override
  String get histTotal => 'Celkom';

  @override
  String histRecords(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count rekordov',
      many: '$count rekordov',
      few: '$count rekordy',
      one: '1 rekord',
    );
    return '$_temp0';
  }

  @override
  String get histUnfinished => 'Nedokončené';

  @override
  String get histEmptyTitle => 'Zatiaľ žiadne tréningy';

  @override
  String get histEmptyBody =>
      'Každý dokončený tréning sa ukáže tu, so sériami, rekordmi a pokrokom v čase.';

  @override
  String get histEmptyImport => 'Importovať staršie tréningy';

  @override
  String get histNoWorkoutThatDay => 'V tento deň žiadny tréning.';

  @override
  String get histPrevMonth => 'Predchádzajúci mesiac';

  @override
  String get histNextMonth => 'Ďalší mesiac';

  @override
  String get histTrainingDays => 'Tréningové dni';

  @override
  String get histPerWeek => 'Dni v týždni';

  @override
  String get histStreak => 'Týždne v rade';

  @override
  String get histExercisesTrained => 'Cviky';

  @override
  String get histWeeklyVolume => 'Týždenný objem';

  @override
  String get histWeeklyVolumeSub => 'Váha × opakovania, posledných 12 týždňov';

  @override
  String get histConsistency => 'Pravidelnosť';

  @override
  String get histConsistencySub => 'Tréningové dni v týždni';

  @override
  String histDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dní',
      many: '$count dní',
      few: '$count dni',
      one: '1 deň',
    );
    return '$_temp0';
  }

  @override
  String get histMuscleSets => 'Série na svalovú partiu';

  @override
  String get histRangeThisWeek => 'Tento týždeň';

  @override
  String get histRangeLastWeek => 'Minulý týždeň';

  @override
  String get histRangeFourWeeks => '4 týždne';

  @override
  String get histMuscleFourWeeksSub =>
      'Týždenný priemer za posledné štyri týždne';

  @override
  String get histMuscleNone => 'V tomto období žiadne série.';

  @override
  String get actTitle => 'Aktivita';

  @override
  String get actWorkouts => 'Tréningy';

  @override
  String get actPerWeek => 'Za týždeň';

  @override
  String get actCurrentRun => 'Aktuálne v rade';

  @override
  String get actLongestRun => 'Najdlhšie v rade';

  @override
  String actWeeks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'týždňov v rade',
      many: 'týždňov v rade',
      few: 'týždne v rade',
      one: 'týždeň v rade',
    );
    return '$_temp0';
  }

  @override
  String get actYearEmpty => 'V tomto roku žiadne tréningy.';

  @override
  String get actTapDay => 'Ťukni na deň v mape a uvidíš jeho tréningy.';

  @override
  String actDaySets(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pracovných sérií',
      many: '$count pracovných sérií',
      few: '$count pracovné série',
      one: '1 pracovná séria',
    );
    return '$_temp0';
  }

  @override
  String get actOlderYear => 'Predchádzajúci rok';

  @override
  String get actNewerYear => 'Ďalší rok';

  @override
  String get actLegendHint => 'Odtieň podľa pracovných sérií';

  @override
  String get actLegendFewer => 'Menej';

  @override
  String get actLegendMore => 'Viac';

  @override
  String actCardYear(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tréningov tento rok',
      many: '$count tréningov tento rok',
      few: '$count tréningy tento rok',
      one: '1 tréning tento rok',
    );
    return '$_temp0';
  }

  @override
  String actCardRun(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count týždňov v rade',
      many: '$count týždňov v rade',
      few: '$count týždne v rade',
      one: '1 týždeň v rade',
      zero: 'Zatiaľ žiadne týždne v rade',
    );
    return '$_temp0';
  }

  @override
  String get volTitle => 'Objem svalov';

  @override
  String get volRangeCustom => 'Vlastné';

  @override
  String get volAveragePerWeek => 'priemer za týždeň';

  @override
  String get volMuscles => 'Svaly';

  @override
  String get volSetsPerWeek => 'série za týždeň · oproti predtým';

  @override
  String get volRangeHint =>
      'Svetlý pás označuje 10 – 20 sérií za týždeň, kde sa pohybuje veľa ľudí, keď chcú, aby sval rástol. Je to vodidlo, nie verdikt: čo sedí tebe, závisí od tvojho tréningu.';

  @override
  String get volNotTrained => 'V tomto období netrénované';

  @override
  String get volHowTitle => 'Ako sa počítajú série';

  @override
  String get volHowBody =>
      'Pracovná séria sa počíta ako jedna pre hlavné svaly cviku a ako polovica pre svaly, ktoré pomáhajú. Drop sety a ďalšie série, ktoré nadväzujú na predošlú, sa počítajú za polovicu; rozcvičky sa nepočítajú. Séria do zlyhania sa počíta ako každá iná.';

  @override
  String get volLegendUnit => 'série za týždeň';

  @override
  String volSourcesTotal(String sets) {
    return 'Série v tomto období: $sets';
  }

  @override
  String get volSourcesNone => 'Tento sval sa v tomto období netrénoval.';

  @override
  String get volSourcesExercises => 'Cviky';

  @override
  String get volSourcesWorkouts => 'Tréningy';

  @override
  String volSets(String sets) {
    return 'Série: $sets';
  }

  @override
  String get volCardNone => 'Tento týždeň zatiaľ žiadne série.';

  @override
  String volCardTop(String muscles) {
    return 'Tento týždeň: $muscles';
  }

  @override
  String get histDuration => 'Trvanie';

  @override
  String get histSetsLabel => 'Série';

  @override
  String get histVolume => 'Objem';

  @override
  String get histRecordsLabel => 'Rekordy';

  @override
  String get histEditWorkout => 'Upraviť tréning';

  @override
  String get histDeleteWorkout => 'Vymazať tréning';

  @override
  String get histDeleteTitle => 'Vymazať tento tréning?';

  @override
  String histDeleteBody(int sets) {
    return 'Vymažú sa aj všetky jeho zapísané série ($sets). Nedá sa to vrátiť.';
  }

  @override
  String get histNotFound => 'Tento tréning tu už nie je.';

  @override
  String get histNoteThatDay => 'Poznámka z toho dňa';

  @override
  String get histWorkoutDeleted => 'Tréning vymazaný';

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
  String get editRpeTooltip => 'Cieľové úsilie (RPE)';

  @override
  String get editRpeNone => 'Bez RPE';

  @override
  String get editRpeNoneLong => 'Bez cieľa RPE';

  @override
  String get editRpeFailure => 'RPE 10 · do zlyhania';

  @override
  String tipDeloadBannerRpe(String rpe) {
    return 'Deload · RPE najviac $rpe. Dnes zvoľni.';
  }

  @override
  String get genRpe => 'Ciele RPE';

  @override
  String get smartTitle => 'Smart tréning';

  @override
  String get smartTodayCard => 'Čo mám dnes trénovať?';

  @override
  String get smartTodayCardBody =>
      'Tréning podľa tvojho gymu, cieľa a regenerácie';

  @override
  String get smartChoice => 'Dnes';

  @override
  String get smartChoiceAuto => 'Odporúčané';

  @override
  String get smartChoiceMuscles => 'Vybrať svaly';

  @override
  String get smartMusclesTitle => 'Svaly na tréning';

  @override
  String get smartMusclesDone => 'Hotovo';

  @override
  String get smartMusclesNone => 'Nič vybrané';

  @override
  String smartMusclesMore(String names, int count) {
    return '$names +$count';
  }

  @override
  String smartWhyAuto(String day) {
    return 'Odporúčané ($day): oddýchnuté svaly, ktorým tento týždeň zostáva najviac';
  }

  @override
  String smartWhySplit(String day) {
    return 'Tvoj deň: $day';
  }

  @override
  String get smartWhyMuscles => 'Svaly podľa tvojho výberu';

  @override
  String smartTargetShort(int percent, int sets, int target) {
    return '$percent % · série $sets/$target';
  }

  @override
  String get smartTargetLegend =>
      '% regenerácie · pracovné série tento týždeň z týždenného cieľa';

  @override
  String smartEstimate(int minutes, int available) {
    return 'asi $minutes z $available min';
  }

  @override
  String get smartSupersets =>
      'Cviky sú spárované do supersérií, aby sa to zmestilo do času';

  @override
  String smartLoad(String weight, String unit) {
    return '$weight $unit';
  }

  @override
  String get smartLoadProgression => 'ďalší krok';

  @override
  String get smartLoadMax => 'z tvojej najlepšej série';

  @override
  String get smartLoadRelated => 'z podobného cviku';

  @override
  String get smartLoadStarter => 'prvýkrát, začni zľahka';

  @override
  String smartFirstNote(String weight) {
    return 'Prvýkrát: začni okolo $weight a nájdi váhu, pri ktorej ti zostanú dve opakovania v rezerve.';
  }

  @override
  String get smartActions => 'Možnosti cviku';

  @override
  String smartSupersetTag(String group) {
    return 'Superséria $group';
  }

  @override
  String get smartActionSets => 'Zmeniť série';

  @override
  String get smartActionUp => 'Posunúť vyššie';

  @override
  String get smartActionDown => 'Posunúť nižšie';

  @override
  String get smartActionLess => 'Odporúčať menej';

  @override
  String get smartActionNever => 'Už neodporúčať';

  @override
  String get smartSetsTitle => 'Pracovné série';

  @override
  String get smartAdd => 'Pridať cvik';

  @override
  String get smartSaveRoutine => 'Uložiť ako rutinu';

  @override
  String get smartSaved => 'Uložené do tvojich rutín';

  @override
  String smartLessDone(String name) {
    return '$name sa bude objavovať menej často';
  }

  @override
  String smartNeverDone(String name) {
    return '$name sa už nebude odporúčať';
  }

  @override
  String get smartConditioning => 'Kondícia';

  @override
  String smartConditioningLine(int minutes) {
    return '$minutes min kardia na záver';
  }

  @override
  String get smartCardioWarmUp => 'Kardio na rozcvičku';

  @override
  String smartCardioWarmUpLine(int minutes) {
    return '$minutes min zľahka pred posilňovaním';
  }

  @override
  String get smartCardioZone2 => 'Blok v zóne 2';

  @override
  String smartCardioZone2Line(int minutes) {
    return '$minutes min zľahka v zóne 2 na záver';
  }

  @override
  String get smartCardioAdd => 'Pridať kardio';

  @override
  String get smartCardioChoose => 'Kardio v tomto tréningu';

  @override
  String get smartCardioAuto => 'Navrhnuté podľa tvojho cieľa';

  @override
  String get smartCardioAutoHint =>
      'Vybrané podľa tvojho cieľa a času, ktorý máš';

  @override
  String get smartCardioWarmUpHint => 'Pár ľahkých minút pred prvým cvikom';

  @override
  String get smartCardioFinisherHint =>
      'Krátke a ostré po posilňovaní; šetrí unavené nohy';

  @override
  String get smartCardioZone2Hint =>
      '15 až 20 ľahkých minút na vytrvalosť a spaľovanie tuku';

  @override
  String get smartCardioNone => 'Bez kardia';

  @override
  String get smartAdaptedTitle =>
      'Dnešný deň programu, prispôsobený tomuto gymu';

  @override
  String smartAdaptedBody(String day, String program, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count cvikov vymenených',
      many: '$count cvikov vymenených',
      few: '$count cviky vymenené',
      one: '1 cvik vymenený',
    );
    return '$day z $program: rovnaké svaly a série, $_temp0 za to, čo má tento gym.';
  }

  @override
  String smartAdaptedPaused(String day, String program) {
    return '$day z $program: program je pozastavený, takže deň sa trénuje ako samostatný tréning.';
  }

  @override
  String smartAdaptedSwap(String from, String to) {
    return '$from → $to';
  }

  @override
  String get smartAdaptedStart => 'Začať prispôsobený deň';

  @override
  String get smartProfileHint =>
      'Nastav si cieľ a skúsenosti, nech sú tréningy lepšie';

  @override
  String smartGoal(String goal) {
    return 'Cieľ: $goal';
  }

  @override
  String smartWorkoutName(String title) {
    return 'Smart · $title';
  }

  @override
  String get profileTitle => 'Tréningový profil';

  @override
  String get profileGoal => 'Cieľ';

  @override
  String get profileGoalLoseFat => 'Spáliť tuk';

  @override
  String get profileGoalGeneralFitness => 'Celková kondícia';

  @override
  String get profileGoalBuildMuscle => 'Nabrať svaly';

  @override
  String get profileGoalGetStronger => 'Zosilnieť';

  @override
  String get profileLevel => 'Skúsenosti';

  @override
  String get profileLevelBeginner => 'Začiatočník';

  @override
  String get profileLevelIntermediate => 'Mierne pokročilý';

  @override
  String get profileLevelAdvanced => 'Pokročilý';

  @override
  String get profileDays => 'Dni v týždni';

  @override
  String get profileMinutes => 'Bežný tréning';

  @override
  String get profileSplit => 'Split';

  @override
  String get profileSplitAuto => 'Auto';

  @override
  String get profileSplitFullBody => 'Celé telo';

  @override
  String get profileSplitUpperLower => 'Horná / dolná časť';

  @override
  String get profileSplitPushPullLegs => 'Push / pull / nohy';

  @override
  String profileSplitAutoHint(String split, int days) {
    return 'Auto trénuje $split, dni v týždni: $days';
  }

  @override
  String get profileRir => 'Cieľové úsilie pri pracovných sériách';

  @override
  String get profileRirHint =>
      'Pracovné série dostanú cieľ RIR (alebo RPE). Rozcvičky nikdy.';

  @override
  String get profileVariety => 'Obmena cvikov';

  @override
  String get profileVarietyLow => 'Malá';

  @override
  String get profileVarietyMedium => 'Stredná';

  @override
  String get profileVarietyHigh => 'Veľká';

  @override
  String get profileVarietyHint =>
      'Malá drží tvoje zvyčajné cviky; veľká ich mení z tréningu na tréning';

  @override
  String get profileExercises => 'Preferencie cvikov';

  @override
  String get profileExercisesEmpty =>
      'Označ cviky v Smart tréningu: obľúbené, menej často alebo nikdy.';

  @override
  String get profilePrefFavorite => 'Obľúbené';

  @override
  String get profilePrefLess => 'Menej často';

  @override
  String get profilePrefNever => 'Nikdy';

  @override
  String get profilePrefClear => 'Bez preferencie';

  @override
  String get profileSettingsGroup => 'Tréning';

  @override
  String profileSettingsSubtitle(String goal, int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days dní',
      many: '$days dní',
      few: '$days dni',
      one: '1 deň',
    );
    return '$goal · $_temp0 v týždni';
  }

  @override
  String get settingsDistanceUnit => 'Jednotka vzdialenosti';

  @override
  String get settingsDistanceKm => 'Kilometre (km)';

  @override
  String get settingsDistanceMi => 'Míle (mi)';

  @override
  String get settingsWeightStep => 'Krok navrhovanej váhy';

  @override
  String get settingsWeightStepUsual => 'Automaticky';

  @override
  String get settingsWeightStepHint =>
      'Navrhované váhy (rozcvičky, progresia, Smart tréningy, hodinky) sa zaokrúhľujú na tento krok, takže s 1 kg sa nikdy neukáže 17,5 kg. Automaticky použije váhy tvojho gymu, inak tvoje kotúče, inak 2,5 kg (5 lb). Váhy zo zoznamu gymu majú stále prednosť. Ručne môžeš vždy napísať akúkoľvek váhu a tvoje záznamy sa nikdy nezmenia.';

  @override
  String get settingsDistanceHint =>
      'Vzdialenosti sa vždy ukladajú v metroch. Kým si jednotku nevyberieš, riadi sa jednotkou váhy.';

  @override
  String get settingsTrackEffort => 'Sledovať úsilie (RIR/RPE)';

  @override
  String get settingsTrackEffortOn =>
      'Pracovné série sa pýtajú na opakovania v rezerve tam, kde plán určuje cieľ.';

  @override
  String get settingsTrackEffortOff =>
      'Žiadny stĺpec, ciele ani otázky na úsilie, tu ani v hodinkách. Pokrok ide podľa opakovaní a váhy. Skôr zapísané úsilie zostane uložené.';

  @override
  String get planEffortLabel => 'Sledovanie úsilia (RIR/RPE)';

  @override
  String get planEffortSetting => 'Ako v Nastaveniach';

  @override
  String get planEffortOn => 'Zapnuté';

  @override
  String get planEffortOff => 'Vypnuté';

  @override
  String get planEffortSettingOnHelp =>
      'Riadi sa Nastaveniami, kde je sledovanie úsilia zapnuté.';

  @override
  String get planEffortSettingOffHelp =>
      'Riadi sa Nastaveniami, kde je sledovanie úsilia vypnuté.';

  @override
  String get planEffortOnHelp =>
      'Pracovné série tu ukazujú úsilie a pýtajú sa naň, nech je v Nastaveniach čokoľvek.';

  @override
  String get planEffortOffHelp =>
      'Bez cieľov a otázok na úsilie; pokrok ide podľa opakovaní a váhy. Už nastavené ciele zostanú uložené.';

  @override
  String get settingsEffortScale => 'Stupnica úsilia';

  @override
  String get settingsEffortRir => 'RIR';

  @override
  String get settingsEffortRpe => 'RPE';

  @override
  String get settingsEffortHint =>
      'RIR počíta opakovania v rezerve, RPE hodnotí úsilie do 10: RPE je 10 mínus RIR, takže RIR 2 je RPE 8. Prepnutie zmení len zobrazenie a zadávanie úsilia, nikdy tvoje záznamy.';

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
  String get stopwatchStart => 'Spustiť stopky';

  @override
  String get stopwatchStop => 'Zastaviť stopky';

  @override
  String get inputCardio => 'Kardio';

  @override
  String get inputDistance => 'Čas + vzdialenosť';

  @override
  String get exMeasureDistance => 'Čas a vzdialenosť';

  @override
  String get exMeasureDistanceHelp =>
      'Kardio ako beh, bicykel alebo veslovanie; tempo a rýchlosť sa vypočítajú.';

  @override
  String get editCardioTimeHint => 'Čas, napr. 20:00';

  @override
  String editDistanceHint(String unit) {
    return 'Vzdialenosť ($unit)';
  }

  @override
  String get exRecordDistance => 'Najďalej';

  @override
  String get exRecordDuration => 'Najdlhší čas';

  @override
  String get exRecordPace => 'Najlepšie tempo';

  @override
  String get exChartDistance => 'Vzdialenosť';

  @override
  String get exChartDuration => 'Čas';

  @override
  String get exChartPace => 'Tempo';

  @override
  String get exChartNoCardio => 'Zatiaľ žiadny zapísaný čas ani vzdialenosť.';

  @override
  String get summaryDistance => 'Vzdialenosť';

  @override
  String get summaryCardioTime => 'Čas kardia';

  @override
  String get histDistance => 'Vzdialenosť';

  @override
  String get webToolsTitle => 'MCP a API';

  @override
  String get webToolsSubtitle =>
      'Pripoj asistenta alebo vytvor kľúč API, na webe';

  @override
  String get webToolsFailed =>
      'Webová stránka sa neotvorila. Skús to znova, keď budeš online.';

  @override
  String get cardioTitle => 'Kardio';

  @override
  String get cardioTodayTitle => 'Dnešné kardio';

  @override
  String get cardioWeekTitle => 'Tento týždeň';

  @override
  String get cardioProgressTitle => 'Pokrok v kardiu';

  @override
  String get cardioStartSession => 'Začať kardio';

  @override
  String get cardioOptional => 'Nepovinné';

  @override
  String get cardioSettingsTitle => 'Nastavenia kardia';

  @override
  String get cardioSettingsOpen => 'Nastavenia kardia';

  @override
  String cardioSessionTitle(String type, String modality) {
    return '$type · $modality';
  }

  @override
  String cardioMinutes(int minutes) {
    return '$minutes min';
  }

  @override
  String get cardioModRun => 'Beh vonku';

  @override
  String get cardioModTreadmill => 'Bežecký pás';

  @override
  String get cardioModRowing => 'Veslovací trenažér';

  @override
  String get cardioModBike => 'Stacionárny bicykel';

  @override
  String get cardioModAirBike => 'Air bike';

  @override
  String get cardioModElliptical => 'Eliptický trenažér';

  @override
  String get cardioModStairs => 'Schodový trenažér';

  @override
  String get cardioModSkiErg => 'Ski erg';

  @override
  String get cardioModJumpRope => 'Švihadlo';

  @override
  String get cardioModWalk => 'Chôdza';

  @override
  String get cardioTypeEasy => 'Zľahka';

  @override
  String get cardioTypeLong => 'Dlhé';

  @override
  String get cardioTypeTempo => 'Tempo';

  @override
  String get cardioTypeIntervals => 'Intervaly';

  @override
  String get cardioTypeHills => 'Kopce';

  @override
  String get cardioTypeHiit => 'HIIT';

  @override
  String get cardioTypeRecoveryWalk => 'Regeneračná chôdza';

  @override
  String get cardioTypeRunWalk => 'Beh/chôdza';

  @override
  String get cardioSegWarmup => 'Rozcvička';

  @override
  String get cardioSegSteady => 'Rovnomerne';

  @override
  String get cardioSegWork => 'Záťaž';

  @override
  String get cardioSegRecovery => 'Pauza';

  @override
  String get cardioSegCooldown => 'Schladenie';

  @override
  String get cardioSegRun => 'Beh';

  @override
  String get cardioSegWalk => 'Chôdza';

  @override
  String cardioEffort(int effort) {
    return 'Úsilie $effort/10';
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
  String get cardioWhyHard => 'Tento týždeň je na rade ťažké kardio.';

  @override
  String get cardioWhyEasy => 'Ľahká aeróbna práca buduje základ.';

  @override
  String get cardioWhyLegs =>
      'Nohy sú z posilňovania ešte unavené, preto je dnešok ľahký a šetrí ich.';

  @override
  String get cardioWhyBeforeKey =>
      'Blíži sa dôležitá aktivita, preto je dnešok ľahký a šetrí nohy.';

  @override
  String get cardioWhyPlanned => 'Máš to dnes v pláne.';

  @override
  String get cardioWhyAfterHard =>
      'Včera to bolo ťažké, preto je dnešok ľahký.';

  @override
  String get cardioWhyWeekDone =>
      'Kardio na tento týždeň je hotové. Toto je navyše.';

  @override
  String get cardioWhyRunWalk => 'Ďalší krok tvojho plánu beh/chôdza.';

  @override
  String get cardioPacesOwn => 'Tempá podľa tvojich nedávnych výsledkov';

  @override
  String get cardioPacesDefault => 'Tempá pre začiatočníkov, kým nezapíšeš beh';

  @override
  String get cardioByEffort =>
      'Riaď sa úsilím: zapíš kardio so vzdialenosťou a dostaneš tempá';

  @override
  String cardioWeekSessions(int done, int total) {
    return 'Kardio: $done z $total';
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
      other: 'Predtým $count týždňov v rade',
      many: 'Predtým $count týždňov v rade',
      few: 'Predtým $count týždne v rade',
      one: 'Predtým 1 týždeň v rade',
      zero: 'Prvý týždeň',
    );
    return '$_temp0';
  }

  @override
  String get cardioMixHard => 'Ťažké';

  @override
  String get cardioMixEasy => 'Zľahka';

  @override
  String get cardioTrainOn => 'Trénovať v dňoch';

  @override
  String get cardioSuggested => 'Navrhnuté';

  @override
  String get cardioGoal => 'Cieľ';

  @override
  String get cardioGoalLoseFat => 'Spáliť tuk';

  @override
  String get cardioGoalFitness => 'Celková kondícia';

  @override
  String get cardioGoalMuscle => 'Nabrať svaly';

  @override
  String get cardioGoalStrength => 'Zosilnieť';

  @override
  String get cardioFocus => 'Beh';

  @override
  String get cardioFocusKeepFit => 'Udržať kondíciu';

  @override
  String get cardioFocusBeginner => 'Začať behať';

  @override
  String get cardioFocus5k => '5 km';

  @override
  String get cardioFocus10k => '10 km';

  @override
  String get cardioFavouriteAny => 'Čokoľvek';

  @override
  String get cardioActivitiesIDo => 'Moje aktivity';

  @override
  String get cardioActivitiesIDoLine =>
      'Navrhujú a plánujú sa len tieto. Ručne môžeš stále začať ktorúkoľvek inú.';

  @override
  String get cardioActivitiesAll => 'Všetko';

  @override
  String cardioActivitiesAllBut(String name) {
    return 'Všetky okrem $name';
  }

  @override
  String cardioActivitiesCount(int done, int all) {
    return '$done z $all';
  }

  @override
  String get cardioSettingsRowAll => 'Všetky aktivity';

  @override
  String cardioSettingsRowCount(int done, int all) {
    return 'Aktivity: $done z $all';
  }

  @override
  String get cardioSave => 'Uložiť';

  @override
  String cardioSegmentOf(int index, int total) {
    return 'Úsek $index z $total';
  }

  @override
  String cardioNextSegment(String what) {
    return 'Ďalej: $what';
  }

  @override
  String get cardioLastSegment => 'Posledný úsek';

  @override
  String get cardioTimerStart => 'Začať';

  @override
  String get cardioTimerPause => 'Pozastaviť';

  @override
  String get cardioTimerResume => 'Pokračovať';

  @override
  String get cardioTimerNext => 'Ďalej';

  @override
  String get cardioTimerDone => 'Všetky úseky hotové';

  @override
  String cardioTimerLeft(String time) {
    return 'zostáva $time';
  }

  @override
  String cardioTimerGo(String distance) {
    return 'Choď $distance';
  }

  @override
  String get cardioDetails => 'Podrobnosti';

  @override
  String get cardioDetailsTitle => 'Podrobnosti kardia';

  @override
  String get cardioDetailsFor => 'Pre';

  @override
  String get cardioWholeSession => 'Celé kardio';

  @override
  String cardioSegmentNumber(int index) {
    return 'Úsek $index';
  }

  @override
  String get cardioInclineField => 'Sklon %';

  @override
  String get cardioLevelField => 'Úroveň';

  @override
  String get cardioCadenceField => 'Kadencia';

  @override
  String get cardioStrokeRateField => 'Frekvencia záberov';

  @override
  String get cardioHeartRateField => 'Priem. tep';

  @override
  String get cardioCaloriesField => 'Kalórie';

  @override
  String get cardioDetailsSaved => 'Podrobnosti uložené';

  @override
  String get cardioStatsTime => 'Čas za týždeň';

  @override
  String get cardioStatsDistance => 'Vzdialenosť za týždeň';

  @override
  String get cardioStatsPace => 'Tempo';

  @override
  String get cardioStatsBest => 'Najlepšie výkony';

  @override
  String get cardioStatsLongest => 'Najdlhšie';

  @override
  String get cardioStatsFarthest => 'Najďalej';

  @override
  String get cardioStatsByModality => 'Podľa druhu';

  @override
  String cardioStatsSessions(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count aktivít',
      many: '$count aktivít',
      few: '$count aktivity',
      one: '1 aktivita',
    );
    return '$_temp0';
  }

  @override
  String get cardioNoHistory => 'Zatiaľ žiadne kardio';

  @override
  String get cardioNoHistoryBody =>
      'Odcvič dnešné kardio a uvidíš tu svoj pokrok.';

  @override
  String cardioHistoryCardLine(int minutes) {
    return 'Tento týždeň $minutes min kardia';
  }

  @override
  String get cardioHistoryCardNone => 'Tento týždeň zatiaľ žiadne kardio';

  @override
  String cardioDistanceLabel(String distance) {
    return '$distance';
  }

  @override
  String get cardioHalfMarathon => 'Polmaratón';

  @override
  String get cardioStartFailed => 'Kardio sa nepodarilo začať';

  @override
  String get cardioModSwim => 'Plávanie';

  @override
  String get cardioModCycle => 'Bicykel vonku';

  @override
  String get cardioModHike => 'Turistika';

  @override
  String get cardioModOther => 'Iná aktivita';

  @override
  String get cardioPacesDefaultSwim =>
      'Tempá pre začiatočníkov, kým nezapíšeš plávanie';

  @override
  String get cardioElevationField => 'Prevýšenie (m)';

  @override
  String get cardioPoolField => 'Dĺžka bazéna (m)';

  @override
  String get cardioLapsField => 'Bazény';

  @override
  String get cardioStrokeField => 'Štýl';

  @override
  String get cardioEffortField => 'Úsilie (1–10)';

  @override
  String get cardioStrokeFreestyle => 'Kraul';

  @override
  String get cardioStrokeBreaststroke => 'Prsia';

  @override
  String get cardioStrokeBackstroke => 'Znak';

  @override
  String get cardioStrokeButterfly => 'Motýlik';

  @override
  String get cardioStrokeMixed => 'Zmiešaný';

  @override
  String get cardioLogSession => 'Zapísať kardio';

  @override
  String get cardioLogTitle => 'Zapísať kardio';

  @override
  String get cardioLogActivity => 'Aktivita';

  @override
  String get cardioLogName => 'Čo máš za sebou?';

  @override
  String get cardioLogNameHint => 'Futbal, tenis, joga, lezenie…';

  @override
  String get cardioLogTime => 'Čas (minúty alebo 1:05:00)';

  @override
  String cardioLogDistance(String unit) {
    return 'Vzdialenosť ($unit)';
  }

  @override
  String get cardioLogToday => 'Dnes';

  @override
  String get cardioLogYesterday => 'Včera';

  @override
  String get cardioLogMissing => 'Zadaj, ako dlho to trvalo.';

  @override
  String get cardioLogNameMissing => 'Pomenuj aktivitu.';

  @override
  String cardioLogSaved(String name) {
    return '$name: zapísané';
  }

  @override
  String get cardioLogFailed => 'Nepodarilo sa zapísať. Skús to znova.';

  @override
  String get tipDeloadBannerPlain => 'Deload · dnes zvoľni.';

  @override
  String tipIntroBanner(String rir) {
    return 'Úvodný týždeň · RIR $rir alebo viac. Zostaň ďaleko od zlyhania.';
  }

  @override
  String tipIntroBannerRpe(String rpe) {
    return 'Úvodný týždeň · RPE najviac $rpe. Zostaň ďaleko od zlyhania.';
  }

  @override
  String get tipIntroBannerPlain =>
      'Úvodný týždeň · zostaň ďaleko od zlyhania.';

  @override
  String get tipIntro => 'úvodný týždeň, bez pridávania';

  @override
  String rirAtLeast(String rir) {
    return 'RIR $rir+';
  }

  @override
  String rpeAtMost(String rpe) {
    return 'RPE ≤$rpe';
  }

  @override
  String get weekKindTitle => 'Typ týždňa';

  @override
  String get weekKindNormal => 'Bežný';

  @override
  String get weekKindIntro => 'Úvodný';

  @override
  String get weekKindDeload => 'Deload';

  @override
  String get weekKindNormalHelp =>
      'Trénuj podľa cieľového úsilia plánu. Pokrok sa sleduje.';

  @override
  String get weekKindIntroHelp =>
      'Ľahký prvý týždeň. Zostaň ďaleko pod cieľovým úsilím; nič sa neráta ako nesplnené a váhy nerastú.';

  @override
  String get weekKindDeloadHelp =>
      'Ľahší týždeň na regeneráciu. Váhy klesnú; nič sa neráta ako nesplnené ani ako krok späť.';

  @override
  String get weekKindLooksLighter =>
      'Ciele tohto týždňa sú ľahšie než minulý týždeň. Je to deload?';

  @override
  String weekKindThisWeek(String unit) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'cyklus',
      'other': 'týždeň',
    });
    return 'Tento $_temp0';
  }

  @override
  String get historyIntroWeekNote =>
      'Z úvodného týždňa: do pokroku sa nepočíta.';

  @override
  String get historyDeloadWeekNote =>
      'Z deload týždňa: do pokroku sa nepočíta.';

  @override
  String weeklyProgressEasy(String kind) {
    return '$kind týždeň';
  }

  @override
  String get editLoggedSet => 'Upraviť sériu';

  @override
  String get gpsTrack => 'Sledovať cez GPS';

  @override
  String get gpsTrackWhy =>
      'Meria vzdialenosť a kreslí trasu. Poloha sa číta len počas záznamu tejto aktivity a trasa zostáva v tomto telefóne.';

  @override
  String get gpsAskFailed => 'Na sledovanie cez GPS treba prístup k polohe.';

  @override
  String get gpsDenied =>
      'Prístup k polohe je pre Sore Today vypnutý. Povoľ ho v Nastaveniach alebo zapíš vzdialenosť ručne.';

  @override
  String get gpsReduced =>
      'Presná poloha je vypnutá, takže trasa by bola veľmi nepresná. Zapni ju v Nastaveniach alebo zapíš vzdialenosť ručne.';

  @override
  String get gpsServicesOff =>
      'Lokalizačné služby sú v tomto telefóne vypnuté. Zapni ich v Nastaveniach alebo zapíš vzdialenosť ručne.';

  @override
  String get gpsNoBackground =>
      'Tento telefón so zamknutou obrazovkou trasu nezaznamená. Nechaj Sore Today otvorené alebo zapíš vzdialenosť ručne.';

  @override
  String get gpsLost =>
      'GPS sa zastavilo: prístup k polohe bol vypnutý. Zvyšok zapíš ručne.';

  @override
  String get gpsOpenSettings => 'Otvoriť Nastavenia';

  @override
  String get gpsByHand => 'Zapísať ručne';

  @override
  String get gpsAutoPause => 'Pri zastavení automaticky pozastaviť';

  @override
  String get gpsAutoPaused => 'Automaticky pozastavené';

  @override
  String get gpsWaiting => 'Čaká sa na GPS…';

  @override
  String get gpsWeak => 'Slabý signál GPS';

  @override
  String get gpsOk => 'GPS';

  @override
  String get gpsDistance => 'Vzdialenosť';

  @override
  String get gpsMovingTime => 'Čas v pohybe';

  @override
  String get gpsPace => 'Tempo';

  @override
  String get gpsAvgPace => 'Priem. tempo';

  @override
  String get gpsSpeed => 'Rýchlosť';

  @override
  String get gpsAvgSpeed => 'Priem. rýchlosť';

  @override
  String get gpsClimb => 'Stúpanie';

  @override
  String gpsMeters(int meters) {
    return '$meters m';
  }

  @override
  String gpsToGo(String distance) {
    return 'zostáva $distance';
  }

  @override
  String get gpsNotificationTitle => 'Zaznamenáva sa trasa';

  @override
  String get gpsNotificationText =>
      'Sore Today používa pri tvojej aktivite GPS.';

  @override
  String get gpsRoute => 'Trasa';

  @override
  String get gpsSplits => 'Medzičasy';

  @override
  String gpsSplitKm(int number) {
    return 'Km $number';
  }

  @override
  String gpsSplitMile(int number) {
    return 'Míľa $number';
  }

  @override
  String get gpsRoutesTitle => 'Trasy GPS';

  @override
  String gpsRoutesHint(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count trás v tomto telefóne',
      many: '$count trás v tomto telefóne',
      few: '$count trasy v tomto telefóne',
      one: '1 trasa v tomto telefóne',
      zero: 'Žiadne trasy v tomto telefóne',
    );
    return '$_temp0. Synchronizuje sa len vzdialenosť, čas, stúpanie a medzičasy.';
  }

  @override
  String get gpsDeleteRoutes => 'Vymazať všetky trasy';

  @override
  String get gpsDeleteRoutesBody =>
      'Mapy tvojich aktivít sa z tohto telefónu navždy vymažú. Vzdialenosť, čas, stúpanie a medzičasy zostanú v histórii.';

  @override
  String get gpsRoutesInBackup => 'Zahrnúť trasy do záloh';

  @override
  String get gpsRoutesInBackupHint =>
      'Vypnuté: záloha obsahuje vzdialenosť, čas, stúpanie a medzičasy, nie to, kadiaľ trasa viedla.';

  @override
  String get heartRateTitle => 'Tep';

  @override
  String get heartZonesTitle => 'Tepové zóny';

  @override
  String get heartZonesAutomatic => 'Automaticky';

  @override
  String get heartZonesManual => 'Vlastné';

  @override
  String get heartZonesUnknown => 'Zatiaľ neznáme';

  @override
  String get heartZonesUnknownHint =>
      'Pripoj Apple Health kvôli pokojovému tepu a pridaj rok narodenia alebo maximálny tep.';

  @override
  String heartZonesZone2(String range) {
    return 'Zóna 2: $range';
  }

  @override
  String heartZoneName(int zone) {
    return 'Zóna $zone';
  }

  @override
  String get heartZonesFrom => 'Vypočítané z';

  @override
  String get heartZonesBirthYear => 'Rok narodenia';

  @override
  String get heartZonesMax => 'Maximálny tep';

  @override
  String get heartZonesMaxHint => 'Prázdne: odhadne sa z veku.';

  @override
  String get heartZonesOwn => 'Tvoje vlastné zóny';

  @override
  String get heartZonesOwnHint =>
      'Najnižší tep za minútu pre zóny 2 až 5, napr. 133,146,159,172. Prázdne: automaticky.';

  @override
  String get heartZoneAlerts => 'Upozornenia na zóny na Apple Watch';

  @override
  String get heartZoneAlertsHint =>
      'Ťuknutie na zápästie po 20 sekundách mimo cieľovej zóny úseku.';

  @override
  String get devicesTitle => 'Zariadenia';

  @override
  String get devicesSignalLive => 'Zariadenia: naživo';

  @override
  String get devicesSignalTrouble => 'Zariadenia: neodpovedajú';

  @override
  String get devicesSignalOff => 'Zariadenia: nepripojené';

  @override
  String get devicesWatch => 'Apple Watch';

  @override
  String get devicesWatchUses => 'Tvoje série a časovač pauzy';

  @override
  String get devicesWatchUsesHeart => 'Tvoje série, časovač pauzy a tep';

  @override
  String get devicesStrapUses => 'Tep';

  @override
  String get devicesStrapUsesWatch => 'Tep, aj na hodinkách';

  @override
  String get devicesLive => 'Naživo';

  @override
  String get devicesNotResponding => 'Neodpovedá';

  @override
  String get devicesNotRespondingHint =>
      'Appka v hodinkách je zatvorená, hodinky sú mimo dosahu alebo ich nemáš na ruke. Čo tam zapíšeš, príde, keď sa spojenie obnoví.';

  @override
  String get devicesNotOpen => 'Nie je otvorené';

  @override
  String get devicesNotOpenHint =>
      'Otvor appku v hodinkách a sleduj tam tento tréning.';

  @override
  String get devicesConnecting => 'Pripája sa…';

  @override
  String get devicesNoHeartRate => 'Žiadny tep';

  @override
  String get devicesNoHeartRateHint =>
      'Pripojené, ale tep neprichádza. Navlhči elektródy a skontroluj, či pás dobre sedí.';

  @override
  String get devicesLost => 'Spojenie prerušené';

  @override
  String get devicesLostHint =>
      'Pripojí sa samo. Pás nechaj nasadený a blízko telefónu.';

  @override
  String devicesBpm(int bpm) {
    return '$bpm úderov/min';
  }

  @override
  String devicesBattery(int percent) {
    return 'Batéria $percent %';
  }

  @override
  String get devicesOpenOnWatch => 'Otvoriť v hodinkách';

  @override
  String get devicesOpenAsked => 'Hodinky dostali požiadavku otvoriť tréning.';

  @override
  String get devicesOpenFailed => 'S hodinkami sa nepodarilo spojiť.';

  @override
  String get devicesStrapSettings => 'Nastavenia tepu';

  @override
  String get watchLiveTitle => 'Naživo z Apple Watch';

  @override
  String get watchLiveWaiting => 'Čaká sa na Apple Watch…';

  @override
  String get watchLivePause => 'Pozastaviť';

  @override
  String get watchLiveResume => 'Pokračovať';

  @override
  String get watchLiveNext => 'Ďalší úsek';

  @override
  String get watchLiveEnd => 'Ukončiť';

  @override
  String watchLiveZone(int zone) {
    return 'ZÓNA $zone';
  }

  @override
  String watchLiveLeft(String amount) {
    return 'zostáva $amount';
  }

  @override
  String watchLiveOf(int segment, int segments) {
    return '$segment z $segments';
  }

  @override
  String get watchLivePaused => 'Pozastavené';

  @override
  String get watchLiveEstimate => 'odhad';

  @override
  String get cardioStatsZones => 'Čas v tepových zónach';

  @override
  String cardioStatsOnTarget(int percent) {
    return '$percent % plánovaného času v zóne splnené';
  }

  @override
  String get heartRateSourceTitle => 'Zdroj tepu';

  @override
  String get heartRateSourceAutomatic => 'Automaticky';

  @override
  String get heartRateSourceWatch => 'Apple Watch';

  @override
  String get heartRateSourceStrap => 'Pás s Bluetooth';

  @override
  String get heartRateSourceNone => 'Žiadny';

  @override
  String heartRateUsingStrap(String strap) {
    return 'Používa sa $strap; Apple Watch, keď pás nemáš';
  }

  @override
  String get heartRateUsingWatch =>
      'Používajú sa Apple Watch; pás spárovaný tu má prednosť';

  @override
  String get heartRateUsingWatchOnly => 'Len Apple Watch, aj keď máš pás';

  @override
  String heartRateUsingStrapOnly(String strap) {
    return 'Len $strap; bez pásu žiadny tep';
  }

  @override
  String get heartRateNoStrap => 'Spáruj pás nižšie';

  @override
  String get heartRateUsingNone => 'Počas tréningu bez tepu';

  @override
  String get strapTitle => 'Pás s Bluetooth';

  @override
  String get strapForget => 'Zabudnúť';

  @override
  String get strapFind => 'Nájsť pás';

  @override
  String get strapFindHint =>
      'Polar, Garmin, Wahoo alebo akýkoľvek štandardný hrudný pás';

  @override
  String get strapConnected => 'Pripojené';

  @override
  String get strapConnecting => 'Pripája sa…';

  @override
  String get strapDisconnected => 'Nepripojené';

  @override
  String get strapNotUsed => 'Nepoužíva sa';

  @override
  String get strapScanFailed =>
      'Bluetooth je vypnutý alebo nie je pre Sore Today povolený';

  @override
  String get strapSearching => 'Hľadá sa… nasaď si pás, aby sa zobudil';

  @override
  String get strapTapToPair => 'Ťuknutím pás spáruješ';

  @override
  String strapSignal(int bars) {
    return 'Signál $bars/4';
  }

  @override
  String get watchConflictTitle => 'Tréning z Apple Watch';

  @override
  String watchConflictBody(String name) {
    return 'Hodinky začali $name, kým bol v telefóne otvorený iný tréning. Nechať oba tréningy, alebo vložiť série z hodiniek do toho, ktorý je otvorený tu?';
  }

  @override
  String get watchConflictKeepBoth => 'Nechať oba';

  @override
  String get watchConflictMerge => 'Zlúčiť';

  @override
  String get cardioChooseActivity => 'Vybrať aktivitu';

  @override
  String get cardioChooseActivityLine =>
      'Akákoľvek aktivita, s cieľom alebo len tak';

  @override
  String cardioGroupAtGym(String gym) {
    return 'V $gym';
  }

  @override
  String get cardioGroupMachines => 'Stroje';

  @override
  String get cardioGroupNoEquipment => 'Bez vybavenia';

  @override
  String get cardioGroupElsewhere => 'Nie v tomto gyme';

  @override
  String get cardioGroupSkipped => 'Mimo tvojich aktivít';

  @override
  String get cardioGroupElsewhereLine =>
      'Ponúkajú sa aj tak, keď trénuješ inde';

  @override
  String get cardioGoalTitle => 'Cieľ';

  @override
  String get cardioGoalNone => 'Bez cieľa';

  @override
  String get cardioGoalTime => 'Čas';

  @override
  String get cardioGoalDistance => 'Vzdialenosť';

  @override
  String get cardioGoalNoneLine => 'Beží, kým to neukončíš.';

  @override
  String get cardioGoalCustom => 'Vlastné';

  @override
  String get cardioGoalMinutesField => 'Minúty';

  @override
  String cardioGoalDistanceField(String unit) {
    return 'Vzdialenosť ($unit)';
  }

  @override
  String get cardioGoalInvalid => 'Zadaj číslo väčšie ako nula.';

  @override
  String get cardioGoalStart => 'Začať';

  @override
  String get cardioGoalUnmeasuredLine =>
      'Vzdialenosť tu nič nemeria: skonči, keď ju ukáže stroj.';

  @override
  String cardioFreeName(String activity, String goal) {
    return '$activity · $goal';
  }

  @override
  String cardioGoalOf(String goal) {
    return 'Cieľ $goal';
  }

  @override
  String get cardioGoalOpenLive => 'Bez cieľa: skonči, kedy chceš';

  @override
  String get cardioGoalReached => 'Cieľ splnený. Pokračuj alebo dokonči.';

  @override
  String get cardioGoalElapsed => 'Uplynulo';

  @override
  String get cardioTimerFinish => 'Dokončiť';

  @override
  String get cardioGoalDone => 'Kardio hotové. Dokonči tréning a uloží sa.';

  @override
  String get cardioSuggestedToday => 'Navrhnuté na dnes';

  @override
  String get cardioActivitiesTitle => 'Začať aktivitu';

  @override
  String get cardioActivitiesLine =>
      'Len choď, daj si cieľ alebo sa nechaj viesť appkou.';

  @override
  String get cardioMoreActivities => 'Viac aktivít';

  @override
  String get cardioFewerActivities => 'Menej aktivít';

  @override
  String get cardioWayJustGo => 'Len tak';

  @override
  String get cardioWayGoal => 'Dať si cieľ';

  @override
  String get cardioWayGuided => 'Zostaviť';

  @override
  String get cardioJustGoLine =>
      'Začne hneď. Appka meria len čas, vzdialenosť a tep.';

  @override
  String get cardioJustGoLineNoDistance =>
      'Začne hneď. Appka meria len čas a tep.';

  @override
  String get cardioGoalWayLine =>
      'Ukazuje, čo zostáva. Netreba držať tempo ani zónu.';

  @override
  String get cardioGuidedShorter => 'Kratšie';

  @override
  String get cardioGuidedLonger => 'Dlhšie';

  @override
  String get cardioIntentFatBurn => 'Spaľovanie tuku';

  @override
  String get cardioIntentEndurance => 'Vytrvalosť';

  @override
  String get cardioIntentTempo => 'Tempo';

  @override
  String get cardioIntentIntervals => 'Intervaly';

  @override
  String cardioRangeBpm(int low, int high) {
    return '$low–$high úderov/min';
  }

  @override
  String cardioRangeUpTo(int high) {
    return 'Do $high úderov/min';
  }

  @override
  String cardioRangeFrom(int low) {
    return 'Od $low úderov/min';
  }

  @override
  String get cardioTalkFull => 'Dá sa rozprávať v celých vetách';

  @override
  String get cardioTalkShort => 'Dá sa rozprávať v krátkych vetách';

  @override
  String get cardioTalkFew => 'Len pár slov naraz';

  @override
  String get cardioTalkNone => 'Na rozprávanie príliš ťažké';

  @override
  String get cardioRangeWordsNote =>
      'Bez zdroja tepu alebo tvojich zón sa každý rozsah opíše podľa pocitu.';

  @override
  String cardioGuidedName(String intent, int minutes) {
    return '$intent · $minutes min';
  }

  @override
  String get builderStartFrom => 'Začať od';

  @override
  String get builderTemplateCustom => 'Vlastné';

  @override
  String get builderBlocks => 'Bloky';

  @override
  String builderTotal(String time) {
    return 'Celkom $time';
  }

  @override
  String get builderAddBlock => 'Pridať blok';

  @override
  String get builderIntervalSet => 'Intervalový blok';

  @override
  String builderIntervalTitle(int rounds, String work, String rest) {
    return '$rounds × $work / $rest';
  }

  @override
  String get builderWork => 'Záťaž';

  @override
  String get builderRest => 'Pauza';

  @override
  String get builderRounds => 'Kolá';

  @override
  String get builderFewerRounds => 'Menej kôl';

  @override
  String get builderMoreRounds => 'Viac kôl';

  @override
  String get builderRestAfterLast => 'Pauza po poslednom kole';

  @override
  String get builderByTime => 'Čas';

  @override
  String get builderByDistance => 'Vzdialenosť';

  @override
  String get builderTarget => 'Cieľ';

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
  String get builderRemoveBlock => 'Odstrániť blok';

  @override
  String builderBlockRemoved(String block) {
    return '$block: odstránené';
  }

  @override
  String get builderReorder => 'Potiahnutím zmeníš poradie';

  @override
  String get builderEmpty => 'Pridaj blok a zostav si kardio.';

  @override
  String get builderSaveRoutine => 'Uložiť ako rutinu';

  @override
  String builderRoutineSaved(String name) {
    return '$name: uložené do rutín';
  }

  @override
  String get builderEditSession => 'Upraviť kardio';

  @override
  String get builderEditTitle => 'Kardio';

  @override
  String get builderReadinessLow =>
      'Pripravenosť je dnes nízka: vybrané je Spaľovanie tuku a kratšie kardio. Ktorúkoľvek šablónu môžeš použiť aj tak.';

  @override
  String get cardioTargetLabel => 'Drž sa v';

  @override
  String get cardioTargetIn => 'V rozsahu';

  @override
  String get cardioTargetBelow => 'Pod rozsahom: pridaj';

  @override
  String get cardioTargetAbove => 'Nad rozsahom: zvoľni';

  @override
  String get cardioTargetNoHeart => 'Zatiaľ bez tepu';

  @override
  String cardioSegmentLeft(String time) {
    return 'zostáva $time';
  }

  @override
  String get cardioStrokeNotSet => 'Nenastavené';

  @override
  String get cardioStrokeTitle => 'Štýl';

  @override
  String get cardioStatsActivity => 'Aktivita';

  @override
  String summaryInRange(String intent, int inRange, int total) {
    return '$intent: $inRange z $total min v rozsahu';
  }

  @override
  String get pgGoalEyebrow => 'Tvoj cieľ';

  @override
  String get pgGoalNone => 'Vyber si cieľ';

  @override
  String get pgGoalNoneHint => 'Pokrok ukáže najprv to, čo je preň dôležité.';

  @override
  String get pgGoalHintBuildMuscle =>
      'Najprv svaly, ktoré rastú, a tie, ktoré stoja.';

  @override
  String get pgGoalHintGetStronger => 'Najprv tvoje hlavné cviky a ich vývoj.';

  @override
  String get pgGoalHintLoseFat => 'Najprv telesná váha a udržaná sila.';

  @override
  String get pgGoalHintGeneralFitness => 'Najprv pravidelnosť a kardio.';

  @override
  String get pgGoalChange => 'Zmeniť';

  @override
  String get pgGoalPick => 'Vybrať';

  @override
  String get pvOverview => 'Prehľad';

  @override
  String get pvHistory => 'História';

  @override
  String get pvFirstTitle => 'Tu sa ukáže tvoj pokrok';

  @override
  String get pvFirstBody =>
      'Po pár tréningoch uvidíš, ktoré svaly rastú, ako sa hýbu tvoje kľúčové cviky a týždenné série.';

  @override
  String get pvFirstAction => 'Začni prvý tréning';

  @override
  String get pvNotEnough => 'Zatiaľ málo dát';

  @override
  String get pvNotEnoughMuscle =>
      'Sval sa ukáže, keď sa jeho cviky robili v oboch posledných 4-týždňových úsekoch.';

  @override
  String get pvNotEnoughStrength =>
      'Kľúčové cviky sa ukážu, keď sa každý robil niekoľkokrát v oboch posledných 4-týždňových úsekoch.';

  @override
  String get pvNotEnoughWeight =>
      'Odváž sa počas dvoch týždňov niekoľkokrát a uvidíš, kam tvoja váha smeruje.';

  @override
  String get pvNotEnoughTraining =>
      'Trénuj ešte pár týždňov a porovnáš ich s predošlými.';

  @override
  String get pvNothingRecent => '4 týždne bez tréningu';

  @override
  String get pvNothingRecentBody =>
      'Začni nejaký a čísla budú pokračovať odtiaľto.';

  @override
  String get pvMuscleGrowing => 'Rastieš';

  @override
  String pvMuscleGrowingBody(int up, int assessed) {
    return 'Viac váhy alebo opakovaní, svaly: $up z $assessed.';
  }

  @override
  String get pvMuscleHolding => 'Držíš si úroveň';

  @override
  String pvMuscleHoldingBody(int up, int assessed) {
    return 'Svaly, ktoré sa zlepšili: $up z $assessed; väčšina si čísla udržala.';
  }

  @override
  String get pvMuscleSlipping => 'Niektoré svaly klesli';

  @override
  String pvMuscleSlippingBody(int down, int assessed) {
    return 'Svaly, ktoré klesli: $down z $assessed. V časti Sila uvidíš ktoré a prečo.';
  }

  @override
  String get pvStrengthUp => 'Silnieš';

  @override
  String pvStrengthUpBody(String change) {
    return 'Kľúčové cviky stúpli o $change oproti predošlým 4 týždňom.';
  }

  @override
  String get pvStrengthHolding => 'Sila sa drží';

  @override
  String pvStrengthHoldingBody(String change) {
    return 'Kľúčové cviky sa pohli o $change, čo je bežný denný výkyv.';
  }

  @override
  String get pvStrengthDown => 'Tvoje cviky klesli';

  @override
  String pvStrengthDownBody(String change) {
    return 'Zmena kľúčových cvikov oproti predošlým 4 týždňom: $change.';
  }

  @override
  String get pvLosingKept => 'Chudneš a sila zostáva';

  @override
  String pvLosingKeptBody(String rate) {
    return '$rate za týždeň a kľúčové cviky držia.';
  }

  @override
  String get pvLosingSlipping => 'Chudneš, ale cviky klesajú';

  @override
  String pvLosingSlippingBody(String rate) {
    return '$rate za týždeň, ale kľúčové cviky klesli.';
  }

  @override
  String get pvLosing => 'Chudneš';

  @override
  String pvLosingBody(String rate) {
    return '$rate za týždeň. Kľúčové cviky sa tu ukážu, keď ich bude niekoľko.';
  }

  @override
  String get pvWeightHolding => 'Váha sa drží';

  @override
  String get pvWeightGoingUp => 'Váha stúpa';

  @override
  String pvWeightRateBody(String rate) {
    return '$rate za týždeň počas posledných 4 týždňov.';
  }

  @override
  String get pvTrainingMore => 'Trénuješ častejšie';

  @override
  String get pvTrainingSteady => 'Trénuješ pravidelne';

  @override
  String get pvTrainingLess => 'Trénuješ menej často';

  @override
  String get pvTrainingBody =>
      'Tréningové dni posledných 4 týždňov oproti 4 predošlým.';

  @override
  String pvFigWorkouts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'tréningov',
      many: 'tréningov',
      few: 'tréningy',
      one: 'tréning',
    );
    return '$_temp0';
  }

  @override
  String get pvFigHardSets => 'ťažkých sérií';

  @override
  String pvFigRecords(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'rekordov',
      many: 'rekordov',
      few: 'rekordy',
      one: 'rekord',
    );
    return '$_temp0';
  }

  @override
  String get pvFigBodyWeight => 'telesná váha';

  @override
  String get pvFigPerWeek => 'za týždeň';

  @override
  String get pvWeeklyTitle => 'Tréningové dni v týždni';

  @override
  String get pvWeeklySub => 'Posledných 8 týždňov';

  @override
  String pvWeeklyStreak(int count) {
    return 'Posledných 8 týždňov · týždne v rade: $count';
  }

  @override
  String get pvStrength => 'Posilňovanie';

  @override
  String pvMusclesUp(int up, int assessed) {
    return 'Zlepšené svaly: $up z $assessed';
  }

  @override
  String pvBestGain(String muscle, String change) {
    return 'Najväčší posun: $muscle $change';
  }

  @override
  String pvMuscleWentDown(String muscle, String change) {
    return 'Pokles, $muscle: $change.';
  }

  @override
  String get pvStrengthWindow => 'Posledné 4 týždne oproti 4 predošlým';

  @override
  String get pvBody => 'Telo';

  @override
  String get pvNoWeighIns => 'Zatiaľ žiadne váženia';

  @override
  String get pvNoWeighInsSub => 'Zapíš si váhu a uvidíš jej trend';

  @override
  String get pvLogWeight => 'Zapísať váhu';

  @override
  String pvRateAWeek(String rate) {
    return '$rate za týždeň';
  }

  @override
  String get pvRateUnknown => 'Trend sa ukáže po pár ďalších váženiach';

  @override
  String get pvCardio => 'Kardio';

  @override
  String pvCardioMinutes(int minutes) {
    return '$minutes min tento týždeň';
  }

  @override
  String get pvCardioNone => 'Tento týždeň žiadne kardio';

  @override
  String get pvCardioSub => 'Minúty za týždeň, posledných 8 týždňov';

  @override
  String get pvMore => 'Viac';

  @override
  String get pvRecovery => 'Regenerácia';

  @override
  String get pvRecoverySub => 'Ako je ktorý sval oddýchnutý';

  @override
  String get pvRecords => 'Rekordy';

  @override
  String pvRecordsSub(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count za posledné 4 týždne',
      many: '$count za posledné 4 týždne',
      few: '$count za posledné 4 týždne',
      one: '1 za posledné 4 týždne',
      zero: 'Za posledné 4 týždne žiadny',
    );
    return '$_temp0';
  }

  @override
  String get pvRecordsEmpty =>
      'Zatiaľ žiadne rekordy. Ukážu sa tu, keď séria prekoná tvoje maximum.';

  @override
  String get recSearchHint => 'Hľadať cviky';

  @override
  String get recLifts => 'Cviky';

  @override
  String get recCardio => 'Kardio';

  @override
  String recNoMatch(String query) {
    return 'Pre „$query“ sa nenašli žiadne rekordy.';
  }

  @override
  String get pvExercises => 'Cviky';

  @override
  String get pvExercisesSub => 'Každý cvik a jeho história';

  @override
  String get pvRange4w => '4 týždne';

  @override
  String get pvRange3m => '3 mesiace';

  @override
  String get pvRange1y => '1 rok';

  @override
  String pvRangeWindow(String range) {
    return '$range oproti predošlému obdobiu ($range)';
  }

  @override
  String pvLiftsSubRange(String window) {
    return 'Odhad 1RM, maximum za obdobie: $window';
  }

  @override
  String get pgWindow => 'Posledné 4 týždne oproti 4 predošlým';

  @override
  String get pgLastFourWeeks => 'Posledné 4 týždne';

  @override
  String get pgMuscleTitle => 'Pokrok svalov';

  @override
  String get pgMuscleEmpty =>
      'Trénuj pár týždňov rovnaké cviky a uvidíš, ktoré svaly napredujú a ktoré stoja.';

  @override
  String get pgMuscleGroupAttention => 'Chce pozornosť';

  @override
  String get pgMuscleGroupProgressing => 'Napreduje';

  @override
  String get pgMuscleGroupHolding => 'Drží sa';

  @override
  String get pgMuscleGroupNoData => 'Zatiaľ málo dát';

  @override
  String get pgStatusProgressing => 'Napreduje';

  @override
  String get pgStatusHolding => 'Drží sa';

  @override
  String get pgStatusStagnating => 'Stagnuje';

  @override
  String get pgStatusDeclining => 'Klesá';

  @override
  String get pgStatusNoData => 'Málo dát';

  @override
  String pgReasonLift(String exercise, String before, String after) {
    return '$exercise: $before → $after';
  }

  @override
  String pgReasonStagnating(String sets) {
    return 'Rovnaké čísla, série za týždeň: $sets';
  }

  @override
  String pgReasonLessWork(String before, String after) {
    return 'Sila sa drží pri menšom počte sérií ($before → $after za týždeň)';
  }

  @override
  String pgReasonMixed(String up, String down) {
    return 'hore: $up, dole: $down';
  }

  @override
  String get pgReasonNotRecently => 'Netrénované posledné 4 týždne';

  @override
  String get pgReasonTooFew =>
      'Príliš málo tréningov s rovnakým cvikom na porovnanie';

  @override
  String get pgReasonNoLoads => 'Žiadne zapísané váhy na porovnanie';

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
      'Najlepšia séria každého cviku, skôr → teraz';

  @override
  String pgMuscleSheetSets(String before, String after) {
    return 'Série za týždeň: $before → $after';
  }

  @override
  String get pgMuscleSheetNote =>
      'Porovnáva sa podľa odhadu 1RM; opakovania v rezerve sa rátajú tam, kde sú zapísané pri každej sérii. Rozcvičky, deload a úvodné týždne a cviky robené len v jednom z oboch období sa vynechávajú.';

  @override
  String get pgVolumeTitle => 'Týždenné série na sval';

  @override
  String get pgVolumeSub =>
      'Posledné 4 týždne · tieňované: 10 – 20 sérií, na ktoré veľa ľudí mieri';

  @override
  String get pgVolumeEmpty => 'Za posledné 4 týždne zatiaľ žiadne série.';

  @override
  String get pgLiftsTitle => 'Kľúčové cviky';

  @override
  String get pgLiftsSub =>
      'Odhad 1RM, maximum posledných 4 týždňov oproti 4 predošlým';

  @override
  String get pgLiftsEmpty =>
      'Rob pár týždňov rovnaké cviky a uvidíš, ako sa hýbu.';

  @override
  String get pgKeptTitle => 'Posilňovanie';

  @override
  String pgKeptYes(String change) {
    return 'Kľúčové cviky držia ($change)';
  }

  @override
  String pgKeptNo(String change) {
    return 'Kľúčové cviky klesli ($change)';
  }

  @override
  String get pgKeptEmpty =>
      'Zapisuj pár týždňov rovnaké cviky a uvidíš, či sila drží.';

  @override
  String get pgWeightTitle => 'Trend telesnej váhy';

  @override
  String pgWeightRate(String amount) {
    return '$amount za týždeň';
  }

  @override
  String pgWeightBasis(int count, int days) {
    return 'Váženia: $count, dni: $days';
  }

  @override
  String pgWeightGoalWeeks(String goal, String left, int weeks) {
    return 'Cieľ $goal · zostáva $left · týmto tempom asi $weeks týž.';
  }

  @override
  String pgWeightGoalAway(String goal, String left) {
    return 'Cieľ $goal · zostáva $left · vzďaľuješ sa od neho';
  }

  @override
  String get pgWeightGoalNone =>
      'Nastav si cieľovú váhu a uvidíš, ako ďaleko si od nej.';

  @override
  String get pgWeightEmpty => 'Odváž sa aspoň 3-krát za 10 dní a uvidíš tempo.';

  @override
  String get pgFatTitle => 'Telesný tuk';

  @override
  String pgFatValue(String percent) {
    return '$percent %';
  }

  @override
  String pgFatChange(String change, String day) {
    return '$change bodu od $day';
  }

  @override
  String get pgFatOne => 'Zatiaľ jedno meranie';

  @override
  String get pgLastThreeMonths => 'Posledné 3 mesiace';

  @override
  String pgWeightNoneRecent(String weight, String day) {
    return 'Za posledné 4 týždne žiadne váženie. Posledné: $weight, $day.';
  }

  @override
  String get pgFatOneRecent => 'Za posledné 3 mesiace jedna hodnota';

  @override
  String pgFatNoneRecent(String day) {
    return 'Posledné $day; za posledné 3 mesiace žiadne';
  }

  @override
  String get pgFatEmpty =>
      'Pridaj meranie telesného tuku alebo ho nechaj prísť z Apple Health a sleduj ho tu.';

  @override
  String get cardioLiveHeartRate => 'Tep';

  @override
  String get cardioLiveBpm => 'ÚDERY/MIN';

  @override
  String get cardioLiveTimeInZone => 'Čas v zóne';

  @override
  String get cardioLiveAverage => 'Priemerný tep';

  @override
  String get cardioLiveElapsed => 'Uplynulo';

  @override
  String get cardioLiveFinish => 'Dokončiť';

  @override
  String get cardioLiveOpen => 'Zobrazenie naživo';

  @override
  String get cardioLiveMore => 'Vzdialenosť, tempo a úseky';

  @override
  String get cardioLiveNoHeart => 'Čaká sa na tep';

  @override
  String cardioLiveSource(String source) {
    return 'Tep zo zdroja $source';
  }

  @override
  String get cardioLiveZonesAssumed =>
      'Zóny podľa odhadu maximálneho tepu. Vlastné si nastavíš v Nastaveniach.';

  @override
  String get cardioLiveDistance => 'Vzdialenosť';

  @override
  String get cardioLivePace => 'Tempo';

  @override
  String get cardioLiveSegment => 'Úsek';

  @override
  String get cardioLiveTarget => 'Cieľ';

  @override
  String get cardioLiveNotStarted => 'Začni kardio a uvidíš ho naživo.';

  @override
  String cardioLiveZoneRange(int low, int high) {
    return '$low–$high úderov/min';
  }

  @override
  String get wpTitle => 'Tvoj týždeň';

  @override
  String get wpOpen => 'Pozrieť si týždeň';

  @override
  String get wpWelcomeTitle => 'Jeden plán na celý týždeň';

  @override
  String get wpWelcomeBody =>
      'Posilňovanie, kardio a dni voľna rozložené tak, aby sa ťažké tréningy nezrazili a každý sval mal čas na regeneráciu.';

  @override
  String get wpWelcomeStrength =>
      'Posilňovanie z programu, tvojich rutín alebo Smart tréningov';

  @override
  String get wpWelcomeCardio =>
      'Kardio podľa tvojho cieľa, väčšinou ľahká zóna 2';

  @override
  String get wpWelcomeRest => 'Dni voľna tam, kde ich telo potrebuje';

  @override
  String get wpWelcomeStart => 'Naplánovať môj týždeň';

  @override
  String get wpSetupTitle => 'Nastav si týždeň';

  @override
  String get wpSetupGoal => 'Na čo trénuješ?';

  @override
  String get wpSetupDays => 'Dni posilňovania v týždni';

  @override
  String get wpSetupRest => 'Nechať aspoň jeden deň voľna';

  @override
  String get wpSetupRestHint => 'Vypni to, len ak chceš trénovať každý deň.';

  @override
  String get wpSetupDone => 'Ukázať môj týždeň';

  @override
  String get wpProposalNote =>
      'Toto je plán na zvyšok týždňa. Pozri si ho a potom ho použi. Každý deň môžeš neskôr zmeniť.';

  @override
  String get wpAccept => 'Použiť tento plán';

  @override
  String get wpRegenerate => 'Naplánovať zvyšok znova';

  @override
  String get wpRegenerated => 'Zvyšok týždňa je naplánovaný znova';

  @override
  String get wpSettings => 'Nastavenia plánovača';

  @override
  String get wpRestDay => 'Deň voľna';

  @override
  String wpSmartTitle(String focus) {
    return 'Smart tréning · $focus';
  }

  @override
  String get wpSmartAny => 'Smart tréning';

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
  String get wpStatusMissed => 'Vynechané';

  @override
  String get wpTotalsTitle => 'Tento týždeň';

  @override
  String get wpTotalsSessions => 'Tréningy';

  @override
  String get wpTotalsSets => 'Silové série';

  @override
  String get wpTotalsCardio => 'Kardio';

  @override
  String get wpTotalsZones => 'Čas v zónach';

  @override
  String wpSetsDone(int sets) {
    return 'hotovo $sets';
  }

  @override
  String wpMinutesOf(int done, int planned) {
    return '$done z $planned min';
  }

  @override
  String wpZone2Planned(int minutes) {
    return 'V pláne $minutes min v zóne 2';
  }

  @override
  String wpZonesDone(int z1, int z2, int z3, int z4, int z5) {
    return 'Z1 $z1 · Z2 $z2 · Z3 $z3 · Z4 $z4 · Z5 $z5 min';
  }

  @override
  String get wpStart => 'Začať';

  @override
  String get wpMove => 'Presunúť na iný deň';

  @override
  String get wpSwap => 'Vymeniť s iným dňom';

  @override
  String get wpRemove => 'Odstrániť z plánu';

  @override
  String get wpAddStrength => 'Pridať posilňovanie';

  @override
  String get wpAddCardio => 'Pridať ľahké kardio';

  @override
  String get wpMoveTitle => 'Presunúť na';

  @override
  String get wpSwapTitle => 'Vymeniť s';

  @override
  String get wpRemoved => 'Odstránené z plánu';

  @override
  String get wpNothing => 'Nič v pláne';

  @override
  String wpDidThis(String what) {
    return 'Odtrénované: $what';
  }

  @override
  String get wpDidLifting => 'posilňovanie';

  @override
  String wpDidCardio(int minutes) {
    return '$minutes min kardia';
  }

  @override
  String get wpTodayTitle => 'Plán na dnes';

  @override
  String get wpTodayRest => 'Dnes je deň voľna. Regenerácia patrí k tréningu.';

  @override
  String get wpInviteTitle => 'Naplánuj si celý týždeň';

  @override
  String get wpInviteBody =>
      'Sila, kardio a oddych v jednom pohľade, podľa tvojho cieľa.';

  @override
  String get wpEasyWeek => 'Ľahký týždeň programu';

  @override
  String get wpReasonProgramSchedule => 'Tvoj program v tento deň trénuje.';

  @override
  String get wpReasonProgramNext =>
      'Ďalší deň programu, s odstupom od posledného.';

  @override
  String get wpReasonRoutinePlan =>
      'Tvoj plán týždňa má v tento deň túto rutinu.';

  @override
  String get wpReasonSplitRotation =>
      'Ďalší deň tvojho splitu, ďalej od rovnakých svalov.';

  @override
  String get wpReasonEasyWeek => 'Ľahký týždeň programu: choď zľahka.';

  @override
  String get wpReasonZone2Base =>
      'Ľahká zóna 2 buduje základ, ktorý tvoj cieľ potrebuje.';

  @override
  String get wpReasonZone2Support =>
      'Krátke a ľahké: pomáha regenerácii a neuberá z posilňovania.';

  @override
  String get wpReasonHardSession => 'Tvoje ťažké kardio, ďalej od dní nôh.';

  @override
  String get wpReasonLongSession =>
      'Dlhé ľahké kardio týždňa, v deň bez posilňovania.';

  @override
  String get wpReasonRestAfterHard => 'Oddych po ťažkom dni.';

  @override
  String get wpReasonRestBeforeHard => 'Oddych, aby zajtrajšok išiel naplno.';

  @override
  String get wpReasonRestDay => 'Oddych: regenerácia patrí k tréningu.';

  @override
  String get wpReasonAdded => 'Pridané tebou.';

  @override
  String get tsTodayEyebrow => 'Dnes';

  @override
  String get tsDoneTitle => 'Na dnes hotovo';

  @override
  String get tsInProgressTitle => 'Prebieha tréning';

  @override
  String get tsPartlyTitle => 'Časť dneška je hotová';

  @override
  String get tsPlannedTitle => 'V pláne na dnes';

  @override
  String get tsRestTitle => 'Dnes je deň voľna';

  @override
  String get tsRestBody => 'Regenerácia patrí k tréningu.';

  @override
  String get tsNothingTitle => 'Dnes nič v pláne';

  @override
  String get tsNothingBody => 'Zatrénuj si, ak máš chuť, alebo si daj voľno.';

  @override
  String get tsStillPlanned => 'Dnes ešte v pláne';

  @override
  String tsMinutes(String title, int minutes) {
    return '$title · $minutes min';
  }

  @override
  String get tsSummary => 'Zhrnutie';

  @override
  String get tsContinue => 'Pokračovať';

  @override
  String get tsStart => 'Začať';

  @override
  String tsMissedYesterday(String what) {
    return 'Včera vynechané: $what';
  }

  @override
  String get tsUpNext => 'Na rade';

  @override
  String tsUpNextWhen(String when) {
    return 'Na rade · $when';
  }

  @override
  String tsTomorrow(String weekday) {
    return 'Zajtra · $weekday';
  }

  @override
  String tsInDays(String weekday, int days) {
    return '$weekday · o $days d';
  }

  @override
  String get tsInSequence => 'Ďalej v programe';

  @override
  String tsRestFirst(String when) {
    return '$when: deň voľna';
  }

  @override
  String get tsNotToday => 'Nie je na dnes. Ak chceš, môžeš začať skôr.';

  @override
  String get tsStartEarly => 'Začať skôr';

  @override
  String get tsKindStrength => 'Silový';

  @override
  String get tsKindCardio => 'Kardio';

  @override
  String get tsKindRest => 'Oddych';

  @override
  String tsSpot(String unit, int week, int day, String name) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'Cyklus',
      'other': 'Týždeň',
    });
    return '$_temp0 $week · Deň $day · $name';
  }

  @override
  String tsSpotNoWeek(int day, String name) {
    return 'Deň $day · $name';
  }

  @override
  String tsSpotNoName(String unit, int week, int day) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'Cyklus',
      'other': 'Týždeň',
    });
    return '$_temp0 $week · Deň $day';
  }

  @override
  String tsSpotDayOnly(int day) {
    return 'Deň $day';
  }

  @override
  String get tsWorkout => 'Tréning';

  @override
  String get wpReasonYourPlan =>
      'Tvoj plán. Zvyšok týždňa sa plánuje okolo neho.';

  @override
  String get wpStatusSkipped => 'Preskočené';

  @override
  String get paAdd => 'Naplánovať aktivitu';

  @override
  String get paEditTitle => 'Upraviť plán';

  @override
  String get paWhat => 'Čo';

  @override
  String get paWhen => 'Kedy';

  @override
  String get paToday => 'Dnes';

  @override
  String get paTomorrow => 'Zajtra';

  @override
  String get paMore => 'Viac aktivít';

  @override
  String get paMoreTitle => 'Viac aktivít';

  @override
  String get paMoreCardio => 'Kardio';

  @override
  String get paMoreOther => 'Iné';

  @override
  String get paWhenTitle => 'Vyber deň';

  @override
  String get paChange => 'Zmeniť';

  @override
  String paDayRelative(String relative, String day) {
    return '$relative · $day';
  }

  @override
  String get paDistance => 'Vzdialenosť (km)';

  @override
  String get paDuration => 'Trvanie (min)';

  @override
  String paByItsBlocks(int minutes) {
    return '$minutes min podľa blokov';
  }

  @override
  String get paRemoveBlocks => 'Odstrániť bloky';

  @override
  String get paHowHard => 'Ako ťažko';

  @override
  String get paEasy => 'Zľahka';

  @override
  String get paModerate => 'Stredne';

  @override
  String get paHard => 'Ťažké';

  @override
  String get paName => 'Názov (nepovinný)';

  @override
  String get paSave => 'Uložiť';

  @override
  String get paRemove => 'Odstrániť';

  @override
  String get paTypeRun => 'Beh';

  @override
  String get paTypeRide => 'Bicykel';

  @override
  String get paTypeSwim => 'Plávanie';

  @override
  String get paTypeHike => 'Turistika';

  @override
  String get paTypeSport => 'Šport';

  @override
  String get paTypeStrength => 'Silový tréning';

  @override
  String get paTypeHardDay => 'Iný ťažký deň';

  @override
  String get paTypeRest => 'Deň voľna';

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
  String get paSkip => 'Preskočiť';

  @override
  String get paEdit => 'Upraviť';

  @override
  String get paNotYet => 'Zatiaľ nie';

  @override
  String paLine(String effort, int minutes) {
    return '$effort · $minutes min';
  }

  @override
  String wpForecast(String legs, String upper) {
    return 'Nohy $legs · Horná časť $upper';
  }

  @override
  String get wpBandFresh => 'oddýchnuté';

  @override
  String get wpBandRecovering => 'regeneruje sa';

  @override
  String get wpBandTired => 'unavené';

  @override
  String get ppTitle => 'Návrh pre tvoj program';

  @override
  String ppSwap(
    String day,
    String title,
    String otherDay,
    String otherTitle,
    String what,
  ) {
    return 'Vymeniť $day $title a $otherDay $otherTitle: 48 hodín pred aktivitou ($what) zostane voľných.';
  }

  @override
  String ppMove(String day, String title, String otherDay, String what) {
    return 'Presunúť $day $title na $otherDay: 48 hodín pred aktivitou ($what) zostane voľných.';
  }

  @override
  String ppMilderLegs(String day, String title, String what, String when) {
    return 'Ľahší $day $title: o sériu menej pri každom cviku na nohy a každá o opakovanie ďalej od zlyhania. Čaká ťa $what $when.';
  }

  @override
  String ppMilderUpper(String day, String title, String what, String when) {
    return 'Ľahší $day $title: o sériu menej pri každom cviku na chrbát a ramená a každá o opakovanie ďalej od zlyhania. Čaká ťa $what $when.';
  }

  @override
  String ppTaper(
    String day,
    String title,
    int percent,
    String what,
    String when,
  ) {
    return 'Ľahší $day $title pred pretekmi: o $percent % menej sérií, rovnaké váhy. Čaká ťa $what $when.';
  }

  @override
  String get ppWhenToday => 'dnes';

  @override
  String get ppWhenTomorrow => 'zajtra';

  @override
  String ppWhenOn(String weekday) {
    return '$weekday';
  }

  @override
  String ppWhenIn(int days) {
    return 'o $days d';
  }

  @override
  String get ppAccept => 'Prijať';

  @override
  String get ppDecline => 'Nie, vďaka';

  @override
  String get ppAccepted => 'Návrh použitý. Program si drží vlastný rozvrh.';

  @override
  String get noticeUndo => 'Vrátiť';

  @override
  String get noticeDismiss => 'Zavrieť';

  @override
  String smTaper(String what, String when) {
    return 'Menej sérií pred pretekmi: $what $when';
  }

  @override
  String get paMatters => 'Záleží ti na tom?';

  @override
  String get paImportanceRoutine => 'Bežná';

  @override
  String get paImportanceKey => 'Dôležité';

  @override
  String get paImportanceRace => 'Preteky';

  @override
  String get paImportanceRoutineHint =>
      'Súčasť tvojho týždňa: plán sa okolo nej len mierne upraví.';

  @override
  String get paImportanceKeyHint =>
      '48 hodín predtým zostane bez ťažkej práce pre svaly, ktoré zaťaží.';

  @override
  String get paImportanceRaceHint =>
      'Ako dôležité a posilňovanie bude dva týždne predtým ľahšie.';

  @override
  String paRepeat(String weekday) {
    return 'Každý týždeň: $weekday';
  }

  @override
  String paChangeSeries(String weekday) {
    return 'Zmeniť každý týždeň: $weekday';
  }

  @override
  String get paRemoveOnce => 'Odstrániť len tento';

  @override
  String get paRemoveSeries => 'Odstrániť tento a všetky ďalšie';

  @override
  String get paHowOften => 'Ako často';

  @override
  String get paOnce => 'Len tento deň';

  @override
  String get paThisOne => 'Len tento';

  @override
  String get paLifting => 'Tréning';

  @override
  String get paLiftingFree => 'Voľný tréning';

  @override
  String get paLiftingSmart => 'Smart tréning';

  @override
  String get paLiftingTitle => 'Ktorý tréning';

  @override
  String get paLiftingRoutines => 'Tvoje rutiny';

  @override
  String get wpPlanDay => 'Naplánovať tento deň';

  @override
  String wpPlanOn(String day) {
    return 'Naplánovať: $day';
  }

  @override
  String wpDayOver(String weekday) {
    return 'Tento deň už prešiel. Naplánuj najbližší ($weekday), raz alebo každý týždeň.';
  }

  @override
  String get wpWeekThis => 'Tento týždeň';

  @override
  String get wpWeekNext => 'Budúci týždeň';

  @override
  String get wpWeekLast => 'Minulý týždeň';

  @override
  String wpWeekRange(String from, String to) {
    return '$from – $to';
  }

  @override
  String get wpWeekPrevious => 'Predchádzajúci týždeň';

  @override
  String get wpWeekFollowing => 'Ďalší týždeň';

  @override
  String get wpBackToThisWeek => 'Späť na tento týždeň';

  @override
  String get paWeekly => 'Týždenne';

  @override
  String paImportanceLine(String importance, String rest) {
    return '$importance · $rest';
  }

  @override
  String get smAheadTitle => 'Čo ťa čaká';

  @override
  String get smAheadNone => 'Na najbližšie tri dni nič v pláne.';

  @override
  String get smAheadUsed => 'Dnešný tréning s tým počíta.';

  @override
  String smReadinessHold(int score) {
    return 'Pripravenosť $score: rovnaké váhy ako minule';
  }

  @override
  String smReadinessLighter(int score) {
    return 'Pripravenosť $score: menej sérií, bez pridanej váhy';
  }

  @override
  String smReadinessLighterCardio(int score) {
    return 'Pripravenosť $score: menej sérií, bez pridanej váhy, ľahké kardio';
  }

  @override
  String get smReadinessHoldPlain => 'Rovnaké váhy ako minule';

  @override
  String get smReadinessLighterPlain => 'Menej sérií, bez pridanej váhy';

  @override
  String get smReadinessLighterCardioPlain =>
      'Menej sérií, bez pridanej váhy, ľahké kardio';

  @override
  String get smReadinessHoldWhy => 'Váhy nezmenené, tvoja voľba na dnes';

  @override
  String get smReadinessLighterWhy => 'Dnes ľahšie, tvoja voľba na dnes';

  @override
  String smWas(String value) {
    return '(predtým $value)';
  }

  @override
  String smNamesAnd(String first, String last) {
    return '$first a $last';
  }

  @override
  String smHeldNote(String names) {
    return 'Váhy: progresia chcela viac pri $names; dnes zostávajú váhy z minula.';
  }

  @override
  String smLighterLegs(String what, String when) {
    return 'Ľahšie na nohy: $what $when';
  }

  @override
  String smLighterUpper(String what, String when) {
    return 'Ľahšie na hornú časť: $what $when';
  }

  @override
  String smEasyCardio(String what, String when) {
    return 'Kardio zostáva ľahké: $what $when';
  }

  @override
  String smHarder(String when) {
    return 'Dnes o niečo viac: deň voľna $when';
  }

  @override
  String get smWhenTomorrow => 'zajtra';

  @override
  String smWhenOn(String weekday) {
    return '$weekday';
  }

  @override
  String get smPlanAsUsual => 'Plánovať ako zvyčajne';

  @override
  String get smFollowPlans => 'Zohľadniť moje plány';

  @override
  String get dtToday => 'Dnes';

  @override
  String dtNextLifting(String what, String when) {
    return 'Ďalej: $what · $when';
  }

  @override
  String get dtTrainAgain => 'Trénovať dnes znova';

  @override
  String get dtAgainTitle => 'Druhý tréning dnes';

  @override
  String get dtAgainBody =>
      'Svaly, ktoré majú dnes už odtrénované, dajú prednosť ostatným, ak ich nevyberieš.';

  @override
  String dtBackToNext(String when) {
    return 'Radšej naplánovať: $when';
  }

  @override
  String dtSessionLine(String name, int minutes) {
    return '$name · $minutes min';
  }

  @override
  String get dtInProgressBody => 'Dokonči ho, než začneš ďalší.';

  @override
  String dtDoneLine(String what) {
    return 'Dnes $what';
  }

  @override
  String dtDoneLineFrom(String what, String store) {
    return 'Dnes $what, z $store';
  }

  @override
  String dtNextCardio(String when) {
    return 'Ďalšie kardio · $when';
  }

  @override
  String get dtEasyOnly =>
      'Len ľahké možnosti: dnešný tréning bol ťažký alebo dlhý.';

  @override
  String get smWhenToday => 'dnes';

  @override
  String smNoCardioBlock(String what, String when) {
    return 'Bez kardio bloku: $what $when';
  }

  @override
  String get cardioWhyEasyAfterToday =>
      'Zľahka, po ťažkom alebo dlhom tréningu skôr dnes.';

  @override
  String get cardioWhyEasyForReadiness =>
      'Zľahka, lebo Pripravenosť je dnes nízka.';

  @override
  String get daTodayInline => 'dnes';

  @override
  String daTomorrowInline(String weekday) {
    return 'zajtra · $weekday';
  }

  @override
  String get daWhyNoLifting => 'Na dnes: dnes ešte nemáš posilňovanie.';

  @override
  String get daWhyNoCardio => 'Na dnes: dnes ešte nemáš kardio.';

  @override
  String get daWhyPlanned => 'Na dnes: je to v dnešnom pláne.';

  @override
  String get daWhyWeekNeeds =>
      'Na dnes: inak sa kardio tohto týždňa do zvyšných dní nezmestí.';

  @override
  String daWhyLifted(String when, String what) {
    return '$when: dnes už máš odtrénované $what.';
  }

  @override
  String daWhyLiftedNoCardio(String when, String what) {
    return '$when: dnes máš odtrénované $what a na dnes nie je v pláne žiadne kardio.';
  }

  @override
  String daWhyCardioDone(String when, String what) {
    return '$when: dnešné kardio už pokrýva $what.';
  }

  @override
  String daWhyCardioDoneFrom(String when, String what, String store) {
    return '$when: dnešné kardio už pokrýva $what z $store.';
  }

  @override
  String daWhyCardioCounts(String when, String what) {
    return '$when: $what sa už ráta ako dnešný tréning.';
  }

  @override
  String daWhyCardioCountsFrom(String when, String what, String store) {
    return '$when: $what z $store sa už ráta ako dnešný tréning.';
  }

  @override
  String get daWhyInProgress =>
      'Tréning prebieha. Dokonči ho, než začneš ďalší.';

  @override
  String daBasis(String parts) {
    return 'Vychádza z: $parts.';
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
  String get daPartToday => 'dnešný tréning';

  @override
  String daPartTodayHealth(String store) {
    return 'dnešný tréning (vrátane $store)';
  }

  @override
  String get daPartRecovery => 'tvoja regenerácia';

  @override
  String get daPartWeekPlan => 'tvoj plán týždňa';

  @override
  String get daPartCardioGoal => 'tvoj týždenný cieľ kardia';

  @override
  String get daChangeWeekPlan => 'Plán týždňa';

  @override
  String get daChangeProfile => 'Tréningový profil';

  @override
  String get daChangeCardio => 'Nastavenia kardia';

  @override
  String get daAddCardio => 'Pridať dnes kardio';

  @override
  String daSeeWorkout(String when) {
    return 'Pozrieť tréning ($when)';
  }

  @override
  String daSeeSession(String when) {
    return 'Pozrieť kardio ($when)';
  }

  @override
  String get daHideNext => 'Skryť';

  @override
  String get daCaptionToday => 'Na dnes';

  @override
  String get daCaptionDone => 'Dnes hotovo';

  @override
  String get daCaptionInProgress => 'Prebieha';

  @override
  String get anTitle => 'Kontrola plánu';

  @override
  String get anOpen => 'Pozrieť celú kontrolu';

  @override
  String anCountOnTarget(int count) {
    return 'v cieli: $count';
  }

  @override
  String anCountWorthALook(int count) {
    return 'stojí za pozretie: $count';
  }

  @override
  String anCountHoldingBack(int count) {
    return 'brzdí ťa: $count';
  }

  @override
  String get anAllOnTarget => 'Všetky kontroly sú v cieli.';

  @override
  String anCheckedFor(String goal, String level) {
    return 'Kontrolované pre $goal · $level';
  }

  @override
  String get anChangeProfile => 'Zmeniť cieľ';

  @override
  String get anEmpty => 'Pridaj cviky a uvidíš, ako tento plán obstojí.';

  @override
  String get anSessionNote =>
      'Toto je jeden tréning. Týždenné kontroly potrebujú celý týždeň: daj rutinu do plánu týždňa alebo programu a uvidíš ich.';

  @override
  String get anStatusOnTarget => 'V cieli';

  @override
  String get anStatusWorthALook => 'Stojí za pozretie';

  @override
  String get anStatusHoldingBack => 'Brzdí ťa';

  @override
  String get anGuideline => 'Vodidlo';

  @override
  String get anGuidelineNote =>
      'Vodidlo, nie známka: výskum na to nemá pevnú normu.';

  @override
  String anInWeeks(String weeks) {
    return 'V týždňoch $weeks';
  }

  @override
  String anInWeek(String week) {
    return 'V týždni $week';
  }

  @override
  String get anInEveryWeek => 'V každom týždni';

  @override
  String anSets(num count, String value) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$value sérií',
      many: '$value série',
      few: '$value série',
      one: '$value séria',
    );
    return '$_temp0';
  }

  @override
  String anDays(num count, String value) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$value dní',
      many: '$value dňa',
      few: '$value dni',
      one: '$value deň',
    );
    return '$_temp0';
  }

  @override
  String anMinutes(String minutes) {
    return '$minutes min';
  }

  @override
  String anNotClassified(String names) {
    return 'Zatiaľ nezaradené podľa pohybu: $names. Rátajú sa do svalov, nie do vzorov či rovnováhy.';
  }

  @override
  String get anCheckKeyLift => 'Hlavné cviky';

  @override
  String get anCheckMuscleVolume => 'Týždenné série';

  @override
  String get anCheckMuscleFrequency => 'Tréningové dni na sval';

  @override
  String get anCheckMovementPatterns => 'Pohybové vzory';

  @override
  String get anCheckPushPull => 'Tlaky a ťahy';

  @override
  String get anCheckQuadHinge => 'Nohy: kolená a bedrá';

  @override
  String get anCheckRepRange => 'Rozsahy opakovaní';

  @override
  String get anCheckBackToBack => 'Dni za sebou';

  @override
  String get anCheckSessionMuscle => 'Série na sval za tréning';

  @override
  String get anCheckSessionWorkload => 'Veľkosť tréningu';

  @override
  String get anCheckSessionTime => 'Čas tréningu';

  @override
  String get anCheckProgression => 'Progresia';

  @override
  String get anCheckDeload => 'Ľahšie týždne';

  @override
  String get anCheckEffort => 'Cieľové úsilie';

  @override
  String get anSectionFindings => 'Na čo sa pozrieť';

  @override
  String get anSectionOnTarget => 'V cieli';

  @override
  String get anSectionWeeks => 'Týždne';

  @override
  String get anWeeksHint =>
      'Série za týždeň v každom týždni. Ťukni na týždeň a skontroluj ho.';

  @override
  String anWeekShort(String week) {
    return 'T$week';
  }

  @override
  String get anWeekLighter => 'Ľahší';

  @override
  String anShowingWeek(String week) {
    return 'Týždeň $week';
  }

  @override
  String get anSectionVolume => 'Týždenné série na sval';

  @override
  String get anVolumeHint =>
      'Tieňované: rozsah pre tvoj cieľ. Ťukni na sval a uvidíš, čo ho zásobuje.';

  @override
  String get anSectionGrid => 'Svaly podľa dní';

  @override
  String get anGridHint =>
      'Série každého svalu v každom dni. Orámované: ťažko dva dni za sebou.';

  @override
  String get anSectionFigure => 'Série na tele';

  @override
  String get anSectionBalance => 'Rovnováha';

  @override
  String get anBalancePush => 'Push';

  @override
  String get anBalancePull => 'Pull';

  @override
  String get anBalanceKnee => 'Kolená';

  @override
  String get anBalanceHip => 'Bedrá';

  @override
  String anBalanceRange(String min, String max, String first, String second) {
    return 'Vodidlo: $second $min–$max-násobok $first';
  }

  @override
  String get anSectionPatterns => 'Pohybové vzory';

  @override
  String get anPatternMissing => 'Chýba';

  @override
  String get anSectionReps => 'Rozsahy opakovaní';

  @override
  String get anRepsHeavy => 'Ťažké 1–5';

  @override
  String get anRepsModerate => 'Stredné 6–12';

  @override
  String get anRepsLight => 'Ľahké 13+';

  @override
  String get anSectionTime => 'Čas tréningu';

  @override
  String anTimeBudget(String minutes) {
    return 'Tvoje tréningy: $minutes min';
  }

  @override
  String get anTimeNoBudget =>
      'Ulož si tréningový profil a tréningy sa porovnajú s tvojím časom.';

  @override
  String anDrillTarget(String min, String max) {
    return 'Rozsah pre tvoj cieľ: $min–$max sérií za týždeň';
  }

  @override
  String anDrillEmpty(String muscle) {
    return 'Nič v tomto pláne netrénuje $muscle.';
  }

  @override
  String get anDrillHelper => 'Pomocné svaly sa rátajú ako časť série.';

  @override
  String anDrillPerWeek(String sets) {
    return '$sets za týždeň';
  }

  @override
  String get anPatternSquat => 'Drep';

  @override
  String get anPatternHinge => 'Predklon v bedrách';

  @override
  String get anPatternHorizontalPush => 'Tlak vpred';

  @override
  String get anPatternVerticalPush => 'Tlak nad hlavu';

  @override
  String get anPatternHorizontalPull => 'Veslovanie';

  @override
  String get anPatternVerticalPull => 'Zvislý ťah';

  @override
  String get anLiftSquat => 'Drep';

  @override
  String get anLiftBench => 'Bench press';

  @override
  String get anLiftDeadlift => 'Mŕtvy ťah';

  @override
  String get anLiftOverhead => 'Tlak nad hlavu';

  @override
  String anVolumeTitle(String muscle, String sets) {
    return '$muscle: $sets za týždeň';
  }

  @override
  String anVolumeLow(String min, String max) {
    return 'Pod rozsahom $min–$max sérií za týždeň, ktorý sadne tvojmu cieľu. Rast s týždennými sériami stúpa asi až potiaľ.';
  }

  @override
  String get anVolumeMissing => 'Nič v pláne ho netrénuje priamo.';

  @override
  String anVolumeHigh(String min, String max) {
    return 'Nad rozsahom $min–$max sérií za týždeň, ktorý sadne tvojmu cieľu. Viac už málokedy pridá rast a stojí regeneráciu.';
  }

  @override
  String anFrequencyTitle(String muscle, String days) {
    return '$muscle: $days v týždni';
  }

  @override
  String anFrequencyBody(String days) {
    return 'Rovnaké série majú väčší účinok, keď sú rozložené na viac dní, aspoň $days v týždni.';
  }

  @override
  String anSessionMuscleTitle(String muscle, String sets, String day) {
    return '$muscle: $sets, $day';
  }

  @override
  String anSessionMuscleBody(String sets) {
    return 'Nad zhruba $sets na jeden sval za tréning ďalšie série pridajú málo.';
  }

  @override
  String anBackToBackTitle(String muscle, String day, String nextDay) {
    return '$muscle: $day a $nextDay';
  }

  @override
  String anBackToBackSameTitle(String muscle, String day) {
    return '$muscle: $day, dva dni za sebou';
  }

  @override
  String anBackToBackBody(String sets, String nextSets) {
    return '$sets a $nextSets v dňoch za sebou mu nechajú málo času na regeneráciu.';
  }

  @override
  String anPatternTitle(String pattern) {
    return 'Chýba $pattern';
  }

  @override
  String get anPatternBody =>
      'Plán, ktorý pokrýva základné pohyby, trénuje telo rovnomerne.';

  @override
  String anPushPullTitle(String push, String pull) {
    return 'Tlaky $push · ťahy $pull za týždeň';
  }

  @override
  String get anPushPullBody => 'Bežné vodidlo je asi toľko ťahov ako tlakov.';

  @override
  String anQuadHingeTitle(String quad, String hinge) {
    return 'Kolená $quad · bedrá $hinge za týždeň';
  }

  @override
  String get anQuadHingeBody =>
      'Bežné vodidlo drží prácu bedier (predklony, zakopávanie) blízko práci kolien (drepy, výpady, predkopávanie).';

  @override
  String anRepsHeavyTitle(String share) {
    return '$share % sérií má 1–5 opakovaní';
  }

  @override
  String get anRepsHeavyBody =>
      'Pre tvoj cieľ je väčšina sérií najlepšia od 6 opakovaní. Veľmi ťažké série stoja viac regenerácie za rovnaký rast.';

  @override
  String get anRepsNoHeavyTitle => 'Žiadne ťažké série vo veľkých cvikoch';

  @override
  String anRepsFewHeavyTitle(String share) {
    return '$share % ťažkých sérií vo veľkých cvikoch';
  }

  @override
  String get anRepsStrengthBody =>
      'Sila rastie najviac z ťažkých sérií po 1–5 opakovaní v cvikoch, v ktorých chceš zosilnieť.';

  @override
  String anKeyLiftMissingTitle(String lift) {
    return 'Chýba $lift';
  }

  @override
  String get anKeyLiftMissingBody =>
      'Ak chceš v cviku zosilnieť, musí v pláne byť.';

  @override
  String anKeyLiftTitle(String lift, String sets, String days) {
    return '$lift: $sets, $days v týždni';
  }

  @override
  String anKeyLiftBody(String sets, String days) {
    return 'Sila stúpa pri asi $sets cviku za týždeň, rozložených na $days alebo viac.';
  }

  @override
  String anWorkloadTitle(String day, String sets) {
    return '$day: $sets';
  }

  @override
  String anWorkloadBody(String sets) {
    return 'Nad zhruba $sets za tréning sústredenie a úsilie v tých posledných klesá.';
  }

  @override
  String anTimeTitle(String day, String minutes) {
    return '$day: asi $minutes';
  }

  @override
  String anTimeBody(String minutes) {
    return 'Dlhšie než $minutes, ktoré na tréning máš.';
  }

  @override
  String get anProgressionTitle => 'Každý týždeň je rovnaký';

  @override
  String get anProgressionBody =>
      'Z týždňa na týždeň sa nič nemení a pravidlo progresie nie je nastavené, takže plán nikdy nepovie, kedy pridať váhu alebo opakovania.';

  @override
  String anDeloadMissingTitle(String weeks) {
    return 'Týždne bez ľahšieho týždňa: $weeks';
  }

  @override
  String get anDeloadMissingBody =>
      'Ľahší týždeň z času na čas uvoľní únavu, takže ťažké týždne sa budú ďalej vyplácať.';

  @override
  String anDeloadHeavyTitle(String week) {
    return 'Týždeň $week je sotva ľahší';
  }

  @override
  String anDeloadHeavyBody(String share) {
    return 'Drží $share % sérií bežného týždňa pri rovnakom úsilí.';
  }

  @override
  String get anEffortTitle => 'Bez cieľového úsilia';

  @override
  String get anEffortBody =>
      'Žiadna séria nehovorí, ako ťažko ísť, takže týždne nepovedia, kedy zabrať a kedy zvoľniť.';

  @override
  String get anOnTargetBody => 'Tu netreba nič meniť.';

  @override
  String anFixAddSets(String sets, String muscle) {
    return 'Pridaj asi $sets za týždeň: $muscle.';
  }

  @override
  String anFixRemoveSets(String sets, String muscle) {
    return 'Uber asi $sets za týždeň: $muscle.';
  }

  @override
  String anFixSpread(String muscle, String days) {
    return '$muscle: trénuj $days v týždni, časť sérií presuň na iný deň.';
  }

  @override
  String anFixMoveSets(String sets, String muscle, String day) {
    return '$muscle: presuň asi $sets na iný deň ($day).';
  }

  @override
  String anFixSpaceDays(String day, String nextDay, String muscle) {
    return 'Daj deň voľna medzi $day a $nextDay, alebo z jedného z nich presuň $muscle.';
  }

  @override
  String anFixSpaceSameDay(String day, String muscle) {
    return 'Daj deň voľna medzi dni $day, ktoré idú za sebou, alebo z jedného z nich presuň $muscle.';
  }

  @override
  String get anFixPatternSquat => 'Pridaj drep, leg press alebo výpad.';

  @override
  String get anFixPatternHinge =>
      'Pridaj rumunský mŕtvy ťah, hip thrust alebo hyperextenziu.';

  @override
  String get anFixPatternHorizontalPush =>
      'Pridaj bench press, kliky alebo tlak na hrudník.';

  @override
  String get anFixPatternVerticalPush => 'Pridaj tlak nad hlavu.';

  @override
  String get anFixPatternHorizontalPull => 'Pridaj veslovanie.';

  @override
  String get anFixPatternVerticalPull =>
      'Pridaj zhyby alebo sťahovanie kladky.';

  @override
  String anFixMorePull(String sets) {
    return 'Pridaj asi $sets veslovania alebo sťahovania za týždeň.';
  }

  @override
  String anFixMorePush(String sets) {
    return 'Pridaj asi $sets tlakov alebo klikov za týždeň.';
  }

  @override
  String anFixMoreKnee(String sets) {
    return 'Pridaj asi $sets drepov, výpadov alebo predkopávania za týždeň.';
  }

  @override
  String anFixMoreHip(String sets) {
    return 'Pridaj asi $sets predklonov alebo zakopávania za týždeň.';
  }

  @override
  String get anFixModerateReps => 'Presuň časť sérií na 6–12 opakovaní.';

  @override
  String get anFixHeavyReps =>
      'Urob niektoré série veľkých cvikov ťažké: 1–5 opakovaní.';

  @override
  String get anFixLightReps => 'Pridaj pár ľahších sérií po 13–20 opakovaní.';

  @override
  String anFixTrimSets(String sets, String day) {
    return '$day: uber asi $sets, alebo ho rozdeľ na dva dni.';
  }

  @override
  String anFixTrimMinutes(String minutes, String day) {
    return '$day: skráť asi o $minutes, menej sérií alebo kratšie pauzy.';
  }

  @override
  String get anFixLiftSquat => 'Pridaj drep alebo blízky variant.';

  @override
  String get anFixLiftBench => 'Pridaj bench press alebo blízky variant.';

  @override
  String get anFixLiftDeadlift => 'Pridaj mŕtvy ťah alebo blízky variant.';

  @override
  String get anFixLiftOverhead => 'Pridaj tlak nad hlavu alebo blízky variant.';

  @override
  String anFixLiftSets(String sets, String exercise) {
    return '$exercise: dostaň sa asi na $sets za týždeň.';
  }

  @override
  String anFixLiftDays(String exercise, String days) {
    return '$exercise: trénuj $days v týždni.';
  }

  @override
  String get anFixProgression =>
      'Nastav pravidlo progresie alebo urob neskoršie týždne o niečo ťažšie.';

  @override
  String anFixDeload(String weeks) {
    return 'Naplánuj ľahší týždeň, asi raz za $weeks týž.';
  }

  @override
  String anFixLightenDeload(String week) {
    return 'V týždni $week uber asi tretinu sérií alebo skonči ďalej od zlyhania.';
  }

  @override
  String get anFixEffort =>
      'Nastav opakovania v rezerve pri hlavných pracovných sériách.';

  @override
  String get anSectionSessionVolume => 'Série na sval';

  @override
  String get anSessionVolumeHint =>
      'Série každého svalu v tomto tréningu. Tieňované: potiaľ, kde ďalšie série v jednom tréningu pridajú málo.';

  @override
  String get anWeeksLegend => 'Svetlé stĺpce sú ľahšie týždne.';

  @override
  String anDrillTitle(String muscle, String sets) {
    return '$muscle: $sets za týždeň';
  }

  @override
  String get choiceStepperHint => 'Potiahnutím hore alebo dole zmeníš';

  @override
  String get choiceFilter => 'Filter';

  @override
  String choiceFilterLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Filter, zapnutých $count',
      many: 'Filter, zapnutých $count',
      few: 'Filter, zapnuté $count',
      one: 'Filter, zapnutý 1',
      zero: 'Filter',
    );
    return '$_temp0';
  }

  @override
  String get choiceShowing => 'Zobrazuje sa';

  @override
  String get choiceReset => 'Resetovať';

  @override
  String get choicePrevious => 'Späť';

  @override
  String get choiceNext => 'Ďalej';

  @override
  String get choiceRangeLightest => 'Najľahšie';

  @override
  String get choiceRangeHeaviest => 'Najťažšie';

  @override
  String get choiceRangeStep => 'Po';

  @override
  String get choiceRangeAlsoHas => 'Má aj';

  @override
  String get choiceRangeAdd => 'Pridať váhu';

  @override
  String choiceRangeRemove(String weight) {
    return 'Odstrániť $weight';
  }

  @override
  String get gymWeightsRange => 'Rozsah';

  @override
  String get gymWeightsPickEach => 'Vybrať jednotlivo';

  @override
  String gymDumbbellPairs(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count párov',
      many: '$count párov',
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
      other: '$count kettlebellov',
      many: '$count kettlebellov',
      few: '$count kettlebelly',
      one: '1 kettlebell',
    );
    return '$_temp0';
  }

  @override
  String get gymKettlebellHowMany => 'Koľko z každého';

  @override
  String gymWeightTimes(int count) {
    return '×$count';
  }

  @override
  String gymWeightCountOf(String weight) {
    return 'Koľko kusov $weight';
  }

  @override
  String get puAvailable => 'K dispozícii aktualizácia';

  @override
  String puVersions(String from, String to) {
    return 'Verzia $from → $to';
  }

  @override
  String puVersionTo(String to) {
    return 'Verzia $to';
  }

  @override
  String puTitle(String program) {
    return 'Aktualizovať $program';
  }

  @override
  String get puStays =>
      'Zapísané tréningy, tvoje poznámky a tebou nastavené videá zostanú. Vymenené cviky zostanú a dostanú nové série.';

  @override
  String get puStaysEdited =>
      'Tvoje vlastné zmeny v tomto pláne zostanú. Rovnako zapísané tréningy, tvoje poznámky a tebou nastavené videá. Vymenené cviky zostanú a dostanú nové série.';

  @override
  String get puLosesEdits =>
      'Tvoja kópia a nová verzia sa nedajú spojiť. Aktualizácia nahradí tvoje vlastné zmeny v pláne. Zapísané tréningy, tvoje poznámky, tebou nastavené videá a výmeny cvikov, ktoré v pláne stále sú, zostanú.';

  @override
  String get puOwn => 'Nie je v novej verzii';

  @override
  String get puOwnHint => 'Označené cviky zostanú v tvojom pláne.';

  @override
  String get puChanges => 'Čo sa zmení';

  @override
  String get puChangesHint => 'Zruš označenie cviku a zostane, ako je.';

  @override
  String get puNoChanges => 'Žiadny cvik, séria ani poznámka sa nelíši.';

  @override
  String get puUpdate => 'Aktualizovať program';

  @override
  String get puReplace => 'Nahradiť moju verziu';

  @override
  String get puReplaceTitle => 'Nahradiť tvoju verziu?';

  @override
  String puReplaceBody(String program) {
    return '$program: tvoje vlastné zmeny sa stratia. Nedá sa to vrátiť.';
  }

  @override
  String get puKeep => 'Nechať moju verziu';

  @override
  String puUpdated(String program) {
    return '$program: aktualizované';
  }

  @override
  String get puNotUpdated => 'Plán sa medzitým zmenil. Nič sa neaktualizovalo.';

  @override
  String get puEveryWeek => 'Každý týždeň';

  @override
  String puWeeks(int count, String weeks) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Týždne $weeks',
      many: 'Týždne $weeks',
      few: 'Týždne $weeks',
      one: 'Týždeň $weeks',
    );
    return '$_temp0';
  }

  @override
  String puFromTo(String what, String from, String to) {
    return '$what $from → $to';
  }

  @override
  String get puWeekCount => 'Týždne';

  @override
  String get puPercent => '% z 1RM';

  @override
  String get puReps => 'Opakovania';

  @override
  String get puWarmups => 'Rozcvičky';

  @override
  String get puRest => 'Pauza';

  @override
  String get puAdded => 'Pridané';

  @override
  String get puRemoved => 'Odstránené';

  @override
  String puReplacedBy(String exercise) {
    return 'Nahradí ho $exercise';
  }

  @override
  String get puRestChanged => 'Zmení sa pauza';

  @override
  String get puWarmupsChanged => 'Zmenia sa zahrievacie série';

  @override
  String get puTechniqueChanged => 'Zmení sa technika poslednej série';

  @override
  String get puSubstitutesChanged => 'Zmenia sa náhrady';

  @override
  String get puOtherChanged => 'Zmení sa poradie, superséria alebo zápis';

  @override
  String puNotes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Preformulujú sa poznámky pri $count cvikoch.',
      many: 'Preformulujú sa poznámky pri $count cvikoch.',
      few: 'Preformulujú sa poznámky pri $count cvikoch.',
      one: 'Preformuluje sa poznámka pri 1 cviku.',
    );
    return '$_temp0';
  }

  @override
  String puVideos(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Zmenia sa videá pri $count cvikoch.',
      many: 'Zmenia sa videá pri $count cvikoch.',
      few: 'Zmenia sa videá pri $count cvikoch.',
      one: 'Zmení sa video pri 1 cviku.',
    );
    return '$_temp0';
  }

  @override
  String puRenamed(String from, String to) {
    return '$from sa teraz volá $to.';
  }

  @override
  String bpWeekPager(String unit, int week, int total) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'Cyklus',
      'other': 'Týždeň',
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
  String get chartRangeAll => 'Všetko';

  @override
  String get bodyChartRangeTooFew =>
      'Menej ako dve váženia v tomto rozsahu. Vyber dlhší.';

  @override
  String get libFilterShow => 'Zobraziť';

  @override
  String libFilterOnlyGym(String gym) {
    return 'Len čo má $gym';
  }

  @override
  String libFilterGymHides(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Skrýva $count cvikov',
      many: 'Skrýva $count cvikov',
      few: 'Skrýva $count cviky',
      one: 'Skrýva 1 cvik',
      zero: 'Nič tu neskrýva',
    );
    return '$_temp0';
  }

  @override
  String thProgramSpot(String unit, String program, int week, int day) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'Cyklus',
      'other': 'Týždeň',
    });
    return '$program · $_temp0 $week · Deň $day';
  }

  @override
  String thProgramDay(String program, int day) {
    return '$program · Deň $day';
  }

  @override
  String thWeekDay(String unit, int week, int day) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'Cyklus',
      'other': 'Týždeň',
    });
    return '$_temp0 $week · Deň $day';
  }

  @override
  String get thPlannedEyebrow => 'Dnes v pláne';

  @override
  String thAboutMinutes(int minutes) {
    return 'asi $minutes min';
  }

  @override
  String thMoreExercises(int count) {
    return 'a ďalšie: $count';
  }

  @override
  String thAlsoToday(String what) {
    return 'Dnes aj: $what';
  }

  @override
  String get thDoSomethingElse => 'Robiť niečo iné';

  @override
  String get thTrainAnyway => 'Aj tak trénovať';

  @override
  String get thStart => 'Začať';

  @override
  String thInsteadOf(String name) {
    return 'Namiesto $name';
  }

  @override
  String get thInsteadOfRest => 'Trénovať v deň voľna';

  @override
  String thStaysPlanned(String name) {
    return '$name zostáva v pláne, kým ho nepreskočíš.';
  }

  @override
  String get thOptSmart => 'Smart tréning';

  @override
  String get thOptSmartBody => 'Na dnes, podľa toho, čo je oddýchnuté';

  @override
  String get thOptRoutine => 'Rutina';

  @override
  String get thOptRoutineNone => 'Vytvor ju alebo začni od šablóny';

  @override
  String get thOptOtherDay => 'Iný deň tohto týždňa';

  @override
  String get thOptCardio => 'Kardio';

  @override
  String get thOptCardioBody => 'Beh, bicykel, veslovanie a ďalšie';

  @override
  String get thOptEmpty => 'Prázdny tréning';

  @override
  String get thOptEmptyBody => 'Cviky pridávaj priebežne';

  @override
  String get thOptSkip => 'Preskočiť tento deň';

  @override
  String thAndMore(String names, int count) {
    return '$names a ďalšie: $count';
  }

  @override
  String get thInProgress => 'Prebieha';

  @override
  String thExercisesOf(int done, int total) {
    return 'Cviky: $done z $total';
  }

  @override
  String thSetsOf(int done, int total) {
    return 'Série: $done z $total';
  }

  @override
  String get thNext => 'Ďalej';

  @override
  String thElapsed(int minutes) {
    return '$minutes min';
  }

  @override
  String get thEndWorkout => 'Ukončiť tréning';

  @override
  String get thEndTitle => 'Ukončiť tento tréning?';

  @override
  String get thEndBody =>
      'Čo je zapísané, zostane. V súhrne to môžeš ešte upraviť.';

  @override
  String get thEndConfirm => 'Ukončiť tréning';

  @override
  String get dsDoneToday => 'Dnes hotovo';

  @override
  String dsTotal(String facts) {
    return 'Celkom: $facts';
  }

  @override
  String dsSessions(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tréningov',
      many: '$count tréningov',
      few: '$count tréningy',
      one: '1 tréning',
    );
    return '$_temp0';
  }

  @override
  String dsRecords(int count, String names) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count rekordov',
      many: '$count rekordov',
      few: '$count rekordy',
      one: '1 rekord',
    );
    return '$_temp0: $names';
  }

  @override
  String thUpNext(String when) {
    return 'Na rade · $when';
  }

  @override
  String get thRestEyebrow => 'Deň voľna';

  @override
  String get thRestTitle => 'Zregeneruj a vráť sa silnejšie';

  @override
  String get thRestBody =>
      'Regenerácia je súčasť tréningu. Spánok a prechádzka pomôžu viac než tréning navyše.';

  @override
  String get thPartLegs => 'Nohy';

  @override
  String get thPartPush => 'Hrudník, ramená, triceps';

  @override
  String get thPartPull => 'Chrbát a biceps';

  @override
  String get thReadyFresh => 'oddýchnuté';

  @override
  String get thReadyAlmost => 'takmer oddýchnuté';

  @override
  String get thReadyToday => 'dnes neskôr pripravené';

  @override
  String get thReadyTomorrow => 'zajtra pripravené';

  @override
  String thReadyOn(String weekday) {
    return 'pripravené: $weekday';
  }

  @override
  String get thNothingEyebrow => 'Dnes nič v pláne';

  @override
  String get thNothingTitle => 'Trénuj, ak máš chuť';

  @override
  String get thStartSmart => 'Začať Smart tréning';

  @override
  String thSmartAbout(String title, int minutes) {
    return '$title · asi $minutes min';
  }

  @override
  String get thRoutinesTitle => 'Alebo jedna z tvojich rutín';

  @override
  String thAllRoutines(int count) {
    return 'Všetky ($count)';
  }

  @override
  String get thStartEmpty => 'Začať prázdny tréning';

  @override
  String get thWelcome => 'Vitaj';

  @override
  String get thFirstTitle => 'Poďme na tvoj prvý tréning';

  @override
  String get thFirstBody =>
      'Vyber si hotový program a obrazovka Dnes ti každý deň ukáže, čo trénovať.';

  @override
  String get thPickProgram => 'Vybrať program';

  @override
  String thCycleWorkouts(int done, int planned) {
    String _temp0 = intl.Intl.pluralLogic(
      planned,
      locale: localeName,
      other: 'Tréningy v tomto cykle: $done z $planned',
      many: 'Tréningy v tomto cykle: $done z $planned',
      few: 'Tréningy v tomto cykle: $done z $planned',
      one: 'Tréningy v tomto cykle: $done z 1',
    );
    return '$_temp0';
  }

  @override
  String thLiftingDays(int done, int planned) {
    return 'Dni posilňovania: $done z $planned';
  }

  @override
  String thLiftingDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dní posilňovania',
      many: '$count dní posilňovania',
      few: '$count dni posilňovania',
      one: '1 deň posilňovania',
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
  String get thLegsRecovering => 'Nohy sa regenerujú';

  @override
  String get thLegsFresh => 'Nohy oddýchnuté';

  @override
  String get thUpperRecovering => 'Horná časť sa regeneruje';

  @override
  String get thUpperFresh => 'Horná časť oddýchnutá';

  @override
  String thStripDay(String day, String state) {
    return '$day: $state';
  }

  @override
  String get thStripTrained => 'odtrénované';

  @override
  String get thStripLifting => 'posilňovanie v pláne';

  @override
  String get thStripCardio => 'kardio v pláne';

  @override
  String get thStripFree => 'nič v pláne';

  @override
  String get cardioYourWeek => 'Tvoj týždeň';

  @override
  String get cardioWeeklyTarget => 'Týždenný cieľ';

  @override
  String get cardioTargetNone => 'Bez cieľa';

  @override
  String get cardioNoCardioPlanned => 'Kardio sa neplánuje';

  @override
  String get cardioAfterLifting => 'Po posilňovaní';

  @override
  String get cardioAfterLiftingHint =>
      'Krátky ľahký blok na koniec dňa posilňovania';

  @override
  String get cardioStandalone => 'Samostatné kardio';

  @override
  String get cardioStandaloneHint => 'V dňoch bez posilňovania';

  @override
  String get cardioShapeLength => 'Dĺžka';

  @override
  String get cardioShapeActivity => 'Aktivita';

  @override
  String cardioSettingsRowSubtitle(int minutes, String shapes) {
    return '$minutes min za týždeň · $shapes';
  }

  @override
  String get cardioShapesBoth => 'po posilňovaní + samostatne';

  @override
  String get cardioShapesAfter => 'po posilňovaní';

  @override
  String get cardioShapesStandalone => 'samostatne';

  @override
  String get cardioSettingsRowNone => 'Bez plánovaného kardia';

  @override
  String get wpReasonAfterLifting =>
      'Ľahké schladenie po posilňovaní: telo už je zahriate, takže bez rozcvičky.';

  @override
  String get cardioWhyAfterLifting =>
      'Krátky ľahký blok po dnešnom posilňovaní: bez rozcvičky, rovno do zóny 2.';

  @override
  String wpPlusCardio(int minutes) {
    return '+ $minutes min kardia';
  }

  @override
  String get daWhyAfterLifting => 'Ľahký blok po posilňovaní ťa ešte čaká.';

  @override
  String get gymWeightBands => 'Odporové gumy';

  @override
  String get gymBandsUnlisted => 'Bez zoznamu · akákoľvek farba';

  @override
  String gymBandsSummary(int count, String from, String to) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count gúm',
      many: '$count gúm',
      few: '$count gumy',
      one: '1 guma',
    );
    return '$_temp0 · $from až $to';
  }

  @override
  String get gymBandsHint =>
      'Od najľahšej. Poradie zmeníš potiahnutím: je to rebríček od najľahšej po najťažšiu.';

  @override
  String get gymBandsEmpty =>
      'Žiadne gumy v zozname. Kým ich nepridáš, série vyberajú z obyčajných farieb.';

  @override
  String get gymBandsStartPower => 'Power bandy';

  @override
  String get gymBandsStartMini => 'Mini bandy';

  @override
  String get gymBandsStartFrom => 'Začať od bežnej sady';

  @override
  String get gymBandAdd => 'Pridať gumu';

  @override
  String get gymBandsSort => 'Zoradiť podľa odporu';

  @override
  String get gymBandsClear => 'Vymazať zoznam';

  @override
  String gymBandEdit(String band) {
    return 'Upraviť $band';
  }

  @override
  String get gymBandColour => 'Farba';

  @override
  String get gymBandName => 'Názov';

  @override
  String get gymBandNameHint => 'Nepovinné, napr. Ľahká alebo 41 mm';

  @override
  String gymBandResistance(String unit) {
    return 'Odpor ($unit)';
  }

  @override
  String get gymBandResistanceHint =>
      'Nepovinné. Gumy sa predávajú s rozsahom; stačí aj jedna hodnota.';

  @override
  String get gymBandFrom => 'Od';

  @override
  String get gymBandTo => 'Do';

  @override
  String get gymBandCount => 'Koľko kusov';

  @override
  String get gymBandRemove => 'Odstrániť gumu';

  @override
  String gymBandRange(String from, String to) {
    return '$from–$to';
  }

  @override
  String get choiceGymBands => 'Gumy tohto gymu';

  @override
  String get choiceGymBandsAssist => 'Gumy gymu ako dopomoc';

  @override
  String get choiceGymBandsResist => 'Gumy gymu ako záťaž';

  @override
  String get choiceGymBandsHelp =>
      'Každá séria vyberá jednu z gúm gymu, v ktorom trénuješ, od najľahšej po najťažšiu. Gym bez zoznamu gúm ponúka obyčajné farby.';

  @override
  String get bandRoleTitle => 'Guma';

  @override
  String get bandRoleAssists => 'Dopomáha';

  @override
  String get bandRoleResists => 'Je záťaž';

  @override
  String get bandRoleAssistsHelp =>
      'Ľahšia guma je ťažšia; bez gumy je to najťažšie.';

  @override
  String get bandRoleResistsHelp =>
      'Silnejšia guma je ťažšia. Jedna guma na sériu.';

  @override
  String get bandTarget => 'Cieľová guma';

  @override
  String get bandTargetNone => 'Žiadna';

  @override
  String bandTargetSummary(String band) {
    return 'guma: $band';
  }

  @override
  String get choiceUseOwnList => 'Radšej použiť vlastný zoznam';

  @override
  String bandEstimatedLoad(String weight) {
    return '≈ $weight odhadom';
  }

  @override
  String get cardioPhaseHaptics => 'Vibrácia pri zmene fázy';

  @override
  String get cardioPhaseHapticsHint =>
      'Silný signál v telefóne a na Apple Watch, keď kardio prejde do ďalšej fázy.';

  @override
  String get cardioPhaseCues => 'Ukázať a ozvučiť zmeny fáz';

  @override
  String get cardioPhaseCuesHint =>
      'Odpočet 3 sekundy a oznam cez celú obrazovku so zvukom časovača pauzy.';

  @override
  String cardioPhaseOf(int phase, int phases) {
    return 'Fáza $phase z $phases';
  }

  @override
  String cardioRoundOf(int round, int rounds) {
    return 'Kolo $round z $rounds';
  }

  @override
  String get cardioPhaseLeft => 'zostáva';

  @override
  String cardioPhaseThen(String phase) {
    return 'Potom $phase';
  }

  @override
  String get cardioPhaseLast => 'Posledná fáza';

  @override
  String get cardioPhaseByHand => 'Keď máš hotovo, ťukni na Ďalej';

  @override
  String get cardioPhaseRestart => 'Reštartovať fázu';

  @override
  String get cardioPhaseRestarted => 'Fáza reštartovaná';

  @override
  String get cardioPhaseTimeline => 'Priebeh';

  @override
  String cardioPhaseToGo(String time) {
    return 'zostáva $time';
  }

  @override
  String get cardioPhaseNow => 'Teraz';

  @override
  String cardioPhaseStartsIn(String phase) {
    return '$phase o';
  }

  @override
  String cardioPhaseStarted(String phase) {
    return 'Teraz: $phase';
  }

  @override
  String get cardioLiveFullScreen => 'Celá obrazovka';

  @override
  String get cardioLiveFullScreenHint =>
      'Čas, vzdialenosť a tep sa po dokončení uložia do ďalšej série.';

  @override
  String get devicesHeartFrom => 'Tep z';

  @override
  String devicesHeartUsing(String device) {
    return 'Používa sa $device';
  }

  @override
  String devicesHeartFallback(String primary, String device) {
    return '$primary nič neposiela · používa sa $device';
  }

  @override
  String get devicesHeartNone => 'Neprichádza žiadny tep';

  @override
  String get devicesHeartInUse => 'Používaný zdroj tepu';

  @override
  String get tabWellness => 'Wellness';

  @override
  String get profileExercisesHint => 'Knižnica, vlastné cviky, videá';

  @override
  String get wlRowOff => 'Vypnuté';

  @override
  String get wlRowOn => 'Zapnuté';

  @override
  String wlRowOnWith(String store) {
    return 'Zap. · $store';
  }

  @override
  String get wlPageOn => 'Všetko na jednom mieste';

  @override
  String get wlPageOff => 'Vypnuté';

  @override
  String get wlMasterOnHint =>
      'Pripravenosť, spánok a svalovica na obrazovke Dnes a karta Wellness';

  @override
  String get wlMasterOffHint =>
      'Vypnuté: bez prehľadu na obrazovke Dnes a bez karty Wellness';

  @override
  String get wlGroupConnections => 'Prepojenia';

  @override
  String get wlGroupToday => 'Na obrazovke Dnes';

  @override
  String get wlGroupTab => 'Na karte Wellness';

  @override
  String get wlGroupSleep => 'Spánok';

  @override
  String get wlGroupData => 'Dáta';

  @override
  String get wlSyncHint =>
      'Zapisuje tréningy a telesnú váhu; číta spánok a dáta o srdci';

  @override
  String get wlSyncHintOff => 'Tréningy a telesnú váhu zapisuje ďalej';

  @override
  String get wlAllowAction => 'Povoliť';

  @override
  String get wlSoreness => 'Svalovica';

  @override
  String get wlSorenessHint => 'Svaly, ktoré sa ešte regenerujú';

  @override
  String get wlScores => 'Skóre Pripravenosti a Spánku';

  @override
  String get wlScoresHint => 'Vypnutím sa skryjú obe, aj na obrazovke Dnes';

  @override
  String get wlTrainingLoad => 'Tréningová záťaž';

  @override
  String get wlTrainingLoadHint => 'Ukazovateľ Námahy a karta záťaže';

  @override
  String get wlShownWithActivity =>
      'Ukáže sa, keď máš zapísanú alebo importovanú aktivitu';

  @override
  String get wlMuscleRecovery => 'Regenerácia svalov';

  @override
  String get wlBiomarkers => 'Biomarkery';

  @override
  String get wlBodyWeightOnly => 'Len telesná váha, bez hodiniek';

  @override
  String get wlNeedsWatch => 'Potrebuje hodinky';

  @override
  String get wlSleepGoal => 'Cieľ spánku';

  @override
  String get wlSleepGoalBody =>
      'Koľko chceš v bežnú noc spať. Tréning a spánkový dlh k tomu pridávajú.';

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
  String get wlReadiness => 'Pripravenosť';

  @override
  String get wlSleep => 'Spánok';

  @override
  String get wlStrain => 'Námaha';

  @override
  String get wlNoData => 'Žiadne dáta';

  @override
  String get wlNeedsAccess => 'Potrebuje prístup';

  @override
  String get wlLearning => 'Učí sa';

  @override
  String get wlNotScored => 'Zatiaľ bez skóre';

  @override
  String wlAsleep(String time) {
    return 'Spánok $time';
  }

  @override
  String wlLearningCount(int nights, int total) {
    return '$nights/$total';
  }

  @override
  String get wlNoSleepLastNight => 'Z minulej noci chýbajú dáta o spánku';

  @override
  String get wlNoSleepThatNight => 'Z tej noci chýbajú dáta o spánku';

  @override
  String wlLearningOf(int nights, int total) {
    return 'Spoznávame tvoju normu: noci $nights z $total';
  }

  @override
  String wlStrainPoints(int points) {
    String _temp0 = intl.Intl.pluralLogic(
      points,
      locale: localeName,
      other: '$points bodov záťaže',
      many: '$points bodu záťaže',
      few: '$points body záťaže',
      one: '1 bod záťaže',
    );
    return '$_temp0';
  }

  @override
  String wlStrainSub(int points) {
    String _temp0 = intl.Intl.pluralLogic(
      points,
      locale: localeName,
      other: '$points bodov',
      many: '$points bodu',
      few: '$points body',
      one: '1 bod',
    );
    return '$_temp0';
  }

  @override
  String get wlNothingYet => 'Dnes zatiaľ nič';

  @override
  String get wlRestDay => 'Deň voľna';

  @override
  String get wlAddTitle => 'Pridať Spánok a Pripravenosť';

  @override
  String get wlAddBody =>
      'Každé ráno skóre Pripravenosti a Spánku a v slabší deň ponuka ľahšieho tréningu.';

  @override
  String wlConnect(String store) {
    return 'Pripojiť $store';
  }

  @override
  String get wlConnectNote =>
      'Len čítanie. Do tvojho účtu to ide, len ak to zapneš.';

  @override
  String get wlNewTitle => 'Nové: Spánok a Pripravenosť';

  @override
  String wlNewBody(String store) {
    return 'Tvoje tréningy sa už synchronizujú s $store. Povoľ dáta o spánku a srdci a Sore Today ohodnotí tvoju noc aj ráno.';
  }

  @override
  String get wlStatusCalibrating => 'Kalibrácia';

  @override
  String get wlStatusBelow => 'Pod bežným';

  @override
  String get wlStatusSteady => 'Stabilná';

  @override
  String get wlStatusBuilding => 'Budovanie';

  @override
  String get wlStatusPushing => 'Naplno';

  @override
  String get wlStatusOverreaching => 'Preťaženie';

  @override
  String get wlLineCalibrating =>
      'Spoznávame tvoj bežný týždeň: trvá to 4 týždne a 8 tréningových dní.';

  @override
  String get wlLineBelow => 'Menej než tvoj bežný týždeň.';

  @override
  String get wlLineSteady => 'Držíš si úroveň.';

  @override
  String get wlLineBuilding =>
      'O niečo viac než zvyčajne: odtiaľ prichádza pokrok.';

  @override
  String get wlLinePushing => 'Veľký týždeň; stráž si spánok a Pripravenosť.';

  @override
  String get wlLineOverreaching => 'Ďaleko nad tvojím bežným týždňom.';

  @override
  String wlLoadWeek(int points, String ratio) {
    String _temp0 = intl.Intl.pluralLogic(
      points,
      locale: localeName,
      other: '$points bodov za 7 dní · ×$ratio tvojho bežného týždňa',
      many: '$points bodov za 7 dní · ×$ratio tvojho bežného týždňa',
      few: '$points body za 7 dní · ×$ratio tvojho bežného týždňa',
      one: '1 bod za 7 dní · ×$ratio tvojho bežného týždňa',
    );
    return '$_temp0';
  }

  @override
  String wlLoadWeekPlain(int points) {
    String _temp0 = intl.Intl.pluralLogic(
      points,
      locale: localeName,
      other: '$points bodov za 7 dní',
      many: '$points bodov za 7 dní',
      few: '$points body za 7 dní',
      one: '1 bod za 7 dní',
    );
    return '$_temp0';
  }

  @override
  String wlUsualMark(int points) {
    return 'bežne $points';
  }

  @override
  String wlLiftingPoints(int points) {
    return 'Posilňovanie $points';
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
  String get wlNightHr => 'Nočný tep';

  @override
  String get wlBreathing => 'Dýchanie';

  @override
  String get wlSpo2 => 'SpO₂';

  @override
  String get wlTemperature => 'Teplota';

  @override
  String get wlTimeAsleep => 'Dĺžka spánku';

  @override
  String get wlBodyWeight => 'Telesná váha';

  @override
  String get wlVo2max => 'VO₂ max';

  @override
  String get wlSteps => 'Kroky';

  @override
  String get wlActiveEnergy => 'Aktívna energia';

  @override
  String get wlTyped => 'zadané';

  @override
  String get wlStrainLoadTitle => 'Námaha a záťaž';

  @override
  String wlScaleLine(int points, int reads) {
    return 'Tvoj bežný tréningový deň má bodov: $points. Podobný deň teda ukáže $reads.';
  }

  @override
  String get wlScaleDefault =>
      'Kým nebude 6 tréningových dní za 6 týždňov, Námaha používa stupnicu 75: deň so 75 bodmi ukáže 63.';

  @override
  String get wlStrainInfo =>
      'Námaha je tréning dňa v bodoch záťaže: 3 za každú pracovnú sériu, 1,5 za ľahkú a každá minúta kardia podľa tepovej zóny. Prepočítava sa na tvoj bežný tréningový deň, takže u väčšiny ľudí podobný deň ukáže asi 60.';

  @override
  String get wlLoadInfo =>
      'Tréningová záťaž je posledných 7 dní bodov záťaže oproti tvojmu bežnému týždňu, teda posledným 6 týždňom ÷ 6. Opisuje týždeň; nič nepredpovedá.';

  @override
  String get wlSessions => 'Dnes';

  @override
  String wlHardSets(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ťažkých sérií × 3',
      many: '$count ťažkých sérií × 3',
      few: '$count ťažké série × 3',
      one: '1 ťažká séria × 3',
    );
    return '$_temp0';
  }

  @override
  String wlEasySets(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ľahkých sérií × 1,5',
      many: '$count ľahkých sérií × 1,5',
      few: '$count ľahké série × 1,5',
      one: '1 ľahká séria × 1,5',
    );
    return '$_temp0';
  }

  @override
  String wlZoneMinutes(int minutes, int zone, String weight) {
    return '$minutes min v zóne $zone × $weight';
  }

  @override
  String wlCardioMinutes(int minutes, String weight) {
    return '$minutes min × $weight';
  }

  @override
  String get wlLoadPoints => 'Body záťaže';

  @override
  String wlTotalPoints(int points) {
    return '= $points';
  }

  @override
  String get wlNoTraining => 'V tento deň žiadny tréning.';

  @override
  String wlLoadAgainst(int points, int usual) {
    String _temp0 = intl.Intl.pluralLogic(
      points,
      locale: localeName,
      other:
          '$points bodov za posledných 7 dní oproti bežnému týždňu ($usual).',
      many: '$points bodov za posledných 7 dní oproti bežnému týždňu ($usual).',
      few: '$points body za posledných 7 dní oproti bežnému týždňu ($usual).',
      one: '1 bod za posledných 7 dní oproti bežnému týždňu ($usual).',
    );
    return '$_temp0';
  }

  @override
  String get wlSixWeeks => '6 týždňov';

  @override
  String get wlBlocks => '7-dňové bloky';

  @override
  String get wlUsualWeek => 'Bežný týždeň';

  @override
  String get wlLifting => 'Posilňovanie';

  @override
  String get wlCardio => 'Kardio';

  @override
  String get wlSetsPerMuscle => 'Série na sval';

  @override
  String get wlInProgress => 'v Pokroku';

  @override
  String get wlWorkout => 'Tréning';

  @override
  String get wlSorenessOverline => 'SVALOVICA';

  @override
  String wlRecovering(String muscles) {
    return 'Regeneruje sa: $muscles';
  }

  @override
  String wlFromWorkouts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Z posledných $count tréningov',
      many: 'Z posledných $count tréningov',
      few: 'Z posledných $count tréningov',
      one: 'Z posledného tréningu',
    );
    return '$_temp0';
  }

  @override
  String get wlExportNote =>
      'Súbor obsahuje tvoje zdravotné dáta: spánok, srdce, check-iny a Pripravenosť.';

  @override
  String get wlInfo => 'Čo je to?';

  @override
  String get ciOverline => 'CHECK-IN';

  @override
  String get ciPastOverline => 'PRE TENTO DEŇ ŽIADNY CHECK-IN';

  @override
  String get ciThreeQuestions => 'Tri otázky';

  @override
  String get ciQuestion => 'Ako sa dnes ráno cítiš?';

  @override
  String ciPastQuestion(String weekday) {
    return 'Aké bolo ráno? ($weekday)';
  }

  @override
  String get ciBody => 'Akú máš svalovicu, oddýchnutosť a stres.';

  @override
  String get ciBodyNight =>
      'Akú máš svalovicu, oddýchnutosť a stres a kedy bol spánok.';

  @override
  String get ciCheckIn => 'Urobiť check-in';

  @override
  String get ciNotToday => 'Dnes nie';

  @override
  String get ciAdd => 'Pridať check-in';

  @override
  String get ciLeaveEmpty => 'Nechať prázdne';

  @override
  String get ciSheetTitle => 'Ranný check-in';

  @override
  String get ciTodayTitle => 'Dnešný check-in';

  @override
  String ciAnsweredAt(String time) {
    return 'vyplnené $time';
  }

  @override
  String get ciChangeAnyTime => 'Dnes to môžeš kedykoľvek zmeniť.';

  @override
  String get ciLastNight => 'Minulá noc';

  @override
  String get ciClear => 'Vymazať';

  @override
  String get ciBedtime => 'Zaspatie';

  @override
  String get ciWakeTime => 'Zobudenie';

  @override
  String get ciSetTime => 'Nastaviť';

  @override
  String get ciNightHint =>
      'Noc z hodiniek chýba: pridaj časy spánku, alebo to nechaj tak.';

  @override
  String ciInBed(String time) {
    return '$time v posteli';
  }

  @override
  String get ciSleepQuality => 'Kvalita spánku';

  @override
  String get ciQualityLow => '1 zlá';

  @override
  String get ciQualityHigh => '5 skvelá';

  @override
  String get ciSoreness => 'Svalovica';

  @override
  String get ciSorenessLow => '1 žiadna';

  @override
  String get ciSorenessHigh => '5 veľmi silná';

  @override
  String get ciRested => 'Oddýchnutosť';

  @override
  String get ciRestedQuestion => 'Ako oddýchnuto sa cítiš?';

  @override
  String get ciRestedLow => '1 bez energie';

  @override
  String get ciRestedHigh => '5 plno energie';

  @override
  String get ciStress => 'Stres';

  @override
  String get ciStressLow => '1 pokoj';

  @override
  String get ciStressHigh => '5 veľký stres';

  @override
  String get ciHeart => 'Pokojový tep alebo HRV';

  @override
  String get ciOptional => 'nepovinné';

  @override
  String get ciRestingHr => 'Pokojový tep';

  @override
  String get ciBpm => 'úderov/min';

  @override
  String get ciHrv => 'HRV';

  @override
  String get ciMs => 'ms';

  @override
  String ciRange(int low, int high) {
    return '$low až $high';
  }

  @override
  String get ciSave => 'Uložiť';

  @override
  String get ciConfirmTitle => 'Je to správne?';

  @override
  String ciConfirmShort(String from, String to, String length) {
    return 'Od $from do $to je $length spánku. Menej ako hodina je vzácnosť: skontroluj čas zobudenia.';
  }

  @override
  String ciConfirmLong(String from, String to, String length) {
    return 'Od $from do $to je $length spánku. Viac ako 14 hodín je vzácnosť: skontroluj čas zaspatia.';
  }

  @override
  String get ciChange => 'Zmeniť';

  @override
  String get ciConfirmSave => 'Áno, uložiť';

  @override
  String get ciAnswersTitle => 'Check-in z dnešného rána';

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
    return 'Zapísaná noc $from – $to, $length v posteli';
  }

  @override
  String ciQualityLine(String answer) {
    return 'kvalita $answer';
  }

  @override
  String ciTypedHr(int bpm) {
    return 'Pokojový tep $bpm úderov/min';
  }

  @override
  String ciTypedHrv(int ms) {
    return 'HRV $ms ms';
  }

  @override
  String ciYouSaid(String answer) {
    return 'Dnes ráno tvoja odpoveď: $answer';
  }

  @override
  String get wlDailyCheckIn => 'Denný check-in';

  @override
  String get wlDailyCheckInHint =>
      'Svalovica, oddýchnutosť, stres: tri ťuknutia každé ráno';

  @override
  String get wlCheckInShown => 'Check-in';

  @override
  String get wlCheckInShownHint => 'Odpovede z dnešného rána';

  @override
  String wlSetUpBody(String store) {
    return 'Zapni to krok za krokom: čo získaš, pripojenie $store, ranný check-in.';
  }

  @override
  String get wlSetUp => 'Nastaviť Wellness';

  @override
  String get wlSetUpNote => 'Skôr nazbierané dáta zostanú, kým ich nevymažeš.';

  @override
  String wlDaysCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dní',
      many: '$count dní',
      few: '$count dni',
      one: '1 deň',
    );
    return '$_temp0';
  }

  @override
  String wlCheckInsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count check-inov',
      many: '$count check-inov',
      few: '$count check-iny',
      one: '1 check-in',
    );
    return '$_temp0';
  }

  @override
  String wlStoredBoth(String days, String checkIns) {
    return 'Uložené: $days a $checkIns';
  }

  @override
  String wlStoredOne(String what) {
    return 'Uložené: $what';
  }

  @override
  String get wgWhatTitle => 'Trénuj podľa svojej regenerácie';

  @override
  String get wgWhatBody =>
      'Sore Today prečíta tvoju noc a tréning a každé ráno ti povie, ako veľmi zabrať.';

  @override
  String get wgWhatToday => 'Pripravenosť a svalovica na obrazovke Dnes';

  @override
  String get wgWhatTodayHint => 'Každé ráno, skôr než začneš trénovať';

  @override
  String get wgWhatLighter =>
      'V slabší deň Dnes ponúkne rovnaké váhy, ľahší tréning alebo ľahšie kardio';

  @override
  String get wgWhatLighterHint => 'Rozhoduješ ty a platí to len pre ten deň';

  @override
  String get wgWhatTab => 'Karta Wellness';

  @override
  String get wgWhatTabHint => 'Spánok, námaha, energia a tvoje trendy';

  @override
  String get wgTurnOn => 'Zapnúť Wellness';

  @override
  String get wgNotNow => 'Teraz nie';

  @override
  String get wgConnectBody =>
      'Hodinky alebo prsteň už tvoj spánok zaznamenávajú. Sore Today ich prečíta a ohodnotí tvoju noc aj ráno.';

  @override
  String get wgReadSleep => 'Spánok';

  @override
  String get wgReadSleepHint => 'Fázy, dĺžka spánku, zaspatie';

  @override
  String get wgReadHeart => 'Variabilita tepu a nočný tep';

  @override
  String get wgReadHeartHint => 'Oproti tvojej vlastnej norme';

  @override
  String get wgReadBody => 'Dýchanie, SpO₂ a teplota';

  @override
  String get wgReadBodyHint => 'Len ako varovanie, nikdy ako plus';

  @override
  String get wgWrites => 'Zapisuje tvoje tréningy a telesnú váhu';

  @override
  String get wgWritesHint => 'Rovnako ako dnešná synchronizácia';

  @override
  String wgConnectNote(String store) {
    return 'Len čítanie. Zostane to v tomto telefóne, ak účtu nepovolíš synchronizáciu. Teraz sa opýta $store.';
  }

  @override
  String get wgCheckInTitle => 'Rob check-in každé ráno';

  @override
  String get wgCheckInBody =>
      'Svalovica, oddýchnutosť, stres: tri rýchle otázky. Toto hodinky necítia.';

  @override
  String get wgCheckInNote =>
      'Nemáš hodinky? Check-in sa opýta aj na časy spánku.';

  @override
  String get wgTurnOnCheckIn => 'Zapnúť';

  @override
  String get wgDoneTitle => 'Wellness je zapnuté';

  @override
  String get wgDoneBody =>
      'Námaha a tréningová záťaž sa odteraz počítajú z tvojich záznamov; noci a check-iny sa ukladajú od dneška.';

  @override
  String get wgConnected => 'Pripojené';

  @override
  String get wgNotConnected => 'Nepripojené';

  @override
  String get wgMorningCheckIn => 'Ranný check-in';

  @override
  String get wgSorenessOnToday => 'Svalovica na obrazovke Dnes';

  @override
  String get wgTabAdded => 'Pridané do lišty kariet';

  @override
  String get wgWhere => 'Čokoľvek z toho zmeníš v Profil → Wellness.';

  @override
  String get wgNewOverline => 'NOVÉ';

  @override
  String get wgNewTitle => 'Nové: Wellness';

  @override
  String get wgNewBody =>
      'Každé ráno tu uvidíš boľavé svaly, denný check-in a na karte Wellness námahu a tréningovú záťaž.';

  @override
  String get wgSetItUp => 'Nastaviť';

  @override
  String get wgNewNote => 'Asi minúta. Neskôr: Profil → Wellness.';

  @override
  String get slGreat => 'Skvelé';

  @override
  String get slGood => 'Dobré';

  @override
  String get slFair => 'Ujde';

  @override
  String get slPoor => 'Slabé';

  @override
  String get slTimeAsleep => 'Dĺžka spánku';

  @override
  String get slEfficiency => 'Efektivita';

  @override
  String get slContinuity => 'Súvislosť';

  @override
  String get slDeepSleep => 'Hlboký spánok';

  @override
  String get slRemSleep => 'REM spánok';

  @override
  String get slDip => 'Pokles tepu';

  @override
  String get slBedtimeConsistency => 'Pravidelnosť zaspávania';

  @override
  String slWeight(String weight) {
    return '× $weight %';
  }

  @override
  String get slDeep => 'Hlboký';

  @override
  String get slRem => 'REM';

  @override
  String get slLight => 'Ľahký';

  @override
  String get slAwake => 'Bdenie';

  @override
  String get slLoggedByYou => 'Zapísané tebou';

  @override
  String slAsleepNeeded(String needed) {
    return 'spánku · treba $needed';
  }

  @override
  String slInBedNeeded(String needed) {
    return 'v posteli · treba $needed';
  }

  @override
  String slTonight(String time) {
    return 'Dnes v noci: $time';
  }

  @override
  String slDebt(String time) {
    return 'Dlh $time';
  }

  @override
  String slOfNeeded(String asleep, String needed) {
    return '$asleep z potrebných $needed';
  }

  @override
  String slInBedOfNeeded(String inBed, String needed) {
    return '$inBed v posteli z potrebných $needed';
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
      other: '$count zobudení',
      many: '$count zobudení',
      few: '$count zobudenia',
      one: '1 zobudenie',
      zero: 'Bez zobudenia',
    );
    return '$_temp0';
  }

  @override
  String slOf(String value, String target) {
    return '$value z $target';
  }

  @override
  String slDipValue(int percent, int day, int night) {
    return '$percent %: $day úderov/min cez deň, $night v noci';
  }

  @override
  String slAsleepAt(String time) {
    return 'Zaspatie o $time';
  }

  @override
  String slInBedAt(String time) {
    return 'V posteli od $time';
  }

  @override
  String slNoUsualBedtime(String at) {
    return '$at. Zvyčajný čas potrebuje 3 noci v týždni';
  }

  @override
  String slAtUsual(String at, String usual) {
    return '$at, zvyčajne $usual';
  }

  @override
  String slAfterUsual(String at, int minutes, String usual) {
    return '$at, o $minutes min neskôr než zvyčajne ($usual)';
  }

  @override
  String slBeforeUsual(String at, int minutes, String usual) {
    return '$at, o $minutes min skôr než zvyčajne ($usual)';
  }

  @override
  String get slMissingStages =>
      'Pre túto noc nie sú zaznamenané fázy, takže hlboký a REM spánok sa vynechávajú.';

  @override
  String get slMissingDip =>
      'Bez tepu z predchádzajúceho dňa sa pokles tepu vynecháva.';

  @override
  String get slMissingBedtime =>
      'Pravidelnosť zaspávania začne, keď budú dáta z 3 z posledných 7 nocí.';

  @override
  String get slMissingRest => 'Ostatné časti sa rátajú viac.';

  @override
  String get slQuality => 'Kvalita';

  @override
  String slYouSaid(int quality) {
    return 'Tvoje hodnotenie: $quality z 5';
  }

  @override
  String get slBedtime => 'Zaspatie';

  @override
  String get slToday => 'Dnes';

  @override
  String slBankShort(String time) {
    return 'za posledných 7 nocí chýba $time';
  }

  @override
  String slBankAhead(String time) {
    return 'za posledných 7 nocí $time navyše';
  }

  @override
  String get slBankEven => 'Za posledných 7 nocí vyrovnané';

  @override
  String get slBankCaption =>
      'Minúty oproti tvojmu cieľu, najnovšie vpravo. Nedávne noci sa rátajú najviac; dlh sa spláca niekoľko nocí.';

  @override
  String slPlus(String time) {
    return '+ $time';
  }

  @override
  String get slYourGoal => 'Tvoj cieľ';

  @override
  String get slForTraining => 'Za tréning toho dňa';

  @override
  String slPoints(int points) {
    String _temp0 = intl.Intl.pluralLogic(
      points,
      locale: localeName,
      other: '$points bodov',
      many: '$points bodu',
      few: '$points body',
      one: '1 bod',
    );
    return '$_temp0';
  }

  @override
  String get slPayingBack => 'Splácanie dlhu';

  @override
  String slQuarterOf(String time) {
    return 'štvrtina z $time';
  }

  @override
  String get slChangeGoal => 'Zmeniť cieľ spánku';

  @override
  String get slLast14 => 'Posledných 14 nocí';

  @override
  String slGoal(String goal) {
    return 'cieľ $goal';
  }

  @override
  String get slBank => 'Spánková banka';

  @override
  String get slNeededTonight => 'Potrebný spánok dnes v noci';

  @override
  String get slNeededAfter => 'Potrebný spánok nasledujúcu noc';

  @override
  String get slStages => 'Fázy';

  @override
  String get slContributors => 'Čo prispieva';

  @override
  String get slLastNight => 'Minulá noc';

  @override
  String get slInfo =>
      'Spánok hodnotí tvoj hlavný spánok na stupnici do 100 oproti tomu, koľko spánku potrebuješ: dĺžka spánku, efektivita, zobudenia, hlboký a REM spánok, o koľko klesol tep a ako blízko zvyčajnému času bolo zaspatie. Noc zapísaná v check-ine sa hodnotí podľa dĺžky, tvojho hodnotenia kvality a času zaspatia.';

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
  String get slChangeNight => 'Zmeniť čas zaspatia alebo zobudenia';

  @override
  String get slLoggedNote =>
      'Bez hodiniek alebo prsteňa nie sú fázy, efektivita ani pokles tepu. Noc zaznamenaná hodinkami vždy nahradí tú, ktorú zapíšeš.';

  @override
  String get slLoggedCaption =>
      'Zapísaná noc sa do potrebného spánku a spánkovej banky ráta rovnako ako zmeraná.';

  @override
  String get slNeedsWatchOrCheckIn => 'Potrebuje hodinky alebo check-in';

  @override
  String get rdOverline => 'PRIPRAVENOSŤ';

  @override
  String get rdHigh => 'Vysoká';

  @override
  String get rdModerate => 'Stredná';

  @override
  String get rdLow => 'Nízka';

  @override
  String get rdFromWatch => 'Z hodiniek';

  @override
  String get rdFromCheckIn => 'Z check-inu';

  @override
  String get rdFromBoth => 'Z hodiniek a check-inu';

  @override
  String get rdLearningNormal => 'Spoznávame tvoju normu';

  @override
  String rdChipHrv(int value) {
    return 'HRV $value';
  }

  @override
  String rdChipNightHr(int value) {
    return 'Nočný tep $value';
  }

  @override
  String rdChipSleep(int score) {
    return 'Spánok $score';
  }

  @override
  String get rdAddFeel => 'Pridaj, ako sa cítiš';

  @override
  String get rdAddFeelBody => 'Tri ťuknutia; Pripravenosť s tým počíta.';

  @override
  String get rdLineBodySignals =>
      'Niekoľko signálov je mimo tvojej normy. Ľahší deň môže pomôcť.';

  @override
  String rdLineLowHard(String name) {
    return 'Pripravenosť je nízka a $name je ťažký tréning.';
  }

  @override
  String get rdLineLow =>
      'Pripravenosť je dnes nízka. Ľahší deň ti môže prospieť.';

  @override
  String get rdLineOverreaching =>
      'Veľmi veľký tréningový týždeň: ďaleko nad tvojím bežným.';

  @override
  String rdLineSleepDebt(String time) {
    return 'Tento týždeň ti chýba $time spánku.';
  }

  @override
  String get rdLineBouncedBack => 'Po dvoch slabších dňoch opäť Vysoká.';

  @override
  String get rdLineModerateHold =>
      'Pripravenosť je trochu nízka. Dnes bude dobré nechať váhy rovnaké.';

  @override
  String rdLineModerate(String name) {
    return 'Pripravenosť je stredná. $name podľa plánu.';
  }

  @override
  String get rdLineModerateCardio =>
      'Pripravenosť je stredná. Kardio podľa plánu.';

  @override
  String get rdLineModerateFree => 'Pripravenosť je stredná. Bežný deň.';

  @override
  String rdLineHigh(String name) {
    return 'Pripravenosť je vysoká. Dobrý deň na $name.';
  }

  @override
  String get rdLineHighFree => 'Pripravenosť je vysoká. Uži si deň.';

  @override
  String get rdLighterTitle => 'Dnes ľahšie?';

  @override
  String get rdRestTitle => 'Dnes voľnejšie?';

  @override
  String get rdLighterBody =>
      'O sériu menej pri cvikoch s tromi a viac, o opakovanie v rezerve viac tam, kde plán určuje RIR, bez pridanej váhy a ľahšie kardio. Len na dnes.';

  @override
  String get rdRestBody =>
      'Dnes si oddýchni, alebo tréning nechaj a uľahči ho. Plán zostáva, ako je.';

  @override
  String get rdGoLighter => 'Uľahčiť';

  @override
  String get rdMoveIt => 'Presunúť';

  @override
  String get rdAsPlanned => 'Trénovať podľa plánu';

  @override
  String get rdRestToday => 'Dnes oddychovať';

  @override
  String rdChoseLighter(String name) {
    return '$name: dnes ľahšie.';
  }

  @override
  String get rdChoseMoved => 'Presunuté na zajtra.';

  @override
  String get rdChoseRestOnly => 'Dnes oddych.';

  @override
  String rdChoseRest(String name) {
    return 'Dnes oddych. $name zostáva v pláne.';
  }

  @override
  String rdLighterNotice(String name) {
    return '$name: na dnes uľahčené';
  }

  @override
  String rdMovedNotice(String name) {
    return '$name: presunuté na zajtra';
  }

  @override
  String get rdRestNotice => 'Deň voľna zapísaný';

  @override
  String get rdCantMove => 'Tento deň sa nedá presunúť na zajtra';

  @override
  String get rdHoldTitle => 'Nechať dnes rovnaké váhy?';

  @override
  String get rdHoldBody =>
      'Pri všetkých cvikoch rovnaké váhy ako minule. Série, opakovania a kardio podľa plánu. Len na dnes.';

  @override
  String get rdKeepWeights => 'Nechať váhy';

  @override
  String get rdCardioTitle => 'Dnes ľahšie kardio?';

  @override
  String rdCardioBody(String name) {
    return '$name v ľahkom tempe (zóna 2) a asi o štvrtinu kratšie. Len na dnes.';
  }

  @override
  String get rdMakeEasier => 'Uľahčiť';

  @override
  String get rdAsPlannedShort => 'Podľa plánu';

  @override
  String get rdNoteLearning => 'Tvoju normu ešte spoznávame.';

  @override
  String get rdNoteCheckIn => 'Z tvojho check-inu.';

  @override
  String rdHeldNotice(String name) {
    return '$name: váhy na dnes nezmenené';
  }

  @override
  String get rdCardioNotice => 'Kardio na dnes uľahčené';

  @override
  String rdChoseHold(String name) {
    return '$name: rovnaké váhy ako minule, len dnes.';
  }

  @override
  String rdChoseCardio(String name) {
    return '$name: dnes voľnejšie.';
  }

  @override
  String get rdHeldChip => 'Váhy nezmenené';

  @override
  String get rdEasierChip => 'Dnes voľnejšie';

  @override
  String get wlGroupTraining => 'Tréning';

  @override
  String get rdApplies => 'Použitie zmien';

  @override
  String get rdAppliesAsk => 'Pýtať sa každý deň';

  @override
  String get rdAppliesAuto => 'Automaticky';

  @override
  String get rdAppliesAutoHint => 'Keď spoznáme tvoju normu';

  @override
  String get rdAppliesSheetBody =>
      'Keď Pripravenosť navrhne rovnaké váhy alebo ľahší tréning.';

  @override
  String get rdAppliesAskBody =>
      'Obrazovka Dnes sa opýta raz; vyberieš si. Platí to len v ten deň.';

  @override
  String get rdAppliesAutoBody =>
      'Použije sa, keď začneš prvý tréning dňa, s možnosťou Vrátiť. Až keď spoznáme tvoju normu (21 nocí); dovtedy sa Dnes pýta.';

  @override
  String rdWorkoutHold(int score) {
    return 'Pripravenosť $score · dnes rovnaké váhy ako minule.';
  }

  @override
  String rdWorkoutLighter(int score) {
    return 'Pripravenosť $score · dnes ľahšie: o sériu menej, bez pridanej váhy.';
  }

  @override
  String get rdWorkoutHoldPlain => 'Dnes rovnaké váhy ako minule.';

  @override
  String get rdWorkoutLighterPlain =>
      'Dnes ľahšie: o sériu menej, bez pridanej váhy.';

  @override
  String rdWorkoutEasier(int score) {
    return 'Pripravenosť $score · dnes ľahšie kardio: zóna 2, asi o štvrtinu kratšie.';
  }

  @override
  String get rdWorkoutEasierPlain =>
      'Dnes ľahšie kardio: zóna 2, asi o štvrtinu kratšie.';

  @override
  String rdEasedIntervals(int rounds, String work, String main, int zone) {
    return 'Dnes ľahšie kardio: namiesto intervalov $rounds × $work rovnomerne $main v zóne $zone.';
  }

  @override
  String rdEasedShorter(int zone, String after, String before) {
    return 'Dnes ľahšie kardio: zóna $zone, $after namiesto $before.';
  }

  @override
  String rdEasedWhy(int score, String change) {
    return 'Pripravenosť $score · $change';
  }

  @override
  String rdEasedTitle(int zone) {
    return 'Rovnomerne · zóna $zone';
  }

  @override
  String get rdKeepOriginal => 'Nechať pôvodné';

  @override
  String rdAutoHeldNotice(String name, int score) {
    return '$name: Pripravenosť $score, váhy nezmenené';
  }

  @override
  String rdAutoLighterNotice(String name, int score) {
    return '$name: Pripravenosť $score, uľahčené';
  }

  @override
  String rdAutoEasierNotice(String name, int score) {
    return '$name: Pripravenosť $score, ľahšie kardio';
  }

  @override
  String get rdLighterChip => 'Dnes ľahšie';

  @override
  String rdSubtitle(String date, String from, String to) {
    return '$date · minulá noc $from – $to';
  }

  @override
  String get rdWentIntoIt => 'Čo sa do toho ráta';

  @override
  String get rdPartHrv => 'Variabilita tepu';

  @override
  String get rdPartNightHr => 'Nočný tep';

  @override
  String get rdPartSleep => 'Spánok';

  @override
  String get rdPartBody => 'Telo';

  @override
  String rdWeight(int percent) {
    return '× $percent %';
  }

  @override
  String get rdPts => 'b.';

  @override
  String rdAdds(String points) {
    return 'pridáva $points';
  }

  @override
  String rdHrvValue(int ms, String kind, int low, int high) {
    return '$ms ms $kind · norma $low–$high ms';
  }

  @override
  String rdHrValue(int bpm, int low, int high) {
    return '$bpm úderov/min · norma $low–$high úderov/min';
  }

  @override
  String get rdTyped => 'zadané';

  @override
  String rdSleepValue(int score, String band) {
    return 'Skóre spánku $score · $band';
  }

  @override
  String rdBodyValue(int rested, int soreness, int stress) {
    return 'Check-in: oddýchnutosť $rested, svalovica $soreness, stres $stress';
  }

  @override
  String get rdChange => 'Zmeniť';

  @override
  String get rdLeftOut => 'vynechané';

  @override
  String get rdNoHrvShared => 'Tvoje zariadenie nezdieľa HRV';

  @override
  String get rdNoHeart => 'Z minulej noci chýbajú dáta o srdci';

  @override
  String get rdCheckInOff => 'Denný check-in je vypnutý';

  @override
  String get rdNoCheckIn => 'Pre tento deň nie je check-in';

  @override
  String get rdNoSleepScore => 'Z minulej noci chýba skóre spánku';

  @override
  String rdTotalPlain(String exact) {
    return '$exact, bez varovaní';
  }

  @override
  String rdTotalMinus(String exact, String off) {
    return '$exact – $off';
  }

  @override
  String rdPenaltyLine(String points, int strain) {
    return '$points dole za včerajšiu Námahu $strain, lebo chýbajú dáta o srdci.';
  }

  @override
  String get rdWarnings => 'Varovania';

  @override
  String rdWarningsOff(String points) {
    return '–$points b.';
  }

  @override
  String get rdNoneLastNight => 'Minulú noc žiadne';

  @override
  String get rdNoneBody =>
      'Dýchanie, teplota a SpO₂ zostali v tvojej norme. Varovania body len uberajú.';

  @override
  String rdBreathing(String value) {
    return 'Dýchanie $value/min';
  }

  @override
  String rdTemperatureAbove(String value) {
    return 'Teplota $value °C nad tvojím priemerom';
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
  String get rdNoHrvNote =>
      'Podľa tepu a spánku. Tvoje zariadenie nezdieľa HRV.';

  @override
  String get rdLast30 => 'Posledných 30 dní';

  @override
  String rdAverage(int score) {
    return 'priemer $score';
  }

  @override
  String get rdLegendHigh => 'Vysoká 67+';

  @override
  String get rdLegendModerate => 'Stredná 34–66';

  @override
  String get rdLegendLow => 'Nízka pod 34';

  @override
  String get rdNoScore =>
      'Pre tento deň nie je Pripravenosť. Potrebuje dáta o srdci z niekoľkých týždňov nocí, alebo ranný check-in.';

  @override
  String get rdInfo =>
      'Pripravenosť hovorí, ako je dnes ráno tvoje telo zregenerované oproti tvojej vlastnej norme, od 1 do 100: variabilita tepu, nočný tep, skóre spánku z minulej noci a check-in, každé so svojou váhou. Dýchanie, teplota a SpO₂ mimo normy body uberajú; nikdy nejde o lekársku radu.';

  @override
  String rdTodaysRange(int low, int high) {
    return 'Dnešný rozsah $low–$high';
  }

  @override
  String rdTodaysRangeUpTo(int high) {
    return 'Dnešný rozsah do $high';
  }

  @override
  String rdPlanInRange(int strain) {
    return 'Plán: asi $strain · v rozsahu';
  }

  @override
  String rdPlanAbove(int strain) {
    return 'Plán: asi $strain · nad dnešným rozsahom';
  }

  @override
  String rdPlanUnder(int strain) {
    return 'Plán: asi $strain · pod rozsahom';
  }

  @override
  String rdPlanPlain(int strain) {
    return 'Dnešný plán: asi $strain';
  }

  @override
  String get rdLinePushingNotRecovering =>
      'Veľký týždeň a regenerácia za ním zaostáva.';

  @override
  String get rdLineOverreachingNotRecovering =>
      'Ďaleko nad bežným týždňom a regenerácia za ním zaostáva.';

  @override
  String get rdOnToday => 'Pripravenosť';

  @override
  String get rdOnTodayHint => 'Alebo karta check-inu, kým neodpovieš';

  @override
  String get rdAdjusts => 'Pripravenosť upravuje tréning';

  @override
  String get rdAdjustsHint =>
      'V slabší deň ponúkne rovnaké váhy alebo ľahší tréning';

  @override
  String get enEnergy => 'Energia';

  @override
  String get enNeeds => 'Potrebuje Pripravenosť a čas zobudenia';

  @override
  String get enCheckInAndStress => 'Check-in a stres';

  @override
  String get enCheckInAndStressHint =>
      'Odpovede z dnešného rána a krivka stresu';

  @override
  String get enEstimate => 'Odhad';

  @override
  String get enNow => 'teraz';

  @override
  String get enByTonight => 'do večera';

  @override
  String enCaption(int readiness, String bedtime) {
    return 'Začína na Pripravenosti $readiness. Do večera: po odcvičenom aj ešte naplánovanom tréningu, v tvojom zvyčajnom čase zaspatia, $bedtime.';
  }

  @override
  String enCaptionDone(int readiness, String bedtime) {
    return 'Začína na Pripravenosti $readiness. Do večera: po doterajšej dnešnej aktivite, v tvojom zvyčajnom čase zaspatia, $bedtime.';
  }

  @override
  String enCaptionNoBedtime(int readiness) {
    return 'Začína na Pripravenosti $readiness. Do večera sa ukáže, keď 3 noci dajú zvyčajný čas zaspatia.';
  }

  @override
  String get enInfoIntro =>
      'Odhad toho, koľko ti práve zostáva v nádrži. Deň začína na tvojej Pripravenosti a klesá pre štyri veci:';

  @override
  String get enInfoReadiness => 'Dnešná ranná Pripravenosť';

  @override
  String get enInfoReadinessSub => 'začiatok';

  @override
  String get enInfoTraining => 'Doterajší tréning';

  @override
  String enInfoTrainingSub(int strain) {
    return 'Námaha $strain × 0,45';
  }

  @override
  String get enInfoStress => 'Stres';

  @override
  String enInfoStressSub(int answer) {
    return 'odpoveď $answer: body uberá až od 3';
  }

  @override
  String get enInfoStressNone => 'dnes bez check-inu: nič sa neubralo';

  @override
  String get enInfoAwake => 'Hodiny hore';

  @override
  String enInfoAwakeSub(String hours) {
    return '$hours h: 2,5 za hodinu po prvých 8';
  }

  @override
  String enInfoNow(String time) {
    return 'Teraz, $time';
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
    return 'Do večera je rovnaký výpočet v tvojom zvyčajnom čase zaspatia, $bedtime, s Námahou za to, čo je odcvičené a čo je ešte v pláne: Námaha $strain, teda $value.';
  }

  @override
  String enInfoTonightDone(String bedtime, int strain, int value) {
    return 'Do večera je rovnaký výpočet v tvojom zvyčajnom čase zaspatia, $bedtime, s Námahou za doterajšiu dnešnú aktivitu: Námaha $strain, teda $value.';
  }

  @override
  String get enInfoTonightNone =>
      'Do večera je rovnaký výpočet v tvojom zvyčajnom čase zaspatia. Potrebuje aspoň 3 noci s časom zaspatia.';

  @override
  String get enInfoFoot => 'Odhad, nie meranie.';

  @override
  String get enGotIt => 'Rozumiem';

  @override
  String get enInfoLabel => 'O Energii';

  @override
  String get stTitle => 'Stres, 14 dní';

  @override
  String stAverage(String value) {
    return 'priemer $value · 1 pokoj, 5 veľký stres';
  }

  @override
  String get stToday => 'Dnes';

  @override
  String stChartLabel(int count, String average) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Stres za 14 dní: $count odpovedí, priemer $average',
      many: 'Stres za 14 dní: $count odpovedí, priemer $average',
      few: 'Stres za 14 dní: $count odpovede, priemer $average',
      one: 'Stres za 14 dní: 1 odpoveď, priemer $average',
    );
    return '$_temp0';
  }

  @override
  String get enNeedsCheckIn => 'Potrebuje check-in';

  @override
  String get bmRestingHr => 'Pokojový tep';

  @override
  String get bmHrvTitle => 'Variabilita tepu';

  @override
  String get bmBreathingTitle => 'Dychová frekvencia';

  @override
  String get bmTyped => 'zadané';

  @override
  String get bmLogged => 'zapísané';

  @override
  String get bmFromCheckIn => 'Zadané v rannom check-ine';

  @override
  String bmSubHrv(String kind) {
    return '$kind, počas spánku';
  }

  @override
  String get bmSubResting => 'Pokojový tep zo zdravotných dát';

  @override
  String get bmSubNight => 'Počas spánku';

  @override
  String get bmSubTemperatureDeviation =>
      'Počas spánku, oproti vlastnej norme zariadenia';

  @override
  String get bmSubAsleep => 'Hlavný spánok každej noci';

  @override
  String get bmSubHealthStore => 'Zo zdravotných dát';

  @override
  String get bmAboutTitle => 'O tomto čísle';

  @override
  String get bmAboutHrv =>
      'HRV sa z noci na noc mení podľa spánku, tréningu, cestovania a stresu; trend povie viac než jedna noc. Apple Health zaznamenáva SDNN a Android RMSSD, preto ho porovnávaj len so svojím.';

  @override
  String get bmAboutNightHr =>
      'Tvoj priemerný tep v spánku, alebo pokojový tep, keď ho noc nemá. Pár úderov nad normou často znamená ťažký deň, neskoré jedlo alebo krátku noc.';

  @override
  String get bmAboutBreathing =>
      'Počet dychov za minútu v spánku, u väčšiny ľudí stále číslo. Noc výrazne nad normou povie viac než číslo samo.';

  @override
  String get bmAboutSpo2 =>
      'Koľko kyslíka nesie krv v spánku, ako ho merajú hodinky. Z noci na noc sa mení málo, preto ho porovnávaj s vlastnou normou.';

  @override
  String get bmAboutTemperature =>
      'Tvoja teplota v spánku, ako ju merajú hodinky. Malé zmeny oproti vlastnej norme povedia viac než číslo samo.';

  @override
  String get bmAboutAsleep =>
      'Dĺžka hlavného spánku každej noci, z hodiniek alebo z noci, ktorú zapíšeš. Označí sa len pod 90 % spánku, ktorý bol v tú noc potrebný.';

  @override
  String get bmAboutVo2max =>
      'Odhad tvojej aeróbnej kondície, ktorý hodinky robia z chôdze, behov a tepu. Mení sa pomaly, počas týždňov kardia.';

  @override
  String get bmAboutSteps =>
      'Kroky každého dňa podľa zdravotných dát. Dni sa veľmi líšia, takže priemer povie viac než jeden deň.';

  @override
  String get bmAboutActiveEnergy =>
      'Energia spálená pohybom, bez pokojovej, podľa zdravotných dát. Dni sa veľmi líšia, takže priemer povie viac než jeden deň.';

  @override
  String bmSevenDay(String value) {
    return '7 dní: $value';
  }

  @override
  String bmNeeded(String value) {
    return 'treba $value';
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
      other: 'Zatiaľ bez normy · $nights zo 7 dní',
      many: 'Zatiaľ bez normy · $nights zo 7 dní',
      few: 'Zatiaľ bez normy · $nights zo 7 dní',
      one: 'Zatiaľ bez normy · 1 zo 7 dní',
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
      few: '$count dni',
      one: '1 deň',
    );
    return '$_temp0';
  }

  @override
  String bmSpanMonths(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count mesiacov',
      many: '$count mesiacov',
      few: '$count mesiace',
      one: '1 mesiac',
    );
    return '$_temp0';
  }

  @override
  String get bmNoValues => 'V tomto rozsahu nie sú žiadne hodnoty.';

  @override
  String get bmLatest => 'posledná';

  @override
  String get bmAverage => 'priemer';

  @override
  String get bmLowest => 'najnižšia';

  @override
  String get bmHighest => 'najvyššia';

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
          '$count dní s hodnotou, priemer $average, najnižšia $lowest, najvyššia $highest',
      many:
          '$count dní s hodnotou, priemer $average, najnižšia $lowest, najvyššia $highest',
      few:
          '$count dni s hodnotou, priemer $average, najnižšia $lowest, najvyššia $highest',
      one:
          '1 deň s hodnotou, priemer $average, najnižšia $lowest, najvyššia $highest',
    );
    return '$_temp0';
  }

  @override
  String get bmLegendWeek =>
      'Jeden stĺpec za týždeň: priemer jeho dní, týždne počítané späť od posledného';

  @override
  String get bmLegendNormal =>
      'Tvoja norma v daný deň: priemer ± 1 smer. odch. z predchádzajúcich 60 dní';

  @override
  String get bmLegendNeeded => 'Od 90 % spánku potrebného v tú noc';

  @override
  String get bmLegendWorse => 'Mimo normy, na horšej strane';

  @override
  String bmSevenDayAverage(String value) {
    return 'priemer 7 dní $value';
  }

  @override
  String get bmInRange => 'V tvojej norme';

  @override
  String get bmBelowNormal => 'Pod tvojou normou';

  @override
  String get bmAboveNormal => 'Nad tvojou normou';

  @override
  String get bmEnoughSleep => 'Dosť spánku';

  @override
  String get bmShortOfSleep => 'Menej spánku, než treba';

  @override
  String get baTitle => 'Biologický vek';

  @override
  String get baEstimate => 'Odhad';

  @override
  String get baSubtitle => 'Odhad podľa spánku, srdca a tréningových návykov';

  @override
  String get baYears => 'rokov';

  @override
  String get baYr => 'r.';

  @override
  String baYourAge(int age) {
    return 'tvoj vek $age';
  }

  @override
  String baUnderAge(String gap, int age) {
    return '$gap r. pod tvojím vekom ($age)';
  }

  @override
  String baOverAge(String gap, int age) {
    return '$gap r. nad tvojím vekom ($age)';
  }

  @override
  String baSameAsAge(int age) {
    return 'rovnaký ako tvoj vek ($age)';
  }

  @override
  String get baCardFoot =>
      'Podľa spánku, srdca a tréningových návykov za posledných 30 dní.';

  @override
  String baTooLittle(int nights, int needed) {
    String _temp0 = intl.Intl.pluralLogic(
      nights,
      locale: localeName,
      other:
          'Na odhad je zatiaľ málo dát: $nights z $needed dní s hodnotou spánku.',
      many:
          'Na odhad je zatiaľ málo dát: $nights z $needed dní s hodnotou spánku.',
      few:
          'Na odhad je zatiaľ málo dát: $nights z $needed dní s hodnotou spánku.',
      one: 'Na odhad je zatiaľ málo dát: 1 z $needed dní s hodnotou spánku.',
      zero:
          'Na odhad je zatiaľ málo dát: potrebuje dni s hodnotou spánku, celkom $needed.',
    );
    return '$_temp0';
  }

  @override
  String get baNeedsBirthYear =>
      'Potrebuje rok narodenia. Pridaj ho tam, kde nastavuješ tepové zóny.';

  @override
  String get baNeedsBirthYearBody =>
      'Potrebuje rok narodenia. Pridaj ho v Profile, v časti Telo.';

  @override
  String get baNeedsBirthYearShort => 'Potrebuje rok narodenia';

  @override
  String get baAddBirthYear => 'Pridať rok narodenia';

  @override
  String baHabitsRead(String gap) {
    return 'Výsledok tvojich návykov: $gap.';
  }

  @override
  String baBuiltFrom(String nights, String heart, String checkIns) {
    return 'Z posledných 30 dní: $nights, $heart, $checkIns; tréning za posledných 14 dní.';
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
      other: '$count dní dát o srdci',
      many: '$count dní dát o srdci',
      few: '$count dni dát o srdci',
      one: '1 deň dát o srdci',
    );
    return '$_temp0';
  }

  @override
  String baCheckIns(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count check-inov',
      many: '$count check-inov',
      few: '$count check-iny',
      one: '1 check-in',
    );
    return '$_temp0';
  }

  @override
  String get baWhatMoves => 'Čo ho mení';

  @override
  String get baWillUse => 'Čo sa použije';

  @override
  String get baLeftOut => 'vynechané';

  @override
  String get baActivity => 'Aktivita';

  @override
  String get baStrength => 'Silový tréning';

  @override
  String get baStress => 'Stres';

  @override
  String baSleepInput(String hours) {
    return '$hours h za noc';
  }

  @override
  String baSleepInRange(String hours) {
    return '$hours h za noc, medzi 7 a 9';
  }

  @override
  String baHeartInput(String bpm) {
    return '$bpm úderov/min, priemer 30 dní';
  }

  @override
  String baHrvInput(String ms, String expected, int age) {
    return '$ms ms oproti očakávaným $expected vo veku $age';
  }

  @override
  String baActivityInput(String minutes) {
    return '$minutes min tréningu za týždeň';
  }

  @override
  String baStrengthInput(String days) {
    return 'Dni posilňovania v týždni: $days';
  }

  @override
  String get baStrengthOne => '1 deň posilňovania v týždni';

  @override
  String get baStrengthNone => 'Za posledných 14 dní žiadne posilňovanie';

  @override
  String baStressInput(String value) {
    return 'Priemer check-inov $value';
  }

  @override
  String get baNeedsSleep => 'Potrebuje 7 nocí z hodiniek alebo check-inu';

  @override
  String get baNeedsHeart =>
      'Potrebuje hodinky alebo pokojový tep zadaný v check-ine';

  @override
  String get baNeedsHrv => 'Potrebuje hodinky alebo HRV zadané v check-ine';

  @override
  String get baNeedsStress => 'Potrebuje check-in';

  @override
  String get baNotEnough => 'Na odhad je zatiaľ málo dát';

  @override
  String baNotEnoughBody(int needed, int have) {
    String _temp0 = intl.Intl.pluralLogic(
      have,
      locale: localeName,
      other:
          'Potrebuje dni s hodnotou spánku, aspoň $needed. Zatiaľ máš $have.',
      many: 'Potrebuje dni s hodnotou spánku, aspoň $needed. Zatiaľ máš $have.',
      few: 'Potrebuje dni s hodnotou spánku, aspoň $needed. Zatiaľ máš $have.',
      one: 'Potrebuje dni s hodnotou spánku, aspoň $needed. Zatiaľ máš 1.',
      zero:
          'Potrebuje dni s hodnotou spánku, aspoň $needed. Zatiaľ nemáš žiadny: pripoj zdravotné dáta alebo zapíš noc v rannom check-ine.',
    );
    return '$_temp0';
  }

  @override
  String get baCheckInEachMorning => 'Rob check-in každé ráno';

  @override
  String get baNotMedical =>
      'Nie je to lekársky údaj. Ukazuje, ako sa menia tvoje návyky; o tvojom zdraví nič nehovorí.';

  @override
  String get baInfo =>
      'Tvoj vek podľa kalendára plus alebo mínus pár rokov za každý návyk: spánok, pokojový tep, HRV na tvoj vek, minúty tréningu, dni posilňovania a stres z check-inov, najviac 12 rokov na obe strany. Je to odhad z návykov posledných týždňov, nie meranie.';

  @override
  String get accountWhatSyncs => 'Čo sa synchronizuje';

  @override
  String get accountWhatSyncsBody =>
      'Keď máš prihlásený účet: tréningy vrátane tepu z kardia, rutiny, programy, plány, cviky, gymy, poznámky, nastavenia, rok narodenia, telesná váha a miery.';

  @override
  String accountWhatSyncsHealth(String covers) {
    return 'Len ak to zapneš: zdravotné dáta. $covers.';
  }

  @override
  String get accountHealthSync => 'Synchronizovať zdravotné dáta';

  @override
  String get accountHealthSyncCovers =>
      'Spánok, tep, HRV, dýchanie, okysličenie krvi, teplota, kroky, aktívna energia, VO₂ max, skóre a check-iny';

  @override
  String get accountHealthAskTitle => 'Synchronizovať aj zdravotné dáta?';

  @override
  String accountHealthAskBody(String store) {
    return 'Tvoje ďalšie zariadenia a web ich potom môžu zobraziť. Ide o spánok, tep, HRV, dýchanie, okysličenie krvi, teplotu, kroky, aktívnu energiu a VO₂ max zo zdroja $store, tvoje skóre a ranné check-iny; ukladajú sa do tvojho účtu. Kedykoľvek to zmeníš v Profile.';
  }

  @override
  String get accountHealthAskNo => 'Nechať v tomto telefóne';

  @override
  String get accountHealthOffTitle => 'Zdravotné dáta sa už nesynchronizujú';

  @override
  String get accountHealthOffBody =>
      'Čo už v tvojom účte je, tam zostane. Vymažeš to v Profil → Wellness ťuknutím na Vymazať dáta Wellness. Vymaže sa to aj v tomto telefóne.';

  @override
  String get accountHealthOffOpen => 'Prejsť na Wellness';

  @override
  String get fcRow => 'Zameranie appky';

  @override
  String get fcWorkouts => 'Tréningy';

  @override
  String get fcWorkoutsAndWellness => 'Tréningy + Wellness';

  @override
  String get fcWellness => 'Wellness';

  @override
  String get fcSheetBody =>
      'Zmení, čo appka ukazuje. Tvoje dáta zostanú, ako sú.';

  @override
  String get fcCurrent => 'Aktuálny';

  @override
  String get fcWorkoutsHint =>
      'Plánuj a zapisuj tréning: programy, rutiny, pokrok.';

  @override
  String get fcWorkoutsPrograms => 'Programy s týždňami a cieľmi RIR';

  @override
  String get fcWorkoutsSmart => 'Smart tréningy pre tvoj gym';

  @override
  String get fcWorkoutsProgress => 'Pokrok a rekordy';

  @override
  String get fcAlsoWellness => 'Sledovať aj spánok a regeneráciu';

  @override
  String get fcAlsoWellnessHint =>
      'Pripravenosť, spánok a energia z hodiniek alebo ranného check-inu. Pridá kartu Wellness.';

  @override
  String get fcKeepWellness => 'Nechať kartu Wellness';

  @override
  String get fcKeepWellnessHint =>
      'Pripravenosť, spánok a trendy zostanú ako teraz.';

  @override
  String get fcWellnessHint =>
      'Spánok, pripravenosť a energia každý deň, bez zapisovania tréningov.';

  @override
  String get fcWellnessSleep => 'Spánok a čas zaspatia';

  @override
  String get fcWellnessReadiness => 'Pripravenosť z HRV a tepu';

  @override
  String get fcWellnessCheckIn => 'Ranný check-in na 3 ťuknutia';

  @override
  String get fcSwitch => 'Prepnúť';

  @override
  String get fcConfirmTitle => 'Prepnúť na Wellness?';

  @override
  String get fcConfirmBody =>
      'Karty Tréningy a Pokrok sa skryjú. Tvoje tréningy, rutiny, programy a história zostanú uložené a ďalej sa synchronizujú. Kedykoľvek prepneš späť, všetko bude na svojom mieste.';

  @override
  String get fcConfirmNothingDeleted => 'Nič sa nevymaže.';

  @override
  String get fcBusyTitle => 'Tréning už prebieha';

  @override
  String get fcBusyBody =>
      'Najprv dokonči alebo zahoď rozrobený tréning: patrí do kariet, ktoré by sa skryli.';

  @override
  String get fcBusyOpen => 'Otvoriť tréning';

  @override
  String get fcBusyClose => 'Zavrieť';

  @override
  String get fcWellnessIsFocus => 'Appka je zameraná na Wellness';

  @override
  String get fcWellnessIsFocusHint =>
      'Vždy zapnuté, kým je appka zameraná na Wellness';

  @override
  String get fcChange => 'Zmeniť';

  @override
  String get fcBodyGroup => 'Telo';

  @override
  String get fcBodyWeight => 'Telesná váha a miery';

  @override
  String get fcBodyWeightNone => 'Zatiaľ žiadne váženia';

  @override
  String get obWelcomeName => 'Sore Today';

  @override
  String get obWelcomeLine =>
      'Trénuj, oddychuj a regeneruj podľa vlastných čísel.';

  @override
  String get obGetStarted => 'Prvé kroky';

  @override
  String get obFocusTitle => 'Čo chceš od Sore Today?';

  @override
  String get obFocusNote => 'Kedykoľvek to zmeníš v Profile.';

  @override
  String get obConnectWellnessBody =>
      'Sore Today číta tvoj spánok, tep, HRV a aktivitu. Nič sa nezapisuje späť.';

  @override
  String get obReadSleep => 'Spánok';

  @override
  String get obReadSleepHint => 'Fázy, čas zaspatia a zobudenia';

  @override
  String get obReadHeart => 'Tep a HRV';

  @override
  String get obReadHeartHint => 'Pripravenosť oproti tvojej vlastnej norme';

  @override
  String get obReadActivity => 'Kroky a tréningy';

  @override
  String get obReadActivityHint => 'Aktivita na obrazovke Dnes, Námaha';

  @override
  String get obReadBody => 'Dýchanie, kyslík, teplota';

  @override
  String get obReadBodyHint => 'Včasné varovania, ak ich hodinky zaznamenávajú';

  @override
  String get obConnectNote =>
      'Raz sa načíta posledných 90 dní, takže tvoje čísla začnú s históriou.';

  @override
  String get obCheckInWellnessBody =>
      'Tri rýchle otázky. Bez hodiniek pridaj aj čas zaspatia: Sore Today pozná tvoju noc práve z check-inu.';

  @override
  String get obSleepGoalTitle => 'Tvoj cieľ spánku';

  @override
  String get obSleepGoalBody =>
      'Určuje, koľko spánku potrebuješ a kedy ísť večer spať.';

  @override
  String get obSleepGoalSteps => '6 až 10 hodín, po 15 minútach';

  @override
  String get obSleepGoalNote =>
      'Ťažké dni potrebu trochu zvyšujú, takže niektoré noci chcú viac než cieľ.';

  @override
  String get obSleepGoalLess => 'Menej spánku';

  @override
  String get obSleepGoalMore => 'Viac spánku';

  @override
  String get obReadyTitle => 'Hotovo, môžeš začať';

  @override
  String get obReadyBody => 'Čo sa kedy doplní.';

  @override
  String get obReadyReading => 'Načítava sa 90 dní dát o spánku a srdci';

  @override
  String get obReadyReadingHint => 'Zatiaľ môžeš pokračovať';

  @override
  String get obReadyRead => 'Načítaných 90 dní dát o spánku a srdci';

  @override
  String get obReadyReadHint => 'Tvoja história je tu';

  @override
  String get obReadyHealth => 'Dáta o spánku a srdci';

  @override
  String get obReadyCheckIn => 'Prvý check-in zajtra ráno';

  @override
  String get obReadyCheckInHint => 'Alebo hneď, na zápis minulej noci';

  @override
  String get obReadyNormal => 'Spoznať tvoju normu trvá asi týždeň';

  @override
  String get obReadyNormalHint =>
      'Pripravenosť ťa porovnáva s tvojimi vlastnými hodnotami, od 7 nocí';

  @override
  String get obOpenToday => 'Otvoriť Dnes';

  @override
  String get wlSyncHintWellness =>
      'Číta dáta o spánku, srdci a aktivite; skôr než niečo zapíše späť, opýta sa';

  @override
  String get wtFirstTitle => 'Tvoje prvé ráno je zajtra';

  @override
  String get wtFirstBodyWatch => 'Vezmi si na noc hodinky. Čo sa kedy doplní:';

  @override
  String get wtCheckInNow => 'Urobiť check-in teraz';

  @override
  String get wtNoNightTitle => 'Minulá noc tu ešte nie je';

  @override
  String wtNoNightBodyWatch(String store) {
    return 'Doplní sa, keď sa hodinky synchronizujú s $store.';
  }

  @override
  String get wtNoNightBodyCheckIn =>
      'Urob check-in, zapíš minulú noc a dostaneš dnešné číslo.';

  @override
  String get wtSetupEyebrow => 'Prvé kroky';

  @override
  String get wtSetupTitle => 'Vyber, ako sa Sore Today dozvie o tvojom dni';

  @override
  String get wtSetupBody => 'Stačí jedno. Oboje dá najúplnejší obraz.';

  @override
  String wtSetupConnect(String store) {
    return 'Pripojiť $store';
  }

  @override
  String get wtSetupConnectHint =>
      'Spánok, tep, HRV a kroky z hodiniek alebo telefónu';

  @override
  String get wtSetupCheckIn => 'Zapnúť ranný check-in';

  @override
  String get wtSetupCheckInHint =>
      'Tri ťuknutia denne, bez hodiniek aj čas zaspatia';

  @override
  String get wtFeelTitle => 'Ako sa dnes ráno cítiš?';

  @override
  String get wtFeelBody => 'Tri ťuknutia. Číslo sa prepočíta.';

  @override
  String get wtFactSleep => 'Spánok';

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
  String get wtFactNightHr => 'Nočný tep';

  @override
  String wtFactNightHrValue(int value) {
    return '$value úderov/min';
  }

  @override
  String get wtFactRested => 'Oddýchnutosť';

  @override
  String get wtFactStress => 'Stres';

  @override
  String get wtLineBodySignals =>
      'Telo hlási únavu. Dnes zvoľni a choď skoro spať.';

  @override
  String get wtLineLow =>
      'Nízka pripravenosť. Najviac pomôže ľahký deň a ísť skoro spať.';

  @override
  String get wtLineOverreaching =>
      'Máš za sebou veľký týždeň. Dnes má prednosť regenerácia.';

  @override
  String wtLineSleepDebt(String time) {
    return 'Chýba ti spánok. Skús byť v posteli do $time.';
  }

  @override
  String get wtLineSleepDebtNoTime =>
      'Chýba ti spánok. Najviac pomôže ísť skoro spať.';

  @override
  String get wtLineBouncedBack => 'Opäť vysoká. Dobrý deň na väčšie úsilie.';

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
    return 'dlh $time';
  }

  @override
  String get wtTonightNoDebt => 'bez spánkového dlhu';

  @override
  String get wtActivity => 'Dnešná aktivita';

  @override
  String get wtSteps => 'Kroky';

  @override
  String get wtActiveEnergy => 'Aktívna energia';

  @override
  String get wtKcal => 'kcal';

  @override
  String wtStrainSoFar(int value) {
    return 'Námaha $value';
  }

  @override
  String get wtLogActivity => 'Zapísať aktivitu';

  @override
  String get wtBody => 'Telo';

  @override
  String get wtSoreness => 'Svalovica';

  @override
  String get wtYourCheckIn => 'tvoj check-in';

  @override
  String get wtBodyWeight => 'Telesná váha';

  @override
  String get wtNoWeight => 'Zatiaľ bez váženia';

  @override
  String get wtWeek => 'Tento týždeň';

  @override
  String get wtWeekKey => 'Bodka: Pripravenosť · číslo: hodiny spánku';

  @override
  String get wtConnectTitle => 'Zmerané dáta o spánku a srdci';

  @override
  String wtConnectBody(String store) {
    return 'Pripoj $store a pridaj fázy spánku, HRV a kroky z hodiniek alebo telefónu.';
  }

  @override
  String get wtConnect => 'Pripojiť';

  @override
  String get wtNotNow => 'Teraz nie';

  @override
  String get wtOpenTitle => 'Tréning je ešte otvorený';

  @override
  String wtOpenBody(String name) {
    return '$name beží. Ukonči ho, nech sa uloží do histórie; v zameraní Wellness sú tréningy skryté.';
  }

  @override
  String get wtTrackLive => 'Sleduj naživo v zameraní Tréningy';

  @override
  String get wtTonightSetting => 'Dnes v noci';

  @override
  String get wtTonightSettingHint =>
      'Tvoj čas zaspatia a spánkový dlh na dnešnú noc';

  @override
  String get wtActivitySetting => 'Dnešná aktivita';

  @override
  String get wtActivitySettingHint =>
      'Kroky, aktívna energia a dnešné tréningy';

  @override
  String get wtrOverline => 'Trendy a história';

  @override
  String wtrAverageDays(int days) {
    return 'Priemer za $days dní';
  }

  @override
  String wtrAverageMonths(int months) {
    return 'Priemer za $months mes.';
  }

  @override
  String wtrNormal(int low, int high) {
    return 'norma $low–$high';
  }

  @override
  String get wtrNoneInRange => 'V tomto rozsahu nie sú žiadne dni';

  @override
  String get wtrOneDay => 'Čiara začne druhým dňom';

  @override
  String get wtrSleepScore => 'Skóre spánku';

  @override
  String wtrActiveDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count aktívnych dní',
      many: '$count aktívnych dní',
      few: '$count aktívne dni',
      one: '1 aktívny deň',
      zero: 'Bez tréningu',
    );
    return '$_temp0';
  }

  @override
  String get wtrSleepTiming => 'Časy spánku';

  @override
  String get wtrSleepTimingDetail => 'od zaspatia po zobudenie';

  @override
  String wtrAsleepAgainst(String asleep, String needed) {
    return '$asleep spánku · treba $needed';
  }

  @override
  String get wtrNoNights => 'V tomto rozsahu nie sú žiadne noci';

  @override
  String wtrBedtimeSpread(int minutes) {
    return 'Zaspatie ±$minutes min';
  }

  @override
  String wtrWakeSpread(int minutes) {
    return 'Zobudenie ±$minutes min';
  }

  @override
  String wtrBankShort(String time) {
    return 'V banke chýba $time';
  }

  @override
  String wtrBankAhead(String time) {
    return 'V banke je $time navyše';
  }

  @override
  String get wtrBankEven => 'Banka vyrovnaná';

  @override
  String get wtrCheckIn => 'Check-in';

  @override
  String get wtrCheckInDetail => '1 = nízke · 5 = vysoké';

  @override
  String get wtrBodyNote => 'Váha, miery, fotky';

  @override
  String get wtrLatest => 'posledná';

  @override
  String get wtrDays => 'Dni';

  @override
  String wtrDayScores(String readiness, String sleep) {
    return 'P $readiness · S $sleep';
  }

  @override
  String wtrDayScoresSpoken(String readiness, String sleep) {
    return 'Pripravenosť $readiness, Spánok $sleep';
  }

  @override
  String get wtrCheckedIn => 'Check-in hotový';

  @override
  String get wtrNoCheckIn => 'Bez check-inu';

  @override
  String wtrShowAll(int count) {
    return 'Zobraziť všetko ($count)';
  }

  @override
  String get wtrDaySubtitle => 'Deň z histórie';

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
    return 'Tvoj plán riadi $coach';
  }

  @override
  String get coachManagesPlanBody =>
      'Programy, rutiny a naplánované tréningy ti mení tréner. Ty zapisuješ tréningy a postupuješ programom ako zvyčajne.';

  @override
  String get coachPlanReadOnly => 'Zmeniť to môže len tvoj tréner';

  @override
  String coachChangeNotKept(String coach) {
    return 'Zmena sa neuložila: tvoj plán riadi $coach';
  }

  @override
  String get coachChangeNotKeptNoName =>
      'Zmena sa neuložila: tvoj plán riadi tréner';

  @override
  String get obServerTitle => 'Kde sú tvoje dáta';

  @override
  String get obServerHint => 'Neskôr to zmeníš v Nastaveniach, Účet.';

  @override
  String get serverDeviceOnly => 'Len toto zariadenie';

  @override
  String get serverDeviceOnlyHint =>
      'Bez účtu. Tvoje tréningy zostanú v tomto telefóne; v bezpečí ich udrží súbor zálohy.';

  @override
  String get serverDefault => 'Server Sore Today';

  @override
  String get serverDefaultHint =>
      'Synchronizácia medzi zariadeniami, webový portál, MCP a API. V ďalšom kroku sa prihlásiš.';

  @override
  String get serverOther => 'Iný server';

  @override
  String get serverOtherHint =>
      'Server Sore Today, ktorý prevádzkuje niekto iný. Zadáš jeho adresu.';

  @override
  String serverOtherCurrent(String name, String host) {
    return '$name · $host';
  }

  @override
  String get serverAddressTitle => 'Adresa servera';

  @override
  String get serverAddressBody =>
      'Adresa API servera, ako ti ju dal jeho prevádzkovateľ.';

  @override
  String get serverAddressHint => 'soretoday.example.com';

  @override
  String get serverAddressCheck => 'Overiť server';

  @override
  String serverConfirmTitle(String name) {
    return 'Pripojiť k $name?';
  }

  @override
  String serverConfirmBody(String host) {
    return 'Na $host bude tvoj účet a tréningy, ktoré synchronizuješ. V ďalšom kroku sa tam prihlásiš.';
  }

  @override
  String get serverConfirm => 'Pripojiť';

  @override
  String get serverBack => 'Späť';

  @override
  String get serverProblemEmpty => 'Zadaj adresu servera.';

  @override
  String get serverProblemInvalid => 'Toto nie je adresa servera.';

  @override
  String get serverProblemInsecure =>
      'Tento server nepoužíva https. Pridať sa dajú len zabezpečené servery.';

  @override
  String get serverProblemUnreachable =>
      'Na tejto adrese žiadny server Sore Today neodpovedal.';

  @override
  String get serverProblemTooNew =>
      'Tento server potrebuje novšiu verziu appky. Aktualizuj Sore Today a skús to znova.';

  @override
  String get serverProblemTooOld =>
      'Na tomto serveri beží verzia Sore Today, ktorú táto appka už nepodporuje.';

  @override
  String get serverProblemNoSignIn =>
      'Tento server appke nedovoľuje prihlásenie.';

  @override
  String serverSwitchTitle(String name) {
    return 'Opustiť $name?';
  }

  @override
  String serverSwitchBody(String name) {
    return 'Odhlásiš sa z $name. Tvoje tréningy zostanú v tomto telefóne a na nové miesto sa prenesú, keď sa tam prihlásiš.';
  }

  @override
  String serverSwitchToDeviceBody(String name) {
    return 'Odhlásiš sa z $name. Tvoje tréningy zostanú v tomto telefóne a nič ďalšie sa nesynchronizuje. Čo už $name má, tam zostane.';
  }

  @override
  String get serverSwitch => 'Prepnúť';

  @override
  String serverSignInTitle(String name) {
    return 'Prihlásiť sa k $name';
  }

  @override
  String get serverSignInBody =>
      'Tréningy z tohto telefónu sa nahrajú po prihlásení.';

  @override
  String get serverSignInLater => 'Teraz nie';

  @override
  String get accountServerTitle => 'Kde sú tvoje dáta';

  @override
  String get serverPageIntro =>
      'Vždy len jedno miesto. Prepnutím sa odhlásiš zo starého servera; tvoje tréningy zostanú v tomto telefóne.';

  @override
  String get accountSyncNotAllowed =>
      'Tento účet sa s týmto serverom nesynchronizuje. Tvoje tréningy zostanú v tomto telefóne.';

  @override
  String accountNotAllowedOpen(String name) {
    return 'Otvoriť stránku účtu na $name';
  }

  @override
  String get shareLinkProgram => 'Odkaz na program';

  @override
  String get shareLinkRoutines => 'Odkaz na rutiny';

  @override
  String get shareMyLinks => 'Moje odkazy';

  @override
  String get sharePasteLink => 'Otvoriť odkaz';

  @override
  String linkSheetTitle(String name) {
    return 'Odkaz na „$name“';
  }

  @override
  String get linkMaking => 'Vytvára sa odkaz…';

  @override
  String get linkCopy => 'Kopírovať';

  @override
  String get linkCopied => 'Odkaz skopírovaný';

  @override
  String get linkShare => 'Zdieľať odkaz';

  @override
  String get linkListed => 'Uviesť vo verejnej knižnici';

  @override
  String get linkListedOn => 'Ktokoľvek ho nájde v knižnici.';

  @override
  String get linkListedOff => 'Otvoria ho len ľudia, ktorí majú odkaz.';

  @override
  String linkSnapshot(String date) {
    return 'Ukazuje plán k dňu $date';
  }

  @override
  String get linkRefresh => 'Aktualizovať';

  @override
  String get linkRefreshed => 'Odkaz teraz ukazuje aktuálnu podobu plánu';

  @override
  String get linkRevoke => 'Zrušiť odkaz';

  @override
  String linkRevokeTitle(String name) {
    return 'Zrušiť odkaz na „$name“?';
  }

  @override
  String get linkRevokeBody =>
      'Stránka prestane fungovať všetkým, čo majú odkaz. Už pridané plány zostanú, kde sú.';

  @override
  String get linkRevoked => 'Odkaz zrušený';

  @override
  String get linkNeedsAccount =>
      'Odkazy sú na serveri. Prihlás sa k účtu a vytvor ho, alebo zdieľaj plán ako súbor.';

  @override
  String get linkNotAllowed =>
      'Tento účet nesmie na tomto serveri publikovať. Plán môžeš ďalej zdieľať ako súbor.';

  @override
  String get linkShareFile => 'Zdieľať ako súbor';

  @override
  String get linkFailed =>
      'Odkaz sa nepodarilo vytvoriť. Skontroluj pripojenie a skús to znova.';

  @override
  String get linkNotOnServer =>
      'Tento plán ešte nie je na serveri. Počkaj, kým sa synchronizuje, a skús to znova.';

  @override
  String get linkQrLabel => 'QR kód odkazu';

  @override
  String get myLinksIntro =>
      'Verejné odkazy na tvoje plány. Kto má odkaz, môže otvoriť jeho stránku a plán si pridať.';

  @override
  String get myLinksEmpty => 'Zatiaľ žiadne odkazy';

  @override
  String get myLinksListed => 'V knižnici';

  @override
  String get myLinksLinkOnly => 'Len odkaz';

  @override
  String get myLinksFailed => 'Tvoje odkazy sa nepodarilo načítať.';

  @override
  String get pasteLinkTitle => 'Otvoriť zdieľaný plán';

  @override
  String get pasteLinkBody =>
      'Vlož odkaz, ktorý ti niekto poslal. Funguje pre plán na ktoromkoľvek serveri Sore Today.';

  @override
  String get pasteLinkHint => 'https://…/p/…';

  @override
  String get pasteLinkPaste => 'Vložiť';

  @override
  String get pasteLinkOpen => 'Otvoriť';

  @override
  String get pasteLinkInvalid => 'Toto nie je odkaz na zdieľaný plán.';

  @override
  String get sharedPlanTitle => 'Zdieľaný plán';

  @override
  String sharedPlanBy(String author) {
    return 'Autor: $author';
  }

  @override
  String sharedPlanWeeks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count týždňov',
      many: '$count týždňov',
      few: '$count týždne',
      one: '1 týždeň',
    );
    return '$_temp0';
  }

  @override
  String get sharedPlanAdd => 'Pridať k mojim plánom';

  @override
  String get sharedPlanAddBody =>
      'K tvojim plánom sa pridá kópia. Rutina alebo program, ktoré už z tohto odkazu máš, sa aktualizujú.';

  @override
  String get sharedPlanManaged =>
      'Tvoj plán riadi tréner, a preto doň plány pridáva on. Pošli mu tento odkaz.';

  @override
  String get sharedPlanGone =>
      'Tento odkaz už nefunguje. Jeho vlastník ho zrušil, alebo je v adrese preklep.';

  @override
  String get sharedPlanUnreachable =>
      'Plán sa nepodarilo načítať. Skontroluj pripojenie a skús to znova.';

  @override
  String get sharedPlanUnsupported =>
      'Tento plán potrebuje novšiu verziu appky.';

  @override
  String get sharedPlanRetry => 'Skúsiť znova';

  @override
  String get sharedPlanReport => 'Nahlásiť tento plán';

  @override
  String sharedPlanReportByHand(String address) {
    return 'Nie je tu žiadna appka na e-mail. Napíš na $address';
  }

  @override
  String get myLinksProgram => 'Program';

  @override
  String get myLinksRoutines => 'Rutiny';

  @override
  String get linkWhoSees => 'Kto ho môže otvoriť';

  @override
  String dayNoteFrom(String coach) {
    return 'Poznámka: $coach';
  }

  @override
  String get dayNoteFromCoach => 'Poznámka od trénera';

  @override
  String get dayNoteMarkRead => 'Označiť ako prečítané';

  @override
  String get dayNoteRead => 'Prečítané';

  @override
  String get coachModeTitle => 'Trénujem iných';

  @override
  String get coachModeHint =>
      'Ukáže tu tvojich klientov, ich plány, oznámenia a odkazy s pozvánkou';

  @override
  String coachModeOnWithClients(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Zapnuté, kým trénuješ $count klientov',
      many: 'Zapnuté, kým trénuješ $count klientov',
      few: 'Zapnuté, kým trénuješ $count klientov',
      one: 'Zapnuté, kým trénuješ 1 klienta',
    );
    return '$_temp0';
  }

  @override
  String get coachPageTitle => 'Tvoj tréner';

  @override
  String get coachPageRow => 'Tréner';

  @override
  String coachSince(String date) {
    return 'Tvoj tréner od $date';
  }

  @override
  String get coachTodayNote => 'Dnes';

  @override
  String get coachNoNoteToday => 'Na dnes žiadna poznámka.';

  @override
  String get coachEnd => 'Ukončiť spoluprácu';

  @override
  String coachEndTitle(String coach) {
    return 'Ukončiť spoluprácu s $coach?';
  }

  @override
  String get coachEndBody =>
      'Tréner stratí prístup k tvojim tréningom a dozvie sa to. Tvoj plán a tréningy zostanú, ako sú.';

  @override
  String get coachEnded => 'Spolupráca ukončená';

  @override
  String get coachEndFailed =>
      'Spoluprácu sa nepodarilo ukončiť. Skontroluj pripojenie a skús to znova.';

  @override
  String get inviteTitle => 'Pozvánka od trénera';

  @override
  String inviteFrom(String coach) {
    return '$coach ťa chce trénovať';
  }

  @override
  String get inviteBody =>
      'Tréner ti plánuje tréningy a vidí ich aj s telesnou váhou. Spánok, pripravenosť, check-iny a telesné miery zostanú len tvoje.';

  @override
  String get inviteAccept => 'Prijať';

  @override
  String inviteAccepted(String coach) {
    return 'Tvoj tréner je teraz $coach';
  }

  @override
  String get inviteInvalid =>
      'Táto pozvánka už neplatí. Požiadaj trénera o nový odkaz.';

  @override
  String get inviteNeedsAccount =>
      'Pozvánku prijmeš, keď sa v Nastaveniach prihlásiš k svojmu účtu.';

  @override
  String get inviteOwn => 'Toto je tvoj vlastný odkaz s pozvánkou.';

  @override
  String programStartsOn(String date) {
    return 'Začína $date';
  }

  @override
  String get programNotStarted => 'Program ešte nezačal';

  @override
  String get startProgramNow => 'Začať teraz';

  @override
  String get startProgramNowHint => 'Začať už dnes';

  @override
  String linkChooseButton(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Vytvoriť odkaz na $count rutín',
      many: 'Vytvoriť odkaz na $count rutín',
      few: 'Vytvoriť odkaz na $count rutiny',
      one: 'Vytvoriť odkaz na 1 rutinu',
      zero: 'Vyber rutiny',
    );
    return '$_temp0';
  }

  @override
  String myLinksCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count odkazov',
      many: '$count odkazov',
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
  String get liveRecordMedal => 'Osobný rekord';

  @override
  String get exRepRecords => 'Rekordy podľa opakovaní';

  @override
  String get exRepRecordsHint =>
      'Najvyššia váha pre každý počet opakovaní. Séria sa ráta pre svoj počet aj pre všetky nižšie.';

  @override
  String exRepRecordFrom(int reps) {
    return 'zo série na $reps opak.';
  }

  @override
  String get histDoAgain => 'Zopakovať';

  @override
  String get workoutNoteAdd => 'Pridať poznámku k tréningu';

  @override
  String get workoutNoteTitle => 'Poznámka k tréningu';

  @override
  String get workoutNoteHint => 'Ako to šlo, čo nabudúce zmeniť';

  @override
  String get workoutNoteSave => 'Uložiť poznámku';

  @override
  String get rtRoutineNote => 'Poznámka k rutine';

  @override
  String get rtRoutineNoteHint =>
      'Ukáže sa hore v každom tréningu tejto rutiny';

  @override
  String get coachClientsRow => 'Klienti';

  @override
  String coachClientsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count klientov',
      many: '$count klientov',
      few: '$count klienti',
      one: '1 klient',
      zero: 'Zatiaľ žiadni klienti',
    );
    return '$_temp0';
  }

  @override
  String get coachClientsTitle => 'Klienti';

  @override
  String get coachClientsEmpty =>
      'Zatiaľ žiadni klienti. Odkaz s pozvánkou pošli z časti Tréner na webe.';

  @override
  String get coachOffline =>
      'Chýba pripojenie. Ukazuje sa, čo sa načítalo naposledy.';

  @override
  String get coachOfflineEmpty =>
      'Chýba pripojenie. Klienti sa načítavajú zo servera tvojho účtu.';

  @override
  String get coachActivity => 'Aktivita';

  @override
  String get coachActivityEmpty => 'Za posledných 14 dní nič.';

  @override
  String coachFeedFinished(String client, String title) {
    return '$client: hotovo, $title';
  }

  @override
  String coachFeedMissed(String client, String title) {
    return '$client: vynechané, $title';
  }

  @override
  String get coachFeedMissedSession => 'naplánovaný tréning';

  @override
  String coachRecords(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count rekordov',
      many: '$count rekordov',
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
  String get coachNoWorkoutYet => 'Zatiaľ žiadny tréning';

  @override
  String coachWeekDone(int done, int planned) {
    return 'Tento týždeň hotovo $done z $planned';
  }

  @override
  String coachWeekDoneUnplanned(int done) {
    String _temp0 = intl.Intl.pluralLogic(
      done,
      locale: localeName,
      other: '$done tréningov tento týždeň',
      many: '$done tréningov tento týždeň',
      few: '$done tréningy tento týždeň',
      one: '1 tréning tento týždeň',
      zero: 'Tento týždeň zatiaľ nič',
    );
    return '$_temp0';
  }

  @override
  String coachProgramWeek(String name, int week, int weeks) {
    return '$name · týždeň $week z $weeks';
  }

  @override
  String coachProgramWeekOpen(String name, int week) {
    return '$name · týždeň $week';
  }

  @override
  String get coachProgramPaused => 'Pozastavené';

  @override
  String get coachProgramEndsSoon => 'Čoskoro končí';

  @override
  String get coachNoProgram => 'Nebeží žiadny program';

  @override
  String get clientThisWeek => 'Tento týždeň';

  @override
  String get clientRecentWorkouts => 'Posledné tréningy';

  @override
  String get clientNoRecentWorkouts =>
      'Za posledných päť týždňov žiadne dokončené tréningy.';

  @override
  String get clientWorkoutOpen => 'Nedokončené';

  @override
  String get clientDayMissed => 'Vynechané';

  @override
  String get clientNoteUnread => 'Zatiaľ neprečítané';

  @override
  String get clientAddDayNote => 'Pridať poznámku';

  @override
  String get clientPrivateNotes => 'Súkromné poznámky';

  @override
  String get clientPrivateNotesHint => 'Vidíš ich len ty.';

  @override
  String get clientAddPrivateNote => 'Pridať súkromnú poznámku';

  @override
  String get clientNoPrivateNotes => 'Zatiaľ žiadne súkromné poznámky.';

  @override
  String dayNoteEditorTitle(String day) {
    return 'Poznámka na $day';
  }

  @override
  String dayNoteEditorHint(String client) {
    return 'Čo má $client pre tento deň vedieť?';
  }

  @override
  String get dayNoteDelete => 'Vymazať poznámku';

  @override
  String get privateNoteEditorTitle => 'Súkromná poznámka';

  @override
  String get privateNoteEditorHint => 'Túto poznámku vidíš len ty';

  @override
  String get privateNoteDelete => 'Vymazať poznámku';

  @override
  String get coachSaveFailed =>
      'Neuložené. Skontroluj pripojenie a skús to znova.';

  @override
  String get clientEnd => 'Ukončiť spoluprácu';

  @override
  String clientEndTitle(String name) {
    return 'Ukončiť spoluprácu? ($name)';
  }

  @override
  String get clientEndBody =>
      'Plán aj tréningy zostanú klientovi. Ty ich už neuvidíš ani mu nezmeníš plán a klient sa to dozvie.';

  @override
  String clientEnded(String name) {
    return 'Spolupráca ukončená: $name';
  }

  @override
  String get clientWorkout => 'Tréning';

  @override
  String get clientExercise => 'Cvik';

  @override
  String get clientExerciseSkipped => 'Preskočené';

  @override
  String clientExercises(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count cvikov',
      many: '$count cvikov',
      few: '$count cviky',
      one: '1 cvik',
      zero: 'Žiadne cviky',
    );
    return '$_temp0';
  }

  @override
  String get clientNoExercises => 'Žiadne cviky';

  @override
  String get clientNoSets => 'Žiadne zapísané série';

  @override
  String clientSets(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count sérií',
      many: '$count sérií',
      few: '$count série',
      one: '1 séria',
      zero: 'Žiadne série',
    );
    return '$_temp0';
  }

  @override
  String clientWorkSets(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pracovných sérií',
      many: '$count pracovných sérií',
      few: '$count pracovné série',
      one: '1 pracovná séria',
    );
    return '$_temp0';
  }

  @override
  String clientSetRir(String rir) {
    return 'RIR $rir';
  }

  @override
  String get clientRecordHeaviest => 'Najvyššia váha';

  @override
  String get clientRecordOneRepMax => 'Najlepší odhad 1RM';

  @override
  String get clientRecordReps => 'Najviac opakovaní';

  @override
  String get clientRecordVolume => 'Najvyšší objem tréningu';

  @override
  String get clientRecordTime => 'Najdlhší čas';

  @override
  String get clientRecordDistance => 'Najdlhšia vzdialenosť';

  @override
  String get clientMonth => 'Mesiac';

  @override
  String get clientMonthBack => 'Predchádzajúci mesiac';

  @override
  String get clientMonthNext => 'Ďalší mesiac';

  @override
  String get clientLegendDone => 'Hotovo';

  @override
  String get clientLegendNote => 'Poznámka';

  @override
  String get clientPlanSession => 'Naplánovať tréning';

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
      other: '$programs programov',
      many: '$programs programov',
      few: '$programs programy',
      one: '1 program',
      zero: 'Žiadne programy',
    );
    String _temp1 = intl.Intl.pluralLogic(
      routines,
      locale: localeName,
      other: '$routines rutín',
      many: '$routines rutín',
      few: '$routines rutiny',
      one: '1 rutina',
      zero: 'žiadne rutiny',
    );
    return '$_temp0 · $_temp1';
  }

  @override
  String clientFollowing(String program) {
    return 'Beží $program';
  }

  @override
  String get clientFollowingNow => 'Teraz ideš podľa';

  @override
  String get clientPrograms => 'Programy';

  @override
  String get clientRoutines => 'Rutiny';

  @override
  String get clientNoPrograms => 'Žiadne programy';

  @override
  String get clientNoRoutines => 'Žiadne rutiny';

  @override
  String get clientFolderEmpty => 'V tomto priečinku nie sú žiadne rutiny';

  @override
  String clientProgramShape(int weeks, int days) {
    String _temp0 = intl.Intl.pluralLogic(
      weeks,
      locale: localeName,
      other: '$weeks týždňov',
      many: '$weeks týždňov',
      few: '$weeks týždne',
      one: '1 týždeň',
      zero: 'Týždne nenastavené',
    );
    String _temp1 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days dní',
      many: '$days dní',
      few: '$days dni',
      one: '1 deň',
    );
    return '$_temp0 · $_temp1';
  }

  @override
  String get clientPlanEditHint =>
      'Ak chceš zmeniť obsah programu alebo rutiny, uprav svoju kópiu a daj ju klientovi znova. Jeho kópia sa aktualizuje, nezdvojí sa.';

  @override
  String get clientRemove => 'Odstrániť z plánu';

  @override
  String clientRemoveTitle(String name) {
    return 'Odstrániť $name?';
  }

  @override
  String get clientRemoveBody =>
      'Zmizne z plánu klienta. Tréningy podľa neho zostanú.';

  @override
  String clientRemoved(String name) {
    return '$name: odstránené';
  }

  @override
  String get clientRunTitle => 'Program';

  @override
  String clientRunCycle(int cycle) {
    return 'Cyklus $cycle';
  }

  @override
  String clientRunStarted(String day) {
    return 'začiatok $day';
  }

  @override
  String clientRunStarts(String day) {
    return 'začne $day';
  }

  @override
  String get clientRunPaused => 'pozastavené';

  @override
  String get clientRunPause => 'Pozastaviť';

  @override
  String get clientRunResume => 'Pokračovať';

  @override
  String get clientRunStop => 'Ukončiť';

  @override
  String get clientRunPausedDone => 'Program pozastavený';

  @override
  String get clientRunResumed => 'Program pokračuje';

  @override
  String get clientRunStopped => 'Program ukončený';

  @override
  String get clientRunStartTitle => 'Začať program';

  @override
  String get clientRunSwitchTitle => 'Prepnúť na iný program';

  @override
  String get clientRunProgram => 'Program';

  @override
  String get clientRunStartsOn => 'Začiatok';

  @override
  String get clientRunRestart => 'Od 1. týždňa';

  @override
  String get clientRunStart => 'Začať';

  @override
  String get clientRunSwitch => 'Prepnúť';

  @override
  String get clientRunStartedDone => 'Program začal';

  @override
  String get coachAccept => 'Prijať';

  @override
  String get coachDecline => 'Odmietnuť';

  @override
  String get coachAccepted => 'Žiadosť prijatá';

  @override
  String get coachDeclined => 'Žiadosť odmietnutá';

  @override
  String get coachWithdraw => 'Stiahnuť';

  @override
  String get coachWithdrawn => 'Žiadosť stiahnutá';

  @override
  String get coachRequestsIncoming => 'Žiadosti pre teba';

  @override
  String get coachRequestsSent => 'Odoslané žiadosti';

  @override
  String coachRequestFrom(String coach) {
    return '$coach ťa chce trénovať';
  }

  @override
  String coachRequestTo(String client) {
    return 'Čaká sa na odpoveď: $client';
  }

  @override
  String get coachRequestExists =>
      'Žiadosť alebo spolupráca s týmto členom už existuje';

  @override
  String get coachRequestGone => 'Táto žiadosť je už vybavená';

  @override
  String get coachCycle => 'Túto osobu už trénuješ';

  @override
  String get coachMemberNotFound => 'Žiadny člen toto ID nemá';

  @override
  String get coachMemberInvalid => 'Toto nie je ID člena';

  @override
  String get coachMemberSelf => 'Toto je tvoje vlastné ID člena';

  @override
  String get coachMemberHasCoach => 'Tento člen už trénera má';

  @override
  String get coachOfflineChange => 'Chýba pripojenie. Nič sa nezmenilo.';

  @override
  String get coachGivePlan => 'Dať plán';

  @override
  String get coachInvite => 'Pozvať';

  @override
  String get coachInviteLink => 'Odkaz s pozvánkou';

  @override
  String get coachInviteLinkHint =>
      'Ukáž QR kód alebo pošli odkaz. Kto ho otvorí s prihláseným účtom, stane sa po potvrdení tvojím klientom.';

  @override
  String get coachInviteMake => 'Vytvoriť odkaz s pozvánkou';

  @override
  String get coachInvitesOpen => 'Otvorené odkazy';

  @override
  String coachInviteDates(String made, String ends) {
    return 'Vytvorené $made · končí $ends';
  }

  @override
  String get coachInviteRevoke => 'Zrušiť';

  @override
  String get coachInviteRevoked => 'Odkaz zrušený';

  @override
  String get coachInviteMember => 'Podľa ID člena';

  @override
  String get coachInviteMemberHint =>
      'Požiadaj klienta o ID člena z jeho Profilu. Na žiadosť odpovie v appke alebo na webe.';

  @override
  String get coachInviteSend => 'Poslať žiadosť';

  @override
  String get coachInviteSent => 'Žiadosť odoslaná';

  @override
  String get coachInviteSheetTitle => 'Tvoj odkaz s pozvánkou';

  @override
  String coachInviteSheetBody(String day) {
    return 'Platí raz, do $day.';
  }

  @override
  String get coachInviteQr => 'QR kód odkazu s pozvánkou';

  @override
  String get coachNotifications => 'Oznámenia';

  @override
  String get coachNotificationsEmpty => 'Zatiaľ nič';

  @override
  String get coachReadAll => 'Označiť všetko ako prečítané';

  @override
  String coachUnread(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count neprečítaných',
      many: '$count neprečítaných',
      few: '$count neprečítané',
      one: '1 neprečítané',
    );
    return '$_temp0';
  }

  @override
  String get coachSomeone => 'Niekto';

  @override
  String coachNoteRequest(String who) {
    return '$who ti posiela žiadosť o spoluprácu';
  }

  @override
  String coachNoteJoined(String who) {
    return 'Nový klient: $who';
  }

  @override
  String coachNoteDeclined(String who) {
    return '$who odmieta tvoju žiadosť o spoluprácu';
  }

  @override
  String coachNoteCoachEnded(String who) {
    return '$who končí spoluprácu';
  }

  @override
  String coachNoteLeft(String who) {
    return '$who odchádza zo spolupráce';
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
      other: '$count rekordov',
      many: '$count rekordov',
      few: '$count rekordy',
      one: '1 rekord',
    );
    return '$who: hotovo, $title, $_temp0';
  }

  @override
  String get coachNoteAWorkout => 'tréning';

  @override
  String get coachNoteOther => 'Novinka od trénera';

  @override
  String coachPlannedOn(String day) {
    return 'V pláne $day';
  }

  @override
  String get giveWhat => 'Čo';

  @override
  String get giveTo => 'Komu';

  @override
  String get giveProgram => 'Program';

  @override
  String get giveRoutines => 'Rutiny';

  @override
  String get giveFolder => 'Priečinok';

  @override
  String get giveNoPrograms => 'Zatiaľ nemáš žiadne vlastné programy';

  @override
  String get giveNoRoutines => 'Zatiaľ nemáš žiadne rutiny';

  @override
  String get giveNoFolders => 'Zatiaľ nemáš žiadne priečinky';

  @override
  String get giveAgainHint =>
      'Každý klient dostane svoju kópiu. Keď mu dáš to isté znova, aktualizuje sa.';

  @override
  String giveToClients(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Dať $count klientom',
      many: 'Dať $count klientom',
      few: 'Dať $count klientom',
      one: 'Dať 1 klientovi',
      zero: 'Vyber klientov',
    );
    return '$_temp0';
  }

  @override
  String giveDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Odovzdané $count klientom',
      many: 'Odovzdané $count klientom',
      few: 'Odovzdané $count klientom',
      one: 'Odovzdané 1 klientovi',
    );
    return '$_temp0';
  }

  @override
  String givePrograms(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count programov',
      many: '$count programov',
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
      other: '$count rutín',
      many: '$count rutín',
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
      other: '$count priečinkov',
      many: '$count priečinkov',
      few: '$count priečinky',
      one: '1 priečinok',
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
      'Klient nemá žiadne rutiny. Daj mu nejakú, alebo tréning pomenuj nižšie.';

  @override
  String get plannedCardioType => 'Typ';

  @override
  String get plannedTitle => 'Názov';

  @override
  String get plannedMinutes => 'Minúty';

  @override
  String get plannedRemove => 'Odstrániť tréning';

  @override
  String get plannedRemoveTitle => 'Odstrániť tento tréning?';

  @override
  String get plannedRemoveBody =>
      'Zmizne z týždňa klienta. Už odcvičené tréningy podľa neho zostanú.';

  @override
  String get plannedRemoved => 'Tréning odstránený';

  @override
  String get plannedSaved => 'Tréning uložený';

  @override
  String skipLeftoverTitleOne(String unit, String day, int week) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'Cyklus',
      'other': 'Týždeň',
    });
    return '$_temp0 $week: zostáva $day';
  }

  @override
  String skipLeftoverTitleMany(String unit, int week, int count) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'Cyklus',
      'other': 'Týždeň',
    });
    return '$_temp0 $week, zostávajúce dni: $count';
  }

  @override
  String skipLeftoverBody(String unit, String days, int next) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'cyklus',
      'other': 'týždeň',
    });
    return 'Začal nový týždeň. Odcvič teraz $days, alebo začni $_temp0 $next.';
  }

  @override
  String skipLeftoverBodyEnd(String days) {
    return 'Začal nový týždeň. Odcvič teraz $days, alebo tu program ukonči.';
  }

  @override
  String skipLeftoverDo(String day) {
    return 'Odcvičiť $day';
  }

  @override
  String skipLeftoverStart(String unit, int week) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'cyklus',
      'other': 'týždeň',
    });
    return 'Začať $_temp0 $week';
  }

  @override
  String get skipLeftoverFinish => 'Ukončiť program';

  @override
  String get skipLeftoverLater => 'Neskôr';

  @override
  String skipNoticeNext(String unit, String days, String day, int week) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'Cyklus',
      'other': 'Týždeň',
    });
    return 'Preskočené: $days. Ďalej: $_temp0 $week · $day';
  }

  @override
  String skipNoticeEnd(String days) {
    return 'Preskočené: $days. Program je hotový.';
  }

  @override
  String skipNoticeAutoNext(String unit, String days, String day, int week) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'Cyklus',
      'other': 'Týždeň',
    });
    return 'Začal nový týždeň, preskočené: $days. Ďalej: $_temp0 $week · $day';
  }

  @override
  String skipNoticeAutoEnd(String days) {
    return 'Začal nový týždeň, preskočené: $days. Program je hotový.';
  }

  @override
  String skipNoticeCarriedOn(String unit, String day, int week) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'Cyklus',
      'other': 'Týždeň',
    });
    return '$_temp0 $week pokračuje: $day.';
  }

  @override
  String get skipButton => 'Preskočiť';

  @override
  String skipSheetTitle(String day) {
    return 'Preskočiť $day?';
  }

  @override
  String get skipThisDay => 'Preskočiť tento deň';

  @override
  String skipRestOfWeek(String unit, int week) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'cyklus',
      'other': 'týždeň',
    });
    return 'Preskočiť zvyšok: $_temp0 $week';
  }

  @override
  String skipNextIs(String unit, String day, int week) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'Cyklus',
      'other': 'Týždeň',
    });
    return 'Ďalej: $_temp0 $week · $day';
  }

  @override
  String get skipEndsProgram => 'Tým sa program skončí';

  @override
  String get skipDoAnyway => 'Predsa odcvičiť';

  @override
  String get daySkipped => 'Preskočené';

  @override
  String skipAnywayNotice(String day) {
    return 'Znova na rade: $day.';
  }

  @override
  String skipWeekSkipped(int count) {
    return 'Preskočené: $count';
  }

  @override
  String get settingsWeekLeftover => 'Keď sa týždeň skončí a zostávajú dni';

  @override
  String get settingsWeekLeftoverAsk => 'Opýtať sa';

  @override
  String get settingsWeekLeftoverAskHint =>
      'Obrazovka Dnes sa opýta, či odcvičiť zostávajúce dni, alebo začať ďalší týždeň.';

  @override
  String get settingsWeekLeftoverCarryOn => 'Pokračovať';

  @override
  String get settingsWeekLeftoverCarryOnHint =>
      'Pokračuješ tam, kde to skončilo: zostávajúce dni idú prvé, nech je v kalendári čokoľvek.';

  @override
  String get settingsWeekLeftoverNextWeek => 'Budúci týždeň';

  @override
  String get settingsWeekLeftoverNextWeekHint =>
      'Začne ďalší týždeň: zostávajúce dni sa preskočia, keď začne nový týždeň.';

  @override
  String coachProgramStarts(String name, String day) {
    return '$name · začne $day';
  }

  @override
  String coachFeedSkipped(String name, int week, String day, String program) {
    return '$name: preskočené, týždeň $week · $day, $program';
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
    return 'Kolá: $done z $total';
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
  String get summaryAvgHeart => 'Priem. tep';

  @override
  String get phaseNotRun => 'Neprebehlo';

  @override
  String phaseEditTitle(String phase, String planned) {
    return '$phase · plán $planned';
  }

  @override
  String get phaseHeartField => 'úderov/min';

  @override
  String get phaseSave => 'Uložiť';

  @override
  String cardioBlockOf(int block, int blocks) {
    return 'Blok $block z $blocks';
  }

  @override
  String get cardioEndSession => 'Ukončiť kardio';

  @override
  String get cardioSkipSession => 'Preskočiť kardio';

  @override
  String cardioIntervalsDone(int done, int total) {
    return 'Intervaly · kolá $done z $total';
  }

  @override
  String get phaseClear => 'Vymazať';

  @override
  String get settingsLanguage => 'Jazyk';

  @override
  String get settingsLanguagePhone => 'Ako v telefóne';

  @override
  String get obLanguageTitle => 'Ktorý jazyk chceš?';

  @override
  String get obLanguageHint => 'Neskôr ho zmeníš v Profile.';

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
    return '<$bpm úderov/min';
  }

  @override
  String heartRateFrom(String bpm) {
    return '$bpm+ úderov/min';
  }

  @override
  String get heartRateStrap => 'Pás';

  @override
  String get bandYellow => 'Žltá';

  @override
  String get bandOrange => 'Oranžová';

  @override
  String get bandRed => 'Červená';

  @override
  String get bandPink => 'Ružová';

  @override
  String get bandPurple => 'Fialová';

  @override
  String get bandBlue => 'Modrá';

  @override
  String get bandGreen => 'Zelená';

  @override
  String get bandBrown => 'Hnedá';

  @override
  String get bandBlack => 'Čierna';

  @override
  String get bandGrey => 'Sivá';

  @override
  String get bandOther => 'Guma';

  @override
  String get eqDumbbell => 'Jednoručky';

  @override
  String get eqAdjustableDumbbells => 'Nastaviteľné jednoručky';

  @override
  String get eqDumbbellHandles => 'Nakladacie jednoručky';

  @override
  String get eqBarbell => 'Veľká činka';

  @override
  String get eqEzBar => 'EZ os';

  @override
  String get eqTrapBar => 'Trap bar';

  @override
  String get eqSafetySquatBar => 'Os safety squat';

  @override
  String get eqFixedBarbells => 'Osi s pevnou váhou';

  @override
  String get eqWeightPlates => 'Kotúče';

  @override
  String get eqKettlebell => 'Kettlebelly';

  @override
  String get eqMedicineBall => 'Medicinbal';

  @override
  String get eqSlamBall => 'Slam ball';

  @override
  String get eqSandbag => 'Sandbag';

  @override
  String get eqWeightVest => 'Záťažová vesta';

  @override
  String get eqDipBelt => 'Opasok na dipy';

  @override
  String get eqAnkleWeights => 'Závažia na členky';

  @override
  String get eqFlatBench => 'Rovná lavička';

  @override
  String get eqAdjustableBench => 'Nastaviteľná lavička';

  @override
  String get eqInclineBench => 'Šikmá lavička';

  @override
  String get eqDeclineBench => 'Lavička hlavou dole';

  @override
  String get eqBenchPressStation => 'Lavička na bench press';

  @override
  String get eqPreacherBench => 'Scottova lavička';

  @override
  String get eqSquatRack => 'Stojan na drepy';

  @override
  String get eqPowerRack => 'Power rack';

  @override
  String get eqSmithMachine => 'Multipress';

  @override
  String get eqPullUpBar => 'Hrazda';

  @override
  String get eqDipStation => 'Bradlá na dipy';

  @override
  String get eqCaptainsChair => 'Rímska stolička (dvíhanie nôh)';

  @override
  String get eqRomanChair => 'Lavička na hyperextenzie';

  @override
  String get eqGluteHamDeveloper => 'GHD lavička';

  @override
  String get eqLandmine => 'Landmine';

  @override
  String get eqPlyoBox => 'Plyo box';

  @override
  String get eqStepPlatform => 'Step';

  @override
  String get eqDualCable => 'Dvojitá nastaviteľná kladka';

  @override
  String get eqCableCrossover => 'Protismerné kladky';

  @override
  String get eqSingleCable => 'Jednoduchá kladka';

  @override
  String get eqLatPulldown => 'Horná kladka';

  @override
  String get eqSeatedCableRow => 'Veslovanie na spodnej kladke';

  @override
  String get eqRopeAttachment => 'Lano na kladku';

  @override
  String get eqStraightBarAttachment => 'Rovný adaptér';

  @override
  String get eqVBarAttachment => 'V adaptér';

  @override
  String get eqLatBarAttachment => 'Široká tyč na hornú kladku';

  @override
  String get eqDHandles => 'D úchyty';

  @override
  String get eqAnkleStrap => 'Popruh na členok';

  @override
  String get eqLegPress => 'Leg press';

  @override
  String get eqHackSquat => 'Hacken drep';

  @override
  String get eqPendulumSquat => 'Pendulum drep';

  @override
  String get eqBeltSquat => 'Belt squat';

  @override
  String get eqLegExtension => 'Predkopávanie';

  @override
  String get eqSeatedLegCurl => 'Zakopávanie v sede';

  @override
  String get eqLyingLegCurl => 'Zakopávanie v ľahu';

  @override
  String get eqStandingLegCurl => 'Zakopávanie v stoji';

  @override
  String get eqHipAbductor => 'Stroj na abduktory';

  @override
  String get eqHipAdductor => 'Stroj na adduktory';

  @override
  String get eqHipThrustMachine => 'Stroj na hip thrust';

  @override
  String get eqGluteKickback => 'Stroj na zanožovanie';

  @override
  String get eqStandingCalfRaise => 'Výpony v stoji (stroj)';

  @override
  String get eqSeatedCalfRaise => 'Výpony v sede (stroj)';

  @override
  String get eqChestPress => 'Tlak na hrudník (stroj)';

  @override
  String get eqInclineChestPress => 'Šikmý tlak na hrudník (stroj)';

  @override
  String get eqPecDeck => 'Peck deck / zadné ramená';

  @override
  String get eqShoulderPress => 'Tlak na ramená (stroj)';

  @override
  String get eqLateralRaiseMachine => 'Upažovanie (stroj)';

  @override
  String get eqRowMachine => 'Veslovanie s oporou hrudníka (stroj)';

  @override
  String get eqTBarRow => 'T-bar veslovanie';

  @override
  String get eqPulldownMachine => 'Sťahovanie na kotúče (stroj)';

  @override
  String get eqPulloverMachine => 'Stroj na pullover';

  @override
  String get eqAssistedPullUp => 'Asistované zhyby / dipy';

  @override
  String get eqBicepCurlMachine => 'Bicepsový stroj';

  @override
  String get eqTricepsMachine => 'Stroj na triceps / dipy';

  @override
  String get eqBackExtension => 'Stroj na chrbát (extenzia)';

  @override
  String get eqReverseHyper => 'Reverse hyper';

  @override
  String get eqAbCrunchMachine => 'Stroj na skracovačky';

  @override
  String get eqRotaryTorso => 'Rotácia trupu (stroj)';

  @override
  String get eqResistanceBands => 'Odporové gumy';

  @override
  String get eqLoopBands => 'Slučkové gumy';

  @override
  String get eqPullUpBands => 'Gumy na dopomoc pri zhyboch';

  @override
  String get eqSuspensionTrainer => 'Závesný systém (TRX)';

  @override
  String get eqRings => 'Gymnastické kruhy';

  @override
  String get eqTreadmill => 'Bežecký pás';

  @override
  String get eqRowingMachine => 'Veslovací trenažér';

  @override
  String get eqStationaryBike => 'Stacionárny bicykel';

  @override
  String get eqRecumbentBike => 'Ležiaci bicykel (recumbent)';

  @override
  String get eqSpinBike => 'Spinningový bicykel';

  @override
  String get eqAirBike => 'Air bike';

  @override
  String get eqElliptical => 'Eliptický trenažér';

  @override
  String get eqStairClimber => 'Schodový trenažér';

  @override
  String get eqSkiErg => 'Ski erg';

  @override
  String get eqArmErgometer => 'Ručný ergometer';

  @override
  String get eqJumpRope => 'Švihadlo';

  @override
  String get eqPool => 'Bazén';

  @override
  String get eqAbWheel => 'Koliesko na brucho';

  @override
  String get eqStabilityBall => 'Fit lopta';

  @override
  String get eqBosu => 'BOSU';

  @override
  String get eqFoamRoller => 'Penový valec';

  @override
  String get eqExerciseMat => 'Podložka na cvičenie';

  @override
  String get eqSled => 'Tlačné sane';

  @override
  String get eqBattleRopes => 'Battle ropes';

  @override
  String get eqClimbingRope => 'Lano na šplhanie';

  @override
  String get eqStretchingStrap => 'Strečingový popruh';

  @override
  String get eqParallettes => 'Paraletky';

  @override
  String get eqHandGripper => 'Posilňovač stisku';

  @override
  String get eqWristRoller => 'Navíjač na zápästia';

  @override
  String get eqTire => 'Pneumatika';

  @override
  String get eqSledgehammer => 'Kladivo';

  @override
  String get permCamera =>
      'Fotenie fotiek pokroku a fotiek vlastných cvikov. Zostávajú v tomto iPhone a nikdy sa nikam nenahrávajú.';

  @override
  String get permPhotos =>
      'Výber fotiek pokroku a fotiek vlastných cvikov. Zostávajú v tomto iPhone a nikdy sa nikam nenahrávajú.';

  @override
  String get permHealthRead =>
      'Číta telesnú váhu, telesný tuk a beztukovú hmotu, aby ukázala ich vývoj (zostáva v tomto iPhone), importuje tréningy z iných aplikácií vrátane tepu a číta spánok, tep, variabilitu tepu, dychovú frekvenciu, okysličenie krvi, teplotu zápästia, kroky, aktívnu energiu a VO₂ max, aby ohodnotila tvoj spánok a regeneráciu. Ak sa prihlásiš, importované tréningy sa synchronizujú s tvojím účtom; dáta o spánku, srdci a aktivite len vtedy, ak to zapneš.';

  @override
  String get permHealthWrite =>
      'Ukladá do Apple Health dokončené tréningy, vrátane trasy aktivity sledovanej cez GPS, telesnú váhu a telesný tuk.';

  @override
  String get permLocation =>
      'Meria vzdialenosť a kreslí trasu behu, chôdze, jazdy alebo túry, pri ktorej zvolíš sledovanie cez GPS. Poloha sa číta len počas záznamu tejto aktivity. Trasa sa neposiela na náš server; dá sa uložiť do Apple Health.';

  @override
  String get permLocationAlways =>
      'Sore Today nikdy nežiada o tvoju polohu nepretržite. Číta ju len počas záznamu aktivity, pri ktorej zvolíš sledovanie cez GPS, aj so zamknutou obrazovkou.';

  @override
  String get permBluetooth =>
      'Číta tep z hrudného pásu alebo pásika na ramene počas tréningu.';

  @override
  String get permWatchHealthRead => 'Ukazuje tvoj tep počas tréningu.';

  @override
  String get permWatchHealthWrite =>
      'Ukladá tréningy s tepom, kalóriami, vzdialenosťou a trasami do Apple Health.';

  @override
  String get permWatchLocation =>
      'Zaznamenáva trasu, vzdialenosť a tempo tvojich vonkajších behov, jázd, túr a plávania.';

  @override
  String get healthPrivacyTitle => 'Ako Sore Today používa zdravotné dáta';

  @override
  String get healthPrivacyReads =>
      'Číta spánok, tep, pokojový tep, variabilitu tepu, dýchanie, okysličenie krvi, teplotu kože, kroky, aktívnu energiu, VO₂ max, telesnú váhu, telesný tuk, beztukovú hmotu a tréningy z iných aplikácií, aby ukázala tvoju pripravenosť, regeneráciu, telo a tréning.';

  @override
  String get healthPrivacyWrites =>
      'Zapisuje tréningy, ktoré dokončíš, vrátane vzdialenosti a trasy, a telesnú váhu a telesný tuk, ktoré zapíšeš.';

  @override
  String get healthPrivacyAccount =>
      'Bez účtu to všetko zostáva v tomto telefóne. S účtom sa tréningy z iných aplikácií synchronizujú s tvojimi tréningami a dáta o spánku, srdci a aktivite len vtedy, ak zapneš Synchronizovať zdravotné dáta. Telesná váha, telesný tuk a beztuková hmota načítané z Health Connect tento telefón nikdy neopustia.';

  @override
  String get healthPrivacyNever =>
      'Dáta sa nikdy nepredávajú a nikdy sa nepoužívajú na reklamu.';

  @override
  String get healthPrivacyOpen => 'Prečítať zásady ochrany súkromia';

  @override
  String get healthPrivacyClose => 'Zavrieť';

  @override
  String get waWarmupsDone => 'Rozcvičky hotové';

  @override
  String get waSkipSet => 'Preskočiť sériu';

  @override
  String get waAddSet => 'Pridať sériu';

  @override
  String get waChangeExercise => 'Zmeniť cvik';

  @override
  String get waSkipExercise => 'Preskočiť cvik';

  @override
  String get waCompleteExercise => 'Dokončiť cvik';

  @override
  String get waEffort => 'Úsilie';

  @override
  String get waEndWorkout => 'Ukončiť tréning';

  @override
  String get waNotes => 'Poznámky';

  @override
  String get waMoreOnIphone => 'Viac v iPhone';

  @override
  String get waChange => 'Zmeniť';

  @override
  String get waRepsInReserve => 'Opakovania v rezerve';

  @override
  String get waDone => 'Hotovo';

  @override
  String get waSaved => 'Uložené';

  @override
  String waSavedKm(String km) {
    return 'Uložené · $km km';
  }

  @override
  String waStartingNow(String name) {
    return 'Začína $name';
  }

  @override
  String waNextIn(String phase) {
    return '$phase o';
  }

  @override
  String get waAboveRange => 'Nad rozsahom · zvoľni';

  @override
  String get waBelowRange => 'Pod rozsahom · pridaj';

  @override
  String waAboveZone(String zone) {
    return 'Nad zónou $zone · zvoľni';
  }

  @override
  String waBelowZone(String zone) {
    return 'Pod zónou $zone · pridaj';
  }

  @override
  String get waGoalReached => 'Cieľ splnený · pokračuj alebo ukonči';

  @override
  String get waPausedOnIphone => 'Pauza na iPhone';

  @override
  String get waResumed => 'Pokračuje sa';

  @override
  String get waPaused => 'Pozastavené';

  @override
  String waOf(String index, String count) {
    return '$index z $count';
  }

  @override
  String get waStillGoing => 'Ešte cvičíš?';

  @override
  String get waNothingLogged => 'Dlhší čas žiadny zápis.';

  @override
  String get waIphoneUnreachable => 'iPhone nie je dostupný.';

  @override
  String get waKeepGoing => 'Pokračovať';

  @override
  String get waStopOnWatch => 'Zastaviť na hodinkách';

  @override
  String get waStopSavesNothing =>
      'Zastavenie na hodinkách do Zdravia nič neuloží.';

  @override
  String get waNotConnected => 'iPhone nepripojený';

  @override
  String get waNotConnectedKept =>
      'iPhone nepripojený. Série zostávajú v hodinkách.';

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
  String get waBelow => 'Pod · pridaj';

  @override
  String get waAbove => 'Nad · zvoľni';

  @override
  String get waSuggestedSame => 'Návrh · rovnako ako minule';

  @override
  String get waSuggestedOnly => 'Návrh · bez minula';

  @override
  String get waSuggested => 'Navrhnuté';

  @override
  String get waLastTime => 'Minule';

  @override
  String get waEnteredOnPhone => 'Zadané v telefóne';

  @override
  String get waEnteredOther => 'Iné';

  @override
  String get waEnteredShowOthers => 'Zadané v telefóne. Ukázať návrh a minule';

  @override
  String get waUsePhone => 'Použiť z telefónu';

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
  String get waBackToSet => 'Späť k sérii';

  @override
  String get waReps => 'Opakovania';

  @override
  String get waWeight => 'Váha';

  @override
  String get waLoad => 'Záťaž';

  @override
  String get waStopAlert => 'Zastav korunkou alebo ťuknutím';

  @override
  String get waTimeInZone => 'Čas v zóne';

  @override
  String get waNextSegment => 'Ďalší úsek';

  @override
  String get waLeft => 'Zostáva';

  @override
  String get waDistance => 'Vzdialenosť';

  @override
  String get waPace => 'Tempo';

  @override
  String get waAvgHeartRate => 'Priem. tep';

  @override
  String get waTarget => 'Cieľ';

  @override
  String get waPlan => 'Plán';

  @override
  String get waResume => 'Pokračovať';

  @override
  String get waPause => 'Pozastaviť';

  @override
  String get waLockWater => 'Zámok vody';

  @override
  String get waZoneAlerts => 'Upozornenia na zóny';

  @override
  String get waEnd => 'Ukončiť';

  @override
  String get waSkip => 'Preskočiť';

  @override
  String waNextIs(String name) {
    return 'Ďalej: $name';
  }

  @override
  String get waNothingNext => 'Nič ďalšie · posledná séria hotová';

  @override
  String get waStartingOnIphone => 'Začína na iPhone…';

  @override
  String get waWorkout => 'Tréning';

  @override
  String get waOpenOnIphone => 'Otvoriť na iPhone';

  @override
  String get waFollow => 'Sledovať na hodinkách';

  @override
  String get waStart => 'Začať';

  @override
  String get waIphoneAway => 'iPhone mimo dosahu · sync neskôr';

  @override
  String get waNeedsIphone => 'Potrebuje iPhone';

  @override
  String get waNoProgramDay => 'Žiadny deň programu na začatie.';

  @override
  String get waStartOnIphone => 'Začni tréning na iPhone a otvorí sa tu.';

  @override
  String get waOpenApp => 'Otvor Sore Today na iPhone.';

  @override
  String get waComesFromIphone => 'Tréning prichádza z iPhonu.';

  @override
  String get waNext => 'Ďalej';

  @override
  String waSetCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count sérií',
      many: '$count sérií',
      few: '$count série',
      one: '1 séria',
    );
    return '$_temp0';
  }

  @override
  String waExerciseCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count cvikov',
      many: '$count cvikov',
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
      other: '$count úsekov',
      many: '$count úsekov',
      few: '$count úseky',
      one: '1 úsek',
    );
    return '$_temp0';
  }

  @override
  String get waTime => 'Čas';

  @override
  String get waFinishWorkout => 'Dokončiť tréning';

  @override
  String get waDiscard => 'Zahodiť';

  @override
  String get waFinishOffline =>
      'iPhone nepripojený: Dokončiť uloží do Zdravia tu; iPhone to dostane, keď sa jeho appka otvorí.';

  @override
  String get waDiscardQuestion => 'Zahodiť tento tréning?';

  @override
  String get waDiscardWorkout => 'Zahodiť tréning';

  @override
  String get waKeepIt => 'Nechať';

  @override
  String get waDiscardNote => 'Do Zdravia ani do iPhonu sa nič neuloží.';

  @override
  String get waWhere => 'Kde';

  @override
  String get waPool => 'Bazén';

  @override
  String get waOpenWater => 'Otvorená voda';

  @override
  String get waOutdoor => 'Vonku';

  @override
  String get waIndoor => 'Vnútri';

  @override
  String get waHowDidItFeel => 'Aké to bolo?';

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
  String get waPhaseWork => 'Záťaž';

  @override
  String get waPhaseRest => 'Pauza';

  @override
  String get waPhaseCooldown => 'Schladenie';

  @override
  String get waPhaseSteady => 'Rovnomerne';

  @override
  String waWeek(String week) {
    return 'Týždeň $week';
  }

  @override
  String waSetNumber(String index, String count) {
    return 'Séria $index/$count';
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
  String get waTypeSet => 'Séria';

  @override
  String get waTypeWarmup => 'Rozcvička';

  @override
  String get waTypeDrop => 'Drop set';

  @override
  String get waTypePartial => 'Čiastočné opak.';

  @override
  String get waTypeHold => 'Výdrž';

  @override
  String get waTypeMyoRep => 'Myo-rep';

  @override
  String get waTypeExtra => 'Séria navyše';

  @override
  String waSetOf(String kind, String index, String count) {
    return '$kind $index z $count';
  }

  @override
  String waBpm(String bpm) {
    return '$bpm úderov/min';
  }

  @override
  String waBpmUpTo(String bpm) {
    return 'Do $bpm úderov/min';
  }

  @override
  String waBpmFrom(String bpm) {
    return 'Od $bpm úderov/min';
  }

  @override
  String get waTalkFull => 'Dá sa rozprávať v celých vetách';

  @override
  String get waTalkShort => 'Dá sa rozprávať v krátkych vetách';

  @override
  String get waTalkFew => 'Len pár slov naraz';

  @override
  String get waTalkNone => 'Na rozprávanie príliš ťažké';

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
  String get waNothingPlanned => 'Žiadny tréning v pláne';

  @override
  String get waWidgetAbout =>
      'Dnešný tréning alebo séria a pauza rozrobeného tréningu.';

  @override
  String waRestOver(String detail) {
    return 'Koniec pauzy · $detail';
  }

  @override
  String get waNotUpdating => 'Neaktualizuje sa · Otvor appku';

  @override
  String get waSwapOriginal => 'Cvik z plánu';

  @override
  String get waSwapPlanned => 'V pláne';

  @override
  String get waSwapElsewhere => 'Iné vybavenie';

  @override
  String get waSwapSameMuscle => 'Rovnaký sval';
}
