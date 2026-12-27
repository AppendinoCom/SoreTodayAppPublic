// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get appName => 'Sore Today';

  @override
  String get ppSearchHint => 'Buscar por nombre';

  @override
  String ppCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count planes',
      one: '1 plan',
    );
    return '$_temp0';
  }

  @override
  String ppShowResults(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Ver $count planes',
      one: 'Ver 1 plan',
      zero: 'Ningún plan encaja',
    );
    return '$_temp0';
  }

  @override
  String get ppType => 'Tipo';

  @override
  String get ppTypePrograms => 'Programas';

  @override
  String get ppTypeOneMuscle => 'Un grupo muscular';

  @override
  String get ppTypeRoutines => 'Rutinas';

  @override
  String get ppDays => 'Días por semana';

  @override
  String ppDaysOf(String days) {
    return '$days días por semana';
  }

  @override
  String ppOr(String first, String last) {
    return '$first o $last';
  }

  @override
  String get ppFor => 'Para quién es';

  @override
  String get ppForAnyone => 'Cualquiera';

  @override
  String get ppForWomen => 'Mujeres';

  @override
  String get ppForMen => 'Hombres';

  @override
  String get ppMadeForWomen => 'Para mujeres';

  @override
  String get ppMadeForMen => 'Para hombres';

  @override
  String get ppAllLevels => 'Todos los niveles';

  @override
  String ppLevelRange(String from, String to) {
    return '$from a $to';
  }

  @override
  String get ppNothingTitle => 'Ningún plan cumple todo esto';

  @override
  String ppNothingLeaveOut(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Quita uno de estos:',
      one: 'Quita esto:',
    );
    return '$_temp0';
  }

  @override
  String get ppNothingMore => 'Prueba con otro nombre o menos filtros.';

  @override
  String get ppInRoutines => 'En tus rutinas';

  @override
  String get ppFolderOwned =>
      'Ya tienes rutinas de esta carpeta. Si la añades otra vez, se crea una copia y las tuyas quedan como están.';

  @override
  String get ppPlanOwned =>
      'Ya lo tienes. Si lo añades otra vez, se crea una copia y el tuyo queda como está.';

  @override
  String ppAddFolder(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Añadir carpeta con $count rutinas',
      one: 'Añadir carpeta con 1 rutina',
    );
    return '$_temp0';
  }

  @override
  String get ppFolderLoadFailed => 'No se pudo leer esta carpeta.';

  @override
  String get ppAddCopy => 'Añadir otra copia';

  @override
  String ppAddRoutine(String name) {
    return 'Añadir $name';
  }

  @override
  String bpDaysPerWeek(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count días por semana',
      one: '1 día por semana',
    );
    return '$_temp0';
  }

  @override
  String bpDaysPerWeekRange(int fewest, int most) {
    return '$fewest–$most días por semana';
  }

  @override
  String get bpOwned => 'En tus programas';

  @override
  String get bpOwnedNote =>
      'Ya tienes este programa. Tu copia conserva tus semanas, ciclos y entrenos.';

  @override
  String get bpStart => 'Empezar programa';

  @override
  String get bpOpen => 'Abrir mi programa';

  @override
  String bpWeekOf(String unit, int week, String label) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'Ciclo',
      'other': 'Semana',
    });
    return '$_temp0 $week · $label';
  }

  @override
  String get bpLoadFailed => 'No se pudo leer este programa.';

  @override
  String get weekPlanTitle => 'Plan semanal';

  @override
  String get weekThisWeek => 'Esta semana';

  @override
  String get weekEdit => 'Editar plan';

  @override
  String get weekRestDay => 'Día de descanso';

  @override
  String get weekToday => 'Hoy';

  @override
  String get weekStart => 'Empezar';

  @override
  String weekStartRoutine(String routine) {
    return 'Empezar $routine';
  }

  @override
  String get weekDone => 'Hecho';

  @override
  String get weekDoneToday => 'Hecho hoy';

  @override
  String weekMovedFrom(String day) {
    return 'Movido desde: $day';
  }

  @override
  String weekMovedTo(String day) {
    return 'Movido a: $day';
  }

  @override
  String get weekMove => 'Mover a otro día';

  @override
  String weekMoveTitle(String routine) {
    return 'Mover $routine a';
  }

  @override
  String get weekMoveHere => 'Mover un entreno aquí';

  @override
  String get weekMoveHereTitle => '¿Qué entreno?';

  @override
  String get weekMoveHint => 'Solo cambia esta semana';

  @override
  String get weekUndoMoves => 'Deshacer los cambios de esta semana';

  @override
  String get weekPlanYourWeek => 'Planifica tu semana';

  @override
  String get weekPlanYourWeekHint =>
      'Asigna una rutina a cada día de entrenamiento y Hoy sabrá qué toca.';

  @override
  String get weekEditorHint =>
      'Elige una rutina para cada día que entrenas; los demás son días de descanso. Mover un entreno en Hoy cambia solo esa semana.';

  @override
  String get weekProgramNote =>
      'Ahora sigues un programa, así que Hoy muestra sus días. El plan semanal se usa cuando no hay programa en marcha o el tuyo está en pausa.';

  @override
  String weekTrainingDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count días de entrenamiento por semana',
      one: '1 día de entrenamiento por semana',
      zero: 'Aún no hay días de entrenamiento',
    );
    return '$_temp0';
  }

  @override
  String get weekRoutines => 'Tus rutinas';

  @override
  String get weekNoRoutines =>
      'Crea antes una rutina; el plan semanal se arma con tus rutinas.';

  @override
  String get bodyTitle => 'Peso corporal';

  @override
  String get bodyLatest => 'Último';

  @override
  String get bodyLog => 'Registrar peso';

  @override
  String get bodyLogFirst => 'Registra tu peso corporal';

  @override
  String get bodyLogFirstHint => 'Síguelo en el tiempo y hacia un objetivo';

  @override
  String get bodyNewTitle => 'Nuevo pesaje';

  @override
  String get bodyEditTitle => 'Editar pesaje';

  @override
  String bodyWeightField(String unit) {
    return 'Peso ($unit)';
  }

  @override
  String get bodyDate => 'Fecha';

  @override
  String get bodyInvalid => 'Introduce un peso';

  @override
  String get bodyReplaces => 'Sustituye el pesaje de ese día.';

  @override
  String get bodySave => 'Guardar';

  @override
  String get bodyDelete => 'Eliminar pesaje';

  @override
  String get bodyDeleted => 'Pesaje eliminado';

  @override
  String get bodyHistory => 'Pesajes';

  @override
  String get bodyEmpty => 'Aún no hay pesajes.';

  @override
  String get bodyChartNeedsTwo =>
      'El gráfico aparece a partir del segundo pesaje.';

  @override
  String get bodyToday => 'Hoy';

  @override
  String get bodyYesterday => 'Ayer';

  @override
  String get bodyGoalTitle => 'Peso objetivo';

  @override
  String get bodyGoalHint =>
      'Los cambios hacia el objetivo se ven en verde; los que se alejan, en ámbar.';

  @override
  String get bodyGoalNone => 'Sin objetivo';

  @override
  String bodyGoalIs(String weight) {
    return 'Objetivo: $weight';
  }

  @override
  String bodyGoalLeft(String amount) {
    return 'faltan $amount';
  }

  @override
  String get bodyGoalReached => 'alcanzado';

  @override
  String get bodyGoalClear => 'Quitar objetivo';

  @override
  String get bodyAreaTitle => 'Cuerpo';

  @override
  String get bodyTabWeight => 'Peso';

  @override
  String get bodyTabMeasurements => 'Medidas';

  @override
  String get bodyTabPhotos => 'Fotos';

  @override
  String get measureBodyFat => 'Grasa corporal';

  @override
  String get measureNeck => 'Cuello';

  @override
  String get measureShoulders => 'Hombros';

  @override
  String get measureChest => 'Pecho';

  @override
  String get measureWaist => 'Cintura';

  @override
  String get measureHips => 'Cadera';

  @override
  String get measureBicepsLeft => 'Bíceps izquierdo';

  @override
  String get measureBicepsRight => 'Bíceps derecho';

  @override
  String get measureForearmLeft => 'Antebrazo izquierdo';

  @override
  String get measureForearmRight => 'Antebrazo derecho';

  @override
  String get measureThighLeft => 'Muslo izquierdo';

  @override
  String get measureThighRight => 'Muslo derecho';

  @override
  String get measureCalfLeft => 'Pantorrilla izquierda';

  @override
  String get measureCalfRight => 'Pantorrilla derecha';

  @override
  String get measureLog => 'Registrar medidas';

  @override
  String get measureNewTitle => 'Nuevas medidas';

  @override
  String get measureNewHint =>
      'Rellena lo que hayas medido; deja el resto en blanco.';

  @override
  String get measureEditTitle => 'Editar medida';

  @override
  String get measureEmpty =>
      'Aún no hay medidas. Mídete de vez en cuando para ver cómo cambia tu cuerpo.';

  @override
  String get measureNever => 'Sin medir';

  @override
  String get measureInvalid => 'Introduce un valor razonable';

  @override
  String get measureReplaces => 'Sustituye lo que registraste ese día.';

  @override
  String get measureDelete => 'Eliminar medida';

  @override
  String get measureDeleted => 'Medida eliminada';

  @override
  String get measureHistory => 'Historial';

  @override
  String get measureChartNeedsTwo =>
      'El gráfico aparece a partir de la segunda medida.';

  @override
  String get photoAdd => 'Añadir foto';

  @override
  String get photoTake => 'Hacer una foto';

  @override
  String get photoPick => 'Elegir de la fototeca';

  @override
  String get photoPrivacy =>
      'Las fotos de progreso se quedan en este teléfono. Nunca se suben, se sincronizan ni se incluyen en las copias de seguridad y exportaciones de esta app.';

  @override
  String get photoEmpty =>
      'Aún no hay fotos de progreso. Haz una con la misma luz y pose cada pocas semanas.';

  @override
  String get photoPoseFront => 'De frente';

  @override
  String get photoPoseSide => 'De lado';

  @override
  String get photoPoseBack => 'De espaldas';

  @override
  String get photoPoseNone => 'Sin pose';

  @override
  String get photoPose => 'Pose';

  @override
  String get photoNewTitle => 'Nueva foto de progreso';

  @override
  String get photoEditTitle => 'Foto';

  @override
  String get photoCompare => 'Comparar';

  @override
  String get photoCompareNeedsTwo =>
      'Añade fotos de dos días distintos para compararlas.';

  @override
  String get photoDelete => 'Eliminar foto';

  @override
  String get photoDeleteConfirm =>
      '¿Eliminar esta foto de tu teléfono? No se puede deshacer.';

  @override
  String get photoCancel => 'Cancelar';

  @override
  String get photoDeleted => 'Foto eliminada';

  @override
  String get photoFailed =>
      'No se pudo añadir la foto. Permite el acceso a la cámara o a las fotos en los ajustes del teléfono.';

  @override
  String get healthAppleHealth => 'Apple Health';

  @override
  String get healthConnect => 'Health Connect';

  @override
  String healthSync(String store) {
    return 'Sincronizar con $store';
  }

  @override
  String get healthUnavailable => 'No disponible en este dispositivo.';

  @override
  String get healthNeedsInstall =>
      'Instala o actualiza Health Connect para usarlo.';

  @override
  String healthDenied(String store) {
    return 'No se concedió el acceso. Puedes permitirlo en $store.';
  }

  @override
  String get wellnessAllow => 'Permitir datos de sueño y corazón';

  @override
  String get wellnessAllowHint =>
      'Sueño, VFC, frecuencia cardíaca, respiración, SpO₂, temperatura. Solo lectura.';

  @override
  String get wellnessDelete => 'Eliminar datos de bienestar';

  @override
  String wellnessDeleteHint(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count días guardados',
      one: '$count día guardado',
      zero: 'Nada guardado',
    );
    return '$_temp0';
  }

  @override
  String get wellnessDeleteTitle => '¿Eliminar los datos de bienestar?';

  @override
  String wellnessDeleteBody(String store) {
    return 'Se eliminan todas las noches y los check-ins guardados en este teléfono y, si sincronizas, también en tu cuenta. Tus entrenos y tu peso corporal se conservan. $store conserva sus propios datos.';
  }

  @override
  String hbUse(String store) {
    return 'Usar $store';
  }

  @override
  String hbUseSub(String store) {
    return 'Lee tu peso de $store o regístralo aquí';
  }

  @override
  String hbOffer(String store) {
    return '¿Tienes una báscula u otra app que guarda en $store? Lee de ahí tu peso, grasa corporal y masa magra. Se quedan en este teléfono.';
  }

  @override
  String hbOn(String store) {
    return 'El peso, la grasa corporal y la masa magra vienen de $store y se quedan en este teléfono. Un peso que registres aquí tiene prioridad ese día.';
  }

  @override
  String hbNothing(String store) {
    return 'No llegó nada de $store. Si tiene tu peso, comprueba que Sore Today pueda leerlo: en la app Salud, tu perfil y luego Apps.';
  }

  @override
  String hbNothingAndroid(String store) {
    return 'No llegó nada de $store. Si tiene tu peso, comprueba en los permisos de apps de $store que Sore Today pueda leerlo.';
  }

  @override
  String hbNothingSub(String store) {
    return 'Aún no hay nada en $store. Registra tu peso aquí';
  }

  @override
  String hbFailed(String store) {
    return 'No se pudo abrir $store';
  }

  @override
  String hbFrom(String store) {
    return '$store';
  }

  @override
  String hbSheetFromStore(String store) {
    return 'Este peso viene de $store; cámbialo o elimínalo allí. Un peso que guardes aquí ocupa su lugar ese día.';
  }

  @override
  String hbStop(String store) {
    return 'Dejar de leer de $store';
  }

  @override
  String get hbComposition => 'Composición corporal';

  @override
  String get hbBodyFat => 'Grasa corporal';

  @override
  String get hbLeanMass => 'Masa magra';

  @override
  String get hbFatMass => 'Masa grasa';

  @override
  String get hbFatMassHint =>
      'Peso por grasa corporal, los días que tienen ambos.';

  @override
  String hbChangeSince(String change, String day) {
    return '$change desde: $day';
  }

  @override
  String hbNoneRecent(String day) {
    return '$day · ninguno en los últimos 3 meses';
  }

  @override
  String get hbReadAll => 'Leer todo de nuevo';

  @override
  String hbReadingNow(String store) {
    return 'Leyendo $store…';
  }

  @override
  String get hbReadJustNow => 'Actualizado ahora mismo';

  @override
  String get hbReadUnderMinute => 'Última lectura hace menos de un minuto';

  @override
  String hbReadMinutesAgo(int minutes) {
    return 'Última lectura hace $minutes min';
  }

  @override
  String hbReadHoursAgo(int hours) {
    return 'Última lectura hace $hours h';
  }

  @override
  String hbReadOn(String day) {
    return 'Última lectura: $day';
  }

  @override
  String hbReadNothingNew(String store) {
    return 'Nada nuevo en $store';
  }

  @override
  String hbReadNew(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count lecturas nuevas',
      one: '$count lectura nueva',
    );
    return '$_temp0';
  }

  @override
  String hbReadFailed(String store) {
    return 'No se pudo leer $store ahora. Desliza hacia abajo para reintentar.';
  }

  @override
  String get hbSumWeight => 'Peso';

  @override
  String hbSumCount(String name, int count) {
    return '$name: $count';
  }

  @override
  String hbSumRange(String name, int count, String from, String to) {
    return '$name: $count ($from – $to)';
  }

  @override
  String hbSumLeftOut(int count) {
    return '$count descartados por improbables';
  }

  @override
  String hbSumTitle(String store, String parts) {
    return 'Leído de $store: $parts';
  }

  @override
  String get remindGroup => 'Plan y recordatorios';

  @override
  String get remindWeekPlanHint => 'Una rutina para cada día de entrenamiento';

  @override
  String get remindWorkout => 'Recordatorio de entreno';

  @override
  String get remindWorkoutHint =>
      'Los días con un entreno planificado que aún no ha empezado';

  @override
  String get remindTime => 'Recordar a las';

  @override
  String get remindDenied =>
      'Las notificaciones de Sore Today están desactivadas. Permítelas en los ajustes del sistema.';

  @override
  String get remindTitle => 'Hora de entrenar';

  @override
  String get remindBody => 'Hoy tienes un entreno planificado.';

  @override
  String get remindKeepAwake => 'Mantener la pantalla encendida';

  @override
  String get ciRemindTitle => 'Check-in de la mañana';

  @override
  String get ciRemindBody => '¿Cómo te sientes hoy? Tres preguntas rápidas.';

  @override
  String get ciRemindRow => 'Recordatorio del check-in';

  @override
  String ciRemindAt(String time) {
    return 'Recordármelo a las $time';
  }

  @override
  String get ciRemindHint =>
      'Una notificación mientras el check-in de hoy esté pendiente.';

  @override
  String get ciRemindNeedsCheckIn =>
      'Suena mientras el check-in diario esté activado.';

  @override
  String get remindKeepAwakeHint => 'Con un entreno abierto';

  @override
  String get rtFreeWorkout => 'Entreno libre';

  @override
  String get rtEmptyWorkoutTitle => 'Añade tu primer ejercicio';

  @override
  String get rtEmptyWorkoutBody =>
      'Entrena hoy lo que quieras. Al terminar, puedes guardarlo como rutina.';

  @override
  String get rtReorderExercises => 'Reordenar ejercicios';

  @override
  String get rtReorder => 'Reordenar';

  @override
  String get rtReorderHint => 'Arrastra un ejercicio a donde lo quieras.';

  @override
  String get rtDiscardWorkout => 'Descartar entreno';

  @override
  String get workoutPause => 'Pausar entreno';

  @override
  String get workoutResumeAction => 'Reanudar entreno';

  @override
  String get workoutPaused => 'En pausa';

  @override
  String get workoutPausedBody =>
      'El reloj del entreno y el temporizador de descanso están parados.';

  @override
  String get workoutResume => 'Reanudar';

  @override
  String get rtDiscardWorkoutTitle => '¿Descartar este entreno?';

  @override
  String get rtDiscardWorkoutBody => 'Se eliminará todo lo registrado en él.';

  @override
  String get rtSaveAsRoutine => 'Guardar como rutina';

  @override
  String get rtRoutineSaved => 'Guardado en tus rutinas';

  @override
  String get rtUpdateRoutine => 'Actualizar rutina';

  @override
  String get rtUpdateRoutineBody =>
      'La entrenaste de forma distinta a como dice la rutina.';

  @override
  String get rtRoutineUpdated => 'Rutina actualizada';

  @override
  String get rtRoutineName => 'Nombre de la rutina';

  @override
  String get rtRoutineNameHint => 'p. ej., Tren superior';

  @override
  String get rtSegmentProgram => 'Programa';

  @override
  String get rtSegmentRoutines => 'Rutinas';

  @override
  String get rtNoRoutinesTitle => 'Aún no hay rutinas';

  @override
  String get rtNoRoutinesBody =>
      'Una rutina es un entreno que repites: ejercicios con sus series. Crea la tuya o parte de una plantilla.';

  @override
  String get rtNewRoutine => 'Nueva rutina';

  @override
  String get rtEditRoutine => 'Editar rutina';

  @override
  String get rtRoutineEmptyBody =>
      'Añade los ejercicios que forman esta rutina.';

  @override
  String get rtRoutinesHint =>
      'Toca una rutina para verla · arrastra para reordenar';

  @override
  String get rtBrowseTemplates => 'Rutinas prediseñadas';

  @override
  String get rtStart => 'Empezar';

  @override
  String get rtStartWorkout => 'Empezar entreno';

  @override
  String get rtRoutineOptions => 'Opciones de la rutina';

  @override
  String get rtNewFolder => 'Nueva carpeta';

  @override
  String get rtFolderName => 'Nombre de la carpeta';

  @override
  String get rtRenameFolder => 'Renombrar carpeta';

  @override
  String get rtRenameFolderAction => 'Renombrar';

  @override
  String get rtDeleteFolder => 'Eliminar carpeta';

  @override
  String rtDeleteFolderTitle(String name) {
    return '¿Eliminar $name?';
  }

  @override
  String get rtDeleteFolderBody =>
      'La carpeta desaparece; sus rutinas se quedan, fuera de cualquier carpeta.';

  @override
  String get rtFolderOptions => 'Opciones de la carpeta';

  @override
  String get rtNotInFolder => 'Sin carpeta';

  @override
  String get rtMoveToFolder => 'Mover a carpeta';

  @override
  String get rtNoFolder => 'Ninguna carpeta';

  @override
  String rtFolderCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count rutinas',
      one: '$count rutina',
      zero: 'Vacía',
    );
    return '$_temp0';
  }

  @override
  String rtCollapseFolder(String name) {
    return 'Contraer $name';
  }

  @override
  String rtExpandFolder(String name) {
    return 'Desplegar $name';
  }

  @override
  String get rtFoldersHint =>
      'Toca una rutina para verla · arrastra rutinas y carpetas para reordenarlas o moverlas';

  @override
  String get rtDeleteRoutine => 'Eliminar';

  @override
  String rtDeleteRoutineTitle(String name) {
    return '¿Eliminar $name?';
  }

  @override
  String get rtDeleteRoutineBody =>
      'Los entrenos que hiciste con ella siguen en tu historial.';

  @override
  String get rtRoutineNotFound => 'Esta rutina ya no está aquí.';

  @override
  String rtLastTrained(String date) {
    return 'Último entreno: $date';
  }

  @override
  String get rtAddToRoutines => 'Añadir a mis rutinas';

  @override
  String get rtAddToPrograms => 'Añadir a mis programas';

  @override
  String rtRoutineAdded(String name) {
    return 'Añadido a tus rutinas: $name';
  }

  @override
  String rtProgramStarted(String name) {
    return '$name es ahora tu programa';
  }

  @override
  String rtDayCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count días',
      one: '1 día',
    );
    return '$_temp0';
  }

  @override
  String get rtStartEmptyWorkout => 'Empezar entreno vacío';

  @override
  String get rtTodayTitle => '¿A entrenar?';

  @override
  String get rtMyRoutines => 'Mis rutinas';

  @override
  String get rtAllRoutines => 'Todas las rutinas';

  @override
  String get rtWorkoutInProgress => 'Entreno en curso';

  @override
  String get rtOtherWorkout => 'Otro entreno';

  @override
  String get rtOtherWorkoutBody =>
      'Entrena otra cosa hoy. Tu programa se queda donde está.';

  @override
  String get rtOpenWorkoutTitle => 'Hay un entreno en curso';

  @override
  String rtOpenWorkoutBody(String name) {
    return '$name aún no está terminado.';
  }

  @override
  String get rtFinishAndStartNew => 'Terminarlo y empezar otro';

  @override
  String get rtContinueWorkout => 'Continuar entreno';

  @override
  String get leaveWorkoutTitle => '¿Salir de este entreno?';

  @override
  String get leaveWorkoutBody =>
      'Sigue en marcha hasta que lo termines o lo descartes.';

  @override
  String get keepWorkoutRunning => 'Seguir con el entreno en marcha';

  @override
  String get workoutInProgressResume => 'Reanudar';

  @override
  String get workoutPausedBarTitle => 'Entreno en pausa';

  @override
  String get workoutPausedBarOpen => 'Abrir';

  @override
  String get workoutInProgressBarHint => 'Abrir el entreno en curso';

  @override
  String rtPausedBodyPlain(String day) {
    return 'Se guarda tu lugar: cuando vuelvas, toca $day.';
  }

  @override
  String get editProgramTitle => 'Editar programa';

  @override
  String get editDayTitle => 'Editar día';

  @override
  String get editEdit => 'Editar';

  @override
  String get editClose => 'Cerrar';

  @override
  String get editDone => 'Listo';

  @override
  String get editAdd => 'Añadir';

  @override
  String get editCreate => 'Crear';

  @override
  String get editSaved => 'Programa guardado';

  @override
  String get editFewer => 'Menos';

  @override
  String get editMore => 'Más';

  @override
  String get editDragHandle => 'Arrastra para reordenar';

  @override
  String get editDuplicate => 'Duplicar';

  @override
  String editCopyName(String name) {
    return '$name (copia)';
  }

  @override
  String get editDiscard => 'Descartar';

  @override
  String get editDiscardTitle => '¿Descartar los cambios?';

  @override
  String get editDiscardBody => 'Lo que cambiaste aquí no se ha guardado.';

  @override
  String get unsavedTitle => '¿Guardar los cambios?';

  @override
  String get unsavedKeepEditing => 'Seguir editando';

  @override
  String get editCannotSave =>
      'Aún no se puede guardar. Revisa los nombres del programa y de sus días.';

  @override
  String get editNameRequired => 'Ponle un nombre.';

  @override
  String get editProblemProgramName => 'El programa necesita un nombre';

  @override
  String get editProblemDayName => 'Cada día necesita un nombre';

  @override
  String get editProblemNoDays => 'Añade al menos un día';

  @override
  String get editDayName => 'Nombre del día';

  @override
  String get editExtraSets => 'Permitir series extra';

  @override
  String get editDayHint =>
      'Toca para ver las series · mantén o arrastra para reordenar · desliza para quitar';

  @override
  String get editDayEmptyTitle => 'Aún no hay ejercicios';

  @override
  String get editDayEmptyBody => 'Hasta que añadas uno, es un día de descanso.';

  @override
  String get editAddExercise => 'Añadir ejercicio';

  @override
  String get editExerciseOptions => 'Opciones del ejercicio';

  @override
  String get editSets => 'Editar series';

  @override
  String get editReplaceExercise => 'Cambiar ejercicio';

  @override
  String get editSupersetWithNext => 'Superserie con el siguiente';

  @override
  String get editLeaveSuperset => 'Sacar de la superserie';

  @override
  String get editSupersetOptions => 'Opciones de la superserie';

  @override
  String get editSupersetAdd => 'Añadir ejercicio a la superserie';

  @override
  String get editSupersetUnlink => 'Separar';

  @override
  String get editSupersetRemove => 'Quitar superserie';

  @override
  String get editSupersetRemoved => 'Superserie quitada.';

  @override
  String get editSupersetHelp =>
      'Una serie de cada ejercicio por turno es una ronda; después, el descanso.';

  @override
  String get editRounds => 'Rondas';

  @override
  String get editRoundRest => 'Descanso tras cada ronda';

  @override
  String editRoundNumber(int number) {
    return 'Ronda $number';
  }

  @override
  String get editAddRound => 'Añadir ronda';

  @override
  String get editRemoveRound => 'Quitar ronda';

  @override
  String editSupersetRounds(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count rondas',
      one: '$count ronda',
    );
    return '$_temp0';
  }

  @override
  String editSupersetRest(String rest) {
    return 'descanso de $rest tras cada ronda';
  }

  @override
  String get editRemoveExercise => 'Quitar';

  @override
  String editExerciseRemoved(String name) {
    return 'Quitado: $name';
  }

  @override
  String get editWarmups => 'Series de calentamiento';

  @override
  String get editAllSets => 'Todas las series';

  @override
  String get editAddSet => 'Añadir serie';

  @override
  String get editRemoveSet => 'Quitar serie';

  @override
  String get editRepsHint => 'Reps, p. ej., 8-12';

  @override
  String get editTimeHint => 'Tiempo, p. ej., 30 s';

  @override
  String get editTextHint => 'Objetivo';

  @override
  String get editRirTooltip => 'Esfuerzo objetivo (RIR)';

  @override
  String get editRirNone => 'Sin RIR';

  @override
  String get editRirNoneLong => 'Sin objetivo de RIR';

  @override
  String get editRirFailure => 'RIR 0 · al fallo';

  @override
  String get editRestTooltip => 'Descanso tras la serie';

  @override
  String get editRestNone => 'Sin descanso fijado';

  @override
  String get editIntensityHint =>
      'Se añade tras la última serie efectiva: drop sets, parciales, myo-reps, isometrías.';

  @override
  String get editFieldTarget => 'Objetivo';

  @override
  String get editPercentAdd => 'Carga en % del 1RM';

  @override
  String get editPercentField => '% del 1RM';

  @override
  String get editPercentHint => '75-80';

  @override
  String get editPercentMaxOf => '1RM de';

  @override
  String get editPercentMaxAnother => 'Otro ejercicio';

  @override
  String editPercentMaxKnown(String weight) {
    return '≈ $weight según tus últimos 4 meses';
  }

  @override
  String get editPercentMaxUnknown =>
      'Aún no se conoce: no hay series recientes de 12 reps o menos';

  @override
  String get editPercentMaxBodyweight =>
      'Ejercicio con peso corporal: no se calcula ningún peso';

  @override
  String get editFieldLoad => 'Carga';

  @override
  String get editFieldLoadHint => '-25%';

  @override
  String get editFieldRange => 'Rango de movimiento';

  @override
  String get editFieldRangeHint => 'p. ej., mitad estirada';

  @override
  String get editFieldSeconds => 'Segundos';

  @override
  String get editFieldPosition => 'Posición';

  @override
  String get editFieldPositionHint => 'p. ej., estirado';

  @override
  String get editFieldTechnique => 'Técnica';

  @override
  String get editFieldTechniqueHint => 'p. ej., rest-pause';

  @override
  String get editNotes => 'Notas';

  @override
  String get editRestNote => 'Descanso en palabras';

  @override
  String get editRestNoteHint => 'p. ej., 2–3 min';

  @override
  String get editSlotNote => 'Nota para este ejercicio';

  @override
  String get editSlotNoteHint =>
      'Una indicación para este ejercicio en este día';

  @override
  String get editReachTitle => '¿Para qué semanas es este cambio?';

  @override
  String editReachThisWeek(int week) {
    return 'Solo la semana $week';
  }

  @override
  String get editReachThisWeekHint => 'Las demás semanas quedan como están.';

  @override
  String editReachFromThisWeek(int week) {
    return 'Desde la semana $week';
  }

  @override
  String editReachFromThisWeekHint(int week, int last) {
    return 'Semanas $week–$last. Las anteriores quedan como están.';
  }

  @override
  String get editReachEveryWeek => 'Todas las semanas';

  @override
  String editReachEveryWeekHint(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Las $count semanas, también las ya entrenadas.',
      one: 'El programa entero.',
    );
    return '$_temp0';
  }

  @override
  String get editReachCycleNote =>
      'Un ciclo nuevo repite el programa semana a semana tal como lo dejes aquí.';

  @override
  String get editProgramName => 'Nombre del programa';

  @override
  String get editProgramNameHint => 'p. ej., Torso / Pierna';

  @override
  String get editProgramSummary => 'Resumen';

  @override
  String get editProgramSummaryHint => 'Una o dos líneas sobre el programa';

  @override
  String get editProgramDescription => 'Descripción';

  @override
  String get editProgramDescriptionHint => 'Cómo seguirlo, cómo progresar';

  @override
  String get editDays => 'Días';

  @override
  String editDaysOfWeek(int week) {
    return 'Los días tal como están en la semana $week. Toca uno para ver sus ejercicios.';
  }

  @override
  String get editNoDays => 'Aún no hay días. Añade el primero.';

  @override
  String get editAddDay => 'Añadir día';

  @override
  String get editDayOptions => 'Opciones del día';

  @override
  String get editDayExercises => 'Editar ejercicios';

  @override
  String get editDayKept =>
      'Este día tiene entrenos registrados, así que se queda. Quita sus ejercicios para que sea un día de descanso.';

  @override
  String get editRemoveDay => 'Quitar día';

  @override
  String editDayRemoved(String name) {
    return 'Quitado: $name';
  }

  @override
  String get editPickWeek => 'Ver otra semana';

  @override
  String get editPlanByWeeks => 'Planificar por semanas';

  @override
  String get editPlanByWeeksBody =>
      'Para un plan que cambia de una semana a otra: bloques, descargas, progresión. Sin semanas es un simple conjunto de rutinas.';

  @override
  String get editAddWeeks => 'Añadir semanas';

  @override
  String get editAddWeek => 'Añadir semana';

  @override
  String get editWeeksCount => 'Semanas';

  @override
  String get editDaysCount => 'Días';

  @override
  String get editBlockName => 'Nombre del bloque';

  @override
  String get editBlockNameHint => 'p. ej., Base, Descarga';

  @override
  String editWholeBlock(int first, int last) {
    return 'Renombrar todo el bloque (semanas $first–$last)';
  }

  @override
  String get editWeekNote => 'Nota para la semana';

  @override
  String get editWeekNoteHint => 'De qué va esta semana';

  @override
  String get editRemoveWeek => 'Quitar semana';

  @override
  String get editWeekLocked =>
      'Las semanas ya entrenadas en este ciclo mantienen su lugar, para que el registro siga con su semana.';

  @override
  String editWeekDuplicated(int week, int copy) {
    return 'Semana $week copiada como semana $copy';
  }

  @override
  String editWeekRemoved(int week) {
    return 'Semana $week quitada';
  }

  @override
  String get editNoSchedule =>
      'Sin días fijos: los días se entrenan en su orden, cuando entrenes.';

  @override
  String get editSetSchedule => 'Planificar los días de la semana';

  @override
  String get editRemoveSchedule => 'Quitar el calendario';

  @override
  String editScheduleDay(String weekday) {
    return 'Qué entrenar el $weekday';
  }

  @override
  String get editReset => 'Restablecer la versión importada';

  @override
  String get editResetTitle => '¿Restablecer el programa?';

  @override
  String get editResetBody =>
      'El plan vuelve a como se importó. Tu registro se conserva. No se guarda nada hasta que tú guardes.';

  @override
  String get editResetConfirm => 'Restablecer';

  @override
  String get editNewProgram => 'Nuevo programa';

  @override
  String get dayPlanned => 'Planificado';

  @override
  String exerciseCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ejercicios',
      one: '1 ejercicio',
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
  String get warmupEmptyBar => 'barra vacía';

  @override
  String get intensityLight => 'ligero';

  @override
  String get intensityModerate => 'moderado';

  @override
  String get intensityHeavy => 'pesado';

  @override
  String tempoLabel(String tempo) {
    return 'tempo $tempo';
  }

  @override
  String get extraSetsAllowed => 'series extra permitidas';

  @override
  String planRest(String rest) {
    return 'descanso $rest';
  }

  @override
  String get viewPlan => 'Ver plan';

  @override
  String pausedSince(String date) {
    return 'Desde: $date';
  }

  @override
  String pausedBody(String unit, String day, int week) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'ciclo',
      'other': 'semana',
    });
    return 'Se guarda tu lugar: cuando vuelvas, toca $day, $_temp0 $week.';
  }

  @override
  String pausedBodyDone(String unit) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'Esta vuelta está terminada',
      'other': 'Este ciclo está terminado',
    });
    String _temp1 = intl.Intl.selectLogic(unit, {
      'cycle': 'la siguiente',
      'other': 'el siguiente',
    });
    return '$_temp0. Reanuda el programa para empezar $_temp1.';
  }

  @override
  String get resumeProgram => 'Reanudar programa';

  @override
  String cycleLabel(String unit, int cycle) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'Vuelta',
      'other': 'Ciclo',
    });
    return '$_temp0 $cycle';
  }

  @override
  String cycleDoneSummary(String unit, int done, int total) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'la siguiente vuelta',
      'other': 'el siguiente ciclo',
    });
    String _temp1 = intl.Intl.selectLogic(unit, {
      'cycle': 'esta',
      'other': 'este',
    });
    return '$done de $total entrenos hechos. Empieza $_temp0 para repetir el programa; $_temp1 se queda en tu historial.';
  }

  @override
  String startCycle(String unit, int cycle) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'vuelta',
      'other': 'ciclo',
    });
    return 'Empezar $_temp0 $cycle';
  }

  @override
  String lookBack(String unit) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'la vuelta',
      'other': 'el ciclo',
    });
    return 'Repasar $_temp0';
  }

  @override
  String get planOfTheDay => 'Plan del día';

  @override
  String moreExercises(int count) {
    return '+ $count más';
  }

  @override
  String get thisWeek => 'Esta semana';

  @override
  String workoutsOf(int done, int total) {
    return '$done/$total';
  }

  @override
  String dayNumber(int number) {
    return 'Día $number';
  }

  @override
  String weekNote(String unit, int week) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'el ciclo',
      'other': 'la semana',
    });
    return 'Nota para $_temp0 $week';
  }

  @override
  String get lastWorkout => 'Último entreno';

  @override
  String get dayToday => 'hoy';

  @override
  String get dayYesterday => 'ayer';

  @override
  String daysAgo(int days) {
    return 'hace $days días';
  }

  @override
  String programAdded(String program) {
    return 'Añadido a tus programas: $program';
  }

  @override
  String get obSkipSetup => 'Omitir configuración';

  @override
  String get obSkip => 'Omitir';

  @override
  String get obBack => 'Atrás';

  @override
  String get obContinue => 'Continuar';

  @override
  String obProgress(int step, int total) {
    return 'Paso $step de $total';
  }

  @override
  String get obWelcomeTitle => 'Te damos la bienvenida a Sore Today';

  @override
  String get obWelcomeBody =>
      'Tu entrenamiento, todo en un solo lugar. Esto es lo que puedes hacer:';

  @override
  String get obWelcomeProgram => 'Seguir un programa';

  @override
  String get obWelcomeProgramHint =>
      'Semana a semana, con series, reps y esfuerzo ya planificados.';

  @override
  String get obWelcomeRoutines => 'Crear tus propias rutinas';

  @override
  String get obWelcomeRoutinesHint =>
      'Guarda los entrenos que te gustan y empiézalos con un toque.';

  @override
  String get obWelcomeSmart => 'Recibir un entreno inteligente';

  @override
  String get obWelcomeSmartHint =>
      'Hecho para el gimnasio en el que estás y los músculos descansados.';

  @override
  String get obWelcomeProgress => 'Seguir tu progreso';

  @override
  String get obWelcomeProgressHint =>
      'Cada serie y cada récord, y cómo ganas fuerza.';

  @override
  String get obWelcomeStart => 'Vamos a configurarlo';

  @override
  String get obWelcomeTime => 'Lleva un minuto. Podrás cambiarlo todo después.';

  @override
  String get obGoalTitle => '¿Cuál es tu objetivo principal?';

  @override
  String get obGoalHint =>
      'Nos ayuda a sugerirte los programas y entrenos adecuados.';

  @override
  String get obGoalLoseFat => 'Perder grasa';

  @override
  String get obGoalLoseFatHint =>
      'Entrena con regularidad y conserva la fuerza mientras defines.';

  @override
  String get obGoalGeneral => 'Forma física general';

  @override
  String get obGoalGeneralHint =>
      'Siéntete en forma, muévete bien y cuida tu salud.';

  @override
  String get obGoalMuscle => 'Ganar músculo';

  @override
  String get obGoalMuscleHint =>
      'Haz crecer tus músculos con suficiente volumen de entrenamiento.';

  @override
  String get obGoalStrength => 'Ganar fuerza';

  @override
  String get obGoalStrengthHint => 'Levanta más en los grandes básicos.';

  @override
  String get obExpTitle => '¿Cuánto tiempo llevas entrenando con pesas?';

  @override
  String get obExpHint =>
      'Para que las sugerencias empiecen en el nivel adecuado.';

  @override
  String get obExpBeginner => 'Estoy empezando';

  @override
  String get obExpBeginnerHint => 'Menos de un año, o empiezo hoy.';

  @override
  String get obExpIntermediate => 'Un tiempo';

  @override
  String get obExpIntermediateHint =>
      'De uno a tres años de entrenamiento regular.';

  @override
  String get obExpAdvanced => 'Muchos años';

  @override
  String get obExpAdvancedHint => 'Más de tres años, y conoces tus números.';

  @override
  String get obDaysTitle => '¿Cuántos días por semana puedes entrenar?';

  @override
  String get obDaysHint =>
      'Sé realista: aparecer vale más que un plan perfecto.';

  @override
  String obDaysCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count días por semana',
      one: '1 día por semana',
    );
    return '$_temp0';
  }

  @override
  String get obDays2Hint => 'Cuerpo completo, dos veces por semana';

  @override
  String get obDays3Hint => 'Un punto de partida clásico';

  @override
  String get obDays4Hint => 'Tren superior e inferior, dos veces cada uno';

  @override
  String get obDays5Hint => 'Más tiempo para cada músculo';

  @override
  String get obDays6Hint => 'Para quien va muy en serio';

  @override
  String get obPlaceTitle => '¿Dónde entrenas?';

  @override
  String get obPlaceHint =>
      'Configuramos tu gimnasio para que solo veas ejercicios que puedas hacer allí.';

  @override
  String get obPlaceCommercial => 'Gimnasio comercial';

  @override
  String get obPlaceCommercialHint => 'Barras, máquinas, poleas y mancuernas.';

  @override
  String get obPlaceHome => 'Gimnasio en casa';

  @override
  String get obPlaceHomeHint =>
      'Mancuernas, un banco, bandas y una barra de dominadas.';

  @override
  String get obPlaceHotel => 'Hotel o de viaje';

  @override
  String get obPlaceHotelHint =>
      'Un gimnasio pequeño con mancuernas y un banco.';

  @override
  String get obPlaceBodyweight => 'Solo peso corporal';

  @override
  String get obPlaceBodyweightHint => 'Sin ningún equipo.';

  @override
  String get obPlaceFooter =>
      'Puedes cambiar el equipo cuando quieras en Ajustes → Gimnasios.';

  @override
  String get obGymNameCommercial => 'Mi gimnasio';

  @override
  String get obGymNameHome => 'Gimnasio en casa';

  @override
  String get obGymNameHotel => 'Gimnasio del hotel';

  @override
  String get obGymNameBodyweight => 'Peso corporal';

  @override
  String get obHistoryTitle => 'Trae tu historial';

  @override
  String get obHistoryHint =>
      '¿Vienes de otra app? Tráete tus entrenos y conserva tus récords y tu progreso.';

  @override
  String get srcHevyHow =>
      'En Hevy, ve a Profile → Settings → Export & Import Data → Export Workouts y guarda el archivo CSV en Archivos.';

  @override
  String get srcStrongHow =>
      'En Strong, ve a Profile → Settings → Export Strong Data y guarda el archivo CSV en Archivos.';

  @override
  String get srcFitNotesHow =>
      'En FitNotes, ve a Settings → Spreadsheet Export, exporta tus entrenos como CSV y guarda el archivo en Archivos.';

  @override
  String get srcFitbodHow =>
      'En Fitbod, ve a Settings → Export Workout Data y guarda el archivo CSV en Archivos.';

  @override
  String get srcSoreToday => 'SoreToday (app antigua)';

  @override
  String get srcSoreTodayHow =>
      'En la app antigua SoreToday, ve a Settings → Export progress y guarda el archivo. Trae tu programa, registro y notas.';

  @override
  String get srcSoreTodayCsvHow =>
      'En Sore Today, ve a Ajustes → Exportar CSV y guarda el archivo. Elige workouts.csv (descomprime antes la exportación si vino como .zip).';

  @override
  String get srcChooseFile => 'Elegir archivo de exportación';

  @override
  String get srcFresh => 'Empiezo de cero';

  @override
  String get srcFreshHint =>
      'Nada que traer. Tu registro empieza con tu primer entreno.';

  @override
  String srcImportedTitle(String app) {
    return 'Importado de $app';
  }

  @override
  String srcImportedWorkouts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count entrenos',
      one: '1 entreno',
    );
    return '$_temp0';
  }

  @override
  String srcImportedExercises(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ejercicios nuevos',
      one: '1 ejercicio nuevo',
    );
    return '$_temp0';
  }

  @override
  String srcImportedSets(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count series',
      one: '1 serie',
    );
    return '$_temp0';
  }

  @override
  String get srcScreenTitle => 'Importar de otra app';

  @override
  String get srcScreenHint =>
      'Elige la app donde están tus entrenos. No se guarda nada hasta que hayas revisado lo que llega.';

  @override
  String get obStartTitle => '¿Cómo quieres empezar?';

  @override
  String get obStartHint =>
      'Elige una opción. Las demás siguen a un toque en Hoy.';

  @override
  String get obStartProgram => 'Seguir un programa prediseñado';

  @override
  String get obStartProgramHint =>
      'Elige un plan probado y la app te dice qué hacer cada día.';

  @override
  String get obStartSmart => 'Recibir un entreno inteligente';

  @override
  String get obStartSmartHint =>
      'Un entreno nuevo cada día, según tu gimnasio, objetivo y recuperación.';

  @override
  String get obStartRoutine => 'Crear mi propia rutina';

  @override
  String get obStartRoutineHint =>
      'Elige tus ejercicios y guárdalos como rutina.';

  @override
  String get obStartWorkout => 'Solo empezar un entreno';

  @override
  String get obStartWorkoutHint =>
      'Empieza vacío y añade ejercicios sobre la marcha.';

  @override
  String get todayMorning => 'Buenos días';

  @override
  String get todayAfternoon => 'Buenas tardes';

  @override
  String get todayEvening => 'Buenas noches';

  @override
  String get todayStatusNew => 'Vamos con tu primer entreno.';

  @override
  String get todayStatusDone => 'Buen trabajo hoy. Descansa bien.';

  @override
  String get todayStartTitle => 'Empezar un entreno';

  @override
  String get todayStartBody =>
      'Empieza vacío y añade ejercicios sobre la marcha, o empieza una de tus rutinas de abajo.';

  @override
  String get gsTitle => 'Primeros pasos';

  @override
  String gsProgress(int done, int total) {
    return '$done de $total hechos';
  }

  @override
  String get gsHide => 'Ocultar';

  @override
  String get gsGym => 'Configura tu gimnasio';

  @override
  String get gsGymHint => 'Ve solo ejercicios que puedas hacer allí.';

  @override
  String get gsPlan => 'Elige un programa o crea una rutina';

  @override
  String get gsPlanHint => 'Ten un plan listo para empezar con un toque.';

  @override
  String get gsImport => 'Importa tu historial';

  @override
  String get gsImportHint => 'De Hevy, Strong, FitNotes, Fitbod o SoreToday.';

  @override
  String get gsWorkout => 'Registra tu primer entreno';

  @override
  String get gsWorkoutHint =>
      'Empieza uno ahora; añade ejercicios sobre la marcha.';

  @override
  String get gsDone => 'Hecho';

  @override
  String get rtEmptyTitle => '¿Qué es una rutina?';

  @override
  String get rtEmptyBody =>
      'Un entreno que guardas: tus ejercicios y series, listos para empezar con un toque.';

  @override
  String get rtCreateRoutine => 'Crear rutina';

  @override
  String get settingsSetupAgain => 'Repetir la configuración inicial';

  @override
  String get settingsSetupAgainHint =>
      'Objetivo, gimnasio e historial, como la primera vez.';

  @override
  String get dayNotFound => 'Este día no forma parte del programa.';

  @override
  String get restDayBody =>
      'Día de descanso. Nada que entrenar; la recuperación es parte del plan.';

  @override
  String finishedOn(String date) {
    return 'Terminado: $date';
  }

  @override
  String startedOn(String date) {
    return 'Empezado: $date';
  }

  @override
  String setsLoggedTotal(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count series registradas',
      one: '1 serie registrada',
    );
    return '$_temp0';
  }

  @override
  String get viewInHistory => 'ver en el historial';

  @override
  String setsLogged(int logged, int planned) {
    return '$logged/$planned series';
  }

  @override
  String supersetLabel(String group) {
    return 'Superserie $group';
  }

  @override
  String get workingSets => 'Series efectivas';

  @override
  String get intensitySets => 'Series de intensidad';

  @override
  String get trainThisNext => 'Entrenar este día a continuación';

  @override
  String get resumeToTrainTitle => 'El programa está en pausa';

  @override
  String get resumeToTrainBody =>
      'Al empezar este entreno se reanuda el programa.';

  @override
  String get resumeAndStart => 'Reanudar y empezar';

  @override
  String get actionCancel => 'Cancelar';

  @override
  String get aboutProgram => 'Sobre el programa';

  @override
  String get aboutRoutines => 'Sobre las rutinas';

  @override
  String programVersion(String version) {
    return 'v$version';
  }

  @override
  String cycleProgress(String unit) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'de la vuelta',
      'other': 'del ciclo',
    });
    return 'Progreso $_temp0';
  }

  @override
  String get intensityTechniques => 'Técnicas de intensidad';

  @override
  String get weeklySchedule => 'Calendario semanal';

  @override
  String weeksTitle(String unit) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'Ciclos',
      'other': 'Semanas',
    });
    return '$_temp0';
  }

  @override
  String get currentWeek => 'Actual';

  @override
  String get manageProgram => 'Gestionar programa';

  @override
  String get pauseProgram => 'Pausar programa';

  @override
  String get pauseProgramHint =>
      'Para un parón o para entrenar fuera del programa. Se guarda tu lugar.';

  @override
  String get resumeProgramHint => 'Sigue desde donde lo pausaste.';

  @override
  String startCycleHint(String unit) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'el ciclo',
      'other': 'la semana',
    });
    String _temp1 = intl.Intl.selectLogic(unit, {
      'cycle': 'Esta vuelta',
      'other': 'Este ciclo',
    });
    return 'Repite el programa desde $_temp0 1. $_temp1 se queda en tu historial.';
  }

  @override
  String restartCycle(String unit, int cycle) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'la vuelta',
      'other': 'el ciclo',
    });
    return 'Reiniciar $_temp0 $cycle';
  }

  @override
  String restartCycleHint(String unit, int count) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'esta vuelta',
      'other': 'este ciclo',
    });
    String _temp1 = intl.Intl.selectLogic(unit, {
      'cycle': 'esta vuelta',
      'other': 'este ciclo',
    });
    String _temp2 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Elimina los $count entrenos de $_temp0 y empieza de nuevo.',
      one: 'Elimina el único entreno de $_temp1 y empieza de nuevo.',
    );
    return '$_temp2';
  }

  @override
  String restartCycleNothing(String unit) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'esta vuelta',
      'other': 'este ciclo',
    });
    return 'Aún no hay nada registrado en $_temp0.';
  }

  @override
  String get programLibrary => 'Programas';

  @override
  String get programLibraryHint => 'Cambia a otro programa o importa uno.';

  @override
  String nextCycleTitle(String unit, int cycle) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'la vuelta',
      'other': 'el ciclo',
    });
    return '¿Empezar $_temp0 $cycle?';
  }

  @override
  String nextCycleBody(String unit, int cycle) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'el ciclo',
      'other': 'la semana',
    });
    String _temp1 = intl.Intl.selectLogic(unit, {
      'cycle': 'la vuelta',
      'other': 'el ciclo',
    });
    return 'El programa vuelve a empezar desde $_temp0 1. Todo lo que registraste en $_temp1 $cycle se queda en tu historial.';
  }

  @override
  String get nextCycleConfirm => 'Empezar';

  @override
  String restartCycleTitle(String unit, int cycle) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'la vuelta',
      'other': 'el ciclo',
    });
    return '¿Reiniciar $_temp0 $cycle?';
  }

  @override
  String restartCycleBody(String unit, int count) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'esta vuelta',
      'other': 'este ciclo',
    });
    String _temp1 = intl.Intl.selectLogic(unit, {
      'cycle': 'esta vuelta',
      'other': 'este ciclo',
    });
    String _temp2 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Se eliminan los $count entrenos de $_temp0 con todas las series registradas en ellos.',
      one:
          'Se elimina el único entreno de $_temp1 con todas las series registradas en él.',
    );
    String _temp3 = intl.Intl.selectLogic(unit, {
      'cycle': 'Las demás vueltas',
      'other': 'Los demás ciclos',
    });
    return '$_temp2 $_temp3 y tus notas se conservan. No se puede deshacer.';
  }

  @override
  String get restartCycleConfirm => 'Eliminar y reiniciar';

  @override
  String get noProgramTitle => 'Aún no hay programa';

  @override
  String get noProgramBody =>
      'Un programa planifica tu entrenamiento semana a semana: qué días, qué ejercicios, cuántas series y con qué esfuerzo. Elige uno prediseñado y la app te dice qué hacer cada día.';

  @override
  String get noProgramBrowse => 'Ver programas';

  @override
  String get importProgram => 'Importar desde archivo';

  @override
  String get libraryEmpty =>
      'Aún no hay programas en este dispositivo. Importa un archivo de programa o una exportación de SoreToday.';

  @override
  String get importNotAProgram =>
      'Este archivo no es ni un programa ni una exportación de SoreToday.';

  @override
  String get programActive => 'Activo';

  @override
  String get programOptions => 'Opciones del programa';

  @override
  String get useProgram => 'Usar este programa';

  @override
  String get deleteProgram => 'Eliminar programa';

  @override
  String switchProgramTitle(String program) {
    return '¿Cambiar a $program?';
  }

  @override
  String switchProgramBody(String current) {
    return '$current conserva su ciclo y su registro, así que puedes volver cuando quieras.';
  }

  @override
  String get switchProgramBodyFirst => 'Será el programa que sigues.';

  @override
  String get switchProgramConfirm => 'Cambiar';

  @override
  String deleteProgramTitle(String program) {
    return '¿Eliminar $program?';
  }

  @override
  String get deleteProgramBody => 'El programa se elimina de este dispositivo.';

  @override
  String deleteProgramBodyLogged(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Los $count entrenos que hiciste en él siguen',
      one: 'El entreno que hiciste en él sigue',
    );
    return 'Se eliminan el programa y tus cambios en su plan. $_temp0 en tu historial.';
  }

  @override
  String get deleteProgramConfirm => 'Eliminar';

  @override
  String weekCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count semanas',
      one: '1 semana',
    );
    return '$_temp0';
  }

  @override
  String cycleCount(int count, int days) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ciclos',
      one: '1 ciclo',
    );
    return '$_temp0 de $days días';
  }

  @override
  String trainingDayCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count días de entrenamiento',
      one: '1 día de entrenamiento',
    );
    return '$_temp0';
  }

  @override
  String trainingDayRange(int fewest, int most) {
    return '$fewest–$most días de entrenamiento';
  }

  @override
  String workoutCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count entrenos',
      one: '1 entreno',
    );
    return '$_temp0';
  }

  @override
  String runPosition(int cycle, int week, int weeks) {
    return 'Ciclo $cycle · Semana $week de $weeks';
  }

  @override
  String weekTitle(int week) {
    return 'Semana $week';
  }

  @override
  String get programPaused => 'Programa en pausa';

  @override
  String get restDay => 'Día de descanso';

  @override
  String get startWorkout => 'Empezar entreno';

  @override
  String get continueWorkout => 'Continuar entreno';

  @override
  String get openWorkout => 'Abrir entreno';

  @override
  String get upNext => 'A continuación';

  @override
  String get dayDone => 'Hecho';

  @override
  String get dayInProgress => 'En curso';

  @override
  String cycleDoneTitle(String unit) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'Vuelta terminada',
      'other': 'Ciclo terminado',
    });
    return '$_temp0';
  }

  @override
  String get importing => 'Importando…';

  @override
  String get importNotAnExport =>
      'Este archivo no es una exportación de SoreToday.';

  @override
  String get importFailed =>
      'La importación no se completó. No se cambió nada.';

  @override
  String importDone(String program, int workouts, int sets, int notes) {
    return 'Importado: $program. $workouts entrenos, $sets series, $notes notas';
  }

  @override
  String get loadFailed => 'Algo falló al cargar tus datos.';

  @override
  String get retry => 'Reintentar';

  @override
  String get plateChangeSettings => 'Cambiar barras y discos';

  @override
  String get settingsDataResultRoutines => 'Rutinas';

  @override
  String get settingsDataResultGyms => 'Gimnasios';

  @override
  String warmupCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count calentamientos',
      one: '1 calentamiento',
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
      other: '$count series',
      one: '1 serie',
    );
    return '$_temp0';
  }

  @override
  String rirTarget(String rir) {
    return 'RIR $rir';
  }

  @override
  String get setTypeWarmup => 'Calentamiento';

  @override
  String get setTypeDrop => 'Drop set';

  @override
  String get setTypePartial => 'Parciales';

  @override
  String get setTypeHold => 'Isometría';

  @override
  String get setTypeMyoRep => 'Myo-reps';

  @override
  String get setTypeExtension => 'Extensión';

  @override
  String ruleTipUp(String step, int reps) {
    return '+$step: todas las series llegaron a $reps';
  }

  @override
  String ruleTipDoubleUp(String step, int reps) {
    return '+$step: última serie de $reps reps';
  }

  @override
  String get ruleTipClimb => 'mismo peso, una rep más';

  @override
  String ruleTipHold(int misses, int limit) {
    return 'reps falladas, otra vez ($misses de $limit)';
  }

  @override
  String ruleTipReset(int misses) {
    String _temp0 = intl.Intl.pluralLogic(
      misses,
      locale: localeName,
      other: '$misses fallos seguidos',
      one: 'reps falladas',
    );
    return 'vuelta atrás −10 %: $_temp0';
  }

  @override
  String ruleTipRepsUp(int reps) {
    return '+1 rep: todas las series llegaron a $reps';
  }

  @override
  String ruleTipRepsHold(int reps) {
    return 'otra vez, todas las series a $reps';
  }

  @override
  String ruleTipTimeUp(int seconds) {
    return '+$seconds s: aguantaste todas las series';
  }

  @override
  String get ruleTipTimeHold => 'una serie se quedó corta, otra vez';

  @override
  String ruleTipTimeReset(int misses) {
    return 'vuelta atrás −10 %: $misses cortas seguidas';
  }

  @override
  String ruleRepsTarget(int reps) {
    return '$reps reps';
  }

  @override
  String get ruleLabel => 'Progresión';

  @override
  String get ruleSheetTitle => 'Regla de progresión';

  @override
  String get ruleRoutineHint =>
      'Para todos los ejercicios de aquí; cada uno puede seguir la suya.';

  @override
  String get ruleNone => 'Consejos clásicos';

  @override
  String get ruleNoneHelp =>
      'Consejos en cada serie: el siguiente peso y reps según tus mejores series, como en SoreToday.';

  @override
  String get ruleLinear => 'Lineal';

  @override
  String get ruleLinearHelp =>
      'Todas las series llegan al objetivo: un paso más de peso la próxima vez.';

  @override
  String get ruleDouble => 'Doble progresión';

  @override
  String get ruleDoubleHelp =>
      'Sube dentro del rango de reps, luego añade peso y vuelve al mínimo.';

  @override
  String get ruleGreyskull => 'Greyskull LP';

  @override
  String get ruleGreyskullHelp =>
      'Última serie al máximo; con 10+ reps, doble paso; con un fallo, −10 %.';

  @override
  String get ruleTime => 'Añadir tiempo';

  @override
  String get ruleTimeHelp =>
      'Todas las series aguantadas el tiempo completo: 5 s más la próxima vez.';

  @override
  String ruleInheritRoutine(String rule) {
    return 'Como la rutina: $rule';
  }

  @override
  String ruleInheritDay(String rule) {
    return 'Como el día: $rule';
  }

  @override
  String get ruleInheritHelp =>
      'Sigue la regla fijada para todos los ejercicios.';

  @override
  String get ormTitle => '1RM estimado';

  @override
  String ormFrom(String weight, int reps, String date) {
    return 'de $weight × $reps · $date';
  }

  @override
  String get ormNone => 'Aún no hay series de 12 reps o menos.';

  @override
  String get ormCap => 'Sin estimación por encima de 12 reps.';

  @override
  String get ormCalculator => 'Calculadora';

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
  String get ormTable => 'Cargas para 1 a 12 reps';

  @override
  String ormRepsShort(int reps) {
    return '$reps×';
  }

  @override
  String get tipApply => 'Usar esta sugerencia';

  @override
  String tipWarmup(int percent) {
    return '$percent% del peso efectivo';
  }

  @override
  String get tipWarmupHistory => 'tu último calentamiento';

  @override
  String get tipWarmupHistoryScaled => 'tu calentamiento, ajustado a hoy';

  @override
  String get tipWarmupAdjusted => 'según tu calentamiento';

  @override
  String get tipHistoryIncrease => 'tope de reps la última vez';

  @override
  String get tipHistoryDecrease => 'bajo el rango la última vez';

  @override
  String tipAimHigher(int reps) {
    String _temp0 = intl.Intl.pluralLogic(
      reps,
      locale: localeName,
      other: 'más de $reps reps',
      one: 'más de 1 rep',
    );
    return '$_temp0';
  }

  @override
  String get tipSynced => 'igual en todas las series';

  @override
  String get tipSessionIncrease => 'la última serie fue ligera';

  @override
  String get tipSessionTopHit => 'la última serie llegó al tope';

  @override
  String get tipSessionCarry => 'igual que tu última serie';

  @override
  String get tipSessionDecrease => 'la última serie se quedó corta';

  @override
  String get tipWarmupIncrease => 'calentamiento fuerte hoy';

  @override
  String get tipWarmupDecrease => 'calentamiento más ligero hoy';

  @override
  String get tipWarmupBased => 'según el calentamiento de hoy';

  @override
  String tipDeload(int percent) {
    return 'descarga, $percent% de lo habitual';
  }

  @override
  String get tipReadinessHold => 'igual por Preparación';

  @override
  String get tipReadinessLighter => 'más ligero hoy';

  @override
  String tipPercent(String percent, String max) {
    return '$percent% de tu máximo de $max';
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
    return '$percent% de $exercise';
  }

  @override
  String get tipAfterBreak => 'vuelta tras un parón';

  @override
  String tipDerived(int percent) {
    return '$percent% de la serie efectiva';
  }

  @override
  String get tipDerivedSame => 'igual que la serie efectiva';

  @override
  String tipDeloadBanner(String rir) {
    return 'Descarga · RIR $rir o más. Hoy, más ligero.';
  }

  @override
  String tipBreakBanner(int days) {
    return '$days días desde tu último entreno. No añadas peso todavía.';
  }

  @override
  String get tipReferenceUse => 'Usar como nueva referencia';

  @override
  String get tipReferenceUndo => 'Nueva referencia · Deshacer';

  @override
  String get tipReferenceTitle => '¿Usar hoy como nueva referencia?';

  @override
  String tipReferenceBody(String exercise) {
    return 'Los consejos para $exercise contarán desde el entreno de hoy. Tus resultados anteriores siguen en el historial.';
  }

  @override
  String get tipReferenceConfirm => 'Usar';

  @override
  String get weeklyProgressTitle => 'Frente a la semana pasada';

  @override
  String weeklyProgressBody(
    int previousWeek,
    String previousWeight,
    int week,
    String weight,
    String change,
  ) {
    return 'Última serie efectiva, mismo día:\nSemana $previousWeek: $previousWeight\nSemana $week: $weight\nCambio: $change';
  }

  @override
  String get refTitle => 'Referencia de progreso';

  @override
  String get refAll =>
      'Todos tus entrenos cuentan para los consejos y los valores que se ven en las series vacías.';

  @override
  String refFrom(String date) {
    return 'Cuenta desde este entreno: $date. Los anteriores quedan fuera de los consejos y de los valores que se ven en las series vacías; siguen en el historial.';
  }

  @override
  String get refClear => 'Contar todo';

  @override
  String get refMove => 'Mover';

  @override
  String get refChoose => 'Elegir entreno';

  @override
  String get refPickTitle => '¿Contar desde qué entreno?';

  @override
  String get refPickHint =>
      'Cuentan este entreno y los siguientes; los anteriores se ignoran.';

  @override
  String get plateButton => 'Discos';

  @override
  String get plateTitle => 'Discos';

  @override
  String get plateEzBar => 'Barra EZ';

  @override
  String get plateSmithBar => 'Barra de la Smith';

  @override
  String get plateTrapBar => 'Barra hexagonal';

  @override
  String get plateNoBar => 'Sin barra';

  @override
  String plateSum(String bar, String side) {
    return '$bar + $side por lado';
  }

  @override
  String get platePerSide => 'Por lado';

  @override
  String get platePerSideDumbbell => 'Por lado de la mancuerna';

  @override
  String get plateNone => 'Sin discos, solo la barra.';

  @override
  String plateCount(int count, String plate) {
    return '$count × $plate';
  }

  @override
  String plateNotExact(String weight) {
    return 'Con tus discos no se puede cargar $weight.';
  }

  @override
  String plateUnderBar(String weight) {
    return '$weight es menos que la barra vacía.';
  }

  @override
  String plateUse(String weight) {
    return 'Usar $weight';
  }

  @override
  String workoutProgress(int done, int total) {
    return '$done de $total series';
  }

  @override
  String get workoutMenu => 'Acciones del entreno';

  @override
  String get workoutEmpty => 'No hay nada planificado para este entreno.';

  @override
  String get workoutGone => 'Este entreno ya no existe.';

  @override
  String get resetWorkout => 'Restablecer entreno';

  @override
  String get resetWorkoutTitle => '¿Empezar este entreno de nuevo?';

  @override
  String get resetWorkoutBody =>
      'Se quitará todo lo registrado, omitido o cambiado en él.';

  @override
  String get summaryTitle => 'Resumen';

  @override
  String get summaryDuration => 'Tiempo';

  @override
  String get summaryVolume => 'Volumen';

  @override
  String get summaryExercises => 'Ejercicios';

  @override
  String get summarySets => 'Series';

  @override
  String summaryRecords(String names) {
    return 'Nueva mejor marca: $names';
  }

  @override
  String get sheetCancel => 'Cancelar';

  @override
  String get sheetSave => 'Guardar';

  @override
  String get sheetDone => 'Listo';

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
  String get badgeSkipped => 'Omitido';

  @override
  String get badgeCompleted => 'Completado';

  @override
  String get supersetGroupLabel => 'Superserie';

  @override
  String supersetWithRest(String rest) {
    return 'Superserie · descanso de $rest tras la ronda';
  }

  @override
  String get exerciseMenu => 'Acciones del ejercicio';

  @override
  String get actionSwap => 'Cambiar';

  @override
  String get actionEquipmentTaken => 'Equipo ocupado';

  @override
  String takenTitle(String equipment) {
    return 'Ocupado: $equipment';
  }

  @override
  String takenSetsToDo(String name, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$name · quedan $count series',
      one: '$name · queda 1 serie',
    );
    return '$_temp0';
  }

  @override
  String get takenLater => 'Más adelante en este entreno';

  @override
  String takenDoFirst(String name) {
    return 'Hacer antes $name';
  }

  @override
  String takenThenBack(String name) {
    return 'Y luego volver a $name';
  }

  @override
  String get takenInstead => 'Otra cosa ahora';

  @override
  String takenLastTime(String set) {
    return 'última vez: $set';
  }

  @override
  String get takenNotDone => 'aún sin hacer';

  @override
  String get takenSwapped => 'Cambiado para este entreno';

  @override
  String takenMoved(String name, String first) {
    return '$name va después de $first';
  }

  @override
  String get actionLogging => 'Cómo se registran las series';

  @override
  String get actionEditSets => 'Editar series';

  @override
  String get editScopeTitle => 'Aplicar este cambio a';

  @override
  String get editScopeToday => 'Solo hoy';

  @override
  String get editScopeRoutine => 'Hoy y la rutina';

  @override
  String get editScopeProgram => 'Hoy y los próximos entrenos del programa';

  @override
  String get editScopeProgramDetail =>
      'Las semanas siguientes conservan sus propias series planificadas. Un objetivo de RIR cambiado se mueve lo mismo en cada semana; los demás cambios se aplican donde la semana estaba planificada igual que hoy.';

  @override
  String get actionAddNote => 'Añadir nota';

  @override
  String get actionVideo => 'Vídeo';

  @override
  String get actionExerciseHistory => 'Historial';

  @override
  String get actionSkip => 'Omitir';

  @override
  String get skipExercise => 'Omitir ejercicio';

  @override
  String get actionUnskip => 'Hacerlo de todos modos';

  @override
  String get actionCompleteExercise => 'Completar ejercicio';

  @override
  String get actionReopenExercise => 'Reabrir ejercicio';

  @override
  String get actionResetExercise => 'Restablecer';

  @override
  String get resetExerciseTitle => '¿Restablecer este ejercicio?';

  @override
  String get resetExerciseBody =>
      'Se quitarán sus series registradas en este entreno.';

  @override
  String get actionRemoveFromWorkout => 'Quitar del entreno';

  @override
  String removeExerciseTitle(String name) {
    return '¿Quitar $name?';
  }

  @override
  String removeExerciseBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Se descartarán $count series registradas.',
      one: 'Se descartará 1 serie registrada.',
    );
    return '$_temp0 El programa conserva el ejercicio.';
  }

  @override
  String get sectionWarmup => 'Calentamiento';

  @override
  String get sectionWorking => 'Series efectivas';

  @override
  String get addSet => 'Añadir serie';

  @override
  String get removeSet => 'Quitar serie';

  @override
  String get removeSetSwipe => 'Quitar';

  @override
  String get duplicateSetSwipe => 'Duplicar';

  @override
  String get setRemoved => 'Serie quitada';

  @override
  String get nextExercise => 'Siguiente ejercicio';

  @override
  String startRest(String time) {
    return 'Iniciar descanso: $time';
  }

  @override
  String restTaken(String time) {
    return 'descanso $time';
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
    return '$change de peso';
  }

  @override
  String holdSecondsIn(int seconds, String position) {
    return 'aguantar $seconds s, $position';
  }

  @override
  String tempoHint(String tempo) {
    return 'tempo $tempo';
  }

  @override
  String get effortLight => 'ligero';

  @override
  String get effortModerate => 'moderado';

  @override
  String get effortHeavy => 'pesado';

  @override
  String get romPartialStretched => 'parciales en estiramiento';

  @override
  String get romPartialShortened => 'parciales en contracción';

  @override
  String get romFull => 'rango completo';

  @override
  String get positionStretched => 'en estiramiento';

  @override
  String get positionContracted => 'en contracción';

  @override
  String get notesPill => 'Notas';

  @override
  String notesCount(int count) {
    return 'Notas · $count';
  }

  @override
  String get notesTitle => 'Notas';

  @override
  String get notesEmpty => 'Aún no hay notas en este ejercicio.';

  @override
  String notePosition(int cycle, int week) {
    return 'ciclo $cycle, semana $week';
  }

  @override
  String get noteEdited => 'editada';

  @override
  String get editNote => 'Editar nota';

  @override
  String get deleteNote => 'Eliminar nota';

  @override
  String get deleteNoteTitle => '¿Eliminar esta nota?';

  @override
  String get deleteNoteBody => 'No se puede recuperar.';

  @override
  String get noteHint => 'Cómo fue, un ajuste de la máquina que recordar…';

  @override
  String get alternativesPill => 'Alternativas';

  @override
  String get alternativesTitle => 'Cambiar ejercicio';

  @override
  String alternativesFor(String name) {
    return 'En lugar de $name';
  }

  @override
  String get alternativeCurrent => 'Ahora';

  @override
  String get alternativeOriginal => 'Programa';

  @override
  String get alternativesEmpty =>
      'El plan no tiene alternativas para este ejercicio.';

  @override
  String get swapThisWorkout => 'Este entreno';

  @override
  String get swapFromNowOn => 'De ahora en adelante';

  @override
  String get customExercise => 'Ejercicio personalizado';

  @override
  String get inputWeight => 'Peso';

  @override
  String get restKindSet => 'Descanso';

  @override
  String get restKindWarmup => 'Descanso de calentamiento';

  @override
  String get restAlertsTitle => 'Avisos del temporizador de descanso';

  @override
  String get restAlertsBody =>
      'Recibe una notificación cuando termine tu descanso, incluso con la app en segundo plano.';

  @override
  String get restAlertsLater => 'Ahora no';

  @override
  String get restAlertsAllow => 'Activar';

  @override
  String get restKindSuperset => 'Descanso de superserie';

  @override
  String get restShorter => '−15 s';

  @override
  String get restLonger => '+15 s';

  @override
  String get restSkip => 'Omitir';

  @override
  String get restMinimise => 'Minimizar temporizador';

  @override
  String get restExpand => 'Mostrar temporizador';

  @override
  String get restOverTitle => 'Descanso terminado';

  @override
  String get restRunningTitle => 'Descansando';

  @override
  String get restRunningBody =>
      'El temporizador suena cuando termina el descanso.';

  @override
  String get restOverBody => 'Hora de la siguiente serie.';

  @override
  String restOverBodyFor(String name) {
    return 'Siguiente serie: $name';
  }

  @override
  String get finishWorkout => 'Terminar entreno';

  @override
  String get workoutFinished => 'Entreno terminado';

  @override
  String get reopenWorkout => 'Reabrir';

  @override
  String get workoutEdit => 'Editar';

  @override
  String get workoutEditing => 'Editando';

  @override
  String get workoutEditDone => 'Listo';

  @override
  String get workoutTimesAction => 'Fecha y hora';

  @override
  String get workoutTimesTitle => 'Fecha y duración';

  @override
  String get workoutTimesHint =>
      'Las series se mueven con el entreno. El historial, los récords y los consejos lo cuentan en la nueva fecha.';

  @override
  String get workoutTimesDay => 'Día';

  @override
  String get workoutTimesStart => 'Inicio';

  @override
  String get workoutTimesDuration => 'Duración';

  @override
  String get workoutTimesShorter => '5 minutos menos';

  @override
  String get workoutTimesLonger => '5 minutos más';

  @override
  String workoutTimesMinutes(int minutes) {
    return '$minutes min';
  }

  @override
  String get freeWorkout => 'Entreno';

  @override
  String get columnSet => 'Serie';

  @override
  String get columnTarget => 'Objetivo';

  @override
  String get columnLastTime => 'Última vez';

  @override
  String get columnPlan => 'Objetivo · última';

  @override
  String get columnWeight => 'kg';

  @override
  String get columnWeightText => 'Carga';

  @override
  String columnAddedWeight(String unit) {
    return '+$unit';
  }

  @override
  String get bodyweightLoad => 'PC';

  @override
  String bodyweightPlus(String load) {
    return 'PC +$load';
  }

  @override
  String get columnReps => 'Reps';

  @override
  String get columnSeconds => 'Seg';

  @override
  String get columnRir => 'RIR';

  @override
  String lastTime(String date) {
    return 'Última vez · $date';
  }

  @override
  String lastTimeAt(String date, int week) {
    return 'Última vez · $date · semana $week';
  }

  @override
  String get firstTime => 'Primera vez con este ejercicio';

  @override
  String previousSet(String value) {
    return 'última $value';
  }

  @override
  String restLabel(String rest) {
    return 'Descanso $rest';
  }

  @override
  String yourNote(String date) {
    return 'Tu nota · $date';
  }

  @override
  String get outsidePlan => 'Fuera del plan';

  @override
  String get logSet => 'Registrar serie';

  @override
  String get unlogSet => 'Deshacer serie';

  @override
  String holdSeconds(int seconds) {
    return 'aguantar $seconds s';
  }

  @override
  String get unknownExercise => 'Ejercicio desconocido';

  @override
  String get extRowTitle => 'Importar de otra app';

  @override
  String get extRowHint =>
      'Hevy, Strong, FitNotes, Fitbod, un CSV de Sore Today o la app antigua SoreToday';

  @override
  String extPreviewTitle(String app) {
    return 'Importar de $app';
  }

  @override
  String extPreviewIntro(String app) {
    return 'Aún no se ha guardado nada. Revisa lo que llega y luego importa. Los entrenos llegan fuera de cualquier programa, con sus nombres de $app.';
  }

  @override
  String get extGroupContents => 'Lo que llega';

  @override
  String get extWorkouts => 'Entrenos';

  @override
  String get extSets => 'Series';

  @override
  String get extDates => 'Fechas';

  @override
  String extDateRange(String from, String to) {
    return '$from – $to';
  }

  @override
  String get extMatched => 'Ejercicios encontrados';

  @override
  String get extCreated => 'Nuevos ejercicios propios';

  @override
  String get extWalksGroup => 'Caminatas';

  @override
  String get extWalks => 'Incluir caminatas';

  @override
  String extWalksHint(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count entrenos del archivo son solo una caminata.',
      one: '1 entreno del archivo es solo una caminata.',
    );
    return '$_temp0';
  }

  @override
  String get extUnitGroup => 'Unidad de peso';

  @override
  String get extUnitHint =>
      'El archivo no dice en qué unidad están sus pesos. Elige aquella en la que se registraron.';

  @override
  String get extUnitKg => 'kg';

  @override
  String get extUnitLb => 'lb';

  @override
  String extDistanceNote(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count series pierden su distancia',
      one: '1 serie pierde su distancia',
    );
    return 'Esta app aún no guarda distancias: $_temp0. El peso, las reps y el tiempo sí llegan.';
  }

  @override
  String extSkippedNote(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Quedan fuera $count filas sin fecha, sin ejercicio o sin nada medido',
      one: 'Queda fuera 1 fila sin fecha, sin ejercicio o sin nada medido',
    );
    return '$_temp0.';
  }

  @override
  String extUnmatchedGroup(int count) {
    return 'No encontrados en la biblioteca ($count)';
  }

  @override
  String get extUnmatchedBody =>
      'Cada uno se convierte en un ejercicio propio. Si sabes qué ejercicio es, elígelo en su lugar.';

  @override
  String get extBecomesOwn => 'nuevo ejercicio propio';

  @override
  String extPickedAs(String name) {
    return 'como $name';
  }

  @override
  String get extPick => 'Elegir';

  @override
  String get extUnpick => 'Dejar como ejercicio propio';

  @override
  String extImportButton(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Importar $count entrenos',
      one: 'Importar 1 entreno',
    );
    return '$_temp0';
  }

  @override
  String extDoneBody(String app) {
    return 'Tu historial de $app está en tu registro.';
  }

  @override
  String get extAdded => 'Entrenos nuevos';

  @override
  String get extUpdated => 'Ya estaban aquí, actualizados';

  @override
  String get extNewExercises => 'Ejercicios nuevos';

  @override
  String get extErrorTitle => 'Este archivo no se puede importar';

  @override
  String extErrorMissingColumn(String app, String column) {
    return 'Esto no es una exportación de $app: falta la columna «$column».';
  }

  @override
  String extErrorLooksLike(String other) {
    return 'Parece una exportación de $other. Elige $other en su lugar.';
  }

  @override
  String extErrorEmpty(String app) {
    return 'El archivo está vacío. Exporta otra vez tu historial de $app.';
  }

  @override
  String extErrorNoSets(String app) {
    return 'Ninguna fila de esta exportación de $app es una serie con fecha, ejercicio y algo medido.';
  }

  @override
  String extErrorUnreadable(String app) {
    return 'No se pudo leer el archivo. Elige el archivo CSV exportado de $app.';
  }

  @override
  String get extErrorAgain => 'Elegir otro archivo';

  @override
  String get extErrorClose => 'Cerrar';

  @override
  String get extSaveFailed =>
      'No se pudieron importar los entrenos. No se cambió nada.';

  @override
  String get shareMenu => 'Más';

  @override
  String get shareAction => 'Compartir';

  @override
  String get shareRoutines => 'Compartir rutinas…';

  @override
  String get shareProgram => 'Compartir programa';

  @override
  String get shareImport => 'Importar un archivo de plan';

  @override
  String get shareChooseRoutines => '¿Qué rutinas?';

  @override
  String shareChooseButton(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Compartir $count rutinas',
      one: 'Compartir 1 rutina',
      zero: 'Elige rutinas',
    );
    return '$_temp0';
  }

  @override
  String get shareFailed => 'No se pudo compartir el archivo del plan';

  @override
  String shareImportTitle(String name) {
    return 'Importar «$name»';
  }

  @override
  String get shareImportTitlePlain => 'Importar este plan';

  @override
  String shareRoutineCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count rutinas',
      one: '1 rutina',
    );
    return '$_temp0';
  }

  @override
  String shareProgramCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count programas',
      one: '1 programa',
    );
    return '$_temp0';
  }

  @override
  String get shareImportBody =>
      'Una rutina o programa que ya tengas de este archivo se actualiza con él; el resto se añade. No cambia nada más y no llega ningún entreno.';

  @override
  String get shareImportButton => 'Importar';

  @override
  String shareImported(int added, int updated) {
    return 'Plan importado: $added añadidos, $updated actualizados';
  }

  @override
  String get shareNotAPlan => 'Este no es un archivo de plan de Sore Today';

  @override
  String get shareIsBackup =>
      'Esto es una copia de seguridad completa. Restáurala en Ajustes → Datos.';

  @override
  String get shareNewer =>
      'Este plan viene de una versión más nueva de la app. Actualiza antes la app.';

  @override
  String get shareDamaged =>
      'El archivo del plan está dañado y no se puede leer';

  @override
  String get shareReadFailed => 'No se pudo leer el archivo';

  @override
  String get shareCardTitle => 'Compartir entreno';

  @override
  String get shareCardSquare => 'Cuadrado';

  @override
  String get shareCardStory => 'Historia';

  @override
  String get shareCardLight => 'Claro';

  @override
  String get shareCardDark => 'Oscuro';

  @override
  String get shareCardHideWeights => 'Ocultar pesos';

  @override
  String get shareCardHideBodyWeight => 'Ocultar peso corporal';

  @override
  String get shareCardFailed => 'No se pudo compartir la imagen';

  @override
  String shareCardBodyWeight(String weight) {
    return 'Peso corporal $weight';
  }

  @override
  String shareCardSets(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count series',
      one: '1 serie',
    );
    return '$_temp0';
  }

  @override
  String shareCardMore(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '+$count ejercicios más',
      one: '+1 ejercicio más',
    );
    return '$_temp0';
  }

  @override
  String get shareCardImageLabel => 'Imagen del entreno';

  @override
  String get gymSettingsGroup => 'Gimnasio';

  @override
  String get gymSettingsTitle => 'Gimnasios y equipo';

  @override
  String get gymSettingsNone => 'Sin gimnasio: se ofrecen todos los ejercicios';

  @override
  String gymEquipmentCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count elementos de equipo',
      one: '1 elemento de equipo',
      zero: 'Solo peso corporal',
    );
    return '$_temp0';
  }

  @override
  String get gymListTitle => 'Gimnasios';

  @override
  String get gymListIntro =>
      'Marca lo que tiene tu gimnasio. Los ejercicios para los que no hay equipo no te estorbarán.';

  @override
  String get gymListEmptyTitle => 'Aún no hay gimnasio';

  @override
  String get gymListEmptyBody =>
      'Añade el lugar donde entrenas y marca su equipo.';

  @override
  String get gymAdd => 'Añadir gimnasio';

  @override
  String get gymActive => 'Entrenas aquí';

  @override
  String gymSetActive(String name) {
    return 'Entrenar en $name';
  }

  @override
  String get gymNone => 'Sin gimnasio';

  @override
  String get gymNoneHint => 'Se ofrecen todos los ejercicios';

  @override
  String get gymNew => 'Nuevo gimnasio';

  @override
  String get gymEdit => 'Editar gimnasio';

  @override
  String get gymName => 'Nombre';

  @override
  String get gymNameHint => 'Casa, centro deportivo…';

  @override
  String get gymDefaultName => 'Mi gimnasio';

  @override
  String get gymPresets => 'Partir de';

  @override
  String get gymPresetCommercial => 'Gimnasio grande';

  @override
  String get gymPresetCommercialHint => 'Todo';

  @override
  String get gymPresetHome => 'Gimnasio en casa';

  @override
  String get gymPresetHomeHint => 'Mancuernas y un banco';

  @override
  String get gymPresetBodyweight => 'Peso corporal';

  @override
  String get gymPresetBodyweightHint => 'Sin equipo';

  @override
  String get gymEquipment => 'Equipo';

  @override
  String gymSelectedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count seleccionados',
      one: '$count seleccionado',
      zero: 'Nada seleccionado',
    );
    return '$_temp0';
  }

  @override
  String get gymSummaryEmpty =>
      'Aún no hay nada seleccionado, así que solo encajan ejercicios con peso corporal. Marca abajo lo que tiene este gimnasio.';

  @override
  String gymSummaryShowAll(int count) {
    return 'Mostrar todo ($count)';
  }

  @override
  String get gymSummaryShowLess => 'Mostrar menos';

  @override
  String gymSummaryMore(int count) {
    return '+$count más';
  }

  @override
  String get gymGroupFreeWeights => 'Peso libre';

  @override
  String get gymGroupMachines => 'Máquinas y poleas';

  @override
  String get gymGroupBodyweight => 'Peso corporal';

  @override
  String get gymGroupAccessories => 'Accesorios';

  @override
  String gymGroupCount(int selected, int total) {
    return '$selected de $total';
  }

  @override
  String get gymSelectAll => 'Seleccionar todo';

  @override
  String get gymSelectNone => 'Borrar';

  @override
  String get gymCategoryFreeWeights => 'Peso libre';

  @override
  String get gymCategoryBenchesRacks => 'Bancos y racks';

  @override
  String get gymCategoryCable => 'Poleas';

  @override
  String get gymCategoryMachines => 'Máquinas';

  @override
  String get gymCategoryBandsSuspension => 'Bandas y suspensión';

  @override
  String get gymCategoryCardio => 'Cardio';

  @override
  String get gymCategoryAccessories => 'Accesorios';

  @override
  String get gymPresetHotel => 'Hotel';

  @override
  String get gymPresetHotelHint => 'Mancuernas ligeras y cardio';

  @override
  String get gymPresetOutdoors => 'Al aire libre';

  @override
  String get gymPresetOutdoorsHint => 'Barras en un parque';

  @override
  String get gymSearchHint => 'Buscar equipo';

  @override
  String gymSearchNone(String query) {
    return 'Ningún equipo coincide con «$query».';
  }

  @override
  String get gymWeights => 'Pesos';

  @override
  String get gymWeightsHint =>
      'Qué pesos tiene este gimnasio, para que las sugerencias se redondeen a ellos.';

  @override
  String get gymWeightDumbbells => 'Mancuernas';

  @override
  String get gymWeightKettlebells => 'Kettlebells';

  @override
  String get gymWeightPlates => 'Barra y discos';

  @override
  String get gymWeightStack => 'Placas de las máquinas';

  @override
  String get gymWeightsUsual => 'Juego habitual';

  @override
  String gymWeightsSummary(int count, String from, String to) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pesos',
      one: '1 peso',
    );
    return '$_temp0 · $from–$to';
  }

  @override
  String get gymWeightsPick => 'Toca los pesos que tiene este gimnasio.';

  @override
  String get gymWeightsUseUsual => 'Usar el juego habitual';

  @override
  String get gymWeightsDone => 'Listo';

  @override
  String get gymPlatesFromSettings => 'Como en Ajustes';

  @override
  String get gymPlatesOwn => 'Este gimnasio tiene su propia barra y discos';

  @override
  String get gymPlatesOwnHint =>
      'Si no, se usan las barras y los discos de Ajustes.';

  @override
  String get gymPlatesBar => 'Barra';

  @override
  String get gymPlatesSizes => 'Discos';

  @override
  String get gymStackFrom => 'El más ligero';

  @override
  String get gymStackTo => 'El más pesado';

  @override
  String get gymStackStep => 'Paso';

  @override
  String gymStackSummary(String from, String to, String step) {
    return '$from–$to, de $step en $step';
  }

  @override
  String get gymChipNone => 'Sin gimnasio';

  @override
  String gymChipLabel(String name) {
    return 'Entrenas en $name. Cambiar gimnasio';
  }

  @override
  String get gymSwitchTitle => '¿Dónde entrenas?';

  @override
  String get gymManage => 'Gestionar gimnasios';

  @override
  String get gymNote => 'Nota';

  @override
  String get gymNoteHint => 'Horario, lo que falta…';

  @override
  String get gymMore => 'Más';

  @override
  String get gymDuplicate => 'Duplicar';

  @override
  String gymCopyName(String name) {
    return '$name (copia)';
  }

  @override
  String get gymDelete => 'Eliminar gimnasio';

  @override
  String gymDeleteTitle(String name) {
    return '¿Eliminar $name?';
  }

  @override
  String get gymDeleteBody =>
      'Tus entrenos se conservan. Solo desaparecen el gimnasio y su lista de equipo.';

  @override
  String gymFilterOn(String name) {
    return 'Solo lo que permite $name';
  }

  @override
  String gymFilterHidden(int count, String name) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count más fuera de $name',
      one: '1 más fuera de $name',
    );
    return '$_temp0';
  }

  @override
  String get gymFilterShowAll => 'Mostrar todos los ejercicios';

  @override
  String gymMissing(String name, String equipment) {
    return 'En $name no hay: $equipment.';
  }

  @override
  String gymSuggested(String name) {
    return 'Posible en $name';
  }

  @override
  String get gymSuggestedAny => 'Mismo músculo';

  @override
  String get gymSuggestedNone =>
      'Aquí no se puede hacer nada para este músculo.';

  @override
  String get gymChooseFromLibrary => 'Elegir de la biblioteca';

  @override
  String get gymTrainedBefore => 'Entrenado';

  @override
  String get recTitle => 'Recuperación';

  @override
  String get recAllFresh => 'Todo está descansado';

  @override
  String get recAllFreshBody =>
      'Entrena y el mapa muestra qué necesita descanso.';

  @override
  String get recFront => 'Frontal';

  @override
  String get recBack => 'Posterior';

  @override
  String get recLegendTired => 'Cansado';

  @override
  String get recLegendFresh => 'Descansado';

  @override
  String get recFresh => 'Descansado';

  @override
  String recReadyIn(String time) {
    return 'descansado en $time';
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
  String get recUnderHour => 'menos de 1 h';

  @override
  String recPercent(int percent) {
    return '$percent %';
  }

  @override
  String get recReady => 'Listo para entrenar';

  @override
  String get recResting => 'Necesita descanso';

  @override
  String recCardFresh(String muscles) {
    return 'Descansado: $muscles';
  }

  @override
  String recCardTired(String muscles) {
    return 'Recuperándose: $muscles';
  }

  @override
  String get recOpenMap => 'Mapa de recuperación';

  @override
  String get recGenerate => 'Generar entreno';

  @override
  String get recGenerateHint =>
      'Según lo que está descansado y lo que tiene tu gimnasio';

  @override
  String get recHowTitle => 'Cómo se estima';

  @override
  String get recHowBody =>
      'Las series duras cansan del todo el músculo principal del ejercicio y en parte los que ayudan. Los músculos pequeños se recuperan en unos dos días; los grandes, en hasta cuatro.';

  @override
  String get genGym => 'Gimnasio';

  @override
  String get genGymNone => 'Sin gimnasio: todos los ejercicios';

  @override
  String get genManageGyms => 'Gestionar gimnasios';

  @override
  String get genMinutes => 'Tiempo';

  @override
  String get genFocusAuto => 'Auto';

  @override
  String get genFocusFullBody => 'Cuerpo completo';

  @override
  String get genFocusUpper => 'Tren superior';

  @override
  String get genFocusLower => 'Tren inferior';

  @override
  String get genFocusPush => 'Empuje';

  @override
  String get genFocusPull => 'Tracción';

  @override
  String get genFocusLegs => 'Piernas';

  @override
  String get genRirHint =>
      'Las series efectivas dicen cuántas reps dejar en reserva';

  @override
  String genAutoPicked(String focus) {
    return 'Elegido por Auto: $focus, lo más descansado hoy';
  }

  @override
  String genSets(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count series',
      one: '1 serie',
    );
    return '$_temp0';
  }

  @override
  String genAbout(int minutes) {
    return 'unos $minutes min';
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
      other: '$count calentamientos',
      one: '1 calentamiento',
    );
    return '$_temp0';
  }

  @override
  String get genReplace => 'Cambiar';

  @override
  String get genRemove => 'Quitar';

  @override
  String genReplaceTitle(String name) {
    return 'Cambiar $name';
  }

  @override
  String get genShuffle => 'Mezclar';

  @override
  String get genStart => 'Empezar entreno';

  @override
  String get genStartFailed => 'No se pudo empezar el entreno';

  @override
  String get genEmptyTitle => 'Nada que elegir';

  @override
  String get genEmptyBody =>
      'Este gimnasio no tiene equipo para este enfoque. Prueba con otro gimnasio o enfoque.';

  @override
  String genWorkoutName(String focus) {
    return '$focus · generado';
  }

  @override
  String get settingsGroupAppearance => 'Apariencia';

  @override
  String get settingsGroupUnits => 'Unidades';

  @override
  String get settingsGroupTimer => 'Temporizador de descanso';

  @override
  String get settingsGroupWorkout => 'Entreno';

  @override
  String get settingsGroupPlates => 'Calculadora de discos';

  @override
  String get settingsGroupProgram => 'Programa';

  @override
  String get settingsGroupData => 'Datos';

  @override
  String get settingsGroupAccount => 'Cuenta';

  @override
  String get settingsGroupAbout => 'Acerca de';

  @override
  String get settingsTheme => 'Tema';

  @override
  String get settingsThemeSystem => 'Sistema';

  @override
  String get settingsThemeLight => 'Claro';

  @override
  String get settingsThemeDark => 'Oscuro';

  @override
  String get settingsWeightUnit => 'Unidad de peso';

  @override
  String get settingsUnitKg => 'Kilogramos';

  @override
  String get settingsUnitLb => 'Libras';

  @override
  String get settingsUnitHint =>
      'Los pesos siempre se guardan en kilogramos y se convierten para mostrarlos, así que cambiar de unidad nunca altera tu registro.';

  @override
  String get settingsTimerEnabled => 'Temporizador de descanso';

  @override
  String get settingsTimerEnabledOn => 'Se inicia solo al registrar una serie.';

  @override
  String get settingsTimerEnabledOff => 'Desactivado. Nunca se inicia solo.';

  @override
  String get settingsTimerStyle => 'Aspecto';

  @override
  String get settingsTimerStyleNormal => 'Tarjeta';

  @override
  String get settingsTimerStyleMini => 'Mini';

  @override
  String get settingsTimerStyleAutomatic => 'Auto';

  @override
  String get settingsTimerStyleNormalHint =>
      'Una tarjeta completa en la parte inferior de la pantalla.';

  @override
  String get settingsTimerStyleMiniHint => 'Un círculo pequeño en la esquina.';

  @override
  String get settingsTimerStyleAutomaticHint =>
      'Una tarjeta que se reduce a un círculo a los 15 segundos.';

  @override
  String get settingsTimerBeep => 'Sonido';

  @override
  String get settingsTimerBeepOff => 'No';

  @override
  String get settingsTimerBeepEnd => 'Final';

  @override
  String get settingsTimerBeepLast5 => '5 s';

  @override
  String get settingsTimerBeepLast10 => '10 s';

  @override
  String get settingsTimerBeepOffHint => 'Sin sonido.';

  @override
  String get settingsTimerBeepEndHint =>
      'Un pitido cuando termina el descanso.';

  @override
  String get settingsTimerBeepLast5Hint =>
      'Pita durante los últimos 5 segundos y al final. Con el teléfono bloqueado solo suena el pitido final.';

  @override
  String get settingsTimerBeepLast10Hint =>
      'Pita durante los últimos 10 segundos y al final. Con el teléfono bloqueado solo suena el pitido final.';

  @override
  String get settingsTimerLockedSilent => 'Permitir notificaciones';

  @override
  String get settingsTimerLockedSilentHint =>
      'Las notificaciones están desactivadas, así que un descanso que termina con el teléfono bloqueado o la app en segundo plano no suena.';

  @override
  String get settingsTimerLowersAudio => 'Bajar el resto del audio';

  @override
  String get settingsTimerLowersAudioHint =>
      'Baja la música o los pódcast mientras pita el temporizador.';

  @override
  String get settingsTimerVibration => 'Vibración';

  @override
  String get settingsTimerVibrationHint => 'Vibra cuando termina el descanso.';

  @override
  String get settingsExtraSets => 'Series extra';

  @override
  String get settingsExtraSetsHint =>
      'Añade o quita series efectivas durante un entreno.';

  @override
  String get settingsProgressTips => 'Consejos de progreso';

  @override
  String get settingsProgressTipsHint =>
      'Sugerencias de peso y reps para series de calentamiento y efectivas.';

  @override
  String get settingsPlatesCalculator => 'Calculadora de discos';

  @override
  String get settingsPlatesCalculatorHint =>
      'Muestra qué discos cargar en cada lado.';

  @override
  String get settingsPlatesConfig => 'Barras y discos';

  @override
  String settingsPlatesSummary(String bar, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count discos',
      one: '1 disco',
    );
    return 'Barra de $bar · $_temp0';
  }

  @override
  String settingsPlatesUnitHint(String unit) {
    return 'Aquí todo está en $unit. La unidad se cambia en Ajustes.';
  }

  @override
  String get settingsPlatesGroupBars => 'Barras';

  @override
  String get settingsPlatesBarbell => 'Barra';

  @override
  String get settingsPlatesDumbbell => 'Mango de mancuerna';

  @override
  String get settingsPlatesDumbbellHint =>
      'El mango vacío de una mancuerna de discos.';

  @override
  String get settingsPlatesOtherBar => 'Otra barra';

  @override
  String get settingsPlatesOtherBarHint => 'Una barra EZ o una barra corta.';

  @override
  String get settingsPlatesGroupPlates => 'Discos';

  @override
  String get settingsPlatesListHint =>
      'Todos los tamaños de disco que puedes cargar. Toca uno para quitarlo.';

  @override
  String get settingsPlatesAdd => 'Añadir';

  @override
  String get settingsPlatesAddHint => 'Nuevo disco';

  @override
  String get settingsPlatesInvalid => 'Introduce un peso mayor que cero.';

  @override
  String get settingsPlatesDuplicate => 'Este disco ya está en la lista.';

  @override
  String settingsPlatesRemove(String plate) {
    return 'Quitar $plate';
  }

  @override
  String get settingsPlatesRestore => 'Restaurar valores iniciales';

  @override
  String get settingsShowSchedule => 'Calendario semanal';

  @override
  String get settingsShowScheduleHint =>
      'Muestra el calendario de días de entrenamiento y descanso con los días de una semana.';

  @override
  String get settingsDataExport => 'Exportar una copia de seguridad';

  @override
  String get settingsDataExportHint =>
      'Programas, ejercicios, entrenos, notas, ajustes y datos de salud en un solo archivo.';

  @override
  String get settingsAutoBackup => 'Copia de seguridad automática';

  @override
  String settingsAutoBackupOffHint(String store) {
    return 'Desactivada. Tras cada ejercicio y cada entreno que termines, actualiza un archivo de copia de seguridad en la carpeta que elijas. No incluye datos de salud, frecuencia cardíaca ni entrenos de $store; Exportar una copia de seguridad sí los tiene.';
  }

  @override
  String settingsAutoBackupOnHint(String folder, String store) {
    return 'Activada. Tras cada ejercicio y cada entreno que terminas, se actualiza el archivo de copia de seguridad en $folder. No incluye datos de salud, frecuencia cardíaca ni entrenos de $store.';
  }

  @override
  String settingsAutoBackupLastSaved(String folder, String store, String when) {
    return 'Activada. Tras cada ejercicio y cada entreno que terminas, se actualiza el archivo de copia de seguridad en $folder. No incluye datos de salud, frecuencia cardíaca ni entrenos de $store. Última: $when.';
  }

  @override
  String settingsAutoBackupFolderLost(String folder) {
    return 'Ya no se puede acceder a $folder. Toca para volver a elegir la carpeta.';
  }

  @override
  String settingsAutoBackupFailed(String folder) {
    return 'La última copia de seguridad en $folder no se guardó. Toca para reintentar.';
  }

  @override
  String get settingsAutoBackupSomeFolder => 'tu carpeta';

  @override
  String get settingsAutoBackupNow => 'Hacer copia ahora';

  @override
  String get settingsAutoBackupChangeFolder => 'Elegir otra carpeta';

  @override
  String get settingsAutoBackupTurnOff => 'Desactivar';

  @override
  String settingsAutoBackupTurnedOn(String folder) {
    return 'Las copias de seguridad se guardarán en $folder';
  }

  @override
  String settingsAutoBackupSaved(String folder) {
    return 'Copia de seguridad guardada en $folder';
  }

  @override
  String settingsAutoBackupNotSaved(String folder) {
    return 'No se pudo guardar la copia de seguridad en $folder';
  }

  @override
  String get settingsAutoBackupNoFolder => 'No se pudo abrir esa carpeta';

  @override
  String get settingsAutoBackupTurnedOff =>
      'Copia de seguridad automática desactivada';

  @override
  String get settingsDataExportCsv => 'Exportar CSV';

  @override
  String get settingsDataExportCsvHint =>
      'Entrenos, peso corporal, medidas y días de bienestar como archivos de hoja de cálculo.';

  @override
  String get settingsDataExportCsvEmpty => 'Aún no hay nada que exportar';

  @override
  String get settingsDataImport => 'Importar desde un archivo';

  @override
  String get settingsDataImportHint =>
      'Una copia de seguridad de Sore Today o una exportación de la app antigua SoreToday.';

  @override
  String get settingsDataDeleteHistory => 'Eliminar historial de entrenamiento';

  @override
  String get settingsDataDeleteHistoryHint =>
      'Quita todos los entrenos y las series registradas.';

  @override
  String get settingsDataDeleteEverything => 'Eliminar todo';

  @override
  String get settingsDataDeleteEverythingHint =>
      'Quita tus planes, entrenos, peso corporal, medidas y datos de Bienestar. Los ajustes se conservan.';

  @override
  String get settingsDataExportFailed => 'No se pudieron exportar tus datos';

  @override
  String get settingsDataImportNotRecognised =>
      'Este archivo no es ni una copia de seguridad de Sore Today ni una exportación de SoreToday';

  @override
  String get settingsDataImportNewer =>
      'Esta copia de seguridad viene de una versión más nueva de la app. Actualiza la app y vuelve a intentarlo.';

  @override
  String get settingsDataImportDamaged =>
      'Esta copia de seguridad está dañada y no se puede leer. No se cambió nada.';

  @override
  String get settingsDataImportFailed =>
      'No se pudo importar el archivo. No se cambió nada.';

  @override
  String get settingsDataImportDoneTitle => 'Importación terminada';

  @override
  String get settingsDataImportBackupBody =>
      'La copia de seguridad se añadió a lo que ya había aquí; lo que estaba en ambos ahora coincide con la copia.';

  @override
  String settingsDataImportLegacyBody(String program) {
    return '$program es ahora el programa que sigues.';
  }

  @override
  String get settingsDataResultPrograms => 'Programas';

  @override
  String get settingsDataResultExercises => 'Ejercicios';

  @override
  String get settingsDataResultWorkouts => 'Entrenos';

  @override
  String get settingsDataResultSets => 'Series';

  @override
  String get settingsDataResultNotes => 'Notas';

  @override
  String get settingsDataResultSettings => 'Ajustes recuperados';

  @override
  String settingsDataWarnings(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count cosas que revisar',
      one: '1 cosa que revisar',
    );
    return '$_temp0';
  }

  @override
  String get settingsDataDone => 'Listo';

  @override
  String get settingsDataHistoryDeleted =>
      'Historial de entrenamiento eliminado';

  @override
  String get settingsDataEverythingDeleted => 'Todos los datos eliminados';

  @override
  String get settingsDataDeleteFailed =>
      'No se pudo eliminar. No se cambió nada.';

  @override
  String get settingsDataDeleteHistoryTitle =>
      '¿Eliminar el historial de entrenamiento?';

  @override
  String get settingsDataDeleteHistoryBody =>
      'Todos los entrenos y series registradas desaparecerán para siempre. Tus programas, ejercicios, notas y ajustes se conservan.';

  @override
  String get settingsDataDeleteEverythingTitle => '¿Eliminar todo?';

  @override
  String get settingsDataDeleteEverythingBody =>
      'Programas, rutinas, ejercicios, entrenos, notas, gimnasios, peso corporal, medidas, fotos de progreso y datos de Bienestar desaparecerán para siempre. Solo se conservan tus ajustes. Exporta antes una copia de seguridad si quizá quieras recuperarlos; las fotos no van en ella.';

  @override
  String get settingsDataConfirmWord => 'ELIMINAR';

  @override
  String settingsDataConfirmPrompt(String word) {
    return 'Escribe $word para confirmar';
  }

  @override
  String get settingsDataConfirmCancel => 'Cancelar';

  @override
  String get settingsDataConfirmDelete => 'Eliminar para siempre';

  @override
  String get settingsAccountTitle => 'Inicio de sesión y sincronización';

  @override
  String get settingsAccountBody =>
      'Inicia sesión para tener tu entrenamiento a salvo e igual en todos los dispositivos. Sin cuenta, todo se queda en este teléfono.';

  @override
  String get settingsAccountApple => 'Iniciar sesión con Apple';

  @override
  String get settingsAccountGoogle => 'Iniciar sesión con Google';

  @override
  String get settingsAccountEmail => 'Iniciar sesión con correo';

  @override
  String get accountTermsNote =>
      'Al iniciar sesión aceptas las Condiciones de uso. La Política de privacidad dice qué se guarda y cómo eliminarlo.';

  @override
  String accountTermsNoteOther(String name) {
    return 'Al iniciar sesión aceptas las Condiciones de uso. $name lo gestiona otra persona, así que pregúntale cómo trata tus datos.';
  }

  @override
  String get accountSignedIn => 'Sesión iniciada';

  @override
  String get accountSyncNow => 'Sincronizar ahora';

  @override
  String get accountSyncing => 'Sincronizando…';

  @override
  String accountLastSynced(String time) {
    return 'Última sincronización: $time';
  }

  @override
  String get accountNeverSynced => 'Aún sin sincronizar';

  @override
  String get accountSyncOffline =>
      'Sin conexión. Los cambios esperan en este teléfono y se subirán después.';

  @override
  String get accountSyncSignedOut =>
      'La sesión caducó. Inicia sesión de nuevo para seguir sincronizando.';

  @override
  String get accountSyncServer =>
      'El servidor no aceptó los cambios. Se quedan en este teléfono; inténtalo más tarde.';

  @override
  String get accountSignOut => 'Cerrar sesión';

  @override
  String get accountSignOutTitle => '¿Cerrar sesión?';

  @override
  String get accountSignOutBody =>
      'Tus datos se quedan en este teléfono. Lo que cambies sin sesión se subirá cuando vuelvas a iniciarla.';

  @override
  String get accountDelete => 'Eliminar cuenta';

  @override
  String get accountDeleteTitle => '¿Eliminar tu cuenta?';

  @override
  String get accountDeleteBody =>
      'Tu cuenta y todo lo sincronizado con ella se eliminan del servidor para siempre. Lo que hay en este teléfono se queda aquí.';

  @override
  String get accountDeleteDone => 'Cuenta eliminada';

  @override
  String get accountSignInStaysTitle => 'Tus datos se eliminaron, tu acceso no';

  @override
  String accountSignInStaysOurs(String email) {
    return 'Todo lo de tu cuenta ha desaparecido. No se pudo eliminar el acceso con tu dirección de correo. Escribe a $email y lo eliminamos.';
  }

  @override
  String get accountSignInStaysOther =>
      'Todo lo de tu cuenta ha desaparecido. No se pudo eliminar el acceso con tu dirección de correo. Pide a quien gestiona este servidor que lo elimine.';

  @override
  String get accountDeleteFailed =>
      'No se pudo eliminar la cuenta. Inténtalo de nuevo cuando tengas conexión.';

  @override
  String get accountEmailHint => 'Correo';

  @override
  String get accountEmailSend => 'Enviar código';

  @override
  String accountEmailSent(String email) {
    return 'Enviamos un código a $email. Introdúcelo aquí o abre el enlace del correo en este teléfono.';
  }

  @override
  String get accountCodeHint => 'Código del correo';

  @override
  String get accountCodeVerify => 'Iniciar sesión';

  @override
  String get accountSignInWrongCode =>
      'Ese código no funcionó. Revísalo o pide uno nuevo.';

  @override
  String get accountSignInOffline =>
      'Sin conexión. Inténtalo de nuevo cuando tengas conexión.';

  @override
  String get accountSignInFailed =>
      'No se pudo iniciar sesión. Inténtalo de nuevo.';

  @override
  String get accountSwitchTitle =>
      'Este teléfono tiene los datos de otra cuenta';

  @override
  String get accountSwitchBody =>
      'El entrenamiento de este teléfono pertenece a la cuenta que tenía la sesión iniciada antes y no se mezcla con esta. Haz antes una copia de seguridad si quieres conservarlo y luego sustitúyelo por los datos de esta cuenta.';

  @override
  String get accountSwitchBackup => 'Hacer copia antes';

  @override
  String get accountSwitchReplace => 'Sustituir por esta cuenta';

  @override
  String get accountSwitchCancel => 'Cerrar sesión de nuevo';

  @override
  String get settingsAboutVersion => 'Versión';

  @override
  String settingsAboutVersionValue(String version, String build) {
    return '$version ($build)';
  }

  @override
  String get settingsAboutPrivacy => 'Política de privacidad';

  @override
  String get settingsAboutTerms => 'Condiciones de uso';

  @override
  String get settingsAboutSupport => 'Soporte';

  @override
  String get settingsAboutHealth => 'No es un dispositivo médico';

  @override
  String get settingsAboutHealthHint =>
      'La preparación, la recuperación y la edad biológica son estimaciones. Consulta a un médico antes de empezar a entrenar o si algo te duele.';

  @override
  String get settingsAboutLicences => 'Licencias';

  @override
  String get settingsAboutLicencesHint =>
      'Software de código abierto en esta app.';

  @override
  String get mediaPlay => 'Reproducir animación';

  @override
  String get mediaPause => 'Pausar animación';

  @override
  String get mediaShow => 'Mostrar el movimiento';

  @override
  String get mediaWrongPicture => '¿Imagen incorrecta?';

  @override
  String get mediaPictureChoose => 'Elegir el ejercicio correcto';

  @override
  String get mediaPictureNone => 'No mostrar imagen';

  @override
  String get tabToday => 'Hoy';

  @override
  String get tabWorkouts => 'Entrenos';

  @override
  String get quickEmpty => 'Vacío';

  @override
  String get quickSmart => 'Inteligente';

  @override
  String get quickCardio => 'Cardio';

  @override
  String get quickEmptyCaption => 'Añade sobre la marcha';

  @override
  String quickSmartCaption(String what, int minutes) {
    return '$what · $minutes min';
  }

  @override
  String get wkProgramTitle => 'Programa';

  @override
  String get wkAllPrograms => 'Todos los programas';

  @override
  String planWeek(String unit, int week) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'Ciclo',
      'other': 'Semana',
    });
    return '$_temp0 $week';
  }

  @override
  String wkWeekOf(String unit, int week, int weeks) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'Ciclo',
      'other': 'Semana',
    });
    return '$_temp0 $week de $weeks';
  }

  @override
  String wkDaysAWeek(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count días por semana',
      one: '1 día por semana',
    );
    return '$_temp0';
  }

  @override
  String wkCycleDone(String unit) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'Vuelta hecha',
      'other': 'Ciclo hecho',
    });
    return '$_temp0';
  }

  @override
  String get wkDayToday => 'Hoy';

  @override
  String get wkDayUpNext => 'A continuación';

  @override
  String get wkOpenProgram => 'Abrir programa';

  @override
  String get wkNoProgramTitle => 'Entrena con un programa';

  @override
  String get wkNoProgramBody =>
      'Un programa planifica tus semanas: qué días, qué ejercicios y con qué esfuerzo. Hoy te muestra entonces cada día.';

  @override
  String get wkRoutinesTitle => 'Mis rutinas';

  @override
  String wkSeeAll(int count) {
    return 'Ver todas ($count)';
  }

  @override
  String wkFolderLine(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Carpeta · $count rutinas',
      one: 'Carpeta · 1 rutina',
    );
    return '$_temp0';
  }

  @override
  String get wkNoRoutinesLine =>
      'Tus propios entrenos para empezar cualquier día.';

  @override
  String get wkPlansTitle => 'Partir de un plan';

  @override
  String get wkReadyMade => 'Planes prediseñados';

  @override
  String get wkReadyMadeSub => 'Programas y rutinas para añadir y hacer tuyos';

  @override
  String get wkImport => 'Importar';

  @override
  String get wkImportSub => 'Un archivo de plan, un programa o tu historial';

  @override
  String get wkNewProgramSub => 'Tus propias semanas y días, desde cero';

  @override
  String get wkImportPlanFile => 'Un archivo de plan';

  @override
  String get wkImportPlanFileSub =>
      'Rutinas o un programa que alguien compartió';

  @override
  String get wkImportProgram => 'Un programa o una exportación de SoreToday';

  @override
  String get wkImportProgramSub =>
      'Un archivo de programa, o todo lo de la app antigua';

  @override
  String get wkImportHistory => 'Historial de otra app';

  @override
  String get wkImportHistorySub => 'Hevy, Strong, FitNotes o Fitbod';

  @override
  String get wkSearch => 'Buscar';

  @override
  String get wkSearchHint => 'Rutinas y programas';

  @override
  String wkSearchNothing(String query) {
    return 'Nada coincide con «$query»';
  }

  @override
  String get wkActiveProgram => 'Lo sigues ahora';

  @override
  String get progressEmptyTitle => 'Tu progreso se ve aquí';

  @override
  String get progressEmptyBody =>
      'Los gráficos, récords, volumen muscular y recuperación se llenan a medida que entrenas. Registra arriba tu peso y medidas cuando quieras.';

  @override
  String get progressEmptyAction => 'Empezar tu primer entreno';

  @override
  String gymChipToday(String name) {
    return '$name · hoy';
  }

  @override
  String get gymTodayTitle => '¿Dónde entrenas hoy?';

  @override
  String get gymTodayYours => 'Tus gimnasios';

  @override
  String get gymTodayTravelling => 'Hoy de viaje';

  @override
  String gymUsualName(String name) {
    return '$name (habitual)';
  }

  @override
  String gymMakeUsual(String name) {
    return 'Hacer de $name tu gimnasio habitual';
  }

  @override
  String get gymTravelHotel => 'Gimnasio del hotel';

  @override
  String get gymTravelOutdoors => 'Parque o aire libre';

  @override
  String get gymTravelBodyweight => 'Sin equipo';

  @override
  String smartTodayMinutes(int minutes) {
    return '~$minutes min';
  }

  @override
  String get smartTodaySetProfile => 'Fija tu objetivo para que encaje mejor';

  @override
  String get smartTodayAdjust => 'Ajustar';

  @override
  String get todayPickDay => 'Elegir otro día';

  @override
  String todayPickDayTitle(String unit, int week) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'Ciclo',
      'other': 'Semana',
    });
    return '$_temp0 $week: elige un día';
  }

  @override
  String todayPickDayOption(String day, String status) {
    return '$day · $status';
  }

  @override
  String get todayModeProgram => 'Programa';

  @override
  String get todayModeRoutine => 'Rutina';

  @override
  String get todayModeSmart => 'Inteligente';

  @override
  String get todayNoProgramBody =>
      'Un programa planifica tus semanas: qué días, qué ejercicios y con qué esfuerzo. Elige uno prediseñado, o entrena con tus rutinas o un entreno inteligente.';

  @override
  String get todayEmptyWorkoutHint =>
      'Un entreno vacío empieza sin ejercicios: añádelos sobre la marcha.';

  @override
  String get glanceStrength => 'Fuerza';

  @override
  String glanceOf(int done, int total) {
    return '$done de $total';
  }

  @override
  String glanceDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'días',
      one: 'día',
    );
    return '$_temp0';
  }

  @override
  String get glanceMinutes => 'minutos';

  @override
  String get glanceRecovery => 'Recuperación';

  @override
  String get glanceFresh => 'Descansado';

  @override
  String get glanceAllReady => 'todos los músculos listos';

  @override
  String get glanceResting => 'aún recuperándose';

  @override
  String get tabProgress => 'Progreso';

  @override
  String get tabProfile => 'Perfil';

  @override
  String get workoutsHistory => 'Historial';

  @override
  String get exLinkLibrary => 'Vincular a un ejercicio de la biblioteca';

  @override
  String get exLinkedLibrary => 'Ejercicio de la biblioteca';

  @override
  String get exUnlinkLibrary => 'Desvincular';

  @override
  String get exLinkPickLibrary => 'Elige un ejercicio de la biblioteca';

  @override
  String get exHistoryAllWorkouts => 'Todos los entrenos';

  @override
  String get exHistoryOutsidePrograms => 'Fuera de un programa';

  @override
  String get exHistoryAllWeeks => 'Todas las semanas';

  @override
  String get exHistoryFilterTitle => 'Mostrar entrenos';

  @override
  String get exHistoryWeekTitle => 'Semana';

  @override
  String exHistoryWeek(int week) {
    return 'Semana $week';
  }

  @override
  String get libMuscleNeck => 'Cuello';

  @override
  String get libMuscleFrontDelts => 'Deltoides anterior';

  @override
  String get libMuscleObliques => 'Oblicuos';

  @override
  String get libMuscleSerratus => 'Serrato';

  @override
  String get libMuscleAbductors => 'Abductores';

  @override
  String get libMuscleHipFlexors => 'Flexores de la cadera';

  @override
  String get libRegionChest => 'Pecho';

  @override
  String get libRegionBack => 'Espalda';

  @override
  String get libRegionShoulders => 'Hombros';

  @override
  String get libRegionArms => 'Brazos';

  @override
  String get libRegionCore => 'Core';

  @override
  String get libRegionLegs => 'Piernas';

  @override
  String get libRegionCardio => 'Cardio';

  @override
  String get libRegionOther => 'Otros';

  @override
  String get libEqBodyweight => 'Peso corporal';

  @override
  String get libEqBarbell => 'Barra';

  @override
  String get libEqDumbbell => 'Mancuernas';

  @override
  String get libEqKettlebell => 'Kettlebell';

  @override
  String get libEqEzBar => 'Barra EZ';

  @override
  String get libEqTrapBar => 'Barra hexagonal';

  @override
  String get libEqCable => 'Polea';

  @override
  String get libEqMachine => 'Máquina';

  @override
  String get libEqSmithMachine => 'Máquina Smith';

  @override
  String get libEqSledMachine => 'Prensa / hack squat';

  @override
  String get libEqBand => 'Banda elástica';

  @override
  String get libEqPullUpBar => 'Barra de dominadas';

  @override
  String get libEqDipStation => 'Barras de fondos';

  @override
  String get libEqBench => 'Banco';

  @override
  String get libEqAddedWeight => 'Lastre';

  @override
  String get libEqStabilityBall => 'Fitball';

  @override
  String get libEqMedicineBall => 'Balón medicinal';

  @override
  String get libEqBosu => 'Bosu';

  @override
  String get libEqFoamRoller => 'Rodillo de espuma';

  @override
  String get libEqAbWheel => 'Rueda abdominal';

  @override
  String get libEqRope => 'Cuerda';

  @override
  String get libEqCardioMachine => 'Máquina de cardio';

  @override
  String get libEqOther => 'Otro';

  @override
  String get libSourceAll => 'Todos';

  @override
  String get libSourceUsed => 'Usados';

  @override
  String get libSourceMine => 'Míos';

  @override
  String get libSourceLibrary => 'Biblioteca';

  @override
  String get libFilterMuscle => 'Músculo';

  @override
  String get libFilterEquipment => 'Equipo';

  @override
  String get libFilterAllMuscles => 'Todos los músculos';

  @override
  String get libFilterAnyEquipment => 'Todo el equipo';

  @override
  String get libFilterClear => 'Borrar';

  @override
  String get libNoMuscle => 'Ninguno';

  @override
  String get libFieldSecondary => 'También trabaja';

  @override
  String get libChoose => 'Elegir';

  @override
  String get libDone => 'Listo';

  @override
  String get libSteps => 'Cómo se hace';

  @override
  String get libNoVideo => 'Aún no hay vídeo';

  @override
  String get libAddVideo => 'Añadir enlace de vídeo';

  @override
  String get libVideoLink => 'Enlace de vídeo';

  @override
  String get libVideoSheetBody =>
      'Pega un enlace de YouTube y el ejercicio tendrá su vista previa.';

  @override
  String get libVideoHint => 'https://youtu.be/…';

  @override
  String get libVideoRemove => 'Quitar enlace';

  @override
  String get libPickerTitle => 'Elegir ejercicio';

  @override
  String get libPickerRecent => 'Recientes';

  @override
  String get libPickerOther => 'Otros ejercicios';

  @override
  String get libPickerDetails => 'Detalles del ejercicio';

  @override
  String libShowResults(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Ver $count ejercicios',
      one: 'Ver 1 ejercicio',
      zero: 'Ningún ejercicio',
    );
    return '$_temp0';
  }

  @override
  String libFilterMuscleCount(int count) {
    return '$count músculos';
  }

  @override
  String libFilterEquipmentCount(int count) {
    return 'Equipo · $count';
  }

  @override
  String libStepCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pasos',
      one: '1 paso',
    );
    return '$_temp0';
  }

  @override
  String libPickerCreate(String name) {
    return 'Crear «$name»';
  }

  @override
  String get actionSave => 'Guardar';

  @override
  String get actionDelete => 'Eliminar';

  @override
  String get statRecord => 'Récord personal';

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
      other: '$count entrenos',
      one: '1 entreno',
    );
    return '$_temp0';
  }

  @override
  String get statToday => 'Hoy';

  @override
  String get statYesterday => 'Ayer';

  @override
  String statDaysAgo(int days) {
    return 'Hace $days días';
  }

  @override
  String statCycleWeek(int cycle, int week) {
    return 'Ciclo $cycle · Semana $week';
  }

  @override
  String get muscleChest => 'Pecho';

  @override
  String get muscleBack => 'Espalda';

  @override
  String get muscleLats => 'Dorsales';

  @override
  String get muscleMidBack => 'Espalda media';

  @override
  String get muscleLowerBack => 'Zona lumbar';

  @override
  String get muscleTraps => 'Trapecios';

  @override
  String get muscleShoulders => 'Hombros';

  @override
  String get muscleSideDelts => 'Deltoides lateral';

  @override
  String get muscleRearDelts => 'Deltoides posterior';

  @override
  String get muscleBiceps => 'Bíceps';

  @override
  String get muscleTriceps => 'Tríceps';

  @override
  String get muscleForearms => 'Antebrazos';

  @override
  String get muscleAbs => 'Abdominales';

  @override
  String get muscleGlutes => 'Glúteos';

  @override
  String get muscleQuads => 'Cuádriceps';

  @override
  String get muscleHamstrings => 'Isquiotibiales';

  @override
  String get muscleAdductors => 'Aductores';

  @override
  String get muscleCalves => 'Pantorrillas';

  @override
  String get muscleLegs => 'Piernas';

  @override
  String get muscleFullBody => 'Cuerpo completo';

  @override
  String get muscleCardio => 'Cardio';

  @override
  String get muscleWeakPoint => 'Punto débil';

  @override
  String get muscleOther => 'Otro';

  @override
  String get exSearchHint => 'Buscar ejercicios';

  @override
  String get exFilterUsed => 'Usados por mí';

  @override
  String get exGroupAlphabet => 'A–Z';

  @override
  String get exGroupMuscle => 'Músculo';

  @override
  String exCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ejercicios',
      one: '1 ejercicio',
    );
    return '$_temp0';
  }

  @override
  String get exNeverDone => 'Aún sin hacer';

  @override
  String get exOwn => 'Propio';

  @override
  String get exArchived => 'Eliminado';

  @override
  String get exAdd => 'Nuevo ejercicio';

  @override
  String get exEdit => 'Editar ejercicio';

  @override
  String get exDelete => 'Eliminar ejercicio';

  @override
  String get exFieldName => 'Nombre';

  @override
  String get exFieldNameHint => 'p. ej., Elevación en Y con polea';

  @override
  String get exFieldMuscle => 'Grupo muscular';

  @override
  String get exFieldPhoto => 'Foto';

  @override
  String get exPhotoChange => 'Cambiar';

  @override
  String get exPhotoRemove => 'Quitar';

  @override
  String get exPhotoNotSaved =>
      'El ejercicio se guardó, pero su foto no. Prueba a añadir la foto otra vez.';

  @override
  String get exPhotoShow => 'Mostrar la foto';

  @override
  String get exPhotoPrivacy =>
      'Se queda en este teléfono. No se sincroniza ni se incluye en las copias de seguridad y exportaciones de esta app.';

  @override
  String get exFieldVideo => 'Enlace de vídeo';

  @override
  String get exFieldVideoHint => 'Enlace de YouTube (opcional)';

  @override
  String get exFieldMeasure => 'Se mide por';

  @override
  String get exMeasureWeight => 'Peso × reps';

  @override
  String get exMeasureTime => 'Tiempo';

  @override
  String get exMeasureText => 'Texto';

  @override
  String get exMeasureWeightHelp => 'Peso y repeticiones.';

  @override
  String get exMeasureTimeHelp =>
      'Segundos en lugar de repeticiones, p. ej., una plancha.';

  @override
  String get exMeasureTextHelp =>
      'Una palabra en lugar de un peso, p. ej., el color de una banda.';

  @override
  String get exMeasureChoice => 'Lista';

  @override
  String get exMeasureChoiceHelp =>
      'Elige la carga de cada serie de tu propia lista, p. ej., colores de banda. Las reps siguen siendo números.';

  @override
  String get choiceValues => 'Valores, en orden';

  @override
  String get choiceLaterIs => 'Más abajo en la lista es';

  @override
  String get choiceHarder => 'Más difícil';

  @override
  String get choiceEasier => 'Más fácil';

  @override
  String get choiceAdd => 'Añadir valor';

  @override
  String get choiceNewHint => 'Nuevo valor, p. ej., Verde';

  @override
  String get choiceLabelHint => 'Nombre';

  @override
  String choiceRemove(String label) {
    return 'Quitar $label';
  }

  @override
  String choiceColour(String label) {
    return 'Color de $label';
  }

  @override
  String get choiceNoColour => 'Sin color';

  @override
  String get choiceEmpty => 'Añade los valores entre los que eliges, en orden.';

  @override
  String get choiceUseSaved => 'Usar una lista';

  @override
  String get choiceSave => 'Guardar lista';

  @override
  String get choiceSaveTitle => 'Guardar esta lista';

  @override
  String get choiceSaveBody =>
      'Las listas guardadas se pueden usar en cualquier plan. Cada plan conserva su propia copia.';

  @override
  String get choiceSaveName => 'Nombre de la lista';

  @override
  String choiceSaved(String name) {
    return 'Guardado como $name';
  }

  @override
  String get choiceBuiltIn => 'Incluidas';

  @override
  String get choiceYourLists => 'Tus listas';

  @override
  String get choiceResistanceBands => 'Bandas de resistencia (colores)';

  @override
  String get choiceAssistanceBands => 'Bandas de asistencia (colores)';

  @override
  String choiceListSummary(int count, String direction) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count valores',
      one: '1 valor',
    );
    return '$_temp0 · $direction';
  }

  @override
  String get choiceHarderDown => 'más difícil hacia abajo';

  @override
  String get choiceEasierDown => 'más fácil hacia abajo';

  @override
  String choiceDeleteSaved(String name) {
    return 'Eliminar $name';
  }

  @override
  String get choicePick => 'Elige un valor';

  @override
  String get choiceNoList =>
      'Este ejercicio aún no tiene lista. Añade valores en el plan.';

  @override
  String get choiceClear => 'Borrar';

  @override
  String choiceTip(int reps, String from, String value) {
    return '$reps reps con $from la última vez: prueba $value';
  }

  @override
  String get choiceRecordHardest => 'Valor más difícil';

  @override
  String get choiceRecordMostReps => 'Más reps por valor';

  @override
  String get choiceProgressHint =>
      'El valor más difícil de cada entreno; más arriba es más difícil.';

  @override
  String choiceRepsAt(int reps) {
    return '$reps reps';
  }

  @override
  String get exNameRequired => 'Ponle un nombre al ejercicio';

  @override
  String get exVideoInvalid => 'Esto no parece un enlace';

  @override
  String exDeleteTitle(String name) {
    return '¿Eliminar $name?';
  }

  @override
  String get exDeleteBody =>
      'Sale de la lista de ejercicios. Los entrenos en los que lo hiciste quedan como están.';

  @override
  String get exEmptyTitle => 'Aún no hay ejercicios';

  @override
  String get exEmptyBody => 'Importa un programa o añade un ejercicio propio.';

  @override
  String get exNoMatchTitle => 'No se encontró nada';

  @override
  String get exNoMatchBody => 'Prueba con otro nombre o borra los filtros.';

  @override
  String get exClearFilters => 'Borrar filtros';

  @override
  String get exWatchVideo => 'Ver vídeo';

  @override
  String get exOpenVideo => 'Abrir vídeo';

  @override
  String get exCoachNote => 'Del programa';

  @override
  String get exAlternatives => 'Alternativas';

  @override
  String get exNotes => 'Mis notas';

  @override
  String get exAddNote => 'Añadir nota';

  @override
  String get exEditNote => 'Editar nota';

  @override
  String get exNoteHint => 'Altura del asiento, agarre, qué vigilar…';

  @override
  String get exNoNotes =>
      'Guarda aquí tus ajustes de máquina, agarre e indicaciones para la próxima vez.';

  @override
  String get exNoteEdited => 'editada';

  @override
  String get exDeleteNote => 'Eliminar nota';

  @override
  String exShowAllNotes(int count) {
    return 'Mostrar todas ($count)';
  }

  @override
  String get exShowLess => 'Mostrar menos';

  @override
  String get exRecords => 'Récords';

  @override
  String get exRecordWeight => 'Más peso';

  @override
  String get exRecordOneRm => '1RM est.';

  @override
  String get exRecordReps => 'Más reps';

  @override
  String get exRecordVolume => 'Mejor volumen';

  @override
  String get exProgress => 'Progreso';

  @override
  String get exChartOneRm => '1RM est.';

  @override
  String get exChartTopSet => 'Mejor serie';

  @override
  String get exChartVolume => 'Volumen';

  @override
  String get exChartNeedsData =>
      'Entrénalo una vez más y aquí aparecerá una tendencia.';

  @override
  String get exChartNoData => 'Aún no hay pesos registrados.';

  @override
  String get exHistory => 'Historial';

  @override
  String get exNoHistoryTitle => 'Aún sin entrenar';

  @override
  String get exNoHistoryBody =>
      'Cuando registres este ejercicio, todas sus series aparecerán aquí.';

  @override
  String get histViewWorkouts => 'Entrenos';

  @override
  String get histViewCalendar => 'Calendario';

  @override
  String get histViewProgress => 'Progreso';

  @override
  String get histThisWeek => 'Esta semana';

  @override
  String get histThisMonth => 'Este mes';

  @override
  String get histTotal => 'Total';

  @override
  String histRecords(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count récords',
      one: '1 récord',
    );
    return '$_temp0';
  }

  @override
  String get histUnfinished => 'Sin terminar';

  @override
  String get histEmptyTitle => 'Aún no hay entrenos';

  @override
  String get histEmptyBody =>
      'Cada entreno que termines aparece aquí, con sus series, récords y tu progreso en el tiempo.';

  @override
  String get histEmptyImport => 'Importar entrenos anteriores';

  @override
  String get histNoWorkoutThatDay => 'No hay entrenos este día.';

  @override
  String get histPrevMonth => 'Mes anterior';

  @override
  String get histNextMonth => 'Mes siguiente';

  @override
  String get histTrainingDays => 'Días de entrenamiento';

  @override
  String get histPerWeek => 'Días por semana';

  @override
  String get histStreak => 'Racha de semanas';

  @override
  String get histExercisesTrained => 'Ejercicios';

  @override
  String get histWeeklyVolume => 'Volumen semanal';

  @override
  String get histWeeklyVolumeSub => 'Peso × reps, últimas 12 semanas';

  @override
  String get histConsistency => 'Constancia';

  @override
  String get histConsistencySub => 'Días de entrenamiento por semana';

  @override
  String histDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count días',
      one: '1 día',
    );
    return '$_temp0';
  }

  @override
  String get histMuscleSets => 'Series por grupo muscular';

  @override
  String get histRangeThisWeek => 'Esta semana';

  @override
  String get histRangeLastWeek => 'Semana pasada';

  @override
  String get histRangeFourWeeks => '4 semanas';

  @override
  String get histMuscleFourWeeksSub =>
      'Media por semana de las últimas cuatro semanas';

  @override
  String get histMuscleNone => 'No hay series en este periodo.';

  @override
  String get actTitle => 'Actividad';

  @override
  String get actWorkouts => 'Entrenos';

  @override
  String get actPerWeek => 'Por semana';

  @override
  String get actCurrentRun => 'Racha actual';

  @override
  String get actLongestRun => 'Racha más larga';

  @override
  String actWeeks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'semanas seguidas',
      one: 'semana seguida',
    );
    return '$_temp0';
  }

  @override
  String get actYearEmpty => 'No hay entrenos en este año.';

  @override
  String get actTapDay => 'Toca un día del mapa para ver sus entrenos.';

  @override
  String actDaySets(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count series efectivas',
      one: '1 serie efectiva',
    );
    return '$_temp0';
  }

  @override
  String get actOlderYear => 'Año anterior';

  @override
  String get actNewerYear => 'Año siguiente';

  @override
  String get actLegendHint => 'El color indica las series efectivas';

  @override
  String get actLegendFewer => 'Menos';

  @override
  String get actLegendMore => 'Más';

  @override
  String actCardYear(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count entrenos este año',
      one: '1 entreno este año',
    );
    return '$_temp0';
  }

  @override
  String actCardRun(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count semanas seguidas',
      one: '1 semana seguida',
      zero: 'Sin racha de semanas',
    );
    return '$_temp0';
  }

  @override
  String get volTitle => 'Volumen muscular';

  @override
  String get volRangeCustom => 'Personalizado';

  @override
  String get volAveragePerWeek => 'media por semana';

  @override
  String get volMuscles => 'Músculos';

  @override
  String get volSetsPerWeek => 'series por semana · frente a antes';

  @override
  String get volRangeHint =>
      'La franja clara marca 10–20 series por semana, donde se mueven muchos cuando quieren que un músculo crezca. Es una guía, no un veredicto: lo que te conviene depende de tu entrenamiento.';

  @override
  String get volNotTrained => 'Sin entrenar en este periodo';

  @override
  String get volHowTitle => 'Cómo se cuentan las series';

  @override
  String get volHowBody =>
      'Una serie efectiva cuenta como una serie para los músculos principales del ejercicio y como media para los que ayudan. Los drop sets y otras series que continúan la anterior cuentan la mitad; los calentamientos no cuentan. Una serie al fallo cuenta como cualquier otra.';

  @override
  String get volLegendUnit => 'series por semana';

  @override
  String volSourcesTotal(String sets) {
    return '$sets series en este periodo';
  }

  @override
  String get volSourcesNone => 'Nada entrenó este músculo en este periodo.';

  @override
  String get volSourcesExercises => 'Ejercicios';

  @override
  String get volSourcesWorkouts => 'Entrenos';

  @override
  String volSets(String sets) {
    return '$sets series';
  }

  @override
  String get volCardNone => 'Aún no hay series esta semana.';

  @override
  String volCardTop(String muscles) {
    return 'Esta semana: $muscles';
  }

  @override
  String get histDuration => 'Duración';

  @override
  String get histSetsLabel => 'Series';

  @override
  String get histVolume => 'Volumen';

  @override
  String get histRecordsLabel => 'Récords';

  @override
  String get histEditWorkout => 'Editar entreno';

  @override
  String get histDeleteWorkout => 'Eliminar entreno';

  @override
  String get histDeleteTitle => '¿Eliminar este entreno?';

  @override
  String histDeleteBody(int sets) {
    return 'También se eliminan todas las series registradas en él ($sets). No se puede deshacer.';
  }

  @override
  String get histNotFound => 'Este entreno ya no está aquí.';

  @override
  String get histNoteThatDay => 'Nota de ese día';

  @override
  String get histWorkoutDeleted => 'Entreno eliminado';

  @override
  String get tabExercises => 'Ejercicios';

  @override
  String get effortRir => 'RIR';

  @override
  String get effortRpe => 'RPE';

  @override
  String rpeTarget(String rpe) {
    return 'RPE $rpe';
  }

  @override
  String get editRpeTooltip => 'Esfuerzo objetivo (RPE)';

  @override
  String get editRpeNone => 'Sin RPE';

  @override
  String get editRpeNoneLong => 'Sin objetivo de RPE';

  @override
  String get editRpeFailure => 'RPE 10 · al fallo';

  @override
  String tipDeloadBannerRpe(String rpe) {
    return 'Descarga · RPE $rpe como máximo. Hoy, más ligero.';
  }

  @override
  String get genRpe => 'Objetivos de RPE';

  @override
  String get smartTitle => 'Entreno inteligente';

  @override
  String get smartTodayCard => '¿Qué entreno hoy?';

  @override
  String get smartTodayCardBody =>
      'Una sesión según tu gimnasio, objetivo y recuperación';

  @override
  String get smartChoice => 'Hoy';

  @override
  String get smartChoiceAuto => 'Recomendado';

  @override
  String get smartChoiceMuscles => 'Elegir músculos';

  @override
  String get smartMusclesTitle => 'Músculos que entrenar';

  @override
  String get smartMusclesDone => 'Listo';

  @override
  String get smartMusclesNone => 'Ninguno elegido';

  @override
  String smartMusclesMore(String names, int count) {
    return '$names +$count';
  }

  @override
  String smartWhyAuto(String day) {
    return 'Recomendado: $day. Músculos descansados a los que más les falta esta semana';
  }

  @override
  String smartWhySplit(String day) {
    return 'Tu día de $day';
  }

  @override
  String get smartWhyMuscles => 'Los músculos que elegiste';

  @override
  String smartTargetShort(int percent, int sets, int target) {
    return '$percent% · $sets/$target series';
  }

  @override
  String get smartTargetLegend =>
      '% recuperado · series efectivas de esta semana sobre el objetivo semanal';

  @override
  String smartEstimate(int minutes, int available) {
    return 'unos $minutes de $available min';
  }

  @override
  String get smartSupersets =>
      'Los ejercicios van en superseries para caber en el tiempo';

  @override
  String smartLoad(String weight, String unit) {
    return '$weight $unit';
  }

  @override
  String get smartLoadProgression => 'siguiente paso';

  @override
  String get smartLoadMax => 'según tu mejor serie';

  @override
  String get smartLoadRelated => 'según un ejercicio similar';

  @override
  String get smartLoadStarter => 'primera vez, empieza ligero';

  @override
  String smartFirstNote(String weight) {
    return 'Primera vez: empieza con unos $weight y busca un peso que te deje dos reps en reserva.';
  }

  @override
  String get smartActions => 'Opciones del ejercicio';

  @override
  String smartSupersetTag(String group) {
    return 'Superserie $group';
  }

  @override
  String get smartActionSets => 'Cambiar series';

  @override
  String get smartActionUp => 'Subir';

  @override
  String get smartActionDown => 'Bajar';

  @override
  String get smartActionLess => 'Recomendar menos';

  @override
  String get smartActionNever => 'No volver a recomendar';

  @override
  String get smartSetsTitle => 'Series efectivas';

  @override
  String get smartAdd => 'Añadir ejercicio';

  @override
  String get smartSaveRoutine => 'Guardar como rutina';

  @override
  String get smartSaved => 'Guardado en tus rutinas';

  @override
  String smartLessDone(String name) {
    return '$name saldrá con menos frecuencia';
  }

  @override
  String smartNeverDone(String name) {
    return '$name no se volverá a recomendar';
  }

  @override
  String get smartConditioning => 'Acondicionamiento';

  @override
  String smartConditioningLine(int minutes) {
    return '$minutes min de cardio para terminar';
  }

  @override
  String get smartCardioWarmUp => 'Cardio de calentamiento';

  @override
  String smartCardioWarmUpLine(int minutes) {
    return '$minutes min suaves antes de las pesas';
  }

  @override
  String get smartCardioZone2 => 'Bloque en zona 2';

  @override
  String smartCardioZone2Line(int minutes) {
    return '$minutes min suaves en zona 2 para terminar';
  }

  @override
  String get smartCardioAdd => 'Añadir cardio';

  @override
  String get smartCardioChoose => 'Cardio en este entreno';

  @override
  String get smartCardioAuto => 'Sugerido para tu objetivo';

  @override
  String get smartCardioAutoHint => 'Según tu objetivo y el tiempo que tienes';

  @override
  String get smartCardioWarmUpHint =>
      'Unos minutos suaves antes del primer ejercicio';

  @override
  String get smartCardioFinisherHint =>
      'Corto y duro tras las pesas; suave si las piernas están cansadas';

  @override
  String get smartCardioZone2Hint =>
      'De 15 a 20 minutos suaves para resistencia y pérdida de grasa';

  @override
  String get smartCardioNone => 'Sin cardio';

  @override
  String get smartAdaptedTitle =>
      'El día de hoy del programa, adaptado a este gimnasio';

  @override
  String smartAdaptedBody(String day, String program, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ejercicios cambiados',
      one: '1 ejercicio cambiado',
    );
    return '$day de $program: los mismos músculos y series, $_temp0 por lo que tiene este gimnasio.';
  }

  @override
  String smartAdaptedPaused(String day, String program) {
    return '$day de $program: tu programa está en pausa, así que el día se entrena como un entreno aparte.';
  }

  @override
  String smartAdaptedSwap(String from, String to) {
    return '$from → $to';
  }

  @override
  String get smartAdaptedStart => 'Empezar día adaptado';

  @override
  String get smartProfileHint =>
      'Fija tu objetivo y experiencia para mejores sesiones';

  @override
  String smartGoal(String goal) {
    return 'Objetivo: $goal';
  }

  @override
  String smartWorkoutName(String title) {
    return 'Inteligente · $title';
  }

  @override
  String get profileTitle => 'Perfil de entrenamiento';

  @override
  String get profileGoal => 'Objetivo';

  @override
  String get profileGoalLoseFat => 'Perder grasa';

  @override
  String get profileGoalGeneralFitness => 'Forma física general';

  @override
  String get profileGoalBuildMuscle => 'Ganar músculo';

  @override
  String get profileGoalGetStronger => 'Ganar fuerza';

  @override
  String get profileLevel => 'Experiencia';

  @override
  String get profileLevelBeginner => 'Principiante';

  @override
  String get profileLevelIntermediate => 'Intermedio';

  @override
  String get profileLevelAdvanced => 'Avanzado';

  @override
  String get profileDays => 'Días por semana';

  @override
  String get profileMinutes => 'Sesión habitual';

  @override
  String get profileSplit => 'División';

  @override
  String get profileSplitAuto => 'Auto';

  @override
  String get profileSplitFullBody => 'Cuerpo completo';

  @override
  String get profileSplitUpperLower => 'Torso / pierna';

  @override
  String get profileSplitPushPullLegs => 'Empuje / tracción / pierna';

  @override
  String profileSplitAutoHint(String split, int days) {
    return 'Con $days días por semana, Auto usa: $split';
  }

  @override
  String get profileRir => 'Esfuerzo objetivo en series efectivas';

  @override
  String get profileRirHint =>
      'Las series efectivas llevan un RIR (o RPE) objetivo. Los calentamientos, nunca.';

  @override
  String get profileVariety => 'Variedad de ejercicios';

  @override
  String get profileVarietyLow => 'Baja';

  @override
  String get profileVarietyMedium => 'Media';

  @override
  String get profileVarietyHigh => 'Alta';

  @override
  String get profileVarietyHint =>
      'Baja mantiene tus ejercicios habituales; alta los cambia de una sesión a otra';

  @override
  String get profileExercises => 'Preferencias de ejercicios';

  @override
  String get profileExercisesEmpty =>
      'Marca ejercicios desde el entreno inteligente: favorito, menos o nunca.';

  @override
  String get profilePrefFavorite => 'Favorito';

  @override
  String get profilePrefLess => 'Menos';

  @override
  String get profilePrefNever => 'Nunca';

  @override
  String get profilePrefClear => 'Sin preferencia';

  @override
  String get profileSettingsGroup => 'Entrenamiento';

  @override
  String profileSettingsSubtitle(String goal, int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days días',
      one: '1 día',
    );
    return '$goal · $_temp0 por semana';
  }

  @override
  String get settingsDistanceUnit => 'Unidad de distancia';

  @override
  String get settingsDistanceKm => 'Kilómetros (km)';

  @override
  String get settingsDistanceMi => 'Millas (mi)';

  @override
  String get settingsWeightStep => 'Paso de peso sugerido';

  @override
  String get settingsWeightStepUsual => 'Automático';

  @override
  String get settingsWeightStepHint =>
      'Los pesos sugeridos (calentamientos, progresión, entrenos inteligentes, el reloj) se redondean a este paso, así que con 1 kg nunca dirán 17,5 kg. Automático usa los pesos de tu gimnasio; si no, tus discos; si no, 2,5 kg (5 lb). Los pesos que lista tu gimnasio siguen teniendo prioridad. Siempre puedes escribir cualquier peso, y tu registro nunca cambia.';

  @override
  String get settingsDistanceHint =>
      'Las distancias siempre se guardan en metros. Hasta que elijas una unidad, sigue a tu unidad de peso.';

  @override
  String get settingsTrackEffort => 'Registrar esfuerzo (RIR/RPE)';

  @override
  String get settingsTrackEffortOn =>
      'Las series efectivas piden las reps en reserva cuando el plan fija un objetivo.';

  @override
  String get settingsTrackEffortOff =>
      'Sin columna, objetivos ni preguntas de esfuerzo, ni aquí ni en el reloj. El progreso va por reps y peso. El esfuerzo que registraste antes sigue guardado.';

  @override
  String get planEffortLabel => 'Registro de esfuerzo (RIR/RPE)';

  @override
  String get planEffortSetting => 'Como en Ajustes';

  @override
  String get planEffortOn => 'Sí';

  @override
  String get planEffortOff => 'No';

  @override
  String get planEffortSettingOnHelp =>
      'Sigue Ajustes, donde el registro de esfuerzo está activado.';

  @override
  String get planEffortSettingOffHelp =>
      'Sigue Ajustes, donde el registro de esfuerzo está desactivado.';

  @override
  String get planEffortOnHelp =>
      'Aquí las series efectivas muestran y piden el esfuerzo, digan lo que digan los Ajustes.';

  @override
  String get planEffortOffHelp =>
      'Aquí no hay objetivos ni preguntas de esfuerzo; el progreso va por reps y peso. Los objetivos ya fijados siguen guardados.';

  @override
  String get settingsEffortScale => 'Escala de esfuerzo';

  @override
  String get settingsEffortRir => 'RIR';

  @override
  String get settingsEffortRpe => 'RPE';

  @override
  String get settingsEffortHint =>
      'El RIR cuenta las reps que quedan en reserva; el RPE puntúa el esfuerzo sobre 10: el RPE es 10 menos el RIR, así que RIR 2 es RPE 8. Cambiar de escala solo afecta a cómo se muestra y se escribe el esfuerzo, nunca a tu registro.';

  @override
  String get columnTime => 'Tiempo';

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
  String get stopwatchStart => 'Iniciar cronómetro';

  @override
  String get stopwatchStop => 'Parar cronómetro';

  @override
  String get inputCardio => 'Cardio';

  @override
  String get inputDistance => 'Tiempo + distancia';

  @override
  String get exMeasureDistance => 'Tiempo y distancia';

  @override
  String get exMeasureDistanceHelp =>
      'Cardio como correr, pedalear o remar; el ritmo y la velocidad se calculan solos.';

  @override
  String get editCardioTimeHint => 'Tiempo, p. ej., 20:00';

  @override
  String editDistanceHint(String unit) {
    return 'Distancia ($unit)';
  }

  @override
  String get exRecordDistance => 'Más lejos';

  @override
  String get exRecordDuration => 'Más tiempo';

  @override
  String get exRecordPace => 'Mejor ritmo';

  @override
  String get exChartDistance => 'Distancia';

  @override
  String get exChartDuration => 'Tiempo';

  @override
  String get exChartPace => 'Ritmo';

  @override
  String get exChartNoCardio => 'Aún no hay tiempo ni distancia registrados.';

  @override
  String get summaryDistance => 'Distancia';

  @override
  String get summaryCardioTime => 'Tiempo de cardio';

  @override
  String get histDistance => 'Distancia';

  @override
  String get webToolsTitle => 'MCP y API';

  @override
  String get webToolsSubtitle =>
      'Conecta un asistente o crea una clave de API, en la web';

  @override
  String get webToolsFailed =>
      'La página web no se abrió. Inténtalo de nuevo cuando tengas conexión.';

  @override
  String get cardioTitle => 'Cardio';

  @override
  String get cardioTodayTitle => 'Cardio de hoy';

  @override
  String get cardioWeekTitle => 'Esta semana';

  @override
  String get cardioProgressTitle => 'Progreso de cardio';

  @override
  String get cardioStartSession => 'Empezar sesión';

  @override
  String get cardioOptional => 'Opcional';

  @override
  String get cardioSettingsTitle => 'Ajustes de cardio';

  @override
  String get cardioSettingsOpen => 'Ajustes de cardio';

  @override
  String cardioSessionTitle(String type, String modality) {
    return '$type · $modality';
  }

  @override
  String cardioMinutes(int minutes) {
    return '$minutes min';
  }

  @override
  String get cardioModRun => 'Correr al aire libre';

  @override
  String get cardioModTreadmill => 'Cinta de correr';

  @override
  String get cardioModRowing => 'Máquina de remo';

  @override
  String get cardioModBike => 'Bicicleta estática';

  @override
  String get cardioModAirBike => 'Air bike';

  @override
  String get cardioModElliptical => 'Elíptica';

  @override
  String get cardioModStairs => 'Escaladora';

  @override
  String get cardioModSkiErg => 'Ski erg';

  @override
  String get cardioModJumpRope => 'Saltar la cuerda';

  @override
  String get cardioModWalk => 'Caminar';

  @override
  String get cardioTypeEasy => 'Suave';

  @override
  String get cardioTypeLong => 'Larga';

  @override
  String get cardioTypeTempo => 'Tempo';

  @override
  String get cardioTypeIntervals => 'Intervalos';

  @override
  String get cardioTypeHills => 'Cuestas';

  @override
  String get cardioTypeHiit => 'HIIT';

  @override
  String get cardioTypeRecoveryWalk => 'Caminata de recuperación';

  @override
  String get cardioTypeRunWalk => 'Correr/caminar';

  @override
  String get cardioSegWarmup => 'Calentamiento';

  @override
  String get cardioSegSteady => 'Constante';

  @override
  String get cardioSegWork => 'Trabajo';

  @override
  String get cardioSegRecovery => 'Descanso';

  @override
  String get cardioSegCooldown => 'Vuelta a la calma';

  @override
  String get cardioSegRun => 'Correr';

  @override
  String get cardioSegWalk => 'Caminar';

  @override
  String cardioEffort(int effort) {
    return 'Esfuerzo $effort/10';
  }

  @override
  String cardioZone(int zone) {
    return 'Zona $zone';
  }

  @override
  String cardioIncline(String incline) {
    return '$incline % de inclinación';
  }

  @override
  String cardioRepeats(int count, String what) {
    return '$count × $what';
  }

  @override
  String get cardioWhyHard => 'Esta semana toca una sesión dura.';

  @override
  String get cardioWhyEasy => 'El trabajo aeróbico suave construye tu base.';

  @override
  String get cardioWhyLegs =>
      'Tus piernas siguen cansadas de las pesas, así que hoy es suave y las cuida.';

  @override
  String get cardioWhyBeforeKey =>
      'Se acerca una actividad importante, así que hoy es suave y cuida tus piernas.';

  @override
  String get cardioWhyPlanned => 'Está en tu plan para hoy.';

  @override
  String get cardioWhyAfterHard => 'Ayer fue duro, así que hoy es suave.';

  @override
  String get cardioWhyWeekDone =>
      'El cardio de esta semana está hecho. Esto es extra.';

  @override
  String get cardioWhyRunWalk =>
      'El siguiente paso de tu plan de correr/caminar.';

  @override
  String get cardioPacesOwn => 'Ritmos según tus resultados recientes';

  @override
  String get cardioPacesDefault =>
      'Ritmos de principiante hasta que registres una carrera';

  @override
  String get cardioByEffort =>
      'Guíate por el esfuerzo: registra una sesión con distancia para tener ritmos';

  @override
  String cardioWeekSessions(int done, int total) {
    return '$done de $total sesiones';
  }

  @override
  String cardioWeekMinutes(int done, int total) {
    return '$done de $total min';
  }

  @override
  String cardioWeekStreak(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count semanas seguidas antes de esta',
      one: '1 semana seguida antes de esta',
      zero: 'Primera semana',
    );
    return '$_temp0';
  }

  @override
  String get cardioMixHard => 'Duro';

  @override
  String get cardioMixEasy => 'Suave';

  @override
  String get cardioTrainOn => 'Entrenar en';

  @override
  String get cardioSuggested => 'Sugerido';

  @override
  String get cardioGoal => 'Objetivo';

  @override
  String get cardioGoalLoseFat => 'Perder grasa';

  @override
  String get cardioGoalFitness => 'Forma física general';

  @override
  String get cardioGoalMuscle => 'Ganar músculo';

  @override
  String get cardioGoalStrength => 'Ganar fuerza';

  @override
  String get cardioFocus => 'Correr';

  @override
  String get cardioFocusKeepFit => 'Mantenerme en forma';

  @override
  String get cardioFocusBeginner => 'Empezar a correr';

  @override
  String get cardioFocus5k => '5 km';

  @override
  String get cardioFocus10k => '10 km';

  @override
  String get cardioFavouriteAny => 'Cualquiera';

  @override
  String get cardioActivitiesIDo => 'Actividades que hago';

  @override
  String get cardioActivitiesIDoLine =>
      'Solo se sugieren y planifican estas. Puedes empezar cualquier otra a mano.';

  @override
  String get cardioActivitiesAll => 'Todas';

  @override
  String cardioActivitiesAllBut(String name) {
    return 'Todas menos $name';
  }

  @override
  String cardioActivitiesCount(int done, int all) {
    return '$done de $all';
  }

  @override
  String get cardioSettingsRowAll => 'Todas las actividades';

  @override
  String cardioSettingsRowCount(int done, int all) {
    return '$done de $all actividades';
  }

  @override
  String get cardioSave => 'Guardar';

  @override
  String cardioSegmentOf(int index, int total) {
    return 'Tramo $index de $total';
  }

  @override
  String cardioNextSegment(String what) {
    return 'Siguiente: $what';
  }

  @override
  String get cardioLastSegment => 'Último tramo';

  @override
  String get cardioTimerStart => 'Empezar';

  @override
  String get cardioTimerPause => 'Pausar';

  @override
  String get cardioTimerResume => 'Reanudar';

  @override
  String get cardioTimerNext => 'Siguiente';

  @override
  String get cardioTimerDone => 'Todos los tramos hechos';

  @override
  String cardioTimerLeft(String time) {
    return 'quedan $time';
  }

  @override
  String cardioTimerGo(String distance) {
    return 'Recorre $distance';
  }

  @override
  String get cardioDetails => 'Detalles';

  @override
  String get cardioDetailsTitle => 'Detalles del cardio';

  @override
  String get cardioDetailsFor => 'Para';

  @override
  String get cardioWholeSession => 'Toda la sesión';

  @override
  String cardioSegmentNumber(int index) {
    return 'Tramo $index';
  }

  @override
  String get cardioInclineField => 'Inclinación %';

  @override
  String get cardioLevelField => 'Nivel';

  @override
  String get cardioCadenceField => 'Cadencia';

  @override
  String get cardioStrokeRateField => 'Frecuencia de palada';

  @override
  String get cardioHeartRateField => 'Frecuencia cardíaca media';

  @override
  String get cardioCaloriesField => 'Calorías';

  @override
  String get cardioDetailsSaved => 'Detalles guardados';

  @override
  String get cardioStatsTime => 'Tiempo por semana';

  @override
  String get cardioStatsDistance => 'Distancia por semana';

  @override
  String get cardioStatsPace => 'Ritmo';

  @override
  String get cardioStatsBest => 'Mejores marcas';

  @override
  String get cardioStatsLongest => 'Más larga';

  @override
  String get cardioStatsFarthest => 'Más lejos';

  @override
  String get cardioStatsByModality => 'Por tipo';

  @override
  String cardioStatsSessions(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count sesiones',
      one: '1 sesión',
    );
    return '$_temp0';
  }

  @override
  String get cardioNoHistory => 'Aún no hay cardio';

  @override
  String get cardioNoHistoryBody =>
      'Haz la sesión de hoy y tu progreso aparecerá aquí.';

  @override
  String cardioHistoryCardLine(int minutes) {
    return '$minutes min de cardio esta semana';
  }

  @override
  String get cardioHistoryCardNone => 'Aún no hay cardio esta semana';

  @override
  String cardioDistanceLabel(String distance) {
    return '$distance';
  }

  @override
  String get cardioHalfMarathon => 'Media maratón';

  @override
  String get cardioStartFailed => 'No se pudo empezar la sesión';

  @override
  String get cardioModSwim => 'Nadar';

  @override
  String get cardioModCycle => 'Bici al aire libre';

  @override
  String get cardioModHike => 'Senderismo';

  @override
  String get cardioModOther => 'Otra actividad';

  @override
  String get cardioPacesDefaultSwim =>
      'Ritmos de principiante hasta que registres una sesión de natación';

  @override
  String get cardioElevationField => 'Desnivel positivo (m)';

  @override
  String get cardioPoolField => 'Largo de la piscina (m)';

  @override
  String get cardioLapsField => 'Largos';

  @override
  String get cardioStrokeField => 'Estilo';

  @override
  String get cardioEffortField => 'Esfuerzo (1–10)';

  @override
  String get cardioStrokeFreestyle => 'Crol';

  @override
  String get cardioStrokeBreaststroke => 'Braza';

  @override
  String get cardioStrokeBackstroke => 'Espalda';

  @override
  String get cardioStrokeButterfly => 'Mariposa';

  @override
  String get cardioStrokeMixed => 'Mixto';

  @override
  String get cardioLogSession => 'Registrar una sesión';

  @override
  String get cardioLogTitle => 'Registrar una sesión';

  @override
  String get cardioLogActivity => 'Actividad';

  @override
  String get cardioLogName => '¿Qué hiciste?';

  @override
  String get cardioLogNameHint => 'Fútbol, tenis, yoga, escalada…';

  @override
  String get cardioLogTime => 'Tiempo (minutos, o 1:05:00)';

  @override
  String cardioLogDistance(String unit) {
    return 'Distancia ($unit)';
  }

  @override
  String get cardioLogToday => 'Hoy';

  @override
  String get cardioLogYesterday => 'Ayer';

  @override
  String get cardioLogMissing => 'Introduce cuánto duró.';

  @override
  String get cardioLogNameMissing => 'Pon nombre a la actividad.';

  @override
  String cardioLogSaved(String name) {
    return 'Registrado: $name';
  }

  @override
  String get cardioLogFailed =>
      'No se pudo registrar la sesión. Inténtalo de nuevo.';

  @override
  String get tipDeloadBannerPlain => 'Descarga · hoy, más ligero.';

  @override
  String tipIntroBanner(String rir) {
    return 'Semana de introducción · RIR $rir o más. Quédate lejos del fallo.';
  }

  @override
  String tipIntroBannerRpe(String rpe) {
    return 'Semana de introducción · RPE $rpe como máximo. Quédate lejos del fallo.';
  }

  @override
  String get tipIntroBannerPlain =>
      'Semana de introducción · quédate lejos del fallo.';

  @override
  String get tipIntro => 'semana de introducción, sin subir';

  @override
  String rirAtLeast(String rir) {
    return 'RIR $rir+';
  }

  @override
  String rpeAtMost(String rpe) {
    return 'RPE ≤$rpe';
  }

  @override
  String get weekKindTitle => 'Tipo de semana';

  @override
  String get weekKindNormal => 'Normal';

  @override
  String get weekKindIntro => 'Introducción';

  @override
  String get weekKindDeload => 'Descarga';

  @override
  String get weekKindNormalHelp =>
      'Entrena según el esfuerzo objetivo del plan. Se sigue el progreso.';

  @override
  String get weekKindIntroHelp =>
      'Una primera semana fácil. Quédate bastante por debajo del esfuerzo objetivo; nada cuenta como fallado y los pesos no suben.';

  @override
  String get weekKindDeloadHelp =>
      'Una semana más ligera para recuperarte. Los pesos bajan; nada cuenta como fallado ni como un paso atrás.';

  @override
  String get weekKindLooksLighter =>
      'Los objetivos de esta semana son más ligeros que los de la anterior. ¿Es una descarga?';

  @override
  String weekKindThisWeek(String unit) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'Este ciclo',
      'other': 'Esta semana',
    });
    return '$_temp0';
  }

  @override
  String get historyIntroWeekNote =>
      'Hecho en una semana de introducción: no cuenta como progreso.';

  @override
  String get historyDeloadWeekNote =>
      'Hecho en una semana de descarga: no cuenta como progreso.';

  @override
  String weeklyProgressEasy(String kind) {
    return 'Semana: $kind';
  }

  @override
  String get editLoggedSet => 'Editar serie';

  @override
  String get gpsTrack => 'Registrar con GPS';

  @override
  String get gpsTrackWhy =>
      'Mide la distancia y dibuja tu ruta. Tu ubicación solo se lee mientras se graba esta sesión, y la ruta se queda en este teléfono.';

  @override
  String get gpsAskFailed =>
      'Se necesita acceso a la ubicación para registrar con GPS.';

  @override
  String get gpsDenied =>
      'El acceso a la ubicación está desactivado para Sore Today. Permítelo en Ajustes o registra la distancia a mano.';

  @override
  String get gpsReduced =>
      'La ubicación exacta está desactivada, así que la ruta saldría muy desviada. Actívala en Ajustes o registra la distancia a mano.';

  @override
  String get gpsServicesOff =>
      'La localización está desactivada en este teléfono. Actívala en Ajustes o registra la distancia a mano.';

  @override
  String get gpsNoBackground =>
      'Este teléfono no graba la ruta con la pantalla bloqueada. Mantén Sore Today abierta o registra la distancia a mano.';

  @override
  String get gpsLost =>
      'El GPS se detuvo: se desactivó el acceso a la ubicación. Registra el resto a mano.';

  @override
  String get gpsOpenSettings => 'Abrir Ajustes';

  @override
  String get gpsByHand => 'Registrar a mano';

  @override
  String get gpsAutoPause => 'Pausa automática al detenerte';

  @override
  String get gpsAutoPaused => 'En pausa automática';

  @override
  String get gpsWaiting => 'Esperando el GPS…';

  @override
  String get gpsWeak => 'Señal GPS débil';

  @override
  String get gpsOk => 'GPS';

  @override
  String get gpsDistance => 'Distancia';

  @override
  String get gpsMovingTime => 'Tiempo en movimiento';

  @override
  String get gpsPace => 'Ritmo';

  @override
  String get gpsAvgPace => 'Ritmo medio';

  @override
  String get gpsSpeed => 'Velocidad';

  @override
  String get gpsAvgSpeed => 'Velocidad media';

  @override
  String get gpsClimb => 'Desnivel';

  @override
  String gpsMeters(int meters) {
    return '$meters m';
  }

  @override
  String gpsToGo(String distance) {
    return 'faltan $distance';
  }

  @override
  String get gpsNotificationTitle => 'Grabando tu ruta';

  @override
  String get gpsNotificationText =>
      'Sore Today está usando el GPS para tu salida.';

  @override
  String get gpsRoute => 'Ruta';

  @override
  String get gpsSplits => 'Parciales';

  @override
  String gpsSplitKm(int number) {
    return 'Km $number';
  }

  @override
  String gpsSplitMile(int number) {
    return 'Milla $number';
  }

  @override
  String get gpsRoutesTitle => 'Rutas GPS';

  @override
  String gpsRoutesHint(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count rutas en este teléfono',
      one: '1 ruta en este teléfono',
      zero: 'No hay rutas en este teléfono',
    );
    return '$_temp0. Solo se sincronizan distancia, tiempo, desnivel y parciales.';
  }

  @override
  String get gpsDeleteRoutes => 'Eliminar todas las rutas';

  @override
  String get gpsDeleteRoutesBody =>
      'Los mapas de tus salidas se eliminan de este teléfono para siempre. Su distancia, tiempo, desnivel y parciales siguen en tu historial.';

  @override
  String get gpsRoutesInBackup => 'Incluir rutas en las copias de seguridad';

  @override
  String get gpsRoutesInBackupHint =>
      'Desactivado: la copia guarda distancia, tiempo, desnivel y parciales, no por dónde fuiste.';

  @override
  String get heartRateTitle => 'Frecuencia cardíaca';

  @override
  String get heartZonesTitle => 'Zonas de frecuencia cardíaca';

  @override
  String get heartZonesAutomatic => 'Automáticas';

  @override
  String get heartZonesManual => 'Propias';

  @override
  String get heartZonesUnknown => 'Aún no se conocen';

  @override
  String get heartZonesUnknownHint =>
      'Conecta Apple Health para tu frecuencia cardíaca en reposo y añade tu año de nacimiento o tu frecuencia cardíaca máxima.';

  @override
  String heartZonesZone2(String range) {
    return 'Zona 2: $range';
  }

  @override
  String heartZoneName(int zone) {
    return 'Zona $zone';
  }

  @override
  String get heartZonesFrom => 'Calculadas a partir de';

  @override
  String get heartZonesBirthYear => 'Año de nacimiento';

  @override
  String get heartZonesMax => 'Frecuencia cardíaca máxima';

  @override
  String get heartZonesMaxHint => 'Vacío: se estima por tu edad.';

  @override
  String get heartZonesOwn => 'Tus propias zonas';

  @override
  String get heartZonesOwnHint =>
      'Las pulsaciones por minuto más bajas de las zonas 2 a 5, p. ej., 133,146,159,172. Vacío: automáticas.';

  @override
  String get heartZoneAlerts => 'Avisos de zona en el Apple Watch';

  @override
  String get heartZoneAlertsHint =>
      'Un toque en la muñeca tras 20 segundos fuera de la zona objetivo de un tramo.';

  @override
  String get devicesTitle => 'Dispositivos';

  @override
  String get devicesSignalLive => 'Dispositivos: en vivo';

  @override
  String get devicesSignalTrouble => 'Dispositivos: no responden';

  @override
  String get devicesSignalOff => 'Dispositivos: sin conectar';

  @override
  String get devicesWatch => 'Apple Watch';

  @override
  String get devicesWatchUses => 'Tus series y el temporizador de descanso';

  @override
  String get devicesWatchUsesHeart =>
      'Tus series, el temporizador de descanso y la frecuencia cardíaca';

  @override
  String get devicesStrapUses => 'Frecuencia cardíaca';

  @override
  String get devicesStrapUsesWatch =>
      'Frecuencia cardíaca, también en tu reloj';

  @override
  String get devicesLive => 'En vivo';

  @override
  String get devicesNotResponding => 'No responde';

  @override
  String get devicesNotRespondingHint =>
      'La app del reloj está cerrada, o el reloj está fuera de alcance o no lo llevas en la muñeca. Lo que registres allí llegará cuando vuelva.';

  @override
  String get devicesNotOpen => 'Sin abrir';

  @override
  String get devicesNotOpenHint =>
      'Abre la app en tu reloj para seguir allí este entreno.';

  @override
  String get devicesConnecting => 'Conectando…';

  @override
  String get devicesNoHeartRate => 'Sin frecuencia cardíaca';

  @override
  String get devicesNoHeartRateHint =>
      'Conectado, pero no llegan latidos. Humedece los electrodos y comprueba que la banda quede ajustada.';

  @override
  String get devicesLost => 'Conexión perdida';

  @override
  String get devicesLostHint =>
      'Se reconecta sola. Mantén la banda puesta y cerca de tu teléfono.';

  @override
  String devicesBpm(int bpm) {
    return '$bpm ppm';
  }

  @override
  String devicesBattery(int percent) {
    return 'Batería $percent%';
  }

  @override
  String get devicesOpenOnWatch => 'Abrir en el reloj';

  @override
  String get devicesOpenAsked => 'Se pidió al reloj que abra el entreno.';

  @override
  String get devicesOpenFailed => 'No se pudo contactar con el reloj.';

  @override
  String get devicesStrapSettings => 'Ajustes de frecuencia cardíaca';

  @override
  String get watchLiveTitle => 'En vivo desde el Apple Watch';

  @override
  String get watchLiveWaiting => 'Esperando el Apple Watch…';

  @override
  String get watchLivePause => 'Pausar';

  @override
  String get watchLiveResume => 'Reanudar';

  @override
  String get watchLiveNext => 'Siguiente tramo';

  @override
  String get watchLiveEnd => 'Terminar';

  @override
  String watchLiveZone(int zone) {
    return 'ZONA $zone';
  }

  @override
  String watchLiveLeft(String amount) {
    return 'quedan $amount';
  }

  @override
  String watchLiveOf(int segment, int segments) {
    return '$segment de $segments';
  }

  @override
  String get watchLivePaused => 'En pausa';

  @override
  String get watchLiveEstimate => 'est.';

  @override
  String get cardioStatsZones => 'Tiempo en zonas de frecuencia cardíaca';

  @override
  String cardioStatsOnTarget(int percent) {
    return '$percent% del tiempo de zona planificado en el objetivo';
  }

  @override
  String get heartRateSourceTitle => 'Fuente de frecuencia cardíaca';

  @override
  String get heartRateSourceAutomatic => 'Automática';

  @override
  String get heartRateSourceWatch => 'Apple Watch';

  @override
  String get heartRateSourceStrap => 'Banda Bluetooth';

  @override
  String get heartRateSourceNone => 'Ninguna';

  @override
  String heartRateUsingStrap(String strap) {
    return 'Se usa $strap; el Apple Watch cuando no llevas la banda';
  }

  @override
  String get heartRateUsingWatch =>
      'Se usa el Apple Watch; una banda enlazada aquí tiene prioridad';

  @override
  String get heartRateUsingWatchOnly =>
      'Solo el Apple Watch, aunque lleves una banda';

  @override
  String heartRateUsingStrapOnly(String strap) {
    return 'Solo $strap; sin frecuencia cardíaca cuando no la llevas';
  }

  @override
  String get heartRateNoStrap => 'Enlaza una banda abajo';

  @override
  String get heartRateUsingNone =>
      'Sin frecuencia cardíaca durante los entrenos';

  @override
  String get strapTitle => 'Banda Bluetooth';

  @override
  String get strapForget => 'Olvidar';

  @override
  String get strapFind => 'Buscar una banda';

  @override
  String get strapFindHint =>
      'Polar, Garmin, Wahoo o cualquier banda de pecho estándar';

  @override
  String get strapConnected => 'Conectada';

  @override
  String get strapConnecting => 'Conectando…';

  @override
  String get strapDisconnected => 'Sin conectar';

  @override
  String get strapNotUsed => 'Sin usar';

  @override
  String get strapScanFailed =>
      'El Bluetooth está desactivado o no permitido para Sore Today';

  @override
  String get strapSearching => 'Buscando… ponte la banda para que se active';

  @override
  String get strapTapToPair => 'Toca tu banda para enlazarla';

  @override
  String strapSignal(int bars) {
    return 'Señal $bars/4';
  }

  @override
  String get watchConflictTitle => 'Entreno desde el Apple Watch';

  @override
  String watchConflictBody(String name) {
    return 'Tu reloj empezó $name mientras este teléfono tenía otro entreno abierto. ¿Conservar ambos entrenos o pasar las series del reloj al que está abierto aquí?';
  }

  @override
  String get watchConflictKeepBoth => 'Conservar ambos';

  @override
  String get watchConflictMerge => 'Combinar';

  @override
  String get cardioChooseActivity => 'Elegir actividad';

  @override
  String get cardioChooseActivityLine =>
      'Cualquier actividad, con objetivo o sin más';

  @override
  String cardioGroupAtGym(String gym) {
    return 'En $gym';
  }

  @override
  String get cardioGroupMachines => 'Máquinas';

  @override
  String get cardioGroupNoEquipment => 'Sin equipo';

  @override
  String get cardioGroupElsewhere => 'No en este gimnasio';

  @override
  String get cardioGroupSkipped => 'Fuera de tus actividades';

  @override
  String get cardioGroupElsewhereLine =>
      'Se ofrecen igual, para cuando estés en otro sitio';

  @override
  String get cardioGoalTitle => 'Objetivo';

  @override
  String get cardioGoalNone => 'Sin objetivo';

  @override
  String get cardioGoalTime => 'Tiempo';

  @override
  String get cardioGoalDistance => 'Distancia';

  @override
  String get cardioGoalNoneLine => 'Sigue hasta que la termines.';

  @override
  String get cardioGoalCustom => 'Personalizado';

  @override
  String get cardioGoalMinutesField => 'Minutos';

  @override
  String cardioGoalDistanceField(String unit) {
    return 'Distancia ($unit)';
  }

  @override
  String get cardioGoalInvalid => 'Introduce un número mayor que cero.';

  @override
  String get cardioGoalStart => 'Empezar';

  @override
  String get cardioGoalUnmeasuredLine =>
      'Aquí nada mide la distancia: termina cuando tu máquina la marque.';

  @override
  String cardioFreeName(String activity, String goal) {
    return '$activity · $goal';
  }

  @override
  String cardioGoalOf(String goal) {
    return 'Objetivo: $goal';
  }

  @override
  String get cardioGoalOpenLive => 'Sin objetivo: termina cuando quieras';

  @override
  String get cardioGoalReached => 'Objetivo alcanzado. Sigue o termina.';

  @override
  String get cardioGoalElapsed => 'Transcurrido';

  @override
  String get cardioTimerFinish => 'Terminar';

  @override
  String get cardioGoalDone =>
      'Sesión hecha. Termina el entreno para guardarla.';

  @override
  String get cardioSuggestedToday => 'Sugerido para hoy';

  @override
  String get cardioActivitiesTitle => 'Empezar una actividad';

  @override
  String get cardioActivitiesLine =>
      'Empieza sin más, fija un objetivo o déjate guiar por la app.';

  @override
  String get cardioMoreActivities => 'Más actividades';

  @override
  String get cardioFewerActivities => 'Menos actividades';

  @override
  String get cardioWayJustGo => 'Sin más';

  @override
  String get cardioWayGoal => 'Con objetivo';

  @override
  String get cardioWayGuided => 'Armar';

  @override
  String get cardioJustGoLine =>
      'Empieza ya. La app solo mide tu tiempo, distancia y frecuencia cardíaca.';

  @override
  String get cardioJustGoLineNoDistance =>
      'Empieza ya. La app solo mide tu tiempo y frecuencia cardíaca.';

  @override
  String get cardioGoalWayLine =>
      'Muestra lo que queda. Sin ritmo ni zona que mantener.';

  @override
  String get cardioGuidedShorter => 'Más corta';

  @override
  String get cardioGuidedLonger => 'Más larga';

  @override
  String get cardioIntentFatBurn => 'Quema de grasa';

  @override
  String get cardioIntentEndurance => 'Resistencia';

  @override
  String get cardioIntentTempo => 'Tempo';

  @override
  String get cardioIntentIntervals => 'Intervalos';

  @override
  String cardioRangeBpm(int low, int high) {
    return '$low–$high ppm';
  }

  @override
  String cardioRangeUpTo(int high) {
    return 'Hasta $high ppm';
  }

  @override
  String cardioRangeFrom(int low) {
    return 'Desde $low ppm';
  }

  @override
  String get cardioTalkFull => 'Puedes hablar con frases completas';

  @override
  String get cardioTalkShort => 'Puedes hablar con frases cortas';

  @override
  String get cardioTalkFew => 'Solo unas pocas palabras seguidas';

  @override
  String get cardioTalkNone => 'Demasiado duro para hablar';

  @override
  String get cardioRangeWordsNote =>
      'Sin una fuente de frecuencia cardíaca o sin tus zonas, cada rango se explica por cómo se siente.';

  @override
  String cardioGuidedName(String intent, int minutes) {
    return '$intent · $minutes min';
  }

  @override
  String get builderStartFrom => 'Partir de';

  @override
  String get builderTemplateCustom => 'Personalizado';

  @override
  String get builderBlocks => 'Bloques';

  @override
  String builderTotal(String time) {
    return 'Total $time';
  }

  @override
  String get builderAddBlock => 'Añadir bloque';

  @override
  String get builderIntervalSet => 'Serie de intervalos';

  @override
  String builderIntervalTitle(int rounds, String work, String rest) {
    return '$rounds × $work / $rest';
  }

  @override
  String get builderWork => 'Trabajo';

  @override
  String get builderRest => 'Descanso';

  @override
  String get builderRounds => 'Rondas';

  @override
  String get builderFewerRounds => 'Menos rondas';

  @override
  String get builderMoreRounds => 'Más rondas';

  @override
  String get builderRestAfterLast => 'Descanso tras la última ronda';

  @override
  String get builderByTime => 'Tiempo';

  @override
  String get builderByDistance => 'Distancia';

  @override
  String get builderTarget => 'Objetivo';

  @override
  String builderZone(int zone) {
    return 'Zona $zone';
  }

  @override
  String builderZones(int from, int to) {
    return 'Zonas $from–$to';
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
  String get builderDone => 'Listo';

  @override
  String get builderRemoveBlock => 'Quitar bloque';

  @override
  String builderBlockRemoved(String block) {
    return 'Quitado: $block';
  }

  @override
  String get builderReorder => 'Arrastra para reordenar';

  @override
  String get builderEmpty => 'Añade un bloque para armar la sesión.';

  @override
  String get builderSaveRoutine => 'Guardar como rutina';

  @override
  String builderRoutineSaved(String name) {
    return 'Guardado en rutinas: $name';
  }

  @override
  String get builderEditSession => 'Editar sesión';

  @override
  String get builderEditTitle => 'Sesión de cardio';

  @override
  String get builderReadinessLow =>
      'La preparación es baja hoy: están elegidas Quema de grasa y una sesión más corta. Puedes usar cualquier otra plantilla.';

  @override
  String get cardioTargetLabel => 'Mantente en';

  @override
  String get cardioTargetIn => 'En rango';

  @override
  String get cardioTargetBelow => 'Bajo el rango: aprieta';

  @override
  String get cardioTargetAbove => 'Sobre el rango: afloja';

  @override
  String get cardioTargetNoHeart => 'Aún sin frecuencia cardíaca';

  @override
  String cardioSegmentLeft(String time) {
    return 'quedan $time';
  }

  @override
  String get cardioStrokeNotSet => 'Sin fijar';

  @override
  String get cardioStrokeTitle => 'Estilo';

  @override
  String get cardioStatsActivity => 'Actividad';

  @override
  String summaryInRange(String intent, int inRange, int total) {
    return '$intent: $inRange de $total min en rango';
  }

  @override
  String get pgGoalEyebrow => 'Tu objetivo';

  @override
  String get pgGoalNone => 'Elige un objetivo';

  @override
  String get pgGoalNoneHint => 'Progreso pone primero lo que importa para él.';

  @override
  String get pgGoalHintBuildMuscle =>
      'Primero, los músculos que crecen y los que se estancan.';

  @override
  String get pgGoalHintGetStronger =>
      'Primero, tus ejercicios principales y cómo avanzan.';

  @override
  String get pgGoalHintLoseFat =>
      'Primero, el peso corporal y la fuerza conservada.';

  @override
  String get pgGoalHintGeneralFitness => 'Primero, la constancia y el cardio.';

  @override
  String get pgGoalChange => 'Cambiar';

  @override
  String get pgGoalPick => 'Elegir';

  @override
  String get pvOverview => 'General';

  @override
  String get pvHistory => 'Historial';

  @override
  String get pvFirstTitle => 'Tu progreso se ve aquí';

  @override
  String get pvFirstBody =>
      'Tras unos cuantos entrenos verás qué músculos crecen, cómo avanzan tus ejercicios clave y tus series semanales.';

  @override
  String get pvFirstAction => 'Empezar tu primer entreno';

  @override
  String get pvNotEnough => 'Aún faltan datos';

  @override
  String get pvNotEnoughMuscle =>
      'Un músculo aparece cuando sus ejercicios se hicieron en los dos últimos periodos de 4 semanas.';

  @override
  String get pvNotEnoughStrength =>
      'Tus ejercicios clave aparecen cuando cada uno se hizo unas cuantas veces en los dos últimos periodos de 4 semanas.';

  @override
  String get pvNotEnoughWeight =>
      'Pésate unas cuantas veces en dos semanas para ver hacia dónde va tu peso.';

  @override
  String get pvNotEnoughTraining =>
      'Entrena unas semanas más para comparar con las anteriores.';

  @override
  String get pvNothingRecent => 'Sin entrenos en 4 semanas';

  @override
  String get pvNothingRecentBody =>
      'Empieza uno y tus números siguen desde aquí.';

  @override
  String get pvMuscleGrowing => 'Estás creciendo';

  @override
  String pvMuscleGrowingBody(int up, int assessed) {
    return 'Más peso o reps en $up de $assessed músculos.';
  }

  @override
  String get pvMuscleHolding => 'Te mantienes';

  @override
  String pvMuscleHoldingBody(int up, int assessed) {
    return 'Subieron $up de $assessed músculos; la mayoría mantuvo sus números.';
  }

  @override
  String get pvMuscleSlipping => 'Algunos músculos bajaron';

  @override
  String pvMuscleSlippingBody(int down, int assessed) {
    return 'Bajaron $down de $assessed músculos. Fuerza muestra cuáles y por qué.';
  }

  @override
  String get pvStrengthUp => 'Estás ganando fuerza';

  @override
  String pvStrengthUpBody(String change) {
    return 'Tus ejercicios clave subieron $change frente a las 4 semanas anteriores.';
  }

  @override
  String get pvStrengthHolding => 'La fuerza se mantiene';

  @override
  String pvStrengthHoldingBody(String change) {
    return 'Tus ejercicios clave variaron $change, dentro de lo normal de un día a otro.';
  }

  @override
  String get pvStrengthDown => 'Tus ejercicios bajaron';

  @override
  String pvStrengthDownBody(String change) {
    return 'Tus ejercicios clave cambiaron $change frente a las 4 semanas anteriores.';
  }

  @override
  String get pvLosingKept => 'Pierdes peso y conservas la fuerza';

  @override
  String pvLosingKeptBody(String rate) {
    return '$rate por semana, y tus ejercicios clave se mantuvieron.';
  }

  @override
  String get pvLosingSlipping => 'Pierdes peso y bajan tus ejercicios';

  @override
  String pvLosingSlippingBody(String rate) {
    return '$rate por semana, pero tus ejercicios clave bajaron.';
  }

  @override
  String get pvLosing => 'Pierdes peso';

  @override
  String pvLosingBody(String rate) {
    return '$rate por semana. Tus ejercicios clave aparecerán aquí cuando haya unos cuantos.';
  }

  @override
  String get pvWeightHolding => 'El peso se mantiene';

  @override
  String get pvWeightGoingUp => 'El peso sube';

  @override
  String pvWeightRateBody(String rate) {
    return '$rate por semana en las últimas 4 semanas.';
  }

  @override
  String get pvTrainingMore => 'Entrenas más a menudo';

  @override
  String get pvTrainingSteady => 'Entrenas con constancia';

  @override
  String get pvTrainingLess => 'Entrenas menos a menudo';

  @override
  String get pvTrainingBody =>
      'Días de entrenamiento de las últimas 4 semanas frente a las 4 anteriores.';

  @override
  String pvFigWorkouts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'entrenos',
      one: 'entreno',
    );
    return '$_temp0';
  }

  @override
  String get pvFigHardSets => 'series duras';

  @override
  String pvFigRecords(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'récords',
      one: 'récord',
    );
    return '$_temp0';
  }

  @override
  String get pvFigBodyWeight => 'peso corporal';

  @override
  String get pvFigPerWeek => 'por semana';

  @override
  String get pvWeeklyTitle => 'Días de entrenamiento por semana';

  @override
  String get pvWeeklySub => 'Últimas 8 semanas';

  @override
  String pvWeeklyStreak(int count) {
    return 'Últimas 8 semanas · racha de $count semanas';
  }

  @override
  String get pvStrength => 'Fuerza';

  @override
  String pvMusclesUp(int up, int assessed) {
    return 'Suben $up de $assessed músculos';
  }

  @override
  String pvBestGain(String muscle, String change) {
    return 'Mayor avance: $muscle $change';
  }

  @override
  String pvMuscleWentDown(String muscle, String change) {
    return 'Bajó: $muscle $change.';
  }

  @override
  String get pvStrengthWindow => 'Últimas 4 semanas frente a las 4 anteriores';

  @override
  String get pvBody => 'Cuerpo';

  @override
  String get pvNoWeighIns => 'Aún no hay pesajes';

  @override
  String get pvNoWeighInsSub => 'Registra tu peso para ver su tendencia';

  @override
  String get pvLogWeight => 'Registrar peso';

  @override
  String pvRateAWeek(String rate) {
    return '$rate por semana';
  }

  @override
  String get pvRateUnknown => 'Unos pesajes más mostrarán la tendencia';

  @override
  String get pvCardio => 'Cardio';

  @override
  String pvCardioMinutes(int minutes) {
    return '$minutes min esta semana';
  }

  @override
  String get pvCardioNone => 'Sin cardio esta semana';

  @override
  String get pvCardioSub => 'Minutos por semana, últimas 8 semanas';

  @override
  String get pvMore => 'Más';

  @override
  String get pvRecovery => 'Recuperación';

  @override
  String get pvRecoverySub => 'Cuánto ha descansado cada músculo';

  @override
  String get pvRecords => 'Récords';

  @override
  String pvRecordsSub(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count en las últimas 4 semanas',
      one: '1 en las últimas 4 semanas',
      zero: 'Ninguno en las últimas 4 semanas',
    );
    return '$_temp0';
  }

  @override
  String get pvRecordsEmpty =>
      'Aún no hay récords. Aparecen aquí cuando una serie supera tu mejor marca.';

  @override
  String get recSearchHint => 'Buscar ejercicios';

  @override
  String get recLifts => 'Pesas';

  @override
  String get recCardio => 'Cardio';

  @override
  String recNoMatch(String query) {
    return 'Ningún récord coincide con «$query».';
  }

  @override
  String get pvExercises => 'Ejercicios';

  @override
  String get pvExercisesSub => 'Cada ejercicio y su historial';

  @override
  String get pvRange4w => '4 semanas';

  @override
  String get pvRange3m => '3 meses';

  @override
  String get pvRange1y => '1 año';

  @override
  String pvRangeWindow(String range) {
    return '$range frente al mismo periodo anterior';
  }

  @override
  String pvLiftsSubRange(String window) {
    return '1RM estimado, mejor de $window';
  }

  @override
  String get pgWindow => 'Últimas 4 semanas frente a las 4 anteriores';

  @override
  String get pgLastFourWeeks => 'Últimas 4 semanas';

  @override
  String get pgMuscleTitle => 'Progreso muscular';

  @override
  String get pgMuscleEmpty =>
      'Entrena los mismos ejercicios durante unas semanas para ver qué músculos progresan y cuáles se estancan.';

  @override
  String get pgMuscleGroupAttention => 'Requieren atención';

  @override
  String get pgMuscleGroupProgressing => 'Progresan';

  @override
  String get pgMuscleGroupHolding => 'Se mantienen';

  @override
  String get pgMuscleGroupNoData => 'Aún faltan datos';

  @override
  String get pgStatusProgressing => 'Progresa';

  @override
  String get pgStatusHolding => 'Se mantiene';

  @override
  String get pgStatusStagnating => 'Se estanca';

  @override
  String get pgStatusDeclining => 'Baja';

  @override
  String get pgStatusNoData => 'Faltan datos';

  @override
  String pgReasonLift(String exercise, String before, String after) {
    return '$exercise: $before → $after';
  }

  @override
  String pgReasonStagnating(String sets) {
    return 'Mismos números con $sets series por semana';
  }

  @override
  String pgReasonLessWork(String before, String after) {
    return 'La fuerza se mantuvo con menos series ($before → $after por semana)';
  }

  @override
  String pgReasonMixed(String up, String down) {
    return '$up suben, $down bajan';
  }

  @override
  String get pgReasonNotRecently => 'Sin entrenar en las últimas 4 semanas';

  @override
  String get pgReasonTooFew =>
      'Muy pocas sesiones del mismo ejercicio para comparar';

  @override
  String get pgReasonNoLoads => 'No hay pesos registrados para comparar';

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
      'Mejor serie de cada ejercicio, antes → ahora';

  @override
  String pgMuscleSheetSets(String before, String after) {
    return 'Series por semana: $before → $after';
  }

  @override
  String get pgMuscleSheetNote =>
      'Se compara por 1RM estimado, contando las reps en reserva si se registraron en todas las series. Quedan fuera los calentamientos, las semanas de descarga e introducción y los ejercicios hechos solo en uno de los dos periodos.';

  @override
  String get pgVolumeTitle => 'Series semanales por músculo';

  @override
  String get pgVolumeSub =>
      'Últimas 4 semanas · sombreado: las 10–20 series que muchos buscan';

  @override
  String get pgVolumeEmpty => 'Aún no hay series en las últimas 4 semanas.';

  @override
  String get pgLiftsTitle => 'Ejercicios clave';

  @override
  String get pgLiftsSub =>
      '1RM estimado, mejor de las últimas 4 semanas frente a las 4 anteriores';

  @override
  String get pgLiftsEmpty =>
      'Haz los mismos ejercicios durante unas semanas para ver cómo avanzan.';

  @override
  String get pgKeptTitle => 'Fuerza';

  @override
  String pgKeptYes(String change) {
    return 'Tus ejercicios clave se mantuvieron ($change)';
  }

  @override
  String pgKeptNo(String change) {
    return 'Tus ejercicios clave bajaron ($change)';
  }

  @override
  String get pgKeptEmpty =>
      'Registra los mismos ejercicios durante unas semanas para ver si tu fuerza se mantiene.';

  @override
  String get pgWeightTitle => 'Tendencia del peso corporal';

  @override
  String pgWeightRate(String amount) {
    return '$amount por semana';
  }

  @override
  String pgWeightBasis(int count, int days) {
    return '$count pesajes en $days días';
  }

  @override
  String pgWeightGoalWeeks(String goal, String left, int weeks) {
    return 'Objetivo $goal · faltan $left · unas $weeks semanas a este ritmo';
  }

  @override
  String pgWeightGoalAway(String goal, String left) {
    return 'Objetivo $goal · faltan $left · te alejas de él';
  }

  @override
  String get pgWeightGoalNone =>
      'Fija un peso objetivo para ver cuánto te falta.';

  @override
  String get pgWeightEmpty =>
      'Pésate al menos 3 veces en 10 días para ver tu ritmo.';

  @override
  String get pgFatTitle => 'Grasa corporal';

  @override
  String pgFatValue(String percent) {
    return '$percent%';
  }

  @override
  String pgFatChange(String change, String day) {
    return '$change puntos desde: $day';
  }

  @override
  String get pgFatOne => 'Una medida hasta ahora';

  @override
  String get pgLastThreeMonths => 'Últimos 3 meses';

  @override
  String pgWeightNoneRecent(String weight, String day) {
    return 'Sin pesajes en las últimas 4 semanas. Último: $weight, $day.';
  }

  @override
  String get pgFatOneRecent => 'Una lectura en los últimos 3 meses';

  @override
  String pgFatNoneRecent(String day) {
    return 'Última: $day; ninguna en los últimos 3 meses';
  }

  @override
  String get pgFatEmpty =>
      'Añade una medida de grasa corporal, o deja que llegue de Apple Health, para seguirla aquí.';

  @override
  String get cardioLiveHeartRate => 'Frecuencia cardíaca';

  @override
  String get cardioLiveBpm => 'PPM';

  @override
  String get cardioLiveTimeInZone => 'Tiempo en zona';

  @override
  String get cardioLiveAverage => 'Frecuencia cardíaca media';

  @override
  String get cardioLiveElapsed => 'Transcurrido';

  @override
  String get cardioLiveFinish => 'Terminar';

  @override
  String get cardioLiveOpen => 'Vista en vivo';

  @override
  String get cardioLiveMore => 'Distancia, ritmo y tramos';

  @override
  String get cardioLiveNoHeart => 'Esperando la frecuencia cardíaca';

  @override
  String cardioLiveSource(String source) {
    return 'Frecuencia cardíaca de $source';
  }

  @override
  String get cardioLiveZonesAssumed =>
      'Zonas a partir de una frecuencia cardíaca máxima estimada. Fija las tuyas en Ajustes.';

  @override
  String get cardioLiveDistance => 'Distancia';

  @override
  String get cardioLivePace => 'Ritmo';

  @override
  String get cardioLiveSegment => 'Tramo';

  @override
  String get cardioLiveTarget => 'Objetivo';

  @override
  String get cardioLiveNotStarted => 'Empieza la sesión para verla en vivo.';

  @override
  String cardioLiveZoneRange(int low, int high) {
    return '$low–$high ppm';
  }

  @override
  String get wpTitle => 'Tu semana';

  @override
  String get wpOpen => 'Ver tu semana';

  @override
  String get wpWelcomeTitle => 'Un plan para toda tu semana';

  @override
  String get wpWelcomeBody =>
      'Pesas, cardio y días de descanso repartidos para que las sesiones duras no choquen y cada músculo tenga tiempo de recuperarse.';

  @override
  String get wpWelcomeStrength =>
      'Pesas de tu programa, tus rutinas o entrenos inteligentes';

  @override
  String get wpWelcomeCardio =>
      'Cardio que encaja con tu objetivo, casi todo suave en zona 2';

  @override
  String get wpWelcomeRest => 'Días de descanso donde tu cuerpo los necesita';

  @override
  String get wpWelcomeStart => 'Planificar mi semana';

  @override
  String get wpSetupTitle => 'Configura tu semana';

  @override
  String get wpSetupGoal => '¿Para qué entrenas?';

  @override
  String get wpSetupDays => 'Días de pesas por semana';

  @override
  String get wpSetupRest => 'Dejar al menos un día de descanso';

  @override
  String get wpSetupRestHint =>
      'Desactívalo solo si quieres entrenar todos los días.';

  @override
  String get wpSetupDone => 'Mostrar mi semana';

  @override
  String get wpProposalNote =>
      'Este es un plan para el resto de la semana. Revísalo y luego úsalo. Puedes cambiar cualquier día después.';

  @override
  String get wpAccept => 'Usar este plan';

  @override
  String get wpRegenerate => 'Replanificar el resto';

  @override
  String get wpRegenerated => 'Resto de la semana replanificado';

  @override
  String get wpSettings => 'Ajustes del planificador';

  @override
  String get wpRestDay => 'Día de descanso';

  @override
  String wpSmartTitle(String focus) {
    return 'Entreno inteligente · $focus';
  }

  @override
  String get wpSmartAny => 'Entreno inteligente';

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
  String get wpStatusDone => 'Hecho';

  @override
  String get wpStatusMissed => 'No hecho';

  @override
  String get wpTotalsTitle => 'Esta semana';

  @override
  String get wpTotalsSessions => 'Sesiones';

  @override
  String get wpTotalsSets => 'Series de fuerza';

  @override
  String get wpTotalsCardio => 'Cardio';

  @override
  String get wpTotalsZones => 'Tiempo en zonas';

  @override
  String wpSetsDone(int sets) {
    return '$sets hechas';
  }

  @override
  String wpMinutesOf(int done, int planned) {
    return '$done de $planned min';
  }

  @override
  String wpZone2Planned(int minutes) {
    return '$minutes min de zona 2 planificados';
  }

  @override
  String wpZonesDone(int z1, int z2, int z3, int z4, int z5) {
    return 'Z1 $z1 · Z2 $z2 · Z3 $z3 · Z4 $z4 · Z5 $z5 min';
  }

  @override
  String get wpStart => 'Empezar';

  @override
  String get wpMove => 'Mover a otro día';

  @override
  String get wpSwap => 'Intercambiar con otro día';

  @override
  String get wpRemove => 'Quitar del plan';

  @override
  String get wpAddStrength => 'Añadir pesas';

  @override
  String get wpAddCardio => 'Añadir cardio suave';

  @override
  String get wpMoveTitle => 'Mover a';

  @override
  String get wpSwapTitle => 'Intercambiar con';

  @override
  String get wpRemoved => 'Quitado del plan';

  @override
  String get wpNothing => 'Nada planificado';

  @override
  String wpDidThis(String what) {
    return 'Entrenaste: $what';
  }

  @override
  String get wpDidLifting => 'pesas';

  @override
  String wpDidCardio(int minutes) {
    return '$minutes min de cardio';
  }

  @override
  String get wpTodayTitle => 'El plan de hoy';

  @override
  String get wpTodayRest =>
      'Hoy es día de descanso. La recuperación es parte del entrenamiento.';

  @override
  String get wpInviteTitle => 'Planifica toda tu semana';

  @override
  String get wpInviteBody =>
      'Fuerza, cardio y descanso en una vista, según tu objetivo.';

  @override
  String get wpEasyWeek => 'Semana suave de tu programa';

  @override
  String get wpReasonProgramSchedule => 'Tu programa entrena este día.';

  @override
  String get wpReasonProgramNext =>
      'Siguiente día de tu programa, separado del anterior.';

  @override
  String get wpReasonRoutinePlan =>
      'Tu plan semanal tiene esta rutina este día.';

  @override
  String get wpReasonSplitRotation =>
      'Siguiente día de tu división, lejos de los mismos músculos.';

  @override
  String get wpReasonEasyWeek =>
      'Una semana suave de tu programa: tómatela con calma.';

  @override
  String get wpReasonZone2Base =>
      'La zona 2 suave construye la base que tu objetivo necesita.';

  @override
  String get wpReasonZone2Support =>
      'Corto y suave: ayuda a recuperar sin restar a tus pesas.';

  @override
  String get wpReasonHardSession =>
      'Tu sesión dura, lejos de los días de pierna.';

  @override
  String get wpReasonLongSession =>
      'La sesión larga y suave de la semana, en un día sin pesas.';

  @override
  String get wpReasonRestAfterHard => 'Descanso tras un día duro.';

  @override
  String get wpReasonRestBeforeHard =>
      'Descanso para llegar con energía a mañana.';

  @override
  String get wpReasonRestDay =>
      'Descanso: la recuperación es parte del entrenamiento.';

  @override
  String get wpReasonAdded => 'Lo añadiste tú.';

  @override
  String get tsTodayEyebrow => 'Hoy';

  @override
  String get tsDoneTitle => 'Hecho por hoy';

  @override
  String get tsInProgressTitle => 'Entreno en curso';

  @override
  String get tsPartlyTitle => 'Parte de lo de hoy está hecha';

  @override
  String get tsPlannedTitle => 'Planificado para hoy';

  @override
  String get tsRestTitle => 'Hoy, día de descanso';

  @override
  String get tsRestBody => 'La recuperación es parte del entrenamiento.';

  @override
  String get tsNothingTitle => 'Hoy no hay nada planificado';

  @override
  String get tsNothingBody => 'Entrena si te apetece, o tómatelo con calma.';

  @override
  String get tsStillPlanned => 'Aún pendiente hoy';

  @override
  String tsMinutes(String title, int minutes) {
    return '$title · $minutes min';
  }

  @override
  String get tsSummary => 'Resumen';

  @override
  String get tsContinue => 'Continuar';

  @override
  String get tsStart => 'Empezar';

  @override
  String tsMissedYesterday(String what) {
    return 'Ayer quedó sin hacer: $what';
  }

  @override
  String get tsUpNext => 'A continuación';

  @override
  String tsUpNextWhen(String when) {
    return 'A continuación · $when';
  }

  @override
  String tsTomorrow(String weekday) {
    return 'Mañana · $weekday';
  }

  @override
  String tsInDays(String weekday, int days) {
    return '$weekday · en $days días';
  }

  @override
  String get tsInSequence => 'Lo siguiente en tu programa';

  @override
  String tsRestFirst(String when) {
    return '$when: día de descanso';
  }

  @override
  String get tsNotToday => 'No es para hoy. Puedes empezarlo antes si quieres.';

  @override
  String get tsStartEarly => 'Empezar antes';

  @override
  String get tsKindStrength => 'Fuerza';

  @override
  String get tsKindCardio => 'Cardio';

  @override
  String get tsKindRest => 'Descanso';

  @override
  String tsSpot(String unit, int week, int day, String name) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'Ciclo',
      'other': 'Semana',
    });
    return '$_temp0 $week · Día $day · $name';
  }

  @override
  String tsSpotNoWeek(int day, String name) {
    return 'Día $day · $name';
  }

  @override
  String tsSpotNoName(String unit, int week, int day) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'Ciclo',
      'other': 'Semana',
    });
    return '$_temp0 $week · Día $day';
  }

  @override
  String tsSpotDayOnly(int day) {
    return 'Día $day';
  }

  @override
  String get tsWorkout => 'Entreno';

  @override
  String get wpReasonYourPlan =>
      'Tu plan. El resto de la semana se planifica a su alrededor.';

  @override
  String get wpStatusSkipped => 'Omitido';

  @override
  String get paAdd => 'Planificar una actividad';

  @override
  String get paEditTitle => 'Editar tu plan';

  @override
  String get paWhat => 'Qué';

  @override
  String get paWhen => 'Cuándo';

  @override
  String get paToday => 'Hoy';

  @override
  String get paTomorrow => 'Mañana';

  @override
  String get paMore => 'Más actividades';

  @override
  String get paMoreTitle => 'Más actividades';

  @override
  String get paMoreCardio => 'Cardio';

  @override
  String get paMoreOther => 'Otras';

  @override
  String get paWhenTitle => 'Elige un día';

  @override
  String get paChange => 'Cambiar';

  @override
  String paDayRelative(String relative, String day) {
    return '$relative · $day';
  }

  @override
  String get paDistance => 'Distancia (km)';

  @override
  String get paDuration => 'Duración (min)';

  @override
  String paByItsBlocks(int minutes) {
    return '$minutes min, según sus bloques';
  }

  @override
  String get paRemoveBlocks => 'Quitar los bloques';

  @override
  String get paHowHard => 'Intensidad';

  @override
  String get paEasy => 'Suave';

  @override
  String get paModerate => 'Moderada';

  @override
  String get paHard => 'Dura';

  @override
  String get paName => 'Nombre (opcional)';

  @override
  String get paSave => 'Guardar';

  @override
  String get paRemove => 'Quitar';

  @override
  String get paTypeRun => 'Correr';

  @override
  String get paTypeRide => 'Bici';

  @override
  String get paTypeSwim => 'Nadar';

  @override
  String get paTypeHike => 'Senderismo';

  @override
  String get paTypeSport => 'Deporte';

  @override
  String get paTypeStrength => 'Sesión de fuerza';

  @override
  String get paTypeHardDay => 'Otro día duro';

  @override
  String get paTypeRest => 'Día de descanso';

  @override
  String paKm(String what, String km) {
    return '$what · $km km';
  }

  @override
  String paMin(String what, int minutes) {
    return '$what · $minutes min';
  }

  @override
  String get paDone => 'Hecho';

  @override
  String get paSkip => 'Omitir';

  @override
  String get paEdit => 'Editar';

  @override
  String get paNotYet => 'Aún no';

  @override
  String paLine(String effort, int minutes) {
    return '$effort · $minutes min';
  }

  @override
  String wpForecast(String legs, String upper) {
    return 'Piernas: $legs · Tren superior: $upper';
  }

  @override
  String get wpBandFresh => 'sin fatiga';

  @override
  String get wpBandRecovering => 'recuperándose';

  @override
  String get wpBandTired => 'con fatiga';

  @override
  String get ppTitle => 'Una sugerencia para tu programa';

  @override
  String ppSwap(
    String day,
    String title,
    String otherDay,
    String otherTitle,
    String what,
  ) {
    return 'Intercambiar $day $title con $otherDay $otherTitle: deja libres las 48 horas previas a «$what».';
  }

  @override
  String ppMove(String day, String title, String otherDay, String what) {
    return 'Mover $day $title a $otherDay: deja libres las 48 horas previas a «$what».';
  }

  @override
  String ppMilderLegs(String day, String title, String what, String when) {
    return 'Aligerar $day $title: una serie menos en cada ejercicio de pierna, cada una parada una rep más lejos del fallo. «$what»: $when.';
  }

  @override
  String ppMilderUpper(String day, String title, String what, String when) {
    return 'Aligerar $day $title: una serie menos en cada ejercicio de espalda y hombro, cada una parada una rep más lejos del fallo. «$what»: $when.';
  }

  @override
  String ppTaper(
    String day,
    String title,
    int percent,
    String what,
    String when,
  ) {
    return 'Aligerar $day $title antes de tu carrera: $percent% menos de series, mismos pesos. «$what»: $when.';
  }

  @override
  String get ppWhenToday => 'hoy';

  @override
  String get ppWhenTomorrow => 'mañana';

  @override
  String ppWhenOn(String weekday) {
    return 'el $weekday';
  }

  @override
  String ppWhenIn(int days) {
    return 'en $days días';
  }

  @override
  String get ppAccept => 'Aceptar';

  @override
  String get ppDecline => 'No, gracias';

  @override
  String get ppAccepted =>
      'Sugerencia aplicada. Tu programa conserva su propio calendario.';

  @override
  String get noticeUndo => 'Deshacer';

  @override
  String get noticeDismiss => 'Cerrar';

  @override
  String smTaper(String what, String when) {
    return 'Menos series antes de tu carrera: $what $when';
  }

  @override
  String get paMatters => '¿Es importante?';

  @override
  String get paImportanceRoutine => 'Habitual';

  @override
  String get paImportanceKey => 'Clave';

  @override
  String get paImportanceRace => 'Carrera';

  @override
  String get paImportanceRoutineHint =>
      'Parte de tu semana: el plan apenas se ajusta a su alrededor.';

  @override
  String get paImportanceKeyHint =>
      'Las 48 horas previas quedan libres de trabajo pesado para lo que carga.';

  @override
  String get paImportanceRaceHint =>
      'Como una clave, y tus pesas se aligeran en las dos semanas previas.';

  @override
  String paRepeat(String weekday) {
    return 'Cada $weekday';
  }

  @override
  String paChangeSeries(String weekday) {
    return 'Cambiarlo cada $weekday';
  }

  @override
  String get paRemoveOnce => 'Quitar solo este';

  @override
  String get paRemoveSeries => 'Quitar este y todos los siguientes';

  @override
  String get paHowOften => 'Con qué frecuencia';

  @override
  String get paOnce => 'Solo este día';

  @override
  String get paThisOne => 'Solo este';

  @override
  String get paLifting => 'Entreno';

  @override
  String get paLiftingFree => 'Entreno libre';

  @override
  String get paLiftingSmart => 'Entreno inteligente';

  @override
  String get paLiftingTitle => 'Qué entreno';

  @override
  String get paLiftingRoutines => 'Tus rutinas';

  @override
  String get wpPlanDay => 'Planificar este día';

  @override
  String wpPlanOn(String day) {
    return 'Planificar $day';
  }

  @override
  String wpDayOver(String weekday) {
    return 'Este día ya pasó. Planifica el próximo $weekday, una vez o cada semana.';
  }

  @override
  String get wpWeekThis => 'Esta semana';

  @override
  String get wpWeekNext => 'Semana próxima';

  @override
  String get wpWeekLast => 'Semana pasada';

  @override
  String wpWeekRange(String from, String to) {
    return '$from – $to';
  }

  @override
  String get wpWeekPrevious => 'Semana anterior';

  @override
  String get wpWeekFollowing => 'Semana siguiente';

  @override
  String get wpBackToThisWeek => 'Volver a esta semana';

  @override
  String get paWeekly => 'Semanal';

  @override
  String paImportanceLine(String importance, String rest) {
    return '$importance · $rest';
  }

  @override
  String get smAheadTitle => 'Próximamente';

  @override
  String get smAheadNone => 'Nada planificado para los próximos tres días.';

  @override
  String get smAheadUsed => 'El entreno de hoy lo tiene en cuenta.';

  @override
  String smReadinessHold(int score) {
    return 'Preparación $score: mismos pesos que la última vez';
  }

  @override
  String smReadinessLighter(int score) {
    return 'Preparación $score: menos series, sin añadir peso';
  }

  @override
  String smReadinessLighterCardio(int score) {
    return 'Preparación $score: menos series, sin añadir peso, cardio suave';
  }

  @override
  String get smReadinessHoldPlain => 'Mismos pesos que la última vez';

  @override
  String get smReadinessLighterPlain => 'Menos series, sin añadir peso';

  @override
  String get smReadinessLighterCardioPlain =>
      'Menos series, sin añadir peso, cardio suave';

  @override
  String get smReadinessHoldWhy => 'Pesos mantenidos, tu respuesta de hoy';

  @override
  String get smReadinessLighterWhy => 'Más ligero hoy, tu respuesta de hoy';

  @override
  String smWas(String value) {
    return '(antes $value)';
  }

  @override
  String smNamesAnd(String first, String last) {
    return '$first y $last';
  }

  @override
  String smHeldNote(String names) {
    return 'Pesos: la progresión pedía más en $names; hoy se quedan los de la última vez.';
  }

  @override
  String smLighterLegs(String what, String when) {
    return 'Más ligero en piernas: $what $when';
  }

  @override
  String smLighterUpper(String what, String when) {
    return 'Más ligero en el tren superior: $what $when';
  }

  @override
  String smEasyCardio(String what, String when) {
    return 'El cardio sigue suave: $what $when';
  }

  @override
  String smHarder(String when) {
    return 'Hoy un poco más: día de descanso $when';
  }

  @override
  String get smWhenTomorrow => 'mañana';

  @override
  String smWhenOn(String weekday) {
    return 'el $weekday';
  }

  @override
  String get smPlanAsUsual => 'Planificar como siempre';

  @override
  String get smFollowPlans => 'Tener en cuenta mis planes';

  @override
  String get dtToday => 'Hoy';

  @override
  String dtNextLifting(String what, String when) {
    return 'Siguiente: $what · $when';
  }

  @override
  String get dtTrainAgain => 'Volver a entrenar hoy';

  @override
  String get dtAgainTitle => 'Segunda sesión de hoy';

  @override
  String get dtAgainBody =>
      'Los músculos que ya entrenaste hoy ceden el paso a los demás, salvo que los elijas.';

  @override
  String dtBackToNext(String when) {
    return 'Planificarlo para $when';
  }

  @override
  String dtSessionLine(String name, int minutes) {
    return '$name · $minutes min';
  }

  @override
  String get dtInProgressBody => 'Termínalo antes de empezar otro.';

  @override
  String dtDoneLine(String what) {
    return '$what hoy';
  }

  @override
  String dtDoneLineFrom(String what, String store) {
    return '$what hoy, de $store';
  }

  @override
  String dtNextCardio(String when) {
    return 'Próximo cardio · $when';
  }

  @override
  String get dtEasyOnly =>
      'Solo opciones suaves: la sesión de hoy fue dura o larga.';

  @override
  String get smWhenToday => 'hoy';

  @override
  String smNoCardioBlock(String what, String when) {
    return 'Sin bloque de cardio: $what $when';
  }

  @override
  String get cardioWhyEasyAfterToday =>
      'Suave, tras una sesión dura o larga hoy mismo.';

  @override
  String get cardioWhyEasyForReadiness =>
      'Suave, porque la preparación es baja hoy.';

  @override
  String get daTodayInline => 'hoy';

  @override
  String daTomorrowInline(String weekday) {
    return 'mañana · $weekday';
  }

  @override
  String get daWhyNoLifting => 'Para hoy: aún no has hecho pesas hoy.';

  @override
  String get daWhyNoCardio => 'Para hoy: aún no hay cardio hoy.';

  @override
  String get daWhyPlanned => 'Para hoy: está en el plan de hoy.';

  @override
  String get daWhyWeekNeeds =>
      'Para hoy: si no, el cardio de esta semana no cabe en los días que quedan.';

  @override
  String daWhyLifted(String when, String what) {
    return 'Para $when: hoy ya entrenaste $what.';
  }

  @override
  String daWhyLiftedNoCardio(String when, String what) {
    return 'Para $when: hoy entrenaste $what y no hay cardio planificado para hoy.';
  }

  @override
  String daWhyCardioDone(String when, String what) {
    return 'Para $when: lo de hoy ($what) ya cubre el cardio de hoy.';
  }

  @override
  String daWhyCardioDoneFrom(String when, String what, String store) {
    return 'Para $when: lo de hoy ($what), de $store, ya cubre el cardio de hoy.';
  }

  @override
  String daWhyCardioCounts(String when, String what) {
    return 'Para $when: lo de hoy ($what) ya cuenta como el entrenamiento de hoy.';
  }

  @override
  String daWhyCardioCountsFrom(String when, String what, String store) {
    return 'Para $when: lo de hoy ($what), de $store, ya cuenta como el entrenamiento de hoy.';
  }

  @override
  String get daWhyInProgress =>
      'Hay un entreno en curso. Termínalo antes de empezar otro.';

  @override
  String daBasis(String parts) {
    return 'Según $parts.';
  }

  @override
  String daJoin2(String a, String b) {
    return '$a y $b';
  }

  @override
  String daJoin3(String a, String b, String c) {
    return '$a, $b y $c';
  }

  @override
  String get daPartToday => 'lo que entrenaste hoy';

  @override
  String daPartTodayHealth(String store) {
    return 'lo que entrenaste hoy ($store incluido)';
  }

  @override
  String get daPartRecovery => 'tu recuperación';

  @override
  String get daPartWeekPlan => 'tu plan semanal';

  @override
  String get daPartCardioGoal => 'tu objetivo semanal de cardio';

  @override
  String get daChangeWeekPlan => 'Plan semanal';

  @override
  String get daChangeProfile => 'Perfil de entrenamiento';

  @override
  String get daChangeCardio => 'Ajustes de cardio';

  @override
  String get daAddCardio => 'Añadir cardio hoy';

  @override
  String daSeeWorkout(String when) {
    return 'Ver el entreno para $when';
  }

  @override
  String daSeeSession(String when) {
    return 'Ver la sesión para $when';
  }

  @override
  String get daHideNext => 'Ocultarlo';

  @override
  String get daCaptionToday => 'Para hoy';

  @override
  String get daCaptionDone => 'Hecho hoy';

  @override
  String get daCaptionInProgress => 'En curso';

  @override
  String get anTitle => 'Revisión del plan';

  @override
  String get anOpen => 'Ver la revisión completa';

  @override
  String anCountOnTarget(int count) {
    return '$count en objetivo';
  }

  @override
  String anCountWorthALook(int count) {
    return '$count por mirar';
  }

  @override
  String anCountHoldingBack(int count) {
    return '$count te frenan';
  }

  @override
  String get anAllOnTarget => 'Todo está en objetivo.';

  @override
  String anCheckedFor(String goal, String level) {
    return 'Revisado para $goal · $level';
  }

  @override
  String get anChangeProfile => 'Cambiar objetivo';

  @override
  String get anEmpty => 'Añade ejercicios para ver qué tal es este plan.';

  @override
  String get anSessionNote =>
      'Esto es una sesión. Las revisiones semanales necesitan una semana entera: pon la rutina en tu plan semanal o en un programa para verlas.';

  @override
  String get anStatusOnTarget => 'En objetivo';

  @override
  String get anStatusWorthALook => 'Conviene mirarlo';

  @override
  String get anStatusHoldingBack => 'Te frena';

  @override
  String get anGuideline => 'Orientativo';

  @override
  String get anGuidelineNote =>
      'Una orientación, no una nota: la investigación no fija un estándar firme para esto.';

  @override
  String anInWeeks(String weeks) {
    return 'En las semanas $weeks';
  }

  @override
  String anInWeek(String week) {
    return 'En la semana $week';
  }

  @override
  String get anInEveryWeek => 'En todas las semanas';

  @override
  String anSets(num count, String value) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$value series',
      one: '$value serie',
    );
    return '$_temp0';
  }

  @override
  String anDays(num count, String value) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$value días',
      one: '$value día',
    );
    return '$_temp0';
  }

  @override
  String anMinutes(String minutes) {
    return '$minutes min';
  }

  @override
  String anNotClassified(String names) {
    return 'Aún sin clasificar por movimiento: $names. Cuentan para los músculos, no para los patrones ni el equilibrio.';
  }

  @override
  String get anCheckKeyLift => 'Ejercicios principales';

  @override
  String get anCheckMuscleVolume => 'Series semanales';

  @override
  String get anCheckMuscleFrequency => 'Días de entrenamiento por músculo';

  @override
  String get anCheckMovementPatterns => 'Patrones de movimiento';

  @override
  String get anCheckPushPull => 'Empuje y tracción';

  @override
  String get anCheckQuadHinge => 'Piernas: rodillas y cadera';

  @override
  String get anCheckRepRange => 'Rangos de reps';

  @override
  String get anCheckBackToBack => 'Días seguidos';

  @override
  String get anCheckSessionMuscle => 'Series por músculo y sesión';

  @override
  String get anCheckSessionWorkload => 'Tamaño de la sesión';

  @override
  String get anCheckSessionTime => 'Tiempo de la sesión';

  @override
  String get anCheckProgression => 'Progresión';

  @override
  String get anCheckDeload => 'Semanas más ligeras';

  @override
  String get anCheckEffort => 'Esfuerzo objetivo';

  @override
  String get anSectionFindings => 'Qué mirar';

  @override
  String get anSectionOnTarget => 'En objetivo';

  @override
  String get anSectionWeeks => 'Semanas';

  @override
  String get anWeeksHint =>
      'Series por semana en cada semana. Toca una para revisarla.';

  @override
  String anWeekShort(String week) {
    return 'S$week';
  }

  @override
  String get anWeekLighter => 'Más ligera';

  @override
  String anShowingWeek(String week) {
    return 'Semana $week';
  }

  @override
  String get anSectionVolume => 'Series semanales por músculo';

  @override
  String get anVolumeHint =>
      'Sombreado: el rango para tu objetivo. Toca un músculo para ver qué le suma.';

  @override
  String get anSectionGrid => 'Músculos por día';

  @override
  String get anGridHint =>
      'Series de cada músculo en cada día. Con contorno: duro dos días seguidos.';

  @override
  String get anSectionFigure => 'Series en el cuerpo';

  @override
  String get anSectionBalance => 'Equilibrio';

  @override
  String get anBalancePush => 'Empuje';

  @override
  String get anBalancePull => 'Tracción';

  @override
  String get anBalanceKnee => 'Rodillas';

  @override
  String get anBalanceHip => 'Cadera';

  @override
  String anBalanceRange(String min, String max, String first, String second) {
    return 'Orientativo: $second a $min–$max veces $first';
  }

  @override
  String get anSectionPatterns => 'Patrones de movimiento';

  @override
  String get anPatternMissing => 'Ninguno';

  @override
  String get anSectionReps => 'Rangos de reps';

  @override
  String get anRepsHeavy => 'Pesado 1–5';

  @override
  String get anRepsModerate => 'Moderado 6–12';

  @override
  String get anRepsLight => 'Ligero 13+';

  @override
  String get anSectionTime => 'Tiempo de la sesión';

  @override
  String anTimeBudget(String minutes) {
    return 'Tus sesiones: $minutes min';
  }

  @override
  String get anTimeNoBudget =>
      'Guarda tu perfil de entrenamiento para comparar las sesiones con tu tiempo.';

  @override
  String anDrillTarget(String min, String max) {
    return 'Rango para tu objetivo: $min–$max series por semana';
  }

  @override
  String anDrillEmpty(String muscle) {
    return 'Nada en este plan entrena: $muscle.';
  }

  @override
  String get anDrillHelper =>
      'Los músculos que ayudan cuentan parte de una serie.';

  @override
  String anDrillPerWeek(String sets) {
    return '$sets por semana';
  }

  @override
  String get anPatternSquat => 'Sentadilla';

  @override
  String get anPatternHinge => 'Bisagra de cadera';

  @override
  String get anPatternHorizontalPush => 'Empuje horizontal';

  @override
  String get anPatternVerticalPush => 'Empuje vertical';

  @override
  String get anPatternHorizontalPull => 'Remo';

  @override
  String get anPatternVerticalPull => 'Tracción vertical';

  @override
  String get anLiftSquat => 'Sentadilla';

  @override
  String get anLiftBench => 'Press de banca';

  @override
  String get anLiftDeadlift => 'Peso muerto';

  @override
  String get anLiftOverhead => 'Press militar';

  @override
  String anVolumeTitle(String muscle, String sets) {
    return '$muscle: $sets por semana';
  }

  @override
  String anVolumeLow(String min, String max) {
    return 'Por debajo de las $min–$max series por semana que convienen a tu objetivo. El crecimiento sube con las series semanales hasta más o menos ahí.';
  }

  @override
  String get anVolumeMissing => 'Nada en el plan lo entrena directamente.';

  @override
  String anVolumeHigh(String min, String max) {
    return 'Por encima de las $min–$max series por semana que convienen a tu objetivo. Más rara vez suma crecimiento y cuesta recuperación.';
  }

  @override
  String anFrequencyTitle(String muscle, String days) {
    return '$muscle: $days por semana';
  }

  @override
  String anFrequencyBody(String days) {
    return 'Repartidas en al menos $days por semana, las mismas series rinden más.';
  }

  @override
  String anSessionMuscleTitle(String muscle, String sets, String day) {
    return '$muscle: $sets, $day';
  }

  @override
  String anSessionMuscleBody(String sets) {
    return 'Pasadas $sets, más o menos, para un músculo en una sesión, añadir más aporta poco.';
  }

  @override
  String anBackToBackTitle(String muscle, String day, String nextDay) {
    return '$muscle: $day y $nextDay';
  }

  @override
  String anBackToBackSameTitle(String muscle, String day) {
    return '$muscle: $day, dos días seguidos';
  }

  @override
  String anBackToBackBody(String sets, String nextSets) {
    return '$sets y $nextSets en días seguidos le dejan poco tiempo para recuperarse.';
  }

  @override
  String anPatternTitle(String pattern) {
    return 'Falta: $pattern';
  }

  @override
  String get anPatternBody =>
      'Un plan que cubre los movimientos básicos entrena el cuerpo de forma equilibrada.';

  @override
  String anPushPullTitle(String push, String pull) {
    return 'Empuje $push · tracción $pull por semana';
  }

  @override
  String get anPushPullBody =>
      'Una orientación común es más o menos tanta tracción como empuje.';

  @override
  String anQuadHingeTitle(String quad, String hinge) {
    return 'Rodillas $quad · cadera $hinge por semana';
  }

  @override
  String get anQuadHingeBody =>
      'Una orientación común mantiene el trabajo de cadera (bisagras, curl femoral) cerca del de rodilla (sentadillas, zancadas, extensiones de pierna).';

  @override
  String anRepsHeavyTitle(String share) {
    return 'El $share% de las series son de 1–5 reps';
  }

  @override
  String get anRepsHeavyBody =>
      'Para tu objetivo, la mayoría de las series rinden mejor con 6 reps o más. Las series muy pesadas cuestan más recuperación para el mismo crecimiento.';

  @override
  String get anRepsNoHeavyTitle => 'Sin series pesadas en los grandes básicos';

  @override
  String anRepsFewHeavyTitle(String share) {
    return '$share% de series pesadas en los grandes básicos';
  }

  @override
  String get anRepsStrengthBody =>
      'La fuerza crece sobre todo practicando series pesadas de 1–5 reps en los ejercicios en los que quieres mejorar.';

  @override
  String anKeyLiftMissingTitle(String lift) {
    return 'Falta: $lift';
  }

  @override
  String get anKeyLiftMissingBody =>
      'Para ganar fuerza en un ejercicio, el plan tiene que practicarlo.';

  @override
  String anKeyLiftTitle(String lift, String sets, String days) {
    return '$lift: $sets en $days por semana';
  }

  @override
  String anKeyLiftBody(String sets, String days) {
    return 'La fuerza sube con cerca de $sets del ejercicio por semana, repartidas en $days o más.';
  }

  @override
  String anWorkloadTitle(String day, String sets) {
    return '$day: $sets';
  }

  @override
  String anWorkloadBody(String sets) {
    return 'Pasadas $sets, más o menos, en una sesión, la concentración y el esfuerzo decaen en las últimas.';
  }

  @override
  String anTimeTitle(String day, String minutes) {
    return '$day: unos $minutes';
  }

  @override
  String anTimeBody(String minutes) {
    return 'Más de los $minutes que tienes para una sesión.';
  }

  @override
  String get anProgressionTitle => 'Todas las semanas son iguales';

  @override
  String get anProgressionBody =>
      'Nada cambia de una semana a otra y no hay regla de progresión, así que el plan nunca dice cuándo añadir peso o reps.';

  @override
  String anDeloadMissingTitle(String weeks) {
    return '$weeks semanas sin una semana más ligera';
  }

  @override
  String get anDeloadMissingBody =>
      'Una semana más ligera de vez en cuando elimina la fatiga, y así las semanas duras siguen dando resultado.';

  @override
  String anDeloadHeavyTitle(String week) {
    return 'La semana $week apenas es más ligera';
  }

  @override
  String anDeloadHeavyBody(String share) {
    return 'Conserva el $share% de las series de una semana normal con el mismo esfuerzo.';
  }

  @override
  String get anEffortTitle => 'Sin esfuerzo objetivo';

  @override
  String get anEffortBody =>
      'Ninguna serie dice con qué esfuerzo ir, así que las semanas no pueden decir cuándo apretar y cuándo aflojar.';

  @override
  String get anOnTargetBody => 'Nada que cambiar aquí.';

  @override
  String anFixAddSets(String sets, String muscle) {
    return 'Añade cerca de $sets por semana. Músculo: $muscle.';
  }

  @override
  String anFixRemoveSets(String sets, String muscle) {
    return 'Quita cerca de $sets por semana. Músculo: $muscle.';
  }

  @override
  String anFixSpread(String muscle, String days) {
    return '$muscle: entrénalo $days por semana; pasa parte de sus series a otro día.';
  }

  @override
  String anFixMoveSets(String sets, String muscle, String day) {
    return '$muscle: mueve cerca de $sets a otro día. Ahora: $day.';
  }

  @override
  String anFixSpaceDays(String day, String nextDay, String muscle) {
    return 'Pon un día de descanso entre $day y $nextDay, o quita de uno de ellos este trabajo: $muscle.';
  }

  @override
  String anFixSpaceSameDay(String day, String muscle) {
    return 'Pon un día de descanso entre un $day y el siguiente, o quita de uno de ellos este trabajo: $muscle.';
  }

  @override
  String get anFixPatternSquat => 'Añade una sentadilla, prensa o zancada.';

  @override
  String get anFixPatternHinge =>
      'Añade un peso muerto rumano, hip thrust o extensión de espalda.';

  @override
  String get anFixPatternHorizontalPush =>
      'Añade un press de banca, flexiones o press de pecho.';

  @override
  String get anFixPatternVerticalPush => 'Añade un press militar.';

  @override
  String get anFixPatternHorizontalPull => 'Añade un remo.';

  @override
  String get anFixPatternVerticalPull => 'Añade dominadas o un jalón al pecho.';

  @override
  String anFixMorePull(String sets) {
    return 'Añade cerca de $sets de remos o jalones por semana.';
  }

  @override
  String anFixMorePush(String sets) {
    return 'Añade cerca de $sets de press o flexiones por semana.';
  }

  @override
  String anFixMoreKnee(String sets) {
    return 'Añade cerca de $sets de sentadillas, zancadas o extensiones de pierna por semana.';
  }

  @override
  String anFixMoreHip(String sets) {
    return 'Añade cerca de $sets de bisagras o curl femoral por semana.';
  }

  @override
  String get anFixModerateReps => 'Pasa algunas series a 6–12 reps.';

  @override
  String get anFixHeavyReps =>
      'Haz pesadas algunas series de los grandes básicos: 1–5 reps.';

  @override
  String get anFixLightReps =>
      'Añade algunas series más ligeras de 13–20 reps.';

  @override
  String anFixTrimSets(String sets, String day) {
    return '$day: recorta cerca de $sets o divídelo en dos días.';
  }

  @override
  String anFixTrimMinutes(String minutes, String day) {
    return '$day: recorta unos $minutes, con menos series o descansos más cortos.';
  }

  @override
  String get anFixLiftSquat => 'Añade una sentadilla o una variante cercana.';

  @override
  String get anFixLiftBench =>
      'Añade un press de banca o una variante cercana.';

  @override
  String get anFixLiftDeadlift =>
      'Añade un peso muerto o una variante cercana.';

  @override
  String get anFixLiftOverhead =>
      'Añade un press militar o una variante cercana.';

  @override
  String anFixLiftSets(String sets, String exercise) {
    return '$exercise: sube hasta cerca de $sets por semana.';
  }

  @override
  String anFixLiftDays(String exercise, String days) {
    return '$exercise: entrénalo $days por semana.';
  }

  @override
  String get anFixProgression =>
      'Fija una regla de progresión o haz las semanas siguientes un poco más duras.';

  @override
  String anFixDeload(String weeks) {
    return 'Planifica una semana más ligera cada $weeks semanas, más o menos.';
  }

  @override
  String anFixLightenDeload(String week) {
    return 'En la semana $week, recorta las series en torno a un tercio o para más lejos del fallo.';
  }

  @override
  String get anFixEffort =>
      'Fija reps en reserva en las principales series efectivas.';

  @override
  String get anSectionSessionVolume => 'Series por músculo';

  @override
  String get anSessionVolumeHint =>
      'Series de cada músculo en esta sesión. Sombreado: hasta donde más series en una sesión aportan poco.';

  @override
  String get anWeeksLegend => 'Las barras pálidas son semanas más ligeras.';

  @override
  String anDrillTitle(String muscle, String sets) {
    return '$muscle: $sets por semana';
  }

  @override
  String get choiceStepperHint => 'Desliza arriba o abajo para cambiar';

  @override
  String get choiceFilter => 'Filtro';

  @override
  String choiceFilterLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Filtro, $count activos',
      one: 'Filtro, 1 activo',
      zero: 'Filtro',
    );
    return '$_temp0';
  }

  @override
  String get choiceShowing => 'Mostrando';

  @override
  String get choiceReset => 'Restablecer';

  @override
  String get choicePrevious => 'Anterior';

  @override
  String get choiceNext => 'Siguiente';

  @override
  String get choiceRangeLightest => 'El más ligero';

  @override
  String get choiceRangeHeaviest => 'El más pesado';

  @override
  String get choiceRangeStep => 'Pasos de';

  @override
  String get choiceRangeAlsoHas => 'También tiene';

  @override
  String get choiceRangeAdd => 'Añadir un peso';

  @override
  String choiceRangeRemove(String weight) {
    return 'Quitar $weight';
  }

  @override
  String get gymWeightsRange => 'Rango';

  @override
  String get gymWeightsPickEach => 'Elegir uno a uno';

  @override
  String gymDumbbellPairs(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pares',
      one: '1 par',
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
  String get gymKettlebellHowMany => 'Cuántas de cada una';

  @override
  String gymWeightTimes(int count) {
    return '×$count';
  }

  @override
  String gymWeightCountOf(String weight) {
    return 'Cuántas de $weight';
  }

  @override
  String get puAvailable => 'Actualización disponible';

  @override
  String puVersions(String from, String to) {
    return 'Versión $from → $to';
  }

  @override
  String puVersionTo(String to) {
    return 'Versión $to';
  }

  @override
  String puTitle(String program) {
    return 'Actualizar $program';
  }

  @override
  String get puStays =>
      'Los entrenos registrados, tus notas y los vídeos que pusiste se conservan. Los ejercicios que cambiaste se conservan y reciben las nuevas series.';

  @override
  String get puStaysEdited =>
      'Tus propios cambios en este plan se conservan. También los entrenos registrados, tus notas y los vídeos que pusiste. Los ejercicios que cambiaste se conservan y reciben las nuevas series.';

  @override
  String get puLosesEdits =>
      'Tu copia y la versión nueva no se pueden combinar. Actualizar sustituye tus propios cambios en el plan. Se conservan los entrenos registrados, tus notas, los vídeos que pusiste y los cambios de ejercicios que siguen en el plan.';

  @override
  String get puOwn => 'No está en la versión nueva';

  @override
  String get puOwnHint => 'Los ejercicios marcados se quedan en tu plan.';

  @override
  String get puChanges => 'Qué cambia';

  @override
  String get puChangesHint => 'Desmarca un ejercicio para dejarlo como está.';

  @override
  String get puNoChanges => 'Ningún ejercicio, serie o nota es distinto.';

  @override
  String get puUpdate => 'Actualizar programa';

  @override
  String get puReplace => 'Sustituir mi versión';

  @override
  String get puReplaceTitle => '¿Sustituir tu versión?';

  @override
  String puReplaceBody(String program) {
    return 'Se pierden tus propios cambios en $program. No se puede deshacer.';
  }

  @override
  String get puKeep => 'Conservar mi versión';

  @override
  String puUpdated(String program) {
    return 'Actualizado: $program';
  }

  @override
  String get puNotUpdated =>
      'El plan cambió mientras tanto. No se actualizó nada.';

  @override
  String get puEveryWeek => 'Todas las semanas';

  @override
  String puWeeks(int count, String weeks) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Semanas $weeks',
      one: 'Semana $weeks',
    );
    return '$_temp0';
  }

  @override
  String puFromTo(String what, String from, String to) {
    return '$what $from → $to';
  }

  @override
  String get puWeekCount => 'Semanas';

  @override
  String get puPercent => '% del 1RM';

  @override
  String get puReps => 'Reps';

  @override
  String get puWarmups => 'Calentamientos';

  @override
  String get puRest => 'Descanso';

  @override
  String get puAdded => 'Añadido';

  @override
  String get puRemoved => 'Quitado';

  @override
  String puReplacedBy(String exercise) {
    return 'Sustituido por $exercise';
  }

  @override
  String get puRestChanged => 'Cambia el descanso';

  @override
  String get puWarmupsChanged => 'Cambian las series de calentamiento';

  @override
  String get puTechniqueChanged => 'Cambia la técnica de la última serie';

  @override
  String get puSubstitutesChanged => 'Cambian las sustituciones';

  @override
  String get puOtherChanged => 'Cambia el orden, la superserie o el registro';

  @override
  String puNotes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Cambia el texto de las notas de $count ejercicios.',
      one: 'Cambia el texto de la nota de 1 ejercicio.',
    );
    return '$_temp0';
  }

  @override
  String puVideos(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Cambian los vídeos de $count ejercicios.',
      one: 'Cambia el vídeo de 1 ejercicio.',
    );
    return '$_temp0';
  }

  @override
  String puRenamed(String from, String to) {
    return '$from ahora se llama $to.';
  }

  @override
  String bpWeekPager(String unit, int week, int total) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'Ciclo',
      'other': 'Semana',
    });
    return '$_temp0 $week de $total';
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
  String get chartRangeAll => 'Todo';

  @override
  String get bodyChartRangeTooFew =>
      'Menos de dos pesajes en este rango. Elige uno más largo.';

  @override
  String get libFilterShow => 'Mostrar';

  @override
  String libFilterOnlyGym(String gym) {
    return 'Solo lo que tiene $gym';
  }

  @override
  String libFilterGymHides(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Oculta $count ejercicios',
      one: 'Oculta 1 ejercicio',
      zero: 'Aquí no oculta nada',
    );
    return '$_temp0';
  }

  @override
  String thProgramSpot(String unit, String program, int week, int day) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'Ciclo',
      'other': 'Semana',
    });
    return '$program · $_temp0 $week · Día $day';
  }

  @override
  String thProgramDay(String program, int day) {
    return '$program · Día $day';
  }

  @override
  String thWeekDay(String unit, int week, int day) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'Ciclo',
      'other': 'Semana',
    });
    return '$_temp0 $week · Día $day';
  }

  @override
  String get thPlannedEyebrow => 'Planificado hoy';

  @override
  String thAboutMinutes(int minutes) {
    return 'unos $minutes min';
  }

  @override
  String thMoreExercises(int count) {
    return 'y $count más';
  }

  @override
  String thAlsoToday(String what) {
    return 'También hoy: $what';
  }

  @override
  String get thDoSomethingElse => 'Hacer otra cosa';

  @override
  String get thTrainAnyway => 'Entrenar igualmente';

  @override
  String get thStart => 'Empezar';

  @override
  String thInsteadOf(String name) {
    return 'En lugar de $name';
  }

  @override
  String get thInsteadOfRest => 'Entrena en tu día de descanso';

  @override
  String thStaysPlanned(String name) {
    return '$name sigue en el plan salvo que lo omitas.';
  }

  @override
  String get thOptSmart => 'Entreno inteligente';

  @override
  String get thOptSmartBody => 'Hecho para hoy con lo que está descansado';

  @override
  String get thOptRoutine => 'Una rutina';

  @override
  String get thOptRoutineNone => 'Crea una o parte de una plantilla';

  @override
  String get thOptOtherDay => 'Otro día de esta semana';

  @override
  String get thOptCardio => 'Cardio';

  @override
  String get thOptCardioBody => 'Correr, bici, remo y más';

  @override
  String get thOptEmpty => 'Entreno vacío';

  @override
  String get thOptEmptyBody => 'Añade ejercicios sobre la marcha';

  @override
  String get thOptSkip => 'Omitir este día';

  @override
  String thAndMore(String names, int count) {
    return '$names y $count más';
  }

  @override
  String get thInProgress => 'En curso';

  @override
  String thExercisesOf(int done, int total) {
    return '$done de $total ejercicios';
  }

  @override
  String thSetsOf(int done, int total) {
    return '$done de $total series';
  }

  @override
  String get thNext => 'Siguiente';

  @override
  String thElapsed(int minutes) {
    return '$minutes min';
  }

  @override
  String get thEndWorkout => 'Terminar entreno';

  @override
  String get thEndTitle => '¿Terminar este entreno?';

  @override
  String get thEndBody =>
      'Lo que registraste se conserva. Aún puedes editarlo desde el resumen.';

  @override
  String get thEndConfirm => 'Terminar entreno';

  @override
  String get dsDoneToday => 'Hecho hoy';

  @override
  String dsTotal(String facts) {
    return 'Total: $facts';
  }

  @override
  String dsSessions(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count sesiones',
      one: '1 sesión',
    );
    return '$_temp0';
  }

  @override
  String dsRecords(int count, String names) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count récords',
      one: '1 récord',
    );
    return '$_temp0: $names';
  }

  @override
  String thUpNext(String when) {
    return 'A continuación · $when';
  }

  @override
  String get thRestEyebrow => 'Día de descanso';

  @override
  String get thRestTitle => 'Recupérate y vuelve más fuerte';

  @override
  String get thRestBody =>
      'La recuperación es parte del entrenamiento. Dormir y caminar ayudan más que una sesión extra.';

  @override
  String get thPartLegs => 'Piernas';

  @override
  String get thPartPush => 'Pecho, hombros, tríceps';

  @override
  String get thPartPull => 'Espalda y bíceps';

  @override
  String get thReadyFresh => 'sin fatiga';

  @override
  String get thReadyAlmost => 'casi sin fatiga';

  @override
  String get thReadyToday => 'a punto hoy, más tarde';

  @override
  String get thReadyTomorrow => 'a punto mañana';

  @override
  String thReadyOn(String weekday) {
    return 'a punto el $weekday';
  }

  @override
  String get thNothingEyebrow => 'Nada planificado hoy';

  @override
  String get thNothingTitle => 'Entrena si te apetece';

  @override
  String get thStartSmart => 'Empezar entreno inteligente';

  @override
  String thSmartAbout(String title, int minutes) {
    return '$title · unos $minutes min';
  }

  @override
  String get thRoutinesTitle => 'O una de tus rutinas';

  @override
  String thAllRoutines(int count) {
    return 'Todas ($count)';
  }

  @override
  String get thStartEmpty => 'Empezar un entreno vacío';

  @override
  String get thWelcome => 'Te damos la bienvenida';

  @override
  String get thFirstTitle => 'Vamos con tu primer entreno';

  @override
  String get thFirstBody =>
      'Elige un programa prediseñado y Hoy mostrará qué entrenar cada día.';

  @override
  String get thPickProgram => 'Elegir un programa';

  @override
  String thCycleWorkouts(int done, int planned) {
    String _temp0 = intl.Intl.pluralLogic(
      planned,
      locale: localeName,
      other: '$done de $planned entrenos este ciclo',
      one: '$done de 1 entreno este ciclo',
    );
    return '$_temp0';
  }

  @override
  String thLiftingDays(int done, int planned) {
    return '$done de $planned días de pesas';
  }

  @override
  String thLiftingDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count días de pesas',
      one: '1 día de pesas',
    );
    return '$_temp0';
  }

  @override
  String thCardioOf(int done, int target) {
    return '$done de $target min de cardio';
  }

  @override
  String thCardioMinutes(int minutes) {
    return '$minutes min de cardio';
  }

  @override
  String get thLegsRecovering => 'Piernas recuperándose';

  @override
  String get thLegsFresh => 'Piernas descansadas';

  @override
  String get thUpperRecovering => 'Tren superior recuperándose';

  @override
  String get thUpperFresh => 'Tren superior descansado';

  @override
  String thStripDay(String day, String state) {
    return '$day: $state';
  }

  @override
  String get thStripTrained => 'entrenado';

  @override
  String get thStripLifting => 'pesas planificadas';

  @override
  String get thStripCardio => 'cardio planificado';

  @override
  String get thStripFree => 'nada planificado';

  @override
  String get cardioYourWeek => 'Tu semana';

  @override
  String get cardioWeeklyTarget => 'Objetivo semanal';

  @override
  String get cardioTargetNone => 'Ninguno';

  @override
  String get cardioNoCardioPlanned => 'No se te planifica cardio';

  @override
  String get cardioAfterLifting => 'Tras las pesas';

  @override
  String get cardioAfterLiftingHint =>
      'Un bloque corto y suave para cerrar un día de pesas';

  @override
  String get cardioStandalone => 'Sesiones independientes';

  @override
  String get cardioStandaloneHint => 'Los días sin pesas';

  @override
  String get cardioShapeLength => 'Duración';

  @override
  String get cardioShapeActivity => 'Actividad';

  @override
  String cardioSettingsRowSubtitle(int minutes, String shapes) {
    return '$minutes min por semana · $shapes';
  }

  @override
  String get cardioShapesBoth => 'tras las pesas + independientes';

  @override
  String get cardioShapesAfter => 'tras las pesas';

  @override
  String get cardioShapesStandalone => 'independientes';

  @override
  String get cardioSettingsRowNone => 'Sin cardio planificado';

  @override
  String get wpReasonAfterLifting =>
      'Una vuelta a la calma suave tras las pesas: ya has entrado en calor, así que no hay calentamiento.';

  @override
  String get cardioWhyAfterLifting =>
      'Un bloque corto y suave tras las pesas de hoy: sin calentamiento, directo a zona 2.';

  @override
  String wpPlusCardio(int minutes) {
    return '+ $minutes min de cardio';
  }

  @override
  String get daWhyAfterLifting =>
      'Te queda por hacer el bloque suave tras las pesas.';

  @override
  String get gymWeightBands => 'Bandas elásticas';

  @override
  String get gymBandsUnlisted => 'Sin lista · cualquier color';

  @override
  String gymBandsSummary(int count, String from, String to) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count bandas',
      one: '1 banda',
    );
    return '$_temp0 · $from a $to';
  }

  @override
  String get gymBandsHint =>
      'Primero la más ligera. Arrastra para reordenar: este orden es la escalera de la más fácil a la más difícil.';

  @override
  String get gymBandsEmpty =>
      'No hay bandas en la lista. Las series eligen entre colores simples hasta que añadas las tuyas.';

  @override
  String get gymBandsStartPower => 'Power bands';

  @override
  String get gymBandsStartMini => 'Mini bands';

  @override
  String get gymBandsStartFrom => 'Partir de un juego común';

  @override
  String get gymBandAdd => 'Añadir una banda';

  @override
  String get gymBandsSort => 'Ordenar por resistencia';

  @override
  String get gymBandsClear => 'Vaciar la lista';

  @override
  String gymBandEdit(String band) {
    return 'Editar $band';
  }

  @override
  String get gymBandColour => 'Color';

  @override
  String get gymBandName => 'Nombre';

  @override
  String get gymBandNameHint => 'Opcional, p. ej., Ligera o 41 mm';

  @override
  String gymBandResistance(String unit) {
    return 'Resistencia ($unit)';
  }

  @override
  String get gymBandResistanceHint =>
      'Opcional. Las bandas se venden con un rango; un solo valor sirve.';

  @override
  String get gymBandFrom => 'Desde';

  @override
  String get gymBandTo => 'Hasta';

  @override
  String get gymBandCount => 'Cuántas';

  @override
  String get gymBandRemove => 'Quitar banda';

  @override
  String gymBandRange(String from, String to) {
    return '$from–$to';
  }

  @override
  String get choiceGymBands => 'Las bandas de este gimnasio';

  @override
  String get choiceGymBandsAssist => 'Bandas del gimnasio, como asistencia';

  @override
  String get choiceGymBandsResist => 'Bandas del gimnasio como carga';

  @override
  String get choiceGymBandsHelp =>
      'Cada serie elige una de las bandas del gimnasio en el que entrenas, de la más ligera a la más pesada. Un gimnasio sin bandas en la lista ofrece colores simples.';

  @override
  String get bandRoleTitle => 'La banda';

  @override
  String get bandRoleAssists => 'Asiste';

  @override
  String get bandRoleResists => 'Es la carga';

  @override
  String get bandRoleAssistsHelp =>
      'Una banda más ligera es más difícil; sin banda es lo más difícil.';

  @override
  String get bandRoleResistsHelp =>
      'Una banda más pesada es más difícil. Una banda por serie.';

  @override
  String get bandTarget => 'Banda objetivo';

  @override
  String get bandTargetNone => 'Ninguna';

  @override
  String bandTargetSummary(String band) {
    return 'Banda: $band';
  }

  @override
  String get choiceUseOwnList => 'Usar una lista propia';

  @override
  String bandEstimatedLoad(String weight) {
    return '≈ $weight estimado';
  }

  @override
  String get cardioPhaseHaptics => 'Vibrar al cambiar de fase';

  @override
  String get cardioPhaseHapticsHint =>
      'Un patrón fuerte en el teléfono y el Apple Watch cuando una sesión de cardio pasa a la siguiente fase.';

  @override
  String get cardioPhaseCues => 'Mostrar y sonar los cambios de fase';

  @override
  String get cardioPhaseCuesHint =>
      'Una cuenta atrás de 3 segundos y un aviso a pantalla completa, con el sonido del temporizador de descanso.';

  @override
  String cardioPhaseOf(int phase, int phases) {
    return 'Fase $phase de $phases';
  }

  @override
  String cardioRoundOf(int round, int rounds) {
    return 'Ronda $round de $rounds';
  }

  @override
  String get cardioPhaseLeft => 'restante';

  @override
  String cardioPhaseThen(String phase) {
    return 'Luego: $phase';
  }

  @override
  String get cardioPhaseLast => 'Última fase';

  @override
  String get cardioPhaseByHand => 'Toca Siguiente al terminar';

  @override
  String get cardioPhaseRestart => 'Reiniciar fase';

  @override
  String get cardioPhaseRestarted => 'Fase reiniciada';

  @override
  String get cardioPhaseTimeline => 'Sesión';

  @override
  String cardioPhaseToGo(String time) {
    return 'faltan $time';
  }

  @override
  String get cardioPhaseNow => 'Ahora';

  @override
  String cardioPhaseStartsIn(String phase) {
    return '$phase en';
  }

  @override
  String cardioPhaseStarted(String phase) {
    return 'Ahora: $phase';
  }

  @override
  String get cardioLiveFullScreen => 'Pantalla completa';

  @override
  String get cardioLiveFullScreenHint =>
      'El tiempo, la distancia y la frecuencia cardíaca se guardan en la siguiente serie cuando termines.';

  @override
  String get devicesHeartFrom => 'Frecuencia cardíaca de';

  @override
  String devicesHeartUsing(String device) {
    return 'Se usa $device';
  }

  @override
  String devicesHeartFallback(String primary, String device) {
    return '$primary no envía datos · se usa $device';
  }

  @override
  String get devicesHeartNone => 'No llega frecuencia cardíaca';

  @override
  String get devicesHeartInUse => 'Frecuencia cardíaca en uso';

  @override
  String get tabWellness => 'Bienestar';

  @override
  String get profileExercisesHint =>
      'Biblioteca, tus propios ejercicios, vídeos';

  @override
  String get wlRowOff => 'No';

  @override
  String get wlRowOn => 'Sí';

  @override
  String wlRowOnWith(String store) {
    return 'Sí · $store';
  }

  @override
  String get wlPageOn => 'Todo en un solo lugar';

  @override
  String get wlPageOff => 'Desactivado';

  @override
  String get wlMasterOnHint =>
      'Preparación, sueño y dolor muscular en Hoy, y la pestaña Bienestar';

  @override
  String get wlMasterOffHint =>
      'Desactivado: sin tarjeta en Hoy y sin pestaña Bienestar';

  @override
  String get wlGroupConnections => 'Conexiones';

  @override
  String get wlGroupToday => 'En Hoy';

  @override
  String get wlGroupTab => 'En la pestaña Bienestar';

  @override
  String get wlGroupSleep => 'Sueño';

  @override
  String get wlGroupData => 'Datos';

  @override
  String get wlSyncHint =>
      'Escribe entrenos y peso corporal; lee datos de sueño y corazón';

  @override
  String get wlSyncHintOff => 'Sigue escribiendo tus entrenos y peso corporal';

  @override
  String get wlAllowAction => 'Permitir';

  @override
  String get wlSoreness => 'Dolor muscular';

  @override
  String get wlSorenessHint => 'Músculos que aún se recuperan';

  @override
  String get wlScores => 'Puntuaciones de Preparación y Sueño';

  @override
  String get wlScoresHint => 'Al desactivarlo se ocultan ambas, también en Hoy';

  @override
  String get wlTrainingLoad => 'Carga de entrenamiento';

  @override
  String get wlTrainingLoadHint => 'El dial de Exigencia y la tarjeta de carga';

  @override
  String get wlShownWithActivity =>
      'Se muestra cuando hay actividad registrada o importada';

  @override
  String get wlMuscleRecovery => 'Recuperación muscular';

  @override
  String get wlBiomarkers => 'Biomarcadores';

  @override
  String get wlBodyWeightOnly => 'Solo peso corporal, sin reloj';

  @override
  String get wlNeedsWatch => 'Necesita un reloj';

  @override
  String get wlSleepGoal => 'Objetivo de sueño';

  @override
  String get wlSleepGoalBody =>
      'Cuánto quieres dormir una noche normal. El entrenamiento y la deuda de sueño se suman.';

  @override
  String get wlSleepGoalSteps => 'Pasos de 15 min · de 6 h a 10 h';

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
  String get wlDone => 'Listo';

  @override
  String get wlReadiness => 'Preparación';

  @override
  String get wlSleep => 'Sueño';

  @override
  String get wlStrain => 'Exigencia';

  @override
  String get wlNoData => 'Sin datos';

  @override
  String get wlNeedsAccess => 'Necesita acceso';

  @override
  String get wlLearning => 'Aprendiendo';

  @override
  String get wlNotScored => 'Aún sin puntuar';

  @override
  String wlAsleep(String time) {
    return 'Sueño: $time';
  }

  @override
  String wlLearningCount(int nights, int total) {
    return '$nights/$total';
  }

  @override
  String get wlNoSleepLastNight => 'Sin datos de sueño de anoche';

  @override
  String get wlNoSleepThatNight => 'Sin datos de sueño de esa noche';

  @override
  String wlLearningOf(int nights, int total) {
    return 'Aprendiendo tu normalidad: $nights de $total noches';
  }

  @override
  String wlStrainPoints(int points) {
    String _temp0 = intl.Intl.pluralLogic(
      points,
      locale: localeName,
      other: '$points puntos de carga',
      one: '1 punto de carga',
    );
    return '$_temp0';
  }

  @override
  String wlStrainSub(int points) {
    String _temp0 = intl.Intl.pluralLogic(
      points,
      locale: localeName,
      other: '$points puntos',
      one: '1 punto',
    );
    return '$_temp0';
  }

  @override
  String get wlNothingYet => 'Hoy, nada todavía';

  @override
  String get wlRestDay => 'Un día de descanso';

  @override
  String get wlAddTitle => 'Añadir Sueño y Preparación';

  @override
  String get wlAddBody =>
      'Una puntuación de Preparación y otra de Sueño cada mañana, y una sesión más ligera como opción en un día bajo.';

  @override
  String wlConnect(String store) {
    return 'Conectar $store';
  }

  @override
  String get wlConnectNote =>
      'Solo lectura. Solo va a tu cuenta si lo activas.';

  @override
  String get wlNewTitle => 'Nuevo: Sueño y Preparación';

  @override
  String wlNewBody(String store) {
    return 'Tus entrenos ya se sincronizan con $store. Permite los datos de sueño y corazón y Sore Today puntuará tu noche y tu mañana.';
  }

  @override
  String get wlStatusCalibrating => 'Calibrando';

  @override
  String get wlStatusBelow => 'Bajo lo habitual';

  @override
  String get wlStatusSteady => 'Estable';

  @override
  String get wlStatusBuilding => 'Subiendo';

  @override
  String get wlStatusPushing => 'Apretando';

  @override
  String get wlStatusOverreaching => 'Sobrecarga';

  @override
  String get wlLineCalibrating =>
      'Aprendiendo tu semana habitual: hacen falta 4 semanas y 8 días de entrenamiento.';

  @override
  String get wlLineBelow => 'Menos que tu semana habitual.';

  @override
  String get wlLineSteady => 'Mantienes tu nivel.';

  @override
  String get wlLineBuilding =>
      'Un poco más de lo habitual: de ahí viene el progreso.';

  @override
  String get wlLinePushing =>
      'Una semana grande; vigila tu sueño y tu preparación.';

  @override
  String get wlLineOverreaching => 'Muy por encima de tu semana habitual.';

  @override
  String wlLoadWeek(int points, String ratio) {
    String _temp0 = intl.Intl.pluralLogic(
      points,
      locale: localeName,
      other: '$points puntos en 7 días · ×$ratio tu semana habitual',
      one: '1 punto en 7 días · ×$ratio tu semana habitual',
    );
    return '$_temp0';
  }

  @override
  String wlLoadWeekPlain(int points) {
    String _temp0 = intl.Intl.pluralLogic(
      points,
      locale: localeName,
      other: '$points puntos en 7 días',
      one: '1 punto en 7 días',
    );
    return '$_temp0';
  }

  @override
  String wlUsualMark(int points) {
    return 'habitual $points';
  }

  @override
  String wlLiftingPoints(int points) {
    return 'Pesas $points';
  }

  @override
  String wlCardioPoints(int points) {
    return 'Cardio $points';
  }

  @override
  String wlLastNight(String from, String to) {
    return 'Anoche $from – $to';
  }

  @override
  String get wlHrv => 'VFC';

  @override
  String get wlNightHr => 'Frecuencia cardíaca nocturna';

  @override
  String get wlBreathing => 'Respiración';

  @override
  String get wlSpo2 => 'SpO₂';

  @override
  String get wlTemperature => 'Temperatura';

  @override
  String get wlTimeAsleep => 'Tiempo dormido';

  @override
  String get wlBodyWeight => 'Peso corporal';

  @override
  String get wlVo2max => 'VO₂ máx.';

  @override
  String get wlSteps => 'Pasos';

  @override
  String get wlActiveEnergy => 'Energía activa';

  @override
  String get wlTyped => 'a mano';

  @override
  String get wlStrainLoadTitle => 'Exigencia y carga';

  @override
  String wlScaleLine(int points, int reads) {
    return 'Tu día de entrenamiento habitual son $points puntos, así que un día así se lee como $reads.';
  }

  @override
  String get wlScaleDefault =>
      'Hasta que haya 6 días de entrenamiento en 6 semanas, Exigencia usa una escala de 75: un día de 75 puntos se lee como 63.';

  @override
  String get wlStrainInfo =>
      'Exigencia es el entrenamiento del día en puntos de carga: 3 por cada serie efectiva, 1,5 por una fácil, y cada minuto de cardio según su zona de frecuencia cardíaca. Se ajusta a tu propio día de entrenamiento habitual, así que para la mayoría un día así se lee como unos 60.';

  @override
  String get wlLoadInfo =>
      'La carga de entrenamiento son los puntos de carga de los últimos 7 días frente a tu semana habitual, las últimas 6 semanas ÷ 6. Describe la semana; no predice nada.';

  @override
  String get wlSessions => 'Hoy';

  @override
  String wlHardSets(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count series duras × 3',
      one: '1 serie dura × 3',
    );
    return '$_temp0';
  }

  @override
  String wlEasySets(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count series fáciles × 1,5',
      one: '1 serie fácil × 1,5',
    );
    return '$_temp0';
  }

  @override
  String wlZoneMinutes(int minutes, int zone, String weight) {
    return '$minutes min en zona $zone × $weight';
  }

  @override
  String wlCardioMinutes(int minutes, String weight) {
    return '$minutes min × $weight';
  }

  @override
  String get wlLoadPoints => 'Puntos de carga';

  @override
  String wlTotalPoints(int points) {
    return '= $points';
  }

  @override
  String get wlNoTraining => 'Sin entrenamiento este día.';

  @override
  String wlLoadAgainst(int points, int usual) {
    String _temp0 = intl.Intl.pluralLogic(
      points,
      locale: localeName,
      other:
          '$points puntos en los últimos 7 días frente a una semana habitual de $usual.',
      one:
          '1 punto en los últimos 7 días frente a una semana habitual de $usual.',
    );
    return '$_temp0';
  }

  @override
  String get wlSixWeeks => '6 semanas';

  @override
  String get wlBlocks => 'Bloques de 7 días';

  @override
  String get wlUsualWeek => 'Semana habitual';

  @override
  String get wlLifting => 'Pesas';

  @override
  String get wlCardio => 'Cardio';

  @override
  String get wlSetsPerMuscle => 'Series por músculo';

  @override
  String get wlInProgress => 'en Progreso';

  @override
  String get wlWorkout => 'Entreno';

  @override
  String get wlSorenessOverline => 'DOLOR MUSCULAR';

  @override
  String wlRecovering(String muscles) {
    return 'Recuperándose: $muscles';
  }

  @override
  String wlFromWorkouts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'De tus últimos $count entrenos',
      one: 'De tu último entreno',
    );
    return '$_temp0';
  }

  @override
  String get wlExportNote =>
      'El archivo contiene tus datos de salud: sueño, corazón, check-ins y Preparación.';

  @override
  String get wlInfo => '¿Qué es esto?';

  @override
  String get ciOverline => 'CHECK-IN';

  @override
  String get ciPastOverline => 'SIN CHECK-IN ESTE DÍA';

  @override
  String get ciThreeQuestions => 'Tres preguntas';

  @override
  String get ciQuestion => '¿Cómo te sientes esta mañana?';

  @override
  String ciPastQuestion(String weekday) {
    return '¿Cómo te sentías la mañana del $weekday?';
  }

  @override
  String get ciBody => 'Cuánto dolor muscular, descanso y estrés sientes.';

  @override
  String get ciBodyNight =>
      'Cuánto dolor muscular, descanso y estrés sientes, y cuándo dormiste.';

  @override
  String get ciCheckIn => 'Hacer check-in';

  @override
  String get ciNotToday => 'Hoy no';

  @override
  String get ciAdd => 'Añadir check-in';

  @override
  String get ciLeaveEmpty => 'Dejar vacío';

  @override
  String get ciSheetTitle => 'Check-in de la mañana';

  @override
  String get ciTodayTitle => 'Check-in de hoy';

  @override
  String ciAnsweredAt(String time) {
    return 'respondido a las $time';
  }

  @override
  String get ciChangeAnyTime => 'Cámbialo hoy cuando quieras.';

  @override
  String get ciLastNight => 'Anoche';

  @override
  String get ciClear => 'Borrar';

  @override
  String get ciBedtime => 'Hora de acostarte';

  @override
  String get ciWakeTime => 'Hora de despertar';

  @override
  String get ciSetTime => 'Fijar';

  @override
  String get ciNightHint => 'Noche sin reloj: añade cuándo dormiste, o déjalo.';

  @override
  String ciInBed(String time) {
    return '$time en la cama';
  }

  @override
  String get ciSleepQuality => 'Calidad del sueño';

  @override
  String get ciQualityLow => '1 mala';

  @override
  String get ciQualityHigh => '5 excelente';

  @override
  String get ciSoreness => 'Dolor muscular';

  @override
  String get ciSorenessLow => '1 ninguno';

  @override
  String get ciSorenessHigh => '5 mucho dolor';

  @override
  String get ciRested => 'Descanso';

  @override
  String get ciRestedQuestion => '¿Cuánto descanso sientes?';

  @override
  String get ciRestedLow => '1 sin energía';

  @override
  String get ciRestedHigh => '5 con energía';

  @override
  String get ciStress => 'Estrés';

  @override
  String get ciStressLow => '1 en calma';

  @override
  String get ciStressHigh => '5 mucho estrés';

  @override
  String get ciHeart => 'Frecuencia cardíaca en reposo o VFC';

  @override
  String get ciOptional => 'opcional';

  @override
  String get ciRestingHr => 'Frecuencia cardíaca en reposo';

  @override
  String get ciBpm => 'ppm';

  @override
  String get ciHrv => 'VFC';

  @override
  String get ciMs => 'ms';

  @override
  String ciRange(int low, int high) {
    return '$low a $high';
  }

  @override
  String get ciSave => 'Guardar';

  @override
  String get ciConfirmTitle => '¿Es correcto?';

  @override
  String ciConfirmShort(String from, String to, String length) {
    return 'De $from a $to son $length de sueño. Menos de una hora es raro: revisa la hora de despertar.';
  }

  @override
  String ciConfirmLong(String from, String to, String length) {
    return 'De $from a $to son $length de sueño. Más de 14 horas es raro: revisa la hora de acostarte.';
  }

  @override
  String get ciChange => 'Cambiar';

  @override
  String get ciConfirmSave => 'Sí, guardar';

  @override
  String get ciAnswersTitle => 'Check-in de esta mañana';

  @override
  String get ciPastAnswersTitle => 'Check-in de esa mañana';

  @override
  String ciOfFive(int value) {
    return '$value de 5';
  }

  @override
  String get ciOfFiveSuffix => ' de 5';

  @override
  String ciNightLine(String from, String to, String length) {
    return 'Noche registrada $from – $to, $length en la cama';
  }

  @override
  String ciQualityLine(String answer) {
    return 'calidad: $answer';
  }

  @override
  String ciTypedHr(int bpm) {
    return 'Frecuencia cardíaca en reposo $bpm ppm';
  }

  @override
  String ciTypedHrv(int ms) {
    return 'VFC $ms ms';
  }

  @override
  String ciYouSaid(String answer) {
    return 'Esta mañana dijiste $answer';
  }

  @override
  String get wlDailyCheckIn => 'Check-in diario';

  @override
  String get wlDailyCheckInHint =>
      'Dolor, descanso, estrés: tres toques cada mañana';

  @override
  String get wlCheckInShown => 'Check-in';

  @override
  String get wlCheckInShownHint => 'Las respuestas de esta mañana';

  @override
  String wlSetUpBody(String store) {
    return 'Actívalo paso a paso: qué obtienes, conectar $store, el check-in de la mañana.';
  }

  @override
  String get wlSetUp => 'Configurar Bienestar';

  @override
  String get wlSetUpNote =>
      'Los datos recogidos antes se conservan hasta que los elimines.';

  @override
  String wlDaysCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count días',
      one: '1 día',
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
    return 'Guardado: $days y $checkIns';
  }

  @override
  String wlStoredOne(String what) {
    return 'Guardado: $what';
  }

  @override
  String get wgWhatTitle => 'Entrena según cómo te recuperaste';

  @override
  String get wgWhatBody =>
      'Sore Today lee tu noche y tu entrenamiento y te dice cada mañana cuánto apretar.';

  @override
  String get wgWhatToday => 'Preparación y dolor muscular en Hoy';

  @override
  String get wgWhatTodayHint => 'Cada mañana, antes de entrenar';

  @override
  String get wgWhatLighter =>
      'En un día más bajo, Hoy ofrece mantener los pesos, una sesión más ligera o cardio más suave';

  @override
  String get wgWhatLighterHint => 'Tú eliges, y solo vale para ese día';

  @override
  String get wgWhatTab => 'La pestaña Bienestar';

  @override
  String get wgWhatTabHint => 'Sueño, exigencia, energía y tus tendencias';

  @override
  String get wgTurnOn => 'Activar Bienestar';

  @override
  String get wgNotNow => 'Ahora no';

  @override
  String get wgConnectBody =>
      'Tu reloj o anillo ya registra cómo duermes. Sore Today lo lee para puntuar tu noche y tu mañana.';

  @override
  String get wgReadSleep => 'Sueño';

  @override
  String get wgReadSleepHint => 'Fases, tiempo dormido, hora de acostarte';

  @override
  String get wgReadHeart =>
      'Variabilidad de la frecuencia cardíaca y frecuencia cardíaca nocturna';

  @override
  String get wgReadHeartHint => 'Frente a tu propia normalidad';

  @override
  String get wgReadBody => 'Respiración, SpO₂ y temperatura';

  @override
  String get wgReadBodyHint => 'Solo para avisar, nunca para sumar';

  @override
  String get wgWrites => 'Escribe tus entrenos y peso corporal';

  @override
  String get wgWritesHint => 'Como ya hace la sincronización';

  @override
  String wgConnectNote(String store) {
    return 'Solo lectura. Se queda en este teléfono salvo que permitas a tu cuenta sincronizarlo. Ahora preguntará $store.';
  }

  @override
  String get wgCheckInTitle => 'Haz un check-in cada mañana';

  @override
  String get wgCheckInBody =>
      'Cuánto dolor, descanso y estrés: tres preguntas rápidas. Eso tu reloj no lo puede sentir.';

  @override
  String get wgCheckInNote =>
      '¿Sin reloj? El check-in también pregunta cuándo dormiste.';

  @override
  String get wgTurnOnCheckIn => 'Activar';

  @override
  String get wgDoneTitle => 'Bienestar está activado';

  @override
  String get wgDoneBody =>
      'La exigencia y la carga de entrenamiento parten ya de tu registro; tus noches y check-ins se guardan desde hoy.';

  @override
  String get wgConnected => 'Conectado';

  @override
  String get wgNotConnected => 'Sin conectar';

  @override
  String get wgMorningCheckIn => 'Check-in de la mañana';

  @override
  String get wgSorenessOnToday => 'Dolor muscular en Hoy';

  @override
  String get wgTabAdded => 'Añadido a la barra de pestañas';

  @override
  String get wgWhere => 'Cambia lo que quieras en Perfil → Bienestar.';

  @override
  String get wgNewOverline => 'NUEVO';

  @override
  String get wgNewTitle => 'Nuevo: Bienestar';

  @override
  String get wgNewBody =>
      'Tus músculos doloridos aquí cada mañana, un check-in diario y la pestaña Bienestar con exigencia y carga de entrenamiento.';

  @override
  String get wgSetItUp => 'Configurarlo';

  @override
  String get wgNewNote => 'Más o menos un minuto. Después: Perfil → Bienestar.';

  @override
  String get slGreat => 'Excelente';

  @override
  String get slGood => 'Bueno';

  @override
  String get slFair => 'Regular';

  @override
  String get slPoor => 'Malo';

  @override
  String get slTimeAsleep => 'Tiempo dormido';

  @override
  String get slEfficiency => 'Eficiencia';

  @override
  String get slContinuity => 'Continuidad';

  @override
  String get slDeepSleep => 'Sueño profundo';

  @override
  String get slRemSleep => 'Sueño REM';

  @override
  String get slDip => 'Bajada del pulso';

  @override
  String get slBedtimeConsistency => 'Regularidad al acostarte';

  @override
  String slWeight(String weight) {
    return '× $weight%';
  }

  @override
  String get slDeep => 'Profundo';

  @override
  String get slRem => 'REM';

  @override
  String get slLight => 'Ligero';

  @override
  String get slAwake => 'Vigilia';

  @override
  String get slLoggedByYou => 'Registrado por ti';

  @override
  String slAsleepNeeded(String needed) {
    return 'de sueño · necesitas $needed';
  }

  @override
  String slInBedNeeded(String needed) {
    return 'en la cama · necesitas $needed';
  }

  @override
  String slTonight(String time) {
    return 'Esta noche: $time';
  }

  @override
  String slDebt(String time) {
    return 'Deuda $time';
  }

  @override
  String slOfNeeded(String asleep, String needed) {
    return '$asleep de $needed necesarias';
  }

  @override
  String slInBedOfNeeded(String inBed, String needed) {
    return '$inBed en la cama de $needed necesarias';
  }

  @override
  String slEfficiencyValue(int percent) {
    return '$percent % de tu tiempo en la cama';
  }

  @override
  String slAwakenings(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count despertares',
      one: '1 despertar',
      zero: 'Sin despertares',
    );
    return '$_temp0';
  }

  @override
  String slOf(String value, String target) {
    return '$value de $target';
  }

  @override
  String slDipValue(int percent, int day, int night) {
    return '$percent %: $day ppm de día, $night de noche';
  }

  @override
  String slAsleepAt(String time) {
    return 'Te dormiste a las $time';
  }

  @override
  String slInBedAt(String time) {
    return 'Te acostaste a las $time';
  }

  @override
  String slNoUsualBedtime(String at) {
    return '$at. Una hora habitual requiere 3 noches en una semana';
  }

  @override
  String slAtUsual(String at, String usual) {
    return '$at, tu hora habitual ($usual)';
  }

  @override
  String slAfterUsual(String at, int minutes, String usual) {
    return '$at, $minutes min después de tu hora habitual ($usual)';
  }

  @override
  String slBeforeUsual(String at, int minutes, String usual) {
    return '$at, $minutes min antes de tu hora habitual ($usual)';
  }

  @override
  String get slMissingStages =>
      'No se registraron fases esta noche, así que el sueño profundo y el REM quedan fuera.';

  @override
  String get slMissingDip =>
      'Sin tu frecuencia cardíaca del día anterior, la bajada del pulso queda fuera.';

  @override
  String get slMissingBedtime =>
      'La regularidad al acostarte empieza cuando haya 3 de las últimas 7 noches.';

  @override
  String get slMissingRest => 'Las demás partes cuentan más.';

  @override
  String get slQuality => 'Calidad';

  @override
  String slYouSaid(int quality) {
    return 'Dijiste $quality de 5';
  }

  @override
  String get slBedtime => 'Hora de acostarte';

  @override
  String get slToday => 'Hoy';

  @override
  String slBankShort(String time) {
    return 'Faltan $time en las últimas 7 noches';
  }

  @override
  String slBankAhead(String time) {
    return 'Sobran $time en las últimas 7 noches';
  }

  @override
  String get slBankEven => 'En equilibrio en las últimas 7 noches';

  @override
  String get slBankCaption =>
      'Minutos frente a tu objetivo, lo más reciente a la derecha. Las noches recientes cuentan más; una deuda se paga en varias noches.';

  @override
  String slPlus(String time) {
    return '+ $time';
  }

  @override
  String get slYourGoal => 'Tu objetivo';

  @override
  String get slForTraining => 'Por el entrenamiento del día';

  @override
  String slPoints(int points) {
    String _temp0 = intl.Intl.pluralLogic(
      points,
      locale: localeName,
      other: '$points puntos',
      one: '1 punto',
    );
    return '$_temp0';
  }

  @override
  String get slPayingBack => 'Para pagar la deuda';

  @override
  String slQuarterOf(String time) {
    return 'un cuarto de $time';
  }

  @override
  String get slChangeGoal => 'Cambiar objetivo de sueño';

  @override
  String get slLast14 => 'Últimas 14 noches';

  @override
  String slGoal(String goal) {
    return 'objetivo $goal';
  }

  @override
  String get slBank => 'Banco de sueño';

  @override
  String get slNeededTonight => 'Sueño necesario esta noche';

  @override
  String get slNeededAfter => 'Sueño necesario la noche siguiente';

  @override
  String get slStages => 'Fases';

  @override
  String get slContributors => 'Factores';

  @override
  String get slLastNight => 'Anoche';

  @override
  String get slInfo =>
      'Sueño puntúa tu sueño principal sobre 100 frente al sueño que necesitabas: tiempo dormido, eficiencia, despertares, sueño profundo y REM, cuánto bajó tu frecuencia cardíaca y lo cerca que te acostaste de tu hora habitual. Una noche que registras en el check-in se puntúa por su duración, tu respuesta sobre la calidad y tu hora de acostarte.';

  @override
  String get slAsleep => 'de sueño';

  @override
  String get slInBed => 'en la cama';

  @override
  String slQualityOf(int quality) {
    return '$quality de 5';
  }

  @override
  String get slQualityLabel => 'calidad';

  @override
  String get slChangeNight => 'Cambiar hora de acostarte o despertar';

  @override
  String get slLoggedNote =>
      'Sin reloj ni anillo no hay fases, eficiencia ni bajada del pulso. Una noche que registra tu reloj siempre sustituye a la que registraste tú.';

  @override
  String get slLoggedCaption =>
      'Una noche registrada cuenta igual que una medida para el sueño necesario y el banco de sueño.';

  @override
  String get slNeedsWatchOrCheckIn => 'Necesita un reloj o el check-in';

  @override
  String get rdOverline => 'PREPARACIÓN';

  @override
  String get rdHigh => 'Alta';

  @override
  String get rdModerate => 'Moderada';

  @override
  String get rdLow => 'Baja';

  @override
  String get rdFromWatch => 'De tu reloj';

  @override
  String get rdFromCheckIn => 'De tu check-in';

  @override
  String get rdFromBoth => 'De tu reloj y tu check-in';

  @override
  String get rdLearningNormal => 'Aprendiendo tu normalidad';

  @override
  String rdChipHrv(int value) {
    return 'VFC $value';
  }

  @override
  String rdChipNightHr(int value) {
    return 'FC noche $value';
  }

  @override
  String rdChipSleep(int score) {
    return 'Sueño $score';
  }

  @override
  String get rdAddFeel => 'Añade cómo te sientes';

  @override
  String get rdAddFeelBody => 'Tres toques; Preparación lo tiene en cuenta.';

  @override
  String get rdLineBodySignals =>
      'Varias señales están fuera de tu rango normal. Un día suave puede ayudar.';

  @override
  String rdLineLowHard(String name) {
    return 'La preparación es baja y $name es una sesión dura.';
  }

  @override
  String get rdLineLow =>
      'La preparación es baja hoy. Quizá te convenga un día suave.';

  @override
  String get rdLineOverreaching =>
      'Una semana de entrenamiento muy grande: muy por encima de lo habitual.';

  @override
  String rdLineSleepDebt(String time) {
    return 'Esta semana te faltan $time de sueño.';
  }

  @override
  String get rdLineBouncedBack => 'De vuelta a Alta tras dos días más bajos.';

  @override
  String get rdLineModerateHold =>
      'La preparación es algo baja. Quizá convenga mantener tus pesos hoy.';

  @override
  String rdLineModerate(String name) {
    return 'La preparación es moderada. $name, según lo planificado.';
  }

  @override
  String get rdLineModerateCardio =>
      'La preparación es moderada. Tu cardio, según lo planificado.';

  @override
  String get rdLineModerateFree => 'La preparación es moderada. Un día normal.';

  @override
  String rdLineHigh(String name) {
    return 'La preparación es alta. Buen día para $name.';
  }

  @override
  String get rdLineHighFree => 'La preparación es alta. Disfruta del día.';

  @override
  String get rdLighterTitle => '¿Más ligero hoy?';

  @override
  String get rdRestTitle => '¿Más suave hoy?';

  @override
  String get rdLighterBody =>
      'Una serie menos en cada ejercicio con tres o más, una rep más en reserva donde el plan fija RIR, sin añadir peso y cardio más suave. Solo por hoy.';

  @override
  String get rdRestBody =>
      'Descansa hoy, o mantén la sesión y hazla más ligera. Tu plan queda como está.';

  @override
  String get rdGoLighter => 'Más ligero';

  @override
  String get rdMoveIt => 'Moverlo';

  @override
  String get rdAsPlanned => 'Entrenar según el plan';

  @override
  String get rdRestToday => 'Descansar hoy';

  @override
  String rdChoseLighter(String name) {
    return '$name es más ligero hoy.';
  }

  @override
  String get rdChoseMoved => 'Movido a mañana.';

  @override
  String get rdChoseRestOnly => 'Hoy descansas.';

  @override
  String rdChoseRest(String name) {
    return 'Hoy descansas. $name sigue en tu plan.';
  }

  @override
  String rdLighterNotice(String name) {
    return 'Aligerado por hoy: $name';
  }

  @override
  String rdMovedNotice(String name) {
    return 'Movido a mañana: $name';
  }

  @override
  String get rdRestNotice => 'Día de descanso anotado';

  @override
  String get rdCantMove => 'Este día no se puede mover a mañana';

  @override
  String get rdHoldTitle => '¿Mantener tus pesos hoy?';

  @override
  String get rdHoldBody =>
      'Mismos pesos que la última vez en todos los ejercicios. Series, reps y cardio según el plan. Solo por hoy.';

  @override
  String get rdKeepWeights => 'Mantener pesos';

  @override
  String get rdCardioTitle => '¿Cardio más suave hoy?';

  @override
  String rdCardioBody(String name) {
    return '$name a ritmo suave (zona 2) y en torno a una cuarta parte más corto. Solo por hoy.';
  }

  @override
  String get rdMakeEasier => 'Hacerlo más suave';

  @override
  String get rdAsPlannedShort => 'Según el plan';

  @override
  String get rdNoteLearning => 'Aún se está aprendiendo tu normalidad.';

  @override
  String get rdNoteCheckIn => 'De tu check-in.';

  @override
  String rdHeldNotice(String name) {
    return '$name: pesos mantenidos por hoy';
  }

  @override
  String get rdCardioNotice => 'Cardio más suave por hoy';

  @override
  String rdChoseHold(String name) {
    return '$name: mismos pesos que la última vez, solo hoy.';
  }

  @override
  String rdChoseCardio(String name) {
    return '$name es más suave hoy.';
  }

  @override
  String get rdHeldChip => 'Pesos mantenidos';

  @override
  String get rdEasierChip => 'Más suave hoy';

  @override
  String get wlGroupTraining => 'Entrenamiento';

  @override
  String get rdApplies => 'Aplicar cambios';

  @override
  String get rdAppliesAsk => 'Preguntar cada día';

  @override
  String get rdAppliesAuto => 'Automático';

  @override
  String get rdAppliesAutoHint => 'Cuando se conozca tu normalidad';

  @override
  String get rdAppliesSheetBody =>
      'Cuando Preparación sugiere mantener los pesos o una sesión más ligera.';

  @override
  String get rdAppliesAskBody =>
      'Hoy pregunta una vez; tú eliges. Solo vale para ese día.';

  @override
  String get rdAppliesAutoBody =>
      'Se aplica al empezar el primer entreno del día, con opción de Deshacer. Solo cuando se conoce tu normalidad (21 noches); hasta entonces, Hoy pregunta.';

  @override
  String rdWorkoutHold(int score) {
    return 'Preparación $score · hoy, mismos pesos que la última vez.';
  }

  @override
  String rdWorkoutLighter(int score) {
    return 'Preparación $score · más ligero hoy: una serie menos, sin añadir peso.';
  }

  @override
  String get rdWorkoutHoldPlain => 'Hoy, mismos pesos que la última vez.';

  @override
  String get rdWorkoutLighterPlain =>
      'Más ligero hoy: una serie menos, sin añadir peso.';

  @override
  String rdWorkoutEasier(int score) {
    return 'Preparación $score · cardio más suave hoy: zona 2, una cuarta parte más corto, más o menos.';
  }

  @override
  String get rdWorkoutEasierPlain =>
      'Cardio más suave hoy: zona 2, una cuarta parte más corto, más o menos.';

  @override
  String rdEasedIntervals(int rounds, String work, String main, int zone) {
    return 'Cardio más suave hoy: intervalos de $rounds × $work sustituidos por $main constantes en zona $zone.';
  }

  @override
  String rdEasedShorter(int zone, String after, String before) {
    return 'Cardio más suave hoy: zona $zone, $after en lugar de $before.';
  }

  @override
  String rdEasedWhy(int score, String change) {
    return 'Preparación $score · $change';
  }

  @override
  String rdEasedTitle(int zone) {
    return 'Constante · zona $zone';
  }

  @override
  String get rdKeepOriginal => 'Dejar el original';

  @override
  String rdAutoHeldNotice(String name, int score) {
    return '$name: Preparación $score, pesos mantenidos';
  }

  @override
  String rdAutoLighterNotice(String name, int score) {
    return '$name: Preparación $score, más ligero';
  }

  @override
  String rdAutoEasierNotice(String name, int score) {
    return '$name: Preparación $score, más suave';
  }

  @override
  String get rdLighterChip => 'Más ligero hoy';

  @override
  String rdSubtitle(String date, String from, String to) {
    return '$date · anoche $from – $to';
  }

  @override
  String get rdWentIntoIt => 'De qué se compone';

  @override
  String get rdPartHrv => 'Variabilidad de la frecuencia cardíaca';

  @override
  String get rdPartNightHr => 'Frecuencia cardíaca nocturna';

  @override
  String get rdPartSleep => 'Sueño';

  @override
  String get rdPartBody => 'Cuerpo';

  @override
  String rdWeight(int percent) {
    return '× $percent%';
  }

  @override
  String get rdPts => 'pts';

  @override
  String rdAdds(String points) {
    return 'suma $points';
  }

  @override
  String rdHrvValue(int ms, String kind, int low, int high) {
    return '$ms ms $kind · normal $low–$high ms';
  }

  @override
  String rdHrValue(int bpm, int low, int high) {
    return '$bpm ppm · normal $low–$high ppm';
  }

  @override
  String get rdTyped => 'a mano';

  @override
  String rdSleepValue(int score, String band) {
    return 'Puntuación de Sueño $score · $band';
  }

  @override
  String rdBodyValue(int rested, int soreness, int stress) {
    return 'Check-in: descanso $rested, dolor muscular $soreness, estrés $stress';
  }

  @override
  String get rdChange => 'Cambiar';

  @override
  String get rdLeftOut => 'fuera';

  @override
  String get rdNoHrvShared => 'Tu dispositivo no comparte la VFC';

  @override
  String get rdNoHeart => 'Sin datos del corazón de anoche';

  @override
  String get rdCheckInOff => 'El check-in diario está desactivado';

  @override
  String get rdNoCheckIn => 'Sin check-in este día';

  @override
  String get rdNoSleepScore => 'Sin puntuación de sueño de anoche';

  @override
  String rdTotalPlain(String exact) {
    return '$exact, sin avisos';
  }

  @override
  String rdTotalMinus(String exact, String off) {
    return '$exact – $off';
  }

  @override
  String rdPenaltyLine(String points, int strain) {
    return '$points menos por la Exigencia $strain de ayer, que cuenta porque no hay datos del corazón.';
  }

  @override
  String get rdWarnings => 'Avisos';

  @override
  String rdWarningsOff(String points) {
    return '–$points puntos';
  }

  @override
  String get rdNoneLastNight => 'Ninguno anoche';

  @override
  String get rdNoneBody =>
      'La respiración, la temperatura y la SpO₂ se mantuvieron en tu rango normal. Los avisos solo restan puntos.';

  @override
  String rdBreathing(String value) {
    return 'Respiración $value /min';
  }

  @override
  String rdTemperatureAbove(String value) {
    return 'Temperatura $value °C sobre tu media';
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
      'Según la frecuencia cardíaca y el sueño. Tu dispositivo no comparte la VFC.';

  @override
  String get rdLast30 => 'Últimos 30 días';

  @override
  String rdAverage(int score) {
    return 'media $score';
  }

  @override
  String get rdLegendHigh => 'Alta 67+';

  @override
  String get rdLegendModerate => 'Moderada 34–66';

  @override
  String get rdLegendLow => 'Baja, menos de 34';

  @override
  String get rdNoScore =>
      'No hay Preparación para este día. Necesita tus datos del corazón con unas semanas de noches, o el check-in de la mañana.';

  @override
  String get rdInfo =>
      'Preparación dice cuánto se ha recuperado tu cuerpo esta mañana frente a tu propia normalidad, de 1 a 100: variabilidad de la frecuencia cardíaca, frecuencia cardíaca nocturna, la puntuación de Sueño de anoche y tu check-in, cada uno con su peso. La respiración, la temperatura y la SpO₂ fuera de lo normal restan puntos; nunca es un consejo médico.';

  @override
  String rdTodaysRange(int low, int high) {
    return 'Rango de hoy: $low–$high';
  }

  @override
  String rdTodaysRangeUpTo(int high) {
    return 'Rango de hoy: hasta $high';
  }

  @override
  String rdPlanInRange(int strain) {
    return 'Plan: unos $strain · en rango';
  }

  @override
  String rdPlanAbove(int strain) {
    return 'Plan: unos $strain · por encima del rango de hoy';
  }

  @override
  String rdPlanUnder(int strain) {
    return 'Plan: unos $strain · por debajo del rango';
  }

  @override
  String rdPlanPlain(int strain) {
    return 'Plan de hoy: unos $strain';
  }

  @override
  String get rdLinePushingNotRecovering =>
      'Una semana grande, y no te estás recuperando bien.';

  @override
  String get rdLineOverreachingNotRecovering =>
      'Muy por encima de tu semana habitual, y no te estás recuperando bien.';

  @override
  String get rdOnToday => 'Preparación';

  @override
  String get rdOnTodayHint => 'O la tarjeta del check-in hasta que respondas';

  @override
  String get rdAdjusts => 'Preparación ajusta tu entrenamiento';

  @override
  String get rdAdjustsHint =>
      'Ofrece mantener los pesos o una sesión más ligera en un día más bajo';

  @override
  String get enEnergy => 'Energía';

  @override
  String get enNeeds => 'Necesita una Preparación y una hora de despertar';

  @override
  String get enCheckInAndStress => 'Check-in y estrés';

  @override
  String get enCheckInAndStressHint =>
      'Las respuestas de esta mañana y la línea de estrés';

  @override
  String get enEstimate => 'Estimación';

  @override
  String get enNow => 'ahora';

  @override
  String get enByTonight => 'esta noche';

  @override
  String enCaption(int readiness, String bedtime) {
    return 'Empieza en Preparación $readiness. Esta noche: con el entrenamiento hecho y el que quede planificado, a tu hora habitual de acostarte, $bedtime.';
  }

  @override
  String enCaptionDone(int readiness, String bedtime) {
    return 'Empieza en Preparación $readiness. Esta noche: con la actividad de hoy hasta ahora, a tu hora habitual de acostarte, $bedtime.';
  }

  @override
  String enCaptionNoBedtime(int readiness) {
    return 'Empieza en Preparación $readiness. «Esta noche» aparece cuando 3 noches den una hora habitual de acostarte.';
  }

  @override
  String get enInfoIntro =>
      'Una estimación de lo que te queda en el depósito ahora mismo. Empieza el día en tu Preparación y baja por cuatro cosas:';

  @override
  String get enInfoReadiness => 'Preparación esta mañana';

  @override
  String get enInfoReadinessSub => 'el punto de partida';

  @override
  String get enInfoTraining => 'Entrenamiento hasta ahora';

  @override
  String enInfoTrainingSub(int strain) {
    return 'Exigencia $strain × 0,45';
  }

  @override
  String get enInfoStress => 'Estrés';

  @override
  String enInfoStressSub(int answer) {
    return 'respuesta $answer: solo 3 o más resta puntos';
  }

  @override
  String get enInfoStressNone => 'hoy sin check-in: no se resta nada';

  @override
  String get enInfoAwake => 'Horas de vigilia';

  @override
  String enInfoAwakeSub(String hours) {
    return '$hours h: 2,5 por hora después de las primeras 8';
  }

  @override
  String enInfoNow(String time) {
    return 'Ahora, $time';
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
    return '«Esta noche» es la misma suma a tu hora habitual de acostarte, $bedtime, con la Exigencia de lo que entrenaste y lo que queda planificado: Exigencia $strain, es decir, $value.';
  }

  @override
  String enInfoTonightDone(String bedtime, int strain, int value) {
    return '«Esta noche» es la misma suma a tu hora habitual de acostarte, $bedtime, con la Exigencia de la actividad de hoy hasta ahora: Exigencia $strain, es decir, $value.';
  }

  @override
  String get enInfoTonightNone =>
      '«Esta noche» es la misma suma a tu hora habitual de acostarte. Necesita al menos 3 noches con hora de acostarte.';

  @override
  String get enInfoFoot => 'Una estimación, no una medición.';

  @override
  String get enGotIt => 'Entendido';

  @override
  String get enInfoLabel => 'Sobre Energía';

  @override
  String get stTitle => 'Estrés, 14 días';

  @override
  String stAverage(String value) {
    return 'media $value · 1 en calma, 5 mucho estrés';
  }

  @override
  String get stToday => 'Hoy';

  @override
  String stChartLabel(int count, String average) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Estrés en 14 días: $count respuestas, media $average',
      one: 'Estrés en 14 días: 1 respuesta, media $average',
    );
    return '$_temp0';
  }

  @override
  String get enNeedsCheckIn => 'Necesita el check-in';

  @override
  String get bmRestingHr => 'Frecuencia cardíaca en reposo';

  @override
  String get bmHrvTitle => 'Variabilidad de la frecuencia cardíaca';

  @override
  String get bmBreathingTitle => 'Frecuencia respiratoria';

  @override
  String get bmTyped => 'a mano';

  @override
  String get bmLogged => 'registrado';

  @override
  String get bmFromCheckIn => 'Escrito en tu check-in de la mañana';

  @override
  String bmSubHrv(String kind) {
    return '$kind, durante el sueño';
  }

  @override
  String get bmSubResting => 'Frecuencia cardíaca en reposo de la app de salud';

  @override
  String get bmSubNight => 'Durante el sueño';

  @override
  String get bmSubTemperatureDeviation =>
      'Durante el sueño, frente a la referencia del propio dispositivo';

  @override
  String get bmSubAsleep => 'El sueño principal de cada noche';

  @override
  String get bmSubHealthStore => 'De la app de salud';

  @override
  String get bmAboutTitle => 'Sobre este número';

  @override
  String get bmAboutHrv =>
      'La VFC cambia de una noche a otra con el sueño, el entrenamiento, los viajes y el estrés; la tendencia dice más que una noche. Apple Health registra SDNN y Android registra RMSSD, así que compárala solo con la tuya.';

  @override
  String get bmAboutNightHr =>
      'Tu frecuencia cardíaca media mientras duermes, o la frecuencia en reposo cuando la noche no la tiene. Unas pulsaciones por encima de lo normal suelen seguir a un día duro, una cena tardía o una noche corta.';

  @override
  String get bmAboutBreathing =>
      'Respiraciones por minuto mientras duermes, un número que en la mayoría se mantiene estable. Una noche muy por encima de tu normalidad llama más la atención que el número en sí.';

  @override
  String get bmAboutSpo2 =>
      'Cuánto oxígeno lleva tu sangre mientras duermes, según lo mide tu reloj. Cambia poco de una noche a otra, así que compáralo con tu propia normalidad.';

  @override
  String get bmAboutTemperature =>
      'Tu temperatura mientras duermes, según la mide el reloj. Los pequeños cambios frente a tu propia normalidad dicen más que el número en sí.';

  @override
  String get bmAboutAsleep =>
      'El tiempo dormido en el sueño principal de cada noche, según tu reloj o la noche que registraste. Solo se marca por debajo del 90 % del sueño que necesitabas esa noche.';

  @override
  String get bmAboutVo2max =>
      'Una estimación de tu forma aeróbica, hecha por tu reloj a partir de caminatas, carreras y frecuencia cardíaca. Cambia despacio, a lo largo de semanas de cardio.';

  @override
  String get bmAboutSteps =>
      'Los pasos de cada día, según los cuenta la app de salud. Los días varían mucho, así que la media dice más que un día.';

  @override
  String get bmAboutActiveEnergy =>
      'La energía quemada al moverte, sin contar el reposo, según la cuenta la app de salud. Los días varían mucho, así que la media dice más que un día.';

  @override
  String bmSevenDay(String value) {
    return '7 días: $value';
  }

  @override
  String bmNeeded(String value) {
    return 'necesario $value';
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
      other: 'Aún sin normalidad · $nights de 7 días',
      one: 'Aún sin normalidad · 1 de 7 días',
    );
    return '$_temp0';
  }

  @override
  String bmSpanDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count días',
      one: '1 día',
    );
    return '$_temp0';
  }

  @override
  String bmSpanMonths(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count meses',
      one: '1 mes',
    );
    return '$_temp0';
  }

  @override
  String get bmNoValues => 'No hay valores en este rango.';

  @override
  String get bmLatest => 'último';

  @override
  String get bmAverage => 'media';

  @override
  String get bmLowest => 'mínimo';

  @override
  String get bmHighest => 'máximo';

  @override
  String get bmDays => 'días';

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
          '$count días con valor, media $average, mínimo $lowest, máximo $highest',
      one: '1 día con valor, media $average, mínimo $lowest, máximo $highest',
    );
    return '$_temp0';
  }

  @override
  String get bmLegendWeek =>
      'Una barra por semana: la media de sus días, con las semanas contadas hacia atrás desde la última';

  @override
  String get bmLegendNormal =>
      'Tu normalidad tal como era cada día: media ± 1 DE de los 60 días anteriores';

  @override
  String get bmLegendNeeded =>
      'Desde el 90 % del sueño que necesitabas esa noche';

  @override
  String get bmLegendWorse => 'Fuera de lo normal, por el lado malo';

  @override
  String bmSevenDayAverage(String value) {
    return 'Media de 7 días $value';
  }

  @override
  String get bmInRange => 'En tu rango normal';

  @override
  String get bmBelowNormal => 'Por debajo de lo normal';

  @override
  String get bmAboveNormal => 'Por encima de lo normal';

  @override
  String get bmEnoughSleep => 'Sueño suficiente';

  @override
  String get bmShortOfSleep => 'Menos sueño del necesario';

  @override
  String get baTitle => 'Edad biológica';

  @override
  String get baEstimate => 'Estimación';

  @override
  String get baSubtitle =>
      'Una estimación a partir de tus hábitos de sueño, corazón y entrenamiento';

  @override
  String get baYears => 'años';

  @override
  String get baYr => 'a';

  @override
  String baYourAge(int age) {
    return 'tu edad: $age';
  }

  @override
  String baUnderAge(String gap, int age) {
    return '$gap años por debajo de tu edad de $age';
  }

  @override
  String baOverAge(String gap, int age) {
    return '$gap años por encima de tu edad de $age';
  }

  @override
  String baSameAsAge(int age) {
    return 'igual que tu edad de $age';
  }

  @override
  String get baCardFoot =>
      'A partir de tus hábitos de sueño, corazón y entrenamiento de los últimos 30 días.';

  @override
  String baTooLittle(int nights, int needed) {
    String _temp0 = intl.Intl.pluralLogic(
      nights,
      locale: localeName,
      other:
          'Aún no hay suficiente para estimar: $nights de $needed días con un valor de sueño.',
      one:
          'Aún no hay suficiente para estimar: 1 de $needed días con un valor de sueño.',
      zero:
          'Aún no hay suficiente para estimar: necesita $needed días con un valor de sueño.',
    );
    return '$_temp0';
  }

  @override
  String get baNeedsBirthYear =>
      'Necesita tu año de nacimiento. Añádelo donde se fijan tus zonas de frecuencia cardíaca.';

  @override
  String get baNeedsBirthYearBody =>
      'Necesita tu año de nacimiento. Añádelo en Perfil, en Cuerpo.';

  @override
  String get baNeedsBirthYearShort => 'Necesita tu año de nacimiento';

  @override
  String get baAddBirthYear => 'Añade tu año de nacimiento';

  @override
  String baHabitsRead(String gap) {
    return 'Tus hábitos se leen como $gap.';
  }

  @override
  String baBuiltFrom(String nights, String heart, String checkIns) {
    return 'Calculado con los últimos 30 días: $nights, $heart, $checkIns; entrenamiento de los últimos 14 días.';
  }

  @override
  String baNights(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count noches',
      one: '1 noche',
    );
    return '$_temp0';
  }

  @override
  String baHeartDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count días de datos del corazón',
      one: '1 día de datos del corazón',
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
  String get baWhatMoves => 'Qué la mueve';

  @override
  String get baWillUse => 'Qué usará';

  @override
  String get baLeftOut => 'fuera';

  @override
  String get baActivity => 'Actividad';

  @override
  String get baStrength => 'Fuerza';

  @override
  String get baStress => 'Estrés';

  @override
  String baSleepInput(String hours) {
    return '$hours h por noche';
  }

  @override
  String baSleepInRange(String hours) {
    return '$hours h por noche, entre 7 y 9';
  }

  @override
  String baHeartInput(String bpm) {
    return '$bpm ppm, media de 30 días';
  }

  @override
  String baHrvInput(String ms, String expected, int age) {
    return '$ms ms frente a $expected esperados a los $age';
  }

  @override
  String baActivityInput(String minutes) {
    return '$minutes min de entrenamiento por semana';
  }

  @override
  String baStrengthInput(String days) {
    return 'Pesas $days días por semana';
  }

  @override
  String get baStrengthOne => 'Pesas 1 día por semana';

  @override
  String get baStrengthNone => 'Ningún día de pesas en los últimos 14';

  @override
  String baStressInput(String value) {
    return 'Media del check-in $value';
  }

  @override
  String get baNeedsSleep => 'Necesita 7 noches de un reloj o del check-in';

  @override
  String get baNeedsHeart =>
      'Necesita un reloj, o una frecuencia cardíaca en reposo escrita en el check-in';

  @override
  String get baNeedsHrv => 'Necesita un reloj, o la VFC escrita en el check-in';

  @override
  String get baNeedsStress => 'Necesita el check-in';

  @override
  String get baNotEnough => 'Aún no hay suficiente para estimar';

  @override
  String baNotEnoughBody(int needed, int have) {
    String _temp0 = intl.Intl.pluralLogic(
      have,
      locale: localeName,
      other:
          'Necesita al menos $needed días con un valor de sueño. Tienes $have hasta ahora.',
      one:
          'Necesita al menos $needed días con un valor de sueño. Tienes 1 hasta ahora.',
      zero:
          'Necesita al menos $needed días con un valor de sueño. No tienes ninguno: conecta una app de salud o registra tu noche en el check-in de la mañana.',
    );
    return '$_temp0';
  }

  @override
  String get baCheckInEachMorning => 'Haz un check-in cada mañana';

  @override
  String get baNotMedical =>
      'No es un número médico. Muestra cómo se mueven tus hábitos; no dice nada sobre tu salud.';

  @override
  String get baInfo =>
      'Tu edad real más unos años por cada hábito: sueño, frecuencia cardíaca en reposo, VFC para tu edad, minutos de entrenamiento, días de pesas y estrés del check-in, con un límite de 12 años en cada sentido. Es una estimación de tus hábitos de las últimas semanas, no una medición.';

  @override
  String get accountWhatSyncs => 'Qué se sincroniza';

  @override
  String get accountWhatSyncsBody =>
      'Mientras tengas la sesión iniciada: tus entrenos con la frecuencia cardíaca del cardio, rutinas, programas, planes, ejercicios, gimnasios, notas, ajustes, año de nacimiento, peso corporal y medidas.';

  @override
  String accountWhatSyncsHealth(String covers) {
    return 'Solo si lo activas: datos de salud. $covers.';
  }

  @override
  String get accountHealthSync => 'Sincronizar datos de salud';

  @override
  String get accountHealthSyncCovers =>
      'Sueño, frecuencia cardíaca, VFC, respiración, oxígeno en sangre, temperatura, pasos, energía activa, VO2 máx., puntuaciones y check-ins';

  @override
  String get accountHealthAskTitle =>
      '¿Sincronizar también los datos de salud?';

  @override
  String accountHealthAskBody(String store) {
    return 'Tus otros dispositivos y la web podrán mostrarlos. Incluye sueño, frecuencia cardíaca, VFC, respiración, oxígeno en sangre, temperatura, pasos, energía activa y VO2 máx. de $store, tus puntuaciones y tus check-ins de la mañana, y se guarda en tu cuenta. Puedes cambiarlo cuando quieras en Perfil.';
  }

  @override
  String get accountHealthAskNo => 'Dejarlos en este teléfono';

  @override
  String get accountHealthOffTitle => 'Los datos de salud ya no se sincronizan';

  @override
  String get accountHealthOffBody =>
      'Lo que ya está en tu cuenta se queda allí. Para eliminarlo, ve a Perfil, Bienestar y toca Eliminar datos de bienestar. Eso también lo elimina de este teléfono.';

  @override
  String get accountHealthOffOpen => 'Ir a Bienestar';

  @override
  String get fcRow => 'Enfoque de la app';

  @override
  String get fcWorkouts => 'Entrenos';

  @override
  String get fcWorkoutsAndWellness => 'Entrenos + Bienestar';

  @override
  String get fcWellness => 'Bienestar';

  @override
  String get fcSheetBody =>
      'Cambia lo que muestra la app. Tus datos quedan como están.';

  @override
  String get fcCurrent => 'Actual';

  @override
  String get fcWorkoutsHint =>
      'Planifica y registra tu entrenamiento: programas, rutinas, progreso.';

  @override
  String get fcWorkoutsPrograms => 'Programas con semanas y objetivos de RIR';

  @override
  String get fcWorkoutsSmart => 'Entrenos inteligentes para tu gimnasio';

  @override
  String get fcWorkoutsProgress => 'Progreso y récords';

  @override
  String get fcAlsoWellness => 'Seguir también sueño y recuperación';

  @override
  String get fcAlsoWellnessHint =>
      'Preparación, sueño y energía desde tu reloj o un check-in de la mañana. Añade la pestaña Bienestar.';

  @override
  String get fcKeepWellness => 'Mantener la pestaña Bienestar';

  @override
  String get fcKeepWellnessHint =>
      'Preparación, sueño y tendencias quedan como están ahora.';

  @override
  String get fcWellnessHint =>
      'Sueño, preparación y energía cada día, sin registrar entrenos.';

  @override
  String get fcWellnessSleep => 'Sueño y hora de acostarte';

  @override
  String get fcWellnessReadiness =>
      'Preparación según VFC y frecuencia cardíaca';

  @override
  String get fcWellnessCheckIn => 'Un check-in de la mañana en 3 toques';

  @override
  String get fcSwitch => 'Cambiar';

  @override
  String get fcConfirmTitle => '¿Cambiar a Bienestar?';

  @override
  String get fcConfirmBody =>
      'Se ocultarán las pestañas Entrenos y Progreso. Tus entrenos, rutinas, programas e historial siguen guardados y sincronizándose. Vuelve cuando quieras y todo estará donde lo dejaste.';

  @override
  String get fcConfirmNothingDeleted => 'No se elimina nada.';

  @override
  String get fcBusyTitle => 'Hay un entreno en curso';

  @override
  String get fcBusyBody =>
      'Termina o descarta antes el entreno en curso: está en las pestañas que se ocultarían.';

  @override
  String get fcBusyOpen => 'Abrir entreno';

  @override
  String get fcBusyClose => 'Cerrar';

  @override
  String get fcWellnessIsFocus => 'Bienestar es el enfoque de esta app';

  @override
  String get fcWellnessIsFocusHint =>
      'Siempre activado mientras el enfoque de la app sea Bienestar';

  @override
  String get fcChange => 'Cambiar';

  @override
  String get fcBodyGroup => 'Cuerpo';

  @override
  String get fcBodyWeight => 'Peso corporal y medidas';

  @override
  String get fcBodyWeightNone => 'Aún no hay pesajes';

  @override
  String get obWelcomeName => 'Sore Today';

  @override
  String get obWelcomeLine =>
      'Entrena, descansa y recupérate según tus propios números.';

  @override
  String get obGetStarted => 'Empezar';

  @override
  String get obFocusTitle => '¿Qué quieres de Sore Today?';

  @override
  String get obFocusNote => 'Puedes cambiarlo cuando quieras en Perfil.';

  @override
  String get obConnectWellnessBody =>
      'Sore Today lee tu sueño, frecuencia cardíaca, VFC y actividad. No se escribe nada de vuelta.';

  @override
  String get obReadSleep => 'Sueño';

  @override
  String get obReadSleepHint => 'Fases, hora de acostarte y de despertar';

  @override
  String get obReadHeart => 'Frecuencia cardíaca y VFC';

  @override
  String get obReadHeartHint => 'Preparación frente a tu propia normalidad';

  @override
  String get obReadActivity => 'Pasos y entrenos';

  @override
  String get obReadActivityHint => 'Actividad en Hoy, Exigencia';

  @override
  String get obReadBody => 'Respiración, oxígeno, temperatura';

  @override
  String get obReadBodyHint => 'Avisos tempranos, si tu reloj los registra';

  @override
  String get obConnectNote =>
      'Los últimos 90 días se leen una vez, para que tus números empiecen con historial.';

  @override
  String get obCheckInWellnessBody =>
      'Tres preguntas rápidas. Sin reloj, añade también tu hora de acostarte: el check-in es como Sore Today conoce tu noche.';

  @override
  String get obSleepGoalTitle => 'Tu objetivo de sueño';

  @override
  String get obSleepGoalBody =>
      'Fija cuánto sueño necesitas y tu hora de acostarte cada noche.';

  @override
  String get obSleepGoalSteps => 'De 6 a 10 horas, en pasos de 15 minutos';

  @override
  String get obSleepGoalNote =>
      'Los días duros suman un poco a lo que necesitas, así que algunas noches piden más que el objetivo.';

  @override
  String get obSleepGoalLess => 'Menos sueño';

  @override
  String get obSleepGoalMore => 'Más sueño';

  @override
  String get obReadyTitle => 'Todo listo';

  @override
  String get obReadyBody => 'Esto es lo que se irá llenando, y cuándo.';

  @override
  String get obReadyReading => 'Leyendo 90 días de datos de sueño y corazón';

  @override
  String get obReadyReadingHint => 'Mientras tanto puedes seguir';

  @override
  String get obReadyRead => 'Leídos 90 días de datos de sueño y corazón';

  @override
  String get obReadyReadHint => 'Tu historial ya está';

  @override
  String get obReadyHealth => 'Datos de sueño y corazón';

  @override
  String get obReadyCheckIn => 'Primer check-in mañana por la mañana';

  @override
  String get obReadyCheckInHint => 'O ahora, para registrar anoche';

  @override
  String get obReadyNormal => 'Tu normalidad tarda más o menos una semana';

  @override
  String get obReadyNormalHint =>
      'Preparación te compara contigo, a partir de 7 noches';

  @override
  String get obOpenToday => 'Abrir Hoy';

  @override
  String get wlSyncHintWellness =>
      'Lee datos de sueño, corazón y actividad; pregunta antes de escribir nada de vuelta';

  @override
  String get wtFirstTitle => 'Tu primera mañana es mañana';

  @override
  String get wtFirstBodyWatch =>
      'Lleva tu reloj esta noche. Esto es lo que se irá llenando, y cuándo.';

  @override
  String get wtCheckInNow => 'Hacer check-in ahora';

  @override
  String get wtNoNightTitle => 'La última noche aún no ha llegado';

  @override
  String wtNoNightBodyWatch(String store) {
    return 'Se completa cuando tu reloj se sincroniza con $store.';
  }

  @override
  String get wtNoNightBodyCheckIn =>
      'Haz el check-in para registrar anoche y tener el número de hoy.';

  @override
  String get wtSetupEyebrow => 'Primeros pasos';

  @override
  String get wtSetupTitle => 'Elige cómo conoce Sore Today tu día';

  @override
  String get wtSetupBody =>
      'Cualquiera basta. Con ambos, la imagen es más completa.';

  @override
  String wtSetupConnect(String store) {
    return 'Conectar $store';
  }

  @override
  String get wtSetupConnectHint =>
      'Sueño, frecuencia cardíaca, VFC y pasos de tu reloj o teléfono';

  @override
  String get wtSetupCheckIn => 'Activar el check-in de la mañana';

  @override
  String get wtSetupCheckInHint =>
      'Tres toques al día, y la hora de acostarte si no hay reloj';

  @override
  String get wtFeelTitle => '¿Cómo te sientes esta mañana?';

  @override
  String get wtFeelBody => 'Tres toques. El número se actualiza.';

  @override
  String get wtFactSleep => 'Sueño';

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
  String get wtFactNightHr => 'FC noche';

  @override
  String wtFactNightHrValue(int value) {
    return '$value ppm';
  }

  @override
  String get wtFactRested => 'Descanso';

  @override
  String get wtFactStress => 'Estrés';

  @override
  String get wtLineBodySignals =>
      'Tu cuerpo da señales de sobreesfuerzo. Tómate el día con calma y acuéstate temprano.';

  @override
  String get wtLineLow =>
      'Preparación baja. Un día ligero y acostarte temprano es lo que más ayuda.';

  @override
  String get wtLineOverreaching =>
      'Vienes de una semana grande. Hoy la prioridad es recuperarte.';

  @override
  String wtLineSleepDebt(String time) {
    return 'Te falta sueño. Intenta acostarte antes de las $time.';
  }

  @override
  String get wtLineSleepDebtNoTime =>
      'Te falta sueño. Acostarte temprano es lo que más ayuda.';

  @override
  String get wtLineBouncedBack =>
      'De vuelta a alta. Buen día para un esfuerzo mayor.';

  @override
  String get wtTonight => 'Esta noche';

  @override
  String wtInBedBy(String time) {
    return 'En la cama antes de las $time';
  }

  @override
  String wtNeedTonight(String time) {
    return '$time de sueño';
  }

  @override
  String wtTonightFor(String time) {
    return 'para $time de sueño';
  }

  @override
  String wtTonightDebt(String time) {
    return 'deuda $time';
  }

  @override
  String get wtTonightNoDebt => 'sin deuda de sueño';

  @override
  String get wtActivity => 'Actividad de hoy';

  @override
  String get wtSteps => 'Pasos';

  @override
  String get wtActiveEnergy => 'Energía activa';

  @override
  String get wtKcal => 'kcal';

  @override
  String wtStrainSoFar(int value) {
    return 'Exigencia $value';
  }

  @override
  String get wtLogActivity => 'Registrar una actividad';

  @override
  String get wtBody => 'Cuerpo';

  @override
  String get wtSoreness => 'Dolor muscular';

  @override
  String get wtYourCheckIn => 'tu check-in';

  @override
  String get wtBodyWeight => 'Peso corporal';

  @override
  String get wtNoWeight => 'Aún no hay pesaje';

  @override
  String get wtWeek => 'Esta semana';

  @override
  String get wtWeekKey => 'Punto: Preparación · número: horas dormidas';

  @override
  String get wtConnectTitle => 'Datos medidos de sueño y corazón';

  @override
  String wtConnectBody(String store) {
    return 'Conecta $store para añadir fases del sueño, VFC y pasos de tu reloj o teléfono.';
  }

  @override
  String get wtConnect => 'Conectar';

  @override
  String get wtNotNow => 'Ahora no';

  @override
  String get wtOpenTitle => 'Aún hay un entreno abierto';

  @override
  String wtOpenBody(String name) {
    return '$name está en curso. Termínalo para guardarlo en tu historial; los entrenos siguen ocultos en el enfoque Bienestar.';
  }

  @override
  String get wtTrackLive => 'Regístralo en vivo en el enfoque Entrenos';

  @override
  String get wtTonightSetting => 'Esta noche';

  @override
  String get wtTonightSettingHint =>
      'Tu hora de acostarte y tu deuda de sueño para esta noche';

  @override
  String get wtActivitySetting => 'Actividad de hoy';

  @override
  String get wtActivitySettingHint =>
      'Pasos, energía activa y las sesiones de hoy';

  @override
  String get wtrOverline => 'Tendencias e historial';

  @override
  String wtrAverageDays(int days) {
    return 'Media de $days días';
  }

  @override
  String wtrAverageMonths(int months) {
    return 'Media de $months meses';
  }

  @override
  String wtrNormal(int low, int high) {
    return 'normal $low–$high';
  }

  @override
  String get wtrNoneInRange => 'No hay días en este rango';

  @override
  String get wtrOneDay => 'La línea empieza con un segundo día';

  @override
  String get wtrSleepScore => 'Puntuación de sueño';

  @override
  String wtrActiveDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count días activos',
      one: '1 día activo',
      zero: 'Sin entrenamiento',
    );
    return '$_temp0';
  }

  @override
  String get wtrSleepTiming => 'Horario de sueño';

  @override
  String get wtrSleepTimingDetail => 'de acostarte a despertar';

  @override
  String wtrAsleepAgainst(String asleep, String needed) {
    return '$asleep de sueño · $needed necesarias';
  }

  @override
  String get wtrNoNights => 'No hay noches en este rango';

  @override
  String wtrBedtimeSpread(int minutes) {
    return 'Acostarte ±$minutes min';
  }

  @override
  String wtrWakeSpread(int minutes) {
    return 'Despertar ±$minutes min';
  }

  @override
  String wtrBankShort(String time) {
    return 'Banco: faltan $time';
  }

  @override
  String wtrBankAhead(String time) {
    return 'Banco: sobran $time';
  }

  @override
  String get wtrBankEven => 'Banco en equilibrio';

  @override
  String get wtrCheckIn => 'Check-in';

  @override
  String get wtrCheckInDetail => '1 = bajo · 5 = alto';

  @override
  String get wtrBodyNote => 'Peso, medidas, fotos';

  @override
  String get wtrLatest => 'último';

  @override
  String get wtrDays => 'Días';

  @override
  String wtrDayScores(String readiness, String sleep) {
    return 'P $readiness · S $sleep';
  }

  @override
  String wtrDayScoresSpoken(String readiness, String sleep) {
    return 'Preparación $readiness, Sueño $sleep';
  }

  @override
  String get wtrCheckedIn => 'Check-in hecho';

  @override
  String get wtrNoCheckIn => 'Sin check-in';

  @override
  String wtrShowAll(int count) {
    return 'Mostrar todo ($count)';
  }

  @override
  String get wtrDaySubtitle => 'Un día del historial';

  @override
  String get wtrActivity => 'Actividad';

  @override
  String wtrSteps(String steps) {
    return '$steps pasos';
  }

  @override
  String wtrKcal(String kcal) {
    return '$kcal kcal';
  }

  @override
  String coachManagesPlan(String coach) {
    return '$coach gestiona tu plan';
  }

  @override
  String get coachManagesPlanBody =>
      'Tu coach cambia tus programas, rutinas y sesiones planificadas. Tú registras entrenos y avanzas por el programa como siempre.';

  @override
  String get coachPlanReadOnly => 'Solo tu coach puede cambiar esto';

  @override
  String coachChangeNotKept(String coach) {
    return 'Cambio no guardado: $coach gestiona tu plan';
  }

  @override
  String get coachChangeNotKeptNoName =>
      'Cambio no guardado: tu coach gestiona tu plan';

  @override
  String get obServerTitle => 'Dónde están tus datos';

  @override
  String get obServerHint => 'Puedes cambiarlo después en Ajustes, Cuenta.';

  @override
  String get serverDeviceOnly => 'Solo este dispositivo';

  @override
  String get serverDeviceOnlyHint =>
      'Sin cuenta. Tu entrenamiento se queda en este teléfono; un archivo de copia de seguridad lo mantiene a salvo.';

  @override
  String get serverDefault => 'Servidor de Sore Today';

  @override
  String get serverDefaultHint =>
      'Sincronización entre dispositivos, el portal web, MCP y la API. A continuación inicias sesión.';

  @override
  String get serverOther => 'Otro servidor';

  @override
  String get serverOtherHint =>
      'Un servidor de Sore Today que gestiona otra persona. Introduces su dirección.';

  @override
  String serverOtherCurrent(String name, String host) {
    return '$name · $host';
  }

  @override
  String get serverAddressTitle => 'Dirección del servidor';

  @override
  String get serverAddressBody =>
      'La dirección de la API del servidor, tal como te la dio quien lo gestiona.';

  @override
  String get serverAddressHint => 'soretoday.example.com';

  @override
  String get serverAddressCheck => 'Comprobar servidor';

  @override
  String serverConfirmTitle(String name) {
    return '¿Conectar con $name?';
  }

  @override
  String serverConfirmBody(String host) {
    return '$host guardará tu cuenta y el entrenamiento que sincronices. A continuación inicias sesión allí.';
  }

  @override
  String get serverConfirm => 'Conectar';

  @override
  String get serverBack => 'Atrás';

  @override
  String get serverProblemEmpty => 'Introduce la dirección del servidor.';

  @override
  String get serverProblemInvalid => 'Esto no es una dirección de servidor.';

  @override
  String get serverProblemInsecure =>
      'Este servidor no usa https. Solo se pueden añadir servidores seguros.';

  @override
  String get serverProblemUnreachable =>
      'Ningún servidor de Sore Today respondió en esta dirección.';

  @override
  String get serverProblemTooNew =>
      'Este servidor necesita una versión más nueva de la app. Actualiza Sore Today e inténtalo de nuevo.';

  @override
  String get serverProblemTooOld =>
      'Este servidor usa una versión de Sore Today que esta app ya no admite.';

  @override
  String get serverProblemNoSignIn =>
      'Este servidor no permite iniciar sesión desde la app.';

  @override
  String serverSwitchTitle(String name) {
    return '¿Salir de $name?';
  }

  @override
  String serverSwitchBody(String name) {
    return 'Se cierra tu sesión en $name. Tu entrenamiento se queda en este teléfono y pasa al nuevo lugar cuando inicies sesión allí.';
  }

  @override
  String serverSwitchToDeviceBody(String name) {
    return 'Se cierra tu sesión en $name. Tu entrenamiento se queda en este teléfono y no se sincroniza nada más. Lo que $name ya guarda se queda allí.';
  }

  @override
  String get serverSwitch => 'Cambiar';

  @override
  String serverSignInTitle(String name) {
    return 'Iniciar sesión en $name';
  }

  @override
  String get serverSignInBody =>
      'El entrenamiento de este teléfono se sube cuando hayas entrado.';

  @override
  String get serverSignInLater => 'Ahora no';

  @override
  String get accountServerTitle => 'Dónde están tus datos';

  @override
  String get serverPageIntro =>
      'Un solo lugar a la vez. Al cambiar se cierra tu sesión en el servidor anterior; tu entrenamiento se queda en este teléfono.';

  @override
  String get accountSyncNotAllowed =>
      'Esta cuenta no se sincroniza con este servidor. Tu entrenamiento se queda en este teléfono.';

  @override
  String accountNotAllowedOpen(String name) {
    return 'Abrir la página de cuenta de $name';
  }

  @override
  String get shareLinkProgram => 'Enlace al programa';

  @override
  String get shareLinkRoutines => 'Enlace a rutinas';

  @override
  String get shareMyLinks => 'Mis enlaces';

  @override
  String get sharePasteLink => 'Abrir un enlace';

  @override
  String linkSheetTitle(String name) {
    return 'Enlace a «$name»';
  }

  @override
  String get linkMaking => 'Creando el enlace…';

  @override
  String get linkCopy => 'Copiar';

  @override
  String get linkCopied => 'Enlace copiado';

  @override
  String get linkShare => 'Compartir enlace';

  @override
  String get linkListed => 'Incluir en la biblioteca pública';

  @override
  String get linkListedOn => 'Cualquiera puede encontrarlo en la biblioteca.';

  @override
  String get linkListedOff => 'Solo pueden abrirlo quienes tengan el enlace.';

  @override
  String linkSnapshot(String date) {
    return 'Muestra el plan tal como era: $date';
  }

  @override
  String get linkRefresh => 'Actualizar';

  @override
  String get linkRefreshed => 'El enlace muestra el plan tal como está ahora';

  @override
  String get linkRevoke => 'Revocar enlace';

  @override
  String linkRevokeTitle(String name) {
    return '¿Revocar el enlace a «$name»?';
  }

  @override
  String get linkRevokeBody =>
      'La página deja de funcionar para todos los que tienen el enlace. Los planes ya añadidos se quedan donde están.';

  @override
  String get linkRevoked => 'Enlace revocado';

  @override
  String get linkNeedsAccount =>
      'Los enlaces viven en un servidor. Inicia sesión en una cuenta para crear uno, o comparte el plan como archivo.';

  @override
  String get linkNotAllowed =>
      'Esta cuenta no puede publicar en este servidor. Aun así puedes compartir el plan como archivo.';

  @override
  String get linkShareFile => 'Compartir como archivo';

  @override
  String get linkFailed =>
      'No se pudo crear el enlace. Revisa tu conexión e inténtalo de nuevo.';

  @override
  String get linkNotOnServer =>
      'Este plan aún no está en el servidor. Espera a que se sincronice e inténtalo de nuevo.';

  @override
  String get linkQrLabel => 'Código QR del enlace';

  @override
  String get myLinksIntro =>
      'Enlaces públicos a tus planes. Cualquiera con un enlace puede abrir su página y añadir el plan.';

  @override
  String get myLinksEmpty => 'Aún no hay enlaces';

  @override
  String get myLinksListed => 'En la biblioteca';

  @override
  String get myLinksLinkOnly => 'Solo enlace';

  @override
  String get myLinksFailed => 'No se pudieron cargar tus enlaces.';

  @override
  String get pasteLinkTitle => 'Abrir un plan compartido';

  @override
  String get pasteLinkBody =>
      'Pega el enlace que te enviaron. Sirve para un plan en cualquier servidor de Sore Today.';

  @override
  String get pasteLinkHint => 'https://…/p/…';

  @override
  String get pasteLinkPaste => 'Pegar';

  @override
  String get pasteLinkOpen => 'Abrir';

  @override
  String get pasteLinkInvalid => 'Esto no es un enlace a un plan compartido.';

  @override
  String get sharedPlanTitle => 'Plan compartido';

  @override
  String sharedPlanBy(String author) {
    return 'De $author';
  }

  @override
  String sharedPlanWeeks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count semanas',
      one: '1 semana',
    );
    return '$_temp0';
  }

  @override
  String get sharedPlanAdd => 'Añadir a mis planes';

  @override
  String get sharedPlanAddBody =>
      'Se añade una copia junto a tus planes. Si ya habías añadido una rutina o un programa desde este enlace, se actualiza.';

  @override
  String get sharedPlanManaged =>
      'Tu coach gestiona tu plan, así que es quien le añade planes. Envíale este enlace.';

  @override
  String get sharedPlanGone =>
      'Este enlace ya no funciona. Su dueño lo retiró o la dirección está mal escrita.';

  @override
  String get sharedPlanUnreachable =>
      'No se pudo cargar el plan. Revisa tu conexión e inténtalo de nuevo.';

  @override
  String get sharedPlanUnsupported =>
      'Este plan necesita una versión más nueva de la app.';

  @override
  String get sharedPlanRetry => 'Reintentar';

  @override
  String get sharedPlanReport => 'Denunciar este plan';

  @override
  String sharedPlanReportByHand(String address) {
    return 'Aquí no hay app de correo. Escribe a $address';
  }

  @override
  String get myLinksProgram => 'Programa';

  @override
  String get myLinksRoutines => 'Rutinas';

  @override
  String get linkWhoSees => 'Quién puede abrirlo';

  @override
  String dayNoteFrom(String coach) {
    return 'Nota de $coach';
  }

  @override
  String get dayNoteFromCoach => 'Nota de tu coach';

  @override
  String get dayNoteMarkRead => 'Marcar como leída';

  @override
  String get dayNoteRead => 'Leída';

  @override
  String get coachModeTitle => 'Soy coach';

  @override
  String get coachModeHint =>
      'Muestra aquí a tus clientes, con sus planes, notificaciones y enlaces de invitación';

  @override
  String coachModeOnWithClients(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Activado mientras tengas $count clientes',
      one: 'Activado mientras tengas 1 cliente',
    );
    return '$_temp0';
  }

  @override
  String get coachPageTitle => 'Tu coach';

  @override
  String get coachPageRow => 'Coach';

  @override
  String coachSince(String date) {
    return 'Es tu coach desde: $date';
  }

  @override
  String get coachTodayNote => 'Hoy';

  @override
  String get coachNoNoteToday => 'No hay nota para hoy.';

  @override
  String get coachEnd => 'Terminar el coaching';

  @override
  String coachEndTitle(String coach) {
    return '¿Terminar el coaching con $coach?';
  }

  @override
  String get coachEndBody =>
      'Tu coach pierde el acceso a tu entrenamiento y recibe un aviso. Tu plan y tus entrenos quedan como están.';

  @override
  String get coachEnded => 'Coaching terminado';

  @override
  String get coachEndFailed =>
      'No se pudo terminar el coaching. Revisa la conexión e inténtalo de nuevo.';

  @override
  String get inviteTitle => 'Invitación de coaching';

  @override
  String inviteFrom(String coach) {
    return '$coach quiere ser tu coach';
  }

  @override
  String get inviteBody =>
      'Tu coach planifica tus entrenos y ve tu entrenamiento y tu peso corporal. El sueño, la preparación, los check-ins y las medidas corporales siguen siendo privados.';

  @override
  String get inviteAccept => 'Aceptar';

  @override
  String inviteAccepted(String coach) {
    return '$coach es ahora tu coach';
  }

  @override
  String get inviteInvalid =>
      'Esta invitación ya no es válida. Pide un enlace nuevo a tu coach.';

  @override
  String get inviteNeedsAccount =>
      'Inicia sesión en tu cuenta en Ajustes para aceptar la invitación.';

  @override
  String get inviteOwn => 'Este es tu propio enlace de invitación.';

  @override
  String programStartsOn(String date) {
    return 'Empieza: $date';
  }

  @override
  String get programNotStarted => 'Programa aún sin empezar';

  @override
  String get startProgramNow => 'Empezar ahora';

  @override
  String get startProgramNowHint => 'Empezarlo hoy mismo';

  @override
  String linkChooseButton(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Enlazar $count rutinas',
      one: 'Enlazar 1 rutina',
      zero: 'Elige rutinas',
    );
    return '$_temp0';
  }

  @override
  String myLinksCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count enlaces',
      one: '1 enlace',
      zero: 'Enlaces',
    );
    return '$_temp0';
  }

  @override
  String get settingsAboutSource => 'Código fuente';

  @override
  String settingsAboutSourceHint(String address) {
    return 'AGPL-3.0 · $address';
  }

  @override
  String liveRecordNotice(String exercise, String weight) {
    return 'Nuevo récord · $exercise · $weight';
  }

  @override
  String get liveRecordExercise => 'este ejercicio';

  @override
  String get liveRecordMedal => 'Récord personal';

  @override
  String get exRepRecords => 'Récords por reps';

  @override
  String get exRepRecordsHint =>
      'El mayor peso logrado para cada número de reps. Una serie cuenta para sus reps y para todas las cifras menores.';

  @override
  String exRepRecordFrom(int reps) {
    return 'de $reps reps';
  }

  @override
  String get histDoAgain => 'Repetir';

  @override
  String get workoutNoteAdd => 'Añadir una nota sobre este entreno';

  @override
  String get workoutNoteTitle => 'Nota del entreno';

  @override
  String get workoutNoteHint => 'Cómo fue, qué cambiar la próxima vez';

  @override
  String get workoutNoteSave => 'Guardar nota';

  @override
  String get rtRoutineNote => 'Nota de la rutina';

  @override
  String get rtRoutineNoteHint =>
      'Se muestra al inicio de cada entreno de esta rutina';

  @override
  String get coachClientsRow => 'Clientes';

  @override
  String coachClientsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count clientes',
      one: '1 cliente',
      zero: 'Aún no hay clientes',
    );
    return '$_temp0';
  }

  @override
  String get coachClientsTitle => 'Clientes';

  @override
  String get coachClientsEmpty =>
      'Aún no hay clientes. Envía un enlace de invitación desde Coaching en la web.';

  @override
  String get coachOffline =>
      'Necesita conexión. Se muestra lo último que se cargó.';

  @override
  String get coachOfflineEmpty =>
      'Necesita conexión. Tus clientes se cargan desde el servidor de tu cuenta.';

  @override
  String get coachActivity => 'Actividad';

  @override
  String get coachActivityEmpty => 'Nada en los últimos 14 días.';

  @override
  String coachFeedFinished(String client, String title) {
    return '$client terminó $title';
  }

  @override
  String coachFeedMissed(String client, String title) {
    return '$client no hizo $title';
  }

  @override
  String get coachFeedMissedSession => 'una sesión planificada';

  @override
  String coachRecords(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count récords',
      one: '1 récord',
    );
    return '$_temp0';
  }

  @override
  String coachLastWorkout(String title, String when) {
    return 'Último: $title, $when';
  }

  @override
  String get coachNoWorkoutYet => 'Aún no hay entrenos';

  @override
  String coachWeekDone(int done, int planned) {
    return '$done de $planned hechos esta semana';
  }

  @override
  String coachWeekDoneUnplanned(int done) {
    String _temp0 = intl.Intl.pluralLogic(
      done,
      locale: localeName,
      other: '$done entrenos esta semana',
      one: '1 entreno esta semana',
      zero: 'Nada hecho esta semana',
    );
    return '$_temp0';
  }

  @override
  String coachProgramWeek(String name, int week, int weeks) {
    return '$name · semana $week de $weeks';
  }

  @override
  String coachProgramWeekOpen(String name, int week) {
    return '$name · semana $week';
  }

  @override
  String get coachProgramPaused => 'En pausa';

  @override
  String get coachProgramEndsSoon => 'Termina pronto';

  @override
  String get coachNoProgram => 'Sin programa en marcha';

  @override
  String get clientThisWeek => 'Esta semana';

  @override
  String get clientRecentWorkouts => 'Entrenos recientes';

  @override
  String get clientNoRecentWorkouts =>
      'No hay entrenos terminados en las últimas cinco semanas.';

  @override
  String get clientWorkoutOpen => 'Sin terminar';

  @override
  String get clientDayMissed => 'No hecho';

  @override
  String get clientNoteUnread => 'Aún sin leer';

  @override
  String get clientAddDayNote => 'Añadir nota';

  @override
  String get clientPrivateNotes => 'Notas privadas';

  @override
  String get clientPrivateNotesHint => 'Solo tú las ves.';

  @override
  String get clientAddPrivateNote => 'Añadir una nota privada';

  @override
  String get clientNoPrivateNotes => 'Aún no hay notas privadas.';

  @override
  String dayNoteEditorTitle(String day) {
    return 'Nota para $day';
  }

  @override
  String dayNoteEditorHint(String client) {
    return '¿Qué debería saber $client para este día?';
  }

  @override
  String get dayNoteDelete => 'Eliminar nota';

  @override
  String get privateNoteEditorTitle => 'Nota privada';

  @override
  String get privateNoteEditorHint => 'Solo tú ves esta nota';

  @override
  String get privateNoteDelete => 'Eliminar nota';

  @override
  String get coachSaveFailed =>
      'No se guardó. Revisa la conexión e inténtalo de nuevo.';

  @override
  String get clientEnd => 'Terminar el coaching';

  @override
  String clientEndTitle(String name) {
    return '¿Terminar el coaching con $name?';
  }

  @override
  String get clientEndBody =>
      'Su plan y su entrenamiento siguen siendo suyos. Tú dejas de verlos y de cambiar su plan, y el cliente recibe un aviso.';

  @override
  String clientEnded(String name) {
    return 'Ya no eres coach de $name';
  }

  @override
  String get clientWorkout => 'Entreno';

  @override
  String get clientExercise => 'Ejercicio';

  @override
  String get clientExerciseSkipped => 'Omitido';

  @override
  String clientExercises(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ejercicios',
      one: '1 ejercicio',
      zero: 'Sin ejercicios',
    );
    return '$_temp0';
  }

  @override
  String get clientNoExercises => 'Sin ejercicios';

  @override
  String get clientNoSets => 'Sin series registradas';

  @override
  String clientSets(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count series',
      one: '1 serie',
      zero: 'Sin series',
    );
    return '$_temp0';
  }

  @override
  String clientWorkSets(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count series efectivas',
      one: '1 serie efectiva',
    );
    return '$_temp0';
  }

  @override
  String clientSetRir(String rir) {
    return 'RIR $rir';
  }

  @override
  String get clientRecordHeaviest => 'Mayor peso';

  @override
  String get clientRecordOneRepMax => 'Mejor 1RM estimado';

  @override
  String get clientRecordReps => 'Más reps';

  @override
  String get clientRecordVolume => 'Mejor volumen de sesión';

  @override
  String get clientRecordTime => 'Más tiempo';

  @override
  String get clientRecordDistance => 'Mayor distancia';

  @override
  String get clientMonth => 'Mes';

  @override
  String get clientMonthBack => 'Mes anterior';

  @override
  String get clientMonthNext => 'Mes siguiente';

  @override
  String get clientLegendDone => 'Hecho';

  @override
  String get clientLegendNote => 'Nota';

  @override
  String get clientPlanSession => 'Planificar una sesión';

  @override
  String get clientPlanTitle => 'Plan';

  @override
  String clientPlanOf(String name) {
    return 'Plan de $name';
  }

  @override
  String get clientPlanLoading => 'Programas y rutinas';

  @override
  String clientPlanCounts(int programs, int routines) {
    String _temp0 = intl.Intl.pluralLogic(
      programs,
      locale: localeName,
      other: '$programs programas',
      one: '1 programa',
      zero: 'Sin programas',
    );
    String _temp1 = intl.Intl.pluralLogic(
      routines,
      locale: localeName,
      other: '$routines rutinas',
      one: '1 rutina',
      zero: 'sin rutinas',
    );
    return '$_temp0 · $_temp1';
  }

  @override
  String clientFollowing(String program) {
    return 'Sigue $program';
  }

  @override
  String get clientFollowingNow => 'Lo sigue ahora';

  @override
  String get clientPrograms => 'Programas';

  @override
  String get clientRoutines => 'Rutinas';

  @override
  String get clientNoPrograms => 'Sin programas';

  @override
  String get clientNoRoutines => 'Sin rutinas';

  @override
  String get clientFolderEmpty => 'No hay rutinas en esta carpeta';

  @override
  String clientProgramShape(int weeks, int days) {
    String _temp0 = intl.Intl.pluralLogic(
      weeks,
      locale: localeName,
      other: '$weeks semanas',
      one: '1 semana',
      zero: 'Sin semanas fijadas',
    );
    String _temp1 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days días',
      one: '1 día',
    );
    return '$_temp0 · $_temp1';
  }

  @override
  String get clientPlanEditHint =>
      'Para cambiar lo que contiene un programa o una rutina, edita tu propia copia y vuelve a asignarla. La copia del cliente se actualiza, no se duplica.';

  @override
  String get clientRemove => 'Quitar del plan';

  @override
  String clientRemoveTitle(String name) {
    return '¿Quitar $name?';
  }

  @override
  String get clientRemoveBody =>
      'Sale del plan del cliente. Los entrenos que hizo con ello se conservan.';

  @override
  String clientRemoved(String name) {
    return 'Quitado: $name';
  }

  @override
  String get clientRunTitle => 'Programa';

  @override
  String clientRunCycle(int cycle) {
    return 'Ciclo $cycle';
  }

  @override
  String clientRunStarted(String day) {
    return 'empezó: $day';
  }

  @override
  String clientRunStarts(String day) {
    return 'empieza: $day';
  }

  @override
  String get clientRunPaused => 'en pausa';

  @override
  String get clientRunPause => 'Pausar';

  @override
  String get clientRunResume => 'Reanudar';

  @override
  String get clientRunStop => 'Detener';

  @override
  String get clientRunPausedDone => 'Programa en pausa';

  @override
  String get clientRunResumed => 'Programa reanudado';

  @override
  String get clientRunStopped => 'Programa detenido';

  @override
  String get clientRunStartTitle => 'Empezar un programa';

  @override
  String get clientRunSwitchTitle => 'Cambiar a otro programa';

  @override
  String get clientRunProgram => 'Programa';

  @override
  String get clientRunStartsOn => 'Empieza el';

  @override
  String get clientRunRestart => 'Desde la semana 1';

  @override
  String get clientRunStart => 'Empezar';

  @override
  String get clientRunSwitch => 'Cambiar';

  @override
  String get clientRunStartedDone => 'Programa empezado';

  @override
  String get coachAccept => 'Aceptar';

  @override
  String get coachDecline => 'Rechazar';

  @override
  String get coachAccepted => 'Solicitud aceptada';

  @override
  String get coachDeclined => 'Solicitud rechazada';

  @override
  String get coachWithdraw => 'Retirar';

  @override
  String get coachWithdrawn => 'Solicitud retirada';

  @override
  String get coachRequestsIncoming => 'Solicitudes para ti';

  @override
  String get coachRequestsSent => 'Solicitudes que enviaste';

  @override
  String coachRequestFrom(String coach) {
    return '$coach quiere ser tu coach';
  }

  @override
  String coachRequestTo(String client) {
    return 'Esperando la respuesta de $client';
  }

  @override
  String get coachRequestExists =>
      'Ya existe una solicitud o un vínculo con este miembro';

  @override
  String get coachRequestGone => 'Esta solicitud ya se respondió';

  @override
  String get coachCycle => 'Ya eres coach de esta persona';

  @override
  String get coachMemberNotFound => 'Ningún miembro tiene ese ID';

  @override
  String get coachMemberInvalid => 'Eso no es un ID de miembro';

  @override
  String get coachMemberSelf => 'Ese es tu propio ID de miembro';

  @override
  String get coachMemberHasCoach => 'Este miembro ya tiene coach';

  @override
  String get coachOfflineChange => 'Necesita conexión. No se cambió nada.';

  @override
  String get coachGivePlan => 'Asignar un plan';

  @override
  String get coachInvite => 'Invitar';

  @override
  String get coachInviteLink => 'Enlace de invitación';

  @override
  String get coachInviteLinkHint =>
      'Muestra el código QR o envía el enlace. Quien lo abra con la sesión iniciada será tu cliente tras confirmarlo.';

  @override
  String get coachInviteMake => 'Crear un enlace de invitación';

  @override
  String get coachInvitesOpen => 'Enlaces abiertos';

  @override
  String coachInviteDates(String made, String ends) {
    return 'Creado: $made · termina: $ends';
  }

  @override
  String get coachInviteRevoke => 'Revocar';

  @override
  String get coachInviteRevoked => 'Enlace revocado';

  @override
  String get coachInviteMember => 'Por ID de miembro';

  @override
  String get coachInviteMemberHint =>
      'Pide a la persona el ID de miembro que aparece en su Perfil. Responde a la solicitud en la app o en la web.';

  @override
  String get coachInviteSend => 'Enviar solicitud';

  @override
  String get coachInviteSent => 'Solicitud enviada';

  @override
  String get coachInviteSheetTitle => 'Tu enlace de invitación';

  @override
  String coachInviteSheetBody(String day) {
    return 'Sirve una vez, hasta: $day.';
  }

  @override
  String get coachInviteQr => 'Código QR del enlace de invitación';

  @override
  String get coachNotifications => 'Notificaciones';

  @override
  String get coachNotificationsEmpty => 'Aún no hay nada';

  @override
  String get coachReadAll => 'Marcar todo como leído';

  @override
  String coachUnread(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count sin leer',
      one: '1 sin leer',
    );
    return '$_temp0';
  }

  @override
  String get coachSomeone => 'Alguien';

  @override
  String coachNoteRequest(String who) {
    return '$who te envió una solicitud de coaching';
  }

  @override
  String coachNoteJoined(String who) {
    return '$who es ahora tu cliente';
  }

  @override
  String coachNoteDeclined(String who) {
    return '$who rechazó tu solicitud de coaching';
  }

  @override
  String coachNoteCoachEnded(String who) {
    return '$who terminó el vínculo de coaching';
  }

  @override
  String coachNoteLeft(String who) {
    return '$who dejó el vínculo de coaching';
  }

  @override
  String coachNoteFinished(String who, String title) {
    return '$who terminó $title';
  }

  @override
  String coachNoteFinishedRecords(String who, String title, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count récords',
      one: '1 récord',
    );
    return '$who terminó $title con $_temp0';
  }

  @override
  String get coachNoteAWorkout => 'un entreno';

  @override
  String get coachNoteOther => 'Novedad de coaching';

  @override
  String coachPlannedOn(String day) {
    return 'Planificado: $day';
  }

  @override
  String get giveWhat => 'Qué';

  @override
  String get giveTo => 'Para';

  @override
  String get giveProgram => 'Programa';

  @override
  String get giveRoutines => 'Rutinas';

  @override
  String get giveFolder => 'Carpeta';

  @override
  String get giveNoPrograms => 'Aún no tienes programas propios';

  @override
  String get giveNoRoutines => 'Aún no tienes rutinas';

  @override
  String get giveNoFolders => 'Aún no tienes carpetas';

  @override
  String get giveAgainHint =>
      'Cada cliente recibe su propia copia. Si la asignas otra vez, se actualiza.';

  @override
  String giveToClients(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Asignar a $count clientes',
      one: 'Asignar a 1 cliente',
      zero: 'Elige clientes',
    );
    return '$_temp0';
  }

  @override
  String giveDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Asignado a $count clientes',
      one: 'Asignado a 1 cliente',
    );
    return '$_temp0';
  }

  @override
  String givePrograms(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count programas',
      one: '1 programa',
    );
    return '$_temp0';
  }

  @override
  String giveRoutinesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count rutinas',
      one: '1 rutina',
    );
    return '$_temp0';
  }

  @override
  String giveFolders(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count carpetas',
      one: '1 carpeta',
    );
    return '$_temp0';
  }

  @override
  String get giveClose => 'Listo';

  @override
  String plannedSheetTitle(String day) {
    return 'Plan para $day';
  }

  @override
  String get plannedStrength => 'Fuerza';

  @override
  String get plannedCardio => 'Cardio';

  @override
  String get plannedRoutine => 'Rutina';

  @override
  String get plannedNoRoutines =>
      'El cliente no tiene rutinas. Asigna una o ponle nombre a la sesión abajo.';

  @override
  String get plannedCardioType => 'Tipo';

  @override
  String get plannedTitle => 'Título';

  @override
  String get plannedMinutes => 'Minutos';

  @override
  String get plannedRemove => 'Quitar sesión';

  @override
  String get plannedRemoveTitle => '¿Quitar esta sesión?';

  @override
  String get plannedRemoveBody =>
      'Sale de la semana del cliente. Los entrenos ya hechos con ella se conservan.';

  @override
  String get plannedRemoved => 'Sesión quitada';

  @override
  String get plannedSaved => 'Sesión guardada';

  @override
  String skipLeftoverTitleOne(String unit, String day, int week) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'Ciclo',
      'other': 'Semana',
    });
    return '$_temp0 $week: queda $day';
  }

  @override
  String skipLeftoverTitleMany(String unit, int week, int count) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'Ciclo',
      'other': 'Semana',
    });
    return '$_temp0 $week: quedan $count días';
  }

  @override
  String skipLeftoverBody(String unit, String days, int next) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'el ciclo',
      'other': 'la semana',
    });
    return 'Ha empezado una nueva semana. Haz ahora $days, o empieza $_temp0 $next.';
  }

  @override
  String skipLeftoverBodyEnd(String days) {
    return 'Ha empezado una nueva semana. Haz ahora $days, o termina aquí el programa.';
  }

  @override
  String skipLeftoverDo(String day) {
    return 'Hacer $day';
  }

  @override
  String skipLeftoverStart(String unit, int week) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'el ciclo',
      'other': 'la semana',
    });
    return 'Empezar $_temp0 $week';
  }

  @override
  String get skipLeftoverFinish => 'Terminar el programa';

  @override
  String get skipLeftoverLater => 'Más tarde';

  @override
  String skipNoticeNext(String unit, String days, String day, int week) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'Ciclo',
      'other': 'Semana',
    });
    return 'Omitido: $days. Siguiente: $_temp0 $week · $day';
  }

  @override
  String skipNoticeEnd(String days) {
    return 'Omitido: $days. El programa está hecho.';
  }

  @override
  String skipNoticeAutoNext(String unit, String days, String day, int week) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'Ciclo',
      'other': 'Semana',
    });
    return 'Empezó una nueva semana. Omitido: $days. Siguiente: $_temp0 $week · $day';
  }

  @override
  String skipNoticeAutoEnd(String days) {
    return 'Empezó una nueva semana. Omitido: $days. El programa está hecho.';
  }

  @override
  String skipNoticeCarriedOn(String unit, String day, int week) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'El ciclo',
      'other': 'La semana',
    });
    return '$_temp0 $week sigue con $day.';
  }

  @override
  String get skipButton => 'Omitir';

  @override
  String skipSheetTitle(String day) {
    return '¿Omitir $day?';
  }

  @override
  String get skipThisDay => 'Omitir este día';

  @override
  String skipRestOfWeek(String unit, int week) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'del ciclo',
      'other': 'de la semana',
    });
    return 'Omitir el resto $_temp0 $week';
  }

  @override
  String skipNextIs(String unit, String day, int week) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'Ciclo',
      'other': 'Semana',
    });
    return 'Siguiente: $_temp0 $week · $day';
  }

  @override
  String get skipEndsProgram => 'Con eso termina el programa';

  @override
  String get skipDoAnyway => 'Hacerlo de todos modos';

  @override
  String get daySkipped => 'Omitido';

  @override
  String skipAnywayNotice(String day) {
    return 'Vuelve a tocar $day.';
  }

  @override
  String skipWeekSkipped(int count) {
    return '$count omitidos';
  }

  @override
  String get settingsWeekLeftover => 'Cuando acaba una semana y quedan días';

  @override
  String get settingsWeekLeftoverAsk => 'Preguntarme';

  @override
  String get settingsWeekLeftoverAskHint =>
      'Hoy pregunta si hacer los días que quedan o empezar la semana siguiente.';

  @override
  String get settingsWeekLeftoverCarryOn => 'Continuar';

  @override
  String get settingsWeekLeftoverCarryOnHint =>
      'Sigue donde lo dejaste: primero van los días que quedan, diga lo que diga el calendario.';

  @override
  String get settingsWeekLeftoverNextWeek => 'Semana siguiente';

  @override
  String get settingsWeekLeftoverNextWeekHint =>
      'Empieza la semana siguiente: los días que quedan se omiten cuando comienza una nueva semana.';

  @override
  String coachProgramStarts(String name, String day) {
    return '$name · empieza: $day';
  }

  @override
  String coachFeedSkipped(String name, int week, String day, String program) {
    return '$name omitió Semana $week · $day de $program';
  }

  @override
  String cardioPlanZone(String amount, int zone) {
    return '$amount zona $zone';
  }

  @override
  String cardioPlanZones(String amount, int from, int to) {
    return '$amount zonas $from–$to';
  }

  @override
  String cardioBlocksDone(int done, int total) {
    return '$done de $total bloques';
  }

  @override
  String cardioBlocksShort(int done, int total) {
    return '$done/$total bloques';
  }

  @override
  String cardioRoundsDone(int done, int total) {
    return '$done de $total rondas';
  }

  @override
  String cardioTimeOf(String done, String total) {
    return '$done de $total';
  }

  @override
  String get summaryIntervals => 'Intervalos';

  @override
  String get summaryBlocks => 'Bloques';

  @override
  String get summaryAvgHeart => 'Frecuencia cardíaca media';

  @override
  String get phaseNotRun => 'Sin hacer';

  @override
  String phaseEditTitle(String phase, String planned) {
    return '$phase · planificado $planned';
  }

  @override
  String get phaseHeartField => 'ppm';

  @override
  String get phaseSave => 'Guardar';

  @override
  String cardioBlockOf(int block, int blocks) {
    return 'Bloque $block de $blocks';
  }

  @override
  String get cardioEndSession => 'Terminar sesión';

  @override
  String get cardioSkipSession => 'Omitir sesión';

  @override
  String cardioIntervalsDone(int done, int total) {
    return 'Intervalos · $done de $total rondas';
  }

  @override
  String get phaseClear => 'Borrar';

  @override
  String get settingsLanguage => 'Idioma';

  @override
  String get settingsLanguagePhone => 'El mismo que el teléfono';

  @override
  String get obLanguageTitle => '¿Qué idioma quieres?';

  @override
  String get obLanguageHint => 'Puedes cambiarlo después en Perfil.';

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
    return '$first y $last';
  }

  @override
  String heartRateBelow(String bpm) {
    return '<$bpm ppm';
  }

  @override
  String heartRateFrom(String bpm) {
    return '$bpm+ ppm';
  }

  @override
  String get heartRateStrap => 'Banda de pecho';

  @override
  String get bandYellow => 'Amarilla';

  @override
  String get bandOrange => 'Naranja';

  @override
  String get bandRed => 'Roja';

  @override
  String get bandPink => 'Rosa';

  @override
  String get bandPurple => 'Morada';

  @override
  String get bandBlue => 'Azul';

  @override
  String get bandGreen => 'Verde';

  @override
  String get bandBrown => 'Marrón';

  @override
  String get bandBlack => 'Negra';

  @override
  String get bandGrey => 'Gris';

  @override
  String get bandOther => 'Banda';

  @override
  String get eqDumbbell => 'Mancuernas';

  @override
  String get eqAdjustableDumbbells => 'Mancuernas ajustables';

  @override
  String get eqDumbbellHandles => 'Mangos de mancuerna para discos';

  @override
  String get eqBarbell => 'Barra';

  @override
  String get eqEzBar => 'Barra EZ';

  @override
  String get eqTrapBar => 'Barra hexagonal';

  @override
  String get eqSafetySquatBar => 'Barra de seguridad para sentadilla';

  @override
  String get eqFixedBarbells => 'Barras de peso fijo';

  @override
  String get eqWeightPlates => 'Discos';

  @override
  String get eqKettlebell => 'Kettlebells';

  @override
  String get eqMedicineBall => 'Balón medicinal';

  @override
  String get eqSlamBall => 'Slam ball';

  @override
  String get eqSandbag => 'Saco de arena';

  @override
  String get eqWeightVest => 'Chaleco lastrado';

  @override
  String get eqDipBelt => 'Cinturón de lastre';

  @override
  String get eqAnkleWeights => 'Tobilleras lastradas';

  @override
  String get eqFlatBench => 'Banco plano';

  @override
  String get eqAdjustableBench => 'Banco ajustable';

  @override
  String get eqInclineBench => 'Banco inclinado';

  @override
  String get eqDeclineBench => 'Banco declinado';

  @override
  String get eqBenchPressStation => 'Puesto de press de banca';

  @override
  String get eqPreacherBench => 'Banco Scott';

  @override
  String get eqSquatRack => 'Rack de sentadillas';

  @override
  String get eqPowerRack => 'Power rack';

  @override
  String get eqSmithMachine => 'Máquina Smith';

  @override
  String get eqPullUpBar => 'Barra de dominadas';

  @override
  String get eqDipStation => 'Estación de fondos';

  @override
  String get eqCaptainsChair => 'Silla del capitán';

  @override
  String get eqRomanChair => 'Banco de hiperextensiones';

  @override
  String get eqGluteHamDeveloper => 'Banco GHD (glúteo e isquios)';

  @override
  String get eqLandmine => 'Landmine';

  @override
  String get eqPlyoBox => 'Cajón pliométrico';

  @override
  String get eqStepPlatform => 'Step';

  @override
  String get eqDualCable => 'Polea doble ajustable';

  @override
  String get eqCableCrossover => 'Cruce de poleas';

  @override
  String get eqSingleCable => 'Polea simple';

  @override
  String get eqLatPulldown => 'Jalón al pecho';

  @override
  String get eqSeatedCableRow => 'Remo sentado en polea';

  @override
  String get eqRopeAttachment => 'Agarre de cuerda';

  @override
  String get eqStraightBarAttachment => 'Agarre de barra recta';

  @override
  String get eqVBarAttachment => 'Agarre en V';

  @override
  String get eqLatBarAttachment => 'Barra para jalón';

  @override
  String get eqDHandles => 'Agarres en D';

  @override
  String get eqAnkleStrap => 'Tobillera para polea';

  @override
  String get eqLegPress => 'Prensa de piernas';

  @override
  String get eqHackSquat => 'Hack squat';

  @override
  String get eqPendulumSquat => 'Sentadilla péndulo';

  @override
  String get eqBeltSquat => 'Belt squat';

  @override
  String get eqLegExtension => 'Extensión de piernas';

  @override
  String get eqSeatedLegCurl => 'Curl femoral sentado';

  @override
  String get eqLyingLegCurl => 'Curl femoral tumbado';

  @override
  String get eqStandingLegCurl => 'Curl femoral de pie';

  @override
  String get eqHipAbductor => 'Máquina de abductores';

  @override
  String get eqHipAdductor => 'Máquina de aductores';

  @override
  String get eqHipThrustMachine => 'Máquina de hip thrust';

  @override
  String get eqGluteKickback => 'Máquina de patada de glúteo';

  @override
  String get eqStandingCalfRaise => 'Elevación de talones de pie';

  @override
  String get eqSeatedCalfRaise => 'Elevación de talones sentado';

  @override
  String get eqChestPress => 'Press de pecho';

  @override
  String get eqInclineChestPress => 'Press de pecho inclinado';

  @override
  String get eqPecDeck => 'Pec deck / deltoides posterior';

  @override
  String get eqShoulderPress => 'Press de hombros';

  @override
  String get eqLateralRaiseMachine => 'Máquina de elevaciones laterales';

  @override
  String get eqRowMachine => 'Máquina de remo con apoyo de pecho';

  @override
  String get eqTBarRow => 'Remo en barra T';

  @override
  String get eqPulldownMachine => 'Jalón con discos';

  @override
  String get eqPulloverMachine => 'Máquina de pullover';

  @override
  String get eqAssistedPullUp => 'Dominadas / fondos asistidos';

  @override
  String get eqBicepCurlMachine => 'Máquina de curl de bíceps';

  @override
  String get eqTricepsMachine => 'Máquina de tríceps / fondos';

  @override
  String get eqBackExtension => 'Máquina de extensión de espalda';

  @override
  String get eqReverseHyper => 'Hiperextensión inversa';

  @override
  String get eqAbCrunchMachine => 'Máquina de abdominales';

  @override
  String get eqRotaryTorso => 'Máquina de rotación de torso';

  @override
  String get eqResistanceBands => 'Bandas elásticas';

  @override
  String get eqLoopBands => 'Bandas de lazo';

  @override
  String get eqPullUpBands => 'Bandas para dominadas asistidas';

  @override
  String get eqSuspensionTrainer => 'Entrenador de suspensión';

  @override
  String get eqRings => 'Anillas';

  @override
  String get eqTreadmill => 'Cinta de correr';

  @override
  String get eqRowingMachine => 'Máquina de remo';

  @override
  String get eqStationaryBike => 'Bicicleta estática';

  @override
  String get eqRecumbentBike => 'Bicicleta reclinada';

  @override
  String get eqSpinBike => 'Bicicleta de spinning';

  @override
  String get eqAirBike => 'Air bike';

  @override
  String get eqElliptical => 'Elíptica';

  @override
  String get eqStairClimber => 'Escaladora';

  @override
  String get eqSkiErg => 'Ski erg';

  @override
  String get eqArmErgometer => 'Ergómetro de brazos';

  @override
  String get eqJumpRope => 'Cuerda para saltar';

  @override
  String get eqPool => 'Piscina';

  @override
  String get eqAbWheel => 'Rueda abdominal';

  @override
  String get eqStabilityBall => 'Fitball';

  @override
  String get eqBosu => 'BOSU';

  @override
  String get eqFoamRoller => 'Rodillo de espuma';

  @override
  String get eqExerciseMat => 'Colchoneta';

  @override
  String get eqSled => 'Trineo de empuje';

  @override
  String get eqBattleRopes => 'Battle ropes';

  @override
  String get eqClimbingRope => 'Cuerda para trepar';

  @override
  String get eqStretchingStrap => 'Correa de estiramiento';

  @override
  String get eqParallettes => 'Paralelas de suelo';

  @override
  String get eqHandGripper => 'Pinza de agarre';

  @override
  String get eqWristRoller => 'Rodillo de muñeca';

  @override
  String get eqTire => 'Neumático';

  @override
  String get eqSledgehammer => 'Mazo';

  @override
  String get permCamera =>
      'Hacer fotos de progreso y fotos de tus propios ejercicios. Se quedan en este iPhone y nunca se suben.';

  @override
  String get permPhotos =>
      'Elegir fotos de progreso y fotos de tus propios ejercicios. Se quedan en este iPhone y nunca se suben.';

  @override
  String get permHealthRead =>
      'Leer tu peso corporal, grasa corporal y masa magra para mostrar su tendencia (se guarda en este iPhone), importar entrenos de otras apps con su frecuencia cardíaca, y leer tu sueño, frecuencia cardíaca, variabilidad de la frecuencia cardíaca, frecuencia respiratoria, oxígeno en sangre, temperatura de la muñeca, pasos, energía activa y VO2 máx. para puntuar tu sueño y cuánto te has recuperado. Si inicias sesión, los entrenos importados se sincronizan con tu cuenta; los datos de sueño, corazón y actividad, solo si lo activas.';

  @override
  String get permHealthWrite =>
      'Guardar en Apple Health tus entrenos terminados, con la ruta de una salida que registraste con GPS, el peso corporal y la grasa corporal.';

  @override
  String get permLocation =>
      'Medir la distancia y dibujar la ruta de una carrera, caminata, salida en bici o de senderismo que elijas registrar con GPS. Tu ubicación solo se lee mientras se graba esa sesión. La ruta no se envía a nuestro servidor; se puede guardar en Apple Health.';

  @override
  String get permLocationAlways =>
      'Sore Today nunca pide tu ubicación todo el tiempo. Solo la lee mientras se graba una salida que elegiste registrar con GPS, también con la pantalla bloqueada.';

  @override
  String get permBluetooth =>
      'Leer la frecuencia cardíaca de tu banda de pecho o brazalete durante los entrenos.';

  @override
  String get permWatchHealthRead =>
      'Mostrar tu frecuencia cardíaca durante un entreno.';

  @override
  String get permWatchHealthWrite =>
      'Guardar tus entrenos con frecuencia cardíaca, calorías, distancia y rutas en Apple Health.';

  @override
  String get permWatchLocation =>
      'Grabar la ruta, la distancia y el ritmo de tus carreras, salidas en bici, senderismo y natación al aire libre.';

  @override
  String get healthPrivacyTitle => 'Cómo usa Sore Today los datos de salud';

  @override
  String get healthPrivacyReads =>
      'Lee el sueño, la frecuencia cardíaca, la frecuencia cardíaca en reposo, la variabilidad de la frecuencia cardíaca, la respiración, el oxígeno en sangre, la temperatura de la piel, los pasos, la energía activa, el VO2 máx., el peso corporal, la grasa corporal, la masa magra y los entrenos de otras apps, para mostrar tu preparación, recuperación, cuerpo y entrenamiento.';

  @override
  String get healthPrivacyWrites =>
      'Escribe los entrenos que terminas, con su distancia y ruta, y el peso corporal y la grasa corporal que registras.';

  @override
  String get healthPrivacyAccount =>
      'Sin cuenta, todo se queda en este teléfono. Con cuenta, los entrenos de otras apps se sincronizan con tu entrenamiento, y los datos de sueño, corazón y actividad solo si activas Sincronizar datos de salud. El peso corporal, la grasa corporal y la masa magra leídos de Health Connect nunca salen de este teléfono.';

  @override
  String get healthPrivacyNever =>
      'Nunca se venden y nunca se usan para publicidad.';

  @override
  String get healthPrivacyOpen => 'Leer la política de privacidad';

  @override
  String get healthPrivacyClose => 'Cerrar';

  @override
  String get waWarmupsDone => 'Calentamiento hecho';

  @override
  String get waSkipSet => 'Omitir serie';

  @override
  String get waAddSet => 'Añadir serie';

  @override
  String get waChangeExercise => 'Cambiar ejercicio';

  @override
  String get waSkipExercise => 'Omitir ejercicio';

  @override
  String get waCompleteExercise => 'Completar ejercicio';

  @override
  String get waEffort => 'Esfuerzo';

  @override
  String get waEndWorkout => 'Terminar entreno';

  @override
  String get waNotes => 'Notas';

  @override
  String get waMoreOnIphone => 'Más en el iPhone';

  @override
  String get waChange => 'Cambiar';

  @override
  String get waRepsInReserve => 'Reps en reserva';

  @override
  String get waDone => 'Listo';

  @override
  String get waSaved => 'Guardado';

  @override
  String waSavedKm(String km) {
    return 'Guardado · $km km';
  }

  @override
  String waStartingNow(String name) {
    return 'Empieza: $name';
  }

  @override
  String waNextIn(String phase) {
    return '$phase en';
  }

  @override
  String get waAboveRange => 'Sobre el rango · afloja';

  @override
  String get waBelowRange => 'Bajo el rango · aprieta';

  @override
  String waAboveZone(String zone) {
    return 'Sobre la zona $zone · afloja';
  }

  @override
  String waBelowZone(String zone) {
    return 'Bajo la zona $zone · aprieta';
  }

  @override
  String get waGoalReached => 'Objetivo alcanzado · sigue o termina';

  @override
  String get waPausedOnIphone => 'En pausa en el iPhone';

  @override
  String get waResumed => 'Reanudado';

  @override
  String get waPaused => 'En pausa';

  @override
  String waOf(String index, String count) {
    return '$index de $count';
  }

  @override
  String get waStillGoing => '¿Sigues entrenando?';

  @override
  String get waNothingLogged => 'Hace rato que no registras nada.';

  @override
  String get waIphoneUnreachable => 'iPhone no disponible.';

  @override
  String get waKeepGoing => 'Seguir';

  @override
  String get waStopOnWatch => 'Parar en el reloj';

  @override
  String get waStopSavesNothing => 'Parar en el reloj no guarda nada en Salud.';

  @override
  String get waNotConnected => 'iPhone sin conectar';

  @override
  String get waNotConnectedKept =>
      'iPhone sin conectar. Las series se guardan en el reloj.';

  @override
  String waZone(String zone) {
    return 'Zona $zone';
  }

  @override
  String waZoneShort(String zone) {
    return 'Z$zone';
  }

  @override
  String get waInRange => 'En rango';

  @override
  String get waBelow => 'Por debajo · aprieta';

  @override
  String get waAbove => 'Por encima · afloja';

  @override
  String get waSuggestedSame => 'Sugerido · igual que la última vez';

  @override
  String get waSuggestedOnly => 'Sugerido · sin última vez';

  @override
  String get waSuggested => 'Sugerido';

  @override
  String get waLastTime => 'Última vez';

  @override
  String get waEnteredOnPhone => 'Escrito en el teléfono';

  @override
  String get waEnteredOther => 'Otros';

  @override
  String get waEnteredShowOthers =>
      'Escrito en el teléfono. Ver sugerido y última vez';

  @override
  String get waUsePhone => 'Usar lo del teléfono';

  @override
  String get waExercises => 'Ejercicios';

  @override
  String waLast(String values) {
    return 'Última $values';
  }

  @override
  String get waElapsed => 'Transcurrido';

  @override
  String get waVolume => 'Volumen';

  @override
  String get waSets => 'Series';

  @override
  String get waHeartRate => 'Pulso';

  @override
  String waHeartRateFrom(String source) {
    return 'Pulso · $source';
  }

  @override
  String get waBackToSet => 'Volver a la serie';

  @override
  String get waReps => 'Reps';

  @override
  String get waWeight => 'Peso';

  @override
  String get waLoad => 'Carga';

  @override
  String get waStopAlert => 'Gira la corona o toca para parar';

  @override
  String get waTimeInZone => 'Tiempo en zona';

  @override
  String get waNextSegment => 'Siguiente tramo';

  @override
  String get waLeft => 'Quedan';

  @override
  String get waDistance => 'Distancia';

  @override
  String get waPace => 'Ritmo';

  @override
  String get waAvgHeartRate => 'Pulso medio';

  @override
  String get waTarget => 'Objetivo';

  @override
  String get waPlan => 'Plan';

  @override
  String get waResume => 'Reanudar';

  @override
  String get waPause => 'Pausar';

  @override
  String get waLockWater => 'Bloqueo agua';

  @override
  String get waZoneAlerts => 'Avisos de zona';

  @override
  String get waEnd => 'Terminar';

  @override
  String get waSkip => 'Omitir';

  @override
  String waNextIs(String name) {
    return 'Siguiente: $name';
  }

  @override
  String get waNothingNext => 'Nada más · última serie hecha';

  @override
  String get waStartingOnIphone => 'Empezando en el iPhone…';

  @override
  String get waWorkout => 'Entreno';

  @override
  String get waOpenOnIphone => 'Abrir en el iPhone';

  @override
  String get waFollow => 'Seguir en el reloj';

  @override
  String get waStart => 'Empezar';

  @override
  String get waIphoneAway => 'iPhone lejos · se sincroniza luego';

  @override
  String get waNeedsIphone => 'Necesita el iPhone';

  @override
  String get waNoProgramDay => 'No hay día del programa que empezar.';

  @override
  String get waStartOnIphone =>
      'Empieza un entreno en tu iPhone y se abrirá aquí.';

  @override
  String get waOpenApp => 'Abre Sore Today en tu iPhone.';

  @override
  String get waComesFromIphone => 'El entreno viene del iPhone.';

  @override
  String get waNext => 'Siguiente';

  @override
  String waSetCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count series',
      one: '1 serie',
    );
    return '$_temp0';
  }

  @override
  String waExerciseCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ejercicios',
      one: '1 ejercicio',
    );
    return '$_temp0';
  }

  @override
  String waSegmentCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tramos',
      one: '1 tramo',
    );
    return '$_temp0';
  }

  @override
  String get waTime => 'Tiempo';

  @override
  String get waFinishWorkout => 'Terminar entreno';

  @override
  String get waDiscard => 'Descartar';

  @override
  String get waFinishOffline =>
      'iPhone sin conectar: Terminar guarda en Salud aquí; el iPhone lo recibe cuando se abra su app.';

  @override
  String get waDiscardQuestion => '¿Descartar este entreno?';

  @override
  String get waDiscardWorkout => 'Descartar entreno';

  @override
  String get waKeepIt => 'Conservarlo';

  @override
  String get waDiscardNote => 'No se guarda nada en Salud ni en el iPhone.';

  @override
  String get waWhere => 'Dónde';

  @override
  String get waPool => 'Piscina';

  @override
  String get waOpenWater => 'Aguas abiertas';

  @override
  String get waOutdoor => 'Exterior';

  @override
  String get waIndoor => 'Interior';

  @override
  String get waHowDidItFeel => '¿Cómo te fue?';

  @override
  String get waCardioDone => 'Cardio hecho';

  @override
  String get waCardio => 'Cardio';

  @override
  String waMinutesShort(String count) {
    return '${count}m';
  }

  @override
  String get waPhaseWarmup => 'Calentamiento';

  @override
  String get waPhaseWork => 'Trabajo';

  @override
  String get waPhaseRest => 'Descanso';

  @override
  String get waPhaseCooldown => 'Vuelta a la calma';

  @override
  String get waPhaseSteady => 'Constante';

  @override
  String waWeek(String week) {
    return 'Semana $week';
  }

  @override
  String waSetNumber(String index, String count) {
    return 'Serie $index/$count';
  }

  @override
  String waWarmupNumber(String index, String count) {
    return 'Calent. $index/$count';
  }

  @override
  String waWarmupNumberShort(String index, String count) {
    return 'C$index/$count';
  }

  @override
  String get waBodyweight => 'PC';

  @override
  String get waTypeSet => 'Serie';

  @override
  String get waTypeWarmup => 'Calentamiento';

  @override
  String get waTypeDrop => 'Drop set';

  @override
  String get waTypePartial => 'Parciales';

  @override
  String get waTypeHold => 'Isometría';

  @override
  String get waTypeMyoRep => 'Myo-rep';

  @override
  String get waTypeExtra => 'Serie extra';

  @override
  String waSetOf(String kind, String index, String count) {
    return '$kind $index de $count';
  }

  @override
  String waBpm(String bpm) {
    return '$bpm ppm';
  }

  @override
  String waBpmUpTo(String bpm) {
    return 'Hasta $bpm ppm';
  }

  @override
  String waBpmFrom(String bpm) {
    return 'Desde $bpm ppm';
  }

  @override
  String get waTalkFull => 'Puedes hablar con frases completas';

  @override
  String get waTalkShort => 'Puedes hablar con frases cortas';

  @override
  String get waTalkFew => 'Solo unas pocas palabras seguidas';

  @override
  String get waTalkNone => 'Demasiado duro para hablar';

  @override
  String waRound(String round, String rounds) {
    return 'Ronda $round de $rounds';
  }

  @override
  String get waToday => 'Hoy';

  @override
  String waTodayIs(String name) {
    return 'Hoy: $name';
  }

  @override
  String get waNothingPlanned => 'Sin entreno planificado';

  @override
  String get waWidgetAbout =>
      'El entreno de hoy, o la serie y el descanso del que está en curso.';

  @override
  String waRestOver(String detail) {
    return 'Descanso terminado · $detail';
  }

  @override
  String get waNotUpdating => 'Sin actualizar · Abre la app';

  @override
  String get waSwapOriginal => 'El ejercicio del plan';

  @override
  String get waSwapPlanned => 'En el plan';

  @override
  String get waSwapElsewhere => 'Otro equipo';

  @override
  String get waSwapSameMuscle => 'Mismo músculo';
}
