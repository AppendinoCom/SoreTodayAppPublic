// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Japanese (`ja`).
class AppLocalizationsJa extends AppLocalizations {
  AppLocalizationsJa([String locale = 'ja']) : super(locale);

  @override
  String get appName => 'Sore Today';

  @override
  String get ppSearchHint => '名前で検索';

  @override
  String ppCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count件のプラン',
    );
    return '$_temp0';
  }

  @override
  String ppShowResults(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count件のプランを表示',
      zero: '該当するプランなし',
    );
    return '$_temp0';
  }

  @override
  String get ppType => '種類';

  @override
  String get ppTypePrograms => 'プログラム';

  @override
  String get ppTypeOneMuscle => '1つの筋群';

  @override
  String get ppTypeRoutines => 'ルーティン';

  @override
  String get ppDays => '週の日数';

  @override
  String ppDaysOf(String days) {
    return '週$days日';
  }

  @override
  String ppOr(String first, String last) {
    return '$firstまたは$last';
  }

  @override
  String get ppFor => '対象';

  @override
  String get ppForAnyone => 'すべての人';

  @override
  String get ppForWomen => '女性';

  @override
  String get ppForMen => '男性';

  @override
  String get ppMadeForWomen => '女性向け';

  @override
  String get ppMadeForMen => '男性向け';

  @override
  String get ppAllLevels => '全レベル';

  @override
  String ppLevelRange(String from, String to) {
    return '$from〜$to';
  }

  @override
  String get ppNothingTitle => 'すべての条件に合うプランがありません';

  @override
  String ppNothingLeaveOut(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '次のいずれかを外す：',
      one: 'この条件を外す：',
    );
    return '$_temp0';
  }

  @override
  String get ppNothingMore => '別の名前で検索するか、フィルターを減らしてください。';

  @override
  String get ppInRoutines => 'ルーティンに追加済み';

  @override
  String get ppFolderOwned =>
      'このフォルダのルーティンはすでにあります。もう一度追加するとコピーが作られ、今のルーティンはそのまま残ります。';

  @override
  String get ppPlanOwned => 'すでに持っています。もう一度追加するとコピーが作られ、今のものはそのまま残ります。';

  @override
  String ppAddFolder(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'フォルダを追加（ルーティン$count件）',
    );
    return '$_temp0';
  }

  @override
  String get ppFolderLoadFailed => 'このフォルダを読み込めませんでした。';

  @override
  String get ppAddCopy => 'もう1つコピーを追加';

  @override
  String ppAddRoutine(String name) {
    return '「$name」を追加';
  }

  @override
  String bpDaysPerWeek(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '週$count日',
    );
    return '$_temp0';
  }

  @override
  String bpDaysPerWeekRange(int fewest, int most) {
    return '週$fewest〜$most日';
  }

  @override
  String get bpOwned => 'プログラムに追加済み';

  @override
  String get bpOwnedNote =>
      'このプログラムはすでにあります。あなたのコピーには、週、サイクル、ワークアウトがそのまま残っています。';

  @override
  String get bpStart => 'プログラムを開始';

  @override
  String get bpOpen => '自分のプログラムを開く';

  @override
  String bpWeekOf(String unit, int week, String label) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'サイクル$week',
      'other': '第$week週',
    });
    return '$_temp0 · $label';
  }

  @override
  String get bpLoadFailed => 'このプログラムを読み込めませんでした。';

  @override
  String get weekPlanTitle => '週間プラン';

  @override
  String get weekThisWeek => '今週';

  @override
  String get weekEdit => 'プランを編集';

  @override
  String get weekRestDay => '休養日';

  @override
  String get weekToday => '今日';

  @override
  String get weekStart => '開始';

  @override
  String weekStartRoutine(String routine) {
    return '「$routine」を開始';
  }

  @override
  String get weekDone => '完了';

  @override
  String get weekDoneToday => '今日は完了';

  @override
  String weekMovedFrom(String day) {
    return '$dayから移動';
  }

  @override
  String weekMovedTo(String day) {
    return '$dayに移動済み';
  }

  @override
  String get weekMove => '別の日に移動';

  @override
  String weekMoveTitle(String routine) {
    return '「$routine」の移動先';
  }

  @override
  String get weekMoveHere => 'ワークアウトをここに移動';

  @override
  String get weekMoveHereTitle => 'どのワークアウト？';

  @override
  String get weekMoveHint => '今週だけ変わります';

  @override
  String get weekUndoMoves => '今週の移動を取り消す';

  @override
  String get weekPlanYourWeek => '1週間を計画';

  @override
  String get weekPlanYourWeekHint => 'トレーニング日ごとにルーティンを決めると、「今日」に次の内容が表示されます。';

  @override
  String get weekEditorHint =>
      'トレーニングする日ごとにルーティンを選びます。残りの日は休養日です。「今日」でワークアウトを移動しても、変わるのはその週だけです。';

  @override
  String get weekProgramNote =>
      '今はプログラムを実行中なので、「今日」にはプログラムの日が表示されます。プログラムがないとき、または一時停止中は週間プランが使われます。';

  @override
  String weekTrainingDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '週$count日トレーニング',
      zero: 'トレーニング日はまだありません',
    );
    return '$_temp0';
  }

  @override
  String get weekRoutines => 'あなたのルーティン';

  @override
  String get weekNoRoutines => 'まずルーティンを作成してください。週間プランはルーティンから組み立てます。';

  @override
  String get bodyTitle => '体重';

  @override
  String get bodyLatest => '最新';

  @override
  String get bodyLog => '体重を記録';

  @override
  String get bodyLogFirst => '体重を記録しましょう';

  @override
  String get bodyLogFirstHint => '推移を追って目標に近づきましょう';

  @override
  String get bodyNewTitle => '新しい体重測定';

  @override
  String get bodyEditTitle => '体重測定を編集';

  @override
  String bodyWeightField(String unit) {
    return '体重（$unit）';
  }

  @override
  String get bodyDate => '日付';

  @override
  String get bodyInvalid => '体重を入力してください';

  @override
  String get bodyReplaces => 'その日の体重測定を置き換えます。';

  @override
  String get bodySave => '保存';

  @override
  String get bodyDelete => '体重測定を削除';

  @override
  String get bodyDeleted => '体重測定を削除しました';

  @override
  String get bodyHistory => '体重測定';

  @override
  String get bodyEmpty => '体重測定はまだありません。';

  @override
  String get bodyChartNeedsTwo => '2回目の測定後にグラフが表示されます。';

  @override
  String get bodyToday => '今日';

  @override
  String get bodyYesterday => '昨日';

  @override
  String get bodyGoalTitle => '目標体重';

  @override
  String get bodyGoalHint => '目標に近づく変化は緑、遠ざかる変化は琥珀色で表示します。';

  @override
  String get bodyGoalNone => '目標未設定';

  @override
  String bodyGoalIs(String weight) {
    return '目標 $weight';
  }

  @override
  String bodyGoalLeft(String amount) {
    return 'あと$amount';
  }

  @override
  String get bodyGoalReached => '達成';

  @override
  String get bodyGoalClear => '目標を削除';

  @override
  String get bodyAreaTitle => 'からだ';

  @override
  String get bodyTabWeight => '体重';

  @override
  String get bodyTabMeasurements => 'サイズ';

  @override
  String get bodyTabPhotos => '写真';

  @override
  String get measureBodyFat => '体脂肪率';

  @override
  String get measureNeck => '首';

  @override
  String get measureShoulders => '肩';

  @override
  String get measureChest => '胸';

  @override
  String get measureWaist => 'ウエスト';

  @override
  String get measureHips => 'ヒップ';

  @override
  String get measureBicepsLeft => '左上腕';

  @override
  String get measureBicepsRight => '右上腕';

  @override
  String get measureForearmLeft => '左前腕';

  @override
  String get measureForearmRight => '右前腕';

  @override
  String get measureThighLeft => '左太もも';

  @override
  String get measureThighRight => '右太もも';

  @override
  String get measureCalfLeft => '左ふくらはぎ';

  @override
  String get measureCalfRight => '右ふくらはぎ';

  @override
  String get measureLog => 'サイズを記録';

  @override
  String get measureNewTitle => '新しいサイズ測定';

  @override
  String get measureNewHint => '測った部位だけ入力し、残りは空欄のままにしてください。';

  @override
  String get measureEditTitle => 'サイズ測定を編集';

  @override
  String get measureEmpty => 'サイズの記録はまだありません。時々測って、からだの変化を確かめましょう。';

  @override
  String get measureNever => '未測定';

  @override
  String get measureInvalid => '妥当な数値を入力してください';

  @override
  String get measureReplaces => 'その日の記録を置き換えます。';

  @override
  String get measureDelete => 'サイズ測定を削除';

  @override
  String get measureDeleted => 'サイズ測定を削除しました';

  @override
  String get measureHistory => '履歴';

  @override
  String get measureChartNeedsTwo => '2回目の測定後にグラフが表示されます。';

  @override
  String get photoAdd => '写真を追加';

  @override
  String get photoTake => '写真を撮る';

  @override
  String get photoPick => 'ライブラリから選ぶ';

  @override
  String get photoPrivacy =>
      '経過写真はこのスマートフォンだけに保存されます。アップロードや同期はされず、このアプリのバックアップや書き出しにも含まれません。';

  @override
  String get photoEmpty => '経過写真はまだありません。数週間ごとに、同じ照明と同じポーズで撮りましょう。';

  @override
  String get photoPoseFront => '正面';

  @override
  String get photoPoseSide => '側面';

  @override
  String get photoPoseBack => '背面';

  @override
  String get photoPoseNone => 'ポーズなし';

  @override
  String get photoPose => 'ポーズ';

  @override
  String get photoNewTitle => '新しい経過写真';

  @override
  String get photoEditTitle => '写真';

  @override
  String get photoCompare => '比較';

  @override
  String get photoCompareNeedsTwo => '別々の2日の写真を追加すると比較できます。';

  @override
  String get photoDelete => '写真を削除';

  @override
  String get photoDeleteConfirm => 'この写真をスマートフォンから削除しますか？この操作は取り消せません。';

  @override
  String get photoCancel => 'キャンセル';

  @override
  String get photoDeleted => '写真を削除しました';

  @override
  String get photoFailed => '写真を追加できませんでした。スマートフォンの設定でカメラまたは写真へのアクセスを許可してください。';

  @override
  String get healthAppleHealth => 'Appleヘルスケア';

  @override
  String get healthConnect => 'ヘルスコネクト';

  @override
  String healthSync(String store) {
    return '$storeと同期';
  }

  @override
  String get healthUnavailable => 'このデバイスでは利用できません。';

  @override
  String get healthNeedsInstall => '利用するにはヘルスコネクトをインストールまたは更新してください。';

  @override
  String healthDenied(String store) {
    return 'アクセスが許可されませんでした。$storeで許可できます。';
  }

  @override
  String get wellnessAllow => '睡眠と心臓のデータを許可';

  @override
  String get wellnessAllowHint => '睡眠、HRV、心拍数、呼吸、SpO₂、体温。読み取りのみ。';

  @override
  String get wellnessDelete => 'ウェルネスデータを削除';

  @override
  String wellnessDeleteHint(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count日分を保存中',
      zero: '保存データなし',
    );
    return '$_temp0';
  }

  @override
  String get wellnessDeleteTitle => 'ウェルネスデータを削除しますか？';

  @override
  String wellnessDeleteBody(String store) {
    return '保存されたすべての睡眠とチェックインがこのスマートフォンから削除されます。同期中の場合はアカウントからも削除されます。ワークアウトと体重は残ります。$storeのデータはそのままです。';
  }

  @override
  String hbUse(String store) {
    return '$storeを使う';
  }

  @override
  String hbUseSub(String store) {
    return '$storeから体重を読み取るか、ここで記録';
  }

  @override
  String hbOffer(String store) {
    return '体重計や他のアプリが$storeに保存していますか？体重、体脂肪率、除脂肪体重を読み取れます。データはこのスマートフォンだけに残ります。';
  }

  @override
  String hbOn(String store) {
    return '体重、体脂肪率、除脂肪体重は$storeから読み取り、このスマートフォンだけに残ります。ここで記録した体重はその日の値として優先されます。';
  }

  @override
  String hbNothing(String store) {
    return '$storeからデータが届きませんでした。体重が入っている場合は、Sore Todayに読み取りが許可されているか確認してください（ヘルスケアアプリのプロフィール →「アプリ」）。';
  }

  @override
  String hbNothingAndroid(String store) {
    return '$storeからデータが届きませんでした。体重が入っている場合は、$storeのアプリの権限でSore Todayの読み取りが許可されているか確認してください。';
  }

  @override
  String hbNothingSub(String store) {
    return '$storeにはまだデータがありません。ここで体重を記録';
  }

  @override
  String hbFailed(String store) {
    return '$storeを開けませんでした';
  }

  @override
  String hbFrom(String store) {
    return '$store';
  }

  @override
  String hbSheetFromStore(String store) {
    return 'この体重は$storeのものです。変更や削除はそちらで行ってください。ここで保存した体重は、その日の値として置き換わります。';
  }

  @override
  String hbStop(String store) {
    return '$storeからの読み取りを停止';
  }

  @override
  String get hbComposition => '体組成';

  @override
  String get hbBodyFat => '体脂肪率';

  @override
  String get hbLeanMass => '除脂肪体重';

  @override
  String get hbFatMass => '体脂肪量';

  @override
  String get hbFatMassHint => '体重×体脂肪率。両方の値がある日のみ。';

  @override
  String hbChangeSince(String change, String day) {
    return '$dayから$change';
  }

  @override
  String hbNoneRecent(String day) {
    return '$day · 直近3か月はなし';
  }

  @override
  String get hbReadAll => 'すべて読み直す';

  @override
  String hbReadingNow(String store) {
    return '$storeを読み取り中…';
  }

  @override
  String get hbReadJustNow => 'たった今更新';

  @override
  String get hbReadUnderMinute => '1分以内に読み取り';

  @override
  String hbReadMinutesAgo(int minutes) {
    return '$minutes分前に読み取り';
  }

  @override
  String hbReadHoursAgo(int hours) {
    return '$hours時間前に読み取り';
  }

  @override
  String hbReadOn(String day) {
    return '前回の読み取り：$day';
  }

  @override
  String hbReadNothingNew(String store) {
    return '$storeに新しいデータはありません';
  }

  @override
  String hbReadNew(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '新しいデータ$count件',
    );
    return '$_temp0';
  }

  @override
  String hbReadFailed(String store) {
    return '$storeを読み取れませんでした。下に引いてもう一度お試しください。';
  }

  @override
  String get hbSumWeight => '体重';

  @override
  String hbSumCount(String name, int count) {
    return '$name $count件';
  }

  @override
  String hbSumRange(String name, int count, String from, String to) {
    return '$name $count件（$from – $to）';
  }

  @override
  String hbSumLeftOut(int count) {
    return '$count件は不自然な値のため除外';
  }

  @override
  String hbSumTitle(String store, String parts) {
    return '$storeから読み取り：$parts';
  }

  @override
  String get remindGroup => 'プランとリマインダー';

  @override
  String get remindWeekPlanHint => 'トレーニング日ごとにルーティンを';

  @override
  String get remindWorkout => 'ワークアウトのリマインダー';

  @override
  String get remindWorkoutHint => '予定したワークアウトをまだ始めていない日';

  @override
  String get remindTime => '通知時刻';

  @override
  String get remindDenied => 'Sore Todayの通知がオフです。システム設定で許可してください。';

  @override
  String get remindTitle => 'トレーニングの時間です';

  @override
  String get remindBody => '今日はワークアウトの予定があります。';

  @override
  String get remindKeepAwake => '画面をオンのままにする';

  @override
  String get ciRemindTitle => '朝のチェックイン';

  @override
  String get ciRemindBody => '今日の調子は？3つの質問に答えるだけです。';

  @override
  String get ciRemindRow => 'チェックインのリマインダー';

  @override
  String ciRemindAt(String time) {
    return '$timeに通知';
  }

  @override
  String get ciRemindHint => '今日のチェックインがまだのときに1回だけ通知します。';

  @override
  String get ciRemindNeedsCheckIn => '毎日のチェックインがオンのときに通知します。';

  @override
  String get remindKeepAwakeHint => 'ワークアウトを開いている間';

  @override
  String get rtFreeWorkout => 'フリーワークアウト';

  @override
  String get rtEmptyWorkoutTitle => '最初の種目を追加';

  @override
  String get rtEmptyWorkoutBody => '今日は好きなようにトレーニングしましょう。終わったらルーティンとして保存できます。';

  @override
  String get rtReorderExercises => '種目を並べ替え';

  @override
  String get rtReorder => '並べ替え';

  @override
  String get rtReorderHint => '種目を好きな位置にドラッグします。';

  @override
  String get rtDiscardWorkout => 'ワークアウトを破棄';

  @override
  String get workoutPause => 'ワークアウトを一時停止';

  @override
  String get workoutResumeAction => 'ワークアウトを再開';

  @override
  String get workoutPaused => '一時停止中';

  @override
  String get workoutPausedBody => 'ワークアウトの時計と休憩タイマーは止まっています。';

  @override
  String get workoutResume => '再開';

  @override
  String get rtDiscardWorkoutTitle => 'このワークアウトを破棄しますか？';

  @override
  String get rtDiscardWorkoutBody => '記録した内容はすべて削除されます。';

  @override
  String get rtSaveAsRoutine => 'ルーティンとして保存';

  @override
  String get rtRoutineSaved => 'ルーティンに保存しました';

  @override
  String get rtUpdateRoutine => 'ルーティンを更新';

  @override
  String get rtUpdateRoutineBody => 'ルーティンとは違う内容でトレーニングしました。';

  @override
  String get rtRoutineUpdated => 'ルーティンを更新しました';

  @override
  String get rtRoutineName => 'ルーティン名';

  @override
  String get rtRoutineNameHint => '例：上半身';

  @override
  String get rtSegmentProgram => 'プログラム';

  @override
  String get rtSegmentRoutines => 'ルーティン';

  @override
  String get rtNoRoutinesTitle => 'ルーティンはまだありません';

  @override
  String get rtNoRoutinesBody =>
      'ルーティンは繰り返し行うワークアウトです。種目とセットをまとめておけます。自分で作るか、テンプレートから始めましょう。';

  @override
  String get rtNewRoutine => '新しいルーティン';

  @override
  String get rtEditRoutine => 'ルーティンを編集';

  @override
  String get rtRoutineEmptyBody => 'このルーティンの種目を追加してください。';

  @override
  String get rtRoutinesHint => 'タップで表示 · ドラッグで並べ替え';

  @override
  String get rtBrowseTemplates => '既製のルーティン';

  @override
  String get rtStart => '開始';

  @override
  String get rtStartWorkout => 'ワークアウトを開始';

  @override
  String get rtRoutineOptions => 'ルーティンのオプション';

  @override
  String get rtNewFolder => '新しいフォルダ';

  @override
  String get rtFolderName => 'フォルダ名';

  @override
  String get rtRenameFolder => 'フォルダ名を変更';

  @override
  String get rtRenameFolderAction => '名前を変更';

  @override
  String get rtDeleteFolder => 'フォルダを削除';

  @override
  String rtDeleteFolderTitle(String name) {
    return '「$name」を削除しますか？';
  }

  @override
  String get rtDeleteFolderBody => 'フォルダは削除されますが、中のルーティンはフォルダの外に残ります。';

  @override
  String get rtFolderOptions => 'フォルダのオプション';

  @override
  String get rtNotInFolder => 'フォルダなし';

  @override
  String get rtMoveToFolder => 'フォルダに移動';

  @override
  String get rtNoFolder => 'フォルダなし';

  @override
  String rtFolderCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ルーティン$count件',
      zero: '空',
    );
    return '$_temp0';
  }

  @override
  String rtCollapseFolder(String name) {
    return '「$name」を閉じる';
  }

  @override
  String rtExpandFolder(String name) {
    return '「$name」を開く';
  }

  @override
  String get rtFoldersHint => 'タップで表示 · ルーティンやフォルダをドラッグして並べ替え・移動';

  @override
  String get rtDeleteRoutine => '削除';

  @override
  String rtDeleteRoutineTitle(String name) {
    return '「$name」を削除しますか？';
  }

  @override
  String get rtDeleteRoutineBody => 'このルーティンで行ったワークアウトは履歴に残ります。';

  @override
  String get rtRoutineNotFound => 'このルーティンはもうありません。';

  @override
  String rtLastTrained(String date) {
    return '前回：$date';
  }

  @override
  String get rtAddToRoutines => '自分のルーティンに追加';

  @override
  String get rtAddToPrograms => '自分のプログラムに追加';

  @override
  String rtRoutineAdded(String name) {
    return '「$name」をルーティンに追加しました';
  }

  @override
  String rtProgramStarted(String name) {
    return '「$name」があなたのプログラムになりました';
  }

  @override
  String rtDayCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count日',
    );
    return '$_temp0';
  }

  @override
  String get rtStartEmptyWorkout => '空のワークアウトを開始';

  @override
  String get rtTodayTitle => 'トレーニングを始めますか？';

  @override
  String get rtMyRoutines => '自分のルーティン';

  @override
  String get rtAllRoutines => 'すべてのルーティン';

  @override
  String get rtWorkoutInProgress => 'ワークアウト実施中';

  @override
  String get rtOtherWorkout => '別のワークアウト';

  @override
  String get rtOtherWorkoutBody => '今日は別の内容でトレーニング。プログラムの進み具合は変わりません。';

  @override
  String get rtOpenWorkoutTitle => 'ワークアウトが進行中です';

  @override
  String rtOpenWorkoutBody(String name) {
    return '「$name」がまだ終わっていません。';
  }

  @override
  String get rtFinishAndStartNew => '終了して新しく始める';

  @override
  String get rtContinueWorkout => 'ワークアウトを続ける';

  @override
  String get leaveWorkoutTitle => 'このワークアウトから離れますか？';

  @override
  String get leaveWorkoutBody => '終了または破棄するまで続きます。';

  @override
  String get keepWorkoutRunning => 'ワークアウトを続行したままにする';

  @override
  String get workoutInProgressResume => '再開';

  @override
  String get workoutPausedBarTitle => 'ワークアウトを一時停止中';

  @override
  String get workoutPausedBarOpen => '開く';

  @override
  String get workoutInProgressBarHint => '進行中のワークアウトを開く';

  @override
  String rtPausedBodyPlain(String day) {
    return '位置は保存されています。戻ったら次は「$day」です。';
  }

  @override
  String get editProgramTitle => 'プログラムを編集';

  @override
  String get editDayTitle => '日を編集';

  @override
  String get editEdit => '編集';

  @override
  String get editClose => '閉じる';

  @override
  String get editDone => '完了';

  @override
  String get editAdd => '追加';

  @override
  String get editCreate => '作成';

  @override
  String get editSaved => 'プログラムを保存しました';

  @override
  String get editFewer => '減らす';

  @override
  String get editMore => '増やす';

  @override
  String get editDragHandle => 'ドラッグで並べ替え';

  @override
  String get editDuplicate => '複製';

  @override
  String editCopyName(String name) {
    return '$name（コピー）';
  }

  @override
  String get editDiscard => '破棄';

  @override
  String get editDiscardTitle => '変更を破棄しますか？';

  @override
  String get editDiscardBody => 'ここでの変更はまだ保存されていません。';

  @override
  String get unsavedTitle => '変更を保存しますか？';

  @override
  String get unsavedKeepEditing => '編集を続ける';

  @override
  String get editCannotSave => 'まだ保存できません。プログラムと各日の名前を確認してください。';

  @override
  String get editNameRequired => '名前を入力してください。';

  @override
  String get editProblemProgramName => 'プログラムに名前が必要です';

  @override
  String get editProblemDayName => 'すべての日に名前が必要です';

  @override
  String get editProblemNoDays => '1日以上追加してください';

  @override
  String get editDayName => '日の名前';

  @override
  String get editExtraSets => 'セットの追加OK';

  @override
  String get editDayHint => 'タップでセット · 長押しかドラッグで並べ替え · スワイプで削除';

  @override
  String get editDayEmptyTitle => '種目はまだありません';

  @override
  String get editDayEmptyBody => '種目を追加するまでは休養日になります。';

  @override
  String get editAddExercise => '種目を追加';

  @override
  String get editExerciseOptions => '種目のオプション';

  @override
  String get editSets => 'セットを編集';

  @override
  String get editReplaceExercise => '種目を入れ替え';

  @override
  String get editSupersetWithNext => '次の種目とスーパーセットにする';

  @override
  String get editLeaveSuperset => 'スーパーセットから外す';

  @override
  String get editSupersetOptions => 'スーパーセットのオプション';

  @override
  String get editSupersetAdd => 'スーパーセットに種目を追加';

  @override
  String get editSupersetUnlink => 'リンクを解除';

  @override
  String get editSupersetRemove => 'スーパーセットを解除';

  @override
  String get editSupersetRemoved => 'スーパーセットを解除しました。';

  @override
  String get editSupersetHelp => '各種目を1セットずつ続けて行うと1ラウンド。その後に休憩します。';

  @override
  String get editRounds => 'ラウンド数';

  @override
  String get editRoundRest => '各ラウンド後の休憩';

  @override
  String editRoundNumber(int number) {
    return 'ラウンド$number';
  }

  @override
  String get editAddRound => 'ラウンドを追加';

  @override
  String get editRemoveRound => 'ラウンドを削除';

  @override
  String editSupersetRounds(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countラウンド',
    );
    return '$_temp0';
  }

  @override
  String editSupersetRest(String rest) {
    return '各ラウンド後に$rest休憩';
  }

  @override
  String get editRemoveExercise => '削除';

  @override
  String editExerciseRemoved(String name) {
    return '「$name」を削除しました';
  }

  @override
  String get editWarmups => 'ウォームアップセット';

  @override
  String get editAllSets => '全セット';

  @override
  String get editAddSet => 'セットを追加';

  @override
  String get editRemoveSet => 'セットを削除';

  @override
  String get editRepsHint => 'レップ数（例：8-12）';

  @override
  String get editTimeHint => '時間（例：30秒）';

  @override
  String get editTextHint => '目標';

  @override
  String get editRirTooltip => '強度の目標（RIR）';

  @override
  String get editRirNone => 'RIRなし';

  @override
  String get editRirNoneLong => 'RIRの目標なし';

  @override
  String get editRirFailure => 'RIR 0 · 限界まで';

  @override
  String get editRestTooltip => 'セット後の休憩';

  @override
  String get editRestNone => '休憩の設定なし';

  @override
  String get editIntensityHint => '最後のメインセットの後に追加：ドロップセット、パーシャル、マイオレップ、ホールド。';

  @override
  String get editFieldTarget => '目標';

  @override
  String get editPercentAdd => '1RMの％で重量を設定';

  @override
  String get editPercentField => '1RMの％';

  @override
  String get editPercentHint => '75-80';

  @override
  String get editPercentMaxOf => '1RMの基準種目';

  @override
  String get editPercentMaxAnother => '別の種目';

  @override
  String editPercentMaxKnown(String weight) {
    return '直近4か月から≈$weight';
  }

  @override
  String get editPercentMaxUnknown => 'まだ不明：12回以下のセットが最近ありません';

  @override
  String get editPercentMaxBodyweight => '自重種目：重量は計算されません';

  @override
  String get editFieldLoad => '負荷';

  @override
  String get editFieldLoadHint => '-25%';

  @override
  String get editFieldRange => '可動域';

  @override
  String get editFieldRangeHint => '例：ストレッチ側の半分';

  @override
  String get editFieldSeconds => '秒';

  @override
  String get editFieldPosition => 'ポジション';

  @override
  String get editFieldPositionHint => '例：ストレッチ';

  @override
  String get editFieldTechnique => 'テクニック';

  @override
  String get editFieldTechniqueHint => '例：レストポーズ';

  @override
  String get editNotes => 'メモ';

  @override
  String get editRestNote => '休憩の説明';

  @override
  String get editRestNoteHint => '例：2〜3分';

  @override
  String get editSlotNote => 'この種目のメモ';

  @override
  String get editSlotNoteHint => 'この日のこの種目で意識すること';

  @override
  String get editReachTitle => 'この変更をどの週に適用しますか？';

  @override
  String editReachThisWeek(int week) {
    return '第$week週だけ';
  }

  @override
  String get editReachThisWeekHint => '他の週はそのままです。';

  @override
  String editReachFromThisWeek(int week) {
    return '第$week週以降';
  }

  @override
  String editReachFromThisWeekHint(int week, int last) {
    return '第$week〜$last週。それより前の週はそのままです。';
  }

  @override
  String get editReachEveryWeek => '毎週';

  @override
  String editReachEveryWeekHint(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '全$count週（トレーニング済みの週も含む）。',
      one: 'プログラム全体。',
    );
    return '$_temp0';
  }

  @override
  String get editReachCycleNote => '新しいサイクルでは、ここで設定したとおりにプログラムを週ごとに繰り返します。';

  @override
  String get editProgramName => 'プログラム名';

  @override
  String get editProgramNameHint => '例：上半身 / 下半身';

  @override
  String get editProgramSummary => '概要';

  @override
  String get editProgramSummaryHint => 'プログラムについて1〜2行で';

  @override
  String get editProgramDescription => '説明';

  @override
  String get editProgramDescriptionHint => '進め方と重量の伸ばし方';

  @override
  String get editDays => '日';

  @override
  String editDaysOfWeek(int week) {
    return '第$week週の日です。タップすると種目が開きます。';
  }

  @override
  String get editNoDays => '日がまだありません。最初の日を追加してください。';

  @override
  String get editAddDay => '日を追加';

  @override
  String get editDayOptions => '日のオプション';

  @override
  String get editDayExercises => '種目を編集';

  @override
  String get editDayKept => 'この日にはワークアウトの記録があるため残ります。種目をすべて外すと休養日になります。';

  @override
  String get editRemoveDay => '日を削除';

  @override
  String editDayRemoved(String name) {
    return '「$name」を削除しました';
  }

  @override
  String get editPickWeek => '別の週を表示';

  @override
  String get editPlanByWeeks => '週ごとに計画';

  @override
  String get editPlanByWeeksBody =>
      'ブロック、ディロード、漸進など、週ごとに変わるプラン向けです。週がない場合は、ルーティンの集まりになります。';

  @override
  String get editAddWeeks => '週を追加';

  @override
  String get editAddWeek => '週を追加';

  @override
  String get editWeeksCount => '週';

  @override
  String get editDaysCount => '日';

  @override
  String get editBlockName => 'ブロック名';

  @override
  String get editBlockNameHint => '例：基礎、ディロード';

  @override
  String editWholeBlock(int first, int last) {
    return 'ブロック全体の名前を変更（第$first〜$last週）';
  }

  @override
  String get editWeekNote => '週のメモ';

  @override
  String get editWeekNoteHint => 'この週のねらい';

  @override
  String get editRemoveWeek => '週を削除';

  @override
  String get editWeekLocked => 'このサイクルでトレーニング済みの週は動かせません。記録が正しい週に残るようにするためです。';

  @override
  String editWeekDuplicated(int week, int copy) {
    return '第$week週を第$copy週としてコピーしました';
  }

  @override
  String editWeekRemoved(int week) {
    return '第$week週を削除しました';
  }

  @override
  String get editNoSchedule => '曜日は固定なし：いつトレーニングしても、順番どおりに進みます。';

  @override
  String get editSetSchedule => '曜日を決める';

  @override
  String get editRemoveSchedule => 'スケジュールを削除';

  @override
  String editScheduleDay(String weekday) {
    return '$weekdayの内容';
  }

  @override
  String get editReset => 'インポート時の状態に戻す';

  @override
  String get editResetTitle => 'プログラムをリセットしますか？';

  @override
  String get editResetBody => 'プランはインポート時の状態に戻ります。記録は残ります。保存するまでは反映されません。';

  @override
  String get editResetConfirm => 'リセット';

  @override
  String get editNewProgram => '新しいプログラム';

  @override
  String get dayPlanned => '予定';

  @override
  String exerciseCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count種目',
    );
    return '$_temp0';
  }

  @override
  String aboutMinutes(int minutes) {
    return '≈ $minutes分';
  }

  @override
  String restSeconds(int seconds) {
    return '$seconds秒';
  }

  @override
  String restMinutes(String minutes) {
    return '$minutes分';
  }

  @override
  String durationMinutes(int minutes) {
    return '$minutes分';
  }

  @override
  String durationHours(int hours, String minutes) {
    return '$hours時間$minutes分';
  }

  @override
  String get warmupEmptyBar => 'バーのみ';

  @override
  String get intensityLight => '軽い';

  @override
  String get intensityModerate => '中程度';

  @override
  String get intensityHeavy => '重い';

  @override
  String tempoLabel(String tempo) {
    return 'テンポ $tempo';
  }

  @override
  String get extraSetsAllowed => 'セットの追加OK';

  @override
  String planRest(String rest) {
    return '休憩 $rest';
  }

  @override
  String get viewPlan => 'プランを見る';

  @override
  String pausedSince(String date) {
    return '$dateから';
  }

  @override
  String pausedBody(String unit, String day, int week) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'サイクル$week',
      'other': '第$week週',
    });
    return '位置は保存されています。戻ったら次は$_temp0の「$day」です。';
  }

  @override
  String pausedBodyDone(String unit) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'この周',
      'other': 'このサイクル',
    });
    return '$_temp0は完了しました。次を始めるにはプログラムを再開してください。';
  }

  @override
  String get resumeProgram => 'プログラムを再開';

  @override
  String cycleLabel(String unit, int cycle) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': '$cycle周目',
      'other': 'サイクル$cycle',
    });
    return '$_temp0';
  }

  @override
  String cycleDoneSummary(String unit, int done, int total) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': '周',
      'other': 'サイクル',
    });
    return '$total回中$done回のワークアウトを完了。次の$_temp0を始めるとプログラムをもう一度行えます。今回の記録は履歴に残ります。';
  }

  @override
  String startCycle(String unit, int cycle) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': '$cycle周目',
      'other': 'サイクル$cycle',
    });
    return '$_temp0を開始';
  }

  @override
  String lookBack(String unit) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'この周',
      'other': 'このサイクル',
    });
    return '$_temp0を振り返る';
  }

  @override
  String get planOfTheDay => 'この日のプラン';

  @override
  String moreExercises(int count) {
    return 'ほか$count件';
  }

  @override
  String get thisWeek => '今週';

  @override
  String workoutsOf(int done, int total) {
    return '$done/$total';
  }

  @override
  String dayNumber(int number) {
    return '$number日目';
  }

  @override
  String weekNote(String unit, int week) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'サイクル$week',
      'other': '第$week週',
    });
    return '$_temp0のメモ';
  }

  @override
  String get lastWorkout => '前回のワークアウト';

  @override
  String get dayToday => '今日';

  @override
  String get dayYesterday => '昨日';

  @override
  String daysAgo(int days) {
    return '$days日前';
  }

  @override
  String programAdded(String program) {
    return '「$program」をプログラムに追加しました';
  }

  @override
  String get obSkipSetup => '設定をスキップ';

  @override
  String get obSkip => 'スキップ';

  @override
  String get obBack => '戻る';

  @override
  String get obContinue => '続ける';

  @override
  String obProgress(int step, int total) {
    return 'ステップ$step/$total';
  }

  @override
  String get obWelcomeTitle => 'Sore Todayへようこそ';

  @override
  String get obWelcomeBody => 'トレーニングをすべてひとつに。できることはこちら：';

  @override
  String get obWelcomeProgram => 'プログラムに沿って進める';

  @override
  String get obWelcomeProgramHint => 'セット数、レップ数、強度を週ごとに計画済み。';

  @override
  String get obWelcomeRoutines => '自分のルーティンを作る';

  @override
  String get obWelcomeRoutinesHint => 'お気に入りのワークアウトを保存して、ワンタップで開始。';

  @override
  String get obWelcomeSmart => 'スマートワークアウトを使う';

  @override
  String get obWelcomeSmartHint => '今いるジムと、回復した筋肉に合わせて作ります。';

  @override
  String get obWelcomeProgress => '成長を記録する';

  @override
  String get obWelcomeProgressHint => 'すべてのセットと自己ベスト、強くなっていく過程を。';

  @override
  String get obWelcomeStart => '設定を始める';

  @override
  String get obWelcomeTime => '1分ほどで終わります。あとからすべて変更できます。';

  @override
  String get obGoalTitle => '一番の目標は何ですか？';

  @override
  String get obGoalHint => '合ったプログラムとワークアウトを提案するために使います。';

  @override
  String get obGoalLoseFat => '脂肪を落とす';

  @override
  String get obGoalLoseFatHint => '定期的にトレーニングし、筋力を保ちながら絞ります。';

  @override
  String get obGoalGeneral => '全体的な体力づくり';

  @override
  String get obGoalGeneralHint => '体力をつけ、よく動き、健康を保ちます。';

  @override
  String get obGoalMuscle => '筋肉をつける';

  @override
  String get obGoalMuscleHint => '十分なトレーニングボリュームで筋肉を育てます。';

  @override
  String get obGoalStrength => '強くなる';

  @override
  String get obGoalStrengthHint => '主要リフトでより重い重量を挙げます。';

  @override
  String get obExpTitle => '筋トレ歴はどのくらいですか？';

  @override
  String get obExpHint => 'ちょうどよいレベルから提案するために使います。';

  @override
  String get obExpBeginner => '始めたばかり';

  @override
  String get obExpBeginnerHint => '1年未満、または今日から。';

  @override
  String get obExpIntermediate => 'しばらく続けている';

  @override
  String get obExpIntermediateHint => '定期的なトレーニング歴1〜3年。';

  @override
  String get obExpAdvanced => '長年続けている';

  @override
  String get obExpAdvancedHint => '3年以上で、自分の重量を把握している。';

  @override
  String get obDaysTitle => '週に何日トレーニングできますか？';

  @override
  String get obDaysHint => '無理のない日数で。完璧なプランより、続けることが大切です。';

  @override
  String obDaysCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '週$count日',
    );
    return '$_temp0';
  }

  @override
  String get obDays2Hint => '全身を週2回';

  @override
  String get obDays3Hint => '始めるなら定番';

  @override
  String get obDays4Hint => '上半身と下半身を各2回';

  @override
  String get obDays5Hint => '各部位にもっと時間を';

  @override
  String get obDays6Hint => '本気で取り組む人向け';

  @override
  String get obPlaceTitle => 'どこでトレーニングしますか？';

  @override
  String get obPlaceHint => 'ジムを設定し、そこでできる種目だけを表示します。';

  @override
  String get obPlaceCommercial => '一般的なジム';

  @override
  String get obPlaceCommercialHint => 'バーベル、マシン、ケーブル、ダンベル。';

  @override
  String get obPlaceHome => 'ホームジム';

  @override
  String get obPlaceHomeHint => 'ダンベル、ベンチ、バンド、懸垂バー。';

  @override
  String get obPlaceHotel => 'ホテルや旅行先';

  @override
  String get obPlaceHotelHint => 'ダンベルとベンチがある小さなジム。';

  @override
  String get obPlaceBodyweight => '自重のみ';

  @override
  String get obPlaceBodyweightHint => '器具はいっさい使いません。';

  @override
  String get obPlaceFooter => '器具は「設定」→「ジム」でいつでも変更できます。';

  @override
  String get obGymNameCommercial => 'マイジム';

  @override
  String get obGymNameHome => 'ホームジム';

  @override
  String get obGymNameHotel => 'ホテルのジム';

  @override
  String get obGymNameBodyweight => '自重';

  @override
  String get obHistoryTitle => '履歴を引き継ぐ';

  @override
  String get obHistoryHint => '他のアプリから移りますか？ワークアウトを取り込めば、自己ベストと成長の記録も引き継げます。';

  @override
  String get srcHevyHow =>
      'HevyでProfile → Settings → Export & Import Data → Export Workoutsを開き、CSVファイルを「ファイル」に保存します。';

  @override
  String get srcStrongHow =>
      'StrongでProfile → Settings → Export Strong Dataを開き、CSVファイルを「ファイル」に保存します。';

  @override
  String get srcFitNotesHow =>
      'FitNotesでSettings → Spreadsheet Exportを開き、ワークアウトをCSVで書き出して「ファイル」に保存します。';

  @override
  String get srcFitbodHow =>
      'FitbodでSettings → Export Workout Dataを開き、CSVファイルを「ファイル」に保存します。';

  @override
  String get srcSoreToday => 'SoreToday（旧アプリ）';

  @override
  String get srcSoreTodayHow =>
      '旧SoreTodayアプリでSettings → Export progressを開き、ファイルを保存します。プログラム、記録、メモが引き継がれます。';

  @override
  String get srcSoreTodayCsvHow =>
      'Sore Todayで「設定」→「CSVを書き出す」を開き、ファイルを保存します。workouts.csvを選んでください（.zipの場合は先に解凍）。';

  @override
  String get srcChooseFile => '書き出しファイルを選ぶ';

  @override
  String get srcFresh => '新しく始める';

  @override
  String get srcFreshHint => '引き継ぎなし。最初のワークアウトから記録が始まります。';

  @override
  String srcImportedTitle(String app) {
    return '$appからインポート';
  }

  @override
  String srcImportedWorkouts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ワークアウト$count回',
    );
    return '$_temp0';
  }

  @override
  String srcImportedExercises(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '新しい種目$count件',
    );
    return '$_temp0';
  }

  @override
  String srcImportedSets(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countセット',
    );
    return '$_temp0';
  }

  @override
  String get srcScreenTitle => '他のアプリからインポート';

  @override
  String get srcScreenHint => 'ワークアウトが入っているアプリを選んでください。内容を確認するまで何も保存されません。';

  @override
  String get obStartTitle => 'どのように始めますか？';

  @override
  String get obStartHint => '1つ選んでください。ほかの方法も「今日」からすぐ使えます。';

  @override
  String get obStartProgram => '既製のプログラムで始める';

  @override
  String get obStartProgramHint => '実績のあるプランを選べば、毎日の内容をアプリが案内します。';

  @override
  String get obStartSmart => 'スマートワークアウトを使う';

  @override
  String get obStartSmartHint => 'ジム、目標、回復状況から毎日新しいワークアウトを作ります。';

  @override
  String get obStartRoutine => '自分のルーティンを作る';

  @override
  String get obStartRoutineHint => '種目を選んでルーティンとして保存します。';

  @override
  String get obStartWorkout => 'すぐにワークアウトを始める';

  @override
  String get obStartWorkoutHint => '空の状態から始めて、進めながら種目を追加します。';

  @override
  String get todayMorning => 'おはようございます';

  @override
  String get todayAfternoon => 'こんにちは';

  @override
  String get todayEvening => 'こんばんは';

  @override
  String get todayStatusNew => '最初のワークアウトを始めましょう。';

  @override
  String get todayStatusDone => '今日もお疲れさまでした。ゆっくり休みましょう。';

  @override
  String get todayStartTitle => 'ワークアウトを始める';

  @override
  String get todayStartBody => '空の状態から始めて種目を追加するか、下のルーティンから始めましょう。';

  @override
  String get gsTitle => 'はじめに';

  @override
  String gsProgress(int done, int total) {
    return '$total件中$done件完了';
  }

  @override
  String get gsHide => '隠す';

  @override
  String get gsGym => 'ジムを設定';

  @override
  String get gsGymHint => 'そこでできる種目だけを表示します。';

  @override
  String get gsPlan => 'プログラムを選ぶか、ルーティンを作る';

  @override
  String get gsPlanHint => 'ワンタップで始められるプランを用意しましょう。';

  @override
  String get gsImport => '履歴をインポート';

  @override
  String get gsImportHint => 'Hevy、Strong、FitNotes、Fitbod、SoreTodayから。';

  @override
  String get gsWorkout => '最初のワークアウトを記録';

  @override
  String get gsWorkoutHint => '今すぐ始めて、進めながら種目を追加。';

  @override
  String get gsDone => '完了';

  @override
  String get rtEmptyTitle => 'ルーティンとは？';

  @override
  String get rtEmptyBody => '保存しておくワークアウトです。種目とセットをまとめ、ワンタップで始められます。';

  @override
  String get rtCreateRoutine => 'ルーティンを作成';

  @override
  String get settingsSetupAgain => '設定をもう一度行う';

  @override
  String get settingsSetupAgainHint => '初回と同じく、目標、ジム、履歴を設定します。';

  @override
  String get dayNotFound => 'この日はプログラムに含まれていません。';

  @override
  String get restDayBody => '休養日です。トレーニングはありません。回復もプランのうちです。';

  @override
  String finishedOn(String date) {
    return '$dateに完了';
  }

  @override
  String startedOn(String date) {
    return '$dateに開始';
  }

  @override
  String setsLoggedTotal(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countセットを記録',
    );
    return '$_temp0';
  }

  @override
  String get viewInHistory => '履歴で見る';

  @override
  String setsLogged(int logged, int planned) {
    return '$logged/$plannedセット';
  }

  @override
  String supersetLabel(String group) {
    return 'スーパーセット$group';
  }

  @override
  String get workingSets => 'メインセット';

  @override
  String get intensitySets => '追い込みセット';

  @override
  String get trainThisNext => 'この日を次に行う';

  @override
  String get resumeToTrainTitle => 'プログラムは一時停止中です';

  @override
  String get resumeToTrainBody => 'このワークアウトを始めると、プログラムが再開します。';

  @override
  String get resumeAndStart => '再開して始める';

  @override
  String get actionCancel => 'キャンセル';

  @override
  String get aboutProgram => 'プログラムについて';

  @override
  String get aboutRoutines => 'ルーティンについて';

  @override
  String programVersion(String version) {
    return 'v$version';
  }

  @override
  String cycleProgress(String unit) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'この周',
      'other': 'サイクル',
    });
    return '$_temp0の進み具合';
  }

  @override
  String get intensityTechniques => '追い込みテクニック';

  @override
  String get weeklySchedule => '週間スケジュール';

  @override
  String weeksTitle(String unit) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'サイクル',
      'other': '週',
    });
    return '$_temp0';
  }

  @override
  String get currentWeek => '現在';

  @override
  String get manageProgram => 'プログラムの管理';

  @override
  String get pauseProgram => 'プログラムを一時停止';

  @override
  String get pauseProgramHint => '休むときや、プログラム以外のトレーニングをするときに。位置は保存されます。';

  @override
  String get resumeProgramHint => '一時停止したところから続けます。';

  @override
  String startCycleHint(String unit) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'サイクル1',
      'other': '第1週',
    });
    String _temp1 = intl.Intl.selectLogic(unit, {
      'cycle': 'この周',
      'other': 'このサイクル',
    });
    return '$_temp0からプログラムをもう一度行います。$_temp1は履歴に残ります。';
  }

  @override
  String restartCycle(String unit, int cycle) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': '$cycle周目',
      'other': 'サイクル$cycle',
    });
    return '$_temp0をやり直す';
  }

  @override
  String restartCycleHint(String unit, int count) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'この周',
      'other': 'このサイクル',
    });
    String _temp1 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$_temp0のワークアウト$count回を削除して、最初からやり直します。',
    );
    return '$_temp1';
  }

  @override
  String restartCycleNothing(String unit) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'この周',
      'other': 'このサイクル',
    });
    return '$_temp0にはまだ記録がありません。';
  }

  @override
  String get programLibrary => 'プログラム';

  @override
  String get programLibraryHint => '別のプログラムに切り替えるか、インポートします。';

  @override
  String nextCycleTitle(String unit, int cycle) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': '$cycle周目',
      'other': 'サイクル$cycle',
    });
    return '$_temp0を開始しますか？';
  }

  @override
  String nextCycleBody(String unit, int cycle) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'サイクル1',
      'other': '第1週',
    });
    String _temp1 = intl.Intl.selectLogic(unit, {
      'cycle': '$cycle周目',
      'other': 'サイクル$cycle',
    });
    return 'プログラムは$_temp0からもう一度始まります。$_temp1の記録はすべて履歴に残ります。';
  }

  @override
  String get nextCycleConfirm => '開始';

  @override
  String restartCycleTitle(String unit, int cycle) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': '$cycle周目',
      'other': 'サイクル$cycle',
    });
    return '$_temp0をやり直しますか？';
  }

  @override
  String restartCycleBody(String unit, int count) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'この周',
      'other': 'このサイクル',
    });
    String _temp1 = intl.Intl.selectLogic(unit, {
      'cycle': '周',
      'other': 'サイクル',
    });
    String _temp2 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$_temp0のワークアウト$count回と、記録したすべてのセットが削除されます。ほかの$_temp1とメモは残ります。この操作は取り消せません。',
    );
    return '$_temp2';
  }

  @override
  String get restartCycleConfirm => '削除してやり直す';

  @override
  String get noProgramTitle => 'プログラムはまだありません';

  @override
  String get noProgramBody =>
      'プログラムはトレーニングを週ごとに計画します。どの日に、どの種目を、何セット、どのくらいの強度で行うか。既製のものを選べば、毎日の内容をアプリが案内します。';

  @override
  String get noProgramBrowse => 'プログラムを探す';

  @override
  String get importProgram => 'ファイルからインポート';

  @override
  String get libraryEmpty =>
      'このデバイスにはまだプログラムがありません。プログラムファイルかSoreTodayの書き出しファイルをインポートしてください。';

  @override
  String get importNotAProgram => 'このファイルはプログラムでもSoreTodayの書き出しファイルでもありません。';

  @override
  String get programActive => '実行中';

  @override
  String get programOptions => 'プログラムのオプション';

  @override
  String get useProgram => 'このプログラムを使う';

  @override
  String get deleteProgram => 'プログラムを削除';

  @override
  String switchProgramTitle(String program) {
    return '「$program」に切り替えますか？';
  }

  @override
  String switchProgramBody(String current) {
    return '「$current」のサイクルと記録は残るので、いつでも戻せます。';
  }

  @override
  String get switchProgramBodyFirst => 'このプログラムに沿ってトレーニングします。';

  @override
  String get switchProgramConfirm => '切り替える';

  @override
  String deleteProgramTitle(String program) {
    return '「$program」を削除しますか？';
  }

  @override
  String get deleteProgramBody => 'プログラムはこのデバイスから削除されます。';

  @override
  String deleteProgramBodyLogged(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'プログラムと、プランに加えた変更が削除されます。このプログラムで行ったワークアウト$count回は履歴に残ります。',
    );
    return '$_temp0';
  }

  @override
  String get deleteProgramConfirm => '削除';

  @override
  String weekCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count週',
    );
    return '$_temp0';
  }

  @override
  String cycleCount(int count, int days) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$days日サイクル×$count',
    );
    return '$_temp0';
  }

  @override
  String trainingDayCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'トレーニング日$count日',
    );
    return '$_temp0';
  }

  @override
  String trainingDayRange(int fewest, int most) {
    return 'トレーニング日$fewest〜$most日';
  }

  @override
  String workoutCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ワークアウト$count回',
    );
    return '$_temp0';
  }

  @override
  String runPosition(int cycle, int week, int weeks) {
    return 'サイクル$cycle · 第$week週（全$weeks週）';
  }

  @override
  String weekTitle(int week) {
    return '第$week週';
  }

  @override
  String get programPaused => 'プログラム一時停止中';

  @override
  String get restDay => '休養日';

  @override
  String get startWorkout => 'ワークアウトを開始';

  @override
  String get continueWorkout => 'ワークアウトを続ける';

  @override
  String get openWorkout => 'ワークアウトを開く';

  @override
  String get upNext => '次';

  @override
  String get dayDone => '完了';

  @override
  String get dayInProgress => '進行中';

  @override
  String cycleDoneTitle(String unit) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'この周',
      'other': 'サイクル',
    });
    return '$_temp0完了';
  }

  @override
  String get importing => 'インポート中…';

  @override
  String get importNotAnExport => 'このファイルはSoreTodayの書き出しファイルではありません。';

  @override
  String get importFailed => 'インポートできませんでした。何も変更されていません。';

  @override
  String importDone(String program, int workouts, int sets, int notes) {
    return '「$program」をインポートしました：ワークアウト$workouts回、$setsセット、メモ$notes件';
  }

  @override
  String get loadFailed => 'データの読み込み中に問題が発生しました。';

  @override
  String get retry => '再試行';

  @override
  String get plateChangeSettings => 'バーとプレートを変更';

  @override
  String get settingsDataResultRoutines => 'ルーティン';

  @override
  String get settingsDataResultGyms => 'ジム';

  @override
  String warmupCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ウォームアップ$countセット',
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
      other: '$countセット',
    );
    return '$_temp0';
  }

  @override
  String rirTarget(String rir) {
    return 'RIR $rir';
  }

  @override
  String get setTypeWarmup => 'ウォームアップ';

  @override
  String get setTypeDrop => 'ドロップセット';

  @override
  String get setTypePartial => 'パーシャル';

  @override
  String get setTypeHold => 'ホールド';

  @override
  String get setTypeMyoRep => 'マイオレップ';

  @override
  String get setTypeExtension => '延長セット';

  @override
  String ruleTipUp(String step, int reps) {
    return '+$step：全セット$reps回達成';
  }

  @override
  String ruleTipDoubleUp(String step, int reps) {
    return '+$step：最後のセット$reps回';
  }

  @override
  String get ruleTipClimb => '同じ重量で1回多く';

  @override
  String ruleTipHold(int misses, int limit) {
    return 'レップ不足、もう一度（$limit回中$misses回）';
  }

  @override
  String ruleTipReset(int misses) {
    String _temp0 = intl.Intl.pluralLogic(
      misses,
      locale: localeName,
      other: '−10 %に戻す：$misses回連続で未達',
      one: '−10 %に戻す：レップ不足',
    );
    return '$_temp0';
  }

  @override
  String ruleTipRepsUp(int reps) {
    return '+1回：全セット$reps回達成';
  }

  @override
  String ruleTipRepsHold(int reps) {
    return 'もう一度、全セット$reps回まで';
  }

  @override
  String ruleTipTimeUp(int seconds) {
    return '+$seconds秒：全セット保持できました';
  }

  @override
  String get ruleTipTimeHold => '短いセットがあったので、もう一度';

  @override
  String ruleTipTimeReset(int misses) {
    return '−10 %に戻す：$misses回連続で時間不足';
  }

  @override
  String ruleRepsTarget(int reps) {
    return '$reps回';
  }

  @override
  String get ruleLabel => '漸進';

  @override
  String get ruleSheetTitle => '漸進ルール';

  @override
  String get ruleRoutineHint => 'ここの全種目に適用。種目ごとに個別のルールも設定できます。';

  @override
  String get ruleNone => 'クラシックなヒント';

  @override
  String get ruleNoneHelp =>
      '全セットにヒントを表示。SoreTodayと同じく、ベストセットから次の重量とレップ数を提案します。';

  @override
  String get ruleLinear => 'リニア';

  @override
  String get ruleLinearHelp => '全セットで目標達成：次回は1段階重く。';

  @override
  String get ruleDouble => 'ダブルプログレッション';

  @override
  String get ruleDoubleHelp => 'レップ範囲の上限まで伸ばしたら、重量を上げて下限から再開。';

  @override
  String get ruleGreyskull => 'Greyskull LP';

  @override
  String get ruleGreyskullHelp => '最後のセットは限界まで。10回以上なら2段階アップ、未達なら−10 %。';

  @override
  String get ruleTime => '時間を延ばす';

  @override
  String get ruleTimeHelp => '全セット時間いっぱい保持：次回は5秒長く。';

  @override
  String ruleInheritRoutine(String rule) {
    return 'ルーティンと同じ：$rule';
  }

  @override
  String ruleInheritDay(String rule) {
    return 'この日と同じ：$rule';
  }

  @override
  String get ruleInheritHelp => '全種目に設定したルールに従います。';

  @override
  String get ormTitle => '推定1RM';

  @override
  String ormFrom(String weight, int reps, String date) {
    return '$weight × $repsから · $date';
  }

  @override
  String get ormNone => '12回以下のセットがまだありません。';

  @override
  String get ormCap => '12回を超えると推定しません。';

  @override
  String get ormCalculator => '計算機';

  @override
  String ormWeight(String unit) {
    return '重量（$unit）';
  }

  @override
  String get ormReps => 'レップ';

  @override
  String ormResult(String weight) {
    return '1RM ≈ $weight';
  }

  @override
  String get ormTable => '1〜12回の重量';

  @override
  String ormRepsShort(int reps) {
    return '$reps回';
  }

  @override
  String get tipApply => 'この提案を使う';

  @override
  String tipWarmup(int percent) {
    return 'メイン重量の$percent%';
  }

  @override
  String get tipWarmupHistory => '前回のウォームアップ';

  @override
  String get tipWarmupHistoryScaled => '前回のウォームアップを今日の重量に調整';

  @override
  String get tipWarmupAdjusted => 'ウォームアップに合わせて';

  @override
  String get tipHistoryIncrease => '前回は上限達成';

  @override
  String get tipHistoryDecrease => '前回は範囲未満';

  @override
  String tipAimHigher(int reps) {
    String _temp0 = intl.Intl.pluralLogic(
      reps,
      locale: localeName,
      other: '$reps回より多く',
    );
    return '$_temp0';
  }

  @override
  String get tipSynced => '全セット同じ';

  @override
  String get tipSessionIncrease => '前のセットが軽かった';

  @override
  String get tipSessionTopHit => '前のセットで上限達成';

  @override
  String get tipSessionCarry => '前のセットと同じ';

  @override
  String get tipSessionDecrease => '前のセットが届かなかった';

  @override
  String get tipWarmupIncrease => '今日のウォームアップは好調';

  @override
  String get tipWarmupDecrease => '今日のウォームアップは軽め';

  @override
  String get tipWarmupBased => '今日のウォームアップから';

  @override
  String tipDeload(int percent) {
    return 'ディロード、普段の$percent%';
  }

  @override
  String get tipReadinessHold => 'コンディションに合わせて維持';

  @override
  String get tipReadinessLighter => '今日は軽め';

  @override
  String tipPercent(String percent, String max) {
    return '最大重量$maxの$percent%';
  }

  @override
  String percentShare(String percent) {
    return '$percent%';
  }

  @override
  String percentOfMax(String percent) {
    return '1RMの$percent%';
  }

  @override
  String percentOfExercise(String percent, String exercise) {
    return '「$exercise」の$percent%';
  }

  @override
  String get tipAfterBreak => '休み明け';

  @override
  String tipDerived(int percent) {
    return 'メインセットの$percent%';
  }

  @override
  String get tipDerivedSame => 'メインセットと同じ';

  @override
  String tipDeloadBanner(String rir) {
    return 'ディロード · RIR $rir以上。今日は軽めに。';
  }

  @override
  String tipBreakBanner(int days) {
    return '前回のワークアウトから$days日。まだ重量は上げないでください。';
  }

  @override
  String get tipReferenceUse => '新しい基準にする';

  @override
  String get tipReferenceUndo => '新しい基準 · 取り消す';

  @override
  String get tipReferenceTitle => '今日を新しい基準にしますか？';

  @override
  String tipReferenceBody(String exercise) {
    return '「$exercise」のヒントは今日のワークアウト以降をもとに計算します。過去の結果は履歴に残ります。';
  }

  @override
  String get tipReferenceConfirm => '使う';

  @override
  String get weeklyProgressTitle => '先週との比較';

  @override
  String weeklyProgressBody(
    int previousWeek,
    String previousWeight,
    int week,
    String weight,
    String change,
  ) {
    return '最後のメインセット、同じ日：\n第$previousWeek週：$previousWeight\n第$week週：$weight\n変化：$change';
  }

  @override
  String get refTitle => '成長の基準';

  @override
  String get refAll => 'すべてのワークアウトが、ヒントと空のセットに表示される値に使われます。';

  @override
  String refFrom(String date) {
    return '$dateのワークアウトから数えます。それ以前はヒントと空のセットの値には使われませんが、履歴には残ります。';
  }

  @override
  String get refClear => 'すべて数える';

  @override
  String get refMove => '移動';

  @override
  String get refChoose => 'ワークアウトを選ぶ';

  @override
  String get refPickTitle => 'どのワークアウトから数えますか？';

  @override
  String get refPickHint => 'このワークアウト以降を数え、それ以前は無視します。';

  @override
  String get plateButton => 'プレート';

  @override
  String get plateTitle => 'プレート';

  @override
  String get plateEzBar => 'EZバー';

  @override
  String get plateSmithBar => 'スミスマシンのバー';

  @override
  String get plateTrapBar => 'トラップバー';

  @override
  String get plateNoBar => 'バーなし';

  @override
  String plateSum(String bar, String side) {
    return '$bar + 片側$side';
  }

  @override
  String get platePerSide => '片側';

  @override
  String get platePerSideDumbbell => 'ダンベルの片側';

  @override
  String get plateNone => 'プレートなし、バーのみ。';

  @override
  String plateCount(int count, String plate) {
    return '$count × $plate';
  }

  @override
  String plateNotExact(String weight) {
    return 'お持ちのプレートでは$weightを組めません。';
  }

  @override
  String plateUnderBar(String weight) {
    return '$weightはバーのみより軽いです。';
  }

  @override
  String plateUse(String weight) {
    return '$weightを使う';
  }

  @override
  String workoutProgress(int done, int total) {
    return '$done/$totalセット';
  }

  @override
  String get workoutMenu => 'ワークアウトの操作';

  @override
  String get workoutEmpty => 'このワークアウトには予定がありません。';

  @override
  String get workoutGone => 'このワークアウトはもう存在しません。';

  @override
  String get resetWorkout => 'ワークアウトをリセット';

  @override
  String get resetWorkoutTitle => 'このワークアウトを最初からやり直しますか？';

  @override
  String get resetWorkoutBody => '記録、スキップ、入れ替えた内容がすべて削除されます。';

  @override
  String get summaryTitle => '概要';

  @override
  String get summaryDuration => '時間';

  @override
  String get summaryVolume => 'ボリューム';

  @override
  String get summaryExercises => '種目';

  @override
  String get summarySets => 'セット';

  @override
  String summaryRecords(String names) {
    return '自己ベスト更新：$names';
  }

  @override
  String get sheetCancel => 'キャンセル';

  @override
  String get sheetSave => '保存';

  @override
  String get sheetDone => '完了';

  @override
  String setsDone(int done, int total) {
    return '$done/$total';
  }

  @override
  String get badgeAlternative => '代替';

  @override
  String badgeSuperset(int position, int total) {
    return 'SS $position/$total';
  }

  @override
  String get badgeSkipped => 'スキップ';

  @override
  String get badgeCompleted => '完了';

  @override
  String get supersetGroupLabel => 'スーパーセット';

  @override
  String supersetWithRest(String rest) {
    return 'スーパーセット · ラウンド後に$rest休憩';
  }

  @override
  String get exerciseMenu => '種目の操作';

  @override
  String get actionSwap => '入れ替え';

  @override
  String get actionEquipmentTaken => '器具が使用中';

  @override
  String takenTitle(String equipment) {
    return '$equipmentが使用中';
  }

  @override
  String takenSetsToDo(String name, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$name · 残り$countセット',
    );
    return '$_temp0';
  }

  @override
  String get takenLater => 'このワークアウトの後半で';

  @override
  String takenDoFirst(String name) {
    return '「$name」を先に行う';
  }

  @override
  String takenThenBack(String name) {
    return 'その後「$name」に戻る';
  }

  @override
  String get takenInstead => '今は別の種目を';

  @override
  String takenLastTime(String set) {
    return '前回 $set';
  }

  @override
  String get takenNotDone => 'まだ未実施';

  @override
  String get takenSwapped => 'このワークアウトだけ入れ替えました';

  @override
  String takenMoved(String name, String first) {
    return '「$name」を「$first」の後にしました';
  }

  @override
  String get actionLogging => 'セットの記録方法';

  @override
  String get actionEditSets => 'セットを編集';

  @override
  String get editScopeTitle => 'この変更の適用範囲';

  @override
  String get editScopeToday => '今日だけ';

  @override
  String get editScopeRoutine => '今日とルーティン';

  @override
  String get editScopeProgram => '今日とプログラムの今後のワークアウト';

  @override
  String get editScopeProgramDetail =>
      '以降の週は、それぞれ計画されたセットを保ちます。RIR目標の変更は、各週で同じ幅だけ動きます。その他の変更は、今日と同じ計画の週に適用されます。';

  @override
  String get actionAddNote => 'メモを追加';

  @override
  String get actionVideo => '動画';

  @override
  String get actionExerciseHistory => '履歴';

  @override
  String get actionSkip => 'スキップ';

  @override
  String get skipExercise => '種目をスキップ';

  @override
  String get actionUnskip => 'やっぱり行う';

  @override
  String get actionCompleteExercise => '種目を完了';

  @override
  String get actionReopenExercise => '種目を再開';

  @override
  String get actionResetExercise => 'リセット';

  @override
  String get resetExerciseTitle => 'この種目をリセットしますか？';

  @override
  String get resetExerciseBody => 'このワークアウトで記録したセットが削除されます。';

  @override
  String get actionRemoveFromWorkout => 'ワークアウトから外す';

  @override
  String removeExerciseTitle(String name) {
    return '「$name」を削除しますか？';
  }

  @override
  String removeExerciseBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '記録した$countセットが破棄されます。プログラムにはこの種目が残ります。',
    );
    return '$_temp0';
  }

  @override
  String get sectionWarmup => 'ウォームアップ';

  @override
  String get sectionWorking => 'メインセット';

  @override
  String get addSet => 'セットを追加';

  @override
  String get removeSet => 'セットを削除';

  @override
  String get removeSetSwipe => '削除';

  @override
  String get duplicateSetSwipe => '複製';

  @override
  String get setRemoved => 'セットを削除しました';

  @override
  String get nextExercise => '次の種目';

  @override
  String startRest(String time) {
    return '休憩 $time';
  }

  @override
  String restTaken(String time) {
    return '休憩時間 $time';
  }

  @override
  String secondsShort(int seconds) {
    return '$seconds秒';
  }

  @override
  String minutesShort(int minutes) {
    return '$minutes分';
  }

  @override
  String minutesClock(String time) {
    return '$time分';
  }

  @override
  String hoursMinutesShort(int hours, String minutes) {
    return '$hours時間$minutes分';
  }

  @override
  String weightChangeHint(String change) {
    return '重量 $change';
  }

  @override
  String holdSecondsIn(int seconds, String position) {
    return '$positionで$seconds秒ホールド';
  }

  @override
  String tempoHint(String tempo) {
    return 'テンポ $tempo';
  }

  @override
  String get effortLight => '軽い';

  @override
  String get effortModerate => '中程度';

  @override
  String get effortHeavy => '重い';

  @override
  String get romPartialStretched => 'ストレッチ側のパーシャル';

  @override
  String get romPartialShortened => '収縮側のパーシャル';

  @override
  String get romFull => 'フルレンジ';

  @override
  String get positionStretched => 'ストレッチ';

  @override
  String get positionContracted => '収縮';

  @override
  String get notesPill => 'メモ';

  @override
  String notesCount(int count) {
    return 'メモ · $count';
  }

  @override
  String get notesTitle => 'メモ';

  @override
  String get notesEmpty => 'この種目のメモはまだありません。';

  @override
  String notePosition(int cycle, int week) {
    return 'サイクル$cycle、第$week週';
  }

  @override
  String get noteEdited => '編集済み';

  @override
  String get editNote => 'メモを編集';

  @override
  String get deleteNote => 'メモを削除';

  @override
  String get deleteNoteTitle => 'このメモを削除しますか？';

  @override
  String get deleteNoteBody => '元に戻すことはできません。';

  @override
  String get noteHint => '感想、覚えておきたいマシンの設定など…';

  @override
  String get alternativesPill => '代替種目';

  @override
  String get alternativesTitle => '種目を入れ替え';

  @override
  String alternativesFor(String name) {
    return '「$name」の代わり';
  }

  @override
  String get alternativeCurrent => '現在';

  @override
  String get alternativeOriginal => 'プログラム';

  @override
  String get alternativesEmpty => 'プランにこの種目の代替はありません。';

  @override
  String get swapThisWorkout => 'このワークアウト';

  @override
  String get swapFromNowOn => '今後ずっと';

  @override
  String get customExercise => 'カスタム種目';

  @override
  String get inputWeight => '重量';

  @override
  String get restKindSet => '休憩';

  @override
  String get restKindWarmup => 'ウォームアップの休憩';

  @override
  String get restAlertsTitle => '休憩タイマーの通知';

  @override
  String get restAlertsBody => 'アプリがバックグラウンドでも、休憩が終わったら通知します。';

  @override
  String get restAlertsLater => '今はしない';

  @override
  String get restAlertsAllow => 'オンにする';

  @override
  String get restKindSuperset => 'スーパーセットの休憩';

  @override
  String get restShorter => '−15秒';

  @override
  String get restLonger => '+15秒';

  @override
  String get restSkip => 'スキップ';

  @override
  String get restMinimise => 'タイマーを縮小';

  @override
  String get restExpand => 'タイマーを表示';

  @override
  String get restOverTitle => '休憩終了';

  @override
  String get restRunningTitle => '休憩中';

  @override
  String get restRunningBody => '休憩が終わるとタイマーが鳴ります。';

  @override
  String get restOverBody => '次のセットの時間です。';

  @override
  String restOverBodyFor(String name) {
    return '次のセット：$name';
  }

  @override
  String get finishWorkout => 'ワークアウトを終了';

  @override
  String get workoutFinished => 'ワークアウト終了';

  @override
  String get reopenWorkout => '再開';

  @override
  String get workoutEdit => '編集';

  @override
  String get workoutEditing => '編集中';

  @override
  String get workoutEditDone => '完了';

  @override
  String get workoutTimesAction => '日付と時刻';

  @override
  String get workoutTimesTitle => '日付と時間';

  @override
  String get workoutTimesHint =>
      'セットもワークアウトと一緒に移動します。履歴、自己ベスト、ヒントは新しい日付で計算されます。';

  @override
  String get workoutTimesDay => '日付';

  @override
  String get workoutTimesStart => '開始時刻';

  @override
  String get workoutTimesDuration => '所要時間';

  @override
  String get workoutTimesShorter => '5分短く';

  @override
  String get workoutTimesLonger => '5分長く';

  @override
  String workoutTimesMinutes(int minutes) {
    return '$minutes分';
  }

  @override
  String get freeWorkout => 'ワークアウト';

  @override
  String get columnSet => 'セット';

  @override
  String get columnTarget => '目標';

  @override
  String get columnLastTime => '前回';

  @override
  String get columnPlan => '目標 · 前回';

  @override
  String get columnWeight => 'kg';

  @override
  String get columnWeightText => '負荷';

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
  String get columnReps => 'レップ';

  @override
  String get columnSeconds => '秒';

  @override
  String get columnRir => 'RIR';

  @override
  String lastTime(String date) {
    return '前回 · $date';
  }

  @override
  String lastTimeAt(String date, int week) {
    return '前回 · $date · 第$week週';
  }

  @override
  String get firstTime => 'この種目は初めて';

  @override
  String previousSet(String value) {
    return '前回 $value';
  }

  @override
  String restLabel(String rest) {
    return '休憩 $rest';
  }

  @override
  String yourNote(String date) {
    return 'あなたのメモ · $date';
  }

  @override
  String get outsidePlan => 'プラン外';

  @override
  String get logSet => 'セットを記録';

  @override
  String get unlogSet => 'セットの記録を取り消す';

  @override
  String holdSeconds(int seconds) {
    return '$seconds秒ホールド';
  }

  @override
  String get unknownExercise => '不明な種目';

  @override
  String get extRowTitle => '他のアプリからインポート';

  @override
  String get extRowHint =>
      'Hevy、Strong、FitNotes、Fitbod、Sore TodayのCSV、旧SoreTodayアプリ';

  @override
  String extPreviewTitle(String app) {
    return '$appからインポート';
  }

  @override
  String extPreviewIntro(String app) {
    return 'まだ何も保存されていません。内容を確認してからインポートしてください。ワークアウトはプログラム外として、$appでの名前のまま取り込まれます。';
  }

  @override
  String get extGroupContents => '取り込む内容';

  @override
  String get extWorkouts => 'ワークアウト';

  @override
  String get extSets => 'セット';

  @override
  String get extDates => '日付';

  @override
  String extDateRange(String from, String to) {
    return '$from〜$to';
  }

  @override
  String get extMatched => '見つかった種目';

  @override
  String get extCreated => '新しく作る自分の種目';

  @override
  String get extWalksGroup => 'ウォーキング';

  @override
  String get extWalks => 'ウォーキングを含める';

  @override
  String extWalksHint(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ファイル内のワークアウト$count回はウォーキングのみです。',
    );
    return '$_temp0';
  }

  @override
  String get extUnitGroup => '重量の単位';

  @override
  String get extUnitHint => 'ファイルに重量の単位が書かれていません。記録したときの単位を選んでください。';

  @override
  String get extUnitKg => 'kg';

  @override
  String get extUnitLb => 'lb';

  @override
  String extDistanceNote(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'このアプリはまだ距離を保存しません：$countセットの距離が失われます。重量、レップ、時間は取り込まれます。',
    );
    return '$_temp0';
  }

  @override
  String extSkippedNote(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count行は日付、種目、測定値のいずれもないため取り込みません。',
    );
    return '$_temp0';
  }

  @override
  String extUnmatchedGroup(int count) {
    return 'ライブラリにない種目（$count）';
  }

  @override
  String get extUnmatchedBody => 'それぞれ自分の種目として追加されます。どの種目か分かる場合は、代わりに選んでください。';

  @override
  String get extBecomesOwn => '新しい自分の種目';

  @override
  String extPickedAs(String name) {
    return '「$name」として';
  }

  @override
  String get extPick => '選ぶ';

  @override
  String get extUnpick => '自分の種目のままにする';

  @override
  String extImportButton(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ワークアウト$count回をインポート',
    );
    return '$_temp0';
  }

  @override
  String extDoneBody(String app) {
    return '$appの履歴が記録に入りました。';
  }

  @override
  String get extAdded => '新しいワークアウト';

  @override
  String get extUpdated => '既存のものを更新';

  @override
  String get extNewExercises => '新しい種目';

  @override
  String get extErrorTitle => 'このファイルはインポートできません';

  @override
  String extErrorMissingColumn(String app, String column) {
    return '$appの書き出しファイルではありません。「$column」列がありません。';
  }

  @override
  String extErrorLooksLike(String other) {
    return '$otherの書き出しファイルのようです。$otherを選んでください。';
  }

  @override
  String extErrorEmpty(String app) {
    return 'ファイルが空です。$appから履歴をもう一度書き出してください。';
  }

  @override
  String extErrorNoSets(String app) {
    return 'この$appの書き出しファイルには、日付、種目、測定値のそろったセットの行がありません。';
  }

  @override
  String extErrorUnreadable(String app) {
    return 'ファイルを読み込めませんでした。$appから書き出したCSVファイルを選んでください。';
  }

  @override
  String get extErrorAgain => '別のファイルを選ぶ';

  @override
  String get extErrorClose => '閉じる';

  @override
  String get extSaveFailed => 'ワークアウトをインポートできませんでした。何も変更されていません。';

  @override
  String get shareMenu => 'その他';

  @override
  String get shareAction => '共有';

  @override
  String get shareRoutines => 'ルーティンを共有…';

  @override
  String get shareProgram => 'プログラムを共有';

  @override
  String get shareImport => 'プランファイルをインポート';

  @override
  String get shareChooseRoutines => 'どのルーティン？';

  @override
  String shareChooseButton(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ルーティン$count件を共有',
      zero: 'ルーティンを選ぶ',
    );
    return '$_temp0';
  }

  @override
  String get shareFailed => 'プランファイルを共有できませんでした';

  @override
  String shareImportTitle(String name) {
    return '「$name」をインポート';
  }

  @override
  String get shareImportTitlePlain => 'このプランをインポート';

  @override
  String shareRoutineCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ルーティン$count件',
    );
    return '$_temp0';
  }

  @override
  String shareProgramCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'プログラム$count件',
    );
    return '$_temp0';
  }

  @override
  String get shareImportBody =>
      'このファイルから以前に追加したルーティンやプログラムは更新され、残りは追加されます。ほかは何も変わらず、ワークアウトの記録は含まれません。';

  @override
  String get shareImportButton => 'インポート';

  @override
  String shareImported(int added, int updated) {
    return 'プランをインポートしました：追加$added件、更新$updated件';
  }

  @override
  String get shareNotAPlan => 'Sore Todayのプランファイルではありません';

  @override
  String get shareIsBackup => 'これは完全なバックアップです。「設定」→「データ」で復元してください。';

  @override
  String get shareNewer => 'このプランは新しいバージョンのアプリで作られました。先にアプリを更新してください。';

  @override
  String get shareDamaged => 'プランファイルが壊れていて読み込めません';

  @override
  String get shareReadFailed => 'ファイルを読み込めませんでした';

  @override
  String get shareCardTitle => 'ワークアウトを共有';

  @override
  String get shareCardSquare => '正方形';

  @override
  String get shareCardStory => 'ストーリー';

  @override
  String get shareCardLight => 'ライト';

  @override
  String get shareCardDark => 'ダーク';

  @override
  String get shareCardHideWeights => '重量を隠す';

  @override
  String get shareCardHideBodyWeight => '体重を隠す';

  @override
  String get shareCardFailed => '画像を共有できませんでした';

  @override
  String shareCardBodyWeight(String weight) {
    return '体重 $weight';
  }

  @override
  String shareCardSets(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countセット',
    );
    return '$_temp0';
  }

  @override
  String shareCardMore(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ほか$count種目',
    );
    return '$_temp0';
  }

  @override
  String get shareCardImageLabel => 'ワークアウトの画像';

  @override
  String get gymSettingsGroup => 'ジム';

  @override
  String get gymSettingsTitle => 'ジムと器具';

  @override
  String get gymSettingsNone => 'ジム未設定：すべての種目を表示';

  @override
  String gymEquipmentCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '器具$count点',
      zero: '自重のみ',
    );
    return '$_temp0';
  }

  @override
  String get gymListTitle => 'ジム';

  @override
  String get gymListIntro => 'ジムにある器具にチェックを入れてください。器具のない種目は表示されません。';

  @override
  String get gymListEmptyTitle => 'ジムはまだありません';

  @override
  String get gymListEmptyBody => 'トレーニングする場所を追加し、器具にチェックを入れてください。';

  @override
  String get gymAdd => 'ジムを追加';

  @override
  String get gymActive => 'ここでトレーニング中';

  @override
  String gymSetActive(String name) {
    return '「$name」でトレーニング';
  }

  @override
  String get gymNone => 'ジムなし';

  @override
  String get gymNoneHint => 'すべての種目を表示';

  @override
  String get gymNew => '新しいジム';

  @override
  String get gymEdit => 'ジムを編集';

  @override
  String get gymName => '名前';

  @override
  String get gymNameHint => '自宅、フィットネスセンターなど…';

  @override
  String get gymDefaultName => 'マイジム';

  @override
  String get gymPresets => 'もとにする';

  @override
  String get gymPresetCommercial => '大型ジム';

  @override
  String get gymPresetCommercialHint => 'すべて';

  @override
  String get gymPresetHome => 'ホームジム';

  @override
  String get gymPresetHomeHint => 'ダンベルとベンチ';

  @override
  String get gymPresetBodyweight => '自重';

  @override
  String get gymPresetBodyweightHint => '器具なし';

  @override
  String get gymEquipment => '器具';

  @override
  String gymSelectedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count件選択中',
      zero: '未選択',
    );
    return '$_temp0';
  }

  @override
  String get gymSummaryEmpty =>
      'まだ何も選んでいないため、自重種目だけが対象です。このジムにあるものに下でチェックを入れてください。';

  @override
  String gymSummaryShowAll(int count) {
    return '$count件すべて表示';
  }

  @override
  String get gymSummaryShowLess => '表示を減らす';

  @override
  String gymSummaryMore(int count) {
    return 'ほか$count件';
  }

  @override
  String get gymGroupFreeWeights => 'フリーウェイト';

  @override
  String get gymGroupMachines => 'マシンとケーブル';

  @override
  String get gymGroupBodyweight => '自重';

  @override
  String get gymGroupAccessories => 'アクセサリー';

  @override
  String gymGroupCount(int selected, int total) {
    return '$selected/$total';
  }

  @override
  String get gymSelectAll => 'すべて選択';

  @override
  String get gymSelectNone => 'クリア';

  @override
  String get gymCategoryFreeWeights => 'フリーウェイト';

  @override
  String get gymCategoryBenchesRacks => 'ベンチとラック';

  @override
  String get gymCategoryCable => 'ケーブル';

  @override
  String get gymCategoryMachines => 'マシン';

  @override
  String get gymCategoryBandsSuspension => 'バンドとサスペンション';

  @override
  String get gymCategoryCardio => '有酸素';

  @override
  String get gymCategoryAccessories => 'アクセサリー';

  @override
  String get gymPresetHotel => 'ホテル';

  @override
  String get gymPresetHotelHint => '軽いダンベルと有酸素マシン';

  @override
  String get gymPresetOutdoors => '屋外';

  @override
  String get gymPresetOutdoorsHint => '公園の鉄棒';

  @override
  String get gymSearchHint => '器具を検索';

  @override
  String gymSearchNone(String query) {
    return '「$query」に一致する器具はありません。';
  }

  @override
  String get gymWeights => '重量';

  @override
  String get gymWeightsHint => 'このジムにある重量。提案はこの重量に丸められます。';

  @override
  String get gymWeightDumbbells => 'ダンベル';

  @override
  String get gymWeightKettlebells => 'ケトルベル';

  @override
  String get gymWeightPlates => 'バーとプレート';

  @override
  String get gymWeightStack => 'マシンのウェイトスタック';

  @override
  String get gymWeightsUsual => '標準セット';

  @override
  String gymWeightsSummary(int count, String from, String to) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count種類 · $from〜$to',
    );
    return '$_temp0';
  }

  @override
  String get gymWeightsPick => 'このジムにある重量をタップしてください。';

  @override
  String get gymWeightsUseUsual => '標準セットを使う';

  @override
  String get gymWeightsDone => '完了';

  @override
  String get gymPlatesFromSettings => '設定と同じ';

  @override
  String get gymPlatesOwn => 'このジム専用のバーとプレートがある';

  @override
  String get gymPlatesOwnHint => 'オフの場合は、設定のバーとプレートを使います。';

  @override
  String get gymPlatesBar => 'バー';

  @override
  String get gymPlatesSizes => 'プレート';

  @override
  String get gymStackFrom => '最軽量';

  @override
  String get gymStackTo => '最重量';

  @override
  String get gymStackStep => '刻み';

  @override
  String gymStackSummary(String from, String to, String step) {
    return '$from〜$to、$step刻み';
  }

  @override
  String get gymChipNone => 'ジムなし';

  @override
  String gymChipLabel(String name) {
    return '「$name」でトレーニング中。ジムを変更';
  }

  @override
  String get gymSwitchTitle => 'どこでトレーニングしますか？';

  @override
  String get gymManage => 'ジムを管理';

  @override
  String get gymNote => 'メモ';

  @override
  String get gymNoteHint => '営業時間、足りないものなど…';

  @override
  String get gymMore => 'その他';

  @override
  String get gymDuplicate => '複製';

  @override
  String gymCopyName(String name) {
    return '$name（コピー）';
  }

  @override
  String get gymDelete => 'ジムを削除';

  @override
  String gymDeleteTitle(String name) {
    return '「$name」を削除しますか？';
  }

  @override
  String get gymDeleteBody => 'ワークアウトは残ります。削除されるのはジムとその器具リストだけです。';

  @override
  String gymFilterOn(String name) {
    return '「$name」でできる種目のみ';
  }

  @override
  String gymFilterHidden(int count, String name) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '「$name」以外にあと$count件',
    );
    return '$_temp0';
  }

  @override
  String get gymFilterShowAll => 'すべての種目を表示';

  @override
  String gymMissing(String name, String equipment) {
    return '「$name」には$equipmentがありません。';
  }

  @override
  String gymSuggested(String name) {
    return '「$name」でできる種目';
  }

  @override
  String get gymSuggestedAny => '同じ筋肉';

  @override
  String get gymSuggestedNone => 'ここではこの筋肉の種目ができません。';

  @override
  String get gymChooseFromLibrary => 'ライブラリから選ぶ';

  @override
  String get gymTrainedBefore => '実施済み';

  @override
  String get recTitle => '回復';

  @override
  String get recAllFresh => 'すべて回復しています';

  @override
  String get recAllFreshBody => 'トレーニングすると、休養が必要な部位がマップに表示されます。';

  @override
  String get recFront => '正面';

  @override
  String get recBack => '背面';

  @override
  String get recLegendTired => '疲労';

  @override
  String get recLegendFresh => '回復済み';

  @override
  String get recFresh => '回復済み';

  @override
  String recReadyIn(String time) {
    return '$time後に回復';
  }

  @override
  String recDaysHours(int days, int hours) {
    return '$days日$hours時間';
  }

  @override
  String recDays(int days) {
    return '$days日';
  }

  @override
  String recHours(int hours) {
    return '$hours時間';
  }

  @override
  String get recUnderHour => '1時間未満';

  @override
  String recPercent(int percent) {
    return '$percent %';
  }

  @override
  String get recReady => 'トレーニングOK';

  @override
  String get recResting => '休養が必要';

  @override
  String recCardFresh(String muscles) {
    return '回復済み：$muscles';
  }

  @override
  String recCardTired(String muscles) {
    return '回復中：$muscles';
  }

  @override
  String get recOpenMap => '回復マップ';

  @override
  String get recGenerate => 'ワークアウトを作成';

  @override
  String get recGenerateHint => '回復した筋肉とジムの器具から作ります';

  @override
  String get recHowTitle => '推定のしくみ';

  @override
  String get recHowBody =>
      'きついセットは、種目の対象筋を大きく、補助筋を部分的に疲労させます。小さな筋肉は約2日、大きな筋肉は最長4日で回復します。';

  @override
  String get genGym => 'ジム';

  @override
  String get genGymNone => 'ジムなし：全種目';

  @override
  String get genManageGyms => 'ジムを管理';

  @override
  String get genMinutes => '時間';

  @override
  String get genFocusAuto => '自動';

  @override
  String get genFocusFullBody => '全身';

  @override
  String get genFocusUpper => '上半身';

  @override
  String get genFocusLower => '下半身';

  @override
  String get genFocusPush => 'プッシュ';

  @override
  String get genFocusPull => 'プル';

  @override
  String get genFocusLegs => '脚';

  @override
  String get genRirHint => 'メインセットに、あと何回残すかを表示します';

  @override
  String genAutoPicked(String focus) {
    return '自動で「$focus」を選びました：今日いちばん回復しています';
  }

  @override
  String genSets(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countセット',
    );
    return '$_temp0';
  }

  @override
  String genAbout(int minutes) {
    return '約$minutes分';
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
      other: 'ウォームアップ$countセット',
    );
    return '$_temp0';
  }

  @override
  String get genReplace => '入れ替え';

  @override
  String get genRemove => '削除';

  @override
  String genReplaceTitle(String name) {
    return '「$name」を入れ替え';
  }

  @override
  String get genShuffle => 'シャッフル';

  @override
  String get genStart => 'ワークアウトを開始';

  @override
  String get genStartFailed => 'ワークアウトを開始できませんでした';

  @override
  String get genEmptyTitle => '選べる種目がありません';

  @override
  String get genEmptyBody => 'このジムには、この部位に使える器具がありません。別のジムか部位を試してください。';

  @override
  String genWorkoutName(String focus) {
    return '$focus · 自動作成';
  }

  @override
  String get settingsGroupAppearance => '外観';

  @override
  String get settingsGroupUnits => '単位';

  @override
  String get settingsGroupTimer => '休憩タイマー';

  @override
  String get settingsGroupWorkout => 'ワークアウト';

  @override
  String get settingsGroupPlates => 'プレート計算機';

  @override
  String get settingsGroupProgram => 'プログラム';

  @override
  String get settingsGroupData => 'データ';

  @override
  String get settingsGroupAccount => 'アカウント';

  @override
  String get settingsGroupAbout => 'このアプリについて';

  @override
  String get settingsTheme => 'テーマ';

  @override
  String get settingsThemeSystem => 'システムに合わせる';

  @override
  String get settingsThemeLight => 'ライト';

  @override
  String get settingsThemeDark => 'ダーク';

  @override
  String get settingsWeightUnit => '重量の単位';

  @override
  String get settingsUnitKg => 'キログラム';

  @override
  String get settingsUnitLb => 'ポンド';

  @override
  String get settingsUnitHint => '重量は常にキログラムで保存し、表示時に換算します。切り替えても記録は変わりません。';

  @override
  String get settingsTimerEnabled => '休憩タイマー';

  @override
  String get settingsTimerEnabledOn => 'セットを記録すると自動で始まります。';

  @override
  String get settingsTimerEnabledOff => 'オフ。自動では始まりません。';

  @override
  String get settingsTimerStyle => '表示形式';

  @override
  String get settingsTimerStyleNormal => 'カード';

  @override
  String get settingsTimerStyleMini => 'ミニ';

  @override
  String get settingsTimerStyleAutomatic => '自動';

  @override
  String get settingsTimerStyleNormalHint => '画面下の大きなカード。';

  @override
  String get settingsTimerStyleMiniHint => '隅の小さな円。';

  @override
  String get settingsTimerStyleAutomaticHint => '15秒後に円へ縮むカード。';

  @override
  String get settingsTimerBeep => 'サウンド';

  @override
  String get settingsTimerBeepOff => 'オフ';

  @override
  String get settingsTimerBeepEnd => '終了';

  @override
  String get settingsTimerBeepLast5 => '5秒';

  @override
  String get settingsTimerBeepLast10 => '10秒';

  @override
  String get settingsTimerBeepOffHint => '音なし。';

  @override
  String get settingsTimerBeepEndHint => '休憩が終わると1回鳴ります。';

  @override
  String get settingsTimerBeepLast5Hint => '最後の5秒間と終了時に鳴ります。ロック中は終了音だけです。';

  @override
  String get settingsTimerBeepLast10Hint => '最後の10秒間と終了時に鳴ります。ロック中は終了音だけです。';

  @override
  String get settingsTimerLockedSilent => '通知を許可';

  @override
  String get settingsTimerLockedSilentHint =>
      '通知がオフのため、ロック中やバックグラウンドで休憩が終わっても音が鳴りません。';

  @override
  String get settingsTimerLowersAudio => 'ほかの音を下げる';

  @override
  String get settingsTimerLowersAudioHint => 'タイマーが鳴る間、音楽やポッドキャストの音量を下げます。';

  @override
  String get settingsTimerVibration => '振動';

  @override
  String get settingsTimerVibrationHint => '休憩が終わると振動します。';

  @override
  String get settingsExtraSets => 'セットの追加';

  @override
  String get settingsExtraSetsHint => 'ワークアウト中にメインセットを追加・削除できます。';

  @override
  String get settingsProgressTips => '成長のヒント';

  @override
  String get settingsProgressTipsHint => 'ウォームアップとメインセットの重量とレップ数を提案します。';

  @override
  String get settingsPlatesCalculator => 'プレート計算機';

  @override
  String get settingsPlatesCalculatorHint => '片側に付けるプレートを表示します。';

  @override
  String get settingsPlatesConfig => 'バーとプレート';

  @override
  String settingsPlatesSummary(String bar, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'バー$bar · プレート$count種類',
    );
    return '$_temp0';
  }

  @override
  String settingsPlatesUnitHint(String unit) {
    return 'ここの単位はすべて$unitです。単位は設定で変更できます。';
  }

  @override
  String get settingsPlatesGroupBars => 'バー';

  @override
  String get settingsPlatesBarbell => 'バーベル';

  @override
  String get settingsPlatesDumbbell => 'ダンベルハンドル';

  @override
  String get settingsPlatesDumbbellHint => 'プレート式ダンベル1本のハンドルのみの重さ。';

  @override
  String get settingsPlatesOtherBar => 'その他のバー';

  @override
  String get settingsPlatesOtherBarHint => 'EZバーや短いバー。';

  @override
  String get settingsPlatesGroupPlates => 'プレート';

  @override
  String get settingsPlatesListHint => '使えるプレートのサイズ一覧。タップで削除します。';

  @override
  String get settingsPlatesAdd => '追加';

  @override
  String get settingsPlatesAddHint => '新しいプレート';

  @override
  String get settingsPlatesInvalid => '0より大きい重量を入力してください。';

  @override
  String get settingsPlatesDuplicate => 'このプレートはすでにリストにあります。';

  @override
  String settingsPlatesRemove(String plate) {
    return '$plateを削除';
  }

  @override
  String get settingsPlatesRestore => '初期設定に戻す';

  @override
  String get settingsShowSchedule => '週間スケジュール';

  @override
  String get settingsShowScheduleHint => 'トレーニング日と休養日のカレンダーを、週の日とともに表示します。';

  @override
  String get settingsDataExport => 'バックアップを書き出す';

  @override
  String get settingsDataExportHint => 'プログラム、種目、ワークアウト、メモ、設定、健康データを1つのファイルに。';

  @override
  String get settingsAutoBackup => '自動バックアップ';

  @override
  String settingsAutoBackupOffHint(String store) {
    return 'オフ。オンにすると、種目やワークアウトを終えるたびに、選んだフォルダのバックアップファイルを更新します。健康データ、心拍数、$storeのワークアウトは含まれません（「バックアップを書き出す」には含まれます）。';
  }

  @override
  String settingsAutoBackupOnHint(String folder, String store) {
    return 'オン。種目やワークアウトを終えるたびに、「$folder」のバックアップファイルを更新します。健康データ、心拍数、$storeのワークアウトは含まれません。';
  }

  @override
  String settingsAutoBackupLastSaved(String folder, String store, String when) {
    return 'オン。種目やワークアウトを終えるたびに、「$folder」のバックアップファイルを更新します。健康データ、心拍数、$storeのワークアウトは含まれません。前回：$when。';
  }

  @override
  String settingsAutoBackupFolderLost(String folder) {
    return '「$folder」にアクセスできなくなりました。タップしてフォルダを選び直してください。';
  }

  @override
  String settingsAutoBackupFailed(String folder) {
    return '「$folder」への前回のバックアップを保存できませんでした。タップして再試行します。';
  }

  @override
  String get settingsAutoBackupSomeFolder => '選んだフォルダ';

  @override
  String get settingsAutoBackupNow => '今すぐバックアップ';

  @override
  String get settingsAutoBackupChangeFolder => '別のフォルダを選ぶ';

  @override
  String get settingsAutoBackupTurnOff => 'オフにする';

  @override
  String settingsAutoBackupTurnedOn(String folder) {
    return 'バックアップを「$folder」に保存します';
  }

  @override
  String settingsAutoBackupSaved(String folder) {
    return '「$folder」にバックアップを保存しました';
  }

  @override
  String settingsAutoBackupNotSaved(String folder) {
    return '「$folder」にバックアップを保存できませんでした';
  }

  @override
  String get settingsAutoBackupNoFolder => 'そのフォルダを開けませんでした';

  @override
  String get settingsAutoBackupTurnedOff => '自動バックアップをオフにしました';

  @override
  String get settingsDataExportCsv => 'CSVを書き出す';

  @override
  String get settingsDataExportCsvHint =>
      'ワークアウト、体重、サイズ、ウェルネスの日ごとのデータを表計算ファイルに。';

  @override
  String get settingsDataExportCsvEmpty => '書き出すデータがまだありません';

  @override
  String get settingsDataImport => 'ファイルからインポート';

  @override
  String get settingsDataImportHint =>
      'Sore Todayのバックアップ、または旧SoreTodayアプリの書き出しファイル。';

  @override
  String get settingsDataDeleteHistory => 'トレーニング履歴を削除';

  @override
  String get settingsDataDeleteHistoryHint => 'すべてのワークアウトと記録したセットを削除します。';

  @override
  String get settingsDataDeleteEverything => 'すべて削除';

  @override
  String get settingsDataDeleteEverythingHint =>
      'プラン、ワークアウト、体重、サイズ、ウェルネスデータを削除します。設定は残ります。';

  @override
  String get settingsDataExportFailed => 'データを書き出せませんでした';

  @override
  String get settingsDataImportNotRecognised =>
      'このファイルはSore TodayのバックアップでもSoreTodayの書き出しファイルでもありません';

  @override
  String get settingsDataImportNewer =>
      'このバックアップは新しいバージョンのアプリで作られました。アプリを更新してもう一度お試しください。';

  @override
  String get settingsDataImportDamaged => 'このバックアップは壊れていて読み込めません。何も変更されていません。';

  @override
  String get settingsDataImportFailed => 'ファイルをインポートできませんでした。何も変更されていません。';

  @override
  String get settingsDataImportDoneTitle => 'インポート完了';

  @override
  String get settingsDataImportBackupBody =>
      'バックアップを今のデータに追加しました。両方にあったものは、バックアップの内容になっています。';

  @override
  String settingsDataImportLegacyBody(String program) {
    return '「$program」が現在のプログラムになりました。';
  }

  @override
  String get settingsDataResultPrograms => 'プログラム';

  @override
  String get settingsDataResultExercises => '種目';

  @override
  String get settingsDataResultWorkouts => 'ワークアウト';

  @override
  String get settingsDataResultSets => 'セット';

  @override
  String get settingsDataResultNotes => 'メモ';

  @override
  String get settingsDataResultSettings => '引き継いだ設定';

  @override
  String settingsDataWarnings(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '確認が必要な項目$count件',
    );
    return '$_temp0';
  }

  @override
  String get settingsDataDone => '完了';

  @override
  String get settingsDataHistoryDeleted => 'トレーニング履歴を削除しました';

  @override
  String get settingsDataEverythingDeleted => 'すべてのデータを削除しました';

  @override
  String get settingsDataDeleteFailed => '削除できませんでした。何も変更されていません。';

  @override
  String get settingsDataDeleteHistoryTitle => 'トレーニング履歴を削除しますか？';

  @override
  String get settingsDataDeleteHistoryBody =>
      'すべてのワークアウトと記録したセットが完全に消えます。プログラム、種目、メモ、設定は残ります。';

  @override
  String get settingsDataDeleteEverythingTitle => 'すべて削除しますか？';

  @override
  String get settingsDataDeleteEverythingBody =>
      'プログラム、ルーティン、種目、ワークアウト、メモ、ジム、体重、サイズ、経過写真、ウェルネスデータが完全に消えます。設定だけは残ります。必要になりそうなら、先にバックアップを書き出してください。写真はバックアップに含まれません。';

  @override
  String get settingsDataConfirmWord => '削除';

  @override
  String settingsDataConfirmPrompt(String word) {
    return '確認のため「$word」と入力してください';
  }

  @override
  String get settingsDataConfirmCancel => 'キャンセル';

  @override
  String get settingsDataConfirmDelete => '完全に削除';

  @override
  String get settingsAccountTitle => 'サインインと同期';

  @override
  String get settingsAccountBody =>
      'サインインすると、トレーニングの記録が安全に保存され、どのデバイスでも同じ内容になります。アカウントがない場合は、すべてこのスマートフォンに残ります。';

  @override
  String get settingsAccountApple => 'Appleでサインイン';

  @override
  String get settingsAccountGoogle => 'Googleでサインイン';

  @override
  String get settingsAccountEmail => 'メールでサインイン';

  @override
  String get accountTermsNote =>
      'サインインすると利用規約に同意したことになります。保存される内容と削除方法はプライバシーポリシーに記載しています。';

  @override
  String accountTermsNoteOther(String name) {
    return 'サインインすると利用規約に同意したことになります。$nameは第三者が運営しているため、データの扱いは運営者にご確認ください。';
  }

  @override
  String get accountSignedIn => 'サインイン済み';

  @override
  String get accountSyncNow => '今すぐ同期';

  @override
  String get accountSyncing => '同期中…';

  @override
  String accountLastSynced(String time) {
    return '前回の同期：$time';
  }

  @override
  String get accountNeverSynced => 'まだ同期していません';

  @override
  String get accountSyncOffline => '接続がありません。変更はこのスマートフォンに残り、あとで送信されます。';

  @override
  String get accountSyncSignedOut =>
      'セッションの有効期限が切れました。同期を続けるには、もう一度サインインしてください。';

  @override
  String get accountSyncServer =>
      'サーバーが変更を受け付けませんでした。変更はこのスマートフォンに残っています。あとでもう一度お試しください。';

  @override
  String get accountSignOut => 'サインアウト';

  @override
  String get accountSignOutTitle => 'サインアウトしますか？';

  @override
  String get accountSignOutBody =>
      'データはこのスマートフォンに残ります。サインアウト中の変更は、次にサインインしたときに送信されます。';

  @override
  String get accountDelete => 'アカウントを削除';

  @override
  String get accountDeleteTitle => 'アカウントを削除しますか？';

  @override
  String get accountDeleteBody =>
      'アカウントと、同期したすべてのデータがサーバーから完全に削除されます。このスマートフォンのデータは残ります。';

  @override
  String get accountDeleteDone => 'アカウントを削除しました';

  @override
  String get accountSignInStaysTitle => 'データは削除されましたが、サインイン情報が残っています';

  @override
  String accountSignInStaysOurs(String email) {
    return 'アカウントの中身はすべて削除されました。メールアドレスのサインイン情報は削除できませんでした。$emailまでご連絡いただければ、こちらで削除します。';
  }

  @override
  String get accountSignInStaysOther =>
      'アカウントの中身はすべて削除されました。メールアドレスのサインイン情報は削除できませんでした。このサーバーの運営者に削除を依頼してください。';

  @override
  String get accountDeleteFailed => 'アカウントを削除できませんでした。オンラインのときにもう一度お試しください。';

  @override
  String get accountEmailHint => 'メールアドレス';

  @override
  String get accountEmailSend => 'コードを送信';

  @override
  String accountEmailSent(String email) {
    return '$emailにコードを送信しました。ここに入力するか、このスマートフォンでメールのリンクを開いてください。';
  }

  @override
  String get accountCodeHint => 'メールに記載のコード';

  @override
  String get accountCodeVerify => 'サインイン';

  @override
  String get accountSignInWrongCode => 'コードが正しくありません。確認するか、新しいコードを取得してください。';

  @override
  String get accountSignInOffline => '接続がありません。オンラインのときにもう一度お試しください。';

  @override
  String get accountSignInFailed => 'サインインできませんでした。もう一度お試しください。';

  @override
  String get accountSwitchTitle => 'このスマートフォンには別のアカウントのデータがあります';

  @override
  String get accountSwitchBody =>
      'このスマートフォンのトレーニングは、以前サインインしていたアカウントのもので、今のアカウントとは混ざりません。残したい場合は先にバックアップし、そのあとこのアカウントのデータに置き換えてください。';

  @override
  String get accountSwitchBackup => '先にバックアップ';

  @override
  String get accountSwitchReplace => 'このアカウントのデータに置き換える';

  @override
  String get accountSwitchCancel => 'もう一度サインアウト';

  @override
  String get settingsAboutVersion => 'バージョン';

  @override
  String settingsAboutVersionValue(String version, String build) {
    return '$version ($build)';
  }

  @override
  String get settingsAboutPrivacy => 'プライバシーポリシー';

  @override
  String get settingsAboutTerms => '利用規約';

  @override
  String get settingsAboutSupport => 'サポート';

  @override
  String get settingsAboutHealth => '医療機器ではありません';

  @override
  String get settingsAboutHealthHint =>
      'コンディション、回復、生物学的年齢は推定値です。トレーニングを始める前や痛みがあるときは、医師に相談してください。';

  @override
  String get settingsAboutLicences => 'ライセンス';

  @override
  String get settingsAboutLicencesHint => 'このアプリで使用しているオープンソースソフトウェア。';

  @override
  String get mediaPlay => 'アニメーションを再生';

  @override
  String get mediaPause => 'アニメーションを停止';

  @override
  String get mediaShow => '動きを見る';

  @override
  String get mediaWrongPicture => '画像が違いますか？';

  @override
  String get mediaPictureChoose => '正しい種目を選ぶ';

  @override
  String get mediaPictureNone => '画像を表示しない';

  @override
  String get tabToday => '今日';

  @override
  String get tabWorkouts => 'ワークアウト';

  @override
  String get quickEmpty => '空';

  @override
  String get quickSmart => 'スマート';

  @override
  String get quickCardio => '有酸素';

  @override
  String get quickEmptyCaption => '進めながら追加';

  @override
  String quickSmartCaption(String what, int minutes) {
    return '$what · $minutes分';
  }

  @override
  String get wkProgramTitle => 'プログラム';

  @override
  String get wkAllPrograms => 'すべてのプログラム';

  @override
  String planWeek(String unit, int week) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'サイクル$week',
      'other': '第$week週',
    });
    return '$_temp0';
  }

  @override
  String wkWeekOf(String unit, int week, int weeks) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'サイクル$week',
      'other': '第$week週',
    });
    return '$_temp0（全$weeks）';
  }

  @override
  String wkDaysAWeek(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '週$count日',
    );
    return '$_temp0';
  }

  @override
  String wkCycleDone(String unit) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'この周',
      'other': 'サイクル',
    });
    return '$_temp0完了';
  }

  @override
  String get wkDayToday => '今日';

  @override
  String get wkDayUpNext => '次';

  @override
  String get wkOpenProgram => 'プログラムを開く';

  @override
  String get wkNoProgramTitle => 'プログラムでトレーニング';

  @override
  String get wkNoProgramBody =>
      'どの日に、どの種目を、どのくらいの強度で行うか、プログラムが週ごとに計画します。「今日」には毎日の内容が表示されます。';

  @override
  String get wkRoutinesTitle => '自分のルーティン';

  @override
  String wkSeeAll(int count) {
    return '$count件すべて見る';
  }

  @override
  String wkFolderLine(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'フォルダ · ルーティン$count件',
    );
    return '$_temp0';
  }

  @override
  String get wkNoRoutinesLine => 'いつでも始められる、自分だけのワークアウト。';

  @override
  String get wkPlansTitle => 'プランから始める';

  @override
  String get wkReadyMade => '既製のプラン';

  @override
  String get wkReadyMadeSub => '追加して自分流にできるプログラムとルーティン';

  @override
  String get wkImport => 'インポート';

  @override
  String get wkImportSub => 'プランファイル、プログラム、または履歴';

  @override
  String get wkNewProgramSub => '週と日を一から組み立てる';

  @override
  String get wkImportPlanFile => 'プランファイル';

  @override
  String get wkImportPlanFileSub => '共有されたルーティンやプログラム';

  @override
  String get wkImportProgram => 'プログラムまたはSoreTodayの書き出しファイル';

  @override
  String get wkImportProgramSub => 'プログラムファイル、または旧アプリの全データ';

  @override
  String get wkImportHistory => '他のアプリの履歴';

  @override
  String get wkImportHistorySub => 'Hevy、Strong、FitNotes、Fitbod';

  @override
  String get wkSearch => '検索';

  @override
  String get wkSearchHint => 'ルーティンとプログラム';

  @override
  String wkSearchNothing(String query) {
    return '「$query」に一致するものはありません';
  }

  @override
  String get wkActiveProgram => '実行中';

  @override
  String get progressEmptyTitle => 'ここに成長が表示されます';

  @override
  String get progressEmptyBody =>
      'トレーニングを重ねると、グラフ、自己ベスト、筋肉ごとのボリューム、回復が埋まっていきます。体重とサイズは上からいつでも記録できます。';

  @override
  String get progressEmptyAction => '最初のワークアウトを始める';

  @override
  String gymChipToday(String name) {
    return '$name · 今日';
  }

  @override
  String get gymTodayTitle => '今日はどこでトレーニングしますか？';

  @override
  String get gymTodayYours => 'あなたのジム';

  @override
  String get gymTodayTravelling => '今日は旅行中';

  @override
  String gymUsualName(String name) {
    return '$name（いつものジム）';
  }

  @override
  String gymMakeUsual(String name) {
    return '「$name」をいつものジムにする';
  }

  @override
  String get gymTravelHotel => 'ホテルのジム';

  @override
  String get gymTravelOutdoors => '公園・屋外';

  @override
  String get gymTravelBodyweight => '器具なし';

  @override
  String smartTodayMinutes(int minutes) {
    return '約$minutes分';
  }

  @override
  String get smartTodaySetProfile => '目標を設定するともっと合った内容になります';

  @override
  String get smartTodayAdjust => '調整';

  @override
  String get todayPickDay => '別の日を選ぶ';

  @override
  String todayPickDayTitle(String unit, int week) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'サイクル$week',
      'other': '第$week週',
    });
    return '$_temp0：日を選ぶ';
  }

  @override
  String todayPickDayOption(String day, String status) {
    return '$day · $status';
  }

  @override
  String get todayModeProgram => 'プログラム';

  @override
  String get todayModeRoutine => 'ルーティン';

  @override
  String get todayModeSmart => 'スマート';

  @override
  String get todayNoProgramBody =>
      'どの日に、どの種目を、どのくらいの強度で行うか、プログラムが週ごとに計画します。既製のものを選ぶか、ルーティンやスマートワークアウトでトレーニングしましょう。';

  @override
  String get todayEmptyWorkoutHint => '空のワークアウトは種目なしで始まります。進めながら追加してください。';

  @override
  String get glanceStrength => '筋力';

  @override
  String glanceOf(int done, int total) {
    return '$done/$total';
  }

  @override
  String glanceDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '日',
    );
    return '$_temp0';
  }

  @override
  String get glanceMinutes => '分';

  @override
  String get glanceRecovery => '回復';

  @override
  String get glanceFresh => '回復済み';

  @override
  String get glanceAllReady => 'すべての筋肉が準備OK';

  @override
  String get glanceResting => '回復中';

  @override
  String get tabProgress => '成長';

  @override
  String get tabProfile => 'プロフィール';

  @override
  String get workoutsHistory => '履歴';

  @override
  String get exLinkLibrary => 'ライブラリの種目とリンク';

  @override
  String get exLinkedLibrary => 'ライブラリの種目';

  @override
  String get exUnlinkLibrary => 'リンクを解除';

  @override
  String get exLinkPickLibrary => 'ライブラリから種目を選ぶ';

  @override
  String get exHistoryAllWorkouts => 'すべてのワークアウト';

  @override
  String get exHistoryOutsidePrograms => 'プログラム外';

  @override
  String get exHistoryAllWeeks => 'すべての週';

  @override
  String get exHistoryFilterTitle => '表示するワークアウト';

  @override
  String get exHistoryWeekTitle => '週';

  @override
  String exHistoryWeek(int week) {
    return '第$week週';
  }

  @override
  String get libMuscleNeck => '首';

  @override
  String get libMuscleFrontDelts => '三角筋前部';

  @override
  String get libMuscleObliques => '腹斜筋';

  @override
  String get libMuscleSerratus => '前鋸筋';

  @override
  String get libMuscleAbductors => '外転筋';

  @override
  String get libMuscleHipFlexors => '腸腰筋';

  @override
  String get libRegionChest => '胸';

  @override
  String get libRegionBack => '背中';

  @override
  String get libRegionShoulders => '肩';

  @override
  String get libRegionArms => '腕';

  @override
  String get libRegionCore => '体幹';

  @override
  String get libRegionLegs => '脚';

  @override
  String get libRegionCardio => '有酸素';

  @override
  String get libRegionOther => 'その他';

  @override
  String get libEqBodyweight => '自重';

  @override
  String get libEqBarbell => 'バーベル';

  @override
  String get libEqDumbbell => 'ダンベル';

  @override
  String get libEqKettlebell => 'ケトルベル';

  @override
  String get libEqEzBar => 'EZバー';

  @override
  String get libEqTrapBar => 'トラップバー';

  @override
  String get libEqCable => 'ケーブル';

  @override
  String get libEqMachine => 'マシン';

  @override
  String get libEqSmithMachine => 'スミスマシン';

  @override
  String get libEqSledMachine => 'レッグプレス / ハック';

  @override
  String get libEqBand => 'トレーニングバンド';

  @override
  String get libEqPullUpBar => '懸垂バー';

  @override
  String get libEqDipStation => 'ディップスバー';

  @override
  String get libEqBench => 'ベンチ';

  @override
  String get libEqAddedWeight => '加重';

  @override
  String get libEqStabilityBall => 'バランスボール';

  @override
  String get libEqMedicineBall => 'メディシンボール';

  @override
  String get libEqBosu => 'BOSUボール';

  @override
  String get libEqFoamRoller => 'フォームローラー';

  @override
  String get libEqAbWheel => '腹筋ローラー';

  @override
  String get libEqRope => 'ロープ';

  @override
  String get libEqCardioMachine => '有酸素マシン';

  @override
  String get libEqOther => 'その他';

  @override
  String get libSourceAll => 'すべて';

  @override
  String get libSourceUsed => '使用済み';

  @override
  String get libSourceMine => '自分の種目';

  @override
  String get libSourceLibrary => 'ライブラリ';

  @override
  String get libFilterMuscle => '筋肉';

  @override
  String get libFilterEquipment => '器具';

  @override
  String get libFilterAllMuscles => 'すべての筋肉';

  @override
  String get libFilterAnyEquipment => 'すべての器具';

  @override
  String get libFilterClear => 'クリア';

  @override
  String get libNoMuscle => 'なし';

  @override
  String get libFieldSecondary => '補助的に使う筋肉';

  @override
  String get libChoose => '選ぶ';

  @override
  String get libDone => '完了';

  @override
  String get libSteps => 'やり方';

  @override
  String get libNoVideo => '動画はまだありません';

  @override
  String get libAddVideo => '動画リンクを追加';

  @override
  String get libVideoLink => '動画リンク';

  @override
  String get libVideoSheetBody => 'YouTubeのリンクを貼り付けると、種目にプレビューが表示されます。';

  @override
  String get libVideoHint => 'https://youtu.be/…';

  @override
  String get libVideoRemove => 'リンクを削除';

  @override
  String get libPickerTitle => '種目を選ぶ';

  @override
  String get libPickerRecent => '最近';

  @override
  String get libPickerOther => 'その他の種目';

  @override
  String get libPickerDetails => '種目の詳細';

  @override
  String libShowResults(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count種目を表示',
      zero: '種目なし',
    );
    return '$_temp0';
  }

  @override
  String libFilterMuscleCount(int count) {
    return '$countつの筋肉';
  }

  @override
  String libFilterEquipmentCount(int count) {
    return '器具 · $count';
  }

  @override
  String libStepCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countステップ',
    );
    return '$_temp0';
  }

  @override
  String libPickerCreate(String name) {
    return '「$name」を作成';
  }

  @override
  String get actionSave => '保存';

  @override
  String get actionDelete => '削除';

  @override
  String get statRecord => '自己ベスト';

  @override
  String statMinutes(int minutes) {
    return '$minutes分';
  }

  @override
  String statHoursMinutes(int hours, String minutes) {
    return '$hours時間$minutes分';
  }

  @override
  String statReps(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count回',
    );
    return '$_temp0';
  }

  @override
  String statWorkouts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ワークアウト$count回',
    );
    return '$_temp0';
  }

  @override
  String get statToday => '今日';

  @override
  String get statYesterday => '昨日';

  @override
  String statDaysAgo(int days) {
    return '$days日前';
  }

  @override
  String statCycleWeek(int cycle, int week) {
    return 'サイクル$cycle · 第$week週';
  }

  @override
  String get muscleChest => '胸';

  @override
  String get muscleBack => '背中';

  @override
  String get muscleLats => '広背筋';

  @override
  String get muscleMidBack => '背中中部';

  @override
  String get muscleLowerBack => '腰';

  @override
  String get muscleTraps => '僧帽筋';

  @override
  String get muscleShoulders => '肩';

  @override
  String get muscleSideDelts => '三角筋中部';

  @override
  String get muscleRearDelts => '三角筋後部';

  @override
  String get muscleBiceps => '上腕二頭筋';

  @override
  String get muscleTriceps => '上腕三頭筋';

  @override
  String get muscleForearms => '前腕';

  @override
  String get muscleAbs => '腹筋';

  @override
  String get muscleGlutes => '臀筋';

  @override
  String get muscleQuads => '大腿四頭筋';

  @override
  String get muscleHamstrings => 'ハムストリングス';

  @override
  String get muscleAdductors => '内転筋';

  @override
  String get muscleCalves => 'ふくらはぎ';

  @override
  String get muscleLegs => '脚';

  @override
  String get muscleFullBody => '全身';

  @override
  String get muscleCardio => '有酸素';

  @override
  String get muscleWeakPoint => '弱点';

  @override
  String get muscleOther => 'その他';

  @override
  String get exSearchHint => '種目を検索';

  @override
  String get exFilterUsed => '行ったことがある';

  @override
  String get exGroupAlphabet => '名前順';

  @override
  String get exGroupMuscle => '筋肉';

  @override
  String exCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count種目',
    );
    return '$_temp0';
  }

  @override
  String get exNeverDone => '未実施';

  @override
  String get exOwn => '自作';

  @override
  String get exArchived => '削除済み';

  @override
  String get exAdd => '新しい種目';

  @override
  String get exEdit => '種目を編集';

  @override
  String get exDelete => '種目を削除';

  @override
  String get exFieldName => '名前';

  @override
  String get exFieldNameHint => '例：ケーブルYレイズ';

  @override
  String get exFieldMuscle => '筋群';

  @override
  String get exFieldPhoto => '写真';

  @override
  String get exPhotoChange => '変更';

  @override
  String get exPhotoRemove => '削除';

  @override
  String get exPhotoNotSaved => '種目は保存しましたが、写真は保存できませんでした。もう一度写真を追加してください。';

  @override
  String get exPhotoShow => '写真を表示';

  @override
  String get exPhotoPrivacy =>
      'このスマートフォンだけに保存されます。同期されず、このアプリのバックアップや書き出しにも含まれません。';

  @override
  String get exFieldVideo => '動画リンク';

  @override
  String get exFieldVideoHint => 'YouTubeのリンク（任意）';

  @override
  String get exFieldMeasure => '記録方法';

  @override
  String get exMeasureWeight => '重量 × レップ';

  @override
  String get exMeasureTime => '時間';

  @override
  String get exMeasureText => 'テキスト';

  @override
  String get exMeasureWeightHelp => '重量とレップ数。';

  @override
  String get exMeasureTimeHelp => 'レップ数の代わりに秒数（例：プランク）。';

  @override
  String get exMeasureTextHelp => '重量の代わりに言葉（例：バンドの色）。';

  @override
  String get exMeasureChoice => 'リスト';

  @override
  String get exMeasureChoiceHelp =>
      'セットごとの負荷を自分のリストから選びます（例：バンドの色）。レップ数は数字のままです。';

  @override
  String get choiceValues => '値（順番どおり）';

  @override
  String get choiceLaterIs => 'リストの下にいくほど';

  @override
  String get choiceHarder => 'きつい';

  @override
  String get choiceEasier => '楽';

  @override
  String get choiceAdd => '値を追加';

  @override
  String get choiceNewHint => '新しい値（例：緑）';

  @override
  String get choiceLabelHint => '名前';

  @override
  String choiceRemove(String label) {
    return '「$label」を削除';
  }

  @override
  String choiceColour(String label) {
    return '「$label」の色';
  }

  @override
  String get choiceNoColour => '色なし';

  @override
  String get choiceEmpty => '選択肢になる値を順番に追加してください。';

  @override
  String get choiceUseSaved => 'リストを使う';

  @override
  String get choiceSave => 'リストを保存';

  @override
  String get choiceSaveTitle => 'このリストを保存';

  @override
  String get choiceSaveBody => '保存したリストはどのプランでも使えます。プランごとに独自のコピーを持ちます。';

  @override
  String get choiceSaveName => 'リスト名';

  @override
  String choiceSaved(String name) {
    return '「$name」として保存しました';
  }

  @override
  String get choiceBuiltIn => '内蔵';

  @override
  String get choiceYourLists => '自分のリスト';

  @override
  String get choiceResistanceBands => 'トレーニングバンド（色）';

  @override
  String get choiceAssistanceBands => 'アシストバンド（色）';

  @override
  String choiceListSummary(int count, String direction) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '値$count件 · $direction',
    );
    return '$_temp0';
  }

  @override
  String get choiceHarderDown => '下にいくほどきつい';

  @override
  String get choiceEasierDown => '下にいくほど楽';

  @override
  String choiceDeleteSaved(String name) {
    return '「$name」を削除';
  }

  @override
  String get choicePick => '値を選ぶ';

  @override
  String get choiceNoList => 'この種目にはまだリストがありません。プランで値を追加してください。';

  @override
  String get choiceClear => 'クリア';

  @override
  String choiceTip(int reps, String from, String value) {
    return '前回は$fromで$reps回：$valueを試しましょう';
  }

  @override
  String get choiceRecordHardest => '最もきつい値';

  @override
  String get choiceRecordMostReps => '値ごとの最多レップ';

  @override
  String get choiceProgressHint => '各ワークアウトで最もきつい値。高いほどきつくなります。';

  @override
  String choiceRepsAt(int reps) {
    return '$reps回';
  }

  @override
  String get exNameRequired => '種目に名前を付けてください';

  @override
  String get exVideoInvalid => 'リンクではないようです';

  @override
  String exDeleteTitle(String name) {
    return '「$name」を削除しますか？';
  }

  @override
  String get exDeleteBody => '種目リストから消えます。この種目を行ったワークアウトはそのままです。';

  @override
  String get exEmptyTitle => '種目はまだありません';

  @override
  String get exEmptyBody => 'プログラムをインポートするか、自分の種目を追加してください。';

  @override
  String get exNoMatchTitle => '見つかりませんでした';

  @override
  String get exNoMatchBody => '別の名前で検索するか、フィルターを解除してください。';

  @override
  String get exClearFilters => 'フィルターを解除';

  @override
  String get exWatchVideo => '動画を見る';

  @override
  String get exOpenVideo => '動画を開く';

  @override
  String get exCoachNote => 'プログラムより';

  @override
  String get exAlternatives => '代替種目';

  @override
  String get exNotes => '自分のメモ';

  @override
  String get exAddNote => 'メモを追加';

  @override
  String get exEditNote => 'メモを編集';

  @override
  String get exNoteHint => 'シートの高さ、グリップ、注意点など…';

  @override
  String get exNoNotes => 'マシンの設定、グリップ、意識することを次回のために書いておきましょう。';

  @override
  String get exNoteEdited => '編集済み';

  @override
  String get exDeleteNote => 'メモを削除';

  @override
  String exShowAllNotes(int count) {
    return 'すべて表示（$count）';
  }

  @override
  String get exShowLess => '表示を減らす';

  @override
  String get exRecords => '自己ベスト';

  @override
  String get exRecordWeight => '最重量';

  @override
  String get exRecordOneRm => '推定1RM';

  @override
  String get exRecordReps => '最多レップ';

  @override
  String get exRecordVolume => '最高ボリューム';

  @override
  String get exProgress => '成長';

  @override
  String get exChartOneRm => '推定1RM';

  @override
  String get exChartTopSet => 'トップセット';

  @override
  String get exChartVolume => 'ボリューム';

  @override
  String get exChartNeedsData => 'もう一度行うと、ここに推移が表示されます。';

  @override
  String get exChartNoData => '重量の記録はまだありません。';

  @override
  String get exHistory => '履歴';

  @override
  String get exNoHistoryTitle => 'まだ実施していません';

  @override
  String get exNoHistoryBody => 'この種目を記録すると、すべてのセットがここに表示されます。';

  @override
  String get histViewWorkouts => 'ワークアウト';

  @override
  String get histViewCalendar => 'カレンダー';

  @override
  String get histViewProgress => '成長';

  @override
  String get histThisWeek => '今週';

  @override
  String get histThisMonth => '今月';

  @override
  String get histTotal => '合計';

  @override
  String histRecords(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '自己ベスト$count件',
    );
    return '$_temp0';
  }

  @override
  String get histUnfinished => '未完了';

  @override
  String get histEmptyTitle => 'ワークアウトはまだありません';

  @override
  String get histEmptyBody => '終えたワークアウトがここに並び、セット、自己ベスト、これまでの成長を確認できます。';

  @override
  String get histEmptyImport => '過去のワークアウトをインポート';

  @override
  String get histNoWorkoutThatDay => 'この日のワークアウトはありません。';

  @override
  String get histPrevMonth => '前の月';

  @override
  String get histNextMonth => '次の月';

  @override
  String get histTrainingDays => 'トレーニング日';

  @override
  String get histPerWeek => '週の日数';

  @override
  String get histStreak => '連続週数';

  @override
  String get histExercisesTrained => '種目';

  @override
  String get histWeeklyVolume => '週間ボリューム';

  @override
  String get histWeeklyVolumeSub => '重量 × レップ、直近12週間';

  @override
  String get histConsistency => '継続度';

  @override
  String get histConsistencySub => '週ごとのトレーニング日数';

  @override
  String histDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count日',
    );
    return '$_temp0';
  }

  @override
  String get histMuscleSets => '筋群ごとのセット数';

  @override
  String get histRangeThisWeek => '今週';

  @override
  String get histRangeLastWeek => '先週';

  @override
  String get histRangeFourWeeks => '4週間';

  @override
  String get histMuscleFourWeeksSub => '直近4週間の週平均';

  @override
  String get histMuscleNone => 'この期間のセットはありません。';

  @override
  String get actTitle => 'アクティビティ';

  @override
  String get actWorkouts => 'ワークアウト';

  @override
  String get actPerWeek => '週あたり';

  @override
  String get actCurrentRun => '現在の連続記録';

  @override
  String get actLongestRun => '最長の連続記録';

  @override
  String actWeeks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '週連続',
    );
    return '$_temp0';
  }

  @override
  String get actYearEmpty => 'この年のワークアウトはありません。';

  @override
  String get actTapDay => 'マップの日をタップすると、その日のワークアウトが表示されます。';

  @override
  String actDaySets(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'メイン$countセット',
    );
    return '$_temp0';
  }

  @override
  String get actOlderYear => '前の年';

  @override
  String get actNewerYear => '次の年';

  @override
  String get actLegendHint => '濃さはメインセット数を表します';

  @override
  String get actLegendFewer => '少なく';

  @override
  String get actLegendMore => '多く';

  @override
  String actCardYear(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '今年のワークアウト$count回',
    );
    return '$_temp0';
  }

  @override
  String actCardRun(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count週連続',
      zero: '連続記録なし',
    );
    return '$_temp0';
  }

  @override
  String get volTitle => '筋肉ごとのボリューム';

  @override
  String get volRangeCustom => 'カスタム';

  @override
  String get volAveragePerWeek => '週平均';

  @override
  String get volMuscles => '筋肉';

  @override
  String get volSetsPerWeek => '週のセット数 · 以前との比較';

  @override
  String get volRangeHint =>
      '薄い帯は週10〜20セットを示します。筋肉を大きくしたい人の多くがこの範囲です。あくまで目安で、最適な量はトレーニングによって異なります。';

  @override
  String get volNotTrained => 'この期間は実施なし';

  @override
  String get volHowTitle => 'セットの数え方';

  @override
  String get volHowBody =>
      'メインセットは、種目の主働筋に1セット、補助筋に0.5セットとして数えます。ドロップセットなど前のセットに続くものは0.5、ウォームアップは数えません。限界まで行ったセットも同じ数え方です。';

  @override
  String get volLegendUnit => 'セット/週';

  @override
  String volSourcesTotal(String sets) {
    return 'この期間は$setsセット';
  }

  @override
  String get volSourcesNone => 'この期間、この筋肉を鍛えた種目はありません。';

  @override
  String get volSourcesExercises => '種目';

  @override
  String get volSourcesWorkouts => 'ワークアウト';

  @override
  String volSets(String sets) {
    return '$setsセット';
  }

  @override
  String get volCardNone => '今週のセットはまだありません。';

  @override
  String volCardTop(String muscles) {
    return '今週：$muscles';
  }

  @override
  String get histDuration => '所要時間';

  @override
  String get histSetsLabel => 'セット';

  @override
  String get histVolume => 'ボリューム';

  @override
  String get histRecordsLabel => '自己ベスト';

  @override
  String get histEditWorkout => 'ワークアウトを編集';

  @override
  String get histDeleteWorkout => 'ワークアウトを削除';

  @override
  String get histDeleteTitle => 'このワークアウトを削除しますか？';

  @override
  String histDeleteBody(int sets) {
    return '記録したすべてのセット（$sets）も削除されます。この操作は取り消せません。';
  }

  @override
  String get histNotFound => 'このワークアウトはもうありません。';

  @override
  String get histNoteThatDay => 'その日のメモ';

  @override
  String get histWorkoutDeleted => 'ワークアウトを削除しました';

  @override
  String get tabExercises => '種目';

  @override
  String get effortRir => 'RIR';

  @override
  String get effortRpe => 'RPE';

  @override
  String rpeTarget(String rpe) {
    return 'RPE $rpe';
  }

  @override
  String get editRpeTooltip => '強度の目標（RPE）';

  @override
  String get editRpeNone => 'RPEなし';

  @override
  String get editRpeNoneLong => 'RPEの目標なし';

  @override
  String get editRpeFailure => 'RPE 10 · 限界まで';

  @override
  String tipDeloadBannerRpe(String rpe) {
    return 'ディロード · RPE $rpe以下。今日は軽めに。';
  }

  @override
  String get genRpe => 'RPEの目標';

  @override
  String get smartTitle => 'スマートワークアウト';

  @override
  String get smartTodayCard => '今日は何を鍛える？';

  @override
  String get smartTodayCardBody => 'ジム、目標、回復状況に合わせたメニュー';

  @override
  String get smartChoice => '今日';

  @override
  String get smartChoiceAuto => 'おすすめ';

  @override
  String get smartChoiceMuscles => '筋肉を選ぶ';

  @override
  String get smartMusclesTitle => '鍛える筋肉';

  @override
  String get smartMusclesDone => '完了';

  @override
  String get smartMusclesNone => '未選択';

  @override
  String smartMusclesMore(String names, int count) {
    return '$names ほか$count件';
  }

  @override
  String smartWhyAuto(String day) {
    return '$dayのおすすめ：回復済みで、今週の残りが最も多い筋肉';
  }

  @override
  String smartWhySplit(String day) {
    return '「$day」の日';
  }

  @override
  String get smartWhyMuscles => '選んだ筋肉';

  @override
  String smartTargetShort(int percent, int sets, int target) {
    return '$percent% · $sets/$targetセット';
  }

  @override
  String get smartTargetLegend => '回復率 · 今週のメインセット数/週の目標';

  @override
  String smartEstimate(int minutes, int available) {
    return '約$minutes分（使える時間$available分）';
  }

  @override
  String get smartSupersets => '時間内に収まるよう、種目をスーパーセットにまとめました';

  @override
  String smartLoad(String weight, String unit) {
    return '$weight $unit';
  }

  @override
  String get smartLoadProgression => '次のステップ';

  @override
  String get smartLoadMax => 'ベストセットから';

  @override
  String get smartLoadRelated => '似た種目から';

  @override
  String get smartLoadStarter => '初めての種目、軽めから';

  @override
  String smartFirstNote(String weight) {
    return '初めての種目：$weightくらいから始めて、あと2回できる余裕が残る重量を見つけましょう。';
  }

  @override
  String get smartActions => '種目のオプション';

  @override
  String smartSupersetTag(String group) {
    return 'スーパーセット$group';
  }

  @override
  String get smartActionSets => 'セット数を変更';

  @override
  String get smartActionUp => '上へ移動';

  @override
  String get smartActionDown => '下へ移動';

  @override
  String get smartActionLess => 'おすすめを減らす';

  @override
  String get smartActionNever => '今後おすすめしない';

  @override
  String get smartSetsTitle => 'メインセット';

  @override
  String get smartAdd => '種目を追加';

  @override
  String get smartSaveRoutine => 'ルーティンとして保存';

  @override
  String get smartSaved => 'ルーティンに保存しました';

  @override
  String smartLessDone(String name) {
    return '「$name」のおすすめを減らします';
  }

  @override
  String smartNeverDone(String name) {
    return '「$name」は今後おすすめしません';
  }

  @override
  String get smartConditioning => 'コンディショニング';

  @override
  String smartConditioningLine(int minutes) {
    return '最後に有酸素$minutes分';
  }

  @override
  String get smartCardioWarmUp => 'ウォームアップの有酸素';

  @override
  String smartCardioWarmUpLine(int minutes) {
    return '筋トレ前に軽く$minutes分';
  }

  @override
  String get smartCardioZone2 => 'ゾーン2の有酸素';

  @override
  String smartCardioZone2Line(int minutes) {
    return '最後にゾーン2で楽に$minutes分';
  }

  @override
  String get smartCardioAdd => '有酸素を追加';

  @override
  String get smartCardioChoose => 'このワークアウトの有酸素';

  @override
  String get smartCardioAuto => '目標に合わせて提案';

  @override
  String get smartCardioAutoHint => '目標と使える時間から選びました';

  @override
  String get smartCardioWarmUpHint => '最初の種目の前に軽く数分';

  @override
  String get smartCardioFinisherHint => '筋トレ後に短くきつめ。脚が疲れていれば軽めにします';

  @override
  String get smartCardioZone2Hint => '持久力と脂肪燃焼のために楽に15〜20分';

  @override
  String get smartCardioNone => '有酸素なし';

  @override
  String get smartAdaptedTitle => '今日のプログラムを、このジムに合わせて調整';

  @override
  String smartAdaptedBody(String day, String program, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '「$program」の$day：同じ筋肉と同じセット数で、$count種目をこのジムにあるものに入れ替えました。',
    );
    return '$_temp0';
  }

  @override
  String smartAdaptedPaused(String day, String program) {
    return '「$program」の$day：プログラムは一時停止中のため、単独のワークアウトとして行います。';
  }

  @override
  String smartAdaptedSwap(String from, String to) {
    return '$from → $to';
  }

  @override
  String get smartAdaptedStart => '調整した内容で始める';

  @override
  String get smartProfileHint => '目標と経験を設定すると、より合った内容になります';

  @override
  String smartGoal(String goal) {
    return '目標：$goal';
  }

  @override
  String smartWorkoutName(String title) {
    return 'スマート · $title';
  }

  @override
  String get profileTitle => 'トレーニングプロフィール';

  @override
  String get profileGoal => '目標';

  @override
  String get profileGoalLoseFat => '脂肪を落とす';

  @override
  String get profileGoalGeneralFitness => '全体的な体力づくり';

  @override
  String get profileGoalBuildMuscle => '筋肉をつける';

  @override
  String get profileGoalGetStronger => '強くなる';

  @override
  String get profileLevel => '経験';

  @override
  String get profileLevelBeginner => '初心者';

  @override
  String get profileLevelIntermediate => '中級者';

  @override
  String get profileLevelAdvanced => '上級者';

  @override
  String get profileDays => '週の日数';

  @override
  String get profileMinutes => '普段の長さ';

  @override
  String get profileSplit => '分割法';

  @override
  String get profileSplitAuto => '自動';

  @override
  String get profileSplitFullBody => '全身';

  @override
  String get profileSplitUpperLower => '上半身 / 下半身';

  @override
  String get profileSplitPushPullLegs => 'プッシュ / プル / 脚';

  @override
  String profileSplitAutoHint(String split, int days) {
    return '自動：週$days日の場合は$split';
  }

  @override
  String get profileRir => 'メインセットの強度目標';

  @override
  String get profileRirHint => 'メインセットにRIR（またはRPE）の目標が付きます。ウォームアップには付きません。';

  @override
  String get profileVariety => '種目のバリエーション';

  @override
  String get profileVarietyLow => '低';

  @override
  String get profileVarietyMedium => '中';

  @override
  String get profileVarietyHigh => '高';

  @override
  String get profileVarietyHint => '低はいつもの種目を維持し、高は毎回入れ替えます';

  @override
  String get profileExercises => '種目の好み';

  @override
  String get profileExercisesEmpty => 'スマートワークアウトで種目に印を付けられます：お気に入り、控えめ、なし。';

  @override
  String get profilePrefFavorite => 'お気に入り';

  @override
  String get profilePrefLess => '控えめ';

  @override
  String get profilePrefNever => 'なし';

  @override
  String get profilePrefClear => '指定なし';

  @override
  String get profileSettingsGroup => 'トレーニング';

  @override
  String profileSettingsSubtitle(String goal, int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$goal · 週$days日',
    );
    return '$_temp0';
  }

  @override
  String get settingsDistanceUnit => '距離の単位';

  @override
  String get settingsDistanceKm => 'キロメートル（km）';

  @override
  String get settingsDistanceMi => 'マイル（mi）';

  @override
  String get settingsWeightStep => '提案する重量の刻み';

  @override
  String get settingsWeightStepUsual => '自動';

  @override
  String get settingsWeightStepHint =>
      '提案する重量（ウォームアップ、漸進、スマートワークアウト、ウォッチ）はこの刻みに丸められます。1kgにすると17.5kgは提案されません。「自動」ではジムの重量、次にプレート、最後に2.5kg（5lb）を使います。ジムに登録した重量は常に優先されます。重量は自由に入力でき、記録は変わりません。';

  @override
  String get settingsDistanceHint => '距離は常にメートルで保存されます。単位を選ぶまでは、重量の単位に合わせます。';

  @override
  String get settingsTrackEffort => '強度を記録（RIR/RPE）';

  @override
  String get settingsTrackEffortOn => 'プランに目標があるメインセットで、あと何回できたかを聞きます。';

  @override
  String get settingsTrackEffortOff =>
      'アプリでもウォッチでも、強度の列、目標、質問は表示されません。成長はレップ数と重量で判断します。以前記録した強度は残ります。';

  @override
  String get planEffortLabel => '強度の記録（RIR/RPE）';

  @override
  String get planEffortSetting => '設定と同じ';

  @override
  String get planEffortOn => 'オン';

  @override
  String get planEffortOff => 'オフ';

  @override
  String get planEffortSettingOnHelp => '設定に従います（現在オン）。';

  @override
  String get planEffortSettingOffHelp => '設定に従います（現在オフ）。';

  @override
  String get planEffortOnHelp => '設定にかかわらず、ここではメインセットに強度を表示し、記録を求めます。';

  @override
  String get planEffortOffHelp =>
      'ここでは強度の目標も質問もありません。成長はレップ数と重量で判断します。設定済みの目標は残ります。';

  @override
  String get settingsEffortScale => '強度の尺度';

  @override
  String get settingsEffortRir => 'RIR';

  @override
  String get settingsEffortRpe => 'RPE';

  @override
  String get settingsEffortHint =>
      'RIRはあと何回できたか、RPEはきつさを10段階で表します。RPEは10からRIRを引いた値なので、RIR 2はRPE 8です。切り替えても変わるのは表示と入力方法だけで、記録は変わりません。';

  @override
  String get columnTime => '時間';

  @override
  String cardioPace(String pace, String unit) {
    return '$pace /$unit';
  }

  @override
  String cardioSpeed(String speed, String unit) {
    return '$speed $unit/時';
  }

  @override
  String get cardioTimeHint => '分:秒';

  @override
  String get stopwatchStart => 'ストップウォッチを開始';

  @override
  String get stopwatchStop => 'ストップウォッチを停止';

  @override
  String get inputCardio => '有酸素';

  @override
  String get inputDistance => '時間 + 距離';

  @override
  String get exMeasureDistance => '時間と距離';

  @override
  String get exMeasureDistanceHelp => 'ラン、バイク、ローイングなどの有酸素。ペースと速度は自動で計算します。';

  @override
  String get editCardioTimeHint => '時間（例：20:00）';

  @override
  String editDistanceHint(String unit) {
    return '距離（$unit）';
  }

  @override
  String get exRecordDistance => '最長距離';

  @override
  String get exRecordDuration => '最長時間';

  @override
  String get exRecordPace => '最高ペース';

  @override
  String get exChartDistance => '距離';

  @override
  String get exChartDuration => '時間';

  @override
  String get exChartPace => 'ペース';

  @override
  String get exChartNoCardio => '時間も距離もまだ記録されていません。';

  @override
  String get summaryDistance => '距離';

  @override
  String get summaryCardioTime => '有酸素の時間';

  @override
  String get histDistance => '距離';

  @override
  String get webToolsTitle => 'MCPとAPI';

  @override
  String get webToolsSubtitle => 'アシスタントの接続やAPIキーの作成はウェブで';

  @override
  String get webToolsFailed => 'ウェブページを開けませんでした。オンラインのときにもう一度お試しください。';

  @override
  String get cardioTitle => '有酸素';

  @override
  String get cardioTodayTitle => '今日の有酸素';

  @override
  String get cardioWeekTitle => '今週';

  @override
  String get cardioProgressTitle => '有酸素の成長';

  @override
  String get cardioStartSession => 'セッションを開始';

  @override
  String get cardioOptional => '任意';

  @override
  String get cardioSettingsTitle => '有酸素の設定';

  @override
  String get cardioSettingsOpen => '有酸素の設定';

  @override
  String cardioSessionTitle(String type, String modality) {
    return '$type · $modality';
  }

  @override
  String cardioMinutes(int minutes) {
    return '$minutes分';
  }

  @override
  String get cardioModRun => '屋外ラン';

  @override
  String get cardioModTreadmill => 'トレッドミル';

  @override
  String get cardioModRowing => 'ローイングマシン';

  @override
  String get cardioModBike => 'エアロバイク';

  @override
  String get cardioModAirBike => 'エアバイク';

  @override
  String get cardioModElliptical => 'クロストレーナー';

  @override
  String get cardioModStairs => 'ステアクライマー';

  @override
  String get cardioModSkiErg => 'スキーエルゴ';

  @override
  String get cardioModJumpRope => '縄跳び';

  @override
  String get cardioModWalk => 'ウォーキング';

  @override
  String get cardioTypeEasy => '楽に';

  @override
  String get cardioTypeLong => 'ロング';

  @override
  String get cardioTypeTempo => 'テンポ';

  @override
  String get cardioTypeIntervals => 'インターバル';

  @override
  String get cardioTypeHills => '坂道';

  @override
  String get cardioTypeHiit => 'HIIT';

  @override
  String get cardioTypeRecoveryWalk => 'リカバリーウォーク';

  @override
  String get cardioTypeRunWalk => 'ラン/ウォーク';

  @override
  String get cardioSegWarmup => 'ウォームアップ';

  @override
  String get cardioSegSteady => '一定ペース';

  @override
  String get cardioSegWork => 'ワーク';

  @override
  String get cardioSegRecovery => 'リカバリー';

  @override
  String get cardioSegCooldown => 'クールダウン';

  @override
  String get cardioSegRun => 'ラン';

  @override
  String get cardioSegWalk => 'ウォーキング';

  @override
  String cardioEffort(int effort) {
    return '強度 $effort/10';
  }

  @override
  String cardioZone(int zone) {
    return 'ゾーン$zone';
  }

  @override
  String cardioIncline(String incline) {
    return '傾斜$incline %';
  }

  @override
  String cardioRepeats(int count, String what) {
    return '$count × $what';
  }

  @override
  String get cardioWhyHard => '今週はきついセッションを行うタイミングです。';

  @override
  String get cardioWhyEasy => '楽な有酸素が土台を作ります。';

  @override
  String get cardioWhyLegs => '筋トレで脚がまだ疲れているので、今日は脚をいたわって楽に行います。';

  @override
  String get cardioWhyBeforeKey => '大事な予定が近いので、今日は脚をいたわって楽に行います。';

  @override
  String get cardioWhyPlanned => '今日のプランに入っています。';

  @override
  String get cardioWhyAfterHard => '昨日がきつかったので、今日は楽に行います。';

  @override
  String get cardioWhyWeekDone => '今週の有酸素は完了しました。これは追加分です。';

  @override
  String get cardioWhyRunWalk => 'ラン/ウォークプランの次のステップです。';

  @override
  String get cardioPacesOwn => '最近の結果から計算したペース';

  @override
  String get cardioPacesDefault => 'ランを記録するまでは初心者向けのペース';

  @override
  String get cardioByEffort => '体感で調整：距離のあるセッションを記録するとペースが出ます';

  @override
  String cardioWeekSessions(int done, int total) {
    return '$done/$total回';
  }

  @override
  String cardioWeekMinutes(int done, int total) {
    return '$done/$total分';
  }

  @override
  String cardioWeekStreak(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'これまで$count週連続',
      zero: '最初の週',
    );
    return '$_temp0';
  }

  @override
  String get cardioMixHard => 'きつめ';

  @override
  String get cardioMixEasy => '楽に';

  @override
  String get cardioTrainOn => '使うもの';

  @override
  String get cardioSuggested => 'おすすめ';

  @override
  String get cardioGoal => '目標';

  @override
  String get cardioGoalLoseFat => '脂肪を落とす';

  @override
  String get cardioGoalFitness => '全体的な体力づくり';

  @override
  String get cardioGoalMuscle => '筋肉をつける';

  @override
  String get cardioGoalStrength => '強くなる';

  @override
  String get cardioFocus => 'ランニング';

  @override
  String get cardioFocusKeepFit => '体力を保つ';

  @override
  String get cardioFocusBeginner => 'ランニングを始める';

  @override
  String get cardioFocus5k => '5 km';

  @override
  String get cardioFocus10k => '10 km';

  @override
  String get cardioFavouriteAny => '指定なし';

  @override
  String get cardioActivitiesIDo => '自分がするアクティビティ';

  @override
  String get cardioActivitiesIDoLine => '提案と計画の対象はこれだけです。ほかのものも手動で始められます。';

  @override
  String get cardioActivitiesAll => 'すべて';

  @override
  String cardioActivitiesAllBut(String name) {
    return '「$name」以外すべて';
  }

  @override
  String cardioActivitiesCount(int done, int all) {
    return '$done/$all';
  }

  @override
  String get cardioSettingsRowAll => 'すべてのアクティビティ';

  @override
  String cardioSettingsRowCount(int done, int all) {
    return '$done/$all件のアクティビティ';
  }

  @override
  String get cardioSave => '保存';

  @override
  String cardioSegmentOf(int index, int total) {
    return '区間$index/$total';
  }

  @override
  String cardioNextSegment(String what) {
    return '次：$what';
  }

  @override
  String get cardioLastSegment => '最後の区間';

  @override
  String get cardioTimerStart => '開始';

  @override
  String get cardioTimerPause => '一時停止';

  @override
  String get cardioTimerResume => '再開';

  @override
  String get cardioTimerNext => '次へ';

  @override
  String get cardioTimerDone => '全区間完了';

  @override
  String cardioTimerLeft(String time) {
    return '残り$time';
  }

  @override
  String cardioTimerGo(String distance) {
    return '$distance進む';
  }

  @override
  String get cardioDetails => '詳細';

  @override
  String get cardioDetailsTitle => '有酸素の詳細';

  @override
  String get cardioDetailsFor => '対象';

  @override
  String get cardioWholeSession => 'セッション全体';

  @override
  String cardioSegmentNumber(int index) {
    return '区間$index';
  }

  @override
  String get cardioInclineField => '傾斜 %';

  @override
  String get cardioLevelField => 'レベル';

  @override
  String get cardioCadenceField => 'ケイデンス';

  @override
  String get cardioStrokeRateField => 'ストロークレート';

  @override
  String get cardioHeartRateField => '平均心拍数';

  @override
  String get cardioCaloriesField => 'カロリー';

  @override
  String get cardioDetailsSaved => '詳細を保存しました';

  @override
  String get cardioStatsTime => '週あたりの時間';

  @override
  String get cardioStatsDistance => '週あたりの距離';

  @override
  String get cardioStatsPace => 'ペース';

  @override
  String get cardioStatsBest => 'ベスト記録';

  @override
  String get cardioStatsLongest => '最長';

  @override
  String get cardioStatsFarthest => '最長距離';

  @override
  String get cardioStatsByModality => '種類別';

  @override
  String cardioStatsSessions(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count回',
    );
    return '$_temp0';
  }

  @override
  String get cardioNoHistory => '有酸素の記録はまだありません';

  @override
  String get cardioNoHistoryBody => '今日のセッションを行うと、ここに成長が表示されます。';

  @override
  String cardioHistoryCardLine(int minutes) {
    return '今週の有酸素$minutes分';
  }

  @override
  String get cardioHistoryCardNone => '今週の有酸素はまだありません';

  @override
  String cardioDistanceLabel(String distance) {
    return '$distance';
  }

  @override
  String get cardioHalfMarathon => 'ハーフマラソン';

  @override
  String get cardioStartFailed => 'セッションを開始できませんでした';

  @override
  String get cardioModSwim => '水泳';

  @override
  String get cardioModCycle => '屋外サイクリング';

  @override
  String get cardioModHike => 'ハイキング';

  @override
  String get cardioModOther => 'その他のアクティビティ';

  @override
  String get cardioPacesDefaultSwim => '水泳を記録するまでは初心者向けのペース';

  @override
  String get cardioElevationField => '獲得標高（m）';

  @override
  String get cardioPoolField => 'プールの長さ（m）';

  @override
  String get cardioLapsField => '本数';

  @override
  String get cardioStrokeField => '泳法';

  @override
  String get cardioEffortField => '強度（1〜10）';

  @override
  String get cardioStrokeFreestyle => '自由形';

  @override
  String get cardioStrokeBreaststroke => '平泳ぎ';

  @override
  String get cardioStrokeBackstroke => '背泳ぎ';

  @override
  String get cardioStrokeButterfly => 'バタフライ';

  @override
  String get cardioStrokeMixed => 'ミックス';

  @override
  String get cardioLogSession => 'セッションを記録';

  @override
  String get cardioLogTitle => 'セッションを記録';

  @override
  String get cardioLogActivity => 'アクティビティ';

  @override
  String get cardioLogName => '何をしましたか？';

  @override
  String get cardioLogNameHint => 'サッカー、テニス、ヨガ、クライミングなど…';

  @override
  String get cardioLogTime => '時間（分、または1:05:00）';

  @override
  String cardioLogDistance(String unit) {
    return '距離（$unit）';
  }

  @override
  String get cardioLogToday => '今日';

  @override
  String get cardioLogYesterday => '昨日';

  @override
  String get cardioLogMissing => 'かかった時間を入力してください。';

  @override
  String get cardioLogNameMissing => 'アクティビティ名を入力してください。';

  @override
  String cardioLogSaved(String name) {
    return '「$name」を記録しました';
  }

  @override
  String get cardioLogFailed => 'セッションを記録できませんでした。もう一度お試しください。';

  @override
  String get tipDeloadBannerPlain => 'ディロード · 今日は軽めに。';

  @override
  String tipIntroBanner(String rir) {
    return '導入週 · RIR $rir以上。限界まで十分に余裕を残しましょう。';
  }

  @override
  String tipIntroBannerRpe(String rpe) {
    return '導入週 · RPE $rpe以下。限界まで十分に余裕を残しましょう。';
  }

  @override
  String get tipIntroBannerPlain => '導入週 · 限界まで十分に余裕を残しましょう。';

  @override
  String get tipIntro => '導入週、重量は上げない';

  @override
  String rirAtLeast(String rir) {
    return 'RIR $rir+';
  }

  @override
  String rpeAtMost(String rpe) {
    return 'RPE ≤$rpe';
  }

  @override
  String get weekKindTitle => '週の種類';

  @override
  String get weekKindNormal => '通常';

  @override
  String get weekKindIntro => '導入';

  @override
  String get weekKindDeload => 'ディロード';

  @override
  String get weekKindNormalHelp => 'プランの強度目標どおりにトレーニングします。成長を記録します。';

  @override
  String get weekKindIntroHelp => '軽めの最初の週。強度目標より十分に余裕を残します。未達扱いはなく、重量も上がりません。';

  @override
  String get weekKindDeloadHelp => '回復のための軽めの週。重量を下げます。未達や後退とは扱いません。';

  @override
  String get weekKindLooksLighter => '今週の目標は先週より軽くなっています。ディロードですか？';

  @override
  String weekKindThisWeek(String unit) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'このサイクル',
      'other': 'この週',
    });
    return '$_temp0';
  }

  @override
  String get historyIntroWeekNote => '導入週に実施：成長には数えません。';

  @override
  String get historyDeloadWeekNote => 'ディロード週に実施：成長には数えません。';

  @override
  String weeklyProgressEasy(String kind) {
    return '$kind週';
  }

  @override
  String get editLoggedSet => 'セットを編集';

  @override
  String get gpsTrack => 'GPSで記録';

  @override
  String get gpsTrackWhy =>
      '距離を測り、ルートを描きます。位置情報を読み取るのはこのセッションの記録中だけで、ルートはこのスマートフォンに残ります。';

  @override
  String get gpsAskFailed => 'GPSで記録するには位置情報へのアクセスが必要です。';

  @override
  String get gpsDenied => 'Sore Todayの位置情報アクセスがオフです。設定で許可するか、距離を手動で記録してください。';

  @override
  String get gpsReduced =>
      '「正確な位置情報」がオフのため、ルートが大きくずれます。設定でオンにするか、距離を手動で記録してください。';

  @override
  String get gpsServicesOff =>
      'このスマートフォンの位置情報サービスがオフです。設定でオンにするか、距離を手動で記録してください。';

  @override
  String get gpsNoBackground =>
      'このスマートフォンでは、画面ロック中のルートを記録できません。Sore Todayを開いたままにするか、距離を手動で記録してください。';

  @override
  String get gpsLost => '位置情報アクセスがオフになったため、GPSが停止しました。残りは手動で記録してください。';

  @override
  String get gpsOpenSettings => '設定を開く';

  @override
  String get gpsByHand => '手動で記録';

  @override
  String get gpsAutoPause => '止まったら自動で一時停止';

  @override
  String get gpsAutoPaused => '自動一時停止中';

  @override
  String get gpsWaiting => 'GPSを待っています…';

  @override
  String get gpsWeak => 'GPSの信号が弱い';

  @override
  String get gpsOk => 'GPS';

  @override
  String get gpsDistance => '距離';

  @override
  String get gpsMovingTime => '移動時間';

  @override
  String get gpsPace => 'ペース';

  @override
  String get gpsAvgPace => '平均ペース';

  @override
  String get gpsSpeed => '速度';

  @override
  String get gpsAvgSpeed => '平均速度';

  @override
  String get gpsClimb => '上昇';

  @override
  String gpsMeters(int meters) {
    return '$meters m';
  }

  @override
  String gpsToGo(String distance) {
    return 'あと$distance';
  }

  @override
  String get gpsNotificationTitle => 'ルートを記録中';

  @override
  String get gpsNotificationText => 'Sore Todayがアクティビティの記録にGPSを使用しています。';

  @override
  String get gpsRoute => 'ルート';

  @override
  String get gpsSplits => 'スプリット';

  @override
  String gpsSplitKm(int number) {
    return '$number km';
  }

  @override
  String gpsSplitMile(int number) {
    return '$numberマイル';
  }

  @override
  String get gpsRoutesTitle => 'GPSルート';

  @override
  String gpsRoutesHint(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'このスマートフォンにルート$count件',
      zero: 'このスマートフォンにルートはありません',
    );
    return '$_temp0。同期されるのは距離、時間、上昇、スプリットだけです。';
  }

  @override
  String get gpsDeleteRoutes => 'すべてのルートを削除';

  @override
  String get gpsDeleteRoutesBody =>
      'アクティビティの地図がこのスマートフォンから完全に削除されます。距離、時間、上昇、スプリットは履歴に残ります。';

  @override
  String get gpsRoutesInBackup => 'バックアップにルートを含める';

  @override
  String get gpsRoutesInBackupHint =>
      'オフ：バックアップには距離、時間、上昇、スプリットだけが入り、通った場所は含まれません。';

  @override
  String get heartRateTitle => '心拍数';

  @override
  String get heartZonesTitle => '心拍ゾーン';

  @override
  String get heartZonesAutomatic => '自動';

  @override
  String get heartZonesManual => '自分で設定';

  @override
  String get heartZonesUnknown => 'まだ不明';

  @override
  String get heartZonesUnknownHint =>
      '安静時心拍数を取得するためにAppleヘルスケアを接続し、生まれ年または最大心拍数を入力してください。';

  @override
  String heartZonesZone2(String range) {
    return 'ゾーン2：$range';
  }

  @override
  String heartZoneName(int zone) {
    return 'ゾーン$zone';
  }

  @override
  String get heartZonesFrom => '計算のもと';

  @override
  String get heartZonesBirthYear => '生まれ年';

  @override
  String get heartZonesMax => '最大心拍数';

  @override
  String get heartZonesMaxHint => '空欄：年齢から推定します。';

  @override
  String get heartZonesOwn => '自分のゾーン';

  @override
  String get heartZonesOwnHint => 'ゾーン2〜5の下限心拍数（例：133,146,159,172）。空欄：自動。';

  @override
  String get heartZoneAlerts => 'Apple Watchのゾーン通知';

  @override
  String get heartZoneAlertsHint => '区間の目標ゾーンから20秒外れると、手首に振動で知らせます。';

  @override
  String get devicesTitle => 'デバイス';

  @override
  String get devicesSignalLive => 'デバイス：接続中';

  @override
  String get devicesSignalTrouble => 'デバイス：応答なし';

  @override
  String get devicesSignalOff => 'デバイス：未接続';

  @override
  String get devicesWatch => 'Apple Watch';

  @override
  String get devicesWatchUses => 'セットと休憩タイマー';

  @override
  String get devicesWatchUsesHeart => 'セット、休憩タイマー、心拍数';

  @override
  String get devicesStrapUses => '心拍数';

  @override
  String get devicesStrapUsesWatch => '心拍数（ウォッチにも表示）';

  @override
  String get devicesLive => 'ライブ';

  @override
  String get devicesNotResponding => '応答なし';

  @override
  String get devicesNotRespondingHint =>
      'ウォッチのアプリが閉じているか、ウォッチが圏外または手首から外れています。記録した内容は、再接続時に届きます。';

  @override
  String get devicesNotOpen => '開いていません';

  @override
  String get devicesNotOpenHint => 'ウォッチでアプリを開くと、このワークアウトを表示できます。';

  @override
  String get devicesConnecting => '接続中…';

  @override
  String get devicesNoHeartRate => '心拍数なし';

  @override
  String get devicesNoHeartRateHint =>
      '接続済みですが、心拍が届いていません。パッドを濡らし、ストラップが密着しているか確認してください。';

  @override
  String get devicesLost => '接続が切れました';

  @override
  String get devicesLostHint => '自動で再接続します。ストラップを着けたまま、スマートフォンの近くにいてください。';

  @override
  String devicesBpm(int bpm) {
    return '$bpm bpm';
  }

  @override
  String devicesBattery(int percent) {
    return 'バッテリー$percent%';
  }

  @override
  String get devicesOpenOnWatch => 'ウォッチで開く';

  @override
  String get devicesOpenAsked => 'ウォッチにワークアウトを開くよう送信しました。';

  @override
  String get devicesOpenFailed => 'ウォッチに接続できませんでした。';

  @override
  String get devicesStrapSettings => '心拍数の設定';

  @override
  String get watchLiveTitle => 'Apple Watchからライブ';

  @override
  String get watchLiveWaiting => 'Apple Watchを待っています…';

  @override
  String get watchLivePause => '一時停止';

  @override
  String get watchLiveResume => '再開';

  @override
  String get watchLiveNext => '次の区間';

  @override
  String get watchLiveEnd => '終了';

  @override
  String watchLiveZone(int zone) {
    return 'ゾーン$zone';
  }

  @override
  String watchLiveLeft(String amount) {
    return '残り$amount';
  }

  @override
  String watchLiveOf(int segment, int segments) {
    return '$segment/$segments';
  }

  @override
  String get watchLivePaused => '一時停止中';

  @override
  String get watchLiveEstimate => '推定';

  @override
  String get cardioStatsZones => '心拍ゾーン別の時間';

  @override
  String cardioStatsOnTarget(int percent) {
    return '計画したゾーン時間の$percent%を達成';
  }

  @override
  String get heartRateSourceTitle => '心拍数の取得元';

  @override
  String get heartRateSourceAutomatic => '自動';

  @override
  String get heartRateSourceWatch => 'Apple Watch';

  @override
  String get heartRateSourceStrap => 'Bluetoothストラップ';

  @override
  String get heartRateSourceNone => 'なし';

  @override
  String heartRateUsingStrap(String strap) {
    return '$strapを使用。外しているときはApple Watch';
  }

  @override
  String get heartRateUsingWatch => 'Apple Watchを使用。ここでペアリングしたストラップが優先されます';

  @override
  String get heartRateUsingWatchOnly => 'ストラップを着けていてもApple Watchのみ';

  @override
  String heartRateUsingStrapOnly(String strap) {
    return '$strapのみ。外しているときは心拍数なし';
  }

  @override
  String get heartRateNoStrap => '下でストラップをペアリング';

  @override
  String get heartRateUsingNone => 'ワークアウト中の心拍数なし';

  @override
  String get strapTitle => 'Bluetoothストラップ';

  @override
  String get strapForget => '登録を解除';

  @override
  String get strapFind => 'ストラップを探す';

  @override
  String get strapFindHint => 'Polar、Garmin、Wahoo、その他の標準的な心拍ストラップ';

  @override
  String get strapConnected => '接続済み';

  @override
  String get strapConnecting => '接続中…';

  @override
  String get strapDisconnected => '未接続';

  @override
  String get strapNotUsed => '未使用';

  @override
  String get strapScanFailed => 'Bluetoothがオフか、Sore Todayに許可されていません';

  @override
  String get strapSearching => '検索中… ストラップを装着して起動してください';

  @override
  String get strapTapToPair => 'ペアリングするストラップをタップ';

  @override
  String strapSignal(int bars) {
    return '信号$bars/4';
  }

  @override
  String get watchConflictTitle => 'Apple Watchのワークアウト';

  @override
  String watchConflictBody(String name) {
    return 'このスマートフォンで別のワークアウトを開いている間に、ウォッチで「$name」が始まりました。両方残しますか？それとも、ウォッチのセットをここで開いているワークアウトに統合しますか？';
  }

  @override
  String get watchConflictKeepBoth => '両方残す';

  @override
  String get watchConflictMerge => '統合';

  @override
  String get cardioChooseActivity => 'アクティビティを選ぶ';

  @override
  String get cardioChooseActivityLine => '目標を決めても、そのまま始めてもOK';

  @override
  String cardioGroupAtGym(String gym) {
    return '「$gym」で';
  }

  @override
  String get cardioGroupMachines => 'マシン';

  @override
  String get cardioGroupNoEquipment => '器具不要';

  @override
  String get cardioGroupElsewhere => 'このジムにはない';

  @override
  String get cardioGroupSkipped => '自分のアクティビティ以外';

  @override
  String get cardioGroupElsewhereLine => '別の場所にいるときのために表示しています';

  @override
  String get cardioGoalTitle => '目標';

  @override
  String get cardioGoalNone => '目標なし';

  @override
  String get cardioGoalTime => '時間';

  @override
  String get cardioGoalDistance => '距離';

  @override
  String get cardioGoalNoneLine => '終了するまで続きます。';

  @override
  String get cardioGoalCustom => 'カスタム';

  @override
  String get cardioGoalMinutesField => '分';

  @override
  String cardioGoalDistanceField(String unit) {
    return '距離（$unit）';
  }

  @override
  String get cardioGoalInvalid => '0より大きい数字を入力してください。';

  @override
  String get cardioGoalStart => '開始';

  @override
  String get cardioGoalUnmeasuredLine => 'ここでは距離を測れません。マシンの表示が達したら終了してください。';

  @override
  String cardioFreeName(String activity, String goal) {
    return '$activity · $goal';
  }

  @override
  String cardioGoalOf(String goal) {
    return '目標 $goal';
  }

  @override
  String get cardioGoalOpenLive => '目標なし：好きなときに終了';

  @override
  String get cardioGoalReached => '目標達成。続けるか、終了してください。';

  @override
  String get cardioGoalElapsed => '経過';

  @override
  String get cardioTimerFinish => '終了';

  @override
  String get cardioGoalDone => 'セッション完了。ワークアウトを終了すると保存されます。';

  @override
  String get cardioSuggestedToday => '今日のおすすめ';

  @override
  String get cardioActivitiesTitle => 'アクティビティを始める';

  @override
  String get cardioActivitiesLine => 'そのまま始める、目標を決める、アプリに任せる。';

  @override
  String get cardioMoreActivities => 'ほかのアクティビティ';

  @override
  String get cardioFewerActivities => '表示を減らす';

  @override
  String get cardioWayJustGo => 'そのまま始める';

  @override
  String get cardioWayGoal => '目標を決める';

  @override
  String get cardioWayGuided => '組み立てる';

  @override
  String get cardioJustGoLine => 'すぐに始まります。アプリは時間、距離、心拍数を測るだけです。';

  @override
  String get cardioJustGoLineNoDistance => 'すぐに始まります。アプリは時間と心拍数を測るだけです。';

  @override
  String get cardioGoalWayLine => '残りを表示します。ペースやゾーンを守る必要はありません。';

  @override
  String get cardioGuidedShorter => '短く';

  @override
  String get cardioGuidedLonger => '長く';

  @override
  String get cardioIntentFatBurn => '脂肪燃焼';

  @override
  String get cardioIntentEndurance => '持久力';

  @override
  String get cardioIntentTempo => 'テンポ';

  @override
  String get cardioIntentIntervals => 'インターバル';

  @override
  String cardioRangeBpm(int low, int high) {
    return '$low〜$high bpm';
  }

  @override
  String cardioRangeUpTo(int high) {
    return '$high bpmまで';
  }

  @override
  String cardioRangeFrom(int low) {
    return '$low bpm以上';
  }

  @override
  String get cardioTalkFull => '普通に会話できる';

  @override
  String get cardioTalkShort => '短い文なら話せる';

  @override
  String get cardioTalkFew => '一度に数語しか話せない';

  @override
  String get cardioTalkNone => 'きつくて話せない';

  @override
  String get cardioRangeWordsNote => '心拍数の取得元やゾーンがない場合は、各範囲を体感で示します。';

  @override
  String cardioGuidedName(String intent, int minutes) {
    return '$intent · $minutes分';
  }

  @override
  String get builderStartFrom => 'もとにする';

  @override
  String get builderTemplateCustom => 'カスタム';

  @override
  String get builderBlocks => 'ブロック';

  @override
  String builderTotal(String time) {
    return '合計 $time';
  }

  @override
  String get builderAddBlock => 'ブロックを追加';

  @override
  String get builderIntervalSet => 'インターバルセット';

  @override
  String builderIntervalTitle(int rounds, String work, String rest) {
    return '$rounds × $work / $rest';
  }

  @override
  String get builderWork => 'ワーク';

  @override
  String get builderRest => '休憩';

  @override
  String get builderRounds => 'ラウンド数';

  @override
  String get builderFewerRounds => 'ラウンドを減らす';

  @override
  String get builderMoreRounds => 'ラウンドを増やす';

  @override
  String get builderRestAfterLast => '最終ラウンド後の休憩';

  @override
  String get builderByTime => '時間';

  @override
  String get builderByDistance => '距離';

  @override
  String get builderTarget => '目標';

  @override
  String builderZone(int zone) {
    return 'ゾーン$zone';
  }

  @override
  String builderZones(int from, int to) {
    return 'ゾーン$from〜$to';
  }

  @override
  String builderZoneChip(int zone) {
    return 'Z$zone';
  }

  @override
  String builderZonesChip(int from, int to) {
    return 'Z$from〜$to';
  }

  @override
  String get builderDone => '完了';

  @override
  String get builderRemoveBlock => 'ブロックを削除';

  @override
  String builderBlockRemoved(String block) {
    return '「$block」を削除しました';
  }

  @override
  String get builderReorder => 'ドラッグで並べ替え';

  @override
  String get builderEmpty => 'ブロックを追加してセッションを組み立てましょう。';

  @override
  String get builderSaveRoutine => 'ルーティンとして保存';

  @override
  String builderRoutineSaved(String name) {
    return '「$name」をルーティンに保存しました';
  }

  @override
  String get builderEditSession => 'セッションを編集';

  @override
  String get builderEditTitle => '有酸素セッション';

  @override
  String get builderReadinessLow =>
      '今日はコンディションが低めなので、脂肪燃焼と短めのセッションを選びました。ほかのテンプレートも使えます。';

  @override
  String get cardioTargetLabel => 'キープする範囲';

  @override
  String get cardioTargetIn => '範囲内';

  @override
  String get cardioTargetBelow => '範囲未満：ペースアップ';

  @override
  String get cardioTargetAbove => '範囲超過：ペースダウン';

  @override
  String get cardioTargetNoHeart => '心拍数待ち';

  @override
  String cardioSegmentLeft(String time) {
    return '残り$time';
  }

  @override
  String get cardioStrokeNotSet => '未設定';

  @override
  String get cardioStrokeTitle => '泳法';

  @override
  String get cardioStatsActivity => 'アクティビティ';

  @override
  String summaryInRange(String intent, int inRange, int total) {
    return '$intent：$total分中$inRange分が範囲内';
  }

  @override
  String get pgGoalEyebrow => 'あなたの目標';

  @override
  String get pgGoalNone => '目標を選ぶ';

  @override
  String get pgGoalNoneHint => '「成長」で、目標に大切な項目を先に表示します。';

  @override
  String get pgGoalHintBuildMuscle => '伸びている筋肉と停滞している筋肉を先に表示します。';

  @override
  String get pgGoalHintGetStronger => '主要リフトとその推移を先に表示します。';

  @override
  String get pgGoalHintLoseFat => '体重と筋力の維持を先に表示します。';

  @override
  String get pgGoalHintGeneralFitness => '継続度と有酸素を先に表示します。';

  @override
  String get pgGoalChange => '変更';

  @override
  String get pgGoalPick => '選ぶ';

  @override
  String get pvOverview => '概要';

  @override
  String get pvHistory => '履歴';

  @override
  String get pvFirstTitle => 'ここに成長が表示されます';

  @override
  String get pvFirstBody => '何回かワークアウトをすると、伸びている筋肉、主要リフトの推移、週のセット数が分かります。';

  @override
  String get pvFirstAction => '最初のワークアウトを始める';

  @override
  String get pvNotEnough => 'データがまだ足りません';

  @override
  String get pvNotEnoughMuscle => '直近2回の4週間の両方でその部位の種目を行うと、筋肉が表示されます。';

  @override
  String get pvNotEnoughStrength => '直近2回の4週間の両方で数回ずつ行うと、主要リフトが表示されます。';

  @override
  String get pvNotEnoughWeight => '2週間で何回か体重を測ると、推移が分かります。';

  @override
  String get pvNotEnoughTraining => 'あと数週間続けると、以前の週と比較できます。';

  @override
  String get pvNothingRecent => '4週間ワークアウトがありません';

  @override
  String get pvNothingRecentBody => '始めれば、ここからまた数字が動き出します。';

  @override
  String get pvMuscleGrowing => '成長しています';

  @override
  String pvMuscleGrowingBody(int up, int assessed) {
    return '$assessed部位中$up部位で重量かレップ数が増えました。';
  }

  @override
  String get pvMuscleHolding => '安定しています';

  @override
  String pvMuscleHoldingBody(int up, int assessed) {
    return '$assessed部位中$up部位が向上。ほとんどは維持しています。';
  }

  @override
  String get pvMuscleSlipping => '一部の筋肉が後退しました';

  @override
  String pvMuscleSlippingBody(int down, int assessed) {
    return '$assessed部位中$down部位が低下しました。「筋力」で、どこがなぜ下がったか確認できます。';
  }

  @override
  String get pvStrengthUp => '強くなっています';

  @override
  String pvStrengthUpBody(String change) {
    return '主要リフトがその前の4週間と比べて$change向上しました。';
  }

  @override
  String get pvStrengthHolding => '筋力を維持しています';

  @override
  String pvStrengthHoldingBody(String change) {
    return '主要リフトの変化は$changeで、通常の変動の範囲内です。';
  }

  @override
  String get pvStrengthDown => 'リフトが下がりました';

  @override
  String pvStrengthDownBody(String change) {
    return '主要リフトの変化は、その前の4週間と比べて$changeです。';
  }

  @override
  String get pvLosingKept => '体重が減り、筋力は維持';

  @override
  String pvLosingKeptBody(String rate) {
    return '週$rate。主要リフトは維持しています。';
  }

  @override
  String get pvLosingSlipping => '体重が減り、リフトも低下';

  @override
  String pvLosingSlippingBody(String rate) {
    return '週$rateですが、主要リフトが下がりました。';
  }

  @override
  String get pvLosing => '体重が減っています';

  @override
  String pvLosingBody(String rate) {
    return '週$rate。主要リフトは、記録がたまるとここに表示されます。';
  }

  @override
  String get pvWeightHolding => '体重は安定しています';

  @override
  String get pvWeightGoingUp => '体重が増えています';

  @override
  String pvWeightRateBody(String rate) {
    return '直近4週間で週$rate。';
  }

  @override
  String get pvTrainingMore => 'トレーニングの頻度が上がっています';

  @override
  String get pvTrainingSteady => '安定してトレーニングしています';

  @override
  String get pvTrainingLess => 'トレーニングの頻度が下がっています';

  @override
  String get pvTrainingBody => '直近4週間とその前の4週間のトレーニング日の比較。';

  @override
  String pvFigWorkouts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '回のワークアウト',
    );
    return '$_temp0';
  }

  @override
  String get pvFigHardSets => 'ハードセット';

  @override
  String pvFigRecords(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '件の自己ベスト',
    );
    return '$_temp0';
  }

  @override
  String get pvFigBodyWeight => '体重';

  @override
  String get pvFigPerWeek => '週あたり';

  @override
  String get pvWeeklyTitle => '週のトレーニング日数';

  @override
  String get pvWeeklySub => '直近8週間';

  @override
  String pvWeeklyStreak(int count) {
    return '直近8週間 · $count週連続';
  }

  @override
  String get pvStrength => '筋力';

  @override
  String pvMusclesUp(int up, int assessed) {
    return '$assessed部位中$up部位が向上';
  }

  @override
  String pvBestGain(String muscle, String change) {
    return '最も伸びた部位：$muscle $change';
  }

  @override
  String pvMuscleWentDown(String muscle, String change) {
    return '$muscleが低下：$change。';
  }

  @override
  String get pvStrengthWindow => '直近4週間とその前の4週間の比較';

  @override
  String get pvBody => 'からだ';

  @override
  String get pvNoWeighIns => '体重測定はまだありません';

  @override
  String get pvNoWeighInsSub => '体重を記録すると推移が分かります';

  @override
  String get pvLogWeight => '体重を記録';

  @override
  String pvRateAWeek(String rate) {
    return '週$rate';
  }

  @override
  String get pvRateUnknown => 'あと数回測ると推移が分かります';

  @override
  String get pvCardio => '有酸素';

  @override
  String pvCardioMinutes(int minutes) {
    return '今週$minutes分';
  }

  @override
  String get pvCardioNone => '今週は有酸素なし';

  @override
  String get pvCardioSub => '週あたりの分数、直近8週間';

  @override
  String get pvMore => 'その他';

  @override
  String get pvRecovery => '回復';

  @override
  String get pvRecoverySub => '各筋肉の回復具合';

  @override
  String get pvRecords => '自己ベスト';

  @override
  String pvRecordsSub(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '直近4週間で$count件',
      zero: '直近4週間はなし',
    );
    return '$_temp0';
  }

  @override
  String get pvRecordsEmpty => '自己ベストはまだありません。これまでの最高を超えるとここに表示されます。';

  @override
  String get recSearchHint => '種目を検索';

  @override
  String get recLifts => 'リフト';

  @override
  String get recCardio => '有酸素';

  @override
  String recNoMatch(String query) {
    return '「$query」に一致する自己ベストはありません。';
  }

  @override
  String get pvExercises => '種目';

  @override
  String get pvExercisesSub => 'すべての種目とその履歴';

  @override
  String get pvRange4w => '4週間';

  @override
  String get pvRange3m => '3か月';

  @override
  String get pvRange1y => '1年';

  @override
  String pvRangeWindow(String range) {
    return '直近$rangeとその前の$rangeの比較';
  }

  @override
  String pvLiftsSubRange(String window) {
    return '推定1RM、$windowのベスト';
  }

  @override
  String get pgWindow => '直近4週間とその前の4週間の比較';

  @override
  String get pgLastFourWeeks => '直近4週間';

  @override
  String get pgMuscleTitle => '筋肉の成長';

  @override
  String get pgMuscleEmpty => '同じ種目を数週間続けると、伸びている筋肉と停滞している筋肉が分かります。';

  @override
  String get pgMuscleGroupAttention => '要注意';

  @override
  String get pgMuscleGroupProgressing => '成長中';

  @override
  String get pgMuscleGroupHolding => '維持';

  @override
  String get pgMuscleGroupNoData => 'データがまだ足りません';

  @override
  String get pgStatusProgressing => '成長中';

  @override
  String get pgStatusHolding => '維持';

  @override
  String get pgStatusStagnating => '停滞';

  @override
  String get pgStatusDeclining => '低下';

  @override
  String get pgStatusNoData => 'データ不足';

  @override
  String pgReasonLift(String exercise, String before, String after) {
    return '$exercise：$before → $after';
  }

  @override
  String pgReasonStagnating(String sets) {
    return '週$setsセットで数字に変化なし';
  }

  @override
  String pgReasonLessWork(String before, String after) {
    return '少ないセット数で筋力を維持（週$before → $after）';
  }

  @override
  String pgReasonMixed(String up, String down) {
    return '$up件向上、$down件低下';
  }

  @override
  String get pgReasonNotRecently => '直近4週間は実施なし';

  @override
  String get pgReasonTooFew => '同じ種目の回数が少なく、比較できません';

  @override
  String get pgReasonNoLoads => '比較できる重量の記録がありません';

  @override
  String pgSetRir(String set, String rir) {
    return '$set @ $rir RIR';
  }

  @override
  String pgChange(String sign, String percent) {
    return '$sign$percent%';
  }

  @override
  String get pgMuscleSheetLifts => '各種目のベストセット、以前 → 最近';

  @override
  String pgMuscleSheetSets(String before, String after) {
    return '週のセット数：$before → $after';
  }

  @override
  String get pgMuscleSheetNote =>
      '推定1RMで比較します。全セットに余力レップの記録がある場合は、それも考慮します。ウォームアップ、ディロード週、導入週、片方の期間だけで行った種目は除きます。';

  @override
  String get pgVolumeTitle => '筋肉ごとの週セット数';

  @override
  String get pgVolumeSub => '直近4週間 · 網かけ：多くの人が目安にする10〜20セット';

  @override
  String get pgVolumeEmpty => '直近4週間のセットはまだありません。';

  @override
  String get pgLiftsTitle => '主要リフト';

  @override
  String get pgLiftsSub => '推定1RM、直近4週間のベストとその前の4週間の比較';

  @override
  String get pgLiftsEmpty => '同じリフトを数週間続けると推移が分かります。';

  @override
  String get pgKeptTitle => '筋力';

  @override
  String pgKeptYes(String change) {
    return '主要リフトを維持（$change）';
  }

  @override
  String pgKeptNo(String change) {
    return '主要リフトが低下（$change）';
  }

  @override
  String get pgKeptEmpty => '同じリフトを数週間記録すると、筋力が維持できているか分かります。';

  @override
  String get pgWeightTitle => '体重の推移';

  @override
  String pgWeightRate(String amount) {
    return '週$amount';
  }

  @override
  String pgWeightBasis(int count, int days) {
    return '$days日間で$count回測定';
  }

  @override
  String pgWeightGoalWeeks(String goal, String left, int weeks) {
    return '目標$goal · あと$left · このペースで約$weeks週間';
  }

  @override
  String pgWeightGoalAway(String goal, String left) {
    return '目標$goal · あと$left · 目標から遠ざかっています';
  }

  @override
  String get pgWeightGoalNone => '目標体重を設定すると、あとどのくらいか分かります。';

  @override
  String get pgWeightEmpty => '10日間で3回以上測ると、増減のペースが分かります。';

  @override
  String get pgFatTitle => '体脂肪率';

  @override
  String pgFatValue(String percent) {
    return '$percent%';
  }

  @override
  String pgFatChange(String change, String day) {
    return '$dayから$changeポイント';
  }

  @override
  String get pgFatOne => '測定はまだ1回です';

  @override
  String get pgLastThreeMonths => '直近3か月';

  @override
  String pgWeightNoneRecent(String weight, String day) {
    return '直近4週間は測定がありません。最新：$weight、$day。';
  }

  @override
  String get pgFatOneRecent => '直近3か月で測定1回';

  @override
  String pgFatNoneRecent(String day) {
    return '最新は$day。直近3か月はなし';
  }

  @override
  String get pgFatEmpty => '体脂肪率を記録するか、Appleヘルスケアから取り込むと、ここで推移を確認できます。';

  @override
  String get cardioLiveHeartRate => '心拍数';

  @override
  String get cardioLiveBpm => 'BPM';

  @override
  String get cardioLiveTimeInZone => 'ゾーン内の時間';

  @override
  String get cardioLiveAverage => '平均心拍数';

  @override
  String get cardioLiveElapsed => '経過';

  @override
  String get cardioLiveFinish => '終了';

  @override
  String get cardioLiveOpen => 'ライブ表示';

  @override
  String get cardioLiveMore => '距離、ペース、区間';

  @override
  String get cardioLiveNoHeart => '心拍数を待っています';

  @override
  String cardioLiveSource(String source) {
    return '心拍数の取得元：$source';
  }

  @override
  String get cardioLiveZonesAssumed => 'ゾーンは推定最大心拍数から計算しています。設定で自分のゾーンにできます。';

  @override
  String get cardioLiveDistance => '距離';

  @override
  String get cardioLivePace => 'ペース';

  @override
  String get cardioLiveSegment => '区間';

  @override
  String get cardioLiveTarget => '目標';

  @override
  String get cardioLiveNotStarted => 'セッションを始めるとライブ表示されます。';

  @override
  String cardioLiveZoneRange(int low, int high) {
    return '$low〜$high bpm';
  }

  @override
  String get wpTitle => 'あなたの1週間';

  @override
  String get wpOpen => '1週間を見る';

  @override
  String get wpWelcomeTitle => '1週間まるごとのプラン';

  @override
  String get wpWelcomeBody => '筋トレ、有酸素、休養日を配置し、きついセッションが重ならず、どの筋肉も回復できるようにします。';

  @override
  String get wpWelcomeStrength => '筋トレはプログラム、ルーティン、スマートワークアウトから';

  @override
  String get wpWelcomeCardio => '目標に合った有酸素。楽なゾーン2が中心です';

  @override
  String get wpWelcomeRest => 'からだに必要なところに休養日';

  @override
  String get wpWelcomeStart => '1週間を計画する';

  @override
  String get wpSetupTitle => '1週間を設定';

  @override
  String get wpSetupGoal => '何のためにトレーニングしますか？';

  @override
  String get wpSetupDays => '週の筋トレ日数';

  @override
  String get wpSetupRest => '休養日を1日以上残す';

  @override
  String get wpSetupRestHint => '毎日トレーニングしたい場合だけオフにしてください。';

  @override
  String get wpSetupDone => '1週間を表示';

  @override
  String get wpProposalNote => '今週の残りのプランです。確認してから使ってください。どの日もあとで変更できます。';

  @override
  String get wpAccept => 'このプランを使う';

  @override
  String get wpRegenerate => '残りを計画し直す';

  @override
  String get wpRegenerated => '今週の残りを計画し直しました';

  @override
  String get wpSettings => 'プランナーの設定';

  @override
  String get wpRestDay => '休養日';

  @override
  String wpSmartTitle(String focus) {
    return 'スマートワークアウト · $focus';
  }

  @override
  String get wpSmartAny => 'スマートワークアウト';

  @override
  String wpCardioTitle(String type, String modality) {
    return '$type · $modality';
  }

  @override
  String wpMinutes(int minutes) {
    return '$minutes分';
  }

  @override
  String wpZone(int zone) {
    return 'ゾーン$zone';
  }

  @override
  String get wpStatusDone => '完了';

  @override
  String get wpStatusMissed => '未実施';

  @override
  String get wpTotalsTitle => '今週';

  @override
  String get wpTotalsSessions => 'セッション';

  @override
  String get wpTotalsSets => '筋トレのセット';

  @override
  String get wpTotalsCardio => '有酸素';

  @override
  String get wpTotalsZones => 'ゾーン別の時間';

  @override
  String wpSetsDone(int sets) {
    return '$sets完了';
  }

  @override
  String wpMinutesOf(int done, int planned) {
    return '$done/$planned分';
  }

  @override
  String wpZone2Planned(int minutes) {
    return 'ゾーン2を$minutes分予定';
  }

  @override
  String wpZonesDone(int z1, int z2, int z3, int z4, int z5) {
    return 'Z1 $z1 · Z2 $z2 · Z3 $z3 · Z4 $z4 · Z5 $z5 分';
  }

  @override
  String get wpStart => '開始';

  @override
  String get wpMove => '別の日に移動';

  @override
  String get wpSwap => '別の日と入れ替え';

  @override
  String get wpRemove => 'プランから外す';

  @override
  String get wpAddStrength => '筋トレを追加';

  @override
  String get wpAddCardio => '楽な有酸素を追加';

  @override
  String get wpMoveTitle => '移動先';

  @override
  String get wpSwapTitle => '入れ替える日';

  @override
  String get wpRemoved => 'プランから外しました';

  @override
  String get wpNothing => '予定なし';

  @override
  String wpDidThis(String what) {
    return '実施した内容：$what';
  }

  @override
  String get wpDidLifting => '筋トレ';

  @override
  String wpDidCardio(int minutes) {
    return '有酸素$minutes分';
  }

  @override
  String get wpTodayTitle => '今日のプラン';

  @override
  String get wpTodayRest => '今日は休養日。回復もトレーニングのうちです。';

  @override
  String get wpInviteTitle => '1週間まるごと計画';

  @override
  String get wpInviteBody => '筋トレ、有酸素、休養をひとつの画面に。目標に合わせて作ります。';

  @override
  String get wpEasyWeek => 'プログラムの軽めの週';

  @override
  String get wpReasonProgramSchedule => 'プログラムのトレーニング日です。';

  @override
  String get wpReasonProgramNext => 'プログラムの次の日。前回から間隔を空けています。';

  @override
  String get wpReasonRoutinePlan => '週間プランでこの日に入れたルーティンです。';

  @override
  String get wpReasonSplitRotation => '分割の次の日。同じ筋肉が続かないようにしています。';

  @override
  String get wpReasonEasyWeek => 'プログラムの軽めの週：軽く行いましょう。';

  @override
  String get wpReasonZone2Base => '楽なゾーン2が、目標に必要な土台を作ります。';

  @override
  String get wpReasonZone2Support => '短く楽に：筋トレの妨げにならず、回復を助けます。';

  @override
  String get wpReasonHardSession => 'きついセッション。脚の日から離しています。';

  @override
  String get wpReasonLongSession => '今週の長く楽なセッション。筋トレのない日に置いています。';

  @override
  String get wpReasonRestAfterHard => 'きつい日の後の休養。';

  @override
  String get wpReasonRestBeforeHard => '明日に備えて休養。';

  @override
  String get wpReasonRestDay => '休養：回復もトレーニングのうちです。';

  @override
  String get wpReasonAdded => 'あなたが追加しました。';

  @override
  String get tsTodayEyebrow => '今日';

  @override
  String get tsDoneTitle => '今日は完了';

  @override
  String get tsInProgressTitle => 'ワークアウト実施中';

  @override
  String get tsPartlyTitle => '今日の一部が完了';

  @override
  String get tsPlannedTitle => '今日の予定';

  @override
  String get tsRestTitle => '今日は休養日';

  @override
  String get tsRestBody => '回復もトレーニングのうちです。';

  @override
  String get tsNothingTitle => '今日の予定はありません';

  @override
  String get tsNothingBody => '気が向いたらトレーニング、または、ゆっくり過ごしましょう。';

  @override
  String get tsStillPlanned => '今日の残り';

  @override
  String tsMinutes(String title, int minutes) {
    return '$title · $minutes分';
  }

  @override
  String get tsSummary => '概要';

  @override
  String get tsContinue => '続ける';

  @override
  String get tsStart => '開始';

  @override
  String tsMissedYesterday(String what) {
    return '昨日の未実施：$what';
  }

  @override
  String get tsUpNext => '次';

  @override
  String tsUpNextWhen(String when) {
    return '次 · $when';
  }

  @override
  String tsTomorrow(String weekday) {
    return '明日 · $weekday';
  }

  @override
  String tsInDays(String weekday, int days) {
    return '$weekday · $days日後';
  }

  @override
  String get tsInSequence => 'プログラムの次';

  @override
  String tsRestFirst(String when) {
    return '$when：休養日';
  }

  @override
  String get tsNotToday => '今日の分ではありません。早めに始めることもできます。';

  @override
  String get tsStartEarly => '早めに始める';

  @override
  String get tsKindStrength => '筋トレ';

  @override
  String get tsKindCardio => '有酸素';

  @override
  String get tsKindRest => '休憩';

  @override
  String tsSpot(String unit, int week, int day, String name) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'サイクル$week',
      'other': '第$week週',
    });
    return '$_temp0 · $day日目 · $name';
  }

  @override
  String tsSpotNoWeek(int day, String name) {
    return '$day日目 · $name';
  }

  @override
  String tsSpotNoName(String unit, int week, int day) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'サイクル$week',
      'other': '第$week週',
    });
    return '$_temp0 · $day日目';
  }

  @override
  String tsSpotDayOnly(int day) {
    return '$day日目';
  }

  @override
  String get tsWorkout => 'ワークアウト';

  @override
  String get wpReasonYourPlan => 'あなたの予定です。残りの週はこれに合わせて計画します。';

  @override
  String get wpStatusSkipped => 'スキップ';

  @override
  String get paAdd => 'アクティビティを予定';

  @override
  String get paEditTitle => '予定を編集';

  @override
  String get paWhat => '内容';

  @override
  String get paWhen => 'いつ';

  @override
  String get paToday => '今日';

  @override
  String get paTomorrow => '明日';

  @override
  String get paMore => 'ほかのアクティビティ';

  @override
  String get paMoreTitle => 'ほかのアクティビティ';

  @override
  String get paMoreCardio => '有酸素';

  @override
  String get paMoreOther => 'その他';

  @override
  String get paWhenTitle => '日を選ぶ';

  @override
  String get paChange => '変更';

  @override
  String paDayRelative(String relative, String day) {
    return '$relative · $day';
  }

  @override
  String get paDistance => '距離（km）';

  @override
  String get paDuration => '所要時間（分）';

  @override
  String paByItsBlocks(int minutes) {
    return 'ブロックの合計で$minutes分';
  }

  @override
  String get paRemoveBlocks => 'ブロックを削除';

  @override
  String get paHowHard => '強度';

  @override
  String get paEasy => '楽に';

  @override
  String get paModerate => '中程度';

  @override
  String get paHard => 'きつめ';

  @override
  String get paName => '名前（任意）';

  @override
  String get paSave => '保存';

  @override
  String get paRemove => '削除';

  @override
  String get paTypeRun => 'ラン';

  @override
  String get paTypeRide => 'サイクリング';

  @override
  String get paTypeSwim => '水泳';

  @override
  String get paTypeHike => 'ハイキング';

  @override
  String get paTypeSport => 'スポーツ';

  @override
  String get paTypeStrength => '筋トレ';

  @override
  String get paTypeHardDay => 'その他のきつい日';

  @override
  String get paTypeRest => '休養日';

  @override
  String paKm(String what, String km) {
    return '$what · $km km';
  }

  @override
  String paMin(String what, int minutes) {
    return '$what · $minutes分';
  }

  @override
  String get paDone => '完了';

  @override
  String get paSkip => 'スキップ';

  @override
  String get paEdit => '編集';

  @override
  String get paNotYet => 'まだ';

  @override
  String paLine(String effort, int minutes) {
    return '$effort · $minutes分';
  }

  @override
  String wpForecast(String legs, String upper) {
    return '脚は$legs · 上半身は$upper';
  }

  @override
  String get wpBandFresh => '回復済み';

  @override
  String get wpBandRecovering => '回復中';

  @override
  String get wpBandTired => '疲労';

  @override
  String get ppTitle => 'プログラムへの提案';

  @override
  String ppSwap(
    String day,
    String title,
    String otherDay,
    String otherTitle,
    String what,
  ) {
    return '$dayの「$title」と$otherDayの「$otherTitle」を入れ替える：「$what」の前の48時間を空けられます。';
  }

  @override
  String ppMove(String day, String title, String otherDay, String what) {
    return '$dayの「$title」を$otherDayに移動する：「$what」の前の48時間を空けられます。';
  }

  @override
  String ppMilderLegs(String day, String title, String what, String when) {
    return '$dayの「$title」を軽くする：脚の各種目を1セット減らし、限界までもう1回分の余裕を残します。「$what」は$whenです。';
  }

  @override
  String ppMilderUpper(String day, String title, String what, String when) {
    return '$dayの「$title」を軽くする：背中と肩の各種目を1セット減らし、限界までもう1回分の余裕を残します。「$what」は$whenです。';
  }

  @override
  String ppTaper(
    String day,
    String title,
    int percent,
    String what,
    String when,
  ) {
    return 'レース前に$dayの「$title」を軽くする：重量はそのまま、セットを$percent%減らします。「$what」は$whenです。';
  }

  @override
  String get ppWhenToday => '今日';

  @override
  String get ppWhenTomorrow => '明日';

  @override
  String ppWhenOn(String weekday) {
    return '$weekday';
  }

  @override
  String ppWhenIn(int days) {
    return '$days日後';
  }

  @override
  String get ppAccept => '承諾';

  @override
  String get ppDecline => '今回はやめておく';

  @override
  String get ppAccepted => '提案を適用しました。プログラム自体のスケジュールはそのままです。';

  @override
  String get noticeUndo => '元に戻す';

  @override
  String get noticeDismiss => '閉じる';

  @override
  String smTaper(String what, String when) {
    return 'レース前のためセット数を減らしています：$what（$when）';
  }

  @override
  String get paMatters => '大事な予定ですか？';

  @override
  String get paImportanceRoutine => '普段どおり';

  @override
  String get paImportanceKey => '重要';

  @override
  String get paImportanceRace => 'レース';

  @override
  String get paImportanceRoutineHint => 'いつもの1週間の一部。プランの調整はわずかです。';

  @override
  String get paImportanceKeyHint => '前の48時間は、使う部位に負担の大きいトレーニングを入れません。';

  @override
  String get paImportanceRaceHint => '「重要」と同じ扱いに加え、前の2週間は筋トレを軽くしていきます。';

  @override
  String paRepeat(String weekday) {
    return '毎週$weekday';
  }

  @override
  String paChangeSeries(String weekday) {
    return '毎週$weekdayの予定を変更';
  }

  @override
  String get paRemoveOnce => 'この回だけ削除';

  @override
  String get paRemoveSeries => 'この回以降をすべて削除';

  @override
  String get paHowOften => '頻度';

  @override
  String get paOnce => 'この日だけ';

  @override
  String get paThisOne => 'この回だけ';

  @override
  String get paLifting => 'ワークアウト';

  @override
  String get paLiftingFree => 'フリーワークアウト';

  @override
  String get paLiftingSmart => 'スマートワークアウト';

  @override
  String get paLiftingTitle => 'どのワークアウト';

  @override
  String get paLiftingRoutines => 'あなたのルーティン';

  @override
  String get wpPlanDay => 'この日を計画';

  @override
  String wpPlanOn(String day) {
    return '$dayを計画';
  }

  @override
  String wpDayOver(String weekday) {
    return 'この日は過ぎました。次の$weekdayを、1回だけ、または毎週で計画できます。';
  }

  @override
  String get wpWeekThis => '今週';

  @override
  String get wpWeekNext => '来週';

  @override
  String get wpWeekLast => '先週';

  @override
  String wpWeekRange(String from, String to) {
    return '$from〜$to';
  }

  @override
  String get wpWeekPrevious => '前の週';

  @override
  String get wpWeekFollowing => '次の週';

  @override
  String get wpBackToThisWeek => '今週に戻る';

  @override
  String get paWeekly => '毎週';

  @override
  String paImportanceLine(String importance, String rest) {
    return '$importance · $rest';
  }

  @override
  String get smAheadTitle => 'これからの予定';

  @override
  String get smAheadNone => '3日先まで予定はありません。';

  @override
  String get smAheadUsed => '今日のワークアウトはこれらを考慮しています。';

  @override
  String smReadinessHold(int score) {
    return 'コンディション$score：前回と同じ重量';
  }

  @override
  String smReadinessLighter(int score) {
    return 'コンディション$score：セットを減らし、重量は上げない';
  }

  @override
  String smReadinessLighterCardio(int score) {
    return 'コンディション$score：セットを減らし、重量は上げず、有酸素は楽に';
  }

  @override
  String get smReadinessHoldPlain => '前回と同じ重量';

  @override
  String get smReadinessLighterPlain => 'セットを減らし、重量は上げない';

  @override
  String get smReadinessLighterCardioPlain => 'セットを減らし、重量は上げず、有酸素は楽に';

  @override
  String get smReadinessHoldWhy => '重量は維持（今日のあなたの選択）';

  @override
  String get smReadinessLighterWhy => '今日は軽め（今日のあなたの選択）';

  @override
  String smWas(String value) {
    return '（変更前：$value）';
  }

  @override
  String smNamesAnd(String first, String last) {
    return '$firstと$last';
  }

  @override
  String smHeldNote(String names) {
    return '重量：漸進ルールでは$namesを上げる予定でしたが、今日は前回の重量のままです。';
  }

  @override
  String smLighterLegs(String what, String when) {
    return '脚を軽めに：$what（$when）';
  }

  @override
  String smLighterUpper(String what, String when) {
    return '上半身を軽めに：$what（$when）';
  }

  @override
  String smEasyCardio(String what, String when) {
    return '有酸素は楽なまま：$what（$when）';
  }

  @override
  String smHarder(String when) {
    return '今日は少し多めに：休養日は$when';
  }

  @override
  String get smWhenTomorrow => '明日';

  @override
  String smWhenOn(String weekday) {
    return '$weekday';
  }

  @override
  String get smPlanAsUsual => 'いつもどおり計画';

  @override
  String get smFollowPlans => '予定を考慮する';

  @override
  String get dtToday => '今日';

  @override
  String dtNextLifting(String what, String when) {
    return '次：$what · $when';
  }

  @override
  String get dtTrainAgain => '今日もう一度トレーニング';

  @override
  String get dtAgainTitle => '今日2回目のセッション';

  @override
  String get dtAgainBody => '今日すでに鍛えた筋肉は、自分で選ばないかぎり、ほかの筋肉に譲ります。';

  @override
  String dtBackToNext(String when) {
    return '代わりに$whenに予定する';
  }

  @override
  String dtSessionLine(String name, int minutes) {
    return '$name · $minutes分';
  }

  @override
  String get dtInProgressBody => '別のワークアウトを始める前に、これを終了してください。';

  @override
  String dtDoneLine(String what) {
    return '今日：$what';
  }

  @override
  String dtDoneLineFrom(String what, String store) {
    return '今日：$what（$storeから）';
  }

  @override
  String dtNextCardio(String when) {
    return '次の有酸素 · $when';
  }

  @override
  String get dtEasyOnly => '楽なものだけ：今日のセッションがきつめか長めでした。';

  @override
  String get smWhenToday => '今日';

  @override
  String smNoCardioBlock(String what, String when) {
    return '有酸素なし：$what（$when）';
  }

  @override
  String get cardioWhyEasyAfterToday => '今日すでにきつめか長めのセッションをしたので、楽に行います。';

  @override
  String get cardioWhyEasyForReadiness => '今日はコンディションが低いので、楽に行います。';

  @override
  String get daTodayInline => '今日';

  @override
  String daTomorrowInline(String weekday) {
    return '明日 · $weekday';
  }

  @override
  String get daWhyNoLifting => '今日の分：今日はまだ筋トレをしていません。';

  @override
  String get daWhyNoCardio => '今日の分：今日はまだ有酸素をしていません。';

  @override
  String get daWhyPlanned => '今日の分：今日のプランに入っています。';

  @override
  String get daWhyWeekNeeds => '今日の分：ここで行わないと、今週の有酸素が残りの日に収まりません。';

  @override
  String daWhyLifted(String when, String what) {
    return '$whenの分：今日はすでに$whatをしました。';
  }

  @override
  String daWhyLiftedNoCardio(String when, String what) {
    return '$whenの分：今日は$whatをしました。今日の有酸素の予定はありません。';
  }

  @override
  String daWhyCardioDone(String when, String what) {
    return '$whenの分：今日の$whatで、今日の有酸素は足りています。';
  }

  @override
  String daWhyCardioDoneFrom(String when, String what, String store) {
    return '$whenの分：$storeから取り込んだ今日の$whatで、今日の有酸素は足りています。';
  }

  @override
  String daWhyCardioCounts(String when, String what) {
    return '$whenの分：今日の$whatが、今日のトレーニングとして数えられています。';
  }

  @override
  String daWhyCardioCountsFrom(String when, String what, String store) {
    return '$whenの分：$storeから取り込んだ今日の$whatが、今日のトレーニングとして数えられています。';
  }

  @override
  String get daWhyInProgress => 'ワークアウトが進行中です。別のものを始める前に終了してください。';

  @override
  String daBasis(String parts) {
    return '根拠：$parts。';
  }

  @override
  String daJoin2(String a, String b) {
    return '$a、$b';
  }

  @override
  String daJoin3(String a, String b, String c) {
    return '$a、$b、$c';
  }

  @override
  String get daPartToday => '今日のトレーニング';

  @override
  String daPartTodayHealth(String store) {
    return '今日のトレーニング（$storeを含む）';
  }

  @override
  String get daPartRecovery => '回復状況';

  @override
  String get daPartWeekPlan => '週間プラン';

  @override
  String get daPartCardioGoal => '週の有酸素目標';

  @override
  String get daChangeWeekPlan => '週間プラン';

  @override
  String get daChangeProfile => 'トレーニングプロフィール';

  @override
  String get daChangeCardio => '有酸素の設定';

  @override
  String get daAddCardio => '今日の有酸素を追加';

  @override
  String daSeeWorkout(String when) {
    return '$whenのワークアウトを見る';
  }

  @override
  String daSeeSession(String when) {
    return '$whenのセッションを見る';
  }

  @override
  String get daHideNext => '隠す';

  @override
  String get daCaptionToday => '今日の分';

  @override
  String get daCaptionDone => '今日は完了';

  @override
  String get daCaptionInProgress => '進行中';

  @override
  String get anTitle => 'プランチェック';

  @override
  String get anOpen => 'チェックをすべて見る';

  @override
  String anCountOnTarget(int count) {
    return '目標どおり$count件';
  }

  @override
  String anCountWorthALook(int count) {
    return '確認したい点$count件';
  }

  @override
  String anCountHoldingBack(int count) {
    return '足を引っ張る点$count件';
  }

  @override
  String get anAllOnTarget => 'すべての項目が目標どおりです。';

  @override
  String anCheckedFor(String goal, String level) {
    return '$goal · $levelで確認';
  }

  @override
  String get anChangeProfile => '目標を変更';

  @override
  String get anEmpty => '種目を追加すると、このプランの評価が分かります。';

  @override
  String get anSessionNote =>
      'これは1回分のセッションです。週単位のチェックには1週間分が必要です。ルーティンを週間プランかプログラムに入れてください。';

  @override
  String get anStatusOnTarget => '目標どおり';

  @override
  String get anStatusWorthALook => '確認したい点';

  @override
  String get anStatusHoldingBack => '足を引っ張る点';

  @override
  String get anGuideline => '目安';

  @override
  String get anGuidelineNote => 'これは目安で、採点ではありません。研究でも明確な基準は決まっていません。';

  @override
  String anInWeeks(String weeks) {
    return '第$weeks週';
  }

  @override
  String anInWeek(String week) {
    return '第$week週';
  }

  @override
  String get anInEveryWeek => '毎週';

  @override
  String anSets(num count, String value) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$valueセット',
    );
    return '$_temp0';
  }

  @override
  String anDays(num count, String value) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$value日',
    );
    return '$_temp0';
  }

  @override
  String anMinutes(String minutes) {
    return '$minutes分';
  }

  @override
  String anNotClassified(String names) {
    return '動作の種類が未分類：$names。筋肉には数えますが、動作パターンやバランスには数えません。';
  }

  @override
  String get anCheckKeyLift => '主要リフト';

  @override
  String get anCheckMuscleVolume => '週のセット数';

  @override
  String get anCheckMuscleFrequency => '筋肉ごとのトレーニング日数';

  @override
  String get anCheckMovementPatterns => '動作パターン';

  @override
  String get anCheckPushPull => 'プッシュとプル';

  @override
  String get anCheckQuadHinge => '脚：膝と股関節';

  @override
  String get anCheckRepRange => 'レップ範囲';

  @override
  String get anCheckBackToBack => '連続する日';

  @override
  String get anCheckSessionMuscle => '1回あたりの筋肉別セット数';

  @override
  String get anCheckSessionWorkload => '1回の量';

  @override
  String get anCheckSessionTime => '1回の時間';

  @override
  String get anCheckProgression => '漸進';

  @override
  String get anCheckDeload => '軽めの週';

  @override
  String get anCheckEffort => '強度の目標';

  @override
  String get anSectionFindings => '確認するポイント';

  @override
  String get anSectionOnTarget => '目標どおり';

  @override
  String get anSectionWeeks => '週';

  @override
  String get anWeeksHint => '各週のセット数。週をタップすると確認できます。';

  @override
  String anWeekShort(String week) {
    return 'W$week';
  }

  @override
  String get anWeekLighter => '軽め';

  @override
  String anShowingWeek(String week) {
    return '第$week週';
  }

  @override
  String get anSectionVolume => '筋肉ごとの週セット数';

  @override
  String get anVolumeHint => '網かけ：目標に合った範囲。筋肉をタップすると、鍛えている種目が分かります。';

  @override
  String get anSectionGrid => '日ごとの筋肉';

  @override
  String get anGridHint => '各日の筋肉別セット数。枠付き：2日続けて負荷が高い。';

  @override
  String get anSectionFigure => 'からだで見るセット数';

  @override
  String get anSectionBalance => 'バランス';

  @override
  String get anBalancePush => 'プッシュ';

  @override
  String get anBalancePull => 'プル';

  @override
  String get anBalanceKnee => '膝';

  @override
  String get anBalanceHip => 'ヒップ';

  @override
  String anBalanceRange(String min, String max, String first, String second) {
    return '目安：$secondは$firstの$min〜$max倍';
  }

  @override
  String get anSectionPatterns => '動作パターン';

  @override
  String get anPatternMissing => 'なし';

  @override
  String get anSectionReps => 'レップ範囲';

  @override
  String get anRepsHeavy => '高重量 1〜5';

  @override
  String get anRepsModerate => '中重量 6〜12';

  @override
  String get anRepsLight => '軽重量 13+';

  @override
  String get anSectionTime => '1回の時間';

  @override
  String anTimeBudget(String minutes) {
    return '1回の時間：$minutes分';
  }

  @override
  String get anTimeNoBudget => 'トレーニングプロフィールを保存すると、使える時間と照らし合わせます。';

  @override
  String anDrillTarget(String min, String max) {
    return '目標に合った範囲：週$min〜$maxセット';
  }

  @override
  String anDrillEmpty(String muscle) {
    return 'このプランには$muscleを鍛える種目がありません。';
  }

  @override
  String get anDrillHelper => '補助筋はセットの一部として数えます。';

  @override
  String anDrillPerWeek(String sets) {
    return '週$sets';
  }

  @override
  String get anPatternSquat => 'スクワット';

  @override
  String get anPatternHinge => 'ヒップヒンジ';

  @override
  String get anPatternHorizontalPush => '水平プッシュ';

  @override
  String get anPatternVerticalPush => 'オーバーヘッドプッシュ';

  @override
  String get anPatternHorizontalPull => 'ロー';

  @override
  String get anPatternVerticalPull => '垂直プル';

  @override
  String get anLiftSquat => 'スクワット';

  @override
  String get anLiftBench => 'ベンチプレス';

  @override
  String get anLiftDeadlift => 'デッドリフト';

  @override
  String get anLiftOverhead => 'オーバーヘッドプレス';

  @override
  String anVolumeTitle(String muscle, String sets) {
    return '$muscle：週$sets';
  }

  @override
  String anVolumeLow(String min, String max) {
    return '目標に合う週$min〜$maxセットを下回っています。このあたりまでは、週のセット数が増えるほど成長も増えます。';
  }

  @override
  String get anVolumeMissing => '直接鍛える種目がプランにありません。';

  @override
  String anVolumeHigh(String min, String max) {
    return '目標に合う週$min〜$maxセットを上回っています。これ以上増やしても成長はほとんど増えず、回復の負担になります。';
  }

  @override
  String anFrequencyTitle(String muscle, String days) {
    return '$muscle：週$days';
  }

  @override
  String anFrequencyBody(String days) {
    return '週$days以上に分けると、同じセット数でも効果が高まります。';
  }

  @override
  String anSessionMuscleTitle(String muscle, String sets, String day) {
    return '$muscle：$dayに$sets';
  }

  @override
  String anSessionMuscleBody(String sets) {
    return '1回のセッションで1つの筋肉に約$setsを超えると、増やしても効果はわずかです。';
  }

  @override
  String anBackToBackTitle(String muscle, String day, String nextDay) {
    return '$muscle：$dayと$nextDay';
  }

  @override
  String anBackToBackSameTitle(String muscle, String day) {
    return '$muscle：$day、2日連続';
  }

  @override
  String anBackToBackBody(String sets, String nextSets) {
    return '2日続けて$setsと$nextSetsでは、回復する時間がほとんどありません。';
  }

  @override
  String anPatternTitle(String pattern) {
    return '$patternがありません';
  }

  @override
  String get anPatternBody => '基本の動作をそろえたプランなら、全身をバランスよく鍛えられます。';

  @override
  String anPushPullTitle(String push, String pull) {
    return '週にプッシュ$push · プル$pull';
  }

  @override
  String get anPushPullBody => 'プルとプッシュを同じくらい行うのが一般的な目安です。';

  @override
  String anQuadHingeTitle(String quad, String hinge) {
    return '週に膝$quad · 股関節$hinge';
  }

  @override
  String get anQuadHingeBody =>
      '股関節の種目（ヒンジ、レッグカール）を、膝の種目（スクワット、ランジ、レッグエクステンション）と同じくらい行うのが一般的な目安です。';

  @override
  String anRepsHeavyTitle(String share) {
    return 'セットの$share%が1〜5回';
  }

  @override
  String get anRepsHeavyBody =>
      'この目標では、ほとんどのセットを6回以上で行うのが効果的です。非常に重いセットは、同じ成長でも回復の負担が大きくなります。';

  @override
  String get anRepsNoHeavyTitle => '主要リフトに高重量セットがありません';

  @override
  String anRepsFewHeavyTitle(String share) {
    return '主要リフトの$share%が高重量セット';
  }

  @override
  String get anRepsStrengthBody =>
      '筋力を伸ばすには、強くなりたいリフトで1〜5回の高重量セットを行うのが最も効果的です。';

  @override
  String anKeyLiftMissingTitle(String lift) {
    return '$liftがありません';
  }

  @override
  String get anKeyLiftMissingBody => 'リフトを強くするには、プランの中でそのリフトを練習する必要があります。';

  @override
  String anKeyLiftTitle(String lift, String sets, String days) {
    return '$lift：週$daysで$sets';
  }

  @override
  String anKeyLiftBody(String sets, String days) {
    return '週に約$setsを$days以上に分けて行うと、筋力が伸びます。';
  }

  @override
  String anWorkloadTitle(String day, String sets) {
    return '$day：$sets';
  }

  @override
  String anWorkloadBody(String sets) {
    return '1回に約$setsを超えると、最後のほうは集中力も強度も落ちます。';
  }

  @override
  String anTimeTitle(String day, String minutes) {
    return '$day：約$minutes';
  }

  @override
  String anTimeBody(String minutes) {
    return '1回に使える$minutesを超えています。';
  }

  @override
  String get anProgressionTitle => '毎週同じ内容です';

  @override
  String get anProgressionBody =>
      '週ごとの変化も漸進ルールもないため、いつ重量やレップを増やすかがプランから分かりません。';

  @override
  String anDeloadMissingTitle(String weeks) {
    return '$weeks週間、軽めの週がありません';
  }

  @override
  String get anDeloadMissingBody => '時々軽めの週を入れると疲労が抜け、きつい週の効果が続きます。';

  @override
  String anDeloadHeavyTitle(String week) {
    return '第$week週はほとんど軽くなっていません';
  }

  @override
  String anDeloadHeavyBody(String share) {
    return '同じ強度で、通常の週の$share%のセットが残っています。';
  }

  @override
  String get anEffortTitle => '強度の目標がありません';

  @override
  String get anEffortBody => 'どのくらい追い込むかの指定がないため、攻める週と抑える週を区別できません。';

  @override
  String get anOnTargetBody => '変更の必要はありません。';

  @override
  String anFixAddSets(String sets, String muscle) {
    return '$muscleを週に約$sets増やしましょう。';
  }

  @override
  String anFixRemoveSets(String sets, String muscle) {
    return '$muscleを週に約$sets減らしましょう。';
  }

  @override
  String anFixSpread(String muscle, String days) {
    return '$muscleは週$daysに分けましょう：一部のセットを別の日に移します。';
  }

  @override
  String anFixMoveSets(String sets, String muscle, String day) {
    return '$muscleの約$setsを$dayから別の日に移しましょう。';
  }

  @override
  String anFixSpaceDays(String day, String nextDay, String muscle) {
    return '$dayと$nextDayの間に休養日を入れるか、どちらかから$muscleの種目を移しましょう。';
  }

  @override
  String anFixSpaceSameDay(String day, String muscle) {
    return '$dayと次の$dayの間に休養日を入れるか、どちらかから$muscleの種目を移しましょう。';
  }

  @override
  String get anFixPatternSquat => 'スクワット、レッグプレス、ランジのいずれかを追加しましょう。';

  @override
  String get anFixPatternHinge =>
      'ルーマニアンデッドリフト、ヒップスラスト、バックエクステンションのいずれかを追加しましょう。';

  @override
  String get anFixPatternHorizontalPush => 'ベンチプレス、腕立て伏せ、チェストプレスのいずれかを追加しましょう。';

  @override
  String get anFixPatternVerticalPush => 'オーバーヘッドプレスを追加しましょう。';

  @override
  String get anFixPatternHorizontalPull => 'ローイング種目を追加しましょう。';

  @override
  String get anFixPatternVerticalPull => '懸垂かプルダウンを追加しましょう。';

  @override
  String anFixMorePull(String sets) {
    return 'ローイングかプルダウンを週に約$sets増やしましょう。';
  }

  @override
  String anFixMorePush(String sets) {
    return 'プレスか腕立て伏せを週に約$sets増やしましょう。';
  }

  @override
  String anFixMoreKnee(String sets) {
    return 'スクワット、ランジ、レッグエクステンションを週に約$sets増やしましょう。';
  }

  @override
  String anFixMoreHip(String sets) {
    return 'ヒンジかレッグカールを週に約$sets増やしましょう。';
  }

  @override
  String get anFixModerateReps => '一部のセットを6〜12回に変えましょう。';

  @override
  String get anFixHeavyReps => '主要リフトの一部を1〜5回の高重量セットにしましょう。';

  @override
  String get anFixLightReps => '13〜20回の軽めのセットを加えましょう。';

  @override
  String anFixTrimSets(String sets, String day) {
    return '$dayを約$sets減らすか、2日に分けましょう。';
  }

  @override
  String anFixTrimMinutes(String minutes, String day) {
    return '$dayを約$minutes短くしましょう：セットを減らすか、休憩を短くします。';
  }

  @override
  String get anFixLiftSquat => 'スクワットかそれに近い種目を追加しましょう。';

  @override
  String get anFixLiftBench => 'ベンチプレスかそれに近い種目を追加しましょう。';

  @override
  String get anFixLiftDeadlift => 'デッドリフトかそれに近い種目を追加しましょう。';

  @override
  String get anFixLiftOverhead => 'オーバーヘッドプレスかそれに近い種目を追加しましょう。';

  @override
  String anFixLiftSets(String sets, String exercise) {
    return '$exerciseを週に約$setsまで増やしていきましょう。';
  }

  @override
  String anFixLiftDays(String exercise, String days) {
    return '$exerciseを週$days行いましょう。';
  }

  @override
  String get anFixProgression => '漸進ルールを設定するか、後半の週を少しきつくしましょう。';

  @override
  String anFixDeload(String weeks) {
    return '約$weeks週ごとに軽めの週を入れましょう。';
  }

  @override
  String anFixLightenDeload(String week) {
    return '第$week週はセットを3分の1ほど減らすか、限界までの余裕を増やしましょう。';
  }

  @override
  String get anFixEffort => '主なメインセットに余力レップを設定しましょう。';

  @override
  String get anSectionSessionVolume => '筋肉ごとのセット数';

  @override
  String get anSessionVolumeHint =>
      'このセッションの筋肉別セット数。網かけ：これを超えると、1回で増やしても効果はわずかです。';

  @override
  String get anWeeksLegend => '薄い棒は軽めの週です。';

  @override
  String anDrillTitle(String muscle, String sets) {
    return '$muscle：週$sets';
  }

  @override
  String get choiceStepperHint => '上下にスワイプして変更';

  @override
  String get choiceFilter => 'フィルター';

  @override
  String choiceFilterLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'フィルター、$count件オン',
      zero: 'フィルター',
    );
    return '$_temp0';
  }

  @override
  String get choiceShowing => '表示中';

  @override
  String get choiceReset => 'リセット';

  @override
  String get choicePrevious => '前へ';

  @override
  String get choiceNext => '次へ';

  @override
  String get choiceRangeLightest => '最軽量';

  @override
  String get choiceRangeHeaviest => '最重量';

  @override
  String get choiceRangeStep => '刻み';

  @override
  String get choiceRangeAlsoHas => 'ほかにある重量';

  @override
  String get choiceRangeAdd => '重量を追加';

  @override
  String choiceRangeRemove(String weight) {
    return '$weightを削除';
  }

  @override
  String get gymWeightsRange => '範囲';

  @override
  String get gymWeightsPickEach => '個別に選ぶ';

  @override
  String gymDumbbellPairs(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count組',
    );
    return '$_temp0';
  }

  @override
  String gymKettlebellCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ケトルベル$count個',
    );
    return '$_temp0';
  }

  @override
  String get gymKettlebellHowMany => 'それぞれの個数';

  @override
  String gymWeightTimes(int count) {
    return '×$count';
  }

  @override
  String gymWeightCountOf(String weight) {
    return '$weightの個数';
  }

  @override
  String get puAvailable => 'アップデートあり';

  @override
  String puVersions(String from, String to) {
    return 'バージョン$from → $to';
  }

  @override
  String puVersionTo(String to) {
    return 'バージョン$to';
  }

  @override
  String puTitle(String program) {
    return '「$program」を更新';
  }

  @override
  String get puStays => '記録したワークアウト、メモ、設定した動画は残ります。入れ替えた種目も残り、新しいセットが適用されます。';

  @override
  String get puStaysEdited =>
      'このプランへの変更は残ります。記録したワークアウト、メモ、設定した動画も残ります。入れ替えた種目も残り、新しいセットが適用されます。';

  @override
  String get puLosesEdits =>
      'あなたのコピーと新しいバージョンは統合できません。更新すると、プランへの変更は置き換えられます。記録したワークアウト、メモ、設定した動画、プランに残っている種目の入れ替えは残ります。';

  @override
  String get puOwn => '新しいバージョンにない種目';

  @override
  String get puOwnHint => 'チェックした種目はプランに残ります。';

  @override
  String get puChanges => '変更点';

  @override
  String get puChangesHint => 'チェックを外すと、その種目は今のままになります。';

  @override
  String get puNoChanges => '種目、セット、メモに変更はありません。';

  @override
  String get puUpdate => 'プログラムを更新';

  @override
  String get puReplace => '自分のバージョンを置き換える';

  @override
  String get puReplaceTitle => '自分のバージョンを置き換えますか？';

  @override
  String puReplaceBody(String program) {
    return '「$program」への変更は失われます。この操作は取り消せません。';
  }

  @override
  String get puKeep => '自分のバージョンを残す';

  @override
  String puUpdated(String program) {
    return '「$program」を更新しました';
  }

  @override
  String get puNotUpdated => 'その間にプランが変更されました。何も更新していません。';

  @override
  String get puEveryWeek => '毎週';

  @override
  String puWeeks(int count, String weeks) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '第$weeks週',
    );
    return '$_temp0';
  }

  @override
  String puFromTo(String what, String from, String to) {
    return '$what $from → $to';
  }

  @override
  String get puWeekCount => '週';

  @override
  String get puPercent => '1RMの％';

  @override
  String get puReps => 'レップ';

  @override
  String get puWarmups => 'ウォームアップ';

  @override
  String get puRest => '休憩';

  @override
  String get puAdded => '追加';

  @override
  String get puRemoved => '削除';

  @override
  String puReplacedBy(String exercise) {
    return '「$exercise」に置き換え';
  }

  @override
  String get puRestChanged => '休憩の変更';

  @override
  String get puWarmupsChanged => 'ウォームアップセットの変更';

  @override
  String get puTechniqueChanged => '最終セットのテクニックの変更';

  @override
  String get puSubstitutesChanged => '代替種目の変更';

  @override
  String get puOtherChanged => '順番、スーパーセット、記録方法の変更';

  @override
  String puNotes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count種目のメモが書き直されています。',
    );
    return '$_temp0';
  }

  @override
  String puVideos(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count種目の動画が変わります。',
    );
    return '$_temp0';
  }

  @override
  String puRenamed(String from, String to) {
    return '「$from」は「$to」という名前になりました。';
  }

  @override
  String bpWeekPager(String unit, int week, int total) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'サイクル$week',
      'other': '第$week週',
    });
    return '$_temp0（全$total）';
  }

  @override
  String get chartRange1M => '1か月';

  @override
  String get chartRange3M => '3か月';

  @override
  String get chartRange6M => '6か月';

  @override
  String get chartRange1Y => '1年';

  @override
  String get chartRangeAll => 'すべて';

  @override
  String get bodyChartRangeTooFew => 'この期間の体重測定が2回未満です。もっと長い期間を選んでください。';

  @override
  String get libFilterShow => '表示';

  @override
  String libFilterOnlyGym(String gym) {
    return '「$gym」にあるものだけ';
  }

  @override
  String libFilterGymHides(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count種目を隠します',
      zero: 'ここで隠れる種目はありません',
    );
    return '$_temp0';
  }

  @override
  String thProgramSpot(String unit, String program, int week, int day) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'サイクル$week',
      'other': '第$week週',
    });
    return '$program · $_temp0 · $day日目';
  }

  @override
  String thProgramDay(String program, int day) {
    return '$program · $day日目';
  }

  @override
  String thWeekDay(String unit, int week, int day) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'サイクル$week',
      'other': '第$week週',
    });
    return '$_temp0 · $day日目';
  }

  @override
  String get thPlannedEyebrow => '今日の予定';

  @override
  String thAboutMinutes(int minutes) {
    return '約$minutes分';
  }

  @override
  String thMoreExercises(int count) {
    return 'ほか$count件';
  }

  @override
  String thAlsoToday(String what) {
    return '今日はほかに：$what';
  }

  @override
  String get thDoSomethingElse => '別のことをする';

  @override
  String get thTrainAnyway => 'それでもトレーニングする';

  @override
  String get thStart => '開始';

  @override
  String thInsteadOf(String name) {
    return '「$name」の代わり';
  }

  @override
  String get thInsteadOfRest => '休養日にトレーニング';

  @override
  String thStaysPlanned(String name) {
    return 'スキップしないかぎり、「$name」は予定に残ります。';
  }

  @override
  String get thOptSmart => 'スマートワークアウト';

  @override
  String get thOptSmartBody => '回復している筋肉から今日のために作成';

  @override
  String get thOptRoutine => 'ルーティン';

  @override
  String get thOptRoutineNone => '作成するか、テンプレートから始める';

  @override
  String get thOptOtherDay => '今週の別の日';

  @override
  String get thOptCardio => '有酸素';

  @override
  String get thOptCardioBody => 'ラン、バイク、ローイングなど';

  @override
  String get thOptEmpty => '空のワークアウト';

  @override
  String get thOptEmptyBody => '進めながら種目を追加';

  @override
  String get thOptSkip => 'この日をスキップ';

  @override
  String thAndMore(String names, int count) {
    return '$names ほか$count件';
  }

  @override
  String get thInProgress => '進行中';

  @override
  String thExercisesOf(int done, int total) {
    return '$done/$total種目';
  }

  @override
  String thSetsOf(int done, int total) {
    return '$done/$totalセット';
  }

  @override
  String get thNext => '次へ';

  @override
  String thElapsed(int minutes) {
    return '$minutes分';
  }

  @override
  String get thEndWorkout => 'ワークアウトを終了';

  @override
  String get thEndTitle => 'このワークアウトを終了しますか？';

  @override
  String get thEndBody => '記録した内容は残ります。あとで概要から編集できます。';

  @override
  String get thEndConfirm => 'ワークアウトを終了';

  @override
  String get dsDoneToday => '今日は完了';

  @override
  String dsTotal(String facts) {
    return '合計：$facts';
  }

  @override
  String dsSessions(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countセッション',
    );
    return '$_temp0';
  }

  @override
  String dsRecords(int count, String names) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '自己ベスト$count件：$names',
    );
    return '$_temp0';
  }

  @override
  String thUpNext(String when) {
    return '次 · $when';
  }

  @override
  String get thRestEyebrow => '休養日';

  @override
  String get thRestTitle => 'しっかり回復して、もっと強く';

  @override
  String get thRestBody => '回復もトレーニングのうちです。追加のセッションより、睡眠と散歩が役立ちます。';

  @override
  String get thPartLegs => '脚';

  @override
  String get thPartPush => '胸、肩、上腕三頭筋';

  @override
  String get thPartPull => '背中と上腕二頭筋';

  @override
  String get thReadyFresh => '回復済み';

  @override
  String get thReadyAlmost => 'ほぼ回復';

  @override
  String get thReadyToday => '今日中に回復';

  @override
  String get thReadyTomorrow => '明日回復';

  @override
  String thReadyOn(String weekday) {
    return '$weekdayに回復';
  }

  @override
  String get thNothingEyebrow => '今日の予定はありません';

  @override
  String get thNothingTitle => '気が向いたらトレーニング';

  @override
  String get thStartSmart => 'スマートワークアウトを開始';

  @override
  String thSmartAbout(String title, int minutes) {
    return '$title · 約$minutes分';
  }

  @override
  String get thRoutinesTitle => 'または自分のルーティンから';

  @override
  String thAllRoutines(int count) {
    return '$count件すべて';
  }

  @override
  String get thStartEmpty => '空のワークアウトを開始';

  @override
  String get thWelcome => 'ようこそ';

  @override
  String get thFirstTitle => '最初のワークアウトを始めましょう';

  @override
  String get thFirstBody => '既製のプログラムを選ぶと、「今日」に毎日の内容が表示されます。';

  @override
  String get thPickProgram => 'プログラムを選ぶ';

  @override
  String thCycleWorkouts(int done, int planned) {
    String _temp0 = intl.Intl.pluralLogic(
      planned,
      locale: localeName,
      other: 'このサイクルのワークアウト$done/$planned回',
    );
    return '$_temp0';
  }

  @override
  String thLiftingDays(int done, int planned) {
    return '筋トレ日$done/$planned';
  }

  @override
  String thLiftingDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '筋トレ$count日',
    );
    return '$_temp0';
  }

  @override
  String thCardioOf(int done, int target) {
    return '有酸素$done/$target分';
  }

  @override
  String thCardioMinutes(int minutes) {
    return '有酸素$minutes分';
  }

  @override
  String get thLegsRecovering => '脚は回復中';

  @override
  String get thLegsFresh => '脚は回復済み';

  @override
  String get thUpperRecovering => '上半身は回復中';

  @override
  String get thUpperFresh => '上半身は回復済み';

  @override
  String thStripDay(String day, String state) {
    return '$day：$state';
  }

  @override
  String get thStripTrained => '実施済み';

  @override
  String get thStripLifting => '筋トレの予定';

  @override
  String get thStripCardio => '有酸素の予定';

  @override
  String get thStripFree => '予定なし';

  @override
  String get cardioYourWeek => 'あなたの1週間';

  @override
  String get cardioWeeklyTarget => '週の目標';

  @override
  String get cardioTargetNone => 'なし';

  @override
  String get cardioNoCardioPlanned => '有酸素は計画しません';

  @override
  String get cardioAfterLifting => '筋トレの後';

  @override
  String get cardioAfterLiftingHint => '筋トレ日の締めに短く楽な有酸素';

  @override
  String get cardioStandalone => '単独のセッション';

  @override
  String get cardioStandaloneHint => '筋トレのない日に';

  @override
  String get cardioShapeLength => '長さ';

  @override
  String get cardioShapeActivity => 'アクティビティ';

  @override
  String cardioSettingsRowSubtitle(int minutes, String shapes) {
    return '週$minutes分 · $shapes';
  }

  @override
  String get cardioShapesBoth => '筋トレの後 + 単独';

  @override
  String get cardioShapesAfter => '筋トレの後';

  @override
  String get cardioShapesStandalone => '単独';

  @override
  String get cardioSettingsRowNone => '有酸素の計画なし';

  @override
  String get wpReasonAfterLifting => '筋トレ後の楽なクールダウン：からだは温まっているので、ウォームアップは不要です。';

  @override
  String get cardioWhyAfterLifting => '今日の筋トレ後の短く楽な有酸素：ウォームアップなしで、そのままゾーン2へ。';

  @override
  String wpPlusCardio(int minutes) {
    return '+ 有酸素$minutes分';
  }

  @override
  String get daWhyAfterLifting => '筋トレ後の楽な有酸素がまだ残っています。';

  @override
  String get gymWeightBands => 'トレーニングバンド';

  @override
  String get gymBandsUnlisted => '未登録 · 任意の色';

  @override
  String gymBandsSummary(int count, String from, String to) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'バンド$count本 · $from〜$to',
    );
    return '$_temp0';
  }

  @override
  String get gymBandsHint => '軽い順です。ドラッグで並べ替え：この順番が、楽なものからきついものへの段階になります。';

  @override
  String get gymBandsEmpty => 'バンドはまだ登録されていません。登録するまでは、基本の色から選びます。';

  @override
  String get gymBandsStartPower => 'パワーバンド';

  @override
  String get gymBandsStartMini => 'ミニバンド';

  @override
  String get gymBandsStartFrom => '一般的なセットから始める';

  @override
  String get gymBandAdd => 'バンドを追加';

  @override
  String get gymBandsSort => '強度順に並べ替え';

  @override
  String get gymBandsClear => 'リストをクリア';

  @override
  String gymBandEdit(String band) {
    return '「$band」を編集';
  }

  @override
  String get gymBandColour => '色';

  @override
  String get gymBandName => '名前';

  @override
  String get gymBandNameHint => '任意（例：ライト、41 mm）';

  @override
  String gymBandResistance(String unit) {
    return '強度（$unit）';
  }

  @override
  String get gymBandResistanceHint => '任意。バンドは範囲で表示されることが多いですが、1つの値でもかまいません。';

  @override
  String get gymBandFrom => '下限';

  @override
  String get gymBandTo => '上限';

  @override
  String get gymBandCount => '本数';

  @override
  String get gymBandRemove => 'バンドを削除';

  @override
  String gymBandRange(String from, String to) {
    return '$from〜$to';
  }

  @override
  String get choiceGymBands => 'このジムのバンド';

  @override
  String get choiceGymBandsAssist => 'ジムのバンド（補助）';

  @override
  String get choiceGymBandsResist => 'ジムのバンド（負荷）';

  @override
  String get choiceGymBandsHelp =>
      'セットごとに、トレーニングするジムのバンドを軽い順から1本選びます。バンドが未登録のジムでは、基本の色を表示します。';

  @override
  String get bandRoleTitle => 'バンドの役割';

  @override
  String get bandRoleAssists => '補助';

  @override
  String get bandRoleResists => '負荷';

  @override
  String get bandRoleAssistsHelp => '軽いバンドほどきつく、バンドなしが最もきつくなります。';

  @override
  String get bandRoleResistsHelp => '強いバンドほどきつくなります。1セットに1本です。';

  @override
  String get bandTarget => '目標のバンド';

  @override
  String get bandTargetNone => 'なし';

  @override
  String bandTargetSummary(String band) {
    return '$bandのバンド';
  }

  @override
  String get choiceUseOwnList => '代わりに自分のリストを使う';

  @override
  String bandEstimatedLoad(String weight) {
    return '≈ $weight（推定）';
  }

  @override
  String get cardioPhaseHaptics => 'フェーズの切り替えで振動';

  @override
  String get cardioPhaseHapticsHint =>
      '有酸素が次のフェーズに移るとき、スマートフォンとApple Watchが強く振動します。';

  @override
  String get cardioPhaseCues => 'フェーズの切り替えを表示と音で知らせる';

  @override
  String get cardioPhaseCuesHint => '3秒のカウントダウンと全画面バナーを、休憩タイマーの音とともに表示します。';

  @override
  String cardioPhaseOf(int phase, int phases) {
    return 'フェーズ$phase/$phases';
  }

  @override
  String cardioRoundOf(int round, int rounds) {
    return 'ラウンド$round/$rounds';
  }

  @override
  String get cardioPhaseLeft => '残り';

  @override
  String cardioPhaseThen(String phase) {
    return '次は$phase';
  }

  @override
  String get cardioPhaseLast => '最後のフェーズ';

  @override
  String get cardioPhaseByHand => '終わったら「次へ」をタップ';

  @override
  String get cardioPhaseRestart => 'フェーズをやり直す';

  @override
  String get cardioPhaseRestarted => 'フェーズをやり直しました';

  @override
  String get cardioPhaseTimeline => 'セッション';

  @override
  String cardioPhaseToGo(String time) {
    return 'あと$time';
  }

  @override
  String get cardioPhaseNow => '現在';

  @override
  String cardioPhaseStartsIn(String phase) {
    return 'まもなく$phase';
  }

  @override
  String cardioPhaseStarted(String phase) {
    return '現在：$phase';
  }

  @override
  String get cardioLiveFullScreen => '全画面';

  @override
  String get cardioLiveFullScreenHint => '終了すると、時間、距離、心拍数が次のセットに保存されます。';

  @override
  String get devicesHeartFrom => '心拍数の取得元';

  @override
  String devicesHeartUsing(String device) {
    return '$deviceを使用';
  }

  @override
  String devicesHeartFallback(String primary, String device) {
    return '$primaryから届いていません · $deviceを使用';
  }

  @override
  String get devicesHeartNone => '心拍数が届いていません';

  @override
  String get devicesHeartInUse => '使用中の心拍数';

  @override
  String get tabWellness => 'ウェルネス';

  @override
  String get profileExercisesHint => 'ライブラリ、自分の種目、動画';

  @override
  String get wlRowOff => 'オフ';

  @override
  String get wlRowOn => 'オン';

  @override
  String wlRowOnWith(String store) {
    return 'オン · $store';
  }

  @override
  String get wlPageOn => 'すべてをまとめて設定';

  @override
  String get wlPageOff => 'オフ';

  @override
  String get wlMasterOnHint => '「今日」にコンディション、睡眠、筋肉痛を表示し、「ウェルネス」タブを追加';

  @override
  String get wlMasterOffHint => 'オフ：「今日」のカードも「ウェルネス」タブも表示しません';

  @override
  String get wlGroupConnections => '接続';

  @override
  String get wlGroupToday => '「今日」に表示';

  @override
  String get wlGroupTab => '「ウェルネス」タブに表示';

  @override
  String get wlGroupSleep => '睡眠';

  @override
  String get wlGroupData => 'データ';

  @override
  String get wlSyncHint => 'ワークアウトと体重を書き込み、睡眠と心臓のデータを読み取ります';

  @override
  String get wlSyncHintOff => 'ワークアウトと体重の書き込みは続きます';

  @override
  String get wlAllowAction => '許可';

  @override
  String get wlSoreness => '筋肉痛';

  @override
  String get wlSorenessHint => 'まだ回復中の筋肉';

  @override
  String get wlScores => 'コンディションと睡眠のスコア';

  @override
  String get wlScoresHint => 'オフにすると「今日」からも両方消えます';

  @override
  String get wlTrainingLoad => 'トレーニング負荷';

  @override
  String get wlTrainingLoadHint => 'ストレインのダイヤルと負荷カード';

  @override
  String get wlShownWithActivity => '記録またはインポートしたアクティビティがあるときに表示';

  @override
  String get wlMuscleRecovery => '筋肉の回復';

  @override
  String get wlBiomarkers => 'からだの指標';

  @override
  String get wlBodyWeightOnly => 'ウォッチなしでは体重のみ';

  @override
  String get wlNeedsWatch => 'ウォッチが必要';

  @override
  String get wlSleepGoal => '睡眠の目標';

  @override
  String get wlSleepGoalBody => '普段の夜に目指す睡眠時間です。トレーニングと睡眠負債の分が加わります。';

  @override
  String get wlSleepGoalSteps => '15分刻み · 6〜10時間';

  @override
  String wlHours(int hours) {
    return '$hours時間';
  }

  @override
  String wlHoursMinutes(int hours, String minutes) {
    return '$hours時間$minutes';
  }

  @override
  String wlDuration(int hours, String minutes) {
    return '$hours時間$minutes分';
  }

  @override
  String wlMinutes(int minutes) {
    return '$minutes分';
  }

  @override
  String get wlDone => '完了';

  @override
  String get wlReadiness => 'コンディション';

  @override
  String get wlSleep => '睡眠';

  @override
  String get wlStrain => 'ストレイン';

  @override
  String get wlNoData => 'データなし';

  @override
  String get wlNeedsAccess => 'アクセスが必要';

  @override
  String get wlLearning => '学習中';

  @override
  String get wlNotScored => '未評価';

  @override
  String wlAsleep(String time) {
    return '睡眠 $time';
  }

  @override
  String wlLearningCount(int nights, int total) {
    return '$nights/$total';
  }

  @override
  String get wlNoSleepLastNight => '昨夜の睡眠データなし';

  @override
  String get wlNoSleepThatNight => 'その夜の睡眠データなし';

  @override
  String wlLearningOf(int nights, int total) {
    return '普段の値を学習中：$nights/$total泊';
  }

  @override
  String wlStrainPoints(int points) {
    String _temp0 = intl.Intl.pluralLogic(
      points,
      locale: localeName,
      other: '負荷$pointsポイント',
    );
    return '$_temp0';
  }

  @override
  String wlStrainSub(int points) {
    String _temp0 = intl.Intl.pluralLogic(
      points,
      locale: localeName,
      other: '$pointsポイント',
    );
    return '$_temp0';
  }

  @override
  String get wlNothingYet => '今日はまだありません';

  @override
  String get wlRestDay => '休養日';

  @override
  String get wlAddTitle => '睡眠とコンディションを追加';

  @override
  String get wlAddBody => '毎朝、コンディションと睡眠のスコアを表示し、低い日には軽めのセッションを提案します。';

  @override
  String wlConnect(String store) {
    return '$storeを接続';
  }

  @override
  String get wlConnectNote => '読み取りのみ。オンにしたときだけアカウントに送られます。';

  @override
  String get wlNewTitle => '新機能：睡眠とコンディション';

  @override
  String wlNewBody(String store) {
    return 'ワークアウトはすでに$storeと同期しています。睡眠と心臓のデータを許可すると、Sore Todayが夜と朝を評価します。';
  }

  @override
  String get wlStatusCalibrating => '調整中';

  @override
  String get wlStatusBelow => '普段より少ない';

  @override
  String get wlStatusSteady => '安定';

  @override
  String get wlStatusBuilding => '向上中';

  @override
  String get wlStatusPushing => '攻めの週';

  @override
  String get wlStatusOverreaching => '負荷過多';

  @override
  String get wlLineCalibrating => '普段の1週間を学習中：4週間と8日のトレーニングが必要です。';

  @override
  String get wlLineBelow => '普段の1週間より少なめです。';

  @override
  String get wlLineSteady => '今のレベルを保っています。';

  @override
  String get wlLineBuilding => '普段より少し多め：ここから成長が生まれます。';

  @override
  String get wlLinePushing => '負荷の大きい週です。睡眠とコンディションに気を付けましょう。';

  @override
  String get wlLineOverreaching => '普段の1週間を大きく上回っています。';

  @override
  String wlLoadWeek(int points, String ratio) {
    String _temp0 = intl.Intl.pluralLogic(
      points,
      locale: localeName,
      other: '7日間で$pointsポイント · 普段の週の$ratio倍',
    );
    return '$_temp0';
  }

  @override
  String wlLoadWeekPlain(int points) {
    String _temp0 = intl.Intl.pluralLogic(
      points,
      locale: localeName,
      other: '7日間で$pointsポイント',
    );
    return '$_temp0';
  }

  @override
  String wlUsualMark(int points) {
    return '普段 $points';
  }

  @override
  String wlLiftingPoints(int points) {
    return '筋トレ $points';
  }

  @override
  String wlCardioPoints(int points) {
    return '有酸素 $points';
  }

  @override
  String wlLastNight(String from, String to) {
    return '昨夜 $from – $to';
  }

  @override
  String get wlHrv => 'HRV';

  @override
  String get wlNightHr => '夜間心拍数';

  @override
  String get wlBreathing => '呼吸';

  @override
  String get wlSpo2 => 'SpO₂';

  @override
  String get wlTemperature => '体温';

  @override
  String get wlTimeAsleep => '睡眠時間';

  @override
  String get wlBodyWeight => '体重';

  @override
  String get wlVo2max => 'VO₂ max';

  @override
  String get wlSteps => '歩数';

  @override
  String get wlActiveEnergy => 'アクティブエネルギー';

  @override
  String get wlTyped => '手入力';

  @override
  String get wlStrainLoadTitle => 'ストレインと負荷';

  @override
  String wlScaleLine(int points, int reads) {
    return '普段のトレーニング日は$pointsポイントなので、同じような日は$readsと表示されます。';
  }

  @override
  String get wlScaleDefault =>
      '6週間に6日のトレーニングがそろうまでは、75を基準にします。75ポイントの日は63と表示されます。';

  @override
  String get wlStrainInfo =>
      'ストレインは、その日のトレーニングを負荷ポイントで表したものです。メインセットは3、楽なセットは1.5、有酸素は1分ごとに心拍ゾーンに応じて加算します。普段のトレーニング日に合わせて換算するため、多くの人では普段どおりの日が約60になります。';

  @override
  String get wlLoadInfo =>
      'トレーニング負荷は、直近7日間の負荷ポイントを普段の1週間（直近6週間 ÷ 6）と比べたものです。その週を表すだけで、何かを予測するものではありません。';

  @override
  String get wlSessions => '今日';

  @override
  String wlHardSets(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ハードセット$count × 3',
    );
    return '$_temp0';
  }

  @override
  String wlEasySets(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '楽なセット$count × 1.5',
    );
    return '$_temp0';
  }

  @override
  String wlZoneMinutes(int minutes, int zone, String weight) {
    return 'ゾーン$zoneで$minutes分 × $weight';
  }

  @override
  String wlCardioMinutes(int minutes, String weight) {
    return '$minutes分 × $weight';
  }

  @override
  String get wlLoadPoints => '負荷ポイント';

  @override
  String wlTotalPoints(int points) {
    return '= $points';
  }

  @override
  String get wlNoTraining => 'この日のトレーニングはありません。';

  @override
  String wlLoadAgainst(int points, int usual) {
    String _temp0 = intl.Intl.pluralLogic(
      points,
      locale: localeName,
      other: '直近7日間は$pointsポイント、普段の1週間は$usualポイントです。',
    );
    return '$_temp0';
  }

  @override
  String get wlSixWeeks => '6週間';

  @override
  String get wlBlocks => '7日ごと';

  @override
  String get wlUsualWeek => '普段の1週間';

  @override
  String get wlLifting => '筋トレ';

  @override
  String get wlCardio => '有酸素';

  @override
  String get wlSetsPerMuscle => '筋肉ごとのセット数';

  @override
  String get wlInProgress => '「成長」で見る';

  @override
  String get wlWorkout => 'ワークアウト';

  @override
  String get wlSorenessOverline => '筋肉痛';

  @override
  String wlRecovering(String muscles) {
    return '回復中：$muscles';
  }

  @override
  String wlFromWorkouts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '直近$count回のワークアウトから',
    );
    return '$_temp0';
  }

  @override
  String get wlExportNote => 'ファイルには健康データ（睡眠、心臓、チェックイン、コンディション）が含まれます。';

  @override
  String get wlInfo => 'これは何？';

  @override
  String get ciOverline => 'チェックイン';

  @override
  String get ciPastOverline => 'この日のチェックインなし';

  @override
  String get ciThreeQuestions => '3つの質問';

  @override
  String get ciQuestion => '今朝の調子はどうですか？';

  @override
  String ciPastQuestion(String weekday) {
    return '$weekdayの朝の調子はどうでしたか？';
  }

  @override
  String get ciBody => '筋肉痛、休養感、ストレスの度合い。';

  @override
  String get ciBodyNight => '筋肉痛、休養感、ストレスの度合いと、眠った時間。';

  @override
  String get ciCheckIn => 'チェックインする';

  @override
  String get ciNotToday => '今日はしない';

  @override
  String get ciAdd => 'チェックインを追加';

  @override
  String get ciLeaveEmpty => '空欄のまま';

  @override
  String get ciSheetTitle => '朝のチェックイン';

  @override
  String get ciTodayTitle => '今日のチェックイン';

  @override
  String ciAnsweredAt(String time) {
    return '$timeに回答';
  }

  @override
  String get ciChangeAnyTime => '今日中ならいつでも変更できます。';

  @override
  String get ciLastNight => '昨夜';

  @override
  String get ciClear => 'クリア';

  @override
  String get ciBedtime => '就寝時刻';

  @override
  String get ciWakeTime => '起床時刻';

  @override
  String get ciSetTime => '設定';

  @override
  String get ciNightHint => 'ウォッチの睡眠記録がありません。眠った時間を入力するか、そのままにしてください。';

  @override
  String ciInBed(String time) {
    return 'ベッドで$time';
  }

  @override
  String get ciSleepQuality => '睡眠の質';

  @override
  String get ciQualityLow => '1 悪い';

  @override
  String get ciQualityHigh => '5 とても良い';

  @override
  String get ciSoreness => '筋肉痛';

  @override
  String get ciSorenessLow => '1 なし';

  @override
  String get ciSorenessHigh => '5 かなり痛い';

  @override
  String get ciRested => '休養感';

  @override
  String get ciRestedQuestion => 'どのくらい休めましたか？';

  @override
  String get ciRestedLow => '1 へとへと';

  @override
  String get ciRestedHigh => '5 すっきり';

  @override
  String get ciStress => 'ストレス';

  @override
  String get ciStressLow => '1 穏やか';

  @override
  String get ciStressHigh => '5 とても強い';

  @override
  String get ciHeart => '安静時心拍数またはHRV';

  @override
  String get ciOptional => '任意';

  @override
  String get ciRestingHr => '安静時心拍数';

  @override
  String get ciBpm => 'bpm';

  @override
  String get ciHrv => 'HRV';

  @override
  String get ciMs => 'ミリ秒';

  @override
  String ciRange(int low, int high) {
    return '$low〜$high';
  }

  @override
  String get ciSave => '保存';

  @override
  String get ciConfirmTitle => 'これで合っていますか？';

  @override
  String ciConfirmShort(String from, String to, String length) {
    return '$fromから$toまでで睡眠$lengthです。1時間未満はまれなので、起床時刻を確認してください。';
  }

  @override
  String ciConfirmLong(String from, String to, String length) {
    return '$fromから$toまでで睡眠$lengthです。14時間を超えるのはまれなので、就寝時刻を確認してください。';
  }

  @override
  String get ciChange => '変更';

  @override
  String get ciConfirmSave => 'はい、保存します';

  @override
  String get ciAnswersTitle => '今朝のチェックイン';

  @override
  String get ciPastAnswersTitle => 'その朝のチェックイン';

  @override
  String ciOfFive(int value) {
    return '$value/5';
  }

  @override
  String get ciOfFiveSuffix => '/5';

  @override
  String ciNightLine(String from, String to, String length) {
    return '記録した夜 $from – $to、ベッドで$length';
  }

  @override
  String ciQualityLine(String answer) {
    return '質 $answer';
  }

  @override
  String ciTypedHr(int bpm) {
    return '安静時心拍数 $bpm bpm';
  }

  @override
  String ciTypedHrv(int ms) {
    return 'HRV $msミリ秒';
  }

  @override
  String ciYouSaid(String answer) {
    return '今朝の回答：$answer';
  }

  @override
  String get wlDailyCheckIn => '毎日のチェックイン';

  @override
  String get wlDailyCheckInHint => '筋肉痛、休養感、ストレス：毎朝3タップ';

  @override
  String get wlCheckInShown => 'チェックイン';

  @override
  String get wlCheckInShownHint => '今朝の回答';

  @override
  String wlSetUpBody(String store) {
    return 'できること、$storeの接続、朝のチェックインを順番に設定してオンにします。';
  }

  @override
  String get wlSetUp => 'ウェルネスを設定';

  @override
  String get wlSetUpNote => '以前に集めたデータは、削除するまで残ります。';

  @override
  String wlDaysCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count日',
    );
    return '$_temp0';
  }

  @override
  String wlCheckInsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'チェックイン$count回',
    );
    return '$_temp0';
  }

  @override
  String wlStoredBoth(String days, String checkIns) {
    return '$daysと$checkInsを保存中';
  }

  @override
  String wlStoredOne(String what) {
    return '$whatを保存中';
  }

  @override
  String get wgWhatTitle => '回復に合わせてトレーニング';

  @override
  String get wgWhatBody => 'Sore Todayが夜の睡眠とトレーニングを読み取り、毎朝どのくらい追い込むかをお伝えします。';

  @override
  String get wgWhatToday => '「今日」にコンディションと筋肉痛';

  @override
  String get wgWhatTodayHint => '毎朝、トレーニングの前に';

  @override
  String get wgWhatLighter => '調子の低い日は、重量の維持、軽めのセッション、楽な有酸素を提案します';

  @override
  String get wgWhatLighterHint => '決めるのはあなた。その日だけ有効です';

  @override
  String get wgWhatTab => '「ウェルネス」タブ';

  @override
  String get wgWhatTabHint => '睡眠、ストレイン、エネルギー、推移';

  @override
  String get wgTurnOn => 'ウェルネスをオンにする';

  @override
  String get wgNotNow => '今はしない';

  @override
  String get wgConnectBody =>
      'ウォッチやリングがすでに睡眠を記録しています。Sore Todayがそれを読み取り、夜と朝を評価します。';

  @override
  String get wgReadSleep => '睡眠';

  @override
  String get wgReadSleepHint => '睡眠ステージ、睡眠時間、就寝時刻';

  @override
  String get wgReadHeart => '心拍変動と夜間心拍数';

  @override
  String get wgReadHeartHint => 'あなた自身の普段の値と比較';

  @override
  String get wgReadBody => '呼吸、SpO₂、体温';

  @override
  String get wgReadBodyHint => '注意のためだけに使い、加点はしません';

  @override
  String get wgWrites => 'ワークアウトと体重を書き込む';

  @override
  String get wgWritesHint => '今の同期と同じです';

  @override
  String wgConnectNote(String store) {
    return '読み取りのみ。アカウントでの同期を許可しないかぎり、このスマートフォンに残ります。次に$storeが許可を求めます。';
  }

  @override
  String get wgCheckInTitle => '毎朝チェックイン';

  @override
  String get wgCheckInBody => '筋肉痛、休養感、ストレス：3つの質問に答えるだけ。ウォッチには分からないことです。';

  @override
  String get wgCheckInNote => 'ウォッチがなくても、チェックインで眠った時間を聞きます。';

  @override
  String get wgTurnOnCheckIn => 'オンにする';

  @override
  String get wgDoneTitle => 'ウェルネスがオンになりました';

  @override
  String get wgDoneBody =>
      'ストレインとトレーニング負荷は、記録をもとに今すぐ始まります。睡眠とチェックインは今日から保存します。';

  @override
  String get wgConnected => '接続済み';

  @override
  String get wgNotConnected => '未接続';

  @override
  String get wgMorningCheckIn => '朝のチェックイン';

  @override
  String get wgSorenessOnToday => '「今日」に筋肉痛';

  @override
  String get wgTabAdded => 'タブバーに追加しました';

  @override
  String get wgWhere => '「プロフィール」→「ウェルネス」でいつでも変更できます。';

  @override
  String get wgNewOverline => '新機能';

  @override
  String get wgNewTitle => '新機能：ウェルネス';

  @override
  String get wgNewBody =>
      '毎朝ここに筋肉痛の部位と毎日のチェックインを表示。「ウェルネス」タブではストレインとトレーニング負荷も確認できます。';

  @override
  String get wgSetItUp => '設定する';

  @override
  String get wgNewNote => '1分ほどで終わります。あとからでも「プロフィール」→「ウェルネス」で設定できます。';

  @override
  String get slGreat => 'とても良い';

  @override
  String get slGood => '良い';

  @override
  String get slFair => '普通';

  @override
  String get slPoor => '悪い';

  @override
  String get slTimeAsleep => '睡眠時間';

  @override
  String get slEfficiency => '睡眠効率';

  @override
  String get slContinuity => '連続性';

  @override
  String get slDeepSleep => '深い睡眠';

  @override
  String get slRemSleep => 'レム睡眠';

  @override
  String get slDip => '心拍数の低下';

  @override
  String get slBedtimeConsistency => '就寝時刻の規則性';

  @override
  String slWeight(String weight) {
    return '× $weight%';
  }

  @override
  String get slDeep => '深い睡眠';

  @override
  String get slRem => 'レム睡眠';

  @override
  String get slLight => '浅い睡眠';

  @override
  String get slAwake => '覚醒';

  @override
  String get slLoggedByYou => '自分で記録';

  @override
  String slAsleepNeeded(String needed) {
    return '睡眠 · 必要$needed';
  }

  @override
  String slInBedNeeded(String needed) {
    return 'ベッド · 必要$needed';
  }

  @override
  String slTonight(String time) {
    return '今夜：$time';
  }

  @override
  String slDebt(String time) {
    return '負債 $time';
  }

  @override
  String slOfNeeded(String asleep, String needed) {
    return '$asleep（必要$needed）';
  }

  @override
  String slInBedOfNeeded(String inBed, String needed) {
    return 'ベッドで$inBed（必要$needed）';
  }

  @override
  String slEfficiencyValue(int percent) {
    return 'ベッドにいた時間の$percent %';
  }

  @override
  String slAwakenings(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '中途覚醒$count回',
      zero: '中途覚醒なし',
    );
    return '$_temp0';
  }

  @override
  String slOf(String value, String target) {
    return '$value/$target';
  }

  @override
  String slDipValue(int percent, int day, int night) {
    return '$percent %：日中$day bpm、夜間$night bpm';
  }

  @override
  String slAsleepAt(String time) {
    return '$timeに入眠';
  }

  @override
  String slInBedAt(String time) {
    return '$timeにベッドへ';
  }

  @override
  String slNoUsualBedtime(String at) {
    return '$at。普段の就寝時刻を出すには1週間に3泊必要です';
  }

  @override
  String slAtUsual(String at, String usual) {
    return '$at、普段どおり（$usual）';
  }

  @override
  String slAfterUsual(String at, int minutes, String usual) {
    return '$at、普段の$usualより$minutes分遅い';
  }

  @override
  String slBeforeUsual(String at, int minutes, String usual) {
    return '$at、普段の$usualより$minutes分早い';
  }

  @override
  String get slMissingStages => 'この夜は睡眠ステージの記録がないため、深い睡眠とレム睡眠は含みません。';

  @override
  String get slMissingDip => '前日の心拍数がないため、心拍数の低下は含みません。';

  @override
  String get slMissingBedtime => '就寝時刻の規則性は、直近7泊のうち3泊そろうと計算を始めます。';

  @override
  String get slMissingRest => 'ほかの項目の比重が高くなります。';

  @override
  String get slQuality => '質';

  @override
  String slYouSaid(int quality) {
    return '回答：$quality/5';
  }

  @override
  String get slBedtime => '就寝時刻';

  @override
  String get slToday => '今日';

  @override
  String slBankShort(String time) {
    return '直近7泊で$time不足';
  }

  @override
  String slBankAhead(String time) {
    return '直近7泊で$timeの貯金';
  }

  @override
  String get slBankEven => '直近7泊は過不足なし';

  @override
  String get slBankCaption => '目標との差（分）。右が最新です。最近の夜ほど比重が大きく、負債は数日かけて返します。';

  @override
  String slPlus(String time) {
    return '+ $time';
  }

  @override
  String get slYourGoal => 'あなたの目標';

  @override
  String get slForTraining => 'その日のトレーニング分';

  @override
  String slPoints(int points) {
    String _temp0 = intl.Intl.pluralLogic(
      points,
      locale: localeName,
      other: '$pointsポイント',
    );
    return '$_temp0';
  }

  @override
  String get slPayingBack => '睡眠負債の返済';

  @override
  String slQuarterOf(String time) {
    return '$timeの4分の1';
  }

  @override
  String get slChangeGoal => '睡眠の目標を変更';

  @override
  String get slLast14 => '直近14泊';

  @override
  String slGoal(String goal) {
    return '目標 $goal';
  }

  @override
  String get slBank => '睡眠貯金';

  @override
  String get slNeededTonight => '今夜必要な睡眠';

  @override
  String get slNeededAfter => '翌晩に必要な睡眠';

  @override
  String get slStages => '睡眠ステージ';

  @override
  String get slContributors => 'スコアの内訳';

  @override
  String get slLastNight => '昨夜';

  @override
  String get slInfo =>
      '睡眠スコアは、主な睡眠を必要だった睡眠と比べて100点満点で評価します。睡眠時間、効率、中途覚醒、深い睡眠とレム睡眠、心拍数の低下幅、普段の就寝時刻との近さを使います。チェックインで記録した夜は、長さ、質の回答、就寝時刻から評価します。';

  @override
  String get slAsleep => '睡眠';

  @override
  String get slInBed => 'ベッド';

  @override
  String slQualityOf(int quality) {
    return '$quality/5';
  }

  @override
  String get slQualityLabel => '質';

  @override
  String get slChangeNight => '就寝・起床時刻を変更';

  @override
  String get slLoggedNote =>
      'ウォッチやリングがないと、睡眠ステージ、効率、心拍数の低下は出ません。ウォッチが記録した夜は、手入力の記録に常に置き換わります。';

  @override
  String get slLoggedCaption => '手入力の夜も、必要な睡眠と睡眠貯金には測定した夜と同じように数えます。';

  @override
  String get slNeedsWatchOrCheckIn => 'ウォッチまたはチェックインが必要';

  @override
  String get rdOverline => 'コンディション';

  @override
  String get rdHigh => '高';

  @override
  String get rdModerate => '中程度';

  @override
  String get rdLow => '低';

  @override
  String get rdFromWatch => 'ウォッチから';

  @override
  String get rdFromCheckIn => 'チェックインから';

  @override
  String get rdFromBoth => 'ウォッチとチェックインから';

  @override
  String get rdLearningNormal => '普段の値を学習中';

  @override
  String rdChipHrv(int value) {
    return 'HRV $value';
  }

  @override
  String rdChipNightHr(int value) {
    return '夜間心拍 $value';
  }

  @override
  String rdChipSleep(int score) {
    return '睡眠 $score';
  }

  @override
  String get rdAddFeel => '今の調子を追加';

  @override
  String get rdAddFeelBody => '3タップでコンディションに反映されます。';

  @override
  String get rdLineBodySignals => '複数の指標が普段の範囲から外れています。軽めの日にするとよいかもしれません。';

  @override
  String rdLineLowHard(String name) {
    return 'コンディションが低めですが、「$name」はきついセッションです。';
  }

  @override
  String get rdLineLow => '今日はコンディションが低めです。軽めの日が合っているかもしれません。';

  @override
  String get rdLineOverreaching => 'トレーニング量がとても多い週です。普段を大きく上回っています。';

  @override
  String rdLineSleepDebt(String time) {
    return '今週は睡眠が$time不足しています。';
  }

  @override
  String get rdLineBouncedBack => '低めの2日間を経て、高い状態に戻りました。';

  @override
  String get rdLineModerateHold => 'コンディションが少し低めです。今日は重量を維持するのがよさそうです。';

  @override
  String rdLineModerate(String name) {
    return 'コンディションは中程度です。「$name」を予定どおりに。';
  }

  @override
  String get rdLineModerateCardio => 'コンディションは中程度です。有酸素を予定どおりに。';

  @override
  String get rdLineModerateFree => 'コンディションは中程度です。いつもどおりの日です。';

  @override
  String rdLineHigh(String name) {
    return 'コンディションは高めです。「$name」に向いた日です。';
  }

  @override
  String get rdLineHighFree => 'コンディションは高めです。よい一日を。';

  @override
  String get rdLighterTitle => '今日は軽めにしますか？';

  @override
  String get rdRestTitle => '今日は楽にしますか？';

  @override
  String get rdLighterBody =>
      '3セット以上の種目は1セット減らし、プランにRIRがあれば余力を1回増やします。重量は上げず、有酸素も楽にします。今日だけです。';

  @override
  String get rdRestBody => '今日は休むか、セッションを軽くして行いましょう。プランはそのままです。';

  @override
  String get rdGoLighter => '軽めにする';

  @override
  String get rdMoveIt => '移動する';

  @override
  String get rdAsPlanned => '予定どおり行う';

  @override
  String get rdRestToday => '今日は休む';

  @override
  String rdChoseLighter(String name) {
    return '今日の「$name」は軽めです。';
  }

  @override
  String get rdChoseMoved => '明日に移動しました。';

  @override
  String get rdChoseRestOnly => '今日は休養です。';

  @override
  String rdChoseRest(String name) {
    return '今日は休養です。「$name」はプランに残ります。';
  }

  @override
  String rdLighterNotice(String name) {
    return '今日の「$name」を軽めにしました';
  }

  @override
  String rdMovedNotice(String name) {
    return '「$name」を明日に移動しました';
  }

  @override
  String get rdRestNotice => '休養日として記録しました';

  @override
  String get rdCantMove => 'この日は明日に移動できません';

  @override
  String get rdHoldTitle => '今日は重量を維持しますか？';

  @override
  String get rdHoldBody => 'すべての種目を前回と同じ重量で行います。セット数、レップ数、有酸素は予定どおりです。今日だけです。';

  @override
  String get rdKeepWeights => '重量を維持';

  @override
  String get rdCardioTitle => '今日の有酸素を楽にしますか？';

  @override
  String rdCardioBody(String name) {
    return '「$name」を楽なペース（ゾーン2）で、約4分の1短くします。今日だけです。';
  }

  @override
  String get rdMakeEasier => '楽にする';

  @override
  String get rdAsPlannedShort => '予定どおり';

  @override
  String get rdNoteLearning => '普段の値をまだ学習中です。';

  @override
  String get rdNoteCheckIn => 'チェックインからの評価です。';

  @override
  String rdHeldNotice(String name) {
    return '「$name」：今日は重量を維持';
  }

  @override
  String get rdCardioNotice => '今日の有酸素を楽にしました';

  @override
  String rdChoseHold(String name) {
    return '「$name」：前回と同じ重量（今日だけ）。';
  }

  @override
  String rdChoseCardio(String name) {
    return '今日の「$name」は楽めです。';
  }

  @override
  String get rdHeldChip => '重量を維持';

  @override
  String get rdEasierChip => '今日は楽め';

  @override
  String get wlGroupTraining => 'トレーニング';

  @override
  String get rdApplies => '変更の適用';

  @override
  String get rdAppliesAsk => '毎日確認する';

  @override
  String get rdAppliesAuto => '自動';

  @override
  String get rdAppliesAutoHint => '普段の値を学習したあと';

  @override
  String get rdAppliesSheetBody => 'コンディションに応じて、重量の維持や軽めのセッションを提案するとき。';

  @override
  String get rdAppliesAskBody => '「今日」で1回確認し、あなたが決めます。その日だけ有効です。';

  @override
  String get rdAppliesAutoBody =>
      'その日の最初のワークアウトを始めるときに適用し、取り消しもできます。普段の値を学習したあと（21泊）から有効で、それまでは「今日」で確認します。';

  @override
  String rdWorkoutHold(int score) {
    return 'コンディション$score · 今日は前回と同じ重量です。';
  }

  @override
  String rdWorkoutLighter(int score) {
    return 'コンディション$score · 今日は軽め：1セット減らし、重量は上げません。';
  }

  @override
  String get rdWorkoutHoldPlain => '今日は前回と同じ重量です。';

  @override
  String get rdWorkoutLighterPlain => '今日は軽め：1セット減らし、重量は上げません。';

  @override
  String rdWorkoutEasier(int score) {
    return 'コンディション$score · 今日は楽な有酸素：ゾーン2、約4分の1短く。';
  }

  @override
  String get rdWorkoutEasierPlain => '今日は楽な有酸素：ゾーン2、約4分の1短く。';

  @override
  String rdEasedIntervals(int rounds, String work, String main, int zone) {
    return '今日は楽な有酸素：$rounds × $workのインターバルを、ゾーン$zoneの一定ペース$mainに置き換えました。';
  }

  @override
  String rdEasedShorter(int zone, String after, String before) {
    return '今日は楽な有酸素：ゾーン$zone、$beforeから$afterに短縮。';
  }

  @override
  String rdEasedWhy(int score, String change) {
    return 'コンディション$score · $change';
  }

  @override
  String rdEasedTitle(int zone) {
    return '一定ペース · ゾーン$zone';
  }

  @override
  String get rdKeepOriginal => '元のまま行う';

  @override
  String rdAutoHeldNotice(String name, int score) {
    return '「$name」：コンディション$score、重量を維持';
  }

  @override
  String rdAutoLighterNotice(String name, int score) {
    return '「$name」：コンディション$score、軽めに調整';
  }

  @override
  String rdAutoEasierNotice(String name, int score) {
    return '「$name」：コンディション$score、楽めに調整';
  }

  @override
  String get rdLighterChip => '今日は軽め';

  @override
  String rdSubtitle(String date, String from, String to) {
    return '$date · 昨夜 $from – $to';
  }

  @override
  String get rdWentIntoIt => 'スコアの内訳';

  @override
  String get rdPartHrv => '心拍変動';

  @override
  String get rdPartNightHr => '夜間心拍数';

  @override
  String get rdPartSleep => '睡眠';

  @override
  String get rdPartBody => 'からだ';

  @override
  String rdWeight(int percent) {
    return '× $percent%';
  }

  @override
  String get rdPts => '点';

  @override
  String rdAdds(String points) {
    return '+$points';
  }

  @override
  String rdHrvValue(int ms, String kind, int low, int high) {
    return '$msミリ秒 $kind · 普段 $low〜$highミリ秒';
  }

  @override
  String rdHrValue(int bpm, int low, int high) {
    return '$bpm bpm · 普段 $low〜$high bpm';
  }

  @override
  String get rdTyped => '手入力';

  @override
  String rdSleepValue(int score, String band) {
    return '睡眠スコア$score · $band';
  }

  @override
  String rdBodyValue(int rested, int soreness, int stress) {
    return 'チェックイン：休養感$rested、筋肉痛$soreness、ストレス$stress';
  }

  @override
  String get rdChange => '変更';

  @override
  String get rdLeftOut => '対象外';

  @override
  String get rdNoHrvShared => 'お使いのデバイスはHRVを共有しません';

  @override
  String get rdNoHeart => '昨夜の心臓データなし';

  @override
  String get rdCheckInOff => '毎日のチェックインがオフ';

  @override
  String get rdNoCheckIn => 'この日のチェックインなし';

  @override
  String get rdNoSleepScore => '昨夜の睡眠スコアなし';

  @override
  String rdTotalPlain(String exact) {
    return '$exact、注意なし';
  }

  @override
  String rdTotalMinus(String exact, String off) {
    return '$exact – $off';
  }

  @override
  String rdPenaltyLine(String points, int strain) {
    return '心臓データがないため、昨日のストレイン$strainの分として$pointsを差し引きました。';
  }

  @override
  String get rdWarnings => '注意';

  @override
  String rdWarningsOff(String points) {
    return '–$points点';
  }

  @override
  String get rdNoneLastNight => '昨夜はなし';

  @override
  String get rdNoneBody => '呼吸、体温、SpO₂は普段の範囲内でした。注意は点数を下げるときだけ使います。';

  @override
  String rdBreathing(String value) {
    return '呼吸 $value回/分';
  }

  @override
  String rdTemperatureAbove(String value) {
    return '体温が平均より$value °C高い';
  }

  @override
  String rdSpo2(String value) {
    return 'SpO₂ $value %';
  }

  @override
  String rdNormalRange(String low, String high) {
    return '普段 $low〜$high';
  }

  @override
  String get rdNoHrvNote => '心拍数と睡眠から算出。お使いのデバイスはHRVを共有しません。';

  @override
  String get rdLast30 => '直近30日間';

  @override
  String rdAverage(int score) {
    return '平均 $score';
  }

  @override
  String get rdLegendHigh => '高い 67+';

  @override
  String get rdLegendModerate => '中程度 34〜66';

  @override
  String get rdLegendLow => '低い 34未満';

  @override
  String get rdNoScore => 'この日のコンディションはありません。数週間分の夜の心臓データか、朝のチェックインが必要です。';

  @override
  String get rdInfo =>
      'コンディションは、今朝のからだがどのくらい回復しているかを、あなたの普段の値と比べて1〜100で表します。心拍変動、夜間心拍数、昨夜の睡眠スコア、チェックインにそれぞれ比重を付けて計算し、呼吸、体温、SpO₂が普段から外れると点数が下がります。医学的なアドバイスではありません。';

  @override
  String rdTodaysRange(int low, int high) {
    return '今日の目安 $low〜$high';
  }

  @override
  String rdTodaysRangeUpTo(int high) {
    return '今日の目安 $highまで';
  }

  @override
  String rdPlanInRange(int strain) {
    return '予定：約$strain · 目安の範囲内';
  }

  @override
  String rdPlanAbove(int strain) {
    return '予定：約$strain · 今日の目安を超過';
  }

  @override
  String rdPlanUnder(int strain) {
    return '予定：約$strain · 目安未満';
  }

  @override
  String rdPlanPlain(int strain) {
    return '今日の予定：約$strain';
  }

  @override
  String get rdLinePushingNotRecovering => '負荷の大きい週で、回復が追いついていません。';

  @override
  String get rdLineOverreachingNotRecovering => '普段の1週間を大きく上回り、回復が追いついていません。';

  @override
  String get rdOnToday => 'コンディション';

  @override
  String get rdOnTodayHint => '回答するまではチェックインのカードを表示';

  @override
  String get rdAdjusts => 'コンディションでトレーニングを調整';

  @override
  String get rdAdjustsHint => '調子の低い日に、重量の維持や軽めのセッションを提案します';

  @override
  String get enEnergy => 'エネルギー';

  @override
  String get enNeeds => 'コンディションと起床時刻が必要';

  @override
  String get enCheckInAndStress => 'チェックインとストレス';

  @override
  String get enCheckInAndStressHint => '今朝の回答とストレスの推移';

  @override
  String get enEstimate => '推定';

  @override
  String get enNow => '現在';

  @override
  String get enByTonight => '今夜まで';

  @override
  String enCaption(int readiness, String bedtime) {
    return 'コンディション$readinessから始まります。「今夜まで」は、実施済みと予定のトレーニングを含めた、普段の就寝時刻（$bedtime）の値です。';
  }

  @override
  String enCaptionDone(int readiness, String bedtime) {
    return 'コンディション$readinessから始まります。「今夜まで」は、今日ここまでの活動を含めた、普段の就寝時刻（$bedtime）の値です。';
  }

  @override
  String enCaptionNoBedtime(int readiness) {
    return 'コンディション$readinessから始まります。「今夜まで」は、3泊分のデータで普段の就寝時刻が決まると表示されます。';
  }

  @override
  String get enInfoIntro =>
      '今どのくらい余力が残っているかの推定です。1日の始まりはコンディションの値で、次の4つで減っていきます：';

  @override
  String get enInfoReadiness => '今朝のコンディション';

  @override
  String get enInfoReadinessSub => '開始値';

  @override
  String get enInfoTraining => 'ここまでのトレーニング';

  @override
  String enInfoTrainingSub(int strain) {
    return 'ストレイン$strain × 0.45';
  }

  @override
  String get enInfoStress => 'ストレス';

  @override
  String enInfoStressSub(int answer) {
    return '回答$answer：3以上のときだけ減点';
  }

  @override
  String get enInfoStressNone => '今日はチェックインなし：減点なし';

  @override
  String get enInfoAwake => '起きている時間';

  @override
  String enInfoAwakeSub(String hours) {
    return '$hours時間：最初の8時間以降は1時間ごとに2.5';
  }

  @override
  String enInfoNow(String time) {
    return '現在、$time';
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
    return '「今夜まで」は、普段の就寝時刻（$bedtime）で同じ計算をしたものです。実施済みと予定のストレイン$strainを含めて、$valueになります。';
  }

  @override
  String enInfoTonightDone(String bedtime, int strain, int value) {
    return '「今夜まで」は、普段の就寝時刻（$bedtime）で同じ計算をしたものです。今日ここまでの活動のストレイン$strainを含めて、$valueになります。';
  }

  @override
  String get enInfoTonightNone =>
      '「今夜まで」は、普段の就寝時刻で同じ計算をしたものです。就寝時刻のある夜が3泊以上必要です。';

  @override
  String get enInfoFoot => 'これは推定で、測定値ではありません。';

  @override
  String get enGotIt => '了解';

  @override
  String get enInfoLabel => 'エネルギーについて';

  @override
  String get stTitle => 'ストレス、14日間';

  @override
  String stAverage(String value) {
    return '平均 $value · 1 穏やか、5 とても強い';
  }

  @override
  String get stToday => '今日';

  @override
  String stChartLabel(int count, String average) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '14日間のストレス：回答$count回、平均$average',
    );
    return '$_temp0';
  }

  @override
  String get enNeedsCheckIn => 'チェックインが必要';

  @override
  String get bmRestingHr => '安静時心拍数';

  @override
  String get bmHrvTitle => '心拍変動';

  @override
  String get bmBreathingTitle => '呼吸数';

  @override
  String get bmTyped => '手入力';

  @override
  String get bmLogged => '記録済み';

  @override
  String get bmFromCheckIn => '朝のチェックインで入力';

  @override
  String bmSubHrv(String kind) {
    return '$kind、睡眠中';
  }

  @override
  String get bmSubResting => 'ヘルスケアアプリの安静時心拍数';

  @override
  String get bmSubNight => '睡眠中';

  @override
  String get bmSubTemperatureDeviation => '睡眠中、デバイスの基準値との差';

  @override
  String get bmSubAsleep => '各夜の主な睡眠';

  @override
  String get bmSubHealthStore => 'ヘルスケアアプリから';

  @override
  String get bmAboutTitle => 'この数値について';

  @override
  String get bmAboutHrv =>
      'HRVは、睡眠、トレーニング、移動、ストレスによって夜ごとに変わります。1晩の値より推移が参考になります。AppleヘルスケアはSDNN、AndroidはRMSSDを記録するため、自分の値とだけ比べてください。';

  @override
  String get bmAboutNightHr =>
      '睡眠中の平均心拍数です。その夜の記録がない場合は安静時心拍数を使います。きつい日、遅い夕食、短い睡眠のあとは、普段より数拍高くなることがよくあります。';

  @override
  String get bmAboutBreathing =>
      '睡眠中の1分あたりの呼吸数で、多くの人は安定しています。数値そのものより、普段を大きく上回る夜に注目してください。';

  @override
  String get bmAboutSpo2 =>
      'ウォッチが測った、睡眠中の血液中の酸素量です。夜ごとの変化は小さいため、普段の自分の値と比べてください。';

  @override
  String get bmAboutTemperature =>
      'ウォッチが測った睡眠中の体温です。数値そのものより、普段の値からの小さな変化が参考になります。';

  @override
  String get bmAboutAsleep =>
      '各夜の主な睡眠の長さで、ウォッチの記録か手入力した値です。その夜に必要だった睡眠の90 %を下回った場合だけ印が付きます。';

  @override
  String get bmAboutVo2max =>
      'ウォッチがウォーキング、ラン、心拍数から推定した有酸素能力です。数週間の有酸素トレーニングでゆっくり変わります。';

  @override
  String get bmAboutSteps => 'ヘルスケアアプリが数えた1日の歩数です。日による差が大きいため、1日より平均が参考になります。';

  @override
  String get bmAboutActiveEnergy =>
      'ヘルスケアアプリが集計した、安静時を除く活動で消費したエネルギーです。日による差が大きいため、1日より平均が参考になります。';

  @override
  String bmSevenDay(String value) {
    return '7日 $value';
  }

  @override
  String bmNeeded(String value) {
    return '必要 $value';
  }

  @override
  String bmNormal(String range) {
    return '普段 $range';
  }

  @override
  String bmNoNormalYet(int nights) {
    String _temp0 = intl.Intl.pluralLogic(
      nights,
      locale: localeName,
      other: '普段の値はまだありません · $nights/7日',
    );
    return '$_temp0';
  }

  @override
  String bmSpanDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count日',
    );
    return '$_temp0';
  }

  @override
  String bmSpanMonths(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countか月',
    );
    return '$_temp0';
  }

  @override
  String get bmNoValues => 'この期間の値はありません。';

  @override
  String get bmLatest => '最新';

  @override
  String get bmAverage => '平均';

  @override
  String get bmLowest => '最低';

  @override
  String get bmHighest => '最高';

  @override
  String get bmDays => '日';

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
      other: '値のある日$count日、平均$average、最低$lowest、最高$highest',
    );
    return '$_temp0';
  }

  @override
  String get bmLegendWeek => '棒1本が1週間：その週の平均値。最新の日からさかのぼって数えます';

  @override
  String get bmLegendNormal => '各日の普段の範囲：それまでの60日間の平均 ± 1標準偏差';

  @override
  String get bmLegendNeeded => 'その夜に必要な睡眠の90 %以上';

  @override
  String get bmLegendWorse => '普段の範囲から悪い方向に外れています';

  @override
  String bmSevenDayAverage(String value) {
    return '7日間平均 $value';
  }

  @override
  String get bmInRange => '普段の範囲内';

  @override
  String get bmBelowNormal => '普段より低い';

  @override
  String get bmAboveNormal => '普段より高い';

  @override
  String get bmEnoughSleep => '睡眠は十分';

  @override
  String get bmShortOfSleep => '必要な睡眠に不足';

  @override
  String get baTitle => '生物学的年齢';

  @override
  String get baEstimate => '推定';

  @override
  String get baSubtitle => '睡眠、心臓、トレーニング習慣からの推定';

  @override
  String get baYears => '歳';

  @override
  String get baYr => '歳';

  @override
  String baYourAge(int age) {
    return '実年齢 $age歳';
  }

  @override
  String baUnderAge(String gap, int age) {
    return '実年齢$age歳より$gap歳若い';
  }

  @override
  String baOverAge(String gap, int age) {
    return '実年齢$age歳より$gap歳上';
  }

  @override
  String baSameAsAge(int age) {
    return '実年齢$age歳と同じ';
  }

  @override
  String get baCardFoot => '直近30日間の睡眠、心臓、トレーニング習慣から。';

  @override
  String baTooLittle(int nights, int needed) {
    String _temp0 = intl.Intl.pluralLogic(
      nights,
      locale: localeName,
      other: '推定するデータがまだ足りません：睡眠データ$nights/$needed日分。',
      zero: '推定するデータがまだ足りません：睡眠データが$needed日分必要です。',
    );
    return '$_temp0';
  }

  @override
  String get baNeedsBirthYear => '生まれ年が必要です。心拍ゾーンの設定画面で入力してください。';

  @override
  String get baNeedsBirthYearBody => '生まれ年が必要です。「プロフィール」の「からだ」で入力してください。';

  @override
  String get baNeedsBirthYearShort => '生まれ年が必要です';

  @override
  String get baAddBirthYear => '生まれ年を入力';

  @override
  String baHabitsRead(String gap) {
    return '習慣による差は$gapです。';
  }

  @override
  String baBuiltFrom(String nights, String heart, String checkIns) {
    return '直近30日間のデータ：$nights、$heart、$checkIns。トレーニングは直近14日間。';
  }

  @override
  String baNights(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count泊',
    );
    return '$_temp0';
  }

  @override
  String baHeartDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '心臓データ$count日分',
    );
    return '$_temp0';
  }

  @override
  String baCheckIns(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'チェックイン$count回',
    );
    return '$_temp0';
  }

  @override
  String get baWhatMoves => '影響する要素';

  @override
  String get baWillUse => '使うデータ';

  @override
  String get baLeftOut => '対象外';

  @override
  String get baActivity => 'アクティビティ';

  @override
  String get baStrength => '筋力';

  @override
  String get baStress => 'ストレス';

  @override
  String baSleepInput(String hours) {
    return '1晩$hours時間';
  }

  @override
  String baSleepInRange(String hours) {
    return '1晩$hours時間、7〜9時間の範囲内';
  }

  @override
  String baHeartInput(String bpm) {
    return '$bpm bpm、30日間平均';
  }

  @override
  String baHrvInput(String ms, String expected, int age) {
    return '$msミリ秒（$age歳の予測値は$expected）';
  }

  @override
  String baActivityInput(String minutes) {
    return '週$minutes分のトレーニング';
  }

  @override
  String baStrengthInput(String days) {
    return '筋トレ週$days日';
  }

  @override
  String get baStrengthOne => '筋トレ週1日';

  @override
  String get baStrengthNone => '直近14日間は筋トレなし';

  @override
  String baStressInput(String value) {
    return 'チェックインの平均 $value';
  }

  @override
  String get baNeedsSleep => 'ウォッチかチェックインで7泊分が必要';

  @override
  String get baNeedsHeart => 'ウォッチか、チェックインでの安静時心拍数の入力が必要';

  @override
  String get baNeedsHrv => 'ウォッチか、チェックインでのHRVの入力が必要';

  @override
  String get baNeedsStress => 'チェックインが必要';

  @override
  String get baNotEnough => '推定するデータがまだ足りません';

  @override
  String baNotEnoughBody(int needed, int have) {
    String _temp0 = intl.Intl.pluralLogic(
      have,
      locale: localeName,
      other: '睡眠データが$needed日分以上必要です。現在は$have日分です。',
      zero:
          '睡眠データが$needed日分以上必要です。まだありません。ヘルスケアアプリを接続するか、朝のチェックインで睡眠を記録してください。',
    );
    return '$_temp0';
  }

  @override
  String get baCheckInEachMorning => '毎朝チェックイン';

  @override
  String get baNotMedical => '医学的な数値ではありません。習慣の変化を示すもので、健康状態を表すものではありません。';

  @override
  String get baInfo =>
      '実年齢に、習慣ごとの年数を足し引きしたものです。睡眠、安静時心拍数、年齢に対するHRV、トレーニング時間、筋トレ日数、チェックインのストレスを使い、差は上下12歳までです。直近数週間の習慣からの推定で、測定値ではありません。';

  @override
  String get accountWhatSyncs => '同期される内容';

  @override
  String get accountWhatSyncsBody =>
      'サインイン中：ワークアウト（有酸素の心拍数を含む）、ルーティン、プログラム、プラン、種目、ジム、メモ、設定、生まれ年、体重、サイズ。';

  @override
  String accountWhatSyncsHealth(String covers) {
    return 'オンにした場合のみ：健康データ。$covers。';
  }

  @override
  String get accountHealthSync => '健康データを同期';

  @override
  String get accountHealthSyncCovers =>
      '睡眠、心拍数、HRV、呼吸、血中酸素、体温、歩数、アクティブエネルギー、VO2 max、スコア、チェックイン';

  @override
  String get accountHealthAskTitle => '健康データも同期しますか？';

  @override
  String accountHealthAskBody(String store) {
    return 'ほかのデバイスやウェブでも表示できるようになります。対象は$storeの睡眠、心拍数、HRV、呼吸、血中酸素、体温、歩数、アクティブエネルギー、VO2 maxと、スコア、朝のチェックインで、アカウントに保存されます。「プロフィール」でいつでも変更できます。';
  }

  @override
  String get accountHealthAskNo => 'このスマートフォンだけに残す';

  @override
  String get accountHealthOffTitle => '健康データの同期を停止しました';

  @override
  String get accountHealthOffBody =>
      'すでにアカウントにあるデータは残ります。削除するには、「プロフィール」→「ウェルネス」で「ウェルネスデータを削除」をタップしてください。このスマートフォンのデータも削除されます。';

  @override
  String get accountHealthOffOpen => 'ウェルネスへ';

  @override
  String get fcRow => 'アプリの主な用途';

  @override
  String get fcWorkouts => 'ワークアウト';

  @override
  String get fcWorkoutsAndWellness => 'ワークアウト + ウェルネス';

  @override
  String get fcWellness => 'ウェルネス';

  @override
  String get fcSheetBody => 'アプリに表示する内容だけが変わります。データはそのままです。';

  @override
  String get fcCurrent => '現在';

  @override
  String get fcWorkoutsHint => 'トレーニングを計画して記録：プログラム、ルーティン、成長。';

  @override
  String get fcWorkoutsPrograms => '週単位でRIR目標付きのプログラム';

  @override
  String get fcWorkoutsSmart => 'ジムに合わせたスマートワークアウト';

  @override
  String get fcWorkoutsProgress => '成長と自己ベスト';

  @override
  String get fcAlsoWellness => '睡眠と回復も記録する';

  @override
  String get fcAlsoWellnessHint =>
      'ウォッチや朝のチェックインから、コンディション、睡眠、エネルギーを表示。「ウェルネス」タブが追加されます。';

  @override
  String get fcKeepWellness => '「ウェルネス」タブを残す';

  @override
  String get fcKeepWellnessHint => 'コンディション、睡眠、推移は今のままです。';

  @override
  String get fcWellnessHint => 'ワークアウトを記録せず、毎日の睡眠、コンディション、エネルギーを確認。';

  @override
  String get fcWellnessSleep => '睡眠と就寝時刻';

  @override
  String get fcWellnessReadiness => 'HRVと心拍数によるコンディション';

  @override
  String get fcWellnessCheckIn => '3タップの朝のチェックイン';

  @override
  String get fcSwitch => '切り替える';

  @override
  String get fcConfirmTitle => 'ウェルネスに切り替えますか？';

  @override
  String get fcConfirmBody =>
      '「ワークアウト」と「成長」のタブが非表示になります。ワークアウト、ルーティン、プログラム、履歴は保存されたままで、同期も続きます。いつでも元に戻せ、すべてそのまま残っています。';

  @override
  String get fcConfirmNothingDeleted => '何も削除されません。';

  @override
  String get fcBusyTitle => 'ワークアウトが進行中です';

  @override
  String get fcBusyBody => '先に進行中のワークアウトを終了または破棄してください。非表示になるタブにあります。';

  @override
  String get fcBusyOpen => 'ワークアウトを開く';

  @override
  String get fcBusyClose => '閉じる';

  @override
  String get fcWellnessIsFocus => 'このアプリの主な用途はウェルネスです';

  @override
  String get fcWellnessIsFocusHint => '主な用途がウェルネスの間は常にオンです';

  @override
  String get fcChange => '変更';

  @override
  String get fcBodyGroup => 'からだ';

  @override
  String get fcBodyWeight => '体重とサイズ';

  @override
  String get fcBodyWeightNone => '体重測定はまだありません';

  @override
  String get obWelcomeName => 'Sore Today';

  @override
  String get obWelcomeLine => '自分の数字に合わせて、トレーニング、休養、回復を。';

  @override
  String get obGetStarted => 'はじめに';

  @override
  String get obFocusTitle => 'Sore Todayで何をしたいですか？';

  @override
  String get obFocusNote => '「プロフィール」でいつでも変更できます。';

  @override
  String get obConnectWellnessBody =>
      'Sore Todayは睡眠、心拍数、HRV、活動を読み取ります。書き込みは行いません。';

  @override
  String get obReadSleep => '睡眠';

  @override
  String get obReadSleepHint => '睡眠ステージ、就寝・起床時刻';

  @override
  String get obReadHeart => '心拍数とHRV';

  @override
  String get obReadHeartHint => '普段の自分と比べたコンディション';

  @override
  String get obReadActivity => '歩数とワークアウト';

  @override
  String get obReadActivityHint => '「今日」のアクティビティとストレイン';

  @override
  String get obReadBody => '呼吸、酸素、体温';

  @override
  String get obReadBodyHint => 'ウォッチが記録していれば、早めにお知らせします';

  @override
  String get obConnectNote => '直近90日間を一度だけ読み取るので、最初から履歴のある状態で始められます。';

  @override
  String get obCheckInWellnessBody =>
      '3つの質問に答えるだけです。ウォッチがない場合は就寝時刻も入力してください。Sore Todayはチェックインから夜の様子を把握します。';

  @override
  String get obSleepGoalTitle => '睡眠の目標';

  @override
  String get obSleepGoalBody => '必要な睡眠時間と、毎晩の就寝時刻の基準になります。';

  @override
  String get obSleepGoalSteps => '6〜10時間、15分刻み';

  @override
  String get obSleepGoalNote => 'きつい日は必要な睡眠が少し増えるため、目標より長くなる夜もあります。';

  @override
  String get obSleepGoalLess => '睡眠を減らす';

  @override
  String get obSleepGoalMore => '睡眠を増やす';

  @override
  String get obReadyTitle => '準備ができました';

  @override
  String get obReadyBody => 'これから表示される内容と時期です。';

  @override
  String get obReadyReading => '90日分の睡眠と心臓のデータを読み取り中';

  @override
  String get obReadyReadingHint => 'その間に先へ進めます';

  @override
  String get obReadyRead => '90日分の睡眠と心臓のデータを読み取りました';

  @override
  String get obReadyReadHint => '履歴が入りました';

  @override
  String get obReadyHealth => '睡眠と心臓のデータ';

  @override
  String get obReadyCheckIn => '明日の朝、最初のチェックイン';

  @override
  String get obReadyCheckInHint => '今すぐ昨夜の分を記録することもできます';

  @override
  String get obReadyNormal => '普段の値が分かるまで約1週間';

  @override
  String get obReadyNormalHint => '7泊目から、コンディションが普段の自分と比較します';

  @override
  String get obOpenToday => '「今日」を開く';

  @override
  String get wlSyncHintWellness => '睡眠、心臓、活動のデータを読み取ります。書き込む前に確認します';

  @override
  String get wtFirstTitle => '最初の朝は明日です';

  @override
  String get wtFirstBodyWatch => '今夜はウォッチを着けて寝てください。これから表示される内容と時期です。';

  @override
  String get wtCheckInNow => '今すぐチェックイン';

  @override
  String get wtNoNightTitle => '昨夜のデータはまだありません';

  @override
  String wtNoNightBodyWatch(String store) {
    return 'ウォッチが$storeと同期すると表示されます。';
  }

  @override
  String get wtNoNightBodyCheckIn => 'チェックインで昨夜を記録すると、今日のスコアが出ます。';

  @override
  String get wtSetupEyebrow => 'はじめに';

  @override
  String get wtSetupTitle => 'Sore Todayがあなたの1日を知る方法を選んでください';

  @override
  String get wtSetupBody => 'どちらか一方で十分です。両方なら最も詳しく分かります。';

  @override
  String wtSetupConnect(String store) {
    return '$storeを接続';
  }

  @override
  String get wtSetupConnectHint => 'ウォッチやスマートフォンの睡眠、心拍数、HRV、歩数';

  @override
  String get wtSetupCheckIn => '朝のチェックインをオンにする';

  @override
  String get wtSetupCheckInHint => '1日3タップ。ウォッチがなければ就寝時刻も';

  @override
  String get wtFeelTitle => '今朝の調子はどうですか？';

  @override
  String get wtFeelBody => '3タップで数値が更新されます。';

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
    return '$valueミリ秒';
  }

  @override
  String get wtFactNightHr => '夜間心拍';

  @override
  String wtFactNightHrValue(int value) {
    return '$value bpm';
  }

  @override
  String get wtFactRested => '休養感';

  @override
  String get wtFactStress => 'ストレス';

  @override
  String get wtLineBodySignals => 'からだが負担のサインを出しています。今日は楽にして、早めに寝ましょう。';

  @override
  String get wtLineLow => 'コンディションが低めです。軽めの1日と早めの就寝が一番です。';

  @override
  String get wtLineOverreaching => '負荷の大きい週のあとです。今日は回復を優先しましょう。';

  @override
  String wtLineSleepDebt(String time) {
    return '睡眠が不足しています。$timeまでにベッドに入りましょう。';
  }

  @override
  String get wtLineSleepDebtNoTime => '睡眠が不足しています。早めの就寝が一番です。';

  @override
  String get wtLineBouncedBack => '高い状態に戻りました。しっかり追い込むのに向いた日です。';

  @override
  String get wtTonight => '今夜';

  @override
  String wtInBedBy(String time) {
    return '$timeまでにベッドへ';
  }

  @override
  String wtNeedTonight(String time) {
    return '睡眠$time';
  }

  @override
  String wtTonightFor(String time) {
    return '睡眠$timeのために';
  }

  @override
  String wtTonightDebt(String time) {
    return '負債 $time';
  }

  @override
  String get wtTonightNoDebt => '睡眠負債なし';

  @override
  String get wtActivity => '今日のアクティビティ';

  @override
  String get wtSteps => '歩数';

  @override
  String get wtActiveEnergy => 'アクティブエネルギー';

  @override
  String get wtKcal => 'kcal';

  @override
  String wtStrainSoFar(int value) {
    return 'ストレイン $value';
  }

  @override
  String get wtLogActivity => 'アクティビティを記録';

  @override
  String get wtBody => 'からだ';

  @override
  String get wtSoreness => '筋肉痛';

  @override
  String get wtYourCheckIn => 'あなたのチェックイン';

  @override
  String get wtBodyWeight => '体重';

  @override
  String get wtNoWeight => '体重測定はまだありません';

  @override
  String get wtWeek => '今週';

  @override
  String get wtWeekKey => '点：コンディション · 数字：睡眠時間';

  @override
  String get wtConnectTitle => '測定した睡眠と心臓のデータ';

  @override
  String wtConnectBody(String store) {
    return '$storeを接続すると、ウォッチやスマートフォンの睡眠ステージ、HRV、歩数が加わります。';
  }

  @override
  String get wtConnect => '接続';

  @override
  String get wtNotNow => '今はしない';

  @override
  String get wtOpenTitle => 'ワークアウトがまだ開いています';

  @override
  String wtOpenBody(String name) {
    return '「$name」が進行中です。終了すると履歴に保存されます。ウェルネス中心の間、ワークアウトは非表示です。';
  }

  @override
  String get wtTrackLive => 'ワークアウト中心に切り替えてライブで記録';

  @override
  String get wtTonightSetting => '今夜';

  @override
  String get wtTonightSettingHint => '今夜の就寝時刻と睡眠負債';

  @override
  String get wtActivitySetting => '今日のアクティビティ';

  @override
  String get wtActivitySettingHint => '歩数、アクティブエネルギー、今日のセッション';

  @override
  String get wtrOverline => '推移と履歴';

  @override
  String wtrAverageDays(int days) {
    return '$days日間平均';
  }

  @override
  String wtrAverageMonths(int months) {
    return '$monthsか月平均';
  }

  @override
  String wtrNormal(int low, int high) {
    return '普段 $low〜$high';
  }

  @override
  String get wtrNoneInRange => 'この期間のデータはありません';

  @override
  String get wtrOneDay => '2日目からグラフの線が始まります';

  @override
  String get wtrSleepScore => '睡眠スコア';

  @override
  String wtrActiveDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '活動日$count日',
      zero: 'トレーニングなし',
    );
    return '$_temp0';
  }

  @override
  String get wtrSleepTiming => '睡眠の時間帯';

  @override
  String get wtrSleepTimingDetail => '就寝から起床まで';

  @override
  String wtrAsleepAgainst(String asleep, String needed) {
    return '睡眠$asleep · 必要$needed';
  }

  @override
  String get wtrNoNights => 'この期間の夜のデータはありません';

  @override
  String wtrBedtimeSpread(int minutes) {
    return '就寝 ±$minutes分';
  }

  @override
  String wtrWakeSpread(int minutes) {
    return '起床 ±$minutes分';
  }

  @override
  String wtrBankShort(String time) {
    return '貯金 $time不足';
  }

  @override
  String wtrBankAhead(String time) {
    return '貯金 $time余り';
  }

  @override
  String get wtrBankEven => '貯金 過不足なし';

  @override
  String get wtrCheckIn => 'チェックイン';

  @override
  String get wtrCheckInDetail => '1 = 低い · 5 = 高い';

  @override
  String get wtrBodyNote => '体重、サイズ、写真';

  @override
  String get wtrLatest => '最新';

  @override
  String get wtrDays => '日';

  @override
  String wtrDayScores(String readiness, String sleep) {
    return 'C $readiness · S $sleep';
  }

  @override
  String wtrDayScoresSpoken(String readiness, String sleep) {
    return 'コンディション$readiness、睡眠$sleep';
  }

  @override
  String get wtrCheckedIn => 'チェックイン済み';

  @override
  String get wtrNoCheckIn => 'チェックインなし';

  @override
  String wtrShowAll(int count) {
    return '$count件すべて表示';
  }

  @override
  String get wtrDaySubtitle => '履歴の1日';

  @override
  String get wtrActivity => 'アクティビティ';

  @override
  String wtrSteps(String steps) {
    return '$steps歩';
  }

  @override
  String wtrKcal(String kcal) {
    return '$kcal kcal';
  }

  @override
  String coachManagesPlan(String coach) {
    return '$coachがあなたのプランを管理しています';
  }

  @override
  String get coachManagesPlanBody =>
      'プログラム、ルーティン、予定のセッションはコーチが変更します。ワークアウトの記録やプログラムの進行は、いつもどおり自分で行えます。';

  @override
  String get coachPlanReadOnly => '変更できるのはコーチだけです';

  @override
  String coachChangeNotKept(String coach) {
    return '変更は保存されませんでした：$coachがプランを管理しています';
  }

  @override
  String get coachChangeNotKeptNoName => '変更は保存されませんでした：コーチがプランを管理しています';

  @override
  String get obServerTitle => 'データの保存先';

  @override
  String get obServerHint => 'あとで「設定」→「アカウント」で変更できます。';

  @override
  String get serverDeviceOnly => 'このデバイスのみ';

  @override
  String get serverDeviceOnlyHint =>
      'アカウントなし。トレーニングはこのスマートフォンに残ります。バックアップファイルがあれば安心です。';

  @override
  String get serverDefault => 'Sore Todayのサーバー';

  @override
  String get serverDefaultHint => 'デバイス間の同期、ウェブポータル、MCP、API。次にサインインします。';

  @override
  String get serverOther => '別のサーバー';

  @override
  String get serverOtherHint => '第三者が運営するSore Todayサーバー。アドレスを入力します。';

  @override
  String serverOtherCurrent(String name, String host) {
    return '$name · $host';
  }

  @override
  String get serverAddressTitle => 'サーバーのアドレス';

  @override
  String get serverAddressBody => '運営者から渡された、サーバーのAPIアドレス。';

  @override
  String get serverAddressHint => 'soretoday.example.com';

  @override
  String get serverAddressCheck => 'サーバーを確認';

  @override
  String serverConfirmTitle(String name) {
    return '$nameに接続しますか？';
  }

  @override
  String serverConfirmBody(String host) {
    return 'アカウントと同期したトレーニングは$hostに保存されます。次にそこでサインインします。';
  }

  @override
  String get serverConfirm => '接続';

  @override
  String get serverBack => '戻る';

  @override
  String get serverProblemEmpty => 'サーバーのアドレスを入力してください。';

  @override
  String get serverProblemInvalid => 'サーバーのアドレスではありません。';

  @override
  String get serverProblemInsecure =>
      'このサーバーはhttpsを使っていません。追加できるのは安全なサーバーだけです。';

  @override
  String get serverProblemUnreachable => 'このアドレスのSore Todayサーバーから応答がありません。';

  @override
  String get serverProblemTooNew =>
      'このサーバーには新しいバージョンのアプリが必要です。Sore Todayを更新してもう一度お試しください。';

  @override
  String get serverProblemTooOld =>
      'このサーバーのSore Todayは、このアプリでサポートしていない古いバージョンです。';

  @override
  String get serverProblemNoSignIn => 'このサーバーはアプリからのサインインを許可していません。';

  @override
  String serverSwitchTitle(String name) {
    return '$nameから離れますか？';
  }

  @override
  String serverSwitchBody(String name) {
    return '$nameからサインアウトします。トレーニングはこのスマートフォンに残り、新しい場所でサインインするとそちらに送られます。';
  }

  @override
  String serverSwitchToDeviceBody(String name) {
    return '$nameからサインアウトします。トレーニングはこのスマートフォンに残り、以後は同期されません。$nameにすでにあるデータはそのまま残ります。';
  }

  @override
  String get serverSwitch => '切り替える';

  @override
  String serverSignInTitle(String name) {
    return '$nameにサインイン';
  }

  @override
  String get serverSignInBody => 'サインインすると、このスマートフォンのトレーニングが送信されます。';

  @override
  String get serverSignInLater => '今はしない';

  @override
  String get accountServerTitle => 'データの保存先';

  @override
  String get serverPageIntro =>
      '使える場所は一度に1つです。切り替えると前のサーバーからサインアウトしますが、トレーニングはこのスマートフォンに残ります。';

  @override
  String get accountSyncNotAllowed =>
      'このアカウントはこのサーバーと同期できません。トレーニングはこのスマートフォンに残ります。';

  @override
  String accountNotAllowedOpen(String name) {
    return '$nameのアカウントページを開く';
  }

  @override
  String get shareLinkProgram => 'プログラムへのリンク';

  @override
  String get shareLinkRoutines => 'ルーティンへのリンク';

  @override
  String get shareMyLinks => '自分のリンク';

  @override
  String get sharePasteLink => 'リンクを開く';

  @override
  String linkSheetTitle(String name) {
    return '「$name」へのリンク';
  }

  @override
  String get linkMaking => 'リンクを作成中…';

  @override
  String get linkCopy => 'コピー';

  @override
  String get linkCopied => 'リンクをコピーしました';

  @override
  String get linkShare => 'リンクを共有';

  @override
  String get linkListed => '公開ライブラリに掲載';

  @override
  String get linkListedOn => '誰でもライブラリで見つけられます。';

  @override
  String get linkListedOff => 'リンクを知っている人だけが開けます。';

  @override
  String linkSnapshot(String date) {
    return '$date時点のプランを表示します';
  }

  @override
  String get linkRefresh => '更新';

  @override
  String get linkRefreshed => 'リンクに今のプランが表示されるようになりました';

  @override
  String get linkRevoke => 'リンクを無効にする';

  @override
  String linkRevokeTitle(String name) {
    return '「$name」へのリンクを無効にしますか？';
  }

  @override
  String get linkRevokeBody => 'リンクを知っている全員がページを開けなくなります。追加済みのプランはそのまま残ります。';

  @override
  String get linkRevoked => 'リンクを無効にしました';

  @override
  String get linkNeedsAccount =>
      'リンクはサーバー上に作られます。アカウントにサインインして作成するか、プランをファイルで共有してください。';

  @override
  String get linkNotAllowed => 'このアカウントは、このサーバーで公開できません。プランをファイルで共有することはできます。';

  @override
  String get linkShareFile => 'ファイルで共有';

  @override
  String get linkFailed => 'リンクを作成できませんでした。接続を確認してもう一度お試しください。';

  @override
  String get linkNotOnServer => 'このプランはまだサーバーにありません。同期を待ってからもう一度お試しください。';

  @override
  String get linkQrLabel => 'リンクのQRコード';

  @override
  String get myLinksIntro => 'プランの公開リンクです。リンクを知っている人は誰でもページを開き、プランを追加できます。';

  @override
  String get myLinksEmpty => 'リンクはまだありません';

  @override
  String get myLinksListed => 'ライブラリに掲載中';

  @override
  String get myLinksLinkOnly => 'リンクのみ';

  @override
  String get myLinksFailed => 'リンクを読み込めませんでした。';

  @override
  String get pasteLinkTitle => '共有プランを開く';

  @override
  String get pasteLinkBody => '受け取ったリンクを貼り付けてください。どのSore Todayサーバーのプランでも使えます。';

  @override
  String get pasteLinkHint => 'https://…/p/…';

  @override
  String get pasteLinkPaste => '貼り付け';

  @override
  String get pasteLinkOpen => '開く';

  @override
  String get pasteLinkInvalid => '共有プランへのリンクではありません。';

  @override
  String get sharedPlanTitle => '共有プラン';

  @override
  String sharedPlanBy(String author) {
    return '作成者：$author';
  }

  @override
  String sharedPlanWeeks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count週',
    );
    return '$_temp0';
  }

  @override
  String get sharedPlanAdd => '自分のプランに追加';

  @override
  String get sharedPlanAddBody =>
      'プランに並べてコピーを追加します。以前このリンクから追加したルーティンやプログラムは更新されます。';

  @override
  String get sharedPlanManaged =>
      'プランはコーチが管理しているため、追加するのもコーチです。このリンクをコーチに送ってください。';

  @override
  String get sharedPlanGone => 'このリンクはもう使えません。作成者が取り下げたか、アドレスが間違っています。';

  @override
  String get sharedPlanUnreachable => 'プランを読み込めませんでした。接続を確認してもう一度お試しください。';

  @override
  String get sharedPlanUnsupported => 'このプランには新しいバージョンのアプリが必要です。';

  @override
  String get sharedPlanRetry => '再試行';

  @override
  String get sharedPlanReport => 'このプランを報告';

  @override
  String sharedPlanReportByHand(String address) {
    return 'メールアプリがありません。$addressまでご連絡ください';
  }

  @override
  String get myLinksProgram => 'プログラム';

  @override
  String get myLinksRoutines => 'ルーティン';

  @override
  String get linkWhoSees => '開ける人';

  @override
  String dayNoteFrom(String coach) {
    return '$coachからのメモ';
  }

  @override
  String get dayNoteFromCoach => 'コーチからのメモ';

  @override
  String get dayNoteMarkRead => '既読にする';

  @override
  String get dayNoteRead => '既読';

  @override
  String get coachModeTitle => 'コーチとして使う';

  @override
  String get coachModeHint => 'クライアントとそのプラン、通知、招待リンクをここに表示します';

  @override
  String coachModeOnWithClients(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'クライアント$count人を指導している間はオンです',
    );
    return '$_temp0';
  }

  @override
  String get coachPageTitle => 'あなたのコーチ';

  @override
  String get coachPageRow => 'コーチ';

  @override
  String coachSince(String date) {
    return '$dateからあなたのコーチ';
  }

  @override
  String get coachTodayNote => '今日';

  @override
  String get coachNoNoteToday => '今日のメモはありません。';

  @override
  String get coachEnd => 'コーチングを終了';

  @override
  String coachEndTitle(String coach) {
    return '$coachとのコーチングを終了しますか？';
  }

  @override
  String get coachEndBody =>
      'コーチはあなたのトレーニングを見られなくなり、通知が届きます。プランとワークアウトはそのままです。';

  @override
  String get coachEnded => 'コーチングを終了しました';

  @override
  String get coachEndFailed => 'コーチングを終了できませんでした。接続を確認してもう一度お試しください。';

  @override
  String get inviteTitle => 'コーチングの招待';

  @override
  String inviteFrom(String coach) {
    return '$coachがあなたのコーチングを希望しています';
  }

  @override
  String get inviteBody =>
      'コーチはワークアウトを計画し、あなたのトレーニングと体重を見られます。睡眠、コンディション、チェックイン、からだのサイズは、あなただけが見られます。';

  @override
  String get inviteAccept => '承諾';

  @override
  String inviteAccepted(String coach) {
    return '$coachがあなたのコーチになりました';
  }

  @override
  String get inviteInvalid => 'この招待は無効になっています。コーチに新しいリンクを依頼してください。';

  @override
  String get inviteNeedsAccount => '招待を承諾するには、設定でアカウントにサインインしてください。';

  @override
  String get inviteOwn => 'これはあなた自身の招待リンクです。';

  @override
  String programStartsOn(String date) {
    return '$dateに開始';
  }

  @override
  String get programNotStarted => 'プログラムはまだ始まっていません';

  @override
  String get startProgramNow => '今すぐ開始';

  @override
  String get startProgramNowHint => '今日から始める';

  @override
  String linkChooseButton(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ルーティン$count件のリンクを作成',
      zero: 'ルーティンを選ぶ',
    );
    return '$_temp0';
  }

  @override
  String myLinksCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'リンク$count件',
      zero: 'リンク',
    );
    return '$_temp0';
  }

  @override
  String get settingsAboutSource => 'ソースコード';

  @override
  String settingsAboutSourceHint(String address) {
    return 'AGPL-3.0 · $address';
  }

  @override
  String liveRecordNotice(String exercise, String weight) {
    return '自己ベスト更新 · $exercise · $weight';
  }

  @override
  String get liveRecordExercise => 'この種目';

  @override
  String get liveRecordMedal => '自己ベスト';

  @override
  String get exRepRecords => 'レップ別自己ベスト';

  @override
  String get exRepRecordsHint => 'レップ数ごとの最高重量です。1つのセットは、そのレップ数とそれ以下のすべてに数えます。';

  @override
  String exRepRecordFrom(int reps) {
    return '$reps回のセットから';
  }

  @override
  String get histDoAgain => 'もう一度行う';

  @override
  String get workoutNoteAdd => 'このワークアウトにメモを追加';

  @override
  String get workoutNoteTitle => 'ワークアウトのメモ';

  @override
  String get workoutNoteHint => '感想、次回変えたいこと';

  @override
  String get workoutNoteSave => 'メモを保存';

  @override
  String get rtRoutineNote => 'ルーティンのメモ';

  @override
  String get rtRoutineNoteHint => 'このルーティンのワークアウトで、毎回いちばん上に表示されます';

  @override
  String get coachClientsRow => 'クライアント';

  @override
  String coachClientsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'クライアント$count人',
      zero: 'クライアントはまだいません',
    );
    return '$_temp0';
  }

  @override
  String get coachClientsTitle => 'クライアント';

  @override
  String get coachClientsEmpty => 'クライアントはまだいません。ウェブの「コーチング」から招待リンクを送ってください。';

  @override
  String get coachOffline => '接続が必要です。前回読み込んだ内容を表示しています。';

  @override
  String get coachOfflineEmpty => '接続が必要です。クライアントはアカウントのサーバーから読み込みます。';

  @override
  String get coachActivity => 'アクティビティ';

  @override
  String get coachActivityEmpty => '直近14日間の動きはありません。';

  @override
  String coachFeedFinished(String client, String title) {
    return '$clientが「$title」を完了しました';
  }

  @override
  String coachFeedMissed(String client, String title) {
    return '$clientは「$title」が未実施です';
  }

  @override
  String get coachFeedMissedSession => '予定のセッション';

  @override
  String coachRecords(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '自己ベスト$count件',
    );
    return '$_temp0';
  }

  @override
  String coachLastWorkout(String title, String when) {
    return '前回：$title、$when';
  }

  @override
  String get coachNoWorkoutYet => 'ワークアウトはまだありません';

  @override
  String coachWeekDone(int done, int planned) {
    return '今週$done/$planned完了';
  }

  @override
  String coachWeekDoneUnplanned(int done) {
    String _temp0 = intl.Intl.pluralLogic(
      done,
      locale: localeName,
      other: '今週のワークアウト$done回',
      zero: '今週はまだ実施なし',
    );
    return '$_temp0';
  }

  @override
  String coachProgramWeek(String name, int week, int weeks) {
    return '$name · 第$week週（全$weeks週）';
  }

  @override
  String coachProgramWeekOpen(String name, int week) {
    return '$name · 第$week週';
  }

  @override
  String get coachProgramPaused => '一時停止中';

  @override
  String get coachProgramEndsSoon => 'まもなく終了';

  @override
  String get coachNoProgram => '実行中のプログラムなし';

  @override
  String get clientThisWeek => '今週';

  @override
  String get clientRecentWorkouts => '最近のワークアウト';

  @override
  String get clientNoRecentWorkouts => '直近5週間に終えたワークアウトはありません。';

  @override
  String get clientWorkoutOpen => '未完了';

  @override
  String get clientDayMissed => '未実施';

  @override
  String get clientNoteUnread => '未読';

  @override
  String get clientAddDayNote => 'メモを追加';

  @override
  String get clientPrivateNotes => '非公開メモ';

  @override
  String get clientPrivateNotesHint => '見られるのはあなただけです。';

  @override
  String get clientAddPrivateNote => '非公開メモを追加';

  @override
  String get clientNoPrivateNotes => '非公開メモはまだありません。';

  @override
  String dayNoteEditorTitle(String day) {
    return '$dayのメモ';
  }

  @override
  String dayNoteEditorHint(String client) {
    return 'この日、$clientに伝えておきたいことは？';
  }

  @override
  String get dayNoteDelete => 'メモを削除';

  @override
  String get privateNoteEditorTitle => '非公開メモ';

  @override
  String get privateNoteEditorHint => 'このメモを見られるのはあなただけです';

  @override
  String get privateNoteDelete => 'メモを削除';

  @override
  String get coachSaveFailed => '保存できませんでした。接続を確認してもう一度お試しください。';

  @override
  String get clientEnd => 'コーチングを終了';

  @override
  String clientEndTitle(String name) {
    return '$nameのコーチングを終了しますか？';
  }

  @override
  String get clientEndBody =>
      'プランとトレーニングは本人のもとに残ります。あなたは閲覧もプランの変更もできなくなり、相手に通知されます。';

  @override
  String clientEnded(String name) {
    return '$nameのコーチングを終了しました';
  }

  @override
  String get clientWorkout => 'ワークアウト';

  @override
  String get clientExercise => '種目';

  @override
  String get clientExerciseSkipped => 'スキップ';

  @override
  String clientExercises(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count種目',
      zero: '種目なし',
    );
    return '$_temp0';
  }

  @override
  String get clientNoExercises => '種目なし';

  @override
  String get clientNoSets => 'セットの記録なし';

  @override
  String clientSets(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countセット',
      zero: 'セットなし',
    );
    return '$_temp0';
  }

  @override
  String clientWorkSets(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'メイン$countセット',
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
  String get clientRecordOneRepMax => '最高の推定1RM';

  @override
  String get clientRecordReps => '最多レップ';

  @override
  String get clientRecordVolume => '1回の最高ボリューム';

  @override
  String get clientRecordTime => '最長時間';

  @override
  String get clientRecordDistance => '最長距離';

  @override
  String get clientMonth => '月';

  @override
  String get clientMonthBack => '前の月';

  @override
  String get clientMonthNext => '次の月';

  @override
  String get clientLegendDone => '完了';

  @override
  String get clientLegendNote => 'メモ';

  @override
  String get clientPlanSession => 'セッションを計画';

  @override
  String get clientPlanTitle => 'プラン';

  @override
  String clientPlanOf(String name) {
    return '$nameのプラン';
  }

  @override
  String get clientPlanLoading => 'プログラムとルーティン';

  @override
  String clientPlanCounts(int programs, int routines) {
    String _temp0 = intl.Intl.pluralLogic(
      programs,
      locale: localeName,
      other: 'プログラム$programs件',
      zero: 'プログラムなし',
    );
    String _temp1 = intl.Intl.pluralLogic(
      routines,
      locale: localeName,
      other: 'ルーティン$routines件',
      zero: 'ルーティンなし',
    );
    return '$_temp0 · $_temp1';
  }

  @override
  String clientFollowing(String program) {
    return '「$program」を実行中';
  }

  @override
  String get clientFollowingNow => '実行中';

  @override
  String get clientPrograms => 'プログラム';

  @override
  String get clientRoutines => 'ルーティン';

  @override
  String get clientNoPrograms => 'プログラムなし';

  @override
  String get clientNoRoutines => 'ルーティンなし';

  @override
  String get clientFolderEmpty => 'このフォルダにルーティンはありません';

  @override
  String clientProgramShape(int weeks, int days) {
    String _temp0 = intl.Intl.pluralLogic(
      weeks,
      locale: localeName,
      other: '$weeks週',
      zero: '週の設定なし',
    );
    String _temp1 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days日',
    );
    return '$_temp0 · $_temp1';
  }

  @override
  String get clientPlanEditHint =>
      'プログラムやルーティンの内容を変えるには、自分のコピーを編集してもう一度渡してください。クライアントのコピーは増えずに更新されます。';

  @override
  String get clientRemove => 'プランから外す';

  @override
  String clientRemoveTitle(String name) {
    return '「$name」を削除しますか？';
  }

  @override
  String get clientRemoveBody => 'クライアントのプランから外れます。それで行ったワークアウトは残ります。';

  @override
  String clientRemoved(String name) {
    return '「$name」を削除しました';
  }

  @override
  String get clientRunTitle => 'プログラム';

  @override
  String clientRunCycle(int cycle) {
    return 'サイクル$cycle';
  }

  @override
  String clientRunStarted(String day) {
    return '$dayに開始';
  }

  @override
  String clientRunStarts(String day) {
    return '$dayに開始予定';
  }

  @override
  String get clientRunPaused => '一時停止中';

  @override
  String get clientRunPause => '一時停止';

  @override
  String get clientRunResume => '再開';

  @override
  String get clientRunStop => '停止';

  @override
  String get clientRunPausedDone => 'プログラム一時停止中';

  @override
  String get clientRunResumed => 'プログラムを再開しました';

  @override
  String get clientRunStopped => 'プログラムを停止しました';

  @override
  String get clientRunStartTitle => 'プログラムを開始';

  @override
  String get clientRunSwitchTitle => '別のプログラムに切り替え';

  @override
  String get clientRunProgram => 'プログラム';

  @override
  String get clientRunStartsOn => '開始日';

  @override
  String get clientRunRestart => '第1週から';

  @override
  String get clientRunStart => '開始';

  @override
  String get clientRunSwitch => '切り替える';

  @override
  String get clientRunStartedDone => 'プログラムを開始しました';

  @override
  String get coachAccept => '承諾';

  @override
  String get coachDecline => '辞退';

  @override
  String get coachAccepted => 'リクエストを承諾しました';

  @override
  String get coachDeclined => 'リクエストを辞退しました';

  @override
  String get coachWithdraw => '取り下げる';

  @override
  String get coachWithdrawn => 'リクエストを取り下げました';

  @override
  String get coachRequestsIncoming => '届いたリクエスト';

  @override
  String get coachRequestsSent => '送ったリクエスト';

  @override
  String coachRequestFrom(String coach) {
    return '$coachがあなたのコーチングを希望しています';
  }

  @override
  String coachRequestTo(String client) {
    return '$clientの返答待ち';
  }

  @override
  String get coachRequestExists => 'このメンバーとはすでにリクエストまたはつながりがあります';

  @override
  String get coachRequestGone => 'このリクエストはすでに返答済みです';

  @override
  String get coachCycle => 'すでにこの人をコーチングしています';

  @override
  String get coachMemberNotFound => 'そのIDのメンバーはいません';

  @override
  String get coachMemberInvalid => 'メンバーIDではありません';

  @override
  String get coachMemberSelf => 'それはあなた自身のメンバーIDです';

  @override
  String get coachMemberHasCoach => 'このメンバーにはすでにコーチがいます';

  @override
  String get coachOfflineChange => '接続が必要です。何も変更されていません。';

  @override
  String get coachGivePlan => 'プランを渡す';

  @override
  String get coachInvite => '招待';

  @override
  String get coachInviteLink => '招待リンク';

  @override
  String get coachInviteLinkHint =>
      'QRコードを見せるか、リンクを送ってください。サインインした状態で開いて確認した人が、あなたのクライアントになります。';

  @override
  String get coachInviteMake => '招待リンクを作成';

  @override
  String get coachInvitesOpen => '有効なリンク';

  @override
  String coachInviteDates(String made, String ends) {
    return '$madeに作成 · $endsまで';
  }

  @override
  String get coachInviteRevoke => '無効にする';

  @override
  String get coachInviteRevoked => 'リンクを無効にしました';

  @override
  String get coachInviteMember => 'メンバーIDで';

  @override
  String get coachInviteMemberHint =>
      '相手のプロフィールにあるメンバーIDを教えてもらってください。相手はアプリかウェブでリクエストに返答します。';

  @override
  String get coachInviteSend => 'リクエストを送信';

  @override
  String get coachInviteSent => 'リクエストを送信しました';

  @override
  String get coachInviteSheetTitle => 'あなたの招待リンク';

  @override
  String coachInviteSheetBody(String day) {
    return '$dayまで、1回だけ使えます。';
  }

  @override
  String get coachInviteQr => '招待リンクのQRコード';

  @override
  String get coachNotifications => '通知';

  @override
  String get coachNotificationsEmpty => 'まだありません';

  @override
  String get coachReadAll => 'すべて既読にする';

  @override
  String coachUnread(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '未読$count件',
    );
    return '$_temp0';
  }

  @override
  String get coachSomeone => '誰か';

  @override
  String coachNoteRequest(String who) {
    return '$whoからコーチングのリクエストが届きました';
  }

  @override
  String coachNoteJoined(String who) {
    return '$whoがあなたのクライアントになりました';
  }

  @override
  String coachNoteDeclined(String who) {
    return '$whoがコーチングのリクエストを辞退しました';
  }

  @override
  String coachNoteCoachEnded(String who) {
    return '$whoがコーチングを終了しました';
  }

  @override
  String coachNoteLeft(String who) {
    return '$whoがコーチングのつながりから抜けました';
  }

  @override
  String coachNoteFinished(String who, String title) {
    return '$whoが「$title」を完了しました';
  }

  @override
  String coachNoteFinishedRecords(String who, String title, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$whoが「$title」を完了しました（自己ベスト$count件）',
    );
    return '$_temp0';
  }

  @override
  String get coachNoteAWorkout => 'ワークアウト';

  @override
  String get coachNoteOther => 'コーチングのお知らせ';

  @override
  String coachPlannedOn(String day) {
    return '$dayに予定';
  }

  @override
  String get giveWhat => '内容';

  @override
  String get giveTo => '渡す相手';

  @override
  String get giveProgram => 'プログラム';

  @override
  String get giveRoutines => 'ルーティン';

  @override
  String get giveFolder => 'フォルダ';

  @override
  String get giveNoPrograms => '自分のプログラムはまだありません';

  @override
  String get giveNoRoutines => 'ルーティンはまだありません';

  @override
  String get giveNoFolders => 'フォルダはまだありません';

  @override
  String get giveAgainHint => 'クライアントごとにコピーが渡されます。同じものをもう一度渡すと更新されます。';

  @override
  String giveToClients(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'クライアント$count人に渡す',
      zero: 'クライアントを選ぶ',
    );
    return '$_temp0';
  }

  @override
  String giveDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'クライアント$count人に渡しました',
    );
    return '$_temp0';
  }

  @override
  String givePrograms(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'プログラム$count件',
    );
    return '$_temp0';
  }

  @override
  String giveRoutinesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ルーティン$count件',
    );
    return '$_temp0';
  }

  @override
  String giveFolders(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'フォルダ$count件',
    );
    return '$_temp0';
  }

  @override
  String get giveClose => '完了';

  @override
  String plannedSheetTitle(String day) {
    return '$dayのプラン';
  }

  @override
  String get plannedStrength => '筋トレ';

  @override
  String get plannedCardio => '有酸素';

  @override
  String get plannedRoutine => 'ルーティン';

  @override
  String get plannedNoRoutines =>
      'クライアントにはルーティンがありません。1つ渡すか、下でセッションに名前を付けてください。';

  @override
  String get plannedCardioType => '種類';

  @override
  String get plannedTitle => 'タイトル';

  @override
  String get plannedMinutes => '分';

  @override
  String get plannedRemove => 'セッションを削除';

  @override
  String get plannedRemoveTitle => 'このセッションを削除しますか？';

  @override
  String get plannedRemoveBody => 'クライアントの週から外れます。それで行ったワークアウトは残ります。';

  @override
  String get plannedRemoved => 'セッションを削除しました';

  @override
  String get plannedSaved => 'セッションを保存しました';

  @override
  String skipLeftoverTitleOne(String unit, String day, int week) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'サイクル$week',
      'other': '第$week週',
    });
    return '$_temp0は「$day」が残っています';
  }

  @override
  String skipLeftoverTitleMany(String unit, int week, int count) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'サイクル$week',
      'other': '第$week週',
    });
    return '$_temp0は$count日残っています';
  }

  @override
  String skipLeftoverBody(String unit, String days, int next) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'サイクル$next',
      'other': '第$next週',
    });
    return '新しい週が始まりました。$daysを今行うか、$_temp0を始めてください。';
  }

  @override
  String skipLeftoverBodyEnd(String days) {
    return '新しい週が始まりました。$daysを今行うか、ここでプログラムを終えてください。';
  }

  @override
  String skipLeftoverDo(String day) {
    return '「$day」を行う';
  }

  @override
  String skipLeftoverStart(String unit, int week) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'サイクル$week',
      'other': '第$week週',
    });
    return '$_temp0を開始';
  }

  @override
  String get skipLeftoverFinish => 'プログラムを終える';

  @override
  String get skipLeftoverLater => 'あとで';

  @override
  String skipNoticeNext(String unit, String days, String day, int week) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'サイクル$week',
      'other': '第$week週',
    });
    return '$daysをスキップしました。次：$_temp0 · $day';
  }

  @override
  String skipNoticeEnd(String days) {
    return '$daysをスキップしました。プログラムは完了です。';
  }

  @override
  String skipNoticeAutoNext(String unit, String days, String day, int week) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'サイクル$week',
      'other': '第$week週',
    });
    return '新しい週が始まり、$daysをスキップしました。次：$_temp0 · $day';
  }

  @override
  String skipNoticeAutoEnd(String days) {
    return '新しい週が始まり、$daysをスキップしました。プログラムは完了です。';
  }

  @override
  String skipNoticeCarriedOn(String unit, String day, int week) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'サイクル$week',
      'other': '第$week週',
    });
    return '$_temp0は「$day」から続きます。';
  }

  @override
  String get skipButton => 'スキップ';

  @override
  String skipSheetTitle(String day) {
    return '「$day」をスキップしますか？';
  }

  @override
  String get skipThisDay => 'この日をスキップ';

  @override
  String skipRestOfWeek(String unit, int week) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'サイクル$week',
      'other': '第$week週',
    });
    return '$_temp0の残りをスキップ';
  }

  @override
  String skipNextIs(String unit, String day, int week) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'サイクル$week',
      'other': '第$week週',
    });
    return '次：$_temp0 · $day';
  }

  @override
  String get skipEndsProgram => 'これでプログラムが終わります';

  @override
  String get skipDoAnyway => 'やっぱり行う';

  @override
  String get daySkipped => 'スキップ';

  @override
  String skipAnywayNotice(String day) {
    return '「$day」がまた次の日になりました。';
  }

  @override
  String skipWeekSkipped(int count) {
    return '$count日スキップ';
  }

  @override
  String get settingsWeekLeftover => '週が終わっても日が残っているとき';

  @override
  String get settingsWeekLeftoverAsk => '確認する';

  @override
  String get settingsWeekLeftoverAskHint => '残りの日を行うか、次の週を始めるかを「今日」で確認します。';

  @override
  String get settingsWeekLeftoverCarryOn => '続ける';

  @override
  String get settingsWeekLeftoverCarryOnHint =>
      '中断したところから続けます。カレンダーに関係なく、残りの日を先に行います。';

  @override
  String get settingsWeekLeftoverNextWeek => '来週';

  @override
  String get settingsWeekLeftoverNextWeekHint =>
      '次の週を始めます。新しい週になると、残りの日はスキップされます。';

  @override
  String coachProgramStarts(String name, String day) {
    return '$name · $dayに開始';
  }

  @override
  String coachFeedSkipped(String name, int week, String day, String program) {
    return '$nameが「$program」の第$week週 · $dayをスキップしました';
  }

  @override
  String cardioPlanZone(String amount, int zone) {
    return 'ゾーン$zoneで$amount';
  }

  @override
  String cardioPlanZones(String amount, int from, int to) {
    return 'ゾーン$from〜$toで$amount';
  }

  @override
  String cardioBlocksDone(int done, int total) {
    return '$done/$totalブロック';
  }

  @override
  String cardioBlocksShort(int done, int total) {
    return '$done/$totalブロック';
  }

  @override
  String cardioRoundsDone(int done, int total) {
    return '$done/$totalラウンド';
  }

  @override
  String cardioTimeOf(String done, String total) {
    return '$done/$total';
  }

  @override
  String get summaryIntervals => 'インターバル';

  @override
  String get summaryBlocks => 'ブロック';

  @override
  String get summaryAvgHeart => '平均心拍数';

  @override
  String get phaseNotRun => '未実施';

  @override
  String phaseEditTitle(String phase, String planned) {
    return '$phase · 予定 $planned';
  }

  @override
  String get phaseHeartField => 'bpm';

  @override
  String get phaseSave => '保存';

  @override
  String cardioBlockOf(int block, int blocks) {
    return 'ブロック$block/$blocks';
  }

  @override
  String get cardioEndSession => 'セッションを終了';

  @override
  String get cardioSkipSession => 'セッションをスキップ';

  @override
  String cardioIntervalsDone(int done, int total) {
    return 'インターバル · $done/$totalラウンド';
  }

  @override
  String get phaseClear => 'クリア';

  @override
  String get settingsLanguage => '言語';

  @override
  String get settingsLanguagePhone => 'スマートフォンと同じ';

  @override
  String get obLanguageTitle => 'どの言語で使いますか？';

  @override
  String get obLanguageHint => 'あとで「プロフィール」で変更できます。';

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
    return '$first、$last';
  }

  @override
  String heartRateBelow(String bpm) {
    return '$bpm bpm未満';
  }

  @override
  String heartRateFrom(String bpm) {
    return '$bpm bpm以上';
  }

  @override
  String get heartRateStrap => 'ストラップ';

  @override
  String get bandYellow => '黄';

  @override
  String get bandOrange => 'オレンジ';

  @override
  String get bandRed => '赤';

  @override
  String get bandPink => 'ピンク';

  @override
  String get bandPurple => '紫';

  @override
  String get bandBlue => '青';

  @override
  String get bandGreen => '緑';

  @override
  String get bandBrown => '茶';

  @override
  String get bandBlack => '黒';

  @override
  String get bandGrey => 'グレー';

  @override
  String get bandOther => 'バンド';

  @override
  String get eqDumbbell => 'ダンベル';

  @override
  String get eqAdjustableDumbbells => '可変式ダンベル';

  @override
  String get eqDumbbellHandles => 'プレート式ダンベルハンドル';

  @override
  String get eqBarbell => 'バーベル';

  @override
  String get eqEzBar => 'EZカールバー';

  @override
  String get eqTrapBar => 'トラップバー';

  @override
  String get eqSafetySquatBar => 'セーフティスクワットバー';

  @override
  String get eqFixedBarbells => '固定式バーベル';

  @override
  String get eqWeightPlates => 'ウェイトプレート';

  @override
  String get eqKettlebell => 'ケトルベル';

  @override
  String get eqMedicineBall => 'メディシンボール';

  @override
  String get eqSlamBall => 'スラムボール';

  @override
  String get eqSandbag => 'サンドバッグ';

  @override
  String get eqWeightVest => 'ウェイトベスト';

  @override
  String get eqDipBelt => 'ディップベルト';

  @override
  String get eqAnkleWeights => 'アンクルウェイト';

  @override
  String get eqFlatBench => 'フラットベンチ';

  @override
  String get eqAdjustableBench => 'アジャスタブルベンチ';

  @override
  String get eqInclineBench => 'インクラインベンチ';

  @override
  String get eqDeclineBench => 'デクラインベンチ';

  @override
  String get eqBenchPressStation => 'ベンチプレス台';

  @override
  String get eqPreacherBench => 'プリーチャーベンチ';

  @override
  String get eqSquatRack => 'スクワットラック';

  @override
  String get eqPowerRack => 'パワーラック';

  @override
  String get eqSmithMachine => 'スミスマシン';

  @override
  String get eqPullUpBar => '懸垂バー';

  @override
  String get eqDipStation => 'ディップススタンド';

  @override
  String get eqCaptainsChair => 'キャプテンズチェア';

  @override
  String get eqRomanChair => 'ハイパーエクステンションベンチ';

  @override
  String get eqGluteHamDeveloper => 'グルートハムデベロッパー';

  @override
  String get eqLandmine => 'ランドマイン';

  @override
  String get eqPlyoBox => 'プライオボックス';

  @override
  String get eqStepPlatform => 'ステップ台';

  @override
  String get eqDualCable => 'デュアルケーブルマシン';

  @override
  String get eqCableCrossover => 'ケーブルクロスオーバー';

  @override
  String get eqSingleCable => 'シングルケーブルマシン';

  @override
  String get eqLatPulldown => 'ラットプルダウン';

  @override
  String get eqSeatedCableRow => 'シーテッドケーブルロー';

  @override
  String get eqRopeAttachment => 'ロープアタッチメント';

  @override
  String get eqStraightBarAttachment => 'ストレートバーアタッチメント';

  @override
  String get eqVBarAttachment => 'Vバーアタッチメント';

  @override
  String get eqLatBarAttachment => 'ラットバーアタッチメント';

  @override
  String get eqDHandles => 'Dハンドル';

  @override
  String get eqAnkleStrap => 'アンクルストラップ';

  @override
  String get eqLegPress => 'レッグプレス';

  @override
  String get eqHackSquat => 'ハックスクワット';

  @override
  String get eqPendulumSquat => 'ペンデュラムスクワット';

  @override
  String get eqBeltSquat => 'ベルトスクワット';

  @override
  String get eqLegExtension => 'レッグエクステンション';

  @override
  String get eqSeatedLegCurl => 'シーテッドレッグカール';

  @override
  String get eqLyingLegCurl => 'ライイングレッグカール';

  @override
  String get eqStandingLegCurl => 'スタンディングレッグカール';

  @override
  String get eqHipAbductor => 'ヒップアブダクター';

  @override
  String get eqHipAdductor => 'ヒップアダクター';

  @override
  String get eqHipThrustMachine => 'ヒップスラストマシン';

  @override
  String get eqGluteKickback => 'グルートキックバックマシン';

  @override
  String get eqStandingCalfRaise => 'スタンディングカーフレイズ';

  @override
  String get eqSeatedCalfRaise => 'シーテッドカーフレイズ';

  @override
  String get eqChestPress => 'チェストプレス';

  @override
  String get eqInclineChestPress => 'インクラインチェストプレス';

  @override
  String get eqPecDeck => 'ペックデック / リアデルトフライ';

  @override
  String get eqShoulderPress => 'ショルダープレス';

  @override
  String get eqLateralRaiseMachine => 'サイドレイズマシン';

  @override
  String get eqRowMachine => 'チェストサポートローマシン';

  @override
  String get eqTBarRow => 'Tバーロー';

  @override
  String get eqPulldownMachine => 'プレートロード式プルダウン';

  @override
  String get eqPulloverMachine => 'プルオーバーマシン';

  @override
  String get eqAssistedPullUp => 'アシスト懸垂 / ディップス';

  @override
  String get eqBicepCurlMachine => 'バイセップスカールマシン';

  @override
  String get eqTricepsMachine => 'トライセップス / ディップスマシン';

  @override
  String get eqBackExtension => 'バックエクステンションマシン';

  @override
  String get eqReverseHyper => 'リバースハイパー';

  @override
  String get eqAbCrunchMachine => 'アブドミナルクランチマシン';

  @override
  String get eqRotaryTorso => 'ロータリートーソ';

  @override
  String get eqResistanceBands => 'トレーニングバンド';

  @override
  String get eqLoopBands => 'ループバンド';

  @override
  String get eqPullUpBands => '懸垂アシストバンド';

  @override
  String get eqSuspensionTrainer => 'サスペンショントレーナー';

  @override
  String get eqRings => '吊り輪';

  @override
  String get eqTreadmill => 'トレッドミル';

  @override
  String get eqRowingMachine => 'ローイングマシン';

  @override
  String get eqStationaryBike => 'エアロバイク';

  @override
  String get eqRecumbentBike => 'リカンベントバイク';

  @override
  String get eqSpinBike => 'スピンバイク';

  @override
  String get eqAirBike => 'エアバイク';

  @override
  String get eqElliptical => 'クロストレーナー';

  @override
  String get eqStairClimber => 'ステアクライマー';

  @override
  String get eqSkiErg => 'スキーエルゴ';

  @override
  String get eqArmErgometer => 'アームエルゴメーター';

  @override
  String get eqJumpRope => '縄跳び';

  @override
  String get eqPool => 'プール';

  @override
  String get eqAbWheel => '腹筋ローラー';

  @override
  String get eqStabilityBall => 'バランスボール';

  @override
  String get eqBosu => 'BOSUボール';

  @override
  String get eqFoamRoller => 'フォームローラー';

  @override
  String get eqExerciseMat => 'トレーニングマット';

  @override
  String get eqSled => 'プッシュスレッド';

  @override
  String get eqBattleRopes => 'バトルロープ';

  @override
  String get eqClimbingRope => 'クライミングロープ';

  @override
  String get eqStretchingStrap => 'ストレッチストラップ';

  @override
  String get eqParallettes => 'パラレット';

  @override
  String get eqHandGripper => 'ハンドグリッパー';

  @override
  String get eqWristRoller => 'リストローラー';

  @override
  String get eqTire => 'タイヤ';

  @override
  String get eqSledgehammer => 'スレッジハンマー';

  @override
  String get permCamera =>
      '経過写真や自分の種目の写真を撮るために使います。写真はこのiPhoneに残り、アップロードされることはありません。';

  @override
  String get permPhotos =>
      '経過写真や自分の種目の写真を選ぶために使います。写真はこのiPhoneに残り、アップロードされることはありません。';

  @override
  String get permHealthRead =>
      '体重、体脂肪率、除脂肪体重を読み取って推移を表示し（このiPhoneだけに保存）、他のアプリのワークアウトを心拍数とともにインポートします。また、睡眠、心拍数、心拍変動、呼吸数、血中酸素、手首の体温、歩数、アクティブエネルギー、VO2 maxを読み取り、睡眠と回復の度合いを評価します。サインインすると、インポートしたワークアウトはアカウントと同期されます。睡眠、心臓、活動のデータは、オンにした場合のみ同期されます。';

  @override
  String get permHealthWrite =>
      '完了したワークアウト（GPSで記録したルートを含む）、体重、体脂肪率をAppleヘルスケアに保存します。';

  @override
  String get permLocation =>
      'GPSで記録することを選んだラン、ウォーキング、サイクリング、ハイキングの距離を測り、ルートを描きます。位置情報を読み取るのは、そのセッションの記録中だけです。ルートは当社のサーバーに送信されません。Appleヘルスケアには保存できます。';

  @override
  String get permLocationAlways =>
      'Sore Todayが位置情報への常時アクセスを求めることはありません。読み取るのは、GPSで記録することを選んだアクティビティの記録中だけです（画面ロック中を含む）。';

  @override
  String get permBluetooth => 'ワークアウト中に、チェストストラップやアームバンドの心拍数を読み取ります。';

  @override
  String get permWatchHealthRead => 'ワークアウト中に心拍数を表示します。';

  @override
  String get permWatchHealthWrite =>
      'ワークアウトを、心拍数、カロリー、距離、ルートとともにAppleヘルスケアに保存します。';

  @override
  String get permWatchLocation => '屋外でのラン、サイクリング、ハイキング、水泳のルート、距離、ペースを記録します。';

  @override
  String get healthPrivacyTitle => 'Sore Todayでの健康データの使い方';

  @override
  String get healthPrivacyReads =>
      '睡眠、心拍数、安静時心拍数、心拍変動、呼吸、血中酸素、皮膚温、歩数、アクティブエネルギー、VO2 max、体重、体脂肪率、除脂肪体重、他のアプリのワークアウトを読み取り、コンディション、回復、からだ、トレーニングの状況を表示します。';

  @override
  String get healthPrivacyWrites =>
      '完了したワークアウトを距離とルートとともに書き込み、記録した体重と体脂肪率も書き込みます。';

  @override
  String get healthPrivacyAccount =>
      'アカウントがない場合、すべてこのスマートフォンに残ります。アカウントがある場合、他のアプリのワークアウトはあなたのトレーニングと一緒に同期され、睡眠、心臓、活動のデータは「健康データを同期」をオンにした場合のみ同期されます。ヘルスコネクトから読み取った体重、体脂肪率、除脂肪体重が、このスマートフォンの外に出ることはありません。';

  @override
  String get healthPrivacyNever => '販売されることも、広告に使われることもありません。';

  @override
  String get healthPrivacyOpen => 'プライバシーポリシーを読む';

  @override
  String get healthPrivacyClose => '閉じる';

  @override
  String get waWarmupsDone => 'ウォームアップ完了';

  @override
  String get waSkipSet => 'セットをスキップ';

  @override
  String get waAddSet => 'セットを追加';

  @override
  String get waChangeExercise => '種目を変更';

  @override
  String get waSkipExercise => '種目をスキップ';

  @override
  String get waCompleteExercise => '種目を完了';

  @override
  String get waEffort => '強度';

  @override
  String get waEndWorkout => 'ワークアウトを終了';

  @override
  String get waNotes => 'メモ';

  @override
  String get waMoreOnIphone => '続きはiPhoneで';

  @override
  String get waChange => '変更';

  @override
  String get waRepsInReserve => '余力レップ';

  @override
  String get waDone => '完了';

  @override
  String get waSaved => '保存しました';

  @override
  String waSavedKm(String km) {
    return '保存しました · $km km';
  }

  @override
  String waStartingNow(String name) {
    return '$nameを開始';
  }

  @override
  String waNextIn(String phase) {
    return 'まもなく$phase';
  }

  @override
  String get waAboveRange => '範囲超過 · ペースダウン';

  @override
  String get waBelowRange => '範囲未満 · ペースアップ';

  @override
  String waAboveZone(String zone) {
    return 'ゾーン$zone超過 · ペースダウン';
  }

  @override
  String waBelowZone(String zone) {
    return 'ゾーン$zone未満 · ペースアップ';
  }

  @override
  String get waGoalReached => '目標達成 · 続けるか終了';

  @override
  String get waPausedOnIphone => 'iPhoneで一時停止中';

  @override
  String get waResumed => '再開しました';

  @override
  String get waPaused => '一時停止中';

  @override
  String waOf(String index, String count) {
    return '$index/$count';
  }

  @override
  String get waStillGoing => 'まだ続けていますか？';

  @override
  String get waNothingLogged => 'しばらく記録がありません。';

  @override
  String get waIphoneUnreachable => 'iPhoneに接続できません。';

  @override
  String get waKeepGoing => '続ける';

  @override
  String get waStopOnWatch => 'ウォッチで停止';

  @override
  String get waStopSavesNothing => 'ウォッチで停止すると、ヘルスケアには何も保存されません。';

  @override
  String get waNotConnected => 'iPhone未接続';

  @override
  String get waNotConnectedKept => 'iPhone未接続。セットはウォッチに保存されます。';

  @override
  String waZone(String zone) {
    return 'ゾーン$zone';
  }

  @override
  String waZoneShort(String zone) {
    return 'Z$zone';
  }

  @override
  String get waInRange => '範囲内';

  @override
  String get waBelow => '未満 · ペースアップ';

  @override
  String get waAbove => '超過 · ペースダウン';

  @override
  String get waSuggestedSame => '提案 · 前回と同じ';

  @override
  String get waSuggestedOnly => '提案 · 前回なし';

  @override
  String get waSuggested => '提案';

  @override
  String get waLastTime => '前回';

  @override
  String get waEnteredOnPhone => 'スマートフォンで入力';

  @override
  String get waEnteredOther => 'ほかの値';

  @override
  String get waEnteredShowOthers => 'スマートフォンで入力。提案と前回を表示';

  @override
  String get waUsePhone => 'スマートフォンの値を使う';

  @override
  String get waExercises => '種目';

  @override
  String waLast(String values) {
    return '前回 $values';
  }

  @override
  String get waElapsed => '経過';

  @override
  String get waVolume => 'ボリューム';

  @override
  String get waSets => 'セット';

  @override
  String get waHeartRate => '心拍数';

  @override
  String waHeartRateFrom(String source) {
    return '心拍数 · $source';
  }

  @override
  String get waBackToSet => 'セットに戻る';

  @override
  String get waReps => 'レップ';

  @override
  String get waWeight => '重量';

  @override
  String get waLoad => '負荷';

  @override
  String get waStopAlert => 'Crownを回すかタップで停止';

  @override
  String get waTimeInZone => 'ゾーン内の時間';

  @override
  String get waNextSegment => '次の区間';

  @override
  String get waLeft => '残り';

  @override
  String get waDistance => '距離';

  @override
  String get waPace => 'ペース';

  @override
  String get waAvgHeartRate => '平均心拍数';

  @override
  String get waTarget => '目標';

  @override
  String get waPlan => 'プラン';

  @override
  String get waResume => '再開';

  @override
  String get waPause => '一時停止';

  @override
  String get waLockWater => '防水ロック';

  @override
  String get waZoneAlerts => 'ゾーン通知';

  @override
  String get waEnd => '終了';

  @override
  String get waSkip => 'スキップ';

  @override
  String waNextIs(String name) {
    return '次：$name';
  }

  @override
  String get waNothingNext => '次はなし · 最終セット完了';

  @override
  String get waStartingOnIphone => 'iPhoneで開始中…';

  @override
  String get waWorkout => 'ワークアウト';

  @override
  String get waOpenOnIphone => 'iPhoneで開く';

  @override
  String get waFollow => 'ウォッチで表示';

  @override
  String get waStart => '開始';

  @override
  String get waIphoneAway => 'iPhone圏外 · あとで同期';

  @override
  String get waNeedsIphone => 'iPhoneが必要';

  @override
  String get waNoProgramDay => '開始できるプログラムの日がありません。';

  @override
  String get waStartOnIphone => 'iPhoneでワークアウトを始めると、ここに表示されます。';

  @override
  String get waOpenApp => 'iPhoneでSore Todayを開いてください。';

  @override
  String get waComesFromIphone => 'ワークアウトはiPhoneから届きます。';

  @override
  String get waNext => '次へ';

  @override
  String waSetCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countセット',
    );
    return '$_temp0';
  }

  @override
  String waExerciseCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count種目',
    );
    return '$_temp0';
  }

  @override
  String waSegmentCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count区間',
    );
    return '$_temp0';
  }

  @override
  String get waTime => '時間';

  @override
  String get waFinishWorkout => 'ワークアウトを終了';

  @override
  String get waDiscard => '破棄';

  @override
  String get waFinishOffline =>
      'iPhone未接続：終了するとここからヘルスケアに保存されます。iPhoneにはアプリを開いたときに届きます。';

  @override
  String get waDiscardQuestion => 'このワークアウトを破棄しますか？';

  @override
  String get waDiscardWorkout => 'ワークアウトを破棄';

  @override
  String get waKeepIt => '残す';

  @override
  String get waDiscardNote => 'ヘルスケアにもiPhoneにも保存されません。';

  @override
  String get waWhere => '場所';

  @override
  String get waPool => 'プール';

  @override
  String get waOpenWater => 'オープンウォーター';

  @override
  String get waOutdoor => '屋外';

  @override
  String get waIndoor => '屋内';

  @override
  String get waHowDidItFeel => 'どう感じましたか？';

  @override
  String get waCardioDone => '有酸素完了';

  @override
  String get waCardio => '有酸素';

  @override
  String waMinutesShort(String count) {
    return '$count分';
  }

  @override
  String get waPhaseWarmup => 'ウォームアップ';

  @override
  String get waPhaseWork => 'ワーク';

  @override
  String get waPhaseRest => '休憩';

  @override
  String get waPhaseCooldown => 'クールダウン';

  @override
  String get waPhaseSteady => '一定ペース';

  @override
  String waWeek(String week) {
    return '第$week週';
  }

  @override
  String waSetNumber(String index, String count) {
    return 'セット$index/$count';
  }

  @override
  String waWarmupNumber(String index, String count) {
    return 'ウォームアップ$index/$count';
  }

  @override
  String waWarmupNumberShort(String index, String count) {
    return 'W$index/$count';
  }

  @override
  String get waBodyweight => '自重';

  @override
  String get waTypeSet => 'セット';

  @override
  String get waTypeWarmup => 'ウォームアップ';

  @override
  String get waTypeDrop => 'ドロップセット';

  @override
  String get waTypePartial => 'パーシャル';

  @override
  String get waTypeHold => 'ホールド';

  @override
  String get waTypeMyoRep => 'マイオレップ';

  @override
  String get waTypeExtra => '追加セット';

  @override
  String waSetOf(String kind, String index, String count) {
    return '$kind $index/$count';
  }

  @override
  String waBpm(String bpm) {
    return '$bpm bpm';
  }

  @override
  String waBpmUpTo(String bpm) {
    return '$bpm bpmまで';
  }

  @override
  String waBpmFrom(String bpm) {
    return '$bpm bpm以上';
  }

  @override
  String get waTalkFull => '普通に会話できる';

  @override
  String get waTalkShort => '短い文なら話せる';

  @override
  String get waTalkFew => '一度に数語しか話せない';

  @override
  String get waTalkNone => 'きつくて話せない';

  @override
  String waRound(String round, String rounds) {
    return 'ラウンド$round/$rounds';
  }

  @override
  String get waToday => '今日';

  @override
  String waTodayIs(String name) {
    return '今日：$name';
  }

  @override
  String get waNothingPlanned => 'ワークアウトの予定なし';

  @override
  String get waWidgetAbout => '今日のワークアウト、または進行中のセットと休憩。';

  @override
  String waRestOver(String detail) {
    return '休憩終了 · $detail';
  }

  @override
  String get waNotUpdating => '更新停止中 · アプリを開く';

  @override
  String get waSwapOriginal => 'プランの種目';

  @override
  String get waSwapPlanned => 'プラン内';

  @override
  String get waSwapElsewhere => '別の器具';

  @override
  String get waSwapSameMuscle => '同じ筋肉';
}
