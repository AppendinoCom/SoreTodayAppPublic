// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Turkish (`tr`).
class AppLocalizationsTr extends AppLocalizations {
  AppLocalizationsTr([String locale = 'tr']) : super(locale);

  @override
  String get appName => 'Sore Today';

  @override
  String get ppSearchHint => 'Ada göre ara';

  @override
  String ppCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count plan',
      one: '1 plan',
    );
    return '$_temp0';
  }

  @override
  String ppShowResults(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count planı göster',
      one: '1 planı göster',
      zero: 'Uygun plan yok',
    );
    return '$_temp0';
  }

  @override
  String get ppType => 'Tür';

  @override
  String get ppTypePrograms => 'Programlar';

  @override
  String get ppTypeOneMuscle => 'Tek kas grubu';

  @override
  String get ppTypeRoutines => 'Rutinler';

  @override
  String get ppDays => 'Haftada gün';

  @override
  String ppDaysOf(String days) {
    return 'Haftada $days gün';
  }

  @override
  String ppOr(String first, String last) {
    return '$first veya $last';
  }

  @override
  String get ppFor => 'Kimin için';

  @override
  String get ppForAnyone => 'Herkes';

  @override
  String get ppForWomen => 'Kadınlar';

  @override
  String get ppForMen => 'Erkekler';

  @override
  String get ppMadeForWomen => 'Kadınlar için';

  @override
  String get ppMadeForMen => 'Erkekler için';

  @override
  String get ppAllLevels => 'Tüm seviyeler';

  @override
  String ppLevelRange(String from, String to) {
    return '$from – $to';
  }

  @override
  String get ppNothingTitle => 'Hepsine uyan plan yok';

  @override
  String ppNothingLeaveOut(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Bunlardan birini çıkar:',
      one: 'Bunu çıkar:',
    );
    return '$_temp0';
  }

  @override
  String get ppNothingMore => 'Başka bir ad ya da daha az filtre dene.';

  @override
  String get ppInRoutines => 'Rutinlerinde var';

  @override
  String get ppFolderOwned =>
      'Bu klasördeki rutinler sende zaten var. Yeniden eklersen bir kopya oluşur, seninkiler olduğu gibi kalır.';

  @override
  String get ppPlanOwned =>
      'Bu sende zaten var. Yeniden eklersen bir kopya oluşur, seninki olduğu gibi kalır.';

  @override
  String ppAddFolder(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count rutinli klasörü ekle',
      one: '1 rutinli klasörü ekle',
    );
    return '$_temp0';
  }

  @override
  String get ppFolderLoadFailed => 'Bu klasör okunamadı.';

  @override
  String get ppAddCopy => 'Bir kopya daha ekle';

  @override
  String ppAddRoutine(String name) {
    return 'Ekle: $name';
  }

  @override
  String bpDaysPerWeek(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'haftada $count gün',
      one: 'haftada 1 gün',
    );
    return '$_temp0';
  }

  @override
  String bpDaysPerWeekRange(int fewest, int most) {
    return 'haftada $fewest–$most gün';
  }

  @override
  String get bpOwned => 'Programlarında var';

  @override
  String get bpOwnedNote =>
      'Bu program sende zaten var. Kopyan haftalarını, döngülerini ve antrenmanlarını korur.';

  @override
  String get bpStart => 'Programı başlat';

  @override
  String get bpOpen => 'Programımı aç';

  @override
  String bpWeekOf(String unit, int week, String label) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'döngü',
      'other': 'hafta',
    });
    return '$week. $_temp0 · $label';
  }

  @override
  String get bpLoadFailed => 'Bu program okunamadı.';

  @override
  String get weekPlanTitle => 'Haftalık plan';

  @override
  String get weekThisWeek => 'Bu hafta';

  @override
  String get weekEdit => 'Planı düzenle';

  @override
  String get weekRestDay => 'Dinlenme günü';

  @override
  String get weekToday => 'Bugün';

  @override
  String get weekStart => 'Başla';

  @override
  String weekStartRoutine(String routine) {
    return 'Başlat: $routine';
  }

  @override
  String get weekDone => 'Yapıldı';

  @override
  String get weekDoneToday => 'Bugün yapıldı';

  @override
  String weekMovedFrom(String day) {
    return 'Taşındığı gün: $day';
  }

  @override
  String weekMovedTo(String day) {
    return 'Yeni günü: $day';
  }

  @override
  String get weekMove => 'Başka güne taşı';

  @override
  String weekMoveTitle(String routine) {
    return 'Şu güne taşı: $routine';
  }

  @override
  String get weekMoveHere => 'Buraya antrenman taşı';

  @override
  String get weekMoveHereTitle => 'Hangi antrenman?';

  @override
  String get weekMoveHint => 'Yalnızca bu hafta değişir';

  @override
  String get weekUndoMoves => 'Bu haftaki taşımaları geri al';

  @override
  String get weekPlanYourWeek => 'Haftanı planla';

  @override
  String get weekPlanYourWeekHint =>
      'Her antrenman gününe bir rutin ver, Bugün sırada ne olduğunu bilsin.';

  @override
  String get weekEditorHint =>
      'Antrenman yaptığın her gün için bir rutin seç; diğer günler dinlenme günüdür. Bugün ekranında antrenman taşımak yalnızca o haftayı değiştirir.';

  @override
  String get weekProgramNote =>
      'Şu an bir program izliyorsun, bu yüzden Bugün onun günlerini gösterir. Program yokken ya da duraklatılmışken haftalık plan devreye girer.';

  @override
  String weekTrainingDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Haftada $count antrenman günü',
      one: 'Haftada 1 antrenman günü',
      zero: 'Henüz antrenman günü yok',
    );
    return '$_temp0';
  }

  @override
  String get weekRoutines => 'Rutinlerin';

  @override
  String get weekNoRoutines =>
      'Önce bir rutin oluştur; haftalık plan rutinlerinden kurulur.';

  @override
  String get bodyTitle => 'Vücut ağırlığı';

  @override
  String get bodyLatest => 'Son';

  @override
  String get bodyLog => 'Kilonu kaydet';

  @override
  String get bodyLogFirst => 'Vücut ağırlığını kaydet';

  @override
  String get bodyLogFirstHint => 'Zaman içinde ve hedefine doğru izle';

  @override
  String get bodyNewTitle => 'Yeni tartı';

  @override
  String get bodyEditTitle => 'Tartıyı düzenle';

  @override
  String bodyWeightField(String unit) {
    return 'Kilo ($unit)';
  }

  @override
  String get bodyDate => 'Tarih';

  @override
  String get bodyInvalid => 'Bir ağırlık gir';

  @override
  String get bodyReplaces => 'Bu, o günkü tartının yerini alır.';

  @override
  String get bodySave => 'Kaydet';

  @override
  String get bodyDelete => 'Tartıyı sil';

  @override
  String get bodyDeleted => 'Tartı silindi';

  @override
  String get bodyHistory => 'Tartılar';

  @override
  String get bodyEmpty => 'Henüz tartı yok.';

  @override
  String get bodyChartNeedsTwo => 'Grafik ikinci tartıdan sonra görünür.';

  @override
  String get bodyToday => 'Bugün';

  @override
  String get bodyYesterday => 'Dün';

  @override
  String get bodyGoalTitle => 'Hedef kilo';

  @override
  String get bodyGoalHint =>
      'Hedefe doğru değişimler yeşil, uzaklaşanlar kehribar rengi görünür.';

  @override
  String get bodyGoalNone => 'Hedef yok';

  @override
  String bodyGoalIs(String weight) {
    return 'Hedef $weight';
  }

  @override
  String bodyGoalLeft(String amount) {
    return '$amount kaldı';
  }

  @override
  String get bodyGoalReached => 'ulaşıldı';

  @override
  String get bodyGoalClear => 'Hedefi kaldır';

  @override
  String get bodyAreaTitle => 'Vücut';

  @override
  String get bodyTabWeight => 'Kilo';

  @override
  String get bodyTabMeasurements => 'Ölçümler';

  @override
  String get bodyTabPhotos => 'Fotoğraflar';

  @override
  String get measureBodyFat => 'Yağ oranı';

  @override
  String get measureNeck => 'Boyun';

  @override
  String get measureShoulders => 'Omuz';

  @override
  String get measureChest => 'Göğüs';

  @override
  String get measureWaist => 'Bel';

  @override
  String get measureHips => 'Kalça';

  @override
  String get measureBicepsLeft => 'Sol biceps';

  @override
  String get measureBicepsRight => 'Sağ biceps';

  @override
  String get measureForearmLeft => 'Sol ön kol';

  @override
  String get measureForearmRight => 'Sağ ön kol';

  @override
  String get measureThighLeft => 'Sol uyluk';

  @override
  String get measureThighRight => 'Sağ uyluk';

  @override
  String get measureCalfLeft => 'Sol baldır';

  @override
  String get measureCalfRight => 'Sağ baldır';

  @override
  String get measureLog => 'Ölçüm kaydet';

  @override
  String get measureNewTitle => 'Yeni ölçümler';

  @override
  String get measureNewHint => 'Ölçtüklerini doldur, gerisini boş bırak.';

  @override
  String get measureEditTitle => 'Ölçümü düzenle';

  @override
  String get measureEmpty =>
      'Henüz ölçüm yok. Vücudunun nasıl değiştiğini görmek için ara sıra ölç.';

  @override
  String get measureNever => 'Ölçülmedi';

  @override
  String get measureInvalid => 'Geçerli bir değer gir';

  @override
  String get measureReplaces => 'O gün kaydettiğinin yerini alır.';

  @override
  String get measureDelete => 'Ölçümü sil';

  @override
  String get measureDeleted => 'Ölçüm silindi';

  @override
  String get measureHistory => 'Geçmiş';

  @override
  String get measureChartNeedsTwo => 'Grafik ikinci ölçümden sonra görünür.';

  @override
  String get photoAdd => 'Fotoğraf ekle';

  @override
  String get photoTake => 'Fotoğraf çek';

  @override
  String get photoPick => 'Galeriden seç';

  @override
  String get photoPrivacy =>
      'İlerleme fotoğrafları bu telefonda kalır. Asla yüklenmez, eşitlenmez, bu uygulamanın yedeklerine ve dışa aktarmalarına konmaz.';

  @override
  String get photoEmpty =>
      'Henüz ilerleme fotoğrafı yok. Birkaç haftada bir aynı ışıkta ve pozda çek.';

  @override
  String get photoPoseFront => 'Ön';

  @override
  String get photoPoseSide => 'Yan';

  @override
  String get photoPoseBack => 'Arka';

  @override
  String get photoPoseNone => 'Poz yok';

  @override
  String get photoPose => 'Poz';

  @override
  String get photoNewTitle => 'Yeni ilerleme fotoğrafı';

  @override
  String get photoEditTitle => 'Fotoğraf';

  @override
  String get photoCompare => 'Karşılaştır';

  @override
  String get photoCompareNeedsTwo =>
      'Karşılaştırmak için iki farklı günde fotoğraf ekle.';

  @override
  String get photoDelete => 'Fotoğrafı sil';

  @override
  String get photoDeleteConfirm =>
      'Bu fotoğraf telefonundan silinsin mi? Bu geri alınamaz.';

  @override
  String get photoCancel => 'Vazgeç';

  @override
  String get photoDeleted => 'Fotoğraf silindi';

  @override
  String get photoFailed =>
      'Fotoğraf eklenemedi. Telefonun ayarlarından kamera ya da fotoğraf erişimine izin ver.';

  @override
  String get healthAppleHealth => 'Apple Health';

  @override
  String get healthConnect => 'Health Connect';

  @override
  String healthSync(String store) {
    return '$store ile eşitle';
  }

  @override
  String get healthUnavailable => 'Bu cihazda kullanılamıyor.';

  @override
  String get healthNeedsInstall =>
      'Kullanmak için Health Connect’i yükle ya da güncelle.';

  @override
  String healthDenied(String store) {
    return 'Erişim verilmedi. İzni şurada verebilirsin: $store.';
  }

  @override
  String get wellnessAllow => 'Uyku ve kalp verilerine izin ver';

  @override
  String get wellnessAllowHint =>
      'Uyku, HRV, nabız, solunum, SpO₂, sıcaklık. Yalnızca okuma.';

  @override
  String get wellnessDelete => 'Zindelik verilerini sil';

  @override
  String wellnessDeleteHint(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count gün kayıtlı',
      one: '1 gün kayıtlı',
      zero: 'Kayıtlı veri yok',
    );
    return '$_temp0';
  }

  @override
  String get wellnessDeleteTitle => 'Zindelik verileri silinsin mi?';

  @override
  String wellnessDeleteBody(String store) {
    return 'Kayıtlı tüm geceler ve check-in’ler bu telefondan, eşitleme yapıyorsan hesabından da silinir. Antrenmanların ve vücut ağırlığın kalır. $store kendi verilerini korur.';
  }

  @override
  String hbUse(String store) {
    return '$store kullan';
  }

  @override
  String hbUseSub(String store) {
    return 'Kilonu $store üzerinden oku ya da buraya kaydet';
  }

  @override
  String hbOffer(String store) {
    return '$store uygulamasına kaydeden bir tartın ya da başka bir uygulaman mı var? Kilonu, yağ oranını ve yağsız kütleni oradan oku. Bunlar bu telefonda kalır.';
  }

  @override
  String hbOn(String store) {
    return 'Kilo, yağ oranı ve yağsız kütle $store üzerinden gelir ve bu telefonda kalır. Buraya kaydettiğin kilo o gün için geçerli olur.';
  }

  @override
  String hbNothing(String store) {
    return '$store üzerinden hiçbir şey gelmedi. Kilon orada varsa Sore Today’in okuyabildiğini kontrol et: Sağlık uygulamasında profilin, ardından Uygulamalar.';
  }

  @override
  String hbNothingAndroid(String store) {
    return '$store üzerinden hiçbir şey gelmedi. Kilon orada varsa $store uygulama izinlerinden Sore Today’in okuyabildiğini kontrol et.';
  }

  @override
  String hbNothingSub(String store) {
    return '$store içinde henüz bir şey yok. Kilonu buraya kaydet';
  }

  @override
  String hbFailed(String store) {
    return '$store açılamadı';
  }

  @override
  String hbFrom(String store) {
    return '$store';
  }

  @override
  String hbSheetFromStore(String store) {
    return 'Bu ağırlık $store üzerinden geldi; orada değiştir ya da sil. Buraya kaydettiğin ağırlık bu gün için onun yerini alır.';
  }

  @override
  String hbStop(String store) {
    return '$store üzerinden okumayı durdur';
  }

  @override
  String get hbComposition => 'Vücut kompozisyonu';

  @override
  String get hbBodyFat => 'Yağ oranı';

  @override
  String get hbLeanMass => 'Yağsız kütle';

  @override
  String get hbFatMass => 'Yağ kütlesi';

  @override
  String get hbFatMassHint =>
      'Her ikisinin de olduğu günlerde kilo çarpı yağ oranı.';

  @override
  String hbChangeSince(String change, String day) {
    return '$change · $day tarihinden beri';
  }

  @override
  String hbNoneRecent(String day) {
    return '$day · son 3 ayda yok';
  }

  @override
  String get hbReadAll => 'Her şeyi yeniden oku';

  @override
  String hbReadingNow(String store) {
    return '$store okunuyor…';
  }

  @override
  String get hbReadJustNow => 'Az önce güncellendi';

  @override
  String get hbReadUnderMinute => 'Son okuma: bir dakikadan kısa süre önce';

  @override
  String hbReadMinutesAgo(int minutes) {
    return 'Son okuma: $minutes dk önce';
  }

  @override
  String hbReadHoursAgo(int hours) {
    return 'Son okuma: $hours sa önce';
  }

  @override
  String hbReadOn(String day) {
    return 'Son okuma: $day';
  }

  @override
  String hbReadNothingNew(String store) {
    return '$store içinde yeni bir şey yok';
  }

  @override
  String hbReadNew(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count yeni değer',
      one: '1 yeni değer',
    );
    return '$_temp0';
  }

  @override
  String hbReadFailed(String store) {
    return '$store şu an okunamadı. Yeniden denemek için aşağı çek.';
  }

  @override
  String get hbSumWeight => 'Ağırlık';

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
    return '$count değer olası görünmediği için alınmadı';
  }

  @override
  String hbSumTitle(String store, String parts) {
    return '$store üzerinden okundu: $parts';
  }

  @override
  String get remindGroup => 'Plan ve hatırlatıcılar';

  @override
  String get remindWeekPlanHint => 'Her antrenman günü için bir rutin';

  @override
  String get remindWorkout => 'Antrenman hatırlatıcısı';

  @override
  String get remindWorkoutHint =>
      'Planlanan antrenmanın henüz başlamadığı günlerde';

  @override
  String get remindTime => 'Hatırlatma saati';

  @override
  String get remindDenied =>
      'Sore Today için bildirimler kapalı. Sistem ayarlarından izin ver.';

  @override
  String get remindTitle => 'Antrenman zamanı';

  @override
  String get remindBody => 'Bugün için bir antrenman planlı.';

  @override
  String get remindKeepAwake => 'Ekranı açık tut';

  @override
  String get ciRemindTitle => 'Sabah check-in’i';

  @override
  String get ciRemindBody => 'Bugün nasıl hissediyorsun? Üç kısa soru.';

  @override
  String get ciRemindRow => 'Check-in hatırlatıcısı';

  @override
  String ciRemindAt(String time) {
    return 'Hatırlatma saati: $time';
  }

  @override
  String get ciRemindHint => 'Bugünkü check-in açıkken tek bildirim.';

  @override
  String get ciRemindNeedsCheckIn => 'Günlük check-in açıkken çalışır.';

  @override
  String get remindKeepAwakeHint => 'Bir antrenman açıkken';

  @override
  String get rtFreeWorkout => 'Serbest antrenman';

  @override
  String get rtEmptyWorkoutTitle => 'İlk egzersizini ekle';

  @override
  String get rtEmptyWorkoutBody =>
      'Bugün ne istersen çalış. Bitirince rutin olarak saklayabilirsin.';

  @override
  String get rtReorderExercises => 'Egzersizleri sırala';

  @override
  String get rtReorder => 'Sırala';

  @override
  String get rtReorderHint => 'Egzersizi istediğin yere sürükle.';

  @override
  String get rtDiscardWorkout => 'Antrenmanı at';

  @override
  String get workoutPause => 'Antrenmanı duraklat';

  @override
  String get workoutResumeAction => 'Antrenmanı sürdür';

  @override
  String get workoutPaused => 'Duraklatıldı';

  @override
  String get workoutPausedBody => 'Antrenman saati ve dinlenme sayacı duruyor.';

  @override
  String get workoutResume => 'Sürdür';

  @override
  String get rtDiscardWorkoutTitle => 'Bu antrenman atılsın mı?';

  @override
  String get rtDiscardWorkoutBody => 'İçine kaydedilen her şey silinir.';

  @override
  String get rtSaveAsRoutine => 'Rutin olarak kaydet';

  @override
  String get rtRoutineSaved => 'Rutinlerine kaydedildi';

  @override
  String get rtUpdateRoutine => 'Rutini güncelle';

  @override
  String get rtUpdateRoutineBody => 'Rutinde yazandan farklı çalıştın.';

  @override
  String get rtRoutineUpdated => 'Rutin güncellendi';

  @override
  String get rtRoutineName => 'Rutin adı';

  @override
  String get rtRoutineNameHint => 'örn. Üst vücut';

  @override
  String get rtSegmentProgram => 'Program';

  @override
  String get rtSegmentRoutines => 'Rutinler';

  @override
  String get rtNoRoutinesTitle => 'Henüz rutin yok';

  @override
  String get rtNoRoutinesBody =>
      'Rutin, tekrarladığın bir antrenmandır: setleriyle birlikte egzersizler. Kendininkini kur ya da bir şablonla başla.';

  @override
  String get rtNewRoutine => 'Yeni rutin';

  @override
  String get rtEditRoutine => 'Rutini düzenle';

  @override
  String get rtRoutineEmptyBody => 'Bu rutini oluşturan egzersizleri ekle.';

  @override
  String get rtRoutinesHint =>
      'Görmek için rutine dokun · sıralamak için sürükle';

  @override
  String get rtBrowseTemplates => 'Hazır rutinler';

  @override
  String get rtStart => 'Başla';

  @override
  String get rtStartWorkout => 'Antrenmanı başlat';

  @override
  String get rtRoutineOptions => 'Rutin seçenekleri';

  @override
  String get rtNewFolder => 'Yeni klasör';

  @override
  String get rtFolderName => 'Klasör adı';

  @override
  String get rtRenameFolder => 'Klasörü yeniden adlandır';

  @override
  String get rtRenameFolderAction => 'Yeniden adlandır';

  @override
  String get rtDeleteFolder => 'Klasörü sil';

  @override
  String rtDeleteFolderTitle(String name) {
    return '$name silinsin mi?';
  }

  @override
  String get rtDeleteFolderBody =>
      'Klasör gider; rutinleri klasörsüz olarak kalır.';

  @override
  String get rtFolderOptions => 'Klasör seçenekleri';

  @override
  String get rtNotInFolder => 'Klasörde değil';

  @override
  String get rtMoveToFolder => 'Klasöre taşı';

  @override
  String get rtNoFolder => 'Klasör yok';

  @override
  String rtFolderCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count rutin',
      one: '1 rutin',
      zero: 'Boş',
    );
    return '$_temp0';
  }

  @override
  String rtCollapseFolder(String name) {
    return 'Daralt: $name';
  }

  @override
  String rtExpandFolder(String name) {
    return 'Genişlet: $name';
  }

  @override
  String get rtFoldersHint =>
      'Görmek için rutine dokun · sıralamak ya da taşımak için rutinleri ve klasörleri sürükle';

  @override
  String get rtDeleteRoutine => 'Sil';

  @override
  String rtDeleteRoutineTitle(String name) {
    return '$name silinsin mi?';
  }

  @override
  String get rtDeleteRoutineBody =>
      'Onunla yaptığın antrenmanlar geçmişinde kalır.';

  @override
  String get rtRoutineNotFound => 'Bu rutin artık yok.';

  @override
  String rtLastTrained(String date) {
    return 'Son çalışma: $date';
  }

  @override
  String get rtAddToRoutines => 'Rutinlerime ekle';

  @override
  String get rtAddToPrograms => 'Programlarıma ekle';

  @override
  String rtRoutineAdded(String name) {
    return '$name rutinlerine eklendi';
  }

  @override
  String rtProgramStarted(String name) {
    return '$name artık programın';
  }

  @override
  String rtDayCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count gün',
      one: '1 gün',
    );
    return '$_temp0';
  }

  @override
  String get rtStartEmptyWorkout => 'Boş antrenman başlat';

  @override
  String get rtTodayTitle => 'Antrenmana hazır mısın?';

  @override
  String get rtMyRoutines => 'Rutinlerim';

  @override
  String get rtAllRoutines => 'Tüm rutinler';

  @override
  String get rtWorkoutInProgress => 'Antrenman sürüyor';

  @override
  String get rtOtherWorkout => 'Başka antrenman';

  @override
  String get rtOtherWorkoutBody =>
      'Bugün başka bir şey çalış. Programın olduğu yerde kalır.';

  @override
  String get rtOpenWorkoutTitle => 'Süren bir antrenman var';

  @override
  String rtOpenWorkoutBody(String name) {
    return '$name henüz bitmedi.';
  }

  @override
  String get rtFinishAndStartNew => 'Onu bitir ve yenisini başlat';

  @override
  String get rtContinueWorkout => 'Antrenmana devam et';

  @override
  String get leaveWorkoutTitle => 'Bu antrenmandan çıkılsın mı?';

  @override
  String get leaveWorkoutBody => 'Sen bitirene ya da atana kadar sürer.';

  @override
  String get keepWorkoutRunning => 'Antrenman sürsün';

  @override
  String get workoutInProgressResume => 'Sürdür';

  @override
  String get workoutPausedBarTitle => 'Antrenman duraklatıldı';

  @override
  String get workoutPausedBarOpen => 'Aç';

  @override
  String get workoutInProgressBarHint => 'Süren antrenmanı aç';

  @override
  String rtPausedBodyPlain(String day) {
    return 'Yerin saklandı: döndüğünde sırada $day var.';
  }

  @override
  String get editProgramTitle => 'Programı düzenle';

  @override
  String get editDayTitle => 'Günü düzenle';

  @override
  String get editEdit => 'Düzenle';

  @override
  String get editClose => 'Kapat';

  @override
  String get editDone => 'Tamam';

  @override
  String get editAdd => 'Ekle';

  @override
  String get editCreate => 'Oluştur';

  @override
  String get editSaved => 'Program kaydedildi';

  @override
  String get editFewer => 'Azalt';

  @override
  String get editMore => 'Artır';

  @override
  String get editDragHandle => 'Sıralamak için sürükle';

  @override
  String get editDuplicate => 'Çoğalt';

  @override
  String editCopyName(String name) {
    return '$name (kopya)';
  }

  @override
  String get editDiscard => 'At';

  @override
  String get editDiscardTitle => 'Değişikliklerin atılsın mı?';

  @override
  String get editDiscardBody => 'Burada değiştirdiklerin kaydedilmedi.';

  @override
  String get unsavedTitle => 'Değişikliklerin kaydedilsin mi?';

  @override
  String get unsavedKeepEditing => 'Düzenlemeye devam et';

  @override
  String get editCannotSave =>
      'Bu henüz kaydedilemez. Programın ve günlerinin adlarını kontrol et.';

  @override
  String get editNameRequired => 'Bir ad ver.';

  @override
  String get editProblemProgramName => 'Programın bir adı olmalı';

  @override
  String get editProblemDayName => 'Her günün bir adı olmalı';

  @override
  String get editProblemNoDays => 'En az bir gün ekle';

  @override
  String get editDayName => 'Gün adı';

  @override
  String get editExtraSets => 'Ekstra set serbest';

  @override
  String get editDayHint =>
      'Setler için dokun · sıralamak için basılı tut ya da sürükle · kaldırmak için kaydır';

  @override
  String get editDayEmptyTitle => 'Henüz egzersiz yok';

  @override
  String get editDayEmptyBody =>
      'Bir egzersiz ekleyene kadar bu bir dinlenme günü.';

  @override
  String get editAddExercise => 'Egzersiz ekle';

  @override
  String get editExerciseOptions => 'Egzersiz seçenekleri';

  @override
  String get editSets => 'Setleri düzenle';

  @override
  String get editReplaceExercise => 'Egzersizi değiştir';

  @override
  String get editSupersetWithNext => 'Sonrakiyle süperset yap';

  @override
  String get editLeaveSuperset => 'Süpersetten çıkar';

  @override
  String get editSupersetOptions => 'Süperset seçenekleri';

  @override
  String get editSupersetAdd => 'Süpersete egzersiz ekle';

  @override
  String get editSupersetUnlink => 'Ayır';

  @override
  String get editSupersetRemove => 'Süperseti kaldır';

  @override
  String get editSupersetRemoved => 'Süperset kaldırıldı.';

  @override
  String get editSupersetHelp =>
      'Sırayla her egzersizden bir set bir turdur, ardından dinlenme gelir.';

  @override
  String get editRounds => 'Turlar';

  @override
  String get editRoundRest => 'Her turdan sonra dinlenme';

  @override
  String editRoundNumber(int number) {
    return '$number. tur';
  }

  @override
  String get editAddRound => 'Tur ekle';

  @override
  String get editRemoveRound => 'Turu kaldır';

  @override
  String editSupersetRounds(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tur',
      one: '1 tur',
    );
    return '$_temp0';
  }

  @override
  String editSupersetRest(String rest) {
    return 'her turdan sonra $rest dinlenme';
  }

  @override
  String get editRemoveExercise => 'Kaldır';

  @override
  String editExerciseRemoved(String name) {
    return '$name kaldırıldı';
  }

  @override
  String get editWarmups => 'Isınma setleri';

  @override
  String get editAllSets => 'Tüm setler';

  @override
  String get editAddSet => 'Set ekle';

  @override
  String get editRemoveSet => 'Seti kaldır';

  @override
  String get editRepsHint => 'Tekrar, örn. 8-12';

  @override
  String get editTimeHint => 'Süre, örn. 30 sn';

  @override
  String get editTextHint => 'Hedef';

  @override
  String get editRirTooltip => 'Efor hedefi (RIR)';

  @override
  String get editRirNone => 'RIR yok';

  @override
  String get editRirNoneLong => 'RIR hedefi yok';

  @override
  String get editRirFailure => 'RIR 0 · tükenişe kadar';

  @override
  String get editRestTooltip => 'Setten sonra dinlenme';

  @override
  String get editRestNone => 'Dinlenme ayarlanmadı';

  @override
  String get editIntensityHint =>
      'Son çalışma setinden sonra eklenir: drop set, yarım tekrar, myo-reps, bekletme.';

  @override
  String get editFieldTarget => 'Hedef';

  @override
  String get editPercentAdd => '1RM yüzdesi olarak yük';

  @override
  String get editPercentField => '1RM yüzdesi';

  @override
  String get editPercentHint => '75-80';

  @override
  String get editPercentMaxOf => 'Şunun 1RM’si';

  @override
  String get editPercentMaxAnother => 'Başka bir egzersiz';

  @override
  String editPercentMaxKnown(String weight) {
    return 'Son 4 ayından ≈ $weight';
  }

  @override
  String get editPercentMaxUnknown =>
      'Henüz bilinmiyor: yakın zamanda 12 ya da daha az tekrarlı set yok';

  @override
  String get editPercentMaxBodyweight =>
      'Vücut ağırlığı egzersizi: ağırlık hesaplanmaz';

  @override
  String get editFieldLoad => 'Yük';

  @override
  String get editFieldLoadHint => '-25%';

  @override
  String get editFieldRange => 'Hareket açıklığı';

  @override
  String get editFieldRangeHint => 'örn. gerilmiş yarı';

  @override
  String get editFieldSeconds => 'Saniye';

  @override
  String get editFieldPosition => 'Pozisyon';

  @override
  String get editFieldPositionHint => 'örn. gerilmiş';

  @override
  String get editFieldTechnique => 'Teknik';

  @override
  String get editFieldTechniqueHint => 'örn. rest-pause';

  @override
  String get editNotes => 'Notlar';

  @override
  String get editRestNote => 'Yazıyla dinlenme';

  @override
  String get editRestNoteHint => 'örn. 2–3 dk';

  @override
  String get editSlotNote => 'Bu egzersiz için not';

  @override
  String get editSlotNoteHint => 'Bu gün bu egzersiz için bir ipucu';

  @override
  String get editReachTitle => 'Bu değişiklik hangi haftalar için?';

  @override
  String editReachThisWeek(int week) {
    return 'Yalnızca $week. hafta';
  }

  @override
  String get editReachThisWeekHint => 'Diğer tüm haftalar olduğu gibi kalır.';

  @override
  String editReachFromThisWeek(int week) {
    return '$week. haftadan itibaren';
  }

  @override
  String editReachFromThisWeekHint(int week, int last) {
    return '$week–$last. haftalar. Önceki haftalar olduğu gibi kalır.';
  }

  @override
  String get editReachEveryWeek => 'Her hafta';

  @override
  String editReachEveryWeekHint(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count haftanın hepsi, çalıştıkların dahil.',
      one: 'Programın tamamı.',
    );
    return '$_temp0';
  }

  @override
  String get editReachCycleNote =>
      'Yeni döngü, programı burada bıraktığın haliyle hafta hafta tekrarlar.';

  @override
  String get editProgramName => 'Program adı';

  @override
  String get editProgramNameHint => 'örn. Üst / Alt';

  @override
  String get editProgramSummary => 'Özet';

  @override
  String get editProgramSummaryHint => 'Program hakkında bir iki satır';

  @override
  String get editProgramDescription => 'Açıklama';

  @override
  String get editProgramDescriptionHint => 'Nasıl uygulanır, nasıl ilerlenir';

  @override
  String get editDays => 'Günler';

  @override
  String editDaysOfWeek(int week) {
    return '$week. haftadaki haliyle günler. Dokununca egzersizler açılır.';
  }

  @override
  String get editNoDays => 'Henüz gün yok. İlkini ekle.';

  @override
  String get editAddDay => 'Gün ekle';

  @override
  String get editDayOptions => 'Gün seçenekleri';

  @override
  String get editDayExercises => 'Egzersizleri düzenle';

  @override
  String get editDayKept =>
      'Bu günde kayıtlı antrenmanlar var, bu yüzden kalır. Dinlenme günü yapmak için egzersizlerini çıkar.';

  @override
  String get editRemoveDay => 'Günü kaldır';

  @override
  String editDayRemoved(String name) {
    return '$name kaldırıldı';
  }

  @override
  String get editPickWeek => 'Başka hafta göster';

  @override
  String get editPlanByWeeks => 'Haftalarla planla';

  @override
  String get editPlanByWeeksBody =>
      'Haftadan haftaya değişen bir plan için: bloklar, deload’lar, ilerleme. Haftalar olmadan yalnızca bir rutin grubudur.';

  @override
  String get editAddWeeks => 'Haftaları ekle';

  @override
  String get editAddWeek => 'Hafta ekle';

  @override
  String get editWeeksCount => 'Haftalar';

  @override
  String get editDaysCount => 'Günler';

  @override
  String get editBlockName => 'Blok adı';

  @override
  String get editBlockNameHint => 'örn. Temel, Deload';

  @override
  String editWholeBlock(int first, int last) {
    return 'Tüm bloğu yeniden adlandır ($first–$last. haftalar)';
  }

  @override
  String get editWeekNote => 'Hafta notu';

  @override
  String get editWeekNoteHint => 'Bu haftanın konusu';

  @override
  String get editRemoveWeek => 'Haftayı kaldır';

  @override
  String get editWeekLocked =>
      'Bu döngüde çalıştığın haftalar yerini korur, böylece kayıtlar kendi haftasında kalır.';

  @override
  String editWeekDuplicated(int week, int copy) {
    return '$week. hafta, $copy. hafta olarak kopyalandı';
  }

  @override
  String editWeekRemoved(int week) {
    return '$week. hafta kaldırıldı';
  }

  @override
  String get editNoSchedule =>
      'Sabit gün yok: ne zaman çalışırsan çalış, günler sırayla gelir.';

  @override
  String get editSetSchedule => 'Haftanın günlerini planla';

  @override
  String get editRemoveSchedule => 'Takvimi kaldır';

  @override
  String editScheduleDay(String weekday) {
    return '$weekday günü ne çalışılacak';
  }

  @override
  String get editReset => 'İçe aktarılan sürüme sıfırla';

  @override
  String get editResetTitle => 'Program sıfırlansın mı?';

  @override
  String get editResetBody =>
      'Plan içe aktarıldığı haline döner. Kayıtların kalır. Sen kaydedene kadar hiçbir şey saklanmaz.';

  @override
  String get editResetConfirm => 'Sıfırla';

  @override
  String get editNewProgram => 'Yeni program';

  @override
  String get dayPlanned => 'Planlandı';

  @override
  String exerciseCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count egzersiz',
      one: '1 egzersiz',
    );
    return '$_temp0';
  }

  @override
  String aboutMinutes(int minutes) {
    return '≈ $minutes dk';
  }

  @override
  String restSeconds(int seconds) {
    return '$seconds sn';
  }

  @override
  String restMinutes(String minutes) {
    return '$minutes dk';
  }

  @override
  String durationMinutes(int minutes) {
    return '$minutes dk';
  }

  @override
  String durationHours(int hours, String minutes) {
    return '$hours sa $minutes dk';
  }

  @override
  String get warmupEmptyBar => 'boş bar';

  @override
  String get intensityLight => 'hafif';

  @override
  String get intensityModerate => 'orta';

  @override
  String get intensityHeavy => 'ağır';

  @override
  String tempoLabel(String tempo) {
    return 'tempo $tempo';
  }

  @override
  String get extraSetsAllowed => 'ekstra set serbest';

  @override
  String planRest(String rest) {
    return '$rest dinlenme';
  }

  @override
  String get viewPlan => 'Planı gör';

  @override
  String pausedSince(String date) {
    return '$date tarihinden beri';
  }

  @override
  String pausedBody(String unit, String day, int week) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'döngü',
      'other': 'hafta',
    });
    return 'Yerin saklandı: döndüğünde sırada $week. $_temp0, $day var.';
  }

  @override
  String pausedBodyDone(String unit) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'dönem',
      'other': 'döngü',
    });
    return 'Bu $_temp0 bitti. Sonrakini başlatmak için programı sürdür.';
  }

  @override
  String get resumeProgram => 'Programı sürdür';

  @override
  String cycleLabel(String unit, int cycle) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'dönem',
      'other': 'döngü',
    });
    return '$cycle. $_temp0';
  }

  @override
  String cycleDoneSummary(String unit, int done, int total) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'dönemi',
      'other': 'döngüyü',
    });
    return '$total antrenmandan $done tanesi yapıldı. Programı yeniden uygulamak için sonraki $_temp0 başlat; bu, geçmişinde kalır.';
  }

  @override
  String startCycle(String unit, int cycle) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'dönemi',
      'other': 'döngüyü',
    });
    return '$cycle. $_temp0 başlat';
  }

  @override
  String lookBack(String unit) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'Döneme',
      'other': 'Döngüye',
    });
    return '$_temp0 geri bak';
  }

  @override
  String get planOfTheDay => 'Günün planı';

  @override
  String moreExercises(int count) {
    return '+ $count tane daha';
  }

  @override
  String get thisWeek => 'Bu hafta';

  @override
  String workoutsOf(int done, int total) {
    return '$done/$total';
  }

  @override
  String dayNumber(int number) {
    return '$number. gün';
  }

  @override
  String weekNote(String unit, int week) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'döngü',
      'other': 'hafta',
    });
    return '$week. $_temp0 notu';
  }

  @override
  String get lastWorkout => 'Son antrenman';

  @override
  String get dayToday => 'bugün';

  @override
  String get dayYesterday => 'dün';

  @override
  String daysAgo(int days) {
    return '$days gün önce';
  }

  @override
  String programAdded(String program) {
    return '$program programlarına eklendi';
  }

  @override
  String get obSkipSetup => 'Kurulumu atla';

  @override
  String get obSkip => 'Atla';

  @override
  String get obBack => 'Geri';

  @override
  String get obContinue => 'Devam';

  @override
  String obProgress(int step, int total) {
    return '$step. adım / $total';
  }

  @override
  String get obWelcomeTitle => 'Sore Today’e hoş geldin';

  @override
  String get obWelcomeBody =>
      'Antrenmanının tamamı tek yerde. Yapabileceklerin:';

  @override
  String get obWelcomeProgram => 'Bir program izle';

  @override
  String get obWelcomeProgramHint =>
      'Hafta hafta; setler, tekrarlar ve efor senin için planlı.';

  @override
  String get obWelcomeRoutines => 'Kendi rutinlerini kur';

  @override
  String get obWelcomeRoutinesHint =>
      'Sevdiğin antrenmanları kaydet, tek dokunuşla başlat.';

  @override
  String get obWelcomeSmart => 'Akıllı antrenman al';

  @override
  String get obWelcomeSmartHint =>
      'Bulunduğun salona ve dinlenmiş kaslarına göre hazırlanır.';

  @override
  String get obWelcomeProgress => 'İlerlemeni izle';

  @override
  String get obWelcomeProgressHint =>
      'Her set, her rekor ve nasıl güçlendiğin.';

  @override
  String get obWelcomeStart => 'Hadi kuralım';

  @override
  String get obWelcomeTime =>
      'Yaklaşık bir dakika sürer. Her şeyi sonra değiştirebilirsin.';

  @override
  String get obGoalTitle => 'Ana hedefin ne?';

  @override
  String get obGoalHint =>
      'Doğru programları ve antrenmanları önermemize yardımcı olur.';

  @override
  String get obGoalLoseFat => 'Yağ yakmak';

  @override
  String get obGoalLoseFatHint => 'Düzenli çalış, yağ yakarken kuvvetini koru.';

  @override
  String get obGoalGeneral => 'Genel form';

  @override
  String get obGoalGeneralHint =>
      'Formda hisset, iyi hareket et, sağlıklı kal.';

  @override
  String get obGoalMuscle => 'Kas yapmak';

  @override
  String get obGoalMuscleHint => 'Yeterli antrenman hacmiyle kaslarını büyüt.';

  @override
  String get obGoalStrength => 'Güçlenmek';

  @override
  String get obGoalStrengthHint => 'Büyük hareketlerde daha ağır kaldır.';

  @override
  String get obExpTitle => 'Ne zamandır ağırlık çalışıyorsun?';

  @override
  String get obExpHint => 'Öneriler doğru seviyeden başlasın diye.';

  @override
  String get obExpBeginner => 'Yeniyim';

  @override
  String get obExpBeginnerHint => 'Bir yıldan az ya da bugün başlıyorum.';

  @override
  String get obExpIntermediate => 'Bir süredir';

  @override
  String get obExpIntermediateHint => 'Bir ila üç yıl düzenli antrenman.';

  @override
  String get obExpAdvanced => 'Uzun yıllardır';

  @override
  String get obExpAdvancedHint => 'Üç yıldan fazla; ağırlıklarını biliyorsun.';

  @override
  String get obDaysTitle => 'Haftada kaç gün çalışabilirsin?';

  @override
  String get obDaysHint =>
      'Gerçekçi ol: düzenli gelmek kusursuz plandan iyidir.';

  @override
  String obDaysCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'haftada $count gün',
      one: 'haftada 1 gün',
    );
    return '$_temp0';
  }

  @override
  String get obDays2Hint => 'Haftada iki kez tüm vücut';

  @override
  String get obDays3Hint => 'Klasik bir başlangıç';

  @override
  String get obDays4Hint => 'Üst ve alt vücut, ikişer kez';

  @override
  String get obDays5Hint => 'Her kasa daha çok zaman';

  @override
  String get obDays6Hint => 'Çok kararlı olanlar için';

  @override
  String get obPlaceTitle => 'Nerede çalışıyorsun?';

  @override
  String get obPlaceHint =>
      'Salonunu kuralım ki yalnızca orada yapabileceğin egzersizleri gör.';

  @override
  String get obPlaceCommercial => 'Spor salonu';

  @override
  String get obPlaceCommercialHint =>
      'Barbell’ler, makineler, kablolar ve dambıllar.';

  @override
  String get obPlaceHome => 'Ev salonu';

  @override
  String get obPlaceHomeHint => 'Dambıllar, sehpa, bantlar ve barfiks barı.';

  @override
  String get obPlaceHotel => 'Otel ya da seyahat';

  @override
  String get obPlaceHotelHint => 'Dambıllı ve sehpalı küçük bir salon.';

  @override
  String get obPlaceBodyweight => 'Yalnızca vücut ağırlığı';

  @override
  String get obPlaceBodyweightHint => 'Hiç ekipman yok.';

  @override
  String get obPlaceFooter =>
      'Ekipmanı istediğin zaman Ayarlar → Salonlar bölümünden değiştirebilirsin.';

  @override
  String get obGymNameCommercial => 'Salonum';

  @override
  String get obGymNameHome => 'Ev salonu';

  @override
  String get obGymNameHotel => 'Otel salonu';

  @override
  String get obGymNameBodyweight => 'Vücut ağırlığı';

  @override
  String get obHistoryTitle => 'Geçmişini getir';

  @override
  String get obHistoryHint =>
      'Başka bir uygulamadan mı geliyorsun? Antrenmanlarını da getir, rekorların ve ilerlemen devam etsin.';

  @override
  String get srcHevyHow =>
      'Hevy’de Profile → Settings → Export & Import Data → Export Workouts yolunu izle ve CSV dosyasını Dosyalar’a kaydet.';

  @override
  String get srcStrongHow =>
      'Strong’da Profile → Settings → Export Strong Data yolunu izle ve CSV dosyasını Dosyalar’a kaydet.';

  @override
  String get srcFitNotesHow =>
      'FitNotes’ta Settings → Spreadsheet Export yolunu izle, antrenmanlarını CSV olarak dışa aktar ve dosyayı Dosyalar’a kaydet.';

  @override
  String get srcFitbodHow =>
      'Fitbod’da Settings → Export Workout Data yolunu izle ve CSV dosyasını Dosyalar’a kaydet.';

  @override
  String get srcSoreToday => 'SoreToday (eski uygulama)';

  @override
  String get srcSoreTodayHow =>
      'Eski SoreToday uygulamasında Settings → Export progress yolunu izle ve dosyayı kaydet. Programını, kayıtlarını ve notlarını getirir.';

  @override
  String get srcSoreTodayCsvHow =>
      'Sore Today’de Ayarlar → CSV dışa aktar yolunu izle ve dosyayı kaydet. workouts.csv dosyasını seç (.zip olarak geldiyse önce aç).';

  @override
  String get srcChooseFile => 'Dışa aktarılan dosyayı seç';

  @override
  String get srcFresh => 'Sıfırdan başlıyorum';

  @override
  String get srcFreshHint =>
      'Getirecek bir şey yok. Kayıtların ilk antrenmanınla başlar.';

  @override
  String srcImportedTitle(String app) {
    return '$app içe aktarıldı';
  }

  @override
  String srcImportedWorkouts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count antrenman',
      one: '1 antrenman',
    );
    return '$_temp0';
  }

  @override
  String srcImportedExercises(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count yeni egzersiz',
      one: '1 yeni egzersiz',
    );
    return '$_temp0';
  }

  @override
  String srcImportedSets(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count set',
      one: '1 set',
    );
    return '$_temp0';
  }

  @override
  String get srcScreenTitle => 'Başka uygulamadan içe aktar';

  @override
  String get srcScreenHint =>
      'Antrenmanlarının bulunduğu uygulamayı seç. Gelenleri kontrol edene kadar hiçbir şey kaydedilmez.';

  @override
  String get obStartTitle => 'Nasıl başlamak istersin?';

  @override
  String get obStartHint =>
      'Birini seç. Diğerleri Bugün ekranında bir dokunuş uzakta.';

  @override
  String get obStartProgram => 'Hazır bir program izle';

  @override
  String get obStartProgramHint =>
      'Kanıtlanmış bir plan seç, uygulama her gün ne yapacağını söylesin.';

  @override
  String get obStartSmart => 'Akıllı antrenman al';

  @override
  String get obStartSmartHint =>
      'Salonuna, hedefine ve toparlanmana göre her gün yeni bir antrenman.';

  @override
  String get obStartRoutine => 'Kendi rutinimi kurayım';

  @override
  String get obStartRoutineHint => 'Egzersizlerini seç ve rutin olarak kaydet.';

  @override
  String get obStartWorkout => 'Hemen antrenmana başla';

  @override
  String get obStartWorkoutHint => 'Boş başla, ilerledikçe egzersiz ekle.';

  @override
  String get todayMorning => 'Günaydın';

  @override
  String get todayAfternoon => 'İyi günler';

  @override
  String get todayEvening => 'İyi akşamlar';

  @override
  String get todayStatusNew => 'İlk antrenmanını yapalım.';

  @override
  String get todayStatusDone => 'Bugün iyi iş çıkardın. İyi dinlen.';

  @override
  String get todayStartTitle => 'Antrenman başlat';

  @override
  String get todayStartBody =>
      'Boş başla ve ilerledikçe egzersiz ekle ya da aşağıdaki rutinlerinden birini başlat.';

  @override
  String get gsTitle => 'İlk adımlar';

  @override
  String gsProgress(int done, int total) {
    return '$done/$total tamamlandı';
  }

  @override
  String get gsHide => 'Gizle';

  @override
  String get gsGym => 'Salonunu kur';

  @override
  String get gsGymHint => 'Yalnızca orada yapabileceğin egzersizleri gör.';

  @override
  String get gsPlan => 'Program seç ya da rutin oluştur';

  @override
  String get gsPlanHint => 'Tek dokunuşla başlayacak bir planın olsun.';

  @override
  String get gsImport => 'Geçmişini içe aktar';

  @override
  String get gsImportHint =>
      'Hevy, Strong, FitNotes, Fitbod ya da SoreToday’den.';

  @override
  String get gsWorkout => 'İlk antrenmanını kaydet';

  @override
  String get gsWorkoutHint => 'Şimdi başlat; ilerledikçe egzersiz ekle.';

  @override
  String get gsDone => 'Tamam';

  @override
  String get rtEmptyTitle => 'Rutin nedir?';

  @override
  String get rtEmptyBody =>
      'Kaydettiğin bir antrenman: egzersizlerin ve setlerin, tek dokunuşla başlamaya hazır.';

  @override
  String get rtCreateRoutine => 'Rutin oluştur';

  @override
  String get settingsSetupAgain => 'Kurulumu yeniden çalıştır';

  @override
  String get settingsSetupAgainHint =>
      'İlk açılıştaki gibi hedef, salon ve geçmiş.';

  @override
  String get dayNotFound => 'Bu gün programda yok.';

  @override
  String get restDayBody =>
      'Dinlenme günü. Çalışacak bir şey yok; toparlanma planın parçası.';

  @override
  String finishedOn(String date) {
    return 'Bitiş: $date';
  }

  @override
  String startedOn(String date) {
    return 'Başlangıç: $date';
  }

  @override
  String setsLoggedTotal(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count set kaydedildi',
      one: '1 set kaydedildi',
    );
    return '$_temp0';
  }

  @override
  String get viewInHistory => 'geçmişte gör';

  @override
  String setsLogged(int logged, int planned) {
    return '$logged/$planned set';
  }

  @override
  String supersetLabel(String group) {
    return 'Süperset $group';
  }

  @override
  String get workingSets => 'Çalışma setleri';

  @override
  String get intensitySets => 'Yoğunluk setleri';

  @override
  String get trainThisNext => 'Sırada bu günü çalış';

  @override
  String get resumeToTrainTitle => 'Program duraklatıldı';

  @override
  String get resumeToTrainBody => 'Bu antrenmanı başlatmak programı sürdürür.';

  @override
  String get resumeAndStart => 'Sürdür ve başlat';

  @override
  String get actionCancel => 'Vazgeç';

  @override
  String get aboutProgram => 'Program hakkında';

  @override
  String get aboutRoutines => 'Rutinler hakkında';

  @override
  String programVersion(String version) {
    return 'v$version';
  }

  @override
  String cycleProgress(String unit) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'Dönem',
      'other': 'Döngü',
    });
    return '$_temp0 ilerlemesi';
  }

  @override
  String get intensityTechniques => 'Yoğunluk teknikleri';

  @override
  String get weeklySchedule => 'Haftalık takvim';

  @override
  String weeksTitle(String unit) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'Döngüler',
      'other': 'Haftalar',
    });
    return '$_temp0';
  }

  @override
  String get currentWeek => 'Şu anki';

  @override
  String get manageProgram => 'Programı yönet';

  @override
  String get pauseProgram => 'Programı duraklat';

  @override
  String get pauseProgramHint =>
      'Ara vermek ya da program dışında çalışmak için. Yerin saklanır.';

  @override
  String get resumeProgramHint => 'Duraklattığın yerden devam et.';

  @override
  String startCycleHint(String unit) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'döngüden',
      'other': 'haftadan',
    });
    String _temp1 = intl.Intl.selectLogic(unit, {
      'cycle': 'dönem',
      'other': 'döngü',
    });
    return 'Programı 1. $_temp0 yeniden başlatır. Bu $_temp1 geçmişinde kalır.';
  }

  @override
  String restartCycle(String unit, int cycle) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'dönemi',
      'other': 'döngüyü',
    });
    return '$cycle. $_temp0 yeniden başlat';
  }

  @override
  String restartCycleHint(String unit, int count) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'dönemdeki',
      'other': 'döngüdeki',
    });
    String _temp1 = intl.Intl.selectLogic(unit, {
      'cycle': 'dönemdeki',
      'other': 'döngüdeki',
    });
    String _temp2 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Bu $_temp0 $count antrenmanı siler ve baştan başlatır.',
      one: 'Bu $_temp1 1 antrenmanı siler ve baştan başlatır.',
    );
    return '$_temp2';
  }

  @override
  String restartCycleNothing(String unit) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'dönemde',
      'other': 'döngüde',
    });
    return 'Bu $_temp0 henüz kayıt yok.';
  }

  @override
  String get programLibrary => 'Programlar';

  @override
  String get programLibraryHint =>
      'Başka programa geç ya da bir program içe aktar.';

  @override
  String nextCycleTitle(String unit, int cycle) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'dönem',
      'other': 'döngü',
    });
    return '$cycle. $_temp0 başlatılsın mı?';
  }

  @override
  String nextCycleBody(String unit, int cycle) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'döngüden',
      'other': 'haftadan',
    });
    String _temp1 = intl.Intl.selectLogic(unit, {
      'cycle': 'dönemde',
      'other': 'döngüde',
    });
    return 'Program 1. $_temp0 yeniden başlar. $cycle. $_temp1 kaydettiğin her şey geçmişinde kalır.';
  }

  @override
  String get nextCycleConfirm => 'Başla';

  @override
  String restartCycleTitle(String unit, int cycle) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'dönem',
      'other': 'döngü',
    });
    return '$cycle. $_temp0 yeniden başlatılsın mı?';
  }

  @override
  String restartCycleBody(String unit, int count) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'dönemdeki',
      'other': 'döngüdeki',
    });
    String _temp1 = intl.Intl.selectLogic(unit, {
      'cycle': 'dönemdeki',
      'other': 'döngüdeki',
    });
    String _temp2 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Bu $_temp0 $count antrenmanın hepsi, içlerine kaydedilen tüm setlerle silinir.',
      one: 'Bu $_temp1 1 antrenman, içine kaydedilen tüm setlerle silinir.',
    );
    String _temp3 = intl.Intl.selectLogic(unit, {
      'cycle': 'dönemler',
      'other': 'döngüler',
    });
    return '$_temp2 Diğer $_temp3 ve notların kalır. Bu geri alınamaz.';
  }

  @override
  String get restartCycleConfirm => 'Sil ve yeniden başlat';

  @override
  String get noProgramTitle => 'Henüz program yok';

  @override
  String get noProgramBody =>
      'Program, antrenmanını hafta hafta planlar: hangi günler, hangi egzersizler, kaç set ve ne kadar zor. Hazır bir tane seç, uygulama her gün ne yapacağını söylesin.';

  @override
  String get noProgramBrowse => 'Programlara göz at';

  @override
  String get importProgram => 'Dosyadan içe aktar';

  @override
  String get libraryEmpty =>
      'Bu cihazda henüz program yok. Bir program dosyası ya da SoreToday dışa aktarması içe aktar.';

  @override
  String get importNotAProgram =>
      'Bu dosya ne bir program ne de bir SoreToday dışa aktarması.';

  @override
  String get programActive => 'Etkin';

  @override
  String get programOptions => 'Program seçenekleri';

  @override
  String get useProgram => 'Bu programı kullan';

  @override
  String get deleteProgram => 'Programı sil';

  @override
  String switchProgramTitle(String program) {
    return '$program programına geçilsin mi?';
  }

  @override
  String switchProgramBody(String current) {
    return '$current döngüsünü ve kayıtlarını korur, yani istediğin zaman geri dönebilirsin.';
  }

  @override
  String get switchProgramBodyFirst => 'İzlediğin program bu olur.';

  @override
  String get switchProgramConfirm => 'Geç';

  @override
  String deleteProgramTitle(String program) {
    return '$program silinsin mi?';
  }

  @override
  String get deleteProgramBody => 'Program bu cihazdan kaldırılır.';

  @override
  String deleteProgramBodyLogged(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Onda yaptığın $count antrenman',
      one: 'Onda yaptığın 1 antrenman',
    );
    return 'Program ve planında yaptığın değişiklikler kaldırılır. $_temp0 geçmişinde kalır.';
  }

  @override
  String get deleteProgramConfirm => 'Sil';

  @override
  String weekCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count hafta',
      one: '1 hafta',
    );
    return '$_temp0';
  }

  @override
  String cycleCount(int count, int days) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count döngü',
      one: '1 döngü',
    );
    return '$days günlük $_temp0';
  }

  @override
  String trainingDayCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count antrenman günü',
      one: '1 antrenman günü',
    );
    return '$_temp0';
  }

  @override
  String trainingDayRange(int fewest, int most) {
    return '$fewest–$most antrenman günü';
  }

  @override
  String workoutCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count antrenman',
      one: '1 antrenman',
    );
    return '$_temp0';
  }

  @override
  String runPosition(int cycle, int week, int weeks) {
    return '$cycle. döngü · $week. hafta / $weeks';
  }

  @override
  String weekTitle(int week) {
    return '$week. hafta';
  }

  @override
  String get programPaused => 'Program duraklatıldı';

  @override
  String get restDay => 'Dinlenme günü';

  @override
  String get startWorkout => 'Antrenmanı başlat';

  @override
  String get continueWorkout => 'Antrenmana devam et';

  @override
  String get openWorkout => 'Antrenmanı aç';

  @override
  String get upNext => 'Sıradaki';

  @override
  String get dayDone => 'Yapıldı';

  @override
  String get dayInProgress => 'Sürüyor';

  @override
  String cycleDoneTitle(String unit) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'Dönem',
      'other': 'Döngü',
    });
    return '$_temp0 bitti';
  }

  @override
  String get importing => 'İçe aktarılıyor…';

  @override
  String get importNotAnExport =>
      'Bu dosya bir SoreToday dışa aktarması değil.';

  @override
  String get importFailed => 'İçe aktarma tamamlanmadı. Hiçbir şey değişmedi.';

  @override
  String importDone(String program, int workouts, int sets, int notes) {
    return '$program içe aktarıldı: $workouts antrenman, $sets set, $notes not';
  }

  @override
  String get loadFailed => 'Verilerin yüklenirken bir şeyler ters gitti.';

  @override
  String get retry => 'Yeniden dene';

  @override
  String get plateChangeSettings => 'Barları ve plakaları değiştir';

  @override
  String get settingsDataResultRoutines => 'Rutinler';

  @override
  String get settingsDataResultGyms => 'Salonlar';

  @override
  String warmupCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ısınma',
      one: '1 ısınma',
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
      other: '$count set',
      one: '1 set',
    );
    return '$_temp0';
  }

  @override
  String rirTarget(String rir) {
    return 'RIR $rir';
  }

  @override
  String get setTypeWarmup => 'Isınma';

  @override
  String get setTypeDrop => 'Drop set';

  @override
  String get setTypePartial => 'Yarım tekrar';

  @override
  String get setTypeHold => 'Bekletme';

  @override
  String get setTypeMyoRep => 'Myo-reps';

  @override
  String get setTypeExtension => 'Uzatma';

  @override
  String ruleTipUp(String step, int reps) {
    return '+$step: tüm setler $reps yaptı';
  }

  @override
  String ruleTipDoubleUp(String step, int reps) {
    return '+$step: son set $reps tekrar';
  }

  @override
  String get ruleTipClimb => 'aynı ağırlık, bir tekrar fazla';

  @override
  String ruleTipHold(int misses, int limit) {
    return 'eksik tekrar, yeniden ($misses/$limit)';
  }

  @override
  String ruleTipReset(int misses) {
    String _temp0 = intl.Intl.pluralLogic(
      misses,
      locale: localeName,
      other: 'üst üste $misses eksik',
      one: 'eksik tekrar',
    );
    return 'sıfırlama −%10: $_temp0';
  }

  @override
  String ruleTipRepsUp(int reps) {
    return '+1 tekrar: tüm setler $reps yaptı';
  }

  @override
  String ruleTipRepsHold(int reps) {
    return 'yeniden, her set $reps olana kadar';
  }

  @override
  String ruleTipTimeUp(int seconds) {
    return '+$seconds sn: her set tamamlandı';
  }

  @override
  String get ruleTipTimeHold => 'bir set kısa kaldı, yeniden';

  @override
  String ruleTipTimeReset(int misses) {
    return 'sıfırlama −%10: üst üste $misses kısa';
  }

  @override
  String ruleRepsTarget(int reps) {
    return '$reps tekrar';
  }

  @override
  String get ruleLabel => 'İlerleme';

  @override
  String get ruleSheetTitle => 'İlerleme kuralı';

  @override
  String get ruleRoutineHint =>
      'Buradaki her egzersiz için; bir egzersiz kendi kuralını izleyebilir.';

  @override
  String get ruleNone => 'Klasik ipuçları';

  @override
  String get ruleNoneHelp =>
      'Her sette ipucu: SoreToday’deki gibi en iyi setlerinden sonraki ağırlık ve tekrar.';

  @override
  String get ruleLinear => 'Doğrusal';

  @override
  String get ruleLinearHelp =>
      'Tüm setler hedefi tutturursa bir dahaki sefere bir adım daha ağır.';

  @override
  String get ruleDouble => 'Çift ilerleme';

  @override
  String get ruleDoubleHelp =>
      'Tekrar aralığını tırman, sonra ağırlık ekle ve en alttan başla.';

  @override
  String get ruleGreyskull => 'Greyskull LP';

  @override
  String get ruleGreyskullHelp =>
      'Son set sonuna kadar; 10+ tekrar çift adım, eksik kalırsa −%10.';

  @override
  String get ruleTime => 'Süre ekle';

  @override
  String get ruleTimeHelp =>
      'Her set tam süre tutulursa bir dahaki sefere 5 sn daha uzun.';

  @override
  String ruleInheritRoutine(String rule) {
    return 'Rutindeki gibi: $rule';
  }

  @override
  String ruleInheritDay(String rule) {
    return 'Gündeki gibi: $rule';
  }

  @override
  String get ruleInheritHelp => 'Tüm egzersizler için ayarlanan kuralı izler.';

  @override
  String get ormTitle => 'Tahmini 1RM';

  @override
  String ormFrom(String weight, int reps, String date) {
    return '$weight × $reps setinden · $date';
  }

  @override
  String get ormNone => 'Henüz 12 ya da daha az tekrarlı set yok.';

  @override
  String get ormCap => '12 tekrarın üstünde tahmin yok.';

  @override
  String get ormCalculator => 'Hesaplayıcı';

  @override
  String ormWeight(String unit) {
    return 'Kilo ($unit)';
  }

  @override
  String get ormReps => 'Tekrar';

  @override
  String ormResult(String weight) {
    return '1RM ≈ $weight';
  }

  @override
  String get ormTable => '1–12 tekrar için ağırlıklar';

  @override
  String ormRepsShort(int reps) {
    return '$reps×';
  }

  @override
  String get tipApply => 'Bu öneriyi kullan';

  @override
  String tipWarmup(int percent) {
    return 'çalışma ağırlığının yüzdesi: %$percent';
  }

  @override
  String get tipWarmupHistory => 'geçen seferki ısınman';

  @override
  String get tipWarmupHistoryScaled => 'ısınman, bugüne göre ayarlı';

  @override
  String get tipWarmupAdjusted => 'ısınmanı izler';

  @override
  String get tipHistoryIncrease => 'geçen sefer en üst tekrar';

  @override
  String get tipHistoryDecrease => 'geçen sefer aralığın altında';

  @override
  String tipAimHigher(int reps) {
    String _temp0 = intl.Intl.pluralLogic(
      reps,
      locale: localeName,
      other: '$reps tekrardan fazla',
      one: '1 tekrardan fazla',
    );
    return '$_temp0';
  }

  @override
  String get tipSynced => 'her sette aynı';

  @override
  String get tipSessionIncrease => 'son set hafifti';

  @override
  String get tipSessionTopHit => 'son set üst sınıra ulaştı';

  @override
  String get tipSessionCarry => 'son setinle aynı';

  @override
  String get tipSessionDecrease => 'son set eksik kaldı';

  @override
  String get tipWarmupIncrease => 'bugün ısınmalar güçlü';

  @override
  String get tipWarmupDecrease => 'bugün ısınmalar daha hafif';

  @override
  String get tipWarmupBased => 'bugünkü ısınmalara göre';

  @override
  String tipDeload(int percent) {
    return 'deload, normalin %$percent kadarı';
  }

  @override
  String get tipReadinessHold => 'Hazırlık için korundu';

  @override
  String get tipReadinessLighter => 'bugün daha hafif';

  @override
  String tipPercent(String percent, String max) {
    return '$max maksimumunun %$percent kadarı';
  }

  @override
  String percentShare(String percent) {
    return '%$percent';
  }

  @override
  String percentOfMax(String percent) {
    return '%$percent 1RM';
  }

  @override
  String percentOfExercise(String percent, String exercise) {
    return '%$percent · $exercise';
  }

  @override
  String get tipAfterBreak => 'aradan sonra dönüş';

  @override
  String tipDerived(int percent) {
    return 'çalışma setinin %$percent kadarı';
  }

  @override
  String get tipDerivedSame => 'çalışma setiyle aynı';

  @override
  String tipDeloadBanner(String rir) {
    return 'Deload · RIR $rir ya da fazlası. Bugün hafif git.';
  }

  @override
  String tipBreakBanner(int days) {
    return 'Son antrenmanından bu yana $days gün geçti. Henüz ağırlık ekleme.';
  }

  @override
  String get tipReferenceUse => 'Yeni referans yap';

  @override
  String get tipReferenceUndo => 'Yeni referans · Geri al';

  @override
  String get tipReferenceTitle => 'Bugün yeni referans olsun mu?';

  @override
  String tipReferenceBody(String exercise) {
    return '$exercise için ipuçları bugünkü antrenmandan itibaren sayılır. Eski sonuçların geçmişte kalır.';
  }

  @override
  String get tipReferenceConfirm => 'Kullan';

  @override
  String get weeklyProgressTitle => 'Geçen haftaya göre';

  @override
  String weeklyProgressBody(
    int previousWeek,
    String previousWeight,
    int week,
    String weight,
    String change,
  ) {
    return 'Son çalışma seti, aynı gün:\n$previousWeek. hafta: $previousWeight\n$week. hafta: $weight\nFark: $change';
  }

  @override
  String get refTitle => 'İlerleme referansı';

  @override
  String get refAll =>
      'İpuçlarında ve boş setlerdeki değerlerde tüm antrenmanların sayılır.';

  @override
  String refFrom(String date) {
    return '$date tarihli antrenmandan itibaren sayılır. Daha eski antrenmanlar ipuçlarına ve boş setlerdeki değerlere katılmaz; geçmişte kalır.';
  }

  @override
  String get refClear => 'Hepsini say';

  @override
  String get refMove => 'Taşı';

  @override
  String get refChoose => 'Antrenman seç';

  @override
  String get refPickTitle => 'Hangi antrenmandan itibaren sayılsın?';

  @override
  String get refPickHint =>
      'Bu antrenman ve sonrakiler sayılır; öncekiler yok sayılır.';

  @override
  String get plateButton => 'Plakalar';

  @override
  String get plateTitle => 'Plakalar';

  @override
  String get plateEzBar => 'EZ bar';

  @override
  String get plateSmithBar => 'Smith machine barı';

  @override
  String get plateTrapBar => 'Trap bar';

  @override
  String get plateNoBar => 'Bar yok';

  @override
  String plateSum(String bar, String side) {
    return '$bar + her tarafa $side';
  }

  @override
  String get platePerSide => 'Her taraf';

  @override
  String get platePerSideDumbbell => 'Dambılın her tarafı';

  @override
  String get plateNone => 'Plaka yok, yalnızca bar.';

  @override
  String plateCount(int count, String plate) {
    return '$count × $plate';
  }

  @override
  String plateNotExact(String weight) {
    return '$weight plakalarınla kurulamıyor.';
  }

  @override
  String plateUnderBar(String weight) {
    return '$weight boş bardan daha hafif.';
  }

  @override
  String plateUse(String weight) {
    return '$weight kullan';
  }

  @override
  String workoutProgress(int done, int total) {
    return '$done/$total set';
  }

  @override
  String get workoutMenu => 'Antrenman işlemleri';

  @override
  String get workoutEmpty => 'Bu antrenman için plan yok.';

  @override
  String get workoutGone => 'Bu antrenman artık yok.';

  @override
  String get resetWorkout => 'Antrenmanı sıfırla';

  @override
  String get resetWorkoutTitle => 'Bu antrenman baştan başlasın mı?';

  @override
  String get resetWorkoutBody =>
      'İçinde kaydedilen, atlanan ya da değiştirilen her şey kaldırılır.';

  @override
  String get summaryTitle => 'Özet';

  @override
  String get summaryDuration => 'Süre';

  @override
  String get summaryVolume => 'Hacim';

  @override
  String get summaryExercises => 'Egzersizler';

  @override
  String get summarySets => 'Setler';

  @override
  String summaryRecords(String names) {
    return 'Yeni rekor: $names';
  }

  @override
  String get sheetCancel => 'Vazgeç';

  @override
  String get sheetSave => 'Kaydet';

  @override
  String get sheetDone => 'Tamam';

  @override
  String setsDone(int done, int total) {
    return '$done/$total';
  }

  @override
  String get badgeAlternative => 'Yedek';

  @override
  String badgeSuperset(int position, int total) {
    return 'SS $position/$total';
  }

  @override
  String get badgeSkipped => 'Atlandı';

  @override
  String get badgeCompleted => 'Tamamlandı';

  @override
  String get supersetGroupLabel => 'Süperset';

  @override
  String supersetWithRest(String rest) {
    return 'Süperset · turdan sonra $rest dinlenme';
  }

  @override
  String get exerciseMenu => 'Egzersiz işlemleri';

  @override
  String get actionSwap => 'Değiştir';

  @override
  String get actionEquipmentTaken => 'Ekipman dolu';

  @override
  String takenTitle(String equipment) {
    return '$equipment dolu';
  }

  @override
  String takenSetsToDo(String name, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$name · $count set kaldı',
      one: '$name · 1 set kaldı',
    );
    return '$_temp0';
  }

  @override
  String get takenLater => 'Bu antrenmanda daha sonra';

  @override
  String takenDoFirst(String name) {
    return 'Önce $name';
  }

  @override
  String takenThenBack(String name) {
    return 'Sonra $name ile devam';
  }

  @override
  String get takenInstead => 'Şimdi başka bir şey';

  @override
  String takenLastTime(String set) {
    return 'geçen sefer $set';
  }

  @override
  String get takenNotDone => 'henüz yapılmadı';

  @override
  String get takenSwapped => 'Bu antrenman için değiştirildi';

  @override
  String takenMoved(String name, String first) {
    return 'Sıra: önce $first, sonra $name';
  }

  @override
  String get actionLogging => 'Setler nasıl kaydedilir';

  @override
  String get actionEditSets => 'Setleri düzenle';

  @override
  String get editScopeTitle => 'Bu değişiklik nerede geçerli olsun';

  @override
  String get editScopeToday => 'Yalnızca bugün';

  @override
  String get editScopeRoutine => 'Bugün ve rutin';

  @override
  String get editScopeProgram => 'Bugün ve programın sonraki antrenmanları';

  @override
  String get editScopeProgramDetail =>
      'Sonraki haftalar kendi planlı setlerini korur. Değişen RIR hedefi her haftada aynı adımla kayar; diğer değişiklikler, planı bugünküyle aynı olan haftalara uygulanır.';

  @override
  String get actionAddNote => 'Not ekle';

  @override
  String get actionVideo => 'Video';

  @override
  String get actionExerciseHistory => 'Geçmiş';

  @override
  String get actionSkip => 'Atla';

  @override
  String get skipExercise => 'Egzersizi atla';

  @override
  String get actionUnskip => 'Yine de yap';

  @override
  String get actionCompleteExercise => 'Egzersizi tamamla';

  @override
  String get actionReopenExercise => 'Egzersizi yeniden aç';

  @override
  String get actionResetExercise => 'Sıfırla';

  @override
  String get resetExerciseTitle => 'Bu egzersiz sıfırlansın mı?';

  @override
  String get resetExerciseBody =>
      'Bu antrenmanda kaydedilen setleri kaldırılır.';

  @override
  String get actionRemoveFromWorkout => 'Antrenmandan çıkar';

  @override
  String removeExerciseTitle(String name) {
    return '$name kaldırılsın mı?';
  }

  @override
  String removeExerciseBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count kayıtlı set atılır.',
      one: '1 kayıtlı set atılır.',
    );
    return '$_temp0 Egzersiz programda kalır.';
  }

  @override
  String get sectionWarmup => 'Isınma';

  @override
  String get sectionWorking => 'Çalışma setleri';

  @override
  String get addSet => 'Set ekle';

  @override
  String get removeSet => 'Seti kaldır';

  @override
  String get removeSetSwipe => 'Kaldır';

  @override
  String get duplicateSetSwipe => 'Çoğalt';

  @override
  String get setRemoved => 'Set kaldırıldı';

  @override
  String get nextExercise => 'Sonraki egzersiz';

  @override
  String startRest(String time) {
    return 'Dinlenme $time';
  }

  @override
  String restTaken(String time) {
    return '$time dinlendin';
  }

  @override
  String secondsShort(int seconds) {
    return '$seconds sn';
  }

  @override
  String minutesShort(int minutes) {
    return '$minutes dk';
  }

  @override
  String minutesClock(String time) {
    return '$time dk';
  }

  @override
  String hoursMinutesShort(int hours, String minutes) {
    return '$hours sa $minutes dk';
  }

  @override
  String weightChangeHint(String change) {
    return '$change ağırlık';
  }

  @override
  String holdSecondsIn(int seconds, String position) {
    return '$seconds sn bekletme, $position';
  }

  @override
  String tempoHint(String tempo) {
    return 'tempo $tempo';
  }

  @override
  String get effortLight => 'hafif';

  @override
  String get effortModerate => 'orta';

  @override
  String get effortHeavy => 'ağır';

  @override
  String get romPartialStretched => 'gerilmede yarım tekrar';

  @override
  String get romPartialShortened => 'sıkışmada yarım tekrar';

  @override
  String get romFull => 'tam açıklık';

  @override
  String get positionStretched => 'gerilmiş';

  @override
  String get positionContracted => 'kasılmış';

  @override
  String get notesPill => 'Notlar';

  @override
  String notesCount(int count) {
    return 'Notlar · $count';
  }

  @override
  String get notesTitle => 'Notlar';

  @override
  String get notesEmpty => 'Bu egzersizde henüz not yok.';

  @override
  String notePosition(int cycle, int week) {
    return '$cycle. döngü, $week. hafta';
  }

  @override
  String get noteEdited => 'düzenlendi';

  @override
  String get editNote => 'Notu düzenle';

  @override
  String get deleteNote => 'Notu sil';

  @override
  String get deleteNoteTitle => 'Bu not silinsin mi?';

  @override
  String get deleteNoteBody => 'Geri getirilemez.';

  @override
  String get noteHint => 'Nasıl geçti, hatırlanacak bir makine ayarı…';

  @override
  String get alternativesPill => 'Alternatifler';

  @override
  String get alternativesTitle => 'Egzersizi değiştir';

  @override
  String alternativesFor(String name) {
    return 'Yerine geçtiği: $name';
  }

  @override
  String get alternativeCurrent => 'Şimdi';

  @override
  String get alternativeOriginal => 'Program';

  @override
  String get alternativesEmpty => 'Planda bu egzersiz için alternatif yok.';

  @override
  String get swapThisWorkout => 'Bu antrenman';

  @override
  String get swapFromNowOn => 'Bundan sonra';

  @override
  String get customExercise => 'Özel egzersiz';

  @override
  String get inputWeight => 'Ağırlık';

  @override
  String get restKindSet => 'Dinlenme';

  @override
  String get restKindWarmup => 'Isınma dinlenmesi';

  @override
  String get restAlertsTitle => 'Dinlenme sayacı bildirimleri';

  @override
  String get restAlertsBody =>
      'Uygulama arka planda olsa bile dinlenmen bitince bildirim al.';

  @override
  String get restAlertsLater => 'Şimdi değil';

  @override
  String get restAlertsAllow => 'Aç';

  @override
  String get restKindSuperset => 'Süperset dinlenmesi';

  @override
  String get restShorter => '−15 sn';

  @override
  String get restLonger => '+15 sn';

  @override
  String get restSkip => 'Atla';

  @override
  String get restMinimise => 'Sayacı küçült';

  @override
  String get restExpand => 'Sayacı göster';

  @override
  String get restOverTitle => 'Dinlenme bitti';

  @override
  String get restRunningTitle => 'Dinleniyor';

  @override
  String get restRunningBody => 'Dinlenme bitince sayaç öter.';

  @override
  String get restOverBody => 'Sıradaki set zamanı.';

  @override
  String restOverBodyFor(String name) {
    return 'Sonraki set: $name';
  }

  @override
  String get finishWorkout => 'Antrenmanı bitir';

  @override
  String get workoutFinished => 'Antrenman bitti';

  @override
  String get reopenWorkout => 'Yeniden aç';

  @override
  String get workoutEdit => 'Düzenle';

  @override
  String get workoutEditing => 'Düzenleniyor';

  @override
  String get workoutEditDone => 'Tamam';

  @override
  String get workoutTimesAction => 'Tarih ve saat';

  @override
  String get workoutTimesTitle => 'Tarih ve süre';

  @override
  String get workoutTimesHint =>
      'Setler antrenmanla birlikte taşınır. Geçmiş, rekorlar ve ipuçları onu yeni tarihte sayar.';

  @override
  String get workoutTimesDay => 'Gün';

  @override
  String get workoutTimesStart => 'Başla';

  @override
  String get workoutTimesDuration => 'Süre';

  @override
  String get workoutTimesShorter => '5 dakika kısa';

  @override
  String get workoutTimesLonger => '5 dakika uzun';

  @override
  String workoutTimesMinutes(int minutes) {
    return '$minutes dk';
  }

  @override
  String get freeWorkout => 'Antrenman';

  @override
  String get columnSet => 'Set';

  @override
  String get columnTarget => 'Hedef';

  @override
  String get columnLastTime => 'Geçen sefer';

  @override
  String get columnPlan => 'Hedef · son';

  @override
  String get columnWeight => 'kg';

  @override
  String get columnWeightText => 'Yük';

  @override
  String columnAddedWeight(String unit) {
    return '+$unit';
  }

  @override
  String get bodyweightLoad => 'VA';

  @override
  String bodyweightPlus(String load) {
    return 'VA +$load';
  }

  @override
  String get columnReps => 'Tekrar';

  @override
  String get columnSeconds => 'Sn';

  @override
  String get columnRir => 'RIR';

  @override
  String lastTime(String date) {
    return 'Geçen sefer · $date';
  }

  @override
  String lastTimeAt(String date, int week) {
    return 'Geçen sefer · $date · $week. hafta';
  }

  @override
  String get firstTime => 'Bu egzersizde ilk kez';

  @override
  String previousSet(String value) {
    return 'son $value';
  }

  @override
  String restLabel(String rest) {
    return 'Dinlenme $rest';
  }

  @override
  String yourNote(String date) {
    return 'Notun · $date';
  }

  @override
  String get outsidePlan => 'Plan dışı';

  @override
  String get logSet => 'Seti kaydet';

  @override
  String get unlogSet => 'Seti geri al';

  @override
  String holdSeconds(int seconds) {
    return '$seconds sn bekletme';
  }

  @override
  String get unknownExercise => 'Bilinmeyen egzersiz';

  @override
  String get extRowTitle => 'Başka uygulamadan içe aktar';

  @override
  String get extRowHint =>
      'Hevy, Strong, FitNotes, Fitbod, Sore Today CSV’si ya da eski SoreToday uygulaması';

  @override
  String extPreviewTitle(String app) {
    return 'İçe aktar: $app';
  }

  @override
  String extPreviewIntro(String app) {
    return 'Henüz hiçbir şey kaydedilmedi. Gelenleri kontrol et, sonra içe aktar. Antrenmanlar herhangi bir programın dışında, $app içindeki adlarıyla gelir.';
  }

  @override
  String get extGroupContents => 'Gelenler';

  @override
  String get extWorkouts => 'Antrenmanlar';

  @override
  String get extSets => 'Setler';

  @override
  String get extDates => 'Tarihler';

  @override
  String extDateRange(String from, String to) {
    return '$from – $to';
  }

  @override
  String get extMatched => 'Bulunan egzersizler';

  @override
  String get extCreated => 'Yeni özel egzersizler';

  @override
  String get extWalksGroup => 'Yürüyüşler';

  @override
  String get extWalks => 'Yürüyüşleri de al';

  @override
  String extWalksHint(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Dosyadaki $count antrenman yalnızca yürüyüş.',
      one: 'Dosyadaki 1 antrenman yalnızca yürüyüş.',
    );
    return '$_temp0';
  }

  @override
  String get extUnitGroup => 'Ağırlık birimi';

  @override
  String get extUnitHint =>
      'Dosya ağırlıkların hangi birimde olduğunu söylemiyor. Kaydedildikleri birimi seç.';

  @override
  String get extUnitKg => 'kg';

  @override
  String get extUnitLb => 'lb';

  @override
  String extDistanceNote(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count set mesafesini kaybeder',
      one: '1 set mesafesini kaybeder',
    );
    return 'Bu uygulama henüz mesafe saklamıyor: $_temp0. Ağırlık, tekrar ve süre gelir.';
  }

  @override
  String extSkippedNote(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count satırda',
      one: '1 satırda',
    );
    return '$_temp0 tarih, egzersiz ya da ölçülen bir şey yok; içe alınmaz.';
  }

  @override
  String extUnmatchedGroup(int count) {
    return 'Kitaplıkta bulunamadı ($count)';
  }

  @override
  String get extUnmatchedBody =>
      'Her biri özel egzersizin olur. Hangi egzersiz olduğunu biliyorsan onu seç.';

  @override
  String get extBecomesOwn => 'yeni özel egzersiz';

  @override
  String extPickedAs(String name) {
    return '$name olarak';
  }

  @override
  String get extPick => 'Seç';

  @override
  String get extUnpick => 'Özel egzersizim olarak kalsın';

  @override
  String extImportButton(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count antrenmanı içe aktar',
      one: '1 antrenmanı içe aktar',
    );
    return '$_temp0';
  }

  @override
  String extDoneBody(String app) {
    return '$app geçmişin kayıtlarında.';
  }

  @override
  String get extAdded => 'Yeni antrenmanlar';

  @override
  String get extUpdated => 'Zaten burada, güncellendi';

  @override
  String get extNewExercises => 'Yeni egzersizler';

  @override
  String get extErrorTitle => 'Bu dosya içe aktarılamaz';

  @override
  String extErrorMissingColumn(String app, String column) {
    return 'Bu bir $app dışa aktarması değil: “$column” sütunu eksik.';
  }

  @override
  String extErrorLooksLike(String other) {
    return '$other dışa aktarmasına benziyor. Bunun yerine $other seç.';
  }

  @override
  String extErrorEmpty(String app) {
    return 'Dosya boş. Geçmişini $app içinden yeniden dışa aktar.';
  }

  @override
  String extErrorNoSets(String app) {
    return 'Bu $app dışa aktarmasında tarihi, egzersizi ve ölçümü olan bir set satırı yok.';
  }

  @override
  String extErrorUnreadable(String app) {
    return 'Dosya okunamadı. $app içinden dışa aktarılan CSV dosyasını seç.';
  }

  @override
  String get extErrorAgain => 'Başka dosya seç';

  @override
  String get extErrorClose => 'Kapat';

  @override
  String get extSaveFailed =>
      'Antrenmanlar içe aktarılamadı. Hiçbir şey değişmedi.';

  @override
  String get shareMenu => 'Artır';

  @override
  String get shareAction => 'Paylaş';

  @override
  String get shareRoutines => 'Rutinleri paylaş…';

  @override
  String get shareProgram => 'Programı paylaş';

  @override
  String get shareImport => 'Plan dosyası içe aktar';

  @override
  String get shareChooseRoutines => 'Hangi rutinler?';

  @override
  String shareChooseButton(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count rutini paylaş',
      one: '1 rutini paylaş',
      zero: 'Rutin seç',
    );
    return '$_temp0';
  }

  @override
  String get shareFailed => 'Plan dosyası paylaşılamadı';

  @override
  String shareImportTitle(String name) {
    return 'İçe aktar: “$name”';
  }

  @override
  String get shareImportTitlePlain => 'Bu planı içe aktar';

  @override
  String shareRoutineCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count rutin',
      one: '1 rutin',
    );
    return '$_temp0';
  }

  @override
  String shareProgramCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count program',
      one: '1 program',
    );
    return '$_temp0';
  }

  @override
  String get shareImportBody =>
      'Bu dosyadan sende zaten olan bir rutin ya da program güncellenir, gerisi eklenir. Başka hiçbir şey değişmez ve antrenman gelmez.';

  @override
  String get shareImportButton => 'İçe aktar';

  @override
  String shareImported(int added, int updated) {
    return 'Plan içe aktarıldı: $added eklendi, $updated güncellendi';
  }

  @override
  String get shareNotAPlan => 'Bu bir Sore Today plan dosyası değil';

  @override
  String get shareIsBackup =>
      'Bu tam bir yedek. Ayarlar → Veriler bölümünden geri yükle.';

  @override
  String get shareNewer =>
      'Bu plan uygulamanın daha yeni bir sürümünden geliyor. Önce uygulamayı güncelle.';

  @override
  String get shareDamaged => 'Plan dosyası bozuk ve okunamıyor';

  @override
  String get shareReadFailed => 'Dosya okunamadı';

  @override
  String get shareCardTitle => 'Antrenmanı paylaş';

  @override
  String get shareCardSquare => 'Kare';

  @override
  String get shareCardStory => 'Hikâye';

  @override
  String get shareCardLight => 'Açık';

  @override
  String get shareCardDark => 'Koyu';

  @override
  String get shareCardHideWeights => 'Ağırlıkları gizle';

  @override
  String get shareCardHideBodyWeight => 'Vücut ağırlığını gizle';

  @override
  String get shareCardFailed => 'Görsel paylaşılamadı';

  @override
  String shareCardBodyWeight(String weight) {
    return 'Vücut ağırlığı $weight';
  }

  @override
  String shareCardSets(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count set',
      one: '1 set',
    );
    return '$_temp0';
  }

  @override
  String shareCardMore(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '+$count egzersiz daha',
      one: '+1 egzersiz daha',
    );
    return '$_temp0';
  }

  @override
  String get shareCardImageLabel => 'Antrenman görseli';

  @override
  String get gymSettingsGroup => 'Salon';

  @override
  String get gymSettingsTitle => 'Salonlar ve ekipman';

  @override
  String get gymSettingsNone => 'Salon ayarlanmadı: her egzersiz sunulur';

  @override
  String gymEquipmentCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ekipman',
      one: '1 ekipman',
      zero: 'Yalnızca vücut ağırlığı',
    );
    return '$_temp0';
  }

  @override
  String get gymListTitle => 'Salonlar';

  @override
  String get gymListIntro =>
      'Salonunda olanları işaretle. Ekipmanı olmayan egzersizler karşına çıkmaz.';

  @override
  String get gymListEmptyTitle => 'Henüz salon yok';

  @override
  String get gymListEmptyBody =>
      'Antrenman yaptığın yeri ekle ve ekipmanını işaretle.';

  @override
  String get gymAdd => 'Salon ekle';

  @override
  String get gymActive => 'Şu an burada';

  @override
  String gymSetActive(String name) {
    return 'Burada çalış: $name';
  }

  @override
  String get gymNone => 'Salon yok';

  @override
  String get gymNoneHint => 'Her egzersiz sunulur';

  @override
  String get gymNew => 'Yeni salon';

  @override
  String get gymEdit => 'Salonu düzenle';

  @override
  String get gymName => 'Ad';

  @override
  String get gymNameHint => 'Ev, Spor merkezi…';

  @override
  String get gymDefaultName => 'Salonum';

  @override
  String get gymPresets => 'Şununla başla';

  @override
  String get gymPresetCommercial => 'Büyük salon';

  @override
  String get gymPresetCommercialHint => 'Her şey';

  @override
  String get gymPresetHome => 'Ev salonu';

  @override
  String get gymPresetHomeHint => 'Dambıllar ve sehpa';

  @override
  String get gymPresetBodyweight => 'Vücut ağırlığı';

  @override
  String get gymPresetBodyweightHint => 'Ekipman yok';

  @override
  String get gymEquipment => 'Ekipman';

  @override
  String gymSelectedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count seçili',
      one: '$count seçili',
      zero: 'Seçilmedi',
    );
    return '$_temp0';
  }

  @override
  String get gymSummaryEmpty =>
      'Henüz bir şey seçilmedi, bu yüzden yalnızca vücut ağırlığı egzersizleri uyar. Bu salonda olanları aşağıda işaretle.';

  @override
  String gymSummaryShowAll(int count) {
    return 'Hepsini göster ($count)';
  }

  @override
  String get gymSummaryShowLess => 'Daha az göster';

  @override
  String gymSummaryMore(int count) {
    return '+$count tane daha';
  }

  @override
  String get gymGroupFreeWeights => 'Serbest ağırlıklar';

  @override
  String get gymGroupMachines => 'Makineler ve kablolar';

  @override
  String get gymGroupBodyweight => 'Vücut ağırlığı';

  @override
  String get gymGroupAccessories => 'Aksesuarlar';

  @override
  String gymGroupCount(int selected, int total) {
    return '$selected/$total';
  }

  @override
  String get gymSelectAll => 'Tümünü seç';

  @override
  String get gymSelectNone => 'Temizle';

  @override
  String get gymCategoryFreeWeights => 'Serbest ağırlıklar';

  @override
  String get gymCategoryBenchesRacks => 'Sehpalar ve rack’ler';

  @override
  String get gymCategoryCable => 'Kablolar';

  @override
  String get gymCategoryMachines => 'Makineler';

  @override
  String get gymCategoryBandsSuspension => 'Bantlar ve askılı sistem';

  @override
  String get gymCategoryCardio => 'Kardiyo';

  @override
  String get gymCategoryAccessories => 'Aksesuarlar';

  @override
  String get gymPresetHotel => 'Otel';

  @override
  String get gymPresetHotelHint => 'Hafif dambıllar ve kardiyo';

  @override
  String get gymPresetOutdoors => 'Açık hava';

  @override
  String get gymPresetOutdoorsHint => 'Parktaki barlar';

  @override
  String get gymSearchHint => 'Ekipman ara';

  @override
  String gymSearchNone(String query) {
    return '“$query” ile eşleşen ekipman yok.';
  }

  @override
  String get gymWeights => 'Ağırlıklar';

  @override
  String get gymWeightsHint =>
      'Bu salonda hangi ağırlıklar var; öneriler onlara yuvarlansın.';

  @override
  String get gymWeightDumbbells => 'Dambıllar';

  @override
  String get gymWeightKettlebells => 'Kettlebell’ler';

  @override
  String get gymWeightPlates => 'Bar ve plakalar';

  @override
  String get gymWeightStack => 'Makine ağırlık blokları';

  @override
  String get gymWeightsUsual => 'Alışılmış takım';

  @override
  String gymWeightsSummary(int count, String from, String to) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ağırlık',
      one: '1 ağırlık',
    );
    return '$_temp0 · $from–$to';
  }

  @override
  String get gymWeightsPick => 'Bu salonda olan ağırlıklara dokun.';

  @override
  String get gymWeightsUseUsual => 'Alışılmış takımı kullan';

  @override
  String get gymWeightsDone => 'Tamam';

  @override
  String get gymPlatesFromSettings => 'Ayarlar’daki gibi';

  @override
  String get gymPlatesOwn => 'Bu salonun kendi barı ve plakaları var';

  @override
  String get gymPlatesOwnHint =>
      'Yoksa Ayarlar’daki barlar ve plakalar kullanılır.';

  @override
  String get gymPlatesBar => 'Bar';

  @override
  String get gymPlatesSizes => 'Plakalar';

  @override
  String get gymStackFrom => 'En hafif';

  @override
  String get gymStackTo => 'En ağır';

  @override
  String get gymStackStep => 'Adım';

  @override
  String gymStackSummary(String from, String to, String step) {
    return '$from–$to, $step adımlarla';
  }

  @override
  String get gymChipNone => 'Salon yok';

  @override
  String gymChipLabel(String name) {
    return 'Çalıştığın yer: $name. Salonu değiştir';
  }

  @override
  String get gymSwitchTitle => 'Nerede çalışıyorsun?';

  @override
  String get gymManage => 'Salonları yönet';

  @override
  String get gymNote => 'Not';

  @override
  String get gymNoteHint => 'Açılış saatleri, eksikler…';

  @override
  String get gymMore => 'Artır';

  @override
  String get gymDuplicate => 'Çoğalt';

  @override
  String gymCopyName(String name) {
    return '$name (kopya)';
  }

  @override
  String get gymDelete => 'Salonu sil';

  @override
  String gymDeleteTitle(String name) {
    return '$name silinsin mi?';
  }

  @override
  String get gymDeleteBody =>
      'Antrenmanların kalır. Yalnızca salon ve ekipman listesi gider.';

  @override
  String gymFilterOn(String name) {
    return 'Yalnızca burada yapılabilenler: $name';
  }

  @override
  String gymFilterHidden(int count, String name) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$name dışında $count tane daha',
      one: '$name dışında 1 tane daha',
    );
    return '$_temp0';
  }

  @override
  String get gymFilterShowAll => 'Tüm egzersizleri göster';

  @override
  String gymMissing(String name, String equipment) {
    return '$name · $equipment yok.';
  }

  @override
  String gymSuggested(String name) {
    return 'Burada yapılabilir: $name';
  }

  @override
  String get gymSuggestedAny => 'Aynı kas';

  @override
  String get gymSuggestedNone =>
      'Bu kas için burada yapılabilecek bir şey yok.';

  @override
  String get gymChooseFromLibrary => 'Galeriden seç';

  @override
  String get gymTrainedBefore => 'Çalıştı';

  @override
  String get recTitle => 'Toparlanma';

  @override
  String get recAllFresh => 'Her şey dinlenmiş';

  @override
  String get recAllFreshBody =>
      'Çalış, harita neyin dinlenmesi gerektiğini göstersin.';

  @override
  String get recFront => 'Ön';

  @override
  String get recBack => 'Arka';

  @override
  String get recLegendTired => 'Yorgun';

  @override
  String get recLegendFresh => 'Dinlenmiş';

  @override
  String get recFresh => 'Dinlenmiş';

  @override
  String recReadyIn(String time) {
    return '$time sonra dinlenmiş';
  }

  @override
  String recDaysHours(int days, int hours) {
    return '$days g $hours sa';
  }

  @override
  String recDays(int days) {
    return '$days g';
  }

  @override
  String recHours(int hours) {
    return '$hours sa';
  }

  @override
  String get recUnderHour => '1 sa’ten az';

  @override
  String recPercent(int percent) {
    return '%$percent';
  }

  @override
  String get recReady => 'Antrenmana hazır';

  @override
  String get recResting => 'Dinlenmeli';

  @override
  String recCardFresh(String muscles) {
    return 'Dinlenmiş: $muscles';
  }

  @override
  String recCardTired(String muscles) {
    return 'Toparlanıyor: $muscles';
  }

  @override
  String get recOpenMap => 'Toparlanma haritası';

  @override
  String get recGenerate => 'Antrenman oluştur';

  @override
  String get recGenerateHint => 'Dinlenmiş kaslarına ve salonundakilere göre';

  @override
  String get recHowTitle => 'Nasıl tahmin ediliyor';

  @override
  String get recHowBody =>
      'Zor setler, egzersizin hedef kasını tamamen, yardımcılarını kısmen yorar. Küçük kaslar yaklaşık iki günde, büyükler en çok dört günde toparlanır.';

  @override
  String get genGym => 'Salon';

  @override
  String get genGymNone => 'Salon yok: tüm egzersizler';

  @override
  String get genManageGyms => 'Salonları yönet';

  @override
  String get genMinutes => 'Süre';

  @override
  String get genFocusAuto => 'Otomatik';

  @override
  String get genFocusFullBody => 'Tüm vücut';

  @override
  String get genFocusUpper => 'Üst';

  @override
  String get genFocusLower => 'Alt';

  @override
  String get genFocusPush => 'İtiş';

  @override
  String get genFocusPull => 'Çekiş';

  @override
  String get genFocusLegs => 'Bacak';

  @override
  String get genRirHint =>
      'Çalışma setleri yedekte kaç tekrar bırakacağını söyler';

  @override
  String genAutoPicked(String focus) {
    return 'Otomatik seçim: $focus, bugün en dinlenmiş olan';
  }

  @override
  String genSets(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count set',
      one: '1 set',
    );
    return '$_temp0';
  }

  @override
  String genAbout(int minutes) {
    return 'yaklaşık $minutes dk';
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
      other: '$count ısınma',
      one: '1 ısınma',
    );
    return '$_temp0';
  }

  @override
  String get genReplace => 'Değiştir';

  @override
  String get genRemove => 'Kaldır';

  @override
  String genReplaceTitle(String name) {
    return 'Değiştir: $name';
  }

  @override
  String get genShuffle => 'Karıştır';

  @override
  String get genStart => 'Antrenmanı başlat';

  @override
  String get genStartFailed => 'Antrenman başlatılamadı';

  @override
  String get genEmptyTitle => 'Seçilecek bir şey yok';

  @override
  String get genEmptyBody =>
      'Bu salonda bu odak için ekipman yok. Başka bir salon ya da odak dene.';

  @override
  String genWorkoutName(String focus) {
    return '$focus · oluşturuldu';
  }

  @override
  String get settingsGroupAppearance => 'Görünüm';

  @override
  String get settingsGroupUnits => 'Birimler';

  @override
  String get settingsGroupTimer => 'Dinlenme sayacı';

  @override
  String get settingsGroupWorkout => 'Antrenman';

  @override
  String get settingsGroupPlates => 'Plaka hesaplayıcı';

  @override
  String get settingsGroupProgram => 'Program';

  @override
  String get settingsGroupData => 'Veriler';

  @override
  String get settingsGroupAccount => 'Hesap';

  @override
  String get settingsGroupAbout => 'Hakkında';

  @override
  String get settingsTheme => 'Tema';

  @override
  String get settingsThemeSystem => 'Sistem';

  @override
  String get settingsThemeLight => 'Açık';

  @override
  String get settingsThemeDark => 'Koyu';

  @override
  String get settingsWeightUnit => 'Ağırlık birimi';

  @override
  String get settingsUnitKg => 'Kilogram';

  @override
  String get settingsUnitLb => 'Pound';

  @override
  String get settingsUnitHint =>
      'Ağırlıklar her zaman kilogram olarak saklanır ve gösterim için çevrilir; yani birim değiştirmek kayıtlarını asla değiştirmez.';

  @override
  String get settingsTimerEnabled => 'Dinlenme sayacı';

  @override
  String get settingsTimerEnabledOn =>
      'Set kaydettiğinde kendiliğinden başlar.';

  @override
  String get settingsTimerEnabledOff => 'Kapalı. Asla kendiliğinden başlamaz.';

  @override
  String get settingsTimerStyle => 'Görünüş';

  @override
  String get settingsTimerStyleNormal => 'Kart';

  @override
  String get settingsTimerStyleMini => 'Mini';

  @override
  String get settingsTimerStyleAutomatic => 'Otomatik';

  @override
  String get settingsTimerStyleNormalHint => 'Ekranın altında tam bir kart.';

  @override
  String get settingsTimerStyleMiniHint => 'Köşede küçük bir daire.';

  @override
  String get settingsTimerStyleAutomaticHint =>
      '15 saniye sonra daireye küçülen bir kart.';

  @override
  String get settingsTimerBeep => 'Ses';

  @override
  String get settingsTimerBeepOff => 'Kapalı';

  @override
  String get settingsTimerBeepEnd => 'Bitiş';

  @override
  String get settingsTimerBeepLast5 => '5 sn';

  @override
  String get settingsTimerBeepLast10 => '10 sn';

  @override
  String get settingsTimerBeepOffHint => 'Ses yok.';

  @override
  String get settingsTimerBeepEndHint => 'Dinlenme bitince tek bip.';

  @override
  String get settingsTimerBeepLast5Hint =>
      'Son 5 saniyede ve bitişte öter. Telefon kilitliyken yalnızca bitiş bip’i duyulur.';

  @override
  String get settingsTimerBeepLast10Hint =>
      'Son 10 saniyede ve bitişte öter. Telefon kilitliyken yalnızca bitiş bip’i duyulur.';

  @override
  String get settingsTimerLockedSilent => 'Bildirimlere izin ver';

  @override
  String get settingsTimerLockedSilentHint =>
      'Bildirimler kapalı, bu yüzden telefon kilitliyken ya da uygulama arka plandayken biten dinlenme ses çıkarmaz.';

  @override
  String get settingsTimerLowersAudio => 'Diğer sesleri kıs';

  @override
  String get settingsTimerLowersAudioHint =>
      'Sayaç öterken müziği ya da podcast’leri kısar.';

  @override
  String get settingsTimerVibration => 'Titreşim';

  @override
  String get settingsTimerVibrationHint => 'Dinlenme bitince titrer.';

  @override
  String get settingsExtraSets => 'Ekstra setler';

  @override
  String get settingsExtraSetsHint =>
      'Antrenman sırasında çalışma seti ekle ya da kaldır.';

  @override
  String get settingsProgressTips => 'İlerleme ipuçları';

  @override
  String get settingsProgressTipsHint =>
      'Isınma ve çalışma setleri için ağırlık ve tekrar önerileri.';

  @override
  String get settingsPlatesCalculator => 'Plaka hesaplayıcı';

  @override
  String get settingsPlatesCalculatorHint =>
      'Her tarafa hangi plakaların takılacağını gösterir.';

  @override
  String get settingsPlatesConfig => 'Barlar ve plakalar';

  @override
  String settingsPlatesSummary(String bar, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count plaka',
      one: '1 plaka',
    );
    return '$bar bar · $_temp0';
  }

  @override
  String settingsPlatesUnitHint(String unit) {
    return 'Buradaki her şey şu birimde: $unit. Birimi Ayarlar’dan değiştirirsin.';
  }

  @override
  String get settingsPlatesGroupBars => 'Barlar';

  @override
  String get settingsPlatesBarbell => 'Düz bar';

  @override
  String get settingsPlatesDumbbell => 'Dambıl barı';

  @override
  String get settingsPlatesDumbbellHint =>
      'Plaka takılan tek bir dambılın boş barı.';

  @override
  String get settingsPlatesOtherBar => 'Diğer bar';

  @override
  String get settingsPlatesOtherBarHint => 'EZ bar ya da kısa bar.';

  @override
  String get settingsPlatesGroupPlates => 'Plakalar';

  @override
  String get settingsPlatesListHint =>
      'Takabileceğin tüm plaka boyutları. Kaldırmak için birine dokun.';

  @override
  String get settingsPlatesAdd => 'Ekle';

  @override
  String get settingsPlatesAddHint => 'Yeni plaka';

  @override
  String get settingsPlatesInvalid => 'Sıfırdan büyük bir ağırlık gir.';

  @override
  String get settingsPlatesDuplicate => 'Bu plaka zaten listede.';

  @override
  String settingsPlatesRemove(String plate) {
    return 'Kaldır: $plate';
  }

  @override
  String get settingsPlatesRestore => 'Varsayılana dön';

  @override
  String get settingsShowSchedule => 'Haftalık takvim';

  @override
  String get settingsShowScheduleHint =>
      'Bir haftanın günleriyle birlikte antrenman ve dinlenme takvimini gösterir.';

  @override
  String get settingsDataExport => 'Yedeği dışa aktar';

  @override
  String get settingsDataExportHint =>
      'Programlar, egzersizler, antrenmanlar, notlar, ayarlar ve sağlık verileri tek dosyada.';

  @override
  String get settingsAutoBackup => 'Otomatik yedek';

  @override
  String settingsAutoBackupOffHint(String store) {
    return 'Kapalı. Bitirdiğin her egzersizden ve antrenmandan sonra, seçtiğin klasördeki tek bir yedek dosyasını günceller. Sağlık verileri, nabız ve $store üzerinden gelen antrenmanlar buna dahil değildir; Yedeği dışa aktar bunları içerir.';
  }

  @override
  String settingsAutoBackupOnHint(String folder, String store) {
    return 'Açık. Bitirdiğin her egzersizden ve antrenmandan sonra $folder içindeki yedek dosyası güncellenir. Sağlık verileri, nabız ve $store üzerinden gelen antrenmanlar buna dahil değildir.';
  }

  @override
  String settingsAutoBackupLastSaved(String folder, String store, String when) {
    return 'Açık. Bitirdiğin her egzersizden ve antrenmandan sonra $folder içindeki yedek dosyası güncellenir. Sağlık verileri, nabız ve $store üzerinden gelen antrenmanlar buna dahil değildir. Son: $when.';
  }

  @override
  String settingsAutoBackupFolderLost(String folder) {
    return '$folder artık erişilemiyor. Klasörü yeniden seçmek için dokun.';
  }

  @override
  String settingsAutoBackupFailed(String folder) {
    return '$folder için son yedek kaydedilmedi. Yeniden denemek için dokun.';
  }

  @override
  String get settingsAutoBackupSomeFolder => 'klasörün';

  @override
  String get settingsAutoBackupNow => 'Şimdi yedekle';

  @override
  String get settingsAutoBackupChangeFolder => 'Başka klasör seç';

  @override
  String get settingsAutoBackupTurnOff => 'Kapat';

  @override
  String settingsAutoBackupTurnedOn(String folder) {
    return 'Yedekler şuraya kaydedilecek: $folder';
  }

  @override
  String settingsAutoBackupSaved(String folder) {
    return 'Yedek şuraya kaydedildi: $folder';
  }

  @override
  String settingsAutoBackupNotSaved(String folder) {
    return 'Yedek şuraya kaydedilemedi: $folder';
  }

  @override
  String get settingsAutoBackupNoFolder => 'Bu klasör açılamadı';

  @override
  String get settingsAutoBackupTurnedOff => 'Otomatik yedek kapatıldı';

  @override
  String get settingsDataExportCsv => 'CSV dışa aktar';

  @override
  String get settingsDataExportCsvHint =>
      'Antrenmanlar, vücut ağırlığı, ölçümler ve zindelik günleri tablo dosyaları olarak.';

  @override
  String get settingsDataExportCsvEmpty => 'Henüz dışa aktarılacak bir şey yok';

  @override
  String get settingsDataImport => 'Dosyadan içe aktar';

  @override
  String get settingsDataImportHint =>
      'Sore Today yedeği ya da eski SoreToday uygulamasından dışa aktarma.';

  @override
  String get settingsDataDeleteHistory => 'Antrenman geçmişini sil';

  @override
  String get settingsDataDeleteHistoryHint =>
      'Tüm antrenmanları ve kayıtlı setleri kaldırır.';

  @override
  String get settingsDataDeleteEverything => 'Her şeyi sil';

  @override
  String get settingsDataDeleteEverythingHint =>
      'Planlarını, antrenmanlarını, vücut ağırlığını, ölçümlerini ve Zindelik verilerini kaldırır. Ayarlar kalır.';

  @override
  String get settingsDataExportFailed => 'Verilerin dışa aktarılamadı';

  @override
  String get settingsDataImportNotRecognised =>
      'Bu dosya ne bir Sore Today yedeği ne de bir SoreToday dışa aktarması';

  @override
  String get settingsDataImportNewer =>
      'Bu yedek uygulamanın daha yeni bir sürümünden geliyor. Uygulamayı güncelle ve yeniden dene.';

  @override
  String get settingsDataImportDamaged =>
      'Bu yedek bozuk ve okunamıyor. Hiçbir şey değişmedi.';

  @override
  String get settingsDataImportFailed =>
      'Dosya içe aktarılamadı. Hiçbir şey değişmedi.';

  @override
  String get settingsDataImportDoneTitle => 'İçe aktarma bitti';

  @override
  String get settingsDataImportBackupBody =>
      'Yedek, burada olanlara eklendi; ikisinde de olanlar artık yedekle aynı.';

  @override
  String settingsDataImportLegacyBody(String program) {
    return '$program artık izlediğin program.';
  }

  @override
  String get settingsDataResultPrograms => 'Programlar';

  @override
  String get settingsDataResultExercises => 'Egzersizler';

  @override
  String get settingsDataResultWorkouts => 'Antrenmanlar';

  @override
  String get settingsDataResultSets => 'Setler';

  @override
  String get settingsDataResultNotes => 'Notlar';

  @override
  String get settingsDataResultSettings => 'Alınan ayarlar';

  @override
  String settingsDataWarnings(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Kontrol edilecek $count şey',
      one: 'Kontrol edilecek 1 şey',
    );
    return '$_temp0';
  }

  @override
  String get settingsDataDone => 'Tamam';

  @override
  String get settingsDataHistoryDeleted => 'Antrenman geçmişi silindi';

  @override
  String get settingsDataEverythingDeleted => 'Tüm veriler silindi';

  @override
  String get settingsDataDeleteFailed => 'Silinemedi. Hiçbir şey değişmedi.';

  @override
  String get settingsDataDeleteHistoryTitle => 'Antrenman geçmişi silinsin mi?';

  @override
  String get settingsDataDeleteHistoryBody =>
      'Tüm antrenmanlar ve kayıtlı setler kalıcı olarak gider. Programların, egzersizlerin, notların ve ayarların kalır.';

  @override
  String get settingsDataDeleteEverythingTitle => 'Her şey silinsin mi?';

  @override
  String get settingsDataDeleteEverythingBody =>
      'Programlar, rutinler, egzersizler, antrenmanlar, notlar, salonlar, vücut ağırlığı, ölçümler, ilerleme fotoğrafları ve Zindelik verileri kalıcı olarak gider. Yalnızca ayarların kalır. Geri isteyebilirsen önce bir yedek dışa aktar; fotoğraflar yedekte yoktur.';

  @override
  String get settingsDataConfirmWord => 'KALDIR';

  @override
  String settingsDataConfirmPrompt(String word) {
    return 'Onaylamak için $word yaz';
  }

  @override
  String get settingsDataConfirmCancel => 'Vazgeç';

  @override
  String get settingsDataConfirmDelete => 'Kalıcı olarak sil';

  @override
  String get settingsAccountTitle => 'Giriş ve eşitleme';

  @override
  String get settingsAccountBody =>
      'Antrenmanını güvende ve her cihazda aynı tutmak için giriş yap. Hesap olmadan her şey bu telefonda kalır.';

  @override
  String get settingsAccountApple => 'Apple ile giriş yap';

  @override
  String get settingsAccountGoogle => 'Google ile giriş yap';

  @override
  String get settingsAccountEmail => 'E-posta ile giriş yap';

  @override
  String get accountTermsNote =>
      'Giriş yaparak Kullanım koşullarını kabul edersin. Gizlilik politikası neyin saklandığını ve nasıl silineceğini anlatır.';

  @override
  String accountTermsNoteOther(String name) {
    return 'Giriş yaparak Kullanım koşullarını kabul edersin. $name başka biri tarafından işletiliyor; verilerini nasıl ele aldıklarını onlara sor.';
  }

  @override
  String get accountSignedIn => 'Giriş yapıldı';

  @override
  String get accountSyncNow => 'Şimdi eşitle';

  @override
  String get accountSyncing => 'Eşitleniyor…';

  @override
  String accountLastSynced(String time) {
    return 'Son eşitleme: $time';
  }

  @override
  String get accountNeverSynced => 'Henüz eşitlenmedi';

  @override
  String get accountSyncOffline =>
      'Bağlantı yok. Değişiklikler bu telefonda bekler ve sonra gönderilir.';

  @override
  String get accountSyncSignedOut =>
      'Oturumun süresi doldu. Eşitlemeye devam etmek için yeniden giriş yap.';

  @override
  String get accountSyncServer =>
      'Sunucu değişiklikleri kabul etmedi. Bu telefonda kalıyorlar; sonra yeniden dene.';

  @override
  String get accountSignOut => 'Çıkış yap';

  @override
  String get accountSignOutTitle => 'Çıkış yapılsın mı?';

  @override
  String get accountSignOutBody =>
      'Verilerin bu telefonda kalır. Çıkışken değiştirdiklerin, yeniden giriş yapınca gönderilir.';

  @override
  String get accountDelete => 'Hesabı sil';

  @override
  String get accountDeleteTitle => 'Hesabın silinsin mi?';

  @override
  String get accountDeleteBody =>
      'Hesabın ve onunla eşitlenen her şey sunucudan kalıcı olarak silinir. Bu telefondakiler burada kalır.';

  @override
  String get accountDeleteDone => 'Hesap silindi';

  @override
  String get accountSignInStaysTitle => 'Verilerin silindi, girişin silinmedi';

  @override
  String accountSignInStaysOurs(String email) {
    return 'Hesabındaki her şey gitti. E-posta adresinle olan giriş silinemedi. $email adresine yaz, biz silelim.';
  }

  @override
  String get accountSignInStaysOther =>
      'Hesabındaki her şey gitti. E-posta adresinle olan giriş silinemedi. Bu sunucuyu işletenden silmesini iste.';

  @override
  String get accountDeleteFailed =>
      'Hesap silinemedi. Çevrimiçi olunca yeniden dene.';

  @override
  String get accountEmailHint => 'E-posta';

  @override
  String get accountEmailSend => 'Kod gönder';

  @override
  String accountEmailSent(String email) {
    return '$email adresine bir kod gönderdik. Buraya gir ya da e-postadaki bağlantıyı bu telefonda aç.';
  }

  @override
  String get accountCodeHint => 'E-postadaki kod';

  @override
  String get accountCodeVerify => 'Giriş yap';

  @override
  String get accountSignInWrongCode =>
      'Kod işe yaramadı. Kontrol et ya da yenisini iste.';

  @override
  String get accountSignInOffline =>
      'Bağlantı yok. Çevrimiçi olunca yeniden dene.';

  @override
  String get accountSignInFailed => 'Giriş yapılamadı. Yeniden dene.';

  @override
  String get accountSwitchTitle =>
      'Bu telefonda başka bir hesabın verileri var';

  @override
  String get accountSwitchBody =>
      'Bu telefondaki antrenmanlar daha önce giriş yapılan hesaba ait ve bu hesapla karıştırılmaz. Saklamak istiyorsan önce yedekle, sonra bu hesabın verileriyle değiştir.';

  @override
  String get accountSwitchBackup => 'Önce yedekle';

  @override
  String get accountSwitchReplace => 'Bu hesapla değiştir';

  @override
  String get accountSwitchCancel => 'Yeniden çıkış yap';

  @override
  String get settingsAboutVersion => 'Sürüm';

  @override
  String settingsAboutVersionValue(String version, String build) {
    return '$version ($build)';
  }

  @override
  String get settingsAboutPrivacy => 'Gizlilik politikası';

  @override
  String get settingsAboutTerms => 'Kullanım koşulları';

  @override
  String get settingsAboutSupport => 'Destek';

  @override
  String get settingsAboutHealth => 'Tıbbi cihaz değildir';

  @override
  String get settingsAboutHealthHint =>
      'Hazırlık, toparlanma ve biyolojik yaş tahmindir. Antrenmana başlamadan önce ya da bir yerin ağrıdığında doktora danış.';

  @override
  String get settingsAboutLicences => 'Lisanslar';

  @override
  String get settingsAboutLicencesHint =>
      'Bu uygulamadaki açık kaynak yazılımlar.';

  @override
  String get mediaPlay => 'Animasyonu oynat';

  @override
  String get mediaPause => 'Animasyonu duraklat';

  @override
  String get mediaShow => 'Hareketi göster';

  @override
  String get mediaWrongPicture => 'Yanlış resim mi?';

  @override
  String get mediaPictureChoose => 'Doğru egzersizi seç';

  @override
  String get mediaPictureNone => 'Resim gösterme';

  @override
  String get tabToday => 'Bugün';

  @override
  String get tabWorkouts => 'Antrenmanlar';

  @override
  String get quickEmpty => 'Boş';

  @override
  String get quickSmart => 'Akıllı';

  @override
  String get quickCardio => 'Kardiyo';

  @override
  String get quickEmptyCaption => 'İlerledikçe ekle';

  @override
  String quickSmartCaption(String what, int minutes) {
    return '$what · $minutes dk';
  }

  @override
  String get wkProgramTitle => 'Program';

  @override
  String get wkAllPrograms => 'Tüm programlar';

  @override
  String planWeek(String unit, int week) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'döngü',
      'other': 'hafta',
    });
    return '$week. $_temp0';
  }

  @override
  String wkWeekOf(String unit, int week, int weeks) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'döngü',
      'other': 'hafta',
    });
    return '$week. $_temp0 / $weeks';
  }

  @override
  String wkDaysAWeek(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'haftada $count gün',
      one: 'haftada 1 gün',
    );
    return '$_temp0';
  }

  @override
  String wkCycleDone(String unit) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'Dönem',
      'other': 'Döngü',
    });
    return '$_temp0 tamamlandı';
  }

  @override
  String get wkDayToday => 'Bugün';

  @override
  String get wkDayUpNext => 'Sıradaki';

  @override
  String get wkOpenProgram => 'Programı aç';

  @override
  String get wkNoProgramTitle => 'Programla çalış';

  @override
  String get wkNoProgramBody =>
      'Program haftalarını planlar: hangi günler, hangi egzersizler ve ne kadar zor. Bugün de her günü sana gösterir.';

  @override
  String get wkRoutinesTitle => 'Rutinlerim';

  @override
  String wkSeeAll(int count) {
    return 'Hepsini gör ($count)';
  }

  @override
  String wkFolderLine(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Klasör · $count rutin',
      one: 'Klasör · 1 rutin',
    );
    return '$_temp0';
  }

  @override
  String get wkNoRoutinesLine =>
      'Herhangi bir gün başlatabileceğin kendi antrenmanların.';

  @override
  String get wkPlansTitle => 'Bir planla başla';

  @override
  String get wkReadyMade => 'Hazır planlar';

  @override
  String get wkReadyMadeSub =>
      'Ekleyip kendine göre değiştireceğin programlar ve rutinler';

  @override
  String get wkImport => 'İçe aktar';

  @override
  String get wkImportSub => 'Plan dosyası, program ya da geçmişin';

  @override
  String get wkNewProgramSub =>
      'Sıfırdan kurduğun kendi haftaların ve günlerin';

  @override
  String get wkImportPlanFile => 'Plan dosyası';

  @override
  String get wkImportPlanFileSub => 'Birinin paylaştığı rutinler ya da program';

  @override
  String get wkImportProgram => 'Program ya da SoreToday dışa aktarması';

  @override
  String get wkImportProgramSub =>
      'Bir program dosyası ya da eski uygulamadaki her şey';

  @override
  String get wkImportHistory => 'Başka uygulamadan geçmiş';

  @override
  String get wkImportHistorySub => 'Hevy, Strong, FitNotes ya da Fitbod';

  @override
  String get wkSearch => 'Ara';

  @override
  String get wkSearchHint => 'Rutinler ve programlar';

  @override
  String wkSearchNothing(String query) {
    return '“$query” ile eşleşen bir şey yok';
  }

  @override
  String get wkActiveProgram => 'Şu an izliyorsun';

  @override
  String get progressEmptyTitle => 'İlerlemen burada görünür';

  @override
  String get progressEmptyBody =>
      'Çalıştıkça grafikler, rekorlar, kas hacmi ve toparlanma dolar. Kilonu ve ölçümlerini yukarıdan istediğin zaman kaydet.';

  @override
  String get progressEmptyAction => 'İlk antrenmanını başlat';

  @override
  String gymChipToday(String name) {
    return '$name · bugün';
  }

  @override
  String get gymTodayTitle => 'Bugün nerede çalışıyorsun?';

  @override
  String get gymTodayYours => 'Salonların';

  @override
  String get gymTodayTravelling => 'Bugün seyahatte';

  @override
  String gymUsualName(String name) {
    return '$name (her zamanki)';
  }

  @override
  String gymMakeUsual(String name) {
    return 'Her zamanki salonun yap: $name';
  }

  @override
  String get gymTravelHotel => 'Otel salonu';

  @override
  String get gymTravelOutdoors => 'Park ya da açık hava';

  @override
  String get gymTravelBodyweight => 'Ekipman yok';

  @override
  String smartTodayMinutes(int minutes) {
    return '~$minutes dk';
  }

  @override
  String get smartTodaySetProfile => 'Daha uygun olması için hedefini ayarla';

  @override
  String get smartTodayAdjust => 'Ayarla';

  @override
  String get todayPickDay => 'Başka gün seç';

  @override
  String todayPickDayTitle(String unit, int week) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'döngü',
      'other': 'hafta',
    });
    return '$week. $_temp0: gün seç';
  }

  @override
  String todayPickDayOption(String day, String status) {
    return '$day · $status';
  }

  @override
  String get todayModeProgram => 'Program';

  @override
  String get todayModeRoutine => 'Rutin';

  @override
  String get todayModeSmart => 'Akıllı';

  @override
  String get todayNoProgramBody =>
      'Program haftalarını senin için planlar: hangi günler, hangi egzersizler ve ne kadar zor. Hazır bir tane seç ya da rutinlerinle veya Akıllı antrenmanla çalış.';

  @override
  String get todayEmptyWorkoutHint =>
      'Boş antrenman egzersizsiz başlar: ilerledikçe ekle.';

  @override
  String get glanceStrength => 'Kuvvet';

  @override
  String glanceOf(int done, int total) {
    return '$done/$total';
  }

  @override
  String glanceDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'gün',
      one: 'gün',
    );
    return '$_temp0';
  }

  @override
  String get glanceMinutes => 'dakika';

  @override
  String get glanceRecovery => 'Toparlanma';

  @override
  String get glanceFresh => 'Dinlenmiş';

  @override
  String get glanceAllReady => 'tüm kaslar hazır';

  @override
  String get glanceResting => 'hâlâ toparlanıyor';

  @override
  String get tabProgress => 'İlerleme';

  @override
  String get tabProfile => 'Profil';

  @override
  String get workoutsHistory => 'Geçmiş';

  @override
  String get exLinkLibrary => 'Kitaplıktaki egzersize bağla';

  @override
  String get exLinkedLibrary => 'Kitaplık egzersizi';

  @override
  String get exUnlinkLibrary => 'Ayır';

  @override
  String get exLinkPickLibrary => 'Kitaplıktan bir egzersiz seç';

  @override
  String get exHistoryAllWorkouts => 'Tüm antrenmanlar';

  @override
  String get exHistoryOutsidePrograms => 'Program dışı';

  @override
  String get exHistoryAllWeeks => 'Tüm haftalar';

  @override
  String get exHistoryFilterTitle => 'Antrenmanları göster';

  @override
  String get exHistoryWeekTitle => 'Hafta';

  @override
  String exHistoryWeek(int week) {
    return '$week. hafta';
  }

  @override
  String get libMuscleNeck => 'Boyun';

  @override
  String get libMuscleFrontDelts => 'Ön omuz';

  @override
  String get libMuscleObliques => 'Yan karın';

  @override
  String get libMuscleSerratus => 'Serratus';

  @override
  String get libMuscleAbductors => 'Dış kalça';

  @override
  String get libMuscleHipFlexors => 'Kalça fleksörleri';

  @override
  String get libRegionChest => 'Göğüs';

  @override
  String get libRegionBack => 'Sırt';

  @override
  String get libRegionShoulders => 'Omuz';

  @override
  String get libRegionArms => 'Kollar';

  @override
  String get libRegionCore => 'Core';

  @override
  String get libRegionLegs => 'Bacak';

  @override
  String get libRegionCardio => 'Kardiyo';

  @override
  String get libRegionOther => 'Diğer';

  @override
  String get libEqBodyweight => 'Vücut ağırlığı';

  @override
  String get libEqBarbell => 'Barbell';

  @override
  String get libEqDumbbell => 'Dambıllar';

  @override
  String get libEqKettlebell => 'Kettlebell';

  @override
  String get libEqEzBar => 'EZ bar';

  @override
  String get libEqTrapBar => 'Trap bar';

  @override
  String get libEqCable => 'Kablo';

  @override
  String get libEqMachine => 'Makine';

  @override
  String get libEqSmithMachine => 'Smith machine';

  @override
  String get libEqSledMachine => 'Leg press / hack squat';

  @override
  String get libEqBand => 'Direnç bandı';

  @override
  String get libEqPullUpBar => 'Barfiks barı';

  @override
  String get libEqDipStation => 'Dips barları';

  @override
  String get libEqBench => 'Sehpa';

  @override
  String get libEqAddedWeight => 'Ek ağırlık';

  @override
  String get libEqStabilityBall => 'Pilates topu';

  @override
  String get libEqMedicineBall => 'Sağlık topu';

  @override
  String get libEqBosu => 'Bosu';

  @override
  String get libEqFoamRoller => 'Foam roller';

  @override
  String get libEqAbWheel => 'Karın tekerleği';

  @override
  String get libEqRope => 'Halat';

  @override
  String get libEqCardioMachine => 'Kardiyo makinesi';

  @override
  String get libEqOther => 'Diğer';

  @override
  String get libSourceAll => 'Tümü';

  @override
  String get libSourceUsed => 'Kullanılan';

  @override
  String get libSourceMine => 'Benim';

  @override
  String get libSourceLibrary => 'Kitaplık';

  @override
  String get libFilterMuscle => 'Kas';

  @override
  String get libFilterEquipment => 'Ekipman';

  @override
  String get libFilterAllMuscles => 'Tüm kaslar';

  @override
  String get libFilterAnyEquipment => 'Tüm ekipman';

  @override
  String get libFilterClear => 'Temizle';

  @override
  String get libNoMuscle => 'Yok';

  @override
  String get libFieldSecondary => 'Ayrıca çalıştırır';

  @override
  String get libChoose => 'Seç';

  @override
  String get libDone => 'Tamam';

  @override
  String get libSteps => 'Nasıl yapılır';

  @override
  String get libNoVideo => 'Henüz video yok';

  @override
  String get libAddVideo => 'Video bağlantısı ekle';

  @override
  String get libVideoLink => 'Video bağlantısı';

  @override
  String get libVideoSheetBody =>
      'Bir YouTube bağlantısı yapıştır, egzersiz önizlemesini alsın.';

  @override
  String get libVideoHint => 'https://youtu.be/…';

  @override
  String get libVideoRemove => 'Bağlantıyı kaldır';

  @override
  String get libPickerTitle => 'Egzersiz seç';

  @override
  String get libPickerRecent => 'Son kullanılanlar';

  @override
  String get libPickerOther => 'Diğer egzersizler';

  @override
  String get libPickerDetails => 'Egzersiz ayrıntıları';

  @override
  String libShowResults(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count egzersizi göster',
      one: '1 egzersizi göster',
      zero: 'Egzersiz yok',
    );
    return '$_temp0';
  }

  @override
  String libFilterMuscleCount(int count) {
    return '$count kas';
  }

  @override
  String libFilterEquipmentCount(int count) {
    return 'Ekipman · $count';
  }

  @override
  String libStepCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count adım',
      one: '1 adım',
    );
    return '$_temp0';
  }

  @override
  String libPickerCreate(String name) {
    return 'Oluştur: “$name”';
  }

  @override
  String get actionSave => 'Kaydet';

  @override
  String get actionDelete => 'Sil';

  @override
  String get statRecord => 'Kişisel rekor';

  @override
  String statMinutes(int minutes) {
    return '$minutes dk';
  }

  @override
  String statHoursMinutes(int hours, String minutes) {
    return '$hours sa $minutes dk';
  }

  @override
  String statReps(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tekrar',
      one: '1 tekrar',
    );
    return '$_temp0';
  }

  @override
  String statWorkouts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count antrenman',
      one: '1 antrenman',
    );
    return '$_temp0';
  }

  @override
  String get statToday => 'Bugün';

  @override
  String get statYesterday => 'Dün';

  @override
  String statDaysAgo(int days) {
    return '$days gün önce';
  }

  @override
  String statCycleWeek(int cycle, int week) {
    return '$cycle. döngü · $week. hafta';
  }

  @override
  String get muscleChest => 'Göğüs';

  @override
  String get muscleBack => 'Sırt';

  @override
  String get muscleLats => 'Kanat';

  @override
  String get muscleMidBack => 'Orta sırt';

  @override
  String get muscleLowerBack => 'Bel';

  @override
  String get muscleTraps => 'Trapez';

  @override
  String get muscleShoulders => 'Omuz';

  @override
  String get muscleSideDelts => 'Yan omuz';

  @override
  String get muscleRearDelts => 'Arka omuz';

  @override
  String get muscleBiceps => 'Biceps';

  @override
  String get muscleTriceps => 'Triceps';

  @override
  String get muscleForearms => 'Ön kol';

  @override
  String get muscleAbs => 'Karın';

  @override
  String get muscleGlutes => 'Kalça';

  @override
  String get muscleQuads => 'Ön bacak';

  @override
  String get muscleHamstrings => 'Arka bacak';

  @override
  String get muscleAdductors => 'İç bacak';

  @override
  String get muscleCalves => 'Baldır';

  @override
  String get muscleLegs => 'Bacak';

  @override
  String get muscleFullBody => 'Tüm vücut';

  @override
  String get muscleCardio => 'Kardiyo';

  @override
  String get muscleWeakPoint => 'Zayıf nokta';

  @override
  String get muscleOther => 'Diğer';

  @override
  String get exSearchHint => 'Egzersiz ara';

  @override
  String get exFilterUsed => 'Kullandıklarım';

  @override
  String get exGroupAlphabet => 'A–Z';

  @override
  String get exGroupMuscle => 'Kas';

  @override
  String exCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count egzersiz',
      one: '1 egzersiz',
    );
    return '$_temp0';
  }

  @override
  String get exNeverDone => 'Henüz yapılmadı';

  @override
  String get exOwn => 'Özel';

  @override
  String get exArchived => 'Silindi';

  @override
  String get exAdd => 'Yeni egzersiz';

  @override
  String get exEdit => 'Egzersizi düzenle';

  @override
  String get exDelete => 'Egzersizi sil';

  @override
  String get exFieldName => 'Ad';

  @override
  String get exFieldNameHint => 'örn. Kabloda Y raise';

  @override
  String get exFieldMuscle => 'Kas grubu';

  @override
  String get exFieldPhoto => 'Fotoğraf';

  @override
  String get exPhotoChange => 'Değiştir';

  @override
  String get exPhotoRemove => 'Kaldır';

  @override
  String get exPhotoNotSaved =>
      'Egzersiz kaydedildi ama fotoğrafı kaydedilmedi. Fotoğrafı yeniden eklemeyi dene.';

  @override
  String get exPhotoShow => 'Fotoğrafı göster';

  @override
  String get exPhotoPrivacy =>
      'Bu telefonda kalır. Eşitlenmez, bu uygulamanın yedeklerine ve dışa aktarmalarına konmaz.';

  @override
  String get exFieldVideo => 'Video bağlantısı';

  @override
  String get exFieldVideoHint => 'YouTube bağlantısı (isteğe bağlı)';

  @override
  String get exFieldMeasure => 'Ölçü';

  @override
  String get exMeasureWeight => 'Ağırlık × tekrar';

  @override
  String get exMeasureTime => 'Süre';

  @override
  String get exMeasureText => 'Metin';

  @override
  String get exMeasureWeightHelp => 'Ağırlık ve tekrar.';

  @override
  String get exMeasureTimeHelp => 'Tekrar yerine saniye, örn. plank.';

  @override
  String get exMeasureTextHelp =>
      'Ağırlık yerine bir kelime, örn. bir bandın rengi.';

  @override
  String get exMeasureChoice => 'Liste';

  @override
  String get exMeasureChoiceHelp =>
      'Her setin yükünü kendi listenden seç, örn. bant renkleri. Tekrarlar sayı olarak kalır.';

  @override
  String get choiceValues => 'Değerler, sırayla';

  @override
  String get choiceLaterIs => 'Listede aşağı indikçe';

  @override
  String get choiceHarder => 'Daha zor';

  @override
  String get choiceEasier => 'Daha kolay';

  @override
  String get choiceAdd => 'Değer ekle';

  @override
  String get choiceNewHint => 'Yeni değer, örn. Yeşil';

  @override
  String get choiceLabelHint => 'Ad';

  @override
  String choiceRemove(String label) {
    return 'Kaldır: $label';
  }

  @override
  String choiceColour(String label) {
    return '$label için renk';
  }

  @override
  String get choiceNoColour => 'Renk yok';

  @override
  String get choiceEmpty => 'Seçeceğin değerleri sırayla ekle.';

  @override
  String get choiceUseSaved => 'Liste kullan';

  @override
  String get choiceSave => 'Listeyi kaydet';

  @override
  String get choiceSaveTitle => 'Bu listeyi kaydet';

  @override
  String get choiceSaveBody =>
      'Kayıtlı listeler her planda kullanılabilir. Her plan kendi kopyasını tutar.';

  @override
  String get choiceSaveName => 'Liste adı';

  @override
  String choiceSaved(String name) {
    return '$name olarak kaydedildi';
  }

  @override
  String get choiceBuiltIn => 'Yerleşik';

  @override
  String get choiceYourLists => 'Listelerin';

  @override
  String get choiceResistanceBands => 'Direnç bantları (renkler)';

  @override
  String get choiceAssistanceBands => 'Destek bantları (renkler)';

  @override
  String choiceListSummary(int count, String direction) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count değer',
      one: '1 değer',
    );
    return '$_temp0 · $direction';
  }

  @override
  String get choiceHarderDown => 'aşağı indikçe daha zor';

  @override
  String get choiceEasierDown => 'aşağı indikçe daha kolay';

  @override
  String choiceDeleteSaved(String name) {
    return 'Sil: $name';
  }

  @override
  String get choicePick => 'Bir değer seç';

  @override
  String get choiceNoList =>
      'Bu egzersizin henüz listesi yok. Değerleri planda ekle.';

  @override
  String get choiceClear => 'Temizle';

  @override
  String choiceTip(int reps, String from, String value) {
    return 'Geçen sefer $from ile $reps tekrar: $value dene';
  }

  @override
  String get choiceRecordHardest => 'En zor değer';

  @override
  String get choiceRecordMostReps => 'Değere göre en çok tekrar';

  @override
  String get choiceProgressHint =>
      'Her antrenmanın en zor değeri; yukarısı daha zor.';

  @override
  String choiceRepsAt(int reps) {
    return '$reps tekrar';
  }

  @override
  String get exNameRequired => 'Egzersize bir ad ver';

  @override
  String get exVideoInvalid => 'Bu bir bağlantıya benzemiyor';

  @override
  String exDeleteTitle(String name) {
    return '$name silinsin mi?';
  }

  @override
  String get exDeleteBody =>
      'Egzersiz listesinden çıkar. Onu yaptığın antrenmanlar olduğu gibi kalır.';

  @override
  String get exEmptyTitle => 'Henüz egzersiz yok';

  @override
  String get exEmptyBody => 'Bir program içe aktar ya da özel egzersiz ekle.';

  @override
  String get exNoMatchTitle => 'Hiçbir şey bulunamadı';

  @override
  String get exNoMatchBody => 'Başka bir ad dene ya da filtreleri temizle.';

  @override
  String get exClearFilters => 'Filtreleri temizle';

  @override
  String get exWatchVideo => 'Videoyu izle';

  @override
  String get exOpenVideo => 'Videoyu aç';

  @override
  String get exCoachNote => 'Programdan';

  @override
  String get exAlternatives => 'Alternatifler';

  @override
  String get exNotes => 'Notlarım';

  @override
  String get exAddNote => 'Not ekle';

  @override
  String get exEditNote => 'Notu düzenle';

  @override
  String get exNoteHint => 'Koltuk yüksekliği, tutuş, dikkat edilecekler…';

  @override
  String get exNoNotes =>
      'Makine ayarlarını, tutuşunu ve ipuçlarını bir dahaki sefer için burada tut.';

  @override
  String get exNoteEdited => 'düzenlendi';

  @override
  String get exDeleteNote => 'Notu sil';

  @override
  String exShowAllNotes(int count) {
    return 'Hepsini göster ($count)';
  }

  @override
  String get exShowLess => 'Daha az göster';

  @override
  String get exRecords => 'Rekorlar';

  @override
  String get exRecordWeight => 'En yüksek ağırlık';

  @override
  String get exRecordOneRm => 'Tahmini 1RM';

  @override
  String get exRecordReps => 'En çok tekrar';

  @override
  String get exRecordVolume => 'En iyi hacim';

  @override
  String get exProgress => 'İlerleme';

  @override
  String get exChartOneRm => 'Tahmini 1RM';

  @override
  String get exChartTopSet => 'En iyi set';

  @override
  String get exChartVolume => 'Hacim';

  @override
  String get exChartNeedsData =>
      'Bir kez daha çalış, burada bir eğilim görünsün.';

  @override
  String get exChartNoData => 'Henüz ağırlık kaydedilmedi.';

  @override
  String get exHistory => 'Geçmiş';

  @override
  String get exNoHistoryTitle => 'Henüz çalışılmadı';

  @override
  String get exNoHistoryBody =>
      'Bu egzersizi kaydettiğinde her set burada görünür.';

  @override
  String get histViewWorkouts => 'Antrenmanlar';

  @override
  String get histViewCalendar => 'Takvim';

  @override
  String get histViewProgress => 'İlerleme';

  @override
  String get histThisWeek => 'Bu hafta';

  @override
  String get histThisMonth => 'Bu ay';

  @override
  String get histTotal => 'Toplam';

  @override
  String histRecords(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count rekor',
      one: '1 rekor',
    );
    return '$_temp0';
  }

  @override
  String get histUnfinished => 'Bitmedi';

  @override
  String get histEmptyTitle => 'Henüz antrenman yok';

  @override
  String get histEmptyBody =>
      'Bitirdiğin her antrenman setleri, rekorları ve zaman içindeki ilerlemenle burada görünür.';

  @override
  String get histEmptyImport => 'Eski antrenmanları içe aktar';

  @override
  String get histNoWorkoutThatDay => 'Bu günde antrenman yok.';

  @override
  String get histPrevMonth => 'Önceki ay';

  @override
  String get histNextMonth => 'Sonraki ay';

  @override
  String get histTrainingDays => 'Antrenman günleri';

  @override
  String get histPerWeek => 'Haftada gün';

  @override
  String get histStreak => 'Üst üste hafta';

  @override
  String get histExercisesTrained => 'Egzersizler';

  @override
  String get histWeeklyVolume => 'Haftalık hacim';

  @override
  String get histWeeklyVolumeSub => 'Ağırlık × tekrar, son 12 hafta';

  @override
  String get histConsistency => 'Düzenlilik';

  @override
  String get histConsistencySub => 'Haftada antrenman günü';

  @override
  String histDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count gün',
      one: '1 gün',
    );
    return '$_temp0';
  }

  @override
  String get histMuscleSets => 'Kas grubuna göre setler';

  @override
  String get histRangeThisWeek => 'Bu hafta';

  @override
  String get histRangeLastWeek => 'Geçen hafta';

  @override
  String get histRangeFourWeeks => '4 hafta';

  @override
  String get histMuscleFourWeeksSub => 'Son dört haftanın haftalık ortalaması';

  @override
  String get histMuscleNone => 'Bu dönemde set yok.';

  @override
  String get actTitle => 'Etkinlik';

  @override
  String get actWorkouts => 'Antrenmanlar';

  @override
  String get actPerWeek => 'Haftada';

  @override
  String get actCurrentRun => 'Şu anki seri';

  @override
  String get actLongestRun => 'En uzun seri';

  @override
  String actWeeks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'hafta üst üste',
      one: 'hafta üst üste',
    );
    return '$_temp0';
  }

  @override
  String get actYearEmpty => 'Bu yılda antrenman yok.';

  @override
  String get actTapDay =>
      'Antrenmanlarını görmek için haritada bir güne dokun.';

  @override
  String actDaySets(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count çalışma seti',
      one: '1 çalışma seti',
    );
    return '$_temp0';
  }

  @override
  String get actOlderYear => 'Önceki yıl';

  @override
  String get actNewerYear => 'Sonraki yıl';

  @override
  String get actLegendHint => 'Renk tonu çalışma setlerine göre';

  @override
  String get actLegendFewer => 'Azalt';

  @override
  String get actLegendMore => 'Artır';

  @override
  String actCardYear(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Bu yıl $count antrenman',
      one: 'Bu yıl 1 antrenman',
    );
    return '$_temp0';
  }

  @override
  String actCardRun(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Üst üste $count hafta',
      one: 'Üst üste 1 hafta',
      zero: 'Üst üste hafta yok',
    );
    return '$_temp0';
  }

  @override
  String get volTitle => 'Kas hacmi';

  @override
  String get volRangeCustom => 'Özel';

  @override
  String get volAveragePerWeek => 'haftalık ortalama';

  @override
  String get volMuscles => 'Kaslar';

  @override
  String get volSetsPerWeek => 'haftada set · öncekine göre';

  @override
  String get volRangeHint =>
      'Açık renkli bant haftada 10–20 seti gösterir; bir kasını büyütmek isteyen çoğu sporcu burada yer alır. Bu bir rehber, hüküm değil: sana uyan, antrenmanına bağlı.';

  @override
  String get volNotTrained => 'Bu dönemde çalışılmadı';

  @override
  String get volHowTitle => 'Setler nasıl sayılır';

  @override
  String get volHowBody =>
      'Bir çalışma seti, egzersizin ana kasları için bir set, yardımcı kaslar için yarım set sayılır. Drop setler ve öncekini sürdüren diğer setler yarım sayılır; ısınmalar sayılmaz. Tükenişe giden set de diğerleri gibi sayılır.';

  @override
  String get volLegendUnit => 'haftada set';

  @override
  String volSourcesTotal(String sets) {
    return 'Bu dönemde $sets set';
  }

  @override
  String get volSourcesNone => 'Bu dönemde bu kası çalıştıran bir şey yok.';

  @override
  String get volSourcesExercises => 'Egzersizler';

  @override
  String get volSourcesWorkouts => 'Antrenmanlar';

  @override
  String volSets(String sets) {
    return '$sets set';
  }

  @override
  String get volCardNone => 'Bu hafta henüz set yok.';

  @override
  String volCardTop(String muscles) {
    return 'Bu hafta: $muscles';
  }

  @override
  String get histDuration => 'Süre';

  @override
  String get histSetsLabel => 'Setler';

  @override
  String get histVolume => 'Hacim';

  @override
  String get histRecordsLabel => 'Rekorlar';

  @override
  String get histEditWorkout => 'Antrenmanı düzenle';

  @override
  String get histDeleteWorkout => 'Antrenmanı sil';

  @override
  String get histDeleteTitle => 'Bu antrenman silinsin mi?';

  @override
  String histDeleteBody(int sets) {
    return 'İçine kaydedilen tüm setler ($sets) de silinir. Bu geri alınamaz.';
  }

  @override
  String get histNotFound => 'Bu antrenman artık burada değil.';

  @override
  String get histNoteThatDay => 'O günün notu';

  @override
  String get histWorkoutDeleted => 'Antrenman silindi';

  @override
  String get tabExercises => 'Egzersizler';

  @override
  String get effortRir => 'RIR';

  @override
  String get effortRpe => 'RPE';

  @override
  String rpeTarget(String rpe) {
    return 'RPE $rpe';
  }

  @override
  String get editRpeTooltip => 'Efor hedefi (RPE)';

  @override
  String get editRpeNone => 'RPE yok';

  @override
  String get editRpeNoneLong => 'RPE hedefi yok';

  @override
  String get editRpeFailure => 'RPE 10 · tükenişe kadar';

  @override
  String tipDeloadBannerRpe(String rpe) {
    return 'Deload · RPE en çok $rpe. Bugün hafif git.';
  }

  @override
  String get genRpe => 'RPE hedefleri';

  @override
  String get smartTitle => 'Akıllı antrenman';

  @override
  String get smartTodayCard => 'Bugün ne çalışmalıyım?';

  @override
  String get smartTodayCardBody =>
      'Salonuna, hedefine ve toparlanmana göre bir antrenman';

  @override
  String get smartChoice => 'Bugün';

  @override
  String get smartChoiceAuto => 'Önerilen';

  @override
  String get smartChoiceMuscles => 'Kas seç';

  @override
  String get smartMusclesTitle => 'Çalışılacak kaslar';

  @override
  String get smartMusclesDone => 'Tamam';

  @override
  String get smartMusclesNone => 'Seçilmedi';

  @override
  String smartMusclesMore(String names, int count) {
    return '$names +$count';
  }

  @override
  String smartWhyAuto(String day) {
    return 'Önerilen $day: bu hafta en çok işi kalan dinlenmiş kaslar';
  }

  @override
  String smartWhySplit(String day) {
    return 'Günün: $day';
  }

  @override
  String get smartWhyMuscles => 'Seçtiğin kaslar';

  @override
  String smartTargetShort(int percent, int sets, int target) {
    return '%$percent · $sets/$target set';
  }

  @override
  String get smartTargetLegend =>
      'toparlanma yüzdesi · haftalık hedefe göre bu haftaki çalışma setleri';

  @override
  String smartEstimate(int minutes, int available) {
    return 'yaklaşık $minutes/$available dk';
  }

  @override
  String get smartSupersets =>
      'Süreye sığması için hareketler süperset olarak eşlendi';

  @override
  String smartLoad(String weight, String unit) {
    return '$weight $unit';
  }

  @override
  String get smartLoadProgression => 'sonraki adım';

  @override
  String get smartLoadMax => 'en iyi setinden';

  @override
  String get smartLoadRelated => 'benzer bir hareketten';

  @override
  String get smartLoadStarter => 'ilk kez, hafif başla';

  @override
  String smartFirstNote(String weight) {
    return 'İlk kez: $weight civarında başla ve yedekte iki tekrar bırakan bir ağırlık bul.';
  }

  @override
  String get smartActions => 'Egzersiz seçenekleri';

  @override
  String smartSupersetTag(String group) {
    return 'Süperset $group';
  }

  @override
  String get smartActionSets => 'Setleri değiştir';

  @override
  String get smartActionUp => 'Yukarı taşı';

  @override
  String get smartActionDown => 'Aşağı taşı';

  @override
  String get smartActionLess => 'Daha az öner';

  @override
  String get smartActionNever => 'Bir daha önerme';

  @override
  String get smartSetsTitle => 'Çalışma setleri';

  @override
  String get smartAdd => 'Egzersiz ekle';

  @override
  String get smartSaveRoutine => 'Rutin olarak kaydet';

  @override
  String get smartSaved => 'Rutinlerine kaydedildi';

  @override
  String smartLessDone(String name) {
    return '$name daha seyrek çıkacak';
  }

  @override
  String smartNeverDone(String name) {
    return '$name bir daha önerilmeyecek';
  }

  @override
  String get smartConditioning => 'Kondisyon';

  @override
  String smartConditioningLine(int minutes) {
    return 'Bitirişte $minutes dk kardiyo';
  }

  @override
  String get smartCardioWarmUp => 'Isınma kardiyosu';

  @override
  String smartCardioWarmUpLine(int minutes) {
    return 'Ağırlıktan önce $minutes dk kolay tempo';
  }

  @override
  String get smartCardioZone2 => '2. bölge bloğu';

  @override
  String smartCardioZone2Line(int minutes) {
    return 'Bitirişte 2. bölgede $minutes dk kolay tempo';
  }

  @override
  String get smartCardioAdd => 'Kardiyo ekle';

  @override
  String get smartCardioChoose => 'Bu antrenmanda kardiyo';

  @override
  String get smartCardioAuto => 'Hedefin için önerilen';

  @override
  String get smartCardioAutoHint => 'Hedefine ve zamanına göre seçildi';

  @override
  String get smartCardioWarmUpHint => 'İlk hareketten önce birkaç kolay dakika';

  @override
  String get smartCardioFinisherHint =>
      'Ağırlıktan sonra kısa ve zor; yorgun bacakları yormaz';

  @override
  String get smartCardioZone2Hint =>
      'Dayanıklılık ve yağ yakımı için 15–20 kolay dakika';

  @override
  String get smartCardioNone => 'Kardiyo yok';

  @override
  String get smartAdaptedTitle => 'Bugünkü program günü, bu salona uyarlandı';

  @override
  String smartAdaptedBody(String day, String program, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count egzersiz',
      one: '1 egzersiz',
    );
    return '$program, $day: aynı kaslar ve setler, $_temp0 bu salondakilere göre değiştirildi.';
  }

  @override
  String smartAdaptedPaused(String day, String program) {
    return '$program, $day: programın duraklatıldı, bu yüzden gün tek başına bir antrenman olarak yapılır.';
  }

  @override
  String smartAdaptedSwap(String from, String to) {
    return '$from → $to';
  }

  @override
  String get smartAdaptedStart => 'Uyarlanan günü başlat';

  @override
  String get smartProfileHint =>
      'Daha iyi antrenmanlar için hedefini ve deneyimini ayarla';

  @override
  String smartGoal(String goal) {
    return 'Hedef: $goal';
  }

  @override
  String smartWorkoutName(String title) {
    return 'Akıllı · $title';
  }

  @override
  String get profileTitle => 'Antrenman profili';

  @override
  String get profileGoal => 'Hedef';

  @override
  String get profileGoalLoseFat => 'Yağ yakmak';

  @override
  String get profileGoalGeneralFitness => 'Genel form';

  @override
  String get profileGoalBuildMuscle => 'Kas yapmak';

  @override
  String get profileGoalGetStronger => 'Güçlenmek';

  @override
  String get profileLevel => 'Deneyim';

  @override
  String get profileLevelBeginner => 'Başlangıç';

  @override
  String get profileLevelIntermediate => 'Orta';

  @override
  String get profileLevelAdvanced => 'İleri';

  @override
  String get profileDays => 'Haftada gün';

  @override
  String get profileMinutes => 'Alışılmış antrenman';

  @override
  String get profileSplit => 'Split';

  @override
  String get profileSplitAuto => 'Otomatik';

  @override
  String get profileSplitFullBody => 'Tüm vücut';

  @override
  String get profileSplitUpperLower => 'Üst / alt';

  @override
  String get profileSplitPushPullLegs => 'İtiş / çekiş / bacak';

  @override
  String profileSplitAutoHint(String split, int days) {
    return 'Otomatik, haftada $days günde şunu uygular: $split';
  }

  @override
  String get profileRir => 'Çalışma setlerinde efor hedefi';

  @override
  String get profileRirHint =>
      'Çalışma setleri hedef RIR (ya da RPE) alır. Isınmalar almaz.';

  @override
  String get profileVariety => 'Egzersiz çeşitliliği';

  @override
  String get profileVarietyLow => 'Düşük';

  @override
  String get profileVarietyMedium => 'Orta';

  @override
  String get profileVarietyHigh => 'Yüksek';

  @override
  String get profileVarietyHint =>
      'Düşük, alıştığın hareketleri korur; yüksek, antrenmandan antrenmana değiştirir';

  @override
  String get profileExercises => 'Egzersiz tercihleri';

  @override
  String get profileExercisesEmpty =>
      'Akıllı antrenmandaki egzersizleri işaretle: favori, daha seyrek ya da asla.';

  @override
  String get profilePrefFavorite => 'Favori';

  @override
  String get profilePrefLess => 'Daha seyrek';

  @override
  String get profilePrefNever => 'Asla';

  @override
  String get profilePrefClear => 'Tercih yok';

  @override
  String get profileSettingsGroup => 'Antrenman';

  @override
  String profileSettingsSubtitle(String goal, int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days gün',
      one: '1 gün',
    );
    return '$goal · haftada $_temp0';
  }

  @override
  String get settingsDistanceUnit => 'Mesafe birimi';

  @override
  String get settingsDistanceKm => 'Kilometre (km)';

  @override
  String get settingsDistanceMi => 'Mil (mi)';

  @override
  String get settingsWeightStep => 'Önerilen ağırlık adımı';

  @override
  String get settingsWeightStepUsual => 'Otomatik';

  @override
  String get settingsWeightStepHint =>
      'Önerilen ağırlıklar (ısınmalar, ilerleme, Akıllı antrenmanlar, saat) bu adıma yuvarlanır; yani 1 kg ile asla 17,5 kg denmez. Otomatik, salonunun ağırlıklarını, yoksa plakalarını, o da yoksa 2,5 kg (5 lb) kullanır. Salonunda listelenen ağırlıklar yine önceliklidir. İstediğin ağırlığı her zaman yazabilirsin ve kayıtların asla değişmez.';

  @override
  String get settingsDistanceHint =>
      'Mesafeler her zaman metre olarak saklanır. Bir birim seçene kadar ağırlık birimini izler.';

  @override
  String get settingsTrackEffort => 'Eforu izle (RIR/RPE)';

  @override
  String get settingsTrackEffortOn =>
      'Plan hedef koyduğunda çalışma setleri yedekteki tekrarı sorar.';

  @override
  String get settingsTrackEffortOff =>
      'Burada ve saatte efor sütunu, hedefi ya da sorusu yok. İlerleme tekrar ve ağırlığa göre gider. Daha önce kaydettiğin efor saklı kalır.';

  @override
  String get planEffortLabel => 'Efor takibi (RIR/RPE)';

  @override
  String get planEffortSetting => 'Ayarlar’daki gibi';

  @override
  String get planEffortOn => 'Açık';

  @override
  String get planEffortOff => 'Kapalı';

  @override
  String get planEffortSettingOnHelp =>
      'Ayarlar’ı izler; efor takibi orada açık.';

  @override
  String get planEffortSettingOffHelp =>
      'Ayarlar’ı izler; efor takibi orada kapalı.';

  @override
  String get planEffortOnHelp =>
      'Ayarlar ne derse desin, çalışma setleri burada eforu gösterir ve sorar.';

  @override
  String get planEffortOffHelp =>
      'Burada efor hedefi ya da sorusu yok; ilerleme tekrar ve ağırlığa göre gider. Ayarlanmış hedefler saklı kalır.';

  @override
  String get settingsEffortScale => 'Efor ölçeği';

  @override
  String get settingsEffortRir => 'RIR';

  @override
  String get settingsEffortRpe => 'RPE';

  @override
  String get settingsEffortHint =>
      'RIR yedekte kalan tekrarı sayar, RPE eforu 10 üzerinden puanlar: RPE, 10 eksi RIR’dir, yani RIR 2, RPE 8 olur. Değiştirmek yalnızca eforun gösterilişini ve yazılışını etkiler, kayıtlarını asla.';

  @override
  String get columnTime => 'Süre';

  @override
  String cardioPace(String pace, String unit) {
    return '$pace /$unit';
  }

  @override
  String cardioSpeed(String speed, String unit) {
    return '$speed $unit/sa';
  }

  @override
  String get cardioTimeHint => 'dd:ss';

  @override
  String get stopwatchStart => 'Kronometreyi başlat';

  @override
  String get stopwatchStop => 'Kronometreyi durdur';

  @override
  String get inputCardio => 'Kardiyo';

  @override
  String get inputDistance => 'Süre + mesafe';

  @override
  String get exMeasureDistance => 'Süre ve mesafe';

  @override
  String get exMeasureDistanceHelp =>
      'Koşu, bisiklet ya da kürek gibi kardiyo; tempo ve hız senin için hesaplanır.';

  @override
  String get editCardioTimeHint => 'Süre, örn. 20:00';

  @override
  String editDistanceHint(String unit) {
    return 'Mesafe ($unit)';
  }

  @override
  String get exRecordDistance => 'En uzak';

  @override
  String get exRecordDuration => 'En uzun süre';

  @override
  String get exRecordPace => 'En iyi tempo';

  @override
  String get exChartDistance => 'Mesafe';

  @override
  String get exChartDuration => 'Süre';

  @override
  String get exChartPace => 'Tempo';

  @override
  String get exChartNoCardio => 'Henüz süre ya da mesafe kaydedilmedi.';

  @override
  String get summaryDistance => 'Mesafe';

  @override
  String get summaryCardioTime => 'Kardiyo süresi';

  @override
  String get histDistance => 'Mesafe';

  @override
  String get webToolsTitle => 'MCP ve API';

  @override
  String get webToolsSubtitle =>
      'Web’de bir asistan bağla ya da API anahtarı oluştur';

  @override
  String get webToolsFailed =>
      'Web sayfası açılmadı. Çevrimiçi olunca yeniden dene.';

  @override
  String get cardioTitle => 'Kardiyo';

  @override
  String get cardioTodayTitle => 'Bugünkü kardiyo';

  @override
  String get cardioWeekTitle => 'Bu hafta';

  @override
  String get cardioProgressTitle => 'Kardiyo ilerlemesi';

  @override
  String get cardioStartSession => 'Seansı başlat';

  @override
  String get cardioOptional => 'İsteğe bağlı';

  @override
  String get cardioSettingsTitle => 'Kardiyo ayarları';

  @override
  String get cardioSettingsOpen => 'Kardiyo ayarları';

  @override
  String cardioSessionTitle(String type, String modality) {
    return '$type · $modality';
  }

  @override
  String cardioMinutes(int minutes) {
    return '$minutes dk';
  }

  @override
  String get cardioModRun => 'Açık havada koşu';

  @override
  String get cardioModTreadmill => 'Koşu bandı';

  @override
  String get cardioModRowing => 'Kürek makinesi';

  @override
  String get cardioModBike => 'Kondisyon bisikleti';

  @override
  String get cardioModAirBike => 'Air bike';

  @override
  String get cardioModElliptical => 'Eliptik';

  @override
  String get cardioModStairs => 'Merdiven makinesi';

  @override
  String get cardioModSkiErg => 'SkiErg';

  @override
  String get cardioModJumpRope => 'İp atlama';

  @override
  String get cardioModWalk => 'Yürüyüş';

  @override
  String get cardioTypeEasy => 'Kolay';

  @override
  String get cardioTypeLong => 'Uzun';

  @override
  String get cardioTypeTempo => 'Tempo';

  @override
  String get cardioTypeIntervals => 'İnterval';

  @override
  String get cardioTypeHills => 'Yokuş';

  @override
  String get cardioTypeHiit => 'HIIT';

  @override
  String get cardioTypeRecoveryWalk => 'Toparlanma yürüyüşü';

  @override
  String get cardioTypeRunWalk => 'Koş/yürü';

  @override
  String get cardioSegWarmup => 'Isınma';

  @override
  String get cardioSegSteady => 'Sabit tempo';

  @override
  String get cardioSegWork => 'Çalışma';

  @override
  String get cardioSegRecovery => 'Dinlenme';

  @override
  String get cardioSegCooldown => 'Soğuma';

  @override
  String get cardioSegRun => 'Koşu';

  @override
  String get cardioSegWalk => 'Yürüyüş';

  @override
  String cardioEffort(int effort) {
    return 'Efor $effort/10';
  }

  @override
  String cardioZone(int zone) {
    return '$zone. bölge';
  }

  @override
  String cardioIncline(String incline) {
    return 'Eğim %$incline';
  }

  @override
  String cardioRepeats(int count, String what) {
    return '$count × $what';
  }

  @override
  String get cardioWhyHard => 'Bu hafta sırada zor bir seans var.';

  @override
  String get cardioWhyEasy => 'Kolay aerobik çalışma tabanını kurar.';

  @override
  String get cardioWhyLegs =>
      'Bacakların ağırlıktan hâlâ yorgun; bu yüzden bugün kolay ve onları yormuyor.';

  @override
  String get cardioWhyBeforeKey =>
      'Önemli bir etkinlik yaklaşıyor; bu yüzden bugün kolay ve bacaklarını yormuyor.';

  @override
  String get cardioWhyPlanned => 'Bugünkü planında var.';

  @override
  String get cardioWhyAfterHard => 'Dün zordu, bu yüzden bugün kolay.';

  @override
  String get cardioWhyWeekDone => 'Bu haftanın kardiyosu tamam. Bu fazladan.';

  @override
  String get cardioWhyRunWalk => 'Koş/yürü planının sonraki adımı.';

  @override
  String get cardioPacesOwn => 'Son sonuçlarından tempolar';

  @override
  String get cardioPacesDefault =>
      'Bir koşu kaydedene kadar başlangıç tempoları';

  @override
  String get cardioByEffort =>
      'Efora göre git: tempo almak için mesafeli bir seans kaydet';

  @override
  String cardioWeekSessions(int done, int total) {
    return '$done/$total seans';
  }

  @override
  String cardioWeekMinutes(int done, int total) {
    return '$done/$total dk';
  }

  @override
  String cardioWeekStreak(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Bundan önce üst üste $count hafta',
      one: 'Bundan önce üst üste 1 hafta',
      zero: 'İlk hafta',
    );
    return '$_temp0';
  }

  @override
  String get cardioMixHard => 'Zor';

  @override
  String get cardioMixEasy => 'Kolay';

  @override
  String get cardioTrainOn => 'Şununla çalış';

  @override
  String get cardioSuggested => 'Önerilen';

  @override
  String get cardioGoal => 'Hedef';

  @override
  String get cardioGoalLoseFat => 'Yağ yakmak';

  @override
  String get cardioGoalFitness => 'Genel form';

  @override
  String get cardioGoalMuscle => 'Kas yapmak';

  @override
  String get cardioGoalStrength => 'Güçlenmek';

  @override
  String get cardioFocus => 'Koşu';

  @override
  String get cardioFocusKeepFit => 'Formda kal';

  @override
  String get cardioFocusBeginner => 'Koşmaya başla';

  @override
  String get cardioFocus5k => '5 km';

  @override
  String get cardioFocus10k => '10 km';

  @override
  String get cardioFavouriteAny => 'Fark etmez';

  @override
  String get cardioActivitiesIDo => 'Yaptığım etkinlikler';

  @override
  String get cardioActivitiesIDoLine =>
      'Yalnızca bunlar önerilir ve planlanır. Diğerlerini yine elle başlatabilirsin.';

  @override
  String get cardioActivitiesAll => 'Tümü';

  @override
  String cardioActivitiesAllBut(String name) {
    return 'Şunun dışında hepsi: $name';
  }

  @override
  String cardioActivitiesCount(int done, int all) {
    return '$done/$all';
  }

  @override
  String get cardioSettingsRowAll => 'Tüm etkinlikler';

  @override
  String cardioSettingsRowCount(int done, int all) {
    return '$done/$all etkinlik';
  }

  @override
  String get cardioSave => 'Kaydet';

  @override
  String cardioSegmentOf(int index, int total) {
    return '$index. bölüm / $total';
  }

  @override
  String cardioNextSegment(String what) {
    return 'Sırada: $what';
  }

  @override
  String get cardioLastSegment => 'Son bölüm';

  @override
  String get cardioTimerStart => 'Başla';

  @override
  String get cardioTimerPause => 'Duraklat';

  @override
  String get cardioTimerResume => 'Sürdür';

  @override
  String get cardioTimerNext => 'Sonraki';

  @override
  String get cardioTimerDone => 'Tüm bölümler tamam';

  @override
  String cardioTimerLeft(String time) {
    return '$time kaldı';
  }

  @override
  String cardioTimerGo(String distance) {
    return '$distance git';
  }

  @override
  String get cardioDetails => 'Ayrıntılar';

  @override
  String get cardioDetailsTitle => 'Kardiyo ayrıntıları';

  @override
  String get cardioDetailsFor => 'Kapsam';

  @override
  String get cardioWholeSession => 'Tüm seans';

  @override
  String cardioSegmentNumber(int index) {
    return '$index. bölüm';
  }

  @override
  String get cardioInclineField => 'Eğim %';

  @override
  String get cardioLevelField => 'Seviye';

  @override
  String get cardioCadenceField => 'Kadans';

  @override
  String get cardioStrokeRateField => 'Çekiş hızı';

  @override
  String get cardioHeartRateField => 'Ort. nabız';

  @override
  String get cardioCaloriesField => 'Kalori';

  @override
  String get cardioDetailsSaved => 'Ayrıntılar kaydedildi';

  @override
  String get cardioStatsTime => 'Haftalık süre';

  @override
  String get cardioStatsDistance => 'Haftalık mesafe';

  @override
  String get cardioStatsPace => 'Tempo';

  @override
  String get cardioStatsBest => 'En iyi dereceler';

  @override
  String get cardioStatsLongest => 'En uzun';

  @override
  String get cardioStatsFarthest => 'En uzak';

  @override
  String get cardioStatsByModality => 'Türe göre';

  @override
  String cardioStatsSessions(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count seans',
      one: '1 seans',
    );
    return '$_temp0';
  }

  @override
  String get cardioNoHistory => 'Henüz kardiyo yok';

  @override
  String get cardioNoHistoryBody =>
      'Bugünkü seansı yap, ilerlemen burada görünsün.';

  @override
  String cardioHistoryCardLine(int minutes) {
    return 'Bu hafta $minutes dk kardiyo';
  }

  @override
  String get cardioHistoryCardNone => 'Bu hafta henüz kardiyo yok';

  @override
  String cardioDistanceLabel(String distance) {
    return '$distance';
  }

  @override
  String get cardioHalfMarathon => 'Yarı maraton';

  @override
  String get cardioStartFailed => 'Seans başlatılamadı';

  @override
  String get cardioModSwim => 'Yüzme';

  @override
  String get cardioModCycle => 'Açık havada bisiklet';

  @override
  String get cardioModHike => 'Doğa yürüyüşü';

  @override
  String get cardioModOther => 'Diğer etkinlik';

  @override
  String get cardioPacesDefaultSwim =>
      'Bir yüzme kaydedene kadar başlangıç tempoları';

  @override
  String get cardioElevationField => 'Yükselti kazancı (m)';

  @override
  String get cardioPoolField => 'Havuz uzunluğu (m)';

  @override
  String get cardioLapsField => 'Havuz boyu';

  @override
  String get cardioStrokeField => 'Stil';

  @override
  String get cardioEffortField => 'Efor (1–10)';

  @override
  String get cardioStrokeFreestyle => 'Serbest';

  @override
  String get cardioStrokeBreaststroke => 'Kurbağalama';

  @override
  String get cardioStrokeBackstroke => 'Sırtüstü';

  @override
  String get cardioStrokeButterfly => 'Kelebek';

  @override
  String get cardioStrokeMixed => 'Karışık';

  @override
  String get cardioLogSession => 'Seans kaydet';

  @override
  String get cardioLogTitle => 'Seans kaydet';

  @override
  String get cardioLogActivity => 'Etkinlik';

  @override
  String get cardioLogName => 'Ne yaptın?';

  @override
  String get cardioLogNameHint => 'Futbol, tenis, yoga, tırmanış…';

  @override
  String get cardioLogTime => 'Süre (dakika ya da 1:05:00)';

  @override
  String cardioLogDistance(String unit) {
    return 'Mesafe ($unit)';
  }

  @override
  String get cardioLogToday => 'Bugün';

  @override
  String get cardioLogYesterday => 'Dün';

  @override
  String get cardioLogMissing => 'Ne kadar sürdüğünü gir.';

  @override
  String get cardioLogNameMissing => 'Etkinliğe ad ver.';

  @override
  String cardioLogSaved(String name) {
    return '$name kaydedildi';
  }

  @override
  String get cardioLogFailed => 'Seans kaydedilemedi. Yeniden dene.';

  @override
  String get tipDeloadBannerPlain => 'Deload · bugün hafif git.';

  @override
  String tipIntroBanner(String rir) {
    return 'Giriş haftası · RIR $rir ya da fazlası. Tükenişten iyice uzak dur.';
  }

  @override
  String tipIntroBannerRpe(String rpe) {
    return 'Giriş haftası · RPE en çok $rpe. Tükenişten iyice uzak dur.';
  }

  @override
  String get tipIntroBannerPlain =>
      'Giriş haftası · tükenişten iyice uzak dur.';

  @override
  String get tipIntro => 'giriş haftası, artış yok';

  @override
  String rirAtLeast(String rir) {
    return 'RIR $rir+';
  }

  @override
  String rpeAtMost(String rpe) {
    return 'RPE ≤$rpe';
  }

  @override
  String get weekKindTitle => 'Hafta türü';

  @override
  String get weekKindNormal => 'Normal';

  @override
  String get weekKindIntro => 'Giriş';

  @override
  String get weekKindDeload => 'Deload';

  @override
  String get weekKindNormalHelp =>
      'Planın efor hedeflerine göre çalış. İlerleme izlenir.';

  @override
  String get weekKindIntroHelp =>
      'Kolay bir ilk hafta. Efor hedefinin iyice altında kal; hiçbir şey eksik sayılmaz ve ağırlıklar artmaz.';

  @override
  String get weekKindDeloadHelp =>
      'Toparlanmak için daha hafif bir hafta. Ağırlıklar düşer; hiçbir şey eksik ya da geri adım sayılmaz.';

  @override
  String get weekKindLooksLighter =>
      'Bu haftanın hedefleri önceki haftadan daha hafif. Deload mu?';

  @override
  String weekKindThisWeek(String unit) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'döngü',
      'other': 'hafta',
    });
    return 'Bu $_temp0';
  }

  @override
  String get historyIntroWeekNote =>
      'Giriş haftasında yapıldı: ilerleme sayılmaz.';

  @override
  String get historyDeloadWeekNote =>
      'Deload haftasında yapıldı: ilerleme sayılmaz.';

  @override
  String weeklyProgressEasy(String kind) {
    return 'Hafta türü: $kind';
  }

  @override
  String get editLoggedSet => 'Seti düzenle';

  @override
  String get gpsTrack => 'GPS ile izle';

  @override
  String get gpsTrackWhy =>
      'Mesafeyi ölçer ve rotanı çizer. Konumun yalnızca bu seans kaydedilirken okunur ve rota bu telefonda kalır.';

  @override
  String get gpsAskFailed => 'GPS ile izlemek için konum erişimi gerekli.';

  @override
  String get gpsDenied =>
      'Sore Today için konum erişimi kapalı. Ayarlar’dan izin ver ya da mesafeyi elle kaydet.';

  @override
  String get gpsReduced =>
      'Tam Konum kapalı, bu yüzden rota çok sapar. Ayarlar’dan aç ya da mesafeyi elle kaydet.';

  @override
  String get gpsServicesOff =>
      'Bu telefonda Konum Servisleri kapalı. Ayarlar’dan aç ya da mesafeyi elle kaydet.';

  @override
  String get gpsNoBackground =>
      'Bu telefon ekran kilitliyken rotayı kaydetmez. Sore Today’i açık tut ya da mesafeyi elle kaydet.';

  @override
  String get gpsLost =>
      'GPS durdu: konum erişimi kapatıldı. Gerisini elle kaydet.';

  @override
  String get gpsOpenSettings => 'Ayarları aç';

  @override
  String get gpsByHand => 'Elle kaydet';

  @override
  String get gpsAutoPause => 'Durunca otomatik duraklat';

  @override
  String get gpsAutoPaused => 'Otomatik duraklatıldı';

  @override
  String get gpsWaiting => 'GPS bekleniyor…';

  @override
  String get gpsWeak => 'GPS sinyali zayıf';

  @override
  String get gpsOk => 'GPS';

  @override
  String get gpsDistance => 'Mesafe';

  @override
  String get gpsMovingTime => 'Hareket süresi';

  @override
  String get gpsPace => 'Tempo';

  @override
  String get gpsAvgPace => 'Ort. tempo';

  @override
  String get gpsSpeed => 'Hız';

  @override
  String get gpsAvgSpeed => 'Ort. hız';

  @override
  String get gpsClimb => 'Tırmanış';

  @override
  String gpsMeters(int meters) {
    return '$meters m';
  }

  @override
  String gpsToGo(String distance) {
    return '$distance kaldı';
  }

  @override
  String get gpsNotificationTitle => 'Rotan kaydediliyor';

  @override
  String get gpsNotificationText =>
      'Sore Today, etkinliğin için GPS kullanıyor.';

  @override
  String get gpsRoute => 'Rota';

  @override
  String get gpsSplits => 'Ara süreler';

  @override
  String gpsSplitKm(int number) {
    return 'Km $number';
  }

  @override
  String gpsSplitMile(int number) {
    return 'Mil $number';
  }

  @override
  String get gpsRoutesTitle => 'GPS rotaları';

  @override
  String gpsRoutesHint(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Bu telefonda $count rota',
      one: 'Bu telefonda 1 rota',
      zero: 'Bu telefonda rota yok',
    );
    return '$_temp0. Yalnızca mesafe, süre, tırmanış ve ara süreler eşitlenir.';
  }

  @override
  String get gpsDeleteRoutes => 'Tüm rotaları sil';

  @override
  String get gpsDeleteRoutesBody =>
      'Etkinliklerinin haritaları bu telefondan kalıcı olarak silinir. Mesafe, süre, tırmanış ve ara süreler geçmişinde kalır.';

  @override
  String get gpsRoutesInBackup => 'Rotaları yedeklere ekle';

  @override
  String get gpsRoutesInBackupHint =>
      'Kapalı: yedek mesafeyi, süreyi, tırmanışı ve ara süreleri tutar, nereye gittiğini tutmaz.';

  @override
  String get heartRateTitle => 'Nabız';

  @override
  String get heartZonesTitle => 'Nabız bölgeleri';

  @override
  String get heartZonesAutomatic => 'Otomatik';

  @override
  String get heartZonesManual => 'Kendi bölgelerin';

  @override
  String get heartZonesUnknown => 'Henüz bilinmiyor';

  @override
  String get heartZonesUnknownHint =>
      'Dinlenik nabzın için Apple Health’i bağla ve doğum yılını ya da maksimum nabzını ekle.';

  @override
  String heartZonesZone2(String range) {
    return '2. bölge: $range';
  }

  @override
  String heartZoneName(int zone) {
    return '$zone. bölge';
  }

  @override
  String get heartZonesFrom => 'Hesaplama kaynağı';

  @override
  String get heartZonesBirthYear => 'Doğum yılı';

  @override
  String get heartZonesMax => 'Maksimum nabız';

  @override
  String get heartZonesMaxHint => 'Boş: yaşından tahmin edilir.';

  @override
  String get heartZonesOwn => 'Kendi bölgelerin';

  @override
  String get heartZonesOwnHint =>
      '2–5. bölgelerin dakikadaki en düşük atımı, örn. 133,146,159,172. Boş: otomatik.';

  @override
  String get heartZoneAlerts => 'Apple Watch’ta bölge uyarıları';

  @override
  String get heartZoneAlertsHint =>
      'Bir bölümün hedef bölgesinin dışında 20 saniye geçince bileğine dokunuş.';

  @override
  String get devicesTitle => 'Cihazlar';

  @override
  String get devicesSignalLive => 'Cihazlar: canlı';

  @override
  String get devicesSignalTrouble => 'Cihazlar: yanıt vermiyor';

  @override
  String get devicesSignalOff => 'Cihazlar: bağlı değil';

  @override
  String get devicesWatch => 'Apple Watch';

  @override
  String get devicesWatchUses => 'Setlerin ve dinlenme sayacı';

  @override
  String get devicesWatchUsesHeart => 'Setlerin, dinlenme sayacı ve nabız';

  @override
  String get devicesStrapUses => 'Nabız';

  @override
  String get devicesStrapUsesWatch => 'Nabız, saatinde de';

  @override
  String get devicesLive => 'Canlı';

  @override
  String get devicesNotResponding => 'Yanıt vermiyor';

  @override
  String get devicesNotRespondingHint =>
      'Saat uygulaması kapalı ya da saat menzil dışında veya bileğinde değil. Orada kaydettiklerin bağlantı gelince ulaşır.';

  @override
  String get devicesNotOpen => 'Açık değil';

  @override
  String get devicesNotOpenHint =>
      'Bu antrenmanı orada izlemek için saatindeki uygulamayı aç.';

  @override
  String get devicesConnecting => 'Bağlanıyor…';

  @override
  String get devicesNoHeartRate => 'Nabız yok';

  @override
  String get devicesNoHeartRateHint =>
      'Bağlı ama nabız gelmiyor. Temas yüzeylerini ıslat ve bandın iyi oturduğunu kontrol et.';

  @override
  String get devicesLost => 'Bağlantı koptu';

  @override
  String get devicesLostHint =>
      'Kendiliğinden yeniden bağlanır. Bandı takılı ve telefonuna yakın tut.';

  @override
  String devicesBpm(int bpm) {
    return '$bpm bpm';
  }

  @override
  String devicesBattery(int percent) {
    return 'Pil %$percent';
  }

  @override
  String get devicesOpenOnWatch => 'Saatte aç';

  @override
  String get devicesOpenAsked => 'Saatten antrenmanı açması istendi.';

  @override
  String get devicesOpenFailed => 'Saate ulaşılamadı.';

  @override
  String get devicesStrapSettings => 'Nabız ayarları';

  @override
  String get watchLiveTitle => 'Apple Watch’tan canlı';

  @override
  String get watchLiveWaiting => 'Apple Watch bekleniyor…';

  @override
  String get watchLivePause => 'Duraklat';

  @override
  String get watchLiveResume => 'Sürdür';

  @override
  String get watchLiveNext => 'Sonraki bölüm';

  @override
  String get watchLiveEnd => 'Bitir';

  @override
  String watchLiveZone(int zone) {
    return '$zone. BÖLGE';
  }

  @override
  String watchLiveLeft(String amount) {
    return '$amount kaldı';
  }

  @override
  String watchLiveOf(int segment, int segments) {
    return '$segment/$segments';
  }

  @override
  String get watchLivePaused => 'Duraklatıldı';

  @override
  String get watchLiveEstimate => 'tah.';

  @override
  String get cardioStatsZones => 'Nabız bölgelerinde süre';

  @override
  String cardioStatsOnTarget(int percent) {
    return 'Planlanan bölge süresinin %$percent kadarı hedefte';
  }

  @override
  String get heartRateSourceTitle => 'Nabız kaynağı';

  @override
  String get heartRateSourceAutomatic => 'Otomatik';

  @override
  String get heartRateSourceWatch => 'Apple Watch';

  @override
  String get heartRateSourceStrap => 'Bluetooth bant';

  @override
  String get heartRateSourceNone => 'Yok';

  @override
  String heartRateUsingStrap(String strap) {
    return '$strap kullanılıyor; bant çıkarılınca Apple Watch';
  }

  @override
  String get heartRateUsingWatch =>
      'Apple Watch kullanılıyor; burada eşlenen bant önceliklidir';

  @override
  String get heartRateUsingWatchOnly =>
      'Bant takılı olsa bile yalnızca Apple Watch';

  @override
  String heartRateUsingStrapOnly(String strap) {
    return 'Yalnızca $strap; çıkarılınca nabız yok';
  }

  @override
  String get heartRateNoStrap => 'Aşağıdan bir bant eşle';

  @override
  String get heartRateUsingNone => 'Antrenmanlarda nabız yok';

  @override
  String get strapTitle => 'Bluetooth bant';

  @override
  String get strapForget => 'Unut';

  @override
  String get strapFind => 'Bant bul';

  @override
  String get strapFindHint =>
      'Polar, Garmin, Wahoo ya da standart herhangi bir nabız bandı';

  @override
  String get strapConnected => 'Bağlı';

  @override
  String get strapConnecting => 'Bağlanıyor…';

  @override
  String get strapDisconnected => 'Bağlı değil';

  @override
  String get strapNotUsed => 'Kullanılmıyor';

  @override
  String get strapScanFailed =>
      'Bluetooth kapalı ya da Sore Today için izin verilmedi';

  @override
  String get strapSearching => 'Aranıyor… uyanması için bandı tak';

  @override
  String get strapTapToPair => 'Eşlemek için bandına dokun';

  @override
  String strapSignal(int bars) {
    return 'Sinyal $bars/4';
  }

  @override
  String get watchConflictTitle => 'Apple Watch’tan antrenman';

  @override
  String watchConflictBody(String name) {
    return 'Bu telefonda başka bir antrenman açıkken saatin şunu başlattı: $name. İki antrenman da kalsın mı, yoksa saatin setleri burada açık olana mı eklensin?';
  }

  @override
  String get watchConflictKeepBoth => 'İkisi de kalsın';

  @override
  String get watchConflictMerge => 'Birleştir';

  @override
  String get cardioChooseActivity => 'Etkinlik seç';

  @override
  String get cardioChooseActivityLine =>
      'Herhangi bir etkinlik, hedefli ya da serbest';

  @override
  String cardioGroupAtGym(String gym) {
    return 'Salon: $gym';
  }

  @override
  String get cardioGroupMachines => 'Makineler';

  @override
  String get cardioGroupNoEquipment => 'Ekipman gerekmez';

  @override
  String get cardioGroupElsewhere => 'Bu salonda yok';

  @override
  String get cardioGroupSkipped => 'Etkinliklerin arasında yok';

  @override
  String get cardioGroupElsewhereLine =>
      'Yine de sunulur, başka bir yerde olduğunda diye';

  @override
  String get cardioGoalTitle => 'Hedef';

  @override
  String get cardioGoalNone => 'Hedef yok';

  @override
  String get cardioGoalTime => 'Süre';

  @override
  String get cardioGoalDistance => 'Mesafe';

  @override
  String get cardioGoalNoneLine => 'Sen bitirene kadar sürer.';

  @override
  String get cardioGoalCustom => 'Özel';

  @override
  String get cardioGoalMinutesField => 'Dakika';

  @override
  String cardioGoalDistanceField(String unit) {
    return 'Mesafe ($unit)';
  }

  @override
  String get cardioGoalInvalid => 'Sıfırdan büyük bir sayı gir.';

  @override
  String get cardioGoalStart => 'Başla';

  @override
  String get cardioGoalUnmeasuredLine =>
      'Burada mesafeyi ölçen bir şey yok: makinen gösterince bitir.';

  @override
  String cardioFreeName(String activity, String goal) {
    return '$activity · $goal';
  }

  @override
  String cardioGoalOf(String goal) {
    return 'Hedef $goal';
  }

  @override
  String get cardioGoalOpenLive => 'Hedef yok: istediğinde bitir';

  @override
  String get cardioGoalReached => 'Hedefe ulaşıldı. Devam et ya da bitir.';

  @override
  String get cardioGoalElapsed => 'Geçen süre';

  @override
  String get cardioTimerFinish => 'Bitir';

  @override
  String get cardioGoalDone => 'Seans tamam. Kaydetmek için antrenmanı bitir.';

  @override
  String get cardioSuggestedToday => 'Bugün için önerilen';

  @override
  String get cardioActivitiesTitle => 'Etkinlik başlat';

  @override
  String get cardioActivitiesLine =>
      'Serbest git, hedef koy ya da uygulama yönlendirsin.';

  @override
  String get cardioMoreActivities => 'Daha fazla etkinlik';

  @override
  String get cardioFewerActivities => 'Daha az etkinlik';

  @override
  String get cardioWayJustGo => 'Serbest git';

  @override
  String get cardioWayGoal => 'Hedef koy';

  @override
  String get cardioWayGuided => 'Kur';

  @override
  String get cardioJustGoLine =>
      'Şimdi başlar. Uygulama yalnızca süreni, mesafeni ve nabzını ölçer.';

  @override
  String get cardioJustGoLineNoDistance =>
      'Şimdi başlar. Uygulama yalnızca süreni ve nabzını ölçer.';

  @override
  String get cardioGoalWayLine =>
      'Kalanı gösterir. Tutulacak tempo ya da bölge yok.';

  @override
  String get cardioGuidedShorter => 'Daha kısa';

  @override
  String get cardioGuidedLonger => 'Daha uzun';

  @override
  String get cardioIntentFatBurn => 'Yağ yakımı';

  @override
  String get cardioIntentEndurance => 'Dayanıklılık';

  @override
  String get cardioIntentTempo => 'Tempo';

  @override
  String get cardioIntentIntervals => 'İnterval';

  @override
  String cardioRangeBpm(int low, int high) {
    return '$low–$high bpm';
  }

  @override
  String cardioRangeUpTo(int high) {
    return 'En çok $high bpm';
  }

  @override
  String cardioRangeFrom(int low) {
    return '$low bpm ve üstü';
  }

  @override
  String get cardioTalkFull => 'Tam cümlelerle konuşabilirsin';

  @override
  String get cardioTalkShort => 'Kısa cümlelerle konuşabilirsin';

  @override
  String get cardioTalkFew => 'Bir seferde yalnızca birkaç kelime';

  @override
  String get cardioTalkNone => 'Konuşamayacak kadar zor';

  @override
  String get cardioRangeWordsNote =>
      'Nabız kaynağı ya da bölgelerin yoksa her aralık, nasıl hissettirdiğiyle anlatılır.';

  @override
  String cardioGuidedName(String intent, int minutes) {
    return '$intent · $minutes dk';
  }

  @override
  String get builderStartFrom => 'Şununla başla';

  @override
  String get builderTemplateCustom => 'Özel';

  @override
  String get builderBlocks => 'Bloklar';

  @override
  String builderTotal(String time) {
    return 'Toplam $time';
  }

  @override
  String get builderAddBlock => 'Blok ekle';

  @override
  String get builderIntervalSet => 'İnterval seti';

  @override
  String builderIntervalTitle(int rounds, String work, String rest) {
    return '$rounds × $work / $rest';
  }

  @override
  String get builderWork => 'Çalışma';

  @override
  String get builderRest => 'Dinlenme';

  @override
  String get builderRounds => 'Turlar';

  @override
  String get builderFewerRounds => 'Turu azalt';

  @override
  String get builderMoreRounds => 'Turu artır';

  @override
  String get builderRestAfterLast => 'Son turdan sonra dinlenme';

  @override
  String get builderByTime => 'Süre';

  @override
  String get builderByDistance => 'Mesafe';

  @override
  String get builderTarget => 'Hedef';

  @override
  String builderZone(int zone) {
    return '$zone. bölge';
  }

  @override
  String builderZones(int from, int to) {
    return '$from–$to. bölgeler';
  }

  @override
  String builderZoneChip(int zone) {
    return 'B$zone';
  }

  @override
  String builderZonesChip(int from, int to) {
    return 'B$from–$to';
  }

  @override
  String get builderDone => 'Tamam';

  @override
  String get builderRemoveBlock => 'Bloğu kaldır';

  @override
  String builderBlockRemoved(String block) {
    return '$block kaldırıldı';
  }

  @override
  String get builderReorder => 'Sıralamak için sürükle';

  @override
  String get builderEmpty => 'Seansı kurmak için blok ekle.';

  @override
  String get builderSaveRoutine => 'Rutin olarak kaydet';

  @override
  String builderRoutineSaved(String name) {
    return '$name rutinlere kaydedildi';
  }

  @override
  String get builderEditSession => 'Seansı düzenle';

  @override
  String get builderEditTitle => 'Kardiyo seansı';

  @override
  String get builderReadinessLow =>
      'Hazırlığın bugün düşük: Yağ yakımı ve daha kısa bir seans seçildi. Yine de her şablonu kullanabilirsin.';

  @override
  String get cardioTargetLabel => 'Hedef aralık';

  @override
  String get cardioTargetIn => 'Aralıkta';

  @override
  String get cardioTargetBelow => 'Aralığın altında: hızlan';

  @override
  String get cardioTargetAbove => 'Aralığın üstünde: yavaşla';

  @override
  String get cardioTargetNoHeart => 'Henüz nabız yok';

  @override
  String cardioSegmentLeft(String time) {
    return '$time kaldı';
  }

  @override
  String get cardioStrokeNotSet => 'Ayarlanmadı';

  @override
  String get cardioStrokeTitle => 'Stil';

  @override
  String get cardioStatsActivity => 'Etkinlik';

  @override
  String summaryInRange(String intent, int inRange, int total) {
    return '$intent: $inRange/$total dk aralıkta';
  }

  @override
  String get pgGoalEyebrow => 'Hedefin';

  @override
  String get pgGoalNone => 'Hedef seç';

  @override
  String get pgGoalNoneHint => 'İlerleme, hedefin için önemli olanı öne koyar.';

  @override
  String get pgGoalHintBuildMuscle =>
      'Büyüyen ve duraklayan kaslar önce gelir.';

  @override
  String get pgGoalHintGetStronger =>
      'Ana hareketlerin ve gidişatları önce gelir.';

  @override
  String get pgGoalHintLoseFat =>
      'Vücut ağırlığı ve korunan kuvvet önce gelir.';

  @override
  String get pgGoalHintGeneralFitness => 'Düzenlilik ve kardiyo önce gelir.';

  @override
  String get pgGoalChange => 'Değiştir';

  @override
  String get pgGoalPick => 'Seç';

  @override
  String get pvOverview => 'Genel bakış';

  @override
  String get pvHistory => 'Geçmiş';

  @override
  String get pvFirstTitle => 'İlerlemen burada görünür';

  @override
  String get pvFirstBody =>
      'Birkaç antrenmandan sonra hangi kasların büyüdüğünü, temel hareketlerinin gidişatını ve haftalık setlerini görürsün.';

  @override
  String get pvFirstAction => 'İlk antrenmanını başlat';

  @override
  String get pvNotEnough => 'Henüz yeterli veri yok';

  @override
  String get pvNotEnoughMuscle =>
      'Bir kas, hareketleri son iki 4 haftalık dönemin ikisinde de yapılınca görünür.';

  @override
  String get pvNotEnoughStrength =>
      'Temel hareketlerin, her biri son iki 4 haftalık dönemin ikisinde de birkaç kez yapılınca görünür.';

  @override
  String get pvNotEnoughWeight =>
      'Kilonun nereye gittiğini görmek için iki hafta içinde birkaç kez tartıl.';

  @override
  String get pvNotEnoughTraining =>
      'Önceki haftalarla karşılaştırmak için birkaç hafta daha çalış.';

  @override
  String get pvNothingRecent => '4 haftadır antrenman yok';

  @override
  String get pvNothingRecentBody =>
      'Bir tane başlat, sayıların buradan devam etsin.';

  @override
  String get pvMuscleGrowing => 'Büyüyorsun';

  @override
  String pvMuscleGrowingBody(int up, int assessed) {
    return '$assessed kastan $up tanesinde daha çok ağırlık ya da tekrar.';
  }

  @override
  String get pvMuscleHolding => 'Sabit gidiyor';

  @override
  String pvMuscleHoldingBody(int up, int assessed) {
    return '$assessed kastan $up tanesi yükseldi; çoğu sayılarını korudu.';
  }

  @override
  String get pvMuscleSlipping => 'Bazı kaslar geriledi';

  @override
  String pvMuscleSlippingBody(int down, int assessed) {
    return '$assessed kastan $down tanesi düştü. Hangileri ve neden, Kuvvet bölümünde.';
  }

  @override
  String get pvStrengthUp => 'Güçleniyorsun';

  @override
  String pvStrengthUpBody(String change) {
    return 'Temel hareketlerin önceki 4 haftaya göre yükseldi: $change.';
  }

  @override
  String get pvStrengthHolding => 'Kuvvetin korunuyor';

  @override
  String pvStrengthHoldingBody(String change) {
    return 'Temel hareketlerindeki değişim $change; normal günlük oynama içinde.';
  }

  @override
  String get pvStrengthDown => 'Hareketlerin düştü';

  @override
  String pvStrengthDownBody(String change) {
    return 'Temel hareketlerinin önceki 4 haftaya göre değişimi: $change.';
  }

  @override
  String get pvLosingKept => 'Kilo veriyorsun, kuvvet korundu';

  @override
  String pvLosingKeptBody(String rate) {
    return 'Haftada $rate ve temel hareketlerin korundu.';
  }

  @override
  String get pvLosingSlipping => 'Kilo veriyorsun, hareketler geriliyor';

  @override
  String pvLosingSlippingBody(String rate) {
    return 'Haftada $rate ama temel hareketlerin düştü.';
  }

  @override
  String get pvLosing => 'Kilo veriyorsun';

  @override
  String pvLosingBody(String rate) {
    return 'Haftada $rate. Birkaç tane olunca temel hareketlerin burada görünür.';
  }

  @override
  String get pvWeightHolding => 'Kilon sabit';

  @override
  String get pvWeightGoingUp => 'Kilon artıyor';

  @override
  String pvWeightRateBody(String rate) {
    return 'Son 4 haftada, haftada $rate.';
  }

  @override
  String get pvTrainingMore => 'Daha sık çalışıyorsun';

  @override
  String get pvTrainingSteady => 'Düzenli çalışıyorsun';

  @override
  String get pvTrainingLess => 'Daha seyrek çalışıyorsun';

  @override
  String get pvTrainingBody =>
      'Son 4 haftanın antrenman günleri, önceki 4 haftaya göre.';

  @override
  String pvFigWorkouts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'antrenman',
      one: 'antrenman',
    );
    return '$_temp0';
  }

  @override
  String get pvFigHardSets => 'zor set';

  @override
  String pvFigRecords(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'rekor',
      one: 'rekor',
    );
    return '$_temp0';
  }

  @override
  String get pvFigBodyWeight => 'vücut ağırlığı';

  @override
  String get pvFigPerWeek => 'haftada';

  @override
  String get pvWeeklyTitle => 'Haftada antrenman günü';

  @override
  String get pvWeeklySub => 'Son 8 hafta';

  @override
  String pvWeeklyStreak(int count) {
    return 'Son 8 hafta · üst üste $count hafta';
  }

  @override
  String get pvStrength => 'Kuvvet';

  @override
  String pvMusclesUp(int up, int assessed) {
    return '$assessed kastan $up tanesi yükseldi';
  }

  @override
  String pvBestGain(String muscle, String change) {
    return 'En iyi artış: $muscle $change';
  }

  @override
  String pvMuscleWentDown(String muscle, String change) {
    return '$muscle düştü: $change.';
  }

  @override
  String get pvStrengthWindow => 'Son 4 hafta, önceki 4 haftaya göre';

  @override
  String get pvBody => 'Vücut';

  @override
  String get pvNoWeighIns => 'Henüz tartı yok';

  @override
  String get pvNoWeighInsSub => 'Eğilimi görmek için kilonu kaydet';

  @override
  String get pvLogWeight => 'Kilonu kaydet';

  @override
  String pvRateAWeek(String rate) {
    return 'haftada $rate';
  }

  @override
  String get pvRateUnknown => 'Birkaç tartı daha eğilimi gösterir';

  @override
  String get pvCardio => 'Kardiyo';

  @override
  String pvCardioMinutes(int minutes) {
    return 'Bu hafta $minutes dk';
  }

  @override
  String get pvCardioNone => 'Bu hafta kardiyo yok';

  @override
  String get pvCardioSub => 'Haftalık dakika, son 8 hafta';

  @override
  String get pvMore => 'Artır';

  @override
  String get pvRecovery => 'Toparlanma';

  @override
  String get pvRecoverySub => 'Her kas ne kadar dinlenmiş';

  @override
  String get pvRecords => 'Rekorlar';

  @override
  String pvRecordsSub(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Son 4 haftada $count',
      one: 'Son 4 haftada 1',
      zero: 'Son 4 haftada yok',
    );
    return '$_temp0';
  }

  @override
  String get pvRecordsEmpty =>
      'Henüz rekor yok. Bir set en iyini geçince burada görünür.';

  @override
  String get recSearchHint => 'Egzersiz ara';

  @override
  String get recLifts => 'Hareketler';

  @override
  String get recCardio => 'Kardiyo';

  @override
  String recNoMatch(String query) {
    return '“$query” ile eşleşen rekor yok.';
  }

  @override
  String get pvExercises => 'Egzersizler';

  @override
  String get pvExercisesSub => 'Her hareket ve geçmişi';

  @override
  String get pvRange4w => '4 hafta';

  @override
  String get pvRange3m => '3 ay';

  @override
  String get pvRange1y => '1 yıl';

  @override
  String pvRangeWindow(String range) {
    return '$range, önceki $range ile karşılaştırma';
  }

  @override
  String pvLiftsSubRange(String window) {
    return 'Tahmini 1RM, en iyisi: $window';
  }

  @override
  String get pgWindow => 'Son 4 hafta, önceki 4 haftaya göre';

  @override
  String get pgLastFourWeeks => 'Son 4 hafta';

  @override
  String get pgMuscleTitle => 'Kas ilerlemesi';

  @override
  String get pgMuscleEmpty =>
      'Hangi kasların ilerlediğini, hangilerinin durakladığını görmek için birkaç hafta aynı egzersizleri yap.';

  @override
  String get pgMuscleGroupAttention => 'İlgi istiyor';

  @override
  String get pgMuscleGroupProgressing => 'İlerliyor';

  @override
  String get pgMuscleGroupHolding => 'Korunuyor';

  @override
  String get pgMuscleGroupNoData => 'Henüz yeterli veri yok';

  @override
  String get pgStatusProgressing => 'İlerliyor';

  @override
  String get pgStatusHolding => 'Korunuyor';

  @override
  String get pgStatusStagnating => 'Duraklıyor';

  @override
  String get pgStatusDeclining => 'Geriliyor';

  @override
  String get pgStatusNoData => 'Yeterli veri yok';

  @override
  String pgReasonLift(String exercise, String before, String after) {
    return '$exercise: $before → $after';
  }

  @override
  String pgReasonStagnating(String sets) {
    return 'Haftada $sets sette aynı sayılar';
  }

  @override
  String pgReasonLessWork(String before, String after) {
    return 'Daha az setle kuvvet korundu (haftada $before → $after)';
  }

  @override
  String pgReasonMixed(String up, String down) {
    return '$up yukarı, $down aşağı';
  }

  @override
  String get pgReasonNotRecently => 'Son 4 haftada çalışılmadı';

  @override
  String get pgReasonTooFew =>
      'Karşılaştırmak için aynı egzersizden çok az antrenman var';

  @override
  String get pgReasonNoLoads => 'Karşılaştıracak ağırlık kaydı yok';

  @override
  String pgSetRir(String set, String rir) {
    return '$set @ $rir RIR';
  }

  @override
  String pgChange(String sign, String percent) {
    return '$sign%$percent';
  }

  @override
  String get pgMuscleSheetLifts => 'Her egzersizin en iyi seti, önceki → son';

  @override
  String pgMuscleSheetSets(String before, String after) {
    return 'Haftada set: $before → $after';
  }

  @override
  String get pgMuscleSheetNote =>
      'Tahmini 1RM ile karşılaştırılır; her sette kaydedildiyse yedekteki tekrarlar da sayılır. Isınmalar, deload ve giriş haftaları ile iki dönemden yalnızca birinde yapılan egzersizler dışarıda kalır.';

  @override
  String get pgVolumeTitle => 'Kas başına haftalık set';

  @override
  String get pgVolumeSub =>
      'Son 4 hafta · gölgeli: çoğu sporcunun hedeflediği 10–20 set';

  @override
  String get pgVolumeEmpty => 'Son 4 haftada henüz set yok.';

  @override
  String get pgLiftsTitle => 'Temel hareketler';

  @override
  String get pgLiftsSub =>
      'Tahmini 1RM, son 4 haftanın en iyisi, önceki 4 haftaya göre';

  @override
  String get pgLiftsEmpty =>
      'Gidişatlarını görmek için birkaç hafta aynı hareketleri yap.';

  @override
  String get pgKeptTitle => 'Kuvvet';

  @override
  String pgKeptYes(String change) {
    return 'Temel hareketlerin korundu ($change)';
  }

  @override
  String pgKeptNo(String change) {
    return 'Temel hareketlerin düştü ($change)';
  }

  @override
  String get pgKeptEmpty =>
      'Kuvvetinin korunup korunmadığını görmek için birkaç hafta aynı hareketleri kaydet.';

  @override
  String get pgWeightTitle => 'Vücut ağırlığı eğilimi';

  @override
  String pgWeightRate(String amount) {
    return 'haftada $amount';
  }

  @override
  String pgWeightBasis(int count, int days) {
    return '$days günde $count tartı';
  }

  @override
  String pgWeightGoalWeeks(String goal, String left, int weeks) {
    return 'Hedef $goal · $left kaldı · bu hızla yaklaşık $weeks hafta';
  }

  @override
  String pgWeightGoalAway(String goal, String left) {
    return 'Hedef $goal · $left kaldı · hedeften uzaklaşıyor';
  }

  @override
  String get pgWeightGoalNone =>
      'Ne kadar kaldığını görmek için hedef kilo koy.';

  @override
  String get pgWeightEmpty => 'Hızını görmek için 10 günde en az 3 kez tartıl.';

  @override
  String get pgFatTitle => 'Yağ oranı';

  @override
  String pgFatValue(String percent) {
    return '%$percent';
  }

  @override
  String pgFatChange(String change, String day) {
    return '$change puan · $day tarihinden beri';
  }

  @override
  String get pgFatOne => 'Şimdilik tek ölçüm';

  @override
  String get pgLastThreeMonths => 'Son 3 ay';

  @override
  String pgWeightNoneRecent(String weight, String day) {
    return 'Son 4 haftada tartı yok. Son: $weight, $day.';
  }

  @override
  String get pgFatOneRecent => 'Son 3 ayda tek değer';

  @override
  String pgFatNoneRecent(String day) {
    return 'Son: $day; son 3 ayda yok';
  }

  @override
  String get pgFatEmpty =>
      'Burada izlemek için yağ oranı ölçümü ekle ya da Apple Health’ten gelsin.';

  @override
  String get cardioLiveHeartRate => 'Nabız';

  @override
  String get cardioLiveBpm => 'BPM';

  @override
  String get cardioLiveTimeInZone => 'Bölgede süre';

  @override
  String get cardioLiveAverage => 'Ortalama nabız';

  @override
  String get cardioLiveElapsed => 'Geçen süre';

  @override
  String get cardioLiveFinish => 'Bitir';

  @override
  String get cardioLiveOpen => 'Canlı görünüm';

  @override
  String get cardioLiveMore => 'Mesafe, tempo ve bölümler';

  @override
  String get cardioLiveNoHeart => 'Nabız bekleniyor';

  @override
  String cardioLiveSource(String source) {
    return 'Nabız kaynağı: $source';
  }

  @override
  String get cardioLiveZonesAssumed =>
      'Bölgeler tahmini maksimum nabızdan. Kendininkileri Ayarlar’dan belirle.';

  @override
  String get cardioLiveDistance => 'Mesafe';

  @override
  String get cardioLivePace => 'Tempo';

  @override
  String get cardioLiveSegment => 'Bölüm';

  @override
  String get cardioLiveTarget => 'Hedef';

  @override
  String get cardioLiveNotStarted => 'Canlı görmek için seansı başlat.';

  @override
  String cardioLiveZoneRange(int low, int high) {
    return '$low–$high bpm';
  }

  @override
  String get wpTitle => 'Haftan';

  @override
  String get wpOpen => 'Haftanı gör';

  @override
  String get wpWelcomeTitle => 'Tüm haftan için tek plan';

  @override
  String get wpWelcomeBody =>
      'Ağırlık, kardiyo ve dinlenme günleri öyle yerleştirilir ki zor seanslar çakışmasın ve her kas toparlanacak zaman bulsun.';

  @override
  String get wpWelcomeStrength =>
      'Ağırlık antrenmanı programından, rutinlerinden ya da Akıllı antrenmanlardan';

  @override
  String get wpWelcomeCardio => 'Hedefine uyan kardiyo, çoğu kolay 2. bölge';

  @override
  String get wpWelcomeRest =>
      'Vücudunun ihtiyaç duyduğu yerde dinlenme günleri';

  @override
  String get wpWelcomeStart => 'Haftamı planla';

  @override
  String get wpSetupTitle => 'Haftanı kur';

  @override
  String get wpSetupGoal => 'Ne için çalışıyorsun?';

  @override
  String get wpSetupDays => 'Haftada ağırlık günü';

  @override
  String get wpSetupRest => 'En az bir dinlenme günü olsun';

  @override
  String get wpSetupRestHint => 'Yalnızca her gün çalışmak istiyorsan kapat.';

  @override
  String get wpSetupDone => 'Haftamı göster';

  @override
  String get wpProposalNote =>
      'İşte bu haftanın kalanı için bir plan. Göz at, sonra kullan. Her günü sonradan değiştirebilirsin.';

  @override
  String get wpAccept => 'Bu planı kullan';

  @override
  String get wpRegenerate => 'Kalanı yeniden planla';

  @override
  String get wpRegenerated => 'Haftanın kalanı yeniden planlandı';

  @override
  String get wpSettings => 'Planlayıcı ayarları';

  @override
  String get wpRestDay => 'Dinlenme günü';

  @override
  String wpSmartTitle(String focus) {
    return 'Akıllı antrenman · $focus';
  }

  @override
  String get wpSmartAny => 'Akıllı antrenman';

  @override
  String wpCardioTitle(String type, String modality) {
    return '$type · $modality';
  }

  @override
  String wpMinutes(int minutes) {
    return '$minutes dk';
  }

  @override
  String wpZone(int zone) {
    return '$zone. bölge';
  }

  @override
  String get wpStatusDone => 'Yapıldı';

  @override
  String get wpStatusMissed => 'Kaçırıldı';

  @override
  String get wpTotalsTitle => 'Bu hafta';

  @override
  String get wpTotalsSessions => 'Seanslar';

  @override
  String get wpTotalsSets => 'Kuvvet setleri';

  @override
  String get wpTotalsCardio => 'Kardiyo';

  @override
  String get wpTotalsZones => 'Bölgelerde süre';

  @override
  String wpSetsDone(int sets) {
    return '$sets yapıldı';
  }

  @override
  String wpMinutesOf(int done, int planned) {
    return '$done/$planned dk';
  }

  @override
  String wpZone2Planned(int minutes) {
    return '$minutes dk 2. bölge planlı';
  }

  @override
  String wpZonesDone(int z1, int z2, int z3, int z4, int z5) {
    return 'B1 $z1 · B2 $z2 · B3 $z3 · B4 $z4 · B5 $z5 dk';
  }

  @override
  String get wpStart => 'Başla';

  @override
  String get wpMove => 'Başka güne taşı';

  @override
  String get wpSwap => 'Başka bir günle değiştir';

  @override
  String get wpRemove => 'Plandan çıkar';

  @override
  String get wpAddStrength => 'Ağırlık antrenmanı ekle';

  @override
  String get wpAddCardio => 'Kolay kardiyo ekle';

  @override
  String get wpMoveTitle => 'Şuraya taşı';

  @override
  String get wpSwapTitle => 'Şununla değiştir';

  @override
  String get wpRemoved => 'Plandan çıkarıldı';

  @override
  String get wpNothing => 'Planlı bir şey yok';

  @override
  String wpDidThis(String what) {
    return 'Yaptığın: $what';
  }

  @override
  String get wpDidLifting => 'ağırlık antrenmanı';

  @override
  String wpDidCardio(int minutes) {
    return '$minutes dk kardiyo';
  }

  @override
  String get wpTodayTitle => 'Bugünün planı';

  @override
  String get wpTodayRest =>
      'Bugün dinlenme günü. Toparlanma antrenmanın parçası.';

  @override
  String get wpInviteTitle => 'Tüm haftanı planla';

  @override
  String get wpInviteBody =>
      'Kuvvet, kardiyo ve dinlenme tek görünümde, hedefine göre.';

  @override
  String get wpEasyWeek => 'Programının kolay haftası';

  @override
  String get wpReasonProgramSchedule => 'Programında bu gün antrenman var.';

  @override
  String get wpReasonProgramNext =>
      'Programının sonraki günü, öncekiyle arası açık.';

  @override
  String get wpReasonRoutinePlan => 'Haftalık planında bu günde bu rutin var.';

  @override
  String get wpReasonSplitRotation =>
      'Split’inin sonraki günü, aynı kaslardan uzakta.';

  @override
  String get wpReasonEasyWeek => 'Programının kolay bir haftası: hafif tut.';

  @override
  String get wpReasonZone2Base =>
      'Kolay 2. bölge, hedefinin gerektirdiği tabanı kurar.';

  @override
  String get wpReasonZone2Support =>
      'Kısa ve kolay: ağırlık antrenmanından çalmadan toparlanmaya yardım eder.';

  @override
  String get wpReasonHardSession => 'Zor seansın, bacak günlerinden uzakta.';

  @override
  String get wpReasonLongSession =>
      'Haftanın uzun kolay seansı, ağırlık olmayan bir günde.';

  @override
  String get wpReasonRestAfterHard => 'Zor bir günün ardından dinlenme.';

  @override
  String get wpReasonRestBeforeHard => 'Yarına dinç olman için dinlenme.';

  @override
  String get wpReasonRestDay => 'Dinlenme: toparlanma antrenmanın parçası.';

  @override
  String get wpReasonAdded => 'Bunu sen ekledin.';

  @override
  String get tsTodayEyebrow => 'Bugün';

  @override
  String get tsDoneTitle => 'Bugünlük tamam';

  @override
  String get tsInProgressTitle => 'Antrenman sürüyor';

  @override
  String get tsPartlyTitle => 'Bugünün bir kısmı tamam';

  @override
  String get tsPlannedTitle => 'Bugün için planlı';

  @override
  String get tsRestTitle => 'Bugün dinlenme günü';

  @override
  String get tsRestBody => 'Toparlanma antrenmanın parçası.';

  @override
  String get tsNothingTitle => 'Bugün planlı bir şey yok';

  @override
  String get tsNothingBody => 'Canın isterse çalış ya da sakin geçir.';

  @override
  String get tsStillPlanned => 'Bugün hâlâ planlı';

  @override
  String tsMinutes(String title, int minutes) {
    return '$title · $minutes dk';
  }

  @override
  String get tsSummary => 'Özet';

  @override
  String get tsContinue => 'Devam';

  @override
  String get tsStart => 'Başla';

  @override
  String tsMissedYesterday(String what) {
    return 'Dün kaçırıldı: $what';
  }

  @override
  String get tsUpNext => 'Sıradaki';

  @override
  String tsUpNextWhen(String when) {
    return 'Sırada · $when';
  }

  @override
  String tsTomorrow(String weekday) {
    return 'Yarın · $weekday';
  }

  @override
  String tsInDays(String weekday, int days) {
    return '$weekday · $days gün sonra';
  }

  @override
  String get tsInSequence => 'Programında sıradaki';

  @override
  String tsRestFirst(String when) {
    return '$when: dinlenme günü';
  }

  @override
  String get tsNotToday => 'Bugün için değil. İstersen erken başlatabilirsin.';

  @override
  String get tsStartEarly => 'Erken başlat';

  @override
  String get tsKindStrength => 'Kuvvet';

  @override
  String get tsKindCardio => 'Kardiyo';

  @override
  String get tsKindRest => 'Dinlenme';

  @override
  String tsSpot(String unit, int week, int day, String name) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'döngü',
      'other': 'hafta',
    });
    return '$week. $_temp0 · $day. gün · $name';
  }

  @override
  String tsSpotNoWeek(int day, String name) {
    return '$day. gün · $name';
  }

  @override
  String tsSpotNoName(String unit, int week, int day) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'döngü',
      'other': 'hafta',
    });
    return '$week. $_temp0 · $day. gün';
  }

  @override
  String tsSpotDayOnly(int day) {
    return '$day. gün';
  }

  @override
  String get tsWorkout => 'Antrenman';

  @override
  String get wpReasonYourPlan =>
      'Senin planın. Haftanın kalanı ona göre planlanır.';

  @override
  String get wpStatusSkipped => 'Atlandı';

  @override
  String get paAdd => 'Etkinlik planla';

  @override
  String get paEditTitle => 'Planını düzenle';

  @override
  String get paWhat => 'Ne';

  @override
  String get paWhen => 'Ne zaman';

  @override
  String get paToday => 'Bugün';

  @override
  String get paTomorrow => 'Yarın';

  @override
  String get paMore => 'Daha fazla etkinlik';

  @override
  String get paMoreTitle => 'Daha fazla etkinlik';

  @override
  String get paMoreCardio => 'Kardiyo';

  @override
  String get paMoreOther => 'Diğer';

  @override
  String get paWhenTitle => 'Gün seç';

  @override
  String get paChange => 'Değiştir';

  @override
  String paDayRelative(String relative, String day) {
    return '$relative · $day';
  }

  @override
  String get paDistance => 'Mesafe (km)';

  @override
  String get paDuration => 'Süre (dk)';

  @override
  String paByItsBlocks(int minutes) {
    return '$minutes dk, bloklarına göre';
  }

  @override
  String get paRemoveBlocks => 'Blokları kaldır';

  @override
  String get paHowHard => 'Ne kadar zor';

  @override
  String get paEasy => 'Kolay';

  @override
  String get paModerate => 'Orta';

  @override
  String get paHard => 'Zor';

  @override
  String get paName => 'Ad (isteğe bağlı)';

  @override
  String get paSave => 'Kaydet';

  @override
  String get paRemove => 'Kaldır';

  @override
  String get paTypeRun => 'Koşu';

  @override
  String get paTypeRide => 'Bisiklet';

  @override
  String get paTypeSwim => 'Yüzme';

  @override
  String get paTypeHike => 'Doğa yürüyüşü';

  @override
  String get paTypeSport => 'Spor';

  @override
  String get paTypeStrength => 'Ağırlık antrenmanı';

  @override
  String get paTypeHardDay => 'Başka zor gün';

  @override
  String get paTypeRest => 'Dinlenme günü';

  @override
  String paKm(String what, String km) {
    return '$what · $km km';
  }

  @override
  String paMin(String what, int minutes) {
    return '$what · $minutes dk';
  }

  @override
  String get paDone => 'Tamam';

  @override
  String get paSkip => 'Atla';

  @override
  String get paEdit => 'Düzenle';

  @override
  String get paNotYet => 'Henüz değil';

  @override
  String paLine(String effort, int minutes) {
    return '$effort · $minutes dk';
  }

  @override
  String wpForecast(String legs, String upper) {
    return 'Bacaklar $legs · Üst vücut $upper';
  }

  @override
  String get wpBandFresh => 'dinlenmiş';

  @override
  String get wpBandRecovering => 'toparlanıyor';

  @override
  String get wpBandTired => 'yorgun';

  @override
  String get ppTitle => 'Programın için bir öneri';

  @override
  String ppSwap(
    String day,
    String title,
    String otherDay,
    String otherTitle,
    String what,
  ) {
    return 'Yer değiştir: $day $title ile $otherDay $otherTitle. Böylece $what öncesindeki 48 saat boş kalır.';
  }

  @override
  String ppMove(String day, String title, String otherDay, String what) {
    return 'Taşı: $day $title → $otherDay. Böylece $what öncesindeki 48 saat boş kalır.';
  }

  @override
  String ppMilderLegs(String day, String title, String what, String when) {
    return 'Daha hafif $day $title: her bacak hareketinde bir set az, her set tükenişten bir tekrar daha uzakta biter. $what: $when.';
  }

  @override
  String ppMilderUpper(String day, String title, String what, String when) {
    return 'Daha hafif $day $title: her sırt ve omuz hareketinde bir set az, her set tükenişten bir tekrar daha uzakta biter. $what: $when.';
  }

  @override
  String ppTaper(
    String day,
    String title,
    int percent,
    String what,
    String when,
  ) {
    return 'Yarışından önce daha hafif $day $title: %$percent daha az set, aynı ağırlıklar. $what: $when.';
  }

  @override
  String get ppWhenToday => 'bugün';

  @override
  String get ppWhenTomorrow => 'yarın';

  @override
  String ppWhenOn(String weekday) {
    return '$weekday günü';
  }

  @override
  String ppWhenIn(int days) {
    return '$days gün sonra';
  }

  @override
  String get ppAccept => 'Kabul et';

  @override
  String get ppDecline => 'Hayır, teşekkürler';

  @override
  String get ppAccepted => 'Öneri uygulandı. Programın kendi takvimini korur.';

  @override
  String get noticeUndo => 'Geri al';

  @override
  String get noticeDismiss => 'Kapat';

  @override
  String smTaper(String what, String when) {
    return 'Yarışından önce daha az set: $what $when';
  }

  @override
  String get paMatters => 'Önemli mi?';

  @override
  String get paImportanceRoutine => 'Rutin';

  @override
  String get paImportanceKey => 'Önemli';

  @override
  String get paImportanceRace => 'Yarış';

  @override
  String get paImportanceRoutineHint =>
      'Haftanın bir parçası: plan yalnızca biraz ona göre kayar.';

  @override
  String get paImportanceKeyHint =>
      'Öncesindeki 48 saat, yüklediği kaslar için ağır çalışmadan uzak kalır.';

  @override
  String get paImportanceRaceHint =>
      'Önemli olan gibi; ayrıca öncesindeki iki haftada ağırlık antrenmanın hafifler.';

  @override
  String paRepeat(String weekday) {
    return 'Her $weekday';
  }

  @override
  String paChangeSeries(String weekday) {
    return 'Her $weekday için değiştir';
  }

  @override
  String get paRemoveOnce => 'Yalnızca bunu kaldır';

  @override
  String get paRemoveSeries => 'Bunu ve sonrakileri kaldır';

  @override
  String get paHowOften => 'Ne sıklıkla';

  @override
  String get paOnce => 'Yalnızca bu gün';

  @override
  String get paThisOne => 'Yalnızca bu';

  @override
  String get paLifting => 'Antrenman';

  @override
  String get paLiftingFree => 'Serbest antrenman';

  @override
  String get paLiftingSmart => 'Akıllı antrenman';

  @override
  String get paLiftingTitle => 'Hangi antrenman';

  @override
  String get paLiftingRoutines => 'Rutinlerin';

  @override
  String get wpPlanDay => 'Bu günü planla';

  @override
  String wpPlanOn(String day) {
    return 'Planla: $day';
  }

  @override
  String wpDayOver(String weekday) {
    return 'Bu gün geçti. Sonraki $weekday için planla, bir kez ya da her hafta.';
  }

  @override
  String get wpWeekThis => 'Bu hafta';

  @override
  String get wpWeekNext => 'Gelecek hafta';

  @override
  String get wpWeekLast => 'Geçen hafta';

  @override
  String wpWeekRange(String from, String to) {
    return '$from – $to';
  }

  @override
  String get wpWeekPrevious => 'Önceki hafta';

  @override
  String get wpWeekFollowing => 'Sonraki hafta';

  @override
  String get wpBackToThisWeek => 'Bu haftaya dön';

  @override
  String get paWeekly => 'Haftalık';

  @override
  String paImportanceLine(String importance, String rest) {
    return '$importance · $rest';
  }

  @override
  String get smAheadTitle => 'Yaklaşan';

  @override
  String get smAheadNone => 'Önümüzdeki üç gün için plan yok.';

  @override
  String get smAheadUsed => 'Bugünkü antrenman bunları hesaba katar.';

  @override
  String smReadinessHold(int score) {
    return 'Hazırlık $score: geçen seferki ağırlıklar';
  }

  @override
  String smReadinessLighter(int score) {
    return 'Hazırlık $score: daha az set, ağırlık artışı yok';
  }

  @override
  String smReadinessLighterCardio(int score) {
    return 'Hazırlık $score: daha az set, ağırlık artışı yok, kolay kardiyo';
  }

  @override
  String get smReadinessHoldPlain => 'Geçen seferki ağırlıklar';

  @override
  String get smReadinessLighterPlain => 'Daha az set, ağırlık artışı yok';

  @override
  String get smReadinessLighterCardioPlain =>
      'Daha az set, ağırlık artışı yok, kolay kardiyo';

  @override
  String get smReadinessHoldWhy => 'Ağırlıklar korundu, bugünkü yanıtın';

  @override
  String get smReadinessLighterWhy => 'Bugün daha hafif, bugünkü yanıtın';

  @override
  String smWas(String value) {
    return '(önceki $value)';
  }

  @override
  String smNamesAnd(String first, String last) {
    return '$first ve $last';
  }

  @override
  String smHeldNote(String names) {
    return 'Ağırlıklar: ilerleme şunlarda daha fazlasını istedi: $names; bugün geçen seferki ağırlıklar kalıyor.';
  }

  @override
  String smLighterLegs(String what, String when) {
    return 'Bacaklar için daha hafif: $what $when';
  }

  @override
  String smLighterUpper(String what, String when) {
    return 'Üst vücut için daha hafif: $what $when';
  }

  @override
  String smEasyCardio(String what, String when) {
    return 'Kardiyo kolay kalıyor: $what $when';
  }

  @override
  String smHarder(String when) {
    return 'Bugün biraz fazla: dinlenme günü $when';
  }

  @override
  String get smWhenTomorrow => 'yarın';

  @override
  String smWhenOn(String weekday) {
    return '$weekday günü';
  }

  @override
  String get smPlanAsUsual => 'Her zamanki gibi planla';

  @override
  String get smFollowPlans => 'Planlarımı hesaba kat';

  @override
  String get dtToday => 'Bugün';

  @override
  String dtNextLifting(String what, String when) {
    return 'Sırada: $what · $when';
  }

  @override
  String get dtTrainAgain => 'Bugün yeniden çalış';

  @override
  String get dtAgainTitle => 'Bugün ikinci antrenman';

  @override
  String get dtAgainBody =>
      'Bugün daha önce çalıştığın kaslar, sen seçmedikçe diğerlerine yer açar.';

  @override
  String dtBackToNext(String when) {
    return 'Bunun yerine $when için planla';
  }

  @override
  String dtSessionLine(String name, int minutes) {
    return '$name · $minutes dk';
  }

  @override
  String get dtInProgressBody => 'Yenisini başlatmadan önce onu bitir.';

  @override
  String dtDoneLine(String what) {
    return 'Bugün $what';
  }

  @override
  String dtDoneLineFrom(String what, String store) {
    return 'Bugün $what, $store üzerinden';
  }

  @override
  String dtNextCardio(String when) {
    return 'Sonraki kardiyo · $when';
  }

  @override
  String get dtEasyOnly =>
      'Yalnızca kolay seçenekler: bugünkü seans zor ya da uzundu.';

  @override
  String get smWhenToday => 'bugün';

  @override
  String smNoCardioBlock(String what, String when) {
    return 'Kardiyo bloğu yok: $what $when';
  }

  @override
  String get cardioWhyEasyAfterToday =>
      'Bugünkü zor ya da uzun seansın ardından kolay.';

  @override
  String get cardioWhyEasyForReadiness =>
      'Hazırlığın bugün düşük olduğu için kolay.';

  @override
  String get daTodayInline => 'bugün';

  @override
  String daTomorrowInline(String weekday) {
    return 'yarın · $weekday';
  }

  @override
  String get daWhyNoLifting => 'Bugün için: bugün henüz ağırlık çalışmadın.';

  @override
  String get daWhyNoCardio => 'Bugün için: bugün henüz kardiyo yok.';

  @override
  String get daWhyPlanned => 'Bugün için: bugünün planında var.';

  @override
  String get daWhyWeekNeeds =>
      'Bugün için: yoksa bu haftanın kardiyosu kalan günlere sığmaz.';

  @override
  String daWhyLifted(String when, String what) {
    return '$when için: bugün zaten şunu çalıştın: $what.';
  }

  @override
  String daWhyLiftedNoCardio(String when, String what) {
    return '$when için: bugün şunu çalıştın: $what. Bugüne kardiyo planlı değil.';
  }

  @override
  String daWhyCardioDone(String when, String what) {
    return '$when için: bugünkü $what, bugünün kardiyosunu zaten karşılıyor.';
  }

  @override
  String daWhyCardioDoneFrom(String when, String what, String store) {
    return '$when için: $store üzerinden gelen bugünkü $what, bugünün kardiyosunu zaten karşılıyor.';
  }

  @override
  String daWhyCardioCounts(String when, String what) {
    return '$when için: bugünkü $what, bugünün antrenmanı olarak zaten sayılıyor.';
  }

  @override
  String daWhyCardioCountsFrom(String when, String what, String store) {
    return '$when için: $store üzerinden gelen bugünkü $what, bugünün antrenmanı olarak zaten sayılıyor.';
  }

  @override
  String get daWhyInProgress =>
      'Süren bir antrenman var. Yenisini başlatmadan önce onu bitir.';

  @override
  String daBasis(String parts) {
    return 'Neye göre: $parts.';
  }

  @override
  String daJoin2(String a, String b) {
    return '$a ve $b';
  }

  @override
  String daJoin3(String a, String b, String c) {
    return '$a, $b ve $c';
  }

  @override
  String get daPartToday => 'bugün yaptıkların';

  @override
  String daPartTodayHealth(String store) {
    return 'bugün yaptıkların ($store dahil)';
  }

  @override
  String get daPartRecovery => 'toparlanman';

  @override
  String get daPartWeekPlan => 'haftalık planın';

  @override
  String get daPartCardioGoal => 'haftalık kardiyo hedefin';

  @override
  String get daChangeWeekPlan => 'Haftalık plan';

  @override
  String get daChangeProfile => 'Antrenman profili';

  @override
  String get daChangeCardio => 'Kardiyo ayarları';

  @override
  String get daAddCardio => 'Bugüne kardiyo ekle';

  @override
  String daSeeWorkout(String when) {
    return 'Antrenmanı gör: $when';
  }

  @override
  String daSeeSession(String when) {
    return 'Seansı gör: $when';
  }

  @override
  String get daHideNext => 'Gizle';

  @override
  String get daCaptionToday => 'Bugün için';

  @override
  String get daCaptionDone => 'Bugün yapıldı';

  @override
  String get daCaptionInProgress => 'Sürüyor';

  @override
  String get anTitle => 'Plan kontrolü';

  @override
  String get anOpen => 'Kontrolün tamamını gör';

  @override
  String anCountOnTarget(int count) {
    return '$count hedefte';
  }

  @override
  String anCountWorthALook(int count) {
    return '$count bakmaya değer';
  }

  @override
  String anCountHoldingBack(int count) {
    return '$count seni tutuyor';
  }

  @override
  String get anAllOnTarget => 'Tüm kontroller hedefte.';

  @override
  String anCheckedFor(String goal, String level) {
    return 'Kontrol: $goal · $level';
  }

  @override
  String get anChangeProfile => 'Hedefi değiştir';

  @override
  String get anEmpty => 'Bu planın durumunu görmek için egzersiz ekle.';

  @override
  String get anSessionNote =>
      'Bu tek bir antrenman. Haftalık kontroller tam bir hafta ister: görmek için rutini haftalık planına ya da bir programa koy.';

  @override
  String get anStatusOnTarget => 'Hedefte';

  @override
  String get anStatusWorthALook => 'Bakmaya değer';

  @override
  String get anStatusHoldingBack => 'Seni tutuyor';

  @override
  String get anGuideline => 'Rehber';

  @override
  String get anGuidelineNote =>
      'Bir rehber, not değil: araştırmalar bunun için kesin bir ölçüt koymuyor.';

  @override
  String anInWeeks(String weeks) {
    return '$weeks. haftalarda';
  }

  @override
  String anInWeek(String week) {
    return '$week. haftada';
  }

  @override
  String get anInEveryWeek => 'Her haftada';

  @override
  String anSets(num count, String value) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$value set',
      one: '$value set',
    );
    return '$_temp0';
  }

  @override
  String anDays(num count, String value) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$value gün',
      one: '$value gün',
    );
    return '$_temp0';
  }

  @override
  String anMinutes(String minutes) {
    return '$minutes dk';
  }

  @override
  String anNotClassified(String names) {
    return 'Henüz harekete göre sınıflanmadı: $names. Kaslara sayılırlar, hareket kalıplarına ya da dengeye değil.';
  }

  @override
  String get anCheckKeyLift => 'Ana hareketler';

  @override
  String get anCheckMuscleVolume => 'Haftalık set';

  @override
  String get anCheckMuscleFrequency => 'Kas başına antrenman günü';

  @override
  String get anCheckMovementPatterns => 'Hareket kalıpları';

  @override
  String get anCheckPushPull => 'İtiş ve çekiş';

  @override
  String get anCheckQuadHinge => 'Bacaklar: diz ve kalça';

  @override
  String get anCheckRepRange => 'Tekrar aralıkları';

  @override
  String get anCheckBackToBack => 'Üst üste günler';

  @override
  String get anCheckSessionMuscle => 'Antrenmanda kas başına set';

  @override
  String get anCheckSessionWorkload => 'Antrenman büyüklüğü';

  @override
  String get anCheckSessionTime => 'Antrenman süresi';

  @override
  String get anCheckProgression => 'İlerleme';

  @override
  String get anCheckDeload => 'Daha hafif haftalar';

  @override
  String get anCheckEffort => 'Efor hedefleri';

  @override
  String get anSectionFindings => 'Neye bakmalı';

  @override
  String get anSectionOnTarget => 'Hedefte';

  @override
  String get anSectionWeeks => 'Haftalar';

  @override
  String get anWeeksHint =>
      'Her haftanın set sayısı. Kontrol etmek için bir haftaya dokun.';

  @override
  String anWeekShort(String week) {
    return 'H$week';
  }

  @override
  String get anWeekLighter => 'Daha hafif';

  @override
  String anShowingWeek(String week) {
    return '$week. hafta';
  }

  @override
  String get anSectionVolume => 'Kas başına haftalık set';

  @override
  String get anVolumeHint =>
      'Gölgeli: hedefin için aralık. Neyin katkı verdiğini görmek için bir kasa dokun.';

  @override
  String get anSectionGrid => 'Günlere göre kaslar';

  @override
  String get anGridHint =>
      'Her kasın her gündeki setleri. Çerçeveli: iki gün üst üste zor.';

  @override
  String get anSectionFigure => 'Vücut üzerinde setler';

  @override
  String get anSectionBalance => 'Denge';

  @override
  String get anBalancePush => 'İtiş';

  @override
  String get anBalancePull => 'Çekiş';

  @override
  String get anBalanceKnee => 'Diz';

  @override
  String get anBalanceHip => 'Kalça';

  @override
  String anBalanceRange(String min, String max, String first, String second) {
    return 'Rehber: $second, $first için olanın $min–$max katı';
  }

  @override
  String get anSectionPatterns => 'Hareket kalıpları';

  @override
  String get anPatternMissing => 'Eksik';

  @override
  String get anSectionReps => 'Tekrar aralıkları';

  @override
  String get anRepsHeavy => 'Ağır 1–5';

  @override
  String get anRepsModerate => 'Orta 6–12';

  @override
  String get anRepsLight => 'Hafif 13+';

  @override
  String get anSectionTime => 'Antrenman süresi';

  @override
  String anTimeBudget(String minutes) {
    return 'Antrenmanların: $minutes dk';
  }

  @override
  String get anTimeNoBudget =>
      'Antrenmanları zamanınla karşılaştırmak için antrenman profilini kaydet.';

  @override
  String anDrillTarget(String min, String max) {
    return 'Hedefin için aralık: haftada $min–$max set';
  }

  @override
  String anDrillEmpty(String muscle) {
    return 'Bu planda $muscle çalıştıran bir şey yok.';
  }

  @override
  String get anDrillHelper => 'Yardımcı kaslar setin bir kısmı olarak sayılır.';

  @override
  String anDrillPerWeek(String sets) {
    return 'haftada $sets';
  }

  @override
  String get anPatternSquat => 'Squat';

  @override
  String get anPatternHinge => 'Hip hinge';

  @override
  String get anPatternHorizontalPush => 'Yatay itiş';

  @override
  String get anPatternVerticalPush => 'Baş üstü itiş';

  @override
  String get anPatternHorizontalPull => 'Row';

  @override
  String get anPatternVerticalPull => 'Dikey çekiş';

  @override
  String get anLiftSquat => 'Squat';

  @override
  String get anLiftBench => 'Bench press';

  @override
  String get anLiftDeadlift => 'Deadlift';

  @override
  String get anLiftOverhead => 'Overhead press';

  @override
  String anVolumeTitle(String muscle, String sets) {
    return '$muscle: haftada $sets';
  }

  @override
  String anVolumeLow(String min, String max) {
    return 'Hedefine uyan haftada $min–$max setin altında. Büyüme, haftalık setle birlikte yaklaşık o noktaya kadar artar.';
  }

  @override
  String get anVolumeMissing => 'Planda onu doğrudan çalıştıran bir şey yok.';

  @override
  String anVolumeHigh(String min, String max) {
    return 'Hedefine uyan haftada $min–$max setin üstünde. Fazlası nadiren büyüme katar ve toparlanmadan yer.';
  }

  @override
  String anFrequencyTitle(String muscle, String days) {
    return '$muscle: haftada $days';
  }

  @override
  String anFrequencyBody(String days) {
    return 'Haftada en az $days arasında bölünürse aynı setler daha çok işe yarar.';
  }

  @override
  String anSessionMuscleTitle(String muscle, String sets, String day) {
    return '$muscle: $sets, $day';
  }

  @override
  String anSessionMuscleBody(String sets) {
    return 'Bir antrenmanda tek kas için yaklaşık $sets sonrası ek setler az şey katar.';
  }

  @override
  String anBackToBackTitle(String muscle, String day, String nextDay) {
    return '$muscle: $day ve $nextDay';
  }

  @override
  String anBackToBackSameTitle(String muscle, String day) {
    return '$muscle: $day, iki gün üst üste';
  }

  @override
  String anBackToBackBody(String sets, String nextSets) {
    return 'Üst üste günlerde $sets ve $nextSets toparlanmaya az zaman bırakır.';
  }

  @override
  String anPatternTitle(String pattern) {
    return 'Eksik: $pattern';
  }

  @override
  String get anPatternBody =>
      'Temel hareketleri kapsayan bir plan vücudu dengeli çalıştırır.';

  @override
  String anPushPullTitle(String push, String pull) {
    return 'Haftada itiş $push · çekiş $pull';
  }

  @override
  String get anPushPullBody => 'Yaygın bir rehber, itiş kadar çekiş yapmaktır.';

  @override
  String anQuadHingeTitle(String quad, String hinge) {
    return 'Haftada diz $quad · kalça $hinge';
  }

  @override
  String get anQuadHingeBody =>
      'Yaygın bir rehber, kalça çalışmasını (hinge, leg curl) diz çalışmasına (squat, lunge, leg extension) yakın tutar.';

  @override
  String anRepsHeavyTitle(String share) {
    return 'Setlerin %$share kadarı 1–5 tekrar';
  }

  @override
  String get anRepsHeavyBody =>
      'Hedefin için setlerin çoğu 6 ve üstü tekrarda en iyi sonucu verir. Çok ağır setler aynı büyüme için daha çok toparlanma ister.';

  @override
  String get anRepsNoHeavyTitle => 'Büyük hareketlerde ağır set yok';

  @override
  String anRepsFewHeavyTitle(String share) {
    return 'Büyük hareketlerde %$share ağır set';
  }

  @override
  String get anRepsStrengthBody =>
      'Kuvvet en çok, güçlenmek istediğin hareketlerde 1–5 tekrarlık ağır setler çalışarak artar.';

  @override
  String anKeyLiftMissingTitle(String lift) {
    return 'Eksik: $lift';
  }

  @override
  String get anKeyLiftMissingBody =>
      'Bir harekette güçlenmek için planın onu çalıştırması gerekir.';

  @override
  String anKeyLiftTitle(String lift, String sets, String days) {
    return '$lift: haftada $days, $sets';
  }

  @override
  String anKeyLiftBody(String sets, String days) {
    return 'Kuvvet, hareketten haftada yaklaşık $sets ile, en az $days arasında bölününce artar.';
  }

  @override
  String anWorkloadTitle(String day, String sets) {
    return '$day: $sets';
  }

  @override
  String anWorkloadBody(String sets) {
    return 'Bir antrenmanda yaklaşık $sets sonrası, son setlerde odak ve efor düşer.';
  }

  @override
  String anTimeTitle(String day, String minutes) {
    return '$day: yaklaşık $minutes';
  }

  @override
  String anTimeBody(String minutes) {
    return 'Bir antrenmana ayırdığın süreden uzun: $minutes.';
  }

  @override
  String get anProgressionTitle => 'Her hafta aynı';

  @override
  String get anProgressionBody =>
      'Haftadan haftaya hiçbir şey değişmiyor ve ilerleme kuralı yok; bu yüzden plan ağırlık ya da tekrarı ne zaman artıracağını hiç söylemiyor.';

  @override
  String anDeloadMissingTitle(String weeks) {
    return 'Daha hafif hafta olmadan $weeks hafta';
  }

  @override
  String get anDeloadMissingBody =>
      'Ara sıra daha hafif bir hafta yorgunluğu giderir, böylece zor haftalar karşılığını vermeye devam eder.';

  @override
  String anDeloadHeavyTitle(String week) {
    return '$week. hafta pek hafif değil';
  }

  @override
  String anDeloadHeavyBody(String share) {
    return 'Normal bir haftanın setlerinin %$share kadarını aynı eforla koruyor.';
  }

  @override
  String get anEffortTitle => 'Efor hedefi yok';

  @override
  String get anEffortBody =>
      'Hiçbir set ne kadar zorlanacağını söylemiyor; bu yüzden haftalar ne zaman yükleneceğini, ne zaman hafifleyeceğini söyleyemiyor.';

  @override
  String get anOnTargetBody => 'Burada değişecek bir şey yok.';

  @override
  String anFixAddSets(String sets, String muscle) {
    return 'Haftada $muscle için yaklaşık $sets ekle.';
  }

  @override
  String anFixRemoveSets(String sets, String muscle) {
    return 'Haftada $muscle için yaklaşık $sets çıkar.';
  }

  @override
  String anFixSpread(String muscle, String days) {
    return '$muscle için haftada $days çalış: setlerinin bir kısmını başka güne taşı.';
  }

  @override
  String anFixMoveSets(String sets, String muscle, String day) {
    return '$muscle için yaklaşık $sets kadarını $day gününden başka bir güne taşı.';
  }

  @override
  String anFixSpaceDays(String day, String nextDay, String muscle) {
    return '$day ile $nextDay arasına bir dinlenme günü koy ya da $muscle çalışmasını birinden çıkar.';
  }

  @override
  String anFixSpaceSameDay(String day, String muscle) {
    return 'Bir $day ile sonraki arasına bir dinlenme günü koy ya da $muscle çalışmasını birinden çıkar.';
  }

  @override
  String get anFixPatternSquat => 'Squat, leg press ya da lunge ekle.';

  @override
  String get anFixPatternHinge =>
      'Romanian deadlift, hip thrust ya da back extension ekle.';

  @override
  String get anFixPatternHorizontalPush =>
      'Bench press, şınav ya da chest press ekle.';

  @override
  String get anFixPatternVerticalPush => 'Overhead press ekle.';

  @override
  String get anFixPatternHorizontalPull => 'Row ekle.';

  @override
  String get anFixPatternVerticalPull => 'Barfiks ya da pulldown ekle.';

  @override
  String anFixMorePull(String sets) {
    return 'Haftada yaklaşık $sets row ya da pulldown ekle.';
  }

  @override
  String anFixMorePush(String sets) {
    return 'Haftada yaklaşık $sets press ya da şınav ekle.';
  }

  @override
  String anFixMoreKnee(String sets) {
    return 'Haftada yaklaşık $sets squat, lunge ya da leg extension ekle.';
  }

  @override
  String anFixMoreHip(String sets) {
    return 'Haftada yaklaşık $sets hinge ya da leg curl ekle.';
  }

  @override
  String get anFixModerateReps => 'Bazı setleri 6–12 tekrara taşı.';

  @override
  String get anFixHeavyReps =>
      'Büyük hareketlerin bazı setlerini ağır yap: 1–5 tekrar.';

  @override
  String get anFixLightReps => '13–20 tekrarlık birkaç daha hafif set ekle.';

  @override
  String anFixTrimSets(String sets, String day) {
    return '$day gününden yaklaşık $sets çıkar ya da onu iki güne böl.';
  }

  @override
  String anFixTrimMinutes(String minutes, String day) {
    return '$day gününden yaklaşık $minutes kıs: daha az set ya da daha kısa dinlenme.';
  }

  @override
  String get anFixLiftSquat => 'Squat ya da yakın bir çeşidini ekle.';

  @override
  String get anFixLiftBench => 'Bench press ya da yakın bir çeşidini ekle.';

  @override
  String get anFixLiftDeadlift => 'Deadlift ya da yakın bir çeşidini ekle.';

  @override
  String get anFixLiftOverhead =>
      'Overhead press ya da yakın bir çeşidini ekle.';

  @override
  String anFixLiftSets(String sets, String exercise) {
    return '$exercise için haftada yaklaşık $sets sayısına çık.';
  }

  @override
  String anFixLiftDays(String exercise, String days) {
    return '$exercise için haftada $days çalış.';
  }

  @override
  String get anFixProgression =>
      'Bir ilerleme kuralı belirle ya da sonraki haftaları biraz zorlaştır.';

  @override
  String anFixDeload(String weeks) {
    return 'Yaklaşık her $weeks haftada bir daha hafif bir hafta planla.';
  }

  @override
  String anFixLightenDeload(String week) {
    return '$week. haftada setleri yaklaşık üçte bir azalt ya da tükenişten daha uzakta dur.';
  }

  @override
  String get anFixEffort => 'Ana çalışma setlerine yedekte tekrar hedefi koy.';

  @override
  String get anSectionSessionVolume => 'Kas başına set';

  @override
  String get anSessionVolumeHint =>
      'Bu antrenmanda her kasın setleri. Gölgeli: tek antrenmanda ek setlerin az şey kattığı noktaya kadar.';

  @override
  String get anWeeksLegend => 'Soluk çubuklar daha hafif haftalardır.';

  @override
  String anDrillTitle(String muscle, String sets) {
    return '$muscle: haftada $sets';
  }

  @override
  String get choiceStepperHint => 'Değiştirmek için yukarı ya da aşağı kaydır';

  @override
  String get choiceFilter => 'Filtre';

  @override
  String choiceFilterLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Filtre, $count açık',
      one: 'Filtre, 1 açık',
      zero: 'Filtre',
    );
    return '$_temp0';
  }

  @override
  String get choiceShowing => 'Gösterilen';

  @override
  String get choiceReset => 'Sıfırla';

  @override
  String get choicePrevious => 'Önceki';

  @override
  String get choiceNext => 'Sonraki';

  @override
  String get choiceRangeLightest => 'En hafif';

  @override
  String get choiceRangeHeaviest => 'En ağır';

  @override
  String get choiceRangeStep => 'Adım';

  @override
  String get choiceRangeAlsoHas => 'Ayrıca var';

  @override
  String get choiceRangeAdd => 'Ağırlık ekle';

  @override
  String choiceRangeRemove(String weight) {
    return 'Kaldır: $weight';
  }

  @override
  String get gymWeightsRange => 'Aralık';

  @override
  String get gymWeightsPickEach => 'Tek tek seç';

  @override
  String gymDumbbellPairs(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count çift',
      one: '1 çift',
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
  String get gymKettlebellHowMany => 'Her birinden kaç tane';

  @override
  String gymWeightTimes(int count) {
    return '×$count';
  }

  @override
  String gymWeightCountOf(String weight) {
    return '$weight · kaç tane';
  }

  @override
  String get puAvailable => 'Güncelleme var';

  @override
  String puVersions(String from, String to) {
    return 'Sürüm $from → $to';
  }

  @override
  String puVersionTo(String to) {
    return 'Sürüm $to';
  }

  @override
  String puTitle(String program) {
    return '$program programını güncelle';
  }

  @override
  String get puStays =>
      'Kayıtlı antrenmanlar, notların ve ayarladığın videolar kalır. Değiştirdiğin egzersizler kalır ve yeni setleri alır.';

  @override
  String get puStaysEdited =>
      'Bu planda yaptığın değişiklikler kalır. Kayıtlı antrenmanlar, notların ve ayarladığın videolar da kalır. Değiştirdiğin egzersizler kalır ve yeni setleri alır.';

  @override
  String get puLosesEdits =>
      'Kopyan ve yeni sürüm birleştirilemiyor. Güncelleme, planda yaptığın değişikliklerin yerini alır. Kayıtlı antrenmanlar, notların, ayarladığın videolar ve hâlâ planda olan egzersizlerin değişimleri kalır.';

  @override
  String get puOwn => 'Yeni sürümde yok';

  @override
  String get puOwnHint => 'İşaretli egzersizler planında kalır.';

  @override
  String get puChanges => 'Neler değişiyor';

  @override
  String get puChangesHint =>
      'Olduğu gibi bırakmak için egzersizin işaretini kaldır.';

  @override
  String get puNoChanges => 'Hiçbir egzersiz, set ya da not farklı değil.';

  @override
  String get puUpdate => 'Programı güncelle';

  @override
  String get puReplace => 'Sürümümü değiştir';

  @override
  String get puReplaceTitle => 'Sürümün değiştirilsin mi?';

  @override
  String puReplaceBody(String program) {
    return '$program içindeki değişikliklerin kaybolur. Bu geri alınamaz.';
  }

  @override
  String get puKeep => 'Sürümüm kalsın';

  @override
  String puUpdated(String program) {
    return '$program güncellendi';
  }

  @override
  String get puNotUpdated => 'Plan bu arada değişti. Hiçbir şey güncellenmedi.';

  @override
  String get puEveryWeek => 'Her hafta';

  @override
  String puWeeks(int count, String weeks) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$weeks. haftalar',
      one: '$weeks. hafta',
    );
    return '$_temp0';
  }

  @override
  String puFromTo(String what, String from, String to) {
    return '$what $from → $to';
  }

  @override
  String get puWeekCount => 'Haftalar';

  @override
  String get puPercent => '1RM yüzdesi';

  @override
  String get puReps => 'Tekrar';

  @override
  String get puWarmups => 'Isınmalar';

  @override
  String get puRest => 'Dinlenme';

  @override
  String get puAdded => 'Eklendi';

  @override
  String get puRemoved => 'Kaldırıldı';

  @override
  String puReplacedBy(String exercise) {
    return 'Yerine geçen: $exercise';
  }

  @override
  String get puRestChanged => 'Dinlenme değişiyor';

  @override
  String get puWarmupsChanged => 'Isınma setleri değişiyor';

  @override
  String get puTechniqueChanged => 'Son set tekniği değişiyor';

  @override
  String get puSubstitutesChanged => 'Yedek egzersizler değişiyor';

  @override
  String get puOtherChanged => 'Sıra, süperset ya da kayıt şekli değişiyor';

  @override
  String puNotes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count egzersizin notları yeniden yazıldı.',
      one: '1 egzersizin notu yeniden yazıldı.',
    );
    return '$_temp0';
  }

  @override
  String puVideos(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count egzersizin videoları değişiyor.',
      one: '1 egzersizin videosu değişiyor.',
    );
    return '$_temp0';
  }

  @override
  String puRenamed(String from, String to) {
    return '$from artık şu adla: $to.';
  }

  @override
  String bpWeekPager(String unit, int week, int total) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'döngü',
      'other': 'hafta',
    });
    return '$week. $_temp0 / $total';
  }

  @override
  String get chartRange1M => '1A';

  @override
  String get chartRange3M => '3A';

  @override
  String get chartRange6M => '6A';

  @override
  String get chartRange1Y => '1Y';

  @override
  String get chartRangeAll => 'Tümü';

  @override
  String get bodyChartRangeTooFew =>
      'Bu aralıkta ikiden az tartı var. Daha uzun bir aralık seç.';

  @override
  String get libFilterShow => 'Göster';

  @override
  String libFilterOnlyGym(String gym) {
    return 'Yalnızca salonda olanlar: $gym';
  }

  @override
  String libFilterGymHides(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count egzersizi gizliyor',
      one: '1 egzersizi gizliyor',
      zero: 'Burada bir şey gizlemiyor',
    );
    return '$_temp0';
  }

  @override
  String thProgramSpot(String unit, String program, int week, int day) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'döngü',
      'other': 'hafta',
    });
    return '$program · $week. $_temp0 · $day. gün';
  }

  @override
  String thProgramDay(String program, int day) {
    return '$program · $day. gün';
  }

  @override
  String thWeekDay(String unit, int week, int day) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'döngü',
      'other': 'hafta',
    });
    return '$week. $_temp0 · $day. gün';
  }

  @override
  String get thPlannedEyebrow => 'Bugün planlı';

  @override
  String thAboutMinutes(int minutes) {
    return 'yaklaşık $minutes dk';
  }

  @override
  String thMoreExercises(int count) {
    return 've $count tane daha';
  }

  @override
  String thAlsoToday(String what) {
    return 'Bugün ayrıca: $what';
  }

  @override
  String get thDoSomethingElse => 'Başka bir şey yap';

  @override
  String get thTrainAnyway => 'Yine de çalış';

  @override
  String get thStart => 'Başla';

  @override
  String thInsteadOf(String name) {
    return 'Yerine geçtiği: $name';
  }

  @override
  String get thInsteadOfRest => 'Dinlenme gününde çalış';

  @override
  String thStaysPlanned(String name) {
    return 'Sen atlamadıkça $name planda kalır.';
  }

  @override
  String get thOptSmart => 'Akıllı antrenman';

  @override
  String get thOptSmartBody => 'Dinlenmiş kaslarına göre bugün için hazırlandı';

  @override
  String get thOptRoutine => 'Bir rutin';

  @override
  String get thOptRoutineNone => 'Bir tane oluştur ya da şablonla başla';

  @override
  String get thOptOtherDay => 'Bu haftanın başka bir günü';

  @override
  String get thOptCardio => 'Kardiyo';

  @override
  String get thOptCardioBody => 'Koşu, bisiklet, kürek ve daha fazlası';

  @override
  String get thOptEmpty => 'Boş antrenman';

  @override
  String get thOptEmptyBody => 'İlerledikçe egzersiz ekle';

  @override
  String get thOptSkip => 'Bu günü atla';

  @override
  String thAndMore(String names, int count) {
    return '$names ve $count tane daha';
  }

  @override
  String get thInProgress => 'Sürüyor';

  @override
  String thExercisesOf(int done, int total) {
    return '$done/$total egzersiz';
  }

  @override
  String thSetsOf(int done, int total) {
    return '$done/$total set';
  }

  @override
  String get thNext => 'Sonraki';

  @override
  String thElapsed(int minutes) {
    return '$minutes dk';
  }

  @override
  String get thEndWorkout => 'Antrenmanı sonlandır';

  @override
  String get thEndTitle => 'Bu antrenman sonlandırılsın mı?';

  @override
  String get thEndBody =>
      'Kaydettiklerin saklanır. Özetten yine düzenleyebilirsin.';

  @override
  String get thEndConfirm => 'Antrenmanı sonlandır';

  @override
  String get dsDoneToday => 'Bugün yapıldı';

  @override
  String dsTotal(String facts) {
    return 'Toplam: $facts';
  }

  @override
  String dsSessions(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count antrenman',
      one: '1 antrenman',
    );
    return '$_temp0';
  }

  @override
  String dsRecords(int count, String names) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count rekor',
      one: '1 rekor',
    );
    return '$_temp0: $names';
  }

  @override
  String thUpNext(String when) {
    return 'Sırada · $when';
  }

  @override
  String get thRestEyebrow => 'Dinlenme günü';

  @override
  String get thRestTitle => 'Toparlan ve daha güçlü dön';

  @override
  String get thRestBody =>
      'Toparlanma antrenmanın parçası. Uyku ve yürüyüş, fazladan bir antrenmandan daha çok işe yarar.';

  @override
  String get thPartLegs => 'Bacak';

  @override
  String get thPartPush => 'Göğüs, omuz, triceps';

  @override
  String get thPartPull => 'Sırt ve biceps';

  @override
  String get thReadyFresh => 'dinlenmiş';

  @override
  String get thReadyAlmost => 'neredeyse dinlenmiş';

  @override
  String get thReadyToday => 'bugün ilerleyen saatlerde hazır';

  @override
  String get thReadyTomorrow => 'yarın hazır';

  @override
  String thReadyOn(String weekday) {
    return '$weekday hazır';
  }

  @override
  String get thNothingEyebrow => 'Bugün planlı bir şey yok';

  @override
  String get thNothingTitle => 'Canın isterse çalış';

  @override
  String get thStartSmart => 'Akıllı antrenmanı başlat';

  @override
  String thSmartAbout(String title, int minutes) {
    return '$title · yaklaşık $minutes dk';
  }

  @override
  String get thRoutinesTitle => 'Ya da rutinlerinden biri';

  @override
  String thAllRoutines(int count) {
    return 'Hepsi ($count)';
  }

  @override
  String get thStartEmpty => 'Boş antrenman başlat';

  @override
  String get thWelcome => 'Hoş geldin';

  @override
  String get thFirstTitle => 'İlk antrenmanını yapalım';

  @override
  String get thFirstBody =>
      'Hazır bir program seç, Bugün her gün ne çalışacağını göstersin.';

  @override
  String get thPickProgram => 'Program seç';

  @override
  String thCycleWorkouts(int done, int planned) {
    String _temp0 = intl.Intl.pluralLogic(
      planned,
      locale: localeName,
      other: 'Bu döngüde $done/$planned antrenman',
      one: 'Bu döngüde $done/1 antrenman',
    );
    return '$_temp0';
  }

  @override
  String thLiftingDays(int done, int planned) {
    return '$done/$planned ağırlık günü';
  }

  @override
  String thLiftingDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ağırlık günü',
      one: '1 ağırlık günü',
    );
    return '$_temp0';
  }

  @override
  String thCardioOf(int done, int target) {
    return '$done/$target dk kardiyo';
  }

  @override
  String thCardioMinutes(int minutes) {
    return '$minutes dk kardiyo';
  }

  @override
  String get thLegsRecovering => 'Bacaklar toparlanıyor';

  @override
  String get thLegsFresh => 'Bacaklar dinlenmiş';

  @override
  String get thUpperRecovering => 'Üst vücut toparlanıyor';

  @override
  String get thUpperFresh => 'Üst vücut dinlenmiş';

  @override
  String thStripDay(String day, String state) {
    return '$day: $state';
  }

  @override
  String get thStripTrained => 'çalışıldı';

  @override
  String get thStripLifting => 'ağırlık planlı';

  @override
  String get thStripCardio => 'kardiyo planlı';

  @override
  String get thStripFree => 'plan yok';

  @override
  String get cardioYourWeek => 'Haftan';

  @override
  String get cardioWeeklyTarget => 'Haftalık hedef';

  @override
  String get cardioTargetNone => 'Hedef yok';

  @override
  String get cardioNoCardioPlanned => 'Senin için kardiyo planlanmaz';

  @override
  String get cardioAfterLifting => 'Ağırlıktan sonra';

  @override
  String get cardioAfterLiftingHint =>
      'Ağırlık gününü bitiren kısa ve kolay bir blok';

  @override
  String get cardioStandalone => 'Ayrı seanslar';

  @override
  String get cardioStandaloneHint => 'Ağırlık olmayan günlerde';

  @override
  String get cardioShapeLength => 'Uzunluk';

  @override
  String get cardioShapeActivity => 'Etkinlik';

  @override
  String cardioSettingsRowSubtitle(int minutes, String shapes) {
    return 'Haftada $minutes dk · $shapes';
  }

  @override
  String get cardioShapesBoth => 'ağırlıktan sonra + ayrı';

  @override
  String get cardioShapesAfter => 'ağırlıktan sonra';

  @override
  String get cardioShapesStandalone => 'ayrı';

  @override
  String get cardioSettingsRowNone => 'Kardiyo planlı değil';

  @override
  String get wpReasonAfterLifting =>
      'Ağırlıktan sonra kolay bir soğuma: zaten ısınmışsın, bu yüzden ısınma yok.';

  @override
  String get cardioWhyAfterLifting =>
      'Bugünkü ağırlıktan sonra kısa ve kolay bir blok: ısınma yok, doğrudan 2. bölge.';

  @override
  String wpPlusCardio(int minutes) {
    return '+ $minutes dk kardiyo';
  }

  @override
  String get daWhyAfterLifting =>
      'Ağırlık sonrası kolay bloğun hâlâ yapılacak.';

  @override
  String get gymWeightBands => 'Direnç bantları';

  @override
  String get gymBandsUnlisted => 'Liste yok · herhangi bir renk';

  @override
  String gymBandsSummary(int count, String from, String to) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count bant',
      one: '1 bant',
    );
    return '$_temp0 · $from – $to';
  }

  @override
  String get gymBandsHint =>
      'En hafif önce. Sıralamak için sürükle: bu sıra, en kolaydan en zora merdivendir.';

  @override
  String get gymBandsEmpty =>
      'Listede bant yok. Seninkileri ekleyene kadar setler düz renklerden seçer.';

  @override
  String get gymBandsStartPower => 'Güç bantları';

  @override
  String get gymBandsStartMini => 'Mini bantlar';

  @override
  String get gymBandsStartFrom => 'Yaygın bir takımla başla';

  @override
  String get gymBandAdd => 'Bant ekle';

  @override
  String get gymBandsSort => 'Dirence göre sırala';

  @override
  String get gymBandsClear => 'Listeyi temizle';

  @override
  String gymBandEdit(String band) {
    return 'Düzenle: $band';
  }

  @override
  String get gymBandColour => 'Renk';

  @override
  String get gymBandName => 'Ad';

  @override
  String get gymBandNameHint => 'İsteğe bağlı, örn. Hafif ya da 41 mm';

  @override
  String gymBandResistance(String unit) {
    return 'Direnç ($unit)';
  }

  @override
  String get gymBandResistanceHint =>
      'İsteğe bağlı. Bantlar aralıkla satılır; tek değer yeterli.';

  @override
  String get gymBandFrom => 'En az';

  @override
  String get gymBandTo => 'En çok';

  @override
  String get gymBandCount => 'Kaç tane';

  @override
  String get gymBandRemove => 'Bandı kaldır';

  @override
  String gymBandRange(String from, String to) {
    return '$from–$to';
  }

  @override
  String get choiceGymBands => 'Bu salonun bantları';

  @override
  String get choiceGymBandsAssist => 'Salonun bantları, destek olarak';

  @override
  String get choiceGymBandsResist => 'Salonun bantları, yük olarak';

  @override
  String get choiceGymBandsHelp =>
      'Her set, çalıştığın salonun bantlarından birini en hafiften en ağıra seçer. Bant listesi olmayan salon düz renkler sunar.';

  @override
  String get bandRoleTitle => 'Bant';

  @override
  String get bandRoleAssists => 'Destek olur';

  @override
  String get bandRoleResists => 'Yük olur';

  @override
  String get bandRoleAssistsHelp =>
      'Daha hafif bant daha zordur; bantsız en zorudur.';

  @override
  String get bandRoleResistsHelp =>
      'Daha ağır bant daha zordur. Set başına bir bant.';

  @override
  String get bandTarget => 'Hedef bant';

  @override
  String get bandTargetNone => 'Yok';

  @override
  String bandTargetSummary(String band) {
    return '$band bant';
  }

  @override
  String get choiceUseOwnList => 'Bunun yerine özel liste kullan';

  @override
  String bandEstimatedLoad(String weight) {
    return '≈ $weight tahmini';
  }

  @override
  String get cardioPhaseHaptics => 'Evre değişince titre';

  @override
  String get cardioPhaseHapticsHint =>
      'Kardiyo seansı sonraki evreye geçince telefonda ve Apple Watch’ta güçlü bir titreşim.';

  @override
  String get cardioPhaseCues => 'Evre değişimini göster ve seslendir';

  @override
  String get cardioPhaseCuesHint =>
      '3 saniyelik geri sayım ve tam ekran bildirim, dinlenme sayacının sesiyle.';

  @override
  String cardioPhaseOf(int phase, int phases) {
    return '$phase. evre / $phases';
  }

  @override
  String cardioRoundOf(int round, int rounds) {
    return '$round. tur / $rounds';
  }

  @override
  String get cardioPhaseLeft => 'kaldı';

  @override
  String cardioPhaseThen(String phase) {
    return 'Sonra $phase';
  }

  @override
  String get cardioPhaseLast => 'Son evre';

  @override
  String get cardioPhaseByHand => 'Bitince Sonraki’ne dokun';

  @override
  String get cardioPhaseRestart => 'Evreyi baştan al';

  @override
  String get cardioPhaseRestarted => 'Evre baştan başladı';

  @override
  String get cardioPhaseTimeline => 'Seans';

  @override
  String cardioPhaseToGo(String time) {
    return '$time kaldı';
  }

  @override
  String get cardioPhaseNow => 'Şimdi';

  @override
  String cardioPhaseStartsIn(String phase) {
    return 'Sıradaki $phase';
  }

  @override
  String cardioPhaseStarted(String phase) {
    return 'Şimdi: $phase';
  }

  @override
  String get cardioLiveFullScreen => 'Tam ekran';

  @override
  String get cardioLiveFullScreenHint =>
      'Bitirdiğinde süre, mesafe ve nabız sonraki sete kaydedilir.';

  @override
  String get devicesHeartFrom => 'Nabız kaynağı';

  @override
  String devicesHeartUsing(String device) {
    return '$device kullanılıyor';
  }

  @override
  String devicesHeartFallback(String primary, String device) {
    return '$primary veri göndermiyor · $device kullanılıyor';
  }

  @override
  String get devicesHeartNone => 'Nabız gelmiyor';

  @override
  String get devicesHeartInUse => 'Kullanılan nabız';

  @override
  String get tabWellness => 'Zindelik';

  @override
  String get profileExercisesHint => 'Kitaplık, özel egzersizlerin, videolar';

  @override
  String get wlRowOff => 'Kapalı';

  @override
  String get wlRowOn => 'Açık';

  @override
  String wlRowOnWith(String store) {
    return 'Açık · $store';
  }

  @override
  String get wlPageOn => 'Hepsi tek yerde';

  @override
  String get wlPageOff => 'Kapalı';

  @override
  String get wlMasterOnHint =>
      'Bugün’de hazırlık, uyku ve kas ağrısı; ayrıca Zindelik sekmesi';

  @override
  String get wlMasterOffHint => 'Kapalı: Bugün’de kart ve Zindelik sekmesi yok';

  @override
  String get wlGroupConnections => 'Bağlantılar';

  @override
  String get wlGroupToday => 'Bugün’de';

  @override
  String get wlGroupTab => 'Zindelik sekmesinde';

  @override
  String get wlGroupSleep => 'Uyku';

  @override
  String get wlGroupData => 'Veriler';

  @override
  String get wlSyncHint =>
      'Antrenmanları ve vücut ağırlığını yazar; uyku ve kalp verilerini okur';

  @override
  String get wlSyncHintOff =>
      'Antrenmanlarını ve vücut ağırlığını yazmayı sürdürür';

  @override
  String get wlAllowAction => 'İzin ver';

  @override
  String get wlSoreness => 'Kas ağrısı';

  @override
  String get wlSorenessHint => 'Hâlâ toparlanan kaslar';

  @override
  String get wlScores => 'Hazırlık ve Uyku puanları';

  @override
  String get wlScoresHint => 'Kapalıyken ikisi de gizlenir, Bugün’de de';

  @override
  String get wlTrainingLoad => 'Antrenman yükü';

  @override
  String get wlTrainingLoadHint => 'Zorlanma göstergesi ve yük kartı';

  @override
  String get wlShownWithActivity =>
      'Etkinlik kaydettiğinde ya da içe aktardığında görünür';

  @override
  String get wlMuscleRecovery => 'Kas toparlanması';

  @override
  String get wlBiomarkers => 'Biyobelirteçler';

  @override
  String get wlBodyWeightOnly => 'Saat olmadan yalnızca vücut ağırlığı';

  @override
  String get wlNeedsWatch => 'Saat gerekir';

  @override
  String get wlSleepGoal => 'Uyku hedefi';

  @override
  String get wlSleepGoalBody =>
      'Sıradan bir gecede hedeflediğin uyku. Antrenman ve uyku borcu buna eklenir.';

  @override
  String get wlSleepGoalSteps => '15 dk’lık adımlar · 6 sa – 10 sa';

  @override
  String wlHours(int hours) {
    return '$hours sa';
  }

  @override
  String wlHoursMinutes(int hours, String minutes) {
    return '$hours sa $minutes';
  }

  @override
  String wlDuration(int hours, String minutes) {
    return '$hours sa $minutes dk';
  }

  @override
  String wlMinutes(int minutes) {
    return '$minutes dk';
  }

  @override
  String get wlDone => 'Tamam';

  @override
  String get wlReadiness => 'Hazırlık';

  @override
  String get wlSleep => 'Uyku';

  @override
  String get wlStrain => 'Zorlanma';

  @override
  String get wlNoData => 'Veri yok';

  @override
  String get wlNeedsAccess => 'Erişim gerekli';

  @override
  String get wlLearning => 'Öğreniyor';

  @override
  String get wlNotScored => 'Henüz puan yok';

  @override
  String wlAsleep(String time) {
    return '$time uyudun';
  }

  @override
  String wlLearningCount(int nights, int total) {
    return '$nights/$total';
  }

  @override
  String get wlNoSleepLastNight => 'Dün gece için uyku verisi yok';

  @override
  String get wlNoSleepThatNight => 'O gece için uyku verisi yok';

  @override
  String wlLearningOf(int nights, int total) {
    return 'Normalini öğreniyor: $nights/$total gece';
  }

  @override
  String wlStrainPoints(int points) {
    String _temp0 = intl.Intl.pluralLogic(
      points,
      locale: localeName,
      other: '$points yük puanı',
      one: '1 yük puanı',
    );
    return '$_temp0';
  }

  @override
  String wlStrainSub(int points) {
    String _temp0 = intl.Intl.pluralLogic(
      points,
      locale: localeName,
      other: '$points puan',
      one: '1 puan',
    );
    return '$_temp0';
  }

  @override
  String get wlNothingYet => 'Bugün henüz bir şey yok';

  @override
  String get wlRestDay => 'Bir dinlenme günü';

  @override
  String get wlAddTitle => 'Uyku ve Hazırlık ekle';

  @override
  String get wlAddBody =>
      'Her sabah bir Hazırlık ve bir Uyku puanı, düşük bir günde de daha hafif antrenman önerisi.';

  @override
  String wlConnect(String store) {
    return '$store bağla';
  }

  @override
  String get wlConnectNote =>
      'Yalnızca okuma. Hesabına yalnızca bunu açarsan gider.';

  @override
  String get wlNewTitle => 'Yeni: Uyku ve Hazırlık';

  @override
  String wlNewBody(String store) {
    return 'Antrenmanların zaten $store ile eşitleniyor. Uyku ve kalp verilerine izin ver, Sore Today geceni ve sabahını puanlasın.';
  }

  @override
  String get wlStatusCalibrating => 'Kalibre ediliyor';

  @override
  String get wlStatusBelow => 'Normalin altında';

  @override
  String get wlStatusSteady => 'Dengeli';

  @override
  String get wlStatusBuilding => 'Artırıyor';

  @override
  String get wlStatusPushing => 'Yükleniyor';

  @override
  String get wlStatusOverreaching => 'Aşırı yük';

  @override
  String get wlLineCalibrating =>
      'Normal haftanı öğreniyor: 4 hafta ve 8 antrenman günü sürer.';

  @override
  String get wlLineBelow => 'Normal haftandan az.';

  @override
  String get wlLineSteady => 'Seviyeni koruyorsun.';

  @override
  String get wlLineBuilding => 'Normalden biraz fazla: ilerleme buradan gelir.';

  @override
  String get wlLinePushing =>
      'Büyük bir hafta; uykuna ve Hazırlığına dikkat et.';

  @override
  String get wlLineOverreaching => 'Normal haftanın çok üstünde.';

  @override
  String wlLoadWeek(int points, String ratio) {
    String _temp0 = intl.Intl.pluralLogic(
      points,
      locale: localeName,
      other: '7 günde $points puan · normal haftanın ×$ratio katı',
      one: '7 günde 1 puan · normal haftanın ×$ratio katı',
    );
    return '$_temp0';
  }

  @override
  String wlLoadWeekPlain(int points) {
    String _temp0 = intl.Intl.pluralLogic(
      points,
      locale: localeName,
      other: '7 günde $points puan',
      one: '7 günde 1 puan',
    );
    return '$_temp0';
  }

  @override
  String wlUsualMark(int points) {
    return 'normal $points';
  }

  @override
  String wlLiftingPoints(int points) {
    return 'Ağırlık $points';
  }

  @override
  String wlCardioPoints(int points) {
    return 'Kardiyo $points';
  }

  @override
  String wlLastNight(String from, String to) {
    return 'Dün gece $from – $to';
  }

  @override
  String get wlHrv => 'HRV';

  @override
  String get wlNightHr => 'Gece nabzı';

  @override
  String get wlBreathing => 'Solunum';

  @override
  String get wlSpo2 => 'SpO₂';

  @override
  String get wlTemperature => 'Sıcaklık';

  @override
  String get wlTimeAsleep => 'Uyku süresi';

  @override
  String get wlBodyWeight => 'Vücut ağırlığı';

  @override
  String get wlVo2max => 'VO₂ max';

  @override
  String get wlSteps => 'Adım';

  @override
  String get wlActiveEnergy => 'Aktif enerji';

  @override
  String get wlTyped => 'elle girildi';

  @override
  String get wlStrainLoadTitle => 'Zorlanma ve yük';

  @override
  String wlScaleLine(int points, int reads) {
    return 'Normal antrenman günün $points puan; böyle bir gün $reads olarak görünür.';
  }

  @override
  String get wlScaleDefault =>
      '6 haftada 6 antrenman günü olana kadar Zorlanma 75’lik bir ölçek kullanır: 75 puanlık bir gün 63 olarak görünür.';

  @override
  String get wlStrainInfo =>
      'Zorlanma, günün antrenmanının yük puanı olarak karşılığıdır: her çalışma seti 3, kolay set 1,5 puandır; her kardiyo dakikası nabız bölgesine göre sayılır. Kendi normal antrenman gününe göre ölçeklenir; çoğu sporcuda böyle bir gün yaklaşık 60 olarak görünür.';

  @override
  String get wlLoadInfo =>
      'Antrenman yükü, son 7 günün yük puanlarını normal haftanla (son 6 hafta ÷ 6) karşılaştırır. Haftayı anlatır; hiçbir şeyi öngörmez.';

  @override
  String get wlSessions => 'Bugün';

  @override
  String wlHardSets(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count zor set × 3',
      one: '1 zor set × 3',
    );
    return '$_temp0';
  }

  @override
  String wlEasySets(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count kolay set × 1,5',
      one: '1 kolay set × 1,5',
    );
    return '$_temp0';
  }

  @override
  String wlZoneMinutes(int minutes, int zone, String weight) {
    return '$zone. bölgede $minutes dk × $weight';
  }

  @override
  String wlCardioMinutes(int minutes, String weight) {
    return '$minutes dk × $weight';
  }

  @override
  String get wlLoadPoints => 'Yük puanları';

  @override
  String wlTotalPoints(int points) {
    return '= $points';
  }

  @override
  String get wlNoTraining => 'Bu gün antrenman yok.';

  @override
  String wlLoadAgainst(int points, int usual) {
    String _temp0 = intl.Intl.pluralLogic(
      points,
      locale: localeName,
      other: 'Son 7 günde $points puan, normal hafta $usual.',
      one: 'Son 7 günde 1 puan, normal hafta $usual.',
    );
    return '$_temp0';
  }

  @override
  String get wlSixWeeks => '6 hafta';

  @override
  String get wlBlocks => '7 günlük bloklar';

  @override
  String get wlUsualWeek => 'Normal hafta';

  @override
  String get wlLifting => 'Ağırlık antrenmanı';

  @override
  String get wlCardio => 'Kardiyo';

  @override
  String get wlSetsPerMuscle => 'Kas başına set';

  @override
  String get wlInProgress => 'İlerleme’de';

  @override
  String get wlWorkout => 'Antrenman';

  @override
  String get wlSorenessOverline => 'KAS AĞRISI';

  @override
  String wlRecovering(String muscles) {
    return 'Toparlanıyor: $muscles';
  }

  @override
  String wlFromWorkouts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Son $count antrenmanından',
      one: 'Son antrenmanından',
    );
    return '$_temp0';
  }

  @override
  String get wlExportNote =>
      'Dosyada sağlık verilerin var: uyku, kalp, check-in’ler ve Hazırlık.';

  @override
  String get wlInfo => 'Bu nedir?';

  @override
  String get ciOverline => 'CHECK-IN';

  @override
  String get ciPastOverline => 'BU GÜN İÇİN CHECK-IN YOK';

  @override
  String get ciThreeQuestions => 'Üç soru';

  @override
  String get ciQuestion => 'Bu sabah nasıl hissediyorsun?';

  @override
  String ciPastQuestion(String weekday) {
    return '$weekday sabahı nasıl hissettin?';
  }

  @override
  String get ciBody => 'Kas ağrın, dinlenmişliğin ve stresin ne durumda.';

  @override
  String get ciBodyNight =>
      'Kas ağrın, dinlenmişliğin ve stresin ne durumda, bir de ne zaman uyudun.';

  @override
  String get ciCheckIn => 'Check-in yap';

  @override
  String get ciNotToday => 'Bugün değil';

  @override
  String get ciAdd => 'Check-in ekle';

  @override
  String get ciLeaveEmpty => 'Boş bırak';

  @override
  String get ciSheetTitle => 'Sabah check-in’i';

  @override
  String get ciTodayTitle => 'Bugünkü check-in';

  @override
  String ciAnsweredAt(String time) {
    return 'yanıtlandı: $time';
  }

  @override
  String get ciChangeAnyTime => 'Bugün istediğin zaman değiştir.';

  @override
  String get ciLastNight => 'Dün gece';

  @override
  String get ciClear => 'Temizle';

  @override
  String get ciBedtime => 'Yatış';

  @override
  String get ciWakeTime => 'Kalkış';

  @override
  String get ciSetTime => 'Ayarla';

  @override
  String get ciNightHint =>
      'Saatten gece verisi yok: ne zaman uyuduğunu ekle ya da boş geç.';

  @override
  String ciInBed(String time) {
    return '$time yatakta';
  }

  @override
  String get ciSleepQuality => 'Uyku kalitesi';

  @override
  String get ciQualityLow => '1 kötü';

  @override
  String get ciQualityHigh => '5 harika';

  @override
  String get ciSoreness => 'Kas ağrısı';

  @override
  String get ciSorenessLow => '1 yok';

  @override
  String get ciSorenessHigh => '5 çok ağrılı';

  @override
  String get ciRested => 'Dinlenmişlik';

  @override
  String get ciRestedQuestion => 'Ne kadar dinlenmiş hissediyorsun?';

  @override
  String get ciRestedLow => '1 bitkin';

  @override
  String get ciRestedHigh => '5 dinç';

  @override
  String get ciStress => 'Stres';

  @override
  String get ciStressLow => '1 sakin';

  @override
  String get ciStressHigh => '5 çok stresli';

  @override
  String get ciHeart => 'Dinlenik nabız ya da HRV';

  @override
  String get ciOptional => 'isteğe bağlı';

  @override
  String get ciRestingHr => 'Dinlenik nabız';

  @override
  String get ciBpm => 'bpm';

  @override
  String get ciHrv => 'HRV';

  @override
  String get ciMs => 'ms';

  @override
  String ciRange(int low, int high) {
    return '$low – $high';
  }

  @override
  String get ciSave => 'Kaydet';

  @override
  String get ciConfirmTitle => 'Bu doğru mu?';

  @override
  String ciConfirmShort(String from, String to, String length) {
    return '$from – $to arası $length uyku demek. Bir saatten azı nadirdir: kalkış saatini kontrol et.';
  }

  @override
  String ciConfirmLong(String from, String to, String length) {
    return '$from – $to arası $length uyku demek. 14 saatten fazlası nadirdir: yatış saatini kontrol et.';
  }

  @override
  String get ciChange => 'Değiştir';

  @override
  String get ciConfirmSave => 'Evet, kaydet';

  @override
  String get ciAnswersTitle => 'Bu sabahki check-in';

  @override
  String get ciPastAnswersTitle => 'O sabahki check-in';

  @override
  String ciOfFive(int value) {
    return '$value/5';
  }

  @override
  String get ciOfFiveSuffix => ' / 5';

  @override
  String ciNightLine(String from, String to, String length) {
    return 'Kaydedilen gece $from – $to, $length yatakta';
  }

  @override
  String ciQualityLine(String answer) {
    return 'kalite $answer';
  }

  @override
  String ciTypedHr(int bpm) {
    return 'Dinlenik nabız $bpm bpm';
  }

  @override
  String ciTypedHrv(int ms) {
    return 'HRV $ms ms';
  }

  @override
  String ciYouSaid(String answer) {
    return 'Bu sabahki yanıtın: $answer';
  }

  @override
  String get wlDailyCheckIn => 'Günlük check-in';

  @override
  String get wlDailyCheckInHint =>
      'Ağrı, dinlenmişlik, stres: her sabah üç dokunuş';

  @override
  String get wlCheckInShown => 'Check-in';

  @override
  String get wlCheckInShownHint => 'Bu sabahki yanıtlar';

  @override
  String wlSetUpBody(String store) {
    return 'Adım adım aç: neler alırsın, $store bağlantısı, sabah check-in’i.';
  }

  @override
  String get wlSetUp => 'Zindelik’i kur';

  @override
  String get wlSetUpNote =>
      'Daha önce toplanan veriler, sen silene kadar kalır.';

  @override
  String wlDaysCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count gün',
      one: '1 gün',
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
    return '$days ve $checkIns kayıtlı';
  }

  @override
  String wlStoredOne(String what) {
    return '$what kayıtlı';
  }

  @override
  String get wgWhatTitle => 'Toparlanmana göre çalış';

  @override
  String get wgWhatBody =>
      'Sore Today geceni ve antrenmanını okur, her sabah ne kadar yükleneceğini söyler.';

  @override
  String get wgWhatToday => 'Bugün’de Hazırlık ve kas ağrısı';

  @override
  String get wgWhatTodayHint => 'Her sabah, antrenmandan önce';

  @override
  String get wgWhatLighter =>
      'Düşük bir günde Bugün; sabit ağırlık, daha hafif antrenman ya da daha kolay kardiyo sunar';

  @override
  String get wgWhatLighterHint => 'Sen seçersin ve yalnızca o gün geçerlidir';

  @override
  String get wgWhatTab => 'Zindelik sekmesi';

  @override
  String get wgWhatTabHint => 'Uyku, zorlanma, enerji ve eğilimlerin';

  @override
  String get wgTurnOn => 'Zindelik’i aç';

  @override
  String get wgNotNow => 'Şimdi değil';

  @override
  String get wgConnectBody =>
      'Saatin ya da yüzüğün uykunu zaten kaydediyor. Sore Today bunu okuyup geceni ve sabahını puanlar.';

  @override
  String get wgReadSleep => 'Uyku';

  @override
  String get wgReadSleepHint => 'Evreler, uyku süresi, yatış saati';

  @override
  String get wgReadHeart => 'Nabız değişkenliği ve gece nabzı';

  @override
  String get wgReadHeartHint => 'Kendi normaline göre';

  @override
  String get wgReadBody => 'Solunum, SpO₂ ve sıcaklık';

  @override
  String get wgReadBodyHint => 'Yalnızca uyarmak için, asla puan eklemez';

  @override
  String get wgWrites => 'Antrenmanlarını ve vücut ağırlığını yazar';

  @override
  String get wgWritesHint => 'Eşitlemenin bugün yaptığı gibi';

  @override
  String wgConnectNote(String store) {
    return 'Yalnızca okuma. Hesabının eşitlemesine izin vermedikçe bu telefonda kalır. Sırada izin penceresi var: $store.';
  }

  @override
  String get wgCheckInTitle => 'Her sabah check-in yap';

  @override
  String get wgCheckInBody =>
      'Ağrın, dinlenmişliğin, stresin: üç kısa soru. Saatin bunu hissedemez.';

  @override
  String get wgCheckInNote =>
      'Saatin yok mu? Check-in ne zaman uyuduğunu da sorar.';

  @override
  String get wgTurnOnCheckIn => 'Aç';

  @override
  String get wgDoneTitle => 'Zindelik açık';

  @override
  String get wgDoneBody =>
      'Zorlanma ve antrenman yükü şimdi kayıtlarından başlar; gecelerin ve check-in’lerin bugünden itibaren saklanır.';

  @override
  String get wgConnected => 'Bağlı';

  @override
  String get wgNotConnected => 'Bağlı değil';

  @override
  String get wgMorningCheckIn => 'Sabah check-in’i';

  @override
  String get wgSorenessOnToday => 'Bugün’de kas ağrısı';

  @override
  String get wgTabAdded => 'Sekme çubuğuna eklendi';

  @override
  String get wgWhere => 'Bunları Profil → Zindelik bölümünden değiştir.';

  @override
  String get wgNewOverline => 'YENİ';

  @override
  String get wgNewTitle => 'Yeni: Zindelik';

  @override
  String get wgNewBody =>
      'Her sabah burada ağrıyan kasların, günlük check-in ve zorlanma ile antrenman yükünü gösteren Zindelik sekmesi.';

  @override
  String get wgSetItUp => 'Kur';

  @override
  String get wgNewNote => 'Yaklaşık bir dakika. Sonra: Profil → Zindelik.';

  @override
  String get slGreat => 'Harika';

  @override
  String get slGood => 'İyi';

  @override
  String get slFair => 'Orta';

  @override
  String get slPoor => 'Kötü';

  @override
  String get slTimeAsleep => 'Uyku süresi';

  @override
  String get slEfficiency => 'Verimlilik';

  @override
  String get slContinuity => 'Süreklilik';

  @override
  String get slDeepSleep => 'Derin uyku';

  @override
  String get slRemSleep => 'REM uykusu';

  @override
  String get slDip => 'Nabız düşüşü';

  @override
  String get slBedtimeConsistency => 'Yatış düzeni';

  @override
  String slWeight(String weight) {
    return '× %$weight';
  }

  @override
  String get slDeep => 'Derin';

  @override
  String get slRem => 'REM';

  @override
  String get slLight => 'Hafif';

  @override
  String get slAwake => 'Uyanık';

  @override
  String get slLoggedByYou => 'Sen kaydettin';

  @override
  String slAsleepNeeded(String needed) {
    return 'uykuda · $needed gerekli';
  }

  @override
  String slInBedNeeded(String needed) {
    return 'yatakta · $needed gerekli';
  }

  @override
  String slTonight(String time) {
    return 'Bu gece: $time';
  }

  @override
  String slDebt(String time) {
    return 'Borç $time';
  }

  @override
  String slOfNeeded(String asleep, String needed) {
    return 'Uyku $asleep · $needed gerekli';
  }

  @override
  String slInBedOfNeeded(String inBed, String needed) {
    return 'Yatakta $inBed · $needed gerekli';
  }

  @override
  String slEfficiencyValue(int percent) {
    return 'Yatakta geçen sürenin %$percent kadarı';
  }

  @override
  String slAwakenings(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count uyanma',
      one: '1 uyanma',
      zero: 'Uyanma yok',
    );
    return '$_temp0';
  }

  @override
  String slOf(String value, String target) {
    return '$value/$target';
  }

  @override
  String slDipValue(int percent, int day, int night) {
    return '%$percent: gündüz $day bpm, gece $night';
  }

  @override
  String slAsleepAt(String time) {
    return 'Uykuya dalış $time';
  }

  @override
  String slInBedAt(String time) {
    return 'Yatağa giriş $time';
  }

  @override
  String slNoUsualBedtime(String at) {
    return '$at. Alışılmış yatış saati için bir haftada 3 gece gerekir';
  }

  @override
  String slAtUsual(String at, String usual) {
    return '$at, her zamanki $usual';
  }

  @override
  String slAfterUsual(String at, int minutes, String usual) {
    return '$at, her zamanki $usual saatinden $minutes dk sonra';
  }

  @override
  String slBeforeUsual(String at, int minutes, String usual) {
    return '$at, her zamanki $usual saatinden $minutes dk önce';
  }

  @override
  String get slMissingStages =>
      'Bu gece için evre kaydedilmedi, bu yüzden derin uyku ve REM uykusu dışarıda kalır.';

  @override
  String get slMissingDip =>
      'Önceki günün nabzı olmadan nabız düşüşü dışarıda kalır.';

  @override
  String get slMissingBedtime =>
      'Yatış düzeni, son 7 gecenin 3’ü gelince başlar.';

  @override
  String get slMissingRest => 'Diğer bölümler daha çok sayılır.';

  @override
  String get slQuality => 'Kalite';

  @override
  String slYouSaid(int quality) {
    return 'Yanıtın: $quality/5';
  }

  @override
  String get slBedtime => 'Yatış';

  @override
  String get slToday => 'Bugün';

  @override
  String slBankShort(String time) {
    return 'Son 7 gecede $time eksik';
  }

  @override
  String slBankAhead(String time) {
    return 'Son 7 gecede $time fazla';
  }

  @override
  String get slBankEven => 'Son 7 gecede dengede';

  @override
  String get slBankCaption =>
      'Hedefine göre dakikalar, en yenisi sağda. Son geceler en çok sayılır; borç birkaç gecede ödenir.';

  @override
  String slPlus(String time) {
    return '+ $time';
  }

  @override
  String get slYourGoal => 'Hedefin';

  @override
  String get slForTraining => 'Günün antrenmanı için';

  @override
  String slPoints(int points) {
    String _temp0 = intl.Intl.pluralLogic(
      points,
      locale: localeName,
      other: '$points puan',
      one: '1 puan',
    );
    return '$_temp0';
  }

  @override
  String get slPayingBack => 'Borç ödeme';

  @override
  String slQuarterOf(String time) {
    return '$time borcun dörtte biri';
  }

  @override
  String get slChangeGoal => 'Uyku hedefini değiştir';

  @override
  String get slLast14 => 'Son 14 gece';

  @override
  String slGoal(String goal) {
    return 'hedef $goal';
  }

  @override
  String get slBank => 'Uyku bankası';

  @override
  String get slNeededTonight => 'Bu gece gereken uyku';

  @override
  String get slNeededAfter => 'Ertesi gece gereken uyku';

  @override
  String get slStages => 'Evreler';

  @override
  String get slContributors => 'Etkenler';

  @override
  String get slLastNight => 'Dün gece';

  @override
  String get slInfo =>
      'Uyku, ana uykunu ihtiyacın olan uykuya göre 100 üzerinden puanlar: uyku süresi, verimlilik, uyanmalar, derin uyku ve REM uykusu, nabzının ne kadar düştüğü ve her zamanki saatine ne kadar yakın yattığın. Check-in’de kaydettiğin gece; uzunluğu, kalite yanıtın ve yatış saatinle puanlanır.';

  @override
  String get slAsleep => 'uykuda';

  @override
  String get slInBed => 'yatakta';

  @override
  String slQualityOf(int quality) {
    return '$quality/5';
  }

  @override
  String get slQualityLabel => 'kalite';

  @override
  String get slChangeNight => 'Yatış ya da kalkış saatini değiştir';

  @override
  String get slLoggedNote =>
      'Saat ya da yüzük olmadan evre, verimlilik ve nabız düşüşü yok. Saatinin kaydettiği gece her zaman senin kaydettiğinin yerini alır.';

  @override
  String get slLoggedCaption =>
      'Kaydettiğin gece, gereken uyku ve uyku bankası için ölçülen gece gibi sayılır.';

  @override
  String get slNeedsWatchOrCheckIn => 'Saat ya da check-in gerekir';

  @override
  String get rdOverline => 'HAZIRLIK';

  @override
  String get rdHigh => 'Yüksek';

  @override
  String get rdModerate => 'Orta';

  @override
  String get rdLow => 'Düşük';

  @override
  String get rdFromWatch => 'Saatinden';

  @override
  String get rdFromCheckIn => 'Check-in’inden';

  @override
  String get rdFromBoth => 'Saatinden ve check-in’inden';

  @override
  String get rdLearningNormal => 'Normalini öğreniyor';

  @override
  String rdChipHrv(int value) {
    return 'HRV $value';
  }

  @override
  String rdChipNightHr(int value) {
    return 'Gece nabzı $value';
  }

  @override
  String rdChipSleep(int score) {
    return 'Uyku $score';
  }

  @override
  String get rdAddFeel => 'Nasıl hissettiğini ekle';

  @override
  String get rdAddFeelBody => 'Üç dokunuş; Hazırlık bunu hesaba katar.';

  @override
  String get rdLineBodySignals =>
      'Birkaç işaret normal aralığının dışında. Kolay bir gün iyi gelebilir.';

  @override
  String rdLineLowHard(String name) {
    return 'Hazırlığın düşük ve $name zor bir antrenman.';
  }

  @override
  String get rdLineLow =>
      'Hazırlığın bugün düşük. Kolay bir gün sana uyabilir.';

  @override
  String get rdLineOverreaching =>
      'Çok büyük bir antrenman haftası: normalinin çok üstünde.';

  @override
  String rdLineSleepDebt(String time) {
    return 'Bu hafta $time uyku eksiğin var.';
  }

  @override
  String get rdLineBouncedBack => 'İki düşük günün ardından yeniden Yüksek.';

  @override
  String get rdLineModerateHold =>
      'Hazırlığın biraz düşük. Bugün ağırlıklarını sabit tutmak uyabilir.';

  @override
  String rdLineModerate(String name) {
    return 'Hazırlığın orta. $name planlandığı gibi.';
  }

  @override
  String get rdLineModerateCardio =>
      'Hazırlığın orta. Kardiyon planlandığı gibi.';

  @override
  String get rdLineModerateFree => 'Hazırlığın orta. Normal bir gün.';

  @override
  String rdLineHigh(String name) {
    return 'Hazırlığın yüksek. $name için iyi bir gün.';
  }

  @override
  String get rdLineHighFree => 'Hazırlığın yüksek. Günün tadını çıkar.';

  @override
  String get rdLighterTitle => 'Bugün daha hafif mi?';

  @override
  String get rdRestTitle => 'Bugün daha kolay mı?';

  @override
  String get rdLighterBody =>
      'Üç ya da daha çok setli her egzersizde bir set az, planın RIR koyduğu yerde yedekte bir tekrar fazla, ağırlık artışı yok ve daha kolay kardiyo. Yalnızca bugün.';

  @override
  String get rdRestBody =>
      'Bugün dinlen ya da antrenmanı hafiflet. Planın olduğu gibi kalır.';

  @override
  String get rdGoLighter => 'Hafiflet';

  @override
  String get rdMoveIt => 'Taşı';

  @override
  String get rdAsPlanned => 'Planlandığı gibi çalış';

  @override
  String get rdRestToday => 'Bugün dinlen';

  @override
  String rdChoseLighter(String name) {
    return '$name bugün daha hafif.';
  }

  @override
  String get rdChoseMoved => 'Yarına taşındı.';

  @override
  String get rdChoseRestOnly => 'Bugün dinlenme.';

  @override
  String rdChoseRest(String name) {
    return 'Bugün dinlenme. $name planında kalır.';
  }

  @override
  String rdLighterNotice(String name) {
    return '$name bugün için hafifletildi';
  }

  @override
  String rdMovedNotice(String name) {
    return '$name yarına taşındı';
  }

  @override
  String get rdRestNotice => 'Dinlenme günü kaydedildi';

  @override
  String get rdCantMove => 'Bu gün yarına taşınamaz';

  @override
  String get rdHoldTitle => 'Bugün ağırlıkların sabit mi kalsın?';

  @override
  String get rdHoldBody =>
      'Her harekette geçen seferki ağırlıklar. Setler, tekrarlar ve kardiyo planlandığı gibi. Yalnızca bugün.';

  @override
  String get rdKeepWeights => 'Ağırlıkları koru';

  @override
  String get rdCardioTitle => 'Bugün daha kolay kardiyo mu?';

  @override
  String rdCardioBody(String name) {
    return '$name kolay tempoda (2. bölge) ve yaklaşık dörtte bir daha kısa. Yalnızca bugün.';
  }

  @override
  String get rdMakeEasier => 'Kolaylaştır';

  @override
  String get rdAsPlannedShort => 'Planlandığı gibi';

  @override
  String get rdNoteLearning => 'Normalin hâlâ öğreniliyor.';

  @override
  String get rdNoteCheckIn => 'Check-in’inden.';

  @override
  String rdHeldNotice(String name) {
    return '$name: ağırlıklar bugün için korundu';
  }

  @override
  String get rdCardioNotice => 'Kardiyo bugün için kolaylaştırıldı';

  @override
  String rdChoseHold(String name) {
    return '$name: geçen seferki ağırlıklar, yalnızca bugün.';
  }

  @override
  String rdChoseCardio(String name) {
    return '$name bugün daha kolay.';
  }

  @override
  String get rdHeldChip => 'Ağırlıklar korundu';

  @override
  String get rdEasierChip => 'Bugün daha kolay';

  @override
  String get wlGroupTraining => 'Antrenman';

  @override
  String get rdApplies => 'Değişiklikleri uygula';

  @override
  String get rdAppliesAsk => 'Her gün sor';

  @override
  String get rdAppliesAuto => 'Kendiliğinden';

  @override
  String get rdAppliesAutoHint => 'Normalin öğrenilince';

  @override
  String get rdAppliesSheetBody =>
      'Hazırlık sabit ağırlık ya da daha hafif antrenman önerdiğinde.';

  @override
  String get rdAppliesAskBody =>
      'Bugün bir kez sorar; sen seçersin. Yalnızca o gün geçerlidir.';

  @override
  String get rdAppliesAutoBody =>
      'Günün ilk antrenmanını başlatınca uygulanır, Geri al ile. Yalnızca normalin öğrenilince (21 gece); o zamana kadar Bugün sorar.';

  @override
  String rdWorkoutHold(int score) {
    return 'Hazırlık $score · bugün geçen seferki ağırlıklar.';
  }

  @override
  String rdWorkoutLighter(int score) {
    return 'Hazırlık $score · bugün daha hafif: bir set az, ağırlık artışı yok.';
  }

  @override
  String get rdWorkoutHoldPlain => 'Bugün geçen seferki ağırlıklar.';

  @override
  String get rdWorkoutLighterPlain =>
      'Bugün daha hafif: bir set az, ağırlık artışı yok.';

  @override
  String rdWorkoutEasier(int score) {
    return 'Hazırlık $score · bugün daha kolay kardiyo: 2. bölge, yaklaşık dörtte bir daha kısa.';
  }

  @override
  String get rdWorkoutEasierPlain =>
      'Bugün daha kolay kardiyo: 2. bölge, yaklaşık dörtte bir daha kısa.';

  @override
  String rdEasedIntervals(int rounds, String work, String main, int zone) {
    return 'Bugün daha kolay kardiyo: $rounds × $work interval yerine $zone. bölgede $main sabit tempo.';
  }

  @override
  String rdEasedShorter(int zone, String after, String before) {
    return 'Bugün daha kolay kardiyo: $zone. bölge, $before yerine $after.';
  }

  @override
  String rdEasedWhy(int score, String change) {
    return 'Hazırlık $score · $change';
  }

  @override
  String rdEasedTitle(int zone) {
    return 'Sabit tempo · $zone. bölge';
  }

  @override
  String get rdKeepOriginal => 'Aslını koru';

  @override
  String rdAutoHeldNotice(String name, int score) {
    return '$name: Hazırlık $score, ağırlıklar korundu';
  }

  @override
  String rdAutoLighterNotice(String name, int score) {
    return '$name: Hazırlık $score, hafifletildi';
  }

  @override
  String rdAutoEasierNotice(String name, int score) {
    return '$name: Hazırlık $score, kolaylaştırıldı';
  }

  @override
  String get rdLighterChip => 'Bugün daha hafif';

  @override
  String rdSubtitle(String date, String from, String to) {
    return '$date · dün gece $from – $to';
  }

  @override
  String get rdWentIntoIt => 'Neler hesaba katıldı';

  @override
  String get rdPartHrv => 'Nabız değişkenliği';

  @override
  String get rdPartNightHr => 'Gece nabzı';

  @override
  String get rdPartSleep => 'Uyku';

  @override
  String get rdPartBody => 'Vücut';

  @override
  String rdWeight(int percent) {
    return '× %$percent';
  }

  @override
  String get rdPts => 'puan';

  @override
  String rdAdds(String points) {
    return 'katkı $points';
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
  String get rdTyped => 'elle girildi';

  @override
  String rdSleepValue(int score, String band) {
    return 'Uyku puanı $score · $band';
  }

  @override
  String rdBodyValue(int rested, int soreness, int stress) {
    return 'Check-in: dinlenmişlik $rested, ağrı $soreness, stres $stress';
  }

  @override
  String get rdChange => 'Değiştir';

  @override
  String get rdLeftOut => 'hesaba katılmadı';

  @override
  String get rdNoHrvShared => 'Cihazın HRV paylaşmıyor';

  @override
  String get rdNoHeart => 'Dün gece için kalp verisi yok';

  @override
  String get rdCheckInOff => 'Günlük check-in kapalı';

  @override
  String get rdNoCheckIn => 'Bu gün için check-in yok';

  @override
  String get rdNoSleepScore => 'Dün gece için uyku puanı yok';

  @override
  String rdTotalPlain(String exact) {
    return '$exact, uyarı yok';
  }

  @override
  String rdTotalMinus(String exact, String off) {
    return '$exact – $off';
  }

  @override
  String rdPenaltyLine(String points, int strain) {
    return 'Dünkü Zorlanma $strain için $points düşüldü; kalp verisi olmadığından sayıldı.';
  }

  @override
  String get rdWarnings => 'Uyarılar';

  @override
  String rdWarningsOff(String points) {
    return '–$points puan';
  }

  @override
  String get rdNoneLastNight => 'Dün gece yok';

  @override
  String get rdNoneBody =>
      'Solunum, sıcaklık ve SpO₂ normal aralığında kaldı. Uyarılar yalnızca puan düşürür.';

  @override
  String rdBreathing(String value) {
    return 'Solunum $value /dk';
  }

  @override
  String rdTemperatureAbove(String value) {
    return 'Sıcaklık ortalamandan $value °C yüksek';
  }

  @override
  String rdSpo2(String value) {
    return 'SpO₂ %$value';
  }

  @override
  String rdNormalRange(String low, String high) {
    return 'normal $low–$high';
  }

  @override
  String get rdNoHrvNote => 'Nabız ve uykuya göre. Cihazın HRV paylaşmıyor.';

  @override
  String get rdLast30 => 'Son 30 gün';

  @override
  String rdAverage(int score) {
    return 'ortalama $score';
  }

  @override
  String get rdLegendHigh => 'Yüksek 67+';

  @override
  String get rdLegendModerate => 'Orta 34–66';

  @override
  String get rdLegendLow => 'Düşük 34 altı';

  @override
  String get rdNoScore =>
      'Bu gün için Hazırlık yok. Birkaç haftalık gecelerle kalp verin ya da sabah check-in’i gerekir.';

  @override
  String get rdInfo =>
      'Hazırlık, bu sabah vücudunun kendi normaline göre ne kadar toparlandığını 1’den 100’e söyler: nabız değişkenliği, gece nabzı, dün gecenin Uyku puanı ve check-in’in, her biri kendi ağırlığıyla. Normalinin dışındaki solunum, sıcaklık ve SpO₂ puan düşürür; asla tıbbi tavsiye değildir.';

  @override
  String rdTodaysRange(int low, int high) {
    return 'Bugünkü aralık $low–$high';
  }

  @override
  String rdTodaysRangeUpTo(int high) {
    return 'Bugünkü aralık en çok $high';
  }

  @override
  String rdPlanInRange(int strain) {
    return 'Plan: yaklaşık $strain · aralıkta';
  }

  @override
  String rdPlanAbove(int strain) {
    return 'Plan: yaklaşık $strain · bugünkü aralığın üstünde';
  }

  @override
  String rdPlanUnder(int strain) {
    return 'Plan: yaklaşık $strain · aralığın altında';
  }

  @override
  String rdPlanPlain(int strain) {
    return 'Bugünün planı: yaklaşık $strain';
  }

  @override
  String get rdLinePushingNotRecovering =>
      'Büyük bir hafta ve iyi toparlanmıyorsun.';

  @override
  String get rdLineOverreachingNotRecovering =>
      'Normal haftanın çok üstünde ve iyi toparlanmıyorsun.';

  @override
  String get rdOnToday => 'Hazırlık';

  @override
  String get rdOnTodayHint => 'Ya da yanıtlayana kadar check-in kartı';

  @override
  String get rdAdjusts => 'Hazırlık antrenmanını ayarlar';

  @override
  String get rdAdjustsHint =>
      'Düşük bir günde sabit ağırlık ya da daha hafif antrenman sunar';

  @override
  String get enEnergy => 'Enerji';

  @override
  String get enNeeds => 'Hazırlık ve kalkış saati gerekir';

  @override
  String get enCheckInAndStress => 'Check-in ve stres';

  @override
  String get enCheckInAndStressHint => 'Bu sabahki yanıtlar ve stres çizgisi';

  @override
  String get enEstimate => 'Tahmin';

  @override
  String get enNow => 'şimdi';

  @override
  String get enByTonight => 'bu geceye kadar';

  @override
  String enCaption(int readiness, String bedtime) {
    return 'Hazırlık $readiness ile başlar. Bu geceye kadar: yapılan ve hâlâ planlı antrenmanla, her zamanki yatış saatin $bedtime için.';
  }

  @override
  String enCaptionDone(int readiness, String bedtime) {
    return 'Hazırlık $readiness ile başlar. Bu geceye kadar: bugün şimdiye kadarki etkinlikle, her zamanki yatış saatin $bedtime için.';
  }

  @override
  String enCaptionNoBedtime(int readiness) {
    return 'Hazırlık $readiness ile başlar. Bu geceye kadar değeri, 3 gece alışılmış bir yatış saati verince görünür.';
  }

  @override
  String get enInfoIntro =>
      'Şu an depoda ne kaldığının tahmini. Güne Hazırlığınla başlar ve dört şeyle düşer:';

  @override
  String get enInfoReadiness => 'Bu sabahki Hazırlık';

  @override
  String get enInfoReadinessSub => 'başlangıç';

  @override
  String get enInfoTraining => 'Şimdiye kadarki antrenman';

  @override
  String enInfoTrainingSub(int strain) {
    return 'Zorlanma $strain × 0,45';
  }

  @override
  String get enInfoStress => 'Stres';

  @override
  String enInfoStressSub(int answer) {
    return 'yanıt $answer: yalnızca 3 ve üstü puan düşürür';
  }

  @override
  String get enInfoStressNone => 'bugün check-in yok: puan düşmez';

  @override
  String get enInfoAwake => 'Uyanık geçen saatler';

  @override
  String enInfoAwakeSub(String hours) {
    return '$hours sa: ilk 8’den sonra saatte 2,5';
  }

  @override
  String enInfoNow(String time) {
    return 'Şimdi, $time';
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
    return 'Bu geceye kadar, aynı hesabın her zamanki yatış saatin $bedtime için olanıdır; yaptığın ve hâlâ planlı olanın Zorlanması ile: Zorlanma $strain, yani $value.';
  }

  @override
  String enInfoTonightDone(String bedtime, int strain, int value) {
    return 'Bu geceye kadar, aynı hesabın her zamanki yatış saatin $bedtime için olanıdır; bugün şimdiye kadarki etkinliğin Zorlanması ile: Zorlanma $strain, yani $value.';
  }

  @override
  String get enInfoTonightNone =>
      'Bu geceye kadar, aynı hesabın her zamanki yatış saatin için olanıdır. Yatış saati bilinen en az 3 gece gerekir.';

  @override
  String get enInfoFoot => 'Bir tahmin, ölçüm değil.';

  @override
  String get enGotIt => 'Anladım';

  @override
  String get enInfoLabel => 'Enerji hakkında';

  @override
  String get stTitle => 'Stres, 14 gün';

  @override
  String stAverage(String value) {
    return 'ortalama $value · 1 sakin, 5 çok stresli';
  }

  @override
  String get stToday => 'Bugün';

  @override
  String stChartLabel(int count, String average) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '14 günde stres: $count yanıt, ortalama $average',
      one: '14 günde stres: 1 yanıt, ortalama $average',
    );
    return '$_temp0';
  }

  @override
  String get enNeedsCheckIn => 'Check-in gerekir';

  @override
  String get bmRestingHr => 'Dinlenik nabız';

  @override
  String get bmHrvTitle => 'Nabız değişkenliği';

  @override
  String get bmBreathingTitle => 'Solunum hızı';

  @override
  String get bmTyped => 'elle girildi';

  @override
  String get bmLogged => 'kaydedildi';

  @override
  String get bmFromCheckIn => 'Sabah check-in’ine elle girildi';

  @override
  String bmSubHrv(String kind) {
    return '$kind, uyku sırasında';
  }

  @override
  String get bmSubResting => 'Sağlık verilerinden dinlenik nabız';

  @override
  String get bmSubNight => 'Uyku sırasında';

  @override
  String get bmSubTemperatureDeviation =>
      'Uyku sırasında, cihazın kendi taban değerine göre';

  @override
  String get bmSubAsleep => 'Her gecenin ana uykusu';

  @override
  String get bmSubHealthStore => 'Sağlık verilerinden';

  @override
  String get bmAboutTitle => 'Bu sayı hakkında';

  @override
  String get bmAboutHrv =>
      'HRV; uyku, antrenman, seyahat ve stresle geceden geceye değişir; eğilim tek bir geceden daha çok şey söyler. Apple Health SDNN, Android RMSSD kaydeder; bu yüzden yalnızca kendininkiyle karşılaştır.';

  @override
  String get bmAboutNightHr =>
      'Uykudaki ortalama nabzın ya da gecede yoksa dinlenik nabzın. Normalinin birkaç atım üstü çoğu zaman zor bir günün, geç bir yemeğin ya da kısa bir gecenin ardından gelir.';

  @override
  String get bmAboutBreathing =>
      'Uykuda dakikadaki nefes sayısı; çoğu insanda sabit kalan bir sayı. Normalinin epey üstündeki bir gece, sayının kendisinden daha dikkat çekicidir.';

  @override
  String get bmAboutSpo2 =>
      'Uykuda kanının ne kadar oksijen taşıdığı, saatinin ölçtüğü haliyle. Geceden geceye az değişir; bu yüzden kendi normalinle karşılaştır.';

  @override
  String get bmAboutTemperature =>
      'Uykudaki sıcaklığın, saatin ölçtüğü haliyle. Kendi normaline göre küçük değişimler, sayının kendisinden daha çok şey söyler.';

  @override
  String get bmAboutAsleep =>
      'Her gecenin ana uykusunda uyunan süre, saatinden ya da kaydettiğin geceden. Yalnızca o gece ihtiyacın olan uykunun %90 altındaysa işaretlenir.';

  @override
  String get bmAboutVo2max =>
      'Saatinin yürüyüş, koşu ve nabızdan çıkardığı aerobik kondisyon tahmini. Haftalar süren kardiyoyla yavaş değişir.';

  @override
  String get bmAboutSteps =>
      'Her günün adımları, sağlık verilerinin saydığı haliyle. Günler çok değişir; bu yüzden ortalama tek bir günden daha çok şey söyler.';

  @override
  String get bmAboutActiveEnergy =>
      'Hareketle yakılan enerji, dinlenme hariç, sağlık verilerinin saydığı haliyle. Günler çok değişir; bu yüzden ortalama tek bir günden daha çok şey söyler.';

  @override
  String bmSevenDay(String value) {
    return '7 gün: $value';
  }

  @override
  String bmNeeded(String value) {
    return 'gerekli $value';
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
      other: 'Henüz normal yok · $nights/7 gün',
      one: 'Henüz normal yok · 1/7 gün',
    );
    return '$_temp0';
  }

  @override
  String bmSpanDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count gün',
      one: '1 gün',
    );
    return '$_temp0';
  }

  @override
  String bmSpanMonths(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ay',
      one: '1 ay',
    );
    return '$_temp0';
  }

  @override
  String get bmNoValues => 'Bu aralıkta değer yok.';

  @override
  String get bmLatest => 'son';

  @override
  String get bmAverage => 'ortalama';

  @override
  String get bmLowest => 'en düşük';

  @override
  String get bmHighest => 'en yüksek';

  @override
  String get bmDays => 'gün';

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
          'Değeri olan $count gün, ortalama $average, en düşük $lowest, en yüksek $highest',
      one:
          'Değeri olan 1 gün, ortalama $average, en düşük $lowest, en yüksek $highest',
    );
    return '$_temp0';
  }

  @override
  String get bmLegendWeek =>
      'Haftada bir çubuk: günlerinin ortalaması, haftalar en sondan geriye sayılır';

  @override
  String get bmLegendNormal =>
      'Her günkü haliyle normalin: önceki 60 günün ortalaması ± 1 ss';

  @override
  String get bmLegendNeeded => 'O gece ihtiyacın olan uykunun %90 ve üstü';

  @override
  String get bmLegendWorse => 'Normalinin dışında, kötü tarafta';

  @override
  String bmSevenDayAverage(String value) {
    return '7 günlük ortalama $value';
  }

  @override
  String get bmInRange => 'Normal aralığında';

  @override
  String get bmBelowNormal => 'Normalinin altında';

  @override
  String get bmAboveNormal => 'Normalinin üstünde';

  @override
  String get bmEnoughSleep => 'Yeterli uyku';

  @override
  String get bmShortOfSleep => 'Gerekenden az uyku';

  @override
  String get baTitle => 'Biyolojik yaş';

  @override
  String get baEstimate => 'Tahmin';

  @override
  String get baSubtitle =>
      'Uyku, kalp ve antrenman alışkanlıklarından bir tahmin';

  @override
  String get baYears => 'yaş';

  @override
  String get baYr => 'yaş';

  @override
  String baYourAge(int age) {
    return 'yaşın $age';
  }

  @override
  String baUnderAge(String gap, int age) {
    return '$age olan yaşından $gap yaş genç';
  }

  @override
  String baOverAge(String gap, int age) {
    return '$age olan yaşından $gap yaş büyük';
  }

  @override
  String baSameAsAge(int age) {
    return '$age olan yaşınla aynı';
  }

  @override
  String get baCardFoot =>
      'Son 30 günün uyku, kalp ve antrenman alışkanlıklarından.';

  @override
  String baTooLittle(int nights, int needed) {
    String _temp0 = intl.Intl.pluralLogic(
      nights,
      locale: localeName,
      other:
          'Tahmin için henüz yeterli değil: uyku değeri olan $nights/$needed gün.',
      one: 'Tahmin için henüz yeterli değil: uyku değeri olan 1/$needed gün.',
      zero:
          'Tahmin için henüz yeterli değil: uyku değeri olan $needed gün gerekir.',
    );
    return '$_temp0';
  }

  @override
  String get baNeedsBirthYear =>
      'Doğum yılın gerekir. Nabız bölgelerinin ayarlandığı yerde ekle.';

  @override
  String get baNeedsBirthYearBody =>
      'Doğum yılın gerekir. Profil’de Vücut altında ekle.';

  @override
  String get baNeedsBirthYearShort => 'Doğum yılın gerekir';

  @override
  String get baAddBirthYear => 'Doğum yılını ekle';

  @override
  String baHabitsRead(String gap) {
    return 'Alışkanlıklarının gösterdiği: $gap.';
  }

  @override
  String baBuiltFrom(String nights, String heart, String checkIns) {
    return 'Son 30 günden: $nights, $heart, $checkIns; antrenman son 14 günden.';
  }

  @override
  String baNights(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count gece',
      one: '1 gece',
    );
    return '$_temp0';
  }

  @override
  String baHeartDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count günlük kalp verisi',
      one: '1 günlük kalp verisi',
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
  String get baWhatMoves => 'Onu ne değiştirir';

  @override
  String get baWillUse => 'Neler kullanılacak';

  @override
  String get baLeftOut => 'hesaba katılmadı';

  @override
  String get baActivity => 'Etkinlik';

  @override
  String get baStrength => 'Kuvvet antrenmanı';

  @override
  String get baStress => 'Stres';

  @override
  String baSleepInput(String hours) {
    return 'Gecede $hours sa';
  }

  @override
  String baSleepInRange(String hours) {
    return 'Gecede $hours sa, 7 ile 9 arası';
  }

  @override
  String baHeartInput(String bpm) {
    return '$bpm bpm, 30 günlük ortalama';
  }

  @override
  String baHrvInput(String ms, String expected, int age) {
    return '$ms ms, $age yaş için beklenen $expected';
  }

  @override
  String baActivityInput(String minutes) {
    return 'Haftada $minutes dk antrenman';
  }

  @override
  String baStrengthInput(String days) {
    return 'Haftada $days gün ağırlık';
  }

  @override
  String get baStrengthOne => 'Haftada 1 gün ağırlık';

  @override
  String get baStrengthNone => 'Son 14 günde ağırlık günü yok';

  @override
  String baStressInput(String value) {
    return 'Check-in ortalaması $value';
  }

  @override
  String get baNeedsSleep => 'Saatten ya da check-in’den 7 gece gerekir';

  @override
  String get baNeedsHeart =>
      'Saat ya da check-in’e elle girilmiş dinlenik nabız gerekir';

  @override
  String get baNeedsHrv => 'Saat ya da check-in’e elle girilmiş HRV gerekir';

  @override
  String get baNeedsStress => 'Check-in gerekir';

  @override
  String get baNotEnough => 'Tahmin için henüz yeterli değil';

  @override
  String baNotEnoughBody(int needed, int have) {
    String _temp0 = intl.Intl.pluralLogic(
      have,
      locale: localeName,
      other:
          'Uyku değeri olan en az $needed gün gerekir. Şimdiye kadar $have günün var.',
      one:
          'Uyku değeri olan en az $needed gün gerekir. Şimdiye kadar 1 günün var.',
      zero:
          'Uyku değeri olan en az $needed gün gerekir. Sende hiç yok: sağlık verilerini bağla ya da geceni sabah check-in’inde kaydet.',
    );
    return '$_temp0';
  }

  @override
  String get baCheckInEachMorning => 'Her sabah check-in yap';

  @override
  String get baNotMedical =>
      'Tıbbi bir sayı değil. Alışkanlıklarının nasıl değiştiğini gösterir; sağlığın hakkında bir şey söylemez.';

  @override
  String get baInfo =>
      'Takvim yaşın ile her alışkanlık için eklenen ya da çıkan birkaç yıl: uyku, dinlenik nabız, yaşına göre HRV, antrenman dakikaları, ağırlık günleri ve check-in stresi; her iki yönde 12 yıl içinde tutulur. Son haftalardaki alışkanlıklarından bir tahmindir, ölçüm değil.';

  @override
  String get accountWhatSyncs => 'Neler eşitlenir';

  @override
  String get accountWhatSyncsBody =>
      'Giriş yaptığın sürece: kardiyo nabzıyla birlikte antrenmanların, rutinler, programlar, planlar, egzersizler, salonlar, notlar, ayarlar, doğum yılı, vücut ağırlığı ve ölçümler.';

  @override
  String accountWhatSyncsHealth(String covers) {
    return 'Yalnızca sen açarsan: sağlık verileri. $covers.';
  }

  @override
  String get accountHealthSync => 'Sağlık verilerini eşitle';

  @override
  String get accountHealthSyncCovers =>
      'Uyku, nabız, HRV, solunum, kan oksijeni, sıcaklık, adımlar, aktif enerji, VO₂ max, puanlar ve check-in’ler';

  @override
  String get accountHealthAskTitle => 'Sağlık verileri de eşitlensin mi?';

  @override
  String accountHealthAskBody(String store) {
    return 'Böylece diğer cihazların ve web onları gösterebilir. $store üzerinden gelen uyku, nabız, HRV, solunum, kan oksijeni, sıcaklık, adımlar, aktif enerji ve VO₂ max ile puanlarını ve sabah check-in’lerini kapsar ve hesabında saklanır. Bunu istediğin zaman Profil’den değiştirebilirsin.';
  }

  @override
  String get accountHealthAskNo => 'Bu telefonda kalsın';

  @override
  String get accountHealthOffTitle => 'Sağlık verileri artık eşitlenmiyor';

  @override
  String get accountHealthOffBody =>
      'Hesabında zaten olanlar orada kalır. Silmek için Profil → Zindelik bölümüne git ve Zindelik verilerini sil seçeneğine dokun. Bu, verileri bu telefondan da siler.';

  @override
  String get accountHealthOffOpen => 'Zindelik’e git';

  @override
  String get fcRow => 'Uygulama odağı';

  @override
  String get fcWorkouts => 'Antrenmanlar';

  @override
  String get fcWorkoutsAndWellness => 'Antrenmanlar + Zindelik';

  @override
  String get fcWellness => 'Zindelik';

  @override
  String get fcSheetBody =>
      'Uygulamanın ne gösterdiğini değiştirir. Verilerin olduğu gibi kalır.';

  @override
  String get fcCurrent => 'Şu anki';

  @override
  String get fcWorkoutsHint =>
      'Antrenmanını planla ve kaydet: programlar, rutinler, ilerleme.';

  @override
  String get fcWorkoutsPrograms => 'Haftalı ve RIR hedefli programlar';

  @override
  String get fcWorkoutsSmart => 'Salonuna göre Akıllı antrenmanlar';

  @override
  String get fcWorkoutsProgress => 'İlerleme ve rekorlar';

  @override
  String get fcAlsoWellness => 'Uykuyu ve toparlanmayı da izle';

  @override
  String get fcAlsoWellnessHint =>
      'Saatinden ya da sabah check-in’inden hazırlık, uyku ve enerji. Bir Zindelik sekmesi ekler.';

  @override
  String get fcKeepWellness => 'Zindelik sekmesi kalsın';

  @override
  String get fcKeepWellnessHint =>
      'Hazırlık, uyku ve eğilimler şimdiki gibi kalır.';

  @override
  String get fcWellnessHint =>
      'Antrenman kaydetmeden her gün uyku, hazırlık ve enerji.';

  @override
  String get fcWellnessSleep => 'Uyku ve yatış saati';

  @override
  String get fcWellnessReadiness => 'HRV ve nabızdan Hazırlık';

  @override
  String get fcWellnessCheckIn => '3 dokunuşluk sabah check-in’i';

  @override
  String get fcSwitch => 'Geç';

  @override
  String get fcConfirmTitle => 'Zindelik’e geçilsin mi?';

  @override
  String get fcConfirmBody =>
      'Antrenmanlar ve İlerleme sekmeleri gizlenir. Antrenmanların, rutinlerin, programların ve geçmişin saklı kalır ve eşitlenmeye devam eder. İstediğin zaman geri dön, her şey bıraktığın yerde.';

  @override
  String get fcConfirmNothingDeleted => 'Hiçbir şey silinmez.';

  @override
  String get fcBusyTitle => 'Süren bir antrenman var';

  @override
  String get fcBusyBody =>
      'Önce süren antrenmanı bitir ya da at: gizlenecek sekmelerde yer alıyor.';

  @override
  String get fcBusyOpen => 'Antrenmanı aç';

  @override
  String get fcBusyClose => 'Kapat';

  @override
  String get fcWellnessIsFocus => 'Bu uygulamanın odağı Zindelik';

  @override
  String get fcWellnessIsFocusHint =>
      'Uygulama odağı Zindelik iken her zaman açık';

  @override
  String get fcChange => 'Değiştir';

  @override
  String get fcBodyGroup => 'Vücut';

  @override
  String get fcBodyWeight => 'Vücut ağırlığı ve ölçümler';

  @override
  String get fcBodyWeightNone => 'Henüz tartı yok';

  @override
  String get obWelcomeName => 'Sore Today';

  @override
  String get obWelcomeLine =>
      'Kendi sayılarına göre çalış, dinlen ve toparlan.';

  @override
  String get obGetStarted => 'İlk adımlar';

  @override
  String get obFocusTitle => 'Sore Today’den ne istiyorsun?';

  @override
  String get obFocusNote =>
      'Bunu istediğin zaman Profil’den değiştirebilirsin.';

  @override
  String get obConnectWellnessBody =>
      'Sore Today uykunu, nabzını, HRV’ni ve etkinliğini okur. Geriye hiçbir şey yazılmaz.';

  @override
  String get obReadSleep => 'Uyku';

  @override
  String get obReadSleepHint => 'Evreler, yatış ve kalkış saati';

  @override
  String get obReadHeart => 'Nabız ve HRV';

  @override
  String get obReadHeartHint => 'Kendi normaline göre Hazırlık';

  @override
  String get obReadActivity => 'Adımlar ve antrenmanlar';

  @override
  String get obReadActivityHint => 'Bugün’de etkinlik, Zorlanma';

  @override
  String get obReadBody => 'Solunum, oksijen, sıcaklık';

  @override
  String get obReadBodyHint => 'Saatin kaydediyorsa erken uyarılar';

  @override
  String get obConnectNote =>
      'Son 90 gün bir kez okunur, böylece sayıların geçmişle başlar.';

  @override
  String get obCheckInWellnessBody =>
      'Üç kısa soru. Saatin yoksa yatış saatini de ekle: Sore Today geceni check-in’den bilir.';

  @override
  String get obSleepGoalTitle => 'Uyku hedefin';

  @override
  String get obSleepGoalBody =>
      'Ne kadar uykuya ihtiyacın olduğunu ve her akşamki yatış saatini belirler.';

  @override
  String get obSleepGoalSteps => '6–10 saat, 15 dakikalık adımlarla';

  @override
  String get obSleepGoalNote =>
      'Zor günler ihtiyacına biraz ekler, bu yüzden bazı geceler hedeften fazlasını ister.';

  @override
  String get obSleepGoalLess => 'Daha az uyku';

  @override
  String get obSleepGoalMore => 'Daha çok uyku';

  @override
  String get obReadyTitle => 'Hazırsın';

  @override
  String get obReadyBody => 'Neler ne zaman dolacak, işte burada.';

  @override
  String get obReadyReading => '90 günlük uyku ve kalp verisi okunuyor';

  @override
  String get obReadyReadingHint => 'Bu arada devam edebilirsin';

  @override
  String get obReadyRead => '90 günlük uyku ve kalp verisi okundu';

  @override
  String get obReadyReadHint => 'Geçmişin geldi';

  @override
  String get obReadyHealth => 'Uyku ve kalp verileri';

  @override
  String get obReadyCheckIn => 'İlk check-in yarın sabah';

  @override
  String get obReadyCheckInHint => 'Ya da şimdi, dün geceyi kaydetmek için';

  @override
  String get obReadyNormal => 'Normalin yaklaşık bir hafta sürer';

  @override
  String get obReadyNormalHint =>
      'Hazırlık, 7. geceden itibaren seni kendinle karşılaştırır';

  @override
  String get obOpenToday => 'Bugün’ü aç';

  @override
  String get wlSyncHintWellness =>
      'Uyku, kalp ve etkinlik verilerini okur; geriye bir şey yazmadan önce sorar';

  @override
  String get wtFirstTitle => 'İlk sabahın yarın';

  @override
  String get wtFirstBodyWatch =>
      'Bu gece saatini tak. Neler ne zaman dolacak, işte burada.';

  @override
  String get wtCheckInNow => 'Şimdi check-in yap';

  @override
  String get wtNoNightTitle => 'Dün gece henüz gelmedi';

  @override
  String wtNoNightBodyWatch(String store) {
    return 'Saatin $store ile eşitlenince dolar.';
  }

  @override
  String get wtNoNightBodyCheckIn =>
      'Dün geceyi kaydetmek ve bugünkü sayını almak için check-in yap.';

  @override
  String get wtSetupEyebrow => 'İlk adımlar';

  @override
  String get wtSetupTitle => 'Sore Today gününü nasıl öğrensin, seç';

  @override
  String get wtSetupBody => 'Biri yeterli. İkisi birlikte en tam resmi verir.';

  @override
  String wtSetupConnect(String store) {
    return '$store bağla';
  }

  @override
  String get wtSetupConnectHint =>
      'Saatinden ya da telefonundan uyku, nabız, HRV ve adımlar';

  @override
  String get wtSetupCheckIn => 'Sabah check-in’ini aç';

  @override
  String get wtSetupCheckInHint =>
      'Günde üç dokunuş, saat yoksa yatış saati de';

  @override
  String get wtFeelTitle => 'Bu sabah nasıl hissediyorsun?';

  @override
  String get wtFeelBody => 'Üç dokunuş. Sayı güncellenir.';

  @override
  String get wtFactSleep => 'Uyku';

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
  String get wtFactNightHr => 'Gece nabzı';

  @override
  String wtFactNightHrValue(int value) {
    return '$value bpm';
  }

  @override
  String get wtFactRested => 'Dinlenmişlik';

  @override
  String get wtFactStress => 'Stres';

  @override
  String get wtLineBodySignals =>
      'Vücudun zorlanma sinyali veriyor. Bugünü kolay geçir ve erken uyu.';

  @override
  String get wtLineLow =>
      'Hazırlık düşük. En çok hafif bir gün ve erken yatmak iyi gelir.';

  @override
  String get wtLineOverreaching =>
      'Büyük bir haftayı geride bıraktın. Bugün öncelik toparlanma.';

  @override
  String wtLineSleepDebt(String time) {
    return 'Uykun eksik. En geç $time yatakta olmaya çalış.';
  }

  @override
  String get wtLineSleepDebtNoTime =>
      'Uykun eksik. En çok erken yatmak iyi gelir.';

  @override
  String get wtLineBouncedBack =>
      'Yeniden yüksek. Daha zorlu bir çaba için iyi bir gün.';

  @override
  String get wtTonight => 'Bu gece';

  @override
  String wtInBedBy(String time) {
    return 'En geç yatış $time';
  }

  @override
  String wtNeedTonight(String time) {
    return '$time uyku';
  }

  @override
  String wtTonightFor(String time) {
    return '$time uyku için';
  }

  @override
  String wtTonightDebt(String time) {
    return 'borç $time';
  }

  @override
  String get wtTonightNoDebt => 'uyku borcu yok';

  @override
  String get wtActivity => 'Bugünkü etkinlik';

  @override
  String get wtSteps => 'Adım';

  @override
  String get wtActiveEnergy => 'Aktif enerji';

  @override
  String get wtKcal => 'kcal';

  @override
  String wtStrainSoFar(int value) {
    return 'Zorlanma $value';
  }

  @override
  String get wtLogActivity => 'Etkinlik kaydet';

  @override
  String get wtBody => 'Vücut';

  @override
  String get wtSoreness => 'Kas ağrısı';

  @override
  String get wtYourCheckIn => 'check-in’in';

  @override
  String get wtBodyWeight => 'Vücut ağırlığı';

  @override
  String get wtNoWeight => 'Henüz tartı yok';

  @override
  String get wtWeek => 'Bu hafta';

  @override
  String get wtWeekKey => 'Nokta: Hazırlık · sayı: uyku saati';

  @override
  String get wtConnectTitle => 'Ölçülen uyku ve kalp verileri';

  @override
  String wtConnectBody(String store) {
    return 'Saatinden ya da telefonundan uyku evreleri, HRV ve adımlar eklemek için $store bağla.';
  }

  @override
  String get wtConnect => 'Bağla';

  @override
  String get wtNotNow => 'Şimdi değil';

  @override
  String get wtOpenTitle => 'Hâlâ açık bir antrenman var';

  @override
  String wtOpenBody(String name) {
    return '$name sürüyor. Geçmişine kaydetmek için sonlandır; Zindelik odağında antrenmanlar gizli kalır.';
  }

  @override
  String get wtTrackLive => 'Antrenmanlar odağında canlı izle';

  @override
  String get wtTonightSetting => 'Bu gece';

  @override
  String get wtTonightSettingHint => 'Bu geceki yatış saatin ve uyku borcun';

  @override
  String get wtActivitySetting => 'Bugünkü etkinlik';

  @override
  String get wtActivitySettingHint =>
      'Adımlar, aktif enerji ve bugünkü seanslar';

  @override
  String get wtrOverline => 'Eğilimler ve geçmiş';

  @override
  String wtrAverageDays(int days) {
    return '$days günlük ortalama';
  }

  @override
  String wtrAverageMonths(int months) {
    return '$months aylık ortalama';
  }

  @override
  String wtrNormal(int low, int high) {
    return 'normal $low–$high';
  }

  @override
  String get wtrNoneInRange => 'Bu aralıkta gün yok';

  @override
  String get wtrOneDay => 'Çizgi ikinci günle başlar';

  @override
  String get wtrSleepScore => 'Uyku puanı';

  @override
  String wtrActiveDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count aktif gün',
      one: '1 aktif gün',
      zero: 'Antrenman yok',
    );
    return '$_temp0';
  }

  @override
  String get wtrSleepTiming => 'Uyku zamanlaması';

  @override
  String get wtrSleepTimingDetail => 'yatıştan kalkışa';

  @override
  String wtrAsleepAgainst(String asleep, String needed) {
    return '$asleep uykuda · $needed gerekli';
  }

  @override
  String get wtrNoNights => 'Bu aralıkta gece yok';

  @override
  String wtrBedtimeSpread(int minutes) {
    return 'Yatış ±$minutes dk';
  }

  @override
  String wtrWakeSpread(int minutes) {
    return 'Kalkış ±$minutes dk';
  }

  @override
  String wtrBankShort(String time) {
    return 'Uyku bankası $time eksik';
  }

  @override
  String wtrBankAhead(String time) {
    return 'Uyku bankası $time fazla';
  }

  @override
  String get wtrBankEven => 'Uyku bankası dengede';

  @override
  String get wtrCheckIn => 'Check-in';

  @override
  String get wtrCheckInDetail => '1 = düşük · 5 = yüksek';

  @override
  String get wtrBodyNote => 'Ağırlık, ölçümler, fotoğraflar';

  @override
  String get wtrLatest => 'son';

  @override
  String get wtrDays => 'Günler';

  @override
  String wtrDayScores(String readiness, String sleep) {
    return 'H $readiness · U $sleep';
  }

  @override
  String wtrDayScoresSpoken(String readiness, String sleep) {
    return 'Hazırlık $readiness, Uyku $sleep';
  }

  @override
  String get wtrCheckedIn => 'Check-in yapıldı';

  @override
  String get wtrNoCheckIn => 'Check-in yok';

  @override
  String wtrShowAll(int count) {
    return 'Hepsini göster ($count)';
  }

  @override
  String get wtrDaySubtitle => 'Geçmişten bir gün';

  @override
  String get wtrActivity => 'Etkinlik';

  @override
  String wtrSteps(String steps) {
    return '$steps adım';
  }

  @override
  String wtrKcal(String kcal) {
    return '$kcal kcal';
  }

  @override
  String coachManagesPlan(String coach) {
    return 'Planını $coach yönetiyor';
  }

  @override
  String get coachManagesPlanBody =>
      'Programlarını, rutinlerini ve planlı antrenmanlarını koçun değiştirir. Sen her zamanki gibi antrenman kaydeder ve programda ilerlersin.';

  @override
  String get coachPlanReadOnly => 'Bunu yalnızca koçun değiştirebilir';

  @override
  String coachChangeNotKept(String coach) {
    return 'Değişiklik kaydedilmedi: planını $coach yönetiyor';
  }

  @override
  String get coachChangeNotKeptNoName =>
      'Değişiklik kaydedilmedi: planını koçun yönetiyor';

  @override
  String get obServerTitle => 'Verilerin nerede duruyor';

  @override
  String get obServerHint =>
      'Bunu sonra Ayarlar, Hesap bölümünden değiştirebilirsin.';

  @override
  String get serverDeviceOnly => 'Yalnızca bu cihaz';

  @override
  String get serverDeviceOnlyHint =>
      'Hesap yok. Antrenmanların bu telefonda kalır; bir yedek dosyası onları korur.';

  @override
  String get serverDefault => 'Sore Today sunucusu';

  @override
  String get serverDefaultHint =>
      'Cihazlar arası eşitleme, web portalı, MCP ve API. Sırada giriş var.';

  @override
  String get serverOther => 'Başka bir sunucu';

  @override
  String get serverOtherHint =>
      'Başka birinin işlettiği bir Sore Today sunucusu. Adresini sen girersin.';

  @override
  String serverOtherCurrent(String name, String host) {
    return '$name · $host';
  }

  @override
  String get serverAddressTitle => 'Sunucu adresi';

  @override
  String get serverAddressBody =>
      'Sunucunun API adresi, işletenin sana verdiği haliyle.';

  @override
  String get serverAddressHint => 'soretoday.example.com';

  @override
  String get serverAddressCheck => 'Sunucuyu kontrol et';

  @override
  String serverConfirmTitle(String name) {
    return '$name ile bağlantı kurulsun mu?';
  }

  @override
  String serverConfirmBody(String host) {
    return 'Hesabın ve eşitlediğin antrenmanlar $host üzerinde tutulur. Sırada oraya giriş var.';
  }

  @override
  String get serverConfirm => 'Bağla';

  @override
  String get serverBack => 'Geri';

  @override
  String get serverProblemEmpty => 'Sunucunun adresini gir.';

  @override
  String get serverProblemInvalid => 'Bu bir sunucu adresi değil.';

  @override
  String get serverProblemInsecure =>
      'Bu sunucu https kullanmıyor. Yalnızca güvenli sunucular eklenebilir.';

  @override
  String get serverProblemUnreachable =>
      'Bu adreste yanıt veren bir Sore Today sunucusu yok.';

  @override
  String get serverProblemTooNew =>
      'Bu sunucu uygulamanın daha yeni bir sürümünü istiyor. Sore Today’i güncelle ve yeniden dene.';

  @override
  String get serverProblemTooOld =>
      'Bu sunucu, bu uygulamanın artık desteklemediği bir Sore Today sürümü çalıştırıyor.';

  @override
  String get serverProblemNoSignIn =>
      'Bu sunucu uygulamanın giriş yapmasına izin vermiyor.';

  @override
  String serverSwitchTitle(String name) {
    return '$name bırakılsın mı?';
  }

  @override
  String serverSwitchBody(String name) {
    return '$name oturumun kapanır. Antrenmanların bu telefonda kalır ve yeni yere giriş yapınca oraya gider.';
  }

  @override
  String serverSwitchToDeviceBody(String name) {
    return '$name oturumun kapanır. Antrenmanların bu telefonda kalır ve artık hiçbir şey eşitlenmez. $name üzerinde zaten olanlar orada kalır.';
  }

  @override
  String get serverSwitch => 'Geç';

  @override
  String serverSignInTitle(String name) {
    return 'Giriş yap: $name';
  }

  @override
  String get serverSignInBody =>
      'Giriş yapınca bu telefondaki antrenmanların gönderilir.';

  @override
  String get serverSignInLater => 'Şimdi değil';

  @override
  String get accountServerTitle => 'Verilerin nerede duruyor';

  @override
  String get serverPageIntro =>
      'Aynı anda tek yer. Geçiş yapınca eski sunucudaki oturumun kapanır; antrenmanların bu telefonda kalır.';

  @override
  String get accountSyncNotAllowed =>
      'Bu hesap bu sunucuyla eşitlenmiyor. Antrenmanların bu telefonda kalır.';

  @override
  String accountNotAllowedOpen(String name) {
    return 'Hesap sayfasını aç: $name';
  }

  @override
  String get shareLinkProgram => 'Program bağlantısı';

  @override
  String get shareLinkRoutines => 'Rutin bağlantısı';

  @override
  String get shareMyLinks => 'Bağlantılarım';

  @override
  String get sharePasteLink => 'Bağlantı aç';

  @override
  String linkSheetTitle(String name) {
    return '“$name” bağlantısı';
  }

  @override
  String get linkMaking => 'Bağlantı oluşturuluyor…';

  @override
  String get linkCopy => 'Kopyala';

  @override
  String get linkCopied => 'Bağlantı kopyalandı';

  @override
  String get linkShare => 'Bağlantıyı paylaş';

  @override
  String get linkListed => 'Herkese açık kitaplıkta listele';

  @override
  String get linkListedOn => 'Herkes kitaplıkta bulabilir.';

  @override
  String get linkListedOff => 'Yalnızca bağlantısı olanlar açabilir.';

  @override
  String linkSnapshot(String date) {
    return 'Planı $date tarihindeki haliyle gösterir';
  }

  @override
  String get linkRefresh => 'Yenile';

  @override
  String get linkRefreshed => 'Bağlantı planı şimdiki haliyle gösteriyor';

  @override
  String get linkRevoke => 'Bağlantıyı iptal et';

  @override
  String linkRevokeTitle(String name) {
    return '“$name” bağlantısı iptal edilsin mi?';
  }

  @override
  String get linkRevokeBody =>
      'Sayfa, bağlantısı olan herkes için çalışmaz olur. Zaten eklenen planlar olduğu yerde kalır.';

  @override
  String get linkRevoked => 'Bağlantı iptal edildi';

  @override
  String get linkNeedsAccount =>
      'Bağlantılar bir sunucuda durur. Oluşturmak için bir hesaba giriş yap ya da planı dosya olarak paylaş.';

  @override
  String get linkNotAllowed =>
      'Bu hesabın bu sunucuda yayımlama izni yok. Planı yine de dosya olarak paylaşabilirsin.';

  @override
  String get linkShareFile => 'Dosya olarak paylaş';

  @override
  String get linkFailed =>
      'Bağlantı oluşturulamadı. Bağlantını kontrol et ve yeniden dene.';

  @override
  String get linkNotOnServer =>
      'Bu plan henüz sunucuda değil. Eşitlenmesini bekle ve yeniden dene.';

  @override
  String get linkQrLabel => 'Bağlantının QR kodu';

  @override
  String get myLinksIntro =>
      'Planlarının herkese açık bağlantıları. Bağlantısı olan herkes sayfayı açıp planı ekleyebilir.';

  @override
  String get myLinksEmpty => 'Henüz bağlantı yok';

  @override
  String get myLinksListed => 'Kitaplıkta';

  @override
  String get myLinksLinkOnly => 'Yalnızca bağlantı';

  @override
  String get myLinksFailed => 'Bağlantıların yüklenemedi.';

  @override
  String get pasteLinkTitle => 'Paylaşılan planı aç';

  @override
  String get pasteLinkBody =>
      'Birinin sana gönderdiği bağlantıyı yapıştır. Herhangi bir Sore Today sunucusundaki planla çalışır.';

  @override
  String get pasteLinkHint => 'https://…/p/…';

  @override
  String get pasteLinkPaste => 'Yapıştır';

  @override
  String get pasteLinkOpen => 'Aç';

  @override
  String get pasteLinkInvalid => 'Bu, paylaşılan bir planın bağlantısı değil.';

  @override
  String get sharedPlanTitle => 'Paylaşılan plan';

  @override
  String sharedPlanBy(String author) {
    return 'Hazırlayan: $author';
  }

  @override
  String sharedPlanWeeks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count hafta',
      one: '1 hafta',
    );
    return '$_temp0';
  }

  @override
  String get sharedPlanAdd => 'Planlarıma ekle';

  @override
  String get sharedPlanAddBody =>
      'Planlarının yanına bir kopya eklenir. Bu bağlantıdan daha önce eklediğin bir rutin ya da program güncellenir.';

  @override
  String get sharedPlanManaged =>
      'Planını koçun yönettiği için planları o ekler. Bu bağlantıyı ona gönder.';

  @override
  String get sharedPlanGone =>
      'Bu bağlantı artık çalışmıyor. Sahibi kaldırmış ya da adres yanlış yazılmış olabilir.';

  @override
  String get sharedPlanUnreachable =>
      'Plan yüklenemedi. Bağlantını kontrol et ve yeniden dene.';

  @override
  String get sharedPlanUnsupported =>
      'Bu plan uygulamanın daha yeni bir sürümünü istiyor.';

  @override
  String get sharedPlanRetry => 'Yeniden dene';

  @override
  String get sharedPlanReport => 'Bu planı bildir';

  @override
  String sharedPlanReportByHand(String address) {
    return 'Burada e-posta uygulaması yok. Şuraya yaz: $address';
  }

  @override
  String get myLinksProgram => 'Program';

  @override
  String get myLinksRoutines => 'Rutinler';

  @override
  String get linkWhoSees => 'Kimler açabilir';

  @override
  String dayNoteFrom(String coach) {
    return 'Not: $coach';
  }

  @override
  String get dayNoteFromCoach => 'Koçundan not';

  @override
  String get dayNoteMarkRead => 'Okundu işaretle';

  @override
  String get dayNoteRead => 'Okundu';

  @override
  String get coachModeTitle => 'Koçum';

  @override
  String get coachModeHint =>
      'Danışanlarını planları, bildirimleri ve davet bağlantılarıyla burada gösterir';

  @override
  String coachModeOnWithClients(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count danışana koçluk yaptığın sürece açık',
      one: '1 danışana koçluk yaptığın sürece açık',
    );
    return '$_temp0';
  }

  @override
  String get coachPageTitle => 'Koçun';

  @override
  String get coachPageRow => 'Koç';

  @override
  String coachSince(String date) {
    return '$date tarihinden beri koçun';
  }

  @override
  String get coachTodayNote => 'Bugün';

  @override
  String get coachNoNoteToday => 'Bugün için not yok.';

  @override
  String get coachEnd => 'Koçluğu bitir';

  @override
  String coachEndTitle(String coach) {
    return '$coach ile koçluk bitsin mi?';
  }

  @override
  String get coachEndBody =>
      'Koçun antrenmanlarına erişimini kaybeder ve bilgilendirilir. Planın ve antrenmanların olduğu gibi kalır.';

  @override
  String get coachEnded => 'Koçluk bitti';

  @override
  String get coachEndFailed =>
      'Koçluk bitirilemedi. Bağlantını kontrol et ve yeniden dene.';

  @override
  String get inviteTitle => 'Koçluk daveti';

  @override
  String inviteFrom(String coach) {
    return '$coach sana koçluk yapmak istiyor';
  }

  @override
  String get inviteBody =>
      'Koçun antrenmanlarını planlar; antrenmanlarını ve vücut ağırlığını görür. Uyku, hazırlık, check-in’ler ve vücut ölçümleri sana özel kalır.';

  @override
  String get inviteAccept => 'Kabul et';

  @override
  String inviteAccepted(String coach) {
    return '$coach artık koçun';
  }

  @override
  String get inviteInvalid =>
      'Bu davet artık geçerli değil. Koçundan yeni bir bağlantı iste.';

  @override
  String get inviteNeedsAccount =>
      'Daveti kabul etmek için Ayarlar’dan hesabına giriş yap.';

  @override
  String get inviteOwn => 'Bu senin kendi davet bağlantın.';

  @override
  String programStartsOn(String date) {
    return 'Başlangıç $date';
  }

  @override
  String get programNotStarted => 'Program henüz başlamadı';

  @override
  String get startProgramNow => 'Şimdi başlat';

  @override
  String get startProgramNowHint => 'Bunun yerine bugün başlat';

  @override
  String linkChooseButton(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count rutin için bağlantı',
      one: '1 rutin için bağlantı',
      zero: 'Rutin seç',
    );
    return '$_temp0';
  }

  @override
  String myLinksCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count bağlantı',
      one: '1 bağlantı',
      zero: 'Bağlantılar',
    );
    return '$_temp0';
  }

  @override
  String get settingsAboutSource => 'Kaynak kodu';

  @override
  String settingsAboutSourceHint(String address) {
    return 'AGPL-3.0 · $address';
  }

  @override
  String liveRecordNotice(String exercise, String weight) {
    return 'Yeni rekor · $exercise · $weight';
  }

  @override
  String get liveRecordExercise => 'bu egzersiz';

  @override
  String get liveRecordMedal => 'Kişisel rekor';

  @override
  String get exRepRecords => 'Tekrar rekorları';

  @override
  String get exRepRecordsHint =>
      'Her tekrar sayısı için yapılan en yüksek ağırlık. Bir set kendi tekrarı ve daha düşük her sayı için sayılır.';

  @override
  String exRepRecordFrom(int reps) {
    return '$reps tekrardan';
  }

  @override
  String get histDoAgain => 'Yeniden yap';

  @override
  String get workoutNoteAdd => 'Bu antrenmana not ekle';

  @override
  String get workoutNoteTitle => 'Antrenman notu';

  @override
  String get workoutNoteHint => 'Nasıl geçti, bir dahakine ne değişmeli';

  @override
  String get workoutNoteSave => 'Notu kaydet';

  @override
  String get rtRoutineNote => 'Rutin notu';

  @override
  String get rtRoutineNoteHint =>
      'Bu rutinin her antrenmanının üstünde görünür';

  @override
  String get coachClientsRow => 'Danışanlar';

  @override
  String coachClientsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count danışan',
      one: '1 danışan',
      zero: 'Henüz danışan yok',
    );
    return '$_temp0';
  }

  @override
  String get coachClientsTitle => 'Danışanlar';

  @override
  String get coachClientsEmpty =>
      'Henüz danışan yok. Web’deki Koçluk bölümünden davet bağlantısı gönder.';

  @override
  String get coachOffline =>
      'Bağlantı gerekir. En son yüklenenler gösteriliyor.';

  @override
  String get coachOfflineEmpty =>
      'Bağlantı gerekir. Danışanların hesabının sunucusundan yüklenir.';

  @override
  String get coachActivity => 'Etkinlik';

  @override
  String get coachActivityEmpty => 'Son 14 günde bir şey yok.';

  @override
  String coachFeedFinished(String client, String title) {
    return '$client bitirdi: $title';
  }

  @override
  String coachFeedMissed(String client, String title) {
    return '$client kaçırdı: $title';
  }

  @override
  String get coachFeedMissedSession => 'planlı bir antrenman';

  @override
  String coachRecords(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count rekor',
      one: '1 rekor',
    );
    return '$_temp0';
  }

  @override
  String coachLastWorkout(String title, String when) {
    return 'Son: $title, $when';
  }

  @override
  String get coachNoWorkoutYet => 'Henüz antrenman yok';

  @override
  String coachWeekDone(int done, int planned) {
    return 'Bu hafta $done/$planned yapıldı';
  }

  @override
  String coachWeekDoneUnplanned(int done) {
    String _temp0 = intl.Intl.pluralLogic(
      done,
      locale: localeName,
      other: 'Bu hafta $done antrenman',
      one: 'Bu hafta 1 antrenman',
      zero: 'Bu hafta bir şey yapılmadı',
    );
    return '$_temp0';
  }

  @override
  String coachProgramWeek(String name, int week, int weeks) {
    return '$name · $week. hafta / $weeks';
  }

  @override
  String coachProgramWeekOpen(String name, int week) {
    return '$name · $week. hafta';
  }

  @override
  String get coachProgramPaused => 'Duraklatıldı';

  @override
  String get coachProgramEndsSoon => 'Yakında bitiyor';

  @override
  String get coachNoProgram => 'Süren program yok';

  @override
  String get clientThisWeek => 'Bu hafta';

  @override
  String get clientRecentWorkouts => 'Son antrenmanlar';

  @override
  String get clientNoRecentWorkouts =>
      'Son beş haftada bitirilen antrenman yok.';

  @override
  String get clientWorkoutOpen => 'Bitmedi';

  @override
  String get clientDayMissed => 'Kaçırıldı';

  @override
  String get clientNoteUnread => 'Henüz okunmadı';

  @override
  String get clientAddDayNote => 'Not ekle';

  @override
  String get clientPrivateNotes => 'Özel notlar';

  @override
  String get clientPrivateNotesHint => 'Bunları yalnızca sen görürsün.';

  @override
  String get clientAddPrivateNote => 'Özel not ekle';

  @override
  String get clientNoPrivateNotes => 'Henüz özel not yok.';

  @override
  String dayNoteEditorTitle(String day) {
    return 'Not: $day';
  }

  @override
  String dayNoteEditorHint(String client) {
    return '$client bu gün için ne bilmeli?';
  }

  @override
  String get dayNoteDelete => 'Notu sil';

  @override
  String get privateNoteEditorTitle => 'Özel not';

  @override
  String get privateNoteEditorHint => 'Bu notu yalnızca sen görürsün';

  @override
  String get privateNoteDelete => 'Notu sil';

  @override
  String get coachSaveFailed =>
      'Kaydedilmedi. Bağlantını kontrol et ve yeniden dene.';

  @override
  String get clientEnd => 'Koçluğu bitir';

  @override
  String clientEndTitle(String name) {
    return '$name için koçluk bitsin mi?';
  }

  @override
  String get clientEndBody =>
      'Planı ve antrenmanları onda kalır. Artık onları göremez, planını değiştiremezsin ve danışan bilgilendirilir.';

  @override
  String clientEnded(String name) {
    return '$name için koçluğun bitti';
  }

  @override
  String get clientWorkout => 'Antrenman';

  @override
  String get clientExercise => 'Egzersiz';

  @override
  String get clientExerciseSkipped => 'Atlandı';

  @override
  String clientExercises(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count egzersiz',
      one: '1 egzersiz',
      zero: 'Egzersiz yok',
    );
    return '$_temp0';
  }

  @override
  String get clientNoExercises => 'Egzersiz yok';

  @override
  String get clientNoSets => 'Kayıtlı set yok';

  @override
  String clientSets(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count set',
      one: '1 set',
      zero: 'Set yok',
    );
    return '$_temp0';
  }

  @override
  String clientWorkSets(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count çalışma seti',
      one: '1 çalışma seti',
    );
    return '$_temp0';
  }

  @override
  String clientSetRir(String rir) {
    return 'RIR $rir';
  }

  @override
  String get clientRecordHeaviest => 'En yüksek ağırlık';

  @override
  String get clientRecordOneRepMax => 'En iyi tahmini 1RM';

  @override
  String get clientRecordReps => 'En çok tekrar';

  @override
  String get clientRecordVolume => 'En iyi antrenman hacmi';

  @override
  String get clientRecordTime => 'En uzun süre';

  @override
  String get clientRecordDistance => 'En uzun mesafe';

  @override
  String get clientMonth => 'Ay';

  @override
  String get clientMonthBack => 'Önceki ay';

  @override
  String get clientMonthNext => 'Sonraki ay';

  @override
  String get clientLegendDone => 'Yapıldı';

  @override
  String get clientLegendNote => 'Not';

  @override
  String get clientPlanSession => 'Antrenman planla';

  @override
  String get clientPlanTitle => 'Plan';

  @override
  String clientPlanOf(String name) {
    return '$name · plan';
  }

  @override
  String get clientPlanLoading => 'Programlar ve rutinler';

  @override
  String clientPlanCounts(int programs, int routines) {
    String _temp0 = intl.Intl.pluralLogic(
      programs,
      locale: localeName,
      other: '$programs program',
      one: '1 program',
      zero: 'Program yok',
    );
    String _temp1 = intl.Intl.pluralLogic(
      routines,
      locale: localeName,
      other: '$routines rutin',
      one: '1 rutin',
      zero: 'rutin yok',
    );
    return '$_temp0 · $_temp1';
  }

  @override
  String clientFollowing(String program) {
    return 'İzlediği: $program';
  }

  @override
  String get clientFollowingNow => 'Şu an izliyorsun';

  @override
  String get clientPrograms => 'Programlar';

  @override
  String get clientRoutines => 'Rutinler';

  @override
  String get clientNoPrograms => 'Program yok';

  @override
  String get clientNoRoutines => 'Rutin yok';

  @override
  String get clientFolderEmpty => 'Bu klasörde rutin yok';

  @override
  String clientProgramShape(int weeks, int days) {
    String _temp0 = intl.Intl.pluralLogic(
      weeks,
      locale: localeName,
      other: '$weeks hafta',
      one: '1 hafta',
      zero: 'Hafta ayarlanmadı',
    );
    String _temp1 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days gün',
      one: '1 gün',
    );
    return '$_temp0 · $_temp1';
  }

  @override
  String get clientPlanEditHint =>
      'Bir programın ya da rutinin içeriğini değiştirmek için kendi kopyanı düzenle ve yeniden ver. Danışanın kopyası güncellenir, ikilenmez.';

  @override
  String get clientRemove => 'Plandan çıkar';

  @override
  String clientRemoveTitle(String name) {
    return '$name kaldırılsın mı?';
  }

  @override
  String get clientRemoveBody =>
      'Danışanın planından çıkar. Onunla yapılan antrenmanlar kalır.';

  @override
  String clientRemoved(String name) {
    return '$name kaldırıldı';
  }

  @override
  String get clientRunTitle => 'Program';

  @override
  String clientRunCycle(int cycle) {
    return '$cycle. döngü';
  }

  @override
  String clientRunStarted(String day) {
    return 'başladı: $day';
  }

  @override
  String clientRunStarts(String day) {
    return 'başlıyor: $day';
  }

  @override
  String get clientRunPaused => 'duraklatıldı';

  @override
  String get clientRunPause => 'Duraklat';

  @override
  String get clientRunResume => 'Sürdür';

  @override
  String get clientRunStop => 'Durdur';

  @override
  String get clientRunPausedDone => 'Program duraklatıldı';

  @override
  String get clientRunResumed => 'Program sürdürüldü';

  @override
  String get clientRunStopped => 'Program durduruldu';

  @override
  String get clientRunStartTitle => 'Program başlat';

  @override
  String get clientRunSwitchTitle => 'Başka programa geç';

  @override
  String get clientRunProgram => 'Program';

  @override
  String get clientRunStartsOn => 'Başlangıç günü';

  @override
  String get clientRunRestart => '1. haftadan';

  @override
  String get clientRunStart => 'Başla';

  @override
  String get clientRunSwitch => 'Geç';

  @override
  String get clientRunStartedDone => 'Program başladı';

  @override
  String get coachAccept => 'Kabul et';

  @override
  String get coachDecline => 'Reddet';

  @override
  String get coachAccepted => 'İstek kabul edildi';

  @override
  String get coachDeclined => 'İstek reddedildi';

  @override
  String get coachWithdraw => 'Geri çek';

  @override
  String get coachWithdrawn => 'İstek geri çekildi';

  @override
  String get coachRequestsIncoming => 'Sana gelen istekler';

  @override
  String get coachRequestsSent => 'Gönderdiğin istekler';

  @override
  String coachRequestFrom(String coach) {
    return '$coach sana koçluk yapmak istiyor';
  }

  @override
  String coachRequestTo(String client) {
    return 'Yanıt bekleniyor: $client';
  }

  @override
  String get coachRequestExists =>
      'Bu üyeyle zaten bir istek ya da bağlantı var';

  @override
  String get coachRequestGone => 'Bu istek zaten yanıtlandı';

  @override
  String get coachCycle => 'Bu kişiye zaten koçluk yapıyorsun';

  @override
  String get coachMemberNotFound => 'Bu kimliğe sahip üye yok';

  @override
  String get coachMemberInvalid => 'Bu bir üye kimliği değil';

  @override
  String get coachMemberSelf => 'Bu senin kendi üye kimliğin';

  @override
  String get coachMemberHasCoach => 'Bu üyenin zaten bir koçu var';

  @override
  String get coachOfflineChange => 'Bağlantı gerekir. Hiçbir şey değişmedi.';

  @override
  String get coachGivePlan => 'Plan ver';

  @override
  String get coachInvite => 'Davet et';

  @override
  String get coachInviteLink => 'Davet bağlantısı';

  @override
  String get coachInviteLinkHint =>
      'QR kodunu göster ya da bağlantıyı gönder. Giriş yapmışken açan kişi, onayladıktan sonra danışanın olur.';

  @override
  String get coachInviteMake => 'Davet bağlantısı oluştur';

  @override
  String get coachInvitesOpen => 'Açık bağlantılar';

  @override
  String coachInviteDates(String made, String ends) {
    return 'Oluşturma $made · bitiş $ends';
  }

  @override
  String get coachInviteRevoke => 'İptal et';

  @override
  String get coachInviteRevoked => 'Bağlantı iptal edildi';

  @override
  String get coachInviteMember => 'Üye kimliğiyle';

  @override
  String get coachInviteMemberHint =>
      'Sporcudan Profilindeki üye kimliğini iste. İsteği uygulamada ya da web’de yanıtlar.';

  @override
  String get coachInviteSend => 'İstek gönder';

  @override
  String get coachInviteSent => 'İstek gönderildi';

  @override
  String get coachInviteSheetTitle => 'Davet bağlantın';

  @override
  String coachInviteSheetBody(String day) {
    return 'Bir kez çalışır, son gün: $day.';
  }

  @override
  String get coachInviteQr => 'Davet bağlantısının QR kodu';

  @override
  String get coachNotifications => 'Bildirimler';

  @override
  String get coachNotificationsEmpty => 'Henüz bir şey yok';

  @override
  String get coachReadAll => 'Tümünü okundu işaretle';

  @override
  String coachUnread(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count okunmamış',
      one: '1 okunmamış',
    );
    return '$_temp0';
  }

  @override
  String get coachSomeone => 'Biri';

  @override
  String coachNoteRequest(String who) {
    return '$who sana koçluk isteği gönderdi';
  }

  @override
  String coachNoteJoined(String who) {
    return '$who danışanın oldu';
  }

  @override
  String coachNoteDeclined(String who) {
    return '$who koçluk isteğini reddetti';
  }

  @override
  String coachNoteCoachEnded(String who) {
    return '$who koçluğu bitirdi';
  }

  @override
  String coachNoteLeft(String who) {
    return '$who koçluktan ayrıldı';
  }

  @override
  String coachNoteFinished(String who, String title) {
    return '$who bitirdi: $title';
  }

  @override
  String coachNoteFinishedRecords(String who, String title, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count rekor',
      one: '1 rekor',
    );
    return '$who bitirdi: $title, $_temp0';
  }

  @override
  String get coachNoteAWorkout => 'bir antrenman';

  @override
  String get coachNoteOther => 'Koçluk güncellemesi';

  @override
  String coachPlannedOn(String day) {
    return 'Planlı gün: $day';
  }

  @override
  String get giveWhat => 'Ne';

  @override
  String get giveTo => 'Kime';

  @override
  String get giveProgram => 'Program';

  @override
  String get giveRoutines => 'Rutinler';

  @override
  String get giveFolder => 'Klasör';

  @override
  String get giveNoPrograms => 'Henüz kendi programın yok';

  @override
  String get giveNoRoutines => 'Henüz rutinin yok';

  @override
  String get giveNoFolders => 'Henüz klasörün yok';

  @override
  String get giveAgainHint =>
      'Her danışan kendi kopyasını alır. Aynısını yeniden vermek onu günceller.';

  @override
  String giveToClients(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count danışana ver',
      one: '1 danışana ver',
      zero: 'Danışan seç',
    );
    return '$_temp0';
  }

  @override
  String giveDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count danışana verildi',
      one: '1 danışana verildi',
    );
    return '$_temp0';
  }

  @override
  String givePrograms(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count program',
      one: '1 program',
    );
    return '$_temp0';
  }

  @override
  String giveRoutinesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count rutin',
      one: '1 rutin',
    );
    return '$_temp0';
  }

  @override
  String giveFolders(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count klasör',
      one: '1 klasör',
    );
    return '$_temp0';
  }

  @override
  String get giveClose => 'Tamam';

  @override
  String plannedSheetTitle(String day) {
    return 'Plan: $day';
  }

  @override
  String get plannedStrength => 'Kuvvet';

  @override
  String get plannedCardio => 'Kardiyo';

  @override
  String get plannedRoutine => 'Rutin';

  @override
  String get plannedNoRoutines =>
      'Danışanın rutini yok. Bir tane ver ya da antrenmana aşağıda ad ver.';

  @override
  String get plannedCardioType => 'Tür';

  @override
  String get plannedTitle => 'Başlık';

  @override
  String get plannedMinutes => 'Dakika';

  @override
  String get plannedRemove => 'Antrenmanı kaldır';

  @override
  String get plannedRemoveTitle => 'Bu antrenman kaldırılsın mı?';

  @override
  String get plannedRemoveBody =>
      'Danışanın haftasından çıkar. Onunla zaten yapılan antrenmanlar kalır.';

  @override
  String get plannedRemoved => 'Antrenman kaldırıldı';

  @override
  String get plannedSaved => 'Antrenman kaydedildi';

  @override
  String skipLeftoverTitleOne(String unit, String day, int week) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'döngü',
      'other': 'hafta',
    });
    return '$week. $_temp0: $day kaldı';
  }

  @override
  String skipLeftoverTitleMany(String unit, int week, int count) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'döngü',
      'other': 'hafta',
    });
    return '$week. $_temp0: $count gün kaldı';
  }

  @override
  String skipLeftoverBody(String unit, String days, int next) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'döngüyü',
      'other': 'haftayı',
    });
    return 'Yeni bir hafta başladı. Şimdi $days yap ya da $next. $_temp0 başlat.';
  }

  @override
  String skipLeftoverBodyEnd(String days) {
    return 'Yeni bir hafta başladı. Şimdi $days yap ya da programı burada bitir.';
  }

  @override
  String skipLeftoverDo(String day) {
    return 'Yap: $day';
  }

  @override
  String skipLeftoverStart(String unit, int week) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'döngüyü',
      'other': 'haftayı',
    });
    return '$week. $_temp0 başlat';
  }

  @override
  String get skipLeftoverFinish => 'Programı bitir';

  @override
  String get skipLeftoverLater => 'Sonra';

  @override
  String skipNoticeNext(String unit, String days, String day, int week) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'döngü',
      'other': 'hafta',
    });
    return '$days atlandı. Sırada: $week. $_temp0 · $day';
  }

  @override
  String skipNoticeEnd(String days) {
    return '$days atlandı. Program tamamlandı.';
  }

  @override
  String skipNoticeAutoNext(String unit, String days, String day, int week) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'döngü',
      'other': 'hafta',
    });
    return 'Yeni bir hafta başladı: $days atlandı. Sırada: $week. $_temp0 · $day';
  }

  @override
  String skipNoticeAutoEnd(String days) {
    return 'Yeni bir hafta başladı: $days atlandı. Program tamamlandı.';
  }

  @override
  String skipNoticeCarriedOn(String unit, String day, int week) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'döngü',
      'other': 'hafta',
    });
    return '$week. $_temp0 $day ile devam ediyor.';
  }

  @override
  String get skipButton => 'Atla';

  @override
  String skipSheetTitle(String day) {
    return '$day atlansın mı?';
  }

  @override
  String get skipThisDay => 'Bu günü atla';

  @override
  String skipRestOfWeek(String unit, int week) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'döngünün',
      'other': 'haftanın',
    });
    return '$week. $_temp0 kalanını atla';
  }

  @override
  String skipNextIs(String unit, String day, int week) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'cycle': 'döngü',
      'other': 'hafta',
    });
    return 'Sırada: $week. $_temp0 · $day';
  }

  @override
  String get skipEndsProgram => 'Bu, programı bitirir';

  @override
  String get skipDoAnyway => 'Yine de yap';

  @override
  String get daySkipped => 'Atlandı';

  @override
  String skipAnywayNotice(String day) {
    return '$day yeniden sırada.';
  }

  @override
  String skipWeekSkipped(int count) {
    return '$count atlandı';
  }

  @override
  String get settingsWeekLeftover => 'Hafta, gün kalmışken biterse';

  @override
  String get settingsWeekLeftoverAsk => 'Bana sor';

  @override
  String get settingsWeekLeftoverAskHint =>
      'Bugün, kalan günler mi yapılsın yoksa sonraki hafta mı başlasın diye sorar.';

  @override
  String get settingsWeekLeftoverCarryOn => 'Devam et';

  @override
  String get settingsWeekLeftoverCarryOnHint =>
      'Kaldığın yerden devam et: takvim ne derse desin önce kalan günler gelir.';

  @override
  String get settingsWeekLeftoverNextWeek => 'Gelecek hafta';

  @override
  String get settingsWeekLeftoverNextWeekHint =>
      'Sonraki haftayı başlat: yeni hafta başlayınca kalan günler atlanır.';

  @override
  String coachProgramStarts(String name, String day) {
    return '$name · başlıyor: $day';
  }

  @override
  String coachFeedSkipped(String name, int week, String day, String program) {
    return '$name atladı: $program, $week. hafta · $day';
  }

  @override
  String cardioPlanZone(String amount, int zone) {
    return '$amount · $zone. bölge';
  }

  @override
  String cardioPlanZones(String amount, int from, int to) {
    return '$amount · $from–$to. bölgeler';
  }

  @override
  String cardioBlocksDone(int done, int total) {
    return '$done/$total blok';
  }

  @override
  String cardioBlocksShort(int done, int total) {
    return '$done/$total blok';
  }

  @override
  String cardioRoundsDone(int done, int total) {
    return '$done/$total tur';
  }

  @override
  String cardioTimeOf(String done, String total) {
    return '$done/$total';
  }

  @override
  String get summaryIntervals => 'İnterval';

  @override
  String get summaryBlocks => 'Bloklar';

  @override
  String get summaryAvgHeart => 'Ort. nabız';

  @override
  String get phaseNotRun => 'Yapılmadı';

  @override
  String phaseEditTitle(String phase, String planned) {
    return '$phase · planlanan $planned';
  }

  @override
  String get phaseHeartField => 'bpm';

  @override
  String get phaseSave => 'Kaydet';

  @override
  String cardioBlockOf(int block, int blocks) {
    return '$block. blok / $blocks';
  }

  @override
  String get cardioEndSession => 'Seansı sonlandır';

  @override
  String get cardioSkipSession => 'Seansı atla';

  @override
  String cardioIntervalsDone(int done, int total) {
    return 'İnterval · $done/$total tur';
  }

  @override
  String get phaseClear => 'Temizle';

  @override
  String get settingsLanguage => 'Dil';

  @override
  String get settingsLanguagePhone => 'Telefonla aynı';

  @override
  String get obLanguageTitle => 'Hangi dili istersin?';

  @override
  String get obLanguageHint => 'Sonra Profil’den değiştirebilirsin.';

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
    return '$first ve $last';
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
  String get heartRateStrap => 'Bant';

  @override
  String get bandYellow => 'Sarı';

  @override
  String get bandOrange => 'Turuncu';

  @override
  String get bandRed => 'Kırmızı';

  @override
  String get bandPink => 'Pembe';

  @override
  String get bandPurple => 'Mor';

  @override
  String get bandBlue => 'Mavi';

  @override
  String get bandGreen => 'Yeşil';

  @override
  String get bandBrown => 'Kahverengi';

  @override
  String get bandBlack => 'Siyah';

  @override
  String get bandGrey => 'Gri';

  @override
  String get bandOther => 'Bant';

  @override
  String get eqDumbbell => 'Dambıllar';

  @override
  String get eqAdjustableDumbbells => 'Ayarlanabilir dambıllar';

  @override
  String get eqDumbbellHandles => 'Plaka takılan dambıl barları';

  @override
  String get eqBarbell => 'Barbell';

  @override
  String get eqEzBar => 'EZ curl bar';

  @override
  String get eqTrapBar => 'Trap bar';

  @override
  String get eqSafetySquatBar => 'Safety squat bar';

  @override
  String get eqFixedBarbells => 'Sabit ağırlıklı barbell’ler';

  @override
  String get eqWeightPlates => 'Ağırlık plakaları';

  @override
  String get eqKettlebell => 'Kettlebell’ler';

  @override
  String get eqMedicineBall => 'Sağlık topu';

  @override
  String get eqSlamBall => 'Slam ball';

  @override
  String get eqSandbag => 'Kum torbası (sandbag)';

  @override
  String get eqWeightVest => 'Ağırlık yeleği';

  @override
  String get eqDipBelt => 'Dips kemeri';

  @override
  String get eqAnkleWeights => 'Ayak bileği ağırlıkları';

  @override
  String get eqFlatBench => 'Düz sehpa';

  @override
  String get eqAdjustableBench => 'Ayarlanabilir sehpa';

  @override
  String get eqInclineBench => 'Eğimli sehpa (incline)';

  @override
  String get eqDeclineBench => 'Ters eğimli sehpa (decline)';

  @override
  String get eqBenchPressStation => 'Bench press istasyonu';

  @override
  String get eqPreacherBench => 'Preacher curl sehpası';

  @override
  String get eqSquatRack => 'Squat rack';

  @override
  String get eqPowerRack => 'Power rack';

  @override
  String get eqSmithMachine => 'Smith machine';

  @override
  String get eqPullUpBar => 'Barfiks barı';

  @override
  String get eqDipStation => 'Dips istasyonu';

  @override
  String get eqCaptainsChair => 'Captain’s chair';

  @override
  String get eqRomanChair => 'Hyperextension sehpası';

  @override
  String get eqGluteHamDeveloper => 'Glute-ham developer';

  @override
  String get eqLandmine => 'Landmine';

  @override
  String get eqPlyoBox => 'Plyo box';

  @override
  String get eqStepPlatform => 'Step tahtası';

  @override
  String get eqDualCable => 'Çift ayarlanabilir kablo';

  @override
  String get eqCableCrossover => 'Cable crossover';

  @override
  String get eqSingleCable => 'Tek kablo istasyonu';

  @override
  String get eqLatPulldown => 'Lat pulldown';

  @override
  String get eqSeatedCableRow => 'Oturarak kablo row';

  @override
  String get eqRopeAttachment => 'Kablo halatı';

  @override
  String get eqStraightBarAttachment => 'Kablo düz barı';

  @override
  String get eqVBarAttachment => 'Kablo V-bar';

  @override
  String get eqLatBarAttachment => 'Lat pulldown barı';

  @override
  String get eqDHandles => 'D tutamaklar';

  @override
  String get eqAnkleStrap => 'Ayak bileği kayışı';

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
  String get eqSeatedLegCurl => 'Oturarak leg curl';

  @override
  String get eqLyingLegCurl => 'Yatarak leg curl';

  @override
  String get eqStandingLegCurl => 'Ayakta leg curl';

  @override
  String get eqHipAbductor => 'Dış kalça makinesi (abductor)';

  @override
  String get eqHipAdductor => 'İç bacak makinesi (adductor)';

  @override
  String get eqHipThrustMachine => 'Hip thrust makinesi';

  @override
  String get eqGluteKickback => 'Glute kickback makinesi';

  @override
  String get eqStandingCalfRaise => 'Ayakta calf raise';

  @override
  String get eqSeatedCalfRaise => 'Oturarak calf raise';

  @override
  String get eqChestPress => 'Chest press';

  @override
  String get eqInclineChestPress => 'Incline chest press';

  @override
  String get eqPecDeck => 'Pec deck / rear delt fly';

  @override
  String get eqShoulderPress => 'Shoulder press';

  @override
  String get eqLateralRaiseMachine => 'Lateral raise makinesi';

  @override
  String get eqRowMachine => 'Göğüs destekli row makinesi';

  @override
  String get eqTBarRow => 'T-bar row';

  @override
  String get eqPulldownMachine => 'Plakalı pulldown';

  @override
  String get eqPulloverMachine => 'Pullover makinesi';

  @override
  String get eqAssistedPullUp => 'Destekli barfiks / dips';

  @override
  String get eqBicepCurlMachine => 'Biceps curl makinesi';

  @override
  String get eqTricepsMachine => 'Triceps / dips makinesi';

  @override
  String get eqBackExtension => 'Back extension makinesi';

  @override
  String get eqReverseHyper => 'Reverse hyper';

  @override
  String get eqAbCrunchMachine => 'Karın (crunch) makinesi';

  @override
  String get eqRotaryTorso => 'Rotary torso';

  @override
  String get eqResistanceBands => 'Direnç bantları';

  @override
  String get eqLoopBands => 'Halka bantlar';

  @override
  String get eqPullUpBands => 'Barfiks destek bantları';

  @override
  String get eqSuspensionTrainer => 'TRX tipi askı';

  @override
  String get eqRings => 'Jimnastik halkaları';

  @override
  String get eqTreadmill => 'Koşu bandı';

  @override
  String get eqRowingMachine => 'Kürek makinesi';

  @override
  String get eqStationaryBike => 'Kondisyon bisikleti';

  @override
  String get eqRecumbentBike => 'Yatay bisiklet';

  @override
  String get eqSpinBike => 'Spin bisikleti';

  @override
  String get eqAirBike => 'Air bike';

  @override
  String get eqElliptical => 'Eliptik';

  @override
  String get eqStairClimber => 'Merdiven makinesi';

  @override
  String get eqSkiErg => 'SkiErg';

  @override
  String get eqArmErgometer => 'Kol ergometresi';

  @override
  String get eqJumpRope => 'İp atlama';

  @override
  String get eqPool => 'Yüzme havuzu';

  @override
  String get eqAbWheel => 'Karın tekerleği';

  @override
  String get eqStabilityBall => 'Pilates topu';

  @override
  String get eqBosu => 'BOSU topu';

  @override
  String get eqFoamRoller => 'Foam roller';

  @override
  String get eqExerciseMat => 'Egzersiz matı';

  @override
  String get eqSled => 'İtme kızağı';

  @override
  String get eqBattleRopes => 'Battle rope';

  @override
  String get eqClimbingRope => 'Tırmanma halatı';

  @override
  String get eqStretchingStrap => 'Esneme kayışı';

  @override
  String get eqParallettes => 'Paralel barlar (parallettes)';

  @override
  String get eqHandGripper => 'El yayı';

  @override
  String get eqWristRoller => 'Bilek makarası';

  @override
  String get eqTire => 'Lastik';

  @override
  String get eqSledgehammer => 'Balyoz';

  @override
  String get permCamera =>
      'İlerleme fotoğrafları ve kendi egzersizlerinin fotoğraflarını çek. Bu iPhone’da kalırlar ve asla yüklenmezler.';

  @override
  String get permPhotos =>
      'İlerleme fotoğraflarını ve kendi egzersizlerinin fotoğraflarını seç. Bu iPhone’da kalırlar ve asla yüklenmezler.';

  @override
  String get permHealthRead =>
      'Eğilimlerini göstermek için vücut ağırlığını, yağ oranını ve yağsız kütleni okur (bu iPhone’da kalır), diğer uygulamalardaki antrenmanları nabızlarıyla içe aktarır; uykunu ve ne kadar toparlandığını puanlamak için de uyku, nabız, nabız değişkenliği, solunum hızı, kan oksijeni, bilek sıcaklığı, adımlar, aktif enerji ve VO₂ max verilerini okur. Giriş yaparsan içe aktarılan antrenmanlar hesabınla eşitlenir; uyku, kalp ve etkinlik verileri yalnızca bunu açarsan.';

  @override
  String get permHealthWrite =>
      'Bitirdiğin antrenmanları, GPS ile izlediğin etkinliğin rotasıyla birlikte, vücut ağırlığını ve yağ oranını Apple Health’e kaydeder.';

  @override
  String get permLocation =>
      'GPS ile izlemeyi seçtiğin koşu, yürüyüş, bisiklet ya da doğa yürüyüşünün mesafesini ölçer ve rotasını çizer. Konumun yalnızca o seans kaydedilirken okunur. Rota sunucumuza gönderilmez; Apple Health’e kaydedilebilir.';

  @override
  String get permLocationAlways =>
      'Sore Today konumunu asla her zaman istemez. Yalnızca GPS ile izlemeyi seçtiğin bir etkinlik kaydedilirken okur; ekran kilitliyken de.';

  @override
  String get permBluetooth =>
      'Antrenmanlarda göğüs bandının ya da kol bandının nabzını okur.';

  @override
  String get permWatchHealthRead => 'Antrenman sırasında nabzını gösterir.';

  @override
  String get permWatchHealthWrite =>
      'Antrenmanlarını nabız, kalori, mesafe ve rotalarla Apple Health’e kaydeder.';

  @override
  String get permWatchLocation =>
      'Açık havadaki koşu, bisiklet, doğa yürüyüşü ve yüzmelerinin rotasını, mesafesini ve temposunu kaydeder.';

  @override
  String get healthPrivacyTitle =>
      'Sore Today sağlık verilerini nasıl kullanır';

  @override
  String get healthPrivacyReads =>
      'Hazırlığını, toparlanmanı, vücudunu ve antrenmanını göstermek için uyku, nabız, dinlenik nabız, nabız değişkenliği, solunum, kan oksijeni, cilt sıcaklığı, adımlar, aktif enerji, VO₂ max, vücut ağırlığı, yağ oranı, yağsız kütle ve diğer uygulamaların antrenmanlarını okur.';

  @override
  String get healthPrivacyWrites =>
      'Bitirdiğin antrenmanları mesafe ve rotalarıyla, kaydettiğin vücut ağırlığını ve yağ oranını yazar.';

  @override
  String get healthPrivacyAccount =>
      'Hesap olmadan hepsi bu telefonda kalır. Hesapla, diğer uygulamaların antrenmanları antrenmanınla birlikte eşitlenir; uyku, kalp ve etkinlik verileri yalnızca Sağlık verilerini eşitle seçeneğini açarsan. Health Connect’ten okunan vücut ağırlığı, yağ oranı ve yağsız kütle bu telefondan asla çıkmaz.';

  @override
  String get healthPrivacyNever =>
      'Asla satılmaz ve asla reklam için kullanılmaz.';

  @override
  String get healthPrivacyOpen => 'Gizlilik politikasını oku';

  @override
  String get healthPrivacyClose => 'Kapat';

  @override
  String get waWarmupsDone => 'Isınmalar tamam';

  @override
  String get waSkipSet => 'Seti atla';

  @override
  String get waAddSet => 'Set ekle';

  @override
  String get waChangeExercise => 'Egzersizi değiştir';

  @override
  String get waSkipExercise => 'Egzersizi atla';

  @override
  String get waCompleteExercise => 'Egzersizi tamamla';

  @override
  String get waEffort => 'Efor';

  @override
  String get waEndWorkout => 'Antrenmanı sonlandır';

  @override
  String get waNotes => 'Notlar';

  @override
  String get waMoreOnIphone => 'Fazlası iPhone’da';

  @override
  String get waChange => 'Değiştir';

  @override
  String get waRepsInReserve => 'Yedekte tekrar';

  @override
  String get waDone => 'Tamam';

  @override
  String get waSaved => 'Kaydedildi';

  @override
  String waSavedKm(String km) {
    return 'Kaydedildi · $km km';
  }

  @override
  String waStartingNow(String name) {
    return '$name başlıyor';
  }

  @override
  String waNextIn(String phase) {
    return 'Sıradaki $phase';
  }

  @override
  String get waAboveRange => 'Aralık üstü · yavaşla';

  @override
  String get waBelowRange => 'Aralık altı · hızlan';

  @override
  String waAboveZone(String zone) {
    return '$zone. bölge üstü · yavaşla';
  }

  @override
  String waBelowZone(String zone) {
    return '$zone. bölge altı · hızlan';
  }

  @override
  String get waGoalReached => 'Hedef tamam · devam et ya da bitir';

  @override
  String get waPausedOnIphone => 'iPhone’da duraklatıldı';

  @override
  String get waResumed => 'Sürüyor';

  @override
  String get waPaused => 'Duraklatıldı';

  @override
  String waOf(String index, String count) {
    return '$index/$count';
  }

  @override
  String get waStillGoing => 'Hâlâ sürüyor mu?';

  @override
  String get waNothingLogged => 'Bir süredir kayıt yok.';

  @override
  String get waIphoneUnreachable => 'iPhone’a ulaşılamıyor.';

  @override
  String get waKeepGoing => 'Devam et';

  @override
  String get waStopOnWatch => 'Saatte durdur';

  @override
  String get waStopSavesNothing =>
      'Saatte durdurmak Sağlık’a bir şey kaydetmez.';

  @override
  String get waNotConnected => 'iPhone bağlı değil';

  @override
  String get waNotConnectedKept =>
      'iPhone bağlı değil. Setler saatte saklanır.';

  @override
  String waZone(String zone) {
    return '$zone. bölge';
  }

  @override
  String waZoneShort(String zone) {
    return 'B$zone';
  }

  @override
  String get waInRange => 'Aralıkta';

  @override
  String get waBelow => 'Altında · hızlan';

  @override
  String get waAbove => 'Üstünde · yavaşla';

  @override
  String get waSuggestedSame => 'Öneri · geçen seferkiyle aynı';

  @override
  String get waSuggestedOnly => 'Öneri · geçen sefer yok';

  @override
  String get waSuggested => 'Önerilen';

  @override
  String get waLastTime => 'Geçen sefer';

  @override
  String get waEnteredOnPhone => 'Telefonda girildi';

  @override
  String get waEnteredOther => 'Diğer';

  @override
  String get waEnteredShowOthers =>
      'Telefonda girildi. Öneriyi ve geçen seferi göster';

  @override
  String get waUsePhone => 'Telefondakini kullan';

  @override
  String get waExercises => 'Egzersizler';

  @override
  String waLast(String values) {
    return 'Son $values';
  }

  @override
  String get waElapsed => 'Geçen süre';

  @override
  String get waVolume => 'Hacim';

  @override
  String get waSets => 'Setler';

  @override
  String get waHeartRate => 'Nabız';

  @override
  String waHeartRateFrom(String source) {
    return 'Nabız · $source';
  }

  @override
  String get waBackToSet => 'Sete dön';

  @override
  String get waReps => 'Tekrar';

  @override
  String get waWeight => 'Ağırlık';

  @override
  String get waLoad => 'Yük';

  @override
  String get waStopAlert => 'Durdurmak için Crown’u çevir ya da dokun';

  @override
  String get waTimeInZone => 'Bölgede süre';

  @override
  String get waNextSegment => 'Sonraki bölüm';

  @override
  String get waLeft => 'Kalan';

  @override
  String get waDistance => 'Mesafe';

  @override
  String get waPace => 'Tempo';

  @override
  String get waAvgHeartRate => 'Ort. nabız';

  @override
  String get waTarget => 'Hedef';

  @override
  String get waPlan => 'Plan';

  @override
  String get waResume => 'Sürdür';

  @override
  String get waPause => 'Duraklat';

  @override
  String get waLockWater => 'Su kilidi';

  @override
  String get waZoneAlerts => 'Bölge uyarıları';

  @override
  String get waEnd => 'Bitir';

  @override
  String get waSkip => 'Atla';

  @override
  String waNextIs(String name) {
    return 'Sırada: $name';
  }

  @override
  String get waNothingNext => 'Sırada yok · son set tamam';

  @override
  String get waStartingOnIphone => 'iPhone’da başlıyor…';

  @override
  String get waWorkout => 'Antrenman';

  @override
  String get waOpenOnIphone => 'iPhone’da aç';

  @override
  String get waFollow => 'Saatte izle';

  @override
  String get waStart => 'Başla';

  @override
  String get waIphoneAway => 'iPhone uzakta · sonra eşitlenir';

  @override
  String get waNeedsIphone => 'iPhone gerekir';

  @override
  String get waNoProgramDay => 'Başlatılacak program günü yok.';

  @override
  String get waStartOnIphone => 'iPhone’unda antrenman başlat, burada açılır.';

  @override
  String get waOpenApp => 'iPhone’unda Sore Today’i aç.';

  @override
  String get waComesFromIphone => 'Antrenman iPhone’dan gelir.';

  @override
  String get waNext => 'Sonraki';

  @override
  String waSetCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count set',
      one: '1 set',
    );
    return '$_temp0';
  }

  @override
  String waExerciseCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count egzersiz',
      one: '1 egzersiz',
    );
    return '$_temp0';
  }

  @override
  String waSegmentCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count bölüm',
      one: '1 bölüm',
    );
    return '$_temp0';
  }

  @override
  String get waTime => 'Süre';

  @override
  String get waFinishWorkout => 'Antrenmanı bitir';

  @override
  String get waDiscard => 'At';

  @override
  String get waFinishOffline =>
      'iPhone bağlı değil: Bitir, burada Sağlık’a kaydeder; iPhone’a, uygulama orada açılınca gelir.';

  @override
  String get waDiscardQuestion => 'Bu antrenman atılsın mı?';

  @override
  String get waDiscardWorkout => 'Antrenmanı at';

  @override
  String get waKeepIt => 'Kalsın';

  @override
  String get waDiscardNote => 'Sağlık’a ya da iPhone’a hiçbir şey kaydedilmez.';

  @override
  String get waWhere => 'Nerede';

  @override
  String get waPool => 'Havuz';

  @override
  String get waOpenWater => 'Açık su';

  @override
  String get waOutdoor => 'Açık hava';

  @override
  String get waIndoor => 'Kapalı alan';

  @override
  String get waHowDidItFeel => 'Nasıl hissettirdi?';

  @override
  String get waCardioDone => 'Kardiyo tamam';

  @override
  String get waCardio => 'Kardiyo';

  @override
  String waMinutesShort(String count) {
    return '${count}dk';
  }

  @override
  String get waPhaseWarmup => 'Isınma';

  @override
  String get waPhaseWork => 'Çalışma';

  @override
  String get waPhaseRest => 'Dinlenme';

  @override
  String get waPhaseCooldown => 'Soğuma';

  @override
  String get waPhaseSteady => 'Sabit tempo';

  @override
  String waWeek(String week) {
    return '$week. hafta';
  }

  @override
  String waSetNumber(String index, String count) {
    return 'Set $index/$count';
  }

  @override
  String waWarmupNumber(String index, String count) {
    return 'Isınma $index/$count';
  }

  @override
  String waWarmupNumberShort(String index, String count) {
    return 'I$index/$count';
  }

  @override
  String get waBodyweight => 'VA';

  @override
  String get waTypeSet => 'Set';

  @override
  String get waTypeWarmup => 'Isınma';

  @override
  String get waTypeDrop => 'Drop set';

  @override
  String get waTypePartial => 'Yarım tekrar';

  @override
  String get waTypeHold => 'Bekletme';

  @override
  String get waTypeMyoRep => 'Myo-rep';

  @override
  String get waTypeExtra => 'Ekstra set';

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
    return 'En çok $bpm bpm';
  }

  @override
  String waBpmFrom(String bpm) {
    return '$bpm bpm ve üstü';
  }

  @override
  String get waTalkFull => 'Tam cümlelerle konuşabilirsin';

  @override
  String get waTalkShort => 'Kısa cümlelerle konuşabilirsin';

  @override
  String get waTalkFew => 'Bir seferde yalnızca birkaç kelime';

  @override
  String get waTalkNone => 'Konuşamayacak kadar zor';

  @override
  String waRound(String round, String rounds) {
    return '$round. tur / $rounds';
  }

  @override
  String get waToday => 'Bugün';

  @override
  String waTodayIs(String name) {
    return 'Bugün: $name';
  }

  @override
  String get waNothingPlanned => 'Planlı antrenman yok';

  @override
  String get waWidgetAbout =>
      'Bugünkü antrenman ya da süren antrenmanın seti ve dinlenmesi.';

  @override
  String waRestOver(String detail) {
    return 'Dinlenme bitti · $detail';
  }

  @override
  String get waNotUpdating => 'Güncellenmiyor · Uygulamayı aç';

  @override
  String get waSwapOriginal => 'Planın egzersizi';

  @override
  String get waSwapPlanned => 'Planda';

  @override
  String get waSwapElsewhere => 'Diğer ekipman';

  @override
  String get waSwapSameMuscle => 'Aynı kas';
}
