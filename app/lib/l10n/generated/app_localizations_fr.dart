// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get appName => 'Sore Today';

  @override
  String get ppSearchHint => 'Chercher par nom';

  @override
  String ppCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count plans',
      one: '$count plan',
    );
    return '$_temp0';
  }

  @override
  String ppShowResults(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Voir $count plans',
      one: 'Voir $count plan',
      zero: 'Aucun plan ne convient',
    );
    return '$_temp0';
  }

  @override
  String get ppType => 'Type';

  @override
  String get ppTypePrograms => 'Programmes';

  @override
  String get ppTypeOneMuscle => 'Un seul groupe musculaire';

  @override
  String get ppTypeRoutines => 'Routines';

  @override
  String get ppDays => 'Jours par semaine';

  @override
  String ppDaysOf(String days) {
    return '$days jours par semaine';
  }

  @override
  String ppOr(String first, String last) {
    return '$first ou $last';
  }

  @override
  String get ppFor => 'Pour qui';

  @override
  String get ppForAnyone => 'Tout le monde';

  @override
  String get ppForWomen => 'Femmes';

  @override
  String get ppForMen => 'Hommes';

  @override
  String get ppMadeForWomen => 'Pour femmes';

  @override
  String get ppMadeForMen => 'Pour hommes';

  @override
  String get ppAllLevels => 'Tous niveaux';

  @override
  String ppLevelRange(String from, String to) {
    return '$from à $to';
  }

  @override
  String get ppNothingTitle => 'Aucun plan ne réunit tout ça';

  @override
  String ppNothingLeaveOut(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Retire un de ces critères :',
      one: 'Retire ce critère :',
    );
    return '$_temp0';
  }

  @override
  String get ppNothingMore => 'Essaie un autre nom ou moins de filtres.';

  @override
  String get ppInRoutines => 'Dans tes routines';

  @override
  String get ppFolderOwned =>
      'Tu as déjà des routines de ce dossier. L’ajouter encore crée une copie et laisse les tiennes telles quelles.';

  @override
  String get ppPlanOwned =>
      'Tu l’as déjà. L’ajouter encore crée une copie et laisse le tien tel quel.';

  @override
  String ppAddFolder(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Ajouter le dossier ($count routines)',
      one: 'Ajouter le dossier ($count routine)',
    );
    return '$_temp0';
  }

  @override
  String get ppFolderLoadFailed => 'Impossible de lire ce dossier.';

  @override
  String get ppAddCopy => 'Ajouter une autre copie';

  @override
  String ppAddRoutine(String name) {
    return 'Ajouter « $name »';
  }

  @override
  String bpDaysPerWeek(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count jours par semaine',
      one: '$count jour par semaine',
    );
    return '$_temp0';
  }

  @override
  String bpDaysPerWeekRange(int fewest, int most) {
    return '$fewest–$most jours par semaine';
  }

  @override
  String get bpOwned => 'Dans tes programmes';

  @override
  String get bpOwnedNote =>
      'Tu as déjà ce programme. Ta copie garde tes semaines, tes cycles et tes séances.';

  @override
  String get bpStart => 'Commencer le programme';

  @override
  String get bpOpen => 'Ouvrir mon programme';

  @override
  String bpWeekOf(String unit, int week, String label) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'Cycle',
      'other': 'Semaine',
    });
    return '$_temp0 $week · $label';
  }

  @override
  String get bpLoadFailed => 'Impossible de lire ce programme.';

  @override
  String get weekPlanTitle => 'Plan de la semaine';

  @override
  String get weekThisWeek => 'Cette semaine';

  @override
  String get weekEdit => 'Modifier le plan';

  @override
  String get weekRestDay => 'Jour de repos';

  @override
  String get weekToday => 'Aujourd’hui';

  @override
  String get weekStart => 'Commencer';

  @override
  String weekStartRoutine(String routine) {
    return 'Commencer « $routine »';
  }

  @override
  String get weekDone => 'Fait';

  @override
  String get weekDoneToday => 'Fait aujourd’hui';

  @override
  String weekMovedFrom(String day) {
    return 'Déplacée depuis : $day';
  }

  @override
  String weekMovedTo(String day) {
    return 'Déplacée vers : $day';
  }

  @override
  String get weekMove => 'Déplacer à un autre jour';

  @override
  String weekMoveTitle(String routine) {
    return 'Déplacer « $routine » vers';
  }

  @override
  String get weekMoveHere => 'Déplacer une séance ici';

  @override
  String get weekMoveHereTitle => 'Quelle séance ?';

  @override
  String get weekMoveHint => 'Seule cette semaine change';

  @override
  String get weekUndoMoves => 'Annuler les déplacements de la semaine';

  @override
  String get weekPlanYourWeek => 'Planifie ta semaine';

  @override
  String get weekPlanYourWeekHint =>
      'Donne une routine à chaque jour d’entraînement, et Aujourd’hui sait ce qui est prévu.';

  @override
  String get weekEditorHint =>
      'Choisis une routine pour chaque jour où tu t’entraînes ; les autres sont des jours de repos. Déplacer une séance dans Aujourd’hui ne change que cette semaine-là.';

  @override
  String get weekProgramNote =>
      'Tu suis un programme en ce moment, donc Aujourd’hui affiche ses jours. Le plan de la semaine prend le relais quand aucun programme n’est en cours ou que le tien est en pause.';

  @override
  String weekTrainingDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count jours d’entraînement par semaine',
      one: '$count jour d’entraînement par semaine',
      zero: 'Aucun jour d’entraînement',
    );
    return '$_temp0';
  }

  @override
  String get weekRoutines => 'Tes routines';

  @override
  String get weekNoRoutines =>
      'Crée d’abord une routine ; le plan de la semaine se construit avec tes routines.';

  @override
  String get bodyTitle => 'Poids du corps';

  @override
  String get bodyLatest => 'Dernier';

  @override
  String get bodyLog => 'Noter le poids';

  @override
  String get bodyLogFirst => 'Note ton poids du corps';

  @override
  String get bodyLogFirstHint => 'Suis-le dans le temps et vers un objectif';

  @override
  String get bodyNewTitle => 'Nouvelle pesée';

  @override
  String get bodyEditTitle => 'Modifier la pesée';

  @override
  String bodyWeightField(String unit) {
    return 'Poids ($unit)';
  }

  @override
  String get bodyDate => 'Date';

  @override
  String get bodyInvalid => 'Saisis un poids';

  @override
  String get bodyReplaces => 'Remplace la pesée de ce jour.';

  @override
  String get bodySave => 'Enregistrer';

  @override
  String get bodyDelete => 'Supprimer la pesée';

  @override
  String get bodyDeleted => 'Pesée supprimée';

  @override
  String get bodyHistory => 'Pesées';

  @override
  String get bodyEmpty => 'Aucune pesée pour l’instant.';

  @override
  String get bodyChartNeedsTwo =>
      'Le graphique apparaît après la deuxième pesée.';

  @override
  String get bodyToday => 'Aujourd’hui';

  @override
  String get bodyYesterday => 'Hier';

  @override
  String get bodyGoalTitle => 'Poids visé';

  @override
  String get bodyGoalHint =>
      'Les changements qui t’en rapprochent sont en vert, ceux qui t’en éloignent en orange.';

  @override
  String get bodyGoalNone => 'Aucun objectif';

  @override
  String bodyGoalIs(String weight) {
    return 'Objectif $weight';
  }

  @override
  String bodyGoalLeft(String amount) {
    return 'encore $amount';
  }

  @override
  String get bodyGoalReached => 'atteint';

  @override
  String get bodyGoalClear => 'Retirer l’objectif';

  @override
  String get bodyAreaTitle => 'Corps';

  @override
  String get bodyTabWeight => 'Poids';

  @override
  String get bodyTabMeasurements => 'Mensurations';

  @override
  String get bodyTabPhotos => 'Photos';

  @override
  String get measureBodyFat => 'Masse grasse';

  @override
  String get measureNeck => 'Cou';

  @override
  String get measureShoulders => 'Épaules';

  @override
  String get measureChest => 'Poitrine';

  @override
  String get measureWaist => 'Taille';

  @override
  String get measureHips => 'Hanches';

  @override
  String get measureBicepsLeft => 'Biceps gauche';

  @override
  String get measureBicepsRight => 'Biceps droit';

  @override
  String get measureForearmLeft => 'Avant-bras gauche';

  @override
  String get measureForearmRight => 'Avant-bras droit';

  @override
  String get measureThighLeft => 'Cuisse gauche';

  @override
  String get measureThighRight => 'Cuisse droite';

  @override
  String get measureCalfLeft => 'Mollet gauche';

  @override
  String get measureCalfRight => 'Mollet droit';

  @override
  String get measureLog => 'Noter des mensurations';

  @override
  String get measureNewTitle => 'Nouvelles mensurations';

  @override
  String get measureNewHint =>
      'Remplis ce que tu as mesuré ; laisse le reste vide.';

  @override
  String get measureEditTitle => 'Modifier la mesure';

  @override
  String get measureEmpty =>
      'Aucune mensuration pour l’instant. Mesure-toi de temps en temps pour voir ton corps changer.';

  @override
  String get measureNever => 'Pas mesuré';

  @override
  String get measureInvalid => 'Saisis une valeur plausible';

  @override
  String get measureReplaces => 'Remplace ce que tu as noté ce jour-là.';

  @override
  String get measureDelete => 'Supprimer la mesure';

  @override
  String get measureDeleted => 'Mesure supprimée';

  @override
  String get measureHistory => 'Historique';

  @override
  String get measureChartNeedsTwo =>
      'Le graphique apparaît après la deuxième mesure.';

  @override
  String get photoAdd => 'Ajouter une photo';

  @override
  String get photoTake => 'Prendre une photo';

  @override
  String get photoPick => 'Choisir dans la photothèque';

  @override
  String get photoPrivacy =>
      'Les photos de progression restent sur ce téléphone. Elles ne sont jamais envoyées, synchronisées ni mises dans les sauvegardes et exports de cette app.';

  @override
  String get photoEmpty =>
      'Aucune photo de progression. Prends-en une avec la même lumière et la même pose toutes les quelques semaines.';

  @override
  String get photoPoseFront => 'Face';

  @override
  String get photoPoseSide => 'Profil';

  @override
  String get photoPoseBack => 'Dos';

  @override
  String get photoPoseNone => 'Sans pose';

  @override
  String get photoPose => 'Pose';

  @override
  String get photoNewTitle => 'Nouvelle photo de progression';

  @override
  String get photoEditTitle => 'Photo';

  @override
  String get photoCompare => 'Comparer';

  @override
  String get photoCompareNeedsTwo =>
      'Ajoute des photos de deux jours différents pour les comparer.';

  @override
  String get photoDelete => 'Supprimer la photo';

  @override
  String get photoDeleteConfirm =>
      'Supprimer cette photo de ton téléphone ? C’est irréversible.';

  @override
  String get photoCancel => 'Annuler';

  @override
  String get photoDeleted => 'Photo supprimée';

  @override
  String get photoFailed =>
      'Impossible d’ajouter la photo. Autorise l’accès à l’appareil photo ou aux photos dans les réglages du téléphone.';

  @override
  String get healthAppleHealth => 'Apple Health';

  @override
  String get healthConnect => 'Health Connect';

  @override
  String healthSync(String store) {
    return 'Synchroniser avec $store';
  }

  @override
  String get healthUnavailable => 'Pas disponible sur cet appareil.';

  @override
  String get healthNeedsInstall =>
      'Installe ou mets à jour Health Connect pour l’utiliser.';

  @override
  String healthDenied(String store) {
    return 'L’accès n’a pas été accordé. Tu peux l’autoriser dans $store.';
  }

  @override
  String get wellnessAllow => 'Autoriser les données de sommeil et cardiaques';

  @override
  String get wellnessAllowHint =>
      'Sommeil, VFC, fréquence cardiaque, respiration, SpO₂, température. Lecture seule.';

  @override
  String get wellnessDelete => 'Supprimer les données de bien-être';

  @override
  String wellnessDeleteHint(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count jours enregistrés',
      one: '$count jour enregistré',
      zero: 'Rien d’enregistré',
    );
    return '$_temp0';
  }

  @override
  String get wellnessDeleteTitle => 'Supprimer les données de bien-être ?';

  @override
  String wellnessDeleteBody(String store) {
    return 'Toutes les nuits et tous les bilans enregistrés seront supprimés de ce téléphone et, si tu synchronises, de ton compte. Tes séances et ton poids du corps restent. $store garde ses propres données.';
  }

  @override
  String hbUse(String store) {
    return 'Utiliser $store';
  }

  @override
  String hbUseSub(String store) {
    return 'Lis ton poids depuis $store, ou note-le ici';
  }

  @override
  String hbOffer(String store) {
    return 'Tu as une balance ou une autre app qui enregistre dans $store ? Lis-y ton poids, ta masse grasse et ta masse maigre. Ces données restent sur ce téléphone.';
  }

  @override
  String hbOn(String store) {
    return 'Le poids, la masse grasse et la masse maigre viennent de $store et restent sur ce téléphone. Un poids noté ici l’emporte pour son jour.';
  }

  @override
  String hbNothing(String store) {
    return 'Rien n’est venu de $store. Si ton poids y est, vérifie que Sore Today a le droit de le lire : dans l’app Santé, ton profil, puis Apps.';
  }

  @override
  String hbNothingAndroid(String store) {
    return 'Rien n’est venu de $store. Si ton poids y est, vérifie que Sore Today a le droit de le lire dans les autorisations d’apps de $store.';
  }

  @override
  String hbNothingSub(String store) {
    return 'Rien dans $store pour l’instant. Note ton poids ici';
  }

  @override
  String hbFailed(String store) {
    return 'Impossible d’ouvrir $store';
  }

  @override
  String hbFrom(String store) {
    return '$store';
  }

  @override
  String hbSheetFromStore(String store) {
    return 'Ce poids vient de $store ; modifie-le ou supprime-le là-bas. Un poids enregistré ici prend sa place pour ce jour.';
  }

  @override
  String hbStop(String store) {
    return 'Ne plus lire depuis $store';
  }

  @override
  String get hbComposition => 'Composition corporelle';

  @override
  String get hbBodyFat => 'Masse grasse';

  @override
  String get hbLeanMass => 'Masse maigre';

  @override
  String get hbFatMass => 'Poids de graisse';

  @override
  String get hbFatMassHint =>
      'Poids multiplié par le taux de masse grasse, les jours où les deux existent.';

  @override
  String hbChangeSince(String change, String day) {
    return '$change depuis : $day';
  }

  @override
  String hbNoneRecent(String day) {
    return '$day · rien ces 3 derniers mois';
  }

  @override
  String get hbReadAll => 'Tout relire';

  @override
  String hbReadingNow(String store) {
    return 'Lecture de $store…';
  }

  @override
  String get hbReadJustNow => 'Mis à jour à l’instant';

  @override
  String get hbReadUnderMinute => 'Dernière lecture il y a moins d’une minute';

  @override
  String hbReadMinutesAgo(int minutes) {
    return 'Dernière lecture il y a $minutes min';
  }

  @override
  String hbReadHoursAgo(int hours) {
    return 'Dernière lecture il y a $hours h';
  }

  @override
  String hbReadOn(String day) {
    return 'Dernière lecture : $day';
  }

  @override
  String hbReadNothingNew(String store) {
    return 'Rien de nouveau dans $store';
  }

  @override
  String hbReadNew(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count nouvelles valeurs',
      one: '$count nouvelle valeur',
    );
    return '$_temp0';
  }

  @override
  String hbReadFailed(String store) {
    return 'Impossible de lire $store à l’instant. Tire vers le bas pour réessayer.';
  }

  @override
  String get hbSumWeight => 'Poids';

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
    return 'écartées car peu plausibles : $count';
  }

  @override
  String hbSumTitle(String store, String parts) {
    return 'Lu depuis $store : $parts';
  }

  @override
  String get remindGroup => 'Plan et rappels';

  @override
  String get remindWeekPlanHint =>
      'Une routine pour chaque jour d’entraînement';

  @override
  String get remindWorkout => 'Rappel de séance';

  @override
  String get remindWorkoutHint =>
      'Les jours où une séance est prévue et pas encore commencée';

  @override
  String get remindTime => 'Rappel à';

  @override
  String get remindDenied =>
      'Les notifications de Sore Today sont désactivées. Autorise-les dans les réglages du système.';

  @override
  String get remindTitle => 'Place à l’entraînement';

  @override
  String get remindBody => 'Une séance est prévue aujourd’hui.';

  @override
  String get remindKeepAwake => 'Garder l’écran allumé';

  @override
  String get ciRemindTitle => 'Bilan du matin';

  @override
  String get ciRemindBody =>
      'Comment te sens-tu aujourd’hui ? Trois questions rapides.';

  @override
  String get ciRemindRow => 'Rappel du bilan';

  @override
  String ciRemindAt(String time) {
    return 'Me le rappeler à $time';
  }

  @override
  String get ciRemindHint =>
      'Une notification tant que le bilan du jour n’est pas fait.';

  @override
  String get ciRemindNeedsCheckIn =>
      'Fonctionne quand le bilan quotidien est activé.';

  @override
  String get remindKeepAwakeHint => 'Tant qu’une séance est ouverte';

  @override
  String get rtFreeWorkout => 'Séance libre';

  @override
  String get rtEmptyWorkoutTitle => 'Ajoute ton premier exercice';

  @override
  String get rtEmptyWorkoutBody =>
      'Entraîne ce que tu veux aujourd’hui. À la fin, tu peux en faire une routine.';

  @override
  String get rtReorderExercises => 'Réordonner les exercices';

  @override
  String get rtReorder => 'Réordonner';

  @override
  String get rtReorderHint => 'Fais glisser un exercice à sa place.';

  @override
  String get rtDiscardWorkout => 'Abandonner la séance';

  @override
  String get workoutPause => 'Mettre en pause';

  @override
  String get workoutResumeAction => 'Reprendre la séance';

  @override
  String get workoutPaused => 'En pause';

  @override
  String get workoutPausedBody =>
      'Le chrono de la séance et le minuteur de repos sont arrêtés.';

  @override
  String get workoutResume => 'Reprendre';

  @override
  String get rtDiscardWorkoutTitle => 'Abandonner cette séance ?';

  @override
  String get rtDiscardWorkoutBody => 'Tout ce que tu y as noté sera supprimé.';

  @override
  String get rtSaveAsRoutine => 'Enregistrer comme routine';

  @override
  String get rtRoutineSaved => 'Enregistrée dans tes routines';

  @override
  String get rtUpdateRoutine => 'Mettre à jour la routine';

  @override
  String get rtUpdateRoutineBody =>
      'Tu l’as faite autrement que ce que dit la routine.';

  @override
  String get rtRoutineUpdated => 'Routine mise à jour';

  @override
  String get rtRoutineName => 'Nom de la routine';

  @override
  String get rtRoutineNameHint => 'ex. Haut du corps';

  @override
  String get rtSegmentProgram => 'Programme';

  @override
  String get rtSegmentRoutines => 'Routines';

  @override
  String get rtNoRoutinesTitle => 'Aucune routine';

  @override
  String get rtNoRoutinesBody =>
      'Une routine est une séance que tu répètes : des exercices avec leurs séries. Crée la tienne ou pars d’un modèle.';

  @override
  String get rtNewRoutine => 'Nouvelle routine';

  @override
  String get rtEditRoutine => 'Modifier la routine';

  @override
  String get rtRoutineEmptyBody => 'Ajoute les exercices de cette routine.';

  @override
  String get rtRoutinesHint =>
      'Touche une routine pour la voir · fais glisser pour réordonner';

  @override
  String get rtBrowseTemplates => 'Routines toutes prêtes';

  @override
  String get rtStart => 'Commencer';

  @override
  String get rtStartWorkout => 'Commencer la séance';

  @override
  String get rtRoutineOptions => 'Options de la routine';

  @override
  String get rtNewFolder => 'Nouveau dossier';

  @override
  String get rtFolderName => 'Nom du dossier';

  @override
  String get rtRenameFolder => 'Renommer le dossier';

  @override
  String get rtRenameFolderAction => 'Renommer';

  @override
  String get rtDeleteFolder => 'Supprimer le dossier';

  @override
  String rtDeleteFolderTitle(String name) {
    return 'Supprimer « $name » ?';
  }

  @override
  String get rtDeleteFolderBody =>
      'Le dossier disparaît ; ses routines restent, hors de tout dossier.';

  @override
  String get rtFolderOptions => 'Options du dossier';

  @override
  String get rtNotInFolder => 'Hors dossier';

  @override
  String get rtMoveToFolder => 'Déplacer vers un dossier';

  @override
  String get rtNoFolder => 'Aucun dossier';

  @override
  String rtFolderCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count routines',
      one: '$count routine',
      zero: 'Vide',
    );
    return '$_temp0';
  }

  @override
  String rtCollapseFolder(String name) {
    return 'Replier « $name »';
  }

  @override
  String rtExpandFolder(String name) {
    return 'Déplier « $name »';
  }

  @override
  String get rtFoldersHint =>
      'Touche une routine pour la voir · fais glisser routines et dossiers pour les réordonner ou les déplacer';

  @override
  String get rtDeleteRoutine => 'Supprimer';

  @override
  String rtDeleteRoutineTitle(String name) {
    return 'Supprimer « $name » ?';
  }

  @override
  String get rtDeleteRoutineBody =>
      'Les séances faites avec elle restent dans ton historique.';

  @override
  String get rtRoutineNotFound => 'Cette routine n’est plus là.';

  @override
  String rtLastTrained(String date) {
    return 'Dernière séance : $date';
  }

  @override
  String get rtAddToRoutines => 'Ajouter à mes routines';

  @override
  String get rtAddToPrograms => 'Ajouter à mes programmes';

  @override
  String rtRoutineAdded(String name) {
    return '« $name » est dans tes routines';
  }

  @override
  String rtProgramStarted(String name) {
    return '« $name » est maintenant ton programme';
  }

  @override
  String rtDayCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count jours',
      one: '$count jour',
    );
    return '$_temp0';
  }

  @override
  String get rtStartEmptyWorkout => 'Commencer une séance vide';

  @override
  String get rtTodayTitle => 'On s’entraîne ?';

  @override
  String get rtMyRoutines => 'Mes routines';

  @override
  String get rtAllRoutines => 'Toutes les routines';

  @override
  String get rtWorkoutInProgress => 'Séance en cours';

  @override
  String get rtOtherWorkout => 'Autre séance';

  @override
  String get rtOtherWorkoutBody =>
      'Entraîne autre chose aujourd’hui. Ton programme reste où il en est.';

  @override
  String get rtOpenWorkoutTitle => 'Une séance est en cours';

  @override
  String rtOpenWorkoutBody(String name) {
    return '« $name » n’est pas encore terminé.';
  }

  @override
  String get rtFinishAndStartNew => 'La terminer et en commencer une autre';

  @override
  String get rtContinueWorkout => 'Continuer la séance';

  @override
  String get leaveWorkoutTitle => 'Quitter cette séance ?';

  @override
  String get leaveWorkoutBody =>
      'Elle continue jusqu’à ce que tu la termines ou l’abandonnes.';

  @override
  String get keepWorkoutRunning => 'Laisser la séance en cours';

  @override
  String get workoutInProgressResume => 'Reprendre';

  @override
  String get workoutPausedBarTitle => 'Séance en pause';

  @override
  String get workoutPausedBarOpen => 'Ouvrir';

  @override
  String get workoutInProgressBarHint => 'Ouvrir la séance en cours';

  @override
  String rtPausedBodyPlain(String day) {
    return 'Ta place est gardée : à ton retour, la suite est « $day ».';
  }

  @override
  String get editProgramTitle => 'Modifier le programme';

  @override
  String get editDayTitle => 'Modifier le jour';

  @override
  String get editEdit => 'Modifier';

  @override
  String get editClose => 'Fermer';

  @override
  String get editDone => 'OK';

  @override
  String get editAdd => 'Ajouter';

  @override
  String get editCreate => 'Créer';

  @override
  String get editSaved => 'Programme enregistré';

  @override
  String get editFewer => 'Moins';

  @override
  String get editMore => 'Plus';

  @override
  String get editDragHandle => 'Glisser pour réordonner';

  @override
  String get editDuplicate => 'Dupliquer';

  @override
  String editCopyName(String name) {
    return '$name (copie)';
  }

  @override
  String get editDiscard => 'Abandonner';

  @override
  String get editDiscardTitle => 'Abandonner tes modifications ?';

  @override
  String get editDiscardBody => 'Ce que tu as changé ici n’est pas enregistré.';

  @override
  String get unsavedTitle => 'Enregistrer tes modifications ?';

  @override
  String get unsavedKeepEditing => 'Continuer à modifier';

  @override
  String get editCannotSave =>
      'Impossible d’enregistrer pour l’instant. Vérifie les noms du programme et de ses jours.';

  @override
  String get editNameRequired => 'Donne-lui un nom.';

  @override
  String get editProblemProgramName => 'Le programme doit avoir un nom';

  @override
  String get editProblemDayName => 'Chaque jour doit avoir un nom';

  @override
  String get editProblemNoDays => 'Ajoute au moins un jour';

  @override
  String get editDayName => 'Nom du jour';

  @override
  String get editExtraSets => 'Séries en plus permises';

  @override
  String get editDayHint =>
      'Touche pour les séries · maintiens ou fais glisser pour réordonner · balaie pour retirer';

  @override
  String get editDayEmptyTitle => 'Aucun exercice';

  @override
  String get editDayEmptyBody =>
      'Tant que tu n’en ajoutes pas, c’est un jour de repos.';

  @override
  String get editAddExercise => 'Ajouter un exercice';

  @override
  String get editExerciseOptions => 'Options de l’exercice';

  @override
  String get editSets => 'Modifier les séries';

  @override
  String get editReplaceExercise => 'Remplacer l’exercice';

  @override
  String get editSupersetWithNext => 'Superset avec le suivant';

  @override
  String get editLeaveSuperset => 'Sortir du superset';

  @override
  String get editSupersetOptions => 'Options du superset';

  @override
  String get editSupersetAdd => 'Ajouter un exercice au superset';

  @override
  String get editSupersetUnlink => 'Dissocier';

  @override
  String get editSupersetRemove => 'Retirer le superset';

  @override
  String get editSupersetRemoved => 'Superset retiré.';

  @override
  String get editSupersetHelp =>
      'Une série de chaque exercice à la suite fait un tour, puis vient le repos.';

  @override
  String get editRounds => 'Tours';

  @override
  String get editRoundRest => 'Repos après chaque tour';

  @override
  String editRoundNumber(int number) {
    return 'Tour $number';
  }

  @override
  String get editAddRound => 'Ajouter un tour';

  @override
  String get editRemoveRound => 'Retirer un tour';

  @override
  String editSupersetRounds(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tours',
      one: '$count tour',
    );
    return '$_temp0';
  }

  @override
  String editSupersetRest(String rest) {
    return 'repos $rest après chaque tour';
  }

  @override
  String get editRemoveExercise => 'Retirer';

  @override
  String editExerciseRemoved(String name) {
    return 'Retiré : $name';
  }

  @override
  String get editWarmups => 'Séries d’échauffement';

  @override
  String get editAllSets => 'Toutes les séries';

  @override
  String get editAddSet => 'Ajouter une série';

  @override
  String get editRemoveSet => 'Retirer la série';

  @override
  String get editRepsHint => 'Reps, ex. 8-12';

  @override
  String get editTimeHint => 'Temps, ex. 30 s';

  @override
  String get editTextHint => 'Cible';

  @override
  String get editRirTooltip => 'Effort visé (RIR)';

  @override
  String get editRirNone => 'Sans RIR';

  @override
  String get editRirNoneLong => 'Pas de RIR visé';

  @override
  String get editRirFailure => 'RIR 0 · à l’échec';

  @override
  String get editRestTooltip => 'Repos après la série';

  @override
  String get editRestNone => 'Repos non défini';

  @override
  String get editIntensityHint =>
      'S’ajoute après la dernière série de travail : drop sets, partielles, myo-reps, maintiens.';

  @override
  String get editFieldTarget => 'Cible';

  @override
  String get editPercentAdd => 'Charge en % du 1RM';

  @override
  String get editPercentField => '% du 1RM';

  @override
  String get editPercentHint => '75-80';

  @override
  String get editPercentMaxOf => '1RM de';

  @override
  String get editPercentMaxAnother => 'Un autre exercice';

  @override
  String editPercentMaxKnown(String weight) {
    return '≈ $weight d’après tes 4 derniers mois';
  }

  @override
  String get editPercentMaxUnknown =>
      'Pas encore connu : aucune série récente de 12 reps ou moins';

  @override
  String get editPercentMaxBodyweight =>
      'Exercice au poids du corps : aucun poids n’est calculé';

  @override
  String get editFieldLoad => 'Charge';

  @override
  String get editFieldLoadHint => '-25 %';

  @override
  String get editFieldRange => 'Amplitude';

  @override
  String get editFieldRangeHint => 'ex. moitié étirée';

  @override
  String get editFieldSeconds => 'Secondes';

  @override
  String get editFieldPosition => 'Position';

  @override
  String get editFieldPositionHint => 'ex. étirée';

  @override
  String get editFieldTechnique => 'Technique';

  @override
  String get editFieldTechniqueHint => 'ex. rest-pause';

  @override
  String get editNotes => 'Notes';

  @override
  String get editRestNote => 'Repos en toutes lettres';

  @override
  String get editRestNoteHint => 'ex. 2–3 min';

  @override
  String get editSlotNote => 'Note pour cet exercice';

  @override
  String get editSlotNoteHint => 'Une consigne pour cet exercice ce jour-là';

  @override
  String get editReachTitle => 'Pour quelles semaines ?';

  @override
  String editReachThisWeek(int week) {
    return 'Seulement la semaine $week';
  }

  @override
  String get editReachThisWeekHint =>
      'Toutes les autres semaines restent telles quelles.';

  @override
  String editReachFromThisWeek(int week) {
    return 'À partir de la semaine $week';
  }

  @override
  String editReachFromThisWeekHint(int week, int last) {
    return 'Semaines $week–$last. Celles d’avant restent telles quelles.';
  }

  @override
  String get editReachEveryWeek => 'Toutes les semaines';

  @override
  String editReachEveryWeekHint(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Les $count semaines, y compris celles déjà faites.',
      one: 'Tout le programme.',
    );
    return '$_temp0';
  }

  @override
  String get editReachCycleNote =>
      'Un nouveau cycle répète le programme semaine par semaine tel que tu le laisses ici.';

  @override
  String get editProgramName => 'Nom du programme';

  @override
  String get editProgramNameHint => 'ex. Haut / Bas';

  @override
  String get editProgramSummary => 'Résumé';

  @override
  String get editProgramSummaryHint => 'Une ou deux lignes sur le programme';

  @override
  String get editProgramDescription => 'Description';

  @override
  String get editProgramDescriptionHint =>
      'Comment le suivre, comment progresser';

  @override
  String get editDays => 'Jours';

  @override
  String editDaysOfWeek(int week) {
    return 'Les jours tels qu’ils sont en semaine $week. Touche un jour pour ouvrir ses exercices.';
  }

  @override
  String get editNoDays => 'Aucun jour. Ajoute le premier.';

  @override
  String get editAddDay => 'Ajouter un jour';

  @override
  String get editDayOptions => 'Options du jour';

  @override
  String get editDayExercises => 'Modifier les exercices';

  @override
  String get editDayKept =>
      'Ce jour a des séances dans le journal, donc il reste. Retire ses exercices pour en faire un jour de repos.';

  @override
  String get editRemoveDay => 'Retirer le jour';

  @override
  String editDayRemoved(String name) {
    return 'Retiré : $name';
  }

  @override
  String get editPickWeek => 'Voir une autre semaine';

  @override
  String get editPlanByWeeks => 'Planifier par semaines';

  @override
  String get editPlanByWeeksBody =>
      'Pour un plan qui change d’une semaine à l’autre : blocs, deloads, progression. Sans semaines, c’est un simple ensemble de routines.';

  @override
  String get editAddWeeks => 'Ajouter des semaines';

  @override
  String get editAddWeek => 'Ajouter une semaine';

  @override
  String get editWeeksCount => 'Semaines';

  @override
  String get editDaysCount => 'Jours';

  @override
  String get editBlockName => 'Nom du bloc';

  @override
  String get editBlockNameHint => 'ex. Base, Deload';

  @override
  String editWholeBlock(int first, int last) {
    return 'Renommer tout le bloc (semaines $first–$last)';
  }

  @override
  String get editWeekNote => 'Note de la semaine';

  @override
  String get editWeekNoteHint => 'Le but de cette semaine';

  @override
  String get editRemoveWeek => 'Retirer la semaine';

  @override
  String get editWeekLocked =>
      'Les semaines déjà faites dans ce cycle gardent leur place, pour que le journal reste avec la bonne semaine.';

  @override
  String editWeekDuplicated(int week, int copy) {
    return 'Semaine $week copiée en semaine $copy';
  }

  @override
  String editWeekRemoved(int week) {
    return 'Semaine $week retirée';
  }

  @override
  String get editNoSchedule =>
      'Pas de jours fixes : ils se suivent dans l’ordre, quel que soit le jour où tu t’entraînes.';

  @override
  String get editSetSchedule => 'Planifier les jours de la semaine';

  @override
  String get editRemoveSchedule => 'Retirer le calendrier';

  @override
  String editScheduleDay(String weekday) {
    return 'Quoi entraîner : $weekday';
  }

  @override
  String get editReset => 'Revenir à la version importée';

  @override
  String get editResetTitle => 'Réinitialiser le programme ?';

  @override
  String get editResetBody =>
      'Le plan redevient tel qu’il a été importé. Ton journal reste. Rien n’est conservé tant que tu n’enregistres pas.';

  @override
  String get editResetConfirm => 'Réinitialiser';

  @override
  String get editNewProgram => 'Nouveau programme';

  @override
  String get dayPlanned => 'Prévu';

  @override
  String exerciseCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count exercices',
      one: '$count exercice',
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
  String get warmupEmptyBar => 'barre à vide';

  @override
  String get intensityLight => 'léger';

  @override
  String get intensityModerate => 'modéré';

  @override
  String get intensityHeavy => 'lourd';

  @override
  String tempoLabel(String tempo) {
    return 'tempo $tempo';
  }

  @override
  String get extraSetsAllowed => 'séries en plus permises';

  @override
  String planRest(String rest) {
    return 'repos $rest';
  }

  @override
  String get viewPlan => 'Voir le plan';

  @override
  String pausedSince(String date) {
    return 'Depuis : $date';
  }

  @override
  String pausedBody(String unit, String day, int week) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'cycle',
      'other': 'semaine',
    });
    return 'Ta place est gardée : à ton retour, la suite est « $day », $_temp0 $week.';
  }

  @override
  String pausedBodyDone(String unit) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'passage',
      'other': 'cycle',
    });
    return 'Ce $_temp0 est terminé. Reprends le programme pour commencer le suivant.';
  }

  @override
  String get resumeProgram => 'Reprendre le programme';

  @override
  String cycleLabel(String unit, int cycle) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'Passage',
      'other': 'Cycle',
    });
    return '$_temp0 $cycle';
  }

  @override
  String cycleDoneSummary(String unit, int done, int total) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'passage',
      'other': 'cycle',
    });
    return 'Séances faites : $done sur $total. Commence le $_temp0 suivant pour refaire le programme ; celui-ci reste dans ton historique.';
  }

  @override
  String startCycle(String unit, int cycle) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'passage',
      'other': 'cycle',
    });
    return 'Commencer le $_temp0 $cycle';
  }

  @override
  String lookBack(String unit) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'passage',
      'other': 'cycle',
    });
    return 'Revoir le $_temp0';
  }

  @override
  String get planOfTheDay => 'Plan du jour';

  @override
  String moreExercises(int count) {
    return '+ $count de plus';
  }

  @override
  String get thisWeek => 'Cette semaine';

  @override
  String workoutsOf(int done, int total) {
    return '$done/$total';
  }

  @override
  String dayNumber(int number) {
    return 'Jour $number';
  }

  @override
  String weekNote(String unit, int week) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'du cycle',
      'other': 'de la semaine',
    });
    return 'Note $_temp0 $week';
  }

  @override
  String get lastWorkout => 'Dernière séance';

  @override
  String get dayToday => 'aujourd’hui';

  @override
  String get dayYesterday => 'hier';

  @override
  String daysAgo(int days) {
    return 'il y a $days jours';
  }

  @override
  String programAdded(String program) {
    return '« $program » est dans tes programmes';
  }

  @override
  String get obSkipSetup => 'Passer la config';

  @override
  String get obSkip => 'Passer';

  @override
  String get obBack => 'Retour';

  @override
  String get obContinue => 'Continuer';

  @override
  String obProgress(int step, int total) {
    return 'Étape $step sur $total';
  }

  @override
  String get obWelcomeTitle => 'Bienvenue dans Sore Today';

  @override
  String get obWelcomeBody =>
      'Tout ton entraînement au même endroit. Voici ce que tu peux faire :';

  @override
  String get obWelcomeProgram => 'Suivre un programme';

  @override
  String get obWelcomeProgramHint =>
      'Semaine après semaine, avec séries, reps et effort prévus pour toi.';

  @override
  String get obWelcomeRoutines => 'Créer tes propres routines';

  @override
  String get obWelcomeRoutinesHint =>
      'Enregistre les séances que tu aimes et lance-les d’un geste.';

  @override
  String get obWelcomeSmart => 'Avoir une séance sur mesure';

  @override
  String get obWelcomeSmartHint =>
      'Faite pour ta salle du moment et les muscles reposés.';

  @override
  String get obWelcomeProgress => 'Suivre tes progrès';

  @override
  String get obWelcomeProgressHint =>
      'Chaque série, chaque record, et comment tu gagnes en force.';

  @override
  String get obWelcomeStart => 'Commencer la configuration';

  @override
  String get obWelcomeTime =>
      'Une minute environ. Tu peux tout changer plus tard.';

  @override
  String get obGoalTitle => 'Quel est ton objectif principal ?';

  @override
  String get obGoalHint =>
      'Il nous aide à proposer les bons programmes et les bonnes séances.';

  @override
  String get obGoalLoseFat => 'Perdre du gras';

  @override
  String get obGoalLoseFatHint =>
      'Entraîne-toi régulièrement et garde ta force pendant la sèche.';

  @override
  String get obGoalGeneral => 'Forme générale';

  @override
  String get obGoalGeneralHint =>
      'Te sentir en forme, bien bouger et rester en bonne santé.';

  @override
  String get obGoalMuscle => 'Prendre du muscle';

  @override
  String get obGoalMuscleHint =>
      'Développe tes muscles avec assez de volume d’entraînement.';

  @override
  String get obGoalStrength => 'Gagner en force';

  @override
  String get obGoalStrengthHint =>
      'Soulève plus lourd sur les grands mouvements.';

  @override
  String get obExpTitle => 'Depuis quand fais-tu de la muscu ?';

  @override
  String get obExpHint => 'Pour que les suggestions partent du bon niveau.';

  @override
  String get obExpBeginner => 'Je débute';

  @override
  String get obExpBeginnerHint => 'Moins d’un an, ou à partir d’aujourd’hui.';

  @override
  String get obExpIntermediate => 'Un moment';

  @override
  String get obExpIntermediateHint => 'Un à trois ans d’entraînement régulier.';

  @override
  String get obExpAdvanced => 'Des années';

  @override
  String get obExpAdvancedHint =>
      'Plus de trois ans, et tu connais tes chiffres.';

  @override
  String get obDaysTitle =>
      'Combien de jours par semaine peux-tu t’entraîner ?';

  @override
  String get obDaysHint =>
      'Sois réaliste : la régularité vaut mieux qu’un plan parfait.';

  @override
  String obDaysCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count jours par semaine',
      one: '$count jour par semaine',
    );
    return '$_temp0';
  }

  @override
  String get obDays2Hint => 'Corps entier, deux fois par semaine';

  @override
  String get obDays3Hint => 'Un classique pour commencer';

  @override
  String get obDays4Hint => 'Haut et bas du corps, deux fois chacun';

  @override
  String get obDays5Hint => 'Plus de temps pour chaque muscle';

  @override
  String get obDays6Hint => 'Pour les plus motivés';

  @override
  String get obPlaceTitle => 'Où t’entraînes-tu ?';

  @override
  String get obPlaceHint =>
      'On configure ta salle pour ne te montrer que les exercices faisables sur place.';

  @override
  String get obPlaceCommercial => 'Salle de sport';

  @override
  String get obPlaceCommercialHint => 'Barres, machines, poulies et haltères.';

  @override
  String get obPlaceHome => 'À la maison';

  @override
  String get obPlaceHomeHint =>
      'Haltères, un banc, des élastiques et une barre de traction.';

  @override
  String get obPlaceHotel => 'Hôtel ou voyage';

  @override
  String get obPlaceHotelHint =>
      'Une petite salle avec des haltères et un banc.';

  @override
  String get obPlaceBodyweight => 'Poids du corps seulement';

  @override
  String get obPlaceBodyweightHint => 'Aucun équipement.';

  @override
  String get obPlaceFooter =>
      'Tu peux changer l’équipement à tout moment dans Réglages → Salles.';

  @override
  String get obGymNameCommercial => 'Ma salle';

  @override
  String get obGymNameHome => 'Maison';

  @override
  String get obGymNameHotel => 'Salle d’hôtel';

  @override
  String get obGymNameBodyweight => 'Poids du corps';

  @override
  String get obHistoryTitle => 'Apporte ton historique';

  @override
  String get obHistoryHint =>
      'Tu viens d’une autre app ? Emporte tes séances : tes records et tes progrès suivent.';

  @override
  String get srcHevyHow =>
      'Dans Hevy, va dans Profile → Settings → Export & Import Data → Export Workouts, et enregistre le fichier CSV dans Fichiers.';

  @override
  String get srcStrongHow =>
      'Dans Strong, va dans Profile → Settings → Export Strong Data, et enregistre le fichier CSV dans Fichiers.';

  @override
  String get srcFitNotesHow =>
      'Dans FitNotes, va dans Settings → Spreadsheet Export et exporte tes séances en CSV, puis enregistre le fichier dans Fichiers.';

  @override
  String get srcFitbodHow =>
      'Dans Fitbod, va dans Settings → Export Workout Data, et enregistre le fichier CSV dans Fichiers.';

  @override
  String get srcSoreToday => 'SoreToday (ancienne app)';

  @override
  String get srcSoreTodayHow =>
      'Dans l’ancienne app SoreToday, va dans Settings → Export progress et enregistre le fichier. Il apporte ton programme, ton journal et tes notes.';

  @override
  String get srcSoreTodayCsvHow =>
      'Dans Sore Today, va dans Réglages → Exporter en CSV et enregistre le fichier. Choisis workouts.csv (décompresse d’abord l’export s’il est arrivé en .zip).';

  @override
  String get srcChooseFile => 'Choisir le fichier d’export';

  @override
  String get srcFresh => 'Je pars de zéro';

  @override
  String get srcFreshHint =>
      'Rien à apporter. Ton journal commence à ta première séance.';

  @override
  String srcImportedTitle(String app) {
    return 'Importé depuis $app';
  }

  @override
  String srcImportedWorkouts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count séances',
      one: '$count séance',
    );
    return '$_temp0';
  }

  @override
  String srcImportedExercises(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count nouveaux exercices',
      one: '$count nouvel exercice',
    );
    return '$_temp0';
  }

  @override
  String srcImportedSets(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count séries',
      one: '$count série',
    );
    return '$_temp0';
  }

  @override
  String get srcScreenTitle => 'Importer depuis une autre app';

  @override
  String get srcScreenHint =>
      'Choisis l’app où sont tes séances. Rien n’est enregistré avant que tu aies vérifié ce qui arrive.';

  @override
  String get obStartTitle => 'Comment veux-tu commencer ?';

  @override
  String get obStartHint =>
      'Choisis une option. Les autres restent à portée dans Aujourd’hui.';

  @override
  String get obStartProgram => 'Suivre un programme tout prêt';

  @override
  String get obStartProgramHint =>
      'Choisis un plan éprouvé et l’app te dit quoi faire chaque jour.';

  @override
  String get obStartSmart => 'Avoir une séance sur mesure';

  @override
  String get obStartSmartHint =>
      'Une nouvelle séance chaque jour, selon ta salle, ton objectif et ta récupération.';

  @override
  String get obStartRoutine => 'Créer ma propre routine';

  @override
  String get obStartRoutineHint =>
      'Choisis tes exercices et enregistre-les comme routine.';

  @override
  String get obStartWorkout => 'Commencer juste une séance';

  @override
  String get obStartWorkoutHint =>
      'Pars d’une séance vide et ajoute les exercices au fur et à mesure.';

  @override
  String get todayMorning => 'Bonjour';

  @override
  String get todayAfternoon => 'Bon après-midi';

  @override
  String get todayEvening => 'Bonsoir';

  @override
  String get todayStatusNew => 'Place à ta première séance.';

  @override
  String get todayStatusDone => 'Bon travail aujourd’hui. Repose-toi bien.';

  @override
  String get todayStartTitle => 'Commencer une séance';

  @override
  String get todayStartBody =>
      'Pars d’une séance vide et ajoute les exercices au fur et à mesure, ou lance une de tes routines ci-dessous.';

  @override
  String get gsTitle => 'Premiers pas';

  @override
  String gsProgress(int done, int total) {
    return '$done sur $total faits';
  }

  @override
  String get gsHide => 'Masquer';

  @override
  String get gsGym => 'Configure ta salle';

  @override
  String get gsGymHint => 'Ne vois que les exercices que tu peux y faire.';

  @override
  String get gsPlan => 'Choisis un programme ou crée une routine';

  @override
  String get gsPlanHint => 'Un plan prêt à lancer d’un geste.';

  @override
  String get gsImport => 'Importe ton historique';

  @override
  String get gsImportHint =>
      'Depuis Hevy, Strong, FitNotes, Fitbod ou SoreToday.';

  @override
  String get gsWorkout => 'Note ta première séance';

  @override
  String get gsWorkoutHint =>
      'Lance-la maintenant ; ajoute les exercices au fur et à mesure.';

  @override
  String get gsDone => 'Fait';

  @override
  String get rtEmptyTitle => 'Une routine, c’est quoi ?';

  @override
  String get rtEmptyBody =>
      'Une séance que tu enregistres : tes exercices et tes séries, à lancer d’un geste.';

  @override
  String get rtCreateRoutine => 'Créer une routine';

  @override
  String get settingsSetupAgain => 'Refaire la configuration';

  @override
  String get settingsSetupAgainHint =>
      'Objectif, salle et historique, comme au premier lancement.';

  @override
  String get dayNotFound => 'Ce jour ne fait pas partie du programme.';

  @override
  String get restDayBody =>
      'Jour de repos. Rien à entraîner ; la récupération fait partie du plan.';

  @override
  String finishedOn(String date) {
    return 'Terminé : $date';
  }

  @override
  String startedOn(String date) {
    return 'Commencé : $date';
  }

  @override
  String setsLoggedTotal(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count séries validées',
      one: '$count série validée',
    );
    return '$_temp0';
  }

  @override
  String get viewInHistory => 'voir dans l’historique';

  @override
  String setsLogged(int logged, int planned) {
    return '$logged/$planned séries';
  }

  @override
  String supersetLabel(String group) {
    return 'Superset $group';
  }

  @override
  String get workingSets => 'Séries de travail';

  @override
  String get intensitySets => 'Séries d’intensité';

  @override
  String get trainThisNext => 'Faire ce jour ensuite';

  @override
  String get resumeToTrainTitle => 'Le programme est en pause';

  @override
  String get resumeToTrainBody =>
      'Commencer cette séance relance le programme.';

  @override
  String get resumeAndStart => 'Reprendre et commencer';

  @override
  String get actionCancel => 'Annuler';

  @override
  String get aboutProgram => 'À propos du programme';

  @override
  String get aboutRoutines => 'À propos des routines';

  @override
  String programVersion(String version) {
    return 'v$version';
  }

  @override
  String cycleProgress(String unit) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'passage',
      'other': 'cycle',
    });
    return 'Avancée du $_temp0';
  }

  @override
  String get intensityTechniques => 'Techniques d’intensité';

  @override
  String get weeklySchedule => 'Calendrier de la semaine';

  @override
  String weeksTitle(String unit) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'Cycles',
      'other': 'Semaines',
    });
    return '$_temp0';
  }

  @override
  String get currentWeek => 'En cours';

  @override
  String get manageProgram => 'Gérer le programme';

  @override
  String get pauseProgram => 'Mettre en pause';

  @override
  String get pauseProgramHint =>
      'Pour une coupure ou un entraînement hors programme. Ta place est gardée.';

  @override
  String get resumeProgramHint => 'Reprends là où tu l’as mis en pause.';

  @override
  String startCycleHint(String unit) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'au cycle',
      'other': 'à la semaine',
    });
    String _temp1 = intl.Intl.selectLogic(unit, {
      'cycle': 'passage',
      'other': 'cycle',
    });
    return 'Relance le programme $_temp0 1. Ce $_temp1 reste dans ton historique.';
  }

  @override
  String restartCycle(String unit, int cycle) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'passage',
      'other': 'cycle',
    });
    return 'Recommencer le $_temp0 $cycle';
  }

  @override
  String restartCycleHint(String unit, int count) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'passage',
      'other': 'cycle',
    });
    String _temp1 = intl.Intl.selectLogic(unit, {
      'cycle': 'passage',
      'other': 'cycle',
    });
    String _temp2 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Supprime les $count séances de ce $_temp0 et le reprend du début.',
      one: 'Supprime la séance de ce $_temp1 et le reprend du début.',
    );
    return '$_temp2';
  }

  @override
  String restartCycleNothing(String unit) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'passage',
      'other': 'cycle',
    });
    return 'Rien n’est encore noté dans ce $_temp0.';
  }

  @override
  String get programLibrary => 'Programmes';

  @override
  String get programLibraryHint =>
      'Passer à un autre programme ou en importer un.';

  @override
  String nextCycleTitle(String unit, int cycle) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'passage',
      'other': 'cycle',
    });
    return 'Commencer le $_temp0 $cycle ?';
  }

  @override
  String nextCycleBody(String unit, int cycle) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'du cycle',
      'other': 'de la semaine',
    });
    String _temp1 = intl.Intl.selectLogic(unit, {
      'cycle': 'passage',
      'other': 'cycle',
    });
    return 'Le programme repart $_temp0 1. Tout ce que tu as noté dans le $_temp1 $cycle reste dans ton historique.';
  }

  @override
  String get nextCycleConfirm => 'Commencer';

  @override
  String restartCycleTitle(String unit, int cycle) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'passage',
      'other': 'cycle',
    });
    return 'Recommencer le $_temp0 $cycle ?';
  }

  @override
  String restartCycleBody(String unit, int count) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'passage',
      'other': 'cycle',
    });
    String _temp1 = intl.Intl.selectLogic(unit, {
      'cycle': 'passage',
      'other': 'cycle',
    });
    String _temp2 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Les $count séances de ce $_temp0 sont supprimées avec toutes les séries validées.',
      one:
          'La séance de ce $_temp1 est supprimée avec toutes les séries validées.',
    );
    String _temp3 = intl.Intl.selectLogic(unit, {
      'cycle': 'passages',
      'other': 'cycles',
    });
    return '$_temp2 Les autres $_temp3 et tes notes restent. C’est irréversible.';
  }

  @override
  String get restartCycleConfirm => 'Supprimer et recommencer';

  @override
  String get noProgramTitle => 'Aucun programme';

  @override
  String get noProgramBody =>
      'Un programme planifie ton entraînement semaine par semaine : quels jours, quels exercices, combien de séries et à quel effort. Choisis-en un tout prêt et l’app te dit quoi faire chaque jour.';

  @override
  String get noProgramBrowse => 'Parcourir les programmes';

  @override
  String get importProgram => 'Importer un fichier';

  @override
  String get libraryEmpty =>
      'Aucun programme sur cet appareil. Importe un fichier de programme ou un export SoreToday.';

  @override
  String get importNotAProgram =>
      'Ce fichier n’est ni un programme ni un export SoreToday.';

  @override
  String get programActive => 'Actif';

  @override
  String get programOptions => 'Options du programme';

  @override
  String get useProgram => 'Utiliser ce programme';

  @override
  String get deleteProgram => 'Supprimer le programme';

  @override
  String switchProgramTitle(String program) {
    return 'Passer à « $program » ?';
  }

  @override
  String switchProgramBody(String current) {
    return '« $current » garde son cycle et son journal ; tu peux y revenir quand tu veux.';
  }

  @override
  String get switchProgramBodyFirst => 'Il devient le programme que tu suis.';

  @override
  String get switchProgramConfirm => 'Changer';

  @override
  String deleteProgramTitle(String program) {
    return 'Supprimer « $program » ?';
  }

  @override
  String get deleteProgramBody => 'Le programme est retiré de cet appareil.';

  @override
  String deleteProgramBodyLogged(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Les $count séances que tu y as faites restent',
      one: 'La séance que tu y as faite reste',
    );
    return 'Le programme et tes changements à son plan sont retirés. $_temp0 dans ton historique.';
  }

  @override
  String get deleteProgramConfirm => 'Supprimer';

  @override
  String weekCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count semaines',
      one: '$count semaine',
    );
    return '$_temp0';
  }

  @override
  String cycleCount(int count, int days) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count cycles',
      one: '$count cycle',
    );
    return '$_temp0 de $days jours';
  }

  @override
  String trainingDayCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count jours d’entraînement',
      one: '$count jour d’entraînement',
    );
    return '$_temp0';
  }

  @override
  String trainingDayRange(int fewest, int most) {
    return '$fewest–$most jours d’entraînement';
  }

  @override
  String workoutCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count séances',
      one: '$count séance',
    );
    return '$_temp0';
  }

  @override
  String runPosition(int cycle, int week, int weeks) {
    return 'Cycle $cycle · Semaine $week sur $weeks';
  }

  @override
  String weekTitle(int week) {
    return 'Semaine $week';
  }

  @override
  String get programPaused => 'Programme en pause';

  @override
  String get restDay => 'Jour de repos';

  @override
  String get startWorkout => 'Commencer la séance';

  @override
  String get continueWorkout => 'Continuer la séance';

  @override
  String get openWorkout => 'Ouvrir la séance';

  @override
  String get upNext => 'À suivre';

  @override
  String get dayDone => 'Fait';

  @override
  String get dayInProgress => 'En cours';

  @override
  String cycleDoneTitle(String unit) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'Passage',
      'other': 'Cycle',
    });
    return '$_temp0 terminé';
  }

  @override
  String get importing => 'Importation…';

  @override
  String get importNotAnExport => 'Ce fichier n’est pas un export SoreToday.';

  @override
  String get importFailed => 'L’importation a échoué. Rien n’a changé.';

  @override
  String importDone(String program, int workouts, int sets, int notes) {
    return '« $program » importé : $workouts séances, $sets séries, $notes notes';
  }

  @override
  String get loadFailed =>
      'Un problème est survenu au chargement de tes données.';

  @override
  String get retry => 'Réessayer';

  @override
  String get plateChangeSettings => 'Changer les barres et les disques';

  @override
  String get settingsDataResultRoutines => 'Routines';

  @override
  String get settingsDataResultGyms => 'Salles';

  @override
  String warmupCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count échauffements',
      one: '$count échauffement',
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
      other: '$count séries',
      one: '$count série',
    );
    return '$_temp0';
  }

  @override
  String rirTarget(String rir) {
    return 'RIR $rir';
  }

  @override
  String get setTypeWarmup => 'Échauffement';

  @override
  String get setTypeDrop => 'Drop set';

  @override
  String get setTypePartial => 'Partielles';

  @override
  String get setTypeHold => 'Maintien';

  @override
  String get setTypeMyoRep => 'Myo-reps';

  @override
  String get setTypeExtension => 'Extension';

  @override
  String ruleTipUp(String step, int reps) {
    return '+$step : toutes les séries à $reps';
  }

  @override
  String ruleTipDoubleUp(String step, int reps) {
    return '+$step : dernière série à $reps reps';
  }

  @override
  String get ruleTipClimb => 'même poids, une rep de plus';

  @override
  String ruleTipHold(int misses, int limit) {
    return 'reps manquées, on recommence ($misses sur $limit)';
  }

  @override
  String ruleTipReset(int misses) {
    String _temp0 = intl.Intl.pluralLogic(
      misses,
      locale: localeName,
      other: '$misses échecs d’affilée',
      one: 'reps manquées',
    );
    return 'retour à −10 % : $_temp0';
  }

  @override
  String ruleTipRepsUp(int reps) {
    return '+1 rep : toutes les séries à $reps';
  }

  @override
  String ruleTipRepsHold(int reps) {
    return 'on recommence, chaque série à $reps';
  }

  @override
  String ruleTipTimeUp(int seconds) {
    return '+$seconds s : toutes les séries tenues';
  }

  @override
  String get ruleTipTimeHold => 'une série trop courte, on recommence';

  @override
  String ruleTipTimeReset(int misses) {
    return 'retour à −10 % : $misses échecs d’affilée';
  }

  @override
  String ruleRepsTarget(int reps) {
    return '$reps reps';
  }

  @override
  String get ruleLabel => 'Progression';

  @override
  String get ruleSheetTitle => 'Règle de progression';

  @override
  String get ruleRoutineHint =>
      'Pour tous les exercices ici ; chacun peut suivre la sienne.';

  @override
  String get ruleNone => 'Conseils classiques';

  @override
  String get ruleNoneHelp =>
      'Un conseil à chaque série : prochains poids et reps d’après tes meilleures séries, comme dans SoreToday.';

  @override
  String get ruleLinear => 'Linéaire';

  @override
  String get ruleLinearHelp =>
      'Toutes les séries atteignent la cible : un cran plus lourd la prochaine fois.';

  @override
  String get ruleDouble => 'Double progression';

  @override
  String get ruleDoubleHelp =>
      'Monte dans la plage de reps, puis ajoute du poids et repars du bas.';

  @override
  String get ruleGreyskull => 'Greyskull LP';

  @override
  String get ruleGreyskullHelp =>
      'Dernière série au max ; 10 reps ou plus comptent pour deux crans, un échec −10 %.';

  @override
  String get ruleTime => 'Ajouter du temps';

  @override
  String get ruleTimeHelp =>
      'Toutes les séries tenues jusqu’au bout : 5 s de plus la prochaine fois.';

  @override
  String ruleInheritRoutine(String rule) {
    return 'Comme la routine : $rule';
  }

  @override
  String ruleInheritDay(String rule) {
    return 'Comme le jour : $rule';
  }

  @override
  String get ruleInheritHelp =>
      'Suit la règle définie pour tous les exercices.';

  @override
  String get ormTitle => '1RM estimé';

  @override
  String ormFrom(String weight, int reps, String date) {
    return 'd’après $weight × $reps · $date';
  }

  @override
  String get ormNone => 'Aucune série de 12 reps ou moins.';

  @override
  String get ormCap => 'Pas d’estimation au-delà de 12 reps.';

  @override
  String get ormCalculator => 'Calculateur';

  @override
  String ormWeight(String unit) {
    return 'Poids ($unit)';
  }

  @override
  String get ormReps => 'Reps';

  @override
  String ormResult(String weight) {
    return '1RM ≈ $weight';
  }

  @override
  String get ormTable => 'Charges de 1 à 12 reps';

  @override
  String ormRepsShort(int reps) {
    return '$reps×';
  }

  @override
  String get tipApply => 'Utiliser cette suggestion';

  @override
  String tipWarmup(int percent) {
    return '$percent % du poids de travail';
  }

  @override
  String get tipWarmupHistory => 'ton dernier échauffement';

  @override
  String get tipWarmupHistoryScaled => 'ton échauffement, adapté au jour';

  @override
  String get tipWarmupAdjusted => 'suit ton échauffement';

  @override
  String get tipHistoryIncrease => 'haut de la plage la dernière fois';

  @override
  String get tipHistoryDecrease => 'sous la plage la dernière fois';

  @override
  String tipAimHigher(int reps) {
    String _temp0 = intl.Intl.pluralLogic(
      reps,
      locale: localeName,
      other: 'plus de $reps reps',
      one: 'plus de $reps rep',
    );
    return '$_temp0';
  }

  @override
  String get tipSynced => 'pareil sur chaque série';

  @override
  String get tipSessionIncrease => 'dernière série légère';

  @override
  String get tipSessionTopHit => 'haut de la plage atteint';

  @override
  String get tipSessionCarry => 'comme ta dernière série';

  @override
  String get tipSessionDecrease => 'dernière série sous la cible';

  @override
  String get tipWarmupIncrease => 'bons échauffements aujourd’hui';

  @override
  String get tipWarmupDecrease => 'échauffements plus légers aujourd’hui';

  @override
  String get tipWarmupBased => 'd’après les échauffements du jour';

  @override
  String tipDeload(int percent) {
    return 'deload, $percent % de l’habituel';
  }

  @override
  String get tipReadinessHold => 'gardé selon ta Forme';

  @override
  String get tipReadinessLighter => 'plus léger aujourd’hui';

  @override
  String tipPercent(String percent, String max) {
    return '$percent % de ton max de $max';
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
    return '$percent % de $exercise';
  }

  @override
  String get tipAfterBreak => 'retour de coupure';

  @override
  String tipDerived(int percent) {
    return '$percent % de la série de travail';
  }

  @override
  String get tipDerivedSame => 'comme la série de travail';

  @override
  String tipDeloadBanner(String rir) {
    return 'Deload · RIR $rir ou plus. Va plus léger aujourd’hui.';
  }

  @override
  String tipBreakBanner(int days) {
    return '$days jours depuis ta dernière séance. N’ajoute pas encore de poids.';
  }

  @override
  String get tipReferenceUse => 'Prendre comme nouvelle référence';

  @override
  String get tipReferenceUndo => 'Nouvelle référence · Annuler';

  @override
  String get tipReferenceTitle =>
      'Prendre aujourd’hui comme nouvelle référence ?';

  @override
  String tipReferenceBody(String exercise) {
    return 'Les conseils pour « $exercise » partiront de la séance d’aujourd’hui. Tes anciens résultats restent dans l’historique.';
  }

  @override
  String get tipReferenceConfirm => 'Utiliser';

  @override
  String get weeklyProgressTitle => 'Par rapport à la semaine dernière';

  @override
  String weeklyProgressBody(
    int previousWeek,
    String previousWeight,
    int week,
    String weight,
    String change,
  ) {
    return 'Dernière série de travail, même jour :\nSemaine $previousWeek : $previousWeight\nSemaine $week : $weight\nÉcart : $change';
  }

  @override
  String get refTitle => 'Référence de progression';

  @override
  String get refAll =>
      'Toutes tes séances comptent pour les conseils et les valeurs affichées dans les séries vides.';

  @override
  String refFrom(String date) {
    return 'Compte à partir de cette séance : $date. Les séances d’avant n’entrent pas dans les conseils ni dans les valeurs affichées dans les séries vides ; elles restent dans l’historique.';
  }

  @override
  String get refClear => 'Tout compter';

  @override
  String get refMove => 'Déplacer';

  @override
  String get refChoose => 'Choisir la séance';

  @override
  String get refPickTitle => 'Compter à partir de quelle séance ?';

  @override
  String get refPickHint =>
      'Cette séance et les suivantes comptent ; celles d’avant sont ignorées.';

  @override
  String get plateButton => 'Disques';

  @override
  String get plateTitle => 'Disques';

  @override
  String get plateEzBar => 'Barre EZ';

  @override
  String get plateSmithBar => 'Barre de Smith machine';

  @override
  String get plateTrapBar => 'Trap bar';

  @override
  String get plateNoBar => 'Sans barre';

  @override
  String plateSum(String bar, String side) {
    return '$bar + $side par côté';
  }

  @override
  String get platePerSide => 'Par côté';

  @override
  String get platePerSideDumbbell => 'Par côté de l’haltère';

  @override
  String get plateNone => 'Pas de disques, juste la barre.';

  @override
  String plateCount(int count, String plate) {
    return '$count × $plate';
  }

  @override
  String plateNotExact(String weight) {
    return 'Impossible de charger $weight avec tes disques.';
  }

  @override
  String plateUnderBar(String weight) {
    return '$weight, c’est moins que la barre à vide.';
  }

  @override
  String plateUse(String weight) {
    return 'Utiliser $weight';
  }

  @override
  String workoutProgress(int done, int total) {
    return '$done/$total séries';
  }

  @override
  String get workoutMenu => 'Actions de la séance';

  @override
  String get workoutEmpty => 'Rien n’est prévu pour cette séance.';

  @override
  String get workoutGone => 'Cette séance n’existe plus.';

  @override
  String get resetWorkout => 'Réinitialiser la séance';

  @override
  String get resetWorkoutTitle => 'Reprendre cette séance du début ?';

  @override
  String get resetWorkoutBody =>
      'Tout ce qui y est noté, passé ou remplacé sera retiré.';

  @override
  String get summaryTitle => 'Résumé';

  @override
  String get summaryDuration => 'Temps';

  @override
  String get summaryVolume => 'Volume';

  @override
  String get summaryExercises => 'Exercices';

  @override
  String get summarySets => 'Séries';

  @override
  String summaryRecords(String names) {
    return 'Nouveau record : $names';
  }

  @override
  String get sheetCancel => 'Annuler';

  @override
  String get sheetSave => 'Enregistrer';

  @override
  String get sheetDone => 'OK';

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
  String get badgeSkipped => 'Passé';

  @override
  String get badgeCompleted => 'Terminé';

  @override
  String get supersetGroupLabel => 'Superset';

  @override
  String supersetWithRest(String rest) {
    return 'Superset · repos $rest après le tour';
  }

  @override
  String get exerciseMenu => 'Actions de l’exercice';

  @override
  String get actionSwap => 'Remplacer';

  @override
  String get actionEquipmentTaken => 'Équipement occupé';

  @override
  String takenTitle(String equipment) {
    return 'Occupé : $equipment';
  }

  @override
  String takenSetsToDo(String name, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$name · $count séries à faire',
      one: '$name · $count série à faire',
    );
    return '$_temp0';
  }

  @override
  String get takenLater => 'Plus tard dans cette séance';

  @override
  String takenDoFirst(String name) {
    return 'Faire « $name » d’abord';
  }

  @override
  String takenThenBack(String name) {
    return 'Puis retour à « $name »';
  }

  @override
  String get takenInstead => 'Autre chose maintenant';

  @override
  String takenLastTime(String set) {
    return 'la dernière fois $set';
  }

  @override
  String get takenNotDone => 'pas encore fait';

  @override
  String get takenSwapped => 'Remplacé pour cette séance';

  @override
  String takenMoved(String name, String first) {
    return '« $name » passe après « $first »';
  }

  @override
  String get actionLogging => 'Comment les séries sont notées';

  @override
  String get actionEditSets => 'Modifier les séries';

  @override
  String get editScopeTitle => 'Garder ce changement pour';

  @override
  String get editScopeToday => 'Aujourd’hui seulement';

  @override
  String get editScopeRoutine => 'Aujourd’hui et la routine';

  @override
  String get editScopeProgram =>
      'Aujourd’hui et les prochaines séances du programme';

  @override
  String get editScopeProgramDetail =>
      'Les semaines suivantes gardent leurs séries prévues. Un RIR visé modifié bouge du même écart chaque semaine ; les autres changements s’appliquent là où la semaine prévoyait la même chose qu’aujourd’hui.';

  @override
  String get actionAddNote => 'Ajouter une note';

  @override
  String get actionVideo => 'Vidéo';

  @override
  String get actionExerciseHistory => 'Historique';

  @override
  String get actionSkip => 'Passer';

  @override
  String get skipExercise => 'Passer l’exercice';

  @override
  String get actionUnskip => 'Le faire quand même';

  @override
  String get actionCompleteExercise => 'Terminer l’exercice';

  @override
  String get actionReopenExercise => 'Rouvrir l’exercice';

  @override
  String get actionResetExercise => 'Réinitialiser';

  @override
  String get resetExerciseTitle => 'Réinitialiser cet exercice ?';

  @override
  String get resetExerciseBody =>
      'Ses séries validées dans cette séance seront retirées.';

  @override
  String get actionRemoveFromWorkout => 'Retirer de la séance';

  @override
  String removeExerciseTitle(String name) {
    return 'Retirer « $name » ?';
  }

  @override
  String removeExerciseBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count séries validées seront perdues.',
      one: '$count série validée sera perdue.',
    );
    return '$_temp0 Le programme garde l’exercice.';
  }

  @override
  String get sectionWarmup => 'Échauffement';

  @override
  String get sectionWorking => 'Séries de travail';

  @override
  String get addSet => 'Ajouter une série';

  @override
  String get removeSet => 'Retirer la série';

  @override
  String get removeSetSwipe => 'Retirer';

  @override
  String get duplicateSetSwipe => 'Dupliquer';

  @override
  String get setRemoved => 'Série retirée';

  @override
  String get nextExercise => 'Exercice suivant';

  @override
  String startRest(String time) {
    return 'Repos $time';
  }

  @override
  String restTaken(String time) {
    return 'repos pris $time';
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
    return '$change de poids';
  }

  @override
  String holdSecondsIn(int seconds, String position) {
    return 'maintien $seconds s, $position';
  }

  @override
  String tempoHint(String tempo) {
    return 'tempo $tempo';
  }

  @override
  String get effortLight => 'léger';

  @override
  String get effortModerate => 'modéré';

  @override
  String get effortHeavy => 'lourd';

  @override
  String get romPartialStretched => 'partielles en position étirée';

  @override
  String get romPartialShortened => 'partielles en contraction';

  @override
  String get romFull => 'amplitude complète';

  @override
  String get positionStretched => 'étirée';

  @override
  String get positionContracted => 'contractée';

  @override
  String get notesPill => 'Notes';

  @override
  String notesCount(int count) {
    return 'Notes · $count';
  }

  @override
  String get notesTitle => 'Notes';

  @override
  String get notesEmpty => 'Aucune note sur cet exercice.';

  @override
  String notePosition(int cycle, int week) {
    return 'cycle $cycle, semaine $week';
  }

  @override
  String get noteEdited => 'modifiée';

  @override
  String get editNote => 'Modifier la note';

  @override
  String get deleteNote => 'Supprimer la note';

  @override
  String get deleteNoteTitle => 'Supprimer cette note ?';

  @override
  String get deleteNoteBody => 'Impossible de la récupérer ensuite.';

  @override
  String get noteHint => 'Tes sensations, un réglage de machine à retenir…';

  @override
  String get alternativesPill => 'Alternatives';

  @override
  String get alternativesTitle => 'Remplacer l’exercice';

  @override
  String alternativesFor(String name) {
    return 'À la place de « $name »';
  }

  @override
  String get alternativeCurrent => 'Actuel';

  @override
  String get alternativeOriginal => 'Programme';

  @override
  String get alternativesEmpty =>
      'Le plan n’a pas d’alternative pour cet exercice.';

  @override
  String get swapThisWorkout => 'Cette séance';

  @override
  String get swapFromNowOn => 'À partir de maintenant';

  @override
  String get customExercise => 'Exercice perso';

  @override
  String get inputWeight => 'Poids';

  @override
  String get restKindSet => 'Repos';

  @override
  String get restKindWarmup => 'Repos d’échauffement';

  @override
  String get restAlertsTitle => 'Alertes du minuteur de repos';

  @override
  String get restAlertsBody =>
      'Reçois une notification à la fin de ton repos, même avec l’app en arrière-plan.';

  @override
  String get restAlertsLater => 'Pas maintenant';

  @override
  String get restAlertsAllow => 'Activer';

  @override
  String get restKindSuperset => 'Repos du superset';

  @override
  String get restShorter => '−15 s';

  @override
  String get restLonger => '+15 s';

  @override
  String get restSkip => 'Passer';

  @override
  String get restMinimise => 'Réduire le minuteur';

  @override
  String get restExpand => 'Afficher le minuteur';

  @override
  String get restOverTitle => 'Repos terminé';

  @override
  String get restRunningTitle => 'Repos en cours';

  @override
  String get restRunningBody => 'Le minuteur sonne à la fin du repos.';

  @override
  String get restOverBody => 'Place à la série suivante.';

  @override
  String restOverBodyFor(String name) {
    return 'Série suivante : $name';
  }

  @override
  String get finishWorkout => 'Terminer la séance';

  @override
  String get workoutFinished => 'Séance terminée';

  @override
  String get reopenWorkout => 'Rouvrir';

  @override
  String get workoutEdit => 'Modifier';

  @override
  String get workoutEditing => 'Modification';

  @override
  String get workoutEditDone => 'OK';

  @override
  String get workoutTimesAction => 'Date et heure';

  @override
  String get workoutTimesTitle => 'Date et durée';

  @override
  String get workoutTimesHint =>
      'Les séries suivent la séance. L’historique, les records et les conseils la comptent à la nouvelle date.';

  @override
  String get workoutTimesDay => 'Jour';

  @override
  String get workoutTimesStart => 'Début';

  @override
  String get workoutTimesDuration => 'Durée';

  @override
  String get workoutTimesShorter => '5 minutes de moins';

  @override
  String get workoutTimesLonger => '5 minutes de plus';

  @override
  String workoutTimesMinutes(int minutes) {
    return '$minutes min';
  }

  @override
  String get freeWorkout => 'Séance';

  @override
  String get columnSet => 'Série';

  @override
  String get columnTarget => 'Cible';

  @override
  String get columnLastTime => 'Dernière fois';

  @override
  String get columnPlan => 'Cible · avant';

  @override
  String get columnWeight => 'kg';

  @override
  String get columnWeightText => 'Charge';

  @override
  String columnAddedWeight(String unit) {
    return '+$unit';
  }

  @override
  String get bodyweightLoad => 'PDC';

  @override
  String bodyweightPlus(String load) {
    return 'PDC +$load';
  }

  @override
  String get columnReps => 'Reps';

  @override
  String get columnSeconds => 'Sec';

  @override
  String get columnRir => 'RIR';

  @override
  String lastTime(String date) {
    return 'Dernière fois · $date';
  }

  @override
  String lastTimeAt(String date, int week) {
    return 'Dernière fois · $date · semaine $week';
  }

  @override
  String get firstTime => 'Première fois sur cet exercice';

  @override
  String previousSet(String value) {
    return 'avant $value';
  }

  @override
  String restLabel(String rest) {
    return 'Repos $rest';
  }

  @override
  String yourNote(String date) {
    return 'Ta note · $date';
  }

  @override
  String get outsidePlan => 'Hors plan';

  @override
  String get logSet => 'Valider la série';

  @override
  String get unlogSet => 'Annuler la série';

  @override
  String holdSeconds(int seconds) {
    return 'maintien $seconds s';
  }

  @override
  String get unknownExercise => 'Exercice inconnu';

  @override
  String get extRowTitle => 'Importer depuis une autre app';

  @override
  String get extRowHint =>
      'Hevy, Strong, FitNotes, Fitbod, un CSV de Sore Today ou l’ancienne app SoreToday';

  @override
  String extPreviewTitle(String app) {
    return 'Importer depuis $app';
  }

  @override
  String extPreviewIntro(String app) {
    return 'Rien n’est encore enregistré. Vérifie ce qui arrive, puis importe. Les séances arrivent hors programme, sous leur nom dans $app.';
  }

  @override
  String get extGroupContents => 'Ce qui arrive';

  @override
  String get extWorkouts => 'Séances';

  @override
  String get extSets => 'Séries';

  @override
  String get extDates => 'Dates';

  @override
  String extDateRange(String from, String to) {
    return '$from – $to';
  }

  @override
  String get extMatched => 'Exercices reconnus';

  @override
  String get extCreated => 'Nouveaux exercices perso';

  @override
  String get extWalksGroup => 'Marches';

  @override
  String get extWalks => 'Inclure les marches';

  @override
  String extWalksHint(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count séances du fichier ne sont que des marches.',
      one: '$count séance du fichier n’est qu’une marche.',
    );
    return '$_temp0';
  }

  @override
  String get extUnitGroup => 'Unité de poids';

  @override
  String get extUnitHint =>
      'Le fichier ne dit pas dans quelle unité sont ses poids. Choisis celle dans laquelle ils ont été notés.';

  @override
  String get extUnitKg => 'kg';

  @override
  String get extUnitLb => 'lb';

  @override
  String extDistanceNote(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count séries perdent leur distance',
      one: '$count série perd sa distance',
    );
    return 'Cette app ne garde pas encore les distances : $_temp0. Le poids, les reps et le temps sont importés.';
  }

  @override
  String extSkippedNote(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count lignes n’ont',
      one: '$count ligne n’a',
    );
    return '$_temp0 pas de date, pas d’exercice ou aucune mesure : non importé.';
  }

  @override
  String extUnmatchedGroup(int count) {
    return 'Absents de la bibliothèque ($count)';
  }

  @override
  String get extUnmatchedBody =>
      'Chacun devient un exercice perso. Si tu sais de quel exercice il s’agit, choisis-le à la place.';

  @override
  String get extBecomesOwn => 'nouvel exercice perso';

  @override
  String extPickedAs(String name) {
    return 'comme « $name »';
  }

  @override
  String get extPick => 'Choisir';

  @override
  String get extUnpick => 'Garder comme exercice perso';

  @override
  String extImportButton(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Importer $count séances',
      one: 'Importer $count séance',
    );
    return '$_temp0';
  }

  @override
  String extDoneBody(String app) {
    return 'Ton historique $app est dans ton journal.';
  }

  @override
  String get extAdded => 'Nouvelles séances';

  @override
  String get extUpdated => 'Déjà là, mises à jour';

  @override
  String get extNewExercises => 'Nouveaux exercices';

  @override
  String get extErrorTitle => 'Impossible d’importer ce fichier';

  @override
  String extErrorMissingColumn(String app, String column) {
    return 'Ce n’est pas un export $app : la colonne « $column » manque.';
  }

  @override
  String extErrorLooksLike(String other) {
    return 'On dirait un export de $other. Choisis plutôt $other.';
  }

  @override
  String extErrorEmpty(String app) {
    return 'Le fichier est vide. Exporte à nouveau ton historique depuis $app.';
  }

  @override
  String extErrorNoSets(String app) {
    return 'Aucune ligne de cet export $app n’est une série avec une date, un exercice et une mesure.';
  }

  @override
  String extErrorUnreadable(String app) {
    return 'Impossible de lire le fichier. Choisis le fichier CSV exporté depuis $app.';
  }

  @override
  String get extErrorAgain => 'Choisir un autre fichier';

  @override
  String get extErrorClose => 'Fermer';

  @override
  String get extSaveFailed =>
      'Impossible d’importer les séances. Rien n’a changé.';

  @override
  String get shareMenu => 'Plus';

  @override
  String get shareAction => 'Partager';

  @override
  String get shareRoutines => 'Partager des routines…';

  @override
  String get shareProgram => 'Partager le programme';

  @override
  String get shareImport => 'Importer un fichier de plan';

  @override
  String get shareChooseRoutines => 'Quelles routines ?';

  @override
  String shareChooseButton(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Partager $count routines',
      one: 'Partager $count routine',
      zero: 'Choisis des routines',
    );
    return '$_temp0';
  }

  @override
  String get shareFailed => 'Impossible de partager le fichier de plan';

  @override
  String shareImportTitle(String name) {
    return 'Importer « $name »';
  }

  @override
  String get shareImportTitlePlain => 'Importer ce plan';

  @override
  String shareRoutineCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count routines',
      one: '$count routine',
    );
    return '$_temp0';
  }

  @override
  String shareProgramCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count programmes',
      one: '$count programme',
    );
    return '$_temp0';
  }

  @override
  String get shareImportBody =>
      'Une routine ou un programme que tu as déjà grâce à ce fichier est mis à jour, le reste est ajouté. Rien d’autre ne change, et aucune séance n’est incluse.';

  @override
  String get shareImportButton => 'Importer';

  @override
  String shareImported(int added, int updated) {
    return 'Plan importé : $added en plus, $updated mis à jour';
  }

  @override
  String get shareNotAPlan => 'Ce n’est pas un fichier de plan Sore Today';

  @override
  String get shareIsBackup =>
      'C’est une sauvegarde complète. Restaure-la dans Réglages → Données.';

  @override
  String get shareNewer =>
      'Ce plan vient d’une version plus récente de l’app. Mets d’abord l’app à jour.';

  @override
  String get shareDamaged => 'Le fichier de plan est endommagé et illisible';

  @override
  String get shareReadFailed => 'Impossible de lire le fichier';

  @override
  String get shareCardTitle => 'Partager la séance';

  @override
  String get shareCardSquare => 'Carré';

  @override
  String get shareCardStory => 'Story';

  @override
  String get shareCardLight => 'Clair';

  @override
  String get shareCardDark => 'Sombre';

  @override
  String get shareCardHideWeights => 'Masquer les poids';

  @override
  String get shareCardHideBodyWeight => 'Masquer le poids du corps';

  @override
  String get shareCardFailed => 'Impossible de partager l’image';

  @override
  String shareCardBodyWeight(String weight) {
    return 'Poids du corps $weight';
  }

  @override
  String shareCardSets(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count séries',
      one: '$count série',
    );
    return '$_temp0';
  }

  @override
  String shareCardMore(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '+$count autres exercices',
      one: '+$count autre exercice',
    );
    return '$_temp0';
  }

  @override
  String get shareCardImageLabel => 'Image de la séance';

  @override
  String get gymSettingsGroup => 'Salle';

  @override
  String get gymSettingsTitle => 'Salles et équipement';

  @override
  String get gymSettingsNone =>
      'Aucune salle définie : tous les exercices sont proposés';

  @override
  String gymEquipmentCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count équipements',
      one: '$count équipement',
      zero: 'Poids du corps seulement',
    );
    return '$_temp0';
  }

  @override
  String get gymListTitle => 'Salles';

  @override
  String get gymListIntro =>
      'Coche ce qu’il y a dans ta salle. Les exercices sans l’équipement voulu ne t’encombrent plus.';

  @override
  String get gymListEmptyTitle => 'Aucune salle';

  @override
  String get gymListEmptyBody =>
      'Ajoute l’endroit où tu t’entraînes et coche son équipement.';

  @override
  String get gymAdd => 'Ajouter une salle';

  @override
  String get gymActive => 'Entraînement ici';

  @override
  String gymSetActive(String name) {
    return 'S’entraîner à « $name »';
  }

  @override
  String get gymNone => 'Aucune salle';

  @override
  String get gymNoneHint => 'Tous les exercices sont proposés';

  @override
  String get gymNew => 'Nouvelle salle';

  @override
  String get gymEdit => 'Modifier la salle';

  @override
  String get gymName => 'Nom';

  @override
  String get gymNameHint => 'Maison, salle de sport…';

  @override
  String get gymDefaultName => 'Ma salle';

  @override
  String get gymPresets => 'Partir de';

  @override
  String get gymPresetCommercial => 'Grande salle';

  @override
  String get gymPresetCommercialHint => 'Tout';

  @override
  String get gymPresetHome => 'Maison';

  @override
  String get gymPresetHomeHint => 'Haltères et un banc';

  @override
  String get gymPresetBodyweight => 'Poids du corps';

  @override
  String get gymPresetBodyweightHint => 'Aucun équipement';

  @override
  String get gymEquipment => 'Équipement';

  @override
  String gymSelectedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count sélections',
      one: '$count sélection',
      zero: 'Aucune sélection',
    );
    return '$_temp0';
  }

  @override
  String get gymSummaryEmpty =>
      'Rien de sélectionné, donc seuls les exercices au poids du corps conviennent. Coche ci-dessous ce qu’a cette salle.';

  @override
  String gymSummaryShowAll(int count) {
    return 'Tout voir ($count)';
  }

  @override
  String get gymSummaryShowLess => 'Voir moins';

  @override
  String gymSummaryMore(int count) {
    return '+$count de plus';
  }

  @override
  String get gymGroupFreeWeights => 'Poids libres';

  @override
  String get gymGroupMachines => 'Machines et poulies';

  @override
  String get gymGroupBodyweight => 'Poids du corps';

  @override
  String get gymGroupAccessories => 'Accessoires';

  @override
  String gymGroupCount(int selected, int total) {
    return '$selected sur $total';
  }

  @override
  String get gymSelectAll => 'Tout sélectionner';

  @override
  String get gymSelectNone => 'Effacer';

  @override
  String get gymCategoryFreeWeights => 'Poids libres';

  @override
  String get gymCategoryBenchesRacks => 'Bancs et racks';

  @override
  String get gymCategoryCable => 'Poulies';

  @override
  String get gymCategoryMachines => 'Machines';

  @override
  String get gymCategoryBandsSuspension => 'Élastiques et suspension';

  @override
  String get gymCategoryCardio => 'Cardio';

  @override
  String get gymCategoryAccessories => 'Accessoires';

  @override
  String get gymPresetHotel => 'Hôtel';

  @override
  String get gymPresetHotelHint => 'Haltères légers et cardio';

  @override
  String get gymPresetOutdoors => 'Extérieur';

  @override
  String get gymPresetOutdoorsHint => 'Barres dans un parc';

  @override
  String get gymSearchHint => 'Chercher un équipement';

  @override
  String gymSearchNone(String query) {
    return 'Aucun équipement ne correspond à « $query ».';
  }

  @override
  String get gymWeights => 'Poids';

  @override
  String get gymWeightsHint =>
      'Les poids de cette salle, pour que les suggestions s’y arrondissent.';

  @override
  String get gymWeightDumbbells => 'Haltères';

  @override
  String get gymWeightKettlebells => 'Kettlebells';

  @override
  String get gymWeightPlates => 'Barre et disques';

  @override
  String get gymWeightStack => 'Piles des machines';

  @override
  String get gymWeightsUsual => 'Jeu habituel';

  @override
  String gymWeightsSummary(int count, String from, String to) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count poids',
      one: '$count poids',
    );
    return '$_temp0 · $from–$to';
  }

  @override
  String get gymWeightsPick => 'Touche les poids de cette salle.';

  @override
  String get gymWeightsUseUsual => 'Utiliser le jeu habituel';

  @override
  String get gymWeightsDone => 'OK';

  @override
  String get gymPlatesFromSettings => 'Comme dans Réglages';

  @override
  String get gymPlatesOwn => 'Cette salle a sa propre barre et ses disques';

  @override
  String get gymPlatesOwnHint =>
      'Sinon, ce sont les barres et disques des Réglages.';

  @override
  String get gymPlatesBar => 'Barre';

  @override
  String get gymPlatesSizes => 'Disques';

  @override
  String get gymStackFrom => 'Le plus léger';

  @override
  String get gymStackTo => 'Le plus lourd';

  @override
  String get gymStackStep => 'Pas';

  @override
  String gymStackSummary(String from, String to, String step) {
    return '$from–$to, par pas de $step';
  }

  @override
  String get gymChipNone => 'Aucune salle';

  @override
  String gymChipLabel(String name) {
    return 'Entraînement à « $name ». Changer de salle';
  }

  @override
  String get gymSwitchTitle => 'Où t’entraînes-tu ?';

  @override
  String get gymManage => 'Gérer les salles';

  @override
  String get gymNote => 'Note';

  @override
  String get gymNoteHint => 'Horaires, ce qui manque…';

  @override
  String get gymMore => 'Plus';

  @override
  String get gymDuplicate => 'Dupliquer';

  @override
  String gymCopyName(String name) {
    return '$name (copie)';
  }

  @override
  String get gymDelete => 'Supprimer la salle';

  @override
  String gymDeleteTitle(String name) {
    return 'Supprimer « $name » ?';
  }

  @override
  String get gymDeleteBody =>
      'Tes séances restent. Seules la salle et sa liste d’équipement disparaissent.';

  @override
  String gymFilterOn(String name) {
    return 'Seulement ce que permet « $name »';
  }

  @override
  String gymFilterHidden(int count, String name) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count autres hors de « $name »',
      one: '$count autre hors de « $name »',
    );
    return '$_temp0';
  }

  @override
  String get gymFilterShowAll => 'Voir tous les exercices';

  @override
  String gymMissing(String name, String equipment) {
    return 'Absent de « $name » : $equipment.';
  }

  @override
  String gymSuggested(String name) {
    return 'Possible à « $name »';
  }

  @override
  String get gymSuggestedAny => 'Même muscle';

  @override
  String get gymSuggestedNone => 'Rien n’est possible ici pour ce muscle.';

  @override
  String get gymChooseFromLibrary => 'Choisir dans la bibliothèque';

  @override
  String get gymTrainedBefore => 'Déjà fait';

  @override
  String get recTitle => 'Récupération';

  @override
  String get recAllFresh => 'Tout est reposé';

  @override
  String get recAllFreshBody =>
      'Entraîne-toi et la carte montre ce qui a besoin de repos.';

  @override
  String get recFront => 'Face';

  @override
  String get recBack => 'Dos';

  @override
  String get recLegendTired => 'Fatigué';

  @override
  String get recLegendFresh => 'Reposé';

  @override
  String get recFresh => 'Reposé';

  @override
  String recReadyIn(String time) {
    return 'reposé dans $time';
  }

  @override
  String recDaysHours(int days, int hours) {
    return '$days j $hours h';
  }

  @override
  String recDays(int days) {
    return '$days j';
  }

  @override
  String recHours(int hours) {
    return '$hours h';
  }

  @override
  String get recUnderHour => 'moins de 1 h';

  @override
  String recPercent(int percent) {
    return '$percent %';
  }

  @override
  String get recReady => 'Prêts pour l’entraînement';

  @override
  String get recResting => 'Besoin de repos';

  @override
  String recCardFresh(String muscles) {
    return 'Reposés : $muscles';
  }

  @override
  String recCardTired(String muscles) {
    return 'En récupération : $muscles';
  }

  @override
  String get recOpenMap => 'Carte de récupération';

  @override
  String get recGenerate => 'Générer une séance';

  @override
  String get recGenerateHint => 'Selon ce qui est reposé et ce qu’a ta salle';

  @override
  String get recHowTitle => 'Comment c’est estimé';

  @override
  String get recHowBody =>
      'Les séries dures fatiguent pleinement le muscle ciblé et en partie ceux qui l’aident. Les petits muscles récupèrent en deux jours environ, les grands en quatre au plus.';

  @override
  String get genGym => 'Salle';

  @override
  String get genGymNone => 'Aucune salle : tous les exercices';

  @override
  String get genManageGyms => 'Gérer les salles';

  @override
  String get genMinutes => 'Temps';

  @override
  String get genFocusAuto => 'Auto';

  @override
  String get genFocusFullBody => 'Corps entier';

  @override
  String get genFocusUpper => 'Haut';

  @override
  String get genFocusLower => 'Bas';

  @override
  String get genFocusPush => 'Push';

  @override
  String get genFocusPull => 'Pull';

  @override
  String get genFocusLegs => 'Jambes';

  @override
  String get genRirHint =>
      'Les séries de travail indiquent combien de reps garder en réserve';

  @override
  String genAutoPicked(String focus) {
    return 'Choix auto : $focus, le plus reposé aujourd’hui';
  }

  @override
  String genSets(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count séries',
      one: '$count série',
    );
    return '$_temp0';
  }

  @override
  String genAbout(int minutes) {
    return 'environ $minutes min';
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
      other: '$count échauffements',
      one: '$count échauffement',
    );
    return '$_temp0';
  }

  @override
  String get genReplace => 'Remplacer';

  @override
  String get genRemove => 'Retirer';

  @override
  String genReplaceTitle(String name) {
    return 'Remplacer « $name »';
  }

  @override
  String get genShuffle => 'Mélanger';

  @override
  String get genStart => 'Commencer la séance';

  @override
  String get genStartFailed => 'Impossible de commencer la séance';

  @override
  String get genEmptyTitle => 'Rien à proposer';

  @override
  String get genEmptyBody =>
      'Cette salle n’a pas l’équipement pour cette zone. Essaie une autre salle ou une autre zone.';

  @override
  String genWorkoutName(String focus) {
    return '$focus · générée';
  }

  @override
  String get settingsGroupAppearance => 'Apparence';

  @override
  String get settingsGroupUnits => 'Unités';

  @override
  String get settingsGroupTimer => 'Minuteur de repos';

  @override
  String get settingsGroupWorkout => 'Séance';

  @override
  String get settingsGroupPlates => 'Calcul des disques';

  @override
  String get settingsGroupProgram => 'Programme';

  @override
  String get settingsGroupData => 'Données';

  @override
  String get settingsGroupAccount => 'Compte';

  @override
  String get settingsGroupAbout => 'À propos';

  @override
  String get settingsTheme => 'Thème';

  @override
  String get settingsThemeSystem => 'Système';

  @override
  String get settingsThemeLight => 'Clair';

  @override
  String get settingsThemeDark => 'Sombre';

  @override
  String get settingsWeightUnit => 'Unité de poids';

  @override
  String get settingsUnitKg => 'Kilogrammes';

  @override
  String get settingsUnitLb => 'Livres';

  @override
  String get settingsUnitHint =>
      'Les poids sont toujours conservés en kilogrammes et convertis à l’affichage ; changer d’unité ne modifie jamais ton journal.';

  @override
  String get settingsTimerEnabled => 'Minuteur de repos';

  @override
  String get settingsTimerEnabledOn =>
      'Démarre tout seul quand tu valides une série.';

  @override
  String get settingsTimerEnabledOff =>
      'Désactivé. Il ne démarre jamais tout seul.';

  @override
  String get settingsTimerStyle => 'Aspect';

  @override
  String get settingsTimerStyleNormal => 'Carte';

  @override
  String get settingsTimerStyleMini => 'Mini';

  @override
  String get settingsTimerStyleAutomatic => 'Auto';

  @override
  String get settingsTimerStyleNormalHint =>
      'Une carte complète en bas de l’écran.';

  @override
  String get settingsTimerStyleMiniHint => 'Un petit cercle dans le coin.';

  @override
  String get settingsTimerStyleAutomaticHint =>
      'Une carte qui se réduit en cercle après 15 secondes.';

  @override
  String get settingsTimerBeep => 'Son';

  @override
  String get settingsTimerBeepOff => 'Aucun';

  @override
  String get settingsTimerBeepEnd => 'Fin';

  @override
  String get settingsTimerBeepLast5 => '5 s';

  @override
  String get settingsTimerBeepLast10 => '10 s';

  @override
  String get settingsTimerBeepOffHint => 'Aucun son.';

  @override
  String get settingsTimerBeepEndHint => 'Un bip à la fin du repos.';

  @override
  String get settingsTimerBeepLast5Hint =>
      'Des bips pendant les 5 dernières secondes et à la fin. Téléphone verrouillé, seul le bip de fin sonne.';

  @override
  String get settingsTimerBeepLast10Hint =>
      'Des bips pendant les 10 dernières secondes et à la fin. Téléphone verrouillé, seul le bip de fin sonne.';

  @override
  String get settingsTimerLockedSilent => 'Autoriser les notifications';

  @override
  String get settingsTimerLockedSilentHint =>
      'Les notifications sont désactivées : un repos qui se termine téléphone verrouillé ou app en arrière-plan ne fait aucun son.';

  @override
  String get settingsTimerLowersAudio => 'Baisser les autres sons';

  @override
  String get settingsTimerLowersAudioHint =>
      'Baisse la musique ou les podcasts pendant les bips du minuteur.';

  @override
  String get settingsTimerVibration => 'Vibration';

  @override
  String get settingsTimerVibrationHint => 'Vibre à la fin du repos.';

  @override
  String get settingsExtraSets => 'Séries en plus';

  @override
  String get settingsExtraSetsHint =>
      'Ajouter ou retirer des séries de travail pendant une séance.';

  @override
  String get settingsProgressTips => 'Conseils de progression';

  @override
  String get settingsProgressTipsHint =>
      'Suggestions de poids et de reps pour l’échauffement et les séries de travail.';

  @override
  String get settingsPlatesCalculator => 'Calcul des disques';

  @override
  String get settingsPlatesCalculatorHint =>
      'Montre quels disques charger de chaque côté.';

  @override
  String get settingsPlatesConfig => 'Barres et disques';

  @override
  String settingsPlatesSummary(String bar, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count disques',
      one: '$count disque',
    );
    return 'Barre $bar · $_temp0';
  }

  @override
  String settingsPlatesUnitHint(String unit) {
    return 'Tout est ici en $unit. L’unité se change dans Réglages.';
  }

  @override
  String get settingsPlatesGroupBars => 'Barres';

  @override
  String get settingsPlatesBarbell => 'Barre';

  @override
  String get settingsPlatesDumbbell => 'Manche d’haltère';

  @override
  String get settingsPlatesDumbbellHint =>
      'Le manche vide d’un haltère à charger.';

  @override
  String get settingsPlatesOtherBar => 'Autre barre';

  @override
  String get settingsPlatesOtherBarHint => 'Une barre EZ ou une barre courte.';

  @override
  String get settingsPlatesGroupPlates => 'Disques';

  @override
  String get settingsPlatesListHint =>
      'Tous les disques que tu peux charger. Touche-en un pour le retirer.';

  @override
  String get settingsPlatesAdd => 'Ajouter';

  @override
  String get settingsPlatesAddHint => 'Nouveau disque';

  @override
  String get settingsPlatesInvalid => 'Saisis un poids supérieur à zéro.';

  @override
  String get settingsPlatesDuplicate => 'Ce disque est déjà dans la liste.';

  @override
  String settingsPlatesRemove(String plate) {
    return 'Retirer $plate';
  }

  @override
  String get settingsPlatesRestore => 'Rétablir par défaut';

  @override
  String get settingsShowSchedule => 'Calendrier de la semaine';

  @override
  String get settingsShowScheduleHint =>
      'Affiche le calendrier des jours d’entraînement et de repos avec les jours d’une semaine.';

  @override
  String get settingsDataExport => 'Exporter une sauvegarde';

  @override
  String get settingsDataExportHint =>
      'Programmes, exercices, séances, notes, réglages et données de santé dans un seul fichier.';

  @override
  String get settingsAutoBackup => 'Sauvegarde automatique';

  @override
  String settingsAutoBackupOffHint(String store) {
    return 'Désactivée. Après chaque exercice et chaque séance terminés, met à jour un fichier de sauvegarde dans un dossier de ton choix. Elle n’inclut pas les données de santé, la fréquence cardiaque ni les séances de $store ; « Exporter une sauvegarde » les contient.';
  }

  @override
  String settingsAutoBackupOnHint(String folder, String store) {
    return 'Activée. Après chaque exercice et chaque séance terminés, le fichier de sauvegarde dans $folder est mis à jour. Il n’inclut pas les données de santé, la fréquence cardiaque ni les séances de $store.';
  }

  @override
  String settingsAutoBackupLastSaved(String folder, String store, String when) {
    return 'Activée. Après chaque exercice et chaque séance terminés, le fichier de sauvegarde dans $folder est mis à jour. Il n’inclut pas les données de santé, la fréquence cardiaque ni les séances de $store. Dernière : $when.';
  }

  @override
  String settingsAutoBackupFolderLost(String folder) {
    return 'Plus d’accès à $folder. Touche pour choisir à nouveau le dossier.';
  }

  @override
  String settingsAutoBackupFailed(String folder) {
    return 'La dernière sauvegarde dans $folder a échoué. Touche pour réessayer.';
  }

  @override
  String get settingsAutoBackupSomeFolder => 'ton dossier';

  @override
  String get settingsAutoBackupNow => 'Sauvegarder maintenant';

  @override
  String get settingsAutoBackupChangeFolder => 'Choisir un autre dossier';

  @override
  String get settingsAutoBackupTurnOff => 'Désactiver';

  @override
  String settingsAutoBackupTurnedOn(String folder) {
    return 'Les sauvegardes iront dans $folder';
  }

  @override
  String settingsAutoBackupSaved(String folder) {
    return 'Sauvegarde enregistrée dans $folder';
  }

  @override
  String settingsAutoBackupNotSaved(String folder) {
    return 'Impossible d’enregistrer la sauvegarde dans $folder';
  }

  @override
  String get settingsAutoBackupNoFolder => 'Impossible d’ouvrir ce dossier';

  @override
  String get settingsAutoBackupTurnedOff => 'Sauvegarde automatique désactivée';

  @override
  String get settingsDataExportCsv => 'Exporter en CSV';

  @override
  String get settingsDataExportCsvHint =>
      'Séances, poids du corps, mensurations et jours de bien-être en fichiers de tableur.';

  @override
  String get settingsDataExportCsvEmpty => 'Rien à exporter pour l’instant';

  @override
  String get settingsDataImport => 'Importer un fichier';

  @override
  String get settingsDataImportHint =>
      'Une sauvegarde Sore Today ou un export de l’ancienne app SoreToday.';

  @override
  String get settingsDataDeleteHistory =>
      'Supprimer l’historique d’entraînement';

  @override
  String get settingsDataDeleteHistoryHint =>
      'Retire toutes les séances et séries validées.';

  @override
  String get settingsDataDeleteEverything => 'Tout supprimer';

  @override
  String get settingsDataDeleteEverythingHint =>
      'Retire tes plans, séances, poids du corps, mensurations et données de Bien-être. Les réglages restent.';

  @override
  String get settingsDataExportFailed => 'Impossible d’exporter tes données';

  @override
  String get settingsDataImportNotRecognised =>
      'Ce fichier n’est ni une sauvegarde Sore Today ni un export SoreToday';

  @override
  String get settingsDataImportNewer =>
      'Cette sauvegarde vient d’une version plus récente de l’app. Mets l’app à jour et réessaie.';

  @override
  String get settingsDataImportDamaged =>
      'Cette sauvegarde est endommagée et illisible. Rien n’a changé.';

  @override
  String get settingsDataImportFailed =>
      'Impossible d’importer le fichier. Rien n’a changé.';

  @override
  String get settingsDataImportDoneTitle => 'Importation terminée';

  @override
  String get settingsDataImportBackupBody =>
      'La sauvegarde s’ajoute à ce qui est déjà là ; ce que les deux contenaient correspond maintenant à la sauvegarde.';

  @override
  String settingsDataImportLegacyBody(String program) {
    return '« $program » est maintenant le programme que tu suis.';
  }

  @override
  String get settingsDataResultPrograms => 'Programmes';

  @override
  String get settingsDataResultExercises => 'Exercices';

  @override
  String get settingsDataResultWorkouts => 'Séances';

  @override
  String get settingsDataResultSets => 'Séries';

  @override
  String get settingsDataResultNotes => 'Notes';

  @override
  String get settingsDataResultSettings => 'Réglages repris';

  @override
  String settingsDataWarnings(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count points à vérifier',
      one: '$count point à vérifier',
    );
    return '$_temp0';
  }

  @override
  String get settingsDataDone => 'OK';

  @override
  String get settingsDataHistoryDeleted => 'Historique d’entraînement supprimé';

  @override
  String get settingsDataEverythingDeleted => 'Toutes les données supprimées';

  @override
  String get settingsDataDeleteFailed =>
      'Suppression impossible. Rien n’a changé.';

  @override
  String get settingsDataDeleteHistoryTitle =>
      'Supprimer l’historique d’entraînement ?';

  @override
  String get settingsDataDeleteHistoryBody =>
      'Toutes les séances et séries validées disparaîtront définitivement. Tes programmes, exercices, notes et réglages restent.';

  @override
  String get settingsDataDeleteEverythingTitle => 'Tout supprimer ?';

  @override
  String get settingsDataDeleteEverythingBody =>
      'Programmes, routines, exercices, séances, notes, salles, poids du corps, mensurations, photos de progression et données de Bien-être disparaîtront définitivement. Seuls tes réglages restent. Exporte d’abord une sauvegarde si tu peux en avoir besoin ; les photos n’y sont pas.';

  @override
  String get settingsDataConfirmWord => 'SUPPRIMER';

  @override
  String settingsDataConfirmPrompt(String word) {
    return 'Tape $word pour confirmer';
  }

  @override
  String get settingsDataConfirmCancel => 'Annuler';

  @override
  String get settingsDataConfirmDelete => 'Supprimer définitivement';

  @override
  String get settingsAccountTitle => 'Connexion et synchro';

  @override
  String get settingsAccountBody =>
      'Connecte-toi pour garder ton entraînement à l’abri et identique sur tous tes appareils. Sans compte, tout reste sur ce téléphone.';

  @override
  String get settingsAccountApple => 'Se connecter avec Apple';

  @override
  String get settingsAccountGoogle => 'Se connecter avec Google';

  @override
  String get settingsAccountEmail => 'Se connecter par e-mail';

  @override
  String get accountTermsNote =>
      'En te connectant, tu acceptes les Conditions d’utilisation. La Politique de confidentialité dit ce qui est conservé et comment le supprimer.';

  @override
  String accountTermsNoteOther(String name) {
    return 'En te connectant, tu acceptes les Conditions d’utilisation. $name est géré par quelqu’un d’autre : demande-lui comment tes données sont traitées.';
  }

  @override
  String get accountSignedIn => 'Compte connecté';

  @override
  String get accountSyncNow => 'Synchroniser';

  @override
  String get accountSyncing => 'Synchronisation…';

  @override
  String accountLastSynced(String time) {
    return 'Dernière synchro : $time';
  }

  @override
  String get accountNeverSynced => 'Pas encore synchronisé';

  @override
  String get accountSyncOffline =>
      'Pas de connexion. Les changements attendent sur ce téléphone et seront envoyés plus tard.';

  @override
  String get accountSyncSignedOut =>
      'La session a expiré. Reconnecte-toi pour continuer la synchro.';

  @override
  String get accountSyncServer =>
      'Le serveur n’a pas accepté les changements. Ils restent sur ce téléphone ; réessaie plus tard.';

  @override
  String get accountSignOut => 'Se déconnecter';

  @override
  String get accountSignOutTitle => 'Se déconnecter ?';

  @override
  String get accountSignOutBody =>
      'Tes données restent sur ce téléphone. Ce que tu changes après la déconnexion sera envoyé quand tu te reconnecteras.';

  @override
  String get accountDelete => 'Supprimer le compte';

  @override
  String get accountDeleteTitle => 'Supprimer ton compte ?';

  @override
  String get accountDeleteBody =>
      'Ton compte et tout ce qui y est synchronisé sont supprimés définitivement du serveur. Ce qui est sur ce téléphone reste ici.';

  @override
  String get accountDeleteDone => 'Compte supprimé';

  @override
  String get accountSignInStaysTitle =>
      'Tes données sont supprimées, pas ton identifiant';

  @override
  String accountSignInStaysOurs(String email) {
    return 'Tout le contenu de ton compte a disparu. L’identifiant lié à ton adresse e-mail n’a pas pu être supprimé. Écris à $email et nous le supprimons.';
  }

  @override
  String get accountSignInStaysOther =>
      'Tout le contenu de ton compte a disparu. L’identifiant lié à ton adresse e-mail n’a pas pu être supprimé. Demande à la personne qui gère ce serveur de le supprimer.';

  @override
  String get accountDeleteFailed =>
      'Impossible de supprimer le compte. Réessaie avec une connexion.';

  @override
  String get accountEmailHint => 'E-mail';

  @override
  String get accountEmailSend => 'Envoyer le code';

  @override
  String accountEmailSent(String email) {
    return 'Nous avons envoyé un code à $email. Saisis-le ici, ou ouvre le lien de l’e-mail sur ce téléphone.';
  }

  @override
  String get accountCodeHint => 'Code reçu par e-mail';

  @override
  String get accountCodeVerify => 'Se connecter';

  @override
  String get accountSignInWrongCode =>
      'Ce code n’a pas marché. Vérifie-le ou demandes-en un autre.';

  @override
  String get accountSignInOffline =>
      'Pas de connexion. Réessaie avec une connexion.';

  @override
  String get accountSignInFailed => 'La connexion a échoué. Réessaie.';

  @override
  String get accountSwitchTitle =>
      'Ce téléphone contient les données d’un autre compte';

  @override
  String get accountSwitchBody =>
      'L’entraînement sur ce téléphone appartient au compte connecté auparavant et n’est pas mélangé à celui-ci. Sauvegarde-le d’abord si tu veux le garder, puis remplace-le par les données de ce compte.';

  @override
  String get accountSwitchBackup => 'Sauvegarder d’abord';

  @override
  String get accountSwitchReplace => 'Remplacer par ce compte';

  @override
  String get accountSwitchCancel => 'Se déconnecter';

  @override
  String get settingsAboutVersion => 'Version';

  @override
  String settingsAboutVersionValue(String version, String build) {
    return '$version ($build)';
  }

  @override
  String get settingsAboutPrivacy => 'Politique de confidentialité';

  @override
  String get settingsAboutTerms => 'Conditions d’utilisation';

  @override
  String get settingsAboutSupport => 'Assistance';

  @override
  String get settingsAboutHealth => 'Pas un dispositif médical';

  @override
  String get settingsAboutHealthHint =>
      'La Forme, la récupération et l’âge biologique sont des estimations. Demande l’avis d’un médecin avant de commencer l’entraînement, ou si quelque chose fait mal.';

  @override
  String get settingsAboutLicences => 'Licences';

  @override
  String get settingsAboutLicencesHint =>
      'Les logiciels open source de cette app.';

  @override
  String get mediaPlay => 'Lire l’animation';

  @override
  String get mediaPause => 'Arrêter l’animation';

  @override
  String get mediaShow => 'Voir le mouvement';

  @override
  String get mediaWrongPicture => 'Mauvaise image ?';

  @override
  String get mediaPictureChoose => 'Choisir le bon exercice';

  @override
  String get mediaPictureNone => 'N’afficher aucune image';

  @override
  String get tabToday => 'Aujourd’hui';

  @override
  String get tabWorkouts => 'Séances';

  @override
  String get quickEmpty => 'Vide';

  @override
  String get quickSmart => 'Sur mesure';

  @override
  String get quickCardio => 'Cardio';

  @override
  String get quickEmptyCaption => 'Exercices à ajouter';

  @override
  String quickSmartCaption(String what, int minutes) {
    return '$what · $minutes min';
  }

  @override
  String get wkProgramTitle => 'Programme';

  @override
  String get wkAllPrograms => 'Tous les programmes';

  @override
  String planWeek(String unit, int week) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'Cycle',
      'other': 'Semaine',
    });
    return '$_temp0 $week';
  }

  @override
  String wkWeekOf(String unit, int week, int weeks) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'Cycle',
      'other': 'Semaine',
    });
    return '$_temp0 $week sur $weeks';
  }

  @override
  String wkDaysAWeek(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count jours par semaine',
      one: '$count jour par semaine',
    );
    return '$_temp0';
  }

  @override
  String wkCycleDone(String unit) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'Passage',
      'other': 'Cycle',
    });
    return '$_temp0 terminé';
  }

  @override
  String get wkDayToday => 'Aujourd’hui';

  @override
  String get wkDayUpNext => 'À suivre';

  @override
  String get wkOpenProgram => 'Ouvrir le programme';

  @override
  String get wkNoProgramTitle => 'S’entraîner avec un programme';

  @override
  String get wkNoProgramBody =>
      'Un programme planifie tes semaines : quels jours, quels exercices et à quel effort. Aujourd’hui t’affiche ensuite chaque jour.';

  @override
  String get wkRoutinesTitle => 'Mes routines';

  @override
  String wkSeeAll(int count) {
    return 'Tout voir ($count)';
  }

  @override
  String wkFolderLine(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Dossier · $count routines',
      one: 'Dossier · $count routine',
    );
    return '$_temp0';
  }

  @override
  String get wkNoRoutinesLine =>
      'Tes propres séances, à lancer n’importe quel jour.';

  @override
  String get wkPlansTitle => 'Partir d’un plan';

  @override
  String get wkReadyMade => 'Plans tout prêts';

  @override
  String get wkReadyMadeSub =>
      'Des programmes et routines à ajouter et à adapter';

  @override
  String get wkImport => 'Importer';

  @override
  String get wkImportSub =>
      'Un fichier de plan, un programme ou ton historique';

  @override
  String get wkNewProgramSub =>
      'Tes propres semaines et jours, à partir de zéro';

  @override
  String get wkImportPlanFile => 'Un fichier de plan';

  @override
  String get wkImportPlanFileSub =>
      'Des routines ou un programme qu’on t’a partagés';

  @override
  String get wkImportProgram => 'Un programme ou un export SoreToday';

  @override
  String get wkImportProgramSub =>
      'Un fichier de programme, ou tout le contenu de l’ancienne app';

  @override
  String get wkImportHistory => 'L’historique d’une autre app';

  @override
  String get wkImportHistorySub => 'Hevy, Strong, FitNotes ou Fitbod';

  @override
  String get wkSearch => 'Chercher';

  @override
  String get wkSearchHint => 'Routines et programmes';

  @override
  String wkSearchNothing(String query) {
    return 'Rien ne correspond à « $query »';
  }

  @override
  String get wkActiveProgram => 'Suivi en ce moment';

  @override
  String get progressEmptyTitle => 'Tes progrès s’affichent ici';

  @override
  String get progressEmptyBody =>
      'Graphiques, records, volume par muscle et récupération se remplissent à mesure que tu t’entraînes. Note ton poids et tes mensurations ci-dessus quand tu veux.';

  @override
  String get progressEmptyAction => 'Commencer ta première séance';

  @override
  String gymChipToday(String name) {
    return '$name · aujourd’hui';
  }

  @override
  String get gymTodayTitle => 'Où t’entraînes-tu aujourd’hui ?';

  @override
  String get gymTodayYours => 'Tes salles';

  @override
  String get gymTodayTravelling => 'En déplacement aujourd’hui';

  @override
  String gymUsualName(String name) {
    return '$name (habituelle)';
  }

  @override
  String gymMakeUsual(String name) {
    return 'Faire de « $name » ta salle habituelle';
  }

  @override
  String get gymTravelHotel => 'Salle d’hôtel';

  @override
  String get gymTravelOutdoors => 'Parc ou extérieur';

  @override
  String get gymTravelBodyweight => 'Aucun équipement';

  @override
  String smartTodayMinutes(int minutes) {
    return '~$minutes min';
  }

  @override
  String get smartTodaySetProfile =>
      'Définis ton objectif pour mieux l’adapter';

  @override
  String get smartTodayAdjust => 'Ajuster';

  @override
  String get todayPickDay => 'Choisir un autre jour';

  @override
  String todayPickDayTitle(String unit, int week) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'Cycle',
      'other': 'Semaine',
    });
    return '$_temp0 $week : choisis un jour';
  }

  @override
  String todayPickDayOption(String day, String status) {
    return '$day · $status';
  }

  @override
  String get todayModeProgram => 'Programme';

  @override
  String get todayModeRoutine => 'Routine';

  @override
  String get todayModeSmart => 'Sur mesure';

  @override
  String get todayNoProgramBody =>
      'Un programme planifie tes semaines pour toi : quels jours, quels exercices et à quel effort. Choisis-en un tout prêt, ou entraîne-toi avec tes routines ou une séance sur mesure.';

  @override
  String get todayEmptyWorkoutHint =>
      'Une séance vide commence sans exercice : ajoute-les au fur et à mesure.';

  @override
  String get glanceStrength => 'Muscu';

  @override
  String glanceOf(int done, int total) {
    return '$done sur $total';
  }

  @override
  String glanceDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'jours',
      one: 'jour',
    );
    return '$_temp0';
  }

  @override
  String get glanceMinutes => 'minutes';

  @override
  String get glanceRecovery => 'Récupération';

  @override
  String get glanceFresh => 'Reposés';

  @override
  String get glanceAllReady => 'tous les muscles sont prêts';

  @override
  String get glanceResting => 'encore en récupération';

  @override
  String get tabProgress => 'Progrès';

  @override
  String get tabProfile => 'Profil';

  @override
  String get workoutsHistory => 'Historique';

  @override
  String get exLinkLibrary => 'Lier à un exercice de la bibliothèque';

  @override
  String get exLinkedLibrary => 'Exercice de la bibliothèque';

  @override
  String get exUnlinkLibrary => 'Dissocier';

  @override
  String get exLinkPickLibrary => 'Choisis un exercice de la bibliothèque';

  @override
  String get exHistoryAllWorkouts => 'Toutes les séances';

  @override
  String get exHistoryOutsidePrograms => 'Hors programme';

  @override
  String get exHistoryAllWeeks => 'Toutes les semaines';

  @override
  String get exHistoryFilterTitle => 'Afficher les séances';

  @override
  String get exHistoryWeekTitle => 'Semaine';

  @override
  String exHistoryWeek(int week) {
    return 'Semaine $week';
  }

  @override
  String get libMuscleNeck => 'Cou';

  @override
  String get libMuscleFrontDelts => 'Deltoïdes avant';

  @override
  String get libMuscleObliques => 'Obliques';

  @override
  String get libMuscleSerratus => 'Dentelés';

  @override
  String get libMuscleAbductors => 'Abducteurs';

  @override
  String get libMuscleHipFlexors => 'Fléchisseurs de hanche';

  @override
  String get libRegionChest => 'Pecs';

  @override
  String get libRegionBack => 'Dos';

  @override
  String get libRegionShoulders => 'Épaules';

  @override
  String get libRegionArms => 'Bras';

  @override
  String get libRegionCore => 'Tronc';

  @override
  String get libRegionLegs => 'Jambes';

  @override
  String get libRegionCardio => 'Cardio';

  @override
  String get libRegionOther => 'Autre';

  @override
  String get libEqBodyweight => 'Poids du corps';

  @override
  String get libEqBarbell => 'Barre';

  @override
  String get libEqDumbbell => 'Haltères';

  @override
  String get libEqKettlebell => 'Kettlebell';

  @override
  String get libEqEzBar => 'Barre EZ';

  @override
  String get libEqTrapBar => 'Trap bar';

  @override
  String get libEqCable => 'Poulie';

  @override
  String get libEqMachine => 'Machine';

  @override
  String get libEqSmithMachine => 'Smith machine';

  @override
  String get libEqSledMachine => 'Presse / hack squat';

  @override
  String get libEqBand => 'Élastique';

  @override
  String get libEqPullUpBar => 'Barre de traction';

  @override
  String get libEqDipStation => 'Barres à dips';

  @override
  String get libEqBench => 'Banc';

  @override
  String get libEqAddedWeight => 'Lest';

  @override
  String get libEqStabilityBall => 'Swiss ball';

  @override
  String get libEqMedicineBall => 'Medicine ball';

  @override
  String get libEqBosu => 'Bosu';

  @override
  String get libEqFoamRoller => 'Rouleau de massage';

  @override
  String get libEqAbWheel => 'Roue abdominale';

  @override
  String get libEqRope => 'Corde';

  @override
  String get libEqCardioMachine => 'Machine de cardio';

  @override
  String get libEqOther => 'Autre';

  @override
  String get libSourceAll => 'Tous';

  @override
  String get libSourceUsed => 'Utilisés';

  @override
  String get libSourceMine => 'Perso';

  @override
  String get libSourceLibrary => 'Bibliothèque';

  @override
  String get libFilterMuscle => 'Muscle';

  @override
  String get libFilterEquipment => 'Équipement';

  @override
  String get libFilterAllMuscles => 'Tous les muscles';

  @override
  String get libFilterAnyEquipment => 'Tout l’équipement';

  @override
  String get libFilterClear => 'Effacer';

  @override
  String get libNoMuscle => 'Aucun';

  @override
  String get libFieldSecondary => 'Travaille aussi';

  @override
  String get libChoose => 'Choisir';

  @override
  String get libDone => 'OK';

  @override
  String get libSteps => 'Exécution';

  @override
  String get libNoVideo => 'Pas encore de vidéo';

  @override
  String get libAddVideo => 'Ajouter un lien vidéo';

  @override
  String get libVideoLink => 'Lien vidéo';

  @override
  String get libVideoSheetBody =>
      'Colle un lien YouTube et l’exercice affiche son aperçu.';

  @override
  String get libVideoHint => 'https://youtu.be/…';

  @override
  String get libVideoRemove => 'Retirer le lien';

  @override
  String get libPickerTitle => 'Choisir un exercice';

  @override
  String get libPickerRecent => 'Récents';

  @override
  String get libPickerOther => 'Autres exercices';

  @override
  String get libPickerDetails => 'Détails de l’exercice';

  @override
  String libShowResults(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Voir $count exercices',
      one: 'Voir $count exercice',
      zero: 'Aucun exercice',
    );
    return '$_temp0';
  }

  @override
  String libFilterMuscleCount(int count) {
    return 'Muscles · $count';
  }

  @override
  String libFilterEquipmentCount(int count) {
    return 'Équipement · $count';
  }

  @override
  String libStepCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count étapes',
      one: '$count étape',
    );
    return '$_temp0';
  }

  @override
  String libPickerCreate(String name) {
    return 'Créer « $name »';
  }

  @override
  String get actionSave => 'Enregistrer';

  @override
  String get actionDelete => 'Supprimer';

  @override
  String get statRecord => 'Record personnel';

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
      one: '$count rep',
    );
    return '$_temp0';
  }

  @override
  String statWorkouts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count séances',
      one: '$count séance',
    );
    return '$_temp0';
  }

  @override
  String get statToday => 'Aujourd’hui';

  @override
  String get statYesterday => 'Hier';

  @override
  String statDaysAgo(int days) {
    return 'Il y a $days jours';
  }

  @override
  String statCycleWeek(int cycle, int week) {
    return 'Cycle $cycle · Semaine $week';
  }

  @override
  String get muscleChest => 'Pecs';

  @override
  String get muscleBack => 'Dos';

  @override
  String get muscleLats => 'Dorsaux';

  @override
  String get muscleMidBack => 'Milieu du dos';

  @override
  String get muscleLowerBack => 'Bas du dos';

  @override
  String get muscleTraps => 'Trapèzes';

  @override
  String get muscleShoulders => 'Épaules';

  @override
  String get muscleSideDelts => 'Deltoïdes latéraux';

  @override
  String get muscleRearDelts => 'Deltoïdes arrière';

  @override
  String get muscleBiceps => 'Biceps';

  @override
  String get muscleTriceps => 'Triceps';

  @override
  String get muscleForearms => 'Avant-bras';

  @override
  String get muscleAbs => 'Abdos';

  @override
  String get muscleGlutes => 'Fessiers';

  @override
  String get muscleQuads => 'Quadriceps';

  @override
  String get muscleHamstrings => 'Ischios';

  @override
  String get muscleAdductors => 'Adducteurs';

  @override
  String get muscleCalves => 'Mollets';

  @override
  String get muscleLegs => 'Jambes';

  @override
  String get muscleFullBody => 'Corps entier';

  @override
  String get muscleCardio => 'Cardio';

  @override
  String get muscleWeakPoint => 'Point faible';

  @override
  String get muscleOther => 'Autre';

  @override
  String get exSearchHint => 'Chercher un exercice';

  @override
  String get exFilterUsed => 'Utilisés par moi';

  @override
  String get exGroupAlphabet => 'A–Z';

  @override
  String get exGroupMuscle => 'Muscle';

  @override
  String exCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count exercices',
      one: '$count exercice',
    );
    return '$_temp0';
  }

  @override
  String get exNeverDone => 'Jamais fait';

  @override
  String get exOwn => 'Perso';

  @override
  String get exArchived => 'Supprimé';

  @override
  String get exAdd => 'Nouvel exercice';

  @override
  String get exEdit => 'Modifier l’exercice';

  @override
  String get exDelete => 'Supprimer l’exercice';

  @override
  String get exFieldName => 'Nom';

  @override
  String get exFieldNameHint => 'ex. Élévation en Y à la poulie';

  @override
  String get exFieldMuscle => 'Groupe musculaire';

  @override
  String get exFieldPhoto => 'Photo';

  @override
  String get exPhotoChange => 'Changer';

  @override
  String get exPhotoRemove => 'Retirer';

  @override
  String get exPhotoNotSaved =>
      'L’exercice est enregistré, mais pas sa photo. Essaie de l’ajouter à nouveau.';

  @override
  String get exPhotoShow => 'Voir la photo';

  @override
  String get exPhotoPrivacy =>
      'Reste sur ce téléphone. Elle n’est ni synchronisée ni mise dans les sauvegardes et exports de cette app.';

  @override
  String get exFieldVideo => 'Lien vidéo';

  @override
  String get exFieldVideoHint => 'Lien YouTube (facultatif)';

  @override
  String get exFieldMeasure => 'Mesuré en';

  @override
  String get exMeasureWeight => 'Poids × reps';

  @override
  String get exMeasureTime => 'Temps';

  @override
  String get exMeasureText => 'Texte';

  @override
  String get exMeasureWeightHelp => 'Poids et répétitions.';

  @override
  String get exMeasureTimeHelp =>
      'Des secondes au lieu de répétitions, ex. un gainage.';

  @override
  String get exMeasureTextHelp =>
      'Un mot au lieu d’un poids, ex. la couleur d’un élastique.';

  @override
  String get exMeasureChoice => 'Liste';

  @override
  String get exMeasureChoiceHelp =>
      'Choisis la charge de chaque série dans ta propre liste, ex. des couleurs d’élastique. Les reps restent des nombres.';

  @override
  String get choiceValues => 'Valeurs, dans l’ordre';

  @override
  String get choiceLaterIs => 'Plus bas dans la liste, c’est';

  @override
  String get choiceHarder => 'Plus dur';

  @override
  String get choiceEasier => 'Plus facile';

  @override
  String get choiceAdd => 'Ajouter une valeur';

  @override
  String get choiceNewHint => 'Nouvelle valeur, ex. Vert';

  @override
  String get choiceLabelHint => 'Nom';

  @override
  String choiceRemove(String label) {
    return 'Retirer « $label »';
  }

  @override
  String choiceColour(String label) {
    return 'Couleur de « $label »';
  }

  @override
  String get choiceNoColour => 'Sans couleur';

  @override
  String get choiceEmpty =>
      'Ajoute les valeurs parmi lesquelles tu choisis, dans l’ordre.';

  @override
  String get choiceUseSaved => 'Utiliser une liste';

  @override
  String get choiceSave => 'Enregistrer la liste';

  @override
  String get choiceSaveTitle => 'Enregistrer cette liste';

  @override
  String get choiceSaveBody =>
      'Les listes enregistrées servent dans tous les plans. Chaque plan garde sa propre copie.';

  @override
  String get choiceSaveName => 'Nom de la liste';

  @override
  String choiceSaved(String name) {
    return 'Liste enregistrée : $name';
  }

  @override
  String get choiceBuiltIn => 'Intégrées';

  @override
  String get choiceYourLists => 'Tes listes';

  @override
  String get choiceResistanceBands => 'Élastiques de résistance (couleurs)';

  @override
  String get choiceAssistanceBands => 'Élastiques d’assistance (couleurs)';

  @override
  String choiceListSummary(int count, String direction) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count valeurs',
      one: '$count valeur',
    );
    return '$_temp0 · $direction';
  }

  @override
  String get choiceHarderDown => 'plus dur en descendant';

  @override
  String get choiceEasierDown => 'plus facile en descendant';

  @override
  String choiceDeleteSaved(String name) {
    return 'Supprimer « $name »';
  }

  @override
  String get choicePick => 'Choisir une valeur';

  @override
  String get choiceNoList =>
      'Cet exercice n’a pas encore de liste. Ajoute des valeurs dans le plan.';

  @override
  String get choiceClear => 'Effacer';

  @override
  String choiceTip(int reps, String from, String value) {
    return '$reps reps avec $from la dernière fois : essaie $value';
  }

  @override
  String get choiceRecordHardest => 'Valeur la plus dure';

  @override
  String get choiceRecordMostReps => 'Max de reps par valeur';

  @override
  String get choiceProgressHint =>
      'Valeur la plus dure de chaque séance ; plus haut, c’est plus dur.';

  @override
  String choiceRepsAt(int reps) {
    return '$reps reps';
  }

  @override
  String get exNameRequired => 'Donne un nom à l’exercice';

  @override
  String get exVideoInvalid => 'Cela ne ressemble pas à un lien';

  @override
  String exDeleteTitle(String name) {
    return 'Supprimer « $name » ?';
  }

  @override
  String get exDeleteBody =>
      'Il quitte la liste des exercices. Les séances où tu l’as fait restent telles quelles.';

  @override
  String get exEmptyTitle => 'Aucun exercice';

  @override
  String get exEmptyBody => 'Importe un programme ou ajoute un exercice perso.';

  @override
  String get exNoMatchTitle => 'Aucun résultat';

  @override
  String get exNoMatchBody => 'Essaie un autre nom ou efface les filtres.';

  @override
  String get exClearFilters => 'Effacer les filtres';

  @override
  String get exWatchVideo => 'Voir la vidéo';

  @override
  String get exOpenVideo => 'Ouvrir la vidéo';

  @override
  String get exCoachNote => 'Dans le programme';

  @override
  String get exAlternatives => 'Alternatives';

  @override
  String get exNotes => 'Mes notes';

  @override
  String get exAddNote => 'Ajouter une note';

  @override
  String get exEditNote => 'Modifier la note';

  @override
  String get exNoteHint => 'Hauteur du siège, prise, points à surveiller…';

  @override
  String get exNoNotes =>
      'Garde ici tes réglages de machine, ta prise et tes repères pour la prochaine fois.';

  @override
  String get exNoteEdited => 'modifiée';

  @override
  String get exDeleteNote => 'Supprimer la note';

  @override
  String exShowAllNotes(int count) {
    return 'Tout voir ($count)';
  }

  @override
  String get exShowLess => 'Voir moins';

  @override
  String get exRecords => 'Records';

  @override
  String get exRecordWeight => 'Le plus lourd';

  @override
  String get exRecordOneRm => '1RM est.';

  @override
  String get exRecordReps => 'Max de reps';

  @override
  String get exRecordVolume => 'Meilleur volume';

  @override
  String get exProgress => 'Progrès';

  @override
  String get exChartOneRm => '1RM est.';

  @override
  String get exChartTopSet => 'Top set';

  @override
  String get exChartVolume => 'Volume';

  @override
  String get exChartNeedsData =>
      'Fais-le encore une fois et une tendance apparaît ici.';

  @override
  String get exChartNoData => 'Aucun poids noté.';

  @override
  String get exHistory => 'Historique';

  @override
  String get exNoHistoryTitle => 'Jamais fait';

  @override
  String get exNoHistoryBody =>
      'Dès que tu notes cet exercice, chaque série apparaît ici.';

  @override
  String get histViewWorkouts => 'Séances';

  @override
  String get histViewCalendar => 'Calendrier';

  @override
  String get histViewProgress => 'Progrès';

  @override
  String get histThisWeek => 'Cette semaine';

  @override
  String get histThisMonth => 'Ce mois-ci';

  @override
  String get histTotal => 'Total';

  @override
  String histRecords(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count records',
      one: '$count record',
    );
    return '$_temp0';
  }

  @override
  String get histUnfinished => 'Pas terminée';

  @override
  String get histEmptyTitle => 'Aucune séance';

  @override
  String get histEmptyBody =>
      'Chaque séance terminée apparaît ici, avec ses séries, ses records et tes progrès dans le temps.';

  @override
  String get histEmptyImport => 'Importer des séances passées';

  @override
  String get histNoWorkoutThatDay => 'Aucune séance ce jour-là.';

  @override
  String get histPrevMonth => 'Mois précédent';

  @override
  String get histNextMonth => 'Mois suivant';

  @override
  String get histTrainingDays => 'Jours d’entraînement';

  @override
  String get histPerWeek => 'Jours par semaine';

  @override
  String get histStreak => 'Semaines d’affilée';

  @override
  String get histExercisesTrained => 'Exercices';

  @override
  String get histWeeklyVolume => 'Volume par semaine';

  @override
  String get histWeeklyVolumeSub => 'Poids × reps, 12 dernières semaines';

  @override
  String get histConsistency => 'Régularité';

  @override
  String get histConsistencySub => 'Jours d’entraînement par semaine';

  @override
  String histDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count jours',
      one: '$count jour',
    );
    return '$_temp0';
  }

  @override
  String get histMuscleSets => 'Séries par groupe musculaire';

  @override
  String get histRangeThisWeek => 'Cette semaine';

  @override
  String get histRangeLastWeek => 'Semaine dernière';

  @override
  String get histRangeFourWeeks => '4 semaines';

  @override
  String get histMuscleFourWeeksSub =>
      'Moyenne par semaine sur les quatre dernières semaines';

  @override
  String get histMuscleNone => 'Aucune série sur cette période.';

  @override
  String get actTitle => 'Activité';

  @override
  String get actWorkouts => 'Séances';

  @override
  String get actPerWeek => 'Par semaine';

  @override
  String get actCurrentRun => 'Suite en cours';

  @override
  String get actLongestRun => 'Plus longue suite';

  @override
  String actWeeks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'semaines d’affilée',
      one: 'semaine d’affilée',
    );
    return '$_temp0';
  }

  @override
  String get actYearEmpty => 'Aucune séance cette année-là.';

  @override
  String get actTapDay => 'Touche un jour sur la carte pour voir ses séances.';

  @override
  String actDaySets(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count séries de travail',
      one: '$count série de travail',
    );
    return '$_temp0';
  }

  @override
  String get actOlderYear => 'Année précédente';

  @override
  String get actNewerYear => 'Année suivante';

  @override
  String get actLegendHint => 'Teinte selon les séries de travail';

  @override
  String get actLegendFewer => 'Moins';

  @override
  String get actLegendMore => 'Plus';

  @override
  String actCardYear(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count séances cette année',
      one: '$count séance cette année',
    );
    return '$_temp0';
  }

  @override
  String actCardRun(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count semaines d’affilée',
      one: '$count semaine d’affilée',
      zero: 'Aucune suite de semaines en cours',
    );
    return '$_temp0';
  }

  @override
  String get volTitle => 'Volume par muscle';

  @override
  String get volRangeCustom => 'Perso';

  @override
  String get volAveragePerWeek => 'moyenne par semaine';

  @override
  String get volMuscles => 'Muscles';

  @override
  String get volSetsPerWeek => 'séries par semaine · par rapport à avant';

  @override
  String get volRangeHint =>
      'La bande claire marque 10–20 séries par semaine, là où se situent beaucoup de pratiquants quand ils veulent faire grossir un muscle. Un repère, pas un verdict : ce qui te convient dépend de ton entraînement.';

  @override
  String get volNotTrained => 'Pas travaillés sur cette période';

  @override
  String get volHowTitle => 'Comment les séries sont comptées';

  @override
  String get volHowBody =>
      'Une série de travail compte pour une série pour les muscles principaux de l’exercice et pour une demi-série pour ceux qui aident. Les drop sets et autres séries qui prolongent la précédente comptent pour moitié ; les échauffements ne comptent pas. Une série à l’échec compte comme les autres.';

  @override
  String get volLegendUnit => 'séries par semaine';

  @override
  String volSourcesTotal(String sets) {
    return '$sets séries sur cette période';
  }

  @override
  String get volSourcesNone =>
      'Rien n’a travaillé ce muscle sur cette période.';

  @override
  String get volSourcesExercises => 'Exercices';

  @override
  String get volSourcesWorkouts => 'Séances';

  @override
  String volSets(String sets) {
    return '$sets séries';
  }

  @override
  String get volCardNone => 'Aucune série cette semaine.';

  @override
  String volCardTop(String muscles) {
    return 'Cette semaine : $muscles';
  }

  @override
  String get histDuration => 'Durée';

  @override
  String get histSetsLabel => 'Séries';

  @override
  String get histVolume => 'Volume';

  @override
  String get histRecordsLabel => 'Records';

  @override
  String get histEditWorkout => 'Modifier la séance';

  @override
  String get histDeleteWorkout => 'Supprimer la séance';

  @override
  String get histDeleteTitle => 'Supprimer cette séance ?';

  @override
  String histDeleteBody(int sets) {
    return 'Toutes ses séries validées ($sets) sont supprimées aussi. C’est irréversible.';
  }

  @override
  String get histNotFound => 'Cette séance n’est plus là.';

  @override
  String get histNoteThatDay => 'Note de ce jour-là';

  @override
  String get histWorkoutDeleted => 'Séance supprimée';

  @override
  String get tabExercises => 'Exercices';

  @override
  String get effortRir => 'RIR';

  @override
  String get effortRpe => 'RPE';

  @override
  String rpeTarget(String rpe) {
    return 'RPE $rpe';
  }

  @override
  String get editRpeTooltip => 'Effort visé (RPE)';

  @override
  String get editRpeNone => 'Sans RPE';

  @override
  String get editRpeNoneLong => 'Pas de RPE visé';

  @override
  String get editRpeFailure => 'RPE 10 · à l’échec';

  @override
  String tipDeloadBannerRpe(String rpe) {
    return 'Deload · RPE $rpe au plus. Va plus léger aujourd’hui.';
  }

  @override
  String get genRpe => 'RPE visés';

  @override
  String get smartTitle => 'Séance sur mesure';

  @override
  String get smartTodayCard => 'Quoi entraîner aujourd’hui ?';

  @override
  String get smartTodayCardBody =>
      'Une séance selon ta salle, ton objectif et ta récupération';

  @override
  String get smartChoice => 'Aujourd’hui';

  @override
  String get smartChoiceAuto => 'Recommandé';

  @override
  String get smartChoiceMuscles => 'Choisir les muscles';

  @override
  String get smartMusclesTitle => 'Muscles à travailler';

  @override
  String get smartMusclesDone => 'OK';

  @override
  String get smartMusclesNone => 'Aucun choisi';

  @override
  String smartMusclesMore(String names, int count) {
    return '$names +$count';
  }

  @override
  String smartWhyAuto(String day) {
    return 'Recommandé, $day : les muscles reposés avec le plus à faire cette semaine';
  }

  @override
  String smartWhySplit(String day) {
    return 'Ton jour $day';
  }

  @override
  String get smartWhyMuscles => 'Les muscles que tu as choisis';

  @override
  String smartTargetShort(int percent, int sets, int target) {
    return '$percent % · $sets/$target séries';
  }

  @override
  String get smartTargetLegend =>
      '% récupéré · séries de travail cette semaine sur l’objectif de la semaine';

  @override
  String smartEstimate(int minutes, int available) {
    return 'environ $minutes min sur $available';
  }

  @override
  String get smartSupersets =>
      'Les exercices sont associés en supersets pour tenir dans le temps';

  @override
  String smartLoad(String weight, String unit) {
    return '$weight $unit';
  }

  @override
  String get smartLoadProgression => 'cran suivant';

  @override
  String get smartLoadMax => 'd’après ta meilleure série';

  @override
  String get smartLoadRelated => 'd’après un mouvement proche';

  @override
  String get smartLoadStarter => 'première fois, commence léger';

  @override
  String smartFirstNote(String weight) {
    return 'Première fois : commence autour de $weight et trouve un poids qui laisse deux reps en réserve.';
  }

  @override
  String get smartActions => 'Options de l’exercice';

  @override
  String smartSupersetTag(String group) {
    return 'Superset $group';
  }

  @override
  String get smartActionSets => 'Changer les séries';

  @override
  String get smartActionUp => 'Monter';

  @override
  String get smartActionDown => 'Descendre';

  @override
  String get smartActionLess => 'Recommander moins';

  @override
  String get smartActionNever => 'Ne plus recommander';

  @override
  String get smartSetsTitle => 'Séries de travail';

  @override
  String get smartAdd => 'Ajouter un exercice';

  @override
  String get smartSaveRoutine => 'Enregistrer comme routine';

  @override
  String get smartSaved => 'Enregistrée dans tes routines';

  @override
  String smartLessDone(String name) {
    return '« $name » reviendra moins souvent';
  }

  @override
  String smartNeverDone(String name) {
    return '« $name » ne sera plus recommandé';
  }

  @override
  String get smartConditioning => 'Condition physique';

  @override
  String smartConditioningLine(int minutes) {
    return '$minutes min de cardio pour finir';
  }

  @override
  String get smartCardioWarmUp => 'Cardio d’échauffement';

  @override
  String smartCardioWarmUpLine(int minutes) {
    return '$minutes min faciles avant la muscu';
  }

  @override
  String get smartCardioZone2 => 'Bloc en zone 2';

  @override
  String smartCardioZone2Line(int minutes) {
    return '$minutes min faciles en zone 2 pour finir';
  }

  @override
  String get smartCardioAdd => 'Ajouter du cardio';

  @override
  String get smartCardioChoose => 'Cardio dans cette séance';

  @override
  String get smartCardioAuto => 'Suggéré pour ton objectif';

  @override
  String get smartCardioAutoHint =>
      'Choisi selon ton objectif et le temps que tu as';

  @override
  String get smartCardioWarmUpHint =>
      'Quelques minutes faciles avant le premier mouvement';

  @override
  String get smartCardioFinisherHint =>
      'Court et intense après la muscu ; ménage les jambes fatiguées';

  @override
  String get smartCardioZone2Hint =>
      '15 à 20 minutes faciles pour l’endurance et la perte de gras';

  @override
  String get smartCardioNone => 'Sans cardio';

  @override
  String get smartAdaptedTitle => 'Le jour du programme, adapté à cette salle';

  @override
  String smartAdaptedBody(String day, String program, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count exercices remplacés',
      one: '$count exercice remplacé',
    );
    return '$day, « $program » : mêmes muscles et mêmes séries, $_temp0 selon l’équipement de cette salle.';
  }

  @override
  String smartAdaptedPaused(String day, String program) {
    return '$day, « $program » : ton programme est en pause, donc ce jour se fait comme une séance à part.';
  }

  @override
  String smartAdaptedSwap(String from, String to) {
    return '$from → $to';
  }

  @override
  String get smartAdaptedStart => 'Commencer le jour adapté';

  @override
  String get smartProfileHint =>
      'Définis ton objectif et ton expérience pour de meilleures séances';

  @override
  String smartGoal(String goal) {
    return 'Objectif : $goal';
  }

  @override
  String smartWorkoutName(String title) {
    return 'Sur mesure · $title';
  }

  @override
  String get profileTitle => 'Profil d’entraînement';

  @override
  String get profileGoal => 'Objectif';

  @override
  String get profileGoalLoseFat => 'Perdre du gras';

  @override
  String get profileGoalGeneralFitness => 'Forme générale';

  @override
  String get profileGoalBuildMuscle => 'Prendre du muscle';

  @override
  String get profileGoalGetStronger => 'Gagner en force';

  @override
  String get profileLevel => 'Expérience';

  @override
  String get profileLevelBeginner => 'Débutant';

  @override
  String get profileLevelIntermediate => 'Intermédiaire';

  @override
  String get profileLevelAdvanced => 'Avancé';

  @override
  String get profileDays => 'Jours par semaine';

  @override
  String get profileMinutes => 'Séance habituelle';

  @override
  String get profileSplit => 'Split';

  @override
  String get profileSplitAuto => 'Auto';

  @override
  String get profileSplitFullBody => 'Corps entier';

  @override
  String get profileSplitUpperLower => 'Haut / bas';

  @override
  String get profileSplitPushPullLegs => 'Push / pull / jambes';

  @override
  String profileSplitAutoHint(String split, int days) {
    return 'Auto donne $split à $days jours par semaine';
  }

  @override
  String get profileRir => 'Effort visé sur les séries de travail';

  @override
  String get profileRirHint =>
      'Les séries de travail ont un RIR (ou RPE) visé. Les échauffements, jamais.';

  @override
  String get profileVariety => 'Variété des exercices';

  @override
  String get profileVarietyLow => 'Faible';

  @override
  String get profileVarietyMedium => 'Moyenne';

  @override
  String get profileVarietyHigh => 'Élevée';

  @override
  String get profileVarietyHint =>
      'Faible garde tes mouvements habituels ; élevée les change d’une séance à l’autre';

  @override
  String get profileExercises => 'Préférences d’exercices';

  @override
  String get profileExercisesEmpty =>
      'Marque des exercices depuis la séance sur mesure : favori, moins souvent ou jamais.';

  @override
  String get profilePrefFavorite => 'Favori';

  @override
  String get profilePrefLess => 'Moins souvent';

  @override
  String get profilePrefNever => 'Jamais';

  @override
  String get profilePrefClear => 'Sans préférence';

  @override
  String get profileSettingsGroup => 'Entraînement';

  @override
  String profileSettingsSubtitle(String goal, int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days jours',
      one: '$days jour',
    );
    return '$goal · $_temp0 par semaine';
  }

  @override
  String get settingsDistanceUnit => 'Unité de distance';

  @override
  String get settingsDistanceKm => 'Kilomètres (km)';

  @override
  String get settingsDistanceMi => 'Miles (mi)';

  @override
  String get settingsWeightStep => 'Pas des poids suggérés';

  @override
  String get settingsWeightStepUsual => 'Automatique';

  @override
  String get settingsWeightStepHint =>
      'Les poids suggérés (échauffements, progression, séances sur mesure, montre) sont arrondis à ce pas ; avec 1 kg, ils ne proposent jamais 17,5 kg. Automatique suit les poids de ta salle, sinon tes disques, sinon 2,5 kg (5 lb). Les poids indiqués pour ta salle passent toujours en premier. Tu peux toujours saisir n’importe quel poids, et ton journal ne change jamais.';

  @override
  String get settingsDistanceHint =>
      'Les distances sont toujours conservées en mètres. Tant que tu ne choisis pas d’unité, elle suit ton unité de poids.';

  @override
  String get settingsTrackEffort => 'Suivre l’effort (RIR/RPE)';

  @override
  String get settingsTrackEffortOn =>
      'Les séries de travail demandent les reps en réserve là où le plan fixe une cible.';

  @override
  String get settingsTrackEffortOff =>
      'Pas de colonne, de cible ni de question sur l’effort, ni ici ni sur la montre. La progression se fait sur les reps et le poids. L’effort déjà noté reste enregistré.';

  @override
  String get planEffortLabel => 'Suivi de l’effort (RIR/RPE)';

  @override
  String get planEffortSetting => 'Comme dans Réglages';

  @override
  String get planEffortOn => 'Activé';

  @override
  String get planEffortOff => 'Désactivé';

  @override
  String get planEffortSettingOnHelp =>
      'Suit les Réglages, où le suivi de l’effort est activé.';

  @override
  String get planEffortSettingOffHelp =>
      'Suit les Réglages, où le suivi de l’effort est désactivé.';

  @override
  String get planEffortOnHelp =>
      'Les séries de travail affichent et demandent l’effort ici, quels que soient les Réglages.';

  @override
  String get planEffortOffHelp =>
      'Pas de cible ni de question sur l’effort ici ; la progression se fait sur les reps et le poids. Les cibles déjà définies restent enregistrées.';

  @override
  String get settingsEffortScale => 'Échelle d’effort';

  @override
  String get settingsEffortRir => 'RIR';

  @override
  String get settingsEffortRpe => 'RPE';

  @override
  String get settingsEffortHint =>
      'Le RIR compte les reps gardées en réserve, le RPE note l’effort sur 10 : RPE = 10 moins RIR, donc RIR 2 fait RPE 8. Changer d’échelle ne modifie que l’affichage et la saisie, jamais ton journal.';

  @override
  String get columnTime => 'Temps';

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
  String get stopwatchStart => 'Lancer le chrono';

  @override
  String get stopwatchStop => 'Arrêter le chrono';

  @override
  String get inputCardio => 'Cardio';

  @override
  String get inputDistance => 'Temps + distance';

  @override
  String get exMeasureDistance => 'Temps et distance';

  @override
  String get exMeasureDistanceHelp =>
      'Du cardio comme la course, le vélo ou le rameur ; l’allure et la vitesse sont calculées pour toi.';

  @override
  String get editCardioTimeHint => 'Temps, ex. 20:00';

  @override
  String editDistanceHint(String unit) {
    return 'Distance ($unit)';
  }

  @override
  String get exRecordDistance => 'Plus loin';

  @override
  String get exRecordDuration => 'Plus long';

  @override
  String get exRecordPace => 'Meilleure allure';

  @override
  String get exChartDistance => 'Distance';

  @override
  String get exChartDuration => 'Temps';

  @override
  String get exChartPace => 'Allure';

  @override
  String get exChartNoCardio => 'Aucun temps ni distance notés.';

  @override
  String get summaryDistance => 'Distance';

  @override
  String get summaryCardioTime => 'Temps de cardio';

  @override
  String get histDistance => 'Distance';

  @override
  String get webToolsTitle => 'MCP et API';

  @override
  String get webToolsSubtitle =>
      'Connecter un assistant ou créer une clé API, sur le web';

  @override
  String get webToolsFailed =>
      'La page web ne s’est pas ouverte. Réessaie avec une connexion.';

  @override
  String get cardioTitle => 'Cardio';

  @override
  String get cardioTodayTitle => 'Cardio du jour';

  @override
  String get cardioWeekTitle => 'Cette semaine';

  @override
  String get cardioProgressTitle => 'Progrès en cardio';

  @override
  String get cardioStartSession => 'Commencer la séance';

  @override
  String get cardioOptional => 'Facultatif';

  @override
  String get cardioSettingsTitle => 'Réglages du cardio';

  @override
  String get cardioSettingsOpen => 'Réglages du cardio';

  @override
  String cardioSessionTitle(String type, String modality) {
    return '$type · $modality';
  }

  @override
  String cardioMinutes(int minutes) {
    return '$minutes min';
  }

  @override
  String get cardioModRun => 'Course en extérieur';

  @override
  String get cardioModTreadmill => 'Tapis de course';

  @override
  String get cardioModRowing => 'Rameur';

  @override
  String get cardioModBike => 'Vélo d’appartement';

  @override
  String get cardioModAirBike => 'Air bike';

  @override
  String get cardioModElliptical => 'Elliptique';

  @override
  String get cardioModStairs => 'Escalier';

  @override
  String get cardioModSkiErg => 'Ski erg';

  @override
  String get cardioModJumpRope => 'Corde à sauter';

  @override
  String get cardioModWalk => 'Marche';

  @override
  String get cardioTypeEasy => 'Facile';

  @override
  String get cardioTypeLong => 'Longue';

  @override
  String get cardioTypeTempo => 'Tempo';

  @override
  String get cardioTypeIntervals => 'Fractionné';

  @override
  String get cardioTypeHills => 'Côtes';

  @override
  String get cardioTypeHiit => 'HIIT';

  @override
  String get cardioTypeRecoveryWalk => 'Marche de récupération';

  @override
  String get cardioTypeRunWalk => 'Course/marche';

  @override
  String get cardioSegWarmup => 'Échauffement';

  @override
  String get cardioSegSteady => 'Continu';

  @override
  String get cardioSegWork => 'Travail';

  @override
  String get cardioSegRecovery => 'Repos';

  @override
  String get cardioSegCooldown => 'Retour au calme';

  @override
  String get cardioSegRun => 'Course';

  @override
  String get cardioSegWalk => 'Marche';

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
    return 'pente $incline %';
  }

  @override
  String cardioRepeats(int count, String what) {
    return '$count × $what';
  }

  @override
  String get cardioWhyHard => 'Une séance dure est prévue cette semaine.';

  @override
  String get cardioWhyEasy => 'Le travail aérobie facile construit ta base.';

  @override
  String get cardioWhyLegs =>
      'Tes jambes sont encore fatiguées par la muscu, donc aujourd’hui c’est facile et ça les ménage.';

  @override
  String get cardioWhyBeforeKey =>
      'Une activité importante approche, donc aujourd’hui c’est facile et ça ménage tes jambes.';

  @override
  String get cardioWhyPlanned => 'C’est dans ton plan du jour.';

  @override
  String get cardioWhyAfterHard =>
      'Hier était dur, donc aujourd’hui c’est facile.';

  @override
  String get cardioWhyWeekDone =>
      'Le cardio de la semaine est fait. Celui-ci est en plus.';

  @override
  String get cardioWhyRunWalk => 'L’étape suivante de ton plan course/marche.';

  @override
  String get cardioPacesOwn => 'Allures d’après tes résultats récents';

  @override
  String get cardioPacesDefault =>
      'Allures de débutant tant que tu n’as pas noté de course';

  @override
  String get cardioByEffort =>
      'Fie-toi à l’effort : note une séance avec une distance pour obtenir des allures';

  @override
  String cardioWeekSessions(int done, int total) {
    return '$done/$total séances';
  }

  @override
  String cardioWeekMinutes(int done, int total) {
    return '$done min sur $total';
  }

  @override
  String cardioWeekStreak(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count semaines d’affilée avant celle-ci',
      one: '$count semaine d’affilée avant celle-ci',
      zero: 'Première semaine',
    );
    return '$_temp0';
  }

  @override
  String get cardioMixHard => 'Dur';

  @override
  String get cardioMixEasy => 'Facile';

  @override
  String get cardioTrainOn => 'S’entraîner sur';

  @override
  String get cardioSuggested => 'Suggéré';

  @override
  String get cardioGoal => 'Objectif';

  @override
  String get cardioGoalLoseFat => 'Perdre du gras';

  @override
  String get cardioGoalFitness => 'Forme générale';

  @override
  String get cardioGoalMuscle => 'Prendre du muscle';

  @override
  String get cardioGoalStrength => 'Gagner en force';

  @override
  String get cardioFocus => 'Course à pied';

  @override
  String get cardioFocusKeepFit => 'Garder la forme';

  @override
  String get cardioFocusBeginner => 'Se mettre à courir';

  @override
  String get cardioFocus5k => '5 km';

  @override
  String get cardioFocus10k => '10 km';

  @override
  String get cardioFavouriteAny => 'Peu importe';

  @override
  String get cardioActivitiesIDo => 'Mes activités';

  @override
  String get cardioActivitiesIDoLine =>
      'Seules celles-ci sont suggérées et planifiées. Tu peux toujours lancer les autres toi-même.';

  @override
  String get cardioActivitiesAll => 'Toutes';

  @override
  String cardioActivitiesAllBut(String name) {
    return 'Toutes sauf : $name';
  }

  @override
  String cardioActivitiesCount(int done, int all) {
    return '$done sur $all';
  }

  @override
  String get cardioSettingsRowAll => 'Toutes les activités';

  @override
  String cardioSettingsRowCount(int done, int all) {
    return '$done/$all activités';
  }

  @override
  String get cardioSave => 'Enregistrer';

  @override
  String cardioSegmentOf(int index, int total) {
    return 'Segment $index sur $total';
  }

  @override
  String cardioNextSegment(String what) {
    return 'Ensuite : $what';
  }

  @override
  String get cardioLastSegment => 'Dernier segment';

  @override
  String get cardioTimerStart => 'Commencer';

  @override
  String get cardioTimerPause => 'Pause';

  @override
  String get cardioTimerResume => 'Reprendre';

  @override
  String get cardioTimerNext => 'Suivant';

  @override
  String get cardioTimerDone => 'Tous les segments sont faits';

  @override
  String cardioTimerLeft(String time) {
    return 'encore $time';
  }

  @override
  String cardioTimerGo(String distance) {
    return 'Fais $distance';
  }

  @override
  String get cardioDetails => 'Détails';

  @override
  String get cardioDetailsTitle => 'Détails du cardio';

  @override
  String get cardioDetailsFor => 'Pour';

  @override
  String get cardioWholeSession => 'Toute la séance';

  @override
  String cardioSegmentNumber(int index) {
    return 'Segment $index';
  }

  @override
  String get cardioInclineField => 'Pente %';

  @override
  String get cardioLevelField => 'Niveau';

  @override
  String get cardioCadenceField => 'Cadence';

  @override
  String get cardioStrokeRateField => 'Fréquence de coups';

  @override
  String get cardioHeartRateField => 'FC moyenne';

  @override
  String get cardioCaloriesField => 'Calories';

  @override
  String get cardioDetailsSaved => 'Détails enregistrés';

  @override
  String get cardioStatsTime => 'Temps par semaine';

  @override
  String get cardioStatsDistance => 'Distance par semaine';

  @override
  String get cardioStatsPace => 'Allure';

  @override
  String get cardioStatsBest => 'Meilleures performances';

  @override
  String get cardioStatsLongest => 'Plus long';

  @override
  String get cardioStatsFarthest => 'Plus loin';

  @override
  String get cardioStatsByModality => 'Par type';

  @override
  String cardioStatsSessions(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count séances',
      one: '$count séance',
    );
    return '$_temp0';
  }

  @override
  String get cardioNoHistory => 'Aucun cardio';

  @override
  String get cardioNoHistoryBody =>
      'Fais la séance du jour et tes progrès s’affichent ici.';

  @override
  String cardioHistoryCardLine(int minutes) {
    return '$minutes min de cardio cette semaine';
  }

  @override
  String get cardioHistoryCardNone => 'Aucun cardio cette semaine';

  @override
  String cardioDistanceLabel(String distance) {
    return '$distance';
  }

  @override
  String get cardioHalfMarathon => 'Semi-marathon';

  @override
  String get cardioStartFailed => 'Impossible de commencer la séance';

  @override
  String get cardioModSwim => 'Natation';

  @override
  String get cardioModCycle => 'Vélo en extérieur';

  @override
  String get cardioModHike => 'Randonnée';

  @override
  String get cardioModOther => 'Autre activité';

  @override
  String get cardioPacesDefaultSwim =>
      'Allures de débutant tant que tu n’as pas noté de séance de natation';

  @override
  String get cardioElevationField => 'Dénivelé positif (m)';

  @override
  String get cardioPoolField => 'Longueur du bassin (m)';

  @override
  String get cardioLapsField => 'Longueurs';

  @override
  String get cardioStrokeField => 'Nage';

  @override
  String get cardioEffortField => 'Effort (1–10)';

  @override
  String get cardioStrokeFreestyle => 'Crawl';

  @override
  String get cardioStrokeBreaststroke => 'Brasse';

  @override
  String get cardioStrokeBackstroke => 'Dos crawlé';

  @override
  String get cardioStrokeButterfly => 'Papillon';

  @override
  String get cardioStrokeMixed => 'Mixte';

  @override
  String get cardioLogSession => 'Noter une séance';

  @override
  String get cardioLogTitle => 'Noter une séance';

  @override
  String get cardioLogActivity => 'Activité';

  @override
  String get cardioLogName => 'Qu’as-tu fait ?';

  @override
  String get cardioLogNameHint => 'Foot, tennis, yoga, escalade…';

  @override
  String get cardioLogTime => 'Temps (minutes, ou 1:05:00)';

  @override
  String cardioLogDistance(String unit) {
    return 'Distance ($unit)';
  }

  @override
  String get cardioLogToday => 'Aujourd’hui';

  @override
  String get cardioLogYesterday => 'Hier';

  @override
  String get cardioLogMissing => 'Saisis la durée.';

  @override
  String get cardioLogNameMissing => 'Donne un nom à l’activité.';

  @override
  String cardioLogSaved(String name) {
    return 'Noté : $name';
  }

  @override
  String get cardioLogFailed => 'Impossible de noter la séance. Réessaie.';

  @override
  String get tipDeloadBannerPlain => 'Deload · va plus léger aujourd’hui.';

  @override
  String tipIntroBanner(String rir) {
    return 'Semaine d’intro · RIR $rir ou plus. Reste bien loin de l’échec.';
  }

  @override
  String tipIntroBannerRpe(String rpe) {
    return 'Semaine d’intro · RPE $rpe au plus. Reste bien loin de l’échec.';
  }

  @override
  String get tipIntroBannerPlain =>
      'Semaine d’intro · reste bien loin de l’échec.';

  @override
  String get tipIntro => 'semaine d’intro, pas d’augmentation';

  @override
  String rirAtLeast(String rir) {
    return 'RIR $rir+';
  }

  @override
  String rpeAtMost(String rpe) {
    return 'RPE ≤$rpe';
  }

  @override
  String get weekKindTitle => 'Type de semaine';

  @override
  String get weekKindNormal => 'Normale';

  @override
  String get weekKindIntro => 'Intro';

  @override
  String get weekKindDeload => 'Deload';

  @override
  String get weekKindNormalHelp =>
      'Entraîne-toi à l’effort visé par le plan. La progression est suivie.';

  @override
  String get weekKindIntroHelp =>
      'Une première semaine facile. Reste bien en dessous de l’effort visé ; rien ne compte comme manqué et les poids n’augmentent pas.';

  @override
  String get weekKindDeloadHelp =>
      'Une semaine plus légère pour récupérer. Les poids baissent ; rien ne compte comme manqué ni comme un recul.';

  @override
  String get weekKindLooksLighter =>
      'Les cibles de cette semaine sont plus légères que celles de la semaine d’avant. C’est un deload ?';

  @override
  String weekKindThisWeek(String unit) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'Ce cycle',
      'other': 'Cette semaine',
    });
    return '$_temp0';
  }

  @override
  String get historyIntroWeekNote =>
      'Fait en semaine d’intro : ne compte pas dans la progression.';

  @override
  String get historyDeloadWeekNote =>
      'Fait en semaine de deload : ne compte pas dans la progression.';

  @override
  String weeklyProgressEasy(String kind) {
    return 'Semaine : $kind';
  }

  @override
  String get editLoggedSet => 'Modifier la série';

  @override
  String get gpsTrack => 'Suivre avec le GPS';

  @override
  String get gpsTrackWhy =>
      'Mesure la distance et trace ton parcours. Ta position n’est lue que pendant l’enregistrement de cette séance, et le parcours reste sur ce téléphone.';

  @override
  String get gpsAskFailed =>
      'L’accès à la position est nécessaire pour le suivi GPS.';

  @override
  String get gpsDenied =>
      'L’accès à la position est désactivé pour Sore Today. Autorise-le dans Réglages, ou note la distance à la main.';

  @override
  String get gpsReduced =>
      'La position exacte est désactivée, donc le parcours serait très imprécis. Active-la dans Réglages, ou note la distance à la main.';

  @override
  String get gpsServicesOff =>
      'Le service de localisation est désactivé sur ce téléphone. Active-le dans Réglages, ou note la distance à la main.';

  @override
  String get gpsNoBackground =>
      'Ce téléphone n’enregistre pas le parcours avec l’écran verrouillé. Garde Sore Today à l’écran, ou note la distance à la main.';

  @override
  String get gpsLost =>
      'GPS arrêté : l’accès à la position a été désactivé. Note le reste à la main.';

  @override
  String get gpsOpenSettings => 'Ouvrir les Réglages';

  @override
  String get gpsByHand => 'Noter à la main';

  @override
  String get gpsAutoPause => 'Pause auto à l’arrêt';

  @override
  String get gpsAutoPaused => 'En pause auto';

  @override
  String get gpsWaiting => 'En attente du GPS…';

  @override
  String get gpsWeak => 'Signal GPS faible';

  @override
  String get gpsOk => 'GPS';

  @override
  String get gpsDistance => 'Distance';

  @override
  String get gpsMovingTime => 'Temps en mouvement';

  @override
  String get gpsPace => 'Allure';

  @override
  String get gpsAvgPace => 'Allure moy.';

  @override
  String get gpsSpeed => 'Vitesse';

  @override
  String get gpsAvgSpeed => 'Vitesse moy.';

  @override
  String get gpsClimb => 'Dénivelé';

  @override
  String gpsMeters(int meters) {
    return '$meters m';
  }

  @override
  String gpsToGo(String distance) {
    return 'encore $distance';
  }

  @override
  String get gpsNotificationTitle => 'Enregistrement de ton parcours';

  @override
  String get gpsNotificationText => 'Sore Today utilise le GPS pour ta sortie.';

  @override
  String get gpsRoute => 'Parcours';

  @override
  String get gpsSplits => 'Intermédiaires';

  @override
  String gpsSplitKm(int number) {
    return 'Km $number';
  }

  @override
  String gpsSplitMile(int number) {
    return 'Mile $number';
  }

  @override
  String get gpsRoutesTitle => 'Parcours GPS';

  @override
  String gpsRoutesHint(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count parcours sur ce téléphone',
      one: '$count parcours sur ce téléphone',
      zero: 'Aucun parcours sur ce téléphone',
    );
    return '$_temp0. Seuls la distance, le temps, le dénivelé et les temps intermédiaires sont synchronisés.';
  }

  @override
  String get gpsDeleteRoutes => 'Supprimer tous les parcours';

  @override
  String get gpsDeleteRoutesBody =>
      'Les cartes de tes sorties sont supprimées définitivement de ce téléphone. Leur distance, temps, dénivelé et temps intermédiaires restent dans ton historique.';

  @override
  String get gpsRoutesInBackup => 'Inclure les parcours dans les sauvegardes';

  @override
  String get gpsRoutesInBackupHint =>
      'Désactivé : une sauvegarde garde la distance, le temps, le dénivelé et les temps intermédiaires, pas tes lieux de passage.';

  @override
  String get heartRateTitle => 'Fréquence cardiaque';

  @override
  String get heartZonesTitle => 'Zones cardiaques';

  @override
  String get heartZonesAutomatic => 'Automatiques';

  @override
  String get heartZonesManual => 'Les tiennes';

  @override
  String get heartZonesUnknown => 'Pas encore connues';

  @override
  String get heartZonesUnknownHint =>
      'Connecte Apple Health pour ta fréquence cardiaque au repos et ajoute ton année de naissance ou ta fréquence cardiaque max.';

  @override
  String heartZonesZone2(String range) {
    return 'Zone 2 : $range';
  }

  @override
  String heartZoneName(int zone) {
    return 'Zone $zone';
  }

  @override
  String get heartZonesFrom => 'Calculées d’après';

  @override
  String get heartZonesBirthYear => 'Année de naissance';

  @override
  String get heartZonesMax => 'Fréquence cardiaque max';

  @override
  String get heartZonesMaxHint => 'Vide : estimée d’après ton âge.';

  @override
  String get heartZonesOwn => 'Tes propres zones';

  @override
  String get heartZonesOwnHint =>
      'Les battements par minute les plus bas des zones 2 à 5, ex. 133,146,159,172. Vide : automatique.';

  @override
  String get heartZoneAlerts => 'Alertes de zone sur Apple Watch';

  @override
  String get heartZoneAlertsHint =>
      'Une vibration au poignet après 20 secondes hors de la zone visée d’un segment.';

  @override
  String get devicesTitle => 'Appareils';

  @override
  String get devicesSignalLive => 'Appareils : en direct';

  @override
  String get devicesSignalTrouble => 'Appareils : pas de réponse';

  @override
  String get devicesSignalOff => 'Appareils : non connectés';

  @override
  String get devicesWatch => 'Apple Watch';

  @override
  String get devicesWatchUses => 'Tes séries et le minuteur de repos';

  @override
  String get devicesWatchUsesHeart =>
      'Tes séries, le minuteur de repos et la fréquence cardiaque';

  @override
  String get devicesStrapUses => 'Fréquence cardiaque';

  @override
  String get devicesStrapUsesWatch =>
      'Fréquence cardiaque, aussi sur ta montre';

  @override
  String get devicesLive => 'En direct';

  @override
  String get devicesNotResponding => 'Pas de réponse';

  @override
  String get devicesNotRespondingHint =>
      'L’app de la montre est fermée, ou la montre est hors de portée ou pas à ton poignet. Ce que tu y notes arrive dès son retour.';

  @override
  String get devicesNotOpen => 'Pas ouverte';

  @override
  String get devicesNotOpenHint =>
      'Ouvre l’app sur ta montre pour y suivre cette séance.';

  @override
  String get devicesConnecting => 'Connexion…';

  @override
  String get devicesNoHeartRate => 'Pas de fréquence cardiaque';

  @override
  String get devicesNoHeartRateHint =>
      'Connectée, mais aucun battement n’arrive. Humidifie les électrodes et vérifie que la ceinture est bien ajustée.';

  @override
  String get devicesLost => 'Connexion perdue';

  @override
  String get devicesLostHint =>
      'Elle se reconnecte toute seule. Garde la ceinture sur toi et près de ton téléphone.';

  @override
  String devicesBpm(int bpm) {
    return '$bpm bpm';
  }

  @override
  String devicesBattery(int percent) {
    return 'Batterie $percent %';
  }

  @override
  String get devicesOpenOnWatch => 'Ouvrir sur la montre';

  @override
  String get devicesOpenAsked => 'Demande d’ouverture envoyée à la montre.';

  @override
  String get devicesOpenFailed => 'Montre injoignable.';

  @override
  String get devicesStrapSettings => 'Réglages de fréquence cardiaque';

  @override
  String get watchLiveTitle => 'En direct de l’Apple Watch';

  @override
  String get watchLiveWaiting => 'En attente de l’Apple Watch…';

  @override
  String get watchLivePause => 'Pause';

  @override
  String get watchLiveResume => 'Reprendre';

  @override
  String get watchLiveNext => 'Segment suivant';

  @override
  String get watchLiveEnd => 'Terminer';

  @override
  String watchLiveZone(int zone) {
    return 'ZONE $zone';
  }

  @override
  String watchLiveLeft(String amount) {
    return 'encore $amount';
  }

  @override
  String watchLiveOf(int segment, int segments) {
    return '$segment sur $segments';
  }

  @override
  String get watchLivePaused => 'En pause';

  @override
  String get watchLiveEstimate => 'est.';

  @override
  String get cardioStatsZones => 'Temps par zone de fréquence cardiaque';

  @override
  String cardioStatsOnTarget(int percent) {
    return '$percent % du temps de zone prévu dans la cible';
  }

  @override
  String get heartRateSourceTitle => 'Source de fréquence cardiaque';

  @override
  String get heartRateSourceAutomatic => 'Automatique';

  @override
  String get heartRateSourceWatch => 'Apple Watch';

  @override
  String get heartRateSourceStrap => 'Ceinture Bluetooth';

  @override
  String get heartRateSourceNone => 'Aucune';

  @override
  String heartRateUsingStrap(String strap) {
    return 'Source : $strap ; Apple Watch quand la ceinture n’est pas portée';
  }

  @override
  String get heartRateUsingWatch =>
      'Source : Apple Watch ; une ceinture jumelée ici passe en premier';

  @override
  String get heartRateUsingWatchOnly =>
      'Seulement l’Apple Watch, même avec une ceinture';

  @override
  String heartRateUsingStrapOnly(String strap) {
    return 'Seulement $strap ; pas de fréquence cardiaque quand elle n’est pas portée';
  }

  @override
  String get heartRateNoStrap => 'Jumelle une ceinture ci-dessous';

  @override
  String get heartRateUsingNone =>
      'Pas de fréquence cardiaque pendant les séances';

  @override
  String get strapTitle => 'Ceinture Bluetooth';

  @override
  String get strapForget => 'Oublier';

  @override
  String get strapFind => 'Trouver une ceinture';

  @override
  String get strapFindHint =>
      'Polar, Garmin, Wahoo ou toute ceinture cardio standard';

  @override
  String get strapConnected => 'Connectée';

  @override
  String get strapConnecting => 'Connexion…';

  @override
  String get strapDisconnected => 'Non connectée';

  @override
  String get strapNotUsed => 'Non utilisée';

  @override
  String get strapScanFailed =>
      'Le Bluetooth est désactivé ou non autorisé pour Sore Today';

  @override
  String get strapSearching => 'Recherche… mets la ceinture pour la réveiller';

  @override
  String get strapTapToPair => 'Touche ta ceinture pour la jumeler';

  @override
  String strapSignal(int bars) {
    return 'Signal $bars/4';
  }

  @override
  String get watchConflictTitle => 'Séance depuis l’Apple Watch';

  @override
  String watchConflictBody(String name) {
    return 'Ta montre a commencé « $name » alors qu’une autre séance était ouverte sur ce téléphone. Garder les deux séances, ou mettre les séries de la montre dans celle ouverte ici ?';
  }

  @override
  String get watchConflictKeepBoth => 'Garder les deux';

  @override
  String get watchConflictMerge => 'Fusionner';

  @override
  String get cardioChooseActivity => 'Choisir une activité';

  @override
  String get cardioChooseActivityLine =>
      'N’importe quelle activité, avec ou sans objectif';

  @override
  String cardioGroupAtGym(String gym) {
    return 'À « $gym »';
  }

  @override
  String get cardioGroupMachines => 'Machines';

  @override
  String get cardioGroupNoEquipment => 'Sans équipement';

  @override
  String get cardioGroupElsewhere => 'Pas dans cette salle';

  @override
  String get cardioGroupSkipped => 'Pas dans tes activités';

  @override
  String get cardioGroupElsewhereLine =>
      'Proposées quand même, pour quand tu es ailleurs';

  @override
  String get cardioGoalTitle => 'Objectif';

  @override
  String get cardioGoalNone => 'Sans objectif';

  @override
  String get cardioGoalTime => 'Temps';

  @override
  String get cardioGoalDistance => 'Distance';

  @override
  String get cardioGoalNoneLine => 'Dure jusqu’à ce que tu l’arrêtes.';

  @override
  String get cardioGoalCustom => 'Perso';

  @override
  String get cardioGoalMinutesField => 'Minutes';

  @override
  String cardioGoalDistanceField(String unit) {
    return 'Distance ($unit)';
  }

  @override
  String get cardioGoalInvalid => 'Saisis un nombre supérieur à zéro.';

  @override
  String get cardioGoalStart => 'Commencer';

  @override
  String get cardioGoalUnmeasuredLine =>
      'Rien ne mesure la distance ici : termine quand ta machine l’affiche.';

  @override
  String cardioFreeName(String activity, String goal) {
    return '$activity · $goal';
  }

  @override
  String cardioGoalOf(String goal) {
    return 'Objectif $goal';
  }

  @override
  String get cardioGoalOpenLive => 'Sans objectif : termine quand tu veux';

  @override
  String get cardioGoalReached => 'Objectif atteint. Continue ou termine.';

  @override
  String get cardioGoalElapsed => 'Écoulé';

  @override
  String get cardioTimerFinish => 'Terminer';

  @override
  String get cardioGoalDone =>
      'Cardio fini. Termine la séance pour l’enregistrer.';

  @override
  String get cardioSuggestedToday => 'Suggéré pour aujourd’hui';

  @override
  String get cardioActivitiesTitle => 'Commencer une activité';

  @override
  String get cardioActivitiesLine =>
      'Pars librement, fixe un objectif ou laisse l’app te guider.';

  @override
  String get cardioMoreActivities => 'Plus d’activités';

  @override
  String get cardioFewerActivities => 'Moins d’activités';

  @override
  String get cardioWayJustGo => 'Libre';

  @override
  String get cardioWayGoal => 'Avec objectif';

  @override
  String get cardioWayGuided => 'Composer';

  @override
  String get cardioJustGoLine =>
      'Commence maintenant. L’app ne mesure que ton temps, ta distance et ta fréquence cardiaque.';

  @override
  String get cardioJustGoLineNoDistance =>
      'Commence maintenant. L’app ne mesure que ton temps et ta fréquence cardiaque.';

  @override
  String get cardioGoalWayLine =>
      'Montre ce qui reste. Pas d’allure ni de zone à tenir.';

  @override
  String get cardioGuidedShorter => 'Plus court';

  @override
  String get cardioGuidedLonger => 'Plus long';

  @override
  String get cardioIntentFatBurn => 'Brûler du gras';

  @override
  String get cardioIntentEndurance => 'Endurance';

  @override
  String get cardioIntentTempo => 'Tempo';

  @override
  String get cardioIntentIntervals => 'Fractionné';

  @override
  String cardioRangeBpm(int low, int high) {
    return '$low–$high bpm';
  }

  @override
  String cardioRangeUpTo(int high) {
    return 'Jusqu’à $high bpm';
  }

  @override
  String cardioRangeFrom(int low) {
    return '$low bpm et plus';
  }

  @override
  String get cardioTalkFull => 'Tu peux parler en phrases entières';

  @override
  String get cardioTalkShort => 'Tu peux parler en phrases courtes';

  @override
  String get cardioTalkFew => 'Quelques mots à la fois seulement';

  @override
  String get cardioTalkNone => 'Trop dur pour parler';

  @override
  String get cardioRangeWordsNote =>
      'Sans source de fréquence cardiaque ou sans tes zones, chaque plage est décrite par les sensations.';

  @override
  String cardioGuidedName(String intent, int minutes) {
    return '$intent · $minutes min';
  }

  @override
  String get builderStartFrom => 'Partir de';

  @override
  String get builderTemplateCustom => 'Perso';

  @override
  String get builderBlocks => 'Blocs';

  @override
  String builderTotal(String time) {
    return 'Total $time';
  }

  @override
  String get builderAddBlock => 'Ajouter un bloc';

  @override
  String get builderIntervalSet => 'Bloc de fractionné';

  @override
  String builderIntervalTitle(int rounds, String work, String rest) {
    return '$rounds × $work / $rest';
  }

  @override
  String get builderWork => 'Travail';

  @override
  String get builderRest => 'Repos';

  @override
  String get builderRounds => 'Tours';

  @override
  String get builderFewerRounds => 'Moins de tours';

  @override
  String get builderMoreRounds => 'Plus de tours';

  @override
  String get builderRestAfterLast => 'Repos après le dernier tour';

  @override
  String get builderByTime => 'Temps';

  @override
  String get builderByDistance => 'Distance';

  @override
  String get builderTarget => 'Cible';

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
  String get builderDone => 'OK';

  @override
  String get builderRemoveBlock => 'Retirer le bloc';

  @override
  String builderBlockRemoved(String block) {
    return 'Retiré : $block';
  }

  @override
  String get builderReorder => 'Glisser pour réordonner';

  @override
  String get builderEmpty => 'Ajoute un bloc pour composer la séance.';

  @override
  String get builderSaveRoutine => 'Enregistrer comme routine';

  @override
  String builderRoutineSaved(String name) {
    return '« $name » est dans tes routines';
  }

  @override
  String get builderEditSession => 'Modifier la séance';

  @override
  String get builderEditTitle => 'Séance de cardio';

  @override
  String get builderReadinessLow =>
      'Ta Forme est basse aujourd’hui : « Brûler du gras » et une séance plus courte sont choisis. Tous les modèles restent possibles.';

  @override
  String get cardioTargetLabel => 'Reste dans';

  @override
  String get cardioTargetIn => 'Dans la plage';

  @override
  String get cardioTargetBelow => 'Sous la plage : accélère';

  @override
  String get cardioTargetAbove => 'Au-dessus : ralentis';

  @override
  String get cardioTargetNoHeart => 'Pas encore de fréquence cardiaque';

  @override
  String cardioSegmentLeft(String time) {
    return 'encore $time';
  }

  @override
  String get cardioStrokeNotSet => 'Non définie';

  @override
  String get cardioStrokeTitle => 'Nage';

  @override
  String get cardioStatsActivity => 'Activité';

  @override
  String summaryInRange(String intent, int inRange, int total) {
    return '$intent : $inRange min dans la plage sur $total';
  }

  @override
  String get pgGoalEyebrow => 'Ton objectif';

  @override
  String get pgGoalNone => 'Choisis un objectif';

  @override
  String get pgGoalNoneHint => 'Progrès met en premier ce qui compte pour lui.';

  @override
  String get pgGoalHintBuildMuscle =>
      'Les muscles qui progressent et ceux qui stagnent viennent en premier.';

  @override
  String get pgGoalHintGetStronger =>
      'Tes grands mouvements et leur évolution viennent en premier.';

  @override
  String get pgGoalHintLoseFat =>
      'Le poids du corps et la force conservée viennent en premier.';

  @override
  String get pgGoalHintGeneralFitness =>
      'La régularité et le cardio viennent en premier.';

  @override
  String get pgGoalChange => 'Changer';

  @override
  String get pgGoalPick => 'Choisir';

  @override
  String get pvOverview => 'Aperçu';

  @override
  String get pvHistory => 'Historique';

  @override
  String get pvFirstTitle => 'Tes progrès s’affichent ici';

  @override
  String get pvFirstBody =>
      'Après quelques séances, tu vois quels muscles progressent, comment évoluent tes mouvements clés et tes séries par semaine.';

  @override
  String get pvFirstAction => 'Commencer ta première séance';

  @override
  String get pvNotEnough => 'Pas encore assez de données';

  @override
  String get pvNotEnoughMuscle =>
      'Un muscle s’affiche une fois que ses exercices ont été faits dans chacune des deux dernières périodes de 4 semaines.';

  @override
  String get pvNotEnoughStrength =>
      'Tes mouvements clés s’affichent une fois que chacun a été fait plusieurs fois dans chacune des deux dernières périodes de 4 semaines.';

  @override
  String get pvNotEnoughWeight =>
      'Pèse-toi quelques fois sur deux semaines pour voir où va ton poids.';

  @override
  String get pvNotEnoughTraining =>
      'Entraîne-toi encore quelques semaines pour comparer avec les précédentes.';

  @override
  String get pvNothingRecent => 'Aucune séance en 4 semaines';

  @override
  String get pvNothingRecentBody =>
      'Commences-en une et tes chiffres repartent d’ici.';

  @override
  String get pvMuscleGrowing => 'Tu progresses';

  @override
  String pvMuscleGrowingBody(int up, int assessed) {
    return 'Muscles avec plus de poids ou de reps : $up sur $assessed.';
  }

  @override
  String get pvMuscleHolding => 'C’est stable';

  @override
  String pvMuscleHoldingBody(int up, int assessed) {
    return 'Muscles en progrès : $up sur $assessed ; la plupart ont tenu leurs chiffres.';
  }

  @override
  String get pvMuscleSlipping => 'Des muscles ont reculé';

  @override
  String pvMuscleSlippingBody(int down, int assessed) {
    return 'Muscles en baisse : $down sur $assessed. « Force » montre lesquels et pourquoi.';
  }

  @override
  String get pvStrengthUp => 'Tu gagnes en force';

  @override
  String pvStrengthUpBody(String change) {
    return 'Tes mouvements clés progressent : $change par rapport aux 4 semaines d’avant.';
  }

  @override
  String get pvStrengthHolding => 'Ta force est stable';

  @override
  String pvStrengthHoldingBody(String change) {
    return 'Tes mouvements clés ont peu bougé : $change, dans la variation normale d’un jour à l’autre.';
  }

  @override
  String get pvStrengthDown => 'Tes charges ont baissé';

  @override
  String pvStrengthDownBody(String change) {
    return 'Tes mouvements clés : $change par rapport aux 4 semaines d’avant.';
  }

  @override
  String get pvLosingKept => 'Poids en baisse, force conservée';

  @override
  String pvLosingKeptBody(String rate) {
    return '$rate par semaine, et tes mouvements clés ont tenu.';
  }

  @override
  String get pvLosingSlipping => 'Poids en baisse, charges aussi';

  @override
  String pvLosingSlippingBody(String rate) {
    return '$rate par semaine, mais tes mouvements clés ont baissé.';
  }

  @override
  String get pvLosing => 'Poids en baisse';

  @override
  String pvLosingBody(String rate) {
    return '$rate par semaine. Tes mouvements clés s’affichent ici dès qu’il y en a quelques-uns.';
  }

  @override
  String get pvWeightHolding => 'Poids stable';

  @override
  String get pvWeightGoingUp => 'Poids en hausse';

  @override
  String pvWeightRateBody(String rate) {
    return '$rate par semaine sur les 4 dernières semaines.';
  }

  @override
  String get pvTrainingMore => 'Tu t’entraînes plus souvent';

  @override
  String get pvTrainingSteady => 'Entraînement régulier';

  @override
  String get pvTrainingLess => 'Tu t’entraînes moins souvent';

  @override
  String get pvTrainingBody =>
      'Jours d’entraînement des 4 dernières semaines par rapport aux 4 d’avant.';

  @override
  String pvFigWorkouts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'séances',
      one: 'séance',
    );
    return '$_temp0';
  }

  @override
  String get pvFigHardSets => 'séries dures';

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
  String get pvFigBodyWeight => 'poids du corps';

  @override
  String get pvFigPerWeek => 'par semaine';

  @override
  String get pvWeeklyTitle => 'Jours d’entraînement par semaine';

  @override
  String get pvWeeklySub => '8 dernières semaines';

  @override
  String pvWeeklyStreak(int count) {
    return '8 dernières semaines · $count d’affilée';
  }

  @override
  String get pvStrength => 'Force';

  @override
  String pvMusclesUp(int up, int assessed) {
    return 'Muscles en progrès : $up sur $assessed';
  }

  @override
  String pvBestGain(String muscle, String change) {
    return 'Meilleur gain : $muscle $change';
  }

  @override
  String pvMuscleWentDown(String muscle, String change) {
    return 'En baisse : $muscle, $change.';
  }

  @override
  String get pvStrengthWindow =>
      '4 dernières semaines par rapport aux 4 d’avant';

  @override
  String get pvBody => 'Corps';

  @override
  String get pvNoWeighIns => 'Aucune pesée';

  @override
  String get pvNoWeighInsSub => 'Note ton poids pour voir sa tendance';

  @override
  String get pvLogWeight => 'Noter le poids';

  @override
  String pvRateAWeek(String rate) {
    return '$rate par semaine';
  }

  @override
  String get pvRateUnknown => 'Encore quelques pesées pour voir la tendance';

  @override
  String get pvCardio => 'Cardio';

  @override
  String pvCardioMinutes(int minutes) {
    return '$minutes min cette semaine';
  }

  @override
  String get pvCardioNone => 'Aucun cardio cette semaine';

  @override
  String get pvCardioSub => 'Minutes par semaine, 8 dernières semaines';

  @override
  String get pvMore => 'Plus';

  @override
  String get pvRecovery => 'Récupération';

  @override
  String get pvRecoverySub => 'L’état de repos de chaque muscle';

  @override
  String get pvRecords => 'Records';

  @override
  String pvRecordsSub(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ces 4 dernières semaines',
      one: '$count ces 4 dernières semaines',
      zero: 'Aucun ces 4 dernières semaines',
    );
    return '$_temp0';
  }

  @override
  String get pvRecordsEmpty =>
      'Aucun record. Ils s’affichent ici quand une série dépasse ta meilleure.';

  @override
  String get recSearchHint => 'Chercher un exercice';

  @override
  String get recLifts => 'Muscu';

  @override
  String get recCardio => 'Cardio';

  @override
  String recNoMatch(String query) {
    return 'Aucun record ne correspond à « $query ».';
  }

  @override
  String get pvExercises => 'Exercices';

  @override
  String get pvExercisesSub => 'Tous les mouvements et leur historique';

  @override
  String get pvRange4w => '4 semaines';

  @override
  String get pvRange3m => '3 mois';

  @override
  String get pvRange1y => '1 an';

  @override
  String pvRangeWindow(String range) {
    return '$range par rapport aux $range d’avant';
  }

  @override
  String pvLiftsSubRange(String window) {
    return '1RM estimé, meilleur sur $window';
  }

  @override
  String get pgWindow => '4 dernières semaines par rapport aux 4 d’avant';

  @override
  String get pgLastFourWeeks => '4 dernières semaines';

  @override
  String get pgMuscleTitle => 'Progrès par muscle';

  @override
  String get pgMuscleEmpty =>
      'Fais les mêmes exercices quelques semaines pour voir quels muscles progressent et lesquels stagnent.';

  @override
  String get pgMuscleGroupAttention => 'À surveiller';

  @override
  String get pgMuscleGroupProgressing => 'En progrès';

  @override
  String get pgMuscleGroupHolding => 'Stables';

  @override
  String get pgMuscleGroupNoData => 'Pas encore assez de données';

  @override
  String get pgStatusProgressing => 'En progrès';

  @override
  String get pgStatusHolding => 'Stable';

  @override
  String get pgStatusStagnating => 'Stagne';

  @override
  String get pgStatusDeclining => 'En baisse';

  @override
  String get pgStatusNoData => 'Pas assez de données';

  @override
  String pgReasonLift(String exercise, String before, String after) {
    return '$exercise : $before → $after';
  }

  @override
  String pgReasonStagnating(String sets) {
    return 'Mêmes chiffres avec $sets séries par semaine';
  }

  @override
  String pgReasonLessWork(String before, String after) {
    return 'Force conservée avec moins de séries ($before → $after par semaine)';
  }

  @override
  String pgReasonMixed(String up, String down) {
    return '$up en hausse, $down en baisse';
  }

  @override
  String get pgReasonNotRecently => 'Pas travaillé ces 4 dernières semaines';

  @override
  String get pgReasonTooFew =>
      'Trop peu de séances du même exercice pour comparer';

  @override
  String get pgReasonNoLoads => 'Aucun poids noté à comparer';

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
      'Meilleure série de chaque exercice, avant → récent';

  @override
  String pgMuscleSheetSets(String before, String after) {
    return 'Séries par semaine : $before → $after';
  }

  @override
  String get pgMuscleSheetNote =>
      'Comparaison selon le 1RM estimé, les reps en réserve étant comptées quand elles sont notées sur chaque série. Les échauffements, les semaines de deload et d’intro et les exercices faits dans une seule des deux périodes ne comptent pas.';

  @override
  String get pgVolumeTitle => 'Séries par semaine et par muscle';

  @override
  String get pgVolumeSub =>
      '4 dernières semaines · bande : les 10–20 séries que visent beaucoup de pratiquants';

  @override
  String get pgVolumeEmpty => 'Aucune série ces 4 dernières semaines.';

  @override
  String get pgLiftsTitle => 'Mouvements clés';

  @override
  String get pgLiftsSub =>
      '1RM estimé, meilleur des 4 dernières semaines par rapport aux 4 d’avant';

  @override
  String get pgLiftsEmpty =>
      'Fais les mêmes mouvements quelques semaines pour voir leur évolution.';

  @override
  String get pgKeptTitle => 'Force';

  @override
  String pgKeptYes(String change) {
    return 'Tes mouvements clés ont tenu ($change)';
  }

  @override
  String pgKeptNo(String change) {
    return 'Tes mouvements clés ont baissé ($change)';
  }

  @override
  String get pgKeptEmpty =>
      'Note les mêmes mouvements quelques semaines pour voir si ta force tient.';

  @override
  String get pgWeightTitle => 'Tendance du poids du corps';

  @override
  String pgWeightRate(String amount) {
    return '$amount par semaine';
  }

  @override
  String pgWeightBasis(int count, int days) {
    return '$count pesées sur $days jours';
  }

  @override
  String pgWeightGoalWeeks(String goal, String left, int weeks) {
    return 'Objectif $goal · encore $left · environ $weeks semaines à ce rythme';
  }

  @override
  String pgWeightGoalAway(String goal, String left) {
    return 'Objectif $goal · encore $left · tu t’en éloignes';
  }

  @override
  String get pgWeightGoalNone => 'Fixe un poids visé pour voir ce qu’il reste.';

  @override
  String get pgWeightEmpty =>
      'Pèse-toi au moins 3 fois sur 10 jours pour voir ton rythme.';

  @override
  String get pgFatTitle => 'Masse grasse';

  @override
  String pgFatValue(String percent) {
    return '$percent %';
  }

  @override
  String pgFatChange(String change, String day) {
    return '$change points depuis : $day';
  }

  @override
  String get pgFatOne => 'Une seule mesure pour l’instant';

  @override
  String get pgLastThreeMonths => '3 derniers mois';

  @override
  String pgWeightNoneRecent(String weight, String day) {
    return 'Aucune pesée ces 4 dernières semaines. Dernière : $weight, $day.';
  }

  @override
  String get pgFatOneRecent => 'Une seule valeur ces 3 derniers mois';

  @override
  String pgFatNoneRecent(String day) {
    return 'Dernière : $day ; aucune ces 3 derniers mois';
  }

  @override
  String get pgFatEmpty =>
      'Ajoute une mesure de masse grasse, ou laisse Apple Health l’apporter, pour la suivre ici.';

  @override
  String get cardioLiveHeartRate => 'Fréquence cardiaque';

  @override
  String get cardioLiveBpm => 'BPM';

  @override
  String get cardioLiveTimeInZone => 'Temps en zone';

  @override
  String get cardioLiveAverage => 'Fréquence cardiaque moyenne';

  @override
  String get cardioLiveElapsed => 'Écoulé';

  @override
  String get cardioLiveFinish => 'Terminer';

  @override
  String get cardioLiveOpen => 'Vue en direct';

  @override
  String get cardioLiveMore => 'Distance, allure et segments';

  @override
  String get cardioLiveNoHeart => 'En attente de la fréquence cardiaque';

  @override
  String cardioLiveSource(String source) {
    return 'Fréquence cardiaque : $source';
  }

  @override
  String get cardioLiveZonesAssumed =>
      'Zones d’après une fréquence cardiaque max estimée. Définis les tiennes dans Réglages.';

  @override
  String get cardioLiveDistance => 'Distance';

  @override
  String get cardioLivePace => 'Allure';

  @override
  String get cardioLiveSegment => 'Segment';

  @override
  String get cardioLiveTarget => 'Cible';

  @override
  String get cardioLiveNotStarted =>
      'Commence la séance pour la voir en direct.';

  @override
  String cardioLiveZoneRange(int low, int high) {
    return '$low–$high bpm';
  }

  @override
  String get wpTitle => 'Ta semaine';

  @override
  String get wpOpen => 'Voir ta semaine';

  @override
  String get wpWelcomeTitle => 'Un seul plan pour toute ta semaine';

  @override
  String get wpWelcomeBody =>
      'Muscu, cardio et jours de repos placés pour que les séances dures ne se gênent pas et que chaque muscle ait le temps de récupérer.';

  @override
  String get wpWelcomeStrength =>
      'La muscu de ton programme, de tes routines ou des séances sur mesure';

  @override
  String get wpWelcomeCardio =>
      'Du cardio adapté à ton objectif, surtout en zone 2 facile';

  @override
  String get wpWelcomeRest => 'Des jours de repos là où ton corps en a besoin';

  @override
  String get wpWelcomeStart => 'Planifier ma semaine';

  @override
  String get wpSetupTitle => 'Configure ta semaine';

  @override
  String get wpSetupGoal => 'Pour quoi t’entraînes-tu ?';

  @override
  String get wpSetupDays => 'Jours de muscu par semaine';

  @override
  String get wpSetupRest => 'Garder au moins un jour de repos';

  @override
  String get wpSetupRestHint =>
      'Désactive-le seulement si tu veux t’entraîner tous les jours.';

  @override
  String get wpSetupDone => 'Voir ma semaine';

  @override
  String get wpProposalNote =>
      'Voici un plan pour le reste de la semaine. Regarde-le, puis utilise-le. Tu peux changer chaque jour plus tard.';

  @override
  String get wpAccept => 'Utiliser ce plan';

  @override
  String get wpRegenerate => 'Replanifier le reste';

  @override
  String get wpRegenerated => 'Reste de la semaine replanifié';

  @override
  String get wpSettings => 'Réglages du plan';

  @override
  String get wpRestDay => 'Jour de repos';

  @override
  String wpSmartTitle(String focus) {
    return 'Séance sur mesure · $focus';
  }

  @override
  String get wpSmartAny => 'Séance sur mesure';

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
  String get wpStatusDone => 'Fait';

  @override
  String get wpStatusMissed => 'Manqué';

  @override
  String get wpTotalsTitle => 'Cette semaine';

  @override
  String get wpTotalsSessions => 'Séances';

  @override
  String get wpTotalsSets => 'Séries de muscu';

  @override
  String get wpTotalsCardio => 'Cardio';

  @override
  String get wpTotalsZones => 'Temps en zones';

  @override
  String wpSetsDone(int sets) {
    return 'Faites : $sets';
  }

  @override
  String wpMinutesOf(int done, int planned) {
    return '$done min sur $planned';
  }

  @override
  String wpZone2Planned(int minutes) {
    return '$minutes min de zone 2 prévues';
  }

  @override
  String wpZonesDone(int z1, int z2, int z3, int z4, int z5) {
    return 'Z1 $z1 · Z2 $z2 · Z3 $z3 · Z4 $z4 · Z5 $z5 min';
  }

  @override
  String get wpStart => 'Commencer';

  @override
  String get wpMove => 'Déplacer à un autre jour';

  @override
  String get wpSwap => 'Échanger avec un autre jour';

  @override
  String get wpRemove => 'Retirer du plan';

  @override
  String get wpAddStrength => 'Ajouter de la muscu';

  @override
  String get wpAddCardio => 'Ajouter du cardio facile';

  @override
  String get wpMoveTitle => 'Déplacer vers';

  @override
  String get wpSwapTitle => 'Échanger avec';

  @override
  String get wpRemoved => 'Retiré du plan';

  @override
  String get wpNothing => 'Rien de prévu';

  @override
  String wpDidThis(String what) {
    return 'Entraînement fait : $what';
  }

  @override
  String get wpDidLifting => 'muscu';

  @override
  String wpDidCardio(int minutes) {
    return '$minutes min de cardio';
  }

  @override
  String get wpTodayTitle => 'Plan du jour';

  @override
  String get wpTodayRest =>
      'Jour de repos aujourd’hui. La récupération fait partie de l’entraînement.';

  @override
  String get wpInviteTitle => 'Planifie toute ta semaine';

  @override
  String get wpInviteBody =>
      'Muscu, cardio et repos en une seule vue, selon ton objectif.';

  @override
  String get wpEasyWeek => 'Semaine facile de ton programme';

  @override
  String get wpReasonProgramSchedule =>
      'Ton programme prévoit une séance ce jour-là.';

  @override
  String get wpReasonProgramNext =>
      'Le jour suivant de ton programme, espacé du dernier.';

  @override
  String get wpReasonRoutinePlan =>
      'Ton plan de la semaine place cette routine ce jour-là.';

  @override
  String get wpReasonSplitRotation =>
      'Le jour suivant de ton split, loin des mêmes muscles.';

  @override
  String get wpReasonEasyWeek =>
      'Une semaine facile de ton programme : reste léger.';

  @override
  String get wpReasonZone2Base =>
      'La zone 2 facile construit la base dont ton objectif a besoin.';

  @override
  String get wpReasonZone2Support =>
      'Court et facile : aide la récupération sans gêner ta muscu.';

  @override
  String get wpReasonHardSession =>
      'Ta séance dure, tenue à l’écart des jours de jambes.';

  @override
  String get wpReasonLongSession =>
      'La longue séance facile de la semaine, un jour sans muscu.';

  @override
  String get wpReasonRestAfterHard => 'Du repos après un jour dur.';

  @override
  String get wpReasonRestBeforeHard => 'Du repos pour être en forme demain.';

  @override
  String get wpReasonRestDay =>
      'Repos : la récupération fait partie de l’entraînement.';

  @override
  String get wpReasonAdded => 'C’est toi qui l’as ajouté.';

  @override
  String get tsTodayEyebrow => 'Aujourd’hui';

  @override
  String get tsDoneTitle => 'Fini pour aujourd’hui';

  @override
  String get tsInProgressTitle => 'Séance en cours';

  @override
  String get tsPartlyTitle => 'Une partie du jour est faite';

  @override
  String get tsPlannedTitle => 'Prévu aujourd’hui';

  @override
  String get tsRestTitle => 'Jour de repos aujourd’hui';

  @override
  String get tsRestBody => 'La récupération fait partie de l’entraînement.';

  @override
  String get tsNothingTitle => 'Rien de prévu aujourd’hui';

  @override
  String get tsNothingBody =>
      'Entraîne-toi si tu en as envie, ou vas-y doucement.';

  @override
  String get tsStillPlanned => 'Encore prévu aujourd’hui';

  @override
  String tsMinutes(String title, int minutes) {
    return '$title · $minutes min';
  }

  @override
  String get tsSummary => 'Résumé';

  @override
  String get tsContinue => 'Continuer';

  @override
  String get tsStart => 'Commencer';

  @override
  String tsMissedYesterday(String what) {
    return 'Manqué hier : $what';
  }

  @override
  String get tsUpNext => 'À suivre';

  @override
  String tsUpNextWhen(String when) {
    return 'À suivre · $when';
  }

  @override
  String tsTomorrow(String weekday) {
    return 'Demain · $weekday';
  }

  @override
  String tsInDays(String weekday, int days) {
    return '$weekday · dans $days jours';
  }

  @override
  String get tsInSequence => 'Suivant dans ton programme';

  @override
  String tsRestFirst(String when) {
    return '$when : jour de repos';
  }

  @override
  String get tsNotToday =>
      'Pas pour aujourd’hui. Tu peux commencer en avance si tu veux.';

  @override
  String get tsStartEarly => 'Commencer en avance';

  @override
  String get tsKindStrength => 'Muscu';

  @override
  String get tsKindCardio => 'Cardio';

  @override
  String get tsKindRest => 'Repos';

  @override
  String tsSpot(String unit, int week, int day, String name) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'Cycle',
      'other': 'Semaine',
    });
    return '$_temp0 $week · Jour $day · $name';
  }

  @override
  String tsSpotNoWeek(int day, String name) {
    return 'Jour $day · $name';
  }

  @override
  String tsSpotNoName(String unit, int week, int day) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'Cycle',
      'other': 'Semaine',
    });
    return '$_temp0 $week · Jour $day';
  }

  @override
  String tsSpotDayOnly(int day) {
    return 'Jour $day';
  }

  @override
  String get tsWorkout => 'Séance';

  @override
  String get wpReasonYourPlan =>
      'Ton plan. Le reste de la semaine s’organise autour.';

  @override
  String get wpStatusSkipped => 'Passé';

  @override
  String get paAdd => 'Prévoir une activité';

  @override
  String get paEditTitle => 'Modifier ton plan';

  @override
  String get paWhat => 'Quoi';

  @override
  String get paWhen => 'Quand';

  @override
  String get paToday => 'Aujourd’hui';

  @override
  String get paTomorrow => 'Demain';

  @override
  String get paMore => 'Plus d’activités';

  @override
  String get paMoreTitle => 'Plus d’activités';

  @override
  String get paMoreCardio => 'Cardio';

  @override
  String get paMoreOther => 'Autre';

  @override
  String get paWhenTitle => 'Choisir un jour';

  @override
  String get paChange => 'Changer';

  @override
  String paDayRelative(String relative, String day) {
    return '$relative · $day';
  }

  @override
  String get paDistance => 'Distance (km)';

  @override
  String get paDuration => 'Durée (min)';

  @override
  String paByItsBlocks(int minutes) {
    return '$minutes min, selon ses blocs';
  }

  @override
  String get paRemoveBlocks => 'Retirer les blocs';

  @override
  String get paHowHard => 'Intensité';

  @override
  String get paEasy => 'Facile';

  @override
  String get paModerate => 'Modéré';

  @override
  String get paHard => 'Dur';

  @override
  String get paName => 'Nom (facultatif)';

  @override
  String get paSave => 'Enregistrer';

  @override
  String get paRemove => 'Retirer';

  @override
  String get paTypeRun => 'Course à pied';

  @override
  String get paTypeRide => 'Vélo';

  @override
  String get paTypeSwim => 'Natation';

  @override
  String get paTypeHike => 'Randonnée';

  @override
  String get paTypeSport => 'Sport';

  @override
  String get paTypeStrength => 'Séance de muscu';

  @override
  String get paTypeHardDay => 'Autre jour dur';

  @override
  String get paTypeRest => 'Jour de repos';

  @override
  String paKm(String what, String km) {
    return '$what · $km km';
  }

  @override
  String paMin(String what, int minutes) {
    return '$what · $minutes min';
  }

  @override
  String get paDone => 'Fait';

  @override
  String get paSkip => 'Passer';

  @override
  String get paEdit => 'Modifier';

  @override
  String get paNotYet => 'Pas encore';

  @override
  String paLine(String effort, int minutes) {
    return '$effort · $minutes min';
  }

  @override
  String wpForecast(String legs, String upper) {
    return 'Jambes : $legs · Haut du corps : $upper';
  }

  @override
  String get wpBandFresh => 'en forme';

  @override
  String get wpBandRecovering => 'en récupération';

  @override
  String get wpBandTired => 'en fatigue';

  @override
  String get ppTitle => 'Une suggestion pour ton programme';

  @override
  String ppSwap(
    String day,
    String title,
    String otherDay,
    String otherTitle,
    String what,
  ) {
    return 'Échanger $day $title et $otherDay $otherTitle : laisse libres les 48 heures avant « $what ».';
  }

  @override
  String ppMove(String day, String title, String otherDay, String what) {
    return 'Déplacer $day $title vers $otherDay : laisse libres les 48 heures avant « $what ».';
  }

  @override
  String ppMilderLegs(String day, String title, String what, String when) {
    return 'Alléger $day $title : une série de moins sur chaque exercice de jambes, arrêtée une rep plus loin de l’échec. À venir : $what, $when.';
  }

  @override
  String ppMilderUpper(String day, String title, String what, String when) {
    return 'Alléger $day $title : une série de moins sur chaque exercice de dos et d’épaules, arrêtée une rep plus loin de l’échec. À venir : $what, $when.';
  }

  @override
  String ppTaper(
    String day,
    String title,
    int percent,
    String what,
    String when,
  ) {
    return 'Alléger $day $title avant ta compétition : $percent % de séries en moins, mêmes poids. À venir : $what, $when.';
  }

  @override
  String get ppWhenToday => 'aujourd’hui';

  @override
  String get ppWhenTomorrow => 'demain';

  @override
  String ppWhenOn(String weekday) {
    return '$weekday';
  }

  @override
  String ppWhenIn(int days) {
    return 'dans $days jours';
  }

  @override
  String get ppAccept => 'Accepter';

  @override
  String get ppDecline => 'Non merci';

  @override
  String get ppAccepted =>
      'Suggestion appliquée. Ton programme garde son propre calendrier.';

  @override
  String get noticeUndo => 'Annuler';

  @override
  String get noticeDismiss => 'Ignorer';

  @override
  String smTaper(String what, String when) {
    return 'Moins de séries avant ta compétition : $what, $when';
  }

  @override
  String get paMatters => 'Quelle importance ?';

  @override
  String get paImportanceRoutine => 'Normale';

  @override
  String get paImportanceKey => 'Clé';

  @override
  String get paImportanceRace => 'Compétition';

  @override
  String get paImportanceRoutineHint =>
      'Fait partie de ta semaine : le plan ne s’ajuste qu’un peu autour.';

  @override
  String get paImportanceKeyHint =>
      'Les 48 heures d’avant restent sans travail lourd pour ce qu’elle sollicite.';

  @override
  String get paImportanceRaceHint =>
      'Comme une activité clé, et ta muscu s’allège dans les deux semaines d’avant.';

  @override
  String paRepeat(String weekday) {
    return 'Chaque $weekday';
  }

  @override
  String paChangeSeries(String weekday) {
    return 'Changer chaque $weekday';
  }

  @override
  String get paRemoveOnce => 'Retirer seulement celle-ci';

  @override
  String get paRemoveSeries => 'Retirer celle-ci et les suivantes';

  @override
  String get paHowOften => 'Fréquence';

  @override
  String get paOnce => 'Ce jour seulement';

  @override
  String get paThisOne => 'Seulement celle-ci';

  @override
  String get paLifting => 'Séance';

  @override
  String get paLiftingFree => 'Séance libre';

  @override
  String get paLiftingSmart => 'Séance sur mesure';

  @override
  String get paLiftingTitle => 'Quelle séance';

  @override
  String get paLiftingRoutines => 'Tes routines';

  @override
  String get wpPlanDay => 'Planifier ce jour';

  @override
  String wpPlanOn(String day) {
    return 'Planifier : $day';
  }

  @override
  String wpDayOver(String weekday) {
    return 'Ce jour est passé. Planifie le prochain $weekday, une fois ou chaque semaine.';
  }

  @override
  String get wpWeekThis => 'Cette semaine';

  @override
  String get wpWeekNext => 'Semaine prochaine';

  @override
  String get wpWeekLast => 'Semaine dernière';

  @override
  String wpWeekRange(String from, String to) {
    return '$from – $to';
  }

  @override
  String get wpWeekPrevious => 'Semaine précédente';

  @override
  String get wpWeekFollowing => 'Semaine suivante';

  @override
  String get wpBackToThisWeek => 'Revenir à cette semaine';

  @override
  String get paWeekly => 'Chaque semaine';

  @override
  String paImportanceLine(String importance, String rest) {
    return '$importance · $rest';
  }

  @override
  String get smAheadTitle => 'À venir';

  @override
  String get smAheadNone => 'Rien de prévu ces trois prochains jours.';

  @override
  String get smAheadUsed => 'La séance du jour en tient compte.';

  @override
  String smReadinessHold(int score) {
    return 'Forme $score : mêmes poids que la dernière fois';
  }

  @override
  String smReadinessLighter(int score) {
    return 'Forme $score : moins de séries, pas de poids en plus';
  }

  @override
  String smReadinessLighterCardio(int score) {
    return 'Forme $score : moins de séries, pas de poids en plus, cardio facile';
  }

  @override
  String get smReadinessHoldPlain => 'Mêmes poids que la dernière fois';

  @override
  String get smReadinessLighterPlain => 'Moins de séries, pas de poids en plus';

  @override
  String get smReadinessLighterCardioPlain =>
      'Moins de séries, pas de poids en plus, cardio facile';

  @override
  String get smReadinessHoldWhy => 'Poids gardés, ta réponse du jour';

  @override
  String get smReadinessLighterWhy =>
      'Plus léger aujourd’hui, ta réponse du jour';

  @override
  String smWas(String value) {
    return '(avant : $value)';
  }

  @override
  String smNamesAnd(String first, String last) {
    return '$first et $last';
  }

  @override
  String smHeldNote(String names) {
    return 'Poids : la progression demandait plus pour $names ; les poids de la dernière fois restent aujourd’hui.';
  }

  @override
  String smLighterLegs(String what, String when) {
    return 'Plus léger sur les jambes : $what, $when';
  }

  @override
  String smLighterUpper(String what, String when) {
    return 'Plus léger sur le haut du corps : $what, $when';
  }

  @override
  String smEasyCardio(String what, String when) {
    return 'Le cardio reste facile : $what, $when';
  }

  @override
  String smHarder(String when) {
    return 'Un peu plus aujourd’hui : jour de repos $when';
  }

  @override
  String get smWhenTomorrow => 'demain';

  @override
  String smWhenOn(String weekday) {
    return '$weekday';
  }

  @override
  String get smPlanAsUsual => 'Planifier comme d’habitude';

  @override
  String get smFollowPlans => 'Tenir compte de mes plans';

  @override
  String get dtToday => 'Aujourd’hui';

  @override
  String dtNextLifting(String what, String when) {
    return 'Ensuite : $what · $when';
  }

  @override
  String get dtTrainAgain => 'S’entraîner encore aujourd’hui';

  @override
  String get dtAgainTitle => 'Deuxième séance aujourd’hui';

  @override
  String get dtAgainBody =>
      'Les muscles travaillés plus tôt aujourd’hui laissent la place aux autres, sauf si tu les choisis.';

  @override
  String dtBackToNext(String when) {
    return 'Plutôt la prévoir pour $when';
  }

  @override
  String dtSessionLine(String name, int minutes) {
    return '$name · $minutes min';
  }

  @override
  String get dtInProgressBody => 'Termine-la avant d’en commencer une autre.';

  @override
  String dtDoneLine(String what) {
    return '$what aujourd’hui';
  }

  @override
  String dtDoneLineFrom(String what, String store) {
    return '$what aujourd’hui, depuis $store';
  }

  @override
  String dtNextCardio(String when) {
    return 'Prochain cardio · $when';
  }

  @override
  String get dtEasyOnly =>
      'Options faciles seulement : la séance du jour était dure ou longue.';

  @override
  String get smWhenToday => 'aujourd’hui';

  @override
  String smNoCardioBlock(String what, String when) {
    return 'Pas de bloc de cardio : $what, $when';
  }

  @override
  String get cardioWhyEasyAfterToday =>
      'Facile, après une séance dure ou longue plus tôt aujourd’hui.';

  @override
  String get cardioWhyEasyForReadiness =>
      'Facile, car ta Forme est basse aujourd’hui.';

  @override
  String get daTodayInline => 'aujourd’hui';

  @override
  String daTomorrowInline(String weekday) {
    return 'demain · $weekday';
  }

  @override
  String get daWhyNoLifting =>
      'Pour aujourd’hui : pas encore de muscu aujourd’hui.';

  @override
  String get daWhyNoCardio =>
      'Pour aujourd’hui : pas encore de cardio aujourd’hui.';

  @override
  String get daWhyPlanned => 'Pour aujourd’hui : c’est dans le plan du jour.';

  @override
  String get daWhyWeekNeeds =>
      'Pour aujourd’hui : sinon, le cardio de la semaine ne tient pas dans les jours restants.';

  @override
  String daWhyLifted(String when, String what) {
    return 'Pour $when : entraînement déjà fait aujourd’hui ($what).';
  }

  @override
  String daWhyLiftedNoCardio(String when, String what) {
    return 'Pour $when : entraînement fait aujourd’hui ($what) et aucun cardio prévu aujourd’hui.';
  }

  @override
  String daWhyCardioDone(String when, String what) {
    return 'Pour $when : « $what » couvre déjà le cardio du jour.';
  }

  @override
  String daWhyCardioDoneFrom(String when, String what, String store) {
    return 'Pour $when : « $what », depuis $store, couvre déjà le cardio du jour.';
  }

  @override
  String daWhyCardioCounts(String when, String what) {
    return 'Pour $when : « $what » compte déjà comme l’entraînement du jour.';
  }

  @override
  String daWhyCardioCountsFrom(String when, String what, String store) {
    return 'Pour $when : « $what », depuis $store, compte déjà comme l’entraînement du jour.';
  }

  @override
  String get daWhyInProgress =>
      'Une séance est en cours. Termine-la avant d’en commencer une autre.';

  @override
  String daBasis(String parts) {
    return 'D’après $parts.';
  }

  @override
  String daJoin2(String a, String b) {
    return '$a et $b';
  }

  @override
  String daJoin3(String a, String b, String c) {
    return '$a, $b et $c';
  }

  @override
  String get daPartToday => 'ton entraînement du jour';

  @override
  String daPartTodayHealth(String store) {
    return 'ton entraînement du jour ($store compris)';
  }

  @override
  String get daPartRecovery => 'ta récupération';

  @override
  String get daPartWeekPlan => 'ton plan de la semaine';

  @override
  String get daPartCardioGoal => 'ton objectif de cardio de la semaine';

  @override
  String get daChangeWeekPlan => 'Plan de la semaine';

  @override
  String get daChangeProfile => 'Profil d’entraînement';

  @override
  String get daChangeCardio => 'Réglages du cardio';

  @override
  String get daAddCardio => 'Ajouter du cardio aujourd’hui';

  @override
  String daSeeWorkout(String when) {
    return 'Voir la séance : $when';
  }

  @override
  String daSeeSession(String when) {
    return 'Voir la séance : $when';
  }

  @override
  String get daHideNext => 'La masquer';

  @override
  String get daCaptionToday => 'Pour aujourd’hui';

  @override
  String get daCaptionDone => 'Fait aujourd’hui';

  @override
  String get daCaptionInProgress => 'En cours';

  @override
  String get anTitle => 'Analyse du plan';

  @override
  String get anOpen => 'Voir l’analyse complète';

  @override
  String anCountOnTarget(int count) {
    return '$count dans la cible';
  }

  @override
  String anCountWorthALook(int count) {
    return '$count à regarder';
  }

  @override
  String anCountHoldingBack(int count) {
    return '$count qui te freinent';
  }

  @override
  String get anAllOnTarget => 'Tous les points sont dans la cible.';

  @override
  String anCheckedFor(String goal, String level) {
    return 'Analysé pour : $goal · $level';
  }

  @override
  String get anChangeProfile => 'Changer d’objectif';

  @override
  String get anEmpty => 'Ajoute des exercices pour voir ce que vaut ce plan.';

  @override
  String get anSessionNote =>
      'C’est une seule séance. Les analyses par semaine ont besoin d’une semaine entière : mets la routine dans ton plan de la semaine ou dans un programme pour les voir.';

  @override
  String get anStatusOnTarget => 'Dans la cible';

  @override
  String get anStatusWorthALook => 'À regarder';

  @override
  String get anStatusHoldingBack => 'Te freine';

  @override
  String get anGuideline => 'Repère';

  @override
  String get anGuidelineNote =>
      'Un repère, pas une note : la recherche ne fixe pas de norme ferme ici.';

  @override
  String anInWeeks(String weeks) {
    return 'Semaines $weeks';
  }

  @override
  String anInWeek(String week) {
    return 'Semaine $week';
  }

  @override
  String get anInEveryWeek => 'Chaque semaine';

  @override
  String anSets(num count, String value) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$value séries',
      one: '$value série',
    );
    return '$_temp0';
  }

  @override
  String anDays(num count, String value) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$value jours',
      one: '$value jour',
    );
    return '$_temp0';
  }

  @override
  String anMinutes(String minutes) {
    return '$minutes min';
  }

  @override
  String anNotClassified(String names) {
    return 'Pas encore classés par mouvement : $names. Ils comptent pour les muscles, pas pour les mouvements ni l’équilibre.';
  }

  @override
  String get anCheckKeyLift => 'Grands mouvements';

  @override
  String get anCheckMuscleVolume => 'Séries par semaine';

  @override
  String get anCheckMuscleFrequency => 'Jours d’entraînement par muscle';

  @override
  String get anCheckMovementPatterns => 'Types de mouvement';

  @override
  String get anCheckPushPull => 'Poussé et tiré';

  @override
  String get anCheckQuadHinge => 'Jambes : genoux et hanches';

  @override
  String get anCheckRepRange => 'Plages de reps';

  @override
  String get anCheckBackToBack => 'Jours consécutifs';

  @override
  String get anCheckSessionMuscle => 'Séries par muscle et par séance';

  @override
  String get anCheckSessionWorkload => 'Volume de la séance';

  @override
  String get anCheckSessionTime => 'Durée de la séance';

  @override
  String get anCheckProgression => 'Progression';

  @override
  String get anCheckDeload => 'Semaines plus légères';

  @override
  String get anCheckEffort => 'Effort visé';

  @override
  String get anSectionFindings => 'À regarder';

  @override
  String get anSectionOnTarget => 'Dans la cible';

  @override
  String get anSectionWeeks => 'Semaines';

  @override
  String get anWeeksHint =>
      'Séries par semaine, pour chaque semaine. Touche une semaine pour l’analyser.';

  @override
  String anWeekShort(String week) {
    return 'S$week';
  }

  @override
  String get anWeekLighter => 'Plus légère';

  @override
  String anShowingWeek(String week) {
    return 'Semaine $week';
  }

  @override
  String get anSectionVolume => 'Séries par semaine et par muscle';

  @override
  String get anVolumeHint =>
      'Bande : la plage pour ton objectif. Touche un muscle pour voir ce qui le travaille.';

  @override
  String get anSectionGrid => 'Muscles par jour';

  @override
  String get anGridHint =>
      'Séries de chaque muscle chaque jour. Encadré : dur deux jours de suite.';

  @override
  String get anSectionFigure => 'Les séries sur le corps';

  @override
  String get anSectionBalance => 'Équilibre';

  @override
  String get anBalancePush => 'Poussé';

  @override
  String get anBalancePull => 'Tiré';

  @override
  String get anBalanceKnee => 'Genoux';

  @override
  String get anBalanceHip => 'Hanches';

  @override
  String anBalanceRange(String min, String max, String first, String second) {
    return 'Repère : $second à $min–$max fois $first';
  }

  @override
  String get anSectionPatterns => 'Types de mouvement';

  @override
  String get anPatternMissing => 'Aucun';

  @override
  String get anSectionReps => 'Plages de reps';

  @override
  String get anRepsHeavy => 'Lourd 1–5';

  @override
  String get anRepsModerate => 'Modéré 6–12';

  @override
  String get anRepsLight => 'Léger 13+';

  @override
  String get anSectionTime => 'Durée de la séance';

  @override
  String anTimeBudget(String minutes) {
    return 'Tes séances : $minutes min';
  }

  @override
  String get anTimeNoBudget =>
      'Enregistre ton profil d’entraînement pour comparer les séances au temps que tu as.';

  @override
  String anDrillTarget(String min, String max) {
    return 'Plage pour ton objectif : $min–$max séries par semaine';
  }

  @override
  String anDrillEmpty(String muscle) {
    return 'Rien dans ce plan ne travaille ce muscle : $muscle.';
  }

  @override
  String get anDrillHelper =>
      'Les muscles qui aident comptent pour une partie de la série.';

  @override
  String anDrillPerWeek(String sets) {
    return '$sets par semaine';
  }

  @override
  String get anPatternSquat => 'Squat';

  @override
  String get anPatternHinge => 'Charnière de hanche';

  @override
  String get anPatternHorizontalPush => 'Poussé horizontal';

  @override
  String get anPatternVerticalPush => 'Poussé vertical';

  @override
  String get anPatternHorizontalPull => 'Rowing';

  @override
  String get anPatternVerticalPull => 'Tiré vertical';

  @override
  String get anLiftSquat => 'Squat';

  @override
  String get anLiftBench => 'Développé couché';

  @override
  String get anLiftDeadlift => 'Soulevé de terre';

  @override
  String get anLiftOverhead => 'Développé militaire';

  @override
  String anVolumeTitle(String muscle, String sets) {
    return '$muscle : $sets par semaine';
  }

  @override
  String anVolumeLow(String min, String max) {
    return 'En dessous des $min–$max séries par semaine qui conviennent à ton objectif. Les gains continuent d’augmenter avec les séries jusqu’à peu près là.';
  }

  @override
  String get anVolumeMissing =>
      'Rien dans le plan ne le travaille directement.';

  @override
  String anVolumeHigh(String min, String max) {
    return 'Au-dessus des $min–$max séries par semaine qui conviennent à ton objectif. Plus apporte rarement du muscle et coûte de la récupération.';
  }

  @override
  String anFrequencyTitle(String muscle, String days) {
    return '$muscle : $days par semaine';
  }

  @override
  String anFrequencyBody(String days) {
    return 'Réparties sur au moins $days par semaine, les mêmes séries comptent davantage.';
  }

  @override
  String anSessionMuscleTitle(String muscle, String sets, String day) {
    return '$muscle : $sets, $day';
  }

  @override
  String anSessionMuscleBody(String sets) {
    return 'Au-delà d’environ $sets pour un muscle dans une séance, en ajouter apporte peu.';
  }

  @override
  String anBackToBackTitle(String muscle, String day, String nextDay) {
    return '$muscle : $day et $nextDay';
  }

  @override
  String anBackToBackSameTitle(String muscle, String day) {
    return '$muscle : $day, deux jours de suite';
  }

  @override
  String anBackToBackBody(String sets, String nextSets) {
    return '$sets et $nextSets sur des jours consécutifs lui laissent peu de temps pour récupérer.';
  }

  @override
  String anPatternTitle(String pattern) {
    return 'Manque : $pattern';
  }

  @override
  String get anPatternBody =>
      'Un plan qui couvre les mouvements de base travaille le corps de façon équilibrée.';

  @override
  String anPushPullTitle(String push, String pull) {
    return 'Poussé $push · tiré $pull par semaine';
  }

  @override
  String get anPushPullBody =>
      'Un repère courant : à peu près autant de tiré que de poussé.';

  @override
  String anQuadHingeTitle(String quad, String hinge) {
    return 'Genoux $quad · hanches $hinge par semaine';
  }

  @override
  String get anQuadHingeBody =>
      'Un repère courant garde le travail des hanches (charnières, leg curls) proche de celui des genoux (squats, fentes, leg extensions).';

  @override
  String anRepsHeavyTitle(String share) {
    return '$share % des séries font 1–5 reps';
  }

  @override
  String get anRepsHeavyBody =>
      'Pour ton objectif, la plupart des séries donnent le plus à 6 reps ou plus. Les séries très lourdes coûtent plus de récupération pour les mêmes gains.';

  @override
  String get anRepsNoHeavyTitle =>
      'Pas de séries lourdes sur les grands mouvements';

  @override
  String anRepsFewHeavyTitle(String share) {
    return '$share % de séries lourdes sur les grands mouvements';
  }

  @override
  String get anRepsStrengthBody =>
      'La force progresse surtout en pratiquant des séries lourdes de 1–5 reps sur les mouvements où tu veux progresser.';

  @override
  String anKeyLiftMissingTitle(String lift) {
    return 'Manque : $lift';
  }

  @override
  String get anKeyLiftMissingBody =>
      'Pour gagner en force sur un mouvement, le plan doit le pratiquer.';

  @override
  String anKeyLiftTitle(String lift, String sets, String days) {
    return '$lift : $sets sur $days par semaine';
  }

  @override
  String anKeyLiftBody(String sets, String days) {
    return 'La force monte avec environ $sets du mouvement par semaine, réparties sur $days ou plus.';
  }

  @override
  String anWorkloadTitle(String day, String sets) {
    return '$day : $sets';
  }

  @override
  String anWorkloadBody(String sets) {
    return 'Au-delà d’environ $sets dans une séance, la concentration et l’effort baissent sur les dernières.';
  }

  @override
  String anTimeTitle(String day, String minutes) {
    return '$day : environ $minutes';
  }

  @override
  String anTimeBody(String minutes) {
    return 'Plus long que les $minutes dont tu disposes pour une séance.';
  }

  @override
  String get anProgressionTitle => 'Toutes les semaines sont pareilles';

  @override
  String get anProgressionBody =>
      'Rien ne change d’une semaine à l’autre et aucune règle de progression n’est définie : le plan ne dit jamais quand ajouter du poids ou des reps.';

  @override
  String anDeloadMissingTitle(String weeks) {
    return '$weeks semaines sans semaine plus légère';
  }

  @override
  String get anDeloadMissingBody =>
      'Une semaine plus légère de temps en temps laisse la fatigue partir, pour que les semaines dures continuent de payer.';

  @override
  String anDeloadHeavyTitle(String week) {
    return 'La semaine $week est à peine plus légère';
  }

  @override
  String anDeloadHeavyBody(String share) {
    return 'Elle garde $share % des séries d’une semaine normale au même effort.';
  }

  @override
  String get anEffortTitle => 'Pas d’effort visé';

  @override
  String get anEffortBody =>
      'Aucune série ne dit à quel point pousser, donc les semaines ne peuvent pas dire quand forcer et quand lever le pied.';

  @override
  String get anOnTargetBody => 'Rien à changer ici.';

  @override
  String anFixAddSets(String sets, String muscle) {
    return '$muscle : ajoute environ $sets par semaine.';
  }

  @override
  String anFixRemoveSets(String sets, String muscle) {
    return '$muscle : enlève environ $sets par semaine.';
  }

  @override
  String anFixSpread(String muscle, String days) {
    return '$muscle : vise $days par semaine en déplaçant une partie des séries vers un autre jour.';
  }

  @override
  String anFixMoveSets(String sets, String muscle, String day) {
    return '$muscle : déplace environ $sets du jour « $day » vers un autre jour.';
  }

  @override
  String anFixSpaceDays(String day, String nextDay, String muscle) {
    return 'Mets un jour de repos entre « $day » et « $nextDay », ou retire de l’un des deux le travail de ce muscle : $muscle.';
  }

  @override
  String anFixSpaceSameDay(String day, String muscle) {
    return 'Mets un jour de repos entre deux jours « $day », ou retire de l’un des deux le travail de ce muscle : $muscle.';
  }

  @override
  String get anFixPatternSquat =>
      'Ajoute un squat, une presse à cuisses ou des fentes.';

  @override
  String get anFixPatternHinge =>
      'Ajoute un soulevé de terre roumain, un hip thrust ou une extension lombaire.';

  @override
  String get anFixPatternHorizontalPush =>
      'Ajoute un développé couché, des pompes ou une presse pectorale.';

  @override
  String get anFixPatternVerticalPush => 'Ajoute un développé militaire.';

  @override
  String get anFixPatternHorizontalPull => 'Ajoute un rowing.';

  @override
  String get anFixPatternVerticalPull =>
      'Ajoute des tractions ou un tirage vertical.';

  @override
  String anFixMorePull(String sets) {
    return 'Ajoute environ $sets de rowing ou de tirage par semaine.';
  }

  @override
  String anFixMorePush(String sets) {
    return 'Ajoute environ $sets de développés ou de pompes par semaine.';
  }

  @override
  String anFixMoreKnee(String sets) {
    return 'Ajoute environ $sets de squats, de fentes ou de leg extensions par semaine.';
  }

  @override
  String anFixMoreHip(String sets) {
    return 'Ajoute environ $sets de charnières ou de leg curls par semaine.';
  }

  @override
  String get anFixModerateReps => 'Passe une partie des séries à 6–12 reps.';

  @override
  String get anFixHeavyReps =>
      'Fais quelques séries lourdes sur les grands mouvements : 1–5 reps.';

  @override
  String get anFixLightReps =>
      'Ajoute quelques séries plus légères de 13–20 reps.';

  @override
  String anFixTrimSets(String sets, String day) {
    return '« $day » : enlève environ $sets, ou répartis sur deux jours.';
  }

  @override
  String anFixTrimMinutes(String minutes, String day) {
    return '« $day » : enlève environ $minutes, avec moins de séries ou des repos plus courts.';
  }

  @override
  String get anFixLiftSquat => 'Ajoute un squat ou une variante proche.';

  @override
  String get anFixLiftBench =>
      'Ajoute un développé couché ou une variante proche.';

  @override
  String get anFixLiftDeadlift =>
      'Ajoute un soulevé de terre ou une variante proche.';

  @override
  String get anFixLiftOverhead =>
      'Ajoute un développé militaire ou une variante proche.';

  @override
  String anFixLiftSets(String sets, String exercise) {
    return '$exercise : monte jusqu’à environ $sets par semaine.';
  }

  @override
  String anFixLiftDays(String exercise, String days) {
    return '$exercise : entraîne-le $days par semaine.';
  }

  @override
  String get anFixProgression =>
      'Définis une règle de progression, ou rends les dernières semaines un peu plus dures.';

  @override
  String anFixDeload(String weeks) {
    return 'Prévois une semaine plus légère toutes les $weeks semaines environ.';
  }

  @override
  String anFixLightenDeload(String week) {
    return 'En semaine $week, enlève environ un tiers des séries ou arrête-toi plus loin de l’échec.';
  }

  @override
  String get anFixEffort =>
      'Définis les reps en réserve sur les séries de travail principales.';

  @override
  String get anSectionSessionVolume => 'Séries par muscle';

  @override
  String get anSessionVolumeHint =>
      'Séries de chaque muscle dans cette séance. Bande : jusqu’au point où ajouter des séries dans une même séance apporte peu.';

  @override
  String get anWeeksLegend =>
      'Les barres pâles sont les semaines plus légères.';

  @override
  String anDrillTitle(String muscle, String sets) {
    return '$muscle : $sets par semaine';
  }

  @override
  String get choiceStepperHint => 'Balaie vers le haut ou le bas pour changer';

  @override
  String get choiceFilter => 'Filtrer';

  @override
  String choiceFilterLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Filtrer, $count actifs',
      one: 'Filtrer, $count actif',
      zero: 'Filtrer',
    );
    return '$_temp0';
  }

  @override
  String get choiceShowing => 'Affiché';

  @override
  String get choiceReset => 'Réinitialiser';

  @override
  String get choicePrevious => 'Précédent';

  @override
  String get choiceNext => 'Suivant';

  @override
  String get choiceRangeLightest => 'Le plus léger';

  @override
  String get choiceRangeHeaviest => 'Le plus lourd';

  @override
  String get choiceRangeStep => 'Par pas de';

  @override
  String get choiceRangeAlsoHas => 'A aussi';

  @override
  String get choiceRangeAdd => 'Ajouter un poids';

  @override
  String choiceRangeRemove(String weight) {
    return 'Retirer $weight';
  }

  @override
  String get gymWeightsRange => 'Plage';

  @override
  String get gymWeightsPickEach => 'Un par un';

  @override
  String gymDumbbellPairs(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count paires',
      one: '$count paire',
    );
    return '$_temp0';
  }

  @override
  String gymKettlebellCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count kettlebells',
      one: '$count kettlebell',
    );
    return '$_temp0';
  }

  @override
  String get gymKettlebellHowMany => 'Combien de chaque';

  @override
  String gymWeightTimes(int count) {
    return '×$count';
  }

  @override
  String gymWeightCountOf(String weight) {
    return 'Combien de $weight';
  }

  @override
  String get puAvailable => 'Mise à jour disponible';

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
    return 'Mettre à jour « $program »';
  }

  @override
  String get puStays =>
      'Les séances notées, tes notes et les vidéos que tu as définies restent. Les exercices que tu as remplacés restent et reçoivent les nouvelles séries.';

  @override
  String get puStaysEdited =>
      'Tes propres changements à ce plan restent. Les séances notées, tes notes et les vidéos que tu as définies aussi. Les exercices que tu as remplacés restent et reçoivent les nouvelles séries.';

  @override
  String get puLosesEdits =>
      'Ta copie et la nouvelle version ne peuvent pas être combinées. La mise à jour remplace tes propres changements au plan. Les séances notées, tes notes, les vidéos que tu as définies et les remplacements d’exercices encore dans le plan restent.';

  @override
  String get puOwn => 'Absents de la nouvelle version';

  @override
  String get puOwnHint => 'Les exercices cochés restent dans ton plan.';

  @override
  String get puChanges => 'Ce qui change';

  @override
  String get puChangesHint => 'Décoche un exercice pour le laisser tel quel.';

  @override
  String get puNoChanges => 'Aucun exercice, série ou note ne change.';

  @override
  String get puUpdate => 'Mettre à jour';

  @override
  String get puReplace => 'Remplacer ma version';

  @override
  String get puReplaceTitle => 'Remplacer ta version ?';

  @override
  String puReplaceBody(String program) {
    return 'Tes propres changements à « $program » sont perdus. C’est irréversible.';
  }

  @override
  String get puKeep => 'Garder ma version';

  @override
  String puUpdated(String program) {
    return '« $program » mis à jour';
  }

  @override
  String get puNotUpdated =>
      'Le plan a changé entre-temps. Rien n’a été mis à jour.';

  @override
  String get puEveryWeek => 'Chaque semaine';

  @override
  String puWeeks(int count, String weeks) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Semaines $weeks',
      one: 'Semaine $weeks',
    );
    return '$_temp0';
  }

  @override
  String puFromTo(String what, String from, String to) {
    return '$what $from → $to';
  }

  @override
  String get puWeekCount => 'Semaines';

  @override
  String get puPercent => '% du 1RM';

  @override
  String get puReps => 'Reps';

  @override
  String get puWarmups => 'Échauffements';

  @override
  String get puRest => 'Repos';

  @override
  String get puAdded => 'Ajouté';

  @override
  String get puRemoved => 'Retiré';

  @override
  String puReplacedBy(String exercise) {
    return 'Remplacé par : $exercise';
  }

  @override
  String get puRestChanged => 'Le repos change';

  @override
  String get puWarmupsChanged => 'Les séries d’échauffement changent';

  @override
  String get puTechniqueChanged => 'La technique de la dernière série change';

  @override
  String get puSubstitutesChanged => 'Les alternatives changent';

  @override
  String get puOtherChanged => 'L’ordre, le superset ou la saisie change';

  @override
  String puNotes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Les notes de $count exercices sont reformulées.',
      one: 'La note de $count exercice est reformulée.',
    );
    return '$_temp0';
  }

  @override
  String puVideos(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Les vidéos de $count exercices changent.',
      one: 'La vidéo de $count exercice change.',
    );
    return '$_temp0';
  }

  @override
  String puRenamed(String from, String to) {
    return '« $from » s’appelle maintenant « $to ».';
  }

  @override
  String bpWeekPager(String unit, int week, int total) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'Cycle',
      'other': 'Semaine',
    });
    return '$_temp0 $week sur $total';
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
  String get chartRangeAll => 'Tout';

  @override
  String get bodyChartRangeTooFew =>
      'Moins de deux pesées sur cette période. Choisis-en une plus longue.';

  @override
  String get libFilterShow => 'Afficher';

  @override
  String libFilterOnlyGym(String gym) {
    return 'Seulement ce qu’a « $gym »';
  }

  @override
  String libFilterGymHides(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Masque $count exercices',
      one: 'Masque $count exercice',
      zero: 'Ne masque rien ici',
    );
    return '$_temp0';
  }

  @override
  String thProgramSpot(String unit, String program, int week, int day) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'Cycle',
      'other': 'Semaine',
    });
    return '$program · $_temp0 $week · Jour $day';
  }

  @override
  String thProgramDay(String program, int day) {
    return '$program · Jour $day';
  }

  @override
  String thWeekDay(String unit, int week, int day) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'Cycle',
      'other': 'Semaine',
    });
    return '$_temp0 $week · Jour $day';
  }

  @override
  String get thPlannedEyebrow => 'Prévu aujourd’hui';

  @override
  String thAboutMinutes(int minutes) {
    return 'environ $minutes min';
  }

  @override
  String thMoreExercises(int count) {
    return 'et $count de plus';
  }

  @override
  String thAlsoToday(String what) {
    return 'Aussi aujourd’hui : $what';
  }

  @override
  String get thDoSomethingElse => 'Faire autre chose';

  @override
  String get thTrainAnyway => 'S’entraîner quand même';

  @override
  String get thStart => 'Commencer';

  @override
  String thInsteadOf(String name) {
    return 'À la place de « $name »';
  }

  @override
  String get thInsteadOfRest => 'S’entraîner un jour de repos';

  @override
  String thStaysPlanned(String name) {
    return '« $name » reste prévu, sauf si tu le passes.';
  }

  @override
  String get thOptSmart => 'Séance sur mesure';

  @override
  String get thOptSmartBody =>
      'Faite pour aujourd’hui selon les muscles reposés';

  @override
  String get thOptRoutine => 'Une routine';

  @override
  String get thOptRoutineNone => 'Crée-en une, ou pars d’un modèle';

  @override
  String get thOptOtherDay => 'Un autre jour de cette semaine';

  @override
  String get thOptCardio => 'Cardio';

  @override
  String get thOptCardioBody => 'Course, vélo, rameur et plus';

  @override
  String get thOptEmpty => 'Séance vide';

  @override
  String get thOptEmptyBody => 'Ajoute les exercices au fur et à mesure';

  @override
  String get thOptSkip => 'Passer ce jour';

  @override
  String thAndMore(String names, int count) {
    return '$names et $count de plus';
  }

  @override
  String get thInProgress => 'En cours';

  @override
  String thExercisesOf(int done, int total) {
    return '$done/$total exercices';
  }

  @override
  String thSetsOf(int done, int total) {
    return '$done/$total séries';
  }

  @override
  String get thNext => 'Suivant';

  @override
  String thElapsed(int minutes) {
    return '$minutes min';
  }

  @override
  String get thEndWorkout => 'Terminer la séance';

  @override
  String get thEndTitle => 'Terminer cette séance ?';

  @override
  String get thEndBody =>
      'Ce que tu as noté est gardé. Tu peux encore le modifier depuis le résumé.';

  @override
  String get thEndConfirm => 'Terminer la séance';

  @override
  String get dsDoneToday => 'Fait aujourd’hui';

  @override
  String dsTotal(String facts) {
    return 'Total : $facts';
  }

  @override
  String dsSessions(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count séances',
      one: '$count séance',
    );
    return '$_temp0';
  }

  @override
  String dsRecords(int count, String names) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count records',
      one: '$count record',
    );
    return '$_temp0 : $names';
  }

  @override
  String thUpNext(String when) {
    return 'À suivre · $when';
  }

  @override
  String get thRestEyebrow => 'Jour de repos';

  @override
  String get thRestTitle => 'Récupère et reviens avec plus de force';

  @override
  String get thRestBody =>
      'La récupération fait partie de l’entraînement. Le sommeil et une marche aident plus qu’une séance en plus.';

  @override
  String get thPartLegs => 'Jambes';

  @override
  String get thPartPush => 'Pecs, épaules, triceps';

  @override
  String get thPartPull => 'Dos et biceps';

  @override
  String get thReadyFresh => 'reposé';

  @override
  String get thReadyAlmost => 'presque reposé';

  @override
  String get thReadyToday => 'prêt plus tard aujourd’hui';

  @override
  String get thReadyTomorrow => 'prêt demain';

  @override
  String thReadyOn(String weekday) {
    return 'prêt $weekday';
  }

  @override
  String get thNothingEyebrow => 'Rien de prévu aujourd’hui';

  @override
  String get thNothingTitle => 'Entraîne-toi si tu en as envie';

  @override
  String get thStartSmart => 'Commencer une séance sur mesure';

  @override
  String thSmartAbout(String title, int minutes) {
    return '$title · environ $minutes min';
  }

  @override
  String get thRoutinesTitle => 'Ou une de tes routines';

  @override
  String thAllRoutines(int count) {
    return 'Toutes ($count)';
  }

  @override
  String get thStartEmpty => 'Commencer une séance vide';

  @override
  String get thWelcome => 'Bienvenue';

  @override
  String get thFirstTitle => 'Place à ta première séance';

  @override
  String get thFirstBody =>
      'Choisis un programme tout prêt et Aujourd’hui montrera quoi entraîner chaque jour.';

  @override
  String get thPickProgram => 'Choisir un programme';

  @override
  String thCycleWorkouts(int done, int planned) {
    String _temp0 = intl.Intl.pluralLogic(
      planned,
      locale: localeName,
      other: '$done séances sur $planned ce cycle',
      one: '$done séance sur $planned ce cycle',
    );
    return '$_temp0';
  }

  @override
  String thLiftingDays(int done, int planned) {
    return '$done/$planned jours de muscu';
  }

  @override
  String thLiftingDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count jours de muscu',
      one: '$count jour de muscu',
    );
    return '$_temp0';
  }

  @override
  String thCardioOf(int done, int target) {
    return '$done min de cardio sur $target';
  }

  @override
  String thCardioMinutes(int minutes) {
    return '$minutes min de cardio';
  }

  @override
  String get thLegsRecovering => 'Jambes en récupération';

  @override
  String get thLegsFresh => 'Jambes reposées';

  @override
  String get thUpperRecovering => 'Haut du corps en récupération';

  @override
  String get thUpperFresh => 'Haut du corps reposé';

  @override
  String thStripDay(String day, String state) {
    return '$day : $state';
  }

  @override
  String get thStripTrained => 'entraînement fait';

  @override
  String get thStripLifting => 'muscu prévue';

  @override
  String get thStripCardio => 'cardio prévu';

  @override
  String get thStripFree => 'rien de prévu';

  @override
  String get cardioYourWeek => 'Ta semaine';

  @override
  String get cardioWeeklyTarget => 'Objectif de la semaine';

  @override
  String get cardioTargetNone => 'Aucun';

  @override
  String get cardioNoCardioPlanned => 'Aucun cardio prévu pour toi';

  @override
  String get cardioAfterLifting => 'Après la muscu';

  @override
  String get cardioAfterLiftingHint =>
      'Un court bloc facile pour finir un jour de muscu';

  @override
  String get cardioStandalone => 'Séances à part';

  @override
  String get cardioStandaloneHint => 'Les jours sans muscu';

  @override
  String get cardioShapeLength => 'Durée';

  @override
  String get cardioShapeActivity => 'Activité';

  @override
  String cardioSettingsRowSubtitle(int minutes, String shapes) {
    return '$minutes min par semaine · $shapes';
  }

  @override
  String get cardioShapesBoth => 'après la muscu + à part';

  @override
  String get cardioShapesAfter => 'après la muscu';

  @override
  String get cardioShapesStandalone => 'à part';

  @override
  String get cardioSettingsRowNone => 'Aucun cardio prévu';

  @override
  String get wpReasonAfterLifting =>
      'Un retour au calme facile après la muscu : tu as déjà chaud, donc pas d’échauffement.';

  @override
  String get cardioWhyAfterLifting =>
      'Un court bloc facile après la muscu du jour : pas d’échauffement, directement en zone 2.';

  @override
  String wpPlusCardio(int minutes) {
    return '+ $minutes min de cardio';
  }

  @override
  String get daWhyAfterLifting =>
      'Ton bloc facile après la muscu reste à faire.';

  @override
  String get gymWeightBands => 'Élastiques';

  @override
  String get gymBandsUnlisted => 'Pas listés · toutes couleurs';

  @override
  String gymBandsSummary(int count, String from, String to) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count élastiques',
      one: '$count élastique',
    );
    return '$_temp0 · $from à $to';
  }

  @override
  String get gymBandsHint =>
      'Le plus léger d’abord. Fais glisser pour réordonner : cet ordre va du plus facile au plus dur.';

  @override
  String get gymBandsEmpty =>
      'Aucun élastique listé. Les séries proposent de simples couleurs tant que tu n’as pas listé les tiens.';

  @override
  String get gymBandsStartPower => 'Élastiques longs';

  @override
  String get gymBandsStartMini => 'Mini-bands';

  @override
  String get gymBandsStartFrom => 'Partir d’un jeu courant';

  @override
  String get gymBandAdd => 'Ajouter un élastique';

  @override
  String get gymBandsSort => 'Trier par résistance';

  @override
  String get gymBandsClear => 'Vider la liste';

  @override
  String gymBandEdit(String band) {
    return 'Modifier « $band »';
  }

  @override
  String get gymBandColour => 'Couleur';

  @override
  String get gymBandName => 'Nom';

  @override
  String get gymBandNameHint => 'Facultatif, ex. Léger ou 41 mm';

  @override
  String gymBandResistance(String unit) {
    return 'Résistance ($unit)';
  }

  @override
  String get gymBandResistanceHint =>
      'Facultatif. Les élastiques sont vendus avec une plage ; une seule valeur suffit.';

  @override
  String get gymBandFrom => 'De';

  @override
  String get gymBandTo => 'À';

  @override
  String get gymBandCount => 'Combien';

  @override
  String get gymBandRemove => 'Retirer l’élastique';

  @override
  String gymBandRange(String from, String to) {
    return '$from–$to';
  }

  @override
  String get choiceGymBands => 'Élastiques de cette salle';

  @override
  String get choiceGymBandsAssist => 'Élastiques de la salle, en assistance';

  @override
  String get choiceGymBandsResist => 'Élastiques de la salle comme charge';

  @override
  String get choiceGymBandsHelp =>
      'Chaque série choisit un des élastiques de la salle où tu t’entraînes, du plus léger au plus lourd. Une salle sans élastiques listés propose de simples couleurs.';

  @override
  String get bandRoleTitle => 'L’élastique';

  @override
  String get bandRoleAssists => 'Assiste';

  @override
  String get bandRoleResists => 'Sert de charge';

  @override
  String get bandRoleAssistsHelp =>
      'Un élastique plus léger, c’est plus dur ; sans élastique, c’est le plus dur.';

  @override
  String get bandRoleResistsHelp =>
      'Un élastique plus lourd, c’est plus dur. Un élastique par série.';

  @override
  String get bandTarget => 'Élastique visé';

  @override
  String get bandTargetNone => 'Aucun';

  @override
  String bandTargetSummary(String band) {
    return 'élastique $band';
  }

  @override
  String get choiceUseOwnList => 'Utiliser plutôt une liste perso';

  @override
  String bandEstimatedLoad(String weight) {
    return '≈ $weight estimés';
  }

  @override
  String get cardioPhaseHaptics => 'Vibrer au changement de phase';

  @override
  String get cardioPhaseHapticsHint =>
      'Un motif marqué sur le téléphone et l’Apple Watch quand une séance de cardio passe à la phase suivante.';

  @override
  String get cardioPhaseCues => 'Afficher et sonner les changements de phase';

  @override
  String get cardioPhaseCuesHint =>
      'Un compte à rebours de 3 secondes et un bandeau plein écran, avec le son du minuteur de repos.';

  @override
  String cardioPhaseOf(int phase, int phases) {
    return 'Phase $phase sur $phases';
  }

  @override
  String cardioRoundOf(int round, int rounds) {
    return 'Tour $round sur $rounds';
  }

  @override
  String get cardioPhaseLeft => 'restant';

  @override
  String cardioPhaseThen(String phase) {
    return 'Puis $phase';
  }

  @override
  String get cardioPhaseLast => 'Dernière phase';

  @override
  String get cardioPhaseByHand => 'Touche Suivant quand c’est fait';

  @override
  String get cardioPhaseRestart => 'Relancer la phase';

  @override
  String get cardioPhaseRestarted => 'Phase relancée';

  @override
  String get cardioPhaseTimeline => 'Séance';

  @override
  String cardioPhaseToGo(String time) {
    return 'encore $time';
  }

  @override
  String get cardioPhaseNow => 'Maintenant';

  @override
  String cardioPhaseStartsIn(String phase) {
    return '$phase dans';
  }

  @override
  String cardioPhaseStarted(String phase) {
    return 'Maintenant : $phase';
  }

  @override
  String get cardioLiveFullScreen => 'Plein écran';

  @override
  String get cardioLiveFullScreenHint =>
      'Le temps, la distance et la fréquence cardiaque sont enregistrés sur la série suivante quand tu termines.';

  @override
  String get devicesHeartFrom => 'Fréquence cardiaque depuis';

  @override
  String devicesHeartUsing(String device) {
    return 'Source : $device';
  }

  @override
  String devicesHeartFallback(String primary, String device) {
    return '$primary n’envoie rien · source : $device';
  }

  @override
  String get devicesHeartNone => 'Aucune fréquence cardiaque reçue';

  @override
  String get devicesHeartInUse => 'Fréquence cardiaque utilisée';

  @override
  String get tabWellness => 'Bien-être';

  @override
  String get profileExercisesHint => 'Bibliothèque, exercices perso, vidéos';

  @override
  String get wlRowOff => 'Désactivé';

  @override
  String get wlRowOn => 'Activé';

  @override
  String wlRowOnWith(String store) {
    return 'Activé · $store';
  }

  @override
  String get wlPageOn => 'Tout au même endroit';

  @override
  String get wlPageOff => 'Désactivé';

  @override
  String get wlMasterOnHint =>
      'Forme, sommeil et courbatures dans Aujourd’hui, et l’onglet Bien-être';

  @override
  String get wlMasterOffHint =>
      'Désactivé : pas de carte dans Aujourd’hui ni d’onglet Bien-être';

  @override
  String get wlGroupConnections => 'Connexions';

  @override
  String get wlGroupToday => 'Dans Aujourd’hui';

  @override
  String get wlGroupTab => 'Dans l’onglet Bien-être';

  @override
  String get wlGroupSleep => 'Sommeil';

  @override
  String get wlGroupData => 'Données';

  @override
  String get wlSyncHint =>
      'Écrit les séances et le poids du corps ; lit le sommeil et les données cardiaques';

  @override
  String get wlSyncHintOff =>
      'Écrit toujours tes séances et ton poids du corps';

  @override
  String get wlAllowAction => 'Autoriser';

  @override
  String get wlSoreness => 'Courbatures';

  @override
  String get wlSorenessHint => 'Muscles encore en récupération';

  @override
  String get wlScores => 'Scores de Forme et de Sommeil';

  @override
  String get wlScoresHint =>
      'Désactivé, masque les deux, aussi dans Aujourd’hui';

  @override
  String get wlTrainingLoad => 'Charge d’entraînement';

  @override
  String get wlTrainingLoadHint =>
      'Le cadran Sollicitation et la carte de charge';

  @override
  String get wlShownWithActivity =>
      'S’affiche quand tu as une activité notée ou importée';

  @override
  String get wlMuscleRecovery => 'Récupération musculaire';

  @override
  String get wlBiomarkers => 'Biomarqueurs';

  @override
  String get wlBodyWeightOnly => 'Poids du corps seulement, sans montre';

  @override
  String get wlNeedsWatch => 'Nécessite une montre';

  @override
  String get wlSleepGoal => 'Objectif de sommeil';

  @override
  String get wlSleepGoalBody =>
      'Le sommeil que tu vises pour une nuit ordinaire. L’entraînement et la dette de sommeil s’y ajoutent.';

  @override
  String get wlSleepGoalSteps => 'Par pas de 15 min · de 6 h à 10 h';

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
  String get wlDone => 'OK';

  @override
  String get wlReadiness => 'Forme';

  @override
  String get wlSleep => 'Sommeil';

  @override
  String get wlStrain => 'Sollicitation';

  @override
  String get wlNoData => 'Pas de données';

  @override
  String get wlNeedsAccess => 'Accès nécessaire';

  @override
  String get wlLearning => 'Apprentissage';

  @override
  String get wlNotScored => 'Pas encore de score';

  @override
  String wlAsleep(String time) {
    return 'Sommeil $time';
  }

  @override
  String wlLearningCount(int nights, int total) {
    return '$nights/$total';
  }

  @override
  String get wlNoSleepLastNight =>
      'Pas de données de sommeil pour la nuit dernière';

  @override
  String get wlNoSleepThatNight =>
      'Pas de données de sommeil pour cette nuit-là';

  @override
  String wlLearningOf(int nights, int total) {
    return 'Apprentissage de ta normale : nuit $nights sur $total';
  }

  @override
  String wlStrainPoints(int points) {
    String _temp0 = intl.Intl.pluralLogic(
      points,
      locale: localeName,
      other: '$points points de charge',
      one: '$points point de charge',
    );
    return '$_temp0';
  }

  @override
  String wlStrainSub(int points) {
    String _temp0 = intl.Intl.pluralLogic(
      points,
      locale: localeName,
      other: '$points points',
      one: '$points point',
    );
    return '$_temp0';
  }

  @override
  String get wlNothingYet => 'Rien encore aujourd’hui';

  @override
  String get wlRestDay => 'Un jour de repos';

  @override
  String get wlAddTitle => 'Ajouter Sommeil et Forme';

  @override
  String get wlAddBody =>
      'Un score de Forme et un score de Sommeil chaque matin, et une séance plus légère proposée les jours bas.';

  @override
  String wlConnect(String store) {
    return 'Connecter $store';
  }

  @override
  String get wlConnectNote =>
      'Lecture seule. N’est envoyé à ton compte que si tu l’actives.';

  @override
  String get wlNewTitle => 'Nouveau : Sommeil et Forme';

  @override
  String wlNewBody(String store) {
    return 'Tes séances sont déjà synchronisées avec $store. Autorise les données de sommeil et cardiaques, et Sore Today évalue ta nuit et ta matinée.';
  }

  @override
  String get wlStatusCalibrating => 'Calibrage';

  @override
  String get wlStatusBelow => 'Sous l’habituel';

  @override
  String get wlStatusSteady => 'Stable';

  @override
  String get wlStatusBuilding => 'En hausse';

  @override
  String get wlStatusPushing => 'Forte charge';

  @override
  String get wlStatusOverreaching => 'Surcharge';

  @override
  String get wlLineCalibrating =>
      'Apprend ta semaine habituelle : il faut 4 semaines et 8 jours d’entraînement.';

  @override
  String get wlLineBelow => 'Moins que ta semaine habituelle.';

  @override
  String get wlLineSteady => 'Tu maintiens ton niveau.';

  @override
  String get wlLineBuilding =>
      'Un peu plus que d’habitude : c’est de là que viennent les progrès.';

  @override
  String get wlLinePushing =>
      'Une grosse semaine ; surveille ton sommeil et ta Forme.';

  @override
  String get wlLineOverreaching => 'Bien au-dessus de ta semaine habituelle.';

  @override
  String wlLoadWeek(int points, String ratio) {
    String _temp0 = intl.Intl.pluralLogic(
      points,
      locale: localeName,
      other: '$points points en 7 jours · ×$ratio ta semaine habituelle',
      one: '$points point en 7 jours · ×$ratio ta semaine habituelle',
    );
    return '$_temp0';
  }

  @override
  String wlLoadWeekPlain(int points) {
    String _temp0 = intl.Intl.pluralLogic(
      points,
      locale: localeName,
      other: '$points points en 7 jours',
      one: '$points point en 7 jours',
    );
    return '$_temp0';
  }

  @override
  String wlUsualMark(int points) {
    return 'habituel $points';
  }

  @override
  String wlLiftingPoints(int points) {
    return 'Muscu $points';
  }

  @override
  String wlCardioPoints(int points) {
    return 'Cardio $points';
  }

  @override
  String wlLastNight(String from, String to) {
    return 'Nuit dernière $from – $to';
  }

  @override
  String get wlHrv => 'VFC';

  @override
  String get wlNightHr => 'Fréquence cardiaque nocturne';

  @override
  String get wlBreathing => 'Respiration';

  @override
  String get wlSpo2 => 'SpO₂';

  @override
  String get wlTemperature => 'Température';

  @override
  String get wlTimeAsleep => 'Temps de sommeil';

  @override
  String get wlBodyWeight => 'Poids du corps';

  @override
  String get wlVo2max => 'VO₂ max';

  @override
  String get wlSteps => 'Pas';

  @override
  String get wlActiveEnergy => 'Énergie active';

  @override
  String get wlTyped => 'saisi';

  @override
  String get wlStrainLoadTitle => 'Sollicitation et charge';

  @override
  String wlScaleLine(int points, int reads) {
    return 'Ton jour d’entraînement habituel fait $points points, donc un jour comme celui-là donne $reads.';
  }

  @override
  String get wlScaleDefault =>
      'Tant qu’il n’y a pas 6 jours d’entraînement en 6 semaines, la Sollicitation utilise une échelle de 75 : un jour de 75 points donne 63.';

  @override
  String get wlStrainInfo =>
      'La Sollicitation, c’est l’entraînement du jour en points de charge : 3 par série de travail, 1,5 par série facile, et chaque minute de cardio selon sa zone de fréquence cardiaque. Elle est mise à l’échelle de ton jour d’entraînement habituel ; pour la plupart des pratiquants, un jour comme celui-là donne environ 60.';

  @override
  String get wlLoadInfo =>
      'La charge d’entraînement compare les points de charge des 7 derniers jours à ta semaine habituelle, soit les 6 dernières semaines ÷ 6. Elle décrit la semaine ; elle ne prédit rien.';

  @override
  String get wlSessions => 'Aujourd’hui';

  @override
  String wlHardSets(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count séries dures × 3',
      one: '$count série dure × 3',
    );
    return '$_temp0';
  }

  @override
  String wlEasySets(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count séries faciles × 1,5',
      one: '$count série facile × 1,5',
    );
    return '$_temp0';
  }

  @override
  String wlZoneMinutes(int minutes, int zone, String weight) {
    return '$minutes min en zone $zone × $weight';
  }

  @override
  String wlCardioMinutes(int minutes, String weight) {
    return '$minutes min × $weight';
  }

  @override
  String get wlLoadPoints => 'Points de charge';

  @override
  String wlTotalPoints(int points) {
    return '= $points';
  }

  @override
  String get wlNoTraining => 'Pas d’entraînement ce jour-là.';

  @override
  String wlLoadAgainst(int points, int usual) {
    String _temp0 = intl.Intl.pluralLogic(
      points,
      locale: localeName,
      other:
          '$points points sur les 7 derniers jours, pour une semaine habituelle de $usual.',
      one:
          '$points point sur les 7 derniers jours, pour une semaine habituelle de $usual.',
    );
    return '$_temp0';
  }

  @override
  String get wlSixWeeks => '6 semaines';

  @override
  String get wlBlocks => 'Blocs de 7 jours';

  @override
  String get wlUsualWeek => 'Semaine habituelle';

  @override
  String get wlLifting => 'Muscu';

  @override
  String get wlCardio => 'Cardio';

  @override
  String get wlSetsPerMuscle => 'Séries par muscle';

  @override
  String get wlInProgress => 'dans Progrès';

  @override
  String get wlWorkout => 'Séance';

  @override
  String get wlSorenessOverline => 'COURBATURES';

  @override
  String wlRecovering(String muscles) {
    return 'En récupération : $muscles';
  }

  @override
  String wlFromWorkouts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'D’après tes $count dernières séances',
      one: 'D’après ta dernière séance',
    );
    return '$_temp0';
  }

  @override
  String get wlExportNote =>
      'Le fichier contient tes données de santé : sommeil, cœur, bilans et Forme.';

  @override
  String get wlInfo => 'C’est quoi ?';

  @override
  String get ciOverline => 'BILAN';

  @override
  String get ciPastOverline => 'PAS DE BILAN POUR CE JOUR';

  @override
  String get ciThreeQuestions => 'Trois questions';

  @override
  String get ciQuestion => 'Comment te sens-tu ce matin ?';

  @override
  String ciPastQuestion(String weekday) {
    return 'Comment te sentais-tu $weekday matin ?';
  }

  @override
  String get ciBody => 'Tes courbatures, ton repos et ton stress.';

  @override
  String get ciBodyNight =>
      'Tes courbatures, ton repos et ton stress, et quand tu as dormi.';

  @override
  String get ciCheckIn => 'Faire le bilan';

  @override
  String get ciNotToday => 'Pas aujourd’hui';

  @override
  String get ciAdd => 'Ajouter un bilan';

  @override
  String get ciLeaveEmpty => 'Laisser vide';

  @override
  String get ciSheetTitle => 'Bilan du matin';

  @override
  String get ciTodayTitle => 'Bilan du jour';

  @override
  String ciAnsweredAt(String time) {
    return 'répondu à $time';
  }

  @override
  String get ciChangeAnyTime => 'Modifiable à tout moment aujourd’hui.';

  @override
  String get ciLastNight => 'Nuit dernière';

  @override
  String get ciClear => 'Effacer';

  @override
  String get ciBedtime => 'Heure du coucher';

  @override
  String get ciWakeTime => 'Heure du lever';

  @override
  String get ciSetTime => 'Définir';

  @override
  String get ciNightHint =>
      'Pas de nuit depuis une montre : ajoute quand tu as dormi, ou laisse vide.';

  @override
  String ciInBed(String time) {
    return '$time au lit';
  }

  @override
  String get ciSleepQuality => 'Qualité du sommeil';

  @override
  String get ciQualityLow => '1 mauvaise';

  @override
  String get ciQualityHigh => '5 excellente';

  @override
  String get ciSoreness => 'Courbatures';

  @override
  String get ciSorenessLow => '1 aucune';

  @override
  String get ciSorenessHigh => '5 très fortes';

  @override
  String get ciRested => 'Repos';

  @override
  String get ciRestedQuestion => 'À quel point as-tu récupéré ?';

  @override
  String get ciRestedLow => '1 à plat';

  @override
  String get ciRestedHigh => '5 au top';

  @override
  String get ciStress => 'Stress';

  @override
  String get ciStressLow => '1 calme';

  @override
  String get ciStressHigh => '5 très fort';

  @override
  String get ciHeart => 'Fréquence cardiaque au repos ou VFC';

  @override
  String get ciOptional => 'facultatif';

  @override
  String get ciRestingHr => 'Fréquence cardiaque au repos';

  @override
  String get ciBpm => 'bpm';

  @override
  String get ciHrv => 'VFC';

  @override
  String get ciMs => 'ms';

  @override
  String ciRange(int low, int high) {
    return '$low à $high';
  }

  @override
  String get ciSave => 'Enregistrer';

  @override
  String get ciConfirmTitle => 'C’est bien ça ?';

  @override
  String ciConfirmShort(String from, String to, String length) {
    return 'De $from à $to, cela fait $length de sommeil. Moins d’une heure, c’est rare : vérifie l’heure du lever.';
  }

  @override
  String ciConfirmLong(String from, String to, String length) {
    return 'De $from à $to, cela fait $length de sommeil. Plus de 14 heures, c’est rare : vérifie l’heure du coucher.';
  }

  @override
  String get ciChange => 'Changer';

  @override
  String get ciConfirmSave => 'Oui, enregistrer';

  @override
  String get ciAnswersTitle => 'Bilan de ce matin';

  @override
  String get ciPastAnswersTitle => 'Bilan de ce matin-là';

  @override
  String ciOfFive(int value) {
    return '$value sur 5';
  }

  @override
  String get ciOfFiveSuffix => ' sur 5';

  @override
  String ciNightLine(String from, String to, String length) {
    return 'Nuit notée $from – $to, $length au lit';
  }

  @override
  String ciQualityLine(String answer) {
    return 'qualité $answer';
  }

  @override
  String ciTypedHr(int bpm) {
    return 'Fréquence cardiaque au repos $bpm bpm';
  }

  @override
  String ciTypedHrv(int ms) {
    return 'VFC $ms ms';
  }

  @override
  String ciYouSaid(String answer) {
    return 'Ta réponse ce matin : $answer';
  }

  @override
  String get wlDailyCheckIn => 'Bilan quotidien';

  @override
  String get wlDailyCheckInHint =>
      'Courbatures, repos, stress : trois touches chaque matin';

  @override
  String get wlCheckInShown => 'Bilan';

  @override
  String get wlCheckInShownHint => 'Les réponses de ce matin';

  @override
  String wlSetUpBody(String store) {
    return 'Active-le étape par étape : ce que tu y gagnes, la connexion à $store, le bilan du matin.';
  }

  @override
  String get wlSetUp => 'Configurer Bien-être';

  @override
  String get wlSetUpNote =>
      'Les données déjà recueillies restent jusqu’à ce que tu les supprimes.';

  @override
  String wlDaysCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count jours',
      one: '$count jour',
    );
    return '$_temp0';
  }

  @override
  String wlCheckInsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count bilans',
      one: '$count bilan',
    );
    return '$_temp0';
  }

  @override
  String wlStoredBoth(String days, String checkIns) {
    return 'Enregistré : $days et $checkIns';
  }

  @override
  String wlStoredOne(String what) {
    return 'Enregistré : $what';
  }

  @override
  String get wgWhatTitle => 'T’entraîner selon ta récupération';

  @override
  String get wgWhatBody =>
      'Sore Today lit ta nuit et ton entraînement et te dit chaque matin à quel point pousser.';

  @override
  String get wgWhatToday => 'Forme et courbatures dans Aujourd’hui';

  @override
  String get wgWhatTodayHint => 'Chaque matin, avant l’entraînement';

  @override
  String get wgWhatLighter =>
      'Un jour plus bas, Aujourd’hui propose de garder les poids, une séance plus légère ou un cardio plus facile';

  @override
  String get wgWhatLighterHint =>
      'Tu choisis, et cela ne vaut que pour ce jour-là';

  @override
  String get wgWhatTab => 'L’onglet Bien-être';

  @override
  String get wgWhatTabHint =>
      'Sommeil, sollicitation, énergie et tes tendances';

  @override
  String get wgTurnOn => 'Activer Bien-être';

  @override
  String get wgNotNow => 'Pas maintenant';

  @override
  String get wgConnectBody =>
      'Ta montre ou ta bague enregistre déjà ton sommeil. Sore Today le lit pour évaluer ta nuit et ta matinée.';

  @override
  String get wgReadSleep => 'Sommeil';

  @override
  String get wgReadSleepHint => 'Phases, temps de sommeil, heure du coucher';

  @override
  String get wgReadHeart =>
      'Variabilité de la fréquence cardiaque et fréquence cardiaque nocturne';

  @override
  String get wgReadHeartHint => 'Par rapport à ta propre normale';

  @override
  String get wgReadBody => 'Respiration, SpO₂ et température';

  @override
  String get wgReadBodyHint => 'Seulement pour alerter, jamais pour ajouter';

  @override
  String get wgWrites => 'Écrit tes séances et ton poids du corps';

  @override
  String get wgWritesHint => 'Comme la synchro le fait aujourd’hui';

  @override
  String wgConnectNote(String store) {
    return 'Lecture seule. Cela reste sur ce téléphone, sauf si tu laisses ton compte le synchroniser. $store te demande ensuite.';
  }

  @override
  String get wgCheckInTitle => 'Un bilan chaque matin';

  @override
  String get wgCheckInBody =>
      'Courbatures, repos, stress : trois questions rapides. Ta montre ne peut pas sentir ça.';

  @override
  String get wgCheckInNote =>
      'Pas de montre ? Le bilan demande aussi quand tu as dormi.';

  @override
  String get wgTurnOnCheckIn => 'Activer';

  @override
  String get wgDoneTitle => 'Bien-être est activé';

  @override
  String get wgDoneBody =>
      'La Sollicitation et la charge d’entraînement partent dès maintenant de ton journal ; tes nuits et tes bilans sont gardés à partir d’aujourd’hui.';

  @override
  String get wgConnected => 'Connecté';

  @override
  String get wgNotConnected => 'Non connecté';

  @override
  String get wgMorningCheckIn => 'Bilan du matin';

  @override
  String get wgSorenessOnToday => 'Courbatures dans Aujourd’hui';

  @override
  String get wgTabAdded => 'Ajouté à la barre d’onglets';

  @override
  String get wgWhere => 'Tu peux tout changer dans Profil → Bien-être.';

  @override
  String get wgNewOverline => 'NOUVEAU';

  @override
  String get wgNewTitle => 'Nouveau : Bien-être';

  @override
  String get wgNewBody =>
      'Tes muscles courbaturés ici chaque matin, un bilan quotidien, et l’onglet Bien-être avec la sollicitation et la charge d’entraînement.';

  @override
  String get wgSetItUp => 'Configurer';

  @override
  String get wgNewNote => 'Une minute environ. Plus tard : Profil → Bien-être.';

  @override
  String get slGreat => 'Excellent';

  @override
  String get slGood => 'Bon';

  @override
  String get slFair => 'Correct';

  @override
  String get slPoor => 'Mauvais';

  @override
  String get slTimeAsleep => 'Temps de sommeil';

  @override
  String get slEfficiency => 'Efficacité';

  @override
  String get slContinuity => 'Continuité';

  @override
  String get slDeepSleep => 'Sommeil profond';

  @override
  String get slRemSleep => 'Sommeil paradoxal';

  @override
  String get slDip => 'Baisse de la fréquence cardiaque';

  @override
  String get slBedtimeConsistency => 'Régularité du coucher';

  @override
  String slWeight(String weight) {
    return '× $weight %';
  }

  @override
  String get slDeep => 'Profond';

  @override
  String get slRem => 'Paradoxal';

  @override
  String get slLight => 'Léger';

  @override
  String get slAwake => 'Éveil';

  @override
  String get slLoggedByYou => 'Noté par toi';

  @override
  String slAsleepNeeded(String needed) {
    return 'de sommeil · $needed nécessaires';
  }

  @override
  String slInBedNeeded(String needed) {
    return 'au lit · $needed nécessaires';
  }

  @override
  String slTonight(String time) {
    return 'Ce soir : $time';
  }

  @override
  String slDebt(String time) {
    return 'Dette $time';
  }

  @override
  String slOfNeeded(String asleep, String needed) {
    return '$asleep sur $needed nécessaires';
  }

  @override
  String slInBedOfNeeded(String inBed, String needed) {
    return '$inBed au lit sur $needed nécessaires';
  }

  @override
  String slEfficiencyValue(int percent) {
    return '$percent % de ton temps au lit';
  }

  @override
  String slAwakenings(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count réveils',
      one: '$count réveil',
      zero: 'Aucun réveil',
    );
    return '$_temp0';
  }

  @override
  String slOf(String value, String target) {
    return '$value sur $target';
  }

  @override
  String slDipValue(int percent, int day, int night) {
    return '$percent % : $day bpm le jour, $night la nuit';
  }

  @override
  String slAsleepAt(String time) {
    return 'Endormissement à $time';
  }

  @override
  String slInBedAt(String time) {
    return 'Au lit à $time';
  }

  @override
  String slNoUsualBedtime(String at) {
    return '$at. Une heure habituelle demande 3 nuits en une semaine';
  }

  @override
  String slAtUsual(String at, String usual) {
    return '$at, ton heure habituelle ($usual)';
  }

  @override
  String slAfterUsual(String at, int minutes, String usual) {
    return '$at, $minutes min après ton heure habituelle ($usual)';
  }

  @override
  String slBeforeUsual(String at, int minutes, String usual) {
    return '$at, $minutes min avant ton heure habituelle ($usual)';
  }

  @override
  String get slMissingStages =>
      'Aucune phase n’a été enregistrée pour cette nuit : le sommeil profond et paradoxal ne sont pas comptés.';

  @override
  String get slMissingDip =>
      'Sans ta fréquence cardiaque de la veille, sa baisse nocturne n’est pas comptée.';

  @override
  String get slMissingBedtime =>
      'La régularité du coucher commence dès que 3 des 7 dernières nuits sont là.';

  @override
  String get slMissingRest => 'Les autres éléments comptent davantage.';

  @override
  String get slQuality => 'Qualité';

  @override
  String slYouSaid(int quality) {
    return 'Ta réponse : $quality sur 5';
  }

  @override
  String get slBedtime => 'Coucher';

  @override
  String get slToday => 'Aujourd’hui';

  @override
  String slBankShort(String time) {
    return '$time de retard sur les 7 dernières nuits';
  }

  @override
  String slBankAhead(String time) {
    return '$time d’avance sur les 7 dernières nuits';
  }

  @override
  String get slBankEven => 'À l’équilibre sur les 7 dernières nuits';

  @override
  String get slBankCaption =>
      'Minutes par rapport à ton objectif, la plus récente à droite. Les nuits récentes comptent le plus ; une dette se rembourse sur plusieurs nuits.';

  @override
  String slPlus(String time) {
    return '+ $time';
  }

  @override
  String get slYourGoal => 'Ton objectif';

  @override
  String get slForTraining => 'Pour l’entraînement du jour';

  @override
  String slPoints(int points) {
    String _temp0 = intl.Intl.pluralLogic(
      points,
      locale: localeName,
      other: '$points points',
      one: '$points point',
    );
    return '$_temp0';
  }

  @override
  String get slPayingBack => 'Remboursement de la dette';

  @override
  String slQuarterOf(String time) {
    return 'un quart de $time';
  }

  @override
  String get slChangeGoal => 'Changer l’objectif de sommeil';

  @override
  String get slLast14 => '14 dernières nuits';

  @override
  String slGoal(String goal) {
    return 'objectif $goal';
  }

  @override
  String get slBank => 'Solde de sommeil';

  @override
  String get slNeededTonight => 'Sommeil nécessaire ce soir';

  @override
  String get slNeededAfter => 'Sommeil nécessaire la nuit suivante';

  @override
  String get slStages => 'Phases';

  @override
  String get slContributors => 'Composantes';

  @override
  String get slLastNight => 'Nuit dernière';

  @override
  String get slInfo =>
      'Le score de Sommeil note ton sommeil principal sur 100 par rapport au sommeil dont tu avais besoin : temps de sommeil, efficacité, réveils, sommeil profond et paradoxal, baisse de ta fréquence cardiaque et proximité avec ton heure de coucher habituelle. Une nuit notée dans le bilan est évaluée selon sa durée, ta réponse sur la qualité et ton heure de coucher.';

  @override
  String get slAsleep => 'de sommeil';

  @override
  String get slInBed => 'au lit';

  @override
  String slQualityOf(int quality) {
    return '$quality sur 5';
  }

  @override
  String get slQualityLabel => 'qualité';

  @override
  String get slChangeNight => 'Changer l’heure du coucher ou du lever';

  @override
  String get slLoggedNote =>
      'Pas de phases, d’efficacité ni de baisse de la fréquence cardiaque sans montre ou bague. Une nuit enregistrée par ta montre remplace toujours celle que tu as notée.';

  @override
  String get slLoggedCaption =>
      'Une nuit notée compte comme une nuit mesurée pour le sommeil nécessaire et le solde de sommeil.';

  @override
  String get slNeedsWatchOrCheckIn => 'Nécessite une montre ou le bilan';

  @override
  String get rdOverline => 'FORME';

  @override
  String get rdHigh => 'Élevée';

  @override
  String get rdModerate => 'Moyenne';

  @override
  String get rdLow => 'Basse';

  @override
  String get rdFromWatch => 'D’après ta montre';

  @override
  String get rdFromCheckIn => 'D’après ton bilan';

  @override
  String get rdFromBoth => 'D’après ta montre et ton bilan';

  @override
  String get rdLearningNormal => 'Apprentissage de ta normale';

  @override
  String rdChipHrv(int value) {
    return 'VFC $value';
  }

  @override
  String rdChipNightHr(int value) {
    return 'FC nuit $value';
  }

  @override
  String rdChipSleep(int score) {
    return 'Sommeil $score';
  }

  @override
  String get rdAddFeel => 'Ajoute comment tu te sens';

  @override
  String get rdAddFeelBody => 'Trois touches ; la Forme en tient compte.';

  @override
  String get rdLineBodySignals =>
      'Plusieurs signaux sont hors de ta plage normale. Un jour facile peut aider.';

  @override
  String rdLineLowHard(String name) {
    return 'Ta Forme est basse et « $name » est une séance dure.';
  }

  @override
  String get rdLineLow =>
      'Ta Forme est basse aujourd’hui. Un jour facile peut te convenir.';

  @override
  String get rdLineOverreaching =>
      'Une très grosse semaine d’entraînement : bien au-dessus de l’habituel.';

  @override
  String rdLineSleepDebt(String time) {
    return 'Il te manque $time de sommeil cette semaine.';
  }

  @override
  String get rdLineBouncedBack =>
      'De retour à Élevée après deux jours plus bas.';

  @override
  String get rdLineModerateHold =>
      'Ta Forme est un peu basse. Garder tes poids aujourd’hui peut convenir.';

  @override
  String rdLineModerate(String name) {
    return 'Ta Forme est moyenne. « $name » comme prévu.';
  }

  @override
  String get rdLineModerateCardio =>
      'Ta Forme est moyenne. Ton cardio comme prévu.';

  @override
  String get rdLineModerateFree => 'Ta Forme est moyenne. Un jour normal.';

  @override
  String rdLineHigh(String name) {
    return 'Ta Forme est élevée. Un bon jour pour « $name ».';
  }

  @override
  String get rdLineHighFree => 'Ta Forme est élevée. Profite de la journée.';

  @override
  String get rdLighterTitle => 'Plus léger aujourd’hui ?';

  @override
  String get rdRestTitle => 'Plus facile aujourd’hui ?';

  @override
  String get rdLighterBody =>
      'Une série de moins sur chaque exercice qui en a trois ou plus, une rep de plus en réserve là où le plan fixe un RIR, pas de poids en plus, et un cardio plus facile. Juste pour aujourd’hui.';

  @override
  String get rdRestBody =>
      'Repose-toi aujourd’hui, ou garde la séance et allège-la. Ton plan reste tel quel.';

  @override
  String get rdGoLighter => 'Alléger';

  @override
  String get rdMoveIt => 'Déplacer';

  @override
  String get rdAsPlanned => 'S’entraîner comme prévu';

  @override
  String get rdRestToday => 'Se reposer aujourd’hui';

  @override
  String rdChoseLighter(String name) {
    return '« $name » est allégé aujourd’hui.';
  }

  @override
  String get rdChoseMoved => 'Déplacé à demain.';

  @override
  String get rdChoseRestOnly => 'Repos aujourd’hui.';

  @override
  String rdChoseRest(String name) {
    return 'Repos aujourd’hui. « $name » reste dans ton plan.';
  }

  @override
  String rdLighterNotice(String name) {
    return '« $name » allégé pour aujourd’hui';
  }

  @override
  String rdMovedNotice(String name) {
    return '« $name » déplacé à demain';
  }

  @override
  String get rdRestNotice => 'Jour de repos noté';

  @override
  String get rdCantMove => 'Impossible de déplacer ce jour à demain';

  @override
  String get rdHoldTitle => 'Garder tes poids aujourd’hui ?';

  @override
  String get rdHoldBody =>
      'Mêmes poids que la dernière fois sur chaque mouvement. Séries, reps et cardio comme prévu. Juste pour aujourd’hui.';

  @override
  String get rdKeepWeights => 'Garder les poids';

  @override
  String get rdCardioTitle => 'Cardio plus facile aujourd’hui ?';

  @override
  String rdCardioBody(String name) {
    return '« $name » à une allure facile (zone 2) et environ un quart plus court. Juste pour aujourd’hui.';
  }

  @override
  String get rdMakeEasier => 'Rendre plus facile';

  @override
  String get rdAsPlannedShort => 'Comme prévu';

  @override
  String get rdNoteLearning => 'Ta normale est encore en apprentissage.';

  @override
  String get rdNoteCheckIn => 'D’après ton bilan.';

  @override
  String rdHeldNotice(String name) {
    return '$name : poids gardés pour aujourd’hui';
  }

  @override
  String get rdCardioNotice => 'Cardio facilité pour aujourd’hui';

  @override
  String rdChoseHold(String name) {
    return '$name : mêmes poids que la dernière fois, aujourd’hui seulement.';
  }

  @override
  String rdChoseCardio(String name) {
    return '« $name » est plus facile aujourd’hui.';
  }

  @override
  String get rdHeldChip => 'Poids gardés';

  @override
  String get rdEasierChip => 'Plus facile aujourd’hui';

  @override
  String get wlGroupTraining => 'Entraînement';

  @override
  String get rdApplies => 'Appliquer les changements';

  @override
  String get rdAppliesAsk => 'Demander chaque jour';

  @override
  String get rdAppliesAuto => 'Tout seul';

  @override
  String get rdAppliesAutoHint => 'Une fois ta normale apprise';

  @override
  String get rdAppliesSheetBody =>
      'Quand la Forme suggère de garder les poids ou une séance plus légère.';

  @override
  String get rdAppliesAskBody =>
      'Aujourd’hui demande une fois ; tu choisis. Cela ne vaut que pour ce jour-là.';

  @override
  String get rdAppliesAutoBody =>
      'Appliqué quand tu commences la première séance du jour, avec Annuler. Seulement une fois ta normale apprise (21 nuits) ; d’ici là, Aujourd’hui demande.';

  @override
  String rdWorkoutHold(int score) {
    return 'Forme $score · mêmes poids que la dernière fois aujourd’hui.';
  }

  @override
  String rdWorkoutLighter(int score) {
    return 'Forme $score · plus léger aujourd’hui : une série de moins, pas de poids en plus.';
  }

  @override
  String get rdWorkoutHoldPlain =>
      'Mêmes poids que la dernière fois aujourd’hui.';

  @override
  String get rdWorkoutLighterPlain =>
      'Plus léger aujourd’hui : une série de moins, pas de poids en plus.';

  @override
  String rdWorkoutEasier(int score) {
    return 'Forme $score · cardio plus facile aujourd’hui : zone 2, environ un quart plus court.';
  }

  @override
  String get rdWorkoutEasierPlain =>
      'Cardio plus facile aujourd’hui : zone 2, environ un quart plus court.';

  @override
  String rdEasedIntervals(int rounds, String work, String main, int zone) {
    return 'Cardio plus facile aujourd’hui : les intervalles $rounds × $work sont remplacés par $main en continu en zone $zone.';
  }

  @override
  String rdEasedShorter(int zone, String after, String before) {
    return 'Cardio plus facile aujourd’hui : zone $zone, $after au lieu de $before.';
  }

  @override
  String rdEasedWhy(int score, String change) {
    return 'Forme $score · $change';
  }

  @override
  String rdEasedTitle(int zone) {
    return 'Continu · zone $zone';
  }

  @override
  String get rdKeepOriginal => 'Garder l’original';

  @override
  String rdAutoHeldNotice(String name, int score) {
    return '$name : Forme $score, poids gardés';
  }

  @override
  String rdAutoLighterNotice(String name, int score) {
    return '$name : Forme $score, séance allégée';
  }

  @override
  String rdAutoEasierNotice(String name, int score) {
    return '$name : Forme $score, séance facilitée';
  }

  @override
  String get rdLighterChip => 'Plus léger aujourd’hui';

  @override
  String rdSubtitle(String date, String from, String to) {
    return '$date · nuit dernière $from – $to';
  }

  @override
  String get rdWentIntoIt => 'Ce qui la compose';

  @override
  String get rdPartHrv => 'Variabilité de la fréquence cardiaque';

  @override
  String get rdPartNightHr => 'Fréquence cardiaque nocturne';

  @override
  String get rdPartSleep => 'Sommeil';

  @override
  String get rdPartBody => 'Corps';

  @override
  String rdWeight(int percent) {
    return '× $percent %';
  }

  @override
  String get rdPts => 'pts';

  @override
  String rdAdds(String points) {
    return 'ajoute $points';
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
  String get rdTyped => 'saisi';

  @override
  String rdSleepValue(int score, String band) {
    return 'Score de sommeil $score · $band';
  }

  @override
  String rdBodyValue(int rested, int soreness, int stress) {
    return 'Bilan : repos $rested, courbatures $soreness, stress $stress';
  }

  @override
  String get rdChange => 'Changer';

  @override
  String get rdLeftOut => 'non compté';

  @override
  String get rdNoHrvShared => 'Ton appareil ne partage pas la VFC';

  @override
  String get rdNoHeart => 'Pas de données cardiaques pour la nuit dernière';

  @override
  String get rdCheckInOff => 'Le bilan quotidien est désactivé';

  @override
  String get rdNoCheckIn => 'Pas de bilan pour ce jour';

  @override
  String get rdNoSleepScore => 'Pas de score de sommeil pour la nuit dernière';

  @override
  String rdTotalPlain(String exact) {
    return '$exact, aucune alerte';
  }

  @override
  String rdTotalMinus(String exact, String off) {
    return '$exact – $off';
  }

  @override
  String rdPenaltyLine(String points, int strain) {
    return '$points en moins pour la Sollicitation d’hier ($strain), comptée car il n’y a pas de données cardiaques.';
  }

  @override
  String get rdWarnings => 'Alertes';

  @override
  String rdWarningsOff(String points) {
    return '–$points points';
  }

  @override
  String get rdNoneLastNight => 'Aucune la nuit dernière';

  @override
  String get rdNoneBody =>
      'Ta respiration, ta température et ta SpO₂ sont restées dans ta plage normale. Les alertes ne font que retirer des points.';

  @override
  String rdBreathing(String value) {
    return 'Respiration $value /min';
  }

  @override
  String rdTemperatureAbove(String value) {
    return 'Température $value °C au-dessus de ta moyenne';
  }

  @override
  String rdSpo2(String value) {
    return 'SpO₂ $value %';
  }

  @override
  String rdNormalRange(String low, String high) {
    return 'normal $low–$high';
  }

  @override
  String get rdNoHrvNote =>
      'D’après la fréquence cardiaque et le sommeil. Ton appareil ne partage pas la VFC.';

  @override
  String get rdLast30 => '30 derniers jours';

  @override
  String rdAverage(int score) {
    return 'moyenne $score';
  }

  @override
  String get rdLegendHigh => 'Élevée 67+';

  @override
  String get rdLegendModerate => 'Moyenne 34–66';

  @override
  String get rdLegendLow => 'Basse sous 34';

  @override
  String get rdNoScore =>
      'Pas de Forme pour ce jour. Il faut tes données cardiaques avec quelques semaines de nuits, ou le bilan du matin.';

  @override
  String get rdInfo =>
      'La Forme dit à quel point ton corps a récupéré ce matin par rapport à ta propre normale, de 1 à 100 : variabilité de la fréquence cardiaque, fréquence cardiaque nocturne, score de Sommeil de la nuit dernière et ton bilan, chacun pondéré. Une respiration, une température ou une SpO₂ hors de ta normale retirent des points ; ce n’est jamais un avis médical.';

  @override
  String rdTodaysRange(int low, int high) {
    return 'Plage du jour $low–$high';
  }

  @override
  String rdTodaysRangeUpTo(int high) {
    return 'Plage du jour jusqu’à $high';
  }

  @override
  String rdPlanInRange(int strain) {
    return 'Plan : environ $strain · dans la plage';
  }

  @override
  String rdPlanAbove(int strain) {
    return 'Plan : environ $strain · au-dessus de la plage du jour';
  }

  @override
  String rdPlanUnder(int strain) {
    return 'Plan : environ $strain · sous la plage';
  }

  @override
  String rdPlanPlain(int strain) {
    return 'Plan du jour : environ $strain';
  }

  @override
  String get rdLinePushingNotRecovering =>
      'Une grosse semaine, et tu récupères mal.';

  @override
  String get rdLineOverreachingNotRecovering =>
      'Bien au-dessus de ta semaine habituelle, et tu récupères mal.';

  @override
  String get rdOnToday => 'Forme';

  @override
  String get rdOnTodayHint =>
      'Ou la carte du bilan tant que tu n’as pas répondu';

  @override
  String get rdAdjusts => 'La Forme ajuste ton entraînement';

  @override
  String get rdAdjustsHint =>
      'Propose de garder les poids ou une séance plus légère un jour plus bas';

  @override
  String get enEnergy => 'Énergie';

  @override
  String get enNeeds => 'Nécessite une Forme et une heure de lever';

  @override
  String get enCheckInAndStress => 'Bilan et stress';

  @override
  String get enCheckInAndStressHint =>
      'Les réponses de ce matin et la courbe de stress';

  @override
  String get enEstimate => 'Estimation';

  @override
  String get enNow => 'maintenant';

  @override
  String get enByTonight => 'd’ici ce soir';

  @override
  String enCaption(int readiness, String bedtime) {
    return 'Part d’une Forme de $readiness. D’ici ce soir : avec l’entraînement fait et ce qui est encore prévu, à ton heure de coucher habituelle, $bedtime.';
  }

  @override
  String enCaptionDone(int readiness, String bedtime) {
    return 'Part d’une Forme de $readiness. D’ici ce soir : avec l’activité du jour jusqu’ici, à ton heure de coucher habituelle, $bedtime.';
  }

  @override
  String enCaptionNoBedtime(int readiness) {
    return 'Part d’une Forme de $readiness. « D’ici ce soir » apparaît dès que 3 nuits donnent une heure de coucher habituelle.';
  }

  @override
  String get enInfoIntro =>
      'Une estimation de ce qu’il te reste dans le réservoir maintenant. Elle commence la journée au niveau de ta Forme et baisse avec quatre choses :';

  @override
  String get enInfoReadiness => 'Forme ce matin';

  @override
  String get enInfoReadinessSub => 'le départ';

  @override
  String get enInfoTraining => 'Entraînement jusqu’ici';

  @override
  String enInfoTrainingSub(int strain) {
    return 'Sollicitation $strain × 0,45';
  }

  @override
  String get enInfoStress => 'Stress';

  @override
  String enInfoStressSub(int answer) {
    return 'réponse $answer : seuls 3 et plus retirent des points';
  }

  @override
  String get enInfoStressNone => 'pas de bilan aujourd’hui : rien de retiré';

  @override
  String get enInfoAwake => 'Heures d’éveil';

  @override
  String enInfoAwakeSub(String hours) {
    return '$hours h : 2,5 par heure après les 8 premières';
  }

  @override
  String enInfoNow(String time) {
    return 'Maintenant, $time';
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
    return '« D’ici ce soir » est le même calcul à ton heure de coucher habituelle, $bedtime, avec la Sollicitation de l’entraînement fait et de ce qui est encore prévu : Sollicitation $strain, donc $value.';
  }

  @override
  String enInfoTonightDone(String bedtime, int strain, int value) {
    return '« D’ici ce soir » est le même calcul à ton heure de coucher habituelle, $bedtime, avec la Sollicitation de l’activité du jour jusqu’ici : Sollicitation $strain, donc $value.';
  }

  @override
  String get enInfoTonightNone =>
      '« D’ici ce soir » est le même calcul à ton heure de coucher habituelle. Il faut au moins 3 nuits avec une heure de coucher.';

  @override
  String get enInfoFoot => 'Une estimation, pas une mesure.';

  @override
  String get enGotIt => 'Compris';

  @override
  String get enInfoLabel => 'À propos de l’énergie';

  @override
  String get stTitle => 'Stress, 14 jours';

  @override
  String stAverage(String value) {
    return 'moyenne $value · 1 calme, 5 très fort';
  }

  @override
  String get stToday => 'Aujourd’hui';

  @override
  String stChartLabel(int count, String average) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Stress sur 14 jours : $count réponses, moyenne $average',
      one: 'Stress sur 14 jours : $count réponse, moyenne $average',
    );
    return '$_temp0';
  }

  @override
  String get enNeedsCheckIn => 'Nécessite le bilan';

  @override
  String get bmRestingHr => 'Fréquence cardiaque au repos';

  @override
  String get bmHrvTitle => 'Variabilité de la fréquence cardiaque';

  @override
  String get bmBreathingTitle => 'Fréquence respiratoire';

  @override
  String get bmTyped => 'saisi';

  @override
  String get bmLogged => 'noté';

  @override
  String get bmFromCheckIn => 'Saisi dans ton bilan du matin';

  @override
  String bmSubHrv(String kind) {
    return '$kind, pendant le sommeil';
  }

  @override
  String get bmSubResting => 'Fréquence cardiaque au repos de l’app de santé';

  @override
  String get bmSubNight => 'Pendant le sommeil';

  @override
  String get bmSubTemperatureDeviation =>
      'Pendant le sommeil, par rapport à la référence de l’appareil';

  @override
  String get bmSubAsleep => 'Le sommeil principal de chaque nuit';

  @override
  String get bmSubHealthStore => 'Depuis l’app de santé';

  @override
  String get bmAboutTitle => 'À propos de ce chiffre';

  @override
  String get bmAboutHrv =>
      'La VFC varie d’une nuit à l’autre avec le sommeil, l’entraînement, les voyages et le stress ; la tendance en dit plus qu’une seule nuit. Apple Health enregistre la SDNN et Android la RMSSD, donc ne la compare qu’à la tienne.';

  @override
  String get bmAboutNightHr =>
      'Ta fréquence cardiaque moyenne pendant le sommeil, ou celle au repos quand la nuit n’en a pas. Quelques battements au-dessus de ta normale suivent souvent un jour dur, un repas tardif ou une nuit courte.';

  @override
  String get bmAboutBreathing =>
      'Tes respirations par minute pendant le sommeil, un chiffre stable chez la plupart des gens. Une nuit bien au-dessus de ta normale est plus parlante que le chiffre lui-même.';

  @override
  String get bmAboutSpo2 =>
      'La quantité d’oxygène que ton sang transporte pendant le sommeil, telle que ta montre la mesure. Elle varie peu d’une nuit à l’autre, donc compare-la à ta propre normale.';

  @override
  String get bmAboutTemperature =>
      'Ta température pendant le sommeil, telle que la montre la mesure. De petits écarts par rapport à ta normale en disent plus que le chiffre lui-même.';

  @override
  String get bmAboutAsleep =>
      'Le temps de sommeil dans le sommeil principal de chaque nuit, d’après ta montre ou la nuit que tu as notée. Il n’est signalé qu’en dessous de 90 % du sommeil dont tu avais besoin cette nuit-là.';

  @override
  String get bmAboutVo2max =>
      'Une estimation de ta capacité aérobie, faite par ta montre à partir des marches, des courses et de la fréquence cardiaque. Elle bouge lentement, sur des semaines de cardio.';

  @override
  String get bmAboutSteps =>
      'Les pas de chaque jour, tels que l’app de santé les compte. Les jours varient beaucoup, donc la moyenne en dit plus qu’un seul jour.';

  @override
  String get bmAboutActiveEnergy =>
      'L’énergie dépensée en bougeant, hors repos, telle que l’app de santé la compte. Les jours varient beaucoup, donc la moyenne en dit plus qu’un seul jour.';

  @override
  String bmSevenDay(String value) {
    return '7 jours $value';
  }

  @override
  String bmNeeded(String value) {
    return 'nécessaire $value';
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
      other: 'Pas encore de normale · $nights jours sur 7',
      one: 'Pas encore de normale · $nights jour sur 7',
    );
    return '$_temp0';
  }

  @override
  String bmSpanDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count jours',
      one: '$count jour',
    );
    return '$_temp0';
  }

  @override
  String bmSpanMonths(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count mois',
      one: '$count mois',
    );
    return '$_temp0';
  }

  @override
  String get bmNoValues => 'Aucune valeur sur cette période.';

  @override
  String get bmLatest => 'dernière';

  @override
  String get bmAverage => 'moyenne';

  @override
  String get bmLowest => 'plus basse';

  @override
  String get bmHighest => 'plus haute';

  @override
  String get bmDays => 'jours';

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
          '$count jours avec une valeur, moyenne $average, plus basse $lowest, plus haute $highest',
      one:
          '$count jour avec une valeur, moyenne $average, plus basse $lowest, plus haute $highest',
    );
    return '$_temp0';
  }

  @override
  String get bmLegendWeek =>
      'Une barre par semaine : la moyenne de ses jours, semaines comptées à rebours depuis la dernière';

  @override
  String get bmLegendNormal =>
      'Ta normale telle qu’elle était chaque jour : moyenne ± 1 écart type des 60 jours d’avant';

  @override
  String get bmLegendNeeded =>
      'À partir de 90 % du sommeil dont tu avais besoin cette nuit-là';

  @override
  String get bmLegendWorse => 'Hors de ta normale, du mauvais côté';

  @override
  String bmSevenDayAverage(String value) {
    return 'Moyenne sur 7 jours $value';
  }

  @override
  String get bmInRange => 'Dans ta plage normale';

  @override
  String get bmBelowNormal => 'Sous ta normale';

  @override
  String get bmAboveNormal => 'Au-dessus de ta normale';

  @override
  String get bmEnoughSleep => 'Assez de sommeil';

  @override
  String get bmShortOfSleep => 'Moins que le sommeil nécessaire';

  @override
  String get baTitle => 'Âge biologique';

  @override
  String get baEstimate => 'Estimation';

  @override
  String get baSubtitle =>
      'Une estimation d’après ton sommeil, ton cœur et tes habitudes d’entraînement';

  @override
  String get baYears => 'ans';

  @override
  String get baYr => 'an';

  @override
  String baYourAge(int age) {
    return 'ton âge $age';
  }

  @override
  String baUnderAge(String gap, int age) {
    return '$gap ans de moins que ton âge de $age';
  }

  @override
  String baOverAge(String gap, int age) {
    return '$gap ans de plus que ton âge de $age';
  }

  @override
  String baSameAsAge(int age) {
    return 'identique à ton âge de $age';
  }

  @override
  String get baCardFoot =>
      'D’après ton sommeil, ton cœur et tes habitudes d’entraînement des 30 derniers jours.';

  @override
  String baTooLittle(int nights, int needed) {
    String _temp0 = intl.Intl.pluralLogic(
      nights,
      locale: localeName,
      other:
          'Pas encore assez pour estimer : $nights jours sur $needed avec une valeur de sommeil.',
      one:
          'Pas encore assez pour estimer : $nights jour sur $needed avec une valeur de sommeil.',
      zero:
          'Pas encore assez pour estimer : il faut $needed jours avec une valeur de sommeil.',
    );
    return '$_temp0';
  }

  @override
  String get baNeedsBirthYear =>
      'Il faut ton année de naissance. Ajoute-la là où se règlent tes zones de fréquence cardiaque.';

  @override
  String get baNeedsBirthYearBody =>
      'Il faut ton année de naissance. Ajoute-la dans Profil, sous Corps.';

  @override
  String get baNeedsBirthYearShort => 'Nécessite ton année de naissance';

  @override
  String get baAddBirthYear => 'Ajoute ton année de naissance';

  @override
  String baHabitsRead(String gap) {
    return 'Tes habitudes donnent $gap.';
  }

  @override
  String baBuiltFrom(String nights, String heart, String checkIns) {
    return 'Calculé sur les 30 derniers jours : $nights, $heart, $checkIns ; entraînement des 14 derniers jours.';
  }

  @override
  String baNights(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count nuits',
      one: '$count nuit',
    );
    return '$_temp0';
  }

  @override
  String baHeartDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count jours de données cardiaques',
      one: '$count jour de données cardiaques',
    );
    return '$_temp0';
  }

  @override
  String baCheckIns(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count bilans',
      one: '$count bilan',
    );
    return '$_temp0';
  }

  @override
  String get baWhatMoves => 'Ce qui le fait bouger';

  @override
  String get baWillUse => 'Ce qui sera utilisé';

  @override
  String get baLeftOut => 'non compté';

  @override
  String get baActivity => 'Activité';

  @override
  String get baStrength => 'Muscu';

  @override
  String get baStress => 'Stress';

  @override
  String baSleepInput(String hours) {
    return '$hours h par nuit';
  }

  @override
  String baSleepInRange(String hours) {
    return '$hours h par nuit, entre 7 et 9';
  }

  @override
  String baHeartInput(String bpm) {
    return '$bpm bpm, moyenne sur 30 jours';
  }

  @override
  String baHrvInput(String ms, String expected, int age) {
    return '$ms ms contre $expected attendus à $age ans';
  }

  @override
  String baActivityInput(String minutes) {
    return '$minutes min d’entraînement par semaine';
  }

  @override
  String baStrengthInput(String days) {
    return 'Muscu $days jours par semaine';
  }

  @override
  String get baStrengthOne => 'Muscu 1 jour par semaine';

  @override
  String get baStrengthNone => 'Aucun jour de muscu sur les 14 derniers';

  @override
  String baStressInput(String value) {
    return 'Moyenne des bilans $value';
  }

  @override
  String get baNeedsSleep => 'Nécessite 7 nuits depuis une montre ou le bilan';

  @override
  String get baNeedsHeart =>
      'Nécessite une montre, ou une fréquence cardiaque au repos saisie dans le bilan';

  @override
  String get baNeedsHrv =>
      'Nécessite une montre, ou une VFC saisie dans le bilan';

  @override
  String get baNeedsStress => 'Nécessite le bilan';

  @override
  String get baNotEnough => 'Pas encore assez pour estimer';

  @override
  String baNotEnoughBody(int needed, int have) {
    String _temp0 = intl.Intl.pluralLogic(
      have,
      locale: localeName,
      other:
          'Il faut au moins $needed jours avec une valeur de sommeil. Tu en as $have pour l’instant.',
      one:
          'Il faut au moins $needed jours avec une valeur de sommeil. Tu en as $have pour l’instant.',
      zero:
          'Il faut au moins $needed jours avec une valeur de sommeil. Tu n’en as aucun : connecte une app de santé ou note ta nuit dans le bilan du matin.',
    );
    return '$_temp0';
  }

  @override
  String get baCheckInEachMorning => 'Fais le bilan chaque matin';

  @override
  String get baNotMedical =>
      'Pas un chiffre médical. Il montre comment tes habitudes évoluent ; il ne dit rien sur ta santé.';

  @override
  String get baInfo =>
      'Ton âge civil plus quelques années pour chaque habitude : sommeil, fréquence cardiaque au repos, VFC pour ton âge, minutes d’entraînement, jours de muscu et stress du bilan, dans une limite de 12 ans dans chaque sens. C’est une estimation d’après tes habitudes des dernières semaines, pas une mesure.';

  @override
  String get accountWhatSyncs => 'Ce qui est synchronisé';

  @override
  String get accountWhatSyncsBody =>
      'Tant que ton compte est connecté : tes séances avec la fréquence cardiaque du cardio, routines, programmes, plans, exercices, salles, notes, réglages, année de naissance, poids du corps et mensurations.';

  @override
  String accountWhatSyncsHealth(String covers) {
    return 'Seulement si tu l’actives : les données de santé. $covers.';
  }

  @override
  String get accountHealthSync => 'Synchroniser les données de santé';

  @override
  String get accountHealthSyncCovers =>
      'Sommeil, fréquence cardiaque, VFC, respiration, oxygène sanguin, température, pas, énergie active, VO2 max, scores et bilans';

  @override
  String get accountHealthAskTitle =>
      'Synchroniser aussi les données de santé ?';

  @override
  String accountHealthAskBody(String store) {
    return 'Tes autres appareils et le web peuvent alors les afficher. Cela comprend le sommeil, la fréquence cardiaque, la VFC, la respiration, l’oxygène sanguin, la température, les pas, l’énergie active et la VO2 max de $store, tes scores et tes bilans du matin, et c’est conservé dans ton compte. Tu peux changer cela à tout moment dans Profil.';
  }

  @override
  String get accountHealthAskNo => 'Garder sur ce téléphone';

  @override
  String get accountHealthOffTitle =>
      'Les données de santé ne sont plus synchronisées';

  @override
  String get accountHealthOffBody =>
      'Ce qui est déjà dans ton compte y reste. Pour le supprimer, va dans Profil, Bien-être et touche Supprimer les données de bien-être. Cela les supprime aussi de ce téléphone.';

  @override
  String get accountHealthOffOpen => 'Aller à Bien-être';

  @override
  String get fcRow => 'Priorité de l’app';

  @override
  String get fcWorkouts => 'Séances';

  @override
  String get fcWorkoutsAndWellness => 'Séances + Bien-être';

  @override
  String get fcWellness => 'Bien-être';

  @override
  String get fcSheetBody =>
      'Change ce que l’app affiche. Tes données restent telles quelles.';

  @override
  String get fcCurrent => 'Actuelle';

  @override
  String get fcWorkoutsHint =>
      'Planifie et note ton entraînement : programmes, routines, progrès.';

  @override
  String get fcWorkoutsPrograms => 'Programmes avec semaines et RIR visés';

  @override
  String get fcWorkoutsSmart => 'Séances sur mesure pour ta salle';

  @override
  String get fcWorkoutsProgress => 'Progrès et records';

  @override
  String get fcAlsoWellness => 'Suivre aussi le sommeil et la récupération';

  @override
  String get fcAlsoWellnessHint =>
      'Forme, sommeil et énergie depuis ta montre ou un bilan du matin. Ajoute un onglet Bien-être.';

  @override
  String get fcKeepWellness => 'Garder l’onglet Bien-être';

  @override
  String get fcKeepWellnessHint =>
      'Forme, sommeil et tendances restent comme maintenant.';

  @override
  String get fcWellnessHint =>
      'Sommeil, forme et énergie chaque jour, sans noter de séances.';

  @override
  String get fcWellnessSleep => 'Sommeil et heure du coucher';

  @override
  String get fcWellnessReadiness =>
      'Forme d’après la VFC et la fréquence cardiaque';

  @override
  String get fcWellnessCheckIn => 'Un bilan du matin en 3 touches';

  @override
  String get fcSwitch => 'Changer';

  @override
  String get fcConfirmTitle => 'Passer à Bien-être ?';

  @override
  String get fcConfirmBody =>
      'Les onglets Séances et Progrès seront masqués. Tes séances, routines, programmes et ton historique restent enregistrés et synchronisés. Reviens quand tu veux : tout est là où tu l’as laissé.';

  @override
  String get fcConfirmNothingDeleted => 'Rien n’est supprimé.';

  @override
  String get fcBusyTitle => 'Une séance est en cours';

  @override
  String get fcBusyBody =>
      'Termine ou abandonne d’abord la séance en cours : elle se trouve dans les onglets qui seraient masqués.';

  @override
  String get fcBusyOpen => 'Ouvrir la séance';

  @override
  String get fcBusyClose => 'Fermer';

  @override
  String get fcWellnessIsFocus => 'Bien-être est la priorité de cette app';

  @override
  String get fcWellnessIsFocusHint =>
      'Toujours activé tant que la priorité de l’app est Bien-être';

  @override
  String get fcChange => 'Changer';

  @override
  String get fcBodyGroup => 'Corps';

  @override
  String get fcBodyWeight => 'Poids du corps et mensurations';

  @override
  String get fcBodyWeightNone => 'Aucune pesée';

  @override
  String get obWelcomeName => 'Sore Today';

  @override
  String get obWelcomeLine =>
      'Entraîne-toi, repose-toi et récupère selon tes propres chiffres.';

  @override
  String get obGetStarted => 'Commencer';

  @override
  String get obFocusTitle => 'Qu’attends-tu de Sore Today ?';

  @override
  String get obFocusNote => 'Tu peux changer cela à tout moment dans Profil.';

  @override
  String get obConnectWellnessBody =>
      'Sore Today lit ton sommeil, ta fréquence cardiaque, ta VFC et ton activité. Rien n’est écrit en retour.';

  @override
  String get obReadSleep => 'Sommeil';

  @override
  String get obReadSleepHint => 'Phases, heures du coucher et du lever';

  @override
  String get obReadHeart => 'Fréquence cardiaque et VFC';

  @override
  String get obReadHeartHint => 'Forme par rapport à ta propre normale';

  @override
  String get obReadActivity => 'Pas et séances';

  @override
  String get obReadActivityHint => 'Activité dans Aujourd’hui, Sollicitation';

  @override
  String get obReadBody => 'Respiration, oxygène, température';

  @override
  String get obReadBodyHint => 'Alertes précoces, si ta montre les enregistre';

  @override
  String get obConnectNote =>
      'Les 90 derniers jours sont lus une fois, pour que tes chiffres partent d’un historique.';

  @override
  String get obCheckInWellnessBody =>
      'Trois questions rapides. Sans montre, ajoute aussi ton heure de coucher : c’est par le bilan que Sore Today connaît ta nuit.';

  @override
  String get obSleepGoalTitle => 'Ton objectif de sommeil';

  @override
  String get obSleepGoalBody =>
      'Détermine le sommeil dont tu as besoin et ton heure de coucher chaque soir.';

  @override
  String get obSleepGoalSteps => 'De 6 à 10 heures, par pas de 15 minutes';

  @override
  String get obSleepGoalNote =>
      'Les jours durs augmentent un peu tes besoins, donc certaines nuits demandent plus que l’objectif.';

  @override
  String get obSleepGoalLess => 'Moins de sommeil';

  @override
  String get obSleepGoalMore => 'Plus de sommeil';

  @override
  String get obReadyTitle => 'Tout est réglé';

  @override
  String get obReadyBody => 'Voici ce qui se remplit, et quand.';

  @override
  String get obReadyReading =>
      'Lecture de 90 jours de données de sommeil et cardiaques';

  @override
  String get obReadyReadingHint => 'Tu peux continuer pendant ce temps';

  @override
  String get obReadyRead => '90 jours de données de sommeil et cardiaques lus';

  @override
  String get obReadyReadHint => 'Ton historique est là';

  @override
  String get obReadyHealth => 'Données de sommeil et cardiaques';

  @override
  String get obReadyCheckIn => 'Premier bilan demain matin';

  @override
  String get obReadyCheckInHint => 'Ou maintenant, pour noter la nuit dernière';

  @override
  String get obReadyNormal => 'Ta normale prend environ une semaine';

  @override
  String get obReadyNormalHint =>
      'La Forme te compare à toi-même, à partir de 7 nuits';

  @override
  String get obOpenToday => 'Ouvrir Aujourd’hui';

  @override
  String get wlSyncHintWellness =>
      'Lit les données de sommeil, cardiaques et d’activité ; demande avant d’écrire quoi que ce soit en retour';

  @override
  String get wtFirstTitle => 'Ton premier matin, c’est demain';

  @override
  String get wtFirstBodyWatch =>
      'Porte ta montre cette nuit. Voici ce qui se remplit, et quand.';

  @override
  String get wtCheckInNow => 'Faire le bilan maintenant';

  @override
  String get wtNoNightTitle => 'La nuit dernière n’est pas encore là';

  @override
  String wtNoNightBodyWatch(String store) {
    return 'Elle arrive quand ta montre se synchronise avec $store.';
  }

  @override
  String get wtNoNightBodyCheckIn =>
      'Fais le bilan pour noter la nuit dernière et avoir le chiffre du jour.';

  @override
  String get wtSetupEyebrow => 'Premiers pas';

  @override
  String get wtSetupTitle => 'Choisis comment Sore Today apprend tes journées';

  @override
  String get wtSetupBody =>
      'L’un des deux suffit. Les deux donnent l’image la plus complète.';

  @override
  String wtSetupConnect(String store) {
    return 'Connecter $store';
  }

  @override
  String get wtSetupConnectHint =>
      'Sommeil, fréquence cardiaque, VFC et pas depuis ta montre ou ton téléphone';

  @override
  String get wtSetupCheckIn => 'Activer le bilan du matin';

  @override
  String get wtSetupCheckInHint =>
      'Trois touches par jour, et l’heure du coucher si tu n’as pas de montre';

  @override
  String get wtFeelTitle => 'Comment te sens-tu ce matin ?';

  @override
  String get wtFeelBody => 'Trois touches. Le chiffre se met à jour.';

  @override
  String get wtFactSleep => 'Sommeil';

  @override
  String wtFactSleepValue(int score, String time) {
    return '$score · $time';
  }

  @override
  String get wtFactHrv => 'VFC';

  @override
  String wtFactHrvValue(int value) {
    return '$value ms';
  }

  @override
  String get wtFactNightHr => 'FC nuit';

  @override
  String wtFactNightHrValue(int value) {
    return '$value bpm';
  }

  @override
  String get wtFactRested => 'Repos';

  @override
  String get wtFactStress => 'Stress';

  @override
  String get wtLineBodySignals =>
      'Ton corps montre des signes de fatigue. Reste facile aujourd’hui et couche-toi tôt.';

  @override
  String get wtLineLow =>
      'Forme basse. Un jour léger et une nuit qui commence tôt aident le plus.';

  @override
  String get wtLineOverreaching =>
      'Une grosse semaine derrière toi. La récupération est la priorité aujourd’hui.';

  @override
  String wtLineSleepDebt(String time) {
    return 'Tu manques de sommeil. Vise un coucher avant $time.';
  }

  @override
  String get wtLineSleepDebtNoTime =>
      'Tu manques de sommeil. Te coucher tôt aide le plus.';

  @override
  String get wtLineBouncedBack =>
      'De retour à une Forme élevée. Un bon jour pour un effort plus dur.';

  @override
  String get wtTonight => 'Ce soir';

  @override
  String wtInBedBy(String time) {
    return 'Au lit avant $time';
  }

  @override
  String wtNeedTonight(String time) {
    return '$time de sommeil';
  }

  @override
  String wtTonightFor(String time) {
    return 'pour $time de sommeil';
  }

  @override
  String wtTonightDebt(String time) {
    return 'dette $time';
  }

  @override
  String get wtTonightNoDebt => 'pas de dette de sommeil';

  @override
  String get wtActivity => 'Activité du jour';

  @override
  String get wtSteps => 'Pas';

  @override
  String get wtActiveEnergy => 'Énergie active';

  @override
  String get wtKcal => 'kcal';

  @override
  String wtStrainSoFar(int value) {
    return 'Sollicitation $value';
  }

  @override
  String get wtLogActivity => 'Noter une activité';

  @override
  String get wtBody => 'Corps';

  @override
  String get wtSoreness => 'Courbatures';

  @override
  String get wtYourCheckIn => 'ton bilan';

  @override
  String get wtBodyWeight => 'Poids du corps';

  @override
  String get wtNoWeight => 'Aucune pesée';

  @override
  String get wtWeek => 'Cette semaine';

  @override
  String get wtWeekKey => 'Point : Forme · chiffre : heures de sommeil';

  @override
  String get wtConnectTitle => 'Données de sommeil et cardiaques mesurées';

  @override
  String wtConnectBody(String store) {
    return 'Connecte $store pour ajouter les phases de sommeil, la VFC et les pas depuis ta montre ou ton téléphone.';
  }

  @override
  String get wtConnect => 'Connecter';

  @override
  String get wtNotNow => 'Pas maintenant';

  @override
  String get wtOpenTitle => 'Une séance est encore ouverte';

  @override
  String wtOpenBody(String name) {
    return '« $name » est en cours. Termine la séance pour l’enregistrer dans ton historique ; les séances restent masquées avec la priorité Bien-être.';
  }

  @override
  String get wtTrackLive => 'Suivre en direct avec la priorité Séances';

  @override
  String get wtTonightSetting => 'Ce soir';

  @override
  String get wtTonightSettingHint =>
      'Ton heure de coucher et ta dette de sommeil pour ce soir';

  @override
  String get wtActivitySetting => 'Activité du jour';

  @override
  String get wtActivitySettingHint => 'Pas, énergie active et séances du jour';

  @override
  String get wtrOverline => 'Tendances et historique';

  @override
  String wtrAverageDays(int days) {
    return 'Moyenne sur $days jours';
  }

  @override
  String wtrAverageMonths(int months) {
    return 'Moyenne sur $months mois';
  }

  @override
  String wtrNormal(int low, int high) {
    return 'normal $low–$high';
  }

  @override
  String get wtrNoneInRange => 'Aucun jour sur cette période';

  @override
  String get wtrOneDay => 'La courbe commence au deuxième jour';

  @override
  String get wtrSleepScore => 'Score de sommeil';

  @override
  String wtrActiveDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count jours actifs',
      one: '$count jour actif',
      zero: 'Aucun entraînement',
    );
    return '$_temp0';
  }

  @override
  String get wtrSleepTiming => 'Horaires de sommeil';

  @override
  String get wtrSleepTimingDetail => 'du coucher au lever';

  @override
  String wtrAsleepAgainst(String asleep, String needed) {
    return '$asleep de sommeil · $needed nécessaires';
  }

  @override
  String get wtrNoNights => 'Aucune nuit sur cette période';

  @override
  String wtrBedtimeSpread(int minutes) {
    return 'Coucher ±$minutes min';
  }

  @override
  String wtrWakeSpread(int minutes) {
    return 'Lever ±$minutes min';
  }

  @override
  String wtrBankShort(String time) {
    return 'Solde : $time de retard';
  }

  @override
  String wtrBankAhead(String time) {
    return 'Solde : $time d’avance';
  }

  @override
  String get wtrBankEven => 'Solde à l’équilibre';

  @override
  String get wtrCheckIn => 'Bilan';

  @override
  String get wtrCheckInDetail => '1 = faible · 5 = élevé';

  @override
  String get wtrBodyNote => 'Poids, mensurations, photos';

  @override
  String get wtrLatest => 'dernière';

  @override
  String get wtrDays => 'Jours';

  @override
  String wtrDayScores(String readiness, String sleep) {
    return 'F $readiness · S $sleep';
  }

  @override
  String wtrDayScoresSpoken(String readiness, String sleep) {
    return 'Forme $readiness, Sommeil $sleep';
  }

  @override
  String get wtrCheckedIn => 'Bilan fait';

  @override
  String get wtrNoCheckIn => 'Pas de bilan';

  @override
  String wtrShowAll(int count) {
    return 'Tout voir ($count)';
  }

  @override
  String get wtrDaySubtitle => 'Un jour de l’historique';

  @override
  String get wtrActivity => 'Activité';

  @override
  String wtrSteps(String steps) {
    return '$steps pas';
  }

  @override
  String wtrKcal(String kcal) {
    return '$kcal kcal';
  }

  @override
  String coachManagesPlan(String coach) {
    return '$coach gère ton plan';
  }

  @override
  String get coachManagesPlanBody =>
      'Ton coach change tes programmes, tes routines et tes séances prévues. Tu notes les séances et avances dans le programme comme d’habitude.';

  @override
  String get coachPlanReadOnly => 'Seul ton coach peut changer ceci';

  @override
  String coachChangeNotKept(String coach) {
    return 'Changement non conservé : $coach gère ton plan';
  }

  @override
  String get coachChangeNotKeptNoName =>
      'Changement non conservé : ton coach gère ton plan';

  @override
  String get obServerTitle => 'Où vivent tes données';

  @override
  String get obServerHint =>
      'Tu peux changer cela plus tard dans Réglages, Compte.';

  @override
  String get serverDeviceOnly => 'Cet appareil seulement';

  @override
  String get serverDeviceOnlyHint =>
      'Sans compte. Ton entraînement reste sur ce téléphone ; un fichier de sauvegarde le met à l’abri.';

  @override
  String get serverDefault => 'Serveur Sore Today';

  @override
  String get serverDefaultHint =>
      'Synchro entre appareils, portail web, MCP et API. Tu te connectes ensuite.';

  @override
  String get serverOther => 'Un autre serveur';

  @override
  String get serverOtherHint =>
      'Un serveur Sore Today géré par quelqu’un d’autre. Tu saisis son adresse.';

  @override
  String serverOtherCurrent(String name, String host) {
    return '$name · $host';
  }

  @override
  String get serverAddressTitle => 'Adresse du serveur';

  @override
  String get serverAddressBody =>
      'L’adresse de l’API du serveur, telle que son responsable te l’a donnée.';

  @override
  String get serverAddressHint => 'soretoday.example.com';

  @override
  String get serverAddressCheck => 'Vérifier le serveur';

  @override
  String serverConfirmTitle(String name) {
    return 'Se connecter à $name ?';
  }

  @override
  String serverConfirmBody(String host) {
    return '$host contiendra ton compte et l’entraînement que tu synchronises. Tu t’y connectes ensuite.';
  }

  @override
  String get serverConfirm => 'Se connecter';

  @override
  String get serverBack => 'Retour';

  @override
  String get serverProblemEmpty => 'Saisis l’adresse du serveur.';

  @override
  String get serverProblemInvalid => 'Ce n’est pas une adresse de serveur.';

  @override
  String get serverProblemInsecure =>
      'Ce serveur n’utilise pas https. Seuls les serveurs sécurisés peuvent être ajoutés.';

  @override
  String get serverProblemUnreachable =>
      'Aucun serveur Sore Today n’a répondu à cette adresse.';

  @override
  String get serverProblemTooNew =>
      'Ce serveur demande une version plus récente de l’app. Mets Sore Today à jour et réessaie.';

  @override
  String get serverProblemTooOld =>
      'Ce serveur utilise une version de Sore Today que cette app ne prend plus en charge.';

  @override
  String get serverProblemNoSignIn =>
      'Ce serveur ne permet pas à l’app de se connecter.';

  @override
  String serverSwitchTitle(String name) {
    return 'Quitter $name ?';
  }

  @override
  String serverSwitchBody(String name) {
    return 'Cela te déconnecte de $name. Ton entraînement reste sur ce téléphone et ira vers le nouveau serveur dès que tu t’y connecteras.';
  }

  @override
  String serverSwitchToDeviceBody(String name) {
    return 'Cela te déconnecte de $name. Ton entraînement reste sur ce téléphone, et plus rien n’est synchronisé. Ce que $name contient déjà y reste.';
  }

  @override
  String get serverSwitch => 'Changer';

  @override
  String serverSignInTitle(String name) {
    return 'Se connecter à $name';
  }

  @override
  String get serverSignInBody =>
      'Ton entraînement sur ce téléphone est envoyé dès la connexion.';

  @override
  String get serverSignInLater => 'Pas maintenant';

  @override
  String get accountServerTitle => 'Où vivent tes données';

  @override
  String get serverPageIntro =>
      'Un seul endroit à la fois. Changer te déconnecte de l’ancien serveur ; ton entraînement reste sur ce téléphone.';

  @override
  String get accountSyncNotAllowed =>
      'Ce compte ne se synchronise pas avec ce serveur. Ton entraînement reste sur ce téléphone.';

  @override
  String accountNotAllowedOpen(String name) {
    return 'Ouvrir la page de compte de $name';
  }

  @override
  String get shareLinkProgram => 'Lien vers le programme';

  @override
  String get shareLinkRoutines => 'Lien vers des routines';

  @override
  String get shareMyLinks => 'Mes liens';

  @override
  String get sharePasteLink => 'Ouvrir un lien';

  @override
  String linkSheetTitle(String name) {
    return 'Lien vers « $name »';
  }

  @override
  String get linkMaking => 'Création du lien…';

  @override
  String get linkCopy => 'Copier';

  @override
  String get linkCopied => 'Lien copié';

  @override
  String get linkShare => 'Partager le lien';

  @override
  String get linkListed => 'Afficher dans la bibliothèque publique';

  @override
  String get linkListedOn =>
      'Tout le monde peut le trouver dans la bibliothèque.';

  @override
  String get linkListedOff =>
      'Seules les personnes qui ont le lien peuvent l’ouvrir.';

  @override
  String linkSnapshot(String date) {
    return 'Montre le plan tel qu’il était à cette date : $date';
  }

  @override
  String get linkRefresh => 'Actualiser';

  @override
  String get linkRefreshed => 'Le lien montre le plan tel qu’il est maintenant';

  @override
  String get linkRevoke => 'Révoquer le lien';

  @override
  String linkRevokeTitle(String name) {
    return 'Révoquer le lien vers « $name » ?';
  }

  @override
  String get linkRevokeBody =>
      'La page cesse de fonctionner pour tous ceux qui ont le lien. Les plans déjà ajoutés restent où ils sont.';

  @override
  String get linkRevoked => 'Lien révoqué';

  @override
  String get linkNeedsAccount =>
      'Les liens vivent sur un serveur. Connecte-toi à un compte pour en créer un, ou partage le plan en fichier.';

  @override
  String get linkNotAllowed =>
      'Ce compte ne peut pas publier sur ce serveur. Tu peux toujours partager le plan en fichier.';

  @override
  String get linkShareFile => 'Partager en fichier';

  @override
  String get linkFailed =>
      'Impossible de créer le lien. Vérifie ta connexion et réessaie.';

  @override
  String get linkNotOnServer =>
      'Ce plan n’est pas encore sur le serveur. Attends sa synchro et réessaie.';

  @override
  String get linkQrLabel => 'QR code du lien';

  @override
  String get myLinksIntro =>
      'Liens publics vers tes plans. Toute personne qui a un lien peut ouvrir sa page et ajouter le plan.';

  @override
  String get myLinksEmpty => 'Aucun lien';

  @override
  String get myLinksListed => 'Dans la bibliothèque';

  @override
  String get myLinksLinkOnly => 'Lien seulement';

  @override
  String get myLinksFailed => 'Impossible de charger tes liens.';

  @override
  String get pasteLinkTitle => 'Ouvrir un plan partagé';

  @override
  String get pasteLinkBody =>
      'Colle le lien qu’on t’a envoyé. Il marche pour un plan de n’importe quel serveur Sore Today.';

  @override
  String get pasteLinkHint => 'https://…/p/…';

  @override
  String get pasteLinkPaste => 'Coller';

  @override
  String get pasteLinkOpen => 'Ouvrir';

  @override
  String get pasteLinkInvalid => 'Ce n’est pas un lien vers un plan partagé.';

  @override
  String get sharedPlanTitle => 'Plan partagé';

  @override
  String sharedPlanBy(String author) {
    return 'Par $author';
  }

  @override
  String sharedPlanWeeks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count semaines',
      one: '$count semaine',
    );
    return '$_temp0';
  }

  @override
  String get sharedPlanAdd => 'Ajouter à mes plans';

  @override
  String get sharedPlanAddBody =>
      'Une copie est ajoutée à côté de tes plans. Une routine ou un programme déjà ajouté depuis ce lien est mis à jour.';

  @override
  String get sharedPlanManaged =>
      'Ton coach gère ton plan, c’est donc lui qui y ajoute des plans. Envoie-lui ce lien.';

  @override
  String get sharedPlanGone =>
      'Ce lien ne marche plus. Son propriétaire l’a retiré, ou l’adresse est mal saisie.';

  @override
  String get sharedPlanUnreachable =>
      'Impossible de charger le plan. Vérifie ta connexion et réessaie.';

  @override
  String get sharedPlanUnsupported =>
      'Ce plan demande une version plus récente de l’app.';

  @override
  String get sharedPlanRetry => 'Réessayer';

  @override
  String get sharedPlanReport => 'Signaler ce plan';

  @override
  String sharedPlanReportByHand(String address) {
    return 'Pas d’app e-mail ici. Écris à $address';
  }

  @override
  String get myLinksProgram => 'Programme';

  @override
  String get myLinksRoutines => 'Routines';

  @override
  String get linkWhoSees => 'Qui peut l’ouvrir';

  @override
  String dayNoteFrom(String coach) {
    return 'Note de $coach';
  }

  @override
  String get dayNoteFromCoach => 'Note de ton coach';

  @override
  String get dayNoteMarkRead => 'Marquer comme lue';

  @override
  String get dayNoteRead => 'Lue';

  @override
  String get coachModeTitle => 'Je suis coach';

  @override
  String get coachModeHint =>
      'Affiche ici tes clients, avec leurs plans, les notifications et les liens d’invitation';

  @override
  String coachModeOnWithClients(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Activé tant que tu coaches $count clients',
      one: 'Activé tant que tu coaches $count client',
    );
    return '$_temp0';
  }

  @override
  String get coachPageTitle => 'Ton coach';

  @override
  String get coachPageRow => 'Coach';

  @override
  String coachSince(String date) {
    return 'Ton coach depuis : $date';
  }

  @override
  String get coachTodayNote => 'Aujourd’hui';

  @override
  String get coachNoNoteToday => 'Pas de note pour aujourd’hui.';

  @override
  String get coachEnd => 'Arrêter le coaching';

  @override
  String coachEndTitle(String coach) {
    return 'Arrêter le coaching avec $coach ?';
  }

  @override
  String get coachEndBody =>
      'Ton coach perd l’accès à ton entraînement et en est informé. Ton plan et tes séances restent tels quels.';

  @override
  String get coachEnded => 'Coaching arrêté';

  @override
  String get coachEndFailed =>
      'Impossible d’arrêter le coaching. Vérifie la connexion et réessaie.';

  @override
  String get inviteTitle => 'Invitation au coaching';

  @override
  String inviteFrom(String coach) {
    return '$coach veut te coacher';
  }

  @override
  String get inviteBody =>
      'Ton coach planifie tes séances et voit ton entraînement et ton poids du corps. Le sommeil, la forme, les bilans et les mensurations restent privés, pour toi seulement.';

  @override
  String get inviteAccept => 'Accepter';

  @override
  String inviteAccepted(String coach) {
    return '$coach est maintenant ton coach';
  }

  @override
  String get inviteInvalid =>
      'Cette invitation n’est plus valable. Demande un nouveau lien à ton coach.';

  @override
  String get inviteNeedsAccount =>
      'Connecte-toi à ton compte dans Réglages pour accepter l’invitation.';

  @override
  String get inviteOwn => 'C’est ton propre lien d’invitation.';

  @override
  String programStartsOn(String date) {
    return 'Commence : $date';
  }

  @override
  String get programNotStarted => 'Programme pas encore commencé';

  @override
  String get startProgramNow => 'Commencer maintenant';

  @override
  String get startProgramNowHint => 'Le commencer plutôt aujourd’hui';

  @override
  String linkChooseButton(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Lien vers $count routines',
      one: 'Lien vers $count routine',
      zero: 'Choisis des routines',
    );
    return '$_temp0';
  }

  @override
  String myLinksCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count liens',
      one: '$count lien',
      zero: 'Liens',
    );
    return '$_temp0';
  }

  @override
  String get settingsAboutSource => 'Code source';

  @override
  String settingsAboutSourceHint(String address) {
    return 'AGPL-3.0 · $address';
  }

  @override
  String liveRecordNotice(String exercise, String weight) {
    return 'Nouveau record · $exercise · $weight';
  }

  @override
  String get liveRecordExercise => 'cet exercice';

  @override
  String get liveRecordMedal => 'Record personnel';

  @override
  String get exRepRecords => 'Records par reps';

  @override
  String get exRepRecordsHint =>
      'Le poids le plus lourd pour chaque nombre de reps. Une série compte pour ses reps et pour tous les nombres inférieurs.';

  @override
  String exRepRecordFrom(int reps) {
    return 'sur $reps reps';
  }

  @override
  String get histDoAgain => 'Refaire';

  @override
  String get workoutNoteAdd => 'Ajouter une note sur cette séance';

  @override
  String get workoutNoteTitle => 'Note de séance';

  @override
  String get workoutNoteHint =>
      'Comment ça s’est passé, quoi changer la prochaine fois';

  @override
  String get workoutNoteSave => 'Enregistrer la note';

  @override
  String get rtRoutineNote => 'Note de routine';

  @override
  String get rtRoutineNoteHint =>
      'S’affiche en haut de chaque séance de cette routine';

  @override
  String get coachClientsRow => 'Clients';

  @override
  String coachClientsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count clients',
      one: '$count client',
      zero: 'Aucun client',
    );
    return '$_temp0';
  }

  @override
  String get coachClientsTitle => 'Clients';

  @override
  String get coachClientsEmpty =>
      'Aucun client. Envoie un lien d’invitation depuis Coaching sur le web.';

  @override
  String get coachOffline =>
      'Connexion nécessaire. Affiche les dernières données chargées.';

  @override
  String get coachOfflineEmpty =>
      'Connexion nécessaire. Tes clients se chargent depuis le serveur de ton compte.';

  @override
  String get coachActivity => 'Activité';

  @override
  String get coachActivityEmpty => 'Rien sur les 14 derniers jours.';

  @override
  String coachFeedFinished(String client, String title) {
    return '$client a terminé : $title';
  }

  @override
  String coachFeedMissed(String client, String title) {
    return '$client a manqué : $title';
  }

  @override
  String get coachFeedMissedSession => 'une séance prévue';

  @override
  String coachRecords(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count records',
      one: '$count record',
    );
    return '$_temp0';
  }

  @override
  String coachLastWorkout(String title, String when) {
    return 'Dernière : $title, $when';
  }

  @override
  String get coachNoWorkoutYet => 'Aucune séance';

  @override
  String coachWeekDone(int done, int planned) {
    return '$done sur $planned cette semaine';
  }

  @override
  String coachWeekDoneUnplanned(int done) {
    String _temp0 = intl.Intl.pluralLogic(
      done,
      locale: localeName,
      other: '$done séances cette semaine',
      one: '$done séance cette semaine',
      zero: 'Rien de fait cette semaine',
    );
    return '$_temp0';
  }

  @override
  String coachProgramWeek(String name, int week, int weeks) {
    return '$name · semaine $week sur $weeks';
  }

  @override
  String coachProgramWeekOpen(String name, int week) {
    return '$name · semaine $week';
  }

  @override
  String get coachProgramPaused => 'En pause';

  @override
  String get coachProgramEndsSoon => 'Finit bientôt';

  @override
  String get coachNoProgram => 'Aucun programme en cours';

  @override
  String get clientThisWeek => 'Cette semaine';

  @override
  String get clientRecentWorkouts => 'Séances récentes';

  @override
  String get clientNoRecentWorkouts =>
      'Aucune séance terminée ces cinq dernières semaines.';

  @override
  String get clientWorkoutOpen => 'Pas terminée';

  @override
  String get clientDayMissed => 'Manqué';

  @override
  String get clientNoteUnread => 'Pas encore lue';

  @override
  String get clientAddDayNote => 'Ajouter une note';

  @override
  String get clientPrivateNotes => 'Notes privées';

  @override
  String get clientPrivateNotesHint => 'Visibles par toi seulement.';

  @override
  String get clientAddPrivateNote => 'Ajouter une note privée';

  @override
  String get clientNoPrivateNotes => 'Aucune note privée.';

  @override
  String dayNoteEditorTitle(String day) {
    return 'Note pour : $day';
  }

  @override
  String dayNoteEditorHint(String client) {
    return 'Que doit savoir $client pour ce jour ?';
  }

  @override
  String get dayNoteDelete => 'Supprimer la note';

  @override
  String get privateNoteEditorTitle => 'Note privée';

  @override
  String get privateNoteEditorHint => 'Note visible par toi seulement';

  @override
  String get privateNoteDelete => 'Supprimer la note';

  @override
  String get coachSaveFailed =>
      'Non enregistré. Vérifie la connexion et réessaie.';

  @override
  String get clientEnd => 'Arrêter le coaching';

  @override
  String clientEndTitle(String name) {
    return 'Arrêter de coacher $name ?';
  }

  @override
  String get clientEndBody =>
      'Son plan et son entraînement lui restent. Tu ne les vois plus et ne peux plus changer son plan, et cette personne en est informée.';

  @override
  String clientEnded(String name) {
    return 'Tu ne coaches plus $name';
  }

  @override
  String get clientWorkout => 'Séance';

  @override
  String get clientExercise => 'Exercice';

  @override
  String get clientExerciseSkipped => 'Passé';

  @override
  String clientExercises(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count exercices',
      one: '$count exercice',
      zero: 'Aucun exercice',
    );
    return '$_temp0';
  }

  @override
  String get clientNoExercises => 'Aucun exercice';

  @override
  String get clientNoSets => 'Aucune série validée';

  @override
  String clientSets(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count séries',
      one: '$count série',
      zero: 'Aucune série',
    );
    return '$_temp0';
  }

  @override
  String clientWorkSets(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count séries de travail',
      one: '$count série de travail',
    );
    return '$_temp0';
  }

  @override
  String clientSetRir(String rir) {
    return 'RIR $rir';
  }

  @override
  String get clientRecordHeaviest => 'Poids le plus lourd';

  @override
  String get clientRecordOneRepMax => 'Meilleur 1RM estimé';

  @override
  String get clientRecordReps => 'Max de reps';

  @override
  String get clientRecordVolume => 'Meilleur volume de séance';

  @override
  String get clientRecordTime => 'Plus long temps';

  @override
  String get clientRecordDistance => 'Plus longue distance';

  @override
  String get clientMonth => 'Mois';

  @override
  String get clientMonthBack => 'Mois précédent';

  @override
  String get clientMonthNext => 'Mois suivant';

  @override
  String get clientLegendDone => 'Fait';

  @override
  String get clientLegendNote => 'Note';

  @override
  String get clientPlanSession => 'Prévoir une séance';

  @override
  String get clientPlanTitle => 'Plan';

  @override
  String clientPlanOf(String name) {
    return 'Plan de $name';
  }

  @override
  String get clientPlanLoading => 'Programmes et routines';

  @override
  String clientPlanCounts(int programs, int routines) {
    String _temp0 = intl.Intl.pluralLogic(
      programs,
      locale: localeName,
      other: '$programs programmes',
      one: '$programs programme',
      zero: 'Aucun programme',
    );
    String _temp1 = intl.Intl.pluralLogic(
      routines,
      locale: localeName,
      other: '$routines routines',
      one: '$routines routine',
      zero: 'aucune routine',
    );
    return '$_temp0 · $_temp1';
  }

  @override
  String clientFollowing(String program) {
    return 'Suit « $program »';
  }

  @override
  String get clientFollowingNow => 'Suivi en ce moment';

  @override
  String get clientPrograms => 'Programmes';

  @override
  String get clientRoutines => 'Routines';

  @override
  String get clientNoPrograms => 'Aucun programme';

  @override
  String get clientNoRoutines => 'Aucune routine';

  @override
  String get clientFolderEmpty => 'Aucune routine dans ce dossier';

  @override
  String clientProgramShape(int weeks, int days) {
    String _temp0 = intl.Intl.pluralLogic(
      weeks,
      locale: localeName,
      other: '$weeks semaines',
      one: '$weeks semaine',
      zero: 'Semaines non définies',
    );
    String _temp1 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days jours',
      one: '$days jour',
    );
    return '$_temp0 · $_temp1';
  }

  @override
  String get clientPlanEditHint =>
      'Pour changer le contenu d’un programme ou d’une routine, modifie ta propre copie et donne-la à nouveau. La copie du client est mise à jour, pas doublée.';

  @override
  String get clientRemove => 'Retirer du plan';

  @override
  String clientRemoveTitle(String name) {
    return 'Retirer « $name » ?';
  }

  @override
  String get clientRemoveBody =>
      'Cela quitte le plan du client. Les séances déjà faites avec restent.';

  @override
  String clientRemoved(String name) {
    return 'Retiré : $name';
  }

  @override
  String get clientRunTitle => 'Programme';

  @override
  String clientRunCycle(int cycle) {
    return 'Cycle $cycle';
  }

  @override
  String clientRunStarted(String day) {
    return 'commencé : $day';
  }

  @override
  String clientRunStarts(String day) {
    return 'commence : $day';
  }

  @override
  String get clientRunPaused => 'en pause';

  @override
  String get clientRunPause => 'Pause';

  @override
  String get clientRunResume => 'Reprendre';

  @override
  String get clientRunStop => 'Arrêter';

  @override
  String get clientRunPausedDone => 'Programme en pause';

  @override
  String get clientRunResumed => 'Programme repris';

  @override
  String get clientRunStopped => 'Programme arrêté';

  @override
  String get clientRunStartTitle => 'Commencer un programme';

  @override
  String get clientRunSwitchTitle => 'Passer à un autre programme';

  @override
  String get clientRunProgram => 'Programme';

  @override
  String get clientRunStartsOn => 'Date de début';

  @override
  String get clientRunRestart => 'Depuis la semaine 1';

  @override
  String get clientRunStart => 'Commencer';

  @override
  String get clientRunSwitch => 'Changer';

  @override
  String get clientRunStartedDone => 'Programme commencé';

  @override
  String get coachAccept => 'Accepter';

  @override
  String get coachDecline => 'Refuser';

  @override
  String get coachAccepted => 'Demande acceptée';

  @override
  String get coachDeclined => 'Demande refusée';

  @override
  String get coachWithdraw => 'Retirer';

  @override
  String get coachWithdrawn => 'Demande retirée';

  @override
  String get coachRequestsIncoming => 'Demandes reçues';

  @override
  String get coachRequestsSent => 'Demandes envoyées';

  @override
  String coachRequestFrom(String coach) {
    return '$coach veut te coacher';
  }

  @override
  String coachRequestTo(String client) {
    return 'En attente de la réponse de $client';
  }

  @override
  String get coachRequestExists =>
      'Une demande ou un lien avec ce membre existe déjà';

  @override
  String get coachRequestGone => 'Cette demande a déjà reçu une réponse';

  @override
  String get coachCycle => 'Tu coaches déjà cette personne';

  @override
  String get coachMemberNotFound => 'Aucun membre n’a cet identifiant';

  @override
  String get coachMemberInvalid => 'Ce n’est pas un identifiant de membre';

  @override
  String get coachMemberSelf => 'C’est ton propre identifiant de membre';

  @override
  String get coachMemberHasCoach => 'Ce membre a déjà un coach';

  @override
  String get coachOfflineChange => 'Connexion nécessaire. Rien n’a changé.';

  @override
  String get coachGivePlan => 'Donner un plan';

  @override
  String get coachInvite => 'Inviter';

  @override
  String get coachInviteLink => 'Lien d’invitation';

  @override
  String get coachInviteLinkHint =>
      'Montre le QR code ou envoie le lien. Toute personne connectée qui l’ouvre devient ton client après confirmation.';

  @override
  String get coachInviteMake => 'Créer un lien d’invitation';

  @override
  String get coachInvitesOpen => 'Liens ouverts';

  @override
  String coachInviteDates(String made, String ends) {
    return 'Créé : $made · expire : $ends';
  }

  @override
  String get coachInviteRevoke => 'Révoquer';

  @override
  String get coachInviteRevoked => 'Lien révoqué';

  @override
  String get coachInviteMember => 'Par identifiant de membre';

  @override
  String get coachInviteMemberHint =>
      'Demande au pratiquant l’identifiant de membre dans son Profil. Il répond à la demande dans l’app ou sur le web.';

  @override
  String get coachInviteSend => 'Envoyer la demande';

  @override
  String get coachInviteSent => 'Demande envoyée';

  @override
  String get coachInviteSheetTitle => 'Ton lien d’invitation';

  @override
  String coachInviteSheetBody(String day) {
    return 'Fonctionne une fois, date limite : $day.';
  }

  @override
  String get coachInviteQr => 'QR code du lien d’invitation';

  @override
  String get coachNotifications => 'Notifications';

  @override
  String get coachNotificationsEmpty => 'Rien pour l’instant';

  @override
  String get coachReadAll => 'Tout marquer comme lu';

  @override
  String coachUnread(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count non lues',
      one: '$count non lue',
    );
    return '$_temp0';
  }

  @override
  String get coachSomeone => 'Quelqu’un';

  @override
  String coachNoteRequest(String who) {
    return '$who t’a envoyé une demande de coaching';
  }

  @override
  String coachNoteJoined(String who) {
    return '$who est maintenant ton client';
  }

  @override
  String coachNoteDeclined(String who) {
    return '$who a refusé ta demande de coaching';
  }

  @override
  String coachNoteCoachEnded(String who) {
    return '$who a mis fin au coaching';
  }

  @override
  String coachNoteLeft(String who) {
    return '$who a quitté le coaching';
  }

  @override
  String coachNoteFinished(String who, String title) {
    return '$who a terminé : $title';
  }

  @override
  String coachNoteFinishedRecords(String who, String title, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count records',
      one: '$count record',
    );
    return '$who a terminé : $title, avec $_temp0';
  }

  @override
  String get coachNoteAWorkout => 'une séance';

  @override
  String get coachNoteOther => 'Nouvelles du coaching';

  @override
  String coachPlannedOn(String day) {
    return 'Prévu : $day';
  }

  @override
  String get giveWhat => 'Quoi';

  @override
  String get giveTo => 'À';

  @override
  String get giveProgram => 'Programme';

  @override
  String get giveRoutines => 'Routines';

  @override
  String get giveFolder => 'Dossier';

  @override
  String get giveNoPrograms => 'Tu n’as pas encore de programme à toi';

  @override
  String get giveNoRoutines => 'Tu n’as pas encore de routine';

  @override
  String get giveNoFolders => 'Tu n’as pas encore de dossier';

  @override
  String get giveAgainHint =>
      'Chaque client reçoit sa propre copie. Donner la même chose à nouveau la met à jour.';

  @override
  String giveToClients(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Donner à $count clients',
      one: 'Donner à $count client',
      zero: 'Choisis des clients',
    );
    return '$_temp0';
  }

  @override
  String giveDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Donné à $count clients',
      one: 'Donné à $count client',
    );
    return '$_temp0';
  }

  @override
  String givePrograms(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count programmes',
      one: '$count programme',
    );
    return '$_temp0';
  }

  @override
  String giveRoutinesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count routines',
      one: '$count routine',
    );
    return '$_temp0';
  }

  @override
  String giveFolders(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dossiers',
      one: '$count dossier',
    );
    return '$_temp0';
  }

  @override
  String get giveClose => 'OK';

  @override
  String plannedSheetTitle(String day) {
    return 'Prévoir pour : $day';
  }

  @override
  String get plannedStrength => 'Muscu';

  @override
  String get plannedCardio => 'Cardio';

  @override
  String get plannedRoutine => 'Routine';

  @override
  String get plannedNoRoutines =>
      'Le client n’a aucune routine. Donne-lui-en une, ou nomme la séance ci-dessous.';

  @override
  String get plannedCardioType => 'Type';

  @override
  String get plannedTitle => 'Titre';

  @override
  String get plannedMinutes => 'Minutes';

  @override
  String get plannedRemove => 'Retirer la séance';

  @override
  String get plannedRemoveTitle => 'Retirer cette séance ?';

  @override
  String get plannedRemoveBody =>
      'Elle quitte la semaine du client. Les séances déjà faites avec restent.';

  @override
  String get plannedRemoved => 'Séance retirée';

  @override
  String get plannedSaved => 'Séance enregistrée';

  @override
  String skipLeftoverTitleOne(String unit, String day, int week) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'Cycle',
      'other': 'Semaine',
    });
    return '$_temp0 $week : reste $day';
  }

  @override
  String skipLeftoverTitleMany(String unit, int week, int count) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'Cycle',
      'other': 'Semaine',
    });
    return '$_temp0 $week : il reste $count jours';
  }

  @override
  String skipLeftoverBody(String unit, String days, int next) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'le cycle',
      'other': 'la semaine',
    });
    return 'Une nouvelle semaine a commencé. Fais maintenant $days, ou commence $_temp0 $next.';
  }

  @override
  String skipLeftoverBodyEnd(String days) {
    return 'Une nouvelle semaine a commencé. Fais maintenant $days, ou termine le programme ici.';
  }

  @override
  String skipLeftoverDo(String day) {
    return 'Faire $day';
  }

  @override
  String skipLeftoverStart(String unit, int week) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'le cycle',
      'other': 'la semaine',
    });
    return 'Commencer $_temp0 $week';
  }

  @override
  String get skipLeftoverFinish => 'Terminer le programme';

  @override
  String get skipLeftoverLater => 'Plus tard';

  @override
  String skipNoticeNext(String unit, String days, String day, int week) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'Cycle',
      'other': 'Semaine',
    });
    return 'Passé : $days. Suite : $_temp0 $week · $day';
  }

  @override
  String skipNoticeEnd(String days) {
    return 'Passé : $days. Le programme est terminé.';
  }

  @override
  String skipNoticeAutoNext(String unit, String days, String day, int week) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'Cycle',
      'other': 'Semaine',
    });
    return 'Nouvelle semaine. Passé : $days. Suite : $_temp0 $week · $day';
  }

  @override
  String skipNoticeAutoEnd(String days) {
    return 'Nouvelle semaine. Passé : $days. Le programme est terminé.';
  }

  @override
  String skipNoticeCarriedOn(String unit, String day, int week) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'Le cycle',
      'other': 'La semaine',
    });
    return '$_temp0 $week continue avec $day.';
  }

  @override
  String get skipButton => 'Passer';

  @override
  String skipSheetTitle(String day) {
    return 'Passer « $day » ?';
  }

  @override
  String get skipThisDay => 'Passer ce jour';

  @override
  String skipRestOfWeek(String unit, int week) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'du cycle',
      'other': 'de la semaine',
    });
    return 'Passer le reste $_temp0 $week';
  }

  @override
  String skipNextIs(String unit, String day, int week) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'Cycle',
      'other': 'Semaine',
    });
    return 'Suite : $_temp0 $week · $day';
  }

  @override
  String get skipEndsProgram => 'Cela termine le programme';

  @override
  String get skipDoAnyway => 'Le faire quand même';

  @override
  String get daySkipped => 'Passé';

  @override
  String skipAnywayNotice(String day) {
    return '« $day » redevient le prochain jour.';
  }

  @override
  String skipWeekSkipped(int count) {
    return 'Passés : $count';
  }

  @override
  String get settingsWeekLeftover => 'S’il reste des jours en fin de semaine';

  @override
  String get settingsWeekLeftoverAsk => 'Me demander';

  @override
  String get settingsWeekLeftoverAskHint =>
      'Aujourd’hui demande s’il faut faire les jours restants ou commencer la semaine suivante.';

  @override
  String get settingsWeekLeftoverCarryOn => 'Continuer';

  @override
  String get settingsWeekLeftoverCarryOnHint =>
      'Reprends là où tu en étais : les jours restants viennent d’abord, quel que soit le calendrier.';

  @override
  String get settingsWeekLeftoverNextWeek => 'Semaine suivante';

  @override
  String get settingsWeekLeftoverNextWeekHint =>
      'Commence la semaine suivante : les jours restants sont passés dès qu’une nouvelle semaine commence.';

  @override
  String coachProgramStarts(String name, String day) {
    return '$name · commence : $day';
  }

  @override
  String coachFeedSkipped(String name, int week, String day, String program) {
    return '$name a passé : Semaine $week · $day, « $program »';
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
    return '$done/$total blocs';
  }

  @override
  String cardioBlocksShort(int done, int total) {
    return '$done/$total blocs';
  }

  @override
  String cardioRoundsDone(int done, int total) {
    return '$done/$total tours';
  }

  @override
  String cardioTimeOf(String done, String total) {
    return '$done sur $total';
  }

  @override
  String get summaryIntervals => 'Intervalles';

  @override
  String get summaryBlocks => 'Blocs';

  @override
  String get summaryAvgHeart => 'FC moyenne';

  @override
  String get phaseNotRun => 'Pas fait';

  @override
  String phaseEditTitle(String phase, String planned) {
    return '$phase · prévu $planned';
  }

  @override
  String get phaseHeartField => 'bpm';

  @override
  String get phaseSave => 'Enregistrer';

  @override
  String cardioBlockOf(int block, int blocks) {
    return 'Bloc $block sur $blocks';
  }

  @override
  String get cardioEndSession => 'Terminer la séance';

  @override
  String get cardioSkipSession => 'Passer la séance';

  @override
  String cardioIntervalsDone(int done, int total) {
    return 'Intervalles · $done/$total tours';
  }

  @override
  String get phaseClear => 'Effacer';

  @override
  String get settingsLanguage => 'Langue';

  @override
  String get settingsLanguagePhone => 'Comme le téléphone';

  @override
  String get obLanguageTitle => 'Quelle langue veux-tu ?';

  @override
  String get obLanguageHint => 'Tu peux la changer plus tard dans Profil.';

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
    return '$first et $last';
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
  String get heartRateStrap => 'Ceinture';

  @override
  String get bandYellow => 'Jaune';

  @override
  String get bandOrange => 'Orange';

  @override
  String get bandRed => 'Rouge';

  @override
  String get bandPink => 'Rose';

  @override
  String get bandPurple => 'Violet';

  @override
  String get bandBlue => 'Bleu';

  @override
  String get bandGreen => 'Vert';

  @override
  String get bandBrown => 'Marron';

  @override
  String get bandBlack => 'Noir';

  @override
  String get bandGrey => 'Gris';

  @override
  String get bandOther => 'Élastique';

  @override
  String get eqDumbbell => 'Haltères';

  @override
  String get eqAdjustableDumbbells => 'Haltères réglables';

  @override
  String get eqDumbbellHandles => 'Manches d’haltères à charger';

  @override
  String get eqBarbell => 'Barre';

  @override
  String get eqEzBar => 'Barre EZ';

  @override
  String get eqTrapBar => 'Trap bar';

  @override
  String get eqSafetySquatBar => 'Safety squat bar';

  @override
  String get eqFixedBarbells => 'Barres à poids fixe';

  @override
  String get eqWeightPlates => 'Disques';

  @override
  String get eqKettlebell => 'Kettlebells';

  @override
  String get eqMedicineBall => 'Medicine ball';

  @override
  String get eqSlamBall => 'Slam ball';

  @override
  String get eqSandbag => 'Sandbag';

  @override
  String get eqWeightVest => 'Gilet lesté';

  @override
  String get eqDipBelt => 'Ceinture de lest';

  @override
  String get eqAnkleWeights => 'Lests de cheville';

  @override
  String get eqFlatBench => 'Banc plat';

  @override
  String get eqAdjustableBench => 'Banc réglable';

  @override
  String get eqInclineBench => 'Banc incliné';

  @override
  String get eqDeclineBench => 'Banc décliné';

  @override
  String get eqBenchPressStation => 'Banc de développé couché';

  @override
  String get eqPreacherBench => 'Pupitre à biceps';

  @override
  String get eqSquatRack => 'Rack à squat';

  @override
  String get eqPowerRack => 'Power rack';

  @override
  String get eqSmithMachine => 'Smith machine';

  @override
  String get eqPullUpBar => 'Barre de traction';

  @override
  String get eqDipStation => 'Station à dips';

  @override
  String get eqCaptainsChair => 'Chaise romaine';

  @override
  String get eqRomanChair => 'Banc à lombaires';

  @override
  String get eqGluteHamDeveloper => 'Glute-ham developer (GHD)';

  @override
  String get eqLandmine => 'Landmine';

  @override
  String get eqPlyoBox => 'Plyo box';

  @override
  String get eqStepPlatform => 'Step';

  @override
  String get eqDualCable => 'Double poulie réglable';

  @override
  String get eqCableCrossover => 'Poulie vis-à-vis';

  @override
  String get eqSingleCable => 'Poulie simple';

  @override
  String get eqLatPulldown => 'Tirage vertical';

  @override
  String get eqSeatedCableRow => 'Tirage horizontal';

  @override
  String get eqRopeAttachment => 'Corde (poulie)';

  @override
  String get eqStraightBarAttachment => 'Barre droite (poulie)';

  @override
  String get eqVBarAttachment => 'Barre en V (poulie)';

  @override
  String get eqLatBarAttachment => 'Barre de tirage';

  @override
  String get eqDHandles => 'Poignées simples';

  @override
  String get eqAnkleStrap => 'Sangle de cheville';

  @override
  String get eqLegPress => 'Presse à cuisses';

  @override
  String get eqHackSquat => 'Hack squat';

  @override
  String get eqPendulumSquat => 'Pendulum squat';

  @override
  String get eqBeltSquat => 'Belt squat';

  @override
  String get eqLegExtension => 'Leg extension';

  @override
  String get eqSeatedLegCurl => 'Leg curl assis';

  @override
  String get eqLyingLegCurl => 'Leg curl allongé';

  @override
  String get eqStandingLegCurl => 'Leg curl debout';

  @override
  String get eqHipAbductor => 'Machine à abducteurs';

  @override
  String get eqHipAdductor => 'Machine à adducteurs';

  @override
  String get eqHipThrustMachine => 'Machine à hip thrust';

  @override
  String get eqGluteKickback => 'Machine à kickback fessiers';

  @override
  String get eqStandingCalfRaise => 'Mollets debout';

  @override
  String get eqSeatedCalfRaise => 'Mollets assis';

  @override
  String get eqChestPress => 'Presse pectorale';

  @override
  String get eqInclineChestPress => 'Presse pectorale inclinée';

  @override
  String get eqPecDeck => 'Pec deck / oiseau';

  @override
  String get eqShoulderPress => 'Presse à épaules';

  @override
  String get eqLateralRaiseMachine => 'Machine à élévations latérales';

  @override
  String get eqRowMachine => 'Rowing machine, buste appuyé';

  @override
  String get eqTBarRow => 'Rowing T-bar';

  @override
  String get eqPulldownMachine => 'Tirage vertical à disques';

  @override
  String get eqPulloverMachine => 'Machine à pullover';

  @override
  String get eqAssistedPullUp => 'Tractions / dips assistés';

  @override
  String get eqBicepCurlMachine => 'Machine à curl biceps';

  @override
  String get eqTricepsMachine => 'Machine à triceps / dips';

  @override
  String get eqBackExtension => 'Machine à lombaires';

  @override
  String get eqReverseHyper => 'Reverse hyper';

  @override
  String get eqAbCrunchMachine => 'Machine à crunch';

  @override
  String get eqRotaryTorso => 'Machine à rotation du buste';

  @override
  String get eqResistanceBands => 'Élastiques';

  @override
  String get eqLoopBands => 'Mini-bands';

  @override
  String get eqPullUpBands => 'Élastiques d’assistance traction';

  @override
  String get eqSuspensionTrainer => 'Sangles de suspension';

  @override
  String get eqRings => 'Anneaux';

  @override
  String get eqTreadmill => 'Tapis de course';

  @override
  String get eqRowingMachine => 'Rameur';

  @override
  String get eqStationaryBike => 'Vélo d’appartement';

  @override
  String get eqRecumbentBike => 'Vélo semi-allongé';

  @override
  String get eqSpinBike => 'Vélo de spinning';

  @override
  String get eqAirBike => 'Air bike';

  @override
  String get eqElliptical => 'Elliptique';

  @override
  String get eqStairClimber => 'Escalier';

  @override
  String get eqSkiErg => 'Ski erg';

  @override
  String get eqArmErgometer => 'Ergomètre à bras';

  @override
  String get eqJumpRope => 'Corde à sauter';

  @override
  String get eqPool => 'Piscine';

  @override
  String get eqAbWheel => 'Roue abdominale';

  @override
  String get eqStabilityBall => 'Swiss ball';

  @override
  String get eqBosu => 'BOSU';

  @override
  String get eqFoamRoller => 'Rouleau de massage';

  @override
  String get eqExerciseMat => 'Tapis de sol';

  @override
  String get eqSled => 'Traîneau à pousser';

  @override
  String get eqBattleRopes => 'Battle ropes';

  @override
  String get eqClimbingRope => 'Corde à grimper';

  @override
  String get eqStretchingStrap => 'Sangle d’étirement';

  @override
  String get eqParallettes => 'Parallettes';

  @override
  String get eqHandGripper => 'Hand grip';

  @override
  String get eqWristRoller => 'Rouleau à poignets';

  @override
  String get eqTire => 'Pneu';

  @override
  String get eqSledgehammer => 'Masse';

  @override
  String get permCamera =>
      'Prendre des photos de progression et des photos de tes propres exercices. Elles restent sur cet iPhone et ne sont jamais envoyées.';

  @override
  String get permPhotos =>
      'Choisir des photos de progression et des photos de tes propres exercices. Elles restent sur cet iPhone et ne sont jamais envoyées.';

  @override
  String get permHealthRead =>
      'Lire ton poids du corps, ta masse grasse et ta masse maigre pour montrer leur tendance (gardés sur cet iPhone), importer des séances d’autres apps avec leur fréquence cardiaque, et lire ton sommeil, ta fréquence cardiaque, sa variabilité, ta fréquence respiratoire, ton oxygène sanguin, ta température au poignet, tes pas, ton énergie active et ta VO2 max pour évaluer ton sommeil et ton niveau de récupération. Si tu te connectes à un compte, les séances importées y sont synchronisées ; les données de sommeil, cardiaques et d’activité seulement si tu l’actives.';

  @override
  String get permHealthWrite =>
      'Enregistrer dans Apple Health tes séances terminées, avec le parcours d’une sortie suivie au GPS, ton poids du corps et ta masse grasse.';

  @override
  String get permLocation =>
      'Mesurer la distance et tracer le parcours d’une course, d’une marche, d’une sortie à vélo ou d’une randonnée que tu choisis de suivre au GPS. Ta position n’est lue que pendant l’enregistrement de cette séance. Le parcours n’est pas envoyé à notre serveur ; il peut être enregistré dans Apple Health.';

  @override
  String get permLocationAlways =>
      'Sore Today ne demande jamais ta position en permanence. L’app ne la lit que pendant l’enregistrement d’une sortie que tu as choisi de suivre au GPS, y compris avec l’écran verrouillé.';

  @override
  String get permBluetooth =>
      'Lire la fréquence cardiaque de ta ceinture ou de ton brassard pendant les séances.';

  @override
  String get permWatchHealthRead =>
      'Afficher ta fréquence cardiaque pendant une séance.';

  @override
  String get permWatchHealthWrite =>
      'Enregistrer tes séances avec fréquence cardiaque, calories, distance et parcours dans Apple Health.';

  @override
  String get permWatchLocation =>
      'Enregistrer le parcours, la distance et l’allure de tes courses, sorties à vélo, randonnées et nages en extérieur.';

  @override
  String get healthPrivacyTitle =>
      'Comment Sore Today utilise les données de santé';

  @override
  String get healthPrivacyReads =>
      'L’app lit le sommeil, la fréquence cardiaque, la fréquence cardiaque au repos, la variabilité de la fréquence cardiaque, la respiration, l’oxygène sanguin, la température cutanée, les pas, l’énergie active, la VO2 max, le poids du corps, la masse grasse, la masse maigre et les séances d’autres apps, pour montrer ta forme, ta récupération, ton corps et ton entraînement.';

  @override
  String get healthPrivacyWrites =>
      'Elle écrit les séances que tu termines, avec leur distance et leur parcours, ainsi que le poids du corps et la masse grasse que tu notes.';

  @override
  String get healthPrivacyAccount =>
      'Sans compte, tout reste sur ce téléphone. Avec un compte, les séances d’autres apps sont synchronisées avec ton entraînement, et les données de sommeil, cardiaques et d’activité seulement si tu actives Synchroniser les données de santé. Le poids du corps, la masse grasse et la masse maigre lus depuis Health Connect ne quittent jamais ce téléphone.';

  @override
  String get healthPrivacyNever =>
      'Ces données ne sont jamais vendues ni utilisées pour la publicité.';

  @override
  String get healthPrivacyOpen => 'Lire la politique de confidentialité';

  @override
  String get healthPrivacyClose => 'Fermer';

  @override
  String get waWarmupsDone => 'Échauffement fait';

  @override
  String get waSkipSet => 'Passer la série';

  @override
  String get waAddSet => 'Ajouter une série';

  @override
  String get waChangeExercise => 'Changer d’exercice';

  @override
  String get waSkipExercise => 'Passer l’exercice';

  @override
  String get waCompleteExercise => 'Terminer l’exercice';

  @override
  String get waEffort => 'Effort';

  @override
  String get waEndWorkout => 'Terminer la séance';

  @override
  String get waNotes => 'Notes';

  @override
  String get waMoreOnIphone => 'Plus sur l’iPhone';

  @override
  String get waChange => 'Changer';

  @override
  String get waRepsInReserve => 'Reps en réserve';

  @override
  String get waDone => 'OK';

  @override
  String get waSaved => 'Enregistré';

  @override
  String waSavedKm(String km) {
    return 'Enregistré · $km km';
  }

  @override
  String waStartingNow(String name) {
    return '$name commence';
  }

  @override
  String waNextIn(String phase) {
    return '$phase dans';
  }

  @override
  String get waAboveRange => 'Trop haut · ralentis';

  @override
  String get waBelowRange => 'Trop bas · accélère';

  @override
  String waAboveZone(String zone) {
    return 'Au-dessus zone $zone · ralentis';
  }

  @override
  String waBelowZone(String zone) {
    return 'Sous zone $zone · accélère';
  }

  @override
  String get waGoalReached => 'Objectif atteint · continue ou termine';

  @override
  String get waPausedOnIphone => 'En pause sur l’iPhone';

  @override
  String get waResumed => 'Reprise';

  @override
  String get waPaused => 'En pause';

  @override
  String waOf(String index, String count) {
    return '$index sur $count';
  }

  @override
  String get waStillGoing => 'Toujours en séance ?';

  @override
  String get waNothingLogged => 'Rien de noté depuis un moment.';

  @override
  String get waIphoneUnreachable => 'iPhone injoignable.';

  @override
  String get waKeepGoing => 'Continuer';

  @override
  String get waStopOnWatch => 'Arrêter sur la montre';

  @override
  String get waStopSavesNothing => 'Arrêter sur la montre : rien dans Santé.';

  @override
  String get waNotConnected => 'iPhone non connecté';

  @override
  String get waNotConnectedKept =>
      'iPhone non connecté. Les séries restent sur la montre.';

  @override
  String waZone(String zone) {
    return 'Zone $zone';
  }

  @override
  String waZoneShort(String zone) {
    return 'Z$zone';
  }

  @override
  String get waInRange => 'Dans la plage';

  @override
  String get waBelow => 'Trop bas · accélère';

  @override
  String get waAbove => 'Trop haut · ralentis';

  @override
  String get waSuggestedSame => 'Suggéré · comme avant';

  @override
  String get waSuggestedOnly => 'Suggéré · rien avant';

  @override
  String get waSuggested => 'Suggéré';

  @override
  String get waLastTime => 'Dernière fois';

  @override
  String get waEnteredOnPhone => 'Saisi sur iPhone';

  @override
  String get waEnteredOther => 'Autre';

  @override
  String get waEnteredShowOthers =>
      'Saisi sur iPhone. Voir le suggéré et la dernière fois';

  @override
  String get waUsePhone => 'Valeur de l’iPhone';

  @override
  String get waExercises => 'Exercices';

  @override
  String waLast(String values) {
    return 'Avant $values';
  }

  @override
  String get waElapsed => 'Écoulé';

  @override
  String get waVolume => 'Volume';

  @override
  String get waSets => 'Séries';

  @override
  String get waHeartRate => 'FC';

  @override
  String waHeartRateFrom(String source) {
    return 'FC · $source';
  }

  @override
  String get waBackToSet => 'Retour à la série';

  @override
  String get waReps => 'Reps';

  @override
  String get waWeight => 'Poids';

  @override
  String get waLoad => 'Charge';

  @override
  String get waStopAlert => 'Couronne ou touche pour arrêter';

  @override
  String get waTimeInZone => 'Temps en zone';

  @override
  String get waNextSegment => 'Segment suivant';

  @override
  String get waLeft => 'Restant';

  @override
  String get waDistance => 'Distance';

  @override
  String get waPace => 'Allure';

  @override
  String get waAvgHeartRate => 'FC moyenne';

  @override
  String get waTarget => 'Cible';

  @override
  String get waPlan => 'Plan';

  @override
  String get waResume => 'Reprendre';

  @override
  String get waPause => 'Pause';

  @override
  String get waLockWater => 'Verrou eau';

  @override
  String get waZoneAlerts => 'Alertes de zone';

  @override
  String get waEnd => 'Terminer';

  @override
  String get waSkip => 'Passer';

  @override
  String waNextIs(String name) {
    return 'Ensuite : $name';
  }

  @override
  String get waNothingNext => 'Rien ensuite · dernière série faite';

  @override
  String get waStartingOnIphone => 'Démarrage sur l’iPhone…';

  @override
  String get waWorkout => 'Séance';

  @override
  String get waOpenOnIphone => 'Ouvrir sur l’iPhone';

  @override
  String get waFollow => 'Suivre sur la montre';

  @override
  String get waStart => 'Commencer';

  @override
  String get waIphoneAway => 'iPhone absent · synchro plus tard';

  @override
  String get waNeedsIphone => 'iPhone nécessaire';

  @override
  String get waNoProgramDay => 'Aucun jour de programme à commencer.';

  @override
  String get waStartOnIphone =>
      'Commence une séance sur ton iPhone et elle s’ouvre ici.';

  @override
  String get waOpenApp => 'Ouvre Sore Today sur ton iPhone.';

  @override
  String get waComesFromIphone => 'La séance vient de l’iPhone.';

  @override
  String get waNext => 'Suivant';

  @override
  String waSetCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count séries',
      one: '$count série',
    );
    return '$_temp0';
  }

  @override
  String waExerciseCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count exercices',
      one: '$count exercice',
    );
    return '$_temp0';
  }

  @override
  String waSegmentCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count segments',
      one: '$count segment',
    );
    return '$_temp0';
  }

  @override
  String get waTime => 'Temps';

  @override
  String get waFinishWorkout => 'Terminer la séance';

  @override
  String get waDiscard => 'Abandonner';

  @override
  String get waFinishOffline =>
      'iPhone non connecté : Terminer enregistre ici dans Santé ; l’iPhone la reçoit à l’ouverture de son app.';

  @override
  String get waDiscardQuestion => 'Abandonner cette séance ?';

  @override
  String get waDiscardWorkout => 'Abandonner la séance';

  @override
  String get waKeepIt => 'La garder';

  @override
  String get waDiscardNote =>
      'Rien n’est enregistré dans Santé ni sur l’iPhone.';

  @override
  String get waWhere => 'Où';

  @override
  String get waPool => 'Piscine';

  @override
  String get waOpenWater => 'Eau libre';

  @override
  String get waOutdoor => 'Extérieur';

  @override
  String get waIndoor => 'Intérieur';

  @override
  String get waHowDidItFeel => 'Comment c’était ?';

  @override
  String get waCardioDone => 'Cardio fait';

  @override
  String get waCardio => 'Cardio';

  @override
  String waMinutesShort(String count) {
    return '${count}m';
  }

  @override
  String get waPhaseWarmup => 'Échauffement';

  @override
  String get waPhaseWork => 'Travail';

  @override
  String get waPhaseRest => 'Repos';

  @override
  String get waPhaseCooldown => 'Retour au calme';

  @override
  String get waPhaseSteady => 'Continu';

  @override
  String waWeek(String week) {
    return 'Semaine $week';
  }

  @override
  String waSetNumber(String index, String count) {
    return 'Série $index/$count';
  }

  @override
  String waWarmupNumber(String index, String count) {
    return 'Échauff. $index/$count';
  }

  @override
  String waWarmupNumberShort(String index, String count) {
    return 'É$index/$count';
  }

  @override
  String get waBodyweight => 'PDC';

  @override
  String get waTypeSet => 'Série';

  @override
  String get waTypeWarmup => 'Échauffement';

  @override
  String get waTypeDrop => 'Drop set';

  @override
  String get waTypePartial => 'Partielles';

  @override
  String get waTypeHold => 'Maintien';

  @override
  String get waTypeMyoRep => 'Myo-rep';

  @override
  String get waTypeExtra => 'Série en plus';

  @override
  String waSetOf(String kind, String index, String count) {
    return '$kind $index sur $count';
  }

  @override
  String waBpm(String bpm) {
    return '$bpm bpm';
  }

  @override
  String waBpmUpTo(String bpm) {
    return 'Jusqu’à $bpm bpm';
  }

  @override
  String waBpmFrom(String bpm) {
    return '$bpm bpm et plus';
  }

  @override
  String get waTalkFull => 'Tu peux parler en phrases entières';

  @override
  String get waTalkShort => 'Tu peux parler en phrases courtes';

  @override
  String get waTalkFew => 'Quelques mots à la fois';

  @override
  String get waTalkNone => 'Trop dur pour parler';

  @override
  String waRound(String round, String rounds) {
    return 'Tour $round sur $rounds';
  }

  @override
  String get waToday => 'Aujourd’hui';

  @override
  String waTodayIs(String name) {
    return 'Aujourd’hui : $name';
  }

  @override
  String get waNothingPlanned => 'Aucune séance prévue';

  @override
  String get waWidgetAbout =>
      'La séance du jour, ou la série et le repos de celle en cours.';

  @override
  String waRestOver(String detail) {
    return 'Repos fini · $detail';
  }

  @override
  String get waNotUpdating => 'Pas à jour · Ouvre l’app';

  @override
  String get waSwapOriginal => 'L’exercice du plan';

  @override
  String get waSwapPlanned => 'Dans le plan';

  @override
  String get waSwapElsewhere => 'Autre équipement';

  @override
  String get waSwapSameMuscle => 'Même muscle';
}
