// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Polish (`pl`).
class AppLocalizationsPl extends AppLocalizations {
  AppLocalizationsPl([String locale = 'pl']) : super(locale);

  @override
  String get appName => 'Sore Today';

  @override
  String get ppSearchHint => 'Szukaj po nazwie';

  @override
  String ppCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count planów',
      many: '$count planów',
      few: '$count plany',
      one: '1 plan',
    );
    return '$_temp0';
  }

  @override
  String ppShowResults(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Pokaż $count planów',
      many: 'Pokaż $count planów',
      few: 'Pokaż $count plany',
      one: 'Pokaż 1 plan',
      zero: 'Żaden plan nie pasuje',
    );
    return '$_temp0';
  }

  @override
  String get ppType => 'Typ';

  @override
  String get ppTypePrograms => 'Programy';

  @override
  String get ppTypeOneMuscle => 'Jedna partia mięśni';

  @override
  String get ppTypeRoutines => 'Rutyny';

  @override
  String get ppDays => 'Dni w tygodniu';

  @override
  String ppDaysOf(String days) {
    return '$days dni w tygodniu';
  }

  @override
  String ppOr(String first, String last) {
    return '$first lub $last';
  }

  @override
  String get ppFor => 'Dla kogo';

  @override
  String get ppForAnyone => 'Dla każdego';

  @override
  String get ppForWomen => 'Kobiety';

  @override
  String get ppForMen => 'Mężczyźni';

  @override
  String get ppMadeForWomen => 'Dla kobiet';

  @override
  String get ppMadeForMen => 'Dla mężczyzn';

  @override
  String get ppAllLevels => 'Wszystkie poziomy';

  @override
  String ppLevelRange(String from, String to) {
    return 'od $from do $to';
  }

  @override
  String get ppNothingTitle => 'Żaden plan nie spełnia wszystkiego naraz';

  @override
  String ppNothingLeaveOut(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Usuń jeden z tych filtrów:',
      many: 'Usuń jeden z tych filtrów:',
      few: 'Usuń jeden z tych filtrów:',
      one: 'Usuń ten filtr:',
    );
    return '$_temp0';
  }

  @override
  String get ppNothingMore => 'Wpisz inną nazwę albo użyj mniej filtrów.';

  @override
  String get ppInRoutines => 'W Twoich rutynach';

  @override
  String get ppFolderOwned =>
      'Masz już rutyny z tego folderu. Ponowne dodanie utworzy kopię, a Twoje zostaną bez zmian.';

  @override
  String get ppPlanOwned =>
      'Masz to już u siebie. Ponowne dodanie utworzy kopię, a Twoja wersja zostanie bez zmian.';

  @override
  String ppAddFolder(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Dodaj folder z $count rutynami',
      many: 'Dodaj folder z $count rutynami',
      few: 'Dodaj folder z $count rutynami',
      one: 'Dodaj folder z 1 rutyną',
    );
    return '$_temp0';
  }

  @override
  String get ppFolderLoadFailed => 'Nie udało się odczytać tego folderu.';

  @override
  String get ppAddCopy => 'Dodaj kolejną kopię';

  @override
  String ppAddRoutine(String name) {
    return 'Dodaj: $name';
  }

  @override
  String bpDaysPerWeek(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dni w tygodniu',
      many: '$count dni w tygodniu',
      few: '$count dni w tygodniu',
      one: '1 dzień w tygodniu',
    );
    return '$_temp0';
  }

  @override
  String bpDaysPerWeekRange(int fewest, int most) {
    return '$fewest–$most dni w tygodniu';
  }

  @override
  String get bpOwned => 'W Twoich programach';

  @override
  String get bpOwnedNote =>
      'Masz już ten program. Twoja kopia zachowuje Twoje tygodnie, cykle i treningi.';

  @override
  String get bpStart => 'Rozpocznij program';

  @override
  String get bpOpen => 'Otwórz mój program';

  @override
  String bpWeekOf(String unit, int week, String label) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'Cykl',
      'other': 'Tydzień',
    });
    return '$_temp0 $week · $label';
  }

  @override
  String get bpLoadFailed => 'Nie udało się odczytać tego programu.';

  @override
  String get weekPlanTitle => 'Plan tygodnia';

  @override
  String get weekThisWeek => 'Ten tydzień';

  @override
  String get weekEdit => 'Edytuj plan';

  @override
  String get weekRestDay => 'Dzień wolny';

  @override
  String get weekToday => 'Dzisiaj';

  @override
  String get weekStart => 'Start';

  @override
  String weekStartRoutine(String routine) {
    return 'Zacznij: $routine';
  }

  @override
  String get weekDone => 'Gotowe';

  @override
  String get weekDoneToday => 'Zrobione dzisiaj';

  @override
  String weekMovedFrom(String day) {
    return 'Przeniesione z: $day';
  }

  @override
  String weekMovedTo(String day) {
    return 'Przeniesione na: $day';
  }

  @override
  String get weekMove => 'Przenieś na inny dzień';

  @override
  String weekMoveTitle(String routine) {
    return 'Przenieś na inny dzień: $routine';
  }

  @override
  String get weekMoveHere => 'Przenieś tu trening';

  @override
  String get weekMoveHereTitle => 'Który trening?';

  @override
  String get weekMoveHint => 'Zmieni się tylko ten tydzień';

  @override
  String get weekUndoMoves => 'Cofnij przeniesienia z tego tygodnia';

  @override
  String get weekPlanYourWeek => 'Zaplanuj swój tydzień';

  @override
  String get weekPlanYourWeekHint =>
      'Przypisz rutynę do każdego dnia treningowego, a ekran Dzisiaj pokaże, co masz w planie.';

  @override
  String get weekEditorHint =>
      'Wybierz rutynę na każdy dzień treningowy; pozostałe dni są wolne. Przeniesienie treningu na ekranie Dzisiaj zmienia tylko dany tydzień.';

  @override
  String get weekProgramNote =>
      'Realizujesz teraz program, więc ekran Dzisiaj pokazuje jego dni. Plan tygodnia przejmie stery, gdy żaden program nie będzie aktywny albo Twój będzie wstrzymany.';

  @override
  String weekTrainingDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dni treningowych w tygodniu',
      many: '$count dni treningowych w tygodniu',
      few: '$count dni treningowe w tygodniu',
      one: '1 dzień treningowy w tygodniu',
      zero: 'Brak dni treningowych',
    );
    return '$_temp0';
  }

  @override
  String get weekRoutines => 'Twoje rutyny';

  @override
  String get weekNoRoutines =>
      'Najpierw utwórz rutynę; plan tygodnia składa się z Twoich rutyn.';

  @override
  String get bodyTitle => 'Masa ciała';

  @override
  String get bodyLatest => 'Ostatnio';

  @override
  String get bodyLog => 'Zapisz wagę';

  @override
  String get bodyLogFirst => 'Zapisz swoją wagę';

  @override
  String get bodyLogFirstHint => 'Śledź ją w czasie i w drodze do celu';

  @override
  String get bodyNewTitle => 'Nowe ważenie';

  @override
  String get bodyEditTitle => 'Edytuj ważenie';

  @override
  String bodyWeightField(String unit) {
    return 'Waga ($unit)';
  }

  @override
  String get bodyDate => 'Data';

  @override
  String get bodyInvalid => 'Wpisz wagę';

  @override
  String get bodyReplaces => 'Zastąpi to ważenie z tego dnia.';

  @override
  String get bodySave => 'Zapisz';

  @override
  String get bodyDelete => 'Usuń ważenie';

  @override
  String get bodyDeleted => 'Usunięto ważenie';

  @override
  String get bodyHistory => 'Ważenia';

  @override
  String get bodyEmpty => 'Brak ważeń.';

  @override
  String get bodyChartNeedsTwo => 'Wykres pojawi się po drugim ważeniu.';

  @override
  String get bodyToday => 'Dzisiaj';

  @override
  String get bodyYesterday => 'Wczoraj';

  @override
  String get bodyGoalTitle => 'Docelowa waga';

  @override
  String get bodyGoalHint =>
      'Zmiany w stronę celu są zielone, w przeciwną – bursztynowe.';

  @override
  String get bodyGoalNone => 'Brak celu';

  @override
  String bodyGoalIs(String weight) {
    return 'Cel $weight';
  }

  @override
  String bodyGoalLeft(String amount) {
    return 'zostało $amount';
  }

  @override
  String get bodyGoalReached => 'osiągnięty';

  @override
  String get bodyGoalClear => 'Usuń cel';

  @override
  String get bodyAreaTitle => 'Ciało';

  @override
  String get bodyTabWeight => 'Waga';

  @override
  String get bodyTabMeasurements => 'Pomiary';

  @override
  String get bodyTabPhotos => 'Zdjęcia';

  @override
  String get measureBodyFat => 'Tkanka tłuszczowa';

  @override
  String get measureNeck => 'Szyja';

  @override
  String get measureShoulders => 'Barki';

  @override
  String get measureChest => 'Klatka piersiowa';

  @override
  String get measureWaist => 'Talia';

  @override
  String get measureHips => 'Biodra';

  @override
  String get measureBicepsLeft => 'Lewy biceps';

  @override
  String get measureBicepsRight => 'Prawy biceps';

  @override
  String get measureForearmLeft => 'Lewe przedramię';

  @override
  String get measureForearmRight => 'Prawe przedramię';

  @override
  String get measureThighLeft => 'Lewe udo';

  @override
  String get measureThighRight => 'Prawe udo';

  @override
  String get measureCalfLeft => 'Lewa łydka';

  @override
  String get measureCalfRight => 'Prawa łydka';

  @override
  String get measureLog => 'Zapisz pomiary';

  @override
  String get measureNewTitle => 'Nowe pomiary';

  @override
  String get measureNewHint =>
      'Uzupełnij to, co udało się zmierzyć; resztę zostaw pustą.';

  @override
  String get measureEditTitle => 'Edytuj pomiar';

  @override
  String get measureEmpty =>
      'Brak pomiarów. Mierz się co jakiś czas, żeby zobaczyć, jak zmienia się Twoje ciało.';

  @override
  String get measureNever => 'Bez pomiaru';

  @override
  String get measureInvalid => 'Wpisz sensowną wartość';

  @override
  String get measureReplaces => 'Zastąpi zapis z tego dnia.';

  @override
  String get measureDelete => 'Usuń pomiar';

  @override
  String get measureDeleted => 'Usunięto pomiar';

  @override
  String get measureHistory => 'Historia';

  @override
  String get measureChartNeedsTwo => 'Wykres pojawi się po drugim pomiarze.';

  @override
  String get photoAdd => 'Dodaj zdjęcie';

  @override
  String get photoTake => 'Zrób zdjęcie';

  @override
  String get photoPick => 'Wybierz z biblioteki';

  @override
  String get photoPrivacy =>
      'Zdjęcia postępów zostają na tym telefonie. Nigdy nie są wysyłane, synchronizowane ani dołączane do kopii zapasowych i eksportów tej aplikacji.';

  @override
  String get photoEmpty =>
      'Brak zdjęć postępów. Rób zdjęcie co kilka tygodni w tym samym świetle i pozie.';

  @override
  String get photoPoseFront => 'Przód';

  @override
  String get photoPoseSide => 'Bok';

  @override
  String get photoPoseBack => 'Tył';

  @override
  String get photoPoseNone => 'Bez pozy';

  @override
  String get photoPose => 'Poza';

  @override
  String get photoNewTitle => 'Nowe zdjęcie postępów';

  @override
  String get photoEditTitle => 'Zdjęcie';

  @override
  String get photoCompare => 'Porównaj';

  @override
  String get photoCompareNeedsTwo =>
      'Dodaj zdjęcia z dwóch różnych dni, żeby je porównać.';

  @override
  String get photoDelete => 'Usuń zdjęcie';

  @override
  String get photoDeleteConfirm =>
      'Usunąć to zdjęcie z telefonu? Nie można tego cofnąć.';

  @override
  String get photoCancel => 'Anuluj';

  @override
  String get photoDeleted => 'Usunięto zdjęcie';

  @override
  String get photoFailed =>
      'Nie udało się dodać zdjęcia. Zezwól na dostęp do aparatu lub zdjęć w ustawieniach telefonu.';

  @override
  String get healthAppleHealth => 'Apple Health';

  @override
  String get healthConnect => 'Health Connect';

  @override
  String healthSync(String store) {
    return 'Synchronizuj z $store';
  }

  @override
  String get healthUnavailable => 'Niedostępne na tym urządzeniu.';

  @override
  String get healthNeedsInstall =>
      'Zainstaluj lub zaktualizuj Health Connect, żeby z niego korzystać.';

  @override
  String healthDenied(String store) {
    return 'Nie przyznano dostępu. Możesz na niego zezwolić w $store.';
  }

  @override
  String get wellnessAllow => 'Zezwól na dane o śnie i sercu';

  @override
  String get wellnessAllowHint =>
      'Sen, HRV, tętno, oddech, SpO₂, temperatura. Tylko odczyt.';

  @override
  String get wellnessDelete => 'Usuń dane Wellness';

  @override
  String wellnessDeleteHint(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Zapisanych $count dni',
      many: 'Zapisanych $count dni',
      few: 'Zapisane $count dni',
      one: 'Zapisany 1 dzień',
      zero: 'Brak zapisanych danych',
    );
    return '$_temp0';
  }

  @override
  String get wellnessDeleteTitle => 'Usunąć dane Wellness?';

  @override
  String wellnessDeleteBody(String store) {
    return 'Usunie to wszystkie zapisane noce i check-iny z tego telefonu, a przy włączonej synchronizacji także z Twojego konta. Treningi i masa ciała zostają. $store zachowuje własne dane.';
  }

  @override
  String hbUse(String store) {
    return 'Używaj $store';
  }

  @override
  String hbUseSub(String store) {
    return 'Pobieraj wagę z $store albo zapisuj ją tutaj';
  }

  @override
  String hbOffer(String store) {
    return 'Masz wagę lub inną aplikację, która zapisuje dane w $store? Pobieraj stamtąd wagę, tkankę tłuszczową i beztłuszczową masę ciała. Zostają na tym telefonie.';
  }

  @override
  String hbOn(String store) {
    return 'Waga, tkanka tłuszczowa i beztłuszczowa masa ciała pochodzą z $store i zostają na tym telefonie. Waga zapisana tutaj ma pierwszeństwo danego dnia.';
  }

  @override
  String hbNothing(String store) {
    return 'Nic nie przyszło z $store. Jeśli jest tam Twoja waga, sprawdź, czy Sore Today może ją odczytywać: w aplikacji Zdrowie otwórz swój profil, a potem Aplikacje.';
  }

  @override
  String hbNothingAndroid(String store) {
    return 'Nic nie przyszło z $store. Jeśli jest tam Twoja waga, sprawdź w uprawnieniach aplikacji w $store, czy Sore Today może ją odczytywać.';
  }

  @override
  String hbNothingSub(String store) {
    return 'W $store nic jeszcze nie ma. Zapisz wagę tutaj';
  }

  @override
  String hbFailed(String store) {
    return 'Nie udało się otworzyć $store';
  }

  @override
  String hbFrom(String store) {
    return '$store';
  }

  @override
  String hbSheetFromStore(String store) {
    return 'Ta waga pochodzi z $store; zmień ją lub usuń tam. Waga zapisana tutaj zastąpi ją w tym dniu.';
  }

  @override
  String hbStop(String store) {
    return 'Przestań pobierać z $store';
  }

  @override
  String get hbComposition => 'Skład ciała';

  @override
  String get hbBodyFat => 'Tkanka tłuszczowa';

  @override
  String get hbLeanMass => 'Beztłuszczowa masa ciała';

  @override
  String get hbFatMass => 'Masa tłuszczu';

  @override
  String get hbFatMassHint =>
      'Waga razy procent tkanki tłuszczowej, w dniach, w których są obie wartości.';

  @override
  String hbChangeSince(String change, String day) {
    return '$change od $day';
  }

  @override
  String hbNoneRecent(String day) {
    return '$day · nic z ostatnich 3 miesięcy';
  }

  @override
  String get hbReadAll => 'Odczytaj wszystko ponownie';

  @override
  String hbReadingNow(String store) {
    return 'Odczyt z $store…';
  }

  @override
  String get hbReadJustNow => 'Zaktualizowano przed chwilą';

  @override
  String get hbReadUnderMinute => 'Ostatni odczyt mniej niż minutę temu';

  @override
  String hbReadMinutesAgo(int minutes) {
    return 'Ostatni odczyt $minutes min temu';
  }

  @override
  String hbReadHoursAgo(int hours) {
    return 'Ostatni odczyt $hours godz. temu';
  }

  @override
  String hbReadOn(String day) {
    return 'Ostatni odczyt: $day';
  }

  @override
  String hbReadNothingNew(String store) {
    return 'Nic nowego w $store';
  }

  @override
  String hbReadNew(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count nowych odczytów',
      many: '$count nowych odczytów',
      few: '$count nowe odczyty',
      one: '1 nowy odczyt',
    );
    return '$_temp0';
  }

  @override
  String hbReadFailed(String store) {
    return 'Nie udało się teraz odczytać danych z $store. Pociągnij w dół, żeby spróbować ponownie.';
  }

  @override
  String get hbSumWeight => 'Waga';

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
    return '$count pominięto jako mało prawdopodobne';
  }

  @override
  String hbSumTitle(String store, String parts) {
    return 'Odczytano z $store: $parts';
  }

  @override
  String get remindGroup => 'Plan i przypomnienia';

  @override
  String get remindWeekPlanHint => 'Rutyna na każdy dzień treningowy';

  @override
  String get remindWorkout => 'Przypomnienie o treningu';

  @override
  String get remindWorkoutHint =>
      'W dni z zaplanowanym treningiem, który się jeszcze nie zaczął';

  @override
  String get remindTime => 'Przypomnij o';

  @override
  String get remindDenied =>
      'Powiadomienia dla Sore Today są wyłączone. Zezwól na nie w ustawieniach systemu.';

  @override
  String get remindTitle => 'Czas na trening';

  @override
  String get remindBody => 'Masz dziś zaplanowany trening.';

  @override
  String get remindKeepAwake => 'Nie wygaszaj ekranu';

  @override
  String get ciRemindTitle => 'Poranny check-in';

  @override
  String get ciRemindBody => 'Jak się dziś czujesz? Trzy krótkie pytania.';

  @override
  String get ciRemindRow => 'Przypomnienie o check-inie';

  @override
  String ciRemindAt(String time) {
    return 'Przypomnij mi o $time';
  }

  @override
  String get ciRemindHint =>
      'Jedno powiadomienie, dopóki dzisiejszy check-in czeka.';

  @override
  String get ciRemindNeedsCheckIn =>
      'Działa, gdy codzienny check-in jest włączony.';

  @override
  String get remindKeepAwakeHint => 'Gdy trening jest otwarty';

  @override
  String get rtFreeWorkout => 'Dowolny trening';

  @override
  String get rtEmptyWorkoutTitle => 'Dodaj pierwsze ćwiczenie';

  @override
  String get rtEmptyWorkoutBody =>
      'Trenuj dziś, co chcesz. Na koniec możesz zachować trening jako rutynę.';

  @override
  String get rtReorderExercises => 'Zmień kolejność ćwiczeń';

  @override
  String get rtReorder => 'Zmień kolejność';

  @override
  String get rtReorderHint => 'Przeciągnij ćwiczenie w wybrane miejsce.';

  @override
  String get rtDiscardWorkout => 'Odrzuć trening';

  @override
  String get workoutPause => 'Wstrzymaj trening';

  @override
  String get workoutResumeAction => 'Wznów trening';

  @override
  String get workoutPaused => 'Wstrzymano';

  @override
  String get workoutPausedBody => 'Zegar treningu i licznik przerwy stoją.';

  @override
  String get workoutResume => 'Wznów';

  @override
  String get rtDiscardWorkoutTitle => 'Odrzucić ten trening?';

  @override
  String get rtDiscardWorkoutBody =>
      'Wszystko, co w nim zapisano, zostanie usunięte.';

  @override
  String get rtSaveAsRoutine => 'Zapisz jako rutynę';

  @override
  String get rtRoutineSaved => 'Zapisano w Twoich rutynach';

  @override
  String get rtUpdateRoutine => 'Zaktualizuj rutynę';

  @override
  String get rtUpdateRoutineBody =>
      'Ten trening różni się od tego, co jest w rutynie.';

  @override
  String get rtRoutineUpdated => 'Zaktualizowano rutynę';

  @override
  String get rtRoutineName => 'Nazwa rutyny';

  @override
  String get rtRoutineNameHint => 'np. Góra';

  @override
  String get rtSegmentProgram => 'Program';

  @override
  String get rtSegmentRoutines => 'Rutyny';

  @override
  String get rtNoRoutinesTitle => 'Brak rutyn';

  @override
  String get rtNoRoutinesBody =>
      'Rutyna to trening, który powtarzasz: ćwiczenia i ich serie. Ułóż własną albo zacznij od szablonu.';

  @override
  String get rtNewRoutine => 'Nowa rutyna';

  @override
  String get rtEditRoutine => 'Edytuj rutynę';

  @override
  String get rtRoutineEmptyBody =>
      'Dodaj ćwiczenia, z których składa się ta rutyna.';

  @override
  String get rtRoutinesHint =>
      'Dotknij rutyny, żeby ją zobaczyć · przeciągnij, żeby zmienić kolejność';

  @override
  String get rtBrowseTemplates => 'Gotowe rutyny';

  @override
  String get rtStart => 'Start';

  @override
  String get rtStartWorkout => 'Zacznij trening';

  @override
  String get rtRoutineOptions => 'Opcje rutyny';

  @override
  String get rtNewFolder => 'Nowy folder';

  @override
  String get rtFolderName => 'Nazwa folderu';

  @override
  String get rtRenameFolder => 'Zmień nazwę folderu';

  @override
  String get rtRenameFolderAction => 'Zmień nazwę';

  @override
  String get rtDeleteFolder => 'Usuń folder';

  @override
  String rtDeleteFolderTitle(String name) {
    return 'Usunąć: $name?';
  }

  @override
  String get rtDeleteFolderBody =>
      'Folder zniknie, a jego rutyny zostaną poza folderami.';

  @override
  String get rtFolderOptions => 'Opcje folderu';

  @override
  String get rtNotInFolder => 'Poza folderem';

  @override
  String get rtMoveToFolder => 'Przenieś do folderu';

  @override
  String get rtNoFolder => 'Bez folderu';

  @override
  String rtFolderCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count rutyn',
      many: '$count rutyn',
      few: '$count rutyny',
      one: '1 rutyna',
      zero: 'Pusty',
    );
    return '$_temp0';
  }

  @override
  String rtCollapseFolder(String name) {
    return 'Zwiń: $name';
  }

  @override
  String rtExpandFolder(String name) {
    return 'Rozwiń: $name';
  }

  @override
  String get rtFoldersHint =>
      'Dotknij rutyny, żeby ją zobaczyć · przeciągaj rutyny i foldery, żeby zmienić kolejność lub je przenieść';

  @override
  String get rtDeleteRoutine => 'Usuń';

  @override
  String rtDeleteRoutineTitle(String name) {
    return 'Usunąć: $name?';
  }

  @override
  String get rtDeleteRoutineBody =>
      'Treningi wykonane z tą rutyną zostają w historii.';

  @override
  String get rtRoutineNotFound => 'Tej rutyny już tu nie ma.';

  @override
  String rtLastTrained(String date) {
    return 'Ostatni trening: $date';
  }

  @override
  String get rtAddToRoutines => 'Dodaj do moich rutyn';

  @override
  String get rtAddToPrograms => 'Dodaj do moich programów';

  @override
  String rtRoutineAdded(String name) {
    return 'Dodano do Twoich rutyn: $name';
  }

  @override
  String rtProgramStarted(String name) {
    return 'Twój program to teraz $name';
  }

  @override
  String rtDayCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dni',
      many: '$count dni',
      few: '$count dni',
      one: '1 dzień',
    );
    return '$_temp0';
  }

  @override
  String get rtStartEmptyWorkout => 'Zacznij pusty trening';

  @override
  String get rtTodayTitle => 'Trenujemy?';

  @override
  String get rtMyRoutines => 'Moje rutyny';

  @override
  String get rtAllRoutines => 'Wszystkie rutyny';

  @override
  String get rtWorkoutInProgress => 'Trening w toku';

  @override
  String get rtOtherWorkout => 'Inny trening';

  @override
  String get rtOtherWorkoutBody =>
      'Zrób dziś coś innego. Twój program zostaje tam, gdzie jest.';

  @override
  String get rtOpenWorkoutTitle => 'Trening jest w toku';

  @override
  String rtOpenWorkoutBody(String name) {
    return '$name: trening jeszcze nieukończony.';
  }

  @override
  String get rtFinishAndStartNew => 'Zakończ go i zacznij nowy';

  @override
  String get rtContinueWorkout => 'Kontynuuj trening';

  @override
  String get leaveWorkoutTitle => 'Wyjść z tego treningu?';

  @override
  String get leaveWorkoutBody =>
      'Będzie trwał, dopóki go nie zakończysz albo nie odrzucisz.';

  @override
  String get keepWorkoutRunning => 'Zostaw trening włączony';

  @override
  String get workoutInProgressResume => 'Wznów';

  @override
  String get workoutPausedBarTitle => 'Trening wstrzymany';

  @override
  String get workoutPausedBarOpen => 'Otwórz';

  @override
  String get workoutInProgressBarHint => 'Otwórz trening w toku';

  @override
  String rtPausedBodyPlain(String day) {
    return 'Twoje miejsce jest zapisane: gdy wrócisz, następny będzie $day.';
  }

  @override
  String get editProgramTitle => 'Edytuj program';

  @override
  String get editDayTitle => 'Edytuj dzień';

  @override
  String get editEdit => 'Edytuj';

  @override
  String get editClose => 'Zamknij';

  @override
  String get editDone => 'Gotowe';

  @override
  String get editAdd => 'Dodaj';

  @override
  String get editCreate => 'Utwórz';

  @override
  String get editSaved => 'Zapisano program';

  @override
  String get editFewer => 'Mniej';

  @override
  String get editMore => 'Więcej';

  @override
  String get editDragHandle => 'Przeciągnij, żeby zmienić kolejność';

  @override
  String get editDuplicate => 'Duplikuj';

  @override
  String editCopyName(String name) {
    return '$name (kopia)';
  }

  @override
  String get editDiscard => 'Odrzuć';

  @override
  String get editDiscardTitle => 'Odrzucić zmiany?';

  @override
  String get editDiscardBody => 'Zmiany w tym miejscu nie zostały zapisane.';

  @override
  String get unsavedTitle => 'Zapisać zmiany?';

  @override
  String get unsavedKeepEditing => 'Edytuj dalej';

  @override
  String get editCannotSave =>
      'Nie można tego jeszcze zapisać. Sprawdź nazwy programu i jego dni.';

  @override
  String get editNameRequired => 'Nadaj nazwę.';

  @override
  String get editProblemProgramName => 'Program musi mieć nazwę';

  @override
  String get editProblemDayName => 'Każdy dzień musi mieć nazwę';

  @override
  String get editProblemNoDays => 'Dodaj co najmniej jeden dzień';

  @override
  String get editDayName => 'Nazwa dnia';

  @override
  String get editExtraSets => 'Dodatkowe serie dozwolone';

  @override
  String get editDayHint =>
      'Dotknij, żeby zobaczyć serie · przytrzymaj lub przeciągnij, żeby zmienić kolejność · przesuń, żeby usunąć';

  @override
  String get editDayEmptyTitle => 'Brak ćwiczeń';

  @override
  String get editDayEmptyBody => 'Dopóki jakiegoś nie dodasz, to dzień wolny.';

  @override
  String get editAddExercise => 'Dodaj ćwiczenie';

  @override
  String get editExerciseOptions => 'Opcje ćwiczenia';

  @override
  String get editSets => 'Edytuj serie';

  @override
  String get editReplaceExercise => 'Zamień ćwiczenie';

  @override
  String get editSupersetWithNext => 'Superseria z następnym';

  @override
  String get editLeaveSuperset => 'Wyjmij z superserii';

  @override
  String get editSupersetOptions => 'Opcje superserii';

  @override
  String get editSupersetAdd => 'Dodaj ćwiczenie do superserii';

  @override
  String get editSupersetUnlink => 'Rozłącz';

  @override
  String get editSupersetRemove => 'Usuń superserię';

  @override
  String get editSupersetRemoved => 'Usunięto superserię.';

  @override
  String get editSupersetHelp =>
      'Po jednej serii każdego ćwiczenia z rzędu to jedna runda, potem przerwa.';

  @override
  String get editRounds => 'Rundy';

  @override
  String get editRoundRest => 'Przerwa po każdej rundzie';

  @override
  String editRoundNumber(int number) {
    return 'Runda $number';
  }

  @override
  String get editAddRound => 'Dodaj rundę';

  @override
  String get editRemoveRound => 'Usuń rundę';

  @override
  String editSupersetRounds(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count rund',
      many: '$count rund',
      few: '$count rundy',
      one: '1 runda',
    );
    return '$_temp0';
  }

  @override
  String editSupersetRest(String rest) {
    return 'przerwa $rest po każdej rundzie';
  }

  @override
  String get editRemoveExercise => 'Usuń';

  @override
  String editExerciseRemoved(String name) {
    return 'Usunięto: $name';
  }

  @override
  String get editWarmups => 'Serie rozgrzewkowe';

  @override
  String get editAllSets => 'Wszystkie serie';

  @override
  String get editAddSet => 'Dodaj serię';

  @override
  String get editRemoveSet => 'Usuń serię';

  @override
  String get editRepsHint => 'Powt., np. 8-12';

  @override
  String get editTimeHint => 'Czas, np. 30 s';

  @override
  String get editTextHint => 'Cel';

  @override
  String get editRirTooltip => 'Docelowy wysiłek (RIR)';

  @override
  String get editRirNone => 'Bez RIR';

  @override
  String get editRirNoneLong => 'Bez celu RIR';

  @override
  String get editRirFailure => 'RIR 0 · do upadku';

  @override
  String get editRestTooltip => 'Przerwa po serii';

  @override
  String get editRestNone => 'Nie ustawiono przerwy';

  @override
  String get editIntensityHint =>
      'Dodawane po ostatniej serii roboczej: drop sety, częściowe, myo-reps, przytrzymania.';

  @override
  String get editFieldTarget => 'Cel';

  @override
  String get editPercentAdd => 'Obciążenie w % 1RM';

  @override
  String get editPercentField => '% 1RM';

  @override
  String get editPercentHint => '75-80';

  @override
  String get editPercentMaxOf => '1RM ćwiczenia';

  @override
  String get editPercentMaxAnother => 'Inne ćwiczenie';

  @override
  String editPercentMaxKnown(String weight) {
    return '≈ $weight z ostatnich 4 miesięcy';
  }

  @override
  String get editPercentMaxUnknown =>
      'Jeszcze nieznany: brak ostatnich serii po maks. 12 powtórzeń';

  @override
  String get editPercentMaxBodyweight =>
      'Ćwiczenie z masą własną: ciężar nie jest wyliczany';

  @override
  String get editFieldLoad => 'Obciążenie';

  @override
  String get editFieldLoadHint => '-25%';

  @override
  String get editFieldRange => 'Zakres ruchu';

  @override
  String get editFieldRangeHint => 'np. połowa w rozciągnięciu';

  @override
  String get editFieldSeconds => 'Sekundy';

  @override
  String get editFieldPosition => 'Pozycja';

  @override
  String get editFieldPositionHint => 'np. rozciągnięcie';

  @override
  String get editFieldTechnique => 'Technika';

  @override
  String get editFieldTechniqueHint => 'np. rest-pause';

  @override
  String get editNotes => 'Notatki';

  @override
  String get editRestNote => 'Przerwa słownie';

  @override
  String get editRestNoteHint => 'np. 2–3 min';

  @override
  String get editSlotNote => 'Notatka do ćwiczenia';

  @override
  String get editSlotNoteHint => 'Wskazówka do tego ćwiczenia w tym dniu';

  @override
  String get editReachTitle => 'Których tygodni dotyczy zmiana?';

  @override
  String editReachThisWeek(int week) {
    return 'Tylko tydzień $week';
  }

  @override
  String get editReachThisWeekHint =>
      'Wszystkie inne tygodnie zostają bez zmian.';

  @override
  String editReachFromThisWeek(int week) {
    return 'Od tygodnia $week';
  }

  @override
  String editReachFromThisWeekHint(int week, int last) {
    return 'Tygodnie $week–$last. Wcześniejsze zostają bez zmian.';
  }

  @override
  String get editReachEveryWeek => 'Każdy tydzień';

  @override
  String editReachEveryWeekHint(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Wszystkie $count tygodni, także te już przetrenowane.',
      many: 'Wszystkie $count tygodni, także te już przetrenowane.',
      few: 'Wszystkie $count tygodnie, także te już przetrenowane.',
      one: 'Cały program.',
    );
    return '$_temp0';
  }

  @override
  String get editReachCycleNote =>
      'Nowy cykl powtarza program tydzień po tygodniu w takiej postaci, w jakiej go tu zostawisz.';

  @override
  String get editProgramName => 'Nazwa programu';

  @override
  String get editProgramNameHint => 'np. Góra / Dół';

  @override
  String get editProgramSummary => 'Podsumowanie';

  @override
  String get editProgramSummaryHint => 'Jedno lub dwa zdania o programie';

  @override
  String get editProgramDescription => 'Opis';

  @override
  String get editProgramDescriptionHint =>
      'Jak go realizować i jak progresować';

  @override
  String get editDays => 'Dni';

  @override
  String editDaysOfWeek(int week) {
    return 'Dni w takiej postaci, jaką mają w tygodniu $week. Dotknij, żeby otworzyć ćwiczenia.';
  }

  @override
  String get editNoDays => 'Brak dni. Dodaj pierwszy.';

  @override
  String get editAddDay => 'Dodaj dzień';

  @override
  String get editDayOptions => 'Opcje dnia';

  @override
  String get editDayExercises => 'Edytuj ćwiczenia';

  @override
  String get editDayKept =>
      'Ten dzień ma zapisane treningi, więc zostaje. Usuń z niego ćwiczenia, żeby był dniem wolnym.';

  @override
  String get editRemoveDay => 'Usuń dzień';

  @override
  String editDayRemoved(String name) {
    return 'Usunięto: $name';
  }

  @override
  String get editPickWeek => 'Pokaż inny tydzień';

  @override
  String get editPlanByWeeks => 'Planuj tygodniami';

  @override
  String get editPlanByWeeksBody =>
      'Dla planu, który zmienia się z tygodnia na tydzień: bloki, deloady, progresja. Bez tygodni to zwykły zestaw rutyn.';

  @override
  String get editAddWeeks => 'Dodaj tygodnie';

  @override
  String get editAddWeek => 'Dodaj tydzień';

  @override
  String get editWeeksCount => 'Tygodnie';

  @override
  String get editDaysCount => 'Dni';

  @override
  String get editBlockName => 'Nazwa bloku';

  @override
  String get editBlockNameHint => 'np. Baza, Deload';

  @override
  String editWholeBlock(int first, int last) {
    return 'Zmień nazwę całego bloku (tygodnie $first–$last)';
  }

  @override
  String get editWeekNote => 'Notatka do tygodnia';

  @override
  String get editWeekNoteHint => 'O co chodzi w tym tygodniu';

  @override
  String get editRemoveWeek => 'Usuń tydzień';

  @override
  String get editWeekLocked =>
      'Tygodnie już przetrenowane w tym cyklu zachowują swoje miejsce, żeby dziennik został przy właściwym tygodniu.';

  @override
  String editWeekDuplicated(int week, int copy) {
    return 'Skopiowano tydzień $week jako tydzień $copy';
  }

  @override
  String editWeekRemoved(int week) {
    return 'Usunięto tydzień $week';
  }

  @override
  String get editNoSchedule =>
      'Bez stałych dni: dni robisz po kolei, kiedy trenujesz.';

  @override
  String get editSetSchedule => 'Zaplanuj dni tygodnia';

  @override
  String get editRemoveSchedule => 'Usuń harmonogram';

  @override
  String editScheduleDay(String weekday) {
    return 'Co trenować: $weekday';
  }

  @override
  String get editReset => 'Przywróć wersję z importu';

  @override
  String get editResetTitle => 'Zresetować program?';

  @override
  String get editResetBody =>
      'Plan wróci do postaci z importu. Dziennik zostaje. Nic się nie zapisze, dopóki nie zapiszesz zmian.';

  @override
  String get editResetConfirm => 'Resetuj';

  @override
  String get editNewProgram => 'Nowy program';

  @override
  String get dayPlanned => 'Zaplanowane';

  @override
  String exerciseCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ćwiczeń',
      many: '$count ćwiczeń',
      few: '$count ćwiczenia',
      one: '1 ćwiczenie',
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
  String get warmupEmptyBar => 'pusta sztanga';

  @override
  String get intensityLight => 'lekko';

  @override
  String get intensityModerate => 'średnio';

  @override
  String get intensityHeavy => 'ciężko';

  @override
  String tempoLabel(String tempo) {
    return 'tempo $tempo';
  }

  @override
  String get extraSetsAllowed => 'dodatkowe serie dozwolone';

  @override
  String planRest(String rest) {
    return 'przerwa $rest';
  }

  @override
  String get viewPlan => 'Zobacz plan';

  @override
  String pausedSince(String date) {
    return 'Od $date';
  }

  @override
  String pausedBody(String unit, String day, int week) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'cykl',
      'other': 'tydzień',
    });
    return 'Twoje miejsce jest zapisane: gdy wrócisz, następny będzie $day, $_temp0 $week.';
  }

  @override
  String pausedBodyDone(String unit) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'przebieg',
      'other': 'cykl',
    });
    return 'Ten $_temp0 jest ukończony. Wznów program, żeby zacząć następny.';
  }

  @override
  String get resumeProgram => 'Wznów program';

  @override
  String cycleLabel(String unit, int cycle) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'Przebieg',
      'other': 'Cykl',
    });
    return '$_temp0 $cycle';
  }

  @override
  String cycleDoneSummary(String unit, int done, int total) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'przebieg',
      'other': 'cykl',
    });
    return 'Zrobione treningi: $done z $total. Zacznij następny $_temp0, żeby przejść program jeszcze raz; ten zostaje w historii.';
  }

  @override
  String startCycle(String unit, int cycle) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'przebieg',
      'other': 'cykl',
    });
    return 'Zacznij $_temp0 $cycle';
  }

  @override
  String lookBack(String unit) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'przebieg',
      'other': 'cykl',
    });
    return 'Zobacz ten $_temp0';
  }

  @override
  String get planOfTheDay => 'Plan dnia';

  @override
  String moreExercises(int count) {
    return '+ jeszcze $count';
  }

  @override
  String get thisWeek => 'Ten tydzień';

  @override
  String workoutsOf(int done, int total) {
    return '$done/$total';
  }

  @override
  String dayNumber(int number) {
    return 'Dzień $number';
  }

  @override
  String weekNote(String unit, int week) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'cykl',
      'other': 'tydzień',
    });
    return 'Notatka: $_temp0 $week';
  }

  @override
  String get lastWorkout => 'Ostatni trening';

  @override
  String get dayToday => 'dzisiaj';

  @override
  String get dayYesterday => 'wczoraj';

  @override
  String daysAgo(int days) {
    return '$days dni temu';
  }

  @override
  String programAdded(String program) {
    return 'Dodano do Twoich programów: $program';
  }

  @override
  String get obSkipSetup => 'Pomiń konfigurację';

  @override
  String get obSkip => 'Pomiń';

  @override
  String get obBack => 'Wstecz';

  @override
  String get obContinue => 'Dalej';

  @override
  String obProgress(int step, int total) {
    return 'Krok $step z $total';
  }

  @override
  String get obWelcomeTitle => 'Witaj w Sore Today';

  @override
  String get obWelcomeBody =>
      'Cały Twój trening w jednym miejscu. Oto, co możesz tu robić:';

  @override
  String get obWelcomeProgram => 'Realizuj program';

  @override
  String get obWelcomeProgramHint =>
      'Tydzień po tygodniu, z zaplanowanymi seriami, powtórzeniami i wysiłkiem.';

  @override
  String get obWelcomeRoutines => 'Układaj własne rutyny';

  @override
  String get obWelcomeRoutinesHint =>
      'Zapisuj ulubione treningi i zaczynaj je jednym dotknięciem.';

  @override
  String get obWelcomeSmart => 'Zrób Smart trening';

  @override
  String get obWelcomeSmartHint =>
      'Dopasowany do siłowni, w której jesteś, i do wypoczętych mięśni.';

  @override
  String get obWelcomeProgress => 'Śledź postępy';

  @override
  String get obWelcomeProgressHint =>
      'Każda seria i rekord oraz to, jak rośnie Twoja siła.';

  @override
  String get obWelcomeStart => 'Zaczynamy';

  @override
  String get obWelcomeTime =>
      'Zajmie to około minuty. Wszystko możesz później zmienić.';

  @override
  String get obGoalTitle => 'Jaki jest Twój główny cel?';

  @override
  String get obGoalHint =>
      'Dzięki temu podpowiemy odpowiednie programy i treningi.';

  @override
  String get obGoalLoseFat => 'Redukcja tłuszczu';

  @override
  String get obGoalLoseFatHint =>
      'Trenuj regularnie i zachowaj siłę podczas redukcji.';

  @override
  String get obGoalGeneral => 'Ogólna forma';

  @override
  String get obGoalGeneralHint => 'Dobra forma, sprawność i zdrowie.';

  @override
  String get obGoalMuscle => 'Budowa mięśni';

  @override
  String get obGoalMuscleHint =>
      'Rozwijaj mięśnie odpowiednią objętością treningu.';

  @override
  String get obGoalStrength => 'Większa siła';

  @override
  String get obGoalStrengthHint => 'Podnoś więcej w głównych bojach.';

  @override
  String get obExpTitle => 'Od jak dawna trenujesz siłowo?';

  @override
  String get obExpHint =>
      'Żeby podpowiedzi od razu były na właściwym poziomie.';

  @override
  String get obExpBeginner => 'Dopiero zaczynam';

  @override
  String get obExpBeginnerHint => 'Mniej niż rok albo start dzisiaj.';

  @override
  String get obExpIntermediate => 'Od jakiegoś czasu';

  @override
  String get obExpIntermediateHint =>
      'Od roku do trzech lat regularnego treningu.';

  @override
  String get obExpAdvanced => 'Od wielu lat';

  @override
  String get obExpAdvancedHint =>
      'Ponad trzy lata i dobrze znasz swoje wyniki.';

  @override
  String get obDaysTitle => 'Ile dni w tygodniu możesz trenować?';

  @override
  String get obDaysHint =>
      'Oceń to realnie: regularność wygrywa z idealnym planem.';

  @override
  String obDaysCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dni w tygodniu',
      many: '$count dni w tygodniu',
      few: '$count dni w tygodniu',
      one: '1 dzień w tygodniu',
    );
    return '$_temp0';
  }

  @override
  String get obDays2Hint => 'Całe ciało, dwa razy w tygodniu';

  @override
  String get obDays3Hint => 'Klasyka na początek';

  @override
  String get obDays4Hint => 'Góra i dół, po dwa razy';

  @override
  String get obDays5Hint => 'Więcej czasu na każdy mięsień';

  @override
  String get obDays6Hint => 'Dla bardzo zdeterminowanych';

  @override
  String get obPlaceTitle => 'Gdzie trenujesz?';

  @override
  String get obPlaceHint =>
      'Ustawimy Twoją siłownię, żeby pokazywać tylko ćwiczenia, które da się tam zrobić.';

  @override
  String get obPlaceCommercial => 'Siłownia komercyjna';

  @override
  String get obPlaceCommercialHint => 'Sztangi, maszyny, wyciągi i hantle.';

  @override
  String get obPlaceHome => 'Domowa siłownia';

  @override
  String get obPlaceHomeHint => 'Hantle, ławka, gumy i drążek.';

  @override
  String get obPlaceHotel => 'Hotel lub podróż';

  @override
  String get obPlaceHotelHint => 'Mała siłownia z hantlami i ławką.';

  @override
  String get obPlaceBodyweight => 'Tylko masa własna';

  @override
  String get obPlaceBodyweightHint => 'Zupełnie bez sprzętu.';

  @override
  String get obPlaceFooter =>
      'Sprzęt możesz zmienić w każdej chwili: Ustawienia → Siłownie.';

  @override
  String get obGymNameCommercial => 'Moja siłownia';

  @override
  String get obGymNameHome => 'Domowa siłownia';

  @override
  String get obGymNameHotel => 'Siłownia hotelowa';

  @override
  String get obGymNameBodyweight => 'Masa własna';

  @override
  String get obHistoryTitle => 'Przenieś swoją historię';

  @override
  String get obHistoryHint =>
      'Korzystasz z innej aplikacji? Zabierz swoje treningi, żeby zachować rekordy i postępy.';

  @override
  String get srcHevyHow =>
      'W Hevy wejdź w Profile → Settings → Export & Import Data → Export Workouts i zapisz plik CSV w Plikach.';

  @override
  String get srcStrongHow =>
      'W Strong wejdź w Profile → Settings → Export Strong Data i zapisz plik CSV w Plikach.';

  @override
  String get srcFitNotesHow =>
      'W FitNotes wejdź w Settings → Spreadsheet Export, wyeksportuj treningi jako CSV i zapisz plik w Plikach.';

  @override
  String get srcFitbodHow =>
      'W Fitbod wejdź w Settings → Export Workout Data i zapisz plik CSV w Plikach.';

  @override
  String get srcSoreToday => 'SoreToday (stara aplikacja)';

  @override
  String get srcSoreTodayHow =>
      'W starej aplikacji SoreToday wejdź w Settings → Export progress i zapisz plik. Przeniesie Twój program, dziennik i notatki.';

  @override
  String get srcSoreTodayCsvHow =>
      'W Sore Today wejdź w Ustawienia → Eksportuj CSV i zapisz plik. Wybierz workouts.csv (jeśli eksport to plik .zip, najpierw go rozpakuj).';

  @override
  String get srcChooseFile => 'Wybierz plik eksportu';

  @override
  String get srcFresh => 'Zaczynam od zera';

  @override
  String get srcFreshHint =>
      'Nic do przeniesienia. Dziennik zacznie się od pierwszego treningu.';

  @override
  String srcImportedTitle(String app) {
    return 'Zaimportowano z $app';
  }

  @override
  String srcImportedWorkouts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count treningów',
      many: '$count treningów',
      few: '$count treningi',
      one: '1 trening',
    );
    return '$_temp0';
  }

  @override
  String srcImportedExercises(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count nowych ćwiczeń',
      many: '$count nowych ćwiczeń',
      few: '$count nowe ćwiczenia',
      one: '1 nowe ćwiczenie',
    );
    return '$_temp0';
  }

  @override
  String srcImportedSets(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count serii',
      many: '$count serii',
      few: '$count serie',
      one: '1 seria',
    );
    return '$_temp0';
  }

  @override
  String get srcScreenTitle => 'Importuj z innej aplikacji';

  @override
  String get srcScreenHint =>
      'Wybierz aplikację, w której masz treningi. Nic się nie zapisze, dopóki nie sprawdzisz, co zostanie dodane.';

  @override
  String get obStartTitle => 'Od czego chcesz zacząć?';

  @override
  String get obStartHint =>
      'Wybierz jedno. Pozostałe opcje są o jedno dotknięcie na ekranie Dzisiaj.';

  @override
  String get obStartProgram => 'Gotowy program';

  @override
  String get obStartProgramHint =>
      'Wybierz sprawdzony plan, a aplikacja powie Ci, co robić każdego dnia.';

  @override
  String get obStartSmart => 'Zrób Smart trening';

  @override
  String get obStartSmartHint =>
      'Codziennie nowy trening dopasowany do siłowni, celu i regeneracji.';

  @override
  String get obStartRoutine => 'Własna rutyna';

  @override
  String get obStartRoutineHint => 'Wybierz ćwiczenia i zapisz je jako rutynę.';

  @override
  String get obStartWorkout => 'Po prostu zacznij trening';

  @override
  String get obStartWorkoutHint =>
      'Zacznij od pustego i dodawaj ćwiczenia po drodze.';

  @override
  String get todayMorning => 'Dzień dobry';

  @override
  String get todayAfternoon => 'Dzień dobry';

  @override
  String get todayEvening => 'Dobry wieczór';

  @override
  String get todayStatusNew => 'Czas na Twój pierwszy trening.';

  @override
  String get todayStatusDone => 'Dobra robota. Teraz odpocznij.';

  @override
  String get todayStartTitle => 'Zacznij trening';

  @override
  String get todayStartBody =>
      'Zacznij pusty i dodawaj ćwiczenia po drodze albo wybierz jedną ze swoich rutyn poniżej.';

  @override
  String get gsTitle => 'Pierwsze kroki';

  @override
  String gsProgress(int done, int total) {
    return 'Zrobione: $done z $total';
  }

  @override
  String get gsHide => 'Ukryj';

  @override
  String get gsGym => 'Ustaw swoją siłownię';

  @override
  String get gsGymHint => 'Zobaczysz tylko ćwiczenia, które da się tam zrobić.';

  @override
  String get gsPlan => 'Wybierz program lub utwórz rutynę';

  @override
  String get gsPlanHint => 'Miej plan gotowy do startu jednym dotknięciem.';

  @override
  String get gsImport => 'Zaimportuj historię';

  @override
  String get gsImportHint => 'Z Hevy, Strong, FitNotes, Fitbod lub SoreToday.';

  @override
  String get gsWorkout => 'Zapisz pierwszy trening';

  @override
  String get gsWorkoutHint => 'Zacznij teraz i dodawaj ćwiczenia po drodze.';

  @override
  String get gsDone => 'Gotowe';

  @override
  String get rtEmptyTitle => 'Co to jest rutyna?';

  @override
  String get rtEmptyBody =>
      'Trening, który zapisujesz: Twoje ćwiczenia i serie, gotowe do startu jednym dotknięciem.';

  @override
  String get rtCreateRoutine => 'Utwórz rutynę';

  @override
  String get settingsSetupAgain => 'Uruchom konfigurację ponownie';

  @override
  String get settingsSetupAgainHint =>
      'Cel, siłownia i historia, jak przy pierwszym uruchomieniu.';

  @override
  String get dayNotFound => 'Ten dzień nie należy do programu.';

  @override
  String get restDayBody =>
      'Dzień wolny. Nic do trenowania; regeneracja jest częścią planu.';

  @override
  String finishedOn(String date) {
    return 'Ukończono $date';
  }

  @override
  String startedOn(String date) {
    return 'Rozpoczęto $date';
  }

  @override
  String setsLoggedTotal(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Zapisano $count serii',
      many: 'Zapisano $count serii',
      few: 'Zapisano $count serie',
      one: 'Zapisano 1 serię',
    );
    return '$_temp0';
  }

  @override
  String get viewInHistory => 'zobacz w historii';

  @override
  String setsLogged(int logged, int planned) {
    return 'Serie: $logged/$planned';
  }

  @override
  String supersetLabel(String group) {
    return 'Superseria $group';
  }

  @override
  String get workingSets => 'Serie robocze';

  @override
  String get intensitySets => 'Serie intensyfikujące';

  @override
  String get trainThisNext => 'Zrób ten dzień jako następny';

  @override
  String get resumeToTrainTitle => 'Program jest wstrzymany';

  @override
  String get resumeToTrainBody => 'Rozpoczęcie tego treningu wznowi program.';

  @override
  String get resumeAndStart => 'Wznów i zacznij';

  @override
  String get actionCancel => 'Anuluj';

  @override
  String get aboutProgram => 'O programie';

  @override
  String get aboutRoutines => 'O rutynach';

  @override
  String programVersion(String version) {
    return 'v$version';
  }

  @override
  String cycleProgress(String unit) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'przebieg',
      'other': 'cykl',
    });
    return 'Postęp: $_temp0';
  }

  @override
  String get intensityTechniques => 'Techniki intensyfikujące';

  @override
  String get weeklySchedule => 'Harmonogram tygodnia';

  @override
  String weeksTitle(String unit) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'Cykle',
      'other': 'Tygodnie',
    });
    return '$_temp0';
  }

  @override
  String get currentWeek => 'Bieżący';

  @override
  String get manageProgram => 'Zarządzaj programem';

  @override
  String get pauseProgram => 'Wstrzymaj program';

  @override
  String get pauseProgramHint =>
      'Na przerwę lub trening poza programem. Twoje miejsce zostanie zapisane.';

  @override
  String get resumeProgramHint =>
      'Kontynuuj od miejsca, w którym program został wstrzymany.';

  @override
  String startCycleHint(String unit) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'cykl',
      'other': 'tydzień',
    });
    String _temp1 = intl.Intl.selectLogic(unit, {
      'cycle': 'przebieg',
      'other': 'cykl',
    });
    return 'Program rusza od nowa: $_temp0 1. Ten $_temp1 zostaje w historii.';
  }

  @override
  String restartCycle(String unit, int cycle) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'przebieg',
      'other': 'cykl',
    });
    return 'Zacznij od nowa $_temp0 $cycle';
  }

  @override
  String restartCycleHint(String unit, int count) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'przebieg',
      'other': 'cykl',
    });
    String _temp1 = intl.Intl.selectLogic(unit, {
      'cycle': 'przebieg',
      'other': 'cykl',
    });
    String _temp2 = intl.Intl.selectLogic(unit, {
      'cycle': 'przebieg',
      'other': 'cykl',
    });
    String _temp3 = intl.Intl.selectLogic(unit, {
      'cycle': 'przebieg',
      'other': 'cykl',
    });
    String _temp4 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Usuwa $count treningów, które zawiera ten $_temp0, i zaczyna go od nowa.',
      many:
          'Usuwa $count treningów, które zawiera ten $_temp1, i zaczyna go od nowa.',
      few:
          'Usuwa $count treningi, które zawiera ten $_temp2, i zaczyna go od nowa.',
      one: 'Usuwa 1 trening, który zawiera ten $_temp3, i zaczyna go od nowa.',
    );
    return '$_temp4';
  }

  @override
  String restartCycleNothing(String unit) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'przebieg',
      'other': 'cykl',
    });
    return 'Ten $_temp0 nie ma jeszcze żadnych zapisów.';
  }

  @override
  String get programLibrary => 'Programy';

  @override
  String get programLibraryHint =>
      'Przełącz na inny program lub zaimportuj nowy.';

  @override
  String nextCycleTitle(String unit, int cycle) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'przebieg',
      'other': 'cykl',
    });
    return 'Zacząć $_temp0 $cycle?';
  }

  @override
  String nextCycleBody(String unit, int cycle) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'cykl',
      'other': 'tydzień',
    });
    String _temp1 = intl.Intl.selectLogic(unit, {
      'cycle': 'przebieg',
      'other': 'cykl',
    });
    return 'Program rusza od nowa: $_temp0 1. Wszystko, co zawiera $_temp1 $cycle, zostaje w historii.';
  }

  @override
  String get nextCycleConfirm => 'Start';

  @override
  String restartCycleTitle(String unit, int cycle) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'przebieg',
      'other': 'cykl',
    });
    return 'Zacząć od nowa $_temp0 $cycle?';
  }

  @override
  String restartCycleBody(String unit, int count) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'przebieg',
      'other': 'cykl',
    });
    String _temp1 = intl.Intl.selectLogic(unit, {
      'cycle': 'przebieg',
      'other': 'cykl',
    });
    String _temp2 = intl.Intl.selectLogic(unit, {
      'cycle': 'przebieg',
      'other': 'cykl',
    });
    String _temp3 = intl.Intl.selectLogic(unit, {
      'cycle': 'przebieg',
      'other': 'cykl',
    });
    String _temp4 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count treningów, które zawiera ten $_temp0, zostanie usuniętych razem ze wszystkimi seriami.',
      many:
          '$count treningów, które zawiera ten $_temp1, zostanie usuniętych razem ze wszystkimi seriami.',
      few:
          '$count treningi, które zawiera ten $_temp2, zostaną usunięte razem ze wszystkimi seriami.',
      one:
          '1 trening, który zawiera ten $_temp3, zostanie usunięty razem ze wszystkimi seriami.',
    );
    String _temp5 = intl.Intl.selectLogic(unit, {
      'cycle': 'przebiegi',
      'other': 'cykle',
    });
    return '$_temp4 Pozostałe $_temp5 i Twoje notatki zostają. Nie można tego cofnąć.';
  }

  @override
  String get restartCycleConfirm => 'Usuń i zacznij od nowa';

  @override
  String get noProgramTitle => 'Brak programu';

  @override
  String get noProgramBody =>
      'Program planuje trening tydzień po tygodniu: które dni, jakie ćwiczenia, ile serii i jak ciężko. Wybierz gotowy, a aplikacja powie Ci, co robić każdego dnia.';

  @override
  String get noProgramBrowse => 'Przeglądaj programy';

  @override
  String get importProgram => 'Importuj z pliku';

  @override
  String get libraryEmpty =>
      'Na tym urządzeniu nie ma jeszcze programów. Zaimportuj plik programu lub eksport z SoreToday.';

  @override
  String get importNotAProgram =>
      'Ten plik nie jest ani programem, ani eksportem z SoreToday.';

  @override
  String get programActive => 'Aktywny';

  @override
  String get programOptions => 'Opcje programu';

  @override
  String get useProgram => 'Używaj tego programu';

  @override
  String get deleteProgram => 'Usuń program';

  @override
  String switchProgramTitle(String program) {
    return 'Przełączyć na $program?';
  }

  @override
  String switchProgramBody(String current) {
    return '$current zachowa swój cykl i dziennik, więc możesz wrócić w każdej chwili.';
  }

  @override
  String get switchProgramBodyFirst => 'Będzie to program, który realizujesz.';

  @override
  String get switchProgramConfirm => 'Przełącz';

  @override
  String deleteProgramTitle(String program) {
    return 'Usunąć $program?';
  }

  @override
  String get deleteProgramBody =>
      'Program zostanie usunięty z tego urządzenia.';

  @override
  String deleteProgramBodyLogged(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count treningów z tego programu zostaje',
      many: '$count treningów z tego programu zostaje',
      few: '$count treningi z tego programu zostają',
      one: '1 trening z tego programu zostaje',
    );
    return 'Program i Twoje zmiany w jego planie zostaną usunięte. $_temp0 w historii.';
  }

  @override
  String get deleteProgramConfirm => 'Usuń';

  @override
  String weekCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tygodni',
      many: '$count tygodni',
      few: '$count tygodnie',
      one: '1 tydzień',
    );
    return '$_temp0';
  }

  @override
  String cycleCount(int count, int days) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count cykli',
      many: '$count cykli',
      few: '$count cykle',
      one: '1 cykl',
    );
    return '$_temp0, długość w dniach: $days';
  }

  @override
  String trainingDayCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dni treningowych',
      many: '$count dni treningowych',
      few: '$count dni treningowe',
      one: '1 dzień treningowy',
    );
    return '$_temp0';
  }

  @override
  String trainingDayRange(int fewest, int most) {
    return '$fewest–$most dni treningowych';
  }

  @override
  String workoutCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count treningów',
      many: '$count treningów',
      few: '$count treningi',
      one: '1 trening',
    );
    return '$_temp0';
  }

  @override
  String runPosition(int cycle, int week, int weeks) {
    return 'Cykl $cycle · Tydzień $week z $weeks';
  }

  @override
  String weekTitle(int week) {
    return 'Tydzień $week';
  }

  @override
  String get programPaused => 'Program wstrzymany';

  @override
  String get restDay => 'Dzień wolny';

  @override
  String get startWorkout => 'Zacznij trening';

  @override
  String get continueWorkout => 'Kontynuuj trening';

  @override
  String get openWorkout => 'Otwórz trening';

  @override
  String get upNext => 'Następny';

  @override
  String get dayDone => 'Gotowe';

  @override
  String get dayInProgress => 'W toku';

  @override
  String cycleDoneTitle(String unit) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'Przebieg',
      'other': 'Cykl',
    });
    return '$_temp0 ukończony';
  }

  @override
  String get importing => 'Importowanie…';

  @override
  String get importNotAnExport => 'Ten plik nie jest eksportem z SoreToday.';

  @override
  String get importFailed => 'Import się nie powiódł. Nic się nie zmieniło.';

  @override
  String importDone(String program, int workouts, int sets, int notes) {
    return 'Zaimportowano $program: treningi $workouts, serie $sets, notatki $notes';
  }

  @override
  String get loadFailed => 'Coś poszło nie tak podczas wczytywania danych.';

  @override
  String get retry => 'Spróbuj ponownie';

  @override
  String get plateChangeSettings => 'Zmień gryfy i talerze';

  @override
  String get settingsDataResultRoutines => 'Rutyny';

  @override
  String get settingsDataResultGyms => 'Siłownie';

  @override
  String warmupCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count rozgrzewkowych',
      many: '$count rozgrzewkowych',
      few: '$count rozgrzewkowe',
      one: '1 rozgrzewkowa',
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
      other: '$count serii',
      many: '$count serii',
      few: '$count serie',
      one: '1 seria',
    );
    return '$_temp0';
  }

  @override
  String rirTarget(String rir) {
    return 'RIR $rir';
  }

  @override
  String get setTypeWarmup => 'Rozgrzewka';

  @override
  String get setTypeDrop => 'Drop set';

  @override
  String get setTypePartial => 'Częściowe';

  @override
  String get setTypeHold => 'Przytrzymanie';

  @override
  String get setTypeMyoRep => 'Myo-reps';

  @override
  String get setTypeExtension => 'Przedłużenie';

  @override
  String ruleTipUp(String step, int reps) {
    return '+$step: wszystkie serie na $reps';
  }

  @override
  String ruleTipDoubleUp(String step, int reps) {
    return '+$step: ostatnia seria $reps powt.';
  }

  @override
  String get ruleTipClimb => 'ten sam ciężar, jedno powtórzenie więcej';

  @override
  String ruleTipHold(int misses, int limit) {
    return 'brakło powtórzeń, jeszcze raz ($misses z $limit)';
  }

  @override
  String ruleTipReset(int misses) {
    String _temp0 = intl.Intl.pluralLogic(
      misses,
      locale: localeName,
      other: 'brakło $misses razy z rzędu',
      many: 'brakło $misses razy z rzędu',
      few: 'brakło $misses razy z rzędu',
      one: 'brakło powtórzeń',
    );
    return 'reset −10%: $_temp0';
  }

  @override
  String ruleTipRepsUp(int reps) {
    return '+1 powt.: wszystkie serie na $reps';
  }

  @override
  String ruleTipRepsHold(int reps) {
    return 'jeszcze raz, każda seria na $reps';
  }

  @override
  String ruleTipTimeUp(int seconds) {
    return '+$seconds s: pełny czas w każdej serii';
  }

  @override
  String get ruleTipTimeHold => 'jedna seria była za krótka, jeszcze raz';

  @override
  String ruleTipTimeReset(int misses) {
    return 'reset −10%: za krótko $misses razy z rzędu';
  }

  @override
  String ruleRepsTarget(int reps) {
    return '$reps powt.';
  }

  @override
  String get ruleLabel => 'Progresja';

  @override
  String get ruleSheetTitle => 'Zasada progresji';

  @override
  String get ruleRoutineHint =>
      'Dla wszystkich ćwiczeń tutaj; każde może mieć własną.';

  @override
  String get ruleNone => 'Klasyczne podpowiedzi';

  @override
  String get ruleNoneHelp =>
      'Podpowiedzi przy każdej serii: następny ciężar i powtórzenia na podstawie Twoich najlepszych serii, jak w SoreToday.';

  @override
  String get ruleLinear => 'Liniowa';

  @override
  String get ruleLinearHelp =>
      'Wszystkie serie trafiają w cel: następnym razem o krok ciężej.';

  @override
  String get ruleDouble => 'Podwójna progresja';

  @override
  String get ruleDoubleHelp =>
      'Idź w górę zakresu powtórzeń, potem dołóż ciężar i zacznij od dołu.';

  @override
  String get ruleGreyskull => 'Greyskull LP';

  @override
  String get ruleGreyskullHelp =>
      'Ostatnia seria na maksa; 10+ powtórzeń to podwójny krok, niepowodzenie −10%.';

  @override
  String get ruleTime => 'Wydłużanie czasu';

  @override
  String get ruleTimeHelp =>
      'Każda seria przez pełny czas: następnym razem 5 s dłużej.';

  @override
  String ruleInheritRoutine(String rule) {
    return 'Jak rutyna: $rule';
  }

  @override
  String ruleInheritDay(String rule) {
    return 'Jak dzień: $rule';
  }

  @override
  String get ruleInheritHelp =>
      'Stosuje zasadę ustawioną dla wszystkich ćwiczeń.';

  @override
  String get ormTitle => 'Szacowany 1RM';

  @override
  String ormFrom(String weight, int reps, String date) {
    return 'z $weight × $reps · $date';
  }

  @override
  String get ormNone => 'Brak serii po maks. 12 powtórzeń.';

  @override
  String get ormCap => 'Powyżej 12 powtórzeń nie szacujemy.';

  @override
  String get ormCalculator => 'Kalkulator';

  @override
  String ormWeight(String unit) {
    return 'Ciężar ($unit)';
  }

  @override
  String get ormReps => 'Powtórzenia';

  @override
  String ormResult(String weight) {
    return '1RM ≈ $weight';
  }

  @override
  String get ormTable => 'Obciążenia na 1–12 powtórzeń';

  @override
  String ormRepsShort(int reps) {
    return '$reps×';
  }

  @override
  String get tipApply => 'Użyj tej podpowiedzi';

  @override
  String tipWarmup(int percent) {
    return '$percent% ciężaru roboczego';
  }

  @override
  String get tipWarmupHistory => 'Twoja ostatnia rozgrzewka';

  @override
  String get tipWarmupHistoryScaled => 'Twoja rozgrzewka przeliczona na dziś';

  @override
  String get tipWarmupAdjusted => 'na podstawie rozgrzewki';

  @override
  String get tipHistoryIncrease => 'ostatnio góra zakresu';

  @override
  String get tipHistoryDecrease => 'ostatnio poniżej zakresu';

  @override
  String tipAimHigher(int reps) {
    String _temp0 = intl.Intl.pluralLogic(
      reps,
      locale: localeName,
      other: 'więcej niż $reps powtórzeń',
      many: 'więcej niż $reps powtórzeń',
      few: 'więcej niż $reps powtórzenia',
      one: 'więcej niż 1 powtórzenie',
    );
    return '$_temp0';
  }

  @override
  String get tipSynced => 'tak samo w każdej serii';

  @override
  String get tipSessionIncrease => 'ostatnia seria była lekka';

  @override
  String get tipSessionTopHit => 'ostatnia seria na górze zakresu';

  @override
  String get tipSessionCarry => 'jak w ostatniej serii';

  @override
  String get tipSessionDecrease => 'w ostatniej serii zabrakło';

  @override
  String get tipWarmupIncrease => 'dziś mocna rozgrzewka';

  @override
  String get tipWarmupDecrease => 'dziś lżejsza rozgrzewka';

  @override
  String get tipWarmupBased => 'z dzisiejszej rozgrzewki';

  @override
  String tipDeload(int percent) {
    return 'deload, $percent% zwykłego ciężaru';
  }

  @override
  String get tipReadinessHold => 'bez zmian przez Gotowość';

  @override
  String get tipReadinessLighter => 'dziś lżej';

  @override
  String tipPercent(String percent, String max) {
    return '$percent% Twojego maksa $max';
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
    return '$percent% · $exercise';
  }

  @override
  String get tipAfterBreak => 'powrót po przerwie';

  @override
  String tipDerived(int percent) {
    return '$percent% serii roboczej';
  }

  @override
  String get tipDerivedSame => 'jak w serii roboczej';

  @override
  String tipDeloadBanner(String rir) {
    return 'Deload · RIR $rir lub więcej. Dziś lżej.';
  }

  @override
  String tipBreakBanner(int days) {
    return 'Dni od ostatniego treningu: $days. Nie dokładaj jeszcze ciężaru.';
  }

  @override
  String get tipReferenceUse => 'Ustaw jako punkt odniesienia';

  @override
  String get tipReferenceUndo => 'Nowy punkt odniesienia · Cofnij';

  @override
  String get tipReferenceTitle =>
      'Ustawić dzisiejszy trening jako punkt odniesienia?';

  @override
  String tipReferenceBody(String exercise) {
    return 'Podpowiedzi dla ćwiczenia $exercise będą liczone od dzisiejszego treningu. Starsze wyniki zostają w historii.';
  }

  @override
  String get tipReferenceConfirm => 'Ustaw';

  @override
  String get weeklyProgressTitle => 'Wobec ostatniego tygodnia';

  @override
  String weeklyProgressBody(
    int previousWeek,
    String previousWeight,
    int week,
    String weight,
    String change,
  ) {
    return 'Ostatnia seria robocza, ten sam dzień:\nTydzień $previousWeek: $previousWeight\nTydzień $week: $weight\nZmiana: $change';
  }

  @override
  String get refTitle => 'Punkt odniesienia postępów';

  @override
  String get refAll =>
      'Do podpowiedzi i wartości w pustych seriach liczą się wszystkie treningi.';

  @override
  String refFrom(String date) {
    return 'Liczone od treningu z dnia $date. Wcześniejsze treningi nie wpływają na podpowiedzi ani wartości w pustych seriach; zostają w historii.';
  }

  @override
  String get refClear => 'Licz wszystkie';

  @override
  String get refMove => 'Przesuń';

  @override
  String get refChoose => 'Wybierz trening';

  @override
  String get refPickTitle => 'Od którego treningu liczyć?';

  @override
  String get refPickHint =>
      'Liczy się ten trening i następne; wcześniejsze są pomijane.';

  @override
  String get plateButton => 'Talerze';

  @override
  String get plateTitle => 'Talerze';

  @override
  String get plateEzBar => 'Gryf łamany';

  @override
  String get plateSmithBar => 'Gryf suwnicy Smitha';

  @override
  String get plateTrapBar => 'Trap bar';

  @override
  String get plateNoBar => 'Bez gryfu';

  @override
  String plateSum(String bar, String side) {
    return '$bar + $side na stronę';
  }

  @override
  String get platePerSide => 'Na stronę';

  @override
  String get platePerSideDumbbell => 'Na stronę hantla';

  @override
  String get plateNone => 'Bez talerzy, sam gryf.';

  @override
  String plateCount(int count, String plate) {
    return '$count × $plate';
  }

  @override
  String plateNotExact(String weight) {
    return 'Z Twoich talerzy nie da się złożyć $weight.';
  }

  @override
  String plateUnderBar(String weight) {
    return '$weight to mniej niż pusty gryf.';
  }

  @override
  String plateUse(String weight) {
    return 'Użyj $weight';
  }

  @override
  String workoutProgress(int done, int total) {
    return 'Serie: $done z $total';
  }

  @override
  String get workoutMenu => 'Opcje treningu';

  @override
  String get workoutEmpty => 'Ten trening nie ma nic zaplanowanego.';

  @override
  String get workoutGone => 'Ten trening już nie istnieje.';

  @override
  String get resetWorkout => 'Resetuj trening';

  @override
  String get resetWorkoutTitle => 'Zacząć ten trening od nowa?';

  @override
  String get resetWorkoutBody =>
      'Wszystko, co zostało w nim zapisane, pominięte lub zamienione, zniknie.';

  @override
  String get summaryTitle => 'Podsumowanie';

  @override
  String get summaryDuration => 'Czas';

  @override
  String get summaryVolume => 'Objętość';

  @override
  String get summaryExercises => 'Ćwiczenia';

  @override
  String get summarySets => 'Serie';

  @override
  String summaryRecords(String names) {
    return 'Nowy rekord: $names';
  }

  @override
  String get sheetCancel => 'Anuluj';

  @override
  String get sheetSave => 'Zapisz';

  @override
  String get sheetDone => 'Gotowe';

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
  String get badgeSkipped => 'Pominięte';

  @override
  String get badgeCompleted => 'Ukończone';

  @override
  String get supersetGroupLabel => 'Superseria';

  @override
  String supersetWithRest(String rest) {
    return 'Superseria · przerwa $rest po rundzie';
  }

  @override
  String get exerciseMenu => 'Opcje ćwiczenia';

  @override
  String get actionSwap => 'Zamień';

  @override
  String get actionEquipmentTaken => 'Sprzęt zajęty';

  @override
  String takenTitle(String equipment) {
    return 'Zajęte: $equipment';
  }

  @override
  String takenSetsToDo(String name, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'zostało $count serii',
      many: 'zostało $count serii',
      few: 'zostały $count serie',
      one: 'została 1 seria',
    );
    return '$name · $_temp0';
  }

  @override
  String get takenLater => 'Później w tym treningu';

  @override
  String takenDoFirst(String name) {
    return 'Najpierw $name';
  }

  @override
  String takenThenBack(String name) {
    return 'Potem z powrotem $name';
  }

  @override
  String get takenInstead => 'Teraz coś innego';

  @override
  String takenLastTime(String set) {
    return 'ostatnio $set';
  }

  @override
  String get takenNotDone => 'jeszcze niezrobione';

  @override
  String get takenSwapped => 'Zamieniono w tym treningu';

  @override
  String takenMoved(String name, String first) {
    return '$name będzie później, po: $first';
  }

  @override
  String get actionLogging => 'Sposób zapisu serii';

  @override
  String get actionEditSets => 'Edytuj serie';

  @override
  String get editScopeTitle => 'Zachować tę zmianę na';

  @override
  String get editScopeToday => 'Tylko dziś';

  @override
  String get editScopeRoutine => 'Dziś i w rutynie';

  @override
  String get editScopeProgram => 'Dziś i w kolejnych treningach programu';

  @override
  String get editScopeProgramDetail =>
      'Późniejsze tygodnie zachowują własne zaplanowane serie. Zmieniony cel RIR przesuwa się w każdym tygodniu o ten sam krok; inne zmiany działają tam, gdzie tydzień miał taki sam plan jak dziś.';

  @override
  String get actionAddNote => 'Dodaj notatkę';

  @override
  String get actionVideo => 'Wideo';

  @override
  String get actionExerciseHistory => 'Historia';

  @override
  String get actionSkip => 'Pomiń';

  @override
  String get skipExercise => 'Pomiń ćwiczenie';

  @override
  String get actionUnskip => 'Jednak zrób';

  @override
  String get actionCompleteExercise => 'Ukończ ćwiczenie';

  @override
  String get actionReopenExercise => 'Otwórz ćwiczenie ponownie';

  @override
  String get actionResetExercise => 'Resetuj';

  @override
  String get resetExerciseTitle => 'Zresetować to ćwiczenie?';

  @override
  String get resetExerciseBody =>
      'Jego serie zapisane w tym treningu zostaną usunięte.';

  @override
  String get actionRemoveFromWorkout => 'Usuń z treningu';

  @override
  String removeExerciseTitle(String name) {
    return 'Usunąć: $name?';
  }

  @override
  String removeExerciseBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count zapisanych serii zostanie odrzuconych.',
      many: '$count zapisanych serii zostanie odrzuconych.',
      few: '$count zapisane serie zostaną odrzucone.',
      one: '1 zapisana seria zostanie odrzucona.',
    );
    return '$_temp0 Ćwiczenie zostaje w programie.';
  }

  @override
  String get sectionWarmup => 'Rozgrzewka';

  @override
  String get sectionWorking => 'Serie robocze';

  @override
  String get addSet => 'Dodaj serię';

  @override
  String get removeSet => 'Usuń serię';

  @override
  String get removeSetSwipe => 'Usuń';

  @override
  String get duplicateSetSwipe => 'Duplikuj';

  @override
  String get setRemoved => 'Usunięto serię';

  @override
  String get nextExercise => 'Następne ćwiczenie';

  @override
  String startRest(String time) {
    return 'Przerwa $time';
  }

  @override
  String restTaken(String time) {
    return 'przerwa $time';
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
    return '$change ciężaru';
  }

  @override
  String holdSecondsIn(int seconds, String position) {
    return '$seconds s przytrzymania, $position';
  }

  @override
  String tempoHint(String tempo) {
    return 'tempo $tempo';
  }

  @override
  String get effortLight => 'lekko';

  @override
  String get effortModerate => 'średnio';

  @override
  String get effortHeavy => 'ciężko';

  @override
  String get romPartialStretched => 'częściowe w rozciągnięciu';

  @override
  String get romPartialShortened => 'częściowe w spięciu';

  @override
  String get romFull => 'pełny zakres';

  @override
  String get positionStretched => 'rozciągnięcie';

  @override
  String get positionContracted => 'spięcie';

  @override
  String get notesPill => 'Notatki';

  @override
  String notesCount(int count) {
    return 'Notatki · $count';
  }

  @override
  String get notesTitle => 'Notatki';

  @override
  String get notesEmpty => 'Brak notatek do tego ćwiczenia.';

  @override
  String notePosition(int cycle, int week) {
    return 'cykl $cycle, tydzień $week';
  }

  @override
  String get noteEdited => 'edytowano';

  @override
  String get editNote => 'Edytuj notatkę';

  @override
  String get deleteNote => 'Usuń notatkę';

  @override
  String get deleteNoteTitle => 'Usunąć tę notatkę?';

  @override
  String get deleteNoteBody => 'Nie da się jej przywrócić.';

  @override
  String get noteHint => 'Jak poszło, ustawienia maszyny do zapamiętania…';

  @override
  String get alternativesPill => 'Zamienniki';

  @override
  String get alternativesTitle => 'Zamień ćwiczenie';

  @override
  String alternativesFor(String name) {
    return 'Zamiast: $name';
  }

  @override
  String get alternativeCurrent => 'Teraz';

  @override
  String get alternativeOriginal => 'Program';

  @override
  String get alternativesEmpty => 'Plan nie ma zamienników dla tego ćwiczenia.';

  @override
  String get swapThisWorkout => 'Tylko ten trening';

  @override
  String get swapFromNowOn => 'Od teraz';

  @override
  String get customExercise => 'Własne ćwiczenie';

  @override
  String get inputWeight => 'Ciężar';

  @override
  String get restKindSet => 'Przerwa';

  @override
  String get restKindWarmup => 'Przerwa po rozgrzewce';

  @override
  String get restAlertsTitle => 'Powiadomienia o przerwie';

  @override
  String get restAlertsBody =>
      'Dostaniesz powiadomienie o końcu przerwy, nawet gdy aplikacja działa w tle.';

  @override
  String get restAlertsLater => 'Nie teraz';

  @override
  String get restAlertsAllow => 'Włącz';

  @override
  String get restKindSuperset => 'Przerwa w superserii';

  @override
  String get restShorter => '−15 s';

  @override
  String get restLonger => '+15 s';

  @override
  String get restSkip => 'Pomiń';

  @override
  String get restMinimise => 'Zmniejsz licznik';

  @override
  String get restExpand => 'Pokaż licznik';

  @override
  String get restOverTitle => 'Koniec przerwy';

  @override
  String get restRunningTitle => 'Przerwa trwa';

  @override
  String get restRunningBody => 'Licznik zapika, gdy przerwa się skończy.';

  @override
  String get restOverBody => 'Czas na następną serię.';

  @override
  String restOverBodyFor(String name) {
    return 'Następna seria: $name';
  }

  @override
  String get finishWorkout => 'Zakończ trening';

  @override
  String get workoutFinished => 'Trening ukończony';

  @override
  String get reopenWorkout => 'Otwórz ponownie';

  @override
  String get workoutEdit => 'Edytuj';

  @override
  String get workoutEditing => 'Edycja';

  @override
  String get workoutEditDone => 'Gotowe';

  @override
  String get workoutTimesAction => 'Data i godzina';

  @override
  String get workoutTimesTitle => 'Data i czas trwania';

  @override
  String get workoutTimesHint =>
      'Serie przeniosą się razem z treningiem. Historia, rekordy i podpowiedzi policzą go z nową datą.';

  @override
  String get workoutTimesDay => 'Dzień';

  @override
  String get workoutTimesStart => 'Start';

  @override
  String get workoutTimesDuration => 'Czas trwania';

  @override
  String get workoutTimesShorter => '5 minut krócej';

  @override
  String get workoutTimesLonger => '5 minut dłużej';

  @override
  String workoutTimesMinutes(int minutes) {
    return '$minutes min';
  }

  @override
  String get freeWorkout => 'Trening';

  @override
  String get columnSet => 'Seria';

  @override
  String get columnTarget => 'Cel';

  @override
  String get columnLastTime => 'Ostatnio';

  @override
  String get columnPlan => 'Cel · ostatnio';

  @override
  String get columnWeight => 'kg';

  @override
  String get columnWeightText => 'Ciężar';

  @override
  String columnAddedWeight(String unit) {
    return '+$unit';
  }

  @override
  String get bodyweightLoad => 'MW';

  @override
  String bodyweightPlus(String load) {
    return 'MW +$load';
  }

  @override
  String get columnReps => 'Powt.';

  @override
  String get columnSeconds => 'Sek.';

  @override
  String get columnRir => 'RIR';

  @override
  String lastTime(String date) {
    return 'Ostatnio · $date';
  }

  @override
  String lastTimeAt(String date, int week) {
    return 'Ostatnio · $date · tydzień $week';
  }

  @override
  String get firstTime => 'Pierwszy raz z tym ćwiczeniem';

  @override
  String previousSet(String value) {
    return 'ostatnio $value';
  }

  @override
  String restLabel(String rest) {
    return 'Przerwa $rest';
  }

  @override
  String yourNote(String date) {
    return 'Twoja notatka · $date';
  }

  @override
  String get outsidePlan => 'Poza planem';

  @override
  String get logSet => 'Zapisz serię';

  @override
  String get unlogSet => 'Cofnij serię';

  @override
  String holdSeconds(int seconds) {
    return '$seconds s przytrzymania';
  }

  @override
  String get unknownExercise => 'Nieznane ćwiczenie';

  @override
  String get extRowTitle => 'Importuj z innej aplikacji';

  @override
  String get extRowHint =>
      'Hevy, Strong, FitNotes, Fitbod, plik CSV z Sore Today lub stara aplikacja SoreToday';

  @override
  String extPreviewTitle(String app) {
    return 'Import z $app';
  }

  @override
  String extPreviewIntro(String app) {
    return 'Nic nie jest jeszcze zapisane. Sprawdź, co zostanie dodane, i zaimportuj. Treningi trafią poza programy, pod nazwami, które mają w $app.';
  }

  @override
  String get extGroupContents => 'Co zostanie dodane';

  @override
  String get extWorkouts => 'Treningi';

  @override
  String get extSets => 'Serie';

  @override
  String get extDates => 'Daty';

  @override
  String extDateRange(String from, String to) {
    return '$from – $to';
  }

  @override
  String get extMatched => 'Znalezione ćwiczenia';

  @override
  String get extCreated => 'Nowe własne ćwiczenia';

  @override
  String get extWalksGroup => 'Spacery';

  @override
  String get extWalks => 'Dołącz spacery';

  @override
  String extWalksHint(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count treningów w pliku to same spacery.',
      many: '$count treningów w pliku to same spacery.',
      few: '$count treningi w pliku to same spacery.',
      one: '1 trening w pliku to sam spacer.',
    );
    return '$_temp0';
  }

  @override
  String get extUnitGroup => 'Jednostka ciężaru';

  @override
  String get extUnitHint =>
      'Plik nie podaje jednostki ciężarów. Wybierz tę, w której były zapisywane.';

  @override
  String get extUnitKg => 'kg';

  @override
  String get extUnitLb => 'lb';

  @override
  String extDistanceNote(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count serii straci dystans',
      many: '$count serii straci dystans',
      few: '$count serie stracą dystans',
      one: '1 seria straci dystans',
    );
    return 'Ta aplikacja nie przechowuje jeszcze dystansów: $_temp0. Ciężar, powtórzenia i czas zostaną dodane.';
  }

  @override
  String extSkippedNote(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count wierszy nie ma',
      many: '$count wierszy nie ma',
      few: '$count wiersze nie mają',
      one: '1 wiersz nie ma',
    );
    return '$_temp0 daty, ćwiczenia lub żadnego pomiaru i zostanie pominięty.';
  }

  @override
  String extUnmatchedGroup(int count) {
    return 'Nie znaleziono w bibliotece ($count)';
  }

  @override
  String get extUnmatchedBody =>
      'Każde stanie się Twoim własnym ćwiczeniem. Jeśli wiesz, które to ćwiczenie, wybierz je z biblioteki.';

  @override
  String get extBecomesOwn => 'nowe własne ćwiczenie';

  @override
  String extPickedAs(String name) {
    return 'jako $name';
  }

  @override
  String get extPick => 'Wybierz';

  @override
  String get extUnpick => 'Zachowaj jako własne ćwiczenie';

  @override
  String extImportButton(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Importuj $count treningów',
      many: 'Importuj $count treningów',
      few: 'Importuj $count treningi',
      one: 'Importuj 1 trening',
    );
    return '$_temp0';
  }

  @override
  String extDoneBody(String app) {
    return 'Twoja historia z $app jest już w dzienniku.';
  }

  @override
  String get extAdded => 'Nowe treningi';

  @override
  String get extUpdated => 'Już były, zaktualizowane';

  @override
  String get extNewExercises => 'Nowe ćwiczenia';

  @override
  String get extErrorTitle => 'Nie można zaimportować tego pliku';

  @override
  String extErrorMissingColumn(String app, String column) {
    return 'To nie jest eksport z $app: brakuje kolumny „$column”.';
  }

  @override
  String extErrorLooksLike(String other) {
    return 'To wygląda na eksport z $other. Wybierz zamiast tego $other.';
  }

  @override
  String extErrorEmpty(String app) {
    return 'Plik jest pusty. Wyeksportuj historię z $app jeszcze raz.';
  }

  @override
  String extErrorNoSets(String app) {
    return 'Żaden wiersz tego eksportu z $app nie jest serią z datą, ćwiczeniem i pomiarem.';
  }

  @override
  String extErrorUnreadable(String app) {
    return 'Nie udało się odczytać pliku. Wybierz plik CSV wyeksportowany z $app.';
  }

  @override
  String get extErrorAgain => 'Wybierz inny plik';

  @override
  String get extErrorClose => 'Zamknij';

  @override
  String get extSaveFailed =>
      'Nie udało się zaimportować treningów. Nic się nie zmieniło.';

  @override
  String get shareMenu => 'Więcej';

  @override
  String get shareAction => 'Udostępnij';

  @override
  String get shareRoutines => 'Udostępnij rutyny…';

  @override
  String get shareProgram => 'Udostępnij program';

  @override
  String get shareImport => 'Importuj plik planu';

  @override
  String get shareChooseRoutines => 'Które rutyny?';

  @override
  String shareChooseButton(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Udostępnij $count rutyn',
      many: 'Udostępnij $count rutyn',
      few: 'Udostępnij $count rutyny',
      one: 'Udostępnij 1 rutynę',
      zero: 'Wybierz rutyny',
    );
    return '$_temp0';
  }

  @override
  String get shareFailed => 'Nie udało się udostępnić pliku planu';

  @override
  String shareImportTitle(String name) {
    return 'Importuj „$name”';
  }

  @override
  String get shareImportTitlePlain => 'Importuj ten plan';

  @override
  String shareRoutineCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count rutyn',
      many: '$count rutyn',
      few: '$count rutyny',
      one: '1 rutyna',
    );
    return '$_temp0';
  }

  @override
  String shareProgramCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count programów',
      many: '$count programów',
      few: '$count programy',
      one: '1 program',
    );
    return '$_temp0';
  }

  @override
  String get shareImportBody =>
      'Rutyna lub program z tego pliku, które już masz, zostaną zaktualizowane, a reszta dodana. Nic więcej się nie zmieni i nie dojdą żadne treningi.';

  @override
  String get shareImportButton => 'Importuj';

  @override
  String shareImported(int added, int updated) {
    return 'Zaimportowano plan. Dodane: $added, zaktualizowane: $updated';
  }

  @override
  String get shareNotAPlan => 'To nie jest plik planu Sore Today';

  @override
  String get shareIsBackup =>
      'To pełna kopia zapasowa. Przywróć ją w Ustawienia → Dane.';

  @override
  String get shareNewer =>
      'Ten plan pochodzi z nowszej wersji aplikacji. Najpierw ją zaktualizuj.';

  @override
  String get shareDamaged =>
      'Plik planu jest uszkodzony i nie da się go odczytać';

  @override
  String get shareReadFailed => 'Nie udało się odczytać pliku';

  @override
  String get shareCardTitle => 'Udostępnij trening';

  @override
  String get shareCardSquare => 'Kwadrat';

  @override
  String get shareCardStory => 'Relacja';

  @override
  String get shareCardLight => 'Jasny';

  @override
  String get shareCardDark => 'Ciemny';

  @override
  String get shareCardHideWeights => 'Ukryj ciężary';

  @override
  String get shareCardHideBodyWeight => 'Ukryj masę ciała';

  @override
  String get shareCardFailed => 'Nie udało się udostępnić obrazu';

  @override
  String shareCardBodyWeight(String weight) {
    return 'Masa ciała $weight';
  }

  @override
  String shareCardSets(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count serii',
      many: '$count serii',
      few: '$count serie',
      one: '1 seria',
    );
    return '$_temp0';
  }

  @override
  String shareCardMore(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '+$count ćwiczeń',
      many: '+$count ćwiczeń',
      few: '+$count ćwiczenia',
      one: '+1 ćwiczenie',
    );
    return '$_temp0';
  }

  @override
  String get shareCardImageLabel => 'Obraz treningu';

  @override
  String get gymSettingsGroup => 'Siłownia';

  @override
  String get gymSettingsTitle => 'Siłownie i sprzęt';

  @override
  String get gymSettingsNone =>
      'Nie ustawiono siłowni: dostępne są wszystkie ćwiczenia';

  @override
  String gymEquipmentCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count sprzętów',
      many: '$count sprzętów',
      few: '$count sprzęty',
      one: '1 sprzęt',
      zero: 'Tylko masa własna',
    );
    return '$_temp0';
  }

  @override
  String get gymListTitle => 'Siłownie';

  @override
  String get gymListIntro =>
      'Zaznacz, co jest w Twojej siłowni. Ćwiczenia bez dostępnego sprzętu nie będą Ci przeszkadzać.';

  @override
  String get gymListEmptyTitle => 'Brak siłowni';

  @override
  String get gymListEmptyBody =>
      'Dodaj miejsce, w którym trenujesz, i zaznacz jego sprzęt.';

  @override
  String get gymAdd => 'Dodaj siłownię';

  @override
  String get gymActive => 'Trenujesz tutaj';

  @override
  String gymSetActive(String name) {
    return 'Trenuj tutaj: $name';
  }

  @override
  String get gymNone => 'Bez siłowni';

  @override
  String get gymNoneHint => 'Dostępne są wszystkie ćwiczenia';

  @override
  String get gymNew => 'Nowa siłownia';

  @override
  String get gymEdit => 'Edytuj siłownię';

  @override
  String get gymName => 'Nazwa';

  @override
  String get gymNameHint => 'Dom, klub fitness…';

  @override
  String get gymDefaultName => 'Moja siłownia';

  @override
  String get gymPresets => 'Zacznij od';

  @override
  String get gymPresetCommercial => 'Duża siłownia';

  @override
  String get gymPresetCommercialHint => 'Wszystko';

  @override
  String get gymPresetHome => 'Domowa siłownia';

  @override
  String get gymPresetHomeHint => 'Hantle i ławka';

  @override
  String get gymPresetBodyweight => 'Masa własna';

  @override
  String get gymPresetBodyweightHint => 'Bez sprzętu';

  @override
  String get gymEquipment => 'Sprzęt';

  @override
  String gymSelectedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Wybrano $count',
      many: 'Wybrano $count',
      few: 'Wybrano $count',
      one: 'Wybrano $count',
      zero: 'Nic nie wybrano',
    );
    return '$_temp0';
  }

  @override
  String get gymSummaryEmpty =>
      'Nic jeszcze nie wybrano, więc pasują tylko ćwiczenia z masą własną. Zaznacz poniżej, co jest w tej siłowni.';

  @override
  String gymSummaryShowAll(int count) {
    return 'Pokaż wszystkie ($count)';
  }

  @override
  String get gymSummaryShowLess => 'Pokaż mniej';

  @override
  String gymSummaryMore(int count) {
    return '+$count więcej';
  }

  @override
  String get gymGroupFreeWeights => 'Wolne ciężary';

  @override
  String get gymGroupMachines => 'Maszyny i wyciągi';

  @override
  String get gymGroupBodyweight => 'Masa własna';

  @override
  String get gymGroupAccessories => 'Akcesoria';

  @override
  String gymGroupCount(int selected, int total) {
    return '$selected z $total';
  }

  @override
  String get gymSelectAll => 'Zaznacz wszystko';

  @override
  String get gymSelectNone => 'Wyczyść';

  @override
  String get gymCategoryFreeWeights => 'Wolne ciężary';

  @override
  String get gymCategoryBenchesRacks => 'Ławki i stojaki';

  @override
  String get gymCategoryCable => 'Wyciągi';

  @override
  String get gymCategoryMachines => 'Maszyny';

  @override
  String get gymCategoryBandsSuspension => 'Gumy i taśmy TRX';

  @override
  String get gymCategoryCardio => 'Cardio';

  @override
  String get gymCategoryAccessories => 'Akcesoria';

  @override
  String get gymPresetHotel => 'Hotel';

  @override
  String get gymPresetHotelHint => 'Lekkie hantle i cardio';

  @override
  String get gymPresetOutdoors => 'Na dworze';

  @override
  String get gymPresetOutdoorsHint => 'Drążki w parku';

  @override
  String get gymSearchHint => 'Szukaj sprzętu';

  @override
  String gymSearchNone(String query) {
    return 'Żaden sprzęt nie pasuje do „$query”.';
  }

  @override
  String get gymWeights => 'Ciężary';

  @override
  String get gymWeightsHint =>
      'Jakie ciężary ma ta siłownia, żeby podpowiedzi się do nich zaokrąglały.';

  @override
  String get gymWeightDumbbells => 'Hantle';

  @override
  String get gymWeightKettlebells => 'Kettlebelle';

  @override
  String get gymWeightPlates => 'Gryf i talerze';

  @override
  String get gymWeightStack => 'Stosy w maszynach';

  @override
  String get gymWeightsUsual => 'Zwykły zestaw';

  @override
  String gymWeightsSummary(int count, String from, String to) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ciężarów',
      many: '$count ciężarów',
      few: '$count ciężary',
      one: '1 ciężar',
    );
    return '$_temp0 · $from–$to';
  }

  @override
  String get gymWeightsPick => 'Dotknij ciężarów, które ma ta siłownia.';

  @override
  String get gymWeightsUseUsual => 'Użyj zwykłego zestawu';

  @override
  String get gymWeightsDone => 'Gotowe';

  @override
  String get gymPlatesFromSettings => 'Jak w Ustawieniach';

  @override
  String get gymPlatesOwn => 'Ta siłownia ma własny gryf i talerze';

  @override
  String get gymPlatesOwnHint =>
      'W przeciwnym razie używane są gryfy i talerze z Ustawień.';

  @override
  String get gymPlatesBar => 'Gryf';

  @override
  String get gymPlatesSizes => 'Talerze';

  @override
  String get gymStackFrom => 'Najlżejszy';

  @override
  String get gymStackTo => 'Najcięższy';

  @override
  String get gymStackStep => 'Krok';

  @override
  String gymStackSummary(String from, String to, String step) {
    return '$from–$to, co $step';
  }

  @override
  String get gymChipNone => 'Bez siłowni';

  @override
  String gymChipLabel(String name) {
    return 'Trening w: $name. Zmień siłownię';
  }

  @override
  String get gymSwitchTitle => 'Gdzie trenujesz?';

  @override
  String get gymManage => 'Zarządzaj siłowniami';

  @override
  String get gymNote => 'Notatka';

  @override
  String get gymNoteHint => 'Godziny otwarcia, czego brakuje…';

  @override
  String get gymMore => 'Więcej';

  @override
  String get gymDuplicate => 'Duplikuj';

  @override
  String gymCopyName(String name) {
    return '$name (kopia)';
  }

  @override
  String get gymDelete => 'Usuń siłownię';

  @override
  String gymDeleteTitle(String name) {
    return 'Usunąć: $name?';
  }

  @override
  String get gymDeleteBody =>
      'Twoje treningi zostają. Zniknie tylko siłownia i jej lista sprzętu.';

  @override
  String gymFilterOn(String name) {
    return 'Tylko to, co możliwe w: $name';
  }

  @override
  String gymFilterHidden(int count, String name) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Jeszcze $count poza: $name',
      many: 'Jeszcze $count poza: $name',
      few: 'Jeszcze $count poza: $name',
      one: 'Jeszcze 1 poza: $name',
    );
    return '$_temp0';
  }

  @override
  String get gymFilterShowAll => 'Pokaż wszystkie ćwiczenia';

  @override
  String gymMissing(String name, String equipment) {
    return '$name: brakuje sprzętu ($equipment).';
  }

  @override
  String gymSuggested(String name) {
    return 'Możliwe w: $name';
  }

  @override
  String get gymSuggestedAny => 'Ten sam mięsień';

  @override
  String get gymSuggestedNone => 'Na ten mięsień nic tu nie da się zrobić.';

  @override
  String get gymChooseFromLibrary => 'Wybierz z biblioteki';

  @override
  String get gymTrainedBefore => 'Już robione';

  @override
  String get recTitle => 'Regeneracja';

  @override
  String get recAllFresh => 'Wszystko wypoczęte';

  @override
  String get recAllFreshBody =>
      'Trenuj, a mapa pokaże, co potrzebuje odpoczynku.';

  @override
  String get recFront => 'Przód';

  @override
  String get recBack => 'Tył';

  @override
  String get recLegendTired => 'Zmęczone';

  @override
  String get recLegendFresh => 'Wypoczęte';

  @override
  String get recFresh => 'Wypoczęte';

  @override
  String recReadyIn(String time) {
    return 'wypoczęte za $time';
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
  String get recUnderHour => 'poniżej 1 h';

  @override
  String recPercent(int percent) {
    return '$percent%';
  }

  @override
  String get recReady => 'Gotowe do treningu';

  @override
  String get recResting => 'Potrzebuje odpoczynku';

  @override
  String recCardFresh(String muscles) {
    return 'Wypoczęte: $muscles';
  }

  @override
  String recCardTired(String muscles) {
    return 'W regeneracji: $muscles';
  }

  @override
  String get recOpenMap => 'Mapa regeneracji';

  @override
  String get recGenerate => 'Wygeneruj trening';

  @override
  String get recGenerateHint =>
      'Z tego, co wypoczęte, i z tego, co ma Twoja siłownia';

  @override
  String get recHowTitle => 'Jak to szacujemy';

  @override
  String get recHowBody =>
      'Ciężkie serie w pełni męczą główny mięsień ćwiczenia, a pomocnicze częściowo. Małe mięśnie regenerują się w około dwa dni, duże nawet w cztery.';

  @override
  String get genGym => 'Siłownia';

  @override
  String get genGymNone => 'Bez siłowni: wszystkie ćwiczenia';

  @override
  String get genManageGyms => 'Zarządzaj siłowniami';

  @override
  String get genMinutes => 'Czas';

  @override
  String get genFocusAuto => 'Auto';

  @override
  String get genFocusFullBody => 'Całe ciało';

  @override
  String get genFocusUpper => 'Góra';

  @override
  String get genFocusLower => 'Dół';

  @override
  String get genFocusPush => 'Push';

  @override
  String get genFocusPull => 'Pull';

  @override
  String get genFocusLegs => 'Nogi';

  @override
  String get genRirHint =>
      'Serie robocze mówią, ile powtórzeń zostawić w zapasie';

  @override
  String genAutoPicked(String focus) {
    return 'Auto wybrało: $focus, dziś najbardziej wypoczęte';
  }

  @override
  String genSets(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count serii',
      many: '$count serii',
      few: '$count serie',
      one: '1 seria',
    );
    return '$_temp0';
  }

  @override
  String genAbout(int minutes) {
    return 'ok. $minutes min';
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
      other: '$count rozgrzewkowych',
      many: '$count rozgrzewkowych',
      few: '$count rozgrzewkowe',
      one: '1 rozgrzewkowa',
    );
    return '$_temp0';
  }

  @override
  String get genReplace => 'Zamień';

  @override
  String get genRemove => 'Usuń';

  @override
  String genReplaceTitle(String name) {
    return 'Zamień: $name';
  }

  @override
  String get genShuffle => 'Wymieszaj';

  @override
  String get genStart => 'Zacznij trening';

  @override
  String get genStartFailed => 'Nie udało się zacząć treningu';

  @override
  String get genEmptyTitle => 'Nie ma z czego wybierać';

  @override
  String get genEmptyBody =>
      'Ta siłownia nie ma sprzętu na tę partię. Wybierz inną siłownię lub partię.';

  @override
  String genWorkoutName(String focus) {
    return '$focus · wygenerowany';
  }

  @override
  String get settingsGroupAppearance => 'Wygląd';

  @override
  String get settingsGroupUnits => 'Jednostki';

  @override
  String get settingsGroupTimer => 'Licznik przerwy';

  @override
  String get settingsGroupWorkout => 'Trening';

  @override
  String get settingsGroupPlates => 'Kalkulator talerzy';

  @override
  String get settingsGroupProgram => 'Program';

  @override
  String get settingsGroupData => 'Dane';

  @override
  String get settingsGroupAccount => 'Konto';

  @override
  String get settingsGroupAbout => 'Informacje';

  @override
  String get settingsTheme => 'Motyw';

  @override
  String get settingsThemeSystem => 'Systemowy';

  @override
  String get settingsThemeLight => 'Jasny';

  @override
  String get settingsThemeDark => 'Ciemny';

  @override
  String get settingsWeightUnit => 'Jednostka ciężaru';

  @override
  String get settingsUnitKg => 'Kilogramy';

  @override
  String get settingsUnitLb => 'Funty';

  @override
  String get settingsUnitHint =>
      'Ciężary są zawsze przechowywane w kilogramach i przeliczane na ekranie, więc zmiana jednostki nie zmienia dziennika.';

  @override
  String get settingsTimerEnabled => 'Licznik przerwy';

  @override
  String get settingsTimerEnabledOn => 'Włącza się sam, gdy zapiszesz serię.';

  @override
  String get settingsTimerEnabledOff => 'Wyłączony. Nigdy nie włącza się sam.';

  @override
  String get settingsTimerStyle => 'Styl';

  @override
  String get settingsTimerStyleNormal => 'Karta';

  @override
  String get settingsTimerStyleMini => 'Mini';

  @override
  String get settingsTimerStyleAutomatic => 'Auto';

  @override
  String get settingsTimerStyleNormalHint => 'Pełna karta na dole ekranu.';

  @override
  String get settingsTimerStyleMiniHint => 'Małe kółko w rogu.';

  @override
  String get settingsTimerStyleAutomaticHint =>
      'Karta, która po 15 sekundach zmniejsza się do kółka.';

  @override
  String get settingsTimerBeep => 'Dźwięk';

  @override
  String get settingsTimerBeepOff => 'Wył.';

  @override
  String get settingsTimerBeepEnd => 'Koniec';

  @override
  String get settingsTimerBeepLast5 => '5 s';

  @override
  String get settingsTimerBeepLast10 => '10 s';

  @override
  String get settingsTimerBeepOffHint => 'Bez dźwięku.';

  @override
  String get settingsTimerBeepEndHint => 'Jeden sygnał na koniec przerwy.';

  @override
  String get settingsTimerBeepLast5Hint =>
      'Sygnały przez ostatnie 5 sekund i na końcu. Przy zablokowanym telefonie słychać tylko sygnał końcowy.';

  @override
  String get settingsTimerBeepLast10Hint =>
      'Sygnały przez ostatnie 10 sekund i na końcu. Przy zablokowanym telefonie słychać tylko sygnał końcowy.';

  @override
  String get settingsTimerLockedSilent => 'Zezwól na powiadomienia';

  @override
  String get settingsTimerLockedSilentHint =>
      'Powiadomienia są wyłączone, więc koniec przerwy przy zablokowanym telefonie lub z aplikacją w tle nie wyda dźwięku.';

  @override
  String get settingsTimerLowersAudio => 'Ściszaj inne dźwięki';

  @override
  String get settingsTimerLowersAudioHint =>
      'Ścisza muzykę lub podcasty, gdy licznik daje sygnał.';

  @override
  String get settingsTimerVibration => 'Wibracje';

  @override
  String get settingsTimerVibrationHint => 'Wibruje po zakończeniu przerwy.';

  @override
  String get settingsExtraSets => 'Dodatkowe serie';

  @override
  String get settingsExtraSetsHint =>
      'Dodawaj i usuwaj serie robocze podczas treningu.';

  @override
  String get settingsProgressTips => 'Podpowiedzi progresji';

  @override
  String get settingsProgressTipsHint =>
      'Podpowiedzi ciężaru i powtórzeń dla serii rozgrzewkowych i roboczych.';

  @override
  String get settingsPlatesCalculator => 'Kalkulator talerzy';

  @override
  String get settingsPlatesCalculatorHint =>
      'Pokazuje, jakie talerze założyć na każdą stronę.';

  @override
  String get settingsPlatesConfig => 'Gryfy i talerze';

  @override
  String settingsPlatesSummary(String bar, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count talerzy',
      many: '$count talerzy',
      few: '$count talerze',
      one: '1 talerz',
    );
    return 'Gryf $bar · $_temp0';
  }

  @override
  String settingsPlatesUnitHint(String unit) {
    return 'Wszystko tutaj jest w $unit. Jednostkę zmienisz w Ustawieniach.';
  }

  @override
  String get settingsPlatesGroupBars => 'Gryfy';

  @override
  String get settingsPlatesBarbell => 'Gryf prosty';

  @override
  String get settingsPlatesDumbbell => 'Gryf hantla';

  @override
  String get settingsPlatesDumbbellHint =>
      'Pusty gryf jednego hantla składanego.';

  @override
  String get settingsPlatesOtherBar => 'Inny gryf';

  @override
  String get settingsPlatesOtherBarHint => 'Gryf łamany lub krótki.';

  @override
  String get settingsPlatesGroupPlates => 'Talerze';

  @override
  String get settingsPlatesListHint =>
      'Wszystkie talerze, które możesz założyć. Dotknij, żeby usunąć.';

  @override
  String get settingsPlatesAdd => 'Dodaj';

  @override
  String get settingsPlatesAddHint => 'Nowy talerz';

  @override
  String get settingsPlatesInvalid => 'Wpisz ciężar większy od zera.';

  @override
  String get settingsPlatesDuplicate => 'Ten talerz jest już na liście.';

  @override
  String settingsPlatesRemove(String plate) {
    return 'Usuń $plate';
  }

  @override
  String get settingsPlatesRestore => 'Przywróć domyślne';

  @override
  String get settingsShowSchedule => 'Harmonogram tygodnia';

  @override
  String get settingsShowScheduleHint =>
      'Pokazuje kalendarz dni treningowych i wolnych przy dniach tygodnia.';

  @override
  String get settingsDataExport => 'Eksportuj kopię zapasową';

  @override
  String get settingsDataExportHint =>
      'Programy, ćwiczenia, treningi, notatki, ustawienia i dane zdrowotne w jednym pliku.';

  @override
  String get settingsAutoBackup => 'Automatyczna kopia zapasowa';

  @override
  String settingsAutoBackupOffHint(String store) {
    return 'Wyłączona. Po każdym ukończonym ćwiczeniu i treningu aktualizuje jeden plik kopii w wybranym folderze. Nie zawiera danych zdrowotnych, tętna ani treningów z $store; ma je opcja Eksportuj kopię zapasową.';
  }

  @override
  String settingsAutoBackupOnHint(String folder, String store) {
    return 'Włączona. Po każdym ukończonym ćwiczeniu i treningu aktualizowany jest plik kopii w folderze $folder. Nie zawiera danych zdrowotnych, tętna ani treningów z $store.';
  }

  @override
  String settingsAutoBackupLastSaved(String folder, String store, String when) {
    return 'Włączona. Po każdym ukończonym ćwiczeniu i treningu aktualizowany jest plik kopii w folderze $folder. Nie zawiera danych zdrowotnych, tętna ani treningów z $store. Ostatnio: $when.';
  }

  @override
  String settingsAutoBackupFolderLost(String folder) {
    return 'Folder $folder jest już niedostępny. Dotknij, żeby wybrać go ponownie.';
  }

  @override
  String settingsAutoBackupFailed(String folder) {
    return 'Ostatnia kopia w folderze $folder się nie zapisała. Dotknij, żeby spróbować ponownie.';
  }

  @override
  String get settingsAutoBackupSomeFolder => 'Twój folder';

  @override
  String get settingsAutoBackupNow => 'Utwórz kopię teraz';

  @override
  String get settingsAutoBackupChangeFolder => 'Wybierz inny folder';

  @override
  String get settingsAutoBackupTurnOff => 'Wyłącz';

  @override
  String settingsAutoBackupTurnedOn(String folder) {
    return 'Kopie będą zapisywane w folderze $folder';
  }

  @override
  String settingsAutoBackupSaved(String folder) {
    return 'Zapisano kopię w folderze $folder';
  }

  @override
  String settingsAutoBackupNotSaved(String folder) {
    return 'Nie udało się zapisać kopii w folderze $folder';
  }

  @override
  String get settingsAutoBackupNoFolder =>
      'Nie udało się otworzyć tego folderu';

  @override
  String get settingsAutoBackupTurnedOff =>
      'Wyłączono automatyczną kopię zapasową';

  @override
  String get settingsDataExportCsv => 'Eksportuj CSV';

  @override
  String get settingsDataExportCsvHint =>
      'Treningi, masa ciała, pomiary i dni Wellness jako pliki arkusza.';

  @override
  String get settingsDataExportCsvEmpty => 'Nie ma jeszcze czego eksportować';

  @override
  String get settingsDataImport => 'Importuj z pliku';

  @override
  String get settingsDataImportHint =>
      'Kopia zapasowa Sore Today lub eksport ze starej aplikacji SoreToday.';

  @override
  String get settingsDataDeleteHistory => 'Usuń historię treningów';

  @override
  String get settingsDataDeleteHistoryHint =>
      'Usuwa wszystkie treningi i zapisane serie.';

  @override
  String get settingsDataDeleteEverything => 'Usuń wszystko';

  @override
  String get settingsDataDeleteEverythingHint =>
      'Usuwa plany, treningi, masę ciała, pomiary i dane Wellness. Ustawienia zostają.';

  @override
  String get settingsDataExportFailed => 'Nie udało się wyeksportować danych';

  @override
  String get settingsDataImportNotRecognised =>
      'Ten plik nie jest ani kopią zapasową Sore Today, ani eksportem z SoreToday';

  @override
  String get settingsDataImportNewer =>
      'Ta kopia pochodzi z nowszej wersji aplikacji. Zaktualizuj aplikację i spróbuj ponownie.';

  @override
  String get settingsDataImportDamaged =>
      'Ta kopia jest uszkodzona i nie da się jej odczytać. Nic się nie zmieniło.';

  @override
  String get settingsDataImportFailed =>
      'Nie udało się zaimportować pliku. Nic się nie zmieniło.';

  @override
  String get settingsDataImportDoneTitle => 'Import zakończony';

  @override
  String get settingsDataImportBackupBody =>
      'Kopia została dodana do obecnych danych; to, co było w obu miejscach, jest teraz takie jak w kopii.';

  @override
  String settingsDataImportLegacyBody(String program) {
    return 'Realizujesz teraz program $program.';
  }

  @override
  String get settingsDataResultPrograms => 'Programy';

  @override
  String get settingsDataResultExercises => 'Ćwiczenia';

  @override
  String get settingsDataResultWorkouts => 'Treningi';

  @override
  String get settingsDataResultSets => 'Serie';

  @override
  String get settingsDataResultNotes => 'Notatki';

  @override
  String get settingsDataResultSettings => 'Przejęte ustawienia';

  @override
  String settingsDataWarnings(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count rzeczy do sprawdzenia',
      many: '$count rzeczy do sprawdzenia',
      few: '$count rzeczy do sprawdzenia',
      one: '1 rzecz do sprawdzenia',
    );
    return '$_temp0';
  }

  @override
  String get settingsDataDone => 'Gotowe';

  @override
  String get settingsDataHistoryDeleted => 'Usunięto historię treningów';

  @override
  String get settingsDataEverythingDeleted => 'Usunięto wszystkie dane';

  @override
  String get settingsDataDeleteFailed =>
      'Nie udało się usunąć. Nic się nie zmieniło.';

  @override
  String get settingsDataDeleteHistoryTitle => 'Usunąć historię treningów?';

  @override
  String get settingsDataDeleteHistoryBody =>
      'Wszystkie treningi i zapisane serie znikną na zawsze. Programy, ćwiczenia, notatki i ustawienia zostają.';

  @override
  String get settingsDataDeleteEverythingTitle => 'Usunąć wszystko?';

  @override
  String get settingsDataDeleteEverythingBody =>
      'Programy, rutyny, ćwiczenia, treningi, notatki, siłownie, masa ciała, pomiary, zdjęcia postępów i dane Wellness znikną na zawsze. Zostaną tylko ustawienia. Jeśli możesz ich jeszcze potrzebować, najpierw wyeksportuj kopię zapasową; zdjęć w niej nie ma.';

  @override
  String get settingsDataConfirmWord => 'USUŃ';

  @override
  String settingsDataConfirmPrompt(String word) {
    return 'Wpisz $word, żeby potwierdzić';
  }

  @override
  String get settingsDataConfirmCancel => 'Anuluj';

  @override
  String get settingsDataConfirmDelete => 'Usuń na zawsze';

  @override
  String get settingsAccountTitle => 'Logowanie i synchronizacja';

  @override
  String get settingsAccountBody =>
      'Zaloguj się, żeby Twój trening był bezpieczny i taki sam na każdym urządzeniu. Bez konta wszystko zostaje na tym telefonie.';

  @override
  String get settingsAccountApple => 'Zaloguj się przez Apple';

  @override
  String get settingsAccountGoogle => 'Zaloguj się przez Google';

  @override
  String get settingsAccountEmail => 'Zaloguj się e-mailem';

  @override
  String get accountTermsNote =>
      'Logując się, akceptujesz Warunki korzystania. Polityka prywatności mówi, co przechowujemy i jak to usunąć.';

  @override
  String accountTermsNoteOther(String name) {
    return 'Logując się, akceptujesz Warunki korzystania. $name prowadzi ktoś inny, więc zapytaj tam, jak traktowane są Twoje dane.';
  }

  @override
  String get accountSignedIn => 'Zalogowano';

  @override
  String get accountSyncNow => 'Synchronizuj teraz';

  @override
  String get accountSyncing => 'Synchronizowanie…';

  @override
  String accountLastSynced(String time) {
    return 'Ostatnia synchronizacja: $time';
  }

  @override
  String get accountNeverSynced => 'Jeszcze bez synchronizacji';

  @override
  String get accountSyncOffline =>
      'Brak połączenia. Zmiany czekają na tym telefonie i zostaną wysłane później.';

  @override
  String get accountSyncSignedOut =>
      'Sesja wygasła. Zaloguj się ponownie, żeby dalej synchronizować.';

  @override
  String get accountSyncServer =>
      'Serwer nie przyjął zmian. Zostają na tym telefonie; spróbuj później.';

  @override
  String get accountSignOut => 'Wyloguj się';

  @override
  String get accountSignOutTitle => 'Wylogować się?';

  @override
  String get accountSignOutBody =>
      'Dane zostają na tym telefonie. Zmiany wprowadzone po wylogowaniu zostaną wysłane, gdy zalogujesz się ponownie.';

  @override
  String get accountDelete => 'Usuń konto';

  @override
  String get accountDeleteTitle => 'Usunąć konto?';

  @override
  String get accountDeleteBody =>
      'Twoje konto i wszystko, co z nim zsynchronizowano, zostanie na zawsze usunięte z serwera. To, co jest na tym telefonie, zostaje.';

  @override
  String get accountDeleteDone => 'Usunięto konto';

  @override
  String get accountSignInStaysTitle => 'Dane usunięte, logowanie jeszcze nie';

  @override
  String accountSignInStaysOurs(String email) {
    return 'Wszystko z Twojego konta zniknęło. Nie udało się usunąć logowania z Twoim adresem e-mail. Napisz na $email, a je usuniemy.';
  }

  @override
  String get accountSignInStaysOther =>
      'Wszystko z Twojego konta zniknęło. Nie udało się usunąć logowania z Twoim adresem e-mail. Poproś o to osobę, która prowadzi ten serwer.';

  @override
  String get accountDeleteFailed =>
      'Nie udało się usunąć konta. Spróbuj ponownie, gdy będzie połączenie.';

  @override
  String get accountEmailHint => 'E-mail';

  @override
  String get accountEmailSend => 'Wyślij kod';

  @override
  String accountEmailSent(String email) {
    return 'Wysłaliśmy kod na $email. Wpisz go tutaj albo otwórz link z e-maila na tym telefonie.';
  }

  @override
  String get accountCodeHint => 'Kod z e-maila';

  @override
  String get accountCodeVerify => 'Zaloguj się';

  @override
  String get accountSignInWrongCode =>
      'Ten kod nie zadziałał. Sprawdź go albo poproś o nowy.';

  @override
  String get accountSignInOffline =>
      'Brak połączenia. Spróbuj ponownie, gdy będziesz online.';

  @override
  String get accountSignInFailed =>
      'Logowanie się nie powiodło. Spróbuj ponownie.';

  @override
  String get accountSwitchTitle => 'Na tym telefonie są dane innego konta';

  @override
  String get accountSwitchBody =>
      'Treningi na tym telefonie należą do konta, które było tu wcześniej zalogowane, i nie zostaną z tym zmieszane. Jeśli chcesz je zachować, najpierw zrób kopię, a potem zastąp je danymi tego konta.';

  @override
  String get accountSwitchBackup => 'Najpierw zrób kopię';

  @override
  String get accountSwitchReplace => 'Zastąp danymi tego konta';

  @override
  String get accountSwitchCancel => 'Wyloguj się z powrotem';

  @override
  String get settingsAboutVersion => 'Wersja';

  @override
  String settingsAboutVersionValue(String version, String build) {
    return '$version ($build)';
  }

  @override
  String get settingsAboutPrivacy => 'Polityka prywatności';

  @override
  String get settingsAboutTerms => 'Warunki korzystania';

  @override
  String get settingsAboutSupport => 'Pomoc';

  @override
  String get settingsAboutHealth => 'To nie jest wyrób medyczny';

  @override
  String get settingsAboutHealthHint =>
      'Gotowość, regeneracja i wiek biologiczny to szacunki. Zapytaj lekarza, zanim zaczniesz trenować albo gdy coś Cię boli.';

  @override
  String get settingsAboutLicences => 'Licencje';

  @override
  String get settingsAboutLicencesHint =>
      'Oprogramowanie open source w tej aplikacji.';

  @override
  String get mediaPlay => 'Odtwórz animację';

  @override
  String get mediaPause => 'Zatrzymaj animację';

  @override
  String get mediaShow => 'Pokaż ruch';

  @override
  String get mediaWrongPicture => 'Zły obrazek?';

  @override
  String get mediaPictureChoose => 'Wybierz właściwe ćwiczenie';

  @override
  String get mediaPictureNone => 'Nie pokazuj obrazka';

  @override
  String get tabToday => 'Dzisiaj';

  @override
  String get tabWorkouts => 'Treningi';

  @override
  String get quickEmpty => 'Pusty';

  @override
  String get quickSmart => 'Smart';

  @override
  String get quickCardio => 'Cardio';

  @override
  String get quickEmptyCaption => 'Dodawaj po drodze';

  @override
  String quickSmartCaption(String what, int minutes) {
    return '$what · $minutes min';
  }

  @override
  String get wkProgramTitle => 'Program';

  @override
  String get wkAllPrograms => 'Wszystkie programy';

  @override
  String planWeek(String unit, int week) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'Cykl',
      'other': 'Tydzień',
    });
    return '$_temp0 $week';
  }

  @override
  String wkWeekOf(String unit, int week, int weeks) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'Cykl',
      'other': 'Tydzień',
    });
    return '$_temp0 $week z $weeks';
  }

  @override
  String wkDaysAWeek(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dni w tygodniu',
      many: '$count dni w tygodniu',
      few: '$count dni w tygodniu',
      one: '1 dzień w tygodniu',
    );
    return '$_temp0';
  }

  @override
  String wkCycleDone(String unit) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'Przebieg',
      'other': 'Cykl',
    });
    return '$_temp0 ukończony';
  }

  @override
  String get wkDayToday => 'Dzisiaj';

  @override
  String get wkDayUpNext => 'Następny';

  @override
  String get wkOpenProgram => 'Otwórz program';

  @override
  String get wkNoProgramTitle => 'Trenuj według programu';

  @override
  String get wkNoProgramBody =>
      'Program planuje Twoje tygodnie: które dni, jakie ćwiczenia i jak ciężko. Ekran Dzisiaj pokaże Ci potem każdy dzień.';

  @override
  String get wkRoutinesTitle => 'Moje rutyny';

  @override
  String wkSeeAll(int count) {
    return 'Zobacz wszystkie ($count)';
  }

  @override
  String wkFolderLine(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Folder · $count rutyn',
      many: 'Folder · $count rutyn',
      few: 'Folder · $count rutyny',
      one: 'Folder · 1 rutyna',
    );
    return '$_temp0';
  }

  @override
  String get wkNoRoutinesLine =>
      'Własne treningi do zrobienia w dowolnym dniu.';

  @override
  String get wkPlansTitle => 'Zacznij od planu';

  @override
  String get wkReadyMade => 'Gotowe plany';

  @override
  String get wkReadyMadeSub =>
      'Programy i rutyny, które możesz dodać i dopasować do siebie';

  @override
  String get wkImport => 'Importuj';

  @override
  String get wkImportSub => 'Plik planu, program lub Twoja historia';

  @override
  String get wkNewProgramSub => 'Własne tygodnie i dni, ułożone od zera';

  @override
  String get wkImportPlanFile => 'Plik planu';

  @override
  String get wkImportPlanFileSub => 'Rutyny lub program od kogoś innego';

  @override
  String get wkImportProgram => 'Program lub eksport z SoreToday';

  @override
  String get wkImportProgramSub =>
      'Plik programu albo wszystko ze starej aplikacji';

  @override
  String get wkImportHistory => 'Historia z innej aplikacji';

  @override
  String get wkImportHistorySub => 'Hevy, Strong, FitNotes lub Fitbod';

  @override
  String get wkSearch => 'Szukaj';

  @override
  String get wkSearchHint => 'Rutyny i programy';

  @override
  String wkSearchNothing(String query) {
    return 'Nic nie pasuje do „$query”';
  }

  @override
  String get wkActiveProgram => 'Realizowany teraz';

  @override
  String get progressEmptyTitle => 'Tu pojawią się Twoje postępy';

  @override
  String get progressEmptyBody =>
      'Wykresy, rekordy, objętość na mięśnie i regeneracja uzupełniają się, gdy trenujesz. Wagę i pomiary możesz zapisać powyżej w każdej chwili.';

  @override
  String get progressEmptyAction => 'Zacznij pierwszy trening';

  @override
  String gymChipToday(String name) {
    return '$name · dzisiaj';
  }

  @override
  String get gymTodayTitle => 'Gdzie dziś trenujesz?';

  @override
  String get gymTodayYours => 'Twoje siłownie';

  @override
  String get gymTodayTravelling => 'Dziś w podróży';

  @override
  String gymUsualName(String name) {
    return '$name (zwykle)';
  }

  @override
  String gymMakeUsual(String name) {
    return 'Ustaw jako zwykłą siłownię: $name';
  }

  @override
  String get gymTravelHotel => 'Siłownia hotelowa';

  @override
  String get gymTravelOutdoors => 'Park lub na dworze';

  @override
  String get gymTravelBodyweight => 'Bez sprzętu';

  @override
  String smartTodayMinutes(int minutes) {
    return '~$minutes min';
  }

  @override
  String get smartTodaySetProfile => 'Ustaw cel, żeby lepiej dopasować trening';

  @override
  String get smartTodayAdjust => 'Dostosuj';

  @override
  String get todayPickDay => 'Wybierz inny dzień';

  @override
  String todayPickDayTitle(String unit, int week) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'Cykl',
      'other': 'Tydzień',
    });
    return '$_temp0 $week: wybierz dzień';
  }

  @override
  String todayPickDayOption(String day, String status) {
    return '$day · $status';
  }

  @override
  String get todayModeProgram => 'Program';

  @override
  String get todayModeRoutine => 'Rutyna';

  @override
  String get todayModeSmart => 'Smart';

  @override
  String get todayNoProgramBody =>
      'Program planuje Twoje tygodnie: które dni, jakie ćwiczenia i jak ciężko. Wybierz gotowy albo trenuj według swoich rutyn lub Smart treningu.';

  @override
  String get todayEmptyWorkoutHint =>
      'Pusty trening zaczyna się bez ćwiczeń: dodajesz je po drodze.';

  @override
  String get glanceStrength => 'Siła';

  @override
  String glanceOf(int done, int total) {
    return '$done z $total';
  }

  @override
  String glanceDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'dni',
      many: 'dni',
      few: 'dni',
      one: 'dzień',
    );
    return '$_temp0';
  }

  @override
  String get glanceMinutes => 'minut';

  @override
  String get glanceRecovery => 'Regeneracja';

  @override
  String get glanceFresh => 'Wypoczęte';

  @override
  String get glanceAllReady => 'wszystkie mięśnie gotowe';

  @override
  String get glanceResting => 'wciąż w regeneracji';

  @override
  String get tabProgress => 'Postępy';

  @override
  String get tabProfile => 'Profil';

  @override
  String get workoutsHistory => 'Historia';

  @override
  String get exLinkLibrary => 'Połącz z ćwiczeniem z biblioteki';

  @override
  String get exLinkedLibrary => 'Ćwiczenie z biblioteki';

  @override
  String get exUnlinkLibrary => 'Rozłącz';

  @override
  String get exLinkPickLibrary => 'Wybierz ćwiczenie z biblioteki';

  @override
  String get exHistoryAllWorkouts => 'Wszystkie treningi';

  @override
  String get exHistoryOutsidePrograms => 'Poza programem';

  @override
  String get exHistoryAllWeeks => 'Wszystkie tygodnie';

  @override
  String get exHistoryFilterTitle => 'Pokaż treningi';

  @override
  String get exHistoryWeekTitle => 'Tydzień';

  @override
  String exHistoryWeek(int week) {
    return 'Tydzień $week';
  }

  @override
  String get libMuscleNeck => 'Kark';

  @override
  String get libMuscleFrontDelts => 'Przednie barki';

  @override
  String get libMuscleObliques => 'Skośne brzucha';

  @override
  String get libMuscleSerratus => 'Zębate';

  @override
  String get libMuscleAbductors => 'Odwodziciele';

  @override
  String get libMuscleHipFlexors => 'Zginacze bioder';

  @override
  String get libRegionChest => 'Klatka piersiowa';

  @override
  String get libRegionBack => 'Plecy';

  @override
  String get libRegionShoulders => 'Barki';

  @override
  String get libRegionArms => 'Ręce';

  @override
  String get libRegionCore => 'Core';

  @override
  String get libRegionLegs => 'Nogi';

  @override
  String get libRegionCardio => 'Cardio';

  @override
  String get libRegionOther => 'Inne';

  @override
  String get libEqBodyweight => 'Masa własna';

  @override
  String get libEqBarbell => 'Sztanga';

  @override
  String get libEqDumbbell => 'Hantle';

  @override
  String get libEqKettlebell => 'Kettlebell';

  @override
  String get libEqEzBar => 'Gryf łamany';

  @override
  String get libEqTrapBar => 'Trap bar';

  @override
  String get libEqCable => 'Wyciąg';

  @override
  String get libEqMachine => 'Maszyna';

  @override
  String get libEqSmithMachine => 'Suwnica Smitha';

  @override
  String get libEqSledMachine => 'Suwnica do nóg / hack';

  @override
  String get libEqBand => 'Guma oporowa';

  @override
  String get libEqPullUpBar => 'Drążek';

  @override
  String get libEqDipStation => 'Poręcze';

  @override
  String get libEqBench => 'Ławka';

  @override
  String get libEqAddedWeight => 'Dodatkowy ciężar';

  @override
  String get libEqStabilityBall => 'Piłka gimnastyczna';

  @override
  String get libEqMedicineBall => 'Piłka lekarska';

  @override
  String get libEqBosu => 'Bosu';

  @override
  String get libEqFoamRoller => 'Wałek do rolowania';

  @override
  String get libEqAbWheel => 'Kółko do brzucha';

  @override
  String get libEqRope => 'Lina';

  @override
  String get libEqCardioMachine => 'Maszyna cardio';

  @override
  String get libEqOther => 'Inne';

  @override
  String get libSourceAll => 'Wszystkie';

  @override
  String get libSourceUsed => 'Używane';

  @override
  String get libSourceMine => 'Moje';

  @override
  String get libSourceLibrary => 'Biblioteka';

  @override
  String get libFilterMuscle => 'Mięsień';

  @override
  String get libFilterEquipment => 'Sprzęt';

  @override
  String get libFilterAllMuscles => 'Wszystkie mięśnie';

  @override
  String get libFilterAnyEquipment => 'Cały sprzęt';

  @override
  String get libFilterClear => 'Wyczyść';

  @override
  String get libNoMuscle => 'Brak';

  @override
  String get libFieldSecondary => 'Pracują też';

  @override
  String get libChoose => 'Wybierz';

  @override
  String get libDone => 'Gotowe';

  @override
  String get libSteps => 'Jak to zrobić';

  @override
  String get libNoVideo => 'Brak wideo';

  @override
  String get libAddVideo => 'Dodaj link do wideo';

  @override
  String get libVideoLink => 'Link do wideo';

  @override
  String get libVideoSheetBody =>
      'Wklej link do YouTube, a ćwiczenie dostanie podgląd.';

  @override
  String get libVideoHint => 'https://youtu.be/…';

  @override
  String get libVideoRemove => 'Usuń link';

  @override
  String get libPickerTitle => 'Wybierz ćwiczenie';

  @override
  String get libPickerRecent => 'Ostatnie';

  @override
  String get libPickerOther => 'Inne ćwiczenia';

  @override
  String get libPickerDetails => 'Szczegóły ćwiczenia';

  @override
  String libShowResults(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Pokaż $count ćwiczeń',
      many: 'Pokaż $count ćwiczeń',
      few: 'Pokaż $count ćwiczenia',
      one: 'Pokaż 1 ćwiczenie',
      zero: 'Brak ćwiczeń',
    );
    return '$_temp0';
  }

  @override
  String libFilterMuscleCount(int count) {
    return 'Mięśnie: $count';
  }

  @override
  String libFilterEquipmentCount(int count) {
    return 'Sprzęt · $count';
  }

  @override
  String libStepCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count kroków',
      many: '$count kroków',
      few: '$count kroki',
      one: '1 krok',
    );
    return '$_temp0';
  }

  @override
  String libPickerCreate(String name) {
    return 'Utwórz „$name”';
  }

  @override
  String get actionSave => 'Zapisz';

  @override
  String get actionDelete => 'Usuń';

  @override
  String get statRecord => 'Rekord życiowy';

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
      other: '$count powtórzeń',
      many: '$count powtórzeń',
      few: '$count powtórzenia',
      one: '1 powtórzenie',
    );
    return '$_temp0';
  }

  @override
  String statWorkouts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count treningów',
      many: '$count treningów',
      few: '$count treningi',
      one: '1 trening',
    );
    return '$_temp0';
  }

  @override
  String get statToday => 'Dzisiaj';

  @override
  String get statYesterday => 'Wczoraj';

  @override
  String statDaysAgo(int days) {
    return '$days dni temu';
  }

  @override
  String statCycleWeek(int cycle, int week) {
    return 'Cykl $cycle · Tydzień $week';
  }

  @override
  String get muscleChest => 'Klatka piersiowa';

  @override
  String get muscleBack => 'Plecy';

  @override
  String get muscleLats => 'Najszersze';

  @override
  String get muscleMidBack => 'Środek pleców';

  @override
  String get muscleLowerBack => 'Dół pleców';

  @override
  String get muscleTraps => 'Kaptury';

  @override
  String get muscleShoulders => 'Barki';

  @override
  String get muscleSideDelts => 'Boczne barki';

  @override
  String get muscleRearDelts => 'Tylne barki';

  @override
  String get muscleBiceps => 'Biceps';

  @override
  String get muscleTriceps => 'Triceps';

  @override
  String get muscleForearms => 'Przedramiona';

  @override
  String get muscleAbs => 'Brzuch';

  @override
  String get muscleGlutes => 'Pośladki';

  @override
  String get muscleQuads => 'Czworogłowe';

  @override
  String get muscleHamstrings => 'Dwugłowe uda';

  @override
  String get muscleAdductors => 'Przywodziciele';

  @override
  String get muscleCalves => 'Łydki';

  @override
  String get muscleLegs => 'Nogi';

  @override
  String get muscleFullBody => 'Całe ciało';

  @override
  String get muscleCardio => 'Cardio';

  @override
  String get muscleWeakPoint => 'Słaby punkt';

  @override
  String get muscleOther => 'Inne';

  @override
  String get exSearchHint => 'Szukaj ćwiczeń';

  @override
  String get exFilterUsed => 'Używane przeze mnie';

  @override
  String get exGroupAlphabet => 'A–Z';

  @override
  String get exGroupMuscle => 'Mięsień';

  @override
  String exCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ćwiczeń',
      many: '$count ćwiczeń',
      few: '$count ćwiczenia',
      one: '1 ćwiczenie',
    );
    return '$_temp0';
  }

  @override
  String get exNeverDone => 'Jeszcze nierobione';

  @override
  String get exOwn => 'Własne';

  @override
  String get exArchived => 'Usunięte';

  @override
  String get exAdd => 'Nowe ćwiczenie';

  @override
  String get exEdit => 'Edytuj ćwiczenie';

  @override
  String get exDelete => 'Usuń ćwiczenie';

  @override
  String get exFieldName => 'Nazwa';

  @override
  String get exFieldNameHint => 'np. Unoszenie Y na wyciągu';

  @override
  String get exFieldMuscle => 'Partia mięśni';

  @override
  String get exFieldPhoto => 'Zdjęcie';

  @override
  String get exPhotoChange => 'Zmień';

  @override
  String get exPhotoRemove => 'Usuń';

  @override
  String get exPhotoNotSaved =>
      'Ćwiczenie jest zapisane, ale bez zdjęcia. Spróbuj dodać zdjęcie ponownie.';

  @override
  String get exPhotoShow => 'Pokaż zdjęcie';

  @override
  String get exPhotoPrivacy =>
      'Zostaje na tym telefonie. Nie jest synchronizowane ani dołączane do kopii zapasowych i eksportów tej aplikacji.';

  @override
  String get exFieldVideo => 'Link do wideo';

  @override
  String get exFieldVideoHint => 'Link do YouTube (opcjonalnie)';

  @override
  String get exFieldMeasure => 'Sposób pomiaru';

  @override
  String get exMeasureWeight => 'Ciężar × powt.';

  @override
  String get exMeasureTime => 'Czas';

  @override
  String get exMeasureText => 'Tekst';

  @override
  String get exMeasureWeightHelp => 'Ciężar i powtórzenia.';

  @override
  String get exMeasureTimeHelp => 'Sekundy zamiast powtórzeń, np. plank.';

  @override
  String get exMeasureTextHelp => 'Słowo zamiast ciężaru, np. kolor gumy.';

  @override
  String get exMeasureChoice => 'Lista';

  @override
  String get exMeasureChoiceHelp =>
      'Obciążenie każdej serii wybierasz z własnej listy, np. kolory gum. Powtórzenia zostają liczbami.';

  @override
  String get choiceValues => 'Wartości, po kolei';

  @override
  String get choiceLaterIs => 'Dalej na liście jest';

  @override
  String get choiceHarder => 'Trudniej';

  @override
  String get choiceEasier => 'Łatwiej';

  @override
  String get choiceAdd => 'Dodaj wartość';

  @override
  String get choiceNewHint => 'Nowa wartość, np. Zielona';

  @override
  String get choiceLabelHint => 'Nazwa';

  @override
  String choiceRemove(String label) {
    return 'Usuń $label';
  }

  @override
  String choiceColour(String label) {
    return 'Kolor: $label';
  }

  @override
  String get choiceNoColour => 'Bez koloru';

  @override
  String get choiceEmpty =>
      'Dodaj po kolei wartości, z których będziesz wybierać.';

  @override
  String get choiceUseSaved => 'Użyj listy';

  @override
  String get choiceSave => 'Zapisz listę';

  @override
  String get choiceSaveTitle => 'Zapisz tę listę';

  @override
  String get choiceSaveBody =>
      'Zapisanych list możesz używać w każdym planie. Każdy plan ma własną kopię.';

  @override
  String get choiceSaveName => 'Nazwa listy';

  @override
  String choiceSaved(String name) {
    return 'Zapisano jako $name';
  }

  @override
  String get choiceBuiltIn => 'Wbudowane';

  @override
  String get choiceYourLists => 'Twoje listy';

  @override
  String get choiceResistanceBands => 'Gumy oporowe (kolory)';

  @override
  String get choiceAssistanceBands => 'Gumy wspomagające (kolory)';

  @override
  String choiceListSummary(int count, String direction) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count wartości',
      many: '$count wartości',
      few: '$count wartości',
      one: '1 wartość',
    );
    return '$_temp0 · $direction';
  }

  @override
  String get choiceHarderDown => 'w dół listy coraz trudniej';

  @override
  String get choiceEasierDown => 'w dół listy coraz łatwiej';

  @override
  String choiceDeleteSaved(String name) {
    return 'Usuń $name';
  }

  @override
  String get choicePick => 'Wybierz wartość';

  @override
  String get choiceNoList =>
      'To ćwiczenie nie ma jeszcze listy. Dodaj wartości w planie.';

  @override
  String get choiceClear => 'Wyczyść';

  @override
  String choiceTip(int reps, String from, String value) {
    return 'Ostatnio $reps powt. przy $from: spróbuj $value';
  }

  @override
  String get choiceRecordHardest => 'Najtrudniejsza wartość';

  @override
  String get choiceRecordMostReps => 'Najwięcej powtórzeń według wartości';

  @override
  String get choiceProgressHint =>
      'Najtrudniejsza wartość z każdego treningu; wyżej znaczy trudniej.';

  @override
  String choiceRepsAt(int reps) {
    return '$reps powt.';
  }

  @override
  String get exNameRequired => 'Nadaj ćwiczeniu nazwę';

  @override
  String get exVideoInvalid => 'To nie wygląda na link';

  @override
  String exDeleteTitle(String name) {
    return 'Usunąć: $name?';
  }

  @override
  String get exDeleteBody =>
      'Zniknie z listy ćwiczeń. Treningi, w których było, zostają bez zmian.';

  @override
  String get exEmptyTitle => 'Brak ćwiczeń';

  @override
  String get exEmptyBody => 'Zaimportuj program albo dodaj własne ćwiczenie.';

  @override
  String get exNoMatchTitle => 'Nic nie znaleziono';

  @override
  String get exNoMatchBody => 'Spróbuj innej nazwy albo wyczyść filtry.';

  @override
  String get exClearFilters => 'Wyczyść filtry';

  @override
  String get exWatchVideo => 'Obejrzyj wideo';

  @override
  String get exOpenVideo => 'Otwórz wideo';

  @override
  String get exCoachNote => 'Z programu';

  @override
  String get exAlternatives => 'Zamienniki';

  @override
  String get exNotes => 'Moje notatki';

  @override
  String get exAddNote => 'Dodaj notatkę';

  @override
  String get exEditNote => 'Edytuj notatkę';

  @override
  String get exNoteHint => 'Wysokość siedziska, chwyt, na co uważać…';

  @override
  String get exNoNotes =>
      'Zapisz tu na następny raz ustawienia maszyny, chwyt i wskazówki.';

  @override
  String get exNoteEdited => 'edytowano';

  @override
  String get exDeleteNote => 'Usuń notatkę';

  @override
  String exShowAllNotes(int count) {
    return 'Pokaż wszystkie ($count)';
  }

  @override
  String get exShowLess => 'Pokaż mniej';

  @override
  String get exRecords => 'Rekordy';

  @override
  String get exRecordWeight => 'Największy ciężar';

  @override
  String get exRecordOneRm => 'Szac. 1RM';

  @override
  String get exRecordReps => 'Najwięcej powt.';

  @override
  String get exRecordVolume => 'Najlepsza objętość';

  @override
  String get exProgress => 'Postępy';

  @override
  String get exChartOneRm => 'Szac. 1RM';

  @override
  String get exChartTopSet => 'Najcięższa seria';

  @override
  String get exChartVolume => 'Objętość';

  @override
  String get exChartNeedsData => 'Zrób to jeszcze raz, a pojawi się tu trend.';

  @override
  String get exChartNoData => 'Brak zapisanych ciężarów.';

  @override
  String get exHistory => 'Historia';

  @override
  String get exNoHistoryTitle => 'Jeszcze nietrenowane';

  @override
  String get exNoHistoryBody =>
      'Gdy zapiszesz to ćwiczenie, zobaczysz tu każdą serię.';

  @override
  String get histViewWorkouts => 'Treningi';

  @override
  String get histViewCalendar => 'Kalendarz';

  @override
  String get histViewProgress => 'Postępy';

  @override
  String get histThisWeek => 'Ten tydzień';

  @override
  String get histThisMonth => 'Ten miesiąc';

  @override
  String get histTotal => 'Razem';

  @override
  String histRecords(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count rekordów',
      many: '$count rekordów',
      few: '$count rekordy',
      one: '1 rekord',
    );
    return '$_temp0';
  }

  @override
  String get histUnfinished => 'Nieukończony';

  @override
  String get histEmptyTitle => 'Brak treningów';

  @override
  String get histEmptyBody =>
      'Pojawi się tu każdy ukończony trening z seriami, rekordami i Twoimi postępami w czasie.';

  @override
  String get histEmptyImport => 'Zaimportuj dawne treningi';

  @override
  String get histNoWorkoutThatDay => 'Brak treningu w tym dniu.';

  @override
  String get histPrevMonth => 'Poprzedni miesiąc';

  @override
  String get histNextMonth => 'Następny miesiąc';

  @override
  String get histTrainingDays => 'Dni treningowe';

  @override
  String get histPerWeek => 'Dni w tygodniu';

  @override
  String get histStreak => 'Passa tygodni';

  @override
  String get histExercisesTrained => 'Ćwiczenia';

  @override
  String get histWeeklyVolume => 'Objętość tygodniowa';

  @override
  String get histWeeklyVolumeSub => 'Ciężar × powtórzenia, ostatnie 12 tygodni';

  @override
  String get histConsistency => 'Regularność';

  @override
  String get histConsistencySub => 'Dni treningowe w tygodniu';

  @override
  String histDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dni',
      many: '$count dni',
      few: '$count dni',
      one: '1 dzień',
    );
    return '$_temp0';
  }

  @override
  String get histMuscleSets => 'Serie na partię mięśni';

  @override
  String get histRangeThisWeek => 'Ten tydzień';

  @override
  String get histRangeLastWeek => 'Ostatni tydzień';

  @override
  String get histRangeFourWeeks => '4 tygodnie';

  @override
  String get histMuscleFourWeeksSub =>
      'Średnio tygodniowo z ostatnich czterech tygodni';

  @override
  String get histMuscleNone => 'Brak serii w tym okresie.';

  @override
  String get actTitle => 'Aktywność';

  @override
  String get actWorkouts => 'Treningi';

  @override
  String get actPerWeek => 'Tygodniowo';

  @override
  String get actCurrentRun => 'Obecna passa';

  @override
  String get actLongestRun => 'Najdłuższa passa';

  @override
  String actWeeks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'tygodni z rzędu',
      many: 'tygodni z rzędu',
      few: 'tygodnie z rzędu',
      one: 'tydzień z rzędu',
    );
    return '$_temp0';
  }

  @override
  String get actYearEmpty => 'Brak treningów w tym roku.';

  @override
  String get actTapDay => 'Dotknij dnia na mapie, żeby zobaczyć jego treningi.';

  @override
  String actDaySets(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count serii roboczych',
      many: '$count serii roboczych',
      few: '$count serie robocze',
      one: '1 seria robocza',
    );
    return '$_temp0';
  }

  @override
  String get actOlderYear => 'Rok wcześniej';

  @override
  String get actNewerYear => 'Rok później';

  @override
  String get actLegendHint => 'Odcień według serii roboczych';

  @override
  String get actLegendFewer => 'Mniej';

  @override
  String get actLegendMore => 'Więcej';

  @override
  String actCardYear(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count treningów w tym roku',
      many: '$count treningów w tym roku',
      few: '$count treningi w tym roku',
      one: '1 trening w tym roku',
    );
    return '$_temp0';
  }

  @override
  String actCardRun(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tygodni z rzędu',
      many: '$count tygodni z rzędu',
      few: '$count tygodnie z rzędu',
      one: '1 tydzień z rzędu',
      zero: 'Brak trwającej passy',
    );
    return '$_temp0';
  }

  @override
  String get volTitle => 'Objętość na mięśnie';

  @override
  String get volRangeCustom => 'Własny';

  @override
  String get volAveragePerWeek => 'średnio tygodniowo';

  @override
  String get volMuscles => 'Mięśnie';

  @override
  String get volSetsPerWeek => 'serie w tygodniu · wobec poprzedniego okresu';

  @override
  String get volRangeHint =>
      'Jasny pas oznacza 10–20 serii w tygodniu; tyle robi wielu ćwiczących, gdy chce rozbudować mięsień. To wskazówka, nie wyrok: co Ci służy, zależy od Twojego treningu.';

  @override
  String get volNotTrained => 'Bez treningu w tym okresie';

  @override
  String get volHowTitle => 'Jak liczymy serie';

  @override
  String get volHowBody =>
      'Seria robocza to jedna seria dla głównych mięśni ćwiczenia i pół serii dla mięśni pomocniczych. Drop sety i inne serie, które przedłużają poprzednią, liczą się za pół; rozgrzewka się nie liczy. Seria do upadku liczy się jak każda inna.';

  @override
  String get volLegendUnit => 'serii w tygodniu';

  @override
  String volSourcesTotal(String sets) {
    return 'Serie w tym okresie: $sets';
  }

  @override
  String get volSourcesNone => 'W tym okresie nic nie trenowało tego mięśnia.';

  @override
  String get volSourcesExercises => 'Ćwiczenia';

  @override
  String get volSourcesWorkouts => 'Treningi';

  @override
  String volSets(String sets) {
    return 'Serie: $sets';
  }

  @override
  String get volCardNone => 'Brak serii w tym tygodniu.';

  @override
  String volCardTop(String muscles) {
    return 'Ten tydzień: $muscles';
  }

  @override
  String get histDuration => 'Czas trwania';

  @override
  String get histSetsLabel => 'Serie';

  @override
  String get histVolume => 'Objętość';

  @override
  String get histRecordsLabel => 'Rekordy';

  @override
  String get histEditWorkout => 'Edytuj trening';

  @override
  String get histDeleteWorkout => 'Usuń trening';

  @override
  String get histDeleteTitle => 'Usunąć ten trening?';

  @override
  String histDeleteBody(int sets) {
    return 'Usunięte zostaną też wszystkie zapisane w nim serie ($sets). Nie można tego cofnąć.';
  }

  @override
  String get histNotFound => 'Tego treningu już tu nie ma.';

  @override
  String get histNoteThatDay => 'Notatka z tego dnia';

  @override
  String get histWorkoutDeleted => 'Usunięto trening';

  @override
  String get tabExercises => 'Ćwiczenia';

  @override
  String get effortRir => 'RIR';

  @override
  String get effortRpe => 'RPE';

  @override
  String rpeTarget(String rpe) {
    return 'RPE $rpe';
  }

  @override
  String get editRpeTooltip => 'Docelowy wysiłek (RPE)';

  @override
  String get editRpeNone => 'Bez RPE';

  @override
  String get editRpeNoneLong => 'Bez celu RPE';

  @override
  String get editRpeFailure => 'RPE 10 · do upadku';

  @override
  String tipDeloadBannerRpe(String rpe) {
    return 'Deload · RPE najwyżej $rpe. Dziś lżej.';
  }

  @override
  String get genRpe => 'Cele RPE';

  @override
  String get smartTitle => 'Smart trening';

  @override
  String get smartTodayCard => 'Co dziś trenować?';

  @override
  String get smartTodayCardBody =>
      'Trening pod Twoją siłownię, cel i regenerację';

  @override
  String get smartChoice => 'Dzisiaj';

  @override
  String get smartChoiceAuto => 'Polecane';

  @override
  String get smartChoiceMuscles => 'Wybierz mięśnie';

  @override
  String get smartMusclesTitle => 'Mięśnie do treningu';

  @override
  String get smartMusclesDone => 'Gotowe';

  @override
  String get smartMusclesNone => 'Nic nie wybrano';

  @override
  String smartMusclesMore(String names, int count) {
    return '$names +$count';
  }

  @override
  String smartWhyAuto(String day) {
    return 'Polecane: $day. Wypoczęte mięśnie, którym najwięcej zostało do zrobienia w tym tygodniu';
  }

  @override
  String smartWhySplit(String day) {
    return 'Twój dzień: $day';
  }

  @override
  String get smartWhyMuscles => 'Wybrane przez Ciebie mięśnie';

  @override
  String smartTargetShort(int percent, int sets, int target) {
    return '$percent% · serie $sets/$target';
  }

  @override
  String get smartTargetLegend =>
      '% regeneracji · serie robocze w tym tygodniu z celu tygodniowego';

  @override
  String smartEstimate(int minutes, int available) {
    return 'ok. $minutes z $available min';
  }

  @override
  String get smartSupersets =>
      'Ćwiczenia są połączone w superserie, żeby zmieścić się w czasie';

  @override
  String smartLoad(String weight, String unit) {
    return '$weight $unit';
  }

  @override
  String get smartLoadProgression => 'następny krok';

  @override
  String get smartLoadMax => 'z Twojej najlepszej serii';

  @override
  String get smartLoadRelated => 'z podobnego ćwiczenia';

  @override
  String get smartLoadStarter => 'pierwszy raz, zacznij lekko';

  @override
  String smartFirstNote(String weight) {
    return 'Pierwszy raz: zacznij od około $weight i znajdź ciężar, przy którym zostają dwa powtórzenia w zapasie.';
  }

  @override
  String get smartActions => 'Opcje ćwiczenia';

  @override
  String smartSupersetTag(String group) {
    return 'Superseria $group';
  }

  @override
  String get smartActionSets => 'Zmień serie';

  @override
  String get smartActionUp => 'Przesuń w górę';

  @override
  String get smartActionDown => 'Przesuń w dół';

  @override
  String get smartActionLess => 'Polecaj rzadziej';

  @override
  String get smartActionNever => 'Nie polecaj więcej';

  @override
  String get smartSetsTitle => 'Serie robocze';

  @override
  String get smartAdd => 'Dodaj ćwiczenie';

  @override
  String get smartSaveRoutine => 'Zapisz jako rutynę';

  @override
  String get smartSaved => 'Zapisano w Twoich rutynach';

  @override
  String smartLessDone(String name) {
    return '$name będzie pojawiać się rzadziej';
  }

  @override
  String smartNeverDone(String name) {
    return '$name nie będzie już polecane';
  }

  @override
  String get smartConditioning => 'Kondycja';

  @override
  String smartConditioningLine(int minutes) {
    return '$minutes min cardio na koniec';
  }

  @override
  String get smartCardioWarmUp => 'Cardio na rozgrzewkę';

  @override
  String smartCardioWarmUpLine(int minutes) {
    return '$minutes min spokojnie przed ciężarami';
  }

  @override
  String get smartCardioZone2 => 'Blok w strefie 2';

  @override
  String smartCardioZone2Line(int minutes) {
    return '$minutes min spokojnie w strefie 2 na koniec';
  }

  @override
  String get smartCardioAdd => 'Dodaj cardio';

  @override
  String get smartCardioChoose => 'Cardio w tym treningu';

  @override
  String get smartCardioAuto => 'Proponowane do Twojego celu';

  @override
  String get smartCardioAutoHint => 'Dobrane do celu i czasu, który masz';

  @override
  String get smartCardioWarmUpHint =>
      'Kilka spokojnych minut przed pierwszym ćwiczeniem';

  @override
  String get smartCardioFinisherHint =>
      'Krótko i mocno po ciężarach; lżej, gdy nogi są zmęczone';

  @override
  String get smartCardioZone2Hint =>
      '15–20 spokojnych minut na wytrzymałość i spalanie tłuszczu';

  @override
  String get smartCardioNone => 'Bez cardio';

  @override
  String get smartAdaptedTitle =>
      'Dzisiejszy dzień programu, dopasowany do tej siłowni';

  @override
  String smartAdaptedBody(String day, String program, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ćwiczeń zamienionych',
      many: '$count ćwiczeń zamienionych',
      few: '$count ćwiczenia zamienione',
      one: '1 ćwiczenie zamienione',
    );
    return '$day z programu $program: te same mięśnie i serie, $_temp0 na to, co ma ta siłownia.';
  }

  @override
  String smartAdaptedPaused(String day, String program) {
    return '$day z programu $program: program jest wstrzymany, więc ten dzień robisz jako osobny trening.';
  }

  @override
  String smartAdaptedSwap(String from, String to) {
    return '$from → $to';
  }

  @override
  String get smartAdaptedStart => 'Zacznij dopasowany dzień';

  @override
  String get smartProfileHint =>
      'Ustaw cel i doświadczenie, żeby treningi były lepsze';

  @override
  String smartGoal(String goal) {
    return 'Cel: $goal';
  }

  @override
  String smartWorkoutName(String title) {
    return 'Smart · $title';
  }

  @override
  String get profileTitle => 'Profil treningowy';

  @override
  String get profileGoal => 'Cel';

  @override
  String get profileGoalLoseFat => 'Redukcja tłuszczu';

  @override
  String get profileGoalGeneralFitness => 'Ogólna forma';

  @override
  String get profileGoalBuildMuscle => 'Budowa mięśni';

  @override
  String get profileGoalGetStronger => 'Większa siła';

  @override
  String get profileLevel => 'Doświadczenie';

  @override
  String get profileLevelBeginner => 'Początkujący';

  @override
  String get profileLevelIntermediate => 'Średnio zaawansowany';

  @override
  String get profileLevelAdvanced => 'Zaawansowany';

  @override
  String get profileDays => 'Dni w tygodniu';

  @override
  String get profileMinutes => 'Zwykły trening';

  @override
  String get profileSplit => 'Split';

  @override
  String get profileSplitAuto => 'Auto';

  @override
  String get profileSplitFullBody => 'Całe ciało';

  @override
  String get profileSplitUpperLower => 'Góra / dół';

  @override
  String get profileSplitPushPullLegs => 'Push / pull / nogi';

  @override
  String profileSplitAutoHint(String split, int days) {
    return 'Auto wybiera $split przy $days dniach w tygodniu';
  }

  @override
  String get profileRir => 'Cele wysiłku w seriach roboczych';

  @override
  String get profileRirHint =>
      'Serie robocze dostają cel RIR (lub RPE). Rozgrzewka nigdy.';

  @override
  String get profileVariety => 'Różnorodność ćwiczeń';

  @override
  String get profileVarietyLow => 'Mała';

  @override
  String get profileVarietyMedium => 'Średnia';

  @override
  String get profileVarietyHigh => 'Duża';

  @override
  String get profileVarietyHint =>
      'Mała zostawia Twoje stałe ćwiczenia; duża zmienia je z treningu na trening';

  @override
  String get profileExercises => 'Preferencje ćwiczeń';

  @override
  String get profileExercisesEmpty =>
      'Oznaczaj ćwiczenia w Smart treningu: ulubione, rzadziej lub nigdy.';

  @override
  String get profilePrefFavorite => 'Ulubione';

  @override
  String get profilePrefLess => 'Rzadziej';

  @override
  String get profilePrefNever => 'Nigdy';

  @override
  String get profilePrefClear => 'Bez preferencji';

  @override
  String get profileSettingsGroup => 'Trening';

  @override
  String profileSettingsSubtitle(String goal, int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days dni',
      many: '$days dni',
      few: '$days dni',
      one: '1 dzień',
    );
    return '$goal · $_temp0 w tygodniu';
  }

  @override
  String get settingsDistanceUnit => 'Jednostka dystansu';

  @override
  String get settingsDistanceKm => 'Kilometry (km)';

  @override
  String get settingsDistanceMi => 'Mile (mi)';

  @override
  String get settingsWeightStep => 'Krok podpowiadanego ciężaru';

  @override
  String get settingsWeightStepUsual => 'Automatycznie';

  @override
  String get settingsWeightStepHint =>
      'Podpowiadane ciężary (rozgrzewki, progresja, Smart treningi, zegarek) są zaokrąglane do tego kroku, więc przy 1 kg nigdy nie zobaczysz 17,5 kg. Automatycznie oznacza ciężary z Twojej siłowni, a jeśli ich nie ma, Twoje talerze, a w ostateczności 2,5 kg (5 lb). Ciężary z listy siłowni i tak mają pierwszeństwo. Zawsze możesz wpisać dowolny ciężar, a dziennik się nie zmienia.';

  @override
  String get settingsDistanceHint =>
      'Dystanse są zawsze przechowywane w metrach. Dopóki nie wybierzesz jednostki, wynika ona z jednostki ciężaru.';

  @override
  String get settingsTrackEffort => 'Śledź wysiłek (RIR/RPE)';

  @override
  String get settingsTrackEffortOn =>
      'Serie robocze pytają o powtórzenia w zapasie tam, gdzie plan wyznacza cel.';

  @override
  String get settingsTrackEffortOff =>
      'Bez kolumny wysiłku, celów i pytań, tutaj i na zegarku. Postępy liczą się z powtórzeń i ciężaru. Zapisany wcześniej wysiłek zostaje.';

  @override
  String get planEffortLabel => 'Śledzenie wysiłku (RIR/RPE)';

  @override
  String get planEffortSetting => 'Jak w Ustawieniach';

  @override
  String get planEffortOn => 'Wł.';

  @override
  String get planEffortOff => 'Wył.';

  @override
  String get planEffortSettingOnHelp =>
      'Zgodnie z Ustawieniami, gdzie śledzenie wysiłku jest włączone.';

  @override
  String get planEffortSettingOffHelp =>
      'Zgodnie z Ustawieniami, gdzie śledzenie wysiłku jest wyłączone.';

  @override
  String get planEffortOnHelp =>
      'Serie robocze pokazują tu wysiłek i o niego pytają, niezależnie od Ustawień.';

  @override
  String get planEffortOffHelp =>
      'Bez celów i pytań o wysiłek; postępy liczą się z powtórzeń i ciężaru. Ustawione już cele zostają zapisane.';

  @override
  String get settingsEffortScale => 'Skala wysiłku';

  @override
  String get settingsEffortRir => 'RIR';

  @override
  String get settingsEffortRpe => 'RPE';

  @override
  String get settingsEffortHint =>
      'RIR to liczba powtórzeń w zapasie, RPE ocenia wysiłek w skali do 10: RPE to 10 minus RIR, więc RIR 2 to RPE 8. Zmiana dotyczy tylko sposobu wyświetlania i wpisywania, nigdy dziennika.';

  @override
  String get columnTime => 'Czas';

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
  String get stopwatchStart => 'Włącz stoper';

  @override
  String get stopwatchStop => 'Zatrzymaj stoper';

  @override
  String get inputCardio => 'Cardio';

  @override
  String get inputDistance => 'Czas + dystans';

  @override
  String get exMeasureDistance => 'Czas i dystans';

  @override
  String get exMeasureDistanceHelp =>
      'Cardio, np. bieg, rower lub wiosła; tempo i prędkość obliczą się same.';

  @override
  String get editCardioTimeHint => 'Czas, np. 20:00';

  @override
  String editDistanceHint(String unit) {
    return 'Dystans ($unit)';
  }

  @override
  String get exRecordDistance => 'Najdalej';

  @override
  String get exRecordDuration => 'Najdłuższy czas';

  @override
  String get exRecordPace => 'Najlepsze tempo';

  @override
  String get exChartDistance => 'Dystans';

  @override
  String get exChartDuration => 'Czas';

  @override
  String get exChartPace => 'Tempo';

  @override
  String get exChartNoCardio => 'Brak zapisanego czasu i dystansu.';

  @override
  String get summaryDistance => 'Dystans';

  @override
  String get summaryCardioTime => 'Czas cardio';

  @override
  String get histDistance => 'Dystans';

  @override
  String get webToolsTitle => 'MCP i API';

  @override
  String get webToolsSubtitle =>
      'Podłącz asystenta lub utwórz klucz API, w przeglądarce';

  @override
  String get webToolsFailed =>
      'Strona się nie otworzyła. Spróbuj ponownie, gdy będziesz online.';

  @override
  String get cardioTitle => 'Cardio';

  @override
  String get cardioTodayTitle => 'Dzisiejsze cardio';

  @override
  String get cardioWeekTitle => 'Ten tydzień';

  @override
  String get cardioProgressTitle => 'Postępy w cardio';

  @override
  String get cardioStartSession => 'Zacznij sesję';

  @override
  String get cardioOptional => 'Opcjonalnie';

  @override
  String get cardioSettingsTitle => 'Ustawienia cardio';

  @override
  String get cardioSettingsOpen => 'Ustawienia cardio';

  @override
  String cardioSessionTitle(String type, String modality) {
    return '$type · $modality';
  }

  @override
  String cardioMinutes(int minutes) {
    return '$minutes min';
  }

  @override
  String get cardioModRun => 'Bieg na dworze';

  @override
  String get cardioModTreadmill => 'Bieżnia';

  @override
  String get cardioModRowing => 'Wioślarz';

  @override
  String get cardioModBike => 'Rower stacjonarny';

  @override
  String get cardioModAirBike => 'Air bike';

  @override
  String get cardioModElliptical => 'Orbitrek';

  @override
  String get cardioModStairs => 'Schody';

  @override
  String get cardioModSkiErg => 'Ski erg';

  @override
  String get cardioModJumpRope => 'Skakanka';

  @override
  String get cardioModWalk => 'Spacer';

  @override
  String get cardioTypeEasy => 'Lekko';

  @override
  String get cardioTypeLong => 'Długo';

  @override
  String get cardioTypeTempo => 'Tempo';

  @override
  String get cardioTypeIntervals => 'Interwały';

  @override
  String get cardioTypeHills => 'Podbiegi';

  @override
  String get cardioTypeHiit => 'HIIT';

  @override
  String get cardioTypeRecoveryWalk => 'Spacer regeneracyjny';

  @override
  String get cardioTypeRunWalk => 'Bieg/marsz';

  @override
  String get cardioSegWarmup => 'Rozgrzewka';

  @override
  String get cardioSegSteady => 'Równo';

  @override
  String get cardioSegWork => 'Praca';

  @override
  String get cardioSegRecovery => 'Przerwa';

  @override
  String get cardioSegCooldown => 'Schłodzenie';

  @override
  String get cardioSegRun => 'Bieg';

  @override
  String get cardioSegWalk => 'Marsz';

  @override
  String cardioEffort(int effort) {
    return 'Wysiłek $effort/10';
  }

  @override
  String cardioZone(int zone) {
    return 'Strefa $zone';
  }

  @override
  String cardioIncline(String incline) {
    return 'nachylenie $incline%';
  }

  @override
  String cardioRepeats(int count, String what) {
    return '$count × $what';
  }

  @override
  String get cardioWhyHard => 'W tym tygodniu pora na mocny trening.';

  @override
  String get cardioWhyEasy => 'Spokojna praca tlenowa buduje bazę.';

  @override
  String get cardioWhyLegs =>
      'Nogi są jeszcze zmęczone siłownią, więc dziś lekko, z ich oszczędzaniem.';

  @override
  String get cardioWhyBeforeKey =>
      'Zbliża się ważna aktywność, więc dziś lekko, z oszczędzaniem nóg.';

  @override
  String get cardioWhyPlanned => 'Masz to dziś w planie.';

  @override
  String get cardioWhyAfterHard => 'Wczoraj było ciężko, więc dziś lekko.';

  @override
  String get cardioWhyWeekDone =>
      'Cardio na ten tydzień zrobione. To jest dodatkowe.';

  @override
  String get cardioWhyRunWalk => 'Następny krok Twojego planu bieg/marsz.';

  @override
  String get cardioPacesOwn => 'Tempa z Twoich ostatnich wyników';

  @override
  String get cardioPacesDefault =>
      'Tempa dla początkujących, dopóki nie zapiszesz biegu';

  @override
  String get cardioByEffort =>
      'Kieruj się wysiłkiem: zapisz sesję z dystansem, żeby dostać tempa';

  @override
  String cardioWeekSessions(int done, int total) {
    return 'Sesje: $done z $total';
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
      other: 'Wcześniej $count tygodni z rzędu',
      many: 'Wcześniej $count tygodni z rzędu',
      few: 'Wcześniej $count tygodnie z rzędu',
      one: 'Wcześniej 1 tydzień z rzędu',
      zero: 'Pierwszy tydzień',
    );
    return '$_temp0';
  }

  @override
  String get cardioMixHard => 'Ciężko';

  @override
  String get cardioMixEasy => 'Lekko';

  @override
  String get cardioTrainOn => 'Trenuj na';

  @override
  String get cardioSuggested => 'Proponowane';

  @override
  String get cardioGoal => 'Cel';

  @override
  String get cardioGoalLoseFat => 'Redukcja tłuszczu';

  @override
  String get cardioGoalFitness => 'Ogólna forma';

  @override
  String get cardioGoalMuscle => 'Budowa mięśni';

  @override
  String get cardioGoalStrength => 'Większa siła';

  @override
  String get cardioFocus => 'Bieganie';

  @override
  String get cardioFocusKeepFit => 'Utrzymanie formy';

  @override
  String get cardioFocusBeginner => 'Początki biegania';

  @override
  String get cardioFocus5k => '5 km';

  @override
  String get cardioFocus10k => '10 km';

  @override
  String get cardioFavouriteAny => 'Dowolna';

  @override
  String get cardioActivitiesIDo => 'Moje aktywności';

  @override
  String get cardioActivitiesIDoLine =>
      'Tylko te będą proponowane i planowane. Każdą inną nadal możesz zacząć ręcznie.';

  @override
  String get cardioActivitiesAll => 'Wszystkie';

  @override
  String cardioActivitiesAllBut(String name) {
    return 'Wszystkie oprócz: $name';
  }

  @override
  String cardioActivitiesCount(int done, int all) {
    return '$done z $all';
  }

  @override
  String get cardioSettingsRowAll => 'Wszystkie aktywności';

  @override
  String cardioSettingsRowCount(int done, int all) {
    return 'Aktywności: $done z $all';
  }

  @override
  String get cardioSave => 'Zapisz';

  @override
  String cardioSegmentOf(int index, int total) {
    return 'Odcinek $index z $total';
  }

  @override
  String cardioNextSegment(String what) {
    return 'Następnie: $what';
  }

  @override
  String get cardioLastSegment => 'Ostatni odcinek';

  @override
  String get cardioTimerStart => 'Start';

  @override
  String get cardioTimerPause => 'Pauza';

  @override
  String get cardioTimerResume => 'Wznów';

  @override
  String get cardioTimerNext => 'Dalej';

  @override
  String get cardioTimerDone => 'Wszystkie odcinki zrobione';

  @override
  String cardioTimerLeft(String time) {
    return 'zostało $time';
  }

  @override
  String cardioTimerGo(String distance) {
    return 'Pokonaj $distance';
  }

  @override
  String get cardioDetails => 'Szczegóły';

  @override
  String get cardioDetailsTitle => 'Szczegóły cardio';

  @override
  String get cardioDetailsFor => 'Dla';

  @override
  String get cardioWholeSession => 'Cała sesja';

  @override
  String cardioSegmentNumber(int index) {
    return 'Odcinek $index';
  }

  @override
  String get cardioInclineField => 'Nachylenie %';

  @override
  String get cardioLevelField => 'Poziom';

  @override
  String get cardioCadenceField => 'Kadencja';

  @override
  String get cardioStrokeRateField => 'Tempo pociągnięć';

  @override
  String get cardioHeartRateField => 'Śr. tętno';

  @override
  String get cardioCaloriesField => 'Kalorie';

  @override
  String get cardioDetailsSaved => 'Zapisano szczegóły';

  @override
  String get cardioStatsTime => 'Czas tygodniowo';

  @override
  String get cardioStatsDistance => 'Dystans tygodniowo';

  @override
  String get cardioStatsPace => 'Tempo';

  @override
  String get cardioStatsBest => 'Najlepsze wyniki';

  @override
  String get cardioStatsLongest => 'Najdłużej';

  @override
  String get cardioStatsFarthest => 'Najdalej';

  @override
  String get cardioStatsByModality => 'Według rodzaju';

  @override
  String cardioStatsSessions(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count sesji',
      many: '$count sesji',
      few: '$count sesje',
      one: '1 sesja',
    );
    return '$_temp0';
  }

  @override
  String get cardioNoHistory => 'Brak cardio';

  @override
  String get cardioNoHistoryBody =>
      'Zrób dzisiejszą sesję, a pojawią się tu Twoje postępy.';

  @override
  String cardioHistoryCardLine(int minutes) {
    return '$minutes min cardio w tym tygodniu';
  }

  @override
  String get cardioHistoryCardNone => 'W tym tygodniu jeszcze bez cardio';

  @override
  String cardioDistanceLabel(String distance) {
    return '$distance';
  }

  @override
  String get cardioHalfMarathon => 'Półmaraton';

  @override
  String get cardioStartFailed => 'Nie udało się zacząć sesji';

  @override
  String get cardioModSwim => 'Pływanie';

  @override
  String get cardioModCycle => 'Rower na dworze';

  @override
  String get cardioModHike => 'Wędrówka';

  @override
  String get cardioModOther => 'Inna aktywność';

  @override
  String get cardioPacesDefaultSwim =>
      'Tempa dla początkujących, dopóki nie zapiszesz pływania';

  @override
  String get cardioElevationField => 'Przewyższenie (m)';

  @override
  String get cardioPoolField => 'Długość basenu (m)';

  @override
  String get cardioLapsField => 'Długości';

  @override
  String get cardioStrokeField => 'Styl';

  @override
  String get cardioEffortField => 'Wysiłek (1–10)';

  @override
  String get cardioStrokeFreestyle => 'Kraul';

  @override
  String get cardioStrokeBreaststroke => 'Żabka';

  @override
  String get cardioStrokeBackstroke => 'Grzbiet';

  @override
  String get cardioStrokeButterfly => 'Motylek';

  @override
  String get cardioStrokeMixed => 'Mieszany';

  @override
  String get cardioLogSession => 'Zapisz sesję';

  @override
  String get cardioLogTitle => 'Zapisz sesję';

  @override
  String get cardioLogActivity => 'Aktywność';

  @override
  String get cardioLogName => 'Co to była za aktywność?';

  @override
  String get cardioLogNameHint => 'Piłka nożna, tenis, joga, wspinaczka…';

  @override
  String get cardioLogTime => 'Czas (minuty lub 1:05:00)';

  @override
  String cardioLogDistance(String unit) {
    return 'Dystans ($unit)';
  }

  @override
  String get cardioLogToday => 'Dzisiaj';

  @override
  String get cardioLogYesterday => 'Wczoraj';

  @override
  String get cardioLogMissing => 'Wpisz, ile to trwało.';

  @override
  String get cardioLogNameMissing => 'Nazwij aktywność.';

  @override
  String cardioLogSaved(String name) {
    return 'Zapisano: $name';
  }

  @override
  String get cardioLogFailed =>
      'Nie udało się zapisać sesji. Spróbuj ponownie.';

  @override
  String get tipDeloadBannerPlain => 'Deload · dziś lżej.';

  @override
  String tipIntroBanner(String rir) {
    return 'Tydzień wprowadzający · RIR $rir lub więcej. Trzymaj się daleko od upadku.';
  }

  @override
  String tipIntroBannerRpe(String rpe) {
    return 'Tydzień wprowadzający · RPE najwyżej $rpe. Trzymaj się daleko od upadku.';
  }

  @override
  String get tipIntroBannerPlain =>
      'Tydzień wprowadzający · trzymaj się daleko od upadku.';

  @override
  String get tipIntro => 'tydzień wprowadzający, bez zwiększania';

  @override
  String rirAtLeast(String rir) {
    return 'RIR $rir+';
  }

  @override
  String rpeAtMost(String rpe) {
    return 'RPE ≤$rpe';
  }

  @override
  String get weekKindTitle => 'Rodzaj tygodnia';

  @override
  String get weekKindNormal => 'Zwykły';

  @override
  String get weekKindIntro => 'Wprowadzający';

  @override
  String get weekKindDeload => 'Deload';

  @override
  String get weekKindNormalHelp =>
      'Trenuj według celów wysiłku z planu. Postępy są śledzone.';

  @override
  String get weekKindIntroHelp =>
      'Lekki pierwszy tydzień. Zostań wyraźnie poniżej docelowego wysiłku; nic nie liczy się jako niepowodzenie, a ciężary nie rosną.';

  @override
  String get weekKindDeloadHelp =>
      'Lżejszy tydzień na regenerację. Ciężary spadają; nic nie liczy się jako niepowodzenie ani krok wstecz.';

  @override
  String get weekKindLooksLighter =>
      'Cele w tym tygodniu są lżejsze niż w poprzednim. Czy to deload?';

  @override
  String weekKindThisWeek(String unit) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'cykl',
      'other': 'tydzień',
    });
    return 'Ten $_temp0';
  }

  @override
  String get historyIntroWeekNote =>
      'Zrobione w tygodniu wprowadzającym: nie liczy się do postępów.';

  @override
  String get historyDeloadWeekNote =>
      'Zrobione w tygodniu deloadu: nie liczy się do postępów.';

  @override
  String weeklyProgressEasy(String kind) {
    return 'Tydzień: $kind';
  }

  @override
  String get editLoggedSet => 'Edytuj serię';

  @override
  String get gpsTrack => 'Śledź z GPS';

  @override
  String get gpsTrackWhy =>
      'Mierzy dystans i rysuje trasę. Lokalizacja jest odczytywana tylko podczas nagrywania tej sesji, a trasa zostaje na tym telefonie.';

  @override
  String get gpsAskFailed => 'Śledzenie GPS wymaga dostępu do lokalizacji.';

  @override
  String get gpsDenied =>
      'Dostęp do lokalizacji jest wyłączony dla Sore Today. Zezwól na niego w Ustawieniach albo wpisz dystans ręcznie.';

  @override
  String get gpsReduced =>
      'Dokładne położenie jest wyłączone, więc trasa byłaby bardzo niedokładna. Włącz je w Ustawieniach albo wpisz dystans ręcznie.';

  @override
  String get gpsServicesOff =>
      'Usługi lokalizacji są wyłączone na tym telefonie. Włącz je w Ustawieniach albo wpisz dystans ręcznie.';

  @override
  String get gpsNoBackground =>
      'Ten telefon nie nagra trasy przy zablokowanym ekranie. Zostaw Sore Today otwarte albo wpisz dystans ręcznie.';

  @override
  String get gpsLost =>
      'GPS się zatrzymał: wyłączono dostęp do lokalizacji. Resztę wpisz ręcznie.';

  @override
  String get gpsOpenSettings => 'Otwórz Ustawienia';

  @override
  String get gpsByHand => 'Wpisz ręcznie';

  @override
  String get gpsAutoPause => 'Autopauza, gdy się zatrzymasz';

  @override
  String get gpsAutoPaused => 'Autopauza';

  @override
  String get gpsWaiting => 'Czekam na GPS…';

  @override
  String get gpsWeak => 'Słaby sygnał GPS';

  @override
  String get gpsOk => 'GPS';

  @override
  String get gpsDistance => 'Dystans';

  @override
  String get gpsMovingTime => 'Czas w ruchu';

  @override
  String get gpsPace => 'Tempo';

  @override
  String get gpsAvgPace => 'Śr. tempo';

  @override
  String get gpsSpeed => 'Prędkość';

  @override
  String get gpsAvgSpeed => 'Śr. prędkość';

  @override
  String get gpsClimb => 'Przewyższenie';

  @override
  String gpsMeters(int meters) {
    return '$meters m';
  }

  @override
  String gpsToGo(String distance) {
    return 'zostało $distance';
  }

  @override
  String get gpsNotificationTitle => 'Nagrywanie trasy';

  @override
  String get gpsNotificationText =>
      'Sore Today używa GPS podczas Twojej aktywności.';

  @override
  String get gpsRoute => 'Trasa';

  @override
  String get gpsSplits => 'Międzyczasy';

  @override
  String gpsSplitKm(int number) {
    return 'Km $number';
  }

  @override
  String gpsSplitMile(int number) {
    return 'Mila $number';
  }

  @override
  String get gpsRoutesTitle => 'Trasy GPS';

  @override
  String gpsRoutesHint(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tras na tym telefonie',
      many: '$count tras na tym telefonie',
      few: '$count trasy na tym telefonie',
      one: '1 trasa na tym telefonie',
      zero: 'Brak tras na tym telefonie',
    );
    return '$_temp0. Synchronizowane są tylko dystans, czas, przewyższenie i międzyczasy.';
  }

  @override
  String get gpsDeleteRoutes => 'Usuń wszystkie trasy';

  @override
  String get gpsDeleteRoutesBody =>
      'Mapy Twoich aktywności zostaną na zawsze usunięte z tego telefonu. Dystans, czas, przewyższenie i międzyczasy zostają w historii.';

  @override
  String get gpsRoutesInBackup => 'Dołączaj trasy do kopii zapasowych';

  @override
  String get gpsRoutesInBackupHint =>
      'Wyłączone: kopia zawiera dystans, czas, przewyższenie i międzyczasy, ale nie miejsca.';

  @override
  String get heartRateTitle => 'Tętno';

  @override
  String get heartZonesTitle => 'Strefy tętna';

  @override
  String get heartZonesAutomatic => 'Automatycznie';

  @override
  String get heartZonesManual => 'Własne';

  @override
  String get heartZonesUnknown => 'Jeszcze nieznane';

  @override
  String get heartZonesUnknownHint =>
      'Połącz Apple Health, żeby pobrać tętno spoczynkowe, i dodaj rok urodzenia lub maksymalne tętno.';

  @override
  String heartZonesZone2(String range) {
    return 'Strefa 2: $range';
  }

  @override
  String heartZoneName(int zone) {
    return 'Strefa $zone';
  }

  @override
  String get heartZonesFrom => 'Obliczone na podstawie';

  @override
  String get heartZonesBirthYear => 'Rok urodzenia';

  @override
  String get heartZonesMax => 'Tętno maksymalne';

  @override
  String get heartZonesMaxHint => 'Puste: szacowane z wieku.';

  @override
  String get heartZonesOwn => 'Własne strefy';

  @override
  String get heartZonesOwnHint =>
      'Najniższe tętno stref od 2 do 5, np. 133,146,159,172. Puste: automatycznie.';

  @override
  String get heartZoneAlerts => 'Alerty stref na Apple Watch';

  @override
  String get heartZoneAlertsHint =>
      'Sygnał na nadgarstku po 20 sekundach poza strefą docelową odcinka.';

  @override
  String get devicesTitle => 'Urządzenia';

  @override
  String get devicesSignalLive => 'Urządzenia: na żywo';

  @override
  String get devicesSignalTrouble => 'Urządzenia: nie odpowiadają';

  @override
  String get devicesSignalOff => 'Urządzenia: niepołączone';

  @override
  String get devicesWatch => 'Apple Watch';

  @override
  String get devicesWatchUses => 'Twoje serie i licznik przerwy';

  @override
  String get devicesWatchUsesHeart => 'Twoje serie, licznik przerwy i tętno';

  @override
  String get devicesStrapUses => 'Tętno';

  @override
  String get devicesStrapUsesWatch => 'Tętno, także na zegarku';

  @override
  String get devicesLive => 'Na żywo';

  @override
  String get devicesNotResponding => 'Nie odpowiada';

  @override
  String get devicesNotRespondingHint =>
      'Aplikacja na zegarku jest zamknięta albo zegarek jest poza zasięgiem lub zdjęty z ręki. To, co tam zapiszesz, dotrze po ponownym połączeniu.';

  @override
  String get devicesNotOpen => 'Nieotwarta';

  @override
  String get devicesNotOpenHint =>
      'Otwórz aplikację na zegarku, żeby śledzić tam ten trening.';

  @override
  String get devicesConnecting => 'Łączenie…';

  @override
  String get devicesNoHeartRate => 'Brak tętna';

  @override
  String get devicesNoHeartRateHint =>
      'Połączono, ale nie widać tętna. Zwilż elektrody i sprawdź, czy pas dobrze przylega.';

  @override
  String get devicesLost => 'Utracono połączenie';

  @override
  String get devicesLostHint =>
      'Połączy się samo. Nie zdejmuj pasa i trzymaj telefon w pobliżu.';

  @override
  String devicesBpm(int bpm) {
    return '$bpm ud./min';
  }

  @override
  String devicesBattery(int percent) {
    return 'Bateria $percent%';
  }

  @override
  String get devicesOpenOnWatch => 'Otwórz na zegarku';

  @override
  String get devicesOpenAsked =>
      'Wysłano do zegarka prośbę o otwarcie treningu.';

  @override
  String get devicesOpenFailed => 'Nie udało się połączyć z zegarkiem.';

  @override
  String get devicesStrapSettings => 'Ustawienia tętna';

  @override
  String get watchLiveTitle => 'Na żywo z Apple Watch';

  @override
  String get watchLiveWaiting => 'Czekam na Apple Watch…';

  @override
  String get watchLivePause => 'Pauza';

  @override
  String get watchLiveResume => 'Wznów';

  @override
  String get watchLiveNext => 'Następny odcinek';

  @override
  String get watchLiveEnd => 'Zakończ';

  @override
  String watchLiveZone(int zone) {
    return 'STREFA $zone';
  }

  @override
  String watchLiveLeft(String amount) {
    return 'zostało $amount';
  }

  @override
  String watchLiveOf(int segment, int segments) {
    return '$segment z $segments';
  }

  @override
  String get watchLivePaused => 'Wstrzymano';

  @override
  String get watchLiveEstimate => 'szac.';

  @override
  String get cardioStatsZones => 'Czas w strefach tętna';

  @override
  String cardioStatsOnTarget(int percent) {
    return '$percent% zaplanowanego czasu w strefach zgodnie z celem';
  }

  @override
  String get heartRateSourceTitle => 'Źródło tętna';

  @override
  String get heartRateSourceAutomatic => 'Automatycznie';

  @override
  String get heartRateSourceWatch => 'Apple Watch';

  @override
  String get heartRateSourceStrap => 'Pas Bluetooth';

  @override
  String get heartRateSourceNone => 'Brak';

  @override
  String heartRateUsingStrap(String strap) {
    return 'Używany $strap; Apple Watch, gdy pas jest zdjęty';
  }

  @override
  String get heartRateUsingWatch =>
      'Używany Apple Watch; sparowany tu pas ma pierwszeństwo';

  @override
  String get heartRateUsingWatchOnly =>
      'Tylko Apple Watch, nawet z założonym pasem';

  @override
  String heartRateUsingStrapOnly(String strap) {
    return 'Tylko $strap; bez tętna, gdy jest zdjęty';
  }

  @override
  String get heartRateNoStrap => 'Sparuj pas poniżej';

  @override
  String get heartRateUsingNone => 'Bez tętna podczas treningów';

  @override
  String get strapTitle => 'Pas Bluetooth';

  @override
  String get strapForget => 'Zapomnij';

  @override
  String get strapFind => 'Znajdź pas';

  @override
  String get strapFindHint =>
      'Polar, Garmin, Wahoo lub dowolny standardowy pas piersiowy';

  @override
  String get strapConnected => 'Połączono';

  @override
  String get strapConnecting => 'Łączenie…';

  @override
  String get strapDisconnected => 'Nie połączono';

  @override
  String get strapNotUsed => 'Nieużywany';

  @override
  String get strapScanFailed =>
      'Bluetooth jest wyłączony lub niedozwolony dla Sore Today';

  @override
  String get strapSearching => 'Szukam… załóż pas, żeby się włączył';

  @override
  String get strapTapToPair => 'Dotknij swojego pasa, żeby go sparować';

  @override
  String strapSignal(int bars) {
    return 'Sygnał $bars/4';
  }

  @override
  String get watchConflictTitle => 'Trening z Apple Watch';

  @override
  String watchConflictBody(String name) {
    return 'Zegarek rozpoczął trening $name, gdy na telefonie był otwarty inny. Zachować oba czy przenieść serie z zegarka do otwartego tutaj?';
  }

  @override
  String get watchConflictKeepBoth => 'Zachowaj oba';

  @override
  String get watchConflictMerge => 'Połącz';

  @override
  String get cardioChooseActivity => 'Wybierz aktywność';

  @override
  String get cardioChooseActivityLine => 'Dowolna aktywność, z celem albo bez';

  @override
  String cardioGroupAtGym(String gym) {
    return 'W: $gym';
  }

  @override
  String get cardioGroupMachines => 'Maszyny';

  @override
  String get cardioGroupNoEquipment => 'Bez sprzętu';

  @override
  String get cardioGroupElsewhere => 'Niedostępne w tej siłowni';

  @override
  String get cardioGroupSkipped => 'Poza Twoimi aktywnościami';

  @override
  String get cardioGroupElsewhereLine =>
      'Dostępne mimo to, gdy jesteś gdzie indziej';

  @override
  String get cardioGoalTitle => 'Cel';

  @override
  String get cardioGoalNone => 'Bez celu';

  @override
  String get cardioGoalTime => 'Czas';

  @override
  String get cardioGoalDistance => 'Dystans';

  @override
  String get cardioGoalNoneLine => 'Trwa, dopóki nie zakończysz.';

  @override
  String get cardioGoalCustom => 'Własny';

  @override
  String get cardioGoalMinutesField => 'Minuty';

  @override
  String cardioGoalDistanceField(String unit) {
    return 'Dystans ($unit)';
  }

  @override
  String get cardioGoalInvalid => 'Wpisz liczbę większą od zera.';

  @override
  String get cardioGoalStart => 'Start';

  @override
  String get cardioGoalUnmeasuredLine =>
      'Tutaj nic nie mierzy dystansu: zakończ, gdy maszyna go pokaże.';

  @override
  String cardioFreeName(String activity, String goal) {
    return '$activity · $goal';
  }

  @override
  String cardioGoalOf(String goal) {
    return 'Cel $goal';
  }

  @override
  String get cardioGoalOpenLive => 'Bez celu: zakończ, kiedy chcesz';

  @override
  String get cardioGoalReached => 'Cel osiągnięty. Kontynuuj albo zakończ.';

  @override
  String get cardioGoalElapsed => 'Upłynęło';

  @override
  String get cardioTimerFinish => 'Zakończ';

  @override
  String get cardioGoalDone =>
      'Sesja zrobiona. Zakończ trening, żeby ją zapisać.';

  @override
  String get cardioSuggestedToday => 'Propozycja na dziś';

  @override
  String get cardioActivitiesTitle => 'Zacznij aktywność';

  @override
  String get cardioActivitiesLine =>
      'Po prostu rusz, ustaw cel albo daj się poprowadzić aplikacji.';

  @override
  String get cardioMoreActivities => 'Więcej aktywności';

  @override
  String get cardioFewerActivities => 'Mniej aktywności';

  @override
  String get cardioWayJustGo => 'Po prostu rusz';

  @override
  String get cardioWayGoal => 'Ustaw cel';

  @override
  String get cardioWayGuided => 'Ułóż';

  @override
  String get cardioJustGoLine =>
      'Zaczyna się od razu. Aplikacja mierzy tylko czas, dystans i tętno.';

  @override
  String get cardioJustGoLineNoDistance =>
      'Zaczyna się od razu. Aplikacja mierzy tylko czas i tętno.';

  @override
  String get cardioGoalWayLine =>
      'Pokazuje, ile zostało. Bez pilnowania tempa i stref.';

  @override
  String get cardioGuidedShorter => 'Krócej';

  @override
  String get cardioGuidedLonger => 'Dłużej';

  @override
  String get cardioIntentFatBurn => 'Spalanie tłuszczu';

  @override
  String get cardioIntentEndurance => 'Wytrzymałość';

  @override
  String get cardioIntentTempo => 'Tempo';

  @override
  String get cardioIntentIntervals => 'Interwały';

  @override
  String cardioRangeBpm(int low, int high) {
    return '$low–$high ud./min';
  }

  @override
  String cardioRangeUpTo(int high) {
    return 'Do $high ud./min';
  }

  @override
  String cardioRangeFrom(int low) {
    return 'Od $low ud./min';
  }

  @override
  String get cardioTalkFull => 'Możesz mówić pełnymi zdaniami';

  @override
  String get cardioTalkShort => 'Możesz mówić krótkimi zdaniami';

  @override
  String get cardioTalkFew => 'Tylko kilka słów naraz';

  @override
  String get cardioTalkNone => 'Za ciężko, żeby rozmawiać';

  @override
  String get cardioRangeWordsNote =>
      'Bez źródła tętna lub Twoich stref każdy zakres opisujemy odczuciem.';

  @override
  String cardioGuidedName(String intent, int minutes) {
    return '$intent · $minutes min';
  }

  @override
  String get builderStartFrom => 'Zacznij od';

  @override
  String get builderTemplateCustom => 'Własne';

  @override
  String get builderBlocks => 'Bloki';

  @override
  String builderTotal(String time) {
    return 'Razem $time';
  }

  @override
  String get builderAddBlock => 'Dodaj blok';

  @override
  String get builderIntervalSet => 'Seria interwałów';

  @override
  String builderIntervalTitle(int rounds, String work, String rest) {
    return '$rounds × $work / $rest';
  }

  @override
  String get builderWork => 'Praca';

  @override
  String get builderRest => 'Przerwa';

  @override
  String get builderRounds => 'Rundy';

  @override
  String get builderFewerRounds => 'Mniej rund';

  @override
  String get builderMoreRounds => 'Więcej rund';

  @override
  String get builderRestAfterLast => 'Przerwa po ostatniej rundzie';

  @override
  String get builderByTime => 'Czas';

  @override
  String get builderByDistance => 'Dystans';

  @override
  String get builderTarget => 'Cel';

  @override
  String builderZone(int zone) {
    return 'Strefa $zone';
  }

  @override
  String builderZones(int from, int to) {
    return 'Strefy $from–$to';
  }

  @override
  String builderZoneChip(int zone) {
    return 'S$zone';
  }

  @override
  String builderZonesChip(int from, int to) {
    return 'S$from–$to';
  }

  @override
  String get builderDone => 'Gotowe';

  @override
  String get builderRemoveBlock => 'Usuń blok';

  @override
  String builderBlockRemoved(String block) {
    return 'Usunięto: $block';
  }

  @override
  String get builderReorder => 'Przeciągnij, żeby zmienić kolejność';

  @override
  String get builderEmpty => 'Dodaj blok, żeby ułożyć sesję.';

  @override
  String get builderSaveRoutine => 'Zapisz jako rutynę';

  @override
  String builderRoutineSaved(String name) {
    return 'Zapisano w rutynach: $name';
  }

  @override
  String get builderEditSession => 'Edytuj sesję';

  @override
  String get builderEditTitle => 'Sesja cardio';

  @override
  String get builderReadinessLow =>
      'Gotowość jest dziś niska: wybrano spalanie tłuszczu i krótszą sesję. Każdy inny szablon też zadziała.';

  @override
  String get cardioTargetLabel => 'Trzymaj';

  @override
  String get cardioTargetIn => 'W zakresie';

  @override
  String get cardioTargetBelow => 'Poniżej zakresu: przyspiesz';

  @override
  String get cardioTargetAbove => 'Powyżej zakresu: zwolnij';

  @override
  String get cardioTargetNoHeart => 'Brak tętna';

  @override
  String cardioSegmentLeft(String time) {
    return 'zostało $time';
  }

  @override
  String get cardioStrokeNotSet => 'Nie ustawiono';

  @override
  String get cardioStrokeTitle => 'Styl';

  @override
  String get cardioStatsActivity => 'Aktywność';

  @override
  String summaryInRange(String intent, int inRange, int total) {
    return '$intent: $inRange z $total min w zakresie';
  }

  @override
  String get pgGoalEyebrow => 'Twój cel';

  @override
  String get pgGoalNone => 'Wybierz cel';

  @override
  String get pgGoalNoneHint =>
      'Postępy pokażą najpierw to, co jest dla niego ważne.';

  @override
  String get pgGoalHintBuildMuscle =>
      'Najpierw mięśnie, które rosną, i te, które stoją w miejscu.';

  @override
  String get pgGoalHintGetStronger => 'Najpierw główne boje i ich postępy.';

  @override
  String get pgGoalHintLoseFat => 'Najpierw masa ciała i utrzymana siła.';

  @override
  String get pgGoalHintGeneralFitness => 'Najpierw regularność i cardio.';

  @override
  String get pgGoalChange => 'Zmień';

  @override
  String get pgGoalPick => 'Wybierz';

  @override
  String get pvOverview => 'Przegląd';

  @override
  String get pvHistory => 'Historia';

  @override
  String get pvFirstTitle => 'Tu pojawią się Twoje postępy';

  @override
  String get pvFirstBody =>
      'Po kilku treningach zobaczysz, które mięśnie rosną, jak idą główne boje i ile serii robisz w tygodniu.';

  @override
  String get pvFirstAction => 'Zacznij pierwszy trening';

  @override
  String get pvNotEnough => 'Za mało danych';

  @override
  String get pvNotEnoughMuscle =>
      'Mięsień pojawi się, gdy jego ćwiczenia będą zrobione w obu ostatnich okresach po 4 tygodnie.';

  @override
  String get pvNotEnoughStrength =>
      'Główne boje pojawią się, gdy każdy będzie zrobiony kilka razy w obu ostatnich okresach po 4 tygodnie.';

  @override
  String get pvNotEnoughWeight =>
      'Zważ się kilka razy w ciągu dwóch tygodni, żeby zobaczyć kierunek zmian.';

  @override
  String get pvNotEnoughTraining =>
      'Potrenuj jeszcze kilka tygodni, żeby porównać je z poprzednimi.';

  @override
  String get pvNothingRecent => 'Brak treningów od 4 tygodni';

  @override
  String get pvNothingRecentBody =>
      'Zacznij jeden, a wyniki ruszą od tego miejsca.';

  @override
  String get pvMuscleGrowing => 'Rośniesz';

  @override
  String pvMuscleGrowingBody(int up, int assessed) {
    return 'Większy ciężar lub więcej powtórzeń: mięśnie $up z $assessed.';
  }

  @override
  String get pvMuscleHolding => 'Stabilnie';

  @override
  String pvMuscleHoldingBody(int up, int assessed) {
    return 'W górę: mięśnie $up z $assessed; większość utrzymała wyniki.';
  }

  @override
  String get pvMuscleSlipping => 'Część mięśni osłabła';

  @override
  String pvMuscleSlippingBody(int down, int assessed) {
    return 'W dół: mięśnie $down z $assessed. Zakładka Siła pokaże które i dlaczego.';
  }

  @override
  String get pvStrengthUp => 'Twoja siła rośnie';

  @override
  String pvStrengthUpBody(String change) {
    return 'Główne boje: $change wobec wcześniejszych 4 tygodni.';
  }

  @override
  String get pvStrengthHolding => 'Siła się utrzymuje';

  @override
  String pvStrengthHoldingBody(String change) {
    return 'Główne boje: $change, czyli w granicach zwykłych wahań.';
  }

  @override
  String get pvStrengthDown => 'Wyniki w bojach spadły';

  @override
  String pvStrengthDownBody(String change) {
    return 'Główne boje: $change wobec wcześniejszych 4 tygodni.';
  }

  @override
  String get pvLosingKept => 'Waga spada, siła zostaje';

  @override
  String pvLosingKeptBody(String rate) {
    return '$rate tygodniowo, a główne boje się utrzymały.';
  }

  @override
  String get pvLosingSlipping => 'Waga spada, boje też';

  @override
  String pvLosingSlippingBody(String rate) {
    return '$rate tygodniowo, ale główne boje spadły.';
  }

  @override
  String get pvLosing => 'Waga spada';

  @override
  String pvLosingBody(String rate) {
    return '$rate tygodniowo. Główne boje pojawią się tu, gdy będzie ich kilka.';
  }

  @override
  String get pvWeightHolding => 'Waga się utrzymuje';

  @override
  String get pvWeightGoingUp => 'Waga rośnie';

  @override
  String pvWeightRateBody(String rate) {
    return '$rate tygodniowo przez ostatnie 4 tygodnie.';
  }

  @override
  String get pvTrainingMore => 'Trenujesz częściej';

  @override
  String get pvTrainingSteady => 'Trenujesz regularnie';

  @override
  String get pvTrainingLess => 'Trenujesz rzadziej';

  @override
  String get pvTrainingBody =>
      'Dni treningowe z ostatnich 4 tygodni wobec wcześniejszych 4.';

  @override
  String pvFigWorkouts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'treningów',
      many: 'treningów',
      few: 'treningi',
      one: 'trening',
    );
    return '$_temp0';
  }

  @override
  String get pvFigHardSets => 'ciężkie serie';

  @override
  String pvFigRecords(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'rekordów',
      many: 'rekordów',
      few: 'rekordy',
      one: 'rekord',
    );
    return '$_temp0';
  }

  @override
  String get pvFigBodyWeight => 'masa ciała';

  @override
  String get pvFigPerWeek => 'tygodniowo';

  @override
  String get pvWeeklyTitle => 'Dni treningowe w tygodniu';

  @override
  String get pvWeeklySub => 'Ostatnie 8 tygodni';

  @override
  String pvWeeklyStreak(int count) {
    return 'Ostatnie 8 tygodni · passa: $count tyg.';
  }

  @override
  String get pvStrength => 'Siła';

  @override
  String pvMusclesUp(int up, int assessed) {
    return 'Mięśnie w górę: $up z $assessed';
  }

  @override
  String pvBestGain(String muscle, String change) {
    return 'Największy wzrost: $muscle $change';
  }

  @override
  String pvMuscleWentDown(String muscle, String change) {
    return 'Spadek: $muscle, $change.';
  }

  @override
  String get pvStrengthWindow => 'Ostatnie 4 tygodnie wobec wcześniejszych 4';

  @override
  String get pvBody => 'Ciało';

  @override
  String get pvNoWeighIns => 'Brak ważeń';

  @override
  String get pvNoWeighInsSub => 'Zapisz wagę, żeby zobaczyć trend';

  @override
  String get pvLogWeight => 'Zapisz wagę';

  @override
  String pvRateAWeek(String rate) {
    return '$rate tygodniowo';
  }

  @override
  String get pvRateUnknown => 'Jeszcze kilka ważeń i pokaże się trend';

  @override
  String get pvCardio => 'Cardio';

  @override
  String pvCardioMinutes(int minutes) {
    return '$minutes min w tym tygodniu';
  }

  @override
  String get pvCardioNone => 'Bez cardio w tym tygodniu';

  @override
  String get pvCardioSub => 'Minuty tygodniowo, ostatnie 8 tygodni';

  @override
  String get pvMore => 'Więcej';

  @override
  String get pvRecovery => 'Regeneracja';

  @override
  String get pvRecoverySub => 'Jak wypoczęty jest każdy mięsień';

  @override
  String get pvRecords => 'Rekordy';

  @override
  String pvRecordsSub(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count w ostatnich 4 tygodniach',
      many: '$count w ostatnich 4 tygodniach',
      few: '$count w ostatnich 4 tygodniach',
      one: '$count w ostatnich 4 tygodniach',
      zero: 'Brak w ostatnich 4 tygodniach',
    );
    return '$_temp0';
  }

  @override
  String get pvRecordsEmpty =>
      'Brak rekordów. Pojawią się tu, gdy seria pobije Twój najlepszy wynik.';

  @override
  String get recSearchHint => 'Szukaj ćwiczeń';

  @override
  String get recLifts => 'Ćwiczenia';

  @override
  String get recCardio => 'Cardio';

  @override
  String recNoMatch(String query) {
    return 'Żaden rekord nie pasuje do „$query”.';
  }

  @override
  String get pvExercises => 'Ćwiczenia';

  @override
  String get pvExercisesSub => 'Każde ćwiczenie i jego historia';

  @override
  String get pvRange4w => '4 tygodnie';

  @override
  String get pvRange3m => '3 miesiące';

  @override
  String get pvRange1y => '1 rok';

  @override
  String pvRangeWindow(String range) {
    return '$range wobec wcześniejszego okresu ($range)';
  }

  @override
  String pvLiftsSubRange(String window) {
    return 'Szacowany 1RM, najlepszy wynik: $window';
  }

  @override
  String get pgWindow => 'Ostatnie 4 tygodnie wobec wcześniejszych 4';

  @override
  String get pgLastFourWeeks => 'Ostatnie 4 tygodnie';

  @override
  String get pgMuscleTitle => 'Postępy mięśni';

  @override
  String get pgMuscleEmpty =>
      'Rób te same ćwiczenia przez kilka tygodni, żeby zobaczyć, które mięśnie idą do przodu, a które stoją.';

  @override
  String get pgMuscleGroupAttention => 'Wymaga uwagi';

  @override
  String get pgMuscleGroupProgressing => 'Postęp';

  @override
  String get pgMuscleGroupHolding => 'Utrzymanie';

  @override
  String get pgMuscleGroupNoData => 'Za mało danych';

  @override
  String get pgStatusProgressing => 'Postęp';

  @override
  String get pgStatusHolding => 'Utrzymanie';

  @override
  String get pgStatusStagnating => 'Stagnacja';

  @override
  String get pgStatusDeclining => 'Spadek';

  @override
  String get pgStatusNoData => 'Za mało danych';

  @override
  String pgReasonLift(String exercise, String before, String after) {
    return '$exercise: $before → $after';
  }

  @override
  String pgReasonStagnating(String sets) {
    return 'Te same wyniki, serie w tygodniu: $sets';
  }

  @override
  String pgReasonLessWork(String before, String after) {
    return 'Siła utrzymana przy mniejszej liczbie serii ($before → $after tygodniowo)';
  }

  @override
  String pgReasonMixed(String up, String down) {
    return '$up w górę, $down w dół';
  }

  @override
  String get pgReasonNotRecently => 'Bez treningu w ostatnich 4 tygodniach';

  @override
  String get pgReasonTooFew =>
      'Za mało sesji tego samego ćwiczenia do porównania';

  @override
  String get pgReasonNoLoads => 'Brak zapisanych ciężarów do porównania';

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
      'Najlepsza seria każdego ćwiczenia, wcześniej → ostatnio';

  @override
  String pgMuscleSheetSets(String before, String after) {
    return 'Serie w tygodniu: $before → $after';
  }

  @override
  String get pgMuscleSheetNote =>
      'Porównanie według szacowanego 1RM, z powtórzeniami w zapasie tam, gdzie zapisano je przy każdej serii. Rozgrzewki, tygodnie deloadu i wprowadzające oraz ćwiczenia zrobione tylko w jednym z dwóch okresów są pominięte.';

  @override
  String get pgVolumeTitle => 'Serie tygodniowo na mięsień';

  @override
  String get pgVolumeSub =>
      'Ostatnie 4 tygodnie · zacieniowane: 10–20 serii, do których dąży wielu ćwiczących';

  @override
  String get pgVolumeEmpty => 'Brak serii w ostatnich 4 tygodniach.';

  @override
  String get pgLiftsTitle => 'Główne boje';

  @override
  String get pgLiftsSub =>
      'Szacowany 1RM, najlepszy z ostatnich 4 tygodni wobec wcześniejszych 4';

  @override
  String get pgLiftsEmpty =>
      'Rób te same boje przez kilka tygodni, żeby zobaczyć, jak się zmieniają.';

  @override
  String get pgKeptTitle => 'Siła';

  @override
  String pgKeptYes(String change) {
    return 'Główne boje się utrzymały ($change)';
  }

  @override
  String pgKeptNo(String change) {
    return 'Główne boje spadły ($change)';
  }

  @override
  String get pgKeptEmpty =>
      'Zapisuj te same boje przez kilka tygodni, żeby zobaczyć, czy siła się utrzymuje.';

  @override
  String get pgWeightTitle => 'Trend masy ciała';

  @override
  String pgWeightRate(String amount) {
    return '$amount tygodniowo';
  }

  @override
  String pgWeightBasis(int count, int days) {
    return 'Ważenia: $count, dni: $days';
  }

  @override
  String pgWeightGoalWeeks(String goal, String left, int weeks) {
    return 'Cel $goal · zostało $left · w tym tempie ok. $weeks tyg.';
  }

  @override
  String pgWeightGoalAway(String goal, String left) {
    return 'Cel $goal · zostało $left · oddalasz się od niego';
  }

  @override
  String get pgWeightGoalNone =>
      'Ustaw docelową wagę, żeby zobaczyć, ile zostało.';

  @override
  String get pgWeightEmpty =>
      'Zważ się co najmniej 3 razy w ciągu 10 dni, żeby zobaczyć tempo zmian.';

  @override
  String get pgFatTitle => 'Tkanka tłuszczowa';

  @override
  String pgFatValue(String percent) {
    return '$percent%';
  }

  @override
  String pgFatChange(String change, String day) {
    return '$change pkt od $day';
  }

  @override
  String get pgFatOne => 'Na razie jeden pomiar';

  @override
  String get pgLastThreeMonths => 'Ostatnie 3 miesiące';

  @override
  String pgWeightNoneRecent(String weight, String day) {
    return 'Brak ważenia w ostatnich 4 tygodniach. Ostatnie: $weight, $day.';
  }

  @override
  String get pgFatOneRecent => 'Jeden odczyt w ostatnich 3 miesiącach';

  @override
  String pgFatNoneRecent(String day) {
    return 'Ostatnio $day; brak w ostatnich 3 miesiącach';
  }

  @override
  String get pgFatEmpty =>
      'Dodaj pomiar tkanki tłuszczowej albo pobierz go z Apple Health, żeby śledzić go tutaj.';

  @override
  String get cardioLiveHeartRate => 'Tętno';

  @override
  String get cardioLiveBpm => 'UD./MIN';

  @override
  String get cardioLiveTimeInZone => 'Czas w strefie';

  @override
  String get cardioLiveAverage => 'Średnie tętno';

  @override
  String get cardioLiveElapsed => 'Upłynęło';

  @override
  String get cardioLiveFinish => 'Zakończ';

  @override
  String get cardioLiveOpen => 'Widok na żywo';

  @override
  String get cardioLiveMore => 'Dystans, tempo i odcinki';

  @override
  String get cardioLiveNoHeart => 'Czekam na tętno';

  @override
  String cardioLiveSource(String source) {
    return 'Tętno z: $source';
  }

  @override
  String get cardioLiveZonesAssumed =>
      'Strefy z szacowanego tętna maksymalnego. Własne ustawisz w Ustawieniach.';

  @override
  String get cardioLiveDistance => 'Dystans';

  @override
  String get cardioLivePace => 'Tempo';

  @override
  String get cardioLiveSegment => 'Odcinek';

  @override
  String get cardioLiveTarget => 'Cel';

  @override
  String get cardioLiveNotStarted => 'Zacznij sesję, żeby zobaczyć ją na żywo.';

  @override
  String cardioLiveZoneRange(int low, int high) {
    return '$low–$high ud./min';
  }

  @override
  String get wpTitle => 'Twój tydzień';

  @override
  String get wpOpen => 'Zobacz swój tydzień';

  @override
  String get wpWelcomeTitle => 'Jeden plan na cały tydzień';

  @override
  String get wpWelcomeBody =>
      'Siłownia, cardio i dni wolne ułożone tak, żeby ciężkie treningi się nie zderzały, a każdy mięsień miał czas na regenerację.';

  @override
  String get wpWelcomeStrength =>
      'Trening siłowy z programu, rutyn lub Smart treningów';

  @override
  String get wpWelcomeCardio =>
      'Cardio dopasowane do celu, głównie spokojna strefa 2';

  @override
  String get wpWelcomeRest => 'Dni wolne tam, gdzie potrzebuje ich ciało';

  @override
  String get wpWelcomeStart => 'Zaplanuj mój tydzień';

  @override
  String get wpSetupTitle => 'Ustaw swój tydzień';

  @override
  String get wpSetupGoal => 'Po co trenujesz?';

  @override
  String get wpSetupDays => 'Dni siłowe w tygodniu';

  @override
  String get wpSetupRest => 'Zostaw co najmniej jeden dzień wolny';

  @override
  String get wpSetupRestHint =>
      'Wyłącz tylko wtedy, gdy chcesz trenować codziennie.';

  @override
  String get wpSetupDone => 'Pokaż mój tydzień';

  @override
  String get wpProposalNote =>
      'Oto plan na resztę tego tygodnia. Przejrzyj go i zatwierdź. Każdy dzień możesz później zmienić.';

  @override
  String get wpAccept => 'Użyj tego planu';

  @override
  String get wpRegenerate => 'Zaplanuj resztę od nowa';

  @override
  String get wpRegenerated => 'Reszta tygodnia zaplanowana od nowa';

  @override
  String get wpSettings => 'Ustawienia planowania';

  @override
  String get wpRestDay => 'Dzień wolny';

  @override
  String wpSmartTitle(String focus) {
    return 'Smart trening · $focus';
  }

  @override
  String get wpSmartAny => 'Smart trening';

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
    return 'strefa $zone';
  }

  @override
  String get wpStatusDone => 'Gotowe';

  @override
  String get wpStatusMissed => 'Opuszczone';

  @override
  String get wpTotalsTitle => 'Ten tydzień';

  @override
  String get wpTotalsSessions => 'Sesje';

  @override
  String get wpTotalsSets => 'Serie siłowe';

  @override
  String get wpTotalsCardio => 'Cardio';

  @override
  String get wpTotalsZones => 'Czas w strefach';

  @override
  String wpSetsDone(int sets) {
    return 'zrobione: $sets';
  }

  @override
  String wpMinutesOf(int done, int planned) {
    return '$done z $planned min';
  }

  @override
  String wpZone2Planned(int minutes) {
    return '$minutes min w strefie 2 w planie';
  }

  @override
  String wpZonesDone(int z1, int z2, int z3, int z4, int z5) {
    return 'S1 $z1 · S2 $z2 · S3 $z3 · S4 $z4 · S5 $z5 min';
  }

  @override
  String get wpStart => 'Start';

  @override
  String get wpMove => 'Przenieś na inny dzień';

  @override
  String get wpSwap => 'Zamień z innym dniem';

  @override
  String get wpRemove => 'Usuń z planu';

  @override
  String get wpAddStrength => 'Dodaj trening siłowy';

  @override
  String get wpAddCardio => 'Dodaj lekkie cardio';

  @override
  String get wpMoveTitle => 'Przenieś na';

  @override
  String get wpSwapTitle => 'Zamień z';

  @override
  String get wpRemoved => 'Usunięto z planu';

  @override
  String get wpNothing => 'Nic w planie';

  @override
  String wpDidThis(String what) {
    return 'Zrobione: $what';
  }

  @override
  String get wpDidLifting => 'trening siłowy';

  @override
  String wpDidCardio(int minutes) {
    return '$minutes min cardio';
  }

  @override
  String get wpTodayTitle => 'Dzisiejszy plan';

  @override
  String get wpTodayRest =>
      'Dziś dzień wolny. Regeneracja jest częścią treningu.';

  @override
  String get wpInviteTitle => 'Zaplanuj cały tydzień';

  @override
  String get wpInviteBody =>
      'Siła, cardio i odpoczynek w jednym widoku, pod Twój cel.';

  @override
  String get wpEasyWeek => 'Lekki tydzień Twojego programu';

  @override
  String get wpReasonProgramSchedule => 'Twój program ma trening w tym dniu.';

  @override
  String get wpReasonProgramNext =>
      'Następny dzień programu, w odstępie od poprzedniego.';

  @override
  String get wpReasonRoutinePlan =>
      'Twój plan tygodnia ma tę rutynę w tym dniu.';

  @override
  String get wpReasonSplitRotation =>
      'Następny dzień splitu, z dala od tych samych mięśni.';

  @override
  String get wpReasonEasyWeek => 'Lekki tydzień programu: nie przesadzaj.';

  @override
  String get wpReasonZone2Base =>
      'Spokojna strefa 2 buduje bazę potrzebną do Twojego celu.';

  @override
  String get wpReasonZone2Support =>
      'Krótko i lekko: wspiera regenerację i nie odbiera sił na ciężary.';

  @override
  String get wpReasonHardSession => 'Twój mocny trening, z dala od dni nóg.';

  @override
  String get wpReasonLongSession =>
      'Długi spokojny trening tygodnia, w dzień bez ciężarów.';

  @override
  String get wpReasonRestAfterHard => 'Odpoczynek po ciężkim dniu.';

  @override
  String get wpReasonRestBeforeHard => 'Odpoczynek, żeby jutro mieć siły.';

  @override
  String get wpReasonRestDay =>
      'Odpoczynek: regeneracja jest częścią treningu.';

  @override
  String get wpReasonAdded => 'Dodane przez Ciebie.';

  @override
  String get tsTodayEyebrow => 'Dzisiaj';

  @override
  String get tsDoneTitle => 'Na dziś zrobione';

  @override
  String get tsInProgressTitle => 'Trening w toku';

  @override
  String get tsPartlyTitle => 'Część na dziś zrobiona';

  @override
  String get tsPlannedTitle => 'Plan na dziś';

  @override
  String get tsRestTitle => 'Dziś dzień wolny';

  @override
  String get tsRestBody => 'Regeneracja jest częścią treningu.';

  @override
  String get tsNothingTitle => 'Na dziś nic w planie';

  @override
  String get tsNothingBody => 'Potrenuj, jeśli masz ochotę, albo odpocznij.';

  @override
  String get tsStillPlanned => 'Zostało na dziś';

  @override
  String tsMinutes(String title, int minutes) {
    return '$title · $minutes min';
  }

  @override
  String get tsSummary => 'Podsumowanie';

  @override
  String get tsContinue => 'Dalej';

  @override
  String get tsStart => 'Start';

  @override
  String tsMissedYesterday(String what) {
    return 'Opuszczone wczoraj: $what';
  }

  @override
  String get tsUpNext => 'Następny';

  @override
  String tsUpNextWhen(String when) {
    return 'Następnie · $when';
  }

  @override
  String tsTomorrow(String weekday) {
    return 'Jutro · $weekday';
  }

  @override
  String tsInDays(String weekday, int days) {
    return '$weekday · za $days dni';
  }

  @override
  String get tsInSequence => 'Następne w programie';

  @override
  String tsRestFirst(String when) {
    return '$when: dzień wolny';
  }

  @override
  String get tsNotToday =>
      'Nie na dziś. Jeśli chcesz, możesz zacząć wcześniej.';

  @override
  String get tsStartEarly => 'Zacznij wcześniej';

  @override
  String get tsKindStrength => 'Siłowy';

  @override
  String get tsKindCardio => 'Cardio';

  @override
  String get tsKindRest => 'Odpoczynek';

  @override
  String tsSpot(String unit, int week, int day, String name) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'Cykl',
      'other': 'Tydzień',
    });
    return '$_temp0 $week · Dzień $day · $name';
  }

  @override
  String tsSpotNoWeek(int day, String name) {
    return 'Dzień $day · $name';
  }

  @override
  String tsSpotNoName(String unit, int week, int day) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'Cykl',
      'other': 'Tydzień',
    });
    return '$_temp0 $week · Dzień $day';
  }

  @override
  String tsSpotDayOnly(int day) {
    return 'Dzień $day';
  }

  @override
  String get tsWorkout => 'Trening';

  @override
  String get wpReasonYourPlan =>
      'Twój plan. Reszta tygodnia jest ułożona wokół niego.';

  @override
  String get wpStatusSkipped => 'Pominięte';

  @override
  String get paAdd => 'Zaplanuj aktywność';

  @override
  String get paEditTitle => 'Edytuj plan';

  @override
  String get paWhat => 'Co';

  @override
  String get paWhen => 'Kiedy';

  @override
  String get paToday => 'Dzisiaj';

  @override
  String get paTomorrow => 'Jutro';

  @override
  String get paMore => 'Więcej aktywności';

  @override
  String get paMoreTitle => 'Więcej aktywności';

  @override
  String get paMoreCardio => 'Cardio';

  @override
  String get paMoreOther => 'Inne';

  @override
  String get paWhenTitle => 'Wybierz dzień';

  @override
  String get paChange => 'Zmień';

  @override
  String paDayRelative(String relative, String day) {
    return '$relative · $day';
  }

  @override
  String get paDistance => 'Dystans (km)';

  @override
  String get paDuration => 'Czas trwania (min)';

  @override
  String paByItsBlocks(int minutes) {
    return '$minutes min, według bloków';
  }

  @override
  String get paRemoveBlocks => 'Usuń bloki';

  @override
  String get paHowHard => 'Jak ciężko';

  @override
  String get paEasy => 'Lekko';

  @override
  String get paModerate => 'Średnio';

  @override
  String get paHard => 'Ciężko';

  @override
  String get paName => 'Nazwa (opcjonalnie)';

  @override
  String get paSave => 'Zapisz';

  @override
  String get paRemove => 'Usuń';

  @override
  String get paTypeRun => 'Bieg';

  @override
  String get paTypeRide => 'Rower';

  @override
  String get paTypeSwim => 'Pływanie';

  @override
  String get paTypeHike => 'Wędrówka';

  @override
  String get paTypeSport => 'Sport';

  @override
  String get paTypeStrength => 'Trening siłowy';

  @override
  String get paTypeHardDay => 'Inny ciężki dzień';

  @override
  String get paTypeRest => 'Dzień wolny';

  @override
  String paKm(String what, String km) {
    return '$what · $km km';
  }

  @override
  String paMin(String what, int minutes) {
    return '$what · $minutes min';
  }

  @override
  String get paDone => 'Gotowe';

  @override
  String get paSkip => 'Pomiń';

  @override
  String get paEdit => 'Edytuj';

  @override
  String get paNotYet => 'Jeszcze nie';

  @override
  String paLine(String effort, int minutes) {
    return '$effort · $minutes min';
  }

  @override
  String wpForecast(String legs, String upper) {
    return 'Nogi: $legs · Góra: $upper';
  }

  @override
  String get wpBandFresh => 'w pełni sił';

  @override
  String get wpBandRecovering => 'w regeneracji';

  @override
  String get wpBandTired => 'zmęczenie';

  @override
  String get ppTitle => 'Propozycja do Twojego programu';

  @override
  String ppSwap(
    String day,
    String title,
    String otherDay,
    String otherTitle,
    String what,
  ) {
    return 'Zamień $day $title na $otherDay $otherTitle: zostawi 48 godzin luzu przed: $what.';
  }

  @override
  String ppMove(String day, String title, String otherDay, String what) {
    return 'Przenieś $day $title na dzień $otherDay: zostawi 48 godzin luzu przed: $what.';
  }

  @override
  String ppMilderLegs(String day, String title, String what, String when) {
    return 'Lżejszy $day $title: o jedną serię mniej w każdym ćwiczeniu na nogi, każda o powtórzenie dalej od upadku. $what: $when.';
  }

  @override
  String ppMilderUpper(String day, String title, String what, String when) {
    return 'Lżejszy $day $title: o jedną serię mniej w każdym ćwiczeniu na plecy i barki, każda o powtórzenie dalej od upadku. $what: $when.';
  }

  @override
  String ppTaper(
    String day,
    String title,
    int percent,
    String what,
    String when,
  ) {
    return 'Lżejszy $day $title przed zawodami: o $percent% mniej serii, te same ciężary. $what: $when.';
  }

  @override
  String get ppWhenToday => 'dzisiaj';

  @override
  String get ppWhenTomorrow => 'jutro';

  @override
  String ppWhenOn(String weekday) {
    return '$weekday';
  }

  @override
  String ppWhenIn(int days) {
    return 'za $days dni';
  }

  @override
  String get ppAccept => 'Akceptuj';

  @override
  String get ppDecline => 'Nie, dzięki';

  @override
  String get ppAccepted =>
      'Zastosowano propozycję. Twój program zachowuje własny harmonogram.';

  @override
  String get noticeUndo => 'Cofnij';

  @override
  String get noticeDismiss => 'Zamknij';

  @override
  String smTaper(String what, String when) {
    return 'Mniej serii przed zawodami: $what, $when';
  }

  @override
  String get paMatters => 'Czy to ważne?';

  @override
  String get paImportanceRoutine => 'Zwykła';

  @override
  String get paImportanceKey => 'Kluczowa';

  @override
  String get paImportanceRace => 'Zawody';

  @override
  String get paImportanceRoutineHint =>
      'Część Twojego tygodnia: plan tylko lekko się do niej dostosowuje.';

  @override
  String get paImportanceKeyHint =>
      '48 godzin przed nią jest wolne od ciężkiej pracy na to, co obciąża.';

  @override
  String get paImportanceRaceHint =>
      'Jak kluczowa, a do tego ciężary robią się lżejsze w ostatnich dwóch tygodniach przed.';

  @override
  String paRepeat(String weekday) {
    return 'Co tydzień: $weekday';
  }

  @override
  String paChangeSeries(String weekday) {
    return 'Zmień co tydzień: $weekday';
  }

  @override
  String get paRemoveOnce => 'Usuń tylko tę';

  @override
  String get paRemoveSeries => 'Usuń tę i wszystkie następne';

  @override
  String get paHowOften => 'Jak często';

  @override
  String get paOnce => 'Tylko ten dzień';

  @override
  String get paThisOne => 'Tylko tę';

  @override
  String get paLifting => 'Trening';

  @override
  String get paLiftingFree => 'Dowolny trening';

  @override
  String get paLiftingSmart => 'Smart trening';

  @override
  String get paLiftingTitle => 'Który trening';

  @override
  String get paLiftingRoutines => 'Twoje rutyny';

  @override
  String get wpPlanDay => 'Zaplanuj ten dzień';

  @override
  String wpPlanOn(String day) {
    return 'Zaplanuj: $day';
  }

  @override
  String wpDayOver(String weekday) {
    return 'Ten dzień już minął. Zaplanuj następny taki dzień ($weekday), raz lub co tydzień.';
  }

  @override
  String get wpWeekThis => 'Ten tydzień';

  @override
  String get wpWeekNext => 'Następny tydzień';

  @override
  String get wpWeekLast => 'Ostatni tydzień';

  @override
  String wpWeekRange(String from, String to) {
    return '$from – $to';
  }

  @override
  String get wpWeekPrevious => 'Poprzedni tydzień';

  @override
  String get wpWeekFollowing => 'Kolejny tydzień';

  @override
  String get wpBackToThisWeek => 'Wróć do tego tygodnia';

  @override
  String get paWeekly => 'Co tydzień';

  @override
  String paImportanceLine(String importance, String rest) {
    return '$importance · $rest';
  }

  @override
  String get smAheadTitle => 'Nadchodzi';

  @override
  String get smAheadNone => 'Nic w planie na następne trzy dni.';

  @override
  String get smAheadUsed => 'Dzisiejszy trening bierze to pod uwagę.';

  @override
  String smReadinessHold(int score) {
    return 'Gotowość $score: ciężary jak ostatnio';
  }

  @override
  String smReadinessLighter(int score) {
    return 'Gotowość $score: mniej serii, bez dokładania ciężaru';
  }

  @override
  String smReadinessLighterCardio(int score) {
    return 'Gotowość $score: mniej serii, bez dokładania ciężaru, lekkie cardio';
  }

  @override
  String get smReadinessHoldPlain => 'Ciężary jak ostatnio';

  @override
  String get smReadinessLighterPlain => 'Mniej serii, bez dokładania ciężaru';

  @override
  String get smReadinessLighterCardioPlain =>
      'Mniej serii, bez dokładania ciężaru, lekkie cardio';

  @override
  String get smReadinessHoldWhy => 'Ciężary bez zmian, Twoja decyzja na dziś';

  @override
  String get smReadinessLighterWhy => 'Dziś lżej, Twoja decyzja na dziś';

  @override
  String smWas(String value) {
    return '(było $value)';
  }

  @override
  String smNamesAnd(String first, String last) {
    return '$first i $last';
  }

  @override
  String smHeldNote(String names) {
    return 'Ciężary: progresja chciała więcej ($names); dziś zostają ciężary z ostatniego razu.';
  }

  @override
  String smLighterLegs(String what, String when) {
    return 'Lżej na nogi: $what, $when';
  }

  @override
  String smLighterUpper(String what, String when) {
    return 'Lżej na górę: $what, $when';
  }

  @override
  String smEasyCardio(String what, String when) {
    return 'Cardio zostaje lekkie: $what, $when';
  }

  @override
  String smHarder(String when) {
    return 'Dziś trochę więcej: dzień wolny $when';
  }

  @override
  String get smWhenTomorrow => 'jutro';

  @override
  String smWhenOn(String weekday) {
    return '$weekday';
  }

  @override
  String get smPlanAsUsual => 'Planuj jak zwykle';

  @override
  String get smFollowPlans => 'Uwzględniaj moje plany';

  @override
  String get dtToday => 'Dzisiaj';

  @override
  String dtNextLifting(String what, String when) {
    return 'Następnie: $what · $when';
  }

  @override
  String get dtTrainAgain => 'Trenuj dziś jeszcze raz';

  @override
  String get dtAgainTitle => 'Druga sesja dzisiaj';

  @override
  String get dtAgainBody =>
      'Mięśnie trenowane dziś wcześniej ustępują innym, chyba że wybierzesz je ręcznie.';

  @override
  String dtBackToNext(String when) {
    return 'Zaplanuj zamiast tego: $when';
  }

  @override
  String dtSessionLine(String name, int minutes) {
    return '$name · $minutes min';
  }

  @override
  String get dtInProgressBody => 'Zakończ go, zanim zaczniesz następny.';

  @override
  String dtDoneLine(String what) {
    return '$what dzisiaj';
  }

  @override
  String dtDoneLineFrom(String what, String store) {
    return '$what dzisiaj, z $store';
  }

  @override
  String dtNextCardio(String when) {
    return 'Następne cardio · $when';
  }

  @override
  String get dtEasyOnly =>
      'Tylko lekkie opcje: dzisiejsza sesja była ciężka lub długa.';

  @override
  String get smWhenToday => 'dzisiaj';

  @override
  String smNoCardioBlock(String what, String when) {
    return 'Bez bloku cardio: $what, $when';
  }

  @override
  String get cardioWhyEasyAfterToday =>
      'Lekko, po ciężkiej lub długiej sesji wcześniej dzisiaj.';

  @override
  String get cardioWhyEasyForReadiness => 'Lekko, bo Gotowość jest dziś niska.';

  @override
  String get daTodayInline => 'dzisiaj';

  @override
  String daTomorrowInline(String weekday) {
    return 'jutro · $weekday';
  }

  @override
  String get daWhyNoLifting =>
      'Na dziś: nie było dziś jeszcze treningu siłowego.';

  @override
  String get daWhyNoCardio => 'Na dziś: nie było dziś jeszcze cardio.';

  @override
  String get daWhyPlanned => 'Na dziś: jest w dzisiejszym planie.';

  @override
  String get daWhyWeekNeeds =>
      'Na dziś: inaczej cardio z tego tygodnia nie zmieści się w pozostałych dniach.';

  @override
  String daWhyLifted(String when, String what) {
    return 'Na $when: dziś już był trening ($what).';
  }

  @override
  String daWhyLiftedNoCardio(String when, String what) {
    return 'Na $when: dziś był trening ($what), a cardio nie jest na dziś zaplanowane.';
  }

  @override
  String daWhyCardioDone(String when, String what) {
    return 'Na $when: $what wystarcza jako dzisiejsze cardio.';
  }

  @override
  String daWhyCardioDoneFrom(String when, String what, String store) {
    return 'Na $when: $what z $store wystarcza jako dzisiejsze cardio.';
  }

  @override
  String daWhyCardioCounts(String when, String what) {
    return 'Na $when: $what liczy się już jako dzisiejszy trening.';
  }

  @override
  String daWhyCardioCountsFrom(String when, String what, String store) {
    return 'Na $when: $what z $store liczy się już jako dzisiejszy trening.';
  }

  @override
  String get daWhyInProgress =>
      'Trening jest w toku. Zakończ go, zanim zaczniesz następny.';

  @override
  String daBasis(String parts) {
    return 'Na podstawie: $parts.';
  }

  @override
  String daJoin2(String a, String b) {
    return '$a i $b';
  }

  @override
  String daJoin3(String a, String b, String c) {
    return '$a, $b i $c';
  }

  @override
  String get daPartToday => 'dzisiejsze treningi';

  @override
  String daPartTodayHealth(String store) {
    return 'dzisiejsze treningi (także z $store)';
  }

  @override
  String get daPartRecovery => 'Twoja regeneracja';

  @override
  String get daPartWeekPlan => 'Twój plan tygodnia';

  @override
  String get daPartCardioGoal => 'Twój tygodniowy cel cardio';

  @override
  String get daChangeWeekPlan => 'Plan tygodnia';

  @override
  String get daChangeProfile => 'Profil treningowy';

  @override
  String get daChangeCardio => 'Ustawienia cardio';

  @override
  String get daAddCardio => 'Dodaj cardio na dziś';

  @override
  String daSeeWorkout(String when) {
    return 'Zobacz trening na $when';
  }

  @override
  String daSeeSession(String when) {
    return 'Zobacz sesję na $when';
  }

  @override
  String get daHideNext => 'Ukryj';

  @override
  String get daCaptionToday => 'Na dziś';

  @override
  String get daCaptionDone => 'Zrobione dzisiaj';

  @override
  String get daCaptionInProgress => 'W toku';

  @override
  String get anTitle => 'Kontrola planu';

  @override
  String get anOpen => 'Zobacz pełną kontrolę';

  @override
  String anCountOnTarget(int count) {
    return 'zgodne z celem: $count';
  }

  @override
  String anCountWorthALook(int count) {
    return 'warte uwagi: $count';
  }

  @override
  String anCountHoldingBack(int count) {
    return 'hamujące postęp: $count';
  }

  @override
  String get anAllOnTarget => 'Wszystko jest zgodne z celem.';

  @override
  String anCheckedFor(String goal, String level) {
    return 'Sprawdzono dla: $goal · $level';
  }

  @override
  String get anChangeProfile => 'Zmień cel';

  @override
  String get anEmpty => 'Dodaj ćwiczenia, żeby zobaczyć, jak wypada ten plan.';

  @override
  String get anSessionNote =>
      'To jedna sesja. Kontrola tygodniowa wymaga całego tygodnia: dodaj rutynę do planu tygodnia lub programu, żeby ją zobaczyć.';

  @override
  String get anStatusOnTarget => 'Zgodnie z celem';

  @override
  String get anStatusWorthALook => 'Warte uwagi';

  @override
  String get anStatusHoldingBack => 'Hamuje postęp';

  @override
  String get anGuideline => 'Wskazówka';

  @override
  String get anGuidelineNote =>
      'Wskazówka, nie ocena: badania nie wyznaczają tu twardej normy.';

  @override
  String anInWeeks(String weeks) {
    return 'W tygodniach $weeks';
  }

  @override
  String anInWeek(String week) {
    return 'W tygodniu $week';
  }

  @override
  String get anInEveryWeek => 'W każdym tygodniu';

  @override
  String anSets(num count, String value) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$value serii',
      many: '$value serii',
      few: '$value serie',
      one: '$value seria',
    );
    return '$_temp0';
  }

  @override
  String anDays(num count, String value) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$value dni',
      many: '$value dni',
      few: '$value dni',
      one: '$value dzień',
    );
    return '$_temp0';
  }

  @override
  String anMinutes(String minutes) {
    return '$minutes min';
  }

  @override
  String anNotClassified(String names) {
    return 'Jeszcze nieprzypisane do wzorców ruchu: $names. Liczą się do mięśni, ale nie do wzorców ani równowagi.';
  }

  @override
  String get anCheckKeyLift => 'Główne boje';

  @override
  String get anCheckMuscleVolume => 'Serie tygodniowo';

  @override
  String get anCheckMuscleFrequency => 'Dni treningowe na mięsień';

  @override
  String get anCheckMovementPatterns => 'Wzorce ruchu';

  @override
  String get anCheckPushPull => 'Push i pull';

  @override
  String get anCheckQuadHinge => 'Nogi: kolana i biodra';

  @override
  String get anCheckRepRange => 'Zakresy powtórzeń';

  @override
  String get anCheckBackToBack => 'Dni z rzędu';

  @override
  String get anCheckSessionMuscle => 'Serie na mięsień w sesji';

  @override
  String get anCheckSessionWorkload => 'Wielkość sesji';

  @override
  String get anCheckSessionTime => 'Czas sesji';

  @override
  String get anCheckProgression => 'Progresja';

  @override
  String get anCheckDeload => 'Lżejsze tygodnie';

  @override
  String get anCheckEffort => 'Cele wysiłku';

  @override
  String get anSectionFindings => 'Na co spojrzeć';

  @override
  String get anSectionOnTarget => 'Zgodnie z celem';

  @override
  String get anSectionWeeks => 'Tygodnie';

  @override
  String get anWeeksHint =>
      'Serie tygodniowo w każdym tygodniu. Dotknij tygodnia, żeby go sprawdzić.';

  @override
  String anWeekShort(String week) {
    return 'T$week';
  }

  @override
  String get anWeekLighter => 'Lżejszy';

  @override
  String anShowingWeek(String week) {
    return 'Tydzień $week';
  }

  @override
  String get anSectionVolume => 'Serie tygodniowo na mięsień';

  @override
  String get anVolumeHint =>
      'Zacieniowane: zakres dla Twojego celu. Dotknij mięśnia, żeby zobaczyć, co na niego pracuje.';

  @override
  String get anSectionGrid => 'Mięśnie według dni';

  @override
  String get anGridHint =>
      'Serie na każdy mięsień każdego dnia. Obramowane: ciężko dwa dni z rzędu.';

  @override
  String get anSectionFigure => 'Serie na sylwetce';

  @override
  String get anSectionBalance => 'Równowaga';

  @override
  String get anBalancePush => 'Push';

  @override
  String get anBalancePull => 'Pull';

  @override
  String get anBalanceKnee => 'Kolana';

  @override
  String get anBalanceHip => 'Biodra';

  @override
  String anBalanceRange(String min, String max, String first, String second) {
    return 'Wskazówka: $second to $min–$max × $first';
  }

  @override
  String get anSectionPatterns => 'Wzorce ruchu';

  @override
  String get anPatternMissing => 'Brak';

  @override
  String get anSectionReps => 'Zakresy powtórzeń';

  @override
  String get anRepsHeavy => 'Ciężkie 1–5';

  @override
  String get anRepsModerate => 'Średnie 6–12';

  @override
  String get anRepsLight => 'Lekkie 13+';

  @override
  String get anSectionTime => 'Czas sesji';

  @override
  String anTimeBudget(String minutes) {
    return 'Twoje sesje: $minutes min';
  }

  @override
  String get anTimeNoBudget =>
      'Zapisz profil treningowy, żeby porównać sesje ze swoim czasem.';

  @override
  String anDrillTarget(String min, String max) {
    return 'Zakres dla Twojego celu: $min–$max serii w tygodniu';
  }

  @override
  String anDrillEmpty(String muscle) {
    return 'Nic w tym planie nie trenuje tego mięśnia: $muscle.';
  }

  @override
  String get anDrillHelper => 'Mięśnie pomocnicze liczą się jako część serii.';

  @override
  String anDrillPerWeek(String sets) {
    return '$sets tygodniowo';
  }

  @override
  String get anPatternSquat => 'Przysiad';

  @override
  String get anPatternHinge => 'Zgięcie w biodrach';

  @override
  String get anPatternHorizontalPush => 'Wyciskanie poziome';

  @override
  String get anPatternVerticalPush => 'Wyciskanie nad głowę';

  @override
  String get anPatternHorizontalPull => 'Wiosłowanie';

  @override
  String get anPatternVerticalPull => 'Ciągnięcie pionowe';

  @override
  String get anLiftSquat => 'Przysiad';

  @override
  String get anLiftBench => 'Wyciskanie leżąc';

  @override
  String get anLiftDeadlift => 'Martwy ciąg';

  @override
  String get anLiftOverhead => 'Wyciskanie nad głowę';

  @override
  String anVolumeTitle(String muscle, String sets) {
    return '$muscle: $sets tygodniowo';
  }

  @override
  String anVolumeLow(String min, String max) {
    return 'Poniżej $min–$max serii tygodniowo, które pasują do Twojego celu. Mniej więcej do tego poziomu wzrost przyspiesza z liczbą serii.';
  }

  @override
  String get anVolumeMissing => 'Nic w planie nie trenuje go bezpośrednio.';

  @override
  String anVolumeHigh(String min, String max) {
    return 'Powyżej $min–$max serii tygodniowo, które pasują do Twojego celu. Większa liczba rzadko daje więcej wzrostu, a kosztuje regenerację.';
  }

  @override
  String anFrequencyTitle(String muscle, String days) {
    return '$muscle: $days w tygodniu';
  }

  @override
  String anFrequencyBody(String days) {
    return 'Te same serie dają więcej, gdy rozłożysz je w tygodniu. Minimum: $days.';
  }

  @override
  String anSessionMuscleTitle(String muscle, String sets, String day) {
    return '$muscle: $sets, $day';
  }

  @override
  String anSessionMuscleBody(String sets) {
    return 'Gdy na jeden mięsień w sesji przypada więcej niż $sets, kolejne serie dają niewiele.';
  }

  @override
  String anBackToBackTitle(String muscle, String day, String nextDay) {
    return '$muscle: $day i $nextDay';
  }

  @override
  String anBackToBackSameTitle(String muscle, String day) {
    return '$muscle: $day, dwa dni z rzędu';
  }

  @override
  String anBackToBackBody(String sets, String nextSets) {
    return '$sets i $nextSets dzień po dniu zostawiają mało czasu na regenerację.';
  }

  @override
  String anPatternTitle(String pattern) {
    return 'Brakuje: $pattern';
  }

  @override
  String get anPatternBody =>
      'Plan z podstawowymi wzorcami ruchu trenuje ciało równomiernie.';

  @override
  String anPushPullTitle(String push, String pull) {
    return 'Push $push · pull $pull tygodniowo';
  }

  @override
  String get anPushPullBody =>
      'Popularna wskazówka: mniej więcej tyle samo ciągnięcia co wyciskania.';

  @override
  String anQuadHingeTitle(String quad, String hinge) {
    return 'Kolana $quad · biodra $hinge tygodniowo';
  }

  @override
  String get anQuadHingeBody =>
      'Popularna wskazówka: pracy na biodra (martwe ciągi, uginanie nóg) powinno być mniej więcej tyle co pracy na kolana (przysiady, wykroki, prostowanie nóg).';

  @override
  String anRepsHeavyTitle(String share) {
    return '$share% serii to 1–5 powtórzeń';
  }

  @override
  String get anRepsHeavyBody =>
      'Przy Twoim celu większość serii działa najlepiej od 6 powtórzeń w górę. Bardzo ciężkie serie kosztują więcej regeneracji przy tym samym wzroście.';

  @override
  String get anRepsNoHeavyTitle => 'Brak ciężkich serii w głównych bojach';

  @override
  String anRepsFewHeavyTitle(String share) {
    return '$share% ciężkich serii w głównych bojach';
  }

  @override
  String get anRepsStrengthBody =>
      'Siła rośnie najbardziej dzięki ciężkim seriom po 1–5 powtórzeń w bojach, które chcesz poprawić.';

  @override
  String anKeyLiftMissingTitle(String lift) {
    return 'Brakuje: $lift';
  }

  @override
  String get anKeyLiftMissingBody =>
      'Żeby wzmocnić dany bój, plan musi go ćwiczyć.';

  @override
  String anKeyLiftTitle(String lift, String sets, String days) {
    return '$lift: $sets, $days w tygodniu';
  }

  @override
  String anKeyLiftBody(String sets, String days) {
    return 'Siła rośnie przy ok. $sets tego boju tygodniowo, rozłożonych co najmniej na $days.';
  }

  @override
  String anWorkloadTitle(String day, String sets) {
    return '$day: $sets';
  }

  @override
  String anWorkloadBody(String sets) {
    return 'Gdy w sesji jest więcej niż $sets, w ostatnich spada skupienie i wysiłek.';
  }

  @override
  String anTimeTitle(String day, String minutes) {
    return '$day: ok. $minutes';
  }

  @override
  String anTimeBody(String minutes) {
    return 'Dłużej niż $minutes, które masz na sesję.';
  }

  @override
  String get anProgressionTitle => 'Każdy tydzień jest taki sam';

  @override
  String get anProgressionBody =>
      'Nic się nie zmienia z tygodnia na tydzień i nie ma zasady progresji, więc plan nie mówi, kiedy dołożyć ciężar lub powtórzenia.';

  @override
  String anDeloadMissingTitle(String weeks) {
    return 'Tygodnie bez lżejszego: $weeks';
  }

  @override
  String get anDeloadMissingBody =>
      'Lżejszy tydzień co jakiś czas pozwala zejść zmęczeniu, dzięki czemu ciężkie tygodnie dalej dają efekty.';

  @override
  String anDeloadHeavyTitle(String week) {
    return 'Tydzień $week jest prawie tak samo ciężki';
  }

  @override
  String anDeloadHeavyBody(String share) {
    return 'Zachowuje $share% serii zwykłego tygodnia przy tym samym wysiłku.';
  }

  @override
  String get anEffortTitle => 'Brak celów wysiłku';

  @override
  String get anEffortBody =>
      'Żadna seria nie mówi, jak ciężko ma być, więc tygodnie nie mogą wskazać, kiedy cisnąć, a kiedy odpuścić.';

  @override
  String get anOnTargetBody => 'Tu nie trzeba nic zmieniać.';

  @override
  String anFixAddSets(String sets, String muscle) {
    return 'Dodaj tygodniowo ok. $sets ($muscle).';
  }

  @override
  String anFixRemoveSets(String sets, String muscle) {
    return 'Usuń tygodniowo ok. $sets ($muscle).';
  }

  @override
  String anFixSpread(String muscle, String days) {
    return 'Trenuj $muscle przez $days w tygodniu: przenieś część serii na inny dzień.';
  }

  @override
  String anFixMoveSets(String sets, String muscle, String day) {
    return 'Przenieś ok. $sets ($muscle) z dnia $day na inny.';
  }

  @override
  String anFixSpaceDays(String day, String nextDay, String muscle) {
    return 'Wstaw dzień wolny między $day a $nextDay albo przenieś z jednego z nich pracę na ten mięsień ($muscle).';
  }

  @override
  String anFixSpaceSameDay(String day, String muscle) {
    return 'Wstaw dzień wolny między jednym $day a następnym albo przenieś z jednego z nich pracę na ten mięsień ($muscle).';
  }

  @override
  String get anFixPatternSquat =>
      'Dodaj przysiad, wyciskanie nogami lub wykroki.';

  @override
  String get anFixPatternHinge =>
      'Dodaj rumuński martwy ciąg, hip thrust lub prostowanie tułowia.';

  @override
  String get anFixPatternHorizontalPush =>
      'Dodaj wyciskanie leżąc, pompki lub wyciskanie na maszynie.';

  @override
  String get anFixPatternVerticalPush => 'Dodaj wyciskanie nad głowę.';

  @override
  String get anFixPatternHorizontalPull => 'Dodaj wiosłowanie.';

  @override
  String get anFixPatternVerticalPull =>
      'Dodaj podciąganie lub ściąganie drążka.';

  @override
  String anFixMorePull(String sets) {
    return 'Dodaj tygodniowo ok. $sets wiosłowania lub ściągania drążka.';
  }

  @override
  String anFixMorePush(String sets) {
    return 'Dodaj tygodniowo ok. $sets wyciskania lub pompek.';
  }

  @override
  String anFixMoreKnee(String sets) {
    return 'Dodaj tygodniowo ok. $sets przysiadów, wykroków lub prostowania nóg.';
  }

  @override
  String anFixMoreHip(String sets) {
    return 'Dodaj tygodniowo ok. $sets martwych ciągów lub uginania nóg.';
  }

  @override
  String get anFixModerateReps => 'Zrób część serii na 6–12 powtórzeń.';

  @override
  String get anFixHeavyReps =>
      'Zrób część serii głównych bojów ciężko: 1–5 powtórzeń.';

  @override
  String get anFixLightReps =>
      'Dodaj kilka lżejszych serii po 13–20 powtórzeń.';

  @override
  String anFixTrimSets(String sets, String day) {
    return 'Odejmij ok. $sets ($day) albo rozłóż je na dwa dni.';
  }

  @override
  String anFixTrimMinutes(String minutes, String day) {
    return 'Skróć o ok. $minutes ($day): mniej serii lub krótsze przerwy.';
  }

  @override
  String get anFixLiftSquat => 'Dodaj przysiad lub zbliżoną odmianę.';

  @override
  String get anFixLiftBench => 'Dodaj wyciskanie leżąc lub zbliżoną odmianę.';

  @override
  String get anFixLiftDeadlift => 'Dodaj martwy ciąg lub zbliżoną odmianę.';

  @override
  String get anFixLiftOverhead =>
      'Dodaj wyciskanie nad głowę lub zbliżoną odmianę.';

  @override
  String anFixLiftSets(String sets, String exercise) {
    return '$exercise: dojdź do ok. $sets tygodniowo.';
  }

  @override
  String anFixLiftDays(String exercise, String days) {
    return '$exercise: trenuj $days w tygodniu.';
  }

  @override
  String get anFixProgression =>
      'Ustaw zasadę progresji albo zrób późniejsze tygodnie trochę ciężej.';

  @override
  String anFixDeload(String weeks) {
    return 'Zaplanuj lżejszy tydzień mniej więcej co $weeks tyg.';
  }

  @override
  String anFixLightenDeload(String week) {
    return 'W tygodniu $week zmniejsz liczbę serii o około jedną trzecią albo kończ dalej od upadku.';
  }

  @override
  String get anFixEffort =>
      'Ustaw powtórzenia w zapasie w głównych seriach roboczych.';

  @override
  String get anSectionSessionVolume => 'Serie na mięsień';

  @override
  String get anSessionVolumeHint =>
      'Serie na każdy mięsień w tej sesji. Zacieniowane: do poziomu, powyżej którego kolejne serie dają niewiele.';

  @override
  String get anWeeksLegend => 'Jasne słupki to lżejsze tygodnie.';

  @override
  String anDrillTitle(String muscle, String sets) {
    return '$muscle: $sets tygodniowo';
  }

  @override
  String get choiceStepperHint => 'Przesuń w górę lub w dół, żeby zmienić';

  @override
  String get choiceFilter => 'Filtr';

  @override
  String choiceFilterLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Filtr, aktywnych $count',
      many: 'Filtr, aktywnych $count',
      few: 'Filtr, aktywne $count',
      one: 'Filtr, aktywny 1',
      zero: 'Filtr',
    );
    return '$_temp0';
  }

  @override
  String get choiceShowing => 'Pokazuje';

  @override
  String get choiceReset => 'Resetuj';

  @override
  String get choicePrevious => 'Poprzednie';

  @override
  String get choiceNext => 'Dalej';

  @override
  String get choiceRangeLightest => 'Najlżejszy';

  @override
  String get choiceRangeHeaviest => 'Najcięższy';

  @override
  String get choiceRangeStep => 'Co';

  @override
  String get choiceRangeAlsoHas => 'Ma też';

  @override
  String get choiceRangeAdd => 'Dodaj ciężar';

  @override
  String choiceRangeRemove(String weight) {
    return 'Usuń $weight';
  }

  @override
  String get gymWeightsRange => 'Zakres';

  @override
  String get gymWeightsPickEach => 'Wybierz każdy';

  @override
  String gymDumbbellPairs(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count par',
      many: '$count par',
      few: '$count pary',
      one: '1 para',
    );
    return '$_temp0';
  }

  @override
  String gymKettlebellCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count kettlebelli',
      many: '$count kettlebelli',
      few: '$count kettlebelle',
      one: '1 kettlebell',
    );
    return '$_temp0';
  }

  @override
  String get gymKettlebellHowMany => 'Ile sztuk każdego';

  @override
  String gymWeightTimes(int count) {
    return '×$count';
  }

  @override
  String gymWeightCountOf(String weight) {
    return 'Ile sztuk $weight';
  }

  @override
  String get puAvailable => 'Dostępna aktualizacja';

  @override
  String puVersions(String from, String to) {
    return 'Wersja $from → $to';
  }

  @override
  String puVersionTo(String to) {
    return 'Wersja $to';
  }

  @override
  String puTitle(String program) {
    return 'Aktualizuj $program';
  }

  @override
  String get puStays =>
      'Zapisane treningi, Twoje notatki i ustawione wideo zostają. Zamienione przez Ciebie ćwiczenia zostają i dostają nowe serie.';

  @override
  String get puStaysEdited =>
      'Twoje zmiany w tym planie zostają. Tak samo zapisane treningi, notatki i ustawione wideo. Zamienione przez Ciebie ćwiczenia zostają i dostają nowe serie.';

  @override
  String get puLosesEdits =>
      'Twojej kopii nie da się połączyć z nową wersją. Aktualizacja zastąpi Twoje zmiany w planie. Zapisane treningi, notatki, ustawione wideo i zamiany ćwiczeń, które nadal są w planie, zostają.';

  @override
  String get puOwn => 'Brak w nowej wersji';

  @override
  String get puOwnHint => 'Zaznaczone ćwiczenia zostają w Twoim planie.';

  @override
  String get puChanges => 'Co się zmieni';

  @override
  String get puChangesHint => 'Odznacz ćwiczenie, żeby zostawić je bez zmian.';

  @override
  String get puNoChanges =>
      'Żadne ćwiczenie, seria ani notatka się nie zmienia.';

  @override
  String get puUpdate => 'Aktualizuj program';

  @override
  String get puReplace => 'Zastąp moją wersję';

  @override
  String get puReplaceTitle => 'Zastąpić Twoją wersję?';

  @override
  String puReplaceBody(String program) {
    return 'Twoje zmiany w programie $program przepadną. Nie można tego cofnąć.';
  }

  @override
  String get puKeep => 'Zachowaj moją wersję';

  @override
  String puUpdated(String program) {
    return 'Zaktualizowano $program';
  }

  @override
  String get puNotUpdated =>
      'Plan w międzyczasie się zmienił. Nic nie zaktualizowano.';

  @override
  String get puEveryWeek => 'Każdy tydzień';

  @override
  String puWeeks(int count, String weeks) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Tygodnie $weeks',
      many: 'Tygodnie $weeks',
      few: 'Tygodnie $weeks',
      one: 'Tydzień $weeks',
    );
    return '$_temp0';
  }

  @override
  String puFromTo(String what, String from, String to) {
    return '$what $from → $to';
  }

  @override
  String get puWeekCount => 'Tygodnie';

  @override
  String get puPercent => '% 1RM';

  @override
  String get puReps => 'Powtórzenia';

  @override
  String get puWarmups => 'Rozgrzewki';

  @override
  String get puRest => 'Przerwa';

  @override
  String get puAdded => 'Dodane';

  @override
  String get puRemoved => 'Usunięte';

  @override
  String puReplacedBy(String exercise) {
    return 'Zastąpione przez: $exercise';
  }

  @override
  String get puRestChanged => 'Zmienia się przerwa';

  @override
  String get puWarmupsChanged => 'Zmieniają się serie rozgrzewkowe';

  @override
  String get puTechniqueChanged => 'Zmienia się technika ostatniej serii';

  @override
  String get puSubstitutesChanged => 'Zmieniają się zamienniki';

  @override
  String get puOtherChanged =>
      'Zmienia się kolejność, superseria lub sposób zapisu';

  @override
  String puNotes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Notatki przy $count ćwiczeniach mają nową treść.',
      many: 'Notatki przy $count ćwiczeniach mają nową treść.',
      few: 'Notatki przy $count ćwiczeniach mają nową treść.',
      one: 'Notatka przy 1 ćwiczeniu ma nową treść.',
    );
    return '$_temp0';
  }

  @override
  String puVideos(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Zmieniają się wideo $count ćwiczeń.',
      many: 'Zmieniają się wideo $count ćwiczeń.',
      few: 'Zmieniają się wideo $count ćwiczeń.',
      one: 'Zmienia się wideo 1 ćwiczenia.',
    );
    return '$_temp0';
  }

  @override
  String puRenamed(String from, String to) {
    return '$from nazywa się teraz $to.';
  }

  @override
  String bpWeekPager(String unit, int week, int total) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'Cykl',
      'other': 'Tydzień',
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
  String get chartRangeAll => 'Całość';

  @override
  String get bodyChartRangeTooFew =>
      'W tym zakresie są mniej niż dwa ważenia. Wybierz dłuższy.';

  @override
  String get libFilterShow => 'Pokaż';

  @override
  String libFilterOnlyGym(String gym) {
    return 'Tylko to, co ma $gym';
  }

  @override
  String libFilterGymHides(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Ukrywa $count ćwiczeń',
      many: 'Ukrywa $count ćwiczeń',
      few: 'Ukrywa $count ćwiczenia',
      one: 'Ukrywa 1 ćwiczenie',
      zero: 'Niczego tu nie ukrywa',
    );
    return '$_temp0';
  }

  @override
  String thProgramSpot(String unit, String program, int week, int day) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'Cykl',
      'other': 'Tydzień',
    });
    return '$program · $_temp0 $week · Dzień $day';
  }

  @override
  String thProgramDay(String program, int day) {
    return '$program · Dzień $day';
  }

  @override
  String thWeekDay(String unit, int week, int day) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'Cykl',
      'other': 'Tydzień',
    });
    return '$_temp0 $week · Dzień $day';
  }

  @override
  String get thPlannedEyebrow => 'Plan na dziś';

  @override
  String thAboutMinutes(int minutes) {
    return 'ok. $minutes min';
  }

  @override
  String thMoreExercises(int count) {
    return 'i jeszcze $count';
  }

  @override
  String thAlsoToday(String what) {
    return 'Dziś też: $what';
  }

  @override
  String get thDoSomethingElse => 'Zrób coś innego';

  @override
  String get thTrainAnyway => 'Trenuj mimo to';

  @override
  String get thStart => 'Start';

  @override
  String thInsteadOf(String name) {
    return 'Zamiast: $name';
  }

  @override
  String get thInsteadOfRest => 'Trenuj w dniu wolnym';

  @override
  String thStaysPlanned(String name) {
    return '$name zostaje w planie, dopóki tego nie pominiesz.';
  }

  @override
  String get thOptSmart => 'Smart trening';

  @override
  String get thOptSmartBody => 'Ułożony na dziś z tego, co wypoczęte';

  @override
  String get thOptRoutine => 'Rutyna';

  @override
  String get thOptRoutineNone => 'Utwórz ją albo zacznij od szablonu';

  @override
  String get thOptOtherDay => 'Inny dzień tego tygodnia';

  @override
  String get thOptCardio => 'Cardio';

  @override
  String get thOptCardioBody => 'Bieg, rower, wiosła i więcej';

  @override
  String get thOptEmpty => 'Pusty trening';

  @override
  String get thOptEmptyBody => 'Dodawaj ćwiczenia po drodze';

  @override
  String get thOptSkip => 'Pomiń ten dzień';

  @override
  String thAndMore(String names, int count) {
    return '$names i jeszcze $count';
  }

  @override
  String get thInProgress => 'W toku';

  @override
  String thExercisesOf(int done, int total) {
    return 'Ćwiczenia: $done z $total';
  }

  @override
  String thSetsOf(int done, int total) {
    return 'Serie: $done z $total';
  }

  @override
  String get thNext => 'Następne';

  @override
  String thElapsed(int minutes) {
    return '$minutes min';
  }

  @override
  String get thEndWorkout => 'Zakończ trening';

  @override
  String get thEndTitle => 'Zakończyć ten trening?';

  @override
  String get thEndBody =>
      'To, co zapisano, zostaje. Możesz to jeszcze edytować w podsumowaniu.';

  @override
  String get thEndConfirm => 'Zakończ trening';

  @override
  String get dsDoneToday => 'Zrobione dzisiaj';

  @override
  String dsTotal(String facts) {
    return 'Razem: $facts';
  }

  @override
  String dsSessions(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count sesji',
      many: '$count sesji',
      few: '$count sesje',
      one: '1 sesja',
    );
    return '$_temp0';
  }

  @override
  String dsRecords(int count, String names) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count rekordów',
      many: '$count rekordów',
      few: '$count rekordy',
      one: '1 rekord',
    );
    return '$_temp0: $names';
  }

  @override
  String thUpNext(String when) {
    return 'Następnie · $when';
  }

  @override
  String get thRestEyebrow => 'Dzień wolny';

  @override
  String get thRestTitle => 'Odpocznij i wróć silniej';

  @override
  String get thRestBody =>
      'Regeneracja jest częścią treningu. Sen i spacer pomogą bardziej niż dodatkowa sesja.';

  @override
  String get thPartLegs => 'Nogi';

  @override
  String get thPartPush => 'Klatka, barki, triceps';

  @override
  String get thPartPull => 'Plecy i biceps';

  @override
  String get thReadyFresh => 'wypoczęte';

  @override
  String get thReadyAlmost => 'prawie wypoczęte';

  @override
  String get thReadyToday => 'gotowe później dzisiaj';

  @override
  String get thReadyTomorrow => 'gotowe jutro';

  @override
  String thReadyOn(String weekday) {
    return 'gotowe: $weekday';
  }

  @override
  String get thNothingEyebrow => 'Na dziś nic w planie';

  @override
  String get thNothingTitle => 'Trenuj, jeśli masz ochotę';

  @override
  String get thStartSmart => 'Zacznij Smart trening';

  @override
  String thSmartAbout(String title, int minutes) {
    return '$title · ok. $minutes min';
  }

  @override
  String get thRoutinesTitle => 'Albo jedna z Twoich rutyn';

  @override
  String thAllRoutines(int count) {
    return 'Wszystkie ($count)';
  }

  @override
  String get thStartEmpty => 'Zacznij pusty trening';

  @override
  String get thWelcome => 'Witaj';

  @override
  String get thFirstTitle => 'Czas na Twój pierwszy trening';

  @override
  String get thFirstBody =>
      'Wybierz gotowy program, a ekran Dzisiaj pokaże, co trenować każdego dnia.';

  @override
  String get thPickProgram => 'Wybierz program';

  @override
  String thCycleWorkouts(int done, int planned) {
    String _temp0 = intl.Intl.pluralLogic(
      planned,
      locale: localeName,
      other: 'Treningi w tym cyklu: $done z $planned',
      many: 'Treningi w tym cyklu: $done z $planned',
      few: 'Treningi w tym cyklu: $done z $planned',
      one: 'Treningi w tym cyklu: $done z 1',
    );
    return '$_temp0';
  }

  @override
  String thLiftingDays(int done, int planned) {
    return 'Dni siłowe: $done z $planned';
  }

  @override
  String thLiftingDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dni siłowych',
      many: '$count dni siłowych',
      few: '$count dni siłowe',
      one: '1 dzień siłowy',
    );
    return '$_temp0';
  }

  @override
  String thCardioOf(int done, int target) {
    return '$done z $target min cardio';
  }

  @override
  String thCardioMinutes(int minutes) {
    return '$minutes min cardio';
  }

  @override
  String get thLegsRecovering => 'Nogi w regeneracji';

  @override
  String get thLegsFresh => 'Nogi wypoczęte';

  @override
  String get thUpperRecovering => 'Góra w regeneracji';

  @override
  String get thUpperFresh => 'Góra wypoczęta';

  @override
  String thStripDay(String day, String state) {
    return '$day: $state';
  }

  @override
  String get thStripTrained => 'po treningu';

  @override
  String get thStripLifting => 'siłowy w planie';

  @override
  String get thStripCardio => 'cardio w planie';

  @override
  String get thStripFree => 'nic w planie';

  @override
  String get cardioYourWeek => 'Twój tydzień';

  @override
  String get cardioWeeklyTarget => 'Cel tygodniowy';

  @override
  String get cardioTargetNone => 'Brak';

  @override
  String get cardioNoCardioPlanned => 'Cardio nie jest planowane';

  @override
  String get cardioAfterLifting => 'Po ciężarach';

  @override
  String get cardioAfterLiftingHint =>
      'Krótki lekki blok na koniec dnia siłowego';

  @override
  String get cardioStandalone => 'Osobne sesje';

  @override
  String get cardioStandaloneHint => 'W dni bez ciężarów';

  @override
  String get cardioShapeLength => 'Długość';

  @override
  String get cardioShapeActivity => 'Aktywność';

  @override
  String cardioSettingsRowSubtitle(int minutes, String shapes) {
    return '$minutes min tygodniowo · $shapes';
  }

  @override
  String get cardioShapesBoth => 'po ciężarach + osobno';

  @override
  String get cardioShapesAfter => 'po ciężarach';

  @override
  String get cardioShapesStandalone => 'osobno';

  @override
  String get cardioSettingsRowNone => 'Bez planowanego cardio';

  @override
  String get wpReasonAfterLifting =>
      'Lekkie schłodzenie po ciężarach: ciało jest już rozgrzane, więc bez rozgrzewki.';

  @override
  String get cardioWhyAfterLifting =>
      'Krótki lekki blok po dzisiejszych ciężarach: bez rozgrzewki, od razu strefa 2.';

  @override
  String wpPlusCardio(int minutes) {
    return '+ $minutes min cardio';
  }

  @override
  String get daWhyAfterLifting => 'Został jeszcze lekki blok po ciężarach.';

  @override
  String get gymWeightBands => 'Gumy oporowe';

  @override
  String get gymBandsUnlisted => 'Brak listy · dowolny kolor';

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
    return '$_temp0 · od $from do $to';
  }

  @override
  String get gymBandsHint =>
      'Od najlżejszej. Przeciągnij, żeby zmienić kolejność: to drabina od najłatwiejszej do najtrudniejszej.';

  @override
  String get gymBandsEmpty =>
      'Brak gum na liście. Dopóki ich nie dodasz, w seriach wybierasz zwykłe kolory.';

  @override
  String get gymBandsStartPower => 'Power bandy';

  @override
  String get gymBandsStartMini => 'Mini bandy';

  @override
  String get gymBandsStartFrom => 'Zacznij od typowego zestawu';

  @override
  String get gymBandAdd => 'Dodaj gumę';

  @override
  String get gymBandsSort => 'Sortuj według oporu';

  @override
  String get gymBandsClear => 'Wyczyść listę';

  @override
  String gymBandEdit(String band) {
    return 'Edytuj $band';
  }

  @override
  String get gymBandColour => 'Kolor';

  @override
  String get gymBandName => 'Nazwa';

  @override
  String get gymBandNameHint => 'Opcjonalnie, np. Lekka lub 41 mm';

  @override
  String gymBandResistance(String unit) {
    return 'Opór ($unit)';
  }

  @override
  String get gymBandResistanceHint =>
      'Opcjonalnie. Gumy mają zwykle podany zakres; jedna wartość też wystarczy.';

  @override
  String get gymBandFrom => 'Od';

  @override
  String get gymBandTo => 'Do';

  @override
  String get gymBandCount => 'Ile sztuk';

  @override
  String get gymBandRemove => 'Usuń gumę';

  @override
  String gymBandRange(String from, String to) {
    return '$from–$to';
  }

  @override
  String get choiceGymBands => 'Gumy z tej siłowni';

  @override
  String get choiceGymBandsAssist => 'Gumy z siłowni, wspomagające';

  @override
  String get choiceGymBandsResist => 'Gumy z siłowni jako obciążenie';

  @override
  String get choiceGymBandsHelp =>
      'W każdej serii wybierasz jedną z gum siłowni, w której trenujesz, od najlżejszej do najcięższej. Siłownia bez listy gum proponuje zwykłe kolory.';

  @override
  String get bandRoleTitle => 'Guma';

  @override
  String get bandRoleAssists => 'Wspomaga';

  @override
  String get bandRoleResists => 'Jest obciążeniem';

  @override
  String get bandRoleAssistsHelp =>
      'Lżejsza guma to trudniej; bez gumy jest najtrudniej.';

  @override
  String get bandRoleResistsHelp =>
      'Mocniejsza guma to trudniej. Jedna guma na serię.';

  @override
  String get bandTarget => 'Docelowa guma';

  @override
  String get bandTargetNone => 'Brak';

  @override
  String bandTargetSummary(String band) {
    return 'guma: $band';
  }

  @override
  String get choiceUseOwnList => 'Użyj własnej listy';

  @override
  String bandEstimatedLoad(String weight) {
    return '≈ $weight szacunkowo';
  }

  @override
  String get cardioPhaseHaptics => 'Wibracje przy zmianie fazy';

  @override
  String get cardioPhaseHapticsHint =>
      'Mocny sygnał na telefonie i Apple Watch, gdy sesja cardio przechodzi do następnej fazy.';

  @override
  String get cardioPhaseCues => 'Pokazuj i sygnalizuj zmiany faz';

  @override
  String get cardioPhaseCuesHint =>
      '3-sekundowe odliczanie i pełnoekranowy komunikat z dźwiękiem licznika przerwy.';

  @override
  String cardioPhaseOf(int phase, int phases) {
    return 'Faza $phase z $phases';
  }

  @override
  String cardioRoundOf(int round, int rounds) {
    return 'Runda $round z $rounds';
  }

  @override
  String get cardioPhaseLeft => 'zostało';

  @override
  String cardioPhaseThen(String phase) {
    return 'Potem $phase';
  }

  @override
  String get cardioPhaseLast => 'Ostatnia faza';

  @override
  String get cardioPhaseByHand => 'Dotknij Dalej, gdy skończysz';

  @override
  String get cardioPhaseRestart => 'Faza od nowa';

  @override
  String get cardioPhaseRestarted => 'Faza zaczęta od nowa';

  @override
  String get cardioPhaseTimeline => 'Sesja';

  @override
  String cardioPhaseToGo(String time) {
    return 'zostało $time';
  }

  @override
  String get cardioPhaseNow => 'Teraz';

  @override
  String cardioPhaseStartsIn(String phase) {
    return '$phase za';
  }

  @override
  String cardioPhaseStarted(String phase) {
    return 'Teraz: $phase';
  }

  @override
  String get cardioLiveFullScreen => 'Pełny ekran';

  @override
  String get cardioLiveFullScreenHint =>
      'Czas, dystans i tętno zapiszą się w następnej serii, gdy zakończysz.';

  @override
  String get devicesHeartFrom => 'Tętno z';

  @override
  String devicesHeartUsing(String device) {
    return 'Używane: $device';
  }

  @override
  String devicesHeartFallback(String primary, String device) {
    return '$primary nie wysyła danych · używane: $device';
  }

  @override
  String get devicesHeartNone => 'Brak odczytu tętna';

  @override
  String get devicesHeartInUse => 'Używane źródło tętna';

  @override
  String get tabWellness => 'Wellness';

  @override
  String get profileExercisesHint => 'Biblioteka, własne ćwiczenia, wideo';

  @override
  String get wlRowOff => 'Wył.';

  @override
  String get wlRowOn => 'Wł.';

  @override
  String wlRowOnWith(String store) {
    return 'Wł. · $store';
  }

  @override
  String get wlPageOn => 'Wszystko w jednym miejscu';

  @override
  String get wlPageOff => 'Wył.';

  @override
  String get wlMasterOnHint =>
      'Gotowość, sen i zakwasy na ekranie Dzisiaj oraz zakładka Wellness';

  @override
  String get wlMasterOffHint =>
      'Wyłączone: bez karty na ekranie Dzisiaj i bez zakładki Wellness';

  @override
  String get wlGroupConnections => 'Połączenia';

  @override
  String get wlGroupToday => 'Na ekranie Dzisiaj';

  @override
  String get wlGroupTab => 'W zakładce Wellness';

  @override
  String get wlGroupSleep => 'Sen';

  @override
  String get wlGroupData => 'Dane';

  @override
  String get wlSyncHint =>
      'Zapisuje treningi i masę ciała; odczytuje sen i dane o sercu';

  @override
  String get wlSyncHintOff => 'Nadal zapisuje treningi i masę ciała';

  @override
  String get wlAllowAction => 'Zezwól';

  @override
  String get wlSoreness => 'Zakwasy';

  @override
  String get wlSorenessHint => 'Mięśnie wciąż w regeneracji';

  @override
  String get wlScores => 'Wyniki Gotowości i Snu';

  @override
  String get wlScoresHint => 'Wyłączenie ukrywa oba, także na ekranie Dzisiaj';

  @override
  String get wlTrainingLoad => 'Obciążenie treningowe';

  @override
  String get wlTrainingLoadHint => 'Wskaźnik Wysiłku dnia i karta obciążenia';

  @override
  String get wlShownWithActivity =>
      'Widoczne, gdy masz zapisaną lub zaimportowaną aktywność';

  @override
  String get wlMuscleRecovery => 'Regeneracja mięśni';

  @override
  String get wlBiomarkers => 'Biomarkery';

  @override
  String get wlBodyWeightOnly => 'Tylko masa ciała, bez zegarka';

  @override
  String get wlNeedsWatch => 'Wymaga zegarka';

  @override
  String get wlSleepGoal => 'Cel snu';

  @override
  String get wlSleepGoalBody =>
      'Ile snu chcesz mieć w zwykłą noc. Trening i dług snu dokładają do tego swoje.';

  @override
  String get wlSleepGoalSteps => 'Co 15 min · od 6 h do 10 h';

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
  String get wlDone => 'Gotowe';

  @override
  String get wlReadiness => 'Gotowość';

  @override
  String get wlSleep => 'Sen';

  @override
  String get wlStrain => 'Wysiłek dnia';

  @override
  String get wlNoData => 'Brak danych';

  @override
  String get wlNeedsAccess => 'Wymaga dostępu';

  @override
  String get wlLearning => 'Uczy się';

  @override
  String get wlNotScored => 'Jeszcze bez wyniku';

  @override
  String wlAsleep(String time) {
    return 'Sen $time';
  }

  @override
  String wlLearningCount(int nights, int total) {
    return '$nights/$total';
  }

  @override
  String get wlNoSleepLastNight => 'Brak danych o śnie z ostatniej nocy';

  @override
  String get wlNoSleepThatNight => 'Brak danych o śnie z tej nocy';

  @override
  String wlLearningOf(int nights, int total) {
    return 'Poznajemy Twoją normę: noce $nights z $total';
  }

  @override
  String wlStrainPoints(int points) {
    String _temp0 = intl.Intl.pluralLogic(
      points,
      locale: localeName,
      other: '$points punktów obciążenia',
      many: '$points punktów obciążenia',
      few: '$points punkty obciążenia',
      one: '1 punkt obciążenia',
    );
    return '$_temp0';
  }

  @override
  String wlStrainSub(int points) {
    String _temp0 = intl.Intl.pluralLogic(
      points,
      locale: localeName,
      other: '$points punktów',
      many: '$points punktów',
      few: '$points punkty',
      one: '1 punkt',
    );
    return '$_temp0';
  }

  @override
  String get wlNothingYet => 'Dzisiaj jeszcze nic';

  @override
  String get wlRestDay => 'Dzień wolny';

  @override
  String get wlAddTitle => 'Dodaj Sen i Gotowość';

  @override
  String get wlAddBody =>
      'Wynik Gotowości i Snu każdego ranka oraz propozycja lżejszego treningu w słabszy dzień.';

  @override
  String wlConnect(String store) {
    return 'Połącz $store';
  }

  @override
  String get wlConnectNote =>
      'Tylko odczyt. Trafia na Twoje konto tylko wtedy, gdy to włączysz.';

  @override
  String get wlNewTitle => 'Nowość: Sen i Gotowość';

  @override
  String wlNewBody(String store) {
    return 'Twoje treningi już się synchronizują z $store. Zezwól na dane o śnie i sercu, a Sore Today oceni Twoją noc i poranek.';
  }

  @override
  String get wlStatusCalibrating => 'Kalibracja';

  @override
  String get wlStatusBelow => 'Poniżej normy';

  @override
  String get wlStatusSteady => 'Stabilnie';

  @override
  String get wlStatusBuilding => 'Budowanie';

  @override
  String get wlStatusPushing => 'Mocno';

  @override
  String get wlStatusOverreaching => 'Przeciążenie';

  @override
  String get wlLineCalibrating =>
      'Poznajemy Twój zwykły tydzień: potrzeba 4 tygodni i 8 dni treningowych.';

  @override
  String get wlLineBelow => 'Mniej niż w zwykłym tygodniu.';

  @override
  String get wlLineSteady => 'Utrzymujesz poziom.';

  @override
  String get wlLineBuilding =>
      'Trochę więcej niż zwykle: stąd bierze się postęp.';

  @override
  String get wlLinePushing => 'Duży tydzień; pilnuj snu i Gotowości.';

  @override
  String get wlLineOverreaching => 'Znacznie powyżej zwykłego tygodnia.';

  @override
  String wlLoadWeek(int points, String ratio) {
    String _temp0 = intl.Intl.pluralLogic(
      points,
      locale: localeName,
      other: '$points punktów w 7 dni · ×$ratio zwykłego tygodnia',
      many: '$points punktów w 7 dni · ×$ratio zwykłego tygodnia',
      few: '$points punkty w 7 dni · ×$ratio zwykłego tygodnia',
      one: '1 punkt w 7 dni · ×$ratio zwykłego tygodnia',
    );
    return '$_temp0';
  }

  @override
  String wlLoadWeekPlain(int points) {
    String _temp0 = intl.Intl.pluralLogic(
      points,
      locale: localeName,
      other: '$points punktów w 7 dni',
      many: '$points punktów w 7 dni',
      few: '$points punkty w 7 dni',
      one: '1 punkt w 7 dni',
    );
    return '$_temp0';
  }

  @override
  String wlUsualMark(int points) {
    return 'zwykle $points';
  }

  @override
  String wlLiftingPoints(int points) {
    return 'Ciężary $points';
  }

  @override
  String wlCardioPoints(int points) {
    return 'Cardio $points';
  }

  @override
  String wlLastNight(String from, String to) {
    return 'Ostatnia noc $from – $to';
  }

  @override
  String get wlHrv => 'HRV';

  @override
  String get wlNightHr => 'Tętno nocne';

  @override
  String get wlBreathing => 'Oddech';

  @override
  String get wlSpo2 => 'SpO₂';

  @override
  String get wlTemperature => 'Temperatura';

  @override
  String get wlTimeAsleep => 'Czas snu';

  @override
  String get wlBodyWeight => 'Masa ciała';

  @override
  String get wlVo2max => 'VO₂ max';

  @override
  String get wlSteps => 'Kroki';

  @override
  String get wlActiveEnergy => 'Aktywna energia';

  @override
  String get wlTyped => 'wpisane';

  @override
  String get wlStrainLoadTitle => 'Wysiłek dnia i obciążenie';

  @override
  String wlScaleLine(int points, int reads) {
    return 'Twój zwykły dzień treningowy to $points pkt, więc podobny dzień daje wynik $reads.';
  }

  @override
  String get wlScaleDefault =>
      'Dopóki nie zbierze się 6 dni treningowych w 6 tygodni, Wysiłek dnia używa skali 75: dzień z 75 punktami daje wynik 63.';

  @override
  String get wlStrainInfo =>
      'Wysiłek dnia to dzisiejszy trening w punktach obciążenia: 3 za każdą serię roboczą, 1,5 za lekką, a za każdą minutę cardio według strefy tętna. Skala zależy od Twojego zwykłego dnia treningowego, więc u większości ćwiczących podobny dzień daje około 60.';

  @override
  String get wlLoadInfo =>
      'Obciążenie treningowe to punkty z ostatnich 7 dni wobec Twojego zwykłego tygodnia, czyli ostatnich 6 tygodni ÷ 6. Opisuje tydzień; niczego nie przewiduje.';

  @override
  String get wlSessions => 'Dzisiaj';

  @override
  String wlHardSets(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ciężkich serii × 3',
      many: '$count ciężkich serii × 3',
      few: '$count ciężkie serie × 3',
      one: '1 ciężka seria × 3',
    );
    return '$_temp0';
  }

  @override
  String wlEasySets(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count lekkich serii × 1,5',
      many: '$count lekkich serii × 1,5',
      few: '$count lekkie serie × 1,5',
      one: '1 lekka seria × 1,5',
    );
    return '$_temp0';
  }

  @override
  String wlZoneMinutes(int minutes, int zone, String weight) {
    return '$minutes min w strefie $zone × $weight';
  }

  @override
  String wlCardioMinutes(int minutes, String weight) {
    return '$minutes min × $weight';
  }

  @override
  String get wlLoadPoints => 'Punkty obciążenia';

  @override
  String wlTotalPoints(int points) {
    return '= $points';
  }

  @override
  String get wlNoTraining => 'Bez treningu w tym dniu.';

  @override
  String wlLoadAgainst(int points, int usual) {
    String _temp0 = intl.Intl.pluralLogic(
      points,
      locale: localeName,
      other:
          '$points punktów w ostatnich 7 dniach wobec $usual w zwykłym tygodniu.',
      many:
          '$points punktów w ostatnich 7 dniach wobec $usual w zwykłym tygodniu.',
      few:
          '$points punkty w ostatnich 7 dniach wobec $usual w zwykłym tygodniu.',
      one: '1 punkt w ostatnich 7 dniach wobec $usual w zwykłym tygodniu.',
    );
    return '$_temp0';
  }

  @override
  String get wlSixWeeks => '6 tygodni';

  @override
  String get wlBlocks => 'Bloki 7-dniowe';

  @override
  String get wlUsualWeek => 'Zwykły tydzień';

  @override
  String get wlLifting => 'Ciężary';

  @override
  String get wlCardio => 'Cardio';

  @override
  String get wlSetsPerMuscle => 'Serie na mięsień';

  @override
  String get wlInProgress => 'w Postępach';

  @override
  String get wlWorkout => 'Trening';

  @override
  String get wlSorenessOverline => 'ZAKWASY';

  @override
  String wlRecovering(String muscles) {
    return 'W regeneracji: $muscles';
  }

  @override
  String wlFromWorkouts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Z ostatnich $count treningów',
      many: 'Z ostatnich $count treningów',
      few: 'Z ostatnich $count treningów',
      one: 'Z ostatniego treningu',
    );
    return '$_temp0';
  }

  @override
  String get wlExportNote =>
      'Plik zawiera Twoje dane zdrowotne: sen, serce, check-iny i Gotowość.';

  @override
  String get wlInfo => 'Co to jest?';

  @override
  String get ciOverline => 'CHECK-IN';

  @override
  String get ciPastOverline => 'BRAK CHECK-INU Z TEGO DNIA';

  @override
  String get ciThreeQuestions => 'Trzy pytania';

  @override
  String get ciQuestion => 'Jak się czujesz dziś rano?';

  @override
  String ciPastQuestion(String weekday) {
    return 'Jak było rano? ($weekday)';
  }

  @override
  String get ciBody => 'Zakwasy, wypoczęcie i stres.';

  @override
  String get ciBodyNight => 'Zakwasy, wypoczęcie i stres oraz pora snu.';

  @override
  String get ciCheckIn => 'Zrób check-in';

  @override
  String get ciNotToday => 'Nie dziś';

  @override
  String get ciAdd => 'Dodaj check-in';

  @override
  String get ciLeaveEmpty => 'Zostaw puste';

  @override
  String get ciSheetTitle => 'Poranny check-in';

  @override
  String get ciTodayTitle => 'Dzisiejszy check-in';

  @override
  String ciAnsweredAt(String time) {
    return 'odpowiedź o $time';
  }

  @override
  String get ciChangeAnyTime => 'Możesz to zmienić dziś w każdej chwili.';

  @override
  String get ciLastNight => 'Ostatnia noc';

  @override
  String get ciClear => 'Wyczyść';

  @override
  String get ciBedtime => 'Pora snu';

  @override
  String get ciWakeTime => 'Pobudka';

  @override
  String get ciSetTime => 'Ustaw';

  @override
  String get ciNightHint =>
      'Brak nocy z zegarka: dodaj porę snu albo zostaw puste.';

  @override
  String ciInBed(String time) {
    return '$time w łóżku';
  }

  @override
  String get ciSleepQuality => 'Jakość snu';

  @override
  String get ciQualityLow => '1 słaba';

  @override
  String get ciQualityHigh => '5 świetna';

  @override
  String get ciSoreness => 'Zakwasy';

  @override
  String get ciSorenessLow => '1 brak';

  @override
  String get ciSorenessHigh => '5 bardzo mocne';

  @override
  String get ciRested => 'Wypoczęcie';

  @override
  String get ciRestedQuestion => 'Na ile czujesz się na siłach?';

  @override
  String get ciRestedLow => '1 brak sił';

  @override
  String get ciRestedHigh => '5 pełnia sił';

  @override
  String get ciStress => 'Stres';

  @override
  String get ciStressLow => '1 spokój';

  @override
  String get ciStressHigh => '5 bardzo duży';

  @override
  String get ciHeart => 'Tętno spoczynkowe lub HRV';

  @override
  String get ciOptional => 'opcjonalnie';

  @override
  String get ciRestingHr => 'Tętno spoczynkowe';

  @override
  String get ciBpm => 'ud./min';

  @override
  String get ciHrv => 'HRV';

  @override
  String get ciMs => 'ms';

  @override
  String ciRange(int low, int high) {
    return 'od $low do $high';
  }

  @override
  String get ciSave => 'Zapisz';

  @override
  String get ciConfirmTitle => 'Czy to się zgadza?';

  @override
  String ciConfirmShort(String from, String to, String length) {
    return 'Od $from do $to to $length snu. Mniej niż godzina zdarza się rzadko: sprawdź pobudkę.';
  }

  @override
  String ciConfirmLong(String from, String to, String length) {
    return 'Od $from do $to to $length snu. Ponad 14 godzin zdarza się rzadko: sprawdź porę snu.';
  }

  @override
  String get ciChange => 'Zmień';

  @override
  String get ciConfirmSave => 'Tak, zapisz';

  @override
  String get ciAnswersTitle => 'Dzisiejszy poranny check-in';

  @override
  String get ciPastAnswersTitle => 'Check-in z tamtego ranka';

  @override
  String ciOfFive(int value) {
    return '$value z 5';
  }

  @override
  String get ciOfFiveSuffix => ' z 5';

  @override
  String ciNightLine(String from, String to, String length) {
    return 'Zapisana noc $from – $to, $length w łóżku';
  }

  @override
  String ciQualityLine(String answer) {
    return 'jakość $answer';
  }

  @override
  String ciTypedHr(int bpm) {
    return 'Tętno spoczynkowe $bpm ud./min';
  }

  @override
  String ciTypedHrv(int ms) {
    return 'HRV $ms ms';
  }

  @override
  String ciYouSaid(String answer) {
    return 'Twoja odpowiedź dziś rano: $answer';
  }

  @override
  String get wlDailyCheckIn => 'Codzienny check-in';

  @override
  String get wlDailyCheckInHint =>
      'Zakwasy, wypoczęcie, stres: trzy dotknięcia każdego ranka';

  @override
  String get wlCheckInShown => 'Check-in';

  @override
  String get wlCheckInShownHint => 'Dzisiejsze poranne odpowiedzi';

  @override
  String wlSetUpBody(String store) {
    return 'Włącz krok po kroku: co zyskasz, połączenie z $store, poranny check-in.';
  }

  @override
  String get wlSetUp => 'Ustaw Wellness';

  @override
  String get wlSetUpNote =>
      'Zebrane wcześniej dane zostają, dopóki ich nie usuniesz.';

  @override
  String wlDaysCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dni',
      many: '$count dni',
      few: '$count dni',
      one: '1 dzień',
    );
    return '$_temp0';
  }

  @override
  String wlCheckInsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count check-inów',
      many: '$count check-inów',
      few: '$count check-iny',
      one: '1 check-in',
    );
    return '$_temp0';
  }

  @override
  String wlStoredBoth(String days, String checkIns) {
    return 'Zapisane: $days i $checkIns';
  }

  @override
  String wlStoredOne(String what) {
    return 'Zapisane: $what';
  }

  @override
  String get wgWhatTitle => 'Trenuj zgodnie z regeneracją';

  @override
  String get wgWhatBody =>
      'Sore Today sprawdza Twoją noc i trening i co rano mówi, jak mocno możesz działać.';

  @override
  String get wgWhatToday => 'Gotowość i zakwasy na ekranie Dzisiaj';

  @override
  String get wgWhatTodayHint => 'Każdego ranka, zanim zaczniesz trening';

  @override
  String get wgWhatLighter =>
      'W słabszy dzień ekran Dzisiaj proponuje te same ciężary, lżejszy trening lub spokojniejsze cardio';

  @override
  String get wgWhatLighterHint => 'Decydujesz Ty i dotyczy to tylko tego dnia';

  @override
  String get wgWhatTab => 'Zakładka Wellness';

  @override
  String get wgWhatTabHint => 'Sen, wysiłek dnia, energia i Twoje trendy';

  @override
  String get wgTurnOn => 'Włącz Wellness';

  @override
  String get wgNotNow => 'Nie teraz';

  @override
  String get wgConnectBody =>
      'Twój zegarek lub pierścień już rejestruje sen. Sore Today odczytuje te dane, żeby ocenić noc i poranek.';

  @override
  String get wgReadSleep => 'Sen';

  @override
  String get wgReadSleepHint => 'Fazy, czas snu, pora snu';

  @override
  String get wgReadHeart => 'Zmienność rytmu serca i tętno nocne';

  @override
  String get wgReadHeartHint => 'Wobec Twojej własnej normy';

  @override
  String get wgReadBody => 'Oddech, SpO₂ i temperatura';

  @override
  String get wgReadBodyHint => 'Tylko jako ostrzeżenie, nigdy na plus';

  @override
  String get wgWrites => 'Zapisuje Twoje treningi i masę ciała';

  @override
  String get wgWritesHint => 'Tak jak obecna synchronizacja';

  @override
  String wgConnectNote(String store) {
    return 'Tylko odczyt. Dane zostają na tym telefonie, chyba że pozwolisz kontu je synchronizować. Teraz zapyta $store.';
  }

  @override
  String get wgCheckInTitle => 'Rób check-in każdego ranka';

  @override
  String get wgCheckInBody =>
      'Zakwasy, wypoczęcie, stres: trzy krótkie pytania. Tego zegarek nie wyczuje.';

  @override
  String get wgCheckInNote => 'Bez zegarka? Check-in zapyta też o porę snu.';

  @override
  String get wgTurnOnCheckIn => 'Włącz';

  @override
  String get wgDoneTitle => 'Wellness jest włączone';

  @override
  String get wgDoneBody =>
      'Wysiłek dnia i obciążenie treningowe liczą się od teraz z dziennika; noce i check-iny są zapisywane od dziś.';

  @override
  String get wgConnected => 'Połączono';

  @override
  String get wgNotConnected => 'Nie połączono';

  @override
  String get wgMorningCheckIn => 'Poranny check-in';

  @override
  String get wgSorenessOnToday => 'Zakwasy na ekranie Dzisiaj';

  @override
  String get wgTabAdded => 'Dodano do paska zakładek';

  @override
  String get wgWhere => 'Wszystko zmienisz w Profil → Wellness.';

  @override
  String get wgNewOverline => 'NOWOŚĆ';

  @override
  String get wgNewTitle => 'Nowość: Wellness';

  @override
  String get wgNewBody =>
      'Każdego ranka zobaczysz tu obolałe mięśnie, zrobisz codzienny check-in, a w zakładce Wellness znajdziesz wysiłek dnia i obciążenie treningowe.';

  @override
  String get wgSetItUp => 'Ustaw';

  @override
  String get wgNewNote => 'Około minuty. Później: Profil → Wellness.';

  @override
  String get slGreat => 'Świetnie';

  @override
  String get slGood => 'Dobrze';

  @override
  String get slFair => 'Przeciętnie';

  @override
  String get slPoor => 'Słabo';

  @override
  String get slTimeAsleep => 'Czas snu';

  @override
  String get slEfficiency => 'Efektywność';

  @override
  String get slContinuity => 'Ciągłość';

  @override
  String get slDeepSleep => 'Sen głęboki';

  @override
  String get slRemSleep => 'Sen REM';

  @override
  String get slDip => 'Spadek tętna';

  @override
  String get slBedtimeConsistency => 'Stała pora snu';

  @override
  String slWeight(String weight) {
    return '× $weight%';
  }

  @override
  String get slDeep => 'Głęboki';

  @override
  String get slRem => 'REM';

  @override
  String get slLight => 'Lekki';

  @override
  String get slAwake => 'Wybudzenia';

  @override
  String get slLoggedByYou => 'Zapisane przez Ciebie';

  @override
  String slAsleepNeeded(String needed) {
    return 'snu · potrzeba $needed';
  }

  @override
  String slInBedNeeded(String needed) {
    return 'w łóżku · potrzeba $needed';
  }

  @override
  String slTonight(String time) {
    return 'Dziś w nocy: $time';
  }

  @override
  String slDebt(String time) {
    return 'Dług $time';
  }

  @override
  String slOfNeeded(String asleep, String needed) {
    return '$asleep z potrzebnych $needed';
  }

  @override
  String slInBedOfNeeded(String inBed, String needed) {
    return '$inBed w łóżku z potrzebnych $needed';
  }

  @override
  String slEfficiencyValue(int percent) {
    return '$percent% czasu w łóżku';
  }

  @override
  String slAwakenings(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count wybudzeń',
      many: '$count wybudzeń',
      few: '$count wybudzenia',
      one: '1 wybudzenie',
      zero: 'Bez wybudzeń',
    );
    return '$_temp0';
  }

  @override
  String slOf(String value, String target) {
    return '$value z $target';
  }

  @override
  String slDipValue(int percent, int day, int night) {
    return '$percent%: $day ud./min w dzień, $night w nocy';
  }

  @override
  String slAsleepAt(String time) {
    return 'Sen od $time';
  }

  @override
  String slInBedAt(String time) {
    return 'W łóżku od $time';
  }

  @override
  String slNoUsualBedtime(String at) {
    return '$at. Zwykła pora snu wymaga 3 nocy w tygodniu';
  }

  @override
  String slAtUsual(String at, String usual) {
    return '$at, zwykle $usual';
  }

  @override
  String slAfterUsual(String at, int minutes, String usual) {
    return '$at, $minutes min później niż zwykle ($usual)';
  }

  @override
  String slBeforeUsual(String at, int minutes, String usual) {
    return '$at, $minutes min wcześniej niż zwykle ($usual)';
  }

  @override
  String get slMissingStages =>
      'Dla tej nocy nie ma faz snu, więc sen głęboki i REM są pominięte.';

  @override
  String get slMissingDip =>
      'Bez tętna z poprzedniego dnia spadek tętna jest pominięty.';

  @override
  String get slMissingBedtime =>
      'Stałą porę snu liczymy, gdy są dane z 3 z ostatnich 7 nocy.';

  @override
  String get slMissingRest => 'Pozostałe części liczą się mocniej.';

  @override
  String get slQuality => 'Jakość';

  @override
  String slYouSaid(int quality) {
    return 'Twoja ocena: $quality z 5';
  }

  @override
  String get slBedtime => 'Pora snu';

  @override
  String get slToday => 'Dzisiaj';

  @override
  String slBankShort(String time) {
    return 'brakuje $time z ostatnich 7 nocy';
  }

  @override
  String slBankAhead(String time) {
    return '$time na plusie z ostatnich 7 nocy';
  }

  @override
  String get slBankEven => 'Na zero z ostatnich 7 nocy';

  @override
  String get slBankCaption =>
      'Minuty wobec Twojego celu, najnowsze po prawej. Ostatnie noce liczą się najbardziej; dług odsypia się przez kilka nocy.';

  @override
  String slPlus(String time) {
    return '+ $time';
  }

  @override
  String get slYourGoal => 'Twój cel';

  @override
  String get slForTraining => 'Za trening tego dnia';

  @override
  String slPoints(int points) {
    String _temp0 = intl.Intl.pluralLogic(
      points,
      locale: localeName,
      other: '$points punktów',
      many: '$points punktów',
      few: '$points punkty',
      one: '1 punkt',
    );
    return '$_temp0';
  }

  @override
  String get slPayingBack => 'Spłata długu';

  @override
  String slQuarterOf(String time) {
    return 'jedna czwarta z $time';
  }

  @override
  String get slChangeGoal => 'Zmień cel snu';

  @override
  String get slLast14 => 'Ostatnie 14 nocy';

  @override
  String slGoal(String goal) {
    return 'cel $goal';
  }

  @override
  String get slBank => 'Bank snu';

  @override
  String get slNeededTonight => 'Potrzebny sen tej nocy';

  @override
  String get slNeededAfter => 'Potrzebny sen następnej nocy';

  @override
  String get slStages => 'Fazy';

  @override
  String get slContributors => 'Składniki';

  @override
  String get slLastNight => 'Ostatnia noc';

  @override
  String get slInfo =>
      'Sen ocenia Twój główny sen w skali do 100 wobec tego, ile snu potrzebujesz: czas snu, efektywność, wybudzenia, sen głęboki i REM, spadek tętna oraz to, jak blisko zwykłej pory się kładziesz. Noc zapisana w check-inie jest oceniana na podstawie długości, Twojej oceny jakości i pory snu.';

  @override
  String get slAsleep => 'snu';

  @override
  String get slInBed => 'w łóżku';

  @override
  String slQualityOf(int quality) {
    return '$quality z 5';
  }

  @override
  String get slQualityLabel => 'jakość';

  @override
  String get slChangeNight => 'Zmień porę snu lub pobudkę';

  @override
  String get slLoggedNote =>
      'Bez zegarka lub pierścienia nie ma faz, efektywności ani spadku tętna. Noc z zegarka zawsze zastępuje zapisaną ręcznie.';

  @override
  String get slLoggedCaption =>
      'Zapisana noc liczy się do potrzebnego snu i banku snu tak samo jak zmierzona.';

  @override
  String get slNeedsWatchOrCheckIn => 'Wymaga zegarka lub check-inu';

  @override
  String get rdOverline => 'GOTOWOŚĆ';

  @override
  String get rdHigh => 'Wysoka';

  @override
  String get rdModerate => 'Średnia';

  @override
  String get rdLow => 'Niska';

  @override
  String get rdFromWatch => 'Z zegarka';

  @override
  String get rdFromCheckIn => 'Z check-inu';

  @override
  String get rdFromBoth => 'Z zegarka i check-inu';

  @override
  String get rdLearningNormal => 'Poznajemy Twoją normę';

  @override
  String rdChipHrv(int value) {
    return 'HRV $value';
  }

  @override
  String rdChipNightHr(int value) {
    return 'Tętno nocne $value';
  }

  @override
  String rdChipSleep(int score) {
    return 'Sen $score';
  }

  @override
  String get rdAddFeel => 'Dodaj samopoczucie';

  @override
  String get rdAddFeelBody => 'Trzy dotknięcia; Gotowość je uwzględni.';

  @override
  String get rdLineBodySignals =>
      'Kilka sygnałów jest poza Twoją normą. Lekki dzień może pomóc.';

  @override
  String rdLineLowHard(String name) {
    return 'Gotowość jest niska, a $name to ciężka sesja.';
  }

  @override
  String get rdLineLow =>
      'Gotowość jest dziś niska. Lekki dzień może Ci posłużyć.';

  @override
  String get rdLineOverreaching =>
      'Bardzo duży tydzień treningowy: znacznie powyżej normy.';

  @override
  String rdLineSleepDebt(String time) {
    return 'W tym tygodniu brakuje Ci $time snu.';
  }

  @override
  String get rdLineBouncedBack => 'Znów Wysoka po dwóch słabszych dniach.';

  @override
  String get rdLineModerateHold =>
      'Gotowość jest trochę niska. Dziś dobrze zostać przy tych samych ciężarach.';

  @override
  String rdLineModerate(String name) {
    return 'Gotowość jest średnia. $name zgodnie z planem.';
  }

  @override
  String get rdLineModerateCardio =>
      'Gotowość jest średnia. Cardio zgodnie z planem.';

  @override
  String get rdLineModerateFree => 'Gotowość jest średnia. Zwykły dzień.';

  @override
  String rdLineHigh(String name) {
    return 'Gotowość jest wysoka. Dobry dzień na: $name.';
  }

  @override
  String get rdLineHighFree => 'Gotowość jest wysoka. Miłego dnia.';

  @override
  String get rdLighterTitle => 'Dziś lżej?';

  @override
  String get rdRestTitle => 'Dziś spokojniej?';

  @override
  String get rdLighterBody =>
      'O jedną serię mniej w ćwiczeniach z trzema i więcej, o jedno powtórzenie w zapasie więcej tam, gdzie plan ma RIR, bez dokładania ciężaru i ze spokojniejszym cardio. Tylko dziś.';

  @override
  String get rdRestBody =>
      'Odpocznij dziś albo zostaw sesję i zrób ją lżej. Twój plan się nie zmienia.';

  @override
  String get rdGoLighter => 'Zrób lżej';

  @override
  String get rdMoveIt => 'Przenieś';

  @override
  String get rdAsPlanned => 'Trenuj według planu';

  @override
  String get rdRestToday => 'Odpocznij dziś';

  @override
  String rdChoseLighter(String name) {
    return '$name: dziś lżej.';
  }

  @override
  String get rdChoseMoved => 'Przeniesiono na jutro.';

  @override
  String get rdChoseRestOnly => 'Dziś odpoczynek.';

  @override
  String rdChoseRest(String name) {
    return 'Dziś odpoczynek. $name zostaje w planie.';
  }

  @override
  String rdLighterNotice(String name) {
    return '$name: na dziś lżej';
  }

  @override
  String rdMovedNotice(String name) {
    return '$name: przeniesiono na jutro';
  }

  @override
  String get rdRestNotice => 'Zapisano dzień wolny';

  @override
  String get rdCantMove => 'Tego dnia nie da się przenieść na jutro';

  @override
  String get rdHoldTitle => 'Zostać dziś przy tych samych ciężarach?';

  @override
  String get rdHoldBody =>
      'Te same ciężary co ostatnio w każdym ćwiczeniu. Serie, powtórzenia i cardio według planu. Tylko dziś.';

  @override
  String get rdKeepWeights => 'Zachowaj ciężary';

  @override
  String get rdCardioTitle => 'Dziś spokojniejsze cardio?';

  @override
  String rdCardioBody(String name) {
    return '$name w spokojnym tempie (strefa 2) i o około jedną czwartą krócej. Tylko dziś.';
  }

  @override
  String get rdMakeEasier => 'Zrób spokojniej';

  @override
  String get rdAsPlannedShort => 'Według planu';

  @override
  String get rdNoteLearning => 'Wciąż poznajemy Twoją normę.';

  @override
  String get rdNoteCheckIn => 'Z Twojego check-inu.';

  @override
  String rdHeldNotice(String name) {
    return '$name: na dziś te same ciężary';
  }

  @override
  String get rdCardioNotice => 'Na dziś spokojniejsze cardio';

  @override
  String rdChoseHold(String name) {
    return '$name: ciężary jak ostatnio, tylko dziś.';
  }

  @override
  String rdChoseCardio(String name) {
    return '$name: dziś spokojniej.';
  }

  @override
  String get rdHeldChip => 'Te same ciężary';

  @override
  String get rdEasierChip => 'Dziś spokojniej';

  @override
  String get wlGroupTraining => 'Trening';

  @override
  String get rdApplies => 'Wprowadzaj zmiany';

  @override
  String get rdAppliesAsk => 'Pytaj codziennie';

  @override
  String get rdAppliesAuto => 'Automatycznie';

  @override
  String get rdAppliesAutoHint => 'Gdy poznamy Twoją normę';

  @override
  String get rdAppliesSheetBody =>
      'Gdy Gotowość proponuje te same ciężary lub lżejszą sesję.';

  @override
  String get rdAppliesAskBody =>
      'Ekran Dzisiaj pyta raz; decydujesz Ty. Dotyczy tylko tego dnia.';

  @override
  String get rdAppliesAutoBody =>
      'Wprowadzane przy starcie pierwszego treningu dnia, z opcją Cofnij. Dopiero gdy poznamy Twoją normę (21 nocy); do tego czasu ekran Dzisiaj pyta.';

  @override
  String rdWorkoutHold(int score) {
    return 'Gotowość $score · dziś te same ciężary co ostatnio.';
  }

  @override
  String rdWorkoutLighter(int score) {
    return 'Gotowość $score · dziś lżej: o jedną serię mniej, bez dokładania ciężaru.';
  }

  @override
  String get rdWorkoutHoldPlain => 'Dziś te same ciężary co ostatnio.';

  @override
  String get rdWorkoutLighterPlain =>
      'Dziś lżej: o jedną serię mniej, bez dokładania ciężaru.';

  @override
  String rdWorkoutEasier(int score) {
    return 'Gotowość $score · dziś spokojniejsze cardio: strefa 2, o około jedną czwartą krócej.';
  }

  @override
  String get rdWorkoutEasierPlain =>
      'Dziś spokojniejsze cardio: strefa 2, o około jedną czwartą krócej.';

  @override
  String rdEasedIntervals(int rounds, String work, String main, int zone) {
    return 'Dziś spokojniejsze cardio: zamiast interwałów $rounds × $work równe $main w strefie $zone.';
  }

  @override
  String rdEasedShorter(int zone, String after, String before) {
    return 'Dziś spokojniejsze cardio: strefa $zone, $after zamiast $before.';
  }

  @override
  String rdEasedWhy(int score, String change) {
    return 'Gotowość $score · $change';
  }

  @override
  String rdEasedTitle(int zone) {
    return 'Równo · strefa $zone';
  }

  @override
  String get rdKeepOriginal => 'Zostaw oryginał';

  @override
  String rdAutoHeldNotice(String name, int score) {
    return '$name: Gotowość $score, te same ciężary';
  }

  @override
  String rdAutoLighterNotice(String name, int score) {
    return '$name: Gotowość $score, zrobiono lżej';
  }

  @override
  String rdAutoEasierNotice(String name, int score) {
    return '$name: Gotowość $score, zrobiono spokojniej';
  }

  @override
  String get rdLighterChip => 'Dziś lżej';

  @override
  String rdSubtitle(String date, String from, String to) {
    return '$date · ostatnia noc $from – $to';
  }

  @override
  String get rdWentIntoIt => 'Co się na to składa';

  @override
  String get rdPartHrv => 'Zmienność rytmu serca';

  @override
  String get rdPartNightHr => 'Tętno nocne';

  @override
  String get rdPartSleep => 'Sen';

  @override
  String get rdPartBody => 'Ciało';

  @override
  String rdWeight(int percent) {
    return '× $percent%';
  }

  @override
  String get rdPts => 'pkt';

  @override
  String rdAdds(String points) {
    return 'dodaje $points';
  }

  @override
  String rdHrvValue(int ms, String kind, int low, int high) {
    return '$ms ms $kind · norma $low–$high ms';
  }

  @override
  String rdHrValue(int bpm, int low, int high) {
    return '$bpm ud./min · norma $low–$high ud./min';
  }

  @override
  String get rdTyped => 'wpisane';

  @override
  String rdSleepValue(int score, String band) {
    return 'Wynik snu $score · $band';
  }

  @override
  String rdBodyValue(int rested, int soreness, int stress) {
    return 'Check-in: wypoczęcie $rested, zakwasy $soreness, stres $stress';
  }

  @override
  String get rdChange => 'Zmień';

  @override
  String get rdLeftOut => 'pominięte';

  @override
  String get rdNoHrvShared => 'Twoje urządzenie nie udostępnia HRV';

  @override
  String get rdNoHeart => 'Brak danych o sercu z ostatniej nocy';

  @override
  String get rdCheckInOff => 'Codzienny check-in jest wyłączony';

  @override
  String get rdNoCheckIn => 'Brak check-inu z tego dnia';

  @override
  String get rdNoSleepScore => 'Brak wyniku snu z ostatniej nocy';

  @override
  String rdTotalPlain(String exact) {
    return '$exact, bez ostrzeżeń';
  }

  @override
  String rdTotalMinus(String exact, String off) {
    return '$exact – $off';
  }

  @override
  String rdPenaltyLine(String points, int strain) {
    return '$points mniej za wczorajszy Wysiłek dnia $strain, bo brakuje danych o sercu.';
  }

  @override
  String get rdWarnings => 'Ostrzeżenia';

  @override
  String rdWarningsOff(String points) {
    return '–$points pkt';
  }

  @override
  String get rdNoneLastNight => 'Ostatniej nocy brak';

  @override
  String get rdNoneBody =>
      'Oddech, temperatura i SpO₂ były w Twojej normie. Ostrzeżenia tylko odejmują punkty.';

  @override
  String rdBreathing(String value) {
    return 'Oddech $value/min';
  }

  @override
  String rdTemperatureAbove(String value) {
    return 'Temperatura $value °C powyżej Twojej średniej';
  }

  @override
  String rdSpo2(String value) {
    return 'SpO₂ $value%';
  }

  @override
  String rdNormalRange(String low, String high) {
    return 'norma $low–$high';
  }

  @override
  String get rdNoHrvNote =>
      'Na podstawie tętna i snu. Twoje urządzenie nie udostępnia HRV.';

  @override
  String get rdLast30 => 'Ostatnie 30 dni';

  @override
  String rdAverage(int score) {
    return 'średnia $score';
  }

  @override
  String get rdLegendHigh => 'Wysoka 67+';

  @override
  String get rdLegendModerate => 'Średnia 34–66';

  @override
  String get rdLegendLow => 'Niska poniżej 34';

  @override
  String get rdNoScore =>
      'Brak Gotowości z tego dnia. Potrzebne są dane o sercu z kilku tygodni nocy albo poranny check-in.';

  @override
  String get rdInfo =>
      'Gotowość mówi, na ile Twoje ciało jest dziś rano zregenerowane wobec Twojej własnej normy, od 1 do 100: zmienność rytmu serca, tętno nocne, wynik ostatniego snu i check-in, każde ze swoją wagą. Oddech, temperatura i SpO₂ poza normą odejmują punkty; to nigdy nie jest porada medyczna.';

  @override
  String rdTodaysRange(int low, int high) {
    return 'Dzisiejszy zakres $low–$high';
  }

  @override
  String rdTodaysRangeUpTo(int high) {
    return 'Dzisiejszy zakres do $high';
  }

  @override
  String rdPlanInRange(int strain) {
    return 'Plan: ok. $strain · w zakresie';
  }

  @override
  String rdPlanAbove(int strain) {
    return 'Plan: ok. $strain · powyżej dzisiejszego zakresu';
  }

  @override
  String rdPlanUnder(int strain) {
    return 'Plan: ok. $strain · poniżej zakresu';
  }

  @override
  String rdPlanPlain(int strain) {
    return 'Dzisiejszy plan: ok. $strain';
  }

  @override
  String get rdLinePushingNotRecovering =>
      'Duży tydzień, a regeneracja idzie słabo.';

  @override
  String get rdLineOverreachingNotRecovering =>
      'Znacznie powyżej zwykłego tygodnia, a regeneracja idzie słabo.';

  @override
  String get rdOnToday => 'Gotowość';

  @override
  String get rdOnTodayHint => 'Albo karta check-inu, dopóki nie odpowiesz';

  @override
  String get rdAdjusts => 'Gotowość dostosowuje trening';

  @override
  String get rdAdjustsHint =>
      'W słabszy dzień proponuje te same ciężary lub lżejszą sesję';

  @override
  String get enEnergy => 'Energia';

  @override
  String get enNeeds => 'Wymaga Gotowości i pory pobudki';

  @override
  String get enCheckInAndStress => 'Check-in i stres';

  @override
  String get enCheckInAndStressHint =>
      'Dzisiejsze poranne odpowiedzi i linia stresu';

  @override
  String get enEstimate => 'Szacunek';

  @override
  String get enNow => 'teraz';

  @override
  String get enByTonight => 'do wieczora';

  @override
  String enCaption(int readiness, String bedtime) {
    return 'Start od Gotowości $readiness. Do wieczora: po zrobionym i zaplanowanym jeszcze treningu, o Twojej zwykłej porze snu, $bedtime.';
  }

  @override
  String enCaptionDone(int readiness, String bedtime) {
    return 'Start od Gotowości $readiness. Do wieczora: po dotychczasowej aktywności, o Twojej zwykłej porze snu, $bedtime.';
  }

  @override
  String enCaptionNoBedtime(int readiness) {
    return 'Start od Gotowości $readiness. Wartość do wieczora pojawi się, gdy 3 noce dadzą zwykłą porę snu.';
  }

  @override
  String get enInfoIntro =>
      'Szacunek tego, ile sił masz teraz w baku. Dzień zaczyna się od Twojej Gotowości, a potem wartość spada przez cztery rzeczy:';

  @override
  String get enInfoReadiness => 'Gotowość dziś rano';

  @override
  String get enInfoReadinessSub => 'początek';

  @override
  String get enInfoTraining => 'Dotychczasowy trening';

  @override
  String enInfoTrainingSub(int strain) {
    return 'Wysiłek dnia $strain × 0,45';
  }

  @override
  String get enInfoStress => 'Stres';

  @override
  String enInfoStressSub(int answer) {
    return 'odpowiedź $answer: punkty odejmują dopiero 3 i więcej';
  }

  @override
  String get enInfoStressNone => 'dziś bez check-inu: nic nie odjęto';

  @override
  String get enInfoAwake => 'Godziny na nogach';

  @override
  String enInfoAwakeSub(String hours) {
    return '$hours h: 2,5 za godzinę po pierwszych 8';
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
    return 'Do wieczora to ta sama suma o Twojej zwykłej porze snu, $bedtime, z Wysiłkiem dnia za to, co już zrobione i co jeszcze w planie: Wysiłek dnia $strain, czyli $value.';
  }

  @override
  String enInfoTonightDone(String bedtime, int strain, int value) {
    return 'Do wieczora to ta sama suma o Twojej zwykłej porze snu, $bedtime, z Wysiłkiem dnia za dotychczasową aktywność: Wysiłek dnia $strain, czyli $value.';
  }

  @override
  String get enInfoTonightNone =>
      'Do wieczora to ta sama suma o Twojej zwykłej porze snu. Potrzeba co najmniej 3 nocy z porą snu.';

  @override
  String get enInfoFoot => 'Szacunek, nie pomiar.';

  @override
  String get enGotIt => 'Jasne';

  @override
  String get enInfoLabel => 'O Energii';

  @override
  String get stTitle => 'Stres, 14 dni';

  @override
  String stAverage(String value) {
    return 'średnia $value · 1 spokój, 5 bardzo duży';
  }

  @override
  String get stToday => 'Dzisiaj';

  @override
  String stChartLabel(int count, String average) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Stres przez 14 dni: $count odpowiedzi, średnia $average',
      many: 'Stres przez 14 dni: $count odpowiedzi, średnia $average',
      few: 'Stres przez 14 dni: $count odpowiedzi, średnia $average',
      one: 'Stres przez 14 dni: 1 odpowiedź, średnia $average',
    );
    return '$_temp0';
  }

  @override
  String get enNeedsCheckIn => 'Wymaga check-inu';

  @override
  String get bmRestingHr => 'Tętno spoczynkowe';

  @override
  String get bmHrvTitle => 'Zmienność rytmu serca';

  @override
  String get bmBreathingTitle => 'Częstość oddechu';

  @override
  String get bmTyped => 'wpisane';

  @override
  String get bmLogged => 'zapisane';

  @override
  String get bmFromCheckIn => 'Wpisane w porannym check-inie';

  @override
  String bmSubHrv(String kind) {
    return '$kind, podczas snu';
  }

  @override
  String get bmSubResting => 'Tętno spoczynkowe z danych zdrowotnych';

  @override
  String get bmSubNight => 'Podczas snu';

  @override
  String get bmSubTemperatureDeviation =>
      'Podczas snu, wobec własnej normy urządzenia';

  @override
  String get bmSubAsleep => 'Główny sen każdej nocy';

  @override
  String get bmSubHealthStore => 'Z danych zdrowotnych';

  @override
  String get bmAboutTitle => 'O tej wartości';

  @override
  String get bmAboutHrv =>
      'HRV zmienia się z nocy na noc wraz ze snem, treningiem, podróżami i stresem; trend mówi więcej niż jedna noc. Apple Health zapisuje SDNN, a Android RMSSD, więc porównuj je tylko ze swoim.';

  @override
  String get bmAboutNightHr =>
      'Średnie tętno podczas snu albo tętno spoczynkowe, gdy noc go nie ma. Kilka uderzeń powyżej normy często oznacza ciężki dzień, późny posiłek lub krótką noc.';

  @override
  String get bmAboutBreathing =>
      'Oddechy na minutę podczas snu; u większości ludzi ta liczba jest stała. Noc wyraźnie powyżej normy mówi więcej niż sama liczba.';

  @override
  String get bmAboutSpo2 =>
      'Ile tlenu przenosi krew podczas snu, według pomiaru zegarka. Zmienia się niewiele z nocy na noc, więc porównuj z własną normą.';

  @override
  String get bmAboutTemperature =>
      'Temperatura podczas snu, według pomiaru zegarka. Małe zmiany wobec własnej normy mówią więcej niż sama liczba.';

  @override
  String get bmAboutAsleep =>
      'Czas głównego snu każdej nocy, z zegarka lub z nocy zapisanej przez Ciebie. Oznaczamy go tylko poniżej 90% snu potrzebnego tej nocy.';

  @override
  String get bmAboutVo2max =>
      'Szacunek Twojej wydolności tlenowej, który zegarek robi na podstawie spacerów, biegów i tętna. Zmienia się powoli, przez tygodnie cardio.';

  @override
  String get bmAboutSteps =>
      'Kroki z każdego dnia według danych zdrowotnych. Dni bardzo się różnią, więc średnia mówi więcej niż jeden dzień.';

  @override
  String get bmAboutActiveEnergy =>
      'Energia spalona w ruchu, bez spoczynkowej, według danych zdrowotnych. Dni bardzo się różnią, więc średnia mówi więcej niż jeden dzień.';

  @override
  String bmSevenDay(String value) {
    return '7 dni: $value';
  }

  @override
  String bmNeeded(String value) {
    return 'potrzeba $value';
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
      other: 'Jeszcze bez normy · $nights z 7 dni',
      many: 'Jeszcze bez normy · $nights z 7 dni',
      few: 'Jeszcze bez normy · $nights z 7 dni',
      one: 'Jeszcze bez normy · 1 z 7 dni',
    );
    return '$_temp0';
  }

  @override
  String bmSpanDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dni',
      many: '$count dni',
      few: '$count dni',
      one: '1 dzień',
    );
    return '$_temp0';
  }

  @override
  String bmSpanMonths(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count miesięcy',
      many: '$count miesięcy',
      few: '$count miesiące',
      one: '1 miesiąc',
    );
    return '$_temp0';
  }

  @override
  String get bmNoValues => 'Brak wartości w tym zakresie.';

  @override
  String get bmLatest => 'ostatnio';

  @override
  String get bmAverage => 'średnia';

  @override
  String get bmLowest => 'najniżej';

  @override
  String get bmHighest => 'najwyżej';

  @override
  String get bmDays => 'dni';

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
          '$count dni z wartością, średnia $average, najniżej $lowest, najwyżej $highest',
      many:
          '$count dni z wartością, średnia $average, najniżej $lowest, najwyżej $highest',
      few:
          '$count dni z wartością, średnia $average, najniżej $lowest, najwyżej $highest',
      one:
          '1 dzień z wartością, średnia $average, najniżej $lowest, najwyżej $highest',
    );
    return '$_temp0';
  }

  @override
  String get bmLegendWeek =>
      'Jeden słupek na tydzień: średnia z jego dni, tygodnie liczone wstecz od ostatniego';

  @override
  String get bmLegendNormal =>
      'Twoja norma z danego dnia: średnia ± 1 odch. std. z wcześniejszych 60 dni';

  @override
  String get bmLegendNeeded => 'Od 90% snu potrzebnego tej nocy';

  @override
  String get bmLegendWorse => 'Poza normą, po gorszej stronie';

  @override
  String bmSevenDayAverage(String value) {
    return 'średnia z 7 dni $value';
  }

  @override
  String get bmInRange => 'W Twojej normie';

  @override
  String get bmBelowNormal => 'Poniżej Twojej normy';

  @override
  String get bmAboveNormal => 'Powyżej Twojej normy';

  @override
  String get bmEnoughSleep => 'Wystarczająco snu';

  @override
  String get bmShortOfSleep => 'Za mało snu';

  @override
  String get baTitle => 'Wiek biologiczny';

  @override
  String get baEstimate => 'Szacunek';

  @override
  String get baSubtitle =>
      'Szacunek na podstawie snu, serca i nawyków treningowych';

  @override
  String get baYears => 'lat';

  @override
  String get baYr => 'l.';

  @override
  String baYourAge(int age) {
    return 'Twój wiek $age';
  }

  @override
  String baUnderAge(String gap, int age) {
    return '$gap l. mniej niż Twój wiek ($age)';
  }

  @override
  String baOverAge(String gap, int age) {
    return '$gap l. więcej niż Twój wiek ($age)';
  }

  @override
  String baSameAsAge(int age) {
    return 'tyle samo co Twój wiek ($age)';
  }

  @override
  String get baCardFoot =>
      'Na podstawie snu, serca i nawyków treningowych z ostatnich 30 dni.';

  @override
  String baTooLittle(int nights, int needed) {
    String _temp0 = intl.Intl.pluralLogic(
      nights,
      locale: localeName,
      other:
          'Za mało danych do szacunku: $nights z $needed dni z wartością snu.',
      many:
          'Za mało danych do szacunku: $nights z $needed dni z wartością snu.',
      few: 'Za mało danych do szacunku: $nights z $needed dni z wartością snu.',
      one: 'Za mało danych do szacunku: 1 z $needed dni z wartością snu.',
      zero: 'Za mało danych do szacunku: potrzeba $needed dni z wartością snu.',
    );
    return '$_temp0';
  }

  @override
  String get baNeedsBirthYear =>
      'Potrzebny jest rok urodzenia. Dodaj go tam, gdzie ustawiasz strefy tętna.';

  @override
  String get baNeedsBirthYearBody =>
      'Potrzebny jest rok urodzenia. Dodaj go w Profilu, w części Ciało.';

  @override
  String get baNeedsBirthYearShort => 'Wymaga roku urodzenia';

  @override
  String get baAddBirthYear => 'Dodaj rok urodzenia';

  @override
  String baHabitsRead(String gap) {
    return 'Wynik Twoich nawyków: $gap.';
  }

  @override
  String baBuiltFrom(String nights, String heart, String checkIns) {
    return 'Na podstawie ostatnich 30 dni: $nights, $heart, $checkIns; trening z ostatnich 14 dni.';
  }

  @override
  String baNights(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count nocy',
      many: '$count nocy',
      few: '$count noce',
      one: '1 noc',
    );
    return '$_temp0';
  }

  @override
  String baHeartDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dni danych o sercu',
      many: '$count dni danych o sercu',
      few: '$count dni danych o sercu',
      one: '1 dzień danych o sercu',
    );
    return '$_temp0';
  }

  @override
  String baCheckIns(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count check-inów',
      many: '$count check-inów',
      few: '$count check-iny',
      one: '1 check-in',
    );
    return '$_temp0';
  }

  @override
  String get baWhatMoves => 'Co na to wpływa';

  @override
  String get baWillUse => 'Co będzie używane';

  @override
  String get baLeftOut => 'pominięte';

  @override
  String get baActivity => 'Aktywność';

  @override
  String get baStrength => 'Trening siłowy';

  @override
  String get baStress => 'Stres';

  @override
  String baSleepInput(String hours) {
    return '$hours h na noc';
  }

  @override
  String baSleepInRange(String hours) {
    return '$hours h na noc, między 7 a 9';
  }

  @override
  String baHeartInput(String bpm) {
    return '$bpm ud./min, średnia z 30 dni';
  }

  @override
  String baHrvInput(String ms, String expected, int age) {
    return '$ms ms wobec oczekiwanych $expected w wieku $age';
  }

  @override
  String baActivityInput(String minutes) {
    return '$minutes min treningu tygodniowo';
  }

  @override
  String baStrengthInput(String days) {
    return 'Dni siłowe w tygodniu: $days';
  }

  @override
  String get baStrengthOne => '1 dzień siłowy w tygodniu';

  @override
  String get baStrengthNone => 'Brak dni siłowych w ostatnich 14 dniach';

  @override
  String baStressInput(String value) {
    return 'Średnia z check-inów $value';
  }

  @override
  String get baNeedsSleep => 'Wymaga 7 nocy z zegarka lub check-inu';

  @override
  String get baNeedsHeart =>
      'Wymaga zegarka albo tętna spoczynkowego wpisanego w check-inie';

  @override
  String get baNeedsHrv => 'Wymaga zegarka albo HRV wpisanego w check-inie';

  @override
  String get baNeedsStress => 'Wymaga check-inu';

  @override
  String get baNotEnough => 'Za mało danych do szacunku';

  @override
  String baNotEnoughBody(int needed, int have) {
    String _temp0 = intl.Intl.pluralLogic(
      have,
      locale: localeName,
      other:
          'Potrzeba co najmniej $needed dni z wartością snu. Na razie masz $have.',
      many:
          'Potrzeba co najmniej $needed dni z wartością snu. Na razie masz $have.',
      few:
          'Potrzeba co najmniej $needed dni z wartością snu. Na razie masz $have.',
      one: 'Potrzeba co najmniej $needed dni z wartością snu. Na razie masz 1.',
      zero:
          'Potrzeba co najmniej $needed dni z wartością snu. Nie masz żadnego: połącz dane zdrowotne albo zapisz noc w porannym check-inie.',
    );
    return '$_temp0';
  }

  @override
  String get baCheckInEachMorning => 'Rób check-in każdego ranka';

  @override
  String get baNotMedical =>
      'To nie jest wartość medyczna. Pokazuje, jak zmieniają się Twoje nawyki; nic nie mówi o Twoim zdrowiu.';

  @override
  String get baInfo =>
      'Twój wiek z kalendarza plus lub minus kilka lat za każdy nawyk: sen, tętno spoczynkowe, HRV dla Twojego wieku, minuty treningu, dni siłowe i stres z check-inów, w granicach 12 lat w obie strony. To szacunek z nawyków ostatnich tygodni, nie pomiar.';

  @override
  String get accountWhatSyncs => 'Co się synchronizuje';

  @override
  String get accountWhatSyncsBody =>
      'Po zalogowaniu: treningi z tętnem z cardio, rutyny, programy, plany, ćwiczenia, siłownie, notatki, ustawienia, rok urodzenia, masa ciała i pomiary.';

  @override
  String accountWhatSyncsHealth(String covers) {
    return 'Tylko jeśli to włączysz: dane zdrowotne. $covers.';
  }

  @override
  String get accountHealthSync => 'Synchronizuj dane zdrowotne';

  @override
  String get accountHealthSyncCovers =>
      'Sen, tętno, HRV, oddech, tlen we krwi, temperatura, kroki, aktywna energia, VO2 max, wyniki i check-iny';

  @override
  String get accountHealthAskTitle => 'Synchronizować też dane zdrowotne?';

  @override
  String accountHealthAskBody(String store) {
    return 'Dzięki temu zobaczysz je na innych urządzeniach i w przeglądarce. Obejmuje to sen, tętno, HRV, oddech, tlen we krwi, temperaturę, kroki, aktywną energię i VO2 max z $store, Twoje wyniki i poranne check-iny; dane są przechowywane na Twoim koncie. Możesz to zmienić w każdej chwili w Profilu.';
  }

  @override
  String get accountHealthAskNo => 'Zostaw na tym telefonie';

  @override
  String get accountHealthOffTitle =>
      'Dane zdrowotne nie są już synchronizowane';

  @override
  String get accountHealthOffBody =>
      'To, co jest już na Twoim koncie, tam zostaje. Żeby to usunąć, wejdź w Profil, Wellness i dotknij Usuń dane Wellness. Usunie to dane także na tym telefonie.';

  @override
  String get accountHealthOffOpen => 'Przejdź do Wellness';

  @override
  String get fcRow => 'Główny cel aplikacji';

  @override
  String get fcWorkouts => 'Treningi';

  @override
  String get fcWorkoutsAndWellness => 'Treningi + Wellness';

  @override
  String get fcWellness => 'Wellness';

  @override
  String get fcSheetBody =>
      'Zmienia to, co pokazuje aplikacja. Twoje dane zostają bez zmian.';

  @override
  String get fcCurrent => 'Bieżący';

  @override
  String get fcWorkoutsHint =>
      'Planuj i zapisuj trening: programy, rutyny, postępy.';

  @override
  String get fcWorkoutsPrograms => 'Programy z tygodniami i celami RIR';

  @override
  String get fcWorkoutsSmart => 'Smart treningi pod Twoją siłownię';

  @override
  String get fcWorkoutsProgress => 'Postępy i rekordy';

  @override
  String get fcAlsoWellness => 'Śledź też sen i regenerację';

  @override
  String get fcAlsoWellnessHint =>
      'Gotowość, sen i energia z zegarka lub porannego check-inu. Dodaje zakładkę Wellness.';

  @override
  String get fcKeepWellness => 'Zachowaj zakładkę Wellness';

  @override
  String get fcKeepWellnessHint =>
      'Gotowość, sen i trendy zostają tak jak teraz.';

  @override
  String get fcWellnessHint =>
      'Sen, gotowość i energia każdego dnia, bez zapisywania treningów.';

  @override
  String get fcWellnessSleep => 'Sen i pora snu';

  @override
  String get fcWellnessReadiness => 'Gotowość z HRV i tętna';

  @override
  String get fcWellnessCheckIn => 'Poranny check-in w 3 dotknięciach';

  @override
  String get fcSwitch => 'Przełącz';

  @override
  String get fcConfirmTitle => 'Przełączyć na Wellness?';

  @override
  String get fcConfirmBody =>
      'Zakładki Treningi i Postępy zostaną ukryte. Treningi, rutyny, programy i historia zostają zapisane i dalej się synchronizują. Możesz wrócić w każdej chwili, a wszystko będzie na swoim miejscu.';

  @override
  String get fcConfirmNothingDeleted => 'Nic nie zostanie usunięte.';

  @override
  String get fcBusyTitle => 'Trening jest w toku';

  @override
  String get fcBusyBody =>
      'Najpierw zakończ lub odrzuć trening w toku: jest w zakładkach, które zostaną ukryte.';

  @override
  String get fcBusyOpen => 'Otwórz trening';

  @override
  String get fcBusyClose => 'Zamknij';

  @override
  String get fcWellnessIsFocus => 'Wellness to główny cel tej aplikacji';

  @override
  String get fcWellnessIsFocusHint =>
      'Zawsze włączone, gdy głównym celem aplikacji jest Wellness';

  @override
  String get fcChange => 'Zmień';

  @override
  String get fcBodyGroup => 'Ciało';

  @override
  String get fcBodyWeight => 'Masa ciała i pomiary';

  @override
  String get fcBodyWeightNone => 'Brak ważeń';

  @override
  String get obWelcomeName => 'Sore Today';

  @override
  String get obWelcomeLine =>
      'Trenuj, odpoczywaj i regeneruj się według własnych liczb.';

  @override
  String get obGetStarted => 'Pierwsze kroki';

  @override
  String get obFocusTitle => 'Czego oczekujesz od Sore Today?';

  @override
  String get obFocusNote => 'Możesz to zmienić w każdej chwili w Profilu.';

  @override
  String get obConnectWellnessBody =>
      'Sore Today odczytuje sen, tętno, HRV i aktywność. Nic nie jest zapisywane z powrotem.';

  @override
  String get obReadSleep => 'Sen';

  @override
  String get obReadSleepHint => 'Fazy, pora snu i pobudka';

  @override
  String get obReadHeart => 'Tętno i HRV';

  @override
  String get obReadHeartHint => 'Gotowość wobec Twojej własnej normy';

  @override
  String get obReadActivity => 'Kroki i treningi';

  @override
  String get obReadActivityHint => 'Aktywność na ekranie Dzisiaj, Wysiłek dnia';

  @override
  String get obReadBody => 'Oddech, tlen, temperatura';

  @override
  String get obReadBodyHint =>
      'Wczesne ostrzeżenia, jeśli Twój zegarek je rejestruje';

  @override
  String get obConnectNote =>
      'Ostatnie 90 dni odczytujemy raz, więc Twoje liczby zaczynają się od razu z historią.';

  @override
  String get obCheckInWellnessBody =>
      'Trzy krótkie pytania. Bez zegarka dodaj też porę snu: z check-inu Sore Today wie, jaka była noc.';

  @override
  String get obSleepGoalTitle => 'Twój cel snu';

  @override
  String get obSleepGoalBody =>
      'Określa, ile snu potrzebujesz i o której iść spać każdego wieczoru.';

  @override
  String get obSleepGoalSteps => 'Od 6 do 10 godzin, co 15 minut';

  @override
  String get obSleepGoalNote =>
      'Ciężkie dni trochę zwiększają potrzebę snu, więc niektóre noce wymagają więcej niż cel.';

  @override
  String get obSleepGoalLess => 'Mniej snu';

  @override
  String get obSleepGoalMore => 'Więcej snu';

  @override
  String get obReadyTitle => 'Wszystko gotowe';

  @override
  String get obReadyBody => 'Oto, co się uzupełni i kiedy.';

  @override
  String get obReadyReading => 'Odczytujemy sen i dane o sercu z 90 dni';

  @override
  String get obReadyReadingHint => 'Możesz w tym czasie działać dalej';

  @override
  String get obReadyRead => 'Odczytano sen i dane o sercu z 90 dni';

  @override
  String get obReadyReadHint => 'Twoja historia już tu jest';

  @override
  String get obReadyHealth => 'Sen i dane o sercu';

  @override
  String get obReadyCheckIn => 'Pierwszy check-in jutro rano';

  @override
  String get obReadyCheckInHint => 'Albo teraz, żeby zapisać ostatnią noc';

  @override
  String get obReadyNormal => 'Poznanie Twojej normy trwa około tygodnia';

  @override
  String get obReadyNormalHint => 'Gotowość porównuje Cię z Tobą, od 7 nocy';

  @override
  String get obOpenToday => 'Otwórz ekran Dzisiaj';

  @override
  String get wlSyncHintWellness =>
      'Odczytuje sen, dane o sercu i aktywność; pyta, zanim cokolwiek zapisze z powrotem';

  @override
  String get wtFirstTitle => 'Twój pierwszy poranek już jutro';

  @override
  String get wtFirstBodyWatch =>
      'Załóż zegarek na noc. Oto, co się uzupełni i kiedy.';

  @override
  String get wtCheckInNow => 'Zrób check-in teraz';

  @override
  String get wtNoNightTitle => 'Ostatniej nocy jeszcze nie ma';

  @override
  String wtNoNightBodyWatch(String store) {
    return 'Uzupełni się, gdy zegarek zsynchronizuje się z $store.';
  }

  @override
  String get wtNoNightBodyCheckIn =>
      'Zrób check-in, żeby zapisać ostatnią noc i dostać dzisiejszy wynik.';

  @override
  String get wtSetupEyebrow => 'Pierwsze kroki';

  @override
  String get wtSetupTitle =>
      'Wybierz, skąd Sore Today ma wiedzieć o Twoim dniu';

  @override
  String get wtSetupBody => 'Wystarczy jedno. Oba dają najpełniejszy obraz.';

  @override
  String wtSetupConnect(String store) {
    return 'Połącz $store';
  }

  @override
  String get wtSetupConnectHint =>
      'Sen, tętno, HRV i kroki z zegarka lub telefonu';

  @override
  String get wtSetupCheckIn => 'Włącz poranny check-in';

  @override
  String get wtSetupCheckInHint =>
      'Trzy dotknięcia dziennie, bez zegarka także pora snu';

  @override
  String get wtFeelTitle => 'Jak się czujesz dziś rano?';

  @override
  String get wtFeelBody => 'Trzy dotknięcia. Wynik się zaktualizuje.';

  @override
  String get wtFactSleep => 'Sen';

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
  String get wtFactNightHr => 'Tętno nocne';

  @override
  String wtFactNightHrValue(int value) {
    return '$value ud./min';
  }

  @override
  String get wtFactRested => 'Wypoczęcie';

  @override
  String get wtFactStress => 'Stres';

  @override
  String get wtLineBodySignals =>
      'Ciało sygnalizuje przeciążenie. Dziś lekko i wcześnie spać.';

  @override
  String get wtLineLow =>
      'Niska gotowość. Najbardziej pomoże lekki dzień i wczesny sen.';

  @override
  String get wtLineOverreaching =>
      'Za Tobą duży tydzień. Dziś najważniejsza jest regeneracja.';

  @override
  String wtLineSleepDebt(String time) {
    return 'Brakuje Ci snu. Postaraj się położyć do $time.';
  }

  @override
  String get wtLineSleepDebtNoTime =>
      'Brakuje Ci snu. Najbardziej pomoże wczesny sen.';

  @override
  String get wtLineBouncedBack =>
      'Znów wysoka. Dobry dzień na mocniejszy trening.';

  @override
  String get wtTonight => 'Dziś w nocy';

  @override
  String wtInBedBy(String time) {
    return 'W łóżku do $time';
  }

  @override
  String wtNeedTonight(String time) {
    return '$time snu';
  }

  @override
  String wtTonightFor(String time) {
    return 'na $time snu';
  }

  @override
  String wtTonightDebt(String time) {
    return 'dług $time';
  }

  @override
  String get wtTonightNoDebt => 'bez długu snu';

  @override
  String get wtActivity => 'Aktywność dzisiaj';

  @override
  String get wtSteps => 'Kroki';

  @override
  String get wtActiveEnergy => 'Aktywna energia';

  @override
  String get wtKcal => 'kcal';

  @override
  String wtStrainSoFar(int value) {
    return 'Wysiłek dnia $value';
  }

  @override
  String get wtLogActivity => 'Zapisz aktywność';

  @override
  String get wtBody => 'Ciało';

  @override
  String get wtSoreness => 'Zakwasy';

  @override
  String get wtYourCheckIn => 'Twój check-in';

  @override
  String get wtBodyWeight => 'Masa ciała';

  @override
  String get wtNoWeight => 'Brak ważenia';

  @override
  String get wtWeek => 'Ten tydzień';

  @override
  String get wtWeekKey => 'Kropka: Gotowość · liczba: godziny snu';

  @override
  String get wtConnectTitle => 'Zmierzony sen i dane o sercu';

  @override
  String wtConnectBody(String store) {
    return 'Połącz $store, żeby dodać fazy snu, HRV i kroki z zegarka lub telefonu.';
  }

  @override
  String get wtConnect => 'Połącz';

  @override
  String get wtNotNow => 'Nie teraz';

  @override
  String get wtOpenTitle => 'Trening jest wciąż otwarty';

  @override
  String wtOpenBody(String name) {
    return '$name jest w toku. Zakończ go, żeby zapisać w historii; treningi pozostają ukryte, gdy głównym celem jest Wellness.';
  }

  @override
  String get wtTrackLive => 'Śledź go na żywo w trybie Treningi';

  @override
  String get wtTonightSetting => 'Dziś w nocy';

  @override
  String get wtTonightSettingHint => 'Twoja pora snu i dług snu na tę noc';

  @override
  String get wtActivitySetting => 'Aktywność dzisiaj';

  @override
  String get wtActivitySettingHint =>
      'Kroki, aktywna energia i dzisiejsze sesje';

  @override
  String get wtrOverline => 'Trendy i historia';

  @override
  String wtrAverageDays(int days) {
    return 'Średnia z $days dni';
  }

  @override
  String wtrAverageMonths(int months) {
    return 'Średnia z $months mies.';
  }

  @override
  String wtrNormal(int low, int high) {
    return 'norma $low–$high';
  }

  @override
  String get wtrNoneInRange => 'Brak dni w tym zakresie';

  @override
  String get wtrOneDay => 'Linia pojawi się od drugiego dnia';

  @override
  String get wtrSleepScore => 'Wynik snu';

  @override
  String wtrActiveDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count aktywnych dni',
      many: '$count aktywnych dni',
      few: '$count aktywne dni',
      one: '1 aktywny dzień',
      zero: 'Bez treningu',
    );
    return '$_temp0';
  }

  @override
  String get wtrSleepTiming => 'Pory snu';

  @override
  String get wtrSleepTimingDetail => 'od pory snu do pobudki';

  @override
  String wtrAsleepAgainst(String asleep, String needed) {
    return '$asleep snu · potrzeba $needed';
  }

  @override
  String get wtrNoNights => 'Brak nocy w tym zakresie';

  @override
  String wtrBedtimeSpread(int minutes) {
    return 'Pora snu ±$minutes min';
  }

  @override
  String wtrWakeSpread(int minutes) {
    return 'Pobudka ±$minutes min';
  }

  @override
  String wtrBankShort(String time) {
    return 'Bank: brakuje $time';
  }

  @override
  String wtrBankAhead(String time) {
    return 'Bank: $time na plusie';
  }

  @override
  String get wtrBankEven => 'Bank na zero';

  @override
  String get wtrCheckIn => 'Check-in';

  @override
  String get wtrCheckInDetail => '1 = mało · 5 = dużo';

  @override
  String get wtrBodyNote => 'Waga, pomiary, zdjęcia';

  @override
  String get wtrLatest => 'ostatnio';

  @override
  String get wtrDays => 'Dni';

  @override
  String wtrDayScores(String readiness, String sleep) {
    return 'G $readiness · S $sleep';
  }

  @override
  String wtrDayScoresSpoken(String readiness, String sleep) {
    return 'Gotowość $readiness, Sen $sleep';
  }

  @override
  String get wtrCheckedIn => 'Check-in zrobiony';

  @override
  String get wtrNoCheckIn => 'Bez check-inu';

  @override
  String wtrShowAll(int count) {
    return 'Pokaż wszystkie ($count)';
  }

  @override
  String get wtrDaySubtitle => 'Dzień z historii';

  @override
  String get wtrActivity => 'Aktywność';

  @override
  String wtrSteps(String steps) {
    return 'Kroki: $steps';
  }

  @override
  String wtrKcal(String kcal) {
    return '$kcal kcal';
  }

  @override
  String coachManagesPlan(String coach) {
    return 'Twoim planem zarządza $coach';
  }

  @override
  String get coachManagesPlanBody =>
      'Trener zmienia Twoje programy, rutyny i zaplanowane sesje. Ty zapisujesz treningi i idziesz przez program jak zwykle.';

  @override
  String get coachPlanReadOnly => 'Może to zmienić tylko Twój trener';

  @override
  String coachChangeNotKept(String coach) {
    return 'Zmiana niezapisana: Twoim planem zarządza $coach';
  }

  @override
  String get coachChangeNotKeptNoName =>
      'Zmiana niezapisana: Twoim planem zarządza trener';

  @override
  String get obServerTitle => 'Gdzie są Twoje dane';

  @override
  String get obServerHint => 'Możesz to później zmienić w Ustawienia, Konto.';

  @override
  String get serverDeviceOnly => 'Tylko to urządzenie';

  @override
  String get serverDeviceOnlyHint =>
      'Bez konta. Trening zostaje na tym telefonie; plik kopii zapasowej go zabezpieczy.';

  @override
  String get serverDefault => 'Serwer Sore Today';

  @override
  String get serverDefaultHint =>
      'Synchronizacja między urządzeniami, portal WWW, MCP i API. W następnym kroku się zalogujesz.';

  @override
  String get serverOther => 'Inny serwer';

  @override
  String get serverOtherHint =>
      'Serwer Sore Today prowadzony przez kogoś innego. Wpisujesz jego adres.';

  @override
  String serverOtherCurrent(String name, String host) {
    return '$name · $host';
  }

  @override
  String get serverAddressTitle => 'Adres serwera';

  @override
  String get serverAddressBody =>
      'Adres API serwera, podany przez osobę, która go prowadzi.';

  @override
  String get serverAddressHint => 'soretoday.example.com';

  @override
  String get serverAddressCheck => 'Sprawdź serwer';

  @override
  String serverConfirmTitle(String name) {
    return 'Połączyć z $name?';
  }

  @override
  String serverConfirmBody(String host) {
    return '$host będzie przechowywać Twoje konto i synchronizowane treningi. W następnym kroku się tam zalogujesz.';
  }

  @override
  String get serverConfirm => 'Połącz';

  @override
  String get serverBack => 'Wstecz';

  @override
  String get serverProblemEmpty => 'Wpisz adres serwera.';

  @override
  String get serverProblemInvalid => 'To nie jest adres serwera.';

  @override
  String get serverProblemInsecure =>
      'Ten serwer nie używa https. Można dodawać tylko bezpieczne serwery.';

  @override
  String get serverProblemUnreachable =>
      'Pod tym adresem nie odpowiada żaden serwer Sore Today.';

  @override
  String get serverProblemTooNew =>
      'Ten serwer wymaga nowszej wersji aplikacji. Zaktualizuj Sore Today i spróbuj ponownie.';

  @override
  String get serverProblemTooOld =>
      'Ten serwer działa na wersji Sore Today, której ta aplikacja już nie obsługuje.';

  @override
  String get serverProblemNoSignIn =>
      'Ten serwer nie pozwala aplikacji się zalogować.';

  @override
  String serverSwitchTitle(String name) {
    return 'Opuścić $name?';
  }

  @override
  String serverSwitchBody(String name) {
    return 'Nastąpi wylogowanie z $name. Trening zostaje na tym telefonie i trafi w nowe miejsce, gdy się tam zalogujesz.';
  }

  @override
  String serverSwitchToDeviceBody(String name) {
    return 'Nastąpi wylogowanie z $name. Trening zostaje na tym telefonie i nic więcej nie będzie synchronizowane. To, co $name już ma, tam zostaje.';
  }

  @override
  String get serverSwitch => 'Przełącz';

  @override
  String serverSignInTitle(String name) {
    return 'Zaloguj się do $name';
  }

  @override
  String get serverSignInBody =>
      'Trening z tego telefonu zostanie wysłany po zalogowaniu.';

  @override
  String get serverSignInLater => 'Nie teraz';

  @override
  String get accountServerTitle => 'Gdzie są Twoje dane';

  @override
  String get serverPageIntro =>
      'Jedno miejsce naraz. Zmiana wyloguje Cię ze starego serwera; trening zostaje na tym telefonie.';

  @override
  String get accountSyncNotAllowed =>
      'To konto nie synchronizuje się z tym serwerem. Trening zostaje na tym telefonie.';

  @override
  String accountNotAllowedOpen(String name) {
    return 'Otwórz stronę konta w $name';
  }

  @override
  String get shareLinkProgram => 'Link do programu';

  @override
  String get shareLinkRoutines => 'Link do rutyn';

  @override
  String get shareMyLinks => 'Moje linki';

  @override
  String get sharePasteLink => 'Otwórz link';

  @override
  String linkSheetTitle(String name) {
    return 'Link do „$name”';
  }

  @override
  String get linkMaking => 'Tworzenie linku…';

  @override
  String get linkCopy => 'Kopiuj';

  @override
  String get linkCopied => 'Skopiowano link';

  @override
  String get linkShare => 'Udostępnij link';

  @override
  String get linkListed => 'Pokaż w publicznej bibliotece';

  @override
  String get linkListedOn => 'Każdy może go znaleźć w bibliotece.';

  @override
  String get linkListedOff => 'Otworzą go tylko osoby, które mają link.';

  @override
  String linkSnapshot(String date) {
    return 'Pokazuje plan z dnia $date';
  }

  @override
  String get linkRefresh => 'Odśwież';

  @override
  String get linkRefreshed => 'Link pokazuje teraz aktualny plan';

  @override
  String get linkRevoke => 'Unieważnij link';

  @override
  String linkRevokeTitle(String name) {
    return 'Unieważnić link do „$name”?';
  }

  @override
  String get linkRevokeBody =>
      'Strona przestanie działać dla wszystkich, którzy mają link. Dodane już plany zostają na swoim miejscu.';

  @override
  String get linkRevoked => 'Link unieważniony';

  @override
  String get linkNeedsAccount =>
      'Linki działają na serwerze. Zaloguj się na konto, żeby utworzyć link, albo udostępnij plan jako plik.';

  @override
  String get linkNotAllowed =>
      'To konto nie może publikować na tym serwerze. Nadal możesz udostępnić plan jako plik.';

  @override
  String get linkShareFile => 'Udostępnij jako plik';

  @override
  String get linkFailed =>
      'Nie udało się utworzyć linku. Sprawdź połączenie i spróbuj ponownie.';

  @override
  String get linkNotOnServer =>
      'Tego planu nie ma jeszcze na serwerze. Poczekaj na synchronizację i spróbuj ponownie.';

  @override
  String get linkQrLabel => 'Kod QR linku';

  @override
  String get myLinksIntro =>
      'Publiczne linki do Twoich planów. Każdy, kto ma link, może otworzyć stronę i dodać plan.';

  @override
  String get myLinksEmpty => 'Brak linków';

  @override
  String get myLinksListed => 'W bibliotece';

  @override
  String get myLinksLinkOnly => 'Tylko z linkiem';

  @override
  String get myLinksFailed => 'Nie udało się wczytać Twoich linków.';

  @override
  String get pasteLinkTitle => 'Otwórz udostępniony plan';

  @override
  String get pasteLinkBody =>
      'Wklej link, który ktoś Ci wysłał. Działa dla planu z dowolnego serwera Sore Today.';

  @override
  String get pasteLinkHint => 'https://…/p/…';

  @override
  String get pasteLinkPaste => 'Wklej';

  @override
  String get pasteLinkOpen => 'Otwórz';

  @override
  String get pasteLinkInvalid => 'To nie jest link do udostępnionego planu.';

  @override
  String get sharedPlanTitle => 'Udostępniony plan';

  @override
  String sharedPlanBy(String author) {
    return 'Autor: $author';
  }

  @override
  String sharedPlanWeeks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tygodni',
      many: '$count tygodni',
      few: '$count tygodnie',
      one: '1 tydzień',
    );
    return '$_temp0';
  }

  @override
  String get sharedPlanAdd => 'Dodaj do moich planów';

  @override
  String get sharedPlanAddBody =>
      'Kopia zostanie dodana obok Twoich planów. Rutyna lub program dodane wcześniej z tego linku zostaną zaktualizowane.';

  @override
  String get sharedPlanManaged =>
      'Twoim planem zarządza trener, więc to on dodaje do niego plany. Wyślij mu ten link.';

  @override
  String get sharedPlanGone =>
      'Ten link już nie działa. Właściciel go usunął albo w adresie jest literówka.';

  @override
  String get sharedPlanUnreachable =>
      'Nie udało się wczytać planu. Sprawdź połączenie i spróbuj ponownie.';

  @override
  String get sharedPlanUnsupported =>
      'Ten plan wymaga nowszej wersji aplikacji.';

  @override
  String get sharedPlanRetry => 'Spróbuj ponownie';

  @override
  String get sharedPlanReport => 'Zgłoś ten plan';

  @override
  String sharedPlanReportByHand(String address) {
    return 'Nie ma tu aplikacji pocztowej. Napisz na $address';
  }

  @override
  String get myLinksProgram => 'Program';

  @override
  String get myLinksRoutines => 'Rutyny';

  @override
  String get linkWhoSees => 'Kto może go otworzyć';

  @override
  String dayNoteFrom(String coach) {
    return 'Notatka od: $coach';
  }

  @override
  String get dayNoteFromCoach => 'Notatka od trenera';

  @override
  String get dayNoteMarkRead => 'Oznacz jako przeczytane';

  @override
  String get dayNoteRead => 'Przeczytane';

  @override
  String get coachModeTitle => 'Jestem trenerem';

  @override
  String get coachModeHint =>
      'Pokazuje tu Twoich podopiecznych z planami, powiadomieniami i linkami z zaproszeniem';

  @override
  String coachModeOnWithClients(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Włączone, gdy prowadzisz $count podopiecznych',
      many: 'Włączone, gdy prowadzisz $count podopiecznych',
      few: 'Włączone, gdy prowadzisz $count podopiecznych',
      one: 'Włączone, gdy prowadzisz 1 podopiecznego',
    );
    return '$_temp0';
  }

  @override
  String get coachPageTitle => 'Twój trener';

  @override
  String get coachPageRow => 'Trener';

  @override
  String coachSince(String date) {
    return 'Twój trener od $date';
  }

  @override
  String get coachTodayNote => 'Dzisiaj';

  @override
  String get coachNoNoteToday => 'Brak notatki na dziś.';

  @override
  String get coachEnd => 'Zakończ współpracę';

  @override
  String coachEndTitle(String coach) {
    return 'Zakończyć współpracę? Trener: $coach';
  }

  @override
  String get coachEndBody =>
      'Trener straci dostęp do Twoich treningów i dostanie o tym informację. Plan i treningi zostają bez zmian.';

  @override
  String get coachEnded => 'Współpraca zakończona';

  @override
  String get coachEndFailed =>
      'Nie udało się zakończyć współpracy. Sprawdź połączenie i spróbuj ponownie.';

  @override
  String get inviteTitle => 'Zaproszenie od trenera';

  @override
  String inviteFrom(String coach) {
    return '$coach chce Cię trenować';
  }

  @override
  String get inviteBody =>
      'Trener planuje Twoje treningi i widzi Twój trening oraz masę ciała. Sen, gotowość, check-iny i pomiary ciała widzisz tylko Ty.';

  @override
  String get inviteAccept => 'Akceptuj';

  @override
  String inviteAccepted(String coach) {
    return '$coach to teraz Twój trener';
  }

  @override
  String get inviteInvalid =>
      'To zaproszenie straciło ważność. Poproś trenera o nowy link.';

  @override
  String get inviteNeedsAccount =>
      'Zaloguj się na konto w Ustawieniach, żeby przyjąć zaproszenie.';

  @override
  String get inviteOwn => 'To Twój własny link z zaproszeniem.';

  @override
  String programStartsOn(String date) {
    return 'Start $date';
  }

  @override
  String get programNotStarted => 'Program jeszcze się nie zaczął';

  @override
  String get startProgramNow => 'Zacznij teraz';

  @override
  String get startProgramNowHint => 'Zacznij go już dziś';

  @override
  String linkChooseButton(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Utwórz link do $count rutyn',
      many: 'Utwórz link do $count rutyn',
      few: 'Utwórz link do $count rutyn',
      one: 'Utwórz link do 1 rutyny',
      zero: 'Wybierz rutyny',
    );
    return '$_temp0';
  }

  @override
  String myLinksCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count linków',
      many: '$count linków',
      few: '$count linki',
      one: '1 link',
      zero: 'Linki',
    );
    return '$_temp0';
  }

  @override
  String get settingsAboutSource => 'Kod źródłowy';

  @override
  String settingsAboutSourceHint(String address) {
    return 'AGPL-3.0 · $address';
  }

  @override
  String liveRecordNotice(String exercise, String weight) {
    return 'Nowy rekord · $exercise · $weight';
  }

  @override
  String get liveRecordExercise => 'to ćwiczenie';

  @override
  String get liveRecordMedal => 'Rekord życiowy';

  @override
  String get exRepRecords => 'Rekordy powtórzeń';

  @override
  String get exRepRecordsHint =>
      'Największy ciężar dla każdej liczby powtórzeń. Seria liczy się dla swojej liczby powtórzeń i każdej niższej.';

  @override
  String exRepRecordFrom(int reps) {
    return 'z $reps powt.';
  }

  @override
  String get histDoAgain => 'Zrób ponownie';

  @override
  String get workoutNoteAdd => 'Dodaj notatkę do tego treningu';

  @override
  String get workoutNoteTitle => 'Notatka do treningu';

  @override
  String get workoutNoteHint => 'Jak poszło i co zmienić następnym razem';

  @override
  String get workoutNoteSave => 'Zapisz notatkę';

  @override
  String get rtRoutineNote => 'Notatka do rutyny';

  @override
  String get rtRoutineNoteHint =>
      'Widoczna na górze każdego treningu tej rutyny';

  @override
  String get coachClientsRow => 'Podopieczni';

  @override
  String coachClientsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count podopiecznych',
      many: '$count podopiecznych',
      few: '$count podopiecznych',
      one: '1 podopieczny',
      zero: 'Brak podopiecznych',
    );
    return '$_temp0';
  }

  @override
  String get coachClientsTitle => 'Podopieczni';

  @override
  String get coachClientsEmpty =>
      'Brak podopiecznych. Wyślij link z zaproszeniem z sekcji Coaching w przeglądarce.';

  @override
  String get coachOffline =>
      'Wymaga połączenia. Widzisz ostatnio wczytane dane.';

  @override
  String get coachOfflineEmpty =>
      'Wymaga połączenia. Podopieczni wczytują się z serwera Twojego konta.';

  @override
  String get coachActivity => 'Aktywność';

  @override
  String get coachActivityEmpty => 'Nic z ostatnich 14 dni.';

  @override
  String coachFeedFinished(String client, String title) {
    return '$client: ukończono $title';
  }

  @override
  String coachFeedMissed(String client, String title) {
    return '$client: opuszczono $title';
  }

  @override
  String get coachFeedMissedSession => 'zaplanowaną sesję';

  @override
  String coachRecords(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count rekordów',
      many: '$count rekordów',
      few: '$count rekordy',
      one: '1 rekord',
    );
    return '$_temp0';
  }

  @override
  String coachLastWorkout(String title, String when) {
    return 'Ostatnio: $title, $when';
  }

  @override
  String get coachNoWorkoutYet => 'Jeszcze bez treningu';

  @override
  String coachWeekDone(int done, int planned) {
    return 'W tym tygodniu: $done z $planned';
  }

  @override
  String coachWeekDoneUnplanned(int done) {
    String _temp0 = intl.Intl.pluralLogic(
      done,
      locale: localeName,
      other: '$done treningów w tym tygodniu',
      many: '$done treningów w tym tygodniu',
      few: '$done treningi w tym tygodniu',
      one: '1 trening w tym tygodniu',
      zero: 'W tym tygodniu nic',
    );
    return '$_temp0';
  }

  @override
  String coachProgramWeek(String name, int week, int weeks) {
    return '$name · tydzień $week z $weeks';
  }

  @override
  String coachProgramWeekOpen(String name, int week) {
    return '$name · tydzień $week';
  }

  @override
  String get coachProgramPaused => 'Wstrzymano';

  @override
  String get coachProgramEndsSoon => 'Wkrótce się kończy';

  @override
  String get coachNoProgram => 'Brak aktywnego programu';

  @override
  String get clientThisWeek => 'Ten tydzień';

  @override
  String get clientRecentWorkouts => 'Ostatnie treningi';

  @override
  String get clientNoRecentWorkouts =>
      'Brak ukończonych treningów w ostatnich pięciu tygodniach.';

  @override
  String get clientWorkoutOpen => 'Nieukończony';

  @override
  String get clientDayMissed => 'Opuszczone';

  @override
  String get clientNoteUnread => 'Jeszcze nieprzeczytane';

  @override
  String get clientAddDayNote => 'Dodaj notatkę';

  @override
  String get clientPrivateNotes => 'Prywatne notatki';

  @override
  String get clientPrivateNotesHint => 'Widzisz je tylko Ty.';

  @override
  String get clientAddPrivateNote => 'Dodaj prywatną notatkę';

  @override
  String get clientNoPrivateNotes => 'Brak prywatnych notatek.';

  @override
  String dayNoteEditorTitle(String day) {
    return 'Notatka na: $day';
  }

  @override
  String dayNoteEditorHint(String client) {
    return 'Co $client ma wiedzieć na ten dzień?';
  }

  @override
  String get dayNoteDelete => 'Usuń notatkę';

  @override
  String get privateNoteEditorTitle => 'Prywatna notatka';

  @override
  String get privateNoteEditorHint => 'Tę notatkę widzisz tylko Ty';

  @override
  String get privateNoteDelete => 'Usuń notatkę';

  @override
  String get coachSaveFailed =>
      'Nie zapisano. Sprawdź połączenie i spróbuj ponownie.';

  @override
  String get clientEnd => 'Zakończ współpracę';

  @override
  String clientEndTitle(String name) {
    return 'Zakończyć współpracę? Podopieczny: $name';
  }

  @override
  String get clientEndBody =>
      'Plan i treningi zostają u podopiecznego. Nie będziesz ich już widzieć ani zmieniać planu, a podopieczny dostanie o tym informację.';

  @override
  String clientEnded(String name) {
    return 'Współpraca zakończona: $name';
  }

  @override
  String get clientWorkout => 'Trening';

  @override
  String get clientExercise => 'Ćwiczenie';

  @override
  String get clientExerciseSkipped => 'Pominięte';

  @override
  String clientExercises(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ćwiczeń',
      many: '$count ćwiczeń',
      few: '$count ćwiczenia',
      one: '1 ćwiczenie',
      zero: 'Brak ćwiczeń',
    );
    return '$_temp0';
  }

  @override
  String get clientNoExercises => 'Brak ćwiczeń';

  @override
  String get clientNoSets => 'Brak zapisanych serii';

  @override
  String clientSets(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count serii',
      many: '$count serii',
      few: '$count serie',
      one: '1 seria',
      zero: 'Brak serii',
    );
    return '$_temp0';
  }

  @override
  String clientWorkSets(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count serii roboczych',
      many: '$count serii roboczych',
      few: '$count serie robocze',
      one: '1 seria robocza',
    );
    return '$_temp0';
  }

  @override
  String clientSetRir(String rir) {
    return 'RIR $rir';
  }

  @override
  String get clientRecordHeaviest => 'Największy ciężar';

  @override
  String get clientRecordOneRepMax => 'Najlepszy szacowany 1RM';

  @override
  String get clientRecordReps => 'Najwięcej powt.';

  @override
  String get clientRecordVolume => 'Największa objętość sesji';

  @override
  String get clientRecordTime => 'Najdłuższy czas';

  @override
  String get clientRecordDistance => 'Najdłuższy dystans';

  @override
  String get clientMonth => 'Miesiąc';

  @override
  String get clientMonthBack => 'Poprzedni miesiąc';

  @override
  String get clientMonthNext => 'Następny miesiąc';

  @override
  String get clientLegendDone => 'Gotowe';

  @override
  String get clientLegendNote => 'Notatka';

  @override
  String get clientPlanSession => 'Zaplanuj sesję';

  @override
  String get clientPlanTitle => 'Plan';

  @override
  String clientPlanOf(String name) {
    return 'Plan: $name';
  }

  @override
  String get clientPlanLoading => 'Programy i rutyny';

  @override
  String clientPlanCounts(int programs, int routines) {
    String _temp0 = intl.Intl.pluralLogic(
      programs,
      locale: localeName,
      other: '$programs programów',
      many: '$programs programów',
      few: '$programs programy',
      one: '1 program',
      zero: 'Brak programów',
    );
    String _temp1 = intl.Intl.pluralLogic(
      routines,
      locale: localeName,
      other: '$routines rutyn',
      many: '$routines rutyn',
      few: '$routines rutyny',
      one: '1 rutyna',
      zero: 'brak rutyn',
    );
    return '$_temp0 · $_temp1';
  }

  @override
  String clientFollowing(String program) {
    return 'Realizuje $program';
  }

  @override
  String get clientFollowingNow => 'Realizowany teraz';

  @override
  String get clientPrograms => 'Programy';

  @override
  String get clientRoutines => 'Rutyny';

  @override
  String get clientNoPrograms => 'Brak programów';

  @override
  String get clientNoRoutines => 'Brak rutyn';

  @override
  String get clientFolderEmpty => 'Brak rutyn w tym folderze';

  @override
  String clientProgramShape(int weeks, int days) {
    String _temp0 = intl.Intl.pluralLogic(
      weeks,
      locale: localeName,
      other: '$weeks tygodni',
      many: '$weeks tygodni',
      few: '$weeks tygodnie',
      one: '1 tydzień',
      zero: 'Bez tygodni',
    );
    String _temp1 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days dni',
      many: '$days dni',
      few: '$days dni',
      one: '1 dzień',
    );
    return '$_temp0 · $_temp1';
  }

  @override
  String get clientPlanEditHint =>
      'Żeby zmienić zawartość programu lub rutyny, edytuj własną kopię i przekaż ją ponownie. Kopia podopiecznego zostanie zaktualizowana, nie podwojona.';

  @override
  String get clientRemove => 'Usuń z planu';

  @override
  String clientRemoveTitle(String name) {
    return 'Usunąć: $name?';
  }

  @override
  String get clientRemoveBody =>
      'Zniknie z planu podopiecznego. Treningi, które z niego wykonał, zostają.';

  @override
  String clientRemoved(String name) {
    return 'Usunięto: $name';
  }

  @override
  String get clientRunTitle => 'Program';

  @override
  String clientRunCycle(int cycle) {
    return 'Cykl $cycle';
  }

  @override
  String clientRunStarted(String day) {
    return 'start: $day';
  }

  @override
  String clientRunStarts(String day) {
    return 'zaczyna się: $day';
  }

  @override
  String get clientRunPaused => 'wstrzymany';

  @override
  String get clientRunPause => 'Pauza';

  @override
  String get clientRunResume => 'Wznów';

  @override
  String get clientRunStop => 'Zatrzymaj';

  @override
  String get clientRunPausedDone => 'Program wstrzymany';

  @override
  String get clientRunResumed => 'Wznowiono program';

  @override
  String get clientRunStopped => 'Zatrzymano program';

  @override
  String get clientRunStartTitle => 'Rozpocznij program';

  @override
  String get clientRunSwitchTitle => 'Przełącz na inny program';

  @override
  String get clientRunProgram => 'Program';

  @override
  String get clientRunStartsOn => 'Data startu';

  @override
  String get clientRunRestart => 'Od tygodnia 1';

  @override
  String get clientRunStart => 'Start';

  @override
  String get clientRunSwitch => 'Przełącz';

  @override
  String get clientRunStartedDone => 'Rozpoczęto program';

  @override
  String get coachAccept => 'Akceptuj';

  @override
  String get coachDecline => 'Odrzuć';

  @override
  String get coachAccepted => 'Przyjęto prośbę';

  @override
  String get coachDeclined => 'Odrzucono prośbę';

  @override
  String get coachWithdraw => 'Wycofaj';

  @override
  String get coachWithdrawn => 'Wycofano prośbę';

  @override
  String get coachRequestsIncoming => 'Prośby do Ciebie';

  @override
  String get coachRequestsSent => 'Prośby wysłane przez Ciebie';

  @override
  String coachRequestFrom(String coach) {
    return '$coach chce Cię trenować';
  }

  @override
  String coachRequestTo(String client) {
    return 'Czekamy na odpowiedź: $client';
  }

  @override
  String get coachRequestExists =>
      'Prośba lub współpraca z tą osobą już istnieje';

  @override
  String get coachRequestGone => 'Na tę prośbę już odpowiedziano';

  @override
  String get coachCycle => 'Już trenujesz tę osobę';

  @override
  String get coachMemberNotFound => 'Nikt nie ma takiego ID';

  @override
  String get coachMemberInvalid => 'To nie jest ID użytkownika';

  @override
  String get coachMemberSelf => 'To Twoje własne ID użytkownika';

  @override
  String get coachMemberHasCoach => 'Ta osoba ma już trenera';

  @override
  String get coachOfflineChange => 'Wymaga połączenia. Nic się nie zmieniło.';

  @override
  String get coachGivePlan => 'Przekaż plan';

  @override
  String get coachInvite => 'Zaproś';

  @override
  String get coachInviteLink => 'Link z zaproszeniem';

  @override
  String get coachInviteLinkHint =>
      'Pokaż kod QR albo wyślij link. Kto otworzy go po zalogowaniu i potwierdzi, zostanie Twoim podopiecznym.';

  @override
  String get coachInviteMake => 'Utwórz link z zaproszeniem';

  @override
  String get coachInvitesOpen => 'Aktywne linki';

  @override
  String coachInviteDates(String made, String ends) {
    return 'Utworzono $made · wygasa $ends';
  }

  @override
  String get coachInviteRevoke => 'Unieważnij';

  @override
  String get coachInviteRevoked => 'Link unieważniony';

  @override
  String get coachInviteMember => 'Po ID użytkownika';

  @override
  String get coachInviteMemberHint =>
      'Poproś ćwiczącego o ID użytkownika z jego Profilu. Odpowie na prośbę w aplikacji lub w przeglądarce.';

  @override
  String get coachInviteSend => 'Wyślij prośbę';

  @override
  String get coachInviteSent => 'Wysłano prośbę';

  @override
  String get coachInviteSheetTitle => 'Twój link z zaproszeniem';

  @override
  String coachInviteSheetBody(String day) {
    return 'Działa raz, do $day.';
  }

  @override
  String get coachInviteQr => 'Kod QR linku z zaproszeniem';

  @override
  String get coachNotifications => 'Powiadomienia';

  @override
  String get coachNotificationsEmpty => 'Jeszcze nic';

  @override
  String get coachReadAll => 'Oznacz wszystko jako przeczytane';

  @override
  String coachUnread(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count nieprzeczytanych',
      many: '$count nieprzeczytanych',
      few: '$count nieprzeczytane',
      one: '1 nieprzeczytane',
    );
    return '$_temp0';
  }

  @override
  String get coachSomeone => 'Ktoś';

  @override
  String coachNoteRequest(String who) {
    return '$who wysyła Ci prośbę o współpracę';
  }

  @override
  String coachNoteJoined(String who) {
    return '$who to teraz Twój podopieczny';
  }

  @override
  String coachNoteDeclined(String who) {
    return '$who: Twoja prośba o współpracę została odrzucona';
  }

  @override
  String coachNoteCoachEnded(String who) {
    return '$who kończy współpracę';
  }

  @override
  String coachNoteLeft(String who) {
    return '$who odchodzi ze współpracy';
  }

  @override
  String coachNoteFinished(String who, String title) {
    return '$who: ukończono $title';
  }

  @override
  String coachNoteFinishedRecords(String who, String title, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count rekordów',
      many: '$count rekordów',
      few: '$count rekordy',
      one: '1 rekord',
    );
    return '$who: ukończono $title, $_temp0';
  }

  @override
  String get coachNoteAWorkout => 'trening';

  @override
  String get coachNoteOther => 'Aktualność ze współpracy';

  @override
  String coachPlannedOn(String day) {
    return 'Zaplanowane: $day';
  }

  @override
  String get giveWhat => 'Co';

  @override
  String get giveTo => 'Dla kogo';

  @override
  String get giveProgram => 'Program';

  @override
  String get giveRoutines => 'Rutyny';

  @override
  String get giveFolder => 'Folder';

  @override
  String get giveNoPrograms => 'Nie masz jeszcze własnych programów';

  @override
  String get giveNoRoutines => 'Nie masz jeszcze rutyn';

  @override
  String get giveNoFolders => 'Nie masz jeszcze folderów';

  @override
  String get giveAgainHint =>
      'Każdy podopieczny dostaje własną kopię. Ponowne przekazanie tego samego ją zaktualizuje.';

  @override
  String giveToClients(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Przekaż $count podopiecznym',
      many: 'Przekaż $count podopiecznym',
      few: 'Przekaż $count podopiecznym',
      one: 'Przekaż 1 podopiecznemu',
      zero: 'Wybierz podopiecznych',
    );
    return '$_temp0';
  }

  @override
  String giveDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Przekazano $count podopiecznym',
      many: 'Przekazano $count podopiecznym',
      few: 'Przekazano $count podopiecznym',
      one: 'Przekazano 1 podopiecznemu',
    );
    return '$_temp0';
  }

  @override
  String givePrograms(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count programów',
      many: '$count programów',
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
      other: '$count rutyn',
      many: '$count rutyn',
      few: '$count rutyny',
      one: '1 rutyna',
    );
    return '$_temp0';
  }

  @override
  String giveFolders(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count folderów',
      many: '$count folderów',
      few: '$count foldery',
      one: '1 folder',
    );
    return '$_temp0';
  }

  @override
  String get giveClose => 'Gotowe';

  @override
  String plannedSheetTitle(String day) {
    return 'Plan na: $day';
  }

  @override
  String get plannedStrength => 'Siłowy';

  @override
  String get plannedCardio => 'Cardio';

  @override
  String get plannedRoutine => 'Rutyna';

  @override
  String get plannedNoRoutines =>
      'Podopieczny nie ma rutyn. Przekaż jakąś albo nazwij sesję poniżej.';

  @override
  String get plannedCardioType => 'Typ';

  @override
  String get plannedTitle => 'Tytuł';

  @override
  String get plannedMinutes => 'Minuty';

  @override
  String get plannedRemove => 'Usuń sesję';

  @override
  String get plannedRemoveTitle => 'Usunąć tę sesję?';

  @override
  String get plannedRemoveBody =>
      'Zniknie z tygodnia podopiecznego. Wykonane już treningi zostają.';

  @override
  String get plannedRemoved => 'Usunięto sesję';

  @override
  String get plannedSaved => 'Zapisano sesję';

  @override
  String skipLeftoverTitleOne(String unit, String day, int week) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'Cykl',
      'other': 'Tydzień',
    });
    return '$_temp0 $week: został $day';
  }

  @override
  String skipLeftoverTitleMany(String unit, int week, int count) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'Cykl',
      'other': 'Tydzień',
    });
    return '$_temp0 $week: pozostałe dni: $count';
  }

  @override
  String skipLeftoverBody(String unit, String days, int next) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'cykl',
      'other': 'tydzień',
    });
    return 'Zaczął się nowy tydzień. Zrób teraz $days albo zacznij $_temp0 $next.';
  }

  @override
  String skipLeftoverBodyEnd(String days) {
    return 'Zaczął się nowy tydzień. Zrób teraz $days albo zakończ tutaj program.';
  }

  @override
  String skipLeftoverDo(String day) {
    return 'Zrób $day';
  }

  @override
  String skipLeftoverStart(String unit, int week) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'cykl',
      'other': 'tydzień',
    });
    return 'Zacznij $_temp0 $week';
  }

  @override
  String get skipLeftoverFinish => 'Zakończ program';

  @override
  String get skipLeftoverLater => 'Później';

  @override
  String skipNoticeNext(String unit, String days, String day, int week) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'Cykl',
      'other': 'Tydzień',
    });
    return 'Pominięto: $days. Następnie: $_temp0 $week · $day';
  }

  @override
  String skipNoticeEnd(String days) {
    return 'Pominięto: $days. Program jest ukończony.';
  }

  @override
  String skipNoticeAutoNext(String unit, String days, String day, int week) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'Cykl',
      'other': 'Tydzień',
    });
    return 'Zaczął się nowy tydzień. Pominięto: $days. Następnie: $_temp0 $week · $day';
  }

  @override
  String skipNoticeAutoEnd(String days) {
    return 'Zaczął się nowy tydzień. Pominięto: $days. Program jest ukończony.';
  }

  @override
  String skipNoticeCarriedOn(String unit, String day, int week) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'Cykl',
      'other': 'Tydzień',
    });
    return '$_temp0 $week trwa dalej, teraz $day.';
  }

  @override
  String get skipButton => 'Pomiń';

  @override
  String skipSheetTitle(String day) {
    return 'Pominąć $day?';
  }

  @override
  String get skipThisDay => 'Pomiń ten dzień';

  @override
  String skipRestOfWeek(String unit, int week) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'cykl',
      'other': 'tydzień',
    });
    return 'Pomiń resztę: $_temp0 $week';
  }

  @override
  String skipNextIs(String unit, String day, int week) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'Cykl',
      'other': 'Tydzień',
    });
    return 'Następnie: $_temp0 $week · $day';
  }

  @override
  String get skipEndsProgram => 'To kończy program';

  @override
  String get skipDoAnyway => 'Zrób mimo to';

  @override
  String get daySkipped => 'Pominięte';

  @override
  String skipAnywayNotice(String day) {
    return '$day jest znów następny.';
  }

  @override
  String skipWeekSkipped(int count) {
    return 'pominięte: $count';
  }

  @override
  String get settingsWeekLeftover =>
      'Gdy tydzień kończy się z niezrobionymi dniami';

  @override
  String get settingsWeekLeftoverAsk => 'Pytaj mnie';

  @override
  String get settingsWeekLeftoverAskHint =>
      'Ekran Dzisiaj zapyta, czy zrobić pozostałe dni, czy zacząć następny tydzień.';

  @override
  String get settingsWeekLeftoverCarryOn => 'Kontynuuj';

  @override
  String get settingsWeekLeftoverCarryOnHint =>
      'Idź dalej od miejsca, w którym program stanął: pozostałe dni są pierwsze, bez względu na kalendarz.';

  @override
  String get settingsWeekLeftoverNextWeek => 'Następny tydzień';

  @override
  String get settingsWeekLeftoverNextWeekHint =>
      'Zacznij następny tydzień: pozostałe dni są pomijane, gdy zaczyna się nowy tydzień.';

  @override
  String coachProgramStarts(String name, String day) {
    return '$name · start $day';
  }

  @override
  String coachFeedSkipped(String name, int week, String day, String program) {
    return '$name: pominięto Tydzień $week · $day z programu $program';
  }

  @override
  String cardioPlanZone(String amount, int zone) {
    return '$amount strefa $zone';
  }

  @override
  String cardioPlanZones(String amount, int from, int to) {
    return '$amount strefy $from–$to';
  }

  @override
  String cardioBlocksDone(int done, int total) {
    return 'Bloki: $done z $total';
  }

  @override
  String cardioBlocksShort(int done, int total) {
    return 'bloki $done/$total';
  }

  @override
  String cardioRoundsDone(int done, int total) {
    return 'Rundy: $done z $total';
  }

  @override
  String cardioTimeOf(String done, String total) {
    return '$done z $total';
  }

  @override
  String get summaryIntervals => 'Interwały';

  @override
  String get summaryBlocks => 'Bloki';

  @override
  String get summaryAvgHeart => 'Śr. tętno';

  @override
  String get phaseNotRun => 'Niewykonane';

  @override
  String phaseEditTitle(String phase, String planned) {
    return '$phase · plan $planned';
  }

  @override
  String get phaseHeartField => 'ud./min';

  @override
  String get phaseSave => 'Zapisz';

  @override
  String cardioBlockOf(int block, int blocks) {
    return 'Blok $block z $blocks';
  }

  @override
  String get cardioEndSession => 'Zakończ sesję';

  @override
  String get cardioSkipSession => 'Pomiń sesję';

  @override
  String cardioIntervalsDone(int done, int total) {
    return 'Interwały · rundy $done z $total';
  }

  @override
  String get phaseClear => 'Wyczyść';

  @override
  String get settingsLanguage => 'Język';

  @override
  String get settingsLanguagePhone => 'Jak w telefonie';

  @override
  String get obLanguageTitle => 'Jaki język wybierasz?';

  @override
  String get obLanguageHint => 'Możesz to później zmienić w Profilu.';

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
    return '$first i $last';
  }

  @override
  String heartRateBelow(String bpm) {
    return '<$bpm ud./min';
  }

  @override
  String heartRateFrom(String bpm) {
    return '$bpm+ ud./min';
  }

  @override
  String get heartRateStrap => 'Pas';

  @override
  String get bandYellow => 'Żółta';

  @override
  String get bandOrange => 'Pomarańczowa';

  @override
  String get bandRed => 'Czerwona';

  @override
  String get bandPink => 'Różowa';

  @override
  String get bandPurple => 'Fioletowa';

  @override
  String get bandBlue => 'Niebieska';

  @override
  String get bandGreen => 'Zielona';

  @override
  String get bandBrown => 'Brązowa';

  @override
  String get bandBlack => 'Czarna';

  @override
  String get bandGrey => 'Szara';

  @override
  String get bandOther => 'Guma';

  @override
  String get eqDumbbell => 'Hantle';

  @override
  String get eqAdjustableDumbbells => 'Hantle regulowane';

  @override
  String get eqDumbbellHandles => 'Gryfy do hantli składanych';

  @override
  String get eqBarbell => 'Sztanga';

  @override
  String get eqEzBar => 'Gryf łamany';

  @override
  String get eqTrapBar => 'Trap bar';

  @override
  String get eqSafetySquatBar => 'Gryf Safety Squat';

  @override
  String get eqFixedBarbells => 'Sztangi o stałym ciężarze';

  @override
  String get eqWeightPlates => 'Talerze';

  @override
  String get eqKettlebell => 'Kettlebelle';

  @override
  String get eqMedicineBall => 'Piłka lekarska';

  @override
  String get eqSlamBall => 'Slam ball';

  @override
  String get eqSandbag => 'Worek z piaskiem';

  @override
  String get eqWeightVest => 'Kamizelka obciążeniowa';

  @override
  String get eqDipBelt => 'Pas do podwieszania ciężaru';

  @override
  String get eqAnkleWeights => 'Obciążniki na kostki';

  @override
  String get eqFlatBench => 'Ławka płaska';

  @override
  String get eqAdjustableBench => 'Ławka regulowana';

  @override
  String get eqInclineBench => 'Ławka skośna dodatnia';

  @override
  String get eqDeclineBench => 'Ławka skośna ujemna';

  @override
  String get eqBenchPressStation => 'Ławka do wyciskania';

  @override
  String get eqPreacherBench => 'Modlitewnik';

  @override
  String get eqSquatRack => 'Stojaki do przysiadów';

  @override
  String get eqPowerRack => 'Klatka (power rack)';

  @override
  String get eqSmithMachine => 'Suwnica Smitha';

  @override
  String get eqPullUpBar => 'Drążek';

  @override
  String get eqDipStation => 'Poręcze do dipów';

  @override
  String get eqCaptainsChair => 'Poręcze do unoszenia nóg';

  @override
  String get eqRomanChair => 'Ławka rzymska';

  @override
  String get eqGluteHamDeveloper => 'Ławka GHD';

  @override
  String get eqLandmine => 'Landmine';

  @override
  String get eqPlyoBox => 'Skrzynia plyo';

  @override
  String get eqStepPlatform => 'Step';

  @override
  String get eqDualCable => 'Brama z regulowanymi wyciągami';

  @override
  String get eqCableCrossover => 'Brama wyciągowa';

  @override
  String get eqSingleCable => 'Wyciąg pojedynczy';

  @override
  String get eqLatPulldown => 'Wyciąg górny';

  @override
  String get eqSeatedCableRow => 'Wyciąg dolny do wiosłowania';

  @override
  String get eqRopeAttachment => 'Lina do wyciągu';

  @override
  String get eqStraightBarAttachment => 'Drążek prosty do wyciągu';

  @override
  String get eqVBarAttachment => 'Uchwyt V do wyciągu';

  @override
  String get eqLatBarAttachment => 'Drążek szeroki do wyciągu';

  @override
  String get eqDHandles => 'Uchwyty D';

  @override
  String get eqAnkleStrap => 'Opaska na kostkę';

  @override
  String get eqLegPress => 'Suwnica do nóg';

  @override
  String get eqHackSquat => 'Hack przysiad';

  @override
  String get eqPendulumSquat => 'Pendulum squat';

  @override
  String get eqBeltSquat => 'Belt squat';

  @override
  String get eqLegExtension => 'Prostowanie nóg';

  @override
  String get eqSeatedLegCurl => 'Uginanie nóg siedząc';

  @override
  String get eqLyingLegCurl => 'Uginanie nóg leżąc';

  @override
  String get eqStandingLegCurl => 'Uginanie nóg stojąc';

  @override
  String get eqHipAbductor => 'Maszyna na odwodziciele';

  @override
  String get eqHipAdductor => 'Maszyna na przywodziciele';

  @override
  String get eqHipThrustMachine => 'Maszyna do hip thrustów';

  @override
  String get eqGluteKickback => 'Maszyna do odwodzenia nogi w tył';

  @override
  String get eqStandingCalfRaise => 'Wspięcia na palce stojąc';

  @override
  String get eqSeatedCalfRaise => 'Wspięcia na palce siedząc';

  @override
  String get eqChestPress => 'Wyciskanie na klatkę';

  @override
  String get eqInclineChestPress => 'Wyciskanie na klatkę w skosie';

  @override
  String get eqPecDeck => 'Butterfly / odwrotny butterfly';

  @override
  String get eqShoulderPress => 'Wyciskanie na barki';

  @override
  String get eqLateralRaiseMachine => 'Maszyna do unoszenia bokiem';

  @override
  String get eqRowMachine => 'Maszyna do wiosłowania z podparciem';

  @override
  String get eqTBarRow => 'Wiosłowanie T-bar';

  @override
  String get eqPulldownMachine => 'Ściąganie z wolnym obciążeniem';

  @override
  String get eqPulloverMachine => 'Maszyna do pullovera';

  @override
  String get eqAssistedPullUp => 'Podciąganie / dipy ze wspomaganiem';

  @override
  String get eqBicepCurlMachine => 'Maszyna na biceps';

  @override
  String get eqTricepsMachine => 'Maszyna na triceps / dipy';

  @override
  String get eqBackExtension => 'Maszyna do prostowania tułowia';

  @override
  String get eqReverseHyper => 'Reverse hyper';

  @override
  String get eqAbCrunchMachine => 'Maszyna na brzuch';

  @override
  String get eqRotaryTorso => 'Maszyna do skrętów tułowia';

  @override
  String get eqResistanceBands => 'Gumy oporowe';

  @override
  String get eqLoopBands => 'Gumy pętlowe';

  @override
  String get eqPullUpBands => 'Gumy do podciągania';

  @override
  String get eqSuspensionTrainer => 'Taśmy TRX';

  @override
  String get eqRings => 'Kółka gimnastyczne';

  @override
  String get eqTreadmill => 'Bieżnia';

  @override
  String get eqRowingMachine => 'Wioślarz';

  @override
  String get eqStationaryBike => 'Rower stacjonarny';

  @override
  String get eqRecumbentBike => 'Rower poziomy';

  @override
  String get eqSpinBike => 'Rower spinningowy';

  @override
  String get eqAirBike => 'Air bike';

  @override
  String get eqElliptical => 'Orbitrek';

  @override
  String get eqStairClimber => 'Schody';

  @override
  String get eqSkiErg => 'Ski erg';

  @override
  String get eqArmErgometer => 'Ergometr ręczny';

  @override
  String get eqJumpRope => 'Skakanka';

  @override
  String get eqPool => 'Basen';

  @override
  String get eqAbWheel => 'Kółko do brzucha';

  @override
  String get eqStabilityBall => 'Piłka gimnastyczna';

  @override
  String get eqBosu => 'Piłka BOSU';

  @override
  String get eqFoamRoller => 'Wałek do rolowania';

  @override
  String get eqExerciseMat => 'Mata do ćwiczeń';

  @override
  String get eqSled => 'Sanie do pchania';

  @override
  String get eqBattleRopes => 'Liny treningowe';

  @override
  String get eqClimbingRope => 'Lina do wspinania';

  @override
  String get eqStretchingStrap => 'Pasek do rozciągania';

  @override
  String get eqParallettes => 'Paraletki';

  @override
  String get eqHandGripper => 'Ściskacz do dłoni';

  @override
  String get eqWristRoller => 'Wałek do nadgarstków';

  @override
  String get eqTire => 'Opona';

  @override
  String get eqSledgehammer => 'Młot';

  @override
  String get permCamera =>
      'Rób zdjęcia postępów i własnych ćwiczeń. Zostają na tym iPhonie i nigdy nie są wysyłane.';

  @override
  String get permPhotos =>
      'Wybieraj zdjęcia postępów i własnych ćwiczeń. Zostają na tym iPhonie i nigdy nie są wysyłane.';

  @override
  String get permHealthRead =>
      'Odczyt masy ciała, tkanki tłuszczowej i beztłuszczowej masy ciała, żeby pokazać ich trend (zostają na tym iPhonie), import treningów z innych aplikacji wraz z tętnem oraz odczyt snu, tętna, zmienności rytmu serca, częstości oddechu, tlenu we krwi, temperatury nadgarstka, kroków, aktywnej energii i VO2 max, żeby ocenić sen i stopień regeneracji. Jeśli się zalogujesz, zaimportowane treningi synchronizują się z Twoim kontem; dane o śnie, sercu i aktywności tylko wtedy, gdy to włączysz.';

  @override
  String get permHealthWrite =>
      'Zapis ukończonych treningów, wraz z trasą aktywności śledzonej przez GPS, masy ciała i tkanki tłuszczowej w Apple Health.';

  @override
  String get permLocation =>
      'Pomiar dystansu i rysowanie trasy biegu, spaceru, przejażdżki lub wędrówki, które chcesz śledzić przez GPS. Lokalizacja jest odczytywana tylko podczas nagrywania tej sesji. Trasa nie jest wysyłana na nasz serwer; może zostać zapisana w Apple Health.';

  @override
  String get permLocationAlways =>
      'Sore Today nigdy nie prosi o stały dostęp do lokalizacji. Odczytuje ją tylko podczas nagrywania aktywności, którą chcesz śledzić przez GPS, także przy zablokowanym ekranie.';

  @override
  String get permBluetooth =>
      'Odczyt tętna z pasa piersiowego lub opaski na ramię podczas treningów.';

  @override
  String get permWatchHealthRead => 'Pokazywanie tętna podczas treningu.';

  @override
  String get permWatchHealthWrite =>
      'Zapis treningów z tętnem, kaloriami, dystansem i trasami w Apple Health.';

  @override
  String get permWatchLocation =>
      'Zapis trasy, dystansu i tempa biegów, przejażdżek, wędrówek i pływania na zewnątrz.';

  @override
  String get healthPrivacyTitle => 'Jak Sore Today używa danych zdrowotnych';

  @override
  String get healthPrivacyReads =>
      'Odczytuje sen, tętno, tętno spoczynkowe, zmienność rytmu serca, oddech, tlen we krwi, temperaturę skóry, kroki, aktywną energię, VO2 max, masę ciała, tkankę tłuszczową, beztłuszczową masę ciała i treningi z innych aplikacji, żeby pokazać Twoją gotowość, regenerację, ciało i trening.';

  @override
  String get healthPrivacyWrites =>
      'Zapisuje ukończone treningi, wraz z dystansem i trasą, oraz zapisaną przez Ciebie masę ciała i tkankę tłuszczową.';

  @override
  String get healthPrivacyAccount =>
      'Bez konta wszystko zostaje na tym telefonie. Z kontem treningi z innych aplikacji synchronizują się razem z Twoim treningiem, a dane o śnie, sercu i aktywności tylko wtedy, gdy włączysz Synchronizuj dane zdrowotne. Masa ciała, tkanka tłuszczowa i beztłuszczowa masa ciała odczytane z Health Connect nigdy nie opuszczają tego telefonu.';

  @override
  String get healthPrivacyNever =>
      'Dane nigdy nie są sprzedawane ani używane do reklam.';

  @override
  String get healthPrivacyOpen => 'Przeczytaj politykę prywatności';

  @override
  String get healthPrivacyClose => 'Zamknij';

  @override
  String get waWarmupsDone => 'Rozgrzewka zrobiona';

  @override
  String get waSkipSet => 'Pomiń serię';

  @override
  String get waAddSet => 'Dodaj serię';

  @override
  String get waChangeExercise => 'Zmień ćwiczenie';

  @override
  String get waSkipExercise => 'Pomiń ćwiczenie';

  @override
  String get waCompleteExercise => 'Ukończ ćwiczenie';

  @override
  String get waEffort => 'Wysiłek';

  @override
  String get waEndWorkout => 'Zakończ trening';

  @override
  String get waNotes => 'Notatki';

  @override
  String get waMoreOnIphone => 'Więcej na iPhonie';

  @override
  String get waChange => 'Zmień';

  @override
  String get waRepsInReserve => 'Powtórzenia w zapasie';

  @override
  String get waDone => 'Gotowe';

  @override
  String get waSaved => 'Zapisano';

  @override
  String waSavedKm(String km) {
    return 'Zapisano · $km km';
  }

  @override
  String waStartingNow(String name) {
    return 'Zaczyna się: $name';
  }

  @override
  String waNextIn(String phase) {
    return '$phase za';
  }

  @override
  String get waAboveRange => 'Powyżej zakresu · zwolnij';

  @override
  String get waBelowRange => 'Poniżej zakresu · przyspiesz';

  @override
  String waAboveZone(String zone) {
    return 'Powyżej strefy $zone · zwolnij';
  }

  @override
  String waBelowZone(String zone) {
    return 'Poniżej strefy $zone · przyspiesz';
  }

  @override
  String get waGoalReached => 'Cel osiągnięty · kontynuuj lub zakończ';

  @override
  String get waPausedOnIphone => 'Wstrzymano na iPhonie';

  @override
  String get waResumed => 'Wznowiono';

  @override
  String get waPaused => 'Wstrzymano';

  @override
  String waOf(String index, String count) {
    return '$index z $count';
  }

  @override
  String get waStillGoing => 'Jeszcze trenujesz?';

  @override
  String get waNothingLogged => 'Od dłuższej chwili nic nie zapisano.';

  @override
  String get waIphoneUnreachable => 'iPhone nieosiągalny.';

  @override
  String get waKeepGoing => 'Kontynuuj';

  @override
  String get waStopOnWatch => 'Zatrzymaj na zegarku';

  @override
  String get waStopSavesNothing =>
      'Zatrzymanie na zegarku nic nie zapisze w Zdrowiu.';

  @override
  String get waNotConnected => 'iPhone niepołączony';

  @override
  String get waNotConnectedKept =>
      'iPhone niepołączony. Serie zostają na zegarku.';

  @override
  String waZone(String zone) {
    return 'Strefa $zone';
  }

  @override
  String waZoneShort(String zone) {
    return 'S$zone';
  }

  @override
  String get waInRange => 'W zakresie';

  @override
  String get waBelow => 'Poniżej · przyspiesz';

  @override
  String get waAbove => 'Powyżej · zwolnij';

  @override
  String get waSuggestedSame => 'Proponowane · jak ostatnio';

  @override
  String get waSuggestedOnly => 'Proponowane · brak ostatniego';

  @override
  String get waSuggested => 'Proponowane';

  @override
  String get waLastTime => 'Ostatnio';

  @override
  String get waEnteredOnPhone => 'Wpisane na telefonie';

  @override
  String get waEnteredOther => 'Inne';

  @override
  String get waEnteredShowOthers =>
      'Wpisane na telefonie. Pokaż proponowane i ostatnie';

  @override
  String get waUsePhone => 'Użyj tego z telefonu';

  @override
  String get waExercises => 'Ćwiczenia';

  @override
  String waLast(String values) {
    return 'Ostatnio $values';
  }

  @override
  String get waElapsed => 'Upłynęło';

  @override
  String get waVolume => 'Objętość';

  @override
  String get waSets => 'Serie';

  @override
  String get waHeartRate => 'Tętno';

  @override
  String waHeartRateFrom(String source) {
    return 'Tętno · $source';
  }

  @override
  String get waBackToSet => 'Wróć do serii';

  @override
  String get waReps => 'Powtórzenia';

  @override
  String get waWeight => 'Ciężar';

  @override
  String get waLoad => 'Obciążenie';

  @override
  String get waStopAlert => 'Obróć koronkę lub dotknij, by zatrzymać';

  @override
  String get waTimeInZone => 'Czas w strefie';

  @override
  String get waNextSegment => 'Następny odcinek';

  @override
  String get waLeft => 'Zostało';

  @override
  String get waDistance => 'Dystans';

  @override
  String get waPace => 'Tempo';

  @override
  String get waAvgHeartRate => 'Śr. tętno';

  @override
  String get waTarget => 'Cel';

  @override
  String get waPlan => 'Plan';

  @override
  String get waResume => 'Wznów';

  @override
  String get waPause => 'Pauza';

  @override
  String get waLockWater => 'Blokada wody';

  @override
  String get waZoneAlerts => 'Alerty stref';

  @override
  String get waEnd => 'Zakończ';

  @override
  String get waSkip => 'Pomiń';

  @override
  String waNextIs(String name) {
    return 'Następnie: $name';
  }

  @override
  String get waNothingNext => 'To już koniec · ostatnia seria zrobiona';

  @override
  String get waStartingOnIphone => 'Zaczyna się na iPhonie…';

  @override
  String get waWorkout => 'Trening';

  @override
  String get waOpenOnIphone => 'Otwórz na iPhonie';

  @override
  String get waFollow => 'Śledź na zegarku';

  @override
  String get waStart => 'Start';

  @override
  String get waIphoneAway => 'iPhone daleko · synchronizacja później';

  @override
  String get waNeedsIphone => 'Wymaga iPhone’a';

  @override
  String get waNoProgramDay => 'Brak dnia programu do rozpoczęcia.';

  @override
  String get waStartOnIphone =>
      'Zacznij trening na iPhonie, a otworzy się tutaj.';

  @override
  String get waOpenApp => 'Otwórz Sore Today na iPhonie.';

  @override
  String get waComesFromIphone => 'Trening pochodzi z iPhone’a.';

  @override
  String get waNext => 'Dalej';

  @override
  String waSetCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count serii',
      many: '$count serii',
      few: '$count serie',
      one: '1 seria',
    );
    return '$_temp0';
  }

  @override
  String waExerciseCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ćwiczeń',
      many: '$count ćwiczeń',
      few: '$count ćwiczenia',
      one: '1 ćwiczenie',
    );
    return '$_temp0';
  }

  @override
  String waSegmentCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count odcinków',
      many: '$count odcinków',
      few: '$count odcinki',
      one: '1 odcinek',
    );
    return '$_temp0';
  }

  @override
  String get waTime => 'Czas';

  @override
  String get waFinishWorkout => 'Zakończ trening';

  @override
  String get waDiscard => 'Odrzuć';

  @override
  String get waFinishOffline =>
      'iPhone niepołączony: Zakończ zapisze trening w Zdrowiu tutaj; iPhone dostanie go po otwarciu aplikacji.';

  @override
  String get waDiscardQuestion => 'Odrzucić ten trening?';

  @override
  String get waDiscardWorkout => 'Odrzuć trening';

  @override
  String get waKeepIt => 'Zachowaj';

  @override
  String get waDiscardNote => 'Nic nie zapisze się w Zdrowiu ani na iPhonie.';

  @override
  String get waWhere => 'Gdzie';

  @override
  String get waPool => 'Basen';

  @override
  String get waOpenWater => 'Wody otwarte';

  @override
  String get waOutdoor => 'Na zewnątrz';

  @override
  String get waIndoor => 'W środku';

  @override
  String get waHowDidItFeel => 'Jak poszło?';

  @override
  String get waCardioDone => 'Cardio zrobione';

  @override
  String get waCardio => 'Cardio';

  @override
  String waMinutesShort(String count) {
    return '${count}m';
  }

  @override
  String get waPhaseWarmup => 'Rozgrzewka';

  @override
  String get waPhaseWork => 'Praca';

  @override
  String get waPhaseRest => 'Przerwa';

  @override
  String get waPhaseCooldown => 'Schłodzenie';

  @override
  String get waPhaseSteady => 'Równo';

  @override
  String waWeek(String week) {
    return 'Tydzień $week';
  }

  @override
  String waSetNumber(String index, String count) {
    return 'Seria $index/$count';
  }

  @override
  String waWarmupNumber(String index, String count) {
    return 'Rozgrzewka $index/$count';
  }

  @override
  String waWarmupNumberShort(String index, String count) {
    return 'R$index/$count';
  }

  @override
  String get waBodyweight => 'MW';

  @override
  String get waTypeSet => 'Seria';

  @override
  String get waTypeWarmup => 'Rozgrzewka';

  @override
  String get waTypeDrop => 'Drop set';

  @override
  String get waTypePartial => 'Częściowe';

  @override
  String get waTypeHold => 'Przytrzymanie';

  @override
  String get waTypeMyoRep => 'Myo-rep';

  @override
  String get waTypeExtra => 'Dodatkowa seria';

  @override
  String waSetOf(String kind, String index, String count) {
    return '$kind $index z $count';
  }

  @override
  String waBpm(String bpm) {
    return '$bpm ud./min';
  }

  @override
  String waBpmUpTo(String bpm) {
    return 'Do $bpm ud./min';
  }

  @override
  String waBpmFrom(String bpm) {
    return 'Od $bpm ud./min';
  }

  @override
  String get waTalkFull => 'Możesz mówić pełnymi zdaniami';

  @override
  String get waTalkShort => 'Możesz mówić krótkimi zdaniami';

  @override
  String get waTalkFew => 'Tylko kilka słów naraz';

  @override
  String get waTalkNone => 'Za ciężko, żeby rozmawiać';

  @override
  String waRound(String round, String rounds) {
    return 'Runda $round z $rounds';
  }

  @override
  String get waToday => 'Dzisiaj';

  @override
  String waTodayIs(String name) {
    return 'Dzisiaj: $name';
  }

  @override
  String get waNothingPlanned => 'Brak treningu w planie';

  @override
  String get waWidgetAbout =>
      'Dzisiejszy trening albo seria i przerwa z trwającego.';

  @override
  String waRestOver(String detail) {
    return 'Koniec przerwy · $detail';
  }

  @override
  String get waNotUpdating => 'Brak aktualizacji · Otwórz aplikację';

  @override
  String get waSwapOriginal => 'Ćwiczenie z planu';

  @override
  String get waSwapPlanned => 'W planie';

  @override
  String get waSwapElsewhere => 'Inny sprzęt';

  @override
  String get waSwapSameMuscle => 'Ten sam mięsień';
}
