// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Chinese (`zh`).
class AppLocalizationsZh extends AppLocalizations {
  AppLocalizationsZh([String locale = 'zh']) : super(locale);

  @override
  String get appName => 'Sore Today';

  @override
  String get ppSearchHint => '按名称搜索';

  @override
  String ppCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 个计划',
    );
    return '$_temp0';
  }

  @override
  String ppShowResults(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '查看 $count 个计划',
      zero: '没有合适的计划',
    );
    return '$_temp0';
  }

  @override
  String get ppType => '类型';

  @override
  String get ppTypePrograms => '计划';

  @override
  String get ppTypeOneMuscle => '单个肌群';

  @override
  String get ppTypeRoutines => '模板';

  @override
  String get ppDays => '每周天数';

  @override
  String ppDaysOf(String days) {
    return '每周 $days 天';
  }

  @override
  String ppOr(String first, String last) {
    return '$first 或 $last';
  }

  @override
  String get ppFor => '适合谁';

  @override
  String get ppForAnyone => '所有人';

  @override
  String get ppForWomen => '女性';

  @override
  String get ppForMen => '男性';

  @override
  String get ppMadeForWomen => '适合女性';

  @override
  String get ppMadeForMen => '适合男性';

  @override
  String get ppAllLevels => '所有水平';

  @override
  String ppLevelRange(String from, String to) {
    return '$from到$to';
  }

  @override
  String get ppNothingTitle => '没有符合全部条件的计划';

  @override
  String ppNothingLeaveOut(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '去掉其中一个条件：',
    );
    return '$_temp0';
  }

  @override
  String get ppNothingMore => '换个名称，或少选几个筛选条件。';

  @override
  String get ppInRoutines => '已在你的模板中';

  @override
  String get ppFolderOwned => '你已经有这个文件夹里的模板了。再次添加会生成副本，原来的保持不变。';

  @override
  String get ppPlanOwned => '你已经有这个了。再次添加会生成副本，原来的保持不变。';

  @override
  String ppAddFolder(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '添加文件夹（$count 个模板）',
    );
    return '$_temp0';
  }

  @override
  String get ppFolderLoadFailed => '无法读取这个文件夹。';

  @override
  String get ppAddCopy => '再添加一份';

  @override
  String ppAddRoutine(String name) {
    return '添加“$name”';
  }

  @override
  String bpDaysPerWeek(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '每周 $count 天',
    );
    return '$_temp0';
  }

  @override
  String bpDaysPerWeekRange(int fewest, int most) {
    return '每周 $fewest–$most 天';
  }

  @override
  String get bpOwned => '已在你的计划中';

  @override
  String get bpOwnedNote => '你已经有这个计划了。你的副本保留了你的周、轮次和训练。';

  @override
  String get bpStart => '开始计划';

  @override
  String get bpOpen => '打开我的计划';

  @override
  String bpWeekOf(String unit, int week, String label) {
    String _temp0 = intl.Intl.selectLogic(unit, {'cycle': '周期', 'other': '周'});
    return '第 $week $_temp0 · $label';
  }

  @override
  String get bpLoadFailed => '无法读取这个计划。';

  @override
  String get weekPlanTitle => '周计划';

  @override
  String get weekThisWeek => '本周';

  @override
  String get weekEdit => '编辑计划';

  @override
  String get weekRestDay => '休息日';

  @override
  String get weekToday => '今天';

  @override
  String get weekStart => '开始';

  @override
  String weekStartRoutine(String routine) {
    return '开始“$routine”';
  }

  @override
  String get weekDone => '完成';

  @override
  String get weekDoneToday => '今天已完成';

  @override
  String weekMovedFrom(String day) {
    return '原定于$day';
  }

  @override
  String weekMovedTo(String day) {
    return '已移到$day';
  }

  @override
  String get weekMove => '移到其他日子';

  @override
  String weekMoveTitle(String routine) {
    return '把“$routine”移到';
  }

  @override
  String get weekMoveHere => '把训练移到这天';

  @override
  String get weekMoveHereTitle => '哪次训练？';

  @override
  String get weekMoveHint => '只改动本周';

  @override
  String get weekUndoMoves => '撤销本周的调整';

  @override
  String get weekPlanYourWeek => '安排你的一周';

  @override
  String get weekPlanYourWeekHint => '给每个训练日选一个模板，“今天”就知道该练什么。';

  @override
  String get weekEditorHint => '为每个训练日选一个模板，其余是休息日。在“今天”移动训练只影响本周。';

  @override
  String get weekProgramNote => '你正在按计划训练，所以“今天”显示计划里的日子。没有计划或计划暂停时，周计划会接手。';

  @override
  String weekTrainingDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '每周 $count 个训练日',
      zero: '还没有训练日',
    );
    return '$_temp0';
  }

  @override
  String get weekRoutines => '你的模板';

  @override
  String get weekNoRoutines => '先创建一个模板；周计划由你的模板组成。';

  @override
  String get bodyTitle => '体重';

  @override
  String get bodyLatest => '最近一次';

  @override
  String get bodyLog => '记录体重';

  @override
  String get bodyLogFirst => '记录你的体重';

  @override
  String get bodyLogFirstHint => '长期跟踪，朝目标前进';

  @override
  String get bodyNewTitle => '新的称重';

  @override
  String get bodyEditTitle => '编辑称重';

  @override
  String bodyWeightField(String unit) {
    return '体重（$unit）';
  }

  @override
  String get bodyDate => '日期';

  @override
  String get bodyInvalid => '请输入体重';

  @override
  String get bodyReplaces => '会替换那天的称重。';

  @override
  String get bodySave => '保存';

  @override
  String get bodyDelete => '删除称重';

  @override
  String get bodyDeleted => '已删除称重';

  @override
  String get bodyHistory => '称重记录';

  @override
  String get bodyEmpty => '还没有称重记录。';

  @override
  String get bodyChartNeedsTwo => '第二次称重后会显示图表。';

  @override
  String get bodyToday => '今天';

  @override
  String get bodyYesterday => '昨天';

  @override
  String get bodyGoalTitle => '目标体重';

  @override
  String get bodyGoalHint => '接近目标显示绿色，远离目标显示琥珀色。';

  @override
  String get bodyGoalNone => '未设目标';

  @override
  String bodyGoalIs(String weight) {
    return '目标 $weight';
  }

  @override
  String bodyGoalLeft(String amount) {
    return '还差 $amount';
  }

  @override
  String get bodyGoalReached => '已达成';

  @override
  String get bodyGoalClear => '移除目标';

  @override
  String get bodyAreaTitle => '身体';

  @override
  String get bodyTabWeight => '体重';

  @override
  String get bodyTabMeasurements => '围度';

  @override
  String get bodyTabPhotos => '照片';

  @override
  String get measureBodyFat => '体脂率';

  @override
  String get measureNeck => '颈部';

  @override
  String get measureShoulders => '肩部';

  @override
  String get measureChest => '胸部';

  @override
  String get measureWaist => '腰围';

  @override
  String get measureHips => '臀部';

  @override
  String get measureBicepsLeft => '左上臂';

  @override
  String get measureBicepsRight => '右上臂';

  @override
  String get measureForearmLeft => '左前臂';

  @override
  String get measureForearmRight => '右前臂';

  @override
  String get measureThighLeft => '左大腿';

  @override
  String get measureThighRight => '右大腿';

  @override
  String get measureCalfLeft => '左小腿';

  @override
  String get measureCalfRight => '右小腿';

  @override
  String get measureLog => '记录围度';

  @override
  String get measureNewTitle => '新的围度';

  @override
  String get measureNewHint => '填写量过的部位，其余留空。';

  @override
  String get measureEditTitle => '编辑围度';

  @override
  String get measureEmpty => '还没有围度记录。隔段时间量一次，看看身体的变化。';

  @override
  String get measureNever => '未测量';

  @override
  String get measureInvalid => '请输入合理的数值';

  @override
  String get measureReplaces => '会替换你那天的记录。';

  @override
  String get measureDelete => '删除围度';

  @override
  String get measureDeleted => '已删除围度';

  @override
  String get measureHistory => '历史';

  @override
  String get measureChartNeedsTwo => '第二次测量后会显示图表。';

  @override
  String get photoAdd => '添加照片';

  @override
  String get photoTake => '拍照';

  @override
  String get photoPick => '从相册选择';

  @override
  String get photoPrivacy => '进度照片只留在这部手机上，绝不会上传、同步，也不会进入本应用的备份和导出文件。';

  @override
  String get photoEmpty => '还没有进度照片。每隔几周在同样的光线和姿势下拍一张。';

  @override
  String get photoPoseFront => '正面';

  @override
  String get photoPoseSide => '侧面';

  @override
  String get photoPoseBack => '背面';

  @override
  String get photoPoseNone => '无姿势';

  @override
  String get photoPose => '姿势';

  @override
  String get photoNewTitle => '新的进度照片';

  @override
  String get photoEditTitle => '照片';

  @override
  String get photoCompare => '对比';

  @override
  String get photoCompareNeedsTwo => '添加两个不同日子的照片即可对比。';

  @override
  String get photoDelete => '删除照片';

  @override
  String get photoDeleteConfirm => '从手机中删除这张照片？此操作无法撤销。';

  @override
  String get photoCancel => '取消';

  @override
  String get photoDeleted => '已删除照片';

  @override
  String get photoFailed => '无法添加照片。请在手机设置中允许访问相机或照片。';

  @override
  String get healthAppleHealth => 'Apple 健康';

  @override
  String get healthConnect => 'Health Connect';

  @override
  String healthSync(String store) {
    return '与 $store 同步';
  }

  @override
  String get healthUnavailable => '此设备不支持。';

  @override
  String get healthNeedsInstall => '请安装或更新 Health Connect 后使用。';

  @override
  String healthDenied(String store) {
    return '未获得访问权限。你可以在 $store 中允许。';
  }

  @override
  String get wellnessAllow => '允许读取睡眠和心脏数据';

  @override
  String get wellnessAllowHint => '睡眠、HRV、心率、呼吸、血氧、体温。仅读取。';

  @override
  String get wellnessDelete => '删除身心数据';

  @override
  String wellnessDeleteHint(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '已存储 $count 天',
      zero: '没有存储数据',
    );
    return '$_temp0';
  }

  @override
  String get wellnessDeleteTitle => '删除身心数据？';

  @override
  String wellnessDeleteBody(String store) {
    return '这会从手机中删除所有存储的睡眠和打卡；如果你开启了同步，账户里的也会删除。训练和体重会保留。$store 自己的数据不受影响。';
  }

  @override
  String hbUse(String store) {
    return '使用 $store';
  }

  @override
  String hbUseSub(String store) {
    return '从 $store 读取体重，或在这里记录';
  }

  @override
  String hbOffer(String store) {
    return '体重秤或其他应用会把数据存到 $store？可以从那里读取体重、体脂率和去脂体重，数据只留在这部手机上。';
  }

  @override
  String hbOn(String store) {
    return '体重、体脂率和去脂体重来自 $store，只留在这部手机上。你在这里记录的体重在当天优先。';
  }

  @override
  String hbNothing(String store) {
    return '没有从 $store 读到数据。如果里面有你的体重，请确认 Sore Today 有读取权限：打开“健康”应用，点你的头像，再点“应用”。';
  }

  @override
  String hbNothingAndroid(String store) {
    return '没有从 $store 读到数据。如果里面有你的体重，请在 $store 的应用权限中确认 Sore Today 可以读取。';
  }

  @override
  String hbNothingSub(String store) {
    return '$store 里还没有数据。在这里记录体重';
  }

  @override
  String hbFailed(String store) {
    return '无法打开 $store';
  }

  @override
  String hbFrom(String store) {
    return '$store';
  }

  @override
  String hbSheetFromStore(String store) {
    return '这个体重来自 $store，请在那里修改或删除。你在这里保存的体重会取代当天的数值。';
  }

  @override
  String hbStop(String store) {
    return '停止读取 $store';
  }

  @override
  String get hbComposition => '身体成分';

  @override
  String get hbBodyFat => '体脂率';

  @override
  String get hbLeanMass => '去脂体重';

  @override
  String get hbFatMass => '脂肪量';

  @override
  String get hbFatMassHint => '体重乘以体脂率，仅限两者都有的日子。';

  @override
  String hbChangeSince(String change, String day) {
    return '自$day以来 $change';
  }

  @override
  String hbNoneRecent(String day) {
    return '$day · 最近 3 个月没有';
  }

  @override
  String get hbReadAll => '重新读取全部';

  @override
  String hbReadingNow(String store) {
    return '正在读取 $store…';
  }

  @override
  String get hbReadJustNow => '刚刚更新';

  @override
  String get hbReadUnderMinute => '不到一分钟前读取';

  @override
  String hbReadMinutesAgo(int minutes) {
    return '$minutes 分钟前读取';
  }

  @override
  String hbReadHoursAgo(int hours) {
    return '$hours 小时前读取';
  }

  @override
  String hbReadOn(String day) {
    return '上次读取：$day';
  }

  @override
  String hbReadNothingNew(String store) {
    return '$store 没有新数据';
  }

  @override
  String hbReadNew(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 条新数据',
    );
    return '$_temp0';
  }

  @override
  String hbReadFailed(String store) {
    return '刚才无法读取 $store。下拉重试。';
  }

  @override
  String get hbSumWeight => '体重';

  @override
  String hbSumCount(String name, int count) {
    return '$name $count 条';
  }

  @override
  String hbSumRange(String name, int count, String from, String to) {
    return '$name $count 条（$from – $to）';
  }

  @override
  String hbSumLeftOut(int count) {
    return '$count 条因数值不合理被忽略';
  }

  @override
  String hbSumTitle(String store, String parts) {
    return '已从 $store 读取：$parts';
  }

  @override
  String get remindGroup => '计划与提醒';

  @override
  String get remindWeekPlanHint => '为每个训练日选一个模板';

  @override
  String get remindWorkout => '训练提醒';

  @override
  String get remindWorkoutHint => '在有训练安排但还没开始的日子';

  @override
  String get remindTime => '提醒时间';

  @override
  String get remindDenied => 'Sore Today 的通知已关闭。请在系统设置中允许。';

  @override
  String get remindTitle => '该训练了';

  @override
  String get remindBody => '今天安排了一次训练。';

  @override
  String get remindKeepAwake => '保持屏幕常亮';

  @override
  String get ciRemindTitle => '早晨打卡';

  @override
  String get ciRemindBody => '今天感觉如何？三个小问题。';

  @override
  String get ciRemindRow => '打卡提醒';

  @override
  String ciRemindAt(String time) {
    return '$time 提醒我';
  }

  @override
  String get ciRemindHint => '今天还没打卡时提醒一次。';

  @override
  String get ciRemindNeedsCheckIn => '开启每日打卡时才会提醒。';

  @override
  String get remindKeepAwakeHint => '训练打开期间';

  @override
  String get rtFreeWorkout => '自由训练';

  @override
  String get rtEmptyWorkoutTitle => '添加第一个动作';

  @override
  String get rtEmptyWorkoutBody => '今天想练什么就练什么。结束后可以保存为模板。';

  @override
  String get rtReorderExercises => '调整动作顺序';

  @override
  String get rtReorder => '调整顺序';

  @override
  String get rtReorderHint => '把动作拖到你想要的位置。';

  @override
  String get rtDiscardWorkout => '放弃训练';

  @override
  String get workoutPause => '暂停训练';

  @override
  String get workoutResumeAction => '继续训练';

  @override
  String get workoutPaused => '已暂停';

  @override
  String get workoutPausedBody => '训练计时和休息计时都停住了。';

  @override
  String get workoutResume => '继续';

  @override
  String get rtDiscardWorkoutTitle => '放弃这次训练？';

  @override
  String get rtDiscardWorkoutBody => '其中记录的所有内容都会被删除。';

  @override
  String get rtSaveAsRoutine => '保存为模板';

  @override
  String get rtRoutineSaved => '已保存到你的模板';

  @override
  String get rtUpdateRoutine => '更新模板';

  @override
  String get rtUpdateRoutineBody => '你这次练的和模板不一样。';

  @override
  String get rtRoutineUpdated => '模板已更新';

  @override
  String get rtRoutineName => '模板名称';

  @override
  String get rtRoutineNameHint => '例如：上肢';

  @override
  String get rtSegmentProgram => '计划';

  @override
  String get rtSegmentRoutines => '模板';

  @override
  String get rtNoRoutinesTitle => '还没有模板';

  @override
  String get rtNoRoutinesBody => '模板是你会重复做的训练：动作加上组数。可以自己创建，也可以用现成的。';

  @override
  String get rtNewRoutine => '新建模板';

  @override
  String get rtEditRoutine => '编辑模板';

  @override
  String get rtRoutineEmptyBody => '添加这个模板包含的动作。';

  @override
  String get rtRoutinesHint => '点按模板查看 · 拖动排序';

  @override
  String get rtBrowseTemplates => '现成模板';

  @override
  String get rtStart => '开始';

  @override
  String get rtStartWorkout => '开始训练';

  @override
  String get rtRoutineOptions => '模板选项';

  @override
  String get rtNewFolder => '新建文件夹';

  @override
  String get rtFolderName => '文件夹名称';

  @override
  String get rtRenameFolder => '重命名文件夹';

  @override
  String get rtRenameFolderAction => '重命名';

  @override
  String get rtDeleteFolder => '删除文件夹';

  @override
  String rtDeleteFolderTitle(String name) {
    return '删除“$name”？';
  }

  @override
  String get rtDeleteFolderBody => '文件夹会删除，里面的模板保留，不再属于任何文件夹。';

  @override
  String get rtFolderOptions => '文件夹选项';

  @override
  String get rtNotInFolder => '不在文件夹中';

  @override
  String get rtMoveToFolder => '移到文件夹';

  @override
  String get rtNoFolder => '无文件夹';

  @override
  String rtFolderCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 个模板',
      zero: '空',
    );
    return '$_temp0';
  }

  @override
  String rtCollapseFolder(String name) {
    return '收起“$name”';
  }

  @override
  String rtExpandFolder(String name) {
    return '展开“$name”';
  }

  @override
  String get rtFoldersHint => '点按模板查看 · 拖动模板和文件夹来排序或移动';

  @override
  String get rtDeleteRoutine => '删除';

  @override
  String rtDeleteRoutineTitle(String name) {
    return '删除“$name”？';
  }

  @override
  String get rtDeleteRoutineBody => '用它做过的训练会留在历史中。';

  @override
  String get rtRoutineNotFound => '这个模板已经不在了。';

  @override
  String rtLastTrained(String date) {
    return '上次训练：$date';
  }

  @override
  String get rtAddToRoutines => '加入我的模板';

  @override
  String get rtAddToPrograms => '加入我的计划';

  @override
  String rtRoutineAdded(String name) {
    return '“$name”已加入你的模板';
  }

  @override
  String rtProgramStarted(String name) {
    return '“$name”现在是你的计划';
  }

  @override
  String rtDayCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 天',
    );
    return '$_temp0';
  }

  @override
  String get rtStartEmptyWorkout => '开始空白训练';

  @override
  String get rtTodayTitle => '准备好训练了吗？';

  @override
  String get rtMyRoutines => '我的模板';

  @override
  String get rtAllRoutines => '所有模板';

  @override
  String get rtWorkoutInProgress => '训练进行中';

  @override
  String get rtOtherWorkout => '其他训练';

  @override
  String get rtOtherWorkoutBody => '今天练点别的。你的计划进度不变。';

  @override
  String get rtOpenWorkoutTitle => '有一次训练正在进行';

  @override
  String rtOpenWorkoutBody(String name) {
    return '“$name”还没有结束。';
  }

  @override
  String get rtFinishAndStartNew => '结束它并开始新的';

  @override
  String get rtContinueWorkout => '继续训练';

  @override
  String get leaveWorkoutTitle => '离开这次训练？';

  @override
  String get leaveWorkoutBody => '训练会一直进行，直到你结束或放弃它。';

  @override
  String get keepWorkoutRunning => '让训练继续进行';

  @override
  String get workoutInProgressResume => '继续';

  @override
  String get workoutPausedBarTitle => '训练已暂停';

  @override
  String get workoutPausedBarOpen => '打开';

  @override
  String get workoutInProgressBarHint => '打开进行中的训练';

  @override
  String rtPausedBodyPlain(String day) {
    return '你的进度已保留：回来后接着练“$day”。';
  }

  @override
  String get editProgramTitle => '编辑计划';

  @override
  String get editDayTitle => '编辑训练日';

  @override
  String get editEdit => '编辑';

  @override
  String get editClose => '关闭';

  @override
  String get editDone => '完成';

  @override
  String get editAdd => '添加';

  @override
  String get editCreate => '创建';

  @override
  String get editSaved => '计划已保存';

  @override
  String get editFewer => '减少';

  @override
  String get editMore => '增加';

  @override
  String get editDragHandle => '拖动排序';

  @override
  String get editDuplicate => '复制';

  @override
  String editCopyName(String name) {
    return '$name（副本）';
  }

  @override
  String get editDiscard => '放弃';

  @override
  String get editDiscardTitle => '放弃更改？';

  @override
  String get editDiscardBody => '你在这里的更改还没有保存。';

  @override
  String get unsavedTitle => '保存更改？';

  @override
  String get unsavedKeepEditing => '继续编辑';

  @override
  String get editCannotSave => '暂时无法保存。请检查计划和各训练日的名称。';

  @override
  String get editNameRequired => '请输入名称。';

  @override
  String get editProblemProgramName => '计划需要一个名称';

  @override
  String get editProblemDayName => '每个训练日都需要名称';

  @override
  String get editProblemNoDays => '至少添加一天';

  @override
  String get editDayName => '训练日名称';

  @override
  String get editExtraSets => '允许加组';

  @override
  String get editDayHint => '点按设置组 · 按住或拖动排序 · 滑动移除';

  @override
  String get editDayEmptyTitle => '还没有动作';

  @override
  String get editDayEmptyBody => '没有动作时，这一天是休息日。';

  @override
  String get editAddExercise => '添加动作';

  @override
  String get editExerciseOptions => '动作选项';

  @override
  String get editSets => '编辑组';

  @override
  String get editReplaceExercise => '替换动作';

  @override
  String get editSupersetWithNext => '与下一个动作组成超级组';

  @override
  String get editLeaveSuperset => '移出超级组';

  @override
  String get editSupersetOptions => '超级组选项';

  @override
  String get editSupersetAdd => '向超级组添加动作';

  @override
  String get editSupersetUnlink => '解除关联';

  @override
  String get editSupersetRemove => '拆散超级组';

  @override
  String get editSupersetRemoved => '已拆散超级组。';

  @override
  String get editSupersetHelp => '每个动作依次做一组为一轮，然后休息。';

  @override
  String get editRounds => '轮数';

  @override
  String get editRoundRest => '每轮后休息';

  @override
  String editRoundNumber(int number) {
    return '第 $number 轮';
  }

  @override
  String get editAddRound => '添加一轮';

  @override
  String get editRemoveRound => '移除一轮';

  @override
  String editSupersetRounds(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 轮',
    );
    return '$_temp0';
  }

  @override
  String editSupersetRest(String rest) {
    return '每轮后休息 $rest';
  }

  @override
  String get editRemoveExercise => '移除';

  @override
  String editExerciseRemoved(String name) {
    return '已移除“$name”';
  }

  @override
  String get editWarmups => '热身组';

  @override
  String get editAllSets => '所有组';

  @override
  String get editAddSet => '加一组';

  @override
  String get editRemoveSet => '移除组';

  @override
  String get editRepsHint => '次数，例如 8-12';

  @override
  String get editTimeHint => '时间，例如 30 秒';

  @override
  String get editTextHint => '目标';

  @override
  String get editRirTooltip => '强度目标（RIR）';

  @override
  String get editRirNone => '无 RIR';

  @override
  String get editRirNoneLong => '无 RIR 目标';

  @override
  String get editRirFailure => 'RIR 0 · 力竭';

  @override
  String get editRestTooltip => '组后休息';

  @override
  String get editRestNone => '未设休息';

  @override
  String get editIntensityHint => '加在最后一个正式组之后：递减组、半程次数、肌肉增长次（myo-reps）、静力保持。';

  @override
  String get editFieldTarget => '目标';

  @override
  String get editPercentAdd => '按 1RM 的百分比设重量';

  @override
  String get editPercentField => '1RM 的 %';

  @override
  String get editPercentHint => '75-80';

  @override
  String get editPercentMaxOf => '参照 1RM 的动作';

  @override
  String get editPercentMaxAnother => '其他动作';

  @override
  String editPercentMaxKnown(String weight) {
    return '≈ $weight（最近 4 个月）';
  }

  @override
  String get editPercentMaxUnknown => '暂时未知：最近没有 12 次以内的组';

  @override
  String get editPercentMaxBodyweight => '自重动作：不计算重量';

  @override
  String get editFieldLoad => '负重';

  @override
  String get editFieldLoadHint => '-25%';

  @override
  String get editFieldRange => '动作幅度';

  @override
  String get editFieldRangeHint => '例如：拉伸端半程';

  @override
  String get editFieldSeconds => '秒数';

  @override
  String get editFieldPosition => '位置';

  @override
  String get editFieldPositionHint => '例如：拉伸位';

  @override
  String get editFieldTechnique => '技巧';

  @override
  String get editFieldTechniqueHint => '例如：休息-暂停';

  @override
  String get editNotes => '备注';

  @override
  String get editRestNote => '休息说明';

  @override
  String get editRestNoteHint => '例如 2–3 分钟';

  @override
  String get editSlotNote => '这个动作的备注';

  @override
  String get editSlotNoteHint => '这一天做这个动作的要点';

  @override
  String get editReachTitle => '这个更改用于哪几周？';

  @override
  String editReachThisWeek(int week) {
    return '仅第 $week 周';
  }

  @override
  String get editReachThisWeekHint => '其他周保持不变。';

  @override
  String editReachFromThisWeek(int week) {
    return '从第 $week 周起';
  }

  @override
  String editReachFromThisWeekHint(int week, int last) {
    return '第 $week–$last 周。之前的周保持不变。';
  }

  @override
  String get editReachEveryWeek => '每一周';

  @override
  String editReachEveryWeekHint(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '全部 $count 周，包括已经练过的。',
      one: '整个计划。',
    );
    return '$_temp0';
  }

  @override
  String get editReachCycleNote => '新的一轮会按你在这里留下的样子逐周重复。';

  @override
  String get editProgramName => '计划名称';

  @override
  String get editProgramNameHint => '例如：上肢 / 下肢';

  @override
  String get editProgramSummary => '摘要';

  @override
  String get editProgramSummaryHint => '用一两句话介绍计划';

  @override
  String get editProgramDescription => '说明';

  @override
  String get editProgramDescriptionHint => '怎么执行、怎么进阶';

  @override
  String get editDays => '天数';

  @override
  String editDaysOfWeek(int week) {
    return '第 $week 周的训练日。点按可打开动作。';
  }

  @override
  String get editNoDays => '还没有训练日。添加第一个吧。';

  @override
  String get editAddDay => '添加训练日';

  @override
  String get editDayOptions => '训练日选项';

  @override
  String get editDayExercises => '编辑动作';

  @override
  String get editDayKept => '这一天已有训练记录，所以会保留。去掉动作即可变成休息日。';

  @override
  String get editRemoveDay => '移除训练日';

  @override
  String editDayRemoved(String name) {
    return '已移除“$name”';
  }

  @override
  String get editPickWeek => '查看其他周';

  @override
  String get editPlanByWeeks => '按周安排';

  @override
  String get editPlanByWeeksBody => '适合每周都有变化的计划：分阶段、减载、进阶。不分周就是一组普通模板。';

  @override
  String get editAddWeeks => '添加周';

  @override
  String get editAddWeek => '添加一周';

  @override
  String get editWeeksCount => '周';

  @override
  String get editDaysCount => '天数';

  @override
  String get editBlockName => '阶段名称';

  @override
  String get editBlockNameHint => '例如：基础、减载';

  @override
  String editWholeBlock(int first, int last) {
    return '重命名整个阶段（第 $first–$last 周）';
  }

  @override
  String get editWeekNote => '本周备注';

  @override
  String get editWeekNoteHint => '这一周的重点';

  @override
  String get editRemoveWeek => '移除周';

  @override
  String get editWeekLocked => '这一轮里已经练过的周会留在原位，记录才能对应正确的周。';

  @override
  String editWeekDuplicated(int week, int copy) {
    return '第 $week 周已复制为第 $copy 周';
  }

  @override
  String editWeekRemoved(int week) {
    return '已移除第 $week 周';
  }

  @override
  String get editNoSchedule => '不固定日子：什么时候练都行，按顺序来。';

  @override
  String get editSetSchedule => '安排到星期几';

  @override
  String get editRemoveSchedule => '移除日程';

  @override
  String editScheduleDay(String weekday) {
    return '$weekday练什么';
  }

  @override
  String get editReset => '恢复到导入时的版本';

  @override
  String get editResetTitle => '重置计划？';

  @override
  String get editResetBody => '计划会回到导入时的样子，记录会保留。保存之前不会生效。';

  @override
  String get editResetConfirm => '重置';

  @override
  String get editNewProgram => '新建计划';

  @override
  String get dayPlanned => '已安排';

  @override
  String exerciseCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 个动作',
    );
    return '$_temp0';
  }

  @override
  String aboutMinutes(int minutes) {
    return '≈ $minutes 分钟';
  }

  @override
  String restSeconds(int seconds) {
    return '$seconds 秒';
  }

  @override
  String restMinutes(String minutes) {
    return '$minutes 分钟';
  }

  @override
  String durationMinutes(int minutes) {
    return '$minutes 分钟';
  }

  @override
  String durationHours(int hours, String minutes) {
    return '$hours 小时 $minutes 分钟';
  }

  @override
  String get warmupEmptyBar => '空杆';

  @override
  String get intensityLight => '轻';

  @override
  String get intensityModerate => '中等';

  @override
  String get intensityHeavy => '重';

  @override
  String tempoLabel(String tempo) {
    return '节奏 $tempo';
  }

  @override
  String get extraSetsAllowed => '可加组';

  @override
  String planRest(String rest) {
    return '休息 $rest';
  }

  @override
  String get viewPlan => '查看计划';

  @override
  String pausedSince(String date) {
    return '自 $date 起';
  }

  @override
  String pausedBody(String unit, String day, int week) {
    String _temp0 = intl.Intl.selectLogic(unit, {'cycle': '周期', 'other': '周'});
    return '你的进度已保留：回来后接着练第 $week $_temp0的“$day”。';
  }

  @override
  String pausedBodyDone(String unit) {
    String _temp0 = intl.Intl.selectLogic(unit, {'cycle': '轮', 'other': '轮'});
    return '这一$_temp0已完成。恢复计划即可开始下一轮。';
  }

  @override
  String get resumeProgram => '恢复计划';

  @override
  String cycleLabel(String unit, int cycle) {
    String _temp0 = intl.Intl.selectLogic(unit, {'cycle': '轮', 'other': '轮'});
    return '第 $cycle $_temp0';
  }

  @override
  String cycleDoneSummary(String unit, int done, int total) {
    String _temp0 = intl.Intl.selectLogic(unit, {'cycle': '轮', 'other': '轮'});
    return '$total 次训练完成了 $done 次。开始下一$_temp0，再走一遍计划；这一轮会留在历史中。';
  }

  @override
  String startCycle(String unit, int cycle) {
    String _temp0 = intl.Intl.selectLogic(unit, {'cycle': '轮', 'other': '轮'});
    return '开始第 $cycle $_temp0';
  }

  @override
  String lookBack(String unit) {
    String _temp0 = intl.Intl.selectLogic(unit, {'cycle': '轮', 'other': '轮'});
    return '回顾这一$_temp0';
  }

  @override
  String get planOfTheDay => '今日安排';

  @override
  String moreExercises(int count) {
    return '还有 $count 个';
  }

  @override
  String get thisWeek => '本周';

  @override
  String workoutsOf(int done, int total) {
    return '$done/$total';
  }

  @override
  String dayNumber(int number) {
    return '第 $number 天';
  }

  @override
  String weekNote(String unit, int week) {
    String _temp0 = intl.Intl.selectLogic(unit, {'cycle': '周期', 'other': '周'});
    return '第 $week $_temp0备注';
  }

  @override
  String get lastWorkout => '上次训练';

  @override
  String get dayToday => '今天';

  @override
  String get dayYesterday => '昨天';

  @override
  String daysAgo(int days) {
    return '$days 天前';
  }

  @override
  String programAdded(String program) {
    return '“$program”已加入你的计划';
  }

  @override
  String get obSkipSetup => '跳过设置';

  @override
  String get obSkip => '跳过';

  @override
  String get obBack => '返回';

  @override
  String get obContinue => '继续';

  @override
  String obProgress(int step, int total) {
    return '第 $step 步，共 $total 步';
  }

  @override
  String get obWelcomeTitle => '欢迎使用 Sore Today';

  @override
  String get obWelcomeBody => '你的训练，都在这里。你可以：';

  @override
  String get obWelcomeProgram => '跟着计划练';

  @override
  String get obWelcomeProgramHint => '逐周安排好组数、次数和强度。';

  @override
  String get obWelcomeRoutines => '创建自己的模板';

  @override
  String get obWelcomeRoutinesHint => '保存喜欢的训练，一点就开始。';

  @override
  String get obWelcomeSmart => '获取智能训练';

  @override
  String get obWelcomeSmartHint => '根据你所在的健身房和已恢复的肌肉生成。';

  @override
  String get obWelcomeProgress => '跟踪进步';

  @override
  String get obWelcomeProgressHint => '每一组、每个纪录，看着自己变强。';

  @override
  String get obWelcomeStart => '开始设置';

  @override
  String get obWelcomeTime => '大约一分钟，之后都可以改。';

  @override
  String get obGoalTitle => '你的主要目标是什么？';

  @override
  String get obGoalHint => '这样我们能推荐合适的计划和训练。';

  @override
  String get obGoalLoseFat => '减脂';

  @override
  String get obGoalLoseFatHint => '规律训练，在减脂的同时保住力量。';

  @override
  String get obGoalGeneral => '综合健身';

  @override
  String get obGoalGeneralHint => '保持体能，活动自如，身体健康。';

  @override
  String get obGoalMuscle => '增肌';

  @override
  String get obGoalMuscleHint => '用足够的训练容量让肌肉生长。';

  @override
  String get obGoalStrength => '增强力量';

  @override
  String get obGoalStrengthHint => '在主要大重量动作上举得更重。';

  @override
  String get obExpTitle => '你做力量训练多久了？';

  @override
  String get obExpHint => '让推荐从合适的水平开始。';

  @override
  String get obExpBeginner => '刚开始';

  @override
  String get obExpBeginnerHint => '不到一年，或今天才开始。';

  @override
  String get obExpIntermediate => '有一阵子了';

  @override
  String get obExpIntermediateHint => '规律训练一到三年。';

  @override
  String get obExpAdvanced => '很多年了';

  @override
  String get obExpAdvancedHint => '三年以上，清楚自己的重量。';

  @override
  String get obDaysTitle => '你每周能练几天？';

  @override
  String get obDaysHint => '实际一点：坚持来练胜过完美计划。';

  @override
  String obDaysCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '每周 $count 天',
    );
    return '$_temp0';
  }

  @override
  String get obDays2Hint => '每周两次全身';

  @override
  String get obDays3Hint => '经典的起点';

  @override
  String get obDays4Hint => '上肢、下肢各两次';

  @override
  String get obDays5Hint => '每块肌肉有更多时间';

  @override
  String get obDays6Hint => '适合非常投入的人';

  @override
  String get obPlaceTitle => '你在哪里训练？';

  @override
  String get obPlaceHint => '我们会设置好你的健身房，只显示那里能做的动作。';

  @override
  String get obPlaceCommercial => '商业健身房';

  @override
  String get obPlaceCommercialHint => '杠铃、器械、绳索和哑铃。';

  @override
  String get obPlaceHome => '家庭健身房';

  @override
  String get obPlaceHomeHint => '哑铃、训练凳、弹力带和单杠。';

  @override
  String get obPlaceHotel => '酒店或旅行';

  @override
  String get obPlaceHotelHint => '有哑铃和训练凳的小健身房。';

  @override
  String get obPlaceBodyweight => '仅自重';

  @override
  String get obPlaceBodyweightHint => '完全没有器材。';

  @override
  String get obPlaceFooter => '可随时在“设置 → 健身房”中更改器材。';

  @override
  String get obGymNameCommercial => '我的健身房';

  @override
  String get obGymNameHome => '家庭健身房';

  @override
  String get obGymNameHotel => '酒店健身房';

  @override
  String get obGymNameBodyweight => '自重';

  @override
  String get obHistoryTitle => '带上你的历史';

  @override
  String get obHistoryHint => '从其他应用过来？把训练一起带来，纪录和进度不会丢。';

  @override
  String get srcHevyHow =>
      '在 Hevy 中打开 Profile → Settings → Export & Import Data → Export Workouts，把 CSV 文件保存到“文件”。';

  @override
  String get srcStrongHow =>
      '在 Strong 中打开 Profile → Settings → Export Strong Data，把 CSV 文件保存到“文件”。';

  @override
  String get srcFitNotesHow =>
      '在 FitNotes 中打开 Settings → Spreadsheet Export，将训练导出为 CSV，再把文件保存到“文件”。';

  @override
  String get srcFitbodHow =>
      '在 Fitbod 中打开 Settings → Export Workout Data，把 CSV 文件保存到“文件”。';

  @override
  String get srcSoreToday => 'SoreToday（旧版应用）';

  @override
  String get srcSoreTodayHow =>
      '在旧版 SoreToday 中打开 Settings → Export progress 并保存文件。计划、记录和备注都会带过来。';

  @override
  String get srcSoreTodayCsvHow =>
      '在 Sore Today 中打开“设置 → 导出 CSV”并保存文件。选择 workouts.csv（如果是 .zip，请先解压）。';

  @override
  String get srcChooseFile => '选择导出文件';

  @override
  String get srcFresh => '我从零开始';

  @override
  String get srcFreshHint => '没有要导入的。你的记录从第一次训练开始。';

  @override
  String srcImportedTitle(String app) {
    return '已从 $app 导入';
  }

  @override
  String srcImportedWorkouts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 次训练',
    );
    return '$_temp0';
  }

  @override
  String srcImportedExercises(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 个新动作',
    );
    return '$_temp0';
  }

  @override
  String srcImportedSets(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 组',
    );
    return '$_temp0';
  }

  @override
  String get srcScreenTitle => '从其他应用导入';

  @override
  String get srcScreenHint => '选择你的训练所在的应用。在你确认导入内容之前，什么都不会保存。';

  @override
  String get obStartTitle => '你想怎么开始？';

  @override
  String get obStartHint => '选一个。其他方式随时可以在“今天”找到。';

  @override
  String get obStartProgram => '跟着现成计划练';

  @override
  String get obStartProgramHint => '选一个经过验证的计划，应用会告诉你每天做什么。';

  @override
  String get obStartSmart => '获取智能训练';

  @override
  String get obStartSmartHint => '每天一次新训练，根据你的健身房、目标和恢复情况生成。';

  @override
  String get obStartRoutine => '创建自己的模板';

  @override
  String get obStartRoutineHint => '选好动作，保存为模板。';

  @override
  String get obStartWorkout => '直接开始训练';

  @override
  String get obStartWorkoutHint => '从空白开始，边练边加动作。';

  @override
  String get todayMorning => '早上好';

  @override
  String get todayAfternoon => '下午好';

  @override
  String get todayEvening => '晚上好';

  @override
  String get todayStatusNew => '来完成你的第一次训练吧。';

  @override
  String get todayStatusDone => '今天练得不错，好好休息。';

  @override
  String get todayStartTitle => '开始一次训练';

  @override
  String get todayStartBody => '从空白开始边练边加动作，或选择下面的模板。';

  @override
  String get gsTitle => '开始使用';

  @override
  String gsProgress(int done, int total) {
    return '已完成 $done/$total';
  }

  @override
  String get gsHide => '隐藏';

  @override
  String get gsGym => '设置你的健身房';

  @override
  String get gsGymHint => '只看那里能做的动作。';

  @override
  String get gsPlan => '选择计划或创建模板';

  @override
  String get gsPlanHint => '备好计划，一点就开始。';

  @override
  String get gsImport => '导入你的历史';

  @override
  String get gsImportHint => '来自 Hevy、Strong、FitNotes、Fitbod 或 SoreToday。';

  @override
  String get gsWorkout => '记录第一次训练';

  @override
  String get gsWorkoutHint => '现在就开始，边练边加动作。';

  @override
  String get gsDone => '完成';

  @override
  String get rtEmptyTitle => '什么是模板？';

  @override
  String get rtEmptyBody => '你保存的一次训练：动作和组数，一点就开始。';

  @override
  String get rtCreateRoutine => '创建模板';

  @override
  String get settingsSetupAgain => '重新进行设置';

  @override
  String get settingsSetupAgainHint => '目标、健身房和历史，和首次启动时一样。';

  @override
  String get dayNotFound => '这一天不在计划中。';

  @override
  String get restDayBody => '休息日。今天不用练，恢复也是计划的一部分。';

  @override
  String finishedOn(String date) {
    return '$date 完成';
  }

  @override
  String startedOn(String date) {
    return '$date 开始';
  }

  @override
  String setsLoggedTotal(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '已记录 $count 组',
    );
    return '$_temp0';
  }

  @override
  String get viewInHistory => '在历史中查看';

  @override
  String setsLogged(int logged, int planned) {
    return '$logged/$planned 组';
  }

  @override
  String supersetLabel(String group) {
    return '超级组 $group';
  }

  @override
  String get workingSets => '正式组';

  @override
  String get intensitySets => '强化组';

  @override
  String get trainThisNext => '下一次练这一天';

  @override
  String get resumeToTrainTitle => '计划已暂停';

  @override
  String get resumeToTrainBody => '开始这次训练会恢复计划。';

  @override
  String get resumeAndStart => '恢复并开始';

  @override
  String get actionCancel => '取消';

  @override
  String get aboutProgram => '关于计划';

  @override
  String get aboutRoutines => '关于模板';

  @override
  String programVersion(String version) {
    return 'v$version';
  }

  @override
  String cycleProgress(String unit) {
    String _temp0 = intl.Intl.selectLogic(unit, {'cycle': '轮', 'other': '轮'});
    return '本$_temp0进度';
  }

  @override
  String get intensityTechniques => '强化技巧';

  @override
  String get weeklySchedule => '每周日程';

  @override
  String weeksTitle(String unit) {
    String _temp0 = intl.Intl.selectLogic(unit, {'cycle': '周期', 'other': '周'});
    return '$_temp0';
  }

  @override
  String get currentWeek => '当前';

  @override
  String get manageProgram => '管理计划';

  @override
  String get pauseProgram => '暂停计划';

  @override
  String get pauseProgramHint => '适合休整或做计划外的训练。你的进度会保留。';

  @override
  String get resumeProgramHint => '从暂停的地方继续。';

  @override
  String startCycleHint(String unit) {
    String _temp0 = intl.Intl.selectLogic(unit, {'cycle': '周期', 'other': '周'});
    String _temp1 = intl.Intl.selectLogic(unit, {'cycle': '轮', 'other': '轮'});
    return '从第 1 $_temp0重新开始计划。这一$_temp1会留在历史中。';
  }

  @override
  String restartCycle(String unit, int cycle) {
    String _temp0 = intl.Intl.selectLogic(unit, {'cycle': '轮', 'other': '轮'});
    return '重新开始第 $cycle $_temp0';
  }

  @override
  String restartCycleHint(String unit, int count) {
    String _temp0 = intl.Intl.selectLogic(unit, {'cycle': '轮', 'other': '轮'});
    String _temp1 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '删除这一$_temp0的 $count 次训练并重新开始。',
    );
    return '$_temp1';
  }

  @override
  String restartCycleNothing(String unit) {
    String _temp0 = intl.Intl.selectLogic(unit, {'cycle': '轮', 'other': '轮'});
    return '这一$_temp0还没有记录。';
  }

  @override
  String get programLibrary => '计划';

  @override
  String get programLibraryHint => '切换到其他计划或导入一个。';

  @override
  String nextCycleTitle(String unit, int cycle) {
    String _temp0 = intl.Intl.selectLogic(unit, {'cycle': '轮', 'other': '轮'});
    return '开始第 $cycle $_temp0？';
  }

  @override
  String nextCycleBody(String unit, int cycle) {
    String _temp0 = intl.Intl.selectLogic(unit, {'cycle': '周期', 'other': '周'});
    String _temp1 = intl.Intl.selectLogic(unit, {'cycle': '轮', 'other': '轮'});
    return '计划会从第 1 $_temp0重新开始。你在第 $cycle $_temp1记录的内容都会留在历史中。';
  }

  @override
  String get nextCycleConfirm => '开始';

  @override
  String restartCycleTitle(String unit, int cycle) {
    String _temp0 = intl.Intl.selectLogic(unit, {'cycle': '轮', 'other': '轮'});
    return '重新开始第 $cycle $_temp0？';
  }

  @override
  String restartCycleBody(String unit, int count) {
    String _temp0 = intl.Intl.selectLogic(unit, {'cycle': '轮', 'other': '轮'});
    String _temp1 = intl.Intl.selectLogic(unit, {'cycle': '轮次', 'other': '轮次'});
    String _temp2 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '这一$_temp0的 $count 次训练和其中记录的所有组都会被删除。其他$_temp1和你的备注会保留。此操作无法撤销。',
    );
    return '$_temp2';
  }

  @override
  String get restartCycleConfirm => '删除并重新开始';

  @override
  String get noProgramTitle => '还没有计划';

  @override
  String get noProgramBody =>
      '计划会逐周安排你的训练：哪几天、哪些动作、多少组、多大强度。选一个现成的，应用会告诉你每天做什么。';

  @override
  String get noProgramBrowse => '浏览计划';

  @override
  String get importProgram => '从文件导入';

  @override
  String get libraryEmpty => '此设备上还没有计划。请导入计划文件或 SoreToday 导出文件。';

  @override
  String get importNotAProgram => '这个文件既不是计划，也不是 SoreToday 导出文件。';

  @override
  String get programActive => '使用中';

  @override
  String get programOptions => '计划选项';

  @override
  String get useProgram => '使用这个计划';

  @override
  String get deleteProgram => '删除计划';

  @override
  String switchProgramTitle(String program) {
    return '切换到“$program”？';
  }

  @override
  String switchProgramBody(String current) {
    return '“$current”会保留轮次和记录，随时可以切换回来。';
  }

  @override
  String get switchProgramBodyFirst => '它将成为你正在执行的计划。';

  @override
  String get switchProgramConfirm => '切换';

  @override
  String deleteProgramTitle(String program) {
    return '删除“$program”？';
  }

  @override
  String get deleteProgramBody => '计划会从此设备移除。';

  @override
  String deleteProgramBodyLogged(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '计划和你对它的更改会被移除。用它完成的 $count 次训练会留在历史中。',
    );
    return '$_temp0';
  }

  @override
  String get deleteProgramConfirm => '删除';

  @override
  String weekCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 周',
    );
    return '$_temp0';
  }

  @override
  String cycleCount(int count, int days) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 个周期，每个 $days 天',
    );
    return '$_temp0';
  }

  @override
  String trainingDayCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 个训练日',
    );
    return '$_temp0';
  }

  @override
  String trainingDayRange(int fewest, int most) {
    return '$fewest–$most 个训练日';
  }

  @override
  String workoutCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 次训练',
    );
    return '$_temp0';
  }

  @override
  String runPosition(int cycle, int week, int weeks) {
    return '第 $cycle 轮 · 第 $week 周，共 $weeks 周';
  }

  @override
  String weekTitle(int week) {
    return '第 $week 周';
  }

  @override
  String get programPaused => '计划已暂停';

  @override
  String get restDay => '休息日';

  @override
  String get startWorkout => '开始训练';

  @override
  String get continueWorkout => '继续训练';

  @override
  String get openWorkout => '打开训练';

  @override
  String get upNext => '接下来';

  @override
  String get dayDone => '完成';

  @override
  String get dayInProgress => '进行中';

  @override
  String cycleDoneTitle(String unit) {
    String _temp0 = intl.Intl.selectLogic(unit, {'cycle': '轮', 'other': '轮'});
    return '本$_temp0已完成';
  }

  @override
  String get importing => '正在导入…';

  @override
  String get importNotAnExport => '这个文件不是 SoreToday 导出文件。';

  @override
  String get importFailed => '导入没有成功。没有任何更改。';

  @override
  String importDone(String program, int workouts, int sets, int notes) {
    return '已导入“$program”：$workouts 次训练、$sets 组、$notes 条备注';
  }

  @override
  String get loadFailed => '加载数据时出了问题。';

  @override
  String get retry => '重试';

  @override
  String get plateChangeSettings => '更改杠铃杆和杠铃片';

  @override
  String get settingsDataResultRoutines => '模板';

  @override
  String get settingsDataResultGyms => '健身房';

  @override
  String warmupCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 组热身',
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
      other: '$count 组',
    );
    return '$_temp0';
  }

  @override
  String rirTarget(String rir) {
    return 'RIR $rir';
  }

  @override
  String get setTypeWarmup => '热身';

  @override
  String get setTypeDrop => '递减组';

  @override
  String get setTypePartial => '半程';

  @override
  String get setTypeHold => '静力保持';

  @override
  String get setTypeMyoRep => 'Myo-reps';

  @override
  String get setTypeExtension => '延长组';

  @override
  String ruleTipUp(String step, int reps) {
    return '+$step：每组都做到 $reps';
  }

  @override
  String ruleTipDoubleUp(String step, int reps) {
    return '+$step：最后一组 $reps 次';
  }

  @override
  String get ruleTipClimb => '重量不变，多做一次';

  @override
  String ruleTipHold(int misses, int limit) {
    return '次数没做够，再来一次（$misses/$limit）';
  }

  @override
  String ruleTipReset(int misses) {
    String _temp0 = intl.Intl.pluralLogic(
      misses,
      locale: localeName,
      other: '重置 −10 %：连续 $misses 次没做够',
      one: '重置 −10 %：次数没做够',
    );
    return '$_temp0';
  }

  @override
  String ruleTipRepsUp(int reps) {
    return '+1 次：每组都做到 $reps';
  }

  @override
  String ruleTipRepsHold(int reps) {
    return '再来一次，每组做到 $reps';
  }

  @override
  String ruleTipTimeUp(int seconds) {
    return '+$seconds 秒：每组都撑满了';
  }

  @override
  String get ruleTipTimeHold => '有一组没撑满，再来一次';

  @override
  String ruleTipTimeReset(int misses) {
    return '重置 −10 %：连续 $misses 次没撑满';
  }

  @override
  String ruleRepsTarget(int reps) {
    return '$reps 次';
  }

  @override
  String get ruleLabel => '进阶';

  @override
  String get ruleSheetTitle => '进阶规则';

  @override
  String get ruleRoutineHint => '用于这里的所有动作；每个动作也可以单独设置。';

  @override
  String get ruleNone => '经典提示';

  @override
  String get ruleNoneHelp => '每组都有提示：根据你的最佳组给出下一次的重量和次数，与 SoreToday 相同。';

  @override
  String get ruleLinear => '线性';

  @override
  String get ruleLinearHelp => '每组都达标：下次加重一档。';

  @override
  String get ruleDouble => '双重进阶';

  @override
  String get ruleDoubleHelp => '先在次数范围内往上做，再加重量，从下限重新开始。';

  @override
  String get ruleGreyskull => 'Greyskull LP';

  @override
  String get ruleGreyskullHelp => '最后一组做到极限；10 次以上加两档，没做够则 −10 %。';

  @override
  String get ruleTime => '增加时间';

  @override
  String get ruleTimeHelp => '每组都撑满时间：下次多 5 秒。';

  @override
  String ruleInheritRoutine(String rule) {
    return '与模板相同：$rule';
  }

  @override
  String ruleInheritDay(String rule) {
    return '与训练日相同：$rule';
  }

  @override
  String get ruleInheritHelp => '遵循为所有动作设置的规则。';

  @override
  String get ormTitle => '估算 1RM';

  @override
  String ormFrom(String weight, int reps, String date) {
    return '来自 $weight × $reps · $date';
  }

  @override
  String get ormNone => '还没有 12 次以内的组。';

  @override
  String get ormCap => '超过 12 次不估算。';

  @override
  String get ormCalculator => '计算器';

  @override
  String ormWeight(String unit) {
    return '重量（$unit）';
  }

  @override
  String get ormReps => '次数';

  @override
  String ormResult(String weight) {
    return '1RM ≈ $weight';
  }

  @override
  String get ormTable => '1 到 12 次对应的重量';

  @override
  String ormRepsShort(int reps) {
    return '$reps 次';
  }

  @override
  String get tipApply => '采用这个建议';

  @override
  String tipWarmup(int percent) {
    return '正式重量的 $percent%';
  }

  @override
  String get tipWarmupHistory => '你上次的热身';

  @override
  String get tipWarmupHistoryScaled => '你的热身，按今天调整';

  @override
  String get tipWarmupAdjusted => '按你的热身来';

  @override
  String get tipHistoryIncrease => '上次做到了上限';

  @override
  String get tipHistoryDecrease => '上次低于范围';

  @override
  String tipAimHigher(int reps) {
    String _temp0 = intl.Intl.pluralLogic(
      reps,
      locale: localeName,
      other: '超过 $reps 次',
    );
    return '$_temp0';
  }

  @override
  String get tipSynced => '每组相同';

  @override
  String get tipSessionIncrease => '上一组偏轻';

  @override
  String get tipSessionTopHit => '上一组做到了上限';

  @override
  String get tipSessionCarry => '与上一组相同';

  @override
  String get tipSessionDecrease => '上一组没做够';

  @override
  String get tipWarmupIncrease => '今天热身很有力';

  @override
  String get tipWarmupDecrease => '今天热身偏轻';

  @override
  String get tipWarmupBased => '根据今天的热身';

  @override
  String tipDeload(int percent) {
    return '减载，平时的 $percent%';
  }

  @override
  String get tipReadinessHold => '因准备度保持不变';

  @override
  String get tipReadinessLighter => '今天轻一点';

  @override
  String tipPercent(String percent, String max) {
    return '$max 极限重量的 $percent%';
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
    return '“$exercise”的 $percent%';
  }

  @override
  String get tipAfterBreak => '休息一段时间后回来';

  @override
  String tipDerived(int percent) {
    return '正式组的 $percent%';
  }

  @override
  String get tipDerivedSame => '与正式组相同';

  @override
  String tipDeloadBanner(String rir) {
    return '减载 · RIR $rir 或以上。今天练轻一点。';
  }

  @override
  String tipBreakBanner(int days) {
    return '距上次训练已有 $days 天。先别加重。';
  }

  @override
  String get tipReferenceUse => '设为新的参考';

  @override
  String get tipReferenceUndo => '新的参考 · 撤销';

  @override
  String get tipReferenceTitle => '把今天设为新的参考？';

  @override
  String tipReferenceBody(String exercise) {
    return '“$exercise”的提示将从今天的训练开始计算。以前的成绩仍留在历史中。';
  }

  @override
  String get tipReferenceConfirm => '使用';

  @override
  String get weeklyProgressTitle => '与上周相比';

  @override
  String weeklyProgressBody(
    int previousWeek,
    String previousWeight,
    int week,
    String weight,
    String change,
  ) {
    return '最后一个正式组，同一训练日：\n第 $previousWeek 周：$previousWeight\n第 $week 周：$weight\n变化：$change';
  }

  @override
  String get refTitle => '进步参考';

  @override
  String get refAll => '你的所有训练都用于提示和空组中显示的数值。';

  @override
  String refFrom(String date) {
    return '从 $date 的训练开始计算。更早的训练不用于提示和空组中显示的数值，但仍留在历史中。';
  }

  @override
  String get refClear => '全部计入';

  @override
  String get refMove => '移动';

  @override
  String get refChoose => '选择训练';

  @override
  String get refPickTitle => '从哪次训练开始算？';

  @override
  String get refPickHint => '这次及之后的训练计入，更早的忽略。';

  @override
  String get plateButton => '杠铃片';

  @override
  String get plateTitle => '杠铃片';

  @override
  String get plateEzBar => 'EZ 杆';

  @override
  String get plateSmithBar => '史密斯机杠杆';

  @override
  String get plateTrapBar => '六角杠';

  @override
  String get plateNoBar => '无杠铃杆';

  @override
  String plateSum(String bar, String side) {
    return '$bar + 每侧 $side';
  }

  @override
  String get platePerSide => '每侧';

  @override
  String get platePerSideDumbbell => '哑铃每侧';

  @override
  String get plateNone => '不加片，只用空杆。';

  @override
  String plateCount(int count, String plate) {
    return '$count × $plate';
  }

  @override
  String plateNotExact(String weight) {
    return '用你的杠铃片配不出 $weight。';
  }

  @override
  String plateUnderBar(String weight) {
    return '$weight 比空杆还轻。';
  }

  @override
  String plateUse(String weight) {
    return '使用 $weight';
  }

  @override
  String workoutProgress(int done, int total) {
    return '$done/$total 组';
  }

  @override
  String get workoutMenu => '训练操作';

  @override
  String get workoutEmpty => '这次训练没有安排内容。';

  @override
  String get workoutGone => '这次训练已不存在。';

  @override
  String get resetWorkout => '重置训练';

  @override
  String get resetWorkoutTitle => '重新开始这次训练？';

  @override
  String get resetWorkoutBody => '其中记录、跳过或替换的内容都会被清除。';

  @override
  String get summaryTitle => '摘要';

  @override
  String get summaryDuration => '时间';

  @override
  String get summaryVolume => '容量';

  @override
  String get summaryExercises => '动作';

  @override
  String get summarySets => '组数';

  @override
  String summaryRecords(String names) {
    return '新的最佳：$names';
  }

  @override
  String get sheetCancel => '取消';

  @override
  String get sheetSave => '保存';

  @override
  String get sheetDone => '完成';

  @override
  String setsDone(int done, int total) {
    return '$done/$total';
  }

  @override
  String get badgeAlternative => '替';

  @override
  String badgeSuperset(int position, int total) {
    return '超 $position/$total';
  }

  @override
  String get badgeSkipped => '已跳过';

  @override
  String get badgeCompleted => '已完成';

  @override
  String get supersetGroupLabel => '超级组';

  @override
  String supersetWithRest(String rest) {
    return '超级组 · 每轮后休息 $rest';
  }

  @override
  String get exerciseMenu => '动作操作';

  @override
  String get actionSwap => '替换';

  @override
  String get actionEquipmentTaken => '器材被占用';

  @override
  String takenTitle(String equipment) {
    return '$equipment被占用';
  }

  @override
  String takenSetsToDo(String name, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$name · 还剩 $count 组',
    );
    return '$_temp0';
  }

  @override
  String get takenLater => '放到这次训练后面';

  @override
  String takenDoFirst(String name) {
    return '先做“$name”';
  }

  @override
  String takenThenBack(String name) {
    return '然后回到“$name”';
  }

  @override
  String get takenInstead => '现在换别的';

  @override
  String takenLastTime(String set) {
    return '上次 $set';
  }

  @override
  String get takenNotDone => '还没做过';

  @override
  String get takenSwapped => '已替换（仅这次训练）';

  @override
  String takenMoved(String name, String first) {
    return '“$name”排在“$first”之后';
  }

  @override
  String get actionLogging => '组的记录方式';

  @override
  String get actionEditSets => '编辑组';

  @override
  String get editScopeTitle => '这个更改保留到';

  @override
  String get editScopeToday => '仅今天';

  @override
  String get editScopeRoutine => '今天和模板';

  @override
  String get editScopeProgram => '今天和计划中以后的训练';

  @override
  String get editScopeProgramDetail =>
      '以后的周保留各自安排的组。RIR 目标的变动会在每周按同样幅度调整；其他更改用于与今天安排相同的周。';

  @override
  String get actionAddNote => '添加备注';

  @override
  String get actionVideo => '视频';

  @override
  String get actionExerciseHistory => '历史';

  @override
  String get actionSkip => '跳过';

  @override
  String get skipExercise => '跳过动作';

  @override
  String get actionUnskip => '还是做吧';

  @override
  String get actionCompleteExercise => '完成动作';

  @override
  String get actionReopenExercise => '重新打开动作';

  @override
  String get actionResetExercise => '重置';

  @override
  String get resetExerciseTitle => '重置这个动作？';

  @override
  String get resetExerciseBody => '这次训练中它已记录的组会被移除。';

  @override
  String get actionRemoveFromWorkout => '从训练中移除';

  @override
  String removeExerciseTitle(String name) {
    return '移除“$name”？';
  }

  @override
  String removeExerciseBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 组记录会被丢弃。计划中仍保留这个动作。',
    );
    return '$_temp0';
  }

  @override
  String get sectionWarmup => '热身';

  @override
  String get sectionWorking => '正式组';

  @override
  String get addSet => '加一组';

  @override
  String get removeSet => '移除组';

  @override
  String get removeSetSwipe => '移除';

  @override
  String get duplicateSetSwipe => '复制';

  @override
  String get setRemoved => '已移除组';

  @override
  String get nextExercise => '下一个动作';

  @override
  String startRest(String time) {
    return '休息 $time';
  }

  @override
  String restTaken(String time) {
    return '休息了 $time';
  }

  @override
  String secondsShort(int seconds) {
    return '$seconds 秒';
  }

  @override
  String minutesShort(int minutes) {
    return '$minutes 分钟';
  }

  @override
  String minutesClock(String time) {
    return '$time 分钟';
  }

  @override
  String hoursMinutesShort(int hours, String minutes) {
    return '$hours 小时 $minutes 分钟';
  }

  @override
  String weightChangeHint(String change) {
    return '重量 $change';
  }

  @override
  String holdSecondsIn(int seconds, String position) {
    return '保持 $seconds 秒，$position';
  }

  @override
  String tempoHint(String tempo) {
    return '节奏 $tempo';
  }

  @override
  String get effortLight => '轻';

  @override
  String get effortModerate => '中等';

  @override
  String get effortHeavy => '重';

  @override
  String get romPartialStretched => '拉伸端半程';

  @override
  String get romPartialShortened => '收缩端半程';

  @override
  String get romFull => '全程';

  @override
  String get positionStretched => '拉伸位';

  @override
  String get positionContracted => '收缩位';

  @override
  String get notesPill => '备注';

  @override
  String notesCount(int count) {
    return '备注 · $count';
  }

  @override
  String get notesTitle => '备注';

  @override
  String get notesEmpty => '这个动作还没有备注。';

  @override
  String notePosition(int cycle, int week) {
    return '第 $cycle 轮，第 $week 周';
  }

  @override
  String get noteEdited => '已编辑';

  @override
  String get editNote => '编辑备注';

  @override
  String get deleteNote => '删除备注';

  @override
  String get deleteNoteTitle => '删除这条备注？';

  @override
  String get deleteNoteBody => '删除后无法恢复。';

  @override
  String get noteHint => '感觉如何、要记住的器械设置…';

  @override
  String get alternativesPill => '替代动作';

  @override
  String get alternativesTitle => '替换动作';

  @override
  String alternativesFor(String name) {
    return '替代“$name”';
  }

  @override
  String get alternativeCurrent => '当前';

  @override
  String get alternativeOriginal => '计划';

  @override
  String get alternativesEmpty => '计划中这个动作没有替代动作。';

  @override
  String get swapThisWorkout => '仅这次训练';

  @override
  String get swapFromNowOn => '从现在起';

  @override
  String get customExercise => '自定义动作';

  @override
  String get inputWeight => '重量';

  @override
  String get restKindSet => '休息';

  @override
  String get restKindWarmup => '热身休息';

  @override
  String get restAlertsTitle => '休息计时提醒';

  @override
  String get restAlertsBody => '休息结束时收到通知，应用在后台也可以。';

  @override
  String get restAlertsLater => '暂不';

  @override
  String get restAlertsAllow => '开启';

  @override
  String get restKindSuperset => '超级组休息';

  @override
  String get restShorter => '−15 秒';

  @override
  String get restLonger => '+15 秒';

  @override
  String get restSkip => '跳过';

  @override
  String get restMinimise => '缩小计时器';

  @override
  String get restExpand => '显示计时器';

  @override
  String get restOverTitle => '休息结束';

  @override
  String get restRunningTitle => '休息中';

  @override
  String get restRunningBody => '休息结束时计时器会响。';

  @override
  String get restOverBody => '该做下一组了。';

  @override
  String restOverBodyFor(String name) {
    return '下一组：$name';
  }

  @override
  String get finishWorkout => '结束训练';

  @override
  String get workoutFinished => '训练已结束';

  @override
  String get reopenWorkout => '重新打开';

  @override
  String get workoutEdit => '编辑';

  @override
  String get workoutEditing => '编辑中';

  @override
  String get workoutEditDone => '完成';

  @override
  String get workoutTimesAction => '日期和时间';

  @override
  String get workoutTimesTitle => '日期和时长';

  @override
  String get workoutTimesHint => '组会随训练一起移动。历史、纪录和提示都按新日期计算。';

  @override
  String get workoutTimesDay => '日期';

  @override
  String get workoutTimesStart => '开始时间';

  @override
  String get workoutTimesDuration => '时长';

  @override
  String get workoutTimesShorter => '缩短 5 分钟';

  @override
  String get workoutTimesLonger => '延长 5 分钟';

  @override
  String workoutTimesMinutes(int minutes) {
    return '$minutes 分钟';
  }

  @override
  String get freeWorkout => '训练';

  @override
  String get columnSet => '组';

  @override
  String get columnTarget => '目标';

  @override
  String get columnLastTime => '上次';

  @override
  String get columnPlan => '目标 · 上次';

  @override
  String get columnWeight => 'kg';

  @override
  String get columnWeightText => '负重';

  @override
  String columnAddedWeight(String unit) {
    return '+$unit';
  }

  @override
  String get bodyweightLoad => '自重';

  @override
  String bodyweightPlus(String load) {
    return '自重 +$load';
  }

  @override
  String get columnReps => '次数';

  @override
  String get columnSeconds => '秒';

  @override
  String get columnRir => 'RIR';

  @override
  String lastTime(String date) {
    return '上次 · $date';
  }

  @override
  String lastTimeAt(String date, int week) {
    return '上次 · $date · 第 $week 周';
  }

  @override
  String get firstTime => '第一次做这个动作';

  @override
  String previousSet(String value) {
    return '上次 $value';
  }

  @override
  String restLabel(String rest) {
    return '休息 $rest';
  }

  @override
  String yourNote(String date) {
    return '你的备注 · $date';
  }

  @override
  String get outsidePlan => '计划之外';

  @override
  String get logSet => '记录这组';

  @override
  String get unlogSet => '撤回这组';

  @override
  String holdSeconds(int seconds) {
    return '保持 $seconds 秒';
  }

  @override
  String get unknownExercise => '未知动作';

  @override
  String get extRowTitle => '从其他应用导入';

  @override
  String get extRowHint =>
      'Hevy、Strong、FitNotes、Fitbod、Sore Today 的 CSV 或旧版 SoreToday';

  @override
  String extPreviewTitle(String app) {
    return '从 $app 导入';
  }

  @override
  String extPreviewIntro(String app) {
    return '还没有保存任何内容。先检查要导入的内容，再导入。训练不属于任何计划，保留在 $app 中的名称。';
  }

  @override
  String get extGroupContents => '导入内容';

  @override
  String get extWorkouts => '训练';

  @override
  String get extSets => '组数';

  @override
  String get extDates => '日期';

  @override
  String extDateRange(String from, String to) {
    return '$from – $to';
  }

  @override
  String get extMatched => '匹配到的动作';

  @override
  String get extCreated => '新的自定义动作';

  @override
  String get extWalksGroup => '步行';

  @override
  String get extWalks => '包含步行';

  @override
  String extWalksHint(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '文件中有 $count 次训练只是步行。',
    );
    return '$_temp0';
  }

  @override
  String get extUnitGroup => '重量单位';

  @override
  String get extUnitHint => '文件没有说明重量单位。请选择当时记录用的单位。';

  @override
  String get extUnitKg => 'kg';

  @override
  String get extUnitLb => '磅';

  @override
  String extDistanceNote(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '本应用暂不保存距离：$count 组会失去距离数据。重量、次数和时间会导入。',
    );
    return '$_temp0';
  }

  @override
  String extSkippedNote(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 行没有日期、动作或测量值，不会导入。',
    );
    return '$_temp0';
  }

  @override
  String extUnmatchedGroup(int count) {
    return '动作库中没有（$count）';
  }

  @override
  String get extUnmatchedBody => '每个都会成为你的自定义动作。如果你知道是哪个动作，可以改选它。';

  @override
  String get extBecomesOwn => '新的自定义动作';

  @override
  String extPickedAs(String name) {
    return '作为“$name”';
  }

  @override
  String get extPick => '选择';

  @override
  String get extUnpick => '保留为自定义动作';

  @override
  String extImportButton(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '导入 $count 次训练',
    );
    return '$_temp0';
  }

  @override
  String extDoneBody(String app) {
    return '你的 $app 历史已在记录中。';
  }

  @override
  String get extAdded => '新训练';

  @override
  String get extUpdated => '已存在，已更新';

  @override
  String get extNewExercises => '新动作';

  @override
  String get extErrorTitle => '无法导入这个文件';

  @override
  String extErrorMissingColumn(String app, String column) {
    return '这不是 $app 的导出文件：缺少“$column”列。';
  }

  @override
  String extErrorLooksLike(String other) {
    return '看起来是 $other 的导出文件。请改选 $other。';
  }

  @override
  String extErrorEmpty(String app) {
    return '文件是空的。请重新从 $app 导出历史。';
  }

  @override
  String extErrorNoSets(String app) {
    return '这个 $app 导出文件中没有一行同时包含日期、动作和测量值。';
  }

  @override
  String extErrorUnreadable(String app) {
    return '无法读取文件。请选择从 $app 导出的 CSV 文件。';
  }

  @override
  String get extErrorAgain => '选择其他文件';

  @override
  String get extErrorClose => '关闭';

  @override
  String get extSaveFailed => '无法导入训练。没有任何更改。';

  @override
  String get shareMenu => '更多';

  @override
  String get shareAction => '分享';

  @override
  String get shareRoutines => '分享模板…';

  @override
  String get shareProgram => '分享计划';

  @override
  String get shareImport => '导入计划文件';

  @override
  String get shareChooseRoutines => '哪些模板？';

  @override
  String shareChooseButton(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '分享 $count 个模板',
      zero: '选择模板',
    );
    return '$_temp0';
  }

  @override
  String get shareFailed => '无法分享计划文件';

  @override
  String shareImportTitle(String name) {
    return '导入“$name”';
  }

  @override
  String get shareImportTitlePlain => '导入这个计划';

  @override
  String shareRoutineCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 个模板',
    );
    return '$_temp0';
  }

  @override
  String shareProgramCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 个计划',
    );
    return '$_temp0';
  }

  @override
  String get shareImportBody => '你已从这个文件添加过的模板或计划会更新，其余会新增。其他内容不变，文件中不包含训练记录。';

  @override
  String get shareImportButton => '导入';

  @override
  String shareImported(int added, int updated) {
    return '计划已导入：新增 $added，更新 $updated';
  }

  @override
  String get shareNotAPlan => '这不是 Sore Today 的计划文件';

  @override
  String get shareIsBackup => '这是完整备份。请在“设置 → 数据”中恢复。';

  @override
  String get shareNewer => '这个计划来自更新版本的应用。请先更新应用。';

  @override
  String get shareDamaged => '计划文件已损坏，无法读取';

  @override
  String get shareReadFailed => '无法读取文件';

  @override
  String get shareCardTitle => '分享训练';

  @override
  String get shareCardSquare => '方形';

  @override
  String get shareCardStory => '快拍';

  @override
  String get shareCardLight => '浅色';

  @override
  String get shareCardDark => '深色';

  @override
  String get shareCardHideWeights => '隐藏重量';

  @override
  String get shareCardHideBodyWeight => '隐藏体重';

  @override
  String get shareCardFailed => '无法分享图片';

  @override
  String shareCardBodyWeight(String weight) {
    return '体重 $weight';
  }

  @override
  String shareCardSets(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 组',
    );
    return '$_temp0';
  }

  @override
  String shareCardMore(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '还有 $count 个动作',
    );
    return '$_temp0';
  }

  @override
  String get shareCardImageLabel => '训练图片';

  @override
  String get gymSettingsGroup => '健身房';

  @override
  String get gymSettingsTitle => '健身房和器材';

  @override
  String get gymSettingsNone => '未设健身房：显示所有动作';

  @override
  String gymEquipmentCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 件器材',
      zero: '仅自重',
    );
    return '$_temp0';
  }

  @override
  String get gymListTitle => '健身房';

  @override
  String get gymListIntro => '勾选你的健身房有的器材。没有对应器材的动作不会打扰你。';

  @override
  String get gymListEmptyTitle => '还没有健身房';

  @override
  String get gymListEmptyBody => '添加你训练的地方，并勾选那里的器材。';

  @override
  String get gymAdd => '添加健身房';

  @override
  String get gymActive => '正在这里训练';

  @override
  String gymSetActive(String name) {
    return '在“$name”训练';
  }

  @override
  String get gymNone => '无健身房';

  @override
  String get gymNoneHint => '显示所有动作';

  @override
  String get gymNew => '新建健身房';

  @override
  String get gymEdit => '编辑健身房';

  @override
  String get gymName => '名称';

  @override
  String get gymNameHint => '家里、健身中心…';

  @override
  String get gymDefaultName => '我的健身房';

  @override
  String get gymPresets => '基于';

  @override
  String get gymPresetCommercial => '大型健身房';

  @override
  String get gymPresetCommercialHint => '什么都有';

  @override
  String get gymPresetHome => '家庭健身房';

  @override
  String get gymPresetHomeHint => '哑铃和训练凳';

  @override
  String get gymPresetBodyweight => '自重';

  @override
  String get gymPresetBodyweightHint => '无器材';

  @override
  String get gymEquipment => '器材';

  @override
  String gymSelectedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '已选 $count 项',
      zero: '未选择',
    );
    return '$_temp0';
  }

  @override
  String get gymSummaryEmpty => '还没有选择，所以只适合自重动作。请在下面勾选这个健身房有的器材。';

  @override
  String gymSummaryShowAll(int count) {
    return '显示全部 $count 项';
  }

  @override
  String get gymSummaryShowLess => '收起';

  @override
  String gymSummaryMore(int count) {
    return '还有 $count 项';
  }

  @override
  String get gymGroupFreeWeights => '自由重量';

  @override
  String get gymGroupMachines => '器械和绳索';

  @override
  String get gymGroupBodyweight => '自重';

  @override
  String get gymGroupAccessories => '配件';

  @override
  String gymGroupCount(int selected, int total) {
    return '$selected/$total';
  }

  @override
  String get gymSelectAll => '全选';

  @override
  String get gymSelectNone => '清除';

  @override
  String get gymCategoryFreeWeights => '自由重量';

  @override
  String get gymCategoryBenchesRacks => '训练凳和架子';

  @override
  String get gymCategoryCable => '绳索';

  @override
  String get gymCategoryMachines => '器械';

  @override
  String get gymCategoryBandsSuspension => '弹力带和悬挂训练';

  @override
  String get gymCategoryCardio => '有氧';

  @override
  String get gymCategoryAccessories => '配件';

  @override
  String get gymPresetHotel => '酒店';

  @override
  String get gymPresetHotelHint => '轻哑铃和有氧器械';

  @override
  String get gymPresetOutdoors => '户外';

  @override
  String get gymPresetOutdoorsHint => '公园里的单杠';

  @override
  String get gymSearchHint => '搜索器材';

  @override
  String gymSearchNone(String query) {
    return '没有与“$query”匹配的器材。';
  }

  @override
  String get gymWeights => '重量';

  @override
  String get gymWeightsHint => '这个健身房有哪些重量，建议会取整到这些重量。';

  @override
  String get gymWeightDumbbells => '哑铃';

  @override
  String get gymWeightKettlebells => '壶铃';

  @override
  String get gymWeightPlates => '杠铃杆和杠铃片';

  @override
  String get gymWeightStack => '器械配重片';

  @override
  String get gymWeightsUsual => '常规套装';

  @override
  String gymWeightsSummary(int count, String from, String to) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 种重量 · $from–$to',
    );
    return '$_temp0';
  }

  @override
  String get gymWeightsPick => '点选这个健身房有的重量。';

  @override
  String get gymWeightsUseUsual => '使用常规套装';

  @override
  String get gymWeightsDone => '完成';

  @override
  String get gymPlatesFromSettings => '与设置相同';

  @override
  String get gymPlatesOwn => '这个健身房有自己的杠铃杆和杠铃片';

  @override
  String get gymPlatesOwnHint => '否则使用设置中的杠铃杆和杠铃片。';

  @override
  String get gymPlatesBar => '杠铃杆';

  @override
  String get gymPlatesSizes => '杠铃片';

  @override
  String get gymStackFrom => '最轻';

  @override
  String get gymStackTo => '最重';

  @override
  String get gymStackStep => '档位';

  @override
  String gymStackSummary(String from, String to, String step) {
    return '$from–$to，每档 $step';
  }

  @override
  String get gymChipNone => '无健身房';

  @override
  String gymChipLabel(String name) {
    return '正在“$name”训练。更换健身房';
  }

  @override
  String get gymSwitchTitle => '你在哪里训练？';

  @override
  String get gymManage => '管理健身房';

  @override
  String get gymNote => '备注';

  @override
  String get gymNoteHint => '营业时间、缺什么器材…';

  @override
  String get gymMore => '更多';

  @override
  String get gymDuplicate => '复制';

  @override
  String gymCopyName(String name) {
    return '$name（副本）';
  }

  @override
  String get gymDelete => '删除健身房';

  @override
  String gymDeleteTitle(String name) {
    return '删除“$name”？';
  }

  @override
  String get gymDeleteBody => '你的训练会保留，只删除健身房和它的器材清单。';

  @override
  String gymFilterOn(String name) {
    return '仅显示“$name”能做的';
  }

  @override
  String gymFilterHidden(int count, String name) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '“$name”之外还有 $count 个',
    );
    return '$_temp0';
  }

  @override
  String get gymFilterShowAll => '显示所有动作';

  @override
  String gymMissing(String name, String equipment) {
    return '“$name”没有$equipment。';
  }

  @override
  String gymSuggested(String name) {
    return '在“$name”可以做';
  }

  @override
  String get gymSuggestedAny => '相同肌肉';

  @override
  String get gymSuggestedNone => '这里没有能练这块肌肉的动作。';

  @override
  String get gymChooseFromLibrary => '从相册选择';

  @override
  String get gymTrainedBefore => '练过';

  @override
  String get recTitle => '恢复';

  @override
  String get recAllFresh => '全部恢复好了';

  @override
  String get recAllFreshBody => '开始训练后，图上会显示哪里需要休息。';

  @override
  String get recFront => '正面';

  @override
  String get recBack => '背面';

  @override
  String get recLegendTired => '疲劳';

  @override
  String get recLegendFresh => '已恢复';

  @override
  String get recFresh => '已恢复';

  @override
  String recReadyIn(String time) {
    return '$time后恢复';
  }

  @override
  String recDaysHours(int days, int hours) {
    return '$days 天 $hours 小时';
  }

  @override
  String recDays(int days) {
    return '$days 天';
  }

  @override
  String recHours(int hours) {
    return '$hours 小时';
  }

  @override
  String get recUnderHour => '不到 1 小时';

  @override
  String recPercent(int percent) {
    return '$percent %';
  }

  @override
  String get recReady => '可以训练';

  @override
  String get recResting => '需要休息';

  @override
  String recCardFresh(String muscles) {
    return '已恢复：$muscles';
  }

  @override
  String recCardTired(String muscles) {
    return '恢复中：$muscles';
  }

  @override
  String get recOpenMap => '恢复图';

  @override
  String get recGenerate => '生成训练';

  @override
  String get recGenerateHint => '根据已恢复的肌肉和健身房的器材';

  @override
  String get recHowTitle => '估算方法';

  @override
  String get recHowBody => '吃力的组会让目标肌肉完全疲劳，辅助肌肉部分疲劳。小肌群约两天恢复，大肌群最多四天。';

  @override
  String get genGym => '健身房';

  @override
  String get genGymNone => '无健身房：所有动作';

  @override
  String get genManageGyms => '管理健身房';

  @override
  String get genMinutes => '时间';

  @override
  String get genFocusAuto => '自动';

  @override
  String get genFocusFullBody => '全身';

  @override
  String get genFocusUpper => '上肢';

  @override
  String get genFocusLower => '下肢';

  @override
  String get genFocusPush => '推';

  @override
  String get genFocusPull => '拉';

  @override
  String get genFocusLegs => '腿';

  @override
  String get genRirHint => '正式组会标明要保留几次';

  @override
  String genAutoPicked(String focus) {
    return '自动选择了“$focus”：今天恢复得最好';
  }

  @override
  String genSets(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 组',
    );
    return '$_temp0';
  }

  @override
  String genAbout(int minutes) {
    return '约 $minutes 分钟';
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
      other: '$count 组热身',
    );
    return '$_temp0';
  }

  @override
  String get genReplace => '替换';

  @override
  String get genRemove => '移除';

  @override
  String genReplaceTitle(String name) {
    return '替换“$name”';
  }

  @override
  String get genShuffle => '换一批';

  @override
  String get genStart => '开始训练';

  @override
  String get genStartFailed => '无法开始训练';

  @override
  String get genEmptyTitle => '没有可选的动作';

  @override
  String get genEmptyBody => '这个健身房没有适合这个部位的器材。换个健身房或部位试试。';

  @override
  String genWorkoutName(String focus) {
    return '$focus · 自动生成';
  }

  @override
  String get settingsGroupAppearance => '外观';

  @override
  String get settingsGroupUnits => '单位';

  @override
  String get settingsGroupTimer => '休息计时';

  @override
  String get settingsGroupWorkout => '训练';

  @override
  String get settingsGroupPlates => '配片计算器';

  @override
  String get settingsGroupProgram => '计划';

  @override
  String get settingsGroupData => '数据';

  @override
  String get settingsGroupAccount => '账户';

  @override
  String get settingsGroupAbout => '关于';

  @override
  String get settingsTheme => '主题';

  @override
  String get settingsThemeSystem => '跟随系统';

  @override
  String get settingsThemeLight => '浅色';

  @override
  String get settingsThemeDark => '深色';

  @override
  String get settingsWeightUnit => '重量单位';

  @override
  String get settingsUnitKg => '千克';

  @override
  String get settingsUnitLb => '磅';

  @override
  String get settingsUnitHint => '重量始终以千克保存，显示时再换算，切换单位不会改变你的记录。';

  @override
  String get settingsTimerEnabled => '休息计时';

  @override
  String get settingsTimerEnabledOn => '记录一组后自动开始。';

  @override
  String get settingsTimerEnabledOff => '已关闭，不会自动开始。';

  @override
  String get settingsTimerStyle => '样式';

  @override
  String get settingsTimerStyleNormal => '卡片';

  @override
  String get settingsTimerStyleMini => '迷你';

  @override
  String get settingsTimerStyleAutomatic => '自动';

  @override
  String get settingsTimerStyleNormalHint => '屏幕底部的完整卡片。';

  @override
  String get settingsTimerStyleMiniHint => '角落里的小圆圈。';

  @override
  String get settingsTimerStyleAutomaticHint => '先显示卡片，15 秒后缩成圆圈。';

  @override
  String get settingsTimerBeep => '声音';

  @override
  String get settingsTimerBeepOff => '关';

  @override
  String get settingsTimerBeepEnd => '结束';

  @override
  String get settingsTimerBeepLast5 => '5 秒';

  @override
  String get settingsTimerBeepLast10 => '10 秒';

  @override
  String get settingsTimerBeepOffHint => '无声音。';

  @override
  String get settingsTimerBeepEndHint => '休息结束时响一声。';

  @override
  String get settingsTimerBeepLast5Hint => '最后 5 秒和结束时都会响。手机锁屏时只有结束音。';

  @override
  String get settingsTimerBeepLast10Hint => '最后 10 秒和结束时都会响。手机锁屏时只有结束音。';

  @override
  String get settingsTimerLockedSilent => '允许通知';

  @override
  String get settingsTimerLockedSilentHint => '通知已关闭，所以手机锁屏或应用在后台时，休息结束不会有声音。';

  @override
  String get settingsTimerLowersAudio => '压低其他声音';

  @override
  String get settingsTimerLowersAudioHint => '计时器响时调低音乐或播客的音量。';

  @override
  String get settingsTimerVibration => '振动';

  @override
  String get settingsTimerVibrationHint => '休息结束时振动。';

  @override
  String get settingsExtraSets => '额外的组';

  @override
  String get settingsExtraSetsHint => '在训练中增加或移除正式组。';

  @override
  String get settingsProgressTips => '进步提示';

  @override
  String get settingsProgressTipsHint => '为热身组和正式组建议重量和次数。';

  @override
  String get settingsPlatesCalculator => '配片计算器';

  @override
  String get settingsPlatesCalculatorHint => '显示每侧该装哪些杠铃片。';

  @override
  String get settingsPlatesConfig => '杠铃杆和杠铃片';

  @override
  String settingsPlatesSummary(String bar, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$bar 杆 · $count 种片',
    );
    return '$_temp0';
  }

  @override
  String settingsPlatesUnitHint(String unit) {
    return '这里的单位都是 $unit。可在设置中更改单位。';
  }

  @override
  String get settingsPlatesGroupBars => '杠铃杆';

  @override
  String get settingsPlatesBarbell => '杠铃';

  @override
  String get settingsPlatesDumbbell => '哑铃杆';

  @override
  String get settingsPlatesDumbbellHint => '一只可装片哑铃的空杆。';

  @override
  String get settingsPlatesOtherBar => '其他杆';

  @override
  String get settingsPlatesOtherBarHint => 'EZ 杆或短杆。';

  @override
  String get settingsPlatesGroupPlates => '杠铃片';

  @override
  String get settingsPlatesListHint => '你能用的所有杠铃片规格。点按可移除。';

  @override
  String get settingsPlatesAdd => '添加';

  @override
  String get settingsPlatesAddHint => '新的杠铃片';

  @override
  String get settingsPlatesInvalid => '请输入大于零的重量。';

  @override
  String get settingsPlatesDuplicate => '这个杠铃片已在列表中。';

  @override
  String settingsPlatesRemove(String plate) {
    return '移除 $plate';
  }

  @override
  String get settingsPlatesRestore => '恢复默认';

  @override
  String get settingsShowSchedule => '每周日程';

  @override
  String get settingsShowScheduleHint => '显示训练日和休息日的日历，以及一周的安排。';

  @override
  String get settingsDataExport => '导出备份';

  @override
  String get settingsDataExportHint => '计划、动作、训练、备注、设置和健康数据都在一个文件里。';

  @override
  String get settingsAutoBackup => '自动备份';

  @override
  String settingsAutoBackupOffHint(String store) {
    return '已关闭。开启后，每完成一个动作和一次训练，都会更新你所选文件夹中的一个备份文件。其中不含健康数据、心率和来自 $store 的训练；“导出备份”包含这些。';
  }

  @override
  String settingsAutoBackupOnHint(String folder, String store) {
    return '已开启。每完成一个动作和一次训练，都会更新“$folder”中的备份文件。其中不含健康数据、心率和来自 $store 的训练。';
  }

  @override
  String settingsAutoBackupLastSaved(String folder, String store, String when) {
    return '已开启。每完成一个动作和一次训练，都会更新“$folder”中的备份文件。其中不含健康数据、心率和来自 $store 的训练。上次备份：$when。';
  }

  @override
  String settingsAutoBackupFolderLost(String folder) {
    return '无法再访问“$folder”。点按重新选择文件夹。';
  }

  @override
  String settingsAutoBackupFailed(String folder) {
    return '上次备份到“$folder”没有成功。点按重试。';
  }

  @override
  String get settingsAutoBackupSomeFolder => '你的文件夹';

  @override
  String get settingsAutoBackupNow => '立即备份';

  @override
  String get settingsAutoBackupChangeFolder => '选择其他文件夹';

  @override
  String get settingsAutoBackupTurnOff => '关闭';

  @override
  String settingsAutoBackupTurnedOn(String folder) {
    return '备份将保存到“$folder”';
  }

  @override
  String settingsAutoBackupSaved(String folder) {
    return '备份已保存到“$folder”';
  }

  @override
  String settingsAutoBackupNotSaved(String folder) {
    return '无法将备份保存到“$folder”';
  }

  @override
  String get settingsAutoBackupNoFolder => '无法打开该文件夹';

  @override
  String get settingsAutoBackupTurnedOff => '已关闭自动备份';

  @override
  String get settingsDataExportCsv => '导出 CSV';

  @override
  String get settingsDataExportCsvHint => '训练、体重、围度和身心数据，保存为表格文件。';

  @override
  String get settingsDataExportCsvEmpty => '还没有可导出的内容';

  @override
  String get settingsDataImport => '从文件导入';

  @override
  String get settingsDataImportHint => 'Sore Today 的备份或旧版 SoreToday 的导出文件。';

  @override
  String get settingsDataDeleteHistory => '删除训练历史';

  @override
  String get settingsDataDeleteHistoryHint => '删除所有训练和记录的组。';

  @override
  String get settingsDataDeleteEverything => '删除全部';

  @override
  String get settingsDataDeleteEverythingHint => '删除你的计划、训练、体重、围度和身心数据。设置会保留。';

  @override
  String get settingsDataExportFailed => '无法导出你的数据';

  @override
  String get settingsDataImportNotRecognised =>
      '这个文件既不是 Sore Today 备份，也不是 SoreToday 导出文件';

  @override
  String get settingsDataImportNewer => '这个备份来自更新版本的应用。请更新应用后重试。';

  @override
  String get settingsDataImportDamaged => '这个备份已损坏，无法读取。没有任何更改。';

  @override
  String get settingsDataImportFailed => '无法导入文件。没有任何更改。';

  @override
  String get settingsDataImportDoneTitle => '导入完成';

  @override
  String get settingsDataImportBackupBody => '备份已合并到现有内容；两边都有的内容以备份为准。';

  @override
  String settingsDataImportLegacyBody(String program) {
    return '“$program”现在是你正在执行的计划。';
  }

  @override
  String get settingsDataResultPrograms => '计划';

  @override
  String get settingsDataResultExercises => '动作';

  @override
  String get settingsDataResultWorkouts => '训练';

  @override
  String get settingsDataResultSets => '组数';

  @override
  String get settingsDataResultNotes => '备注';

  @override
  String get settingsDataResultSettings => '已沿用设置';

  @override
  String settingsDataWarnings(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '有 $count 项需要检查',
    );
    return '$_temp0';
  }

  @override
  String get settingsDataDone => '完成';

  @override
  String get settingsDataHistoryDeleted => '已删除训练历史';

  @override
  String get settingsDataEverythingDeleted => '已删除所有数据';

  @override
  String get settingsDataDeleteFailed => '无法删除。没有任何更改。';

  @override
  String get settingsDataDeleteHistoryTitle => '删除训练历史？';

  @override
  String get settingsDataDeleteHistoryBody => '所有训练和记录的组都会永久消失。计划、动作、备注和设置会保留。';

  @override
  String get settingsDataDeleteEverythingTitle => '删除全部？';

  @override
  String get settingsDataDeleteEverythingBody =>
      '计划、模板、动作、训练、备注、健身房、体重、围度、进度照片和身心数据都会永久消失，只保留设置。如果以后可能需要，请先导出备份；备份中不含照片。';

  @override
  String get settingsDataConfirmWord => '删除';

  @override
  String settingsDataConfirmPrompt(String word) {
    return '输入“$word”以确认';
  }

  @override
  String get settingsDataConfirmCancel => '取消';

  @override
  String get settingsDataConfirmDelete => '永久删除';

  @override
  String get settingsAccountTitle => '登录与同步';

  @override
  String get settingsAccountBody =>
      '登录后，你的训练会得到妥善保存，并在每台设备上保持一致。没有账户时，一切都只留在这部手机上。';

  @override
  String get settingsAccountApple => '通过 Apple 登录';

  @override
  String get settingsAccountGoogle => '通过 Google 登录';

  @override
  String get settingsAccountEmail => '通过电子邮件登录';

  @override
  String get accountTermsNote => '登录即表示你同意使用条款。隐私政策说明了保存哪些内容以及如何删除。';

  @override
  String accountTermsNoteOther(String name) {
    return '登录即表示你同意使用条款。$name 由他人运营，请向其了解如何处理你的数据。';
  }

  @override
  String get accountSignedIn => '已登录';

  @override
  String get accountSyncNow => '立即同步';

  @override
  String get accountSyncing => '正在同步…';

  @override
  String accountLastSynced(String time) {
    return '上次同步：$time';
  }

  @override
  String get accountNeverSynced => '尚未同步';

  @override
  String get accountSyncOffline => '没有网络连接。更改暂存在这部手机上，稍后上传。';

  @override
  String get accountSyncSignedOut => '登录已过期。请重新登录以继续同步。';

  @override
  String get accountSyncServer => '服务器没有接受更改。更改仍保存在这部手机上，请稍后重试。';

  @override
  String get accountSignOut => '退出登录';

  @override
  String get accountSignOutTitle => '退出登录？';

  @override
  String get accountSignOutBody => '你的数据会留在这部手机上。退出期间的更改会在你重新登录后上传。';

  @override
  String get accountDelete => '删除账户';

  @override
  String get accountDeleteTitle => '删除你的账户？';

  @override
  String get accountDeleteBody => '你的账户和同步到其中的所有内容都会从服务器永久删除。这部手机上的内容会保留。';

  @override
  String get accountDeleteDone => '账户已删除';

  @override
  String get accountSignInStaysTitle => '数据已删除，登录信息未删除';

  @override
  String accountSignInStaysOurs(String email) {
    return '你账户中的内容已全部删除，但无法删除用你的电子邮件地址创建的登录信息。请写信到 $email，我们会将其删除。';
  }

  @override
  String get accountSignInStaysOther =>
      '你账户中的内容已全部删除，但无法删除用你的电子邮件地址创建的登录信息。请联系这台服务器的运营者删除。';

  @override
  String get accountDeleteFailed => '无法删除账户。请联网后重试。';

  @override
  String get accountEmailHint => '电子邮件';

  @override
  String get accountEmailSend => '发送验证码';

  @override
  String accountEmailSent(String email) {
    return '我们已向 $email 发送验证码。请在这里输入，或在这部手机上打开邮件中的链接。';
  }

  @override
  String get accountCodeHint => '邮件中的验证码';

  @override
  String get accountCodeVerify => '登录';

  @override
  String get accountSignInWrongCode => '验证码无效。请检查，或重新获取一个。';

  @override
  String get accountSignInOffline => '没有网络连接。请联网后重试。';

  @override
  String get accountSignInFailed => '登录没有成功。请重试。';

  @override
  String get accountSwitchTitle => '这部手机上有另一个账户的数据';

  @override
  String get accountSwitchBody =>
      '这部手机上的训练属于之前登录的账户，不会与当前账户混在一起。如果想保留，请先备份，再用当前账户的数据替换。';

  @override
  String get accountSwitchBackup => '先备份';

  @override
  String get accountSwitchReplace => '替换为当前账户的数据';

  @override
  String get accountSwitchCancel => '重新退出登录';

  @override
  String get settingsAboutVersion => '版本';

  @override
  String settingsAboutVersionValue(String version, String build) {
    return '$version ($build)';
  }

  @override
  String get settingsAboutPrivacy => '隐私政策';

  @override
  String get settingsAboutTerms => '使用条款';

  @override
  String get settingsAboutSupport => '支持';

  @override
  String get settingsAboutHealth => '不是医疗设备';

  @override
  String get settingsAboutHealthHint => '准备度、恢复和生理年龄都是估算值。开始训练前或感到疼痛时，请咨询医生。';

  @override
  String get settingsAboutLicences => '许可证';

  @override
  String get settingsAboutLicencesHint => '本应用使用的开源软件。';

  @override
  String get mediaPlay => '播放动画';

  @override
  String get mediaPause => '暂停动画';

  @override
  String get mediaShow => '显示动作演示';

  @override
  String get mediaWrongPicture => '图片不对？';

  @override
  String get mediaPictureChoose => '选择正确的动作';

  @override
  String get mediaPictureNone => '不显示图片';

  @override
  String get tabToday => '今天';

  @override
  String get tabWorkouts => '训练';

  @override
  String get quickEmpty => '空白';

  @override
  String get quickSmart => '智能';

  @override
  String get quickCardio => '有氧';

  @override
  String get quickEmptyCaption => '边练边加';

  @override
  String quickSmartCaption(String what, int minutes) {
    return '$what · $minutes 分钟';
  }

  @override
  String get wkProgramTitle => '计划';

  @override
  String get wkAllPrograms => '所有计划';

  @override
  String planWeek(String unit, int week) {
    String _temp0 = intl.Intl.selectLogic(unit, {'cycle': '周期', 'other': '周'});
    return '第 $week $_temp0';
  }

  @override
  String wkWeekOf(String unit, int week, int weeks) {
    String _temp0 = intl.Intl.selectLogic(unit, {'cycle': '周期', 'other': '周'});
    String _temp1 = intl.Intl.selectLogic(unit, {'cycle': '周期', 'other': '周'});
    return '第 $week $_temp0，共 $weeks $_temp1';
  }

  @override
  String wkDaysAWeek(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '每周 $count 天',
    );
    return '$_temp0';
  }

  @override
  String wkCycleDone(String unit) {
    String _temp0 = intl.Intl.selectLogic(unit, {'cycle': '轮', 'other': '轮'});
    return '本$_temp0完成';
  }

  @override
  String get wkDayToday => '今天';

  @override
  String get wkDayUpNext => '接下来';

  @override
  String get wkOpenProgram => '打开计划';

  @override
  String get wkNoProgramTitle => '跟着计划训练';

  @override
  String get wkNoProgramBody => '计划会逐周安排：哪几天、哪些动作、多大强度。之后“今天”会显示每天的内容。';

  @override
  String get wkRoutinesTitle => '我的模板';

  @override
  String wkSeeAll(int count) {
    return '查看全部 $count 个';
  }

  @override
  String wkFolderLine(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '文件夹 · $count 个模板',
    );
    return '$_temp0';
  }

  @override
  String get wkNoRoutinesLine => '你自己的训练，随时可以开始。';

  @override
  String get wkPlansTitle => '从计划开始';

  @override
  String get wkReadyMade => '现成计划';

  @override
  String get wkReadyMadeSub => '可添加并改成自己的计划和模板';

  @override
  String get wkImport => '导入';

  @override
  String get wkImportSub => '计划文件、训练计划或你的历史';

  @override
  String get wkNewProgramSub => '从零搭建自己的周和训练日';

  @override
  String get wkImportPlanFile => '计划文件';

  @override
  String get wkImportPlanFileSub => '别人分享的模板或计划';

  @override
  String get wkImportProgram => '计划或 SoreToday 导出文件';

  @override
  String get wkImportProgramSub => '计划文件，或旧版应用中的全部内容';

  @override
  String get wkImportHistory => '其他应用的历史';

  @override
  String get wkImportHistorySub => 'Hevy、Strong、FitNotes 或 Fitbod';

  @override
  String get wkSearch => '搜索';

  @override
  String get wkSearchHint => '模板和计划';

  @override
  String wkSearchNothing(String query) {
    return '没有与“$query”匹配的内容';
  }

  @override
  String get wkActiveProgram => '正在执行';

  @override
  String get progressEmptyTitle => '你的进步会显示在这里';

  @override
  String get progressEmptyBody => '随着训练，图表、纪录、肌肉容量和恢复会逐渐填满。体重和围度随时可以在上方记录。';

  @override
  String get progressEmptyAction => '开始第一次训练';

  @override
  String gymChipToday(String name) {
    return '$name · 今天';
  }

  @override
  String get gymTodayTitle => '今天在哪里训练？';

  @override
  String get gymTodayYours => '你的健身房';

  @override
  String get gymTodayTravelling => '今天在外旅行';

  @override
  String gymUsualName(String name) {
    return '$name（常用）';
  }

  @override
  String gymMakeUsual(String name) {
    return '把“$name”设为常用健身房';
  }

  @override
  String get gymTravelHotel => '酒店健身房';

  @override
  String get gymTravelOutdoors => '公园或户外';

  @override
  String get gymTravelBodyweight => '无器材';

  @override
  String smartTodayMinutes(int minutes) {
    return '~$minutes 分钟';
  }

  @override
  String get smartTodaySetProfile => '设置目标，推荐更合适';

  @override
  String get smartTodayAdjust => '调整';

  @override
  String get todayPickDay => '选择其他训练日';

  @override
  String todayPickDayTitle(String unit, int week) {
    String _temp0 = intl.Intl.selectLogic(unit, {'cycle': '周期', 'other': '周'});
    return '第 $week $_temp0：选择训练日';
  }

  @override
  String todayPickDayOption(String day, String status) {
    return '$day · $status';
  }

  @override
  String get todayModeProgram => '计划';

  @override
  String get todayModeRoutine => '模板';

  @override
  String get todayModeSmart => '智能';

  @override
  String get todayNoProgramBody =>
      '计划会为你逐周安排：哪几天、哪些动作、多大强度。选一个现成的，或者用你的模板或智能训练来练。';

  @override
  String get todayEmptyWorkoutHint => '空白训练开始时没有动作，边练边加。';

  @override
  String get glanceStrength => '力量';

  @override
  String glanceOf(int done, int total) {
    return '$done/$total';
  }

  @override
  String glanceDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '天',
    );
    return '$_temp0';
  }

  @override
  String get glanceMinutes => '分钟';

  @override
  String get glanceRecovery => '恢复';

  @override
  String get glanceFresh => '已恢复';

  @override
  String get glanceAllReady => '所有肌肉都已恢复';

  @override
  String get glanceResting => '仍在恢复';

  @override
  String get tabProgress => '进步';

  @override
  String get tabProfile => '我的';

  @override
  String get workoutsHistory => '历史';

  @override
  String get exLinkLibrary => '关联动作库中的动作';

  @override
  String get exLinkedLibrary => '动作库动作';

  @override
  String get exUnlinkLibrary => '解除关联';

  @override
  String get exLinkPickLibrary => '从动作库选择动作';

  @override
  String get exHistoryAllWorkouts => '所有训练';

  @override
  String get exHistoryOutsidePrograms => '计划之外';

  @override
  String get exHistoryAllWeeks => '所有周';

  @override
  String get exHistoryFilterTitle => '显示训练';

  @override
  String get exHistoryWeekTitle => '周';

  @override
  String exHistoryWeek(int week) {
    return '第 $week 周';
  }

  @override
  String get libMuscleNeck => '颈部';

  @override
  String get libMuscleFrontDelts => '三角肌前束';

  @override
  String get libMuscleObliques => '腹斜肌';

  @override
  String get libMuscleSerratus => '前锯肌';

  @override
  String get libMuscleAbductors => '髋外展肌';

  @override
  String get libMuscleHipFlexors => '髋屈肌';

  @override
  String get libRegionChest => '胸部';

  @override
  String get libRegionBack => '背部';

  @override
  String get libRegionShoulders => '肩部';

  @override
  String get libRegionArms => '手臂';

  @override
  String get libRegionCore => '核心';

  @override
  String get libRegionLegs => '腿';

  @override
  String get libRegionCardio => '有氧';

  @override
  String get libRegionOther => '其他';

  @override
  String get libEqBodyweight => '自重';

  @override
  String get libEqBarbell => '杠铃';

  @override
  String get libEqDumbbell => '哑铃';

  @override
  String get libEqKettlebell => '壶铃';

  @override
  String get libEqEzBar => 'EZ 杆';

  @override
  String get libEqTrapBar => '六角杠';

  @override
  String get libEqCable => '绳索';

  @override
  String get libEqMachine => '器械';

  @override
  String get libEqSmithMachine => '史密斯机';

  @override
  String get libEqSledMachine => '腿举 / 哈克';

  @override
  String get libEqBand => '弹力带';

  @override
  String get libEqPullUpBar => '单杠';

  @override
  String get libEqDipStation => '双杠';

  @override
  String get libEqBench => '训练凳';

  @override
  String get libEqAddedWeight => '附加重量';

  @override
  String get libEqStabilityBall => '健身球';

  @override
  String get libEqMedicineBall => '药球';

  @override
  String get libEqBosu => 'BOSU 球';

  @override
  String get libEqFoamRoller => '泡沫轴';

  @override
  String get libEqAbWheel => '健腹轮';

  @override
  String get libEqRope => '绳';

  @override
  String get libEqCardioMachine => '有氧器械';

  @override
  String get libEqOther => '其他';

  @override
  String get libSourceAll => '全部';

  @override
  String get libSourceUsed => '用过';

  @override
  String get libSourceMine => '我的';

  @override
  String get libSourceLibrary => '动作库';

  @override
  String get libFilterMuscle => '肌肉';

  @override
  String get libFilterEquipment => '器材';

  @override
  String get libFilterAllMuscles => '所有肌肉';

  @override
  String get libFilterAnyEquipment => '所有器材';

  @override
  String get libFilterClear => '清除';

  @override
  String get libNoMuscle => '无';

  @override
  String get libFieldSecondary => '也会练到';

  @override
  String get libChoose => '选择';

  @override
  String get libDone => '完成';

  @override
  String get libSteps => '动作步骤';

  @override
  String get libNoVideo => '还没有视频';

  @override
  String get libAddVideo => '添加视频链接';

  @override
  String get libVideoLink => '视频链接';

  @override
  String get libVideoSheetBody => '粘贴 YouTube 链接，动作就会显示预览。';

  @override
  String get libVideoHint => 'https://youtu.be/…';

  @override
  String get libVideoRemove => '移除链接';

  @override
  String get libPickerTitle => '选择动作';

  @override
  String get libPickerRecent => '最近';

  @override
  String get libPickerOther => '其他动作';

  @override
  String get libPickerDetails => '动作详情';

  @override
  String libShowResults(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '查看 $count 个动作',
      zero: '没有动作',
    );
    return '$_temp0';
  }

  @override
  String libFilterMuscleCount(int count) {
    return '$count 块肌肉';
  }

  @override
  String libFilterEquipmentCount(int count) {
    return '器材 · $count';
  }

  @override
  String libStepCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 个步骤',
    );
    return '$_temp0';
  }

  @override
  String libPickerCreate(String name) {
    return '创建“$name”';
  }

  @override
  String get actionSave => '保存';

  @override
  String get actionDelete => '删除';

  @override
  String get statRecord => '个人纪录';

  @override
  String statMinutes(int minutes) {
    return '$minutes 分钟';
  }

  @override
  String statHoursMinutes(int hours, String minutes) {
    return '$hours 小时 $minutes 分钟';
  }

  @override
  String statReps(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 次',
    );
    return '$_temp0';
  }

  @override
  String statWorkouts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 次训练',
    );
    return '$_temp0';
  }

  @override
  String get statToday => '今天';

  @override
  String get statYesterday => '昨天';

  @override
  String statDaysAgo(int days) {
    return '$days 天前';
  }

  @override
  String statCycleWeek(int cycle, int week) {
    return '第 $cycle 轮 · 第 $week 周';
  }

  @override
  String get muscleChest => '胸部';

  @override
  String get muscleBack => '背部';

  @override
  String get muscleLats => '背阔肌';

  @override
  String get muscleMidBack => '中背部';

  @override
  String get muscleLowerBack => '下背部';

  @override
  String get muscleTraps => '斜方肌';

  @override
  String get muscleShoulders => '肩部';

  @override
  String get muscleSideDelts => '三角肌中束';

  @override
  String get muscleRearDelts => '三角肌后束';

  @override
  String get muscleBiceps => '肱二头肌';

  @override
  String get muscleTriceps => '肱三头肌';

  @override
  String get muscleForearms => '前臂';

  @override
  String get muscleAbs => '腹肌';

  @override
  String get muscleGlutes => '臀肌';

  @override
  String get muscleQuads => '股四头肌';

  @override
  String get muscleHamstrings => '腘绳肌';

  @override
  String get muscleAdductors => '内收肌';

  @override
  String get muscleCalves => '小腿';

  @override
  String get muscleLegs => '腿';

  @override
  String get muscleFullBody => '全身';

  @override
  String get muscleCardio => '有氧';

  @override
  String get muscleWeakPoint => '薄弱部位';

  @override
  String get muscleOther => '其他';

  @override
  String get exSearchHint => '搜索动作';

  @override
  String get exFilterUsed => '我用过的';

  @override
  String get exGroupAlphabet => 'A–Z';

  @override
  String get exGroupMuscle => '肌肉';

  @override
  String exCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 个动作',
    );
    return '$_temp0';
  }

  @override
  String get exNeverDone => '还没做过';

  @override
  String get exOwn => '自定义';

  @override
  String get exArchived => '已删除';

  @override
  String get exAdd => '新建动作';

  @override
  String get exEdit => '编辑动作';

  @override
  String get exDelete => '删除动作';

  @override
  String get exFieldName => '名称';

  @override
  String get exFieldNameHint => '例如：绳索 Y 字上举';

  @override
  String get exFieldMuscle => '肌群';

  @override
  String get exFieldPhoto => '照片';

  @override
  String get exPhotoChange => '更改';

  @override
  String get exPhotoRemove => '移除';

  @override
  String get exPhotoNotSaved => '动作已保存，但照片没有保存。请重新添加照片。';

  @override
  String get exPhotoShow => '显示照片';

  @override
  String get exPhotoPrivacy => '只留在这部手机上，不会同步，也不会进入本应用的备份和导出文件。';

  @override
  String get exFieldVideo => '视频链接';

  @override
  String get exFieldVideoHint => 'YouTube 链接（可选）';

  @override
  String get exFieldMeasure => '记录方式';

  @override
  String get exMeasureWeight => '重量 × 次数';

  @override
  String get exMeasureTime => '时间';

  @override
  String get exMeasureText => '文字';

  @override
  String get exMeasureWeightHelp => '重量和次数。';

  @override
  String get exMeasureTimeHelp => '用秒数代替次数，例如平板支撑。';

  @override
  String get exMeasureTextHelp => '用文字代替重量，例如弹力带的颜色。';

  @override
  String get exMeasureChoice => '列表';

  @override
  String get exMeasureChoiceHelp => '每组从你自己的列表中选择负重，例如弹力带颜色。次数仍为数字。';

  @override
  String get choiceValues => '数值（按顺序）';

  @override
  String get choiceLaterIs => '列表越往下';

  @override
  String get choiceHarder => '越难';

  @override
  String get choiceEasier => '越轻松';

  @override
  String get choiceAdd => '添加数值';

  @override
  String get choiceNewHint => '新数值，例如：绿色';

  @override
  String get choiceLabelHint => '名称';

  @override
  String choiceRemove(String label) {
    return '移除“$label”';
  }

  @override
  String choiceColour(String label) {
    return '“$label”的颜色';
  }

  @override
  String get choiceNoColour => '无颜色';

  @override
  String get choiceEmpty => '按顺序添加可选的数值。';

  @override
  String get choiceUseSaved => '使用已有列表';

  @override
  String get choiceSave => '保存列表';

  @override
  String get choiceSaveTitle => '保存这个列表';

  @override
  String get choiceSaveBody => '保存的列表可用于任何计划，每个计划都有自己的副本。';

  @override
  String get choiceSaveName => '列表名称';

  @override
  String choiceSaved(String name) {
    return '已保存为“$name”';
  }

  @override
  String get choiceBuiltIn => '内置';

  @override
  String get choiceYourLists => '你的列表';

  @override
  String get choiceResistanceBands => '弹力带（颜色）';

  @override
  String get choiceAssistanceBands => '助力带（颜色）';

  @override
  String choiceListSummary(int count, String direction) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 个数值 · $direction',
    );
    return '$_temp0';
  }

  @override
  String get choiceHarderDown => '越往下越难';

  @override
  String get choiceEasierDown => '越往下越轻松';

  @override
  String choiceDeleteSaved(String name) {
    return '删除“$name”';
  }

  @override
  String get choicePick => '选择数值';

  @override
  String get choiceNoList => '这个动作还没有列表。请在计划中添加数值。';

  @override
  String get choiceClear => '清除';

  @override
  String choiceTip(int reps, String from, String value) {
    return '上次用$from做了 $reps 次：试试$value';
  }

  @override
  String get choiceRecordHardest => '最难的数值';

  @override
  String get choiceRecordMostReps => '各数值的最多次数';

  @override
  String get choiceProgressHint => '每次训练中最难的数值；越高越难。';

  @override
  String choiceRepsAt(int reps) {
    return '$reps 次';
  }

  @override
  String get exNameRequired => '请给动作起个名称';

  @override
  String get exVideoInvalid => '这看起来不是链接';

  @override
  String exDeleteTitle(String name) {
    return '删除“$name”？';
  }

  @override
  String get exDeleteBody => '它会从动作列表中消失。做过它的训练保持不变。';

  @override
  String get exEmptyTitle => '还没有动作';

  @override
  String get exEmptyBody => '导入计划，或添加自己的动作。';

  @override
  String get exNoMatchTitle => '没有找到';

  @override
  String get exNoMatchBody => '换个名称，或清除筛选条件。';

  @override
  String get exClearFilters => '清除筛选';

  @override
  String get exWatchVideo => '观看视频';

  @override
  String get exOpenVideo => '打开视频';

  @override
  String get exCoachNote => '来自计划';

  @override
  String get exAlternatives => '替代动作';

  @override
  String get exNotes => '我的备注';

  @override
  String get exAddNote => '添加备注';

  @override
  String get exEditNote => '编辑备注';

  @override
  String get exNoteHint => '座椅高度、握法、注意事项…';

  @override
  String get exNoNotes => '把器械设置、握法和要点记在这里，下次用得上。';

  @override
  String get exNoteEdited => '已编辑';

  @override
  String get exDeleteNote => '删除备注';

  @override
  String exShowAllNotes(int count) {
    return '显示全部（$count）';
  }

  @override
  String get exShowLess => '收起';

  @override
  String get exRecords => '纪录';

  @override
  String get exRecordWeight => '最重';

  @override
  String get exRecordOneRm => '估算 1RM';

  @override
  String get exRecordReps => '最多次数';

  @override
  String get exRecordVolume => '最佳容量';

  @override
  String get exProgress => '进步';

  @override
  String get exChartOneRm => '估算 1RM';

  @override
  String get exChartTopSet => '最重组';

  @override
  String get exChartVolume => '容量';

  @override
  String get exChartNeedsData => '再练一次，这里就会显示趋势。';

  @override
  String get exChartNoData => '还没有记录重量。';

  @override
  String get exHistory => '历史';

  @override
  String get exNoHistoryTitle => '还没练过';

  @override
  String get exNoHistoryBody => '记录这个动作后，每一组都会显示在这里。';

  @override
  String get histViewWorkouts => '训练';

  @override
  String get histViewCalendar => '日历';

  @override
  String get histViewProgress => '进步';

  @override
  String get histThisWeek => '本周';

  @override
  String get histThisMonth => '本月';

  @override
  String get histTotal => '总计';

  @override
  String histRecords(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 项纪录',
    );
    return '$_temp0';
  }

  @override
  String get histUnfinished => '未结束';

  @override
  String get histEmptyTitle => '还没有训练';

  @override
  String get histEmptyBody => '你完成的每次训练都会显示在这里，包括组数、纪录和长期进步。';

  @override
  String get histEmptyImport => '导入以前的训练';

  @override
  String get histNoWorkoutThatDay => '这天没有训练。';

  @override
  String get histPrevMonth => '上个月';

  @override
  String get histNextMonth => '下个月';

  @override
  String get histTrainingDays => '训练日';

  @override
  String get histPerWeek => '每周天数';

  @override
  String get histStreak => '连续周数';

  @override
  String get histExercisesTrained => '动作';

  @override
  String get histWeeklyVolume => '每周容量';

  @override
  String get histWeeklyVolumeSub => '重量 × 次数，最近 12 周';

  @override
  String get histConsistency => '坚持程度';

  @override
  String get histConsistencySub => '每周训练天数';

  @override
  String histDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 天',
    );
    return '$_temp0';
  }

  @override
  String get histMuscleSets => '各肌群组数';

  @override
  String get histRangeThisWeek => '本周';

  @override
  String get histRangeLastWeek => '上周';

  @override
  String get histRangeFourWeeks => '4 周';

  @override
  String get histMuscleFourWeeksSub => '最近四周的每周平均值';

  @override
  String get histMuscleNone => '这段时间没有记录。';

  @override
  String get actTitle => '活动';

  @override
  String get actWorkouts => '训练';

  @override
  String get actPerWeek => '每周';

  @override
  String get actCurrentRun => '当前连续';

  @override
  String get actLongestRun => '最长连续';

  @override
  String actWeeks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '周连续',
    );
    return '$_temp0';
  }

  @override
  String get actYearEmpty => '这一年没有训练。';

  @override
  String get actTapDay => '点按图上的某天查看当天的训练。';

  @override
  String actDaySets(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 个正式组',
    );
    return '$_temp0';
  }

  @override
  String get actOlderYear => '上一年';

  @override
  String get actNewerYear => '下一年';

  @override
  String get actLegendHint => '颜色深浅表示正式组数';

  @override
  String get actLegendFewer => '更少';

  @override
  String get actLegendMore => '更多';

  @override
  String actCardYear(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '今年 $count 次训练',
    );
    return '$_temp0';
  }

  @override
  String actCardRun(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '已连续 $count 周',
      zero: '暂无连续周',
    );
    return '$_temp0';
  }

  @override
  String get volTitle => '肌肉容量';

  @override
  String get volRangeCustom => '自定义';

  @override
  String get volAveragePerWeek => '每周平均';

  @override
  String get volMuscles => '肌肉';

  @override
  String get volSetsPerWeek => '每周组数 · 与之前相比';

  @override
  String get volRangeHint =>
      '浅色区间表示每周 10–20 组，想让肌肉生长的人多在这个范围。这是参考，不是定论：适合你的量取决于你的训练。';

  @override
  String get volNotTrained => '这段时间没练过';

  @override
  String get volHowTitle => '组数怎么算';

  @override
  String get volHowBody =>
      '一个正式组对动作的主要肌肉算一组，对辅助肌肉算半组。递减组等接续前一组的组算半组；热身不算。力竭组与其他组一样计算。';

  @override
  String get volLegendUnit => '每周组数';

  @override
  String volSourcesTotal(String sets) {
    return '这段时间共 $sets 组';
  }

  @override
  String get volSourcesNone => '这段时间没有动作练到这块肌肉。';

  @override
  String get volSourcesExercises => '动作';

  @override
  String get volSourcesWorkouts => '训练';

  @override
  String volSets(String sets) {
    return '$sets 组';
  }

  @override
  String get volCardNone => '本周还没有记录。';

  @override
  String volCardTop(String muscles) {
    return '本周：$muscles';
  }

  @override
  String get histDuration => '时长';

  @override
  String get histSetsLabel => '组数';

  @override
  String get histVolume => '容量';

  @override
  String get histRecordsLabel => '纪录';

  @override
  String get histEditWorkout => '编辑训练';

  @override
  String get histDeleteWorkout => '删除训练';

  @override
  String get histDeleteTitle => '删除这次训练？';

  @override
  String histDeleteBody(int sets) {
    return '其中记录的所有组（$sets）也会删除。此操作无法撤销。';
  }

  @override
  String get histNotFound => '这次训练已经不在了。';

  @override
  String get histNoteThatDay => '当天的备注';

  @override
  String get histWorkoutDeleted => '训练已删除';

  @override
  String get tabExercises => '动作';

  @override
  String get effortRir => 'RIR';

  @override
  String get effortRpe => 'RPE';

  @override
  String rpeTarget(String rpe) {
    return 'RPE $rpe';
  }

  @override
  String get editRpeTooltip => '强度目标（RPE）';

  @override
  String get editRpeNone => '无 RPE';

  @override
  String get editRpeNoneLong => '无 RPE 目标';

  @override
  String get editRpeFailure => 'RPE 10 · 力竭';

  @override
  String tipDeloadBannerRpe(String rpe) {
    return '减载 · RPE 不超过 $rpe。今天练轻一点。';
  }

  @override
  String get genRpe => 'RPE 目标';

  @override
  String get smartTitle => '智能训练';

  @override
  String get smartTodayCard => '今天练什么？';

  @override
  String get smartTodayCardBody => '根据你的健身房、目标和恢复情况安排';

  @override
  String get smartChoice => '今天';

  @override
  String get smartChoiceAuto => '推荐';

  @override
  String get smartChoiceMuscles => '选择肌肉';

  @override
  String get smartMusclesTitle => '要练的肌肉';

  @override
  String get smartMusclesDone => '完成';

  @override
  String get smartMusclesNone => '未选择';

  @override
  String smartMusclesMore(String names, int count) {
    return '$names 等（另 $count 个）';
  }

  @override
  String smartWhyAuto(String day) {
    return '$day推荐：已恢复且本周还差得最多的肌肉';
  }

  @override
  String smartWhySplit(String day) {
    return '你的$day日';
  }

  @override
  String get smartWhyMuscles => '你选择的肌肉';

  @override
  String smartTargetShort(int percent, int sets, int target) {
    return '$percent% · $sets/$target 组';
  }

  @override
  String get smartTargetLegend => '恢复百分比 · 本周已做的正式组/每周目标';

  @override
  String smartEstimate(int minutes, int available) {
    return '约 $minutes 分钟，可用 $available 分钟';
  }

  @override
  String get smartSupersets => '为了赶上时间，动作被组合成超级组';

  @override
  String smartLoad(String weight, String unit) {
    return '$weight $unit';
  }

  @override
  String get smartLoadProgression => '下一档';

  @override
  String get smartLoadMax => '根据你的最佳组';

  @override
  String get smartLoadRelated => '根据相似动作';

  @override
  String get smartLoadStarter => '第一次做，从轻开始';

  @override
  String smartFirstNote(String weight) {
    return '第一次做：从 $weight 左右开始，找到还能保留两次的重量。';
  }

  @override
  String get smartActions => '动作选项';

  @override
  String smartSupersetTag(String group) {
    return '超级组 $group';
  }

  @override
  String get smartActionSets => '更改组数';

  @override
  String get smartActionUp => '上移';

  @override
  String get smartActionDown => '下移';

  @override
  String get smartActionLess => '减少推荐';

  @override
  String get smartActionNever => '不再推荐';

  @override
  String get smartSetsTitle => '正式组';

  @override
  String get smartAdd => '添加动作';

  @override
  String get smartSaveRoutine => '保存为模板';

  @override
  String get smartSaved => '已保存到你的模板';

  @override
  String smartLessDone(String name) {
    return '“$name”会更少出现';
  }

  @override
  String smartNeverDone(String name) {
    return '不会再推荐“$name”';
  }

  @override
  String get smartConditioning => '体能训练';

  @override
  String smartConditioningLine(int minutes) {
    return '最后做 $minutes 分钟有氧';
  }

  @override
  String get smartCardioWarmUp => '热身有氧';

  @override
  String smartCardioWarmUpLine(int minutes) {
    return '力量训练前轻松做 $minutes 分钟';
  }

  @override
  String get smartCardioZone2 => '2 区有氧';

  @override
  String smartCardioZone2Line(int minutes) {
    return '最后在 2 区轻松做 $minutes 分钟';
  }

  @override
  String get smartCardioAdd => '添加有氧';

  @override
  String get smartCardioChoose => '这次训练的有氧';

  @override
  String get smartCardioAuto => '适合你的目标';

  @override
  String get smartCardioAutoHint => '根据你的目标和时间选择';

  @override
  String get smartCardioWarmUpHint => '第一个动作前轻松活动几分钟';

  @override
  String get smartCardioFinisherHint => '力量训练后短而强；腿累时会放轻松';

  @override
  String get smartCardioZone2Hint => '轻松做 15 到 20 分钟，提升耐力并帮助减脂';

  @override
  String get smartCardioNone => '无有氧';

  @override
  String get smartAdaptedTitle => '今天的计划，已按这个健身房调整';

  @override
  String smartAdaptedBody(String day, String program, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '“$program”的$day：肌肉和组数不变，$count 个动作换成了这个健身房能做的。',
    );
    return '$_temp0';
  }

  @override
  String smartAdaptedPaused(String day, String program) {
    return '“$program”的$day：计划已暂停，这一天按单独的训练进行。';
  }

  @override
  String smartAdaptedSwap(String from, String to) {
    return '$from → $to';
  }

  @override
  String get smartAdaptedStart => '开始调整后的训练';

  @override
  String get smartProfileHint => '设置目标和经验，训练更合适';

  @override
  String smartGoal(String goal) {
    return '目标：$goal';
  }

  @override
  String smartWorkoutName(String title) {
    return '智能 · $title';
  }

  @override
  String get profileTitle => '训练档案';

  @override
  String get profileGoal => '目标';

  @override
  String get profileGoalLoseFat => '减脂';

  @override
  String get profileGoalGeneralFitness => '综合健身';

  @override
  String get profileGoalBuildMuscle => '增肌';

  @override
  String get profileGoalGetStronger => '增强力量';

  @override
  String get profileLevel => '经验';

  @override
  String get profileLevelBeginner => '新手';

  @override
  String get profileLevelIntermediate => '中级';

  @override
  String get profileLevelAdvanced => '高级';

  @override
  String get profileDays => '每周天数';

  @override
  String get profileMinutes => '通常时长';

  @override
  String get profileSplit => '分化';

  @override
  String get profileSplitAuto => '自动';

  @override
  String get profileSplitFullBody => '全身';

  @override
  String get profileSplitUpperLower => '上肢 / 下肢';

  @override
  String get profileSplitPushPullLegs => '推 / 拉 / 腿';

  @override
  String profileSplitAutoHint(String split, int days) {
    return '自动：每周 $days 天时采用$split';
  }

  @override
  String get profileRir => '正式组的强度目标';

  @override
  String get profileRirHint => '正式组会有 RIR（或 RPE）目标，热身组没有。';

  @override
  String get profileVariety => '动作多样性';

  @override
  String get profileVarietyLow => '低';

  @override
  String get profileVarietyMedium => '中';

  @override
  String get profileVarietyHigh => '高';

  @override
  String get profileVarietyHint => '低：保留你常做的动作；高：每次训练都会变化';

  @override
  String get profileExercises => '动作偏好';

  @override
  String get profileExercisesEmpty => '在智能训练中标记动作：最爱、少一点或从不。';

  @override
  String get profilePrefFavorite => '最爱';

  @override
  String get profilePrefLess => '少一点';

  @override
  String get profilePrefNever => '从不';

  @override
  String get profilePrefClear => '无偏好';

  @override
  String get profileSettingsGroup => '训练';

  @override
  String profileSettingsSubtitle(String goal, int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$goal · 每周 $days 天',
    );
    return '$_temp0';
  }

  @override
  String get settingsDistanceUnit => '距离单位';

  @override
  String get settingsDistanceKm => '千米（km）';

  @override
  String get settingsDistanceMi => '英里（mi）';

  @override
  String get settingsWeightStep => '建议重量的档位';

  @override
  String get settingsWeightStepUsual => '自动';

  @override
  String get settingsWeightStepHint =>
      '建议重量（热身、进阶、智能训练、手表）会取整到这个档位，例如选 1 kg 就不会出现 17.5 kg。“自动”先用你健身房的重量，其次是你的杠铃片，最后是 2.5 kg（5 磅）。健身房列出的重量始终优先。你随时可以输入任何重量，记录不会改变。';

  @override
  String get settingsDistanceHint => '距离始终以米保存。在你选择单位之前，会跟随重量单位。';

  @override
  String get settingsTrackEffort => '记录强度（RIR/RPE）';

  @override
  String get settingsTrackEffortOn => '计划设了目标的正式组会询问保留次数。';

  @override
  String get settingsTrackEffortOff =>
      '这里和手表上都没有强度列、目标或提问。进步按次数和重量计算。以前记录的强度会保留。';

  @override
  String get planEffortLabel => '强度记录（RIR/RPE）';

  @override
  String get planEffortSetting => '与设置相同';

  @override
  String get planEffortOn => '开';

  @override
  String get planEffortOff => '关';

  @override
  String get planEffortSettingOnHelp => '与设置相同，目前已开启强度记录。';

  @override
  String get planEffortSettingOffHelp => '与设置相同，目前已关闭强度记录。';

  @override
  String get planEffortOnHelp => '无论设置如何，这里的正式组都会显示并询问强度。';

  @override
  String get planEffortOffHelp => '这里没有强度目标和提问；进步按次数和重量计算。已设置的目标会保留。';

  @override
  String get settingsEffortScale => '强度标准';

  @override
  String get settingsEffortRir => 'RIR';

  @override
  String get settingsEffortRpe => 'RPE';

  @override
  String get settingsEffortHint =>
      'RIR 表示还能再做几次，RPE 用 10 分制评估强度：RPE 等于 10 减 RIR，所以 RIR 2 就是 RPE 8。切换只改变强度的显示和输入方式，不会改变你的记录。';

  @override
  String get columnTime => '时间';

  @override
  String cardioPace(String pace, String unit) {
    return '$pace /$unit';
  }

  @override
  String cardioSpeed(String speed, String unit) {
    return '$speed $unit/小时';
  }

  @override
  String get cardioTimeHint => '分:秒';

  @override
  String get stopwatchStart => '开始秒表';

  @override
  String get stopwatchStop => '停止秒表';

  @override
  String get inputCardio => '有氧';

  @override
  String get inputDistance => '时间 + 距离';

  @override
  String get exMeasureDistance => '时间和距离';

  @override
  String get exMeasureDistanceHelp => '跑步、骑行、划船等有氧；配速和速度会自动算出。';

  @override
  String get editCardioTimeHint => '时间，例如 20:00';

  @override
  String editDistanceHint(String unit) {
    return '距离（$unit）';
  }

  @override
  String get exRecordDistance => '最远';

  @override
  String get exRecordDuration => '最长时间';

  @override
  String get exRecordPace => '最佳配速';

  @override
  String get exChartDistance => '距离';

  @override
  String get exChartDuration => '时间';

  @override
  String get exChartPace => '配速';

  @override
  String get exChartNoCardio => '还没有记录时间或距离。';

  @override
  String get summaryDistance => '距离';

  @override
  String get summaryCardioTime => '有氧时间';

  @override
  String get histDistance => '距离';

  @override
  String get webToolsTitle => 'MCP 和 API';

  @override
  String get webToolsSubtitle => '在网页上连接助手或创建 API 密钥';

  @override
  String get webToolsFailed => '网页没有打开。请联网后重试。';

  @override
  String get cardioTitle => '有氧';

  @override
  String get cardioTodayTitle => '今天的有氧';

  @override
  String get cardioWeekTitle => '本周';

  @override
  String get cardioProgressTitle => '有氧进步';

  @override
  String get cardioStartSession => '开始有氧';

  @override
  String get cardioOptional => '可选';

  @override
  String get cardioSettingsTitle => '有氧设置';

  @override
  String get cardioSettingsOpen => '有氧设置';

  @override
  String cardioSessionTitle(String type, String modality) {
    return '$type · $modality';
  }

  @override
  String cardioMinutes(int minutes) {
    return '$minutes 分钟';
  }

  @override
  String get cardioModRun => '户外跑步';

  @override
  String get cardioModTreadmill => '跑步机';

  @override
  String get cardioModRowing => '划船机';

  @override
  String get cardioModBike => '健身车';

  @override
  String get cardioModAirBike => '风阻单车';

  @override
  String get cardioModElliptical => '椭圆机';

  @override
  String get cardioModStairs => '爬楼机';

  @override
  String get cardioModSkiErg => '滑雪机';

  @override
  String get cardioModJumpRope => '跳绳';

  @override
  String get cardioModWalk => '步行';

  @override
  String get cardioTypeEasy => '轻松';

  @override
  String get cardioTypeLong => '长距离';

  @override
  String get cardioTypeTempo => '节奏';

  @override
  String get cardioTypeIntervals => '间歇';

  @override
  String get cardioTypeHills => '坡道';

  @override
  String get cardioTypeHiit => 'HIIT';

  @override
  String get cardioTypeRecoveryWalk => '恢复性步行';

  @override
  String get cardioTypeRunWalk => '跑走结合';

  @override
  String get cardioSegWarmup => '热身';

  @override
  String get cardioSegSteady => '匀速';

  @override
  String get cardioSegWork => '发力';

  @override
  String get cardioSegRecovery => '恢复';

  @override
  String get cardioSegCooldown => '放松';

  @override
  String get cardioSegRun => '跑步';

  @override
  String get cardioSegWalk => '步行';

  @override
  String cardioEffort(int effort) {
    return '强度 $effort/10';
  }

  @override
  String cardioZone(int zone) {
    return '$zone 区';
  }

  @override
  String cardioIncline(String incline) {
    return '坡度 $incline %';
  }

  @override
  String cardioRepeats(int count, String what) {
    return '$count × $what';
  }

  @override
  String get cardioWhyHard => '本周该做一次高强度有氧了。';

  @override
  String get cardioWhyEasy => '轻松的有氧能打好基础。';

  @override
  String get cardioWhyLegs => '力量训练后你的腿还没恢复，所以今天轻松做，让腿歇歇。';

  @override
  String get cardioWhyBeforeKey => '重要的活动快到了，所以今天轻松做，让腿歇歇。';

  @override
  String get cardioWhyPlanned => '这是你今天的安排。';

  @override
  String get cardioWhyAfterHard => '昨天强度高，所以今天轻松做。';

  @override
  String get cardioWhyWeekDone => '本周的有氧已经完成，这次是额外的。';

  @override
  String get cardioWhyRunWalk => '你的跑走计划的下一步。';

  @override
  String get cardioPacesOwn => '根据你最近的成绩给出配速';

  @override
  String get cardioPacesDefault => '在你记录跑步之前使用新手配速';

  @override
  String get cardioByEffort => '按感觉来：记录一次带距离的有氧即可获得配速';

  @override
  String cardioWeekSessions(int done, int total) {
    return '$done/$total 次';
  }

  @override
  String cardioWeekMinutes(int done, int total) {
    return '$done/$total 分钟';
  }

  @override
  String cardioWeekStreak(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '此前已连续 $count 周',
      zero: '第一周',
    );
    return '$_temp0';
  }

  @override
  String get cardioMixHard => '高强度';

  @override
  String get cardioMixEasy => '轻松';

  @override
  String get cardioTrainOn => '使用';

  @override
  String get cardioSuggested => '推荐';

  @override
  String get cardioGoal => '目标';

  @override
  String get cardioGoalLoseFat => '减脂';

  @override
  String get cardioGoalFitness => '综合健身';

  @override
  String get cardioGoalMuscle => '增肌';

  @override
  String get cardioGoalStrength => '增强力量';

  @override
  String get cardioFocus => '跑步';

  @override
  String get cardioFocusKeepFit => '保持体能';

  @override
  String get cardioFocusBeginner => '开始跑步';

  @override
  String get cardioFocus5k => '5 公里';

  @override
  String get cardioFocus10k => '10 公里';

  @override
  String get cardioFavouriteAny => '任意';

  @override
  String get cardioActivitiesIDo => '我做的活动';

  @override
  String get cardioActivitiesIDoLine => '只推荐和安排这些活动。其他活动仍可手动开始。';

  @override
  String get cardioActivitiesAll => '全部';

  @override
  String cardioActivitiesAllBut(String name) {
    return '除“$name”外全部';
  }

  @override
  String cardioActivitiesCount(int done, int all) {
    return '$done/$all';
  }

  @override
  String get cardioSettingsRowAll => '所有活动';

  @override
  String cardioSettingsRowCount(int done, int all) {
    return '$done/$all 项活动';
  }

  @override
  String get cardioSave => '保存';

  @override
  String cardioSegmentOf(int index, int total) {
    return '第 $index 段，共 $total 段';
  }

  @override
  String cardioNextSegment(String what) {
    return '接下来：$what';
  }

  @override
  String get cardioLastSegment => '最后一段';

  @override
  String get cardioTimerStart => '开始';

  @override
  String get cardioTimerPause => '暂停';

  @override
  String get cardioTimerResume => '继续';

  @override
  String get cardioTimerNext => '下一个';

  @override
  String get cardioTimerDone => '所有分段已完成';

  @override
  String cardioTimerLeft(String time) {
    return '还剩 $time';
  }

  @override
  String cardioTimerGo(String distance) {
    return '完成 $distance';
  }

  @override
  String get cardioDetails => '详情';

  @override
  String get cardioDetailsTitle => '有氧详情';

  @override
  String get cardioDetailsFor => '适用于';

  @override
  String get cardioWholeSession => '整次有氧';

  @override
  String cardioSegmentNumber(int index) {
    return '第 $index 段';
  }

  @override
  String get cardioInclineField => '坡度 %';

  @override
  String get cardioLevelField => '级别';

  @override
  String get cardioCadenceField => '步频/踏频';

  @override
  String get cardioStrokeRateField => '桨频';

  @override
  String get cardioHeartRateField => '平均心率';

  @override
  String get cardioCaloriesField => '卡路里';

  @override
  String get cardioDetailsSaved => '详情已保存';

  @override
  String get cardioStatsTime => '每周时间';

  @override
  String get cardioStatsDistance => '每周距离';

  @override
  String get cardioStatsPace => '配速';

  @override
  String get cardioStatsBest => '最佳成绩';

  @override
  String get cardioStatsLongest => '最长';

  @override
  String get cardioStatsFarthest => '最远';

  @override
  String get cardioStatsByModality => '按类型';

  @override
  String cardioStatsSessions(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 次',
    );
    return '$_temp0';
  }

  @override
  String get cardioNoHistory => '还没有有氧记录';

  @override
  String get cardioNoHistoryBody => '完成今天的有氧，进步就会显示在这里。';

  @override
  String cardioHistoryCardLine(int minutes) {
    return '本周有氧 $minutes 分钟';
  }

  @override
  String get cardioHistoryCardNone => '本周还没有有氧';

  @override
  String cardioDistanceLabel(String distance) {
    return '$distance';
  }

  @override
  String get cardioHalfMarathon => '半程马拉松';

  @override
  String get cardioStartFailed => '无法开始有氧';

  @override
  String get cardioModSwim => '游泳';

  @override
  String get cardioModCycle => '户外骑行';

  @override
  String get cardioModHike => '徒步';

  @override
  String get cardioModOther => '其他活动';

  @override
  String get cardioPacesDefaultSwim => '在你记录游泳之前使用新手配速';

  @override
  String get cardioElevationField => '累计爬升（米）';

  @override
  String get cardioPoolField => '泳池长度（米）';

  @override
  String get cardioLapsField => '趟数';

  @override
  String get cardioStrokeField => '泳姿';

  @override
  String get cardioEffortField => '强度（1–10）';

  @override
  String get cardioStrokeFreestyle => '自由泳';

  @override
  String get cardioStrokeBreaststroke => '蛙泳';

  @override
  String get cardioStrokeBackstroke => '仰泳';

  @override
  String get cardioStrokeButterfly => '蝶泳';

  @override
  String get cardioStrokeMixed => '混合';

  @override
  String get cardioLogSession => '记录有氧';

  @override
  String get cardioLogTitle => '记录有氧';

  @override
  String get cardioLogActivity => '活动';

  @override
  String get cardioLogName => '你做了什么？';

  @override
  String get cardioLogNameHint => '足球、网球、瑜伽、攀岩…';

  @override
  String get cardioLogTime => '时间（分钟，或 1:05:00）';

  @override
  String cardioLogDistance(String unit) {
    return '距离（$unit）';
  }

  @override
  String get cardioLogToday => '今天';

  @override
  String get cardioLogYesterday => '昨天';

  @override
  String get cardioLogMissing => '请输入用时。';

  @override
  String get cardioLogNameMissing => '请输入活动名称。';

  @override
  String cardioLogSaved(String name) {
    return '已记录$name';
  }

  @override
  String get cardioLogFailed => '无法记录这次活动。请重试。';

  @override
  String get tipDeloadBannerPlain => '减载 · 今天练轻一点。';

  @override
  String tipIntroBanner(String rir) {
    return '适应周 · RIR $rir 或以上。离力竭远一点。';
  }

  @override
  String tipIntroBannerRpe(String rpe) {
    return '适应周 · RPE 不超过 $rpe。离力竭远一点。';
  }

  @override
  String get tipIntroBannerPlain => '适应周 · 离力竭远一点。';

  @override
  String get tipIntro => '适应周，不加重';

  @override
  String rirAtLeast(String rir) {
    return 'RIR $rir+';
  }

  @override
  String rpeAtMost(String rpe) {
    return 'RPE ≤$rpe';
  }

  @override
  String get weekKindTitle => '周类型';

  @override
  String get weekKindNormal => '普通';

  @override
  String get weekKindIntro => '适应';

  @override
  String get weekKindDeload => '减载';

  @override
  String get weekKindNormalHelp => '按计划的强度目标训练。会跟踪进步。';

  @override
  String get weekKindIntroHelp => '轻松的第一周。远低于强度目标即可；没有什么算没达标，重量也不增加。';

  @override
  String get weekKindDeloadHelp => '较轻的一周，用来恢复。重量会降低；没有什么算没达标或退步。';

  @override
  String get weekKindLooksLighter => '本周的目标比上周轻。这是减载周吗？';

  @override
  String weekKindThisWeek(String unit) {
    String _temp0 = intl.Intl.selectLogic(unit, {'cycle': '周期', 'other': '周'});
    return '这个$_temp0';
  }

  @override
  String get historyIntroWeekNote => '在适应周完成：不计入进步。';

  @override
  String get historyDeloadWeekNote => '在减载周完成：不计入进步。';

  @override
  String weeklyProgressEasy(String kind) {
    return '$kind周';
  }

  @override
  String get editLoggedSet => '编辑组';

  @override
  String get gpsTrack => '用 GPS 记录';

  @override
  String get gpsTrackWhy => '测量距离并绘制路线。只在本次活动记录期间读取你的位置，路线只留在这部手机上。';

  @override
  String get gpsAskFailed => '使用 GPS 记录需要访问位置。';

  @override
  String get gpsDenied => 'Sore Today 的位置访问已关闭。请在设置中允许，或手动记录距离。';

  @override
  String get gpsReduced => '精确位置已关闭，路线会偏差很大。请在设置中开启，或手动记录距离。';

  @override
  String get gpsServicesOff => '这部手机的定位服务已关闭。请在设置中开启，或手动记录距离。';

  @override
  String get gpsNoBackground => '这部手机锁屏时无法记录路线。请保持 Sore Today 打开，或手动记录距离。';

  @override
  String get gpsLost => 'GPS 已停止：位置访问被关闭。其余部分请手动记录。';

  @override
  String get gpsOpenSettings => '打开设置';

  @override
  String get gpsByHand => '手动记录';

  @override
  String get gpsAutoPause => '停下时自动暂停';

  @override
  String get gpsAutoPaused => '已自动暂停';

  @override
  String get gpsWaiting => '正在等待 GPS…';

  @override
  String get gpsWeak => 'GPS 信号弱';

  @override
  String get gpsOk => 'GPS';

  @override
  String get gpsDistance => '距离';

  @override
  String get gpsMovingTime => '移动时间';

  @override
  String get gpsPace => '配速';

  @override
  String get gpsAvgPace => '平均配速';

  @override
  String get gpsSpeed => '速度';

  @override
  String get gpsAvgSpeed => '平均速度';

  @override
  String get gpsClimb => '爬升';

  @override
  String gpsMeters(int meters) {
    return '$meters 米';
  }

  @override
  String gpsToGo(String distance) {
    return '还剩 $distance';
  }

  @override
  String get gpsNotificationTitle => '正在记录你的路线';

  @override
  String get gpsNotificationText => 'Sore Today 正在使用 GPS 记录你的活动。';

  @override
  String get gpsRoute => '路线';

  @override
  String get gpsSplits => '分段';

  @override
  String gpsSplitKm(int number) {
    return '第 $number 公里';
  }

  @override
  String gpsSplitMile(int number) {
    return '第 $number 英里';
  }

  @override
  String get gpsRoutesTitle => 'GPS 路线';

  @override
  String gpsRoutesHint(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '这部手机上有 $count 条路线',
      zero: '这部手机上没有路线',
    );
    return '$_temp0。只同步距离、时间、爬升和分段。';
  }

  @override
  String get gpsDeleteRoutes => '删除所有路线';

  @override
  String get gpsDeleteRoutesBody => '你的活动地图会从这部手机永久删除。距离、时间、爬升和分段仍留在历史中。';

  @override
  String get gpsRoutesInBackup => '备份中包含路线';

  @override
  String get gpsRoutesInBackupHint => '关闭时：备份只包含距离、时间、爬升和分段，不包含你去过的地方。';

  @override
  String get heartRateTitle => '心率';

  @override
  String get heartZonesTitle => '心率区间';

  @override
  String get heartZonesAutomatic => '自动';

  @override
  String get heartZonesManual => '自定义';

  @override
  String get heartZonesUnknown => '暂时未知';

  @override
  String get heartZonesUnknownHint => '连接 Apple 健康以获取静息心率，并填写出生年份或最大心率。';

  @override
  String heartZonesZone2(String range) {
    return '2 区：$range';
  }

  @override
  String heartZoneName(int zone) {
    return '$zone 区';
  }

  @override
  String get heartZonesFrom => '计算依据';

  @override
  String get heartZonesBirthYear => '出生年份';

  @override
  String get heartZonesMax => '最大心率';

  @override
  String get heartZonesMaxHint => '留空：根据年龄估算。';

  @override
  String get heartZonesOwn => '自定义区间';

  @override
  String get heartZonesOwnHint => '2 至 5 区的最低心率，例如 133,146,159,172。留空：自动。';

  @override
  String get heartZoneAlerts => 'Apple Watch 区间提醒';

  @override
  String get heartZoneAlertsHint => '离开该段目标区间 20 秒后，手腕上会轻触提醒。';

  @override
  String get devicesTitle => '设备';

  @override
  String get devicesSignalLive => '设备：实时连接';

  @override
  String get devicesSignalTrouble => '设备：无响应';

  @override
  String get devicesSignalOff => '设备：未连接';

  @override
  String get devicesWatch => 'Apple Watch';

  @override
  String get devicesWatchUses => '你的组和休息计时';

  @override
  String get devicesWatchUsesHeart => '你的组、休息计时和心率';

  @override
  String get devicesStrapUses => '心率';

  @override
  String get devicesStrapUsesWatch => '心率，手表上也显示';

  @override
  String get devicesLive => '实时';

  @override
  String get devicesNotResponding => '无响应';

  @override
  String get devicesNotRespondingHint =>
      '手表应用已关闭，或手表超出范围、没有佩戴。恢复连接后，手表上的记录会传过来。';

  @override
  String get devicesNotOpen => '未打开';

  @override
  String get devicesNotOpenHint => '在手表上打开应用，即可在那里跟随这次训练。';

  @override
  String get devicesConnecting => '正在连接…';

  @override
  String get devicesNoHeartRate => '没有心率';

  @override
  String get devicesNoHeartRateHint => '已连接，但没有收到心跳。请弄湿电极，并检查心率带是否贴紧。';

  @override
  String get devicesLost => '连接已断开';

  @override
  String get devicesLostHint => '会自动重新连接。请戴好心率带并靠近手机。';

  @override
  String devicesBpm(int bpm) {
    return '$bpm 次/分';
  }

  @override
  String devicesBattery(int percent) {
    return '电量 $percent%';
  }

  @override
  String get devicesOpenOnWatch => '在手表上打开';

  @override
  String get devicesOpenAsked => '已请求手表打开训练。';

  @override
  String get devicesOpenFailed => '无法连接手表。';

  @override
  String get devicesStrapSettings => '心率设置';

  @override
  String get watchLiveTitle => 'Apple Watch 实时画面';

  @override
  String get watchLiveWaiting => '正在等待 Apple Watch…';

  @override
  String get watchLivePause => '暂停';

  @override
  String get watchLiveResume => '继续';

  @override
  String get watchLiveNext => '下一段';

  @override
  String get watchLiveEnd => '结束';

  @override
  String watchLiveZone(int zone) {
    return '$zone 区';
  }

  @override
  String watchLiveLeft(String amount) {
    return '还剩 $amount';
  }

  @override
  String watchLiveOf(int segment, int segments) {
    return '$segment/$segments';
  }

  @override
  String get watchLivePaused => '已暂停';

  @override
  String get watchLiveEstimate => '估算';

  @override
  String get cardioStatsZones => '各心率区间的时间';

  @override
  String cardioStatsOnTarget(int percent) {
    return '计划区间时间中有 $percent% 达标';
  }

  @override
  String get heartRateSourceTitle => '心率来源';

  @override
  String get heartRateSourceAutomatic => '自动';

  @override
  String get heartRateSourceWatch => 'Apple Watch';

  @override
  String get heartRateSourceStrap => '蓝牙心率带';

  @override
  String get heartRateSourceNone => '无';

  @override
  String heartRateUsingStrap(String strap) {
    return '使用 $strap；没戴心率带时使用 Apple Watch';
  }

  @override
  String get heartRateUsingWatch => '使用 Apple Watch；在这里配对的心率带优先';

  @override
  String get heartRateUsingWatchOnly => '仅使用 Apple Watch，即使戴着心率带';

  @override
  String heartRateUsingStrapOnly(String strap) {
    return '仅使用 $strap；没戴时没有心率';
  }

  @override
  String get heartRateNoStrap => '请在下方配对心率带';

  @override
  String get heartRateUsingNone => '训练时不记录心率';

  @override
  String get strapTitle => '蓝牙心率带';

  @override
  String get strapForget => '取消配对';

  @override
  String get strapFind => '查找心率带';

  @override
  String get strapFindHint => 'Polar、Garmin、Wahoo 或任何标准心率带';

  @override
  String get strapConnected => '已连接';

  @override
  String get strapConnecting => '正在连接…';

  @override
  String get strapDisconnected => '未连接';

  @override
  String get strapNotUsed => '未使用';

  @override
  String get strapScanFailed => '蓝牙已关闭，或未允许 Sore Today 使用';

  @override
  String get strapSearching => '正在搜索… 请戴上心率带将其唤醒';

  @override
  String get strapTapToPair => '点按你的心率带进行配对';

  @override
  String strapSignal(int bars) {
    return '信号 $bars/4';
  }

  @override
  String get watchConflictTitle => '来自 Apple Watch 的训练';

  @override
  String watchConflictBody(String name) {
    return '手表开始了“$name”，而这部手机上还有另一次训练打开着。两次都保留，还是把手表上的组并入这里打开的训练？';
  }

  @override
  String get watchConflictKeepBoth => '都保留';

  @override
  String get watchConflictMerge => '合并';

  @override
  String get cardioChooseActivity => '选择活动';

  @override
  String get cardioChooseActivityLine => '任何活动，可设目标，也可以直接开始';

  @override
  String cardioGroupAtGym(String gym) {
    return '在“$gym”';
  }

  @override
  String get cardioGroupMachines => '器械';

  @override
  String get cardioGroupNoEquipment => '无需器材';

  @override
  String get cardioGroupElsewhere => '这个健身房没有';

  @override
  String get cardioGroupSkipped => '不在你的活动中';

  @override
  String get cardioGroupElsewhereLine => '仍然列出，以便你在别处时使用';

  @override
  String get cardioGoalTitle => '目标';

  @override
  String get cardioGoalNone => '无目标';

  @override
  String get cardioGoalTime => '时间';

  @override
  String get cardioGoalDistance => '距离';

  @override
  String get cardioGoalNoneLine => '一直进行到你结束为止。';

  @override
  String get cardioGoalCustom => '自定义';

  @override
  String get cardioGoalMinutesField => '分钟';

  @override
  String cardioGoalDistanceField(String unit) {
    return '距离（$unit）';
  }

  @override
  String get cardioGoalInvalid => '请输入大于零的数字。';

  @override
  String get cardioGoalStart => '开始';

  @override
  String get cardioGoalUnmeasuredLine => '这里无法测量距离：器械显示达到时结束即可。';

  @override
  String cardioFreeName(String activity, String goal) {
    return '$activity · $goal';
  }

  @override
  String cardioGoalOf(String goal) {
    return '目标 $goal';
  }

  @override
  String get cardioGoalOpenLive => '无目标：随时可以结束';

  @override
  String get cardioGoalReached => '目标已达成。可以继续或结束。';

  @override
  String get cardioGoalElapsed => '已用时间';

  @override
  String get cardioTimerFinish => '结束';

  @override
  String get cardioGoalDone => '有氧已完成。结束训练即可保存。';

  @override
  String get cardioSuggestedToday => '今日推荐';

  @override
  String get cardioActivitiesTitle => '开始活动';

  @override
  String get cardioActivitiesLine => '直接开始、设个目标，或让应用引导你。';

  @override
  String get cardioMoreActivities => '更多活动';

  @override
  String get cardioFewerActivities => '收起活动';

  @override
  String get cardioWayJustGo => '直接开始';

  @override
  String get cardioWayGoal => '设定目标';

  @override
  String get cardioWayGuided => '自定义编排';

  @override
  String get cardioJustGoLine => '立即开始。应用只测量时间、距离和心率。';

  @override
  String get cardioJustGoLineNoDistance => '立即开始。应用只测量时间和心率。';

  @override
  String get cardioGoalWayLine => '显示还剩多少，不要求配速或区间。';

  @override
  String get cardioGuidedShorter => '更短';

  @override
  String get cardioGuidedLonger => '更长';

  @override
  String get cardioIntentFatBurn => '燃脂';

  @override
  String get cardioIntentEndurance => '耐力';

  @override
  String get cardioIntentTempo => '节奏';

  @override
  String get cardioIntentIntervals => '间歇';

  @override
  String cardioRangeBpm(int low, int high) {
    return '$low–$high 次/分';
  }

  @override
  String cardioRangeUpTo(int high) {
    return '不超过 $high 次/分';
  }

  @override
  String cardioRangeFrom(int low) {
    return '$low 次/分以上';
  }

  @override
  String get cardioTalkFull => '能说完整的句子';

  @override
  String get cardioTalkShort => '能说简短的句子';

  @override
  String get cardioTalkFew => '一次只能说几个字';

  @override
  String get cardioTalkNone => '累得说不了话';

  @override
  String get cardioRangeWordsNote => '没有心率来源或个人区间时，每个范围会用身体感觉来描述。';

  @override
  String cardioGuidedName(String intent, int minutes) {
    return '$intent · $minutes 分钟';
  }

  @override
  String get builderStartFrom => '基于';

  @override
  String get builderTemplateCustom => '自定义';

  @override
  String get builderBlocks => '分块';

  @override
  String builderTotal(String time) {
    return '共 $time';
  }

  @override
  String get builderAddBlock => '添加分块';

  @override
  String get builderIntervalSet => '间歇组';

  @override
  String builderIntervalTitle(int rounds, String work, String rest) {
    return '$rounds × $work / $rest';
  }

  @override
  String get builderWork => '发力';

  @override
  String get builderRest => '休息';

  @override
  String get builderRounds => '轮数';

  @override
  String get builderFewerRounds => '减少轮数';

  @override
  String get builderMoreRounds => '增加轮数';

  @override
  String get builderRestAfterLast => '最后一轮后休息';

  @override
  String get builderByTime => '时间';

  @override
  String get builderByDistance => '距离';

  @override
  String get builderTarget => '目标';

  @override
  String builderZone(int zone) {
    return '$zone 区';
  }

  @override
  String builderZones(int from, int to) {
    return '$from–$to 区';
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
  String get builderDone => '完成';

  @override
  String get builderRemoveBlock => '移除分块';

  @override
  String builderBlockRemoved(String block) {
    return '已移除$block';
  }

  @override
  String get builderReorder => '拖动排序';

  @override
  String get builderEmpty => '添加分块来编排有氧。';

  @override
  String get builderSaveRoutine => '保存为模板';

  @override
  String builderRoutineSaved(String name) {
    return '“$name”已保存到模板';
  }

  @override
  String get builderEditSession => '编辑有氧';

  @override
  String get builderEditTitle => '有氧训练';

  @override
  String get builderReadinessLow => '今天准备度偏低：已选择燃脂和较短的时长。其他模板也可以用。';

  @override
  String get cardioTargetLabel => '保持在';

  @override
  String get cardioTargetIn => '在范围内';

  @override
  String get cardioTargetBelow => '低于范围：加把劲';

  @override
  String get cardioTargetAbove => '高于范围：放慢些';

  @override
  String get cardioTargetNoHeart => '还没有心率';

  @override
  String cardioSegmentLeft(String time) {
    return '还剩 $time';
  }

  @override
  String get cardioStrokeNotSet => '未设置';

  @override
  String get cardioStrokeTitle => '泳姿';

  @override
  String get cardioStatsActivity => '活动';

  @override
  String summaryInRange(String intent, int inRange, int total) {
    return '$intent：$total 分钟中有 $inRange 分钟在范围内';
  }

  @override
  String get pgGoalEyebrow => '你的目标';

  @override
  String get pgGoalNone => '选择目标';

  @override
  String get pgGoalNoneHint => '“进步”会优先显示对它重要的内容。';

  @override
  String get pgGoalHintBuildMuscle => '优先显示在增长和停滞的肌肉。';

  @override
  String get pgGoalHintGetStronger => '优先显示主要动作及其变化。';

  @override
  String get pgGoalHintLoseFat => '优先显示体重和力量保持情况。';

  @override
  String get pgGoalHintGeneralFitness => '优先显示坚持程度和有氧。';

  @override
  String get pgGoalChange => '更改';

  @override
  String get pgGoalPick => '选择';

  @override
  String get pvOverview => '概览';

  @override
  String get pvHistory => '历史';

  @override
  String get pvFirstTitle => '你的进步会显示在这里';

  @override
  String get pvFirstBody => '几次训练后，你就能看到哪些肌肉在增长、关键动作如何变化，以及每周组数。';

  @override
  String get pvFirstAction => '开始第一次训练';

  @override
  String get pvNotEnough => '数据还不够';

  @override
  String get pvNotEnoughMuscle => '某块肌肉的动作在最近两个 4 周里都做过，才会显示。';

  @override
  String get pvNotEnoughStrength => '关键动作在最近两个 4 周里都做过几次，才会显示。';

  @override
  String get pvNotEnoughWeight => '两周内称重几次，就能看到体重走向。';

  @override
  String get pvNotEnoughTraining => '再练几周，就能与之前的几周对比。';

  @override
  String get pvNothingRecent => '4 周没有训练';

  @override
  String get pvNothingRecentBody => '开始一次训练，数据会从这里继续。';

  @override
  String get pvMuscleGrowing => '你在增长';

  @override
  String pvMuscleGrowingBody(int up, int assessed) {
    return '$assessed 块肌肉中有 $up 块重量或次数提高了。';
  }

  @override
  String get pvMuscleHolding => '保持稳定';

  @override
  String pvMuscleHoldingBody(int up, int assessed) {
    return '$assessed 块肌肉中有 $up 块提高；大多数保持不变。';
  }

  @override
  String get pvMuscleSlipping => '部分肌肉有所下降';

  @override
  String pvMuscleSlippingBody(int down, int assessed) {
    return '$assessed 块肌肉中有 $down 块下降。在“力量”中查看是哪些、为什么。';
  }

  @override
  String get pvStrengthUp => '你变强了';

  @override
  String pvStrengthUpBody(String change) {
    return '关键动作比之前 4 周提高了 $change。';
  }

  @override
  String get pvStrengthHolding => '力量保持稳定';

  @override
  String pvStrengthHoldingBody(String change) {
    return '关键动作变化 $change，在正常波动范围内。';
  }

  @override
  String get pvStrengthDown => '动作重量下降了';

  @override
  String pvStrengthDownBody(String change) {
    return '关键动作与之前 4 周相比变化 $change。';
  }

  @override
  String get pvLosingKept => '体重下降，力量保住了';

  @override
  String pvLosingKeptBody(String rate) {
    return '每周 $rate，关键动作保持稳定。';
  }

  @override
  String get pvLosingSlipping => '体重下降，动作也在退步';

  @override
  String pvLosingSlippingBody(String rate) {
    return '每周 $rate，但关键动作下降了。';
  }

  @override
  String get pvLosing => '体重在下降';

  @override
  String pvLosingBody(String rate) {
    return '每周 $rate。关键动作积累几次后会显示在这里。';
  }

  @override
  String get pvWeightHolding => '体重保持稳定';

  @override
  String get pvWeightGoingUp => '体重在上升';

  @override
  String pvWeightRateBody(String rate) {
    return '最近 4 周，每周 $rate。';
  }

  @override
  String get pvTrainingMore => '训练更频繁了';

  @override
  String get pvTrainingSteady => '训练稳定';

  @override
  String get pvTrainingLess => '训练变少了';

  @override
  String get pvTrainingBody => '最近 4 周的训练日与之前 4 周相比。';

  @override
  String pvFigWorkouts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '次训练',
    );
    return '$_temp0';
  }

  @override
  String get pvFigHardSets => '个大强度组';

  @override
  String pvFigRecords(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '项纪录',
    );
    return '$_temp0';
  }

  @override
  String get pvFigBodyWeight => '体重';

  @override
  String get pvFigPerWeek => '每周';

  @override
  String get pvWeeklyTitle => '每周训练天数';

  @override
  String get pvWeeklySub => '最近 8 周';

  @override
  String pvWeeklyStreak(int count) {
    return '最近 8 周 · 连续 $count 周';
  }

  @override
  String get pvStrength => '力量';

  @override
  String pvMusclesUp(int up, int assessed) {
    return '$assessed 块肌肉中 $up 块提高';
  }

  @override
  String pvBestGain(String muscle, String change) {
    return '进步最大：$muscle $change';
  }

  @override
  String pvMuscleWentDown(String muscle, String change) {
    return '$muscle下降：$change。';
  }

  @override
  String get pvStrengthWindow => '最近 4 周与之前 4 周对比';

  @override
  String get pvBody => '身体';

  @override
  String get pvNoWeighIns => '还没有称重记录';

  @override
  String get pvNoWeighInsSub => '记录体重即可查看趋势';

  @override
  String get pvLogWeight => '记录体重';

  @override
  String pvRateAWeek(String rate) {
    return '每周 $rate';
  }

  @override
  String get pvRateUnknown => '再称几次就能看到趋势';

  @override
  String get pvCardio => '有氧';

  @override
  String pvCardioMinutes(int minutes) {
    return '本周 $minutes 分钟';
  }

  @override
  String get pvCardioNone => '本周没有有氧';

  @override
  String get pvCardioSub => '每周分钟数，最近 8 周';

  @override
  String get pvMore => '更多';

  @override
  String get pvRecovery => '恢复';

  @override
  String get pvRecoverySub => '每块肌肉恢复得怎么样';

  @override
  String get pvRecords => '纪录';

  @override
  String pvRecordsSub(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '最近 4 周 $count 项',
      zero: '最近 4 周没有',
    );
    return '$_temp0';
  }

  @override
  String get pvRecordsEmpty => '还没有纪录。某一组超过你的最佳成绩时会显示在这里。';

  @override
  String get recSearchHint => '搜索动作';

  @override
  String get recLifts => '动作';

  @override
  String get recCardio => '有氧';

  @override
  String recNoMatch(String query) {
    return '没有与“$query”匹配的纪录。';
  }

  @override
  String get pvExercises => '动作';

  @override
  String get pvExercisesSub => '每个动作及其历史';

  @override
  String get pvRange4w => '4 周';

  @override
  String get pvRange3m => '3 个月';

  @override
  String get pvRange1y => '1 年';

  @override
  String pvRangeWindow(String range) {
    return '最近 $range与之前 $range对比';
  }

  @override
  String pvLiftsSubRange(String window) {
    return '估算 1RM，$window内最佳';
  }

  @override
  String get pgWindow => '最近 4 周与之前 4 周对比';

  @override
  String get pgLastFourWeeks => '最近 4 周';

  @override
  String get pgMuscleTitle => '肌肉进步';

  @override
  String get pgMuscleEmpty => '连续几周做相同的动作，就能看出哪些肌肉在进步、哪些停滞。';

  @override
  String get pgMuscleGroupAttention => '需要关注';

  @override
  String get pgMuscleGroupProgressing => '进步中';

  @override
  String get pgMuscleGroupHolding => '保持';

  @override
  String get pgMuscleGroupNoData => '数据还不够';

  @override
  String get pgStatusProgressing => '进步中';

  @override
  String get pgStatusHolding => '保持';

  @override
  String get pgStatusStagnating => '停滞';

  @override
  String get pgStatusDeclining => '下降';

  @override
  String get pgStatusNoData => '数据不足';

  @override
  String pgReasonLift(String exercise, String before, String after) {
    return '$exercise：$before → $after';
  }

  @override
  String pgReasonStagnating(String sets) {
    return '每周 $sets 组，数据没有变化';
  }

  @override
  String pgReasonLessWork(String before, String after) {
    return '组数减少，力量保持（每周 $before → $after）';
  }

  @override
  String pgReasonMixed(String up, String down) {
    return '$up 个上升，$down 个下降';
  }

  @override
  String get pgReasonNotRecently => '最近 4 周没有练';

  @override
  String get pgReasonTooFew => '同一动作的训练次数太少，无法比较';

  @override
  String get pgReasonNoLoads => '没有可比较的重量记录';

  @override
  String pgSetRir(String set, String rir) {
    return '$set @ $rir RIR';
  }

  @override
  String pgChange(String sign, String percent) {
    return '$sign$percent%';
  }

  @override
  String get pgMuscleSheetLifts => '每个动作的最佳组，之前 → 最近';

  @override
  String pgMuscleSheetSets(String before, String after) {
    return '每周组数：$before → $after';
  }

  @override
  String get pgMuscleSheetNote =>
      '按估算 1RM 比较；每组都记录了保留次数时会计入。热身、减载周、适应周，以及只在其中一个时段做过的动作不计入。';

  @override
  String get pgVolumeTitle => '各肌肉每周组数';

  @override
  String get pgVolumeSub => '最近 4 周 · 阴影：许多训练者的目标 10–20 组';

  @override
  String get pgVolumeEmpty => '最近 4 周还没有记录。';

  @override
  String get pgLiftsTitle => '关键动作';

  @override
  String get pgLiftsSub => '估算 1RM，最近 4 周最佳与之前 4 周对比';

  @override
  String get pgLiftsEmpty => '连续几周做相同的动作，就能看到变化。';

  @override
  String get pgKeptTitle => '力量';

  @override
  String pgKeptYes(String change) {
    return '关键动作保持稳定（$change）';
  }

  @override
  String pgKeptNo(String change) {
    return '关键动作下降（$change）';
  }

  @override
  String get pgKeptEmpty => '连续几周记录相同的动作，就能看出力量是否保持。';

  @override
  String get pgWeightTitle => '体重趋势';

  @override
  String pgWeightRate(String amount) {
    return '每周 $amount';
  }

  @override
  String pgWeightBasis(int count, int days) {
    return '$days 天内称重 $count 次';
  }

  @override
  String pgWeightGoalWeeks(String goal, String left, int weeks) {
    return '目标 $goal · 还差 $left · 按这个速度约 $weeks 周';
  }

  @override
  String pgWeightGoalAway(String goal, String left) {
    return '目标 $goal · 还差 $left · 正在远离目标';
  }

  @override
  String get pgWeightGoalNone => '设置目标体重，看看还差多少。';

  @override
  String get pgWeightEmpty => '10 天内至少称重 3 次，就能看到变化速度。';

  @override
  String get pgFatTitle => '体脂率';

  @override
  String pgFatValue(String percent) {
    return '$percent%';
  }

  @override
  String pgFatChange(String change, String day) {
    return '自$day以来 $change 个百分点';
  }

  @override
  String get pgFatOne => '目前只有一次测量';

  @override
  String get pgLastThreeMonths => '最近 3 个月';

  @override
  String pgWeightNoneRecent(String weight, String day) {
    return '最近 4 周没有称重。最近一次：$weight，$day。';
  }

  @override
  String get pgFatOneRecent => '最近 3 个月只有一次数据';

  @override
  String pgFatNoneRecent(String day) {
    return '最近一次：$day；最近 3 个月没有';
  }

  @override
  String get pgFatEmpty => '添加体脂率数据，或让 Apple 健康带入，就能在这里跟踪。';

  @override
  String get cardioLiveHeartRate => '心率';

  @override
  String get cardioLiveBpm => '次/分';

  @override
  String get cardioLiveTimeInZone => '区间内时间';

  @override
  String get cardioLiveAverage => '平均心率';

  @override
  String get cardioLiveElapsed => '已用时间';

  @override
  String get cardioLiveFinish => '结束';

  @override
  String get cardioLiveOpen => '实时画面';

  @override
  String get cardioLiveMore => '距离、配速和分段';

  @override
  String get cardioLiveNoHeart => '正在等待心率';

  @override
  String cardioLiveSource(String source) {
    return '心率来自 $source';
  }

  @override
  String get cardioLiveZonesAssumed => '区间按估算的最大心率计算。可在设置中自定义。';

  @override
  String get cardioLiveDistance => '距离';

  @override
  String get cardioLivePace => '配速';

  @override
  String get cardioLiveSegment => '分段';

  @override
  String get cardioLiveTarget => '目标';

  @override
  String get cardioLiveNotStarted => '开始有氧即可查看实时画面。';

  @override
  String cardioLiveZoneRange(int low, int high) {
    return '$low–$high 次/分';
  }

  @override
  String get wpTitle => '你的一周';

  @override
  String get wpOpen => '查看你的一周';

  @override
  String get wpWelcomeTitle => '整周一个计划';

  @override
  String get wpWelcomeBody => '合理安排力量、有氧和休息日，让高强度训练不冲突，每块肌肉都有时间恢复。';

  @override
  String get wpWelcomeStrength => '力量训练来自你的计划、模板或智能训练';

  @override
  String get wpWelcomeCardio => '适合你目标的有氧，以轻松的 2 区为主';

  @override
  String get wpWelcomeRest => '在身体需要时安排休息日';

  @override
  String get wpWelcomeStart => '安排我的一周';

  @override
  String get wpSetupTitle => '设置你的一周';

  @override
  String get wpSetupGoal => '你为了什么而训练？';

  @override
  String get wpSetupDays => '每周力量训练天数';

  @override
  String get wpSetupRest => '至少保留一个休息日';

  @override
  String get wpSetupRestHint => '只有想每天训练时才关闭。';

  @override
  String get wpSetupDone => '显示我的一周';

  @override
  String get wpProposalNote => '这是本周剩余日子的安排。看一看，满意就采用，之后随时可以更改。';

  @override
  String get wpAccept => '采用这个安排';

  @override
  String get wpRegenerate => '重新安排剩余日子';

  @override
  String get wpRegenerated => '已重新安排本周剩余日子';

  @override
  String get wpSettings => '安排设置';

  @override
  String get wpRestDay => '休息日';

  @override
  String wpSmartTitle(String focus) {
    return '智能训练 · $focus';
  }

  @override
  String get wpSmartAny => '智能训练';

  @override
  String wpCardioTitle(String type, String modality) {
    return '$type · $modality';
  }

  @override
  String wpMinutes(int minutes) {
    return '$minutes 分钟';
  }

  @override
  String wpZone(int zone) {
    return '$zone 区';
  }

  @override
  String get wpStatusDone => '完成';

  @override
  String get wpStatusMissed => '错过';

  @override
  String get wpTotalsTitle => '本周';

  @override
  String get wpTotalsSessions => '训练次数';

  @override
  String get wpTotalsSets => '力量组数';

  @override
  String get wpTotalsCardio => '有氧';

  @override
  String get wpTotalsZones => '各区间时间';

  @override
  String wpSetsDone(int sets) {
    return '已完成 $sets';
  }

  @override
  String wpMinutesOf(int done, int planned) {
    return '$done/$planned 分钟';
  }

  @override
  String wpZone2Planned(int minutes) {
    return '已安排 2 区 $minutes 分钟';
  }

  @override
  String wpZonesDone(int z1, int z2, int z3, int z4, int z5) {
    return 'Z1 $z1 · Z2 $z2 · Z3 $z3 · Z4 $z4 · Z5 $z5 分钟';
  }

  @override
  String get wpStart => '开始';

  @override
  String get wpMove => '移到其他日子';

  @override
  String get wpSwap => '与其他日子互换';

  @override
  String get wpRemove => '从安排中移除';

  @override
  String get wpAddStrength => '添加力量训练';

  @override
  String get wpAddCardio => '添加轻松有氧';

  @override
  String get wpMoveTitle => '移到';

  @override
  String get wpSwapTitle => '互换';

  @override
  String get wpRemoved => '已从安排中移除';

  @override
  String get wpNothing => '没有安排';

  @override
  String wpDidThis(String what) {
    return '你完成了：$what';
  }

  @override
  String get wpDidLifting => '力量训练';

  @override
  String wpDidCardio(int minutes) {
    return '$minutes 分钟有氧';
  }

  @override
  String get wpTodayTitle => '今天的安排';

  @override
  String get wpTodayRest => '今天休息。恢复也是训练的一部分。';

  @override
  String get wpInviteTitle => '安排你的整周';

  @override
  String get wpInviteBody => '力量、有氧和休息一目了然，围绕你的目标。';

  @override
  String get wpEasyWeek => '计划中的轻松周';

  @override
  String get wpReasonProgramSchedule => '你的计划在这一天有训练。';

  @override
  String get wpReasonProgramNext => '计划的下一个训练日，与上次隔开。';

  @override
  String get wpReasonRoutinePlan => '你的周计划在这一天安排了这个模板。';

  @override
  String get wpReasonSplitRotation => '分化中的下一天，避开相同的肌肉。';

  @override
  String get wpReasonEasyWeek => '计划中的轻松周：练轻一点。';

  @override
  String get wpReasonZone2Base => '轻松的 2 区有氧，为你的目标打基础。';

  @override
  String get wpReasonZone2Support => '短而轻松：帮助恢复，又不影响力量训练。';

  @override
  String get wpReasonHardSession => '高强度有氧，避开练腿日。';

  @override
  String get wpReasonLongSession => '本周的长时间轻松有氧，安排在没有力量训练的日子。';

  @override
  String get wpReasonRestAfterHard => '高强度之后休息。';

  @override
  String get wpReasonRestBeforeHard => '休息，为明天做好准备。';

  @override
  String get wpReasonRestDay => '休息：恢复也是训练的一部分。';

  @override
  String get wpReasonAdded => '这是你添加的。';

  @override
  String get tsTodayEyebrow => '今天';

  @override
  String get tsDoneTitle => '今天完成了';

  @override
  String get tsInProgressTitle => '训练进行中';

  @override
  String get tsPartlyTitle => '今天完成了一部分';

  @override
  String get tsPlannedTitle => '今天的安排';

  @override
  String get tsRestTitle => '今天是休息日';

  @override
  String get tsRestBody => '恢复也是训练的一部分。';

  @override
  String get tsNothingTitle => '今天没有安排';

  @override
  String get tsNothingBody => '想练就练，或者放松一下。';

  @override
  String get tsStillPlanned => '今天还有';

  @override
  String tsMinutes(String title, int minutes) {
    return '$title · $minutes 分钟';
  }

  @override
  String get tsSummary => '摘要';

  @override
  String get tsContinue => '继续';

  @override
  String get tsStart => '开始';

  @override
  String tsMissedYesterday(String what) {
    return '昨天错过：$what';
  }

  @override
  String get tsUpNext => '接下来';

  @override
  String tsUpNextWhen(String when) {
    return '接下来 · $when';
  }

  @override
  String tsTomorrow(String weekday) {
    return '明天 · $weekday';
  }

  @override
  String tsInDays(String weekday, int days) {
    return '$weekday · $days 天后';
  }

  @override
  String get tsInSequence => '计划中的下一个';

  @override
  String tsRestFirst(String when) {
    return '$when：休息日';
  }

  @override
  String get tsNotToday => '不是今天的。想的话可以提前开始。';

  @override
  String get tsStartEarly => '提前开始';

  @override
  String get tsKindStrength => '力量训练';

  @override
  String get tsKindCardio => '有氧';

  @override
  String get tsKindRest => '休息';

  @override
  String tsSpot(String unit, int week, int day, String name) {
    String _temp0 = intl.Intl.selectLogic(unit, {'cycle': '周期', 'other': '周'});
    return '第 $week $_temp0 · 第 $day 天 · $name';
  }

  @override
  String tsSpotNoWeek(int day, String name) {
    return '第 $day 天 · $name';
  }

  @override
  String tsSpotNoName(String unit, int week, int day) {
    String _temp0 = intl.Intl.selectLogic(unit, {'cycle': '周期', 'other': '周'});
    return '第 $week $_temp0 · 第 $day 天';
  }

  @override
  String tsSpotDayOnly(int day) {
    return '第 $day 天';
  }

  @override
  String get tsWorkout => '训练';

  @override
  String get wpReasonYourPlan => '这是你的安排，本周其余日子围绕它来排。';

  @override
  String get wpStatusSkipped => '已跳过';

  @override
  String get paAdd => '安排活动';

  @override
  String get paEditTitle => '编辑安排';

  @override
  String get paWhat => '内容';

  @override
  String get paWhen => '时间';

  @override
  String get paToday => '今天';

  @override
  String get paTomorrow => '明天';

  @override
  String get paMore => '更多活动';

  @override
  String get paMoreTitle => '更多活动';

  @override
  String get paMoreCardio => '有氧';

  @override
  String get paMoreOther => '其他';

  @override
  String get paWhenTitle => '选择日期';

  @override
  String get paChange => '更改';

  @override
  String paDayRelative(String relative, String day) {
    return '$relative · $day';
  }

  @override
  String get paDistance => '距离（公里）';

  @override
  String get paDuration => '时长（分钟）';

  @override
  String paByItsBlocks(int minutes) {
    return '$minutes 分钟，按分块计算';
  }

  @override
  String get paRemoveBlocks => '移除分块';

  @override
  String get paHowHard => '强度';

  @override
  String get paEasy => '轻松';

  @override
  String get paModerate => '中等';

  @override
  String get paHard => '高强度';

  @override
  String get paName => '名称（可选）';

  @override
  String get paSave => '保存';

  @override
  String get paRemove => '移除';

  @override
  String get paTypeRun => '跑步';

  @override
  String get paTypeRide => '骑行';

  @override
  String get paTypeSwim => '游泳';

  @override
  String get paTypeHike => '徒步';

  @override
  String get paTypeSport => '运动';

  @override
  String get paTypeStrength => '力量训练';

  @override
  String get paTypeHardDay => '其他高强度日';

  @override
  String get paTypeRest => '休息日';

  @override
  String paKm(String what, String km) {
    return '$what · $km 公里';
  }

  @override
  String paMin(String what, int minutes) {
    return '$what · $minutes 分钟';
  }

  @override
  String get paDone => '完成';

  @override
  String get paSkip => '跳过';

  @override
  String get paEdit => '编辑';

  @override
  String get paNotYet => '还没有';

  @override
  String paLine(String effort, int minutes) {
    return '$effort · $minutes 分钟';
  }

  @override
  String wpForecast(String legs, String upper) {
    return '腿部$legs · 上肢$upper';
  }

  @override
  String get wpBandFresh => '已恢复';

  @override
  String get wpBandRecovering => '恢复中';

  @override
  String get wpBandTired => '疲劳';

  @override
  String get ppTitle => '对你计划的建议';

  @override
  String ppSwap(
    String day,
    String title,
    String otherDay,
    String otherTitle,
    String what,
  ) {
    return '把$day的“$title”与$otherDay的“$otherTitle”互换：让你的“$what”之前留出 48 小时。';
  }

  @override
  String ppMove(String day, String title, String otherDay, String what) {
    return '把$day的“$title”移到$otherDay：让你的“$what”之前留出 48 小时。';
  }

  @override
  String ppMilderLegs(String day, String title, String what, String when) {
    return '减轻$day的“$title”：每个腿部动作少一组，每组离力竭再远一次。你的“$what”在$when。';
  }

  @override
  String ppMilderUpper(String day, String title, String what, String when) {
    return '减轻$day的“$title”：每个背部和肩部动作少一组，每组离力竭再远一次。你的“$what”在$when。';
  }

  @override
  String ppTaper(
    String day,
    String title,
    int percent,
    String what,
    String when,
  ) {
    return '比赛前减轻$day的“$title”：组数减少 $percent%，重量不变。你的“$what”在$when。';
  }

  @override
  String get ppWhenToday => '今天';

  @override
  String get ppWhenTomorrow => '明天';

  @override
  String ppWhenOn(String weekday) {
    return '$weekday';
  }

  @override
  String ppWhenIn(int days) {
    return '$days 天后';
  }

  @override
  String get ppAccept => '接受';

  @override
  String get ppDecline => '不用了';

  @override
  String get ppAccepted => '已采用建议。计划本身的日程不变。';

  @override
  String get noticeUndo => '撤销';

  @override
  String get noticeDismiss => '关闭';

  @override
  String smTaper(String what, String when) {
    return '比赛前减少组数：$what，$when';
  }

  @override
  String get paMatters => '这件事重要吗？';

  @override
  String get paImportanceRoutine => '日常';

  @override
  String get paImportanceKey => '重要';

  @override
  String get paImportanceRace => '比赛';

  @override
  String get paImportanceRoutineHint => '你一周的一部分：安排只做小幅调整。';

  @override
  String get paImportanceKeyHint => '之前 48 小时内，不安排会累到相关部位的高强度训练。';

  @override
  String get paImportanceRaceHint => '与重要活动相同，并且之前两周的力量训练会逐渐减轻。';

  @override
  String paRepeat(String weekday) {
    return '每$weekday';
  }

  @override
  String paChangeSeries(String weekday) {
    return '更改每$weekday的安排';
  }

  @override
  String get paRemoveOnce => '只移除这一次';

  @override
  String get paRemoveSeries => '移除这次及以后所有';

  @override
  String get paHowOften => '频率';

  @override
  String get paOnce => '仅这一天';

  @override
  String get paThisOne => '仅这一次';

  @override
  String get paLifting => '训练';

  @override
  String get paLiftingFree => '自由训练';

  @override
  String get paLiftingSmart => '智能训练';

  @override
  String get paLiftingTitle => '哪次训练';

  @override
  String get paLiftingRoutines => '你的模板';

  @override
  String get wpPlanDay => '安排这一天';

  @override
  String wpPlanOn(String day) {
    return '安排$day';
  }

  @override
  String wpDayOver(String weekday) {
    return '这一天已经过去。可以安排下一个$weekday，一次或每周。';
  }

  @override
  String get wpWeekThis => '本周';

  @override
  String get wpWeekNext => '下周';

  @override
  String get wpWeekLast => '上周';

  @override
  String wpWeekRange(String from, String to) {
    return '$from – $to';
  }

  @override
  String get wpWeekPrevious => '上一周';

  @override
  String get wpWeekFollowing => '后一周';

  @override
  String get wpBackToThisWeek => '回到本周';

  @override
  String get paWeekly => '每周';

  @override
  String paImportanceLine(String importance, String rest) {
    return '$importance · $rest';
  }

  @override
  String get smAheadTitle => '即将到来';

  @override
  String get smAheadNone => '接下来三天没有安排。';

  @override
  String get smAheadUsed => '今天的训练已考虑这些安排。';

  @override
  String smReadinessHold(int score) {
    return '准备度 $score：重量与上次相同';
  }

  @override
  String smReadinessLighter(int score) {
    return '准备度 $score：减少组数，不加重';
  }

  @override
  String smReadinessLighterCardio(int score) {
    return '准备度 $score：减少组数，不加重，轻松有氧';
  }

  @override
  String get smReadinessHoldPlain => '重量与上次相同';

  @override
  String get smReadinessLighterPlain => '减少组数，不加重';

  @override
  String get smReadinessLighterCardioPlain => '减少组数，不加重，轻松有氧';

  @override
  String get smReadinessHoldWhy => '重量保持不变，这是你今天的选择';

  @override
  String get smReadinessLighterWhy => '今天练轻一点，这是你今天的选择';

  @override
  String smWas(String value) {
    return '（原为 $value）';
  }

  @override
  String smNamesAnd(String first, String last) {
    return '$first和$last';
  }

  @override
  String smHeldNote(String names) {
    return '重量：按进阶规则，$names 本该加重；今天保持上次的重量。';
  }

  @override
  String smLighterLegs(String what, String when) {
    return '腿部减轻：$what，$when';
  }

  @override
  String smLighterUpper(String what, String when) {
    return '上肢减轻：$what，$when';
  }

  @override
  String smEasyCardio(String what, String when) {
    return '有氧保持轻松：$what，$when';
  }

  @override
  String smHarder(String when) {
    return '今天多练一点：$when是休息日';
  }

  @override
  String get smWhenTomorrow => '明天';

  @override
  String smWhenOn(String weekday) {
    return '$weekday';
  }

  @override
  String get smPlanAsUsual => '照常安排';

  @override
  String get smFollowPlans => '考虑我的安排';

  @override
  String get dtToday => '今天';

  @override
  String dtNextLifting(String what, String when) {
    return '接下来：$what · $when';
  }

  @override
  String get dtTrainAgain => '今天再练一次';

  @override
  String get dtAgainTitle => '今天的第二次训练';

  @override
  String get dtAgainBody => '今天已经练过的肌肉会让位给其他肌肉，除非你自己选择它们。';

  @override
  String dtBackToNext(String when) {
    return '改到$when';
  }

  @override
  String dtSessionLine(String name, int minutes) {
    return '$name · $minutes 分钟';
  }

  @override
  String get dtInProgressBody => '先结束它，再开始新的训练。';

  @override
  String dtDoneLine(String what) {
    return '今天：$what';
  }

  @override
  String dtDoneLineFrom(String what, String store) {
    return '今天：$what，来自 $store';
  }

  @override
  String dtNextCardio(String when) {
    return '下次有氧 · $when';
  }

  @override
  String get dtEasyOnly => '只有轻松选项：今天的训练强度高或时间长。';

  @override
  String get smWhenToday => '今天';

  @override
  String smNoCardioBlock(String what, String when) {
    return '不安排有氧：$what，$when';
  }

  @override
  String get cardioWhyEasyAfterToday => '轻松进行，因为今天早些时候的训练强度高或时间长。';

  @override
  String get cardioWhyEasyForReadiness => '轻松进行，因为今天准备度偏低。';

  @override
  String get daTodayInline => '今天';

  @override
  String daTomorrowInline(String weekday) {
    return '明天 · $weekday';
  }

  @override
  String get daWhyNoLifting => '安排在今天：你今天还没做力量训练。';

  @override
  String get daWhyNoCardio => '安排在今天：今天还没做有氧。';

  @override
  String get daWhyPlanned => '安排在今天：今天的安排中就有。';

  @override
  String get daWhyWeekNeeds => '安排在今天：否则剩下的日子放不下本周的有氧。';

  @override
  String daWhyLifted(String when, String what) {
    return '安排在$when：你今天已经练了$what。';
  }

  @override
  String daWhyLiftedNoCardio(String when, String what) {
    return '安排在$when：你今天练了$what，今天没有安排有氧。';
  }

  @override
  String daWhyCardioDone(String when, String what) {
    return '安排在$when：今天的$what已经算作今天的有氧。';
  }

  @override
  String daWhyCardioDoneFrom(String when, String what, String store) {
    return '安排在$when：今天来自 $store 的$what已经算作今天的有氧。';
  }

  @override
  String daWhyCardioCounts(String when, String what) {
    return '安排在$when：今天的$what已经算作今天的训练。';
  }

  @override
  String daWhyCardioCountsFrom(String when, String what, String store) {
    return '安排在$when：今天来自 $store 的$what已经算作今天的训练。';
  }

  @override
  String get daWhyInProgress => '有一次训练正在进行。先结束它，再开始新的训练。';

  @override
  String daBasis(String parts) {
    return '依据：$parts。';
  }

  @override
  String daJoin2(String a, String b) {
    return '$a和$b';
  }

  @override
  String daJoin3(String a, String b, String c) {
    return '$a、$b和$c';
  }

  @override
  String get daPartToday => '你今天的训练';

  @override
  String daPartTodayHealth(String store) {
    return '你今天的训练（包括 $store）';
  }

  @override
  String get daPartRecovery => '你的恢复情况';

  @override
  String get daPartWeekPlan => '你的周计划';

  @override
  String get daPartCardioGoal => '你的每周有氧目标';

  @override
  String get daChangeWeekPlan => '周计划';

  @override
  String get daChangeProfile => '训练档案';

  @override
  String get daChangeCardio => '有氧设置';

  @override
  String get daAddCardio => '今天加一次有氧';

  @override
  String daSeeWorkout(String when) {
    return '查看$when的训练';
  }

  @override
  String daSeeSession(String when) {
    return '查看$when的有氧';
  }

  @override
  String get daHideNext => '隐藏';

  @override
  String get daCaptionToday => '今天的安排';

  @override
  String get daCaptionDone => '今天已完成';

  @override
  String get daCaptionInProgress => '进行中';

  @override
  String get anTitle => '计划检查';

  @override
  String get anOpen => '查看完整检查';

  @override
  String anCountOnTarget(int count) {
    return '$count 项达标';
  }

  @override
  String anCountWorthALook(int count) {
    return '$count 项值得留意';
  }

  @override
  String anCountHoldingBack(int count) {
    return '$count 项拖后腿';
  }

  @override
  String get anAllOnTarget => '所有检查项都达标。';

  @override
  String anCheckedFor(String goal, String level) {
    return '按$goal · $level检查';
  }

  @override
  String get anChangeProfile => '更改目标';

  @override
  String get anEmpty => '添加动作，看看这个计划表现如何。';

  @override
  String get anSessionNote => '这只是一次训练。每周检查需要完整的一周：把模板放进周计划或训练计划即可查看。';

  @override
  String get anStatusOnTarget => '达标';

  @override
  String get anStatusWorthALook => '值得留意';

  @override
  String get anStatusHoldingBack => '拖后腿';

  @override
  String get anGuideline => '参考';

  @override
  String get anGuidelineNote => '这是参考，不是评分：研究对此没有明确标准。';

  @override
  String anInWeeks(String weeks) {
    return '在第 $weeks 周';
  }

  @override
  String anInWeek(String week) {
    return '在第 $week 周';
  }

  @override
  String get anInEveryWeek => '每周都有';

  @override
  String anSets(num count, String value) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$value 组',
    );
    return '$_temp0';
  }

  @override
  String anDays(num count, String value) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$value 天',
    );
    return '$_temp0';
  }

  @override
  String anMinutes(String minutes) {
    return '$minutes 分钟';
  }

  @override
  String anNotClassified(String names) {
    return '尚未按动作模式分类：$names。它们计入肌肉，但不计入动作模式和平衡。';
  }

  @override
  String get anCheckKeyLift => '主要动作';

  @override
  String get anCheckMuscleVolume => '每周组数';

  @override
  String get anCheckMuscleFrequency => '每块肌肉的训练天数';

  @override
  String get anCheckMovementPatterns => '动作模式';

  @override
  String get anCheckPushPull => '推与拉';

  @override
  String get anCheckQuadHinge => '腿部：膝与髋';

  @override
  String get anCheckRepRange => '次数范围';

  @override
  String get anCheckBackToBack => '连续训练日';

  @override
  String get anCheckSessionMuscle => '每次训练每块肌肉的组数';

  @override
  String get anCheckSessionWorkload => '单次训练量';

  @override
  String get anCheckSessionTime => '训练时长';

  @override
  String get anCheckProgression => '进阶';

  @override
  String get anCheckDeload => '轻松周';

  @override
  String get anCheckEffort => '强度目标';

  @override
  String get anSectionFindings => '需要看的地方';

  @override
  String get anSectionOnTarget => '达标';

  @override
  String get anSectionWeeks => '周';

  @override
  String get anWeeksHint => '每一周的组数。点按某周进行检查。';

  @override
  String anWeekShort(String week) {
    return 'W$week';
  }

  @override
  String get anWeekLighter => '较轻';

  @override
  String anShowingWeek(String week) {
    return '第 $week 周';
  }

  @override
  String get anSectionVolume => '各肌肉每周组数';

  @override
  String get anVolumeHint => '阴影：适合你目标的范围。点按肌肉查看是哪些动作在练它。';

  @override
  String get anSectionGrid => '每天练的肌肉';

  @override
  String get anGridHint => '每块肌肉每天的组数。有边框：连续两天高强度。';

  @override
  String get anSectionFigure => '身体图上的组数';

  @override
  String get anSectionBalance => '平衡';

  @override
  String get anBalancePush => '推';

  @override
  String get anBalancePull => '拉';

  @override
  String get anBalanceKnee => '膝';

  @override
  String get anBalanceHip => '臀部';

  @override
  String anBalanceRange(String min, String max, String first, String second) {
    return '参考：$second为$first的 $min–$max 倍';
  }

  @override
  String get anSectionPatterns => '动作模式';

  @override
  String get anPatternMissing => '无';

  @override
  String get anSectionReps => '次数范围';

  @override
  String get anRepsHeavy => '大重量 1–5';

  @override
  String get anRepsModerate => '中等 6–12';

  @override
  String get anRepsLight => '轻重量 13+';

  @override
  String get anSectionTime => '训练时长';

  @override
  String anTimeBudget(String minutes) {
    return '你的训练时长：$minutes 分钟';
  }

  @override
  String get anTimeNoBudget => '保存训练档案，即可按你的时间检查训练。';

  @override
  String anDrillTarget(String min, String max) {
    return '适合你目标的范围：每周 $min–$max 组';
  }

  @override
  String anDrillEmpty(String muscle) {
    return '这个计划中没有练$muscle的动作。';
  }

  @override
  String get anDrillHelper => '辅助肌肉按部分组数计算。';

  @override
  String anDrillPerWeek(String sets) {
    return '每周 $sets';
  }

  @override
  String get anPatternSquat => '深蹲';

  @override
  String get anPatternHinge => '髋铰链';

  @override
  String get anPatternHorizontalPush => '水平推';

  @override
  String get anPatternVerticalPush => '过头推';

  @override
  String get anPatternHorizontalPull => '划船';

  @override
  String get anPatternVerticalPull => '垂直拉';

  @override
  String get anLiftSquat => '深蹲';

  @override
  String get anLiftBench => '卧推';

  @override
  String get anLiftDeadlift => '硬拉';

  @override
  String get anLiftOverhead => '过头推举';

  @override
  String anVolumeTitle(String muscle, String sets) {
    return '$muscle：每周 $sets';
  }

  @override
  String anVolumeLow(String min, String max) {
    return '低于适合你目标的每周 $min–$max 组。大约到这个量之前，组数越多增长越多。';
  }

  @override
  String get anVolumeMissing => '计划中没有直接练它的动作。';

  @override
  String anVolumeHigh(String min, String max) {
    return '高于适合你目标的每周 $min–$max 组。再多很少带来增长，却增加恢复负担。';
  }

  @override
  String anFrequencyTitle(String muscle, String days) {
    return '$muscle：每周 $days';
  }

  @override
  String anFrequencyBody(String days) {
    return '把同样的组数分散到每周至少 $days，效果更好。';
  }

  @override
  String anSessionMuscleTitle(String muscle, String sets, String day) {
    return '$muscle：$day有 $sets';
  }

  @override
  String anSessionMuscleBody(String sets) {
    return '一次训练中，单块肌肉超过约 $sets后，再加组收效甚微。';
  }

  @override
  String anBackToBackTitle(String muscle, String day, String nextDay) {
    return '$muscle：$day和$nextDay';
  }

  @override
  String anBackToBackSameTitle(String muscle, String day) {
    return '$muscle：$day，连续两天';
  }

  @override
  String anBackToBackBody(String sets, String nextSets) {
    return '连续两天分别做 $sets和 $nextSets，恢复时间很少。';
  }

  @override
  String anPatternTitle(String pattern) {
    return '缺少$pattern';
  }

  @override
  String get anPatternBody => '涵盖基本动作的计划能均衡锻炼全身。';

  @override
  String anPushPullTitle(String push, String pull) {
    return '每周推 $push · 拉 $pull';
  }

  @override
  String get anPushPullBody => '常见的参考是拉和推的量差不多。';

  @override
  String anQuadHingeTitle(String quad, String hinge) {
    return '每周膝 $quad · 髋 $hinge';
  }

  @override
  String get anQuadHingeBody => '常见的参考是髋部训练（髋铰链、腿弯举）与膝部训练（深蹲、弓步、腿屈伸）的量接近。';

  @override
  String anRepsHeavyTitle(String share) {
    return '$share% 的组是 1–5 次';
  }

  @override
  String get anRepsHeavyBody => '对你的目标来说，大多数组做 6 次以上效果更好。非常重的组带来的增长相同，却需要更多恢复。';

  @override
  String get anRepsNoHeavyTitle => '主要动作没有大重量组';

  @override
  String anRepsFewHeavyTitle(String share) {
    return '主要动作中有 $share% 是大重量组';
  }

  @override
  String get anRepsStrengthBody => '想在哪些动作上变强，就在那些动作上练 1–5 次的大重量组，力量增长最多。';

  @override
  String anKeyLiftMissingTitle(String lift) {
    return '缺少$lift';
  }

  @override
  String get anKeyLiftMissingBody => '想在某个动作上变强，计划里就要练它。';

  @override
  String anKeyLiftTitle(String lift, String sets, String days) {
    return '$lift：每周 $days，共 $sets';
  }

  @override
  String anKeyLiftBody(String sets, String days) {
    return '这个动作每周约 $sets，分散到 $days或更多，力量会提升。';
  }

  @override
  String anWorkloadTitle(String day, String sets) {
    return '$day：$sets';
  }

  @override
  String anWorkloadBody(String sets) {
    return '一次训练超过约 $sets后，最后几组的专注度和强度会下降。';
  }

  @override
  String anTimeTitle(String day, String minutes) {
    return '$day：约 $minutes';
  }

  @override
  String anTimeBody(String minutes) {
    return '超过了你每次训练的 $minutes。';
  }

  @override
  String get anProgressionTitle => '每周都一样';

  @override
  String get anProgressionBody => '每周没有变化，也没有设置进阶规则，所以计划不会告诉你何时加重或加次数。';

  @override
  String anDeloadMissingTitle(String weeks) {
    return '$weeks 周没有轻松周';
  }

  @override
  String get anDeloadMissingBody => '偶尔安排较轻的一周能消除疲劳，让高强度周持续有效。';

  @override
  String anDeloadHeavyTitle(String week) {
    return '第 $week 周几乎没有减轻';
  }

  @override
  String anDeloadHeavyBody(String share) {
    return '它保留了普通周 $share% 的组数，强度相同。';
  }

  @override
  String get anEffortTitle => '没有强度目标';

  @override
  String get anEffortBody => '没有任何一组说明该用多大强度，所以各周无法区分何时发力、何时放松。';

  @override
  String get anOnTargetBody => '这里不需要改动。';

  @override
  String anFixAddSets(String sets, String muscle) {
    return '$muscle每周增加约 $sets。';
  }

  @override
  String anFixRemoveSets(String sets, String muscle) {
    return '$muscle每周减少约 $sets。';
  }

  @override
  String anFixSpread(String muscle, String days) {
    return '$muscle每周练 $days：把一部分组移到另一天。';
  }

  @override
  String anFixMoveSets(String sets, String muscle, String day) {
    return '把$muscle的约 $sets从$day移到另一天。';
  }

  @override
  String anFixSpaceDays(String day, String nextDay, String muscle) {
    return '在$day和$nextDay之间安排一个休息日，或从其中一天去掉$muscle训练。';
  }

  @override
  String anFixSpaceSameDay(String day, String muscle) {
    return '在两个$day之间安排一个休息日，或从其中一天去掉$muscle训练。';
  }

  @override
  String get anFixPatternSquat => '添加深蹲、腿举或弓步。';

  @override
  String get anFixPatternHinge => '添加罗马尼亚硬拉、臀推或背部伸展。';

  @override
  String get anFixPatternHorizontalPush => '添加卧推、俯卧撑或坐姿推胸。';

  @override
  String get anFixPatternVerticalPush => '添加过头推举。';

  @override
  String get anFixPatternHorizontalPull => '添加划船。';

  @override
  String get anFixPatternVerticalPull => '添加引体向上或高位下拉。';

  @override
  String anFixMorePull(String sets) {
    return '每周增加约 $sets划船或下拉。';
  }

  @override
  String anFixMorePush(String sets) {
    return '每周增加约 $sets推举或俯卧撑。';
  }

  @override
  String anFixMoreKnee(String sets) {
    return '每周增加约 $sets深蹲、弓步或腿屈伸。';
  }

  @override
  String anFixMoreHip(String sets) {
    return '每周增加约 $sets髋铰链或腿弯举。';
  }

  @override
  String get anFixModerateReps => '把一部分组改为 6–12 次。';

  @override
  String get anFixHeavyReps => '把主要动作的部分组做成大重量：1–5 次。';

  @override
  String get anFixLightReps => '增加一些 13–20 次的较轻组。';

  @override
  String anFixTrimSets(String sets, String day) {
    return '$day减少约 $sets，或分成两天练。';
  }

  @override
  String anFixTrimMinutes(String minutes, String day) {
    return '$day减少约 $minutes：减少组数或缩短休息。';
  }

  @override
  String get anFixLiftSquat => '添加深蹲或相近的变式。';

  @override
  String get anFixLiftBench => '添加卧推或相近的变式。';

  @override
  String get anFixLiftDeadlift => '添加硬拉或相近的变式。';

  @override
  String get anFixLiftOverhead => '添加过头推举或相近的变式。';

  @override
  String anFixLiftSets(String sets, String exercise) {
    return '把$exercise逐步增加到每周约 $sets。';
  }

  @override
  String anFixLiftDays(String exercise, String days) {
    return '$exercise每周练 $days。';
  }

  @override
  String get anFixProgression => '设置进阶规则，或让后面几周稍难一些。';

  @override
  String anFixDeload(String weeks) {
    return '大约每 $weeks 周安排一个轻松周。';
  }

  @override
  String anFixLightenDeload(String week) {
    return '第 $week 周减少约三分之一的组数，或离力竭更远一些。';
  }

  @override
  String get anFixEffort => '为主要的正式组设置保留次数。';

  @override
  String get anSectionSessionVolume => '每块肌肉的组数';

  @override
  String get anSessionVolumeHint => '这次训练中每块肌肉的组数。阴影：超过后再加组收效甚微。';

  @override
  String get anWeeksLegend => '浅色柱表示较轻的周。';

  @override
  String anDrillTitle(String muscle, String sets) {
    return '$muscle：每周 $sets';
  }

  @override
  String get choiceStepperHint => '上下滑动可更改';

  @override
  String get choiceFilter => '筛选';

  @override
  String choiceFilterLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '筛选，已启用 $count 项',
      zero: '筛选',
    );
    return '$_temp0';
  }

  @override
  String get choiceShowing => '显示';

  @override
  String get choiceReset => '重置';

  @override
  String get choicePrevious => '上一个';

  @override
  String get choiceNext => '下一个';

  @override
  String get choiceRangeLightest => '最轻';

  @override
  String get choiceRangeHeaviest => '最重';

  @override
  String get choiceRangeStep => '档位';

  @override
  String get choiceRangeAlsoHas => '另外还有';

  @override
  String get choiceRangeAdd => '添加重量';

  @override
  String choiceRangeRemove(String weight) {
    return '移除 $weight';
  }

  @override
  String get gymWeightsRange => '范围';

  @override
  String get gymWeightsPickEach => '逐个选择';

  @override
  String gymDumbbellPairs(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 对',
    );
    return '$_temp0';
  }

  @override
  String gymKettlebellCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 个壶铃',
    );
    return '$_temp0';
  }

  @override
  String get gymKettlebellHowMany => '每种有几个';

  @override
  String gymWeightTimes(int count) {
    return '×$count';
  }

  @override
  String gymWeightCountOf(String weight) {
    return '$weight 有几个';
  }

  @override
  String get puAvailable => '有更新';

  @override
  String puVersions(String from, String to) {
    return '版本 $from → $to';
  }

  @override
  String puVersionTo(String to) {
    return '版本 $to';
  }

  @override
  String puTitle(String program) {
    return '更新“$program”';
  }

  @override
  String get puStays => '训练记录、你的备注和你设置的视频会保留。你替换过的动作也会保留，并使用新的组。';

  @override
  String get puStaysEdited =>
      '你对这个计划的更改会保留，训练记录、你的备注和你设置的视频也会保留。你替换过的动作保留，并使用新的组。';

  @override
  String get puLosesEdits =>
      '你的副本无法与新版本合并。更新会覆盖你对计划的更改。训练记录、你的备注、你设置的视频，以及仍在计划中的动作的替换会保留。';

  @override
  String get puOwn => '新版本中没有';

  @override
  String get puOwnHint => '勾选的动作会留在你的计划中。';

  @override
  String get puChanges => '更改内容';

  @override
  String get puChangesHint => '取消勾选某个动作，它就保持原样。';

  @override
  String get puNoChanges => '动作、组和备注都没有变化。';

  @override
  String get puUpdate => '更新计划';

  @override
  String get puReplace => '替换我的版本';

  @override
  String get puReplaceTitle => '替换你的版本？';

  @override
  String puReplaceBody(String program) {
    return '你对“$program”的更改会丢失。此操作无法撤销。';
  }

  @override
  String get puKeep => '保留我的版本';

  @override
  String puUpdated(String program) {
    return '“$program”已更新';
  }

  @override
  String get puNotUpdated => '计划在此期间发生了变化。没有进行更新。';

  @override
  String get puEveryWeek => '每一周';

  @override
  String puWeeks(int count, String weeks) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '第 $weeks 周',
    );
    return '$_temp0';
  }

  @override
  String puFromTo(String what, String from, String to) {
    return '$what $from → $to';
  }

  @override
  String get puWeekCount => '周';

  @override
  String get puPercent => '1RM 的 %';

  @override
  String get puReps => '次数';

  @override
  String get puWarmups => '热身';

  @override
  String get puRest => '休息';

  @override
  String get puAdded => '新增';

  @override
  String get puRemoved => '移除';

  @override
  String puReplacedBy(String exercise) {
    return '替换为“$exercise”';
  }

  @override
  String get puRestChanged => '休息有变化';

  @override
  String get puWarmupsChanged => '热身组有变化';

  @override
  String get puTechniqueChanged => '最后一组的技巧有变化';

  @override
  String get puSubstitutesChanged => '替代动作有变化';

  @override
  String get puOtherChanged => '顺序、超级组或记录方式有变化';

  @override
  String puNotes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 个动作的备注已改写。',
    );
    return '$_temp0';
  }

  @override
  String puVideos(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 个动作的视频有变化。',
    );
    return '$_temp0';
  }

  @override
  String puRenamed(String from, String to) {
    return '“$from”现在叫“$to”。';
  }

  @override
  String bpWeekPager(String unit, int week, int total) {
    String _temp0 = intl.Intl.selectLogic(unit, {'cycle': '周期', 'other': '周'});
    return '第 $week $_temp0，共 $total';
  }

  @override
  String get chartRange1M => '1月';

  @override
  String get chartRange3M => '3月';

  @override
  String get chartRange6M => '6月';

  @override
  String get chartRange1Y => '1年';

  @override
  String get chartRangeAll => '全部';

  @override
  String get bodyChartRangeTooFew => '这个范围内的称重不足两次。请选择更长的范围。';

  @override
  String get libFilterShow => '显示';

  @override
  String libFilterOnlyGym(String gym) {
    return '仅“$gym”有的器材';
  }

  @override
  String libFilterGymHides(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '隐藏 $count 个动作',
      zero: '这里没有隐藏任何动作',
    );
    return '$_temp0';
  }

  @override
  String thProgramSpot(String unit, String program, int week, int day) {
    String _temp0 = intl.Intl.selectLogic(unit, {'cycle': '周期', 'other': '周'});
    return '$program · 第 $week $_temp0 · 第 $day 天';
  }

  @override
  String thProgramDay(String program, int day) {
    return '$program · 第 $day 天';
  }

  @override
  String thWeekDay(String unit, int week, int day) {
    String _temp0 = intl.Intl.selectLogic(unit, {'cycle': '周期', 'other': '周'});
    return '第 $week $_temp0 · 第 $day 天';
  }

  @override
  String get thPlannedEyebrow => '今天的安排';

  @override
  String thAboutMinutes(int minutes) {
    return '约 $minutes 分钟';
  }

  @override
  String thMoreExercises(int count) {
    return '还有 $count 个';
  }

  @override
  String thAlsoToday(String what) {
    return '今天还有：$what';
  }

  @override
  String get thDoSomethingElse => '做点别的';

  @override
  String get thTrainAnyway => '还是要练';

  @override
  String get thStart => '开始';

  @override
  String thInsteadOf(String name) {
    return '替代“$name”';
  }

  @override
  String get thInsteadOfRest => '在休息日训练';

  @override
  String thStaysPlanned(String name) {
    return '除非你跳过，否则“$name”仍在安排中。';
  }

  @override
  String get thOptSmart => '智能训练';

  @override
  String get thOptSmartBody => '根据已恢复的肌肉为今天生成';

  @override
  String get thOptRoutine => '模板';

  @override
  String get thOptRoutineNone => '自己创建，或用现成的';

  @override
  String get thOptOtherDay => '本周的其他训练日';

  @override
  String get thOptCardio => '有氧';

  @override
  String get thOptCardioBody => '跑步、骑行、划船等';

  @override
  String get thOptEmpty => '空白训练';

  @override
  String get thOptEmptyBody => '边练边加动作';

  @override
  String get thOptSkip => '跳过这一天';

  @override
  String thAndMore(String names, int count) {
    return '$names 等（另 $count 个）';
  }

  @override
  String get thInProgress => '进行中';

  @override
  String thExercisesOf(int done, int total) {
    return '$done/$total 个动作';
  }

  @override
  String thSetsOf(int done, int total) {
    return '$done/$total 组';
  }

  @override
  String get thNext => '下一个';

  @override
  String thElapsed(int minutes) {
    return '$minutes 分钟';
  }

  @override
  String get thEndWorkout => '结束训练';

  @override
  String get thEndTitle => '结束这次训练？';

  @override
  String get thEndBody => '已记录的内容会保留，之后仍可在摘要中编辑。';

  @override
  String get thEndConfirm => '结束训练';

  @override
  String get dsDoneToday => '今天已完成';

  @override
  String dsTotal(String facts) {
    return '总计：$facts';
  }

  @override
  String dsSessions(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 次训练',
    );
    return '$_temp0';
  }

  @override
  String dsRecords(int count, String names) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 项纪录：$names',
    );
    return '$_temp0';
  }

  @override
  String thUpNext(String when) {
    return '接下来 · $when';
  }

  @override
  String get thRestEyebrow => '休息日';

  @override
  String get thRestTitle => '好好恢复，更强回归';

  @override
  String get thRestBody => '恢复也是训练的一部分。睡眠和散步比多练一次更有帮助。';

  @override
  String get thPartLegs => '腿';

  @override
  String get thPartPush => '胸、肩、肱三头肌';

  @override
  String get thPartPull => '背和肱二头肌';

  @override
  String get thReadyFresh => '已恢复';

  @override
  String get thReadyAlmost => '快恢复了';

  @override
  String get thReadyToday => '今天晚些时候恢复';

  @override
  String get thReadyTomorrow => '明天恢复';

  @override
  String thReadyOn(String weekday) {
    return '$weekday恢复';
  }

  @override
  String get thNothingEyebrow => '今天没有安排';

  @override
  String get thNothingTitle => '想练就练';

  @override
  String get thStartSmart => '开始智能训练';

  @override
  String thSmartAbout(String title, int minutes) {
    return '$title · 约 $minutes 分钟';
  }

  @override
  String get thRoutinesTitle => '或选择你的模板';

  @override
  String thAllRoutines(int count) {
    return '全部 $count 个';
  }

  @override
  String get thStartEmpty => '开始空白训练';

  @override
  String get thWelcome => '欢迎';

  @override
  String get thFirstTitle => '来完成你的第一次训练吧';

  @override
  String get thFirstBody => '选一个现成计划，“今天”会显示每天练什么。';

  @override
  String get thPickProgram => '选择计划';

  @override
  String thCycleWorkouts(int done, int planned) {
    String _temp0 = intl.Intl.pluralLogic(
      planned,
      locale: localeName,
      other: '本轮 $done/$planned 次训练',
    );
    return '$_temp0';
  }

  @override
  String thLiftingDays(int done, int planned) {
    return '$done/$planned 个力量训练日';
  }

  @override
  String thLiftingDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 个力量训练日',
    );
    return '$_temp0';
  }

  @override
  String thCardioOf(int done, int target) {
    return '有氧 $done/$target 分钟';
  }

  @override
  String thCardioMinutes(int minutes) {
    return '$minutes 分钟有氧';
  }

  @override
  String get thLegsRecovering => '腿部恢复中';

  @override
  String get thLegsFresh => '腿部已恢复';

  @override
  String get thUpperRecovering => '上肢恢复中';

  @override
  String get thUpperFresh => '上肢已恢复';

  @override
  String thStripDay(String day, String state) {
    return '$day：$state';
  }

  @override
  String get thStripTrained => '已训练';

  @override
  String get thStripLifting => '已安排力量训练';

  @override
  String get thStripCardio => '已安排有氧';

  @override
  String get thStripFree => '没有安排';

  @override
  String get cardioYourWeek => '你的一周';

  @override
  String get cardioWeeklyTarget => '每周目标';

  @override
  String get cardioTargetNone => '无';

  @override
  String get cardioNoCardioPlanned => '没有为你安排有氧';

  @override
  String get cardioAfterLifting => '力量训练后';

  @override
  String get cardioAfterLiftingHint => '在力量训练日结束时做一段短而轻松的有氧';

  @override
  String get cardioStandalone => '单独的有氧';

  @override
  String get cardioStandaloneHint => '在没有力量训练的日子';

  @override
  String get cardioShapeLength => '时长';

  @override
  String get cardioShapeActivity => '活动';

  @override
  String cardioSettingsRowSubtitle(int minutes, String shapes) {
    return '每周 $minutes 分钟 · $shapes';
  }

  @override
  String get cardioShapesBoth => '力量训练后 + 单独';

  @override
  String get cardioShapesAfter => '力量训练后';

  @override
  String get cardioShapesStandalone => '单独';

  @override
  String get cardioSettingsRowNone => '未安排有氧';

  @override
  String get wpReasonAfterLifting => '力量训练后的轻松放松：身体已经热了，不用热身。';

  @override
  String get cardioWhyAfterLifting => '今天力量训练后的短时轻松有氧：不用热身，直接进入 2 区。';

  @override
  String wpPlusCardio(int minutes) {
    return '+ $minutes 分钟有氧';
  }

  @override
  String get daWhyAfterLifting => '力量训练后的轻松有氧还没做。';

  @override
  String get gymWeightBands => '弹力带';

  @override
  String get gymBandsUnlisted => '未列出 · 任意颜色';

  @override
  String gymBandsSummary(int count, String from, String to) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 条弹力带 · $from 到 $to',
    );
    return '$_temp0';
  }

  @override
  String get gymBandsHint => '从最轻开始。拖动排序：这个顺序就是从最轻松到最难的阶梯。';

  @override
  String get gymBandsEmpty => '还没有列出弹力带。在你列出之前，各组从基本颜色中选择。';

  @override
  String get gymBandsStartPower => '力量弹力带';

  @override
  String get gymBandsStartMini => '迷你弹力带';

  @override
  String get gymBandsStartFrom => '从常见套装开始';

  @override
  String get gymBandAdd => '添加弹力带';

  @override
  String get gymBandsSort => '按阻力排序';

  @override
  String get gymBandsClear => '清空列表';

  @override
  String gymBandEdit(String band) {
    return '编辑$band';
  }

  @override
  String get gymBandColour => '颜色';

  @override
  String get gymBandName => '名称';

  @override
  String get gymBandNameHint => '可选，例如：轻型或 41 毫米';

  @override
  String gymBandResistance(String unit) {
    return '阻力（$unit）';
  }

  @override
  String get gymBandResistanceHint => '可选。弹力带通常标注一个范围；填一个值也可以。';

  @override
  String get gymBandFrom => '从';

  @override
  String get gymBandTo => '到';

  @override
  String get gymBandCount => '数量';

  @override
  String get gymBandRemove => '移除弹力带';

  @override
  String gymBandRange(String from, String to) {
    return '$from–$to';
  }

  @override
  String get choiceGymBands => '这个健身房的弹力带';

  @override
  String get choiceGymBandsAssist => '健身房弹力带，用于助力';

  @override
  String get choiceGymBandsResist => '健身房弹力带，作为负重';

  @override
  String get choiceGymBandsHelp => '每组从你所在健身房的弹力带中选一条，由轻到重。没有列出弹力带的健身房提供基本颜色。';

  @override
  String get bandRoleTitle => '弹力带';

  @override
  String get bandRoleAssists => '助力';

  @override
  String get bandRoleResists => '作为负重';

  @override
  String get bandRoleAssistsHelp => '弹力带越轻越难；不用弹力带最难。';

  @override
  String get bandRoleResistsHelp => '弹力带越重越难。每组一条弹力带。';

  @override
  String get bandTarget => '目标弹力带';

  @override
  String get bandTargetNone => '无';

  @override
  String bandTargetSummary(String band) {
    return '$band弹力带';
  }

  @override
  String get choiceUseOwnList => '改用自己的列表';

  @override
  String bandEstimatedLoad(String weight) {
    return '≈ $weight（估算）';
  }

  @override
  String get cardioPhaseHaptics => '阶段切换时振动';

  @override
  String get cardioPhaseHapticsHint => '有氧进入下一阶段时，手机和 Apple Watch 会强烈振动。';

  @override
  String get cardioPhaseCues => '显示并播报阶段切换';

  @override
  String get cardioPhaseCuesHint => '3 秒倒计时和全屏横幅，并播放休息计时器的声音。';

  @override
  String cardioPhaseOf(int phase, int phases) {
    return '第 $phase 阶段，共 $phases 阶段';
  }

  @override
  String cardioRoundOf(int round, int rounds) {
    return '第 $round 轮，共 $rounds 轮';
  }

  @override
  String get cardioPhaseLeft => '剩余';

  @override
  String cardioPhaseThen(String phase) {
    return '然后是$phase';
  }

  @override
  String get cardioPhaseLast => '最后阶段';

  @override
  String get cardioPhaseByHand => '完成后点按“下一个”';

  @override
  String get cardioPhaseRestart => '重新开始本阶段';

  @override
  String get cardioPhaseRestarted => '本阶段已重新开始';

  @override
  String get cardioPhaseTimeline => '本次有氧';

  @override
  String cardioPhaseToGo(String time) {
    return '还剩 $time';
  }

  @override
  String get cardioPhaseNow => '当前';

  @override
  String cardioPhaseStartsIn(String phase) {
    return '即将$phase';
  }

  @override
  String cardioPhaseStarted(String phase) {
    return '现在：$phase';
  }

  @override
  String get cardioLiveFullScreen => '全屏';

  @override
  String get cardioLiveFullScreenHint => '结束时，时间、距离和心率会保存到下一组。';

  @override
  String get devicesHeartFrom => '心率来自';

  @override
  String devicesHeartUsing(String device) {
    return '使用 $device';
  }

  @override
  String devicesHeartFallback(String primary, String device) {
    return '$primary 没有发送数据 · 使用 $device';
  }

  @override
  String get devicesHeartNone => '没有收到心率';

  @override
  String get devicesHeartInUse => '当前心率来源';

  @override
  String get tabWellness => '身心';

  @override
  String get profileExercisesHint => '动作库、自定义动作、视频';

  @override
  String get wlRowOff => '关';

  @override
  String get wlRowOn => '开';

  @override
  String wlRowOnWith(String store) {
    return '开 · $store';
  }

  @override
  String get wlPageOn => '全部集中在一处';

  @override
  String get wlPageOff => '关';

  @override
  String get wlMasterOnHint => '“今天”显示准备度、睡眠和酸痛，并显示“身心”标签页';

  @override
  String get wlMasterOffHint => '关闭：“今天”没有卡片，也没有“身心”标签页';

  @override
  String get wlGroupConnections => '连接';

  @override
  String get wlGroupToday => '在“今天”';

  @override
  String get wlGroupTab => '在“身心”标签页';

  @override
  String get wlGroupSleep => '睡眠';

  @override
  String get wlGroupData => '数据';

  @override
  String get wlSyncHint => '写入训练和体重；读取睡眠和心脏数据';

  @override
  String get wlSyncHintOff => '仍会写入你的训练和体重';

  @override
  String get wlAllowAction => '允许';

  @override
  String get wlSoreness => '酸痛';

  @override
  String get wlSorenessHint => '仍在恢复的肌肉';

  @override
  String get wlScores => '准备度和睡眠评分';

  @override
  String get wlScoresHint => '关闭后两项都隐藏，“今天”也不显示';

  @override
  String get wlTrainingLoad => '训练负荷';

  @override
  String get wlTrainingLoadHint => '负荷度刻度盘和负荷卡片';

  @override
  String get wlShownWithActivity => '有记录或导入的活动时显示';

  @override
  String get wlMuscleRecovery => '肌肉恢复';

  @override
  String get wlBiomarkers => '生理指标';

  @override
  String get wlBodyWeightOnly => '没有手表时只有体重';

  @override
  String get wlNeedsWatch => '需要手表';

  @override
  String get wlSleepGoal => '睡眠目标';

  @override
  String get wlSleepGoalBody => '平常的夜晚你想睡多久。训练和睡眠债会在此基础上增加。';

  @override
  String get wlSleepGoalSteps => '以 15 分钟为单位 · 6 到 10 小时';

  @override
  String wlHours(int hours) {
    return '$hours 小时';
  }

  @override
  String wlHoursMinutes(int hours, String minutes) {
    return '$hours 小时 $minutes';
  }

  @override
  String wlDuration(int hours, String minutes) {
    return '$hours 小时 $minutes 分钟';
  }

  @override
  String wlMinutes(int minutes) {
    return '$minutes 分钟';
  }

  @override
  String get wlDone => '完成';

  @override
  String get wlReadiness => '准备度';

  @override
  String get wlSleep => '睡眠';

  @override
  String get wlStrain => '负荷度';

  @override
  String get wlNoData => '无数据';

  @override
  String get wlNeedsAccess => '需要访问权限';

  @override
  String get wlLearning => '学习中';

  @override
  String get wlNotScored => '还没有评分';

  @override
  String wlAsleep(String time) {
    return '睡眠 $time';
  }

  @override
  String wlLearningCount(int nights, int total) {
    return '$nights/$total';
  }

  @override
  String get wlNoSleepLastNight => '昨晚没有睡眠数据';

  @override
  String get wlNoSleepThatNight => '那晚没有睡眠数据';

  @override
  String wlLearningOf(int nights, int total) {
    return '正在了解你的正常水平：$nights/$total 晚';
  }

  @override
  String wlStrainPoints(int points) {
    String _temp0 = intl.Intl.pluralLogic(
      points,
      locale: localeName,
      other: '$points 负荷分',
    );
    return '$_temp0';
  }

  @override
  String wlStrainSub(int points) {
    String _temp0 = intl.Intl.pluralLogic(
      points,
      locale: localeName,
      other: '$points 分',
    );
    return '$_temp0';
  }

  @override
  String get wlNothingYet => '今天还没有';

  @override
  String get wlRestDay => '休息日';

  @override
  String get wlAddTitle => '添加睡眠和准备度';

  @override
  String get wlAddBody => '每天早上给出准备度和睡眠评分，状态不佳时建议更轻的训练。';

  @override
  String wlConnect(String store) {
    return '连接 $store';
  }

  @override
  String get wlConnectNote => '仅读取。只有你开启后才会进入你的账户。';

  @override
  String get wlNewTitle => '新功能：睡眠和准备度';

  @override
  String wlNewBody(String store) {
    return '你的训练已与 $store 同步。允许读取睡眠和心脏数据，Sore Today 会为你的夜晚和早晨评分。';
  }

  @override
  String get wlStatusCalibrating => '校准中';

  @override
  String get wlStatusBelow => '低于平常';

  @override
  String get wlStatusSteady => '平稳';

  @override
  String get wlStatusBuilding => '提升中';

  @override
  String get wlStatusPushing => '冲击中';

  @override
  String get wlStatusOverreaching => '过量';

  @override
  String get wlLineCalibrating => '正在了解你平常的一周：需要 4 周和 8 个训练日。';

  @override
  String get wlLineBelow => '低于你平常的一周。';

  @override
  String get wlLineSteady => '保持着你的水平。';

  @override
  String get wlLineBuilding => '比平常多一点：进步就来自这里。';

  @override
  String get wlLinePushing => '训练量很大的一周；注意睡眠和准备度。';

  @override
  String get wlLineOverreaching => '远高于你平常的一周。';

  @override
  String wlLoadWeek(int points, String ratio) {
    String _temp0 = intl.Intl.pluralLogic(
      points,
      locale: localeName,
      other: '7 天 $points 分 · 平常一周的 $ratio 倍',
    );
    return '$_temp0';
  }

  @override
  String wlLoadWeekPlain(int points) {
    String _temp0 = intl.Intl.pluralLogic(
      points,
      locale: localeName,
      other: '7 天 $points 分',
    );
    return '$_temp0';
  }

  @override
  String wlUsualMark(int points) {
    return '平常 $points';
  }

  @override
  String wlLiftingPoints(int points) {
    return '力量 $points';
  }

  @override
  String wlCardioPoints(int points) {
    return '有氧 $points';
  }

  @override
  String wlLastNight(String from, String to) {
    return '昨晚 $from – $to';
  }

  @override
  String get wlHrv => 'HRV';

  @override
  String get wlNightHr => '夜间心率';

  @override
  String get wlBreathing => '呼吸';

  @override
  String get wlSpo2 => 'SpO₂';

  @override
  String get wlTemperature => '体温';

  @override
  String get wlTimeAsleep => '睡眠时长';

  @override
  String get wlBodyWeight => '体重';

  @override
  String get wlVo2max => '最大摄氧量';

  @override
  String get wlSteps => '步数';

  @override
  String get wlActiveEnergy => '活动能量';

  @override
  String get wlTyped => '手动输入';

  @override
  String get wlStrainLoadTitle => '负荷度与负荷';

  @override
  String wlScaleLine(int points, int reads) {
    return '你平常的训练日是 $points 分，所以那样的一天读数为 $reads。';
  }

  @override
  String get wlScaleDefault => '在 6 周内有 6 个训练日之前，负荷度使用 75 的标尺：75 分的一天读数为 63。';

  @override
  String get wlStrainInfo =>
      '负荷度是当天训练的负荷分：每个正式组 3 分，轻松组 1.5 分，有氧每分钟按心率区间计分。它按你平常的训练日换算，因此对大多数人来说，那样的一天读数约为 60。';

  @override
  String get wlLoadInfo =>
      '训练负荷是最近 7 天的负荷分与你平常一周（最近 6 周 ÷ 6）的比较。它只描述这一周，不做任何预测。';

  @override
  String get wlSessions => '今天';

  @override
  String wlHardSets(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 个吃力组 × 3',
    );
    return '$_temp0';
  }

  @override
  String wlEasySets(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 个轻松组 × 1.5',
    );
    return '$_temp0';
  }

  @override
  String wlZoneMinutes(int minutes, int zone, String weight) {
    return '$zone 区 $minutes 分钟 × $weight';
  }

  @override
  String wlCardioMinutes(int minutes, String weight) {
    return '$minutes 分钟 × $weight';
  }

  @override
  String get wlLoadPoints => '负荷分';

  @override
  String wlTotalPoints(int points) {
    return '= $points';
  }

  @override
  String get wlNoTraining => '这天没有训练。';

  @override
  String wlLoadAgainst(int points, int usual) {
    String _temp0 = intl.Intl.pluralLogic(
      points,
      locale: localeName,
      other: '最近 7 天 $points 分，平常一周为 $usual 分。',
    );
    return '$_temp0';
  }

  @override
  String get wlSixWeeks => '6 周';

  @override
  String get wlBlocks => '每 7 天一段';

  @override
  String get wlUsualWeek => '平常一周';

  @override
  String get wlLifting => '力量训练';

  @override
  String get wlCardio => '有氧';

  @override
  String get wlSetsPerMuscle => '每块肌肉的组数';

  @override
  String get wlInProgress => '在“进步”中';

  @override
  String get wlWorkout => '训练';

  @override
  String get wlSorenessOverline => '酸痛';

  @override
  String wlRecovering(String muscles) {
    return '恢复中：$muscles';
  }

  @override
  String wlFromWorkouts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '根据你最近 $count 次训练',
    );
    return '$_temp0';
  }

  @override
  String get wlExportNote => '文件包含你的健康数据：睡眠、心脏、打卡和准备度。';

  @override
  String get wlInfo => '这是什么？';

  @override
  String get ciOverline => '打卡';

  @override
  String get ciPastOverline => '这天没有打卡';

  @override
  String get ciThreeQuestions => '三个问题';

  @override
  String get ciQuestion => '今天早上感觉如何？';

  @override
  String ciPastQuestion(String weekday) {
    return '$weekday早上感觉如何？';
  }

  @override
  String get ciBody => '酸痛、休息和压力的感受。';

  @override
  String get ciBodyNight => '酸痛、休息和压力的感受，以及睡眠时间。';

  @override
  String get ciCheckIn => '打卡';

  @override
  String get ciNotToday => '今天不打';

  @override
  String get ciAdd => '补打卡';

  @override
  String get ciLeaveEmpty => '留空';

  @override
  String get ciSheetTitle => '早晨打卡';

  @override
  String get ciTodayTitle => '今天的打卡';

  @override
  String ciAnsweredAt(String time) {
    return '$time 回答';
  }

  @override
  String get ciChangeAnyTime => '今天内随时可以更改。';

  @override
  String get ciLastNight => '昨晚';

  @override
  String get ciClear => '清除';

  @override
  String get ciBedtime => '就寝时间';

  @override
  String get ciWakeTime => '起床时间';

  @override
  String get ciSetTime => '设定';

  @override
  String get ciNightHint => '没有手表的睡眠数据：填写睡眠时间，或留空。';

  @override
  String ciInBed(String time) {
    return '卧床 $time';
  }

  @override
  String get ciSleepQuality => '睡眠质量';

  @override
  String get ciQualityLow => '1 很差';

  @override
  String get ciQualityHigh => '5 很好';

  @override
  String get ciSoreness => '酸痛';

  @override
  String get ciSorenessLow => '1 不酸痛';

  @override
  String get ciSorenessHigh => '5 非常酸痛';

  @override
  String get ciRested => '休息程度';

  @override
  String get ciRestedQuestion => '你觉得休息得怎么样？';

  @override
  String get ciRestedLow => '1 筋疲力尽';

  @override
  String get ciRestedHigh => '5 精力充沛';

  @override
  String get ciStress => '压力';

  @override
  String get ciStressLow => '1 平静';

  @override
  String get ciStressHigh => '5 压力很大';

  @override
  String get ciHeart => '静息心率或 HRV';

  @override
  String get ciOptional => '可选';

  @override
  String get ciRestingHr => '静息心率';

  @override
  String get ciBpm => '次/分';

  @override
  String get ciHrv => 'HRV';

  @override
  String get ciMs => '毫秒';

  @override
  String ciRange(int low, int high) {
    return '$low 到 $high';
  }

  @override
  String get ciSave => '保存';

  @override
  String get ciConfirmTitle => '这样对吗？';

  @override
  String ciConfirmShort(String from, String to, String length) {
    return '$from 到 $to 是 $length睡眠。不到一小时很少见，请检查起床时间。';
  }

  @override
  String ciConfirmLong(String from, String to, String length) {
    return '$from 到 $to 是 $length睡眠。超过 14 小时很少见，请检查就寝时间。';
  }

  @override
  String get ciChange => '更改';

  @override
  String get ciConfirmSave => '是的，保存';

  @override
  String get ciAnswersTitle => '今天早上的打卡';

  @override
  String get ciPastAnswersTitle => '那天早上的打卡';

  @override
  String ciOfFive(int value) {
    return '$value/5';
  }

  @override
  String get ciOfFiveSuffix => '/5';

  @override
  String ciNightLine(String from, String to, String length) {
    return '记录的睡眠 $from – $to，卧床 $length';
  }

  @override
  String ciQualityLine(String answer) {
    return '质量 $answer';
  }

  @override
  String ciTypedHr(int bpm) {
    return '静息心率 $bpm 次/分';
  }

  @override
  String ciTypedHrv(int ms) {
    return 'HRV $ms 毫秒';
  }

  @override
  String ciYouSaid(String answer) {
    return '你今天早上的回答：$answer';
  }

  @override
  String get wlDailyCheckIn => '每日打卡';

  @override
  String get wlDailyCheckInHint => '酸痛、休息、压力：每天早上点三下';

  @override
  String get wlCheckInShown => '打卡';

  @override
  String get wlCheckInShownHint => '今天早上的回答';

  @override
  String wlSetUpBody(String store) {
    return '一步步开启：了解功能、连接 $store、早晨打卡。';
  }

  @override
  String get wlSetUp => '设置身心功能';

  @override
  String get wlSetUpNote => '以前收集的数据会保留，直到你删除。';

  @override
  String wlDaysCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 天',
    );
    return '$_temp0';
  }

  @override
  String wlCheckInsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 次打卡',
    );
    return '$_temp0';
  }

  @override
  String wlStoredBoth(String days, String checkIns) {
    return '已存储 $days和 $checkIns';
  }

  @override
  String wlStoredOne(String what) {
    return '已存储 $what';
  }

  @override
  String get wgWhatTitle => '根据恢复情况训练';

  @override
  String get wgWhatBody => 'Sore Today 会读取你的睡眠和训练，每天早上告诉你该练多狠。';

  @override
  String get wgWhatToday => '“今天”上的准备度和酸痛';

  @override
  String get wgWhatTodayHint => '每天早上，训练之前';

  @override
  String get wgWhatLighter => '状态不佳时，“今天”会建议保持重量、减轻训练或做更轻松的有氧';

  @override
  String get wgWhatLighterHint => '由你选择，只对当天有效';

  @override
  String get wgWhatTab => '“身心”标签页';

  @override
  String get wgWhatTabHint => '睡眠、负荷度、精力和你的趋势';

  @override
  String get wgTurnOn => '开启身心功能';

  @override
  String get wgNotNow => '暂不';

  @override
  String get wgConnectBody => '你的手表或指环已在记录睡眠。Sore Today 会读取这些数据，为你的夜晚和早晨评分。';

  @override
  String get wgReadSleep => '睡眠';

  @override
  String get wgReadSleepHint => '睡眠阶段、时长、就寝时间';

  @override
  String get wgReadHeart => '心率变异性和夜间心率';

  @override
  String get wgReadHeartHint => '与你自己的正常水平相比';

  @override
  String get wgReadBody => '呼吸、血氧和体温';

  @override
  String get wgReadBodyHint => '只用于提醒，不会加分';

  @override
  String get wgWrites => '写入你的训练和体重';

  @override
  String get wgWritesHint => '与现在的同步相同';

  @override
  String wgConnectNote(String store) {
    return '仅读取。除非你允许账户同步，否则只留在这部手机上。接下来 $store 会询问你。';
  }

  @override
  String get wgCheckInTitle => '每天早上打卡';

  @override
  String get wgCheckInBody => '有多酸痛、休息得如何、压力多大：三个小问题。这些手表感觉不到。';

  @override
  String get wgCheckInNote => '没有手表？打卡也会询问你的睡眠时间。';

  @override
  String get wgTurnOnCheckIn => '开启';

  @override
  String get wgDoneTitle => '身心功能已开启';

  @override
  String get wgDoneBody => '负荷度和训练负荷现在就会根据你的记录计算；睡眠和打卡从今天开始保存。';

  @override
  String get wgConnected => '已连接';

  @override
  String get wgNotConnected => '未连接';

  @override
  String get wgMorningCheckIn => '早晨打卡';

  @override
  String get wgSorenessOnToday => '“今天”上的酸痛';

  @override
  String get wgTabAdded => '已添加到标签栏';

  @override
  String get wgWhere => '这些都可以在“我的 → 身心”中更改。';

  @override
  String get wgNewOverline => '新';

  @override
  String get wgNewTitle => '新功能：身心';

  @override
  String get wgNewBody => '每天早上在这里查看酸痛的肌肉、每日打卡，以及包含负荷度和训练负荷的“身心”标签页。';

  @override
  String get wgSetItUp => '去设置';

  @override
  String get wgNewNote => '大约一分钟。以后可在“我的 → 身心”中设置。';

  @override
  String get slGreat => '很好';

  @override
  String get slGood => '好';

  @override
  String get slFair => '一般';

  @override
  String get slPoor => '差';

  @override
  String get slTimeAsleep => '睡眠时长';

  @override
  String get slEfficiency => '效率';

  @override
  String get slContinuity => '连续性';

  @override
  String get slDeepSleep => '深睡';

  @override
  String get slRemSleep => 'REM 睡眠';

  @override
  String get slDip => '心率下降';

  @override
  String get slBedtimeConsistency => '就寝规律';

  @override
  String slWeight(String weight) {
    return '× $weight%';
  }

  @override
  String get slDeep => '深睡';

  @override
  String get slRem => 'REM';

  @override
  String get slLight => '浅睡';

  @override
  String get slAwake => '清醒';

  @override
  String get slLoggedByYou => '由你记录';

  @override
  String slAsleepNeeded(String needed) {
    return '睡眠 · 需要 $needed';
  }

  @override
  String slInBedNeeded(String needed) {
    return '卧床 · 需要 $needed';
  }

  @override
  String slTonight(String time) {
    return '今晚：$time';
  }

  @override
  String slDebt(String time) {
    return '欠 $time';
  }

  @override
  String slOfNeeded(String asleep, String needed) {
    return '$asleep，需要 $needed';
  }

  @override
  String slInBedOfNeeded(String inBed, String needed) {
    return '卧床 $inBed，需要 $needed';
  }

  @override
  String slEfficiencyValue(int percent) {
    return '占卧床时间的 $percent %';
  }

  @override
  String slAwakenings(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '醒来 $count 次',
      zero: '没有醒来',
    );
    return '$_temp0';
  }

  @override
  String slOf(String value, String target) {
    return '$value/$target';
  }

  @override
  String slDipValue(int percent, int day, int night) {
    return '$percent %：白天 $day，夜间 $night 次/分';
  }

  @override
  String slAsleepAt(String time) {
    return '$time 入睡';
  }

  @override
  String slInBedAt(String time) {
    return '$time 上床';
  }

  @override
  String slNoUsualBedtime(String at) {
    return '$at。一周内有 3 晚才能得出平常的就寝时间';
  }

  @override
  String slAtUsual(String at, String usual) {
    return '$at，与平常的 $usual 相同';
  }

  @override
  String slAfterUsual(String at, int minutes, String usual) {
    return '$at，比平常的 $usual 晚 $minutes 分钟';
  }

  @override
  String slBeforeUsual(String at, int minutes, String usual) {
    return '$at，比平常的 $usual 早 $minutes 分钟';
  }

  @override
  String get slMissingStages => '这一晚没有记录睡眠阶段，因此不计入深睡和 REM 睡眠。';

  @override
  String get slMissingDip => '没有前一天的心率，因此不计入心率下降。';

  @override
  String get slMissingBedtime => '最近 7 晚中有 3 晚数据后，才会计算就寝规律。';

  @override
  String get slMissingRest => '其他部分的权重会提高。';

  @override
  String get slQuality => '质量';

  @override
  String slYouSaid(int quality) {
    return '你评为 $quality/5';
  }

  @override
  String get slBedtime => '就寝时间';

  @override
  String get slToday => '今天';

  @override
  String slBankShort(String time) {
    return '最近 7 晚少睡 $time';
  }

  @override
  String slBankAhead(String time) {
    return '最近 7 晚多睡 $time';
  }

  @override
  String get slBankEven => '最近 7 晚刚好持平';

  @override
  String get slBankCaption => '与目标相差的分钟数，最新的在右侧。最近的夜晚权重最大；欠的睡眠会分几晚补回。';

  @override
  String slPlus(String time) {
    return '+ $time';
  }

  @override
  String get slYourGoal => '你的目标';

  @override
  String get slForTraining => '因当天的训练';

  @override
  String slPoints(int points) {
    String _temp0 = intl.Intl.pluralLogic(
      points,
      locale: localeName,
      other: '$points 分',
    );
    return '$_temp0';
  }

  @override
  String get slPayingBack => '补还睡眠债';

  @override
  String slQuarterOf(String time) {
    return '$time 的四分之一';
  }

  @override
  String get slChangeGoal => '更改睡眠目标';

  @override
  String get slLast14 => '最近 14 晚';

  @override
  String slGoal(String goal) {
    return '目标 $goal';
  }

  @override
  String get slBank => '睡眠账户';

  @override
  String get slNeededTonight => '今晚需要的睡眠';

  @override
  String get slNeededAfter => '次日晚上需要的睡眠';

  @override
  String get slStages => '睡眠阶段';

  @override
  String get slContributors => '构成因素';

  @override
  String get slLastNight => '昨晚';

  @override
  String get slInfo =>
      '睡眠评分以 100 分衡量你的主要睡眠与所需睡眠的差距：时长、效率、醒来次数、深睡和 REM 睡眠、心率下降幅度，以及就寝时间与平常有多接近。在打卡中记录的夜晚，按时长、质量回答和就寝时间评分。';

  @override
  String get slAsleep => '睡眠';

  @override
  String get slInBed => '卧床';

  @override
  String slQualityOf(int quality) {
    return '$quality/5';
  }

  @override
  String get slQualityLabel => '质量';

  @override
  String get slChangeNight => '更改就寝或起床时间';

  @override
  String get slLoggedNote => '没有手表或指环就没有睡眠阶段、效率和心率下降。手表记录的夜晚始终会取代你手动记录的。';

  @override
  String get slLoggedCaption => '手动记录的夜晚与测量的一样，计入所需睡眠和睡眠账户。';

  @override
  String get slNeedsWatchOrCheckIn => '需要手表或打卡';

  @override
  String get rdOverline => '准备度';

  @override
  String get rdHigh => '高';

  @override
  String get rdModerate => '中等';

  @override
  String get rdLow => '低';

  @override
  String get rdFromWatch => '来自手表';

  @override
  String get rdFromCheckIn => '来自打卡';

  @override
  String get rdFromBoth => '来自手表和打卡';

  @override
  String get rdLearningNormal => '正在了解你的正常水平';

  @override
  String rdChipHrv(int value) {
    return 'HRV $value';
  }

  @override
  String rdChipNightHr(int value) {
    return '夜间心率 $value';
  }

  @override
  String rdChipSleep(int score) {
    return '睡眠 $score';
  }

  @override
  String get rdAddFeel => '补充你的感受';

  @override
  String get rdAddFeelBody => '点三下，准备度就会计入。';

  @override
  String get rdLineBodySignals => '多项指标超出你的正常范围。轻松一天可能有帮助。';

  @override
  String rdLineLowHard(String name) {
    return '准备度偏低，而“$name”强度很高。';
  }

  @override
  String get rdLineLow => '今天准备度偏低，适合轻松一点。';

  @override
  String get rdLineOverreaching => '训练量很大的一周：远高于平常。';

  @override
  String rdLineSleepDebt(String time) {
    return '你本周少睡了 $time。';
  }

  @override
  String get rdLineBouncedBack => '经过两天低谷后，准备度又回到高位。';

  @override
  String get rdLineModerateHold => '准备度略低。今天保持重量可能更合适。';

  @override
  String rdLineModerate(String name) {
    return '准备度中等。“$name”照计划进行。';
  }

  @override
  String get rdLineModerateCardio => '准备度中等。有氧照计划进行。';

  @override
  String get rdLineModerateFree => '准备度中等。普通的一天。';

  @override
  String rdLineHigh(String name) {
    return '准备度很高。适合做“$name”。';
  }

  @override
  String get rdLineHighFree => '准备度很高。享受这一天。';

  @override
  String get rdLighterTitle => '今天练轻一点？';

  @override
  String get rdRestTitle => '今天轻松一点？';

  @override
  String get rdLighterBody => '三组以上的动作各减一组，计划设了 RIR 的多保留一次，不加重，有氧更轻松。仅限今天。';

  @override
  String get rdRestBody => '今天休息，或保留训练但练轻一点。你的计划不变。';

  @override
  String get rdGoLighter => '练轻一点';

  @override
  String get rdMoveIt => '移到明天';

  @override
  String get rdAsPlanned => '照计划训练';

  @override
  String get rdRestToday => '今天休息';

  @override
  String rdChoseLighter(String name) {
    return '今天的“$name”减轻了。';
  }

  @override
  String get rdChoseMoved => '已移到明天。';

  @override
  String get rdChoseRestOnly => '今天休息。';

  @override
  String rdChoseRest(String name) {
    return '今天休息。“$name”仍在你的安排中。';
  }

  @override
  String rdLighterNotice(String name) {
    return '“$name”今天已减轻';
  }

  @override
  String rdMovedNotice(String name) {
    return '“$name”已移到明天';
  }

  @override
  String get rdRestNotice => '已记为休息日';

  @override
  String get rdCantMove => '这一天无法移到明天';

  @override
  String get rdHoldTitle => '今天保持重量？';

  @override
  String get rdHoldBody => '所有动作的重量与上次相同。组数、次数和有氧照计划进行。仅限今天。';

  @override
  String get rdKeepWeights => '保持重量';

  @override
  String get rdCardioTitle => '今天有氧轻松一点？';

  @override
  String rdCardioBody(String name) {
    return '“$name”以轻松配速（2 区）进行，时间缩短约四分之一。仅限今天。';
  }

  @override
  String get rdMakeEasier => '轻松一点';

  @override
  String get rdAsPlannedShort => '照计划';

  @override
  String get rdNoteLearning => '仍在了解你的正常水平。';

  @override
  String get rdNoteCheckIn => '来自你的打卡。';

  @override
  String rdHeldNotice(String name) {
    return '“$name”：今天保持重量';
  }

  @override
  String get rdCardioNotice => '今天的有氧已调轻松';

  @override
  String rdChoseHold(String name) {
    return '“$name”：重量与上次相同，仅限今天。';
  }

  @override
  String rdChoseCardio(String name) {
    return '今天的“$name”更轻松。';
  }

  @override
  String get rdHeldChip => '重量不变';

  @override
  String get rdEasierChip => '今天更轻松';

  @override
  String get wlGroupTraining => '训练';

  @override
  String get rdApplies => '应用更改';

  @override
  String get rdAppliesAsk => '每天询问';

  @override
  String get rdAppliesAuto => '自动';

  @override
  String get rdAppliesAutoHint => '了解你的正常水平后';

  @override
  String get rdAppliesSheetBody => '当准备度建议保持重量或减轻训练时。';

  @override
  String get rdAppliesAskBody => '“今天”会询问一次，由你选择。只对当天有效。';

  @override
  String get rdAppliesAutoBody =>
      '开始当天第一次训练时自动应用，可以撤销。仅在了解你的正常水平后（21 晚）；在此之前由“今天”询问。';

  @override
  String rdWorkoutHold(int score) {
    return '准备度 $score · 今天重量与上次相同。';
  }

  @override
  String rdWorkoutLighter(int score) {
    return '准备度 $score · 今天减轻：少一组，不加重。';
  }

  @override
  String get rdWorkoutHoldPlain => '今天重量与上次相同。';

  @override
  String get rdWorkoutLighterPlain => '今天减轻：少一组，不加重。';

  @override
  String rdWorkoutEasier(int score) {
    return '准备度 $score · 今天有氧更轻松：2 区，缩短约四分之一。';
  }

  @override
  String get rdWorkoutEasierPlain => '今天有氧更轻松：2 区，缩短约四分之一。';

  @override
  String rdEasedIntervals(int rounds, String work, String main, int zone) {
    return '今天有氧更轻松：$rounds × $work 间歇改为 $zone 区匀速 $main。';
  }

  @override
  String rdEasedShorter(int zone, String after, String before) {
    return '今天有氧更轻松：$zone 区，$before 改为 $after。';
  }

  @override
  String rdEasedWhy(int score, String change) {
    return '准备度 $score · $change';
  }

  @override
  String rdEasedTitle(int zone) {
    return '匀速 · $zone 区';
  }

  @override
  String get rdKeepOriginal => '保持原样';

  @override
  String rdAutoHeldNotice(String name, int score) {
    return '“$name”：准备度 $score，重量不变';
  }

  @override
  String rdAutoLighterNotice(String name, int score) {
    return '“$name”：准备度 $score，已减轻';
  }

  @override
  String rdAutoEasierNotice(String name, int score) {
    return '“$name”：准备度 $score，已调轻松';
  }

  @override
  String get rdLighterChip => '今天减轻';

  @override
  String rdSubtitle(String date, String from, String to) {
    return '$date · 昨晚 $from – $to';
  }

  @override
  String get rdWentIntoIt => '构成';

  @override
  String get rdPartHrv => '心率变异性';

  @override
  String get rdPartNightHr => '夜间心率';

  @override
  String get rdPartSleep => '睡眠';

  @override
  String get rdPartBody => '身体';

  @override
  String rdWeight(int percent) {
    return '× $percent%';
  }

  @override
  String get rdPts => '分';

  @override
  String rdAdds(String points) {
    return '贡献 $points';
  }

  @override
  String rdHrvValue(int ms, String kind, int low, int high) {
    return '$ms 毫秒 $kind · 正常 $low–$high 毫秒';
  }

  @override
  String rdHrValue(int bpm, int low, int high) {
    return '$bpm 次/分 · 正常 $low–$high 次/分';
  }

  @override
  String get rdTyped => '手动输入';

  @override
  String rdSleepValue(int score, String band) {
    return '睡眠评分 $score · $band';
  }

  @override
  String rdBodyValue(int rested, int soreness, int stress) {
    return '打卡：休息 $rested，酸痛 $soreness，压力 $stress';
  }

  @override
  String get rdChange => '更改';

  @override
  String get rdLeftOut => '未计入';

  @override
  String get rdNoHrvShared => '你的设备不提供 HRV';

  @override
  String get rdNoHeart => '昨晚没有心脏数据';

  @override
  String get rdCheckInOff => '每日打卡已关闭';

  @override
  String get rdNoCheckIn => '这天没有打卡';

  @override
  String get rdNoSleepScore => '昨晚没有睡眠评分';

  @override
  String rdTotalPlain(String exact) {
    return '$exact，没有警示';
  }

  @override
  String rdTotalMinus(String exact, String off) {
    return '$exact – $off';
  }

  @override
  String rdPenaltyLine(String points, int strain) {
    return '因昨天的负荷度 $strain 扣 $points；没有心脏数据时才会计入。';
  }

  @override
  String get rdWarnings => '警示';

  @override
  String rdWarningsOff(String points) {
    return '–$points 分';
  }

  @override
  String get rdNoneLastNight => '昨晚没有';

  @override
  String get rdNoneBody => '呼吸、体温和血氧都在你的正常范围内。警示只会扣分。';

  @override
  String rdBreathing(String value) {
    return '呼吸 $value 次/分';
  }

  @override
  String rdTemperatureAbove(String value) {
    return '体温比你的平均值高 $value °C';
  }

  @override
  String rdSpo2(String value) {
    return 'SpO₂ $value %';
  }

  @override
  String rdNormalRange(String low, String high) {
    return '正常 $low–$high';
  }

  @override
  String get rdNoHrvNote => '根据心率和睡眠。你的设备不提供 HRV。';

  @override
  String get rdLast30 => '最近 30 天';

  @override
  String rdAverage(int score) {
    return '平均 $score';
  }

  @override
  String get rdLegendHigh => '高 67+';

  @override
  String get rdLegendModerate => '中等 34–66';

  @override
  String get rdLegendLow => '低于 34';

  @override
  String get rdNoScore => '这天没有准备度。它需要几周夜晚的心脏数据，或早晨打卡。';

  @override
  String get rdInfo =>
      '准备度用 1 到 100 表示你今天早上与自己的正常水平相比恢复得如何：心率变异性、夜间心率、昨晚的睡眠评分和打卡，各有权重。呼吸、体温和血氧超出正常范围会扣分；这绝不是医疗建议。';

  @override
  String rdTodaysRange(int low, int high) {
    return '今天的范围 $low–$high';
  }

  @override
  String rdTodaysRangeUpTo(int high) {
    return '今天的范围不超过 $high';
  }

  @override
  String rdPlanInRange(int strain) {
    return '安排：约 $strain · 在范围内';
  }

  @override
  String rdPlanAbove(int strain) {
    return '安排：约 $strain · 高于今天的范围';
  }

  @override
  String rdPlanUnder(int strain) {
    return '安排：约 $strain · 低于范围';
  }

  @override
  String rdPlanPlain(int strain) {
    return '今天的安排：约 $strain';
  }

  @override
  String get rdLinePushingNotRecovering => '训练量很大的一周，而且你恢复得不好。';

  @override
  String get rdLineOverreachingNotRecovering => '远高于平常的一周，而且你恢复得不好。';

  @override
  String get rdOnToday => '准备度';

  @override
  String get rdOnTodayHint => '或在你回答前显示打卡卡片';

  @override
  String get rdAdjusts => '准备度会调整训练';

  @override
  String get rdAdjustsHint => '状态不佳时建议保持重量或减轻训练';

  @override
  String get enEnergy => '精力';

  @override
  String get enNeeds => '需要准备度和起床时间';

  @override
  String get enCheckInAndStress => '打卡和压力';

  @override
  String get enCheckInAndStressHint => '今天早上的回答和压力曲线';

  @override
  String get enEstimate => '估算';

  @override
  String get enNow => '现在';

  @override
  String get enByTonight => '今晚前';

  @override
  String enCaption(int readiness, String bedtime) {
    return '从准备度 $readiness 开始。今晚前：计入已完成和仍安排的训练，到你平常的就寝时间 $bedtime。';
  }

  @override
  String enCaptionDone(int readiness, String bedtime) {
    return '从准备度 $readiness 开始。今晚前：计入今天目前的活动，到你平常的就寝时间 $bedtime。';
  }

  @override
  String enCaptionNoBedtime(int readiness) {
    return '从准备度 $readiness 开始。有 3 晚数据得出平常就寝时间后，会显示“今晚前”。';
  }

  @override
  String get enInfoIntro => '估算你现在还剩多少精力。一天从准备度开始，随以下四项下降：';

  @override
  String get enInfoReadiness => '今天早上的准备度';

  @override
  String get enInfoReadinessSub => '起点';

  @override
  String get enInfoTraining => '目前的训练';

  @override
  String enInfoTrainingSub(int strain) {
    return '负荷度 $strain × 0.45';
  }

  @override
  String get enInfoStress => '压力';

  @override
  String enInfoStressSub(int answer) {
    return '回答 $answer：3 及以上才扣分';
  }

  @override
  String get enInfoStressNone => '今天没有打卡：不扣分';

  @override
  String get enInfoAwake => '清醒小时数';

  @override
  String enInfoAwakeSub(String hours) {
    return '$hours 小时：前 8 小时之后每小时 2.5';
  }

  @override
  String enInfoNow(String time) {
    return '现在，$time';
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
    return '“今晚前”是按你平常的就寝时间 $bedtime 计算的同一算式，计入已完成和仍安排的训练：负荷度 $strain，所以是 $value。';
  }

  @override
  String enInfoTonightDone(String bedtime, int strain, int value) {
    return '“今晚前”是按你平常的就寝时间 $bedtime 计算的同一算式，计入今天目前的活动：负荷度 $strain，所以是 $value。';
  }

  @override
  String get enInfoTonightNone => '“今晚前”是按你平常的就寝时间计算的同一算式。需要至少 3 晚的就寝时间。';

  @override
  String get enInfoFoot => '这是估算，不是测量。';

  @override
  String get enGotIt => '知道了';

  @override
  String get enInfoLabel => '关于精力';

  @override
  String get stTitle => '压力，14 天';

  @override
  String stAverage(String value) {
    return '平均 $value · 1 平静，5 压力很大';
  }

  @override
  String get stToday => '今天';

  @override
  String stChartLabel(int count, String average) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '14 天的压力：$count 次回答，平均 $average',
    );
    return '$_temp0';
  }

  @override
  String get enNeedsCheckIn => '需要打卡';

  @override
  String get bmRestingHr => '静息心率';

  @override
  String get bmHrvTitle => '心率变异性';

  @override
  String get bmBreathingTitle => '呼吸频率';

  @override
  String get bmTyped => '手动输入';

  @override
  String get bmLogged => '已记录';

  @override
  String get bmFromCheckIn => '在早晨打卡中输入';

  @override
  String bmSubHrv(String kind) {
    return '睡眠期间的 $kind';
  }

  @override
  String get bmSubResting => '来自健康应用的静息心率';

  @override
  String get bmSubNight => '睡眠期间';

  @override
  String get bmSubTemperatureDeviation => '睡眠期间，相对于设备自身的基线';

  @override
  String get bmSubAsleep => '每晚的主要睡眠';

  @override
  String get bmSubHealthStore => '来自健康应用';

  @override
  String get bmAboutTitle => '关于这个数值';

  @override
  String get bmAboutHrv =>
      'HRV 每晚都会随睡眠、训练、旅行和压力变化；趋势比单晚更能说明问题。Apple 健康记录 SDNN，Android 记录 RMSSD，所以只和自己比较。';

  @override
  String get bmAboutNightHr =>
      '你睡眠时的平均心率；如果当晚没有，则为静息心率。高强度的一天、晚餐太晚或睡得太少后，往往会比正常值高几次。';

  @override
  String get bmAboutBreathing => '睡眠时每分钟的呼吸次数，大多数人都很稳定。某晚明显高于你的正常值，比数字本身更值得注意。';

  @override
  String get bmAboutSpo2 => '手表测得的睡眠期间血液含氧量。它每晚变化很小，请与你自己的正常值比较。';

  @override
  String get bmAboutTemperature => '手表测得的睡眠期间体温。与你正常值的小幅变化，比数字本身更能说明问题。';

  @override
  String get bmAboutAsleep => '每晚主要睡眠的时长，来自手表或你的记录。只有低于当晚所需睡眠的 90 % 时才会标记。';

  @override
  String get bmAboutVo2max => '手表根据步行、跑步和心率估算的有氧能力。它变化缓慢，需要数周有氧训练。';

  @override
  String get bmAboutSteps => '健康应用统计的每日步数。每天差别很大，所以平均值比单日更能说明问题。';

  @override
  String get bmAboutActiveEnergy =>
      '健康应用统计的活动消耗能量，不含静息消耗。每天差别很大，所以平均值比单日更能说明问题。';

  @override
  String bmSevenDay(String value) {
    return '7 天 $value';
  }

  @override
  String bmNeeded(String value) {
    return '需要 $value';
  }

  @override
  String bmNormal(String range) {
    return '正常 $range';
  }

  @override
  String bmNoNormalYet(int nights) {
    String _temp0 = intl.Intl.pluralLogic(
      nights,
      locale: localeName,
      other: '还没有正常范围 · $nights/7 天',
    );
    return '$_temp0';
  }

  @override
  String bmSpanDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 天',
    );
    return '$_temp0';
  }

  @override
  String bmSpanMonths(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 个月',
    );
    return '$_temp0';
  }

  @override
  String get bmNoValues => '这个范围内没有数值。';

  @override
  String get bmLatest => '最新';

  @override
  String get bmAverage => '平均';

  @override
  String get bmLowest => '最低';

  @override
  String get bmHighest => '最高';

  @override
  String get bmDays => '天';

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
      other: '$count 天有数值，平均 $average，最低 $lowest，最高 $highest',
    );
    return '$_temp0';
  }

  @override
  String get bmLegendWeek => '每根柱代表一周：该周各天的平均值，从最近一周往回算';

  @override
  String get bmLegendNormal => '你每天的正常范围：此前 60 天的平均值 ± 1 个标准差';

  @override
  String get bmLegendNeeded => '达到当晚所需睡眠的 90 % 以上';

  @override
  String get bmLegendWorse => '超出正常范围，且偏向不利的一侧';

  @override
  String bmSevenDayAverage(String value) {
    return '7 天平均 $value';
  }

  @override
  String get bmInRange => '在你的正常范围内';

  @override
  String get bmBelowNormal => '低于你的正常范围';

  @override
  String get bmAboveNormal => '高于你的正常范围';

  @override
  String get bmEnoughSleep => '睡眠充足';

  @override
  String get bmShortOfSleep => '睡眠不足';

  @override
  String get baTitle => '生理年龄';

  @override
  String get baEstimate => '估算';

  @override
  String get baSubtitle => '根据你的睡眠、心脏和训练习惯估算';

  @override
  String get baYears => '岁';

  @override
  String get baYr => '岁';

  @override
  String baYourAge(int age) {
    return '你的年龄 $age';
  }

  @override
  String baUnderAge(String gap, int age) {
    return '比你的年龄（$age）小 $gap 岁';
  }

  @override
  String baOverAge(String gap, int age) {
    return '比你的年龄（$age）大 $gap 岁';
  }

  @override
  String baSameAsAge(int age) {
    return '与你的年龄（$age）相同';
  }

  @override
  String get baCardFoot => '根据你最近 30 天的睡眠、心脏和训练习惯。';

  @override
  String baTooLittle(int nights, int needed) {
    String _temp0 = intl.Intl.pluralLogic(
      nights,
      locale: localeName,
      other: '数据还不足以估算：已有 $nights/$needed 天睡眠数据。',
      zero: '数据还不足以估算：需要 $needed 天睡眠数据。',
    );
    return '$_temp0';
  }

  @override
  String get baNeedsBirthYear => '需要你的出生年份。请在设置心率区间的地方填写。';

  @override
  String get baNeedsBirthYearBody => '需要你的出生年份。请在“我的”的“身体”中填写。';

  @override
  String get baNeedsBirthYearShort => '需要你的出生年份';

  @override
  String get baAddBirthYear => '填写出生年份';

  @override
  String baHabitsRead(String gap) {
    return '你的习惯换算为 $gap。';
  }

  @override
  String baBuiltFrom(String nights, String heart, String checkIns) {
    return '根据最近 30 天：$nights、$heart、$checkIns；训练取最近 14 天。';
  }

  @override
  String baNights(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 晚',
    );
    return '$_temp0';
  }

  @override
  String baHeartDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 天心脏数据',
    );
    return '$_temp0';
  }

  @override
  String baCheckIns(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 次打卡',
    );
    return '$_temp0';
  }

  @override
  String get baWhatMoves => '影响因素';

  @override
  String get baWillUse => '将使用的数据';

  @override
  String get baLeftOut => '未计入';

  @override
  String get baActivity => '活动';

  @override
  String get baStrength => '力量';

  @override
  String get baStress => '压力';

  @override
  String baSleepInput(String hours) {
    return '每晚 $hours 小时';
  }

  @override
  String baSleepInRange(String hours) {
    return '每晚 $hours 小时，在 7 到 9 小时之间';
  }

  @override
  String baHeartInput(String bpm) {
    return '$bpm 次/分，30 天平均';
  }

  @override
  String baHrvInput(String ms, String expected, int age) {
    return '$ms 毫秒，$age 岁预期为 $expected';
  }

  @override
  String baActivityInput(String minutes) {
    return '每周训练 $minutes 分钟';
  }

  @override
  String baStrengthInput(String days) {
    return '每周力量训练 $days 天';
  }

  @override
  String get baStrengthOne => '每周力量训练 1 天';

  @override
  String get baStrengthNone => '最近 14 天没有力量训练';

  @override
  String baStressInput(String value) {
    return '打卡平均 $value';
  }

  @override
  String get baNeedsSleep => '需要来自手表或打卡的 7 晚数据';

  @override
  String get baNeedsHeart => '需要手表，或在打卡中输入静息心率';

  @override
  String get baNeedsHrv => '需要手表，或在打卡中输入 HRV';

  @override
  String get baNeedsStress => '需要打卡';

  @override
  String get baNotEnough => '数据还不足以估算';

  @override
  String baNotEnoughBody(int needed, int have) {
    String _temp0 = intl.Intl.pluralLogic(
      have,
      locale: localeName,
      other: '至少需要 $needed 天睡眠数据。目前有 $have 天。',
      zero: '至少需要 $needed 天睡眠数据。你还没有：请连接健康应用，或在早晨打卡中记录睡眠。',
    );
    return '$_temp0';
  }

  @override
  String get baCheckInEachMorning => '每天早上打卡';

  @override
  String get baNotMedical => '这不是医疗数值。它反映习惯的变化，不代表你的健康状况。';

  @override
  String get baInfo =>
      '你的实际年龄，加上或减去各项习惯对应的几岁：睡眠、静息心率、与年龄相比的 HRV、训练分钟数、力量训练天数和打卡压力，上下最多 12 岁。这是根据最近几周的习惯估算的，不是测量值。';

  @override
  String get accountWhatSyncs => '同步哪些内容';

  @override
  String get accountWhatSyncsBody =>
      '登录期间：训练（含有氧心率）、模板、计划、安排、动作、健身房、备注、设置、出生年份、体重和围度。';

  @override
  String accountWhatSyncsHealth(String covers) {
    return '只有你开启后才同步：健康数据。$covers。';
  }

  @override
  String get accountHealthSync => '同步健康数据';

  @override
  String get accountHealthSyncCovers =>
      '睡眠、心率、HRV、呼吸、血氧、体温、步数、活动能量、最大摄氧量、评分和打卡';

  @override
  String get accountHealthAskTitle => '也同步健康数据吗？';

  @override
  String accountHealthAskBody(String store) {
    return '这样你的其他设备和网页也能显示。包括来自 $store 的睡眠、心率、HRV、呼吸、血氧、体温、步数、活动能量和最大摄氧量，以及你的评分和早晨打卡，保存在你的账户中。你随时可以在“我的”中更改。';
  }

  @override
  String get accountHealthAskNo => '只留在这部手机';

  @override
  String get accountHealthOffTitle => '健康数据不再同步';

  @override
  String get accountHealthOffBody =>
      '账户中已有的数据会保留。要删除，请前往“我的”→“身心”，点按“删除身心数据”。这也会删除这部手机上的数据。';

  @override
  String get accountHealthOffOpen => '前往身心';

  @override
  String get fcRow => '应用侧重';

  @override
  String get fcWorkouts => '训练';

  @override
  String get fcWorkoutsAndWellness => '训练 + 身心';

  @override
  String get fcWellness => '身心';

  @override
  String get fcSheetBody => '只改变应用显示的内容，你的数据保持不变。';

  @override
  String get fcCurrent => '当前';

  @override
  String get fcWorkoutsHint => '安排和记录训练：计划、模板、进步。';

  @override
  String get fcWorkoutsPrograms => '按周安排、带 RIR 目标的计划';

  @override
  String get fcWorkoutsSmart => '适合你健身房的智能训练';

  @override
  String get fcWorkoutsProgress => '进步和纪录';

  @override
  String get fcAlsoWellness => '同时跟踪睡眠和恢复';

  @override
  String get fcAlsoWellnessHint => '来自手表或早晨打卡的准备度、睡眠和精力。会添加“身心”标签页。';

  @override
  String get fcKeepWellness => '保留“身心”标签页';

  @override
  String get fcKeepWellnessHint => '准备度、睡眠和趋势保持现状。';

  @override
  String get fcWellnessHint => '每天查看睡眠、准备度和精力，不记录训练。';

  @override
  String get fcWellnessSleep => '睡眠和就寝时间';

  @override
  String get fcWellnessReadiness => '根据 HRV 和心率得出的准备度';

  @override
  String get fcWellnessCheckIn => '点三下的早晨打卡';

  @override
  String get fcSwitch => '切换';

  @override
  String get fcConfirmTitle => '切换到身心？';

  @override
  String get fcConfirmBody =>
      '“训练”和“进步”标签页会隐藏。你的训练、模板、计划和历史都会保存并继续同步。随时可以切换回来，一切都在原处。';

  @override
  String get fcConfirmNothingDeleted => '不会删除任何内容。';

  @override
  String get fcBusyTitle => '有一次训练正在进行';

  @override
  String get fcBusyBody => '请先结束或放弃进行中的训练：它所在的标签页将被隐藏。';

  @override
  String get fcBusyOpen => '打开训练';

  @override
  String get fcBusyClose => '关闭';

  @override
  String get fcWellnessIsFocus => '本应用以身心为主';

  @override
  String get fcWellnessIsFocusHint => '应用侧重为身心时始终开启';

  @override
  String get fcChange => '更改';

  @override
  String get fcBodyGroup => '身体';

  @override
  String get fcBodyWeight => '体重和围度';

  @override
  String get fcBodyWeightNone => '还没有称重记录';

  @override
  String get obWelcomeName => 'Sore Today';

  @override
  String get obWelcomeLine => '根据自己的数据训练、休息和恢复。';

  @override
  String get obGetStarted => '开始使用';

  @override
  String get obFocusTitle => '你想用 Sore Today 做什么？';

  @override
  String get obFocusNote => '随时可以在“我的”中更改。';

  @override
  String get obConnectWellnessBody => 'Sore Today 会读取你的睡眠、心率、HRV 和活动。不会写回任何内容。';

  @override
  String get obReadSleep => '睡眠';

  @override
  String get obReadSleepHint => '睡眠阶段、就寝和起床时间';

  @override
  String get obReadHeart => '心率和 HRV';

  @override
  String get obReadHeartHint => '与自己正常水平相比的准备度';

  @override
  String get obReadActivity => '步数和训练';

  @override
  String get obReadActivityHint => '“今天”上的活动、负荷度';

  @override
  String get obReadBody => '呼吸、血氧、体温';

  @override
  String get obReadBodyHint => '手表有记录时提供早期警示';

  @override
  String get obConnectNote => '会一次性读取最近 90 天，让你的数据从一开始就有历史。';

  @override
  String get obCheckInWellnessBody =>
      '三个小问题。没有手表时请同时填写就寝时间：Sore Today 通过打卡了解你的夜晚。';

  @override
  String get obSleepGoalTitle => '你的睡眠目标';

  @override
  String get obSleepGoalBody => '决定你需要多少睡眠，以及每晚的就寝时间。';

  @override
  String get obSleepGoalSteps => '6 到 10 小时，以 15 分钟为单位';

  @override
  String get obSleepGoalNote => '高强度的日子需要多睡一点，所以有些夜晚会超过目标。';

  @override
  String get obSleepGoalLess => '减少睡眠';

  @override
  String get obSleepGoalMore => '增加睡眠';

  @override
  String get obReadyTitle => '准备就绪';

  @override
  String get obReadyBody => '以下内容会陆续出现。';

  @override
  String get obReadyReading => '正在读取 90 天的睡眠和心脏数据';

  @override
  String get obReadyReadingHint => '你可以先继续';

  @override
  String get obReadyRead => '已读取 90 天的睡眠和心脏数据';

  @override
  String get obReadyReadHint => '你的历史已导入';

  @override
  String get obReadyHealth => '睡眠和心脏数据';

  @override
  String get obReadyCheckIn => '明天早上第一次打卡';

  @override
  String get obReadyCheckInHint => '或现在就打卡，记录昨晚';

  @override
  String get obReadyNormal => '了解你的正常水平约需一周';

  @override
  String get obReadyNormalHint => '从第 7 晚起，准备度会将你与自己比较';

  @override
  String get obOpenToday => '打开“今天”';

  @override
  String get wlSyncHintWellness => '读取睡眠、心脏和活动数据；写入前会先询问';

  @override
  String get wtFirstTitle => '你的第一个早晨是明天';

  @override
  String get wtFirstBodyWatch => '今晚戴上手表。以下内容会陆续出现。';

  @override
  String get wtCheckInNow => '现在打卡';

  @override
  String get wtNoNightTitle => '还没有昨晚的数据';

  @override
  String wtNoNightBodyWatch(String store) {
    return '手表与 $store 同步后就会显示。';
  }

  @override
  String get wtNoNightBodyCheckIn => '打卡记录昨晚，获取今天的评分。';

  @override
  String get wtSetupEyebrow => '开始使用';

  @override
  String get wtSetupTitle => '选择 Sore Today 了解你一天的方式';

  @override
  String get wtSetupBody => '选一个就够了，两个都用最全面。';

  @override
  String wtSetupConnect(String store) {
    return '连接 $store';
  }

  @override
  String get wtSetupConnectHint => '来自手表或手机的睡眠、心率、HRV 和步数';

  @override
  String get wtSetupCheckIn => '开启早晨打卡';

  @override
  String get wtSetupCheckInHint => '每天点三下，没有手表时还要填就寝时间';

  @override
  String get wtFeelTitle => '今天早上感觉如何？';

  @override
  String get wtFeelBody => '点三下，评分随即更新。';

  @override
  String get wtFactSleep => '睡眠';

  @override
  String wtFactSleepValue(int score, String time) {
    return '$score · $time';
  }

  @override
  String get wtFactHrv => 'HRV';

  @override
  String wtFactHrvValue(int value) {
    return '$value 毫秒';
  }

  @override
  String get wtFactNightHr => '夜间心率';

  @override
  String wtFactNightHrValue(int value) {
    return '$value 次/分';
  }

  @override
  String get wtFactRested => '休息程度';

  @override
  String get wtFactStress => '压力';

  @override
  String get wtLineBodySignals => '你的身体发出了疲劳信号。今天轻松些，早点睡。';

  @override
  String get wtLineLow => '准备度偏低。轻松一天、早点睡最有帮助。';

  @override
  String get wtLineOverreaching => '刚过完训练量很大的一周。今天以恢复为主。';

  @override
  String wtLineSleepDebt(String time) {
    return '你睡眠不足。争取在 $time 前上床。';
  }

  @override
  String get wtLineSleepDebtNoTime => '你睡眠不足。早点睡最有帮助。';

  @override
  String get wtLineBouncedBack => '回到高位。适合加把劲。';

  @override
  String get wtTonight => '今晚';

  @override
  String wtInBedBy(String time) {
    return '$time 前上床';
  }

  @override
  String wtNeedTonight(String time) {
    return '睡 $time';
  }

  @override
  String wtTonightFor(String time) {
    return '睡足 $time';
  }

  @override
  String wtTonightDebt(String time) {
    return '欠 $time';
  }

  @override
  String get wtTonightNoDebt => '没有睡眠债';

  @override
  String get wtActivity => '今天的活动';

  @override
  String get wtSteps => '步数';

  @override
  String get wtActiveEnergy => '活动能量';

  @override
  String get wtKcal => '千卡';

  @override
  String wtStrainSoFar(int value) {
    return '负荷度 $value';
  }

  @override
  String get wtLogActivity => '记录活动';

  @override
  String get wtBody => '身体';

  @override
  String get wtSoreness => '酸痛';

  @override
  String get wtYourCheckIn => '你的打卡';

  @override
  String get wtBodyWeight => '体重';

  @override
  String get wtNoWeight => '还没有称重';

  @override
  String get wtWeek => '本周';

  @override
  String get wtWeekKey => '圆点：准备度 · 数字：睡眠小时数';

  @override
  String get wtConnectTitle => '测量的睡眠和心脏数据';

  @override
  String wtConnectBody(String store) {
    return '连接 $store，从手表或手机获取睡眠阶段、HRV 和步数。';
  }

  @override
  String get wtConnect => '连接';

  @override
  String get wtNotNow => '暂不';

  @override
  String get wtOpenTitle => '还有一次训练没结束';

  @override
  String wtOpenBody(String name) {
    return '“$name”正在进行。结束后会保存到历史；在身心模式下训练是隐藏的。';
  }

  @override
  String get wtTrackLive => '切换到训练模式实时跟踪';

  @override
  String get wtTonightSetting => '今晚';

  @override
  String get wtTonightSettingHint => '今晚的就寝时间和睡眠债';

  @override
  String get wtActivitySetting => '今天的活动';

  @override
  String get wtActivitySettingHint => '步数、活动能量和今天的训练';

  @override
  String get wtrOverline => '趋势和历史';

  @override
  String wtrAverageDays(int days) {
    return '$days 天平均';
  }

  @override
  String wtrAverageMonths(int months) {
    return '$months 个月平均';
  }

  @override
  String wtrNormal(int low, int high) {
    return '正常 $low–$high';
  }

  @override
  String get wtrNoneInRange => '这个范围内没有数据';

  @override
  String get wtrOneDay => '有第二天的数据后才会出现曲线';

  @override
  String get wtrSleepScore => '睡眠评分';

  @override
  String wtrActiveDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 个活动日',
      zero: '没有训练',
    );
    return '$_temp0';
  }

  @override
  String get wtrSleepTiming => '作息时间';

  @override
  String get wtrSleepTimingDetail => '从就寝到起床';

  @override
  String wtrAsleepAgainst(String asleep, String needed) {
    return '睡眠 $asleep · 需要 $needed';
  }

  @override
  String get wtrNoNights => '这个范围内没有睡眠数据';

  @override
  String wtrBedtimeSpread(int minutes) {
    return '就寝 ±$minutes 分钟';
  }

  @override
  String wtrWakeSpread(int minutes) {
    return '起床 ±$minutes 分钟';
  }

  @override
  String wtrBankShort(String time) {
    return '账户欠 $time';
  }

  @override
  String wtrBankAhead(String time) {
    return '账户多 $time';
  }

  @override
  String get wtrBankEven => '账户持平';

  @override
  String get wtrCheckIn => '打卡';

  @override
  String get wtrCheckInDetail => '1 = 低 · 5 = 高';

  @override
  String get wtrBodyNote => '体重、围度、照片';

  @override
  String get wtrLatest => '最新';

  @override
  String get wtrDays => '天数';

  @override
  String wtrDayScores(String readiness, String sleep) {
    return '准备 $readiness · 睡眠 $sleep';
  }

  @override
  String wtrDayScoresSpoken(String readiness, String sleep) {
    return '准备度 $readiness，睡眠 $sleep';
  }

  @override
  String get wtrCheckedIn => '已打卡';

  @override
  String get wtrNoCheckIn => '没有打卡';

  @override
  String wtrShowAll(int count) {
    return '显示全部 $count 项';
  }

  @override
  String get wtrDaySubtitle => '历史中的一天';

  @override
  String get wtrActivity => '活动';

  @override
  String wtrSteps(String steps) {
    return '$steps 步';
  }

  @override
  String wtrKcal(String kcal) {
    return '$kcal 千卡';
  }

  @override
  String coachManagesPlan(String coach) {
    return '$coach 管理你的计划';
  }

  @override
  String get coachManagesPlanBody => '你的教练会更改你的计划、模板和安排的训练。你照常记录训练、推进计划。';

  @override
  String get coachPlanReadOnly => '只有你的教练可以更改';

  @override
  String coachChangeNotKept(String coach) {
    return '更改未保存：$coach 管理你的计划';
  }

  @override
  String get coachChangeNotKeptNoName => '更改未保存：你的教练管理你的计划';

  @override
  String get obServerTitle => '数据存放位置';

  @override
  String get obServerHint => '之后可在“设置 → 账户”中更改。';

  @override
  String get serverDeviceOnly => '仅此设备';

  @override
  String get serverDeviceOnlyHint => '没有账户。训练只留在这部手机上；备份文件可以保障安全。';

  @override
  String get serverDefault => 'Sore Today 服务器';

  @override
  String get serverDefaultHint => '跨设备同步、网页端、MCP 和 API。接下来需要登录。';

  @override
  String get serverOther => '其他服务器';

  @override
  String get serverOtherHint => '由他人运营的 Sore Today 服务器。需要输入地址。';

  @override
  String serverOtherCurrent(String name, String host) {
    return '$name · $host';
  }

  @override
  String get serverAddressTitle => '服务器地址';

  @override
  String get serverAddressBody => '服务器 API 的地址，由运营者提供。';

  @override
  String get serverAddressHint => 'soretoday.example.com';

  @override
  String get serverAddressCheck => '检查服务器';

  @override
  String serverConfirmTitle(String name) {
    return '连接到 $name？';
  }

  @override
  String serverConfirmBody(String host) {
    return '$host 将保存你的账户和同步的训练。接下来在那里登录。';
  }

  @override
  String get serverConfirm => '连接';

  @override
  String get serverBack => '返回';

  @override
  String get serverProblemEmpty => '请输入服务器地址。';

  @override
  String get serverProblemInvalid => '这不是服务器地址。';

  @override
  String get serverProblemInsecure => '这台服务器没有使用 https。只能添加安全的服务器。';

  @override
  String get serverProblemUnreachable => '这个地址没有 Sore Today 服务器响应。';

  @override
  String get serverProblemTooNew => '这台服务器需要更新版本的应用。请更新 Sore Today 后重试。';

  @override
  String get serverProblemTooOld => '这台服务器运行的 Sore Today 版本已不受本应用支持。';

  @override
  String get serverProblemNoSignIn => '这台服务器不允许应用登录。';

  @override
  String serverSwitchTitle(String name) {
    return '离开 $name？';
  }

  @override
  String serverSwitchBody(String name) {
    return '你会从 $name 退出登录。训练会留在这部手机上，在新的地方登录后会上传过去。';
  }

  @override
  String serverSwitchToDeviceBody(String name) {
    return '你会从 $name 退出登录。训练会留在这部手机上，不再同步。$name 上已有的内容会留在那里。';
  }

  @override
  String get serverSwitch => '切换';

  @override
  String serverSignInTitle(String name) {
    return '登录 $name';
  }

  @override
  String get serverSignInBody => '登录后，这部手机上的训练会上传。';

  @override
  String get serverSignInLater => '暂不';

  @override
  String get accountServerTitle => '数据存放位置';

  @override
  String get serverPageIntro => '一次只能用一个位置。切换会从旧服务器退出登录；训练会留在这部手机上。';

  @override
  String get accountSyncNotAllowed => '这个账户不能同步到这台服务器。训练会留在这部手机上。';

  @override
  String accountNotAllowedOpen(String name) {
    return '打开 $name 的账户页面';
  }

  @override
  String get shareLinkProgram => '计划链接';

  @override
  String get shareLinkRoutines => '模板链接';

  @override
  String get shareMyLinks => '我的链接';

  @override
  String get sharePasteLink => '打开链接';

  @override
  String linkSheetTitle(String name) {
    return '“$name”的链接';
  }

  @override
  String get linkMaking => '正在创建链接…';

  @override
  String get linkCopy => '复制';

  @override
  String get linkCopied => '链接已复制';

  @override
  String get linkShare => '分享链接';

  @override
  String get linkListed => '在公共库中列出';

  @override
  String get linkListedOn => '任何人都能在库中找到它。';

  @override
  String get linkListedOff => '只有拿到链接的人才能打开。';

  @override
  String linkSnapshot(String date) {
    return '显示 $date 时的计划';
  }

  @override
  String get linkRefresh => '刷新';

  @override
  String get linkRefreshed => '链接现在显示计划的最新内容';

  @override
  String get linkRevoke => '撤销链接';

  @override
  String linkRevokeTitle(String name) {
    return '撤销“$name”的链接？';
  }

  @override
  String get linkRevokeBody => '所有拿到链接的人都将无法再打开页面。已添加的计划不受影响。';

  @override
  String get linkRevoked => '链接已撤销';

  @override
  String get linkNeedsAccount => '链接存放在服务器上。请登录账户后创建，或以文件形式分享计划。';

  @override
  String get linkNotAllowed => '这个账户不能在这台服务器上发布。你仍可以文件形式分享计划。';

  @override
  String get linkShareFile => '以文件分享';

  @override
  String get linkFailed => '无法创建链接。请检查网络后重试。';

  @override
  String get linkNotOnServer => '这个计划还没有上传到服务器。请等待同步后重试。';

  @override
  String get linkQrLabel => '链接的二维码';

  @override
  String get myLinksIntro => '你的计划的公开链接。任何拿到链接的人都可以打开页面并添加计划。';

  @override
  String get myLinksEmpty => '还没有链接';

  @override
  String get myLinksListed => '已在库中';

  @override
  String get myLinksLinkOnly => '仅限链接';

  @override
  String get myLinksFailed => '无法加载你的链接。';

  @override
  String get pasteLinkTitle => '打开分享的计划';

  @override
  String get pasteLinkBody => '粘贴别人发给你的链接。任何 Sore Today 服务器上的计划都可以。';

  @override
  String get pasteLinkHint => 'https://…/p/…';

  @override
  String get pasteLinkPaste => '粘贴';

  @override
  String get pasteLinkOpen => '打开';

  @override
  String get pasteLinkInvalid => '这不是分享计划的链接。';

  @override
  String get sharedPlanTitle => '分享的计划';

  @override
  String sharedPlanBy(String author) {
    return '作者：$author';
  }

  @override
  String sharedPlanWeeks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 周',
    );
    return '$_temp0';
  }

  @override
  String get sharedPlanAdd => '添加到我的计划';

  @override
  String get sharedPlanAddBody => '会在你的计划旁添加一份副本。以前通过这个链接添加过的模板或计划会更新。';

  @override
  String get sharedPlanManaged => '你的教练管理你的计划，由教练来添加计划。把这个链接发给教练吧。';

  @override
  String get sharedPlanGone => '这个链接已失效。可能是所有者撤下了它，或地址输入有误。';

  @override
  String get sharedPlanUnreachable => '无法加载计划。请检查网络后重试。';

  @override
  String get sharedPlanUnsupported => '这个计划需要更新版本的应用。';

  @override
  String get sharedPlanRetry => '重试';

  @override
  String get sharedPlanReport => '举报这个计划';

  @override
  String sharedPlanReportByHand(String address) {
    return '这里没有邮件应用。请写信到 $address';
  }

  @override
  String get myLinksProgram => '计划';

  @override
  String get myLinksRoutines => '模板';

  @override
  String get linkWhoSees => '谁可以打开';

  @override
  String dayNoteFrom(String coach) {
    return '来自 $coach 的备注';
  }

  @override
  String get dayNoteFromCoach => '来自教练的备注';

  @override
  String get dayNoteMarkRead => '标为已读';

  @override
  String get dayNoteRead => '已读';

  @override
  String get coachModeTitle => '我是教练';

  @override
  String get coachModeHint => '在这里显示你的学员，以及他们的计划、通知和邀请链接';

  @override
  String coachModeOnWithClients(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '指导 $count 名学员期间保持开启',
    );
    return '$_temp0';
  }

  @override
  String get coachPageTitle => '你的教练';

  @override
  String get coachPageRow => '教练';

  @override
  String coachSince(String date) {
    return '自 $date 起指导你';
  }

  @override
  String get coachTodayNote => '今天';

  @override
  String get coachNoNoteToday => '今天没有备注。';

  @override
  String get coachEnd => '结束指导';

  @override
  String coachEndTitle(String coach) {
    return '结束 $coach 的指导？';
  }

  @override
  String get coachEndBody => '教练将无法再访问你的训练，并会收到通知。你的计划和训练保持不变。';

  @override
  String get coachEnded => '指导已结束';

  @override
  String get coachEndFailed => '无法结束指导。请检查网络后重试。';

  @override
  String get inviteTitle => '指导邀请';

  @override
  String inviteFrom(String coach) {
    return '$coach 想指导你训练';
  }

  @override
  String get inviteBody => '教练会安排你的训练，并能看到你的训练和体重。睡眠、准备度、打卡和身体围度只有你能看到。';

  @override
  String get inviteAccept => '接受';

  @override
  String inviteAccepted(String coach) {
    return '$coach 现在是你的教练';
  }

  @override
  String get inviteInvalid => '这个邀请已失效。请向教练索取新链接。';

  @override
  String get inviteNeedsAccount => '请在设置中登录账户以接受邀请。';

  @override
  String get inviteOwn => '这是你自己的邀请链接。';

  @override
  String programStartsOn(String date) {
    return '$date 开始';
  }

  @override
  String get programNotStarted => '计划还没开始';

  @override
  String get startProgramNow => '立即开始';

  @override
  String get startProgramNowHint => '改为今天开始';

  @override
  String linkChooseButton(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '为 $count 个模板创建链接',
      zero: '选择模板',
    );
    return '$_temp0';
  }

  @override
  String myLinksCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 个链接',
      zero: '链接',
    );
    return '$_temp0';
  }

  @override
  String get settingsAboutSource => '源代码';

  @override
  String settingsAboutSourceHint(String address) {
    return 'AGPL-3.0 · $address';
  }

  @override
  String liveRecordNotice(String exercise, String weight) {
    return '新纪录 · $exercise · $weight';
  }

  @override
  String get liveRecordExercise => '这个动作';

  @override
  String get liveRecordMedal => '个人纪录';

  @override
  String get exRepRecords => '次数纪录';

  @override
  String get exRepRecordsHint => '每个次数对应的最大重量。一组会计入其次数以及所有更少的次数。';

  @override
  String exRepRecordFrom(int reps) {
    return '来自 $reps 次';
  }

  @override
  String get histDoAgain => '再做一次';

  @override
  String get workoutNoteAdd => '为这次训练添加备注';

  @override
  String get workoutNoteTitle => '训练备注';

  @override
  String get workoutNoteHint => '感觉如何，下次要改什么';

  @override
  String get workoutNoteSave => '保存备注';

  @override
  String get rtRoutineNote => '模板备注';

  @override
  String get rtRoutineNoteHint => '显示在这个模板每次训练的顶部';

  @override
  String get coachClientsRow => '学员';

  @override
  String coachClientsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 名学员',
      zero: '还没有学员',
    );
    return '$_temp0';
  }

  @override
  String get coachClientsTitle => '学员';

  @override
  String get coachClientsEmpty => '还没有学员。请在网页端的指导页面发送邀请链接。';

  @override
  String get coachOffline => '需要网络连接。显示的是上次加载的内容。';

  @override
  String get coachOfflineEmpty => '需要网络连接。学员信息从你的账户服务器加载。';

  @override
  String get coachActivity => '活动';

  @override
  String get coachActivityEmpty => '最近 14 天没有动态。';

  @override
  String coachFeedFinished(String client, String title) {
    return '$client 完成了“$title”';
  }

  @override
  String coachFeedMissed(String client, String title) {
    return '$client 错过了“$title”';
  }

  @override
  String get coachFeedMissedSession => '安排的训练';

  @override
  String coachRecords(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 项纪录',
    );
    return '$_temp0';
  }

  @override
  String coachLastWorkout(String title, String when) {
    return '上次：$title，$when';
  }

  @override
  String get coachNoWorkoutYet => '还没有训练';

  @override
  String coachWeekDone(int done, int planned) {
    return '本周完成 $done/$planned';
  }

  @override
  String coachWeekDoneUnplanned(int done) {
    String _temp0 = intl.Intl.pluralLogic(
      done,
      locale: localeName,
      other: '本周 $done 次训练',
      zero: '本周还没有完成',
    );
    return '$_temp0';
  }

  @override
  String coachProgramWeek(String name, int week, int weeks) {
    return '$name · 第 $week 周，共 $weeks 周';
  }

  @override
  String coachProgramWeekOpen(String name, int week) {
    return '$name · 第 $week 周';
  }

  @override
  String get coachProgramPaused => '已暂停';

  @override
  String get coachProgramEndsSoon => '即将结束';

  @override
  String get coachNoProgram => '没有进行中的计划';

  @override
  String get clientThisWeek => '本周';

  @override
  String get clientRecentWorkouts => '最近的训练';

  @override
  String get clientNoRecentWorkouts => '最近五周没有完成的训练。';

  @override
  String get clientWorkoutOpen => '未结束';

  @override
  String get clientDayMissed => '错过';

  @override
  String get clientNoteUnread => '未读';

  @override
  String get clientAddDayNote => '添加备注';

  @override
  String get clientPrivateNotes => '私人备注';

  @override
  String get clientPrivateNotesHint => '只有你能看到。';

  @override
  String get clientAddPrivateNote => '添加私人备注';

  @override
  String get clientNoPrivateNotes => '还没有私人备注。';

  @override
  String dayNoteEditorTitle(String day) {
    return '$day的备注';
  }

  @override
  String dayNoteEditorHint(String client) {
    return '这一天 $client 需要知道什么？';
  }

  @override
  String get dayNoteDelete => '删除备注';

  @override
  String get privateNoteEditorTitle => '私人备注';

  @override
  String get privateNoteEditorHint => '只有你能看到这条备注';

  @override
  String get privateNoteDelete => '删除备注';

  @override
  String get coachSaveFailed => '未保存。请检查网络后重试。';

  @override
  String get clientEnd => '结束指导';

  @override
  String clientEndTitle(String name) {
    return '结束对 $name 的指导？';
  }

  @override
  String get clientEndBody => '计划和训练仍归学员所有。你将不能再查看或更改其计划，学员会收到通知。';

  @override
  String clientEnded(String name) {
    return '你不再指导 $name';
  }

  @override
  String get clientWorkout => '训练';

  @override
  String get clientExercise => '动作';

  @override
  String get clientExerciseSkipped => '已跳过';

  @override
  String clientExercises(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 个动作',
      zero: '没有动作',
    );
    return '$_temp0';
  }

  @override
  String get clientNoExercises => '没有动作';

  @override
  String get clientNoSets => '没有记录任何组';

  @override
  String clientSets(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 组',
      zero: '没有组',
    );
    return '$_temp0';
  }

  @override
  String clientWorkSets(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 个正式组',
    );
    return '$_temp0';
  }

  @override
  String clientSetRir(String rir) {
    return 'RIR $rir';
  }

  @override
  String get clientRecordHeaviest => '最大重量';

  @override
  String get clientRecordOneRepMax => '最佳估算 1RM';

  @override
  String get clientRecordReps => '最多次数';

  @override
  String get clientRecordVolume => '单次训练最佳容量';

  @override
  String get clientRecordTime => '最长时间';

  @override
  String get clientRecordDistance => '最长距离';

  @override
  String get clientMonth => '月';

  @override
  String get clientMonthBack => '上个月';

  @override
  String get clientMonthNext => '下个月';

  @override
  String get clientLegendDone => '完成';

  @override
  String get clientLegendNote => '备注';

  @override
  String get clientPlanSession => '安排训练';

  @override
  String get clientPlanTitle => '计划';

  @override
  String clientPlanOf(String name) {
    return '$name 的计划';
  }

  @override
  String get clientPlanLoading => '计划和模板';

  @override
  String clientPlanCounts(int programs, int routines) {
    String _temp0 = intl.Intl.pluralLogic(
      programs,
      locale: localeName,
      other: '$programs 个计划',
      zero: '没有计划',
    );
    String _temp1 = intl.Intl.pluralLogic(
      routines,
      locale: localeName,
      other: '$routines 个模板',
      zero: '没有模板',
    );
    return '$_temp0 · $_temp1';
  }

  @override
  String clientFollowing(String program) {
    return '正在执行“$program”';
  }

  @override
  String get clientFollowingNow => '正在执行';

  @override
  String get clientPrograms => '计划';

  @override
  String get clientRoutines => '模板';

  @override
  String get clientNoPrograms => '没有计划';

  @override
  String get clientNoRoutines => '没有模板';

  @override
  String get clientFolderEmpty => '这个文件夹中没有模板';

  @override
  String clientProgramShape(int weeks, int days) {
    String _temp0 = intl.Intl.pluralLogic(
      weeks,
      locale: localeName,
      other: '$weeks 周',
      zero: '未设置周数',
    );
    String _temp1 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days 天',
    );
    return '$_temp0 · $_temp1';
  }

  @override
  String get clientPlanEditHint => '要更改计划或模板的内容，请编辑你自己的副本，再重新发放。学员的副本会更新，不会重复。';

  @override
  String get clientRemove => '从安排中移除';

  @override
  String clientRemoveTitle(String name) {
    return '移除“$name”？';
  }

  @override
  String get clientRemoveBody => '它会从学员的计划中移除。用它完成的训练会保留。';

  @override
  String clientRemoved(String name) {
    return '已移除“$name”';
  }

  @override
  String get clientRunTitle => '计划';

  @override
  String clientRunCycle(int cycle) {
    return '第 $cycle 轮';
  }

  @override
  String clientRunStarted(String day) {
    return '$day开始';
  }

  @override
  String clientRunStarts(String day) {
    return '将于$day开始';
  }

  @override
  String get clientRunPaused => '已暂停';

  @override
  String get clientRunPause => '暂停';

  @override
  String get clientRunResume => '继续';

  @override
  String get clientRunStop => '停止';

  @override
  String get clientRunPausedDone => '计划已暂停';

  @override
  String get clientRunResumed => '计划已恢复';

  @override
  String get clientRunStopped => '计划已停止';

  @override
  String get clientRunStartTitle => '开始一个计划';

  @override
  String get clientRunSwitchTitle => '切换到其他计划';

  @override
  String get clientRunProgram => '计划';

  @override
  String get clientRunStartsOn => '开始日期';

  @override
  String get clientRunRestart => '从第 1 周起';

  @override
  String get clientRunStart => '开始';

  @override
  String get clientRunSwitch => '切换';

  @override
  String get clientRunStartedDone => '计划已开始';

  @override
  String get coachAccept => '接受';

  @override
  String get coachDecline => '拒绝';

  @override
  String get coachAccepted => '已接受请求';

  @override
  String get coachDeclined => '已拒绝请求';

  @override
  String get coachWithdraw => '撤回';

  @override
  String get coachWithdrawn => '已撤回请求';

  @override
  String get coachRequestsIncoming => '收到的请求';

  @override
  String get coachRequestsSent => '发出的请求';

  @override
  String coachRequestFrom(String coach) {
    return '$coach 想指导你训练';
  }

  @override
  String coachRequestTo(String client) {
    return '正在等待 $client 回复';
  }

  @override
  String get coachRequestExists => '与这位成员已有请求或关联';

  @override
  String get coachRequestGone => '这个请求已有回复';

  @override
  String get coachCycle => '你已经在指导这个人';

  @override
  String get coachMemberNotFound => '没有使用该 ID 的成员';

  @override
  String get coachMemberInvalid => '这不是成员 ID';

  @override
  String get coachMemberSelf => '这是你自己的成员 ID';

  @override
  String get coachMemberHasCoach => '这位成员已有教练';

  @override
  String get coachOfflineChange => '需要网络连接。没有任何更改。';

  @override
  String get coachGivePlan => '发放计划';

  @override
  String get coachInvite => '邀请';

  @override
  String get coachInviteLink => '邀请链接';

  @override
  String get coachInviteLinkHint => '出示二维码或发送链接。对方登录后打开并确认，就会成为你的学员。';

  @override
  String get coachInviteMake => '创建邀请链接';

  @override
  String get coachInvitesOpen => '有效链接';

  @override
  String coachInviteDates(String made, String ends) {
    return '$made创建 · $ends到期';
  }

  @override
  String get coachInviteRevoke => '撤销';

  @override
  String get coachInviteRevoked => '链接已撤销';

  @override
  String get coachInviteMember => '通过成员 ID';

  @override
  String get coachInviteMemberHint => '向对方索取其“我的”页面中的成员 ID。对方在应用或网页端答复请求。';

  @override
  String get coachInviteSend => '发送请求';

  @override
  String get coachInviteSent => '请求已发送';

  @override
  String get coachInviteSheetTitle => '你的邀请链接';

  @override
  String coachInviteSheetBody(String day) {
    return '仅可使用一次，$day前有效。';
  }

  @override
  String get coachInviteQr => '邀请链接的二维码';

  @override
  String get coachNotifications => '通知';

  @override
  String get coachNotificationsEmpty => '还没有通知';

  @override
  String get coachReadAll => '全部标为已读';

  @override
  String coachUnread(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 条未读',
    );
    return '$_temp0';
  }

  @override
  String get coachSomeone => '有人';

  @override
  String coachNoteRequest(String who) {
    return '$who 向你发送了指导请求';
  }

  @override
  String coachNoteJoined(String who) {
    return '$who 成为了你的学员';
  }

  @override
  String coachNoteDeclined(String who) {
    return '$who 拒绝了你的指导请求';
  }

  @override
  String coachNoteCoachEnded(String who) {
    return '$who 结束了指导关系';
  }

  @override
  String coachNoteLeft(String who) {
    return '$who 退出了指导关系';
  }

  @override
  String coachNoteFinished(String who, String title) {
    return '$who 完成了“$title”';
  }

  @override
  String coachNoteFinishedRecords(String who, String title, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$who 完成了“$title”，$count 项纪录',
    );
    return '$_temp0';
  }

  @override
  String get coachNoteAWorkout => '一次训练';

  @override
  String get coachNoteOther => '指导动态';

  @override
  String coachPlannedOn(String day) {
    return '安排在$day';
  }

  @override
  String get giveWhat => '内容';

  @override
  String get giveTo => '发放给';

  @override
  String get giveProgram => '计划';

  @override
  String get giveRoutines => '模板';

  @override
  String get giveFolder => '文件夹';

  @override
  String get giveNoPrograms => '你还没有自己的计划';

  @override
  String get giveNoRoutines => '你还没有模板';

  @override
  String get giveNoFolders => '你还没有文件夹';

  @override
  String get giveAgainHint => '每位学员都会得到自己的副本。再次发放同样的内容会更新它。';

  @override
  String giveToClients(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '发放给 $count 名学员',
      zero: '选择学员',
    );
    return '$_temp0';
  }

  @override
  String giveDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '已发放给 $count 名学员',
    );
    return '$_temp0';
  }

  @override
  String givePrograms(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 个计划',
    );
    return '$_temp0';
  }

  @override
  String giveRoutinesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 个模板',
    );
    return '$_temp0';
  }

  @override
  String giveFolders(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 个文件夹',
    );
    return '$_temp0';
  }

  @override
  String get giveClose => '完成';

  @override
  String plannedSheetTitle(String day) {
    return '$day的安排';
  }

  @override
  String get plannedStrength => '力量训练';

  @override
  String get plannedCardio => '有氧';

  @override
  String get plannedRoutine => '模板';

  @override
  String get plannedNoRoutines => '这位学员没有模板。发放一个，或在下方为训练命名。';

  @override
  String get plannedCardioType => '类型';

  @override
  String get plannedTitle => '标题';

  @override
  String get plannedMinutes => '分钟';

  @override
  String get plannedRemove => '移除训练';

  @override
  String get plannedRemoveTitle => '移除这次训练？';

  @override
  String get plannedRemoveBody => '它会从学员的这一周移除。用它完成的训练会保留。';

  @override
  String get plannedRemoved => '训练已移除';

  @override
  String get plannedSaved => '训练已保存';

  @override
  String skipLeftoverTitleOne(String unit, String day, int week) {
    String _temp0 = intl.Intl.selectLogic(unit, {'cycle': '周期', 'other': '周'});
    return '第 $week $_temp0还剩$day';
  }

  @override
  String skipLeftoverTitleMany(String unit, int week, int count) {
    String _temp0 = intl.Intl.selectLogic(unit, {'cycle': '周期', 'other': '周'});
    return '第 $week $_temp0还剩 $count 天';
  }

  @override
  String skipLeftoverBody(String unit, String days, int next) {
    String _temp0 = intl.Intl.selectLogic(unit, {'cycle': '周期', 'other': '周'});
    return '新的一周开始了。现在做$days，或开始第 $next $_temp0。';
  }

  @override
  String skipLeftoverBodyEnd(String days) {
    return '新的一周开始了。现在做$days，或就此结束计划。';
  }

  @override
  String skipLeftoverDo(String day) {
    return '做$day';
  }

  @override
  String skipLeftoverStart(String unit, int week) {
    String _temp0 = intl.Intl.selectLogic(unit, {'cycle': '周期', 'other': '周'});
    return '开始第 $week $_temp0';
  }

  @override
  String get skipLeftoverFinish => '结束计划';

  @override
  String get skipLeftoverLater => '稍后';

  @override
  String skipNoticeNext(String unit, String days, String day, int week) {
    String _temp0 = intl.Intl.selectLogic(unit, {'cycle': '周期', 'other': '周'});
    return '已跳过$days。接下来：第 $week $_temp0 · $day';
  }

  @override
  String skipNoticeEnd(String days) {
    return '已跳过$days。计划已完成。';
  }

  @override
  String skipNoticeAutoNext(String unit, String days, String day, int week) {
    String _temp0 = intl.Intl.selectLogic(unit, {'cycle': '周期', 'other': '周'});
    return '新的一周开始了，已跳过$days。接下来：第 $week $_temp0 · $day';
  }

  @override
  String skipNoticeAutoEnd(String days) {
    return '新的一周开始了，已跳过$days。计划已完成。';
  }

  @override
  String skipNoticeCarriedOn(String unit, String day, int week) {
    String _temp0 = intl.Intl.selectLogic(unit, {'cycle': '周期', 'other': '周'});
    return '第 $week $_temp0继续：$day。';
  }

  @override
  String get skipButton => '跳过';

  @override
  String skipSheetTitle(String day) {
    return '跳过$day？';
  }

  @override
  String get skipThisDay => '跳过这一天';

  @override
  String skipRestOfWeek(String unit, int week) {
    String _temp0 = intl.Intl.selectLogic(unit, {'cycle': '周期', 'other': '周'});
    return '跳过第 $week $_temp0剩余的日子';
  }

  @override
  String skipNextIs(String unit, String day, int week) {
    String _temp0 = intl.Intl.selectLogic(unit, {'cycle': '周期', 'other': '周'});
    return '接下来：第 $week $_temp0 · $day';
  }

  @override
  String get skipEndsProgram => '这样计划就结束了';

  @override
  String get skipDoAnyway => '还是要做';

  @override
  String get daySkipped => '已跳过';

  @override
  String skipAnywayNotice(String day) {
    return '$day又成为下一个训练日。';
  }

  @override
  String skipWeekSkipped(int count) {
    return '跳过 $count 天';
  }

  @override
  String get settingsWeekLeftover => '一周结束但还有训练日没做时';

  @override
  String get settingsWeekLeftoverAsk => '询问我';

  @override
  String get settingsWeekLeftoverAskHint => '“今天”会询问是补做剩余的日子，还是开始下一周。';

  @override
  String get settingsWeekLeftoverCarryOn => '继续';

  @override
  String get settingsWeekLeftoverCarryOnHint => '从上次停下的地方继续：不管日历如何，先做剩余的日子。';

  @override
  String get settingsWeekLeftoverNextWeek => '下周';

  @override
  String get settingsWeekLeftoverNextWeekHint => '开始下一周：新的一周开始后，跳过剩余的日子。';

  @override
  String coachProgramStarts(String name, String day) {
    return '$name · $day开始';
  }

  @override
  String coachFeedSkipped(String name, int week, String day, String program) {
    return '$name 跳过了“$program”第 $week 周 · $day';
  }

  @override
  String cardioPlanZone(String amount, int zone) {
    return '$zone 区 $amount';
  }

  @override
  String cardioPlanZones(String amount, int from, int to) {
    return '$from–$to 区 $amount';
  }

  @override
  String cardioBlocksDone(int done, int total) {
    return '$done/$total 个分块';
  }

  @override
  String cardioBlocksShort(int done, int total) {
    return '$done/$total 分块';
  }

  @override
  String cardioRoundsDone(int done, int total) {
    return '$done/$total 轮';
  }

  @override
  String cardioTimeOf(String done, String total) {
    return '$done/$total';
  }

  @override
  String get summaryIntervals => '间歇';

  @override
  String get summaryBlocks => '分块';

  @override
  String get summaryAvgHeart => '平均心率';

  @override
  String get phaseNotRun => '未进行';

  @override
  String phaseEditTitle(String phase, String planned) {
    return '$phase · 计划 $planned';
  }

  @override
  String get phaseHeartField => '次/分';

  @override
  String get phaseSave => '保存';

  @override
  String cardioBlockOf(int block, int blocks) {
    return '第 $block 块，共 $blocks 块';
  }

  @override
  String get cardioEndSession => '结束有氧';

  @override
  String get cardioSkipSession => '跳过有氧';

  @override
  String cardioIntervalsDone(int done, int total) {
    return '间歇 · $done/$total 轮';
  }

  @override
  String get phaseClear => '清除';

  @override
  String get settingsLanguage => '语言';

  @override
  String get settingsLanguagePhone => '与手机相同';

  @override
  String get obLanguageTitle => '你想使用哪种语言？';

  @override
  String get obLanguageHint => '之后可以在“我的”中更改。';

  @override
  String get unitKg => 'kg';

  @override
  String get unitLb => '磅';

  @override
  String get unitKm => '公里';

  @override
  String get unitMi => '英里';

  @override
  String unitMeters(String count) {
    return '$count 米';
  }

  @override
  String listAnd(String first, String last) {
    return '$first和$last';
  }

  @override
  String heartRateBelow(String bpm) {
    return '<$bpm 次/分';
  }

  @override
  String heartRateFrom(String bpm) {
    return '$bpm+ 次/分';
  }

  @override
  String get heartRateStrap => '心率带';

  @override
  String get bandYellow => '黄色';

  @override
  String get bandOrange => '橙色';

  @override
  String get bandRed => '红色';

  @override
  String get bandPink => '粉色';

  @override
  String get bandPurple => '紫色';

  @override
  String get bandBlue => '蓝色';

  @override
  String get bandGreen => '绿色';

  @override
  String get bandBrown => '棕色';

  @override
  String get bandBlack => '黑色';

  @override
  String get bandGrey => '灰色';

  @override
  String get bandOther => '弹力带';

  @override
  String get eqDumbbell => '哑铃';

  @override
  String get eqAdjustableDumbbells => '可调节哑铃';

  @override
  String get eqDumbbellHandles => '可装片哑铃杆';

  @override
  String get eqBarbell => '杠铃';

  @override
  String get eqEzBar => 'EZ 弯举杆';

  @override
  String get eqTrapBar => '六角杠';

  @override
  String get eqSafetySquatBar => '安全深蹲杠';

  @override
  String get eqFixedBarbells => '固定重量杠铃';

  @override
  String get eqWeightPlates => '杠铃片';

  @override
  String get eqKettlebell => '壶铃';

  @override
  String get eqMedicineBall => '药球';

  @override
  String get eqSlamBall => '砸球';

  @override
  String get eqSandbag => '沙袋';

  @override
  String get eqWeightVest => '负重背心';

  @override
  String get eqDipBelt => '负重腰带';

  @override
  String get eqAnkleWeights => '绑腿沙袋';

  @override
  String get eqFlatBench => '平板凳';

  @override
  String get eqAdjustableBench => '可调节训练凳';

  @override
  String get eqInclineBench => '上斜凳';

  @override
  String get eqDeclineBench => '下斜凳';

  @override
  String get eqBenchPressStation => '卧推架';

  @override
  String get eqPreacherBench => '牧师凳';

  @override
  String get eqSquatRack => '深蹲架';

  @override
  String get eqPowerRack => '力量架';

  @override
  String get eqSmithMachine => '史密斯机';

  @override
  String get eqPullUpBar => '单杠';

  @override
  String get eqDipStation => '双杠架';

  @override
  String get eqCaptainsChair => '举腿架';

  @override
  String get eqRomanChair => '罗马椅';

  @override
  String get eqGluteHamDeveloper => 'GHD 训练器';

  @override
  String get eqLandmine => '地雷管';

  @override
  String get eqPlyoBox => '跳箱';

  @override
  String get eqStepPlatform => '踏板';

  @override
  String get eqDualCable => '双侧可调绳索';

  @override
  String get eqCableCrossover => '龙门架';

  @override
  String get eqSingleCable => '单侧绳索';

  @override
  String get eqLatPulldown => '高位下拉机';

  @override
  String get eqSeatedCableRow => '坐姿绳索划船';

  @override
  String get eqRopeAttachment => '绳索把手';

  @override
  String get eqStraightBarAttachment => '直杆把手';

  @override
  String get eqVBarAttachment => 'V 型把手';

  @override
  String get eqLatBarAttachment => '下拉长杆';

  @override
  String get eqDHandles => 'D 型把手';

  @override
  String get eqAnkleStrap => '踝带';

  @override
  String get eqLegPress => '腿举机';

  @override
  String get eqHackSquat => '哈克深蹲机';

  @override
  String get eqPendulumSquat => '钟摆深蹲机';

  @override
  String get eqBeltSquat => '腰带深蹲机';

  @override
  String get eqLegExtension => '腿屈伸机';

  @override
  String get eqSeatedLegCurl => '坐姿腿弯举机';

  @override
  String get eqLyingLegCurl => '俯卧腿弯举机';

  @override
  String get eqStandingLegCurl => '站姿腿弯举机';

  @override
  String get eqHipAbductor => '髋外展机';

  @override
  String get eqHipAdductor => '髋内收机';

  @override
  String get eqHipThrustMachine => '臀推机';

  @override
  String get eqGluteKickback => '后踢腿机';

  @override
  String get eqStandingCalfRaise => '站姿提踵机';

  @override
  String get eqSeatedCalfRaise => '坐姿提踵机';

  @override
  String get eqChestPress => '推胸机';

  @override
  String get eqInclineChestPress => '上斜推胸机';

  @override
  String get eqPecDeck => '蝴蝶机 / 反向飞鸟';

  @override
  String get eqShoulderPress => '推肩机';

  @override
  String get eqLateralRaiseMachine => '侧平举机';

  @override
  String get eqRowMachine => '胸托划船机';

  @override
  String get eqTBarRow => 'T 杠划船';

  @override
  String get eqPulldownMachine => '挂片式下拉机';

  @override
  String get eqPulloverMachine => '仰卧上拉机';

  @override
  String get eqAssistedPullUp => '助力引体 / 双杠机';

  @override
  String get eqBicepCurlMachine => '二头弯举机';

  @override
  String get eqTricepsMachine => '三头 / 双杠臂屈伸机';

  @override
  String get eqBackExtension => '背部伸展机';

  @override
  String get eqReverseHyper => '反向挺身机';

  @override
  String get eqAbCrunchMachine => '卷腹机';

  @override
  String get eqRotaryTorso => '转体机';

  @override
  String get eqResistanceBands => '弹力带';

  @override
  String get eqLoopBands => '环形弹力带';

  @override
  String get eqPullUpBands => '引体助力带';

  @override
  String get eqSuspensionTrainer => '悬挂训练带';

  @override
  String get eqRings => '吊环';

  @override
  String get eqTreadmill => '跑步机';

  @override
  String get eqRowingMachine => '划船机';

  @override
  String get eqStationaryBike => '健身车';

  @override
  String get eqRecumbentBike => '靠背式健身车';

  @override
  String get eqSpinBike => '动感单车';

  @override
  String get eqAirBike => '风阻单车';

  @override
  String get eqElliptical => '椭圆机';

  @override
  String get eqStairClimber => '爬楼机';

  @override
  String get eqSkiErg => '滑雪机';

  @override
  String get eqArmErgometer => '手摇测功仪';

  @override
  String get eqJumpRope => '跳绳';

  @override
  String get eqPool => '泳池';

  @override
  String get eqAbWheel => '健腹轮';

  @override
  String get eqStabilityBall => '健身球';

  @override
  String get eqBosu => 'BOSU 球';

  @override
  String get eqFoamRoller => '泡沫轴';

  @override
  String get eqExerciseMat => '健身垫';

  @override
  String get eqSled => '雪橇车';

  @override
  String get eqBattleRopes => '战绳';

  @override
  String get eqClimbingRope => '爬绳';

  @override
  String get eqStretchingStrap => '拉伸带';

  @override
  String get eqParallettes => '俯卧撑架（双杠支架）';

  @override
  String get eqHandGripper => '握力器';

  @override
  String get eqWristRoller => '卷腕器';

  @override
  String get eqTire => '轮胎';

  @override
  String get eqSledgehammer => '大锤';

  @override
  String get permCamera => '拍摄进度照片和你自己动作的照片。它们只留在这部 iPhone 上，绝不会上传。';

  @override
  String get permPhotos => '选择进度照片和你自己动作的照片。它们只留在这部 iPhone 上，绝不会上传。';

  @override
  String get permHealthRead =>
      '读取你的体重、体脂率和去脂体重以显示趋势（只保存在这部 iPhone 上），导入其他应用的训练及其心率，并读取你的睡眠、心率、心率变异性、呼吸频率、血氧、手腕温度、步数、活动能量和最大摄氧量，以评估你的睡眠和恢复情况。如果你登录，导入的训练会同步到你的账户；睡眠、心脏和活动数据只有在你开启后才会同步。';

  @override
  String get permHealthWrite => '将你完成的训练（包括用 GPS 记录的活动路线）、体重和体脂率保存到 Apple 健康。';

  @override
  String get permLocation =>
      '测量你选择用 GPS 记录的跑步、步行、骑行或徒步的距离并绘制路线。只在该活动记录期间读取你的位置。路线不会发送到我们的服务器；可以保存到 Apple 健康。';

  @override
  String get permLocationAlways =>
      'Sore Today 绝不会要求始终访问你的位置。它只在你选择用 GPS 记录的活动进行期间读取位置，包括锁屏时。';

  @override
  String get permBluetooth => '在训练期间读取你的胸带或臂带的心率。';

  @override
  String get permWatchHealthRead => '在训练期间显示你的心率。';

  @override
  String get permWatchHealthWrite => '将你的训练及其心率、卡路里、距离和路线保存到 Apple 健康。';

  @override
  String get permWatchLocation => '记录你户外跑步、骑行、徒步和游泳的路线、距离和配速。';

  @override
  String get healthPrivacyTitle => 'Sore Today 如何使用健康数据';

  @override
  String get healthPrivacyReads =>
      '它读取睡眠、心率、静息心率、心率变异性、呼吸、血氧、皮肤温度、步数、活动能量、最大摄氧量、体重、体脂率、去脂体重和其他应用的训练，用于显示你的准备度、恢复、身体和训练情况。';

  @override
  String get healthPrivacyWrites => '它写入你完成的训练及其距离和路线，以及你记录的体重和体脂率。';

  @override
  String get healthPrivacyAccount =>
      '没有账户时，所有数据都留在这部手机上。有账户时，其他应用的训练会随你的训练一起同步；睡眠、心脏和活动数据只有在你开启“同步健康数据”后才会同步。从 Health Connect 读取的体重、体脂率和去脂体重绝不会离开这部手机。';

  @override
  String get healthPrivacyNever => '这些数据绝不会出售，也绝不会用于广告。';

  @override
  String get healthPrivacyOpen => '阅读隐私政策';

  @override
  String get healthPrivacyClose => '关闭';

  @override
  String get waWarmupsDone => '热身完成';

  @override
  String get waSkipSet => '跳过这组';

  @override
  String get waAddSet => '加一组';

  @override
  String get waChangeExercise => '更换动作';

  @override
  String get waSkipExercise => '跳过动作';

  @override
  String get waCompleteExercise => '完成动作';

  @override
  String get waEffort => '强度';

  @override
  String get waEndWorkout => '结束训练';

  @override
  String get waNotes => '备注';

  @override
  String get waMoreOnIphone => '更多请看 iPhone';

  @override
  String get waChange => '更改';

  @override
  String get waRepsInReserve => '保留次数';

  @override
  String get waDone => '完成';

  @override
  String get waSaved => '已保存';

  @override
  String waSavedKm(String km) {
    return '已保存 · $km 公里';
  }

  @override
  String waStartingNow(String name) {
    return '“$name”开始';
  }

  @override
  String waNextIn(String phase) {
    return '即将$phase';
  }

  @override
  String get waAboveRange => '高于范围 · 放慢些';

  @override
  String get waBelowRange => '低于范围 · 加把劲';

  @override
  String waAboveZone(String zone) {
    return '高于 $zone 区 · 放慢些';
  }

  @override
  String waBelowZone(String zone) {
    return '低于 $zone 区 · 加把劲';
  }

  @override
  String get waGoalReached => '目标已达成 · 继续或结束';

  @override
  String get waPausedOnIphone => '已在 iPhone 上暂停';

  @override
  String get waResumed => '已继续';

  @override
  String get waPaused => '已暂停';

  @override
  String waOf(String index, String count) {
    return '$index/$count';
  }

  @override
  String get waStillGoing => '还在练吗？';

  @override
  String get waNothingLogged => '有一阵子没有记录了。';

  @override
  String get waIphoneUnreachable => '无法连接 iPhone。';

  @override
  String get waKeepGoing => '继续练';

  @override
  String get waStopOnWatch => '在手表上停止';

  @override
  String get waStopSavesNothing => '在手表上停止不会保存到“健康”。';

  @override
  String get waNotConnected => 'iPhone 未连接';

  @override
  String get waNotConnectedKept => 'iPhone 未连接。组保存在手表上。';

  @override
  String waZone(String zone) {
    return '$zone 区';
  }

  @override
  String waZoneShort(String zone) {
    return 'Z$zone';
  }

  @override
  String get waInRange => '在范围内';

  @override
  String get waBelow => '偏低 · 加把劲';

  @override
  String get waAbove => '偏高 · 放慢些';

  @override
  String get waSuggestedSame => '建议 · 与上次相同';

  @override
  String get waSuggestedOnly => '建议 · 没有上次记录';

  @override
  String get waSuggested => '建议';

  @override
  String get waLastTime => '上次';

  @override
  String get waEnteredOnPhone => '在手机上输入';

  @override
  String get waEnteredOther => '其他';

  @override
  String get waEnteredShowOthers => '在手机上输入。显示建议和上次';

  @override
  String get waUsePhone => '使用手机上的数值';

  @override
  String get waExercises => '动作';

  @override
  String waLast(String values) {
    return '上次 $values';
  }

  @override
  String get waElapsed => '已用时间';

  @override
  String get waVolume => '容量';

  @override
  String get waSets => '组数';

  @override
  String get waHeartRate => '心率';

  @override
  String waHeartRateFrom(String source) {
    return '心率 · $source';
  }

  @override
  String get waBackToSet => '返回这组';

  @override
  String get waReps => '次数';

  @override
  String get waWeight => '重量';

  @override
  String get waLoad => '负重';

  @override
  String get waStopAlert => '转动表冠或点按停止';

  @override
  String get waTimeInZone => '区间内时间';

  @override
  String get waNextSegment => '下一段';

  @override
  String get waLeft => '剩余';

  @override
  String get waDistance => '距离';

  @override
  String get waPace => '配速';

  @override
  String get waAvgHeartRate => '平均心率';

  @override
  String get waTarget => '目标';

  @override
  String get waPlan => '计划';

  @override
  String get waResume => '继续';

  @override
  String get waPause => '暂停';

  @override
  String get waLockWater => '水锁定';

  @override
  String get waZoneAlerts => '区间提醒';

  @override
  String get waEnd => '结束';

  @override
  String get waSkip => '跳过';

  @override
  String waNextIs(String name) {
    return '接下来：$name';
  }

  @override
  String get waNothingNext => '没有下一个 · 最后一组已完成';

  @override
  String get waStartingOnIphone => '正在 iPhone 上开始…';

  @override
  String get waWorkout => '训练';

  @override
  String get waOpenOnIphone => '在 iPhone 上打开';

  @override
  String get waFollow => '在手表上跟随';

  @override
  String get waStart => '开始';

  @override
  String get waIphoneAway => 'iPhone 不在身边 · 稍后同步';

  @override
  String get waNeedsIphone => '需要 iPhone';

  @override
  String get waNoProgramDay => '没有可开始的计划训练日。';

  @override
  String get waStartOnIphone => '在 iPhone 上开始训练，就会在这里打开。';

  @override
  String get waOpenApp => '请在 iPhone 上打开 Sore Today。';

  @override
  String get waComesFromIphone => '训练来自 iPhone。';

  @override
  String get waNext => '下一个';

  @override
  String waSetCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 组',
    );
    return '$_temp0';
  }

  @override
  String waExerciseCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 个动作',
    );
    return '$_temp0';
  }

  @override
  String waSegmentCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 段',
    );
    return '$_temp0';
  }

  @override
  String get waTime => '时间';

  @override
  String get waFinishWorkout => '结束训练';

  @override
  String get waDiscard => '放弃';

  @override
  String get waFinishOffline => 'iPhone 未连接：结束后会在这里保存到“健康”；iPhone 打开应用后会收到。';

  @override
  String get waDiscardQuestion => '放弃这次训练？';

  @override
  String get waDiscardWorkout => '放弃训练';

  @override
  String get waKeepIt => '保留';

  @override
  String get waDiscardNote => '不会保存到“健康”或 iPhone。';

  @override
  String get waWhere => '地点';

  @override
  String get waPool => '泳池';

  @override
  String get waOpenWater => '开放水域';

  @override
  String get waOutdoor => '户外';

  @override
  String get waIndoor => '室内';

  @override
  String get waHowDidItFeel => '感觉如何？';

  @override
  String get waCardioDone => '有氧完成';

  @override
  String get waCardio => '有氧';

  @override
  String waMinutesShort(String count) {
    return '$count分';
  }

  @override
  String get waPhaseWarmup => '热身';

  @override
  String get waPhaseWork => '发力';

  @override
  String get waPhaseRest => '休息';

  @override
  String get waPhaseCooldown => '放松';

  @override
  String get waPhaseSteady => '匀速';

  @override
  String waWeek(String week) {
    return '第 $week 周';
  }

  @override
  String waSetNumber(String index, String count) {
    return '第 $index/$count 组';
  }

  @override
  String waWarmupNumber(String index, String count) {
    return '热身 $index/$count';
  }

  @override
  String waWarmupNumberShort(String index, String count) {
    return '热$index/$count';
  }

  @override
  String get waBodyweight => '自重';

  @override
  String get waTypeSet => '组';

  @override
  String get waTypeWarmup => '热身';

  @override
  String get waTypeDrop => '递减组';

  @override
  String get waTypePartial => '半程';

  @override
  String get waTypeHold => '静力保持';

  @override
  String get waTypeMyoRep => 'Myo-rep';

  @override
  String get waTypeExtra => '额外组';

  @override
  String waSetOf(String kind, String index, String count) {
    return '$kind $index/$count';
  }

  @override
  String waBpm(String bpm) {
    return '$bpm 次/分';
  }

  @override
  String waBpmUpTo(String bpm) {
    return '不超过 $bpm 次/分';
  }

  @override
  String waBpmFrom(String bpm) {
    return '$bpm 次/分以上';
  }

  @override
  String get waTalkFull => '能说完整的句子';

  @override
  String get waTalkShort => '能说简短的句子';

  @override
  String get waTalkFew => '一次只能说几个字';

  @override
  String get waTalkNone => '累得说不了话';

  @override
  String waRound(String round, String rounds) {
    return '第 $round 轮，共 $rounds 轮';
  }

  @override
  String get waToday => '今天';

  @override
  String waTodayIs(String name) {
    return '今天：$name';
  }

  @override
  String get waNothingPlanned => '没有安排训练';

  @override
  String get waWidgetAbout => '今天的训练，或进行中训练的当前组和休息。';

  @override
  String waRestOver(String detail) {
    return '休息结束 · $detail';
  }

  @override
  String get waNotUpdating => '未更新 · 请打开应用';

  @override
  String get waSwapOriginal => '计划中的动作';

  @override
  String get waSwapPlanned => '在计划中';

  @override
  String get waSwapElsewhere => '其他器材';

  @override
  String get waSwapSameMuscle => '相同肌肉';
}
