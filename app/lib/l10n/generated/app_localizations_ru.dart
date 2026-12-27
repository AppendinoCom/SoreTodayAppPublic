// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Russian (`ru`).
class AppLocalizationsRu extends AppLocalizations {
  AppLocalizationsRu([String locale = 'ru']) : super(locale);

  @override
  String get appName => 'Sore Today';

  @override
  String get ppSearchHint => 'Поиск по названию';

  @override
  String ppCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count плана',
      many: '$count планов',
      few: '$count плана',
      one: '$count план',
    );
    return '$_temp0';
  }

  @override
  String ppShowResults(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Показать $count плана',
      many: 'Показать $count планов',
      few: 'Показать $count плана',
      one: 'Показать $count план',
      zero: 'Ничего не подходит',
    );
    return '$_temp0';
  }

  @override
  String get ppType => 'Тип';

  @override
  String get ppTypePrograms => 'Программы';

  @override
  String get ppTypeOneMuscle => 'Одна группа мышц';

  @override
  String get ppTypeRoutines => 'Шаблоны';

  @override
  String get ppDays => 'Дней в неделю';

  @override
  String ppDaysOf(String days) {
    return '$days дн. в неделю';
  }

  @override
  String ppOr(String first, String last) {
    return '$first или $last';
  }

  @override
  String get ppFor => 'Для кого';

  @override
  String get ppForAnyone => 'Для всех';

  @override
  String get ppForWomen => 'Женщины';

  @override
  String get ppForMen => 'Мужчины';

  @override
  String get ppMadeForWomen => 'Для женщин';

  @override
  String get ppMadeForMen => 'Для мужчин';

  @override
  String get ppAllLevels => 'Любой уровень';

  @override
  String ppLevelRange(String from, String to) {
    return '$from – $to';
  }

  @override
  String get ppNothingTitle => 'Нет плана под все условия';

  @override
  String ppNothingLeaveOut(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Уберите одно из условий:',
      many: 'Уберите одно из условий:',
      few: 'Уберите одно из условий:',
      one: 'Уберите это условие:',
    );
    return '$_temp0';
  }

  @override
  String get ppNothingMore => 'Попробуйте другое название или меньше фильтров.';

  @override
  String get ppInRoutines => 'В ваших шаблонах';

  @override
  String get ppFolderOwned =>
      'У вас уже есть шаблоны из этой папки. Если добавить её снова, появится копия, а ваши останутся как есть.';

  @override
  String get ppPlanOwned =>
      'У вас это уже есть. Если добавить снова, появится копия, а ваш вариант останется как есть.';

  @override
  String ppAddFolder(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count шаблона',
      many: '$count шаблонов',
      few: '$count шаблона',
      one: '$count шаблон',
    );
    return 'Добавить папку: $_temp0';
  }

  @override
  String get ppFolderLoadFailed => 'Не удалось прочитать эту папку.';

  @override
  String get ppAddCopy => 'Добавить ещё копию';

  @override
  String ppAddRoutine(String name) {
    return 'Добавить «$name»';
  }

  @override
  String bpDaysPerWeek(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count дня',
      many: '$count дней',
      few: '$count дня',
      one: '$count день',
    );
    return '$_temp0 в неделю';
  }

  @override
  String bpDaysPerWeekRange(int fewest, int most) {
    return '$fewest–$most дн. в неделю';
  }

  @override
  String get bpOwned => 'В ваших программах';

  @override
  String get bpOwnedNote =>
      'Эта программа у вас уже есть. В вашей копии сохранены недели, циклы и тренировки.';

  @override
  String get bpStart => 'Начать программу';

  @override
  String get bpOpen => 'Открыть мою программу';

  @override
  String bpWeekOf(String unit, int week, String label) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'Цикл',
      'other': 'Неделя',
    });
    return '$_temp0 $week · $label';
  }

  @override
  String get bpLoadFailed => 'Не удалось прочитать эту программу.';

  @override
  String get weekPlanTitle => 'План недели';

  @override
  String get weekThisWeek => 'Эта неделя';

  @override
  String get weekEdit => 'Изменить план';

  @override
  String get weekRestDay => 'День отдыха';

  @override
  String get weekToday => 'Сегодня';

  @override
  String get weekStart => 'Начать';

  @override
  String weekStartRoutine(String routine) {
    return 'Начать «$routine»';
  }

  @override
  String get weekDone => 'Готово';

  @override
  String get weekDoneToday => 'Сделано сегодня';

  @override
  String weekMovedFrom(String day) {
    return 'Перенесено, было: $day';
  }

  @override
  String weekMovedTo(String day) {
    return 'Перенесено на: $day';
  }

  @override
  String get weekMove => 'Перенести на другой день';

  @override
  String weekMoveTitle(String routine) {
    return 'Куда перенести «$routine»';
  }

  @override
  String get weekMoveHere => 'Перенести тренировку сюда';

  @override
  String get weekMoveHereTitle => 'Какую тренировку?';

  @override
  String get weekMoveHint => 'Меняется только эта неделя';

  @override
  String get weekUndoMoves => 'Отменить переносы этой недели';

  @override
  String get weekPlanYourWeek => 'Спланируйте неделю';

  @override
  String get weekPlanYourWeekHint =>
      'Назначьте каждому тренировочному дню шаблон, и на экране «Сегодня» будет видно, что дальше.';

  @override
  String get weekEditorHint =>
      'Выберите шаблон для каждого тренировочного дня; остальные дни — отдых. Перенос тренировки на экране «Сегодня» меняет только эту неделю.';

  @override
  String get weekProgramNote =>
      'Сейчас вы идёте по программе, поэтому «Сегодня» показывает её дни. План недели включится, когда программы нет или она на паузе.';

  @override
  String weekTrainingDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count тренировочного дня в неделю',
      many: '$count тренировочных дней в неделю',
      few: '$count тренировочных дня в неделю',
      one: '$count тренировочный день в неделю',
      zero: 'Тренировочных дней пока нет',
    );
    return '$_temp0';
  }

  @override
  String get weekRoutines => 'Ваши шаблоны';

  @override
  String get weekNoRoutines =>
      'Сначала создайте шаблон: план недели собирается из ваших шаблонов.';

  @override
  String get bodyTitle => 'Вес тела';

  @override
  String get bodyLatest => 'Последнее';

  @override
  String get bodyLog => 'Записать вес';

  @override
  String get bodyLogFirst => 'Запишите вес тела';

  @override
  String get bodyLogFirstHint => 'Следите за ним и за движением к цели';

  @override
  String get bodyNewTitle => 'Новое взвешивание';

  @override
  String get bodyEditTitle => 'Изменить взвешивание';

  @override
  String bodyWeightField(String unit) {
    return 'Вес ($unit)';
  }

  @override
  String get bodyDate => 'Дата';

  @override
  String get bodyInvalid => 'Введите вес';

  @override
  String get bodyReplaces => 'Заменит взвешивание этого дня.';

  @override
  String get bodySave => 'Сохранить';

  @override
  String get bodyDelete => 'Удалить взвешивание';

  @override
  String get bodyDeleted => 'Взвешивание удалено';

  @override
  String get bodyHistory => 'Взвешивания';

  @override
  String get bodyEmpty => 'Взвешиваний пока нет.';

  @override
  String get bodyChartNeedsTwo => 'График появится после второго взвешивания.';

  @override
  String get bodyToday => 'Сегодня';

  @override
  String get bodyYesterday => 'Вчера';

  @override
  String get bodyGoalTitle => 'Целевой вес';

  @override
  String get bodyGoalHint =>
      'Изменения в сторону цели — зелёные, от неё — янтарные.';

  @override
  String get bodyGoalNone => 'Цель не задана';

  @override
  String bodyGoalIs(String weight) {
    return 'Цель: $weight';
  }

  @override
  String bodyGoalLeft(String amount) {
    return 'осталось $amount';
  }

  @override
  String get bodyGoalReached => 'достигнута';

  @override
  String get bodyGoalClear => 'Убрать цель';

  @override
  String get bodyAreaTitle => 'Тело';

  @override
  String get bodyTabWeight => 'Вес';

  @override
  String get bodyTabMeasurements => 'Замеры';

  @override
  String get bodyTabPhotos => 'Фото';

  @override
  String get measureBodyFat => 'Процент жира';

  @override
  String get measureNeck => 'Шея';

  @override
  String get measureShoulders => 'Плечи';

  @override
  String get measureChest => 'Грудь';

  @override
  String get measureWaist => 'Талия';

  @override
  String get measureHips => 'Бёдра';

  @override
  String get measureBicepsLeft => 'Левый бицепс';

  @override
  String get measureBicepsRight => 'Правый бицепс';

  @override
  String get measureForearmLeft => 'Левое предплечье';

  @override
  String get measureForearmRight => 'Правое предплечье';

  @override
  String get measureThighLeft => 'Левое бедро';

  @override
  String get measureThighRight => 'Правое бедро';

  @override
  String get measureCalfLeft => 'Левая икра';

  @override
  String get measureCalfRight => 'Правая икра';

  @override
  String get measureLog => 'Записать замеры';

  @override
  String get measureNewTitle => 'Новые замеры';

  @override
  String get measureNewHint =>
      'Заполните то, что измерили; остальное оставьте пустым.';

  @override
  String get measureEditTitle => 'Изменить замер';

  @override
  String get measureEmpty =>
      'Замеров пока нет. Измеряйтесь время от времени, чтобы видеть, как меняется тело.';

  @override
  String get measureNever => 'Не измерено';

  @override
  String get measureInvalid => 'Введите разумное значение';

  @override
  String get measureReplaces => 'Заменит записанное в этот день.';

  @override
  String get measureDelete => 'Удалить замер';

  @override
  String get measureDeleted => 'Замер удалён';

  @override
  String get measureHistory => 'История';

  @override
  String get measureChartNeedsTwo => 'График появится после второго замера.';

  @override
  String get photoAdd => 'Добавить фото';

  @override
  String get photoTake => 'Сделать фото';

  @override
  String get photoPick => 'Выбрать из галереи';

  @override
  String get photoPrivacy =>
      'Фото прогресса остаются на этом телефоне. Они никогда не загружаются, не синхронизируются и не попадают в резервные копии и экспорт приложения.';

  @override
  String get photoEmpty =>
      'Фото прогресса пока нет. Снимайтесь раз в несколько недель при том же свете и в той же позе.';

  @override
  String get photoPoseFront => 'Спереди';

  @override
  String get photoPoseSide => 'Сбоку';

  @override
  String get photoPoseBack => 'Сзади';

  @override
  String get photoPoseNone => 'Без позы';

  @override
  String get photoPose => 'Поза';

  @override
  String get photoNewTitle => 'Новое фото прогресса';

  @override
  String get photoEditTitle => 'Фото';

  @override
  String get photoCompare => 'Сравнить';

  @override
  String get photoCompareNeedsTwo =>
      'Добавьте фото за два разных дня, чтобы сравнить их.';

  @override
  String get photoDelete => 'Удалить фото';

  @override
  String get photoDeleteConfirm =>
      'Удалить это фото с телефона? Отменить это нельзя.';

  @override
  String get photoCancel => 'Отмена';

  @override
  String get photoDeleted => 'Фото удалено';

  @override
  String get photoFailed =>
      'Не удалось добавить фото. Разрешите доступ к камере или фото в настройках телефона.';

  @override
  String get healthAppleHealth => 'Apple Health';

  @override
  String get healthConnect => 'Health Connect';

  @override
  String healthSync(String store) {
    return 'Синхронизация с $store';
  }

  @override
  String get healthUnavailable => 'Недоступно на этом устройстве.';

  @override
  String get healthNeedsInstall =>
      'Установите или обновите Health Connect, чтобы пользоваться им.';

  @override
  String healthDenied(String store) {
    return 'Доступ не дан. Его можно разрешить в $store.';
  }

  @override
  String get wellnessAllow => 'Разрешить данные сна и сердца';

  @override
  String get wellnessAllowHint =>
      'Сон, ВСР, пульс, дыхание, SpO₂, температура. Только чтение.';

  @override
  String get wellnessDelete => 'Удалить данные самочувствия';

  @override
  String wellnessDeleteHint(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Сохранено $count дня',
      many: 'Сохранено $count дней',
      few: 'Сохранено $count дня',
      one: 'Сохранён $count день',
      zero: 'Ничего не сохранено',
    );
    return '$_temp0';
  }

  @override
  String get wellnessDeleteTitle => 'Удалить данные самочувствия?';

  @override
  String wellnessDeleteBody(String store) {
    return 'С телефона, а при синхронизации и из аккаунта, удалятся все сохранённые ночи и отметки. Тренировки и вес тела останутся. $store хранит свои данные отдельно.';
  }

  @override
  String hbUse(String store) {
    return 'Использовать $store';
  }

  @override
  String hbUseSub(String store) {
    return 'Берите вес из $store или записывайте здесь';
  }

  @override
  String hbOffer(String store) {
    return 'Весы или другое приложение сохраняют данные в $store? Берите оттуда вес, процент жира и безжировую массу. Они останутся на этом телефоне.';
  }

  @override
  String hbOn(String store) {
    return 'Вес, процент жира и безжировая масса берутся из $store и остаются на этом телефоне. Вес, записанный здесь, важнее за свой день.';
  }

  @override
  String hbNothing(String store) {
    return 'Из $store ничего не пришло. Если ваш вес там есть, проверьте, что Sore Today может его читать: приложение «Здоровье», ваш профиль, затем «Приложения».';
  }

  @override
  String hbNothingAndroid(String store) {
    return 'Из $store ничего не пришло. Если ваш вес там есть, проверьте, что Sore Today может его читать, в разрешениях приложений $store.';
  }

  @override
  String hbNothingSub(String store) {
    return 'В $store пока ничего. Запишите вес здесь';
  }

  @override
  String hbFailed(String store) {
    return 'Не удалось открыть $store';
  }

  @override
  String hbFrom(String store) {
    return '$store';
  }

  @override
  String hbSheetFromStore(String store) {
    return 'Этот вес из $store: изменить или удалить его можно там. Вес, сохранённый здесь, заменит его за этот день.';
  }

  @override
  String hbStop(String store) {
    return 'Не читать из $store';
  }

  @override
  String get hbComposition => 'Состав тела';

  @override
  String get hbBodyFat => 'Процент жира';

  @override
  String get hbLeanMass => 'Безжировая масса';

  @override
  String get hbFatMass => 'Жировая масса';

  @override
  String get hbFatMassHint =>
      'Вес, умноженный на процент жира, за дни, где есть оба значения.';

  @override
  String hbChangeSince(String change, String day) {
    return '$change с $day';
  }

  @override
  String hbNoneRecent(String day) {
    return '$day · за последние 3 месяца данных нет';
  }

  @override
  String get hbReadAll => 'Прочитать всё заново';

  @override
  String hbReadingNow(String store) {
    return 'Читаем $store…';
  }

  @override
  String get hbReadJustNow => 'Обновлено только что';

  @override
  String get hbReadUnderMinute => 'Прочитано меньше минуты назад';

  @override
  String hbReadMinutesAgo(int minutes) {
    return 'Прочитано $minutes мин назад';
  }

  @override
  String hbReadHoursAgo(int hours) {
    return 'Прочитано $hours ч назад';
  }

  @override
  String hbReadOn(String day) {
    return 'Прочитано: $day';
  }

  @override
  String hbReadNothingNew(String store) {
    return 'В $store нет нового';
  }

  @override
  String hbReadNew(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count нового значения',
      many: '$count новых значений',
      few: '$count новых значения',
      one: '$count новое значение',
    );
    return '$_temp0';
  }

  @override
  String hbReadFailed(String store) {
    return 'Сейчас не удалось прочитать $store. Потяните вниз, чтобы повторить.';
  }

  @override
  String get hbSumWeight => 'Вес';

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
    return '$count пропущено как маловероятные';
  }

  @override
  String hbSumTitle(String store, String parts) {
    return 'Прочитано из $store: $parts';
  }

  @override
  String get remindGroup => 'План и напоминания';

  @override
  String get remindWeekPlanHint => 'Шаблон на каждый тренировочный день';

  @override
  String get remindWorkout => 'Напоминание о тренировке';

  @override
  String get remindWorkoutHint =>
      'В дни, когда тренировка запланирована, но ещё не начата';

  @override
  String get remindTime => 'Напомнить в';

  @override
  String get remindDenied =>
      'Уведомления для Sore Today выключены. Разрешите их в настройках системы.';

  @override
  String get remindTitle => 'Пора тренироваться';

  @override
  String get remindBody => 'На сегодня запланирована тренировка.';

  @override
  String get remindKeepAwake => 'Не гасить экран';

  @override
  String get ciRemindTitle => 'Утренняя отметка';

  @override
  String get ciRemindBody => 'Как самочувствие сегодня? Три коротких вопроса.';

  @override
  String get ciRemindRow => 'Напоминание об отметке';

  @override
  String ciRemindAt(String time) {
    return 'Напомнить в $time';
  }

  @override
  String get ciRemindHint =>
      'Одно уведомление, пока сегодняшняя отметка не сделана.';

  @override
  String get ciRemindNeedsCheckIn =>
      'Приходит, пока включена ежедневная отметка.';

  @override
  String get remindKeepAwakeHint => 'Пока открыта тренировка';

  @override
  String get rtFreeWorkout => 'Свободная тренировка';

  @override
  String get rtEmptyWorkoutTitle => 'Добавьте первое упражнение';

  @override
  String get rtEmptyWorkoutBody =>
      'Тренируйте сегодня что хотите. В конце тренировку можно сохранить как шаблон.';

  @override
  String get rtReorderExercises => 'Изменить порядок упражнений';

  @override
  String get rtReorder => 'Изменить порядок';

  @override
  String get rtReorderHint => 'Перетащите упражнение на нужное место.';

  @override
  String get rtDiscardWorkout => 'Удалить тренировку';

  @override
  String get workoutPause => 'Приостановить тренировку';

  @override
  String get workoutResumeAction => 'Продолжить тренировку';

  @override
  String get workoutPaused => 'На паузе';

  @override
  String get workoutPausedBody => 'Часы тренировки и таймер отдыха стоят.';

  @override
  String get workoutResume => 'Продолжить';

  @override
  String get rtDiscardWorkoutTitle => 'Удалить эту тренировку?';

  @override
  String get rtDiscardWorkoutBody => 'Всё, что в ней записано, будет удалено.';

  @override
  String get rtSaveAsRoutine => 'Сохранить как шаблон';

  @override
  String get rtRoutineSaved => 'Сохранено в ваши шаблоны';

  @override
  String get rtUpdateRoutine => 'Обновить шаблон';

  @override
  String get rtUpdateRoutineBody => 'Вы тренировались не так, как в шаблоне.';

  @override
  String get rtRoutineUpdated => 'Шаблон обновлён';

  @override
  String get rtRoutineName => 'Название шаблона';

  @override
  String get rtRoutineNameHint => 'напр. Верх тела';

  @override
  String get rtSegmentProgram => 'Программа';

  @override
  String get rtSegmentRoutines => 'Шаблоны';

  @override
  String get rtNoRoutinesTitle => 'Шаблонов пока нет';

  @override
  String get rtNoRoutinesBody =>
      'Шаблон — это тренировка, которую вы повторяете: упражнения с подходами. Создайте свой или возьмите готовый.';

  @override
  String get rtNewRoutine => 'Новый шаблон';

  @override
  String get rtEditRoutine => 'Изменить шаблон';

  @override
  String get rtRoutineEmptyBody =>
      'Добавьте упражнения, из которых состоит шаблон.';

  @override
  String get rtRoutinesHint =>
      'Нажмите на шаблон, чтобы открыть · перетащите, чтобы изменить порядок';

  @override
  String get rtBrowseTemplates => 'Готовые шаблоны';

  @override
  String get rtStart => 'Начать';

  @override
  String get rtStartWorkout => 'Начать тренировку';

  @override
  String get rtRoutineOptions => 'Действия с шаблоном';

  @override
  String get rtNewFolder => 'Новая папка';

  @override
  String get rtFolderName => 'Название папки';

  @override
  String get rtRenameFolder => 'Переименовать папку';

  @override
  String get rtRenameFolderAction => 'Переименовать';

  @override
  String get rtDeleteFolder => 'Удалить папку';

  @override
  String rtDeleteFolderTitle(String name) {
    return 'Удалить «$name»?';
  }

  @override
  String get rtDeleteFolderBody =>
      'Папка исчезнет, а её шаблоны останутся вне папок.';

  @override
  String get rtFolderOptions => 'Действия с папкой';

  @override
  String get rtNotInFolder => 'Не в папке';

  @override
  String get rtMoveToFolder => 'Переместить в папку';

  @override
  String get rtNoFolder => 'Без папки';

  @override
  String rtFolderCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count шаблона',
      many: '$count шаблонов',
      few: '$count шаблона',
      one: '$count шаблон',
      zero: 'Пусто',
    );
    return '$_temp0';
  }

  @override
  String rtCollapseFolder(String name) {
    return 'Свернуть «$name»';
  }

  @override
  String rtExpandFolder(String name) {
    return 'Развернуть «$name»';
  }

  @override
  String get rtFoldersHint =>
      'Нажмите на шаблон, чтобы открыть · перетаскивайте шаблоны и папки, чтобы менять порядок и место';

  @override
  String get rtDeleteRoutine => 'Удалить';

  @override
  String rtDeleteRoutineTitle(String name) {
    return 'Удалить «$name»?';
  }

  @override
  String get rtDeleteRoutineBody => 'Тренировки по нему останутся в истории.';

  @override
  String get rtRoutineNotFound => 'Этого шаблона здесь больше нет.';

  @override
  String rtLastTrained(String date) {
    return 'Последняя тренировка: $date';
  }

  @override
  String get rtAddToRoutines => 'Добавить в мои шаблоны';

  @override
  String get rtAddToPrograms => 'Добавить в мои программы';

  @override
  String rtRoutineAdded(String name) {
    return '«$name» добавлен в ваши шаблоны';
  }

  @override
  String rtProgramStarted(String name) {
    return '«$name» теперь ваша программа';
  }

  @override
  String rtDayCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count дня',
      many: '$count дней',
      few: '$count дня',
      one: '$count день',
    );
    return '$_temp0';
  }

  @override
  String get rtStartEmptyWorkout => 'Начать пустую тренировку';

  @override
  String get rtTodayTitle => 'Готовы тренироваться?';

  @override
  String get rtMyRoutines => 'Мои шаблоны';

  @override
  String get rtAllRoutines => 'Все шаблоны';

  @override
  String get rtWorkoutInProgress => 'Идёт тренировка';

  @override
  String get rtOtherWorkout => 'Другая тренировка';

  @override
  String get rtOtherWorkoutBody =>
      'Потренируйте сегодня что-то другое. Программа останется там, где она есть.';

  @override
  String get rtOpenWorkoutTitle => 'Тренировка уже идёт';

  @override
  String rtOpenWorkoutBody(String name) {
    return '«$name» ещё не закончена.';
  }

  @override
  String get rtFinishAndStartNew => 'Закончить её и начать новую';

  @override
  String get rtContinueWorkout => 'Продолжить тренировку';

  @override
  String get leaveWorkoutTitle => 'Выйти из тренировки?';

  @override
  String get leaveWorkoutBody =>
      'Она будет идти, пока вы её не закончите или не удалите.';

  @override
  String get keepWorkoutRunning => 'Оставить тренировку идти';

  @override
  String get workoutInProgressResume => 'Продолжить';

  @override
  String get workoutPausedBarTitle => 'Тренировка на паузе';

  @override
  String get workoutPausedBarOpen => 'Открыть';

  @override
  String get workoutInProgressBarHint => 'Открыть текущую тренировку';

  @override
  String rtPausedBodyPlain(String day) {
    return 'Ваше место сохранено: когда вернётесь, следующим будет «$day».';
  }

  @override
  String get editProgramTitle => 'Изменить программу';

  @override
  String get editDayTitle => 'Изменить день';

  @override
  String get editEdit => 'Изменить';

  @override
  String get editClose => 'Закрыть';

  @override
  String get editDone => 'Готово';

  @override
  String get editAdd => 'Добавить';

  @override
  String get editCreate => 'Создать';

  @override
  String get editSaved => 'Программа сохранена';

  @override
  String get editFewer => 'Меньше';

  @override
  String get editMore => 'Больше';

  @override
  String get editDragHandle => 'Перетащите, чтобы изменить порядок';

  @override
  String get editDuplicate => 'Дублировать';

  @override
  String editCopyName(String name) {
    return '$name (копия)';
  }

  @override
  String get editDiscard => 'Не сохранять';

  @override
  String get editDiscardTitle => 'Отменить изменения?';

  @override
  String get editDiscardBody => 'То, что вы здесь изменили, не сохранено.';

  @override
  String get unsavedTitle => 'Сохранить изменения?';

  @override
  String get unsavedKeepEditing => 'Вернуться к правке';

  @override
  String get editCannotSave =>
      'Пока нельзя сохранить. Проверьте названия программы и её дней.';

  @override
  String get editNameRequired => 'Дайте название.';

  @override
  String get editProblemProgramName => 'У программы должно быть название';

  @override
  String get editProblemDayName => 'У каждого дня должно быть название';

  @override
  String get editProblemNoDays => 'Добавьте хотя бы один день';

  @override
  String get editDayName => 'Название дня';

  @override
  String get editExtraSets => 'Можно добавлять подходы';

  @override
  String get editDayHint =>
      'Нажмите — подходы · удерживайте или тяните — порядок · смахните — убрать';

  @override
  String get editDayEmptyTitle => 'Упражнений пока нет';

  @override
  String get editDayEmptyBody => 'Пока упражнений нет, это день отдыха.';

  @override
  String get editAddExercise => 'Добавить упражнение';

  @override
  String get editExerciseOptions => 'Действия с упражнением';

  @override
  String get editSets => 'Изменить подходы';

  @override
  String get editReplaceExercise => 'Заменить упражнение';

  @override
  String get editSupersetWithNext => 'В суперсет со следующим';

  @override
  String get editLeaveSuperset => 'Убрать из суперсета';

  @override
  String get editSupersetOptions => 'Действия с суперсетом';

  @override
  String get editSupersetAdd => 'Добавить упражнение в суперсет';

  @override
  String get editSupersetUnlink => 'Разъединить';

  @override
  String get editSupersetRemove => 'Убрать суперсет';

  @override
  String get editSupersetRemoved => 'Суперсет убран.';

  @override
  String get editSupersetHelp =>
      'По одному подходу каждого упражнения подряд — это раунд, затем отдых.';

  @override
  String get editRounds => 'Раунды';

  @override
  String get editRoundRest => 'Отдых после каждого раунда';

  @override
  String editRoundNumber(int number) {
    return 'Раунд $number';
  }

  @override
  String get editAddRound => 'Добавить раунд';

  @override
  String get editRemoveRound => 'Убрать раунд';

  @override
  String editSupersetRounds(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count раунда',
      many: '$count раундов',
      few: '$count раунда',
      one: '$count раунд',
    );
    return '$_temp0';
  }

  @override
  String editSupersetRest(String rest) {
    return 'отдых $rest после каждого раунда';
  }

  @override
  String get editRemoveExercise => 'Убрать';

  @override
  String editExerciseRemoved(String name) {
    return '«$name» убрано';
  }

  @override
  String get editWarmups => 'Разминочные подходы';

  @override
  String get editAllSets => 'Все подходы';

  @override
  String get editAddSet => 'Добавить подход';

  @override
  String get editRemoveSet => 'Убрать подход';

  @override
  String get editRepsHint => 'Повторы, напр. 8-12';

  @override
  String get editTimeHint => 'Время, напр. 30 с';

  @override
  String get editTextHint => 'Цель';

  @override
  String get editRirTooltip => 'Целевое усилие (RIR)';

  @override
  String get editRirNone => 'Без RIR';

  @override
  String get editRirNoneLong => 'Без цели по RIR';

  @override
  String get editRirFailure => 'RIR 0 · до отказа';

  @override
  String get editRestTooltip => 'Отдых после подхода';

  @override
  String get editRestNone => 'Отдых не задан';

  @override
  String get editIntensityHint =>
      'Добавляется после последнего рабочего подхода: дроп-сеты, частичные повторы, мио-повторы, удержания.';

  @override
  String get editFieldTarget => 'Цель';

  @override
  String get editPercentAdd => 'Вес в % от 1ПМ';

  @override
  String get editPercentField => '% от 1ПМ';

  @override
  String get editPercentHint => '75-80';

  @override
  String get editPercentMaxOf => '1ПМ в упражнении';

  @override
  String get editPercentMaxAnother => 'Другое упражнение';

  @override
  String editPercentMaxKnown(String weight) {
    return '≈ $weight по последним 4 месяцам';
  }

  @override
  String get editPercentMaxUnknown =>
      'Пока неизвестно: нет недавних подходов на 12 повторов и меньше';

  @override
  String get editPercentMaxBodyweight =>
      'Упражнение с собственным весом: вес не рассчитывается';

  @override
  String get editFieldLoad => 'Нагрузка';

  @override
  String get editFieldLoadHint => '-25%';

  @override
  String get editFieldRange => 'Амплитуда';

  @override
  String get editFieldRangeHint => 'напр. половина в растяжении';

  @override
  String get editFieldSeconds => 'Секунды';

  @override
  String get editFieldPosition => 'Положение';

  @override
  String get editFieldPositionHint => 'напр. в растяжении';

  @override
  String get editFieldTechnique => 'Техника';

  @override
  String get editFieldTechniqueHint => 'напр. отдых-пауза';

  @override
  String get editNotes => 'Заметки';

  @override
  String get editRestNote => 'Отдых словами';

  @override
  String get editRestNoteHint => 'напр. 2–3 мин';

  @override
  String get editSlotNote => 'Заметка к упражнению';

  @override
  String get editSlotNoteHint => 'Подсказка к этому упражнению в этот день';

  @override
  String get editReachTitle => 'Для каких недель это изменение?';

  @override
  String editReachThisWeek(int week) {
    return 'Только неделя $week';
  }

  @override
  String get editReachThisWeekHint => 'Остальные недели останутся как есть.';

  @override
  String editReachFromThisWeek(int week) {
    return 'Начиная с недели $week';
  }

  @override
  String editReachFromThisWeekHint(int week, int last) {
    return 'Недели $week–$last. Предыдущие останутся как есть.';
  }

  @override
  String get editReachEveryWeek => 'Каждая неделя';

  @override
  String editReachEveryWeekHint(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Все $count недели, включая уже пройденные.',
      many: 'Все $count недель, включая уже пройденные.',
      few: 'Все $count недели, включая уже пройденные.',
      one: 'Вся программа.',
    );
    return '$_temp0';
  }

  @override
  String get editReachCycleNote =>
      'Новый цикл повторит программу неделя за неделей в том виде, в каком вы её здесь оставите.';

  @override
  String get editProgramName => 'Название программы';

  @override
  String get editProgramNameHint => 'напр. Верх / Низ';

  @override
  String get editProgramSummary => 'Кратко';

  @override
  String get editProgramSummaryHint => 'Пара строк о программе';

  @override
  String get editProgramDescription => 'Описание';

  @override
  String get editProgramDescriptionHint =>
      'Как по ней заниматься и как прогрессировать';

  @override
  String get editDays => 'Дни';

  @override
  String editDaysOfWeek(int week) {
    return 'Дни такими, какие они в неделе $week. Нажмите, чтобы открыть упражнения.';
  }

  @override
  String get editNoDays => 'Дней пока нет. Добавьте первый.';

  @override
  String get editAddDay => 'Добавить день';

  @override
  String get editDayOptions => 'Действия с днём';

  @override
  String get editDayExercises => 'Изменить упражнения';

  @override
  String get editDayKept =>
      'В этот день записаны тренировки, поэтому он остаётся. Уберите упражнения, и он станет днём отдыха.';

  @override
  String get editRemoveDay => 'Убрать день';

  @override
  String editDayRemoved(String name) {
    return '«$name» убрано';
  }

  @override
  String get editPickWeek => 'Показать другую неделю';

  @override
  String get editPlanByWeeks => 'План по неделям';

  @override
  String get editPlanByWeeksBody =>
      'Для плана, который меняется от недели к неделе: блоки, разгрузки, прогрессия. Без недель это просто набор шаблонов.';

  @override
  String get editAddWeeks => 'Добавить недели';

  @override
  String get editAddWeek => 'Добавить неделю';

  @override
  String get editWeeksCount => 'Недели';

  @override
  String get editDaysCount => 'Дни';

  @override
  String get editBlockName => 'Название блока';

  @override
  String get editBlockNameHint => 'напр. База, Разгрузка';

  @override
  String editWholeBlock(int first, int last) {
    return 'Переименовать весь блок (недели $first–$last)';
  }

  @override
  String get editWeekNote => 'Заметка к неделе';

  @override
  String get editWeekNoteHint => 'О чём эта неделя';

  @override
  String get editRemoveWeek => 'Убрать неделю';

  @override
  String get editWeekLocked =>
      'Недели этого цикла, в которые вы уже тренировались, остаются на месте, чтобы записи не оторвались от своей недели.';

  @override
  String editWeekDuplicated(int week, int copy) {
    return 'Неделя $week скопирована как неделя $copy';
  }

  @override
  String editWeekRemoved(int week) {
    return 'Неделя $week убрана';
  }

  @override
  String get editNoSchedule =>
      'Без привязки к дням: дни идут по порядку, когда бы вы ни тренировались.';

  @override
  String get editSetSchedule => 'Распределить по дням недели';

  @override
  String get editRemoveSchedule => 'Убрать расписание';

  @override
  String editScheduleDay(String weekday) {
    return 'Что тренировать: $weekday';
  }

  @override
  String get editReset => 'Вернуть импортированную версию';

  @override
  String get editResetTitle => 'Сбросить программу?';

  @override
  String get editResetBody =>
      'План станет таким, каким был при импорте. Записи останутся. Ничего не сохранится, пока вы не нажмёте «Сохранить».';

  @override
  String get editResetConfirm => 'Сбросить';

  @override
  String get editNewProgram => 'Новая программа';

  @override
  String get dayPlanned => 'Запланировано';

  @override
  String exerciseCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count упражнения',
      many: '$count упражнений',
      few: '$count упражнения',
      one: '$count упражнение',
    );
    return '$_temp0';
  }

  @override
  String aboutMinutes(int minutes) {
    return '≈ $minutes мин';
  }

  @override
  String restSeconds(int seconds) {
    return '$seconds с';
  }

  @override
  String restMinutes(String minutes) {
    return '$minutes мин';
  }

  @override
  String durationMinutes(int minutes) {
    return '$minutes мин';
  }

  @override
  String durationHours(int hours, String minutes) {
    return '$hours ч $minutes мин';
  }

  @override
  String get warmupEmptyBar => 'пустой гриф';

  @override
  String get intensityLight => 'легко';

  @override
  String get intensityModerate => 'умеренно';

  @override
  String get intensityHeavy => 'тяжело';

  @override
  String tempoLabel(String tempo) {
    return 'темп $tempo';
  }

  @override
  String get extraSetsAllowed => 'можно добавлять подходы';

  @override
  String planRest(String rest) {
    return 'отдых $rest';
  }

  @override
  String get viewPlan => 'Посмотреть план';

  @override
  String pausedSince(String date) {
    return 'С $date';
  }

  @override
  String pausedBody(String unit, String day, int week) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'цикл',
      'other': 'неделя',
    });
    return 'Ваше место сохранено: когда вернётесь, следующим будет «$day», $_temp0 $week.';
  }

  @override
  String pausedBodyDone(String unit) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'Этот проход завершён',
      'other': 'Этот цикл завершён',
    });
    return '$_temp0. Возобновите программу, чтобы начать следующий.';
  }

  @override
  String get resumeProgram => 'Возобновить программу';

  @override
  String cycleLabel(String unit, int cycle) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'Проход',
      'other': 'Цикл',
    });
    return '$_temp0 $cycle';
  }

  @override
  String cycleDoneSummary(String unit, int done, int total) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'проход',
      'other': 'цикл',
    });
    return 'Сделано тренировок: $done из $total. Начните следующий $_temp0, чтобы пройти программу снова; этот останется в истории.';
  }

  @override
  String startCycle(String unit, int cycle) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'проход',
      'other': 'цикл',
    });
    return 'Начать $_temp0 $cycle';
  }

  @override
  String lookBack(String unit) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'проход',
      'other': 'цикл',
    });
    return 'Оглянуться на $_temp0';
  }

  @override
  String get planOfTheDay => 'План на день';

  @override
  String moreExercises(int count) {
    return '+ ещё $count';
  }

  @override
  String get thisWeek => 'Эта неделя';

  @override
  String workoutsOf(int done, int total) {
    return '$done/$total';
  }

  @override
  String dayNumber(int number) {
    return 'День $number';
  }

  @override
  String weekNote(String unit, int week) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'цикл',
      'other': 'неделя',
    });
    return 'Заметка: $_temp0 $week';
  }

  @override
  String get lastWorkout => 'Последняя тренировка';

  @override
  String get dayToday => 'сегодня';

  @override
  String get dayYesterday => 'вчера';

  @override
  String daysAgo(int days) {
    return '$days дн. назад';
  }

  @override
  String programAdded(String program) {
    return '«$program» добавлена в ваши программы';
  }

  @override
  String get obSkipSetup => 'Пропустить настройку';

  @override
  String get obSkip => 'Пропустить';

  @override
  String get obBack => 'Назад';

  @override
  String get obContinue => 'Продолжить';

  @override
  String obProgress(int step, int total) {
    return 'Шаг $step из $total';
  }

  @override
  String get obWelcomeTitle => 'Добро пожаловать в Sore Today';

  @override
  String get obWelcomeBody =>
      'Все ваши тренировки в одном месте. Вот что здесь можно:';

  @override
  String get obWelcomeProgram => 'Идти по программе';

  @override
  String get obWelcomeProgramHint =>
      'Неделя за неделей, с готовыми подходами, повторами и усилием.';

  @override
  String get obWelcomeRoutines => 'Собирать свои шаблоны';

  @override
  String get obWelcomeRoutinesHint =>
      'Сохраняйте любимые тренировки и начинайте их одним касанием.';

  @override
  String get obWelcomeSmart => 'Получить умную тренировку';

  @override
  String get obWelcomeSmartHint =>
      'Под зал, где вы сейчас, и мышцы, которые отдохнули.';

  @override
  String get obWelcomeProgress => 'Следить за прогрессом';

  @override
  String get obWelcomeProgressHint =>
      'Каждый подход и рекорд, и как растёт ваша сила.';

  @override
  String get obWelcomeStart => 'Начнём настройку';

  @override
  String get obWelcomeTime => 'Займёт около минуты. Всё можно изменить потом.';

  @override
  String get obGoalTitle => 'Какая у вас главная цель?';

  @override
  String get obGoalHint =>
      'Так мы предложим подходящие программы и тренировки.';

  @override
  String get obGoalLoseFat => 'Сбросить жир';

  @override
  String get obGoalLoseFatHint =>
      'Тренируйтесь регулярно и сохраняйте силу, пока сушитесь.';

  @override
  String get obGoalGeneral => 'Общая форма';

  @override
  String get obGoalGeneralHint =>
      'Быть в форме, хорошо двигаться и оставаться здоровым.';

  @override
  String get obGoalMuscle => 'Набрать мышцы';

  @override
  String get obGoalMuscleHint =>
      'Растите мышцы за счёт достаточного объёма тренировок.';

  @override
  String get obGoalStrength => 'Стать сильнее';

  @override
  String get obGoalStrengthHint => 'Поднимать больше в базовых упражнениях.';

  @override
  String get obExpTitle => 'Как давно вы тренируетесь с весами?';

  @override
  String get obExpHint => 'Чтобы начать с подходящего уровня.';

  @override
  String get obExpBeginner => 'Только начинаю';

  @override
  String get obExpBeginnerHint => 'Меньше года или с сегодняшнего дня.';

  @override
  String get obExpIntermediate => 'Уже какое-то время';

  @override
  String get obExpIntermediateHint =>
      'От года до трёх лет регулярных тренировок.';

  @override
  String get obExpAdvanced => 'Много лет';

  @override
  String get obExpAdvancedHint => 'Больше трёх лет, и свои цифры вы знаете.';

  @override
  String get obDaysTitle => 'Сколько дней в неделю вы можете тренироваться?';

  @override
  String get obDaysHint =>
      'Будьте реалистами: регулярность важнее идеального плана.';

  @override
  String obDaysCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count дня',
      many: '$count дней',
      few: '$count дня',
      one: '$count день',
    );
    return '$_temp0 в неделю';
  }

  @override
  String get obDays2Hint => 'Всё тело, два раза в неделю';

  @override
  String get obDays3Hint => 'Классика для начала';

  @override
  String get obDays4Hint => 'Верх и низ тела, по два раза';

  @override
  String get obDays5Hint => 'Больше времени на каждую мышцу';

  @override
  String get obDays6Hint => 'Для самых увлечённых';

  @override
  String get obPlaceTitle => 'Где вы тренируетесь?';

  @override
  String get obPlaceHint =>
      'Мы настроим ваш зал, и вы увидите только те упражнения, которые там можно делать.';

  @override
  String get obPlaceCommercial => 'Обычный зал';

  @override
  String get obPlaceCommercialHint => 'Штанги, тренажёры, блоки и гантели.';

  @override
  String get obPlaceHome => 'Домашний зал';

  @override
  String get obPlaceHomeHint => 'Гантели, скамья, резиновые ленты и турник.';

  @override
  String get obPlaceHotel => 'Отель или поездка';

  @override
  String get obPlaceHotelHint => 'Небольшой зал с гантелями и скамьёй.';

  @override
  String get obPlaceBodyweight => 'Только собственный вес';

  @override
  String get obPlaceBodyweightHint => 'Совсем без оборудования.';

  @override
  String get obPlaceFooter =>
      'Оборудование можно изменить в любой момент: Настройки → Залы.';

  @override
  String get obGymNameCommercial => 'Мой зал';

  @override
  String get obGymNameHome => 'Домашний зал';

  @override
  String get obGymNameHotel => 'Зал в отеле';

  @override
  String get obGymNameBodyweight => 'Собственный вес';

  @override
  String get obHistoryTitle => 'Перенесите свою историю';

  @override
  String get obHistoryHint =>
      'Пришли из другого приложения? Возьмите тренировки с собой, и рекорды с прогрессом останутся.';

  @override
  String get srcHevyHow =>
      'В Hevy откройте Profile → Settings → Export & Import Data → Export Workouts и сохраните файл CSV в «Файлы».';

  @override
  String get srcStrongHow =>
      'В Strong откройте Profile → Settings → Export Strong Data и сохраните файл CSV в «Файлы».';

  @override
  String get srcFitNotesHow =>
      'В FitNotes откройте Settings → Spreadsheet Export, экспортируйте тренировки в CSV и сохраните файл в «Файлы».';

  @override
  String get srcFitbodHow =>
      'В Fitbod откройте Settings → Export Workout Data и сохраните файл CSV в «Файлы».';

  @override
  String get srcSoreToday => 'SoreToday (старое приложение)';

  @override
  String get srcSoreTodayHow =>
      'В старом приложении SoreToday откройте Settings → Export progress и сохраните файл. С ним перейдут программа, записи и заметки.';

  @override
  String get srcSoreTodayCsvHow =>
      'В Sore Today откройте «Настройки» → «Экспорт CSV» и сохраните файл. Выберите workouts.csv (если пришёл .zip, сначала распакуйте его).';

  @override
  String get srcChooseFile => 'Выбрать файл экспорта';

  @override
  String get srcFresh => 'Начинаю с нуля';

  @override
  String get srcFreshHint =>
      'Переносить нечего. Записи начнутся с первой тренировки.';

  @override
  String srcImportedTitle(String app) {
    return 'Импортировано из $app';
  }

  @override
  String srcImportedWorkouts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count тренировки',
      many: '$count тренировок',
      few: '$count тренировки',
      one: '$count тренировка',
    );
    return '$_temp0';
  }

  @override
  String srcImportedExercises(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count нового упражнения',
      many: '$count новых упражнений',
      few: '$count новых упражнения',
      one: '$count новое упражнение',
    );
    return '$_temp0';
  }

  @override
  String srcImportedSets(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count подхода',
      many: '$count подходов',
      few: '$count подхода',
      one: '$count подход',
    );
    return '$_temp0';
  }

  @override
  String get srcScreenTitle => 'Импорт из другого приложения';

  @override
  String get srcScreenHint =>
      'Выберите приложение, где ваши тренировки. Ничего не сохранится, пока вы не проверите, что придёт.';

  @override
  String get obStartTitle => 'С чего хотите начать?';

  @override
  String get obStartHint =>
      'Выберите одно. Остальное — в одном касании на экране «Сегодня».';

  @override
  String get obStartProgram => 'Идти по готовой программе';

  @override
  String get obStartProgramHint =>
      'Возьмите проверенный план, и приложение подскажет, что делать каждый день.';

  @override
  String get obStartSmart => 'Получить умную тренировку';

  @override
  String get obStartSmartHint =>
      'Новая тренировка каждый день — под ваш зал, цель и восстановление.';

  @override
  String get obStartRoutine => 'Собрать свой шаблон';

  @override
  String get obStartRoutineHint =>
      'Выберите упражнения и сохраните их как шаблон.';

  @override
  String get obStartWorkout => 'Просто начать тренировку';

  @override
  String get obStartWorkoutHint =>
      'Начните с пустой и добавляйте упражнения по ходу.';

  @override
  String get todayMorning => 'Доброе утро';

  @override
  String get todayAfternoon => 'Добрый день';

  @override
  String get todayEvening => 'Добрый вечер';

  @override
  String get todayStatusNew => 'Пора провести первую тренировку.';

  @override
  String get todayStatusDone => 'Отличная работа. Отдыхайте.';

  @override
  String get todayStartTitle => 'Начать тренировку';

  @override
  String get todayStartBody =>
      'Начните с пустой и добавляйте упражнения по ходу или выберите один из шаблонов ниже.';

  @override
  String get gsTitle => 'Начало работы';

  @override
  String gsProgress(int done, int total) {
    return 'Готово $done из $total';
  }

  @override
  String get gsHide => 'Скрыть';

  @override
  String get gsGym => 'Настройте свой зал';

  @override
  String get gsGymHint =>
      'Будут видны только упражнения, которые там можно делать.';

  @override
  String get gsPlan => 'Выберите программу или создайте шаблон';

  @override
  String get gsPlanHint => 'План наготове, старт в одно касание.';

  @override
  String get gsImport => 'Импортируйте историю';

  @override
  String get gsImportHint => 'Из Hevy, Strong, FitNotes, Fitbod или SoreToday.';

  @override
  String get gsWorkout => 'Запишите первую тренировку';

  @override
  String get gsWorkoutHint => 'Начните сейчас и добавляйте упражнения по ходу.';

  @override
  String get gsDone => 'Готово';

  @override
  String get rtEmptyTitle => 'Что такое шаблон?';

  @override
  String get rtEmptyBody =>
      'Сохранённая тренировка: ваши упражнения и подходы, старт в одно касание.';

  @override
  String get rtCreateRoutine => 'Создать шаблон';

  @override
  String get settingsSetupAgain => 'Пройти настройку ещё раз';

  @override
  String get settingsSetupAgainHint =>
      'Цель, зал и история, как при первом запуске.';

  @override
  String get dayNotFound => 'Этого дня нет в программе.';

  @override
  String get restDayBody =>
      'День отдыха. Тренировать нечего: восстановление — часть плана.';

  @override
  String finishedOn(String date) {
    return 'Завершено $date';
  }

  @override
  String startedOn(String date) {
    return 'Начато $date';
  }

  @override
  String setsLoggedTotal(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Записано $count подхода',
      many: 'Записано $count подходов',
      few: 'Записано $count подхода',
      one: 'Записан $count подход',
    );
    return '$_temp0';
  }

  @override
  String get viewInHistory => 'смотреть в истории';

  @override
  String setsLogged(int logged, int planned) {
    return '$logged/$planned подх.';
  }

  @override
  String supersetLabel(String group) {
    return 'Суперсет $group';
  }

  @override
  String get workingSets => 'Рабочие подходы';

  @override
  String get intensitySets => 'Интенсивные подходы';

  @override
  String get trainThisNext => 'Сделать этот день следующим';

  @override
  String get resumeToTrainTitle => 'Программа на паузе';

  @override
  String get resumeToTrainBody =>
      'Если начать эту тренировку, программа возобновится.';

  @override
  String get resumeAndStart => 'Возобновить и начать';

  @override
  String get actionCancel => 'Отмена';

  @override
  String get aboutProgram => 'О программе';

  @override
  String get aboutRoutines => 'О шаблонах';

  @override
  String programVersion(String version) {
    return 'v$version';
  }

  @override
  String cycleProgress(String unit) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'прохода',
      'other': 'цикла',
    });
    return 'Прогресс $_temp0';
  }

  @override
  String get intensityTechniques => 'Приёмы интенсивности';

  @override
  String get weeklySchedule => 'Расписание недели';

  @override
  String weeksTitle(String unit) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'Циклы',
      'other': 'Недели',
    });
    return '$_temp0';
  }

  @override
  String get currentWeek => 'Текущая';

  @override
  String get manageProgram => 'Управление программой';

  @override
  String get pauseProgram => 'Приостановить программу';

  @override
  String get pauseProgramHint =>
      'На время перерыва или тренировок вне программы. Ваше место сохранится.';

  @override
  String get resumeProgramHint => 'Продолжить с того места, где остановились.';

  @override
  String startCycleHint(String unit) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'цикл',
      'other': 'неделя',
    });
    String _temp1 = intl.Intl.selectLogic(unit, {
      'cycle': 'проход',
      'other': 'цикл',
    });
    return 'Программа начнётся снова: $_temp0 1. Этот $_temp1 останется в истории.';
  }

  @override
  String restartCycle(String unit, int cycle) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'проход',
      'other': 'цикл',
    });
    return 'Начать заново $_temp0 $cycle';
  }

  @override
  String restartCycleHint(String unit, int count) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'прохода',
      'other': 'цикла',
    });
    String _temp1 = intl.Intl.selectLogic(unit, {
      'cycle': 'прохода',
      'other': 'цикла',
    });
    String _temp2 = intl.Intl.selectLogic(unit, {
      'cycle': 'прохода',
      'other': 'цикла',
    });
    String _temp3 = intl.Intl.selectLogic(unit, {
      'cycle': 'прохода',
      'other': 'цикла',
    });
    String _temp4 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Удалит $count тренировки этого $_temp0 и начнёт его заново.',
      many: 'Удалит $count тренировок этого $_temp1 и начнёт его заново.',
      few: 'Удалит $count тренировки этого $_temp2 и начнёт его заново.',
      one: 'Удалит $count тренировку этого $_temp3 и начнёт его заново.',
    );
    return '$_temp4';
  }

  @override
  String restartCycleNothing(String unit) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'проходе',
      'other': 'цикле',
    });
    return 'В этом $_temp0 пока ничего не записано.';
  }

  @override
  String get programLibrary => 'Программы';

  @override
  String get programLibraryHint =>
      'Перейти на другую программу или импортировать.';

  @override
  String nextCycleTitle(String unit, int cycle) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'проход',
      'other': 'цикл',
    });
    return 'Начать $_temp0 $cycle?';
  }

  @override
  String nextCycleBody(String unit, int cycle) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'цикл',
      'other': 'неделя',
    });
    String _temp1 = intl.Intl.selectLogic(unit, {
      'cycle': 'проход',
      'other': 'цикл',
    });
    return 'Программа начнётся снова: $_temp0 1. Всё, что вы записали ($_temp1 $cycle), останется в истории.';
  }

  @override
  String get nextCycleConfirm => 'Начать';

  @override
  String restartCycleTitle(String unit, int cycle) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'проход',
      'other': 'цикл',
    });
    return 'Начать заново $_temp0 $cycle?';
  }

  @override
  String restartCycleBody(String unit, int count) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'прохода',
      'other': 'цикла',
    });
    String _temp1 = intl.Intl.selectLogic(unit, {
      'cycle': 'прохода',
      'other': 'цикла',
    });
    String _temp2 = intl.Intl.selectLogic(unit, {
      'cycle': 'прохода',
      'other': 'цикла',
    });
    String _temp3 = intl.Intl.selectLogic(unit, {
      'cycle': 'прохода',
      'other': 'цикла',
    });
    String _temp4 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Будет удалено $count тренировки этого $_temp0 со всеми записанными подходами.',
      many:
          'Будет удалено $count тренировок этого $_temp1 со всеми записанными подходами.',
      few:
          'Будут удалены $count тренировки этого $_temp2 со всеми записанными подходами.',
      one:
          'Будет удалена $count тренировка этого $_temp3 со всеми записанными подходами.',
    );
    String _temp5 = intl.Intl.selectLogic(unit, {
      'cycle': 'проходы',
      'other': 'циклы',
    });
    return '$_temp4 Другие $_temp5 и ваши заметки останутся. Отменить это нельзя.';
  }

  @override
  String get restartCycleConfirm => 'Удалить и начать заново';

  @override
  String get noProgramTitle => 'Программы пока нет';

  @override
  String get noProgramBody =>
      'Программа планирует тренировки неделя за неделей: какие дни, какие упражнения, сколько подходов и с каким усилием. Выберите готовую, и приложение подскажет, что делать каждый день.';

  @override
  String get noProgramBrowse => 'Смотреть программы';

  @override
  String get importProgram => 'Импорт из файла';

  @override
  String get libraryEmpty =>
      'На этом устройстве пока нет программ. Импортируйте файл программы или экспорт SoreToday.';

  @override
  String get importNotAProgram =>
      'Этот файл — не программа и не экспорт SoreToday.';

  @override
  String get programActive => 'Активна';

  @override
  String get programOptions => 'Действия с программой';

  @override
  String get useProgram => 'Выбрать эту программу';

  @override
  String get deleteProgram => 'Удалить программу';

  @override
  String switchProgramTitle(String program) {
    return 'Перейти на «$program»?';
  }

  @override
  String switchProgramBody(String current) {
    return '«$current» сохранит свой цикл и записи, вернуться можно в любой момент.';
  }

  @override
  String get switchProgramBodyFirst =>
      'Вы будете заниматься по этой программе.';

  @override
  String get switchProgramConfirm => 'Переключить';

  @override
  String deleteProgramTitle(String program) {
    return 'Удалить «$program»?';
  }

  @override
  String get deleteProgramBody => 'Программа будет удалена с этого устройства.';

  @override
  String deleteProgramBodyLogged(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count тренировки по ней останутся',
      many: '$count тренировок по ней останутся',
      few: '$count тренировки по ней останутся',
      one: '$count тренировка по ней останется',
    );
    return 'Программа и ваши изменения в её плане будут удалены. $_temp0 в истории.';
  }

  @override
  String get deleteProgramConfirm => 'Удалить';

  @override
  String weekCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count недели',
      many: '$count недель',
      few: '$count недели',
      one: '$count неделя',
    );
    return '$_temp0';
  }

  @override
  String cycleCount(int count, int days) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count цикла',
      many: '$count циклов',
      few: '$count цикла',
      one: '$count цикл',
    );
    return '$_temp0 по $days дн.';
  }

  @override
  String trainingDayCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count тренировочного дня',
      many: '$count тренировочных дней',
      few: '$count тренировочных дня',
      one: '$count тренировочный день',
    );
    return '$_temp0';
  }

  @override
  String trainingDayRange(int fewest, int most) {
    return '$fewest–$most тренировочных дн.';
  }

  @override
  String workoutCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count тренировки',
      many: '$count тренировок',
      few: '$count тренировки',
      one: '$count тренировка',
    );
    return '$_temp0';
  }

  @override
  String runPosition(int cycle, int week, int weeks) {
    return 'Цикл $cycle · неделя $week из $weeks';
  }

  @override
  String weekTitle(int week) {
    return 'Неделя $week';
  }

  @override
  String get programPaused => 'Программа на паузе';

  @override
  String get restDay => 'День отдыха';

  @override
  String get startWorkout => 'Начать тренировку';

  @override
  String get continueWorkout => 'Продолжить тренировку';

  @override
  String get openWorkout => 'Открыть тренировку';

  @override
  String get upNext => 'Дальше';

  @override
  String get dayDone => 'Готово';

  @override
  String get dayInProgress => 'Идёт';

  @override
  String cycleDoneTitle(String unit) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'Проход завершён',
      'other': 'Цикл завершён',
    });
    return '$_temp0';
  }

  @override
  String get importing => 'Импортируем…';

  @override
  String get importNotAnExport => 'Этот файл — не экспорт SoreToday.';

  @override
  String get importFailed => 'Импорт не удался. Ничего не изменено.';

  @override
  String importDone(String program, int workouts, int sets, int notes) {
    return 'Импортировано: «$program», тренировок $workouts, подходов $sets, заметок $notes';
  }

  @override
  String get loadFailed => 'При загрузке данных что-то пошло не так.';

  @override
  String get retry => 'Повторить';

  @override
  String get plateChangeSettings => 'Изменить грифы и блины';

  @override
  String get settingsDataResultRoutines => 'Шаблоны';

  @override
  String get settingsDataResultGyms => 'Залы';

  @override
  String warmupCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count разминочного',
      many: '$count разминочных',
      few: '$count разминочных',
      one: '$count разминочный',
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
      other: '$count подхода',
      many: '$count подходов',
      few: '$count подхода',
      one: '$count подход',
    );
    return '$_temp0';
  }

  @override
  String rirTarget(String rir) {
    return 'RIR $rir';
  }

  @override
  String get setTypeWarmup => 'Разминка';

  @override
  String get setTypeDrop => 'Дроп-сет';

  @override
  String get setTypePartial => 'Частичные';

  @override
  String get setTypeHold => 'Удержание';

  @override
  String get setTypeMyoRep => 'Мио-повторы';

  @override
  String get setTypeExtension => 'Продление';

  @override
  String ruleTipUp(String step, int reps) {
    return '+$step: во всех подходах $reps';
  }

  @override
  String ruleTipDoubleUp(String step, int reps) {
    return '+$step: в последнем подходе $reps повт.';
  }

  @override
  String get ruleTipClimb => 'тот же вес, на повтор больше';

  @override
  String ruleTipHold(int misses, int limit) {
    return 'не хватило повторов, ещё раз ($misses из $limit)';
  }

  @override
  String ruleTipReset(int misses) {
    String _temp0 = intl.Intl.pluralLogic(
      misses,
      locale: localeName,
      other: '$misses неудачи подряд',
      many: '$misses неудач подряд',
      few: '$misses неудачи подряд',
      one: 'не хватило повторов',
    );
    return 'сброс −10 %: $_temp0';
  }

  @override
  String ruleTipRepsUp(int reps) {
    return '+1 повтор: во всех подходах $reps';
  }

  @override
  String ruleTipRepsHold(int reps) {
    return 'ещё раз, каждый подход до $reps';
  }

  @override
  String ruleTipTimeUp(int seconds) {
    return '+$seconds с: удержали во всех подходах';
  }

  @override
  String get ruleTipTimeHold => 'один подход вышел короче, ещё раз';

  @override
  String ruleTipTimeReset(int misses) {
    return 'сброс −10 %: недодержали раз подряд: $misses';
  }

  @override
  String ruleRepsTarget(int reps) {
    return '$reps повт.';
  }

  @override
  String get ruleLabel => 'Прогрессия';

  @override
  String get ruleSheetTitle => 'Правило прогрессии';

  @override
  String get ruleRoutineHint =>
      'Для всех упражнений здесь; любому можно задать своё.';

  @override
  String get ruleNone => 'Обычные подсказки';

  @override
  String get ruleNoneHelp =>
      'Подсказки к каждому подходу: вес и повторы по вашим лучшим подходам, как в SoreToday.';

  @override
  String get ruleLinear => 'Линейная';

  @override
  String get ruleLinearHelp =>
      'Цель взята во всех подходах: в следующий раз на шаг тяжелее.';

  @override
  String get ruleDouble => 'Двойная прогрессия';

  @override
  String get ruleDoubleHelp =>
      'Идите вверх по диапазону повторов, затем добавьте вес и начните снизу.';

  @override
  String get ruleGreyskull => 'Greyskull LP';

  @override
  String get ruleGreyskullHelp =>
      'Последний подход до максимума; 10+ повторов — двойной шаг, неудача – −10 %.';

  @override
  String get ruleTime => 'Добавлять время';

  @override
  String get ruleTimeHelp =>
      'Удержали всё время в каждом подходе: в следующий раз на 5 с дольше.';

  @override
  String ruleInheritRoutine(String rule) {
    return 'Как в шаблоне: $rule';
  }

  @override
  String ruleInheritDay(String rule) {
    return 'Как в дне: $rule';
  }

  @override
  String get ruleInheritHelp => 'По правилу, заданному для всех упражнений.';

  @override
  String get ormTitle => 'Расчётный 1ПМ';

  @override
  String ormFrom(String weight, int reps, String date) {
    return 'по подходу $weight × $reps · $date';
  }

  @override
  String get ormNone => 'Пока нет подходов на 12 повторов и меньше.';

  @override
  String get ormCap => 'Больше 12 повторов — без оценки.';

  @override
  String get ormCalculator => 'Калькулятор';

  @override
  String ormWeight(String unit) {
    return 'Вес ($unit)';
  }

  @override
  String get ormReps => 'Повторы';

  @override
  String ormResult(String weight) {
    return '1ПМ ≈ $weight';
  }

  @override
  String get ormTable => 'Веса на 1–12 повторов';

  @override
  String ormRepsShort(int reps) {
    return '$reps×';
  }

  @override
  String get tipApply => 'Взять эту подсказку';

  @override
  String tipWarmup(int percent) {
    return '$percent% рабочего веса';
  }

  @override
  String get tipWarmupHistory => 'ваша разминка в прошлый раз';

  @override
  String get tipWarmupHistoryScaled => 'ваша разминка, под сегодняшний вес';

  @override
  String get tipWarmupAdjusted => 'по вашей разминке';

  @override
  String get tipHistoryIncrease => 'в прошлый раз верх диапазона';

  @override
  String get tipHistoryDecrease => 'в прошлый раз ниже диапазона';

  @override
  String tipAimHigher(int reps) {
    String _temp0 = intl.Intl.pluralLogic(
      reps,
      locale: localeName,
      other: 'больше $reps повтора',
      many: 'больше $reps повторов',
      few: 'больше $reps повторов',
      one: 'больше $reps повтора',
    );
    return '$_temp0';
  }

  @override
  String get tipSynced => 'одинаково во всех подходах';

  @override
  String get tipSessionIncrease => 'последний подход был лёгким';

  @override
  String get tipSessionTopHit => 'в последнем подходе верх диапазона';

  @override
  String get tipSessionCarry => 'как в последнем подходе';

  @override
  String get tipSessionDecrease => 'в последнем подходе не хватило';

  @override
  String get tipWarmupIncrease => 'сегодня разминка идёт легко';

  @override
  String get tipWarmupDecrease => 'сегодня разминка легче';

  @override
  String get tipWarmupBased => 'по сегодняшней разминке';

  @override
  String tipDeload(int percent) {
    return 'разгрузка, $percent% обычного';
  }

  @override
  String get tipReadinessHold => 'без прибавки из-за готовности';

  @override
  String get tipReadinessLighter => 'сегодня легче';

  @override
  String tipPercent(String percent, String max) {
    return '$percent% от максимума $max';
  }

  @override
  String percentShare(String percent) {
    return '$percent%';
  }

  @override
  String percentOfMax(String percent) {
    return '$percent% 1ПМ';
  }

  @override
  String percentOfExercise(String percent, String exercise) {
    return '$percent% от «$exercise»';
  }

  @override
  String get tipAfterBreak => 'после перерыва';

  @override
  String tipDerived(int percent) {
    return '$percent% рабочего подхода';
  }

  @override
  String get tipDerivedSame => 'как в рабочем подходе';

  @override
  String tipDeloadBanner(String rir) {
    return 'Разгрузка · RIR $rir или больше. Сегодня легче.';
  }

  @override
  String tipBreakBanner(int days) {
    return 'С последней тренировки прошло $days дн. Пока не добавляйте вес.';
  }

  @override
  String get tipReferenceUse => 'Сделать новой точкой отсчёта';

  @override
  String get tipReferenceUndo => 'Новая точка отсчёта · Отменить';

  @override
  String get tipReferenceTitle => 'Сделать сегодня новой точкой отсчёта?';

  @override
  String tipReferenceBody(String exercise) {
    return 'Подсказки для «$exercise» будут считаться с сегодняшней тренировки. Старые результаты останутся в истории.';
  }

  @override
  String get tipReferenceConfirm => 'Сделать';

  @override
  String get weeklyProgressTitle => 'По сравнению с прошлой неделей';

  @override
  String weeklyProgressBody(
    int previousWeek,
    String previousWeight,
    int week,
    String weight,
    String change,
  ) {
    return 'Последний рабочий подход, тот же день:\nНеделя $previousWeek: $previousWeight\nНеделя $week: $weight\nИзменение: $change';
  }

  @override
  String get refTitle => 'Точка отсчёта прогресса';

  @override
  String get refAll =>
      'Для подсказок и значений в пустых подходах учитываются все ваши тренировки.';

  @override
  String refFrom(String date) {
    return 'Отсчёт с тренировки $date. Более ранние не учитываются в подсказках и значениях пустых подходов, но остаются в истории.';
  }

  @override
  String get refClear => 'Учитывать все';

  @override
  String get refMove => 'Сдвинуть';

  @override
  String get refChoose => 'Выбрать тренировку';

  @override
  String get refPickTitle => 'С какой тренировки считать?';

  @override
  String get refPickHint =>
      'Учитываются эта тренировка и все после неё; более ранние — нет.';

  @override
  String get plateButton => 'Блины';

  @override
  String get plateTitle => 'Блины';

  @override
  String get plateEzBar => 'EZ-гриф';

  @override
  String get plateSmithBar => 'Гриф Смита';

  @override
  String get plateTrapBar => 'Трэп-гриф';

  @override
  String get plateNoBar => 'Без грифа';

  @override
  String plateSum(String bar, String side) {
    return '$bar + $side на сторону';
  }

  @override
  String get platePerSide => 'На сторону';

  @override
  String get platePerSideDumbbell => 'На сторону гантели';

  @override
  String get plateNone => 'Без блинов, только гриф.';

  @override
  String plateCount(int count, String plate) {
    return '$count × $plate';
  }

  @override
  String plateNotExact(String weight) {
    return '$weight вашими блинами не набрать.';
  }

  @override
  String plateUnderBar(String weight) {
    return '$weight легче пустого грифа.';
  }

  @override
  String plateUse(String weight) {
    return 'Взять $weight';
  }

  @override
  String workoutProgress(int done, int total) {
    return 'Подходы: $done из $total';
  }

  @override
  String get workoutMenu => 'Действия с тренировкой';

  @override
  String get workoutEmpty => 'В этой тренировке ничего не запланировано.';

  @override
  String get workoutGone => 'Этой тренировки больше нет.';

  @override
  String get resetWorkout => 'Сбросить тренировку';

  @override
  String get resetWorkoutTitle => 'Начать эту тренировку заново?';

  @override
  String get resetWorkoutBody =>
      'Всё, что в ней записано, пропущено или заменено, будет удалено.';

  @override
  String get summaryTitle => 'Кратко';

  @override
  String get summaryDuration => 'Время';

  @override
  String get summaryVolume => 'Объём';

  @override
  String get summaryExercises => 'Упражнения';

  @override
  String get summarySets => 'Подходы';

  @override
  String summaryRecords(String names) {
    return 'Новый рекорд: $names';
  }

  @override
  String get sheetCancel => 'Отмена';

  @override
  String get sheetSave => 'Сохранить';

  @override
  String get sheetDone => 'Готово';

  @override
  String setsDone(int done, int total) {
    return '$done/$total';
  }

  @override
  String get badgeAlternative => 'Альт';

  @override
  String badgeSuperset(int position, int total) {
    return 'СС $position/$total';
  }

  @override
  String get badgeSkipped => 'Пропущено';

  @override
  String get badgeCompleted => 'Выполнено';

  @override
  String get supersetGroupLabel => 'Суперсет';

  @override
  String supersetWithRest(String rest) {
    return 'Суперсет · отдых $rest после раунда';
  }

  @override
  String get exerciseMenu => 'Действия с упражнением';

  @override
  String get actionSwap => 'Заменить';

  @override
  String get actionEquipmentTaken => 'Место занято';

  @override
  String takenTitle(String equipment) {
    return 'Занято: $equipment';
  }

  @override
  String takenSetsToDo(String name, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'осталось $count подхода',
      many: 'осталось $count подходов',
      few: 'осталось $count подхода',
      one: 'остался $count подход',
    );
    return '$name · $_temp0';
  }

  @override
  String get takenLater => 'Позже в этой тренировке';

  @override
  String takenDoFirst(String name) {
    return 'Сначала «$name»';
  }

  @override
  String takenThenBack(String name) {
    return 'Потом вернуться к «$name»';
  }

  @override
  String get takenInstead => 'Сейчас что-то другое';

  @override
  String takenLastTime(String set) {
    return 'в прошлый раз $set';
  }

  @override
  String get takenNotDone => 'ещё не делали';

  @override
  String get takenSwapped => 'Заменено на эту тренировку';

  @override
  String takenMoved(String name, String first) {
    return '«$name» идёт после «$first»';
  }

  @override
  String get actionLogging => 'Как записывать подходы';

  @override
  String get actionEditSets => 'Изменить подходы';

  @override
  String get editScopeTitle => 'Сохранить это изменение';

  @override
  String get editScopeToday => 'Только сегодня';

  @override
  String get editScopeRoutine => 'Сегодня и в шаблоне';

  @override
  String get editScopeProgram => 'Сегодня и в следующих тренировках программы';

  @override
  String get editScopeProgramDetail =>
      'У следующих недель останутся свои плановые подходы. Новая цель RIR сдвинется на тот же шаг в каждой неделе; остальное изменится там, где план совпадал с сегодняшним.';

  @override
  String get actionAddNote => 'Добавить заметку';

  @override
  String get actionVideo => 'Видео';

  @override
  String get actionExerciseHistory => 'История';

  @override
  String get actionSkip => 'Пропустить';

  @override
  String get skipExercise => 'Пропустить упражнение';

  @override
  String get actionUnskip => 'Всё-таки сделать';

  @override
  String get actionCompleteExercise => 'Завершить упражнение';

  @override
  String get actionReopenExercise => 'Открыть упражнение снова';

  @override
  String get actionResetExercise => 'Сбросить';

  @override
  String get resetExerciseTitle => 'Сбросить это упражнение?';

  @override
  String get resetExerciseBody =>
      'Записанные подходы этого упражнения в тренировке будут удалены.';

  @override
  String get actionRemoveFromWorkout => 'Убрать из тренировки';

  @override
  String removeExerciseTitle(String name) {
    return 'Убрать «$name»?';
  }

  @override
  String removeExerciseBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Пропадут $count записанного подхода.',
      many: 'Пропадут $count записанных подходов.',
      few: 'Пропадут $count записанных подхода.',
      one: 'Пропадёт $count записанный подход.',
    );
    return '$_temp0 В программе упражнение останется.';
  }

  @override
  String get sectionWarmup => 'Разминка';

  @override
  String get sectionWorking => 'Рабочие подходы';

  @override
  String get addSet => 'Добавить подход';

  @override
  String get removeSet => 'Убрать подход';

  @override
  String get removeSetSwipe => 'Убрать';

  @override
  String get duplicateSetSwipe => 'Дублировать';

  @override
  String get setRemoved => 'Подход убран';

  @override
  String get nextExercise => 'Следующее упражнение';

  @override
  String startRest(String time) {
    return 'Отдых $time';
  }

  @override
  String restTaken(String time) {
    return 'отдых был $time';
  }

  @override
  String secondsShort(int seconds) {
    return '$seconds с';
  }

  @override
  String minutesShort(int minutes) {
    return '$minutes мин';
  }

  @override
  String minutesClock(String time) {
    return '$time мин';
  }

  @override
  String hoursMinutesShort(int hours, String minutes) {
    return '$hours ч $minutes мин';
  }

  @override
  String weightChangeHint(String change) {
    return 'вес $change';
  }

  @override
  String holdSecondsIn(int seconds, String position) {
    return 'удержание $seconds с, $position';
  }

  @override
  String tempoHint(String tempo) {
    return 'темп $tempo';
  }

  @override
  String get effortLight => 'легко';

  @override
  String get effortModerate => 'умеренно';

  @override
  String get effortHeavy => 'тяжело';

  @override
  String get romPartialStretched => 'частичные в растяжении';

  @override
  String get romPartialShortened => 'частичные в сокращении';

  @override
  String get romFull => 'полная амплитуда';

  @override
  String get positionStretched => 'в растяжении';

  @override
  String get positionContracted => 'в сокращении';

  @override
  String get notesPill => 'Заметки';

  @override
  String notesCount(int count) {
    return 'Заметки · $count';
  }

  @override
  String get notesTitle => 'Заметки';

  @override
  String get notesEmpty => 'К этому упражнению заметок пока нет.';

  @override
  String notePosition(int cycle, int week) {
    return 'цикл $cycle, неделя $week';
  }

  @override
  String get noteEdited => 'изменено';

  @override
  String get editNote => 'Изменить заметку';

  @override
  String get deleteNote => 'Удалить заметку';

  @override
  String get deleteNoteTitle => 'Удалить эту заметку?';

  @override
  String get deleteNoteBody => 'Вернуть её будет нельзя.';

  @override
  String get noteHint => 'Как прошло, настройка тренажёра на память…';

  @override
  String get alternativesPill => 'Замены';

  @override
  String get alternativesTitle => 'Заменить упражнение';

  @override
  String alternativesFor(String name) {
    return 'Вместо «$name»';
  }

  @override
  String get alternativeCurrent => 'Сейчас';

  @override
  String get alternativeOriginal => 'Программа';

  @override
  String get alternativesEmpty => 'В плане нет замен для этого упражнения.';

  @override
  String get swapThisWorkout => 'Эта тренировка';

  @override
  String get swapFromNowOn => 'Начиная с этой';

  @override
  String get customExercise => 'Своё упражнение';

  @override
  String get inputWeight => 'Вес';

  @override
  String get restKindSet => 'Отдых';

  @override
  String get restKindWarmup => 'Отдых на разминке';

  @override
  String get restAlertsTitle => 'Сигнал таймера отдыха';

  @override
  String get restAlertsBody =>
      'Уведомим, когда отдых закончится, даже если приложение в фоне.';

  @override
  String get restAlertsLater => 'Не сейчас';

  @override
  String get restAlertsAllow => 'Включить';

  @override
  String get restKindSuperset => 'Отдых суперсета';

  @override
  String get restShorter => '−15 с';

  @override
  String get restLonger => '+15 с';

  @override
  String get restSkip => 'Пропустить';

  @override
  String get restMinimise => 'Свернуть таймер';

  @override
  String get restExpand => 'Показать таймер';

  @override
  String get restOverTitle => 'Отдых окончен';

  @override
  String get restRunningTitle => 'Отдых';

  @override
  String get restRunningBody => 'Когда отдых закончится, прозвучит сигнал.';

  @override
  String get restOverBody => 'Пора делать следующий подход.';

  @override
  String restOverBodyFor(String name) {
    return 'Следующий подход: $name';
  }

  @override
  String get finishWorkout => 'Закончить тренировку';

  @override
  String get workoutFinished => 'Тренировка закончена';

  @override
  String get reopenWorkout => 'Открыть снова';

  @override
  String get workoutEdit => 'Изменить';

  @override
  String get workoutEditing => 'Правка';

  @override
  String get workoutEditDone => 'Готово';

  @override
  String get workoutTimesAction => 'Дата и время';

  @override
  String get workoutTimesTitle => 'Дата и длительность';

  @override
  String get workoutTimesHint =>
      'Подходы переносятся вместе с тренировкой. История, рекорды и подсказки учтут её по новой дате.';

  @override
  String get workoutTimesDay => 'День';

  @override
  String get workoutTimesStart => 'Начало';

  @override
  String get workoutTimesDuration => 'Длительность';

  @override
  String get workoutTimesShorter => 'На 5 минут короче';

  @override
  String get workoutTimesLonger => 'На 5 минут дольше';

  @override
  String workoutTimesMinutes(int minutes) {
    return '$minutes мин';
  }

  @override
  String get freeWorkout => 'Тренировка';

  @override
  String get columnSet => 'Подход';

  @override
  String get columnTarget => 'Цель';

  @override
  String get columnLastTime => 'Прошлый раз';

  @override
  String get columnPlan => 'Цель · прошлый';

  @override
  String get columnWeight => 'кг';

  @override
  String get columnWeightText => 'Вес';

  @override
  String columnAddedWeight(String unit) {
    return '+$unit';
  }

  @override
  String get bodyweightLoad => 'СВ';

  @override
  String bodyweightPlus(String load) {
    return 'СВ +$load';
  }

  @override
  String get columnReps => 'Повт.';

  @override
  String get columnSeconds => 'Сек';

  @override
  String get columnRir => 'RIR';

  @override
  String lastTime(String date) {
    return 'Прошлый раз · $date';
  }

  @override
  String lastTimeAt(String date, int week) {
    return 'Прошлый раз · $date · неделя $week';
  }

  @override
  String get firstTime => 'Это упражнение у вас впервые';

  @override
  String previousSet(String value) {
    return 'было $value';
  }

  @override
  String restLabel(String rest) {
    return 'Отдых $rest';
  }

  @override
  String yourNote(String date) {
    return 'Ваша заметка · $date';
  }

  @override
  String get outsidePlan => 'Вне плана';

  @override
  String get logSet => 'Записать подход';

  @override
  String get unlogSet => 'Отменить подход';

  @override
  String holdSeconds(int seconds) {
    return 'удержание $seconds с';
  }

  @override
  String get unknownExercise => 'Неизвестное упражнение';

  @override
  String get extRowTitle => 'Импорт из другого приложения';

  @override
  String get extRowHint =>
      'Hevy, Strong, FitNotes, Fitbod, CSV из Sore Today или старое приложение SoreToday';

  @override
  String extPreviewTitle(String app) {
    return 'Импорт из $app';
  }

  @override
  String extPreviewIntro(String app) {
    return 'Пока ничего не сохранено. Проверьте, что придёт, и импортируйте. Тренировки придут вне программ, под своими названиями из $app.';
  }

  @override
  String get extGroupContents => 'Что придёт';

  @override
  String get extWorkouts => 'Тренировки';

  @override
  String get extSets => 'Подходы';

  @override
  String get extDates => 'Даты';

  @override
  String extDateRange(String from, String to) {
    return '$from – $to';
  }

  @override
  String get extMatched => 'Найдено упражнений';

  @override
  String get extCreated => 'Новых ваших упражнений';

  @override
  String get extWalksGroup => 'Прогулки';

  @override
  String get extWalks => 'Включить прогулки';

  @override
  String extWalksHint(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'В файле $count тренировки — просто прогулки.',
      many: 'В файле $count тренировок — просто прогулки.',
      few: 'В файле $count тренировки — просто прогулки.',
      one: 'В файле $count тренировка — просто прогулка.',
    );
    return '$_temp0';
  }

  @override
  String get extUnitGroup => 'Единица веса';

  @override
  String get extUnitHint =>
      'В файле не указано, в каких единицах веса. Выберите те, в которых вы их записывали.';

  @override
  String get extUnitKg => 'кг';

  @override
  String get extUnitLb => 'фунты';

  @override
  String extDistanceNote(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count подхода останутся без расстояния',
      many: '$count подходов останутся без расстояния',
      few: '$count подхода останутся без расстояния',
      one: '$count подход останется без расстояния',
    );
    return 'Приложение пока не хранит расстояния: $_temp0. Вес, повторы и время придут.';
  }

  @override
  String extSkippedNote(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count строки',
      many: '$count строк',
      few: '$count строки',
      one: '$count строка',
    );
    return '$_temp0 без даты, упражнения или измеренных значений: в импорт не войдёт.';
  }

  @override
  String extUnmatchedGroup(int count) {
    return 'Не найдено в каталоге ($count)';
  }

  @override
  String get extUnmatchedBody =>
      'Каждое станет вашим собственным упражнением. Если знаете, какое это упражнение, выберите его.';

  @override
  String get extBecomesOwn => 'новое ваше упражнение';

  @override
  String extPickedAs(String name) {
    return 'как «$name»';
  }

  @override
  String get extPick => 'Выбрать';

  @override
  String get extUnpick => 'Оставить как своё упражнение';

  @override
  String extImportButton(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count тренировки',
      many: '$count тренировок',
      few: '$count тренировки',
      one: '$count тренировку',
    );
    return 'Импортировать $_temp0';
  }

  @override
  String extDoneBody(String app) {
    return 'Ваша история из $app уже в журнале.';
  }

  @override
  String get extAdded => 'Новые тренировки';

  @override
  String get extUpdated => 'Уже были, обновлены';

  @override
  String get extNewExercises => 'Новые упражнения';

  @override
  String get extErrorTitle => 'Этот файл не импортировать';

  @override
  String extErrorMissingColumn(String app, String column) {
    return 'Это не экспорт $app: нет столбца «$column».';
  }

  @override
  String extErrorLooksLike(String other) {
    return 'Похоже на экспорт из $other. Выберите $other.';
  }

  @override
  String extErrorEmpty(String app) {
    return 'Файл пустой. Экспортируйте историю из $app ещё раз.';
  }

  @override
  String extErrorNoSets(String app) {
    return 'В этом экспорте $app нет ни одной строки с подходом, где есть дата, упражнение и измеренное значение.';
  }

  @override
  String extErrorUnreadable(String app) {
    return 'Не удалось прочитать файл. Выберите CSV, экспортированный из $app.';
  }

  @override
  String get extErrorAgain => 'Выбрать другой файл';

  @override
  String get extErrorClose => 'Закрыть';

  @override
  String get extSaveFailed =>
      'Не удалось импортировать тренировки. Ничего не изменено.';

  @override
  String get shareMenu => 'Ещё';

  @override
  String get shareAction => 'Поделиться';

  @override
  String get shareRoutines => 'Поделиться шаблонами…';

  @override
  String get shareProgram => 'Поделиться программой';

  @override
  String get shareImport => 'Импорт файла плана';

  @override
  String get shareChooseRoutines => 'Какие шаблоны?';

  @override
  String shareChooseButton(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Поделиться: $count шаблона',
      many: 'Поделиться: $count шаблонов',
      few: 'Поделиться: $count шаблона',
      one: 'Поделиться: $count шаблон',
      zero: 'Выберите шаблоны',
    );
    return '$_temp0';
  }

  @override
  String get shareFailed => 'Не удалось поделиться файлом плана';

  @override
  String shareImportTitle(String name) {
    return 'Импортировать «$name»';
  }

  @override
  String get shareImportTitlePlain => 'Импортировать этот план';

  @override
  String shareRoutineCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count шаблона',
      many: '$count шаблонов',
      few: '$count шаблона',
      one: '$count шаблон',
    );
    return '$_temp0';
  }

  @override
  String shareProgramCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count программы',
      many: '$count программ',
      few: '$count программы',
      one: '$count программа',
    );
    return '$_temp0';
  }

  @override
  String get shareImportBody =>
      'Шаблон или программа, которые у вас уже есть из этого файла, обновятся, остальное добавится. Больше ничего не изменится, тренировок в файле нет.';

  @override
  String get shareImportButton => 'Импортировать';

  @override
  String shareImported(int added, int updated) {
    return 'План импортирован: добавлено $added, обновлено $updated';
  }

  @override
  String get shareNotAPlan => 'Это не файл плана Sore Today';

  @override
  String get shareIsBackup =>
      'Это полная резервная копия. Восстановите её: Настройки → Данные.';

  @override
  String get shareNewer =>
      'Этот план из более новой версии приложения. Сначала обновите приложение.';

  @override
  String get shareDamaged => 'Файл плана повреждён, прочитать его нельзя';

  @override
  String get shareReadFailed => 'Не удалось прочитать файл';

  @override
  String get shareCardTitle => 'Поделиться тренировкой';

  @override
  String get shareCardSquare => 'Квадрат';

  @override
  String get shareCardStory => 'История';

  @override
  String get shareCardLight => 'Светлая';

  @override
  String get shareCardDark => 'Тёмная';

  @override
  String get shareCardHideWeights => 'Скрыть веса';

  @override
  String get shareCardHideBodyWeight => 'Скрыть вес тела';

  @override
  String get shareCardFailed => 'Не удалось поделиться картинкой';

  @override
  String shareCardBodyWeight(String weight) {
    return 'Вес тела $weight';
  }

  @override
  String shareCardSets(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count подхода',
      many: '$count подходов',
      few: '$count подхода',
      one: '$count подход',
    );
    return '$_temp0';
  }

  @override
  String shareCardMore(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count упражнения',
      many: '$count упражнений',
      few: '$count упражнения',
      one: '$count упражнение',
    );
    return '+ ещё $_temp0';
  }

  @override
  String get shareCardImageLabel => 'Картинка тренировки';

  @override
  String get gymSettingsGroup => 'Зал';

  @override
  String get gymSettingsTitle => 'Залы и оборудование';

  @override
  String get gymSettingsNone => 'Зал не выбран: доступны все упражнения';

  @override
  String gymEquipmentCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count единицы оборудования',
      many: '$count единиц оборудования',
      few: '$count единицы оборудования',
      one: '$count единица оборудования',
      zero: 'Только собственный вес',
    );
    return '$_temp0';
  }

  @override
  String get gymListTitle => 'Залы';

  @override
  String get gymListIntro =>
      'Отметьте, что есть в вашем зале. Упражнения, для которых нет оборудования, не будут мешать.';

  @override
  String get gymListEmptyTitle => 'Зала пока нет';

  @override
  String get gymListEmptyBody =>
      'Добавьте место, где тренируетесь, и отметьте его оборудование.';

  @override
  String get gymAdd => 'Добавить зал';

  @override
  String get gymActive => 'Тренируюсь здесь';

  @override
  String gymSetActive(String name) {
    return 'Тренироваться в «$name»';
  }

  @override
  String get gymNone => 'Без зала';

  @override
  String get gymNoneHint => 'Доступны все упражнения';

  @override
  String get gymNew => 'Новый зал';

  @override
  String get gymEdit => 'Изменить зал';

  @override
  String get gymName => 'Название';

  @override
  String get gymNameHint => 'Дом, фитнес-клуб…';

  @override
  String get gymDefaultName => 'Мой зал';

  @override
  String get gymPresets => 'За основу';

  @override
  String get gymPresetCommercial => 'Большой зал';

  @override
  String get gymPresetCommercialHint => 'Всё';

  @override
  String get gymPresetHome => 'Домашний зал';

  @override
  String get gymPresetHomeHint => 'Гантели и скамья';

  @override
  String get gymPresetBodyweight => 'Собственный вес';

  @override
  String get gymPresetBodyweightHint => 'Без оборудования';

  @override
  String get gymEquipment => 'Оборудование';

  @override
  String gymSelectedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Выбрано: $count',
      many: 'Выбрано: $count',
      few: 'Выбрано: $count',
      one: 'Выбрано: $count',
      zero: 'Ничего не выбрано',
    );
    return '$_temp0';
  }

  @override
  String get gymSummaryEmpty =>
      'Пока ничего не выбрано, поэтому подходят только упражнения с собственным весом. Отметьте ниже, что есть в этом зале.';

  @override
  String gymSummaryShowAll(int count) {
    return 'Показать все: $count';
  }

  @override
  String get gymSummaryShowLess => 'Свернуть';

  @override
  String gymSummaryMore(int count) {
    return '+ ещё $count';
  }

  @override
  String get gymGroupFreeWeights => 'Свободные веса';

  @override
  String get gymGroupMachines => 'Тренажёры и блоки';

  @override
  String get gymGroupBodyweight => 'Собственный вес';

  @override
  String get gymGroupAccessories => 'Аксессуары';

  @override
  String gymGroupCount(int selected, int total) {
    return '$selected из $total';
  }

  @override
  String get gymSelectAll => 'Выбрать всё';

  @override
  String get gymSelectNone => 'Очистить';

  @override
  String get gymCategoryFreeWeights => 'Свободные веса';

  @override
  String get gymCategoryBenchesRacks => 'Скамьи и стойки';

  @override
  String get gymCategoryCable => 'Блоки';

  @override
  String get gymCategoryMachines => 'Тренажёры';

  @override
  String get gymCategoryBandsSuspension => 'Ленты и петли';

  @override
  String get gymCategoryCardio => 'Кардио';

  @override
  String get gymCategoryAccessories => 'Аксессуары';

  @override
  String get gymPresetHotel => 'Отель';

  @override
  String get gymPresetHotelHint => 'Лёгкие гантели и кардио';

  @override
  String get gymPresetOutdoors => 'На улице';

  @override
  String get gymPresetOutdoorsHint => 'Турники в парке';

  @override
  String get gymSearchHint => 'Поиск оборудования';

  @override
  String gymSearchNone(String query) {
    return 'По запросу «$query» оборудования нет.';
  }

  @override
  String get gymWeights => 'Веса';

  @override
  String get gymWeightsHint =>
      'Какие веса есть в этом зале, чтобы подсказки округлялись до них.';

  @override
  String get gymWeightDumbbells => 'Гантели';

  @override
  String get gymWeightKettlebells => 'Гири';

  @override
  String get gymWeightPlates => 'Гриф и блины';

  @override
  String get gymWeightStack => 'Весовые стеки';

  @override
  String get gymWeightsUsual => 'Обычный набор';

  @override
  String gymWeightsSummary(int count, String from, String to) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count веса',
      many: '$count весов',
      few: '$count веса',
      one: '$count вес',
    );
    return '$_temp0 · $from–$to';
  }

  @override
  String get gymWeightsPick => 'Отметьте веса, которые есть в этом зале.';

  @override
  String get gymWeightsUseUsual => 'Взять обычный набор';

  @override
  String get gymWeightsDone => 'Готово';

  @override
  String get gymPlatesFromSettings => 'Как в настройках';

  @override
  String get gymPlatesOwn => 'У этого зала свой гриф и блины';

  @override
  String get gymPlatesOwnHint =>
      'Иначе используются грифы и блины из настроек.';

  @override
  String get gymPlatesBar => 'Гриф';

  @override
  String get gymPlatesSizes => 'Блины';

  @override
  String get gymStackFrom => 'Самый лёгкий';

  @override
  String get gymStackTo => 'Самый тяжёлый';

  @override
  String get gymStackStep => 'Шаг';

  @override
  String gymStackSummary(String from, String to, String step) {
    return '$from–$to, шаг $step';
  }

  @override
  String get gymChipNone => 'Без зала';

  @override
  String gymChipLabel(String name) {
    return 'Тренировка в «$name». Сменить зал';
  }

  @override
  String get gymSwitchTitle => 'Где вы тренируетесь?';

  @override
  String get gymManage => 'Управление залами';

  @override
  String get gymNote => 'Заметка';

  @override
  String get gymNoteHint => 'Часы работы, чего не хватает…';

  @override
  String get gymMore => 'Ещё';

  @override
  String get gymDuplicate => 'Дублировать';

  @override
  String gymCopyName(String name) {
    return '$name (копия)';
  }

  @override
  String get gymDelete => 'Удалить зал';

  @override
  String gymDeleteTitle(String name) {
    return 'Удалить «$name»?';
  }

  @override
  String get gymDeleteBody =>
      'Тренировки останутся. Исчезнут только зал и список его оборудования.';

  @override
  String gymFilterOn(String name) {
    return 'Только то, что можно в «$name»';
  }

  @override
  String gymFilterHidden(int count, String name) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Ещё $count вне «$name»',
      many: 'Ещё $count вне «$name»',
      few: 'Ещё $count вне «$name»',
      one: 'Ещё $count вне «$name»',
    );
    return '$_temp0';
  }

  @override
  String get gymFilterShowAll => 'Показать все упражнения';

  @override
  String gymMissing(String name, String equipment) {
    return 'В «$name» нет: $equipment.';
  }

  @override
  String gymSuggested(String name) {
    return 'Можно в «$name»';
  }

  @override
  String get gymSuggestedAny => 'Та же мышца';

  @override
  String get gymSuggestedNone => 'Для этой мышцы здесь ничего нет.';

  @override
  String get gymChooseFromLibrary => 'Выбрать из галереи';

  @override
  String get gymTrainedBefore => 'Уже делали';

  @override
  String get recTitle => 'Восстановление';

  @override
  String get recAllFresh => 'Всё отдохнуло';

  @override
  String get recAllFreshBody =>
      'Потренируйтесь, и карта покажет, чему нужен отдых.';

  @override
  String get recFront => 'Спереди';

  @override
  String get recBack => 'Сзади';

  @override
  String get recLegendTired => 'Устало';

  @override
  String get recLegendFresh => 'Отдохнуло';

  @override
  String get recFresh => 'Отдохнуло';

  @override
  String recReadyIn(String time) {
    return 'отдохнёт через $time';
  }

  @override
  String recDaysHours(int days, int hours) {
    return '$days д $hours ч';
  }

  @override
  String recDays(int days) {
    return '$days д';
  }

  @override
  String recHours(int hours) {
    return '$hours ч';
  }

  @override
  String get recUnderHour => 'меньше 1 ч';

  @override
  String recPercent(int percent) {
    return '$percent %';
  }

  @override
  String get recReady => 'Можно тренировать';

  @override
  String get recResting => 'Нужен отдых';

  @override
  String recCardFresh(String muscles) {
    return 'Отдохнули: $muscles';
  }

  @override
  String recCardTired(String muscles) {
    return 'Восстанавливаются: $muscles';
  }

  @override
  String get recOpenMap => 'Карта восстановления';

  @override
  String get recGenerate => 'Собрать тренировку';

  @override
  String get recGenerateHint =>
      'Из того, что отдохнуло и что есть в вашем зале';

  @override
  String get recHowTitle => 'Как это оценивается';

  @override
  String get recHowBody =>
      'Тяжёлые подходы утомляют целевую мышцу полностью, а вспомогательные — частично. Мелкие мышцы восстанавливаются примерно за два дня, крупные — до четырёх.';

  @override
  String get genGym => 'Зал';

  @override
  String get genGymNone => 'Без зала: все упражнения';

  @override
  String get genManageGyms => 'Управление залами';

  @override
  String get genMinutes => 'Время';

  @override
  String get genFocusAuto => 'Авто';

  @override
  String get genFocusFullBody => 'Всё тело';

  @override
  String get genFocusUpper => 'Верх';

  @override
  String get genFocusLower => 'Низ';

  @override
  String get genFocusPush => 'Жим';

  @override
  String get genFocusPull => 'Тяга';

  @override
  String get genFocusLegs => 'Ноги';

  @override
  String get genRirHint =>
      'В рабочих подходах указано, сколько повторов оставить в запасе';

  @override
  String genAutoPicked(String focus) {
    return 'Авто выбрало «$focus»: сегодня это самое отдохнувшее';
  }

  @override
  String genSets(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count подхода',
      many: '$count подходов',
      few: '$count подхода',
      one: '$count подход',
    );
    return '$_temp0';
  }

  @override
  String genAbout(int minutes) {
    return 'около $minutes мин';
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
      other: '$count разминочного',
      many: '$count разминочных',
      few: '$count разминочных',
      one: '$count разминочный',
    );
    return '$_temp0';
  }

  @override
  String get genReplace => 'Заменить';

  @override
  String get genRemove => 'Убрать';

  @override
  String genReplaceTitle(String name) {
    return 'Заменить «$name»';
  }

  @override
  String get genShuffle => 'Перемешать';

  @override
  String get genStart => 'Начать тренировку';

  @override
  String get genStartFailed => 'Не удалось начать тренировку';

  @override
  String get genEmptyTitle => 'Выбирать не из чего';

  @override
  String get genEmptyBody =>
      'В этом зале нет оборудования для такого выбора. Попробуйте другой зал или группу.';

  @override
  String genWorkoutName(String focus) {
    return '$focus · подобрано';
  }

  @override
  String get settingsGroupAppearance => 'Оформление';

  @override
  String get settingsGroupUnits => 'Единицы';

  @override
  String get settingsGroupTimer => 'Таймер отдыха';

  @override
  String get settingsGroupWorkout => 'Тренировка';

  @override
  String get settingsGroupPlates => 'Калькулятор блинов';

  @override
  String get settingsGroupProgram => 'Программа';

  @override
  String get settingsGroupData => 'Данные';

  @override
  String get settingsGroupAccount => 'Аккаунт';

  @override
  String get settingsGroupAbout => 'О приложении';

  @override
  String get settingsTheme => 'Тема';

  @override
  String get settingsThemeSystem => 'Как в системе';

  @override
  String get settingsThemeLight => 'Светлая';

  @override
  String get settingsThemeDark => 'Тёмная';

  @override
  String get settingsWeightUnit => 'Единица веса';

  @override
  String get settingsUnitKg => 'Килограммы';

  @override
  String get settingsUnitLb => 'Фунты';

  @override
  String get settingsUnitHint =>
      'Веса всегда хранятся в килограммах и пересчитываются для показа, так что переключение не меняет ваши записи.';

  @override
  String get settingsTimerEnabled => 'Таймер отдыха';

  @override
  String get settingsTimerEnabledOn =>
      'Запускается сам, когда вы записываете подход.';

  @override
  String get settingsTimerEnabledOff => 'Выключен. Сам не запускается.';

  @override
  String get settingsTimerStyle => 'Вид';

  @override
  String get settingsTimerStyleNormal => 'Карточка';

  @override
  String get settingsTimerStyleMini => 'Мини';

  @override
  String get settingsTimerStyleAutomatic => 'Авто';

  @override
  String get settingsTimerStyleNormalHint => 'Полная карточка внизу экрана.';

  @override
  String get settingsTimerStyleMiniHint => 'Маленький кружок в углу.';

  @override
  String get settingsTimerStyleAutomaticHint =>
      'Карточка, которая через 15 секунд сворачивается в кружок.';

  @override
  String get settingsTimerBeep => 'Звук';

  @override
  String get settingsTimerBeepOff => 'Выкл.';

  @override
  String get settingsTimerBeepEnd => 'Конец';

  @override
  String get settingsTimerBeepLast5 => '5 с';

  @override
  String get settingsTimerBeepLast10 => '10 с';

  @override
  String get settingsTimerBeepOffHint => 'Без звука.';

  @override
  String get settingsTimerBeepEndHint => 'Один сигнал, когда отдых закончен.';

  @override
  String get settingsTimerBeepLast5Hint =>
      'Сигналы последние 5 секунд и в конце. Если телефон заблокирован, звучит только последний.';

  @override
  String get settingsTimerBeepLast10Hint =>
      'Сигналы последние 10 секунд и в конце. Если телефон заблокирован, звучит только последний.';

  @override
  String get settingsTimerLockedSilent => 'Разрешить уведомления';

  @override
  String get settingsTimerLockedSilentHint =>
      'Уведомления выключены, поэтому конец отдыха при заблокированном телефоне или приложении в фоне пройдёт беззвучно.';

  @override
  String get settingsTimerLowersAudio => 'Приглушать другой звук';

  @override
  String get settingsTimerLowersAudioHint =>
      'Музыка или подкасты становятся тише, пока звучит таймер.';

  @override
  String get settingsTimerVibration => 'Вибрация';

  @override
  String get settingsTimerVibrationHint => 'Вибрирует, когда отдых закончен.';

  @override
  String get settingsExtraSets => 'Дополнительные подходы';

  @override
  String get settingsExtraSetsHint =>
      'Добавлять и убирать рабочие подходы во время тренировки.';

  @override
  String get settingsProgressTips => 'Подсказки по прогрессу';

  @override
  String get settingsProgressTipsHint =>
      'Подсказки веса и повторов для разминочных и рабочих подходов.';

  @override
  String get settingsPlatesCalculator => 'Калькулятор блинов';

  @override
  String get settingsPlatesCalculatorHint =>
      'Показывает, какие блины повесить на каждую сторону.';

  @override
  String get settingsPlatesConfig => 'Грифы и блины';

  @override
  String settingsPlatesSummary(String bar, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count блина',
      many: '$count блинов',
      few: '$count блина',
      one: '$count блин',
    );
    return 'гриф $bar · $_temp0';
  }

  @override
  String settingsPlatesUnitHint(String unit) {
    return 'Здесь всё в единицах: $unit. Их можно сменить в настройках.';
  }

  @override
  String get settingsPlatesGroupBars => 'Грифы';

  @override
  String get settingsPlatesBarbell => 'Штанга';

  @override
  String get settingsPlatesDumbbell => 'Гриф гантели';

  @override
  String get settingsPlatesDumbbellHint =>
      'Пустая ручка одной разборной гантели.';

  @override
  String get settingsPlatesOtherBar => 'Другой гриф';

  @override
  String get settingsPlatesOtherBarHint => 'EZ-гриф или короткий гриф.';

  @override
  String get settingsPlatesGroupPlates => 'Блины';

  @override
  String get settingsPlatesListHint =>
      'Все размеры блинов, которые у вас есть. Нажмите, чтобы убрать.';

  @override
  String get settingsPlatesAdd => 'Добавить';

  @override
  String get settingsPlatesAddHint => 'Новый блин';

  @override
  String get settingsPlatesInvalid => 'Введите вес больше нуля.';

  @override
  String get settingsPlatesDuplicate => 'Этот блин уже есть в списке.';

  @override
  String settingsPlatesRemove(String plate) {
    return 'Убрать $plate';
  }

  @override
  String get settingsPlatesRestore => 'Вернуть стандартные';

  @override
  String get settingsShowSchedule => 'Расписание недели';

  @override
  String get settingsShowScheduleHint =>
      'Показывает календарь тренировок и отдыха вместе с днями недели.';

  @override
  String get settingsDataExport => 'Экспорт резервной копии';

  @override
  String get settingsDataExportHint =>
      'Программы, упражнения, тренировки, заметки, настройки и данные о здоровье в одном файле.';

  @override
  String get settingsAutoBackup => 'Автоматическая копия';

  @override
  String settingsAutoBackupOffHint(String store) {
    return 'Выключено. После каждого упражнения и каждой законченной тренировки обновляет один файл копии в выбранной папке. В него не входят данные о здоровье, пульс и тренировки из $store; они есть в «Экспорте резервной копии».';
  }

  @override
  String settingsAutoBackupOnHint(String folder, String store) {
    return 'Включено. После каждого упражнения и каждой законченной тренировки файл копии в «$folder» обновляется. В него не входят данные о здоровье, пульс и тренировки из $store.';
  }

  @override
  String settingsAutoBackupLastSaved(String folder, String store, String when) {
    return 'Включено. После каждого упражнения и каждой законченной тренировки файл копии в «$folder» обновляется. В него не входят данные о здоровье, пульс и тренировки из $store. Последний раз: $when.';
  }

  @override
  String settingsAutoBackupFolderLost(String folder) {
    return 'Папка «$folder» больше недоступна. Нажмите, чтобы выбрать её снова.';
  }

  @override
  String settingsAutoBackupFailed(String folder) {
    return 'Последняя копия в «$folder» не сохранилась. Нажмите, чтобы повторить.';
  }

  @override
  String get settingsAutoBackupSomeFolder => 'ваша папка';

  @override
  String get settingsAutoBackupNow => 'Сохранить копию сейчас';

  @override
  String get settingsAutoBackupChangeFolder => 'Выбрать другую папку';

  @override
  String get settingsAutoBackupTurnOff => 'Выключить';

  @override
  String settingsAutoBackupTurnedOn(String folder) {
    return 'Копии будут сохраняться в «$folder»';
  }

  @override
  String settingsAutoBackupSaved(String folder) {
    return 'Копия сохранена в «$folder»';
  }

  @override
  String settingsAutoBackupNotSaved(String folder) {
    return 'Не удалось сохранить копию в «$folder»';
  }

  @override
  String get settingsAutoBackupNoFolder => 'Не удалось открыть эту папку';

  @override
  String get settingsAutoBackupTurnedOff => 'Автоматическая копия выключена';

  @override
  String get settingsDataExportCsv => 'Экспорт CSV';

  @override
  String get settingsDataExportCsvHint =>
      'Тренировки, вес тела, замеры и дни самочувствия в виде таблиц.';

  @override
  String get settingsDataExportCsvEmpty => 'Пока нечего экспортировать';

  @override
  String get settingsDataImport => 'Импорт из файла';

  @override
  String get settingsDataImportHint =>
      'Копия Sore Today или экспорт из старого приложения SoreToday.';

  @override
  String get settingsDataDeleteHistory => 'Удалить историю тренировок';

  @override
  String get settingsDataDeleteHistoryHint =>
      'Удаляет все тренировки и записанные подходы.';

  @override
  String get settingsDataDeleteEverything => 'Удалить всё';

  @override
  String get settingsDataDeleteEverythingHint =>
      'Удаляет планы, тренировки, вес тела, замеры и данные самочувствия. Настройки останутся.';

  @override
  String get settingsDataExportFailed => 'Не удалось экспортировать данные';

  @override
  String get settingsDataImportNotRecognised =>
      'Этот файл — не копия Sore Today и не экспорт SoreToday';

  @override
  String get settingsDataImportNewer =>
      'Эта копия из более новой версии приложения. Обновите приложение и попробуйте снова.';

  @override
  String get settingsDataImportDamaged =>
      'Эта копия повреждена, прочитать её нельзя. Ничего не изменено.';

  @override
  String get settingsDataImportFailed =>
      'Не удалось импортировать файл. Ничего не изменено.';

  @override
  String get settingsDataImportDoneTitle => 'Импорт завершён';

  @override
  String get settingsDataImportBackupBody =>
      'Копия добавлена к тому, что уже есть; что было и там и там, теперь как в копии.';

  @override
  String settingsDataImportLegacyBody(String program) {
    return 'Теперь вы занимаетесь по программе «$program».';
  }

  @override
  String get settingsDataResultPrograms => 'Программы';

  @override
  String get settingsDataResultExercises => 'Упражнения';

  @override
  String get settingsDataResultWorkouts => 'Тренировки';

  @override
  String get settingsDataResultSets => 'Подходы';

  @override
  String get settingsDataResultNotes => 'Заметки';

  @override
  String get settingsDataResultSettings => 'Настройки перенесены';

  @override
  String settingsDataWarnings(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Стоит проверить: $count пункта',
      many: 'Стоит проверить: $count пунктов',
      few: 'Стоит проверить: $count пункта',
      one: 'Стоит проверить: $count пункт',
    );
    return '$_temp0';
  }

  @override
  String get settingsDataDone => 'Готово';

  @override
  String get settingsDataHistoryDeleted => 'История тренировок удалена';

  @override
  String get settingsDataEverythingDeleted => 'Все данные удалены';

  @override
  String get settingsDataDeleteFailed =>
      'Не удалось удалить. Ничего не изменено.';

  @override
  String get settingsDataDeleteHistoryTitle => 'Удалить историю тренировок?';

  @override
  String get settingsDataDeleteHistoryBody =>
      'Все тренировки и записанные подходы исчезнут навсегда. Программы, упражнения, заметки и настройки останутся.';

  @override
  String get settingsDataDeleteEverythingTitle => 'Удалить всё?';

  @override
  String get settingsDataDeleteEverythingBody =>
      'Программы, шаблоны, упражнения, тренировки, заметки, залы, вес тела, замеры, фото прогресса и данные самочувствия исчезнут навсегда. Останутся только настройки. Если они могут понадобиться, сначала экспортируйте копию; фото в неё не входят.';

  @override
  String get settingsDataConfirmWord => 'УДАЛИТЬ';

  @override
  String settingsDataConfirmPrompt(String word) {
    return 'Введите $word для подтверждения';
  }

  @override
  String get settingsDataConfirmCancel => 'Отмена';

  @override
  String get settingsDataConfirmDelete => 'Удалить навсегда';

  @override
  String get settingsAccountTitle => 'Вход и синхронизация';

  @override
  String get settingsAccountBody =>
      'Войдите, чтобы ваши тренировки были в сохранности и одинаковы на всех устройствах. Без аккаунта всё остаётся на этом телефоне.';

  @override
  String get settingsAccountApple => 'Войти с Apple';

  @override
  String get settingsAccountGoogle => 'Войти с Google';

  @override
  String get settingsAccountEmail => 'Войти по e-mail';

  @override
  String get accountTermsNote =>
      'Входя, вы принимаете Условия использования. В Политике конфиденциальности сказано, что хранится и как это удалить.';

  @override
  String accountTermsNoteOther(String name) {
    return 'Входя, вы принимаете Условия использования. Сервером $name управляет кто-то другой, поэтому спросите у него, как он обращается с вашими данными.';
  }

  @override
  String get accountSignedIn => 'Вы вошли';

  @override
  String get accountSyncNow => 'Синхронизировать';

  @override
  String get accountSyncing => 'Синхронизируем…';

  @override
  String accountLastSynced(String time) {
    return 'Синхронизировано: $time';
  }

  @override
  String get accountNeverSynced => 'Ещё не синхронизировано';

  @override
  String get accountSyncOffline =>
      'Нет связи. Изменения ждут на этом телефоне и уйдут позже.';

  @override
  String get accountSyncSignedOut =>
      'Сеанс истёк. Войдите снова, чтобы синхронизация продолжилась.';

  @override
  String get accountSyncServer =>
      'Сервер не принял изменения. Они остались на этом телефоне; попробуйте позже.';

  @override
  String get accountSignOut => 'Выйти';

  @override
  String get accountSignOutTitle => 'Выйти?';

  @override
  String get accountSignOutBody =>
      'Данные останутся на этом телефоне. Всё, что вы измените без входа, отправится, когда вы снова войдёте.';

  @override
  String get accountDelete => 'Удалить аккаунт';

  @override
  String get accountDeleteTitle => 'Удалить аккаунт?';

  @override
  String get accountDeleteBody =>
      'Аккаунт и всё, что с ним синхронизировано, удалятся с сервера навсегда. То, что на этом телефоне, останется.';

  @override
  String get accountDeleteDone => 'Аккаунт удалён';

  @override
  String get accountSignInStaysTitle => 'Данные удалены, а вход — нет';

  @override
  String accountSignInStaysOurs(String email) {
    return 'Всё в вашем аккаунте удалено. Вход по вашему адресу e-mail удалить не удалось. Напишите на $email, и мы его удалим.';
  }

  @override
  String get accountSignInStaysOther =>
      'Всё в вашем аккаунте удалено. Вход по вашему адресу e-mail удалить не удалось. Попросите об этом того, кто управляет этим сервером.';

  @override
  String get accountDeleteFailed =>
      'Не удалось удалить аккаунт. Попробуйте, когда будет связь.';

  @override
  String get accountEmailHint => 'E-mail';

  @override
  String get accountEmailSend => 'Отправить код';

  @override
  String accountEmailSent(String email) {
    return 'Мы отправили код на $email. Введите его здесь или откройте ссылку из письма на этом телефоне.';
  }

  @override
  String get accountCodeHint => 'Код из письма';

  @override
  String get accountCodeVerify => 'Войти';

  @override
  String get accountSignInWrongCode =>
      'Код не подошёл. Проверьте его или запросите новый.';

  @override
  String get accountSignInOffline =>
      'Нет связи. Попробуйте, когда будет интернет.';

  @override
  String get accountSignInFailed => 'Войти не удалось. Попробуйте снова.';

  @override
  String get accountSwitchTitle => 'На этом телефоне данные другого аккаунта';

  @override
  String get accountSwitchBody =>
      'Тренировки на этом телефоне принадлежат прежнему аккаунту и с этим не смешиваются. Если хотите их сохранить, сначала сделайте копию, затем замените их данными этого аккаунта.';

  @override
  String get accountSwitchBackup => 'Сначала сделать копию';

  @override
  String get accountSwitchReplace => 'Заменить данными этого аккаунта';

  @override
  String get accountSwitchCancel => 'Снова выйти';

  @override
  String get settingsAboutVersion => 'Версия';

  @override
  String settingsAboutVersionValue(String version, String build) {
    return '$version ($build)';
  }

  @override
  String get settingsAboutPrivacy => 'Политика конфиденциальности';

  @override
  String get settingsAboutTerms => 'Условия использования';

  @override
  String get settingsAboutSupport => 'Поддержка';

  @override
  String get settingsAboutHealth => 'Не медицинское изделие';

  @override
  String get settingsAboutHealthHint =>
      'Готовность, восстановление и биологический возраст — это оценки. Посоветуйтесь с врачом перед началом тренировок или если что-то болит.';

  @override
  String get settingsAboutLicences => 'Лицензии';

  @override
  String get settingsAboutLicencesHint => 'Открытое ПО в этом приложении.';

  @override
  String get mediaPlay => 'Запустить анимацию';

  @override
  String get mediaPause => 'Остановить анимацию';

  @override
  String get mediaShow => 'Показать движение';

  @override
  String get mediaWrongPicture => 'Не та картинка?';

  @override
  String get mediaPictureChoose => 'Выбрать нужное упражнение';

  @override
  String get mediaPictureNone => 'Не показывать картинку';

  @override
  String get tabToday => 'Сегодня';

  @override
  String get tabWorkouts => 'Тренировки';

  @override
  String get quickEmpty => 'Пустая';

  @override
  String get quickSmart => 'Умная';

  @override
  String get quickCardio => 'Кардио';

  @override
  String get quickEmptyCaption => 'Добавляйте по ходу';

  @override
  String quickSmartCaption(String what, int minutes) {
    return '$what · $minutes мин';
  }

  @override
  String get wkProgramTitle => 'Программа';

  @override
  String get wkAllPrograms => 'Все программы';

  @override
  String planWeek(String unit, int week) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'Цикл',
      'other': 'Неделя',
    });
    return '$_temp0 $week';
  }

  @override
  String wkWeekOf(String unit, int week, int weeks) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'Цикл',
      'other': 'Неделя',
    });
    return '$_temp0 $week из $weeks';
  }

  @override
  String wkDaysAWeek(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count дня',
      many: '$count дней',
      few: '$count дня',
      one: '$count день',
    );
    return '$_temp0 в неделю';
  }

  @override
  String wkCycleDone(String unit) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'Проход завершён',
      'other': 'Цикл завершён',
    });
    return '$_temp0';
  }

  @override
  String get wkDayToday => 'Сегодня';

  @override
  String get wkDayUpNext => 'Дальше';

  @override
  String get wkOpenProgram => 'Открыть программу';

  @override
  String get wkNoProgramTitle => 'Тренируйтесь по программе';

  @override
  String get wkNoProgramBody =>
      'Программа планирует ваши недели: какие дни, какие упражнения и с каким усилием. «Сегодня» тогда показывает каждый день за вас.';

  @override
  String get wkRoutinesTitle => 'Мои шаблоны';

  @override
  String wkSeeAll(int count) {
    return 'Смотреть все: $count';
  }

  @override
  String wkFolderLine(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count шаблона',
      many: '$count шаблонов',
      few: '$count шаблона',
      one: '$count шаблон',
    );
    return 'Папка · $_temp0';
  }

  @override
  String get wkNoRoutinesLine => 'Ваши собственные тренировки на любой день.';

  @override
  String get wkPlansTitle => 'Начать с плана';

  @override
  String get wkReadyMade => 'Готовые планы';

  @override
  String get wkReadyMadeSub =>
      'Программы и шаблоны: добавьте и переделайте под себя';

  @override
  String get wkImport => 'Импортировать';

  @override
  String get wkImportSub => 'Файл плана, программа или ваша история';

  @override
  String get wkNewProgramSub => 'Свои недели и дни с нуля';

  @override
  String get wkImportPlanFile => 'Файл плана';

  @override
  String get wkImportPlanFileSub =>
      'Шаблоны или программа, которыми с вами поделились';

  @override
  String get wkImportProgram => 'Программа или экспорт SoreToday';

  @override
  String get wkImportProgramSub =>
      'Файл программы или всё из старого приложения';

  @override
  String get wkImportHistory => 'История из другого приложения';

  @override
  String get wkImportHistorySub => 'Hevy, Strong, FitNotes или Fitbod';

  @override
  String get wkSearch => 'Поиск';

  @override
  String get wkSearchHint => 'Шаблоны и программы';

  @override
  String wkSearchNothing(String query) {
    return 'По запросу «$query» ничего нет';
  }

  @override
  String get wkActiveProgram => 'Текущая';

  @override
  String get progressEmptyTitle => 'Здесь появится ваш прогресс';

  @override
  String get progressEmptyBody =>
      'Графики, рекорды, объём по мышцам и восстановление заполняются по мере тренировок. Вес и замеры можно записывать выше в любое время.';

  @override
  String get progressEmptyAction => 'Начать первую тренировку';

  @override
  String gymChipToday(String name) {
    return '$name · сегодня';
  }

  @override
  String get gymTodayTitle => 'Где тренируетесь сегодня?';

  @override
  String get gymTodayYours => 'Ваши залы';

  @override
  String get gymTodayTravelling => 'Сегодня в поездке';

  @override
  String gymUsualName(String name) {
    return '$name (обычный)';
  }

  @override
  String gymMakeUsual(String name) {
    return 'Сделать «$name» обычным залом';
  }

  @override
  String get gymTravelHotel => 'Зал в отеле';

  @override
  String get gymTravelOutdoors => 'Парк или улица';

  @override
  String get gymTravelBodyweight => 'Без оборудования';

  @override
  String smartTodayMinutes(int minutes) {
    return '~$minutes мин';
  }

  @override
  String get smartTodaySetProfile => 'Укажите цель, и подбор станет точнее';

  @override
  String get smartTodayAdjust => 'Настроить';

  @override
  String get todayPickDay => 'Выбрать другой день';

  @override
  String todayPickDayTitle(String unit, int week) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'Цикл',
      'other': 'Неделя',
    });
    return '$_temp0 $week: выберите день';
  }

  @override
  String todayPickDayOption(String day, String status) {
    return '$day · $status';
  }

  @override
  String get todayModeProgram => 'Программа';

  @override
  String get todayModeRoutine => 'Шаблон';

  @override
  String get todayModeSmart => 'Умная';

  @override
  String get todayNoProgramBody =>
      'Программа планирует недели за вас: какие дни, какие упражнения и с каким усилием. Выберите готовую или занимайтесь по своим шаблонам либо умным тренировкам.';

  @override
  String get todayEmptyWorkoutHint =>
      'Пустая тренировка начинается без упражнений: добавляйте их по ходу.';

  @override
  String get glanceStrength => 'Сила';

  @override
  String glanceOf(int done, int total) {
    return '$done из $total';
  }

  @override
  String glanceDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'дня',
      many: 'дней',
      few: 'дня',
      one: 'день',
    );
    return '$_temp0';
  }

  @override
  String get glanceMinutes => 'минут';

  @override
  String get glanceRecovery => 'Восстановление';

  @override
  String get glanceFresh => 'Отдохнуло';

  @override
  String get glanceAllReady => 'все мышцы готовы';

  @override
  String get glanceResting => 'ещё восстанавливаются';

  @override
  String get tabProgress => 'Прогресс';

  @override
  String get tabProfile => 'Профиль';

  @override
  String get workoutsHistory => 'История';

  @override
  String get exLinkLibrary => 'Связать с упражнением каталога';

  @override
  String get exLinkedLibrary => 'Упражнение каталога';

  @override
  String get exUnlinkLibrary => 'Разъединить';

  @override
  String get exLinkPickLibrary => 'Выберите упражнение из каталога';

  @override
  String get exHistoryAllWorkouts => 'Все тренировки';

  @override
  String get exHistoryOutsidePrograms => 'Вне программы';

  @override
  String get exHistoryAllWeeks => 'Все недели';

  @override
  String get exHistoryFilterTitle => 'Показать тренировки';

  @override
  String get exHistoryWeekTitle => 'Неделя';

  @override
  String exHistoryWeek(int week) {
    return 'Неделя $week';
  }

  @override
  String get libMuscleNeck => 'Шея';

  @override
  String get libMuscleFrontDelts => 'Передние дельты';

  @override
  String get libMuscleObliques => 'Косые';

  @override
  String get libMuscleSerratus => 'Зубчатые';

  @override
  String get libMuscleAbductors => 'Отводящие';

  @override
  String get libMuscleHipFlexors => 'Сгибатели бедра';

  @override
  String get libRegionChest => 'Грудь';

  @override
  String get libRegionBack => 'Спина';

  @override
  String get libRegionShoulders => 'Плечи';

  @override
  String get libRegionArms => 'Руки';

  @override
  String get libRegionCore => 'Кор';

  @override
  String get libRegionLegs => 'Ноги';

  @override
  String get libRegionCardio => 'Кардио';

  @override
  String get libRegionOther => 'Другое';

  @override
  String get libEqBodyweight => 'Собственный вес';

  @override
  String get libEqBarbell => 'Штанга';

  @override
  String get libEqDumbbell => 'Гантели';

  @override
  String get libEqKettlebell => 'Гиря';

  @override
  String get libEqEzBar => 'EZ-гриф';

  @override
  String get libEqTrapBar => 'Трэп-гриф';

  @override
  String get libEqCable => 'Блок';

  @override
  String get libEqMachine => 'Тренажёр';

  @override
  String get libEqSmithMachine => 'Машина Смита';

  @override
  String get libEqSledMachine => 'Жим ногами / гакк';

  @override
  String get libEqBand => 'Резиновая лента';

  @override
  String get libEqPullUpBar => 'Турник';

  @override
  String get libEqDipStation => 'Брусья';

  @override
  String get libEqBench => 'Скамья';

  @override
  String get libEqAddedWeight => 'Доп. вес';

  @override
  String get libEqStabilityBall => 'Фитбол';

  @override
  String get libEqMedicineBall => 'Медбол';

  @override
  String get libEqBosu => 'Босу';

  @override
  String get libEqFoamRoller => 'Массажный ролик';

  @override
  String get libEqAbWheel => 'Ролик для пресса';

  @override
  String get libEqRope => 'Канат';

  @override
  String get libEqCardioMachine => 'Кардиотренажёр';

  @override
  String get libEqOther => 'Другое';

  @override
  String get libSourceAll => 'Все';

  @override
  String get libSourceUsed => 'Делали';

  @override
  String get libSourceMine => 'Мои';

  @override
  String get libSourceLibrary => 'Каталог';

  @override
  String get libFilterMuscle => 'Мышца';

  @override
  String get libFilterEquipment => 'Оборудование';

  @override
  String get libFilterAllMuscles => 'Все мышцы';

  @override
  String get libFilterAnyEquipment => 'Всё оборудование';

  @override
  String get libFilterClear => 'Очистить';

  @override
  String get libNoMuscle => 'Нет';

  @override
  String get libFieldSecondary => 'Также работают';

  @override
  String get libChoose => 'Выбрать';

  @override
  String get libDone => 'Готово';

  @override
  String get libSteps => 'Как выполнять';

  @override
  String get libNoVideo => 'Видео пока нет';

  @override
  String get libAddVideo => 'Добавить ссылку на видео';

  @override
  String get libVideoLink => 'Ссылка на видео';

  @override
  String get libVideoSheetBody =>
      'Вставьте ссылку YouTube, и у упражнения появится превью.';

  @override
  String get libVideoHint => 'https://youtu.be/…';

  @override
  String get libVideoRemove => 'Убрать ссылку';

  @override
  String get libPickerTitle => 'Выберите упражнение';

  @override
  String get libPickerRecent => 'Недавние';

  @override
  String get libPickerOther => 'Другие упражнения';

  @override
  String get libPickerDetails => 'Об упражнении';

  @override
  String libShowResults(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Показать $count упражнения',
      many: 'Показать $count упражнений',
      few: 'Показать $count упражнения',
      one: 'Показать $count упражнение',
      zero: 'Нет упражнений',
    );
    return '$_temp0';
  }

  @override
  String libFilterMuscleCount(int count) {
    return 'Мышцы: $count';
  }

  @override
  String libFilterEquipmentCount(int count) {
    return 'Оборудование · $count';
  }

  @override
  String libStepCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count шага',
      many: '$count шагов',
      few: '$count шага',
      one: '$count шаг',
    );
    return '$_temp0';
  }

  @override
  String libPickerCreate(String name) {
    return 'Создать «$name»';
  }

  @override
  String get actionSave => 'Сохранить';

  @override
  String get actionDelete => 'Удалить';

  @override
  String get statRecord => 'Личный рекорд';

  @override
  String statMinutes(int minutes) {
    return '$minutes мин';
  }

  @override
  String statHoursMinutes(int hours, String minutes) {
    return '$hours ч $minutes мин';
  }

  @override
  String statReps(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count повтора',
      many: '$count повторов',
      few: '$count повтора',
      one: '$count повтор',
    );
    return '$_temp0';
  }

  @override
  String statWorkouts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count тренировки',
      many: '$count тренировок',
      few: '$count тренировки',
      one: '$count тренировка',
    );
    return '$_temp0';
  }

  @override
  String get statToday => 'Сегодня';

  @override
  String get statYesterday => 'Вчера';

  @override
  String statDaysAgo(int days) {
    return '$days дн. назад';
  }

  @override
  String statCycleWeek(int cycle, int week) {
    return 'Цикл $cycle · неделя $week';
  }

  @override
  String get muscleChest => 'Грудь';

  @override
  String get muscleBack => 'Спина';

  @override
  String get muscleLats => 'Широчайшие';

  @override
  String get muscleMidBack => 'Середина спины';

  @override
  String get muscleLowerBack => 'Поясница';

  @override
  String get muscleTraps => 'Трапеции';

  @override
  String get muscleShoulders => 'Плечи';

  @override
  String get muscleSideDelts => 'Средние дельты';

  @override
  String get muscleRearDelts => 'Задние дельты';

  @override
  String get muscleBiceps => 'Бицепс';

  @override
  String get muscleTriceps => 'Трицепс';

  @override
  String get muscleForearms => 'Предплечья';

  @override
  String get muscleAbs => 'Пресс';

  @override
  String get muscleGlutes => 'Ягодицы';

  @override
  String get muscleQuads => 'Квадрицепсы';

  @override
  String get muscleHamstrings => 'Бицепсы бедра';

  @override
  String get muscleAdductors => 'Приводящие';

  @override
  String get muscleCalves => 'Икры';

  @override
  String get muscleLegs => 'Ноги';

  @override
  String get muscleFullBody => 'Всё тело';

  @override
  String get muscleCardio => 'Кардио';

  @override
  String get muscleWeakPoint => 'Слабое место';

  @override
  String get muscleOther => 'Другое';

  @override
  String get exSearchHint => 'Поиск упражнений';

  @override
  String get exFilterUsed => 'Я делал(а)';

  @override
  String get exGroupAlphabet => 'А–Я';

  @override
  String get exGroupMuscle => 'Мышца';

  @override
  String exCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count упражнения',
      many: '$count упражнений',
      few: '$count упражнения',
      one: '$count упражнение',
    );
    return '$_temp0';
  }

  @override
  String get exNeverDone => 'Ещё не делали';

  @override
  String get exOwn => 'Своё';

  @override
  String get exArchived => 'Удалено';

  @override
  String get exAdd => 'Новое упражнение';

  @override
  String get exEdit => 'Изменить упражнение';

  @override
  String get exDelete => 'Удалить упражнение';

  @override
  String get exFieldName => 'Название';

  @override
  String get exFieldNameHint => 'напр. Y-подъёмы на блоке';

  @override
  String get exFieldMuscle => 'Группа мышц';

  @override
  String get exFieldPhoto => 'Фото';

  @override
  String get exPhotoChange => 'Изменить';

  @override
  String get exPhotoRemove => 'Убрать';

  @override
  String get exPhotoNotSaved =>
      'Упражнение сохранено, а фото — нет. Попробуйте добавить фото ещё раз.';

  @override
  String get exPhotoShow => 'Показать фото';

  @override
  String get exPhotoPrivacy =>
      'Остаётся на этом телефоне. Не синхронизируется и не попадает в копии и экспорт приложения.';

  @override
  String get exFieldVideo => 'Ссылка на видео';

  @override
  String get exFieldVideoHint => 'Ссылка YouTube (необязательно)';

  @override
  String get exFieldMeasure => 'Чем измеряется';

  @override
  String get exMeasureWeight => 'Вес × повторы';

  @override
  String get exMeasureTime => 'Время';

  @override
  String get exMeasureText => 'Текст';

  @override
  String get exMeasureWeightHelp => 'Вес и повторения.';

  @override
  String get exMeasureTimeHelp => 'Секунды вместо повторений, напр. планка.';

  @override
  String get exMeasureTextHelp => 'Слово вместо веса, напр. цвет ленты.';

  @override
  String get exMeasureChoice => 'Список';

  @override
  String get exMeasureChoiceHelp =>
      'Нагрузка каждого подхода выбирается из вашего списка, напр. цвета лент. Повторы остаются числами.';

  @override
  String get choiceValues => 'Значения по порядку';

  @override
  String get choiceLaterIs => 'Чем ниже в списке, тем';

  @override
  String get choiceHarder => 'Тяжелее';

  @override
  String get choiceEasier => 'Легче';

  @override
  String get choiceAdd => 'Добавить значение';

  @override
  String get choiceNewHint => 'Новое значение, напр. Зелёная';

  @override
  String get choiceLabelHint => 'Название';

  @override
  String choiceRemove(String label) {
    return 'Убрать «$label»';
  }

  @override
  String choiceColour(String label) {
    return 'Цвет «$label»';
  }

  @override
  String get choiceNoColour => 'Без цвета';

  @override
  String get choiceEmpty => 'Добавьте значения для выбора, по порядку.';

  @override
  String get choiceUseSaved => 'Взять список';

  @override
  String get choiceSave => 'Сохранить список';

  @override
  String get choiceSaveTitle => 'Сохранить этот список';

  @override
  String get choiceSaveBody =>
      'Сохранённые списки доступны в любом плане. В каждом плане своя копия.';

  @override
  String get choiceSaveName => 'Название списка';

  @override
  String choiceSaved(String name) {
    return 'Сохранено как «$name»';
  }

  @override
  String get choiceBuiltIn => 'Встроенные';

  @override
  String get choiceYourLists => 'Ваши списки';

  @override
  String get choiceResistanceBands => 'Резиновые ленты (цвета)';

  @override
  String get choiceAssistanceBands => 'Ленты для помощи (цвета)';

  @override
  String choiceListSummary(int count, String direction) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count значения',
      many: '$count значений',
      few: '$count значения',
      one: '$count значение',
    );
    return '$_temp0 · $direction';
  }

  @override
  String get choiceHarderDown => 'вниз по списку тяжелее';

  @override
  String get choiceEasierDown => 'вниз по списку легче';

  @override
  String choiceDeleteSaved(String name) {
    return 'Удалить «$name»';
  }

  @override
  String get choicePick => 'Выберите значение';

  @override
  String get choiceNoList =>
      'У этого упражнения пока нет списка. Добавьте значения в плане.';

  @override
  String get choiceClear => 'Очистить';

  @override
  String choiceTip(int reps, String from, String value) {
    return 'В прошлый раз $reps повт. на «$from»: попробуйте «$value»';
  }

  @override
  String get choiceRecordHardest => 'Самое тяжёлое значение';

  @override
  String get choiceRecordMostReps => 'Больше всего повторов по значениям';

  @override
  String get choiceProgressHint =>
      'Самое тяжёлое значение каждой тренировки; чем выше, тем тяжелее.';

  @override
  String choiceRepsAt(int reps) {
    return '$reps повт.';
  }

  @override
  String get exNameRequired => 'Дайте упражнению название';

  @override
  String get exVideoInvalid => 'Не похоже на ссылку';

  @override
  String exDeleteTitle(String name) {
    return 'Удалить «$name»?';
  }

  @override
  String get exDeleteBody =>
      'Оно исчезнет из списка упражнений. Тренировки, где вы его делали, не изменятся.';

  @override
  String get exEmptyTitle => 'Упражнений пока нет';

  @override
  String get exEmptyBody =>
      'Импортируйте программу или добавьте своё упражнение.';

  @override
  String get exNoMatchTitle => 'Ничего не найдено';

  @override
  String get exNoMatchBody =>
      'Попробуйте другое название или сбросьте фильтры.';

  @override
  String get exClearFilters => 'Сбросить фильтры';

  @override
  String get exWatchVideo => 'Смотреть видео';

  @override
  String get exOpenVideo => 'Открыть видео';

  @override
  String get exCoachNote => 'Из программы';

  @override
  String get exAlternatives => 'Замены';

  @override
  String get exNotes => 'Мои заметки';

  @override
  String get exAddNote => 'Добавить заметку';

  @override
  String get exEditNote => 'Изменить заметку';

  @override
  String get exNoteHint => 'Высота сиденья, хват, на что обратить внимание…';

  @override
  String get exNoNotes =>
      'Записывайте сюда настройки тренажёра, хват и подсказки на следующий раз.';

  @override
  String get exNoteEdited => 'изменено';

  @override
  String get exDeleteNote => 'Удалить заметку';

  @override
  String exShowAllNotes(int count) {
    return 'Показать все ($count)';
  }

  @override
  String get exShowLess => 'Свернуть';

  @override
  String get exRecords => 'Рекорды';

  @override
  String get exRecordWeight => 'Самый тяжёлый';

  @override
  String get exRecordOneRm => 'Расч. 1ПМ';

  @override
  String get exRecordReps => 'Больше всего повторов';

  @override
  String get exRecordVolume => 'Лучший объём';

  @override
  String get exProgress => 'Прогресс';

  @override
  String get exChartOneRm => 'Расч. 1ПМ';

  @override
  String get exChartTopSet => 'Топ-подход';

  @override
  String get exChartVolume => 'Объём';

  @override
  String get exChartNeedsData =>
      'Сделайте его ещё раз, и здесь появится тренд.';

  @override
  String get exChartNoData => 'Веса пока не записаны.';

  @override
  String get exHistory => 'История';

  @override
  String get exNoHistoryTitle => 'Ещё не делали';

  @override
  String get exNoHistoryBody =>
      'Когда вы запишете это упражнение, здесь появится каждый подход.';

  @override
  String get histViewWorkouts => 'Тренировки';

  @override
  String get histViewCalendar => 'Календарь';

  @override
  String get histViewProgress => 'Прогресс';

  @override
  String get histThisWeek => 'Эта неделя';

  @override
  String get histThisMonth => 'Этот месяц';

  @override
  String get histTotal => 'Всего';

  @override
  String histRecords(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count рекорда',
      many: '$count рекордов',
      few: '$count рекорда',
      one: '$count рекорд',
    );
    return '$_temp0';
  }

  @override
  String get histUnfinished => 'Не закончена';

  @override
  String get histEmptyTitle => 'Тренировок пока нет';

  @override
  String get histEmptyBody =>
      'Здесь появится каждая законченная тренировка: подходы, рекорды и прогресс со временем.';

  @override
  String get histEmptyImport => 'Импортировать прошлые тренировки';

  @override
  String get histNoWorkoutThatDay => 'В этот день тренировок нет.';

  @override
  String get histPrevMonth => 'Предыдущий месяц';

  @override
  String get histNextMonth => 'Следующий месяц';

  @override
  String get histTrainingDays => 'Тренировочные дни';

  @override
  String get histPerWeek => 'Дней в неделю';

  @override
  String get histStreak => 'Недель подряд';

  @override
  String get histExercisesTrained => 'Упражнения';

  @override
  String get histWeeklyVolume => 'Объём по неделям';

  @override
  String get histWeeklyVolumeSub => 'Вес × повторы, последние 12 недель';

  @override
  String get histConsistency => 'Регулярность';

  @override
  String get histConsistencySub => 'Тренировочных дней в неделю';

  @override
  String histDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count дня',
      many: '$count дней',
      few: '$count дня',
      one: '$count день',
    );
    return '$_temp0';
  }

  @override
  String get histMuscleSets => 'Подходы по группам мышц';

  @override
  String get histRangeThisWeek => 'Эта неделя';

  @override
  String get histRangeLastWeek => 'Прошлая неделя';

  @override
  String get histRangeFourWeeks => '4 недели';

  @override
  String get histMuscleFourWeeksSub =>
      'В среднем за неделю, последние четыре недели';

  @override
  String get histMuscleNone => 'За этот период подходов нет.';

  @override
  String get actTitle => 'Активность';

  @override
  String get actWorkouts => 'Тренировки';

  @override
  String get actPerWeek => 'В неделю';

  @override
  String get actCurrentRun => 'Текущая серия';

  @override
  String get actLongestRun => 'Самая длинная серия';

  @override
  String actWeeks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'недели подряд',
      many: 'недель подряд',
      few: 'недели подряд',
      one: 'неделя подряд',
    );
    return '$_temp0';
  }

  @override
  String get actYearEmpty => 'В этом году тренировок нет.';

  @override
  String get actTapDay =>
      'Нажмите на день на карте, чтобы увидеть его тренировки.';

  @override
  String actDaySets(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count рабочего подхода',
      many: '$count рабочих подходов',
      few: '$count рабочих подхода',
      one: '$count рабочий подход',
    );
    return '$_temp0';
  }

  @override
  String get actOlderYear => 'Годом раньше';

  @override
  String get actNewerYear => 'Годом позже';

  @override
  String get actLegendHint => 'Оттенок — по рабочим подходам';

  @override
  String get actLegendFewer => 'Меньше';

  @override
  String get actLegendMore => 'Больше';

  @override
  String actCardYear(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count тренировки',
      many: '$count тренировок',
      few: '$count тренировки',
      one: '$count тренировка',
    );
    return '$_temp0 в этом году';
  }

  @override
  String actCardRun(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count недели подряд',
      many: '$count недель подряд',
      few: '$count недели подряд',
      one: '$count неделя подряд',
      zero: 'Серии недель сейчас нет',
    );
    return '$_temp0';
  }

  @override
  String get volTitle => 'Объём по мышцам';

  @override
  String get volRangeCustom => 'Своё';

  @override
  String get volAveragePerWeek => 'в среднем за неделю';

  @override
  String get volMuscles => 'Мышцы';

  @override
  String get volSetsPerWeek => 'подходов в неделю · к прошлому';

  @override
  String get volRangeHint =>
      'Светлая полоса – 10–20 подходов в неделю: на столько часто выходят те, кто хочет, чтобы мышца росла. Это ориентир, а не приговор: что подходит вам, зависит от ваших тренировок.';

  @override
  String get volNotTrained => 'В этот период не тренировали';

  @override
  String get volHowTitle => 'Как считаются подходы';

  @override
  String get volHowBody =>
      'Рабочий подход — это один подход для основных мышц упражнения и половина для вспомогательных. Дроп-сеты и другие подходы, продолжающие предыдущий, считаются за половину; разминка не считается. Подход до отказа считается как любой другой.';

  @override
  String get volLegendUnit => 'подходов в неделю';

  @override
  String volSourcesTotal(String sets) {
    return 'За этот период подходов: $sets';
  }

  @override
  String get volSourcesNone =>
      'За этот период эту мышцу ничего не тренировало.';

  @override
  String get volSourcesExercises => 'Упражнения';

  @override
  String get volSourcesWorkouts => 'Тренировки';

  @override
  String volSets(String sets) {
    return '$sets подх.';
  }

  @override
  String get volCardNone => 'На этой неделе подходов пока нет.';

  @override
  String volCardTop(String muscles) {
    return 'На этой неделе: $muscles';
  }

  @override
  String get histDuration => 'Длительность';

  @override
  String get histSetsLabel => 'Подходы';

  @override
  String get histVolume => 'Объём';

  @override
  String get histRecordsLabel => 'Рекорды';

  @override
  String get histEditWorkout => 'Изменить тренировку';

  @override
  String get histDeleteWorkout => 'Удалить тренировку';

  @override
  String get histDeleteTitle => 'Удалить эту тренировку?';

  @override
  String histDeleteBody(int sets) {
    return 'Все записанные в ней подходы ($sets) тоже удалятся. Отменить это нельзя.';
  }

  @override
  String get histNotFound => 'Этой тренировки здесь больше нет.';

  @override
  String get histNoteThatDay => 'Заметка того дня';

  @override
  String get histWorkoutDeleted => 'Тренировка удалена';

  @override
  String get tabExercises => 'Упражнения';

  @override
  String get effortRir => 'RIR';

  @override
  String get effortRpe => 'RPE';

  @override
  String rpeTarget(String rpe) {
    return 'RPE $rpe';
  }

  @override
  String get editRpeTooltip => 'Целевое усилие (RPE)';

  @override
  String get editRpeNone => 'Без RPE';

  @override
  String get editRpeNoneLong => 'Без цели по RPE';

  @override
  String get editRpeFailure => 'RPE 10 · до отказа';

  @override
  String tipDeloadBannerRpe(String rpe) {
    return 'Разгрузка · RPE не выше $rpe. Сегодня легче.';
  }

  @override
  String get genRpe => 'Цели по RPE';

  @override
  String get smartTitle => 'Умная тренировка';

  @override
  String get smartTodayCard => 'Что тренировать сегодня?';

  @override
  String get smartTodayCardBody => 'Под ваш зал, цель и восстановление';

  @override
  String get smartChoice => 'Сегодня';

  @override
  String get smartChoiceAuto => 'Рекомендуем';

  @override
  String get smartChoiceMuscles => 'Выбрать мышцы';

  @override
  String get smartMusclesTitle => 'Какие мышцы тренировать';

  @override
  String get smartMusclesDone => 'Готово';

  @override
  String get smartMusclesNone => 'Не выбрано';

  @override
  String smartMusclesMore(String names, int count) {
    return '$names +$count';
  }

  @override
  String smartWhyAuto(String day) {
    return 'Рекомендация ($day): отдохнувшие мышцы, у которых на этой неделе больше всего недобора';
  }

  @override
  String smartWhySplit(String day) {
    return 'Ваш день: $day';
  }

  @override
  String get smartWhyMuscles => 'Мышцы, которые вы выбрали';

  @override
  String smartTargetShort(int percent, int sets, int target) {
    return '$percent% · $sets/$target подх.';
  }

  @override
  String get smartTargetLegend =>
      '% восстановления · рабочие подходы за неделю из недельной цели';

  @override
  String smartEstimate(int minutes, int available) {
    return 'около $minutes из $available мин';
  }

  @override
  String get smartSupersets =>
      'Упражнения объединены в суперсеты, чтобы уложиться во время';

  @override
  String smartLoad(String weight, String unit) {
    return '$weight $unit';
  }

  @override
  String get smartLoadProgression => 'следующий шаг';

  @override
  String get smartLoadMax => 'по вашему лучшему подходу';

  @override
  String get smartLoadRelated => 'по похожему упражнению';

  @override
  String get smartLoadStarter => 'первый раз, начните с малого';

  @override
  String smartFirstNote(String weight) {
    return 'Первый раз: начните примерно с $weight и найдите вес, при котором остаются два повтора в запасе.';
  }

  @override
  String get smartActions => 'Действия с упражнением';

  @override
  String smartSupersetTag(String group) {
    return 'Суперсет $group';
  }

  @override
  String get smartActionSets => 'Изменить подходы';

  @override
  String get smartActionUp => 'Выше';

  @override
  String get smartActionDown => 'Ниже';

  @override
  String get smartActionLess => 'Рекомендовать реже';

  @override
  String get smartActionNever => 'Больше не рекомендовать';

  @override
  String get smartSetsTitle => 'Рабочие подходы';

  @override
  String get smartAdd => 'Добавить упражнение';

  @override
  String get smartSaveRoutine => 'Сохранить как шаблон';

  @override
  String get smartSaved => 'Сохранено в ваши шаблоны';

  @override
  String smartLessDone(String name) {
    return '«$name» будет появляться реже';
  }

  @override
  String smartNeverDone(String name) {
    return '«$name» больше не будет в рекомендациях';
  }

  @override
  String get smartConditioning => 'Выносливость';

  @override
  String smartConditioningLine(int minutes) {
    return '$minutes мин кардио в конце';
  }

  @override
  String get smartCardioWarmUp => 'Кардио для разминки';

  @override
  String smartCardioWarmUpLine(int minutes) {
    return '$minutes мин легко перед силовой';
  }

  @override
  String get smartCardioZone2 => 'Блок в зоне 2';

  @override
  String smartCardioZone2Line(int minutes) {
    return '$minutes мин легко в зоне 2 в конце';
  }

  @override
  String get smartCardioAdd => 'Добавить кардио';

  @override
  String get smartCardioChoose => 'Кардио в этой тренировке';

  @override
  String get smartCardioAuto => 'Подходит к вашей цели';

  @override
  String get smartCardioAutoHint =>
      'Выбрано по вашей цели и свободному времени';

  @override
  String get smartCardioWarmUpHint =>
      'Несколько лёгких минут перед первым упражнением';

  @override
  String get smartCardioFinisherHint =>
      'Коротко и тяжело после силовой; уставшие ноги щадим';

  @override
  String get smartCardioZone2Hint =>
      '15–20 лёгких минут для выносливости и снижения жира';

  @override
  String get smartCardioNone => 'Без кардио';

  @override
  String get smartAdaptedTitle => 'Сегодняшний день программы, под этот зал';

  @override
  String smartAdaptedBody(String day, String program, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count упражнения',
      many: '$count упражнений',
      few: '$count упражнения',
      one: '$count упражнение',
    );
    return '«$day» из «$program»: те же мышцы и подходы, а $_temp0 заменили на то, что есть в этом зале.';
  }

  @override
  String smartAdaptedPaused(String day, String program) {
    return '«$day» из «$program»: программа на паузе, поэтому день засчитается как отдельная тренировка.';
  }

  @override
  String smartAdaptedSwap(String from, String to) {
    return '$from → $to';
  }

  @override
  String get smartAdaptedStart => 'Начать этот вариант';

  @override
  String get smartProfileHint =>
      'Укажите цель и опыт, и тренировки станут точнее';

  @override
  String smartGoal(String goal) {
    return 'Цель: $goal';
  }

  @override
  String smartWorkoutName(String title) {
    return 'Умная · $title';
  }

  @override
  String get profileTitle => 'Профиль тренировок';

  @override
  String get profileGoal => 'Цель';

  @override
  String get profileGoalLoseFat => 'Сбросить жир';

  @override
  String get profileGoalGeneralFitness => 'Общая форма';

  @override
  String get profileGoalBuildMuscle => 'Набрать мышцы';

  @override
  String get profileGoalGetStronger => 'Стать сильнее';

  @override
  String get profileLevel => 'Опыт';

  @override
  String get profileLevelBeginner => 'Начинающий';

  @override
  String get profileLevelIntermediate => 'Средний';

  @override
  String get profileLevelAdvanced => 'Продвинутый';

  @override
  String get profileDays => 'Дней в неделю';

  @override
  String get profileMinutes => 'Обычная длительность';

  @override
  String get profileSplit => 'Сплит';

  @override
  String get profileSplitAuto => 'Авто';

  @override
  String get profileSplitFullBody => 'Всё тело';

  @override
  String get profileSplitUpperLower => 'Верх / низ';

  @override
  String get profileSplitPushPullLegs => 'Жим / тяга / ноги';

  @override
  String profileSplitAutoHint(String split, int days) {
    return 'Авто: $split при $days дн. в неделю';
  }

  @override
  String get profileRir => 'Цели по усилию в рабочих подходах';

  @override
  String get profileRirHint =>
      'Рабочие подходы получают целевой RIR (или RPE). Разминочные — никогда.';

  @override
  String get profileVariety => 'Разнообразие упражнений';

  @override
  String get profileVarietyLow => 'Низкое';

  @override
  String get profileVarietyMedium => 'Среднее';

  @override
  String get profileVarietyHigh => 'Высокое';

  @override
  String get profileVarietyHint =>
      'Низкое — ваши привычные упражнения; высокое — меняются от тренировки к тренировке';

  @override
  String get profileExercises => 'Предпочтения по упражнениям';

  @override
  String get profileExercisesEmpty =>
      'Отмечайте упражнения из умной тренировки: любимое, реже или никогда.';

  @override
  String get profilePrefFavorite => 'Любимое';

  @override
  String get profilePrefLess => 'Реже';

  @override
  String get profilePrefNever => 'Никогда';

  @override
  String get profilePrefClear => 'Без предпочтения';

  @override
  String get profileSettingsGroup => 'Тренировки';

  @override
  String profileSettingsSubtitle(String goal, int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days дня',
      many: '$days дней',
      few: '$days дня',
      one: '$days день',
    );
    return '$goal · $_temp0 в неделю';
  }

  @override
  String get settingsDistanceUnit => 'Единица расстояния';

  @override
  String get settingsDistanceKm => 'Километры (км)';

  @override
  String get settingsDistanceMi => 'Мили (ми)';

  @override
  String get settingsWeightStep => 'Шаг подсказок веса';

  @override
  String get settingsWeightStepUsual => 'Автоматически';

  @override
  String get settingsWeightStepHint =>
      'Подсказанные веса (разминка, прогрессия, умные тренировки, часы) округляются до этого шага, так что при 1 кг вы никогда не увидите 17,5 кг. «Автоматически» берёт веса вашего зала, иначе ваши блины, иначе 2,5 кг (5 фунтов). Веса, указанные для зала, всё равно важнее. Ввести можно любой вес, и ваши записи не меняются.';

  @override
  String get settingsDistanceHint =>
      'Расстояния всегда хранятся в метрах. Пока вы не выбрали единицу, она следует за единицей веса.';

  @override
  String get settingsTrackEffort => 'Учитывать усилие (RIR/RPE)';

  @override
  String get settingsTrackEffortOn =>
      'В рабочих подходах, где в плане есть цель, спрашиваем повторы в запасе.';

  @override
  String get settingsTrackEffortOff =>
      'Ни столбца усилия, ни целей, ни вопросов — ни здесь, ни на часах. Прогресс идёт по повторам и весу. Записанное раньше усилие сохранится.';

  @override
  String get planEffortLabel => 'Учёт усилия (RIR/RPE)';

  @override
  String get planEffortSetting => 'Как в настройках';

  @override
  String get planEffortOn => 'Вкл.';

  @override
  String get planEffortOff => 'Выкл.';

  @override
  String get planEffortSettingOnHelp =>
      'Как в настройках: там учёт усилия включён.';

  @override
  String get planEffortSettingOffHelp =>
      'Как в настройках: там учёт усилия выключен.';

  @override
  String get planEffortOnHelp =>
      'Рабочие подходы здесь показывают и спрашивают усилие, что бы ни стояло в настройках.';

  @override
  String get planEffortOffHelp =>
      'Здесь нет целей и вопросов по усилию; прогресс идёт по повторам и весу. Уже заданные цели сохранятся.';

  @override
  String get settingsEffortScale => 'Шкала усилия';

  @override
  String get settingsEffortRir => 'RIR';

  @override
  String get settingsEffortRpe => 'RPE';

  @override
  String get settingsEffortHint =>
      'RIR — сколько повторов осталось в запасе, RPE — оценка усилия из 10: RPE — это 10 минус RIR, то есть RIR 2 – это RPE 8. Переключение меняет только показ и ввод усилия, но не ваши записи.';

  @override
  String get columnTime => 'Время';

  @override
  String cardioPace(String pace, String unit) {
    return '$pace /$unit';
  }

  @override
  String cardioSpeed(String speed, String unit) {
    return '$speed $unit/ч';
  }

  @override
  String get cardioTimeHint => 'мм:сс';

  @override
  String get stopwatchStart => 'Запустить секундомер';

  @override
  String get stopwatchStop => 'Остановить секундомер';

  @override
  String get inputCardio => 'Кардио';

  @override
  String get inputDistance => 'Время + расстояние';

  @override
  String get exMeasureDistance => 'Время и расстояние';

  @override
  String get exMeasureDistanceHelp =>
      'Кардио вроде бега, велосипеда или гребли; темп и скорость посчитаем за вас.';

  @override
  String get editCardioTimeHint => 'Время, напр. 20:00';

  @override
  String editDistanceHint(String unit) {
    return 'Расстояние ($unit)';
  }

  @override
  String get exRecordDistance => 'Самое дальнее';

  @override
  String get exRecordDuration => 'Самое долгое время';

  @override
  String get exRecordPace => 'Лучший темп';

  @override
  String get exChartDistance => 'Расстояние';

  @override
  String get exChartDuration => 'Время';

  @override
  String get exChartPace => 'Темп';

  @override
  String get exChartNoCardio => 'Время и расстояние пока не записаны.';

  @override
  String get summaryDistance => 'Расстояние';

  @override
  String get summaryCardioTime => 'Время кардио';

  @override
  String get histDistance => 'Расстояние';

  @override
  String get webToolsTitle => 'MCP и API';

  @override
  String get webToolsSubtitle =>
      'Подключить ассистента или создать ключ API, на сайте';

  @override
  String get webToolsFailed =>
      'Страница не открылась. Попробуйте, когда будет связь.';

  @override
  String get cardioTitle => 'Кардио';

  @override
  String get cardioTodayTitle => 'Кардио на сегодня';

  @override
  String get cardioWeekTitle => 'Эта неделя';

  @override
  String get cardioProgressTitle => 'Прогресс в кардио';

  @override
  String get cardioStartSession => 'Начать занятие';

  @override
  String get cardioOptional => 'По желанию';

  @override
  String get cardioSettingsTitle => 'Настройки кардио';

  @override
  String get cardioSettingsOpen => 'Настройки кардио';

  @override
  String cardioSessionTitle(String type, String modality) {
    return '$type · $modality';
  }

  @override
  String cardioMinutes(int minutes) {
    return '$minutes мин';
  }

  @override
  String get cardioModRun => 'Бег на улице';

  @override
  String get cardioModTreadmill => 'Беговая дорожка';

  @override
  String get cardioModRowing => 'Гребной тренажёр';

  @override
  String get cardioModBike => 'Велотренажёр';

  @override
  String get cardioModAirBike => 'Аэробайк';

  @override
  String get cardioModElliptical => 'Эллипсоид';

  @override
  String get cardioModStairs => 'Степпер';

  @override
  String get cardioModSkiErg => 'Лыжный тренажёр';

  @override
  String get cardioModJumpRope => 'Скакалка';

  @override
  String get cardioModWalk => 'Ходьба';

  @override
  String get cardioTypeEasy => 'Легко';

  @override
  String get cardioTypeLong => 'Длинная';

  @override
  String get cardioTypeTempo => 'Темповая';

  @override
  String get cardioTypeIntervals => 'Интервалы';

  @override
  String get cardioTypeHills => 'Горки';

  @override
  String get cardioTypeHiit => 'HIIT';

  @override
  String get cardioTypeRecoveryWalk => 'Восстановительная ходьба';

  @override
  String get cardioTypeRunWalk => 'Бег/ходьба';

  @override
  String get cardioSegWarmup => 'Разминка';

  @override
  String get cardioSegSteady => 'Ровно';

  @override
  String get cardioSegWork => 'Работа';

  @override
  String get cardioSegRecovery => 'Восстановление';

  @override
  String get cardioSegCooldown => 'Заминка';

  @override
  String get cardioSegRun => 'Бег';

  @override
  String get cardioSegWalk => 'Ходьба';

  @override
  String cardioEffort(int effort) {
    return 'Усилие $effort/10';
  }

  @override
  String cardioZone(int zone) {
    return 'Зона $zone';
  }

  @override
  String cardioIncline(String incline) {
    return 'наклон $incline %';
  }

  @override
  String cardioRepeats(int count, String what) {
    return '$count × $what';
  }

  @override
  String get cardioWhyHard => 'На этой неделе пора провести тяжёлое занятие.';

  @override
  String get cardioWhyEasy => 'Лёгкая аэробная работа строит базу.';

  @override
  String get cardioWhyLegs =>
      'Ноги ещё не отошли от силовой, поэтому сегодня легко, чтобы их поберечь.';

  @override
  String get cardioWhyBeforeKey =>
      'Скоро важное занятие, поэтому сегодня легко, чтобы поберечь ноги.';

  @override
  String get cardioWhyPlanned => 'Это есть в плане на сегодня.';

  @override
  String get cardioWhyAfterHard => 'Вчера было тяжело, поэтому сегодня легко.';

  @override
  String get cardioWhyWeekDone =>
      'Кардио на эту неделю сделано. Это сверх плана.';

  @override
  String get cardioWhyRunWalk => 'Следующий шаг вашего плана «бег/ходьба».';

  @override
  String get cardioPacesOwn => 'Темп по вашим последним результатам';

  @override
  String get cardioPacesDefault =>
      'Темп для начинающих, пока вы не запишете пробежку';

  @override
  String get cardioByEffort =>
      'По ощущениям: запишите занятие с расстоянием, чтобы получить темп';

  @override
  String cardioWeekSessions(int done, int total) {
    return 'Занятий: $done из $total';
  }

  @override
  String cardioWeekMinutes(int done, int total) {
    return '$done из $total мин';
  }

  @override
  String cardioWeekStreak(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'До этой $count недели подряд',
      many: 'До этой $count недель подряд',
      few: 'До этой $count недели подряд',
      one: 'До этой $count неделя подряд',
      zero: 'Первая неделя',
    );
    return '$_temp0';
  }

  @override
  String get cardioMixHard => 'Тяжело';

  @override
  String get cardioMixEasy => 'Легко';

  @override
  String get cardioTrainOn => 'На чём заниматься';

  @override
  String get cardioSuggested => 'Советуем';

  @override
  String get cardioGoal => 'Цель';

  @override
  String get cardioGoalLoseFat => 'Сбросить жир';

  @override
  String get cardioGoalFitness => 'Общая форма';

  @override
  String get cardioGoalMuscle => 'Набрать мышцы';

  @override
  String get cardioGoalStrength => 'Стать сильнее';

  @override
  String get cardioFocus => 'Бег';

  @override
  String get cardioFocusKeepFit => 'Держать форму';

  @override
  String get cardioFocusBeginner => 'Начать бегать';

  @override
  String get cardioFocus5k => '5 км';

  @override
  String get cardioFocus10k => '10 км';

  @override
  String get cardioFavouriteAny => 'Любое';

  @override
  String get cardioActivitiesIDo => 'Чем я занимаюсь';

  @override
  String get cardioActivitiesIDoLine =>
      'Предлагаются и планируются только эти. Любое другое можно начать вручную.';

  @override
  String get cardioActivitiesAll => 'Все';

  @override
  String cardioActivitiesAllBut(String name) {
    return 'Все, кроме «$name»';
  }

  @override
  String cardioActivitiesCount(int done, int all) {
    return '$done из $all';
  }

  @override
  String get cardioSettingsRowAll => 'Все виды';

  @override
  String cardioSettingsRowCount(int done, int all) {
    return 'Видов: $done из $all';
  }

  @override
  String get cardioSave => 'Сохранить';

  @override
  String cardioSegmentOf(int index, int total) {
    return 'Отрезок $index из $total';
  }

  @override
  String cardioNextSegment(String what) {
    return 'Дальше: $what';
  }

  @override
  String get cardioLastSegment => 'Последний отрезок';

  @override
  String get cardioTimerStart => 'Начать';

  @override
  String get cardioTimerPause => 'Пауза';

  @override
  String get cardioTimerResume => 'Продолжить';

  @override
  String get cardioTimerNext => 'Дальше';

  @override
  String get cardioTimerDone => 'Все отрезки пройдены';

  @override
  String cardioTimerLeft(String time) {
    return 'осталось $time';
  }

  @override
  String cardioTimerGo(String distance) {
    return 'Пройдите $distance';
  }

  @override
  String get cardioDetails => 'Подробности';

  @override
  String get cardioDetailsTitle => 'Подробности кардио';

  @override
  String get cardioDetailsFor => 'Для';

  @override
  String get cardioWholeSession => 'Всё занятие';

  @override
  String cardioSegmentNumber(int index) {
    return 'Отрезок $index';
  }

  @override
  String get cardioInclineField => 'Наклон %';

  @override
  String get cardioLevelField => 'Уровень';

  @override
  String get cardioCadenceField => 'Каденс';

  @override
  String get cardioStrokeRateField => 'Темп гребков';

  @override
  String get cardioHeartRateField => 'Средний пульс';

  @override
  String get cardioCaloriesField => 'Калории';

  @override
  String get cardioDetailsSaved => 'Подробности сохранены';

  @override
  String get cardioStatsTime => 'Время в неделю';

  @override
  String get cardioStatsDistance => 'Расстояние в неделю';

  @override
  String get cardioStatsPace => 'Темп';

  @override
  String get cardioStatsBest => 'Лучшие результаты';

  @override
  String get cardioStatsLongest => 'Самое долгое';

  @override
  String get cardioStatsFarthest => 'Самое дальнее';

  @override
  String get cardioStatsByModality => 'По видам';

  @override
  String cardioStatsSessions(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count занятия',
      many: '$count занятий',
      few: '$count занятия',
      one: '$count занятие',
    );
    return '$_temp0';
  }

  @override
  String get cardioNoHistory => 'Кардио пока нет';

  @override
  String get cardioNoHistoryBody =>
      'Проведите сегодняшнее занятие, и здесь появится прогресс.';

  @override
  String cardioHistoryCardLine(int minutes) {
    return '$minutes мин кардио на этой неделе';
  }

  @override
  String get cardioHistoryCardNone => 'На этой неделе кардио пока нет';

  @override
  String cardioDistanceLabel(String distance) {
    return '$distance';
  }

  @override
  String get cardioHalfMarathon => 'Полумарафон';

  @override
  String get cardioStartFailed => 'Не удалось начать занятие';

  @override
  String get cardioModSwim => 'Плавание';

  @override
  String get cardioModCycle => 'Велосипед на улице';

  @override
  String get cardioModHike => 'Поход';

  @override
  String get cardioModOther => 'Другая активность';

  @override
  String get cardioPacesDefaultSwim =>
      'Темп для начинающих, пока вы не запишете плавание';

  @override
  String get cardioElevationField => 'Набор высоты (м)';

  @override
  String get cardioPoolField => 'Длина бассейна (м)';

  @override
  String get cardioLapsField => 'Бассейны';

  @override
  String get cardioStrokeField => 'Стиль';

  @override
  String get cardioEffortField => 'Усилие (1–10)';

  @override
  String get cardioStrokeFreestyle => 'Вольный стиль';

  @override
  String get cardioStrokeBreaststroke => 'Брасс';

  @override
  String get cardioStrokeBackstroke => 'На спине';

  @override
  String get cardioStrokeButterfly => 'Баттерфляй';

  @override
  String get cardioStrokeMixed => 'Смешанный';

  @override
  String get cardioLogSession => 'Записать занятие';

  @override
  String get cardioLogTitle => 'Записать занятие';

  @override
  String get cardioLogActivity => 'Активность';

  @override
  String get cardioLogName => 'Чем вы занимались?';

  @override
  String get cardioLogNameHint => 'Футбол, теннис, йога, скалолазание…';

  @override
  String get cardioLogTime => 'Время (минуты или 1:05:00)';

  @override
  String cardioLogDistance(String unit) {
    return 'Расстояние ($unit)';
  }

  @override
  String get cardioLogToday => 'Сегодня';

  @override
  String get cardioLogYesterday => 'Вчера';

  @override
  String get cardioLogMissing => 'Укажите, сколько это заняло.';

  @override
  String get cardioLogNameMissing => 'Назовите занятие.';

  @override
  String cardioLogSaved(String name) {
    return 'Записано: $name';
  }

  @override
  String get cardioLogFailed =>
      'Не удалось записать занятие. Попробуйте снова.';

  @override
  String get tipDeloadBannerPlain => 'Разгрузка · сегодня легче.';

  @override
  String tipIntroBanner(String rir) {
    return 'Вводная неделя · RIR $rir или больше. Держитесь подальше от отказа.';
  }

  @override
  String tipIntroBannerRpe(String rpe) {
    return 'Вводная неделя · RPE не выше $rpe. Держитесь подальше от отказа.';
  }

  @override
  String get tipIntroBannerPlain =>
      'Вводная неделя · держитесь подальше от отказа.';

  @override
  String get tipIntro => 'вводная неделя, без прибавки';

  @override
  String rirAtLeast(String rir) {
    return 'RIR $rir+';
  }

  @override
  String rpeAtMost(String rpe) {
    return 'RPE ≤$rpe';
  }

  @override
  String get weekKindTitle => 'Тип недели';

  @override
  String get weekKindNormal => 'Обычная';

  @override
  String get weekKindIntro => 'Вводная';

  @override
  String get weekKindDeload => 'Разгрузка';

  @override
  String get weekKindNormalHelp =>
      'Тренируйтесь по целям усилия из плана. Прогресс учитывается.';

  @override
  String get weekKindIntroHelp =>
      'Лёгкая первая неделя. Держитесь подальше от целевого усилия; ничего не считается неудачей, и веса не растут.';

  @override
  String get weekKindDeloadHelp =>
      'Неделя полегче для восстановления. Веса снижаются; ничего не считается неудачей или шагом назад.';

  @override
  String get weekKindLooksLighter =>
      'Цели этой недели легче, чем на прошлой. Это разгрузка?';

  @override
  String weekKindThisWeek(String unit) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'Этот цикл',
      'other': 'Эта неделя',
    });
    return '$_temp0';
  }

  @override
  String get historyIntroWeekNote =>
      'Сделано во вводную неделю: в прогресс не идёт.';

  @override
  String get historyDeloadWeekNote =>
      'Сделано в разгрузочную неделю: в прогресс не идёт.';

  @override
  String weeklyProgressEasy(String kind) {
    return 'Неделя: $kind';
  }

  @override
  String get editLoggedSet => 'Изменить подход';

  @override
  String get gpsTrack => 'Записывать по GPS';

  @override
  String get gpsTrackWhy =>
      'Измеряет расстояние и рисует маршрут. Местоположение читается, только пока идёт запись, а маршрут остаётся на этом телефоне.';

  @override
  String get gpsAskFailed => 'Для записи по GPS нужен доступ к местоположению.';

  @override
  String get gpsDenied =>
      'Доступ к местоположению для Sore Today выключен. Разрешите его в настройках или введите расстояние вручную.';

  @override
  String get gpsReduced =>
      'Точная геопозиция выключена, и маршрут сильно собьётся. Включите её в настройках или введите расстояние вручную.';

  @override
  String get gpsServicesOff =>
      'Службы геолокации на этом телефоне выключены. Включите их в настройках или введите расстояние вручную.';

  @override
  String get gpsNoBackground =>
      'Этот телефон не запишет маршрут с заблокированным экраном. Держите Sore Today открытым или введите расстояние вручную.';

  @override
  String get gpsLost =>
      'GPS остановлен: доступ к местоположению выключили. Остальное введите вручную.';

  @override
  String get gpsOpenSettings => 'Открыть настройки';

  @override
  String get gpsByHand => 'Ввести вручную';

  @override
  String get gpsAutoPause => 'Автопауза при остановке';

  @override
  String get gpsAutoPaused => 'Автопауза';

  @override
  String get gpsWaiting => 'Ждём GPS…';

  @override
  String get gpsWeak => 'Слабый сигнал GPS';

  @override
  String get gpsOk => 'GPS';

  @override
  String get gpsDistance => 'Расстояние';

  @override
  String get gpsMovingTime => 'Время в движении';

  @override
  String get gpsPace => 'Темп';

  @override
  String get gpsAvgPace => 'Средний темп';

  @override
  String get gpsSpeed => 'Скорость';

  @override
  String get gpsAvgSpeed => 'Средняя скорость';

  @override
  String get gpsClimb => 'Подъём';

  @override
  String gpsMeters(int meters) {
    return '$meters м';
  }

  @override
  String gpsToGo(String distance) {
    return 'осталось $distance';
  }

  @override
  String get gpsNotificationTitle => 'Записываем маршрут';

  @override
  String get gpsNotificationText =>
      'Sore Today использует GPS для вашего занятия.';

  @override
  String get gpsRoute => 'Маршрут';

  @override
  String get gpsSplits => 'Отрезки';

  @override
  String gpsSplitKm(int number) {
    return 'Км $number';
  }

  @override
  String gpsSplitMile(int number) {
    return 'Миля $number';
  }

  @override
  String get gpsRoutesTitle => 'Маршруты GPS';

  @override
  String gpsRoutesHint(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count маршрута на этом телефоне',
      many: '$count маршрутов на этом телефоне',
      few: '$count маршрута на этом телефоне',
      one: '$count маршрут на этом телефоне',
      zero: 'На этом телефоне нет маршрутов',
    );
    return '$_temp0. Синхронизируются только расстояние, время, подъём и отрезки.';
  }

  @override
  String get gpsDeleteRoutes => 'Удалить все маршруты';

  @override
  String get gpsDeleteRoutesBody =>
      'Карты ваших занятий удалятся с этого телефона навсегда. Расстояние, время, подъём и отрезки останутся в истории.';

  @override
  String get gpsRoutesInBackup => 'Добавлять маршруты в копии';

  @override
  String get gpsRoutesInBackupHint =>
      'Выключено: в копии есть расстояние, время, подъём и отрезки, но не то, где вы были.';

  @override
  String get heartRateTitle => 'Пульс';

  @override
  String get heartZonesTitle => 'Пульсовые зоны';

  @override
  String get heartZonesAutomatic => 'Автоматически';

  @override
  String get heartZonesManual => 'Свои';

  @override
  String get heartZonesUnknown => 'Пока неизвестно';

  @override
  String get heartZonesUnknownHint =>
      'Подключите Apple Health, чтобы получить пульс в покое, и укажите год рождения или максимальный пульс.';

  @override
  String heartZonesZone2(String range) {
    return 'Зона 2: $range';
  }

  @override
  String heartZoneName(int zone) {
    return 'Зона $zone';
  }

  @override
  String get heartZonesFrom => 'На основе чего';

  @override
  String get heartZonesBirthYear => 'Год рождения';

  @override
  String get heartZonesMax => 'Максимальный пульс';

  @override
  String get heartZonesMaxHint => 'Пусто: оценка по возрасту.';

  @override
  String get heartZonesOwn => 'Свои зоны';

  @override
  String get heartZonesOwnHint =>
      'Нижние границы зон 2–5 в ударах в минуту, напр. 133,146,159,172. Пусто: автоматически.';

  @override
  String get heartZoneAlerts => 'Сигналы зон на Apple Watch';

  @override
  String get heartZoneAlertsHint =>
      'Касание на запястье после 20 секунд вне целевой зоны отрезка.';

  @override
  String get devicesTitle => 'Устройства';

  @override
  String get devicesSignalLive => 'Устройства: на связи';

  @override
  String get devicesSignalTrouble => 'Устройства: не отвечают';

  @override
  String get devicesSignalOff => 'Устройства: не подключены';

  @override
  String get devicesWatch => 'Apple Watch';

  @override
  String get devicesWatchUses => 'Подходы и таймер отдыха';

  @override
  String get devicesWatchUsesHeart => 'Подходы, таймер отдыха и пульс';

  @override
  String get devicesStrapUses => 'Пульс';

  @override
  String get devicesStrapUsesWatch => 'Пульс, также на часах';

  @override
  String get devicesLive => 'На связи';

  @override
  String get devicesNotResponding => 'Не отвечает';

  @override
  String get devicesNotRespondingHint =>
      'Приложение на часах закрыто, либо часы далеко или не на руке. Записанное там придёт, когда связь вернётся.';

  @override
  String get devicesNotOpen => 'Не открыто';

  @override
  String get devicesNotOpenHint =>
      'Откройте приложение на часах, чтобы следить за тренировкой там.';

  @override
  String get devicesConnecting => 'Подключаемся…';

  @override
  String get devicesNoHeartRate => 'Нет пульса';

  @override
  String get devicesNoHeartRateHint =>
      'Подключено, но ударов нет. Смочите электроды и проверьте, плотно ли сидит датчик.';

  @override
  String get devicesLost => 'Связь потеряна';

  @override
  String get devicesLostHint =>
      'Подключится само. Не снимайте датчик и держите телефон рядом.';

  @override
  String devicesBpm(int bpm) {
    return '$bpm уд/мин';
  }

  @override
  String devicesBattery(int percent) {
    return 'Заряд $percent%';
  }

  @override
  String get devicesOpenOnWatch => 'Открыть на часах';

  @override
  String get devicesOpenAsked => 'Попросили часы открыть тренировку.';

  @override
  String get devicesOpenFailed => 'Не удалось связаться с часами.';

  @override
  String get devicesStrapSettings => 'Настройки пульса';

  @override
  String get watchLiveTitle => 'Прямой эфир с Apple Watch';

  @override
  String get watchLiveWaiting => 'Ждём Apple Watch…';

  @override
  String get watchLivePause => 'Пауза';

  @override
  String get watchLiveResume => 'Продолжить';

  @override
  String get watchLiveNext => 'Следующий отрезок';

  @override
  String get watchLiveEnd => 'Конец';

  @override
  String watchLiveZone(int zone) {
    return 'ЗОНА $zone';
  }

  @override
  String watchLiveLeft(String amount) {
    return 'осталось $amount';
  }

  @override
  String watchLiveOf(int segment, int segments) {
    return '$segment из $segments';
  }

  @override
  String get watchLivePaused => 'На паузе';

  @override
  String get watchLiveEstimate => 'прибл.';

  @override
  String get cardioStatsZones => 'Время в пульсовых зонах';

  @override
  String cardioStatsOnTarget(int percent) {
    return '$percent% запланированного времени в нужной зоне';
  }

  @override
  String get heartRateSourceTitle => 'Источник пульса';

  @override
  String get heartRateSourceAutomatic => 'Автоматически';

  @override
  String get heartRateSourceWatch => 'Apple Watch';

  @override
  String get heartRateSourceStrap => 'Нагрудный датчик Bluetooth';

  @override
  String get heartRateSourceNone => 'Нет';

  @override
  String heartRateUsingStrap(String strap) {
    return 'Берём с $strap; если датчик снят — с Apple Watch';
  }

  @override
  String get heartRateUsingWatch =>
      'Берём с Apple Watch; подключённый здесь датчик важнее';

  @override
  String get heartRateUsingWatchOnly =>
      'Только Apple Watch, даже если надет датчик';

  @override
  String heartRateUsingStrapOnly(String strap) {
    return 'Только $strap; если датчик снят, пульса не будет';
  }

  @override
  String get heartRateNoStrap => 'Подключите датчик ниже';

  @override
  String get heartRateUsingNone => 'Без пульса на тренировках';

  @override
  String get strapTitle => 'Нагрудный датчик Bluetooth';

  @override
  String get strapForget => 'Забыть';

  @override
  String get strapFind => 'Найти датчик';

  @override
  String get strapFindHint =>
      'Polar, Garmin, Wahoo или любой стандартный датчик пульса';

  @override
  String get strapConnected => 'Подключено';

  @override
  String get strapConnecting => 'Подключаемся…';

  @override
  String get strapDisconnected => 'Не подключено';

  @override
  String get strapNotUsed => 'Не используется';

  @override
  String get strapScanFailed =>
      'Bluetooth выключен или не разрешён для Sore Today';

  @override
  String get strapSearching => 'Ищем… наденьте датчик, чтобы он включился';

  @override
  String get strapTapToPair => 'Нажмите на свой датчик, чтобы подключить';

  @override
  String strapSignal(int bars) {
    return 'Сигнал $bars/4';
  }

  @override
  String get watchConflictTitle => 'Тренировка с Apple Watch';

  @override
  String watchConflictBody(String name) {
    return 'Часы начали «$name», пока на телефоне была открыта другая тренировка. Оставить обе или перенести подходы с часов в открытую здесь?';
  }

  @override
  String get watchConflictKeepBoth => 'Оставить обе';

  @override
  String get watchConflictMerge => 'Объединить';

  @override
  String get cardioChooseActivity => 'Выберите занятие';

  @override
  String get cardioChooseActivityLine =>
      'Любое занятие, с целью или просто так';

  @override
  String cardioGroupAtGym(String gym) {
    return 'В «$gym»';
  }

  @override
  String get cardioGroupMachines => 'Тренажёры';

  @override
  String get cardioGroupNoEquipment => 'Без оборудования';

  @override
  String get cardioGroupElsewhere => 'Не в этом зале';

  @override
  String get cardioGroupSkipped => 'Не из ваших занятий';

  @override
  String get cardioGroupElsewhereLine =>
      'Всё равно доступны, если вы где-то ещё';

  @override
  String get cardioGoalTitle => 'Цель';

  @override
  String get cardioGoalNone => 'Без цели';

  @override
  String get cardioGoalTime => 'Время';

  @override
  String get cardioGoalDistance => 'Расстояние';

  @override
  String get cardioGoalNoneLine => 'Идёт, пока вы не закончите.';

  @override
  String get cardioGoalCustom => 'Своё';

  @override
  String get cardioGoalMinutesField => 'Минуты';

  @override
  String cardioGoalDistanceField(String unit) {
    return 'Расстояние ($unit)';
  }

  @override
  String get cardioGoalInvalid => 'Введите число больше нуля.';

  @override
  String get cardioGoalStart => 'Начать';

  @override
  String get cardioGoalUnmeasuredLine =>
      'Расстояние здесь не измеряется: закончите, когда его покажет тренажёр.';

  @override
  String cardioFreeName(String activity, String goal) {
    return '$activity · $goal';
  }

  @override
  String cardioGoalOf(String goal) {
    return 'Цель $goal';
  }

  @override
  String get cardioGoalOpenLive => 'Без цели: закончите, когда захотите';

  @override
  String get cardioGoalReached =>
      'Цель достигнута. Продолжайте или заканчивайте.';

  @override
  String get cardioGoalElapsed => 'Прошло';

  @override
  String get cardioTimerFinish => 'Закончить';

  @override
  String get cardioGoalDone =>
      'Занятие сделано. Закончите тренировку, чтобы сохранить его.';

  @override
  String get cardioSuggestedToday => 'Советуем на сегодня';

  @override
  String get cardioActivitiesTitle => 'Начать занятие';

  @override
  String get cardioActivitiesLine =>
      'Просто начните, поставьте цель или доверьтесь приложению.';

  @override
  String get cardioMoreActivities => 'Ещё занятия';

  @override
  String get cardioFewerActivities => 'Меньше занятий';

  @override
  String get cardioWayJustGo => 'Просто начать';

  @override
  String get cardioWayGoal => 'Поставить цель';

  @override
  String get cardioWayGuided => 'Собрать';

  @override
  String get cardioJustGoLine =>
      'Старт сразу. Приложение только измеряет время, расстояние и пульс.';

  @override
  String get cardioJustGoLineNoDistance =>
      'Старт сразу. Приложение только измеряет время и пульс.';

  @override
  String get cardioGoalWayLine =>
      'Показывает, сколько осталось. Темп и зону держать не нужно.';

  @override
  String get cardioGuidedShorter => 'Короче';

  @override
  String get cardioGuidedLonger => 'Дольше';

  @override
  String get cardioIntentFatBurn => 'Жиросжигание';

  @override
  String get cardioIntentEndurance => 'Выносливость';

  @override
  String get cardioIntentTempo => 'Темповая';

  @override
  String get cardioIntentIntervals => 'Интервалы';

  @override
  String cardioRangeBpm(int low, int high) {
    return '$low–$high уд/мин';
  }

  @override
  String cardioRangeUpTo(int high) {
    return 'До $high уд/мин';
  }

  @override
  String cardioRangeFrom(int low) {
    return 'От $low уд/мин';
  }

  @override
  String get cardioTalkFull => 'Можете говорить полными предложениями';

  @override
  String get cardioTalkShort => 'Можете говорить короткими фразами';

  @override
  String get cardioTalkFew => 'Только по несколько слов';

  @override
  String get cardioTalkNone => 'Говорить не получается';

  @override
  String get cardioRangeWordsNote =>
      'Без источника пульса или ваших зон каждый диапазон описан по ощущениям.';

  @override
  String cardioGuidedName(String intent, int minutes) {
    return '$intent · $minutes мин';
  }

  @override
  String get builderStartFrom => 'За основу';

  @override
  String get builderTemplateCustom => 'Своё';

  @override
  String get builderBlocks => 'Блоки';

  @override
  String builderTotal(String time) {
    return 'Всего $time';
  }

  @override
  String get builderAddBlock => 'Добавить блок';

  @override
  String get builderIntervalSet => 'Серия интервалов';

  @override
  String builderIntervalTitle(int rounds, String work, String rest) {
    return '$rounds × $work / $rest';
  }

  @override
  String get builderWork => 'Работа';

  @override
  String get builderRest => 'Отдых';

  @override
  String get builderRounds => 'Раунды';

  @override
  String get builderFewerRounds => 'Меньше раундов';

  @override
  String get builderMoreRounds => 'Больше раундов';

  @override
  String get builderRestAfterLast => 'Отдых после последнего раунда';

  @override
  String get builderByTime => 'Время';

  @override
  String get builderByDistance => 'Расстояние';

  @override
  String get builderTarget => 'Цель';

  @override
  String builderZone(int zone) {
    return 'Зона $zone';
  }

  @override
  String builderZones(int from, int to) {
    return 'Зоны $from–$to';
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
  String get builderDone => 'Готово';

  @override
  String get builderRemoveBlock => 'Убрать блок';

  @override
  String builderBlockRemoved(String block) {
    return 'Блок убран: $block';
  }

  @override
  String get builderReorder => 'Перетащите, чтобы изменить порядок';

  @override
  String get builderEmpty => 'Добавьте блок, чтобы собрать занятие.';

  @override
  String get builderSaveRoutine => 'Сохранить как шаблон';

  @override
  String builderRoutineSaved(String name) {
    return '«$name» сохранено в шаблоны';
  }

  @override
  String get builderEditSession => 'Изменить занятие';

  @override
  String get builderEditTitle => 'Кардиозанятие';

  @override
  String get builderReadinessLow =>
      'Готовность сегодня низкая: выбраны жиросжигание и занятие покороче. Любой другой шаблон тоже подойдёт.';

  @override
  String get cardioTargetLabel => 'Держитесь в';

  @override
  String get cardioTargetIn => 'В диапазоне';

  @override
  String get cardioTargetBelow => 'Ниже диапазона: прибавьте';

  @override
  String get cardioTargetAbove => 'Выше диапазона: сбавьте';

  @override
  String get cardioTargetNoHeart => 'Пульса пока нет';

  @override
  String cardioSegmentLeft(String time) {
    return 'осталось $time';
  }

  @override
  String get cardioStrokeNotSet => 'Не указано';

  @override
  String get cardioStrokeTitle => 'Стиль';

  @override
  String get cardioStatsActivity => 'Активность';

  @override
  String summaryInRange(String intent, int inRange, int total) {
    return '$intent: $inRange из $total мин в диапазоне';
  }

  @override
  String get pgGoalEyebrow => 'Ваша цель';

  @override
  String get pgGoalNone => 'Выберите цель';

  @override
  String get pgGoalNoneHint =>
      '«Прогресс» покажет первым то, что для неё важно.';

  @override
  String get pgGoalHintBuildMuscle =>
      'Сначала мышцы, которые растут, и те, что застряли.';

  @override
  String get pgGoalHintGetStronger =>
      'Сначала главные упражнения и их динамика.';

  @override
  String get pgGoalHintLoseFat => 'Сначала вес тела и сохранённая сила.';

  @override
  String get pgGoalHintGeneralFitness => 'Сначала регулярность и кардио.';

  @override
  String get pgGoalChange => 'Изменить';

  @override
  String get pgGoalPick => 'Выбрать';

  @override
  String get pvOverview => 'Обзор';

  @override
  String get pvHistory => 'История';

  @override
  String get pvFirstTitle => 'Здесь появится ваш прогресс';

  @override
  String get pvFirstBody =>
      'После нескольких тренировок вы увидите, какие мышцы растут, как идут ключевые упражнения и сколько у вас подходов за неделю.';

  @override
  String get pvFirstAction => 'Начать первую тренировку';

  @override
  String get pvNotEnough => 'Пока мало данных';

  @override
  String get pvNotEnoughMuscle =>
      'Мышца появится, когда её упражнения будут сделаны в обоих последних 4-недельных отрезках.';

  @override
  String get pvNotEnoughStrength =>
      'Ключевые упражнения появятся, когда каждое будет сделано несколько раз в обоих последних 4-недельных отрезках.';

  @override
  String get pvNotEnoughWeight =>
      'Взвесьтесь несколько раз за две недели, чтобы увидеть, куда идёт вес.';

  @override
  String get pvNotEnoughTraining =>
      'Потренируйтесь ещё пару недель, чтобы сравнить с предыдущими.';

  @override
  String get pvNothingRecent => 'Нет тренировок уже 4 недели';

  @override
  String get pvNothingRecentBody => 'Начните одну, и цифры продолжатся отсюда.';

  @override
  String get pvMuscleGrowing => 'Вы растёте';

  @override
  String pvMuscleGrowingBody(int up, int assessed) {
    return 'Больше веса или повторов: мышц $up из $assessed.';
  }

  @override
  String get pvMuscleHolding => 'Держитесь ровно';

  @override
  String pvMuscleHoldingBody(int up, int assessed) {
    return 'Прибавили мышц: $up из $assessed; большинство осталось при своих.';
  }

  @override
  String get pvMuscleSlipping => 'Некоторые мышцы просели';

  @override
  String pvMuscleSlippingBody(int down, int assessed) {
    return 'Просели мышцы: $down из $assessed. В разделе «Сила» видно, какие и почему.';
  }

  @override
  String get pvStrengthUp => 'Вы становитесь сильнее';

  @override
  String pvStrengthUpBody(String change) {
    return 'Ключевые упражнения выросли на $change к предыдущим 4 неделям.';
  }

  @override
  String get pvStrengthHolding => 'Сила держится';

  @override
  String pvStrengthHoldingBody(String change) {
    return 'Ключевые упражнения изменились на $change: в пределах обычных колебаний.';
  }

  @override
  String get pvStrengthDown => 'Упражнения просели';

  @override
  String pvStrengthDownBody(String change) {
    return 'Ключевые упражнения изменились на $change к предыдущим 4 неделям.';
  }

  @override
  String get pvLosingKept => 'Вес уходит, сила на месте';

  @override
  String pvLosingKeptBody(String rate) {
    return '$rate в неделю, а ключевые упражнения держатся.';
  }

  @override
  String get pvLosingSlipping => 'Вес уходит, упражнения проседают';

  @override
  String pvLosingSlippingBody(String rate) {
    return '$rate в неделю, но ключевые упражнения просели.';
  }

  @override
  String get pvLosing => 'Вес уходит';

  @override
  String pvLosingBody(String rate) {
    return '$rate в неделю. Ключевые упражнения появятся здесь, когда их наберётся несколько.';
  }

  @override
  String get pvWeightHolding => 'Вес держится';

  @override
  String get pvWeightGoingUp => 'Вес растёт';

  @override
  String pvWeightRateBody(String rate) {
    return '$rate в неделю за последние 4 недели.';
  }

  @override
  String get pvTrainingMore => 'Тренируетесь чаще';

  @override
  String get pvTrainingSteady => 'Тренируетесь стабильно';

  @override
  String get pvTrainingLess => 'Тренируетесь реже';

  @override
  String get pvTrainingBody =>
      'Тренировочные дни за последние 4 недели к 4 предыдущим.';

  @override
  String pvFigWorkouts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'тренировки',
      many: 'тренировок',
      few: 'тренировки',
      one: 'тренировка',
    );
    return '$_temp0';
  }

  @override
  String get pvFigHardSets => 'тяжёлых подходов';

  @override
  String pvFigRecords(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'рекорда',
      many: 'рекордов',
      few: 'рекорда',
      one: 'рекорд',
    );
    return '$_temp0';
  }

  @override
  String get pvFigBodyWeight => 'вес тела';

  @override
  String get pvFigPerWeek => 'в неделю';

  @override
  String get pvWeeklyTitle => 'Тренировочных дней в неделю';

  @override
  String get pvWeeklySub => 'Последние 8 недель';

  @override
  String pvWeeklyStreak(int count) {
    return 'Последние 8 недель · серия $count нед.';
  }

  @override
  String get pvStrength => 'Сила';

  @override
  String pvMusclesUp(int up, int assessed) {
    return 'Прибавили мышц: $up из $assessed';
  }

  @override
  String pvBestGain(String muscle, String change) {
    return 'Лучший рост: $muscle $change';
  }

  @override
  String pvMuscleWentDown(String muscle, String change) {
    return '$muscle: спад $change.';
  }

  @override
  String get pvStrengthWindow => 'Последние 4 недели к 4 предыдущим';

  @override
  String get pvBody => 'Тело';

  @override
  String get pvNoWeighIns => 'Взвешиваний пока нет';

  @override
  String get pvNoWeighInsSub => 'Запишите вес, чтобы увидеть тренд';

  @override
  String get pvLogWeight => 'Записать вес';

  @override
  String pvRateAWeek(String rate) {
    return '$rate в неделю';
  }

  @override
  String get pvRateUnknown => 'Ещё несколько взвешиваний, и будет виден тренд';

  @override
  String get pvCardio => 'Кардио';

  @override
  String pvCardioMinutes(int minutes) {
    return '$minutes мин на этой неделе';
  }

  @override
  String get pvCardioNone => 'На этой неделе без кардио';

  @override
  String get pvCardioSub => 'Минут в неделю, последние 8 недель';

  @override
  String get pvMore => 'Ещё';

  @override
  String get pvRecovery => 'Восстановление';

  @override
  String get pvRecoverySub => 'Насколько отдохнула каждая мышца';

  @override
  String get pvRecords => 'Рекорды';

  @override
  String pvRecordsSub(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count за последние 4 недели',
      many: '$count за последние 4 недели',
      few: '$count за последние 4 недели',
      one: '$count за последние 4 недели',
      zero: 'Ни одного за последние 4 недели',
    );
    return '$_temp0';
  }

  @override
  String get pvRecordsEmpty =>
      'Рекордов пока нет. Они появятся, когда подход побьёт ваш лучший.';

  @override
  String get recSearchHint => 'Поиск упражнений';

  @override
  String get recLifts => 'Упражнения';

  @override
  String get recCardio => 'Кардио';

  @override
  String recNoMatch(String query) {
    return 'По запросу «$query» рекордов нет.';
  }

  @override
  String get pvExercises => 'Упражнения';

  @override
  String get pvExercisesSub => 'Каждое упражнение и его история';

  @override
  String get pvRange4w => '4 недели';

  @override
  String get pvRange3m => '3 месяца';

  @override
  String get pvRange1y => '1 год';

  @override
  String pvRangeWindow(String range) {
    return '$range к предыдущим $range';
  }

  @override
  String pvLiftsSubRange(String window) {
    return 'Расчётный 1ПМ, лучший за $window';
  }

  @override
  String get pgWindow => 'Последние 4 недели к 4 предыдущим';

  @override
  String get pgLastFourWeeks => 'Последние 4 недели';

  @override
  String get pgMuscleTitle => 'Прогресс мышц';

  @override
  String get pgMuscleEmpty =>
      'Делайте одни и те же упражнения несколько недель, и станет видно, какие мышцы растут, а какие застряли.';

  @override
  String get pgMuscleGroupAttention => 'Требуют внимания';

  @override
  String get pgMuscleGroupProgressing => 'Растёт';

  @override
  String get pgMuscleGroupHolding => 'Держится';

  @override
  String get pgMuscleGroupNoData => 'Пока мало данных';

  @override
  String get pgStatusProgressing => 'Растёт';

  @override
  String get pgStatusHolding => 'Держится';

  @override
  String get pgStatusStagnating => 'Застой';

  @override
  String get pgStatusDeclining => 'Спад';

  @override
  String get pgStatusNoData => 'Мало данных';

  @override
  String pgReasonLift(String exercise, String before, String after) {
    return '$exercise: $before → $after';
  }

  @override
  String pgReasonStagnating(String sets) {
    return 'Те же цифры при $sets подх. в неделю';
  }

  @override
  String pgReasonLessWork(String before, String after) {
    return 'Сила держится при меньшем числе подходов ($before → $after в неделю)';
  }

  @override
  String pgReasonMixed(String up, String down) {
    return 'рост: $up, спад: $down';
  }

  @override
  String get pgReasonNotRecently => 'Не тренировали последние 4 недели';

  @override
  String get pgReasonTooFew =>
      'Слишком мало тренировок с тем же упражнением для сравнения';

  @override
  String get pgReasonNoLoads => 'Нет записанных весов для сравнения';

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
      'Лучший подход каждого упражнения, раньше → недавно';

  @override
  String pgMuscleSheetSets(String before, String after) {
    return 'Подходов в неделю: $before → $after';
  }

  @override
  String get pgMuscleSheetNote =>
      'Сравнение по расчётному 1ПМ; повторы в запасе учтены, если записаны в каждом подходе. Разминка, разгрузочные и вводные недели, а также упражнения только из одного периода не учитываются.';

  @override
  String get pgVolumeTitle => 'Подходы в неделю по мышцам';

  @override
  String get pgVolumeSub =>
      'Последние 4 недели · полоса: 10–20 подходов, на которые ориентируются многие';

  @override
  String get pgVolumeEmpty => 'За последние 4 недели подходов нет.';

  @override
  String get pgLiftsTitle => 'Ключевые упражнения';

  @override
  String get pgLiftsSub =>
      'Расчётный 1ПМ, лучший за последние 4 недели к 4 предыдущим';

  @override
  String get pgLiftsEmpty =>
      'Делайте одни и те же упражнения несколько недель, чтобы увидеть их динамику.';

  @override
  String get pgKeptTitle => 'Сила';

  @override
  String pgKeptYes(String change) {
    return 'Ключевые упражнения держатся ($change)';
  }

  @override
  String pgKeptNo(String change) {
    return 'Ключевые упражнения просели ($change)';
  }

  @override
  String get pgKeptEmpty =>
      'Записывайте одни и те же упражнения несколько недель, чтобы увидеть, держится ли сила.';

  @override
  String get pgWeightTitle => 'Тренд веса тела';

  @override
  String pgWeightRate(String amount) {
    return '$amount в неделю';
  }

  @override
  String pgWeightBasis(int count, int days) {
    return 'Взвешиваний: $count за $days дн.';
  }

  @override
  String pgWeightGoalWeeks(String goal, String left, int weeks) {
    return 'Цель $goal · осталось $left · примерно $weeks нед. в таком темпе';
  }

  @override
  String pgWeightGoalAway(String goal, String left) {
    return 'Цель $goal · осталось $left · вы от неё удаляетесь';
  }

  @override
  String get pgWeightGoalNone =>
      'Задайте целевой вес, чтобы видеть, сколько осталось.';

  @override
  String get pgWeightEmpty =>
      'Взвесьтесь минимум 3 раза за 10 дней, чтобы увидеть темп.';

  @override
  String get pgFatTitle => 'Процент жира';

  @override
  String pgFatValue(String percent) {
    return '$percent%';
  }

  @override
  String pgFatChange(String change, String day) {
    return '$change п. п. с $day';
  }

  @override
  String get pgFatOne => 'Пока один замер';

  @override
  String get pgLastThreeMonths => 'Последние 3 месяца';

  @override
  String pgWeightNoneRecent(String weight, String day) {
    return 'За последние 4 недели взвешиваний нет. Последнее: $weight, $day.';
  }

  @override
  String get pgFatOneRecent => 'Одно значение за последние 3 месяца';

  @override
  String pgFatNoneRecent(String day) {
    return 'Последнее: $day; за последние 3 месяца данных нет';
  }

  @override
  String get pgFatEmpty =>
      'Добавьте замер процента жира или получайте его из Apple Health, чтобы следить за ним здесь.';

  @override
  String get cardioLiveHeartRate => 'Пульс';

  @override
  String get cardioLiveBpm => 'УД/МИН';

  @override
  String get cardioLiveTimeInZone => 'Время в зоне';

  @override
  String get cardioLiveAverage => 'Средний пульс';

  @override
  String get cardioLiveElapsed => 'Прошло';

  @override
  String get cardioLiveFinish => 'Закончить';

  @override
  String get cardioLiveOpen => 'Прямой эфир';

  @override
  String get cardioLiveMore => 'Расстояние, темп и отрезки';

  @override
  String get cardioLiveNoHeart => 'Ждём пульс';

  @override
  String cardioLiveSource(String source) {
    return 'Пульс: $source';
  }

  @override
  String get cardioLiveZonesAssumed =>
      'Зоны по расчётному максимальному пульсу. Свои можно задать в настройках.';

  @override
  String get cardioLiveDistance => 'Расстояние';

  @override
  String get cardioLivePace => 'Темп';

  @override
  String get cardioLiveSegment => 'Отрезок';

  @override
  String get cardioLiveTarget => 'Цель';

  @override
  String get cardioLiveNotStarted =>
      'Начните занятие, чтобы видеть его вживую.';

  @override
  String cardioLiveZoneRange(int low, int high) {
    return '$low–$high уд/мин';
  }

  @override
  String get wpTitle => 'Ваша неделя';

  @override
  String get wpOpen => 'Смотреть неделю';

  @override
  String get wpWelcomeTitle => 'Один план на всю неделю';

  @override
  String get wpWelcomeBody =>
      'Силовые, кардио и дни отдыха расставлены так, чтобы тяжёлые занятия не сталкивались и каждая мышца успевала восстановиться.';

  @override
  String get wpWelcomeStrength =>
      'Силовые из программы, шаблонов или умных тренировок';

  @override
  String get wpWelcomeCardio =>
      'Кардио под вашу цель, в основном лёгкая зона 2';

  @override
  String get wpWelcomeRest => 'Отдых там, где он нужен телу';

  @override
  String get wpWelcomeStart => 'Спланировать неделю';

  @override
  String get wpSetupTitle => 'Настройте неделю';

  @override
  String get wpSetupGoal => 'Ради чего вы тренируетесь?';

  @override
  String get wpSetupDays => 'Силовых дней в неделю';

  @override
  String get wpSetupRest => 'Хотя бы один день отдыха';

  @override
  String get wpSetupRestHint =>
      'Выключайте, только если хотите тренироваться каждый день.';

  @override
  String get wpSetupDone => 'Показать неделю';

  @override
  String get wpProposalNote =>
      'Вот план на остаток этой недели. Посмотрите и примите его. Любой день можно изменить позже.';

  @override
  String get wpAccept => 'Принять этот план';

  @override
  String get wpRegenerate => 'Перепланировать остаток';

  @override
  String get wpRegenerated => 'Остаток недели перепланирован';

  @override
  String get wpSettings => 'Настройки планировщика';

  @override
  String get wpRestDay => 'День отдыха';

  @override
  String wpSmartTitle(String focus) {
    return 'Умная тренировка · $focus';
  }

  @override
  String get wpSmartAny => 'Умная тренировка';

  @override
  String wpCardioTitle(String type, String modality) {
    return '$type · $modality';
  }

  @override
  String wpMinutes(int minutes) {
    return '$minutes мин';
  }

  @override
  String wpZone(int zone) {
    return 'зона $zone';
  }

  @override
  String get wpStatusDone => 'Готово';

  @override
  String get wpStatusMissed => 'Пропущено';

  @override
  String get wpTotalsTitle => 'Эта неделя';

  @override
  String get wpTotalsSessions => 'Занятия';

  @override
  String get wpTotalsSets => 'Силовые подходы';

  @override
  String get wpTotalsCardio => 'Кардио';

  @override
  String get wpTotalsZones => 'Время в зонах';

  @override
  String wpSetsDone(int sets) {
    return 'сделано $sets';
  }

  @override
  String wpMinutesOf(int done, int planned) {
    return '$done из $planned мин';
  }

  @override
  String wpZone2Planned(int minutes) {
    return 'запланировано $minutes мин в зоне 2';
  }

  @override
  String wpZonesDone(int z1, int z2, int z3, int z4, int z5) {
    return 'Z1 $z1 · Z2 $z2 · Z3 $z3 · Z4 $z4 · Z5 $z5 мин';
  }

  @override
  String get wpStart => 'Начать';

  @override
  String get wpMove => 'Перенести на другой день';

  @override
  String get wpSwap => 'Поменять с другим днём';

  @override
  String get wpRemove => 'Убрать из плана';

  @override
  String get wpAddStrength => 'Добавить силовую';

  @override
  String get wpAddCardio => 'Добавить лёгкое кардио';

  @override
  String get wpMoveTitle => 'Перенести на';

  @override
  String get wpSwapTitle => 'Поменять с';

  @override
  String get wpRemoved => 'Убрано из плана';

  @override
  String get wpNothing => 'Ничего не запланировано';

  @override
  String wpDidThis(String what) {
    return 'Вы сделали: $what';
  }

  @override
  String get wpDidLifting => 'силовая';

  @override
  String wpDidCardio(int minutes) {
    return '$minutes мин кардио';
  }

  @override
  String get wpTodayTitle => 'План на сегодня';

  @override
  String get wpTodayRest =>
      'Сегодня день отдыха. Восстановление — часть тренировок.';

  @override
  String get wpInviteTitle => 'Спланируйте всю неделю';

  @override
  String get wpInviteBody => 'Силовые, кардио и отдых вместе, под вашу цель.';

  @override
  String get wpEasyWeek => 'Лёгкая неделя вашей программы';

  @override
  String get wpReasonProgramSchedule =>
      'В этот день у вас тренировка по программе.';

  @override
  String get wpReasonProgramNext =>
      'Следующий день программы, с отдыхом после прошлого.';

  @override
  String get wpReasonRoutinePlan =>
      'Этот шаблон стоит в плане недели на этот день.';

  @override
  String get wpReasonSplitRotation =>
      'Следующий день сплита, подальше от тех же мышц.';

  @override
  String get wpReasonEasyWeek => 'Лёгкая неделя программы: не перегружайтесь.';

  @override
  String get wpReasonZone2Base =>
      'Лёгкая зона 2 строит базу, нужную для вашей цели.';

  @override
  String get wpReasonZone2Support =>
      'Коротко и легко: помогает восстановиться и не мешает силовым.';

  @override
  String get wpReasonHardSession =>
      'Ваше тяжёлое занятие, подальше от дней ног.';

  @override
  String get wpReasonLongSession =>
      'Длинное лёгкое занятие недели, в день без силовой.';

  @override
  String get wpReasonRestAfterHard => 'Отдых после тяжёлого дня.';

  @override
  String get wpReasonRestBeforeHard => 'Отдых, чтобы завтра быть свежим.';

  @override
  String get wpReasonRestDay => 'Отдых: восстановление — часть тренировок.';

  @override
  String get wpReasonAdded => 'Это добавили вы.';

  @override
  String get tsTodayEyebrow => 'Сегодня';

  @override
  String get tsDoneTitle => 'На сегодня всё';

  @override
  String get tsInProgressTitle => 'Идёт тренировка';

  @override
  String get tsPartlyTitle => 'Часть на сегодня сделана';

  @override
  String get tsPlannedTitle => 'План на сегодня';

  @override
  String get tsRestTitle => 'Сегодня день отдыха';

  @override
  String get tsRestBody => 'Восстановление — часть тренировок.';

  @override
  String get tsNothingTitle => 'На сегодня ничего нет';

  @override
  String get tsNothingBody => 'Потренируйтесь, если хочется, или отдохните.';

  @override
  String get tsStillPlanned => 'Ещё в плане на сегодня';

  @override
  String tsMinutes(String title, int minutes) {
    return '$title · $minutes мин';
  }

  @override
  String get tsSummary => 'Кратко';

  @override
  String get tsContinue => 'Продолжить';

  @override
  String get tsStart => 'Начать';

  @override
  String tsMissedYesterday(String what) {
    return 'Вчера пропущено: $what';
  }

  @override
  String get tsUpNext => 'Дальше';

  @override
  String tsUpNextWhen(String when) {
    return 'Дальше · $when';
  }

  @override
  String tsTomorrow(String weekday) {
    return 'Завтра · $weekday';
  }

  @override
  String tsInDays(String weekday, int days) {
    return '$weekday · через $days дн.';
  }

  @override
  String get tsInSequence => 'Дальше по программе';

  @override
  String tsRestFirst(String when) {
    return '$when: день отдыха';
  }

  @override
  String get tsNotToday => 'Не на сегодня. Можно начать раньше, если хотите.';

  @override
  String get tsStartEarly => 'Начать раньше';

  @override
  String get tsKindStrength => 'Силовая';

  @override
  String get tsKindCardio => 'Кардио';

  @override
  String get tsKindRest => 'Отдых';

  @override
  String tsSpot(String unit, int week, int day, String name) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'Цикл',
      'other': 'Неделя',
    });
    return '$_temp0 $week · день $day · $name';
  }

  @override
  String tsSpotNoWeek(int day, String name) {
    return 'День $day · $name';
  }

  @override
  String tsSpotNoName(String unit, int week, int day) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'Цикл',
      'other': 'Неделя',
    });
    return '$_temp0 $week · день $day';
  }

  @override
  String tsSpotDayOnly(int day) {
    return 'День $day';
  }

  @override
  String get tsWorkout => 'Тренировка';

  @override
  String get wpReasonYourPlan =>
      'Ваш план. Остальная неделя строится вокруг него.';

  @override
  String get wpStatusSkipped => 'Пропущено';

  @override
  String get paAdd => 'Запланировать занятие';

  @override
  String get paEditTitle => 'Изменить план';

  @override
  String get paWhat => 'Что';

  @override
  String get paWhen => 'Когда';

  @override
  String get paToday => 'Сегодня';

  @override
  String get paTomorrow => 'Завтра';

  @override
  String get paMore => 'Ещё занятия';

  @override
  String get paMoreTitle => 'Ещё занятия';

  @override
  String get paMoreCardio => 'Кардио';

  @override
  String get paMoreOther => 'Другое';

  @override
  String get paWhenTitle => 'Выберите день';

  @override
  String get paChange => 'Изменить';

  @override
  String paDayRelative(String relative, String day) {
    return '$relative · $day';
  }

  @override
  String get paDistance => 'Расстояние (км)';

  @override
  String get paDuration => 'Длительность (мин)';

  @override
  String paByItsBlocks(int minutes) {
    return '$minutes мин, по блокам';
  }

  @override
  String get paRemoveBlocks => 'Убрать блоки';

  @override
  String get paHowHard => 'Насколько тяжело';

  @override
  String get paEasy => 'Легко';

  @override
  String get paModerate => 'Умеренно';

  @override
  String get paHard => 'Тяжело';

  @override
  String get paName => 'Название (необязательно)';

  @override
  String get paSave => 'Сохранить';

  @override
  String get paRemove => 'Убрать';

  @override
  String get paTypeRun => 'Бег';

  @override
  String get paTypeRide => 'Велосипед';

  @override
  String get paTypeSwim => 'Плавание';

  @override
  String get paTypeHike => 'Поход';

  @override
  String get paTypeSport => 'Спорт';

  @override
  String get paTypeStrength => 'Силовая';

  @override
  String get paTypeHardDay => 'Другой тяжёлый день';

  @override
  String get paTypeRest => 'День отдыха';

  @override
  String paKm(String what, String km) {
    return '$what · $km км';
  }

  @override
  String paMin(String what, int minutes) {
    return '$what · $minutes мин';
  }

  @override
  String get paDone => 'Готово';

  @override
  String get paSkip => 'Пропустить';

  @override
  String get paEdit => 'Изменить';

  @override
  String get paNotYet => 'Пока нет';

  @override
  String paLine(String effort, int minutes) {
    return '$effort · $minutes мин';
  }

  @override
  String wpForecast(String legs, String upper) {
    return 'Ноги: $legs · верх тела: $upper';
  }

  @override
  String get wpBandFresh => 'отдохнули';

  @override
  String get wpBandRecovering => 'восстанавливаются';

  @override
  String get wpBandTired => 'устали';

  @override
  String get ppTitle => 'Предложение для вашей программы';

  @override
  String ppSwap(
    String day,
    String title,
    String otherDay,
    String otherTitle,
    String what,
  ) {
    return 'Поменять $day «$title» и $otherDay «$otherTitle»: 48 часов до «$what» останутся свободными.';
  }

  @override
  String ppMove(String day, String title, String otherDay, String what) {
    return 'Перенести $day «$title» на $otherDay: 48 часов до «$what» останутся свободными.';
  }

  @override
  String ppMilderLegs(String day, String title, String what, String when) {
    return 'Облегчить $day «$title»: на один подход меньше в каждом упражнении на ноги и на повтор дальше от отказа. $what: $when.';
  }

  @override
  String ppMilderUpper(String day, String title, String what, String when) {
    return 'Облегчить $day «$title»: на один подход меньше в каждом упражнении на спину и плечи и на повтор дальше от отказа. $what: $when.';
  }

  @override
  String ppTaper(
    String day,
    String title,
    int percent,
    String what,
    String when,
  ) {
    return 'Облегчить $day «$title» перед стартом: на $percent% меньше подходов, веса те же. $what: $when.';
  }

  @override
  String get ppWhenToday => 'сегодня';

  @override
  String get ppWhenTomorrow => 'завтра';

  @override
  String ppWhenOn(String weekday) {
    return '$weekday';
  }

  @override
  String ppWhenIn(int days) {
    return 'через $days дн.';
  }

  @override
  String get ppAccept => 'Принять';

  @override
  String get ppDecline => 'Нет, спасибо';

  @override
  String get ppAccepted =>
      'Предложение применено. Расписание самой программы не изменилось.';

  @override
  String get noticeUndo => 'Отменить';

  @override
  String get noticeDismiss => 'Скрыть';

  @override
  String smTaper(String what, String when) {
    return 'Меньше подходов перед стартом: $what $when';
  }

  @override
  String get paMatters => 'Насколько это важно?';

  @override
  String get paImportanceRoutine => 'Обычная';

  @override
  String get paImportanceKey => 'Важное';

  @override
  String get paImportanceRace => 'Старт';

  @override
  String get paImportanceRoutineHint =>
      'Часть вашей недели: план лишь слегка подстраивается.';

  @override
  String get paImportanceKeyHint =>
      '48 часов до него свободны от тяжёлой работы на те же мышцы.';

  @override
  String get paImportanceRaceHint =>
      'Как важное, и ещё силовые становятся легче за две недели до него.';

  @override
  String paRepeat(String weekday) {
    return 'Каждую неделю: $weekday';
  }

  @override
  String paChangeSeries(String weekday) {
    return 'Изменить во всех неделях: $weekday';
  }

  @override
  String get paRemoveOnce => 'Убрать только это';

  @override
  String get paRemoveSeries => 'Убрать это и все следующие';

  @override
  String get paHowOften => 'Как часто';

  @override
  String get paOnce => 'Только в этот день';

  @override
  String get paThisOne => 'Только это';

  @override
  String get paLifting => 'Тренировка';

  @override
  String get paLiftingFree => 'Свободная тренировка';

  @override
  String get paLiftingSmart => 'Умная тренировка';

  @override
  String get paLiftingTitle => 'Какая тренировка';

  @override
  String get paLiftingRoutines => 'Ваши шаблоны';

  @override
  String get wpPlanDay => 'Спланировать этот день';

  @override
  String wpPlanOn(String day) {
    return 'Спланировать: $day';
  }

  @override
  String wpDayOver(String weekday) {
    return 'Этот день прошёл. Спланируйте следующий ($weekday) — разово или на каждую неделю.';
  }

  @override
  String get wpWeekThis => 'Эта неделя';

  @override
  String get wpWeekNext => 'Следующая неделя';

  @override
  String get wpWeekLast => 'Прошлая неделя';

  @override
  String wpWeekRange(String from, String to) {
    return '$from – $to';
  }

  @override
  String get wpWeekPrevious => 'Предыдущая неделя';

  @override
  String get wpWeekFollowing => 'Неделя после';

  @override
  String get wpBackToThisWeek => 'К этой неделе';

  @override
  String get paWeekly => 'Еженедельно';

  @override
  String paImportanceLine(String importance, String rest) {
    return '$importance · $rest';
  }

  @override
  String get smAheadTitle => 'Впереди';

  @override
  String get smAheadNone => 'На ближайшие три дня ничего не запланировано.';

  @override
  String get smAheadUsed => 'Сегодняшняя тренировка это учитывает.';

  @override
  String smReadinessHold(int score) {
    return 'Готовность $score: те же веса, что в прошлый раз';
  }

  @override
  String smReadinessLighter(int score) {
    return 'Готовность $score: меньше подходов, вес не растёт';
  }

  @override
  String smReadinessLighterCardio(int score) {
    return 'Готовность $score: меньше подходов, вес не растёт, лёгкое кардио';
  }

  @override
  String get smReadinessHoldPlain => 'Те же веса, что в прошлый раз';

  @override
  String get smReadinessLighterPlain => 'Меньше подходов, вес не растёт';

  @override
  String get smReadinessLighterCardioPlain =>
      'Меньше подходов, вес не растёт, лёгкое кардио';

  @override
  String get smReadinessHoldWhy => 'Веса прежние — ваш ответ на сегодня';

  @override
  String get smReadinessLighterWhy => 'Сегодня легче — ваш ответ на сегодня';

  @override
  String smWas(String value) {
    return '(было $value)';
  }

  @override
  String smNamesAnd(String first, String last) {
    return '$first и $last';
  }

  @override
  String smHeldNote(String names) {
    return 'Веса: прогрессия просила больше ($names); сегодня остаются прошлые веса.';
  }

  @override
  String smLighterLegs(String what, String when) {
    return 'Легче на ноги: $what $when';
  }

  @override
  String smLighterUpper(String what, String when) {
    return 'Легче на верх тела: $what $when';
  }

  @override
  String smEasyCardio(String what, String when) {
    return 'Кардио остаётся лёгким: $what $when';
  }

  @override
  String smHarder(String when) {
    return 'Сегодня чуть больше: день отдыха $when';
  }

  @override
  String get smWhenTomorrow => 'завтра';

  @override
  String smWhenOn(String weekday) {
    return '$weekday';
  }

  @override
  String get smPlanAsUsual => 'Планировать как обычно';

  @override
  String get smFollowPlans => 'Учитывать мои планы';

  @override
  String get dtToday => 'Сегодня';

  @override
  String dtNextLifting(String what, String when) {
    return 'Дальше: $what · $when';
  }

  @override
  String get dtTrainAgain => 'Ещё одна тренировка сегодня';

  @override
  String get dtAgainTitle => 'Вторая тренировка за день';

  @override
  String get dtAgainBody =>
      'Мышцы, которые сегодня уже работали, уступят место другим, если вы не выберете их сами.';

  @override
  String dtBackToNext(String when) {
    return 'Лучше запланировать: $when';
  }

  @override
  String dtSessionLine(String name, int minutes) {
    return '$name · $minutes мин';
  }

  @override
  String get dtInProgressBody => 'Закончите её, прежде чем начинать другую.';

  @override
  String dtDoneLine(String what) {
    return 'Сегодня: $what';
  }

  @override
  String dtDoneLineFrom(String what, String store) {
    return 'Сегодня: $what, из $store';
  }

  @override
  String dtNextCardio(String when) {
    return 'Следующее кардио · $when';
  }

  @override
  String get dtEasyOnly =>
      'Только лёгкие варианты: сегодняшнее занятие было тяжёлым или долгим.';

  @override
  String get smWhenToday => 'сегодня';

  @override
  String smNoCardioBlock(String what, String when) {
    return 'Без блока кардио: $what $when';
  }

  @override
  String get cardioWhyEasyAfterToday =>
      'Легко — после тяжёлого или долгого занятия сегодня.';

  @override
  String get cardioWhyEasyForReadiness =>
      'Легко, потому что готовность сегодня низкая.';

  @override
  String get daTodayInline => 'сегодня';

  @override
  String daTomorrowInline(String weekday) {
    return 'завтра · $weekday';
  }

  @override
  String get daWhyNoLifting => 'На сегодня: силовой сегодня ещё не было.';

  @override
  String get daWhyNoCardio => 'На сегодня: кардио сегодня ещё не было.';

  @override
  String get daWhyPlanned => 'На сегодня: это есть в плане.';

  @override
  String get daWhyWeekNeeds =>
      'На сегодня: иначе кардио этой недели не поместится в оставшиеся дни.';

  @override
  String daWhyLifted(String when, String what) {
    return 'На $when: сегодня вы уже сделали: $what.';
  }

  @override
  String daWhyLiftedNoCardio(String when, String what) {
    return 'На $when: сегодня вы сделали: $what, а кардио на сегодня не запланировано.';
  }

  @override
  String daWhyCardioDone(String when, String what) {
    return 'На $when: $what сегодня уже покрывает сегодняшнее кардио.';
  }

  @override
  String daWhyCardioDoneFrom(String when, String what, String store) {
    return 'На $when: $what сегодня из $store уже покрывает сегодняшнее кардио.';
  }

  @override
  String daWhyCardioCounts(String when, String what) {
    return 'На $when: $what сегодня уже идёт в зачёт тренировки.';
  }

  @override
  String daWhyCardioCountsFrom(String when, String what, String store) {
    return 'На $when: $what сегодня из $store уже идёт в зачёт тренировки.';
  }

  @override
  String get daWhyInProgress =>
      'Тренировка уже идёт. Закончите её, прежде чем начинать другую.';

  @override
  String daBasis(String parts) {
    return 'Учтено: $parts.';
  }

  @override
  String daJoin2(String a, String b) {
    return '$a и $b';
  }

  @override
  String daJoin3(String a, String b, String c) {
    return '$a, $b и $c';
  }

  @override
  String get daPartToday => 'что вы сделали сегодня';

  @override
  String daPartTodayHealth(String store) {
    return 'что вы сделали сегодня (включая $store)';
  }

  @override
  String get daPartRecovery => 'ваше восстановление';

  @override
  String get daPartWeekPlan => 'ваш план недели';

  @override
  String get daPartCardioGoal => 'ваша недельная цель по кардио';

  @override
  String get daChangeWeekPlan => 'План недели';

  @override
  String get daChangeProfile => 'Профиль тренировок';

  @override
  String get daChangeCardio => 'Настройки кардио';

  @override
  String get daAddCardio => 'Добавить кардио сегодня';

  @override
  String daSeeWorkout(String when) {
    return 'Смотреть тренировку: $when';
  }

  @override
  String daSeeSession(String when) {
    return 'Смотреть занятие: $when';
  }

  @override
  String get daHideNext => 'Скрыть';

  @override
  String get daCaptionToday => 'На сегодня';

  @override
  String get daCaptionDone => 'Сделано сегодня';

  @override
  String get daCaptionInProgress => 'Идёт';

  @override
  String get anTitle => 'Проверка плана';

  @override
  String get anOpen => 'Вся проверка';

  @override
  String anCountOnTarget(int count) {
    return 'в норме: $count';
  }

  @override
  String anCountWorthALook(int count) {
    return 'стоит взглянуть: $count';
  }

  @override
  String anCountHoldingBack(int count) {
    return 'тормозит вас: $count';
  }

  @override
  String get anAllOnTarget => 'Все проверки в норме.';

  @override
  String anCheckedFor(String goal, String level) {
    return 'Проверено для: $goal · $level';
  }

  @override
  String get anChangeProfile => 'Сменить цель';

  @override
  String get anEmpty => 'Добавьте упражнения, чтобы увидеть оценку плана.';

  @override
  String get anSessionNote =>
      'Это одна тренировка. Недельным проверкам нужна вся неделя: поставьте шаблон в план недели или в программу, и они появятся.';

  @override
  String get anStatusOnTarget => 'В норме';

  @override
  String get anStatusWorthALook => 'Стоит взглянуть';

  @override
  String get anStatusHoldingBack => 'Тормозит вас';

  @override
  String get anGuideline => 'Ориентир';

  @override
  String get anGuidelineNote =>
      'Ориентир, а не оценка: твёрдой нормы исследования тут не дают.';

  @override
  String anInWeeks(String weeks) {
    return 'В неделях $weeks';
  }

  @override
  String anInWeek(String week) {
    return 'В неделе $week';
  }

  @override
  String get anInEveryWeek => 'В каждой неделе';

  @override
  String anSets(num count, String value) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$value подхода',
      many: '$value подходов',
      few: '$value подхода',
      one: '$value подход',
    );
    return '$_temp0';
  }

  @override
  String anDays(num count, String value) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$value дня',
      many: '$value дней',
      few: '$value дня',
      one: '$value день',
    );
    return '$_temp0';
  }

  @override
  String anMinutes(String minutes) {
    return '$minutes мин';
  }

  @override
  String anNotClassified(String names) {
    return 'Пока не распределены по типу движения: $names. Учитываются для мышц, но не для движений и баланса.';
  }

  @override
  String get anCheckKeyLift => 'Базовые упражнения';

  @override
  String get anCheckMuscleVolume => 'Подходы за неделю';

  @override
  String get anCheckMuscleFrequency => 'Дней тренировок на мышцу';

  @override
  String get anCheckMovementPatterns => 'Типы движений';

  @override
  String get anCheckPushPull => 'Жим и тяга';

  @override
  String get anCheckQuadHinge => 'Ноги: колени и таз';

  @override
  String get anCheckRepRange => 'Диапазоны повторов';

  @override
  String get anCheckBackToBack => 'Дни подряд';

  @override
  String get anCheckSessionMuscle => 'Подходы на мышцу за тренировку';

  @override
  String get anCheckSessionWorkload => 'Объём тренировки';

  @override
  String get anCheckSessionTime => 'Время тренировки';

  @override
  String get anCheckProgression => 'Прогрессия';

  @override
  String get anCheckDeload => 'Лёгкие недели';

  @override
  String get anCheckEffort => 'Цели по усилию';

  @override
  String get anSectionFindings => 'На что взглянуть';

  @override
  String get anSectionOnTarget => 'В норме';

  @override
  String get anSectionWeeks => 'Недели';

  @override
  String get anWeeksHint =>
      'Подходов в каждой неделе. Нажмите на неделю, чтобы проверить её.';

  @override
  String anWeekShort(String week) {
    return 'Н$week';
  }

  @override
  String get anWeekLighter => 'Легче';

  @override
  String anShowingWeek(String week) {
    return 'Неделя $week';
  }

  @override
  String get anSectionVolume => 'Подходы в неделю по мышцам';

  @override
  String get anVolumeHint =>
      'Полоса: диапазон для вашей цели. Нажмите на мышцу, чтобы увидеть, что её нагружает.';

  @override
  String get anSectionGrid => 'Мышцы по дням';

  @override
  String get anGridHint =>
      'Подходы на каждую мышцу в каждый день. В рамке: тяжело два дня подряд.';

  @override
  String get anSectionFigure => 'Подходы на теле';

  @override
  String get anSectionBalance => 'Баланс';

  @override
  String get anBalancePush => 'Жим';

  @override
  String get anBalancePull => 'Тяга';

  @override
  String get anBalanceKnee => 'Колени';

  @override
  String get anBalanceHip => 'Бёдра';

  @override
  String anBalanceRange(String min, String max, String first, String second) {
    return 'Ориентир: $second в $min–$max раза больше, чем $first';
  }

  @override
  String get anSectionPatterns => 'Типы движений';

  @override
  String get anPatternMissing => 'Нет';

  @override
  String get anSectionReps => 'Диапазоны повторов';

  @override
  String get anRepsHeavy => 'Тяжело 1–5';

  @override
  String get anRepsModerate => 'Средне 6–12';

  @override
  String get anRepsLight => 'Легко 13+';

  @override
  String get anSectionTime => 'Время тренировки';

  @override
  String anTimeBudget(String minutes) {
    return 'Ваши тренировки: $minutes мин';
  }

  @override
  String get anTimeNoBudget =>
      'Сохраните профиль тренировок, чтобы сверять их с вашим временем.';

  @override
  String anDrillTarget(String min, String max) {
    return 'Диапазон для вашей цели: $min–$max подходов в неделю';
  }

  @override
  String anDrillEmpty(String muscle) {
    return 'В этом плане ничего не нагружает: $muscle.';
  }

  @override
  String get anDrillHelper =>
      'Вспомогательным мышцам засчитывается часть подхода.';

  @override
  String anDrillPerWeek(String sets) {
    return '$sets в неделю';
  }

  @override
  String get anPatternSquat => 'Присед';

  @override
  String get anPatternHinge => 'Наклон в тазу';

  @override
  String get anPatternHorizontalPush => 'Горизонтальный жим';

  @override
  String get anPatternVerticalPush => 'Жим над головой';

  @override
  String get anPatternHorizontalPull => 'Горизонтальная тяга';

  @override
  String get anPatternVerticalPull => 'Вертикальная тяга';

  @override
  String get anLiftSquat => 'Присед';

  @override
  String get anLiftBench => 'Жим лёжа';

  @override
  String get anLiftDeadlift => 'Становая тяга';

  @override
  String get anLiftOverhead => 'Жим стоя';

  @override
  String anVolumeTitle(String muscle, String sets) {
    return '$muscle: $sets в неделю';
  }

  @override
  String anVolumeLow(String min, String max) {
    return 'Ниже $min–$max подходов в неделю, подходящих для вашей цели. Примерно до этого уровня рост увеличивается вместе с числом подходов.';
  }

  @override
  String get anVolumeMissing => 'В плане ничто не нагружает её напрямую.';

  @override
  String anVolumeHigh(String min, String max) {
    return 'Выше $min–$max подходов в неделю, подходящих для вашей цели. Больше редко даёт рост, но мешает восстановлению.';
  }

  @override
  String anFrequencyTitle(String muscle, String days) {
    return '$muscle: $days в неделю';
  }

  @override
  String anFrequencyBody(String days) {
    return 'Если распределить те же подходы минимум на $days в неделю, толку будет больше.';
  }

  @override
  String anSessionMuscleTitle(String muscle, String sets, String day) {
    return '$muscle: $sets, $day';
  }

  @override
  String anSessionMuscleBody(String sets) {
    return 'После примерно $sets на одну мышцу за тренировку новые подходы дают мало.';
  }

  @override
  String anBackToBackTitle(String muscle, String day, String nextDay) {
    return '$muscle: $day и $nextDay';
  }

  @override
  String anBackToBackSameTitle(String muscle, String day) {
    return '$muscle: $day, два дня подряд';
  }

  @override
  String anBackToBackBody(String sets, String nextSets) {
    return '$sets и $nextSets в дни подряд почти не оставляют времени на восстановление.';
  }

  @override
  String anPatternTitle(String pattern) {
    return 'Нет движения: $pattern';
  }

  @override
  String get anPatternBody =>
      'План, в котором есть все базовые движения, развивает тело равномерно.';

  @override
  String anPushPullTitle(String push, String pull) {
    return 'Жим $push · тяга $pull в неделю';
  }

  @override
  String get anPushPullBody =>
      'Частый ориентир: тяг примерно столько же, сколько жимов.';

  @override
  String anQuadHingeTitle(String quad, String hinge) {
    return 'Колени $quad · таз $hinge в неделю';
  }

  @override
  String get anQuadHingeBody =>
      'Частый ориентир: работа тазом (наклоны, сгибания ног) близка к работе коленями (приседания, выпады, разгибания ног).';

  @override
  String anRepsHeavyTitle(String share) {
    return '$share% подходов — на 1–5 повторов';
  }

  @override
  String get anRepsHeavyBody =>
      'Для вашей цели большинство подходов лучше делать на 6 повторов и больше. Очень тяжёлые подходы требуют больше восстановления при том же росте.';

  @override
  String get anRepsNoHeavyTitle => 'Нет тяжёлых подходов в базовых упражнениях';

  @override
  String anRepsFewHeavyTitle(String share) {
    return '$share% тяжёлых подходов в базовых упражнениях';
  }

  @override
  String get anRepsStrengthBody =>
      'Сила растёт лучше всего от тяжёлых подходов на 1–5 повторов в тех упражнениях, где вы хотите стать сильнее.';

  @override
  String anKeyLiftMissingTitle(String lift) {
    return 'Нет упражнения: $lift';
  }

  @override
  String get anKeyLiftMissingBody =>
      'Чтобы стать сильнее в упражнении, его нужно делать.';

  @override
  String anKeyLiftTitle(String lift, String sets, String days) {
    return '$lift: $sets, $days в неделю';
  }

  @override
  String anKeyLiftBody(String sets, String days) {
    return 'Сила растёт примерно от $sets этого упражнения в неделю, распределённых на $days или больше.';
  }

  @override
  String anWorkloadTitle(String day, String sets) {
    return '$day: $sets';
  }

  @override
  String anWorkloadBody(String sets) {
    return 'После примерно $sets за тренировку внимание и усилие к концу падают.';
  }

  @override
  String anTimeTitle(String day, String minutes) {
    return '$day: около $minutes';
  }

  @override
  String anTimeBody(String minutes) {
    return 'Дольше, чем $minutes, которые у вас есть на тренировку.';
  }

  @override
  String get anProgressionTitle => 'Все недели одинаковые';

  @override
  String get anProgressionBody =>
      'От недели к неделе ничего не меняется, правило прогрессии не задано, поэтому план не говорит, когда добавлять вес или повторы.';

  @override
  String anDeloadMissingTitle(String weeks) {
    return 'Недель без разгрузки: $weeks';
  }

  @override
  String get anDeloadMissingBody =>
      'Неделя полегче время от времени снимает усталость, и тяжёлые недели продолжают работать.';

  @override
  String anDeloadHeavyTitle(String week) {
    return 'Неделя $week почти не легче';
  }

  @override
  String anDeloadHeavyBody(String share) {
    return 'В ней остаётся $share% обычных подходов с тем же усилием.';
  }

  @override
  String get anEffortTitle => 'Нет целей по усилию';

  @override
  String get anEffortBody =>
      'Ни в одном подходе не указано, насколько выкладываться, поэтому недели не подскажут, когда давить, а когда сбавить.';

  @override
  String get anOnTargetBody => 'Здесь ничего менять не нужно.';

  @override
  String anFixAddSets(String sets, String muscle) {
    return '$muscle: добавьте около $sets в неделю.';
  }

  @override
  String anFixRemoveSets(String sets, String muscle) {
    return '$muscle: уберите около $sets в неделю.';
  }

  @override
  String anFixSpread(String muscle, String days) {
    return '$muscle: тренируйте $days в неделю, перенеся часть подходов на другой день.';
  }

  @override
  String anFixMoveSets(String sets, String muscle, String day) {
    return '$muscle: перенесите около $sets на другой день, сейчас это $day.';
  }

  @override
  String anFixSpaceDays(String day, String nextDay, String muscle) {
    return 'Поставьте день отдыха между «$day» и «$nextDay» или уберите из одного из них работу на мышцу: $muscle.';
  }

  @override
  String anFixSpaceSameDay(String day, String muscle) {
    return 'Поставьте день отдыха между одним днём «$day» и следующим или уберите из одного из них работу на мышцу: $muscle.';
  }

  @override
  String get anFixPatternSquat => 'Добавьте присед, жим ногами или выпады.';

  @override
  String get anFixPatternHinge =>
      'Добавьте румынскую тягу, ягодичный мост со штангой или гиперэкстензию.';

  @override
  String get anFixPatternHorizontalPush =>
      'Добавьте жим лёжа, отжимания или жим от груди в тренажёре.';

  @override
  String get anFixPatternVerticalPush => 'Добавьте жим над головой.';

  @override
  String get anFixPatternHorizontalPull => 'Добавьте тягу к поясу.';

  @override
  String get anFixPatternVerticalPull =>
      'Добавьте подтягивания или тягу верхнего блока.';

  @override
  String anFixMorePull(String sets) {
    return 'Добавьте около $sets тяг к поясу или верхнего блока в неделю.';
  }

  @override
  String anFixMorePush(String sets) {
    return 'Добавьте около $sets жимов или отжиманий в неделю.';
  }

  @override
  String anFixMoreKnee(String sets) {
    return 'Добавьте около $sets приседаний, выпадов или разгибаний ног в неделю.';
  }

  @override
  String anFixMoreHip(String sets) {
    return 'Добавьте около $sets наклонов или сгибаний ног в неделю.';
  }

  @override
  String get anFixModerateReps => 'Переведите часть подходов на 6–12 повторов.';

  @override
  String get anFixHeavyReps =>
      'Сделайте часть подходов в базовых упражнениях тяжёлыми: 1–5 повторов.';

  @override
  String get anFixLightReps => 'Добавьте подходы полегче, на 13–20 повторов.';

  @override
  String anFixTrimSets(String sets, String day) {
    return '$day: сократите примерно на $sets или разделите на два дня.';
  }

  @override
  String anFixTrimMinutes(String minutes, String day) {
    return '$day: сократите примерно на $minutes – меньше подходов или короче отдых.';
  }

  @override
  String get anFixLiftSquat => 'Добавьте присед или близкий вариант.';

  @override
  String get anFixLiftBench => 'Добавьте жим лёжа или близкий вариант.';

  @override
  String get anFixLiftDeadlift => 'Добавьте становую тягу или близкий вариант.';

  @override
  String get anFixLiftOverhead =>
      'Добавьте жим над головой или близкий вариант.';

  @override
  String anFixLiftSets(String sets, String exercise) {
    return '$exercise: доведите примерно до $sets в неделю.';
  }

  @override
  String anFixLiftDays(String exercise, String days) {
    return '$exercise: делайте $days в неделю.';
  }

  @override
  String get anFixProgression =>
      'Задайте правило прогрессии или сделайте поздние недели чуть тяжелее.';

  @override
  String anFixDeload(String weeks) {
    return 'Планируйте лёгкую неделю примерно раз в $weeks нед.';
  }

  @override
  String anFixLightenDeload(String week) {
    return 'В неделе $week сократите подходы примерно на треть или останавливайтесь дальше от отказа.';
  }

  @override
  String get anFixEffort =>
      'Задайте повторы в запасе в главных рабочих подходах.';

  @override
  String get anSectionSessionVolume => 'Подходы на мышцу';

  @override
  String get anSessionVolumeHint =>
      'Подходы на каждую мышцу в этой тренировке. Полоса: до уровня, после которого новые подходы за раз дают мало.';

  @override
  String get anWeeksLegend => 'Бледные столбцы — лёгкие недели.';

  @override
  String anDrillTitle(String muscle, String sets) {
    return '$muscle: $sets в неделю';
  }

  @override
  String get choiceStepperHint => 'Смахните вверх или вниз, чтобы изменить';

  @override
  String get choiceFilter => 'Фильтр';

  @override
  String choiceFilterLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Фильтр, включено: $count',
      many: 'Фильтр, включено: $count',
      few: 'Фильтр, включено: $count',
      one: 'Фильтр, включено: $count',
      zero: 'Фильтр',
    );
    return '$_temp0';
  }

  @override
  String get choiceShowing => 'Показано';

  @override
  String get choiceReset => 'Сбросить';

  @override
  String get choicePrevious => 'Предыдущий';

  @override
  String get choiceNext => 'Дальше';

  @override
  String get choiceRangeLightest => 'Самый лёгкий';

  @override
  String get choiceRangeHeaviest => 'Самый тяжёлый';

  @override
  String get choiceRangeStep => 'С шагом';

  @override
  String get choiceRangeAlsoHas => 'Есть ещё';

  @override
  String get choiceRangeAdd => 'Добавить вес';

  @override
  String choiceRangeRemove(String weight) {
    return 'Убрать $weight';
  }

  @override
  String get gymWeightsRange => 'Диапазон';

  @override
  String get gymWeightsPickEach => 'Каждый отдельно';

  @override
  String gymDumbbellPairs(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count пары',
      many: '$count пар',
      few: '$count пары',
      one: '$count пара',
    );
    return '$_temp0';
  }

  @override
  String gymKettlebellCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count гири',
      many: '$count гирь',
      few: '$count гири',
      one: '$count гиря',
    );
    return '$_temp0';
  }

  @override
  String get gymKettlebellHowMany => 'Сколько каждой';

  @override
  String gymWeightTimes(int count) {
    return '×$count';
  }

  @override
  String gymWeightCountOf(String weight) {
    return 'Сколько по $weight';
  }

  @override
  String get puAvailable => 'Есть обновление';

  @override
  String puVersions(String from, String to) {
    return 'Версия $from → $to';
  }

  @override
  String puVersionTo(String to) {
    return 'Версия $to';
  }

  @override
  String puTitle(String program) {
    return 'Обновить «$program»';
  }

  @override
  String get puStays =>
      'Записанные тренировки, ваши заметки и ваши видео останутся. Заменённые вами упражнения останутся и получат новые подходы.';

  @override
  String get puStaysEdited =>
      'Ваши изменения плана останутся. Записанные тренировки, заметки и ваши видео — тоже. Заменённые вами упражнения останутся и получат новые подходы.';

  @override
  String get puLosesEdits =>
      'Вашу копию и новую версию нельзя объединить. Обновление заменит ваши изменения плана. Останутся записанные тренировки, заметки, ваши видео и замены упражнений, которые ещё есть в плане.';

  @override
  String get puOwn => 'Нет в новой версии';

  @override
  String get puOwnHint => 'Отмеченные упражнения останутся в плане.';

  @override
  String get puChanges => 'Что меняется';

  @override
  String get puChangesHint =>
      'Снимите отметку, чтобы оставить упражнение как есть.';

  @override
  String get puNoChanges => 'Упражнения, подходы и заметки не отличаются.';

  @override
  String get puUpdate => 'Обновить программу';

  @override
  String get puReplace => 'Заменить мою версию';

  @override
  String get puReplaceTitle => 'Заменить вашу версию?';

  @override
  String puReplaceBody(String program) {
    return 'Ваши изменения в «$program» пропадут. Отменить это нельзя.';
  }

  @override
  String get puKeep => 'Оставить мою версию';

  @override
  String puUpdated(String program) {
    return '«$program» обновлена';
  }

  @override
  String get puNotUpdated =>
      'План тем временем изменился. Ничего не обновлено.';

  @override
  String get puEveryWeek => 'Каждая неделя';

  @override
  String puWeeks(int count, String weeks) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Недели $weeks',
      many: 'Недели $weeks',
      few: 'Недели $weeks',
      one: 'Неделя $weeks',
    );
    return '$_temp0';
  }

  @override
  String puFromTo(String what, String from, String to) {
    return '$what $from → $to';
  }

  @override
  String get puWeekCount => 'Недели';

  @override
  String get puPercent => '% от 1ПМ';

  @override
  String get puReps => 'Повторы';

  @override
  String get puWarmups => 'Разминка';

  @override
  String get puRest => 'Отдых';

  @override
  String get puAdded => 'Добавлено';

  @override
  String get puRemoved => 'Убрано';

  @override
  String puReplacedBy(String exercise) {
    return 'Заменено на «$exercise»';
  }

  @override
  String get puRestChanged => 'Меняется отдых';

  @override
  String get puWarmupsChanged => 'Меняются разминочные подходы';

  @override
  String get puTechniqueChanged => 'Меняется техника последнего подхода';

  @override
  String get puSubstitutesChanged => 'Меняются замены';

  @override
  String get puOtherChanged => 'Меняется порядок, суперсет или способ записи';

  @override
  String puNotes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Переписаны заметки к $count упражнения.',
      many: 'Переписаны заметки к $count упражнениям.',
      few: 'Переписаны заметки к $count упражнениям.',
      one: 'Переписана заметка к $count упражнению.',
    );
    return '$_temp0';
  }

  @override
  String puVideos(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Меняются видео у $count упражнения.',
      many: 'Меняются видео у $count упражнений.',
      few: 'Меняются видео у $count упражнений.',
      one: 'Меняется видео у $count упражнения.',
    );
    return '$_temp0';
  }

  @override
  String puRenamed(String from, String to) {
    return '«$from» теперь называется «$to».';
  }

  @override
  String bpWeekPager(String unit, int week, int total) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'Цикл',
      'other': 'Неделя',
    });
    return '$_temp0 $week из $total';
  }

  @override
  String get chartRange1M => '1 М';

  @override
  String get chartRange3M => '3 М';

  @override
  String get chartRange6M => '6 М';

  @override
  String get chartRange1Y => '1 Г';

  @override
  String get chartRangeAll => 'Все';

  @override
  String get bodyChartRangeTooFew =>
      'В этом периоде меньше двух взвешиваний. Выберите период побольше.';

  @override
  String get libFilterShow => 'Показать';

  @override
  String libFilterOnlyGym(String gym) {
    return 'Только то, что есть в «$gym»';
  }

  @override
  String libFilterGymHides(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Скрывает $count упражнения',
      many: 'Скрывает $count упражнений',
      few: 'Скрывает $count упражнения',
      one: 'Скрывает $count упражнение',
      zero: 'Здесь ничего не скрывает',
    );
    return '$_temp0';
  }

  @override
  String thProgramSpot(String unit, String program, int week, int day) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'цикл',
      'other': 'неделя',
    });
    return '$program · $_temp0 $week · день $day';
  }

  @override
  String thProgramDay(String program, int day) {
    return '$program · день $day';
  }

  @override
  String thWeekDay(String unit, int week, int day) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'Цикл',
      'other': 'Неделя',
    });
    return '$_temp0 $week · день $day';
  }

  @override
  String get thPlannedEyebrow => 'План на сегодня';

  @override
  String thAboutMinutes(int minutes) {
    return 'около $minutes мин';
  }

  @override
  String thMoreExercises(int count) {
    return 'и ещё $count';
  }

  @override
  String thAlsoToday(String what) {
    return 'Ещё сегодня: $what';
  }

  @override
  String get thDoSomethingElse => 'Сделать что-то другое';

  @override
  String get thTrainAnyway => 'Всё равно тренироваться';

  @override
  String get thStart => 'Начать';

  @override
  String thInsteadOf(String name) {
    return 'Вместо «$name»';
  }

  @override
  String get thInsteadOfRest => 'Тренировка в день отдыха';

  @override
  String thStaysPlanned(String name) {
    return '«$name» останется в плане, если не пропустить.';
  }

  @override
  String get thOptSmart => 'Умная тренировка';

  @override
  String get thOptSmartBody => 'На сегодня, из того, что отдохнуло';

  @override
  String get thOptRoutine => 'Шаблон';

  @override
  String get thOptRoutineNone => 'Создайте свой или возьмите готовый';

  @override
  String get thOptOtherDay => 'Другой день этой недели';

  @override
  String get thOptCardio => 'Кардио';

  @override
  String get thOptCardioBody => 'Бег, велосипед, гребля и другое';

  @override
  String get thOptEmpty => 'Пустая тренировка';

  @override
  String get thOptEmptyBody => 'Добавляйте упражнения по ходу';

  @override
  String get thOptSkip => 'Пропустить этот день';

  @override
  String thAndMore(String names, int count) {
    return '$names и ещё $count';
  }

  @override
  String get thInProgress => 'Идёт';

  @override
  String thExercisesOf(int done, int total) {
    return 'Упражнения: $done из $total';
  }

  @override
  String thSetsOf(int done, int total) {
    return 'Подходы: $done из $total';
  }

  @override
  String get thNext => 'Дальше';

  @override
  String thElapsed(int minutes) {
    return '$minutes мин';
  }

  @override
  String get thEndWorkout => 'Закончить тренировку';

  @override
  String get thEndTitle => 'Закончить эту тренировку?';

  @override
  String get thEndBody => 'Записанное сохранится. Его можно изменить в итогах.';

  @override
  String get thEndConfirm => 'Закончить тренировку';

  @override
  String get dsDoneToday => 'Сделано сегодня';

  @override
  String dsTotal(String facts) {
    return 'Всего: $facts';
  }

  @override
  String dsSessions(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count занятия',
      many: '$count занятий',
      few: '$count занятия',
      one: '$count занятие',
    );
    return '$_temp0';
  }

  @override
  String dsRecords(int count, String names) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count рекорда',
      many: '$count рекордов',
      few: '$count рекорда',
      one: '$count рекорд',
    );
    return '$_temp0: $names';
  }

  @override
  String thUpNext(String when) {
    return 'Дальше · $when';
  }

  @override
  String get thRestEyebrow => 'День отдыха';

  @override
  String get thRestTitle => 'Восстановитесь и вернитесь сильнее';

  @override
  String get thRestBody =>
      'Восстановление — часть тренировок. Сон и прогулка полезнее лишнего занятия.';

  @override
  String get thPartLegs => 'Ноги';

  @override
  String get thPartPush => 'Грудь, плечи, трицепс';

  @override
  String get thPartPull => 'Спина и бицепс';

  @override
  String get thReadyFresh => 'отдохнули';

  @override
  String get thReadyAlmost => 'почти отдохнули';

  @override
  String get thReadyToday => 'отдохнут сегодня позже';

  @override
  String get thReadyTomorrow => 'отдохнут завтра';

  @override
  String thReadyOn(String weekday) {
    return 'отдохнут: $weekday';
  }

  @override
  String get thNothingEyebrow => 'На сегодня ничего нет';

  @override
  String get thNothingTitle => 'Тренируйтесь, если хочется';

  @override
  String get thStartSmart => 'Начать умную тренировку';

  @override
  String thSmartAbout(String title, int minutes) {
    return '$title · около $minutes мин';
  }

  @override
  String get thRoutinesTitle => 'Или один из ваших шаблонов';

  @override
  String thAllRoutines(int count) {
    return 'Все ($count)';
  }

  @override
  String get thStartEmpty => 'Начать пустую тренировку';

  @override
  String get thWelcome => 'Добро пожаловать';

  @override
  String get thFirstTitle => 'Проведём первую тренировку';

  @override
  String get thFirstBody =>
      'Выберите готовую программу, и «Сегодня» покажет, что тренировать каждый день.';

  @override
  String get thPickProgram => 'Выбрать программу';

  @override
  String thCycleWorkouts(int done, int planned) {
    String _temp0 = intl.Intl.pluralLogic(
      planned,
      locale: localeName,
      other: 'Тренировок в этом цикле: $done из $planned',
      many: 'Тренировок в этом цикле: $done из $planned',
      few: 'Тренировок в этом цикле: $done из $planned',
      one: 'Тренировок в этом цикле: $done из $planned',
    );
    return '$_temp0';
  }

  @override
  String thLiftingDays(int done, int planned) {
    return 'Силовых дней: $done из $planned';
  }

  @override
  String thLiftingDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count силового дня',
      many: '$count силовых дней',
      few: '$count силовых дня',
      one: '$count силовой день',
    );
    return '$_temp0';
  }

  @override
  String thCardioOf(int done, int target) {
    return '$done из $target мин кардио';
  }

  @override
  String thCardioMinutes(int minutes) {
    return '$minutes мин кардио';
  }

  @override
  String get thLegsRecovering => 'Ноги восстанавливаются';

  @override
  String get thLegsFresh => 'Ноги отдохнули';

  @override
  String get thUpperRecovering => 'Верх тела восстанавливается';

  @override
  String get thUpperFresh => 'Верх тела отдохнул';

  @override
  String thStripDay(String day, String state) {
    return '$day: $state';
  }

  @override
  String get thStripTrained => 'тренировка была';

  @override
  String get thStripLifting => 'силовая в плане';

  @override
  String get thStripCardio => 'кардио в плане';

  @override
  String get thStripFree => 'ничего в плане';

  @override
  String get cardioYourWeek => 'Ваша неделя';

  @override
  String get cardioWeeklyTarget => 'Цель на неделю';

  @override
  String get cardioTargetNone => 'Нет';

  @override
  String get cardioNoCardioPlanned => 'Кардио для вас не планируется';

  @override
  String get cardioAfterLifting => 'После силовой';

  @override
  String get cardioAfterLiftingHint =>
      'Короткий лёгкий блок в конце силового дня';

  @override
  String get cardioStandalone => 'Отдельные занятия';

  @override
  String get cardioStandaloneHint => 'В дни без силовой';

  @override
  String get cardioShapeLength => 'Длительность';

  @override
  String get cardioShapeActivity => 'Активность';

  @override
  String cardioSettingsRowSubtitle(int minutes, String shapes) {
    return '$minutes мин в неделю · $shapes';
  }

  @override
  String get cardioShapesBoth => 'после силовой + отдельно';

  @override
  String get cardioShapesAfter => 'после силовой';

  @override
  String get cardioShapesStandalone => 'отдельно';

  @override
  String get cardioSettingsRowNone => 'Кардио не планируется';

  @override
  String get wpReasonAfterLifting =>
      'Лёгкая заминка после силовой: вы уже разогреты, поэтому без разминки.';

  @override
  String get cardioWhyAfterLifting =>
      'Короткий лёгкий блок после сегодняшней силовой: без разминки, сразу в зону 2.';

  @override
  String wpPlusCardio(int minutes) {
    return '+ $minutes мин кардио';
  }

  @override
  String get daWhyAfterLifting => 'Остался лёгкий блок после силовой.';

  @override
  String get gymWeightBands => 'Резиновые ленты';

  @override
  String get gymBandsUnlisted => 'Не указаны · любой цвет';

  @override
  String gymBandsSummary(int count, String from, String to) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ленты',
      many: '$count лент',
      few: '$count ленты',
      one: '$count лента',
    );
    return '$_temp0 · $from – $to';
  }

  @override
  String get gymBandsHint =>
      'Сначала самая лёгкая. Перетащите, чтобы изменить порядок: это лестница от лёгкой к тяжёлой.';

  @override
  String get gymBandsEmpty =>
      'Ленты не указаны. Пока вы их не добавите, подходы выбирают из простых цветов.';

  @override
  String get gymBandsStartPower => 'Силовые петли';

  @override
  String get gymBandsStartMini => 'Мини-ленты';

  @override
  String get gymBandsStartFrom => 'Начать с типового набора';

  @override
  String get gymBandAdd => 'Добавить ленту';

  @override
  String get gymBandsSort => 'Сортировать по сопротивлению';

  @override
  String get gymBandsClear => 'Очистить список';

  @override
  String gymBandEdit(String band) {
    return 'Изменить: $band';
  }

  @override
  String get gymBandColour => 'Цвет';

  @override
  String get gymBandName => 'Название';

  @override
  String get gymBandNameHint => 'Необязательно, напр. Лёгкая или 41 мм';

  @override
  String gymBandResistance(String unit) {
    return 'Сопротивление ($unit)';
  }

  @override
  String get gymBandResistanceHint =>
      'Необязательно. У лент обычно указан диапазон; хватит и одного значения.';

  @override
  String get gymBandFrom => 'От';

  @override
  String get gymBandTo => 'До';

  @override
  String get gymBandCount => 'Сколько';

  @override
  String get gymBandRemove => 'Убрать ленту';

  @override
  String gymBandRange(String from, String to) {
    return '$from–$to';
  }

  @override
  String get choiceGymBands => 'Ленты этого зала';

  @override
  String get choiceGymBandsAssist => 'Ленты зала, с помощью';

  @override
  String get choiceGymBandsResist => 'Ленты зала как нагрузка';

  @override
  String get choiceGymBandsHelp =>
      'В каждом подходе выбирается одна из лент вашего зала, от лёгкой к тяжёлой. Если ленты не указаны, предлагаются простые цвета.';

  @override
  String get bandRoleTitle => 'Лента';

  @override
  String get bandRoleAssists => 'Помогает';

  @override
  String get bandRoleResists => 'Нагружает';

  @override
  String get bandRoleAssistsHelp =>
      'Чем легче лента, тем труднее; без ленты труднее всего.';

  @override
  String get bandRoleResistsHelp =>
      'Чем туже лента, тем труднее. Одна лента на подход.';

  @override
  String get bandTarget => 'Целевая лента';

  @override
  String get bandTargetNone => 'Нет';

  @override
  String bandTargetSummary(String band) {
    return 'лента: $band';
  }

  @override
  String get choiceUseOwnList => 'Взять свой список';

  @override
  String bandEstimatedLoad(String weight) {
    return '≈ $weight, оценка';
  }

  @override
  String get cardioPhaseHaptics => 'Вибрация при смене фазы';

  @override
  String get cardioPhaseHapticsHint =>
      'Сильный сигнал на телефоне и Apple Watch, когда кардио переходит к следующей фазе.';

  @override
  String get cardioPhaseCues => 'Показ и звук смены фаз';

  @override
  String get cardioPhaseCuesHint =>
      'Отсчёт 3 секунды и баннер на весь экран, со звуком таймера отдыха.';

  @override
  String cardioPhaseOf(int phase, int phases) {
    return 'Фаза $phase из $phases';
  }

  @override
  String cardioRoundOf(int round, int rounds) {
    return 'Раунд $round из $rounds';
  }

  @override
  String get cardioPhaseLeft => 'осталось';

  @override
  String cardioPhaseThen(String phase) {
    return 'Затем $phase';
  }

  @override
  String get cardioPhaseLast => 'Последняя фаза';

  @override
  String get cardioPhaseByHand => 'Нажмите «Дальше», когда закончите';

  @override
  String get cardioPhaseRestart => 'Фазу заново';

  @override
  String get cardioPhaseRestarted => 'Фаза начата заново';

  @override
  String get cardioPhaseTimeline => 'Занятие';

  @override
  String cardioPhaseToGo(String time) {
    return 'осталось $time';
  }

  @override
  String get cardioPhaseNow => 'Сейчас';

  @override
  String cardioPhaseStartsIn(String phase) {
    return '$phase через';
  }

  @override
  String cardioPhaseStarted(String phase) {
    return 'Сейчас: $phase';
  }

  @override
  String get cardioLiveFullScreen => 'На весь экран';

  @override
  String get cardioLiveFullScreenHint =>
      'Время, расстояние и пульс сохранятся в следующий подход, когда вы закончите.';

  @override
  String get devicesHeartFrom => 'Пульс с';

  @override
  String devicesHeartUsing(String device) {
    return 'Берём с $device';
  }

  @override
  String devicesHeartFallback(String primary, String device) {
    return '$primary не передаёт · берём с $device';
  }

  @override
  String get devicesHeartNone => 'Пульс не поступает';

  @override
  String get devicesHeartInUse => 'Источник пульса сейчас';

  @override
  String get tabWellness => 'Самочувствие';

  @override
  String get profileExercisesHint => 'Каталог, свои упражнения, видео';

  @override
  String get wlRowOff => 'Выкл.';

  @override
  String get wlRowOn => 'Вкл.';

  @override
  String wlRowOnWith(String store) {
    return 'Вкл. · $store';
  }

  @override
  String get wlPageOn => 'Всё в одном месте';

  @override
  String get wlPageOff => 'Выкл.';

  @override
  String get wlMasterOnHint =>
      'Готовность, сон и боль в мышцах на экране «Сегодня» и вкладка «Самочувствие»';

  @override
  String get wlMasterOffHint =>
      'Выкл.: нет карточки на «Сегодня» и нет вкладки «Самочувствие»';

  @override
  String get wlGroupConnections => 'Подключения';

  @override
  String get wlGroupToday => 'На экране «Сегодня»';

  @override
  String get wlGroupTab => 'На вкладке «Самочувствие»';

  @override
  String get wlGroupSleep => 'Сон';

  @override
  String get wlGroupData => 'Данные';

  @override
  String get wlSyncHint =>
      'Записывает тренировки и вес тела; читает данные сна и сердца';

  @override
  String get wlSyncHintOff => 'По-прежнему записывает тренировки и вес тела';

  @override
  String get wlAllowAction => 'Разрешить';

  @override
  String get wlSoreness => 'Боль в мышцах';

  @override
  String get wlSorenessHint => 'Мышцы, которые ещё восстанавливаются';

  @override
  String get wlScores => 'Оценки готовности и сна';

  @override
  String get wlScoresHint =>
      'Если выключить, скроются обе, и на «Сегодня» тоже';

  @override
  String get wlTrainingLoad => 'Тренировочная нагрузка';

  @override
  String get wlTrainingLoadHint => 'Шкала напряжения и карточка нагрузки';

  @override
  String get wlShownWithActivity =>
      'Видно, когда есть записанная или импортированная активность';

  @override
  String get wlMuscleRecovery => 'Восстановление мышц';

  @override
  String get wlBiomarkers => 'Биомаркеры';

  @override
  String get wlBodyWeightOnly => 'Без часов — только вес тела';

  @override
  String get wlNeedsWatch => 'Нужны часы';

  @override
  String get wlSleepGoal => 'Цель по сну';

  @override
  String get wlSleepGoalBody =>
      'Сколько вы хотите спать в обычную ночь. Тренировки и недосып прибавляются сверху.';

  @override
  String get wlSleepGoalSteps => 'Шаг 15 мин · от 6 до 10 ч';

  @override
  String wlHours(int hours) {
    return '$hours ч';
  }

  @override
  String wlHoursMinutes(int hours, String minutes) {
    return '$hours ч $minutes';
  }

  @override
  String wlDuration(int hours, String minutes) {
    return '$hours ч $minutes мин';
  }

  @override
  String wlMinutes(int minutes) {
    return '$minutes мин';
  }

  @override
  String get wlDone => 'Готово';

  @override
  String get wlReadiness => 'Готовность';

  @override
  String get wlSleep => 'Сон';

  @override
  String get wlStrain => 'Напряжение';

  @override
  String get wlNoData => 'Нет данных';

  @override
  String get wlNeedsAccess => 'Нужен доступ';

  @override
  String get wlLearning => 'Изучаем';

  @override
  String get wlNotScored => 'Пока без оценки';

  @override
  String wlAsleep(String time) {
    return 'Сон $time';
  }

  @override
  String wlLearningCount(int nights, int total) {
    return '$nights/$total';
  }

  @override
  String get wlNoSleepLastNight => 'Нет данных о сне за прошлую ночь';

  @override
  String get wlNoSleepThatNight => 'Нет данных о сне за ту ночь';

  @override
  String wlLearningOf(int nights, int total) {
    return 'Изучаем вашу норму: $nights из $total ночей';
  }

  @override
  String wlStrainPoints(int points) {
    String _temp0 = intl.Intl.pluralLogic(
      points,
      locale: localeName,
      other: '$points балла нагрузки',
      many: '$points баллов нагрузки',
      few: '$points балла нагрузки',
      one: '$points балл нагрузки',
    );
    return '$_temp0';
  }

  @override
  String wlStrainSub(int points) {
    String _temp0 = intl.Intl.pluralLogic(
      points,
      locale: localeName,
      other: '$points балла',
      many: '$points баллов',
      few: '$points балла',
      one: '$points балл',
    );
    return '$_temp0';
  }

  @override
  String get wlNothingYet => 'Сегодня пока ничего';

  @override
  String get wlRestDay => 'День отдыха';

  @override
  String get wlAddTitle => 'Добавьте сон и готовность';

  @override
  String get wlAddBody =>
      'Оценка готовности и сна каждое утро, а в слабый день — предложение тренировки полегче.';

  @override
  String wlConnect(String store) {
    return 'Подключить $store';
  }

  @override
  String get wlConnectNote =>
      'Только чтение. В аккаунт попадёт, только если вы это включите.';

  @override
  String get wlNewTitle => 'Новое: сон и готовность';

  @override
  String wlNewBody(String store) {
    return 'Тренировки уже синхронизируются с $store. Разрешите данные сна и сердца, и Sore Today оценит вашу ночь и утро.';
  }

  @override
  String get wlStatusCalibrating => 'Калибруем';

  @override
  String get wlStatusBelow => 'Ниже обычного';

  @override
  String get wlStatusSteady => 'Ровно';

  @override
  String get wlStatusBuilding => 'Рост';

  @override
  String get wlStatusPushing => 'На пределе';

  @override
  String get wlStatusOverreaching => 'Перегруз';

  @override
  String get wlLineCalibrating =>
      'Изучаем вашу обычную неделю: нужно 4 недели и 8 тренировочных дней.';

  @override
  String get wlLineBelow => 'Меньше вашей обычной недели.';

  @override
  String get wlLineSteady => 'Держите свой уровень.';

  @override
  String get wlLineBuilding =>
      'Чуть больше обычного: отсюда и берётся прогресс.';

  @override
  String get wlLinePushing => 'Большая неделя; следите за сном и готовностью.';

  @override
  String get wlLineOverreaching => 'Намного выше вашей обычной недели.';

  @override
  String wlLoadWeek(int points, String ratio) {
    String _temp0 = intl.Intl.pluralLogic(
      points,
      locale: localeName,
      other: '$points балла',
      many: '$points баллов',
      few: '$points балла',
      one: '$points балл',
    );
    return '$_temp0 за 7 дней · ×$ratio от обычной недели';
  }

  @override
  String wlLoadWeekPlain(int points) {
    String _temp0 = intl.Intl.pluralLogic(
      points,
      locale: localeName,
      other: '$points балла',
      many: '$points баллов',
      few: '$points балла',
      one: '$points балл',
    );
    return '$_temp0 за 7 дней';
  }

  @override
  String wlUsualMark(int points) {
    return 'обычно $points';
  }

  @override
  String wlLiftingPoints(int points) {
    return 'Силовые $points';
  }

  @override
  String wlCardioPoints(int points) {
    return 'Кардио $points';
  }

  @override
  String wlLastNight(String from, String to) {
    return 'Прошлая ночь $from – $to';
  }

  @override
  String get wlHrv => 'ВСР';

  @override
  String get wlNightHr => 'Ночной пульс';

  @override
  String get wlBreathing => 'Дыхание';

  @override
  String get wlSpo2 => 'SpO₂';

  @override
  String get wlTemperature => 'Температура';

  @override
  String get wlTimeAsleep => 'Время сна';

  @override
  String get wlBodyWeight => 'Вес тела';

  @override
  String get wlVo2max => 'VO₂ max';

  @override
  String get wlSteps => 'Шаги';

  @override
  String get wlActiveEnergy => 'Активные калории';

  @override
  String get wlTyped => 'введено вручную';

  @override
  String get wlStrainLoadTitle => 'Напряжение и нагрузка';

  @override
  String wlScaleLine(int points, int reads) {
    return 'Ваш обычный тренировочный день – $points баллов, поэтому такой день читается как $reads.';
  }

  @override
  String get wlScaleDefault =>
      'Пока нет 6 тренировочных дней за 6 недель, для напряжения берётся шкала 75: день в 75 баллов читается как 63.';

  @override
  String get wlStrainInfo =>
      'Напряжение — это тренировка дня в баллах нагрузки: 3 за каждый рабочий подход, 1,5 за лёгкий, и каждая минута кардио по своей пульсовой зоне. Шкала строится по вашему обычному тренировочному дню, поэтому у большинства такой день читается примерно как 60.';

  @override
  String get wlLoadInfo =>
      'Тренировочная нагрузка — это баллы за последние 7 дней к вашей обычной неделе: последние 6 недель ÷ 6. Она описывает неделю и ничего не предсказывает.';

  @override
  String get wlSessions => 'Сегодня';

  @override
  String wlHardSets(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count тяжёлого подхода × 3',
      many: '$count тяжёлых подходов × 3',
      few: '$count тяжёлых подхода × 3',
      one: '$count тяжёлый подход × 3',
    );
    return '$_temp0';
  }

  @override
  String wlEasySets(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count лёгкого подхода × 1,5',
      many: '$count лёгких подходов × 1,5',
      few: '$count лёгких подхода × 1,5',
      one: '$count лёгкий подход × 1,5',
    );
    return '$_temp0';
  }

  @override
  String wlZoneMinutes(int minutes, int zone, String weight) {
    return '$minutes мин в зоне $zone × $weight';
  }

  @override
  String wlCardioMinutes(int minutes, String weight) {
    return '$minutes мин × $weight';
  }

  @override
  String get wlLoadPoints => 'Баллы нагрузки';

  @override
  String wlTotalPoints(int points) {
    return '= $points';
  }

  @override
  String get wlNoTraining => 'В этот день тренировок нет.';

  @override
  String wlLoadAgainst(int points, int usual) {
    String _temp0 = intl.Intl.pluralLogic(
      points,
      locale: localeName,
      other: '$points балла',
      many: '$points баллов',
      few: '$points балла',
      one: '$points балл',
    );
    return '$_temp0 за последние 7 дней при обычной неделе в $usual.';
  }

  @override
  String get wlSixWeeks => '6 недель';

  @override
  String get wlBlocks => 'Блоки по 7 дней';

  @override
  String get wlUsualWeek => 'Обычная неделя';

  @override
  String get wlLifting => 'Силовые';

  @override
  String get wlCardio => 'Кардио';

  @override
  String get wlSetsPerMuscle => 'Подходы на мышцу';

  @override
  String get wlInProgress => 'в «Прогрессе»';

  @override
  String get wlWorkout => 'Тренировка';

  @override
  String get wlSorenessOverline => 'БОЛЬ В МЫШЦАХ';

  @override
  String wlRecovering(String muscles) {
    return 'Восстанавливаются: $muscles';
  }

  @override
  String wlFromWorkouts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'По последним $count тренировкам',
      many: 'По последним $count тренировкам',
      few: 'По последним $count тренировкам',
      one: 'По последней тренировке ($count)',
    );
    return '$_temp0';
  }

  @override
  String get wlExportNote =>
      'В файле ваши данные о здоровье: сон, сердце, отметки и готовность.';

  @override
  String get wlInfo => 'Что это?';

  @override
  String get ciOverline => 'ОТМЕТКА';

  @override
  String get ciPastOverline => 'НЕТ ОТМЕТКИ ЗА ЭТОТ ДЕНЬ';

  @override
  String get ciThreeQuestions => 'Три вопроса';

  @override
  String get ciQuestion => 'Как вы себя чувствуете этим утром?';

  @override
  String ciPastQuestion(String weekday) {
    return 'Как вы чувствовали себя утром ($weekday)?';
  }

  @override
  String get ciBody => 'Болят ли мышцы, отдохнули ли вы и насколько напряжены.';

  @override
  String get ciBodyNight =>
      'Болят ли мышцы, отдохнули ли вы, насколько напряжены и когда спали.';

  @override
  String get ciCheckIn => 'Отметиться';

  @override
  String get ciNotToday => 'Не сегодня';

  @override
  String get ciAdd => 'Добавить отметку';

  @override
  String get ciLeaveEmpty => 'Оставить пустым';

  @override
  String get ciSheetTitle => 'Утренняя отметка';

  @override
  String get ciTodayTitle => 'Отметка за сегодня';

  @override
  String ciAnsweredAt(String time) {
    return 'отвечено в $time';
  }

  @override
  String get ciChangeAnyTime => 'Сегодня её можно менять в любое время.';

  @override
  String get ciLastNight => 'Прошлая ночь';

  @override
  String get ciClear => 'Очистить';

  @override
  String get ciBedtime => 'Отбой';

  @override
  String get ciWakeTime => 'Подъём';

  @override
  String get ciSetTime => 'Задать';

  @override
  String get ciNightHint =>
      'Ночи с часов нет: укажите, когда спали, или пропустите.';

  @override
  String ciInBed(String time) {
    return '$time в постели';
  }

  @override
  String get ciSleepQuality => 'Качество сна';

  @override
  String get ciQualityLow => '1 плохо';

  @override
  String get ciQualityHigh => '5 отлично';

  @override
  String get ciSoreness => 'Боль в мышцах';

  @override
  String get ciSorenessLow => '1 не болят';

  @override
  String get ciSorenessHigh => '5 сильно болят';

  @override
  String get ciRested => 'Отдых';

  @override
  String get ciRestedQuestion => 'Насколько вы отдохнули?';

  @override
  String get ciRestedLow => '1 без сил';

  @override
  String get ciRestedHigh => '5 полон сил';

  @override
  String get ciStress => 'Стресс';

  @override
  String get ciStressLow => '1 спокойно';

  @override
  String get ciStressHigh => '5 сильный стресс';

  @override
  String get ciHeart => 'Пульс в покое или ВСР';

  @override
  String get ciOptional => 'необязательно';

  @override
  String get ciRestingHr => 'Пульс в покое';

  @override
  String get ciBpm => 'уд/мин';

  @override
  String get ciHrv => 'ВСР';

  @override
  String get ciMs => 'мс';

  @override
  String ciRange(int low, int high) {
    return '$low – $high';
  }

  @override
  String get ciSave => 'Сохранить';

  @override
  String get ciConfirmTitle => 'Всё верно?';

  @override
  String ciConfirmShort(String from, String to, String length) {
    return 'С $from до $to – это $length сна. Меньше часа бывает редко: проверьте время подъёма.';
  }

  @override
  String ciConfirmLong(String from, String to, String length) {
    return 'С $from до $to – это $length сна. Больше 14 часов бывает редко: проверьте время отбоя.';
  }

  @override
  String get ciChange => 'Изменить';

  @override
  String get ciConfirmSave => 'Да, сохранить';

  @override
  String get ciAnswersTitle => 'Утренняя отметка за сегодня';

  @override
  String get ciPastAnswersTitle => 'Утренняя отметка за тот день';

  @override
  String ciOfFive(int value) {
    return '$value из 5';
  }

  @override
  String get ciOfFiveSuffix => ' из 5';

  @override
  String ciNightLine(String from, String to, String length) {
    return 'Записана ночь $from – $to, $length в постели';
  }

  @override
  String ciQualityLine(String answer) {
    return 'качество $answer';
  }

  @override
  String ciTypedHr(int bpm) {
    return 'Пульс в покое $bpm уд/мин';
  }

  @override
  String ciTypedHrv(int ms) {
    return 'ВСР $ms мс';
  }

  @override
  String ciYouSaid(String answer) {
    return 'Утром вы ответили: $answer';
  }

  @override
  String get wlDailyCheckIn => 'Ежедневная отметка';

  @override
  String get wlDailyCheckInHint =>
      'Мышцы, отдых, стресс: три касания каждое утро';

  @override
  String get wlCheckInShown => 'Отметка';

  @override
  String get wlCheckInShownHint => 'Ответы за это утро';

  @override
  String wlSetUpBody(String store) {
    return 'Включите по шагам: что вы получите, подключение $store, утренняя отметка.';
  }

  @override
  String get wlSetUp => 'Настроить самочувствие';

  @override
  String get wlSetUpNote =>
      'Собранные раньше данные останутся, пока вы их не удалите.';

  @override
  String wlDaysCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count дня',
      many: '$count дней',
      few: '$count дня',
      one: '$count день',
    );
    return '$_temp0';
  }

  @override
  String wlCheckInsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count отметки',
      many: '$count отметок',
      few: '$count отметки',
      one: '$count отметка',
    );
    return '$_temp0';
  }

  @override
  String wlStoredBoth(String days, String checkIns) {
    return 'Сохранено: $days и $checkIns';
  }

  @override
  String wlStoredOne(String what) {
    return 'Сохранено: $what';
  }

  @override
  String get wgWhatTitle => 'Тренируйтесь по тому, как восстановились';

  @override
  String get wgWhatBody =>
      'Sore Today смотрит на вашу ночь и тренировки и каждое утро подсказывает, насколько выкладываться.';

  @override
  String get wgWhatToday => 'Готовность и боль в мышцах на «Сегодня»';

  @override
  String get wgWhatTodayHint => 'Каждое утро, до тренировки';

  @override
  String get wgWhatLighter =>
      'В слабый день «Сегодня» предложит прежние веса, тренировку полегче или лёгкое кардио';

  @override
  String get wgWhatLighterHint => 'Решаете вы, и только на этот день';

  @override
  String get wgWhatTab => 'Вкладка «Самочувствие»';

  @override
  String get wgWhatTabHint => 'Сон, напряжение, энергия и ваши тренды';

  @override
  String get wgTurnOn => 'Включить самочувствие';

  @override
  String get wgNotNow => 'Не сейчас';

  @override
  String get wgConnectBody =>
      'Часы или кольцо уже записывают, как вы спите. Sore Today читает это, чтобы оценить ночь и утро.';

  @override
  String get wgReadSleep => 'Сон';

  @override
  String get wgReadSleepHint => 'Фазы, время сна, отбой';

  @override
  String get wgReadHeart => 'Вариабельность пульса и ночной пульс';

  @override
  String get wgReadHeartHint => 'По сравнению с вашей нормой';

  @override
  String get wgReadBody => 'Дыхание, SpO₂ и температура';

  @override
  String get wgReadBodyHint => 'Только чтобы предупредить, но не прибавить';

  @override
  String get wgWrites => 'Записывает тренировки и вес тела';

  @override
  String get wgWritesHint => 'Как и сейчас при синхронизации';

  @override
  String wgConnectNote(String store) {
    return 'Только чтение. Остаётся на этом телефоне, если вы не разрешите синхронизацию аккаунту. Дальше спросит $store.';
  }

  @override
  String get wgCheckInTitle => 'Отмечайтесь каждое утро';

  @override
  String get wgCheckInBody =>
      'Болят ли мышцы, отдохнули ли, есть ли стресс: три коротких вопроса. Часы этого не чувствуют.';

  @override
  String get wgCheckInNote => 'Нет часов? Отметка спросит и когда вы спали.';

  @override
  String get wgTurnOnCheckIn => 'Включить';

  @override
  String get wgDoneTitle => 'Самочувствие включено';

  @override
  String get wgDoneBody =>
      'Напряжение и нагрузка считаются по вашим записям уже сейчас; ночи и отметки хранятся с сегодняшнего дня.';

  @override
  String get wgConnected => 'Подключено';

  @override
  String get wgNotConnected => 'Не подключено';

  @override
  String get wgMorningCheckIn => 'Утренняя отметка';

  @override
  String get wgSorenessOnToday => 'Боль в мышцах на «Сегодня»';

  @override
  String get wgTabAdded => 'Добавлено в панель вкладок';

  @override
  String get wgWhere => 'Всё это меняется в «Профиль» → «Самочувствие».';

  @override
  String get wgNewOverline => 'НОВОЕ';

  @override
  String get wgNewTitle => 'Новое: самочувствие';

  @override
  String get wgNewBody =>
      'Каждое утро здесь — уставшие мышцы, ежедневная отметка и вкладка «Самочувствие» с напряжением и нагрузкой.';

  @override
  String get wgSetItUp => 'Настроить';

  @override
  String get wgNewNote => 'Около минуты. Позже: «Профиль» → «Самочувствие».';

  @override
  String get slGreat => 'Отлично';

  @override
  String get slGood => 'Хорошо';

  @override
  String get slFair => 'Средне';

  @override
  String get slPoor => 'Плохо';

  @override
  String get slTimeAsleep => 'Время сна';

  @override
  String get slEfficiency => 'Эффективность';

  @override
  String get slContinuity => 'Непрерывность';

  @override
  String get slDeepSleep => 'Глубокий сон';

  @override
  String get slRemSleep => 'REM-сон';

  @override
  String get slDip => 'Снижение пульса';

  @override
  String get slBedtimeConsistency => 'Стабильность отбоя';

  @override
  String slWeight(String weight) {
    return '× $weight%';
  }

  @override
  String get slDeep => 'Глубокий';

  @override
  String get slRem => 'REM';

  @override
  String get slLight => 'Лёгкий';

  @override
  String get slAwake => 'Без сна';

  @override
  String get slLoggedByYou => 'Записано вами';

  @override
  String slAsleepNeeded(String needed) {
    return 'сон · нужно $needed';
  }

  @override
  String slInBedNeeded(String needed) {
    return 'в постели · нужно $needed';
  }

  @override
  String slTonight(String time) {
    return 'Сегодня ночью: $time';
  }

  @override
  String slDebt(String time) {
    return 'Недосып $time';
  }

  @override
  String slOfNeeded(String asleep, String needed) {
    return '$asleep из нужных $needed';
  }

  @override
  String slInBedOfNeeded(String inBed, String needed) {
    return '$inBed в постели из нужных $needed';
  }

  @override
  String slEfficiencyValue(int percent) {
    return '$percent % времени в постели';
  }

  @override
  String slAwakenings(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count пробуждения',
      many: '$count пробуждений',
      few: '$count пробуждения',
      one: '$count пробуждение',
      zero: 'Без пробуждений',
    );
    return '$_temp0';
  }

  @override
  String slOf(String value, String target) {
    return '$value из $target';
  }

  @override
  String slDipValue(int percent, int day, int night) {
    return '$percent %: днём $day, ночью $night уд/мин';
  }

  @override
  String slAsleepAt(String time) {
    return 'Сон с $time';
  }

  @override
  String slInBedAt(String time) {
    return 'В постели с $time';
  }

  @override
  String slNoUsualBedtime(String at) {
    return '$at. Для обычного отбоя нужны 3 ночи за неделю';
  }

  @override
  String slAtUsual(String at, String usual) {
    return '$at, как обычно ($usual)';
  }

  @override
  String slAfterUsual(String at, int minutes, String usual) {
    return '$at, на $minutes мин позже обычного ($usual)';
  }

  @override
  String slBeforeUsual(String at, int minutes, String usual) {
    return '$at, на $minutes мин раньше обычного ($usual)';
  }

  @override
  String get slMissingStages =>
      'За эту ночь фазы не записаны, поэтому глубокий и REM-сон не учтены.';

  @override
  String get slMissingDip =>
      'Без пульса за день до этого снижение пульса не учтено.';

  @override
  String get slMissingBedtime =>
      'Стабильность отбоя считается, когда есть 3 из последних 7 ночей.';

  @override
  String get slMissingRest => 'Остальные части весят больше.';

  @override
  String get slQuality => 'Качество';

  @override
  String slYouSaid(int quality) {
    return 'Вы поставили $quality из 5';
  }

  @override
  String get slBedtime => 'Отбой';

  @override
  String get slToday => 'Сегодня';

  @override
  String slBankShort(String time) {
    return 'Не хватает $time за последние 7 ночей';
  }

  @override
  String slBankAhead(String time) {
    return 'Запас $time за последние 7 ночей';
  }

  @override
  String get slBankEven => 'Ровно за последние 7 ночей';

  @override
  String get slBankCaption =>
      'Минуты относительно цели, новые справа. Недавние ночи весят больше; недосып возвращается за несколько ночей.';

  @override
  String slPlus(String time) {
    return '+ $time';
  }

  @override
  String get slYourGoal => 'Ваша цель';

  @override
  String get slForTraining => 'За тренировку дня';

  @override
  String slPoints(int points) {
    String _temp0 = intl.Intl.pluralLogic(
      points,
      locale: localeName,
      other: '$points балла',
      many: '$points баллов',
      few: '$points балла',
      one: '$points балл',
    );
    return '$_temp0';
  }

  @override
  String get slPayingBack => 'Возврат недосыпа';

  @override
  String slQuarterOf(String time) {
    return 'четверть от $time';
  }

  @override
  String get slChangeGoal => 'Изменить цель по сну';

  @override
  String get slLast14 => 'Последние 14 ночей';

  @override
  String slGoal(String goal) {
    return 'цель $goal';
  }

  @override
  String get slBank => 'Банк сна';

  @override
  String get slNeededTonight => 'Нужно сна сегодня';

  @override
  String get slNeededAfter => 'Нужно сна следующей ночью';

  @override
  String get slStages => 'Фазы';

  @override
  String get slContributors => 'Из чего складывается';

  @override
  String get slLastNight => 'Прошлая ночь';

  @override
  String get slInfo =>
      'Оценка сна — ваш основной сон по шкале до 100 относительно нужного: время сна, эффективность, пробуждения, глубокий и REM-сон, насколько снизился пульс и насколько близко к обычному вы легли. Ночь, записанная в отметке, оценивается по длительности, ответу о качестве и времени отбоя.';

  @override
  String get slAsleep => 'сон';

  @override
  String get slInBed => 'в постели';

  @override
  String slQualityOf(int quality) {
    return '$quality из 5';
  }

  @override
  String get slQualityLabel => 'качество';

  @override
  String get slChangeNight => 'Изменить время отбоя или подъёма';

  @override
  String get slLoggedNote =>
      'Без часов или кольца нет фаз, эффективности и снижения пульса. Ночь, записанная часами, всегда заменяет введённую вами.';

  @override
  String get slLoggedCaption =>
      'Введённая ночь учитывается в нужном сне и банке сна так же, как измеренная.';

  @override
  String get slNeedsWatchOrCheckIn => 'Нужны часы или отметка';

  @override
  String get rdOverline => 'ГОТОВНОСТЬ';

  @override
  String get rdHigh => 'Высокая';

  @override
  String get rdModerate => 'Умеренно';

  @override
  String get rdLow => 'Низкая';

  @override
  String get rdFromWatch => 'По часам';

  @override
  String get rdFromCheckIn => 'По отметке';

  @override
  String get rdFromBoth => 'По часам и отметке';

  @override
  String get rdLearningNormal => 'Изучаем вашу норму';

  @override
  String rdChipHrv(int value) {
    return 'ВСР $value';
  }

  @override
  String rdChipNightHr(int value) {
    return 'Ночной пульс $value';
  }

  @override
  String rdChipSleep(int score) {
    return 'Сон $score';
  }

  @override
  String get rdAddFeel => 'Добавьте самочувствие';

  @override
  String get rdAddFeelBody => 'Три касания, и готовность это учтёт.';

  @override
  String get rdLineBodySignals =>
      'Несколько показателей вне вашей нормы. Лёгкий день может помочь.';

  @override
  String rdLineLowHard(String name) {
    return 'Готовность низкая, а «$name» — тяжёлое занятие.';
  }

  @override
  String get rdLineLow =>
      'Готовность сегодня низкая. Может подойти лёгкий день.';

  @override
  String get rdLineOverreaching =>
      'Очень большая неделя: намного выше обычной.';

  @override
  String rdLineSleepDebt(String time) {
    return 'На этой неделе вам не хватает $time сна.';
  }

  @override
  String get rdLineBouncedBack => 'Снова высокая после двух слабых дней.';

  @override
  String get rdLineModerateHold =>
      'Готовность чуть ниже. Сегодня можно оставить прежние веса.';

  @override
  String rdLineModerate(String name) {
    return 'Готовность средняя. «$name» по плану.';
  }

  @override
  String get rdLineModerateCardio => 'Готовность средняя. Кардио по плану.';

  @override
  String get rdLineModerateFree => 'Готовность средняя. Обычный день.';

  @override
  String rdLineHigh(String name) {
    return 'Готовность высокая. Хороший день для «$name».';
  }

  @override
  String get rdLineHighFree => 'Готовность высокая. Хорошего дня.';

  @override
  String get rdLighterTitle => 'Сегодня полегче?';

  @override
  String get rdRestTitle => 'Сегодня спокойнее?';

  @override
  String get rdLighterBody =>
      'На подход меньше в упражнениях, где их три и больше, на повтор больше в запасе, где план задаёт RIR, без прибавки веса и с лёгким кардио. Только на сегодня.';

  @override
  String get rdRestBody =>
      'Отдохните сегодня или оставьте тренировку, но полегче. План не изменится.';

  @override
  String get rdGoLighter => 'Сделать легче';

  @override
  String get rdMoveIt => 'Перенести';

  @override
  String get rdAsPlanned => 'Тренироваться по плану';

  @override
  String get rdRestToday => 'Отдохнуть сегодня';

  @override
  String rdChoseLighter(String name) {
    return 'Сегодня «$name» полегче.';
  }

  @override
  String get rdChoseMoved => 'Перенесено на завтра.';

  @override
  String get rdChoseRestOnly => 'Сегодня отдых.';

  @override
  String rdChoseRest(String name) {
    return 'Сегодня отдых. «$name» остаётся в плане.';
  }

  @override
  String rdLighterNotice(String name) {
    return '«$name» на сегодня облегчена';
  }

  @override
  String rdMovedNotice(String name) {
    return '«$name» перенесена на завтра';
  }

  @override
  String get rdRestNotice => 'День отдыха отмечен';

  @override
  String get rdCantMove => 'Этот день нельзя перенести на завтра';

  @override
  String get rdHoldTitle => 'Оставить сегодня прежние веса?';

  @override
  String get rdHoldBody =>
      'Те же веса, что в прошлый раз, во всех упражнениях. Подходы, повторы и кардио по плану. Только на сегодня.';

  @override
  String get rdKeepWeights => 'Оставить веса';

  @override
  String get rdCardioTitle => 'Сегодня кардио полегче?';

  @override
  String rdCardioBody(String name) {
    return '«$name» в лёгком темпе (зона 2) и примерно на четверть короче. Только на сегодня.';
  }

  @override
  String get rdMakeEasier => 'Сделать легче';

  @override
  String get rdAsPlannedShort => 'По плану';

  @override
  String get rdNoteLearning => 'Ваша норма ещё изучается.';

  @override
  String get rdNoteCheckIn => 'По вашей отметке.';

  @override
  String rdHeldNotice(String name) {
    return '«$name»: веса на сегодня прежние';
  }

  @override
  String get rdCardioNotice => 'Кардио на сегодня облегчено';

  @override
  String rdChoseHold(String name) {
    return '«$name»: те же веса, что в прошлый раз, только сегодня.';
  }

  @override
  String rdChoseCardio(String name) {
    return 'Сегодня «$name» легче.';
  }

  @override
  String get rdHeldChip => 'Веса прежние';

  @override
  String get rdEasierChip => 'Сегодня легче';

  @override
  String get wlGroupTraining => 'Тренировки';

  @override
  String get rdApplies => 'Применять изменения';

  @override
  String get rdAppliesAsk => 'Спрашивать каждый день';

  @override
  String get rdAppliesAuto => 'Автоматически';

  @override
  String get rdAppliesAutoHint => 'Когда ваша норма изучена';

  @override
  String get rdAppliesSheetBody =>
      'Когда готовность предлагает прежние веса или тренировку полегче.';

  @override
  String get rdAppliesAskBody =>
      '«Сегодня» спросит один раз, решаете вы. Действует только в этот день.';

  @override
  String get rdAppliesAutoBody =>
      'Применяется при старте первой тренировки дня, с возможностью отмены. Только когда ваша норма изучена (21 ночь); до этого «Сегодня» спрашивает.';

  @override
  String rdWorkoutHold(int score) {
    return 'Готовность $score · сегодня те же веса, что в прошлый раз.';
  }

  @override
  String rdWorkoutLighter(int score) {
    return 'Готовность $score · сегодня легче: на подход меньше, вес не растёт.';
  }

  @override
  String get rdWorkoutHoldPlain => 'Сегодня те же веса, что в прошлый раз.';

  @override
  String get rdWorkoutLighterPlain =>
      'Сегодня легче: на подход меньше, вес не растёт.';

  @override
  String rdWorkoutEasier(int score) {
    return 'Готовность $score · сегодня кардио легче: зона 2, примерно на четверть короче.';
  }

  @override
  String get rdWorkoutEasierPlain =>
      'Сегодня кардио легче: зона 2, примерно на четверть короче.';

  @override
  String rdEasedIntervals(int rounds, String work, String main, int zone) {
    return 'Сегодня кардио легче: вместо интервалов $rounds × $work – $main ровно в зоне $zone.';
  }

  @override
  String rdEasedShorter(int zone, String after, String before) {
    return 'Сегодня кардио легче: зона $zone, $after вместо $before.';
  }

  @override
  String rdEasedWhy(int score, String change) {
    return 'Готовность $score · $change';
  }

  @override
  String rdEasedTitle(int zone) {
    return 'Ровно · зона $zone';
  }

  @override
  String get rdKeepOriginal => 'Оставить как было';

  @override
  String rdAutoHeldNotice(String name, int score) {
    return '«$name»: готовность $score, веса прежние';
  }

  @override
  String rdAutoLighterNotice(String name, int score) {
    return '«$name»: готовность $score, сделано легче';
  }

  @override
  String rdAutoEasierNotice(String name, int score) {
    return '«$name»: готовность $score, сделано легче';
  }

  @override
  String get rdLighterChip => 'Сегодня легче';

  @override
  String rdSubtitle(String date, String from, String to) {
    return '$date · прошлая ночь $from – $to';
  }

  @override
  String get rdWentIntoIt => 'Из чего сложилось';

  @override
  String get rdPartHrv => 'Вариабельность пульса';

  @override
  String get rdPartNightHr => 'Ночной пульс';

  @override
  String get rdPartSleep => 'Сон';

  @override
  String get rdPartBody => 'Тело';

  @override
  String rdWeight(int percent) {
    return '× $percent%';
  }

  @override
  String get rdPts => 'б.';

  @override
  String rdAdds(String points) {
    return 'даёт $points';
  }

  @override
  String rdHrvValue(int ms, String kind, int low, int high) {
    return '$ms мс $kind · норма $low–$high мс';
  }

  @override
  String rdHrValue(int bpm, int low, int high) {
    return '$bpm уд/мин · норма $low–$high';
  }

  @override
  String get rdTyped => 'введено вручную';

  @override
  String rdSleepValue(int score, String band) {
    return 'Оценка сна $score · $band';
  }

  @override
  String rdBodyValue(int rested, int soreness, int stress) {
    return 'Отметка: отдых $rested, боль в мышцах $soreness, стресс $stress';
  }

  @override
  String get rdChange => 'Изменить';

  @override
  String get rdLeftOut => 'не учтено';

  @override
  String get rdNoHrvShared => 'Ваше устройство не передаёт ВСР';

  @override
  String get rdNoHeart => 'Нет данных сердца за прошлую ночь';

  @override
  String get rdCheckInOff => 'Ежедневная отметка выключена';

  @override
  String get rdNoCheckIn => 'Нет отметки за этот день';

  @override
  String get rdNoSleepScore => 'Нет оценки сна за прошлую ночь';

  @override
  String rdTotalPlain(String exact) {
    return '$exact, без предупреждений';
  }

  @override
  String rdTotalMinus(String exact, String off) {
    return '$exact – $off';
  }

  @override
  String rdPenaltyLine(String points, int strain) {
    return 'Минус $points за вчерашнее напряжение $strain: учтено, потому что нет данных сердца.';
  }

  @override
  String get rdWarnings => 'Предупреждения';

  @override
  String rdWarningsOff(String points) {
    return 'баллы: –$points';
  }

  @override
  String get rdNoneLastNight => 'За прошлую ночь нет';

  @override
  String get rdNoneBody =>
      'Дыхание, температура и SpO₂ остались в вашей норме. Предупреждения только снимают баллы.';

  @override
  String rdBreathing(String value) {
    return 'Дыхание $value /мин';
  }

  @override
  String rdTemperatureAbove(String value) {
    return 'Температура на $value °C выше вашей средней';
  }

  @override
  String rdSpo2(String value) {
    return 'SpO₂ $value %';
  }

  @override
  String rdNormalRange(String low, String high) {
    return 'норма $low–$high';
  }

  @override
  String get rdNoHrvNote => 'По пульсу и сну. Ваше устройство не передаёт ВСР.';

  @override
  String get rdLast30 => 'Последние 30 дней';

  @override
  String rdAverage(int score) {
    return 'в среднем $score';
  }

  @override
  String get rdLegendHigh => 'Высокая 67+';

  @override
  String get rdLegendModerate => 'Средняя 34–66';

  @override
  String get rdLegendLow => 'Низкая до 34';

  @override
  String get rdNoScore =>
      'За этот день готовности нет. Нужны данные сердца за несколько недель ночей или утренняя отметка.';

  @override
  String get rdInfo =>
      'Готовность показывает, насколько тело восстановилось этим утром относительно вашей нормы, от 1 до 100: вариабельность пульса, ночной пульс, оценка сна и ваша отметка, каждая со своим весом. Дыхание, температура и SpO₂ вне нормы снимают баллы; это не медицинский совет.';

  @override
  String rdTodaysRange(int low, int high) {
    return 'Диапазон на сегодня $low–$high';
  }

  @override
  String rdTodaysRangeUpTo(int high) {
    return 'Диапазон на сегодня до $high';
  }

  @override
  String rdPlanInRange(int strain) {
    return 'План: около $strain · в диапазоне';
  }

  @override
  String rdPlanAbove(int strain) {
    return 'План: около $strain · выше диапазона';
  }

  @override
  String rdPlanUnder(int strain) {
    return 'План: около $strain · ниже диапазона';
  }

  @override
  String rdPlanPlain(int strain) {
    return 'План на сегодня: около $strain';
  }

  @override
  String get rdLinePushingNotRecovering =>
      'Большая неделя, и вы плохо восстанавливаетесь.';

  @override
  String get rdLineOverreachingNotRecovering =>
      'Намного выше обычной недели, и вы плохо восстанавливаетесь.';

  @override
  String get rdOnToday => 'Готовность';

  @override
  String get rdOnTodayHint => 'Или карточка отметки, пока вы не ответите';

  @override
  String get rdAdjusts => 'Готовность подстраивает тренировки';

  @override
  String get rdAdjustsHint =>
      'В слабый день предлагает прежние веса или тренировку полегче';

  @override
  String get enEnergy => 'Энергия';

  @override
  String get enNeeds => 'Нужны готовность и время подъёма';

  @override
  String get enCheckInAndStress => 'Отметка и стресс';

  @override
  String get enCheckInAndStressHint => 'Ответы за это утро и график стресса';

  @override
  String get enEstimate => 'Оценка';

  @override
  String get enNow => 'сейчас';

  @override
  String get enByTonight => 'к вечеру';

  @override
  String enCaption(int readiness, String bedtime) {
    return 'Начинается с готовности $readiness. К вечеру: с учётом сделанных и запланированных тренировок, ко времени обычного отбоя, $bedtime.';
  }

  @override
  String enCaptionDone(int readiness, String bedtime) {
    return 'Начинается с готовности $readiness. К вечеру: с учётом сегодняшней активности, ко времени обычного отбоя, $bedtime.';
  }

  @override
  String enCaptionNoBedtime(int readiness) {
    return 'Начинается с готовности $readiness. «К вечеру» появится, когда 3 ночи покажут обычное время отбоя.';
  }

  @override
  String get enInfoIntro =>
      'Оценка того, сколько сил у вас осталось прямо сейчас. День начинается с вашей готовности, и дальше её снижают четыре вещи:';

  @override
  String get enInfoReadiness => 'Готовность утром';

  @override
  String get enInfoReadinessSub => 'начало';

  @override
  String get enInfoTraining => 'Тренировки за день';

  @override
  String enInfoTrainingSub(int strain) {
    return 'Напряжение $strain × 0,45';
  }

  @override
  String get enInfoStress => 'Стресс';

  @override
  String enInfoStressSub(int answer) {
    return 'ответ $answer: баллы снимаются только от 3';
  }

  @override
  String get enInfoStressNone => 'сегодня без отметки: ничего не снято';

  @override
  String get enInfoAwake => 'Часов без сна';

  @override
  String enInfoAwakeSub(String hours) {
    return '$hours ч: по 2,5 в час после первых 8';
  }

  @override
  String enInfoNow(String time) {
    return 'Сейчас, $time';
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
    return '«К вечеру» — та же сумма ко времени обычного отбоя, $bedtime, с напряжением сделанного и ещё запланированного: напряжение $strain, то есть $value.';
  }

  @override
  String enInfoTonightDone(String bedtime, int strain, int value) {
    return '«К вечеру» — та же сумма ко времени обычного отбоя, $bedtime, с напряжением сегодняшней активности: напряжение $strain, то есть $value.';
  }

  @override
  String get enInfoTonightNone =>
      '«К вечеру» — та же сумма ко времени обычного отбоя. Нужно минимум 3 ночи со временем отбоя.';

  @override
  String get enInfoFoot => 'Это оценка, а не измерение.';

  @override
  String get enGotIt => 'Понятно';

  @override
  String get enInfoLabel => 'Об энергии';

  @override
  String get stTitle => 'Стресс, 14 дней';

  @override
  String stAverage(String value) {
    return 'в среднем $value · 1 спокойно, 5 сильный стресс';
  }

  @override
  String get stToday => 'Сегодня';

  @override
  String stChartLabel(int count, String average) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Стресс за 14 дней: $count ответа, в среднем $average',
      many: 'Стресс за 14 дней: $count ответов, в среднем $average',
      few: 'Стресс за 14 дней: $count ответа, в среднем $average',
      one: 'Стресс за 14 дней: $count ответ, в среднем $average',
    );
    return '$_temp0';
  }

  @override
  String get enNeedsCheckIn => 'Нужна отметка';

  @override
  String get bmRestingHr => 'Пульс в покое';

  @override
  String get bmHrvTitle => 'Вариабельность пульса';

  @override
  String get bmBreathingTitle => 'Частота дыхания';

  @override
  String get bmTyped => 'введено вручную';

  @override
  String get bmLogged => 'записано';

  @override
  String get bmFromCheckIn => 'Введено в утренней отметке';

  @override
  String bmSubHrv(String kind) {
    return '$kind, во сне';
  }

  @override
  String get bmSubResting => 'Пульс в покое из приложения здоровья';

  @override
  String get bmSubNight => 'Во сне';

  @override
  String get bmSubTemperatureDeviation =>
      'Во сне, относительно базового уровня устройства';

  @override
  String get bmSubAsleep => 'Основной сон каждой ночи';

  @override
  String get bmSubHealthStore => 'Из приложения здоровья';

  @override
  String get bmAboutTitle => 'Об этом показателе';

  @override
  String get bmAboutHrv =>
      'ВСР меняется от ночи к ночи из-за сна, тренировок, поездок и стресса; тренд говорит больше, чем одна ночь. Apple Health записывает SDNN, а Android — RMSSD, поэтому сравнивайте только со своими значениями.';

  @override
  String get bmAboutNightHr =>
      'Средний пульс во сне или пульс в покое, если за ночь его нет. Несколько ударов выше нормы часто бывают после тяжёлого дня, позднего ужина или короткой ночи.';

  @override
  String get bmAboutBreathing =>
      'Вдохи в минуту во сне; у большинства это число стабильно. Ночь заметно выше вашей нормы говорит больше, чем само число.';

  @override
  String get bmAboutSpo2 =>
      'Сколько кислорода несёт кровь во сне по измерениям часов. От ночи к ночи меняется мало, поэтому сравнивайте со своей нормой.';

  @override
  String get bmAboutTemperature =>
      'Температура во сне по измерениям часов. Небольшие отклонения от вашей нормы говорят больше, чем само число.';

  @override
  String get bmAboutAsleep =>
      'Время основного сна каждой ночи — с часов или введённое вами. Отмечается, только если меньше 90 % нужного вам в ту ночь сна.';

  @override
  String get bmAboutVo2max =>
      'Оценка аэробной формы, которую часы делают по ходьбе, бегу и пульсу. Меняется медленно, за недели кардио.';

  @override
  String get bmAboutSteps =>
      'Шаги за каждый день по данным приложения здоровья. Дни сильно различаются, поэтому среднее говорит больше, чем один день.';

  @override
  String get bmAboutActiveEnergy =>
      'Энергия, потраченная на движение, без покоя, по данным приложения здоровья. Дни сильно различаются, поэтому среднее говорит больше, чем один день.';

  @override
  String bmSevenDay(String value) {
    return 'за 7 дней $value';
  }

  @override
  String bmNeeded(String value) {
    return 'нужно $value';
  }

  @override
  String bmNormal(String range) {
    return 'норма $range';
  }

  @override
  String bmNoNormalYet(int nights) {
    String _temp0 = intl.Intl.pluralLogic(
      nights,
      locale: localeName,
      other: 'Нормы пока нет · $nights из 7 дней',
      many: 'Нормы пока нет · $nights из 7 дней',
      few: 'Нормы пока нет · $nights из 7 дней',
      one: 'Нормы пока нет · $nights из 7 дней',
    );
    return '$_temp0';
  }

  @override
  String bmSpanDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count дня',
      many: '$count дней',
      few: '$count дня',
      one: '$count день',
    );
    return '$_temp0';
  }

  @override
  String bmSpanMonths(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count месяца',
      many: '$count месяцев',
      few: '$count месяца',
      one: '$count месяц',
    );
    return '$_temp0';
  }

  @override
  String get bmNoValues => 'За этот период значений нет.';

  @override
  String get bmLatest => 'последнее';

  @override
  String get bmAverage => 'среднее';

  @override
  String get bmLowest => 'минимум';

  @override
  String get bmHighest => 'максимум';

  @override
  String get bmDays => 'дней';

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
          '$count дня со значением, среднее $average, минимум $lowest, максимум $highest',
      many:
          '$count дней со значением, среднее $average, минимум $lowest, максимум $highest',
      few:
          '$count дня со значением, среднее $average, минимум $lowest, максимум $highest',
      one:
          '$count день со значением, среднее $average, минимум $lowest, максимум $highest',
    );
    return '$_temp0';
  }

  @override
  String get bmLegendWeek =>
      'Один столбец — неделя: среднее её дней, недели отсчитаны назад от последней';

  @override
  String get bmLegendNormal =>
      'Ваша норма на каждый день: среднее ± 1 ст. откл. за 60 дней до него';

  @override
  String get bmLegendNeeded => 'От 90 % нужного вам в ту ночь сна';

  @override
  String get bmLegendWorse => 'Вне нормы, в худшую сторону';

  @override
  String bmSevenDayAverage(String value) {
    return 'Среднее за 7 дней $value';
  }

  @override
  String get bmInRange => 'В вашей норме';

  @override
  String get bmBelowNormal => 'Ниже вашей нормы';

  @override
  String get bmAboveNormal => 'Выше вашей нормы';

  @override
  String get bmEnoughSleep => 'Сна достаточно';

  @override
  String get bmShortOfSleep => 'Сна меньше нужного';

  @override
  String get baTitle => 'Биологический возраст';

  @override
  String get baEstimate => 'Оценка';

  @override
  String get baSubtitle =>
      'Оценка по вашему сну, сердцу и тренировочным привычкам';

  @override
  String get baYears => 'лет';

  @override
  String get baYr => 'л.';

  @override
  String baYourAge(int age) {
    return 'ваш возраст $age';
  }

  @override
  String baUnderAge(String gap, int age) {
    return 'на $gap г. меньше вашего возраста ($age)';
  }

  @override
  String baOverAge(String gap, int age) {
    return 'на $gap г. больше вашего возраста ($age)';
  }

  @override
  String baSameAsAge(int age) {
    return 'равен вашему возрасту ($age)';
  }

  @override
  String get baCardFoot =>
      'По вашему сну, сердцу и тренировочным привычкам за последние 30 дней.';

  @override
  String baTooLittle(int nights, int needed) {
    String _temp0 = intl.Intl.pluralLogic(
      nights,
      locale: localeName,
      other:
          'Пока мало данных для оценки: $nights из $needed дн. с данными о сне.',
      many:
          'Пока мало данных для оценки: $nights из $needed дн. с данными о сне.',
      few:
          'Пока мало данных для оценки: $nights из $needed дн. с данными о сне.',
      one:
          'Пока мало данных для оценки: $nights из $needed дн. с данными о сне.',
      zero: 'Пока мало данных для оценки: нужно $needed дн. с данными о сне.',
    );
    return '$_temp0';
  }

  @override
  String get baNeedsBirthYear =>
      'Нужен год рождения. Укажите его там, где задаются пульсовые зоны.';

  @override
  String get baNeedsBirthYearBody =>
      'Нужен год рождения. Укажите его в профиле, раздел «Тело».';

  @override
  String get baNeedsBirthYearShort => 'Нужен год рождения';

  @override
  String get baAddBirthYear => 'Указать год рождения';

  @override
  String baHabitsRead(String gap) {
    return 'Ваши привычки дают $gap.';
  }

  @override
  String baBuiltFrom(String nights, String heart, String checkIns) {
    return 'По последним 30 дням: $nights, $heart, $checkIns; тренировки — за последние 14 дней.';
  }

  @override
  String baNights(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ночи',
      many: '$count ночей',
      few: '$count ночи',
      one: '$count ночь',
    );
    return '$_temp0';
  }

  @override
  String baHeartDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count дня данных сердца',
      many: '$count дней данных сердца',
      few: '$count дня данных сердца',
      one: '$count день данных сердца',
    );
    return '$_temp0';
  }

  @override
  String baCheckIns(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count отметки',
      many: '$count отметок',
      few: '$count отметки',
      one: '$count отметка',
    );
    return '$_temp0';
  }

  @override
  String get baWhatMoves => 'Что на него влияет';

  @override
  String get baWillUse => 'Что будет учтено';

  @override
  String get baLeftOut => 'не учтено';

  @override
  String get baActivity => 'Активность';

  @override
  String get baStrength => 'Сила';

  @override
  String get baStress => 'Стресс';

  @override
  String baSleepInput(String hours) {
    return '$hours ч за ночь';
  }

  @override
  String baSleepInRange(String hours) {
    return '$hours ч за ночь, между 7 и 9';
  }

  @override
  String baHeartInput(String bpm) {
    return '$bpm уд/мин, среднее за 30 дней';
  }

  @override
  String baHrvInput(String ms, String expected, int age) {
    return '$ms мс при ожидаемых $expected в возрасте $age';
  }

  @override
  String baActivityInput(String minutes) {
    return '$minutes мин тренировок в неделю';
  }

  @override
  String baStrengthInput(String days) {
    return 'Силовые $days дн. в неделю';
  }

  @override
  String get baStrengthOne => 'Силовые 1 день в неделю';

  @override
  String get baStrengthNone => 'Ни одного силового дня за последние 14';

  @override
  String baStressInput(String value) {
    return 'Среднее по отметкам $value';
  }

  @override
  String get baNeedsSleep => 'Нужно 7 ночей с часов или из отметки';

  @override
  String get baNeedsHeart =>
      'Нужны часы или пульс в покое, введённый в отметке';

  @override
  String get baNeedsHrv => 'Нужны часы или ВСР, введённая в отметке';

  @override
  String get baNeedsStress => 'Нужна отметка';

  @override
  String get baNotEnough => 'Пока мало данных для оценки';

  @override
  String baNotEnoughBody(int needed, int have) {
    String _temp0 = intl.Intl.pluralLogic(
      have,
      locale: localeName,
      other: 'Нужно минимум $needed дн. с данными о сне. Пока их $have.',
      many: 'Нужно минимум $needed дн. с данными о сне. Пока их $have.',
      few: 'Нужно минимум $needed дн. с данными о сне. Пока их $have.',
      one: 'Нужно минимум $needed дн. с данными о сне. Пока их $have.',
      zero:
          'Нужно минимум $needed дн. с данными о сне. Пока их нет: подключите приложение здоровья или записывайте ночь в утренней отметке.',
    );
    return '$_temp0';
  }

  @override
  String get baCheckInEachMorning => 'Отмечайтесь каждое утро';

  @override
  String get baNotMedical =>
      'Это не медицинский показатель. Он показывает, как меняются привычки, и ничего не говорит о вашем здоровье.';

  @override
  String get baInfo =>
      'Ваш календарный возраст плюс несколько лет за каждую привычку: сон, пульс в покое, ВСР для вашего возраста, минуты тренировок, силовые дни и стресс из отметок, не больше 12 лет в любую сторону. Это оценка по привычкам последних недель, а не измерение.';

  @override
  String get accountWhatSyncs => 'Что синхронизируется';

  @override
  String get accountWhatSyncsBody =>
      'Пока вы вошли: тренировки с пульсом кардио, шаблоны, программы, планы, упражнения, залы, заметки, настройки, год рождения, вес тела и замеры.';

  @override
  String accountWhatSyncsHealth(String covers) {
    return 'Только если вы включите: данные о здоровье. $covers.';
  }

  @override
  String get accountHealthSync => 'Синхронизировать данные о здоровье';

  @override
  String get accountHealthSyncCovers =>
      'Сон, пульс, ВСР, дыхание, кислород в крови, температура, шаги, активные калории, VO2 max, оценки и отметки';

  @override
  String get accountHealthAskTitle => 'Синхронизировать и данные о здоровье?';

  @override
  String accountHealthAskBody(String store) {
    return 'Тогда их покажут другие ваши устройства и сайт. Это сон, пульс, ВСР, дыхание, кислород в крови, температура, шаги, активные калории и VO2 max из $store, ваши оценки и утренние отметки; они хранятся в вашем аккаунте. Изменить это можно в любое время в профиле.';
  }

  @override
  String get accountHealthAskNo => 'Оставить на этом телефоне';

  @override
  String get accountHealthOffTitle =>
      'Данные о здоровье больше не синхронизируются';

  @override
  String get accountHealthOffBody =>
      'То, что уже есть в аккаунте, там и останется. Чтобы удалить это, откройте «Профиль», «Самочувствие» и нажмите «Удалить данные самочувствия». Данные удалятся и на этом телефоне.';

  @override
  String get accountHealthOffOpen => 'К самочувствию';

  @override
  String get fcRow => 'Режим приложения';

  @override
  String get fcWorkouts => 'Тренировки';

  @override
  String get fcWorkoutsAndWellness => 'Тренировки + самочувствие';

  @override
  String get fcWellness => 'Самочувствие';

  @override
  String get fcSheetBody =>
      'Меняет то, что показывает приложение. Данные остаются как есть.';

  @override
  String get fcCurrent => 'Текущая';

  @override
  String get fcWorkoutsHint =>
      'Планируйте и записывайте тренировки: программы, шаблоны, прогресс.';

  @override
  String get fcWorkoutsPrograms => 'Программы по неделям с целями RIR';

  @override
  String get fcWorkoutsSmart => 'Умные тренировки под ваш зал';

  @override
  String get fcWorkoutsProgress => 'Прогресс и рекорды';

  @override
  String get fcAlsoWellness => 'Следить ещё за сном и восстановлением';

  @override
  String get fcAlsoWellnessHint =>
      'Готовность, сон и энергия с часов или из утренней отметки. Добавляет вкладку «Самочувствие».';

  @override
  String get fcKeepWellness => 'Оставить вкладку «Самочувствие»';

  @override
  String get fcKeepWellnessHint =>
      'Готовность, сон и тренды останутся как сейчас.';

  @override
  String get fcWellnessHint =>
      'Сон, готовность и энергия каждый день, без записи тренировок.';

  @override
  String get fcWellnessSleep => 'Сон и время отбоя';

  @override
  String get fcWellnessReadiness => 'Готовность по ВСР и пульсу';

  @override
  String get fcWellnessCheckIn => 'Утренняя отметка в 3 касания';

  @override
  String get fcSwitch => 'Переключить';

  @override
  String get fcConfirmTitle => 'Перейти на «Самочувствие»?';

  @override
  String get fcConfirmBody =>
      'Вкладки «Тренировки» и «Прогресс» скроются. Тренировки, шаблоны, программы и история сохранятся и будут синхронизироваться. Вернуться можно в любой момент, всё будет на месте.';

  @override
  String get fcConfirmNothingDeleted => 'Ничего не удаляется.';

  @override
  String get fcBusyTitle => 'Тренировка уже идёт';

  @override
  String get fcBusyBody =>
      'Сначала закончите или удалите текущую тренировку: она живёт во вкладках, которые скроются.';

  @override
  String get fcBusyOpen => 'Открыть тренировку';

  @override
  String get fcBusyClose => 'Закрыть';

  @override
  String get fcWellnessIsFocus => 'Приложение в режиме «Самочувствие»';

  @override
  String get fcWellnessIsFocusHint =>
      'Всегда включено, пока выбран режим «Самочувствие»';

  @override
  String get fcChange => 'Изменить';

  @override
  String get fcBodyGroup => 'Тело';

  @override
  String get fcBodyWeight => 'Вес тела и замеры';

  @override
  String get fcBodyWeightNone => 'Взвешиваний пока нет';

  @override
  String get obWelcomeName => 'Sore Today';

  @override
  String get obWelcomeLine =>
      'Тренируйтесь, отдыхайте и восстанавливайтесь по своим цифрам.';

  @override
  String get obGetStarted => 'Начало работы';

  @override
  String get obFocusTitle => 'Чего вы хотите от Sore Today?';

  @override
  String get obFocusNote => 'Это можно изменить в любое время в профиле.';

  @override
  String get obConnectWellnessBody =>
      'Sore Today читает сон, пульс, ВСР и активность. Обратно ничего не записывается.';

  @override
  String get obReadSleep => 'Сон';

  @override
  String get obReadSleepHint => 'Фазы, время отбоя и подъёма';

  @override
  String get obReadHeart => 'Пульс и ВСР';

  @override
  String get obReadHeartHint => 'Готовность относительно вашей нормы';

  @override
  String get obReadActivity => 'Шаги и тренировки';

  @override
  String get obReadActivityHint => 'Активность на «Сегодня», напряжение';

  @override
  String get obReadBody => 'Дыхание, кислород, температура';

  @override
  String get obReadBodyHint =>
      'Ранние предупреждения, если часы это записывают';

  @override
  String get obConnectNote =>
      'Последние 90 дней читаются один раз, поэтому показатели начинаются с историей.';

  @override
  String get obCheckInWellnessBody =>
      'Три коротких вопроса. Без часов укажите и время отбоя: по отметке Sore Today узнаёт о вашей ночи.';

  @override
  String get obSleepGoalTitle => 'Ваша цель по сну';

  @override
  String get obSleepGoalBody =>
      'Определяет, сколько сна вам нужно и когда ложиться каждый вечер.';

  @override
  String get obSleepGoalSteps => 'От 6 до 10 часов, шаг 15 минут';

  @override
  String get obSleepGoalNote =>
      'После тяжёлых дней нужно чуть больше, поэтому иногда ночь требует больше цели.';

  @override
  String get obSleepGoalLess => 'Меньше сна';

  @override
  String get obSleepGoalMore => 'Больше сна';

  @override
  String get obReadyTitle => 'Всё готово';

  @override
  String get obReadyBody => 'Вот что появится и когда.';

  @override
  String get obReadyReading => 'Читаем данные сна и сердца за 90 дней';

  @override
  String get obReadyReadingHint => 'Можно пока идти дальше';

  @override
  String get obReadyRead => 'Данные сна и сердца за 90 дней прочитаны';

  @override
  String get obReadyReadHint => 'Ваша история на месте';

  @override
  String get obReadyHealth => 'Данные сна и сердца';

  @override
  String get obReadyCheckIn => 'Первая отметка завтра утром';

  @override
  String get obReadyCheckInHint => 'Или сейчас, чтобы записать прошлую ночь';

  @override
  String get obReadyNormal => 'Ваша норма сложится примерно за неделю';

  @override
  String get obReadyNormalHint =>
      'Готовность сравнивает вас с вами, начиная с 7 ночей';

  @override
  String get obOpenToday => 'Открыть «Сегодня»';

  @override
  String get wlSyncHintWellness =>
      'Читает данные сна, сердца и активности; спрашивает, прежде чем что-то записать';

  @override
  String get wtFirstTitle => 'Ваше первое утро — завтра';

  @override
  String get wtFirstBodyWatch =>
      'Наденьте часы на ночь. Вот что появится и когда.';

  @override
  String get wtCheckInNow => 'Отметиться сейчас';

  @override
  String get wtNoNightTitle => 'Прошлой ночи пока нет';

  @override
  String wtNoNightBodyWatch(String store) {
    return 'Она появится, когда часы синхронизируются с $store.';
  }

  @override
  String get wtNoNightBodyCheckIn =>
      'Отметьтесь, чтобы записать прошлую ночь и получить оценку на сегодня.';

  @override
  String get wtSetupEyebrow => 'Начало работы';

  @override
  String get wtSetupTitle => 'Откуда Sore Today узнаёт о вашем дне';

  @override
  String get wtSetupBody => 'Хватит и одного. Вместе картина полнее.';

  @override
  String wtSetupConnect(String store) {
    return 'Подключить $store';
  }

  @override
  String get wtSetupConnectHint =>
      'Сон, пульс, ВСР и шаги с часов или телефона';

  @override
  String get wtSetupCheckIn => 'Включить утреннюю отметку';

  @override
  String get wtSetupCheckInHint =>
      'Три касания в день, без часов ещё и время отбоя';

  @override
  String get wtFeelTitle => 'Как вы себя чувствуете этим утром?';

  @override
  String get wtFeelBody => 'Три касания, и оценка обновится.';

  @override
  String get wtFactSleep => 'Сон';

  @override
  String wtFactSleepValue(int score, String time) {
    return '$score · $time';
  }

  @override
  String get wtFactHrv => 'ВСР';

  @override
  String wtFactHrvValue(int value) {
    return '$value мс';
  }

  @override
  String get wtFactNightHr => 'Ночной пульс';

  @override
  String wtFactNightHrValue(int value) {
    return '$value уд/мин';
  }

  @override
  String get wtFactRested => 'Отдых';

  @override
  String get wtFactStress => 'Стресс';

  @override
  String get wtLineBodySignals =>
      'Тело сигналит о нагрузке. Сегодня полегче и пораньше спать.';

  @override
  String get wtLineLow =>
      'Низкая готовность. Лучше всего помогут лёгкий день и ранний отбой.';

  @override
  String get wtLineOverreaching =>
      'За плечами большая неделя. Сегодня главное — восстановление.';

  @override
  String wtLineSleepDebt(String time) {
    return 'Вам не хватает сна. Постарайтесь лечь до $time.';
  }

  @override
  String get wtLineSleepDebtNoTime =>
      'Вам не хватает сна. Лучше всего поможет ранний отбой.';

  @override
  String get wtLineBouncedBack =>
      'Снова высокая. Хороший день, чтобы выложиться.';

  @override
  String get wtTonight => 'Сегодня ночью';

  @override
  String wtInBedBy(String time) {
    return 'В постели к $time';
  }

  @override
  String wtNeedTonight(String time) {
    return '$time сна';
  }

  @override
  String wtTonightFor(String time) {
    return 'чтобы поспать $time';
  }

  @override
  String wtTonightDebt(String time) {
    return 'недосып $time';
  }

  @override
  String get wtTonightNoDebt => 'без недосыпа';

  @override
  String get wtActivity => 'Активность сегодня';

  @override
  String get wtSteps => 'Шаги';

  @override
  String get wtActiveEnergy => 'Активные калории';

  @override
  String get wtKcal => 'ккал';

  @override
  String wtStrainSoFar(int value) {
    return 'Напряжение $value';
  }

  @override
  String get wtLogActivity => 'Записать активность';

  @override
  String get wtBody => 'Тело';

  @override
  String get wtSoreness => 'Боль в мышцах';

  @override
  String get wtYourCheckIn => 'ваша отметка';

  @override
  String get wtBodyWeight => 'Вес тела';

  @override
  String get wtNoWeight => 'Взвешиваний пока нет';

  @override
  String get wtWeek => 'Эта неделя';

  @override
  String get wtWeekKey => 'Точка: готовность · число: часы сна';

  @override
  String get wtConnectTitle => 'Измеренные данные сна и сердца';

  @override
  String wtConnectBody(String store) {
    return 'Подключите $store, чтобы добавить фазы сна, ВСР и шаги с часов или телефона.';
  }

  @override
  String get wtConnect => 'Подключить';

  @override
  String get wtNotNow => 'Не сейчас';

  @override
  String get wtOpenTitle => 'Тренировка ещё открыта';

  @override
  String wtOpenBody(String name) {
    return '«$name» ещё идёт. Закончите её, чтобы сохранить в историю; в режиме «Самочувствие» тренировки скрыты.';
  }

  @override
  String get wtTrackLive => 'Вести её в режиме «Тренировки»';

  @override
  String get wtTonightSetting => 'Сегодня ночью';

  @override
  String get wtTonightSettingHint => 'Время отбоя и недосып на сегодня';

  @override
  String get wtActivitySetting => 'Активность сегодня';

  @override
  String get wtActivitySettingHint =>
      'Шаги, активные калории и сегодняшние занятия';

  @override
  String get wtrOverline => 'Тренды и история';

  @override
  String wtrAverageDays(int days) {
    return 'среднее за $days дн.';
  }

  @override
  String wtrAverageMonths(int months) {
    return 'среднее за $months мес.';
  }

  @override
  String wtrNormal(int low, int high) {
    return 'норма $low–$high';
  }

  @override
  String get wtrNoneInRange => 'За этот период дней нет';

  @override
  String get wtrOneDay => 'Линия начнётся со второго дня';

  @override
  String get wtrSleepScore => 'Оценка сна';

  @override
  String wtrActiveDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count активного дня',
      many: '$count активных дней',
      few: '$count активных дня',
      one: '$count активный день',
      zero: 'Без тренировок',
    );
    return '$_temp0';
  }

  @override
  String get wtrSleepTiming => 'Режим сна';

  @override
  String get wtrSleepTimingDetail => 'от отбоя до подъёма';

  @override
  String wtrAsleepAgainst(String asleep, String needed) {
    return '$asleep сна · нужно $needed';
  }

  @override
  String get wtrNoNights => 'За этот период ночей нет';

  @override
  String wtrBedtimeSpread(int minutes) {
    return 'Отбой ±$minutes мин';
  }

  @override
  String wtrWakeSpread(int minutes) {
    return 'Подъём ±$minutes мин';
  }

  @override
  String wtrBankShort(String time) {
    return 'В банке не хватает $time';
  }

  @override
  String wtrBankAhead(String time) {
    return 'В банке запас $time';
  }

  @override
  String get wtrBankEven => 'Банк ровный';

  @override
  String get wtrCheckIn => 'Отметка';

  @override
  String get wtrCheckInDetail => '1 = мало · 5 = много';

  @override
  String get wtrBodyNote => 'Вес, замеры, фото';

  @override
  String get wtrLatest => 'последнее';

  @override
  String get wtrDays => 'Дни';

  @override
  String wtrDayScores(String readiness, String sleep) {
    return 'Г $readiness · С $sleep';
  }

  @override
  String wtrDayScoresSpoken(String readiness, String sleep) {
    return 'Готовность $readiness, сон $sleep';
  }

  @override
  String get wtrCheckedIn => 'Отмечено';

  @override
  String get wtrNoCheckIn => 'Без отметки';

  @override
  String wtrShowAll(int count) {
    return 'Показать все: $count';
  }

  @override
  String get wtrDaySubtitle => 'День из истории';

  @override
  String get wtrActivity => 'Активность';

  @override
  String wtrSteps(String steps) {
    return '$steps шаг.';
  }

  @override
  String wtrKcal(String kcal) {
    return '$kcal ккал';
  }

  @override
  String coachManagesPlan(String coach) {
    return '$coach ведёт ваш план';
  }

  @override
  String get coachManagesPlanBody =>
      'Тренер меняет ваши программы, шаблоны и запланированные занятия. Вы записываете тренировки и идёте по программе как обычно.';

  @override
  String get coachPlanReadOnly => 'Это может изменить только тренер';

  @override
  String coachChangeNotKept(String coach) {
    return 'Изменение не сохранено: $coach ведёт ваш план';
  }

  @override
  String get coachChangeNotKeptNoName =>
      'Изменение не сохранено: ваш план ведёт тренер';

  @override
  String get obServerTitle => 'Где хранятся ваши данные';

  @override
  String get obServerHint => 'Это можно изменить позже: Настройки, Аккаунт.';

  @override
  String get serverDeviceOnly => 'Только это устройство';

  @override
  String get serverDeviceOnlyHint =>
      'Без аккаунта. Тренировки остаются на этом телефоне; их сохранность обеспечит файл копии.';

  @override
  String get serverDefault => 'Сервер Sore Today';

  @override
  String get serverDefaultHint =>
      'Синхронизация между устройствами, сайт, MCP и API. Дальше вы войдёте.';

  @override
  String get serverOther => 'Другой сервер';

  @override
  String get serverOtherHint =>
      'Сервер Sore Today, которым управляет кто-то другой. Вы вводите его адрес.';

  @override
  String serverOtherCurrent(String name, String host) {
    return '$name · $host';
  }

  @override
  String get serverAddressTitle => 'Адрес сервера';

  @override
  String get serverAddressBody =>
      'Адрес API сервера, который вам дал его владелец.';

  @override
  String get serverAddressHint => 'soretoday.example.com';

  @override
  String get serverAddressCheck => 'Проверить сервер';

  @override
  String serverConfirmTitle(String name) {
    return 'Подключиться к $name?';
  }

  @override
  String serverConfirmBody(String host) {
    return '$host будет хранить ваш аккаунт и синхронизированные тренировки. Дальше вы войдёте там.';
  }

  @override
  String get serverConfirm => 'Подключить';

  @override
  String get serverBack => 'Назад';

  @override
  String get serverProblemEmpty => 'Введите адрес сервера.';

  @override
  String get serverProblemInvalid => 'Это не адрес сервера.';

  @override
  String get serverProblemInsecure =>
      'Этот сервер не использует https. Добавить можно только защищённые серверы.';

  @override
  String get serverProblemUnreachable =>
      'По этому адресу сервер Sore Today не ответил.';

  @override
  String get serverProblemTooNew =>
      'Этому серверу нужна более новая версия приложения. Обновите Sore Today и попробуйте снова.';

  @override
  String get serverProblemTooOld =>
      'На этом сервере версия Sore Today, которую приложение больше не поддерживает.';

  @override
  String get serverProblemNoSignIn => 'Этот сервер не даёт приложению войти.';

  @override
  String serverSwitchTitle(String name) {
    return 'Уйти с $name?';
  }

  @override
  String serverSwitchBody(String name) {
    return 'Вы выйдете из $name. Тренировки останутся на этом телефоне и отправятся на новое место, когда вы там войдёте.';
  }

  @override
  String serverSwitchToDeviceBody(String name) {
    return 'Вы выйдете из $name. Тренировки останутся на этом телефоне, и больше ничего не синхронизируется. То, что уже есть на $name, там и останется.';
  }

  @override
  String get serverSwitch => 'Переключить';

  @override
  String serverSignInTitle(String name) {
    return 'Войти в $name';
  }

  @override
  String get serverSignInBody =>
      'Тренировки с этого телефона отправятся, как только вы войдёте.';

  @override
  String get serverSignInLater => 'Не сейчас';

  @override
  String get accountServerTitle => 'Где хранятся ваши данные';

  @override
  String get serverPageIntro =>
      'Одно место за раз. При переключении вы выйдете со старого сервера; тренировки останутся на этом телефоне.';

  @override
  String get accountSyncNotAllowed =>
      'Этот аккаунт не синхронизируется с этим сервером. Тренировки остаются на этом телефоне.';

  @override
  String accountNotAllowedOpen(String name) {
    return 'Открыть страницу аккаунта $name';
  }

  @override
  String get shareLinkProgram => 'Ссылка на программу';

  @override
  String get shareLinkRoutines => 'Ссылка на шаблоны';

  @override
  String get shareMyLinks => 'Мои ссылки';

  @override
  String get sharePasteLink => 'Открыть ссылку';

  @override
  String linkSheetTitle(String name) {
    return 'Ссылка на «$name»';
  }

  @override
  String get linkMaking => 'Создаём ссылку…';

  @override
  String get linkCopy => 'Копировать';

  @override
  String get linkCopied => 'Ссылка скопирована';

  @override
  String get linkShare => 'Поделиться ссылкой';

  @override
  String get linkListed => 'Показать в публичной библиотеке';

  @override
  String get linkListedOn => 'Любой может найти его в библиотеке.';

  @override
  String get linkListedOff => 'Открыть могут только те, у кого есть ссылка.';

  @override
  String linkSnapshot(String date) {
    return 'Показывает план, каким он был $date';
  }

  @override
  String get linkRefresh => 'Обновить';

  @override
  String get linkRefreshed => 'Ссылка показывает план в текущем виде';

  @override
  String get linkRevoke => 'Отозвать ссылку';

  @override
  String linkRevokeTitle(String name) {
    return 'Отозвать ссылку на «$name»?';
  }

  @override
  String get linkRevokeBody =>
      'Страница перестанет работать у всех, у кого есть ссылка. Уже добавленные планы останутся.';

  @override
  String get linkRevoked => 'Ссылка отозвана';

  @override
  String get linkNeedsAccount =>
      'Ссылки живут на сервере. Войдите в аккаунт, чтобы создать ссылку, или поделитесь планом как файлом.';

  @override
  String get linkNotAllowed =>
      'Этому аккаунту нельзя публиковать на этом сервере. Планом всё ещё можно поделиться как файлом.';

  @override
  String get linkShareFile => 'Поделиться файлом';

  @override
  String get linkFailed =>
      'Не удалось создать ссылку. Проверьте связь и попробуйте снова.';

  @override
  String get linkNotOnServer =>
      'Этого плана ещё нет на сервере. Дождитесь синхронизации и попробуйте снова.';

  @override
  String get linkQrLabel => 'QR-код ссылки';

  @override
  String get myLinksIntro =>
      'Публичные ссылки на ваши планы. Любой, у кого есть ссылка, может открыть страницу и добавить план.';

  @override
  String get myLinksEmpty => 'Ссылок пока нет';

  @override
  String get myLinksListed => 'В библиотеке';

  @override
  String get myLinksLinkOnly => 'Только по ссылке';

  @override
  String get myLinksFailed => 'Не удалось загрузить ваши ссылки.';

  @override
  String get pasteLinkTitle => 'Открыть план по ссылке';

  @override
  String get pasteLinkBody =>
      'Вставьте ссылку, которую вам прислали. Подходит план с любого сервера Sore Today.';

  @override
  String get pasteLinkHint => 'https://…/p/…';

  @override
  String get pasteLinkPaste => 'Вставить';

  @override
  String get pasteLinkOpen => 'Открыть';

  @override
  String get pasteLinkInvalid => 'Это не ссылка на план.';

  @override
  String get sharedPlanTitle => 'План по ссылке';

  @override
  String sharedPlanBy(String author) {
    return 'Автор: $author';
  }

  @override
  String sharedPlanWeeks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count недели',
      many: '$count недель',
      few: '$count недели',
      one: '$count неделя',
    );
    return '$_temp0';
  }

  @override
  String get sharedPlanAdd => 'Добавить в мои планы';

  @override
  String get sharedPlanAddBody =>
      'Копия добавится к вашим планам. Шаблон или программа, которые вы раньше добавили по этой ссылке, обновятся.';

  @override
  String get sharedPlanManaged =>
      'Ваш план ведёт тренер, поэтому планы добавляет он. Отправьте ему эту ссылку.';

  @override
  String get sharedPlanGone =>
      'Эта ссылка больше не работает. Владелец её убрал, или в адресе опечатка.';

  @override
  String get sharedPlanUnreachable =>
      'Не удалось загрузить план. Проверьте связь и попробуйте снова.';

  @override
  String get sharedPlanUnsupported =>
      'Для этого плана нужна более новая версия приложения.';

  @override
  String get sharedPlanRetry => 'Повторить';

  @override
  String get sharedPlanReport => 'Пожаловаться на план';

  @override
  String sharedPlanReportByHand(String address) {
    return 'Здесь нет почтового приложения. Напишите на $address';
  }

  @override
  String get myLinksProgram => 'Программа';

  @override
  String get myLinksRoutines => 'Шаблоны';

  @override
  String get linkWhoSees => 'Кто может открыть';

  @override
  String dayNoteFrom(String coach) {
    return 'Заметка: $coach';
  }

  @override
  String get dayNoteFromCoach => 'Заметка от тренера';

  @override
  String get dayNoteMarkRead => 'Отметить прочитанным';

  @override
  String get dayNoteRead => 'Прочитано';

  @override
  String get coachModeTitle => 'Я тренер';

  @override
  String get coachModeHint =>
      'Показывает здесь ваших клиентов: их планы, уведомления и ссылки-приглашения';

  @override
  String coachModeOnWithClients(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Включено, пока вы ведёте $count клиента',
      many: 'Включено, пока вы ведёте $count клиентов',
      few: 'Включено, пока вы ведёте $count клиентов',
      one: 'Включено, пока вы ведёте $count клиента',
    );
    return '$_temp0';
  }

  @override
  String get coachPageTitle => 'Ваш тренер';

  @override
  String get coachPageRow => 'Тренер';

  @override
  String coachSince(String date) {
    return 'Ваш тренер с $date';
  }

  @override
  String get coachTodayNote => 'Сегодня';

  @override
  String get coachNoNoteToday => 'На сегодня заметки нет.';

  @override
  String get coachEnd => 'Прекратить работу';

  @override
  String coachEndTitle(String coach) {
    return 'Прекратить работу с тренером $coach?';
  }

  @override
  String get coachEndBody =>
      'Тренер потеряет доступ к вашим тренировкам и получит уведомление. План и тренировки останутся как есть.';

  @override
  String get coachEnded => 'Работа с тренером прекращена';

  @override
  String get coachEndFailed =>
      'Не удалось прекратить работу. Проверьте связь и попробуйте снова.';

  @override
  String get inviteTitle => 'Приглашение от тренера';

  @override
  String inviteFrom(String coach) {
    return '$coach хочет вас тренировать';
  }

  @override
  String get inviteBody =>
      'Тренер планирует ваши тренировки и видит их и вес тела. Сон, готовность, отметки и замеры тела видите только вы.';

  @override
  String get inviteAccept => 'Принять';

  @override
  String inviteAccepted(String coach) {
    return '$coach теперь ваш тренер';
  }

  @override
  String get inviteInvalid =>
      'Приглашение больше не действует. Попросите у тренера новую ссылку.';

  @override
  String get inviteNeedsAccount =>
      'Войдите в аккаунт в настройках, чтобы принять приглашение.';

  @override
  String get inviteOwn => 'Это ваша собственная ссылка-приглашение.';

  @override
  String programStartsOn(String date) {
    return 'Начало $date';
  }

  @override
  String get programNotStarted => 'Программа ещё не началась';

  @override
  String get startProgramNow => 'Начать сейчас';

  @override
  String get startProgramNowHint => 'Начать уже сегодня';

  @override
  String linkChooseButton(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Ссылка на $count шаблона',
      many: 'Ссылка на $count шаблонов',
      few: 'Ссылка на $count шаблона',
      one: 'Ссылка на $count шаблон',
      zero: 'Выберите шаблоны',
    );
    return '$_temp0';
  }

  @override
  String myLinksCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ссылки',
      many: '$count ссылок',
      few: '$count ссылки',
      one: '$count ссылка',
      zero: 'Ссылки',
    );
    return '$_temp0';
  }

  @override
  String get settingsAboutSource => 'Исходный код';

  @override
  String settingsAboutSourceHint(String address) {
    return 'AGPL-3.0 · $address';
  }

  @override
  String liveRecordNotice(String exercise, String weight) {
    return 'Новый рекорд · $exercise · $weight';
  }

  @override
  String get liveRecordExercise => 'это упражнение';

  @override
  String get liveRecordMedal => 'Личный рекорд';

  @override
  String get exRepRecords => 'Рекорды по повторам';

  @override
  String get exRepRecordsHint =>
      'Самый большой вес для каждого числа повторов. Подход засчитывается для своего числа повторов и для всех меньших.';

  @override
  String exRepRecordFrom(int reps) {
    return 'из $reps повт.';
  }

  @override
  String get histDoAgain => 'Повторить';

  @override
  String get workoutNoteAdd => 'Добавить заметку к тренировке';

  @override
  String get workoutNoteTitle => 'Заметка к тренировке';

  @override
  String get workoutNoteHint => 'Как прошло, что изменить в следующий раз';

  @override
  String get workoutNoteSave => 'Сохранить заметку';

  @override
  String get rtRoutineNote => 'Заметка к шаблону';

  @override
  String get rtRoutineNoteHint =>
      'Видна вверху каждой тренировки по этому шаблону';

  @override
  String get coachClientsRow => 'Клиенты';

  @override
  String coachClientsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count клиента',
      many: '$count клиентов',
      few: '$count клиента',
      one: '$count клиент',
      zero: 'Клиентов пока нет',
    );
    return '$_temp0';
  }

  @override
  String get coachClientsTitle => 'Клиенты';

  @override
  String get coachClientsEmpty =>
      'Клиентов пока нет. Отправьте ссылку-приглашение из раздела для тренеров на сайте.';

  @override
  String get coachOffline =>
      'Нужна связь. Показано то, что загружено в прошлый раз.';

  @override
  String get coachOfflineEmpty =>
      'Нужна связь. Клиенты загружаются с сервера вашего аккаунта.';

  @override
  String get coachActivity => 'Активность';

  @override
  String get coachActivityEmpty => 'За последние 14 дней ничего.';

  @override
  String coachFeedFinished(String client, String title) {
    return '$client: сделано «$title»';
  }

  @override
  String coachFeedMissed(String client, String title) {
    return '$client: пропущено «$title»';
  }

  @override
  String get coachFeedMissedSession => 'запланированное занятие';

  @override
  String coachRecords(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count рекорда',
      many: '$count рекордов',
      few: '$count рекорда',
      one: '$count рекорд',
    );
    return '$_temp0';
  }

  @override
  String coachLastWorkout(String title, String when) {
    return 'Последняя: $title, $when';
  }

  @override
  String get coachNoWorkoutYet => 'Тренировок пока нет';

  @override
  String coachWeekDone(int done, int planned) {
    return 'На этой неделе сделано $done из $planned';
  }

  @override
  String coachWeekDoneUnplanned(int done) {
    String _temp0 = intl.Intl.pluralLogic(
      done,
      locale: localeName,
      other: '$done тренировки на этой неделе',
      many: '$done тренировок на этой неделе',
      few: '$done тренировки на этой неделе',
      one: '$done тренировка на этой неделе',
      zero: 'На этой неделе ничего',
    );
    return '$_temp0';
  }

  @override
  String coachProgramWeek(String name, int week, int weeks) {
    return '$name · неделя $week из $weeks';
  }

  @override
  String coachProgramWeekOpen(String name, int week) {
    return '$name · неделя $week';
  }

  @override
  String get coachProgramPaused => 'На паузе';

  @override
  String get coachProgramEndsSoon => 'Скоро закончится';

  @override
  String get coachNoProgram => 'Программы сейчас нет';

  @override
  String get clientThisWeek => 'Эта неделя';

  @override
  String get clientRecentWorkouts => 'Недавние тренировки';

  @override
  String get clientNoRecentWorkouts =>
      'За последние пять недель законченных тренировок нет.';

  @override
  String get clientWorkoutOpen => 'Не закончена';

  @override
  String get clientDayMissed => 'Пропущено';

  @override
  String get clientNoteUnread => 'Ещё не прочитано';

  @override
  String get clientAddDayNote => 'Добавить заметку';

  @override
  String get clientPrivateNotes => 'Личные заметки';

  @override
  String get clientPrivateNotesHint => 'Их видите только вы.';

  @override
  String get clientAddPrivateNote => 'Добавить личную заметку';

  @override
  String get clientNoPrivateNotes => 'Личных заметок пока нет.';

  @override
  String dayNoteEditorTitle(String day) {
    return 'Заметка на $day';
  }

  @override
  String dayNoteEditorHint(String client) {
    return 'Что $client нужно знать на этот день?';
  }

  @override
  String get dayNoteDelete => 'Удалить заметку';

  @override
  String get privateNoteEditorTitle => 'Личная заметка';

  @override
  String get privateNoteEditorHint => 'Эту заметку видите только вы';

  @override
  String get privateNoteDelete => 'Удалить заметку';

  @override
  String get coachSaveFailed =>
      'Не сохранено. Проверьте связь и попробуйте снова.';

  @override
  String get clientEnd => 'Прекратить работу';

  @override
  String clientEndTitle(String name) {
    return '$name: прекратить работу?';
  }

  @override
  String get clientEndBody =>
      'План и тренировки останутся у клиента. Вы больше не будете их видеть и менять план, а клиент получит уведомление.';

  @override
  String clientEnded(String name) {
    return '$name: вы больше не тренер';
  }

  @override
  String get clientWorkout => 'Тренировка';

  @override
  String get clientExercise => 'Упражнение';

  @override
  String get clientExerciseSkipped => 'Пропущено';

  @override
  String clientExercises(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count упражнения',
      many: '$count упражнений',
      few: '$count упражнения',
      one: '$count упражнение',
      zero: 'Нет упражнений',
    );
    return '$_temp0';
  }

  @override
  String get clientNoExercises => 'Нет упражнений';

  @override
  String get clientNoSets => 'Подходов не записано';

  @override
  String clientSets(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count подхода',
      many: '$count подходов',
      few: '$count подхода',
      one: '$count подход',
      zero: 'Нет подходов',
    );
    return '$_temp0';
  }

  @override
  String clientWorkSets(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count рабочего подхода',
      many: '$count рабочих подходов',
      few: '$count рабочих подхода',
      one: '$count рабочий подход',
    );
    return '$_temp0';
  }

  @override
  String clientSetRir(String rir) {
    return 'RIR $rir';
  }

  @override
  String get clientRecordHeaviest => 'Самый большой вес';

  @override
  String get clientRecordOneRepMax => 'Лучший расчётный 1ПМ';

  @override
  String get clientRecordReps => 'Больше всего повторов';

  @override
  String get clientRecordVolume => 'Лучший объём за тренировку';

  @override
  String get clientRecordTime => 'Самое долгое время';

  @override
  String get clientRecordDistance => 'Самое большое расстояние';

  @override
  String get clientMonth => 'Месяц';

  @override
  String get clientMonthBack => 'Предыдущий месяц';

  @override
  String get clientMonthNext => 'Следующий месяц';

  @override
  String get clientLegendDone => 'Готово';

  @override
  String get clientLegendNote => 'Заметка';

  @override
  String get clientPlanSession => 'Запланировать занятие';

  @override
  String get clientPlanTitle => 'План';

  @override
  String clientPlanOf(String name) {
    return 'План: $name';
  }

  @override
  String get clientPlanLoading => 'Программы и шаблоны';

  @override
  String clientPlanCounts(int programs, int routines) {
    String _temp0 = intl.Intl.pluralLogic(
      programs,
      locale: localeName,
      other: '$programs программы',
      many: '$programs программ',
      few: '$programs программы',
      one: '$programs программа',
      zero: 'Нет программ',
    );
    String _temp1 = intl.Intl.pluralLogic(
      routines,
      locale: localeName,
      other: '$routines шаблона',
      many: '$routines шаблонов',
      few: '$routines шаблона',
      one: '$routines шаблон',
      zero: 'нет шаблонов',
    );
    return '$_temp0 · $_temp1';
  }

  @override
  String clientFollowing(String program) {
    return 'Занимается по «$program»';
  }

  @override
  String get clientFollowingNow => 'Текущая';

  @override
  String get clientPrograms => 'Программы';

  @override
  String get clientRoutines => 'Шаблоны';

  @override
  String get clientNoPrograms => 'Нет программ';

  @override
  String get clientNoRoutines => 'Нет шаблонов';

  @override
  String get clientFolderEmpty => 'В этой папке нет шаблонов';

  @override
  String clientProgramShape(int weeks, int days) {
    String _temp0 = intl.Intl.pluralLogic(
      weeks,
      locale: localeName,
      other: '$weeks недели',
      many: '$weeks недель',
      few: '$weeks недели',
      one: '$weeks неделя',
      zero: 'Недели не заданы',
    );
    String _temp1 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days дня',
      many: '$days дней',
      few: '$days дня',
      one: '$days день',
    );
    return '$_temp0 · $_temp1';
  }

  @override
  String get clientPlanEditHint =>
      'Чтобы изменить содержимое программы или шаблона, измените свою копию и выдайте её снова. Копия клиента обновится, а не удвоится.';

  @override
  String get clientRemove => 'Убрать из плана';

  @override
  String clientRemoveTitle(String name) {
    return '$name: удалить клиента?';
  }

  @override
  String get clientRemoveBody =>
      'Исчезнет из плана клиента. Сделанные по нему тренировки останутся.';

  @override
  String clientRemoved(String name) {
    return '$name: клиент удалён';
  }

  @override
  String get clientRunTitle => 'Программа';

  @override
  String clientRunCycle(int cycle) {
    return 'Цикл $cycle';
  }

  @override
  String clientRunStarted(String day) {
    return 'начало $day';
  }

  @override
  String clientRunStarts(String day) {
    return 'начнётся $day';
  }

  @override
  String get clientRunPaused => 'на паузе';

  @override
  String get clientRunPause => 'Пауза';

  @override
  String get clientRunResume => 'Продолжить';

  @override
  String get clientRunStop => 'Остановить';

  @override
  String get clientRunPausedDone => 'Программа на паузе';

  @override
  String get clientRunResumed => 'Программа возобновлена';

  @override
  String get clientRunStopped => 'Программа остановлена';

  @override
  String get clientRunStartTitle => 'Начать программу';

  @override
  String get clientRunSwitchTitle => 'Перейти на другую программу';

  @override
  String get clientRunProgram => 'Программа';

  @override
  String get clientRunStartsOn => 'Начало';

  @override
  String get clientRunRestart => 'С недели 1';

  @override
  String get clientRunStart => 'Начать';

  @override
  String get clientRunSwitch => 'Переключить';

  @override
  String get clientRunStartedDone => 'Программа начата';

  @override
  String get coachAccept => 'Принять';

  @override
  String get coachDecline => 'Отклонить';

  @override
  String get coachAccepted => 'Запрос принят';

  @override
  String get coachDeclined => 'Запрос отклонён';

  @override
  String get coachWithdraw => 'Отозвать';

  @override
  String get coachWithdrawn => 'Запрос отозван';

  @override
  String get coachRequestsIncoming => 'Запросы вам';

  @override
  String get coachRequestsSent => 'Отправленные вами запросы';

  @override
  String coachRequestFrom(String coach) {
    return '$coach хочет вас тренировать';
  }

  @override
  String coachRequestTo(String client) {
    return '$client: ждём ответа';
  }

  @override
  String get coachRequestExists =>
      'С этим участником уже есть запрос или связь';

  @override
  String get coachRequestGone => 'На этот запрос уже ответили';

  @override
  String get coachCycle => 'Вы уже тренируете этого человека';

  @override
  String get coachMemberNotFound => 'Участника с таким ID нет';

  @override
  String get coachMemberInvalid => 'Это не ID участника';

  @override
  String get coachMemberSelf => 'Это ваш собственный ID';

  @override
  String get coachMemberHasCoach => 'У этого участника уже есть тренер';

  @override
  String get coachOfflineChange => 'Нужна связь. Ничего не изменено.';

  @override
  String get coachGivePlan => 'Выдать план';

  @override
  String get coachInvite => 'Пригласить';

  @override
  String get coachInviteLink => 'Ссылка-приглашение';

  @override
  String get coachInviteLinkHint =>
      'Покажите QR-код или отправьте ссылку. Кто откроет её, войдя в аккаунт, и подтвердит, станет вашим клиентом.';

  @override
  String get coachInviteMake => 'Создать ссылку-приглашение';

  @override
  String get coachInvitesOpen => 'Активные ссылки';

  @override
  String coachInviteDates(String made, String ends) {
    return 'Создана $made · до $ends';
  }

  @override
  String get coachInviteRevoke => 'Отозвать';

  @override
  String get coachInviteRevoked => 'Ссылка отозвана';

  @override
  String get coachInviteMember => 'По ID участника';

  @override
  String get coachInviteMemberHint =>
      'Попросите у клиента ID участника из его профиля. На запрос он ответит в приложении или на сайте.';

  @override
  String get coachInviteSend => 'Отправить запрос';

  @override
  String get coachInviteSent => 'Запрос отправлен';

  @override
  String get coachInviteSheetTitle => 'Ваша ссылка-приглашение';

  @override
  String coachInviteSheetBody(String day) {
    return 'Сработает один раз, до $day.';
  }

  @override
  String get coachInviteQr => 'QR-код ссылки-приглашения';

  @override
  String get coachNotifications => 'Уведомления';

  @override
  String get coachNotificationsEmpty => 'Пока ничего';

  @override
  String get coachReadAll => 'Отметить всё прочитанным';

  @override
  String coachUnread(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count непрочитанного',
      many: '$count непрочитанных',
      few: '$count непрочитанных',
      one: '$count непрочитанное',
    );
    return '$_temp0';
  }

  @override
  String get coachSomeone => 'Кто-то';

  @override
  String coachNoteRequest(String who) {
    return '$who: запрос на работу с вами';
  }

  @override
  String coachNoteJoined(String who) {
    return '$who – ваш новый клиент';
  }

  @override
  String coachNoteDeclined(String who) {
    return '$who: ваш запрос отклонён';
  }

  @override
  String coachNoteCoachEnded(String who) {
    return '$who: работа с тренером прекращена';
  }

  @override
  String coachNoteLeft(String who) {
    return '$who: связь с тренером прекращена';
  }

  @override
  String coachNoteFinished(String who, String title) {
    return '$who: сделано «$title»';
  }

  @override
  String coachNoteFinishedRecords(String who, String title, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count рекорда',
      many: '$count рекордов',
      few: '$count рекорда',
      one: '$count рекорд',
    );
    return '$who: сделано «$title», $_temp0';
  }

  @override
  String get coachNoteAWorkout => 'тренировка';

  @override
  String get coachNoteOther => 'Новости по работе с тренером';

  @override
  String coachPlannedOn(String day) {
    return 'Запланировано на $day';
  }

  @override
  String get giveWhat => 'Что';

  @override
  String get giveTo => 'Кому';

  @override
  String get giveProgram => 'Программа';

  @override
  String get giveRoutines => 'Шаблоны';

  @override
  String get giveFolder => 'Папка';

  @override
  String get giveNoPrograms => 'У вас пока нет своих программ';

  @override
  String get giveNoRoutines => 'У вас пока нет шаблонов';

  @override
  String get giveNoFolders => 'У вас пока нет папок';

  @override
  String get giveAgainHint =>
      'Каждый клиент получает свою копию. Если выдать то же снова, она обновится.';

  @override
  String giveToClients(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Выдать $count клиента',
      many: 'Выдать $count клиентам',
      few: 'Выдать $count клиентам',
      one: 'Выдать $count клиенту',
      zero: 'Выберите клиентов',
    );
    return '$_temp0';
  }

  @override
  String giveDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Выдано $count клиента',
      many: 'Выдано $count клиентам',
      few: 'Выдано $count клиентам',
      one: 'Выдано $count клиенту',
    );
    return '$_temp0';
  }

  @override
  String givePrograms(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count программы',
      many: '$count программ',
      few: '$count программы',
      one: '$count программа',
    );
    return '$_temp0';
  }

  @override
  String giveRoutinesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count шаблона',
      many: '$count шаблонов',
      few: '$count шаблона',
      one: '$count шаблон',
    );
    return '$_temp0';
  }

  @override
  String giveFolders(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count папки',
      many: '$count папок',
      few: '$count папки',
      one: '$count папка',
    );
    return '$_temp0';
  }

  @override
  String get giveClose => 'Готово';

  @override
  String plannedSheetTitle(String day) {
    return 'План на $day';
  }

  @override
  String get plannedStrength => 'Силовая';

  @override
  String get plannedCardio => 'Кардио';

  @override
  String get plannedRoutine => 'Шаблон';

  @override
  String get plannedNoRoutines =>
      'У клиента нет шаблонов. Выдайте шаблон или назовите занятие ниже.';

  @override
  String get plannedCardioType => 'Тип';

  @override
  String get plannedTitle => 'Название';

  @override
  String get plannedMinutes => 'Минуты';

  @override
  String get plannedRemove => 'Убрать занятие';

  @override
  String get plannedRemoveTitle => 'Убрать это занятие?';

  @override
  String get plannedRemoveBody =>
      'Исчезнет из недели клиента. Сделанные по нему тренировки останутся.';

  @override
  String get plannedRemoved => 'Занятие убрано';

  @override
  String get plannedSaved => 'Занятие сохранено';

  @override
  String skipLeftoverTitleOne(String unit, String day, int week) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'Цикл',
      'other': 'Неделя',
    });
    return '$_temp0 $week: остался $day';
  }

  @override
  String skipLeftoverTitleMany(String unit, int week, int count) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'Цикл',
      'other': 'Неделя',
    });
    return '$_temp0 $week: осталось дней – $count';
  }

  @override
  String skipLeftoverBody(String unit, String days, int next) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'цикл',
      'other': 'неделя',
    });
    return 'Началась новая неделя. Сделайте сейчас $days или начните: $_temp0 $next.';
  }

  @override
  String skipLeftoverBodyEnd(String days) {
    return 'Началась новая неделя. Сделайте сейчас $days или закончите программу на этом.';
  }

  @override
  String skipLeftoverDo(String day) {
    return 'Сделать $day';
  }

  @override
  String skipLeftoverStart(String unit, int week) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'цикл',
      'other': 'неделя',
    });
    return 'Начать: $_temp0 $week';
  }

  @override
  String get skipLeftoverFinish => 'Закончить программу';

  @override
  String get skipLeftoverLater => 'Позже';

  @override
  String skipNoticeNext(String unit, String days, String day, int week) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'цикл',
      'other': 'неделя',
    });
    return 'Пропущено: $days. Дальше: $_temp0 $week · $day';
  }

  @override
  String skipNoticeEnd(String days) {
    return 'Пропущено: $days. Программа завершена.';
  }

  @override
  String skipNoticeAutoNext(String unit, String days, String day, int week) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'цикл',
      'other': 'неделя',
    });
    return 'Началась новая неделя, пропущено: $days. Дальше: $_temp0 $week · $day';
  }

  @override
  String skipNoticeAutoEnd(String days) {
    return 'Началась новая неделя, пропущено: $days. Программа завершена.';
  }

  @override
  String skipNoticeCarriedOn(String unit, String day, int week) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'Цикл',
      'other': 'Неделя',
    });
    return '$_temp0 $week продолжается: $day.';
  }

  @override
  String get skipButton => 'Пропустить';

  @override
  String skipSheetTitle(String day) {
    return 'Пропустить $day?';
  }

  @override
  String get skipThisDay => 'Пропустить этот день';

  @override
  String skipRestOfWeek(String unit, int week) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'цикл',
      'other': 'неделя',
    });
    return 'Пропустить остаток: $_temp0 $week';
  }

  @override
  String skipNextIs(String unit, String day, int week) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'цикл',
      'other': 'неделя',
    });
    return 'Дальше: $_temp0 $week · $day';
  }

  @override
  String get skipEndsProgram => 'На этом программа закончится';

  @override
  String get skipDoAnyway => 'Всё-таки сделать';

  @override
  String get daySkipped => 'Пропущено';

  @override
  String skipAnywayNotice(String day) {
    return '$day снова следующий.';
  }

  @override
  String skipWeekSkipped(int count) {
    return 'пропущено: $count';
  }

  @override
  String get settingsWeekLeftover => 'Если неделя кончилась, а дни остались';

  @override
  String get settingsWeekLeftoverAsk => 'Спросить меня';

  @override
  String get settingsWeekLeftoverAskHint =>
      '«Сегодня» спросит, доделать оставшиеся дни или начать следующую неделю.';

  @override
  String get settingsWeekLeftoverCarryOn => 'Продолжать';

  @override
  String get settingsWeekLeftoverCarryOnHint =>
      'Продолжать с того же места: сначала оставшиеся дни, что бы ни говорил календарь.';

  @override
  String get settingsWeekLeftoverNextWeek => 'Следующая неделя';

  @override
  String get settingsWeekLeftoverNextWeekHint =>
      'Начинать следующую неделю: с её началом оставшиеся дни пропускаются.';

  @override
  String coachProgramStarts(String name, String day) {
    return '$name · начнётся $day';
  }

  @override
  String coachFeedSkipped(String name, int week, String day, String program) {
    return '$name: пропуск, неделя $week · $day, «$program»';
  }

  @override
  String cardioPlanZone(String amount, int zone) {
    return '$amount в зоне $zone';
  }

  @override
  String cardioPlanZones(String amount, int from, int to) {
    return '$amount в зонах $from–$to';
  }

  @override
  String cardioBlocksDone(int done, int total) {
    return 'Блоки: $done из $total';
  }

  @override
  String cardioBlocksShort(int done, int total) {
    return '$done/$total блоков';
  }

  @override
  String cardioRoundsDone(int done, int total) {
    return 'Раунды: $done из $total';
  }

  @override
  String cardioTimeOf(String done, String total) {
    return '$done из $total';
  }

  @override
  String get summaryIntervals => 'Интервалы';

  @override
  String get summaryBlocks => 'Блоки';

  @override
  String get summaryAvgHeart => 'Средний пульс';

  @override
  String get phaseNotRun => 'Не выполнено';

  @override
  String phaseEditTitle(String phase, String planned) {
    return '$phase · план $planned';
  }

  @override
  String get phaseHeartField => 'уд/мин';

  @override
  String get phaseSave => 'Сохранить';

  @override
  String cardioBlockOf(int block, int blocks) {
    return 'Блок $block из $blocks';
  }

  @override
  String get cardioEndSession => 'Закончить занятие';

  @override
  String get cardioSkipSession => 'Пропустить занятие';

  @override
  String cardioIntervalsDone(int done, int total) {
    return 'Интервалы · раунды $done из $total';
  }

  @override
  String get phaseClear => 'Очистить';

  @override
  String get settingsLanguage => 'Язык';

  @override
  String get settingsLanguagePhone => 'Как на телефоне';

  @override
  String get obLanguageTitle => 'Какой язык вы хотите?';

  @override
  String get obLanguageHint => 'Его можно изменить позже в профиле.';

  @override
  String get unitKg => 'кг';

  @override
  String get unitLb => 'фунты';

  @override
  String get unitKm => 'км';

  @override
  String get unitMi => 'ми';

  @override
  String unitMeters(String count) {
    return '$count м';
  }

  @override
  String listAnd(String first, String last) {
    return '$first и $last';
  }

  @override
  String heartRateBelow(String bpm) {
    return '<$bpm уд/мин';
  }

  @override
  String heartRateFrom(String bpm) {
    return '$bpm+ уд/мин';
  }

  @override
  String get heartRateStrap => 'Датчик';

  @override
  String get bandYellow => 'Жёлтая';

  @override
  String get bandOrange => 'Оранжевая';

  @override
  String get bandRed => 'Красная';

  @override
  String get bandPink => 'Розовая';

  @override
  String get bandPurple => 'Фиолетовая';

  @override
  String get bandBlue => 'Синяя';

  @override
  String get bandGreen => 'Зелёная';

  @override
  String get bandBrown => 'Коричневая';

  @override
  String get bandBlack => 'Чёрная';

  @override
  String get bandGrey => 'Серая';

  @override
  String get bandOther => 'Лента';

  @override
  String get eqDumbbell => 'Гантели';

  @override
  String get eqAdjustableDumbbells => 'Регулируемые гантели';

  @override
  String get eqDumbbellHandles => 'Разборные гантели';

  @override
  String get eqBarbell => 'Штанга';

  @override
  String get eqEzBar => 'EZ-гриф';

  @override
  String get eqTrapBar => 'Трэп-гриф';

  @override
  String get eqSafetySquatBar => 'Гриф для приседаний (SSB)';

  @override
  String get eqFixedBarbells => 'Штанги с фиксированным весом';

  @override
  String get eqWeightPlates => 'Блины';

  @override
  String get eqKettlebell => 'Гири';

  @override
  String get eqMedicineBall => 'Медбол';

  @override
  String get eqSlamBall => 'Слэмбол';

  @override
  String get eqSandbag => 'Сэндбэг';

  @override
  String get eqWeightVest => 'Жилет с отягощением';

  @override
  String get eqDipBelt => 'Пояс для отягощений';

  @override
  String get eqAnkleWeights => 'Утяжелители для ног';

  @override
  String get eqFlatBench => 'Горизонтальная скамья';

  @override
  String get eqAdjustableBench => 'Регулируемая скамья';

  @override
  String get eqInclineBench => 'Наклонная скамья';

  @override
  String get eqDeclineBench => 'Скамья с обратным наклоном';

  @override
  String get eqBenchPressStation => 'Скамья для жима лёжа';

  @override
  String get eqPreacherBench => 'Скамья Скотта';

  @override
  String get eqSquatRack => 'Стойка для приседаний';

  @override
  String get eqPowerRack => 'Силовая рама';

  @override
  String get eqSmithMachine => 'Машина Смита';

  @override
  String get eqPullUpBar => 'Турник';

  @override
  String get eqDipStation => 'Брусья';

  @override
  String get eqCaptainsChair => 'Стойка для подъёма ног';

  @override
  String get eqRomanChair => 'Скамья для гиперэкстензии';

  @override
  String get eqGluteHamDeveloper => 'Тренажёр GHD';

  @override
  String get eqLandmine => 'Лэндмайн';

  @override
  String get eqPlyoBox => 'Плиобокс';

  @override
  String get eqStepPlatform => 'Степ-платформа';

  @override
  String get eqDualCable => 'Двойной регулируемый блок';

  @override
  String get eqCableCrossover => 'Кроссовер';

  @override
  String get eqSingleCable => 'Одинарный блок';

  @override
  String get eqLatPulldown => 'Верхний блок';

  @override
  String get eqSeatedCableRow => 'Горизонтальный блок';

  @override
  String get eqRopeAttachment => 'Канатная рукоять';

  @override
  String get eqStraightBarAttachment => 'Прямая рукоять';

  @override
  String get eqVBarAttachment => 'V-рукоять';

  @override
  String get eqLatBarAttachment => 'Широкая рукоять';

  @override
  String get eqDHandles => 'D-рукояти';

  @override
  String get eqAnkleStrap => 'Манжета на лодыжку';

  @override
  String get eqLegPress => 'Жим ногами';

  @override
  String get eqHackSquat => 'Гакк-присед';

  @override
  String get eqPendulumSquat => 'Маятниковый присед';

  @override
  String get eqBeltSquat => 'Присед с поясом';

  @override
  String get eqLegExtension => 'Разгибание ног';

  @override
  String get eqSeatedLegCurl => 'Сгибание ног сидя';

  @override
  String get eqLyingLegCurl => 'Сгибание ног лёжа';

  @override
  String get eqStandingLegCurl => 'Сгибание ног стоя';

  @override
  String get eqHipAbductor => 'Разведение ног';

  @override
  String get eqHipAdductor => 'Сведение ног';

  @override
  String get eqHipThrustMachine => 'Тренажёр для ягодичного моста';

  @override
  String get eqGluteKickback => 'Отведение ноги назад';

  @override
  String get eqStandingCalfRaise => 'Подъём на носки стоя';

  @override
  String get eqSeatedCalfRaise => 'Подъём на носки сидя';

  @override
  String get eqChestPress => 'Жим от груди';

  @override
  String get eqInclineChestPress => 'Жим от груди под наклоном';

  @override
  String get eqPecDeck => 'Бабочка / обратная бабочка';

  @override
  String get eqShoulderPress => 'Жим на плечи';

  @override
  String get eqLateralRaiseMachine => 'Махи в стороны (тренажёр)';

  @override
  String get eqRowMachine => 'Тяга с упором грудью';

  @override
  String get eqTBarRow => 'Тяга Т-грифа';

  @override
  String get eqPulldownMachine => 'Рычажная вертикальная тяга';

  @override
  String get eqPulloverMachine => 'Пуловер (тренажёр)';

  @override
  String get eqAssistedPullUp => 'Гравитрон';

  @override
  String get eqBicepCurlMachine => 'Сгибание на бицепс (тренажёр)';

  @override
  String get eqTricepsMachine => 'Трицепс / брусья (тренажёр)';

  @override
  String get eqBackExtension => 'Разгибание спины (тренажёр)';

  @override
  String get eqReverseHyper => 'Обратная гиперэкстензия';

  @override
  String get eqAbCrunchMachine => 'Скручивания (тренажёр)';

  @override
  String get eqRotaryTorso => 'Повороты корпуса (тренажёр)';

  @override
  String get eqResistanceBands => 'Резиновые ленты';

  @override
  String get eqLoopBands => 'Мини-ленты';

  @override
  String get eqPullUpBands => 'Петли для подтягиваний';

  @override
  String get eqSuspensionTrainer => 'Подвесные петли';

  @override
  String get eqRings => 'Гимнастические кольца';

  @override
  String get eqTreadmill => 'Беговая дорожка';

  @override
  String get eqRowingMachine => 'Гребной тренажёр';

  @override
  String get eqStationaryBike => 'Велотренажёр';

  @override
  String get eqRecumbentBike => 'Горизонтальный велотренажёр';

  @override
  String get eqSpinBike => 'Спин-байк';

  @override
  String get eqAirBike => 'Аэробайк';

  @override
  String get eqElliptical => 'Эллипсоид';

  @override
  String get eqStairClimber => 'Степпер';

  @override
  String get eqSkiErg => 'Лыжный тренажёр';

  @override
  String get eqArmErgometer => 'Ручной эргометр';

  @override
  String get eqJumpRope => 'Скакалка';

  @override
  String get eqPool => 'Бассейн';

  @override
  String get eqAbWheel => 'Ролик для пресса';

  @override
  String get eqStabilityBall => 'Фитбол';

  @override
  String get eqBosu => 'Босу';

  @override
  String get eqFoamRoller => 'Массажный ролик';

  @override
  String get eqExerciseMat => 'Коврик';

  @override
  String get eqSled => 'Сани';

  @override
  String get eqBattleRopes => 'Боевые канаты';

  @override
  String get eqClimbingRope => 'Канат для лазания';

  @override
  String get eqStretchingStrap => 'Ремень для растяжки';

  @override
  String get eqParallettes => 'Параллетсы';

  @override
  String get eqHandGripper => 'Кистевой эспандер';

  @override
  String get eqWristRoller => 'Ролик для предплечий';

  @override
  String get eqTire => 'Покрышка';

  @override
  String get eqSledgehammer => 'Кувалда';

  @override
  String get permCamera =>
      'Снимать фото прогресса и фото ваших собственных упражнений. Они остаются на этом iPhone и никогда не загружаются.';

  @override
  String get permPhotos =>
      'Выбирать фото прогресса и фото ваших собственных упражнений. Они остаются на этом iPhone и никогда не загружаются.';

  @override
  String get permHealthRead =>
      'Читать вес тела, процент жира и безжировую массу, чтобы показывать их тренд (хранится на этом iPhone), импортировать тренировки из других приложений с их пульсом, а также читать сон, пульс, вариабельность пульса, частоту дыхания, кислород в крови, температуру запястья, шаги, активные калории и VO2 max, чтобы оценивать ваш сон и восстановление. Если вы войдёте в аккаунт, импортированные тренировки синхронизируются с ним; данные сна, сердца и активности — только если вы это включите.';

  @override
  String get permHealthWrite =>
      'Сохранять в Apple Health законченные тренировки, с маршрутом занятия, записанного по GPS, вес тела и процент жира.';

  @override
  String get permLocation =>
      'Измерять расстояние и рисовать маршрут бега, прогулки, поездки или похода, который вы решили записать по GPS. Местоположение читается, только пока идёт эта запись. Маршрут не отправляется на наш сервер; его можно сохранить в Apple Health.';

  @override
  String get permLocationAlways =>
      'Sore Today никогда не запрашивает местоположение постоянно. Приложение читает его, только пока записывается занятие, которое вы решили отслеживать по GPS, в том числе с заблокированным экраном.';

  @override
  String get permBluetooth =>
      'Читать пульс с нагрудного датчика или датчика на руке во время тренировок.';

  @override
  String get permWatchHealthRead => 'Показывать ваш пульс во время тренировки.';

  @override
  String get permWatchHealthWrite =>
      'Сохранять в Apple Health ваши тренировки с пульсом, калориями, расстоянием и маршрутами.';

  @override
  String get permWatchLocation =>
      'Записывать маршрут, расстояние и темп бега, поездок, походов и заплывов на улице.';

  @override
  String get healthPrivacyTitle =>
      'Как Sore Today использует данные о здоровье';

  @override
  String get healthPrivacyReads =>
      'Приложение читает сон, пульс, пульс в покое, вариабельность пульса, дыхание, кислород в крови, температуру кожи, шаги, активные калории, VO2 max, вес тела, процент жира, безжировую массу и тренировки других приложений, чтобы показывать вашу готовность, восстановление, тело и тренировки.';

  @override
  String get healthPrivacyWrites =>
      'Оно записывает законченные вами тренировки с расстоянием и маршрутом, а также вес тела и процент жира, которые вы вводите.';

  @override
  String get healthPrivacyAccount =>
      'Без аккаунта всё это остаётся на этом телефоне. С аккаунтом тренировки других приложений синхронизируются вместе с вашими, а данные сна, сердца и активности — только если вы включите «Синхронизировать данные о здоровье». Вес тела, процент жира и безжировая масса, прочитанные из Health Connect, никогда не покидают этот телефон.';

  @override
  String get healthPrivacyNever =>
      'Эти данные никогда не продаются и не используются для рекламы.';

  @override
  String get healthPrivacyOpen => 'Читать политику конфиденциальности';

  @override
  String get healthPrivacyClose => 'Закрыть';

  @override
  String get waWarmupsDone => 'Разминка сделана';

  @override
  String get waSkipSet => 'Пропустить подход';

  @override
  String get waAddSet => 'Добавить подход';

  @override
  String get waChangeExercise => 'Сменить упражнение';

  @override
  String get waSkipExercise => 'Пропустить упражнение';

  @override
  String get waCompleteExercise => 'Завершить упражнение';

  @override
  String get waEffort => 'Усилие';

  @override
  String get waEndWorkout => 'Закончить тренировку';

  @override
  String get waNotes => 'Заметки';

  @override
  String get waMoreOnIphone => 'Больше на iPhone';

  @override
  String get waChange => 'Изменить';

  @override
  String get waRepsInReserve => 'Повторы в запасе';

  @override
  String get waDone => 'Готово';

  @override
  String get waSaved => 'Сохранено';

  @override
  String waSavedKm(String km) {
    return 'Сохранено · $km км';
  }

  @override
  String waStartingNow(String name) {
    return '$name: старт';
  }

  @override
  String waNextIn(String phase) {
    return '$phase через';
  }

  @override
  String get waAboveRange => 'Выше диапазона · сбавьте';

  @override
  String get waBelowRange => 'Ниже диапазона · прибавьте';

  @override
  String waAboveZone(String zone) {
    return 'Выше зоны $zone · сбавьте';
  }

  @override
  String waBelowZone(String zone) {
    return 'Ниже зоны $zone · прибавьте';
  }

  @override
  String get waGoalReached => 'Цель достигнута · дальше или конец';

  @override
  String get waPausedOnIphone => 'Пауза на iPhone';

  @override
  String get waResumed => 'Продолжаем';

  @override
  String get waPaused => 'На паузе';

  @override
  String waOf(String index, String count) {
    return '$index из $count';
  }

  @override
  String get waStillGoing => 'Ещё тренируетесь?';

  @override
  String get waNothingLogged => 'Давно ничего не записано.';

  @override
  String get waIphoneUnreachable => 'iPhone недоступен.';

  @override
  String get waKeepGoing => 'Продолжить';

  @override
  String get waStopOnWatch => 'Закончить на часах';

  @override
  String get waStopSavesNothing =>
      'При завершении на часах в «Здоровье» ничего не сохранится.';

  @override
  String get waNotConnected => 'iPhone не подключён';

  @override
  String get waNotConnectedKept =>
      'iPhone не подключён. Подходы хранятся на часах.';

  @override
  String waZone(String zone) {
    return 'Зона $zone';
  }

  @override
  String waZoneShort(String zone) {
    return 'Z$zone';
  }

  @override
  String get waInRange => 'В диапазоне';

  @override
  String get waBelow => 'Ниже · прибавьте';

  @override
  String get waAbove => 'Выше · сбавьте';

  @override
  String get waSuggestedSame => 'Совет · как в прошлый раз';

  @override
  String get waSuggestedOnly => 'Совет · прошлого раза нет';

  @override
  String get waSuggested => 'Совет';

  @override
  String get waLastTime => 'Прошлый раз';

  @override
  String get waEnteredOnPhone => 'Введено на телефоне';

  @override
  String get waEnteredOther => 'Другое';

  @override
  String get waEnteredShowOthers =>
      'Введено на телефоне. Показать совет и прошлый раз';

  @override
  String get waUsePhone => 'Взять с телефона';

  @override
  String get waExercises => 'Упражнения';

  @override
  String waLast(String values) {
    return 'Было $values';
  }

  @override
  String get waElapsed => 'Прошло';

  @override
  String get waVolume => 'Объём';

  @override
  String get waSets => 'Подходы';

  @override
  String get waHeartRate => 'Пульс';

  @override
  String waHeartRateFrom(String source) {
    return 'Пульс · $source';
  }

  @override
  String get waBackToSet => 'К подходу';

  @override
  String get waReps => 'Повторы';

  @override
  String get waWeight => 'Вес';

  @override
  String get waLoad => 'Нагрузка';

  @override
  String get waStopAlert => 'Поверните колёсико или нажмите';

  @override
  String get waTimeInZone => 'Время в зоне';

  @override
  String get waNextSegment => 'Следующий отрезок';

  @override
  String get waLeft => 'Осталось';

  @override
  String get waDistance => 'Расстояние';

  @override
  String get waPace => 'Темп';

  @override
  String get waAvgHeartRate => 'Средний пульс';

  @override
  String get waTarget => 'Цель';

  @override
  String get waPlan => 'План';

  @override
  String get waResume => 'Продолжить';

  @override
  String get waPause => 'Пауза';

  @override
  String get waLockWater => 'Блокировка воды';

  @override
  String get waZoneAlerts => 'Сигналы зон';

  @override
  String get waEnd => 'Конец';

  @override
  String get waSkip => 'Пропустить';

  @override
  String waNextIs(String name) {
    return 'Дальше: $name';
  }

  @override
  String get waNothingNext => 'Дальше ничего · последний подход сделан';

  @override
  String get waStartingOnIphone => 'Запускаем на iPhone…';

  @override
  String get waWorkout => 'Тренировка';

  @override
  String get waOpenOnIphone => 'Открыть на iPhone';

  @override
  String get waFollow => 'Следить на часах';

  @override
  String get waStart => 'Начать';

  @override
  String get waIphoneAway => 'iPhone далеко · синхр. позже';

  @override
  String get waNeedsIphone => 'Нужен iPhone';

  @override
  String get waNoProgramDay => 'Нет дня программы для старта.';

  @override
  String get waStartOnIphone =>
      'Начните тренировку на iPhone, и она откроется здесь.';

  @override
  String get waOpenApp => 'Откройте Sore Today на iPhone.';

  @override
  String get waComesFromIphone => 'Тренировка приходит с iPhone.';

  @override
  String get waNext => 'Дальше';

  @override
  String waSetCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count подхода',
      many: '$count подходов',
      few: '$count подхода',
      one: '$count подход',
    );
    return '$_temp0';
  }

  @override
  String waExerciseCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count упражнения',
      many: '$count упражнений',
      few: '$count упражнения',
      one: '$count упражнение',
    );
    return '$_temp0';
  }

  @override
  String waSegmentCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count отрезка',
      many: '$count отрезков',
      few: '$count отрезка',
      one: '$count отрезок',
    );
    return '$_temp0';
  }

  @override
  String get waTime => 'Время';

  @override
  String get waFinishWorkout => 'Закончить тренировку';

  @override
  String get waDiscard => 'Удалить';

  @override
  String get waFinishOffline =>
      'iPhone не подключён: тренировка сохранится в «Здоровье» здесь, а iPhone получит её, когда откроется приложение.';

  @override
  String get waDiscardQuestion => 'Удалить эту тренировку?';

  @override
  String get waDiscardWorkout => 'Удалить тренировку';

  @override
  String get waKeepIt => 'Оставить';

  @override
  String get waDiscardNote =>
      'Ни в «Здоровье», ни на iPhone ничего не сохранится.';

  @override
  String get waWhere => 'Где';

  @override
  String get waPool => 'Бассейн';

  @override
  String get waOpenWater => 'Открытая вода';

  @override
  String get waOutdoor => 'На улице';

  @override
  String get waIndoor => 'В помещении';

  @override
  String get waHowDidItFeel => 'Как ощущения?';

  @override
  String get waCardioDone => 'Кардио сделано';

  @override
  String get waCardio => 'Кардио';

  @override
  String waMinutesShort(String count) {
    return '$countм';
  }

  @override
  String get waPhaseWarmup => 'Разминка';

  @override
  String get waPhaseWork => 'Работа';

  @override
  String get waPhaseRest => 'Отдых';

  @override
  String get waPhaseCooldown => 'Заминка';

  @override
  String get waPhaseSteady => 'Ровно';

  @override
  String waWeek(String week) {
    return 'Неделя $week';
  }

  @override
  String waSetNumber(String index, String count) {
    return 'Подход $index/$count';
  }

  @override
  String waWarmupNumber(String index, String count) {
    return 'Разминка $index/$count';
  }

  @override
  String waWarmupNumberShort(String index, String count) {
    return 'Р$index/$count';
  }

  @override
  String get waBodyweight => 'СВ';

  @override
  String get waTypeSet => 'Подход';

  @override
  String get waTypeWarmup => 'Разминка';

  @override
  String get waTypeDrop => 'Дроп-сет';

  @override
  String get waTypePartial => 'Частичные';

  @override
  String get waTypeHold => 'Удержание';

  @override
  String get waTypeMyoRep => 'Мио-повтор';

  @override
  String get waTypeExtra => 'Доп. подход';

  @override
  String waSetOf(String kind, String index, String count) {
    return '$kind $index из $count';
  }

  @override
  String waBpm(String bpm) {
    return '$bpm уд/мин';
  }

  @override
  String waBpmUpTo(String bpm) {
    return 'До $bpm уд/мин';
  }

  @override
  String waBpmFrom(String bpm) {
    return 'От $bpm уд/мин';
  }

  @override
  String get waTalkFull => 'Можете говорить полными предложениями';

  @override
  String get waTalkShort => 'Можете говорить короткими фразами';

  @override
  String get waTalkFew => 'Только по несколько слов';

  @override
  String get waTalkNone => 'Говорить не получается';

  @override
  String waRound(String round, String rounds) {
    return 'Раунд $round из $rounds';
  }

  @override
  String get waToday => 'Сегодня';

  @override
  String waTodayIs(String name) {
    return 'Сегодня: $name';
  }

  @override
  String get waNothingPlanned => 'Тренировка не запланирована';

  @override
  String get waWidgetAbout =>
      'Сегодняшняя тренировка или подход и отдых текущей.';

  @override
  String waRestOver(String detail) {
    return 'Отдых окончен · $detail';
  }

  @override
  String get waNotUpdating => 'Не обновляется · откройте приложение';

  @override
  String get waSwapOriginal => 'Упражнение из плана';

  @override
  String get waSwapPlanned => 'В плане';

  @override
  String get waSwapElsewhere => 'Другое оборудование';

  @override
  String get waSwapSameMuscle => 'Та же мышца';
}
