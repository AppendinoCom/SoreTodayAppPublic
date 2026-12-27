// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Korean (`ko`).
class AppLocalizationsKo extends AppLocalizations {
  AppLocalizationsKo([String locale = 'ko']) : super(locale);

  @override
  String get appName => 'Sore Today';

  @override
  String get ppSearchHint => '이름으로 검색';

  @override
  String ppCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '플랜 $count개',
    );
    return '$_temp0';
  }

  @override
  String ppShowResults(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '플랜 $count개 보기',
      zero: '맞는 플랜 없음',
    );
    return '$_temp0';
  }

  @override
  String get ppType => '유형';

  @override
  String get ppTypePrograms => '프로그램';

  @override
  String get ppTypeOneMuscle => '한 부위 집중';

  @override
  String get ppTypeRoutines => '루틴';

  @override
  String get ppDays => '주당 일수';

  @override
  String ppDaysOf(String days) {
    return '주 $days일';
  }

  @override
  String ppOr(String first, String last) {
    return '$first 또는 $last';
  }

  @override
  String get ppFor => '대상';

  @override
  String get ppForAnyone => '누구나';

  @override
  String get ppForWomen => '여성';

  @override
  String get ppForMen => '남성';

  @override
  String get ppMadeForWomen => '여성용';

  @override
  String get ppMadeForMen => '남성용';

  @override
  String get ppAllLevels => '모든 수준';

  @override
  String ppLevelRange(String from, String to) {
    return '$from~$to';
  }

  @override
  String get ppNothingTitle => '모든 조건에 맞는 플랜이 없어요';

  @override
  String ppNothingLeaveOut(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '이 중 하나를 빼 보세요:',
      one: '이 조건을 빼 보세요:',
    );
    return '$_temp0';
  }

  @override
  String get ppNothingMore => '다른 이름으로 찾거나 필터를 줄여 보세요.';

  @override
  String get ppInRoutines => '내 루틴에 있음';

  @override
  String get ppFolderOwned => '이 폴더의 루틴이 이미 있어요. 다시 추가하면 사본이 생기고 기존 루틴은 그대로예요.';

  @override
  String get ppPlanOwned => '이미 있는 플랜이에요. 다시 추가하면 사본이 생기고 기존 플랜은 그대로예요.';

  @override
  String ppAddFolder(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '루틴 $count개가 든 폴더 추가',
    );
    return '$_temp0';
  }

  @override
  String get ppFolderLoadFailed => '폴더를 읽을 수 없어요.';

  @override
  String get ppAddCopy => '사본 하나 더 추가';

  @override
  String ppAddRoutine(String name) {
    return '$name 추가';
  }

  @override
  String bpDaysPerWeek(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '주 $count일',
    );
    return '$_temp0';
  }

  @override
  String bpDaysPerWeekRange(int fewest, int most) {
    return '주 $fewest~$most일';
  }

  @override
  String get bpOwned => '내 프로그램에 있음';

  @override
  String get bpOwnedNote => '이미 있는 프로그램이에요. 내 사본에는 주차, 사이클, 운동이 그대로 있어요.';

  @override
  String get bpStart => '프로그램 시작';

  @override
  String get bpOpen => '내 프로그램 열기';

  @override
  String bpWeekOf(String unit, int week, String label) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': '사이클 $week',
      'other': '$week주차',
    });
    return '$_temp0 · $label';
  }

  @override
  String get bpLoadFailed => '프로그램을 읽을 수 없어요.';

  @override
  String get weekPlanTitle => '주간 계획';

  @override
  String get weekThisWeek => '이번 주';

  @override
  String get weekEdit => '계획 편집';

  @override
  String get weekRestDay => '휴식일';

  @override
  String get weekToday => '오늘';

  @override
  String get weekStart => '시작';

  @override
  String weekStartRoutine(String routine) {
    return '$routine 시작';
  }

  @override
  String get weekDone => '완료';

  @override
  String get weekDoneToday => '오늘 완료';

  @override
  String weekMovedFrom(String day) {
    return '$day에서 옮김';
  }

  @override
  String weekMovedTo(String day) {
    return '$day로 옮김';
  }

  @override
  String get weekMove => '다른 날로 옮기기';

  @override
  String weekMoveTitle(String routine) {
    return '$routine 옮길 날';
  }

  @override
  String get weekMoveHere => '여기로 운동 옮기기';

  @override
  String get weekMoveHereTitle => '어떤 운동을 옮길까요?';

  @override
  String get weekMoveHint => '이번 주만 바뀌어요';

  @override
  String get weekUndoMoves => '이번 주에 옮긴 것 되돌리기';

  @override
  String get weekPlanYourWeek => '한 주 계획하기';

  @override
  String get weekPlanYourWeekHint => '운동하는 날마다 루틴을 정하면 오늘 화면에 할 운동이 나와요.';

  @override
  String get weekEditorHint =>
      '운동하는 날마다 루틴을 고르세요. 나머지는 휴식일이에요. 오늘 화면에서 운동을 옮기면 그 주만 바뀌어요.';

  @override
  String get weekProgramNote =>
      '지금은 프로그램을 진행 중이라 오늘 화면에 프로그램의 운동일이 나와요. 진행 중인 프로그램이 없거나 일시 정지하면 주간 계획이 나와요.';

  @override
  String weekTrainingDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '주 $count일 운동',
      zero: '아직 운동하는 날 없음',
    );
    return '$_temp0';
  }

  @override
  String get weekRoutines => '내 루틴';

  @override
  String get weekNoRoutines => '먼저 루틴을 만드세요. 주간 계획은 내 루틴으로 짜요.';

  @override
  String get bodyTitle => '체중';

  @override
  String get bodyLatest => '최근';

  @override
  String get bodyLog => '체중 기록';

  @override
  String get bodyLogFirst => '체중을 기록해 보세요';

  @override
  String get bodyLogFirstHint => '변화를 살펴보며 목표에 다가가요';

  @override
  String get bodyNewTitle => '새 체중 기록';

  @override
  String get bodyEditTitle => '체중 기록 편집';

  @override
  String bodyWeightField(String unit) {
    return '체중($unit)';
  }

  @override
  String get bodyDate => '날짜';

  @override
  String get bodyInvalid => '체중을 입력하세요';

  @override
  String get bodyReplaces => '그날의 체중 기록을 대체해요.';

  @override
  String get bodySave => '저장';

  @override
  String get bodyDelete => '체중 기록 삭제';

  @override
  String get bodyDeleted => '체중 기록을 삭제했어요';

  @override
  String get bodyHistory => '체중 기록';

  @override
  String get bodyEmpty => '아직 체중 기록이 없어요.';

  @override
  String get bodyChartNeedsTwo => '두 번째 체중 기록부터 그래프가 나와요.';

  @override
  String get bodyToday => '오늘';

  @override
  String get bodyYesterday => '어제';

  @override
  String get bodyGoalTitle => '목표 체중';

  @override
  String get bodyGoalHint => '목표에 가까워지면 초록색, 멀어지면 주황색으로 보여요.';

  @override
  String get bodyGoalNone => '목표 없음';

  @override
  String bodyGoalIs(String weight) {
    return '목표 $weight';
  }

  @override
  String bodyGoalLeft(String amount) {
    return '$amount 남음';
  }

  @override
  String get bodyGoalReached => '달성';

  @override
  String get bodyGoalClear => '목표 삭제';

  @override
  String get bodyAreaTitle => '신체';

  @override
  String get bodyTabWeight => '체중';

  @override
  String get bodyTabMeasurements => '신체 치수';

  @override
  String get bodyTabPhotos => '사진';

  @override
  String get measureBodyFat => '체지방률';

  @override
  String get measureNeck => '목';

  @override
  String get measureShoulders => '어깨';

  @override
  String get measureChest => '가슴';

  @override
  String get measureWaist => '허리';

  @override
  String get measureHips => '엉덩이';

  @override
  String get measureBicepsLeft => '왼쪽 이두';

  @override
  String get measureBicepsRight => '오른쪽 이두';

  @override
  String get measureForearmLeft => '왼쪽 전완';

  @override
  String get measureForearmRight => '오른쪽 전완';

  @override
  String get measureThighLeft => '왼쪽 허벅지';

  @override
  String get measureThighRight => '오른쪽 허벅지';

  @override
  String get measureCalfLeft => '왼쪽 종아리';

  @override
  String get measureCalfRight => '오른쪽 종아리';

  @override
  String get measureLog => '치수 기록';

  @override
  String get measureNewTitle => '새 치수';

  @override
  String get measureNewHint => '잰 것만 입력하고 나머지는 비워 두세요.';

  @override
  String get measureEditTitle => '치수 편집';

  @override
  String get measureEmpty => '아직 치수 기록이 없어요. 가끔 재면 몸의 변화를 볼 수 있어요.';

  @override
  String get measureNever => '측정 안 함';

  @override
  String get measureInvalid => '올바른 값을 입력하세요';

  @override
  String get measureReplaces => '그날 기록한 값을 대체해요.';

  @override
  String get measureDelete => '치수 삭제';

  @override
  String get measureDeleted => '치수를 삭제했어요';

  @override
  String get measureHistory => '기록';

  @override
  String get measureChartNeedsTwo => '두 번째 측정부터 그래프가 나와요.';

  @override
  String get photoAdd => '사진 추가';

  @override
  String get photoTake => '사진 찍기';

  @override
  String get photoPick => '보관함에서 선택';

  @override
  String get photoPrivacy =>
      '변화 사진은 이 휴대폰에만 남아요. 업로드나 동기화되지 않고, 이 앱의 백업과 내보내기에도 들어가지 않아요.';

  @override
  String get photoEmpty => '아직 변화 사진이 없어요. 몇 주마다 같은 조명과 포즈로 찍어 보세요.';

  @override
  String get photoPoseFront => '앞';

  @override
  String get photoPoseSide => '옆';

  @override
  String get photoPoseBack => '뒤';

  @override
  String get photoPoseNone => '포즈 없음';

  @override
  String get photoPose => '포즈';

  @override
  String get photoNewTitle => '새 변화 사진';

  @override
  String get photoEditTitle => '사진';

  @override
  String get photoCompare => '비교';

  @override
  String get photoCompareNeedsTwo => '비교하려면 서로 다른 두 날의 사진을 추가하세요.';

  @override
  String get photoDelete => '사진 삭제';

  @override
  String get photoDeleteConfirm => '휴대폰에서 이 사진을 삭제할까요? 되돌릴 수 없어요.';

  @override
  String get photoCancel => '취소';

  @override
  String get photoDeleted => '사진을 삭제했어요';

  @override
  String get photoFailed => '사진을 추가하지 못했어요. 휴대폰 설정에서 카메라나 사진 접근을 허용하세요.';

  @override
  String get healthAppleHealth => 'Apple 건강';

  @override
  String get healthConnect => '헬스 커넥트';

  @override
  String healthSync(String store) {
    return '$store 동기화';
  }

  @override
  String get healthUnavailable => '이 기기에서는 사용할 수 없어요.';

  @override
  String get healthNeedsInstall => '사용하려면 헬스 커넥트를 설치하거나 업데이트하세요.';

  @override
  String healthDenied(String store) {
    return '접근이 허용되지 않았어요. $store에서 허용할 수 있어요.';
  }

  @override
  String get wellnessAllow => '수면과 심장 데이터 허용';

  @override
  String get wellnessAllowHint => '수면, HRV, 심박수, 호흡, SpO₂, 체온. 읽기 전용이에요.';

  @override
  String get wellnessDelete => '웰니스 데이터 삭제';

  @override
  String wellnessDeleteHint(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count일 저장됨',
      zero: '저장된 데이터 없음',
    );
    return '$_temp0';
  }

  @override
  String get wellnessDeleteTitle => '웰니스 데이터를 삭제할까요?';

  @override
  String wellnessDeleteBody(String store) {
    return '저장된 모든 수면 기록과 체크인이 이 휴대폰에서 삭제되고, 동기화 중이면 계정에서도 삭제돼요. 운동과 체중은 그대로예요. $store의 데이터도 그대로 남아요.';
  }

  @override
  String hbUse(String store) {
    return '$store 사용';
  }

  @override
  String hbUseSub(String store) {
    return '$store에서 체중을 읽거나 여기에 기록하세요';
  }

  @override
  String hbOffer(String store) {
    return '$store에 저장하는 체중계나 다른 앱을 쓰나요? 거기서 체중, 체지방률, 제지방량을 읽어 올 수 있어요. 데이터는 이 휴대폰에만 남아요.';
  }

  @override
  String hbOn(String store) {
    return '체중, 체지방률, 제지방량은 $store에서 가져오고 이 휴대폰에만 남아요. 여기에 기록한 체중이 그날 값으로 우선해요.';
  }

  @override
  String hbNothing(String store) {
    return '$store에서 가져온 것이 없어요. 거기에 체중이 있다면 Sore Today의 읽기 권한을 확인하세요: 건강 앱에서 프로필, 앱 순서로 들어가세요.';
  }

  @override
  String hbNothingAndroid(String store) {
    return '$store에서 가져온 것이 없어요. 거기에 체중이 있다면 $store의 앱 권한에서 Sore Today의 읽기 권한을 확인하세요.';
  }

  @override
  String hbNothingSub(String store) {
    return '$store에 아직 데이터가 없어요. 여기에 체중을 기록하세요';
  }

  @override
  String hbFailed(String store) {
    return '$store을(를) 열지 못했어요';
  }

  @override
  String hbFrom(String store) {
    return '$store';
  }

  @override
  String hbSheetFromStore(String store) {
    return '$store에서 가져온 체중이에요. 수정이나 삭제는 그곳에서 하세요. 여기에 체중을 저장하면 그날 값을 대신해요.';
  }

  @override
  String hbStop(String store) {
    return '$store에서 읽기 중지';
  }

  @override
  String get hbComposition => '체성분';

  @override
  String get hbBodyFat => '체지방률';

  @override
  String get hbLeanMass => '제지방량';

  @override
  String get hbFatMass => '체지방량';

  @override
  String get hbFatMassHint => '체중 × 체지방률. 둘 다 있는 날만 계산해요.';

  @override
  String hbChangeSince(String change, String day) {
    return '$day부터 $change';
  }

  @override
  String hbNoneRecent(String day) {
    return '$day · 최근 3개월 기록 없음';
  }

  @override
  String get hbReadAll => '전체 다시 읽기';

  @override
  String hbReadingNow(String store) {
    return '$store 읽는 중…';
  }

  @override
  String get hbReadJustNow => '방금 업데이트됨';

  @override
  String get hbReadUnderMinute => '1분 이내에 읽음';

  @override
  String hbReadMinutesAgo(int minutes) {
    return '$minutes분 전에 읽음';
  }

  @override
  String hbReadHoursAgo(int hours) {
    return '$hours시간 전에 읽음';
  }

  @override
  String hbReadOn(String day) {
    return '$day에 읽음';
  }

  @override
  String hbReadNothingNew(String store) {
    return '$store에 새 데이터 없음';
  }

  @override
  String hbReadNew(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '새 측정값 $count개',
    );
    return '$_temp0';
  }

  @override
  String hbReadFailed(String store) {
    return '지금 $store을(를) 읽지 못했어요. 아래로 당겨 다시 시도하세요.';
  }

  @override
  String get hbSumWeight => '체중';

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
    return '비현실적인 값 $count개 제외';
  }

  @override
  String hbSumTitle(String store, String parts) {
    return '$store에서 읽음: $parts';
  }

  @override
  String get remindGroup => '계획과 알림';

  @override
  String get remindWeekPlanHint => '운동하는 날마다 루틴 하나씩';

  @override
  String get remindWorkout => '운동 알림';

  @override
  String get remindWorkoutHint => '계획한 운동을 아직 시작하지 않은 날에';

  @override
  String get remindTime => '알림 시간';

  @override
  String get remindDenied => 'Sore Today 알림이 꺼져 있어요. 시스템 설정에서 허용하세요.';

  @override
  String get remindTitle => '운동할 시간이에요';

  @override
  String get remindBody => '오늘 계획된 운동이 있어요.';

  @override
  String get remindKeepAwake => '화면 켜 두기';

  @override
  String get ciRemindTitle => '아침 체크인';

  @override
  String get ciRemindBody => '오늘 몸 상태는 어때요? 짧은 질문 세 개예요.';

  @override
  String get ciRemindRow => '체크인 알림';

  @override
  String ciRemindAt(String time) {
    return '$time에 알림';
  }

  @override
  String get ciRemindHint => '오늘 체크인을 안 했을 때 한 번만 알려요.';

  @override
  String get ciRemindNeedsCheckIn => '매일 체크인이 켜져 있을 때 알려요.';

  @override
  String get remindKeepAwakeHint => '운동이 열려 있는 동안';

  @override
  String get rtFreeWorkout => '자유 운동';

  @override
  String get rtEmptyWorkoutTitle => '첫 종목을 추가하세요';

  @override
  String get rtEmptyWorkoutBody => '오늘은 하고 싶은 운동을 하세요. 끝나면 루틴으로 저장할 수 있어요.';

  @override
  String get rtReorderExercises => '종목 순서 바꾸기';

  @override
  String get rtReorder => '순서 바꾸기';

  @override
  String get rtReorderHint => '종목을 원하는 위치로 끌어 놓으세요.';

  @override
  String get rtDiscardWorkout => '운동 삭제';

  @override
  String get workoutPause => '운동 일시 정지';

  @override
  String get workoutResumeAction => '운동 재개';

  @override
  String get workoutPaused => '일시 정지됨';

  @override
  String get workoutPausedBody => '운동 시간과 휴식 타이머가 멈춰 있어요.';

  @override
  String get workoutResume => '재개';

  @override
  String get rtDiscardWorkoutTitle => '이 운동을 삭제할까요?';

  @override
  String get rtDiscardWorkoutBody => '이 운동에 기록한 내용이 모두 삭제돼요.';

  @override
  String get rtSaveAsRoutine => '루틴으로 저장';

  @override
  String get rtRoutineSaved => '내 루틴에 저장했어요';

  @override
  String get rtUpdateRoutine => '루틴 업데이트';

  @override
  String get rtUpdateRoutineBody => '루틴과 다르게 운동했어요.';

  @override
  String get rtRoutineUpdated => '루틴을 업데이트했어요';

  @override
  String get rtRoutineName => '루틴 이름';

  @override
  String get rtRoutineNameHint => '예: 상체';

  @override
  String get rtSegmentProgram => '프로그램';

  @override
  String get rtSegmentRoutines => '루틴';

  @override
  String get rtNoRoutinesTitle => '아직 루틴이 없어요';

  @override
  String get rtNoRoutinesBody =>
      '루틴은 반복해서 하는 운동이에요. 종목과 세트로 이루어져요. 직접 만들거나 템플릿으로 시작하세요.';

  @override
  String get rtNewRoutine => '새 루틴';

  @override
  String get rtEditRoutine => '루틴 편집';

  @override
  String get rtRoutineEmptyBody => '이 루틴에 넣을 종목을 추가하세요.';

  @override
  String get rtRoutinesHint => '루틴을 탭하면 볼 수 있어요 · 끌어서 순서 변경';

  @override
  String get rtBrowseTemplates => '기본 제공 루틴';

  @override
  String get rtStart => '시작';

  @override
  String get rtStartWorkout => '운동 시작';

  @override
  String get rtRoutineOptions => '루틴 옵션';

  @override
  String get rtNewFolder => '새 폴더';

  @override
  String get rtFolderName => '폴더 이름';

  @override
  String get rtRenameFolder => '폴더 이름 변경';

  @override
  String get rtRenameFolderAction => '이름 변경';

  @override
  String get rtDeleteFolder => '폴더 삭제';

  @override
  String rtDeleteFolderTitle(String name) {
    return '$name 삭제할까요?';
  }

  @override
  String get rtDeleteFolderBody => '폴더만 삭제되고 안의 루틴은 폴더 밖에 남아요.';

  @override
  String get rtFolderOptions => '폴더 옵션';

  @override
  String get rtNotInFolder => '폴더 없는 루틴';

  @override
  String get rtMoveToFolder => '폴더로 이동';

  @override
  String get rtNoFolder => '폴더 없음';

  @override
  String rtFolderCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '루틴 $count개',
      zero: '비어 있음',
    );
    return '$_temp0';
  }

  @override
  String rtCollapseFolder(String name) {
    return '$name 접기';
  }

  @override
  String rtExpandFolder(String name) {
    return '$name 펼치기';
  }

  @override
  String get rtFoldersHint => '루틴을 탭하면 볼 수 있어요 · 루틴과 폴더를 끌어 순서를 바꾸거나 옮기세요';

  @override
  String get rtDeleteRoutine => '삭제';

  @override
  String rtDeleteRoutineTitle(String name) {
    return '$name 삭제할까요?';
  }

  @override
  String get rtDeleteRoutineBody => '이 루틴으로 한 운동은 기록에 남아요.';

  @override
  String get rtRoutineNotFound => '이 루틴은 이제 없어요.';

  @override
  String rtLastTrained(String date) {
    return '마지막 운동 $date';
  }

  @override
  String get rtAddToRoutines => '내 루틴에 추가';

  @override
  String get rtAddToPrograms => '내 프로그램에 추가';

  @override
  String rtRoutineAdded(String name) {
    return '$name: 내 루틴에 추가했어요';
  }

  @override
  String rtProgramStarted(String name) {
    return '이제 $name 프로그램을 진행해요';
  }

  @override
  String rtDayCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count일',
    );
    return '$_temp0';
  }

  @override
  String get rtStartEmptyWorkout => '빈 운동 시작';

  @override
  String get rtTodayTitle => '운동할 준비 됐나요?';

  @override
  String get rtMyRoutines => '내 루틴';

  @override
  String get rtAllRoutines => '모든 루틴';

  @override
  String get rtWorkoutInProgress => '진행 중인 운동';

  @override
  String get rtOtherWorkout => '다른 운동';

  @override
  String get rtOtherWorkoutBody => '오늘은 다른 운동을 하세요. 프로그램은 지금 위치에 그대로 있어요.';

  @override
  String get rtOpenWorkoutTitle => '진행 중인 운동이 있어요';

  @override
  String rtOpenWorkoutBody(String name) {
    return '$name 운동이 아직 끝나지 않았어요.';
  }

  @override
  String get rtFinishAndStartNew => '끝내고 새로 시작';

  @override
  String get rtContinueWorkout => '운동 계속하기';

  @override
  String get leaveWorkoutTitle => '이 운동에서 나갈까요?';

  @override
  String get leaveWorkoutBody => '끝내거나 삭제할 때까지 계속 진행돼요.';

  @override
  String get keepWorkoutRunning => '운동 계속 진행';

  @override
  String get workoutInProgressResume => '재개';

  @override
  String get workoutPausedBarTitle => '운동 일시 정지됨';

  @override
  String get workoutPausedBarOpen => '열기';

  @override
  String get workoutInProgressBarHint => '진행 중인 운동 열기';

  @override
  String rtPausedBodyPlain(String day) {
    return '위치를 저장했어요. 돌아오면 $day부터 이어져요.';
  }

  @override
  String get editProgramTitle => '프로그램 편집';

  @override
  String get editDayTitle => '운동일 편집';

  @override
  String get editEdit => '편집';

  @override
  String get editClose => '닫기';

  @override
  String get editDone => '완료';

  @override
  String get editAdd => '추가';

  @override
  String get editCreate => '만들기';

  @override
  String get editSaved => '프로그램을 저장했어요';

  @override
  String get editFewer => '줄이기';

  @override
  String get editMore => '늘리기';

  @override
  String get editDragHandle => '끌어서 순서 변경';

  @override
  String get editDuplicate => '복제';

  @override
  String editCopyName(String name) {
    return '$name (사본)';
  }

  @override
  String get editDiscard => '버리기';

  @override
  String get editDiscardTitle => '변경 내용을 버릴까요?';

  @override
  String get editDiscardBody => '여기서 바꾼 내용이 저장되지 않았어요.';

  @override
  String get unsavedTitle => '변경 내용을 저장할까요?';

  @override
  String get unsavedKeepEditing => '계속 편집';

  @override
  String get editCannotSave => '아직 저장할 수 없어요. 프로그램과 운동일의 이름을 확인하세요.';

  @override
  String get editNameRequired => '이름을 입력하세요.';

  @override
  String get editProblemProgramName => '프로그램 이름이 필요해요';

  @override
  String get editProblemDayName => '모든 운동일에 이름이 필요해요';

  @override
  String get editProblemNoDays => '운동일을 하나 이상 추가하세요';

  @override
  String get editDayName => '운동일 이름';

  @override
  String get editExtraSets => '추가 세트 허용';

  @override
  String get editDayHint => '탭하면 세트 보기 · 길게 누르거나 끌어서 순서 변경 · 밀어서 삭제';

  @override
  String get editDayEmptyTitle => '아직 종목이 없어요';

  @override
  String get editDayEmptyBody => '종목을 추가하기 전까지는 휴식일이에요.';

  @override
  String get editAddExercise => '종목 추가';

  @override
  String get editExerciseOptions => '종목 옵션';

  @override
  String get editSets => '세트 편집';

  @override
  String get editReplaceExercise => '종목 바꾸기';

  @override
  String get editSupersetWithNext => '다음 종목과 슈퍼세트로 묶기';

  @override
  String get editLeaveSuperset => '슈퍼세트에서 빼기';

  @override
  String get editSupersetOptions => '슈퍼세트 옵션';

  @override
  String get editSupersetAdd => '슈퍼세트에 종목 추가';

  @override
  String get editSupersetUnlink => '연결 해제';

  @override
  String get editSupersetRemove => '슈퍼세트 해제';

  @override
  String get editSupersetRemoved => '슈퍼세트를 해제했어요.';

  @override
  String get editSupersetHelp => '종목마다 한 세트씩 돌면 한 라운드예요. 그다음 쉬어요.';

  @override
  String get editRounds => '라운드';

  @override
  String get editRoundRest => '라운드마다 휴식';

  @override
  String editRoundNumber(int number) {
    return '라운드 $number';
  }

  @override
  String get editAddRound => '라운드 추가';

  @override
  String get editRemoveRound => '라운드 삭제';

  @override
  String editSupersetRounds(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count라운드',
    );
    return '$_temp0';
  }

  @override
  String editSupersetRest(String rest) {
    return '라운드마다 $rest 휴식';
  }

  @override
  String get editRemoveExercise => '삭제';

  @override
  String editExerciseRemoved(String name) {
    return '$name: 삭제했어요';
  }

  @override
  String get editWarmups => '웜업 세트';

  @override
  String get editAllSets => '모든 세트';

  @override
  String get editAddSet => '세트 추가';

  @override
  String get editRemoveSet => '세트 삭제';

  @override
  String get editRepsHint => '횟수, 예: 8-12';

  @override
  String get editTimeHint => '시간, 예: 30초';

  @override
  String get editTextHint => '목표';

  @override
  String get editRirTooltip => '강도 목표(RIR)';

  @override
  String get editRirNone => 'RIR 없음';

  @override
  String get editRirNoneLong => 'RIR 목표 없음';

  @override
  String get editRirFailure => 'RIR 0 · 실패 지점까지';

  @override
  String get editRestTooltip => '세트 후 휴식';

  @override
  String get editRestNone => '휴식 미설정';

  @override
  String get editIntensityHint => '마지막 본세트 뒤에 추가해요: 드롭세트, 파셜, 마이오렙, 홀드.';

  @override
  String get editFieldTarget => '목표';

  @override
  String get editPercentAdd => '1RM의 %로 무게 설정';

  @override
  String get editPercentField => '1RM의 %';

  @override
  String get editPercentHint => '75-80';

  @override
  String get editPercentMaxOf => '기준 1RM';

  @override
  String get editPercentMaxAnother => '다른 종목';

  @override
  String editPercentMaxKnown(String weight) {
    return '최근 4개월 기준 ≈ $weight';
  }

  @override
  String get editPercentMaxUnknown => '아직 알 수 없음: 최근에 12회 이하로 한 세트가 없어요';

  @override
  String get editPercentMaxBodyweight => '맨몸 종목: 무게를 계산하지 않아요';

  @override
  String get editFieldLoad => '부하';

  @override
  String get editFieldLoadHint => '-25%';

  @override
  String get editFieldRange => '가동 범위';

  @override
  String get editFieldRangeHint => '예: 늘어난 구간 절반';

  @override
  String get editFieldSeconds => '초';

  @override
  String get editFieldPosition => '자세';

  @override
  String get editFieldPositionHint => '예: 늘어난 상태';

  @override
  String get editFieldTechnique => '테크닉';

  @override
  String get editFieldTechniqueHint => '예: 레스트 포즈';

  @override
  String get editNotes => '메모';

  @override
  String get editRestNote => '휴식 설명';

  @override
  String get editRestNoteHint => '예: 2~3분';

  @override
  String get editSlotNote => '이 종목 메모';

  @override
  String get editSlotNoteHint => '이날 이 종목에서 신경 쓸 점';

  @override
  String get editReachTitle => '어느 주에 적용할까요?';

  @override
  String editReachThisWeek(int week) {
    return '$week주차만';
  }

  @override
  String get editReachThisWeekHint => '다른 주는 그대로예요.';

  @override
  String editReachFromThisWeek(int week) {
    return '$week주차부터';
  }

  @override
  String editReachFromThisWeekHint(int week, int last) {
    return '$week~$last주차. 이전 주는 그대로예요.';
  }

  @override
  String get editReachEveryWeek => '매주';

  @override
  String editReachEveryWeekHint(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count주 전체. 이미 운동한 주도 포함해요.',
      one: '프로그램 전체.',
    );
    return '$_temp0';
  }

  @override
  String get editReachCycleNote => '새 사이클은 여기서 정한 대로 한 주씩 프로그램을 반복해요.';

  @override
  String get editProgramName => '프로그램 이름';

  @override
  String get editProgramNameHint => '예: 상체 / 하체';

  @override
  String get editProgramSummary => '요약';

  @override
  String get editProgramSummaryHint => '프로그램을 한두 줄로 소개하세요';

  @override
  String get editProgramDescription => '설명';

  @override
  String get editProgramDescriptionHint => '진행 방법, 무게를 늘리는 방법';

  @override
  String get editDays => '운동일';

  @override
  String editDaysOfWeek(int week) {
    return '$week주차 기준의 운동일이에요. 탭하면 종목이 열려요.';
  }

  @override
  String get editNoDays => '아직 운동일이 없어요. 첫날을 추가하세요.';

  @override
  String get editAddDay => '운동일 추가';

  @override
  String get editDayOptions => '운동일 옵션';

  @override
  String get editDayExercises => '종목 편집';

  @override
  String get editDayKept => '이날은 운동 기록이 있어 삭제할 수 없어요. 휴식일로 바꾸려면 종목을 모두 빼세요.';

  @override
  String get editRemoveDay => '운동일 삭제';

  @override
  String editDayRemoved(String name) {
    return '$name: 삭제했어요';
  }

  @override
  String get editPickWeek => '다른 주 보기';

  @override
  String get editPlanByWeeks => '주차별로 계획';

  @override
  String get editPlanByWeeksBody =>
      '블록, 디로드, 점진적 증량처럼 주마다 달라지는 계획에 써요. 주차가 없으면 루틴 모음이에요.';

  @override
  String get editAddWeeks => '주차 추가';

  @override
  String get editAddWeek => '한 주 추가';

  @override
  String get editWeeksCount => '주차';

  @override
  String get editDaysCount => '운동일';

  @override
  String get editBlockName => '블록 이름';

  @override
  String get editBlockNameHint => '예: 베이스, 디로드';

  @override
  String editWholeBlock(int first, int last) {
    return '블록 전체 이름 변경($first~$last주차)';
  }

  @override
  String get editWeekNote => '이 주의 메모';

  @override
  String get editWeekNoteHint => '이번 주의 초점';

  @override
  String get editRemoveWeek => '주 삭제';

  @override
  String get editWeekLocked =>
      '이번 사이클에서 이미 운동한 주는 자리를 옮길 수 없어요. 그래야 기록이 해당 주에 남아요.';

  @override
  String editWeekDuplicated(int week, int copy) {
    return '$week주차를 $copy주차로 복사했어요';
  }

  @override
  String editWeekRemoved(int week) {
    return '$week주차를 삭제했어요';
  }

  @override
  String get editNoSchedule => '정해진 요일 없음: 운동할 때마다 순서대로 진행해요.';

  @override
  String get editSetSchedule => '요일 정하기';

  @override
  String get editRemoveSchedule => '요일 일정 삭제';

  @override
  String editScheduleDay(String weekday) {
    return '$weekday에 할 운동';
  }

  @override
  String get editReset => '가져온 버전으로 되돌리기';

  @override
  String get editResetTitle => '프로그램을 되돌릴까요?';

  @override
  String get editResetBody =>
      '플랜이 가져왔을 때 상태로 돌아가요. 운동 기록은 그대로예요. 저장하기 전에는 아무것도 바뀌지 않아요.';

  @override
  String get editResetConfirm => '초기화';

  @override
  String get editNewProgram => '새 프로그램';

  @override
  String get dayPlanned => '계획됨';

  @override
  String exerciseCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '종목 $count개',
    );
    return '$_temp0';
  }

  @override
  String aboutMinutes(int minutes) {
    return '약 $minutes분';
  }

  @override
  String restSeconds(int seconds) {
    return '$seconds초';
  }

  @override
  String restMinutes(String minutes) {
    return '$minutes분';
  }

  @override
  String durationMinutes(int minutes) {
    return '$minutes분';
  }

  @override
  String durationHours(int hours, String minutes) {
    return '$hours시간 $minutes분';
  }

  @override
  String get warmupEmptyBar => '빈 바';

  @override
  String get intensityLight => '가볍게';

  @override
  String get intensityModerate => '보통';

  @override
  String get intensityHeavy => '무겁게';

  @override
  String tempoLabel(String tempo) {
    return '템포 $tempo';
  }

  @override
  String get extraSetsAllowed => '추가 세트 허용';

  @override
  String planRest(String rest) {
    return '휴식 $rest';
  }

  @override
  String get viewPlan => '플랜 보기';

  @override
  String pausedSince(String date) {
    return '$date부터';
  }

  @override
  String pausedBody(String unit, String day, int week) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': '사이클 $week',
      'other': '$week주차',
    });
    return '위치를 저장했어요. 돌아오면 $_temp0 $day부터 이어져요.';
  }

  @override
  String pausedBodyDone(String unit) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': '회차',
      'other': '사이클',
    });
    return '이번 $_temp0 완료. 다음을 시작하려면 프로그램을 재개하세요.';
  }

  @override
  String get resumeProgram => '프로그램 재개';

  @override
  String cycleLabel(String unit, int cycle) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': '$cycle회차',
      'other': '사이클 $cycle',
    });
    return '$_temp0';
  }

  @override
  String cycleDoneSummary(String unit, int done, int total) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': '회차를',
      'other': '사이클을',
    });
    return '운동 $total개 중 $done개 완료. 다음 $_temp0 시작하면 프로그램을 다시 진행해요. 이번 것은 기록에 남아요.';
  }

  @override
  String startCycle(String unit, int cycle) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': '$cycle회차',
      'other': '사이클 $cycle',
    });
    return '$_temp0 시작';
  }

  @override
  String lookBack(String unit) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': '회차',
      'other': '사이클',
    });
    return '$_temp0 돌아보기';
  }

  @override
  String get planOfTheDay => '오늘의 계획';

  @override
  String moreExercises(int count) {
    return '+ $count개 더';
  }

  @override
  String get thisWeek => '이번 주';

  @override
  String workoutsOf(int done, int total) {
    return '$done/$total';
  }

  @override
  String dayNumber(int number) {
    return '$number일차';
  }

  @override
  String weekNote(String unit, int week) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': '사이클 $week',
      'other': '$week주차',
    });
    return '$_temp0 메모';
  }

  @override
  String get lastWorkout => '지난 운동';

  @override
  String get dayToday => '오늘';

  @override
  String get dayYesterday => '어제';

  @override
  String daysAgo(int days) {
    return '$days일 전';
  }

  @override
  String programAdded(String program) {
    return '$program: 내 프로그램에 추가했어요';
  }

  @override
  String get obSkipSetup => '설정 건너뛰기';

  @override
  String get obSkip => '건너뛰기';

  @override
  String get obBack => '뒤로';

  @override
  String get obContinue => '계속';

  @override
  String obProgress(int step, int total) {
    return '$total단계 중 $step단계';
  }

  @override
  String get obWelcomeTitle => 'Sore Today에 오신 걸 환영해요';

  @override
  String get obWelcomeBody => '운동에 필요한 모든 것을 한곳에서. 이런 걸 할 수 있어요:';

  @override
  String get obWelcomeProgram => '프로그램 따라 하기';

  @override
  String get obWelcomeProgramHint => '세트, 횟수, 강도까지 주차별로 짜여 있어요.';

  @override
  String get obWelcomeRoutines => '나만의 루틴 만들기';

  @override
  String get obWelcomeRoutinesHint => '마음에 드는 운동을 저장하고 한 번에 시작하세요.';

  @override
  String get obWelcomeSmart => '스마트 운동 받기';

  @override
  String get obWelcomeSmartHint => '지금 있는 헬스장과 회복된 근육에 맞춰 만들어요.';

  @override
  String get obWelcomeProgress => '성장 확인하기';

  @override
  String get obWelcomeProgressHint => '모든 세트와 최고 기록, 강해지는 과정을 볼 수 있어요.';

  @override
  String get obWelcomeStart => '설정 시작하기';

  @override
  String get obWelcomeTime => '1분 정도 걸려요. 나중에 모두 바꿀 수 있어요.';

  @override
  String get obGoalTitle => '가장 큰 목표가 뭔가요?';

  @override
  String get obGoalHint => '알맞은 프로그램과 운동을 추천하는 데 써요.';

  @override
  String get obGoalLoseFat => '체지방 감량';

  @override
  String get obGoalLoseFatHint => '꾸준히 운동하며 근력은 지키고 체지방을 줄여요.';

  @override
  String get obGoalGeneral => '전반적인 체력';

  @override
  String get obGoalGeneralHint => '체력을 기르고 잘 움직이며 건강하게 지내요.';

  @override
  String get obGoalMuscle => '근육 키우기';

  @override
  String get obGoalMuscleHint => '충분한 볼륨으로 근육을 키워요.';

  @override
  String get obGoalStrength => '근력 키우기';

  @override
  String get obGoalStrengthHint => '주요 리프트에서 더 무겁게 들어요.';

  @override
  String get obExpTitle => '웨이트를 얼마나 했나요?';

  @override
  String get obExpHint => '알맞은 수준에서 추천을 시작할 수 있어요.';

  @override
  String get obExpBeginner => '이제 시작';

  @override
  String get obExpBeginnerHint => '1년 미만이거나 오늘이 처음.';

  @override
  String get obExpIntermediate => '어느 정도';

  @override
  String get obExpIntermediateHint => '1~3년 꾸준히 운동.';

  @override
  String get obExpAdvanced => '오래 했음';

  @override
  String get obExpAdvancedHint => '3년 넘게 했고 내 기록을 잘 알아요.';

  @override
  String get obDaysTitle => '일주일에 며칠 운동할 수 있나요?';

  @override
  String get obDaysHint => '현실적으로 고르세요. 완벽한 계획보다 꾸준함이 중요해요.';

  @override
  String obDaysCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '주 $count일',
    );
    return '$_temp0';
  }

  @override
  String get obDays2Hint => '전신, 주 2회';

  @override
  String get obDays3Hint => '시작하기 좋은 기본 구성';

  @override
  String get obDays4Hint => '상체와 하체, 각 2회';

  @override
  String get obDays5Hint => '부위마다 더 많은 시간';

  @override
  String get obDays6Hint => '아주 열심히 하는 분께';

  @override
  String get obPlaceTitle => '어디서 운동하나요?';

  @override
  String get obPlaceHint => '헬스장을 설정하면 그곳에서 할 수 있는 종목만 보여요.';

  @override
  String get obPlaceCommercial => '일반 헬스장';

  @override
  String get obPlaceCommercialHint => '바벨, 머신, 케이블, 덤벨.';

  @override
  String get obPlaceHome => '홈짐';

  @override
  String get obPlaceHomeHint => '덤벨, 벤치, 밴드, 철봉.';

  @override
  String get obPlaceHotel => '호텔이나 여행지';

  @override
  String get obPlaceHotelHint => '덤벨과 벤치가 있는 작은 헬스장.';

  @override
  String get obPlaceBodyweight => '맨몸만';

  @override
  String get obPlaceBodyweightHint => '기구 없음.';

  @override
  String get obPlaceFooter => '기구는 설정 → 헬스장에서 언제든 바꿀 수 있어요.';

  @override
  String get obGymNameCommercial => '내 헬스장';

  @override
  String get obGymNameHome => '홈짐';

  @override
  String get obGymNameHotel => '호텔 헬스장';

  @override
  String get obGymNameBodyweight => '맨몸';

  @override
  String get obHistoryTitle => '이전 기록 가져오기';

  @override
  String get obHistoryHint => '다른 앱을 쓰셨나요? 운동 기록을 가져오면 최고 기록과 성장이 그대로 이어져요.';

  @override
  String get srcHevyHow =>
      'Hevy에서 Profile → Settings → Export & Import Data → Export Workouts로 가서 CSV 파일을 파일 앱에 저장하세요.';

  @override
  String get srcStrongHow =>
      'Strong에서 Profile → Settings → Export Strong Data로 가서 CSV 파일을 파일 앱에 저장하세요.';

  @override
  String get srcFitNotesHow =>
      'FitNotes에서 Settings → Spreadsheet Export로 가서 운동을 CSV로 내보낸 다음 파일 앱에 저장하세요.';

  @override
  String get srcFitbodHow =>
      'Fitbod에서 Settings → Export Workout Data로 가서 CSV 파일을 파일 앱에 저장하세요.';

  @override
  String get srcSoreToday => 'SoreToday(이전 앱)';

  @override
  String get srcSoreTodayHow =>
      '이전 SoreToday 앱에서 Settings → Export progress로 가서 파일을 저장하세요. 프로그램, 운동 기록, 메모를 가져와요.';

  @override
  String get srcSoreTodayCsvHow =>
      'Sore Today에서 설정 → CSV 내보내기로 가서 파일을 저장하세요. workouts.csv를 선택하세요(.zip으로 받았다면 먼저 압축을 푸세요).';

  @override
  String get srcChooseFile => '내보낸 파일 선택';

  @override
  String get srcFresh => '새로 시작할게요';

  @override
  String get srcFreshHint => '가져올 것 없음. 첫 운동부터 기록이 시작돼요.';

  @override
  String srcImportedTitle(String app) {
    return '$app에서 가져왔어요';
  }

  @override
  String srcImportedWorkouts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '운동 $count회',
    );
    return '$_temp0';
  }

  @override
  String srcImportedExercises(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '새 종목 $count개',
    );
    return '$_temp0';
  }

  @override
  String srcImportedSets(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count세트',
    );
    return '$_temp0';
  }

  @override
  String get srcScreenTitle => '다른 앱에서 가져오기';

  @override
  String get srcScreenHint => '운동 기록이 있는 앱을 고르세요. 내용을 확인하기 전에는 아무것도 저장되지 않아요.';

  @override
  String get obStartTitle => '어떻게 시작할까요?';

  @override
  String get obStartHint => '하나를 고르세요. 나머지도 오늘 화면에서 바로 쓸 수 있어요.';

  @override
  String get obStartProgram => '기본 제공 프로그램 따라 하기';

  @override
  String get obStartProgramHint => '검증된 플랜을 고르면 매일 할 운동을 알려 줘요.';

  @override
  String get obStartSmart => '스마트 운동 받기';

  @override
  String get obStartSmartHint => '헬스장, 목표, 회복 상태에 맞춰 매일 새 운동을 만들어요.';

  @override
  String get obStartRoutine => '직접 루틴 만들기';

  @override
  String get obStartRoutineHint => '종목을 골라 루틴으로 저장하세요.';

  @override
  String get obStartWorkout => '바로 운동 시작';

  @override
  String get obStartWorkoutHint => '빈 상태로 시작해 하면서 종목을 추가하세요.';

  @override
  String get todayMorning => '좋은 아침이에요';

  @override
  String get todayAfternoon => '안녕하세요';

  @override
  String get todayEvening => '좋은 저녁이에요';

  @override
  String get todayStatusNew => '첫 운동을 시작해 봐요.';

  @override
  String get todayStatusDone => '오늘 수고했어요. 푹 쉬세요.';

  @override
  String get todayStartTitle => '운동 시작하기';

  @override
  String get todayStartBody => '빈 상태로 시작해 하면서 종목을 추가하거나, 아래 내 루틴으로 시작하세요.';

  @override
  String get gsTitle => '시작하기';

  @override
  String gsProgress(int done, int total) {
    return '$total개 중 $done개 완료';
  }

  @override
  String get gsHide => '숨기기';

  @override
  String get gsGym => '헬스장 설정';

  @override
  String get gsGymHint => '그곳에서 할 수 있는 종목만 보세요.';

  @override
  String get gsPlan => '프로그램 고르기 또는 루틴 만들기';

  @override
  String get gsPlanHint => '한 번에 시작할 수 있는 플랜을 준비하세요.';

  @override
  String get gsImport => '이전 기록 가져오기';

  @override
  String get gsImportHint => 'Hevy, Strong, FitNotes, Fitbod, SoreToday에서.';

  @override
  String get gsWorkout => '첫 운동 기록하기';

  @override
  String get gsWorkoutHint => '지금 시작하고 하면서 종목을 추가하세요.';

  @override
  String get gsDone => '완료';

  @override
  String get rtEmptyTitle => '루틴이 뭔가요?';

  @override
  String get rtEmptyBody => '저장해 두는 운동이에요. 종목과 세트가 준비돼 있어 한 번에 시작할 수 있어요.';

  @override
  String get rtCreateRoutine => '루틴 만들기';

  @override
  String get settingsSetupAgain => '설정 다시 하기';

  @override
  String get settingsSetupAgainHint => '처음 시작할 때처럼 목표, 헬스장, 이전 기록을 설정해요.';

  @override
  String get dayNotFound => '이날은 프로그램에 없어요.';

  @override
  String get restDayBody => '휴식일이에요. 할 운동은 없어요. 회복도 계획의 일부예요.';

  @override
  String finishedOn(String date) {
    return '$date 완료';
  }

  @override
  String startedOn(String date) {
    return '$date 시작';
  }

  @override
  String setsLoggedTotal(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count세트 기록함',
    );
    return '$_temp0';
  }

  @override
  String get viewInHistory => '기록에서 보기';

  @override
  String setsLogged(int logged, int planned) {
    return '$logged/$planned세트';
  }

  @override
  String supersetLabel(String group) {
    return '슈퍼세트 $group';
  }

  @override
  String get workingSets => '본세트';

  @override
  String get intensitySets => '고강도 세트';

  @override
  String get trainThisNext => '다음에 이날 운동하기';

  @override
  String get resumeToTrainTitle => '프로그램이 일시 정지됐어요';

  @override
  String get resumeToTrainBody => '이 운동을 시작하면 프로그램이 재개돼요.';

  @override
  String get resumeAndStart => '재개하고 시작';

  @override
  String get actionCancel => '취소';

  @override
  String get aboutProgram => '프로그램 정보';

  @override
  String get aboutRoutines => '루틴 정보';

  @override
  String programVersion(String version) {
    return 'v$version';
  }

  @override
  String cycleProgress(String unit) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': '회차',
      'other': '사이클',
    });
    return '$_temp0 진행 상황';
  }

  @override
  String get intensityTechniques => '고강도 테크닉';

  @override
  String get weeklySchedule => '주간 일정';

  @override
  String weeksTitle(String unit) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': '사이클',
      'other': '주차',
    });
    return '$_temp0';
  }

  @override
  String get currentWeek => '현재';

  @override
  String get manageProgram => '프로그램 관리';

  @override
  String get pauseProgram => '프로그램 일시 정지';

  @override
  String get pauseProgramHint => '쉬거나 프로그램 밖에서 운동할 때 쓰세요. 위치는 저장돼요.';

  @override
  String get resumeProgramHint => '멈춘 곳부터 이어서 진행해요.';

  @override
  String startCycleHint(String unit) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': '사이클 1',
      'other': '1주차',
    });
    String _temp1 = intl.Intl.selectLogic(unit, {
      'cycle': '회차는',
      'other': '사이클은',
    });
    return '$_temp0부터 프로그램을 다시 진행해요. 이번 $_temp1 기록에 남아요.';
  }

  @override
  String restartCycle(String unit, int cycle) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': '$cycle회차',
      'other': '사이클 $cycle',
    });
    return '$_temp0 다시 시작';
  }

  @override
  String restartCycleHint(String unit, int count) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': '회차',
      'other': '사이클',
    });
    String _temp1 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '이번 $_temp0의 운동 $count개를 삭제하고 처음부터 다시 시작해요.',
    );
    return '$_temp1';
  }

  @override
  String restartCycleNothing(String unit) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': '회차',
      'other': '사이클',
    });
    return '이번 $_temp0에는 아직 기록이 없어요.';
  }

  @override
  String get programLibrary => '프로그램';

  @override
  String get programLibraryHint => '다른 프로그램으로 바꾸거나 가져오세요.';

  @override
  String nextCycleTitle(String unit, int cycle) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': '$cycle회차',
      'other': '사이클 $cycle',
    });
    return '$_temp0 시작할까요?';
  }

  @override
  String nextCycleBody(String unit, int cycle) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': '사이클 1',
      'other': '1주차',
    });
    String _temp1 = intl.Intl.selectLogic(unit, {
      'cycle': '$cycle회차',
      'other': '사이클 $cycle',
    });
    return '프로그램이 $_temp0부터 다시 시작돼요. $_temp1에 기록한 내용은 모두 기록에 남아요.';
  }

  @override
  String get nextCycleConfirm => '시작';

  @override
  String restartCycleTitle(String unit, int cycle) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': '$cycle회차',
      'other': '사이클 $cycle',
    });
    return '$_temp0 다시 시작할까요?';
  }

  @override
  String restartCycleBody(String unit, int count) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': '회차',
      'other': '사이클',
    });
    String _temp1 = intl.Intl.selectLogic(unit, {
      'cycle': '회차와',
      'other': '사이클과',
    });
    String _temp2 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '이번 $_temp0의 운동 $count개와 기록한 모든 세트가 삭제돼요. 다른 $_temp1 메모는 그대로예요. 되돌릴 수 없어요.',
    );
    return '$_temp2';
  }

  @override
  String get restartCycleConfirm => '삭제하고 다시 시작';

  @override
  String get noProgramTitle => '아직 프로그램이 없어요';

  @override
  String get noProgramBody =>
      '프로그램은 어느 날에 어떤 종목을 몇 세트, 어떤 강도로 할지 주차별로 계획해요. 기본 제공 프로그램을 고르면 매일 할 운동을 알려 줘요.';

  @override
  String get noProgramBrowse => '프로그램 둘러보기';

  @override
  String get importProgram => '파일에서 가져오기';

  @override
  String get libraryEmpty =>
      '아직 이 기기에 프로그램이 없어요. 프로그램 파일이나 SoreToday 내보내기 파일을 가져오세요.';

  @override
  String get importNotAProgram => '프로그램 파일도 SoreToday 내보내기 파일도 아니에요.';

  @override
  String get programActive => '진행 중';

  @override
  String get programOptions => '프로그램 옵션';

  @override
  String get useProgram => '이 프로그램 사용';

  @override
  String get deleteProgram => '프로그램 삭제';

  @override
  String switchProgramTitle(String program) {
    return '$program 프로그램으로 바꿀까요?';
  }

  @override
  String switchProgramBody(String current) {
    return '$current의 사이클과 기록은 그대로 남아서 언제든 다시 돌아올 수 있어요.';
  }

  @override
  String get switchProgramBodyFirst => '이제 이 프로그램을 진행하게 돼요.';

  @override
  String get switchProgramConfirm => '바꾸기';

  @override
  String deleteProgramTitle(String program) {
    return '$program 삭제할까요?';
  }

  @override
  String get deleteProgramBody => '이 기기에서 프로그램이 삭제돼요.';

  @override
  String deleteProgramBodyLogged(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '프로그램과 플랜에서 바꾼 내용이 삭제돼요. 이 프로그램으로 한 운동 $count개는 기록에 남아요.',
    );
    return '$_temp0';
  }

  @override
  String get deleteProgramConfirm => '삭제';

  @override
  String weekCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count주',
    );
    return '$_temp0';
  }

  @override
  String cycleCount(int count, int days) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$days일 사이클 $count개',
    );
    return '$_temp0';
  }

  @override
  String trainingDayCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '운동일 $count일',
    );
    return '$_temp0';
  }

  @override
  String trainingDayRange(int fewest, int most) {
    return '운동일 $fewest~$most일';
  }

  @override
  String workoutCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '운동 $count회',
    );
    return '$_temp0';
  }

  @override
  String runPosition(int cycle, int week, int weeks) {
    return '사이클 $cycle · $weeks주 중 $week주차';
  }

  @override
  String weekTitle(int week) {
    return '$week주차';
  }

  @override
  String get programPaused => '프로그램 일시 정지됨';

  @override
  String get restDay => '휴식일';

  @override
  String get startWorkout => '운동 시작';

  @override
  String get continueWorkout => '운동 계속하기';

  @override
  String get openWorkout => '운동 열기';

  @override
  String get upNext => '다음 순서';

  @override
  String get dayDone => '완료';

  @override
  String get dayInProgress => '진행 중';

  @override
  String cycleDoneTitle(String unit) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': '회차',
      'other': '사이클',
    });
    return '$_temp0 완료';
  }

  @override
  String get importing => '가져오는 중…';

  @override
  String get importNotAnExport => 'SoreToday 내보내기 파일이 아니에요.';

  @override
  String get importFailed => '가져오지 못했어요. 바뀐 것은 없어요.';

  @override
  String importDone(String program, int workouts, int sets, int notes) {
    return '$program 가져옴: 운동 $workouts회, $sets세트, 메모 $notes개';
  }

  @override
  String get loadFailed => '데이터를 불러오는 중 문제가 생겼어요.';

  @override
  String get retry => '다시 시도';

  @override
  String get plateChangeSettings => '바와 원판 변경';

  @override
  String get settingsDataResultRoutines => '루틴';

  @override
  String get settingsDataResultGyms => '헬스장';

  @override
  String warmupCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '웜업 $count세트',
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
      other: '$count세트',
    );
    return '$_temp0';
  }

  @override
  String rirTarget(String rir) {
    return 'RIR $rir';
  }

  @override
  String get setTypeWarmup => '웜업';

  @override
  String get setTypeDrop => '드롭세트';

  @override
  String get setTypePartial => '파셜';

  @override
  String get setTypeHold => '홀드';

  @override
  String get setTypeMyoRep => '마이오렙';

  @override
  String get setTypeExtension => '추가 세트';

  @override
  String ruleTipUp(String step, int reps) {
    return '+$step: 모든 세트 $reps회 달성';
  }

  @override
  String ruleTipDoubleUp(String step, int reps) {
    return '+$step: 마지막 세트 $reps회';
  }

  @override
  String get ruleTipClimb => '같은 무게로 1회 더';

  @override
  String ruleTipHold(int misses, int limit) {
    return '횟수 미달, 한 번 더($misses/$limit)';
  }

  @override
  String ruleTipReset(int misses) {
    String _temp0 = intl.Intl.pluralLogic(
      misses,
      locale: localeName,
      other: '$misses번 연속 미달',
      one: '횟수 미달',
    );
    return '−10 %로 리셋: $_temp0';
  }

  @override
  String ruleTipRepsUp(int reps) {
    return '+1회: 모든 세트 $reps회 달성';
  }

  @override
  String ruleTipRepsHold(int reps) {
    return '한 번 더, 모든 세트 $reps회까지';
  }

  @override
  String ruleTipTimeUp(int seconds) {
    return '+$seconds초: 모든 세트 버팀';
  }

  @override
  String get ruleTipTimeHold => '시간이 모자란 세트가 있어 한 번 더';

  @override
  String ruleTipTimeReset(int misses) {
    return '−10 %로 리셋: $misses번 연속 시간 미달';
  }

  @override
  String ruleRepsTarget(int reps) {
    return '$reps회';
  }

  @override
  String get ruleLabel => '점진적 증량';

  @override
  String get ruleSheetTitle => '증량 규칙';

  @override
  String get ruleRoutineHint => '여기 있는 모든 종목에 적용돼요. 종목마다 따로 정할 수도 있어요.';

  @override
  String get ruleNone => '기본 추천';

  @override
  String get ruleNoneHelp =>
      '세트마다 추천: SoreToday처럼 최고 세트를 바탕으로 다음 무게와 횟수를 알려 줘요.';

  @override
  String get ruleLinear => '선형';

  @override
  String get ruleLinearHelp => '모든 세트가 목표를 달성하면 다음에 한 단계 무겁게.';

  @override
  String get ruleDouble => '더블 프로그레션';

  @override
  String get ruleDoubleHelp => '횟수 범위의 끝까지 올린 다음, 무게를 늘리고 아래부터 다시 시작해요.';

  @override
  String get ruleGreyskull => 'Greyskull LP';

  @override
  String get ruleGreyskullHelp =>
      '마지막 세트는 최대한 많이. 10회 이상이면 두 단계 증량, 실패하면 −10 %.';

  @override
  String get ruleTime => '시간 늘리기';

  @override
  String get ruleTimeHelp => '모든 세트를 끝까지 버티면 다음에 5초 더.';

  @override
  String ruleInheritRoutine(String rule) {
    return '루틴과 동일: $rule';
  }

  @override
  String ruleInheritDay(String rule) {
    return '운동일과 동일: $rule';
  }

  @override
  String get ruleInheritHelp => '모든 종목에 정한 규칙을 따라요.';

  @override
  String get ormTitle => '추정 1RM';

  @override
  String ormFrom(String weight, int reps, String date) {
    return '$weight × $reps 기준 · $date';
  }

  @override
  String get ormNone => '아직 12회 이하 세트가 없어요.';

  @override
  String get ormCap => '12회를 넘으면 추정하지 않아요.';

  @override
  String get ormCalculator => '계산기';

  @override
  String ormWeight(String unit) {
    return '무게($unit)';
  }

  @override
  String get ormReps => '횟수';

  @override
  String ormResult(String weight) {
    return '1RM ≈ $weight';
  }

  @override
  String get ormTable => '1~12회별 무게';

  @override
  String ormRepsShort(int reps) {
    return '$reps×';
  }

  @override
  String get tipApply => '추천값 사용';

  @override
  String tipWarmup(int percent) {
    return '본세트 무게의 $percent%';
  }

  @override
  String get tipWarmupHistory => '지난번 웜업';

  @override
  String get tipWarmupHistoryScaled => '지난 웜업을 오늘에 맞춰 조정';

  @override
  String get tipWarmupAdjusted => '내 웜업에 맞춤';

  @override
  String get tipHistoryIncrease => '지난번 최대 횟수 달성';

  @override
  String get tipHistoryDecrease => '지난번 범위 미달';

  @override
  String tipAimHigher(int reps) {
    String _temp0 = intl.Intl.pluralLogic(
      reps,
      locale: localeName,
      other: '$reps회보다 많이',
    );
    return '$_temp0';
  }

  @override
  String get tipSynced => '모든 세트 동일';

  @override
  String get tipSessionIncrease => '지난 세트가 가벼웠음';

  @override
  String get tipSessionTopHit => '지난 세트가 상한 달성';

  @override
  String get tipSessionCarry => '지난 세트와 동일';

  @override
  String get tipSessionDecrease => '지난 세트 미달';

  @override
  String get tipWarmupIncrease => '오늘 웜업이 좋음';

  @override
  String get tipWarmupDecrease => '오늘 웜업이 가벼움';

  @override
  String get tipWarmupBased => '오늘 웜업 기준';

  @override
  String tipDeload(int percent) {
    return '디로드, 평소의 $percent%';
  }

  @override
  String get tipReadinessHold => '컨디션에 맞춰 유지';

  @override
  String get tipReadinessLighter => '오늘은 가볍게';

  @override
  String tipPercent(String percent, String max) {
    return '최대 $max의 $percent%';
  }

  @override
  String percentShare(String percent) {
    return '$percent%';
  }

  @override
  String percentOfMax(String percent) {
    return '1RM의 $percent%';
  }

  @override
  String percentOfExercise(String percent, String exercise) {
    return '$exercise의 $percent%';
  }

  @override
  String get tipAfterBreak => '쉬었다가 복귀';

  @override
  String tipDerived(int percent) {
    return '본세트의 $percent%';
  }

  @override
  String get tipDerivedSame => '본세트와 동일';

  @override
  String tipDeloadBanner(String rir) {
    return '디로드 · RIR $rir 이상. 오늘은 가볍게 하세요.';
  }

  @override
  String tipBreakBanner(int days) {
    return '마지막 운동 후 $days일 지났어요. 아직 무게를 늘리지 마세요.';
  }

  @override
  String get tipReferenceUse => '새 기준으로 사용';

  @override
  String get tipReferenceUndo => '새 기준 · 되돌리기';

  @override
  String get tipReferenceTitle => '오늘을 새 기준으로 쓸까요?';

  @override
  String tipReferenceBody(String exercise) {
    return '$exercise 추천은 오늘 운동부터 계산해요. 이전 결과는 기록에 남아요.';
  }

  @override
  String get tipReferenceConfirm => '사용';

  @override
  String get weeklyProgressTitle => '지난주와 비교';

  @override
  String weeklyProgressBody(
    int previousWeek,
    String previousWeight,
    int week,
    String weight,
    String change,
  ) {
    return '마지막 본세트, 같은 운동일:\n$previousWeek주차: $previousWeight\n$week주차: $weight\n변화: $change';
  }

  @override
  String get refTitle => '성장 기준';

  @override
  String get refAll => '추천과 빈 세트에 표시되는 값에 모든 운동을 반영해요.';

  @override
  String refFrom(String date) {
    return '$date 운동부터 반영해요. 이전 운동은 추천과 빈 세트에 표시되는 값에서 빠지지만 기록에는 남아요.';
  }

  @override
  String get refClear => '모두 반영';

  @override
  String get refMove => '변경';

  @override
  String get refChoose => '운동 선택';

  @override
  String get refPickTitle => '어느 운동부터 반영할까요?';

  @override
  String get refPickHint => '이 운동부터 이후 운동만 반영하고 이전 운동은 제외해요.';

  @override
  String get plateButton => '원판';

  @override
  String get plateTitle => '원판';

  @override
  String get plateEzBar => 'EZ바';

  @override
  String get plateSmithBar => '스미스머신 바';

  @override
  String get plateTrapBar => '트랩바';

  @override
  String get plateNoBar => '바 없음';

  @override
  String plateSum(String bar, String side) {
    return '$bar + 한쪽 $side';
  }

  @override
  String get platePerSide => '한쪽';

  @override
  String get platePerSideDumbbell => '덤벨 한쪽';

  @override
  String get plateNone => '원판 없이 바만.';

  @override
  String plateCount(int count, String plate) {
    return '$count × $plate';
  }

  @override
  String plateNotExact(String weight) {
    return '내 원판으로는 $weight을(를) 맞출 수 없어요.';
  }

  @override
  String plateUnderBar(String weight) {
    return '$weight은(는) 빈 바보다 가벼워요.';
  }

  @override
  String plateUse(String weight) {
    return '$weight 사용';
  }

  @override
  String workoutProgress(int done, int total) {
    return '$total세트 중 $done세트';
  }

  @override
  String get workoutMenu => '운동 메뉴';

  @override
  String get workoutEmpty => '이 운동에는 계획된 것이 없어요.';

  @override
  String get workoutGone => '이 운동은 이제 없어요.';

  @override
  String get resetWorkout => '운동 초기화';

  @override
  String get resetWorkoutTitle => '이 운동을 처음부터 다시 할까요?';

  @override
  String get resetWorkoutBody => '기록하거나 건너뛰거나 바꾼 내용이 모두 삭제돼요.';

  @override
  String get summaryTitle => '요약';

  @override
  String get summaryDuration => '시간';

  @override
  String get summaryVolume => '볼륨';

  @override
  String get summaryExercises => '종목';

  @override
  String get summarySets => '세트';

  @override
  String summaryRecords(String names) {
    return '새 최고 기록: $names';
  }

  @override
  String get sheetCancel => '취소';

  @override
  String get sheetSave => '저장';

  @override
  String get sheetDone => '완료';

  @override
  String setsDone(int done, int total) {
    return '$done/$total';
  }

  @override
  String get badgeAlternative => '대체';

  @override
  String badgeSuperset(int position, int total) {
    return 'SS $position/$total';
  }

  @override
  String get badgeSkipped => '건너뜀';

  @override
  String get badgeCompleted => '완료됨';

  @override
  String get supersetGroupLabel => '슈퍼세트';

  @override
  String supersetWithRest(String rest) {
    return '슈퍼세트 · 라운드 후 $rest 휴식';
  }

  @override
  String get exerciseMenu => '종목 메뉴';

  @override
  String get actionSwap => '바꾸기';

  @override
  String get actionEquipmentTaken => '기구 사용 중';

  @override
  String takenTitle(String equipment) {
    return '$equipment 사용 중';
  }

  @override
  String takenSetsToDo(String name, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$name · $count세트 남음',
    );
    return '$_temp0';
  }

  @override
  String get takenLater => '이 운동에서 나중에';

  @override
  String takenDoFirst(String name) {
    return '$name 먼저 하기';
  }

  @override
  String takenThenBack(String name) {
    return '그다음 $name';
  }

  @override
  String get takenInstead => '지금 다른 종목 하기';

  @override
  String takenLastTime(String set) {
    return '지난번 $set';
  }

  @override
  String get takenNotDone => '아직 안 해 봄';

  @override
  String get takenSwapped => '이번 운동에서만 바꿨어요';

  @override
  String takenMoved(String name, String first) {
    return '$first 다음에 $name 순서예요';
  }

  @override
  String get actionLogging => '세트 기록 방식';

  @override
  String get actionEditSets => '세트 편집';

  @override
  String get editScopeTitle => '변경 적용 범위';

  @override
  String get editScopeToday => '오늘만';

  @override
  String get editScopeRoutine => '오늘과 루틴';

  @override
  String get editScopeProgram => '오늘과 프로그램의 이후 운동';

  @override
  String get editScopeProgramDetail =>
      '이후 주차는 계획된 세트를 유지해요. RIR 목표를 바꾸면 각 주차에서도 같은 만큼 바뀌고, 다른 변경은 오늘과 계획이 같은 주차에만 적용돼요.';

  @override
  String get actionAddNote => '메모 추가';

  @override
  String get actionVideo => '영상';

  @override
  String get actionExerciseHistory => '기록';

  @override
  String get actionSkip => '건너뛰기';

  @override
  String get skipExercise => '종목 건너뛰기';

  @override
  String get actionUnskip => '다시 하기';

  @override
  String get actionCompleteExercise => '종목 완료';

  @override
  String get actionReopenExercise => '종목 다시 열기';

  @override
  String get actionResetExercise => '초기화';

  @override
  String get resetExerciseTitle => '이 종목을 초기화할까요?';

  @override
  String get resetExerciseBody => '이 운동에서 기록한 세트가 삭제돼요.';

  @override
  String get actionRemoveFromWorkout => '운동에서 빼기';

  @override
  String removeExerciseTitle(String name) {
    return '$name 뺄까요?';
  }

  @override
  String removeExerciseBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '기록한 세트 $count개가 삭제돼요. 프로그램에는 이 종목이 남아요.',
    );
    return '$_temp0';
  }

  @override
  String get sectionWarmup => '웜업';

  @override
  String get sectionWorking => '본세트';

  @override
  String get addSet => '세트 추가';

  @override
  String get removeSet => '세트 삭제';

  @override
  String get removeSetSwipe => '삭제';

  @override
  String get duplicateSetSwipe => '복제';

  @override
  String get setRemoved => '세트를 삭제했어요';

  @override
  String get nextExercise => '다음 종목';

  @override
  String startRest(String time) {
    return '휴식 $time';
  }

  @override
  String restTaken(String time) {
    return '$time 휴식함';
  }

  @override
  String secondsShort(int seconds) {
    return '$seconds초';
  }

  @override
  String minutesShort(int minutes) {
    return '$minutes분';
  }

  @override
  String minutesClock(String time) {
    return '$time';
  }

  @override
  String hoursMinutesShort(int hours, String minutes) {
    return '$hours시간 $minutes분';
  }

  @override
  String weightChangeHint(String change) {
    return '무게 $change';
  }

  @override
  String holdSecondsIn(int seconds, String position) {
    return '$seconds초 홀드, $position';
  }

  @override
  String tempoHint(String tempo) {
    return '템포 $tempo';
  }

  @override
  String get effortLight => '가볍게';

  @override
  String get effortModerate => '보통';

  @override
  String get effortHeavy => '무겁게';

  @override
  String get romPartialStretched => '늘어난 구간 파셜';

  @override
  String get romPartialShortened => '수축 구간 파셜';

  @override
  String get romFull => '전체 가동 범위';

  @override
  String get positionStretched => '늘어난 상태';

  @override
  String get positionContracted => '수축 상태';

  @override
  String get notesPill => '메모';

  @override
  String notesCount(int count) {
    return '메모 · $count';
  }

  @override
  String get notesTitle => '메모';

  @override
  String get notesEmpty => '아직 이 종목의 메모가 없어요.';

  @override
  String notePosition(int cycle, int week) {
    return '사이클 $cycle, $week주차';
  }

  @override
  String get noteEdited => '수정됨';

  @override
  String get editNote => '메모 편집';

  @override
  String get deleteNote => '메모 삭제';

  @override
  String get deleteNoteTitle => '이 메모를 삭제할까요?';

  @override
  String get deleteNoteBody => '되돌릴 수 없어요.';

  @override
  String get noteHint => '느낀 점, 기억해 둘 머신 설정…';

  @override
  String get alternativesPill => '대체 종목';

  @override
  String get alternativesTitle => '종목 바꾸기';

  @override
  String alternativesFor(String name) {
    return '$name 대신';
  }

  @override
  String get alternativeCurrent => '현재';

  @override
  String get alternativeOriginal => '프로그램';

  @override
  String get alternativesEmpty => '이 종목은 플랜에 대체 종목이 없어요.';

  @override
  String get swapThisWorkout => '이번 운동만';

  @override
  String get swapFromNowOn => '앞으로 계속';

  @override
  String get customExercise => '직접 만든 종목';

  @override
  String get inputWeight => '무게';

  @override
  String get restKindSet => '휴식';

  @override
  String get restKindWarmup => '웜업 휴식';

  @override
  String get restAlertsTitle => '휴식 타이머 알림';

  @override
  String get restAlertsBody => '앱이 백그라운드에 있어도 휴식이 끝나면 알림을 받아요.';

  @override
  String get restAlertsLater => '나중에';

  @override
  String get restAlertsAllow => '켜기';

  @override
  String get restKindSuperset => '슈퍼세트 휴식';

  @override
  String get restShorter => '−15초';

  @override
  String get restLonger => '+15초';

  @override
  String get restSkip => '건너뛰기';

  @override
  String get restMinimise => '타이머 줄이기';

  @override
  String get restExpand => '타이머 보기';

  @override
  String get restOverTitle => '휴식 끝';

  @override
  String get restRunningTitle => '휴식 중';

  @override
  String get restRunningBody => '휴식이 끝나면 타이머가 소리를 내요.';

  @override
  String get restOverBody => '다음 세트를 할 시간이에요.';

  @override
  String restOverBodyFor(String name) {
    return '다음 세트: $name';
  }

  @override
  String get finishWorkout => '운동 끝내기';

  @override
  String get workoutFinished => '운동을 마쳤어요';

  @override
  String get reopenWorkout => '다시 열기';

  @override
  String get workoutEdit => '편집';

  @override
  String get workoutEditing => '편집 중';

  @override
  String get workoutEditDone => '완료';

  @override
  String get workoutTimesAction => '날짜와 시간';

  @override
  String get workoutTimesTitle => '날짜와 운동 시간';

  @override
  String get workoutTimesHint => '세트도 운동과 함께 옮겨져요. 기록, 최고 기록, 추천에 새 날짜가 반영돼요.';

  @override
  String get workoutTimesDay => '날짜';

  @override
  String get workoutTimesStart => '시작 시각';

  @override
  String get workoutTimesDuration => '운동 시간';

  @override
  String get workoutTimesShorter => '5분 줄이기';

  @override
  String get workoutTimesLonger => '5분 늘리기';

  @override
  String workoutTimesMinutes(int minutes) {
    return '$minutes분';
  }

  @override
  String get freeWorkout => '운동';

  @override
  String get columnSet => '세트';

  @override
  String get columnTarget => '목표';

  @override
  String get columnLastTime => '지난번';

  @override
  String get columnPlan => '목표 · 지난번';

  @override
  String get columnWeight => 'kg';

  @override
  String get columnWeightText => '부하';

  @override
  String columnAddedWeight(String unit) {
    return '+$unit';
  }

  @override
  String get bodyweightLoad => '맨몸';

  @override
  String bodyweightPlus(String load) {
    return '맨몸 +$load';
  }

  @override
  String get columnReps => '횟수';

  @override
  String get columnSeconds => '초';

  @override
  String get columnRir => 'RIR';

  @override
  String lastTime(String date) {
    return '지난번 · $date';
  }

  @override
  String lastTimeAt(String date, int week) {
    return '지난번 · $date · $week주차';
  }

  @override
  String get firstTime => '처음 하는 종목';

  @override
  String previousSet(String value) {
    return '지난번 $value';
  }

  @override
  String restLabel(String rest) {
    return '휴식 $rest';
  }

  @override
  String yourNote(String date) {
    return '내 메모 · $date';
  }

  @override
  String get outsidePlan => '플랜 외';

  @override
  String get logSet => '세트 기록';

  @override
  String get unlogSet => '세트 기록 취소';

  @override
  String holdSeconds(int seconds) {
    return '$seconds초 홀드';
  }

  @override
  String get unknownExercise => '알 수 없는 종목';

  @override
  String get extRowTitle => '다른 앱에서 가져오기';

  @override
  String get extRowHint =>
      'Hevy, Strong, FitNotes, Fitbod, Sore Today CSV 또는 이전 SoreToday 앱';

  @override
  String extPreviewTitle(String app) {
    return '$app에서 가져오기';
  }

  @override
  String extPreviewIntro(String app) {
    return '아직 저장되지 않았어요. 내용을 확인한 다음 가져오세요. 운동은 프로그램과 별개로, $app의 이름 그대로 들어와요.';
  }

  @override
  String get extGroupContents => '가져올 내용';

  @override
  String get extWorkouts => '운동';

  @override
  String get extSets => '세트';

  @override
  String get extDates => '날짜';

  @override
  String extDateRange(String from, String to) {
    return '$from – $to';
  }

  @override
  String get extMatched => '찾은 종목';

  @override
  String get extCreated => '직접 만든 종목으로 추가';

  @override
  String get extWalksGroup => '걷기';

  @override
  String get extWalks => '걷기 포함';

  @override
  String extWalksHint(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '파일의 운동 중 $count개는 걷기만 있어요.',
    );
    return '$_temp0';
  }

  @override
  String get extUnitGroup => '무게 단위';

  @override
  String get extUnitHint => '파일에 무게 단위가 없어요. 기록할 때 쓴 단위를 고르세요.';

  @override
  String get extUnitKg => 'kg';

  @override
  String get extUnitLb => 'lb';

  @override
  String extDistanceNote(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '이 앱은 아직 거리를 저장하지 않아요. $count세트의 거리가 빠져요. 무게, 횟수, 시간은 가져와요.',
    );
    return '$_temp0';
  }

  @override
  String extSkippedNote(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '날짜, 종목, 측정값이 없는 행 $count개는 제외돼요.',
    );
    return '$_temp0';
  }

  @override
  String extUnmatchedGroup(int count) {
    return '라이브러리에 없음($count)';
  }

  @override
  String get extUnmatchedBody => '각각 직접 만든 종목이 돼요. 어떤 종목인지 안다면 그 종목을 고르세요.';

  @override
  String get extBecomesOwn => '직접 만든 새 종목';

  @override
  String extPickedAs(String name) {
    return '$name(으)로';
  }

  @override
  String get extPick => '선택';

  @override
  String get extUnpick => '직접 만든 종목으로 유지';

  @override
  String extImportButton(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '운동 $count회 가져오기',
    );
    return '$_temp0';
  }

  @override
  String extDoneBody(String app) {
    return '$app 기록을 가져왔어요.';
  }

  @override
  String get extAdded => '새 운동';

  @override
  String get extUpdated => '이미 있어서 업데이트됨';

  @override
  String get extNewExercises => '새 종목';

  @override
  String get extErrorTitle => '이 파일은 가져올 수 없어요';

  @override
  String extErrorMissingColumn(String app, String column) {
    return '$app 내보내기 파일이 아니에요. “$column” 열이 없어요.';
  }

  @override
  String extErrorLooksLike(String other) {
    return '$other 내보내기 파일 같아요. $other을(를) 선택하세요.';
  }

  @override
  String extErrorEmpty(String app) {
    return '파일이 비어 있어요. $app에서 기록을 다시 내보내세요.';
  }

  @override
  String extErrorNoSets(String app) {
    return '이 $app 내보내기 파일에는 날짜, 종목, 측정값이 있는 세트가 없어요.';
  }

  @override
  String extErrorUnreadable(String app) {
    return '파일을 읽을 수 없어요. $app에서 내보낸 CSV 파일을 고르세요.';
  }

  @override
  String get extErrorAgain => '다른 파일 선택';

  @override
  String get extErrorClose => '닫기';

  @override
  String get extSaveFailed => '운동을 가져오지 못했어요. 바뀐 것은 없어요.';

  @override
  String get shareMenu => '더 보기';

  @override
  String get shareAction => '공유';

  @override
  String get shareRoutines => '루틴 공유…';

  @override
  String get shareProgram => '프로그램 공유';

  @override
  String get shareImport => '플랜 파일 가져오기';

  @override
  String get shareChooseRoutines => '어떤 루틴을 공유할까요?';

  @override
  String shareChooseButton(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '루틴 $count개 공유',
      zero: '루틴 선택',
    );
    return '$_temp0';
  }

  @override
  String get shareFailed => '플랜 파일을 공유하지 못했어요';

  @override
  String shareImportTitle(String name) {
    return '“$name” 가져오기';
  }

  @override
  String get shareImportTitlePlain => '이 플랜 가져오기';

  @override
  String shareRoutineCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '루틴 $count개',
    );
    return '$_temp0';
  }

  @override
  String shareProgramCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '프로그램 $count개',
    );
    return '$_temp0';
  }

  @override
  String get shareImportBody =>
      '이 파일에서 이미 가져온 루틴이나 프로그램은 업데이트되고 나머지는 추가돼요. 다른 것은 바뀌지 않고 운동 기록은 들어오지 않아요.';

  @override
  String get shareImportButton => '가져오기';

  @override
  String shareImported(int added, int updated) {
    return '플랜을 가져왔어요: $added개 추가, $updated개 업데이트';
  }

  @override
  String get shareNotAPlan => 'Sore Today 플랜 파일이 아니에요';

  @override
  String get shareIsBackup => '전체 백업 파일이에요. 설정 → 데이터에서 복원하세요.';

  @override
  String get shareNewer => '더 새로운 버전의 앱에서 만든 플랜이에요. 먼저 앱을 업데이트하세요.';

  @override
  String get shareDamaged => '플랜 파일이 손상되어 읽을 수 없어요';

  @override
  String get shareReadFailed => '파일을 읽지 못했어요';

  @override
  String get shareCardTitle => '운동 공유';

  @override
  String get shareCardSquare => '정사각형';

  @override
  String get shareCardStory => '스토리';

  @override
  String get shareCardLight => '라이트';

  @override
  String get shareCardDark => '다크';

  @override
  String get shareCardHideWeights => '무게 숨기기';

  @override
  String get shareCardHideBodyWeight => '체중 숨기기';

  @override
  String get shareCardFailed => '이미지를 공유하지 못했어요';

  @override
  String shareCardBodyWeight(String weight) {
    return '체중 $weight';
  }

  @override
  String shareCardSets(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count세트',
    );
    return '$_temp0';
  }

  @override
  String shareCardMore(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '종목 $count개 더',
    );
    return '$_temp0';
  }

  @override
  String get shareCardImageLabel => '운동 이미지';

  @override
  String get gymSettingsGroup => '헬스장';

  @override
  String get gymSettingsTitle => '헬스장과 기구';

  @override
  String get gymSettingsNone => '헬스장 미설정: 모든 종목이 표시돼요';

  @override
  String gymEquipmentCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '기구 $count개',
      zero: '맨몸만',
    );
    return '$_temp0';
  }

  @override
  String get gymListTitle => '헬스장';

  @override
  String get gymListIntro => '헬스장에 있는 기구를 선택하세요. 기구가 없는 종목은 보이지 않아요.';

  @override
  String get gymListEmptyTitle => '아직 헬스장이 없어요';

  @override
  String get gymListEmptyBody => '운동하는 곳을 추가하고 기구를 선택하세요.';

  @override
  String get gymAdd => '헬스장 추가';

  @override
  String get gymActive => '여기서 운동 중';

  @override
  String gymSetActive(String name) {
    return '$name에서 운동하기';
  }

  @override
  String get gymNone => '헬스장 없음';

  @override
  String get gymNoneHint => '모든 종목이 표시돼요';

  @override
  String get gymNew => '새 헬스장';

  @override
  String get gymEdit => '헬스장 편집';

  @override
  String get gymName => '이름';

  @override
  String get gymNameHint => '집, 피트니스 센터…';

  @override
  String get gymDefaultName => '내 헬스장';

  @override
  String get gymPresets => '시작 구성';

  @override
  String get gymPresetCommercial => '큰 헬스장';

  @override
  String get gymPresetCommercialHint => '모든 기구';

  @override
  String get gymPresetHome => '홈짐';

  @override
  String get gymPresetHomeHint => '덤벨과 벤치';

  @override
  String get gymPresetBodyweight => '맨몸';

  @override
  String get gymPresetBodyweightHint => '기구 없음';

  @override
  String get gymEquipment => '기구';

  @override
  String gymSelectedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count개 선택됨',
      zero: '선택 안 함',
    );
    return '$_temp0';
  }

  @override
  String get gymSummaryEmpty =>
      '아직 선택한 기구가 없어서 맨몸 종목만 할 수 있어요. 아래에서 이 헬스장에 있는 기구를 선택하세요.';

  @override
  String gymSummaryShowAll(int count) {
    return '$count개 모두 보기';
  }

  @override
  String get gymSummaryShowLess => '간단히 보기';

  @override
  String gymSummaryMore(int count) {
    return '$count개 더';
  }

  @override
  String get gymGroupFreeWeights => '프리웨이트';

  @override
  String get gymGroupMachines => '머신과 케이블';

  @override
  String get gymGroupBodyweight => '맨몸';

  @override
  String get gymGroupAccessories => '소도구';

  @override
  String gymGroupCount(int selected, int total) {
    return '$total개 중 $selected개';
  }

  @override
  String get gymSelectAll => '모두 선택';

  @override
  String get gymSelectNone => '지우기';

  @override
  String get gymCategoryFreeWeights => '프리웨이트';

  @override
  String get gymCategoryBenchesRacks => '벤치와 랙';

  @override
  String get gymCategoryCable => '케이블';

  @override
  String get gymCategoryMachines => '머신';

  @override
  String get gymCategoryBandsSuspension => '밴드와 서스펜션';

  @override
  String get gymCategoryCardio => '유산소';

  @override
  String get gymCategoryAccessories => '소도구';

  @override
  String get gymPresetHotel => '호텔';

  @override
  String get gymPresetHotelHint => '가벼운 덤벨과 유산소';

  @override
  String get gymPresetOutdoors => '야외';

  @override
  String get gymPresetOutdoorsHint => '공원의 철봉';

  @override
  String get gymSearchHint => '기구 검색';

  @override
  String gymSearchNone(String query) {
    return '“$query”에 맞는 기구가 없어요.';
  }

  @override
  String get gymWeights => '무게';

  @override
  String get gymWeightsHint => '이 헬스장에 있는 무게예요. 추천 무게를 여기에 맞춰요.';

  @override
  String get gymWeightDumbbells => '덤벨';

  @override
  String get gymWeightKettlebells => '케틀벨';

  @override
  String get gymWeightPlates => '바와 원판';

  @override
  String get gymWeightStack => '머신 중량판';

  @override
  String get gymWeightsUsual => '일반 구성';

  @override
  String gymWeightsSummary(int count, String from, String to) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count가지 무게 · $from~$to',
    );
    return '$_temp0';
  }

  @override
  String get gymWeightsPick => '이 헬스장에 있는 무게를 탭하세요.';

  @override
  String get gymWeightsUseUsual => '일반 구성 사용';

  @override
  String get gymWeightsDone => '완료';

  @override
  String get gymPlatesFromSettings => '설정과 동일';

  @override
  String get gymPlatesOwn => '이 헬스장 전용 바와 원판';

  @override
  String get gymPlatesOwnHint => '끄면 설정의 바와 원판을 써요.';

  @override
  String get gymPlatesBar => '바';

  @override
  String get gymPlatesSizes => '원판';

  @override
  String get gymStackFrom => '가장 가벼움';

  @override
  String get gymStackTo => '가장 무거움';

  @override
  String get gymStackStep => '간격';

  @override
  String gymStackSummary(String from, String to, String step) {
    return '$from~$to, $step 간격';
  }

  @override
  String get gymChipNone => '헬스장 없음';

  @override
  String gymChipLabel(String name) {
    return '$name에서 운동 중. 헬스장 변경';
  }

  @override
  String get gymSwitchTitle => '어디서 운동하나요?';

  @override
  String get gymManage => '헬스장 관리';

  @override
  String get gymNote => '메모';

  @override
  String get gymNoteHint => '영업 시간, 없는 기구…';

  @override
  String get gymMore => '더 보기';

  @override
  String get gymDuplicate => '복제';

  @override
  String gymCopyName(String name) {
    return '$name (사본)';
  }

  @override
  String get gymDelete => '헬스장 삭제';

  @override
  String gymDeleteTitle(String name) {
    return '$name 삭제할까요?';
  }

  @override
  String get gymDeleteBody => '운동 기록은 그대로예요. 헬스장과 기구 목록만 삭제돼요.';

  @override
  String gymFilterOn(String name) {
    return '$name에서 할 수 있는 종목만';
  }

  @override
  String gymFilterHidden(int count, String name) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$name에서 할 수 없는 종목 $count개 더',
    );
    return '$_temp0';
  }

  @override
  String get gymFilterShowAll => '모든 종목 보기';

  @override
  String gymMissing(String name, String equipment) {
    return '$name에 $equipment 없음.';
  }

  @override
  String gymSuggested(String name) {
    return '$name에서 가능';
  }

  @override
  String get gymSuggestedAny => '같은 근육';

  @override
  String get gymSuggestedNone => '이 근육을 위해 여기서 할 수 있는 종목이 없어요.';

  @override
  String get gymChooseFromLibrary => '보관함에서 선택';

  @override
  String get gymTrainedBefore => '해 본 종목';

  @override
  String get recTitle => '회복';

  @override
  String get recAllFresh => '모두 회복됐어요';

  @override
  String get recAllFreshBody => '운동하면 어디를 쉬어야 하는지 지도에 표시돼요.';

  @override
  String get recFront => '앞';

  @override
  String get recBack => '뒤';

  @override
  String get recLegendTired => '피로';

  @override
  String get recLegendFresh => '회복됨';

  @override
  String get recFresh => '회복됨';

  @override
  String recReadyIn(String time) {
    return '$time 후 회복';
  }

  @override
  String recDaysHours(int days, int hours) {
    return '$days일 $hours시간';
  }

  @override
  String recDays(int days) {
    return '$days일';
  }

  @override
  String recHours(int hours) {
    return '$hours시간';
  }

  @override
  String get recUnderHour => '1시간 미만';

  @override
  String recPercent(int percent) {
    return '$percent %';
  }

  @override
  String get recReady => '운동 가능';

  @override
  String get recResting => '휴식 필요';

  @override
  String recCardFresh(String muscles) {
    return '회복됨: $muscles';
  }

  @override
  String recCardTired(String muscles) {
    return '회복 중: $muscles';
  }

  @override
  String get recOpenMap => '회복 지도';

  @override
  String get recGenerate => '운동 생성';

  @override
  String get recGenerateHint => '회복된 근육과 헬스장 기구에 맞춰서';

  @override
  String get recHowTitle => '추정 방법';

  @override
  String get recHowBody =>
      '힘든 세트는 주동근을 완전히, 보조근을 일부 지치게 해요. 작은 근육은 이틀쯤, 큰 근육은 길게는 나흘이면 회복돼요.';

  @override
  String get genGym => '헬스장';

  @override
  String get genGymNone => '헬스장 없음: 모든 종목';

  @override
  String get genManageGyms => '헬스장 관리';

  @override
  String get genMinutes => '시간';

  @override
  String get genFocusAuto => '자동';

  @override
  String get genFocusFullBody => '전신';

  @override
  String get genFocusUpper => '상체';

  @override
  String get genFocusLower => '하체';

  @override
  String get genFocusPush => '밀기';

  @override
  String get genFocusPull => '당기기';

  @override
  String get genFocusLegs => '하체';

  @override
  String get genRirHint => '본세트마다 몇 회를 남겨 둘지 알려 줘요';

  @override
  String genAutoPicked(String focus) {
    return '자동 선택: $focus · 오늘 가장 회복된 부위';
  }

  @override
  String genSets(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count세트',
    );
    return '$_temp0';
  }

  @override
  String genAbout(int minutes) {
    return '약 $minutes분';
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
      other: '웜업 $count세트',
    );
    return '$_temp0';
  }

  @override
  String get genReplace => '바꾸기';

  @override
  String get genRemove => '삭제';

  @override
  String genReplaceTitle(String name) {
    return '$name 바꾸기';
  }

  @override
  String get genShuffle => '섞기';

  @override
  String get genStart => '운동 시작';

  @override
  String get genStartFailed => '운동을 시작하지 못했어요';

  @override
  String get genEmptyTitle => '고를 종목이 없어요';

  @override
  String get genEmptyBody => '이 헬스장에는 이 부위에 쓸 기구가 없어요. 다른 헬스장이나 부위를 골라 보세요.';

  @override
  String genWorkoutName(String focus) {
    return '$focus · 자동 생성';
  }

  @override
  String get settingsGroupAppearance => '화면';

  @override
  String get settingsGroupUnits => '단위';

  @override
  String get settingsGroupTimer => '휴식 타이머';

  @override
  String get settingsGroupWorkout => '운동';

  @override
  String get settingsGroupPlates => '원판 계산기';

  @override
  String get settingsGroupProgram => '프로그램';

  @override
  String get settingsGroupData => '데이터';

  @override
  String get settingsGroupAccount => '계정';

  @override
  String get settingsGroupAbout => '정보';

  @override
  String get settingsTheme => '테마';

  @override
  String get settingsThemeSystem => '시스템';

  @override
  String get settingsThemeLight => '라이트';

  @override
  String get settingsThemeDark => '다크';

  @override
  String get settingsWeightUnit => '무게 단위';

  @override
  String get settingsUnitKg => '킬로그램';

  @override
  String get settingsUnitLb => '파운드';

  @override
  String get settingsUnitHint =>
      '무게는 항상 킬로그램으로 저장하고 표시할 때만 변환해요. 단위를 바꿔도 기록은 달라지지 않아요.';

  @override
  String get settingsTimerEnabled => '휴식 타이머';

  @override
  String get settingsTimerEnabledOn => '세트를 기록하면 자동으로 시작돼요.';

  @override
  String get settingsTimerEnabledOff => '꺼짐. 자동으로 시작되지 않아요.';

  @override
  String get settingsTimerStyle => '모양';

  @override
  String get settingsTimerStyleNormal => '카드';

  @override
  String get settingsTimerStyleMini => '미니';

  @override
  String get settingsTimerStyleAutomatic => '자동';

  @override
  String get settingsTimerStyleNormalHint => '화면 아래에 카드로 크게 보여요.';

  @override
  String get settingsTimerStyleMiniHint => '구석에 작은 원으로 보여요.';

  @override
  String get settingsTimerStyleAutomaticHint => '카드로 보이다가 15초 후 원으로 줄어들어요.';

  @override
  String get settingsTimerBeep => '소리';

  @override
  String get settingsTimerBeepOff => '끄기';

  @override
  String get settingsTimerBeepEnd => '종료';

  @override
  String get settingsTimerBeepLast5 => '5초';

  @override
  String get settingsTimerBeepLast10 => '10초';

  @override
  String get settingsTimerBeepOffHint => '소리 없음.';

  @override
  String get settingsTimerBeepEndHint => '휴식이 끝나면 한 번 울려요.';

  @override
  String get settingsTimerBeepLast5Hint =>
      '마지막 5초 동안과 끝날 때 울려요. 휴대폰이 잠겨 있으면 끝날 때만 울려요.';

  @override
  String get settingsTimerBeepLast10Hint =>
      '마지막 10초 동안과 끝날 때 울려요. 휴대폰이 잠겨 있으면 끝날 때만 울려요.';

  @override
  String get settingsTimerLockedSilent => '알림 허용';

  @override
  String get settingsTimerLockedSilentHint =>
      '알림이 꺼져 있어서 휴대폰이 잠겨 있거나 앱이 백그라운드일 때는 휴식이 끝나도 소리가 나지 않아요.';

  @override
  String get settingsTimerLowersAudio => '다른 소리 줄이기';

  @override
  String get settingsTimerLowersAudioHint => '타이머가 울리는 동안 음악이나 팟캐스트 소리를 줄여요.';

  @override
  String get settingsTimerVibration => '진동';

  @override
  String get settingsTimerVibrationHint => '휴식이 끝나면 진동해요.';

  @override
  String get settingsExtraSets => '추가 세트';

  @override
  String get settingsExtraSetsHint => '운동 중에 본세트를 추가하거나 삭제해요.';

  @override
  String get settingsProgressTips => '성장 추천';

  @override
  String get settingsProgressTipsHint => '웜업과 본세트의 무게와 횟수를 추천해요.';

  @override
  String get settingsPlatesCalculator => '원판 계산기';

  @override
  String get settingsPlatesCalculatorHint => '양쪽에 끼울 원판을 보여 줘요.';

  @override
  String get settingsPlatesConfig => '바와 원판';

  @override
  String settingsPlatesSummary(String bar, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '바 $bar · 원판 $count종',
    );
    return '$_temp0';
  }

  @override
  String settingsPlatesUnitHint(String unit) {
    return '여기 표시는 모두 $unit 단위예요. 단위는 설정에서 바꿔요.';
  }

  @override
  String get settingsPlatesGroupBars => '바';

  @override
  String get settingsPlatesBarbell => '바벨';

  @override
  String get settingsPlatesDumbbell => '덤벨 봉';

  @override
  String get settingsPlatesDumbbellHint => '원판식 덤벨 한 개의 빈 봉 무게예요.';

  @override
  String get settingsPlatesOtherBar => '다른 바';

  @override
  String get settingsPlatesOtherBarHint => 'EZ바나 짧은 바.';

  @override
  String get settingsPlatesGroupPlates => '원판';

  @override
  String get settingsPlatesListHint => '끼울 수 있는 모든 원판 무게예요. 탭하면 삭제돼요.';

  @override
  String get settingsPlatesAdd => '추가';

  @override
  String get settingsPlatesAddHint => '새 원판';

  @override
  String get settingsPlatesInvalid => '0보다 큰 무게를 입력하세요.';

  @override
  String get settingsPlatesDuplicate => '이미 목록에 있는 원판이에요.';

  @override
  String settingsPlatesRemove(String plate) {
    return '$plate 삭제';
  }

  @override
  String get settingsPlatesRestore => '기본값 복원';

  @override
  String get settingsShowSchedule => '주간 일정';

  @override
  String get settingsShowScheduleHint => '주차별로 운동일과 휴식일 달력을 보여 줘요.';

  @override
  String get settingsDataExport => '백업 내보내기';

  @override
  String get settingsDataExportHint => '프로그램, 종목, 운동, 메모, 설정, 건강 데이터를 한 파일로.';

  @override
  String get settingsAutoBackup => '자동 백업';

  @override
  String settingsAutoBackupOffHint(String store) {
    return '꺼짐. 켜면 종목이나 운동을 끝낼 때마다 선택한 폴더의 백업 파일 하나를 업데이트해요. 건강 데이터, 심박수, $store에서 가져온 운동은 빠져요. 이 데이터는 백업 내보내기에 들어가요.';
  }

  @override
  String settingsAutoBackupOnHint(String folder, String store) {
    return '켜짐. 종목이나 운동을 끝낼 때마다 $folder의 백업 파일을 업데이트해요. 건강 데이터, 심박수, $store에서 가져온 운동은 빠져요.';
  }

  @override
  String settingsAutoBackupLastSaved(String folder, String store, String when) {
    return '켜짐. 종목이나 운동을 끝낼 때마다 $folder의 백업 파일을 업데이트해요. 건강 데이터, 심박수, $store에서 가져온 운동은 빠져요. 마지막 백업: $when.';
  }

  @override
  String settingsAutoBackupFolderLost(String folder) {
    return '$folder 폴더에 더 이상 접근할 수 없어요. 탭해서 폴더를 다시 선택하세요.';
  }

  @override
  String settingsAutoBackupFailed(String folder) {
    return '$folder에 마지막 백업을 저장하지 못했어요. 탭해서 다시 시도하세요.';
  }

  @override
  String get settingsAutoBackupSomeFolder => '내 폴더';

  @override
  String get settingsAutoBackupNow => '지금 백업';

  @override
  String get settingsAutoBackupChangeFolder => '다른 폴더 선택';

  @override
  String get settingsAutoBackupTurnOff => '끄기';

  @override
  String settingsAutoBackupTurnedOn(String folder) {
    return '이제 $folder에 백업을 저장해요';
  }

  @override
  String settingsAutoBackupSaved(String folder) {
    return '$folder에 백업을 저장했어요';
  }

  @override
  String settingsAutoBackupNotSaved(String folder) {
    return '$folder에 백업을 저장하지 못했어요';
  }

  @override
  String get settingsAutoBackupNoFolder => '폴더를 열지 못했어요';

  @override
  String get settingsAutoBackupTurnedOff => '자동 백업을 껐어요';

  @override
  String get settingsDataExportCsv => 'CSV 내보내기';

  @override
  String get settingsDataExportCsvHint => '운동, 체중, 신체 치수, 웰니스 기록을 스프레드시트 파일로.';

  @override
  String get settingsDataExportCsvEmpty => '아직 내보낼 것이 없어요';

  @override
  String get settingsDataImport => '파일에서 가져오기';

  @override
  String get settingsDataImportHint =>
      'Sore Today 백업 또는 이전 SoreToday 앱의 내보내기 파일.';

  @override
  String get settingsDataDeleteHistory => '운동 기록 삭제';

  @override
  String get settingsDataDeleteHistoryHint => '모든 운동과 기록한 세트를 삭제해요.';

  @override
  String get settingsDataDeleteEverything => '모두 삭제';

  @override
  String get settingsDataDeleteEverythingHint =>
      '플랜, 운동, 체중, 신체 치수, 웰니스 데이터를 삭제해요. 설정은 남아요.';

  @override
  String get settingsDataExportFailed => '데이터를 내보내지 못했어요';

  @override
  String get settingsDataImportNotRecognised =>
      'Sore Today 백업도 SoreToday 내보내기 파일도 아니에요';

  @override
  String get settingsDataImportNewer =>
      '더 새로운 버전의 앱에서 만든 백업이에요. 앱을 업데이트하고 다시 시도하세요.';

  @override
  String get settingsDataImportDamaged => '백업이 손상되어 읽을 수 없어요. 바뀐 것은 없어요.';

  @override
  String get settingsDataImportFailed => '파일을 가져오지 못했어요. 바뀐 것은 없어요.';

  @override
  String get settingsDataImportDoneTitle => '가져오기 완료';

  @override
  String get settingsDataImportBackupBody =>
      '백업을 기존 데이터에 추가했어요. 양쪽에 모두 있던 것은 백업에 맞춰졌어요.';

  @override
  String settingsDataImportLegacyBody(String program) {
    return '이제 $program 프로그램을 진행해요.';
  }

  @override
  String get settingsDataResultPrograms => '프로그램';

  @override
  String get settingsDataResultExercises => '종목';

  @override
  String get settingsDataResultWorkouts => '운동';

  @override
  String get settingsDataResultSets => '세트';

  @override
  String get settingsDataResultNotes => '메모';

  @override
  String get settingsDataResultSettings => '설정을 가져왔어요';

  @override
  String settingsDataWarnings(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '확인할 항목 $count개',
    );
    return '$_temp0';
  }

  @override
  String get settingsDataDone => '완료';

  @override
  String get settingsDataHistoryDeleted => '운동 기록을 삭제했어요';

  @override
  String get settingsDataEverythingDeleted => '모든 데이터를 삭제했어요';

  @override
  String get settingsDataDeleteFailed => '삭제하지 못했어요. 바뀐 것은 없어요.';

  @override
  String get settingsDataDeleteHistoryTitle => '운동 기록을 삭제할까요?';

  @override
  String get settingsDataDeleteHistoryBody =>
      '모든 운동과 기록한 세트가 영구히 삭제돼요. 프로그램, 종목, 메모, 설정은 남아요.';

  @override
  String get settingsDataDeleteEverythingTitle => '모두 삭제할까요?';

  @override
  String get settingsDataDeleteEverythingBody =>
      '프로그램, 루틴, 종목, 운동, 메모, 헬스장, 체중, 신체 치수, 변화 사진, 웰니스 데이터가 영구히 삭제돼요. 설정만 남아요. 다시 필요할 수 있다면 먼저 백업을 내보내세요. 사진은 백업에 들어가지 않아요.';

  @override
  String get settingsDataConfirmWord => '삭제';

  @override
  String settingsDataConfirmPrompt(String word) {
    return '확인하려면 $word을(를) 입력하세요';
  }

  @override
  String get settingsDataConfirmCancel => '취소';

  @override
  String get settingsDataConfirmDelete => '영구 삭제';

  @override
  String get settingsAccountTitle => '로그인과 동기화';

  @override
  String get settingsAccountBody =>
      '로그인하면 운동 기록을 안전하게 보관하고 모든 기기에서 똑같이 볼 수 있어요. 계정이 없으면 모두 이 휴대폰에만 남아요.';

  @override
  String get settingsAccountApple => 'Apple로 로그인';

  @override
  String get settingsAccountGoogle => 'Google로 로그인';

  @override
  String get settingsAccountEmail => '이메일로 로그인';

  @override
  String get accountTermsNote =>
      '로그인하면 이용약관에 동의하게 돼요. 보관되는 내용과 삭제 방법은 개인정보 처리방침에 있어요.';

  @override
  String accountTermsNoteOther(String name) {
    return '로그인하면 이용약관에 동의하게 돼요. $name은(는) 다른 사람이 운영하므로 데이터를 어떻게 다루는지 운영자에게 문의하세요.';
  }

  @override
  String get accountSignedIn => '로그인됨';

  @override
  String get accountSyncNow => '지금 동기화';

  @override
  String get accountSyncing => '동기화 중…';

  @override
  String accountLastSynced(String time) {
    return '마지막 동기화 $time';
  }

  @override
  String get accountNeverSynced => '아직 동기화 안 됨';

  @override
  String get accountSyncOffline => '연결이 없어요. 변경 내용은 이 휴대폰에 있다가 나중에 전송돼요.';

  @override
  String get accountSyncSignedOut => '세션이 만료됐어요. 계속 동기화하려면 다시 로그인하세요.';

  @override
  String get accountSyncServer =>
      '서버가 변경 내용을 받지 않았어요. 이 휴대폰에 그대로 있으니 나중에 다시 시도하세요.';

  @override
  String get accountSignOut => '로그아웃';

  @override
  String get accountSignOutTitle => '로그아웃할까요?';

  @override
  String get accountSignOutBody =>
      '데이터는 이 휴대폰에 남아요. 로그아웃한 동안 바꾼 내용은 다시 로그인하면 전송돼요.';

  @override
  String get accountDelete => '계정 삭제';

  @override
  String get accountDeleteTitle => '계정을 삭제할까요?';

  @override
  String get accountDeleteBody =>
      '계정과 동기화된 모든 데이터가 서버에서 영구히 삭제돼요. 이 휴대폰에 있는 데이터는 남아요.';

  @override
  String get accountDeleteDone => '계정을 삭제했어요';

  @override
  String get accountSignInStaysTitle => '데이터는 삭제됐지만 로그인 정보는 남아 있어요';

  @override
  String accountSignInStaysOurs(String email) {
    return '계정의 모든 내용이 삭제됐어요. 이메일 주소의 로그인 정보는 삭제하지 못했어요. $email(으)로 연락하시면 저희가 삭제할게요.';
  }

  @override
  String get accountSignInStaysOther =>
      '계정의 모든 내용이 삭제됐어요. 이메일 주소의 로그인 정보는 삭제하지 못했어요. 이 서버의 운영자에게 삭제를 요청하세요.';

  @override
  String get accountDeleteFailed => '계정을 삭제하지 못했어요. 온라인 상태에서 다시 시도하세요.';

  @override
  String get accountEmailHint => '이메일';

  @override
  String get accountEmailSend => '코드 보내기';

  @override
  String accountEmailSent(String email) {
    return '$email(으)로 코드를 보냈어요. 여기에 입력하거나 이 휴대폰에서 이메일의 링크를 여세요.';
  }

  @override
  String get accountCodeHint => '이메일로 받은 코드';

  @override
  String get accountCodeVerify => '로그인';

  @override
  String get accountSignInWrongCode => '코드가 맞지 않아요. 확인하거나 새 코드를 요청하세요.';

  @override
  String get accountSignInOffline => '연결이 없어요. 온라인 상태에서 다시 시도하세요.';

  @override
  String get accountSignInFailed => '로그인하지 못했어요. 다시 시도하세요.';

  @override
  String get accountSwitchTitle => '이 휴대폰에 다른 계정의 데이터가 있어요';

  @override
  String get accountSwitchBody =>
      '이 휴대폰의 운동 기록은 이전에 로그인한 계정의 것이라 이 계정과 섞이지 않아요. 보관하려면 먼저 백업한 다음 이 계정의 데이터로 바꾸세요.';

  @override
  String get accountSwitchBackup => '먼저 백업';

  @override
  String get accountSwitchReplace => '이 계정으로 바꾸기';

  @override
  String get accountSwitchCancel => '다시 로그아웃';

  @override
  String get settingsAboutVersion => '버전';

  @override
  String settingsAboutVersionValue(String version, String build) {
    return '$version ($build)';
  }

  @override
  String get settingsAboutPrivacy => '개인정보 처리방침';

  @override
  String get settingsAboutTerms => '이용약관';

  @override
  String get settingsAboutSupport => '지원';

  @override
  String get settingsAboutHealth => '의료 기기가 아니에요';

  @override
  String get settingsAboutHealthHint =>
      '컨디션, 회복, 생체 나이는 추정치예요. 운동을 시작하기 전이나 통증이 있을 때는 의사와 상담하세요.';

  @override
  String get settingsAboutLicences => '라이선스';

  @override
  String get settingsAboutLicencesHint => '이 앱에 쓰인 오픈 소스 소프트웨어.';

  @override
  String get mediaPlay => '애니메이션 재생';

  @override
  String get mediaPause => '애니메이션 멈춤';

  @override
  String get mediaShow => '동작 보기';

  @override
  String get mediaWrongPicture => '그림이 틀렸나요?';

  @override
  String get mediaPictureChoose => '올바른 종목 선택';

  @override
  String get mediaPictureNone => '그림 표시 안 함';

  @override
  String get tabToday => '오늘';

  @override
  String get tabWorkouts => '운동';

  @override
  String get quickEmpty => '빈 운동';

  @override
  String get quickSmart => '스마트';

  @override
  String get quickCardio => '유산소';

  @override
  String get quickEmptyCaption => '하면서 추가';

  @override
  String quickSmartCaption(String what, int minutes) {
    return '$what · $minutes분';
  }

  @override
  String get wkProgramTitle => '프로그램';

  @override
  String get wkAllPrograms => '모든 프로그램';

  @override
  String planWeek(String unit, int week) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': '사이클 $week',
      'other': '$week주차',
    });
    return '$_temp0';
  }

  @override
  String wkWeekOf(String unit, int week, int weeks) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': '사이클 $week/$weeks',
      'other': '$weeks주 중 $week주차',
    });
    return '$_temp0';
  }

  @override
  String wkDaysAWeek(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '주 $count일',
    );
    return '$_temp0';
  }

  @override
  String wkCycleDone(String unit) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': '회차',
      'other': '사이클',
    });
    return '$_temp0 완료';
  }

  @override
  String get wkDayToday => '오늘';

  @override
  String get wkDayUpNext => '다음 순서';

  @override
  String get wkOpenProgram => '프로그램 열기';

  @override
  String get wkNoProgramTitle => '프로그램으로 운동하기';

  @override
  String get wkNoProgramBody =>
      '프로그램은 어느 날에 어떤 종목을 어떤 강도로 할지 주차별로 계획해요. 오늘 화면에서 매일 할 운동을 보여 줘요.';

  @override
  String get wkRoutinesTitle => '내 루틴';

  @override
  String wkSeeAll(int count) {
    return '$count개 모두 보기';
  }

  @override
  String wkFolderLine(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '폴더 · 루틴 $count개',
    );
    return '$_temp0';
  }

  @override
  String get wkNoRoutinesLine => '언제든 시작할 수 있는 나만의 운동.';

  @override
  String get wkPlansTitle => '플랜으로 시작';

  @override
  String get wkReadyMade => '기본 제공 플랜';

  @override
  String get wkReadyMadeSub => '추가해서 내 것으로 만들 수 있는 프로그램과 루틴';

  @override
  String get wkImport => '가져오기';

  @override
  String get wkImportSub => '플랜 파일, 프로그램 또는 이전 기록';

  @override
  String get wkNewProgramSub => '주차와 운동일을 처음부터 직접 구성';

  @override
  String get wkImportPlanFile => '플랜 파일';

  @override
  String get wkImportPlanFileSub => '다른 사람이 공유한 루틴이나 프로그램';

  @override
  String get wkImportProgram => '프로그램 또는 SoreToday 내보내기 파일';

  @override
  String get wkImportProgramSub => '프로그램 파일 또는 이전 앱의 모든 데이터';

  @override
  String get wkImportHistory => '다른 앱의 기록';

  @override
  String get wkImportHistorySub => 'Hevy, Strong, FitNotes 또는 Fitbod';

  @override
  String get wkSearch => '검색';

  @override
  String get wkSearchHint => '루틴과 프로그램';

  @override
  String wkSearchNothing(String query) {
    return '“$query”에 맞는 결과가 없어요';
  }

  @override
  String get wkActiveProgram => '진행 중';

  @override
  String get progressEmptyTitle => '여기에 성장이 표시돼요';

  @override
  String get progressEmptyBody =>
      '운동할수록 그래프, 최고 기록, 근육별 볼륨, 회복이 채워져요. 체중과 신체 치수는 위에서 언제든 기록하세요.';

  @override
  String get progressEmptyAction => '첫 운동 시작';

  @override
  String gymChipToday(String name) {
    return '$name · 오늘';
  }

  @override
  String get gymTodayTitle => '오늘은 어디서 운동하나요?';

  @override
  String get gymTodayYours => '내 헬스장';

  @override
  String get gymTodayTravelling => '오늘은 여행 중';

  @override
  String gymUsualName(String name) {
    return '$name(평소)';
  }

  @override
  String gymMakeUsual(String name) {
    return '$name을(를) 평소 헬스장으로 설정';
  }

  @override
  String get gymTravelHotel => '호텔 헬스장';

  @override
  String get gymTravelOutdoors => '공원이나 야외';

  @override
  String get gymTravelBodyweight => '기구 없음';

  @override
  String smartTodayMinutes(int minutes) {
    return '약 $minutes분';
  }

  @override
  String get smartTodaySetProfile => '목표를 설정하면 더 잘 맞아요';

  @override
  String get smartTodayAdjust => '조정';

  @override
  String get todayPickDay => '다른 날 선택';

  @override
  String todayPickDayTitle(String unit, int week) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': '사이클 $week',
      'other': '$week주차',
    });
    return '$_temp0: 운동일 선택';
  }

  @override
  String todayPickDayOption(String day, String status) {
    return '$day · $status';
  }

  @override
  String get todayModeProgram => '프로그램';

  @override
  String get todayModeRoutine => '루틴';

  @override
  String get todayModeSmart => '스마트';

  @override
  String get todayNoProgramBody =>
      '프로그램은 어느 날에 어떤 종목을 어떤 강도로 할지 주차별로 계획해요. 기본 제공 프로그램을 고르거나, 루틴이나 스마트 운동으로 운동하세요.';

  @override
  String get todayEmptyWorkoutHint => '빈 운동은 종목 없이 시작돼요. 하면서 추가하세요.';

  @override
  String get glanceStrength => '근력';

  @override
  String glanceOf(int done, int total) {
    return '$done/$total';
  }

  @override
  String glanceDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '일',
    );
    return '$_temp0';
  }

  @override
  String get glanceMinutes => '분';

  @override
  String get glanceRecovery => '회복';

  @override
  String get glanceFresh => '회복됨';

  @override
  String get glanceAllReady => '모든 근육 준비 완료';

  @override
  String get glanceResting => '아직 회복 중';

  @override
  String get tabProgress => '성장';

  @override
  String get tabProfile => '프로필';

  @override
  String get workoutsHistory => '기록';

  @override
  String get exLinkLibrary => '라이브러리 종목에 연결';

  @override
  String get exLinkedLibrary => '라이브러리 종목';

  @override
  String get exUnlinkLibrary => '연결 해제';

  @override
  String get exLinkPickLibrary => '라이브러리에서 종목 선택';

  @override
  String get exHistoryAllWorkouts => '모든 운동';

  @override
  String get exHistoryOutsidePrograms => '프로그램 외';

  @override
  String get exHistoryAllWeeks => '모든 주차';

  @override
  String get exHistoryFilterTitle => '표시할 운동';

  @override
  String get exHistoryWeekTitle => '주차';

  @override
  String exHistoryWeek(int week) {
    return '$week주차';
  }

  @override
  String get libMuscleNeck => '목';

  @override
  String get libMuscleFrontDelts => '전면 삼각근';

  @override
  String get libMuscleObliques => '복사근';

  @override
  String get libMuscleSerratus => '전거근';

  @override
  String get libMuscleAbductors => '외전근';

  @override
  String get libMuscleHipFlexors => '고관절 굴곡근';

  @override
  String get libRegionChest => '가슴';

  @override
  String get libRegionBack => '등';

  @override
  String get libRegionShoulders => '어깨';

  @override
  String get libRegionArms => '팔';

  @override
  String get libRegionCore => '코어';

  @override
  String get libRegionLegs => '하체';

  @override
  String get libRegionCardio => '유산소';

  @override
  String get libRegionOther => '기타';

  @override
  String get libEqBodyweight => '맨몸';

  @override
  String get libEqBarbell => '바벨';

  @override
  String get libEqDumbbell => '덤벨';

  @override
  String get libEqKettlebell => '케틀벨';

  @override
  String get libEqEzBar => 'EZ바';

  @override
  String get libEqTrapBar => '트랩바';

  @override
  String get libEqCable => '케이블';

  @override
  String get libEqMachine => '머신';

  @override
  String get libEqSmithMachine => '스미스머신';

  @override
  String get libEqSledMachine => '레그프레스 / 핵 스쿼트';

  @override
  String get libEqBand => '저항 밴드';

  @override
  String get libEqPullUpBar => '철봉';

  @override
  String get libEqDipStation => '딥스바';

  @override
  String get libEqBench => '벤치';

  @override
  String get libEqAddedWeight => '중량 추가';

  @override
  String get libEqStabilityBall => '짐볼';

  @override
  String get libEqMedicineBall => '메디신볼';

  @override
  String get libEqBosu => '보수볼';

  @override
  String get libEqFoamRoller => '폼롤러';

  @override
  String get libEqAbWheel => 'AB 휠';

  @override
  String get libEqRope => '로프';

  @override
  String get libEqCardioMachine => '유산소 머신';

  @override
  String get libEqOther => '기타';

  @override
  String get libSourceAll => '전체';

  @override
  String get libSourceUsed => '해 본 종목';

  @override
  String get libSourceMine => '내 종목';

  @override
  String get libSourceLibrary => '라이브러리';

  @override
  String get libFilterMuscle => '근육';

  @override
  String get libFilterEquipment => '기구';

  @override
  String get libFilterAllMuscles => '모든 근육';

  @override
  String get libFilterAnyEquipment => '모든 기구';

  @override
  String get libFilterClear => '지우기';

  @override
  String get libNoMuscle => '없음';

  @override
  String get libFieldSecondary => '보조근';

  @override
  String get libChoose => '선택';

  @override
  String get libDone => '완료';

  @override
  String get libSteps => '하는 방법';

  @override
  String get libNoVideo => '아직 영상 없음';

  @override
  String get libAddVideo => '영상 링크 추가';

  @override
  String get libVideoLink => '영상 링크';

  @override
  String get libVideoSheetBody => 'YouTube 링크를 붙여 넣으면 종목에 미리보기가 나와요.';

  @override
  String get libVideoHint => 'https://youtu.be/…';

  @override
  String get libVideoRemove => '링크 삭제';

  @override
  String get libPickerTitle => '종목 선택';

  @override
  String get libPickerRecent => '최근';

  @override
  String get libPickerOther => '다른 종목';

  @override
  String get libPickerDetails => '종목 정보';

  @override
  String libShowResults(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '종목 $count개 보기',
      zero: '종목 없음',
    );
    return '$_temp0';
  }

  @override
  String libFilterMuscleCount(int count) {
    return '근육 $count개';
  }

  @override
  String libFilterEquipmentCount(int count) {
    return '기구 · $count';
  }

  @override
  String libStepCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count단계',
    );
    return '$_temp0';
  }

  @override
  String libPickerCreate(String name) {
    return '“$name” 만들기';
  }

  @override
  String get actionSave => '저장';

  @override
  String get actionDelete => '삭제';

  @override
  String get statRecord => '개인 최고 기록';

  @override
  String statMinutes(int minutes) {
    return '$minutes분';
  }

  @override
  String statHoursMinutes(int hours, String minutes) {
    return '$hours시간 $minutes분';
  }

  @override
  String statReps(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count회',
    );
    return '$_temp0';
  }

  @override
  String statWorkouts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '운동 $count회',
    );
    return '$_temp0';
  }

  @override
  String get statToday => '오늘';

  @override
  String get statYesterday => '어제';

  @override
  String statDaysAgo(int days) {
    return '$days일 전';
  }

  @override
  String statCycleWeek(int cycle, int week) {
    return '사이클 $cycle · $week주차';
  }

  @override
  String get muscleChest => '가슴';

  @override
  String get muscleBack => '등';

  @override
  String get muscleLats => '광배근';

  @override
  String get muscleMidBack => '등 중부';

  @override
  String get muscleLowerBack => '허리';

  @override
  String get muscleTraps => '승모근';

  @override
  String get muscleShoulders => '어깨';

  @override
  String get muscleSideDelts => '측면 삼각근';

  @override
  String get muscleRearDelts => '후면 삼각근';

  @override
  String get muscleBiceps => '이두';

  @override
  String get muscleTriceps => '삼두';

  @override
  String get muscleForearms => '전완';

  @override
  String get muscleAbs => '복근';

  @override
  String get muscleGlutes => '둔근';

  @override
  String get muscleQuads => '대퇴사두';

  @override
  String get muscleHamstrings => '햄스트링';

  @override
  String get muscleAdductors => '내전근';

  @override
  String get muscleCalves => '종아리';

  @override
  String get muscleLegs => '하체';

  @override
  String get muscleFullBody => '전신';

  @override
  String get muscleCardio => '유산소';

  @override
  String get muscleWeakPoint => '약점 부위';

  @override
  String get muscleOther => '기타';

  @override
  String get exSearchHint => '종목 검색';

  @override
  String get exFilterUsed => '내가 한 종목';

  @override
  String get exGroupAlphabet => '가나다순';

  @override
  String get exGroupMuscle => '근육';

  @override
  String exCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '종목 $count개',
    );
    return '$_temp0';
  }

  @override
  String get exNeverDone => '아직 안 해 봄';

  @override
  String get exOwn => '직접 만듦';

  @override
  String get exArchived => '삭제됨';

  @override
  String get exAdd => '새 종목';

  @override
  String get exEdit => '종목 편집';

  @override
  String get exDelete => '종목 삭제';

  @override
  String get exFieldName => '이름';

  @override
  String get exFieldNameHint => '예: 케이블 Y 레이즈';

  @override
  String get exFieldMuscle => '근육 부위';

  @override
  String get exFieldPhoto => '사진';

  @override
  String get exPhotoChange => '변경';

  @override
  String get exPhotoRemove => '삭제';

  @override
  String get exPhotoNotSaved => '종목은 저장했지만 사진은 저장하지 못했어요. 사진을 다시 추가해 보세요.';

  @override
  String get exPhotoShow => '사진 보기';

  @override
  String get exPhotoPrivacy =>
      '이 휴대폰에만 남아요. 동기화되지 않고 이 앱의 백업과 내보내기에도 들어가지 않아요.';

  @override
  String get exFieldVideo => '영상 링크';

  @override
  String get exFieldVideoHint => 'YouTube 링크(선택)';

  @override
  String get exFieldMeasure => '측정 방식';

  @override
  String get exMeasureWeight => '무게 × 횟수';

  @override
  String get exMeasureTime => '시간';

  @override
  String get exMeasureText => '텍스트';

  @override
  String get exMeasureWeightHelp => '무게와 반복 횟수.';

  @override
  String get exMeasureTimeHelp => '횟수 대신 초. 예: 플랭크.';

  @override
  String get exMeasureTextHelp => '무게 대신 단어. 예: 밴드 색상.';

  @override
  String get exMeasureChoice => '목록';

  @override
  String get exMeasureChoiceHelp =>
      '세트마다 부하를 내 목록에서 골라요. 예: 밴드 색상. 횟수는 숫자로 기록해요.';

  @override
  String get choiceValues => '값(순서대로)';

  @override
  String get choiceLaterIs => '목록 아래로 갈수록';

  @override
  String get choiceHarder => '어려움';

  @override
  String get choiceEasier => '쉬움';

  @override
  String get choiceAdd => '값 추가';

  @override
  String get choiceNewHint => '새 값, 예: 초록';

  @override
  String get choiceLabelHint => '이름';

  @override
  String choiceRemove(String label) {
    return '$label 삭제';
  }

  @override
  String choiceColour(String label) {
    return '$label 색상';
  }

  @override
  String get choiceNoColour => '색상 없음';

  @override
  String get choiceEmpty => '고를 값을 순서대로 추가하세요.';

  @override
  String get choiceUseSaved => '저장된 목록 사용';

  @override
  String get choiceSave => '목록 저장';

  @override
  String get choiceSaveTitle => '이 목록 저장';

  @override
  String get choiceSaveBody => '저장한 목록은 모든 플랜에서 쓸 수 있어요. 플랜마다 사본이 따로 있어요.';

  @override
  String get choiceSaveName => '목록 이름';

  @override
  String choiceSaved(String name) {
    return '$name(으)로 저장했어요';
  }

  @override
  String get choiceBuiltIn => '기본 제공';

  @override
  String get choiceYourLists => '내 목록';

  @override
  String get choiceResistanceBands => '저항 밴드(색상)';

  @override
  String get choiceAssistanceBands => '보조 밴드(색상)';

  @override
  String choiceListSummary(int count, String direction) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '값 $count개 · $direction',
    );
    return '$_temp0';
  }

  @override
  String get choiceHarderDown => '아래로 갈수록 어려움';

  @override
  String get choiceEasierDown => '아래로 갈수록 쉬움';

  @override
  String choiceDeleteSaved(String name) {
    return '$name 삭제';
  }

  @override
  String get choicePick => '값 선택';

  @override
  String get choiceNoList => '이 종목에는 아직 목록이 없어요. 플랜에서 값을 추가하세요.';

  @override
  String get choiceClear => '지우기';

  @override
  String choiceTip(int reps, String from, String value) {
    return '지난번 $from(으)로 $reps회: $value 도전';
  }

  @override
  String get choiceRecordHardest => '가장 어려운 값';

  @override
  String get choiceRecordMostReps => '값별 최다 횟수';

  @override
  String get choiceProgressHint => '운동마다 가장 어려운 값이에요. 높을수록 어려워요.';

  @override
  String choiceRepsAt(int reps) {
    return '$reps회';
  }

  @override
  String get exNameRequired => '종목 이름을 입력하세요';

  @override
  String get exVideoInvalid => '링크가 아닌 것 같아요';

  @override
  String exDeleteTitle(String name) {
    return '$name 삭제할까요?';
  }

  @override
  String get exDeleteBody => '종목 목록에서 사라져요. 이 종목을 한 운동은 그대로 남아요.';

  @override
  String get exEmptyTitle => '아직 종목이 없어요';

  @override
  String get exEmptyBody => '프로그램을 가져오거나 직접 종목을 추가하세요.';

  @override
  String get exNoMatchTitle => '결과 없음';

  @override
  String get exNoMatchBody => '다른 이름으로 찾거나 필터를 지우세요.';

  @override
  String get exClearFilters => '필터 지우기';

  @override
  String get exWatchVideo => '영상 보기';

  @override
  String get exOpenVideo => '영상 열기';

  @override
  String get exCoachNote => '프로그램 메모';

  @override
  String get exAlternatives => '대체 종목';

  @override
  String get exNotes => '내 메모';

  @override
  String get exAddNote => '메모 추가';

  @override
  String get exEditNote => '메모 편집';

  @override
  String get exNoteHint => '의자 높이, 그립, 신경 쓸 점…';

  @override
  String get exNoNotes => '머신 설정, 그립, 다음에 기억할 점을 여기에 적어 두세요.';

  @override
  String get exNoteEdited => '수정됨';

  @override
  String get exDeleteNote => '메모 삭제';

  @override
  String exShowAllNotes(int count) {
    return '모두 보기($count)';
  }

  @override
  String get exShowLess => '간단히 보기';

  @override
  String get exRecords => '최고 기록';

  @override
  String get exRecordWeight => '가장 무거움';

  @override
  String get exRecordOneRm => '추정 1RM';

  @override
  String get exRecordReps => '최다 횟수';

  @override
  String get exRecordVolume => '최고 볼륨';

  @override
  String get exProgress => '성장';

  @override
  String get exChartOneRm => '추정 1RM';

  @override
  String get exChartTopSet => '톱 세트';

  @override
  String get exChartVolume => '볼륨';

  @override
  String get exChartNeedsData => '한 번 더 하면 여기에 추세가 나와요.';

  @override
  String get exChartNoData => '아직 기록한 무게가 없어요.';

  @override
  String get exHistory => '기록';

  @override
  String get exNoHistoryTitle => '아직 안 해 본 종목';

  @override
  String get exNoHistoryBody => '이 종목을 기록하면 모든 세트가 여기에 나와요.';

  @override
  String get histViewWorkouts => '운동';

  @override
  String get histViewCalendar => '달력';

  @override
  String get histViewProgress => '성장';

  @override
  String get histThisWeek => '이번 주';

  @override
  String get histThisMonth => '이번 달';

  @override
  String get histTotal => '합계';

  @override
  String histRecords(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '최고 기록 $count개',
    );
    return '$_temp0';
  }

  @override
  String get histUnfinished => '끝내지 않음';

  @override
  String get histEmptyTitle => '아직 운동이 없어요';

  @override
  String get histEmptyBody => '끝낸 운동이 모두 여기에 나와요. 세트, 최고 기록, 그동안의 성장도 볼 수 있어요.';

  @override
  String get histEmptyImport => '지난 운동 가져오기';

  @override
  String get histNoWorkoutThatDay => '이날은 운동이 없어요.';

  @override
  String get histPrevMonth => '이전 달';

  @override
  String get histNextMonth => '다음 달';

  @override
  String get histTrainingDays => '운동한 날';

  @override
  String get histPerWeek => '주당 일수';

  @override
  String get histStreak => '연속 주';

  @override
  String get histExercisesTrained => '종목';

  @override
  String get histWeeklyVolume => '주간 볼륨';

  @override
  String get histWeeklyVolumeSub => '무게 × 횟수, 최근 12주';

  @override
  String get histConsistency => '꾸준함';

  @override
  String get histConsistencySub => '주당 운동한 날';

  @override
  String histDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count일',
    );
    return '$_temp0';
  }

  @override
  String get histMuscleSets => '근육 부위별 세트';

  @override
  String get histRangeThisWeek => '이번 주';

  @override
  String get histRangeLastWeek => '지난주';

  @override
  String get histRangeFourWeeks => '4주';

  @override
  String get histMuscleFourWeeksSub => '최근 4주의 주간 평균';

  @override
  String get histMuscleNone => '이 기간에는 세트가 없어요.';

  @override
  String get actTitle => '활동';

  @override
  String get actWorkouts => '운동';

  @override
  String get actPerWeek => '주당';

  @override
  String get actCurrentRun => '현재 연속';

  @override
  String get actLongestRun => '최장 연속';

  @override
  String actWeeks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '주 연속',
    );
    return '$_temp0';
  }

  @override
  String get actYearEmpty => '이 해에는 운동이 없어요.';

  @override
  String get actTapDay => '지도에서 날짜를 탭하면 그날 운동이 보여요.';

  @override
  String actDaySets(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '본세트 $count개',
    );
    return '$_temp0';
  }

  @override
  String get actOlderYear => '이전 해';

  @override
  String get actNewerYear => '다음 해';

  @override
  String get actLegendHint => '본세트가 많을수록 진해요';

  @override
  String get actLegendFewer => '적음';

  @override
  String get actLegendMore => '많음';

  @override
  String actCardYear(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '올해 운동 $count회',
    );
    return '$_temp0';
  }

  @override
  String actCardRun(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count주 연속',
      zero: '이어지는 연속 기록 없음',
    );
    return '$_temp0';
  }

  @override
  String get volTitle => '근육별 볼륨';

  @override
  String get volRangeCustom => '직접 설정';

  @override
  String get volAveragePerWeek => '주간 평균';

  @override
  String get volMuscles => '근육';

  @override
  String get volSetsPerWeek => '주당 세트 · 이전 대비';

  @override
  String get volRangeHint =>
      '옅은 띠는 주 10~20세트예요. 근육을 키우려는 사람들이 많이 하는 범위예요. 정답이 아니라 참고용이고, 알맞은 양은 훈련에 따라 달라요.';

  @override
  String get volNotTrained => '이 기간에 운동하지 않음';

  @override
  String get volHowTitle => '세트 계산 방법';

  @override
  String get volHowBody =>
      '본세트는 종목의 주동근에 1세트, 보조근에 0.5세트로 계산해요. 드롭세트처럼 앞 세트에 이어지는 세트는 0.5세트이고, 웜업은 계산하지 않아요. 실패 지점까지 한 세트도 똑같이 계산해요.';

  @override
  String get volLegendUnit => '세트/주';

  @override
  String volSourcesTotal(String sets) {
    return '이 기간 $sets세트';
  }

  @override
  String get volSourcesNone => '이 기간에 이 근육을 쓴 종목이 없어요.';

  @override
  String get volSourcesExercises => '종목';

  @override
  String get volSourcesWorkouts => '운동';

  @override
  String volSets(String sets) {
    return '$sets세트';
  }

  @override
  String get volCardNone => '이번 주는 아직 세트가 없어요.';

  @override
  String volCardTop(String muscles) {
    return '이번 주: $muscles';
  }

  @override
  String get histDuration => '운동 시간';

  @override
  String get histSetsLabel => '세트';

  @override
  String get histVolume => '볼륨';

  @override
  String get histRecordsLabel => '최고 기록';

  @override
  String get histEditWorkout => '운동 편집';

  @override
  String get histDeleteWorkout => '운동 삭제';

  @override
  String get histDeleteTitle => '이 운동을 삭제할까요?';

  @override
  String histDeleteBody(int sets) {
    return '기록한 모든 세트($sets)도 삭제돼요. 되돌릴 수 없어요.';
  }

  @override
  String get histNotFound => '이 운동은 이제 없어요.';

  @override
  String get histNoteThatDay => '그날의 메모';

  @override
  String get histWorkoutDeleted => '운동을 삭제했어요';

  @override
  String get tabExercises => '종목';

  @override
  String get effortRir => 'RIR';

  @override
  String get effortRpe => 'RPE';

  @override
  String rpeTarget(String rpe) {
    return 'RPE $rpe';
  }

  @override
  String get editRpeTooltip => '강도 목표(RPE)';

  @override
  String get editRpeNone => 'RPE 없음';

  @override
  String get editRpeNoneLong => 'RPE 목표 없음';

  @override
  String get editRpeFailure => 'RPE 10 · 실패 지점까지';

  @override
  String tipDeloadBannerRpe(String rpe) {
    return '디로드 · RPE $rpe 이하. 오늘은 가볍게 하세요.';
  }

  @override
  String get genRpe => 'RPE 목표';

  @override
  String get smartTitle => '스마트 운동';

  @override
  String get smartTodayCard => '오늘 뭘 운동할까요?';

  @override
  String get smartTodayCardBody => '내 헬스장, 목표, 회복에 맞춘 운동';

  @override
  String get smartChoice => '오늘';

  @override
  String get smartChoiceAuto => '추천';

  @override
  String get smartChoiceMuscles => '근육 선택';

  @override
  String get smartMusclesTitle => '운동할 근육';

  @override
  String get smartMusclesDone => '완료';

  @override
  String get smartMusclesNone => '선택 안 함';

  @override
  String smartMusclesMore(String names, int count) {
    return '$names +$count';
  }

  @override
  String smartWhyAuto(String day) {
    return '$day 추천: 회복됐고 이번 주에 할 양이 가장 많이 남은 근육';
  }

  @override
  String smartWhySplit(String day) {
    return '$day 하는 날';
  }

  @override
  String get smartWhyMuscles => '직접 고른 근육';

  @override
  String smartTargetShort(int percent, int sets, int target) {
    return '$percent% · $sets/$target세트';
  }

  @override
  String get smartTargetLegend => '회복률 · 이번 주 본세트/주간 목표';

  @override
  String smartEstimate(int minutes, int available) {
    return '약 $minutes분 / $available분';
  }

  @override
  String get smartSupersets => '시간에 맞추려고 종목을 슈퍼세트로 묶었어요';

  @override
  String smartLoad(String weight, String unit) {
    return '$weight $unit';
  }

  @override
  String get smartLoadProgression => '다음 단계';

  @override
  String get smartLoadMax => '최고 세트 기준';

  @override
  String get smartLoadRelated => '비슷한 종목 기준';

  @override
  String get smartLoadStarter => '처음이니 가볍게';

  @override
  String smartFirstNote(String weight) {
    return '처음 하는 종목: $weight 정도로 시작해서 2회를 남길 수 있는 무게를 찾아보세요.';
  }

  @override
  String get smartActions => '종목 옵션';

  @override
  String smartSupersetTag(String group) {
    return '슈퍼세트 $group';
  }

  @override
  String get smartActionSets => '세트 수 변경';

  @override
  String get smartActionUp => '위로 이동';

  @override
  String get smartActionDown => '아래로 이동';

  @override
  String get smartActionLess => '덜 추천받기';

  @override
  String get smartActionNever => '다시 추천 안 함';

  @override
  String get smartSetsTitle => '본세트';

  @override
  String get smartAdd => '종목 추가';

  @override
  String get smartSaveRoutine => '루틴으로 저장';

  @override
  String get smartSaved => '내 루틴에 저장했어요';

  @override
  String smartLessDone(String name) {
    return '$name: 이제 덜 추천할게요';
  }

  @override
  String smartNeverDone(String name) {
    return '$name: 다시 추천하지 않을게요';
  }

  @override
  String get smartConditioning => '컨디셔닝';

  @override
  String smartConditioningLine(int minutes) {
    return '마무리 유산소 $minutes분';
  }

  @override
  String get smartCardioWarmUp => '웜업 유산소';

  @override
  String smartCardioWarmUpLine(int minutes) {
    return '웨이트 전에 가볍게 $minutes분';
  }

  @override
  String get smartCardioZone2 => '존 2 유산소';

  @override
  String smartCardioZone2Line(int minutes) {
    return '마무리로 존 2에서 편하게 $minutes분';
  }

  @override
  String get smartCardioAdd => '유산소 추가';

  @override
  String get smartCardioChoose => '이 운동의 유산소';

  @override
  String get smartCardioAuto => '목표에 맞춘 추천';

  @override
  String get smartCardioAutoHint => '목표와 가능한 시간에 맞춰 골라요';

  @override
  String get smartCardioWarmUpHint => '첫 종목 전에 가볍게 몇 분';

  @override
  String get smartCardioFinisherHint => '웨이트 후 짧고 강하게. 다리가 지쳤으면 가볍게';

  @override
  String get smartCardioZone2Hint => '지구력과 체지방 감량을 위해 편하게 15~20분';

  @override
  String get smartCardioNone => '유산소 없음';

  @override
  String get smartAdaptedTitle => '오늘 프로그램을 이 헬스장에 맞게 조정';

  @override
  String smartAdaptedBody(String day, String program, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$program의 $day: 같은 근육, 같은 세트로, 종목 $count개를 이 헬스장에 있는 것으로 바꿨어요.',
    );
    return '$_temp0';
  }

  @override
  String smartAdaptedPaused(String day, String program) {
    return '$program의 $day: 프로그램이 일시 정지 중이라 별도 운동으로 진행해요.';
  }

  @override
  String smartAdaptedSwap(String from, String to) {
    return '$from → $to';
  }

  @override
  String get smartAdaptedStart => '조정한 운동 시작';

  @override
  String get smartProfileHint => '목표와 경력을 설정하면 더 잘 맞는 운동을 받아요';

  @override
  String smartGoal(String goal) {
    return '목표: $goal';
  }

  @override
  String smartWorkoutName(String title) {
    return '스마트 · $title';
  }

  @override
  String get profileTitle => '운동 프로필';

  @override
  String get profileGoal => '목표';

  @override
  String get profileGoalLoseFat => '체지방 감량';

  @override
  String get profileGoalGeneralFitness => '전반적인 체력';

  @override
  String get profileGoalBuildMuscle => '근육 키우기';

  @override
  String get profileGoalGetStronger => '근력 키우기';

  @override
  String get profileLevel => '운동 경력';

  @override
  String get profileLevelBeginner => '초급';

  @override
  String get profileLevelIntermediate => '중급';

  @override
  String get profileLevelAdvanced => '상급';

  @override
  String get profileDays => '주당 일수';

  @override
  String get profileMinutes => '평소 운동 시간';

  @override
  String get profileSplit => '분할';

  @override
  String get profileSplitAuto => '자동';

  @override
  String get profileSplitFullBody => '전신';

  @override
  String get profileSplitUpperLower => '상체 / 하체';

  @override
  String get profileSplitPushPullLegs => '밀기 / 당기기 / 하체';

  @override
  String profileSplitAutoHint(String split, int days) {
    return '자동: 주 $days일이면 $split';
  }

  @override
  String get profileRir => '본세트 강도 목표';

  @override
  String get profileRirHint => '본세트에 RIR(또는 RPE) 목표가 생겨요. 웜업에는 없어요.';

  @override
  String get profileVariety => '종목 다양성';

  @override
  String get profileVarietyLow => '낮음';

  @override
  String get profileVarietyMedium => '보통';

  @override
  String get profileVarietyHigh => '높음';

  @override
  String get profileVarietyHint => '낮으면 늘 하던 종목을 유지하고, 높으면 매번 바꿔요';

  @override
  String get profileExercises => '종목 선호';

  @override
  String get profileExercisesEmpty => '스마트 운동에서 종목을 표시하세요: 즐겨찾기, 덜 자주, 안 함.';

  @override
  String get profilePrefFavorite => '즐겨찾기';

  @override
  String get profilePrefLess => '덜 자주';

  @override
  String get profilePrefNever => '안 함';

  @override
  String get profilePrefClear => '선호 없음';

  @override
  String get profileSettingsGroup => '훈련';

  @override
  String profileSettingsSubtitle(String goal, int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$goal · 주 $days일',
    );
    return '$_temp0';
  }

  @override
  String get settingsDistanceUnit => '거리 단위';

  @override
  String get settingsDistanceKm => '킬로미터(km)';

  @override
  String get settingsDistanceMi => '마일(mi)';

  @override
  String get settingsWeightStep => '추천 무게 간격';

  @override
  String get settingsWeightStepUsual => '자동';

  @override
  String get settingsWeightStepHint =>
      '추천 무게(웜업, 증량, 스마트 운동, 워치)를 이 간격에 맞춰 반올림해요. 1 kg으로 두면 17.5 kg은 추천하지 않아요. 자동은 헬스장의 무게, 없으면 내 원판, 그것도 없으면 2.5 kg(5 lb)을 써요. 헬스장에 등록된 무게가 항상 우선이에요. 무게는 언제든 직접 입력할 수 있고 기록은 바뀌지 않아요.';

  @override
  String get settingsDistanceHint =>
      '거리는 항상 미터로 저장돼요. 단위를 고르기 전에는 무게 단위를 따라가요.';

  @override
  String get settingsTrackEffort => '강도 기록(RIR/RPE)';

  @override
  String get settingsTrackEffortOn => '플랜에 목표가 있는 본세트에서 몇 회를 더 할 수 있었는지 물어봐요.';

  @override
  String get settingsTrackEffortOff =>
      '앱과 워치 모두에서 강도 열, 목표, 질문이 나오지 않아요. 성장은 횟수와 무게로 판단해요. 이전에 기록한 강도는 그대로 남아요.';

  @override
  String get planEffortLabel => '강도 기록(RIR/RPE)';

  @override
  String get planEffortSetting => '설정과 동일';

  @override
  String get planEffortOn => '켜기';

  @override
  String get planEffortOff => '끄기';

  @override
  String get planEffortSettingOnHelp => '설정을 따라요. 지금은 켜져 있어요.';

  @override
  String get planEffortSettingOffHelp => '설정을 따라요. 지금은 꺼져 있어요.';

  @override
  String get planEffortOnHelp => '설정과 관계없이 여기서는 본세트에 강도를 표시하고 물어봐요.';

  @override
  String get planEffortOffHelp =>
      '여기서는 강도 목표도 질문도 없어요. 성장은 횟수와 무게로 판단해요. 이미 정한 목표는 저장돼 있어요.';

  @override
  String get settingsEffortScale => '강도 척도';

  @override
  String get settingsEffortRir => 'RIR';

  @override
  String get settingsEffortRpe => 'RPE';

  @override
  String get settingsEffortHint =>
      'RIR은 더 할 수 있는 횟수, RPE는 힘든 정도를 10점 만점으로 나타내요. RPE는 10에서 RIR을 뺀 값이라 RIR 2는 RPE 8이에요. 바꿔도 표시와 입력 방식만 달라지고 기록은 그대로예요.';

  @override
  String get columnTime => '시간';

  @override
  String cardioPace(String pace, String unit) {
    return '$pace /$unit';
  }

  @override
  String cardioSpeed(String speed, String unit) {
    return '$speed $unit/h';
  }

  @override
  String get cardioTimeHint => '분:초';

  @override
  String get stopwatchStart => '스톱워치 시작';

  @override
  String get stopwatchStop => '스톱워치 정지';

  @override
  String get inputCardio => '유산소';

  @override
  String get inputDistance => '시간 + 거리';

  @override
  String get exMeasureDistance => '시간과 거리';

  @override
  String get exMeasureDistanceHelp =>
      '달리기, 자전거, 로잉 같은 유산소예요. 페이스와 속도는 자동으로 계산해요.';

  @override
  String get editCardioTimeHint => '시간, 예: 20:00';

  @override
  String editDistanceHint(String unit) {
    return '거리($unit)';
  }

  @override
  String get exRecordDistance => '최장 거리';

  @override
  String get exRecordDuration => '최장 시간';

  @override
  String get exRecordPace => '최고 페이스';

  @override
  String get exChartDistance => '거리';

  @override
  String get exChartDuration => '시간';

  @override
  String get exChartPace => '페이스';

  @override
  String get exChartNoCardio => '아직 기록한 시간이나 거리가 없어요.';

  @override
  String get summaryDistance => '거리';

  @override
  String get summaryCardioTime => '유산소 시간';

  @override
  String get histDistance => '거리';

  @override
  String get webToolsTitle => 'MCP와 API';

  @override
  String get webToolsSubtitle => '웹에서 어시스턴트를 연결하거나 API 키를 만드세요';

  @override
  String get webToolsFailed => '웹페이지를 열지 못했어요. 온라인 상태에서 다시 시도하세요.';

  @override
  String get cardioTitle => '유산소';

  @override
  String get cardioTodayTitle => '오늘의 유산소';

  @override
  String get cardioWeekTitle => '이번 주';

  @override
  String get cardioProgressTitle => '유산소 성장';

  @override
  String get cardioStartSession => '세션 시작';

  @override
  String get cardioOptional => '선택';

  @override
  String get cardioSettingsTitle => '유산소 설정';

  @override
  String get cardioSettingsOpen => '유산소 설정';

  @override
  String cardioSessionTitle(String type, String modality) {
    return '$type · $modality';
  }

  @override
  String cardioMinutes(int minutes) {
    return '$minutes분';
  }

  @override
  String get cardioModRun => '야외 달리기';

  @override
  String get cardioModTreadmill => '트레드밀';

  @override
  String get cardioModRowing => '로잉머신';

  @override
  String get cardioModBike => '실내 자전거';

  @override
  String get cardioModAirBike => '에어바이크';

  @override
  String get cardioModElliptical => '일립티컬';

  @override
  String get cardioModStairs => '천국의 계단';

  @override
  String get cardioModSkiErg => '스키에르그';

  @override
  String get cardioModJumpRope => '줄넘기';

  @override
  String get cardioModWalk => '걷기';

  @override
  String get cardioTypeEasy => '편하게';

  @override
  String get cardioTypeLong => '장거리';

  @override
  String get cardioTypeTempo => '템포';

  @override
  String get cardioTypeIntervals => '인터벌';

  @override
  String get cardioTypeHills => '언덕';

  @override
  String get cardioTypeHiit => 'HIIT';

  @override
  String get cardioTypeRecoveryWalk => '회복 걷기';

  @override
  String get cardioTypeRunWalk => '달리기/걷기';

  @override
  String get cardioSegWarmup => '웜업';

  @override
  String get cardioSegSteady => '일정하게';

  @override
  String get cardioSegWork => '운동';

  @override
  String get cardioSegRecovery => '회복';

  @override
  String get cardioSegCooldown => '쿨다운';

  @override
  String get cardioSegRun => '달리기';

  @override
  String get cardioSegWalk => '걷기';

  @override
  String cardioEffort(int effort) {
    return '강도 $effort/10';
  }

  @override
  String cardioZone(int zone) {
    return '존 $zone';
  }

  @override
  String cardioIncline(String incline) {
    return '경사 $incline %';
  }

  @override
  String cardioRepeats(int count, String what) {
    return '$count × $what';
  }

  @override
  String get cardioWhyHard => '이번 주에 힘든 세션을 할 차례예요.';

  @override
  String get cardioWhyEasy => '편한 유산소가 기초 체력을 길러 줘요.';

  @override
  String get cardioWhyLegs => '웨이트로 다리가 아직 지쳐 있어서 오늘은 다리를 아끼며 편하게 해요.';

  @override
  String get cardioWhyBeforeKey => '중요한 일정이 다가와서 오늘은 다리를 아끼며 편하게 해요.';

  @override
  String get cardioWhyPlanned => '오늘 계획에 있어요.';

  @override
  String get cardioWhyAfterHard => '어제 힘들었으니 오늘은 편하게 해요.';

  @override
  String get cardioWhyWeekDone => '이번 주 유산소는 다 했어요. 이건 추가예요.';

  @override
  String get cardioWhyRunWalk => '달리기/걷기 플랜의 다음 단계예요.';

  @override
  String get cardioPacesOwn => '최근 결과로 계산한 페이스';

  @override
  String get cardioPacesDefault => '달리기를 기록하기 전까지는 초보자 페이스';

  @override
  String get cardioByEffort => '체감 강도로 하세요. 거리가 있는 세션을 기록하면 페이스가 나와요';

  @override
  String cardioWeekSessions(int done, int total) {
    return '$total회 중 $done회';
  }

  @override
  String cardioWeekMinutes(int done, int total) {
    return '$done/$total분';
  }

  @override
  String cardioWeekStreak(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '지금까지 $count주 연속',
      zero: '첫 주',
    );
    return '$_temp0';
  }

  @override
  String get cardioMixHard => '힘들게';

  @override
  String get cardioMixEasy => '편하게';

  @override
  String get cardioTrainOn => '사용할 기구';

  @override
  String get cardioSuggested => '추천';

  @override
  String get cardioGoal => '목표';

  @override
  String get cardioGoalLoseFat => '체지방 감량';

  @override
  String get cardioGoalFitness => '전반적인 체력';

  @override
  String get cardioGoalMuscle => '근육 키우기';

  @override
  String get cardioGoalStrength => '근력 키우기';

  @override
  String get cardioFocus => '달리기 목표';

  @override
  String get cardioFocusKeepFit => '체력 유지';

  @override
  String get cardioFocusBeginner => '달리기 입문';

  @override
  String get cardioFocus5k => '5 km';

  @override
  String get cardioFocus10k => '10 km';

  @override
  String get cardioFavouriteAny => '상관없음';

  @override
  String get cardioActivitiesIDo => '내가 하는 활동';

  @override
  String get cardioActivitiesIDoLine => '이 활동만 추천하고 계획해요. 다른 활동도 직접 시작할 수 있어요.';

  @override
  String get cardioActivitiesAll => '전체';

  @override
  String cardioActivitiesAllBut(String name) {
    return '$name 외 전부';
  }

  @override
  String cardioActivitiesCount(int done, int all) {
    return '$done/$all';
  }

  @override
  String get cardioSettingsRowAll => '모든 활동';

  @override
  String cardioSettingsRowCount(int done, int all) {
    return '활동 $all개 중 $done개';
  }

  @override
  String get cardioSave => '저장';

  @override
  String cardioSegmentOf(int index, int total) {
    return '구간 $index/$total';
  }

  @override
  String cardioNextSegment(String what) {
    return '다음: $what';
  }

  @override
  String get cardioLastSegment => '마지막 구간';

  @override
  String get cardioTimerStart => '시작';

  @override
  String get cardioTimerPause => '일시 정지';

  @override
  String get cardioTimerResume => '재개';

  @override
  String get cardioTimerNext => '다음';

  @override
  String get cardioTimerDone => '모든 구간 완료';

  @override
  String cardioTimerLeft(String time) {
    return '$time 남음';
  }

  @override
  String cardioTimerGo(String distance) {
    return '$distance 가기';
  }

  @override
  String get cardioDetails => '상세';

  @override
  String get cardioDetailsTitle => '유산소 상세';

  @override
  String get cardioDetailsFor => '대상';

  @override
  String get cardioWholeSession => '전체 세션';

  @override
  String cardioSegmentNumber(int index) {
    return '구간 $index';
  }

  @override
  String get cardioInclineField => '경사 %';

  @override
  String get cardioLevelField => '레벨';

  @override
  String get cardioCadenceField => '케이던스';

  @override
  String get cardioStrokeRateField => '스트로크 속도';

  @override
  String get cardioHeartRateField => '평균 심박수';

  @override
  String get cardioCaloriesField => '칼로리';

  @override
  String get cardioDetailsSaved => '상세 정보를 저장했어요';

  @override
  String get cardioStatsTime => '주당 시간';

  @override
  String get cardioStatsDistance => '주당 거리';

  @override
  String get cardioStatsPace => '페이스';

  @override
  String get cardioStatsBest => '최고 성적';

  @override
  String get cardioStatsLongest => '최장';

  @override
  String get cardioStatsFarthest => '최장 거리';

  @override
  String get cardioStatsByModality => '종류별';

  @override
  String cardioStatsSessions(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '세션 $count회',
    );
    return '$_temp0';
  }

  @override
  String get cardioNoHistory => '아직 유산소 기록이 없어요';

  @override
  String get cardioNoHistoryBody => '오늘 세션을 하면 여기에 성장이 나와요.';

  @override
  String cardioHistoryCardLine(int minutes) {
    return '이번 주 유산소 $minutes분';
  }

  @override
  String get cardioHistoryCardNone => '이번 주는 아직 유산소 없음';

  @override
  String cardioDistanceLabel(String distance) {
    return '$distance';
  }

  @override
  String get cardioHalfMarathon => '하프 마라톤';

  @override
  String get cardioStartFailed => '세션을 시작하지 못했어요';

  @override
  String get cardioModSwim => '수영';

  @override
  String get cardioModCycle => '야외 자전거';

  @override
  String get cardioModHike => '등산';

  @override
  String get cardioModOther => '기타 활동';

  @override
  String get cardioPacesDefaultSwim => '수영을 기록하기 전까지는 초보자 페이스';

  @override
  String get cardioElevationField => '상승 고도(m)';

  @override
  String get cardioPoolField => '수영장 길이(m)';

  @override
  String get cardioLapsField => '랩 수';

  @override
  String get cardioStrokeField => '영법';

  @override
  String get cardioEffortField => '강도(1~10)';

  @override
  String get cardioStrokeFreestyle => '자유형';

  @override
  String get cardioStrokeBreaststroke => '평영';

  @override
  String get cardioStrokeBackstroke => '배영';

  @override
  String get cardioStrokeButterfly => '접영';

  @override
  String get cardioStrokeMixed => '혼합';

  @override
  String get cardioLogSession => '세션 기록';

  @override
  String get cardioLogTitle => '세션 기록';

  @override
  String get cardioLogActivity => '활동';

  @override
  String get cardioLogName => '어떤 활동을 했나요?';

  @override
  String get cardioLogNameHint => '축구, 테니스, 요가, 클라이밍…';

  @override
  String get cardioLogTime => '시간(분 또는 1:05:00)';

  @override
  String cardioLogDistance(String unit) {
    return '거리($unit)';
  }

  @override
  String get cardioLogToday => '오늘';

  @override
  String get cardioLogYesterday => '어제';

  @override
  String get cardioLogMissing => '걸린 시간을 입력하세요.';

  @override
  String get cardioLogNameMissing => '활동 이름을 입력하세요.';

  @override
  String cardioLogSaved(String name) {
    return '$name: 기록했어요';
  }

  @override
  String get cardioLogFailed => '세션을 기록하지 못했어요. 다시 시도하세요.';

  @override
  String get tipDeloadBannerPlain => '디로드 · 오늘은 가볍게 하세요.';

  @override
  String tipIntroBanner(String rir) {
    return '적응 주 · RIR $rir 이상. 실패 지점까지 여유를 충분히 남기세요.';
  }

  @override
  String tipIntroBannerRpe(String rpe) {
    return '적응 주 · RPE $rpe 이하. 실패 지점까지 여유를 충분히 남기세요.';
  }

  @override
  String get tipIntroBannerPlain => '적응 주 · 실패 지점까지 여유를 충분히 남기세요.';

  @override
  String get tipIntro => '적응 주, 증량 없음';

  @override
  String rirAtLeast(String rir) {
    return 'RIR $rir+';
  }

  @override
  String rpeAtMost(String rpe) {
    return 'RPE ≤$rpe';
  }

  @override
  String get weekKindTitle => '주 유형';

  @override
  String get weekKindNormal => '일반';

  @override
  String get weekKindIntro => '적응';

  @override
  String get weekKindDeload => '디로드';

  @override
  String get weekKindNormalHelp => '플랜의 강도 목표대로 운동해요. 성장을 기록해요.';

  @override
  String get weekKindIntroHelp =>
      '가벼운 첫 주예요. 강도 목표보다 여유를 많이 남기세요. 미달로 치지 않고 무게도 늘지 않아요.';

  @override
  String get weekKindDeloadHelp => '회복을 위한 가벼운 주예요. 무게를 낮추고, 미달이나 퇴보로 치지 않아요.';

  @override
  String get weekKindLooksLighter => '이번 주 목표가 지난주보다 가벼워요. 디로드인가요?';

  @override
  String weekKindThisWeek(String unit) {
    String _temp0 = intl.Intl.selectLogic(unit, {'cycle': '사이클', 'other': '주'});
    return '이번 $_temp0';
  }

  @override
  String get historyIntroWeekNote => '적응 주에 한 운동: 성장으로 계산하지 않아요.';

  @override
  String get historyDeloadWeekNote => '디로드 주에 한 운동: 성장으로 계산하지 않아요.';

  @override
  String weeklyProgressEasy(String kind) {
    return '$kind 주';
  }

  @override
  String get editLoggedSet => '세트 편집';

  @override
  String get gpsTrack => 'GPS로 기록';

  @override
  String get gpsTrackWhy =>
      '거리를 재고 경로를 그려요. 위치는 이 세션을 기록하는 동안에만 읽고, 경로는 이 휴대폰에만 남아요.';

  @override
  String get gpsAskFailed => 'GPS로 기록하려면 위치 접근이 필요해요.';

  @override
  String get gpsDenied => 'Sore Today의 위치 접근이 꺼져 있어요. 설정에서 허용하거나 거리를 직접 기록하세요.';

  @override
  String get gpsReduced => '정확한 위치가 꺼져 있어 경로가 크게 어긋나요. 설정에서 켜거나 거리를 직접 기록하세요.';

  @override
  String get gpsServicesOff => '이 휴대폰의 위치 서비스가 꺼져 있어요. 설정에서 켜거나 거리를 직접 기록하세요.';

  @override
  String get gpsNoBackground =>
      '이 휴대폰은 화면이 잠기면 경로를 기록하지 않아요. Sore Today를 열어 두거나 거리를 직접 기록하세요.';

  @override
  String get gpsLost => '위치 접근이 꺼져 GPS가 멈췄어요. 나머지는 직접 기록하세요.';

  @override
  String get gpsOpenSettings => '설정 열기';

  @override
  String get gpsByHand => '직접 기록';

  @override
  String get gpsAutoPause => '멈추면 자동 일시 정지';

  @override
  String get gpsAutoPaused => '자동 일시 정지됨';

  @override
  String get gpsWaiting => 'GPS 기다리는 중…';

  @override
  String get gpsWeak => 'GPS 신호 약함';

  @override
  String get gpsOk => 'GPS';

  @override
  String get gpsDistance => '거리';

  @override
  String get gpsMovingTime => '이동 시간';

  @override
  String get gpsPace => '페이스';

  @override
  String get gpsAvgPace => '평균 페이스';

  @override
  String get gpsSpeed => '속도';

  @override
  String get gpsAvgSpeed => '평균 속도';

  @override
  String get gpsClimb => '상승';

  @override
  String gpsMeters(int meters) {
    return '$meters m';
  }

  @override
  String gpsToGo(String distance) {
    return '$distance 남음';
  }

  @override
  String get gpsNotificationTitle => '경로 기록 중';

  @override
  String get gpsNotificationText => 'Sore Today가 활동을 기록하려고 GPS를 사용 중이에요.';

  @override
  String get gpsRoute => '경로';

  @override
  String get gpsSplits => '스플릿';

  @override
  String gpsSplitKm(int number) {
    return '$number km';
  }

  @override
  String gpsSplitMile(int number) {
    return '$number마일';
  }

  @override
  String get gpsRoutesTitle => 'GPS 경로';

  @override
  String gpsRoutesHint(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '이 휴대폰에 경로 $count개',
      zero: '이 휴대폰에 경로 없음',
    );
    return '$_temp0. 거리, 시간, 상승 고도, 스플릿만 동기화돼요.';
  }

  @override
  String get gpsDeleteRoutes => '모든 경로 삭제';

  @override
  String get gpsDeleteRoutesBody =>
      '활동 지도가 이 휴대폰에서 영구히 삭제돼요. 거리, 시간, 상승 고도, 스플릿은 기록에 남아요.';

  @override
  String get gpsRoutesInBackup => '백업에 경로 포함';

  @override
  String get gpsRoutesInBackupHint =>
      '꺼짐: 백업에 거리, 시간, 상승 고도, 스플릿만 들어가고 어디로 갔는지는 들어가지 않아요.';

  @override
  String get heartRateTitle => '심박수';

  @override
  String get heartZonesTitle => '심박 존';

  @override
  String get heartZonesAutomatic => '자동';

  @override
  String get heartZonesManual => '직접 설정';

  @override
  String get heartZonesUnknown => '아직 알 수 없음';

  @override
  String get heartZonesUnknownHint =>
      '안정 시 심박수를 가져오려면 Apple 건강을 연결하고, 태어난 해나 최대 심박수를 입력하세요.';

  @override
  String heartZonesZone2(String range) {
    return '존 2: $range';
  }

  @override
  String heartZoneName(int zone) {
    return '존 $zone';
  }

  @override
  String get heartZonesFrom => '계산 기준';

  @override
  String get heartZonesBirthYear => '태어난 해';

  @override
  String get heartZonesMax => '최대 심박수';

  @override
  String get heartZonesMaxHint => '비워 두면 나이로 추정해요.';

  @override
  String get heartZonesOwn => '나만의 존';

  @override
  String get heartZonesOwnHint =>
      '존 2~5의 최저 심박수, 예: 133,146,159,172. 비워 두면 자동이에요.';

  @override
  String get heartZoneAlerts => 'Apple Watch 존 알림';

  @override
  String get heartZoneAlertsHint => '구간의 목표 존을 20초 벗어나면 손목에 진동으로 알려요.';

  @override
  String get devicesTitle => '기기';

  @override
  String get devicesSignalLive => '기기: 연결 중';

  @override
  String get devicesSignalTrouble => '기기: 응답 없음';

  @override
  String get devicesSignalOff => '기기: 연결 안 됨';

  @override
  String get devicesWatch => 'Apple Watch';

  @override
  String get devicesWatchUses => '세트와 휴식 타이머';

  @override
  String get devicesWatchUsesHeart => '세트, 휴식 타이머, 심박수';

  @override
  String get devicesStrapUses => '심박수';

  @override
  String get devicesStrapUsesWatch => '심박수, 워치에도 표시';

  @override
  String get devicesLive => '실시간';

  @override
  String get devicesNotResponding => '응답 없음';

  @override
  String get devicesNotRespondingHint =>
      '워치 앱이 닫혔거나, 워치가 범위를 벗어났거나 손목에 없어요. 워치에 기록한 내용은 다시 연결되면 들어와요.';

  @override
  String get devicesNotOpen => '열려 있지 않음';

  @override
  String get devicesNotOpenHint => '워치에서 앱을 열면 이 운동을 볼 수 있어요.';

  @override
  String get devicesConnecting => '연결 중…';

  @override
  String get devicesNoHeartRate => '심박수 없음';

  @override
  String get devicesNoHeartRateHint =>
      '연결됐지만 심박이 들어오지 않아요. 패드를 적시고 스트랩이 몸에 잘 붙어 있는지 확인하세요.';

  @override
  String get devicesLost => '연결 끊김';

  @override
  String get devicesLostHint => '자동으로 다시 연결돼요. 스트랩을 착용한 채 휴대폰 가까이에 있으세요.';

  @override
  String devicesBpm(int bpm) {
    return '$bpm bpm';
  }

  @override
  String devicesBattery(int percent) {
    return '배터리 $percent%';
  }

  @override
  String get devicesOpenOnWatch => '워치에서 열기';

  @override
  String get devicesOpenAsked => '워치에 운동을 열도록 요청했어요.';

  @override
  String get devicesOpenFailed => '워치에 연결하지 못했어요.';

  @override
  String get devicesStrapSettings => '심박수 설정';

  @override
  String get watchLiveTitle => 'Apple Watch 실시간';

  @override
  String get watchLiveWaiting => 'Apple Watch 기다리는 중…';

  @override
  String get watchLivePause => '일시 정지';

  @override
  String get watchLiveResume => '재개';

  @override
  String get watchLiveNext => '다음 구간';

  @override
  String get watchLiveEnd => '종료';

  @override
  String watchLiveZone(int zone) {
    return '존 $zone';
  }

  @override
  String watchLiveLeft(String amount) {
    return '$amount 남음';
  }

  @override
  String watchLiveOf(int segment, int segments) {
    return '$segment/$segments';
  }

  @override
  String get watchLivePaused => '일시 정지됨';

  @override
  String get watchLiveEstimate => '추정';

  @override
  String get cardioStatsZones => '심박 존별 시간';

  @override
  String cardioStatsOnTarget(int percent) {
    return '계획한 존 시간의 $percent% 달성';
  }

  @override
  String get heartRateSourceTitle => '심박수 출처';

  @override
  String get heartRateSourceAutomatic => '자동';

  @override
  String get heartRateSourceWatch => 'Apple Watch';

  @override
  String get heartRateSourceStrap => '블루투스 스트랩';

  @override
  String get heartRateSourceNone => '없음';

  @override
  String heartRateUsingStrap(String strap) {
    return '$strap 사용 중. 스트랩을 빼면 Apple Watch';
  }

  @override
  String get heartRateUsingWatch => 'Apple Watch 사용 중. 여기서 연결한 스트랩이 우선이에요';

  @override
  String get heartRateUsingWatchOnly => '스트랩을 착용해도 Apple Watch만';

  @override
  String heartRateUsingStrapOnly(String strap) {
    return '$strap만 사용. 빼면 심박수 없음';
  }

  @override
  String get heartRateNoStrap => '아래에서 스트랩을 연결하세요';

  @override
  String get heartRateUsingNone => '운동 중 심박수 없음';

  @override
  String get strapTitle => '블루투스 스트랩';

  @override
  String get strapForget => '등록 해제';

  @override
  String get strapFind => '스트랩 찾기';

  @override
  String get strapFindHint => 'Polar, Garmin, Wahoo 또는 표준 심박 스트랩';

  @override
  String get strapConnected => '연결됨';

  @override
  String get strapConnecting => '연결 중…';

  @override
  String get strapDisconnected => '연결 안 됨';

  @override
  String get strapNotUsed => '사용 안 함';

  @override
  String get strapScanFailed => '블루투스가 꺼져 있거나 Sore Today에 허용되지 않았어요';

  @override
  String get strapSearching => '찾는 중… 스트랩을 착용해 깨워 주세요';

  @override
  String get strapTapToPair => '연결할 스트랩을 탭하세요';

  @override
  String strapSignal(int bars) {
    return '신호 $bars/4';
  }

  @override
  String get watchConflictTitle => 'Apple Watch에서 온 운동';

  @override
  String watchConflictBody(String name) {
    return '이 휴대폰에 다른 운동이 열려 있을 때 워치에서 $name 운동을 시작했어요. 둘 다 유지할까요, 아니면 워치의 세트를 여기 열린 운동에 합칠까요?';
  }

  @override
  String get watchConflictKeepBoth => '둘 다 유지';

  @override
  String get watchConflictMerge => '합치기';

  @override
  String get cardioChooseActivity => '활동 선택';

  @override
  String get cardioChooseActivityLine => '목표를 정하거나 그냥 시작하거나, 모든 활동';

  @override
  String cardioGroupAtGym(String gym) {
    return '$gym에서';
  }

  @override
  String get cardioGroupMachines => '머신';

  @override
  String get cardioGroupNoEquipment => '기구 필요 없음';

  @override
  String get cardioGroupElsewhere => '이 헬스장에는 없음';

  @override
  String get cardioGroupSkipped => '내 활동에 없음';

  @override
  String get cardioGroupElsewhereLine => '다른 곳에 있을 때를 위해 보여 줘요';

  @override
  String get cardioGoalTitle => '목표';

  @override
  String get cardioGoalNone => '목표 없음';

  @override
  String get cardioGoalTime => '시간';

  @override
  String get cardioGoalDistance => '거리';

  @override
  String get cardioGoalNoneLine => '끝낼 때까지 계속돼요.';

  @override
  String get cardioGoalCustom => '직접 설정';

  @override
  String get cardioGoalMinutesField => '분';

  @override
  String cardioGoalDistanceField(String unit) {
    return '거리($unit)';
  }

  @override
  String get cardioGoalInvalid => '0보다 큰 숫자를 입력하세요.';

  @override
  String get cardioGoalStart => '시작';

  @override
  String get cardioGoalUnmeasuredLine => '여기서는 거리를 잴 수 없어요. 머신에 표시되면 끝내세요.';

  @override
  String cardioFreeName(String activity, String goal) {
    return '$activity · $goal';
  }

  @override
  String cardioGoalOf(String goal) {
    return '목표 $goal';
  }

  @override
  String get cardioGoalOpenLive => '목표 없음: 원할 때 끝내세요';

  @override
  String get cardioGoalReached => '목표 달성. 계속하거나 끝내세요.';

  @override
  String get cardioGoalElapsed => '경과';

  @override
  String get cardioTimerFinish => '끝내기';

  @override
  String get cardioGoalDone => '세션 완료. 운동을 끝내면 저장돼요.';

  @override
  String get cardioSuggestedToday => '오늘의 추천';

  @override
  String get cardioActivitiesTitle => '활동 시작';

  @override
  String get cardioActivitiesLine => '그냥 시작하거나, 목표를 정하거나, 앱의 안내를 받으세요.';

  @override
  String get cardioMoreActivities => '활동 더 보기';

  @override
  String get cardioFewerActivities => '활동 간단히 보기';

  @override
  String get cardioWayJustGo => '그냥 시작';

  @override
  String get cardioWayGoal => '목표 설정';

  @override
  String get cardioWayGuided => '직접 구성';

  @override
  String get cardioJustGoLine => '바로 시작돼요. 앱은 시간, 거리, 심박수만 재요.';

  @override
  String get cardioJustGoLineNoDistance => '바로 시작돼요. 앱은 시간과 심박수만 재요.';

  @override
  String get cardioGoalWayLine => '남은 양을 보여 줘요. 지켜야 할 페이스나 존은 없어요.';

  @override
  String get cardioGuidedShorter => '짧게';

  @override
  String get cardioGuidedLonger => '길게';

  @override
  String get cardioIntentFatBurn => '지방 연소';

  @override
  String get cardioIntentEndurance => '지구력';

  @override
  String get cardioIntentTempo => '템포';

  @override
  String get cardioIntentIntervals => '인터벌';

  @override
  String cardioRangeBpm(int low, int high) {
    return '$low~$high bpm';
  }

  @override
  String cardioRangeUpTo(int high) {
    return '$high bpm까지';
  }

  @override
  String cardioRangeFrom(int low) {
    return '$low bpm 이상';
  }

  @override
  String get cardioTalkFull => '긴 문장으로 말할 수 있어요';

  @override
  String get cardioTalkShort => '짧은 문장으로 말할 수 있어요';

  @override
  String get cardioTalkFew => '한 번에 몇 마디만 할 수 있어요';

  @override
  String get cardioTalkNone => '말하기 힘들 정도예요';

  @override
  String get cardioRangeWordsNote => '심박수 출처나 존이 없으면 범위를 체감으로 알려 줘요.';

  @override
  String cardioGuidedName(String intent, int minutes) {
    return '$intent · $minutes분';
  }

  @override
  String get builderStartFrom => '시작 구성';

  @override
  String get builderTemplateCustom => '직접 설정';

  @override
  String get builderBlocks => '블록';

  @override
  String builderTotal(String time) {
    return '총 $time';
  }

  @override
  String get builderAddBlock => '블록 추가';

  @override
  String get builderIntervalSet => '인터벌 세트';

  @override
  String builderIntervalTitle(int rounds, String work, String rest) {
    return '$rounds × $work / $rest';
  }

  @override
  String get builderWork => '운동';

  @override
  String get builderRest => '휴식';

  @override
  String get builderRounds => '라운드';

  @override
  String get builderFewerRounds => '라운드 줄이기';

  @override
  String get builderMoreRounds => '라운드 늘리기';

  @override
  String get builderRestAfterLast => '마지막 라운드 후 휴식';

  @override
  String get builderByTime => '시간';

  @override
  String get builderByDistance => '거리';

  @override
  String get builderTarget => '목표';

  @override
  String builderZone(int zone) {
    return '존 $zone';
  }

  @override
  String builderZones(int from, int to) {
    return '존 $from~$to';
  }

  @override
  String builderZoneChip(int zone) {
    return 'Z$zone';
  }

  @override
  String builderZonesChip(int from, int to) {
    return 'Z$from~$to';
  }

  @override
  String get builderDone => '완료';

  @override
  String get builderRemoveBlock => '블록 삭제';

  @override
  String builderBlockRemoved(String block) {
    return '$block: 삭제했어요';
  }

  @override
  String get builderReorder => '끌어서 순서 변경';

  @override
  String get builderEmpty => '블록을 추가해 세션을 만드세요.';

  @override
  String get builderSaveRoutine => '루틴으로 저장';

  @override
  String builderRoutineSaved(String name) {
    return '$name: 루틴에 저장했어요';
  }

  @override
  String get builderEditSession => '세션 편집';

  @override
  String get builderEditTitle => '유산소 세션';

  @override
  String get builderReadinessLow =>
      '오늘은 컨디션이 낮아서 지방 연소와 짧은 세션을 골랐어요. 다른 템플릿도 쓸 수 있어요.';

  @override
  String get cardioTargetLabel => '유지할 범위';

  @override
  String get cardioTargetIn => '범위 안';

  @override
  String get cardioTargetBelow => '범위 아래: 속도를 올리세요';

  @override
  String get cardioTargetAbove => '범위 위: 속도를 늦추세요';

  @override
  String get cardioTargetNoHeart => '아직 심박수 없음';

  @override
  String cardioSegmentLeft(String time) {
    return '$time 남음';
  }

  @override
  String get cardioStrokeNotSet => '설정 안 됨';

  @override
  String get cardioStrokeTitle => '영법';

  @override
  String get cardioStatsActivity => '활동';

  @override
  String summaryInRange(String intent, int inRange, int total) {
    return '$intent: $total분 중 $inRange분 범위 안';
  }

  @override
  String get pgGoalEyebrow => '내 목표';

  @override
  String get pgGoalNone => '목표 선택';

  @override
  String get pgGoalNoneHint => '성장 화면에서 목표에 중요한 내용을 먼저 보여 줘요.';

  @override
  String get pgGoalHintBuildMuscle => '성장하는 근육과 정체된 근육을 먼저 보여 줘요.';

  @override
  String get pgGoalHintGetStronger => '주요 리프트와 변화를 먼저 보여 줘요.';

  @override
  String get pgGoalHintLoseFat => '체중과 근력 유지를 먼저 보여 줘요.';

  @override
  String get pgGoalHintGeneralFitness => '꾸준함과 유산소를 먼저 보여 줘요.';

  @override
  String get pgGoalChange => '변경';

  @override
  String get pgGoalPick => '선택';

  @override
  String get pvOverview => '개요';

  @override
  String get pvHistory => '기록';

  @override
  String get pvFirstTitle => '여기에 성장이 표시돼요';

  @override
  String get pvFirstBody =>
      '몇 번 운동하면 어떤 근육이 성장하는지, 주요 리프트가 어떻게 변하는지, 주당 세트가 얼마인지 볼 수 있어요.';

  @override
  String get pvFirstAction => '첫 운동 시작';

  @override
  String get pvNotEnough => '아직 데이터가 부족해요';

  @override
  String get pvNotEnoughMuscle => '최근 두 번의 4주 구간 모두에서 해당 종목을 하면 근육이 표시돼요.';

  @override
  String get pvNotEnoughStrength => '최근 두 번의 4주 구간 모두에서 몇 번씩 하면 주요 리프트가 표시돼요.';

  @override
  String get pvNotEnoughWeight => '2주 동안 몇 번 체중을 재면 추세를 볼 수 있어요.';

  @override
  String get pvNotEnoughTraining => '몇 주 더 운동하면 이전 주와 비교할 수 있어요.';

  @override
  String get pvNothingRecent => '4주 동안 운동이 없어요';

  @override
  String get pvNothingRecentBody => '하나를 시작하면 여기서부터 다시 이어져요.';

  @override
  String get pvMuscleGrowing => '성장하고 있어요';

  @override
  String pvMuscleGrowingBody(int up, int assessed) {
    return '근육 $assessed개 중 $up개에서 무게나 횟수가 늘었어요.';
  }

  @override
  String get pvMuscleHolding => '잘 유지하고 있어요';

  @override
  String pvMuscleHoldingBody(int up, int assessed) {
    return '근육 $assessed개 중 $up개가 올랐고 대부분은 유지했어요.';
  }

  @override
  String get pvMuscleSlipping => '일부 근육이 떨어졌어요';

  @override
  String pvMuscleSlippingBody(int down, int assessed) {
    return '근육 $assessed개 중 $down개가 떨어졌어요. 근력에서 어디가 왜 그런지 볼 수 있어요.';
  }

  @override
  String get pvStrengthUp => '강해지고 있어요';

  @override
  String pvStrengthUpBody(String change) {
    return '주요 리프트가 이전 4주보다 $change 올랐어요.';
  }

  @override
  String get pvStrengthHolding => '근력을 유지하고 있어요';

  @override
  String pvStrengthHoldingBody(String change) {
    return '주요 리프트 변화는 $change로, 평소 변동 범위 안이에요.';
  }

  @override
  String get pvStrengthDown => '리프트가 떨어졌어요';

  @override
  String pvStrengthDownBody(String change) {
    return '주요 리프트가 이전 4주 대비 $change 변했어요.';
  }

  @override
  String get pvLosingKept => '체중은 줄고 근력은 유지';

  @override
  String pvLosingKeptBody(String rate) {
    return '주당 $rate, 주요 리프트는 유지했어요.';
  }

  @override
  String get pvLosingSlipping => '체중이 줄면서 리프트도 하락';

  @override
  String pvLosingSlippingBody(String rate) {
    return '주당 $rate, 그런데 주요 리프트가 떨어졌어요.';
  }

  @override
  String get pvLosing => '체중이 줄고 있어요';

  @override
  String pvLosingBody(String rate) {
    return '주당 $rate. 주요 리프트는 기록이 쌓이면 여기에 나와요.';
  }

  @override
  String get pvWeightHolding => '체중을 유지하고 있어요';

  @override
  String get pvWeightGoingUp => '체중이 늘고 있어요';

  @override
  String pvWeightRateBody(String rate) {
    return '최근 4주 동안 주당 $rate.';
  }

  @override
  String get pvTrainingMore => '더 자주 운동하고 있어요';

  @override
  String get pvTrainingSteady => '꾸준히 운동하고 있어요';

  @override
  String get pvTrainingLess => '운동이 줄고 있어요';

  @override
  String get pvTrainingBody => '최근 4주와 이전 4주의 운동한 날 비교.';

  @override
  String pvFigWorkouts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '운동',
    );
    return '$_temp0';
  }

  @override
  String get pvFigHardSets => '힘든 세트';

  @override
  String pvFigRecords(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '최고 기록',
    );
    return '$_temp0';
  }

  @override
  String get pvFigBodyWeight => '체중';

  @override
  String get pvFigPerWeek => '주당';

  @override
  String get pvWeeklyTitle => '주당 운동한 날';

  @override
  String get pvWeeklySub => '최근 8주';

  @override
  String pvWeeklyStreak(int count) {
    return '최근 8주 · $count주 연속';
  }

  @override
  String get pvStrength => '근력';

  @override
  String pvMusclesUp(int up, int assessed) {
    return '근육 $assessed개 중 $up개 상승';
  }

  @override
  String pvBestGain(String muscle, String change) {
    return '가장 많이 성장: $muscle $change';
  }

  @override
  String pvMuscleWentDown(String muscle, String change) {
    return '$muscle 하락: $change.';
  }

  @override
  String get pvStrengthWindow => '최근 4주와 이전 4주 비교';

  @override
  String get pvBody => '신체';

  @override
  String get pvNoWeighIns => '아직 체중 기록 없음';

  @override
  String get pvNoWeighInsSub => '체중을 기록하면 추세를 볼 수 있어요';

  @override
  String get pvLogWeight => '체중 기록';

  @override
  String pvRateAWeek(String rate) {
    return '주당 $rate';
  }

  @override
  String get pvRateUnknown => '몇 번 더 재면 추세가 나와요';

  @override
  String get pvCardio => '유산소';

  @override
  String pvCardioMinutes(int minutes) {
    return '이번 주 $minutes분';
  }

  @override
  String get pvCardioNone => '이번 주 유산소 없음';

  @override
  String get pvCardioSub => '주당 시간(분), 최근 8주';

  @override
  String get pvMore => '더 보기';

  @override
  String get pvRecovery => '회복';

  @override
  String get pvRecoverySub => '근육별 회복 정도';

  @override
  String get pvRecords => '최고 기록';

  @override
  String pvRecordsSub(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '최근 4주 동안 $count개',
      zero: '최근 4주 동안 없음',
    );
    return '$_temp0';
  }

  @override
  String get pvRecordsEmpty => '아직 최고 기록이 없어요. 이전 최고를 넘는 세트가 나오면 여기에 표시돼요.';

  @override
  String get recSearchHint => '종목 검색';

  @override
  String get recLifts => '리프트';

  @override
  String get recCardio => '유산소';

  @override
  String recNoMatch(String query) {
    return '“$query”에 맞는 최고 기록이 없어요.';
  }

  @override
  String get pvExercises => '종목';

  @override
  String get pvExercisesSub => '모든 종목과 기록';

  @override
  String get pvRange4w => '4주';

  @override
  String get pvRange3m => '3개월';

  @override
  String get pvRange1y => '1년';

  @override
  String pvRangeWindow(String range) {
    return '최근 $range와(과) 이전 $range 비교';
  }

  @override
  String pvLiftsSubRange(String window) {
    return '추정 1RM, $window 최고';
  }

  @override
  String get pgWindow => '최근 4주와 이전 4주 비교';

  @override
  String get pgLastFourWeeks => '최근 4주';

  @override
  String get pgMuscleTitle => '근육 성장';

  @override
  String get pgMuscleEmpty => '같은 종목을 몇 주 동안 하면 어떤 근육이 성장하고 정체되는지 볼 수 있어요.';

  @override
  String get pgMuscleGroupAttention => '확인 필요';

  @override
  String get pgMuscleGroupProgressing => '성장 중';

  @override
  String get pgMuscleGroupHolding => '유지';

  @override
  String get pgMuscleGroupNoData => '아직 데이터가 부족해요';

  @override
  String get pgStatusProgressing => '성장 중';

  @override
  String get pgStatusHolding => '유지';

  @override
  String get pgStatusStagnating => '정체';

  @override
  String get pgStatusDeclining => '하락';

  @override
  String get pgStatusNoData => '데이터 부족';

  @override
  String pgReasonLift(String exercise, String before, String after) {
    return '$exercise: $before → $after';
  }

  @override
  String pgReasonStagnating(String sets) {
    return '주 $sets세트로 변화 없음';
  }

  @override
  String pgReasonLessWork(String before, String after) {
    return '더 적은 세트로 근력 유지(주 $before → $after)';
  }

  @override
  String pgReasonMixed(String up, String down) {
    return '$up개 상승, $down개 하락';
  }

  @override
  String get pgReasonNotRecently => '최근 4주 동안 운동하지 않음';

  @override
  String get pgReasonTooFew => '비교하기에는 같은 종목의 운동이 부족해요';

  @override
  String get pgReasonNoLoads => '비교할 무게 기록이 없어요';

  @override
  String pgSetRir(String set, String rir) {
    return '$set @ $rir RIR';
  }

  @override
  String pgChange(String sign, String percent) {
    return '$sign$percent%';
  }

  @override
  String get pgMuscleSheetLifts => '종목별 최고 세트, 이전 → 최근';

  @override
  String pgMuscleSheetSets(String before, String after) {
    return '주당 세트: $before → $after';
  }

  @override
  String get pgMuscleSheetNote =>
      '추정 1RM으로 비교하며, 모든 세트에 기록된 경우 더 할 수 있는 횟수(RIR)도 반영해요. 웜업, 디로드와 적응 주, 한 기간에만 한 종목은 제외해요.';

  @override
  String get pgVolumeTitle => '근육별 주간 세트';

  @override
  String get pgVolumeSub => '최근 4주 · 음영: 많은 사람이 목표로 하는 10~20세트';

  @override
  String get pgVolumeEmpty => '최근 4주 동안 세트가 없어요.';

  @override
  String get pgLiftsTitle => '주요 리프트';

  @override
  String get pgLiftsSub => '추정 1RM, 최근 4주 최고와 이전 4주 비교';

  @override
  String get pgLiftsEmpty => '같은 리프트를 몇 주 동안 하면 변화를 볼 수 있어요.';

  @override
  String get pgKeptTitle => '근력';

  @override
  String pgKeptYes(String change) {
    return '주요 리프트 유지($change)';
  }

  @override
  String pgKeptNo(String change) {
    return '주요 리프트 하락($change)';
  }

  @override
  String get pgKeptEmpty => '같은 리프트를 몇 주 동안 기록하면 근력이 유지되는지 볼 수 있어요.';

  @override
  String get pgWeightTitle => '체중 추세';

  @override
  String pgWeightRate(String amount) {
    return '주당 $amount';
  }

  @override
  String pgWeightBasis(int count, int days) {
    return '$days일 동안 $count회 측정';
  }

  @override
  String pgWeightGoalWeeks(String goal, String left, int weeks) {
    return '목표 $goal · $left 남음 · 이 속도로 약 $weeks주';
  }

  @override
  String pgWeightGoalAway(String goal, String left) {
    return '목표 $goal · $left 남음 · 목표에서 멀어지는 중';
  }

  @override
  String get pgWeightGoalNone => '목표 체중을 설정하면 얼마나 남았는지 볼 수 있어요.';

  @override
  String get pgWeightEmpty => '10일 동안 3번 이상 재면 변화 속도를 볼 수 있어요.';

  @override
  String get pgFatTitle => '체지방률';

  @override
  String pgFatValue(String percent) {
    return '$percent%';
  }

  @override
  String pgFatChange(String change, String day) {
    return '$day부터 $change%p';
  }

  @override
  String get pgFatOne => '아직 측정 1회';

  @override
  String get pgLastThreeMonths => '최근 3개월';

  @override
  String pgWeightNoneRecent(String weight, String day) {
    return '최근 4주 동안 체중 기록이 없어요. 마지막: $weight, $day.';
  }

  @override
  String get pgFatOneRecent => '최근 3개월 동안 측정 1회';

  @override
  String pgFatNoneRecent(String day) {
    return '마지막 $day. 최근 3개월은 없음';
  }

  @override
  String get pgFatEmpty => '체지방률을 기록하거나 Apple 건강에서 가져오면 여기서 볼 수 있어요.';

  @override
  String get cardioLiveHeartRate => '심박수';

  @override
  String get cardioLiveBpm => 'BPM';

  @override
  String get cardioLiveTimeInZone => '존 안에 있던 시간';

  @override
  String get cardioLiveAverage => '평균 심박수';

  @override
  String get cardioLiveElapsed => '경과';

  @override
  String get cardioLiveFinish => '끝내기';

  @override
  String get cardioLiveOpen => '실시간 보기';

  @override
  String get cardioLiveMore => '거리, 페이스, 구간';

  @override
  String get cardioLiveNoHeart => '심박수 기다리는 중';

  @override
  String cardioLiveSource(String source) {
    return '심박수 출처: $source';
  }

  @override
  String get cardioLiveZonesAssumed => '추정 최대 심박수로 계산한 존이에요. 설정에서 직접 정할 수 있어요.';

  @override
  String get cardioLiveDistance => '거리';

  @override
  String get cardioLivePace => '페이스';

  @override
  String get cardioLiveSegment => '구간';

  @override
  String get cardioLiveTarget => '목표';

  @override
  String get cardioLiveNotStarted => '세션을 시작하면 실시간으로 보여요.';

  @override
  String cardioLiveZoneRange(int low, int high) {
    return '$low~$high bpm';
  }

  @override
  String get wpTitle => '나의 한 주';

  @override
  String get wpOpen => '한 주 보기';

  @override
  String get wpWelcomeTitle => '한 주 전체를 하나의 계획으로';

  @override
  String get wpWelcomeBody =>
      '힘든 세션이 겹치지 않고 모든 근육이 회복할 수 있도록 웨이트, 유산소, 휴식일을 배치해요.';

  @override
  String get wpWelcomeStrength => '프로그램, 루틴, 스마트 운동으로 하는 웨이트';

  @override
  String get wpWelcomeCardio => '목표에 맞는 유산소, 대부분 편한 존 2';

  @override
  String get wpWelcomeRest => '몸에 필요한 때에 휴식일';

  @override
  String get wpWelcomeStart => '한 주 계획하기';

  @override
  String get wpSetupTitle => '한 주 설정';

  @override
  String get wpSetupGoal => '무엇을 위해 운동하나요?';

  @override
  String get wpSetupDays => '주당 웨이트 일수';

  @override
  String get wpSetupRest => '휴식일 하루 이상 유지';

  @override
  String get wpSetupRestHint => '매일 운동하고 싶을 때만 끄세요.';

  @override
  String get wpSetupDone => '내 한 주 보기';

  @override
  String get wpProposalNote =>
      '이번 주 남은 날의 계획이에요. 확인하고 사용하세요. 나중에 어느 날이든 바꿀 수 있어요.';

  @override
  String get wpAccept => '이 계획 사용';

  @override
  String get wpRegenerate => '남은 날 다시 계획';

  @override
  String get wpRegenerated => '이번 주 남은 날을 다시 계획했어요';

  @override
  String get wpSettings => '플래너 설정';

  @override
  String get wpRestDay => '휴식일';

  @override
  String wpSmartTitle(String focus) {
    return '스마트 운동 · $focus';
  }

  @override
  String get wpSmartAny => '스마트 운동';

  @override
  String wpCardioTitle(String type, String modality) {
    return '$type · $modality';
  }

  @override
  String wpMinutes(int minutes) {
    return '$minutes분';
  }

  @override
  String wpZone(int zone) {
    return '존 $zone';
  }

  @override
  String get wpStatusDone => '완료';

  @override
  String get wpStatusMissed => '놓침';

  @override
  String get wpTotalsTitle => '이번 주';

  @override
  String get wpTotalsSessions => '세션';

  @override
  String get wpTotalsSets => '웨이트 세트';

  @override
  String get wpTotalsCardio => '유산소';

  @override
  String get wpTotalsZones => '존별 시간';

  @override
  String wpSetsDone(int sets) {
    return '$sets 완료';
  }

  @override
  String wpMinutesOf(int done, int planned) {
    return '$done/$planned분';
  }

  @override
  String wpZone2Planned(int minutes) {
    return '존 2 $minutes분 계획됨';
  }

  @override
  String wpZonesDone(int z1, int z2, int z3, int z4, int z5) {
    return 'Z1 $z1 · Z2 $z2 · Z3 $z3 · Z4 $z4 · Z5 $z5분';
  }

  @override
  String get wpStart => '시작';

  @override
  String get wpMove => '다른 날로 옮기기';

  @override
  String get wpSwap => '다른 날과 바꾸기';

  @override
  String get wpRemove => '계획에서 빼기';

  @override
  String get wpAddStrength => '웨이트 추가';

  @override
  String get wpAddCardio => '편한 유산소 추가';

  @override
  String get wpMoveTitle => '옮길 날';

  @override
  String get wpSwapTitle => '바꿀 날';

  @override
  String get wpRemoved => '계획에서 뺐어요';

  @override
  String get wpNothing => '계획 없음';

  @override
  String wpDidThis(String what) {
    return '한 운동: $what';
  }

  @override
  String get wpDidLifting => '웨이트';

  @override
  String wpDidCardio(int minutes) {
    return '유산소 $minutes분';
  }

  @override
  String get wpTodayTitle => '오늘 계획';

  @override
  String get wpTodayRest => '오늘은 휴식일이에요. 회복도 훈련이에요.';

  @override
  String get wpInviteTitle => '한 주 전체 계획하기';

  @override
  String get wpInviteBody => '근력, 유산소, 휴식을 한눈에. 목표에 맞춰 만들어요.';

  @override
  String get wpEasyWeek => '프로그램의 가벼운 주';

  @override
  String get wpReasonProgramSchedule => '프로그램에서 이날 운동해요.';

  @override
  String get wpReasonProgramNext => '프로그램의 다음 운동일이에요. 지난 운동과 간격을 뒀어요.';

  @override
  String get wpReasonRoutinePlan => '주간 계획에서 이날에 정한 루틴이에요.';

  @override
  String get wpReasonSplitRotation => '분할의 다음 차례예요. 같은 근육이 이어지지 않게 했어요.';

  @override
  String get wpReasonEasyWeek => '프로그램의 가벼운 주예요. 가볍게 하세요.';

  @override
  String get wpReasonZone2Base => '편한 존 2가 목표에 필요한 기초를 길러 줘요.';

  @override
  String get wpReasonZone2Support => '짧고 편하게: 웨이트를 방해하지 않고 회복을 도와요.';

  @override
  String get wpReasonHardSession => '힘든 세션이에요. 하체 하는 날과 떨어뜨렸어요.';

  @override
  String get wpReasonLongSession => '이번 주의 길고 편한 세션이에요. 웨이트가 없는 날에 넣었어요.';

  @override
  String get wpReasonRestAfterHard => '힘든 날 다음의 휴식.';

  @override
  String get wpReasonRestBeforeHard => '내일을 위해 쉬어요.';

  @override
  String get wpReasonRestDay => '휴식: 회복도 훈련이에요.';

  @override
  String get wpReasonAdded => '직접 추가했어요.';

  @override
  String get tsTodayEyebrow => '오늘';

  @override
  String get tsDoneTitle => '오늘은 완료';

  @override
  String get tsInProgressTitle => '진행 중인 운동';

  @override
  String get tsPartlyTitle => '오늘 일부 완료';

  @override
  String get tsPlannedTitle => '오늘 계획';

  @override
  String get tsRestTitle => '오늘은 휴식일';

  @override
  String get tsRestBody => '회복도 훈련이에요.';

  @override
  String get tsNothingTitle => '오늘은 계획이 없어요';

  @override
  String get tsNothingBody => '하고 싶으면 운동하고, 아니면 편히 쉬세요.';

  @override
  String get tsStillPlanned => '오늘 남은 계획';

  @override
  String tsMinutes(String title, int minutes) {
    return '$title · $minutes분';
  }

  @override
  String get tsSummary => '요약';

  @override
  String get tsContinue => '계속';

  @override
  String get tsStart => '시작';

  @override
  String tsMissedYesterday(String what) {
    return '어제 놓침: $what';
  }

  @override
  String get tsUpNext => '다음 순서';

  @override
  String tsUpNextWhen(String when) {
    return '다음 · $when';
  }

  @override
  String tsTomorrow(String weekday) {
    return '내일 · $weekday';
  }

  @override
  String tsInDays(String weekday, int days) {
    return '$weekday · $days일 후';
  }

  @override
  String get tsInSequence => '프로그램의 다음 순서';

  @override
  String tsRestFirst(String when) {
    return '$when: 휴식일';
  }

  @override
  String get tsNotToday => '오늘 할 운동은 아니에요. 원하면 미리 시작할 수 있어요.';

  @override
  String get tsStartEarly => '미리 시작';

  @override
  String get tsKindStrength => '웨이트';

  @override
  String get tsKindCardio => '유산소';

  @override
  String get tsKindRest => '휴식';

  @override
  String tsSpot(String unit, int week, int day, String name) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': '사이클 $week',
      'other': '$week주차',
    });
    return '$_temp0 · $day일차 · $name';
  }

  @override
  String tsSpotNoWeek(int day, String name) {
    return '$day일차 · $name';
  }

  @override
  String tsSpotNoName(String unit, int week, int day) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': '사이클 $week',
      'other': '$week주차',
    });
    return '$_temp0 · $day일차';
  }

  @override
  String tsSpotDayOnly(int day) {
    return '$day일차';
  }

  @override
  String get tsWorkout => '운동';

  @override
  String get wpReasonYourPlan => '직접 정한 일정이에요. 나머지 요일은 여기에 맞춰 계획해요.';

  @override
  String get wpStatusSkipped => '건너뜀';

  @override
  String get paAdd => '활동 계획';

  @override
  String get paEditTitle => '일정 편집';

  @override
  String get paWhat => '활동';

  @override
  String get paWhen => '언제';

  @override
  String get paToday => '오늘';

  @override
  String get paTomorrow => '내일';

  @override
  String get paMore => '활동 더 보기';

  @override
  String get paMoreTitle => '활동 더 보기';

  @override
  String get paMoreCardio => '유산소';

  @override
  String get paMoreOther => '기타';

  @override
  String get paWhenTitle => '날짜 선택';

  @override
  String get paChange => '변경';

  @override
  String paDayRelative(String relative, String day) {
    return '$relative · $day';
  }

  @override
  String get paDistance => '거리(km)';

  @override
  String get paDuration => '시간(분)';

  @override
  String paByItsBlocks(int minutes) {
    return '블록 합계 $minutes분';
  }

  @override
  String get paRemoveBlocks => '블록 삭제';

  @override
  String get paHowHard => '강도';

  @override
  String get paEasy => '편하게';

  @override
  String get paModerate => '보통';

  @override
  String get paHard => '힘들게';

  @override
  String get paName => '이름(선택)';

  @override
  String get paSave => '저장';

  @override
  String get paRemove => '삭제';

  @override
  String get paTypeRun => '달리기';

  @override
  String get paTypeRide => '자전거';

  @override
  String get paTypeSwim => '수영';

  @override
  String get paTypeHike => '등산';

  @override
  String get paTypeSport => '스포츠';

  @override
  String get paTypeStrength => '근력 운동';

  @override
  String get paTypeHardDay => '기타 힘든 날';

  @override
  String get paTypeRest => '휴식일';

  @override
  String paKm(String what, String km) {
    return '$what · $km km';
  }

  @override
  String paMin(String what, int minutes) {
    return '$what · $minutes분';
  }

  @override
  String get paDone => '완료';

  @override
  String get paSkip => '건너뛰기';

  @override
  String get paEdit => '편집';

  @override
  String get paNotYet => '아직';

  @override
  String paLine(String effort, int minutes) {
    return '$effort · $minutes분';
  }

  @override
  String wpForecast(String legs, String upper) {
    return '하체 $legs · 상체 $upper';
  }

  @override
  String get wpBandFresh => '회복됨';

  @override
  String get wpBandRecovering => '회복 중';

  @override
  String get wpBandTired => '피로';

  @override
  String get ppTitle => '프로그램 제안';

  @override
  String ppSwap(
    String day,
    String title,
    String otherDay,
    String otherTitle,
    String what,
  ) {
    return '$day $title을(를) $otherDay $otherTitle와(과) 바꾸기: $what 전 48시간을 비워 둘 수 있어요.';
  }

  @override
  String ppMove(String day, String title, String otherDay, String what) {
    return '$day $title을(를) $otherDay로 옮기기: $what 전 48시간을 비워 둘 수 있어요.';
  }

  @override
  String ppMilderLegs(String day, String title, String what, String when) {
    return '$day $title 가볍게: 다리 종목마다 1세트를 줄이고, 실패 지점까지 1회 더 여유를 남겨요. $what: $when.';
  }

  @override
  String ppMilderUpper(String day, String title, String what, String when) {
    return '$day $title 가볍게: 등과 어깨 종목마다 1세트를 줄이고, 실패 지점까지 1회 더 여유를 남겨요. $what: $when.';
  }

  @override
  String ppTaper(
    String day,
    String title,
    int percent,
    String what,
    String when,
  ) {
    return '대회 전 $day $title 가볍게: 무게는 그대로, 세트는 $percent% 적게. $what: $when.';
  }

  @override
  String get ppWhenToday => '오늘';

  @override
  String get ppWhenTomorrow => '내일';

  @override
  String ppWhenOn(String weekday) {
    return '$weekday';
  }

  @override
  String ppWhenIn(int days) {
    return '$days일 후';
  }

  @override
  String get ppAccept => '수락';

  @override
  String get ppDecline => '괜찮아요';

  @override
  String get ppAccepted => '제안을 적용했어요. 프로그램 자체의 일정은 그대로예요.';

  @override
  String get noticeUndo => '되돌리기';

  @override
  String get noticeDismiss => '닫기';

  @override
  String smTaper(String what, String when) {
    return '대회 전이라 세트를 줄였어요: $what $when';
  }

  @override
  String get paMatters => '중요한 일정인가요?';

  @override
  String get paImportanceRoutine => '평소대로';

  @override
  String get paImportanceKey => '중요';

  @override
  String get paImportanceRace => '대회';

  @override
  String get paImportanceRoutineHint => '평소 한 주의 일부예요. 계획을 조금만 조정해요.';

  @override
  String get paImportanceKeyHint => '이 활동에 쓰는 부위는 48시간 전부터 힘든 운동을 넣지 않아요.';

  @override
  String get paImportanceRaceHint => '중요한 일정처럼 대하고, 2주 전부터 웨이트를 가볍게 해요.';

  @override
  String paRepeat(String weekday) {
    return '매주 $weekday';
  }

  @override
  String paChangeSeries(String weekday) {
    return '매주 $weekday 일정 변경';
  }

  @override
  String get paRemoveOnce => '이번 것만 삭제';

  @override
  String get paRemoveSeries => '이번과 이후 모두 삭제';

  @override
  String get paHowOften => '반복';

  @override
  String get paOnce => '이날만';

  @override
  String get paThisOne => '이번 것만';

  @override
  String get paLifting => '운동';

  @override
  String get paLiftingFree => '자유 운동';

  @override
  String get paLiftingSmart => '스마트 운동';

  @override
  String get paLiftingTitle => '어떤 운동';

  @override
  String get paLiftingRoutines => '내 루틴';

  @override
  String get wpPlanDay => '이날 계획하기';

  @override
  String wpPlanOn(String day) {
    return '$day 계획하기';
  }

  @override
  String wpDayOver(String weekday) {
    return '이날은 지났어요. 다음 $weekday을 한 번만 또는 매주 계획하세요.';
  }

  @override
  String get wpWeekThis => '이번 주';

  @override
  String get wpWeekNext => '다음 주';

  @override
  String get wpWeekLast => '지난주';

  @override
  String wpWeekRange(String from, String to) {
    return '$from – $to';
  }

  @override
  String get wpWeekPrevious => '이전 주';

  @override
  String get wpWeekFollowing => '다음 주';

  @override
  String get wpBackToThisWeek => '이번 주로 돌아가기';

  @override
  String get paWeekly => '매주';

  @override
  String paImportanceLine(String importance, String rest) {
    return '$importance · $rest';
  }

  @override
  String get smAheadTitle => '다가오는 일정';

  @override
  String get smAheadNone => '앞으로 3일 동안 일정이 없어요.';

  @override
  String get smAheadUsed => '오늘 운동에 이 일정을 반영했어요.';

  @override
  String smReadinessHold(int score) {
    return '컨디션 $score: 지난번과 같은 무게';
  }

  @override
  String smReadinessLighter(int score) {
    return '컨디션 $score: 세트 줄이고 증량 없음';
  }

  @override
  String smReadinessLighterCardio(int score) {
    return '컨디션 $score: 세트 줄이고 증량 없음, 유산소는 편하게';
  }

  @override
  String get smReadinessHoldPlain => '지난번과 같은 무게';

  @override
  String get smReadinessLighterPlain => '세트 줄이고 증량 없음';

  @override
  String get smReadinessLighterCardioPlain => '세트 줄이고 증량 없음, 유산소는 편하게';

  @override
  String get smReadinessHoldWhy => '무게 유지, 오늘 내 선택';

  @override
  String get smReadinessLighterWhy => '오늘은 가볍게, 오늘 내 선택';

  @override
  String smWas(String value) {
    return '(원래 $value)';
  }

  @override
  String smNamesAnd(String first, String last) {
    return '$first, $last';
  }

  @override
  String smHeldNote(String names) {
    return '무게: 증량 규칙은 $names 증량을 제안했지만 오늘은 지난번 무게를 유지해요.';
  }

  @override
  String smLighterLegs(String what, String when) {
    return '하체는 가볍게: $what $when';
  }

  @override
  String smLighterUpper(String what, String when) {
    return '상체는 가볍게: $what $when';
  }

  @override
  String smEasyCardio(String what, String when) {
    return '유산소는 편하게: $what $when';
  }

  @override
  String smHarder(String when) {
    return '오늘은 조금 더: $when 휴식일';
  }

  @override
  String get smWhenTomorrow => '내일';

  @override
  String smWhenOn(String weekday) {
    return '$weekday';
  }

  @override
  String get smPlanAsUsual => '평소대로 계획';

  @override
  String get smFollowPlans => '내 일정 반영';

  @override
  String get dtToday => '오늘';

  @override
  String dtNextLifting(String what, String when) {
    return '다음: $what · $when';
  }

  @override
  String get dtTrainAgain => '오늘 또 운동하기';

  @override
  String get dtAgainTitle => '오늘 두 번째 세션';

  @override
  String get dtAgainBody => '직접 고르지 않으면 오늘 이미 운동한 근육보다 다른 근육을 먼저 넣어요.';

  @override
  String dtBackToNext(String when) {
    return '대신 $when 계획하기';
  }

  @override
  String dtSessionLine(String name, int minutes) {
    return '$name · $minutes분';
  }

  @override
  String get dtInProgressBody => '다른 운동을 시작하기 전에 먼저 끝내세요.';

  @override
  String dtDoneLine(String what) {
    return '오늘 $what';
  }

  @override
  String dtDoneLineFrom(String what, String store) {
    return '오늘 $what, $store에서 가져옴';
  }

  @override
  String dtNextCardio(String when) {
    return '다음 유산소 · $when';
  }

  @override
  String get dtEasyOnly => '편한 선택지만: 오늘 세션이 힘들거나 길었어요.';

  @override
  String get smWhenToday => '오늘';

  @override
  String smNoCardioBlock(String what, String when) {
    return '유산소 없음: $what $when';
  }

  @override
  String get cardioWhyEasyAfterToday => '오늘 이미 힘들거나 긴 세션을 해서 편하게 해요.';

  @override
  String get cardioWhyEasyForReadiness => '오늘은 컨디션이 낮아서 편하게 해요.';

  @override
  String get daTodayInline => '오늘';

  @override
  String daTomorrowInline(String weekday) {
    return '내일 · $weekday';
  }

  @override
  String get daWhyNoLifting => '오늘 추천: 오늘 아직 웨이트를 하지 않았어요.';

  @override
  String get daWhyNoCardio => '오늘 추천: 오늘 아직 유산소를 하지 않았어요.';

  @override
  String get daWhyPlanned => '오늘 추천: 오늘 계획에 있어요.';

  @override
  String get daWhyWeekNeeds => '오늘 추천: 오늘 하지 않으면 이번 주 유산소를 남은 날에 다 하기 어려워요.';

  @override
  String daWhyLifted(String when, String what) {
    return '$when 추천: 오늘은 이미 $what 운동을 했어요.';
  }

  @override
  String daWhyLiftedNoCardio(String when, String what) {
    return '$when 추천: 오늘은 $what 운동을 했고 유산소 계획이 없어요.';
  }

  @override
  String daWhyCardioDone(String when, String what) {
    return '$when 추천: 오늘 한 $what(으)로 오늘 유산소를 채웠어요.';
  }

  @override
  String daWhyCardioDoneFrom(String when, String what, String store) {
    return '$when 추천: $store에서 가져온 오늘의 $what(으)로 오늘 유산소를 채웠어요.';
  }

  @override
  String daWhyCardioCounts(String when, String what) {
    return '$when 추천: 오늘 한 $what이(가) 오늘 운동으로 계산됐어요.';
  }

  @override
  String daWhyCardioCountsFrom(String when, String what, String store) {
    return '$when 추천: $store에서 가져온 오늘의 $what이(가) 오늘 운동으로 계산됐어요.';
  }

  @override
  String get daWhyInProgress => '진행 중인 운동이 있어요. 다른 운동을 시작하기 전에 끝내세요.';

  @override
  String daBasis(String parts) {
    return '기준: $parts.';
  }

  @override
  String daJoin2(String a, String b) {
    return '$a, $b';
  }

  @override
  String daJoin3(String a, String b, String c) {
    return '$a, $b, $c';
  }

  @override
  String get daPartToday => '오늘 한 운동';

  @override
  String daPartTodayHealth(String store) {
    return '오늘 한 운동($store 포함)';
  }

  @override
  String get daPartRecovery => '회복 상태';

  @override
  String get daPartWeekPlan => '주간 계획';

  @override
  String get daPartCardioGoal => '주간 유산소 목표';

  @override
  String get daChangeWeekPlan => '주간 계획';

  @override
  String get daChangeProfile => '운동 프로필';

  @override
  String get daChangeCardio => '유산소 설정';

  @override
  String get daAddCardio => '오늘 유산소 추가';

  @override
  String daSeeWorkout(String when) {
    return '$when 운동 보기';
  }

  @override
  String daSeeSession(String when) {
    return '$when 세션 보기';
  }

  @override
  String get daHideNext => '숨기기';

  @override
  String get daCaptionToday => '오늘';

  @override
  String get daCaptionDone => '오늘 완료';

  @override
  String get daCaptionInProgress => '진행 중';

  @override
  String get anTitle => '플랜 점검';

  @override
  String get anOpen => '전체 점검 보기';

  @override
  String anCountOnTarget(int count) {
    return '목표 달성 $count개';
  }

  @override
  String anCountWorthALook(int count) {
    return '살펴볼 점 $count개';
  }

  @override
  String anCountHoldingBack(int count) {
    return '발목 잡는 점 $count개';
  }

  @override
  String get anAllOnTarget => '모든 항목이 목표에 맞아요.';

  @override
  String anCheckedFor(String goal, String level) {
    return '$goal · $level 기준';
  }

  @override
  String get anChangeProfile => '목표 변경';

  @override
  String get anEmpty => '종목을 추가하면 이 플랜이 어떤지 볼 수 있어요.';

  @override
  String get anSessionNote =>
      '이건 운동 한 번이에요. 주간 점검에는 한 주 전체가 필요해요. 루틴을 주간 계획이나 프로그램에 넣어 보세요.';

  @override
  String get anStatusOnTarget => '목표에 맞음';

  @override
  String get anStatusWorthALook => '살펴볼 점';

  @override
  String get anStatusHoldingBack => '발목 잡는 점';

  @override
  String get anGuideline => '참고 기준';

  @override
  String get anGuidelineNote => '평가가 아니라 참고 기준이에요. 연구에서도 정해진 기준은 없어요.';

  @override
  String anInWeeks(String weeks) {
    return '$weeks주차';
  }

  @override
  String anInWeek(String week) {
    return '$week주차';
  }

  @override
  String get anInEveryWeek => '모든 주';

  @override
  String anSets(num count, String value) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$value세트',
    );
    return '$_temp0';
  }

  @override
  String anDays(num count, String value) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$value일',
    );
    return '$_temp0';
  }

  @override
  String anMinutes(String minutes) {
    return '$minutes분';
  }

  @override
  String anNotClassified(String names) {
    return '동작별 분류 전: $names. 근육에는 계산하지만 동작 패턴과 균형에는 계산하지 않아요.';
  }

  @override
  String get anCheckKeyLift => '주요 리프트';

  @override
  String get anCheckMuscleVolume => '주간 세트';

  @override
  String get anCheckMuscleFrequency => '근육별 운동 일수';

  @override
  String get anCheckMovementPatterns => '동작 패턴';

  @override
  String get anCheckPushPull => '밀기와 당기기';

  @override
  String get anCheckQuadHinge => '하체: 무릎과 고관절';

  @override
  String get anCheckRepRange => '횟수 범위';

  @override
  String get anCheckBackToBack => '연속된 날';

  @override
  String get anCheckSessionMuscle => '운동당 근육별 세트';

  @override
  String get anCheckSessionWorkload => '운동 1회 분량';

  @override
  String get anCheckSessionTime => '운동 시간';

  @override
  String get anCheckProgression => '점진적 증량';

  @override
  String get anCheckDeload => '가벼운 주';

  @override
  String get anCheckEffort => '강도 목표';

  @override
  String get anSectionFindings => '확인할 내용';

  @override
  String get anSectionOnTarget => '목표에 맞음';

  @override
  String get anSectionWeeks => '주차';

  @override
  String get anWeeksHint => '주마다의 주간 세트예요. 주를 탭하면 확인할 수 있어요.';

  @override
  String anWeekShort(String week) {
    return '$week주';
  }

  @override
  String get anWeekLighter => '가벼움';

  @override
  String anShowingWeek(String week) {
    return '$week주차';
  }

  @override
  String get anSectionVolume => '근육별 주간 세트';

  @override
  String get anVolumeHint => '음영: 목표에 맞는 범위. 근육을 탭하면 어떤 종목이 쓰는지 볼 수 있어요.';

  @override
  String get anSectionGrid => '요일별 근육';

  @override
  String get anGridHint => '날마다 근육별 세트예요. 테두리: 이틀 연속으로 힘든 날.';

  @override
  String get anSectionFigure => '몸으로 보는 세트';

  @override
  String get anSectionBalance => '균형';

  @override
  String get anBalancePush => '밀기';

  @override
  String get anBalancePull => '당기기';

  @override
  String get anBalanceKnee => '무릎';

  @override
  String get anBalanceHip => '고관절';

  @override
  String anBalanceRange(String min, String max, String first, String second) {
    return '참고 기준: $second이(가) $first의 $min~$max배';
  }

  @override
  String get anSectionPatterns => '동작 패턴';

  @override
  String get anPatternMissing => '없음';

  @override
  String get anSectionReps => '횟수 범위';

  @override
  String get anRepsHeavy => '고중량 1~5';

  @override
  String get anRepsModerate => '중중량 6~12';

  @override
  String get anRepsLight => '저중량 13+';

  @override
  String get anSectionTime => '운동 시간';

  @override
  String anTimeBudget(String minutes) {
    return '내 운동 시간: $minutes분';
  }

  @override
  String get anTimeNoBudget => '운동 프로필을 저장하면 운동 시간을 내 시간과 비교해요.';

  @override
  String anDrillTarget(String min, String max) {
    return '목표에 맞는 범위: 주 $min~$max세트';
  }

  @override
  String anDrillEmpty(String muscle) {
    return '이 플랜에는 $muscle 운동이 없어요.';
  }

  @override
  String get anDrillHelper => '보조근은 세트의 일부로 계산해요.';

  @override
  String anDrillPerWeek(String sets) {
    return '주 $sets';
  }

  @override
  String get anPatternSquat => '스쿼트';

  @override
  String get anPatternHinge => '힙 힌지';

  @override
  String get anPatternHorizontalPush => '수평 밀기';

  @override
  String get anPatternVerticalPush => '오버헤드 밀기';

  @override
  String get anPatternHorizontalPull => '로우';

  @override
  String get anPatternVerticalPull => '수직 당기기';

  @override
  String get anLiftSquat => '스쿼트';

  @override
  String get anLiftBench => '벤치프레스';

  @override
  String get anLiftDeadlift => '데드리프트';

  @override
  String get anLiftOverhead => '오버헤드프레스';

  @override
  String anVolumeTitle(String muscle, String sets) {
    return '$muscle: 주 $sets';
  }

  @override
  String anVolumeLow(String min, String max) {
    return '목표에 맞는 주 $min~$max세트보다 적어요. 이 정도까지는 주간 세트가 늘수록 더 성장해요.';
  }

  @override
  String get anVolumeMissing => '직접 자극하는 종목이 플랜에 없어요.';

  @override
  String anVolumeHigh(String min, String max) {
    return '목표에 맞는 주 $min~$max세트보다 많아요. 더 늘려도 성장은 거의 늘지 않고 회복만 힘들어져요.';
  }

  @override
  String anFrequencyTitle(String muscle, String days) {
    return '$muscle: 주 $days';
  }

  @override
  String anFrequencyBody(String days) {
    return '주 $days 이상으로 나누면 같은 세트로도 효과가 커요.';
  }

  @override
  String anSessionMuscleTitle(String muscle, String sets, String day) {
    return '$muscle: $day에 $sets';
  }

  @override
  String anSessionMuscleBody(String sets) {
    return '한 운동에서 한 근육에 약 $sets를 넘으면 더 해도 효과가 작아요.';
  }

  @override
  String anBackToBackTitle(String muscle, String day, String nextDay) {
    return '$muscle: $day, $nextDay';
  }

  @override
  String anBackToBackSameTitle(String muscle, String day) {
    return '$muscle: $day, 이틀 연속';
  }

  @override
  String anBackToBackBody(String sets, String nextSets) {
    return '이틀 연속으로 $sets, $nextSets를 하면 회복할 시간이 부족해요.';
  }

  @override
  String anPatternTitle(String pattern) {
    return '$pattern 없음';
  }

  @override
  String get anPatternBody => '기본 동작을 고루 넣으면 몸 전체를 균형 있게 단련할 수 있어요.';

  @override
  String anPushPullTitle(String push, String pull) {
    return '주당 밀기 $push · 당기기 $pull';
  }

  @override
  String get anPushPullBody => '당기기를 밀기만큼 하는 것이 일반적인 기준이에요.';

  @override
  String anQuadHingeTitle(String quad, String hinge) {
    return '주당 무릎 $quad · 고관절 $hinge';
  }

  @override
  String get anQuadHingeBody =>
      '고관절 종목(힌지, 레그 컬)을 무릎 종목(스쿼트, 런지, 레그 익스텐션)과 비슷하게 하는 것이 일반적인 기준이에요.';

  @override
  String anRepsHeavyTitle(String share) {
    return '세트의 $share%가 1~5회';
  }

  @override
  String get anRepsHeavyBody =>
      '이 목표에는 대부분의 세트를 6회 이상으로 하는 게 좋아요. 아주 무거운 세트는 같은 성장에 회복이 더 많이 필요해요.';

  @override
  String get anRepsNoHeavyTitle => '주요 리프트에 고중량 세트 없음';

  @override
  String anRepsFewHeavyTitle(String share) {
    return '주요 리프트의 $share%가 고중량 세트';
  }

  @override
  String get anRepsStrengthBody =>
      '근력은 강해지고 싶은 리프트를 1~5회 고중량으로 연습할 때 가장 많이 늘어요.';

  @override
  String anKeyLiftMissingTitle(String lift) {
    return '$lift 없음';
  }

  @override
  String get anKeyLiftMissingBody => '어떤 리프트가 강해지려면 플랜에서 그 리프트를 연습해야 해요.';

  @override
  String anKeyLiftTitle(String lift, String sets, String days) {
    return '$lift: 주 $days, $sets';
  }

  @override
  String anKeyLiftBody(String sets, String days) {
    return '한 리프트를 주당 약 $sets, $days 이상으로 나눠 하면 근력이 늘어요.';
  }

  @override
  String anWorkloadTitle(String day, String sets) {
    return '$day: $sets';
  }

  @override
  String anWorkloadBody(String sets) {
    return '한 번에 약 $sets를 넘으면 마지막 세트에서 집중력과 강도가 떨어져요.';
  }

  @override
  String anTimeTitle(String day, String minutes) {
    return '$day: 약 $minutes';
  }

  @override
  String anTimeBody(String minutes) {
    return '운동 한 번에 쓸 수 있는 $minutes보다 길어요.';
  }

  @override
  String get anProgressionTitle => '매주 똑같아요';

  @override
  String get anProgressionBody =>
      '주마다 달라지는 것도, 증량 규칙도 없어서 언제 무게나 횟수를 늘릴지 플랜에 나오지 않아요.';

  @override
  String anDeloadMissingTitle(String weeks) {
    return '$weeks주 동안 가벼운 주 없음';
  }

  @override
  String get anDeloadMissingBody => '가끔 가벼운 주를 넣으면 피로가 풀려 힘든 주의 효과가 이어져요.';

  @override
  String anDeloadHeavyTitle(String week) {
    return '$week주차가 거의 가볍지 않아요';
  }

  @override
  String anDeloadHeavyBody(String share) {
    return '같은 강도로 평소 세트의 $share%를 그대로 해요.';
  }

  @override
  String get anEffortTitle => '강도 목표 없음';

  @override
  String get anEffortBody => '얼마나 힘들게 할지 정한 세트가 없어서 언제 밀어붙이고 언제 쉬어 갈지 알 수 없어요.';

  @override
  String get anOnTargetBody => '바꿀 것이 없어요.';

  @override
  String anFixAddSets(String sets, String muscle) {
    return '$muscle: 주당 약 $sets 늘리세요.';
  }

  @override
  String anFixRemoveSets(String sets, String muscle) {
    return '$muscle: 주당 약 $sets 줄이세요.';
  }

  @override
  String anFixSpread(String muscle, String days) {
    return '$muscle: 주 $days로 나누세요. 세트 일부를 다른 날로 옮기세요.';
  }

  @override
  String anFixMoveSets(String sets, String muscle, String day) {
    return '$muscle: 약 $sets를 $day에서 다른 날로 옮기세요.';
  }

  @override
  String anFixSpaceDays(String day, String nextDay, String muscle) {
    return '$day, $nextDay 사이에 휴식일을 넣거나, 둘 중 하루에서 $muscle 종목을 옮기세요.';
  }

  @override
  String anFixSpaceSameDay(String day, String muscle) {
    return '$day 다음에 휴식일을 넣고 다시 $day을(를) 하거나, 그중 하루에서 $muscle 종목을 옮기세요.';
  }

  @override
  String get anFixPatternSquat => '스쿼트, 레그프레스, 런지 중 하나를 추가하세요.';

  @override
  String get anFixPatternHinge => '루마니안 데드리프트, 힙 쓰러스트, 백 익스텐션 중 하나를 추가하세요.';

  @override
  String get anFixPatternHorizontalPush => '벤치프레스, 푸시업, 체스트 프레스 중 하나를 추가하세요.';

  @override
  String get anFixPatternVerticalPush => '오버헤드프레스를 추가하세요.';

  @override
  String get anFixPatternHorizontalPull => '로우 종목을 추가하세요.';

  @override
  String get anFixPatternVerticalPull => '풀업이나 풀다운을 추가하세요.';

  @override
  String anFixMorePull(String sets) {
    return '로우나 풀다운을 주당 약 $sets 추가하세요.';
  }

  @override
  String anFixMorePush(String sets) {
    return '프레스나 푸시업을 주당 약 $sets 추가하세요.';
  }

  @override
  String anFixMoreKnee(String sets) {
    return '스쿼트, 런지, 레그 익스텐션을 주당 약 $sets 추가하세요.';
  }

  @override
  String anFixMoreHip(String sets) {
    return '힌지나 레그 컬을 주당 약 $sets 추가하세요.';
  }

  @override
  String get anFixModerateReps => '일부 세트를 6~12회로 바꾸세요.';

  @override
  String get anFixHeavyReps => '주요 리프트의 일부 세트를 1~5회 고중량으로 하세요.';

  @override
  String get anFixLightReps => '13~20회의 가벼운 세트를 추가하세요.';

  @override
  String anFixTrimSets(String sets, String day) {
    return '$day에서 약 $sets 줄이거나 이틀로 나누세요.';
  }

  @override
  String anFixTrimMinutes(String minutes, String day) {
    return '$day에서 약 $minutes 줄이세요: 세트를 줄이거나 휴식을 짧게.';
  }

  @override
  String get anFixLiftSquat => '스쿼트나 비슷한 종목을 추가하세요.';

  @override
  String get anFixLiftBench => '벤치프레스나 비슷한 종목을 추가하세요.';

  @override
  String get anFixLiftDeadlift => '데드리프트나 비슷한 종목을 추가하세요.';

  @override
  String get anFixLiftOverhead => '오버헤드프레스나 비슷한 종목을 추가하세요.';

  @override
  String anFixLiftSets(String sets, String exercise) {
    return '$exercise: 주당 약 $sets까지 늘리세요.';
  }

  @override
  String anFixLiftDays(String exercise, String days) {
    return '$exercise: 주 $days 하세요.';
  }

  @override
  String get anFixProgression => '증량 규칙을 정하거나 뒤쪽 주차를 조금 더 어렵게 만드세요.';

  @override
  String anFixDeload(String weeks) {
    return '약 $weeks주마다 가벼운 주를 넣으세요.';
  }

  @override
  String anFixLightenDeload(String week) {
    return '$week주차에는 세트를 3분의 1쯤 줄이거나 실패 지점까지 여유를 더 남기세요.';
  }

  @override
  String get anFixEffort => '주요 본세트에 RIR 목표를 정하세요.';

  @override
  String get anSectionSessionVolume => '근육별 세트';

  @override
  String get anSessionVolumeHint =>
      '이 운동의 근육별 세트예요. 음영: 이보다 많으면 한 번에 더 해도 효과가 작아요.';

  @override
  String get anWeeksLegend => '옅은 막대는 가벼운 주예요.';

  @override
  String anDrillTitle(String muscle, String sets) {
    return '$muscle: 주 $sets';
  }

  @override
  String get choiceStepperHint => '위아래로 밀어서 변경';

  @override
  String get choiceFilter => '필터';

  @override
  String choiceFilterLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '필터, $count개 켜짐',
      zero: '필터',
    );
    return '$_temp0';
  }

  @override
  String get choiceShowing => '표시 중';

  @override
  String get choiceReset => '초기화';

  @override
  String get choicePrevious => '이전';

  @override
  String get choiceNext => '다음';

  @override
  String get choiceRangeLightest => '가장 가벼움';

  @override
  String get choiceRangeHeaviest => '가장 무거움';

  @override
  String get choiceRangeStep => '간격';

  @override
  String get choiceRangeAlsoHas => '추가로 있는 무게';

  @override
  String get choiceRangeAdd => '무게 추가';

  @override
  String choiceRangeRemove(String weight) {
    return '$weight 삭제';
  }

  @override
  String get gymWeightsRange => '범위';

  @override
  String get gymWeightsPickEach => '하나씩 선택';

  @override
  String gymDumbbellPairs(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count쌍',
    );
    return '$_temp0';
  }

  @override
  String gymKettlebellCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '케틀벨 $count개',
    );
    return '$_temp0';
  }

  @override
  String get gymKettlebellHowMany => '각각 몇 개인가요';

  @override
  String gymWeightTimes(int count) {
    return '×$count';
  }

  @override
  String gymWeightCountOf(String weight) {
    return '$weight 개수';
  }

  @override
  String get puAvailable => '업데이트 있음';

  @override
  String puVersions(String from, String to) {
    return '버전 $from → $to';
  }

  @override
  String puVersionTo(String to) {
    return '버전 $to';
  }

  @override
  String puTitle(String program) {
    return '$program 업데이트';
  }

  @override
  String get puStays =>
      '기록한 운동, 내 메모, 직접 설정한 영상은 그대로예요. 바꾼 종목도 유지되고 새 세트가 적용돼요.';

  @override
  String get puStaysEdited =>
      '이 플랜에서 직접 바꾼 내용은 그대로예요. 기록한 운동, 내 메모, 직접 설정한 영상도 남아요. 바꾼 종목도 유지되고 새 세트가 적용돼요.';

  @override
  String get puLosesEdits =>
      '내 사본과 새 버전을 합칠 수 없어요. 업데이트하면 플랜에서 직접 바꾼 내용이 대체돼요. 기록한 운동, 내 메모, 직접 설정한 영상, 플랜에 남아 있는 종목의 교체 내용은 그대로예요.';

  @override
  String get puOwn => '새 버전에 없음';

  @override
  String get puOwnHint => '선택한 종목은 플랜에 남아요.';

  @override
  String get puChanges => '바뀌는 내용';

  @override
  String get puChangesHint => '선택을 해제하면 그 종목은 그대로 둬요.';

  @override
  String get puNoChanges => '종목, 세트, 메모에 달라진 점이 없어요.';

  @override
  String get puUpdate => '프로그램 업데이트';

  @override
  String get puReplace => '내 버전 대체';

  @override
  String get puReplaceTitle => '내 버전을 대체할까요?';

  @override
  String puReplaceBody(String program) {
    return '$program에서 직접 바꾼 내용이 사라져요. 되돌릴 수 없어요.';
  }

  @override
  String get puKeep => '내 버전 유지';

  @override
  String puUpdated(String program) {
    return '$program: 업데이트했어요';
  }

  @override
  String get puNotUpdated => '그사이 플랜이 바뀌어서 업데이트하지 않았어요.';

  @override
  String get puEveryWeek => '매주';

  @override
  String puWeeks(int count, String weeks) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$weeks주차',
    );
    return '$_temp0';
  }

  @override
  String puFromTo(String what, String from, String to) {
    return '$what $from → $to';
  }

  @override
  String get puWeekCount => '주차';

  @override
  String get puPercent => '1RM의 %';

  @override
  String get puReps => '횟수';

  @override
  String get puWarmups => '웜업';

  @override
  String get puRest => '휴식';

  @override
  String get puAdded => '추가됨';

  @override
  String get puRemoved => '삭제됨';

  @override
  String puReplacedBy(String exercise) {
    return '$exercise(으)로 대체';
  }

  @override
  String get puRestChanged => '휴식 변경';

  @override
  String get puWarmupsChanged => '웜업 세트 변경';

  @override
  String get puTechniqueChanged => '마지막 세트 테크닉 변경';

  @override
  String get puSubstitutesChanged => '대체 종목 변경';

  @override
  String get puOtherChanged => '순서, 슈퍼세트 또는 기록 방식 변경';

  @override
  String puNotes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '종목 $count개의 메모 문구가 바뀌어요.',
    );
    return '$_temp0';
  }

  @override
  String puVideos(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '종목 $count개의 영상이 바뀌어요.',
    );
    return '$_temp0';
  }

  @override
  String puRenamed(String from, String to) {
    return '$from의 이름이 $to(으)로 바뀌었어요.';
  }

  @override
  String bpWeekPager(String unit, int week, int total) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': '사이클 $week/$total',
      'other': '$total주 중 $week주차',
    });
    return '$_temp0';
  }

  @override
  String get chartRange1M => '1개월';

  @override
  String get chartRange3M => '3개월';

  @override
  String get chartRange6M => '6개월';

  @override
  String get chartRange1Y => '1년';

  @override
  String get chartRangeAll => '전체';

  @override
  String get bodyChartRangeTooFew => '이 기간의 체중 기록이 두 번 미만이에요. 더 긴 기간을 고르세요.';

  @override
  String get libFilterShow => '표시';

  @override
  String libFilterOnlyGym(String gym) {
    return '$gym에 있는 것만';
  }

  @override
  String libFilterGymHides(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '종목 $count개 숨김',
      zero: '여기서는 숨길 종목 없음',
    );
    return '$_temp0';
  }

  @override
  String thProgramSpot(String unit, String program, int week, int day) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': '사이클 $week',
      'other': '$week주차',
    });
    return '$program · $_temp0 · $day일차';
  }

  @override
  String thProgramDay(String program, int day) {
    return '$program · $day일차';
  }

  @override
  String thWeekDay(String unit, int week, int day) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': '사이클 $week',
      'other': '$week주차',
    });
    return '$_temp0 · $day일차';
  }

  @override
  String get thPlannedEyebrow => '오늘 계획';

  @override
  String thAboutMinutes(int minutes) {
    return '약 $minutes분';
  }

  @override
  String thMoreExercises(int count) {
    return '외 $count개';
  }

  @override
  String thAlsoToday(String what) {
    return '오늘 추가로: $what';
  }

  @override
  String get thDoSomethingElse => '다른 운동 하기';

  @override
  String get thTrainAnyway => '그래도 운동하기';

  @override
  String get thStart => '시작';

  @override
  String thInsteadOf(String name) {
    return '$name 대신';
  }

  @override
  String get thInsteadOfRest => '휴식일에 운동하기';

  @override
  String thStaysPlanned(String name) {
    return '건너뛰지 않으면 $name 계획은 그대로 남아요.';
  }

  @override
  String get thOptSmart => '스마트 운동';

  @override
  String get thOptSmartBody => '회복된 근육에 맞춰 오늘 만든 운동';

  @override
  String get thOptRoutine => '루틴';

  @override
  String get thOptRoutineNone => '직접 만들거나 템플릿으로 시작';

  @override
  String get thOptOtherDay => '이번 주의 다른 날';

  @override
  String get thOptCardio => '유산소';

  @override
  String get thOptCardioBody => '달리기, 자전거, 로잉 등';

  @override
  String get thOptEmpty => '빈 운동';

  @override
  String get thOptEmptyBody => '하면서 종목 추가';

  @override
  String get thOptSkip => '이날 건너뛰기';

  @override
  String thAndMore(String names, int count) {
    return '$names 외 $count개';
  }

  @override
  String get thInProgress => '진행 중';

  @override
  String thExercisesOf(int done, int total) {
    return '종목 $total개 중 $done개';
  }

  @override
  String thSetsOf(int done, int total) {
    return '$total세트 중 $done세트';
  }

  @override
  String get thNext => '다음';

  @override
  String thElapsed(int minutes) {
    return '$minutes분';
  }

  @override
  String get thEndWorkout => '운동 종료';

  @override
  String get thEndTitle => '이 운동을 종료할까요?';

  @override
  String get thEndBody => '기록한 내용은 저장돼요. 요약에서 계속 편집할 수 있어요.';

  @override
  String get thEndConfirm => '운동 종료';

  @override
  String get dsDoneToday => '오늘 완료';

  @override
  String dsTotal(String facts) {
    return '합계: $facts';
  }

  @override
  String dsSessions(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '세션 $count회',
    );
    return '$_temp0';
  }

  @override
  String dsRecords(int count, String names) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '최고 기록 $count개: $names',
    );
    return '$_temp0';
  }

  @override
  String thUpNext(String when) {
    return '다음 · $when';
  }

  @override
  String get thRestEyebrow => '휴식일';

  @override
  String get thRestTitle => '푹 쉬고 더 강하게 돌아오세요';

  @override
  String get thRestBody => '회복도 훈련이에요. 운동을 더 하는 것보다 잠과 산책이 도움이 돼요.';

  @override
  String get thPartLegs => '하체';

  @override
  String get thPartPush => '가슴, 어깨, 삼두';

  @override
  String get thPartPull => '등과 이두';

  @override
  String get thReadyFresh => '회복됨';

  @override
  String get thReadyAlmost => '거의 회복됨';

  @override
  String get thReadyToday => '오늘 중 회복';

  @override
  String get thReadyTomorrow => '내일 회복';

  @override
  String thReadyOn(String weekday) {
    return '$weekday 회복';
  }

  @override
  String get thNothingEyebrow => '오늘은 계획이 없어요';

  @override
  String get thNothingTitle => '하고 싶으면 운동하세요';

  @override
  String get thStartSmart => '스마트 운동 시작';

  @override
  String thSmartAbout(String title, int minutes) {
    return '$title · 약 $minutes분';
  }

  @override
  String get thRoutinesTitle => '또는 내 루틴으로';

  @override
  String thAllRoutines(int count) {
    return '$count개 모두';
  }

  @override
  String get thStartEmpty => '빈 운동 시작';

  @override
  String get thWelcome => '환영해요';

  @override
  String get thFirstTitle => '첫 운동을 시작해 봐요';

  @override
  String get thFirstBody => '기본 제공 프로그램을 고르면 오늘 화면에서 매일 할 운동을 보여 줘요.';

  @override
  String get thPickProgram => '프로그램 선택';

  @override
  String thCycleWorkouts(int done, int planned) {
    String _temp0 = intl.Intl.pluralLogic(
      planned,
      locale: localeName,
      other: '이번 사이클 운동 $planned회 중 $done회',
    );
    return '$_temp0';
  }

  @override
  String thLiftingDays(int done, int planned) {
    return '웨이트 $planned일 중 $done일';
  }

  @override
  String thLiftingDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '웨이트 $count일',
    );
    return '$_temp0';
  }

  @override
  String thCardioOf(int done, int target) {
    return '유산소 $done/$target분';
  }

  @override
  String thCardioMinutes(int minutes) {
    return '유산소 $minutes분';
  }

  @override
  String get thLegsRecovering => '하체 회복 중';

  @override
  String get thLegsFresh => '하체 회복됨';

  @override
  String get thUpperRecovering => '상체 회복 중';

  @override
  String get thUpperFresh => '상체 회복됨';

  @override
  String thStripDay(String day, String state) {
    return '$day: $state';
  }

  @override
  String get thStripTrained => '운동함';

  @override
  String get thStripLifting => '웨이트 계획됨';

  @override
  String get thStripCardio => '유산소 계획됨';

  @override
  String get thStripFree => '계획 없음';

  @override
  String get cardioYourWeek => '나의 한 주';

  @override
  String get cardioWeeklyTarget => '주간 목표';

  @override
  String get cardioTargetNone => '없음';

  @override
  String get cardioNoCardioPlanned => '유산소를 계획하지 않아요';

  @override
  String get cardioAfterLifting => '웨이트 후';

  @override
  String get cardioAfterLiftingHint => '웨이트 하는 날을 마무리하는 짧고 편한 유산소';

  @override
  String get cardioStandalone => '단독 세션';

  @override
  String get cardioStandaloneHint => '웨이트가 없는 날에';

  @override
  String get cardioShapeLength => '길이';

  @override
  String get cardioShapeActivity => '활동';

  @override
  String cardioSettingsRowSubtitle(int minutes, String shapes) {
    return '주 $minutes분 · $shapes';
  }

  @override
  String get cardioShapesBoth => '웨이트 후 + 단독';

  @override
  String get cardioShapesAfter => '웨이트 후';

  @override
  String get cardioShapesStandalone => '단독';

  @override
  String get cardioSettingsRowNone => '유산소 계획 없음';

  @override
  String get wpReasonAfterLifting => '웨이트 후 편한 쿨다운이에요. 이미 몸이 풀려서 웜업이 필요 없어요.';

  @override
  String get cardioWhyAfterLifting => '오늘 웨이트 후 짧고 편한 유산소: 웜업 없이 바로 존 2로.';

  @override
  String wpPlusCardio(int minutes) {
    return '+ 유산소 $minutes분';
  }

  @override
  String get daWhyAfterLifting => '웨이트 후 편한 유산소가 아직 남았어요.';

  @override
  String get gymWeightBands => '저항 밴드';

  @override
  String get gymBandsUnlisted => '목록 없음 · 모든 색상';

  @override
  String gymBandsSummary(int count, String from, String to) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '밴드 $count개 · $from~$to',
    );
    return '$_temp0';
  }

  @override
  String get gymBandsHint =>
      '가벼운 것부터예요. 끌어서 순서를 바꾸세요. 이 순서가 쉬운 것부터 어려운 것까지의 단계예요.';

  @override
  String get gymBandsEmpty => '등록된 밴드가 없어요. 등록하기 전까지는 기본 색상에서 골라요.';

  @override
  String get gymBandsStartPower => '파워 밴드';

  @override
  String get gymBandsStartMini => '미니 밴드';

  @override
  String get gymBandsStartFrom => '일반 구성으로 시작';

  @override
  String get gymBandAdd => '밴드 추가';

  @override
  String get gymBandsSort => '강도순 정렬';

  @override
  String get gymBandsClear => '목록 지우기';

  @override
  String gymBandEdit(String band) {
    return '$band 편집';
  }

  @override
  String get gymBandColour => '색상';

  @override
  String get gymBandName => '이름';

  @override
  String get gymBandNameHint => '선택. 예: 라이트 또는 41 mm';

  @override
  String gymBandResistance(String unit) {
    return '저항($unit)';
  }

  @override
  String get gymBandResistanceHint => '선택. 밴드는 보통 범위로 표시되지만 값 하나만 넣어도 돼요.';

  @override
  String get gymBandFrom => '최소';

  @override
  String get gymBandTo => '최대';

  @override
  String get gymBandCount => '개수';

  @override
  String get gymBandRemove => '밴드 삭제';

  @override
  String gymBandRange(String from, String to) {
    return '$from~$to';
  }

  @override
  String get choiceGymBands => '이 헬스장의 밴드';

  @override
  String get choiceGymBandsAssist => '헬스장 밴드, 보조용';

  @override
  String get choiceGymBandsResist => '헬스장 밴드, 부하용';

  @override
  String get choiceGymBandsHelp =>
      '세트마다 운동하는 헬스장의 밴드를 가벼운 것부터 무거운 것 중에서 골라요. 등록된 밴드가 없는 헬스장은 기본 색상을 보여 줘요.';

  @override
  String get bandRoleTitle => '밴드 역할';

  @override
  String get bandRoleAssists => '보조';

  @override
  String get bandRoleResists => '부하';

  @override
  String get bandRoleAssistsHelp => '밴드가 가벼울수록 어렵고, 밴드 없이가 가장 어려워요.';

  @override
  String get bandRoleResistsHelp => '밴드가 강할수록 어려워요. 세트당 밴드 하나.';

  @override
  String get bandTarget => '목표 밴드';

  @override
  String get bandTargetNone => '없음';

  @override
  String bandTargetSummary(String band) {
    return '$band 밴드';
  }

  @override
  String get choiceUseOwnList => '대신 내 목록 사용';

  @override
  String bandEstimatedLoad(String weight) {
    return '≈ $weight 추정';
  }

  @override
  String get cardioPhaseHaptics => '단계가 바뀔 때 진동';

  @override
  String get cardioPhaseHapticsHint =>
      '유산소 세션이 다음 단계로 넘어가면 휴대폰과 Apple Watch가 강하게 진동해요.';

  @override
  String get cardioPhaseCues => '단계 변경을 화면과 소리로 알림';

  @override
  String get cardioPhaseCuesHint => '3초 카운트다운과 전체 화면 배너를 휴식 타이머 소리와 함께 보여 줘요.';

  @override
  String cardioPhaseOf(int phase, int phases) {
    return '단계 $phase/$phases';
  }

  @override
  String cardioRoundOf(int round, int rounds) {
    return '라운드 $round/$rounds';
  }

  @override
  String get cardioPhaseLeft => '남음';

  @override
  String cardioPhaseThen(String phase) {
    return '다음 $phase';
  }

  @override
  String get cardioPhaseLast => '마지막 단계';

  @override
  String get cardioPhaseByHand => '끝나면 다음을 탭하세요';

  @override
  String get cardioPhaseRestart => '단계 다시 시작';

  @override
  String get cardioPhaseRestarted => '단계를 다시 시작함';

  @override
  String get cardioPhaseTimeline => '세션';

  @override
  String cardioPhaseToGo(String time) {
    return '$time 남음';
  }

  @override
  String get cardioPhaseNow => '현재';

  @override
  String cardioPhaseStartsIn(String phase) {
    return '곧 $phase';
  }

  @override
  String cardioPhaseStarted(String phase) {
    return '지금: $phase';
  }

  @override
  String get cardioLiveFullScreen => '전체 화면';

  @override
  String get cardioLiveFullScreenHint => '끝내면 시간, 거리, 심박수가 다음 세트에 저장돼요.';

  @override
  String get devicesHeartFrom => '심박수 출처';

  @override
  String devicesHeartUsing(String device) {
    return '$device 사용 중';
  }

  @override
  String devicesHeartFallback(String primary, String device) {
    return '$primary 신호 없음 · $device 사용 중';
  }

  @override
  String get devicesHeartNone => '들어오는 심박수 없음';

  @override
  String get devicesHeartInUse => '사용 중인 심박수';

  @override
  String get tabWellness => '웰니스';

  @override
  String get profileExercisesHint => '라이브러리, 내 종목, 영상';

  @override
  String get wlRowOff => '끄기';

  @override
  String get wlRowOn => '켜기';

  @override
  String wlRowOnWith(String store) {
    return '켜짐 · $store';
  }

  @override
  String get wlPageOn => '한곳에서 모두 설정';

  @override
  String get wlPageOff => '끄기';

  @override
  String get wlMasterOnHint => '오늘 화면의 컨디션, 수면, 근육통과 웰니스 탭';

  @override
  String get wlMasterOffHint => '꺼짐: 오늘 화면의 카드와 웰니스 탭이 없어요';

  @override
  String get wlGroupConnections => '연결';

  @override
  String get wlGroupToday => '오늘 화면';

  @override
  String get wlGroupTab => '웰니스 탭';

  @override
  String get wlGroupSleep => '수면';

  @override
  String get wlGroupData => '데이터';

  @override
  String get wlSyncHint => '운동과 체중을 저장하고 수면과 심장 데이터를 읽어요';

  @override
  String get wlSyncHintOff => '운동과 체중은 계속 저장해요';

  @override
  String get wlAllowAction => '허용';

  @override
  String get wlSoreness => '근육통';

  @override
  String get wlSorenessHint => '아직 회복 중인 근육';

  @override
  String get wlScores => '컨디션과 수면 점수';

  @override
  String get wlScoresHint => '끄면 오늘 화면에서도 둘 다 숨겨요';

  @override
  String get wlTrainingLoad => '훈련 부하';

  @override
  String get wlTrainingLoadHint => '스트레인 다이얼과 부하 카드';

  @override
  String get wlShownWithActivity => '기록하거나 가져온 활동이 있으면 표시돼요';

  @override
  String get wlMuscleRecovery => '근육 회복';

  @override
  String get wlBiomarkers => '신체 지표';

  @override
  String get wlBodyWeightOnly => '워치가 없으면 체중만';

  @override
  String get wlNeedsWatch => '워치 필요';

  @override
  String get wlSleepGoal => '수면 목표';

  @override
  String get wlSleepGoalBody => '평소 밤에 목표로 하는 수면 시간이에요. 훈련과 수면 부채만큼 더해져요.';

  @override
  String get wlSleepGoalSteps => '15분 단위 · 6~10시간';

  @override
  String wlHours(int hours) {
    return '$hours시간';
  }

  @override
  String wlHoursMinutes(int hours, String minutes) {
    return '$hours시간 $minutes';
  }

  @override
  String wlDuration(int hours, String minutes) {
    return '$hours시간 $minutes분';
  }

  @override
  String wlMinutes(int minutes) {
    return '$minutes분';
  }

  @override
  String get wlDone => '완료';

  @override
  String get wlReadiness => '컨디션';

  @override
  String get wlSleep => '수면';

  @override
  String get wlStrain => '스트레인';

  @override
  String get wlNoData => '데이터 없음';

  @override
  String get wlNeedsAccess => '접근 허용 필요';

  @override
  String get wlLearning => '학습 중';

  @override
  String get wlNotScored => '아직 점수 없음';

  @override
  String wlAsleep(String time) {
    return '수면 $time';
  }

  @override
  String wlLearningCount(int nights, int total) {
    return '$nights/$total';
  }

  @override
  String get wlNoSleepLastNight => '지난밤 수면 데이터 없음';

  @override
  String get wlNoSleepThatNight => '그날 밤 수면 데이터 없음';

  @override
  String wlLearningOf(int nights, int total) {
    return '평소 값 학습 중: $total일 밤 중 $nights일';
  }

  @override
  String wlStrainPoints(int points) {
    String _temp0 = intl.Intl.pluralLogic(
      points,
      locale: localeName,
      other: '부하 $points포인트',
    );
    return '$_temp0';
  }

  @override
  String wlStrainSub(int points) {
    String _temp0 = intl.Intl.pluralLogic(
      points,
      locale: localeName,
      other: '$points포인트',
    );
    return '$_temp0';
  }

  @override
  String get wlNothingYet => '오늘은 아직 없음';

  @override
  String get wlRestDay => '휴식일';

  @override
  String get wlAddTitle => '수면과 컨디션 추가';

  @override
  String get wlAddBody => '매일 아침 컨디션과 수면 점수를 보여 주고, 낮은 날에는 더 가벼운 운동을 제안해요.';

  @override
  String wlConnect(String store) {
    return '$store 연결';
  }

  @override
  String get wlConnectNote => '읽기 전용이에요. 직접 켤 때만 계정으로 보내요.';

  @override
  String get wlNewTitle => '새 기능: 수면과 컨디션';

  @override
  String wlNewBody(String store) {
    return '운동은 이미 $store와(과) 동기화돼요. 수면과 심장 데이터를 허용하면 Sore Today가 밤과 아침 상태를 점수로 알려 줘요.';
  }

  @override
  String get wlStatusCalibrating => '조정 중';

  @override
  String get wlStatusBelow => '평소보다 적음';

  @override
  String get wlStatusSteady => '일정하게';

  @override
  String get wlStatusBuilding => '늘리는 중';

  @override
  String get wlStatusPushing => '강하게 하는 중';

  @override
  String get wlStatusOverreaching => '과부하';

  @override
  String get wlLineCalibrating => '평소 한 주를 학습 중이에요. 4주와 운동한 날 8일이 필요해요.';

  @override
  String get wlLineBelow => '평소 한 주보다 적어요.';

  @override
  String get wlLineSteady => '수준을 유지하고 있어요.';

  @override
  String get wlLineBuilding => '평소보다 조금 많아요. 여기서 성장이 나와요.';

  @override
  String get wlLinePushing => '부하가 큰 주예요. 수면과 컨디션을 살피세요.';

  @override
  String get wlLineOverreaching => '평소 한 주보다 훨씬 많아요.';

  @override
  String wlLoadWeek(int points, String ratio) {
    String _temp0 = intl.Intl.pluralLogic(
      points,
      locale: localeName,
      other: '7일간 $points포인트 · 평소 한 주의 $ratio배',
    );
    return '$_temp0';
  }

  @override
  String wlLoadWeekPlain(int points) {
    String _temp0 = intl.Intl.pluralLogic(
      points,
      locale: localeName,
      other: '7일간 $points포인트',
    );
    return '$_temp0';
  }

  @override
  String wlUsualMark(int points) {
    return '평소 $points';
  }

  @override
  String wlLiftingPoints(int points) {
    return '웨이트 $points';
  }

  @override
  String wlCardioPoints(int points) {
    return '유산소 $points';
  }

  @override
  String wlLastNight(String from, String to) {
    return '지난밤 $from – $to';
  }

  @override
  String get wlHrv => 'HRV';

  @override
  String get wlNightHr => '야간 심박수';

  @override
  String get wlBreathing => '호흡';

  @override
  String get wlSpo2 => 'SpO₂';

  @override
  String get wlTemperature => '체온';

  @override
  String get wlTimeAsleep => '수면 시간';

  @override
  String get wlBodyWeight => '체중';

  @override
  String get wlVo2max => 'VO₂ max';

  @override
  String get wlSteps => '걸음 수';

  @override
  String get wlActiveEnergy => '활동 에너지';

  @override
  String get wlTyped => '직접 입력';

  @override
  String get wlStrainLoadTitle => '스트레인과 부하';

  @override
  String wlScaleLine(int points, int reads) {
    return '평소 운동하는 날이 $points포인트라서 비슷한 날은 $reads(으)로 표시돼요.';
  }

  @override
  String get wlScaleDefault =>
      '6주 안에 운동한 날이 6일이 될 때까지는 75를 기준으로 써요. 75포인트인 날은 63으로 표시돼요.';

  @override
  String get wlStrainInfo =>
      '스트레인은 그날 훈련을 부하 포인트로 나타낸 값이에요. 본세트는 3, 편한 세트는 1.5, 유산소는 1분마다 심박 존에 따라 더해요. 평소 운동하는 날에 맞춰 환산해서, 대부분은 평소 같은 날이 약 60으로 나와요.';

  @override
  String get wlLoadInfo =>
      '훈련 부하는 최근 7일의 부하 포인트를 평소 한 주(최근 6주 ÷ 6)와 비교한 값이에요. 그 주를 설명할 뿐 무언가를 예측하지는 않아요.';

  @override
  String get wlSessions => '오늘';

  @override
  String wlHardSets(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '힘든 세트 $count개 × 3',
    );
    return '$_temp0';
  }

  @override
  String wlEasySets(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '편한 세트 $count개 × 1.5',
    );
    return '$_temp0';
  }

  @override
  String wlZoneMinutes(int minutes, int zone, String weight) {
    return '존 $zone에서 $minutes분 × $weight';
  }

  @override
  String wlCardioMinutes(int minutes, String weight) {
    return '$minutes분 × $weight';
  }

  @override
  String get wlLoadPoints => '부하 포인트';

  @override
  String wlTotalPoints(int points) {
    return '= $points';
  }

  @override
  String get wlNoTraining => '이날은 운동이 없어요.';

  @override
  String wlLoadAgainst(int points, int usual) {
    String _temp0 = intl.Intl.pluralLogic(
      points,
      locale: localeName,
      other: '최근 7일 $points포인트, 평소 한 주는 $usual포인트예요.',
    );
    return '$_temp0';
  }

  @override
  String get wlSixWeeks => '6주';

  @override
  String get wlBlocks => '7일 단위';

  @override
  String get wlUsualWeek => '평소 한 주';

  @override
  String get wlLifting => '웨이트';

  @override
  String get wlCardio => '유산소';

  @override
  String get wlSetsPerMuscle => '근육별 세트';

  @override
  String get wlInProgress => '성장에서 보기';

  @override
  String get wlWorkout => '운동';

  @override
  String get wlSorenessOverline => '근육통';

  @override
  String wlRecovering(String muscles) {
    return '회복 중: $muscles';
  }

  @override
  String wlFromWorkouts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '최근 운동 $count회 기준',
      one: '지난 운동 기준',
    );
    return '$_temp0';
  }

  @override
  String get wlExportNote => '파일에 건강 데이터(수면, 심장, 체크인, 컨디션)가 들어 있어요.';

  @override
  String get wlInfo => '이게 뭔가요?';

  @override
  String get ciOverline => '체크인';

  @override
  String get ciPastOverline => '이날 체크인 없음';

  @override
  String get ciThreeQuestions => '질문 세 개';

  @override
  String get ciQuestion => '오늘 아침 몸 상태는 어때요?';

  @override
  String ciPastQuestion(String weekday) {
    return '$weekday 아침 몸 상태는 어땠나요?';
  }

  @override
  String get ciBody => '근육통, 휴식감, 스트레스 정도.';

  @override
  String get ciBodyNight => '근육통, 휴식감, 스트레스 정도와 잠잔 시간.';

  @override
  String get ciCheckIn => '체크인하기';

  @override
  String get ciNotToday => '오늘은 안 하기';

  @override
  String get ciAdd => '체크인 추가';

  @override
  String get ciLeaveEmpty => '비워 두기';

  @override
  String get ciSheetTitle => '아침 체크인';

  @override
  String get ciTodayTitle => '오늘의 체크인';

  @override
  String ciAnsweredAt(String time) {
    return '$time에 답함';
  }

  @override
  String get ciChangeAnyTime => '오늘은 언제든 바꿀 수 있어요.';

  @override
  String get ciLastNight => '지난밤';

  @override
  String get ciClear => '지우기';

  @override
  String get ciBedtime => '취침 시각';

  @override
  String get ciWakeTime => '기상 시각';

  @override
  String get ciSetTime => '시간 설정';

  @override
  String get ciNightHint => '워치의 수면 기록이 없어요. 잠잔 시간을 입력하거나 그대로 두세요.';

  @override
  String ciInBed(String time) {
    return '침대에서 $time';
  }

  @override
  String get ciSleepQuality => '수면의 질';

  @override
  String get ciQualityLow => '1 나쁨';

  @override
  String get ciQualityHigh => '5 아주 좋음';

  @override
  String get ciSoreness => '근육통';

  @override
  String get ciSorenessLow => '1 없음';

  @override
  String get ciSorenessHigh => '5 아주 심함';

  @override
  String get ciRested => '휴식감';

  @override
  String get ciRestedQuestion => '얼마나 잘 쉰 것 같나요?';

  @override
  String get ciRestedLow => '1 지침';

  @override
  String get ciRestedHigh => '5 개운함';

  @override
  String get ciStress => '스트레스';

  @override
  String get ciStressLow => '1 평온함';

  @override
  String get ciStressHigh => '5 아주 심함';

  @override
  String get ciHeart => '안정 시 심박수 또는 HRV';

  @override
  String get ciOptional => '선택';

  @override
  String get ciRestingHr => '안정 시 심박수';

  @override
  String get ciBpm => 'bpm';

  @override
  String get ciHrv => 'HRV';

  @override
  String get ciMs => 'ms';

  @override
  String ciRange(int low, int high) {
    return '$low~$high';
  }

  @override
  String get ciSave => '저장';

  @override
  String get ciConfirmTitle => '이대로 맞나요?';

  @override
  String ciConfirmShort(String from, String to, String length) {
    return '$from부터 $to까지면 $length 잔 거예요. 1시간 미만은 드물어요. 기상 시각을 확인하세요.';
  }

  @override
  String ciConfirmLong(String from, String to, String length) {
    return '$from부터 $to까지면 $length 잔 거예요. 14시간 이상은 드물어요. 취침 시각을 확인하세요.';
  }

  @override
  String get ciChange => '변경';

  @override
  String get ciConfirmSave => '네, 저장할게요';

  @override
  String get ciAnswersTitle => '오늘 아침 체크인';

  @override
  String get ciPastAnswersTitle => '그날 아침 체크인';

  @override
  String ciOfFive(int value) {
    return '$value/5';
  }

  @override
  String get ciOfFiveSuffix => '/5';

  @override
  String ciNightLine(String from, String to, String length) {
    return '기록한 밤 $from – $to, 침대에서 $length';
  }

  @override
  String ciQualityLine(String answer) {
    return '수면의 질 $answer';
  }

  @override
  String ciTypedHr(int bpm) {
    return '안정 시 심박수 $bpm bpm';
  }

  @override
  String ciTypedHrv(int ms) {
    return 'HRV $ms ms';
  }

  @override
  String ciYouSaid(String answer) {
    return '오늘 아침 답변: $answer';
  }

  @override
  String get wlDailyCheckIn => '매일 체크인';

  @override
  String get wlDailyCheckInHint => '근육통, 휴식감, 스트레스: 매일 아침 세 번 탭';

  @override
  String get wlCheckInShown => '체크인';

  @override
  String get wlCheckInShownHint => '오늘 아침 답변';

  @override
  String wlSetUpBody(String store) {
    return '무엇을 볼 수 있는지, $store 연결, 아침 체크인까지 차례대로 켜세요.';
  }

  @override
  String get wlSetUp => '웰니스 설정';

  @override
  String get wlSetUpNote => '이전에 모은 데이터는 직접 삭제할 때까지 남아 있어요.';

  @override
  String wlDaysCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count일',
    );
    return '$_temp0';
  }

  @override
  String wlCheckInsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '체크인 $count회',
    );
    return '$_temp0';
  }

  @override
  String wlStoredBoth(String days, String checkIns) {
    return '$days, $checkIns 저장됨';
  }

  @override
  String wlStoredOne(String what) {
    return '$what 저장됨';
  }

  @override
  String get wgWhatTitle => '회복에 맞춰 운동하세요';

  @override
  String get wgWhatBody => 'Sore Today가 수면과 훈련을 읽고 매일 아침 얼마나 강하게 운동할지 알려 줘요.';

  @override
  String get wgWhatToday => '오늘 화면에 컨디션과 근육통';

  @override
  String get wgWhatTodayHint => '매일 아침, 운동하기 전에';

  @override
  String get wgWhatLighter => '컨디션이 낮은 날에는 무게 유지, 가벼운 운동, 편한 유산소를 제안해요';

  @override
  String get wgWhatLighterHint => '직접 고르고, 그날에만 적용돼요';

  @override
  String get wgWhatTab => '웰니스 탭';

  @override
  String get wgWhatTabHint => '수면, 스트레인, 에너지, 추세';

  @override
  String get wgTurnOn => '웰니스 켜기';

  @override
  String get wgNotNow => '나중에';

  @override
  String get wgConnectBody =>
      '워치나 링이 이미 수면을 기록하고 있어요. Sore Today가 읽어서 밤과 아침 상태를 점수로 알려 줘요.';

  @override
  String get wgReadSleep => '수면';

  @override
  String get wgReadSleepHint => '수면 단계, 수면 시간, 취침 시각';

  @override
  String get wgReadHeart => '심박변이도와 야간 심박수';

  @override
  String get wgReadHeartHint => '평소의 나와 비교';

  @override
  String get wgReadBody => '호흡, SpO₂, 체온';

  @override
  String get wgReadBodyHint => '주의를 줄 때만 쓰고 점수를 더하지는 않아요';

  @override
  String get wgWrites => '운동과 체중 저장';

  @override
  String get wgWritesHint => '지금 동기화하는 그대로예요';

  @override
  String wgConnectNote(String store) {
    return '읽기 전용이에요. 계정 동기화를 허용하지 않으면 이 휴대폰에만 남아요. 다음으로 $store에서 허용할지 물어봐요.';
  }

  @override
  String get wgCheckInTitle => '매일 아침 체크인';

  @override
  String get wgCheckInBody =>
      '근육통, 휴식감, 스트레스에 관한 짧은 질문 세 개예요. 워치는 느낄 수 없는 것들이죠.';

  @override
  String get wgCheckInNote => '워치가 없나요? 체크인에서 잠잔 시간도 물어봐요.';

  @override
  String get wgTurnOnCheckIn => '켜기';

  @override
  String get wgDoneTitle => '웰니스를 켰어요';

  @override
  String get wgDoneBody => '스트레인과 훈련 부하는 지금 기록부터 바로 시작돼요. 수면과 체크인은 오늘부터 저장해요.';

  @override
  String get wgConnected => '연결됨';

  @override
  String get wgNotConnected => '연결 안 됨';

  @override
  String get wgMorningCheckIn => '아침 체크인';

  @override
  String get wgSorenessOnToday => '오늘 화면에 근육통';

  @override
  String get wgTabAdded => '탭 막대에 추가했어요';

  @override
  String get wgWhere => '프로필 → 웰니스에서 언제든 바꿀 수 있어요.';

  @override
  String get wgNewOverline => '새 기능';

  @override
  String get wgNewTitle => '새 기능: 웰니스';

  @override
  String get wgNewBody =>
      '매일 아침 여기서 근육통 부위와 체크인을 보고, 웰니스 탭에서 스트레인과 훈련 부하를 확인하세요.';

  @override
  String get wgSetItUp => '설정하기';

  @override
  String get wgNewNote => '1분 정도 걸려요. 나중에 하려면 프로필 → 웰니스.';

  @override
  String get slGreat => '아주 좋음';

  @override
  String get slGood => '좋음';

  @override
  String get slFair => '보통';

  @override
  String get slPoor => '나쁨';

  @override
  String get slTimeAsleep => '수면 시간';

  @override
  String get slEfficiency => '수면 효율';

  @override
  String get slContinuity => '연속성';

  @override
  String get slDeepSleep => '깊은 수면';

  @override
  String get slRemSleep => '렘수면';

  @override
  String get slDip => '심박수 하락';

  @override
  String get slBedtimeConsistency => '취침 규칙성';

  @override
  String slWeight(String weight) {
    return '× $weight%';
  }

  @override
  String get slDeep => '깊은 수면';

  @override
  String get slRem => '렘';

  @override
  String get slLight => '얕은 수면';

  @override
  String get slAwake => '깸';

  @override
  String get slLoggedByYou => '직접 기록함';

  @override
  String slAsleepNeeded(String needed) {
    return '수면 · $needed 필요';
  }

  @override
  String slInBedNeeded(String needed) {
    return '침대 · $needed 필요';
  }

  @override
  String slTonight(String time) {
    return '오늘 밤: $time';
  }

  @override
  String slDebt(String time) {
    return '부채 $time';
  }

  @override
  String slOfNeeded(String asleep, String needed) {
    return '필요한 $needed 중 $asleep';
  }

  @override
  String slInBedOfNeeded(String inBed, String needed) {
    return '침대에서 $inBed, 필요 $needed';
  }

  @override
  String slEfficiencyValue(int percent) {
    return '침대에 있던 시간의 $percent %';
  }

  @override
  String slAwakenings(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count번 깸',
      zero: '깬 적 없음',
    );
    return '$_temp0';
  }

  @override
  String slOf(String value, String target) {
    return '$value/$target';
  }

  @override
  String slDipValue(int percent, int day, int night) {
    return '$percent %: 낮 $day bpm, 밤 $night bpm';
  }

  @override
  String slAsleepAt(String time) {
    return '$time에 잠듦';
  }

  @override
  String slInBedAt(String time) {
    return '$time에 침대로';
  }

  @override
  String slNoUsualBedtime(String at) {
    return '$at. 평소 취침 시각을 알려면 한 주에 3일 밤이 필요해요';
  }

  @override
  String slAtUsual(String at, String usual) {
    return '$at, 평소($usual)와 같음';
  }

  @override
  String slAfterUsual(String at, int minutes, String usual) {
    return '$at, 평소($usual)보다 $minutes분 늦음';
  }

  @override
  String slBeforeUsual(String at, int minutes, String usual) {
    return '$at, 평소($usual)보다 $minutes분 빠름';
  }

  @override
  String get slMissingStages => '이날 밤은 수면 단계 기록이 없어 깊은 수면과 렘수면을 제외했어요.';

  @override
  String get slMissingDip => '전날 심박수가 없어 심박수 하락을 제외했어요.';

  @override
  String get slMissingBedtime => '취침 규칙성은 최근 7일 밤 중 3일이 모이면 시작돼요.';

  @override
  String get slMissingRest => '나머지 항목의 비중이 커져요.';

  @override
  String get slQuality => '질';

  @override
  String slYouSaid(int quality) {
    return '답변: $quality/5';
  }

  @override
  String get slBedtime => '취침 시각';

  @override
  String get slToday => '오늘';

  @override
  String slBankShort(String time) {
    return '최근 7일 밤 $time 부족';
  }

  @override
  String slBankAhead(String time) {
    return '최근 7일 밤 $time 여유';
  }

  @override
  String get slBankEven => '최근 7일 밤 딱 맞음';

  @override
  String get slBankCaption =>
      '목표와의 차이(분)예요. 오른쪽이 최신이에요. 최근 밤일수록 비중이 크고, 부채는 여러 밤에 걸쳐 갚아요.';

  @override
  String slPlus(String time) {
    return '+ $time';
  }

  @override
  String get slYourGoal => '내 목표';

  @override
  String get slForTraining => '그날 훈련 몫';

  @override
  String slPoints(int points) {
    String _temp0 = intl.Intl.pluralLogic(
      points,
      locale: localeName,
      other: '$points포인트',
    );
    return '$_temp0';
  }

  @override
  String get slPayingBack => '수면 부채 갚기';

  @override
  String slQuarterOf(String time) {
    return '$time의 4분의 1';
  }

  @override
  String get slChangeGoal => '수면 목표 변경';

  @override
  String get slLast14 => '최근 14일 밤';

  @override
  String slGoal(String goal) {
    return '목표 $goal';
  }

  @override
  String get slBank => '수면 저축';

  @override
  String get slNeededTonight => '오늘 밤 필요한 수면';

  @override
  String get slNeededAfter => '다음 날 밤 필요한 수면';

  @override
  String get slStages => '수면 단계';

  @override
  String get slContributors => '점수 구성';

  @override
  String get slLastNight => '지난밤';

  @override
  String get slInfo =>
      '수면 점수는 그날 밤 주된 수면을 필요한 수면과 비교해 100점 만점으로 매겨요. 수면 시간, 효율, 깬 횟수, 깊은 수면과 렘수면, 심박수가 떨어진 정도, 평소 취침 시각과의 차이를 봐요. 체크인에서 기록한 밤은 길이, 수면의 질 답변, 취침 시각으로 매겨요.';

  @override
  String get slAsleep => '수면';

  @override
  String get slInBed => '침대';

  @override
  String slQualityOf(int quality) {
    return '$quality/5';
  }

  @override
  String get slQualityLabel => '질';

  @override
  String get slChangeNight => '취침 또는 기상 시각 변경';

  @override
  String get slLoggedNote =>
      '워치나 링이 없으면 수면 단계, 효율, 심박수 하락은 나오지 않아요. 워치가 기록한 밤은 직접 기록한 밤을 항상 대체해요.';

  @override
  String get slLoggedCaption => '직접 기록한 밤도 필요한 수면과 수면 저축에 측정한 밤과 똑같이 계산해요.';

  @override
  String get slNeedsWatchOrCheckIn => '워치나 체크인 필요';

  @override
  String get rdOverline => '컨디션';

  @override
  String get rdHigh => '높음';

  @override
  String get rdModerate => '보통';

  @override
  String get rdLow => '낮음';

  @override
  String get rdFromWatch => '워치 기준';

  @override
  String get rdFromCheckIn => '체크인 기준';

  @override
  String get rdFromBoth => '워치와 체크인 기준';

  @override
  String get rdLearningNormal => '평소 값 학습 중';

  @override
  String rdChipHrv(int value) {
    return 'HRV $value';
  }

  @override
  String rdChipNightHr(int value) {
    return '야간 심박 $value';
  }

  @override
  String rdChipSleep(int score) {
    return '수면 $score';
  }

  @override
  String get rdAddFeel => '몸 상태 추가';

  @override
  String get rdAddFeelBody => '세 번만 탭하면 컨디션에 반영돼요.';

  @override
  String get rdLineBodySignals => '여러 신호가 평소 범위를 벗어났어요. 오늘은 편하게 하는 게 좋을 수 있어요.';

  @override
  String rdLineLowHard(String name) {
    return '컨디션이 낮은데 $name은(는) 힘든 운동이에요.';
  }

  @override
  String get rdLineLow => '오늘은 컨디션이 낮아요. 편한 하루가 맞을 수 있어요.';

  @override
  String get rdLineOverreaching => '훈련이 아주 많은 주예요. 평소보다 훨씬 많아요.';

  @override
  String rdLineSleepDebt(String time) {
    return '이번 주 잠이 $time 부족해요.';
  }

  @override
  String get rdLineBouncedBack => '이틀 낮았다가 다시 높아졌어요.';

  @override
  String get rdLineModerateHold => '컨디션이 조금 낮아요. 오늘은 무게를 유지하는 게 좋을 수 있어요.';

  @override
  String rdLineModerate(String name) {
    return '컨디션이 보통이에요. $name: 계획대로 하세요.';
  }

  @override
  String get rdLineModerateCardio => '컨디션이 보통이에요. 유산소는 계획대로 하세요.';

  @override
  String get rdLineModerateFree => '컨디션이 보통이에요. 평소 같은 하루예요.';

  @override
  String rdLineHigh(String name) {
    return '컨디션이 높아요. $name 하기 좋은 날이에요.';
  }

  @override
  String get rdLineHighFree => '컨디션이 높아요. 좋은 하루 보내세요.';

  @override
  String get rdLighterTitle => '오늘은 가볍게 할까요?';

  @override
  String get rdRestTitle => '오늘은 편하게 할까요?';

  @override
  String get rdLighterBody =>
      '3세트 이상인 종목마다 1세트를 줄이고, 플랜에 RIR이 있으면 1회 더 남겨요. 무게는 늘리지 않고 유산소도 편하게 해요. 오늘만 적용돼요.';

  @override
  String get rdRestBody => '오늘은 쉬거나, 운동을 가볍게 해서 진행하세요. 플랜은 그대로예요.';

  @override
  String get rdGoLighter => '가볍게 하기';

  @override
  String get rdMoveIt => '옮기기';

  @override
  String get rdAsPlanned => '계획대로 하기';

  @override
  String get rdRestToday => '오늘은 쉬기';

  @override
  String rdChoseLighter(String name) {
    return '오늘 $name은(는) 가벼워요.';
  }

  @override
  String get rdChoseMoved => '내일로 옮겼어요.';

  @override
  String get rdChoseRestOnly => '오늘은 쉬어요.';

  @override
  String rdChoseRest(String name) {
    return '오늘은 쉬어요. $name은(는) 플랜에 남아 있어요.';
  }

  @override
  String rdLighterNotice(String name) {
    return '$name: 오늘은 가볍게 바꿨어요';
  }

  @override
  String rdMovedNotice(String name) {
    return '$name: 내일로 옮겼어요';
  }

  @override
  String get rdRestNotice => '휴식일로 기록했어요';

  @override
  String get rdCantMove => '이날은 내일로 옮길 수 없어요';

  @override
  String get rdHoldTitle => '오늘은 무게를 유지할까요?';

  @override
  String get rdHoldBody =>
      '모든 종목을 지난번과 같은 무게로 해요. 세트, 횟수, 유산소는 계획대로예요. 오늘만 적용돼요.';

  @override
  String get rdKeepWeights => '무게 유지';

  @override
  String get rdCardioTitle => '오늘은 유산소를 편하게 할까요?';

  @override
  String rdCardioBody(String name) {
    return '$name: 편한 페이스(존 2)로, 약 4분의 1 짧게 해요. 오늘만 적용돼요.';
  }

  @override
  String get rdMakeEasier => '편하게 하기';

  @override
  String get rdAsPlannedShort => '계획대로';

  @override
  String get rdNoteLearning => '아직 평소 값을 학습하고 있어요.';

  @override
  String get rdNoteCheckIn => '체크인 기준이에요.';

  @override
  String rdHeldNotice(String name) {
    return '$name: 오늘은 무게 유지';
  }

  @override
  String get rdCardioNotice => '오늘은 유산소를 편하게 바꿨어요';

  @override
  String rdChoseHold(String name) {
    return '$name: 오늘만 지난번과 같은 무게예요.';
  }

  @override
  String rdChoseCardio(String name) {
    return '오늘 $name은(는) 더 편해요.';
  }

  @override
  String get rdHeldChip => '무게 유지됨';

  @override
  String get rdEasierChip => '오늘은 편하게';

  @override
  String get wlGroupTraining => '훈련';

  @override
  String get rdApplies => '변경 적용';

  @override
  String get rdAppliesAsk => '매일 물어보기';

  @override
  String get rdAppliesAuto => '자동';

  @override
  String get rdAppliesAutoHint => '평소 값을 학습한 다음';

  @override
  String get rdAppliesSheetBody => '컨디션에 따라 무게 유지나 가벼운 운동을 제안할 때.';

  @override
  String get rdAppliesAskBody => '오늘 화면에서 한 번 물어보고 직접 골라요. 그날에만 적용돼요.';

  @override
  String get rdAppliesAutoBody =>
      '그날 첫 운동을 시작할 때 적용하고, 되돌릴 수 있어요. 평소 값을 학습한 다음(21일 밤)부터예요. 그전까지는 오늘 화면에서 물어봐요.';

  @override
  String rdWorkoutHold(int score) {
    return '컨디션 $score · 오늘은 지난번과 같은 무게예요.';
  }

  @override
  String rdWorkoutLighter(int score) {
    return '컨디션 $score · 오늘은 가볍게: 1세트 줄이고 증량 없음.';
  }

  @override
  String get rdWorkoutHoldPlain => '오늘은 지난번과 같은 무게예요.';

  @override
  String get rdWorkoutLighterPlain => '오늘은 가볍게: 1세트 줄이고 증량 없음.';

  @override
  String rdWorkoutEasier(int score) {
    return '컨디션 $score · 오늘 유산소는 편하게: 존 2, 약 4분의 1 짧게.';
  }

  @override
  String get rdWorkoutEasierPlain => '오늘 유산소는 편하게: 존 2, 약 4분의 1 짧게.';

  @override
  String rdEasedIntervals(int rounds, String work, String main, int zone) {
    return '오늘 유산소는 편하게: $rounds × $work 인터벌 대신 존 $zone에서 일정하게 $main.';
  }

  @override
  String rdEasedShorter(int zone, String after, String before) {
    return '오늘 유산소는 편하게: 존 $zone, $before 대신 $after.';
  }

  @override
  String rdEasedWhy(int score, String change) {
    return '컨디션 $score · $change';
  }

  @override
  String rdEasedTitle(int zone) {
    return '일정하게 · 존 $zone';
  }

  @override
  String get rdKeepOriginal => '원래대로 하기';

  @override
  String rdAutoHeldNotice(String name, int score) {
    return '$name: 컨디션 $score, 무게 유지';
  }

  @override
  String rdAutoLighterNotice(String name, int score) {
    return '$name: 컨디션 $score, 가볍게 조정';
  }

  @override
  String rdAutoEasierNotice(String name, int score) {
    return '$name: 컨디션 $score, 편하게 조정';
  }

  @override
  String get rdLighterChip => '오늘은 가볍게';

  @override
  String rdSubtitle(String date, String from, String to) {
    return '$date · 지난밤 $from – $to';
  }

  @override
  String get rdWentIntoIt => '점수에 반영된 것';

  @override
  String get rdPartHrv => '심박변이도';

  @override
  String get rdPartNightHr => '야간 심박수';

  @override
  String get rdPartSleep => '수면';

  @override
  String get rdPartBody => '신체';

  @override
  String rdWeight(int percent) {
    return '× $percent%';
  }

  @override
  String get rdPts => '점';

  @override
  String rdAdds(String points) {
    return '+$points';
  }

  @override
  String rdHrvValue(int ms, String kind, int low, int high) {
    return '$ms ms $kind · 평소 $low~$high ms';
  }

  @override
  String rdHrValue(int bpm, int low, int high) {
    return '$bpm bpm · 평소 $low~$high bpm';
  }

  @override
  String get rdTyped => '직접 입력';

  @override
  String rdSleepValue(int score, String band) {
    return '수면 점수 $score · $band';
  }

  @override
  String rdBodyValue(int rested, int soreness, int stress) {
    return '체크인: 휴식감 $rested, 근육통 $soreness, 스트레스 $stress';
  }

  @override
  String get rdChange => '변경';

  @override
  String get rdLeftOut => '제외됨';

  @override
  String get rdNoHrvShared => '기기에서 HRV를 공유하지 않아요';

  @override
  String get rdNoHeart => '지난밤 심장 데이터 없음';

  @override
  String get rdCheckInOff => '매일 체크인 꺼짐';

  @override
  String get rdNoCheckIn => '이날 체크인 없음';

  @override
  String get rdNoSleepScore => '지난밤 수면 점수 없음';

  @override
  String rdTotalPlain(String exact) {
    return '$exact, 주의 없음';
  }

  @override
  String rdTotalMinus(String exact, String off) {
    return '$exact – $off';
  }

  @override
  String rdPenaltyLine(String points, int strain) {
    return '심장 데이터가 없어서 어제 스트레인 $strain만큼 $points을(를) 뺐어요.';
  }

  @override
  String get rdWarnings => '주의';

  @override
  String rdWarningsOff(String points) {
    return '–$points점';
  }

  @override
  String get rdNoneLastNight => '지난밤 없음';

  @override
  String get rdNoneBody => '호흡, 체온, SpO₂가 평소 범위였어요. 주의는 점수를 뺄 때만 써요.';

  @override
  String rdBreathing(String value) {
    return '호흡 $value회/분';
  }

  @override
  String rdTemperatureAbove(String value) {
    return '체온이 평균보다 $value °C 높음';
  }

  @override
  String rdSpo2(String value) {
    return 'SpO₂ $value %';
  }

  @override
  String rdNormalRange(String low, String high) {
    return '평소 $low~$high';
  }

  @override
  String get rdNoHrvNote => '심박수와 수면 기준이에요. 기기에서 HRV를 공유하지 않아요.';

  @override
  String get rdLast30 => '최근 30일';

  @override
  String rdAverage(int score) {
    return '평균 $score';
  }

  @override
  String get rdLegendHigh => '높음 67+';

  @override
  String get rdLegendModerate => '보통 34~66';

  @override
  String get rdLegendLow => '낮음 34 미만';

  @override
  String get rdNoScore => '이날은 컨디션 점수가 없어요. 몇 주 동안의 밤 심장 데이터나 아침 체크인이 필요해요.';

  @override
  String get rdInfo =>
      '컨디션은 오늘 아침 몸이 얼마나 회복됐는지 평소의 나와 비교해 1~100으로 나타내요. 심박변이도, 야간 심박수, 지난밤 수면 점수, 체크인에 각각 비중을 둬요. 호흡, 체온, SpO₂가 평소 범위를 벗어나면 점수가 줄어요. 의학적 조언이 아니에요.';

  @override
  String rdTodaysRange(int low, int high) {
    return '오늘 범위 $low~$high';
  }

  @override
  String rdTodaysRangeUpTo(int high) {
    return '오늘 범위 $high까지';
  }

  @override
  String rdPlanInRange(int strain) {
    return '계획: 약 $strain · 범위 안';
  }

  @override
  String rdPlanAbove(int strain) {
    return '계획: 약 $strain · 오늘 범위 초과';
  }

  @override
  String rdPlanUnder(int strain) {
    return '계획: 약 $strain · 범위 미만';
  }

  @override
  String rdPlanPlain(int strain) {
    return '오늘 계획: 약 $strain';
  }

  @override
  String get rdLinePushingNotRecovering => '부하가 큰 주인데 회복이 잘 안 되고 있어요.';

  @override
  String get rdLineOverreachingNotRecovering =>
      '평소 한 주보다 훨씬 많은데 회복이 잘 안 되고 있어요.';

  @override
  String get rdOnToday => '컨디션';

  @override
  String get rdOnTodayHint => '답하기 전까지는 체크인 카드';

  @override
  String get rdAdjusts => '컨디션에 맞춰 훈련 조정';

  @override
  String get rdAdjustsHint => '낮은 날에 무게 유지나 가벼운 운동을 제안해요';

  @override
  String get enEnergy => '에너지';

  @override
  String get enNeeds => '컨디션 점수와 기상 시각 필요';

  @override
  String get enCheckInAndStress => '체크인과 스트레스';

  @override
  String get enCheckInAndStressHint => '오늘 아침 답변과 스트레스 추이';

  @override
  String get enEstimate => '추정';

  @override
  String get enNow => '지금';

  @override
  String get enByTonight => '오늘 밤까지';

  @override
  String enCaption(int readiness, String bedtime) {
    return '컨디션 $readiness에서 시작해요. 오늘 밤까지: 한 훈련과 남은 계획을 반영한, 평소 취침 시각($bedtime)의 값이에요.';
  }

  @override
  String enCaptionDone(int readiness, String bedtime) {
    return '컨디션 $readiness에서 시작해요. 오늘 밤까지: 지금까지의 활동을 반영한, 평소 취침 시각($bedtime)의 값이에요.';
  }

  @override
  String enCaptionNoBedtime(int readiness) {
    return '컨디션 $readiness에서 시작해요. 3일 밤이 모여 평소 취침 시각을 알게 되면 오늘 밤까지의 값이 나와요.';
  }

  @override
  String get enInfoIntro =>
      '지금 남은 힘이 얼마나 되는지 추정한 값이에요. 아침에 컨디션 점수에서 시작해 네 가지에 따라 줄어들어요:';

  @override
  String get enInfoReadiness => '오늘 아침 컨디션';

  @override
  String get enInfoReadinessSub => '시작값';

  @override
  String get enInfoTraining => '지금까지의 훈련';

  @override
  String enInfoTrainingSub(int strain) {
    return '스트레인 $strain × 0.45';
  }

  @override
  String get enInfoStress => '스트레스';

  @override
  String enInfoStressSub(int answer) {
    return '답변 $answer: 3 이상일 때만 점수를 빼요';
  }

  @override
  String get enInfoStressNone => '오늘 체크인 없음: 빼지 않음';

  @override
  String get enInfoAwake => '깨어 있는 시간';

  @override
  String enInfoAwakeSub(String hours) {
    return '$hours시간: 처음 8시간 이후 시간당 2.5';
  }

  @override
  String enInfoNow(String time) {
    return '지금, $time';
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
    return '오늘 밤까지의 값은 평소 취침 시각($bedtime)으로 똑같이 계산한 거예요. 한 훈련과 남은 계획의 스트레인 $strain을(를) 반영하면 $value이에요.';
  }

  @override
  String enInfoTonightDone(String bedtime, int strain, int value) {
    return '오늘 밤까지의 값은 평소 취침 시각($bedtime)으로 똑같이 계산한 거예요. 지금까지 활동의 스트레인 $strain을(를) 반영하면 $value이에요.';
  }

  @override
  String get enInfoTonightNone =>
      '오늘 밤까지의 값은 평소 취침 시각으로 똑같이 계산해요. 취침 시각이 있는 밤이 3일 이상 필요해요.';

  @override
  String get enInfoFoot => '측정값이 아니라 추정치예요.';

  @override
  String get enGotIt => '알겠어요';

  @override
  String get enInfoLabel => '에너지 정보';

  @override
  String get stTitle => '스트레스, 14일';

  @override
  String stAverage(String value) {
    return '평균 $value · 1 평온함, 5 아주 심함';
  }

  @override
  String get stToday => '오늘';

  @override
  String stChartLabel(int count, String average) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '14일간 스트레스: 답변 $count회, 평균 $average',
    );
    return '$_temp0';
  }

  @override
  String get enNeedsCheckIn => '체크인 필요';

  @override
  String get bmRestingHr => '안정 시 심박수';

  @override
  String get bmHrvTitle => '심박변이도';

  @override
  String get bmBreathingTitle => '호흡수';

  @override
  String get bmTyped => '직접 입력';

  @override
  String get bmLogged => '기록됨';

  @override
  String get bmFromCheckIn => '아침 체크인에서 직접 입력함';

  @override
  String bmSubHrv(String kind) {
    return '$kind, 수면 중';
  }

  @override
  String get bmSubResting => '건강 앱의 안정 시 심박수';

  @override
  String get bmSubNight => '수면 중';

  @override
  String get bmSubTemperatureDeviation => '수면 중, 기기 자체 기준과 비교';

  @override
  String get bmSubAsleep => '매일 밤의 주된 수면';

  @override
  String get bmSubHealthStore => '건강 앱에서';

  @override
  String get bmAboutTitle => '이 수치에 대해';

  @override
  String get bmAboutHrv =>
      'HRV는 수면, 훈련, 이동, 스트레스에 따라 밤마다 달라져요. 하룻밤보다 추세가 더 많은 것을 알려 줘요. Apple 건강은 SDNN을, Android는 RMSSD를 기록하므로 내 값끼리만 비교하세요.';

  @override
  String get bmAboutNightHr =>
      '자는 동안의 평균 심박수예요. 그날 밤 값이 없으면 안정 시 심박수를 써요. 힘든 날, 늦은 식사, 짧은 잠 뒤에는 평소보다 몇 박자 높은 경우가 많아요.';

  @override
  String get bmAboutBreathing =>
      '자는 동안 1분당 호흡수로, 대부분 일정하게 유지돼요. 숫자 자체보다 평소보다 훨씬 높은 밤이 눈여겨볼 만해요.';

  @override
  String get bmAboutSpo2 =>
      '워치가 잰, 자는 동안 혈액이 나르는 산소량이에요. 밤마다 거의 변하지 않으니 평소 내 값과 비교하세요.';

  @override
  String get bmAboutTemperature =>
      '워치가 잰, 자는 동안의 체온이에요. 숫자 자체보다 평소 값과의 작은 차이가 더 의미 있어요.';

  @override
  String get bmAboutAsleep =>
      '매일 밤 주된 수면의 시간으로, 워치 기록이나 직접 기록한 밤이에요. 그날 필요한 수면의 90 %보다 적을 때만 표시해요.';

  @override
  String get bmAboutVo2max =>
      '워치가 걷기, 달리기, 심박수로 추정한 유산소 체력이에요. 몇 주의 유산소에 걸쳐 천천히 변해요.';

  @override
  String get bmAboutSteps =>
      '건강 앱이 센 하루 걸음 수예요. 날마다 차이가 커서 하루보다 평균이 더 많은 것을 알려 줘요.';

  @override
  String get bmAboutActiveEnergy =>
      '건강 앱이 계산한, 휴식을 뺀 움직임으로 쓴 에너지예요. 날마다 차이가 커서 하루보다 평균이 더 많은 것을 알려 줘요.';

  @override
  String bmSevenDay(String value) {
    return '7일 $value';
  }

  @override
  String bmNeeded(String value) {
    return '필요 $value';
  }

  @override
  String bmNormal(String range) {
    return '평소 $range';
  }

  @override
  String bmNoNormalYet(int nights) {
    String _temp0 = intl.Intl.pluralLogic(
      nights,
      locale: localeName,
      other: '아직 평소 값 없음 · 7일 중 $nights일',
    );
    return '$_temp0';
  }

  @override
  String bmSpanDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count일',
    );
    return '$_temp0';
  }

  @override
  String bmSpanMonths(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count개월',
    );
    return '$_temp0';
  }

  @override
  String get bmNoValues => '이 기간에 값이 없어요.';

  @override
  String get bmLatest => '최근';

  @override
  String get bmAverage => '평균';

  @override
  String get bmLowest => '최저';

  @override
  String get bmHighest => '최고';

  @override
  String get bmDays => '일';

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
      other: '값이 있는 날 $count일, 평균 $average, 최저 $lowest, 최고 $highest',
    );
    return '$_temp0';
  }

  @override
  String get bmLegendWeek => '막대 하나가 한 주: 그 주의 평균, 최근 날부터 거꾸로 계산';

  @override
  String get bmLegendNormal => '날마다의 평소 범위: 이전 60일의 평균 ± 1 표준편차';

  @override
  String get bmLegendNeeded => '그날 밤 필요한 수면의 90 % 이상';

  @override
  String get bmLegendWorse => '평소 범위를 나쁜 쪽으로 벗어남';

  @override
  String bmSevenDayAverage(String value) {
    return '7일 평균 $value';
  }

  @override
  String get bmInRange => '평소 범위 안';

  @override
  String get bmBelowNormal => '평소보다 낮음';

  @override
  String get bmAboveNormal => '평소보다 높음';

  @override
  String get bmEnoughSleep => '수면 충분';

  @override
  String get bmShortOfSleep => '필요한 수면보다 부족';

  @override
  String get baTitle => '생체 나이';

  @override
  String get baEstimate => '추정';

  @override
  String get baSubtitle => '수면, 심장, 운동 습관으로 추정한 값';

  @override
  String get baYears => '세';

  @override
  String get baYr => '세';

  @override
  String baYourAge(int age) {
    return '실제 나이 $age세';
  }

  @override
  String baUnderAge(String gap, int age) {
    return '실제 나이 $age세보다 $gap세 적음';
  }

  @override
  String baOverAge(String gap, int age) {
    return '실제 나이 $age세보다 $gap세 많음';
  }

  @override
  String baSameAsAge(int age) {
    return '실제 나이 $age세와 같음';
  }

  @override
  String get baCardFoot => '최근 30일의 수면, 심장, 운동 습관 기준이에요.';

  @override
  String baTooLittle(int nights, int needed) {
    String _temp0 = intl.Intl.pluralLogic(
      nights,
      locale: localeName,
      other: '아직 추정하기에 부족해요: 수면 값이 있는 날 $needed일 중 $nights일.',
      zero: '아직 추정하기에 부족해요: 수면 값이 있는 날이 $needed일 필요해요.',
    );
    return '$_temp0';
  }

  @override
  String get baNeedsBirthYear => '태어난 해가 필요해요. 심박 존을 설정하는 곳에서 추가하세요.';

  @override
  String get baNeedsBirthYearBody => '태어난 해가 필요해요. 프로필의 신체에서 추가하세요.';

  @override
  String get baNeedsBirthYearShort => '태어난 해 필요';

  @override
  String get baAddBirthYear => '태어난 해 추가';

  @override
  String baHabitsRead(String gap) {
    return '습관에 따른 차이는 $gap이에요.';
  }

  @override
  String baBuiltFrom(String nights, String heart, String checkIns) {
    return '최근 30일 기준: $nights, $heart, $checkIns. 훈련은 최근 14일 기준.';
  }

  @override
  String baNights(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count일 밤',
    );
    return '$_temp0';
  }

  @override
  String baHeartDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '심장 데이터 $count일',
    );
    return '$_temp0';
  }

  @override
  String baCheckIns(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '체크인 $count회',
    );
    return '$_temp0';
  }

  @override
  String get baWhatMoves => '영향을 주는 것';

  @override
  String get baWillUse => '사용할 데이터';

  @override
  String get baLeftOut => '제외됨';

  @override
  String get baActivity => '활동';

  @override
  String get baStrength => '근력';

  @override
  String get baStress => '스트레스';

  @override
  String baSleepInput(String hours) {
    return '하룻밤 $hours시간';
  }

  @override
  String baSleepInRange(String hours) {
    return '하룻밤 $hours시간, 7~9시간 사이';
  }

  @override
  String baHeartInput(String bpm) {
    return '$bpm bpm, 30일 평균';
  }

  @override
  String baHrvInput(String ms, String expected, int age) {
    return '$ms ms, $age세 예상값 $expected';
  }

  @override
  String baActivityInput(String minutes) {
    return '주당 훈련 $minutes분';
  }

  @override
  String baStrengthInput(String days) {
    return '주 $days일 웨이트';
  }

  @override
  String get baStrengthOne => '주 1일 웨이트';

  @override
  String get baStrengthNone => '최근 14일 동안 웨이트 없음';

  @override
  String baStressInput(String value) {
    return '체크인 평균 $value';
  }

  @override
  String get baNeedsSleep => '워치나 체크인의 7일 밤 기록 필요';

  @override
  String get baNeedsHeart => '워치 또는 체크인에 입력한 안정 시 심박수 필요';

  @override
  String get baNeedsHrv => '워치 또는 체크인에 입력한 HRV 필요';

  @override
  String get baNeedsStress => '체크인 필요';

  @override
  String get baNotEnough => '아직 추정하기에 부족해요';

  @override
  String baNotEnoughBody(int needed, int have) {
    String _temp0 = intl.Intl.pluralLogic(
      have,
      locale: localeName,
      other: '수면 값이 있는 날이 $needed일 이상 필요해요. 지금은 $have일이에요.',
      zero:
          '수면 값이 있는 날이 $needed일 이상 필요해요. 아직 없어요. 건강 앱을 연결하거나 아침 체크인에서 수면을 기록하세요.',
    );
    return '$_temp0';
  }

  @override
  String get baCheckInEachMorning => '매일 아침 체크인';

  @override
  String get baNotMedical =>
      '의학적 수치가 아니에요. 습관이 어떻게 변하는지 보여 줄 뿐, 건강 상태를 말해 주지 않아요.';

  @override
  String get baInfo =>
      '실제 나이에 습관마다 몇 년씩 더하거나 뺀 값이에요. 수면, 안정 시 심박수, 나이 대비 HRV, 훈련 시간, 웨이트 일수, 체크인 스트레스를 보고, 차이는 위아래 12년 이내예요. 최근 몇 주의 습관으로 추정한 값이고 측정값이 아니에요.';

  @override
  String get accountWhatSyncs => '동기화되는 내용';

  @override
  String get accountWhatSyncsBody =>
      '로그인한 동안: 운동(유산소 심박수 포함), 루틴, 프로그램, 플랜, 종목, 헬스장, 메모, 설정, 태어난 해, 체중, 신체 치수.';

  @override
  String accountWhatSyncsHealth(String covers) {
    return '직접 켤 때만: 건강 데이터. $covers.';
  }

  @override
  String get accountHealthSync => '건강 데이터 동기화';

  @override
  String get accountHealthSyncCovers =>
      '수면, 심박수, HRV, 호흡, 혈중 산소, 체온, 걸음 수, 활동 에너지, VO2 max, 점수, 체크인';

  @override
  String get accountHealthAskTitle => '건강 데이터도 동기화할까요?';

  @override
  String accountHealthAskBody(String store) {
    return '그러면 다른 기기와 웹에서도 볼 수 있어요. $store의 수면, 심박수, HRV, 호흡, 혈중 산소, 체온, 걸음 수, 활동 에너지, VO2 max와 점수, 아침 체크인이 포함되고 계정에 저장돼요. 프로필에서 언제든 바꿀 수 있어요.';
  }

  @override
  String get accountHealthAskNo => '이 휴대폰에만 보관';

  @override
  String get accountHealthOffTitle => '건강 데이터 동기화를 중지했어요';

  @override
  String get accountHealthOffBody =>
      '이미 계정에 있는 데이터는 그대로 남아요. 삭제하려면 프로필, 웰니스로 가서 웰니스 데이터 삭제를 탭하세요. 이 휴대폰에서도 삭제돼요.';

  @override
  String get accountHealthOffOpen => '웰니스로 이동';

  @override
  String get fcRow => '앱 용도';

  @override
  String get fcWorkouts => '운동';

  @override
  String get fcWorkoutsAndWellness => '운동 + 웰니스';

  @override
  String get fcWellness => '웰니스';

  @override
  String get fcSheetBody => '앱에 보이는 내용만 바뀌고 데이터는 그대로예요.';

  @override
  String get fcCurrent => '현재';

  @override
  String get fcWorkoutsHint => '운동을 계획하고 기록하세요: 프로그램, 루틴, 성장.';

  @override
  String get fcWorkoutsPrograms => '주차와 RIR 목표가 있는 프로그램';

  @override
  String get fcWorkoutsSmart => '헬스장에 맞춘 스마트 운동';

  @override
  String get fcWorkoutsProgress => '성장과 최고 기록';

  @override
  String get fcAlsoWellness => '수면과 회복도 기록';

  @override
  String get fcAlsoWellnessHint =>
      '워치나 아침 체크인으로 컨디션, 수면, 에너지를 보여 줘요. 웰니스 탭이 추가돼요.';

  @override
  String get fcKeepWellness => '웰니스 탭 유지';

  @override
  String get fcKeepWellnessHint => '컨디션, 수면, 추세가 지금처럼 유지돼요.';

  @override
  String get fcWellnessHint => '운동 기록 없이 매일 수면, 컨디션, 에너지를 확인하세요.';

  @override
  String get fcWellnessSleep => '수면과 취침 시각';

  @override
  String get fcWellnessReadiness => 'HRV와 심박수로 보는 컨디션';

  @override
  String get fcWellnessCheckIn => '세 번 탭하는 아침 체크인';

  @override
  String get fcSwitch => '바꾸기';

  @override
  String get fcConfirmTitle => '웰니스로 전환할까요?';

  @override
  String get fcConfirmBody =>
      '운동과 성장 탭이 숨겨져요. 운동, 루틴, 프로그램, 기록은 그대로 저장되고 계속 동기화돼요. 언제든 되돌리면 모두 그대로 있어요.';

  @override
  String get fcConfirmNothingDeleted => '아무것도 삭제되지 않아요.';

  @override
  String get fcBusyTitle => '진행 중인 운동이 있어요';

  @override
  String get fcBusyBody => '먼저 진행 중인 운동을 끝내거나 삭제하세요. 숨겨질 탭에 있어요.';

  @override
  String get fcBusyOpen => '운동 열기';

  @override
  String get fcBusyClose => '닫기';

  @override
  String get fcWellnessIsFocus => '이 앱의 용도가 웰니스예요';

  @override
  String get fcWellnessIsFocusHint => '앱 용도가 웰니스인 동안 항상 켜져 있어요';

  @override
  String get fcChange => '변경';

  @override
  String get fcBodyGroup => '신체';

  @override
  String get fcBodyWeight => '체중과 신체 치수';

  @override
  String get fcBodyWeightNone => '아직 체중 기록 없음';

  @override
  String get obWelcomeName => 'Sore Today';

  @override
  String get obWelcomeLine => '내 수치에 맞춰 운동하고, 쉬고, 회복하세요.';

  @override
  String get obGetStarted => '시작하기';

  @override
  String get obFocusTitle => 'Sore Today로 무엇을 하고 싶나요?';

  @override
  String get obFocusNote => '프로필에서 언제든 바꿀 수 있어요.';

  @override
  String get obConnectWellnessBody =>
      'Sore Today가 수면, 심박수, HRV, 활동을 읽어요. 저장하는 것은 없어요.';

  @override
  String get obReadSleep => '수면';

  @override
  String get obReadSleepHint => '수면 단계, 취침과 기상 시각';

  @override
  String get obReadHeart => '심박수와 HRV';

  @override
  String get obReadHeartHint => '평소의 나와 비교한 컨디션';

  @override
  String get obReadActivity => '걸음 수와 운동';

  @override
  String get obReadActivityHint => '오늘 화면의 활동, 스트레인';

  @override
  String get obReadBody => '호흡, 산소, 체온';

  @override
  String get obReadBodyHint => '워치가 기록하면 미리 알려 줘요';

  @override
  String get obConnectNote => '최근 90일을 한 번만 읽어서 처음부터 기록이 있는 상태로 시작해요.';

  @override
  String get obCheckInWellnessBody =>
      '짧은 질문 세 개예요. 워치가 없으면 취침 시각도 입력하세요. Sore Today는 체크인으로 밤 상태를 알 수 있어요.';

  @override
  String get obSleepGoalTitle => '수면 목표';

  @override
  String get obSleepGoalBody => '필요한 수면 시간과 매일 저녁의 취침 시각을 정해요.';

  @override
  String get obSleepGoalSteps => '6~10시간, 15분 단위';

  @override
  String get obSleepGoalNote => '힘든 날에는 필요한 수면이 조금 늘어서 목표보다 긴 밤도 있어요.';

  @override
  String get obSleepGoalLess => '수면 줄이기';

  @override
  String get obSleepGoalMore => '수면 늘리기';

  @override
  String get obReadyTitle => '준비됐어요';

  @override
  String get obReadyBody => '무엇이 언제 채워지는지 알려 드릴게요.';

  @override
  String get obReadyReading => '90일 치 수면과 심장 데이터 읽는 중';

  @override
  String get obReadyReadingHint => '그동안 계속 진행해도 돼요';

  @override
  String get obReadyRead => '90일 치 수면과 심장 데이터를 읽었어요';

  @override
  String get obReadyReadHint => '이전 기록이 들어왔어요';

  @override
  String get obReadyHealth => '수면과 심장 데이터';

  @override
  String get obReadyCheckIn => '내일 아침 첫 체크인';

  @override
  String get obReadyCheckInHint => '지금 지난밤을 기록해도 돼요';

  @override
  String get obReadyNormal => '평소 값을 알려면 약 일주일';

  @override
  String get obReadyNormalHint => '7일 밤부터 컨디션이 평소의 나와 비교돼요';

  @override
  String get obOpenToday => '오늘 화면 열기';

  @override
  String get wlSyncHintWellness => '수면, 심장, 활동 데이터를 읽어요. 저장하기 전에는 먼저 물어봐요';

  @override
  String get wtFirstTitle => '첫 아침은 내일이에요';

  @override
  String get wtFirstBodyWatch => '오늘 밤 워치를 차고 주무세요. 무엇이 언제 채워지는지 알려 드릴게요.';

  @override
  String get wtCheckInNow => '지금 체크인';

  @override
  String get wtNoNightTitle => '지난밤 데이터가 아직 없어요';

  @override
  String wtNoNightBodyWatch(String store) {
    return '워치가 $store와(과) 동기화되면 채워져요.';
  }

  @override
  String get wtNoNightBodyCheckIn => '체크인으로 지난밤을 기록하면 오늘 점수가 나와요.';

  @override
  String get wtSetupEyebrow => '시작하기';

  @override
  String get wtSetupTitle => 'Sore Today가 하루를 파악할 방법을 고르세요';

  @override
  String get wtSetupBody => '하나만으로 충분해요. 둘 다 쓰면 가장 자세히 볼 수 있어요.';

  @override
  String wtSetupConnect(String store) {
    return '$store 연결';
  }

  @override
  String get wtSetupConnectHint => '워치나 휴대폰의 수면, 심박수, HRV, 걸음 수';

  @override
  String get wtSetupCheckIn => '아침 체크인 켜기';

  @override
  String get wtSetupCheckInHint => '하루 세 번 탭, 워치가 없으면 취침 시각도';

  @override
  String get wtFeelTitle => '오늘 아침 몸 상태는 어때요?';

  @override
  String get wtFeelBody => '세 번만 탭하면 숫자가 업데이트돼요.';

  @override
  String get wtFactSleep => '수면';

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
  String get wtFactNightHr => '야간 심박';

  @override
  String wtFactNightHrValue(int value) {
    return '$value bpm';
  }

  @override
  String get wtFactRested => '휴식감';

  @override
  String get wtFactStress => '스트레스';

  @override
  String get wtLineBodySignals => '몸이 무리했다는 신호를 보내요. 오늘은 편하게 지내고 일찍 주무세요.';

  @override
  String get wtLineLow => '컨디션이 낮아요. 가벼운 하루와 이른 잠이 가장 좋아요.';

  @override
  String get wtLineOverreaching => '부하가 큰 주를 보냈어요. 오늘은 회복이 우선이에요.';

  @override
  String wtLineSleepDebt(String time) {
    return '잠이 부족해요. $time까지 침대에 누워 보세요.';
  }

  @override
  String get wtLineSleepDebtNoTime => '잠이 부족해요. 일찍 자는 게 가장 좋아요.';

  @override
  String get wtLineBouncedBack => '다시 높아졌어요. 더 강하게 하기 좋은 날이에요.';

  @override
  String get wtTonight => '오늘 밤';

  @override
  String wtInBedBy(String time) {
    return '$time까지 침대로';
  }

  @override
  String wtNeedTonight(String time) {
    return '수면 $time';
  }

  @override
  String wtTonightFor(String time) {
    return '수면 $time을(를) 위해';
  }

  @override
  String wtTonightDebt(String time) {
    return '부채 $time';
  }

  @override
  String get wtTonightNoDebt => '수면 부채 없음';

  @override
  String get wtActivity => '오늘의 활동';

  @override
  String get wtSteps => '걸음 수';

  @override
  String get wtActiveEnergy => '활동 에너지';

  @override
  String get wtKcal => 'kcal';

  @override
  String wtStrainSoFar(int value) {
    return '스트레인 $value';
  }

  @override
  String get wtLogActivity => '활동 기록';

  @override
  String get wtBody => '신체';

  @override
  String get wtSoreness => '근육통';

  @override
  String get wtYourCheckIn => '내 체크인';

  @override
  String get wtBodyWeight => '체중';

  @override
  String get wtNoWeight => '아직 체중 기록 없음';

  @override
  String get wtWeek => '이번 주';

  @override
  String get wtWeekKey => '점: 컨디션 · 숫자: 수면 시간';

  @override
  String get wtConnectTitle => '측정한 수면과 심장 데이터';

  @override
  String wtConnectBody(String store) {
    return '$store을(를) 연결하면 워치나 휴대폰의 수면 단계, HRV, 걸음 수가 추가돼요.';
  }

  @override
  String get wtConnect => '연결';

  @override
  String get wtNotNow => '나중에';

  @override
  String get wtOpenTitle => '아직 열린 운동이 있어요';

  @override
  String wtOpenBody(String name) {
    return '$name 운동이 진행 중이에요. 종료하면 기록에 저장돼요. 웰니스 용도에서는 운동이 숨겨져 있어요.';
  }

  @override
  String get wtTrackLive => '운동 용도로 바꿔 실시간 기록';

  @override
  String get wtTonightSetting => '오늘 밤';

  @override
  String get wtTonightSettingHint => '오늘 밤 취침 시각과 수면 부채';

  @override
  String get wtActivitySetting => '오늘의 활동';

  @override
  String get wtActivitySettingHint => '걸음 수, 활동 에너지, 오늘의 세션';

  @override
  String get wtrOverline => '추세와 기록';

  @override
  String wtrAverageDays(int days) {
    return '$days일 평균';
  }

  @override
  String wtrAverageMonths(int months) {
    return '$months개월 평균';
  }

  @override
  String wtrNormal(int low, int high) {
    return '평소 $low~$high';
  }

  @override
  String get wtrNoneInRange => '이 기간에 데이터가 없어요';

  @override
  String get wtrOneDay => '둘째 날부터 선이 그려져요';

  @override
  String get wtrSleepScore => '수면 점수';

  @override
  String wtrActiveDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '활동한 날 $count일',
      zero: '운동 없음',
    );
    return '$_temp0';
  }

  @override
  String get wtrSleepTiming => '수면 시간대';

  @override
  String get wtrSleepTimingDetail => '취침부터 기상까지';

  @override
  String wtrAsleepAgainst(String asleep, String needed) {
    return '수면 $asleep · 필요 $needed';
  }

  @override
  String get wtrNoNights => '이 기간에 수면 기록이 없어요';

  @override
  String wtrBedtimeSpread(int minutes) {
    return '취침 ±$minutes분';
  }

  @override
  String wtrWakeSpread(int minutes) {
    return '기상 ±$minutes분';
  }

  @override
  String wtrBankShort(String time) {
    return '저축 $time 부족';
  }

  @override
  String wtrBankAhead(String time) {
    return '저축 $time 여유';
  }

  @override
  String get wtrBankEven => '저축 딱 맞음';

  @override
  String get wtrCheckIn => '체크인';

  @override
  String get wtrCheckInDetail => '1 = 낮음 · 5 = 높음';

  @override
  String get wtrBodyNote => '체중, 신체 치수, 사진';

  @override
  String get wtrLatest => '최근';

  @override
  String get wtrDays => '일';

  @override
  String wtrDayScores(String readiness, String sleep) {
    return 'C $readiness · S $sleep';
  }

  @override
  String wtrDayScoresSpoken(String readiness, String sleep) {
    return '컨디션 $readiness, 수면 $sleep';
  }

  @override
  String get wtrCheckedIn => '체크인함';

  @override
  String get wtrNoCheckIn => '체크인 없음';

  @override
  String wtrShowAll(int count) {
    return '$count개 모두 보기';
  }

  @override
  String get wtrDaySubtitle => '기록의 하루';

  @override
  String get wtrActivity => '활동';

  @override
  String wtrSteps(String steps) {
    return '$steps걸음';
  }

  @override
  String wtrKcal(String kcal) {
    return '$kcal kcal';
  }

  @override
  String coachManagesPlan(String coach) {
    return '$coach 코치가 내 플랜을 관리해요';
  }

  @override
  String get coachManagesPlanBody =>
      '프로그램, 루틴, 계획된 세션은 코치가 바꿔요. 운동 기록과 프로그램 진행은 평소처럼 하면 돼요.';

  @override
  String get coachPlanReadOnly => '코치만 바꿀 수 있어요';

  @override
  String coachChangeNotKept(String coach) {
    return '변경 내용이 저장되지 않았어요. $coach 코치가 내 플랜을 관리해요';
  }

  @override
  String get coachChangeNotKeptNoName => '변경 내용이 저장되지 않았어요. 코치가 내 플랜을 관리해요';

  @override
  String get obServerTitle => '데이터 저장 위치';

  @override
  String get obServerHint => '나중에 설정의 계정에서 바꿀 수 있어요.';

  @override
  String get serverDeviceOnly => '이 기기만';

  @override
  String get serverDeviceOnlyHint =>
      '계정 없음. 운동 기록은 이 휴대폰에 남아요. 백업 파일로 안전하게 보관하세요.';

  @override
  String get serverDefault => 'Sore Today 서버';

  @override
  String get serverDefaultHint => '기기 간 동기화, 웹 포털, MCP, API. 다음 단계에서 로그인해요.';

  @override
  String get serverOther => '다른 서버';

  @override
  String get serverOtherHint => '다른 사람이 운영하는 Sore Today 서버. 주소를 입력해요.';

  @override
  String serverOtherCurrent(String name, String host) {
    return '$name · $host';
  }

  @override
  String get serverAddressTitle => '서버 주소';

  @override
  String get serverAddressBody => '운영자가 알려 준 서버 API 주소예요.';

  @override
  String get serverAddressHint => 'soretoday.example.com';

  @override
  String get serverAddressCheck => '서버 확인';

  @override
  String serverConfirmTitle(String name) {
    return '$name에 연결할까요?';
  }

  @override
  String serverConfirmBody(String host) {
    return '계정과 동기화한 운동 기록이 $host에 저장돼요. 다음 단계에서 그곳에 로그인해요.';
  }

  @override
  String get serverConfirm => '연결';

  @override
  String get serverBack => '뒤로';

  @override
  String get serverProblemEmpty => '서버 주소를 입력하세요.';

  @override
  String get serverProblemInvalid => '서버 주소가 아니에요.';

  @override
  String get serverProblemInsecure => '이 서버는 https를 쓰지 않아요. 안전한 서버만 추가할 수 있어요.';

  @override
  String get serverProblemUnreachable => '이 주소에서 응답하는 Sore Today 서버가 없어요.';

  @override
  String get serverProblemTooNew =>
      '이 서버를 쓰려면 더 새로운 버전의 앱이 필요해요. Sore Today를 업데이트하고 다시 시도하세요.';

  @override
  String get serverProblemTooOld => '이 서버의 Sore Today 버전은 이 앱에서 더 이상 지원하지 않아요.';

  @override
  String get serverProblemNoSignIn => '이 서버는 앱 로그인을 허용하지 않아요.';

  @override
  String serverSwitchTitle(String name) {
    return '$name에서 나갈까요?';
  }

  @override
  String serverSwitchBody(String name) {
    return '$name에서 로그아웃돼요. 운동 기록은 이 휴대폰에 남고, 새 서버에 로그인하면 그곳으로 전송돼요.';
  }

  @override
  String serverSwitchToDeviceBody(String name) {
    return '$name에서 로그아웃돼요. 운동 기록은 이 휴대폰에 남고 더 이상 동기화되지 않아요. $name에 이미 있는 데이터는 그대로 남아요.';
  }

  @override
  String get serverSwitch => '바꾸기';

  @override
  String serverSignInTitle(String name) {
    return '$name에 로그인';
  }

  @override
  String get serverSignInBody => '로그인하면 이 휴대폰의 운동 기록이 전송돼요.';

  @override
  String get serverSignInLater => '나중에';

  @override
  String get accountServerTitle => '데이터 저장 위치';

  @override
  String get serverPageIntro =>
      '한 번에 한 곳만 쓸 수 있어요. 바꾸면 이전 서버에서 로그아웃되지만 운동 기록은 이 휴대폰에 남아요.';

  @override
  String get accountSyncNotAllowed =>
      '이 계정은 이 서버와 동기화할 수 없어요. 운동 기록은 이 휴대폰에 남아요.';

  @override
  String accountNotAllowedOpen(String name) {
    return '$name 계정 페이지 열기';
  }

  @override
  String get shareLinkProgram => '프로그램 링크';

  @override
  String get shareLinkRoutines => '루틴 링크';

  @override
  String get shareMyLinks => '내 링크';

  @override
  String get sharePasteLink => '링크 열기';

  @override
  String linkSheetTitle(String name) {
    return '“$name” 링크';
  }

  @override
  String get linkMaking => '링크 만드는 중…';

  @override
  String get linkCopy => '복사';

  @override
  String get linkCopied => '링크를 복사했어요';

  @override
  String get linkShare => '링크 공유';

  @override
  String get linkListed => '공개 라이브러리에 올리기';

  @override
  String get linkListedOn => '누구나 라이브러리에서 찾을 수 있어요.';

  @override
  String get linkListedOff => '링크가 있는 사람만 열 수 있어요.';

  @override
  String linkSnapshot(String date) {
    return '$date 기준 플랜을 보여 줘요';
  }

  @override
  String get linkRefresh => '새로 고침';

  @override
  String get linkRefreshed => '이제 링크에 현재 플랜이 보여요';

  @override
  String get linkRevoke => '링크 취소';

  @override
  String linkRevokeTitle(String name) {
    return '“$name” 링크를 취소할까요?';
  }

  @override
  String get linkRevokeBody => '링크를 가진 누구도 페이지를 열 수 없게 돼요. 이미 추가한 플랜은 그대로 남아요.';

  @override
  String get linkRevoked => '링크를 취소했어요';

  @override
  String get linkNeedsAccount =>
      '링크는 서버에 만들어져요. 링크를 만들려면 계정에 로그인하거나, 플랜을 파일로 공유하세요.';

  @override
  String get linkNotAllowed => '이 계정은 이 서버에 공개할 수 없어요. 플랜을 파일로 공유할 수는 있어요.';

  @override
  String get linkShareFile => '파일로 공유';

  @override
  String get linkFailed => '링크를 만들지 못했어요. 연결을 확인하고 다시 시도하세요.';

  @override
  String get linkNotOnServer => '이 플랜이 아직 서버에 없어요. 동기화될 때까지 기다린 다음 다시 시도하세요.';

  @override
  String get linkQrLabel => '링크 QR 코드';

  @override
  String get myLinksIntro =>
      '내 플랜의 공개 링크예요. 링크가 있으면 누구나 페이지를 열어 플랜을 추가할 수 있어요.';

  @override
  String get myLinksEmpty => '아직 링크가 없어요';

  @override
  String get myLinksListed => '라이브러리에 있음';

  @override
  String get myLinksLinkOnly => '링크만';

  @override
  String get myLinksFailed => '링크를 불러오지 못했어요.';

  @override
  String get pasteLinkTitle => '공유된 플랜 열기';

  @override
  String get pasteLinkBody => '받은 링크를 붙여 넣으세요. 어떤 Sore Today 서버의 플랜이든 열 수 있어요.';

  @override
  String get pasteLinkHint => 'https://…/p/…';

  @override
  String get pasteLinkPaste => '붙여 넣기';

  @override
  String get pasteLinkOpen => '열기';

  @override
  String get pasteLinkInvalid => '공유된 플랜의 링크가 아니에요.';

  @override
  String get sharedPlanTitle => '공유된 플랜';

  @override
  String sharedPlanBy(String author) {
    return '만든 사람: $author';
  }

  @override
  String sharedPlanWeeks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count주',
    );
    return '$_temp0';
  }

  @override
  String get sharedPlanAdd => '내 플랜에 추가';

  @override
  String get sharedPlanAddBody =>
      '내 플랜 옆에 사본이 추가돼요. 이전에 이 링크로 추가한 루틴이나 프로그램은 업데이트돼요.';

  @override
  String get sharedPlanManaged => '코치가 플랜을 관리하므로 추가도 코치가 해요. 이 링크를 코치에게 보내세요.';

  @override
  String get sharedPlanGone => '이 링크는 더 이상 열리지 않아요. 만든 사람이 내렸거나 주소가 잘못됐어요.';

  @override
  String get sharedPlanUnreachable => '플랜을 불러오지 못했어요. 연결을 확인하고 다시 시도하세요.';

  @override
  String get sharedPlanUnsupported => '이 플랜을 열려면 더 새로운 버전의 앱이 필요해요.';

  @override
  String get sharedPlanRetry => '다시 시도';

  @override
  String get sharedPlanReport => '이 플랜 신고';

  @override
  String sharedPlanReportByHand(String address) {
    return '메일 앱이 없어요. $address(으)로 보내 주세요';
  }

  @override
  String get myLinksProgram => '프로그램';

  @override
  String get myLinksRoutines => '루틴';

  @override
  String get linkWhoSees => '열 수 있는 사람';

  @override
  String dayNoteFrom(String coach) {
    return '$coach 코치의 메모';
  }

  @override
  String get dayNoteFromCoach => '코치의 메모';

  @override
  String get dayNoteMarkRead => '읽음으로 표시';

  @override
  String get dayNoteRead => '읽음';

  @override
  String get coachModeTitle => '저는 코치예요';

  @override
  String get coachModeHint => '회원과 회원의 플랜, 알림, 초대 링크를 여기에 보여 줘요';

  @override
  String coachModeOnWithClients(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '회원 $count명을 코칭하는 동안 켜져 있어요',
    );
    return '$_temp0';
  }

  @override
  String get coachPageTitle => '내 코치';

  @override
  String get coachPageRow => '코치';

  @override
  String coachSince(String date) {
    return '$date부터 내 코치';
  }

  @override
  String get coachTodayNote => '오늘';

  @override
  String get coachNoNoteToday => '오늘은 메모가 없어요.';

  @override
  String get coachEnd => '코칭 종료';

  @override
  String coachEndTitle(String coach) {
    return '$coach 코치와의 코칭을 종료할까요?';
  }

  @override
  String get coachEndBody => '코치는 더 이상 내 운동을 볼 수 없고 알림을 받아요. 플랜과 운동은 그대로예요.';

  @override
  String get coachEnded => '코칭을 종료했어요';

  @override
  String get coachEndFailed => '코칭을 종료하지 못했어요. 연결을 확인하고 다시 시도하세요.';

  @override
  String get inviteTitle => '코칭 초대';

  @override
  String inviteFrom(String coach) {
    return '$coach 님이 코칭을 하고 싶어 해요';
  }

  @override
  String get inviteBody =>
      '코치는 운동을 계획하고 내 운동과 체중을 볼 수 있어요. 수면, 컨디션, 체크인, 신체 치수는 나만 볼 수 있어요.';

  @override
  String get inviteAccept => '수락';

  @override
  String inviteAccepted(String coach) {
    return '이제 $coach 님이 내 코치예요';
  }

  @override
  String get inviteInvalid => '이 초대는 더 이상 유효하지 않아요. 코치에게 새 링크를 요청하세요.';

  @override
  String get inviteNeedsAccount => '초대를 수락하려면 설정에서 계정에 로그인하세요.';

  @override
  String get inviteOwn => '직접 만든 초대 링크예요.';

  @override
  String programStartsOn(String date) {
    return '$date 시작';
  }

  @override
  String get programNotStarted => '아직 시작하지 않은 프로그램';

  @override
  String get startProgramNow => '지금 시작';

  @override
  String get startProgramNowHint => '기다리지 않고 오늘 시작해요';

  @override
  String linkChooseButton(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '루틴 $count개 링크 만들기',
      zero: '루틴 선택',
    );
    return '$_temp0';
  }

  @override
  String myLinksCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '링크 $count개',
      zero: '링크',
    );
    return '$_temp0';
  }

  @override
  String get settingsAboutSource => '소스 코드';

  @override
  String settingsAboutSourceHint(String address) {
    return 'AGPL-3.0 · $address';
  }

  @override
  String liveRecordNotice(String exercise, String weight) {
    return '새 최고 기록 · $exercise · $weight';
  }

  @override
  String get liveRecordExercise => '이 종목';

  @override
  String get liveRecordMedal => '개인 최고 기록';

  @override
  String get exRepRecords => '횟수별 최고 기록';

  @override
  String get exRepRecordsHint =>
      '횟수마다 가장 무겁게 든 무게예요. 한 세트는 그 횟수와 그보다 적은 모든 횟수에 반영돼요.';

  @override
  String exRepRecordFrom(int reps) {
    return '$reps회 세트에서';
  }

  @override
  String get histDoAgain => '다시 하기';

  @override
  String get workoutNoteAdd => '이 운동에 메모 추가';

  @override
  String get workoutNoteTitle => '운동 메모';

  @override
  String get workoutNoteHint => '느낀 점, 다음에 바꿀 점';

  @override
  String get workoutNoteSave => '메모 저장';

  @override
  String get rtRoutineNote => '루틴 메모';

  @override
  String get rtRoutineNoteHint => '이 루틴으로 운동할 때마다 맨 위에 보여요';

  @override
  String get coachClientsRow => '회원';

  @override
  String coachClientsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '회원 $count명',
      zero: '아직 회원 없음',
    );
    return '$_temp0';
  }

  @override
  String get coachClientsTitle => '회원';

  @override
  String get coachClientsEmpty => '아직 회원이 없어요. 웹의 코칭에서 초대 링크를 보내세요.';

  @override
  String get coachOffline => '연결이 필요해요. 마지막으로 불러온 내용을 보여 줘요.';

  @override
  String get coachOfflineEmpty => '연결이 필요해요. 회원은 계정의 서버에서 불러와요.';

  @override
  String get coachActivity => '활동';

  @override
  String get coachActivityEmpty => '최근 14일 동안 소식이 없어요.';

  @override
  String coachFeedFinished(String client, String title) {
    return '$client 님이 $title 완료';
  }

  @override
  String coachFeedMissed(String client, String title) {
    return '$client 님이 $title 놓침';
  }

  @override
  String get coachFeedMissedSession => '계획된 세션';

  @override
  String coachRecords(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '최고 기록 $count개',
    );
    return '$_temp0';
  }

  @override
  String coachLastWorkout(String title, String when) {
    return '마지막: $title, $when';
  }

  @override
  String get coachNoWorkoutYet => '아직 운동 없음';

  @override
  String coachWeekDone(int done, int planned) {
    return '이번 주 $planned회 중 $done회 완료';
  }

  @override
  String coachWeekDoneUnplanned(int done) {
    String _temp0 = intl.Intl.pluralLogic(
      done,
      locale: localeName,
      other: '이번 주 운동 $done회',
      zero: '이번 주 운동 없음',
    );
    return '$_temp0';
  }

  @override
  String coachProgramWeek(String name, int week, int weeks) {
    return '$name · $weeks주 중 $week주차';
  }

  @override
  String coachProgramWeekOpen(String name, int week) {
    return '$name · $week주차';
  }

  @override
  String get coachProgramPaused => '일시 정지됨';

  @override
  String get coachProgramEndsSoon => '곧 끝나요';

  @override
  String get coachNoProgram => '진행 중인 프로그램 없음';

  @override
  String get clientThisWeek => '이번 주';

  @override
  String get clientRecentWorkouts => '최근 운동';

  @override
  String get clientNoRecentWorkouts => '최근 5주 동안 끝낸 운동이 없어요.';

  @override
  String get clientWorkoutOpen => '끝내지 않음';

  @override
  String get clientDayMissed => '놓침';

  @override
  String get clientNoteUnread => '아직 안 읽음';

  @override
  String get clientAddDayNote => '메모 추가';

  @override
  String get clientPrivateNotes => '비공개 메모';

  @override
  String get clientPrivateNotesHint => '나만 볼 수 있어요.';

  @override
  String get clientAddPrivateNote => '비공개 메모 추가';

  @override
  String get clientNoPrivateNotes => '아직 비공개 메모가 없어요.';

  @override
  String dayNoteEditorTitle(String day) {
    return '$day 메모';
  }

  @override
  String dayNoteEditorHint(String client) {
    return '이날 $client 님에게 알려 줄 내용은?';
  }

  @override
  String get dayNoteDelete => '메모 삭제';

  @override
  String get privateNoteEditorTitle => '비공개 메모';

  @override
  String get privateNoteEditorHint => '이 메모는 나만 볼 수 있어요';

  @override
  String get privateNoteDelete => '메모 삭제';

  @override
  String get coachSaveFailed => '저장하지 못했어요. 연결을 확인하고 다시 시도하세요.';

  @override
  String get clientEnd => '코칭 종료';

  @override
  String clientEndTitle(String name) {
    return '$name 님 코칭을 종료할까요?';
  }

  @override
  String get clientEndBody =>
      '플랜과 운동은 회원에게 그대로 남아요. 더 이상 보거나 플랜을 바꿀 수 없고, 회원에게 알림이 가요.';

  @override
  String clientEnded(String name) {
    return '이제 $name 님을 코칭하지 않아요';
  }

  @override
  String get clientWorkout => '운동';

  @override
  String get clientExercise => '종목';

  @override
  String get clientExerciseSkipped => '건너뜀';

  @override
  String clientExercises(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '종목 $count개',
      zero: '종목 없음',
    );
    return '$_temp0';
  }

  @override
  String get clientNoExercises => '종목 없음';

  @override
  String get clientNoSets => '기록한 세트 없음';

  @override
  String clientSets(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count세트',
      zero: '세트 없음',
    );
    return '$_temp0';
  }

  @override
  String clientWorkSets(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '본세트 $count개',
    );
    return '$_temp0';
  }

  @override
  String clientSetRir(String rir) {
    return 'RIR $rir';
  }

  @override
  String get clientRecordHeaviest => '최고 무게';

  @override
  String get clientRecordOneRepMax => '최고 추정 1RM';

  @override
  String get clientRecordReps => '최다 횟수';

  @override
  String get clientRecordVolume => '운동 1회 최고 볼륨';

  @override
  String get clientRecordTime => '최장 시간';

  @override
  String get clientRecordDistance => '최장 거리';

  @override
  String get clientMonth => '월';

  @override
  String get clientMonthBack => '이전 달';

  @override
  String get clientMonthNext => '다음 달';

  @override
  String get clientLegendDone => '완료';

  @override
  String get clientLegendNote => '메모';

  @override
  String get clientPlanSession => '세션 계획';

  @override
  String get clientPlanTitle => '플랜';

  @override
  String clientPlanOf(String name) {
    return '$name 님의 플랜';
  }

  @override
  String get clientPlanLoading => '프로그램과 루틴';

  @override
  String clientPlanCounts(int programs, int routines) {
    String _temp0 = intl.Intl.pluralLogic(
      programs,
      locale: localeName,
      other: '프로그램 $programs개',
      zero: '프로그램 없음',
    );
    String _temp1 = intl.Intl.pluralLogic(
      routines,
      locale: localeName,
      other: '루틴 $routines개',
      zero: '루틴 없음',
    );
    return '$_temp0 · $_temp1';
  }

  @override
  String clientFollowing(String program) {
    return '$program 진행 중';
  }

  @override
  String get clientFollowingNow => '진행 중';

  @override
  String get clientPrograms => '프로그램';

  @override
  String get clientRoutines => '루틴';

  @override
  String get clientNoPrograms => '프로그램 없음';

  @override
  String get clientNoRoutines => '루틴 없음';

  @override
  String get clientFolderEmpty => '이 폴더에 루틴이 없어요';

  @override
  String clientProgramShape(int weeks, int days) {
    String _temp0 = intl.Intl.pluralLogic(
      weeks,
      locale: localeName,
      other: '$weeks주',
      zero: '주차 설정 없음',
    );
    String _temp1 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days일',
    );
    return '$_temp0 · $_temp1';
  }

  @override
  String get clientPlanEditHint =>
      '프로그램이나 루틴의 내용을 바꾸려면 내 사본을 편집해서 다시 전달하세요. 회원의 사본은 중복되지 않고 업데이트돼요.';

  @override
  String get clientRemove => '플랜에서 빼기';

  @override
  String clientRemoveTitle(String name) {
    return '$name 뺄까요?';
  }

  @override
  String get clientRemoveBody => '회원의 플랜에서 빠져요. 이것으로 한 운동은 남아요.';

  @override
  String clientRemoved(String name) {
    return '$name: 삭제했어요';
  }

  @override
  String get clientRunTitle => '프로그램';

  @override
  String clientRunCycle(int cycle) {
    return '사이클 $cycle';
  }

  @override
  String clientRunStarted(String day) {
    return '$day 시작함';
  }

  @override
  String clientRunStarts(String day) {
    return '$day 시작 예정';
  }

  @override
  String get clientRunPaused => '일시 정지됨';

  @override
  String get clientRunPause => '일시 정지';

  @override
  String get clientRunResume => '재개';

  @override
  String get clientRunStop => '중지';

  @override
  String get clientRunPausedDone => '프로그램 일시 정지됨';

  @override
  String get clientRunResumed => '프로그램을 재개했어요';

  @override
  String get clientRunStopped => '프로그램을 중지했어요';

  @override
  String get clientRunStartTitle => '프로그램 시작';

  @override
  String get clientRunSwitchTitle => '다른 프로그램으로 바꾸기';

  @override
  String get clientRunProgram => '프로그램';

  @override
  String get clientRunStartsOn => '시작일';

  @override
  String get clientRunRestart => '1주차부터';

  @override
  String get clientRunStart => '시작';

  @override
  String get clientRunSwitch => '바꾸기';

  @override
  String get clientRunStartedDone => '프로그램을 시작했어요';

  @override
  String get coachAccept => '수락';

  @override
  String get coachDecline => '거절';

  @override
  String get coachAccepted => '요청을 수락했어요';

  @override
  String get coachDeclined => '요청을 거절했어요';

  @override
  String get coachWithdraw => '취소';

  @override
  String get coachWithdrawn => '요청을 취소했어요';

  @override
  String get coachRequestsIncoming => '받은 요청';

  @override
  String get coachRequestsSent => '보낸 요청';

  @override
  String coachRequestFrom(String coach) {
    return '$coach 님이 코칭을 하고 싶어 해요';
  }

  @override
  String coachRequestTo(String client) {
    return '$client 님의 답변을 기다리는 중';
  }

  @override
  String get coachRequestExists => '이 회원과 이미 요청이나 연결이 있어요';

  @override
  String get coachRequestGone => '이미 답변한 요청이에요';

  @override
  String get coachCycle => '이미 코칭하고 있는 사람이에요';

  @override
  String get coachMemberNotFound => '그 ID의 회원이 없어요';

  @override
  String get coachMemberInvalid => '회원 ID가 아니에요';

  @override
  String get coachMemberSelf => '내 회원 ID예요';

  @override
  String get coachMemberHasCoach => '이 회원은 이미 코치가 있어요';

  @override
  String get coachOfflineChange => '연결이 필요해요. 바뀐 것은 없어요.';

  @override
  String get coachGivePlan => '플랜 전달';

  @override
  String get coachInvite => '초대';

  @override
  String get coachInviteLink => '초대 링크';

  @override
  String get coachInviteLinkHint =>
      'QR 코드를 보여 주거나 링크를 보내세요. 로그인한 상태로 열어 확인한 사람이 내 회원이 돼요.';

  @override
  String get coachInviteMake => '초대 링크 만들기';

  @override
  String get coachInvitesOpen => '사용 가능한 링크';

  @override
  String coachInviteDates(String made, String ends) {
    return '$made 생성 · $ends 만료';
  }

  @override
  String get coachInviteRevoke => '취소';

  @override
  String get coachInviteRevoked => '링크를 취소했어요';

  @override
  String get coachInviteMember => '회원 ID로';

  @override
  String get coachInviteMemberHint =>
      '상대방의 프로필에 있는 회원 ID를 물어보세요. 상대방은 앱이나 웹에서 요청에 답해요.';

  @override
  String get coachInviteSend => '요청 보내기';

  @override
  String get coachInviteSent => '요청을 보냈어요';

  @override
  String get coachInviteSheetTitle => '내 초대 링크';

  @override
  String coachInviteSheetBody(String day) {
    return '$day까지 한 번만 쓸 수 있어요.';
  }

  @override
  String get coachInviteQr => '초대 링크 QR 코드';

  @override
  String get coachNotifications => '알림';

  @override
  String get coachNotificationsEmpty => '아직 없어요';

  @override
  String get coachReadAll => '모두 읽음으로 표시';

  @override
  String coachUnread(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '안 읽음 $count개',
    );
    return '$_temp0';
  }

  @override
  String get coachSomeone => '누군가';

  @override
  String coachNoteRequest(String who) {
    return '$who 님이 코칭 요청을 보냈어요';
  }

  @override
  String coachNoteJoined(String who) {
    return '$who 님이 회원이 됐어요';
  }

  @override
  String coachNoteDeclined(String who) {
    return '$who 님이 코칭 요청을 거절했어요';
  }

  @override
  String coachNoteCoachEnded(String who) {
    return '$who 님이 코칭을 종료했어요';
  }

  @override
  String coachNoteLeft(String who) {
    return '$who 님이 코칭에서 나갔어요';
  }

  @override
  String coachNoteFinished(String who, String title) {
    return '$who 님이 $title 완료';
  }

  @override
  String coachNoteFinishedRecords(String who, String title, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$who 님이 $title 완료, 최고 기록 $count개',
    );
    return '$_temp0';
  }

  @override
  String get coachNoteAWorkout => '운동';

  @override
  String get coachNoteOther => '코칭 소식';

  @override
  String coachPlannedOn(String day) {
    return '$day 계획됨';
  }

  @override
  String get giveWhat => '내용';

  @override
  String get giveTo => '받는 회원';

  @override
  String get giveProgram => '프로그램';

  @override
  String get giveRoutines => '루틴';

  @override
  String get giveFolder => '폴더';

  @override
  String get giveNoPrograms => '아직 직접 만든 프로그램이 없어요';

  @override
  String get giveNoRoutines => '아직 루틴이 없어요';

  @override
  String get giveNoFolders => '아직 폴더가 없어요';

  @override
  String get giveAgainHint => '회원마다 사본을 받아요. 같은 것을 다시 전달하면 업데이트돼요.';

  @override
  String giveToClients(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '회원 $count명에게 전달',
      zero: '회원 선택',
    );
    return '$_temp0';
  }

  @override
  String giveDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '회원 $count명에게 전달했어요',
    );
    return '$_temp0';
  }

  @override
  String givePrograms(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '프로그램 $count개',
    );
    return '$_temp0';
  }

  @override
  String giveRoutinesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '루틴 $count개',
    );
    return '$_temp0';
  }

  @override
  String giveFolders(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '폴더 $count개',
    );
    return '$_temp0';
  }

  @override
  String get giveClose => '완료';

  @override
  String plannedSheetTitle(String day) {
    return '$day 계획';
  }

  @override
  String get plannedStrength => '웨이트';

  @override
  String get plannedCardio => '유산소';

  @override
  String get plannedRoutine => '루틴';

  @override
  String get plannedNoRoutines => '회원에게 루틴이 없어요. 하나 전달하거나 아래에 세션 이름을 입력하세요.';

  @override
  String get plannedCardioType => '유형';

  @override
  String get plannedTitle => '제목';

  @override
  String get plannedMinutes => '분';

  @override
  String get plannedRemove => '세션 삭제';

  @override
  String get plannedRemoveTitle => '이 세션을 삭제할까요?';

  @override
  String get plannedRemoveBody => '회원의 한 주에서 빠져요. 이미 한 운동은 남아요.';

  @override
  String get plannedRemoved => '세션을 삭제했어요';

  @override
  String get plannedSaved => '세션을 저장했어요';

  @override
  String skipLeftoverTitleOne(String unit, String day, int week) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': '사이클 $week',
      'other': '$week주차',
    });
    return '$_temp0에 $day 남음';
  }

  @override
  String skipLeftoverTitleMany(String unit, int week, int count) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': '사이클 $week',
      'other': '$week주차',
    });
    return '$_temp0에 $count일 남음';
  }

  @override
  String skipLeftoverBody(String unit, String days, int next) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': '사이클 $next',
      'other': '$next주차',
    });
    return '새 주가 시작됐어요. $days 운동을 지금 하거나 $_temp0로 넘어가세요.';
  }

  @override
  String skipLeftoverBodyEnd(String days) {
    return '새 주가 시작됐어요. $days 운동을 지금 하거나 여기서 프로그램을 끝내세요.';
  }

  @override
  String skipLeftoverDo(String day) {
    return '$day 하기';
  }

  @override
  String skipLeftoverStart(String unit, int week) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': '사이클 $week',
      'other': '$week주차',
    });
    return '$_temp0 시작';
  }

  @override
  String get skipLeftoverFinish => '프로그램 끝내기';

  @override
  String get skipLeftoverLater => '나중에';

  @override
  String skipNoticeNext(String unit, String days, String day, int week) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': '사이클 $week',
      'other': '$week주차',
    });
    return '$days 건너뜀. 다음: $_temp0 · $day';
  }

  @override
  String skipNoticeEnd(String days) {
    return '$days 건너뜀. 프로그램을 마쳤어요.';
  }

  @override
  String skipNoticeAutoNext(String unit, String days, String day, int week) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': '사이클 $week',
      'other': '$week주차',
    });
    return '새 주가 시작돼 $days 건너뜀. 다음: $_temp0 · $day';
  }

  @override
  String skipNoticeAutoEnd(String days) {
    return '새 주가 시작돼 $days 건너뜀. 프로그램을 마쳤어요.';
  }

  @override
  String skipNoticeCarriedOn(String unit, String day, int week) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': '사이클 $week',
      'other': '$week주차',
    });
    return '$_temp0는 $day(으)로 이어져요.';
  }

  @override
  String get skipButton => '건너뛰기';

  @override
  String skipSheetTitle(String day) {
    return '$day 건너뛸까요?';
  }

  @override
  String get skipThisDay => '이날 건너뛰기';

  @override
  String skipRestOfWeek(String unit, int week) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': '사이클 $week',
      'other': '$week주차',
    });
    return '$_temp0 나머지 건너뛰기';
  }

  @override
  String skipNextIs(String unit, String day, int week) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': '사이클 $week',
      'other': '$week주차',
    });
    return '다음: $_temp0 · $day';
  }

  @override
  String get skipEndsProgram => '이러면 프로그램이 끝나요';

  @override
  String get skipDoAnyway => '그래도 하기';

  @override
  String get daySkipped => '건너뜀';

  @override
  String skipAnywayNotice(String day) {
    return '$day이(가) 다시 다음 순서예요.';
  }

  @override
  String skipWeekSkipped(int count) {
    return '$count일 건너뜀';
  }

  @override
  String get settingsWeekLeftover => '운동일이 남은 채 한 주가 끝나면';

  @override
  String get settingsWeekLeftoverAsk => '물어보기';

  @override
  String get settingsWeekLeftoverAskHint =>
      '남은 운동을 할지 다음 주를 시작할지 오늘 화면에서 물어봐요.';

  @override
  String get settingsWeekLeftoverCarryOn => '이어서 하기';

  @override
  String get settingsWeekLeftoverCarryOnHint =>
      '멈춘 곳부터 이어서 해요. 날짜와 상관없이 남은 운동일이 먼저예요.';

  @override
  String get settingsWeekLeftoverNextWeek => '다음 주';

  @override
  String get settingsWeekLeftoverNextWeekHint =>
      '다음 주를 시작해요. 새 주가 되면 남은 운동일은 건너뛰어요.';

  @override
  String coachProgramStarts(String name, String day) {
    return '$name · $day 시작';
  }

  @override
  String coachFeedSkipped(String name, int week, String day, String program) {
    return '$name 님이 $program $week주차 · $day 건너뜀';
  }

  @override
  String cardioPlanZone(String amount, int zone) {
    return '$amount 존 $zone';
  }

  @override
  String cardioPlanZones(String amount, int from, int to) {
    return '$amount 존 $from~$to';
  }

  @override
  String cardioBlocksDone(int done, int total) {
    return '블록 $total개 중 $done개';
  }

  @override
  String cardioBlocksShort(int done, int total) {
    return '블록 $done/$total';
  }

  @override
  String cardioRoundsDone(int done, int total) {
    return '$total라운드 중 $done라운드';
  }

  @override
  String cardioTimeOf(String done, String total) {
    return '$done/$total';
  }

  @override
  String get summaryIntervals => '인터벌';

  @override
  String get summaryBlocks => '블록';

  @override
  String get summaryAvgHeart => '평균 심박수';

  @override
  String get phaseNotRun => '안 함';

  @override
  String phaseEditTitle(String phase, String planned) {
    return '$phase · 계획 $planned';
  }

  @override
  String get phaseHeartField => 'bpm';

  @override
  String get phaseSave => '저장';

  @override
  String cardioBlockOf(int block, int blocks) {
    return '블록 $block/$blocks';
  }

  @override
  String get cardioEndSession => '세션 종료';

  @override
  String get cardioSkipSession => '세션 건너뛰기';

  @override
  String cardioIntervalsDone(int done, int total) {
    return '인터벌 · $total라운드 중 $done라운드';
  }

  @override
  String get phaseClear => '지우기';

  @override
  String get settingsLanguage => '언어';

  @override
  String get settingsLanguagePhone => '휴대폰과 동일';

  @override
  String get obLanguageTitle => '어떤 언어로 쓸까요?';

  @override
  String get obLanguageHint => '나중에 프로필에서 바꿀 수 있어요.';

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
    return '$first, $last';
  }

  @override
  String heartRateBelow(String bpm) {
    return '$bpm bpm 미만';
  }

  @override
  String heartRateFrom(String bpm) {
    return '$bpm bpm 이상';
  }

  @override
  String get heartRateStrap => '스트랩';

  @override
  String get bandYellow => '노랑';

  @override
  String get bandOrange => '주황';

  @override
  String get bandRed => '빨강';

  @override
  String get bandPink => '분홍';

  @override
  String get bandPurple => '보라';

  @override
  String get bandBlue => '파랑';

  @override
  String get bandGreen => '초록';

  @override
  String get bandBrown => '갈색';

  @override
  String get bandBlack => '검정';

  @override
  String get bandGrey => '회색';

  @override
  String get bandOther => '밴드';

  @override
  String get eqDumbbell => '덤벨';

  @override
  String get eqAdjustableDumbbells => '조절식 덤벨';

  @override
  String get eqDumbbellHandles => '원판식 덤벨 봉';

  @override
  String get eqBarbell => '바벨';

  @override
  String get eqEzBar => 'EZ바';

  @override
  String get eqTrapBar => '트랩바';

  @override
  String get eqSafetySquatBar => '세이프티 스쿼트바';

  @override
  String get eqFixedBarbells => '고정식 바벨';

  @override
  String get eqWeightPlates => '원판';

  @override
  String get eqKettlebell => '케틀벨';

  @override
  String get eqMedicineBall => '메디신볼';

  @override
  String get eqSlamBall => '슬램볼';

  @override
  String get eqSandbag => '샌드백';

  @override
  String get eqWeightVest => '중량 조끼';

  @override
  String get eqDipBelt => '딥벨트';

  @override
  String get eqAnkleWeights => '발목 모래주머니';

  @override
  String get eqFlatBench => '플랫 벤치';

  @override
  String get eqAdjustableBench => '각도 조절 벤치';

  @override
  String get eqInclineBench => '인클라인 벤치';

  @override
  String get eqDeclineBench => '디클라인 벤치';

  @override
  String get eqBenchPressStation => '벤치프레스대';

  @override
  String get eqPreacherBench => '프리처 벤치';

  @override
  String get eqSquatRack => '스쿼트랙';

  @override
  String get eqPowerRack => '파워랙';

  @override
  String get eqSmithMachine => '스미스머신';

  @override
  String get eqPullUpBar => '철봉';

  @override
  String get eqDipStation => '딥스대';

  @override
  String get eqCaptainsChair => '캡틴 체어';

  @override
  String get eqRomanChair => '하이퍼 익스텐션 벤치';

  @override
  String get eqGluteHamDeveloper => 'GHD';

  @override
  String get eqLandmine => '랜드마인';

  @override
  String get eqPlyoBox => '플라이오 박스';

  @override
  String get eqStepPlatform => '스텝 박스';

  @override
  String get eqDualCable => '듀얼 케이블 머신';

  @override
  String get eqCableCrossover => '케이블 크로스오버';

  @override
  String get eqSingleCable => '싱글 케이블 머신';

  @override
  String get eqLatPulldown => '랫풀다운';

  @override
  String get eqSeatedCableRow => '시티드 케이블 로우';

  @override
  String get eqRopeAttachment => '로프 손잡이';

  @override
  String get eqStraightBarAttachment => '일자바 손잡이';

  @override
  String get eqVBarAttachment => 'V바 손잡이';

  @override
  String get eqLatBarAttachment => '랫바 손잡이';

  @override
  String get eqDHandles => 'D자 손잡이';

  @override
  String get eqAnkleStrap => '발목 스트랩';

  @override
  String get eqLegPress => '레그프레스';

  @override
  String get eqHackSquat => '핵 스쿼트';

  @override
  String get eqPendulumSquat => '펜듈럼 스쿼트';

  @override
  String get eqBeltSquat => '벨트 스쿼트';

  @override
  String get eqLegExtension => '레그 익스텐션';

  @override
  String get eqSeatedLegCurl => '시티드 레그 컬';

  @override
  String get eqLyingLegCurl => '라잉 레그 컬';

  @override
  String get eqStandingLegCurl => '스탠딩 레그 컬';

  @override
  String get eqHipAbductor => '힙 어브덕션(아웃타이)';

  @override
  String get eqHipAdductor => '힙 어덕션(이너타이)';

  @override
  String get eqHipThrustMachine => '힙 쓰러스트 머신';

  @override
  String get eqGluteKickback => '글루트 킥백 머신';

  @override
  String get eqStandingCalfRaise => '스탠딩 카프 레이즈';

  @override
  String get eqSeatedCalfRaise => '시티드 카프 레이즈';

  @override
  String get eqChestPress => '체스트 프레스';

  @override
  String get eqInclineChestPress => '인클라인 체스트 프레스';

  @override
  String get eqPecDeck => '펙덱 / 리어 델트 플라이';

  @override
  String get eqShoulderPress => '숄더 프레스';

  @override
  String get eqLateralRaiseMachine => '사이드 레터럴 레이즈 머신';

  @override
  String get eqRowMachine => '체스트 서포티드 로우 머신';

  @override
  String get eqTBarRow => '티바 로우';

  @override
  String get eqPulldownMachine => '원판식 풀다운 머신';

  @override
  String get eqPulloverMachine => '풀오버 머신';

  @override
  String get eqAssistedPullUp => '어시스트 풀업 / 딥스';

  @override
  String get eqBicepCurlMachine => '바이셉스 컬 머신';

  @override
  String get eqTricepsMachine => '트라이셉스 / 딥스 머신';

  @override
  String get eqBackExtension => '백 익스텐션 머신';

  @override
  String get eqReverseHyper => '리버스 하이퍼';

  @override
  String get eqAbCrunchMachine => '복근 크런치 머신';

  @override
  String get eqRotaryTorso => '로터리 토르소';

  @override
  String get eqResistanceBands => '저항 밴드';

  @override
  String get eqLoopBands => '루프 밴드';

  @override
  String get eqPullUpBands => '풀업 보조 밴드';

  @override
  String get eqSuspensionTrainer => '서스펜션 트레이너';

  @override
  String get eqRings => '링';

  @override
  String get eqTreadmill => '트레드밀';

  @override
  String get eqRowingMachine => '로잉머신';

  @override
  String get eqStationaryBike => '실내 자전거';

  @override
  String get eqRecumbentBike => '리컴번트 바이크';

  @override
  String get eqSpinBike => '스핀바이크';

  @override
  String get eqAirBike => '에어바이크';

  @override
  String get eqElliptical => '일립티컬';

  @override
  String get eqStairClimber => '천국의 계단';

  @override
  String get eqSkiErg => '스키에르그';

  @override
  String get eqArmErgometer => '암 에르고미터';

  @override
  String get eqJumpRope => '줄넘기';

  @override
  String get eqPool => '수영장';

  @override
  String get eqAbWheel => 'AB 휠';

  @override
  String get eqStabilityBall => '짐볼';

  @override
  String get eqBosu => '보수볼';

  @override
  String get eqFoamRoller => '폼롤러';

  @override
  String get eqExerciseMat => '운동 매트';

  @override
  String get eqSled => '푸시 슬레드';

  @override
  String get eqBattleRopes => '배틀로프';

  @override
  String get eqClimbingRope => '클라이밍 로프';

  @override
  String get eqStretchingStrap => '스트레칭 스트랩';

  @override
  String get eqParallettes => '패럴렛바';

  @override
  String get eqHandGripper => '악력기';

  @override
  String get eqWristRoller => '리스트 롤러';

  @override
  String get eqTire => '타이어';

  @override
  String get eqSledgehammer => '해머';

  @override
  String get permCamera =>
      '변화 사진과 직접 만든 종목의 사진을 찍는 데 사용해요. 사진은 이 iPhone에만 남고 절대 업로드되지 않아요.';

  @override
  String get permPhotos =>
      '변화 사진과 직접 만든 종목의 사진을 고르는 데 사용해요. 사진은 이 iPhone에만 남고 절대 업로드되지 않아요.';

  @override
  String get permHealthRead =>
      '체중, 체지방률, 제지방량을 읽어 추세를 보여 주고(이 iPhone에만 보관), 다른 앱의 운동을 심박수와 함께 가져와요. 또 수면, 심박수, 심박변이도, 호흡수, 혈중 산소, 손목 온도, 걸음 수, 활동 에너지, VO2 max를 읽어 수면과 회복 정도를 점수로 알려 줘요. 로그인하면 가져온 운동이 계정에 동기화되고, 수면, 심장, 활동 데이터는 직접 켤 때만 동기화돼요.';

  @override
  String get permHealthWrite =>
      '끝낸 운동(GPS로 기록한 활동의 경로 포함), 체중, 체지방률을 Apple 건강에 저장해요.';

  @override
  String get permLocation =>
      'GPS로 기록하기로 선택한 달리기, 걷기, 자전거, 등산의 거리를 재고 경로를 그려요. 위치는 그 세션을 기록하는 동안에만 읽어요. 경로는 저희 서버로 전송되지 않으며, Apple 건강에 저장할 수 있어요.';

  @override
  String get permLocationAlways =>
      'Sore Today는 위치를 항상 요청하지 않아요. GPS로 기록하기로 선택한 활동을 기록하는 동안에만 읽어요. 화면이 잠긴 동안도 포함돼요.';

  @override
  String get permBluetooth => '운동 중에 가슴 스트랩이나 암밴드의 심박수를 읽어요.';

  @override
  String get permWatchHealthRead => '운동 중에 심박수를 보여 줘요.';

  @override
  String get permWatchHealthWrite => '운동을 심박수, 칼로리, 거리, 경로와 함께 Apple 건강에 저장해요.';

  @override
  String get permWatchLocation => '야외 달리기, 자전거, 등산, 수영의 경로, 거리, 페이스를 기록해요.';

  @override
  String get healthPrivacyTitle => 'Sore Today가 건강 데이터를 쓰는 방법';

  @override
  String get healthPrivacyReads =>
      '수면, 심박수, 안정 시 심박수, 심박변이도, 호흡, 혈중 산소, 피부 온도, 걸음 수, 활동 에너지, VO2 max, 체중, 체지방률, 제지방량, 다른 앱의 운동을 읽어 컨디션, 회복, 신체, 훈련 상태를 보여 줘요.';

  @override
  String get healthPrivacyWrites =>
      '끝낸 운동을 거리와 경로와 함께 저장하고, 기록한 체중과 체지방률도 저장해요.';

  @override
  String get healthPrivacyAccount =>
      '계정이 없으면 모두 이 휴대폰에만 남아요. 계정이 있으면 다른 앱의 운동은 내 운동과 함께 동기화되고, 수면, 심장, 활동 데이터는 건강 데이터 동기화를 켤 때만 동기화돼요. 헬스 커넥트에서 읽은 체중, 체지방률, 제지방량은 절대 이 휴대폰을 벗어나지 않아요.';

  @override
  String get healthPrivacyNever => '절대 판매하지 않고 광고에도 절대 쓰지 않아요.';

  @override
  String get healthPrivacyOpen => '개인정보 처리방침 읽기';

  @override
  String get healthPrivacyClose => '닫기';

  @override
  String get waWarmupsDone => '웜업 완료';

  @override
  String get waSkipSet => '세트 건너뛰기';

  @override
  String get waAddSet => '세트 추가';

  @override
  String get waChangeExercise => '종목 변경';

  @override
  String get waSkipExercise => '종목 건너뛰기';

  @override
  String get waCompleteExercise => '종목 완료';

  @override
  String get waEffort => '강도';

  @override
  String get waEndWorkout => '운동 종료';

  @override
  String get waNotes => '메모';

  @override
  String get waMoreOnIphone => '더 보기는 iPhone에서';

  @override
  String get waChange => '변경';

  @override
  String get waRepsInReserve => '남은 횟수(RIR)';

  @override
  String get waDone => '완료';

  @override
  String get waSaved => '저장됨';

  @override
  String waSavedKm(String km) {
    return '저장됨 · $km km';
  }

  @override
  String waStartingNow(String name) {
    return '$name 시작';
  }

  @override
  String waNextIn(String phase) {
    return '곧 $phase';
  }

  @override
  String get waAboveRange => '범위 위 · 천천히';

  @override
  String get waBelowRange => '범위 아래 · 빠르게';

  @override
  String waAboveZone(String zone) {
    return '존 $zone 위 · 천천히';
  }

  @override
  String waBelowZone(String zone) {
    return '존 $zone 아래 · 빠르게';
  }

  @override
  String get waGoalReached => '목표 달성 · 계속하거나 종료';

  @override
  String get waPausedOnIphone => 'iPhone에서 일시 정지됨';

  @override
  String get waResumed => '재개됨';

  @override
  String get waPaused => '일시 정지됨';

  @override
  String waOf(String index, String count) {
    return '$index/$count';
  }

  @override
  String get waStillGoing => '아직 운동 중인가요?';

  @override
  String get waNothingLogged => '한동안 기록이 없어요.';

  @override
  String get waIphoneUnreachable => 'iPhone에 연결할 수 없어요.';

  @override
  String get waKeepGoing => '계속하기';

  @override
  String get waStopOnWatch => '워치에서 중지';

  @override
  String get waStopSavesNothing => '워치에서 중지하면 건강에 저장되지 않아요.';

  @override
  String get waNotConnected => 'iPhone 연결 안 됨';

  @override
  String get waNotConnectedKept => 'iPhone 연결 안 됨. 세트는 워치에 보관돼요.';

  @override
  String waZone(String zone) {
    return '존 $zone';
  }

  @override
  String waZoneShort(String zone) {
    return 'Z$zone';
  }

  @override
  String get waInRange => '범위 안';

  @override
  String get waBelow => '아래 · 빠르게';

  @override
  String get waAbove => '위 · 천천히';

  @override
  String get waSuggestedSame => '추천 · 지난번과 동일';

  @override
  String get waSuggestedOnly => '추천 · 지난 기록 없음';

  @override
  String get waSuggested => '추천';

  @override
  String get waLastTime => '지난번';

  @override
  String get waEnteredOnPhone => '휴대폰에서 입력';

  @override
  String get waEnteredOther => '다른 값';

  @override
  String get waEnteredShowOthers => '휴대폰에서 입력함. 추천과 지난번 보기';

  @override
  String get waUsePhone => '휴대폰 값 사용';

  @override
  String get waExercises => '종목';

  @override
  String waLast(String values) {
    return '지난번 $values';
  }

  @override
  String get waElapsed => '경과';

  @override
  String get waVolume => '볼륨';

  @override
  String get waSets => '세트';

  @override
  String get waHeartRate => '심박수';

  @override
  String waHeartRateFrom(String source) {
    return '심박수 · $source';
  }

  @override
  String get waBackToSet => '세트로 돌아가기';

  @override
  String get waReps => '횟수';

  @override
  String get waWeight => '무게';

  @override
  String get waLoad => '부하';

  @override
  String get waStopAlert => '크라운을 돌리거나 탭해서 정지';

  @override
  String get waTimeInZone => '존 시간';

  @override
  String get waNextSegment => '다음 구간';

  @override
  String get waLeft => '남음';

  @override
  String get waDistance => '거리';

  @override
  String get waPace => '페이스';

  @override
  String get waAvgHeartRate => '평균 심박수';

  @override
  String get waTarget => '목표';

  @override
  String get waPlan => '계획';

  @override
  String get waResume => '재개';

  @override
  String get waPause => '일시 정지';

  @override
  String get waLockWater => '방수 잠금';

  @override
  String get waZoneAlerts => '존 알림';

  @override
  String get waEnd => '종료';

  @override
  String get waSkip => '건너뛰기';

  @override
  String waNextIs(String name) {
    return '다음: $name';
  }

  @override
  String get waNothingNext => '다음 없음 · 마지막 세트 완료';

  @override
  String get waStartingOnIphone => 'iPhone에서 시작 중…';

  @override
  String get waWorkout => '운동';

  @override
  String get waOpenOnIphone => 'iPhone에서 열기';

  @override
  String get waFollow => '워치에서 보기';

  @override
  String get waStart => '시작';

  @override
  String get waIphoneAway => 'iPhone 멀리 있음 · 나중에 동기화';

  @override
  String get waNeedsIphone => 'iPhone 필요';

  @override
  String get waNoProgramDay => '시작할 프로그램 운동일이 없어요.';

  @override
  String get waStartOnIphone => 'iPhone에서 운동을 시작하면 여기에 열려요.';

  @override
  String get waOpenApp => 'iPhone에서 Sore Today를 여세요.';

  @override
  String get waComesFromIphone => '운동은 iPhone에서 가져와요.';

  @override
  String get waNext => '다음';

  @override
  String waSetCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count세트',
    );
    return '$_temp0';
  }

  @override
  String waExerciseCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '종목 $count개',
    );
    return '$_temp0';
  }

  @override
  String waSegmentCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '구간 $count개',
    );
    return '$_temp0';
  }

  @override
  String get waTime => '시간';

  @override
  String get waFinishWorkout => '운동 끝내기';

  @override
  String get waDiscard => '삭제';

  @override
  String get waFinishOffline =>
      'iPhone 연결 안 됨: 끝내면 여기서 건강에 저장돼요. iPhone에는 앱을 열 때 전달돼요.';

  @override
  String get waDiscardQuestion => '이 운동을 삭제할까요?';

  @override
  String get waDiscardWorkout => '운동 삭제';

  @override
  String get waKeepIt => '유지';

  @override
  String get waDiscardNote => '건강이나 iPhone에 아무것도 저장되지 않아요.';

  @override
  String get waWhere => '장소';

  @override
  String get waPool => '수영장';

  @override
  String get waOpenWater => '야외 수영';

  @override
  String get waOutdoor => '야외';

  @override
  String get waIndoor => '실내';

  @override
  String get waHowDidItFeel => '어땠나요?';

  @override
  String get waCardioDone => '유산소 완료';

  @override
  String get waCardio => '유산소';

  @override
  String waMinutesShort(String count) {
    return '$count분';
  }

  @override
  String get waPhaseWarmup => '웜업';

  @override
  String get waPhaseWork => '운동';

  @override
  String get waPhaseRest => '휴식';

  @override
  String get waPhaseCooldown => '쿨다운';

  @override
  String get waPhaseSteady => '일정하게';

  @override
  String waWeek(String week) {
    return '$week주차';
  }

  @override
  String waSetNumber(String index, String count) {
    return '세트 $index/$count';
  }

  @override
  String waWarmupNumber(String index, String count) {
    return '웜업 $index/$count';
  }

  @override
  String waWarmupNumberShort(String index, String count) {
    return 'W$index/$count';
  }

  @override
  String get waBodyweight => '맨몸';

  @override
  String get waTypeSet => '세트';

  @override
  String get waTypeWarmup => '웜업';

  @override
  String get waTypeDrop => '드롭세트';

  @override
  String get waTypePartial => '파셜';

  @override
  String get waTypeHold => '홀드';

  @override
  String get waTypeMyoRep => '마이오렙';

  @override
  String get waTypeExtra => '추가 세트';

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
    return '$bpm bpm까지';
  }

  @override
  String waBpmFrom(String bpm) {
    return '$bpm bpm 이상';
  }

  @override
  String get waTalkFull => '긴 문장으로 대화 가능';

  @override
  String get waTalkShort => '짧은 문장으로 대화 가능';

  @override
  String get waTalkFew => '몇 마디만 가능';

  @override
  String get waTalkNone => '말하기 힘듦';

  @override
  String waRound(String round, String rounds) {
    return '라운드 $round/$rounds';
  }

  @override
  String get waToday => '오늘';

  @override
  String waTodayIs(String name) {
    return '오늘: $name';
  }

  @override
  String get waNothingPlanned => '계획된 운동 없음';

  @override
  String get waWidgetAbout => '오늘의 운동, 또는 진행 중인 세트와 휴식.';

  @override
  String waRestOver(String detail) {
    return '휴식 끝 · $detail';
  }

  @override
  String get waNotUpdating => '업데이트 안 됨 · 앱을 여세요';

  @override
  String get waSwapOriginal => '플랜의 종목';

  @override
  String get waSwapPlanned => '플랜에 있음';

  @override
  String get waSwapElsewhere => '다른 기구';

  @override
  String get waSwapSameMuscle => '같은 근육';
}
