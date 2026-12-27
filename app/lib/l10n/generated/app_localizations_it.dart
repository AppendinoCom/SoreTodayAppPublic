// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Italian (`it`).
class AppLocalizationsIt extends AppLocalizations {
  AppLocalizationsIt([String locale = 'it']) : super(locale);

  @override
  String get appName => 'Sore Today';

  @override
  String get ppSearchHint => 'Cerca per nome';

  @override
  String ppCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count piani',
      one: '1 piano',
    );
    return '$_temp0';
  }

  @override
  String ppShowResults(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Mostra $count piani',
      one: 'Mostra 1 piano',
      zero: 'Nessun piano adatto',
    );
    return '$_temp0';
  }

  @override
  String get ppType => 'Tipo';

  @override
  String get ppTypePrograms => 'Programmi';

  @override
  String get ppTypeOneMuscle => 'Un gruppo muscolare';

  @override
  String get ppTypeRoutines => 'Schede';

  @override
  String get ppDays => 'Giorni a settimana';

  @override
  String ppDaysOf(String days) {
    return '$days giorni a settimana';
  }

  @override
  String ppOr(String first, String last) {
    return '$first o $last';
  }

  @override
  String get ppFor => 'Per chi è';

  @override
  String get ppForAnyone => 'Tutti';

  @override
  String get ppForWomen => 'Donne';

  @override
  String get ppForMen => 'Uomini';

  @override
  String get ppMadeForWomen => 'Per donne';

  @override
  String get ppMadeForMen => 'Per uomini';

  @override
  String get ppAllLevels => 'Tutti i livelli';

  @override
  String ppLevelRange(String from, String to) {
    return 'da $from a $to';
  }

  @override
  String get ppNothingTitle => 'Nessun piano soddisfa tutto questo';

  @override
  String ppNothingLeaveOut(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Togli uno di questi filtri:',
      one: 'Togli questo filtro:',
    );
    return '$_temp0';
  }

  @override
  String get ppNothingMore => 'Prova un altro nome o meno filtri.';

  @override
  String get ppInRoutines => 'Tra le tue schede';

  @override
  String get ppFolderOwned =>
      'Hai già delle schede di questa cartella. Se la aggiungi di nuovo si crea una copia e le tue restano come sono.';

  @override
  String get ppPlanOwned =>
      'Lo hai già. Se lo aggiungi di nuovo si crea una copia e il tuo resta com’è.';

  @override
  String ppAddFolder(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Aggiungi cartella con $count schede',
      one: 'Aggiungi cartella con 1 scheda',
    );
    return '$_temp0';
  }

  @override
  String get ppFolderLoadFailed => 'Impossibile leggere questa cartella.';

  @override
  String get ppAddCopy => 'Aggiungi un’altra copia';

  @override
  String ppAddRoutine(String name) {
    return 'Aggiungi $name';
  }

  @override
  String bpDaysPerWeek(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count giorni a settimana',
      one: '1 giorno a settimana',
    );
    return '$_temp0';
  }

  @override
  String bpDaysPerWeekRange(int fewest, int most) {
    return '$fewest–$most giorni a settimana';
  }

  @override
  String get bpOwned => 'Tra i tuoi programmi';

  @override
  String get bpOwnedNote =>
      'Hai già questo programma. La tua copia conserva settimane, cicli e allenamenti.';

  @override
  String get bpStart => 'Inizia programma';

  @override
  String get bpOpen => 'Apri il mio programma';

  @override
  String bpWeekOf(String unit, int week, String label) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'Ciclo',
      'other': 'Settimana',
    });
    return '$_temp0 $week · $label';
  }

  @override
  String get bpLoadFailed => 'Impossibile leggere questo programma.';

  @override
  String get weekPlanTitle => 'Piano settimanale';

  @override
  String get weekThisWeek => 'Questa settimana';

  @override
  String get weekEdit => 'Modifica piano';

  @override
  String get weekRestDay => 'Giorno di riposo';

  @override
  String get weekToday => 'Oggi';

  @override
  String get weekStart => 'Inizia';

  @override
  String weekStartRoutine(String routine) {
    return 'Inizia $routine';
  }

  @override
  String get weekDone => 'Fatto';

  @override
  String get weekDoneToday => 'Fatto oggi';

  @override
  String weekMovedFrom(String day) {
    return 'Spostato da $day';
  }

  @override
  String weekMovedTo(String day) {
    return 'Spostato a $day';
  }

  @override
  String get weekMove => 'Sposta a un altro giorno';

  @override
  String weekMoveTitle(String routine) {
    return 'Sposta $routine a';
  }

  @override
  String get weekMoveHere => 'Sposta qui un allenamento';

  @override
  String get weekMoveHereTitle => 'Quale allenamento?';

  @override
  String get weekMoveHint => 'Cambia solo questa settimana';

  @override
  String get weekUndoMoves => 'Annulla gli spostamenti della settimana';

  @override
  String get weekPlanYourWeek => 'Pianifica la settimana';

  @override
  String get weekPlanYourWeekHint =>
      'Assegna una scheda a ogni giorno di allenamento e Oggi saprà cosa ti aspetta.';

  @override
  String get weekEditorHint =>
      'Scegli una scheda per ogni giorno in cui ti alleni; gli altri sono giorni di riposo. Se sposti un allenamento da Oggi, cambia solo quella settimana.';

  @override
  String get weekProgramNote =>
      'Ora segui un programma, quindi Oggi mostra i suoi giorni. Il piano settimanale torna attivo quando non c’è un programma in corso o il tuo è in pausa.';

  @override
  String weekTrainingDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count giorni di allenamento a settimana',
      one: '1 giorno di allenamento a settimana',
      zero: 'Ancora nessun giorno di allenamento',
    );
    return '$_temp0';
  }

  @override
  String get weekRoutines => 'Le tue schede';

  @override
  String get weekNoRoutines =>
      'Prima crea una scheda: il piano settimanale si basa sulle tue schede.';

  @override
  String get bodyTitle => 'Peso corporeo';

  @override
  String get bodyLatest => 'Ultimo';

  @override
  String get bodyLog => 'Registra peso';

  @override
  String get bodyLogFirst => 'Registra il tuo peso corporeo';

  @override
  String get bodyLogFirstHint => 'Seguilo nel tempo e verso un obiettivo';

  @override
  String get bodyNewTitle => 'Nuova pesata';

  @override
  String get bodyEditTitle => 'Modifica pesata';

  @override
  String bodyWeightField(String unit) {
    return 'Peso ($unit)';
  }

  @override
  String get bodyDate => 'Data';

  @override
  String get bodyInvalid => 'Inserisci un peso';

  @override
  String get bodyReplaces => 'Sostituisce la pesata di quel giorno.';

  @override
  String get bodySave => 'Salva';

  @override
  String get bodyDelete => 'Elimina pesata';

  @override
  String get bodyDeleted => 'Pesata eliminata';

  @override
  String get bodyHistory => 'Pesate';

  @override
  String get bodyEmpty => 'Ancora nessuna pesata.';

  @override
  String get bodyChartNeedsTwo => 'Il grafico compare dopo la seconda pesata.';

  @override
  String get bodyToday => 'Oggi';

  @override
  String get bodyYesterday => 'Ieri';

  @override
  String get bodyGoalTitle => 'Peso obiettivo';

  @override
  String get bodyGoalHint =>
      'I cambiamenti verso l’obiettivo sono in verde, quelli in direzione opposta in ambra.';

  @override
  String get bodyGoalNone => 'Nessun obiettivo';

  @override
  String bodyGoalIs(String weight) {
    return 'Obiettivo $weight';
  }

  @override
  String bodyGoalLeft(String amount) {
    return 'mancano $amount';
  }

  @override
  String get bodyGoalReached => 'raggiunto';

  @override
  String get bodyGoalClear => 'Rimuovi obiettivo';

  @override
  String get bodyAreaTitle => 'Corpo';

  @override
  String get bodyTabWeight => 'Peso';

  @override
  String get bodyTabMeasurements => 'Misure';

  @override
  String get bodyTabPhotos => 'Foto';

  @override
  String get measureBodyFat => 'Grasso corporeo';

  @override
  String get measureNeck => 'Collo';

  @override
  String get measureShoulders => 'Spalle';

  @override
  String get measureChest => 'Petto';

  @override
  String get measureWaist => 'Vita';

  @override
  String get measureHips => 'Fianchi';

  @override
  String get measureBicepsLeft => 'Bicipite sinistro';

  @override
  String get measureBicepsRight => 'Bicipite destro';

  @override
  String get measureForearmLeft => 'Avambraccio sinistro';

  @override
  String get measureForearmRight => 'Avambraccio destro';

  @override
  String get measureThighLeft => 'Coscia sinistra';

  @override
  String get measureThighRight => 'Coscia destra';

  @override
  String get measureCalfLeft => 'Polpaccio sinistro';

  @override
  String get measureCalfRight => 'Polpaccio destro';

  @override
  String get measureLog => 'Registra misure';

  @override
  String get measureNewTitle => 'Nuove misure';

  @override
  String get measureNewHint =>
      'Compila ciò che hai misurato; lascia vuoto il resto.';

  @override
  String get measureEditTitle => 'Modifica misura';

  @override
  String get measureEmpty =>
      'Ancora nessuna misura. Misurati ogni tanto per vedere come cambia il tuo corpo.';

  @override
  String get measureNever => 'Non misurato';

  @override
  String get measureInvalid => 'Inserisci un valore plausibile';

  @override
  String get measureReplaces => 'Sostituisce quanto registrato quel giorno.';

  @override
  String get measureDelete => 'Elimina misura';

  @override
  String get measureDeleted => 'Misura eliminata';

  @override
  String get measureHistory => 'Cronologia';

  @override
  String get measureChartNeedsTwo =>
      'Il grafico compare dopo la seconda misura.';

  @override
  String get photoAdd => 'Aggiungi foto';

  @override
  String get photoTake => 'Scatta una foto';

  @override
  String get photoPick => 'Scegli dalla libreria';

  @override
  String get photoPrivacy =>
      'Le foto dei progressi restano su questo telefono. Non vengono mai caricate, sincronizzate o incluse nei backup e nelle esportazioni di questa app.';

  @override
  String get photoEmpty =>
      'Ancora nessuna foto dei progressi. Scattane una ogni poche settimane, con la stessa luce e la stessa posa.';

  @override
  String get photoPoseFront => 'Fronte';

  @override
  String get photoPoseSide => 'Lato';

  @override
  String get photoPoseBack => 'Retro';

  @override
  String get photoPoseNone => 'Nessuna posa';

  @override
  String get photoPose => 'Posa';

  @override
  String get photoNewTitle => 'Nuova foto dei progressi';

  @override
  String get photoEditTitle => 'Foto';

  @override
  String get photoCompare => 'Confronta';

  @override
  String get photoCompareNeedsTwo =>
      'Aggiungi foto di due giorni diversi per confrontarle.';

  @override
  String get photoDelete => 'Elimina foto';

  @override
  String get photoDeleteConfirm =>
      'Eliminare questa foto dal telefono? L’operazione non può essere annullata.';

  @override
  String get photoCancel => 'Annulla';

  @override
  String get photoDeleted => 'Foto eliminata';

  @override
  String get photoFailed =>
      'Impossibile aggiungere la foto. Consenti l’accesso alla fotocamera o alle foto nelle impostazioni del telefono.';

  @override
  String get healthAppleHealth => 'Apple Health';

  @override
  String get healthConnect => 'Health Connect';

  @override
  String healthSync(String store) {
    return 'Sincronizza con $store';
  }

  @override
  String get healthUnavailable => 'Non disponibile su questo dispositivo.';

  @override
  String get healthNeedsInstall =>
      'Installa o aggiorna Health Connect per usarlo.';

  @override
  String healthDenied(String store) {
    return 'Accesso non concesso. Puoi consentirlo in $store.';
  }

  @override
  String get wellnessAllow => 'Consenti dati su sonno e cuore';

  @override
  String get wellnessAllowHint =>
      'Sonno, HRV, frequenza cardiaca, respiro, SpO₂, temperatura. Sola lettura.';

  @override
  String get wellnessDelete => 'Elimina dati Benessere';

  @override
  String wellnessDeleteHint(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count giorni salvati',
      one: '1 giorno salvato',
      zero: 'Niente di salvato',
    );
    return '$_temp0';
  }

  @override
  String get wellnessDeleteTitle => 'Eliminare i dati Benessere?';

  @override
  String wellnessDeleteBody(String store) {
    return 'Rimuove da questo telefono tutte le notti e i check-in salvati e, se usi la sincronizzazione, anche dal tuo account. Allenamenti e peso corporeo restano. $store conserva i propri dati.';
  }

  @override
  String hbUse(String store) {
    return 'Usa $store';
  }

  @override
  String hbUseSub(String store) {
    return 'Leggi il tuo peso da $store o registralo qui';
  }

  @override
  String hbOffer(String store) {
    return 'Hai una bilancia o un’altra app che salva in $store? Leggi da lì peso, grasso corporeo e massa magra. Restano su questo telefono.';
  }

  @override
  String hbOn(String store) {
    return 'Peso, grasso corporeo e massa magra arrivano da $store e restano su questo telefono. Se registri un peso qui, per quel giorno vale questo.';
  }

  @override
  String hbNothing(String store) {
    return 'Non è arrivato nulla da $store. Se il tuo peso è lì, controlla che Sore Today possa leggerlo: nell’app Salute, il tuo profilo, poi App.';
  }

  @override
  String hbNothingAndroid(String store) {
    return 'Non è arrivato nulla da $store. Se il tuo peso è lì, controlla che Sore Today possa leggerlo nelle autorizzazioni app di $store.';
  }

  @override
  String hbNothingSub(String store) {
    return 'Ancora nulla in $store. Registra il peso qui';
  }

  @override
  String hbFailed(String store) {
    return 'Impossibile aprire $store';
  }

  @override
  String hbFrom(String store) {
    return '$store';
  }

  @override
  String hbSheetFromStore(String store) {
    return 'Questo peso viene da $store; modificalo o eliminalo lì. Un peso salvato qui prende il suo posto per questo giorno.';
  }

  @override
  String hbStop(String store) {
    return 'Smetti di leggere da $store';
  }

  @override
  String get hbComposition => 'Composizione corporea';

  @override
  String get hbBodyFat => 'Grasso corporeo';

  @override
  String get hbLeanMass => 'Massa magra';

  @override
  String get hbFatMass => 'Massa grassa';

  @override
  String get hbFatMassHint =>
      'Peso per percentuale di grasso, nei giorni che hanno entrambi.';

  @override
  String hbChangeSince(String change, String day) {
    return '$change dal $day';
  }

  @override
  String hbNoneRecent(String day) {
    return '$day · nessuna negli ultimi 3 mesi';
  }

  @override
  String get hbReadAll => 'Rileggi tutto';

  @override
  String hbReadingNow(String store) {
    return 'Lettura da $store…';
  }

  @override
  String get hbReadJustNow => 'Aggiornato ora';

  @override
  String get hbReadUnderMinute => 'Ultima lettura meno di un minuto fa';

  @override
  String hbReadMinutesAgo(int minutes) {
    return 'Ultima lettura $minutes min fa';
  }

  @override
  String hbReadHoursAgo(int hours) {
    return 'Ultima lettura $hours h fa';
  }

  @override
  String hbReadOn(String day) {
    return 'Ultima lettura: $day';
  }

  @override
  String hbReadNothingNew(String store) {
    return 'Niente di nuovo in $store';
  }

  @override
  String hbReadNew(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count nuove letture',
      one: '1 nuova lettura',
    );
    return '$_temp0';
  }

  @override
  String hbReadFailed(String store) {
    return 'Lettura da $store non riuscita. Trascina giù per riprovare.';
  }

  @override
  String get hbSumWeight => 'Peso';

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
    return '$count esclusi perché improbabili';
  }

  @override
  String hbSumTitle(String store, String parts) {
    return 'Letto da $store: $parts';
  }

  @override
  String get remindGroup => 'Piano e promemoria';

  @override
  String get remindWeekPlanHint => 'Una scheda per ogni giorno di allenamento';

  @override
  String get remindWorkout => 'Promemoria allenamento';

  @override
  String get remindWorkoutHint =>
      'Nei giorni con un allenamento previsto e non ancora iniziato';

  @override
  String get remindTime => 'Ora del promemoria';

  @override
  String get remindDenied =>
      'Le notifiche sono disattivate per Sore Today. Consentile nelle impostazioni di sistema.';

  @override
  String get remindTitle => 'È ora di allenarsi';

  @override
  String get remindBody => 'Oggi è previsto un allenamento.';

  @override
  String get remindKeepAwake => 'Mantieni lo schermo acceso';

  @override
  String get ciRemindTitle => 'Check-in del mattino';

  @override
  String get ciRemindBody => 'Come ti senti oggi? Tre domande veloci.';

  @override
  String get ciRemindRow => 'Promemoria check-in';

  @override
  String ciRemindAt(String time) {
    return 'Ricordamelo alle $time';
  }

  @override
  String get ciRemindHint =>
      'Una notifica finché il check-in di oggi è da fare.';

  @override
  String get ciRemindNeedsCheckIn =>
      'Arriva solo se il check-in giornaliero è attivo.';

  @override
  String get remindKeepAwakeHint => 'Mentre un allenamento è aperto';

  @override
  String get rtFreeWorkout => 'Allenamento libero';

  @override
  String get rtEmptyWorkoutTitle => 'Aggiungi il primo esercizio';

  @override
  String get rtEmptyWorkoutBody =>
      'Oggi allena ciò che vuoi. Alla fine puoi salvarlo come scheda.';

  @override
  String get rtReorderExercises => 'Riordina esercizi';

  @override
  String get rtReorder => 'Riordina';

  @override
  String get rtReorderHint => 'Trascina un esercizio dove vuoi.';

  @override
  String get rtDiscardWorkout => 'Scarta allenamento';

  @override
  String get workoutPause => 'Metti in pausa';

  @override
  String get workoutResumeAction => 'Riprendi allenamento';

  @override
  String get workoutPaused => 'In pausa';

  @override
  String get workoutPausedBody =>
      'Il cronometro dell’allenamento e il timer di riposo sono fermi.';

  @override
  String get workoutResume => 'Riprendi';

  @override
  String get rtDiscardWorkoutTitle => 'Scartare questo allenamento?';

  @override
  String get rtDiscardWorkoutBody =>
      'Tutto ciò che vi è registrato verrà eliminato.';

  @override
  String get rtSaveAsRoutine => 'Salva come scheda';

  @override
  String get rtRoutineSaved => 'Salvato tra le tue schede';

  @override
  String get rtUpdateRoutine => 'Aggiorna scheda';

  @override
  String get rtUpdateRoutineBody =>
      'L’allenamento è stato diverso da quanto prevede la scheda.';

  @override
  String get rtRoutineUpdated => 'Scheda aggiornata';

  @override
  String get rtRoutineName => 'Nome della scheda';

  @override
  String get rtRoutineNameHint => 'es. Parte alta';

  @override
  String get rtSegmentProgram => 'Programma';

  @override
  String get rtSegmentRoutines => 'Schede';

  @override
  String get rtNoRoutinesTitle => 'Ancora nessuna scheda';

  @override
  String get rtNoRoutinesBody =>
      'Una scheda è un allenamento che ripeti: esercizi con le loro serie. Creane una tua o parti da un modello.';

  @override
  String get rtNewRoutine => 'Nuova scheda';

  @override
  String get rtEditRoutine => 'Modifica scheda';

  @override
  String get rtRoutineEmptyBody => 'Aggiungi gli esercizi di questa scheda.';

  @override
  String get rtRoutinesHint =>
      'Tocca una scheda per vederla · trascina per riordinare';

  @override
  String get rtBrowseTemplates => 'Schede già pronte';

  @override
  String get rtStart => 'Inizia';

  @override
  String get rtStartWorkout => 'Inizia allenamento';

  @override
  String get rtRoutineOptions => 'Opzioni scheda';

  @override
  String get rtNewFolder => 'Nuova cartella';

  @override
  String get rtFolderName => 'Nome della cartella';

  @override
  String get rtRenameFolder => 'Rinomina cartella';

  @override
  String get rtRenameFolderAction => 'Rinomina';

  @override
  String get rtDeleteFolder => 'Elimina cartella';

  @override
  String rtDeleteFolderTitle(String name) {
    return 'Eliminare $name?';
  }

  @override
  String get rtDeleteFolderBody =>
      'La cartella viene eliminata; le sue schede restano, fuori da ogni cartella.';

  @override
  String get rtFolderOptions => 'Opzioni cartella';

  @override
  String get rtNotInFolder => 'Senza cartella';

  @override
  String get rtMoveToFolder => 'Sposta in una cartella';

  @override
  String get rtNoFolder => 'Nessuna cartella';

  @override
  String rtFolderCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count schede',
      one: '1 scheda',
      zero: 'Vuota',
    );
    return '$_temp0';
  }

  @override
  String rtCollapseFolder(String name) {
    return 'Comprimi $name';
  }

  @override
  String rtExpandFolder(String name) {
    return 'Espandi $name';
  }

  @override
  String get rtFoldersHint =>
      'Tocca una scheda per vederla · trascina schede e cartelle per riordinarle o spostarle';

  @override
  String get rtDeleteRoutine => 'Elimina';

  @override
  String rtDeleteRoutineTitle(String name) {
    return 'Eliminare $name?';
  }

  @override
  String get rtDeleteRoutineBody =>
      'Gli allenamenti fatti con questa scheda restano nella cronologia.';

  @override
  String get rtRoutineNotFound => 'Questa scheda non c’è più.';

  @override
  String rtLastTrained(String date) {
    return 'Ultimo allenamento: $date';
  }

  @override
  String get rtAddToRoutines => 'Aggiungi alle mie schede';

  @override
  String get rtAddToPrograms => 'Aggiungi ai miei programmi';

  @override
  String rtRoutineAdded(String name) {
    return 'Aggiunto alle tue schede: $name';
  }

  @override
  String rtProgramStarted(String name) {
    return 'Ora il tuo programma è $name';
  }

  @override
  String rtDayCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count giorni',
      one: '1 giorno',
    );
    return '$_temp0';
  }

  @override
  String get rtStartEmptyWorkout => 'Inizia allenamento vuoto';

  @override
  String get rtTodayTitle => 'Ci alleniamo?';

  @override
  String get rtMyRoutines => 'Le mie schede';

  @override
  String get rtAllRoutines => 'Tutte le schede';

  @override
  String get rtWorkoutInProgress => 'Allenamento in corso';

  @override
  String get rtOtherWorkout => 'Altro allenamento';

  @override
  String get rtOtherWorkoutBody =>
      'Oggi allena altro. Il tuo programma resta dov’è.';

  @override
  String get rtOpenWorkoutTitle => 'C’è un allenamento in corso';

  @override
  String rtOpenWorkoutBody(String name) {
    return '$name: non è ancora finito.';
  }

  @override
  String get rtFinishAndStartNew => 'Terminalo e iniziane uno nuovo';

  @override
  String get rtContinueWorkout => 'Continua allenamento';

  @override
  String get leaveWorkoutTitle => 'Uscire da questo allenamento?';

  @override
  String get leaveWorkoutBody =>
      'Resta in corso finché non lo termini o lo scarti.';

  @override
  String get keepWorkoutRunning => 'Tienilo in corso';

  @override
  String get workoutInProgressResume => 'Riprendi';

  @override
  String get workoutPausedBarTitle => 'Allenamento in pausa';

  @override
  String get workoutPausedBarOpen => 'Apri';

  @override
  String get workoutInProgressBarHint => 'Apri l’allenamento in corso';

  @override
  String rtPausedBodyPlain(String day) {
    return 'Il tuo punto è salvato: quando torni riparti da $day.';
  }

  @override
  String get editProgramTitle => 'Modifica programma';

  @override
  String get editDayTitle => 'Modifica giorno';

  @override
  String get editEdit => 'Modifica';

  @override
  String get editClose => 'Chiudi';

  @override
  String get editDone => 'Fine';

  @override
  String get editAdd => 'Aggiungi';

  @override
  String get editCreate => 'Crea';

  @override
  String get editSaved => 'Programma salvato';

  @override
  String get editFewer => 'Meno';

  @override
  String get editMore => 'Più';

  @override
  String get editDragHandle => 'Trascina per riordinare';

  @override
  String get editDuplicate => 'Duplica';

  @override
  String editCopyName(String name) {
    return '$name (copia)';
  }

  @override
  String get editDiscard => 'Scarta';

  @override
  String get editDiscardTitle => 'Scartare le modifiche?';

  @override
  String get editDiscardBody =>
      'Le modifiche fatte qui non sono state salvate.';

  @override
  String get unsavedTitle => 'Salvare le modifiche?';

  @override
  String get unsavedKeepEditing => 'Continua a modificare';

  @override
  String get editCannotSave =>
      'Non si può ancora salvare. Controlla i nomi del programma e dei suoi giorni.';

  @override
  String get editNameRequired => 'Dagli un nome.';

  @override
  String get editProblemProgramName => 'Il programma ha bisogno di un nome';

  @override
  String get editProblemDayName => 'Ogni giorno ha bisogno di un nome';

  @override
  String get editProblemNoDays => 'Aggiungi almeno un giorno';

  @override
  String get editDayName => 'Nome del giorno';

  @override
  String get editExtraSets => 'Serie extra consentite';

  @override
  String get editDayHint =>
      'Tocca per le serie · tieni premuto o trascina per riordinare · scorri per rimuovere';

  @override
  String get editDayEmptyTitle => 'Ancora nessun esercizio';

  @override
  String get editDayEmptyBody =>
      'Finché non ne aggiungi uno, è un giorno di riposo.';

  @override
  String get editAddExercise => 'Aggiungi esercizio';

  @override
  String get editExerciseOptions => 'Opzioni esercizio';

  @override
  String get editSets => 'Modifica serie';

  @override
  String get editReplaceExercise => 'Sostituisci esercizio';

  @override
  String get editSupersetWithNext => 'Superserie con il successivo';

  @override
  String get editLeaveSuperset => 'Togli dalla superserie';

  @override
  String get editSupersetOptions => 'Opzioni superserie';

  @override
  String get editSupersetAdd => 'Aggiungi esercizio alla superserie';

  @override
  String get editSupersetUnlink => 'Separa';

  @override
  String get editSupersetRemove => 'Rimuovi superserie';

  @override
  String get editSupersetRemoved => 'Superserie rimossa.';

  @override
  String get editSupersetHelp =>
      'Una serie di ogni esercizio a turno è un giro, poi si riposa.';

  @override
  String get editRounds => 'Giri';

  @override
  String get editRoundRest => 'Riposo dopo ogni giro';

  @override
  String editRoundNumber(int number) {
    return 'Giro $number';
  }

  @override
  String get editAddRound => 'Aggiungi giro';

  @override
  String get editRemoveRound => 'Rimuovi giro';

  @override
  String editSupersetRounds(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count giri',
      one: '1 giro',
    );
    return '$_temp0';
  }

  @override
  String editSupersetRest(String rest) {
    return 'riposo $rest dopo ogni giro';
  }

  @override
  String get editRemoveExercise => 'Rimuovi';

  @override
  String editExerciseRemoved(String name) {
    return 'Rimosso: $name';
  }

  @override
  String get editWarmups => 'Serie di riscaldamento';

  @override
  String get editAllSets => 'Tutte le serie';

  @override
  String get editAddSet => 'Aggiungi serie';

  @override
  String get editRemoveSet => 'Rimuovi serie';

  @override
  String get editRepsHint => 'Reps, es. 8-12';

  @override
  String get editTimeHint => 'Tempo, es. 30 s';

  @override
  String get editTextHint => 'Obiettivo';

  @override
  String get editRirTooltip => 'Obiettivo di sforzo (RIR)';

  @override
  String get editRirNone => 'Senza RIR';

  @override
  String get editRirNoneLong => 'Nessun obiettivo RIR';

  @override
  String get editRirFailure => 'RIR 0 · a cedimento';

  @override
  String get editRestTooltip => 'Riposo dopo la serie';

  @override
  String get editRestNone => 'Riposo non impostato';

  @override
  String get editIntensityHint =>
      'Si aggiungono dopo l’ultima serie allenante: drop set, parziali, myo-reps, tenute.';

  @override
  String get editFieldTarget => 'Obiettivo';

  @override
  String get editPercentAdd => 'Carico in % di 1RM';

  @override
  String get editPercentField => '% di 1RM';

  @override
  String get editPercentHint => '75-80';

  @override
  String get editPercentMaxOf => '1RM di';

  @override
  String get editPercentMaxAnother => 'Un altro esercizio';

  @override
  String editPercentMaxKnown(String weight) {
    return '≈ $weight dagli ultimi 4 mesi';
  }

  @override
  String get editPercentMaxUnknown =>
      'Non ancora noto: nessuna serie recente da 12 ripetizioni o meno';

  @override
  String get editPercentMaxBodyweight =>
      'Esercizio a corpo libero: il peso non viene calcolato';

  @override
  String get editFieldLoad => 'Carico';

  @override
  String get editFieldLoadHint => '-25%';

  @override
  String get editFieldRange => 'Range di movimento';

  @override
  String get editFieldRangeHint => 'es. metà in allungamento';

  @override
  String get editFieldSeconds => 'Secondi';

  @override
  String get editFieldPosition => 'Posizione';

  @override
  String get editFieldPositionHint => 'es. in allungamento';

  @override
  String get editFieldTechnique => 'Tecnica';

  @override
  String get editFieldTechniqueHint => 'es. rest-pause';

  @override
  String get editNotes => 'Note';

  @override
  String get editRestNote => 'Riposo a parole';

  @override
  String get editRestNoteHint => 'es. 2–3 min';

  @override
  String get editSlotNote => 'Nota per questo esercizio';

  @override
  String get editSlotNoteHint =>
      'Un’indicazione per questo esercizio in questo giorno';

  @override
  String get editReachTitle => 'Per quali settimane vale la modifica?';

  @override
  String editReachThisWeek(int week) {
    return 'Solo settimana $week';
  }

  @override
  String get editReachThisWeekHint =>
      'Tutte le altre settimane restano come sono.';

  @override
  String editReachFromThisWeek(int week) {
    return 'Dalla settimana $week in poi';
  }

  @override
  String editReachFromThisWeekHint(int week, int last) {
    return 'Settimane $week–$last. Le precedenti restano come sono.';
  }

  @override
  String get editReachEveryWeek => 'Ogni settimana';

  @override
  String editReachEveryWeekHint(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Tutte le $count settimane, anche quelle già fatte.',
      one: 'Tutto il programma.',
    );
    return '$_temp0';
  }

  @override
  String get editReachCycleNote =>
      'Un nuovo ciclo ripete il programma settimana per settimana così come lo lasci qui.';

  @override
  String get editProgramName => 'Nome del programma';

  @override
  String get editProgramNameHint => 'es. Parte alta / bassa';

  @override
  String get editProgramSummary => 'Riepilogo';

  @override
  String get editProgramSummaryHint => 'Una o due righe sul programma';

  @override
  String get editProgramDescription => 'Descrizione';

  @override
  String get editProgramDescriptionHint => 'Come seguirlo, come progredire';

  @override
  String get editDays => 'Giorni';

  @override
  String editDaysOfWeek(int week) {
    return 'I giorni come sono nella settimana $week. Tocca per aprire gli esercizi.';
  }

  @override
  String get editNoDays => 'Ancora nessun giorno. Aggiungi il primo.';

  @override
  String get editAddDay => 'Aggiungi giorno';

  @override
  String get editDayOptions => 'Opzioni giorno';

  @override
  String get editDayExercises => 'Modifica esercizi';

  @override
  String get editDayKept =>
      'Questo giorno ha allenamenti registrati, quindi resta. Togli i suoi esercizi per farne un giorno di riposo.';

  @override
  String get editRemoveDay => 'Rimuovi giorno';

  @override
  String editDayRemoved(String name) {
    return 'Rimosso: $name';
  }

  @override
  String get editPickWeek => 'Mostra un’altra settimana';

  @override
  String get editPlanByWeeks => 'Pianifica per settimane';

  @override
  String get editPlanByWeeksBody =>
      'Per un piano che cambia da una settimana all’altra: blocchi, scarichi, progressione. Senza settimane è un semplice insieme di schede.';

  @override
  String get editAddWeeks => 'Aggiungi settimane';

  @override
  String get editAddWeek => 'Aggiungi settimana';

  @override
  String get editWeeksCount => 'Settimane';

  @override
  String get editDaysCount => 'Giorni';

  @override
  String get editBlockName => 'Nome del blocco';

  @override
  String get editBlockNameHint => 'es. Base, Scarico';

  @override
  String editWholeBlock(int first, int last) {
    return 'Rinomina tutto il blocco (settimane $first–$last)';
  }

  @override
  String get editWeekNote => 'Nota per la settimana';

  @override
  String get editWeekNoteHint => 'A cosa serve questa settimana';

  @override
  String get editRemoveWeek => 'Rimuovi settimana';

  @override
  String get editWeekLocked =>
      'Le settimane già allenate in questo ciclo restano al loro posto, così il diario resta con la sua settimana.';

  @override
  String editWeekDuplicated(int week, int copy) {
    return 'Settimana $week copiata come settimana $copy';
  }

  @override
  String editWeekRemoved(int week) {
    return 'Settimana $week rimossa';
  }

  @override
  String get editNoSchedule =>
      'Nessun giorno fisso: i giorni si fanno in ordine, quando ti alleni.';

  @override
  String get editSetSchedule => 'Pianifica i giorni della settimana';

  @override
  String get editRemoveSchedule => 'Rimuovi il calendario';

  @override
  String editScheduleDay(String weekday) {
    return 'Cosa allenare: $weekday';
  }

  @override
  String get editReset => 'Ripristina la versione importata';

  @override
  String get editResetTitle => 'Ripristinare il programma?';

  @override
  String get editResetBody =>
      'Il piano torna com’era all’importazione. Il diario resta. Nulla viene memorizzato finché non salvi.';

  @override
  String get editResetConfirm => 'Ripristina';

  @override
  String get editNewProgram => 'Nuovo programma';

  @override
  String get dayPlanned => 'Previsto';

  @override
  String exerciseCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count esercizi',
      one: '1 esercizio',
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
  String get warmupEmptyBar => 'bilanciere vuoto';

  @override
  String get intensityLight => 'leggero';

  @override
  String get intensityModerate => 'moderato';

  @override
  String get intensityHeavy => 'pesante';

  @override
  String tempoLabel(String tempo) {
    return 'tempo $tempo';
  }

  @override
  String get extraSetsAllowed => 'serie extra consentite';

  @override
  String planRest(String rest) {
    return 'riposo $rest';
  }

  @override
  String get viewPlan => 'Vedi piano';

  @override
  String pausedSince(String date) {
    return 'Dal $date';
  }

  @override
  String pausedBody(String unit, String day, int week) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'ciclo',
      'other': 'settimana',
    });
    return 'Il tuo punto è salvato: quando torni riparti da $day, $_temp0 $week.';
  }

  @override
  String pausedBodyDone(String unit) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'giro',
      'other': 'ciclo',
    });
    return 'Questo $_temp0 è finito. Riprendi il programma per iniziare il prossimo.';
  }

  @override
  String get resumeProgram => 'Riprendi programma';

  @override
  String cycleLabel(String unit, int cycle) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'Giro',
      'other': 'Ciclo',
    });
    return '$_temp0 $cycle';
  }

  @override
  String cycleDoneSummary(String unit, int done, int total) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'giro',
      'other': 'ciclo',
    });
    return '$done allenamenti su $total fatti. Inizia il prossimo $_temp0 per rifare il programma; questo resta nella cronologia.';
  }

  @override
  String startCycle(String unit, int cycle) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'giro',
      'other': 'ciclo',
    });
    return 'Inizia $_temp0 $cycle';
  }

  @override
  String lookBack(String unit) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'giro',
      'other': 'ciclo',
    });
    return 'Rivedi il $_temp0';
  }

  @override
  String get planOfTheDay => 'Piano del giorno';

  @override
  String moreExercises(int count) {
    return '+ altri $count';
  }

  @override
  String get thisWeek => 'Questa settimana';

  @override
  String workoutsOf(int done, int total) {
    return '$done/$total';
  }

  @override
  String dayNumber(int number) {
    return 'Giorno $number';
  }

  @override
  String weekNote(String unit, int week) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'il ciclo',
      'other': 'la settimana',
    });
    return 'Nota per $_temp0 $week';
  }

  @override
  String get lastWorkout => 'Ultimo allenamento';

  @override
  String get dayToday => 'oggi';

  @override
  String get dayYesterday => 'ieri';

  @override
  String daysAgo(int days) {
    return '$days giorni fa';
  }

  @override
  String programAdded(String program) {
    return 'Aggiunto ai tuoi programmi: $program';
  }

  @override
  String get obSkipSetup => 'Salta la configurazione';

  @override
  String get obSkip => 'Salta';

  @override
  String get obBack => 'Indietro';

  @override
  String get obContinue => 'Continua';

  @override
  String obProgress(int step, int total) {
    return 'Passo $step di $total';
  }

  @override
  String get obWelcomeTitle => 'Ti diamo il benvenuto in Sore Today';

  @override
  String get obWelcomeBody =>
      'I tuoi allenamenti, tutti in un posto. Ecco cosa puoi fare:';

  @override
  String get obWelcomeProgram => 'Seguire un programma';

  @override
  String get obWelcomeProgramHint =>
      'Settimana per settimana, con serie, ripetizioni e sforzo già pianificati.';

  @override
  String get obWelcomeRoutines => 'Creare le tue schede';

  @override
  String get obWelcomeRoutinesHint =>
      'Salva gli allenamenti che ti piacciono e iniziali con un tocco.';

  @override
  String get obWelcomeSmart => 'Avere un allenamento Smart';

  @override
  String get obWelcomeSmartHint =>
      'Fatto per la palestra in cui sei e per i muscoli riposati.';

  @override
  String get obWelcomeProgress => 'Seguire i tuoi progressi';

  @override
  String get obWelcomeProgressHint =>
      'Ogni serie, ogni record e come diventi più forte.';

  @override
  String get obWelcomeStart => 'Configuriamo l’app';

  @override
  String get obWelcomeTime =>
      'Serve circa un minuto. Puoi cambiare tutto più tardi.';

  @override
  String get obGoalTitle => 'Qual è il tuo obiettivo principale?';

  @override
  String get obGoalHint =>
      'Ci aiuta a proporti i programmi e gli allenamenti giusti.';

  @override
  String get obGoalLoseFat => 'Perdere grasso';

  @override
  String get obGoalLoseFatHint =>
      'Allenati con regolarità e mantieni la forza mentre ti asciughi.';

  @override
  String get obGoalGeneral => 'Forma fisica generale';

  @override
  String get obGoalGeneralHint =>
      'Sentirti in forma, muoverti bene e restare in salute.';

  @override
  String get obGoalMuscle => 'Aumentare la massa';

  @override
  String get obGoalMuscleHint =>
      'Fai crescere i muscoli con abbastanza volume di allenamento.';

  @override
  String get obGoalStrength => 'Diventare più forte';

  @override
  String get obGoalStrengthHint => 'Solleva di più nelle alzate principali.';

  @override
  String get obExpTitle => 'Da quanto ti alleni con i pesi?';

  @override
  String get obExpHint => 'Così i suggerimenti partono dal livello giusto.';

  @override
  String get obExpBeginner => 'Sono all’inizio';

  @override
  String get obExpBeginnerHint => 'Meno di un anno, o comincio oggi.';

  @override
  String get obExpIntermediate => 'Da un po’';

  @override
  String get obExpIntermediateHint =>
      'Da uno a tre anni di allenamento regolare.';

  @override
  String get obExpAdvanced => 'Da molti anni';

  @override
  String get obExpAdvancedHint => 'Più di tre anni, e conosci i tuoi numeri.';

  @override
  String get obDaysTitle => 'Quanti giorni a settimana puoi allenarti?';

  @override
  String get obDaysHint =>
      'Con realismo: esserci conta più di un piano perfetto.';

  @override
  String obDaysCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count giorni a settimana',
      one: '1 giorno a settimana',
    );
    return '$_temp0';
  }

  @override
  String get obDays2Hint => 'Full body, due volte a settimana';

  @override
  String get obDays3Hint => 'Un classico per cominciare';

  @override
  String get obDays4Hint => 'Parte alta e parte bassa, due volte ciascuna';

  @override
  String get obDays5Hint => 'Più tempo per ogni muscolo';

  @override
  String get obDays6Hint => 'Per chi fa sul serio';

  @override
  String get obPlaceTitle => 'Dove ti alleni?';

  @override
  String get obPlaceHint =>
      'Configuriamo la tua palestra, così vedi solo gli esercizi che puoi fare lì.';

  @override
  String get obPlaceCommercial => 'Palestra commerciale';

  @override
  String get obPlaceCommercialHint => 'Bilancieri, macchine, cavi e manubri.';

  @override
  String get obPlaceHome => 'Palestra in casa';

  @override
  String get obPlaceHomeHint =>
      'Manubri, una panca, elastici e una sbarra per trazioni.';

  @override
  String get obPlaceHotel => 'Hotel o viaggio';

  @override
  String get obPlaceHotelHint =>
      'Una piccola palestra con manubri e una panca.';

  @override
  String get obPlaceBodyweight => 'Solo corpo libero';

  @override
  String get obPlaceBodyweightHint => 'Nessuna attrezzatura.';

  @override
  String get obPlaceFooter =>
      'Puoi cambiare l’attrezzatura quando vuoi in Impostazioni → Palestre.';

  @override
  String get obGymNameCommercial => 'La mia palestra';

  @override
  String get obGymNameHome => 'Palestra in casa';

  @override
  String get obGymNameHotel => 'Palestra dell’hotel';

  @override
  String get obGymNameBodyweight => 'Corpo libero';

  @override
  String get obHistoryTitle => 'Porta la tua cronologia';

  @override
  String get obHistoryHint =>
      'Vieni da un’altra app? Porta con te gli allenamenti, così record e progressi continuano.';

  @override
  String get srcHevyHow =>
      'In Hevy vai su Profile → Settings → Export & Import Data → Export Workouts e salva il file CSV in File.';

  @override
  String get srcStrongHow =>
      'In Strong vai su Profile → Settings → Export Strong Data e salva il file CSV in File.';

  @override
  String get srcFitNotesHow =>
      'In FitNotes vai su Settings → Spreadsheet Export, esporta gli allenamenti come CSV e salva il file in File.';

  @override
  String get srcFitbodHow =>
      'In Fitbod vai su Settings → Export Workout Data e salva il file CSV in File.';

  @override
  String get srcSoreToday => 'SoreToday (vecchia app)';

  @override
  String get srcSoreTodayHow =>
      'Nella vecchia app SoreToday vai su Settings → Export progress e salva il file. Porta programma, diario e note.';

  @override
  String get srcSoreTodayCsvHow =>
      'In Sore Today vai su Impostazioni → Esporta CSV e salva il file. Scegli workouts.csv (se l’esportazione è un .zip, prima estraila).';

  @override
  String get srcChooseFile => 'Scegli il file esportato';

  @override
  String get srcFresh => 'Parto da zero';

  @override
  String get srcFreshHint =>
      'Niente da portare. Il diario inizia con il primo allenamento.';

  @override
  String srcImportedTitle(String app) {
    return 'Importato da $app';
  }

  @override
  String srcImportedWorkouts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count allenamenti',
      one: '1 allenamento',
    );
    return '$_temp0';
  }

  @override
  String srcImportedExercises(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count nuovi esercizi',
      one: '1 nuovo esercizio',
    );
    return '$_temp0';
  }

  @override
  String srcImportedSets(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count serie',
      one: '1 serie',
    );
    return '$_temp0';
  }

  @override
  String get srcScreenTitle => 'Importa da un’altra app';

  @override
  String get srcScreenHint =>
      'Scegli l’app in cui sono i tuoi allenamenti. Nulla viene salvato finché non hai controllato cosa arriva.';

  @override
  String get obStartTitle => 'Come vuoi iniziare?';

  @override
  String get obStartHint =>
      'Scegline uno. Gli altri restano a un tocco in Oggi.';

  @override
  String get obStartProgram => 'Seguire un programma già pronto';

  @override
  String get obStartProgramHint =>
      'Scegli un piano collaudato e l’app ti dice cosa fare ogni giorno.';

  @override
  String get obStartSmart => 'Avere un allenamento Smart';

  @override
  String get obStartSmartHint =>
      'Un allenamento nuovo ogni giorno, in base a palestra, obiettivo e recupero.';

  @override
  String get obStartRoutine => 'Creare la mia scheda';

  @override
  String get obStartRoutineHint => 'Scegli gli esercizi e salvali come scheda.';

  @override
  String get obStartWorkout => 'Iniziare subito un allenamento';

  @override
  String get obStartWorkoutHint =>
      'Parti da vuoto e aggiungi esercizi man mano.';

  @override
  String get todayMorning => 'Buongiorno';

  @override
  String get todayAfternoon => 'Buon pomeriggio';

  @override
  String get todayEvening => 'Buonasera';

  @override
  String get todayStatusNew => 'Facciamo il primo allenamento.';

  @override
  String get todayStatusDone => 'Bel lavoro oggi. Ora riposa.';

  @override
  String get todayStartTitle => 'Inizia un allenamento';

  @override
  String get todayStartBody =>
      'Parti da vuoto e aggiungi esercizi man mano, o inizia una delle tue schede qui sotto.';

  @override
  String get gsTitle => 'Per iniziare';

  @override
  String gsProgress(int done, int total) {
    return '$done di $total fatti';
  }

  @override
  String get gsHide => 'Nascondi';

  @override
  String get gsGym => 'Configura la tua palestra';

  @override
  String get gsGymHint => 'Vedi solo gli esercizi che puoi fare lì.';

  @override
  String get gsPlan => 'Scegli un programma o crea una scheda';

  @override
  String get gsPlanHint => 'Un piano pronto da iniziare con un tocco.';

  @override
  String get gsImport => 'Importa la tua cronologia';

  @override
  String get gsImportHint => 'Da Hevy, Strong, FitNotes, Fitbod o SoreToday.';

  @override
  String get gsWorkout => 'Registra il primo allenamento';

  @override
  String get gsWorkoutHint => 'Inizialo ora; aggiungi esercizi man mano.';

  @override
  String get gsDone => 'Fatto';

  @override
  String get rtEmptyTitle => 'Cos’è una scheda?';

  @override
  String get rtEmptyBody =>
      'Un allenamento che salvi: i tuoi esercizi e le tue serie, da iniziare con un tocco.';

  @override
  String get rtCreateRoutine => 'Crea scheda';

  @override
  String get settingsSetupAgain => 'Ripeti la configurazione';

  @override
  String get settingsSetupAgainHint =>
      'Obiettivo, palestra e cronologia, come al primo avvio.';

  @override
  String get dayNotFound => 'Questo giorno non fa parte del programma.';

  @override
  String get restDayBody =>
      'Giorno di riposo. Niente da allenare; il recupero fa parte del piano.';

  @override
  String finishedOn(String date) {
    return 'Finito $date';
  }

  @override
  String startedOn(String date) {
    return 'Iniziato $date';
  }

  @override
  String setsLoggedTotal(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count serie registrate',
      one: '1 serie registrata',
    );
    return '$_temp0';
  }

  @override
  String get viewInHistory => 'vedi nella cronologia';

  @override
  String setsLogged(int logged, int planned) {
    return '$logged/$planned serie';
  }

  @override
  String supersetLabel(String group) {
    return 'Superserie $group';
  }

  @override
  String get workingSets => 'Serie allenanti';

  @override
  String get intensitySets => 'Serie ad alta intensità';

  @override
  String get trainThisNext => 'Fai questo giorno come prossimo';

  @override
  String get resumeToTrainTitle => 'Il programma è in pausa';

  @override
  String get resumeToTrainBody =>
      'Se inizi questo allenamento, il programma riprende.';

  @override
  String get resumeAndStart => 'Riprendi e inizia';

  @override
  String get actionCancel => 'Annulla';

  @override
  String get aboutProgram => 'Sul programma';

  @override
  String get aboutRoutines => 'Sulle schede';

  @override
  String programVersion(String version) {
    return 'v$version';
  }

  @override
  String cycleProgress(String unit) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'giro',
      'other': 'ciclo',
    });
    return 'Avanzamento del $_temp0';
  }

  @override
  String get intensityTechniques => 'Tecniche d’intensità';

  @override
  String get weeklySchedule => 'Calendario settimanale';

  @override
  String weeksTitle(String unit) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'Cicli',
      'other': 'Settimane',
    });
    return '$_temp0';
  }

  @override
  String get currentWeek => 'Attuale';

  @override
  String get manageProgram => 'Gestisci programma';

  @override
  String get pauseProgram => 'Metti in pausa il programma';

  @override
  String get pauseProgramHint =>
      'Per una pausa o per allenarti fuori programma. Il tuo punto resta salvato.';

  @override
  String get resumeProgramHint => 'Riparti da dove hai messo in pausa.';

  @override
  String startCycleHint(String unit) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'dal ciclo',
      'other': 'dalla settimana',
    });
    String _temp1 = intl.Intl.selectLogic(unit, {
      'cycle': 'giro',
      'other': 'ciclo',
    });
    return 'Rifà il programma $_temp0 1. Questo $_temp1 resta nella cronologia.';
  }

  @override
  String restartCycle(String unit, int cycle) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'giro',
      'other': 'ciclo',
    });
    return 'Ricomincia $_temp0 $cycle';
  }

  @override
  String restartCycleHint(String unit, int count) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'giro',
      'other': 'ciclo',
    });
    String _temp1 = intl.Intl.selectLogic(unit, {
      'cycle': 'giro',
      'other': 'ciclo',
    });
    String _temp2 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Elimina i $count allenamenti di questo $_temp0 e riparte da capo.',
      one: 'Elimina l’unico allenamento di questo $_temp1 e riparte da capo.',
    );
    return '$_temp2';
  }

  @override
  String restartCycleNothing(String unit) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'giro',
      'other': 'ciclo',
    });
    return 'In questo $_temp0 non c’è ancora nulla di registrato.';
  }

  @override
  String get programLibrary => 'Programmi';

  @override
  String get programLibraryHint =>
      'Passa a un altro programma o importane uno.';

  @override
  String nextCycleTitle(String unit, int cycle) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'giro',
      'other': 'ciclo',
    });
    return 'Iniziare $_temp0 $cycle?';
  }

  @override
  String nextCycleBody(String unit, int cycle) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'dal ciclo',
      'other': 'dalla settimana',
    });
    String _temp1 = intl.Intl.selectLogic(unit, {
      'cycle': 'giro',
      'other': 'ciclo',
    });
    return 'Il programma ricomincia $_temp0 1. Tutto ciò che hai registrato nel $_temp1 $cycle resta nella cronologia.';
  }

  @override
  String get nextCycleConfirm => 'Inizia';

  @override
  String restartCycleTitle(String unit, int cycle) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'giro',
      'other': 'ciclo',
    });
    return 'Ricominciare $_temp0 $cycle?';
  }

  @override
  String restartCycleBody(String unit, int count) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'giro',
      'other': 'ciclo',
    });
    String _temp1 = intl.Intl.selectLogic(unit, {
      'cycle': 'giro',
      'other': 'ciclo',
    });
    String _temp2 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Tutti i $count allenamenti di questo $_temp0 vengono eliminati con tutte le serie registrate.',
      one:
          'L’unico allenamento di questo $_temp1 viene eliminato con tutte le serie registrate.',
    );
    String _temp3 = intl.Intl.selectLogic(unit, {
      'cycle': 'giri',
      'other': 'cicli',
    });
    return '$_temp2 Gli altri $_temp3 e le tue note restano. L’operazione non può essere annullata.';
  }

  @override
  String get restartCycleConfirm => 'Elimina e ricomincia';

  @override
  String get noProgramTitle => 'Ancora nessun programma';

  @override
  String get noProgramBody =>
      'Un programma pianifica i tuoi allenamenti settimana per settimana: quali giorni, quali esercizi, quante serie e con quanto sforzo. Scegline uno già pronto e l’app ti dice cosa fare ogni giorno.';

  @override
  String get noProgramBrowse => 'Sfoglia programmi';

  @override
  String get importProgram => 'Importa da file';

  @override
  String get libraryEmpty =>
      'Ancora nessun programma su questo dispositivo. Importa il file di un programma o un’esportazione SoreToday.';

  @override
  String get importNotAProgram =>
      'Questo file non è né un programma né un’esportazione SoreToday.';

  @override
  String get programActive => 'Attivo';

  @override
  String get programOptions => 'Opzioni programma';

  @override
  String get useProgram => 'Usa questo programma';

  @override
  String get deleteProgram => 'Elimina programma';

  @override
  String switchProgramTitle(String program) {
    return 'Passare a $program?';
  }

  @override
  String switchProgramBody(String current) {
    return '$current conserva ciclo e diario, così puoi tornare indietro quando vuoi.';
  }

  @override
  String get switchProgramBodyFirst => 'Diventa il programma che segui.';

  @override
  String get switchProgramConfirm => 'Passa';

  @override
  String deleteProgramTitle(String program) {
    return 'Eliminare $program?';
  }

  @override
  String get deleteProgramBody =>
      'Il programma viene rimosso da questo dispositivo.';

  @override
  String deleteProgramBodyLogged(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'I $count allenamenti che hai fatto restano',
      one: 'L’unico allenamento che hai fatto resta',
    );
    return 'Il programma e le tue modifiche al piano vengono rimossi. $_temp0 nella cronologia.';
  }

  @override
  String get deleteProgramConfirm => 'Elimina';

  @override
  String weekCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count settimane',
      one: '1 settimana',
    );
    return '$_temp0';
  }

  @override
  String cycleCount(int count, int days) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count cicli',
      one: '1 ciclo',
    );
    return '$_temp0 di $days giorni';
  }

  @override
  String trainingDayCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count giorni di allenamento',
      one: '1 giorno di allenamento',
    );
    return '$_temp0';
  }

  @override
  String trainingDayRange(int fewest, int most) {
    return '$fewest–$most giorni di allenamento';
  }

  @override
  String workoutCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count allenamenti',
      one: '1 allenamento',
    );
    return '$_temp0';
  }

  @override
  String runPosition(int cycle, int week, int weeks) {
    return 'Ciclo $cycle · Settimana $week di $weeks';
  }

  @override
  String weekTitle(int week) {
    return 'Settimana $week';
  }

  @override
  String get programPaused => 'Programma in pausa';

  @override
  String get restDay => 'Giorno di riposo';

  @override
  String get startWorkout => 'Inizia allenamento';

  @override
  String get continueWorkout => 'Continua allenamento';

  @override
  String get openWorkout => 'Apri allenamento';

  @override
  String get upNext => 'Prossimo';

  @override
  String get dayDone => 'Fatto';

  @override
  String get dayInProgress => 'In corso';

  @override
  String cycleDoneTitle(String unit) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'Giro',
      'other': 'Ciclo',
    });
    return '$_temp0 finito';
  }

  @override
  String get importing => 'Importazione…';

  @override
  String get importNotAnExport =>
      'Questo file non è un’esportazione SoreToday.';

  @override
  String get importFailed =>
      'L’importazione non è riuscita. Non è cambiato nulla.';

  @override
  String importDone(String program, int workouts, int sets, int notes) {
    return 'Importato $program: allenamenti $workouts, serie $sets, note $notes';
  }

  @override
  String get loadFailed =>
      'Si è verificato un errore durante il caricamento dei dati.';

  @override
  String get retry => 'Riprova';

  @override
  String get plateChangeSettings => 'Cambia bilancieri e dischi';

  @override
  String get settingsDataResultRoutines => 'Schede';

  @override
  String get settingsDataResultGyms => 'Palestre';

  @override
  String warmupCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count riscaldamenti',
      one: '1 riscaldamento',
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
      other: '$count serie',
      one: '1 serie',
    );
    return '$_temp0';
  }

  @override
  String rirTarget(String rir) {
    return 'RIR $rir';
  }

  @override
  String get setTypeWarmup => 'Riscaldamento';

  @override
  String get setTypeDrop => 'Drop set';

  @override
  String get setTypePartial => 'Parziali';

  @override
  String get setTypeHold => 'Tenuta';

  @override
  String get setTypeMyoRep => 'Myo-reps';

  @override
  String get setTypeExtension => 'Estensione';

  @override
  String ruleTipUp(String step, int reps) {
    return '+$step: tutte le serie a $reps';
  }

  @override
  String ruleTipDoubleUp(String step, int reps) {
    return '+$step: ultima serie $reps reps';
  }

  @override
  String get ruleTipClimb => 'stesso peso, una rep in più';

  @override
  String ruleTipHold(int misses, int limit) {
    return 'reps mancate, ripeti ($misses di $limit)';
  }

  @override
  String ruleTipReset(int misses) {
    String _temp0 = intl.Intl.pluralLogic(
      misses,
      locale: localeName,
      other: 'mancate $misses volte di fila',
      one: 'reps mancate',
    );
    return 'riparti −10%: $_temp0';
  }

  @override
  String ruleTipRepsUp(int reps) {
    return '+1 rep: tutte le serie a $reps';
  }

  @override
  String ruleTipRepsHold(int reps) {
    return 'ripeti, ogni serie a $reps';
  }

  @override
  String ruleTipTimeUp(int seconds) {
    return '+$seconds s: tenute tutte le serie';
  }

  @override
  String get ruleTipTimeHold => 'una serie troppo corta, ripeti';

  @override
  String ruleTipTimeReset(int misses) {
    return 'riparti −10%: $misses volte di fila troppo corte';
  }

  @override
  String ruleRepsTarget(int reps) {
    return '$reps reps';
  }

  @override
  String get ruleLabel => 'Progressione';

  @override
  String get ruleSheetTitle => 'Regola di progressione';

  @override
  String get ruleRoutineHint =>
      'Per tutti gli esercizi qui; uno può seguire la sua.';

  @override
  String get ruleNone => 'Suggerimenti classici';

  @override
  String get ruleNoneHelp =>
      'Suggerimenti su ogni serie: prossimo peso e ripetizioni dalle tue serie migliori, come in SoreToday.';

  @override
  String get ruleLinear => 'Lineare';

  @override
  String get ruleLinearHelp =>
      'Tutte le serie all’obiettivo: la volta dopo un passo in più.';

  @override
  String get ruleDouble => 'Doppia progressione';

  @override
  String get ruleDoubleHelp =>
      'Sali nel range di ripetizioni, poi aumenta il peso e riparti dal basso.';

  @override
  String get ruleGreyskull => 'Greyskull LP';

  @override
  String get ruleGreyskullHelp =>
      'Ultima serie al massimo; 10+ reps valgono un passo doppio, una mancata −10%.';

  @override
  String get ruleTime => 'Aumenta il tempo';

  @override
  String get ruleTimeHelp =>
      'Ogni serie tenuta per tutto il tempo: la volta dopo 5 s in più.';

  @override
  String ruleInheritRoutine(String rule) {
    return 'Come la scheda: $rule';
  }

  @override
  String ruleInheritDay(String rule) {
    return 'Come il giorno: $rule';
  }

  @override
  String get ruleInheritHelp =>
      'Segue la regola impostata per tutti gli esercizi.';

  @override
  String get ormTitle => '1RM stimato';

  @override
  String ormFrom(String weight, int reps, String date) {
    return 'da $weight × $reps · $date';
  }

  @override
  String get ormNone => 'Ancora nessuna serie da 12 ripetizioni o meno.';

  @override
  String get ormCap => 'Nessuna stima sopra le 12 ripetizioni.';

  @override
  String get ormCalculator => 'Calcolatore';

  @override
  String ormWeight(String unit) {
    return 'Peso ($unit)';
  }

  @override
  String get ormReps => 'Reps';

  @override
  String ormResult(String weight) {
    return '1RM ≈ $weight';
  }

  @override
  String get ormTable => 'Carichi da 1 a 12 ripetizioni';

  @override
  String ormRepsShort(int reps) {
    return '$reps×';
  }

  @override
  String get tipApply => 'Usa questo suggerimento';

  @override
  String tipWarmup(int percent) {
    return '$percent% del peso di lavoro';
  }

  @override
  String get tipWarmupHistory => 'il riscaldamento dell’ultima volta';

  @override
  String get tipWarmupHistoryScaled => 'il tuo riscaldamento, adattato a oggi';

  @override
  String get tipWarmupAdjusted => 'segue il tuo riscaldamento';

  @override
  String get tipHistoryIncrease => 'reps massime l’ultima volta';

  @override
  String get tipHistoryDecrease => 'sotto il range l’ultima volta';

  @override
  String tipAimHigher(int reps) {
    String _temp0 = intl.Intl.pluralLogic(
      reps,
      locale: localeName,
      other: 'più di $reps reps',
      one: 'più di 1 rep',
    );
    return '$_temp0';
  }

  @override
  String get tipSynced => 'uguale in ogni serie';

  @override
  String get tipSessionIncrease => 'ultima serie leggera';

  @override
  String get tipSessionTopHit => 'ultima serie al massimo del range';

  @override
  String get tipSessionCarry => 'come la tua ultima serie';

  @override
  String get tipSessionDecrease => 'ultima serie sotto l’obiettivo';

  @override
  String get tipWarmupIncrease => 'riscaldamento forte oggi';

  @override
  String get tipWarmupDecrease => 'riscaldamento più leggero oggi';

  @override
  String get tipWarmupBased => 'dal riscaldamento di oggi';

  @override
  String tipDeload(int percent) {
    return 'scarico, $percent% del solito';
  }

  @override
  String get tipReadinessHold => 'invariato per la Prontezza';

  @override
  String get tipReadinessLighter => 'più leggero oggi';

  @override
  String tipPercent(String percent, String max) {
    return '$percent% del tuo massimale di $max';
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
    return '$percent% di $exercise';
  }

  @override
  String get tipAfterBreak => 'ritorno da una pausa';

  @override
  String tipDerived(int percent) {
    return '$percent% della serie allenante';
  }

  @override
  String get tipDerivedSame => 'come la serie allenante';

  @override
  String tipDeloadBanner(String rir) {
    return 'Scarico · RIR $rir o più. Oggi vai più leggero.';
  }

  @override
  String tipBreakBanner(int days) {
    return '$days giorni dall’ultimo allenamento. Non aumentare ancora il peso.';
  }

  @override
  String get tipReferenceUse => 'Usa come nuovo riferimento';

  @override
  String get tipReferenceUndo => 'Nuovo riferimento · Annulla';

  @override
  String get tipReferenceTitle => 'Usare oggi come nuovo riferimento?';

  @override
  String tipReferenceBody(String exercise) {
    return 'I suggerimenti per $exercise partiranno dall’allenamento di oggi. I risultati precedenti restano nella cronologia.';
  }

  @override
  String get tipReferenceConfirm => 'Usa';

  @override
  String get weeklyProgressTitle => 'Rispetto alla settimana scorsa';

  @override
  String weeklyProgressBody(
    int previousWeek,
    String previousWeight,
    int week,
    String weight,
    String change,
  ) {
    return 'Ultima serie allenante, stesso giorno:\nSettimana $previousWeek: $previousWeight\nSettimana $week: $weight\nDifferenza: $change';
  }

  @override
  String get refTitle => 'Riferimento dei progressi';

  @override
  String get refAll =>
      'Tutti i tuoi allenamenti contano per i suggerimenti e per i valori mostrati nelle serie vuote.';

  @override
  String refFrom(String date) {
    return 'Conta dall’allenamento del $date. Quelli precedenti sono esclusi dai suggerimenti e dai valori mostrati nelle serie vuote; restano nella cronologia.';
  }

  @override
  String get refClear => 'Conta tutti';

  @override
  String get refMove => 'Sposta';

  @override
  String get refChoose => 'Scegli allenamento';

  @override
  String get refPickTitle => 'Da quale allenamento contare?';

  @override
  String get refPickHint =>
      'Contano questo allenamento e quelli successivi; i precedenti sono ignorati.';

  @override
  String get plateButton => 'Dischi';

  @override
  String get plateTitle => 'Dischi';

  @override
  String get plateEzBar => 'Bilanciere EZ';

  @override
  String get plateSmithBar => 'Bilanciere del multipower';

  @override
  String get plateTrapBar => 'Trap bar';

  @override
  String get plateNoBar => 'Senza bilanciere';

  @override
  String plateSum(String bar, String side) {
    return '$bar + $side per lato';
  }

  @override
  String get platePerSide => 'Per lato';

  @override
  String get platePerSideDumbbell => 'Per lato del manubrio';

  @override
  String get plateNone => 'Niente dischi, solo il bilanciere.';

  @override
  String plateCount(int count, String plate) {
    return '$count × $plate';
  }

  @override
  String plateNotExact(String weight) {
    return '$weight non si può caricare con i tuoi dischi.';
  }

  @override
  String plateUnderBar(String weight) {
    return '$weight è meno del bilanciere vuoto.';
  }

  @override
  String plateUse(String weight) {
    return 'Usa $weight';
  }

  @override
  String workoutProgress(int done, int total) {
    return '$done di $total serie';
  }

  @override
  String get workoutMenu => 'Azioni allenamento';

  @override
  String get workoutEmpty => 'Per questo allenamento non è previsto nulla.';

  @override
  String get workoutGone => 'Questo allenamento non esiste più.';

  @override
  String get resetWorkout => 'Azzera allenamento';

  @override
  String get resetWorkoutTitle => 'Ricominciare questo allenamento?';

  @override
  String get resetWorkoutBody =>
      'Tutto ciò che vi è stato registrato, saltato o cambiato verrà rimosso.';

  @override
  String get summaryTitle => 'Riepilogo';

  @override
  String get summaryDuration => 'Tempo';

  @override
  String get summaryVolume => 'Volume';

  @override
  String get summaryExercises => 'Esercizi';

  @override
  String get summarySets => 'Serie';

  @override
  String summaryRecords(String names) {
    return 'Nuovo record: $names';
  }

  @override
  String get sheetCancel => 'Annulla';

  @override
  String get sheetSave => 'Salva';

  @override
  String get sheetDone => 'Fine';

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
  String get badgeSkipped => 'Saltato';

  @override
  String get badgeCompleted => 'Completato';

  @override
  String get supersetGroupLabel => 'Superserie';

  @override
  String supersetWithRest(String rest) {
    return 'Superserie · riposo $rest dopo il giro';
  }

  @override
  String get exerciseMenu => 'Azioni esercizio';

  @override
  String get actionSwap => 'Cambia';

  @override
  String get actionEquipmentTaken => 'Attrezzo occupato';

  @override
  String takenTitle(String equipment) {
    return 'Occupato: $equipment';
  }

  @override
  String takenSetsToDo(String name, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$name · $count serie da fare',
      one: '$name · 1 serie da fare',
    );
    return '$_temp0';
  }

  @override
  String get takenLater => 'Più tardi in questo allenamento';

  @override
  String takenDoFirst(String name) {
    return 'Fai prima $name';
  }

  @override
  String takenThenBack(String name) {
    return 'Poi torna a $name';
  }

  @override
  String get takenInstead => 'Ora qualcos’altro';

  @override
  String takenLastTime(String set) {
    return 'ultima volta $set';
  }

  @override
  String get takenNotDone => 'non ancora fatto';

  @override
  String get takenSwapped => 'Cambiato per questo allenamento';

  @override
  String takenMoved(String name, String first) {
    return '$name viene dopo $first';
  }

  @override
  String get actionLogging => 'Come si registrano le serie';

  @override
  String get actionEditSets => 'Modifica serie';

  @override
  String get editScopeTitle => 'Mantieni questa modifica per';

  @override
  String get editScopeToday => 'Solo oggi';

  @override
  String get editScopeRoutine => 'Oggi e la scheda';

  @override
  String get editScopeProgram => 'Oggi e i prossimi allenamenti del programma';

  @override
  String get editScopeProgramDetail =>
      'Le settimane successive mantengono le proprie serie previste. Un obiettivo RIR modificato si sposta dello stesso passo in ogni settimana; le altre modifiche valgono dove la settimana prevedeva lo stesso di oggi.';

  @override
  String get actionAddNote => 'Aggiungi nota';

  @override
  String get actionVideo => 'Video';

  @override
  String get actionExerciseHistory => 'Cronologia';

  @override
  String get actionSkip => 'Salta';

  @override
  String get skipExercise => 'Salta esercizio';

  @override
  String get actionUnskip => 'Fallo comunque';

  @override
  String get actionCompleteExercise => 'Completa esercizio';

  @override
  String get actionReopenExercise => 'Riapri esercizio';

  @override
  String get actionResetExercise => 'Azzera';

  @override
  String get resetExerciseTitle => 'Azzerare questo esercizio?';

  @override
  String get resetExerciseBody =>
      'Le serie registrate in questo allenamento verranno rimosse.';

  @override
  String get actionRemoveFromWorkout => 'Rimuovi dall’allenamento';

  @override
  String removeExerciseTitle(String name) {
    return 'Rimuovere $name?';
  }

  @override
  String removeExerciseBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count serie registrate verranno scartate.',
      one: '1 serie registrata verrà scartata.',
    );
    return '$_temp0 Il programma conserva l’esercizio.';
  }

  @override
  String get sectionWarmup => 'Riscaldamento';

  @override
  String get sectionWorking => 'Serie allenanti';

  @override
  String get addSet => 'Aggiungi serie';

  @override
  String get removeSet => 'Rimuovi serie';

  @override
  String get removeSetSwipe => 'Rimuovi';

  @override
  String get duplicateSetSwipe => 'Duplica';

  @override
  String get setRemoved => 'Serie rimossa';

  @override
  String get nextExercise => 'Prossimo esercizio';

  @override
  String startRest(String time) {
    return 'Riposa $time';
  }

  @override
  String restTaken(String time) {
    return 'riposo fatto $time';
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
    return '$change di peso';
  }

  @override
  String holdSecondsIn(int seconds, String position) {
    return 'tenuta $seconds s, $position';
  }

  @override
  String tempoHint(String tempo) {
    return 'tempo $tempo';
  }

  @override
  String get effortLight => 'leggero';

  @override
  String get effortModerate => 'moderato';

  @override
  String get effortHeavy => 'pesante';

  @override
  String get romPartialStretched => 'parziali in allungamento';

  @override
  String get romPartialShortened => 'parziali in contrazione';

  @override
  String get romFull => 'range completo';

  @override
  String get positionStretched => 'in allungamento';

  @override
  String get positionContracted => 'in contrazione';

  @override
  String get notesPill => 'Note';

  @override
  String notesCount(int count) {
    return 'Note · $count';
  }

  @override
  String get notesTitle => 'Note';

  @override
  String get notesEmpty => 'Ancora nessuna nota su questo esercizio.';

  @override
  String notePosition(int cycle, int week) {
    return 'ciclo $cycle, settimana $week';
  }

  @override
  String get noteEdited => 'modificata';

  @override
  String get editNote => 'Modifica nota';

  @override
  String get deleteNote => 'Elimina nota';

  @override
  String get deleteNoteTitle => 'Eliminare questa nota?';

  @override
  String get deleteNoteBody => 'Non si può recuperare.';

  @override
  String get noteHint => 'Com’è andata, una regolazione da ricordare…';

  @override
  String get alternativesPill => 'Alternative';

  @override
  String get alternativesTitle => 'Cambia esercizio';

  @override
  String alternativesFor(String name) {
    return 'Al posto di $name';
  }

  @override
  String get alternativeCurrent => 'Ora';

  @override
  String get alternativeOriginal => 'Programma';

  @override
  String get alternativesEmpty =>
      'Il piano non ha alternative per questo esercizio.';

  @override
  String get swapThisWorkout => 'Questo allenamento';

  @override
  String get swapFromNowOn => 'Da ora in poi';

  @override
  String get customExercise => 'Esercizio personalizzato';

  @override
  String get inputWeight => 'Peso';

  @override
  String get restKindSet => 'Riposo';

  @override
  String get restKindWarmup => 'Riposo di riscaldamento';

  @override
  String get restAlertsTitle => 'Avvisi del timer di riposo';

  @override
  String get restAlertsBody =>
      'Ricevi una notifica quando il riposo è finito, anche con l’app in background.';

  @override
  String get restAlertsLater => 'Non ora';

  @override
  String get restAlertsAllow => 'Attiva';

  @override
  String get restKindSuperset => 'Riposo della superserie';

  @override
  String get restShorter => '−15 s';

  @override
  String get restLonger => '+15 s';

  @override
  String get restSkip => 'Salta';

  @override
  String get restMinimise => 'Riduci timer';

  @override
  String get restExpand => 'Mostra timer';

  @override
  String get restOverTitle => 'Riposo finito';

  @override
  String get restRunningTitle => 'A riposo';

  @override
  String get restRunningBody => 'Il timer suona quando il riposo è finito.';

  @override
  String get restOverBody => 'È ora della prossima serie.';

  @override
  String restOverBodyFor(String name) {
    return 'Prossima serie: $name';
  }

  @override
  String get finishWorkout => 'Termina allenamento';

  @override
  String get workoutFinished => 'Allenamento finito';

  @override
  String get reopenWorkout => 'Riapri';

  @override
  String get workoutEdit => 'Modifica';

  @override
  String get workoutEditing => 'Modifica in corso';

  @override
  String get workoutEditDone => 'Fine';

  @override
  String get workoutTimesAction => 'Data e ora';

  @override
  String get workoutTimesTitle => 'Data e durata';

  @override
  String get workoutTimesHint =>
      'Le serie si spostano con l’allenamento. Cronologia, record e suggerimenti lo contano alla nuova data.';

  @override
  String get workoutTimesDay => 'Giorno';

  @override
  String get workoutTimesStart => 'Inizio';

  @override
  String get workoutTimesDuration => 'Durata';

  @override
  String get workoutTimesShorter => '5 minuti in meno';

  @override
  String get workoutTimesLonger => '5 minuti in più';

  @override
  String workoutTimesMinutes(int minutes) {
    return '$minutes min';
  }

  @override
  String get freeWorkout => 'Allenamento';

  @override
  String get columnSet => 'Serie';

  @override
  String get columnTarget => 'Obiettivo';

  @override
  String get columnLastTime => 'Ultima volta';

  @override
  String get columnPlan => 'Obiettivo · ultima';

  @override
  String get columnWeight => 'kg';

  @override
  String get columnWeightText => 'Carico';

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
    return 'Ultima volta · $date';
  }

  @override
  String lastTimeAt(String date, int week) {
    return 'Ultima volta · $date · settimana $week';
  }

  @override
  String get firstTime => 'Prima volta con questo esercizio';

  @override
  String previousSet(String value) {
    return 'ultima $value';
  }

  @override
  String restLabel(String rest) {
    return 'Riposo $rest';
  }

  @override
  String yourNote(String date) {
    return 'La tua nota · $date';
  }

  @override
  String get outsidePlan => 'Fuori piano';

  @override
  String get logSet => 'Registra serie';

  @override
  String get unlogSet => 'Annulla serie';

  @override
  String holdSeconds(int seconds) {
    return 'tenuta $seconds s';
  }

  @override
  String get unknownExercise => 'Esercizio sconosciuto';

  @override
  String get extRowTitle => 'Importa da un’altra app';

  @override
  String get extRowHint =>
      'Hevy, Strong, FitNotes, Fitbod, un CSV di Sore Today o la vecchia app SoreToday';

  @override
  String extPreviewTitle(String app) {
    return 'Importa da $app';
  }

  @override
  String extPreviewIntro(String app) {
    return 'Non è ancora salvato nulla. Controlla cosa arriva, poi importa. Gli allenamenti arrivano fuori da ogni programma, con i nomi che hanno in $app.';
  }

  @override
  String get extGroupContents => 'Cosa arriva';

  @override
  String get extWorkouts => 'Allenamenti';

  @override
  String get extSets => 'Serie';

  @override
  String get extDates => 'Date';

  @override
  String extDateRange(String from, String to) {
    return '$from – $to';
  }

  @override
  String get extMatched => 'Esercizi trovati';

  @override
  String get extCreated => 'Nuovi esercizi tuoi';

  @override
  String get extWalksGroup => 'Camminate';

  @override
  String get extWalks => 'Includi camminate';

  @override
  String extWalksHint(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count allenamenti del file sono solo una camminata.',
      one: '1 allenamento del file è solo una camminata.',
    );
    return '$_temp0';
  }

  @override
  String get extUnitGroup => 'Unità di peso';

  @override
  String get extUnitHint =>
      'Il file non indica l’unità dei pesi. Scegli quella con cui sono stati registrati.';

  @override
  String get extUnitKg => 'kg';

  @override
  String get extUnitLb => 'lb';

  @override
  String extDistanceNote(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count serie perdono la loro distanza',
      one: '1 serie perde la sua distanza',
    );
    return 'Questa app non conserva ancora le distanze: $_temp0. Peso, ripetizioni e tempo arrivano.';
  }

  @override
  String extSkippedNote(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count righe senza data, esercizio o valori misurati restano fuori.',
      one: '1 riga senza data, esercizio o valori misurati resta fuori.',
    );
    return '$_temp0';
  }

  @override
  String extUnmatchedGroup(int count) {
    return 'Non trovati nella libreria ($count)';
  }

  @override
  String get extUnmatchedBody =>
      'Ognuno diventa un tuo esercizio. Se sai a quale esercizio corrisponde, scegli quello.';

  @override
  String get extBecomesOwn => 'nuovo esercizio tuo';

  @override
  String extPickedAs(String name) {
    return 'come $name';
  }

  @override
  String get extPick => 'Scegli';

  @override
  String get extUnpick => 'Tienilo come mio esercizio';

  @override
  String extImportButton(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Importa $count allenamenti',
      one: 'Importa 1 allenamento',
    );
    return '$_temp0';
  }

  @override
  String extDoneBody(String app) {
    return 'La tua cronologia di $app è nel diario.';
  }

  @override
  String get extAdded => 'Nuovi allenamenti';

  @override
  String get extUpdated => 'Già presenti, aggiornati';

  @override
  String get extNewExercises => 'Nuovi esercizi';

  @override
  String get extErrorTitle => 'Impossibile importare questo file';

  @override
  String extErrorMissingColumn(String app, String column) {
    return 'Questa non è un’esportazione di $app: manca la colonna “$column”.';
  }

  @override
  String extErrorLooksLike(String other) {
    return 'Sembra un’esportazione di $other. Scegli $other.';
  }

  @override
  String extErrorEmpty(String app) {
    return 'Il file è vuoto. Esporta di nuovo la cronologia da $app.';
  }

  @override
  String extErrorNoSets(String app) {
    return 'Nessuna riga di questa esportazione di $app è una serie con data, esercizio e un valore misurato.';
  }

  @override
  String extErrorUnreadable(String app) {
    return 'Impossibile leggere il file. Scegli il file CSV esportato da $app.';
  }

  @override
  String get extErrorAgain => 'Scegli un altro file';

  @override
  String get extErrorClose => 'Chiudi';

  @override
  String get extSaveFailed =>
      'Impossibile importare gli allenamenti. Non è cambiato nulla.';

  @override
  String get shareMenu => 'Altro';

  @override
  String get shareAction => 'Condividi';

  @override
  String get shareRoutines => 'Condividi schede…';

  @override
  String get shareProgram => 'Condividi programma';

  @override
  String get shareImport => 'Importa il file di un piano';

  @override
  String get shareChooseRoutines => 'Quali schede?';

  @override
  String shareChooseButton(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Condividi $count schede',
      one: 'Condividi 1 scheda',
      zero: 'Scegli le schede',
    );
    return '$_temp0';
  }

  @override
  String get shareFailed => 'Impossibile condividere il file del piano';

  @override
  String shareImportTitle(String name) {
    return 'Importa “$name”';
  }

  @override
  String get shareImportTitlePlain => 'Importa questo piano';

  @override
  String shareRoutineCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count schede',
      one: '1 scheda',
    );
    return '$_temp0';
  }

  @override
  String shareProgramCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count programmi',
      one: '1 programma',
    );
    return '$_temp0';
  }

  @override
  String get shareImportBody =>
      'Una scheda o un programma che hai già da questo file viene aggiornato, il resto viene aggiunto. Non cambia nient’altro e non arriva alcun allenamento.';

  @override
  String get shareImportButton => 'Importa';

  @override
  String shareImported(int added, int updated) {
    return 'Piano importato: $added aggiunti, $updated aggiornati';
  }

  @override
  String get shareNotAPlan => 'Questo non è un file di piano di Sore Today';

  @override
  String get shareIsBackup =>
      'Questo è un backup completo. Ripristinalo in Impostazioni → Dati.';

  @override
  String get shareNewer =>
      'Questo piano viene da una versione più recente dell’app. Prima aggiorna l’app.';

  @override
  String get shareDamaged =>
      'Il file del piano è danneggiato e non può essere letto';

  @override
  String get shareReadFailed => 'Impossibile leggere il file';

  @override
  String get shareCardTitle => 'Condividi allenamento';

  @override
  String get shareCardSquare => 'Quadrato';

  @override
  String get shareCardStory => 'Storia';

  @override
  String get shareCardLight => 'Chiaro';

  @override
  String get shareCardDark => 'Scuro';

  @override
  String get shareCardHideWeights => 'Nascondi i pesi';

  @override
  String get shareCardHideBodyWeight => 'Nascondi il peso corporeo';

  @override
  String get shareCardFailed => 'Impossibile condividere l’immagine';

  @override
  String shareCardBodyWeight(String weight) {
    return 'Peso corporeo $weight';
  }

  @override
  String shareCardSets(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count serie',
      one: '1 serie',
    );
    return '$_temp0';
  }

  @override
  String shareCardMore(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '+$count altri esercizi',
      one: '+1 altro esercizio',
    );
    return '$_temp0';
  }

  @override
  String get shareCardImageLabel => 'Immagine dell’allenamento';

  @override
  String get gymSettingsGroup => 'Palestra';

  @override
  String get gymSettingsTitle => 'Palestre e attrezzatura';

  @override
  String get gymSettingsNone =>
      'Nessuna palestra: vengono proposti tutti gli esercizi';

  @override
  String gymEquipmentCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count attrezzi',
      one: '1 attrezzo',
      zero: 'Solo corpo libero',
    );
    return '$_temp0';
  }

  @override
  String get gymListTitle => 'Palestre';

  @override
  String get gymListIntro =>
      'Spunta ciò che c’è nella tua palestra. Gli esercizi per cui manca l’attrezzatura non ti intralciano.';

  @override
  String get gymListEmptyTitle => 'Ancora nessuna palestra';

  @override
  String get gymListEmptyBody =>
      'Aggiungi il posto dove ti alleni e spunta la sua attrezzatura.';

  @override
  String get gymAdd => 'Aggiungi palestra';

  @override
  String get gymActive => 'Ti alleni qui';

  @override
  String gymSetActive(String name) {
    return 'Allenati qui: $name';
  }

  @override
  String get gymNone => 'Nessuna palestra';

  @override
  String get gymNoneHint => 'Vengono proposti tutti gli esercizi';

  @override
  String get gymNew => 'Nuova palestra';

  @override
  String get gymEdit => 'Modifica palestra';

  @override
  String get gymName => 'Nome';

  @override
  String get gymNameHint => 'Casa, centro fitness…';

  @override
  String get gymDefaultName => 'La mia palestra';

  @override
  String get gymPresets => 'Parti da';

  @override
  String get gymPresetCommercial => 'Palestra grande';

  @override
  String get gymPresetCommercialHint => 'Tutto';

  @override
  String get gymPresetHome => 'Palestra in casa';

  @override
  String get gymPresetHomeHint => 'Manubri e una panca';

  @override
  String get gymPresetBodyweight => 'Corpo libero';

  @override
  String get gymPresetBodyweightHint => 'Nessuna attrezzatura';

  @override
  String get gymEquipment => 'Attrezzatura';

  @override
  String gymSelectedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count selezionati',
      one: '$count selezionato',
      zero: 'Nessuno selezionato',
    );
    return '$_temp0';
  }

  @override
  String get gymSummaryEmpty =>
      'Ancora nulla di selezionato, quindi vanno bene solo esercizi a corpo libero. Spunta qui sotto ciò che c’è in questa palestra.';

  @override
  String gymSummaryShowAll(int count) {
    return 'Mostra tutti ($count)';
  }

  @override
  String get gymSummaryShowLess => 'Mostra meno';

  @override
  String gymSummaryMore(int count) {
    return '+ altri $count';
  }

  @override
  String get gymGroupFreeWeights => 'Pesi liberi';

  @override
  String get gymGroupMachines => 'Macchine e cavi';

  @override
  String get gymGroupBodyweight => 'Corpo libero';

  @override
  String get gymGroupAccessories => 'Accessori';

  @override
  String gymGroupCount(int selected, int total) {
    return '$selected di $total';
  }

  @override
  String get gymSelectAll => 'Seleziona tutto';

  @override
  String get gymSelectNone => 'Deseleziona';

  @override
  String get gymCategoryFreeWeights => 'Pesi liberi';

  @override
  String get gymCategoryBenchesRacks => 'Panche e rack';

  @override
  String get gymCategoryCable => 'Cavi';

  @override
  String get gymCategoryMachines => 'Macchine';

  @override
  String get gymCategoryBandsSuspension => 'Elastici e sospensione';

  @override
  String get gymCategoryCardio => 'Cardio';

  @override
  String get gymCategoryAccessories => 'Accessori';

  @override
  String get gymPresetHotel => 'Hotel';

  @override
  String get gymPresetHotelHint => 'Manubri leggeri e cardio';

  @override
  String get gymPresetOutdoors => 'All’aperto';

  @override
  String get gymPresetOutdoorsHint => 'Sbarre in un parco';

  @override
  String get gymSearchHint => 'Cerca attrezzatura';

  @override
  String gymSearchNone(String query) {
    return 'Nessun attrezzo corrisponde a “$query”.';
  }

  @override
  String get gymWeights => 'Pesi';

  @override
  String get gymWeightsHint =>
      'I pesi presenti in questa palestra, così i suggerimenti si arrotondano a quelli.';

  @override
  String get gymWeightDumbbells => 'Manubri';

  @override
  String get gymWeightKettlebells => 'Kettlebell';

  @override
  String get gymWeightPlates => 'Bilanciere e dischi';

  @override
  String get gymWeightStack => 'Pacchi pesi delle macchine';

  @override
  String get gymWeightsUsual => 'Set abituale';

  @override
  String gymWeightsSummary(int count, String from, String to) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pesi',
      one: '1 peso',
    );
    return '$_temp0 · $from–$to';
  }

  @override
  String get gymWeightsPick => 'Tocca i pesi presenti in questa palestra.';

  @override
  String get gymWeightsUseUsual => 'Usa il set abituale';

  @override
  String get gymWeightsDone => 'Fine';

  @override
  String get gymPlatesFromSettings => 'Come in Impostazioni';

  @override
  String get gymPlatesOwn => 'Questa palestra ha bilanciere e dischi propri';

  @override
  String get gymPlatesOwnHint =>
      'Altrimenti si usano i bilancieri e i dischi delle Impostazioni.';

  @override
  String get gymPlatesBar => 'Bilanciere';

  @override
  String get gymPlatesSizes => 'Dischi';

  @override
  String get gymStackFrom => 'Minimo';

  @override
  String get gymStackTo => 'Massimo';

  @override
  String get gymStackStep => 'Passo';

  @override
  String gymStackSummary(String from, String to, String step) {
    return '$from–$to, passi da $step';
  }

  @override
  String get gymChipNone => 'Nessuna palestra';

  @override
  String gymChipLabel(String name) {
    return 'Ti alleni qui: $name. Cambia palestra';
  }

  @override
  String get gymSwitchTitle => 'Dove ti alleni?';

  @override
  String get gymManage => 'Gestisci palestre';

  @override
  String get gymNote => 'Nota';

  @override
  String get gymNoteHint => 'Orari di apertura, cosa manca…';

  @override
  String get gymMore => 'Altro';

  @override
  String get gymDuplicate => 'Duplica';

  @override
  String gymCopyName(String name) {
    return '$name (copia)';
  }

  @override
  String get gymDelete => 'Elimina palestra';

  @override
  String gymDeleteTitle(String name) {
    return 'Eliminare $name?';
  }

  @override
  String get gymDeleteBody =>
      'I tuoi allenamenti restano. Vengono eliminati solo la palestra e il suo elenco di attrezzi.';

  @override
  String gymFilterOn(String name) {
    return 'Solo ciò che consente $name';
  }

  @override
  String gymFilterHidden(int count, String name) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Altri $count fuori da $name',
      one: '1 altro fuori da $name',
    );
    return '$_temp0';
  }

  @override
  String get gymFilterShowAll => 'Mostra tutti gli esercizi';

  @override
  String gymMissing(String name, String equipment) {
    return '$name: manca $equipment.';
  }

  @override
  String gymSuggested(String name) {
    return 'Possibili qui: $name';
  }

  @override
  String get gymSuggestedAny => 'Stesso muscolo';

  @override
  String get gymSuggestedNone =>
      'Qui non è possibile nulla per questo muscolo.';

  @override
  String get gymChooseFromLibrary => 'Scegli dalla libreria';

  @override
  String get gymTrainedBefore => 'Già allenati';

  @override
  String get recTitle => 'Recupero';

  @override
  String get recAllFresh => 'È tutto recuperato';

  @override
  String get recAllFreshBody =>
      'Allenati e la mappa mostrerà cosa ha bisogno di recupero.';

  @override
  String get recFront => 'Fronte';

  @override
  String get recBack => 'Retro';

  @override
  String get recLegendTired => 'Affaticato';

  @override
  String get recLegendFresh => 'Fresco';

  @override
  String get recFresh => 'Fresco';

  @override
  String recReadyIn(String time) {
    return 'fresco tra $time';
  }

  @override
  String recDaysHours(int days, int hours) {
    return '$days g $hours h';
  }

  @override
  String recDays(int days) {
    return '$days g';
  }

  @override
  String recHours(int hours) {
    return '$hours h';
  }

  @override
  String get recUnderHour => 'meno di 1 h';

  @override
  String recPercent(int percent) {
    return '$percent%';
  }

  @override
  String get recReady => 'Pronti da allenare';

  @override
  String get recResting => 'Da far recuperare';

  @override
  String recCardFresh(String muscles) {
    return 'Freschi: $muscles';
  }

  @override
  String recCardTired(String muscles) {
    return 'In recupero: $muscles';
  }

  @override
  String get recOpenMap => 'Mappa del recupero';

  @override
  String get recGenerate => 'Genera allenamento';

  @override
  String get recGenerateHint =>
      'In base ai muscoli freschi e a ciò che c’è in palestra';

  @override
  String get recHowTitle => 'Come viene stimato';

  @override
  String get recHowBody =>
      'Le serie impegnative affaticano del tutto il muscolo principale dell’esercizio e in parte quelli di supporto. I muscoli piccoli recuperano in circa due giorni, quelli grandi in un massimo di quattro.';

  @override
  String get genGym => 'Palestra';

  @override
  String get genGymNone => 'Nessuna palestra: tutti gli esercizi';

  @override
  String get genManageGyms => 'Gestisci palestre';

  @override
  String get genMinutes => 'Tempo';

  @override
  String get genFocusAuto => 'Auto';

  @override
  String get genFocusFullBody => 'Full body';

  @override
  String get genFocusUpper => 'Parte alta';

  @override
  String get genFocusLower => 'Parte bassa';

  @override
  String get genFocusPush => 'Push';

  @override
  String get genFocusPull => 'Pull';

  @override
  String get genFocusLegs => 'Gambe';

  @override
  String get genRirHint =>
      'Le serie allenanti indicano quante ripetizioni lasciare in riserva';

  @override
  String genAutoPicked(String focus) {
    return 'Scelta automatica: $focus, i muscoli più freschi di oggi';
  }

  @override
  String genSets(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count serie',
      one: '1 serie',
    );
    return '$_temp0';
  }

  @override
  String genAbout(int minutes) {
    return 'circa $minutes min';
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
      other: '$count riscaldamenti',
      one: '1 riscaldamento',
    );
    return '$_temp0';
  }

  @override
  String get genReplace => 'Sostituisci';

  @override
  String get genRemove => 'Rimuovi';

  @override
  String genReplaceTitle(String name) {
    return 'Sostituisci $name';
  }

  @override
  String get genShuffle => 'Mescola';

  @override
  String get genStart => 'Inizia allenamento';

  @override
  String get genStartFailed => 'Impossibile iniziare l’allenamento';

  @override
  String get genEmptyTitle => 'Nulla tra cui scegliere';

  @override
  String get genEmptyBody =>
      'Questa palestra non ha attrezzatura per questo focus. Prova un’altra palestra o un altro focus.';

  @override
  String genWorkoutName(String focus) {
    return '$focus · generato';
  }

  @override
  String get settingsGroupAppearance => 'Aspetto';

  @override
  String get settingsGroupUnits => 'Unità';

  @override
  String get settingsGroupTimer => 'Timer di riposo';

  @override
  String get settingsGroupWorkout => 'Allenamento';

  @override
  String get settingsGroupPlates => 'Calcolo dei dischi';

  @override
  String get settingsGroupProgram => 'Programma';

  @override
  String get settingsGroupData => 'Dati';

  @override
  String get settingsGroupAccount => 'Account';

  @override
  String get settingsGroupAbout => 'Info';

  @override
  String get settingsTheme => 'Tema';

  @override
  String get settingsThemeSystem => 'Sistema';

  @override
  String get settingsThemeLight => 'Chiaro';

  @override
  String get settingsThemeDark => 'Scuro';

  @override
  String get settingsWeightUnit => 'Unità di peso';

  @override
  String get settingsUnitKg => 'Chilogrammi';

  @override
  String get settingsUnitLb => 'Libbre';

  @override
  String get settingsUnitHint =>
      'I pesi sono sempre salvati in chilogrammi e convertiti per la visualizzazione, quindi il cambio non modifica mai il diario.';

  @override
  String get settingsTimerEnabled => 'Timer di riposo';

  @override
  String get settingsTimerEnabledOn =>
      'Parte da solo quando registri una serie.';

  @override
  String get settingsTimerEnabledOff => 'Disattivato. Non parte mai da solo.';

  @override
  String get settingsTimerStyle => 'Aspetto';

  @override
  String get settingsTimerStyleNormal => 'Riquadro';

  @override
  String get settingsTimerStyleMini => 'Mini';

  @override
  String get settingsTimerStyleAutomatic => 'Auto';

  @override
  String get settingsTimerStyleNormalHint =>
      'Un riquadro completo in fondo allo schermo.';

  @override
  String get settingsTimerStyleMiniHint => 'Un piccolo cerchio nell’angolo.';

  @override
  String get settingsTimerStyleAutomaticHint =>
      'Un riquadro che dopo 15 secondi si riduce a un cerchio.';

  @override
  String get settingsTimerBeep => 'Suono';

  @override
  String get settingsTimerBeepOff => 'No';

  @override
  String get settingsTimerBeepEnd => 'Fine';

  @override
  String get settingsTimerBeepLast5 => '5 s';

  @override
  String get settingsTimerBeepLast10 => '10 s';

  @override
  String get settingsTimerBeepOffHint => 'Nessun suono.';

  @override
  String get settingsTimerBeepEndHint =>
      'Un segnale quando il riposo è finito.';

  @override
  String get settingsTimerBeepLast5Hint =>
      'Segnali negli ultimi 5 secondi e alla fine. Con il telefono bloccato si sente solo quello finale.';

  @override
  String get settingsTimerBeepLast10Hint =>
      'Segnali negli ultimi 10 secondi e alla fine. Con il telefono bloccato si sente solo quello finale.';

  @override
  String get settingsTimerLockedSilent => 'Consenti notifiche';

  @override
  String get settingsTimerLockedSilentHint =>
      'Le notifiche sono disattivate, quindi un riposo che finisce con il telefono bloccato o l’app in background non emette alcun suono.';

  @override
  String get settingsTimerLowersAudio => 'Abbassa l’altro audio';

  @override
  String get settingsTimerLowersAudioHint =>
      'Abbassa musica o podcast mentre il timer suona.';

  @override
  String get settingsTimerVibration => 'Vibrazione';

  @override
  String get settingsTimerVibrationHint => 'Vibra quando il riposo è finito.';

  @override
  String get settingsExtraSets => 'Serie extra';

  @override
  String get settingsExtraSetsHint =>
      'Aggiungi o rimuovi serie allenanti durante un allenamento.';

  @override
  String get settingsProgressTips => 'Suggerimenti di progressione';

  @override
  String get settingsProgressTipsHint =>
      'Suggerimenti di peso e ripetizioni per serie di riscaldamento e serie allenanti.';

  @override
  String get settingsPlatesCalculator => 'Calcolo dei dischi';

  @override
  String get settingsPlatesCalculatorHint =>
      'Mostra quali dischi caricare su ogni lato.';

  @override
  String get settingsPlatesConfig => 'Bilancieri e dischi';

  @override
  String settingsPlatesSummary(String bar, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dischi',
      one: '1 disco',
    );
    return 'Bilanciere $bar · $_temp0';
  }

  @override
  String settingsPlatesUnitHint(String unit) {
    return 'Qui è tutto in $unit. L’unità si cambia in Impostazioni.';
  }

  @override
  String get settingsPlatesGroupBars => 'Bilancieri';

  @override
  String get settingsPlatesBarbell => 'Bilanciere';

  @override
  String get settingsPlatesDumbbell => 'Impugnatura del manubrio';

  @override
  String get settingsPlatesDumbbellHint =>
      'L’impugnatura vuota di un manubrio caricabile.';

  @override
  String get settingsPlatesOtherBar => 'Altro bilanciere';

  @override
  String get settingsPlatesOtherBarHint => 'Un bilanciere EZ o uno corto.';

  @override
  String get settingsPlatesGroupPlates => 'Dischi';

  @override
  String get settingsPlatesListHint =>
      'Tutti i tagli di dischi che puoi caricare. Toccane uno per rimuoverlo.';

  @override
  String get settingsPlatesAdd => 'Aggiungi';

  @override
  String get settingsPlatesAddHint => 'Nuovo disco';

  @override
  String get settingsPlatesInvalid => 'Inserisci un peso maggiore di zero.';

  @override
  String get settingsPlatesDuplicate => 'Questo disco è già nell’elenco.';

  @override
  String settingsPlatesRemove(String plate) {
    return 'Rimuovi $plate';
  }

  @override
  String get settingsPlatesRestore => 'Ripristina predefiniti';

  @override
  String get settingsShowSchedule => 'Calendario settimanale';

  @override
  String get settingsShowScheduleHint =>
      'Mostra il calendario dei giorni di allenamento e di riposo insieme ai giorni della settimana.';

  @override
  String get settingsDataExport => 'Esporta un backup';

  @override
  String get settingsDataExportHint =>
      'Programmi, esercizi, allenamenti, note, impostazioni e dati sulla salute in un unico file.';

  @override
  String get settingsAutoBackup => 'Backup automatico';

  @override
  String settingsAutoBackupOffHint(String store) {
    return 'Disattivato. Dopo ogni esercizio e ogni allenamento che finisci, aggiorna un unico file di backup in una cartella a tua scelta. Non include dati sulla salute, frequenza cardiaca e allenamenti da $store; Esporta un backup li include.';
  }

  @override
  String settingsAutoBackupOnHint(String folder, String store) {
    return 'Attivo. Dopo ogni esercizio e ogni allenamento che finisci, il file di backup in $folder viene aggiornato. Non include dati sulla salute, frequenza cardiaca e allenamenti da $store.';
  }

  @override
  String settingsAutoBackupLastSaved(String folder, String store, String when) {
    return 'Attivo. Dopo ogni esercizio e ogni allenamento che finisci, il file di backup in $folder viene aggiornato. Non include dati sulla salute, frequenza cardiaca e allenamenti da $store. Ultimo: $when.';
  }

  @override
  String settingsAutoBackupFolderLost(String folder) {
    return '$folder non è più raggiungibile. Tocca per scegliere di nuovo la cartella.';
  }

  @override
  String settingsAutoBackupFailed(String folder) {
    return 'L’ultimo backup in $folder non è stato salvato. Tocca per riprovare.';
  }

  @override
  String get settingsAutoBackupSomeFolder => 'la tua cartella';

  @override
  String get settingsAutoBackupNow => 'Esegui backup ora';

  @override
  String get settingsAutoBackupChangeFolder => 'Scegli un’altra cartella';

  @override
  String get settingsAutoBackupTurnOff => 'Disattiva';

  @override
  String settingsAutoBackupTurnedOn(String folder) {
    return 'I backup verranno salvati in $folder';
  }

  @override
  String settingsAutoBackupSaved(String folder) {
    return 'Backup salvato in $folder';
  }

  @override
  String settingsAutoBackupNotSaved(String folder) {
    return 'Impossibile salvare il backup in $folder';
  }

  @override
  String get settingsAutoBackupNoFolder => 'Impossibile aprire quella cartella';

  @override
  String get settingsAutoBackupTurnedOff => 'Backup automatico disattivato';

  @override
  String get settingsDataExportCsv => 'Esporta CSV';

  @override
  String get settingsDataExportCsvHint =>
      'Allenamenti, peso corporeo, misure e giorni di Benessere come file per fogli di calcolo.';

  @override
  String get settingsDataExportCsvEmpty => 'Ancora nulla da esportare';

  @override
  String get settingsDataImport => 'Importa da un file';

  @override
  String get settingsDataImportHint =>
      'Un backup di Sore Today o un’esportazione della vecchia app SoreToday.';

  @override
  String get settingsDataDeleteHistory => 'Elimina cronologia allenamenti';

  @override
  String get settingsDataDeleteHistoryHint =>
      'Rimuove tutti gli allenamenti e le serie registrate.';

  @override
  String get settingsDataDeleteEverything => 'Elimina tutto';

  @override
  String get settingsDataDeleteEverythingHint =>
      'Rimuove piani, allenamenti, peso corporeo, misure e dati Benessere. Le impostazioni restano.';

  @override
  String get settingsDataExportFailed => 'Impossibile esportare i tuoi dati';

  @override
  String get settingsDataImportNotRecognised =>
      'Questo file non è né un backup di Sore Today né un’esportazione SoreToday';

  @override
  String get settingsDataImportNewer =>
      'Questo backup viene da una versione più recente dell’app. Aggiorna l’app e riprova.';

  @override
  String get settingsDataImportDamaged =>
      'Questo backup è danneggiato e non può essere letto. Non è cambiato nulla.';

  @override
  String get settingsDataImportFailed =>
      'Impossibile importare il file. Non è cambiato nulla.';

  @override
  String get settingsDataImportDoneTitle => 'Importazione completata';

  @override
  String get settingsDataImportBackupBody =>
      'Il backup è stato aggiunto a ciò che c’era già; quanto era presente in entrambi ora corrisponde al backup.';

  @override
  String settingsDataImportLegacyBody(String program) {
    return 'Ora segui il programma $program.';
  }

  @override
  String get settingsDataResultPrograms => 'Programmi';

  @override
  String get settingsDataResultExercises => 'Esercizi';

  @override
  String get settingsDataResultWorkouts => 'Allenamenti';

  @override
  String get settingsDataResultSets => 'Serie';

  @override
  String get settingsDataResultNotes => 'Note';

  @override
  String get settingsDataResultSettings => 'Impostazioni riprese';

  @override
  String settingsDataWarnings(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count cose da controllare',
      one: '1 cosa da controllare',
    );
    return '$_temp0';
  }

  @override
  String get settingsDataDone => 'Fine';

  @override
  String get settingsDataHistoryDeleted => 'Cronologia allenamenti eliminata';

  @override
  String get settingsDataEverythingDeleted => 'Tutti i dati eliminati';

  @override
  String get settingsDataDeleteFailed =>
      'Impossibile eliminare. Non è cambiato nulla.';

  @override
  String get settingsDataDeleteHistoryTitle =>
      'Eliminare la cronologia allenamenti?';

  @override
  String get settingsDataDeleteHistoryBody =>
      'Tutti gli allenamenti e le serie registrate spariranno per sempre. Programmi, esercizi, note e impostazioni restano.';

  @override
  String get settingsDataDeleteEverythingTitle => 'Eliminare tutto?';

  @override
  String get settingsDataDeleteEverythingBody =>
      'Programmi, schede, esercizi, allenamenti, note, palestre, peso corporeo, misure, foto dei progressi e dati Benessere spariranno per sempre. Restano solo le tue impostazioni. Se potresti rivolerli, prima esporta un backup; le foto non sono incluse.';

  @override
  String get settingsDataConfirmWord => 'ELIMINA';

  @override
  String settingsDataConfirmPrompt(String word) {
    return 'Scrivi $word per confermare';
  }

  @override
  String get settingsDataConfirmCancel => 'Annulla';

  @override
  String get settingsDataConfirmDelete => 'Elimina per sempre';

  @override
  String get settingsAccountTitle => 'Accesso e sincronizzazione';

  @override
  String get settingsAccountBody =>
      'Accedi per tenere i tuoi allenamenti al sicuro e uguali su ogni dispositivo. Senza account tutto resta su questo telefono.';

  @override
  String get settingsAccountApple => 'Accedi con Apple';

  @override
  String get settingsAccountGoogle => 'Accedi con Google';

  @override
  String get settingsAccountEmail => 'Accedi con l’email';

  @override
  String get accountTermsNote =>
      'Accedendo accetti i Termini di utilizzo. L’Informativa sulla privacy spiega cosa viene conservato e come eliminarlo.';

  @override
  String accountTermsNoteOther(String name) {
    return 'Accedendo accetti i Termini di utilizzo. $name è gestito da altri: chiedi a loro come trattano i tuoi dati.';
  }

  @override
  String get accountSignedIn => 'Accesso effettuato';

  @override
  String get accountSyncNow => 'Sincronizza ora';

  @override
  String get accountSyncing => 'Sincronizzazione…';

  @override
  String accountLastSynced(String time) {
    return 'Ultima sincronizzazione: $time';
  }

  @override
  String get accountNeverSynced => 'Non ancora sincronizzato';

  @override
  String get accountSyncOffline =>
      'Nessuna connessione. Le modifiche aspettano su questo telefono e verranno caricate più tardi.';

  @override
  String get accountSyncSignedOut =>
      'La sessione è scaduta. Accedi di nuovo per continuare a sincronizzare.';

  @override
  String get accountSyncServer =>
      'Il server non ha accettato le modifiche. Restano su questo telefono; riprova più tardi.';

  @override
  String get accountSignOut => 'Esci';

  @override
  String get accountSignOutTitle => 'Uscire dall’account?';

  @override
  String get accountSignOutBody =>
      'I tuoi dati restano su questo telefono. Ciò che modifichi senza accesso viene caricato quando accedi di nuovo.';

  @override
  String get accountDelete => 'Elimina account';

  @override
  String get accountDeleteTitle => 'Eliminare il tuo account?';

  @override
  String get accountDeleteBody =>
      'Il tuo account e tutto ciò che vi è sincronizzato vengono eliminati per sempre dal server. Ciò che è su questo telefono resta qui.';

  @override
  String get accountDeleteDone => 'Account eliminato';

  @override
  String get accountSignInStaysTitle =>
      'I tuoi dati sono eliminati, il tuo accesso no';

  @override
  String accountSignInStaysOurs(String email) {
    return 'Tutto ciò che era nel tuo account è stato eliminato. Non è stato possibile eliminare l’accesso con il tuo indirizzo email. Scrivi a $email e lo eliminiamo.';
  }

  @override
  String get accountSignInStaysOther =>
      'Tutto ciò che era nel tuo account è stato eliminato. Non è stato possibile eliminare l’accesso con il tuo indirizzo email. Chiedi a chi gestisce questo server di eliminarlo.';

  @override
  String get accountDeleteFailed =>
      'Impossibile eliminare l’account. Riprova quando sei online.';

  @override
  String get accountEmailHint => 'Email';

  @override
  String get accountEmailSend => 'Invia codice';

  @override
  String accountEmailSent(String email) {
    return 'Abbiamo inviato un codice a $email. Inseriscilo qui o apri il link dell’email su questo telefono.';
  }

  @override
  String get accountCodeHint => 'Codice dall’email';

  @override
  String get accountCodeVerify => 'Accedi';

  @override
  String get accountSignInWrongCode =>
      'Il codice non ha funzionato. Controllalo o chiedine uno nuovo.';

  @override
  String get accountSignInOffline =>
      'Nessuna connessione. Riprova quando sei online.';

  @override
  String get accountSignInFailed => 'Accesso non riuscito. Riprova.';

  @override
  String get accountSwitchTitle =>
      'Questo telefono contiene i dati di un altro account';

  @override
  String get accountSwitchBody =>
      'Gli allenamenti su questo telefono appartengono all’account usato prima e non vengono mescolati con questo. Se vuoi conservarli, prima fai un backup, poi sostituiscili con i dati di questo account.';

  @override
  String get accountSwitchBackup => 'Prima fai un backup';

  @override
  String get accountSwitchReplace => 'Sostituisci con questo account';

  @override
  String get accountSwitchCancel => 'Esci di nuovo';

  @override
  String get settingsAboutVersion => 'Versione';

  @override
  String settingsAboutVersionValue(String version, String build) {
    return '$version ($build)';
  }

  @override
  String get settingsAboutPrivacy => 'Informativa sulla privacy';

  @override
  String get settingsAboutTerms => 'Termini di utilizzo';

  @override
  String get settingsAboutSupport => 'Assistenza';

  @override
  String get settingsAboutHealth => 'Non è un dispositivo medico';

  @override
  String get settingsAboutHealthHint =>
      'Prontezza, recupero ed età biologica sono stime. Consulta un medico prima di iniziare ad allenarti o se qualcosa ti fa male.';

  @override
  String get settingsAboutLicences => 'Licenze';

  @override
  String get settingsAboutLicencesHint => 'Software open source in questa app.';

  @override
  String get mediaPlay => 'Avvia animazione';

  @override
  String get mediaPause => 'Metti in pausa l’animazione';

  @override
  String get mediaShow => 'Mostra il movimento';

  @override
  String get mediaWrongPicture => 'Immagine sbagliata?';

  @override
  String get mediaPictureChoose => 'Scegli l’esercizio giusto';

  @override
  String get mediaPictureNone => 'Non mostrare immagini';

  @override
  String get tabToday => 'Oggi';

  @override
  String get tabWorkouts => 'Allenamenti';

  @override
  String get quickEmpty => 'Vuoto';

  @override
  String get quickSmart => 'Smart';

  @override
  String get quickCardio => 'Cardio';

  @override
  String get quickEmptyCaption => 'Aggiungi man mano';

  @override
  String quickSmartCaption(String what, int minutes) {
    return '$what · $minutes min';
  }

  @override
  String get wkProgramTitle => 'Programma';

  @override
  String get wkAllPrograms => 'Tutti i programmi';

  @override
  String planWeek(String unit, int week) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'Ciclo',
      'other': 'Settimana',
    });
    return '$_temp0 $week';
  }

  @override
  String wkWeekOf(String unit, int week, int weeks) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'Ciclo',
      'other': 'Settimana',
    });
    return '$_temp0 $week di $weeks';
  }

  @override
  String wkDaysAWeek(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count giorni a settimana',
      one: '1 giorno a settimana',
    );
    return '$_temp0';
  }

  @override
  String wkCycleDone(String unit) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'Giro',
      'other': 'Ciclo',
    });
    return '$_temp0 fatto';
  }

  @override
  String get wkDayToday => 'Oggi';

  @override
  String get wkDayUpNext => 'Prossimo';

  @override
  String get wkOpenProgram => 'Apri programma';

  @override
  String get wkNoProgramTitle => 'Allenati con un programma';

  @override
  String get wkNoProgramBody =>
      'Un programma pianifica le tue settimane: quali giorni, quali esercizi e con quanto sforzo. Oggi ti mostra poi ogni giorno.';

  @override
  String get wkRoutinesTitle => 'Le mie schede';

  @override
  String wkSeeAll(int count) {
    return 'Vedi tutte ($count)';
  }

  @override
  String wkFolderLine(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Cartella · $count schede',
      one: 'Cartella · 1 scheda',
    );
    return '$_temp0';
  }

  @override
  String get wkNoRoutinesLine =>
      'I tuoi allenamenti, da iniziare in qualsiasi giorno.';

  @override
  String get wkPlansTitle => 'Parti da un piano';

  @override
  String get wkReadyMade => 'Piani già pronti';

  @override
  String get wkReadyMadeSub =>
      'Programmi e schede da aggiungere e personalizzare';

  @override
  String get wkImport => 'Importa';

  @override
  String get wkImportSub =>
      'Il file di un piano, un programma o la tua cronologia';

  @override
  String get wkNewProgramSub =>
      'Le tue settimane e i tuoi giorni, creati da zero';

  @override
  String get wkImportPlanFile => 'Il file di un piano';

  @override
  String get wkImportPlanFileSub =>
      'Schede o un programma condivisi da qualcuno';

  @override
  String get wkImportProgram => 'Un programma o un’esportazione SoreToday';

  @override
  String get wkImportProgramSub =>
      'Il file di un programma, o tutto dalla vecchia app';

  @override
  String get wkImportHistory => 'Cronologia da un’altra app';

  @override
  String get wkImportHistorySub => 'Hevy, Strong, FitNotes o Fitbod';

  @override
  String get wkSearch => 'Cerca';

  @override
  String get wkSearchHint => 'Schede e programmi';

  @override
  String wkSearchNothing(String query) {
    return 'Nessun risultato per “$query”';
  }

  @override
  String get wkActiveProgram => 'Lo segui ora';

  @override
  String get progressEmptyTitle => 'Qui vedrai i tuoi progressi';

  @override
  String get progressEmptyBody =>
      'Grafici, record, volume muscolare e recupero si riempiono man mano che ti alleni. Peso e misure puoi registrarli qui sopra quando vuoi.';

  @override
  String get progressEmptyAction => 'Inizia il tuo primo allenamento';

  @override
  String gymChipToday(String name) {
    return '$name · oggi';
  }

  @override
  String get gymTodayTitle => 'Dove ti alleni oggi?';

  @override
  String get gymTodayYours => 'Le tue palestre';

  @override
  String get gymTodayTravelling => 'Oggi in viaggio';

  @override
  String gymUsualName(String name) {
    return '$name (abituale)';
  }

  @override
  String gymMakeUsual(String name) {
    return 'Imposta $name come palestra abituale';
  }

  @override
  String get gymTravelHotel => 'Palestra dell’hotel';

  @override
  String get gymTravelOutdoors => 'Parco o all’aperto';

  @override
  String get gymTravelBodyweight => 'Nessuna attrezzatura';

  @override
  String smartTodayMinutes(int minutes) {
    return '~$minutes min';
  }

  @override
  String get smartTodaySetProfile =>
      'Imposta il tuo obiettivo per proposte più adatte';

  @override
  String get smartTodayAdjust => 'Regola';

  @override
  String get todayPickDay => 'Scegli un altro giorno';

  @override
  String todayPickDayTitle(String unit, int week) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'Ciclo',
      'other': 'Settimana',
    });
    return '$_temp0 $week: scegli un giorno';
  }

  @override
  String todayPickDayOption(String day, String status) {
    return '$day · $status';
  }

  @override
  String get todayModeProgram => 'Programma';

  @override
  String get todayModeRoutine => 'Scheda';

  @override
  String get todayModeSmart => 'Smart';

  @override
  String get todayNoProgramBody =>
      'Un programma pianifica le settimane per te: quali giorni, quali esercizi e con quanto sforzo. Scegline uno già pronto, oppure allenati con le tue schede o con un allenamento Smart.';

  @override
  String get todayEmptyWorkoutHint =>
      'Un allenamento vuoto parte senza esercizi: li aggiungi man mano.';

  @override
  String get glanceStrength => 'Forza';

  @override
  String glanceOf(int done, int total) {
    return '$done di $total';
  }

  @override
  String glanceDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'giorni',
      one: 'giorno',
    );
    return '$_temp0';
  }

  @override
  String get glanceMinutes => 'minuti';

  @override
  String get glanceRecovery => 'Recupero';

  @override
  String get glanceFresh => 'Fresco';

  @override
  String get glanceAllReady => 'tutti i muscoli pronti';

  @override
  String get glanceResting => 'ancora in recupero';

  @override
  String get tabProgress => 'Progressi';

  @override
  String get tabProfile => 'Profilo';

  @override
  String get workoutsHistory => 'Cronologia';

  @override
  String get exLinkLibrary => 'Collega a un esercizio della libreria';

  @override
  String get exLinkedLibrary => 'Esercizio della libreria';

  @override
  String get exUnlinkLibrary => 'Scollega';

  @override
  String get exLinkPickLibrary => 'Scegli un esercizio dalla libreria';

  @override
  String get exHistoryAllWorkouts => 'Tutti gli allenamenti';

  @override
  String get exHistoryOutsidePrograms => 'Fuori programma';

  @override
  String get exHistoryAllWeeks => 'Tutte le settimane';

  @override
  String get exHistoryFilterTitle => 'Mostra allenamenti';

  @override
  String get exHistoryWeekTitle => 'Settimana';

  @override
  String exHistoryWeek(int week) {
    return 'Settimana $week';
  }

  @override
  String get libMuscleNeck => 'Collo';

  @override
  String get libMuscleFrontDelts => 'Deltoidi anteriori';

  @override
  String get libMuscleObliques => 'Obliqui';

  @override
  String get libMuscleSerratus => 'Dentato';

  @override
  String get libMuscleAbductors => 'Abduttori';

  @override
  String get libMuscleHipFlexors => 'Flessori dell’anca';

  @override
  String get libRegionChest => 'Petto';

  @override
  String get libRegionBack => 'Schiena';

  @override
  String get libRegionShoulders => 'Spalle';

  @override
  String get libRegionArms => 'Braccia';

  @override
  String get libRegionCore => 'Core';

  @override
  String get libRegionLegs => 'Gambe';

  @override
  String get libRegionCardio => 'Cardio';

  @override
  String get libRegionOther => 'Altro';

  @override
  String get libEqBodyweight => 'Corpo libero';

  @override
  String get libEqBarbell => 'Bilanciere';

  @override
  String get libEqDumbbell => 'Manubri';

  @override
  String get libEqKettlebell => 'Kettlebell';

  @override
  String get libEqEzBar => 'Bilanciere EZ';

  @override
  String get libEqTrapBar => 'Trap bar';

  @override
  String get libEqCable => 'Cavo';

  @override
  String get libEqMachine => 'Macchina';

  @override
  String get libEqSmithMachine => 'Multipower';

  @override
  String get libEqSledMachine => 'Leg press / hack squat';

  @override
  String get libEqBand => 'Elastico';

  @override
  String get libEqPullUpBar => 'Sbarra per trazioni';

  @override
  String get libEqDipStation => 'Parallele per dip';

  @override
  String get libEqBench => 'Panca';

  @override
  String get libEqAddedWeight => 'Zavorra';

  @override
  String get libEqStabilityBall => 'Fitball';

  @override
  String get libEqMedicineBall => 'Palla medica';

  @override
  String get libEqBosu => 'Bosu';

  @override
  String get libEqFoamRoller => 'Foam roller';

  @override
  String get libEqAbWheel => 'Ab wheel';

  @override
  String get libEqRope => 'Corda';

  @override
  String get libEqCardioMachine => 'Macchina cardio';

  @override
  String get libEqOther => 'Altro';

  @override
  String get libSourceAll => 'Tutti';

  @override
  String get libSourceUsed => 'Usati';

  @override
  String get libSourceMine => 'Miei';

  @override
  String get libSourceLibrary => 'Libreria';

  @override
  String get libFilterMuscle => 'Muscolo';

  @override
  String get libFilterEquipment => 'Attrezzatura';

  @override
  String get libFilterAllMuscles => 'Tutti i muscoli';

  @override
  String get libFilterAnyEquipment => 'Tutta l’attrezzatura';

  @override
  String get libFilterClear => 'Cancella';

  @override
  String get libNoMuscle => 'Nessuno';

  @override
  String get libFieldSecondary => 'Allena anche';

  @override
  String get libChoose => 'Scegli';

  @override
  String get libDone => 'Fine';

  @override
  String get libSteps => 'Come si esegue';

  @override
  String get libNoVideo => 'Ancora nessun video';

  @override
  String get libAddVideo => 'Aggiungi link video';

  @override
  String get libVideoLink => 'Link video';

  @override
  String get libVideoSheetBody =>
      'Incolla un link di YouTube e l’esercizio avrà la sua anteprima.';

  @override
  String get libVideoHint => 'https://youtu.be/…';

  @override
  String get libVideoRemove => 'Rimuovi link';

  @override
  String get libPickerTitle => 'Scegli esercizio';

  @override
  String get libPickerRecent => 'Recenti';

  @override
  String get libPickerOther => 'Altri esercizi';

  @override
  String get libPickerDetails => 'Dettagli esercizio';

  @override
  String libShowResults(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Mostra $count esercizi',
      one: 'Mostra 1 esercizio',
      zero: 'Nessun esercizio',
    );
    return '$_temp0';
  }

  @override
  String libFilterMuscleCount(int count) {
    return '$count muscoli';
  }

  @override
  String libFilterEquipmentCount(int count) {
    return 'Attrezzatura · $count';
  }

  @override
  String libStepCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count passaggi',
      one: '1 passaggio',
    );
    return '$_temp0';
  }

  @override
  String libPickerCreate(String name) {
    return 'Crea “$name”';
  }

  @override
  String get actionSave => 'Salva';

  @override
  String get actionDelete => 'Elimina';

  @override
  String get statRecord => 'Record personale';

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
      other: '$count allenamenti',
      one: '1 allenamento',
    );
    return '$_temp0';
  }

  @override
  String get statToday => 'Oggi';

  @override
  String get statYesterday => 'Ieri';

  @override
  String statDaysAgo(int days) {
    return '$days giorni fa';
  }

  @override
  String statCycleWeek(int cycle, int week) {
    return 'Ciclo $cycle · Settimana $week';
  }

  @override
  String get muscleChest => 'Petto';

  @override
  String get muscleBack => 'Schiena';

  @override
  String get muscleLats => 'Dorsali';

  @override
  String get muscleMidBack => 'Schiena centrale';

  @override
  String get muscleLowerBack => 'Lombari';

  @override
  String get muscleTraps => 'Trapezi';

  @override
  String get muscleShoulders => 'Spalle';

  @override
  String get muscleSideDelts => 'Deltoidi laterali';

  @override
  String get muscleRearDelts => 'Deltoidi posteriori';

  @override
  String get muscleBiceps => 'Bicipiti';

  @override
  String get muscleTriceps => 'Tricipiti';

  @override
  String get muscleForearms => 'Avambracci';

  @override
  String get muscleAbs => 'Addominali';

  @override
  String get muscleGlutes => 'Glutei';

  @override
  String get muscleQuads => 'Quadricipiti';

  @override
  String get muscleHamstrings => 'Femorali';

  @override
  String get muscleAdductors => 'Adduttori';

  @override
  String get muscleCalves => 'Polpacci';

  @override
  String get muscleLegs => 'Gambe';

  @override
  String get muscleFullBody => 'Full body';

  @override
  String get muscleCardio => 'Cardio';

  @override
  String get muscleWeakPoint => 'Punto debole';

  @override
  String get muscleOther => 'Altro';

  @override
  String get exSearchHint => 'Cerca esercizi';

  @override
  String get exFilterUsed => 'Usati da me';

  @override
  String get exGroupAlphabet => 'A–Z';

  @override
  String get exGroupMuscle => 'Muscolo';

  @override
  String exCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count esercizi',
      one: '1 esercizio',
    );
    return '$_temp0';
  }

  @override
  String get exNeverDone => 'Mai fatto';

  @override
  String get exOwn => 'Tuo';

  @override
  String get exArchived => 'Eliminato';

  @override
  String get exAdd => 'Nuovo esercizio';

  @override
  String get exEdit => 'Modifica esercizio';

  @override
  String get exDelete => 'Elimina esercizio';

  @override
  String get exFieldName => 'Nome';

  @override
  String get exFieldNameHint => 'es. Y raise ai cavi';

  @override
  String get exFieldMuscle => 'Gruppo muscolare';

  @override
  String get exFieldPhoto => 'Foto';

  @override
  String get exPhotoChange => 'Cambia';

  @override
  String get exPhotoRemove => 'Rimuovi';

  @override
  String get exPhotoNotSaved =>
      'L’esercizio è salvato, ma la foto no. Prova ad aggiungerla di nuovo.';

  @override
  String get exPhotoShow => 'Mostra la foto';

  @override
  String get exPhotoPrivacy =>
      'Resta su questo telefono. Non viene sincronizzata né inclusa nei backup e nelle esportazioni di questa app.';

  @override
  String get exFieldVideo => 'Link video';

  @override
  String get exFieldVideoHint => 'Link di YouTube (facoltativo)';

  @override
  String get exFieldMeasure => 'Misurato con';

  @override
  String get exMeasureWeight => 'Peso × reps';

  @override
  String get exMeasureTime => 'Tempo';

  @override
  String get exMeasureText => 'Testo';

  @override
  String get exMeasureWeightHelp => 'Peso e ripetizioni.';

  @override
  String get exMeasureTimeHelp =>
      'Secondi al posto delle ripetizioni, es. un plank.';

  @override
  String get exMeasureTextHelp =>
      'Una parola al posto del peso, es. il colore di un elastico.';

  @override
  String get exMeasureChoice => 'Elenco';

  @override
  String get exMeasureChoiceHelp =>
      'Scegli il carico di ogni serie da un tuo elenco, es. i colori degli elastici. Le ripetizioni restano numeri.';

  @override
  String get choiceValues => 'Valori, in ordine';

  @override
  String get choiceLaterIs => 'Scendendo nell’elenco è';

  @override
  String get choiceHarder => 'Più difficile';

  @override
  String get choiceEasier => 'Più facile';

  @override
  String get choiceAdd => 'Aggiungi valore';

  @override
  String get choiceNewHint => 'Nuovo valore, es. Verde';

  @override
  String get choiceLabelHint => 'Nome';

  @override
  String choiceRemove(String label) {
    return 'Rimuovi $label';
  }

  @override
  String choiceColour(String label) {
    return 'Colore di $label';
  }

  @override
  String get choiceNoColour => 'Nessun colore';

  @override
  String get choiceEmpty => 'Aggiungi in ordine i valori tra cui scegliere.';

  @override
  String get choiceUseSaved => 'Usa un elenco';

  @override
  String get choiceSave => 'Salva elenco';

  @override
  String get choiceSaveTitle => 'Salva questo elenco';

  @override
  String get choiceSaveBody =>
      'Gli elenchi salvati si possono usare in qualsiasi piano. Ogni piano conserva la propria copia.';

  @override
  String get choiceSaveName => 'Nome dell’elenco';

  @override
  String choiceSaved(String name) {
    return 'Salvato come $name';
  }

  @override
  String get choiceBuiltIn => 'Integrati';

  @override
  String get choiceYourLists => 'I tuoi elenchi';

  @override
  String get choiceResistanceBands => 'Elastici di resistenza (colori)';

  @override
  String get choiceAssistanceBands => 'Elastici di assistenza (colori)';

  @override
  String choiceListSummary(int count, String direction) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count valori',
      one: '1 valore',
    );
    return '$_temp0 · $direction';
  }

  @override
  String get choiceHarderDown => 'più difficile scendendo';

  @override
  String get choiceEasierDown => 'più facile scendendo';

  @override
  String choiceDeleteSaved(String name) {
    return 'Elimina $name';
  }

  @override
  String get choicePick => 'Scegli un valore';

  @override
  String get choiceNoList =>
      'Questo esercizio non ha ancora un elenco. Aggiungi i valori nel piano.';

  @override
  String get choiceClear => 'Cancella';

  @override
  String choiceTip(int reps, String from, String value) {
    return '$reps reps con $from l’ultima volta: prova $value';
  }

  @override
  String get choiceRecordHardest => 'Valore più difficile';

  @override
  String get choiceRecordMostReps => 'Più reps per valore';

  @override
  String get choiceProgressHint =>
      'Il valore più difficile di ogni allenamento; più in alto è più difficile.';

  @override
  String choiceRepsAt(int reps) {
    return '$reps reps';
  }

  @override
  String get exNameRequired => 'Dai un nome all’esercizio';

  @override
  String get exVideoInvalid => 'Questo non sembra un link';

  @override
  String exDeleteTitle(String name) {
    return 'Eliminare $name?';
  }

  @override
  String get exDeleteBody =>
      'Sparisce dall’elenco degli esercizi. Gli allenamenti in cui l’hai fatto restano come sono.';

  @override
  String get exEmptyTitle => 'Ancora nessun esercizio';

  @override
  String get exEmptyBody => 'Importa un programma o aggiungi un tuo esercizio.';

  @override
  String get exNoMatchTitle => 'Nessun risultato';

  @override
  String get exNoMatchBody => 'Prova un altro nome o cancella i filtri.';

  @override
  String get exClearFilters => 'Cancella filtri';

  @override
  String get exWatchVideo => 'Guarda il video';

  @override
  String get exOpenVideo => 'Apri il video';

  @override
  String get exCoachNote => 'Dal programma';

  @override
  String get exAlternatives => 'Alternative';

  @override
  String get exNotes => 'Le mie note';

  @override
  String get exAddNote => 'Aggiungi nota';

  @override
  String get exEditNote => 'Modifica nota';

  @override
  String get exNoteHint => 'Altezza del sedile, presa, a cosa badare…';

  @override
  String get exNoNotes =>
      'Tieni qui regolazioni della macchina, presa e indicazioni per la prossima volta.';

  @override
  String get exNoteEdited => 'modificata';

  @override
  String get exDeleteNote => 'Elimina nota';

  @override
  String exShowAllNotes(int count) {
    return 'Mostra tutte ($count)';
  }

  @override
  String get exShowLess => 'Mostra meno';

  @override
  String get exRecords => 'Record';

  @override
  String get exRecordWeight => 'Più pesante';

  @override
  String get exRecordOneRm => '1RM stimato';

  @override
  String get exRecordReps => 'Più reps';

  @override
  String get exRecordVolume => 'Volume migliore';

  @override
  String get exProgress => 'Progressi';

  @override
  String get exChartOneRm => '1RM stimato';

  @override
  String get exChartTopSet => 'Serie top';

  @override
  String get exChartVolume => 'Volume';

  @override
  String get exChartNeedsData =>
      'Fallo ancora una volta e qui vedrai l’andamento.';

  @override
  String get exChartNoData => 'Ancora nessun peso registrato.';

  @override
  String get exHistory => 'Cronologia';

  @override
  String get exNoHistoryTitle => 'Mai allenato';

  @override
  String get exNoHistoryBody =>
      'Quando registri questo esercizio, qui compaiono tutte le serie.';

  @override
  String get histViewWorkouts => 'Allenamenti';

  @override
  String get histViewCalendar => 'Calendario';

  @override
  String get histViewProgress => 'Progressi';

  @override
  String get histThisWeek => 'Questa settimana';

  @override
  String get histThisMonth => 'Questo mese';

  @override
  String get histTotal => 'Totale';

  @override
  String histRecords(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count record',
      one: '1 record',
    );
    return '$_temp0';
  }

  @override
  String get histUnfinished => 'Non finito';

  @override
  String get histEmptyTitle => 'Ancora nessun allenamento';

  @override
  String get histEmptyBody =>
      'Ogni allenamento che finisci compare qui, con le serie, i record e i tuoi progressi nel tempo.';

  @override
  String get histEmptyImport => 'Importa allenamenti passati';

  @override
  String get histNoWorkoutThatDay => 'Nessun allenamento in questo giorno.';

  @override
  String get histPrevMonth => 'Mese precedente';

  @override
  String get histNextMonth => 'Mese successivo';

  @override
  String get histTrainingDays => 'Giorni di allenamento';

  @override
  String get histPerWeek => 'Giorni a settimana';

  @override
  String get histStreak => 'Settimane di fila';

  @override
  String get histExercisesTrained => 'Esercizi';

  @override
  String get histWeeklyVolume => 'Volume settimanale';

  @override
  String get histWeeklyVolumeSub => 'Peso × reps, ultime 12 settimane';

  @override
  String get histConsistency => 'Costanza';

  @override
  String get histConsistencySub => 'Giorni di allenamento a settimana';

  @override
  String histDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count giorni',
      one: '1 giorno',
    );
    return '$_temp0';
  }

  @override
  String get histMuscleSets => 'Serie per gruppo muscolare';

  @override
  String get histRangeThisWeek => 'Questa settimana';

  @override
  String get histRangeLastWeek => 'Settimana scorsa';

  @override
  String get histRangeFourWeeks => '4 settimane';

  @override
  String get histMuscleFourWeeksSub =>
      'Media settimanale delle ultime quattro settimane';

  @override
  String get histMuscleNone => 'Nessuna serie in questo periodo.';

  @override
  String get actTitle => 'Attività';

  @override
  String get actWorkouts => 'Allenamenti';

  @override
  String get actPerWeek => 'A settimana';

  @override
  String get actCurrentRun => 'Striscia attuale';

  @override
  String get actLongestRun => 'Striscia più lunga';

  @override
  String actWeeks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'settimane di fila',
      one: 'settimana di fila',
    );
    return '$_temp0';
  }

  @override
  String get actYearEmpty => 'Nessun allenamento in questo anno.';

  @override
  String get actTapDay =>
      'Tocca un giorno sulla mappa per vederne gli allenamenti.';

  @override
  String actDaySets(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count serie allenanti',
      one: '1 serie allenante',
    );
    return '$_temp0';
  }

  @override
  String get actOlderYear => 'Anno precedente';

  @override
  String get actNewerYear => 'Anno successivo';

  @override
  String get actLegendHint => 'Colore in base alle serie allenanti';

  @override
  String get actLegendFewer => 'Meno';

  @override
  String get actLegendMore => 'Più';

  @override
  String actCardYear(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count allenamenti quest’anno',
      one: '1 allenamento quest’anno',
    );
    return '$_temp0';
  }

  @override
  String actCardRun(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count settimane di fila',
      one: '1 settimana di fila',
      zero: 'Nessuna striscia in corso',
    );
    return '$_temp0';
  }

  @override
  String get volTitle => 'Volume muscolare';

  @override
  String get volRangeCustom => 'Personalizzato';

  @override
  String get volAveragePerWeek => 'media settimanale';

  @override
  String get volMuscles => 'Muscoli';

  @override
  String get volSetsPerWeek => 'serie a settimana · rispetto a prima';

  @override
  String get volRangeHint =>
      'La fascia chiara indica 10–20 serie a settimana, dove si collocano molti atleti quando vogliono far crescere un muscolo. Un’indicazione, non un verdetto: ciò che va bene per te dipende dal tuo allenamento.';

  @override
  String get volNotTrained => 'Non allenato in questo periodo';

  @override
  String get volHowTitle => 'Come si contano le serie';

  @override
  String get volHowBody =>
      'Una serie allenante vale una serie per i muscoli principali dell’esercizio e mezza per quelli di supporto. I drop set e le altre serie che proseguono la precedente valgono metà; il riscaldamento non conta. Una serie a cedimento conta come le altre.';

  @override
  String get volLegendUnit => 'serie a settimana';

  @override
  String volSourcesTotal(String sets) {
    return '$sets serie in questo periodo';
  }

  @override
  String get volSourcesNone =>
      'Nulla ha allenato questo muscolo in questo periodo.';

  @override
  String get volSourcesExercises => 'Esercizi';

  @override
  String get volSourcesWorkouts => 'Allenamenti';

  @override
  String volSets(String sets) {
    return '$sets serie';
  }

  @override
  String get volCardNone => 'Ancora nessuna serie questa settimana.';

  @override
  String volCardTop(String muscles) {
    return 'Questa settimana: $muscles';
  }

  @override
  String get histDuration => 'Durata';

  @override
  String get histSetsLabel => 'Serie';

  @override
  String get histVolume => 'Volume';

  @override
  String get histRecordsLabel => 'Record';

  @override
  String get histEditWorkout => 'Modifica allenamento';

  @override
  String get histDeleteWorkout => 'Elimina allenamento';

  @override
  String get histDeleteTitle => 'Eliminare questo allenamento?';

  @override
  String histDeleteBody(int sets) {
    return 'Vengono eliminate anche tutte le serie registrate ($sets). L’operazione non può essere annullata.';
  }

  @override
  String get histNotFound => 'Questo allenamento non c’è più.';

  @override
  String get histNoteThatDay => 'Nota di quel giorno';

  @override
  String get histWorkoutDeleted => 'Allenamento eliminato';

  @override
  String get tabExercises => 'Esercizi';

  @override
  String get effortRir => 'RIR';

  @override
  String get effortRpe => 'RPE';

  @override
  String rpeTarget(String rpe) {
    return 'RPE $rpe';
  }

  @override
  String get editRpeTooltip => 'Obiettivo di sforzo (RPE)';

  @override
  String get editRpeNone => 'Senza RPE';

  @override
  String get editRpeNoneLong => 'Nessun obiettivo RPE';

  @override
  String get editRpeFailure => 'RPE 10 · a cedimento';

  @override
  String tipDeloadBannerRpe(String rpe) {
    return 'Scarico · RPE $rpe al massimo. Oggi vai più leggero.';
  }

  @override
  String get genRpe => 'Obiettivi RPE';

  @override
  String get smartTitle => 'Allenamento Smart';

  @override
  String get smartTodayCard => 'Cosa alleno oggi?';

  @override
  String get smartTodayCardBody =>
      'Una sessione per la tua palestra, il tuo obiettivo e il tuo recupero';

  @override
  String get smartChoice => 'Oggi';

  @override
  String get smartChoiceAuto => 'Consigliato';

  @override
  String get smartChoiceMuscles => 'Scegli i muscoli';

  @override
  String get smartMusclesTitle => 'Muscoli da allenare';

  @override
  String get smartMusclesDone => 'Fine';

  @override
  String get smartMusclesNone => 'Nessuno scelto';

  @override
  String smartMusclesMore(String names, int count) {
    return '$names +$count';
  }

  @override
  String smartWhyAuto(String day) {
    return 'Consigliato: $day. Muscoli freschi con più lavoro da fare questa settimana';
  }

  @override
  String smartWhySplit(String day) {
    return 'Il giorno del tuo split: $day';
  }

  @override
  String get smartWhyMuscles => 'I muscoli che hai scelto';

  @override
  String smartTargetShort(int percent, int sets, int target) {
    return '$percent% · $sets/$target serie';
  }

  @override
  String get smartTargetLegend =>
      '% di recupero · serie allenanti della settimana sull’obiettivo settimanale';

  @override
  String smartEstimate(int minutes, int available) {
    return 'circa $minutes di $available min';
  }

  @override
  String get smartSupersets =>
      'Gli esercizi sono abbinati in superserie per rientrare nel tempo';

  @override
  String smartLoad(String weight, String unit) {
    return '$weight $unit';
  }

  @override
  String get smartLoadProgression => 'passo successivo';

  @override
  String get smartLoadMax => 'dalla tua serie migliore';

  @override
  String get smartLoadRelated => 'da un’alzata simile';

  @override
  String get smartLoadStarter => 'prima volta, inizia leggero';

  @override
  String smartFirstNote(String weight) {
    return 'Prima volta: parti da circa $weight e trova un peso che ti lasci due ripetizioni in riserva.';
  }

  @override
  String get smartActions => 'Opzioni esercizio';

  @override
  String smartSupersetTag(String group) {
    return 'Superserie $group';
  }

  @override
  String get smartActionSets => 'Cambia serie';

  @override
  String get smartActionUp => 'Sposta su';

  @override
  String get smartActionDown => 'Sposta giù';

  @override
  String get smartActionLess => 'Consiglia meno';

  @override
  String get smartActionNever => 'Non consigliare più';

  @override
  String get smartSetsTitle => 'Serie allenanti';

  @override
  String get smartAdd => 'Aggiungi esercizio';

  @override
  String get smartSaveRoutine => 'Salva come scheda';

  @override
  String get smartSaved => 'Salvato tra le tue schede';

  @override
  String smartLessDone(String name) {
    return '$name: verrà proposto meno spesso';
  }

  @override
  String smartNeverDone(String name) {
    return '$name: non verrà più consigliato';
  }

  @override
  String get smartConditioning => 'Condizionamento';

  @override
  String smartConditioningLine(int minutes) {
    return '$minutes min di cardio per finire';
  }

  @override
  String get smartCardioWarmUp => 'Cardio di riscaldamento';

  @override
  String smartCardioWarmUpLine(int minutes) {
    return '$minutes min facili prima dei pesi';
  }

  @override
  String get smartCardioZone2 => 'Blocco in zona 2';

  @override
  String smartCardioZone2Line(int minutes) {
    return '$minutes min facili in zona 2 per finire';
  }

  @override
  String get smartCardioAdd => 'Aggiungi cardio';

  @override
  String get smartCardioChoose => 'Cardio in questo allenamento';

  @override
  String get smartCardioAuto => 'Suggerito per il tuo obiettivo';

  @override
  String get smartCardioAutoHint =>
      'Scelto in base al tuo obiettivo e al tempo che hai';

  @override
  String get smartCardioWarmUpHint =>
      'Qualche minuto facile prima della prima alzata';

  @override
  String get smartCardioFinisherHint =>
      'Breve e intenso dopo i pesi; non pesa sulle gambe stanche';

  @override
  String get smartCardioZone2Hint =>
      'Da 15 a 20 minuti facili per resistenza e perdita di grasso';

  @override
  String get smartCardioNone => 'Niente cardio';

  @override
  String get smartAdaptedTitle =>
      'Il giorno di oggi del programma, adattato a questa palestra';

  @override
  String smartAdaptedBody(String day, String program, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count esercizi cambiati',
      one: '1 esercizio cambiato',
    );
    return '$day di $program: stessi muscoli e stesse serie, $_temp0 con ciò che c’è in questa palestra.';
  }

  @override
  String smartAdaptedPaused(String day, String program) {
    return '$day di $program: il tuo programma è in pausa, quindi il giorno vale come allenamento a sé.';
  }

  @override
  String smartAdaptedSwap(String from, String to) {
    return '$from → $to';
  }

  @override
  String get smartAdaptedStart => 'Inizia il giorno adattato';

  @override
  String get smartProfileHint =>
      'Imposta obiettivo ed esperienza per sessioni migliori';

  @override
  String smartGoal(String goal) {
    return 'Obiettivo: $goal';
  }

  @override
  String smartWorkoutName(String title) {
    return 'Smart · $title';
  }

  @override
  String get profileTitle => 'Profilo di allenamento';

  @override
  String get profileGoal => 'Obiettivo';

  @override
  String get profileGoalLoseFat => 'Perdere grasso';

  @override
  String get profileGoalGeneralFitness => 'Forma fisica generale';

  @override
  String get profileGoalBuildMuscle => 'Aumentare la massa';

  @override
  String get profileGoalGetStronger => 'Diventare più forte';

  @override
  String get profileLevel => 'Esperienza';

  @override
  String get profileLevelBeginner => 'Principiante';

  @override
  String get profileLevelIntermediate => 'Intermedio';

  @override
  String get profileLevelAdvanced => 'Avanzato';

  @override
  String get profileDays => 'Giorni a settimana';

  @override
  String get profileMinutes => 'Sessione abituale';

  @override
  String get profileSplit => 'Split';

  @override
  String get profileSplitAuto => 'Auto';

  @override
  String get profileSplitFullBody => 'Full body';

  @override
  String get profileSplitUpperLower => 'Parte alta / bassa';

  @override
  String get profileSplitPushPullLegs => 'Push / pull / gambe';

  @override
  String profileSplitAutoHint(String split, int days) {
    return 'Auto usa $split con $days giorni a settimana';
  }

  @override
  String get profileRir => 'Obiettivi di sforzo nelle serie allenanti';

  @override
  String get profileRirHint =>
      'Le serie allenanti hanno un RIR (o RPE) obiettivo. Il riscaldamento mai.';

  @override
  String get profileVariety => 'Varietà degli esercizi';

  @override
  String get profileVarietyLow => 'Bassa';

  @override
  String get profileVarietyMedium => 'Media';

  @override
  String get profileVarietyHigh => 'Alta';

  @override
  String get profileVarietyHint =>
      'Bassa mantiene le tue alzate abituali; alta le cambia da una sessione all’altra';

  @override
  String get profileExercises => 'Preferenze sugli esercizi';

  @override
  String get profileExercisesEmpty =>
      'Contrassegna gli esercizi dall’allenamento Smart: preferito, meno spesso o mai.';

  @override
  String get profilePrefFavorite => 'Preferito';

  @override
  String get profilePrefLess => 'Meno spesso';

  @override
  String get profilePrefNever => 'Mai';

  @override
  String get profilePrefClear => 'Nessuna preferenza';

  @override
  String get profileSettingsGroup => 'Allenamento';

  @override
  String profileSettingsSubtitle(String goal, int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days giorni',
      one: '1 giorno',
    );
    return '$goal · $_temp0 a settimana';
  }

  @override
  String get settingsDistanceUnit => 'Unità di distanza';

  @override
  String get settingsDistanceKm => 'Chilometri (km)';

  @override
  String get settingsDistanceMi => 'Miglia (mi)';

  @override
  String get settingsWeightStep => 'Passo dei pesi suggeriti';

  @override
  String get settingsWeightStepUsual => 'Automatico';

  @override
  String get settingsWeightStepHint =>
      'I pesi suggeriti (riscaldamento, progressione, allenamenti Smart, orologio) si arrotondano a questo passo, quindi con 1 kg non propongono mai 17,5 kg. Automatico usa i pesi della tua palestra, altrimenti i tuoi dischi, altrimenti 2,5 kg (5 lb). I pesi elencati nella tua palestra hanno sempre la precedenza. Puoi sempre scrivere qualsiasi peso e il diario non cambia mai.';

  @override
  String get settingsDistanceHint =>
      'Le distanze sono sempre salvate in metri. Finché non scegli un’unità, segue quella del peso.';

  @override
  String get settingsTrackEffort => 'Traccia lo sforzo (RIR/RPE)';

  @override
  String get settingsTrackEffortOn =>
      'Le serie allenanti chiedono le ripetizioni in riserva dove il piano fissa un obiettivo.';

  @override
  String get settingsTrackEffortOff =>
      'Niente colonna, obiettivi o domande sullo sforzo, né qui né sull’orologio. I progressi seguono ripetizioni e peso. Lo sforzo registrato prima resta salvato.';

  @override
  String get planEffortLabel => 'Tracciamento dello sforzo (RIR/RPE)';

  @override
  String get planEffortSetting => 'Come in Impostazioni';

  @override
  String get planEffortOn => 'Attivo';

  @override
  String get planEffortOff => 'Disattivato';

  @override
  String get planEffortSettingOnHelp =>
      'Segue le Impostazioni, dove il tracciamento dello sforzo è attivo.';

  @override
  String get planEffortSettingOffHelp =>
      'Segue le Impostazioni, dove il tracciamento dello sforzo è disattivato.';

  @override
  String get planEffortOnHelp =>
      'Qui le serie allenanti mostrano e chiedono lo sforzo, qualunque cosa dicano le Impostazioni.';

  @override
  String get planEffortOffHelp =>
      'Qui niente obiettivi o domande sullo sforzo; i progressi seguono ripetizioni e peso. Gli obiettivi già impostati restano salvati.';

  @override
  String get settingsEffortScale => 'Scala dello sforzo';

  @override
  String get settingsEffortRir => 'RIR';

  @override
  String get settingsEffortRpe => 'RPE';

  @override
  String get settingsEffortHint =>
      'Il RIR conta le ripetizioni lasciate in riserva, l’RPE valuta lo sforzo su 10: l’RPE è 10 meno il RIR, quindi RIR 2 è RPE 8. Il cambio modifica solo come lo sforzo viene mostrato e inserito, mai il diario.';

  @override
  String get columnTime => 'Tempo';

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
  String get stopwatchStart => 'Avvia cronometro';

  @override
  String get stopwatchStop => 'Ferma cronometro';

  @override
  String get inputCardio => 'Cardio';

  @override
  String get inputDistance => 'Tempo + distanza';

  @override
  String get exMeasureDistance => 'Tempo e distanza';

  @override
  String get exMeasureDistanceHelp =>
      'Cardio come corsa, bici o vogatore; ritmo e velocità sono calcolati per te.';

  @override
  String get editCardioTimeHint => 'Tempo, es. 20:00';

  @override
  String editDistanceHint(String unit) {
    return 'Distanza ($unit)';
  }

  @override
  String get exRecordDistance => 'Più lontano';

  @override
  String get exRecordDuration => 'Tempo più lungo';

  @override
  String get exRecordPace => 'Ritmo migliore';

  @override
  String get exChartDistance => 'Distanza';

  @override
  String get exChartDuration => 'Tempo';

  @override
  String get exChartPace => 'Ritmo';

  @override
  String get exChartNoCardio => 'Ancora nessun tempo o distanza registrati.';

  @override
  String get summaryDistance => 'Distanza';

  @override
  String get summaryCardioTime => 'Tempo di cardio';

  @override
  String get histDistance => 'Distanza';

  @override
  String get webToolsTitle => 'MCP e API';

  @override
  String get webToolsSubtitle =>
      'Collega un assistente o crea una chiave API, sul web';

  @override
  String get webToolsFailed =>
      'La pagina web non si è aperta. Riprova quando sei online.';

  @override
  String get cardioTitle => 'Cardio';

  @override
  String get cardioTodayTitle => 'Cardio di oggi';

  @override
  String get cardioWeekTitle => 'Questa settimana';

  @override
  String get cardioProgressTitle => 'Progressi nel cardio';

  @override
  String get cardioStartSession => 'Inizia sessione';

  @override
  String get cardioOptional => 'Facoltativo';

  @override
  String get cardioSettingsTitle => 'Impostazioni cardio';

  @override
  String get cardioSettingsOpen => 'Impostazioni cardio';

  @override
  String cardioSessionTitle(String type, String modality) {
    return '$type · $modality';
  }

  @override
  String cardioMinutes(int minutes) {
    return '$minutes min';
  }

  @override
  String get cardioModRun => 'Corsa all’aperto';

  @override
  String get cardioModTreadmill => 'Tapis roulant';

  @override
  String get cardioModRowing => 'Vogatore';

  @override
  String get cardioModBike => 'Cyclette';

  @override
  String get cardioModAirBike => 'Air bike';

  @override
  String get cardioModElliptical => 'Ellittica';

  @override
  String get cardioModStairs => 'Stair climber';

  @override
  String get cardioModSkiErg => 'Ski erg';

  @override
  String get cardioModJumpRope => 'Corda per saltare';

  @override
  String get cardioModWalk => 'Camminata';

  @override
  String get cardioTypeEasy => 'Facile';

  @override
  String get cardioTypeLong => 'Lungo';

  @override
  String get cardioTypeTempo => 'Medio';

  @override
  String get cardioTypeIntervals => 'Intervalli';

  @override
  String get cardioTypeHills => 'Salite';

  @override
  String get cardioTypeHiit => 'HIIT';

  @override
  String get cardioTypeRecoveryWalk => 'Camminata di recupero';

  @override
  String get cardioTypeRunWalk => 'Corsa/camminata';

  @override
  String get cardioSegWarmup => 'Riscaldamento';

  @override
  String get cardioSegSteady => 'Costante';

  @override
  String get cardioSegWork => 'Lavoro';

  @override
  String get cardioSegRecovery => 'Riposo';

  @override
  String get cardioSegCooldown => 'Defaticamento';

  @override
  String get cardioSegRun => 'Corsa';

  @override
  String get cardioSegWalk => 'Camminata';

  @override
  String cardioEffort(int effort) {
    return 'Sforzo $effort/10';
  }

  @override
  String cardioZone(int zone) {
    return 'Zona $zone';
  }

  @override
  String cardioIncline(String incline) {
    return 'pendenza $incline%';
  }

  @override
  String cardioRepeats(int count, String what) {
    return '$count × $what';
  }

  @override
  String get cardioWhyHard =>
      'Questa settimana è prevista una sessione intensa.';

  @override
  String get cardioWhyEasy =>
      'Il lavoro aerobico facile costruisce la tua base.';

  @override
  String get cardioWhyLegs =>
      'Le gambe sono ancora stanche dai pesi, quindi oggi è facile e le risparmia.';

  @override
  String get cardioWhyBeforeKey =>
      'Si avvicina un’attività importante, quindi oggi è facile e risparmia le gambe.';

  @override
  String get cardioWhyPlanned => 'È nel tuo piano di oggi.';

  @override
  String get cardioWhyAfterHard =>
      'Ieri è stato intenso, quindi oggi è facile.';

  @override
  String get cardioWhyWeekDone =>
      'Il cardio di questa settimana è fatto. Questo è extra.';

  @override
  String get cardioWhyRunWalk =>
      'Il prossimo passo del tuo piano corsa/camminata.';

  @override
  String get cardioPacesOwn => 'Ritmi dai tuoi risultati recenti';

  @override
  String get cardioPacesDefault =>
      'Ritmi da principiante finché non registri una corsa';

  @override
  String get cardioByEffort =>
      'Vai a sensazione: registra una sessione con la distanza per avere i ritmi';

  @override
  String cardioWeekSessions(int done, int total) {
    return '$done di $total sessioni';
  }

  @override
  String cardioWeekMinutes(int done, int total) {
    return '$done di $total min';
  }

  @override
  String cardioWeekStreak(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count settimane di fila prima di questa',
      one: '1 settimana di fila prima di questa',
      zero: 'Prima settimana',
    );
    return '$_temp0';
  }

  @override
  String get cardioMixHard => 'Intenso';

  @override
  String get cardioMixEasy => 'Facile';

  @override
  String get cardioTrainOn => 'Allenati con';

  @override
  String get cardioSuggested => 'Suggerito';

  @override
  String get cardioGoal => 'Obiettivo';

  @override
  String get cardioGoalLoseFat => 'Perdere grasso';

  @override
  String get cardioGoalFitness => 'Forma fisica generale';

  @override
  String get cardioGoalMuscle => 'Aumentare la massa';

  @override
  String get cardioGoalStrength => 'Diventare più forte';

  @override
  String get cardioFocus => 'Corsa';

  @override
  String get cardioFocusKeepFit => 'Tenermi in forma';

  @override
  String get cardioFocusBeginner => 'Iniziare a correre';

  @override
  String get cardioFocus5k => '5 km';

  @override
  String get cardioFocus10k => '10 km';

  @override
  String get cardioFavouriteAny => 'Qualsiasi';

  @override
  String get cardioActivitiesIDo => 'Attività che faccio';

  @override
  String get cardioActivitiesIDoLine =>
      'Vengono suggerite e pianificate solo queste. Puoi comunque iniziarne altre a mano.';

  @override
  String get cardioActivitiesAll => 'Tutte';

  @override
  String cardioActivitiesAllBut(String name) {
    return 'Tutte tranne $name';
  }

  @override
  String cardioActivitiesCount(int done, int all) {
    return '$done di $all';
  }

  @override
  String get cardioSettingsRowAll => 'Tutte le attività';

  @override
  String cardioSettingsRowCount(int done, int all) {
    return '$done di $all attività';
  }

  @override
  String get cardioSave => 'Salva';

  @override
  String cardioSegmentOf(int index, int total) {
    return 'Segmento $index di $total';
  }

  @override
  String cardioNextSegment(String what) {
    return 'Poi: $what';
  }

  @override
  String get cardioLastSegment => 'Ultimo segmento';

  @override
  String get cardioTimerStart => 'Avvia';

  @override
  String get cardioTimerPause => 'Pausa';

  @override
  String get cardioTimerResume => 'Riprendi';

  @override
  String get cardioTimerNext => 'Avanti';

  @override
  String get cardioTimerDone => 'Tutti i segmenti fatti';

  @override
  String cardioTimerLeft(String time) {
    return 'ancora $time';
  }

  @override
  String cardioTimerGo(String distance) {
    return 'Percorri $distance';
  }

  @override
  String get cardioDetails => 'Dettagli';

  @override
  String get cardioDetailsTitle => 'Dettagli cardio';

  @override
  String get cardioDetailsFor => 'Per';

  @override
  String get cardioWholeSession => 'Tutta la sessione';

  @override
  String cardioSegmentNumber(int index) {
    return 'Segmento $index';
  }

  @override
  String get cardioInclineField => 'Pendenza %';

  @override
  String get cardioLevelField => 'Livello';

  @override
  String get cardioCadenceField => 'Cadenza';

  @override
  String get cardioStrokeRateField => 'Colpi al minuto';

  @override
  String get cardioHeartRateField => 'FC media';

  @override
  String get cardioCaloriesField => 'Calorie';

  @override
  String get cardioDetailsSaved => 'Dettagli salvati';

  @override
  String get cardioStatsTime => 'Tempo a settimana';

  @override
  String get cardioStatsDistance => 'Distanza a settimana';

  @override
  String get cardioStatsPace => 'Ritmo';

  @override
  String get cardioStatsBest => 'Prestazioni migliori';

  @override
  String get cardioStatsLongest => 'Più lunga';

  @override
  String get cardioStatsFarthest => 'Più lontana';

  @override
  String get cardioStatsByModality => 'Per tipo';

  @override
  String cardioStatsSessions(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count sessioni',
      one: '1 sessione',
    );
    return '$_temp0';
  }

  @override
  String get cardioNoHistory => 'Ancora niente cardio';

  @override
  String get cardioNoHistoryBody =>
      'Fai la sessione di oggi e qui vedrai i tuoi progressi.';

  @override
  String cardioHistoryCardLine(int minutes) {
    return '$minutes min di cardio questa settimana';
  }

  @override
  String get cardioHistoryCardNone => 'Ancora niente cardio questa settimana';

  @override
  String cardioDistanceLabel(String distance) {
    return '$distance';
  }

  @override
  String get cardioHalfMarathon => 'Mezza maratona';

  @override
  String get cardioStartFailed => 'Impossibile iniziare la sessione';

  @override
  String get cardioModSwim => 'Nuoto';

  @override
  String get cardioModCycle => 'Bici all’aperto';

  @override
  String get cardioModHike => 'Escursione';

  @override
  String get cardioModOther => 'Altra attività';

  @override
  String get cardioPacesDefaultSwim =>
      'Ritmi da principiante finché non registri una nuotata';

  @override
  String get cardioElevationField => 'Dislivello (m)';

  @override
  String get cardioPoolField => 'Lunghezza vasca (m)';

  @override
  String get cardioLapsField => 'Vasche';

  @override
  String get cardioStrokeField => 'Stile';

  @override
  String get cardioEffortField => 'Sforzo (1–10)';

  @override
  String get cardioStrokeFreestyle => 'Stile libero';

  @override
  String get cardioStrokeBreaststroke => 'Rana';

  @override
  String get cardioStrokeBackstroke => 'Dorso';

  @override
  String get cardioStrokeButterfly => 'Farfalla';

  @override
  String get cardioStrokeMixed => 'Misto';

  @override
  String get cardioLogSession => 'Registra una sessione';

  @override
  String get cardioLogTitle => 'Registra una sessione';

  @override
  String get cardioLogActivity => 'Attività';

  @override
  String get cardioLogName => 'Cosa hai fatto?';

  @override
  String get cardioLogNameHint => 'Calcio, tennis, yoga, arrampicata…';

  @override
  String get cardioLogTime => 'Tempo (minuti o 1:05:00)';

  @override
  String cardioLogDistance(String unit) {
    return 'Distanza ($unit)';
  }

  @override
  String get cardioLogToday => 'Oggi';

  @override
  String get cardioLogYesterday => 'Ieri';

  @override
  String get cardioLogMissing => 'Inserisci quanto è durata.';

  @override
  String get cardioLogNameMissing => 'Dai un nome all’attività.';

  @override
  String cardioLogSaved(String name) {
    return 'Registrato: $name';
  }

  @override
  String get cardioLogFailed => 'Impossibile registrare la sessione. Riprova.';

  @override
  String get tipDeloadBannerPlain => 'Scarico · oggi vai più leggero.';

  @override
  String tipIntroBanner(String rir) {
    return 'Settimana di introduzione · RIR $rir o più. Resta ben lontano dal cedimento.';
  }

  @override
  String tipIntroBannerRpe(String rpe) {
    return 'Settimana di introduzione · RPE $rpe al massimo. Resta ben lontano dal cedimento.';
  }

  @override
  String get tipIntroBannerPlain =>
      'Settimana di introduzione · resta ben lontano dal cedimento.';

  @override
  String get tipIntro => 'settimana di introduzione, nessun aumento';

  @override
  String rirAtLeast(String rir) {
    return 'RIR $rir+';
  }

  @override
  String rpeAtMost(String rpe) {
    return 'RPE ≤$rpe';
  }

  @override
  String get weekKindTitle => 'Tipo di settimana';

  @override
  String get weekKindNormal => 'Normale';

  @override
  String get weekKindIntro => 'Introduzione';

  @override
  String get weekKindDeload => 'Scarico';

  @override
  String get weekKindNormalHelp =>
      'Allenati agli obiettivi di sforzo del piano. I progressi vengono seguiti.';

  @override
  String get weekKindIntroHelp =>
      'Una prima settimana facile. Resta ben sotto l’obiettivo di sforzo; nulla conta come mancato e i pesi non aumentano.';

  @override
  String get weekKindDeloadHelp =>
      'Una settimana più leggera per recuperare. I pesi scendono; nulla conta come mancato o come passo indietro.';

  @override
  String get weekKindLooksLighter =>
      'Gli obiettivi di questa settimana sono più leggeri della precedente. È uno scarico?';

  @override
  String weekKindThisWeek(String unit) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'Questo ciclo',
      'other': 'Questa settimana',
    });
    return '$_temp0';
  }

  @override
  String get historyIntroWeekNote =>
      'Fatto in una settimana di introduzione: non conta come progresso.';

  @override
  String get historyDeloadWeekNote =>
      'Fatto in una settimana di scarico: non conta come progresso.';

  @override
  String weeklyProgressEasy(String kind) {
    return 'Settimana: $kind';
  }

  @override
  String get editLoggedSet => 'Modifica serie';

  @override
  String get gpsTrack => 'Traccia con il GPS';

  @override
  String get gpsTrackWhy =>
      'Misura la distanza e disegna il tuo percorso. La tua posizione viene letta solo mentre questa sessione registra e il percorso resta su questo telefono.';

  @override
  String get gpsAskFailed =>
      'Per tracciare con il GPS serve l’accesso alla posizione.';

  @override
  String get gpsDenied =>
      'L’accesso alla posizione è disattivato per Sore Today. Consentilo in Impostazioni o registra la distanza a mano.';

  @override
  String get gpsReduced =>
      'La posizione esatta è disattivata, quindi il percorso sarebbe molto impreciso. Attivala in Impostazioni o registra la distanza a mano.';

  @override
  String get gpsServicesOff =>
      'I servizi di localizzazione sono disattivati su questo telefono. Attivali in Impostazioni o registra la distanza a mano.';

  @override
  String get gpsNoBackground =>
      'Questo telefono non registrerà il percorso con lo schermo bloccato. Tieni aperto Sore Today o registra la distanza a mano.';

  @override
  String get gpsLost =>
      'GPS interrotto: l’accesso alla posizione è stato disattivato. Registra il resto a mano.';

  @override
  String get gpsOpenSettings => 'Apri Impostazioni';

  @override
  String get gpsByHand => 'Registra a mano';

  @override
  String get gpsAutoPause => 'Pausa automatica quando ti fermi';

  @override
  String get gpsAutoPaused => 'In pausa automatica';

  @override
  String get gpsWaiting => 'In attesa del GPS…';

  @override
  String get gpsWeak => 'Segnale GPS debole';

  @override
  String get gpsOk => 'GPS';

  @override
  String get gpsDistance => 'Distanza';

  @override
  String get gpsMovingTime => 'Tempo in movimento';

  @override
  String get gpsPace => 'Ritmo';

  @override
  String get gpsAvgPace => 'Ritmo medio';

  @override
  String get gpsSpeed => 'Velocità';

  @override
  String get gpsAvgSpeed => 'Velocità media';

  @override
  String get gpsClimb => 'Dislivello';

  @override
  String gpsMeters(int meters) {
    return '$meters m';
  }

  @override
  String gpsToGo(String distance) {
    return 'mancano $distance';
  }

  @override
  String get gpsNotificationTitle => 'Registrazione del percorso';

  @override
  String get gpsNotificationText =>
      'Sore Today sta usando il GPS per la tua uscita.';

  @override
  String get gpsRoute => 'Percorso';

  @override
  String get gpsSplits => 'Intermedi';

  @override
  String gpsSplitKm(int number) {
    return 'Km $number';
  }

  @override
  String gpsSplitMile(int number) {
    return 'Miglio $number';
  }

  @override
  String get gpsRoutesTitle => 'Percorsi GPS';

  @override
  String gpsRoutesHint(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count percorsi su questo telefono',
      one: '1 percorso su questo telefono',
      zero: 'Nessun percorso su questo telefono',
    );
    return '$_temp0. Vengono sincronizzati solo distanza, tempo, dislivello e intermedi.';
  }

  @override
  String get gpsDeleteRoutes => 'Elimina tutti i percorsi';

  @override
  String get gpsDeleteRoutesBody =>
      'Le mappe delle tue uscite vengono eliminate per sempre da questo telefono. Distanza, tempo, dislivello e intermedi restano nella cronologia.';

  @override
  String get gpsRoutesInBackup => 'Includi i percorsi nei backup';

  @override
  String get gpsRoutesInBackupHint =>
      'Disattivato: un backup conserva distanza, tempo, dislivello e intermedi, non i luoghi del percorso.';

  @override
  String get heartRateTitle => 'Frequenza cardiaca';

  @override
  String get heartZonesTitle => 'Zone di frequenza cardiaca';

  @override
  String get heartZonesAutomatic => 'Automatiche';

  @override
  String get heartZonesManual => 'Personali';

  @override
  String get heartZonesUnknown => 'Non ancora note';

  @override
  String get heartZonesUnknownHint =>
      'Collega Apple Health per la frequenza cardiaca a riposo e aggiungi l’anno di nascita o la frequenza cardiaca massima.';

  @override
  String heartZonesZone2(String range) {
    return 'Zona 2: $range';
  }

  @override
  String heartZoneName(int zone) {
    return 'Zona $zone';
  }

  @override
  String get heartZonesFrom => 'Calcolate da';

  @override
  String get heartZonesBirthYear => 'Anno di nascita';

  @override
  String get heartZonesMax => 'Frequenza cardiaca massima';

  @override
  String get heartZonesMaxHint => 'Vuoto: stimata dalla tua età.';

  @override
  String get heartZonesOwn => 'Le tue zone';

  @override
  String get heartZonesOwnHint =>
      'I battiti al minuto minimi delle zone da 2 a 5, es. 133,146,159,172. Vuoto: automatiche.';

  @override
  String get heartZoneAlerts => 'Avvisi di zona su Apple Watch';

  @override
  String get heartZoneAlertsHint =>
      'Un tocco sul polso dopo 20 secondi fuori dalla zona obiettivo di un segmento.';

  @override
  String get devicesTitle => 'Dispositivi';

  @override
  String get devicesSignalLive => 'Dispositivi: in diretta';

  @override
  String get devicesSignalTrouble => 'Dispositivi: non rispondono';

  @override
  String get devicesSignalOff => 'Dispositivi: non connessi';

  @override
  String get devicesWatch => 'Apple Watch';

  @override
  String get devicesWatchUses => 'Le tue serie e il timer di riposo';

  @override
  String get devicesWatchUsesHeart =>
      'Le tue serie, il timer di riposo e la frequenza cardiaca';

  @override
  String get devicesStrapUses => 'Frequenza cardiaca';

  @override
  String get devicesStrapUsesWatch => 'Frequenza cardiaca, anche sull’orologio';

  @override
  String get devicesLive => 'In diretta';

  @override
  String get devicesNotResponding => 'Non risponde';

  @override
  String get devicesNotRespondingHint =>
      'L’app sull’orologio è chiusa, oppure l’orologio è fuori portata o non è al polso. Ciò che registri lì arriva quando torna.';

  @override
  String get devicesNotOpen => 'Non aperta';

  @override
  String get devicesNotOpenHint =>
      'Apri l’app sull’orologio per seguire lì questo allenamento.';

  @override
  String get devicesConnecting => 'Connessione…';

  @override
  String get devicesNoHeartRate => 'Nessuna frequenza cardiaca';

  @override
  String get devicesNoHeartRateHint =>
      'Connessa, ma non arrivano battiti. Bagna gli elettrodi e controlla che la fascia aderisca bene.';

  @override
  String get devicesLost => 'Connessione persa';

  @override
  String get devicesLostHint =>
      'Si riconnette da sola. Tieni la fascia indossata e vicina al telefono.';

  @override
  String devicesBpm(int bpm) {
    return '$bpm bpm';
  }

  @override
  String devicesBattery(int percent) {
    return 'Batteria $percent%';
  }

  @override
  String get devicesOpenOnWatch => 'Apri sull’orologio';

  @override
  String get devicesOpenAsked =>
      'Chiesto all’orologio di aprire l’allenamento.';

  @override
  String get devicesOpenFailed => 'Impossibile raggiungere l’orologio.';

  @override
  String get devicesStrapSettings => 'Impostazioni frequenza cardiaca';

  @override
  String get watchLiveTitle => 'In diretta da Apple Watch';

  @override
  String get watchLiveWaiting => 'In attesa di Apple Watch…';

  @override
  String get watchLivePause => 'Pausa';

  @override
  String get watchLiveResume => 'Riprendi';

  @override
  String get watchLiveNext => 'Prossimo segmento';

  @override
  String get watchLiveEnd => 'Termina';

  @override
  String watchLiveZone(int zone) {
    return 'ZONA $zone';
  }

  @override
  String watchLiveLeft(String amount) {
    return 'ancora $amount';
  }

  @override
  String watchLiveOf(int segment, int segments) {
    return '$segment di $segments';
  }

  @override
  String get watchLivePaused => 'In pausa';

  @override
  String get watchLiveEstimate => 'stim.';

  @override
  String get cardioStatsZones => 'Tempo nelle zone di frequenza cardiaca';

  @override
  String cardioStatsOnTarget(int percent) {
    return '$percent% del tempo previsto in zona sull’obiettivo';
  }

  @override
  String get heartRateSourceTitle => 'Fonte della frequenza cardiaca';

  @override
  String get heartRateSourceAutomatic => 'Automatica';

  @override
  String get heartRateSourceWatch => 'Apple Watch';

  @override
  String get heartRateSourceStrap => 'Fascia Bluetooth';

  @override
  String get heartRateSourceNone => 'Nessuna';

  @override
  String heartRateUsingStrap(String strap) {
    return 'In uso $strap; Apple Watch quando la fascia è spenta';
  }

  @override
  String get heartRateUsingWatch =>
      'In uso Apple Watch; una fascia abbinata qui ha la precedenza';

  @override
  String get heartRateUsingWatchOnly =>
      'Solo Apple Watch, anche con una fascia indossata';

  @override
  String heartRateUsingStrapOnly(String strap) {
    return 'Solo $strap; nessuna frequenza cardiaca quando è spenta';
  }

  @override
  String get heartRateNoStrap => 'Abbina una fascia qui sotto';

  @override
  String get heartRateUsingNone =>
      'Nessuna frequenza cardiaca durante gli allenamenti';

  @override
  String get strapTitle => 'Fascia Bluetooth';

  @override
  String get strapForget => 'Dimentica';

  @override
  String get strapFind => 'Cerca una fascia';

  @override
  String get strapFindHint =>
      'Polar, Garmin, Wahoo o qualsiasi fascia cardio standard';

  @override
  String get strapConnected => 'Connessa';

  @override
  String get strapConnecting => 'Connessione…';

  @override
  String get strapDisconnected => 'Non connessa';

  @override
  String get strapNotUsed => 'Non in uso';

  @override
  String get strapScanFailed =>
      'Il Bluetooth è spento o non consentito per Sore Today';

  @override
  String get strapSearching => 'Ricerca… indossa la fascia così si attiva';

  @override
  String get strapTapToPair => 'Tocca la tua fascia per abbinarla';

  @override
  String strapSignal(int bars) {
    return 'Segnale $bars/4';
  }

  @override
  String get watchConflictTitle => 'Allenamento da Apple Watch';

  @override
  String watchConflictBody(String name) {
    return 'L’orologio ha iniziato $name mentre su questo telefono era aperto un altro allenamento. Vuoi tenere entrambi o inserire le serie dell’orologio in quello aperto qui?';
  }

  @override
  String get watchConflictKeepBoth => 'Tieni entrambi';

  @override
  String get watchConflictMerge => 'Unisci';

  @override
  String get cardioChooseActivity => 'Scegli attività';

  @override
  String get cardioChooseActivityLine =>
      'Qualsiasi attività, con un obiettivo o senza';

  @override
  String cardioGroupAtGym(String gym) {
    return 'Qui: $gym';
  }

  @override
  String get cardioGroupMachines => 'Macchine';

  @override
  String get cardioGroupNoEquipment => 'Senza attrezzatura';

  @override
  String get cardioGroupElsewhere => 'Non in questa palestra';

  @override
  String get cardioGroupSkipped => 'Non tra le tue attività';

  @override
  String get cardioGroupElsewhereLine =>
      'Proposte comunque, per quando sei altrove';

  @override
  String get cardioGoalTitle => 'Obiettivo';

  @override
  String get cardioGoalNone => 'Nessun obiettivo';

  @override
  String get cardioGoalTime => 'Tempo';

  @override
  String get cardioGoalDistance => 'Distanza';

  @override
  String get cardioGoalNoneLine => 'Continua finché non la termini.';

  @override
  String get cardioGoalCustom => 'Personalizzato';

  @override
  String get cardioGoalMinutesField => 'Minuti';

  @override
  String cardioGoalDistanceField(String unit) {
    return 'Distanza ($unit)';
  }

  @override
  String get cardioGoalInvalid => 'Inserisci un numero maggiore di zero.';

  @override
  String get cardioGoalStart => 'Inizia';

  @override
  String get cardioGoalUnmeasuredLine =>
      'Qui nulla misura la distanza: termina quando la macchina la indica.';

  @override
  String cardioFreeName(String activity, String goal) {
    return '$activity · $goal';
  }

  @override
  String cardioGoalOf(String goal) {
    return 'Obiettivo $goal';
  }

  @override
  String get cardioGoalOpenLive => 'Nessun obiettivo: termina quando vuoi';

  @override
  String get cardioGoalReached => 'Obiettivo raggiunto. Continua o termina.';

  @override
  String get cardioGoalElapsed => 'Trascorso';

  @override
  String get cardioTimerFinish => 'Termina';

  @override
  String get cardioGoalDone =>
      'Sessione fatta. Termina l’allenamento per salvarla.';

  @override
  String get cardioSuggestedToday => 'Suggerito per oggi';

  @override
  String get cardioActivitiesTitle => 'Inizia un’attività';

  @override
  String get cardioActivitiesLine =>
      'Parti e basta, fissa un obiettivo o fatti guidare dall’app.';

  @override
  String get cardioMoreActivities => 'Altre attività';

  @override
  String get cardioFewerActivities => 'Meno attività';

  @override
  String get cardioWayJustGo => 'Parti e basta';

  @override
  String get cardioWayGoal => 'Con obiettivo';

  @override
  String get cardioWayGuided => 'Componi';

  @override
  String get cardioJustGoLine =>
      'Inizia ora. L’app misura solo tempo, distanza e frequenza cardiaca.';

  @override
  String get cardioJustGoLineNoDistance =>
      'Inizia ora. L’app misura solo tempo e frequenza cardiaca.';

  @override
  String get cardioGoalWayLine =>
      'Mostra quanto manca. Nessun ritmo o zona da mantenere.';

  @override
  String get cardioGuidedShorter => 'Più breve';

  @override
  String get cardioGuidedLonger => 'Più lunga';

  @override
  String get cardioIntentFatBurn => 'Brucia grassi';

  @override
  String get cardioIntentEndurance => 'Resistenza';

  @override
  String get cardioIntentTempo => 'Medio';

  @override
  String get cardioIntentIntervals => 'Intervalli';

  @override
  String cardioRangeBpm(int low, int high) {
    return '$low–$high bpm';
  }

  @override
  String cardioRangeUpTo(int high) {
    return 'Fino a $high bpm';
  }

  @override
  String cardioRangeFrom(int low) {
    return 'Da $low bpm in su';
  }

  @override
  String get cardioTalkFull => 'Riesci a parlare con frasi complete';

  @override
  String get cardioTalkShort => 'Riesci a parlare con frasi brevi';

  @override
  String get cardioTalkFew => 'Solo poche parole alla volta';

  @override
  String get cardioTalkNone => 'Troppo intenso per parlare';

  @override
  String get cardioRangeWordsNote =>
      'Senza una fonte di frequenza cardiaca o le tue zone, ogni intervallo è descritto a sensazione.';

  @override
  String cardioGuidedName(String intent, int minutes) {
    return '$intent · $minutes min';
  }

  @override
  String get builderStartFrom => 'Parti da';

  @override
  String get builderTemplateCustom => 'Personalizzato';

  @override
  String get builderBlocks => 'Blocchi';

  @override
  String builderTotal(String time) {
    return 'Totale $time';
  }

  @override
  String get builderAddBlock => 'Aggiungi blocco';

  @override
  String get builderIntervalSet => 'Gruppo di intervalli';

  @override
  String builderIntervalTitle(int rounds, String work, String rest) {
    return '$rounds × $work / $rest';
  }

  @override
  String get builderWork => 'Lavoro';

  @override
  String get builderRest => 'Riposo';

  @override
  String get builderRounds => 'Giri';

  @override
  String get builderFewerRounds => 'Meno giri';

  @override
  String get builderMoreRounds => 'Più giri';

  @override
  String get builderRestAfterLast => 'Riposo dopo l’ultimo giro';

  @override
  String get builderByTime => 'Tempo';

  @override
  String get builderByDistance => 'Distanza';

  @override
  String get builderTarget => 'Obiettivo';

  @override
  String builderZone(int zone) {
    return 'Zona $zone';
  }

  @override
  String builderZones(int from, int to) {
    return 'Zone $from–$to';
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
  String get builderDone => 'Fine';

  @override
  String get builderRemoveBlock => 'Rimuovi blocco';

  @override
  String builderBlockRemoved(String block) {
    return 'Rimosso: $block';
  }

  @override
  String get builderReorder => 'Trascina per riordinare';

  @override
  String get builderEmpty => 'Aggiungi un blocco per creare la sessione.';

  @override
  String get builderSaveRoutine => 'Salva come scheda';

  @override
  String builderRoutineSaved(String name) {
    return 'Salvato tra le schede: $name';
  }

  @override
  String get builderEditSession => 'Modifica sessione';

  @override
  String get builderEditTitle => 'Sessione cardio';

  @override
  String get builderReadinessLow =>
      'Oggi la Prontezza è bassa: sono scelti Brucia grassi e una sessione più breve. Qualsiasi modello va comunque bene.';

  @override
  String get cardioTargetLabel => 'Resta in';

  @override
  String get cardioTargetIn => 'Nel range';

  @override
  String get cardioTargetBelow => 'Sotto il range: aumenta';

  @override
  String get cardioTargetAbove => 'Sopra il range: rallenta';

  @override
  String get cardioTargetNoHeart => 'Ancora nessuna frequenza cardiaca';

  @override
  String cardioSegmentLeft(String time) {
    return 'ancora $time';
  }

  @override
  String get cardioStrokeNotSet => 'Non impostato';

  @override
  String get cardioStrokeTitle => 'Stile';

  @override
  String get cardioStatsActivity => 'Attività';

  @override
  String summaryInRange(String intent, int inRange, int total) {
    return '$intent: $inRange di $total min nel range';
  }

  @override
  String get pgGoalEyebrow => 'Il tuo obiettivo';

  @override
  String get pgGoalNone => 'Scegli un obiettivo';

  @override
  String get pgGoalNoneHint =>
      'Progressi mette per primo ciò che conta di più.';

  @override
  String get pgGoalHintBuildMuscle =>
      'Prima i muscoli che crescono e quelli in stallo.';

  @override
  String get pgGoalHintGetStronger =>
      'Prima le tue alzate principali e come si muovono.';

  @override
  String get pgGoalHintLoseFat =>
      'Prima il peso corporeo e la forza mantenuta.';

  @override
  String get pgGoalHintGeneralFitness => 'Prima la costanza e il cardio.';

  @override
  String get pgGoalChange => 'Cambia';

  @override
  String get pgGoalPick => 'Scegli';

  @override
  String get pvOverview => 'Panoramica';

  @override
  String get pvHistory => 'Cronologia';

  @override
  String get pvFirstTitle => 'Qui vedrai i tuoi progressi';

  @override
  String get pvFirstBody =>
      'Dopo qualche allenamento vedi quali muscoli crescono, come vanno le alzate principali e le tue serie settimanali.';

  @override
  String get pvFirstAction => 'Inizia il tuo primo allenamento';

  @override
  String get pvNotEnough => 'Dati ancora insufficienti';

  @override
  String get pvNotEnoughMuscle =>
      'Un muscolo compare quando hai fatto le sue alzate in entrambi gli ultimi due periodi di 4 settimane.';

  @override
  String get pvNotEnoughStrength =>
      'Le alzate principali compaiono quando le hai fatte qualche volta in entrambi gli ultimi due periodi di 4 settimane.';

  @override
  String get pvNotEnoughWeight =>
      'Pesati qualche volta in due settimane per vedere dove va il tuo peso.';

  @override
  String get pvNotEnoughTraining =>
      'Allenati ancora qualche settimana per confrontarti con quelle precedenti.';

  @override
  String get pvNothingRecent => 'Nessun allenamento da 4 settimane';

  @override
  String get pvNothingRecentBody =>
      'Iniziane uno e i tuoi numeri ripartono da qui.';

  @override
  String get pvMuscleGrowing => 'Stai crescendo';

  @override
  String pvMuscleGrowingBody(int up, int assessed) {
    return 'Più peso o ripetizioni su $up muscoli di $assessed.';
  }

  @override
  String get pvMuscleHolding => 'Tutto stabile';

  @override
  String pvMuscleHoldingBody(int up, int assessed) {
    return '$up muscoli su $assessed in crescita; la maggior parte ha mantenuto i numeri.';
  }

  @override
  String get pvMuscleSlipping => 'Alcuni muscoli in calo';

  @override
  String pvMuscleSlippingBody(int down, int assessed) {
    return '$down muscoli su $assessed in calo. Forza mostra quali e perché.';
  }

  @override
  String get pvStrengthUp => 'Diventi più forte';

  @override
  String pvStrengthUpBody(String change) {
    return 'Alzate principali in crescita: $change rispetto alle 4 settimane precedenti.';
  }

  @override
  String get pvStrengthHolding => 'La forza è stabile';

  @override
  String pvStrengthHoldingBody(String change) {
    return 'Variazione delle alzate principali: $change, entro le normali oscillazioni quotidiane.';
  }

  @override
  String get pvStrengthDown => 'Le tue alzate sono calate';

  @override
  String pvStrengthDownBody(String change) {
    return 'Variazione delle alzate principali: $change rispetto alle 4 settimane precedenti.';
  }

  @override
  String get pvLosingKept => 'Peso in calo, forza mantenuta';

  @override
  String pvLosingKeptBody(String rate) {
    return '$rate a settimana, e le alzate principali hanno tenuto.';
  }

  @override
  String get pvLosingSlipping => 'Peso in calo, alzate in calo';

  @override
  String pvLosingSlippingBody(String rate) {
    return '$rate a settimana, ma le alzate principali sono calate.';
  }

  @override
  String get pvLosing => 'Peso in calo';

  @override
  String pvLosingBody(String rate) {
    return '$rate a settimana. Le alzate principali compaiono qui quando ce ne sono alcune.';
  }

  @override
  String get pvWeightHolding => 'Il peso è stabile';

  @override
  String get pvWeightGoingUp => 'Il peso aumenta';

  @override
  String pvWeightRateBody(String rate) {
    return '$rate a settimana nelle ultime 4 settimane.';
  }

  @override
  String get pvTrainingMore => 'Ti alleni più spesso';

  @override
  String get pvTrainingSteady => 'Ti alleni con costanza';

  @override
  String get pvTrainingLess => 'Ti alleni meno spesso';

  @override
  String get pvTrainingBody =>
      'Giorni di allenamento delle ultime 4 settimane rispetto alle 4 precedenti.';

  @override
  String pvFigWorkouts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'allenamenti',
      one: 'allenamento',
    );
    return '$_temp0';
  }

  @override
  String get pvFigHardSets => 'serie allenanti';

  @override
  String pvFigRecords(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'record',
      one: 'record',
    );
    return '$_temp0';
  }

  @override
  String get pvFigBodyWeight => 'peso corporeo';

  @override
  String get pvFigPerWeek => 'a settimana';

  @override
  String get pvWeeklyTitle => 'Giorni di allenamento a settimana';

  @override
  String get pvWeeklySub => 'Ultime 8 settimane';

  @override
  String pvWeeklyStreak(int count) {
    return 'Ultime 8 settimane · $count settimane di fila';
  }

  @override
  String get pvStrength => 'Forza';

  @override
  String pvMusclesUp(int up, int assessed) {
    return '$up muscoli su $assessed in crescita';
  }

  @override
  String pvBestGain(String muscle, String change) {
    return 'Miglior progresso: $muscle $change';
  }

  @override
  String pvMuscleWentDown(String muscle, String change) {
    return '$muscle in calo: $change.';
  }

  @override
  String get pvStrengthWindow =>
      'Ultime 4 settimane rispetto alle 4 precedenti';

  @override
  String get pvBody => 'Corpo';

  @override
  String get pvNoWeighIns => 'Ancora nessuna pesata';

  @override
  String get pvNoWeighInsSub => 'Registra il peso per vederne l’andamento';

  @override
  String get pvLogWeight => 'Registra peso';

  @override
  String pvRateAWeek(String rate) {
    return '$rate a settimana';
  }

  @override
  String get pvRateUnknown => 'Ancora qualche pesata e vedrai l’andamento';

  @override
  String get pvCardio => 'Cardio';

  @override
  String pvCardioMinutes(int minutes) {
    return '$minutes min questa settimana';
  }

  @override
  String get pvCardioNone => 'Niente cardio questa settimana';

  @override
  String get pvCardioSub => 'Minuti a settimana, ultime 8 settimane';

  @override
  String get pvMore => 'Altro';

  @override
  String get pvRecovery => 'Recupero';

  @override
  String get pvRecoverySub => 'Quanto ha recuperato ogni muscolo';

  @override
  String get pvRecords => 'Record';

  @override
  String pvRecordsSub(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count nelle ultime 4 settimane',
      one: '1 nelle ultime 4 settimane',
      zero: 'Nessuno nelle ultime 4 settimane',
    );
    return '$_temp0';
  }

  @override
  String get pvRecordsEmpty =>
      'Ancora nessun record. Compaiono qui quando una serie supera la tua migliore.';

  @override
  String get recSearchHint => 'Cerca esercizi';

  @override
  String get recLifts => 'Alzate';

  @override
  String get recCardio => 'Cardio';

  @override
  String recNoMatch(String query) {
    return 'Nessun record corrisponde a “$query”.';
  }

  @override
  String get pvExercises => 'Esercizi';

  @override
  String get pvExercisesSub => 'Ogni alzata e la sua cronologia';

  @override
  String get pvRange4w => '4 settimane';

  @override
  String get pvRange3m => '3 mesi';

  @override
  String get pvRange1y => '1 anno';

  @override
  String pvRangeWindow(String range) {
    return '$range rispetto al periodo precedente ($range)';
  }

  @override
  String pvLiftsSubRange(String window) {
    return 'Massimale stimato, il migliore in: $window';
  }

  @override
  String get pgWindow => 'Ultime 4 settimane rispetto alle 4 precedenti';

  @override
  String get pgLastFourWeeks => 'Ultime 4 settimane';

  @override
  String get pgMuscleTitle => 'Progressi per muscolo';

  @override
  String get pgMuscleEmpty =>
      'Allena gli stessi esercizi per qualche settimana per vedere quali muscoli progrediscono e quali sono in stallo.';

  @override
  String get pgMuscleGroupAttention => 'Da seguire';

  @override
  String get pgMuscleGroupProgressing => 'In progresso';

  @override
  String get pgMuscleGroupHolding => 'Stabili';

  @override
  String get pgMuscleGroupNoData => 'Dati ancora insufficienti';

  @override
  String get pgStatusProgressing => 'In progresso';

  @override
  String get pgStatusHolding => 'Stabile';

  @override
  String get pgStatusStagnating => 'In stallo';

  @override
  String get pgStatusDeclining => 'In calo';

  @override
  String get pgStatusNoData => 'Dati insufficienti';

  @override
  String pgReasonLift(String exercise, String before, String after) {
    return '$exercise: $before → $after';
  }

  @override
  String pgReasonStagnating(String sets) {
    return 'Stessi numeri con $sets serie a settimana';
  }

  @override
  String pgReasonLessWork(String before, String after) {
    return 'Forza mantenuta con meno serie ($before → $after a settimana)';
  }

  @override
  String pgReasonMixed(String up, String down) {
    return '$up in crescita, $down in calo';
  }

  @override
  String get pgReasonNotRecently => 'Non allenato nelle ultime 4 settimane';

  @override
  String get pgReasonTooFew =>
      'Troppo poche sessioni dello stesso esercizio per un confronto';

  @override
  String get pgReasonNoLoads => 'Nessun peso registrato da confrontare';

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
      'Serie migliore di ogni esercizio, prima → recente';

  @override
  String pgMuscleSheetSets(String before, String after) {
    return 'Serie a settimana: $before → $after';
  }

  @override
  String get pgMuscleSheetNote =>
      'Confronto in base al massimale stimato; le ripetizioni in riserva contano se registrate in ogni serie. Sono esclusi riscaldamento, settimane di scarico e di introduzione ed esercizi fatti in uno solo dei due periodi.';

  @override
  String get pgVolumeTitle => 'Serie settimanali per muscolo';

  @override
  String get pgVolumeSub =>
      'Ultime 4 settimane · in ombra: le 10–20 serie a cui puntano molti atleti';

  @override
  String get pgVolumeEmpty => 'Ancora nessuna serie nelle ultime 4 settimane.';

  @override
  String get pgLiftsTitle => 'Alzate principali';

  @override
  String get pgLiftsSub =>
      'Massimale stimato, il migliore delle ultime 4 settimane rispetto alle 4 precedenti';

  @override
  String get pgLiftsEmpty =>
      'Fai le stesse alzate per qualche settimana per vedere come si muovono.';

  @override
  String get pgKeptTitle => 'Forza';

  @override
  String pgKeptYes(String change) {
    return 'Alzate principali mantenute ($change)';
  }

  @override
  String pgKeptNo(String change) {
    return 'Alzate principali in calo ($change)';
  }

  @override
  String get pgKeptEmpty =>
      'Registra le stesse alzate per qualche settimana per vedere se la forza tiene.';

  @override
  String get pgWeightTitle => 'Andamento del peso corporeo';

  @override
  String pgWeightRate(String amount) {
    return '$amount a settimana';
  }

  @override
  String pgWeightBasis(int count, int days) {
    return '$count pesate in $days giorni';
  }

  @override
  String pgWeightGoalWeeks(String goal, String left, int weeks) {
    return 'Obiettivo $goal · mancano $left · circa $weeks settimane a questo ritmo';
  }

  @override
  String pgWeightGoalAway(String goal, String left) {
    return 'Obiettivo $goal · mancano $left · ti stai allontanando';
  }

  @override
  String get pgWeightGoalNone =>
      'Imposta un peso obiettivo per vedere quanto manca.';

  @override
  String get pgWeightEmpty =>
      'Pesati almeno 3 volte in 10 giorni per vedere il tuo ritmo.';

  @override
  String get pgFatTitle => 'Grasso corporeo';

  @override
  String pgFatValue(String percent) {
    return '$percent%';
  }

  @override
  String pgFatChange(String change, String day) {
    return '$change punti dal $day';
  }

  @override
  String get pgFatOne => 'Una sola misura finora';

  @override
  String get pgLastThreeMonths => 'Ultimi 3 mesi';

  @override
  String pgWeightNoneRecent(String weight, String day) {
    return 'Nessuna pesata nelle ultime 4 settimane. Ultima: $weight, $day.';
  }

  @override
  String get pgFatOneRecent => 'Una lettura negli ultimi 3 mesi';

  @override
  String pgFatNoneRecent(String day) {
    return 'Ultima: $day; nessuna negli ultimi 3 mesi';
  }

  @override
  String get pgFatEmpty =>
      'Aggiungi una misura del grasso corporeo, o lascia che arrivi da Apple Health, per seguirlo qui.';

  @override
  String get cardioLiveHeartRate => 'Frequenza cardiaca';

  @override
  String get cardioLiveBpm => 'BPM';

  @override
  String get cardioLiveTimeInZone => 'Tempo in zona';

  @override
  String get cardioLiveAverage => 'Frequenza cardiaca media';

  @override
  String get cardioLiveElapsed => 'Trascorso';

  @override
  String get cardioLiveFinish => 'Termina';

  @override
  String get cardioLiveOpen => 'Vista in diretta';

  @override
  String get cardioLiveMore => 'Distanza, ritmo e segmenti';

  @override
  String get cardioLiveNoHeart => 'In attesa della frequenza cardiaca';

  @override
  String cardioLiveSource(String source) {
    return 'Frequenza cardiaca da $source';
  }

  @override
  String get cardioLiveZonesAssumed =>
      'Zone da una frequenza cardiaca massima stimata. Imposta la tua in Impostazioni.';

  @override
  String get cardioLiveDistance => 'Distanza';

  @override
  String get cardioLivePace => 'Ritmo';

  @override
  String get cardioLiveSegment => 'Segmento';

  @override
  String get cardioLiveTarget => 'Obiettivo';

  @override
  String get cardioLiveNotStarted =>
      'Inizia la sessione per vederla in diretta.';

  @override
  String cardioLiveZoneRange(int low, int high) {
    return '$low–$high bpm';
  }

  @override
  String get wpTitle => 'La tua settimana';

  @override
  String get wpOpen => 'Vedi la tua settimana';

  @override
  String get wpWelcomeTitle => 'Un solo piano per tutta la settimana';

  @override
  String get wpWelcomeBody =>
      'Pesi, cardio e giorni di riposo disposti in modo che le sessioni intense non si scontrino e ogni muscolo abbia il tempo di recuperare.';

  @override
  String get wpWelcomeStrength =>
      'Pesi dal tuo programma, dalle tue schede o da allenamenti Smart';

  @override
  String get wpWelcomeCardio =>
      'Cardio adatto al tuo obiettivo, per lo più in zona 2 facile';

  @override
  String get wpWelcomeRest => 'Giorni di riposo dove servono al corpo';

  @override
  String get wpWelcomeStart => 'Pianifica la mia settimana';

  @override
  String get wpSetupTitle => 'Imposta la tua settimana';

  @override
  String get wpSetupGoal => 'Per cosa ti alleni?';

  @override
  String get wpSetupDays => 'Giorni di pesi a settimana';

  @override
  String get wpSetupRest => 'Tieni almeno un giorno di riposo';

  @override
  String get wpSetupRestHint =>
      'Disattivalo solo se vuoi allenarti ogni giorno.';

  @override
  String get wpSetupDone => 'Mostra la mia settimana';

  @override
  String get wpProposalNote =>
      'Ecco un piano per il resto di questa settimana. Dagli un’occhiata, poi usalo. Puoi cambiare qualsiasi giorno in seguito.';

  @override
  String get wpAccept => 'Usa questo piano';

  @override
  String get wpRegenerate => 'Ripianifica il resto';

  @override
  String get wpRegenerated => 'Resto della settimana ripianificato';

  @override
  String get wpSettings => 'Impostazioni del piano';

  @override
  String get wpRestDay => 'Giorno di riposo';

  @override
  String wpSmartTitle(String focus) {
    return 'Allenamento Smart · $focus';
  }

  @override
  String get wpSmartAny => 'Allenamento Smart';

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
    return 'zona $zone';
  }

  @override
  String get wpStatusDone => 'Fatto';

  @override
  String get wpStatusMissed => 'Mancato';

  @override
  String get wpTotalsTitle => 'Questa settimana';

  @override
  String get wpTotalsSessions => 'Sessioni';

  @override
  String get wpTotalsSets => 'Serie di forza';

  @override
  String get wpTotalsCardio => 'Cardio';

  @override
  String get wpTotalsZones => 'Tempo nelle zone';

  @override
  String wpSetsDone(int sets) {
    return '$sets fatte';
  }

  @override
  String wpMinutesOf(int done, int planned) {
    return '$done di $planned min';
  }

  @override
  String wpZone2Planned(int minutes) {
    return '$minutes min di zona 2 previsti';
  }

  @override
  String wpZonesDone(int z1, int z2, int z3, int z4, int z5) {
    return 'Z1 $z1 · Z2 $z2 · Z3 $z3 · Z4 $z4 · Z5 $z5 min';
  }

  @override
  String get wpStart => 'Inizia';

  @override
  String get wpMove => 'Sposta a un altro giorno';

  @override
  String get wpSwap => 'Scambia con un altro giorno';

  @override
  String get wpRemove => 'Rimuovi dal piano';

  @override
  String get wpAddStrength => 'Aggiungi pesi';

  @override
  String get wpAddCardio => 'Aggiungi cardio facile';

  @override
  String get wpMoveTitle => 'Sposta a';

  @override
  String get wpSwapTitle => 'Scambia con';

  @override
  String get wpRemoved => 'Rimosso dal piano';

  @override
  String get wpNothing => 'Niente in programma';

  @override
  String wpDidThis(String what) {
    return 'Hai fatto: $what';
  }

  @override
  String get wpDidLifting => 'pesi';

  @override
  String wpDidCardio(int minutes) {
    return '$minutes min di cardio';
  }

  @override
  String get wpTodayTitle => 'Piano di oggi';

  @override
  String get wpTodayRest =>
      'Oggi giorno di riposo. Il recupero fa parte dell’allenamento.';

  @override
  String get wpInviteTitle => 'Pianifica tutta la settimana';

  @override
  String get wpInviteBody =>
      'Forza, cardio e riposo in un’unica vista, in base al tuo obiettivo.';

  @override
  String get wpEasyWeek => 'Settimana facile del tuo programma';

  @override
  String get wpReasonProgramSchedule =>
      'Il tuo programma prevede allenamento in questo giorno.';

  @override
  String get wpReasonProgramNext =>
      'Prossimo giorno del programma, distanziato dall’ultimo.';

  @override
  String get wpReasonRoutinePlan =>
      'Il tuo piano settimanale prevede questa scheda in questo giorno.';

  @override
  String get wpReasonSplitRotation =>
      'Prossimo giorno del tuo split, lontano dagli stessi muscoli.';

  @override
  String get wpReasonEasyWeek =>
      'Una settimana facile del programma: vai leggero.';

  @override
  String get wpReasonZone2Base =>
      'La zona 2 facile costruisce la base che serve al tuo obiettivo.';

  @override
  String get wpReasonZone2Support =>
      'Breve e facile: aiuta il recupero senza togliere nulla ai pesi.';

  @override
  String get wpReasonHardSession =>
      'La tua sessione intensa, lontana dai giorni di gambe.';

  @override
  String get wpReasonLongSession =>
      'La sessione lunga e facile della settimana, in un giorno senza pesi.';

  @override
  String get wpReasonRestAfterHard => 'Riposo dopo un giorno intenso.';

  @override
  String get wpReasonRestBeforeHard =>
      'Riposo per arrivare al meglio a domani.';

  @override
  String get wpReasonRestDay =>
      'Riposo: il recupero fa parte dell’allenamento.';

  @override
  String get wpReasonAdded => 'L’hai aggiunto tu.';

  @override
  String get tsTodayEyebrow => 'Oggi';

  @override
  String get tsDoneTitle => 'Per oggi hai finito';

  @override
  String get tsInProgressTitle => 'Allenamento in corso';

  @override
  String get tsPartlyTitle => 'Una parte di oggi è fatta';

  @override
  String get tsPlannedTitle => 'Previsto per oggi';

  @override
  String get tsRestTitle => 'Oggi giorno di riposo';

  @override
  String get tsRestBody => 'Il recupero fa parte dell’allenamento.';

  @override
  String get tsNothingTitle => 'Oggi niente in programma';

  @override
  String get tsNothingBody => 'Allenati se ti va, oppure prenditela comoda.';

  @override
  String get tsStillPlanned => 'Ancora previsto oggi';

  @override
  String tsMinutes(String title, int minutes) {
    return '$title · $minutes min';
  }

  @override
  String get tsSummary => 'Riepilogo';

  @override
  String get tsContinue => 'Continua';

  @override
  String get tsStart => 'Inizia';

  @override
  String tsMissedYesterday(String what) {
    return 'Mancato ieri: $what';
  }

  @override
  String get tsUpNext => 'Prossimo';

  @override
  String tsUpNextWhen(String when) {
    return 'Prossimo · $when';
  }

  @override
  String tsTomorrow(String weekday) {
    return 'Domani · $weekday';
  }

  @override
  String tsInDays(String weekday, int days) {
    return '$weekday · tra $days giorni';
  }

  @override
  String get tsInSequence => 'Prossimo nel tuo programma';

  @override
  String tsRestFirst(String when) {
    return '$when: giorno di riposo';
  }

  @override
  String get tsNotToday =>
      'Non è per oggi. Se vuoi, puoi iniziarlo in anticipo.';

  @override
  String get tsStartEarly => 'Inizia in anticipo';

  @override
  String get tsKindStrength => 'Forza';

  @override
  String get tsKindCardio => 'Cardio';

  @override
  String get tsKindRest => 'Riposo';

  @override
  String tsSpot(String unit, int week, int day, String name) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'Ciclo',
      'other': 'Settimana',
    });
    return '$_temp0 $week · Giorno $day · $name';
  }

  @override
  String tsSpotNoWeek(int day, String name) {
    return 'Giorno $day · $name';
  }

  @override
  String tsSpotNoName(String unit, int week, int day) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'Ciclo',
      'other': 'Settimana',
    });
    return '$_temp0 $week · Giorno $day';
  }

  @override
  String tsSpotDayOnly(int day) {
    return 'Giorno $day';
  }

  @override
  String get tsWorkout => 'Allenamento';

  @override
  String get wpReasonYourPlan =>
      'Il tuo piano. Il resto della settimana è organizzato intorno a questo.';

  @override
  String get wpStatusSkipped => 'Saltato';

  @override
  String get paAdd => 'Pianifica un’attività';

  @override
  String get paEditTitle => 'Modifica il tuo piano';

  @override
  String get paWhat => 'Cosa';

  @override
  String get paWhen => 'Quando';

  @override
  String get paToday => 'Oggi';

  @override
  String get paTomorrow => 'Domani';

  @override
  String get paMore => 'Altre attività';

  @override
  String get paMoreTitle => 'Altre attività';

  @override
  String get paMoreCardio => 'Cardio';

  @override
  String get paMoreOther => 'Altro';

  @override
  String get paWhenTitle => 'Scegli un giorno';

  @override
  String get paChange => 'Cambia';

  @override
  String paDayRelative(String relative, String day) {
    return '$relative · $day';
  }

  @override
  String get paDistance => 'Distanza (km)';

  @override
  String get paDuration => 'Durata (min)';

  @override
  String paByItsBlocks(int minutes) {
    return '$minutes min, secondo i blocchi';
  }

  @override
  String get paRemoveBlocks => 'Rimuovi i blocchi';

  @override
  String get paHowHard => 'Quanto intenso';

  @override
  String get paEasy => 'Facile';

  @override
  String get paModerate => 'Moderato';

  @override
  String get paHard => 'Intenso';

  @override
  String get paName => 'Nome (facoltativo)';

  @override
  String get paSave => 'Salva';

  @override
  String get paRemove => 'Rimuovi';

  @override
  String get paTypeRun => 'Corsa';

  @override
  String get paTypeRide => 'Bici';

  @override
  String get paTypeSwim => 'Nuoto';

  @override
  String get paTypeHike => 'Escursione';

  @override
  String get paTypeSport => 'Sport';

  @override
  String get paTypeStrength => 'Sessione di forza';

  @override
  String get paTypeHardDay => 'Altro giorno intenso';

  @override
  String get paTypeRest => 'Giorno di riposo';

  @override
  String paKm(String what, String km) {
    return '$what · $km km';
  }

  @override
  String paMin(String what, int minutes) {
    return '$what · $minutes min';
  }

  @override
  String get paDone => 'Fatto';

  @override
  String get paSkip => 'Salta';

  @override
  String get paEdit => 'Modifica';

  @override
  String get paNotYet => 'Non ancora';

  @override
  String paLine(String effort, int minutes) {
    return '$effort · $minutes min';
  }

  @override
  String wpForecast(String legs, String upper) {
    return 'Gambe: $legs · Parte alta: $upper';
  }

  @override
  String get wpBandFresh => 'in forma';

  @override
  String get wpBandRecovering => 'in recupero';

  @override
  String get wpBandTired => 'in affaticamento';

  @override
  String get ppTitle => 'Un suggerimento per il tuo programma';

  @override
  String ppSwap(
    String day,
    String title,
    String otherDay,
    String otherTitle,
    String what,
  ) {
    return 'Scambia $title ($day) con $otherTitle ($otherDay): le 48 ore prima di “$what” restano libere.';
  }

  @override
  String ppMove(String day, String title, String otherDay, String what) {
    return 'Sposta $title ($day) a $otherDay: le 48 ore prima di “$what” restano libere.';
  }

  @override
  String ppMilderLegs(String day, String title, String what, String when) {
    return '$title ($day) più leggero: una serie in meno per ogni alzata di gambe, ognuna fermata una rep più lontano dal cedimento. “$what”: $when.';
  }

  @override
  String ppMilderUpper(String day, String title, String what, String when) {
    return '$title ($day) più leggero: una serie in meno per ogni alzata di schiena e spalle, ognuna fermata una rep più lontano dal cedimento. “$what”: $when.';
  }

  @override
  String ppTaper(
    String day,
    String title,
    int percent,
    String what,
    String when,
  ) {
    return '$title ($day) più leggero prima della gara: $percent% di serie in meno, stessi pesi. “$what”: $when.';
  }

  @override
  String get ppWhenToday => 'oggi';

  @override
  String get ppWhenTomorrow => 'domani';

  @override
  String ppWhenOn(String weekday) {
    return '$weekday';
  }

  @override
  String ppWhenIn(int days) {
    return 'tra $days giorni';
  }

  @override
  String get ppAccept => 'Accetta';

  @override
  String get ppDecline => 'No, grazie';

  @override
  String get ppAccepted =>
      'Suggerimento applicato. Il programma mantiene il suo calendario.';

  @override
  String get noticeUndo => 'Annulla';

  @override
  String get noticeDismiss => 'Ignora';

  @override
  String smTaper(String what, String when) {
    return 'Meno serie prima della gara: $what $when';
  }

  @override
  String get paMatters => 'È importante?';

  @override
  String get paImportanceRoutine => 'Normale';

  @override
  String get paImportanceKey => 'Importante';

  @override
  String get paImportanceRace => 'Gara';

  @override
  String get paImportanceRoutineHint =>
      'Parte della tua settimana: il piano si adatta solo di poco.';

  @override
  String get paImportanceKeyHint =>
      'Nelle 48 ore prima niente lavoro pesante per ciò che impegna.';

  @override
  String get paImportanceRaceHint =>
      'Come una importante, e i pesi si alleggeriscono nelle due settimane prima.';

  @override
  String paRepeat(String weekday) {
    return 'Ogni $weekday';
  }

  @override
  String paChangeSeries(String weekday) {
    return 'Cambia ogni $weekday';
  }

  @override
  String get paRemoveOnce => 'Rimuovi solo questa';

  @override
  String get paRemoveSeries => 'Rimuovi questa e tutte le successive';

  @override
  String get paHowOften => 'Con che frequenza';

  @override
  String get paOnce => 'Solo questo giorno';

  @override
  String get paThisOne => 'Solo questa';

  @override
  String get paLifting => 'Allenamento';

  @override
  String get paLiftingFree => 'Allenamento libero';

  @override
  String get paLiftingSmart => 'Allenamento Smart';

  @override
  String get paLiftingTitle => 'Quale allenamento';

  @override
  String get paLiftingRoutines => 'Le tue schede';

  @override
  String get wpPlanDay => 'Pianifica questo giorno';

  @override
  String wpPlanOn(String day) {
    return 'Pianifica $day';
  }

  @override
  String wpDayOver(String weekday) {
    return 'Questo giorno è passato. Pianifica il prossimo ($weekday), una volta o ogni settimana.';
  }

  @override
  String get wpWeekThis => 'Questa settimana';

  @override
  String get wpWeekNext => 'Prossima settimana';

  @override
  String get wpWeekLast => 'Settimana scorsa';

  @override
  String wpWeekRange(String from, String to) {
    return '$from – $to';
  }

  @override
  String get wpWeekPrevious => 'Settimana precedente';

  @override
  String get wpWeekFollowing => 'Settimana successiva';

  @override
  String get wpBackToThisWeek => 'Torna a questa settimana';

  @override
  String get paWeekly => 'Ogni settimana';

  @override
  String paImportanceLine(String importance, String rest) {
    return '$importance · $rest';
  }

  @override
  String get smAheadTitle => 'In arrivo';

  @override
  String get smAheadNone => 'Niente in programma per i prossimi tre giorni.';

  @override
  String get smAheadUsed => 'L’allenamento di oggi ne tiene conto.';

  @override
  String smReadinessHold(int score) {
    return 'Prontezza $score: stessi pesi dell’ultima volta';
  }

  @override
  String smReadinessLighter(int score) {
    return 'Prontezza $score: meno serie, nessun peso in più';
  }

  @override
  String smReadinessLighterCardio(int score) {
    return 'Prontezza $score: meno serie, nessun peso in più, cardio facile';
  }

  @override
  String get smReadinessHoldPlain => 'Stessi pesi dell’ultima volta';

  @override
  String get smReadinessLighterPlain => 'Meno serie, nessun peso in più';

  @override
  String get smReadinessLighterCardioPlain =>
      'Meno serie, nessun peso in più, cardio facile';

  @override
  String get smReadinessHoldWhy => 'Pesi invariati, la tua risposta di oggi';

  @override
  String get smReadinessLighterWhy =>
      'Più leggero oggi, la tua risposta di oggi';

  @override
  String smWas(String value) {
    return '(prima $value)';
  }

  @override
  String smNamesAnd(String first, String last) {
    return '$first e $last';
  }

  @override
  String smHeldNote(String names) {
    return 'Pesi: la progressione chiedeva di più su $names; oggi restano i pesi dell’ultima volta.';
  }

  @override
  String smLighterLegs(String what, String when) {
    return 'Più leggero sulle gambe: $what $when';
  }

  @override
  String smLighterUpper(String what, String when) {
    return 'Più leggero sulla parte alta: $what $when';
  }

  @override
  String smEasyCardio(String what, String when) {
    return 'Il cardio resta facile: $what $when';
  }

  @override
  String smHarder(String when) {
    return 'Un po’ di più oggi: giorno di riposo $when';
  }

  @override
  String get smWhenTomorrow => 'domani';

  @override
  String smWhenOn(String weekday) {
    return '$weekday';
  }

  @override
  String get smPlanAsUsual => 'Pianifica come al solito';

  @override
  String get smFollowPlans => 'Tieni conto dei miei piani';

  @override
  String get dtToday => 'Oggi';

  @override
  String dtNextLifting(String what, String when) {
    return 'Prossimo: $what · $when';
  }

  @override
  String get dtTrainAgain => 'Allenati di nuovo oggi';

  @override
  String get dtAgainTitle => 'Seconda sessione di oggi';

  @override
  String get dtAgainBody =>
      'I muscoli già allenati oggi lasciano spazio agli altri, a meno che tu non li scelga.';

  @override
  String dtBackToNext(String when) {
    return 'Pianificalo invece per $when';
  }

  @override
  String dtSessionLine(String name, int minutes) {
    return '$name · $minutes min';
  }

  @override
  String get dtInProgressBody => 'Finiscilo prima di iniziarne un altro.';

  @override
  String dtDoneLine(String what) {
    return '$what oggi';
  }

  @override
  String dtDoneLineFrom(String what, String store) {
    return '$what oggi, da $store';
  }

  @override
  String dtNextCardio(String when) {
    return 'Prossimo cardio · $when';
  }

  @override
  String get dtEasyOnly =>
      'Solo opzioni facili: la sessione di oggi è stata intensa o lunga.';

  @override
  String get smWhenToday => 'oggi';

  @override
  String smNoCardioBlock(String what, String when) {
    return 'Nessun blocco cardio: $what $when';
  }

  @override
  String get cardioWhyEasyAfterToday =>
      'Facile, dopo una sessione intensa o lunga di oggi.';

  @override
  String get cardioWhyEasyForReadiness =>
      'Facile, perché oggi la Prontezza è bassa.';

  @override
  String get daTodayInline => 'oggi';

  @override
  String daTomorrowInline(String weekday) {
    return 'domani · $weekday';
  }

  @override
  String get daWhyNoLifting => 'Per oggi: oggi non hai ancora fatto pesi.';

  @override
  String get daWhyNoCardio => 'Per oggi: oggi ancora niente cardio.';

  @override
  String get daWhyPlanned => 'Per oggi: è nel piano di oggi.';

  @override
  String get daWhyWeekNeeds =>
      'Per oggi: altrimenti il cardio della settimana non entra nei giorni rimasti.';

  @override
  String daWhyLifted(String when, String what) {
    return 'Per $when: oggi hai già fatto $what.';
  }

  @override
  String daWhyLiftedNoCardio(String when, String what) {
    return 'Per $when: oggi hai fatto $what e non è previsto cardio.';
  }

  @override
  String daWhyCardioDone(String when, String what) {
    return 'Per $when: $what di oggi copre già il cardio di oggi.';
  }

  @override
  String daWhyCardioDoneFrom(String when, String what, String store) {
    return 'Per $when: $what di oggi da $store copre già il cardio di oggi.';
  }

  @override
  String daWhyCardioCounts(String when, String what) {
    return 'Per $when: $what di oggi conta già come allenamento di oggi.';
  }

  @override
  String daWhyCardioCountsFrom(String when, String what, String store) {
    return 'Per $when: $what di oggi da $store conta già come allenamento di oggi.';
  }

  @override
  String get daWhyInProgress =>
      'C’è un allenamento in corso. Finiscilo prima di iniziarne un altro.';

  @override
  String daBasis(String parts) {
    return 'In base a $parts.';
  }

  @override
  String daJoin2(String a, String b) {
    return '$a e $b';
  }

  @override
  String daJoin3(String a, String b, String c) {
    return '$a, $b e $c';
  }

  @override
  String get daPartToday => 'ciò che hai allenato oggi';

  @override
  String daPartTodayHealth(String store) {
    return 'ciò che hai allenato oggi ($store incluso)';
  }

  @override
  String get daPartRecovery => 'il tuo recupero';

  @override
  String get daPartWeekPlan => 'il tuo piano settimanale';

  @override
  String get daPartCardioGoal => 'il tuo obiettivo cardio settimanale';

  @override
  String get daChangeWeekPlan => 'Piano settimanale';

  @override
  String get daChangeProfile => 'Profilo di allenamento';

  @override
  String get daChangeCardio => 'Impostazioni cardio';

  @override
  String get daAddCardio => 'Aggiungi cardio oggi';

  @override
  String daSeeWorkout(String when) {
    return 'Vedi l’allenamento per $when';
  }

  @override
  String daSeeSession(String when) {
    return 'Vedi la sessione per $when';
  }

  @override
  String get daHideNext => 'Nascondi';

  @override
  String get daCaptionToday => 'Per oggi';

  @override
  String get daCaptionDone => 'Fatto oggi';

  @override
  String get daCaptionInProgress => 'In corso';

  @override
  String get anTitle => 'Verifica del piano';

  @override
  String get anOpen => 'Vedi la verifica completa';

  @override
  String anCountOnTarget(int count) {
    return '$count a posto';
  }

  @override
  String anCountWorthALook(int count) {
    return '$count da rivedere';
  }

  @override
  String anCountHoldingBack(int count) {
    return '$count che ti frenano';
  }

  @override
  String get anAllOnTarget => 'Tutte le verifiche sono a posto.';

  @override
  String anCheckedFor(String goal, String level) {
    return 'Verificato per $goal · $level';
  }

  @override
  String get anChangeProfile => 'Cambia obiettivo';

  @override
  String get anEmpty =>
      'Aggiungi esercizi per vedere come se la cava questo piano.';

  @override
  String get anSessionNote =>
      'Questa è una sola sessione. Le verifiche settimanali richiedono una settimana intera: inserisci la scheda nel piano settimanale o in un programma per vederle.';

  @override
  String get anStatusOnTarget => 'A posto';

  @override
  String get anStatusWorthALook => 'Da rivedere';

  @override
  String get anStatusHoldingBack => 'Ti frena';

  @override
  String get anGuideline => 'Indicazione';

  @override
  String get anGuidelineNote =>
      'Un’indicazione, non un voto: la ricerca non fissa uno standard certo.';

  @override
  String anInWeeks(String weeks) {
    return 'Nelle settimane $weeks';
  }

  @override
  String anInWeek(String week) {
    return 'Nella settimana $week';
  }

  @override
  String get anInEveryWeek => 'In ogni settimana';

  @override
  String anSets(num count, String value) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$value serie',
      one: '$value serie',
    );
    return '$_temp0';
  }

  @override
  String anDays(num count, String value) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$value giorni',
      one: '$value giorno',
    );
    return '$_temp0';
  }

  @override
  String anMinutes(String minutes) {
    return '$minutes min';
  }

  @override
  String anNotClassified(String names) {
    return 'Non ancora classificati per movimento: $names. Contano per i muscoli, non per gli schemi motori o l’equilibrio.';
  }

  @override
  String get anCheckKeyLift => 'Alzate principali';

  @override
  String get anCheckMuscleVolume => 'Serie settimanali';

  @override
  String get anCheckMuscleFrequency => 'Giorni di allenamento per muscolo';

  @override
  String get anCheckMovementPatterns => 'Schemi motori';

  @override
  String get anCheckPushPull => 'Push e pull';

  @override
  String get anCheckQuadHinge => 'Gambe: ginocchia e anche';

  @override
  String get anCheckRepRange => 'Range di ripetizioni';

  @override
  String get anCheckBackToBack => 'Giorni consecutivi';

  @override
  String get anCheckSessionMuscle => 'Serie per muscolo a sessione';

  @override
  String get anCheckSessionWorkload => 'Dimensione della sessione';

  @override
  String get anCheckSessionTime => 'Tempo della sessione';

  @override
  String get anCheckProgression => 'Progressione';

  @override
  String get anCheckDeload => 'Settimane più leggere';

  @override
  String get anCheckEffort => 'Obiettivi di sforzo';

  @override
  String get anSectionFindings => 'Cosa rivedere';

  @override
  String get anSectionOnTarget => 'A posto';

  @override
  String get anSectionWeeks => 'Settimane';

  @override
  String get anWeeksHint =>
      'Serie a settimana, settimana per settimana. Toccane una per verificarla.';

  @override
  String anWeekShort(String week) {
    return 'S$week';
  }

  @override
  String get anWeekLighter => 'Leggera';

  @override
  String anShowingWeek(String week) {
    return 'Settimana $week';
  }

  @override
  String get anSectionVolume => 'Serie settimanali per muscolo';

  @override
  String get anVolumeHint =>
      'In ombra: il range per il tuo obiettivo. Tocca un muscolo per vedere cosa lo allena.';

  @override
  String get anSectionGrid => 'Muscoli per giorno';

  @override
  String get anGridHint =>
      'Serie di ogni muscolo in ogni giorno. Con contorno: impegnato due giorni di fila.';

  @override
  String get anSectionFigure => 'Serie sul corpo';

  @override
  String get anSectionBalance => 'Equilibrio';

  @override
  String get anBalancePush => 'Push';

  @override
  String get anBalancePull => 'Pull';

  @override
  String get anBalanceKnee => 'Ginocchia';

  @override
  String get anBalanceHip => 'Anche';

  @override
  String anBalanceRange(String min, String max, String first, String second) {
    return 'Indicazione: $second a $min–$max volte $first';
  }

  @override
  String get anSectionPatterns => 'Schemi motori';

  @override
  String get anPatternMissing => 'Nessuno';

  @override
  String get anSectionReps => 'Range di ripetizioni';

  @override
  String get anRepsHeavy => 'Pesante 1–5';

  @override
  String get anRepsModerate => 'Moderato 6–12';

  @override
  String get anRepsLight => 'Leggero 13+';

  @override
  String get anSectionTime => 'Tempo della sessione';

  @override
  String anTimeBudget(String minutes) {
    return 'Le tue sessioni: $minutes min';
  }

  @override
  String get anTimeNoBudget =>
      'Salva il tuo profilo di allenamento per confrontare le sessioni con il tuo tempo.';

  @override
  String anDrillTarget(String min, String max) {
    return 'Range per il tuo obiettivo: $min–$max serie a settimana';
  }

  @override
  String anDrillEmpty(String muscle) {
    return 'Nulla in questo piano allena questo muscolo: $muscle.';
  }

  @override
  String get anDrillHelper =>
      'I muscoli di supporto contano una parte di serie.';

  @override
  String anDrillPerWeek(String sets) {
    return '$sets a settimana';
  }

  @override
  String get anPatternSquat => 'Squat';

  @override
  String get anPatternHinge => 'Hip hinge';

  @override
  String get anPatternHorizontalPush => 'Spinta orizzontale';

  @override
  String get anPatternVerticalPush => 'Spinta sopra la testa';

  @override
  String get anPatternHorizontalPull => 'Rematore';

  @override
  String get anPatternVerticalPull => 'Tirata verticale';

  @override
  String get anLiftSquat => 'Squat';

  @override
  String get anLiftBench => 'Panca piana';

  @override
  String get anLiftDeadlift => 'Stacco da terra';

  @override
  String get anLiftOverhead => 'Military press';

  @override
  String anVolumeTitle(String muscle, String sets) {
    return '$muscle: $sets a settimana';
  }

  @override
  String anVolumeLow(String min, String max) {
    return 'Sotto le $min–$max serie a settimana adatte al tuo obiettivo. La crescita continua ad aumentare con le serie settimanali fino a circa quel punto.';
  }

  @override
  String get anVolumeMissing => 'Nulla nel piano lo allena direttamente.';

  @override
  String anVolumeHigh(String min, String max) {
    return 'Sopra le $min–$max serie a settimana adatte al tuo obiettivo. Di più raramente aggiunge crescita e costa recupero.';
  }

  @override
  String anFrequencyTitle(String muscle, String days) {
    return '$muscle: $days a settimana';
  }

  @override
  String anFrequencyBody(String days) {
    return 'Distribuite su almeno $days a settimana, le stesse serie rendono di più.';
  }

  @override
  String anSessionMuscleTitle(String muscle, String sets, String day) {
    return '$muscle: $sets, $day';
  }

  @override
  String anSessionMuscleBody(String sets) {
    return 'Oltre circa $sets per un muscolo in una sessione, altre serie aggiungono poco.';
  }

  @override
  String anBackToBackTitle(String muscle, String day, String nextDay) {
    return '$muscle: $day e $nextDay';
  }

  @override
  String anBackToBackSameTitle(String muscle, String day) {
    return '$muscle: $day, due giorni di fila';
  }

  @override
  String anBackToBackBody(String sets, String nextSets) {
    return '$sets e $nextSets in giorni consecutivi lasciano poco tempo per recuperare.';
  }

  @override
  String anPatternTitle(String pattern) {
    return 'Manca: $pattern';
  }

  @override
  String get anPatternBody =>
      'Un piano che copre i movimenti di base allena il corpo in modo uniforme.';

  @override
  String anPushPullTitle(String push, String pull) {
    return 'Push $push · pull $pull a settimana';
  }

  @override
  String get anPushPullBody =>
      'Un’indicazione comune è tirare circa quanto si spinge.';

  @override
  String anQuadHingeTitle(String quad, String hinge) {
    return 'Ginocchia $quad · anche $hinge a settimana';
  }

  @override
  String get anQuadHingeBody =>
      'Un’indicazione comune è tenere il lavoro d’anca (hinge, leg curl) vicino a quello di ginocchio (squat, affondi, leg extension).';

  @override
  String anRepsHeavyTitle(String share) {
    return 'Il $share% delle serie è da 1–5 reps';
  }

  @override
  String get anRepsHeavyBody =>
      'Per il tuo obiettivo la maggior parte delle serie rende meglio da 6 ripetizioni in su. Le serie molto pesanti costano più recupero a parità di crescita.';

  @override
  String get anRepsNoHeavyTitle =>
      'Nessuna serie pesante nelle alzate principali';

  @override
  String anRepsFewHeavyTitle(String share) {
    return '$share% di serie pesanti nelle alzate principali';
  }

  @override
  String get anRepsStrengthBody =>
      'La forza cresce soprattutto facendo serie pesanti da 1–5 ripetizioni nelle alzate in cui vuoi migliorare.';

  @override
  String anKeyLiftMissingTitle(String lift) {
    return 'Manca: $lift';
  }

  @override
  String get anKeyLiftMissingBody =>
      'Per diventare più forte in un’alzata, il piano deve allenarla.';

  @override
  String anKeyLiftTitle(String lift, String sets, String days) {
    return '$lift: $sets in $days a settimana';
  }

  @override
  String anKeyLiftBody(String sets, String days) {
    return 'La forza aumenta con circa $sets a settimana dell’alzata, distribuite su $days o più.';
  }

  @override
  String anWorkloadTitle(String day, String sets) {
    return '$day: $sets';
  }

  @override
  String anWorkloadBody(String sets) {
    return 'Oltre circa $sets in una sessione, concentrazione e sforzo calano nelle ultime.';
  }

  @override
  String anTimeTitle(String day, String minutes) {
    return '$day: circa $minutes';
  }

  @override
  String anTimeBody(String minutes) {
    return 'Più dei $minutes che hai per una sessione.';
  }

  @override
  String get anProgressionTitle => 'Tutte le settimane sono uguali';

  @override
  String get anProgressionBody =>
      'Nulla cambia da una settimana all’altra e non c’è una regola di progressione, quindi il piano non dice mai quando aumentare peso o ripetizioni.';

  @override
  String anDeloadMissingTitle(String weeks) {
    return '$weeks settimane senza una più leggera';
  }

  @override
  String get anDeloadMissingBody =>
      'Ogni tanto una settimana più leggera smaltisce la fatica, così le settimane intense continuano a rendere.';

  @override
  String anDeloadHeavyTitle(String week) {
    return 'La settimana $week è appena più leggera';
  }

  @override
  String anDeloadHeavyBody(String share) {
    return 'Mantiene il $share% delle serie di una settimana normale con lo stesso sforzo.';
  }

  @override
  String get anEffortTitle => 'Nessun obiettivo di sforzo';

  @override
  String get anEffortBody =>
      'Nessuna serie dice quanto spingere, quindi le settimane non possono dire quando forzare e quando mollare.';

  @override
  String get anOnTargetBody => 'Qui non c’è nulla da cambiare.';

  @override
  String anFixAddSets(String sets, String muscle) {
    return 'Aggiungi circa $sets a settimana. Muscolo: $muscle.';
  }

  @override
  String anFixRemoveSets(String sets, String muscle) {
    return 'Togli circa $sets a settimana. Muscolo: $muscle.';
  }

  @override
  String anFixSpread(String muscle, String days) {
    return 'Allena $muscle in $days a settimana: sposta alcune serie a un altro giorno.';
  }

  @override
  String anFixMoveSets(String sets, String muscle, String day) {
    return 'Sposta circa $sets ($muscle) da $day a un altro giorno.';
  }

  @override
  String anFixSpaceDays(String day, String nextDay, String muscle) {
    return 'Metti un giorno di riposo tra $day e $nextDay, o togli da uno dei due questo lavoro: $muscle.';
  }

  @override
  String anFixSpaceSameDay(String day, String muscle) {
    return 'Metti un giorno di riposo tra $day e la volta successiva, o togli da una delle due questo lavoro: $muscle.';
  }

  @override
  String get anFixPatternSquat =>
      'Aggiungi uno squat, una leg press o un affondo.';

  @override
  String get anFixPatternHinge =>
      'Aggiungi uno stacco rumeno, un hip thrust o una hyperextension.';

  @override
  String get anFixPatternHorizontalPush =>
      'Aggiungi una panca piana, dei piegamenti o una chest press.';

  @override
  String get anFixPatternVerticalPush => 'Aggiungi una spinta sopra la testa.';

  @override
  String get anFixPatternHorizontalPull => 'Aggiungi un rematore.';

  @override
  String get anFixPatternVerticalPull => 'Aggiungi trazioni o lat machine.';

  @override
  String anFixMorePull(String sets) {
    return 'Aggiungi circa $sets di rematori o lat machine a settimana.';
  }

  @override
  String anFixMorePush(String sets) {
    return 'Aggiungi circa $sets di spinte o piegamenti a settimana.';
  }

  @override
  String anFixMoreKnee(String sets) {
    return 'Aggiungi circa $sets di squat, affondi o leg extension a settimana.';
  }

  @override
  String anFixMoreHip(String sets) {
    return 'Aggiungi circa $sets di hinge o leg curl a settimana.';
  }

  @override
  String get anFixModerateReps => 'Porta alcune serie a 6–12 ripetizioni.';

  @override
  String get anFixHeavyReps =>
      'Rendi pesanti alcune serie delle alzate principali: 1–5 ripetizioni.';

  @override
  String get anFixLightReps =>
      'Aggiungi qualche serie più leggera da 13–20 ripetizioni.';

  @override
  String anFixTrimSets(String sets, String day) {
    return 'Togli circa $sets ($day), o dividi la sessione su due giorni.';
  }

  @override
  String anFixTrimMinutes(String minutes, String day) {
    return 'Togli circa $minutes ($day): meno serie o riposi più brevi.';
  }

  @override
  String get anFixLiftSquat => 'Aggiungi uno squat o una variante simile.';

  @override
  String get anFixLiftBench =>
      'Aggiungi una panca piana o una variante simile.';

  @override
  String get anFixLiftDeadlift =>
      'Aggiungi uno stacco da terra o una variante simile.';

  @override
  String get anFixLiftOverhead =>
      'Aggiungi una military press o una variante simile.';

  @override
  String anFixLiftSets(String sets, String exercise) {
    return 'Porta $exercise a circa $sets a settimana.';
  }

  @override
  String anFixLiftDays(String exercise, String days) {
    return 'Allena $exercise in $days a settimana.';
  }

  @override
  String get anFixProgression =>
      'Imposta una regola di progressione o rendi un po’ più dure le settimane successive.';

  @override
  String anFixDeload(String weeks) {
    return 'Pianifica una settimana più leggera circa ogni $weeks settimane.';
  }

  @override
  String anFixLightenDeload(String week) {
    return 'Nella settimana $week riduci le serie di circa un terzo o fermati più lontano dal cedimento.';
  }

  @override
  String get anFixEffort =>
      'Imposta le ripetizioni in riserva sulle serie allenanti principali.';

  @override
  String get anSectionSessionVolume => 'Serie per muscolo';

  @override
  String get anSessionVolumeHint =>
      'Serie di ogni muscolo in questa sessione. In ombra: fin dove altre serie in una sessione aggiungono poco.';

  @override
  String get anWeeksLegend => 'Le barre chiare sono le settimane più leggere.';

  @override
  String anDrillTitle(String muscle, String sets) {
    return '$muscle: $sets a settimana';
  }

  @override
  String get choiceStepperHint => 'Scorri su o giù per cambiare';

  @override
  String get choiceFilter => 'Filtro';

  @override
  String choiceFilterLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Filtro, $count attivi',
      one: 'Filtro, 1 attivo',
      zero: 'Filtro',
    );
    return '$_temp0';
  }

  @override
  String get choiceShowing => 'Mostrati';

  @override
  String get choiceReset => 'Reimposta';

  @override
  String get choicePrevious => 'Precedente';

  @override
  String get choiceNext => 'Successivo';

  @override
  String get choiceRangeLightest => 'Minimo';

  @override
  String get choiceRangeHeaviest => 'Massimo';

  @override
  String get choiceRangeStep => 'Passi da';

  @override
  String get choiceRangeAlsoHas => 'Ha anche';

  @override
  String get choiceRangeAdd => 'Aggiungi un peso';

  @override
  String choiceRangeRemove(String weight) {
    return 'Rimuovi $weight';
  }

  @override
  String get gymWeightsRange => 'Intervallo';

  @override
  String get gymWeightsPickEach => 'Uno per uno';

  @override
  String gymDumbbellPairs(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count coppie',
      one: '1 coppia',
    );
    return '$_temp0';
  }

  @override
  String gymKettlebellCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count kettlebell',
      one: '1 kettlebell',
    );
    return '$_temp0';
  }

  @override
  String get gymKettlebellHowMany => 'Quanti per tipo';

  @override
  String gymWeightTimes(int count) {
    return '×$count';
  }

  @override
  String gymWeightCountOf(String weight) {
    return 'Quanti da $weight';
  }

  @override
  String get puAvailable => 'Aggiornamento disponibile';

  @override
  String puVersions(String from, String to) {
    return 'Versione $from → $to';
  }

  @override
  String puVersionTo(String to) {
    return 'Versione $to';
  }

  @override
  String puTitle(String program) {
    return 'Aggiorna $program';
  }

  @override
  String get puStays =>
      'Gli allenamenti registrati, le tue note e i video che hai impostato restano. Gli esercizi che hai cambiato restano e ricevono le nuove serie.';

  @override
  String get puStaysEdited =>
      'Le tue modifiche a questo piano restano. Restano anche gli allenamenti registrati, le tue note e i video che hai impostato. Gli esercizi che hai cambiato restano e ricevono le nuove serie.';

  @override
  String get puLosesEdits =>
      'La tua copia e la nuova versione non si possono unire. L’aggiornamento sostituisce le tue modifiche al piano. Restano gli allenamenti registrati, le tue note, i video che hai impostato e i cambi degli esercizi ancora presenti nel piano.';

  @override
  String get puOwn => 'Non nella nuova versione';

  @override
  String get puOwnHint => 'Gli esercizi spuntati restano nel tuo piano.';

  @override
  String get puChanges => 'Cosa cambia';

  @override
  String get puChangesHint =>
      'Togli la spunta a un esercizio per lasciarlo com’è.';

  @override
  String get puNoChanges => 'Nessun esercizio, serie o nota è diverso.';

  @override
  String get puUpdate => 'Aggiorna programma';

  @override
  String get puReplace => 'Sostituisci la mia versione';

  @override
  String get puReplaceTitle => 'Sostituire la tua versione?';

  @override
  String puReplaceBody(String program) {
    return 'Le tue modifiche a $program andranno perse. L’operazione non può essere annullata.';
  }

  @override
  String get puKeep => 'Tieni la mia versione';

  @override
  String puUpdated(String program) {
    return 'Aggiornato: $program';
  }

  @override
  String get puNotUpdated =>
      'Nel frattempo il piano è cambiato. Non è stato aggiornato nulla.';

  @override
  String get puEveryWeek => 'Ogni settimana';

  @override
  String puWeeks(int count, String weeks) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Settimane $weeks',
      one: 'Settimana $weeks',
    );
    return '$_temp0';
  }

  @override
  String puFromTo(String what, String from, String to) {
    return '$what $from → $to';
  }

  @override
  String get puWeekCount => 'Settimane';

  @override
  String get puPercent => '% di 1RM';

  @override
  String get puReps => 'Reps';

  @override
  String get puWarmups => 'Riscaldamento';

  @override
  String get puRest => 'Riposo';

  @override
  String get puAdded => 'Aggiunto';

  @override
  String get puRemoved => 'Rimosso';

  @override
  String puReplacedBy(String exercise) {
    return 'Sostituito da $exercise';
  }

  @override
  String get puRestChanged => 'Cambia il riposo';

  @override
  String get puWarmupsChanged => 'Cambiano le serie di riscaldamento';

  @override
  String get puTechniqueChanged => 'Cambia la tecnica dell’ultima serie';

  @override
  String get puSubstitutesChanged => 'Cambiano le alternative';

  @override
  String get puOtherChanged => 'Cambiano ordine, superserie o registrazione';

  @override
  String puNotes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Cambia il testo delle note di $count esercizi.',
      one: 'Cambia il testo della nota di 1 esercizio.',
    );
    return '$_temp0';
  }

  @override
  String puVideos(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Cambiano i video di $count esercizi.',
      one: 'Cambia il video di 1 esercizio.',
    );
    return '$_temp0';
  }

  @override
  String puRenamed(String from, String to) {
    return '$from ora si chiama $to.';
  }

  @override
  String bpWeekPager(String unit, int week, int total) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'Ciclo',
      'other': 'Settimana',
    });
    return '$_temp0 $week di $total';
  }

  @override
  String get chartRange1M => '1M';

  @override
  String get chartRange3M => '3M';

  @override
  String get chartRange6M => '6M';

  @override
  String get chartRange1Y => '1A';

  @override
  String get chartRangeAll => 'Tutto';

  @override
  String get bodyChartRangeTooFew =>
      'Meno di due pesate in questo periodo. Scegline uno più lungo.';

  @override
  String get libFilterShow => 'Mostra';

  @override
  String libFilterOnlyGym(String gym) {
    return 'Solo ciò che c’è qui: $gym';
  }

  @override
  String libFilterGymHides(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Nasconde $count esercizi',
      one: 'Nasconde 1 esercizio',
      zero: 'Qui non nasconde nulla',
    );
    return '$_temp0';
  }

  @override
  String thProgramSpot(String unit, String program, int week, int day) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'Ciclo',
      'other': 'Settimana',
    });
    return '$program · $_temp0 $week · Giorno $day';
  }

  @override
  String thProgramDay(String program, int day) {
    return '$program · Giorno $day';
  }

  @override
  String thWeekDay(String unit, int week, int day) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'Ciclo',
      'other': 'Settimana',
    });
    return '$_temp0 $week · Giorno $day';
  }

  @override
  String get thPlannedEyebrow => 'Previsto oggi';

  @override
  String thAboutMinutes(int minutes) {
    return 'circa $minutes min';
  }

  @override
  String thMoreExercises(int count) {
    return 'e altri $count';
  }

  @override
  String thAlsoToday(String what) {
    return 'Oggi anche: $what';
  }

  @override
  String get thDoSomethingElse => 'Fai qualcos’altro';

  @override
  String get thTrainAnyway => 'Allenati comunque';

  @override
  String get thStart => 'Inizia';

  @override
  String thInsteadOf(String name) {
    return 'Al posto di $name';
  }

  @override
  String get thInsteadOfRest => 'Allenati nel giorno di riposo';

  @override
  String thStaysPlanned(String name) {
    return '$name resta in programma, a meno che tu non lo salti.';
  }

  @override
  String get thOptSmart => 'Allenamento Smart';

  @override
  String get thOptSmartBody => 'Creato per oggi con ciò che è fresco';

  @override
  String get thOptRoutine => 'Una scheda';

  @override
  String get thOptRoutineNone => 'Creane una o parti da un modello';

  @override
  String get thOptOtherDay => 'Un altro giorno di questa settimana';

  @override
  String get thOptCardio => 'Cardio';

  @override
  String get thOptCardioBody => 'Corsa, bici, vogatore e altro';

  @override
  String get thOptEmpty => 'Allenamento vuoto';

  @override
  String get thOptEmptyBody => 'Aggiungi esercizi man mano';

  @override
  String get thOptSkip => 'Salta questo giorno';

  @override
  String thAndMore(String names, int count) {
    return '$names e altri $count';
  }

  @override
  String get thInProgress => 'In corso';

  @override
  String thExercisesOf(int done, int total) {
    return '$done di $total esercizi';
  }

  @override
  String thSetsOf(int done, int total) {
    return '$done di $total serie';
  }

  @override
  String get thNext => 'Prossimo';

  @override
  String thElapsed(int minutes) {
    return '$minutes min';
  }

  @override
  String get thEndWorkout => 'Termina allenamento';

  @override
  String get thEndTitle => 'Terminare questo allenamento?';

  @override
  String get thEndBody =>
      'Ciò che hai registrato viene conservato. Puoi ancora modificarlo dal riepilogo.';

  @override
  String get thEndConfirm => 'Termina allenamento';

  @override
  String get dsDoneToday => 'Fatto oggi';

  @override
  String dsTotal(String facts) {
    return 'Totale: $facts';
  }

  @override
  String dsSessions(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count sessioni',
      one: '1 sessione',
    );
    return '$_temp0';
  }

  @override
  String dsRecords(int count, String names) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count record',
      one: '1 record',
    );
    return '$_temp0: $names';
  }

  @override
  String thUpNext(String when) {
    return 'Prossimo · $when';
  }

  @override
  String get thRestEyebrow => 'Giorno di riposo';

  @override
  String get thRestTitle => 'Recupera e torna più forte';

  @override
  String get thRestBody =>
      'Il recupero fa parte dell’allenamento. Sonno e una camminata aiutano più di una sessione extra.';

  @override
  String get thPartLegs => 'Gambe';

  @override
  String get thPartPush => 'Petto, spalle, tricipiti';

  @override
  String get thPartPull => 'Schiena e bicipiti';

  @override
  String get thReadyFresh => 'in forma';

  @override
  String get thReadyAlmost => 'quasi in forma';

  @override
  String get thReadyToday => 'ok entro oggi';

  @override
  String get thReadyTomorrow => 'ok domani';

  @override
  String thReadyOn(String weekday) {
    return 'ok $weekday';
  }

  @override
  String get thNothingEyebrow => 'Oggi niente in programma';

  @override
  String get thNothingTitle => 'Allenati se ti va';

  @override
  String get thStartSmart => 'Inizia allenamento Smart';

  @override
  String thSmartAbout(String title, int minutes) {
    return '$title · circa $minutes min';
  }

  @override
  String get thRoutinesTitle => 'Oppure una delle tue schede';

  @override
  String thAllRoutines(int count) {
    return 'Tutte ($count)';
  }

  @override
  String get thStartEmpty => 'Inizia un allenamento vuoto';

  @override
  String get thWelcome => 'Ciao';

  @override
  String get thFirstTitle => 'Facciamo il primo allenamento';

  @override
  String get thFirstBody =>
      'Scegli un programma già pronto e Oggi ti mostrerà cosa allenare ogni giorno.';

  @override
  String get thPickProgram => 'Scegli un programma';

  @override
  String thCycleWorkouts(int done, int planned) {
    String _temp0 = intl.Intl.pluralLogic(
      planned,
      locale: localeName,
      other: '$done di $planned allenamenti in questo ciclo',
      one: '$done di 1 allenamento in questo ciclo',
    );
    return '$_temp0';
  }

  @override
  String thLiftingDays(int done, int planned) {
    return '$done di $planned giorni di pesi';
  }

  @override
  String thLiftingDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count giorni di pesi',
      one: '1 giorno di pesi',
    );
    return '$_temp0';
  }

  @override
  String thCardioOf(int done, int target) {
    return '$done di $target min di cardio';
  }

  @override
  String thCardioMinutes(int minutes) {
    return '$minutes min di cardio';
  }

  @override
  String get thLegsRecovering => 'Gambe in recupero';

  @override
  String get thLegsFresh => 'Gambe fresche';

  @override
  String get thUpperRecovering => 'Parte alta in recupero';

  @override
  String get thUpperFresh => 'Parte alta fresca';

  @override
  String thStripDay(String day, String state) {
    return '$day: $state';
  }

  @override
  String get thStripTrained => 'allenamento fatto';

  @override
  String get thStripLifting => 'pesi in programma';

  @override
  String get thStripCardio => 'cardio in programma';

  @override
  String get thStripFree => 'niente in programma';

  @override
  String get cardioYourWeek => 'La tua settimana';

  @override
  String get cardioWeeklyTarget => 'Obiettivo settimanale';

  @override
  String get cardioTargetNone => 'Nessuno';

  @override
  String get cardioNoCardioPlanned => 'Non viene pianificato cardio per te';

  @override
  String get cardioAfterLifting => 'Dopo i pesi';

  @override
  String get cardioAfterLiftingHint =>
      'Un breve blocco facile per chiudere un giorno di pesi';

  @override
  String get cardioStandalone => 'Sessioni separate';

  @override
  String get cardioStandaloneHint => 'Nei giorni senza pesi';

  @override
  String get cardioShapeLength => 'Durata';

  @override
  String get cardioShapeActivity => 'Attività';

  @override
  String cardioSettingsRowSubtitle(int minutes, String shapes) {
    return '$minutes min a settimana · $shapes';
  }

  @override
  String get cardioShapesBoth => 'dopo i pesi + separate';

  @override
  String get cardioShapesAfter => 'dopo i pesi';

  @override
  String get cardioShapesStandalone => 'separate';

  @override
  String get cardioSettingsRowNone => 'Nessun cardio pianificato';

  @override
  String get wpReasonAfterLifting =>
      'Un defaticamento facile dopo i pesi: il corpo è già caldo, quindi niente riscaldamento.';

  @override
  String get cardioWhyAfterLifting =>
      'Un breve blocco facile dopo i pesi di oggi: niente riscaldamento, subito in zona 2.';

  @override
  String wpPlusCardio(int minutes) {
    return '+ $minutes min di cardio';
  }

  @override
  String get daWhyAfterLifting =>
      'Il blocco facile dopo i pesi è ancora da fare.';

  @override
  String get gymWeightBands => 'Elastici di resistenza';

  @override
  String get gymBandsUnlisted => 'Non elencati · qualsiasi colore';

  @override
  String gymBandsSummary(int count, String from, String to) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count elastici',
      one: '1 elastico',
    );
    return '$_temp0 · da $from a $to';
  }

  @override
  String get gymBandsHint =>
      'Prima il più leggero. Trascina per riordinare: quest’ordine è la scala dal più facile al più difficile.';

  @override
  String get gymBandsEmpty =>
      'Nessun elastico elencato. Finché non elenchi i tuoi, le serie usano semplici colori.';

  @override
  String get gymBandsStartPower => 'Power band';

  @override
  String get gymBandsStartMini => 'Mini band';

  @override
  String get gymBandsStartFrom => 'Parti da un set comune';

  @override
  String get gymBandAdd => 'Aggiungi un elastico';

  @override
  String get gymBandsSort => 'Ordina per resistenza';

  @override
  String get gymBandsClear => 'Svuota l’elenco';

  @override
  String gymBandEdit(String band) {
    return 'Modifica $band';
  }

  @override
  String get gymBandColour => 'Colore';

  @override
  String get gymBandName => 'Nome';

  @override
  String get gymBandNameHint => 'Facoltativo, es. Leggero o 41 mm';

  @override
  String gymBandResistance(String unit) {
    return 'Resistenza ($unit)';
  }

  @override
  String get gymBandResistanceHint =>
      'Facoltativa. Gli elastici si vendono con un intervallo; basta anche un solo valore.';

  @override
  String get gymBandFrom => 'Da';

  @override
  String get gymBandTo => 'A';

  @override
  String get gymBandCount => 'Quanti';

  @override
  String get gymBandRemove => 'Rimuovi elastico';

  @override
  String gymBandRange(String from, String to) {
    return '$from–$to';
  }

  @override
  String get choiceGymBands => 'Gli elastici di questa palestra';

  @override
  String get choiceGymBandsAssist => 'Elastici della palestra come aiuto';

  @override
  String get choiceGymBandsResist => 'Elastici della palestra come carico';

  @override
  String get choiceGymBandsHelp =>
      'Ogni serie usa uno degli elastici della palestra in cui ti alleni, dal più leggero al più pesante. Una palestra senza elastici elencati propone semplici colori.';

  @override
  String get bandRoleTitle => 'L’elastico';

  @override
  String get bandRoleAssists => 'Aiuta';

  @override
  String get bandRoleResists => 'È il carico';

  @override
  String get bandRoleAssistsHelp =>
      'Un elastico più leggero è più difficile; senza elastico è il massimo.';

  @override
  String get bandRoleResistsHelp =>
      'Un elastico più pesante è più difficile. Un elastico per serie.';

  @override
  String get bandTarget => 'Elastico obiettivo';

  @override
  String get bandTargetNone => 'Nessuno';

  @override
  String bandTargetSummary(String band) {
    return 'elastico $band';
  }

  @override
  String get choiceUseOwnList => 'Usa invece un tuo elenco';

  @override
  String bandEstimatedLoad(String weight) {
    return '≈ $weight stimato';
  }

  @override
  String get cardioPhaseHaptics => 'Vibra al cambio di fase';

  @override
  String get cardioPhaseHapticsHint =>
      'Una vibrazione forte sul telefono e su Apple Watch quando una sessione cardio passa alla fase successiva.';

  @override
  String get cardioPhaseCues => 'Mostra e segnala i cambi di fase';

  @override
  String get cardioPhaseCuesHint =>
      'Un conto alla rovescia di 3 secondi e un avviso a tutto schermo, con il suono del timer di riposo.';

  @override
  String cardioPhaseOf(int phase, int phases) {
    return 'Fase $phase di $phases';
  }

  @override
  String cardioRoundOf(int round, int rounds) {
    return 'Giro $round di $rounds';
  }

  @override
  String get cardioPhaseLeft => 'rimanenti';

  @override
  String cardioPhaseThen(String phase) {
    return 'Poi $phase';
  }

  @override
  String get cardioPhaseLast => 'Ultima fase';

  @override
  String get cardioPhaseByHand => 'Alla fine tocca Avanti';

  @override
  String get cardioPhaseRestart => 'Ricomincia fase';

  @override
  String get cardioPhaseRestarted => 'Fase ricominciata';

  @override
  String get cardioPhaseTimeline => 'Sessione';

  @override
  String cardioPhaseToGo(String time) {
    return 'mancano $time';
  }

  @override
  String get cardioPhaseNow => 'Ora';

  @override
  String cardioPhaseStartsIn(String phase) {
    return '$phase tra';
  }

  @override
  String cardioPhaseStarted(String phase) {
    return 'Ora: $phase';
  }

  @override
  String get cardioLiveFullScreen => 'Schermo intero';

  @override
  String get cardioLiveFullScreenHint =>
      'Quando termini, tempo, distanza e frequenza cardiaca vengono salvati nella serie successiva.';

  @override
  String get devicesHeartFrom => 'Frequenza cardiaca da';

  @override
  String devicesHeartUsing(String device) {
    return 'In uso $device';
  }

  @override
  String devicesHeartFallback(String primary, String device) {
    return '$primary non trasmette · in uso $device';
  }

  @override
  String get devicesHeartNone => 'Nessuna frequenza cardiaca in arrivo';

  @override
  String get devicesHeartInUse => 'Frequenza cardiaca in uso';

  @override
  String get tabWellness => 'Benessere';

  @override
  String get profileExercisesHint => 'Libreria, i tuoi esercizi, video';

  @override
  String get wlRowOff => 'No';

  @override
  String get wlRowOn => 'Attivo';

  @override
  String wlRowOnWith(String store) {
    return 'Attivo · $store';
  }

  @override
  String get wlPageOn => 'Tutto in un unico posto';

  @override
  String get wlPageOff => 'Disattivato';

  @override
  String get wlMasterOnHint =>
      'Prontezza, sonno e indolenzimento in Oggi, e la sezione Benessere';

  @override
  String get wlMasterOffHint =>
      'Disattivato: nessun riquadro in Oggi e nessuna sezione Benessere';

  @override
  String get wlGroupConnections => 'Connessioni';

  @override
  String get wlGroupToday => 'In Oggi';

  @override
  String get wlGroupTab => 'Nella sezione Benessere';

  @override
  String get wlGroupSleep => 'Sonno';

  @override
  String get wlGroupData => 'Dati';

  @override
  String get wlSyncHint =>
      'Scrive allenamenti e peso corporeo; legge dati su sonno e cuore';

  @override
  String get wlSyncHintOff => 'Continua a scrivere allenamenti e peso corporeo';

  @override
  String get wlAllowAction => 'Consenti';

  @override
  String get wlSoreness => 'Indolenzimento';

  @override
  String get wlSorenessHint => 'Muscoli ancora in recupero';

  @override
  String get wlScores => 'Punteggi di Prontezza e Sonno';

  @override
  String get wlScoresHint => 'Se disattivato, nasconde entrambi, anche in Oggi';

  @override
  String get wlTrainingLoad => 'Carico di allenamento';

  @override
  String get wlTrainingLoadHint =>
      'Il quadrante dello Strain e il riquadro del carico';

  @override
  String get wlShownWithActivity =>
      'Visibile quando hai attività registrate o importate';

  @override
  String get wlMuscleRecovery => 'Recupero muscolare';

  @override
  String get wlBiomarkers => 'Biomarcatori';

  @override
  String get wlBodyWeightOnly => 'Solo peso corporeo, senza orologio';

  @override
  String get wlNeedsWatch => 'Serve un orologio';

  @override
  String get wlSleepGoal => 'Obiettivo di sonno';

  @override
  String get wlSleepGoalBody =>
      'Quanto vuoi dormire in una notte normale. Allenamento e debito di sonno si aggiungono.';

  @override
  String get wlSleepGoalSteps => 'Passi di 15 min · da 6 h a 10 h';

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
  String get wlDone => 'Fine';

  @override
  String get wlReadiness => 'Prontezza';

  @override
  String get wlSleep => 'Sonno';

  @override
  String get wlStrain => 'Strain';

  @override
  String get wlNoData => 'Nessun dato';

  @override
  String get wlNeedsAccess => 'Serve l’accesso';

  @override
  String get wlLearning => 'In apprendimento';

  @override
  String get wlNotScored => 'Non ancora valutato';

  @override
  String wlAsleep(String time) {
    return 'Sonno $time';
  }

  @override
  String wlLearningCount(int nights, int total) {
    return '$nights/$total';
  }

  @override
  String get wlNoSleepLastNight => 'Nessun dato sul sonno della scorsa notte';

  @override
  String get wlNoSleepThatNight => 'Nessun dato sul sonno di quella notte';

  @override
  String wlLearningOf(int nights, int total) {
    return 'Sto imparando i tuoi valori normali: $nights notti su $total';
  }

  @override
  String wlStrainPoints(int points) {
    String _temp0 = intl.Intl.pluralLogic(
      points,
      locale: localeName,
      other: '$points punti di carico',
      one: '$points punto di carico',
    );
    return '$_temp0';
  }

  @override
  String wlStrainSub(int points) {
    String _temp0 = intl.Intl.pluralLogic(
      points,
      locale: localeName,
      other: '$points punti',
      one: '$points punto',
    );
    return '$_temp0';
  }

  @override
  String get wlNothingYet => 'Oggi ancora nulla';

  @override
  String get wlRestDay => 'Un giorno di riposo';

  @override
  String get wlAddTitle => 'Aggiungi Sonno e Prontezza';

  @override
  String get wlAddBody =>
      'Ogni mattina un punteggio di Prontezza e uno di Sonno, e nei giorni bassi la proposta di una sessione più leggera.';

  @override
  String wlConnect(String store) {
    return 'Collega $store';
  }

  @override
  String get wlConnectNote =>
      'Sola lettura. Va nel tuo account solo se lo attivi.';

  @override
  String get wlNewTitle => 'Novità: Sonno e Prontezza';

  @override
  String wlNewBody(String store) {
    return 'I tuoi allenamenti si sincronizzano già con $store. Consenti i dati su sonno e cuore e Sore Today valuta la tua notte e la tua mattina.';
  }

  @override
  String get wlStatusCalibrating => 'Calibrazione';

  @override
  String get wlStatusBelow => 'Sotto il solito';

  @override
  String get wlStatusSteady => 'Stabile';

  @override
  String get wlStatusBuilding => 'In crescita';

  @override
  String get wlStatusPushing => 'Carico alto';

  @override
  String get wlStatusOverreaching => 'Sovraccarico';

  @override
  String get wlLineCalibrating =>
      'Sto imparando la tua settimana abituale: servono 4 settimane e 8 giorni di allenamento.';

  @override
  String get wlLineBelow => 'Meno della tua settimana abituale.';

  @override
  String get wlLineSteady => 'Mantieni il tuo livello.';

  @override
  String get wlLineBuilding =>
      'Un po’ più del solito: è da qui che arrivano i progressi.';

  @override
  String get wlLinePushing =>
      'Una settimana impegnativa; tieni d’occhio sonno e Prontezza.';

  @override
  String get wlLineOverreaching => 'Molto sopra la tua settimana abituale.';

  @override
  String wlLoadWeek(int points, String ratio) {
    String _temp0 = intl.Intl.pluralLogic(
      points,
      locale: localeName,
      other: '$points punti in 7 giorni · ×$ratio la tua settimana abituale',
      one: '$points punto in 7 giorni · ×$ratio la tua settimana abituale',
    );
    return '$_temp0';
  }

  @override
  String wlLoadWeekPlain(int points) {
    String _temp0 = intl.Intl.pluralLogic(
      points,
      locale: localeName,
      other: '$points punti in 7 giorni',
      one: '$points punto in 7 giorni',
    );
    return '$_temp0';
  }

  @override
  String wlUsualMark(int points) {
    return 'abituale $points';
  }

  @override
  String wlLiftingPoints(int points) {
    return 'Pesi $points';
  }

  @override
  String wlCardioPoints(int points) {
    return 'Cardio $points';
  }

  @override
  String wlLastNight(String from, String to) {
    return 'Scorsa notte $from – $to';
  }

  @override
  String get wlHrv => 'HRV';

  @override
  String get wlNightHr => 'Frequenza cardiaca notturna';

  @override
  String get wlBreathing => 'Respiro';

  @override
  String get wlSpo2 => 'SpO₂';

  @override
  String get wlTemperature => 'Temperatura';

  @override
  String get wlTimeAsleep => 'Tempo di sonno';

  @override
  String get wlBodyWeight => 'Peso corporeo';

  @override
  String get wlVo2max => 'VO₂ max';

  @override
  String get wlSteps => 'Passi';

  @override
  String get wlActiveEnergy => 'Energia attiva';

  @override
  String get wlTyped => 'inserito';

  @override
  String get wlStrainLoadTitle => 'Strain e carico';

  @override
  String wlScaleLine(int points, int reads) {
    return 'Il tuo giorno di allenamento abituale vale $points punti, quindi un giorno così risulta $reads.';
  }

  @override
  String get wlScaleDefault =>
      'Finché non ci sono 6 giorni di allenamento in 6 settimane, lo Strain usa una scala di 75: un giorno da 75 punti risulta 63.';

  @override
  String get wlStrainInfo =>
      'Lo Strain è l’allenamento del giorno in punti di carico: 3 per ogni serie allenante, 1,5 per una facile, e ogni minuto di cardio secondo la zona di frequenza cardiaca. È in scala con il tuo giorno di allenamento abituale, quindi per la maggior parte degli atleti un giorno così risulta circa 60.';

  @override
  String get wlLoadInfo =>
      'Il carico di allenamento confronta i punti di carico degli ultimi 7 giorni con la tua settimana abituale, cioè le ultime 6 settimane ÷ 6. Descrive la settimana; non prevede nulla.';

  @override
  String get wlSessions => 'Oggi';

  @override
  String wlHardSets(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count serie allenanti × 3',
      one: '$count serie allenante × 3',
    );
    return '$_temp0';
  }

  @override
  String wlEasySets(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count serie facili × 1,5',
      one: '$count serie facile × 1,5',
    );
    return '$_temp0';
  }

  @override
  String wlZoneMinutes(int minutes, int zone, String weight) {
    return '$minutes min in zona $zone × $weight';
  }

  @override
  String wlCardioMinutes(int minutes, String weight) {
    return '$minutes min × $weight';
  }

  @override
  String get wlLoadPoints => 'Punti di carico';

  @override
  String wlTotalPoints(int points) {
    return '= $points';
  }

  @override
  String get wlNoTraining => 'Nessun allenamento in questo giorno.';

  @override
  String wlLoadAgainst(int points, int usual) {
    String _temp0 = intl.Intl.pluralLogic(
      points,
      locale: localeName,
      other:
          '$points punti negli ultimi 7 giorni rispetto a una settimana abituale di $usual.',
      one:
          '$points punto negli ultimi 7 giorni rispetto a una settimana abituale di $usual.',
    );
    return '$_temp0';
  }

  @override
  String get wlSixWeeks => '6 settimane';

  @override
  String get wlBlocks => 'Blocchi di 7 giorni';

  @override
  String get wlUsualWeek => 'Settimana abituale';

  @override
  String get wlLifting => 'Pesi';

  @override
  String get wlCardio => 'Cardio';

  @override
  String get wlSetsPerMuscle => 'Serie per muscolo';

  @override
  String get wlInProgress => 'in Progressi';

  @override
  String get wlWorkout => 'Allenamento';

  @override
  String get wlSorenessOverline => 'INDOLENZIMENTO';

  @override
  String wlRecovering(String muscles) {
    return 'In recupero: $muscles';
  }

  @override
  String wlFromWorkouts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Dai tuoi ultimi $count allenamenti',
      one: 'Dal tuo ultimo allenamento',
    );
    return '$_temp0';
  }

  @override
  String get wlExportNote =>
      'Il file contiene i tuoi dati sulla salute: sonno, cuore, check-in e Prontezza.';

  @override
  String get wlInfo => 'Che cos’è?';

  @override
  String get ciOverline => 'CHECK-IN';

  @override
  String get ciPastOverline => 'NESSUN CHECK-IN PER QUESTO GIORNO';

  @override
  String get ciThreeQuestions => 'Tre domande';

  @override
  String get ciQuestion => 'Come ti senti stamattina?';

  @override
  String ciPastQuestion(String weekday) {
    return 'Come ti sentivi al mattino? ($weekday)';
  }

  @override
  String get ciBody => 'Quanto senti indolenzimento, riposo e stress.';

  @override
  String get ciBodyNight =>
      'Quanto senti indolenzimento, riposo e stress, e quando hai dormito.';

  @override
  String get ciCheckIn => 'Fai il check-in';

  @override
  String get ciNotToday => 'Non oggi';

  @override
  String get ciAdd => 'Aggiungi check-in';

  @override
  String get ciLeaveEmpty => 'Lascia vuoto';

  @override
  String get ciSheetTitle => 'Check-in del mattino';

  @override
  String get ciTodayTitle => 'Check-in di oggi';

  @override
  String ciAnsweredAt(String time) {
    return 'risposto alle $time';
  }

  @override
  String get ciChangeAnyTime => 'Puoi cambiarlo quando vuoi, oggi.';

  @override
  String get ciLastNight => 'Scorsa notte';

  @override
  String get ciClear => 'Cancella';

  @override
  String get ciBedtime => 'Ora di andare a letto';

  @override
  String get ciWakeTime => 'Ora del risveglio';

  @override
  String get ciSetTime => 'Imposta';

  @override
  String get ciNightHint =>
      'Nessuna notte dall’orologio: aggiungi quando hai dormito o lascia vuoto.';

  @override
  String ciInBed(String time) {
    return '$time a letto';
  }

  @override
  String get ciSleepQuality => 'Qualità del sonno';

  @override
  String get ciQualityLow => '1 scarsa';

  @override
  String get ciQualityHigh => '5 ottima';

  @override
  String get ciSoreness => 'Indolenzimento';

  @override
  String get ciSorenessLow => '1 nessuno';

  @override
  String get ciSorenessHigh => '5 molto forte';

  @override
  String get ciRested => 'Riposo';

  @override
  String get ciRestedQuestion => 'Quanto senti di aver riposato?';

  @override
  String get ciRestedLow => '1 per nulla';

  @override
  String get ciRestedHigh => '5 del tutto';

  @override
  String get ciStress => 'Stress';

  @override
  String get ciStressLow => '1 calma';

  @override
  String get ciStressHigh => '5 molto stress';

  @override
  String get ciHeart => 'Frequenza cardiaca a riposo o HRV';

  @override
  String get ciOptional => 'facoltativo';

  @override
  String get ciRestingHr => 'Frequenza cardiaca a riposo';

  @override
  String get ciBpm => 'bpm';

  @override
  String get ciHrv => 'HRV';

  @override
  String get ciMs => 'ms';

  @override
  String ciRange(int low, int high) {
    return 'da $low a $high';
  }

  @override
  String get ciSave => 'Salva';

  @override
  String get ciConfirmTitle => 'È corretto?';

  @override
  String ciConfirmShort(String from, String to, String length) {
    return 'Da $from a $to sono $length di sonno. Meno di un’ora è raro: controlla l’ora del risveglio.';
  }

  @override
  String ciConfirmLong(String from, String to, String length) {
    return 'Da $from a $to sono $length di sonno. Più di 14 ore è raro: controlla l’ora di andare a letto.';
  }

  @override
  String get ciChange => 'Cambia';

  @override
  String get ciConfirmSave => 'Sì, salva';

  @override
  String get ciAnswersTitle => 'Check-in di stamattina';

  @override
  String get ciPastAnswersTitle => 'Check-in di quella mattina';

  @override
  String ciOfFive(int value) {
    return '$value su 5';
  }

  @override
  String get ciOfFiveSuffix => ' su 5';

  @override
  String ciNightLine(String from, String to, String length) {
    return 'Notte registrata $from – $to, $length a letto';
  }

  @override
  String ciQualityLine(String answer) {
    return 'qualità $answer';
  }

  @override
  String ciTypedHr(int bpm) {
    return 'Frequenza cardiaca a riposo $bpm bpm';
  }

  @override
  String ciTypedHrv(int ms) {
    return 'HRV $ms ms';
  }

  @override
  String ciYouSaid(String answer) {
    return 'Stamattina hai risposto $answer';
  }

  @override
  String get wlDailyCheckIn => 'Check-in giornaliero';

  @override
  String get wlDailyCheckInHint =>
      'Indolenzimento, riposo, stress: tre tocchi ogni mattina';

  @override
  String get wlCheckInShown => 'Check-in';

  @override
  String get wlCheckInShownHint => 'Le risposte di stamattina';

  @override
  String wlSetUpBody(String store) {
    return 'Attivalo passo dopo passo: cosa ottieni, il collegamento a $store, il check-in del mattino.';
  }

  @override
  String get wlSetUp => 'Configura Benessere';

  @override
  String get wlSetUpNote =>
      'I dati raccolti in precedenza restano finché non li elimini.';

  @override
  String wlDaysCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count giorni',
      one: '1 giorno',
    );
    return '$_temp0';
  }

  @override
  String wlCheckInsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count check-in',
      one: '1 check-in',
    );
    return '$_temp0';
  }

  @override
  String wlStoredBoth(String days, String checkIns) {
    return 'Salvati: $days e $checkIns';
  }

  @override
  String wlStoredOne(String what) {
    return 'Salvati: $what';
  }

  @override
  String get wgWhatTitle => 'Allenati in base a quanto hai recuperato';

  @override
  String get wgWhatBody =>
      'Sore Today legge la tua notte e i tuoi allenamenti e ogni mattina ti dice quanto spingere.';

  @override
  String get wgWhatToday => 'Prontezza e indolenzimento in Oggi';

  @override
  String get wgWhatTodayHint => 'Ogni mattina, prima di allenarti';

  @override
  String get wgWhatLighter =>
      'Nei giorni più bassi Oggi propone pesi invariati, una sessione più leggera o un cardio più facile';

  @override
  String get wgWhatLighterHint => 'Scegli tu, e vale solo per quel giorno';

  @override
  String get wgWhatTab => 'La sezione Benessere';

  @override
  String get wgWhatTabHint => 'Sonno, Strain, energia e i tuoi andamenti';

  @override
  String get wgTurnOn => 'Attiva Benessere';

  @override
  String get wgNotNow => 'Non ora';

  @override
  String get wgConnectBody =>
      'L’orologio o l’anello registra già come dormi. Sore Today lo legge per valutare la tua notte e la tua mattina.';

  @override
  String get wgReadSleep => 'Sonno';

  @override
  String get wgReadSleepHint => 'Fasi, tempo di sonno, ora di andare a letto';

  @override
  String get wgReadHeart =>
      'Variabilità della frequenza cardiaca e frequenza notturna';

  @override
  String get wgReadHeartHint => 'Rispetto ai tuoi valori normali';

  @override
  String get wgReadBody => 'Respiro, SpO₂ e temperatura';

  @override
  String get wgReadBodyHint => 'Solo per avvisare, mai per aggiungere punti';

  @override
  String get wgWrites => 'Scrive i tuoi allenamenti e il peso corporeo';

  @override
  String get wgWritesHint => 'Come fa già la sincronizzazione';

  @override
  String wgConnectNote(String store) {
    return 'Sola lettura. Resta su questo telefono, a meno che tu non consenta al tuo account di sincronizzarlo. Ora $store chiederà il permesso.';
  }

  @override
  String get wgCheckInTitle => 'Fai il check-in ogni mattina';

  @override
  String get wgCheckInBody =>
      'Indolenzimento, riposo, stress: tre domande veloci. L’orologio questo non può sentirlo.';

  @override
  String get wgCheckInNote =>
      'Niente orologio? Il check-in chiede anche quando hai dormito.';

  @override
  String get wgTurnOnCheckIn => 'Attiva';

  @override
  String get wgDoneTitle => 'Benessere è attivo';

  @override
  String get wgDoneBody =>
      'Strain e carico di allenamento partono ora dal tuo diario; notti e check-in vengono conservati da oggi.';

  @override
  String get wgConnected => 'Connesso';

  @override
  String get wgNotConnected => 'Non connesso';

  @override
  String get wgMorningCheckIn => 'Check-in del mattino';

  @override
  String get wgSorenessOnToday => 'Indolenzimento in Oggi';

  @override
  String get wgTabAdded => 'Aggiunto alla barra in basso';

  @override
  String get wgWhere => 'Puoi cambiare tutto in Profilo → Benessere.';

  @override
  String get wgNewOverline => 'NOVITÀ';

  @override
  String get wgNewTitle => 'Novità: Benessere';

  @override
  String get wgNewBody =>
      'Qui ogni mattina i muscoli indolenziti, un check-in giornaliero e la sezione Benessere con Strain e carico di allenamento.';

  @override
  String get wgSetItUp => 'Configura';

  @override
  String get wgNewNote => 'Circa un minuto. Più tardi: Profilo → Benessere.';

  @override
  String get slGreat => 'Ottimo';

  @override
  String get slGood => 'Buono';

  @override
  String get slFair => 'Discreto';

  @override
  String get slPoor => 'Scarso';

  @override
  String get slTimeAsleep => 'Tempo di sonno';

  @override
  String get slEfficiency => 'Efficienza';

  @override
  String get slContinuity => 'Continuità';

  @override
  String get slDeepSleep => 'Sonno profondo';

  @override
  String get slRemSleep => 'Sonno REM';

  @override
  String get slDip => 'Calo della frequenza cardiaca';

  @override
  String get slBedtimeConsistency => 'Regolarità dell’orario';

  @override
  String slWeight(String weight) {
    return '× $weight%';
  }

  @override
  String get slDeep => 'Profondo';

  @override
  String get slRem => 'REM';

  @override
  String get slLight => 'Leggero';

  @override
  String get slAwake => 'Veglia';

  @override
  String get slLoggedByYou => 'Registrata da te';

  @override
  String slAsleepNeeded(String needed) {
    return 'di sonno · $needed necessarie';
  }

  @override
  String slInBedNeeded(String needed) {
    return 'a letto · $needed necessarie';
  }

  @override
  String slTonight(String time) {
    return 'Stanotte: $time';
  }

  @override
  String slDebt(String time) {
    return 'Debito $time';
  }

  @override
  String slOfNeeded(String asleep, String needed) {
    return '$asleep su $needed necessarie';
  }

  @override
  String slInBedOfNeeded(String inBed, String needed) {
    return '$inBed a letto su $needed necessarie';
  }

  @override
  String slEfficiencyValue(int percent) {
    return '$percent% del tuo tempo a letto';
  }

  @override
  String slAwakenings(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count risvegli',
      one: '1 risveglio',
      zero: 'Nessun risveglio',
    );
    return '$_temp0';
  }

  @override
  String slOf(String value, String target) {
    return '$value di $target';
  }

  @override
  String slDipValue(int percent, int day, int night) {
    return '$percent%: $day bpm di giorno, $night di notte';
  }

  @override
  String slAsleepAt(String time) {
    return 'Sonno dalle $time';
  }

  @override
  String slInBedAt(String time) {
    return 'A letto alle $time';
  }

  @override
  String slNoUsualBedtime(String at) {
    return '$at. Per un orario abituale servono 3 notti in una settimana';
  }

  @override
  String slAtUsual(String at, String usual) {
    return '$at, il tuo orario abituale ($usual)';
  }

  @override
  String slAfterUsual(String at, int minutes, String usual) {
    return '$at, $minutes min dopo il tuo solito ($usual)';
  }

  @override
  String slBeforeUsual(String at, int minutes, String usual) {
    return '$at, $minutes min prima del tuo solito ($usual)';
  }

  @override
  String get slMissingStages =>
      'Per questa notte non sono state registrate fasi, quindi sonno profondo e REM sono esclusi.';

  @override
  String get slMissingDip =>
      'Senza la frequenza cardiaca del giorno prima, il suo calo è escluso.';

  @override
  String get slMissingBedtime =>
      'La regolarità dell’orario parte quando ci sono 3 delle ultime 7 notti.';

  @override
  String get slMissingRest => 'Le altre parti contano di più.';

  @override
  String get slQuality => 'Qualità';

  @override
  String slYouSaid(int quality) {
    return 'Hai risposto $quality su 5';
  }

  @override
  String get slBedtime => 'Ora di andare a letto';

  @override
  String get slToday => 'Oggi';

  @override
  String slBankShort(String time) {
    return '$time in meno nelle ultime 7 notti';
  }

  @override
  String slBankAhead(String time) {
    return '$time in più nelle ultime 7 notti';
  }

  @override
  String get slBankEven => 'In pari nelle ultime 7 notti';

  @override
  String get slBankCaption =>
      'Minuti rispetto al tuo obiettivo, i più recenti a destra. Le notti recenti contano di più; un debito si recupera in più notti.';

  @override
  String slPlus(String time) {
    return '+ $time';
  }

  @override
  String get slYourGoal => 'Il tuo obiettivo';

  @override
  String get slForTraining => 'Per l’allenamento del giorno';

  @override
  String slPoints(int points) {
    String _temp0 = intl.Intl.pluralLogic(
      points,
      locale: localeName,
      other: '$points punti',
      one: '$points punto',
    );
    return '$_temp0';
  }

  @override
  String get slPayingBack => 'Recupero del debito';

  @override
  String slQuarterOf(String time) {
    return 'un quarto di $time';
  }

  @override
  String get slChangeGoal => 'Cambia obiettivo di sonno';

  @override
  String get slLast14 => 'Ultime 14 notti';

  @override
  String slGoal(String goal) {
    return 'obiettivo $goal';
  }

  @override
  String get slBank => 'Banca del sonno';

  @override
  String get slNeededTonight => 'Sonno necessario stanotte';

  @override
  String get slNeededAfter => 'Sonno necessario la notte dopo';

  @override
  String get slStages => 'Fasi';

  @override
  String get slContributors => 'Fattori';

  @override
  String get slLastNight => 'Scorsa notte';

  @override
  String get slInfo =>
      'Sonno valuta su 100 il tuo sonno principale rispetto a quello che ti serviva: tempo di sonno, efficienza, risvegli, sonno profondo e REM, quanto è scesa la frequenza cardiaca e quanto l’ora di andare a letto era vicina alla tua abituale. Una notte registrata nel check-in si valuta in base a durata, risposta sulla qualità e ora di andare a letto.';

  @override
  String get slAsleep => 'di sonno';

  @override
  String get slInBed => 'a letto';

  @override
  String slQualityOf(int quality) {
    return '$quality su 5';
  }

  @override
  String get slQualityLabel => 'qualità';

  @override
  String get slChangeNight => 'Cambia ora di andare a letto o del risveglio';

  @override
  String get slLoggedNote =>
      'Senza orologio o anello non ci sono fasi, efficienza o calo della frequenza cardiaca. Una notte registrata dall’orologio sostituisce sempre quella registrata da te.';

  @override
  String get slLoggedCaption =>
      'Una notte registrata a mano conta come una misurata per il sonno necessario e la banca del sonno.';

  @override
  String get slNeedsWatchOrCheckIn => 'Serve un orologio o il check-in';

  @override
  String get rdOverline => 'PRONTEZZA';

  @override
  String get rdHigh => 'Alta';

  @override
  String get rdModerate => 'Media';

  @override
  String get rdLow => 'Bassa';

  @override
  String get rdFromWatch => 'Dal tuo orologio';

  @override
  String get rdFromCheckIn => 'Dal tuo check-in';

  @override
  String get rdFromBoth => 'Dal tuo orologio e dal tuo check-in';

  @override
  String get rdLearningNormal => 'Sto imparando i tuoi valori normali';

  @override
  String rdChipHrv(int value) {
    return 'HRV $value';
  }

  @override
  String rdChipNightHr(int value) {
    return 'FC notturna $value';
  }

  @override
  String rdChipSleep(int score) {
    return 'Sonno $score';
  }

  @override
  String get rdAddFeel => 'Aggiungi come ti senti';

  @override
  String get rdAddFeelBody => 'Tre tocchi; la Prontezza ne tiene conto.';

  @override
  String get rdLineBodySignals =>
      'Diversi segnali sono fuori dal tuo intervallo normale. Un giorno facile può aiutare.';

  @override
  String rdLineLowHard(String name) {
    return 'La Prontezza è bassa e $name è una sessione intensa.';
  }

  @override
  String get rdLineLow =>
      'Oggi la Prontezza è bassa. Un giorno facile può fare al caso tuo.';

  @override
  String get rdLineOverreaching =>
      'Una settimana di allenamento molto pesante: molto sopra il tuo solito.';

  @override
  String rdLineSleepDebt(String time) {
    return 'Questa settimana ti mancano $time di sonno.';
  }

  @override
  String get rdLineBouncedBack => 'Di nuovo Alta dopo due giorni più bassi.';

  @override
  String get rdLineModerateHold =>
      'La Prontezza è un po’ bassa. Oggi può convenire mantenere i pesi.';

  @override
  String rdLineModerate(String name) {
    return 'La Prontezza è media. $name come previsto.';
  }

  @override
  String get rdLineModerateCardio =>
      'La Prontezza è media. Il cardio come previsto.';

  @override
  String get rdLineModerateFree => 'La Prontezza è media. Un giorno normale.';

  @override
  String rdLineHigh(String name) {
    return 'La Prontezza è alta. Un buon giorno per $name.';
  }

  @override
  String get rdLineHighFree => 'La Prontezza è alta. Goditi la giornata.';

  @override
  String get rdLighterTitle => 'Più leggero oggi?';

  @override
  String get rdRestTitle => 'Più facile oggi?';

  @override
  String get rdLighterBody =>
      'Una serie in meno per ogni esercizio con tre o più, una ripetizione in riserva in più dove il piano indica il RIR, nessun peso in più e cardio più facile. Solo per oggi.';

  @override
  String get rdRestBody =>
      'Riposa oggi, oppure mantieni la sessione e rendila più leggera. Il tuo piano resta com’è.';

  @override
  String get rdGoLighter => 'Vai più leggero';

  @override
  String get rdMoveIt => 'Sposta';

  @override
  String get rdAsPlanned => 'Allenati come previsto';

  @override
  String get rdRestToday => 'Riposa oggi';

  @override
  String rdChoseLighter(String name) {
    return '$name: oggi più leggero.';
  }

  @override
  String get rdChoseMoved => 'Spostato a domani.';

  @override
  String get rdChoseRestOnly => 'Oggi riposo.';

  @override
  String rdChoseRest(String name) {
    return 'Oggi riposo. $name resta nel tuo piano.';
  }

  @override
  String rdLighterNotice(String name) {
    return '$name: alleggerito per oggi';
  }

  @override
  String rdMovedNotice(String name) {
    return '$name: spostato a domani';
  }

  @override
  String get rdRestNotice => 'Giorno di riposo annotato';

  @override
  String get rdCantMove => 'Questo giorno non si può spostare a domani';

  @override
  String get rdHoldTitle => 'Mantenere i pesi oggi?';

  @override
  String get rdHoldBody =>
      'Stessi pesi dell’ultima volta in ogni alzata. Serie, ripetizioni e cardio come previsto. Solo per oggi.';

  @override
  String get rdKeepWeights => 'Mantieni i pesi';

  @override
  String get rdCardioTitle => 'Cardio più facile oggi?';

  @override
  String rdCardioBody(String name) {
    return '$name a ritmo facile (zona 2) e circa un quarto più breve. Solo per oggi.';
  }

  @override
  String get rdMakeEasier => 'Rendilo più facile';

  @override
  String get rdAsPlannedShort => 'Come previsto';

  @override
  String get rdNoteLearning => 'Sto ancora imparando i tuoi valori normali.';

  @override
  String get rdNoteCheckIn => 'Dal tuo check-in.';

  @override
  String rdHeldNotice(String name) {
    return '$name: pesi mantenuti per oggi';
  }

  @override
  String get rdCardioNotice => 'Cardio reso più facile per oggi';

  @override
  String rdChoseHold(String name) {
    return '$name: stessi pesi dell’ultima volta, solo oggi.';
  }

  @override
  String rdChoseCardio(String name) {
    return '$name: oggi più facile.';
  }

  @override
  String get rdHeldChip => 'Pesi mantenuti';

  @override
  String get rdEasierChip => 'Più facile oggi';

  @override
  String get wlGroupTraining => 'Allenamento';

  @override
  String get rdApplies => 'Applica modifiche';

  @override
  String get rdAppliesAsk => 'Chiedi ogni giorno';

  @override
  String get rdAppliesAuto => 'In automatico';

  @override
  String get rdAppliesAutoHint => 'Quando i tuoi valori normali sono noti';

  @override
  String get rdAppliesSheetBody =>
      'Quando la Prontezza suggerisce pesi invariati o una sessione più leggera.';

  @override
  String get rdAppliesAskBody =>
      'Oggi chiede una volta; scegli tu. Vale solo per quel giorno.';

  @override
  String get rdAppliesAutoBody =>
      'Si applicano quando inizi il primo allenamento del giorno, con Annulla. Solo quando i tuoi valori normali sono noti (21 notti); fino ad allora Oggi chiede.';

  @override
  String rdWorkoutHold(int score) {
    return 'Prontezza $score · oggi stessi pesi dell’ultima volta.';
  }

  @override
  String rdWorkoutLighter(int score) {
    return 'Prontezza $score · oggi più leggero: una serie in meno, nessun peso in più.';
  }

  @override
  String get rdWorkoutHoldPlain => 'Oggi stessi pesi dell’ultima volta.';

  @override
  String get rdWorkoutLighterPlain =>
      'Oggi più leggero: una serie in meno, nessun peso in più.';

  @override
  String rdWorkoutEasier(int score) {
    return 'Prontezza $score · oggi cardio più facile: zona 2, circa un quarto più breve.';
  }

  @override
  String get rdWorkoutEasierPlain =>
      'Oggi cardio più facile: zona 2, circa un quarto più breve.';

  @override
  String rdEasedIntervals(int rounds, String work, String main, int zone) {
    return 'Oggi cardio più facile: al posto degli intervalli $rounds × $work, $main costanti in zona $zone.';
  }

  @override
  String rdEasedShorter(int zone, String after, String before) {
    return 'Oggi cardio più facile: zona $zone, $after invece di $before.';
  }

  @override
  String rdEasedWhy(int score, String change) {
    return 'Prontezza $score · $change';
  }

  @override
  String rdEasedTitle(int zone) {
    return 'Costante · zona $zone';
  }

  @override
  String get rdKeepOriginal => 'Tieni l’originale';

  @override
  String rdAutoHeldNotice(String name, int score) {
    return '$name: Prontezza $score, pesi mantenuti';
  }

  @override
  String rdAutoLighterNotice(String name, int score) {
    return '$name: Prontezza $score, alleggerito';
  }

  @override
  String rdAutoEasierNotice(String name, int score) {
    return '$name: Prontezza $score, reso più facile';
  }

  @override
  String get rdLighterChip => 'Più leggero oggi';

  @override
  String rdSubtitle(String date, String from, String to) {
    return '$date · scorsa notte $from – $to';
  }

  @override
  String get rdWentIntoIt => 'Da cosa dipende';

  @override
  String get rdPartHrv => 'Variabilità della frequenza cardiaca';

  @override
  String get rdPartNightHr => 'Frequenza cardiaca notturna';

  @override
  String get rdPartSleep => 'Sonno';

  @override
  String get rdPartBody => 'Corpo';

  @override
  String rdWeight(int percent) {
    return '× $percent%';
  }

  @override
  String get rdPts => 'pt';

  @override
  String rdAdds(String points) {
    return 'aggiunge $points';
  }

  @override
  String rdHrvValue(int ms, String kind, int low, int high) {
    return '$ms ms $kind · normale $low–$high ms';
  }

  @override
  String rdHrValue(int bpm, int low, int high) {
    return '$bpm bpm · normale $low–$high bpm';
  }

  @override
  String get rdTyped => 'inserito';

  @override
  String rdSleepValue(int score, String band) {
    return 'Punteggio di Sonno $score · $band';
  }

  @override
  String rdBodyValue(int rested, int soreness, int stress) {
    return 'Check-in: riposo $rested, indolenzimento $soreness, stress $stress';
  }

  @override
  String get rdChange => 'Cambia';

  @override
  String get rdLeftOut => 'escluso';

  @override
  String get rdNoHrvShared => 'Il tuo dispositivo non condivide l’HRV';

  @override
  String get rdNoHeart => 'Nessun dato sul cuore per la scorsa notte';

  @override
  String get rdCheckInOff => 'Il check-in giornaliero è disattivato';

  @override
  String get rdNoCheckIn => 'Nessun check-in per questo giorno';

  @override
  String get rdNoSleepScore => 'Nessun punteggio di Sonno per la scorsa notte';

  @override
  String rdTotalPlain(String exact) {
    return '$exact, nessun avviso';
  }

  @override
  String rdTotalMinus(String exact, String off) {
    return '$exact – $off';
  }

  @override
  String rdPenaltyLine(String points, int strain) {
    return '$points in meno per lo Strain di ieri ($strain), conteggiato perché mancano i dati sul cuore.';
  }

  @override
  String get rdWarnings => 'Avvisi';

  @override
  String rdWarningsOff(String points) {
    return '–$points punti';
  }

  @override
  String get rdNoneLastNight => 'Nessuno la scorsa notte';

  @override
  String get rdNoneBody =>
      'Respiro, temperatura e SpO₂ sono rimasti nel tuo intervallo normale. Gli avvisi possono solo togliere punti.';

  @override
  String rdBreathing(String value) {
    return 'Respiro $value /min';
  }

  @override
  String rdTemperatureAbove(String value) {
    return 'Temperatura $value °C sopra la tua media';
  }

  @override
  String rdSpo2(String value) {
    return 'SpO₂ $value%';
  }

  @override
  String rdNormalRange(String low, String high) {
    return 'normale $low–$high';
  }

  @override
  String get rdNoHrvNote =>
      'In base a frequenza cardiaca e sonno. Il tuo dispositivo non condivide l’HRV.';

  @override
  String get rdLast30 => 'Ultimi 30 giorni';

  @override
  String rdAverage(int score) {
    return 'media $score';
  }

  @override
  String get rdLegendHigh => 'Alta 67+';

  @override
  String get rdLegendModerate => 'Media 34–66';

  @override
  String get rdLegendLow => 'Bassa sotto 34';

  @override
  String get rdNoScore =>
      'Nessuna Prontezza per questo giorno. Servono i dati sul cuore con qualche settimana di notti, o il check-in del mattino.';

  @override
  String get rdInfo =>
      'La Prontezza dice quanto il tuo corpo ha recuperato stamattina rispetto ai tuoi valori normali, da 1 a 100: variabilità della frequenza cardiaca, frequenza cardiaca notturna, punteggio di Sonno della scorsa notte e check-in, ciascuno con il suo peso. Respiro, temperatura e SpO₂ fuori dal normale tolgono punti; non è mai un parere medico.';

  @override
  String rdTodaysRange(int low, int high) {
    return 'Range di oggi $low–$high';
  }

  @override
  String rdTodaysRangeUpTo(int high) {
    return 'Range di oggi fino a $high';
  }

  @override
  String rdPlanInRange(int strain) {
    return 'Piano: circa $strain · nel range';
  }

  @override
  String rdPlanAbove(int strain) {
    return 'Piano: circa $strain · sopra il range di oggi';
  }

  @override
  String rdPlanUnder(int strain) {
    return 'Piano: circa $strain · sotto il range';
  }

  @override
  String rdPlanPlain(int strain) {
    return 'Piano di oggi: circa $strain';
  }

  @override
  String get rdLinePushingNotRecovering =>
      'Una settimana impegnativa, e non stai recuperando bene.';

  @override
  String get rdLineOverreachingNotRecovering =>
      'Molto sopra la tua settimana abituale, e non stai recuperando bene.';

  @override
  String get rdOnToday => 'Prontezza';

  @override
  String get rdOnTodayHint => 'O il riquadro del check-in finché non rispondi';

  @override
  String get rdAdjusts => 'La Prontezza adatta l’allenamento';

  @override
  String get rdAdjustsHint =>
      'Nei giorni più bassi propone pesi invariati o una sessione più leggera';

  @override
  String get enEnergy => 'Energia';

  @override
  String get enNeeds => 'Servono una Prontezza e un’ora del risveglio';

  @override
  String get enCheckInAndStress => 'Check-in e stress';

  @override
  String get enCheckInAndStressHint =>
      'Le risposte di stamattina e la linea dello stress';

  @override
  String get enEstimate => 'Stima';

  @override
  String get enNow => 'ora';

  @override
  String get enByTonight => 'entro stasera';

  @override
  String enCaption(int readiness, String bedtime) {
    return 'Parte dalla Prontezza $readiness. Entro stasera: con l’allenamento fatto e quello ancora previsto, alla tua solita ora di andare a letto, $bedtime.';
  }

  @override
  String enCaptionDone(int readiness, String bedtime) {
    return 'Parte dalla Prontezza $readiness. Entro stasera: con l’attività di oggi finora, alla tua solita ora di andare a letto, $bedtime.';
  }

  @override
  String enCaptionNoBedtime(int readiness) {
    return 'Parte dalla Prontezza $readiness. Entro stasera compare quando 3 notti danno un’ora abituale di andare a letto.';
  }

  @override
  String get enInfoIntro =>
      'Una stima di quanto ti resta nel serbatoio in questo momento. Inizia la giornata dalla tua Prontezza e scende per quattro cose:';

  @override
  String get enInfoReadiness => 'Prontezza di stamattina';

  @override
  String get enInfoReadinessSub => 'la partenza';

  @override
  String get enInfoTraining => 'Allenamento finora';

  @override
  String enInfoTrainingSub(int strain) {
    return 'Strain $strain × 0,45';
  }

  @override
  String get enInfoStress => 'Stress';

  @override
  String enInfoStressSub(int answer) {
    return 'risposta $answer: solo da 3 in su toglie punti';
  }

  @override
  String get enInfoStressNone => 'nessun check-in oggi: non si toglie nulla';

  @override
  String get enInfoAwake => 'Ore di veglia';

  @override
  String enInfoAwakeSub(String hours) {
    return '$hours h: 2,5 all’ora dopo le prime 8';
  }

  @override
  String enInfoNow(String time) {
    return 'Ora, $time';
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
    return 'Entro stasera è la stessa somma alla tua solita ora di andare a letto, $bedtime, con lo Strain di ciò che hai allenato e di ciò che è ancora previsto: Strain $strain, quindi $value.';
  }

  @override
  String enInfoTonightDone(String bedtime, int strain, int value) {
    return 'Entro stasera è la stessa somma alla tua solita ora di andare a letto, $bedtime, con lo Strain dell’attività di oggi finora: Strain $strain, quindi $value.';
  }

  @override
  String get enInfoTonightNone =>
      'Entro stasera è la stessa somma alla tua solita ora di andare a letto. Servono almeno 3 notti con quest’ora.';

  @override
  String get enInfoFoot => 'Una stima, non una misurazione.';

  @override
  String get enGotIt => 'Ho capito';

  @override
  String get enInfoLabel => 'Info su Energia';

  @override
  String get stTitle => 'Stress, 14 giorni';

  @override
  String stAverage(String value) {
    return 'media $value · 1 calma, 5 molto stress';
  }

  @override
  String get stToday => 'Oggi';

  @override
  String stChartLabel(int count, String average) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Stress in 14 giorni: $count risposte, media $average',
      one: 'Stress in 14 giorni: 1 risposta, media $average',
    );
    return '$_temp0';
  }

  @override
  String get enNeedsCheckIn => 'Serve il check-in';

  @override
  String get bmRestingHr => 'Frequenza cardiaca a riposo';

  @override
  String get bmHrvTitle => 'Variabilità della frequenza cardiaca';

  @override
  String get bmBreathingTitle => 'Frequenza respiratoria';

  @override
  String get bmTyped => 'inserito';

  @override
  String get bmLogged => 'registrato';

  @override
  String get bmFromCheckIn => 'Inserito nel check-in del mattino';

  @override
  String bmSubHrv(String kind) {
    return '$kind, durante il sonno';
  }

  @override
  String get bmSubResting => 'Frequenza cardiaca a riposo dall’archivio salute';

  @override
  String get bmSubNight => 'Durante il sonno';

  @override
  String get bmSubTemperatureDeviation =>
      'Durante il sonno, rispetto al riferimento del dispositivo';

  @override
  String get bmSubAsleep => 'Il sonno principale di ogni notte';

  @override
  String get bmSubHealthStore => 'Dall’archivio salute';

  @override
  String get bmAboutTitle => 'Su questo numero';

  @override
  String get bmAboutHrv =>
      'L’HRV varia da una notte all’altra con sonno, allenamento, viaggi e stress; l’andamento dice più di una sola notte. Apple Health registra l’SDNN e Android l’RMSSD, quindi confrontala solo con la tua.';

  @override
  String get bmAboutNightHr =>
      'La tua frequenza cardiaca media nel sonno, o quella a riposo quando la notte non ne ha. Qualche battito sopra il tuo normale segue spesso un giorno intenso, una cena tardi o una notte breve.';

  @override
  String get bmAboutBreathing =>
      'Respiri al minuto nel sonno, un numero stabile per la maggior parte delle persone. Una notte ben sopra il tuo normale dice più del numero in sé.';

  @override
  String get bmAboutSpo2 =>
      'Quanto ossigeno trasporta il sangue nel sonno, misurato dal tuo orologio. Varia poco da una notte all’altra, quindi confrontalo con il tuo normale.';

  @override
  String get bmAboutTemperature =>
      'La tua temperatura nel sonno, misurata dall’orologio. Piccoli cambiamenti rispetto al tuo normale dicono più del numero in sé.';

  @override
  String get bmAboutAsleep =>
      'Il tempo di sonno nel sonno principale di ogni notte, dal tuo orologio o dalla notte che hai registrato. Viene segnalato solo sotto il 90% del sonno che ti serviva quella notte.';

  @override
  String get bmAboutVo2max =>
      'Una stima della tua capacità aerobica, fatta dal tuo orologio con camminate, corse e frequenza cardiaca. Si muove lentamente, in settimane di cardio.';

  @override
  String get bmAboutSteps =>
      'I passi di ogni giorno, come li conta l’archivio salute. I giorni variano molto, quindi la media dice più di un solo giorno.';

  @override
  String get bmAboutActiveEnergy =>
      'L’energia bruciata muovendoti, riposo escluso, come la conta l’archivio salute. I giorni variano molto, quindi la media dice più di un solo giorno.';

  @override
  String bmSevenDay(String value) {
    return '7 giorni $value';
  }

  @override
  String bmNeeded(String value) {
    return 'necessario $value';
  }

  @override
  String bmNormal(String range) {
    return 'normale $range';
  }

  @override
  String bmNoNormalYet(int nights) {
    String _temp0 = intl.Intl.pluralLogic(
      nights,
      locale: localeName,
      other: 'Normale non ancora noto · $nights giorni su 7',
      one: 'Normale non ancora noto · 1 giorno su 7',
    );
    return '$_temp0';
  }

  @override
  String bmSpanDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count giorni',
      one: '1 giorno',
    );
    return '$_temp0';
  }

  @override
  String bmSpanMonths(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count mesi',
      one: '1 mese',
    );
    return '$_temp0';
  }

  @override
  String get bmNoValues => 'Nessun valore in questo periodo.';

  @override
  String get bmLatest => 'ultimo';

  @override
  String get bmAverage => 'media';

  @override
  String get bmLowest => 'minimo';

  @override
  String get bmHighest => 'massimo';

  @override
  String get bmDays => 'giorni';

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
          '$count giorni con un valore, media $average, minimo $lowest, massimo $highest',
      one:
          '1 giorno con un valore, media $average, minimo $lowest, massimo $highest',
    );
    return '$_temp0';
  }

  @override
  String get bmLegendWeek =>
      'Una barra a settimana: la media dei suoi giorni, con le settimane contate a ritroso dall’ultimo';

  @override
  String get bmLegendNormal =>
      'Il tuo normale com’era ogni giorno: media ± 1 ds dei 60 giorni precedenti';

  @override
  String get bmLegendNeeded => 'Dal 90% del sonno che ti serviva quella notte';

  @override
  String get bmLegendWorse => 'Fuori dal tuo normale, dal lato peggiore';

  @override
  String bmSevenDayAverage(String value) {
    return 'Media di 7 giorni $value';
  }

  @override
  String get bmInRange => 'Nel tuo intervallo normale';

  @override
  String get bmBelowNormal => 'Sotto il tuo normale';

  @override
  String get bmAboveNormal => 'Sopra il tuo normale';

  @override
  String get bmEnoughSleep => 'Sonno sufficiente';

  @override
  String get bmShortOfSleep => 'Meno del sonno necessario';

  @override
  String get baTitle => 'Età biologica';

  @override
  String get baEstimate => 'Stima';

  @override
  String get baSubtitle =>
      'Una stima dalle tue abitudini di sonno, cuore e allenamento';

  @override
  String get baYears => 'anni';

  @override
  String get baYr => 'anni';

  @override
  String baYourAge(int age) {
    return 'la tua età $age';
  }

  @override
  String baUnderAge(String gap, int age) {
    return '$gap anni in meno della tua età di $age';
  }

  @override
  String baOverAge(String gap, int age) {
    return '$gap anni in più della tua età di $age';
  }

  @override
  String baSameAsAge(int age) {
    return 'uguale alla tua età di $age';
  }

  @override
  String get baCardFoot =>
      'Dalle tue abitudini di sonno, cuore e allenamento degli ultimi 30 giorni.';

  @override
  String baTooLittle(int nights, int needed) {
    String _temp0 = intl.Intl.pluralLogic(
      nights,
      locale: localeName,
      other:
          'Ancora troppo poco per una stima: $nights giorni su $needed con un valore di sonno.',
      one:
          'Ancora troppo poco per una stima: $nights giorno su $needed con un valore di sonno.',
      zero:
          'Ancora troppo poco per una stima: servono $needed giorni con un valore di sonno.',
    );
    return '$_temp0';
  }

  @override
  String get baNeedsBirthYear =>
      'Serve il tuo anno di nascita. Aggiungilo dove si impostano le zone di frequenza cardiaca.';

  @override
  String get baNeedsBirthYearBody =>
      'Serve il tuo anno di nascita. Aggiungilo in Profilo, sotto Corpo.';

  @override
  String get baNeedsBirthYearShort => 'Serve il tuo anno di nascita';

  @override
  String get baAddBirthYear => 'Aggiungi il tuo anno di nascita';

  @override
  String baHabitsRead(String gap) {
    return 'Le tue abitudini valgono $gap.';
  }

  @override
  String baBuiltFrom(String nights, String heart, String checkIns) {
    return 'Dagli ultimi 30 giorni: $nights, $heart, $checkIns; allenamento dagli ultimi 14 giorni.';
  }

  @override
  String baNights(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count notti',
      one: '1 notte',
    );
    return '$_temp0';
  }

  @override
  String baHeartDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count giorni di dati sul cuore',
      one: '1 giorno di dati sul cuore',
    );
    return '$_temp0';
  }

  @override
  String baCheckIns(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count check-in',
      one: '1 check-in',
    );
    return '$_temp0';
  }

  @override
  String get baWhatMoves => 'Cosa la fa variare';

  @override
  String get baWillUse => 'Cosa userà';

  @override
  String get baLeftOut => 'escluso';

  @override
  String get baActivity => 'Attività';

  @override
  String get baStrength => 'Forza';

  @override
  String get baStress => 'Stress';

  @override
  String baSleepInput(String hours) {
    return '$hours h a notte';
  }

  @override
  String baSleepInRange(String hours) {
    return '$hours h a notte, tra 7 e 9';
  }

  @override
  String baHeartInput(String bpm) {
    return '$bpm bpm, media di 30 giorni';
  }

  @override
  String baHrvInput(String ms, String expected, int age) {
    return '$ms ms contro $expected attesi a $age anni';
  }

  @override
  String baActivityInput(String minutes) {
    return '$minutes min di allenamento a settimana';
  }

  @override
  String baStrengthInput(String days) {
    return 'Pesi $days giorni a settimana';
  }

  @override
  String get baStrengthOne => 'Pesi 1 giorno a settimana';

  @override
  String get baStrengthNone => 'Nessun giorno di pesi negli ultimi 14';

  @override
  String baStressInput(String value) {
    return 'Media dei check-in $value';
  }

  @override
  String get baNeedsSleep => 'Servono 7 notti da un orologio o dal check-in';

  @override
  String get baNeedsHeart =>
      'Serve un orologio, o una frequenza cardiaca a riposo inserita nel check-in';

  @override
  String get baNeedsHrv => 'Serve un orologio, o l’HRV inserita nel check-in';

  @override
  String get baNeedsStress => 'Serve il check-in';

  @override
  String get baNotEnough => 'Ancora troppo poco per una stima';

  @override
  String baNotEnoughBody(int needed, int have) {
    String _temp0 = intl.Intl.pluralLogic(
      have,
      locale: localeName,
      other:
          'Servono almeno $needed giorni con un valore di sonno. Finora ne hai $have.',
      one:
          'Servono almeno $needed giorni con un valore di sonno. Finora ne hai $have.',
      zero:
          'Servono almeno $needed giorni con un valore di sonno. Non ne hai nessuno: collega un archivio salute o registra la notte nel check-in del mattino.',
    );
    return '$_temp0';
  }

  @override
  String get baCheckInEachMorning => 'Fai il check-in ogni mattina';

  @override
  String get baNotMedical =>
      'Non è un numero medico. Mostra come cambiano le tue abitudini; non dice nulla sulla tua salute.';

  @override
  String get baInfo =>
      'La tua età anagrafica più qualche anno per ogni abitudine: sonno, frequenza cardiaca a riposo, HRV per la tua età, minuti di allenamento, giorni di pesi e stress del check-in, entro 12 anni in più o in meno. È una stima dalle tue abitudini delle ultime settimane, non una misurazione.';

  @override
  String get accountWhatSyncs => 'Cosa viene sincronizzato';

  @override
  String get accountWhatSyncsBody =>
      'Quando hai effettuato l’accesso: allenamenti con la frequenza cardiaca del cardio, schede, programmi, piani, esercizi, palestre, note, impostazioni, anno di nascita, peso corporeo e misure.';

  @override
  String accountWhatSyncsHealth(String covers) {
    return 'Solo se li attivi: i dati sulla salute. $covers.';
  }

  @override
  String get accountHealthSync => 'Sincronizza dati sulla salute';

  @override
  String get accountHealthSyncCovers =>
      'Sonno, frequenza cardiaca, HRV, respiro, ossigeno nel sangue, temperatura, passi, energia attiva, VO2 max, punteggi e check-in';

  @override
  String get accountHealthAskTitle =>
      'Sincronizzare anche i dati sulla salute?';

  @override
  String accountHealthAskBody(String store) {
    return 'Così gli altri tuoi dispositivi e il web possono mostrarli. Comprende sonno, frequenza cardiaca, HRV, respiro, ossigeno nel sangue, temperatura, passi, energia attiva e VO2 max da $store, i tuoi punteggi e i check-in del mattino, e viene conservato nel tuo account. Puoi cambiare scelta quando vuoi in Profilo.';
  }

  @override
  String get accountHealthAskNo => 'Tienili su questo telefono';

  @override
  String get accountHealthOffTitle =>
      'I dati sulla salute non vengono più sincronizzati';

  @override
  String get accountHealthOffBody =>
      'Ciò che è già nel tuo account resta lì. Per eliminarlo vai in Profilo, Benessere e tocca Elimina dati Benessere. Così viene eliminato anche da questo telefono.';

  @override
  String get accountHealthOffOpen => 'Vai a Benessere';

  @override
  String get fcRow => 'Focus dell’app';

  @override
  String get fcWorkouts => 'Allenamenti';

  @override
  String get fcWorkoutsAndWellness => 'Allenamenti + Benessere';

  @override
  String get fcWellness => 'Benessere';

  @override
  String get fcSheetBody =>
      'Cambia ciò che l’app mostra. I tuoi dati restano come sono.';

  @override
  String get fcCurrent => 'Attuale';

  @override
  String get fcWorkoutsHint =>
      'Pianifica e registra i tuoi allenamenti: programmi, schede, progressi.';

  @override
  String get fcWorkoutsPrograms => 'Programmi con settimane e obiettivi RIR';

  @override
  String get fcWorkoutsSmart => 'Allenamenti Smart per la tua palestra';

  @override
  String get fcWorkoutsProgress => 'Progressi e record';

  @override
  String get fcAlsoWellness => 'Segui anche sonno e recupero';

  @override
  String get fcAlsoWellnessHint =>
      'Prontezza, sonno ed energia dall’orologio o da un check-in del mattino. Aggiunge una sezione Benessere.';

  @override
  String get fcKeepWellness => 'Mantieni la sezione Benessere';

  @override
  String get fcKeepWellnessHint =>
      'Prontezza, sonno e andamenti restano come sono ora.';

  @override
  String get fcWellnessHint =>
      'Sonno, prontezza ed energia ogni giorno, senza registrare allenamenti.';

  @override
  String get fcWellnessSleep => 'Sonno e ora di andare a letto';

  @override
  String get fcWellnessReadiness => 'Prontezza da HRV e frequenza cardiaca';

  @override
  String get fcWellnessCheckIn => 'Un check-in del mattino in 3 tocchi';

  @override
  String get fcSwitch => 'Passa';

  @override
  String get fcConfirmTitle => 'Passare a Benessere?';

  @override
  String get fcConfirmBody =>
      'Le sezioni Allenamenti e Progressi verranno nascoste. Allenamenti, schede, programmi e cronologia restano salvati e continuano a sincronizzarsi. Torna indietro quando vuoi e ritrovi tutto dove l’hai lasciato.';

  @override
  String get fcConfirmNothingDeleted => 'Non viene eliminato nulla.';

  @override
  String get fcBusyTitle => 'C’è un allenamento in corso';

  @override
  String get fcBusyBody =>
      'Prima termina o scarta l’allenamento in corso: si trova nelle sezioni che verrebbero nascoste.';

  @override
  String get fcBusyOpen => 'Apri allenamento';

  @override
  String get fcBusyClose => 'Chiudi';

  @override
  String get fcWellnessIsFocus => 'Benessere è il focus di questa app';

  @override
  String get fcWellnessIsFocusHint =>
      'Sempre attivo finché il focus dell’app è Benessere';

  @override
  String get fcChange => 'Cambia';

  @override
  String get fcBodyGroup => 'Corpo';

  @override
  String get fcBodyWeight => 'Peso corporeo e misure';

  @override
  String get fcBodyWeightNone => 'Ancora nessuna pesata';

  @override
  String get obWelcomeName => 'Sore Today';

  @override
  String get obWelcomeLine =>
      'Allenati, riposa e recupera in base ai tuoi numeri.';

  @override
  String get obGetStarted => 'Inizia';

  @override
  String get obFocusTitle => 'Cosa vuoi da Sore Today?';

  @override
  String get obFocusNote => 'Puoi cambiarlo quando vuoi in Profilo.';

  @override
  String get obConnectWellnessBody =>
      'Sore Today legge sonno, frequenza cardiaca, HRV e attività. Non viene scritto nulla.';

  @override
  String get obReadSleep => 'Sonno';

  @override
  String get obReadSleepHint => 'Fasi, ora di andare a letto e del risveglio';

  @override
  String get obReadHeart => 'Frequenza cardiaca e HRV';

  @override
  String get obReadHeartHint => 'Prontezza rispetto ai tuoi valori normali';

  @override
  String get obReadActivity => 'Passi e allenamenti';

  @override
  String get obReadActivityHint => 'Attività in Oggi, Strain';

  @override
  String get obReadBody => 'Respiro, ossigeno, temperatura';

  @override
  String get obReadBodyHint => 'Avvisi precoci, se il tuo orologio li registra';

  @override
  String get obConnectNote =>
      'Gli ultimi 90 giorni vengono letti una volta, così i tuoi numeri partono già con uno storico.';

  @override
  String get obCheckInWellnessBody =>
      'Tre domande veloci. Senza orologio aggiungi anche l’ora di andare a letto: è dal check-in che Sore Today conosce la tua notte.';

  @override
  String get obSleepGoalTitle => 'Il tuo obiettivo di sonno';

  @override
  String get obSleepGoalBody =>
      'Stabilisce quanto sonno ti serve e a che ora andare a letto ogni sera.';

  @override
  String get obSleepGoalSteps => 'Da 6 a 10 ore, a passi di 15 minuti';

  @override
  String get obSleepGoalNote =>
      'I giorni intensi aggiungono un po’ a quanto ti serve, quindi alcune notti chiedono più dell’obiettivo.';

  @override
  String get obSleepGoalLess => 'Meno sonno';

  @override
  String get obSleepGoalMore => 'Più sonno';

  @override
  String get obReadyTitle => 'Tutto pronto';

  @override
  String get obReadyBody => 'Ecco cosa si riempie, e quando.';

  @override
  String get obReadyReading => 'Lettura di 90 giorni di dati su sonno e cuore';

  @override
  String get obReadyReadingHint => 'Intanto puoi andare avanti';

  @override
  String get obReadyRead => 'Letti 90 giorni di dati su sonno e cuore';

  @override
  String get obReadyReadHint => 'Il tuo storico c’è';

  @override
  String get obReadyHealth => 'Dati su sonno e cuore';

  @override
  String get obReadyCheckIn => 'Primo check-in domani mattina';

  @override
  String get obReadyCheckInHint => 'O adesso, per registrare la scorsa notte';

  @override
  String get obReadyNormal =>
      'Per i tuoi valori normali serve circa una settimana';

  @override
  String get obReadyNormalHint =>
      'La Prontezza confronta i tuoi valori con i tuoi soliti, da 7 notti in poi';

  @override
  String get obOpenToday => 'Apri Oggi';

  @override
  String get wlSyncHintWellness =>
      'Legge dati su sonno, cuore e attività; chiede prima di scrivere qualcosa';

  @override
  String get wtFirstTitle => 'La tua prima mattina è domani';

  @override
  String get wtFirstBodyWatch =>
      'Stanotte indossa l’orologio. Ecco cosa si riempie, e quando.';

  @override
  String get wtCheckInNow => 'Fai il check-in ora';

  @override
  String get wtNoNightTitle => 'La scorsa notte non è ancora arrivata';

  @override
  String wtNoNightBodyWatch(String store) {
    return 'Arriva quando l’orologio si sincronizza con $store.';
  }

  @override
  String get wtNoNightBodyCheckIn =>
      'Fai il check-in per registrare la scorsa notte e avere il numero di oggi.';

  @override
  String get wtSetupEyebrow => 'Per iniziare';

  @override
  String get wtSetupTitle => 'Scegli come Sore Today conosce la tua giornata';

  @override
  String get wtSetupBody =>
      'Ne basta uno. Insieme danno il quadro più completo.';

  @override
  String wtSetupConnect(String store) {
    return 'Collega $store';
  }

  @override
  String get wtSetupConnectHint =>
      'Sonno, frequenza cardiaca, HRV e passi da orologio o telefono';

  @override
  String get wtSetupCheckIn => 'Attiva il check-in del mattino';

  @override
  String get wtSetupCheckInHint =>
      'Tre tocchi al giorno, senza orologio anche l’ora di andare a letto';

  @override
  String get wtFeelTitle => 'Come ti senti stamattina?';

  @override
  String get wtFeelBody => 'Tre tocchi. Il numero si aggiorna.';

  @override
  String get wtFactSleep => 'Sonno';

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
  String get wtFactNightHr => 'FC notturna';

  @override
  String wtFactNightHrValue(int value) {
    return '$value bpm';
  }

  @override
  String get wtFactRested => 'Riposo';

  @override
  String get wtFactStress => 'Stress';

  @override
  String get wtLineBodySignals =>
      'Il tuo corpo dà segnali di affaticamento. Oggi vai piano e vai a letto presto.';

  @override
  String get wtLineLow =>
      'Prontezza bassa. Una giornata leggera e una notte anticipata aiutano di più.';

  @override
  String get wtLineOverreaching =>
      'Hai alle spalle una settimana impegnativa. Oggi la priorità è il recupero.';

  @override
  String wtLineSleepDebt(String time) {
    return 'Ti manca sonno. Punta ad andare a letto entro le $time.';
  }

  @override
  String get wtLineSleepDebtNoTime =>
      'Ti manca sonno. Andare a letto presto aiuta di più.';

  @override
  String get wtLineBouncedBack =>
      'Di nuovo alta. Un buon giorno per uno sforzo maggiore.';

  @override
  String get wtTonight => 'Stasera';

  @override
  String wtInBedBy(String time) {
    return 'A letto entro le $time';
  }

  @override
  String wtNeedTonight(String time) {
    return '$time di sonno';
  }

  @override
  String wtTonightFor(String time) {
    return 'per $time di sonno';
  }

  @override
  String wtTonightDebt(String time) {
    return 'debito $time';
  }

  @override
  String get wtTonightNoDebt => 'nessun debito di sonno';

  @override
  String get wtActivity => 'Attività di oggi';

  @override
  String get wtSteps => 'Passi';

  @override
  String get wtActiveEnergy => 'Energia attiva';

  @override
  String get wtKcal => 'kcal';

  @override
  String wtStrainSoFar(int value) {
    return 'Strain $value';
  }

  @override
  String get wtLogActivity => 'Registra un’attività';

  @override
  String get wtBody => 'Corpo';

  @override
  String get wtSoreness => 'Indolenzimento';

  @override
  String get wtYourCheckIn => 'il tuo check-in';

  @override
  String get wtBodyWeight => 'Peso corporeo';

  @override
  String get wtNoWeight => 'Ancora nessuna pesata';

  @override
  String get wtWeek => 'Questa settimana';

  @override
  String get wtWeekKey => 'Punto: Prontezza · numero: ore di sonno';

  @override
  String get wtConnectTitle => 'Dati misurati su sonno e cuore';

  @override
  String wtConnectBody(String store) {
    return 'Collega $store per aggiungere fasi del sonno, HRV e passi da orologio o telefono.';
  }

  @override
  String get wtConnect => 'Collega';

  @override
  String get wtNotNow => 'Non ora';

  @override
  String get wtOpenTitle => 'Un allenamento è ancora aperto';

  @override
  String wtOpenBody(String name) {
    return '$name è in corso. Terminalo per salvarlo nella cronologia; con il focus Benessere gli allenamenti restano nascosti.';
  }

  @override
  String get wtTrackLive => 'Seguilo in diretta con il focus Allenamenti';

  @override
  String get wtTonightSetting => 'Stasera';

  @override
  String get wtTonightSettingHint =>
      'L’ora di andare a letto e il debito di sonno per stanotte';

  @override
  String get wtActivitySetting => 'Attività di oggi';

  @override
  String get wtActivitySettingHint =>
      'Passi, energia attiva e sessioni di oggi';

  @override
  String get wtrOverline => 'Andamenti e cronologia';

  @override
  String wtrAverageDays(int days) {
    return 'Media di $days giorni';
  }

  @override
  String wtrAverageMonths(int months) {
    return 'Media di $months mesi';
  }

  @override
  String wtrNormal(int low, int high) {
    return 'normale $low–$high';
  }

  @override
  String get wtrNoneInRange => 'Nessun giorno in questo periodo';

  @override
  String get wtrOneDay => 'La linea parte dal secondo giorno';

  @override
  String get wtrSleepScore => 'Punteggio di Sonno';

  @override
  String wtrActiveDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count giorni attivi',
      one: '1 giorno attivo',
      zero: 'Nessun allenamento',
    );
    return '$_temp0';
  }

  @override
  String get wtrSleepTiming => 'Orari del sonno';

  @override
  String get wtrSleepTimingDetail => 'dall’ora di andare a letto al risveglio';

  @override
  String wtrAsleepAgainst(String asleep, String needed) {
    return '$asleep di sonno · $needed necessarie';
  }

  @override
  String get wtrNoNights => 'Nessuna notte in questo periodo';

  @override
  String wtrBedtimeSpread(int minutes) {
    return 'A letto ±$minutes min';
  }

  @override
  String wtrWakeSpread(int minutes) {
    return 'Risveglio ±$minutes min';
  }

  @override
  String wtrBankShort(String time) {
    return 'Banca: $time in meno';
  }

  @override
  String wtrBankAhead(String time) {
    return 'Banca: $time in più';
  }

  @override
  String get wtrBankEven => 'Banca in pari';

  @override
  String get wtrCheckIn => 'Check-in';

  @override
  String get wtrCheckInDetail => '1 = basso · 5 = alto';

  @override
  String get wtrBodyNote => 'Peso, misure, foto';

  @override
  String get wtrLatest => 'ultimo';

  @override
  String get wtrDays => 'Giorni';

  @override
  String wtrDayScores(String readiness, String sleep) {
    return 'P $readiness · S $sleep';
  }

  @override
  String wtrDayScoresSpoken(String readiness, String sleep) {
    return 'Prontezza $readiness, Sonno $sleep';
  }

  @override
  String get wtrCheckedIn => 'Check-in fatto';

  @override
  String get wtrNoCheckIn => 'Nessun check-in';

  @override
  String wtrShowAll(int count) {
    return 'Mostra tutti ($count)';
  }

  @override
  String get wtrDaySubtitle => 'Un giorno della cronologia';

  @override
  String get wtrActivity => 'Attività';

  @override
  String wtrSteps(String steps) {
    return '$steps passi';
  }

  @override
  String wtrKcal(String kcal) {
    return '$kcal kcal';
  }

  @override
  String coachManagesPlan(String coach) {
    return '$coach gestisce il tuo piano';
  }

  @override
  String get coachManagesPlanBody =>
      'Il tuo coach modifica i tuoi programmi, le schede e le sessioni previste. Tu registri gli allenamenti e segui il programma come sempre.';

  @override
  String get coachPlanReadOnly => 'Solo il tuo coach può modificarlo';

  @override
  String coachChangeNotKept(String coach) {
    return 'Modifica non mantenuta: $coach gestisce il tuo piano';
  }

  @override
  String get coachChangeNotKeptNoName =>
      'Modifica non mantenuta: il tuo coach gestisce il tuo piano';

  @override
  String get obServerTitle => 'Dove stanno i tuoi dati';

  @override
  String get obServerHint =>
      'Puoi cambiarlo più tardi in Impostazioni, Account.';

  @override
  String get serverDeviceOnly => 'Solo questo dispositivo';

  @override
  String get serverDeviceOnlyHint =>
      'Nessun account. I tuoi allenamenti restano su questo telefono; un file di backup li tiene al sicuro.';

  @override
  String get serverDefault => 'Server Sore Today';

  @override
  String get serverDefaultHint =>
      'Sincronizzazione tra dispositivi, il portale web, MCP e l’API. Poi effettui l’accesso.';

  @override
  String get serverOther => 'Un altro server';

  @override
  String get serverOtherHint =>
      'Un server Sore Today gestito da qualcun altro. Ne inserisci l’indirizzo.';

  @override
  String serverOtherCurrent(String name, String host) {
    return '$name · $host';
  }

  @override
  String get serverAddressTitle => 'Indirizzo del server';

  @override
  String get serverAddressBody =>
      'L’indirizzo dell’API del server, come te l’ha dato chi lo gestisce.';

  @override
  String get serverAddressHint => 'soretoday.example.com';

  @override
  String get serverAddressCheck => 'Verifica server';

  @override
  String serverConfirmTitle(String name) {
    return 'Connettersi a $name?';
  }

  @override
  String serverConfirmBody(String host) {
    return '$host conserverà il tuo account e gli allenamenti che sincronizzi. Poi effettui l’accesso lì.';
  }

  @override
  String get serverConfirm => 'Connetti';

  @override
  String get serverBack => 'Indietro';

  @override
  String get serverProblemEmpty => 'Inserisci l’indirizzo del server.';

  @override
  String get serverProblemInvalid => 'Questo non è l’indirizzo di un server.';

  @override
  String get serverProblemInsecure =>
      'Questo server non usa https. Si possono aggiungere solo server sicuri.';

  @override
  String get serverProblemUnreachable =>
      'A questo indirizzo non ha risposto alcun server Sore Today.';

  @override
  String get serverProblemTooNew =>
      'Questo server richiede una versione più recente dell’app. Aggiorna Sore Today e riprova.';

  @override
  String get serverProblemTooOld =>
      'Questo server usa una versione di Sore Today che questa app non supporta più.';

  @override
  String get serverProblemNoSignIn =>
      'Questo server non consente all’app di accedere.';

  @override
  String serverSwitchTitle(String name) {
    return 'Lasciare $name?';
  }

  @override
  String serverSwitchBody(String name) {
    return 'Esci da $name. I tuoi allenamenti restano su questo telefono e passano al nuovo server quando effettui l’accesso lì.';
  }

  @override
  String serverSwitchToDeviceBody(String name) {
    return 'Esci da $name. I tuoi allenamenti restano su questo telefono e non viene più sincronizzato nulla. Ciò che $name ha già resta lì.';
  }

  @override
  String get serverSwitch => 'Passa';

  @override
  String serverSignInTitle(String name) {
    return 'Accedi a $name';
  }

  @override
  String get serverSignInBody =>
      'Gli allenamenti su questo telefono vengono caricati quando hai effettuato l’accesso.';

  @override
  String get serverSignInLater => 'Non ora';

  @override
  String get accountServerTitle => 'Dove stanno i tuoi dati';

  @override
  String get serverPageIntro =>
      'Un posto alla volta. Se cambi, esci dal vecchio server; i tuoi allenamenti restano su questo telefono.';

  @override
  String get accountSyncNotAllowed =>
      'Questo account non si sincronizza con questo server. I tuoi allenamenti restano su questo telefono.';

  @override
  String accountNotAllowedOpen(String name) {
    return 'Apri la pagina account di $name';
  }

  @override
  String get shareLinkProgram => 'Link al programma';

  @override
  String get shareLinkRoutines => 'Link alle schede';

  @override
  String get shareMyLinks => 'I miei link';

  @override
  String get sharePasteLink => 'Apri un link';

  @override
  String linkSheetTitle(String name) {
    return 'Link a “$name”';
  }

  @override
  String get linkMaking => 'Creazione del link…';

  @override
  String get linkCopy => 'Copia';

  @override
  String get linkCopied => 'Link copiato';

  @override
  String get linkShare => 'Condividi link';

  @override
  String get linkListed => 'Mostra nella libreria pubblica';

  @override
  String get linkListedOn => 'Chiunque può trovarlo nella libreria.';

  @override
  String get linkListedOff => 'Può aprirlo solo chi ha il link.';

  @override
  String linkSnapshot(String date) {
    return 'Mostra il piano com’era il $date';
  }

  @override
  String get linkRefresh => 'Aggiorna';

  @override
  String get linkRefreshed => 'Il link mostra il piano com’è ora';

  @override
  String get linkRevoke => 'Revoca link';

  @override
  String linkRevokeTitle(String name) {
    return 'Revocare il link a “$name”?';
  }

  @override
  String get linkRevokeBody =>
      'La pagina smette di funzionare per tutti quelli che hanno il link. I piani già aggiunti restano dove sono.';

  @override
  String get linkRevoked => 'Link revocato';

  @override
  String get linkNeedsAccount =>
      'I link stanno su un server. Accedi a un account per crearne uno, oppure condividi il piano come file.';

  @override
  String get linkNotAllowed =>
      'Questo account non può pubblicare su questo server. Puoi comunque condividere il piano come file.';

  @override
  String get linkShareFile => 'Condividi come file';

  @override
  String get linkFailed =>
      'Impossibile creare il link. Controlla la connessione e riprova.';

  @override
  String get linkNotOnServer =>
      'Questo piano non è ancora sul server. Aspetta che si sincronizzi e riprova.';

  @override
  String get linkQrLabel => 'Codice QR del link';

  @override
  String get myLinksIntro =>
      'Link pubblici ai tuoi piani. Chi ha un link può aprirne la pagina e aggiungere il piano.';

  @override
  String get myLinksEmpty => 'Ancora nessun link';

  @override
  String get myLinksListed => 'Nella libreria';

  @override
  String get myLinksLinkOnly => 'Solo link';

  @override
  String get myLinksFailed => 'Impossibile caricare i tuoi link.';

  @override
  String get pasteLinkTitle => 'Apri un piano condiviso';

  @override
  String get pasteLinkBody =>
      'Incolla il link che ti hanno inviato. Funziona per un piano su qualsiasi server Sore Today.';

  @override
  String get pasteLinkHint => 'https://…/p/…';

  @override
  String get pasteLinkPaste => 'Incolla';

  @override
  String get pasteLinkOpen => 'Apri';

  @override
  String get pasteLinkInvalid => 'Questo non è il link di un piano condiviso.';

  @override
  String get sharedPlanTitle => 'Piano condiviso';

  @override
  String sharedPlanBy(String author) {
    return 'Di $author';
  }

  @override
  String sharedPlanWeeks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count settimane',
      one: '1 settimana',
    );
    return '$_temp0';
  }

  @override
  String get sharedPlanAdd => 'Aggiungi ai miei piani';

  @override
  String get sharedPlanAddBody =>
      'Viene aggiunta una copia accanto ai tuoi piani. Una scheda o un programma già aggiunto da questo link viene aggiornato.';

  @override
  String get sharedPlanManaged =>
      'Il tuo coach gestisce il tuo piano, quindi i piani li aggiunge il coach. Mandagli questo link.';

  @override
  String get sharedPlanGone =>
      'Questo link non funziona più. Chi l’ha creato l’ha rimosso, oppure l’indirizzo è sbagliato.';

  @override
  String get sharedPlanUnreachable =>
      'Impossibile caricare il piano. Controlla la connessione e riprova.';

  @override
  String get sharedPlanUnsupported =>
      'Questo piano richiede una versione più recente dell’app.';

  @override
  String get sharedPlanRetry => 'Riprova';

  @override
  String get sharedPlanReport => 'Segnala questo piano';

  @override
  String sharedPlanReportByHand(String address) {
    return 'Qui non c’è un’app di posta. Scrivi a $address';
  }

  @override
  String get myLinksProgram => 'Programma';

  @override
  String get myLinksRoutines => 'Schede';

  @override
  String get linkWhoSees => 'Chi può aprirlo';

  @override
  String dayNoteFrom(String coach) {
    return 'Nota di $coach';
  }

  @override
  String get dayNoteFromCoach => 'Nota del tuo coach';

  @override
  String get dayNoteMarkRead => 'Segna come letta';

  @override
  String get dayNoteRead => 'Letta';

  @override
  String get coachModeTitle => 'Sono un coach';

  @override
  String get coachModeHint =>
      'Mostra qui i tuoi clienti, con i loro piani, le notifiche e i link d’invito';

  @override
  String coachModeOnWithClients(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Attivo finché segui $count clienti',
      one: 'Attivo finché segui 1 cliente',
    );
    return '$_temp0';
  }

  @override
  String get coachPageTitle => 'Il tuo coach';

  @override
  String get coachPageRow => 'Coach';

  @override
  String coachSince(String date) {
    return 'Il tuo coach dal $date';
  }

  @override
  String get coachTodayNote => 'Oggi';

  @override
  String get coachNoNoteToday => 'Nessuna nota per oggi.';

  @override
  String get coachEnd => 'Termina il coaching';

  @override
  String coachEndTitle(String coach) {
    return 'Terminare il coaching con $coach?';
  }

  @override
  String get coachEndBody =>
      'Il tuo coach perde l’accesso ai tuoi allenamenti e viene avvisato. Il tuo piano e i tuoi allenamenti restano come sono.';

  @override
  String get coachEnded => 'Coaching terminato';

  @override
  String get coachEndFailed =>
      'Impossibile terminare il coaching. Controlla la connessione e riprova.';

  @override
  String get inviteTitle => 'Invito al coaching';

  @override
  String inviteFrom(String coach) {
    return '$coach vuole farti da coach';
  }

  @override
  String get inviteBody =>
      'Il tuo coach pianifica i tuoi allenamenti e vede i tuoi allenamenti e il tuo peso corporeo. Sonno, prontezza, check-in e misure corporee restano privati.';

  @override
  String get inviteAccept => 'Accetta';

  @override
  String inviteAccepted(String coach) {
    return 'Ora il tuo coach è $coach';
  }

  @override
  String get inviteInvalid =>
      'Questo invito non è più valido. Chiedi al tuo coach un nuovo link.';

  @override
  String get inviteNeedsAccount =>
      'Accedi al tuo account in Impostazioni per accettare l’invito.';

  @override
  String get inviteOwn => 'Questo è il tuo link d’invito.';

  @override
  String programStartsOn(String date) {
    return 'Inizia $date';
  }

  @override
  String get programNotStarted => 'Programma non ancora iniziato';

  @override
  String get startProgramNow => 'Inizia ora';

  @override
  String get startProgramNowHint => 'Comincia oggi invece';

  @override
  String linkChooseButton(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Crea link a $count schede',
      one: 'Crea link a 1 scheda',
      zero: 'Scegli le schede',
    );
    return '$_temp0';
  }

  @override
  String myLinksCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count link',
      one: '1 link',
      zero: 'Link',
    );
    return '$_temp0';
  }

  @override
  String get settingsAboutSource => 'Codice sorgente';

  @override
  String settingsAboutSourceHint(String address) {
    return 'AGPL-3.0 · $address';
  }

  @override
  String liveRecordNotice(String exercise, String weight) {
    return 'Nuovo record · $exercise · $weight';
  }

  @override
  String get liveRecordExercise => 'questo esercizio';

  @override
  String get liveRecordMedal => 'Record personale';

  @override
  String get exRepRecords => 'Record per ripetizioni';

  @override
  String get exRepRecordsHint =>
      'Il peso più alto fatto per ogni numero di ripetizioni. Una serie conta per le sue ripetizioni e per ogni numero inferiore.';

  @override
  String exRepRecordFrom(int reps) {
    return 'da $reps reps';
  }

  @override
  String get histDoAgain => 'Rifai';

  @override
  String get workoutNoteAdd => 'Aggiungi una nota su questo allenamento';

  @override
  String get workoutNoteTitle => 'Nota sull’allenamento';

  @override
  String get workoutNoteHint => 'Com’è andata, cosa cambiare la prossima volta';

  @override
  String get workoutNoteSave => 'Salva nota';

  @override
  String get rtRoutineNote => 'Nota della scheda';

  @override
  String get rtRoutineNoteHint =>
      'Mostrata in cima a ogni allenamento di questa scheda';

  @override
  String get coachClientsRow => 'Clienti';

  @override
  String coachClientsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count clienti',
      one: '1 cliente',
      zero: 'Ancora nessun cliente',
    );
    return '$_temp0';
  }

  @override
  String get coachClientsTitle => 'Clienti';

  @override
  String get coachClientsEmpty =>
      'Ancora nessun cliente. Invia un link d’invito da Coaching sul web.';

  @override
  String get coachOffline =>
      'Serve una connessione. Ecco gli ultimi dati caricati.';

  @override
  String get coachOfflineEmpty =>
      'Serve una connessione. I tuoi clienti si caricano dal server del tuo account.';

  @override
  String get coachActivity => 'Attività';

  @override
  String get coachActivityEmpty => 'Nulla negli ultimi 14 giorni.';

  @override
  String coachFeedFinished(String client, String title) {
    return '$client ha finito $title';
  }

  @override
  String coachFeedMissed(String client, String title) {
    return '$client ha saltato $title';
  }

  @override
  String get coachFeedMissedSession => 'una sessione prevista';

  @override
  String coachRecords(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count record',
      one: '1 record',
    );
    return '$_temp0';
  }

  @override
  String coachLastWorkout(String title, String when) {
    return 'Ultimo: $title, $when';
  }

  @override
  String get coachNoWorkoutYet => 'Ancora nessun allenamento';

  @override
  String coachWeekDone(int done, int planned) {
    return '$done di $planned fatti questa settimana';
  }

  @override
  String coachWeekDoneUnplanned(int done) {
    String _temp0 = intl.Intl.pluralLogic(
      done,
      locale: localeName,
      other: '$done allenamenti questa settimana',
      one: '1 allenamento questa settimana',
      zero: 'Nulla di fatto questa settimana',
    );
    return '$_temp0';
  }

  @override
  String coachProgramWeek(String name, int week, int weeks) {
    return '$name · settimana $week di $weeks';
  }

  @override
  String coachProgramWeekOpen(String name, int week) {
    return '$name · settimana $week';
  }

  @override
  String get coachProgramPaused => 'In pausa';

  @override
  String get coachProgramEndsSoon => 'Finisce presto';

  @override
  String get coachNoProgram => 'Nessun programma in corso';

  @override
  String get clientThisWeek => 'Questa settimana';

  @override
  String get clientRecentWorkouts => 'Allenamenti recenti';

  @override
  String get clientNoRecentWorkouts =>
      'Nessun allenamento finito nelle ultime cinque settimane.';

  @override
  String get clientWorkoutOpen => 'Non finito';

  @override
  String get clientDayMissed => 'Mancato';

  @override
  String get clientNoteUnread => 'Non ancora letta';

  @override
  String get clientAddDayNote => 'Aggiungi nota';

  @override
  String get clientPrivateNotes => 'Note private';

  @override
  String get clientPrivateNotesHint => 'Le vedi solo tu.';

  @override
  String get clientAddPrivateNote => 'Aggiungi una nota privata';

  @override
  String get clientNoPrivateNotes => 'Ancora nessuna nota privata.';

  @override
  String dayNoteEditorTitle(String day) {
    return 'Nota per $day';
  }

  @override
  String dayNoteEditorHint(String client) {
    return 'Cosa deve sapere $client per questo giorno?';
  }

  @override
  String get dayNoteDelete => 'Elimina nota';

  @override
  String get privateNoteEditorTitle => 'Nota privata';

  @override
  String get privateNoteEditorHint => 'Questa nota la vedi solo tu';

  @override
  String get privateNoteDelete => 'Elimina nota';

  @override
  String get coachSaveFailed =>
      'Non salvato. Controlla la connessione e riprova.';

  @override
  String get clientEnd => 'Termina il coaching';

  @override
  String clientEndTitle(String name) {
    return 'Terminare il coaching di $name?';
  }

  @override
  String get clientEndBody =>
      'Il piano e gli allenamenti restano del cliente. Tu non li vedi più e non modifichi più il piano, e il cliente viene avvisato.';

  @override
  String clientEnded(String name) {
    return 'Non segui più $name';
  }

  @override
  String get clientWorkout => 'Allenamento';

  @override
  String get clientExercise => 'Esercizio';

  @override
  String get clientExerciseSkipped => 'Saltato';

  @override
  String clientExercises(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count esercizi',
      one: '1 esercizio',
      zero: 'Nessun esercizio',
    );
    return '$_temp0';
  }

  @override
  String get clientNoExercises => 'Nessun esercizio';

  @override
  String get clientNoSets => 'Nessuna serie registrata';

  @override
  String clientSets(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count serie',
      one: '1 serie',
      zero: 'Nessuna serie',
    );
    return '$_temp0';
  }

  @override
  String clientWorkSets(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count serie allenanti',
      one: '1 serie allenante',
    );
    return '$_temp0';
  }

  @override
  String clientSetRir(String rir) {
    return 'RIR $rir';
  }

  @override
  String get clientRecordHeaviest => 'Peso più alto';

  @override
  String get clientRecordOneRepMax => 'Miglior 1RM stimato';

  @override
  String get clientRecordReps => 'Più reps';

  @override
  String get clientRecordVolume => 'Miglior volume in una sessione';

  @override
  String get clientRecordTime => 'Tempo più lungo';

  @override
  String get clientRecordDistance => 'Distanza più lunga';

  @override
  String get clientMonth => 'Mese';

  @override
  String get clientMonthBack => 'Mese precedente';

  @override
  String get clientMonthNext => 'Mese successivo';

  @override
  String get clientLegendDone => 'Fatto';

  @override
  String get clientLegendNote => 'Nota';

  @override
  String get clientPlanSession => 'Pianifica una sessione';

  @override
  String get clientPlanTitle => 'Piano';

  @override
  String clientPlanOf(String name) {
    return 'Piano di $name';
  }

  @override
  String get clientPlanLoading => 'Programmi e schede';

  @override
  String clientPlanCounts(int programs, int routines) {
    String _temp0 = intl.Intl.pluralLogic(
      programs,
      locale: localeName,
      other: '$programs programmi',
      one: '1 programma',
      zero: 'Nessun programma',
    );
    String _temp1 = intl.Intl.pluralLogic(
      routines,
      locale: localeName,
      other: '$routines schede',
      one: '1 scheda',
      zero: 'nessuna scheda',
    );
    return '$_temp0 · $_temp1';
  }

  @override
  String clientFollowing(String program) {
    return 'Segue $program';
  }

  @override
  String get clientFollowingNow => 'Lo segue ora';

  @override
  String get clientPrograms => 'Programmi';

  @override
  String get clientRoutines => 'Schede';

  @override
  String get clientNoPrograms => 'Nessun programma';

  @override
  String get clientNoRoutines => 'Nessuna scheda';

  @override
  String get clientFolderEmpty => 'Nessuna scheda in questa cartella';

  @override
  String clientProgramShape(int weeks, int days) {
    String _temp0 = intl.Intl.pluralLogic(
      weeks,
      locale: localeName,
      other: '$weeks settimane',
      one: '1 settimana',
      zero: 'Nessuna settimana impostata',
    );
    String _temp1 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days giorni',
      one: '1 giorno',
    );
    return '$_temp0 · $_temp1';
  }

  @override
  String get clientPlanEditHint =>
      'Per cambiare il contenuto di un programma o di una scheda, modifica la tua copia e assegnala di nuovo. La copia del cliente viene aggiornata, non duplicata.';

  @override
  String get clientRemove => 'Rimuovi dal piano';

  @override
  String clientRemoveTitle(String name) {
    return 'Rimuovere $name?';
  }

  @override
  String get clientRemoveBody =>
      'Sparisce dal piano del cliente. Gli allenamenti già fatti restano.';

  @override
  String clientRemoved(String name) {
    return 'Rimosso: $name';
  }

  @override
  String get clientRunTitle => 'Programma';

  @override
  String clientRunCycle(int cycle) {
    return 'Ciclo $cycle';
  }

  @override
  String clientRunStarted(String day) {
    return 'iniziato $day';
  }

  @override
  String clientRunStarts(String day) {
    return 'inizia $day';
  }

  @override
  String get clientRunPaused => 'in pausa';

  @override
  String get clientRunPause => 'Pausa';

  @override
  String get clientRunResume => 'Riprendi';

  @override
  String get clientRunStop => 'Ferma';

  @override
  String get clientRunPausedDone => 'Programma in pausa';

  @override
  String get clientRunResumed => 'Programma ripreso';

  @override
  String get clientRunStopped => 'Programma fermato';

  @override
  String get clientRunStartTitle => 'Inizia un programma';

  @override
  String get clientRunSwitchTitle => 'Passa a un altro programma';

  @override
  String get clientRunProgram => 'Programma';

  @override
  String get clientRunStartsOn => 'Data di inizio';

  @override
  String get clientRunRestart => 'Dalla settimana 1';

  @override
  String get clientRunStart => 'Inizia';

  @override
  String get clientRunSwitch => 'Passa';

  @override
  String get clientRunStartedDone => 'Programma iniziato';

  @override
  String get coachAccept => 'Accetta';

  @override
  String get coachDecline => 'Rifiuta';

  @override
  String get coachAccepted => 'Richiesta accettata';

  @override
  String get coachDeclined => 'Richiesta rifiutata';

  @override
  String get coachWithdraw => 'Ritira';

  @override
  String get coachWithdrawn => 'Richiesta ritirata';

  @override
  String get coachRequestsIncoming => 'Richieste ricevute';

  @override
  String get coachRequestsSent => 'Richieste inviate';

  @override
  String coachRequestFrom(String coach) {
    return '$coach vuole farti da coach';
  }

  @override
  String coachRequestTo(String client) {
    return 'In attesa della risposta di $client';
  }

  @override
  String get coachRequestExists =>
      'Esiste già una richiesta o un collegamento con questo membro';

  @override
  String get coachRequestGone => 'A questa richiesta è già stata data risposta';

  @override
  String get coachCycle => 'Segui già questa persona come coach';

  @override
  String get coachMemberNotFound => 'Nessun membro ha questo ID';

  @override
  String get coachMemberInvalid => 'Questo non è un ID membro';

  @override
  String get coachMemberSelf => 'Questo è il tuo ID membro';

  @override
  String get coachMemberHasCoach => 'Questo membro ha già un coach';

  @override
  String get coachOfflineChange =>
      'Serve una connessione. Non è cambiato nulla.';

  @override
  String get coachGivePlan => 'Assegna un piano';

  @override
  String get coachInvite => 'Invita';

  @override
  String get coachInviteLink => 'Link d’invito';

  @override
  String get coachInviteLinkHint =>
      'Mostra il codice QR o invia il link. Chi lo apre dopo l’accesso diventa tuo cliente dopo la conferma.';

  @override
  String get coachInviteMake => 'Crea un link d’invito';

  @override
  String get coachInvitesOpen => 'Link aperti';

  @override
  String coachInviteDates(String made, String ends) {
    return 'Creato $made · scade $ends';
  }

  @override
  String get coachInviteRevoke => 'Revoca';

  @override
  String get coachInviteRevoked => 'Link revocato';

  @override
  String get coachInviteMember => 'Con ID membro';

  @override
  String get coachInviteMemberHint =>
      'Chiedi al cliente l’ID membro che trova nel suo Profilo. Risponde alla richiesta nell’app o sul web.';

  @override
  String get coachInviteSend => 'Invia richiesta';

  @override
  String get coachInviteSent => 'Richiesta inviata';

  @override
  String get coachInviteSheetTitle => 'Il tuo link d’invito';

  @override
  String coachInviteSheetBody(String day) {
    return 'Funziona una volta, fino a: $day.';
  }

  @override
  String get coachInviteQr => 'Codice QR del link d’invito';

  @override
  String get coachNotifications => 'Notifiche';

  @override
  String get coachNotificationsEmpty => 'Ancora nulla';

  @override
  String get coachReadAll => 'Segna tutte come lette';

  @override
  String coachUnread(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count non lette',
      one: '1 non letta',
    );
    return '$_temp0';
  }

  @override
  String get coachSomeone => 'Qualcuno';

  @override
  String coachNoteRequest(String who) {
    return '$who ti ha inviato una richiesta di coaching';
  }

  @override
  String coachNoteJoined(String who) {
    return '$who ora è tra i tuoi clienti';
  }

  @override
  String coachNoteDeclined(String who) {
    return '$who ha rifiutato la tua richiesta di coaching';
  }

  @override
  String coachNoteCoachEnded(String who) {
    return '$who ha terminato il coaching';
  }

  @override
  String coachNoteLeft(String who) {
    return '$who ha lasciato il coaching';
  }

  @override
  String coachNoteFinished(String who, String title) {
    return '$who ha finito $title';
  }

  @override
  String coachNoteFinishedRecords(String who, String title, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count record',
      one: '1 record',
    );
    return '$who ha finito $title con $_temp0';
  }

  @override
  String get coachNoteAWorkout => 'un allenamento';

  @override
  String get coachNoteOther => 'Novità sul coaching';

  @override
  String coachPlannedOn(String day) {
    return 'Previsto $day';
  }

  @override
  String get giveWhat => 'Cosa';

  @override
  String get giveTo => 'A';

  @override
  String get giveProgram => 'Programma';

  @override
  String get giveRoutines => 'Schede';

  @override
  String get giveFolder => 'Cartella';

  @override
  String get giveNoPrograms => 'Non hai ancora programmi tuoi';

  @override
  String get giveNoRoutines => 'Non hai ancora schede';

  @override
  String get giveNoFolders => 'Non hai ancora cartelle';

  @override
  String get giveAgainHint =>
      'Ogni cliente riceve la propria copia. Se assegni di nuovo lo stesso, viene aggiornata.';

  @override
  String giveToClients(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Assegna a $count clienti',
      one: 'Assegna a 1 cliente',
      zero: 'Scegli i clienti',
    );
    return '$_temp0';
  }

  @override
  String giveDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Assegnato a $count clienti',
      one: 'Assegnato a 1 cliente',
    );
    return '$_temp0';
  }

  @override
  String givePrograms(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count programmi',
      one: '1 programma',
    );
    return '$_temp0';
  }

  @override
  String giveRoutinesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count schede',
      one: '1 scheda',
    );
    return '$_temp0';
  }

  @override
  String giveFolders(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count cartelle',
      one: '1 cartella',
    );
    return '$_temp0';
  }

  @override
  String get giveClose => 'Fine';

  @override
  String plannedSheetTitle(String day) {
    return 'Piano per $day';
  }

  @override
  String get plannedStrength => 'Forza';

  @override
  String get plannedCardio => 'Cardio';

  @override
  String get plannedRoutine => 'Scheda';

  @override
  String get plannedNoRoutines =>
      'Il cliente non ha schede. Assegnane una o dai un nome alla sessione qui sotto.';

  @override
  String get plannedCardioType => 'Tipo';

  @override
  String get plannedTitle => 'Titolo';

  @override
  String get plannedMinutes => 'Minuti';

  @override
  String get plannedRemove => 'Rimuovi sessione';

  @override
  String get plannedRemoveTitle => 'Rimuovere questa sessione?';

  @override
  String get plannedRemoveBody =>
      'Sparisce dalla settimana del cliente. Gli allenamenti già fatti restano.';

  @override
  String get plannedRemoved => 'Sessione rimossa';

  @override
  String get plannedSaved => 'Sessione salvata';

  @override
  String skipLeftoverTitleOne(String unit, String day, int week) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'Ciclo',
      'other': 'Settimana',
    });
    return '$_temp0 $week: resta $day';
  }

  @override
  String skipLeftoverTitleMany(String unit, int week, int count) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'Ciclo',
      'other': 'Settimana',
    });
    return '$_temp0 $week: restano $count giorni';
  }

  @override
  String skipLeftoverBody(String unit, String days, int next) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'il ciclo',
      'other': 'la settimana',
    });
    return 'È iniziata una nuova settimana. Fai ora $days, oppure inizia $_temp0 $next.';
  }

  @override
  String skipLeftoverBodyEnd(String days) {
    return 'È iniziata una nuova settimana. Fai ora $days, oppure termina qui il programma.';
  }

  @override
  String skipLeftoverDo(String day) {
    return 'Fai $day';
  }

  @override
  String skipLeftoverStart(String unit, int week) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'ciclo',
      'other': 'settimana',
    });
    return 'Inizia $_temp0 $week';
  }

  @override
  String get skipLeftoverFinish => 'Termina il programma';

  @override
  String get skipLeftoverLater => 'Più tardi';

  @override
  String skipNoticeNext(String unit, String days, String day, int week) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'Ciclo',
      'other': 'Settimana',
    });
    return 'Saltato: $days. Prossimo: $_temp0 $week · $day';
  }

  @override
  String skipNoticeEnd(String days) {
    return 'Saltato: $days. Il programma è finito.';
  }

  @override
  String skipNoticeAutoNext(String unit, String days, String day, int week) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'Ciclo',
      'other': 'Settimana',
    });
    return 'È iniziata una nuova settimana. Saltato: $days. Prossimo: $_temp0 $week · $day';
  }

  @override
  String skipNoticeAutoEnd(String days) {
    return 'È iniziata una nuova settimana. Saltato: $days. Il programma è finito.';
  }

  @override
  String skipNoticeCarriedOn(String unit, String day, int week) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'Il ciclo',
      'other': 'La settimana',
    });
    return '$_temp0 $week continua con $day.';
  }

  @override
  String get skipButton => 'Salta';

  @override
  String skipSheetTitle(String day) {
    return 'Saltare $day?';
  }

  @override
  String get skipThisDay => 'Salta questo giorno';

  @override
  String skipRestOfWeek(String unit, int week) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'del ciclo',
      'other': 'della settimana',
    });
    return 'Salta il resto $_temp0 $week';
  }

  @override
  String skipNextIs(String unit, String day, int week) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'Ciclo',
      'other': 'Settimana',
    });
    return 'Prossimo: $_temp0 $week · $day';
  }

  @override
  String get skipEndsProgram => 'Così il programma finisce';

  @override
  String get skipDoAnyway => 'Fallo comunque';

  @override
  String get daySkipped => 'Saltato';

  @override
  String skipAnywayNotice(String day) {
    return '$day è di nuovo il prossimo.';
  }

  @override
  String skipWeekSkipped(int count) {
    return '$count saltati';
  }

  @override
  String get settingsWeekLeftover =>
      'Quando una settimana finisce con giorni rimasti';

  @override
  String get settingsWeekLeftoverAsk => 'Chiedimelo';

  @override
  String get settingsWeekLeftoverAskHint =>
      'Oggi chiede se fare i giorni rimasti o iniziare la settimana successiva.';

  @override
  String get settingsWeekLeftoverCarryOn => 'Continua';

  @override
  String get settingsWeekLeftoverCarryOnHint =>
      'Continua da dove eri: prima vengono i giorni rimasti, qualunque cosa dica il calendario.';

  @override
  String get settingsWeekLeftoverNextWeek => 'Settimana successiva';

  @override
  String get settingsWeekLeftoverNextWeekHint =>
      'Inizia la settimana successiva: i giorni rimasti vengono saltati quando comincia una nuova settimana.';

  @override
  String coachProgramStarts(String name, String day) {
    return '$name · inizia $day';
  }

  @override
  String coachFeedSkipped(String name, int week, String day, String program) {
    return '$name ha saltato Settimana $week · $day di $program';
  }

  @override
  String cardioPlanZone(String amount, int zone) {
    return '$amount zona $zone';
  }

  @override
  String cardioPlanZones(String amount, int from, int to) {
    return '$amount zone $from–$to';
  }

  @override
  String cardioBlocksDone(int done, int total) {
    return '$done di $total blocchi';
  }

  @override
  String cardioBlocksShort(int done, int total) {
    return '$done/$total blocchi';
  }

  @override
  String cardioRoundsDone(int done, int total) {
    return '$done di $total giri';
  }

  @override
  String cardioTimeOf(String done, String total) {
    return '$done di $total';
  }

  @override
  String get summaryIntervals => 'Intervalli';

  @override
  String get summaryBlocks => 'Blocchi';

  @override
  String get summaryAvgHeart => 'FC media';

  @override
  String get phaseNotRun => 'Non fatta';

  @override
  String phaseEditTitle(String phase, String planned) {
    return '$phase · previsto $planned';
  }

  @override
  String get phaseHeartField => 'bpm';

  @override
  String get phaseSave => 'Salva';

  @override
  String cardioBlockOf(int block, int blocks) {
    return 'Blocco $block di $blocks';
  }

  @override
  String get cardioEndSession => 'Termina sessione';

  @override
  String get cardioSkipSession => 'Salta sessione';

  @override
  String cardioIntervalsDone(int done, int total) {
    return 'Intervalli · $done di $total giri';
  }

  @override
  String get phaseClear => 'Cancella';

  @override
  String get settingsLanguage => 'Lingua';

  @override
  String get settingsLanguagePhone => 'Come il telefono';

  @override
  String get obLanguageTitle => 'Quale lingua vuoi?';

  @override
  String get obLanguageHint => 'Puoi cambiarla più tardi in Profilo.';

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
    return '$first e $last';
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
  String get heartRateStrap => 'Fascia';

  @override
  String get bandYellow => 'Giallo';

  @override
  String get bandOrange => 'Arancione';

  @override
  String get bandRed => 'Rosso';

  @override
  String get bandPink => 'Rosa';

  @override
  String get bandPurple => 'Viola';

  @override
  String get bandBlue => 'Blu';

  @override
  String get bandGreen => 'Verde';

  @override
  String get bandBrown => 'Marrone';

  @override
  String get bandBlack => 'Nero';

  @override
  String get bandGrey => 'Grigio';

  @override
  String get bandOther => 'Elastico';

  @override
  String get eqDumbbell => 'Manubri';

  @override
  String get eqAdjustableDumbbells => 'Manubri regolabili';

  @override
  String get eqDumbbellHandles => 'Impugnature per manubri caricabili';

  @override
  String get eqBarbell => 'Bilanciere';

  @override
  String get eqEzBar => 'Bilanciere EZ';

  @override
  String get eqTrapBar => 'Trap bar';

  @override
  String get eqSafetySquatBar => 'Safety squat bar';

  @override
  String get eqFixedBarbells => 'Bilancieri a peso fisso';

  @override
  String get eqWeightPlates => 'Dischi';

  @override
  String get eqKettlebell => 'Kettlebell';

  @override
  String get eqMedicineBall => 'Palla medica';

  @override
  String get eqSlamBall => 'Slam ball';

  @override
  String get eqSandbag => 'Sandbag';

  @override
  String get eqWeightVest => 'Giubbotto zavorrato';

  @override
  String get eqDipBelt => 'Cintura per zavorra';

  @override
  String get eqAnkleWeights => 'Cavigliere zavorrate';

  @override
  String get eqFlatBench => 'Panca piana';

  @override
  String get eqAdjustableBench => 'Panca regolabile';

  @override
  String get eqInclineBench => 'Panca inclinata';

  @override
  String get eqDeclineBench => 'Panca declinata';

  @override
  String get eqBenchPressStation => 'Panca con appoggi per bilanciere';

  @override
  String get eqPreacherBench => 'Panca Scott';

  @override
  String get eqSquatRack => 'Squat rack';

  @override
  String get eqPowerRack => 'Power rack';

  @override
  String get eqSmithMachine => 'Multipower';

  @override
  String get eqPullUpBar => 'Sbarra per trazioni';

  @override
  String get eqDipStation => 'Parallele per dip';

  @override
  String get eqCaptainsChair => 'Sedia per leg raise';

  @override
  String get eqRomanChair => 'Panca per hyperextension';

  @override
  String get eqGluteHamDeveloper => 'Panca GHD';

  @override
  String get eqLandmine => 'Landmine';

  @override
  String get eqPlyoBox => 'Plyo box';

  @override
  String get eqStepPlatform => 'Step';

  @override
  String get eqDualCable => 'Doppio cavo regolabile';

  @override
  String get eqCableCrossover => 'Cavi incrociati';

  @override
  String get eqSingleCable => 'Colonna singola a cavo';

  @override
  String get eqLatPulldown => 'Lat machine';

  @override
  String get eqSeatedCableRow => 'Pulley basso';

  @override
  String get eqRopeAttachment => 'Corda per cavi';

  @override
  String get eqStraightBarAttachment => 'Barra dritta per cavi';

  @override
  String get eqVBarAttachment => 'Barra a V per cavi';

  @override
  String get eqLatBarAttachment => 'Barra lat';

  @override
  String get eqDHandles => 'Maniglie singole';

  @override
  String get eqAnkleStrap => 'Cavigliera per cavi';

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
  String get eqSeatedLegCurl => 'Leg curl da seduto';

  @override
  String get eqLyingLegCurl => 'Leg curl da sdraiato';

  @override
  String get eqStandingLegCurl => 'Leg curl in piedi';

  @override
  String get eqHipAbductor => 'Abductor machine';

  @override
  String get eqHipAdductor => 'Adductor machine';

  @override
  String get eqHipThrustMachine => 'Macchina per hip thrust';

  @override
  String get eqGluteKickback => 'Macchina per slanci dei glutei';

  @override
  String get eqStandingCalfRaise => 'Calf in piedi';

  @override
  String get eqSeatedCalfRaise => 'Calf da seduto';

  @override
  String get eqChestPress => 'Chest press';

  @override
  String get eqInclineChestPress => 'Chest press inclinata';

  @override
  String get eqPecDeck => 'Pec deck / alzate posteriori';

  @override
  String get eqShoulderPress => 'Shoulder press';

  @override
  String get eqLateralRaiseMachine => 'Macchina per alzate laterali';

  @override
  String get eqRowMachine => 'Rematore con appoggio al petto';

  @override
  String get eqTBarRow => 'T-bar row';

  @override
  String get eqPulldownMachine => 'Lat machine a dischi';

  @override
  String get eqPulloverMachine => 'Macchina per pullover';

  @override
  String get eqAssistedPullUp => 'Trazioni / dip assistite';

  @override
  String get eqBicepCurlMachine => 'Macchina per curl';

  @override
  String get eqTricepsMachine => 'Macchina per tricipiti / dip';

  @override
  String get eqBackExtension => 'Macchina per lombari';

  @override
  String get eqReverseHyper => 'Reverse hyper';

  @override
  String get eqAbCrunchMachine => 'Macchina per addominali';

  @override
  String get eqRotaryTorso => 'Rotary torso';

  @override
  String get eqResistanceBands => 'Elastici di resistenza';

  @override
  String get eqLoopBands => 'Elastici ad anello';

  @override
  String get eqPullUpBands => 'Elastici per trazioni assistite';

  @override
  String get eqSuspensionTrainer => 'Sistema in sospensione';

  @override
  String get eqRings => 'Anelli da ginnastica';

  @override
  String get eqTreadmill => 'Tapis roulant';

  @override
  String get eqRowingMachine => 'Vogatore';

  @override
  String get eqStationaryBike => 'Cyclette';

  @override
  String get eqRecumbentBike => 'Cyclette reclinata';

  @override
  String get eqSpinBike => 'Spin bike';

  @override
  String get eqAirBike => 'Air bike';

  @override
  String get eqElliptical => 'Ellittica';

  @override
  String get eqStairClimber => 'Stair climber';

  @override
  String get eqSkiErg => 'Ski erg';

  @override
  String get eqArmErgometer => 'Ergometro per braccia';

  @override
  String get eqJumpRope => 'Corda per saltare';

  @override
  String get eqPool => 'Piscina';

  @override
  String get eqAbWheel => 'Ab wheel';

  @override
  String get eqStabilityBall => 'Fitball';

  @override
  String get eqBosu => 'BOSU';

  @override
  String get eqFoamRoller => 'Foam roller';

  @override
  String get eqExerciseMat => 'Tappetino';

  @override
  String get eqSled => 'Slitta da spinta';

  @override
  String get eqBattleRopes => 'Battle ropes';

  @override
  String get eqClimbingRope => 'Fune da arrampicata';

  @override
  String get eqStretchingStrap => 'Cinghia per stretching';

  @override
  String get eqParallettes => 'Parallettes';

  @override
  String get eqHandGripper => 'Hand gripper';

  @override
  String get eqWristRoller => 'Wrist roller';

  @override
  String get eqTire => 'Pneumatico';

  @override
  String get eqSledgehammer => 'Mazza';

  @override
  String get permCamera =>
      'Scatta foto dei progressi e foto dei tuoi esercizi. Restano su questo iPhone e non vengono mai caricate.';

  @override
  String get permPhotos =>
      'Scegli foto dei progressi e foto dei tuoi esercizi. Restano su questo iPhone e non vengono mai caricate.';

  @override
  String get permHealthRead =>
      'Legge peso corporeo, grasso corporeo e massa magra per mostrarne l’andamento (conservati su questo iPhone), importa allenamenti da altre app con la loro frequenza cardiaca e legge sonno, frequenza cardiaca, variabilità della frequenza cardiaca, frequenza respiratoria, ossigeno nel sangue, temperatura del polso, passi, energia attiva e VO2 max per valutare il sonno e quanto hai recuperato. Se effettui l’accesso, gli allenamenti importati si sincronizzano con il tuo account; i dati su sonno, cuore e attività solo se lo attivi.';

  @override
  String get permHealthWrite =>
      'Salva in Apple Health gli allenamenti finiti, con il percorso di un’uscita tracciata con il GPS, il peso corporeo e il grasso corporeo.';

  @override
  String get permLocation =>
      'Misura la distanza e disegna il percorso di una corsa, camminata, uscita in bici o escursione che scegli di tracciare con il GPS. La tua posizione viene letta solo mentre quella sessione registra. Il percorso non viene inviato al nostro server; può essere salvato in Apple Health.';

  @override
  String get permLocationAlways =>
      'Sore Today non chiede mai la tua posizione in ogni momento. La legge solo mentre registra un’uscita che hai scelto di tracciare con il GPS, anche con lo schermo bloccato.';

  @override
  String get permBluetooth =>
      'Legge la frequenza cardiaca della tua fascia toracica o da braccio durante gli allenamenti.';

  @override
  String get permWatchHealthRead =>
      'Mostra la tua frequenza cardiaca durante un allenamento.';

  @override
  String get permWatchHealthWrite =>
      'Salva in Apple Health i tuoi allenamenti con frequenza cardiaca, calorie, distanza e percorsi.';

  @override
  String get permWatchLocation =>
      'Registra percorso, distanza e ritmo delle tue corse, uscite in bici, escursioni e nuotate all’aperto.';

  @override
  String get healthPrivacyTitle => 'Come Sore Today usa i dati sulla salute';

  @override
  String get healthPrivacyReads =>
      'Legge sonno, frequenza cardiaca, frequenza cardiaca a riposo, variabilità della frequenza cardiaca, respiro, ossigeno nel sangue, temperatura cutanea, passi, energia attiva, VO2 max, peso corporeo, grasso corporeo, massa magra e allenamenti di altre app, per mostrarti prontezza, recupero, corpo e allenamento.';

  @override
  String get healthPrivacyWrites =>
      'Scrive gli allenamenti che finisci, con distanza e percorso, e il peso e il grasso corporeo che registri.';

  @override
  String get healthPrivacyAccount =>
      'Senza un account, resta tutto su questo telefono. Con un account, gli allenamenti di altre app si sincronizzano insieme ai tuoi, e i dati su sonno, cuore e attività solo se attivi Sincronizza dati sulla salute. Peso corporeo, grasso corporeo e massa magra letti da Health Connect non lasciano mai questo telefono.';

  @override
  String get healthPrivacyNever =>
      'Non vengono mai venduti né usati per la pubblicità.';

  @override
  String get healthPrivacyOpen => 'Leggi l’informativa sulla privacy';

  @override
  String get healthPrivacyClose => 'Chiudi';

  @override
  String get waWarmupsDone => 'Riscaldamento fatto';

  @override
  String get waSkipSet => 'Salta serie';

  @override
  String get waAddSet => 'Aggiungi serie';

  @override
  String get waChangeExercise => 'Cambia esercizio';

  @override
  String get waSkipExercise => 'Salta esercizio';

  @override
  String get waCompleteExercise => 'Completa esercizio';

  @override
  String get waEffort => 'Sforzo';

  @override
  String get waEndWorkout => 'Termina';

  @override
  String get waNotes => 'Note';

  @override
  String get waMoreOnIphone => 'Altro su iPhone';

  @override
  String get waChange => 'Cambia';

  @override
  String get waRepsInReserve => 'Reps in riserva';

  @override
  String get waDone => 'Fine';

  @override
  String get waSaved => 'Salvato';

  @override
  String waSavedKm(String km) {
    return 'Salvato · $km km';
  }

  @override
  String waStartingNow(String name) {
    return 'Inizia: $name';
  }

  @override
  String waNextIn(String phase) {
    return '$phase tra';
  }

  @override
  String get waAboveRange => 'Sopra il range · rallenta';

  @override
  String get waBelowRange => 'Sotto il range · aumenta';

  @override
  String waAboveZone(String zone) {
    return 'Sopra zona $zone · rallenta';
  }

  @override
  String waBelowZone(String zone) {
    return 'Sotto zona $zone · aumenta';
  }

  @override
  String get waGoalReached => 'Obiettivo raggiunto · continua o termina';

  @override
  String get waPausedOnIphone => 'In pausa su iPhone';

  @override
  String get waResumed => 'Ripreso';

  @override
  String get waPaused => 'In pausa';

  @override
  String waOf(String index, String count) {
    return '$index di $count';
  }

  @override
  String get waStillGoing => 'Continui?';

  @override
  String get waNothingLogged => 'Nulla di registrato da un po’.';

  @override
  String get waIphoneUnreachable => 'iPhone non raggiungibile.';

  @override
  String get waKeepGoing => 'Continua';

  @override
  String get waStopOnWatch => 'Ferma sull’orologio';

  @override
  String get waStopSavesNothing =>
      'Ferma sull’orologio non salva nulla in Salute.';

  @override
  String get waNotConnected => 'iPhone non connesso';

  @override
  String get waNotConnectedKept =>
      'iPhone non connesso. Le serie restano sull’orologio.';

  @override
  String waZone(String zone) {
    return 'Zona $zone';
  }

  @override
  String waZoneShort(String zone) {
    return 'Z$zone';
  }

  @override
  String get waInRange => 'Nel range';

  @override
  String get waBelow => 'Sotto · aumenta';

  @override
  String get waAbove => 'Sopra · rallenta';

  @override
  String get waSuggestedSame => 'Suggerito · come l’ultima volta';

  @override
  String get waSuggestedOnly => 'Suggerito · nessuna ultima volta';

  @override
  String get waSuggested => 'Suggerito';

  @override
  String get waLastTime => 'Ultima volta';

  @override
  String get waEnteredOnPhone => 'Inserito sul telefono';

  @override
  String get waEnteredOther => 'Altri';

  @override
  String get waEnteredShowOthers =>
      'Inserito sul telefono. Mostra suggerito e ultima volta';

  @override
  String get waUsePhone => 'Usa quello del telefono';

  @override
  String get waExercises => 'Esercizi';

  @override
  String waLast(String values) {
    return 'Ultima $values';
  }

  @override
  String get waElapsed => 'Trascorso';

  @override
  String get waVolume => 'Volume';

  @override
  String get waSets => 'Serie';

  @override
  String get waHeartRate => 'FC';

  @override
  String waHeartRateFrom(String source) {
    return 'FC · $source';
  }

  @override
  String get waBackToSet => 'Torna alla serie';

  @override
  String get waReps => 'Reps';

  @override
  String get waWeight => 'Peso';

  @override
  String get waLoad => 'Carico';

  @override
  String get waStopAlert => 'Gira la corona o tocca per fermare';

  @override
  String get waTimeInZone => 'Tempo in zona';

  @override
  String get waNextSegment => 'Prossimo segmento';

  @override
  String get waLeft => 'Restante';

  @override
  String get waDistance => 'Distanza';

  @override
  String get waPace => 'Ritmo';

  @override
  String get waAvgHeartRate => 'FC media';

  @override
  String get waTarget => 'Obiettivo';

  @override
  String get waPlan => 'Piano';

  @override
  String get waResume => 'Riprendi';

  @override
  String get waPause => 'Pausa';

  @override
  String get waLockWater => 'Blocco acqua';

  @override
  String get waZoneAlerts => 'Avvisi zona';

  @override
  String get waEnd => 'Termina';

  @override
  String get waSkip => 'Salta';

  @override
  String waNextIs(String name) {
    return 'Poi: $name';
  }

  @override
  String get waNothingNext => 'Nient’altro · ultima serie fatta';

  @override
  String get waStartingOnIphone => 'Avvio su iPhone…';

  @override
  String get waWorkout => 'Allenamento';

  @override
  String get waOpenOnIphone => 'Apri su iPhone';

  @override
  String get waFollow => 'Segui sull’orologio';

  @override
  String get waStart => 'Inizia';

  @override
  String get waIphoneAway => 'iPhone lontano · sincronizza dopo';

  @override
  String get waNeedsIphone => 'Serve l’iPhone';

  @override
  String get waNoProgramDay => 'Nessun giorno di programma da iniziare.';

  @override
  String get waStartOnIphone =>
      'Inizia un allenamento su iPhone e si apre qui.';

  @override
  String get waOpenApp => 'Apri Sore Today su iPhone.';

  @override
  String get waComesFromIphone => 'L’allenamento arriva dall’iPhone.';

  @override
  String get waNext => 'Prossimo';

  @override
  String waSetCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count serie',
      one: '1 serie',
    );
    return '$_temp0';
  }

  @override
  String waExerciseCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count esercizi',
      one: '1 esercizio',
    );
    return '$_temp0';
  }

  @override
  String waSegmentCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count segmenti',
      one: '1 segmento',
    );
    return '$_temp0';
  }

  @override
  String get waTime => 'Tempo';

  @override
  String get waFinishWorkout => 'Termina allenamento';

  @override
  String get waDiscard => 'Scarta';

  @override
  String get waFinishOffline =>
      'iPhone non connesso: Termina salva qui in Salute; l’iPhone lo riceve quando apri la sua app.';

  @override
  String get waDiscardQuestion => 'Scartare l’allenamento?';

  @override
  String get waDiscardWorkout => 'Scarta allenamento';

  @override
  String get waKeepIt => 'Tieni';

  @override
  String get waDiscardNote => 'Non viene salvato nulla in Salute o su iPhone.';

  @override
  String get waWhere => 'Dove';

  @override
  String get waPool => 'Piscina';

  @override
  String get waOpenWater => 'Acque libere';

  @override
  String get waOutdoor => 'All’aperto';

  @override
  String get waIndoor => 'Al chiuso';

  @override
  String get waHowDidItFeel => 'Com’è andata?';

  @override
  String get waCardioDone => 'Cardio fatto';

  @override
  String get waCardio => 'Cardio';

  @override
  String waMinutesShort(String count) {
    return '${count}m';
  }

  @override
  String get waPhaseWarmup => 'Riscaldamento';

  @override
  String get waPhaseWork => 'Lavoro';

  @override
  String get waPhaseRest => 'Riposo';

  @override
  String get waPhaseCooldown => 'Defaticamento';

  @override
  String get waPhaseSteady => 'Costante';

  @override
  String waWeek(String week) {
    return 'Settimana $week';
  }

  @override
  String waSetNumber(String index, String count) {
    return 'Serie $index/$count';
  }

  @override
  String waWarmupNumber(String index, String count) {
    return 'Riscald. $index/$count';
  }

  @override
  String waWarmupNumberShort(String index, String count) {
    return 'R$index/$count';
  }

  @override
  String get waBodyweight => 'BW';

  @override
  String get waTypeSet => 'Serie';

  @override
  String get waTypeWarmup => 'Riscaldamento';

  @override
  String get waTypeDrop => 'Drop set';

  @override
  String get waTypePartial => 'Parziali';

  @override
  String get waTypeHold => 'Tenuta';

  @override
  String get waTypeMyoRep => 'Myo-rep';

  @override
  String get waTypeExtra => 'Serie extra';

  @override
  String waSetOf(String kind, String index, String count) {
    return '$kind $index di $count';
  }

  @override
  String waBpm(String bpm) {
    return '$bpm bpm';
  }

  @override
  String waBpmUpTo(String bpm) {
    return 'Fino a $bpm bpm';
  }

  @override
  String waBpmFrom(String bpm) {
    return 'Da $bpm bpm in su';
  }

  @override
  String get waTalkFull => 'Riesci a parlare con frasi complete';

  @override
  String get waTalkShort => 'Riesci a parlare con frasi brevi';

  @override
  String get waTalkFew => 'Solo poche parole alla volta';

  @override
  String get waTalkNone => 'Troppo intenso per parlare';

  @override
  String waRound(String round, String rounds) {
    return 'Giro $round di $rounds';
  }

  @override
  String get waToday => 'Oggi';

  @override
  String waTodayIs(String name) {
    return 'Oggi: $name';
  }

  @override
  String get waNothingPlanned => 'Nessun allenamento previsto';

  @override
  String get waWidgetAbout =>
      'L’allenamento di oggi, o serie e riposo di quello in corso.';

  @override
  String waRestOver(String detail) {
    return 'Riposo finito · $detail';
  }

  @override
  String get waNotUpdating => 'Non aggiornato · Apri l’app';

  @override
  String get waSwapOriginal => 'L’esercizio del piano';

  @override
  String get waSwapPlanned => 'Nel piano';

  @override
  String get waSwapElsewhere => 'Altra attrezzatura';

  @override
  String get waSwapSameMuscle => 'Stesso muscolo';
}
