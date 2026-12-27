// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Hindi (`hi`).
class AppLocalizationsHi extends AppLocalizations {
  AppLocalizationsHi([String locale = 'hi']) : super(locale);

  @override
  String get appName => 'Sore Today';

  @override
  String get ppSearchHint => 'नाम से खोजें';

  @override
  String ppCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count प्लान',
      one: '$count प्लान',
    );
    return '$_temp0';
  }

  @override
  String ppShowResults(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count प्लान दिखाएँ',
      one: '$count प्लान दिखाएँ',
      zero: 'कोई प्लान नहीं मिला',
    );
    return '$_temp0';
  }

  @override
  String get ppType => 'प्रकार';

  @override
  String get ppTypePrograms => 'प्रोग्राम';

  @override
  String get ppTypeOneMuscle => 'एक मसल ग्रुप';

  @override
  String get ppTypeRoutines => 'रूटीन';

  @override
  String get ppDays => 'हफ़्ते में दिन';

  @override
  String ppDaysOf(String days) {
    return 'हफ़्ते में $days दिन';
  }

  @override
  String ppOr(String first, String last) {
    return '$first या $last';
  }

  @override
  String get ppFor => 'किसके लिए';

  @override
  String get ppForAnyone => 'सबके लिए';

  @override
  String get ppForWomen => 'महिलाएँ';

  @override
  String get ppForMen => 'पुरुष';

  @override
  String get ppMadeForWomen => 'महिलाओं के लिए';

  @override
  String get ppMadeForMen => 'पुरुषों के लिए';

  @override
  String get ppAllLevels => 'सभी लेवल';

  @override
  String ppLevelRange(String from, String to) {
    return '$from से $to';
  }

  @override
  String get ppNothingTitle => 'इन सबसे मेल खाता कोई प्लान नहीं';

  @override
  String ppNothingLeaveOut(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'इनमें से एक हटाकर देखें:',
      one: 'इसे हटाकर देखें:',
    );
    return '$_temp0';
  }

  @override
  String get ppNothingMore => 'दूसरा नाम या कम फ़िल्टर आज़माएँ।';

  @override
  String get ppInRoutines => 'आपके रूटीन में है';

  @override
  String get ppFolderOwned =>
      'इस फ़ोल्डर के रूटीन आपके पास पहले से हैं। दोबारा जोड़ने पर कॉपी बनेगी, आपके वाले वैसे ही रहेंगे।';

  @override
  String get ppPlanOwned =>
      'यह आपके पास पहले से है। दोबारा जोड़ने पर कॉपी बनेगी, आपका वाला वैसा ही रहेगा।';

  @override
  String ppAddFolder(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count रूटीन वाला फ़ोल्डर जोड़ें',
      one: '$count रूटीन वाला फ़ोल्डर जोड़ें',
    );
    return '$_temp0';
  }

  @override
  String get ppFolderLoadFailed => 'यह फ़ोल्डर पढ़ा नहीं जा सका।';

  @override
  String get ppAddCopy => 'एक और कॉपी जोड़ें';

  @override
  String ppAddRoutine(String name) {
    return '$name जोड़ें';
  }

  @override
  String bpDaysPerWeek(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'हफ़्ते में $count दिन',
      one: 'हफ़्ते में $count दिन',
    );
    return '$_temp0';
  }

  @override
  String bpDaysPerWeekRange(int fewest, int most) {
    return 'हफ़्ते में $fewest–$most दिन';
  }

  @override
  String get bpOwned => 'आपके प्रोग्राम में है';

  @override
  String get bpOwnedNote =>
      'यह प्रोग्राम आपके पास पहले से है। आपकी कॉपी में आपके हफ़्ते, साइकल और वर्कआउट बने रहते हैं।';

  @override
  String get bpStart => 'प्रोग्राम शुरू करें';

  @override
  String get bpOpen => 'मेरा प्रोग्राम खोलें';

  @override
  String bpWeekOf(String unit, int week, String label) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'साइकल',
      'other': 'हफ़्ता',
    });
    return '$_temp0 $week · $label';
  }

  @override
  String get bpLoadFailed => 'यह प्रोग्राम पढ़ा नहीं जा सका।';

  @override
  String get weekPlanTitle => 'हफ़्ते का प्लान';

  @override
  String get weekThisWeek => 'इस हफ़्ते';

  @override
  String get weekEdit => 'प्लान बदलें';

  @override
  String get weekRestDay => 'रेस्ट डे';

  @override
  String get weekToday => 'आज';

  @override
  String get weekStart => 'शुरू करें';

  @override
  String weekStartRoutine(String routine) {
    return '$routine शुरू करें';
  }

  @override
  String get weekDone => 'हो गया';

  @override
  String get weekDoneToday => 'आज हो गया';

  @override
  String weekMovedFrom(String day) {
    return '$day से लाया गया';
  }

  @override
  String weekMovedTo(String day) {
    return '$day पर ले जाया गया';
  }

  @override
  String get weekMove => 'दूसरे दिन पर ले जाएँ';

  @override
  String weekMoveTitle(String routine) {
    return '$routine को यहाँ ले जाएँ';
  }

  @override
  String get weekMoveHere => 'कोई वर्कआउट यहाँ लाएँ';

  @override
  String get weekMoveHereTitle => 'कौन सा वर्कआउट?';

  @override
  String get weekMoveHint => 'सिर्फ़ यह हफ़्ता बदलेगा';

  @override
  String get weekUndoMoves => 'इस हफ़्ते के बदलाव वापस लें';

  @override
  String get weekPlanYourWeek => 'अपना हफ़्ता प्लान करें';

  @override
  String get weekPlanYourWeekHint =>
      'ट्रेनिंग के हर दिन को एक रूटीन दें, फिर “आज” बताएगा कि क्या करना है।';

  @override
  String get weekEditorHint =>
      'ट्रेनिंग के हर दिन के लिए रूटीन चुनें; बाकी दिन रेस्ट डे हैं। “आज” में वर्कआउट दूसरे दिन ले जाने से सिर्फ़ वही हफ़्ता बदलता है।';

  @override
  String get weekProgramNote =>
      'अभी आपका प्रोग्राम चल रहा है, इसलिए “आज” में उसके दिन दिखते हैं। कोई प्रोग्राम न चल रहा हो या वह रुका हो, तो हफ़्ते का प्लान दिखता है।';

  @override
  String weekTrainingDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'हफ़्ते में ट्रेनिंग के $count दिन',
      one: 'हफ़्ते में ट्रेनिंग के $count दिन',
      zero: 'अभी ट्रेनिंग का कोई दिन नहीं',
    );
    return '$_temp0';
  }

  @override
  String get weekRoutines => 'आपके रूटीन';

  @override
  String get weekNoRoutines =>
      'पहले एक रूटीन बनाएँ; हफ़्ते का प्लान आपके रूटीन से बनता है।';

  @override
  String get bodyTitle => 'शरीर का वज़न';

  @override
  String get bodyLatest => 'नया';

  @override
  String get bodyLog => 'वज़न लॉग करें';

  @override
  String get bodyLogFirst => 'अपना वज़न लॉग करें';

  @override
  String get bodyLogFirstHint => 'समय के साथ बदलाव और लक्ष्य की दूरी देखें';

  @override
  String get bodyNewTitle => 'वज़न की नई एंट्री';

  @override
  String get bodyEditTitle => 'वज़न की एंट्री बदलें';

  @override
  String bodyWeightField(String unit) {
    return 'वज़न ($unit)';
  }

  @override
  String get bodyDate => 'तारीख';

  @override
  String get bodyInvalid => 'वज़न डालें';

  @override
  String get bodyReplaces => 'यह उस दिन की एंट्री की जगह लेगा।';

  @override
  String get bodySave => 'सेव करें';

  @override
  String get bodyDelete => 'वज़न की एंट्री हटाएँ';

  @override
  String get bodyDeleted => 'वज़न की एंट्री हटा दी गई';

  @override
  String get bodyHistory => 'वज़न की एंट्रियाँ';

  @override
  String get bodyEmpty => 'अभी वज़न की कोई एंट्री नहीं।';

  @override
  String get bodyChartNeedsTwo => 'चार्ट दूसरी एंट्री के बाद दिखेगा।';

  @override
  String get bodyToday => 'आज';

  @override
  String get bodyYesterday => 'बीता कल';

  @override
  String get bodyGoalTitle => 'लक्ष्य वज़न';

  @override
  String get bodyGoalHint =>
      'लक्ष्य की ओर के बदलाव हरे और उससे दूर के नारंगी दिखते हैं।';

  @override
  String get bodyGoalNone => 'कोई लक्ष्य नहीं';

  @override
  String bodyGoalIs(String weight) {
    return 'लक्ष्य $weight';
  }

  @override
  String bodyGoalLeft(String amount) {
    return '$amount बाकी';
  }

  @override
  String get bodyGoalReached => 'पूरा हुआ';

  @override
  String get bodyGoalClear => 'लक्ष्य हटाएँ';

  @override
  String get bodyAreaTitle => 'शरीर';

  @override
  String get bodyTabWeight => 'वज़न';

  @override
  String get bodyTabMeasurements => 'माप';

  @override
  String get bodyTabPhotos => 'फ़ोटो';

  @override
  String get measureBodyFat => 'बॉडी फ़ैट';

  @override
  String get measureNeck => 'गर्दन';

  @override
  String get measureShoulders => 'कंधे';

  @override
  String get measureChest => 'छाती';

  @override
  String get measureWaist => 'कमर';

  @override
  String get measureHips => 'कूल्हे';

  @override
  String get measureBicepsLeft => 'बायाँ बाइसेप्स';

  @override
  String get measureBicepsRight => 'दायाँ बाइसेप्स';

  @override
  String get measureForearmLeft => 'बायाँ फ़ोरआर्म';

  @override
  String get measureForearmRight => 'दायाँ फ़ोरआर्म';

  @override
  String get measureThighLeft => 'बाईं जाँघ';

  @override
  String get measureThighRight => 'दाईं जाँघ';

  @override
  String get measureCalfLeft => 'बाईं पिंडली';

  @override
  String get measureCalfRight => 'दाईं पिंडली';

  @override
  String get measureLog => 'माप लॉग करें';

  @override
  String get measureNewTitle => 'नई माप';

  @override
  String get measureNewHint => 'जो मापा वह भरें; बाकी खाली छोड़ दें।';

  @override
  String get measureEditTitle => 'माप बदलें';

  @override
  String get measureEmpty =>
      'अभी कोई माप नहीं। शरीर का बदलाव देखने के लिए बीच-बीच में मापें।';

  @override
  String get measureNever => 'मापा नहीं गया';

  @override
  String get measureInvalid => 'सही मान डालें';

  @override
  String get measureReplaces => 'उस दिन लॉग किए मान की जगह लेगा।';

  @override
  String get measureDelete => 'माप हटाएँ';

  @override
  String get measureDeleted => 'माप हटा दी गई';

  @override
  String get measureHistory => 'हिस्ट्री';

  @override
  String get measureChartNeedsTwo => 'चार्ट दूसरी माप के बाद दिखेगा।';

  @override
  String get photoAdd => 'फ़ोटो जोड़ें';

  @override
  String get photoTake => 'फ़ोटो लें';

  @override
  String get photoPick => 'लाइब्रेरी से चुनें';

  @override
  String get photoPrivacy =>
      'प्रोग्रेस फ़ोटो इसी फ़ोन में रहती हैं। वे कभी अपलोड या सिंक नहीं होतीं, और इस ऐप के बैकअप और एक्सपोर्ट में भी नहीं जातीं।';

  @override
  String get photoEmpty =>
      'अभी कोई प्रोग्रेस फ़ोटो नहीं। हर कुछ हफ़्तों में एक जैसी रोशनी और पोज़ में फ़ोटो लें।';

  @override
  String get photoPoseFront => 'सामने';

  @override
  String get photoPoseSide => 'साइड';

  @override
  String get photoPoseBack => 'पीछे';

  @override
  String get photoPoseNone => 'कोई पोज़ नहीं';

  @override
  String get photoPose => 'पोज़';

  @override
  String get photoNewTitle => 'नई प्रोग्रेस फ़ोटो';

  @override
  String get photoEditTitle => 'फ़ोटो';

  @override
  String get photoCompare => 'तुलना करें';

  @override
  String get photoCompareNeedsTwo =>
      'तुलना के लिए दो अलग दिनों की फ़ोटो जोड़ें।';

  @override
  String get photoDelete => 'फ़ोटो हटाएँ';

  @override
  String get photoDeleteConfirm =>
      'यह फ़ोटो अपने फ़ोन से हटाएँ? इसे वापस नहीं लाया जा सकता।';

  @override
  String get photoCancel => 'रद्द करें';

  @override
  String get photoDeleted => 'फ़ोटो हटा दी गई';

  @override
  String get photoFailed =>
      'फ़ोटो नहीं जुड़ी। फ़ोन की सेटिंग में कैमरा या फ़ोटो की अनुमति दें।';

  @override
  String get healthAppleHealth => 'Apple Health';

  @override
  String get healthConnect => 'Health Connect';

  @override
  String healthSync(String store) {
    return '$store के साथ सिंक';
  }

  @override
  String get healthUnavailable => 'इस डिवाइस पर उपलब्ध नहीं।';

  @override
  String get healthNeedsInstall =>
      'इस्तेमाल के लिए Health Connect इंस्टॉल या अपडेट करें।';

  @override
  String healthDenied(String store) {
    return 'अनुमति नहीं मिली। आप इसे $store में दे सकते हैं।';
  }

  @override
  String get wellnessAllow => 'नींद और दिल के डेटा की अनुमति दें';

  @override
  String get wellnessAllowHint =>
      'नींद, HRV, हार्ट रेट, साँस, SpO₂, तापमान। सिर्फ़ पढ़ने के लिए।';

  @override
  String get wellnessDelete => 'वेलनेस डेटा हटाएँ';

  @override
  String wellnessDeleteHint(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count दिन का डेटा सेव है',
      one: '$count दिन का डेटा सेव है',
      zero: 'कुछ सेव नहीं',
    );
    return '$_temp0';
  }

  @override
  String get wellnessDeleteTitle => 'वेलनेस डेटा हटाएँ?';

  @override
  String wellnessDeleteBody(String store) {
    return 'इससे सेव की गई हर रात और चेक-इन इस फ़ोन से हट जाएगा, और सिंक चालू हो तो आपके अकाउंट से भी। आपके वर्कआउट और वज़न बने रहेंगे। $store का अपना डेटा वैसा ही रहेगा।';
  }

  @override
  String hbUse(String store) {
    return '$store इस्तेमाल करें';
  }

  @override
  String hbUseSub(String store) {
    return 'अपना वज़न $store से लें या यहाँ लॉग करें';
  }

  @override
  String hbOffer(String store) {
    return 'क्या आपकी वज़न मशीन या कोई और ऐप $store में डेटा सेव करता है? वज़न, बॉडी फ़ैट और लीन मास वहीं से पढ़ें। यह डेटा इसी फ़ोन में रहता है।';
  }

  @override
  String hbOn(String store) {
    return 'वज़न, बॉडी फ़ैट और लीन मास $store से आते हैं और इसी फ़ोन में रहते हैं। यहाँ लॉग किया वज़न उस दिन के लिए माना जाता है।';
  }

  @override
  String hbNothing(String store) {
    return '$store से कुछ नहीं आया। अगर वहाँ आपका वज़न है, तो देखें कि Sore Today को उसे पढ़ने की अनुमति है: Health ऐप में अपनी प्रोफ़ाइल, फिर Apps।';
  }

  @override
  String hbNothingAndroid(String store) {
    return '$store से कुछ नहीं आया। अगर वहाँ आपका वज़न है, तो $store की ऐप अनुमतियों में देखें कि Sore Today उसे पढ़ सकता है।';
  }

  @override
  String hbNothingSub(String store) {
    return '$store में अभी कुछ नहीं। अपना वज़न यहाँ लॉग करें';
  }

  @override
  String hbFailed(String store) {
    return '$store नहीं खुला';
  }

  @override
  String hbFrom(String store) {
    return '$store';
  }

  @override
  String hbSheetFromStore(String store) {
    return 'यह वज़न $store से है; इसे वहीं बदलें या हटाएँ। यहाँ सेव किया वज़न इस दिन के लिए इसकी जगह लेगा।';
  }

  @override
  String hbStop(String store) {
    return '$store से पढ़ना बंद करें';
  }

  @override
  String get hbComposition => 'शरीर की बनावट';

  @override
  String get hbBodyFat => 'बॉडी फ़ैट';

  @override
  String get hbLeanMass => 'लीन मास';

  @override
  String get hbFatMass => 'फ़ैट मास';

  @override
  String get hbFatMassHint => 'वज़न × बॉडी फ़ैट, उन दिनों के लिए जब दोनों हों।';

  @override
  String hbChangeSince(String change, String day) {
    return '$day से $change';
  }

  @override
  String hbNoneRecent(String day) {
    return '$day · पिछले 3 महीनों में कुछ नहीं';
  }

  @override
  String get hbReadAll => 'सब कुछ फिर से पढ़ें';

  @override
  String hbReadingNow(String store) {
    return '$store पढ़ा जा रहा है…';
  }

  @override
  String get hbReadJustNow => 'अभी अपडेट हुआ';

  @override
  String get hbReadUnderMinute => 'एक मिनट से कम पहले पढ़ा गया';

  @override
  String hbReadMinutesAgo(int minutes) {
    return '$minutes मिनट पहले पढ़ा गया';
  }

  @override
  String hbReadHoursAgo(int hours) {
    return '$hours घंटे पहले पढ़ा गया';
  }

  @override
  String hbReadOn(String day) {
    return 'आखिरी बार $day को पढ़ा गया';
  }

  @override
  String hbReadNothingNew(String store) {
    return '$store में कुछ नया नहीं';
  }

  @override
  String hbReadNew(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count नई रीडिंग',
      one: '$count नई रीडिंग',
    );
    return '$_temp0';
  }

  @override
  String hbReadFailed(String store) {
    return '$store अभी पढ़ा नहीं जा सका। फिर कोशिश के लिए नीचे खींचें।';
  }

  @override
  String get hbSumWeight => 'वज़न';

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
    return '$count असंभव लगने वाले मान छोड़े गए';
  }

  @override
  String hbSumTitle(String store, String parts) {
    return '$store से पढ़ा गया: $parts';
  }

  @override
  String get remindGroup => 'प्लान और रिमाइंडर';

  @override
  String get remindWeekPlanHint => 'ट्रेनिंग के हर दिन के लिए एक रूटीन';

  @override
  String get remindWorkout => 'वर्कआउट रिमाइंडर';

  @override
  String get remindWorkoutHint => 'जिन दिनों वर्कआउट प्लान है और शुरू नहीं हुआ';

  @override
  String get remindTime => 'याद दिलाने का समय';

  @override
  String get remindDenied =>
      'Sore Today की सूचनाएँ बंद हैं। सिस्टम सेटिंग में अनुमति दें।';

  @override
  String get remindTitle => 'ट्रेनिंग का समय';

  @override
  String get remindBody => 'आज के लिए एक वर्कआउट प्लान है।';

  @override
  String get remindKeepAwake => 'स्क्रीन चालू रखें';

  @override
  String get ciRemindTitle => 'सुबह का चेक-इन';

  @override
  String get ciRemindBody => 'आज कैसा लग रहा है? तीन छोटे सवाल।';

  @override
  String get ciRemindRow => 'चेक-इन रिमाइंडर';

  @override
  String ciRemindAt(String time) {
    return '$time पर याद दिलाएँ';
  }

  @override
  String get ciRemindHint => 'आज का चेक-इन बाकी हो तो एक सूचना।';

  @override
  String get ciRemindNeedsCheckIn => 'रोज़ का चेक-इन चालू होने पर ही आता है।';

  @override
  String get remindKeepAwakeHint => 'जब वर्कआउट खुला हो';

  @override
  String get rtFreeWorkout => 'फ़्री वर्कआउट';

  @override
  String get rtEmptyWorkoutTitle => 'पहली एक्सरसाइज़ जोड़ें';

  @override
  String get rtEmptyWorkoutBody =>
      'आज जो मन हो वह ट्रेन करें। खत्म होने पर इसे रूटीन के रूप में रख सकते हैं।';

  @override
  String get rtReorderExercises => 'एक्सरसाइज़ का क्रम बदलें';

  @override
  String get rtReorder => 'क्रम बदलें';

  @override
  String get rtReorderHint => 'एक्सरसाइज़ को खींचकर सही जगह रखें।';

  @override
  String get rtDiscardWorkout => 'वर्कआउट हटाएँ';

  @override
  String get workoutPause => 'वर्कआउट रोकें';

  @override
  String get workoutResumeAction => 'वर्कआउट फिर शुरू करें';

  @override
  String get workoutPaused => 'रुका हुआ';

  @override
  String get workoutPausedBody =>
      'वर्कआउट की घड़ी और रेस्ट टाइमर रुके हुए हैं।';

  @override
  String get workoutResume => 'फिर शुरू करें';

  @override
  String get rtDiscardWorkoutTitle => 'यह वर्कआउट हटाएँ?';

  @override
  String get rtDiscardWorkoutBody => 'इसमें लॉग किया सब कुछ हट जाएगा।';

  @override
  String get rtSaveAsRoutine => 'रूटीन के रूप में सेव करें';

  @override
  String get rtRoutineSaved => 'आपके रूटीन में सेव हुआ';

  @override
  String get rtUpdateRoutine => 'रूटीन अपडेट करें';

  @override
  String get rtUpdateRoutineBody => 'आपकी ट्रेनिंग रूटीन से अलग थी।';

  @override
  String get rtRoutineUpdated => 'रूटीन अपडेट हुआ';

  @override
  String get rtRoutineName => 'रूटीन का नाम';

  @override
  String get rtRoutineNameHint => 'जैसे: अपर बॉडी';

  @override
  String get rtSegmentProgram => 'प्रोग्राम';

  @override
  String get rtSegmentRoutines => 'रूटीन';

  @override
  String get rtNoRoutinesTitle => 'अभी कोई रूटीन नहीं';

  @override
  String get rtNoRoutinesBody =>
      'रूटीन वह वर्कआउट है जिसे आप दोहराते हैं: एक्सरसाइज़ और उनके सेट। अपना बनाएँ या टेम्प्लेट से शुरू करें।';

  @override
  String get rtNewRoutine => 'नया रूटीन';

  @override
  String get rtEditRoutine => 'रूटीन बदलें';

  @override
  String get rtRoutineEmptyBody => 'इस रूटीन की एक्सरसाइज़ जोड़ें।';

  @override
  String get rtRoutinesHint =>
      'देखने के लिए रूटीन पर टैप करें · क्रम बदलने के लिए खींचें';

  @override
  String get rtBrowseTemplates => 'तैयार रूटीन';

  @override
  String get rtStart => 'शुरू करें';

  @override
  String get rtStartWorkout => 'वर्कआउट शुरू करें';

  @override
  String get rtRoutineOptions => 'रूटीन के विकल्प';

  @override
  String get rtNewFolder => 'नया फ़ोल्डर';

  @override
  String get rtFolderName => 'फ़ोल्डर का नाम';

  @override
  String get rtRenameFolder => 'फ़ोल्डर का नाम बदलें';

  @override
  String get rtRenameFolderAction => 'नाम बदलें';

  @override
  String get rtDeleteFolder => 'फ़ोल्डर हटाएँ';

  @override
  String rtDeleteFolderTitle(String name) {
    return '$name हटाएँ?';
  }

  @override
  String get rtDeleteFolderBody =>
      'फ़ोल्डर हट जाएगा; उसके रूटीन बिना फ़ोल्डर के बने रहेंगे।';

  @override
  String get rtFolderOptions => 'फ़ोल्डर के विकल्प';

  @override
  String get rtNotInFolder => 'किसी फ़ोल्डर में नहीं';

  @override
  String get rtMoveToFolder => 'फ़ोल्डर में ले जाएँ';

  @override
  String get rtNoFolder => 'कोई फ़ोल्डर नहीं';

  @override
  String rtFolderCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count रूटीन',
      one: '$count रूटीन',
      zero: 'खाली',
    );
    return '$_temp0';
  }

  @override
  String rtCollapseFolder(String name) {
    return '$name समेटें';
  }

  @override
  String rtExpandFolder(String name) {
    return '$name खोलें';
  }

  @override
  String get rtFoldersHint =>
      'देखने के लिए रूटीन पर टैप करें · क्रम बदलने या ले जाने के लिए रूटीन और फ़ोल्डर खींचें';

  @override
  String get rtDeleteRoutine => 'हटाएँ';

  @override
  String rtDeleteRoutineTitle(String name) {
    return '$name हटाएँ?';
  }

  @override
  String get rtDeleteRoutineBody =>
      'इससे किए वर्कआउट आपकी हिस्ट्री में बने रहेंगे।';

  @override
  String get rtRoutineNotFound => 'यह रूटीन अब यहाँ नहीं है।';

  @override
  String rtLastTrained(String date) {
    return 'पिछली बार $date';
  }

  @override
  String get rtAddToRoutines => 'मेरे रूटीन में जोड़ें';

  @override
  String get rtAddToPrograms => 'मेरे प्रोग्राम में जोड़ें';

  @override
  String rtRoutineAdded(String name) {
    return '$name आपके रूटीन में जुड़ गया';
  }

  @override
  String rtProgramStarted(String name) {
    return '$name अब आपका प्रोग्राम है';
  }

  @override
  String rtDayCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count दिन',
      one: '$count दिन',
    );
    return '$_temp0';
  }

  @override
  String get rtStartEmptyWorkout => 'खाली वर्कआउट शुरू करें';

  @override
  String get rtTodayTitle => 'ट्रेनिंग के लिए तैयार?';

  @override
  String get rtMyRoutines => 'मेरे रूटीन';

  @override
  String get rtAllRoutines => 'सभी रूटीन';

  @override
  String get rtWorkoutInProgress => 'वर्कआउट चल रहा है';

  @override
  String get rtOtherWorkout => 'दूसरा वर्कआउट';

  @override
  String get rtOtherWorkoutBody =>
      'आज कुछ और ट्रेन करें। आपका प्रोग्राम जहाँ है वहीं रहेगा।';

  @override
  String get rtOpenWorkoutTitle => 'एक वर्कआउट चल रहा है';

  @override
  String rtOpenWorkoutBody(String name) {
    return '$name अभी पूरा नहीं हुआ।';
  }

  @override
  String get rtFinishAndStartNew => 'इसे खत्म करके नया शुरू करें';

  @override
  String get rtContinueWorkout => 'वर्कआउट जारी रखें';

  @override
  String get leaveWorkoutTitle => 'इस वर्कआउट से बाहर जाएँ?';

  @override
  String get leaveWorkoutBody =>
      'जब तक आप इसे खत्म नहीं करते या हटाते नहीं, यह चलता रहेगा।';

  @override
  String get keepWorkoutRunning => 'वर्कआउट चलने दें';

  @override
  String get workoutInProgressResume => 'फिर शुरू करें';

  @override
  String get workoutPausedBarTitle => 'वर्कआउट रुका हुआ है';

  @override
  String get workoutPausedBarOpen => 'खोलें';

  @override
  String get workoutInProgressBarHint => 'चल रहा वर्कआउट खोलें';

  @override
  String rtPausedBodyPlain(String day) {
    return 'आपकी जगह सुरक्षित है: वापसी पर अगला दिन $day है।';
  }

  @override
  String get editProgramTitle => 'प्रोग्राम बदलें';

  @override
  String get editDayTitle => 'दिन बदलें';

  @override
  String get editEdit => 'बदलें';

  @override
  String get editClose => 'बंद करें';

  @override
  String get editDone => 'हो गया';

  @override
  String get editAdd => 'जोड़ें';

  @override
  String get editCreate => 'बनाएँ';

  @override
  String get editSaved => 'प्रोग्राम सेव हुआ';

  @override
  String get editFewer => 'घटाएँ';

  @override
  String get editMore => 'बढ़ाएँ';

  @override
  String get editDragHandle => 'क्रम बदलने के लिए खींचें';

  @override
  String get editDuplicate => 'कॉपी बनाएँ';

  @override
  String editCopyName(String name) {
    return '$name (कॉपी)';
  }

  @override
  String get editDiscard => 'छोड़ें';

  @override
  String get editDiscardTitle => 'अपने बदलाव छोड़ दें?';

  @override
  String get editDiscardBody => 'यहाँ किए बदलाव सेव नहीं हुए हैं।';

  @override
  String get unsavedTitle => 'अपने बदलाव सेव करें?';

  @override
  String get unsavedKeepEditing => 'बदलाव जारी रखें';

  @override
  String get editCannotSave =>
      'यह अभी सेव नहीं हो सकता। प्रोग्राम और उसके दिनों के नाम देखें।';

  @override
  String get editNameRequired => 'इसे एक नाम दें।';

  @override
  String get editProblemProgramName => 'प्रोग्राम का नाम ज़रूरी है';

  @override
  String get editProblemDayName => 'हर दिन का नाम ज़रूरी है';

  @override
  String get editProblemNoDays => 'कम से कम एक दिन जोड़ें';

  @override
  String get editDayName => 'दिन का नाम';

  @override
  String get editExtraSets => 'एक्स्ट्रा सेट की अनुमति';

  @override
  String get editDayHint =>
      'सेट के लिए टैप करें · क्रम बदलने के लिए दबाए रखें या खींचें · हटाने के लिए स्वाइप करें';

  @override
  String get editDayEmptyTitle => 'अभी कोई एक्सरसाइज़ नहीं';

  @override
  String get editDayEmptyBody =>
      'जब तक आप एक्सरसाइज़ नहीं जोड़ते, यह रेस्ट डे है।';

  @override
  String get editAddExercise => 'एक्सरसाइज़ जोड़ें';

  @override
  String get editExerciseOptions => 'एक्सरसाइज़ के विकल्प';

  @override
  String get editSets => 'सेट बदलें';

  @override
  String get editReplaceExercise => 'दूसरी एक्सरसाइज़ रखें';

  @override
  String get editSupersetWithNext => 'अगली के साथ सुपरसेट करें';

  @override
  String get editLeaveSuperset => 'सुपरसेट से निकालें';

  @override
  String get editSupersetOptions => 'सुपरसेट के विकल्प';

  @override
  String get editSupersetAdd => 'सुपरसेट में एक्सरसाइज़ जोड़ें';

  @override
  String get editSupersetUnlink => 'लिंक हटाएँ';

  @override
  String get editSupersetRemove => 'सुपरसेट हटाएँ';

  @override
  String get editSupersetRemoved => 'सुपरसेट हटा दिया गया।';

  @override
  String get editSupersetHelp =>
      'बारी-बारी हर एक्सरसाइज़ का एक सेट मिलकर एक राउंड है, फिर रेस्ट।';

  @override
  String get editRounds => 'राउंड';

  @override
  String get editRoundRest => 'हर राउंड के बाद रेस्ट';

  @override
  String editRoundNumber(int number) {
    return 'राउंड $number';
  }

  @override
  String get editAddRound => 'राउंड जोड़ें';

  @override
  String get editRemoveRound => 'राउंड हटाएँ';

  @override
  String editSupersetRounds(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count राउंड',
      one: '$count राउंड',
    );
    return '$_temp0';
  }

  @override
  String editSupersetRest(String rest) {
    return 'हर राउंड के बाद $rest रेस्ट';
  }

  @override
  String get editRemoveExercise => 'हटाएँ';

  @override
  String editExerciseRemoved(String name) {
    return '$name हटाया गया';
  }

  @override
  String get editWarmups => 'वॉर्म-अप सेट';

  @override
  String get editAllSets => 'सभी सेट';

  @override
  String get editAddSet => 'सेट जोड़ें';

  @override
  String get editRemoveSet => 'सेट हटाएँ';

  @override
  String get editRepsHint => 'रेप, जैसे 8-12';

  @override
  String get editTimeHint => 'समय, जैसे 30 से॰';

  @override
  String get editTextHint => 'टारगेट';

  @override
  String get editRirTooltip => 'मेहनत का टारगेट (RIR)';

  @override
  String get editRirNone => 'कोई RIR नहीं';

  @override
  String get editRirNoneLong => 'RIR का कोई टारगेट नहीं';

  @override
  String get editRirFailure => 'RIR 0 · फ़ेलियर तक';

  @override
  String get editRestTooltip => 'सेट के बाद रेस्ट';

  @override
  String get editRestNone => 'रेस्ट तय नहीं';

  @override
  String get editIntensityHint =>
      'आखिरी वर्किंग सेट के बाद जुड़ता है: ड्रॉप सेट, पार्शियल, मायो-रेप, होल्ड।';

  @override
  String get editFieldTarget => 'टारगेट';

  @override
  String get editPercentAdd => '1RM के % में लोड';

  @override
  String get editPercentField => '1RM का %';

  @override
  String get editPercentHint => '75-80';

  @override
  String get editPercentMaxOf => 'किसका 1RM';

  @override
  String get editPercentMaxAnother => 'दूसरी एक्सरसाइज़';

  @override
  String editPercentMaxKnown(String weight) {
    return 'आपके पिछले 4 महीनों से ≈ $weight';
  }

  @override
  String get editPercentMaxUnknown =>
      'अभी पता नहीं: हाल में 12 या कम रेप का कोई सेट नहीं';

  @override
  String get editPercentMaxBodyweight =>
      'बॉडीवेट एक्सरसाइज़: वज़न नहीं निकाला जाता';

  @override
  String get editFieldLoad => 'लोड';

  @override
  String get editFieldLoadHint => '-25%';

  @override
  String get editFieldRange => 'मूवमेंट की रेंज';

  @override
  String get editFieldRangeHint => 'जैसे: स्ट्रेच वाला आधा हिस्सा';

  @override
  String get editFieldSeconds => 'सेकंड';

  @override
  String get editFieldPosition => 'पोज़िशन';

  @override
  String get editFieldPositionHint => 'जैसे: स्ट्रेच में';

  @override
  String get editFieldTechnique => 'तकनीक';

  @override
  String get editFieldTechniqueHint => 'जैसे: रेस्ट-पॉज़';

  @override
  String get editNotes => 'नोट';

  @override
  String get editRestNote => 'रेस्ट, शब्दों में';

  @override
  String get editRestNoteHint => 'जैसे: 2–3 मिनट';

  @override
  String get editSlotNote => 'इस एक्सरसाइज़ का नोट';

  @override
  String get editSlotNoteHint =>
      'इस दिन इस एक्सरसाइज़ में किस बात का ध्यान रखें';

  @override
  String get editReachTitle => 'यह बदलाव किन हफ़्तों के लिए है?';

  @override
  String editReachThisWeek(int week) {
    return 'सिर्फ़ हफ़्ता $week';
  }

  @override
  String get editReachThisWeekHint => 'बाकी सभी हफ़्ते वैसे ही रहेंगे।';

  @override
  String editReachFromThisWeek(int week) {
    return 'हफ़्ते $week से आगे';
  }

  @override
  String editReachFromThisWeekHint(int week, int last) {
    return 'हफ़्ते $week–$last। पहले के हफ़्ते वैसे ही रहेंगे।';
  }

  @override
  String get editReachEveryWeek => 'हर हफ़्ते';

  @override
  String editReachEveryWeekHint(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'सभी $count हफ़्ते, जो पूरे हो चुके वे भी।',
      one: 'पूरा प्रोग्राम।',
    );
    return '$_temp0';
  }

  @override
  String get editReachCycleNote =>
      'नई साइकल प्रोग्राम को हफ़्ते-दर-हफ़्ते वैसे ही दोहराती है जैसा आप यहाँ छोड़ते हैं।';

  @override
  String get editProgramName => 'प्रोग्राम का नाम';

  @override
  String get editProgramNameHint => 'जैसे: अपर / लोअर';

  @override
  String get editProgramSummary => 'सारांश';

  @override
  String get editProgramSummaryHint => 'प्रोग्राम के बारे में एक-दो लाइनें';

  @override
  String get editProgramDescription => 'विवरण';

  @override
  String get editProgramDescriptionHint => 'इसे कैसे करें, वज़न कैसे बढ़ाएँ';

  @override
  String get editDays => 'दिन';

  @override
  String editDaysOfWeek(int week) {
    return 'हफ़्ते $week के दिन। एक्सरसाइज़ खोलने के लिए टैप करें।';
  }

  @override
  String get editNoDays => 'अभी कोई दिन नहीं। पहला जोड़ें।';

  @override
  String get editAddDay => 'दिन जोड़ें';

  @override
  String get editDayOptions => 'दिन के विकल्प';

  @override
  String get editDayExercises => 'एक्सरसाइज़ बदलें';

  @override
  String get editDayKept =>
      'इस दिन के वर्कआउट लॉग हैं, इसलिए यह रहेगा। रेस्ट डे बनाने के लिए इसकी एक्सरसाइज़ हटाएँ।';

  @override
  String get editRemoveDay => 'दिन हटाएँ';

  @override
  String editDayRemoved(String name) {
    return '$name हटाया गया';
  }

  @override
  String get editPickWeek => 'दूसरा हफ़्ता दिखाएँ';

  @override
  String get editPlanByWeeks => 'हफ़्तों से प्लान करें';

  @override
  String get editPlanByWeeksBody =>
      'ऐसे प्लान के लिए जो हर हफ़्ते बदलता है: ब्लॉक, डीलोड, प्रोग्रेशन। हफ़्तों के बिना यह रूटीन का सादा सेट है।';

  @override
  String get editAddWeeks => 'हफ़्ते जोड़ें';

  @override
  String get editAddWeek => 'हफ़्ता जोड़ें';

  @override
  String get editWeeksCount => 'हफ़्ते';

  @override
  String get editDaysCount => 'दिन';

  @override
  String get editBlockName => 'ब्लॉक का नाम';

  @override
  String get editBlockNameHint => 'जैसे: बेस, डीलोड';

  @override
  String editWholeBlock(int first, int last) {
    return 'पूरे ब्लॉक का नाम बदलें (हफ़्ते $first–$last)';
  }

  @override
  String get editWeekNote => 'हफ़्ते का नोट';

  @override
  String get editWeekNoteHint => 'इस हफ़्ते का फ़ोकस';

  @override
  String get editRemoveWeek => 'हफ़्ता हटाएँ';

  @override
  String get editWeekLocked =>
      'इस साइकल में जो हफ़्ते आप कर चुके हैं वे अपनी जगह रहते हैं, ताकि लॉग अपने हफ़्ते के साथ रहे।';

  @override
  String editWeekDuplicated(int week, int copy) {
    return 'हफ़्ता $week की कॉपी हफ़्ता $copy बनी';
  }

  @override
  String editWeekRemoved(int week) {
    return 'हफ़्ता $week हटाया गया';
  }

  @override
  String get editNoSchedule =>
      'कोई तय दिन नहीं: जब भी ट्रेनिंग हो, दिन अपने क्रम से चलते हैं।';

  @override
  String get editSetSchedule => 'हफ़्ते के दिन तय करें';

  @override
  String get editRemoveSchedule => 'शेड्यूल हटाएँ';

  @override
  String editScheduleDay(String weekday) {
    return '$weekday को क्या ट्रेन करें';
  }

  @override
  String get editReset => 'इम्पोर्ट वाले वर्ज़न पर लौटें';

  @override
  String get editResetTitle => 'प्रोग्राम रीसेट करें?';

  @override
  String get editResetBody =>
      'प्लान वैसा हो जाएगा जैसा इम्पोर्ट हुआ था। आपका लॉग बना रहेगा। सेव करने तक कुछ नहीं बदलता।';

  @override
  String get editResetConfirm => 'रीसेट करें';

  @override
  String get editNewProgram => 'नया प्रोग्राम';

  @override
  String get dayPlanned => 'प्लान किया हुआ';

  @override
  String exerciseCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count एक्सरसाइज़',
      one: '$count एक्सरसाइज़',
    );
    return '$_temp0';
  }

  @override
  String aboutMinutes(int minutes) {
    return '≈ $minutes मिनट';
  }

  @override
  String restSeconds(int seconds) {
    return '$seconds से॰';
  }

  @override
  String restMinutes(String minutes) {
    return '$minutes मिनट';
  }

  @override
  String durationMinutes(int minutes) {
    return '$minutes मिनट';
  }

  @override
  String durationHours(int hours, String minutes) {
    return '$hours घं॰ $minutes मि॰';
  }

  @override
  String get warmupEmptyBar => 'खाली बार';

  @override
  String get intensityLight => 'हल्का';

  @override
  String get intensityModerate => 'मध्यम';

  @override
  String get intensityHeavy => 'भारी';

  @override
  String tempoLabel(String tempo) {
    return 'टेम्पो $tempo';
  }

  @override
  String get extraSetsAllowed => 'एक्स्ट्रा सेट की अनुमति';

  @override
  String planRest(String rest) {
    return 'रेस्ट $rest';
  }

  @override
  String get viewPlan => 'प्लान देखें';

  @override
  String pausedSince(String date) {
    return '$date से';
  }

  @override
  String pausedBody(String unit, String day, int week) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'साइकल',
      'other': 'हफ़्ता',
    });
    return 'आपकी जगह सुरक्षित है: वापसी पर $_temp0 $week का $day अगला है।';
  }

  @override
  String pausedBodyDone(String unit) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'यह दौर पूरा हुआ',
      'other': 'यह साइकल पूरी हुई',
    });
    String _temp1 = intl.Intl.selectLogic(unit, {
      'cycle': 'अगला दौर',
      'other': 'अगली साइकल',
    });
    return '$_temp0। $_temp1 शुरू करने के लिए प्रोग्राम फिर शुरू करें।';
  }

  @override
  String get resumeProgram => 'प्रोग्राम फिर शुरू करें';

  @override
  String cycleLabel(String unit, int cycle) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'दौर',
      'other': 'साइकल',
    });
    return '$_temp0 $cycle';
  }

  @override
  String cycleDoneSummary(String unit, int done, int total) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'अगला दौर',
      'other': 'अगली साइकल',
    });
    return '$total में से $done वर्कआउट पूरे। प्रोग्राम फिर से करने के लिए $_temp0 शुरू करें; यह आपकी हिस्ट्री में रहेगा।';
  }

  @override
  String startCycle(String unit, int cycle) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'दौर',
      'other': 'साइकल',
    });
    return '$_temp0 $cycle शुरू करें';
  }

  @override
  String lookBack(String unit) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'इस दौर',
      'other': 'इस साइकल',
    });
    return '$_temp0 पर नज़र डालें';
  }

  @override
  String get planOfTheDay => 'दिन का प्लान';

  @override
  String moreExercises(int count) {
    return '+ $count और';
  }

  @override
  String get thisWeek => 'इस हफ़्ते';

  @override
  String workoutsOf(int done, int total) {
    return '$done/$total';
  }

  @override
  String dayNumber(int number) {
    return 'दिन $number';
  }

  @override
  String weekNote(String unit, int week) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'साइकल',
      'other': 'हफ़्ता',
    });
    return '$_temp0 $week का नोट';
  }

  @override
  String get lastWorkout => 'पिछला वर्कआउट';

  @override
  String get dayToday => 'आज';

  @override
  String get dayYesterday => 'बीता कल';

  @override
  String daysAgo(int days) {
    return '$days दिन पहले';
  }

  @override
  String programAdded(String program) {
    return '$program आपके प्रोग्राम में जुड़ गया';
  }

  @override
  String get obSkipSetup => 'सेटअप छोड़ें';

  @override
  String get obSkip => 'छोड़ें';

  @override
  String get obBack => 'वापस';

  @override
  String get obContinue => 'जारी रखें';

  @override
  String obProgress(int step, int total) {
    return '$total में से चरण $step';
  }

  @override
  String get obWelcomeTitle => 'Sore Today में आपका स्वागत है';

  @override
  String get obWelcomeBody =>
      'आपकी पूरी ट्रेनिंग एक जगह। यहाँ आप ये कर सकते हैं:';

  @override
  String get obWelcomeProgram => 'प्रोग्राम फ़ॉलो करें';

  @override
  String get obWelcomeProgramHint =>
      'हफ़्ते-दर-हफ़्ते, सेट, रेप और मेहनत आपके लिए तय।';

  @override
  String get obWelcomeRoutines => 'अपने रूटीन बनाएँ';

  @override
  String get obWelcomeRoutinesHint =>
      'पसंदीदा वर्कआउट सेव करें और एक टैप में शुरू करें।';

  @override
  String get obWelcomeSmart => 'स्मार्ट वर्कआउट पाएँ';

  @override
  String get obWelcomeSmartHint =>
      'आपके जिम और रिकवर हो चुकी मसल्स के हिसाब से बना।';

  @override
  String get obWelcomeProgress => 'अपनी प्रोग्रेस देखें';

  @override
  String get obWelcomeProgressHint => 'हर सेट और रिकॉर्ड, और आपकी बढ़ती ताकत।';

  @override
  String get obWelcomeStart => 'चलिए सेटअप करें';

  @override
  String get obWelcomeTime =>
      'करीब एक मिनट लगेगा। बाद में सब कुछ बदला जा सकता है।';

  @override
  String get obGoalTitle => 'आपका मुख्य लक्ष्य क्या है?';

  @override
  String get obGoalHint => 'इससे हम सही प्रोग्राम और वर्कआउट सुझा पाते हैं।';

  @override
  String get obGoalLoseFat => 'फ़ैट घटाना';

  @override
  String get obGoalLoseFatHint =>
      'नियमित ट्रेनिंग करें और फ़ैट घटाते हुए ताकत बनाए रखें।';

  @override
  String get obGoalGeneral => 'जनरल फ़िटनेस';

  @override
  String get obGoalGeneralHint =>
      'फ़िट महसूस करें, अच्छे से मूव करें और स्वस्थ रहें।';

  @override
  String get obGoalMuscle => 'मसल बनाना';

  @override
  String get obGoalMuscleHint => 'पर्याप्त ट्रेनिंग वॉल्यूम से मसल्स बढ़ाएँ।';

  @override
  String get obGoalStrength => 'ताकत बढ़ाना';

  @override
  String get obGoalStrengthHint => 'बड़ी लिफ़्ट में ज़्यादा वज़न उठाएँ।';

  @override
  String get obExpTitle => 'वेट ट्रेनिंग कब से चल रही है?';

  @override
  String get obExpHint => 'ताकि सुझाव सही लेवल से शुरू हों।';

  @override
  String get obExpBeginner => 'नई शुरुआत';

  @override
  String get obExpBeginnerHint => 'एक साल से कम, या आज से शुरू।';

  @override
  String get obExpIntermediate => 'कुछ समय से';

  @override
  String get obExpIntermediateHint => 'एक से तीन साल की नियमित ट्रेनिंग।';

  @override
  String get obExpAdvanced => 'कई सालों से';

  @override
  String get obExpAdvancedHint => 'तीन साल से ज़्यादा, और अपने नंबर पता हैं।';

  @override
  String get obDaysTitle => 'हफ़्ते में कितने दिन ट्रेनिंग हो सकती है?';

  @override
  String get obDaysHint =>
      'असलियत में सोचें: नियमित आना परफ़ेक्ट प्लान से बेहतर है।';

  @override
  String obDaysCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'हफ़्ते में $count दिन',
      one: 'हफ़्ते में $count दिन',
    );
    return '$_temp0';
  }

  @override
  String get obDays2Hint => 'फ़ुल बॉडी, हफ़्ते में दो बार';

  @override
  String get obDays3Hint => 'शुरुआत के लिए क्लासिक विकल्प';

  @override
  String get obDays4Hint => 'अपर और लोअर बॉडी, दोनों दो-दो बार';

  @override
  String get obDays5Hint => 'हर मसल के लिए ज़्यादा समय';

  @override
  String get obDays6Hint => 'बहुत कमिटेड लोगों के लिए';

  @override
  String get obPlaceTitle => 'ट्रेनिंग कहाँ होती है?';

  @override
  String get obPlaceHint =>
      'हम आपका जिम सेट करते हैं, ताकि सिर्फ़ वही एक्सरसाइज़ दिखें जो वहाँ हो सकती हैं।';

  @override
  String get obPlaceCommercial => 'कमर्शियल जिम';

  @override
  String get obPlaceCommercialHint => 'बारबेल, मशीन, केबल और डम्बल।';

  @override
  String get obPlaceHome => 'होम जिम';

  @override
  String get obPlaceHomeHint => 'डम्बल, बेंच, बैंड और पुल-अप बार।';

  @override
  String get obPlaceHotel => 'होटल या सफ़र';

  @override
  String get obPlaceHotelHint => 'डम्बल और बेंच वाला छोटा जिम।';

  @override
  String get obPlaceBodyweight => 'सिर्फ़ बॉडीवेट';

  @override
  String get obPlaceBodyweightHint => 'कोई इक्विपमेंट नहीं।';

  @override
  String get obPlaceFooter =>
      'इक्विपमेंट कभी भी सेटिंग → जिम में बदल सकते हैं।';

  @override
  String get obGymNameCommercial => 'मेरा जिम';

  @override
  String get obGymNameHome => 'होम जिम';

  @override
  String get obGymNameHotel => 'होटल जिम';

  @override
  String get obGymNameBodyweight => 'बॉडीवेट';

  @override
  String get obHistoryTitle => 'अपनी हिस्ट्री लाएँ';

  @override
  String get obHistoryHint =>
      'किसी और ऐप से आ रहे हैं? अपने वर्कआउट साथ लाएँ, ताकि रिकॉर्ड और प्रोग्रेस जारी रहें।';

  @override
  String get srcHevyHow =>
      'Hevy में Profile → Settings → Export & Import Data → Export Workouts पर जाएँ और CSV फ़ाइल को Files में सेव करें।';

  @override
  String get srcStrongHow =>
      'Strong में Profile → Settings → Export Strong Data पर जाएँ और CSV फ़ाइल को Files में सेव करें।';

  @override
  String get srcFitNotesHow =>
      'FitNotes में Settings → Spreadsheet Export पर जाएँ, वर्कआउट CSV में एक्सपोर्ट करें, फिर फ़ाइल को Files में सेव करें।';

  @override
  String get srcFitbodHow =>
      'Fitbod में Settings → Export Workout Data पर जाएँ और CSV फ़ाइल को Files में सेव करें।';

  @override
  String get srcSoreToday => 'SoreToday (पुराना ऐप)';

  @override
  String get srcSoreTodayHow =>
      'पुराने SoreToday ऐप में Settings → Export progress पर जाएँ और फ़ाइल सेव करें। इससे आपका प्रोग्राम, लॉग और नोट आ जाते हैं।';

  @override
  String get srcSoreTodayCsvHow =>
      'Sore Today में सेटिंग → CSV एक्सपोर्ट करें पर जाएँ और फ़ाइल सेव करें। workouts.csv चुनें (अगर .zip मिली हो तो पहले उसे अनज़िप करें)।';

  @override
  String get srcChooseFile => 'एक्सपोर्ट फ़ाइल चुनें';

  @override
  String get srcFresh => 'नए सिरे से शुरुआत';

  @override
  String get srcFreshHint =>
      'लाने के लिए कुछ नहीं। आपका लॉग पहले वर्कआउट से शुरू होगा।';

  @override
  String srcImportedTitle(String app) {
    return '$app से इम्पोर्ट हुआ';
  }

  @override
  String srcImportedWorkouts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count वर्कआउट',
      one: '$count वर्कआउट',
    );
    return '$_temp0';
  }

  @override
  String srcImportedExercises(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count नई एक्सरसाइज़',
      one: '$count नई एक्सरसाइज़',
    );
    return '$_temp0';
  }

  @override
  String srcImportedSets(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count सेट',
      one: '$count सेट',
    );
    return '$_temp0';
  }

  @override
  String get srcScreenTitle => 'दूसरे ऐप से इम्पोर्ट करें';

  @override
  String get srcScreenHint =>
      'वह ऐप चुनें जिसमें आपके वर्कआउट हैं। जब तक आप देख न लें कि क्या आ रहा है, कुछ सेव नहीं होता।';

  @override
  String get obStartTitle => 'कैसे शुरू करना चाहेंगे?';

  @override
  String get obStartHint => 'एक चुनें। बाकी विकल्प “आज” में एक टैप दूर रहेंगे।';

  @override
  String get obStartProgram => 'तैयार प्रोग्राम फ़ॉलो करें';

  @override
  String get obStartProgramHint =>
      'एक आज़माया हुआ प्लान चुनें और ऐप हर दिन बताएगा कि क्या करना है।';

  @override
  String get obStartSmart => 'स्मार्ट वर्कआउट पाएँ';

  @override
  String get obStartSmartHint =>
      'हर दिन नया वर्कआउट, आपके जिम, लक्ष्य और रिकवरी के हिसाब से।';

  @override
  String get obStartRoutine => 'अपना रूटीन बनाना';

  @override
  String get obStartRoutineHint =>
      'अपनी एक्सरसाइज़ चुनें और उन्हें रूटीन के रूप में सेव करें।';

  @override
  String get obStartWorkout => 'सीधे वर्कआउट शुरू करें';

  @override
  String get obStartWorkoutHint =>
      'खाली शुरू करें और करते-करते एक्सरसाइज़ जोड़ें।';

  @override
  String get todayMorning => 'सुप्रभात';

  @override
  String get todayAfternoon => 'नमस्ते';

  @override
  String get todayEvening => 'शुभ संध्या';

  @override
  String get todayStatusNew => 'चलिए आपका पहला वर्कआउट करें।';

  @override
  String get todayStatusDone => 'आज बढ़िया काम हुआ। अच्छे से आराम करें।';

  @override
  String get todayStartTitle => 'वर्कआउट शुरू करें';

  @override
  String get todayStartBody =>
      'खाली शुरू करें और करते-करते एक्सरसाइज़ जोड़ें, या नीचे अपना कोई रूटीन शुरू करें।';

  @override
  String get gsTitle => 'शुरुआत करें';

  @override
  String gsProgress(int done, int total) {
    return '$total में से $done पूरे';
  }

  @override
  String get gsHide => 'छिपाएँ';

  @override
  String get gsGym => 'अपना जिम सेट करें';

  @override
  String get gsGymHint => 'सिर्फ़ वही एक्सरसाइज़ देखें जो वहाँ हो सकती हैं।';

  @override
  String get gsPlan => 'प्रोग्राम चुनें या रूटीन बनाएँ';

  @override
  String get gsPlanHint => 'एक टैप में शुरू होने वाला प्लान तैयार रखें।';

  @override
  String get gsImport => 'अपनी हिस्ट्री इम्पोर्ट करें';

  @override
  String get gsImportHint => 'Hevy, Strong, FitNotes, Fitbod या SoreToday से।';

  @override
  String get gsWorkout => 'अपना पहला वर्कआउट लॉग करें';

  @override
  String get gsWorkoutHint => 'अभी शुरू करें; करते-करते एक्सरसाइज़ जोड़ें।';

  @override
  String get gsDone => 'हो गया';

  @override
  String get rtEmptyTitle => 'रूटीन क्या है?';

  @override
  String get rtEmptyBody =>
      'सेव किया हुआ वर्कआउट: आपकी एक्सरसाइज़ और सेट, एक टैप में शुरू होने को तैयार।';

  @override
  String get rtCreateRoutine => 'रूटीन बनाएँ';

  @override
  String get settingsSetupAgain => 'सेटअप फिर से करें';

  @override
  String get settingsSetupAgainHint =>
      'लक्ष्य, जिम और हिस्ट्री, पहली शुरुआत की तरह।';

  @override
  String get dayNotFound => 'यह दिन प्रोग्राम का हिस्सा नहीं है।';

  @override
  String get restDayBody =>
      'रेस्ट डे। आज कुछ ट्रेन नहीं करना; रिकवरी भी प्लान का हिस्सा है।';

  @override
  String finishedOn(String date) {
    return '$date को पूरा हुआ';
  }

  @override
  String startedOn(String date) {
    return '$date को शुरू हुआ';
  }

  @override
  String setsLoggedTotal(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count सेट लॉग हुए',
      one: '$count सेट लॉग हुए',
    );
    return '$_temp0';
  }

  @override
  String get viewInHistory => 'हिस्ट्री में देखें';

  @override
  String setsLogged(int logged, int planned) {
    return '$logged/$planned सेट';
  }

  @override
  String supersetLabel(String group) {
    return 'सुपरसेट $group';
  }

  @override
  String get workingSets => 'वर्किंग सेट';

  @override
  String get intensitySets => 'इंटेंसिटी सेट';

  @override
  String get trainThisNext => 'अगली बार यह दिन करें';

  @override
  String get resumeToTrainTitle => 'प्रोग्राम रुका हुआ है';

  @override
  String get resumeToTrainBody =>
      'यह वर्कआउट शुरू करने से प्रोग्राम फिर चलने लगेगा।';

  @override
  String get resumeAndStart => 'फिर चलाएँ और शुरू करें';

  @override
  String get actionCancel => 'रद्द करें';

  @override
  String get aboutProgram => 'प्रोग्राम के बारे में';

  @override
  String get aboutRoutines => 'रूटीन के बारे में';

  @override
  String programVersion(String version) {
    return 'v$version';
  }

  @override
  String cycleProgress(String unit) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'दौर',
      'other': 'साइकल',
    });
    return '$_temp0 की प्रोग्रेस';
  }

  @override
  String get intensityTechniques => 'इंटेंसिटी तकनीकें';

  @override
  String get weeklySchedule => 'हफ़्ते का शेड्यूल';

  @override
  String weeksTitle(String unit) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'साइकल',
      'other': 'हफ़्ते',
    });
    return '$_temp0';
  }

  @override
  String get currentWeek => 'मौजूदा';

  @override
  String get manageProgram => 'प्रोग्राम मैनेज करें';

  @override
  String get pauseProgram => 'प्रोग्राम रोकें';

  @override
  String get pauseProgramHint =>
      'ब्रेक या प्रोग्राम से बाहर की ट्रेनिंग के लिए। आपकी जगह सुरक्षित रहती है।';

  @override
  String get resumeProgramHint => 'जहाँ रुके थे वहीं से आगे बढ़ें।';

  @override
  String startCycleHint(String unit) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'साइकल',
      'other': 'हफ़्ते',
    });
    String _temp1 = intl.Intl.selectLogic(unit, {
      'cycle': 'यह दौर आपकी हिस्ट्री में रहेगा',
      'other': 'यह साइकल आपकी हिस्ट्री में रहेगी',
    });
    return 'प्रोग्राम को $_temp0 1 से फिर चलाता है। $_temp1।';
  }

  @override
  String restartCycle(String unit, int cycle) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'दौर',
      'other': 'साइकल',
    });
    return '$_temp0 $cycle दोबारा शुरू करें';
  }

  @override
  String restartCycleHint(String unit, int count) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'इस दौर',
      'other': 'इस साइकल',
    });
    String _temp1 = intl.Intl.selectLogic(unit, {
      'cycle': 'इस दौर',
      'other': 'इस साइकल',
    });
    String _temp2 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$_temp0 के $count वर्कआउट हटाकर इसे नए सिरे से शुरू करता है।',
      one: '$_temp1 के $count वर्कआउट हटाकर इसे नए सिरे से शुरू करता है।',
    );
    return '$_temp2';
  }

  @override
  String restartCycleNothing(String unit) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'इस दौर',
      'other': 'इस साइकल',
    });
    return '$_temp0 में अभी कुछ लॉग नहीं है।';
  }

  @override
  String get programLibrary => 'प्रोग्राम';

  @override
  String get programLibraryHint =>
      'दूसरे प्रोग्राम पर जाएँ या कोई इम्पोर्ट करें।';

  @override
  String nextCycleTitle(String unit, int cycle) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'दौर',
      'other': 'साइकल',
    });
    return '$_temp0 $cycle शुरू करें?';
  }

  @override
  String nextCycleBody(String unit, int cycle) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'साइकल',
      'other': 'हफ़्ते',
    });
    String _temp1 = intl.Intl.selectLogic(unit, {
      'cycle': 'दौर',
      'other': 'साइकल',
    });
    return 'प्रोग्राम $_temp0 1 से फिर शुरू होगा। $_temp1 $cycle में लॉग किया सब कुछ आपकी हिस्ट्री में रहेगा।';
  }

  @override
  String get nextCycleConfirm => 'शुरू करें';

  @override
  String restartCycleTitle(String unit, int cycle) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'दौर',
      'other': 'साइकल',
    });
    return '$_temp0 $cycle दोबारा शुरू करें?';
  }

  @override
  String restartCycleBody(String unit, int count) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'इस दौर',
      'other': 'इस साइकल',
    });
    String _temp1 = intl.Intl.selectLogic(unit, {
      'cycle': 'बाकी दौर',
      'other': 'बाकी साइकल',
    });
    String _temp2 = intl.Intl.selectLogic(unit, {
      'cycle': 'इस दौर',
      'other': 'इस साइकल',
    });
    String _temp3 = intl.Intl.selectLogic(unit, {
      'cycle': 'बाकी दौर',
      'other': 'बाकी साइकल',
    });
    String _temp4 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$_temp0 के $count वर्कआउट अपने सभी लॉग किए सेट के साथ हट जाएँगे। $_temp1 और आपके नोट बने रहेंगे। इसे वापस नहीं लाया जा सकता।',
      one:
          '$_temp2 के $count वर्कआउट अपने सभी लॉग किए सेट के साथ हट जाएँगे। $_temp3 और आपके नोट बने रहेंगे। इसे वापस नहीं लाया जा सकता।',
    );
    return '$_temp4';
  }

  @override
  String get restartCycleConfirm => 'हटाएँ और दोबारा शुरू करें';

  @override
  String get noProgramTitle => 'अभी कोई प्रोग्राम नहीं';

  @override
  String get noProgramBody =>
      'प्रोग्राम आपकी ट्रेनिंग हफ़्ते-दर-हफ़्ते तय करता है: कौन से दिन, कौन सी एक्सरसाइज़, कितने सेट और कितनी मेहनत। तैयार प्रोग्राम चुनें और ऐप हर दिन बताएगा कि क्या करना है।';

  @override
  String get noProgramBrowse => 'प्रोग्राम देखें';

  @override
  String get importProgram => 'फ़ाइल से इम्पोर्ट करें';

  @override
  String get libraryEmpty =>
      'इस डिवाइस पर अभी कोई प्रोग्राम नहीं। प्रोग्राम फ़ाइल या SoreToday एक्सपोर्ट इम्पोर्ट करें।';

  @override
  String get importNotAProgram =>
      'यह फ़ाइल न तो प्रोग्राम है, न SoreToday एक्सपोर्ट।';

  @override
  String get programActive => 'चालू';

  @override
  String get programOptions => 'प्रोग्राम के विकल्प';

  @override
  String get useProgram => 'यह प्रोग्राम इस्तेमाल करें';

  @override
  String get deleteProgram => 'प्रोग्राम हटाएँ';

  @override
  String switchProgramTitle(String program) {
    return '$program पर जाएँ?';
  }

  @override
  String switchProgramBody(String current) {
    return '$current की साइकल और लॉग बने रहेंगे, इसलिए कभी भी वापस आ सकते हैं।';
  }

  @override
  String get switchProgramBodyFirst => 'अब आप यही प्रोग्राम फ़ॉलो करेंगे।';

  @override
  String get switchProgramConfirm => 'बदलें';

  @override
  String deleteProgramTitle(String program) {
    return '$program हटाएँ?';
  }

  @override
  String get deleteProgramBody => 'प्रोग्राम इस डिवाइस से हट जाएगा।';

  @override
  String deleteProgramBodyLogged(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'प्रोग्राम और उसके प्लान में किए आपके बदलाव हट जाएँगे। इसमें किए $count वर्कआउट आपकी हिस्ट्री में रहेंगे।',
      one:
          'प्रोग्राम और उसके प्लान में किए आपके बदलाव हट जाएँगे। इसमें किए $count वर्कआउट आपकी हिस्ट्री में रहेंगे।',
    );
    return '$_temp0';
  }

  @override
  String get deleteProgramConfirm => 'हटाएँ';

  @override
  String weekCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count हफ़्ते',
      one: '$count हफ़्ता',
    );
    return '$_temp0';
  }

  @override
  String cycleCount(int count, int days) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$days दिन की $count साइकल',
      one: '$days दिन की $count साइकल',
    );
    return '$_temp0';
  }

  @override
  String trainingDayCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ट्रेनिंग के $count दिन',
      one: 'ट्रेनिंग के $count दिन',
    );
    return '$_temp0';
  }

  @override
  String trainingDayRange(int fewest, int most) {
    return 'ट्रेनिंग के $fewest–$most दिन';
  }

  @override
  String workoutCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count वर्कआउट',
      one: '$count वर्कआउट',
    );
    return '$_temp0';
  }

  @override
  String runPosition(int cycle, int week, int weeks) {
    return 'साइकल $cycle · $weeks में से हफ़्ता $week';
  }

  @override
  String weekTitle(int week) {
    return 'हफ़्ता $week';
  }

  @override
  String get programPaused => 'प्रोग्राम रुका हुआ है';

  @override
  String get restDay => 'रेस्ट डे';

  @override
  String get startWorkout => 'वर्कआउट शुरू करें';

  @override
  String get continueWorkout => 'वर्कआउट जारी रखें';

  @override
  String get openWorkout => 'वर्कआउट खोलें';

  @override
  String get upNext => 'अगला';

  @override
  String get dayDone => 'हो गया';

  @override
  String get dayInProgress => 'चल रहा है';

  @override
  String cycleDoneTitle(String unit) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'दौर पूरा हुआ',
      'other': 'साइकल पूरी हुई',
    });
    return '$_temp0';
  }

  @override
  String get importing => 'इम्पोर्ट हो रहा है…';

  @override
  String get importNotAnExport => 'यह फ़ाइल SoreToday एक्सपोर्ट नहीं है।';

  @override
  String get importFailed => 'इम्पोर्ट नहीं हुआ। कुछ नहीं बदला।';

  @override
  String importDone(String program, int workouts, int sets, int notes) {
    return '$program इम्पोर्ट हुआ: $workouts वर्कआउट, $sets सेट, $notes नोट';
  }

  @override
  String get loadFailed => 'आपका डेटा लोड करते समय कुछ गड़बड़ हुई।';

  @override
  String get retry => 'फिर कोशिश करें';

  @override
  String get plateChangeSettings => 'बार और प्लेट बदलें';

  @override
  String get settingsDataResultRoutines => 'रूटीन';

  @override
  String get settingsDataResultGyms => 'जिम';

  @override
  String warmupCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count वॉर्म-अप',
      one: '$count वॉर्म-अप',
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
      other: '$count सेट',
      one: '$count सेट',
    );
    return '$_temp0';
  }

  @override
  String rirTarget(String rir) {
    return 'RIR $rir';
  }

  @override
  String get setTypeWarmup => 'वॉर्म-अप';

  @override
  String get setTypeDrop => 'ड्रॉप सेट';

  @override
  String get setTypePartial => 'पार्शियल';

  @override
  String get setTypeHold => 'होल्ड';

  @override
  String get setTypeMyoRep => 'मायो-रेप';

  @override
  String get setTypeExtension => 'एक्सटेंशन';

  @override
  String ruleTipUp(String step, int reps) {
    return '+$step: सभी सेट में $reps पूरे';
  }

  @override
  String ruleTipDoubleUp(String step, int reps) {
    return '+$step: आखिरी सेट में $reps रेप';
  }

  @override
  String get ruleTipClimb => 'वही वज़न, एक रेप और';

  @override
  String ruleTipHold(int misses, int limit) {
    return 'रेप कम रहे, फिर से ($misses/$limit)';
  }

  @override
  String ruleTipReset(int misses) {
    String _temp0 = intl.Intl.pluralLogic(
      misses,
      locale: localeName,
      other: 'लगातार $misses बार कम',
      one: 'लगातार $misses बार कम',
    );
    return 'रीसेट −10 %: $_temp0';
  }

  @override
  String ruleTipRepsUp(int reps) {
    return '+1 रेप: सभी सेट में $reps पूरे';
  }

  @override
  String ruleTipRepsHold(int reps) {
    return 'फिर से, हर सेट $reps तक';
  }

  @override
  String ruleTipTimeUp(int seconds) {
    return '+$seconds से॰: हर सेट होल्ड हुआ';
  }

  @override
  String get ruleTipTimeHold => 'एक सेट कम रहा, फिर से';

  @override
  String ruleTipTimeReset(int misses) {
    return 'रीसेट −10 %: लगातार $misses बार कम';
  }

  @override
  String ruleRepsTarget(int reps) {
    return '$reps रेप';
  }

  @override
  String get ruleLabel => 'प्रोग्रेशन';

  @override
  String get ruleSheetTitle => 'प्रोग्रेशन का नियम';

  @override
  String get ruleRoutineHint =>
      'यहाँ की हर एक्सरसाइज़ के लिए; किसी एक का अपना नियम भी हो सकता है।';

  @override
  String get ruleNone => 'क्लासिक टिप्स';

  @override
  String get ruleNoneHelp =>
      'हर सेट पर टिप्स: आपके बेस्ट सेट से अगला वज़न और रेप, SoreToday की तरह।';

  @override
  String get ruleLinear => 'लीनियर';

  @override
  String get ruleLinearHelp =>
      'सभी सेट टारगेट तक पहुँचे: अगली बार एक स्टेप भारी।';

  @override
  String get ruleDouble => 'डबल प्रोग्रेशन';

  @override
  String get ruleDoubleHelp =>
      'रेप रेंज के ऊपर तक जाएँ, फिर वज़न बढ़ाएँ और नीचे से शुरू करें।';

  @override
  String get ruleGreyskull => 'Greyskull LP';

  @override
  String get ruleGreyskullHelp =>
      'आखिरी सेट जितना हो सके; 10+ रेप पर दोगुना स्टेप, चूकने पर −10 %।';

  @override
  String get ruleTime => 'समय बढ़ाएँ';

  @override
  String get ruleTimeHelp =>
      'हर सेट पूरे समय होल्ड हुआ: अगली बार 5 से॰ ज़्यादा।';

  @override
  String ruleInheritRoutine(String rule) {
    return 'रूटीन जैसा: $rule';
  }

  @override
  String ruleInheritDay(String rule) {
    return 'दिन जैसा: $rule';
  }

  @override
  String get ruleInheritHelp => 'सभी एक्सरसाइज़ के लिए तय नियम मानता है।';

  @override
  String get ormTitle => 'अनुमानित 1RM';

  @override
  String ormFrom(String weight, int reps, String date) {
    return '$weight × $reps से · $date';
  }

  @override
  String get ormNone => 'अभी 12 या कम रेप का कोई सेट नहीं।';

  @override
  String get ormCap => '12 रेप से ऊपर अनुमान नहीं।';

  @override
  String get ormCalculator => 'कैलकुलेटर';

  @override
  String ormWeight(String unit) {
    return 'वज़न ($unit)';
  }

  @override
  String get ormReps => 'रेप';

  @override
  String ormResult(String weight) {
    return '1RM ≈ $weight';
  }

  @override
  String get ormTable => '1 से 12 रेप के लोड';

  @override
  String ormRepsShort(int reps) {
    return '$reps×';
  }

  @override
  String get tipApply => 'यह सुझाव लें';

  @override
  String tipWarmup(int percent) {
    return 'वर्किंग वज़न का $percent%';
  }

  @override
  String get tipWarmupHistory => 'पिछली बार का वॉर्म-अप';

  @override
  String get tipWarmupHistoryScaled => 'आपका वॉर्म-अप, आज के हिसाब से';

  @override
  String get tipWarmupAdjusted => 'आपके वॉर्म-अप के हिसाब से';

  @override
  String get tipHistoryIncrease => 'पिछली बार ऊपर तक रेप';

  @override
  String get tipHistoryDecrease => 'पिछली बार रेंज से कम';

  @override
  String tipAimHigher(int reps) {
    String _temp0 = intl.Intl.pluralLogic(
      reps,
      locale: localeName,
      other: '$reps से ज़्यादा रेप',
      one: '$reps से ज़्यादा रेप',
    );
    return '$_temp0';
  }

  @override
  String get tipSynced => 'हर सेट में एक जैसा';

  @override
  String get tipSessionIncrease => 'पिछला सेट हल्का था';

  @override
  String get tipSessionTopHit => 'पिछला सेट ऊपर तक पहुँचा';

  @override
  String get tipSessionCarry => 'पिछले सेट जितना';

  @override
  String get tipSessionDecrease => 'पिछला सेट कम रहा';

  @override
  String get tipWarmupIncrease => 'आज वॉर्म-अप दमदार';

  @override
  String get tipWarmupDecrease => 'आज वॉर्म-अप हल्का';

  @override
  String get tipWarmupBased => 'आज के वॉर्म-अप से';

  @override
  String tipDeload(int percent) {
    return 'डीलोड, सामान्य का $percent%';
  }

  @override
  String get tipReadinessHold => 'रेडीनेस के कारण वही वज़न';

  @override
  String get tipReadinessLighter => 'आज हल्का';

  @override
  String tipPercent(String percent, String max) {
    return 'आपके $max मैक्स का $percent%';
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
    return '$exercise का $percent%';
  }

  @override
  String get tipAfterBreak => 'ब्रेक के बाद वापसी';

  @override
  String tipDerived(int percent) {
    return 'वर्किंग सेट का $percent%';
  }

  @override
  String get tipDerivedSame => 'वर्किंग सेट जितना';

  @override
  String tipDeloadBanner(String rir) {
    return 'डीलोड · RIR $rir या ज़्यादा। आज हल्का रखें।';
  }

  @override
  String tipBreakBanner(int days) {
    return 'पिछले वर्कआउट को $days दिन हो गए। अभी वज़न न बढ़ाएँ।';
  }

  @override
  String get tipReferenceUse => 'नया रेफ़रेंस बनाएँ';

  @override
  String get tipReferenceUndo => 'नया रेफ़रेंस · वापस लें';

  @override
  String get tipReferenceTitle => 'आज को नया रेफ़रेंस बनाएँ?';

  @override
  String tipReferenceBody(String exercise) {
    return '$exercise की टिप्स आज के वर्कआउट से गिनी जाएँगी। पुराने नतीजे हिस्ट्री में रहेंगे।';
  }

  @override
  String get tipReferenceConfirm => 'इस्तेमाल करें';

  @override
  String get weeklyProgressTitle => 'पिछले हफ़्ते के मुकाबले';

  @override
  String weeklyProgressBody(
    int previousWeek,
    String previousWeight,
    int week,
    String weight,
    String change,
  ) {
    return 'आखिरी वर्किंग सेट, वही दिन:\nहफ़्ता $previousWeek: $previousWeight\nहफ़्ता $week: $weight\nबदलाव: $change';
  }

  @override
  String get refTitle => 'प्रोग्रेस का रेफ़रेंस';

  @override
  String get refAll =>
      'टिप्स और खाली सेट में दिखने वाले मानों के लिए आपके सभी वर्कआउट गिने जाते हैं।';

  @override
  String refFrom(String date) {
    return '$date के वर्कआउट से गिनता है। पहले के वर्कआउट टिप्स और खाली सेट के मानों में नहीं गिने जाते; वे हिस्ट्री में रहते हैं।';
  }

  @override
  String get refClear => 'सभी गिनें';

  @override
  String get refMove => 'बदलें';

  @override
  String get refChoose => 'वर्कआउट चुनें';

  @override
  String get refPickTitle => 'किस वर्कआउट से गिनें?';

  @override
  String get refPickHint =>
      'यह और इसके बाद के वर्कआउट गिने जाएँगे; पहले वाले नहीं।';

  @override
  String get plateButton => 'प्लेट';

  @override
  String get plateTitle => 'प्लेट';

  @override
  String get plateEzBar => 'EZ बार';

  @override
  String get plateSmithBar => 'स्मिथ मशीन बार';

  @override
  String get plateTrapBar => 'ट्रैप बार';

  @override
  String get plateNoBar => 'बिना बार';

  @override
  String plateSum(String bar, String side) {
    return '$bar + हर तरफ़ $side';
  }

  @override
  String get platePerSide => 'हर तरफ़';

  @override
  String get platePerSideDumbbell => 'डम्बल की हर तरफ़';

  @override
  String get plateNone => 'कोई प्लेट नहीं, सिर्फ़ बार।';

  @override
  String plateCount(int count, String plate) {
    return '$count × $plate';
  }

  @override
  String plateNotExact(String weight) {
    return 'आपकी प्लेटों से $weight नहीं बन सकता।';
  }

  @override
  String plateUnderBar(String weight) {
    return '$weight खाली बार से हल्का है।';
  }

  @override
  String plateUse(String weight) {
    return '$weight लें';
  }

  @override
  String workoutProgress(int done, int total) {
    return '$total में से $done सेट';
  }

  @override
  String get workoutMenu => 'वर्कआउट के विकल्प';

  @override
  String get workoutEmpty => 'इस वर्कआउट के लिए कुछ प्लान नहीं है।';

  @override
  String get workoutGone => 'यह वर्कआउट अब मौजूद नहीं है।';

  @override
  String get resetWorkout => 'वर्कआउट रीसेट करें';

  @override
  String get resetWorkoutTitle => 'यह वर्कआउट नए सिरे से शुरू करें?';

  @override
  String get resetWorkoutBody =>
      'इसमें लॉग किया, छोड़ा या बदला सब कुछ हट जाएगा।';

  @override
  String get summaryTitle => 'सारांश';

  @override
  String get summaryDuration => 'समय';

  @override
  String get summaryVolume => 'वॉल्यूम';

  @override
  String get summaryExercises => 'एक्सरसाइज़';

  @override
  String get summarySets => 'सेट';

  @override
  String summaryRecords(String names) {
    return 'नया बेस्ट: $names';
  }

  @override
  String get sheetCancel => 'रद्द करें';

  @override
  String get sheetSave => 'सेव करें';

  @override
  String get sheetDone => 'हो गया';

  @override
  String setsDone(int done, int total) {
    return '$done/$total';
  }

  @override
  String get badgeAlternative => 'विकल्प';

  @override
  String badgeSuperset(int position, int total) {
    return 'SS $position/$total';
  }

  @override
  String get badgeSkipped => 'छोड़ा गया';

  @override
  String get badgeCompleted => 'पूरा हुआ';

  @override
  String get supersetGroupLabel => 'सुपरसेट';

  @override
  String supersetWithRest(String rest) {
    return 'सुपरसेट · राउंड के बाद $rest रेस्ट';
  }

  @override
  String get exerciseMenu => 'एक्सरसाइज़ के विकल्प';

  @override
  String get actionSwap => 'बदलें';

  @override
  String get actionEquipmentTaken => 'इक्विपमेंट खाली नहीं';

  @override
  String takenTitle(String equipment) {
    return '$equipment खाली नहीं';
  }

  @override
  String takenSetsToDo(String name, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$name · $count सेट बाकी',
      one: '$name · $count सेट बाकी',
    );
    return '$_temp0';
  }

  @override
  String get takenLater => 'इसी वर्कआउट में बाद में';

  @override
  String takenDoFirst(String name) {
    return 'पहले $name करें';
  }

  @override
  String takenThenBack(String name) {
    return 'फिर वापस $name';
  }

  @override
  String get takenInstead => 'अभी कुछ और';

  @override
  String takenLastTime(String set) {
    return 'पिछली बार $set';
  }

  @override
  String get takenNotDone => 'अभी तक नहीं किया';

  @override
  String get takenSwapped => 'इस वर्कआउट के लिए बदला गया';

  @override
  String takenMoved(String name, String first) {
    return '$first के बाद $name';
  }

  @override
  String get actionLogging => 'सेट कैसे लॉग हों';

  @override
  String get actionEditSets => 'सेट बदलें';

  @override
  String get editScopeTitle => 'यह बदलाव कहाँ रखें';

  @override
  String get editScopeToday => 'सिर्फ़ आज';

  @override
  String get editScopeRoutine => 'आज और रूटीन में';

  @override
  String get editScopeProgram => 'आज और प्रोग्राम के अगले वर्कआउट में';

  @override
  String get editScopeProgramDetail =>
      'बाद के हफ़्तों के अपने प्लान किए सेट बने रहते हैं। RIR का टारगेट बदलने पर हर हफ़्ते में उतना ही बदलाव होता है; बाकी बदलाव वहीं लागू होते हैं जहाँ हफ़्ते का प्लान आज जैसा था।';

  @override
  String get actionAddNote => 'नोट जोड़ें';

  @override
  String get actionVideo => 'वीडियो';

  @override
  String get actionExerciseHistory => 'हिस्ट्री';

  @override
  String get actionSkip => 'छोड़ें';

  @override
  String get skipExercise => 'एक्सरसाइज़ छोड़ें';

  @override
  String get actionUnskip => 'फिर भी करें';

  @override
  String get actionCompleteExercise => 'एक्सरसाइज़ पूरी करें';

  @override
  String get actionReopenExercise => 'एक्सरसाइज़ फिर खोलें';

  @override
  String get actionResetExercise => 'रीसेट करें';

  @override
  String get resetExerciseTitle => 'यह एक्सरसाइज़ रीसेट करें?';

  @override
  String get resetExerciseBody => 'इस वर्कआउट में लॉग किए इसके सेट हट जाएँगे।';

  @override
  String get actionRemoveFromWorkout => 'वर्कआउट से हटाएँ';

  @override
  String removeExerciseTitle(String name) {
    return '$name हटाएँ?';
  }

  @override
  String removeExerciseBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'लॉग किए $count सेट हट जाएँगे। प्रोग्राम में यह एक्सरसाइज़ बनी रहेगी।',
      one:
          'लॉग किए $count सेट हट जाएँगे। प्रोग्राम में यह एक्सरसाइज़ बनी रहेगी।',
    );
    return '$_temp0';
  }

  @override
  String get sectionWarmup => 'वॉर्म-अप';

  @override
  String get sectionWorking => 'वर्किंग सेट';

  @override
  String get addSet => 'सेट जोड़ें';

  @override
  String get removeSet => 'सेट हटाएँ';

  @override
  String get removeSetSwipe => 'हटाएँ';

  @override
  String get duplicateSetSwipe => 'कॉपी बनाएँ';

  @override
  String get setRemoved => 'सेट हटाया गया';

  @override
  String get nextExercise => 'अगली एक्सरसाइज़';

  @override
  String startRest(String time) {
    return 'रेस्ट $time';
  }

  @override
  String restTaken(String time) {
    return '$time रेस्ट हुआ';
  }

  @override
  String secondsShort(int seconds) {
    return '$seconds से॰';
  }

  @override
  String minutesShort(int minutes) {
    return '$minutes मिनट';
  }

  @override
  String minutesClock(String time) {
    return '$time मि॰';
  }

  @override
  String hoursMinutesShort(int hours, String minutes) {
    return '$hours घं॰ $minutes मि॰';
  }

  @override
  String weightChangeHint(String change) {
    return 'वज़न $change';
  }

  @override
  String holdSecondsIn(int seconds, String position) {
    return '$seconds से॰ होल्ड, $position';
  }

  @override
  String tempoHint(String tempo) {
    return 'टेम्पो $tempo';
  }

  @override
  String get effortLight => 'हल्का';

  @override
  String get effortModerate => 'मध्यम';

  @override
  String get effortHeavy => 'भारी';

  @override
  String get romPartialStretched => 'स्ट्रेच में पार्शियल';

  @override
  String get romPartialShortened => 'स्क्वीज़ में पार्शियल';

  @override
  String get romFull => 'फ़ुल रेंज';

  @override
  String get positionStretched => 'स्ट्रेच में';

  @override
  String get positionContracted => 'कॉन्ट्रैक्शन में';

  @override
  String get notesPill => 'नोट';

  @override
  String notesCount(int count) {
    return 'नोट · $count';
  }

  @override
  String get notesTitle => 'नोट';

  @override
  String get notesEmpty => 'इस एक्सरसाइज़ पर अभी कोई नोट नहीं।';

  @override
  String notePosition(int cycle, int week) {
    return 'साइकल $cycle, हफ़्ता $week';
  }

  @override
  String get noteEdited => 'बदला गया';

  @override
  String get editNote => 'नोट बदलें';

  @override
  String get deleteNote => 'नोट हटाएँ';

  @override
  String get deleteNoteTitle => 'यह नोट हटाएँ?';

  @override
  String get deleteNoteBody => 'इसे वापस नहीं लाया जा सकता।';

  @override
  String get noteHint => 'कैसा रहा, मशीन की कौन सी सेटिंग याद रखनी है…';

  @override
  String get alternativesPill => 'विकल्प';

  @override
  String get alternativesTitle => 'एक्सरसाइज़ बदलें';

  @override
  String alternativesFor(String name) {
    return '$name की जगह';
  }

  @override
  String get alternativeCurrent => 'अभी';

  @override
  String get alternativeOriginal => 'प्रोग्राम';

  @override
  String get alternativesEmpty =>
      'प्लान में इस एक्सरसाइज़ का कोई विकल्प नहीं है।';

  @override
  String get swapThisWorkout => 'यह वर्कआउट';

  @override
  String get swapFromNowOn => 'अब से हमेशा';

  @override
  String get customExercise => 'अपनी एक्सरसाइज़';

  @override
  String get inputWeight => 'वज़न';

  @override
  String get restKindSet => 'रेस्ट';

  @override
  String get restKindWarmup => 'वॉर्म-अप रेस्ट';

  @override
  String get restAlertsTitle => 'रेस्ट टाइमर की सूचनाएँ';

  @override
  String get restAlertsBody =>
      'रेस्ट खत्म होने पर सूचना पाएँ, ऐप बैकग्राउंड में हो तब भी।';

  @override
  String get restAlertsLater => 'अभी नहीं';

  @override
  String get restAlertsAllow => 'चालू करें';

  @override
  String get restKindSuperset => 'सुपरसेट रेस्ट';

  @override
  String get restShorter => '−15 से॰';

  @override
  String get restLonger => '+15 से॰';

  @override
  String get restSkip => 'छोड़ें';

  @override
  String get restMinimise => 'टाइमर छोटा करें';

  @override
  String get restExpand => 'टाइमर दिखाएँ';

  @override
  String get restOverTitle => 'रेस्ट खत्म';

  @override
  String get restRunningTitle => 'रेस्ट चल रहा है';

  @override
  String get restRunningBody => 'रेस्ट खत्म होने पर टाइमर बीप करेगा।';

  @override
  String get restOverBody => 'अगले सेट का समय।';

  @override
  String restOverBodyFor(String name) {
    return 'अगला सेट: $name';
  }

  @override
  String get finishWorkout => 'वर्कआउट खत्म करें';

  @override
  String get workoutFinished => 'वर्कआउट पूरा हुआ';

  @override
  String get reopenWorkout => 'फिर खोलें';

  @override
  String get workoutEdit => 'बदलें';

  @override
  String get workoutEditing => 'बदलाव हो रहा है';

  @override
  String get workoutEditDone => 'हो गया';

  @override
  String get workoutTimesAction => 'तारीख और समय';

  @override
  String get workoutTimesTitle => 'तारीख और अवधि';

  @override
  String get workoutTimesHint =>
      'सेट वर्कआउट के साथ ही जाते हैं। हिस्ट्री, रिकॉर्ड और टिप्स इसे नई तारीख पर गिनते हैं।';

  @override
  String get workoutTimesDay => 'दिन';

  @override
  String get workoutTimesStart => 'शुरू होने का समय';

  @override
  String get workoutTimesDuration => 'अवधि';

  @override
  String get workoutTimesShorter => '5 मिनट कम';

  @override
  String get workoutTimesLonger => '5 मिनट ज़्यादा';

  @override
  String workoutTimesMinutes(int minutes) {
    return '$minutes मिनट';
  }

  @override
  String get freeWorkout => 'वर्कआउट';

  @override
  String get columnSet => 'सेट';

  @override
  String get columnTarget => 'टारगेट';

  @override
  String get columnLastTime => 'पिछली बार';

  @override
  String get columnPlan => 'टारगेट · पिछला';

  @override
  String get columnWeight => 'kg';

  @override
  String get columnWeightText => 'लोड';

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
  String get columnReps => 'रेप';

  @override
  String get columnSeconds => 'से॰';

  @override
  String get columnRir => 'RIR';

  @override
  String lastTime(String date) {
    return 'पिछली बार · $date';
  }

  @override
  String lastTimeAt(String date, int week) {
    return 'पिछली बार · $date · हफ़्ता $week';
  }

  @override
  String get firstTime => 'यह एक्सरसाइज़ पहली बार';

  @override
  String previousSet(String value) {
    return 'पिछला $value';
  }

  @override
  String restLabel(String rest) {
    return 'रेस्ट $rest';
  }

  @override
  String yourNote(String date) {
    return 'आपका नोट · $date';
  }

  @override
  String get outsidePlan => 'प्लान से बाहर';

  @override
  String get logSet => 'सेट लॉग करें';

  @override
  String get unlogSet => 'सेट का लॉग वापस लें';

  @override
  String holdSeconds(int seconds) {
    return '$seconds से॰ होल्ड';
  }

  @override
  String get unknownExercise => 'अनजान एक्सरसाइज़';

  @override
  String get extRowTitle => 'दूसरे ऐप से इम्पोर्ट करें';

  @override
  String get extRowHint =>
      'Hevy, Strong, FitNotes, Fitbod, Sore Today CSV या पुराना SoreToday ऐप';

  @override
  String extPreviewTitle(String app) {
    return '$app से इम्पोर्ट';
  }

  @override
  String extPreviewIntro(String app) {
    return 'अभी कुछ सेव नहीं हुआ। देखें कि क्या आ रहा है, फिर इम्पोर्ट करें। वर्कआउट किसी प्रोग्राम से बाहर, $app वाले नामों से आएँगे।';
  }

  @override
  String get extGroupContents => 'क्या आ रहा है';

  @override
  String get extWorkouts => 'वर्कआउट';

  @override
  String get extSets => 'सेट';

  @override
  String get extDates => 'तारीखें';

  @override
  String extDateRange(String from, String to) {
    return '$from – $to';
  }

  @override
  String get extMatched => 'मिली हुई एक्सरसाइज़';

  @override
  String get extCreated => 'आपकी अपनी नई एक्सरसाइज़';

  @override
  String get extWalksGroup => 'वॉक';

  @override
  String get extWalks => 'वॉक शामिल करें';

  @override
  String extWalksHint(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'फ़ाइल के $count वर्कआउट सिर्फ़ वॉक हैं।',
      one: 'फ़ाइल के $count वर्कआउट सिर्फ़ वॉक हैं।',
    );
    return '$_temp0';
  }

  @override
  String get extUnitGroup => 'वज़न की इकाई';

  @override
  String get extUnitHint =>
      'फ़ाइल में वज़न की इकाई नहीं लिखी। वही चुनें जिसमें लॉग किया गया था।';

  @override
  String get extUnitKg => 'kg';

  @override
  String get extUnitLb => 'lb';

  @override
  String extDistanceNote(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'यह ऐप अभी दूरी नहीं रखता: $count सेट की दूरी छूट जाएगी। वज़न, रेप और समय आ जाएँगे।',
      one:
          'यह ऐप अभी दूरी नहीं रखता: $count सेट की दूरी छूट जाएगी। वज़न, रेप और समय आ जाएँगे।',
    );
    return '$_temp0';
  }

  @override
  String extSkippedNote(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'बिना तारीख, एक्सरसाइज़ या माप वाली $count पंक्तियाँ बाहर रहेंगी।',
      one: 'बिना तारीख, एक्सरसाइज़ या माप वाली $count पंक्तियाँ बाहर रहेंगी।',
    );
    return '$_temp0';
  }

  @override
  String extUnmatchedGroup(int count) {
    return 'लाइब्रेरी में नहीं मिलीं ($count)';
  }

  @override
  String get extUnmatchedBody =>
      'हर एक आपकी अपनी एक्सरसाइज़ बनेगी। अगर पता हो कि कौन सी है, तो उसे चुनें।';

  @override
  String get extBecomesOwn => 'आपकी अपनी नई एक्सरसाइज़';

  @override
  String extPickedAs(String name) {
    return '$name के रूप में';
  }

  @override
  String get extPick => 'चुनें';

  @override
  String get extUnpick => 'अपनी एक्सरसाइज़ के रूप में रखें';

  @override
  String extImportButton(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count वर्कआउट इम्पोर्ट करें',
      one: '$count वर्कआउट इम्पोर्ट करें',
    );
    return '$_temp0';
  }

  @override
  String extDoneBody(String app) {
    return 'आपकी $app हिस्ट्री आपके लॉग में है।';
  }

  @override
  String get extAdded => 'नए वर्कआउट';

  @override
  String get extUpdated => 'पहले से थे, अपडेट हुए';

  @override
  String get extNewExercises => 'नई एक्सरसाइज़';

  @override
  String get extErrorTitle => 'यह फ़ाइल इम्पोर्ट नहीं हो सकती';

  @override
  String extErrorMissingColumn(String app, String column) {
    return 'यह $app का एक्सपोर्ट नहीं है: “$column” कॉलम नहीं है।';
  }

  @override
  String extErrorLooksLike(String other) {
    return 'यह $other का एक्सपोर्ट लगता है। $other चुनें।';
  }

  @override
  String extErrorEmpty(String app) {
    return 'फ़ाइल खाली है। $app से अपनी हिस्ट्री फिर एक्सपोर्ट करें।';
  }

  @override
  String extErrorNoSets(String app) {
    return 'इस $app एक्सपोर्ट में तारीख, एक्सरसाइज़ और माप वाला कोई सेट नहीं है।';
  }

  @override
  String extErrorUnreadable(String app) {
    return 'फ़ाइल पढ़ी नहीं जा सकी। $app से एक्सपोर्ट की गई CSV फ़ाइल चुनें।';
  }

  @override
  String get extErrorAgain => 'दूसरी फ़ाइल चुनें';

  @override
  String get extErrorClose => 'बंद करें';

  @override
  String get extSaveFailed => 'वर्कआउट इम्पोर्ट नहीं हुए। कुछ नहीं बदला।';

  @override
  String get shareMenu => 'और';

  @override
  String get shareAction => 'शेयर करें';

  @override
  String get shareRoutines => 'रूटीन शेयर करें…';

  @override
  String get shareProgram => 'प्रोग्राम शेयर करें';

  @override
  String get shareImport => 'प्लान फ़ाइल इम्पोर्ट करें';

  @override
  String get shareChooseRoutines => 'कौन से रूटीन?';

  @override
  String shareChooseButton(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count रूटीन शेयर करें',
      one: '$count रूटीन शेयर करें',
      zero: 'रूटीन चुनें',
    );
    return '$_temp0';
  }

  @override
  String get shareFailed => 'प्लान फ़ाइल शेयर नहीं हुई';

  @override
  String shareImportTitle(String name) {
    return '“$name” इम्पोर्ट करें';
  }

  @override
  String get shareImportTitlePlain => 'यह प्लान इम्पोर्ट करें';

  @override
  String shareRoutineCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count रूटीन',
      one: '$count रूटीन',
    );
    return '$_temp0';
  }

  @override
  String shareProgramCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count प्रोग्राम',
      one: '$count प्रोग्राम',
    );
    return '$_temp0';
  }

  @override
  String get shareImportBody =>
      'इस फ़ाइल का जो रूटीन या प्रोग्राम आपके पास पहले से है वह अपडेट होगा, बाकी जुड़ जाएँगे। और कुछ नहीं बदलेगा, और इसके साथ कोई वर्कआउट नहीं आता।';

  @override
  String get shareImportButton => 'इम्पोर्ट करें';

  @override
  String shareImported(int added, int updated) {
    return 'प्लान इम्पोर्ट हुआ: $added जोड़े गए, $updated अपडेट हुए';
  }

  @override
  String get shareNotAPlan => 'यह Sore Today की प्लान फ़ाइल नहीं है';

  @override
  String get shareIsBackup =>
      'यह पूरा बैकअप है। इसे सेटिंग → डेटा में रीस्टोर करें।';

  @override
  String get shareNewer =>
      'यह प्लान ऐप के नए वर्ज़न से है। पहले ऐप अपडेट करें।';

  @override
  String get shareDamaged => 'प्लान फ़ाइल खराब है और पढ़ी नहीं जा सकती';

  @override
  String get shareReadFailed => 'फ़ाइल पढ़ी नहीं जा सकी';

  @override
  String get shareCardTitle => 'वर्कआउट शेयर करें';

  @override
  String get shareCardSquare => 'चौकोर';

  @override
  String get shareCardStory => 'स्टोरी';

  @override
  String get shareCardLight => 'लाइट';

  @override
  String get shareCardDark => 'डार्क';

  @override
  String get shareCardHideWeights => 'वज़न छिपाएँ';

  @override
  String get shareCardHideBodyWeight => 'शरीर का वज़न छिपाएँ';

  @override
  String get shareCardFailed => 'इमेज शेयर नहीं हुई';

  @override
  String shareCardBodyWeight(String weight) {
    return 'शरीर का वज़न $weight';
  }

  @override
  String shareCardSets(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count सेट',
      one: '$count सेट',
    );
    return '$_temp0';
  }

  @override
  String shareCardMore(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '+$count और एक्सरसाइज़',
      one: '+$count और एक्सरसाइज़',
    );
    return '$_temp0';
  }

  @override
  String get shareCardImageLabel => 'वर्कआउट इमेज';

  @override
  String get gymSettingsGroup => 'जिम';

  @override
  String get gymSettingsTitle => 'जिम और इक्विपमेंट';

  @override
  String get gymSettingsNone => 'कोई जिम तय नहीं: हर एक्सरसाइज़ दिखेगी';

  @override
  String gymEquipmentCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count इक्विपमेंट',
      one: '$count इक्विपमेंट',
      zero: 'सिर्फ़ बॉडीवेट',
    );
    return '$_temp0';
  }

  @override
  String get gymListTitle => 'जिम';

  @override
  String get gymListIntro =>
      'आपके जिम में जो है उस पर टिक करें। जिनके लिए इक्विपमेंट नहीं है वे एक्सरसाइज़ नहीं दिखेंगी।';

  @override
  String get gymListEmptyTitle => 'अभी कोई जिम नहीं';

  @override
  String get gymListEmptyBody =>
      'अपनी ट्रेनिंग की जगह जोड़ें और उसके इक्विपमेंट पर टिक करें।';

  @override
  String get gymAdd => 'जिम जोड़ें';

  @override
  String get gymActive => 'यहाँ ट्रेनिंग चल रही है';

  @override
  String gymSetActive(String name) {
    return '$name में ट्रेन करें';
  }

  @override
  String get gymNone => 'कोई जिम नहीं';

  @override
  String get gymNoneHint => 'हर एक्सरसाइज़ दिखेगी';

  @override
  String get gymNew => 'नया जिम';

  @override
  String get gymEdit => 'जिम बदलें';

  @override
  String get gymName => 'नाम';

  @override
  String get gymNameHint => 'घर, फ़िटनेस सेंटर…';

  @override
  String get gymDefaultName => 'मेरा जिम';

  @override
  String get gymPresets => 'यहाँ से शुरू करें';

  @override
  String get gymPresetCommercial => 'बड़ा जिम';

  @override
  String get gymPresetCommercialHint => 'सब कुछ';

  @override
  String get gymPresetHome => 'होम जिम';

  @override
  String get gymPresetHomeHint => 'डम्बल और बेंच';

  @override
  String get gymPresetBodyweight => 'बॉडीवेट';

  @override
  String get gymPresetBodyweightHint => 'कोई इक्विपमेंट नहीं';

  @override
  String get gymEquipment => 'इक्विपमेंट';

  @override
  String gymSelectedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count चुने',
      one: '$count चुना',
      zero: 'कुछ नहीं चुना',
    );
    return '$_temp0';
  }

  @override
  String get gymSummaryEmpty =>
      'अभी कुछ नहीं चुना, इसलिए सिर्फ़ बॉडीवेट एक्सरसाइज़ हो सकती हैं। इस जिम में जो है उस पर नीचे टिक करें।';

  @override
  String gymSummaryShowAll(int count) {
    return 'सभी $count दिखाएँ';
  }

  @override
  String get gymSummaryShowLess => 'कम दिखाएँ';

  @override
  String gymSummaryMore(int count) {
    return '+$count और';
  }

  @override
  String get gymGroupFreeWeights => 'फ़्री वेट';

  @override
  String get gymGroupMachines => 'मशीन और केबल';

  @override
  String get gymGroupBodyweight => 'बॉडीवेट';

  @override
  String get gymGroupAccessories => 'एक्सेसरी';

  @override
  String gymGroupCount(int selected, int total) {
    return '$total में से $selected';
  }

  @override
  String get gymSelectAll => 'सभी चुनें';

  @override
  String get gymSelectNone => 'साफ़ करें';

  @override
  String get gymCategoryFreeWeights => 'फ़्री वेट';

  @override
  String get gymCategoryBenchesRacks => 'बेंच और रैक';

  @override
  String get gymCategoryCable => 'केबल';

  @override
  String get gymCategoryMachines => 'मशीन';

  @override
  String get gymCategoryBandsSuspension => 'बैंड और सस्पेंशन';

  @override
  String get gymCategoryCardio => 'कार्डियो';

  @override
  String get gymCategoryAccessories => 'एक्सेसरी';

  @override
  String get gymPresetHotel => 'होटल';

  @override
  String get gymPresetHotelHint => 'हल्के डम्बल और कार्डियो';

  @override
  String get gymPresetOutdoors => 'आउटडोर';

  @override
  String get gymPresetOutdoorsHint => 'पार्क के बार';

  @override
  String get gymSearchHint => 'इक्विपमेंट खोजें';

  @override
  String gymSearchNone(String query) {
    return '“$query” से मेल खाता कोई इक्विपमेंट नहीं।';
  }

  @override
  String get gymWeights => 'वज़न';

  @override
  String get gymWeightsHint =>
      'इस जिम में कौन से वज़न हैं, ताकि सुझाव उन्हीं पर राउंड हों।';

  @override
  String get gymWeightDumbbells => 'डम्बल';

  @override
  String get gymWeightKettlebells => 'केटलबेल';

  @override
  String get gymWeightPlates => 'बार और प्लेट';

  @override
  String get gymWeightStack => 'मशीन के वेट स्टैक';

  @override
  String get gymWeightsUsual => 'आम सेट';

  @override
  String gymWeightsSummary(int count, String from, String to) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count वज़न · $from–$to',
      one: '$count वज़न · $from–$to',
    );
    return '$_temp0';
  }

  @override
  String get gymWeightsPick => 'इस जिम में मौजूद वज़न पर टैप करें।';

  @override
  String get gymWeightsUseUsual => 'आम सेट इस्तेमाल करें';

  @override
  String get gymWeightsDone => 'हो गया';

  @override
  String get gymPlatesFromSettings => 'सेटिंग जैसा';

  @override
  String get gymPlatesOwn => 'इस जिम के अपने बार और प्लेट हैं';

  @override
  String get gymPlatesOwnHint =>
      'वरना सेटिंग वाले बार और प्लेट इस्तेमाल होते हैं।';

  @override
  String get gymPlatesBar => 'बार';

  @override
  String get gymPlatesSizes => 'प्लेट';

  @override
  String get gymStackFrom => 'सबसे हल्का';

  @override
  String get gymStackTo => 'सबसे भारी';

  @override
  String get gymStackStep => 'स्टेप';

  @override
  String gymStackSummary(String from, String to, String step) {
    return '$from–$to, $step के स्टेप';
  }

  @override
  String get gymChipNone => 'कोई जिम नहीं';

  @override
  String gymChipLabel(String name) {
    return '$name में ट्रेनिंग। जिम बदलें';
  }

  @override
  String get gymSwitchTitle => 'ट्रेनिंग कहाँ हो रही है?';

  @override
  String get gymManage => 'जिम मैनेज करें';

  @override
  String get gymNote => 'नोट';

  @override
  String get gymNoteHint => 'खुलने का समय, क्या नहीं है…';

  @override
  String get gymMore => 'और';

  @override
  String get gymDuplicate => 'कॉपी बनाएँ';

  @override
  String gymCopyName(String name) {
    return '$name (कॉपी)';
  }

  @override
  String get gymDelete => 'जिम हटाएँ';

  @override
  String gymDeleteTitle(String name) {
    return '$name हटाएँ?';
  }

  @override
  String get gymDeleteBody =>
      'आपके वर्कआउट बने रहेंगे। सिर्फ़ जिम और उसकी इक्विपमेंट सूची हटेगी।';

  @override
  String gymFilterOn(String name) {
    return 'सिर्फ़ वही जो $name में हो सके';
  }

  @override
  String gymFilterHidden(int count, String name) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$name के बाहर $count और',
      one: '$name के बाहर $count और',
    );
    return '$_temp0';
  }

  @override
  String get gymFilterShowAll => 'सभी एक्सरसाइज़ दिखाएँ';

  @override
  String gymMissing(String name, String equipment) {
    return '$name में $equipment नहीं है।';
  }

  @override
  String gymSuggested(String name) {
    return '$name में हो सकती है';
  }

  @override
  String get gymSuggestedAny => 'वही मसल';

  @override
  String get gymSuggestedNone => 'इस मसल के लिए यहाँ कुछ नहीं हो सकता।';

  @override
  String get gymChooseFromLibrary => 'लाइब्रेरी से चुनें';

  @override
  String get gymTrainedBefore => 'की हुई';

  @override
  String get recTitle => 'रिकवरी';

  @override
  String get recAllFresh => 'सब कुछ रिकवर है';

  @override
  String get recAllFreshBody =>
      'ट्रेन करें, फिर मैप दिखाएगा कि किसे रेस्ट चाहिए।';

  @override
  String get recFront => 'सामने';

  @override
  String get recBack => 'पीछे';

  @override
  String get recLegendTired => 'थकी हुई';

  @override
  String get recLegendFresh => 'रिकवर';

  @override
  String get recFresh => 'रिकवर';

  @override
  String recReadyIn(String time) {
    return '$time में रिकवर';
  }

  @override
  String recDaysHours(int days, int hours) {
    return '$days दिन $hours घं॰';
  }

  @override
  String recDays(int days) {
    return '$days दिन';
  }

  @override
  String recHours(int hours) {
    return '$hours घं॰';
  }

  @override
  String get recUnderHour => '1 घं॰ से कम';

  @override
  String recPercent(int percent) {
    return '$percent %';
  }

  @override
  String get recReady => 'ट्रेनिंग के लिए तैयार';

  @override
  String get recResting => 'रेस्ट चाहिए';

  @override
  String recCardFresh(String muscles) {
    return 'रिकवर: $muscles';
  }

  @override
  String recCardTired(String muscles) {
    return 'रिकवर हो रही हैं: $muscles';
  }

  @override
  String get recOpenMap => 'रिकवरी मैप';

  @override
  String get recGenerate => 'वर्कआउट बनाएँ';

  @override
  String get recGenerateHint => 'जो रिकवर है और जो आपके जिम में है, उससे';

  @override
  String get recHowTitle => 'यह अनुमान कैसे बनता है';

  @override
  String get recHowBody =>
      'हार्ड सेट मुख्य मसल को पूरा और मददगार मसल्स को थोड़ा थकाते हैं। छोटी मसल्स करीब दो दिन में रिकवर होती हैं, बड़ी चार दिन तक में।';

  @override
  String get genGym => 'जिम';

  @override
  String get genGymNone => 'कोई जिम नहीं: सभी एक्सरसाइज़';

  @override
  String get genManageGyms => 'जिम मैनेज करें';

  @override
  String get genMinutes => 'समय';

  @override
  String get genFocusAuto => 'ऑटो';

  @override
  String get genFocusFullBody => 'फ़ुल बॉडी';

  @override
  String get genFocusUpper => 'अपर';

  @override
  String get genFocusLower => 'लोअर';

  @override
  String get genFocusPush => 'पुश';

  @override
  String get genFocusPull => 'पुल';

  @override
  String get genFocusLegs => 'लेग्स';

  @override
  String get genRirHint => 'वर्किंग सेट बताते हैं कि कितने रेप बचाकर रखने हैं';

  @override
  String genAutoPicked(String focus) {
    return 'ऑटो ने $focus चुना: आज सबसे ज़्यादा रिकवर';
  }

  @override
  String genSets(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count सेट',
      one: '$count सेट',
    );
    return '$_temp0';
  }

  @override
  String genAbout(int minutes) {
    return 'करीब $minutes मिनट';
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
      other: '$count वॉर्म-अप',
      one: '$count वॉर्म-अप',
    );
    return '$_temp0';
  }

  @override
  String get genReplace => 'बदलें';

  @override
  String get genRemove => 'हटाएँ';

  @override
  String genReplaceTitle(String name) {
    return '$name बदलें';
  }

  @override
  String get genShuffle => 'शफ़ल करें';

  @override
  String get genStart => 'वर्कआउट शुरू करें';

  @override
  String get genStartFailed => 'वर्कआउट शुरू नहीं हो सका';

  @override
  String get genEmptyTitle => 'चुनने के लिए कुछ नहीं';

  @override
  String get genEmptyBody =>
      'इस फ़ोकस के लिए इस जिम में इक्विपमेंट नहीं है। दूसरा जिम या फ़ोकस आज़माएँ।';

  @override
  String genWorkoutName(String focus) {
    return '$focus · ऑटो बनाया';
  }

  @override
  String get settingsGroupAppearance => 'दिखावट';

  @override
  String get settingsGroupUnits => 'इकाइयाँ';

  @override
  String get settingsGroupTimer => 'रेस्ट टाइमर';

  @override
  String get settingsGroupWorkout => 'वर्कआउट';

  @override
  String get settingsGroupPlates => 'प्लेट कैलकुलेटर';

  @override
  String get settingsGroupProgram => 'प्रोग्राम';

  @override
  String get settingsGroupData => 'डेटा';

  @override
  String get settingsGroupAccount => 'अकाउंट';

  @override
  String get settingsGroupAbout => 'जानकारी';

  @override
  String get settingsTheme => 'थीम';

  @override
  String get settingsThemeSystem => 'सिस्टम';

  @override
  String get settingsThemeLight => 'लाइट';

  @override
  String get settingsThemeDark => 'डार्क';

  @override
  String get settingsWeightUnit => 'वज़न की इकाई';

  @override
  String get settingsUnitKg => 'किलोग्राम';

  @override
  String get settingsUnitLb => 'पाउंड';

  @override
  String get settingsUnitHint =>
      'वज़न हमेशा किलोग्राम में सेव होता है और दिखाते समय बदला जाता है, इसलिए इकाई बदलने से आपका लॉग नहीं बदलता।';

  @override
  String get settingsTimerEnabled => 'रेस्ट टाइमर';

  @override
  String get settingsTimerEnabledOn => 'सेट लॉग करते ही अपने आप शुरू होता है।';

  @override
  String get settingsTimerEnabledOff => 'बंद। अपने आप कभी शुरू नहीं होता।';

  @override
  String get settingsTimerStyle => 'रूप';

  @override
  String get settingsTimerStyleNormal => 'कार्ड';

  @override
  String get settingsTimerStyleMini => 'मिनी';

  @override
  String get settingsTimerStyleAutomatic => 'ऑटो';

  @override
  String get settingsTimerStyleNormalHint => 'स्क्रीन के नीचे पूरा कार्ड।';

  @override
  String get settingsTimerStyleMiniHint => 'कोने में छोटा गोला।';

  @override
  String get settingsTimerStyleAutomaticHint =>
      'कार्ड जो 15 सेकंड बाद गोले में सिमट जाता है।';

  @override
  String get settingsTimerBeep => 'आवाज़';

  @override
  String get settingsTimerBeepOff => 'बंद';

  @override
  String get settingsTimerBeepEnd => 'अंत';

  @override
  String get settingsTimerBeepLast5 => '5 से॰';

  @override
  String get settingsTimerBeepLast10 => '10 से॰';

  @override
  String get settingsTimerBeepOffHint => 'कोई आवाज़ नहीं।';

  @override
  String get settingsTimerBeepEndHint => 'रेस्ट खत्म होने पर एक बीप।';

  @override
  String get settingsTimerBeepLast5Hint =>
      'आखिरी 5 सेकंड में और अंत में बीप। फ़ोन लॉक हो तो सिर्फ़ अंत की बीप बजती है।';

  @override
  String get settingsTimerBeepLast10Hint =>
      'आखिरी 10 सेकंड में और अंत में बीप। फ़ोन लॉक हो तो सिर्फ़ अंत की बीप बजती है।';

  @override
  String get settingsTimerLockedSilent => 'सूचनाओं की अनुमति दें';

  @override
  String get settingsTimerLockedSilentHint =>
      'सूचनाएँ बंद हैं, इसलिए फ़ोन लॉक होने या ऐप के बैकग्राउंड में होने पर रेस्ट खत्म होने की आवाज़ नहीं आती।';

  @override
  String get settingsTimerLowersAudio => 'दूसरी आवाज़ें धीमी करें';

  @override
  String get settingsTimerLowersAudioHint =>
      'टाइमर की बीप के दौरान संगीत या पॉडकास्ट धीमा करता है।';

  @override
  String get settingsTimerVibration => 'वाइब्रेशन';

  @override
  String get settingsTimerVibrationHint =>
      'रेस्ट खत्म होने पर वाइब्रेट करता है।';

  @override
  String get settingsExtraSets => 'एक्स्ट्रा सेट';

  @override
  String get settingsExtraSetsHint =>
      'वर्कआउट के दौरान वर्किंग सेट जोड़ें या हटाएँ।';

  @override
  String get settingsProgressTips => 'प्रोग्रेस टिप्स';

  @override
  String get settingsProgressTipsHint =>
      'वॉर्म-अप और वर्किंग सेट के लिए वज़न और रेप के सुझाव।';

  @override
  String get settingsPlatesCalculator => 'प्लेट कैलकुलेटर';

  @override
  String get settingsPlatesCalculatorHint =>
      'दिखाता है कि हर तरफ़ कौन सी प्लेट लगानी है।';

  @override
  String get settingsPlatesConfig => 'बार और प्लेट';

  @override
  String settingsPlatesSummary(String bar, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'बार $bar · $count प्लेट',
      one: 'बार $bar · $count प्लेट',
    );
    return '$_temp0';
  }

  @override
  String settingsPlatesUnitHint(String unit) {
    return 'यहाँ सब कुछ $unit में है। इकाई सेटिंग में बदलें।';
  }

  @override
  String get settingsPlatesGroupBars => 'बार';

  @override
  String get settingsPlatesBarbell => 'बारबेल';

  @override
  String get settingsPlatesDumbbell => 'डम्बल हैंडल';

  @override
  String get settingsPlatesDumbbellHint => 'प्लेट वाले एक डम्बल का खाली हैंडल।';

  @override
  String get settingsPlatesOtherBar => 'दूसरा बार';

  @override
  String get settingsPlatesOtherBarHint => 'EZ बार या छोटा बार।';

  @override
  String get settingsPlatesGroupPlates => 'प्लेट';

  @override
  String get settingsPlatesListHint =>
      'हर प्लेट साइज़ जो आप लगा सकते हैं। हटाने के लिए टैप करें।';

  @override
  String get settingsPlatesAdd => 'जोड़ें';

  @override
  String get settingsPlatesAddHint => 'नई प्लेट';

  @override
  String get settingsPlatesInvalid => 'शून्य से ज़्यादा वज़न डालें।';

  @override
  String get settingsPlatesDuplicate => 'यह प्लेट सूची में पहले से है।';

  @override
  String settingsPlatesRemove(String plate) {
    return '$plate हटाएँ';
  }

  @override
  String get settingsPlatesRestore => 'डिफ़ॉल्ट पर लौटें';

  @override
  String get settingsShowSchedule => 'हफ़्ते का शेड्यूल';

  @override
  String get settingsShowScheduleHint =>
      'हफ़्ते के दिनों के साथ ट्रेनिंग और रेस्ट डे का कैलेंडर दिखाता है।';

  @override
  String get settingsDataExport => 'बैकअप एक्सपोर्ट करें';

  @override
  String get settingsDataExportHint =>
      'प्रोग्राम, एक्सरसाइज़, वर्कआउट, नोट, सेटिंग और हेल्थ डेटा एक फ़ाइल में।';

  @override
  String get settingsAutoBackup => 'ऑटोमैटिक बैकअप';

  @override
  String settingsAutoBackupOffHint(String store) {
    return 'बंद। चालू करने पर हर एक्सरसाइज़ और वर्कआउट पूरा होने के बाद चुने हुए फ़ोल्डर की एक बैकअप फ़ाइल अपडेट होती है। इसमें हेल्थ डेटा, हार्ट रेट और $store के वर्कआउट नहीं होते; वे “बैकअप एक्सपोर्ट करें” में होते हैं।';
  }

  @override
  String settingsAutoBackupOnHint(String folder, String store) {
    return 'चालू। हर एक्सरसाइज़ और वर्कआउट पूरा होने के बाद $folder की बैकअप फ़ाइल अपडेट होती है। इसमें हेल्थ डेटा, हार्ट रेट और $store के वर्कआउट नहीं होते।';
  }

  @override
  String settingsAutoBackupLastSaved(String folder, String store, String when) {
    return 'चालू। हर एक्सरसाइज़ और वर्कआउट पूरा होने के बाद $folder की बैकअप फ़ाइल अपडेट होती है। इसमें हेल्थ डेटा, हार्ट रेट और $store के वर्कआउट नहीं होते। पिछली बार: $when।';
  }

  @override
  String settingsAutoBackupFolderLost(String folder) {
    return '$folder तक अब पहुँच नहीं है। फ़ोल्डर फिर चुनने के लिए टैप करें।';
  }

  @override
  String settingsAutoBackupFailed(String folder) {
    return '$folder में पिछला बैकअप सेव नहीं हुआ। फिर कोशिश के लिए टैप करें।';
  }

  @override
  String get settingsAutoBackupSomeFolder => 'आपका फ़ोल्डर';

  @override
  String get settingsAutoBackupNow => 'अभी बैकअप लें';

  @override
  String get settingsAutoBackupChangeFolder => 'दूसरा फ़ोल्डर चुनें';

  @override
  String get settingsAutoBackupTurnOff => 'बंद करें';

  @override
  String settingsAutoBackupTurnedOn(String folder) {
    return 'बैकअप $folder में सेव होंगे';
  }

  @override
  String settingsAutoBackupSaved(String folder) {
    return 'बैकअप $folder में सेव हुआ';
  }

  @override
  String settingsAutoBackupNotSaved(String folder) {
    return 'बैकअप $folder में सेव नहीं हुआ';
  }

  @override
  String get settingsAutoBackupNoFolder => 'वह फ़ोल्डर नहीं खुला';

  @override
  String get settingsAutoBackupTurnedOff => 'ऑटोमैटिक बैकअप बंद हुआ';

  @override
  String get settingsDataExportCsv => 'CSV एक्सपोर्ट करें';

  @override
  String get settingsDataExportCsvHint =>
      'वर्कआउट, शरीर का वज़न, माप और वेलनेस के दिन, स्प्रेडशीट फ़ाइलों में।';

  @override
  String get settingsDataExportCsvEmpty => 'अभी एक्सपोर्ट करने के लिए कुछ नहीं';

  @override
  String get settingsDataImport => 'फ़ाइल से इम्पोर्ट करें';

  @override
  String get settingsDataImportHint =>
      'Sore Today का बैकअप या पुराने SoreToday ऐप का एक्सपोर्ट।';

  @override
  String get settingsDataDeleteHistory => 'ट्रेनिंग हिस्ट्री हटाएँ';

  @override
  String get settingsDataDeleteHistoryHint =>
      'हर वर्कआउट और लॉग किया सेट हटाता है।';

  @override
  String get settingsDataDeleteEverything => 'सब कुछ हटाएँ';

  @override
  String get settingsDataDeleteEverythingHint =>
      'आपके प्लान, वर्कआउट, वज़न, माप और वेलनेस डेटा हटाता है। सेटिंग बनी रहती हैं।';

  @override
  String get settingsDataExportFailed => 'आपका डेटा एक्सपोर्ट नहीं हुआ';

  @override
  String get settingsDataImportNotRecognised =>
      'यह फ़ाइल न तो Sore Today का बैकअप है, न SoreToday एक्सपोर्ट';

  @override
  String get settingsDataImportNewer =>
      'यह बैकअप ऐप के नए वर्ज़न से है। ऐप अपडेट करके फिर कोशिश करें।';

  @override
  String get settingsDataImportDamaged =>
      'यह बैकअप खराब है और पढ़ा नहीं जा सकता। कुछ नहीं बदला।';

  @override
  String get settingsDataImportFailed =>
      'फ़ाइल इम्पोर्ट नहीं हुई। कुछ नहीं बदला।';

  @override
  String get settingsDataImportDoneTitle => 'इम्पोर्ट पूरा हुआ';

  @override
  String get settingsDataImportBackupBody =>
      'बैकअप मौजूदा डेटा में जुड़ गया; जो दोनों में था वह अब बैकअप जैसा है।';

  @override
  String settingsDataImportLegacyBody(String program) {
    return 'अब आप $program फ़ॉलो कर रहे हैं।';
  }

  @override
  String get settingsDataResultPrograms => 'प्रोग्राम';

  @override
  String get settingsDataResultExercises => 'एक्सरसाइज़';

  @override
  String get settingsDataResultWorkouts => 'वर्कआउट';

  @override
  String get settingsDataResultSets => 'सेट';

  @override
  String get settingsDataResultNotes => 'नोट';

  @override
  String get settingsDataResultSettings => 'सेटिंग ले ली गईं';

  @override
  String settingsDataWarnings(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'देखने लायक $count चीज़ें',
      one: 'देखने लायक $count चीज़ें',
    );
    return '$_temp0';
  }

  @override
  String get settingsDataDone => 'हो गया';

  @override
  String get settingsDataHistoryDeleted => 'ट्रेनिंग हिस्ट्री हटा दी गई';

  @override
  String get settingsDataEverythingDeleted => 'सारा डेटा हटा दिया गया';

  @override
  String get settingsDataDeleteFailed => 'हटाया नहीं जा सका। कुछ नहीं बदला।';

  @override
  String get settingsDataDeleteHistoryTitle => 'ट्रेनिंग हिस्ट्री हटाएँ?';

  @override
  String get settingsDataDeleteHistoryBody =>
      'हर वर्कआउट और लॉग किया सेट हमेशा के लिए हट जाएगा। आपके प्रोग्राम, एक्सरसाइज़, नोट और सेटिंग बने रहेंगे।';

  @override
  String get settingsDataDeleteEverythingTitle => 'सब कुछ हटाएँ?';

  @override
  String get settingsDataDeleteEverythingBody =>
      'प्रोग्राम, रूटीन, एक्सरसाइज़, वर्कआउट, नोट, जिम, शरीर का वज़न, माप, प्रोग्रेस फ़ोटो और वेलनेस डेटा हमेशा के लिए हट जाएँगे। सिर्फ़ आपकी सेटिंग रहेंगी। अगर बाद में ज़रूरत हो सकती है, तो पहले बैकअप एक्सपोर्ट करें; फ़ोटो उसमें नहीं होतीं।';

  @override
  String get settingsDataConfirmWord => 'DELETE';

  @override
  String settingsDataConfirmPrompt(String word) {
    return 'पुष्टि के लिए $word टाइप करें';
  }

  @override
  String get settingsDataConfirmCancel => 'रद्द करें';

  @override
  String get settingsDataConfirmDelete => 'हमेशा के लिए हटाएँ';

  @override
  String get settingsAccountTitle => 'साइन इन और सिंक';

  @override
  String get settingsAccountBody =>
      'साइन इन करें ताकि आपकी ट्रेनिंग सुरक्षित और हर डिवाइस पर एक जैसी रहे। अकाउंट के बिना सब कुछ इसी फ़ोन में रहता है।';

  @override
  String get settingsAccountApple => 'Apple से साइन इन करें';

  @override
  String get settingsAccountGoogle => 'Google से साइन इन करें';

  @override
  String get settingsAccountEmail => 'ईमेल से साइन इन करें';

  @override
  String get accountTermsNote =>
      'साइन इन करके आप इस्तेमाल की शर्तें मानते हैं। क्या रखा जाता है और उसे कैसे हटाएँ, यह प्राइवेसी पॉलिसी में लिखा है।';

  @override
  String accountTermsNoteOther(String name) {
    return 'साइन इन करके आप इस्तेमाल की शर्तें मानते हैं। $name को कोई और चलाता है, इसलिए उनसे पूछें कि वे आपके डेटा के साथ क्या करते हैं।';
  }

  @override
  String get accountSignedIn => 'साइन इन है';

  @override
  String get accountSyncNow => 'अभी सिंक करें';

  @override
  String get accountSyncing => 'सिंक हो रहा है…';

  @override
  String accountLastSynced(String time) {
    return 'पिछला सिंक $time';
  }

  @override
  String get accountNeverSynced => 'अभी तक सिंक नहीं हुआ';

  @override
  String get accountSyncOffline =>
      'कनेक्शन नहीं है। बदलाव इसी फ़ोन में रुके हैं और बाद में भेजे जाएँगे।';

  @override
  String get accountSyncSignedOut =>
      'सेशन खत्म हो गया। सिंक जारी रखने के लिए फिर साइन इन करें।';

  @override
  String get accountSyncServer =>
      'सर्वर ने बदलाव नहीं लिए। वे इसी फ़ोन में हैं; बाद में फिर कोशिश करें।';

  @override
  String get accountSignOut => 'साइन आउट करें';

  @override
  String get accountSignOutTitle => 'साइन आउट करें?';

  @override
  String get accountSignOutBody =>
      'आपका डेटा इस फ़ोन में रहेगा। साइन आउट रहते हुए किए बदलाव अगली बार साइन इन करने पर भेजे जाएँगे।';

  @override
  String get accountDelete => 'अकाउंट हटाएँ';

  @override
  String get accountDeleteTitle => 'अपना अकाउंट हटाएँ?';

  @override
  String get accountDeleteBody =>
      'आपका अकाउंट और उससे सिंक हुआ सब कुछ सर्वर से हमेशा के लिए हट जाएगा। जो इस फ़ोन में है वह यहीं रहेगा।';

  @override
  String get accountDeleteDone => 'अकाउंट हटा दिया गया';

  @override
  String get accountSignInStaysTitle => 'आपका डेटा हट गया, पर साइन इन नहीं';

  @override
  String accountSignInStaysOurs(String email) {
    return 'आपके अकाउंट का सब कुछ हट गया है। आपके ईमेल पते वाला साइन इन नहीं हटाया जा सका। $email पर लिखें और हम उसे हटा देंगे।';
  }

  @override
  String get accountSignInStaysOther =>
      'आपके अकाउंट का सब कुछ हट गया है। आपके ईमेल पते वाला साइन इन नहीं हटाया जा सका। इस सर्वर को चलाने वाले से उसे हटाने को कहें।';

  @override
  String get accountDeleteFailed =>
      'अकाउंट नहीं हटाया जा सका। ऑनलाइन होने पर फिर कोशिश करें।';

  @override
  String get accountEmailHint => 'ईमेल';

  @override
  String get accountEmailSend => 'कोड भेजें';

  @override
  String accountEmailSent(String email) {
    return 'हमने $email पर कोड भेजा है। उसे यहाँ डालें, या इसी फ़ोन पर ईमेल का लिंक खोलें।';
  }

  @override
  String get accountCodeHint => 'ईमेल वाला कोड';

  @override
  String get accountCodeVerify => 'साइन इन करें';

  @override
  String get accountSignInWrongCode =>
      'यह कोड काम नहीं किया। इसे जाँचें या नया माँगें।';

  @override
  String get accountSignInOffline =>
      'कनेक्शन नहीं है। ऑनलाइन होने पर फिर कोशिश करें।';

  @override
  String get accountSignInFailed => 'साइन इन नहीं हुआ। फिर कोशिश करें।';

  @override
  String get accountSwitchTitle => 'इस फ़ोन में दूसरे अकाउंट का डेटा है';

  @override
  String get accountSwitchBody =>
      'इस फ़ोन की ट्रेनिंग उस अकाउंट की है जो पहले साइन इन था, और वह इसमें नहीं मिलाई जाती। रखना हो तो पहले बैकअप लें, फिर इसे इस अकाउंट के डेटा से बदलें।';

  @override
  String get accountSwitchBackup => 'पहले बैकअप लें';

  @override
  String get accountSwitchReplace => 'इस अकाउंट के डेटा से बदलें';

  @override
  String get accountSwitchCancel => 'फिर साइन आउट करें';

  @override
  String get settingsAboutVersion => 'वर्ज़न';

  @override
  String settingsAboutVersionValue(String version, String build) {
    return '$version ($build)';
  }

  @override
  String get settingsAboutPrivacy => 'प्राइवेसी पॉलिसी';

  @override
  String get settingsAboutTerms => 'इस्तेमाल की शर्तें';

  @override
  String get settingsAboutSupport => 'सहायता';

  @override
  String get settingsAboutHealth => 'यह मेडिकल डिवाइस नहीं है';

  @override
  String get settingsAboutHealthHint =>
      'रेडीनेस, रिकवरी और बायोलॉजिकल उम्र अनुमान हैं। ट्रेनिंग शुरू करने से पहले, या कहीं दर्द हो तो डॉक्टर से पूछें।';

  @override
  String get settingsAboutLicences => 'लाइसेंस';

  @override
  String get settingsAboutLicencesHint => 'इस ऐप का ओपन सोर्स सॉफ़्टवेयर।';

  @override
  String get mediaPlay => 'एनिमेशन चलाएँ';

  @override
  String get mediaPause => 'एनिमेशन रोकें';

  @override
  String get mediaShow => 'मूवमेंट दिखाएँ';

  @override
  String get mediaWrongPicture => 'गलत तस्वीर?';

  @override
  String get mediaPictureChoose => 'सही एक्सरसाइज़ चुनें';

  @override
  String get mediaPictureNone => 'कोई तस्वीर न दिखाएँ';

  @override
  String get tabToday => 'आज';

  @override
  String get tabWorkouts => 'वर्कआउट';

  @override
  String get quickEmpty => 'खाली';

  @override
  String get quickSmart => 'स्मार्ट';

  @override
  String get quickCardio => 'कार्डियो';

  @override
  String get quickEmptyCaption => 'करते-करते जोड़ें';

  @override
  String quickSmartCaption(String what, int minutes) {
    return '$what · $minutes मिनट';
  }

  @override
  String get wkProgramTitle => 'प्रोग्राम';

  @override
  String get wkAllPrograms => 'सभी प्रोग्राम';

  @override
  String planWeek(String unit, int week) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'साइकल',
      'other': 'हफ़्ता',
    });
    return '$_temp0 $week';
  }

  @override
  String wkWeekOf(String unit, int week, int weeks) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'साइकल',
      'other': 'हफ़्ता',
    });
    return '$weeks में से $_temp0 $week';
  }

  @override
  String wkDaysAWeek(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'हफ़्ते में $count दिन',
      one: 'हफ़्ते में $count दिन',
    );
    return '$_temp0';
  }

  @override
  String wkCycleDone(String unit) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'दौर पूरा',
      'other': 'साइकल पूरी',
    });
    return '$_temp0';
  }

  @override
  String get wkDayToday => 'आज';

  @override
  String get wkDayUpNext => 'अगला';

  @override
  String get wkOpenProgram => 'प्रोग्राम खोलें';

  @override
  String get wkNoProgramTitle => 'प्रोग्राम से ट्रेन करें';

  @override
  String get wkNoProgramBody =>
      'प्रोग्राम आपके हफ़्ते तय करता है: कौन से दिन, कौन सी एक्सरसाइज़ और कितनी मेहनत। फिर “आज” आपको हर दिन दिखाता है।';

  @override
  String get wkRoutinesTitle => 'मेरे रूटीन';

  @override
  String wkSeeAll(int count) {
    return 'सभी $count देखें';
  }

  @override
  String wkFolderLine(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'फ़ोल्डर · $count रूटीन',
      one: 'फ़ोल्डर · $count रूटीन',
    );
    return '$_temp0';
  }

  @override
  String get wkNoRoutinesLine =>
      'आपके अपने वर्कआउट, किसी भी दिन शुरू करने के लिए।';

  @override
  String get wkPlansTitle => 'किसी प्लान से शुरू करें';

  @override
  String get wkReadyMade => 'तैयार प्लान';

  @override
  String get wkReadyMadeSub =>
      'प्रोग्राम और रूटीन, जोड़ें और अपने हिसाब से बदलें';

  @override
  String get wkImport => 'इम्पोर्ट करें';

  @override
  String get wkImportSub => 'प्लान फ़ाइल, प्रोग्राम या आपकी हिस्ट्री';

  @override
  String get wkNewProgramSub => 'आपके अपने हफ़्ते और दिन, शुरू से बनाए हुए';

  @override
  String get wkImportPlanFile => 'प्लान फ़ाइल';

  @override
  String get wkImportPlanFileSub => 'किसी के शेयर किए रूटीन या प्रोग्राम';

  @override
  String get wkImportProgram => 'प्रोग्राम या SoreToday एक्सपोर्ट';

  @override
  String get wkImportProgramSub => 'प्रोग्राम फ़ाइल, या पुराने ऐप का सब कुछ';

  @override
  String get wkImportHistory => 'दूसरे ऐप की हिस्ट्री';

  @override
  String get wkImportHistorySub => 'Hevy, Strong, FitNotes या Fitbod';

  @override
  String get wkSearch => 'खोजें';

  @override
  String get wkSearchHint => 'रूटीन और प्रोग्राम';

  @override
  String wkSearchNothing(String query) {
    return '“$query” से कुछ मेल नहीं खाता';
  }

  @override
  String get wkActiveProgram => 'अभी चल रहा है';

  @override
  String get progressEmptyTitle => 'आपकी प्रोग्रेस यहाँ दिखेगी';

  @override
  String get progressEmptyBody =>
      'ट्रेनिंग के साथ चार्ट, रिकॉर्ड, मसल वॉल्यूम और रिकवरी भरते जाएँगे। अपना वज़न और माप ऊपर कभी भी लॉग करें।';

  @override
  String get progressEmptyAction => 'अपना पहला वर्कआउट शुरू करें';

  @override
  String gymChipToday(String name) {
    return '$name · आज';
  }

  @override
  String get gymTodayTitle => 'आज ट्रेनिंग कहाँ है?';

  @override
  String get gymTodayYours => 'आपके जिम';

  @override
  String get gymTodayTravelling => 'आज सफ़र में';

  @override
  String gymUsualName(String name) {
    return '$name (आम तौर पर)';
  }

  @override
  String gymMakeUsual(String name) {
    return '$name को अपना आम जिम बनाएँ';
  }

  @override
  String get gymTravelHotel => 'होटल जिम';

  @override
  String get gymTravelOutdoors => 'पार्क या आउटडोर';

  @override
  String get gymTravelBodyweight => 'कोई इक्विपमेंट नहीं';

  @override
  String smartTodayMinutes(int minutes) {
    return '~$minutes मिनट';
  }

  @override
  String get smartTodaySetProfile => 'बेहतर सुझाव के लिए अपना लक्ष्य तय करें';

  @override
  String get smartTodayAdjust => 'बदलें';

  @override
  String get todayPickDay => 'दूसरा दिन चुनें';

  @override
  String todayPickDayTitle(String unit, int week) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'साइकल',
      'other': 'हफ़्ता',
    });
    return '$_temp0 $week: दिन चुनें';
  }

  @override
  String todayPickDayOption(String day, String status) {
    return '$day · $status';
  }

  @override
  String get todayModeProgram => 'प्रोग्राम';

  @override
  String get todayModeRoutine => 'रूटीन';

  @override
  String get todayModeSmart => 'स्मार्ट';

  @override
  String get todayNoProgramBody =>
      'प्रोग्राम आपके हफ़्ते तय करता है: कौन से दिन, कौन सी एक्सरसाइज़ और कितनी मेहनत। तैयार प्रोग्राम चुनें, या अपने रूटीन या स्मार्ट वर्कआउट से ट्रेन करें।';

  @override
  String get todayEmptyWorkoutHint =>
      'खाली वर्कआउट बिना एक्सरसाइज़ के शुरू होता है: करते-करते जोड़ें।';

  @override
  String get glanceStrength => 'ताकत';

  @override
  String glanceOf(int done, int total) {
    return '$done/$total';
  }

  @override
  String glanceDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'दिन',
      one: 'दिन',
    );
    return '$_temp0';
  }

  @override
  String get glanceMinutes => 'मिनट';

  @override
  String get glanceRecovery => 'रिकवरी';

  @override
  String get glanceFresh => 'रिकवर';

  @override
  String get glanceAllReady => 'सभी मसल्स तैयार';

  @override
  String get glanceResting => 'अभी रिकवर हो रही हैं';

  @override
  String get tabProgress => 'प्रोग्रेस';

  @override
  String get tabProfile => 'प्रोफ़ाइल';

  @override
  String get workoutsHistory => 'हिस्ट्री';

  @override
  String get exLinkLibrary => 'लाइब्रेरी की एक्सरसाइज़ से जोड़ें';

  @override
  String get exLinkedLibrary => 'लाइब्रेरी की एक्सरसाइज़';

  @override
  String get exUnlinkLibrary => 'लिंक हटाएँ';

  @override
  String get exLinkPickLibrary => 'लाइब्रेरी से एक्सरसाइज़ चुनें';

  @override
  String get exHistoryAllWorkouts => 'सभी वर्कआउट';

  @override
  String get exHistoryOutsidePrograms => 'प्रोग्राम से बाहर';

  @override
  String get exHistoryAllWeeks => 'सभी हफ़्ते';

  @override
  String get exHistoryFilterTitle => 'कौन से वर्कआउट दिखाएँ';

  @override
  String get exHistoryWeekTitle => 'हफ़्ता';

  @override
  String exHistoryWeek(int week) {
    return 'हफ़्ता $week';
  }

  @override
  String get libMuscleNeck => 'गर्दन';

  @override
  String get libMuscleFrontDelts => 'फ़्रंट डेल्ट्स';

  @override
  String get libMuscleObliques => 'ऑब्लिक्स';

  @override
  String get libMuscleSerratus => 'सेराटस';

  @override
  String get libMuscleAbductors => 'एबडक्टर्स';

  @override
  String get libMuscleHipFlexors => 'हिप फ़्लेक्सर्स';

  @override
  String get libRegionChest => 'चेस्ट';

  @override
  String get libRegionBack => 'बैक';

  @override
  String get libRegionShoulders => 'शोल्डर';

  @override
  String get libRegionArms => 'आर्म्स';

  @override
  String get libRegionCore => 'कोर';

  @override
  String get libRegionLegs => 'लेग्स';

  @override
  String get libRegionCardio => 'कार्डियो';

  @override
  String get libRegionOther => 'अन्य';

  @override
  String get libEqBodyweight => 'बॉडीवेट';

  @override
  String get libEqBarbell => 'बारबेल';

  @override
  String get libEqDumbbell => 'डम्बल';

  @override
  String get libEqKettlebell => 'केटलबेल';

  @override
  String get libEqEzBar => 'EZ बार';

  @override
  String get libEqTrapBar => 'ट्रैप बार';

  @override
  String get libEqCable => 'केबल';

  @override
  String get libEqMachine => 'मशीन';

  @override
  String get libEqSmithMachine => 'स्मिथ मशीन';

  @override
  String get libEqSledMachine => 'लेग प्रेस / हैक स्लेड';

  @override
  String get libEqBand => 'रेज़िस्टेंस बैंड';

  @override
  String get libEqPullUpBar => 'पुल-अप बार';

  @override
  String get libEqDipStation => 'डिप बार';

  @override
  String get libEqBench => 'बेंच';

  @override
  String get libEqAddedWeight => 'अतिरिक्त वज़न';

  @override
  String get libEqStabilityBall => 'स्टेबिलिटी बॉल';

  @override
  String get libEqMedicineBall => 'मेडिसिन बॉल';

  @override
  String get libEqBosu => 'बोसु';

  @override
  String get libEqFoamRoller => 'फ़ोम रोलर';

  @override
  String get libEqAbWheel => 'एब व्हील';

  @override
  String get libEqRope => 'रस्सी';

  @override
  String get libEqCardioMachine => 'कार्डियो मशीन';

  @override
  String get libEqOther => 'अन्य';

  @override
  String get libSourceAll => 'सभी';

  @override
  String get libSourceUsed => 'की हुई';

  @override
  String get libSourceMine => 'मेरी';

  @override
  String get libSourceLibrary => 'लाइब्रेरी';

  @override
  String get libFilterMuscle => 'मसल';

  @override
  String get libFilterEquipment => 'इक्विपमेंट';

  @override
  String get libFilterAllMuscles => 'सभी मसल्स';

  @override
  String get libFilterAnyEquipment => 'सभी इक्विपमेंट';

  @override
  String get libFilterClear => 'साफ़ करें';

  @override
  String get libNoMuscle => 'कोई नहीं';

  @override
  String get libFieldSecondary => 'इन पर भी असर';

  @override
  String get libChoose => 'चुनें';

  @override
  String get libDone => 'हो गया';

  @override
  String get libSteps => 'कैसे करें';

  @override
  String get libNoVideo => 'अभी कोई वीडियो नहीं';

  @override
  String get libAddVideo => 'वीडियो लिंक जोड़ें';

  @override
  String get libVideoLink => 'वीडियो लिंक';

  @override
  String get libVideoSheetBody =>
      'YouTube लिंक पेस्ट करें और एक्सरसाइज़ को उसका प्रीव्यू मिल जाएगा।';

  @override
  String get libVideoHint => 'https://youtu.be/…';

  @override
  String get libVideoRemove => 'लिंक हटाएँ';

  @override
  String get libPickerTitle => 'एक्सरसाइज़ चुनें';

  @override
  String get libPickerRecent => 'हाल की';

  @override
  String get libPickerOther => 'दूसरी एक्सरसाइज़';

  @override
  String get libPickerDetails => 'एक्सरसाइज़ की जानकारी';

  @override
  String libShowResults(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count एक्सरसाइज़ दिखाएँ',
      one: '$count एक्सरसाइज़ दिखाएँ',
      zero: 'कोई एक्सरसाइज़ नहीं',
    );
    return '$_temp0';
  }

  @override
  String libFilterMuscleCount(int count) {
    return '$count मसल्स';
  }

  @override
  String libFilterEquipmentCount(int count) {
    return 'इक्विपमेंट · $count';
  }

  @override
  String libStepCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count स्टेप',
      one: '$count स्टेप',
    );
    return '$_temp0';
  }

  @override
  String libPickerCreate(String name) {
    return '“$name” बनाएँ';
  }

  @override
  String get actionSave => 'सेव करें';

  @override
  String get actionDelete => 'हटाएँ';

  @override
  String get statRecord => 'पर्सनल रिकॉर्ड';

  @override
  String statMinutes(int minutes) {
    return '$minutes मिनट';
  }

  @override
  String statHoursMinutes(int hours, String minutes) {
    return '$hours घं॰ $minutes मि॰';
  }

  @override
  String statReps(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count रेप',
      one: '$count रेप',
    );
    return '$_temp0';
  }

  @override
  String statWorkouts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count वर्कआउट',
      one: '$count वर्कआउट',
    );
    return '$_temp0';
  }

  @override
  String get statToday => 'आज';

  @override
  String get statYesterday => 'बीता कल';

  @override
  String statDaysAgo(int days) {
    return '$days दिन पहले';
  }

  @override
  String statCycleWeek(int cycle, int week) {
    return 'साइकल $cycle · हफ़्ता $week';
  }

  @override
  String get muscleChest => 'चेस्ट';

  @override
  String get muscleBack => 'बैक';

  @override
  String get muscleLats => 'लैट्स';

  @override
  String get muscleMidBack => 'मिड बैक';

  @override
  String get muscleLowerBack => 'लोअर बैक';

  @override
  String get muscleTraps => 'ट्रैप्स';

  @override
  String get muscleShoulders => 'शोल्डर';

  @override
  String get muscleSideDelts => 'साइड डेल्ट्स';

  @override
  String get muscleRearDelts => 'रियर डेल्ट्स';

  @override
  String get muscleBiceps => 'बाइसेप्स';

  @override
  String get muscleTriceps => 'ट्राइसेप्स';

  @override
  String get muscleForearms => 'फ़ोरआर्म्स';

  @override
  String get muscleAbs => 'एब्स';

  @override
  String get muscleGlutes => 'ग्लूट्स';

  @override
  String get muscleQuads => 'क्वाड्स';

  @override
  String get muscleHamstrings => 'हैमस्ट्रिंग्स';

  @override
  String get muscleAdductors => 'एडक्टर्स';

  @override
  String get muscleCalves => 'काव्स';

  @override
  String get muscleLegs => 'लेग्स';

  @override
  String get muscleFullBody => 'फ़ुल बॉडी';

  @override
  String get muscleCardio => 'कार्डियो';

  @override
  String get muscleWeakPoint => 'कमज़ोर हिस्सा';

  @override
  String get muscleOther => 'अन्य';

  @override
  String get exSearchHint => 'एक्सरसाइज़ खोजें';

  @override
  String get exFilterUsed => 'मेरी की हुई';

  @override
  String get exGroupAlphabet => 'नाम के क्रम से';

  @override
  String get exGroupMuscle => 'मसल';

  @override
  String exCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count एक्सरसाइज़',
      one: '$count एक्सरसाइज़',
    );
    return '$_temp0';
  }

  @override
  String get exNeverDone => 'अभी तक नहीं की';

  @override
  String get exOwn => 'अपनी';

  @override
  String get exArchived => 'हटाई गई';

  @override
  String get exAdd => 'नई एक्सरसाइज़';

  @override
  String get exEdit => 'एक्सरसाइज़ बदलें';

  @override
  String get exDelete => 'एक्सरसाइज़ हटाएँ';

  @override
  String get exFieldName => 'नाम';

  @override
  String get exFieldNameHint => 'जैसे: केबल Y रेज़';

  @override
  String get exFieldMuscle => 'मसल ग्रुप';

  @override
  String get exFieldPhoto => 'फ़ोटो';

  @override
  String get exPhotoChange => 'बदलें';

  @override
  String get exPhotoRemove => 'हटाएँ';

  @override
  String get exPhotoNotSaved =>
      'एक्सरसाइज़ सेव हुई, पर उसकी फ़ोटो नहीं। फ़ोटो फिर जोड़कर देखें।';

  @override
  String get exPhotoShow => 'फ़ोटो दिखाएँ';

  @override
  String get exPhotoPrivacy =>
      'इसी फ़ोन में रहती है। यह सिंक नहीं होती और इस ऐप के बैकअप और एक्सपोर्ट में भी नहीं जाती।';

  @override
  String get exFieldVideo => 'वीडियो लिंक';

  @override
  String get exFieldVideoHint => 'YouTube लिंक (वैकल्पिक)';

  @override
  String get exFieldMeasure => 'मापने का तरीका';

  @override
  String get exMeasureWeight => 'वज़न × रेप';

  @override
  String get exMeasureTime => 'समय';

  @override
  String get exMeasureText => 'टेक्स्ट';

  @override
  String get exMeasureWeightHelp => 'वज़न और रेप।';

  @override
  String get exMeasureTimeHelp => 'रेप की जगह सेकंड, जैसे प्लैंक।';

  @override
  String get exMeasureTextHelp => 'वज़न की जगह शब्द, जैसे बैंड का रंग।';

  @override
  String get exMeasureChoice => 'सूची';

  @override
  String get exMeasureChoiceHelp =>
      'हर सेट का लोड अपनी सूची से चुनें, जैसे बैंड के रंग। रेप संख्या में ही रहते हैं।';

  @override
  String get choiceValues => 'मान, क्रम से';

  @override
  String get choiceLaterIs => 'सूची में नीचे जाने पर';

  @override
  String get choiceHarder => 'मुश्किल';

  @override
  String get choiceEasier => 'आसान';

  @override
  String get choiceAdd => 'मान जोड़ें';

  @override
  String get choiceNewHint => 'नया मान, जैसे हरा';

  @override
  String get choiceLabelHint => 'नाम';

  @override
  String choiceRemove(String label) {
    return '$label हटाएँ';
  }

  @override
  String choiceColour(String label) {
    return '$label का रंग';
  }

  @override
  String get choiceNoColour => 'कोई रंग नहीं';

  @override
  String get choiceEmpty => 'जिनमें से चुनना है वे मान क्रम से जोड़ें।';

  @override
  String get choiceUseSaved => 'सेव की हुई सूची लें';

  @override
  String get choiceSave => 'सूची सेव करें';

  @override
  String get choiceSaveTitle => 'यह सूची सेव करें';

  @override
  String get choiceSaveBody =>
      'सेव की हुई सूचियाँ किसी भी प्लान में काम आती हैं। हर प्लान की अपनी कॉपी रहती है।';

  @override
  String get choiceSaveName => 'सूची का नाम';

  @override
  String choiceSaved(String name) {
    return '$name नाम से सेव हुई';
  }

  @override
  String get choiceBuiltIn => 'ऐप की सूचियाँ';

  @override
  String get choiceYourLists => 'आपकी सूचियाँ';

  @override
  String get choiceResistanceBands => 'रेज़िस्टेंस बैंड (रंग)';

  @override
  String get choiceAssistanceBands => 'असिस्टेंस बैंड (रंग)';

  @override
  String choiceListSummary(int count, String direction) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count मान · $direction',
      one: '$count मान · $direction',
    );
    return '$_temp0';
  }

  @override
  String get choiceHarderDown => 'नीचे जाने पर मुश्किल';

  @override
  String get choiceEasierDown => 'नीचे जाने पर आसान';

  @override
  String choiceDeleteSaved(String name) {
    return '$name हटाएँ';
  }

  @override
  String get choicePick => 'मान चुनें';

  @override
  String get choiceNoList =>
      'इस एक्सरसाइज़ की अभी कोई सूची नहीं। प्लान में मान जोड़ें।';

  @override
  String get choiceClear => 'साफ़ करें';

  @override
  String choiceTip(int reps, String from, String value) {
    return 'पिछली बार $from पर $reps रेप: $value आज़माएँ';
  }

  @override
  String get choiceRecordHardest => 'सबसे मुश्किल मान';

  @override
  String get choiceRecordMostReps => 'हर मान पर सबसे ज़्यादा रेप';

  @override
  String get choiceProgressHint =>
      'हर वर्कआउट का सबसे मुश्किल मान; ऊपर यानी ज़्यादा मुश्किल।';

  @override
  String choiceRepsAt(int reps) {
    return '$reps रेप';
  }

  @override
  String get exNameRequired => 'एक्सरसाइज़ को एक नाम दें';

  @override
  String get exVideoInvalid => 'यह लिंक जैसा नहीं लगता';

  @override
  String exDeleteTitle(String name) {
    return '$name हटाएँ?';
  }

  @override
  String get exDeleteBody =>
      'यह एक्सरसाइज़ सूची से हट जाएगी। जिन वर्कआउट में यह की गई थी वे वैसे ही रहेंगे।';

  @override
  String get exEmptyTitle => 'अभी कोई एक्सरसाइज़ नहीं';

  @override
  String get exEmptyBody =>
      'प्रोग्राम इम्पोर्ट करें या अपनी एक्सरसाइज़ जोड़ें।';

  @override
  String get exNoMatchTitle => 'कुछ नहीं मिला';

  @override
  String get exNoMatchBody => 'दूसरा नाम आज़माएँ या फ़िल्टर हटाएँ।';

  @override
  String get exClearFilters => 'फ़िल्टर हटाएँ';

  @override
  String get exWatchVideo => 'वीडियो देखें';

  @override
  String get exOpenVideo => 'वीडियो खोलें';

  @override
  String get exCoachNote => 'प्रोग्राम से';

  @override
  String get exAlternatives => 'विकल्प';

  @override
  String get exNotes => 'मेरे नोट';

  @override
  String get exAddNote => 'नोट जोड़ें';

  @override
  String get exEditNote => 'नोट बदलें';

  @override
  String get exNoteHint => 'सीट की ऊँचाई, ग्रिप, किस पर ध्यान दें…';

  @override
  String get exNoNotes =>
      'मशीन की सेटिंग, ग्रिप और अगली बार के लिए ध्यान रखने वाली बातें यहाँ लिखें।';

  @override
  String get exNoteEdited => 'बदला गया';

  @override
  String get exDeleteNote => 'नोट हटाएँ';

  @override
  String exShowAllNotes(int count) {
    return 'सभी दिखाएँ ($count)';
  }

  @override
  String get exShowLess => 'कम दिखाएँ';

  @override
  String get exRecords => 'रिकॉर्ड';

  @override
  String get exRecordWeight => 'सबसे भारी';

  @override
  String get exRecordOneRm => 'अनु॰ 1RM';

  @override
  String get exRecordReps => 'सबसे ज़्यादा रेप';

  @override
  String get exRecordVolume => 'बेस्ट वॉल्यूम';

  @override
  String get exProgress => 'प्रोग्रेस';

  @override
  String get exChartOneRm => 'अनु॰ 1RM';

  @override
  String get exChartTopSet => 'टॉप सेट';

  @override
  String get exChartVolume => 'वॉल्यूम';

  @override
  String get exChartNeedsData => 'इसे एक बार और करें, फिर यहाँ ट्रेंड दिखेगा।';

  @override
  String get exChartNoData => 'अभी कोई वज़न लॉग नहीं।';

  @override
  String get exHistory => 'हिस्ट्री';

  @override
  String get exNoHistoryTitle => 'अभी तक नहीं की';

  @override
  String get exNoHistoryBody => 'यह एक्सरसाइज़ लॉग करने पर हर सेट यहाँ दिखेगा।';

  @override
  String get histViewWorkouts => 'वर्कआउट';

  @override
  String get histViewCalendar => 'कैलेंडर';

  @override
  String get histViewProgress => 'प्रोग्रेस';

  @override
  String get histThisWeek => 'इस हफ़्ते';

  @override
  String get histThisMonth => 'इस महीने';

  @override
  String get histTotal => 'कुल';

  @override
  String histRecords(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count रिकॉर्ड',
      one: '$count रिकॉर्ड',
    );
    return '$_temp0';
  }

  @override
  String get histUnfinished => 'पूरा नहीं हुआ';

  @override
  String get histEmptyTitle => 'अभी कोई वर्कआउट नहीं';

  @override
  String get histEmptyBody =>
      'पूरा किया हर वर्कआउट यहाँ दिखेगा, अपने सेट, रिकॉर्ड और समय के साथ आपकी प्रोग्रेस सहित।';

  @override
  String get histEmptyImport => 'पुराने वर्कआउट इम्पोर्ट करें';

  @override
  String get histNoWorkoutThatDay => 'इस दिन कोई वर्कआउट नहीं।';

  @override
  String get histPrevMonth => 'पिछला महीना';

  @override
  String get histNextMonth => 'अगला महीना';

  @override
  String get histTrainingDays => 'ट्रेनिंग के दिन';

  @override
  String get histPerWeek => 'हफ़्ते में दिन';

  @override
  String get histStreak => 'लगातार हफ़्ते';

  @override
  String get histExercisesTrained => 'एक्सरसाइज़';

  @override
  String get histWeeklyVolume => 'हफ़्ते का वॉल्यूम';

  @override
  String get histWeeklyVolumeSub => 'वज़न × रेप, पिछले 12 हफ़्ते';

  @override
  String get histConsistency => 'नियमितता';

  @override
  String get histConsistencySub => 'हर हफ़्ते ट्रेनिंग के दिन';

  @override
  String histDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count दिन',
      one: '$count दिन',
    );
    return '$_temp0';
  }

  @override
  String get histMuscleSets => 'हर मसल ग्रुप के सेट';

  @override
  String get histRangeThisWeek => 'इस हफ़्ते';

  @override
  String get histRangeLastWeek => 'पिछला हफ़्ता';

  @override
  String get histRangeFourWeeks => '4 हफ़्ते';

  @override
  String get histMuscleFourWeeksSub => 'पिछले चार हफ़्तों का साप्ताहिक औसत';

  @override
  String get histMuscleNone => 'इस अवधि में कोई सेट नहीं।';

  @override
  String get actTitle => 'एक्टिविटी';

  @override
  String get actWorkouts => 'वर्कआउट';

  @override
  String get actPerWeek => 'हर हफ़्ते';

  @override
  String get actCurrentRun => 'मौजूदा सिलसिला';

  @override
  String get actLongestRun => 'सबसे लंबा सिलसिला';

  @override
  String actWeeks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'हफ़्ते लगातार',
      one: 'हफ़्ता लगातार',
    );
    return '$_temp0';
  }

  @override
  String get actYearEmpty => 'इस साल कोई वर्कआउट नहीं।';

  @override
  String get actTapDay => 'मैप में किसी दिन पर टैप करके उसके वर्कआउट देखें।';

  @override
  String actDaySets(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count वर्किंग सेट',
      one: '$count वर्किंग सेट',
    );
    return '$_temp0';
  }

  @override
  String get actOlderYear => 'पिछला साल';

  @override
  String get actNewerYear => 'अगला साल';

  @override
  String get actLegendHint => 'रंग की गहराई: वर्किंग सेट';

  @override
  String get actLegendFewer => 'कम';

  @override
  String get actLegendMore => 'ज़्यादा';

  @override
  String actCardYear(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'इस साल $count वर्कआउट',
      one: 'इस साल $count वर्कआउट',
    );
    return '$_temp0';
  }

  @override
  String actCardRun(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count हफ़्ते लगातार',
      one: '$count हफ़्ता लगातार',
      zero: 'अभी कोई सिलसिला नहीं',
    );
    return '$_temp0';
  }

  @override
  String get volTitle => 'मसल वॉल्यूम';

  @override
  String get volRangeCustom => 'कस्टम';

  @override
  String get volAveragePerWeek => 'हर हफ़्ते का औसत';

  @override
  String get volMuscles => 'मसल्स';

  @override
  String get volSetsPerWeek => 'हफ़्ते के सेट · पहले के मुकाबले';

  @override
  String get volRangeHint =>
      'हल्की पट्टी हफ़्ते में 10–20 सेट दिखाती है, जहाँ मसल बढ़ाना चाहने वाले कई लोग रहते हैं। यह गाइड है, फ़ैसला नहीं: आपके लिए क्या सही है, यह आपकी ट्रेनिंग पर निर्भर है।';

  @override
  String get volNotTrained => 'इस अवधि में ट्रेन नहीं हुई';

  @override
  String get volHowTitle => 'सेट कैसे गिने जाते हैं';

  @override
  String get volHowBody =>
      'वर्किंग सेट एक्सरसाइज़ की मुख्य मसल्स के लिए एक सेट और मदद करने वाली मसल्स के लिए आधा सेट गिना जाता है। ड्रॉप सेट और पिछले सेट को आगे बढ़ाने वाले दूसरे सेट आधे गिने जाते हैं; वॉर्म-अप नहीं गिने जाते। फ़ेलियर तक किया सेट भी बाकी जैसा ही गिना जाता है।';

  @override
  String get volLegendUnit => 'सेट/हफ़्ता';

  @override
  String volSourcesTotal(String sets) {
    return 'इस अवधि में $sets सेट';
  }

  @override
  String get volSourcesNone =>
      'इस अवधि में किसी एक्सरसाइज़ ने यह मसल ट्रेन नहीं की।';

  @override
  String get volSourcesExercises => 'एक्सरसाइज़';

  @override
  String get volSourcesWorkouts => 'वर्कआउट';

  @override
  String volSets(String sets) {
    return '$sets सेट';
  }

  @override
  String get volCardNone => 'इस हफ़्ते अभी कोई सेट नहीं।';

  @override
  String volCardTop(String muscles) {
    return 'इस हफ़्ते: $muscles';
  }

  @override
  String get histDuration => 'अवधि';

  @override
  String get histSetsLabel => 'सेट';

  @override
  String get histVolume => 'वॉल्यूम';

  @override
  String get histRecordsLabel => 'रिकॉर्ड';

  @override
  String get histEditWorkout => 'वर्कआउट बदलें';

  @override
  String get histDeleteWorkout => 'वर्कआउट हटाएँ';

  @override
  String get histDeleteTitle => 'यह वर्कआउट हटाएँ?';

  @override
  String histDeleteBody(int sets) {
    return 'इसमें लॉग किए सभी सेट ($sets) भी हट जाएँगे। इसे वापस नहीं लाया जा सकता।';
  }

  @override
  String get histNotFound => 'यह वर्कआउट अब यहाँ नहीं है।';

  @override
  String get histNoteThatDay => 'उस दिन का नोट';

  @override
  String get histWorkoutDeleted => 'वर्कआउट हटा दिया गया';

  @override
  String get tabExercises => 'एक्सरसाइज़';

  @override
  String get effortRir => 'RIR';

  @override
  String get effortRpe => 'RPE';

  @override
  String rpeTarget(String rpe) {
    return 'RPE $rpe';
  }

  @override
  String get editRpeTooltip => 'मेहनत का टारगेट (RPE)';

  @override
  String get editRpeNone => 'कोई RPE नहीं';

  @override
  String get editRpeNoneLong => 'RPE का कोई टारगेट नहीं';

  @override
  String get editRpeFailure => 'RPE 10 · फ़ेलियर तक';

  @override
  String tipDeloadBannerRpe(String rpe) {
    return 'डीलोड · RPE $rpe या कम। आज हल्का रखें।';
  }

  @override
  String get genRpe => 'RPE के टारगेट';

  @override
  String get smartTitle => 'स्मार्ट वर्कआउट';

  @override
  String get smartTodayCard => 'आज क्या ट्रेन करें?';

  @override
  String get smartTodayCardBody =>
      'आपके जिम, लक्ष्य और रिकवरी के हिसाब से सेशन';

  @override
  String get smartChoice => 'आज';

  @override
  String get smartChoiceAuto => 'सुझाया गया';

  @override
  String get smartChoiceMuscles => 'मसल्स चुनें';

  @override
  String get smartMusclesTitle => 'कौन सी मसल्स ट्रेन करनी हैं';

  @override
  String get smartMusclesDone => 'हो गया';

  @override
  String get smartMusclesNone => 'कुछ नहीं चुना';

  @override
  String smartMusclesMore(String names, int count) {
    return '$names +$count';
  }

  @override
  String smartWhyAuto(String day) {
    return '$day का सुझाव: रिकवर हो चुकी मसल्स जिनका इस हफ़्ते सबसे ज़्यादा काम बाकी है';
  }

  @override
  String smartWhySplit(String day) {
    return 'आपका $day का दिन';
  }

  @override
  String get smartWhyMuscles => 'आपकी चुनी हुई मसल्स';

  @override
  String smartTargetShort(int percent, int sets, int target) {
    return '$percent% · $sets/$target सेट';
  }

  @override
  String get smartTargetLegend =>
      '% रिकवर · इस हफ़्ते के वर्किंग सेट, हफ़्ते के टारगेट में से';

  @override
  String smartEstimate(int minutes, int available) {
    return '$available में से करीब $minutes मिनट';
  }

  @override
  String get smartSupersets =>
      'समय में फ़िट करने के लिए लिफ़्ट सुपरसेट में जोड़ी गई हैं';

  @override
  String smartLoad(String weight, String unit) {
    return '$weight $unit';
  }

  @override
  String get smartLoadProgression => 'अगला स्टेप';

  @override
  String get smartLoadMax => 'आपके बेस्ट सेट से';

  @override
  String get smartLoadRelated => 'मिलती-जुलती लिफ़्ट से';

  @override
  String get smartLoadStarter => 'पहली बार, हल्का शुरू करें';

  @override
  String smartFirstNote(String weight) {
    return 'पहली बार: करीब $weight से शुरू करें और ऐसा वज़न ढूँढें जिसमें दो रेप बचे रहें।';
  }

  @override
  String get smartActions => 'एक्सरसाइज़ के विकल्प';

  @override
  String smartSupersetTag(String group) {
    return 'सुपरसेट $group';
  }

  @override
  String get smartActionSets => 'सेट की संख्या बदलें';

  @override
  String get smartActionUp => 'ऊपर ले जाएँ';

  @override
  String get smartActionDown => 'नीचे ले जाएँ';

  @override
  String get smartActionLess => 'कम सुझाएँ';

  @override
  String get smartActionNever => 'फिर न सुझाएँ';

  @override
  String get smartSetsTitle => 'वर्किंग सेट';

  @override
  String get smartAdd => 'एक्सरसाइज़ जोड़ें';

  @override
  String get smartSaveRoutine => 'रूटीन के रूप में सेव करें';

  @override
  String get smartSaved => 'आपके रूटीन में सेव हुआ';

  @override
  String smartLessDone(String name) {
    return '$name अब कम आएगी';
  }

  @override
  String smartNeverDone(String name) {
    return '$name फिर नहीं सुझाई जाएगी';
  }

  @override
  String get smartConditioning => 'कंडीशनिंग';

  @override
  String smartConditioningLine(int minutes) {
    return 'अंत में $minutes मिनट कार्डियो';
  }

  @override
  String get smartCardioWarmUp => 'वॉर्म-अप कार्डियो';

  @override
  String smartCardioWarmUpLine(int minutes) {
    return 'वेट से पहले $minutes मिनट आराम से';
  }

  @override
  String get smartCardioZone2 => 'ज़ोन 2 ब्लॉक';

  @override
  String smartCardioZone2Line(int minutes) {
    return 'अंत में ज़ोन 2 में $minutes मिनट आराम से';
  }

  @override
  String get smartCardioAdd => 'कार्डियो जोड़ें';

  @override
  String get smartCardioChoose => 'इस वर्कआउट का कार्डियो';

  @override
  String get smartCardioAuto => 'आपके लक्ष्य के लिए सुझाया गया';

  @override
  String get smartCardioAutoHint => 'आपके लक्ष्य और समय के हिसाब से चुना गया';

  @override
  String get smartCardioWarmUpHint => 'पहली लिफ़्ट से पहले कुछ आसान मिनट';

  @override
  String get smartCardioFinisherHint =>
      'वेट के बाद छोटा और कड़ा; लेग्स थकी हों तो आसान';

  @override
  String get smartCardioZone2Hint =>
      'एंड्योरेंस और फ़ैट लॉस के लिए 15 से 20 आसान मिनट';

  @override
  String get smartCardioNone => 'कोई कार्डियो नहीं';

  @override
  String get smartAdaptedTitle => 'आज का प्रोग्राम दिन, इस जिम के हिसाब से';

  @override
  String smartAdaptedBody(String day, String program, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$program का $day: वही मसल्स और सेट, $count एक्सरसाइज़ इस जिम में मौजूद चीज़ों से बदली गईं।',
      one:
          '$program का $day: वही मसल्स और सेट, $count एक्सरसाइज़ इस जिम में मौजूद चीज़ों से बदली गईं।',
    );
    return '$_temp0';
  }

  @override
  String smartAdaptedPaused(String day, String program) {
    return '$program का $day: आपका प्रोग्राम रुका हुआ है, इसलिए यह दिन अलग वर्कआउट के रूप में होगा।';
  }

  @override
  String smartAdaptedSwap(String from, String to) {
    return '$from → $to';
  }

  @override
  String get smartAdaptedStart => 'बदला हुआ दिन शुरू करें';

  @override
  String get smartProfileHint =>
      'बेहतर सेशन के लिए अपना लक्ष्य और अनुभव तय करें';

  @override
  String smartGoal(String goal) {
    return 'लक्ष्य: $goal';
  }

  @override
  String smartWorkoutName(String title) {
    return 'स्मार्ट · $title';
  }

  @override
  String get profileTitle => 'ट्रेनिंग प्रोफ़ाइल';

  @override
  String get profileGoal => 'लक्ष्य';

  @override
  String get profileGoalLoseFat => 'फ़ैट घटाना';

  @override
  String get profileGoalGeneralFitness => 'जनरल फ़िटनेस';

  @override
  String get profileGoalBuildMuscle => 'मसल बनाना';

  @override
  String get profileGoalGetStronger => 'ताकत बढ़ाना';

  @override
  String get profileLevel => 'अनुभव';

  @override
  String get profileLevelBeginner => 'शुरुआती';

  @override
  String get profileLevelIntermediate => 'मध्यम';

  @override
  String get profileLevelAdvanced => 'एडवांस्ड';

  @override
  String get profileDays => 'हफ़्ते में दिन';

  @override
  String get profileMinutes => 'आम सेशन की अवधि';

  @override
  String get profileSplit => 'स्प्लिट';

  @override
  String get profileSplitAuto => 'ऑटो';

  @override
  String get profileSplitFullBody => 'फ़ुल बॉडी';

  @override
  String get profileSplitUpperLower => 'अपर / लोअर';

  @override
  String get profileSplitPushPullLegs => 'पुश / पुल / लेग्स';

  @override
  String profileSplitAutoHint(String split, int days) {
    return 'हफ़्ते में $days दिन पर ऑटो $split ट्रेन करता है';
  }

  @override
  String get profileRir => 'वर्किंग सेट पर मेहनत का टारगेट';

  @override
  String get profileRirHint =>
      'वर्किंग सेट को RIR (या RPE) का टारगेट मिलता है। वॉर्म-अप को कभी नहीं।';

  @override
  String get profileVariety => 'एक्सरसाइज़ में विविधता';

  @override
  String get profileVarietyLow => 'कम';

  @override
  String get profileVarietyMedium => 'मध्यम';

  @override
  String get profileVarietyHigh => 'ज़्यादा';

  @override
  String get profileVarietyHint =>
      'कम में आपकी आम लिफ़्ट बनी रहती हैं; ज़्यादा में वे हर सेशन में बदलती हैं';

  @override
  String get profileExercises => 'एक्सरसाइज़ की पसंद';

  @override
  String get profileExercisesEmpty =>
      'स्मार्ट वर्कआउट से एक्सरसाइज़ पर निशान लगाएँ: पसंदीदा, कम बार या कभी नहीं।';

  @override
  String get profilePrefFavorite => 'पसंदीदा';

  @override
  String get profilePrefLess => 'कम बार';

  @override
  String get profilePrefNever => 'कभी नहीं';

  @override
  String get profilePrefClear => 'कोई पसंद नहीं';

  @override
  String get profileSettingsGroup => 'ट्रेनिंग';

  @override
  String profileSettingsSubtitle(String goal, int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$goal · हफ़्ते में $days दिन',
      one: '$goal · हफ़्ते में $days दिन',
    );
    return '$_temp0';
  }

  @override
  String get settingsDistanceUnit => 'दूरी की इकाई';

  @override
  String get settingsDistanceKm => 'किलोमीटर (km)';

  @override
  String get settingsDistanceMi => 'मील (mi)';

  @override
  String get settingsWeightStep => 'सुझाए गए वज़न का स्टेप';

  @override
  String get settingsWeightStepUsual => 'ऑटोमैटिक';

  @override
  String get settingsWeightStepHint =>
      'सुझाए गए वज़न (वॉर्म-अप, प्रोग्रेशन, स्मार्ट वर्कआउट, वॉच) इसी स्टेप पर राउंड होते हैं, इसलिए 1 kg पर 17.5 kg कभी नहीं सुझाया जाता। ऑटोमैटिक आपके जिम के वज़न लेता है, वरना आपकी प्लेटें, वरना 2.5 kg (5 lb)। आपके जिम में दर्ज वज़न फिर भी पहले आते हैं। आप कोई भी वज़न कभी भी डाल सकते हैं, और आपका लॉग नहीं बदलता।';

  @override
  String get settingsDistanceHint =>
      'दूरी हमेशा मीटर में सेव होती है। इकाई चुनने तक यह वज़न की इकाई के हिसाब से चलती है।';

  @override
  String get settingsTrackEffort => 'मेहनत ट्रैक करें (RIR/RPE)';

  @override
  String get settingsTrackEffortOn =>
      'जहाँ प्लान में टारगेट है, वहाँ वर्किंग सेट पूछते हैं कि कितने रेप बचे थे।';

  @override
  String get settingsTrackEffortOff =>
      'मेहनत का कोई कॉलम, टारगेट या सवाल नहीं, न यहाँ न वॉच पर। प्रोग्रेस रेप और वज़न से चलती है। पहले लॉग की गई मेहनत सेव रहती है।';

  @override
  String get planEffortLabel => 'मेहनत की ट्रैकिंग (RIR/RPE)';

  @override
  String get planEffortSetting => 'सेटिंग जैसा';

  @override
  String get planEffortOn => 'चालू';

  @override
  String get planEffortOff => 'बंद';

  @override
  String get planEffortSettingOnHelp =>
      'सेटिंग के अनुसार, जहाँ मेहनत की ट्रैकिंग चालू है।';

  @override
  String get planEffortSettingOffHelp =>
      'सेटिंग के अनुसार, जहाँ मेहनत की ट्रैकिंग बंद है।';

  @override
  String get planEffortOnHelp =>
      'सेटिंग कुछ भी हो, यहाँ वर्किंग सेट मेहनत दिखाते और पूछते हैं।';

  @override
  String get planEffortOffHelp =>
      'यहाँ मेहनत का कोई टारगेट या सवाल नहीं; प्रोग्रेस रेप और वज़न से चलती है। पहले से तय टारगेट सेव रहते हैं।';

  @override
  String get settingsEffortScale => 'मेहनत का पैमाना';

  @override
  String get settingsEffortRir => 'RIR';

  @override
  String get settingsEffortRpe => 'RPE';

  @override
  String get settingsEffortHint =>
      'RIR बताता है कि कितने रेप बचे थे, RPE मेहनत को 10 में से आँकता है: RPE यानी 10 में से RIR घटाकर, इसलिए RIR 2 मतलब RPE 8। बदलने से सिर्फ़ दिखाने और लिखने का तरीका बदलता है, आपका लॉग नहीं।';

  @override
  String get columnTime => 'समय';

  @override
  String cardioPace(String pace, String unit) {
    return '$pace /$unit';
  }

  @override
  String cardioSpeed(String speed, String unit) {
    return '$speed $unit/घं॰';
  }

  @override
  String get cardioTimeHint => 'मिनट:सेकंड';

  @override
  String get stopwatchStart => 'स्टॉपवॉच शुरू करें';

  @override
  String get stopwatchStop => 'स्टॉपवॉच रोकें';

  @override
  String get inputCardio => 'कार्डियो';

  @override
  String get inputDistance => 'समय + दूरी';

  @override
  String get exMeasureDistance => 'समय और दूरी';

  @override
  String get exMeasureDistanceHelp =>
      'कार्डियो जैसे रन, राइड या रो; पेस और स्पीड अपने आप निकलती हैं।';

  @override
  String get editCardioTimeHint => 'समय, जैसे 20:00';

  @override
  String editDistanceHint(String unit) {
    return 'दूरी ($unit)';
  }

  @override
  String get exRecordDistance => 'सबसे लंबी दूरी';

  @override
  String get exRecordDuration => 'सबसे लंबा समय';

  @override
  String get exRecordPace => 'बेस्ट पेस';

  @override
  String get exChartDistance => 'दूरी';

  @override
  String get exChartDuration => 'समय';

  @override
  String get exChartPace => 'पेस';

  @override
  String get exChartNoCardio => 'अभी कोई समय या दूरी लॉग नहीं।';

  @override
  String get summaryDistance => 'दूरी';

  @override
  String get summaryCardioTime => 'कार्डियो का समय';

  @override
  String get histDistance => 'दूरी';

  @override
  String get webToolsTitle => 'MCP और API';

  @override
  String get webToolsSubtitle => 'वेब पर असिस्टेंट जोड़ें या API की बनाएँ';

  @override
  String get webToolsFailed =>
      'वेब पेज नहीं खुला। ऑनलाइन होने पर फिर कोशिश करें।';

  @override
  String get cardioTitle => 'कार्डियो';

  @override
  String get cardioTodayTitle => 'आज का कार्डियो';

  @override
  String get cardioWeekTitle => 'इस हफ़्ते';

  @override
  String get cardioProgressTitle => 'कार्डियो की प्रोग्रेस';

  @override
  String get cardioStartSession => 'सेशन शुरू करें';

  @override
  String get cardioOptional => 'वैकल्पिक';

  @override
  String get cardioSettingsTitle => 'कार्डियो सेटिंग';

  @override
  String get cardioSettingsOpen => 'कार्डियो सेटिंग';

  @override
  String cardioSessionTitle(String type, String modality) {
    return '$type · $modality';
  }

  @override
  String cardioMinutes(int minutes) {
    return '$minutes मिनट';
  }

  @override
  String get cardioModRun => 'बाहर रन';

  @override
  String get cardioModTreadmill => 'ट्रेडमिल';

  @override
  String get cardioModRowing => 'रोइंग मशीन';

  @override
  String get cardioModBike => 'एक्सरसाइज़ बाइक';

  @override
  String get cardioModAirBike => 'एयर बाइक';

  @override
  String get cardioModElliptical => 'एलिप्टिकल';

  @override
  String get cardioModStairs => 'स्टेयर क्लाइंबर';

  @override
  String get cardioModSkiErg => 'स्की एर्ग';

  @override
  String get cardioModJumpRope => 'रस्सी कूदना';

  @override
  String get cardioModWalk => 'वॉक';

  @override
  String get cardioTypeEasy => 'आसान';

  @override
  String get cardioTypeLong => 'लंबा';

  @override
  String get cardioTypeTempo => 'टेम्पो';

  @override
  String get cardioTypeIntervals => 'इंटरवल';

  @override
  String get cardioTypeHills => 'हिल्स';

  @override
  String get cardioTypeHiit => 'HIIT';

  @override
  String get cardioTypeRecoveryWalk => 'रिकवरी वॉक';

  @override
  String get cardioTypeRunWalk => 'रन/वॉक';

  @override
  String get cardioSegWarmup => 'वॉर्म-अप';

  @override
  String get cardioSegSteady => 'एक जैसा पेस';

  @override
  String get cardioSegWork => 'वर्क';

  @override
  String get cardioSegRecovery => 'रिकवरी';

  @override
  String get cardioSegCooldown => 'कूल-डाउन';

  @override
  String get cardioSegRun => 'रन';

  @override
  String get cardioSegWalk => 'वॉक';

  @override
  String cardioEffort(int effort) {
    return 'मेहनत $effort/10';
  }

  @override
  String cardioZone(int zone) {
    return 'ज़ोन $zone';
  }

  @override
  String cardioIncline(String incline) {
    return '$incline % चढ़ाई';
  }

  @override
  String cardioRepeats(int count, String what) {
    return '$count × $what';
  }

  @override
  String get cardioWhyHard => 'इस हफ़्ते एक कड़ा सेशन बाकी है।';

  @override
  String get cardioWhyEasy => 'आसान एरोबिक काम आपका बेस बनाता है।';

  @override
  String get cardioWhyLegs =>
      'वेट ट्रेनिंग से आपकी लेग्स अभी थकी हैं, इसलिए आज आसान है और उन्हें आराम देता है।';

  @override
  String get cardioWhyBeforeKey =>
      'एक अहम एक्टिविटी आने वाली है, इसलिए आज आसान है और लेग्स को आराम देता है।';

  @override
  String get cardioWhyPlanned => 'यह आज के प्लान में है।';

  @override
  String get cardioWhyAfterHard => 'बीता कल कड़ा था, इसलिए आज आसान है।';

  @override
  String get cardioWhyWeekDone =>
      'इस हफ़्ते का कार्डियो पूरा है। यह अतिरिक्त है।';

  @override
  String get cardioWhyRunWalk => 'आपके रन/वॉक प्लान का अगला कदम।';

  @override
  String get cardioPacesOwn => 'आपके हाल के नतीजों से पेस';

  @override
  String get cardioPacesDefault => 'रन लॉग करने तक शुरुआती पेस';

  @override
  String get cardioByEffort =>
      'मेहनत के हिसाब से चलें: पेस पाने के लिए दूरी वाला सेशन लॉग करें';

  @override
  String cardioWeekSessions(int done, int total) {
    return '$total में से $done सेशन';
  }

  @override
  String cardioWeekMinutes(int done, int total) {
    return '$done/$total मिनट';
  }

  @override
  String cardioWeekStreak(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'इससे पहले $count हफ़्ते लगातार',
      one: 'इससे पहले $count हफ़्ता लगातार',
      zero: 'पहला हफ़्ता',
    );
    return '$_temp0';
  }

  @override
  String get cardioMixHard => 'कड़ा';

  @override
  String get cardioMixEasy => 'आसान';

  @override
  String get cardioTrainOn => 'किस पर ट्रेन करें';

  @override
  String get cardioSuggested => 'सुझाया गया';

  @override
  String get cardioGoal => 'लक्ष्य';

  @override
  String get cardioGoalLoseFat => 'फ़ैट घटाना';

  @override
  String get cardioGoalFitness => 'जनरल फ़िटनेस';

  @override
  String get cardioGoalMuscle => 'मसल बनाना';

  @override
  String get cardioGoalStrength => 'ताकत बढ़ाना';

  @override
  String get cardioFocus => 'रनिंग';

  @override
  String get cardioFocusKeepFit => 'फ़िट रहना';

  @override
  String get cardioFocusBeginner => 'रनिंग शुरू करना';

  @override
  String get cardioFocus5k => '5 km';

  @override
  String get cardioFocus10k => '10 km';

  @override
  String get cardioFavouriteAny => 'कोई भी';

  @override
  String get cardioActivitiesIDo => 'मेरी एक्टिविटी';

  @override
  String get cardioActivitiesIDoLine =>
      'सिर्फ़ यही सुझाई और प्लान की जाती हैं। बाकी आप खुद कभी भी शुरू कर सकते हैं।';

  @override
  String get cardioActivitiesAll => 'सभी';

  @override
  String cardioActivitiesAllBut(String name) {
    return '$name के अलावा सभी';
  }

  @override
  String cardioActivitiesCount(int done, int all) {
    return '$done/$all';
  }

  @override
  String get cardioSettingsRowAll => 'सभी एक्टिविटी';

  @override
  String cardioSettingsRowCount(int done, int all) {
    return '$all में से $done एक्टिविटी';
  }

  @override
  String get cardioSave => 'सेव करें';

  @override
  String cardioSegmentOf(int index, int total) {
    return 'सेगमेंट $index/$total';
  }

  @override
  String cardioNextSegment(String what) {
    return 'अगला: $what';
  }

  @override
  String get cardioLastSegment => 'आखिरी सेगमेंट';

  @override
  String get cardioTimerStart => 'शुरू करें';

  @override
  String get cardioTimerPause => 'रोकें';

  @override
  String get cardioTimerResume => 'फिर शुरू करें';

  @override
  String get cardioTimerNext => 'अगला';

  @override
  String get cardioTimerDone => 'सभी सेगमेंट पूरे';

  @override
  String cardioTimerLeft(String time) {
    return '$time बाकी';
  }

  @override
  String cardioTimerGo(String distance) {
    return '$distance चलें';
  }

  @override
  String get cardioDetails => 'जानकारी';

  @override
  String get cardioDetailsTitle => 'कार्डियो की जानकारी';

  @override
  String get cardioDetailsFor => 'किसके लिए';

  @override
  String get cardioWholeSession => 'पूरा सेशन';

  @override
  String cardioSegmentNumber(int index) {
    return 'सेगमेंट $index';
  }

  @override
  String get cardioInclineField => 'चढ़ाई %';

  @override
  String get cardioLevelField => 'लेवल';

  @override
  String get cardioCadenceField => 'कैडेंस';

  @override
  String get cardioStrokeRateField => 'स्ट्रोक रेट';

  @override
  String get cardioHeartRateField => 'औसत हार्ट रेट';

  @override
  String get cardioCaloriesField => 'कैलोरी';

  @override
  String get cardioDetailsSaved => 'जानकारी सेव हुई';

  @override
  String get cardioStatsTime => 'हर हफ़्ते का समय';

  @override
  String get cardioStatsDistance => 'हर हफ़्ते की दूरी';

  @override
  String get cardioStatsPace => 'पेस';

  @override
  String get cardioStatsBest => 'बेस्ट प्रदर्शन';

  @override
  String get cardioStatsLongest => 'सबसे लंबा';

  @override
  String get cardioStatsFarthest => 'सबसे लंबी दूरी';

  @override
  String get cardioStatsByModality => 'प्रकार के अनुसार';

  @override
  String cardioStatsSessions(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count सेशन',
      one: '$count सेशन',
    );
    return '$_temp0';
  }

  @override
  String get cardioNoHistory => 'अभी कोई कार्डियो नहीं';

  @override
  String get cardioNoHistoryBody =>
      'आज का सेशन करें और आपकी प्रोग्रेस यहाँ दिखेगी।';

  @override
  String cardioHistoryCardLine(int minutes) {
    return 'इस हफ़्ते $minutes मिनट कार्डियो';
  }

  @override
  String get cardioHistoryCardNone => 'इस हफ़्ते अभी कोई कार्डियो नहीं';

  @override
  String cardioDistanceLabel(String distance) {
    return '$distance';
  }

  @override
  String get cardioHalfMarathon => 'हाफ़ मैराथन';

  @override
  String get cardioStartFailed => 'सेशन शुरू नहीं हो सका';

  @override
  String get cardioModSwim => 'स्विम';

  @override
  String get cardioModCycle => 'बाहर साइकलिंग';

  @override
  String get cardioModHike => 'हाइक';

  @override
  String get cardioModOther => 'दूसरी एक्टिविटी';

  @override
  String get cardioPacesDefaultSwim => 'स्विम लॉग करने तक शुरुआती पेस';

  @override
  String get cardioElevationField => 'कुल चढ़ाई (m)';

  @override
  String get cardioPoolField => 'पूल की लंबाई (m)';

  @override
  String get cardioLapsField => 'लंबाइयाँ';

  @override
  String get cardioStrokeField => 'स्ट्रोक';

  @override
  String get cardioEffortField => 'मेहनत (1–10)';

  @override
  String get cardioStrokeFreestyle => 'फ़्रीस्टाइल';

  @override
  String get cardioStrokeBreaststroke => 'ब्रेस्टस्ट्रोक';

  @override
  String get cardioStrokeBackstroke => 'बैकस्ट्रोक';

  @override
  String get cardioStrokeButterfly => 'बटरफ़्लाई';

  @override
  String get cardioStrokeMixed => 'मिक्स्ड';

  @override
  String get cardioLogSession => 'सेशन लॉग करें';

  @override
  String get cardioLogTitle => 'सेशन लॉग करें';

  @override
  String get cardioLogActivity => 'एक्टिविटी';

  @override
  String get cardioLogName => 'आज क्या किया?';

  @override
  String get cardioLogNameHint => 'फ़ुटबॉल, टेनिस, योग, क्लाइंबिंग…';

  @override
  String get cardioLogTime => 'समय (मिनट, या 1:05:00)';

  @override
  String cardioLogDistance(String unit) {
    return 'दूरी ($unit)';
  }

  @override
  String get cardioLogToday => 'आज';

  @override
  String get cardioLogYesterday => 'बीता कल';

  @override
  String get cardioLogMissing => 'कितना समय लगा, डालें।';

  @override
  String get cardioLogNameMissing => 'एक्टिविटी का नाम डालें।';

  @override
  String cardioLogSaved(String name) {
    return '$name लॉग हुआ';
  }

  @override
  String get cardioLogFailed => 'सेशन लॉग नहीं हुआ। फिर कोशिश करें।';

  @override
  String get tipDeloadBannerPlain => 'डीलोड · आज हल्का रखें।';

  @override
  String tipIntroBanner(String rir) {
    return 'इंट्रो हफ़्ता · RIR $rir या ज़्यादा। फ़ेलियर से काफ़ी पहले रुकें।';
  }

  @override
  String tipIntroBannerRpe(String rpe) {
    return 'इंट्रो हफ़्ता · RPE $rpe या कम। फ़ेलियर से काफ़ी पहले रुकें।';
  }

  @override
  String get tipIntroBannerPlain =>
      'इंट्रो हफ़्ता · फ़ेलियर से काफ़ी पहले रुकें।';

  @override
  String get tipIntro => 'इंट्रो हफ़्ता, वज़न नहीं बढ़ेगा';

  @override
  String rirAtLeast(String rir) {
    return 'RIR $rir+';
  }

  @override
  String rpeAtMost(String rpe) {
    return 'RPE ≤$rpe';
  }

  @override
  String get weekKindTitle => 'हफ़्ते का प्रकार';

  @override
  String get weekKindNormal => 'सामान्य';

  @override
  String get weekKindIntro => 'इंट्रो';

  @override
  String get weekKindDeload => 'डीलोड';

  @override
  String get weekKindNormalHelp =>
      'प्लान के मेहनत के टारगेट तक ट्रेन करें। प्रोग्रेस ट्रैक होती है।';

  @override
  String get weekKindIntroHelp =>
      'आसान पहला हफ़्ता। मेहनत के टारगेट से काफ़ी पहले रुकें; कुछ भी कम रहा नहीं गिना जाता और वज़न नहीं बढ़ता।';

  @override
  String get weekKindDeloadHelp =>
      'रिकवरी के लिए हल्का हफ़्ता। वज़न घटता है; कुछ भी कम रहा या पीछे जाना नहीं गिना जाता।';

  @override
  String get weekKindLooksLighter =>
      'इस हफ़्ते के टारगेट पिछले हफ़्ते से हल्के हैं। क्या यह डीलोड है?';

  @override
  String weekKindThisWeek(String unit) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'यह साइकल',
      'other': 'यह हफ़्ता',
    });
    return '$_temp0';
  }

  @override
  String get historyIntroWeekNote =>
      'इंट्रो हफ़्ते में किया: प्रोग्रेस में नहीं गिना जाता।';

  @override
  String get historyDeloadWeekNote =>
      'डीलोड हफ़्ते में किया: प्रोग्रेस में नहीं गिना जाता।';

  @override
  String weeklyProgressEasy(String kind) {
    return '$kind हफ़्ता';
  }

  @override
  String get editLoggedSet => 'सेट बदलें';

  @override
  String get gpsTrack => 'GPS से ट्रैक करें';

  @override
  String get gpsTrackWhy =>
      'दूरी मापता है और आपका रूट बनाता है। आपकी लोकेशन सिर्फ़ इस सेशन की रिकॉर्डिंग के दौरान पढ़ी जाती है, और रूट इसी फ़ोन में रहता है।';

  @override
  String get gpsAskFailed => 'GPS से ट्रैक करने के लिए लोकेशन की अनुमति चाहिए।';

  @override
  String get gpsDenied =>
      'Sore Today के लिए लोकेशन की अनुमति बंद है। सेटिंग में अनुमति दें, या दूरी खुद लॉग करें।';

  @override
  String get gpsReduced =>
      'सटीक लोकेशन बंद है, इसलिए रूट काफ़ी गलत होगा। इसे सेटिंग में चालू करें, या दूरी खुद लॉग करें।';

  @override
  String get gpsServicesOff =>
      'इस फ़ोन की लोकेशन सेवाएँ बंद हैं। उन्हें सेटिंग में चालू करें, या दूरी खुद लॉग करें।';

  @override
  String get gpsNoBackground =>
      'स्क्रीन लॉक होने पर यह फ़ोन रूट रिकॉर्ड नहीं करेगा। Sore Today खुला रखें, या दूरी खुद लॉग करें।';

  @override
  String get gpsLost =>
      'GPS रुक गया: लोकेशन की अनुमति बंद कर दी गई। बाकी खुद लॉग करें।';

  @override
  String get gpsOpenSettings => 'सेटिंग खोलें';

  @override
  String get gpsByHand => 'खुद लॉग करें';

  @override
  String get gpsAutoPause => 'आपके रुकने पर ऑटो-पॉज़';

  @override
  String get gpsAutoPaused => 'ऑटो-पॉज़ हुआ';

  @override
  String get gpsWaiting => 'GPS का इंतज़ार…';

  @override
  String get gpsWeak => 'GPS सिग्नल कमज़ोर';

  @override
  String get gpsOk => 'GPS';

  @override
  String get gpsDistance => 'दूरी';

  @override
  String get gpsMovingTime => 'चलने का समय';

  @override
  String get gpsPace => 'पेस';

  @override
  String get gpsAvgPace => 'औसत पेस';

  @override
  String get gpsSpeed => 'स्पीड';

  @override
  String get gpsAvgSpeed => 'औसत स्पीड';

  @override
  String get gpsClimb => 'चढ़ाई';

  @override
  String gpsMeters(int meters) {
    return '$meters m';
  }

  @override
  String gpsToGo(String distance) {
    return '$distance बाकी';
  }

  @override
  String get gpsNotificationTitle => 'आपका रूट रिकॉर्ड हो रहा है';

  @override
  String get gpsNotificationText =>
      'Sore Today आपकी एक्टिविटी के लिए GPS इस्तेमाल कर रहा है।';

  @override
  String get gpsRoute => 'रूट';

  @override
  String get gpsSplits => 'स्प्लिट';

  @override
  String gpsSplitKm(int number) {
    return 'Km $number';
  }

  @override
  String gpsSplitMile(int number) {
    return 'मील $number';
  }

  @override
  String get gpsRoutesTitle => 'GPS रूट';

  @override
  String gpsRoutesHint(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'इस फ़ोन में $count रूट',
      one: 'इस फ़ोन में $count रूट',
      zero: 'इस फ़ोन में कोई रूट नहीं',
    );
    return '$_temp0। सिर्फ़ दूरी, समय, चढ़ाई और स्प्लिट सिंक होते हैं।';
  }

  @override
  String get gpsDeleteRoutes => 'सभी रूट हटाएँ';

  @override
  String get gpsDeleteRoutesBody =>
      'आपकी एक्टिविटी के मैप इस फ़ोन से हमेशा के लिए हट जाएँगे। उनकी दूरी, समय, चढ़ाई और स्प्लिट हिस्ट्री में रहेंगे।';

  @override
  String get gpsRoutesInBackup => 'बैकअप में रूट शामिल करें';

  @override
  String get gpsRoutesInBackupHint =>
      'बंद: बैकअप में दूरी, समय, चढ़ाई और स्प्लिट रहते हैं, यह नहीं कि आप कहाँ गए।';

  @override
  String get heartRateTitle => 'हार्ट रेट';

  @override
  String get heartZonesTitle => 'हार्ट रेट ज़ोन';

  @override
  String get heartZonesAutomatic => 'ऑटोमैटिक';

  @override
  String get heartZonesManual => 'आपके अपने';

  @override
  String get heartZonesUnknown => 'अभी पता नहीं';

  @override
  String get heartZonesUnknownHint =>
      'रेस्टिंग हार्ट रेट के लिए Apple Health कनेक्ट करें और अपना जन्म वर्ष या अधिकतम हार्ट रेट डालें।';

  @override
  String heartZonesZone2(String range) {
    return 'ज़ोन 2: $range';
  }

  @override
  String heartZoneName(int zone) {
    return 'ज़ोन $zone';
  }

  @override
  String get heartZonesFrom => 'किससे निकाला गया';

  @override
  String get heartZonesBirthYear => 'जन्म वर्ष';

  @override
  String get heartZonesMax => 'अधिकतम हार्ट रेट';

  @override
  String get heartZonesMaxHint => 'खाली: आपकी उम्र से अनुमान।';

  @override
  String get heartZonesOwn => 'आपके अपने ज़ोन';

  @override
  String get heartZonesOwnHint =>
      'ज़ोन 2 से 5 की सबसे कम bpm, जैसे 133,146,159,172। खाली: ऑटोमैटिक।';

  @override
  String get heartZoneAlerts => 'Apple Watch पर ज़ोन अलर्ट';

  @override
  String get heartZoneAlertsHint =>
      'सेगमेंट के टारगेट ज़ोन से 20 सेकंड बाहर रहने पर कलाई पर टैप।';

  @override
  String get devicesTitle => 'डिवाइस';

  @override
  String get devicesSignalLive => 'डिवाइस: लाइव';

  @override
  String get devicesSignalTrouble => 'डिवाइस: जवाब नहीं दे रहे';

  @override
  String get devicesSignalOff => 'डिवाइस: कनेक्ट नहीं';

  @override
  String get devicesWatch => 'Apple Watch';

  @override
  String get devicesWatchUses => 'आपके सेट और रेस्ट टाइमर';

  @override
  String get devicesWatchUsesHeart => 'आपके सेट, रेस्ट टाइमर और हार्ट रेट';

  @override
  String get devicesStrapUses => 'हार्ट रेट';

  @override
  String get devicesStrapUsesWatch => 'हार्ट रेट, आपकी वॉच पर भी';

  @override
  String get devicesLive => 'लाइव';

  @override
  String get devicesNotResponding => 'जवाब नहीं दे रहा';

  @override
  String get devicesNotRespondingHint =>
      'वॉच का ऐप बंद है, या वॉच रेंज से बाहर है या कलाई पर नहीं है। वहाँ लॉग किया डेटा दोबारा जुड़ने पर आ जाएगा।';

  @override
  String get devicesNotOpen => 'खुला नहीं है';

  @override
  String get devicesNotOpenHint =>
      'इस वर्कआउट को वॉच पर देखने के लिए वहाँ ऐप खोलें।';

  @override
  String get devicesConnecting => 'कनेक्ट हो रहा है…';

  @override
  String get devicesNoHeartRate => 'हार्ट रेट नहीं';

  @override
  String get devicesNoHeartRateHint =>
      'कनेक्ट है, पर धड़कन नहीं आ रही। पैड गीले करें और देखें कि स्ट्रैप ठीक से कसा है।';

  @override
  String get devicesLost => 'कनेक्शन टूट गया';

  @override
  String get devicesLostHint =>
      'यह अपने आप फिर जुड़ जाएगा। स्ट्रैप पहने रहें और फ़ोन के पास रखें।';

  @override
  String devicesBpm(int bpm) {
    return '$bpm bpm';
  }

  @override
  String devicesBattery(int percent) {
    return 'बैटरी $percent%';
  }

  @override
  String get devicesOpenOnWatch => 'वॉच पर खोलें';

  @override
  String get devicesOpenAsked => 'वॉच को वर्कआउट खोलने के लिए कहा गया।';

  @override
  String get devicesOpenFailed => 'वॉच से संपर्क नहीं हुआ।';

  @override
  String get devicesStrapSettings => 'हार्ट रेट सेटिंग';

  @override
  String get watchLiveTitle => 'Apple Watch से लाइव';

  @override
  String get watchLiveWaiting => 'Apple Watch का इंतज़ार…';

  @override
  String get watchLivePause => 'रोकें';

  @override
  String get watchLiveResume => 'फिर शुरू करें';

  @override
  String get watchLiveNext => 'अगला सेगमेंट';

  @override
  String get watchLiveEnd => 'अंत';

  @override
  String watchLiveZone(int zone) {
    return 'ज़ोन $zone';
  }

  @override
  String watchLiveLeft(String amount) {
    return '$amount बाकी';
  }

  @override
  String watchLiveOf(int segment, int segments) {
    return '$segment/$segments';
  }

  @override
  String get watchLivePaused => 'रुका हुआ';

  @override
  String get watchLiveEstimate => 'अनु॰';

  @override
  String get cardioStatsZones => 'हार्ट रेट ज़ोन में समय';

  @override
  String cardioStatsOnTarget(int percent) {
    return 'प्लान किए ज़ोन समय का $percent% टारगेट पर';
  }

  @override
  String get heartRateSourceTitle => 'हार्ट रेट का स्रोत';

  @override
  String get heartRateSourceAutomatic => 'ऑटोमैटिक';

  @override
  String get heartRateSourceWatch => 'Apple Watch';

  @override
  String get heartRateSourceStrap => 'Bluetooth स्ट्रैप';

  @override
  String get heartRateSourceNone => 'कोई नहीं';

  @override
  String heartRateUsingStrap(String strap) {
    return '$strap इस्तेमाल में; स्ट्रैप न हो तो Apple Watch';
  }

  @override
  String get heartRateUsingWatch =>
      'Apple Watch इस्तेमाल में; यहाँ जोड़ा गया स्ट्रैप पहले आता है';

  @override
  String get heartRateUsingWatchOnly =>
      'सिर्फ़ Apple Watch, स्ट्रैप पहना हो तब भी';

  @override
  String heartRateUsingStrapOnly(String strap) {
    return 'सिर्फ़ $strap; न पहना हो तो हार्ट रेट नहीं';
  }

  @override
  String get heartRateNoStrap => 'नीचे स्ट्रैप जोड़ें';

  @override
  String get heartRateUsingNone => 'वर्कआउट के दौरान हार्ट रेट नहीं';

  @override
  String get strapTitle => 'Bluetooth स्ट्रैप';

  @override
  String get strapForget => 'भूल जाएँ';

  @override
  String get strapFind => 'स्ट्रैप ढूँढें';

  @override
  String get strapFindHint =>
      'Polar, Garmin, Wahoo या कोई भी स्टैंडर्ड हार्ट रेट स्ट्रैप';

  @override
  String get strapConnected => 'कनेक्ट है';

  @override
  String get strapConnecting => 'कनेक्ट हो रहा है…';

  @override
  String get strapDisconnected => 'कनेक्ट नहीं';

  @override
  String get strapNotUsed => 'इस्तेमाल में नहीं';

  @override
  String get strapScanFailed =>
      'Bluetooth बंद है या Sore Today को उसकी अनुमति नहीं है';

  @override
  String get strapSearching => 'खोज जारी है… स्ट्रैप पहनें ताकि वह चालू हो जाए';

  @override
  String get strapTapToPair => 'जोड़ने के लिए अपने स्ट्रैप पर टैप करें';

  @override
  String strapSignal(int bars) {
    return 'सिग्नल $bars/4';
  }

  @override
  String get watchConflictTitle => 'Apple Watch से वर्कआउट';

  @override
  String watchConflictBody(String name) {
    return 'इस फ़ोन पर दूसरा वर्कआउट खुला था, तब आपकी वॉच ने $name शुरू किया। दोनों वर्कआउट रखें, या वॉच के सेट यहाँ खुले वर्कआउट में डालें?';
  }

  @override
  String get watchConflictKeepBoth => 'दोनों रखें';

  @override
  String get watchConflictMerge => 'मिलाएँ';

  @override
  String get cardioChooseActivity => 'एक्टिविटी चुनें';

  @override
  String get cardioChooseActivityLine =>
      'कोई भी एक्टिविटी, लक्ष्य के साथ या बस यूँ ही';

  @override
  String cardioGroupAtGym(String gym) {
    return '$gym में';
  }

  @override
  String get cardioGroupMachines => 'मशीन';

  @override
  String get cardioGroupNoEquipment => 'इक्विपमेंट की ज़रूरत नहीं';

  @override
  String get cardioGroupElsewhere => 'इस जिम में नहीं';

  @override
  String get cardioGroupSkipped => 'आपकी एक्टिविटी में नहीं';

  @override
  String get cardioGroupElsewhereLine => 'फिर भी दिखाई गईं, जब आप कहीं और हों';

  @override
  String get cardioGoalTitle => 'लक्ष्य';

  @override
  String get cardioGoalNone => 'कोई लक्ष्य नहीं';

  @override
  String get cardioGoalTime => 'समय';

  @override
  String get cardioGoalDistance => 'दूरी';

  @override
  String get cardioGoalNoneLine => 'जब तक आप खत्म न करें, चलता रहेगा।';

  @override
  String get cardioGoalCustom => 'कस्टम';

  @override
  String get cardioGoalMinutesField => 'मिनट';

  @override
  String cardioGoalDistanceField(String unit) {
    return 'दूरी ($unit)';
  }

  @override
  String get cardioGoalInvalid => 'शून्य से बड़ी संख्या डालें।';

  @override
  String get cardioGoalStart => 'शुरू करें';

  @override
  String get cardioGoalUnmeasuredLine =>
      'यहाँ दूरी नहीं मापी जाती: मशीन पर पूरी दिखे तो खत्म करें।';

  @override
  String cardioFreeName(String activity, String goal) {
    return '$activity · $goal';
  }

  @override
  String cardioGoalOf(String goal) {
    return 'लक्ष्य $goal';
  }

  @override
  String get cardioGoalOpenLive => 'कोई लक्ष्य नहीं: जब चाहें खत्म करें';

  @override
  String get cardioGoalReached => 'लक्ष्य पूरा। जारी रखें या खत्म करें।';

  @override
  String get cardioGoalElapsed => 'बीता समय';

  @override
  String get cardioTimerFinish => 'खत्म करें';

  @override
  String get cardioGoalDone => 'सेशन पूरा। सेव करने के लिए वर्कआउट खत्म करें।';

  @override
  String get cardioSuggestedToday => 'आज के लिए सुझाव';

  @override
  String get cardioActivitiesTitle => 'एक्टिविटी शुरू करें';

  @override
  String get cardioActivitiesLine =>
      'बस शुरू करें, लक्ष्य तय करें या ऐप को गाइड करने दें।';

  @override
  String get cardioMoreActivities => 'और एक्टिविटी';

  @override
  String get cardioFewerActivities => 'कम एक्टिविटी';

  @override
  String get cardioWayJustGo => 'बस शुरू करें';

  @override
  String get cardioWayGoal => 'लक्ष्य तय करें';

  @override
  String get cardioWayGuided => 'खुद बनाएँ';

  @override
  String get cardioJustGoLine =>
      'अभी शुरू होगा। ऐप सिर्फ़ आपका समय, दूरी और हार्ट रेट मापेगा।';

  @override
  String get cardioJustGoLineNoDistance =>
      'अभी शुरू होगा। ऐप सिर्फ़ आपका समय और हार्ट रेट मापेगा।';

  @override
  String get cardioGoalWayLine =>
      'बताता है कि कितना बाकी है। कोई पेस या ज़ोन बनाए रखने की ज़रूरत नहीं।';

  @override
  String get cardioGuidedShorter => 'छोटा';

  @override
  String get cardioGuidedLonger => 'लंबा';

  @override
  String get cardioIntentFatBurn => 'फ़ैट बर्न';

  @override
  String get cardioIntentEndurance => 'एंड्योरेंस';

  @override
  String get cardioIntentTempo => 'टेम्पो';

  @override
  String get cardioIntentIntervals => 'इंटरवल';

  @override
  String cardioRangeBpm(int low, int high) {
    return '$low–$high bpm';
  }

  @override
  String cardioRangeUpTo(int high) {
    return '$high bpm तक';
  }

  @override
  String cardioRangeFrom(int low) {
    return '$low bpm से ऊपर';
  }

  @override
  String get cardioTalkFull => 'पूरे वाक्य बोल सकते हैं';

  @override
  String get cardioTalkShort => 'छोटे वाक्य बोल सकते हैं';

  @override
  String get cardioTalkFew => 'एक बार में बस कुछ शब्द';

  @override
  String get cardioTalkNone => 'इतना कड़ा कि बोलना मुश्किल';

  @override
  String get cardioRangeWordsNote =>
      'हार्ट रेट के स्रोत या आपके ज़ोन के बिना, हर रेंज महसूस होने के हिसाब से बताई जाती है।';

  @override
  String cardioGuidedName(String intent, int minutes) {
    return '$intent · $minutes मिनट';
  }

  @override
  String get builderStartFrom => 'यहाँ से शुरू करें';

  @override
  String get builderTemplateCustom => 'कस्टम';

  @override
  String get builderBlocks => 'ब्लॉक';

  @override
  String builderTotal(String time) {
    return 'कुल $time';
  }

  @override
  String get builderAddBlock => 'ब्लॉक जोड़ें';

  @override
  String get builderIntervalSet => 'इंटरवल सेट';

  @override
  String builderIntervalTitle(int rounds, String work, String rest) {
    return '$rounds × $work / $rest';
  }

  @override
  String get builderWork => 'वर्क';

  @override
  String get builderRest => 'रेस्ट';

  @override
  String get builderRounds => 'राउंड';

  @override
  String get builderFewerRounds => 'राउंड घटाएँ';

  @override
  String get builderMoreRounds => 'राउंड बढ़ाएँ';

  @override
  String get builderRestAfterLast => 'आखिरी राउंड के बाद रेस्ट';

  @override
  String get builderByTime => 'समय';

  @override
  String get builderByDistance => 'दूरी';

  @override
  String get builderTarget => 'टारगेट';

  @override
  String builderZone(int zone) {
    return 'ज़ोन $zone';
  }

  @override
  String builderZones(int from, int to) {
    return 'ज़ोन $from–$to';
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
  String get builderDone => 'हो गया';

  @override
  String get builderRemoveBlock => 'ब्लॉक हटाएँ';

  @override
  String builderBlockRemoved(String block) {
    return '$block हटाया गया';
  }

  @override
  String get builderReorder => 'क्रम बदलने के लिए खींचें';

  @override
  String get builderEmpty => 'सेशन बनाने के लिए ब्लॉक जोड़ें।';

  @override
  String get builderSaveRoutine => 'रूटीन के रूप में सेव करें';

  @override
  String builderRoutineSaved(String name) {
    return '$name रूटीन में सेव हुआ';
  }

  @override
  String get builderEditSession => 'सेशन बदलें';

  @override
  String get builderEditTitle => 'कार्डियो सेशन';

  @override
  String get builderReadinessLow =>
      'आज रेडीनेस कम है: फ़ैट बर्न और छोटा सेशन चुना गया है। कोई भी दूसरा टेम्प्लेट भी चलेगा।';

  @override
  String get cardioTargetLabel => 'इस रेंज में रहें';

  @override
  String get cardioTargetIn => 'रेंज में';

  @override
  String get cardioTargetBelow => 'रेंज से नीचे: तेज़ करें';

  @override
  String get cardioTargetAbove => 'रेंज से ऊपर: धीमा करें';

  @override
  String get cardioTargetNoHeart => 'अभी हार्ट रेट नहीं';

  @override
  String cardioSegmentLeft(String time) {
    return '$time बाकी';
  }

  @override
  String get cardioStrokeNotSet => 'तय नहीं';

  @override
  String get cardioStrokeTitle => 'स्ट्रोक';

  @override
  String get cardioStatsActivity => 'एक्टिविटी';

  @override
  String summaryInRange(String intent, int inRange, int total) {
    return '$intent: $total में से $inRange मिनट रेंज में';
  }

  @override
  String get pgGoalEyebrow => 'आपका लक्ष्य';

  @override
  String get pgGoalNone => 'लक्ष्य चुनें';

  @override
  String get pgGoalNoneHint =>
      '“प्रोग्रेस” में वह पहले दिखेगा जो उसके लिए ज़रूरी है।';

  @override
  String get pgGoalHintBuildMuscle =>
      'जो मसल्स बढ़ रही हैं और जो रुकी हैं, वे पहले।';

  @override
  String get pgGoalHintGetStronger => 'आपकी मुख्य लिफ़्ट और उनका बदलाव पहले।';

  @override
  String get pgGoalHintLoseFat => 'शरीर का वज़न और बनी हुई ताकत पहले।';

  @override
  String get pgGoalHintGeneralFitness => 'नियमितता और कार्डियो पहले।';

  @override
  String get pgGoalChange => 'बदलें';

  @override
  String get pgGoalPick => 'चुनें';

  @override
  String get pvOverview => 'ओवरव्यू';

  @override
  String get pvHistory => 'हिस्ट्री';

  @override
  String get pvFirstTitle => 'आपकी प्रोग्रेस यहाँ दिखेगी';

  @override
  String get pvFirstBody =>
      'कुछ वर्कआउट के बाद दिखेगा कि कौन सी मसल्स बढ़ रही हैं, मुख्य लिफ़्ट कैसे बदल रही हैं और हफ़्ते के कितने सेट हैं।';

  @override
  String get pvFirstAction => 'अपना पहला वर्कआउट शुरू करें';

  @override
  String get pvNotEnough => 'अभी पर्याप्त डेटा नहीं';

  @override
  String get pvNotEnoughMuscle =>
      'मसल तब दिखती है जब उसकी लिफ़्ट पिछली दोनों 4-हफ़्ते की अवधियों में की गई हों।';

  @override
  String get pvNotEnoughStrength =>
      'मुख्य लिफ़्ट तब दिखती हैं जब हर एक पिछली दोनों 4-हफ़्ते की अवधियों में कुछ बार की गई हो।';

  @override
  String get pvNotEnoughWeight =>
      'वज़न किस ओर जा रहा है, यह देखने के लिए दो हफ़्तों में कुछ बार वज़न लें।';

  @override
  String get pvNotEnoughTraining =>
      'पहले के हफ़्तों से तुलना के लिए कुछ हफ़्ते और ट्रेन करें।';

  @override
  String get pvNothingRecent => '4 हफ़्तों से कोई वर्कआउट नहीं';

  @override
  String get pvNothingRecentBody =>
      'एक शुरू करें और आपके नंबर यहीं से आगे बढ़ेंगे।';

  @override
  String get pvMuscleGrowing => 'आपकी मसल्स बढ़ रही हैं';

  @override
  String pvMuscleGrowingBody(int up, int assessed) {
    return '$assessed में से $up मसल्स पर ज़्यादा वज़न या रेप।';
  }

  @override
  String get pvMuscleHolding => 'स्थिर बना हुआ है';

  @override
  String pvMuscleHoldingBody(int up, int assessed) {
    return '$assessed में से $up मसल्स ऊपर गईं; ज़्यादातर अपने नंबर पर टिकी रहीं।';
  }

  @override
  String get pvMuscleSlipping => 'कुछ मसल्स पीछे गईं';

  @override
  String pvMuscleSlippingBody(int down, int assessed) {
    return '$assessed में से $down मसल्स नीचे गईं। “ताकत” में दिखेगा कि कौन सी और क्यों।';
  }

  @override
  String get pvStrengthUp => 'आपकी ताकत बढ़ रही है';

  @override
  String pvStrengthUpBody(String change) {
    return 'आपकी मुख्य लिफ़्ट पिछले 4 हफ़्तों के मुकाबले $change ऊपर गईं।';
  }

  @override
  String get pvStrengthHolding => 'ताकत बनी हुई है';

  @override
  String pvStrengthHoldingBody(String change) {
    return 'आपकी मुख्य लिफ़्ट में $change बदलाव, जो रोज़ के उतार-चढ़ाव के अंदर है।';
  }

  @override
  String get pvStrengthDown => 'आपकी लिफ़्ट नीचे गईं';

  @override
  String pvStrengthDownBody(String change) {
    return 'आपकी मुख्य लिफ़्ट पिछले 4 हफ़्तों के मुकाबले $change बदलीं।';
  }

  @override
  String get pvLosingKept => 'वज़न घट रहा है, ताकत बनी हुई है';

  @override
  String pvLosingKeptBody(String rate) {
    return 'हफ़्ते में $rate, और आपकी मुख्य लिफ़्ट टिकी रहीं।';
  }

  @override
  String get pvLosingSlipping => 'वज़न घट रहा है, लिफ़्ट भी गिर रही हैं';

  @override
  String pvLosingSlippingBody(String rate) {
    return 'हफ़्ते में $rate, पर आपकी मुख्य लिफ़्ट नीचे गईं।';
  }

  @override
  String get pvLosing => 'वज़न घट रहा है';

  @override
  String pvLosingBody(String rate) {
    return 'हफ़्ते में $rate। कुछ होने पर आपकी मुख्य लिफ़्ट यहाँ दिखेंगी।';
  }

  @override
  String get pvWeightHolding => 'वज़न स्थिर है';

  @override
  String get pvWeightGoingUp => 'वज़न बढ़ रहा है';

  @override
  String pvWeightRateBody(String rate) {
    return 'पिछले 4 हफ़्तों में हर हफ़्ते $rate।';
  }

  @override
  String get pvTrainingMore => 'ट्रेनिंग पहले से ज़्यादा';

  @override
  String get pvTrainingSteady => 'ट्रेनिंग नियमित है';

  @override
  String get pvTrainingLess => 'ट्रेनिंग पहले से कम';

  @override
  String get pvTrainingBody =>
      'पिछले 4 हफ़्तों के ट्रेनिंग के दिन, उससे पहले के 4 के मुकाबले।';

  @override
  String pvFigWorkouts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'वर्कआउट',
      one: 'वर्कआउट',
    );
    return '$_temp0';
  }

  @override
  String get pvFigHardSets => 'हार्ड सेट';

  @override
  String pvFigRecords(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'रिकॉर्ड',
      one: 'रिकॉर्ड',
    );
    return '$_temp0';
  }

  @override
  String get pvFigBodyWeight => 'शरीर का वज़न';

  @override
  String get pvFigPerWeek => 'हर हफ़्ते';

  @override
  String get pvWeeklyTitle => 'हफ़्ते में ट्रेनिंग के दिन';

  @override
  String get pvWeeklySub => 'पिछले 8 हफ़्ते';

  @override
  String pvWeeklyStreak(int count) {
    return 'पिछले 8 हफ़्ते · लगातार $count हफ़्ते';
  }

  @override
  String get pvStrength => 'ताकत';

  @override
  String pvMusclesUp(int up, int assessed) {
    return '$assessed में से $up मसल्स ऊपर';
  }

  @override
  String pvBestGain(String muscle, String change) {
    return 'सबसे ज़्यादा बढ़त: $muscle $change';
  }

  @override
  String pvMuscleWentDown(String muscle, String change) {
    return '$muscle नीचे: $change।';
  }

  @override
  String get pvStrengthWindow => 'पिछले 4 हफ़्ते, उससे पहले के 4 के मुकाबले';

  @override
  String get pvBody => 'शरीर';

  @override
  String get pvNoWeighIns => 'अभी वज़न की कोई एंट्री नहीं';

  @override
  String get pvNoWeighInsSub => 'ट्रेंड देखने के लिए अपना वज़न लॉग करें';

  @override
  String get pvLogWeight => 'वज़न लॉग करें';

  @override
  String pvRateAWeek(String rate) {
    return 'हफ़्ते में $rate';
  }

  @override
  String get pvRateUnknown => 'वज़न की कुछ और एंट्रियों से ट्रेंड दिखेगा';

  @override
  String get pvCardio => 'कार्डियो';

  @override
  String pvCardioMinutes(int minutes) {
    return 'इस हफ़्ते $minutes मिनट';
  }

  @override
  String get pvCardioNone => 'इस हफ़्ते कोई कार्डियो नहीं';

  @override
  String get pvCardioSub => 'हफ़्ते के मिनट, पिछले 8 हफ़्ते';

  @override
  String get pvMore => 'और';

  @override
  String get pvRecovery => 'रिकवरी';

  @override
  String get pvRecoverySub => 'हर मसल कितनी रिकवर है';

  @override
  String get pvRecords => 'रिकॉर्ड';

  @override
  String pvRecordsSub(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'पिछले 4 हफ़्तों में $count',
      one: 'पिछले 4 हफ़्तों में $count',
      zero: 'पिछले 4 हफ़्तों में कोई नहीं',
    );
    return '$_temp0';
  }

  @override
  String get pvRecordsEmpty =>
      'अभी कोई रिकॉर्ड नहीं। जब कोई सेट आपके बेस्ट से आगे जाएगा, यहाँ दिखेगा।';

  @override
  String get recSearchHint => 'एक्सरसाइज़ खोजें';

  @override
  String get recLifts => 'लिफ़्ट';

  @override
  String get recCardio => 'कार्डियो';

  @override
  String recNoMatch(String query) {
    return '“$query” से मेल खाता कोई रिकॉर्ड नहीं।';
  }

  @override
  String get pvExercises => 'एक्सरसाइज़';

  @override
  String get pvExercisesSub => 'हर लिफ़्ट और उसकी हिस्ट्री';

  @override
  String get pvRange4w => '4 हफ़्ते';

  @override
  String get pvRange3m => '3 महीने';

  @override
  String get pvRange1y => '1 साल';

  @override
  String pvRangeWindow(String range) {
    return '$range, उससे पहले के $range के मुकाबले';
  }

  @override
  String pvLiftsSubRange(String window) {
    return 'अनुमानित 1RM, $window का बेस्ट';
  }

  @override
  String get pgWindow => 'पिछले 4 हफ़्ते, उससे पहले के 4 के मुकाबले';

  @override
  String get pgLastFourWeeks => 'पिछले 4 हफ़्ते';

  @override
  String get pgMuscleTitle => 'मसल प्रोग्रेस';

  @override
  String get pgMuscleEmpty =>
      'कुछ हफ़्ते वही एक्सरसाइज़ करें, ताकि दिखे कि कौन सी मसल्स बढ़ रही हैं और कौन सी रुकी हैं।';

  @override
  String get pgMuscleGroupAttention => 'ध्यान दें';

  @override
  String get pgMuscleGroupProgressing => 'बढ़ रही है';

  @override
  String get pgMuscleGroupHolding => 'स्थिर';

  @override
  String get pgMuscleGroupNoData => 'अभी पर्याप्त डेटा नहीं';

  @override
  String get pgStatusProgressing => 'बढ़ रही है';

  @override
  String get pgStatusHolding => 'स्थिर';

  @override
  String get pgStatusStagnating => 'रुकी हुई';

  @override
  String get pgStatusDeclining => 'गिर रही है';

  @override
  String get pgStatusNoData => 'पर्याप्त डेटा नहीं';

  @override
  String pgReasonLift(String exercise, String before, String after) {
    return '$exercise: $before → $after';
  }

  @override
  String pgReasonStagnating(String sets) {
    return 'हफ़्ते में $sets सेट पर वही नंबर';
  }

  @override
  String pgReasonLessWork(String before, String after) {
    return 'कम सेट पर ताकत बनी रही (हफ़्ते में $before → $after)';
  }

  @override
  String pgReasonMixed(String up, String down) {
    return '$up ऊपर, $down नीचे';
  }

  @override
  String get pgReasonNotRecently => 'पिछले 4 हफ़्तों में ट्रेन नहीं हुई';

  @override
  String get pgReasonTooFew =>
      'तुलना के लिए एक ही एक्सरसाइज़ के सेशन बहुत कम हैं';

  @override
  String get pgReasonNoLoads => 'तुलना के लिए कोई वज़न लॉग नहीं';

  @override
  String pgSetRir(String set, String rir) {
    return '$set @ $rir RIR';
  }

  @override
  String pgChange(String sign, String percent) {
    return '$sign$percent%';
  }

  @override
  String get pgMuscleSheetLifts => 'हर एक्सरसाइज़ का बेस्ट सेट, पहले → हाल का';

  @override
  String pgMuscleSheetSets(String before, String after) {
    return 'हफ़्ते के सेट: $before → $after';
  }

  @override
  String get pgMuscleSheetNote =>
      'तुलना अनुमानित 1RM से होती है; जहाँ हर सेट पर बचे रेप (RIR) लॉग हैं, वे भी गिने जाते हैं। वॉर्म-अप, डीलोड और इंट्रो हफ़्ते, और सिर्फ़ एक अवधि में की गई एक्सरसाइज़ नहीं गिनी जातीं।';

  @override
  String get pgVolumeTitle => 'हर मसल के हफ़्ते के सेट';

  @override
  String get pgVolumeSub =>
      'पिछले 4 हफ़्ते · शेड: वे 10–20 सेट जो कई लोगों का लक्ष्य होते हैं';

  @override
  String get pgVolumeEmpty => 'पिछले 4 हफ़्तों में अभी कोई सेट नहीं।';

  @override
  String get pgLiftsTitle => 'मुख्य लिफ़्ट';

  @override
  String get pgLiftsSub =>
      'अनुमानित 1RM, पिछले 4 हफ़्तों का बेस्ट, उससे पहले के 4 के मुकाबले';

  @override
  String get pgLiftsEmpty => 'बदलाव देखने के लिए कुछ हफ़्ते वही लिफ़्ट करें।';

  @override
  String get pgKeptTitle => 'ताकत';

  @override
  String pgKeptYes(String change) {
    return 'आपकी मुख्य लिफ़्ट टिकी रहीं ($change)';
  }

  @override
  String pgKeptNo(String change) {
    return 'आपकी मुख्य लिफ़्ट गिरीं ($change)';
  }

  @override
  String get pgKeptEmpty =>
      'ताकत बनी हुई है या नहीं, यह देखने के लिए कुछ हफ़्ते वही लिफ़्ट लॉग करें।';

  @override
  String get pgWeightTitle => 'शरीर के वज़न का ट्रेंड';

  @override
  String pgWeightRate(String amount) {
    return 'हफ़्ते में $amount';
  }

  @override
  String pgWeightBasis(int count, int days) {
    return '$days दिनों में वज़न की $count एंट्रियाँ';
  }

  @override
  String pgWeightGoalWeeks(String goal, String left, int weeks) {
    return 'लक्ष्य $goal · $left बाकी · इस रफ़्तार से करीब $weeks हफ़्ते';
  }

  @override
  String pgWeightGoalAway(String goal, String left) {
    return 'लक्ष्य $goal · $left बाकी · उससे दूर जा रहा है';
  }

  @override
  String get pgWeightGoalNone =>
      'लक्ष्य वज़न तय करें और देखें कि कितनी दूर है।';

  @override
  String get pgWeightEmpty =>
      'अपनी रफ़्तार देखने के लिए 10 दिनों में कम से कम 3 बार वज़न लें।';

  @override
  String get pgFatTitle => 'बॉडी फ़ैट';

  @override
  String pgFatValue(String percent) {
    return '$percent%';
  }

  @override
  String pgFatChange(String change, String day) {
    return '$day से $change पॉइंट';
  }

  @override
  String get pgFatOne => 'अब तक एक माप';

  @override
  String get pgLastThreeMonths => 'पिछले 3 महीने';

  @override
  String pgWeightNoneRecent(String weight, String day) {
    return 'पिछले 4 हफ़्तों में वज़न की कोई एंट्री नहीं। आखिरी: $weight, $day।';
  }

  @override
  String get pgFatOneRecent => 'पिछले 3 महीनों में एक रीडिंग';

  @override
  String pgFatNoneRecent(String day) {
    return 'आखिरी $day; पिछले 3 महीनों में कोई नहीं';
  }

  @override
  String get pgFatEmpty =>
      'इसे यहाँ देखने के लिए बॉडी फ़ैट की माप जोड़ें, या Apple Health से आने दें।';

  @override
  String get cardioLiveHeartRate => 'हार्ट रेट';

  @override
  String get cardioLiveBpm => 'BPM';

  @override
  String get cardioLiveTimeInZone => 'ज़ोन में समय';

  @override
  String get cardioLiveAverage => 'औसत हार्ट रेट';

  @override
  String get cardioLiveElapsed => 'बीता समय';

  @override
  String get cardioLiveFinish => 'खत्म करें';

  @override
  String get cardioLiveOpen => 'लाइव व्यू';

  @override
  String get cardioLiveMore => 'दूरी, पेस और सेगमेंट';

  @override
  String get cardioLiveNoHeart => 'हार्ट रेट का इंतज़ार';

  @override
  String cardioLiveSource(String source) {
    return 'हार्ट रेट का स्रोत: $source';
  }

  @override
  String get cardioLiveZonesAssumed =>
      'ज़ोन अनुमानित अधिकतम हार्ट रेट से हैं। सेटिंग में अपने तय करें।';

  @override
  String get cardioLiveDistance => 'दूरी';

  @override
  String get cardioLivePace => 'पेस';

  @override
  String get cardioLiveSegment => 'सेगमेंट';

  @override
  String get cardioLiveTarget => 'टारगेट';

  @override
  String get cardioLiveNotStarted => 'लाइव देखने के लिए सेशन शुरू करें।';

  @override
  String cardioLiveZoneRange(int low, int high) {
    return '$low–$high bpm';
  }

  @override
  String get wpTitle => 'आपका हफ़्ता';

  @override
  String get wpOpen => 'अपना हफ़्ता देखें';

  @override
  String get wpWelcomeTitle => 'पूरे हफ़्ते के लिए एक प्लान';

  @override
  String get wpWelcomeBody =>
      'वेट, कार्डियो और रेस्ट डे ऐसे रखे गए कि कड़े सेशन टकराएँ नहीं और हर मसल को रिकवरी का समय मिले।';

  @override
  String get wpWelcomeStrength =>
      'आपके प्रोग्राम, रूटीन या स्मार्ट वर्कआउट से वेट ट्रेनिंग';

  @override
  String get wpWelcomeCardio =>
      'आपके लक्ष्य के हिसाब से कार्डियो, ज़्यादातर आसान ज़ोन 2';

  @override
  String get wpWelcomeRest => 'जहाँ शरीर को ज़रूरत हो वहाँ रेस्ट डे';

  @override
  String get wpWelcomeStart => 'मेरा हफ़्ता प्लान करें';

  @override
  String get wpSetupTitle => 'अपना हफ़्ता सेट करें';

  @override
  String get wpSetupGoal => 'ट्रेनिंग किसलिए है?';

  @override
  String get wpSetupDays => 'हफ़्ते में वेट ट्रेनिंग के दिन';

  @override
  String get wpSetupRest => 'कम से कम एक रेस्ट डे रखें';

  @override
  String get wpSetupRestHint => 'इसे तभी बंद करें जब रोज़ ट्रेन करना हो।';

  @override
  String get wpSetupDone => 'मेरा हफ़्ता दिखाएँ';

  @override
  String get wpProposalNote =>
      'यह इस हफ़्ते के बाकी दिनों का प्लान है। देख लें, फिर इस्तेमाल करें। कोई भी दिन बाद में बदल सकते हैं।';

  @override
  String get wpAccept => 'यह प्लान लें';

  @override
  String get wpRegenerate => 'बाकी दिन फिर प्लान करें';

  @override
  String get wpRegenerated => 'हफ़्ते के बाकी दिन फिर प्लान हुए';

  @override
  String get wpSettings => 'प्लानर सेटिंग';

  @override
  String get wpRestDay => 'रेस्ट डे';

  @override
  String wpSmartTitle(String focus) {
    return 'स्मार्ट वर्कआउट · $focus';
  }

  @override
  String get wpSmartAny => 'स्मार्ट वर्कआउट';

  @override
  String wpCardioTitle(String type, String modality) {
    return '$type · $modality';
  }

  @override
  String wpMinutes(int minutes) {
    return '$minutes मिनट';
  }

  @override
  String wpZone(int zone) {
    return 'ज़ोन $zone';
  }

  @override
  String get wpStatusDone => 'हो गया';

  @override
  String get wpStatusMissed => 'छूट गया';

  @override
  String get wpTotalsTitle => 'इस हफ़्ते';

  @override
  String get wpTotalsSessions => 'सेशन';

  @override
  String get wpTotalsSets => 'वेट ट्रेनिंग के सेट';

  @override
  String get wpTotalsCardio => 'कार्डियो';

  @override
  String get wpTotalsZones => 'ज़ोन में समय';

  @override
  String wpSetsDone(int sets) {
    return '$sets पूरे';
  }

  @override
  String wpMinutesOf(int done, int planned) {
    return '$done/$planned मिनट';
  }

  @override
  String wpZone2Planned(int minutes) {
    return 'ज़ोन 2 के $minutes मिनट प्लान हैं';
  }

  @override
  String wpZonesDone(int z1, int z2, int z3, int z4, int z5) {
    return 'Z1 $z1 · Z2 $z2 · Z3 $z3 · Z4 $z4 · Z5 $z5 मिनट';
  }

  @override
  String get wpStart => 'शुरू करें';

  @override
  String get wpMove => 'दूसरे दिन पर ले जाएँ';

  @override
  String get wpSwap => 'दूसरे दिन से बदलें';

  @override
  String get wpRemove => 'प्लान से हटाएँ';

  @override
  String get wpAddStrength => 'वेट ट्रेनिंग जोड़ें';

  @override
  String get wpAddCardio => 'आसान कार्डियो जोड़ें';

  @override
  String get wpMoveTitle => 'यहाँ ले जाएँ';

  @override
  String get wpSwapTitle => 'इससे बदलें';

  @override
  String get wpRemoved => 'प्लान से हटाया गया';

  @override
  String get wpNothing => 'कुछ प्लान नहीं';

  @override
  String wpDidThis(String what) {
    return 'आपकी ट्रेनिंग: $what';
  }

  @override
  String get wpDidLifting => 'वेट ट्रेनिंग';

  @override
  String wpDidCardio(int minutes) {
    return '$minutes मिनट कार्डियो';
  }

  @override
  String get wpTodayTitle => 'आज का प्लान';

  @override
  String get wpTodayRest => 'आज रेस्ट डे है। रिकवरी भी ट्रेनिंग का हिस्सा है।';

  @override
  String get wpInviteTitle => 'अपना पूरा हफ़्ता प्लान करें';

  @override
  String get wpInviteBody =>
      'वेट, कार्डियो और रेस्ट एक साथ, आपके लक्ष्य के लिए।';

  @override
  String get wpEasyWeek => 'आपके प्रोग्राम का आसान हफ़्ता';

  @override
  String get wpReasonProgramSchedule =>
      'आपके प्रोग्राम में इस दिन ट्रेनिंग है।';

  @override
  String get wpReasonProgramNext =>
      'आपके प्रोग्राम का अगला दिन, पिछले से सही अंतर पर।';

  @override
  String get wpReasonRoutinePlan =>
      'आपके हफ़्ते के प्लान में इस दिन यह रूटीन है।';

  @override
  String get wpReasonSplitRotation =>
      'आपके स्प्लिट का अगला दिन, वही मसल्स दोबारा नहीं।';

  @override
  String get wpReasonEasyWeek => 'आपके प्रोग्राम का आसान हफ़्ता: हल्का रखें।';

  @override
  String get wpReasonZone2Base =>
      'आसान ज़ोन 2 वह बेस बनाता है जो आपके लक्ष्य को चाहिए।';

  @override
  String get wpReasonZone2Support =>
      'छोटा और आसान: वेट ट्रेनिंग को नुकसान पहुँचाए बिना रिकवरी में मदद।';

  @override
  String get wpReasonHardSession => 'आपका कड़ा सेशन, लेग्स के दिनों से दूर।';

  @override
  String get wpReasonLongSession =>
      'हफ़्ते का लंबा आसान सेशन, बिना वेट वाले दिन।';

  @override
  String get wpReasonRestAfterHard => 'कड़े दिन के बाद रेस्ट।';

  @override
  String get wpReasonRestBeforeHard =>
      'रेस्ट, ताकि कल के लिए आप तरोताज़ा रहें।';

  @override
  String get wpReasonRestDay => 'रेस्ट: रिकवरी भी ट्रेनिंग का हिस्सा है।';

  @override
  String get wpReasonAdded => 'यह आपने जोड़ा है।';

  @override
  String get tsTodayEyebrow => 'आज';

  @override
  String get tsDoneTitle => 'आज का काम पूरा';

  @override
  String get tsInProgressTitle => 'वर्कआउट चल रहा है';

  @override
  String get tsPartlyTitle => 'आज का कुछ हिस्सा पूरा';

  @override
  String get tsPlannedTitle => 'आज का प्लान';

  @override
  String get tsRestTitle => 'आज रेस्ट डे है';

  @override
  String get tsRestBody => 'रिकवरी भी ट्रेनिंग का हिस्सा है।';

  @override
  String get tsNothingTitle => 'आज कुछ प्लान नहीं';

  @override
  String get tsNothingBody => 'मन हो तो ट्रेन करें, या आराम करें।';

  @override
  String get tsStillPlanned => 'आज अभी बाकी है';

  @override
  String tsMinutes(String title, int minutes) {
    return '$title · $minutes मिनट';
  }

  @override
  String get tsSummary => 'सारांश';

  @override
  String get tsContinue => 'जारी रखें';

  @override
  String get tsStart => 'शुरू करें';

  @override
  String tsMissedYesterday(String what) {
    return 'बीते कल छूटा: $what';
  }

  @override
  String get tsUpNext => 'अगला';

  @override
  String tsUpNextWhen(String when) {
    return 'अगला · $when';
  }

  @override
  String tsTomorrow(String weekday) {
    return 'कल · $weekday';
  }

  @override
  String tsInDays(String weekday, int days) {
    return '$weekday · $days दिन में';
  }

  @override
  String get tsInSequence => 'आपके प्रोग्राम में अगला';

  @override
  String tsRestFirst(String when) {
    return '$when: रेस्ट डे';
  }

  @override
  String get tsNotToday =>
      'आज के लिए नहीं है। चाहें तो पहले ही शुरू कर सकते हैं।';

  @override
  String get tsStartEarly => 'पहले शुरू करें';

  @override
  String get tsKindStrength => 'वेट ट्रेनिंग';

  @override
  String get tsKindCardio => 'कार्डियो';

  @override
  String get tsKindRest => 'रेस्ट';

  @override
  String tsSpot(String unit, int week, int day, String name) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'साइकल',
      'other': 'हफ़्ता',
    });
    return '$_temp0 $week · दिन $day · $name';
  }

  @override
  String tsSpotNoWeek(int day, String name) {
    return 'दिन $day · $name';
  }

  @override
  String tsSpotNoName(String unit, int week, int day) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'साइकल',
      'other': 'हफ़्ता',
    });
    return '$_temp0 $week · दिन $day';
  }

  @override
  String tsSpotDayOnly(int day) {
    return 'दिन $day';
  }

  @override
  String get tsWorkout => 'वर्कआउट';

  @override
  String get wpReasonYourPlan =>
      'यह आपका प्लान है। बाकी हफ़्ता इसी के हिसाब से प्लान होता है।';

  @override
  String get wpStatusSkipped => 'छोड़ा गया';

  @override
  String get paAdd => 'एक्टिविटी प्लान करें';

  @override
  String get paEditTitle => 'अपना प्लान बदलें';

  @override
  String get paWhat => 'क्या';

  @override
  String get paWhen => 'कब';

  @override
  String get paToday => 'आज';

  @override
  String get paTomorrow => 'कल';

  @override
  String get paMore => 'और एक्टिविटी';

  @override
  String get paMoreTitle => 'और एक्टिविटी';

  @override
  String get paMoreCardio => 'कार्डियो';

  @override
  String get paMoreOther => 'अन्य';

  @override
  String get paWhenTitle => 'दिन चुनें';

  @override
  String get paChange => 'बदलें';

  @override
  String paDayRelative(String relative, String day) {
    return '$relative · $day';
  }

  @override
  String get paDistance => 'दूरी (km)';

  @override
  String get paDuration => 'अवधि (मिनट)';

  @override
  String paByItsBlocks(int minutes) {
    return 'ब्लॉक के हिसाब से $minutes मिनट';
  }

  @override
  String get paRemoveBlocks => 'ब्लॉक हटाएँ';

  @override
  String get paHowHard => 'कितनी मेहनत';

  @override
  String get paEasy => 'आसान';

  @override
  String get paModerate => 'मध्यम';

  @override
  String get paHard => 'कड़ा';

  @override
  String get paName => 'नाम (वैकल्पिक)';

  @override
  String get paSave => 'सेव करें';

  @override
  String get paRemove => 'हटाएँ';

  @override
  String get paTypeRun => 'रन';

  @override
  String get paTypeRide => 'साइकलिंग';

  @override
  String get paTypeSwim => 'स्विम';

  @override
  String get paTypeHike => 'हाइक';

  @override
  String get paTypeSport => 'खेल';

  @override
  String get paTypeStrength => 'वेट ट्रेनिंग सेशन';

  @override
  String get paTypeHardDay => 'दूसरा कड़ा दिन';

  @override
  String get paTypeRest => 'रेस्ट डे';

  @override
  String paKm(String what, String km) {
    return '$what · $km km';
  }

  @override
  String paMin(String what, int minutes) {
    return '$what · $minutes मिनट';
  }

  @override
  String get paDone => 'हो गया';

  @override
  String get paSkip => 'छोड़ें';

  @override
  String get paEdit => 'बदलें';

  @override
  String get paNotYet => 'अभी नहीं';

  @override
  String paLine(String effort, int minutes) {
    return '$effort · $minutes मिनट';
  }

  @override
  String wpForecast(String legs, String upper) {
    return 'लेग्स $legs · अपर बॉडी $upper';
  }

  @override
  String get wpBandFresh => 'रिकवर';

  @override
  String get wpBandRecovering => 'रिकवर हो रही है';

  @override
  String get wpBandTired => 'थकी हुई';

  @override
  String get ppTitle => 'आपके प्रोग्राम के लिए सुझाव';

  @override
  String ppSwap(
    String day,
    String title,
    String otherDay,
    String otherTitle,
    String what,
  ) {
    return '$day $title को $otherDay $otherTitle से बदलें: आपकी एक्टिविटी “$what” से पहले के 48 घंटे खाली रहेंगे।';
  }

  @override
  String ppMove(String day, String title, String otherDay, String what) {
    return '$day $title को $otherDay पर ले जाएँ: आपकी एक्टिविटी “$what” से पहले के 48 घंटे खाली रहेंगे।';
  }

  @override
  String ppMilderLegs(String day, String title, String what, String when) {
    return '$day $title हल्का करें: लेग्स की हर लिफ़्ट में एक सेट कम, और हर सेट फ़ेलियर से एक रेप और पहले रुके। $what: $when।';
  }

  @override
  String ppMilderUpper(String day, String title, String what, String when) {
    return '$day $title हल्का करें: बैक और शोल्डर की हर लिफ़्ट में एक सेट कम, और हर सेट फ़ेलियर से एक रेप और पहले रुके। $what: $when।';
  }

  @override
  String ppTaper(
    String day,
    String title,
    int percent,
    String what,
    String when,
  ) {
    return 'रेस से पहले $day $title हल्का करें: $percent% कम सेट, वही वज़न। $what: $when।';
  }

  @override
  String get ppWhenToday => 'आज';

  @override
  String get ppWhenTomorrow => 'कल';

  @override
  String ppWhenOn(String weekday) {
    return '$weekday को';
  }

  @override
  String ppWhenIn(int days) {
    return '$days दिन में';
  }

  @override
  String get ppAccept => 'मंज़ूर करें';

  @override
  String get ppDecline => 'नहीं, धन्यवाद';

  @override
  String get ppAccepted =>
      'सुझाव लागू हुआ। आपके प्रोग्राम का अपना शेड्यूल वैसा ही है।';

  @override
  String get noticeUndo => 'वापस लें';

  @override
  String get noticeDismiss => 'बंद करें';

  @override
  String smTaper(String what, String when) {
    return 'आपकी रेस से पहले कम सेट: $what $when';
  }

  @override
  String get paMatters => 'क्या यह अहम है?';

  @override
  String get paImportanceRoutine => 'सामान्य';

  @override
  String get paImportanceKey => 'अहम';

  @override
  String get paImportanceRace => 'रेस';

  @override
  String get paImportanceRoutineHint =>
      'आपके हफ़्ते का हिस्सा: प्लान इसके आसपास बस थोड़ा बदलता है।';

  @override
  String get paImportanceKeyHint =>
      'इससे पहले के 48 घंटे उन मसल्स का भारी काम नहीं रखा जाता जो इसमें लगती हैं।';

  @override
  String get paImportanceRaceHint =>
      'अहम एक्टिविटी जैसा, और इससे पहले के दो हफ़्तों में वेट ट्रेनिंग हल्की होती जाती है।';

  @override
  String paRepeat(String weekday) {
    return 'हर $weekday';
  }

  @override
  String paChangeSeries(String weekday) {
    return 'हर $weekday के लिए बदलें';
  }

  @override
  String get paRemoveOnce => 'सिर्फ़ यही हटाएँ';

  @override
  String get paRemoveSeries => 'यह और आगे के सभी हटाएँ';

  @override
  String get paHowOften => 'कितनी बार';

  @override
  String get paOnce => 'सिर्फ़ इस दिन';

  @override
  String get paThisOne => 'सिर्फ़ यही';

  @override
  String get paLifting => 'वर्कआउट';

  @override
  String get paLiftingFree => 'फ़्री वर्कआउट';

  @override
  String get paLiftingSmart => 'स्मार्ट वर्कआउट';

  @override
  String get paLiftingTitle => 'कौन सा वर्कआउट';

  @override
  String get paLiftingRoutines => 'आपके रूटीन';

  @override
  String get wpPlanDay => 'यह दिन प्लान करें';

  @override
  String wpPlanOn(String day) {
    return '$day प्लान करें';
  }

  @override
  String wpDayOver(String weekday) {
    return 'यह दिन बीत चुका है। अगला $weekday प्लान करें, एक बार या हर हफ़्ते।';
  }

  @override
  String get wpWeekThis => 'इस हफ़्ते';

  @override
  String get wpWeekNext => 'अगला हफ़्ता';

  @override
  String get wpWeekLast => 'पिछला हफ़्ता';

  @override
  String wpWeekRange(String from, String to) {
    return '$from – $to';
  }

  @override
  String get wpWeekPrevious => 'पिछला हफ़्ता';

  @override
  String get wpWeekFollowing => 'इसके बाद का हफ़्ता';

  @override
  String get wpBackToThisWeek => 'इस हफ़्ते पर लौटें';

  @override
  String get paWeekly => 'हर हफ़्ते';

  @override
  String paImportanceLine(String importance, String rest) {
    return '$importance · $rest';
  }

  @override
  String get smAheadTitle => 'आने वाला है';

  @override
  String get smAheadNone => 'अगले तीन दिनों में कुछ प्लान नहीं।';

  @override
  String get smAheadUsed => 'आज के वर्कआउट में इनका ध्यान रखा गया है।';

  @override
  String smReadinessHold(int score) {
    return 'रेडीनेस $score: पिछली बार जितना वज़न';
  }

  @override
  String smReadinessLighter(int score) {
    return 'रेडीनेस $score: कम सेट, वज़न नहीं बढ़ेगा';
  }

  @override
  String smReadinessLighterCardio(int score) {
    return 'रेडीनेस $score: कम सेट, वज़न नहीं बढ़ेगा, आसान कार्डियो';
  }

  @override
  String get smReadinessHoldPlain => 'पिछली बार जितना वज़न';

  @override
  String get smReadinessLighterPlain => 'कम सेट, वज़न नहीं बढ़ेगा';

  @override
  String get smReadinessLighterCardioPlain =>
      'कम सेट, वज़न नहीं बढ़ेगा, आसान कार्डियो';

  @override
  String get smReadinessHoldWhy => 'वज़न वही रखा, आज के आपके जवाब से';

  @override
  String get smReadinessLighterWhy => 'आज हल्का, आज के आपके जवाब से';

  @override
  String smWas(String value) {
    return '(पहले $value)';
  }

  @override
  String smNamesAnd(String first, String last) {
    return '$first और $last';
  }

  @override
  String smHeldNote(String names) {
    return 'वज़न: प्रोग्रेशन में $names पर ज़्यादा था; आज पिछली बार वाला वज़न रहेगा।';
  }

  @override
  String smLighterLegs(String what, String when) {
    return 'लेग्स पर हल्का: $what $when';
  }

  @override
  String smLighterUpper(String what, String when) {
    return 'अपर बॉडी पर हल्का: $what $when';
  }

  @override
  String smEasyCardio(String what, String when) {
    return 'कार्डियो आसान रहेगा: $what $when';
  }

  @override
  String smHarder(String when) {
    return 'आज थोड़ा ज़्यादा: रेस्ट डे $when';
  }

  @override
  String get smWhenTomorrow => 'कल';

  @override
  String smWhenOn(String weekday) {
    return '$weekday को';
  }

  @override
  String get smPlanAsUsual => 'हमेशा की तरह प्लान करें';

  @override
  String get smFollowPlans => 'मेरे प्लान का ध्यान रखें';

  @override
  String get dtToday => 'आज';

  @override
  String dtNextLifting(String what, String when) {
    return 'अगला: $what · $when';
  }

  @override
  String get dtTrainAgain => 'आज फिर ट्रेन करें';

  @override
  String get dtAgainTitle => 'आज का दूसरा सेशन';

  @override
  String get dtAgainBody =>
      'आज जो मसल्स ट्रेन हो चुकी हैं वे बाकी को जगह देती हैं, जब तक आप उन्हें न चुनें।';

  @override
  String dtBackToNext(String when) {
    return 'इसकी जगह $when के लिए प्लान करें';
  }

  @override
  String dtSessionLine(String name, int minutes) {
    return '$name · $minutes मिनट';
  }

  @override
  String get dtInProgressBody => 'दूसरा शुरू करने से पहले इसे खत्म करें।';

  @override
  String dtDoneLine(String what) {
    return 'आज $what';
  }

  @override
  String dtDoneLineFrom(String what, String store) {
    return 'आज $what, $store से';
  }

  @override
  String dtNextCardio(String when) {
    return 'अगला कार्डियो · $when';
  }

  @override
  String get dtEasyOnly => 'सिर्फ़ आसान विकल्प: आज का सेशन कड़ा या लंबा था।';

  @override
  String get smWhenToday => 'आज';

  @override
  String smNoCardioBlock(String what, String when) {
    return 'कार्डियो ब्लॉक नहीं: $what $when';
  }

  @override
  String get cardioWhyEasyAfterToday =>
      'आसान, क्योंकि आज एक कड़ा या लंबा सेशन हो चुका है।';

  @override
  String get cardioWhyEasyForReadiness => 'आसान, क्योंकि आज रेडीनेस कम है।';

  @override
  String get daTodayInline => 'आज';

  @override
  String daTomorrowInline(String weekday) {
    return 'कल · $weekday';
  }

  @override
  String get daWhyNoLifting => 'आज के लिए: आज अभी वेट ट्रेनिंग नहीं हुई।';

  @override
  String get daWhyNoCardio => 'आज के लिए: आज अभी कार्डियो नहीं हुआ।';

  @override
  String get daWhyPlanned => 'आज के लिए: यह आज के प्लान में है।';

  @override
  String get daWhyWeekNeeds =>
      'आज के लिए: वरना इस हफ़्ते का कार्डियो बचे दिनों में नहीं समाएगा।';

  @override
  String daWhyLifted(String when, String what) {
    return '$when के लिए: आज $what की ट्रेनिंग हो चुकी है।';
  }

  @override
  String daWhyLiftedNoCardio(String when, String what) {
    return '$when के लिए: आज $what की ट्रेनिंग हुई और आज कोई कार्डियो प्लान नहीं है।';
  }

  @override
  String daWhyCardioDone(String when, String what) {
    return '$when के लिए: आज की $what एक्टिविटी से आज का कार्डियो पूरा है।';
  }

  @override
  String daWhyCardioDoneFrom(String when, String what, String store) {
    return '$when के लिए: $store से आई आज की $what एक्टिविटी से आज का कार्डियो पूरा है।';
  }

  @override
  String daWhyCardioCounts(String when, String what) {
    return '$when के लिए: आज की $what एक्टिविटी आज की ट्रेनिंग में गिनी गई है।';
  }

  @override
  String daWhyCardioCountsFrom(String when, String what, String store) {
    return '$when के लिए: $store से आई आज की $what एक्टिविटी आज की ट्रेनिंग में गिनी गई है।';
  }

  @override
  String get daWhyInProgress =>
      'एक वर्कआउट चल रहा है। दूसरा शुरू करने से पहले इसे खत्म करें।';

  @override
  String daBasis(String parts) {
    return 'आधार: $parts।';
  }

  @override
  String daJoin2(String a, String b) {
    return '$a और $b';
  }

  @override
  String daJoin3(String a, String b, String c) {
    return '$a, $b और $c';
  }

  @override
  String get daPartToday => 'आज की ट्रेनिंग';

  @override
  String daPartTodayHealth(String store) {
    return 'आज की ट्रेनिंग ($store सहित)';
  }

  @override
  String get daPartRecovery => 'आपकी रिकवरी';

  @override
  String get daPartWeekPlan => 'आपका हफ़्ते का प्लान';

  @override
  String get daPartCardioGoal => 'आपका हफ़्ते का कार्डियो लक्ष्य';

  @override
  String get daChangeWeekPlan => 'हफ़्ते का प्लान';

  @override
  String get daChangeProfile => 'ट्रेनिंग प्रोफ़ाइल';

  @override
  String get daChangeCardio => 'कार्डियो सेटिंग';

  @override
  String get daAddCardio => 'आज कार्डियो जोड़ें';

  @override
  String daSeeWorkout(String when) {
    return '$when का वर्कआउट देखें';
  }

  @override
  String daSeeSession(String when) {
    return '$when का सेशन देखें';
  }

  @override
  String get daHideNext => 'इसे छिपाएँ';

  @override
  String get daCaptionToday => 'आज के लिए';

  @override
  String get daCaptionDone => 'आज हो गया';

  @override
  String get daCaptionInProgress => 'चल रहा है';

  @override
  String get anTitle => 'प्लान की जाँच';

  @override
  String get anOpen => 'पूरी जाँच देखें';

  @override
  String anCountOnTarget(int count) {
    return '$count टारगेट पर';
  }

  @override
  String anCountWorthALook(int count) {
    return '$count देखने लायक';
  }

  @override
  String anCountHoldingBack(int count) {
    return '$count आपको रोक रहे हैं';
  }

  @override
  String get anAllOnTarget => 'हर जाँच टारगेट पर है।';

  @override
  String anCheckedFor(String goal, String level) {
    return '$goal · $level के लिए जाँचा गया';
  }

  @override
  String get anChangeProfile => 'लक्ष्य बदलें';

  @override
  String get anEmpty => 'यह प्लान कैसा है, देखने के लिए एक्सरसाइज़ जोड़ें।';

  @override
  String get anSessionNote =>
      'यह एक सेशन है। हफ़्ते की जाँच के लिए पूरा हफ़्ता चाहिए: रूटीन को हफ़्ते के प्लान या प्रोग्राम में डालें।';

  @override
  String get anStatusOnTarget => 'टारगेट पर';

  @override
  String get anStatusWorthALook => 'देखने लायक';

  @override
  String get anStatusHoldingBack => 'आपको रोक रहा है';

  @override
  String get anGuideline => 'गाइडलाइन';

  @override
  String get anGuidelineNote =>
      'यह गाइडलाइन है, ग्रेड नहीं: रिसर्च में इसका कोई पक्का मानक नहीं है।';

  @override
  String anInWeeks(String weeks) {
    return 'हफ़्ते $weeks में';
  }

  @override
  String anInWeek(String week) {
    return 'हफ़्ते $week में';
  }

  @override
  String get anInEveryWeek => 'हर हफ़्ते में';

  @override
  String anSets(num count, String value) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$value सेट',
      one: '$value सेट',
    );
    return '$_temp0';
  }

  @override
  String anDays(num count, String value) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$value दिन',
      one: '$value दिन',
    );
    return '$_temp0';
  }

  @override
  String anMinutes(String minutes) {
    return '$minutes मिनट';
  }

  @override
  String anNotClassified(String names) {
    return 'मूवमेंट के हिसाब से अभी नहीं बाँटी गईं: $names। ये मसल्स में गिनी जाती हैं, पैटर्न या बैलेंस में नहीं।';
  }

  @override
  String get anCheckKeyLift => 'मुख्य लिफ़्ट';

  @override
  String get anCheckMuscleVolume => 'हफ़्ते के सेट';

  @override
  String get anCheckMuscleFrequency => 'हर मसल की ट्रेनिंग के दिन';

  @override
  String get anCheckMovementPatterns => 'मूवमेंट पैटर्न';

  @override
  String get anCheckPushPull => 'पुश और पुल';

  @override
  String get anCheckQuadHinge => 'लेग्स: घुटने और हिप्स';

  @override
  String get anCheckRepRange => 'रेप रेंज';

  @override
  String get anCheckBackToBack => 'लगातार दिन';

  @override
  String get anCheckSessionMuscle => 'एक सेशन में हर मसल के सेट';

  @override
  String get anCheckSessionWorkload => 'सेशन का साइज़';

  @override
  String get anCheckSessionTime => 'सेशन का समय';

  @override
  String get anCheckProgression => 'प्रोग्रेशन';

  @override
  String get anCheckDeload => 'हल्के हफ़्ते';

  @override
  String get anCheckEffort => 'मेहनत के टारगेट';

  @override
  String get anSectionFindings => 'क्या देखें';

  @override
  String get anSectionOnTarget => 'टारगेट पर';

  @override
  String get anSectionWeeks => 'हफ़्ते';

  @override
  String get anWeeksHint =>
      'हर हफ़्ते के सेट। जाँचने के लिए हफ़्ते पर टैप करें।';

  @override
  String anWeekShort(String week) {
    return 'ह॰$week';
  }

  @override
  String get anWeekLighter => 'हल्का';

  @override
  String anShowingWeek(String week) {
    return 'हफ़्ता $week';
  }

  @override
  String get anSectionVolume => 'हर मसल के हफ़्ते के सेट';

  @override
  String get anVolumeHint =>
      'शेड: आपके लक्ष्य की रेंज। किसी मसल पर टैप करके देखें कि कौन सी एक्सरसाइज़ उसे ट्रेन करती हैं।';

  @override
  String get anSectionGrid => 'दिन के हिसाब से मसल्स';

  @override
  String get anGridHint =>
      'हर दिन हर मसल के सेट। बॉर्डर: लगातार दो दिन कड़ी ट्रेनिंग।';

  @override
  String get anSectionFigure => 'शरीर पर सेट';

  @override
  String get anSectionBalance => 'बैलेंस';

  @override
  String get anBalancePush => 'पुश';

  @override
  String get anBalancePull => 'पुल';

  @override
  String get anBalanceKnee => 'घुटने';

  @override
  String get anBalanceHip => 'कूल्हे';

  @override
  String anBalanceRange(String min, String max, String first, String second) {
    return 'गाइडलाइन: $second, $first का $min–$max गुना';
  }

  @override
  String get anSectionPatterns => 'मूवमेंट पैटर्न';

  @override
  String get anPatternMissing => 'कोई नहीं';

  @override
  String get anSectionReps => 'रेप रेंज';

  @override
  String get anRepsHeavy => 'भारी 1–5';

  @override
  String get anRepsModerate => 'मध्यम 6–12';

  @override
  String get anRepsLight => 'हल्का 13+';

  @override
  String get anSectionTime => 'सेशन का समय';

  @override
  String anTimeBudget(String minutes) {
    return 'आपके सेशन: $minutes मिनट';
  }

  @override
  String get anTimeNoBudget =>
      'सेशन को अपने समय से जाँचने के लिए ट्रेनिंग प्रोफ़ाइल सेव करें।';

  @override
  String anDrillTarget(String min, String max) {
    return 'आपके लक्ष्य की रेंज: हफ़्ते में $min–$max सेट';
  }

  @override
  String anDrillEmpty(String muscle) {
    return 'इस प्लान में कुछ भी $muscle को ट्रेन नहीं करता।';
  }

  @override
  String get anDrillHelper =>
      'मदद करने वाली मसल्स सेट का कुछ हिस्सा गिनती हैं।';

  @override
  String anDrillPerWeek(String sets) {
    return 'हफ़्ते में $sets';
  }

  @override
  String get anPatternSquat => 'स्क्वाट';

  @override
  String get anPatternHinge => 'हिप हिंज';

  @override
  String get anPatternHorizontalPush => 'हॉरिज़ॉन्टल पुश';

  @override
  String get anPatternVerticalPush => 'ओवरहेड पुश';

  @override
  String get anPatternHorizontalPull => 'रो';

  @override
  String get anPatternVerticalPull => 'वर्टिकल पुल';

  @override
  String get anLiftSquat => 'स्क्वाट';

  @override
  String get anLiftBench => 'बेंच प्रेस';

  @override
  String get anLiftDeadlift => 'डेडलिफ़्ट';

  @override
  String get anLiftOverhead => 'ओवरहेड प्रेस';

  @override
  String anVolumeTitle(String muscle, String sets) {
    return '$muscle: हफ़्ते में $sets';
  }

  @override
  String anVolumeLow(String min, String max) {
    return 'आपके लक्ष्य के लिए सही $min–$max सेट/हफ़्ता से कम। करीब वहाँ तक हफ़्ते के सेट बढ़ने पर ग्रोथ बढ़ती है।';
  }

  @override
  String get anVolumeMissing => 'प्लान में कुछ भी इसे सीधे ट्रेन नहीं करता।';

  @override
  String anVolumeHigh(String min, String max) {
    return 'आपके लक्ष्य के लिए सही $min–$max सेट/हफ़्ता से ज़्यादा। इससे ऊपर ग्रोथ कम ही बढ़ती है और रिकवरी पर बोझ पड़ता है।';
  }

  @override
  String anFrequencyTitle(String muscle, String days) {
    return '$muscle: हफ़्ते में $days';
  }

  @override
  String anFrequencyBody(String days) {
    return 'हफ़्ते में कम से कम $days में बाँटने पर उतने ही सेट ज़्यादा असर करते हैं।';
  }

  @override
  String anSessionMuscleTitle(String muscle, String sets, String day) {
    return '$muscle: $day को $sets';
  }

  @override
  String anSessionMuscleBody(String sets) {
    return 'एक सेशन में एक मसल के करीब $sets के बाद और सेट से कम फ़ायदा होता है।';
  }

  @override
  String anBackToBackTitle(String muscle, String day, String nextDay) {
    return '$muscle: $day और $nextDay को';
  }

  @override
  String anBackToBackSameTitle(String muscle, String day) {
    return '$muscle: $day को, लगातार दो दिन';
  }

  @override
  String anBackToBackBody(String sets, String nextSets) {
    return 'लगातार दिनों में $sets और $nextSets से रिकवरी का समय बहुत कम बचता है।';
  }

  @override
  String anPatternTitle(String pattern) {
    return '$pattern नहीं है';
  }

  @override
  String get anPatternBody =>
      'जिस प्लान में बुनियादी मूवमेंट हों, वह शरीर को बराबर ट्रेन करता है।';

  @override
  String anPushPullTitle(String push, String pull) {
    return 'हफ़्ते में पुश $push · पुल $pull';
  }

  @override
  String get anPushPullBody => 'आम गाइडलाइन है कि पुल लगभग पुश जितना हो।';

  @override
  String anQuadHingeTitle(String quad, String hinge) {
    return 'हफ़्ते में घुटने $quad · हिप्स $hinge';
  }

  @override
  String get anQuadHingeBody =>
      'आम गाइडलाइन है कि हिप्स का काम (हिंज, लेग कर्ल) घुटनों के काम (स्क्वाट, लंज, लेग एक्सटेंशन) के करीब रहे।';

  @override
  String anRepsHeavyTitle(String share) {
    return '$share% सेट 1–5 रेप के हैं';
  }

  @override
  String get anRepsHeavyBody =>
      'आपके लक्ष्य के लिए ज़्यादातर सेट 6 या ज़्यादा रेप पर बेहतर हैं। बहुत भारी सेट उतनी ही ग्रोथ के लिए ज़्यादा रिकवरी माँगते हैं।';

  @override
  String get anRepsNoHeavyTitle => 'बड़ी लिफ़्ट पर कोई भारी सेट नहीं';

  @override
  String anRepsFewHeavyTitle(String share) {
    return 'बड़ी लिफ़्ट पर $share% भारी सेट';
  }

  @override
  String get anRepsStrengthBody =>
      'ताकत सबसे ज़्यादा तब बढ़ती है जब जिस लिफ़्ट में ताकत चाहिए उसमें 1–5 रेप के भारी सेट किए जाएँ।';

  @override
  String anKeyLiftMissingTitle(String lift) {
    return '$lift नहीं है';
  }

  @override
  String get anKeyLiftMissingBody =>
      'किसी लिफ़्ट में ताकत बढ़ाने के लिए प्लान में उसका अभ्यास होना चाहिए।';

  @override
  String anKeyLiftTitle(String lift, String sets, String days) {
    return '$lift: हफ़्ते में $days, $sets';
  }

  @override
  String anKeyLiftBody(String sets, String days) {
    return 'हफ़्ते में उस लिफ़्ट के करीब $sets, $days या ज़्यादा में बाँटकर, ताकत बढ़ाते हैं।';
  }

  @override
  String anWorkloadTitle(String day, String sets) {
    return '$day: $sets';
  }

  @override
  String anWorkloadBody(String sets) {
    return 'एक सेशन में करीब $sets के बाद, आखिरी सेट में फ़ोकस और मेहनत घटती है।';
  }

  @override
  String anTimeTitle(String day, String minutes) {
    return '$day: करीब $minutes';
  }

  @override
  String anTimeBody(String minutes) {
    return 'सेशन के लिए आपके पास जो $minutes हैं, उससे लंबा।';
  }

  @override
  String get anProgressionTitle => 'हर हफ़्ता एक जैसा है';

  @override
  String get anProgressionBody =>
      'हफ़्ते-दर-हफ़्ते कुछ नहीं बदलता और प्रोग्रेशन का कोई नियम नहीं है, इसलिए प्लान नहीं बताता कि वज़न या रेप कब बढ़ाएँ।';

  @override
  String anDeloadMissingTitle(String weeks) {
    return '$weeks हफ़्ते, कोई हल्का हफ़्ता नहीं';
  }

  @override
  String get anDeloadMissingBody =>
      'बीच-बीच में हल्का हफ़्ता थकान उतारता है, ताकि कड़े हफ़्तों का फ़ायदा मिलता रहे।';

  @override
  String anDeloadHeavyTitle(String week) {
    return 'हफ़्ता $week मुश्किल से हल्का है';
  }

  @override
  String anDeloadHeavyBody(String share) {
    return 'इसमें उसी मेहनत पर सामान्य हफ़्ते के $share% सेट हैं।';
  }

  @override
  String get anEffortTitle => 'मेहनत का कोई टारगेट नहीं';

  @override
  String get anEffortBody =>
      'किसी सेट में नहीं लिखा कि कितनी मेहनत करनी है, इसलिए पता नहीं चलता कि कब ज़ोर लगाएँ और कब हल्का करें।';

  @override
  String get anOnTargetBody => 'यहाँ कुछ बदलने की ज़रूरत नहीं।';

  @override
  String anFixAddSets(String sets, String muscle) {
    return '$muscle के लिए हफ़्ते में करीब $sets जोड़ें।';
  }

  @override
  String anFixRemoveSets(String sets, String muscle) {
    return '$muscle के लिए हफ़्ते में करीब $sets घटाएँ।';
  }

  @override
  String anFixSpread(String muscle, String days) {
    return '$muscle को हफ़्ते में $days ट्रेन करें: इसके कुछ सेट दूसरे दिन ले जाएँ।';
  }

  @override
  String anFixMoveSets(String sets, String muscle, String day) {
    return '$muscle के करीब $sets $day से दूसरे दिन ले जाएँ।';
  }

  @override
  String anFixSpaceDays(String day, String nextDay, String muscle) {
    return '$day और $nextDay के बीच रेस्ट डे रखें, या $muscle का काम उनमें से एक दिन से हटाएँ।';
  }

  @override
  String anFixSpaceSameDay(String day, String muscle) {
    return 'एक $day और अगले $day के बीच रेस्ट डे रखें, या $muscle का काम उनमें से एक दिन से हटाएँ।';
  }

  @override
  String get anFixPatternSquat => 'स्क्वाट, लेग प्रेस या लंज जोड़ें।';

  @override
  String get anFixPatternHinge =>
      'रोमानियन डेडलिफ़्ट, हिप थ्रस्ट या बैक एक्सटेंशन जोड़ें।';

  @override
  String get anFixPatternHorizontalPush =>
      'बेंच प्रेस, पुश-अप या चेस्ट प्रेस जोड़ें।';

  @override
  String get anFixPatternVerticalPush => 'ओवरहेड प्रेस जोड़ें।';

  @override
  String get anFixPatternHorizontalPull => 'रो जोड़ें।';

  @override
  String get anFixPatternVerticalPull => 'पुल-अप या पुलडाउन जोड़ें।';

  @override
  String anFixMorePull(String sets) {
    return 'हफ़्ते में रो या पुलडाउन के करीब $sets जोड़ें।';
  }

  @override
  String anFixMorePush(String sets) {
    return 'हफ़्ते में प्रेस या पुश-अप के करीब $sets जोड़ें।';
  }

  @override
  String anFixMoreKnee(String sets) {
    return 'हफ़्ते में स्क्वाट, लंज या लेग एक्सटेंशन के करीब $sets जोड़ें।';
  }

  @override
  String anFixMoreHip(String sets) {
    return 'हफ़्ते में हिंज या लेग कर्ल के करीब $sets जोड़ें।';
  }

  @override
  String get anFixModerateReps => 'कुछ सेट 6–12 रेप पर ले जाएँ।';

  @override
  String get anFixHeavyReps => 'बड़ी लिफ़्ट के कुछ सेट भारी करें: 1–5 रेप।';

  @override
  String get anFixLightReps => '13–20 रेप के कुछ हल्के सेट जोड़ें।';

  @override
  String anFixTrimSets(String sets, String day) {
    return '$day से करीब $sets घटाएँ, या इसे दो दिनों में बाँटें।';
  }

  @override
  String anFixTrimMinutes(String minutes, String day) {
    return '$day से करीब $minutes घटाएँ: कम सेट या छोटा रेस्ट।';
  }

  @override
  String get anFixLiftSquat => 'स्क्वाट या उससे मिलती एक्सरसाइज़ जोड़ें।';

  @override
  String get anFixLiftBench => 'बेंच प्रेस या उससे मिलती एक्सरसाइज़ जोड़ें।';

  @override
  String get anFixLiftDeadlift => 'डेडलिफ़्ट या उससे मिलती एक्सरसाइज़ जोड़ें।';

  @override
  String get anFixLiftOverhead =>
      'ओवरहेड प्रेस या उससे मिलती एक्सरसाइज़ जोड़ें।';

  @override
  String anFixLiftSets(String sets, String exercise) {
    return '$exercise को हफ़्ते में करीब $sets तक बढ़ाएँ।';
  }

  @override
  String anFixLiftDays(String exercise, String days) {
    return '$exercise हफ़्ते में $days करें।';
  }

  @override
  String get anFixProgression =>
      'प्रोग्रेशन का नियम तय करें, या बाद के हफ़्ते थोड़े कड़े करें।';

  @override
  String anFixDeload(String weeks) {
    return 'करीब हर $weeks हफ़्ते में एक हल्का हफ़्ता रखें।';
  }

  @override
  String anFixLightenDeload(String week) {
    return 'हफ़्ते $week में करीब एक तिहाई सेट घटाएँ या फ़ेलियर से और पहले रुकें।';
  }

  @override
  String get anFixEffort => 'मुख्य वर्किंग सेट पर RIR तय करें।';

  @override
  String get anSectionSessionVolume => 'हर मसल के सेट';

  @override
  String get anSessionVolumeHint =>
      'इस सेशन में हर मसल के सेट। शेड वहाँ तक है जिसके बाद एक सेशन में और सेट से कम फ़ायदा होता है।';

  @override
  String get anWeeksLegend => 'हल्के रंग के बार हल्के हफ़्ते हैं।';

  @override
  String anDrillTitle(String muscle, String sets) {
    return '$muscle: हफ़्ते में $sets';
  }

  @override
  String get choiceStepperHint => 'बदलने के लिए ऊपर या नीचे स्वाइप करें';

  @override
  String get choiceFilter => 'फ़िल्टर';

  @override
  String choiceFilterLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'फ़िल्टर, $count चालू',
      one: 'फ़िल्टर, $count चालू',
      zero: 'फ़िल्टर',
    );
    return '$_temp0';
  }

  @override
  String get choiceShowing => 'दिख रहा है';

  @override
  String get choiceReset => 'रीसेट करें';

  @override
  String get choicePrevious => 'पिछला';

  @override
  String get choiceNext => 'अगला';

  @override
  String get choiceRangeLightest => 'सबसे हल्का';

  @override
  String get choiceRangeHeaviest => 'सबसे भारी';

  @override
  String get choiceRangeStep => 'कितने के स्टेप';

  @override
  String get choiceRangeAlsoHas => 'ये भी हैं';

  @override
  String get choiceRangeAdd => 'वज़न जोड़ें';

  @override
  String choiceRangeRemove(String weight) {
    return '$weight हटाएँ';
  }

  @override
  String get gymWeightsRange => 'रेंज';

  @override
  String get gymWeightsPickEach => 'एक-एक चुनें';

  @override
  String gymDumbbellPairs(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count जोड़ियाँ',
      one: '$count जोड़ी',
    );
    return '$_temp0';
  }

  @override
  String gymKettlebellCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count केटलबेल',
      one: '$count केटलबेल',
    );
    return '$_temp0';
  }

  @override
  String get gymKettlebellHowMany => 'हर एक कितने';

  @override
  String gymWeightTimes(int count) {
    return '×$count';
  }

  @override
  String gymWeightCountOf(String weight) {
    return '$weight वाले कितने';
  }

  @override
  String get puAvailable => 'अपडेट उपलब्ध';

  @override
  String puVersions(String from, String to) {
    return 'वर्ज़न $from → $to';
  }

  @override
  String puVersionTo(String to) {
    return 'वर्ज़न $to';
  }

  @override
  String puTitle(String program) {
    return '$program अपडेट करें';
  }

  @override
  String get puStays =>
      'लॉग किए वर्कआउट, आपके नोट और आपके लगाए वीडियो बने रहेंगे। आपकी बदली हुई एक्सरसाइज़ रहेंगी और उन्हें नए सेट मिलेंगे।';

  @override
  String get puStaysEdited =>
      'इस प्लान में आपके अपने बदलाव बने रहेंगे। लॉग किए वर्कआउट, आपके नोट और आपके लगाए वीडियो भी। आपकी बदली हुई एक्सरसाइज़ रहेंगी और उन्हें नए सेट मिलेंगे।';

  @override
  String get puLosesEdits =>
      'आपकी कॉपी और नया वर्ज़न मिलाए नहीं जा सकते। अपडेट करने पर प्लान में आपके अपने बदलाव हट जाएँगे। लॉग किए वर्कआउट, आपके नोट, आपके लगाए वीडियो और जो एक्सरसाइज़ अब भी प्लान में हैं उनके बदलाव बने रहेंगे।';

  @override
  String get puOwn => 'नए वर्ज़न में नहीं';

  @override
  String get puOwnHint => 'टिक की हुई एक्सरसाइज़ आपके प्लान में रहेंगी।';

  @override
  String get puChanges => 'क्या बदलेगा';

  @override
  String get puChangesHint =>
      'किसी एक्सरसाइज़ को वैसा ही रखने के लिए टिक हटाएँ।';

  @override
  String get puNoChanges => 'किसी एक्सरसाइज़, सेट या नोट में फ़र्क नहीं है।';

  @override
  String get puUpdate => 'प्रोग्राम अपडेट करें';

  @override
  String get puReplace => 'मेरा वर्ज़न बदलें';

  @override
  String get puReplaceTitle => 'अपना वर्ज़न बदलें?';

  @override
  String puReplaceBody(String program) {
    return '$program में आपके अपने बदलाव मिट जाएँगे। इसे वापस नहीं लाया जा सकता।';
  }

  @override
  String get puKeep => 'मेरा वर्ज़न रखें';

  @override
  String puUpdated(String program) {
    return '$program अपडेट हुआ';
  }

  @override
  String get puNotUpdated => 'इस बीच प्लान बदल गया। कुछ अपडेट नहीं हुआ।';

  @override
  String get puEveryWeek => 'हर हफ़्ते';

  @override
  String puWeeks(int count, String weeks) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'हफ़्ते $weeks',
      one: 'हफ़्ता $weeks',
    );
    return '$_temp0';
  }

  @override
  String puFromTo(String what, String from, String to) {
    return '$what $from → $to';
  }

  @override
  String get puWeekCount => 'हफ़्ते';

  @override
  String get puPercent => '1RM का %';

  @override
  String get puReps => 'रेप';

  @override
  String get puWarmups => 'वॉर्म-अप';

  @override
  String get puRest => 'रेस्ट';

  @override
  String get puAdded => 'जोड़ा गया';

  @override
  String get puRemoved => 'हटाया गया';

  @override
  String puReplacedBy(String exercise) {
    return 'इसकी जगह $exercise';
  }

  @override
  String get puRestChanged => 'रेस्ट बदलेगा';

  @override
  String get puWarmupsChanged => 'वॉर्म-अप सेट बदलेंगे';

  @override
  String get puTechniqueChanged => 'आखिरी सेट की तकनीक बदलेगी';

  @override
  String get puSubstitutesChanged => 'वैकल्पिक एक्सरसाइज़ बदलेंगी';

  @override
  String get puOtherChanged => 'क्रम, सुपरसेट या लॉग करने का तरीका बदलेगा';

  @override
  String puNotes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count एक्सरसाइज़ के नोट के शब्द बदलेंगे।',
      one: '$count एक्सरसाइज़ के नोट के शब्द बदलेंगे।',
    );
    return '$_temp0';
  }

  @override
  String puVideos(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count एक्सरसाइज़ का वीडियो बदलेगा।',
      one: '$count एक्सरसाइज़ का वीडियो बदलेगा।',
    );
    return '$_temp0';
  }

  @override
  String puRenamed(String from, String to) {
    return '$from का नाम अब $to है।';
  }

  @override
  String bpWeekPager(String unit, int week, int total) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'साइकल',
      'other': 'हफ़्ता',
    });
    return '$total में से $_temp0 $week';
  }

  @override
  String get chartRange1M => '1 महीना';

  @override
  String get chartRange3M => '3 महीने';

  @override
  String get chartRange6M => '6 महीने';

  @override
  String get chartRange1Y => '1 साल';

  @override
  String get chartRangeAll => 'सभी';

  @override
  String get bodyChartRangeTooFew =>
      'इस अवधि में वज़न की दो से कम एंट्रियाँ हैं। लंबी अवधि चुनें।';

  @override
  String get libFilterShow => 'दिखाएँ';

  @override
  String libFilterOnlyGym(String gym) {
    return 'सिर्फ़ जो $gym में है';
  }

  @override
  String libFilterGymHides(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count एक्सरसाइज़ छिपाता है',
      one: '$count एक्सरसाइज़ छिपाता है',
      zero: 'यहाँ कुछ नहीं छिपता',
    );
    return '$_temp0';
  }

  @override
  String thProgramSpot(String unit, String program, int week, int day) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'साइकल',
      'other': 'हफ़्ता',
    });
    return '$program · $_temp0 $week · दिन $day';
  }

  @override
  String thProgramDay(String program, int day) {
    return '$program · दिन $day';
  }

  @override
  String thWeekDay(String unit, int week, int day) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'साइकल',
      'other': 'हफ़्ता',
    });
    return '$_temp0 $week · दिन $day';
  }

  @override
  String get thPlannedEyebrow => 'आज का प्लान';

  @override
  String thAboutMinutes(int minutes) {
    return 'करीब $minutes मिनट';
  }

  @override
  String thMoreExercises(int count) {
    return 'और $count अन्य';
  }

  @override
  String thAlsoToday(String what) {
    return 'आज यह भी: $what';
  }

  @override
  String get thDoSomethingElse => 'कुछ और करें';

  @override
  String get thTrainAnyway => 'फिर भी ट्रेन करें';

  @override
  String get thStart => 'शुरू करें';

  @override
  String thInsteadOf(String name) {
    return '$name की जगह';
  }

  @override
  String get thInsteadOfRest => 'रेस्ट डे पर ट्रेन करें';

  @override
  String thStaysPlanned(String name) {
    return 'जब तक आप इसे छोड़ते नहीं, $name प्लान में रहेगा।';
  }

  @override
  String get thOptSmart => 'स्मार्ट वर्कआउट';

  @override
  String get thOptSmartBody => 'रिकवर हो चुकी मसल्स से आज के लिए बना';

  @override
  String get thOptRoutine => 'कोई रूटीन';

  @override
  String get thOptRoutineNone => 'बनाएँ, या टेम्प्लेट से शुरू करें';

  @override
  String get thOptOtherDay => 'इस हफ़्ते का दूसरा दिन';

  @override
  String get thOptCardio => 'कार्डियो';

  @override
  String get thOptCardioBody => 'रन, राइड, रो और भी बहुत कुछ';

  @override
  String get thOptEmpty => 'खाली वर्कआउट';

  @override
  String get thOptEmptyBody => 'करते-करते एक्सरसाइज़ जोड़ें';

  @override
  String get thOptSkip => 'यह दिन छोड़ें';

  @override
  String thAndMore(String names, int count) {
    return '$names और $count अन्य';
  }

  @override
  String get thInProgress => 'चल रहा है';

  @override
  String thExercisesOf(int done, int total) {
    return '$total में से $done एक्सरसाइज़';
  }

  @override
  String thSetsOf(int done, int total) {
    return '$total में से $done सेट';
  }

  @override
  String get thNext => 'अगला';

  @override
  String thElapsed(int minutes) {
    return '$minutes मिनट';
  }

  @override
  String get thEndWorkout => 'वर्कआउट खत्म करें';

  @override
  String get thEndTitle => 'यह वर्कआउट खत्म करें?';

  @override
  String get thEndBody =>
      'लॉग किया सब कुछ सेव रहेगा। आप सारांश से इसे फिर भी बदल सकते हैं।';

  @override
  String get thEndConfirm => 'वर्कआउट खत्म करें';

  @override
  String get dsDoneToday => 'आज हो गया';

  @override
  String dsTotal(String facts) {
    return 'कुल: $facts';
  }

  @override
  String dsSessions(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count सेशन',
      one: '$count सेशन',
    );
    return '$_temp0';
  }

  @override
  String dsRecords(int count, String names) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count रिकॉर्ड: $names',
      one: '$count रिकॉर्ड: $names',
    );
    return '$_temp0';
  }

  @override
  String thUpNext(String when) {
    return 'अगला · $when';
  }

  @override
  String get thRestEyebrow => 'रेस्ट डे';

  @override
  String get thRestTitle => 'रिकवर करें और ज़्यादा ताकत से लौटें';

  @override
  String get thRestBody =>
      'रिकवरी भी ट्रेनिंग का हिस्सा है। अतिरिक्त सेशन से ज़्यादा नींद और वॉक मदद करते हैं।';

  @override
  String get thPartLegs => 'लेग्स';

  @override
  String get thPartPush => 'चेस्ट, शोल्डर, ट्राइसेप्स';

  @override
  String get thPartPull => 'बैक और बाइसेप्स';

  @override
  String get thReadyFresh => 'रिकवर';

  @override
  String get thReadyAlmost => 'लगभग रिकवर';

  @override
  String get thReadyToday => 'आज बाद में तैयार';

  @override
  String get thReadyTomorrow => 'कल तैयार';

  @override
  String thReadyOn(String weekday) {
    return '$weekday को तैयार';
  }

  @override
  String get thNothingEyebrow => 'आज कुछ प्लान नहीं';

  @override
  String get thNothingTitle => 'मन हो तो ट्रेन करें';

  @override
  String get thStartSmart => 'स्मार्ट वर्कआउट शुरू करें';

  @override
  String thSmartAbout(String title, int minutes) {
    return '$title · करीब $minutes मिनट';
  }

  @override
  String get thRoutinesTitle => 'या आपका कोई रूटीन';

  @override
  String thAllRoutines(int count) {
    return 'सभी $count';
  }

  @override
  String get thStartEmpty => 'खाली वर्कआउट शुरू करें';

  @override
  String get thWelcome => 'स्वागत है';

  @override
  String get thFirstTitle => 'चलिए आपका पहला वर्कआउट करें';

  @override
  String get thFirstBody =>
      'तैयार प्रोग्राम चुनें और “आज” दिखाएगा कि हर दिन क्या ट्रेन करना है।';

  @override
  String get thPickProgram => 'प्रोग्राम चुनें';

  @override
  String thCycleWorkouts(int done, int planned) {
    String _temp0 = intl.Intl.pluralLogic(
      planned,
      locale: localeName,
      other: 'इस साइकल में $planned में से $done वर्कआउट',
      one: 'इस साइकल में $planned में से $done वर्कआउट',
    );
    return '$_temp0';
  }

  @override
  String thLiftingDays(int done, int planned) {
    return 'वेट ट्रेनिंग के $planned में से $done दिन';
  }

  @override
  String thLiftingDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'वेट ट्रेनिंग के $count दिन',
      one: 'वेट ट्रेनिंग के $count दिन',
    );
    return '$_temp0';
  }

  @override
  String thCardioOf(int done, int target) {
    return '$done/$target मिनट कार्डियो';
  }

  @override
  String thCardioMinutes(int minutes) {
    return '$minutes मिनट कार्डियो';
  }

  @override
  String get thLegsRecovering => 'लेग्स रिकवर हो रही हैं';

  @override
  String get thLegsFresh => 'लेग्स रिकवर हैं';

  @override
  String get thUpperRecovering => 'अपर बॉडी रिकवर हो रही है';

  @override
  String get thUpperFresh => 'अपर बॉडी रिकवर है';

  @override
  String thStripDay(String day, String state) {
    return '$day: $state';
  }

  @override
  String get thStripTrained => 'ट्रेनिंग हुई';

  @override
  String get thStripLifting => 'वेट ट्रेनिंग का प्लान';

  @override
  String get thStripCardio => 'कार्डियो का प्लान';

  @override
  String get thStripFree => 'कुछ प्लान नहीं';

  @override
  String get cardioYourWeek => 'आपका हफ़्ता';

  @override
  String get cardioWeeklyTarget => 'हफ़्ते का टारगेट';

  @override
  String get cardioTargetNone => 'कोई नहीं';

  @override
  String get cardioNoCardioPlanned => 'आपके लिए कोई कार्डियो प्लान नहीं';

  @override
  String get cardioAfterLifting => 'वेट ट्रेनिंग के बाद';

  @override
  String get cardioAfterLiftingHint =>
      'वेट ट्रेनिंग के दिन के अंत में छोटा आसान ब्लॉक';

  @override
  String get cardioStandalone => 'अलग सेशन';

  @override
  String get cardioStandaloneHint => 'बिना वेट ट्रेनिंग वाले दिनों में';

  @override
  String get cardioShapeLength => 'अवधि';

  @override
  String get cardioShapeActivity => 'एक्टिविटी';

  @override
  String cardioSettingsRowSubtitle(int minutes, String shapes) {
    return 'हफ़्ते में $minutes मिनट · $shapes';
  }

  @override
  String get cardioShapesBoth => 'वेट ट्रेनिंग के बाद + अलग';

  @override
  String get cardioShapesAfter => 'वेट ट्रेनिंग के बाद';

  @override
  String get cardioShapesStandalone => 'अलग';

  @override
  String get cardioSettingsRowNone => 'कोई कार्डियो प्लान नहीं';

  @override
  String get wpReasonAfterLifting =>
      'वेट ट्रेनिंग के बाद आसान कूल-डाउन: शरीर पहले से गर्म है, इसलिए वॉर्म-अप नहीं।';

  @override
  String get cardioWhyAfterLifting =>
      'आज की वेट ट्रेनिंग के बाद छोटा आसान ब्लॉक: बिना वॉर्म-अप, सीधे ज़ोन 2।';

  @override
  String wpPlusCardio(int minutes) {
    return '+ $minutes मिनट कार्डियो';
  }

  @override
  String get daWhyAfterLifting =>
      'वेट ट्रेनिंग के बाद का आसान ब्लॉक अभी बाकी है।';

  @override
  String get gymWeightBands => 'रेज़िस्टेंस बैंड';

  @override
  String get gymBandsUnlisted => 'दर्ज नहीं · कोई भी रंग';

  @override
  String gymBandsSummary(int count, String from, String to) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count बैंड · $from से $to',
      one: '$count बैंड · $from से $to',
    );
    return '$_temp0';
  }

  @override
  String get gymBandsHint =>
      'सबसे हल्का पहले। क्रम बदलने के लिए खींचें: यही क्रम सबसे आसान से सबसे मुश्किल तक की सीढ़ी है।';

  @override
  String get gymBandsEmpty =>
      'कोई बैंड दर्ज नहीं। जब तक आप अपने बैंड न डालें, सेट सादे रंगों में से चुनते हैं।';

  @override
  String get gymBandsStartPower => 'पावर बैंड';

  @override
  String get gymBandsStartMini => 'मिनी बैंड';

  @override
  String get gymBandsStartFrom => 'आम सेट से शुरू करें';

  @override
  String get gymBandAdd => 'बैंड जोड़ें';

  @override
  String get gymBandsSort => 'रेज़िस्टेंस से क्रम लगाएँ';

  @override
  String get gymBandsClear => 'सूची साफ़ करें';

  @override
  String gymBandEdit(String band) {
    return '$band बदलें';
  }

  @override
  String get gymBandColour => 'रंग';

  @override
  String get gymBandName => 'नाम';

  @override
  String get gymBandNameHint => 'वैकल्पिक, जैसे लाइट या 41 mm';

  @override
  String gymBandResistance(String unit) {
    return 'रेज़िस्टेंस ($unit)';
  }

  @override
  String get gymBandResistanceHint =>
      'वैकल्पिक। बैंड पर अक्सर रेंज लिखी होती है; एक मान भी चलेगा।';

  @override
  String get gymBandFrom => 'से';

  @override
  String get gymBandTo => 'तक';

  @override
  String get gymBandCount => 'कितने';

  @override
  String get gymBandRemove => 'बैंड हटाएँ';

  @override
  String gymBandRange(String from, String to) {
    return '$from–$to';
  }

  @override
  String get choiceGymBands => 'इस जिम के बैंड';

  @override
  String get choiceGymBandsAssist => 'जिम के बैंड, मदद के लिए';

  @override
  String get choiceGymBandsResist => 'जिम के बैंड, लोड के रूप में';

  @override
  String get choiceGymBandsHelp =>
      'हर सेट उस जिम के बैंड में से एक चुनता है जहाँ आप ट्रेन करते हैं, सबसे हल्के से सबसे भारी तक। जिस जिम में बैंड दर्ज नहीं, वहाँ सादे रंग मिलते हैं।';

  @override
  String get bandRoleTitle => 'बैंड का काम';

  @override
  String get bandRoleAssists => 'मदद करता है';

  @override
  String get bandRoleResists => 'लोड है';

  @override
  String get bandRoleAssistsHelp =>
      'हल्का बैंड ज़्यादा मुश्किल है; बिना बैंड सबसे मुश्किल।';

  @override
  String get bandRoleResistsHelp =>
      'भारी बैंड ज़्यादा मुश्किल है। हर सेट में एक बैंड।';

  @override
  String get bandTarget => 'टारगेट बैंड';

  @override
  String get bandTargetNone => 'कोई नहीं';

  @override
  String bandTargetSummary(String band) {
    return '$band बैंड';
  }

  @override
  String get choiceUseOwnList => 'इसकी जगह अपनी सूची लें';

  @override
  String bandEstimatedLoad(String weight) {
    return '≈ $weight अनुमानित';
  }

  @override
  String get cardioPhaseHaptics => 'फ़ेज़ बदलने पर वाइब्रेट करें';

  @override
  String get cardioPhaseHapticsHint =>
      'कार्डियो सेशन के अगले फ़ेज़ में जाने पर फ़ोन और Apple Watch पर तेज़ वाइब्रेशन।';

  @override
  String get cardioPhaseCues => 'फ़ेज़ का बदलाव दिखाएँ और सुनाएँ';

  @override
  String get cardioPhaseCuesHint =>
      '3 सेकंड का काउंटडाउन और पूरी स्क्रीन का बैनर, रेस्ट टाइमर की आवाज़ के साथ।';

  @override
  String cardioPhaseOf(int phase, int phases) {
    return 'फ़ेज़ $phase/$phases';
  }

  @override
  String cardioRoundOf(int round, int rounds) {
    return 'राउंड $round/$rounds';
  }

  @override
  String get cardioPhaseLeft => 'बाकी';

  @override
  String cardioPhaseThen(String phase) {
    return 'फिर $phase';
  }

  @override
  String get cardioPhaseLast => 'आखिरी फ़ेज़';

  @override
  String get cardioPhaseByHand => 'हो जाने पर “अगला” टैप करें';

  @override
  String get cardioPhaseRestart => 'फ़ेज़ फिर शुरू करें';

  @override
  String get cardioPhaseRestarted => 'फ़ेज़ फिर शुरू हुआ';

  @override
  String get cardioPhaseTimeline => 'सेशन';

  @override
  String cardioPhaseToGo(String time) {
    return '$time बाकी';
  }

  @override
  String get cardioPhaseNow => 'अभी';

  @override
  String cardioPhaseStartsIn(String phase) {
    return '$phase शुरू होने में';
  }

  @override
  String cardioPhaseStarted(String phase) {
    return 'अभी: $phase';
  }

  @override
  String get cardioLiveFullScreen => 'पूरी स्क्रीन';

  @override
  String get cardioLiveFullScreenHint =>
      'खत्म करने पर समय, दूरी और हार्ट रेट अगले सेट में सेव होते हैं।';

  @override
  String get devicesHeartFrom => 'हार्ट रेट कहाँ से';

  @override
  String devicesHeartUsing(String device) {
    return '$device इस्तेमाल में';
  }

  @override
  String devicesHeartFallback(String primary, String device) {
    return '$primary से डेटा नहीं आ रहा · $device इस्तेमाल में';
  }

  @override
  String get devicesHeartNone => 'हार्ट रेट नहीं आ रहा';

  @override
  String get devicesHeartInUse => 'इस्तेमाल में हार्ट रेट';

  @override
  String get tabWellness => 'वेलनेस';

  @override
  String get profileExercisesHint => 'लाइब्रेरी, आपकी अपनी एक्सरसाइज़, वीडियो';

  @override
  String get wlRowOff => 'बंद';

  @override
  String get wlRowOn => 'चालू';

  @override
  String wlRowOnWith(String store) {
    return 'चालू · $store';
  }

  @override
  String get wlPageOn => 'सब कुछ एक जगह';

  @override
  String get wlPageOff => 'बंद';

  @override
  String get wlMasterOnHint =>
      '“आज” में रेडीनेस, नींद और सोरनेस, और वेलनेस टैब';

  @override
  String get wlMasterOffHint =>
      'बंद: “आज” में कोई कार्ड नहीं और वेलनेस टैब नहीं';

  @override
  String get wlGroupConnections => 'कनेक्शन';

  @override
  String get wlGroupToday => '“आज” में';

  @override
  String get wlGroupTab => 'वेलनेस टैब में';

  @override
  String get wlGroupSleep => 'नींद';

  @override
  String get wlGroupData => 'डेटा';

  @override
  String get wlSyncHint =>
      'वर्कआउट और वज़न लिखता है; नींद और दिल का डेटा पढ़ता है';

  @override
  String get wlSyncHintOff => 'आपके वर्कआउट और वज़न लिखना जारी रहेगा';

  @override
  String get wlAllowAction => 'अनुमति दें';

  @override
  String get wlSoreness => 'सोरनेस';

  @override
  String get wlSorenessHint => 'मसल्स जो अभी रिकवर हो रही हैं';

  @override
  String get wlScores => 'रेडीनेस और नींद के स्कोर';

  @override
  String get wlScoresHint => 'बंद करने पर दोनों छिप जाते हैं, “आज” में भी';

  @override
  String get wlTrainingLoad => 'ट्रेनिंग लोड';

  @override
  String get wlTrainingLoadHint => 'स्ट्रेन डायल और लोड कार्ड';

  @override
  String get wlShownWithActivity =>
      'जब आपकी लॉग या इम्पोर्ट की हुई एक्टिविटी हो, तब दिखता है';

  @override
  String get wlMuscleRecovery => 'मसल रिकवरी';

  @override
  String get wlBiomarkers => 'बायोमार्कर';

  @override
  String get wlBodyWeightOnly => 'वॉच के बिना सिर्फ़ शरीर का वज़न';

  @override
  String get wlNeedsWatch => 'वॉच चाहिए';

  @override
  String get wlSleepGoal => 'नींद का लक्ष्य';

  @override
  String get wlSleepGoalBody =>
      'आम रात में आप कितनी नींद चाहते हैं। ट्रेनिंग और नींद की कमी इसमें जुड़ती है।';

  @override
  String get wlSleepGoalSteps => '15 मिनट के स्टेप · 6 से 10 घंटे';

  @override
  String wlHours(int hours) {
    return '$hours घं॰';
  }

  @override
  String wlHoursMinutes(int hours, String minutes) {
    return '$hours घं॰ $minutes';
  }

  @override
  String wlDuration(int hours, String minutes) {
    return '$hours घं॰ $minutes मि॰';
  }

  @override
  String wlMinutes(int minutes) {
    return '$minutes मिनट';
  }

  @override
  String get wlDone => 'हो गया';

  @override
  String get wlReadiness => 'रेडीनेस';

  @override
  String get wlSleep => 'नींद';

  @override
  String get wlStrain => 'स्ट्रेन';

  @override
  String get wlNoData => 'कोई डेटा नहीं';

  @override
  String get wlNeedsAccess => 'अनुमति चाहिए';

  @override
  String get wlLearning => 'सीख रहा है';

  @override
  String get wlNotScored => 'अभी स्कोर नहीं';

  @override
  String wlAsleep(String time) {
    return 'नींद $time';
  }

  @override
  String wlLearningCount(int nights, int total) {
    return '$nights/$total';
  }

  @override
  String get wlNoSleepLastNight => 'पिछली रात की नींद का डेटा नहीं';

  @override
  String get wlNoSleepThatNight => 'उस रात की नींद का डेटा नहीं';

  @override
  String wlLearningOf(int nights, int total) {
    return 'आपका सामान्य सीख रहा है: $total में से $nights रातें';
  }

  @override
  String wlStrainPoints(int points) {
    String _temp0 = intl.Intl.pluralLogic(
      points,
      locale: localeName,
      other: '$points लोड पॉइंट',
      one: '$points लोड पॉइंट',
    );
    return '$_temp0';
  }

  @override
  String wlStrainSub(int points) {
    String _temp0 = intl.Intl.pluralLogic(
      points,
      locale: localeName,
      other: '$points पॉइंट',
      one: '$points पॉइंट',
    );
    return '$_temp0';
  }

  @override
  String get wlNothingYet => 'आज अभी कुछ नहीं';

  @override
  String get wlRestDay => 'रेस्ट का दिन';

  @override
  String get wlAddTitle => 'नींद और रेडीनेस जोड़ें';

  @override
  String get wlAddBody =>
      'हर सुबह रेडीनेस और नींद का स्कोर, और कम वाले दिन हल्के सेशन का सुझाव।';

  @override
  String wlConnect(String store) {
    return '$store कनेक्ट करें';
  }

  @override
  String get wlConnectNote =>
      'सिर्फ़ पढ़ने के लिए। आपके अकाउंट में तभी जाता है जब आप उसे चालू करें।';

  @override
  String get wlNewTitle => 'नया: नींद और रेडीनेस';

  @override
  String wlNewBody(String store) {
    return 'आपके वर्कआउट पहले से $store के साथ सिंक होते हैं। नींद और दिल के डेटा की अनुमति दें, और Sore Today आपकी रात और सुबह को स्कोर देगा।';
  }

  @override
  String get wlStatusCalibrating => 'कैलिब्रेट हो रहा है';

  @override
  String get wlStatusBelow => 'सामान्य से कम';

  @override
  String get wlStatusSteady => 'स्थिर';

  @override
  String get wlStatusBuilding => 'बढ़ रहा है';

  @override
  String get wlStatusPushing => 'ज़ोर वाला हफ़्ता';

  @override
  String get wlStatusOverreaching => 'हद से ज़्यादा';

  @override
  String get wlLineCalibrating =>
      'आपका सामान्य हफ़्ता सीख रहा है: इसमें 4 हफ़्ते और ट्रेनिंग के 8 दिन लगते हैं।';

  @override
  String get wlLineBelow => 'आपके सामान्य हफ़्ते से कम।';

  @override
  String get wlLineSteady => 'आपका लेवल बना हुआ है।';

  @override
  String get wlLineBuilding =>
      'सामान्य से थोड़ा ज़्यादा: प्रोग्रेस यहीं से आती है।';

  @override
  String get wlLinePushing => 'बड़ा हफ़्ता; नींद और रेडीनेस पर ध्यान दें।';

  @override
  String get wlLineOverreaching => 'आपके सामान्य हफ़्ते से बहुत ऊपर।';

  @override
  String wlLoadWeek(int points, String ratio) {
    String _temp0 = intl.Intl.pluralLogic(
      points,
      locale: localeName,
      other: '7 दिनों में $points पॉइंट · आपके सामान्य हफ़्ते का ×$ratio',
      one: '7 दिनों में $points पॉइंट · आपके सामान्य हफ़्ते का ×$ratio',
    );
    return '$_temp0';
  }

  @override
  String wlLoadWeekPlain(int points) {
    String _temp0 = intl.Intl.pluralLogic(
      points,
      locale: localeName,
      other: '7 दिनों में $points पॉइंट',
      one: '7 दिनों में $points पॉइंट',
    );
    return '$_temp0';
  }

  @override
  String wlUsualMark(int points) {
    return 'सामान्य $points';
  }

  @override
  String wlLiftingPoints(int points) {
    return 'वेट ट्रेनिंग $points';
  }

  @override
  String wlCardioPoints(int points) {
    return 'कार्डियो $points';
  }

  @override
  String wlLastNight(String from, String to) {
    return 'पिछली रात $from – $to';
  }

  @override
  String get wlHrv => 'HRV';

  @override
  String get wlNightHr => 'रात का हार्ट रेट';

  @override
  String get wlBreathing => 'साँस';

  @override
  String get wlSpo2 => 'SpO₂';

  @override
  String get wlTemperature => 'तापमान';

  @override
  String get wlTimeAsleep => 'नींद का समय';

  @override
  String get wlBodyWeight => 'शरीर का वज़न';

  @override
  String get wlVo2max => 'VO₂ max';

  @override
  String get wlSteps => 'कदम';

  @override
  String get wlActiveEnergy => 'एक्टिव एनर्जी';

  @override
  String get wlTyped => 'खुद डाला';

  @override
  String get wlStrainLoadTitle => 'स्ट्रेन और लोड';

  @override
  String wlScaleLine(int points, int reads) {
    return 'आपका सामान्य ट्रेनिंग दिन $points पॉइंट का है, इसलिए वैसा दिन $reads दिखता है।';
  }

  @override
  String get wlScaleDefault =>
      'जब तक 6 हफ़्तों में ट्रेनिंग के 6 दिन नहीं होते, स्ट्रेन 75 का पैमाना लेता है: 75 पॉइंट का दिन 63 दिखता है।';

  @override
  String get wlStrainInfo =>
      'स्ट्रेन दिन की ट्रेनिंग है, लोड पॉइंट में: हर वर्किंग सेट के 3, आसान सेट के 1.5, और कार्डियो का हर मिनट अपने हार्ट रेट ज़ोन के हिसाब से। इसे आपके सामान्य ट्रेनिंग दिन के हिसाब से ढाला जाता है, इसलिए ज़्यादातर लोगों का वैसा दिन करीब 60 दिखता है।';

  @override
  String get wlLoadInfo =>
      'ट्रेनिंग लोड पिछले 7 दिनों के लोड पॉइंट हैं, आपके सामान्य हफ़्ते (पिछले 6 हफ़्ते ÷ 6) के मुकाबले। यह हफ़्ते का हाल बताता है; कोई भविष्यवाणी नहीं करता।';

  @override
  String get wlSessions => 'आज';

  @override
  String wlHardSets(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count हार्ड सेट × 3',
      one: '$count हार्ड सेट × 3',
    );
    return '$_temp0';
  }

  @override
  String wlEasySets(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count आसान सेट × 1.5',
      one: '$count आसान सेट × 1.5',
    );
    return '$_temp0';
  }

  @override
  String wlZoneMinutes(int minutes, int zone, String weight) {
    return 'ज़ोन $zone में $minutes मिनट × $weight';
  }

  @override
  String wlCardioMinutes(int minutes, String weight) {
    return '$minutes मिनट × $weight';
  }

  @override
  String get wlLoadPoints => 'लोड पॉइंट';

  @override
  String wlTotalPoints(int points) {
    return '= $points';
  }

  @override
  String get wlNoTraining => 'इस दिन कोई ट्रेनिंग नहीं।';

  @override
  String wlLoadAgainst(int points, int usual) {
    String _temp0 = intl.Intl.pluralLogic(
      points,
      locale: localeName,
      other:
          'पिछले 7 दिनों में $points पॉइंट, आपका सामान्य हफ़्ता $usual का है।',
      one: 'पिछले 7 दिनों में $points पॉइंट, आपका सामान्य हफ़्ता $usual का है।',
    );
    return '$_temp0';
  }

  @override
  String get wlSixWeeks => '6 हफ़्ते';

  @override
  String get wlBlocks => '7 दिन के ब्लॉक';

  @override
  String get wlUsualWeek => 'सामान्य हफ़्ता';

  @override
  String get wlLifting => 'वेट ट्रेनिंग';

  @override
  String get wlCardio => 'कार्डियो';

  @override
  String get wlSetsPerMuscle => 'हर मसल के सेट';

  @override
  String get wlInProgress => '“प्रोग्रेस” में';

  @override
  String get wlWorkout => 'वर्कआउट';

  @override
  String get wlSorenessOverline => 'सोरनेस';

  @override
  String wlRecovering(String muscles) {
    return 'रिकवर हो रही हैं: $muscles';
  }

  @override
  String wlFromWorkouts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'आपके पिछले $count वर्कआउट से',
      one: 'आपके पिछले $count वर्कआउट से',
    );
    return '$_temp0';
  }

  @override
  String get wlExportNote =>
      'फ़ाइल में आपका हेल्थ डेटा है: नींद, दिल, चेक-इन और रेडीनेस।';

  @override
  String get wlInfo => 'यह क्या है?';

  @override
  String get ciOverline => 'चेक-इन';

  @override
  String get ciPastOverline => 'इस दिन का चेक-इन नहीं';

  @override
  String get ciThreeQuestions => 'तीन सवाल';

  @override
  String get ciQuestion => 'आज सुबह कैसा लग रहा है?';

  @override
  String ciPastQuestion(String weekday) {
    return '$weekday की सुबह कैसा लगा था?';
  }

  @override
  String get ciBody => 'कितनी सोरनेस, कितना आराम और कितना तनाव है।';

  @override
  String get ciBodyNight =>
      'कितनी सोरनेस, कितना आराम और कितना तनाव है, और नींद का समय।';

  @override
  String get ciCheckIn => 'चेक-इन करें';

  @override
  String get ciNotToday => 'आज नहीं';

  @override
  String get ciAdd => 'चेक-इन जोड़ें';

  @override
  String get ciLeaveEmpty => 'खाली छोड़ें';

  @override
  String get ciSheetTitle => 'सुबह का चेक-इन';

  @override
  String get ciTodayTitle => 'आज का चेक-इन';

  @override
  String ciAnsweredAt(String time) {
    return '$time पर जवाब दिया';
  }

  @override
  String get ciChangeAnyTime => 'आज कभी भी बदलें।';

  @override
  String get ciLastNight => 'पिछली रात';

  @override
  String get ciClear => 'साफ़ करें';

  @override
  String get ciBedtime => 'सोने का समय';

  @override
  String get ciWakeTime => 'उठने का समय';

  @override
  String get ciSetTime => 'समय चुनें';

  @override
  String get ciNightHint =>
      'वॉच से रात का डेटा नहीं: नींद का समय डालें, या रहने दें।';

  @override
  String ciInBed(String time) {
    return 'बिस्तर में $time';
  }

  @override
  String get ciSleepQuality => 'नींद की क्वालिटी';

  @override
  String get ciQualityLow => '1 खराब';

  @override
  String get ciQualityHigh => '5 बहुत अच्छी';

  @override
  String get ciSoreness => 'सोरनेस';

  @override
  String get ciSorenessLow => '1 बिल्कुल नहीं';

  @override
  String get ciSorenessHigh => '5 बहुत ज़्यादा';

  @override
  String get ciRested => 'आराम';

  @override
  String get ciRestedQuestion => 'कितना आराम मिला?';

  @override
  String get ciRestedLow => '1 थकान भरा';

  @override
  String get ciRestedHigh => '5 तरोताज़ा';

  @override
  String get ciStress => 'तनाव';

  @override
  String get ciStressLow => '1 शांत';

  @override
  String get ciStressHigh => '5 बहुत तनाव';

  @override
  String get ciHeart => 'रेस्टिंग हार्ट रेट या HRV';

  @override
  String get ciOptional => 'वैकल्पिक';

  @override
  String get ciRestingHr => 'रेस्टिंग हार्ट रेट';

  @override
  String get ciBpm => 'bpm';

  @override
  String get ciHrv => 'HRV';

  @override
  String get ciMs => 'ms';

  @override
  String ciRange(int low, int high) {
    return '$low से $high';
  }

  @override
  String get ciSave => 'सेव करें';

  @override
  String get ciConfirmTitle => 'क्या यह सही है?';

  @override
  String ciConfirmShort(String from, String to, String length) {
    return '$from से $to यानी $length की नींद। एक घंटे से कम होना दुर्लभ है: उठने का समय जाँचें।';
  }

  @override
  String ciConfirmLong(String from, String to, String length) {
    return '$from से $to यानी $length की नींद। 14 घंटे से ज़्यादा होना दुर्लभ है: सोने का समय जाँचें।';
  }

  @override
  String get ciChange => 'बदलें';

  @override
  String get ciConfirmSave => 'हाँ, सेव करें';

  @override
  String get ciAnswersTitle => 'आज सुबह का चेक-इन';

  @override
  String get ciPastAnswersTitle => 'उस सुबह का चेक-इन';

  @override
  String ciOfFive(int value) {
    return '$value/5';
  }

  @override
  String get ciOfFiveSuffix => '/5';

  @override
  String ciNightLine(String from, String to, String length) {
    return 'लॉग की हुई रात $from – $to, बिस्तर में $length';
  }

  @override
  String ciQualityLine(String answer) {
    return 'क्वालिटी $answer';
  }

  @override
  String ciTypedHr(int bpm) {
    return 'रेस्टिंग हार्ट रेट $bpm bpm';
  }

  @override
  String ciTypedHrv(int ms) {
    return 'HRV $ms ms';
  }

  @override
  String ciYouSaid(String answer) {
    return 'आज सुबह आपका जवाब: $answer';
  }

  @override
  String get wlDailyCheckIn => 'रोज़ का चेक-इन';

  @override
  String get wlDailyCheckInHint => 'सोरनेस, आराम, तनाव: हर सुबह तीन टैप';

  @override
  String get wlCheckInShown => 'चेक-इन';

  @override
  String get wlCheckInShownHint => 'आज सुबह के जवाब';

  @override
  String wlSetUpBody(String store) {
    return 'एक-एक कदम करके चालू करें: क्या मिलेगा, $store कनेक्ट करना, सुबह का चेक-इन।';
  }

  @override
  String get wlSetUp => 'वेलनेस सेट करें';

  @override
  String get wlSetUpNote =>
      'पहले जमा हुआ डेटा तब तक रहता है जब तक आप उसे न हटाएँ।';

  @override
  String wlDaysCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count दिन',
      one: '$count दिन',
    );
    return '$_temp0';
  }

  @override
  String wlCheckInsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count चेक-इन',
      one: '$count चेक-इन',
    );
    return '$_temp0';
  }

  @override
  String wlStoredBoth(String days, String checkIns) {
    return '$days और $checkIns सेव हैं';
  }

  @override
  String wlStoredOne(String what) {
    return '$what सेव है';
  }

  @override
  String get wgWhatTitle => 'अपनी रिकवरी के हिसाब से ट्रेन करें';

  @override
  String get wgWhatBody =>
      'Sore Today आपकी रात और ट्रेनिंग पढ़ता है और हर सुबह बताता है कि कितना ज़ोर लगाना है।';

  @override
  String get wgWhatToday => '“आज” में रेडीनेस और सोरनेस';

  @override
  String get wgWhatTodayHint => 'हर सुबह, ट्रेनिंग से पहले';

  @override
  String get wgWhatLighter =>
      'कम वाले दिन “आज” वही वज़न, हल्का सेशन या आसान कार्डियो सुझाता है';

  @override
  String get wgWhatLighterHint =>
      'फ़ैसला आपका है, और वह सिर्फ़ उसी दिन के लिए है';

  @override
  String get wgWhatTab => 'वेलनेस टैब';

  @override
  String get wgWhatTabHint => 'नींद, स्ट्रेन, एनर्जी और आपके ट्रेंड';

  @override
  String get wgTurnOn => 'वेलनेस चालू करें';

  @override
  String get wgNotNow => 'अभी नहीं';

  @override
  String get wgConnectBody =>
      'आपकी वॉच या रिंग पहले से आपकी नींद रिकॉर्ड करती है। Sore Today उसे पढ़कर आपकी रात और सुबह को स्कोर देता है।';

  @override
  String get wgReadSleep => 'नींद';

  @override
  String get wgReadSleepHint => 'स्टेज, नींद का समय, सोने का समय';

  @override
  String get wgReadHeart => 'हार्ट रेट वेरिएबिलिटी और रात का हार्ट रेट';

  @override
  String get wgReadHeartHint => 'आपके अपने सामान्य के मुकाबले';

  @override
  String get wgReadBody => 'साँस, SpO₂ और तापमान';

  @override
  String get wgReadBodyHint => 'सिर्फ़ चेतावनी के लिए, स्कोर कभी नहीं बढ़ाते';

  @override
  String get wgWrites => 'आपके वर्कआउट और वज़न लिखता है';

  @override
  String get wgWritesHint => 'जैसे सिंक आज करता है';

  @override
  String wgConnectNote(String store) {
    return 'सिर्फ़ पढ़ने के लिए। जब तक आप अकाउंट को सिंक करने न दें, यह इसी फ़ोन में रहता है। इसके बाद $store पूछेगा।';
  }

  @override
  String get wgCheckInTitle => 'हर सुबह चेक-इन करें';

  @override
  String get wgCheckInBody =>
      'कितनी सोरनेस, कितना आराम, कितना तनाव: तीन छोटे सवाल। आपकी वॉच यह महसूस नहीं कर सकती।';

  @override
  String get wgCheckInNote => 'वॉच नहीं है? चेक-इन नींद का समय भी पूछता है।';

  @override
  String get wgTurnOnCheckIn => 'चालू करें';

  @override
  String get wgDoneTitle => 'वेलनेस चालू है';

  @override
  String get wgDoneBody =>
      'स्ट्रेन और ट्रेनिंग लोड आपके लॉग से अभी शुरू होते हैं; रातें और चेक-इन आज से रखे जाते हैं।';

  @override
  String get wgConnected => 'कनेक्ट है';

  @override
  String get wgNotConnected => 'कनेक्ट नहीं';

  @override
  String get wgMorningCheckIn => 'सुबह का चेक-इन';

  @override
  String get wgSorenessOnToday => '“आज” में सोरनेस';

  @override
  String get wgTabAdded => 'टैब बार में जोड़ा गया';

  @override
  String get wgWhere => 'यह सब प्रोफ़ाइल → वेलनेस में बदलें।';

  @override
  String get wgNewOverline => 'नया';

  @override
  String get wgNewTitle => 'नया: वेलनेस';

  @override
  String get wgNewBody =>
      'हर सुबह यहाँ आपकी सोर मसल्स, रोज़ का चेक-इन, और स्ट्रेन व ट्रेनिंग लोड वाला वेलनेस टैब।';

  @override
  String get wgSetItUp => 'सेट करें';

  @override
  String get wgNewNote => 'करीब एक मिनट। बाद में: प्रोफ़ाइल → वेलनेस।';

  @override
  String get slGreat => 'बहुत अच्छी';

  @override
  String get slGood => 'अच्छी';

  @override
  String get slFair => 'ठीक';

  @override
  String get slPoor => 'खराब';

  @override
  String get slTimeAsleep => 'नींद का समय';

  @override
  String get slEfficiency => 'एफ़िशिएंसी';

  @override
  String get slContinuity => 'निरंतरता';

  @override
  String get slDeepSleep => 'गहरी नींद';

  @override
  String get slRemSleep => 'REM नींद';

  @override
  String get slDip => 'हार्ट रेट में गिरावट';

  @override
  String get slBedtimeConsistency => 'सोने के समय की नियमितता';

  @override
  String slWeight(String weight) {
    return '× $weight%';
  }

  @override
  String get slDeep => 'गहरी';

  @override
  String get slRem => 'REM';

  @override
  String get slLight => 'हल्की नींद';

  @override
  String get slAwake => 'जागे';

  @override
  String get slLoggedByYou => 'आपने लॉग की';

  @override
  String slAsleepNeeded(String needed) {
    return 'नींद · $needed चाहिए';
  }

  @override
  String slInBedNeeded(String needed) {
    return 'बिस्तर में · $needed चाहिए';
  }

  @override
  String slTonight(String time) {
    return 'आज रात: $time';
  }

  @override
  String slDebt(String time) {
    return 'कमी $time';
  }

  @override
  String slOfNeeded(String asleep, String needed) {
    return 'ज़रूरी $needed में से $asleep';
  }

  @override
  String slInBedOfNeeded(String inBed, String needed) {
    return 'बिस्तर में $inBed, ज़रूरी $needed';
  }

  @override
  String slEfficiencyValue(int percent) {
    return 'बिस्तर में बिताए समय का $percent %';
  }

  @override
  String slAwakenings(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count बार नींद टूटी',
      one: '$count बार नींद टूटी',
      zero: 'एक बार भी नींद नहीं टूटी',
    );
    return '$_temp0';
  }

  @override
  String slOf(String value, String target) {
    return '$value/$target';
  }

  @override
  String slDipValue(int percent, int day, int night) {
    return '$percent %: दिन में $day bpm, रात में $night';
  }

  @override
  String slAsleepAt(String time) {
    return '$time पर नींद आई';
  }

  @override
  String slInBedAt(String time) {
    return '$time पर बिस्तर में';
  }

  @override
  String slNoUsualBedtime(String at) {
    return '$at। सोने का सामान्य समय जानने के लिए एक हफ़्ते में 3 रातें चाहिए';
  }

  @override
  String slAtUsual(String at, String usual) {
    return '$at, आपका सामान्य समय $usual';
  }

  @override
  String slAfterUsual(String at, int minutes, String usual) {
    return '$at, आपके सामान्य $usual से $minutes मिनट बाद';
  }

  @override
  String slBeforeUsual(String at, int minutes, String usual) {
    return '$at, आपके सामान्य $usual से $minutes मिनट पहले';
  }

  @override
  String get slMissingStages =>
      'इस रात के स्टेज रिकॉर्ड नहीं हुए, इसलिए गहरी और REM नींद नहीं गिनी गई।';

  @override
  String get slMissingDip =>
      'पिछले दिन का हार्ट रेट नहीं है, इसलिए हार्ट रेट में गिरावट नहीं गिनी गई।';

  @override
  String get slMissingBedtime =>
      'सोने के समय की नियमितता तब शुरू होती है जब पिछली 7 में से 3 रातें आ जाएँ।';

  @override
  String get slMissingRest => 'बाकी हिस्सों का वज़न बढ़ जाता है।';

  @override
  String get slQuality => 'क्वालिटी';

  @override
  String slYouSaid(int quality) {
    return 'आपका जवाब: $quality/5';
  }

  @override
  String get slBedtime => 'सोने का समय';

  @override
  String get slToday => 'आज';

  @override
  String slBankShort(String time) {
    return 'पिछली 7 रातों में $time कम';
  }

  @override
  String slBankAhead(String time) {
    return 'पिछली 7 रातों में $time ज़्यादा';
  }

  @override
  String get slBankEven => 'पिछली 7 रातों में बराबर';

  @override
  String get slBankCaption =>
      'आपके लक्ष्य के मुकाबले मिनट, सबसे नया दाईं ओर। हाल की रातें ज़्यादा गिनी जाती हैं; कमी कई रातों में पूरी होती है।';

  @override
  String slPlus(String time) {
    return '+ $time';
  }

  @override
  String get slYourGoal => 'आपका लक्ष्य';

  @override
  String get slForTraining => 'दिन की ट्रेनिंग के लिए';

  @override
  String slPoints(int points) {
    String _temp0 = intl.Intl.pluralLogic(
      points,
      locale: localeName,
      other: '$points पॉइंट',
      one: '$points पॉइंट',
    );
    return '$_temp0';
  }

  @override
  String get slPayingBack => 'कमी पूरी करने के लिए';

  @override
  String slQuarterOf(String time) {
    return '$time का एक चौथाई';
  }

  @override
  String get slChangeGoal => 'नींद का लक्ष्य बदलें';

  @override
  String get slLast14 => 'पिछली 14 रातें';

  @override
  String slGoal(String goal) {
    return 'लक्ष्य $goal';
  }

  @override
  String get slBank => 'नींद बैंक';

  @override
  String get slNeededTonight => 'आज रात कितनी नींद चाहिए';

  @override
  String get slNeededAfter => 'उसके बाद की रात कितनी नींद चाहिए';

  @override
  String get slStages => 'स्टेज';

  @override
  String get slContributors => 'स्कोर के हिस्से';

  @override
  String get slLastNight => 'पिछली रात';

  @override
  String get slInfo =>
      'नींद का स्कोर आपकी मुख्य नींद को, जितनी नींद चाहिए थी उसके मुकाबले, 100 में से आँकता है: नींद का समय, एफ़िशिएंसी, कितनी बार नींद टूटी, गहरी और REM नींद, हार्ट रेट कितना गिरा और आप अपने सामान्य समय के कितने करीब सोए। चेक-इन में लॉग की रात का स्कोर उसकी लंबाई, क्वालिटी के जवाब और सोने के समय से बनता है।';

  @override
  String get slAsleep => 'नींद';

  @override
  String get slInBed => 'बिस्तर में';

  @override
  String slQualityOf(int quality) {
    return '$quality/5';
  }

  @override
  String get slQualityLabel => 'क्वालिटी';

  @override
  String get slChangeNight => 'सोने या उठने का समय बदलें';

  @override
  String get slLoggedNote =>
      'वॉच या रिंग के बिना स्टेज, एफ़िशिएंसी या हार्ट रेट में गिरावट नहीं मिलती। वॉच की रिकॉर्ड की रात हमेशा आपकी लॉग की रात की जगह लेती है।';

  @override
  String get slLoggedCaption =>
      'ज़रूरी नींद और नींद बैंक के लिए लॉग की हुई रात मापी हुई रात जैसी ही गिनी जाती है।';

  @override
  String get slNeedsWatchOrCheckIn => 'वॉच या चेक-इन चाहिए';

  @override
  String get rdOverline => 'रेडीनेस';

  @override
  String get rdHigh => 'ज़्यादा';

  @override
  String get rdModerate => 'मध्यम';

  @override
  String get rdLow => 'कम';

  @override
  String get rdFromWatch => 'आपकी वॉच से';

  @override
  String get rdFromCheckIn => 'आपके चेक-इन से';

  @override
  String get rdFromBoth => 'आपकी वॉच और चेक-इन से';

  @override
  String get rdLearningNormal => 'आपका सामान्य सीख रहा है';

  @override
  String rdChipHrv(int value) {
    return 'HRV $value';
  }

  @override
  String rdChipNightHr(int value) {
    return 'रात का HR $value';
  }

  @override
  String rdChipSleep(int score) {
    return 'नींद $score';
  }

  @override
  String get rdAddFeel => 'कैसा लग रहा है, जोड़ें';

  @override
  String get rdAddFeelBody => 'तीन टैप; रेडीनेस इसे शामिल कर लेती है।';

  @override
  String get rdLineBodySignals =>
      'कई संकेत आपकी सामान्य रेंज से बाहर हैं। आसान दिन मदद कर सकता है।';

  @override
  String rdLineLowHard(String name) {
    return 'रेडीनेस कम है और $name कड़ा सेशन है।';
  }

  @override
  String get rdLineLow => 'आज रेडीनेस कम है। आसान दिन आपके लिए ठीक रह सकता है।';

  @override
  String get rdLineOverreaching =>
      'ट्रेनिंग का बहुत बड़ा हफ़्ता: आपके सामान्य से काफ़ी ऊपर।';

  @override
  String rdLineSleepDebt(String time) {
    return 'इस हफ़्ते आपकी नींद $time कम है।';
  }

  @override
  String get rdLineBouncedBack => 'दो कम दिनों के बाद फिर ऊँचे स्तर पर।';

  @override
  String get rdLineModerateHold =>
      'रेडीनेस थोड़ी कम है। आज वही वज़न रखना ठीक रह सकता है।';

  @override
  String rdLineModerate(String name) {
    return 'रेडीनेस मध्यम है। $name प्लान के अनुसार।';
  }

  @override
  String get rdLineModerateCardio =>
      'रेडीनेस मध्यम है। कार्डियो प्लान के अनुसार।';

  @override
  String get rdLineModerateFree => 'रेडीनेस मध्यम है। एक सामान्य दिन।';

  @override
  String rdLineHigh(String name) {
    return 'रेडीनेस ऊँची है। $name के लिए अच्छा दिन।';
  }

  @override
  String get rdLineHighFree => 'रेडीनेस ऊँची है। दिन का आनंद लें।';

  @override
  String get rdLighterTitle => 'आज हल्का करें?';

  @override
  String get rdRestTitle => 'आज आसान रखें?';

  @override
  String get rdLighterBody =>
      'तीन या ज़्यादा सेट वाली हर एक्सरसाइज़ में एक सेट कम, जहाँ प्लान में RIR है वहाँ एक रेप और बचाकर, वज़न नहीं बढ़ेगा, और आसान कार्डियो। सिर्फ़ आज के लिए।';

  @override
  String get rdRestBody =>
      'आज रेस्ट करें, या सेशन रखें और उसे हल्का करें। आपका प्लान वैसा ही रहेगा।';

  @override
  String get rdGoLighter => 'हल्का करें';

  @override
  String get rdMoveIt => 'दूसरे दिन करें';

  @override
  String get rdAsPlanned => 'प्लान के अनुसार करें';

  @override
  String get rdRestToday => 'आज रेस्ट करें';

  @override
  String rdChoseLighter(String name) {
    return '$name आज हल्का है।';
  }

  @override
  String get rdChoseMoved => 'कल पर ले जाया गया।';

  @override
  String get rdChoseRestOnly => 'आज रेस्ट है।';

  @override
  String rdChoseRest(String name) {
    return 'आज रेस्ट है। $name आपके प्लान में रहेगा।';
  }

  @override
  String rdLighterNotice(String name) {
    return '$name आज के लिए हल्का किया गया';
  }

  @override
  String rdMovedNotice(String name) {
    return '$name कल पर ले जाया गया';
  }

  @override
  String get rdRestNotice => 'रेस्ट डे दर्ज हुआ';

  @override
  String get rdCantMove => 'यह दिन कल पर नहीं ले जाया जा सकता';

  @override
  String get rdHoldTitle => 'आज वही वज़न रखें?';

  @override
  String get rdHoldBody =>
      'हर लिफ़्ट पर पिछली बार जितना वज़न। सेट, रेप और कार्डियो प्लान के अनुसार। सिर्फ़ आज के लिए।';

  @override
  String get rdKeepWeights => 'वही वज़न रखें';

  @override
  String get rdCardioTitle => 'आज कार्डियो आसान करें?';

  @override
  String rdCardioBody(String name) {
    return '$name आसान पेस पर (ज़ोन 2) और करीब एक चौथाई छोटा। सिर्फ़ आज के लिए।';
  }

  @override
  String get rdMakeEasier => 'आसान करें';

  @override
  String get rdAsPlannedShort => 'प्लान के अनुसार';

  @override
  String get rdNoteLearning => 'आपका सामान्य अभी सीखा जा रहा है।';

  @override
  String get rdNoteCheckIn => 'आपके चेक-इन से।';

  @override
  String rdHeldNotice(String name) {
    return '$name: आज वही वज़न रखा गया';
  }

  @override
  String get rdCardioNotice => 'आज कार्डियो आसान किया गया';

  @override
  String rdChoseHold(String name) {
    return '$name: पिछली बार जितना वज़न, सिर्फ़ आज।';
  }

  @override
  String rdChoseCardio(String name) {
    return '$name आज आसान है।';
  }

  @override
  String get rdHeldChip => 'वही वज़न';

  @override
  String get rdEasierChip => 'आज आसान';

  @override
  String get wlGroupTraining => 'ट्रेनिंग';

  @override
  String get rdApplies => 'बदलाव लागू करें';

  @override
  String get rdAppliesAsk => 'हर दिन पूछें';

  @override
  String get rdAppliesAuto => 'अपने आप';

  @override
  String get rdAppliesAutoHint => 'आपका सामान्य सीखने के बाद';

  @override
  String get rdAppliesSheetBody => 'जब रेडीनेस वही वज़न या हल्का सेशन सुझाए।';

  @override
  String get rdAppliesAskBody =>
      '“आज” एक बार पूछता है; फ़ैसला आपका। यह सिर्फ़ उसी दिन के लिए है।';

  @override
  String get rdAppliesAutoBody =>
      'दिन का पहला वर्कआउट शुरू करने पर लागू होता है, और वापस लिया जा सकता है। सिर्फ़ आपका सामान्य सीखने के बाद (21 रातें); तब तक “आज” पूछता है।';

  @override
  String rdWorkoutHold(int score) {
    return 'रेडीनेस $score · आज पिछली बार जितना वज़न।';
  }

  @override
  String rdWorkoutLighter(int score) {
    return 'रेडीनेस $score · आज हल्का: एक सेट कम, वज़न नहीं बढ़ेगा।';
  }

  @override
  String get rdWorkoutHoldPlain => 'आज पिछली बार जितना वज़न।';

  @override
  String get rdWorkoutLighterPlain => 'आज हल्का: एक सेट कम, वज़न नहीं बढ़ेगा।';

  @override
  String rdWorkoutEasier(int score) {
    return 'रेडीनेस $score · आज आसान कार्डियो: ज़ोन 2, करीब एक चौथाई छोटा।';
  }

  @override
  String get rdWorkoutEasierPlain =>
      'आज आसान कार्डियो: ज़ोन 2, करीब एक चौथाई छोटा।';

  @override
  String rdEasedIntervals(int rounds, String work, String main, int zone) {
    return 'आज आसान कार्डियो: $rounds × $work इंटरवल की जगह ज़ोन $zone में एक जैसे पेस पर $main।';
  }

  @override
  String rdEasedShorter(int zone, String after, String before) {
    return 'आज आसान कार्डियो: ज़ोन $zone, $before की जगह $after।';
  }

  @override
  String rdEasedWhy(int score, String change) {
    return 'रेडीनेस $score · $change';
  }

  @override
  String rdEasedTitle(int zone) {
    return 'एक जैसा पेस · ज़ोन $zone';
  }

  @override
  String get rdKeepOriginal => 'मूल ही रखें';

  @override
  String rdAutoHeldNotice(String name, int score) {
    return '$name: रेडीनेस $score, वही वज़न रखा';
  }

  @override
  String rdAutoLighterNotice(String name, int score) {
    return '$name: रेडीनेस $score, हल्का किया';
  }

  @override
  String rdAutoEasierNotice(String name, int score) {
    return '$name: रेडीनेस $score, आसान किया';
  }

  @override
  String get rdLighterChip => 'आज हल्का';

  @override
  String rdSubtitle(String date, String from, String to) {
    return '$date · पिछली रात $from – $to';
  }

  @override
  String get rdWentIntoIt => 'इसमें क्या गिना गया';

  @override
  String get rdPartHrv => 'हार्ट रेट वेरिएबिलिटी';

  @override
  String get rdPartNightHr => 'रात का हार्ट रेट';

  @override
  String get rdPartSleep => 'नींद';

  @override
  String get rdPartBody => 'शरीर';

  @override
  String rdWeight(int percent) {
    return '× $percent%';
  }

  @override
  String get rdPts => 'पॉइंट';

  @override
  String rdAdds(String points) {
    return '+$points';
  }

  @override
  String rdHrvValue(int ms, String kind, int low, int high) {
    return '$ms ms $kind · सामान्य $low–$high ms';
  }

  @override
  String rdHrValue(int bpm, int low, int high) {
    return '$bpm bpm · सामान्य $low–$high bpm';
  }

  @override
  String get rdTyped => 'खुद डाला';

  @override
  String rdSleepValue(int score, String band) {
    return 'नींद का स्कोर $score · $band';
  }

  @override
  String rdBodyValue(int rested, int soreness, int stress) {
    return 'चेक-इन: आराम $rested, सोरनेस $soreness, तनाव $stress';
  }

  @override
  String get rdChange => 'बदलें';

  @override
  String get rdLeftOut => 'नहीं गिना गया';

  @override
  String get rdNoHrvShared => 'आपका डिवाइस HRV शेयर नहीं करता';

  @override
  String get rdNoHeart => 'पिछली रात का दिल का डेटा नहीं';

  @override
  String get rdCheckInOff => 'रोज़ का चेक-इन बंद है';

  @override
  String get rdNoCheckIn => 'इस दिन का चेक-इन नहीं';

  @override
  String get rdNoSleepScore => 'पिछली रात की नींद का स्कोर नहीं';

  @override
  String rdTotalPlain(String exact) {
    return '$exact, कोई चेतावनी नहीं';
  }

  @override
  String rdTotalMinus(String exact, String off) {
    return '$exact – $off';
  }

  @override
  String rdPenaltyLine(String points, int strain) {
    return 'बीते कल के स्ट्रेन $strain के लिए $points घटाए गए, क्योंकि दिल का डेटा नहीं है।';
  }

  @override
  String get rdWarnings => 'चेतावनियाँ';

  @override
  String rdWarningsOff(String points) {
    return '–$points पॉइंट';
  }

  @override
  String get rdNoneLastNight => 'पिछली रात कोई नहीं';

  @override
  String get rdNoneBody =>
      'साँस, तापमान और SpO₂ आपकी सामान्य रेंज में रहे। चेतावनियाँ सिर्फ़ पॉइंट घटाती हैं।';

  @override
  String rdBreathing(String value) {
    return 'साँस $value/मिनट';
  }

  @override
  String rdTemperatureAbove(String value) {
    return 'तापमान आपके औसत से $value °C ऊपर';
  }

  @override
  String rdSpo2(String value) {
    return 'SpO₂ $value %';
  }

  @override
  String rdNormalRange(String low, String high) {
    return 'सामान्य $low–$high';
  }

  @override
  String get rdNoHrvNote =>
      'हार्ट रेट और नींद के आधार पर। आपका डिवाइस HRV शेयर नहीं करता।';

  @override
  String get rdLast30 => 'पिछले 30 दिन';

  @override
  String rdAverage(int score) {
    return 'औसत $score';
  }

  @override
  String get rdLegendHigh => 'ऊँची 67+';

  @override
  String get rdLegendModerate => 'मध्यम 34–66';

  @override
  String get rdLegendLow => 'कम 34 से नीचे';

  @override
  String get rdNoScore =>
      'इस दिन की रेडीनेस नहीं है। इसके लिए कुछ हफ़्तों की रातों का दिल का डेटा, या सुबह का चेक-इन चाहिए।';

  @override
  String get rdInfo =>
      'रेडीनेस 1 से 100 में बताती है कि आज सुबह आपका शरीर आपके अपने सामान्य के मुकाबले कितना रिकवर है: हार्ट रेट वेरिएबिलिटी, रात का हार्ट रेट, पिछली रात की नींद का स्कोर और आपका चेक-इन, हर एक अपने वज़न के साथ। साँस, तापमान और SpO₂ सामान्य से बाहर हों तो पॉइंट घटते हैं; यह कभी मेडिकल सलाह नहीं है।';

  @override
  String rdTodaysRange(int low, int high) {
    return 'आज की रेंज $low–$high';
  }

  @override
  String rdTodaysRangeUpTo(int high) {
    return 'आज की रेंज $high तक';
  }

  @override
  String rdPlanInRange(int strain) {
    return 'प्लान: करीब $strain · रेंज में';
  }

  @override
  String rdPlanAbove(int strain) {
    return 'प्लान: करीब $strain · आज की रेंज से ऊपर';
  }

  @override
  String rdPlanUnder(int strain) {
    return 'प्लान: करीब $strain · रेंज से नीचे';
  }

  @override
  String rdPlanPlain(int strain) {
    return 'आज का प्लान: करीब $strain';
  }

  @override
  String get rdLinePushingNotRecovering =>
      'बड़ा हफ़्ता, और आपकी रिकवरी अच्छी नहीं चल रही।';

  @override
  String get rdLineOverreachingNotRecovering =>
      'आपके सामान्य हफ़्ते से बहुत ऊपर, और आपकी रिकवरी अच्छी नहीं चल रही।';

  @override
  String get rdOnToday => 'रेडीनेस';

  @override
  String get rdOnTodayHint => 'या जवाब देने तक चेक-इन का कार्ड';

  @override
  String get rdAdjusts => 'रेडीनेस आपकी ट्रेनिंग एडजस्ट करे';

  @override
  String get rdAdjustsHint => 'कम वाले दिन वही वज़न या हल्का सेशन सुझाता है';

  @override
  String get enEnergy => 'एनर्जी';

  @override
  String get enNeeds => 'रेडीनेस और उठने का समय चाहिए';

  @override
  String get enCheckInAndStress => 'चेक-इन और तनाव';

  @override
  String get enCheckInAndStressHint => 'आज सुबह के जवाब और तनाव का ग्राफ़';

  @override
  String get enEstimate => 'अनुमान';

  @override
  String get enNow => 'अभी';

  @override
  String get enByTonight => 'आज रात तक';

  @override
  String enCaption(int readiness, String bedtime) {
    return 'रेडीनेस $readiness से शुरू। आज रात तक: हो चुकी और बाकी प्लान की ट्रेनिंग सहित, आपके सामान्य सोने के समय $bedtime पर।';
  }

  @override
  String enCaptionDone(int readiness, String bedtime) {
    return 'रेडीनेस $readiness से शुरू। आज रात तक: आज अब तक की एक्टिविटी सहित, आपके सामान्य सोने के समय $bedtime पर।';
  }

  @override
  String enCaptionNoBedtime(int readiness) {
    return 'रेडीनेस $readiness से शुरू। “आज रात तक” तब दिखता है जब 3 रातों से सोने का सामान्य समय पता चल जाए।';
  }

  @override
  String get enInfoIntro =>
      'अभी आपमें कितनी एनर्जी बची है, इसका अनुमान। यह दिन की शुरुआत रेडीनेस से करता है और चार चीज़ों से घटता है:';

  @override
  String get enInfoReadiness => 'आज सुबह की रेडीनेस';

  @override
  String get enInfoReadinessSub => 'शुरुआत';

  @override
  String get enInfoTraining => 'अब तक की ट्रेनिंग';

  @override
  String enInfoTrainingSub(int strain) {
    return 'स्ट्रेन $strain × 0.45';
  }

  @override
  String get enInfoStress => 'तनाव';

  @override
  String enInfoStressSub(int answer) {
    return 'जवाब $answer: सिर्फ़ 3 और ऊपर पॉइंट घटाते हैं';
  }

  @override
  String get enInfoStressNone => 'आज चेक-इन नहीं: कुछ नहीं घटा';

  @override
  String get enInfoAwake => 'जागने के घंटे';

  @override
  String enInfoAwakeSub(String hours) {
    return '$hours घं॰: पहले 8 के बाद हर घंटे 2.5';
  }

  @override
  String enInfoNow(String time) {
    return 'अभी, $time';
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
    return '“आज रात तक” यही हिसाब है, आपके सामान्य सोने के समय $bedtime पर, हो चुकी और बाकी प्लान की ट्रेनिंग के स्ट्रेन के साथ: स्ट्रेन $strain, यानी $value।';
  }

  @override
  String enInfoTonightDone(String bedtime, int strain, int value) {
    return '“आज रात तक” यही हिसाब है, आपके सामान्य सोने के समय $bedtime पर, आज अब तक की एक्टिविटी के स्ट्रेन के साथ: स्ट्रेन $strain, यानी $value।';
  }

  @override
  String get enInfoTonightNone =>
      '“आज रात तक” यही हिसाब है, आपके सामान्य सोने के समय पर। इसके लिए सोने के समय वाली कम से कम 3 रातें चाहिए।';

  @override
  String get enInfoFoot => 'यह अनुमान है, माप नहीं।';

  @override
  String get enGotIt => 'समझ गए';

  @override
  String get enInfoLabel => 'एनर्जी के बारे में';

  @override
  String get stTitle => 'तनाव, 14 दिन';

  @override
  String stAverage(String value) {
    return 'औसत $value · 1 शांत, 5 बहुत तनाव';
  }

  @override
  String get stToday => 'आज';

  @override
  String stChartLabel(int count, String average) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '14 दिनों का तनाव: $count जवाब, औसत $average',
      one: '14 दिनों का तनाव: $count जवाब, औसत $average',
    );
    return '$_temp0';
  }

  @override
  String get enNeedsCheckIn => 'चेक-इन चाहिए';

  @override
  String get bmRestingHr => 'रेस्टिंग हार्ट रेट';

  @override
  String get bmHrvTitle => 'हार्ट रेट वेरिएबिलिटी';

  @override
  String get bmBreathingTitle => 'साँस की दर';

  @override
  String get bmTyped => 'खुद डाला';

  @override
  String get bmLogged => 'लॉग किया';

  @override
  String get bmFromCheckIn => 'आपके सुबह के चेक-इन में डाला गया';

  @override
  String bmSubHrv(String kind) {
    return '$kind, नींद के दौरान';
  }

  @override
  String get bmSubResting => 'हेल्थ ऐप से रेस्टिंग हार्ट रेट';

  @override
  String get bmSubNight => 'नींद के दौरान';

  @override
  String get bmSubTemperatureDeviation =>
      'नींद के दौरान, डिवाइस के अपने बेसलाइन के मुकाबले';

  @override
  String get bmSubAsleep => 'हर रात की मुख्य नींद';

  @override
  String get bmSubHealthStore => 'हेल्थ ऐप से';

  @override
  String get bmAboutTitle => 'इस नंबर के बारे में';

  @override
  String get bmAboutHrv =>
      'नींद, ट्रेनिंग, सफ़र और तनाव से HRV हर रात बदलता है; एक रात से ज़्यादा ट्रेंड बताता है। Apple Health SDNN और Android RMSSD रिकॉर्ड करता है, इसलिए इसकी तुलना सिर्फ़ अपने ही मानों से करें।';

  @override
  String get bmAboutNightHr =>
      'नींद के दौरान आपका औसत हार्ट रेट, या जब रात का डेटा न हो तो रेस्टिंग हार्ट रेट। कड़े दिन, देर से खाने या छोटी रात के बाद यह अक्सर सामान्य से कुछ ऊपर होता है।';

  @override
  String get bmAboutBreathing =>
      'नींद में प्रति मिनट साँसें, जो ज़्यादातर लोगों में स्थिर रहती हैं। नंबर से ज़्यादा वह रात मायने रखती है जो आपके सामान्य से काफ़ी ऊपर हो।';

  @override
  String get bmAboutSpo2 =>
      'नींद में आपका खून कितनी ऑक्सीजन ले जाता है, जैसा वॉच मापती है। यह हर रात बहुत कम बदलता है, इसलिए इसकी तुलना अपने सामान्य से करें।';

  @override
  String get bmAboutTemperature =>
      'नींद में आपका तापमान, जैसा वॉच मापती है। नंबर से ज़्यादा आपके सामान्य से छोटे बदलाव बताते हैं।';

  @override
  String get bmAboutAsleep =>
      'हर रात की मुख्य नींद का समय, आपकी वॉच या आपकी लॉग की रात से। निशान तभी लगता है जब यह उस रात की ज़रूरी नींद के 90 % से कम हो।';

  @override
  String get bmAboutVo2max =>
      'आपकी एरोबिक फ़िटनेस का अनुमान, जो वॉच वॉक, रन और हार्ट रेट से निकालती है। यह कार्डियो के कई हफ़्तों में धीरे-धीरे बदलता है।';

  @override
  String get bmAboutSteps =>
      'हर दिन के कदम, जैसे हेल्थ ऐप गिनता है। दिन बहुत अलग होते हैं, इसलिए एक दिन से ज़्यादा औसत बताता है।';

  @override
  String get bmAboutActiveEnergy =>
      'हिलने-डुलने में खर्च एनर्जी, आराम के बिना, जैसे हेल्थ ऐप गिनता है। दिन बहुत अलग होते हैं, इसलिए एक दिन से ज़्यादा औसत बताता है।';

  @override
  String bmSevenDay(String value) {
    return '7 दिन $value';
  }

  @override
  String bmNeeded(String value) {
    return 'ज़रूरी $value';
  }

  @override
  String bmNormal(String range) {
    return 'सामान्य $range';
  }

  @override
  String bmNoNormalYet(int nights) {
    String _temp0 = intl.Intl.pluralLogic(
      nights,
      locale: localeName,
      other: 'अभी सामान्य नहीं पता · 7 में से $nights दिन',
      one: 'अभी सामान्य नहीं पता · 7 में से $nights दिन',
    );
    return '$_temp0';
  }

  @override
  String bmSpanDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count दिन',
      one: '$count दिन',
    );
    return '$_temp0';
  }

  @override
  String bmSpanMonths(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count महीने',
      one: '$count महीना',
    );
    return '$_temp0';
  }

  @override
  String get bmNoValues => 'इस अवधि में कोई मान नहीं।';

  @override
  String get bmLatest => 'नया';

  @override
  String get bmAverage => 'औसत';

  @override
  String get bmLowest => 'सबसे कम';

  @override
  String get bmHighest => 'सबसे ज़्यादा';

  @override
  String get bmDays => 'दिन';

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
          'मान वाले $count दिन, औसत $average, सबसे कम $lowest, सबसे ज़्यादा $highest',
      one:
          'मान वाले $count दिन, औसत $average, सबसे कम $lowest, सबसे ज़्यादा $highest',
    );
    return '$_temp0';
  }

  @override
  String get bmLegendWeek =>
      'हर हफ़्ते का एक बार: उसके दिनों का औसत, हफ़्ते सबसे नए दिन से पीछे गिने गए';

  @override
  String get bmLegendNormal =>
      'हर दिन आपका सामान्य: पिछले 60 दिनों का औसत ± 1 मानक विचलन';

  @override
  String get bmLegendNeeded => 'उस रात की ज़रूरी नींद के 90 % से ऊपर';

  @override
  String get bmLegendWorse => 'आपके सामान्य से बाहर, खराब तरफ़';

  @override
  String bmSevenDayAverage(String value) {
    return '7 दिन का औसत $value';
  }

  @override
  String get bmInRange => 'आपकी सामान्य रेंज में';

  @override
  String get bmBelowNormal => 'आपके सामान्य से नीचे';

  @override
  String get bmAboveNormal => 'आपके सामान्य से ऊपर';

  @override
  String get bmEnoughSleep => 'पर्याप्त नींद';

  @override
  String get bmShortOfSleep => 'ज़रूरी नींद से कम';

  @override
  String get baTitle => 'बायोलॉजिकल उम्र';

  @override
  String get baEstimate => 'अनुमान';

  @override
  String get baSubtitle => 'आपकी नींद, दिल और ट्रेनिंग की आदतों से अनुमान';

  @override
  String get baYears => 'साल';

  @override
  String get baYr => 'साल';

  @override
  String baYourAge(int age) {
    return 'आपकी उम्र $age';
  }

  @override
  String baUnderAge(String gap, int age) {
    return 'आपकी उम्र $age से $gap साल कम';
  }

  @override
  String baOverAge(String gap, int age) {
    return 'आपकी उम्र $age से $gap साल ज़्यादा';
  }

  @override
  String baSameAsAge(int age) {
    return 'आपकी उम्र $age जितनी ही';
  }

  @override
  String get baCardFoot =>
      'पिछले 30 दिनों की नींद, दिल और ट्रेनिंग की आदतों से।';

  @override
  String baTooLittle(int nights, int needed) {
    String _temp0 = intl.Intl.pluralLogic(
      nights,
      locale: localeName,
      other:
          'अभी अनुमान के लिए काफ़ी नहीं: नींद के मान वाले $needed में से $nights दिन।',
      one:
          'अभी अनुमान के लिए काफ़ी नहीं: नींद के मान वाले $needed में से $nights दिन।',
      zero: 'अभी अनुमान के लिए काफ़ी नहीं: नींद के मान वाले $needed दिन चाहिए।',
    );
    return '$_temp0';
  }

  @override
  String get baNeedsBirthYear =>
      'आपका जन्म वर्ष चाहिए। उसे वहाँ डालें जहाँ हार्ट रेट ज़ोन तय होते हैं।';

  @override
  String get baNeedsBirthYearBody =>
      'आपका जन्म वर्ष चाहिए। उसे प्रोफ़ाइल में “शरीर” के नीचे डालें।';

  @override
  String get baNeedsBirthYearShort => 'आपका जन्म वर्ष चाहिए';

  @override
  String get baAddBirthYear => 'अपना जन्म वर्ष डालें';

  @override
  String baHabitsRead(String gap) {
    return 'आपकी आदतों से फ़र्क: $gap।';
  }

  @override
  String baBuiltFrom(String nights, String heart, String checkIns) {
    return 'पिछले 30 दिनों से बना: $nights, $heart, $checkIns; ट्रेनिंग पिछले 14 दिनों से।';
  }

  @override
  String baNights(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count रातें',
      one: '$count रात',
    );
    return '$_temp0';
  }

  @override
  String baHeartDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'दिल के डेटा के $count दिन',
      one: 'दिल के डेटा के $count दिन',
    );
    return '$_temp0';
  }

  @override
  String baCheckIns(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count चेक-इन',
      one: '$count चेक-इन',
    );
    return '$_temp0';
  }

  @override
  String get baWhatMoves => 'इसे क्या बदलता है';

  @override
  String get baWillUse => 'इसमें क्या इस्तेमाल होगा';

  @override
  String get baLeftOut => 'नहीं गिना गया';

  @override
  String get baActivity => 'एक्टिविटी';

  @override
  String get baStrength => 'ताकत';

  @override
  String get baStress => 'तनाव';

  @override
  String baSleepInput(String hours) {
    return 'हर रात $hours घं॰';
  }

  @override
  String baSleepInRange(String hours) {
    return 'हर रात $hours घं॰, 7 से 9 के बीच';
  }

  @override
  String baHeartInput(String bpm) {
    return '$bpm bpm, 30 दिन का औसत';
  }

  @override
  String baHrvInput(String ms, String expected, int age) {
    return '$ms ms, $age की उम्र में अपेक्षित $expected';
  }

  @override
  String baActivityInput(String minutes) {
    return 'हफ़्ते में $minutes मिनट ट्रेनिंग';
  }

  @override
  String baStrengthInput(String days) {
    return 'हफ़्ते में $days दिन वेट ट्रेनिंग';
  }

  @override
  String get baStrengthOne => 'हफ़्ते में 1 दिन वेट ट्रेनिंग';

  @override
  String get baStrengthNone => 'पिछले 14 दिनों में वेट ट्रेनिंग नहीं';

  @override
  String baStressInput(String value) {
    return 'चेक-इन का औसत $value';
  }

  @override
  String get baNeedsSleep => 'वॉच या चेक-इन से 7 रातें चाहिए';

  @override
  String get baNeedsHeart => 'वॉच, या चेक-इन में डाला रेस्टिंग हार्ट रेट चाहिए';

  @override
  String get baNeedsHrv => 'वॉच, या चेक-इन में डाला HRV चाहिए';

  @override
  String get baNeedsStress => 'चेक-इन चाहिए';

  @override
  String get baNotEnough => 'अभी अनुमान के लिए काफ़ी नहीं';

  @override
  String baNotEnoughBody(int needed, int have) {
    String _temp0 = intl.Intl.pluralLogic(
      have,
      locale: localeName,
      other: 'नींद के मान वाले कम से कम $needed दिन चाहिए। अब तक $have हैं।',
      one: 'नींद के मान वाले कम से कम $needed दिन चाहिए। अब तक $have है।',
      zero:
          'नींद के मान वाले कम से कम $needed दिन चाहिए। अभी एक भी नहीं: हेल्थ ऐप कनेक्ट करें या सुबह के चेक-इन में अपनी रात लॉग करें।',
    );
    return '$_temp0';
  }

  @override
  String get baCheckInEachMorning => 'हर सुबह चेक-इन करें';

  @override
  String get baNotMedical =>
      'यह मेडिकल नंबर नहीं है। यह दिखाता है कि आपकी आदतें कैसे बदलती हैं; आपकी सेहत के बारे में कुछ नहीं कहता।';

  @override
  String get baInfo =>
      'आपकी असली उम्र में हर आदत के लिए कुछ साल जोड़े या घटाए जाते हैं: नींद, रेस्टिंग हार्ट रेट, आपकी उम्र के हिसाब से HRV, ट्रेनिंग के मिनट, वेट ट्रेनिंग के दिन और चेक-इन का तनाव। फ़र्क दोनों ओर 12 साल के अंदर रखा जाता है। यह पिछले हफ़्तों की आदतों से अनुमान है, माप नहीं।';

  @override
  String get accountWhatSyncs => 'क्या सिंक होता है';

  @override
  String get accountWhatSyncsBody =>
      'जब तक आप साइन इन हैं: आपके वर्कआउट (कार्डियो के हार्ट रेट सहित), रूटीन, प्रोग्राम, प्लान, एक्सरसाइज़, जिम, नोट, सेटिंग, जन्म वर्ष, शरीर का वज़न और माप।';

  @override
  String accountWhatSyncsHealth(String covers) {
    return 'सिर्फ़ तब जब आप चालू करें: हेल्थ डेटा। $covers।';
  }

  @override
  String get accountHealthSync => 'हेल्थ डेटा सिंक करें';

  @override
  String get accountHealthSyncCovers =>
      'नींद, हार्ट रेट, HRV, साँस, खून में ऑक्सीजन, तापमान, कदम, एक्टिव एनर्जी, VO2 max, स्कोर और चेक-इन';

  @override
  String get accountHealthAskTitle => 'हेल्थ डेटा भी सिंक करें?';

  @override
  String accountHealthAskBody(String store) {
    return 'तब आपके दूसरे डिवाइस और वेब भी इसे दिखा सकेंगे। इसमें $store से नींद, हार्ट रेट, HRV, साँस, खून में ऑक्सीजन, तापमान, कदम, एक्टिव एनर्जी और VO2 max, आपके स्कोर और सुबह के चेक-इन आते हैं, और यह आपके अकाउंट में सेव होता है। इसे प्रोफ़ाइल में कभी भी बदल सकते हैं।';
  }

  @override
  String get accountHealthAskNo => 'इसी फ़ोन में रखें';

  @override
  String get accountHealthOffTitle => 'हेल्थ डेटा अब सिंक नहीं होता';

  @override
  String get accountHealthOffBody =>
      'जो आपके अकाउंट में पहले से है वह वहीं रहेगा। उसे हटाने के लिए प्रोफ़ाइल, वेलनेस में जाएँ और “वेलनेस डेटा हटाएँ” टैप करें। इससे वह इस फ़ोन से भी हट जाएगा।';

  @override
  String get accountHealthOffOpen => 'वेलनेस पर जाएँ';

  @override
  String get fcRow => 'ऐप का फ़ोकस';

  @override
  String get fcWorkouts => 'वर्कआउट';

  @override
  String get fcWorkoutsAndWellness => 'वर्कआउट + वेलनेस';

  @override
  String get fcWellness => 'वेलनेस';

  @override
  String get fcSheetBody =>
      'इससे बदलता है कि ऐप क्या दिखाता है। आपका डेटा वैसा ही रहता है।';

  @override
  String get fcCurrent => 'मौजूदा';

  @override
  String get fcWorkoutsHint =>
      'अपनी ट्रेनिंग प्लान और लॉग करें: प्रोग्राम, रूटीन, प्रोग्रेस।';

  @override
  String get fcWorkoutsPrograms => 'हफ़्तों और RIR टारगेट वाले प्रोग्राम';

  @override
  String get fcWorkoutsSmart => 'आपके जिम के लिए स्मार्ट वर्कआउट';

  @override
  String get fcWorkoutsProgress => 'प्रोग्रेस और रिकॉर्ड';

  @override
  String get fcAlsoWellness => 'नींद और रिकवरी भी ट्रैक करें';

  @override
  String get fcAlsoWellnessHint =>
      'आपकी वॉच या सुबह के चेक-इन से रेडीनेस, नींद और एनर्जी। वेलनेस टैब जुड़ जाता है।';

  @override
  String get fcKeepWellness => 'वेलनेस टैब रखें';

  @override
  String get fcKeepWellnessHint =>
      'रेडीनेस, नींद और ट्रेंड जैसे हैं वैसे रहेंगे।';

  @override
  String get fcWellnessHint =>
      'वर्कआउट लॉग किए बिना, हर दिन नींद, रेडीनेस और एनर्जी।';

  @override
  String get fcWellnessSleep => 'नींद और सोने का समय';

  @override
  String get fcWellnessReadiness => 'HRV और हार्ट रेट से रेडीनेस';

  @override
  String get fcWellnessCheckIn => '3 टैप का सुबह का चेक-इन';

  @override
  String get fcSwitch => 'बदलें';

  @override
  String get fcConfirmTitle => 'वेलनेस पर जाएँ?';

  @override
  String get fcConfirmBody =>
      'वर्कआउट और प्रोग्रेस टैब छिप जाएँगे। आपके वर्कआउट, रूटीन, प्रोग्राम और हिस्ट्री सेव रहेंगे और सिंक होते रहेंगे। कभी भी वापस आएँ, सब कुछ वहीं मिलेगा जहाँ छोड़ा था।';

  @override
  String get fcConfirmNothingDeleted => 'कुछ भी नहीं हटता।';

  @override
  String get fcBusyTitle => 'एक वर्कआउट चल रहा है';

  @override
  String get fcBusyBody =>
      'पहले चल रहा वर्कआउट खत्म करें या हटाएँ: वह उन्हीं टैब में है जो छिप जाएँगे।';

  @override
  String get fcBusyOpen => 'वर्कआउट खोलें';

  @override
  String get fcBusyClose => 'बंद करें';

  @override
  String get fcWellnessIsFocus => 'इस ऐप का फ़ोकस वेलनेस है';

  @override
  String get fcWellnessIsFocusHint => 'जब तक ऐप का फ़ोकस वेलनेस है, हमेशा चालू';

  @override
  String get fcChange => 'बदलें';

  @override
  String get fcBodyGroup => 'शरीर';

  @override
  String get fcBodyWeight => 'शरीर का वज़न और माप';

  @override
  String get fcBodyWeightNone => 'अभी वज़न की कोई एंट्री नहीं';

  @override
  String get obWelcomeName => 'Sore Today';

  @override
  String get obWelcomeLine =>
      'अपने नंबरों के हिसाब से ट्रेन करें, आराम करें और रिकवर हों।';

  @override
  String get obGetStarted => 'शुरुआत करें';

  @override
  String get obFocusTitle => 'Sore Today से आप क्या चाहते हैं?';

  @override
  String get obFocusNote => 'इसे प्रोफ़ाइल में कभी भी बदल सकते हैं।';

  @override
  String get obConnectWellnessBody =>
      'Sore Today आपकी नींद, हार्ट रेट, HRV और एक्टिविटी पढ़ता है। वापस कुछ नहीं लिखा जाता।';

  @override
  String get obReadSleep => 'नींद';

  @override
  String get obReadSleepHint => 'स्टेज, सोने और उठने का समय';

  @override
  String get obReadHeart => 'हार्ट रेट और HRV';

  @override
  String get obReadHeartHint => 'आपके अपने सामान्य के मुकाबले रेडीनेस';

  @override
  String get obReadActivity => 'कदम और वर्कआउट';

  @override
  String get obReadActivityHint => '“आज” में एक्टिविटी, स्ट्रेन';

  @override
  String get obReadBody => 'साँस, ऑक्सीजन, तापमान';

  @override
  String get obReadBodyHint =>
      'शुरुआती चेतावनियाँ, अगर आपकी वॉच इन्हें रिकॉर्ड करती है';

  @override
  String get obConnectNote =>
      'पिछले 90 दिन एक बार पढ़े जाते हैं, ताकि आपके नंबर हिस्ट्री के साथ शुरू हों।';

  @override
  String get obCheckInWellnessBody =>
      'तीन छोटे सवाल। वॉच नहीं है तो सोने का समय भी डालें: चेक-इन से ही Sore Today आपकी रात जानता है।';

  @override
  String get obSleepGoalTitle => 'आपका नींद का लक्ष्य';

  @override
  String get obSleepGoalBody =>
      'इससे तय होता है कि कितनी नींद चाहिए और हर शाम सोने का समय।';

  @override
  String get obSleepGoalSteps => '6 से 10 घंटे, 15 मिनट के स्टेप में';

  @override
  String get obSleepGoalNote =>
      'कड़े दिन आपकी ज़रूरत थोड़ी बढ़ा देते हैं, इसलिए कुछ रातों में लक्ष्य से ज़्यादा चाहिए।';

  @override
  String get obSleepGoalLess => 'नींद घटाएँ';

  @override
  String get obSleepGoalMore => 'नींद बढ़ाएँ';

  @override
  String get obReadyTitle => 'सब तैयार है';

  @override
  String get obReadyBody => 'क्या भरेगा और कब, यह देखें।';

  @override
  String get obReadyReading => 'नींद और दिल का 90 दिनों का डेटा पढ़ा जा रहा है';

  @override
  String get obReadyReadingHint => 'इस बीच आप आगे बढ़ सकते हैं';

  @override
  String get obReadyRead => 'नींद और दिल का 90 दिनों का डेटा पढ़ा गया';

  @override
  String get obReadyReadHint => 'आपकी हिस्ट्री आ गई है';

  @override
  String get obReadyHealth => 'नींद और दिल का डेटा';

  @override
  String get obReadyCheckIn => 'कल सुबह पहला चेक-इन';

  @override
  String get obReadyCheckInHint => 'या अभी, पिछली रात लॉग करने के लिए';

  @override
  String get obReadyNormal => 'आपका सामान्य जानने में करीब एक हफ़्ता लगता है';

  @override
  String get obReadyNormalHint =>
      '7 रातों के बाद रेडीनेस आपकी तुलना आप ही से करती है';

  @override
  String get obOpenToday => '“आज” खोलें';

  @override
  String get wlSyncHintWellness =>
      'नींद, दिल और एक्टिविटी का डेटा पढ़ता है; कुछ भी वापस लिखने से पहले पूछता है';

  @override
  String get wtFirstTitle => 'आपकी पहली सुबह कल है';

  @override
  String get wtFirstBodyWatch =>
      'आज रात वॉच पहनकर सोएँ। क्या भरेगा और कब, यह देखें।';

  @override
  String get wtCheckInNow => 'अभी चेक-इन करें';

  @override
  String get wtNoNightTitle => 'पिछली रात का डेटा अभी नहीं आया';

  @override
  String wtNoNightBodyWatch(String store) {
    return '$store के साथ वॉच सिंक होने पर यह भर जाएगा।';
  }

  @override
  String get wtNoNightBodyCheckIn =>
      'पिछली रात लॉग करने और आज का नंबर पाने के लिए चेक-इन करें।';

  @override
  String get wtSetupEyebrow => 'शुरुआत करें';

  @override
  String get wtSetupTitle => 'चुनें कि Sore Today आपका दिन कैसे जाने';

  @override
  String get wtSetupBody =>
      'कोई एक काफ़ी है। दोनों से सबसे पूरी तस्वीर मिलती है।';

  @override
  String wtSetupConnect(String store) {
    return '$store कनेक्ट करें';
  }

  @override
  String get wtSetupConnectHint =>
      'आपकी वॉच या फ़ोन से नींद, हार्ट रेट, HRV और कदम';

  @override
  String get wtSetupCheckIn => 'सुबह का चेक-इन चालू करें';

  @override
  String get wtSetupCheckInHint =>
      'दिन में तीन टैप, वॉच न हो तो सोने का समय भी';

  @override
  String get wtFeelTitle => 'आज सुबह कैसा लग रहा है?';

  @override
  String get wtFeelBody => 'तीन टैप। नंबर अपडेट हो जाता है।';

  @override
  String get wtFactSleep => 'नींद';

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
  String get wtFactNightHr => 'रात का HR';

  @override
  String wtFactNightHrValue(int value) {
    return '$value bpm';
  }

  @override
  String get wtFactRested => 'आराम';

  @override
  String get wtFactStress => 'तनाव';

  @override
  String get wtLineBodySignals =>
      'आपका शरीर थकान के संकेत दे रहा है। आज आसान रखें और जल्दी सोएँ।';

  @override
  String get wtLineLow =>
      'रेडीनेस कम है। हल्का दिन और जल्दी सोना सबसे ज़्यादा मदद करेंगे।';

  @override
  String get wtLineOverreaching =>
      'एक बड़ा हफ़्ता बीता है। आज रिकवरी सबसे ज़रूरी है।';

  @override
  String wtLineSleepDebt(String time) {
    return 'नींद कम है। $time तक बिस्तर में जाने की कोशिश करें।';
  }

  @override
  String get wtLineSleepDebtNoTime =>
      'नींद कम है। जल्दी सोना सबसे ज़्यादा मदद करेगा।';

  @override
  String get wtLineBouncedBack =>
      'फिर ऊँचे स्तर पर। ज़्यादा मेहनत के लिए अच्छा दिन।';

  @override
  String get wtTonight => 'आज रात';

  @override
  String wtInBedBy(String time) {
    return '$time तक बिस्तर में';
  }

  @override
  String wtNeedTonight(String time) {
    return '$time की नींद';
  }

  @override
  String wtTonightFor(String time) {
    return '$time की नींद के लिए';
  }

  @override
  String wtTonightDebt(String time) {
    return 'कमी $time';
  }

  @override
  String get wtTonightNoDebt => 'नींद की कोई कमी नहीं';

  @override
  String get wtActivity => 'आज की एक्टिविटी';

  @override
  String get wtSteps => 'कदम';

  @override
  String get wtActiveEnergy => 'एक्टिव एनर्जी';

  @override
  String get wtKcal => 'kcal';

  @override
  String wtStrainSoFar(int value) {
    return 'स्ट्रेन $value';
  }

  @override
  String get wtLogActivity => 'एक्टिविटी लॉग करें';

  @override
  String get wtBody => 'शरीर';

  @override
  String get wtSoreness => 'सोरनेस';

  @override
  String get wtYourCheckIn => 'आपका चेक-इन';

  @override
  String get wtBodyWeight => 'शरीर का वज़न';

  @override
  String get wtNoWeight => 'अभी वज़न की एंट्री नहीं';

  @override
  String get wtWeek => 'इस हफ़्ते';

  @override
  String get wtWeekKey => 'बिंदु: रेडीनेस · संख्या: नींद के घंटे';

  @override
  String get wtConnectTitle => 'मापी हुई नींद और दिल का डेटा';

  @override
  String wtConnectBody(String store) {
    return 'अपनी वॉच या फ़ोन से नींद के स्टेज, HRV और कदम जोड़ने के लिए $store कनेक्ट करें।';
  }

  @override
  String get wtConnect => 'कनेक्ट करें';

  @override
  String get wtNotNow => 'अभी नहीं';

  @override
  String get wtOpenTitle => 'एक वर्कआउट अभी खुला है';

  @override
  String wtOpenBody(String name) {
    return '$name चल रहा है। हिस्ट्री में सेव करने के लिए इसे खत्म करें; वेलनेस फ़ोकस में वर्कआउट छिपे रहते हैं।';
  }

  @override
  String get wtTrackLive => 'वर्कआउट फ़ोकस में लाइव ट्रैक करें';

  @override
  String get wtTonightSetting => 'आज रात';

  @override
  String get wtTonightSettingHint => 'आज रात सोने का समय और नींद की कमी';

  @override
  String get wtActivitySetting => 'आज की एक्टिविटी';

  @override
  String get wtActivitySettingHint => 'कदम, एक्टिव एनर्जी और आज के सेशन';

  @override
  String get wtrOverline => 'ट्रेंड और हिस्ट्री';

  @override
  String wtrAverageDays(int days) {
    return '$days दिन का औसत';
  }

  @override
  String wtrAverageMonths(int months) {
    return '$months महीने का औसत';
  }

  @override
  String wtrNormal(int low, int high) {
    return 'सामान्य $low–$high';
  }

  @override
  String get wtrNoneInRange => 'इस अवधि में कोई दिन नहीं';

  @override
  String get wtrOneDay => 'लाइन दूसरे दिन से शुरू होती है';

  @override
  String get wtrSleepScore => 'नींद का स्कोर';

  @override
  String wtrActiveDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count एक्टिव दिन',
      one: '$count एक्टिव दिन',
      zero: 'कोई ट्रेनिंग नहीं',
    );
    return '$_temp0';
  }

  @override
  String get wtrSleepTiming => 'नींद की टाइमिंग';

  @override
  String get wtrSleepTimingDetail => 'सोने से उठने तक';

  @override
  String wtrAsleepAgainst(String asleep, String needed) {
    return 'नींद $asleep · ज़रूरी $needed';
  }

  @override
  String get wtrNoNights => 'इस अवधि में कोई रात नहीं';

  @override
  String wtrBedtimeSpread(int minutes) {
    return 'सोना ±$minutes मिनट';
  }

  @override
  String wtrWakeSpread(int minutes) {
    return 'उठना ±$minutes मिनट';
  }

  @override
  String wtrBankShort(String time) {
    return 'बैंक $time कम';
  }

  @override
  String wtrBankAhead(String time) {
    return 'बैंक $time ज़्यादा';
  }

  @override
  String get wtrBankEven => 'बैंक बराबर';

  @override
  String get wtrCheckIn => 'चेक-इन';

  @override
  String get wtrCheckInDetail => '1 = कम · 5 = ज़्यादा';

  @override
  String get wtrBodyNote => 'वज़न, माप, फ़ोटो';

  @override
  String get wtrLatest => 'नया';

  @override
  String get wtrDays => 'दिन';

  @override
  String wtrDayScores(String readiness, String sleep) {
    return 'R $readiness · S $sleep';
  }

  @override
  String wtrDayScoresSpoken(String readiness, String sleep) {
    return 'रेडीनेस $readiness, नींद $sleep';
  }

  @override
  String get wtrCheckedIn => 'चेक-इन हुआ';

  @override
  String get wtrNoCheckIn => 'चेक-इन नहीं';

  @override
  String wtrShowAll(int count) {
    return 'सभी $count दिखाएँ';
  }

  @override
  String get wtrDaySubtitle => 'हिस्ट्री का एक दिन';

  @override
  String get wtrActivity => 'एक्टिविटी';

  @override
  String wtrSteps(String steps) {
    return '$steps कदम';
  }

  @override
  String wtrKcal(String kcal) {
    return '$kcal kcal';
  }

  @override
  String coachManagesPlan(String coach) {
    return '$coach आपका प्लान संभालते हैं';
  }

  @override
  String get coachManagesPlanBody =>
      'आपके प्रोग्राम, रूटीन और प्लान किए सेशन कोच बदलते हैं। वर्कआउट लॉग करना और प्रोग्राम में आगे बढ़ना हमेशा की तरह आपके हाथ में है।';

  @override
  String get coachPlanReadOnly => 'इसे सिर्फ़ आपके कोच बदल सकते हैं';

  @override
  String coachChangeNotKept(String coach) {
    return 'बदलाव सेव नहीं हुआ: $coach आपका प्लान संभालते हैं';
  }

  @override
  String get coachChangeNotKeptNoName =>
      'बदलाव सेव नहीं हुआ: कोच आपका प्लान संभालते हैं';

  @override
  String get obServerTitle => 'आपका डेटा कहाँ रहे';

  @override
  String get obServerHint => 'इसे बाद में सेटिंग, अकाउंट में बदल सकते हैं।';

  @override
  String get serverDeviceOnly => 'सिर्फ़ यह डिवाइस';

  @override
  String get serverDeviceOnlyHint =>
      'कोई अकाउंट नहीं। आपकी ट्रेनिंग इसी फ़ोन में रहेगी; बैकअप फ़ाइल उसे सुरक्षित रखती है।';

  @override
  String get serverDefault => 'Sore Today सर्वर';

  @override
  String get serverDefaultHint =>
      'सभी डिवाइस पर सिंक, वेब पोर्टल, MCP और API। अगले कदम में साइन इन करें।';

  @override
  String get serverOther => 'दूसरा सर्वर';

  @override
  String get serverOtherHint =>
      'किसी और का चलाया Sore Today सर्वर। उसका पता आप डालते हैं।';

  @override
  String serverOtherCurrent(String name, String host) {
    return '$name · $host';
  }

  @override
  String get serverAddressTitle => 'सर्वर का पता';

  @override
  String get serverAddressBody =>
      'सर्वर के API का पता, जैसा चलाने वाले ने आपको दिया।';

  @override
  String get serverAddressHint => 'soretoday.example.com';

  @override
  String get serverAddressCheck => 'सर्वर जाँचें';

  @override
  String serverConfirmTitle(String name) {
    return '$name से कनेक्ट करें?';
  }

  @override
  String serverConfirmBody(String host) {
    return 'आपका अकाउंट और सिंक की हुई ट्रेनिंग $host पर रहेगी। अगले कदम में वहाँ साइन इन करें।';
  }

  @override
  String get serverConfirm => 'कनेक्ट करें';

  @override
  String get serverBack => 'वापस';

  @override
  String get serverProblemEmpty => 'सर्वर का पता डालें।';

  @override
  String get serverProblemInvalid => 'यह सर्वर का पता नहीं है।';

  @override
  String get serverProblemInsecure =>
      'यह सर्वर https इस्तेमाल नहीं करता। सिर्फ़ सुरक्षित सर्वर जोड़े जा सकते हैं।';

  @override
  String get serverProblemUnreachable =>
      'इस पते पर किसी Sore Today सर्वर ने जवाब नहीं दिया।';

  @override
  String get serverProblemTooNew =>
      'इस सर्वर के लिए ऐप का नया वर्ज़न चाहिए। Sore Today अपडेट करके फिर कोशिश करें।';

  @override
  String get serverProblemTooOld =>
      'इस सर्वर पर Sore Today का ऐसा वर्ज़न है जिसे यह ऐप अब सपोर्ट नहीं करता।';

  @override
  String get serverProblemNoSignIn => 'यह सर्वर ऐप को साइन इन नहीं करने देता।';

  @override
  String serverSwitchTitle(String name) {
    return '$name छोड़ें?';
  }

  @override
  String serverSwitchBody(String name) {
    return 'आप $name से साइन आउट हो जाएँगे। आपकी ट्रेनिंग इसी फ़ोन में रहेगी और नई जगह साइन इन करने पर वहाँ जाएगी।';
  }

  @override
  String serverSwitchToDeviceBody(String name) {
    return 'आप $name से साइन आउट हो जाएँगे। आपकी ट्रेनिंग इसी फ़ोन में रहेगी और आगे कुछ सिंक नहीं होगा। $name पर जो पहले से है वह वहीं रहेगा।';
  }

  @override
  String get serverSwitch => 'बदलें';

  @override
  String serverSignInTitle(String name) {
    return '$name में साइन इन करें';
  }

  @override
  String get serverSignInBody =>
      'साइन इन होते ही इस फ़ोन की ट्रेनिंग भेज दी जाएगी।';

  @override
  String get serverSignInLater => 'अभी नहीं';

  @override
  String get accountServerTitle => 'आपका डेटा कहाँ रहे';

  @override
  String get serverPageIntro =>
      'एक समय में एक ही जगह। बदलने पर पुराने सर्वर से साइन आउट हो जाता है; आपकी ट्रेनिंग इसी फ़ोन में रहती है।';

  @override
  String get accountSyncNotAllowed =>
      'यह अकाउंट इस सर्वर से सिंक नहीं होता। आपकी ट्रेनिंग इसी फ़ोन में रहती है।';

  @override
  String accountNotAllowedOpen(String name) {
    return '$name का अकाउंट पेज खोलें';
  }

  @override
  String get shareLinkProgram => 'प्रोग्राम का लिंक';

  @override
  String get shareLinkRoutines => 'रूटीन का लिंक';

  @override
  String get shareMyLinks => 'मेरे लिंक';

  @override
  String get sharePasteLink => 'लिंक खोलें';

  @override
  String linkSheetTitle(String name) {
    return '“$name” का लिंक';
  }

  @override
  String get linkMaking => 'लिंक बन रहा है…';

  @override
  String get linkCopy => 'कॉपी करें';

  @override
  String get linkCopied => 'लिंक कॉपी हुआ';

  @override
  String get linkShare => 'लिंक शेयर करें';

  @override
  String get linkListed => 'सार्वजनिक लाइब्रेरी में डालें';

  @override
  String get linkListedOn => 'कोई भी इसे लाइब्रेरी में ढूँढ सकता है।';

  @override
  String get linkListedOff => 'इसे सिर्फ़ वही खोल सकते हैं जिनके पास लिंक है।';

  @override
  String linkSnapshot(String date) {
    return 'प्लान $date को जैसा था वैसा दिखाता है';
  }

  @override
  String get linkRefresh => 'रीफ़्रेश करें';

  @override
  String get linkRefreshed => 'लिंक अब मौजूदा प्लान दिखाता है';

  @override
  String get linkRevoke => 'लिंक रद्द करें';

  @override
  String linkRevokeTitle(String name) {
    return '“$name” का लिंक रद्द करें?';
  }

  @override
  String get linkRevokeBody =>
      'जिनके पास लिंक है उन सबके लिए पेज बंद हो जाएगा। पहले से जोड़े गए प्लान वहीं रहेंगे।';

  @override
  String get linkRevoked => 'लिंक रद्द हुआ';

  @override
  String get linkNeedsAccount =>
      'लिंक सर्वर पर रहते हैं। लिंक बनाने के लिए अकाउंट में साइन इन करें, या प्लान फ़ाइल के रूप में शेयर करें।';

  @override
  String get linkNotAllowed =>
      'यह अकाउंट इस सर्वर पर पब्लिश नहीं कर सकता। प्लान को फ़ाइल के रूप में शेयर कर सकते हैं।';

  @override
  String get linkShareFile => 'फ़ाइल के रूप में शेयर करें';

  @override
  String get linkFailed =>
      'लिंक नहीं बना। अपना कनेक्शन जाँचें और फिर कोशिश करें।';

  @override
  String get linkNotOnServer =>
      'यह प्लान अभी सर्वर पर नहीं है। सिंक होने तक रुकें और फिर कोशिश करें।';

  @override
  String get linkQrLabel => 'लिंक का QR कोड';

  @override
  String get myLinksIntro =>
      'आपके प्लान के सार्वजनिक लिंक। जिसके पास लिंक है वह उसका पेज खोलकर प्लान जोड़ सकता है।';

  @override
  String get myLinksEmpty => 'अभी कोई लिंक नहीं';

  @override
  String get myLinksListed => 'लाइब्रेरी में';

  @override
  String get myLinksLinkOnly => 'सिर्फ़ लिंक';

  @override
  String get myLinksFailed => 'आपके लिंक लोड नहीं हुए।';

  @override
  String get pasteLinkTitle => 'शेयर किया प्लान खोलें';

  @override
  String get pasteLinkBody =>
      'जो लिंक आपको भेजा गया है उसे पेस्ट करें। यह किसी भी Sore Today सर्वर के प्लान के लिए काम करता है।';

  @override
  String get pasteLinkHint => 'https://…/p/…';

  @override
  String get pasteLinkPaste => 'पेस्ट करें';

  @override
  String get pasteLinkOpen => 'खोलें';

  @override
  String get pasteLinkInvalid => 'यह शेयर किए प्लान का लिंक नहीं है।';

  @override
  String get sharedPlanTitle => 'शेयर किया प्लान';

  @override
  String sharedPlanBy(String author) {
    return 'बनाने वाले: $author';
  }

  @override
  String sharedPlanWeeks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count हफ़्ते',
      one: '$count हफ़्ता',
    );
    return '$_temp0';
  }

  @override
  String get sharedPlanAdd => 'मेरे प्लान में जोड़ें';

  @override
  String get sharedPlanAddBody =>
      'आपके प्लान के साथ एक कॉपी जुड़ जाएगी। इस लिंक से पहले जोड़ा गया रूटीन या प्रोग्राम अपडेट हो जाएगा।';

  @override
  String get sharedPlanManaged =>
      'आपका प्लान आपके कोच संभालते हैं, इसलिए प्लान भी वही जोड़ते हैं। उन्हें यह लिंक भेजें।';

  @override
  String get sharedPlanGone =>
      'यह लिंक अब काम नहीं करता। इसे हटा दिया गया है, या पता गलत लिखा है।';

  @override
  String get sharedPlanUnreachable =>
      'प्लान लोड नहीं हुआ। अपना कनेक्शन जाँचें और फिर कोशिश करें।';

  @override
  String get sharedPlanUnsupported => 'इस प्लान के लिए ऐप का नया वर्ज़न चाहिए।';

  @override
  String get sharedPlanRetry => 'फिर कोशिश करें';

  @override
  String get sharedPlanReport => 'इस प्लान की शिकायत करें';

  @override
  String sharedPlanReportByHand(String address) {
    return 'यहाँ मेल ऐप नहीं है। $address पर लिखें';
  }

  @override
  String get myLinksProgram => 'प्रोग्राम';

  @override
  String get myLinksRoutines => 'रूटीन';

  @override
  String get linkWhoSees => 'इसे कौन खोल सकता है';

  @override
  String dayNoteFrom(String coach) {
    return '$coach का नोट';
  }

  @override
  String get dayNoteFromCoach => 'आपके कोच का नोट';

  @override
  String get dayNoteMarkRead => 'पढ़ा हुआ मार्क करें';

  @override
  String get dayNoteRead => 'पढ़ा गया';

  @override
  String get coachModeTitle => 'कोचिंग मोड';

  @override
  String get coachModeHint =>
      'यहाँ आपके क्लाइंट दिखाता है, उनके प्लान, सूचनाओं और इनवाइट लिंक के साथ';

  @override
  String coachModeOnWithClients(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'जब तक $count क्लाइंट की कोचिंग है, चालू रहेगा',
      one: 'जब तक $count क्लाइंट की कोचिंग है, चालू रहेगा',
    );
    return '$_temp0';
  }

  @override
  String get coachPageTitle => 'आपके कोच';

  @override
  String get coachPageRow => 'कोच';

  @override
  String coachSince(String date) {
    return '$date से आपके कोच';
  }

  @override
  String get coachTodayNote => 'आज';

  @override
  String get coachNoNoteToday => 'आज का कोई नोट नहीं।';

  @override
  String get coachEnd => 'कोचिंग खत्म करें';

  @override
  String coachEndTitle(String coach) {
    return '$coach के साथ कोचिंग खत्म करें?';
  }

  @override
  String get coachEndBody =>
      'आपके कोच अब आपकी ट्रेनिंग नहीं देख पाएँगे और उन्हें बता दिया जाएगा। आपका प्लान और वर्कआउट वैसे ही रहेंगे।';

  @override
  String get coachEnded => 'कोचिंग खत्म हुई';

  @override
  String get coachEndFailed =>
      'कोचिंग खत्म नहीं हो सकी। कनेक्शन जाँचें और फिर कोशिश करें।';

  @override
  String get inviteTitle => 'कोचिंग का इनवाइट';

  @override
  String inviteFrom(String coach) {
    return '$coach आपके कोच बनना चाहते हैं';
  }

  @override
  String get inviteBody =>
      'आपके कोच वर्कआउट प्लान करते हैं और आपकी ट्रेनिंग और वज़न देखते हैं। नींद, रेडीनेस, चेक-इन और शरीर के माप सिर्फ़ आपको दिखते हैं।';

  @override
  String get inviteAccept => 'मंज़ूर करें';

  @override
  String inviteAccepted(String coach) {
    return '$coach अब आपके कोच हैं';
  }

  @override
  String get inviteInvalid =>
      'यह इनवाइट अब मान्य नहीं है। अपने कोच से नया लिंक माँगें।';

  @override
  String get inviteNeedsAccount =>
      'इनवाइट मंज़ूर करने के लिए सेटिंग में अपने अकाउंट में साइन इन करें।';

  @override
  String get inviteOwn => 'यह आपका अपना इनवाइट लिंक है।';

  @override
  String programStartsOn(String date) {
    return '$date से शुरू';
  }

  @override
  String get programNotStarted => 'प्रोग्राम अभी शुरू नहीं हुआ';

  @override
  String get startProgramNow => 'अभी शुरू करें';

  @override
  String get startProgramNowHint => 'इसे आज ही शुरू करें';

  @override
  String linkChooseButton(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count रूटीन का लिंक बनाएँ',
      one: '$count रूटीन का लिंक बनाएँ',
      zero: 'रूटीन चुनें',
    );
    return '$_temp0';
  }

  @override
  String myLinksCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count लिंक',
      one: '$count लिंक',
      zero: 'लिंक',
    );
    return '$_temp0';
  }

  @override
  String get settingsAboutSource => 'सोर्स कोड';

  @override
  String settingsAboutSourceHint(String address) {
    return 'AGPL-3.0 · $address';
  }

  @override
  String liveRecordNotice(String exercise, String weight) {
    return 'नया रिकॉर्ड · $exercise · $weight';
  }

  @override
  String get liveRecordExercise => 'यह एक्सरसाइज़';

  @override
  String get liveRecordMedal => 'पर्सनल रिकॉर्ड';

  @override
  String get exRepRecords => 'रेप रिकॉर्ड';

  @override
  String get exRepRecordsHint =>
      'हर रेप संख्या पर उठाया सबसे भारी वज़न। एक सेट अपने रेप और उससे कम हर संख्या के लिए गिना जाता है।';

  @override
  String exRepRecordFrom(int reps) {
    return '$reps रेप के सेट से';
  }

  @override
  String get histDoAgain => 'फिर से करें';

  @override
  String get workoutNoteAdd => 'इस वर्कआउट पर नोट जोड़ें';

  @override
  String get workoutNoteTitle => 'वर्कआउट का नोट';

  @override
  String get workoutNoteHint => 'कैसा रहा, अगली बार क्या बदलें';

  @override
  String get workoutNoteSave => 'नोट सेव करें';

  @override
  String get rtRoutineNote => 'रूटीन का नोट';

  @override
  String get rtRoutineNoteHint =>
      'इस रूटीन के हर वर्कआउट में सबसे ऊपर दिखता है';

  @override
  String get coachClientsRow => 'क्लाइंट';

  @override
  String coachClientsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count क्लाइंट',
      one: '$count क्लाइंट',
      zero: 'अभी कोई क्लाइंट नहीं',
    );
    return '$_temp0';
  }

  @override
  String get coachClientsTitle => 'क्लाइंट';

  @override
  String get coachClientsEmpty =>
      'अभी कोई क्लाइंट नहीं। वेब पर “कोचिंग” से इनवाइट लिंक भेजें।';

  @override
  String get coachOffline =>
      'कनेक्शन चाहिए। पिछली बार लोड हुआ डेटा दिख रहा है।';

  @override
  String get coachOfflineEmpty =>
      'कनेक्शन चाहिए। आपके क्लाइंट आपके अकाउंट के सर्वर से लोड होते हैं।';

  @override
  String get coachActivity => 'एक्टिविटी';

  @override
  String get coachActivityEmpty => 'पिछले 14 दिनों में कुछ नहीं।';

  @override
  String coachFeedFinished(String client, String title) {
    return '$client ने $title पूरा किया';
  }

  @override
  String coachFeedMissed(String client, String title) {
    return '$client से $title छूट गया';
  }

  @override
  String get coachFeedMissedSession => 'प्लान किया सेशन';

  @override
  String coachRecords(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count रिकॉर्ड',
      one: '$count रिकॉर्ड',
    );
    return '$_temp0';
  }

  @override
  String coachLastWorkout(String title, String when) {
    return 'पिछला: $title, $when';
  }

  @override
  String get coachNoWorkoutYet => 'अभी कोई वर्कआउट नहीं';

  @override
  String coachWeekDone(int done, int planned) {
    return 'इस हफ़्ते $planned में से $done पूरे';
  }

  @override
  String coachWeekDoneUnplanned(int done) {
    String _temp0 = intl.Intl.pluralLogic(
      done,
      locale: localeName,
      other: 'इस हफ़्ते $done वर्कआउट',
      one: 'इस हफ़्ते $done वर्कआउट',
      zero: 'इस हफ़्ते कुछ नहीं हुआ',
    );
    return '$_temp0';
  }

  @override
  String coachProgramWeek(String name, int week, int weeks) {
    return '$name · $weeks में से हफ़्ता $week';
  }

  @override
  String coachProgramWeekOpen(String name, int week) {
    return '$name · हफ़्ता $week';
  }

  @override
  String get coachProgramPaused => 'रुका हुआ';

  @override
  String get coachProgramEndsSoon => 'जल्द खत्म होगा';

  @override
  String get coachNoProgram => 'कोई प्रोग्राम नहीं चल रहा';

  @override
  String get clientThisWeek => 'इस हफ़्ते';

  @override
  String get clientRecentWorkouts => 'हाल के वर्कआउट';

  @override
  String get clientNoRecentWorkouts =>
      'पिछले पाँच हफ़्तों में कोई पूरा वर्कआउट नहीं।';

  @override
  String get clientWorkoutOpen => 'पूरा नहीं हुआ';

  @override
  String get clientDayMissed => 'छूट गया';

  @override
  String get clientNoteUnread => 'अभी नहीं पढ़ा';

  @override
  String get clientAddDayNote => 'नोट जोड़ें';

  @override
  String get clientPrivateNotes => 'निजी नोट';

  @override
  String get clientPrivateNotesHint => 'ये सिर्फ़ आपको दिखते हैं।';

  @override
  String get clientAddPrivateNote => 'निजी नोट जोड़ें';

  @override
  String get clientNoPrivateNotes => 'अभी कोई निजी नोट नहीं।';

  @override
  String dayNoteEditorTitle(String day) {
    return '$day का नोट';
  }

  @override
  String dayNoteEditorHint(String client) {
    return 'इस दिन के लिए $client को क्या पता होना चाहिए?';
  }

  @override
  String get dayNoteDelete => 'नोट हटाएँ';

  @override
  String get privateNoteEditorTitle => 'निजी नोट';

  @override
  String get privateNoteEditorHint => 'यह नोट सिर्फ़ आपको दिखता है';

  @override
  String get privateNoteDelete => 'नोट हटाएँ';

  @override
  String get coachSaveFailed =>
      'सेव नहीं हुआ। कनेक्शन जाँचें और फिर कोशिश करें।';

  @override
  String get clientEnd => 'कोचिंग खत्म करें';

  @override
  String clientEndTitle(String name) {
    return '$name की कोचिंग खत्म करें?';
  }

  @override
  String get clientEndBody =>
      'उनका प्लान और ट्रेनिंग उन्हीं के पास रहेंगे। आप उन्हें देख या उनका प्लान बदल नहीं पाएँगे, और उन्हें बता दिया जाएगा।';

  @override
  String clientEnded(String name) {
    return '$name की कोचिंग खत्म हुई';
  }

  @override
  String get clientWorkout => 'वर्कआउट';

  @override
  String get clientExercise => 'एक्सरसाइज़';

  @override
  String get clientExerciseSkipped => 'छोड़ा गया';

  @override
  String clientExercises(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count एक्सरसाइज़',
      one: '$count एक्सरसाइज़',
      zero: 'कोई एक्सरसाइज़ नहीं',
    );
    return '$_temp0';
  }

  @override
  String get clientNoExercises => 'कोई एक्सरसाइज़ नहीं';

  @override
  String get clientNoSets => 'कोई सेट लॉग नहीं';

  @override
  String clientSets(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count सेट',
      one: '$count सेट',
      zero: 'कोई सेट नहीं',
    );
    return '$_temp0';
  }

  @override
  String clientWorkSets(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count वर्किंग सेट',
      one: '$count वर्किंग सेट',
    );
    return '$_temp0';
  }

  @override
  String clientSetRir(String rir) {
    return 'RIR $rir';
  }

  @override
  String get clientRecordHeaviest => 'सबसे भारी वज़न';

  @override
  String get clientRecordOneRepMax => 'बेस्ट अनुमानित 1RM';

  @override
  String get clientRecordReps => 'सबसे ज़्यादा रेप';

  @override
  String get clientRecordVolume => 'एक सेशन का बेस्ट वॉल्यूम';

  @override
  String get clientRecordTime => 'सबसे लंबा समय';

  @override
  String get clientRecordDistance => 'सबसे लंबी दूरी';

  @override
  String get clientMonth => 'महीना';

  @override
  String get clientMonthBack => 'पिछला महीना';

  @override
  String get clientMonthNext => 'अगला महीना';

  @override
  String get clientLegendDone => 'हो गया';

  @override
  String get clientLegendNote => 'नोट';

  @override
  String get clientPlanSession => 'सेशन प्लान करें';

  @override
  String get clientPlanTitle => 'प्लान';

  @override
  String clientPlanOf(String name) {
    return '$name का प्लान';
  }

  @override
  String get clientPlanLoading => 'प्रोग्राम और रूटीन';

  @override
  String clientPlanCounts(int programs, int routines) {
    String _temp0 = intl.Intl.pluralLogic(
      programs,
      locale: localeName,
      other: '$programs प्रोग्राम',
      one: '$programs प्रोग्राम',
      zero: 'कोई प्रोग्राम नहीं',
    );
    String _temp1 = intl.Intl.pluralLogic(
      routines,
      locale: localeName,
      other: '$routines रूटीन',
      one: '$routines रूटीन',
      zero: 'कोई रूटीन नहीं',
    );
    return '$_temp0 · $_temp1';
  }

  @override
  String clientFollowing(String program) {
    return '$program चल रहा है';
  }

  @override
  String get clientFollowingNow => 'अभी चल रहा है';

  @override
  String get clientPrograms => 'प्रोग्राम';

  @override
  String get clientRoutines => 'रूटीन';

  @override
  String get clientNoPrograms => 'कोई प्रोग्राम नहीं';

  @override
  String get clientNoRoutines => 'कोई रूटीन नहीं';

  @override
  String get clientFolderEmpty => 'इस फ़ोल्डर में कोई रूटीन नहीं';

  @override
  String clientProgramShape(int weeks, int days) {
    String _temp0 = intl.Intl.pluralLogic(
      weeks,
      locale: localeName,
      other: '$weeks हफ़्ते',
      one: '$weeks हफ़्ता',
      zero: 'हफ़्ते तय नहीं',
    );
    String _temp1 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days दिन',
      one: '$days दिन',
    );
    return '$_temp0 · $_temp1';
  }

  @override
  String get clientPlanEditHint =>
      'प्रोग्राम या रूटीन की चीज़ें बदलने के लिए अपनी कॉपी बदलें और फिर से दें। क्लाइंट की कॉपी अपडेट होती है, दोहरी नहीं होती।';

  @override
  String get clientRemove => 'प्लान से हटाएँ';

  @override
  String clientRemoveTitle(String name) {
    return '$name हटाएँ?';
  }

  @override
  String get clientRemoveBody =>
      'यह क्लाइंट के प्लान से हट जाएगा। इससे किए उनके वर्कआउट बने रहेंगे।';

  @override
  String clientRemoved(String name) {
    return '$name हटाया गया';
  }

  @override
  String get clientRunTitle => 'प्रोग्राम';

  @override
  String clientRunCycle(int cycle) {
    return 'साइकल $cycle';
  }

  @override
  String clientRunStarted(String day) {
    return '$day को शुरू हुआ';
  }

  @override
  String clientRunStarts(String day) {
    return '$day को शुरू होगा';
  }

  @override
  String get clientRunPaused => 'रुका हुआ';

  @override
  String get clientRunPause => 'रोकें';

  @override
  String get clientRunResume => 'फिर शुरू करें';

  @override
  String get clientRunStop => 'बंद करें';

  @override
  String get clientRunPausedDone => 'प्रोग्राम रुका हुआ है';

  @override
  String get clientRunResumed => 'प्रोग्राम फिर शुरू हुआ';

  @override
  String get clientRunStopped => 'प्रोग्राम बंद हुआ';

  @override
  String get clientRunStartTitle => 'प्रोग्राम शुरू करें';

  @override
  String get clientRunSwitchTitle => 'दूसरे प्रोग्राम पर जाएँ';

  @override
  String get clientRunProgram => 'प्रोग्राम';

  @override
  String get clientRunStartsOn => 'शुरू होने का दिन';

  @override
  String get clientRunRestart => 'हफ़्ते 1 से';

  @override
  String get clientRunStart => 'शुरू करें';

  @override
  String get clientRunSwitch => 'बदलें';

  @override
  String get clientRunStartedDone => 'प्रोग्राम शुरू हुआ';

  @override
  String get coachAccept => 'मंज़ूर करें';

  @override
  String get coachDecline => 'अस्वीकार करें';

  @override
  String get coachAccepted => 'अनुरोध मंज़ूर हुआ';

  @override
  String get coachDeclined => 'अनुरोध अस्वीकार हुआ';

  @override
  String get coachWithdraw => 'वापस लें';

  @override
  String get coachWithdrawn => 'अनुरोध वापस लिया गया';

  @override
  String get coachRequestsIncoming => 'आपको मिले अनुरोध';

  @override
  String get coachRequestsSent => 'आपके भेजे अनुरोध';

  @override
  String coachRequestFrom(String coach) {
    return '$coach आपके कोच बनना चाहते हैं';
  }

  @override
  String coachRequestTo(String client) {
    return '$client के जवाब का इंतज़ार';
  }

  @override
  String get coachRequestExists =>
      'इस सदस्य के साथ पहले से अनुरोध या कनेक्शन है';

  @override
  String get coachRequestGone => 'इस अनुरोध का जवाब पहले ही दिया जा चुका है';

  @override
  String get coachCycle => 'आप पहले से इनके कोच हैं';

  @override
  String get coachMemberNotFound => 'इस ID का कोई सदस्य नहीं';

  @override
  String get coachMemberInvalid => 'यह सदस्य ID नहीं है';

  @override
  String get coachMemberSelf => 'यह आपकी अपनी सदस्य ID है';

  @override
  String get coachMemberHasCoach => 'इस सदस्य के पास पहले से कोच है';

  @override
  String get coachOfflineChange => 'कनेक्शन चाहिए। कुछ नहीं बदला।';

  @override
  String get coachGivePlan => 'प्लान दें';

  @override
  String get coachInvite => 'इनवाइट करें';

  @override
  String get coachInviteLink => 'इनवाइट लिंक';

  @override
  String get coachInviteLinkHint =>
      'QR कोड दिखाएँ या लिंक भेजें। जो साइन इन रहते हुए इसे खोलकर पुष्टि करेगा, वह आपका क्लाइंट बन जाएगा।';

  @override
  String get coachInviteMake => 'इनवाइट लिंक बनाएँ';

  @override
  String get coachInvitesOpen => 'चालू लिंक';

  @override
  String coachInviteDates(String made, String ends) {
    return '$made को बना · $ends को खत्म';
  }

  @override
  String get coachInviteRevoke => 'रद्द करें';

  @override
  String get coachInviteRevoked => 'लिंक रद्द हुआ';

  @override
  String get coachInviteMember => 'सदस्य ID से';

  @override
  String get coachInviteMemberHint =>
      'सामने वाले से उनकी प्रोफ़ाइल की सदस्य ID माँगें। वे ऐप में या वेब पर अनुरोध का जवाब देते हैं।';

  @override
  String get coachInviteSend => 'अनुरोध भेजें';

  @override
  String get coachInviteSent => 'अनुरोध भेजा गया';

  @override
  String get coachInviteSheetTitle => 'आपका इनवाइट लिंक';

  @override
  String coachInviteSheetBody(String day) {
    return '$day तक, एक बार काम करता है।';
  }

  @override
  String get coachInviteQr => 'इनवाइट लिंक का QR कोड';

  @override
  String get coachNotifications => 'सूचनाएँ';

  @override
  String get coachNotificationsEmpty => 'अभी कुछ नहीं';

  @override
  String get coachReadAll => 'सब पढ़े हुए मार्क करें';

  @override
  String coachUnread(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count बिना पढ़े',
      one: '$count बिना पढ़े',
    );
    return '$_temp0';
  }

  @override
  String get coachSomeone => 'कोई';

  @override
  String coachNoteRequest(String who) {
    return '$who ने आपको कोचिंग का अनुरोध भेजा';
  }

  @override
  String coachNoteJoined(String who) {
    return '$who अब आपके क्लाइंट हैं';
  }

  @override
  String coachNoteDeclined(String who) {
    return '$who ने आपका कोचिंग अनुरोध अस्वीकार किया';
  }

  @override
  String coachNoteCoachEnded(String who) {
    return '$who ने कोचिंग खत्म की';
  }

  @override
  String coachNoteLeft(String who) {
    return '$who ने कोचिंग छोड़ी';
  }

  @override
  String coachNoteFinished(String who, String title) {
    return '$who ने $title पूरा किया';
  }

  @override
  String coachNoteFinishedRecords(String who, String title, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$who ने $title पूरा किया, $count रिकॉर्ड के साथ',
      one: '$who ने $title पूरा किया, $count रिकॉर्ड के साथ',
    );
    return '$_temp0';
  }

  @override
  String get coachNoteAWorkout => 'वर्कआउट';

  @override
  String get coachNoteOther => 'कोचिंग अपडेट';

  @override
  String coachPlannedOn(String day) {
    return '$day के लिए प्लान';
  }

  @override
  String get giveWhat => 'क्या';

  @override
  String get giveTo => 'किसे';

  @override
  String get giveProgram => 'प्रोग्राम';

  @override
  String get giveRoutines => 'रूटीन';

  @override
  String get giveFolder => 'फ़ोल्डर';

  @override
  String get giveNoPrograms => 'अभी आपका अपना कोई प्रोग्राम नहीं है';

  @override
  String get giveNoRoutines => 'अभी आपका कोई रूटीन नहीं है';

  @override
  String get giveNoFolders => 'अभी आपका कोई फ़ोल्डर नहीं है';

  @override
  String get giveAgainHint =>
      'हर क्लाइंट को अपनी कॉपी मिलती है। वही फिर से देने पर वह अपडेट होती है।';

  @override
  String giveToClients(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count क्लाइंट को दें',
      one: '$count क्लाइंट को दें',
      zero: 'क्लाइंट चुनें',
    );
    return '$_temp0';
  }

  @override
  String giveDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count क्लाइंट को दिया गया',
      one: '$count क्लाइंट को दिया गया',
    );
    return '$_temp0';
  }

  @override
  String givePrograms(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count प्रोग्राम',
      one: '$count प्रोग्राम',
    );
    return '$_temp0';
  }

  @override
  String giveRoutinesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count रूटीन',
      one: '$count रूटीन',
    );
    return '$_temp0';
  }

  @override
  String giveFolders(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count फ़ोल्डर',
      one: '$count फ़ोल्डर',
    );
    return '$_temp0';
  }

  @override
  String get giveClose => 'हो गया';

  @override
  String plannedSheetTitle(String day) {
    return '$day का प्लान';
  }

  @override
  String get plannedStrength => 'वेट ट्रेनिंग';

  @override
  String get plannedCardio => 'कार्डियो';

  @override
  String get plannedRoutine => 'रूटीन';

  @override
  String get plannedNoRoutines =>
      'क्लाइंट के पास कोई रूटीन नहीं है। एक दें, या नीचे सेशन का नाम लिखें।';

  @override
  String get plannedCardioType => 'प्रकार';

  @override
  String get plannedTitle => 'शीर्षक';

  @override
  String get plannedMinutes => 'मिनट';

  @override
  String get plannedRemove => 'सेशन हटाएँ';

  @override
  String get plannedRemoveTitle => 'यह सेशन हटाएँ?';

  @override
  String get plannedRemoveBody =>
      'यह क्लाइंट के हफ़्ते से हट जाएगा। इससे हो चुके वर्कआउट बने रहेंगे।';

  @override
  String get plannedRemoved => 'सेशन हटाया गया';

  @override
  String get plannedSaved => 'सेशन सेव हुआ';

  @override
  String skipLeftoverTitleOne(String unit, String day, int week) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'साइकल',
      'other': 'हफ़्ते',
    });
    return '$_temp0 $week में $day बाकी है';
  }

  @override
  String skipLeftoverTitleMany(String unit, int week, int count) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'साइकल',
      'other': 'हफ़्ते',
    });
    return '$_temp0 $week में $count दिन बाकी हैं';
  }

  @override
  String skipLeftoverBody(String unit, String days, int next) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'साइकल',
      'other': 'हफ़्ता',
    });
    return 'नया हफ़्ता शुरू हो गया है। $days अभी करें, या $_temp0 $next शुरू करें।';
  }

  @override
  String skipLeftoverBodyEnd(String days) {
    return 'नया हफ़्ता शुरू हो गया है। $days अभी करें, या प्रोग्राम यहीं खत्म करें।';
  }

  @override
  String skipLeftoverDo(String day) {
    return '$day करें';
  }

  @override
  String skipLeftoverStart(String unit, int week) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'साइकल',
      'other': 'हफ़्ता',
    });
    return '$_temp0 $week शुरू करें';
  }

  @override
  String get skipLeftoverFinish => 'प्रोग्राम खत्म करें';

  @override
  String get skipLeftoverLater => 'बाद में';

  @override
  String skipNoticeNext(String unit, String days, String day, int week) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'साइकल',
      'other': 'हफ़्ता',
    });
    return '$days छोड़ा गया। अगला: $_temp0 $week · $day';
  }

  @override
  String skipNoticeEnd(String days) {
    return '$days छोड़ा गया। प्रोग्राम पूरा हुआ।';
  }

  @override
  String skipNoticeAutoNext(String unit, String days, String day, int week) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'साइकल',
      'other': 'हफ़्ता',
    });
    return 'नया हफ़्ता शुरू हुआ: $days छोड़ा गया। अगला: $_temp0 $week · $day';
  }

  @override
  String skipNoticeAutoEnd(String days) {
    return 'नया हफ़्ता शुरू हुआ: $days छोड़ा गया। प्रोग्राम पूरा हुआ।';
  }

  @override
  String skipNoticeCarriedOn(String unit, String day, int week) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'साइकल',
      'other': 'हफ़्ता',
    });
    return '$_temp0 $week में आगे $day है।';
  }

  @override
  String get skipButton => 'छोड़ें';

  @override
  String skipSheetTitle(String day) {
    return '$day छोड़ें?';
  }

  @override
  String get skipThisDay => 'यह दिन छोड़ें';

  @override
  String skipRestOfWeek(String unit, int week) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'साइकल',
      'other': 'हफ़्ते',
    });
    return '$_temp0 $week के बाकी दिन छोड़ें';
  }

  @override
  String skipNextIs(String unit, String day, int week) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'साइकल',
      'other': 'हफ़्ता',
    });
    return 'अगला: $_temp0 $week · $day';
  }

  @override
  String get skipEndsProgram => 'इससे प्रोग्राम खत्म हो जाएगा';

  @override
  String get skipDoAnyway => 'फिर भी करें';

  @override
  String get daySkipped => 'छोड़ा गया';

  @override
  String skipAnywayNotice(String day) {
    return '$day फिर से अगला है।';
  }

  @override
  String skipWeekSkipped(int count) {
    return '$count दिन छोड़े गए';
  }

  @override
  String get settingsWeekLeftover => 'जब हफ़्ता खत्म हो और दिन बाकी हों';

  @override
  String get settingsWeekLeftoverAsk => 'मुझसे पूछें';

  @override
  String get settingsWeekLeftoverAskHint =>
      '“आज” पूछता है कि बाकी दिन करने हैं या अगला हफ़्ता शुरू करना है।';

  @override
  String get settingsWeekLeftoverCarryOn => 'जारी रखें';

  @override
  String get settingsWeekLeftoverCarryOnHint =>
      'जहाँ छोड़ा था वहीं से जारी रखें: कैलेंडर कुछ भी कहे, बाकी दिन पहले आते हैं।';

  @override
  String get settingsWeekLeftoverNextWeek => 'अगला हफ़्ता';

  @override
  String get settingsWeekLeftoverNextWeekHint =>
      'अगला हफ़्ता शुरू करें: नया हफ़्ता आते ही बाकी दिन छूट जाते हैं।';

  @override
  String coachProgramStarts(String name, String day) {
    return '$name · $day को शुरू होगा';
  }

  @override
  String coachFeedSkipped(String name, int week, String day, String program) {
    return '$name ने $program का हफ़्ता $week · $day छोड़ा';
  }

  @override
  String cardioPlanZone(String amount, int zone) {
    return '$amount ज़ोन $zone';
  }

  @override
  String cardioPlanZones(String amount, int from, int to) {
    return '$amount ज़ोन $from–$to';
  }

  @override
  String cardioBlocksDone(int done, int total) {
    return '$total में से $done ब्लॉक';
  }

  @override
  String cardioBlocksShort(int done, int total) {
    return '$done/$total ब्लॉक';
  }

  @override
  String cardioRoundsDone(int done, int total) {
    return '$total में से $done राउंड';
  }

  @override
  String cardioTimeOf(String done, String total) {
    return '$done/$total';
  }

  @override
  String get summaryIntervals => 'इंटरवल';

  @override
  String get summaryBlocks => 'ब्लॉक';

  @override
  String get summaryAvgHeart => 'औसत हार्ट रेट';

  @override
  String get phaseNotRun => 'नहीं हुआ';

  @override
  String phaseEditTitle(String phase, String planned) {
    return '$phase · प्लान $planned';
  }

  @override
  String get phaseHeartField => 'bpm';

  @override
  String get phaseSave => 'सेव करें';

  @override
  String cardioBlockOf(int block, int blocks) {
    return 'ब्लॉक $block/$blocks';
  }

  @override
  String get cardioEndSession => 'सेशन खत्म करें';

  @override
  String get cardioSkipSession => 'सेशन छोड़ें';

  @override
  String cardioIntervalsDone(int done, int total) {
    return 'इंटरवल · $total में से $done राउंड';
  }

  @override
  String get phaseClear => 'साफ़ करें';

  @override
  String get settingsLanguage => 'भाषा';

  @override
  String get settingsLanguagePhone => 'फ़ोन जैसी';

  @override
  String get obLanguageTitle => 'आपको कौन सी भाषा चाहिए?';

  @override
  String get obLanguageHint => 'इसे बाद में प्रोफ़ाइल में बदल सकते हैं।';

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
    return '$first और $last';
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
  String get heartRateStrap => 'स्ट्रैप';

  @override
  String get bandYellow => 'पीला';

  @override
  String get bandOrange => 'नारंगी';

  @override
  String get bandRed => 'लाल';

  @override
  String get bandPink => 'गुलाबी';

  @override
  String get bandPurple => 'बैंगनी';

  @override
  String get bandBlue => 'नीला';

  @override
  String get bandGreen => 'हरा';

  @override
  String get bandBrown => 'भूरा';

  @override
  String get bandBlack => 'काला';

  @override
  String get bandGrey => 'ग्रे';

  @override
  String get bandOther => 'बैंड';

  @override
  String get eqDumbbell => 'डम्बल';

  @override
  String get eqAdjustableDumbbells => 'एडजस्टेबल डम्बल';

  @override
  String get eqDumbbellHandles => 'प्लेट वाले डम्बल हैंडल';

  @override
  String get eqBarbell => 'बारबेल';

  @override
  String get eqEzBar => 'EZ कर्ल बार';

  @override
  String get eqTrapBar => 'ट्रैप बार';

  @override
  String get eqSafetySquatBar => 'सेफ़्टी स्क्वाट बार';

  @override
  String get eqFixedBarbells => 'फ़िक्स्ड वज़न वाले बारबेल';

  @override
  String get eqWeightPlates => 'वेट प्लेट';

  @override
  String get eqKettlebell => 'केटलबेल';

  @override
  String get eqMedicineBall => 'मेडिसिन बॉल';

  @override
  String get eqSlamBall => 'स्लैम बॉल';

  @override
  String get eqSandbag => 'सैंडबैग';

  @override
  String get eqWeightVest => 'वेट वेस्ट';

  @override
  String get eqDipBelt => 'डिप बेल्ट';

  @override
  String get eqAnkleWeights => 'एंकल वेट';

  @override
  String get eqFlatBench => 'फ़्लैट बेंच';

  @override
  String get eqAdjustableBench => 'एडजस्टेबल बेंच';

  @override
  String get eqInclineBench => 'इन्क्लाइन बेंच';

  @override
  String get eqDeclineBench => 'डिक्लाइन बेंच';

  @override
  String get eqBenchPressStation => 'बेंच प्रेस स्टेशन';

  @override
  String get eqPreacherBench => 'प्रीचर बेंच';

  @override
  String get eqSquatRack => 'स्क्वाट रैक';

  @override
  String get eqPowerRack => 'पावर रैक';

  @override
  String get eqSmithMachine => 'स्मिथ मशीन';

  @override
  String get eqPullUpBar => 'पुल-अप बार';

  @override
  String get eqDipStation => 'डिप स्टेशन';

  @override
  String get eqCaptainsChair => 'कैप्टन्स चेयर';

  @override
  String get eqRomanChair => 'हाइपरएक्सटेंशन बेंच';

  @override
  String get eqGluteHamDeveloper => 'ग्लूट-हैम डेवलपर';

  @override
  String get eqLandmine => 'लैंडमाइन';

  @override
  String get eqPlyoBox => 'प्लायो बॉक्स';

  @override
  String get eqStepPlatform => 'स्टेप प्लेटफ़ॉर्म';

  @override
  String get eqDualCable => 'डुअल एडजस्टेबल पुली';

  @override
  String get eqCableCrossover => 'केबल क्रॉसओवर';

  @override
  String get eqSingleCable => 'सिंगल केबल मशीन';

  @override
  String get eqLatPulldown => 'लैट पुलडाउन';

  @override
  String get eqSeatedCableRow => 'सीटेड केबल रो';

  @override
  String get eqRopeAttachment => 'रोप अटैचमेंट';

  @override
  String get eqStraightBarAttachment => 'स्ट्रेट बार अटैचमेंट';

  @override
  String get eqVBarAttachment => 'V-बार अटैचमेंट';

  @override
  String get eqLatBarAttachment => 'लैट बार अटैचमेंट';

  @override
  String get eqDHandles => 'D-हैंडल';

  @override
  String get eqAnkleStrap => 'एंकल स्ट्रैप';

  @override
  String get eqLegPress => 'लेग प्रेस';

  @override
  String get eqHackSquat => 'हैक स्क्वाट';

  @override
  String get eqPendulumSquat => 'पेंडुलम स्क्वाट';

  @override
  String get eqBeltSquat => 'बेल्ट स्क्वाट';

  @override
  String get eqLegExtension => 'लेग एक्सटेंशन';

  @override
  String get eqSeatedLegCurl => 'सीटेड लेग कर्ल';

  @override
  String get eqLyingLegCurl => 'लाइंग लेग कर्ल';

  @override
  String get eqStandingLegCurl => 'स्टैंडिंग लेग कर्ल';

  @override
  String get eqHipAbductor => 'हिप एबडक्टर';

  @override
  String get eqHipAdductor => 'हिप एडक्टर';

  @override
  String get eqHipThrustMachine => 'हिप थ्रस्ट मशीन';

  @override
  String get eqGluteKickback => 'ग्लूट किकबैक मशीन';

  @override
  String get eqStandingCalfRaise => 'स्टैंडिंग काफ़ रेज़';

  @override
  String get eqSeatedCalfRaise => 'सीटेड काफ़ रेज़';

  @override
  String get eqChestPress => 'चेस्ट प्रेस';

  @override
  String get eqInclineChestPress => 'इन्क्लाइन चेस्ट प्रेस';

  @override
  String get eqPecDeck => 'पेक डेक / रियर डेल्ट फ़्लाई';

  @override
  String get eqShoulderPress => 'शोल्डर प्रेस';

  @override
  String get eqLateralRaiseMachine => 'लेटरल रेज़ मशीन';

  @override
  String get eqRowMachine => 'चेस्ट-सपोर्टेड रो मशीन';

  @override
  String get eqTBarRow => 'T-बार रो';

  @override
  String get eqPulldownMachine => 'प्लेट-लोडेड पुलडाउन';

  @override
  String get eqPulloverMachine => 'पुलओवर मशीन';

  @override
  String get eqAssistedPullUp => 'असिस्टेड पुल-अप / डिप';

  @override
  String get eqBicepCurlMachine => 'बाइसेप्स कर्ल मशीन';

  @override
  String get eqTricepsMachine => 'ट्राइसेप्स / डिप मशीन';

  @override
  String get eqBackExtension => 'बैक एक्सटेंशन मशीन';

  @override
  String get eqReverseHyper => 'रिवर्स हाइपर';

  @override
  String get eqAbCrunchMachine => 'एब क्रंच मशीन';

  @override
  String get eqRotaryTorso => 'रोटरी टॉर्सो';

  @override
  String get eqResistanceBands => 'रेज़िस्टेंस बैंड';

  @override
  String get eqLoopBands => 'लूप बैंड';

  @override
  String get eqPullUpBands => 'पुल-अप असिस्ट बैंड';

  @override
  String get eqSuspensionTrainer => 'सस्पेंशन ट्रेनर';

  @override
  String get eqRings => 'जिमनास्टिक रिंग';

  @override
  String get eqTreadmill => 'ट्रेडमिल';

  @override
  String get eqRowingMachine => 'रोइंग मशीन';

  @override
  String get eqStationaryBike => 'एक्सरसाइज़ बाइक';

  @override
  String get eqRecumbentBike => 'रिकम्बेंट बाइक';

  @override
  String get eqSpinBike => 'स्पिन बाइक';

  @override
  String get eqAirBike => 'एयर बाइक';

  @override
  String get eqElliptical => 'एलिप्टिकल';

  @override
  String get eqStairClimber => 'स्टेयर क्लाइंबर';

  @override
  String get eqSkiErg => 'स्की एर्ग';

  @override
  String get eqArmErgometer => 'आर्म एर्गोमीटर';

  @override
  String get eqJumpRope => 'कूदने की रस्सी';

  @override
  String get eqPool => 'स्विमिंग पूल';

  @override
  String get eqAbWheel => 'एब व्हील';

  @override
  String get eqStabilityBall => 'स्टेबिलिटी बॉल';

  @override
  String get eqBosu => 'BOSU बॉल';

  @override
  String get eqFoamRoller => 'फ़ोम रोलर';

  @override
  String get eqExerciseMat => 'एक्सरसाइज़ मैट';

  @override
  String get eqSled => 'पुश स्लेड';

  @override
  String get eqBattleRopes => 'बैटल रोप';

  @override
  String get eqClimbingRope => 'क्लाइंबिंग रोप';

  @override
  String get eqStretchingStrap => 'स्ट्रेचिंग स्ट्रैप';

  @override
  String get eqParallettes => 'पैरालेट्स';

  @override
  String get eqHandGripper => 'हैंड ग्रिपर';

  @override
  String get eqWristRoller => 'रिस्ट रोलर';

  @override
  String get eqTire => 'टायर';

  @override
  String get eqSledgehammer => 'स्लेजहैमर';

  @override
  String get permCamera =>
      'प्रोग्रेस फ़ोटो और आपकी अपनी एक्सरसाइज़ की फ़ोटो लेने के लिए। वे इसी iPhone में रहती हैं और कभी अपलोड नहीं होतीं।';

  @override
  String get permPhotos =>
      'प्रोग्रेस फ़ोटो और आपकी अपनी एक्सरसाइज़ की फ़ोटो चुनने के लिए। वे इसी iPhone में रहती हैं और कभी अपलोड नहीं होतीं।';

  @override
  String get permHealthRead =>
      'आपके शरीर का वज़न, बॉडी फ़ैट और लीन मास पढ़कर उनका ट्रेंड दिखाने के लिए (इसी iPhone में रहता है), दूसरे ऐप के वर्कआउट उनके हार्ट रेट के साथ इम्पोर्ट करने के लिए, और आपकी नींद, हार्ट रेट, हार्ट रेट वेरिएबिलिटी, साँस की दर, खून में ऑक्सीजन, कलाई का तापमान, कदम, एक्टिव एनर्जी और VO2 max पढ़कर आपकी नींद और रिकवरी को स्कोर देने के लिए। साइन इन करने पर इम्पोर्ट किए वर्कआउट आपके अकाउंट से सिंक होते हैं; नींद, दिल और एक्टिविटी का डेटा सिर्फ़ तब, जब आप उसे चालू करें।';

  @override
  String get permHealthWrite =>
      'आपके पूरे किए वर्कआउट (GPS से ट्रैक की एक्टिविटी के रूट सहित), शरीर का वज़न और बॉडी फ़ैट Apple Health में सेव करने के लिए।';

  @override
  String get permLocation =>
      'जिस रन, वॉक, राइड या हाइक को आप GPS से ट्रैक करना चुनते हैं, उसकी दूरी मापने और रूट बनाने के लिए। आपकी लोकेशन सिर्फ़ उस सेशन की रिकॉर्डिंग के दौरान पढ़ी जाती है। रूट हमारे सर्वर पर नहीं भेजा जाता; उसे Apple Health में सेव किया जा सकता है।';

  @override
  String get permLocationAlways =>
      'Sore Today कभी हर समय आपकी लोकेशन नहीं माँगता। वह इसे सिर्फ़ उस एक्टिविटी की रिकॉर्डिंग के दौरान पढ़ता है जिसे आपने GPS से ट्रैक करना चुना, स्क्रीन लॉक हो तब भी।';

  @override
  String get permBluetooth =>
      'वर्कआउट के दौरान आपके चेस्ट स्ट्रैप या आर्मबैंड का हार्ट रेट पढ़ने के लिए।';

  @override
  String get permWatchHealthRead =>
      'वर्कआउट के दौरान आपका हार्ट रेट दिखाने के लिए।';

  @override
  String get permWatchHealthWrite =>
      'आपके वर्कआउट हार्ट रेट, कैलोरी, दूरी और रूट के साथ Apple Health में सेव करने के लिए।';

  @override
  String get permWatchLocation =>
      'बाहर के रन, राइड, हाइक और स्विम का रूट, दूरी और पेस रिकॉर्ड करने के लिए।';

  @override
  String get healthPrivacyTitle =>
      'Sore Today हेल्थ डेटा कैसे इस्तेमाल करता है';

  @override
  String get healthPrivacyReads =>
      'यह नींद, हार्ट रेट, रेस्टिंग हार्ट रेट, हार्ट रेट वेरिएबिलिटी, साँस, खून में ऑक्सीजन, त्वचा का तापमान, कदम, एक्टिव एनर्जी, VO2 max, शरीर का वज़न, बॉडी फ़ैट, लीन मास और दूसरे ऐप के वर्कआउट पढ़ता है, ताकि आपकी रेडीनेस, रिकवरी, शरीर और ट्रेनिंग दिखा सके।';

  @override
  String get healthPrivacyWrites =>
      'यह आपके पूरे किए वर्कआउट उनकी दूरी और रूट के साथ, और आपका लॉग किया शरीर का वज़न और बॉडी फ़ैट लिखता है।';

  @override
  String get healthPrivacyAccount =>
      'अकाउंट के बिना यह सब इसी फ़ोन में रहता है। अकाउंट होने पर दूसरे ऐप के वर्कआउट आपकी ट्रेनिंग के साथ सिंक होते हैं, और नींद, दिल और एक्टिविटी का डेटा सिर्फ़ तब, जब आप “हेल्थ डेटा सिंक करें” चालू करें। Health Connect से पढ़ा शरीर का वज़न, बॉडी फ़ैट और लीन मास कभी इस फ़ोन से बाहर नहीं जाता।';

  @override
  String get healthPrivacyNever =>
      'इसे कभी बेचा नहीं जाता और कभी विज्ञापन के लिए इस्तेमाल नहीं किया जाता।';

  @override
  String get healthPrivacyOpen => 'प्राइवेसी पॉलिसी पढ़ें';

  @override
  String get healthPrivacyClose => 'बंद करें';

  @override
  String get waWarmupsDone => 'वॉर्म-अप पूरा';

  @override
  String get waSkipSet => 'सेट छोड़ें';

  @override
  String get waAddSet => 'सेट जोड़ें';

  @override
  String get waChangeExercise => 'एक्सरसाइज़ बदलें';

  @override
  String get waSkipExercise => 'एक्सरसाइज़ छोड़ें';

  @override
  String get waCompleteExercise => 'एक्सरसाइज़ पूरी करें';

  @override
  String get waEffort => 'मेहनत';

  @override
  String get waEndWorkout => 'वर्कआउट खत्म करें';

  @override
  String get waNotes => 'नोट';

  @override
  String get waMoreOnIphone => 'और iPhone पर';

  @override
  String get waChange => 'बदलें';

  @override
  String get waRepsInReserve => 'बचे रेप (RIR)';

  @override
  String get waDone => 'हो गया';

  @override
  String get waSaved => 'सेव हुआ';

  @override
  String waSavedKm(String km) {
    return 'सेव हुआ · $km km';
  }

  @override
  String waStartingNow(String name) {
    return '$name शुरू';
  }

  @override
  String waNextIn(String phase) {
    return '$phase शुरू होने में';
  }

  @override
  String get waAboveRange => 'रेंज से ऊपर · धीमा करें';

  @override
  String get waBelowRange => 'रेंज से नीचे · तेज़ करें';

  @override
  String waAboveZone(String zone) {
    return 'ज़ोन $zone से ऊपर · धीमा करें';
  }

  @override
  String waBelowZone(String zone) {
    return 'ज़ोन $zone से नीचे · तेज़ करें';
  }

  @override
  String get waGoalReached => 'लक्ष्य पूरा · जारी रखें या खत्म करें';

  @override
  String get waPausedOnIphone => 'iPhone पर रुका';

  @override
  String get waResumed => 'फिर शुरू';

  @override
  String get waPaused => 'रुका हुआ';

  @override
  String waOf(String index, String count) {
    return '$index/$count';
  }

  @override
  String get waStillGoing => 'अभी जारी है?';

  @override
  String get waNothingLogged => 'कुछ देर से कुछ लॉग नहीं हुआ।';

  @override
  String get waIphoneUnreachable => 'iPhone से संपर्क नहीं।';

  @override
  String get waKeepGoing => 'जारी रखें';

  @override
  String get waStopOnWatch => 'वॉच पर रोकें';

  @override
  String get waStopSavesNothing =>
      'वॉच पर रोकने से Health में कुछ सेव नहीं होता।';

  @override
  String get waNotConnected => 'iPhone कनेक्ट नहीं';

  @override
  String get waNotConnectedKept =>
      'iPhone कनेक्ट नहीं। सेट वॉच पर सुरक्षित हैं।';

  @override
  String waZone(String zone) {
    return 'ज़ोन $zone';
  }

  @override
  String waZoneShort(String zone) {
    return 'Z$zone';
  }

  @override
  String get waInRange => 'रेंज में';

  @override
  String get waBelow => 'नीचे · तेज़ करें';

  @override
  String get waAbove => 'ऊपर · धीमा करें';

  @override
  String get waSuggestedSame => 'सुझाव · पिछली बार जितना';

  @override
  String get waSuggestedOnly => 'सुझाव · पिछला नहीं';

  @override
  String get waSuggested => 'सुझाव';

  @override
  String get waLastTime => 'पिछली बार';

  @override
  String get waEnteredOnPhone => 'फ़ोन पर डाला';

  @override
  String get waEnteredOther => 'अन्य';

  @override
  String get waEnteredShowOthers =>
      'फ़ोन पर डाला गया। सुझाव और पिछली बार दिखाएँ';

  @override
  String get waUsePhone => 'फ़ोन वाला मान लें';

  @override
  String get waExercises => 'एक्सरसाइज़';

  @override
  String waLast(String values) {
    return 'पिछला $values';
  }

  @override
  String get waElapsed => 'बीता समय';

  @override
  String get waVolume => 'वॉल्यूम';

  @override
  String get waSets => 'सेट';

  @override
  String get waHeartRate => 'हार्ट रेट';

  @override
  String waHeartRateFrom(String source) {
    return 'हार्ट रेट · $source';
  }

  @override
  String get waBackToSet => 'सेट पर लौटें';

  @override
  String get waReps => 'रेप';

  @override
  String get waWeight => 'वज़न';

  @override
  String get waLoad => 'लोड';

  @override
  String get waStopAlert => 'रोकने के लिए Crown घुमाएँ या टैप करें';

  @override
  String get waTimeInZone => 'ज़ोन में समय';

  @override
  String get waNextSegment => 'अगला सेगमेंट';

  @override
  String get waLeft => 'बाकी';

  @override
  String get waDistance => 'दूरी';

  @override
  String get waPace => 'पेस';

  @override
  String get waAvgHeartRate => 'औसत हार्ट रेट';

  @override
  String get waTarget => 'टारगेट';

  @override
  String get waPlan => 'प्लान';

  @override
  String get waResume => 'फिर शुरू';

  @override
  String get waPause => 'रोकें';

  @override
  String get waLockWater => 'वॉटर लॉक';

  @override
  String get waZoneAlerts => 'ज़ोन अलर्ट';

  @override
  String get waEnd => 'खत्म';

  @override
  String get waSkip => 'छोड़ें';

  @override
  String waNextIs(String name) {
    return 'अगला: $name';
  }

  @override
  String get waNothingNext => 'आगे कुछ नहीं · आखिरी सेट पूरा';

  @override
  String get waStartingOnIphone => 'iPhone पर शुरू हो रहा है…';

  @override
  String get waWorkout => 'वर्कआउट';

  @override
  String get waOpenOnIphone => 'iPhone पर खोलें';

  @override
  String get waFollow => 'वॉच पर देखें';

  @override
  String get waStart => 'शुरू करें';

  @override
  String get waIphoneAway => 'iPhone दूर है · बाद में सिंक';

  @override
  String get waNeedsIphone => 'iPhone चाहिए';

  @override
  String get waNoProgramDay => 'शुरू करने के लिए प्रोग्राम का कोई दिन नहीं।';

  @override
  String get waStartOnIphone =>
      'iPhone पर वर्कआउट शुरू करें और वह यहाँ खुलेगा।';

  @override
  String get waOpenApp => 'iPhone पर Sore Today खोलें।';

  @override
  String get waComesFromIphone => 'वर्कआउट iPhone से आता है।';

  @override
  String get waNext => 'अगला';

  @override
  String waSetCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count सेट',
      one: '$count सेट',
    );
    return '$_temp0';
  }

  @override
  String waExerciseCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count एक्सरसाइज़',
      one: '$count एक्सरसाइज़',
    );
    return '$_temp0';
  }

  @override
  String waSegmentCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count सेगमेंट',
      one: '$count सेगमेंट',
    );
    return '$_temp0';
  }

  @override
  String get waTime => 'समय';

  @override
  String get waFinishWorkout => 'वर्कआउट पूरा करें';

  @override
  String get waDiscard => 'हटाएँ';

  @override
  String get waFinishOffline =>
      'iPhone कनेक्ट नहीं: पूरा करने पर यहाँ से Health में सेव होगा; iPhone को ऐप खुलने पर मिलेगा।';

  @override
  String get waDiscardQuestion => 'यह वर्कआउट हटाएँ?';

  @override
  String get waDiscardWorkout => 'वर्कआउट हटाएँ';

  @override
  String get waKeepIt => 'रखें';

  @override
  String get waDiscardNote => 'Health या iPhone में कुछ सेव नहीं होगा।';

  @override
  String get waWhere => 'कहाँ';

  @override
  String get waPool => 'पूल';

  @override
  String get waOpenWater => 'खुला पानी';

  @override
  String get waOutdoor => 'आउटडोर';

  @override
  String get waIndoor => 'इनडोर';

  @override
  String get waHowDidItFeel => 'कैसा लगा?';

  @override
  String get waCardioDone => 'कार्डियो पूरा';

  @override
  String get waCardio => 'कार्डियो';

  @override
  String waMinutesShort(String count) {
    return '$countमि';
  }

  @override
  String get waPhaseWarmup => 'वॉर्म-अप';

  @override
  String get waPhaseWork => 'वर्क';

  @override
  String get waPhaseRest => 'रेस्ट';

  @override
  String get waPhaseCooldown => 'कूल-डाउन';

  @override
  String get waPhaseSteady => 'एक जैसा पेस';

  @override
  String waWeek(String week) {
    return 'हफ़्ता $week';
  }

  @override
  String waSetNumber(String index, String count) {
    return 'सेट $index/$count';
  }

  @override
  String waWarmupNumber(String index, String count) {
    return 'वॉर्म-अप $index/$count';
  }

  @override
  String waWarmupNumberShort(String index, String count) {
    return 'W$index/$count';
  }

  @override
  String get waBodyweight => 'BW';

  @override
  String get waTypeSet => 'सेट';

  @override
  String get waTypeWarmup => 'वॉर्म-अप';

  @override
  String get waTypeDrop => 'ड्रॉप सेट';

  @override
  String get waTypePartial => 'पार्शियल';

  @override
  String get waTypeHold => 'होल्ड';

  @override
  String get waTypeMyoRep => 'मायो-रेप';

  @override
  String get waTypeExtra => 'एक्स्ट्रा सेट';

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
    return '$bpm bpm तक';
  }

  @override
  String waBpmFrom(String bpm) {
    return '$bpm bpm से ऊपर';
  }

  @override
  String get waTalkFull => 'पूरे वाक्य बोल सकते हैं';

  @override
  String get waTalkShort => 'छोटे वाक्य बोल सकते हैं';

  @override
  String get waTalkFew => 'बस कुछ शब्द';

  @override
  String get waTalkNone => 'बोलना मुश्किल';

  @override
  String waRound(String round, String rounds) {
    return 'राउंड $round/$rounds';
  }

  @override
  String get waToday => 'आज';

  @override
  String waTodayIs(String name) {
    return 'आज: $name';
  }

  @override
  String get waNothingPlanned => 'कोई वर्कआउट प्लान नहीं';

  @override
  String get waWidgetAbout =>
      'आज का वर्कआउट, या चल रहे वर्कआउट का सेट और रेस्ट।';

  @override
  String waRestOver(String detail) {
    return 'रेस्ट खत्म · $detail';
  }

  @override
  String get waNotUpdating => 'अपडेट नहीं हो रहा · ऐप खोलें';

  @override
  String get waSwapOriginal => 'प्लान वाली एक्सरसाइज़';

  @override
  String get waSwapPlanned => 'प्लान में';

  @override
  String get waSwapElsewhere => 'दूसरा इक्विपमेंट';

  @override
  String get waSwapSameMuscle => 'वही मसल';
}
