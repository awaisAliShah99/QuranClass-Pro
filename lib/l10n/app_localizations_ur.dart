// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Urdu (`ur`).
class AppLocalizationsUr extends AppLocalizations {
  AppLocalizationsUr([String locale = 'ur']) : super(locale);

  @override
  String get appTitle => 'حفاظ ٹریکر';

  @override
  String get home => 'ہوم';

  @override
  String get attendance => 'حاضری';

  @override
  String get fees => 'فیس';

  @override
  String get reports => 'رپورٹس';

  @override
  String get settings => 'ترتیبات';

  @override
  String get previousDay => 'پچھلا دن';

  @override
  String get nextDay => 'اگلا دن';

  @override
  String get todayAttendanceSummary => 'آج کی حاضری کا خلاصہ';

  @override
  String get addStudentsToRecordAttendance =>
      'حاضری درج کرنے کے لیے ہوم سے طلبہ شامل کریں۔';

  @override
  String attendanceHistoryFor(Object name) {
    return '$name کی حاضری کی تاریخ';
  }

  @override
  String get present => 'حاضر';

  @override
  String get absent => 'غیر حاضر';

  @override
  String get leave => 'رخصت';

  @override
  String studentAttendanceHistory(Object name) {
    return '$name کی حاضری کی تاریخ';
  }

  @override
  String get couldNotLoadAttendanceHistory => 'حاضری کی تاریخ لوڈ نہیں ہو سکی۔';

  @override
  String get noAttendanceHistoryYet => 'ابھی حاضری کا کوئی ریکارڈ نہیں۔';

  @override
  String get close => 'بند کریں';

  @override
  String get previousMonth => 'پچھلا مہینہ';

  @override
  String get nextMonth => 'اگلا مہینہ';

  @override
  String get addStudentsToTrackFees =>
      'ماہانہ فیس کا ریکارڈ رکھنے کے لیے ہوم سے طلبہ شامل کریں۔';

  @override
  String feeHistoryFor(Object name) {
    return '$name کی فیس کی تاریخ';
  }

  @override
  String get paid => 'ادا شدہ';

  @override
  String get unpaid => 'غیر ادا شدہ';

  @override
  String studentFeeHistory(Object name) {
    return '$name کی فیس کی تاریخ';
  }

  @override
  String get couldNotLoadFeeHistory => 'فیس کی تاریخ لوڈ نہیں ہو سکی۔';

  @override
  String get noFeeHistoryYet => 'ابھی فیس کا کوئی ریکارڈ نہیں۔';

  @override
  String get editStudent => 'طالب علم میں ترمیم';

  @override
  String get addStudent => 'طالب علم شامل کریں';

  @override
  String get studentName => 'طالب علم کا نام';

  @override
  String get enterStudentName => 'طالب علم کا نام درج کریں';

  @override
  String get nameIsRequired => 'نام درج کرنا ضروری ہے';

  @override
  String get cancel => 'منسوخ';

  @override
  String get save => 'محفوظ کریں';

  @override
  String get add => 'شامل کریں';

  @override
  String editStudentNamed(Object name) {
    return '$name میں ترمیم';
  }

  @override
  String deleteStudentNamed(Object name) {
    return '$name کو حذف کریں';
  }

  @override
  String welcomeName(Object name) {
    return 'خوش آمدید، $name';
  }

  @override
  String get students => 'طلبہ';

  @override
  String studentCount(int count) {
    return '$count طلبہ';
  }

  @override
  String get deleteStudentTitle => 'طالب علم حذف کریں';

  @override
  String deleteStudentQuestion(Object name) {
    return 'کیا آپ $name کو حذف کرنا چاہتے ہیں؟';
  }

  @override
  String get delete => 'حذف کریں';

  @override
  String get noStudentsYet => 'ابھی کوئی طالب علم نہیں';

  @override
  String get addFirstStudent => 'شروع کرنے کے لیے اپنا پہلا طالب علم شامل کریں';

  @override
  String get welcomeToApp => 'حفاظ ٹریکر میں خوش آمدید';

  @override
  String get onboardingIntroduction =>
      'آئیے شروع کرتے ہیں۔ ہم آپ کو کس نام سے پکاریں؟';

  @override
  String get yourName => 'آپ کا نام';

  @override
  String get enterYourName => 'اپنا نام درج کریں';

  @override
  String get continueLabel => 'جاری رکھیں';

  @override
  String get attendanceDistribution => 'حاضری کی تقسیم';

  @override
  String get dailyAttendanceCounts => 'روزانہ حاضری کی تعداد';

  @override
  String get attendancePercentageLast12Months =>
      'گزشتہ ۱۲ ماہ کی حاضری کا تناسب';

  @override
  String get noClassData => 'کلاس کا کوئی ڈیٹا نہیں';

  @override
  String get classAttendanceUnavailable =>
      'کلاس کی حاضری کی رپورٹ دستیاب نہیں۔';

  @override
  String get totalStudents => 'کل طلبہ';

  @override
  String get classAttendanceDistribution => 'کلاس حاضری کی تقسیم';

  @override
  String get studentAttendancePercentages => 'طلبہ کی حاضری کے تناسب';

  @override
  String get classAttendanceTrendLast12Months =>
      'گزشتہ ۱۲ ماہ میں کلاس حاضری کا رجحان';

  @override
  String get addStudentsForClassAttendance =>
      'کلاس کی حاضری کا ریکارڈ رکھنے کے لیے طلبہ شامل کریں۔';

  @override
  String get addStudentsForIndividualReports =>
      'انفرادی حاضری کی رپورٹ دیکھنے کے لیے طلبہ شامل کریں۔';

  @override
  String get addStudentsForFeesReports =>
      'ماہانہ فیس کی رپورٹ دیکھنے کے لیے طلبہ شامل کریں۔';

  @override
  String get studentSelector => 'طالب علم';

  @override
  String get monthlyFeeStatus => 'ماہانہ فیس کی کیفیت';

  @override
  String get paidUnpaidRecent12Months =>
      'گزشتہ ۱۲ ماہ کی ادا شدہ اور غیر ادا شدہ فیس';

  @override
  String get exportCanceled => 'برآمد منسوخ کر دی گئی۔';

  @override
  String get pdfSaved => 'پی ڈی ایف محفوظ ہو گئی۔';

  @override
  String get couldNotExportReport => 'رپورٹ برآمد نہیں ہو سکی۔';

  @override
  String get shareActionSelected => 'شیئر کرنے کا عمل منتخب کیا گیا۔';

  @override
  String get sharingCanceled => 'شیئرنگ منسوخ کر دی گئی۔';

  @override
  String get shareResultUnavailable =>
      'شیئرنگ ونڈو کھلی، لیکن نتیجہ دستیاب نہیں۔';

  @override
  String get couldNotShareReport => 'رپورٹ شیئر نہیں ہو سکی۔';

  @override
  String get changeMonth => 'مہینہ تبدیل کریں';

  @override
  String get attendanceSummary => 'حاضری';

  @override
  String get dailyAttendanceHistory => 'روزانہ حاضری کی تاریخ';

  @override
  String get noMarkedAttendanceThisMonth =>
      'اس مہینے حاضری کا کوئی اندراج نہیں۔';

  @override
  String get unmarked => 'غیر درج شدہ';

  @override
  String lowAttendanceBelow(Object threshold) {
    return '$threshold% سے کم حاضری';
  }

  @override
  String get noStudentsLowAttendance =>
      'اس مہینے کم حاضری والا کوئی طالب علم نہیں۔';

  @override
  String get studentFeeStatus => 'طالب علم کی فیس کی کیفیت';

  @override
  String get unpaidNoRecord => 'غیر ادا شدہ · کوئی ریکارڈ محفوظ نہیں';

  @override
  String get savePdf => 'پی ڈی ایف محفوظ کریں';

  @override
  String get sharePdf => 'پی ڈی ایف شیئر کریں';

  @override
  String get noStudentsForReports => 'رپورٹ دیکھنے کے لیے طلبہ شامل کریں۔';

  @override
  String get retry => 'دوبارہ کوشش کریں';

  @override
  String get studentSection => 'طالب علم';

  @override
  String get classSection => 'کلاس';

  @override
  String get noChartData => 'اس مدت کے لیے چارٹ کا کوئی ڈیٹا نہیں۔';

  @override
  String get settingsDescription =>
      'اپنی پروفائل، زبان اور ظاہری انداز کا نظم کریں۔';

  @override
  String get language => 'زبان';

  @override
  String get english => 'انگریزی';

  @override
  String get urdu => 'اردو';

  @override
  String get appearance => 'ظاہری انداز';

  @override
  String get system => 'سسٹم';

  @override
  String get light => 'روشن';

  @override
  String get dark => 'تاریک';

  @override
  String get hafizProfile => 'حافظ کی پروفائل';

  @override
  String get hafizName => 'حافظ کا نام';

  @override
  String get saveName => 'نام محفوظ کریں';

  @override
  String get nameUpdated => 'نام اپ ڈیٹ ہو گیا';

  @override
  String get couldNotSaveName => 'نام محفوظ نہیں ہو سکا۔ دوبارہ کوشش کریں۔';

  @override
  String get preferencesSaveFailed =>
      'ترجیح محفوظ نہیں ہو سکی۔ دوبارہ کوشش کریں۔';

  @override
  String get deleteNamedStudentTitle => 'طالب علم حذف کریں';

  @override
  String deleteNamedStudentQuestion(Object name) {
    return 'کیا آپ $name کو حذف کرنا چاہتے ہیں؟';
  }

  @override
  String reportStudent(Object name) {
    return 'طالب علم: $name';
  }

  @override
  String reportMonth(Object month) {
    return 'مہینہ: $month';
  }

  @override
  String get monthlyAttendanceReport => 'ماہانہ حاضری کی رپورٹ';

  @override
  String get attendanceLabel => 'حاضری';

  @override
  String get monthlyAttendanceDistribution => 'ماہانہ حاضری کی تقسیم';

  @override
  String get dailyAttendanceLabel => 'روزانہ حاضری';

  @override
  String get attendancePercentageTrend => 'گزشتہ ۱۲ ماہ میں حاضری کا تناسب';

  @override
  String get dateWiseAttendance => 'تاریخ کے مطابق حاضری';

  @override
  String get monthlyFeesReport => 'ماہانہ فیس کی رپورٹ';

  @override
  String reportTotalStudents(Object count) {
    return 'کل طلبہ: $count';
  }

  @override
  String get paidAndUnpaidStudents => 'ادا شدہ اور غیر ادا شدہ طلبہ';

  @override
  String get recent12MonthComparison => 'گزشتہ ۱۲ ماہ کا موازنہ';

  @override
  String get studentWiseStatus => 'طالب علم کے لحاظ سے کیفیت';

  @override
  String get noAttendanceDataThisMonth => 'اس مہینے حاضری کا کوئی ڈیٹا نہیں۔';

  @override
  String get noMarkedAttendanceDays => 'حاضری درج کرنے کے دن موجود نہیں۔';

  @override
  String get noAttendancePercentageHistory =>
      'حاضری کے تناسب کی تاریخ موجود نہیں۔';

  @override
  String get noStudentsToReport => 'رپورٹ کے لیے کوئی طالب علم نہیں۔';

  @override
  String get noStudentsToCompare => 'موازنہ کرنے کے لیے کوئی طالب علم نہیں۔';

  @override
  String get date => 'تاریخ';

  @override
  String get status => 'کیفیت';

  @override
  String get attendancePercent => 'حاضری کا تناسب';

  @override
  String get nA => 'دستیاب نہیں';

  @override
  String get savePdfReport => 'پی ڈی ایف رپورٹ محفوظ کریں';

  @override
  String get feesSection => 'فیس';

  @override
  String get nameUpdatedMessage => 'نام اپ ڈیٹ ہو گیا';

  @override
  String get applicationPreferences => 'ایپ کی ترجیحات';

  @override
  String get settingsSaveName => 'نام محفوظ کریں';

  @override
  String get couldNotLoadStudents => 'طلبہ لوڈ نہیں ہو سکے۔';

  @override
  String get couldNotAddStudent => 'طالب علم شامل نہیں ہو سکا۔';

  @override
  String get couldNotUpdateStudent =>
      'طالب علم کی معلومات اپ ڈیٹ نہیں ہو سکیں۔';

  @override
  String get couldNotDeleteStudent => 'طالب علم حذف نہیں ہو سکا۔';

  @override
  String get couldNotLoadAttendance => 'حاضری لوڈ نہیں ہو سکی۔';

  @override
  String get couldNotSaveAttendance => 'حاضری محفوظ نہیں ہو سکی۔';

  @override
  String get couldNotLoadFees => 'فیس کا ریکارڈ لوڈ نہیں ہو سکا۔';

  @override
  String get couldNotSaveFeeStatus => 'فیس کی کیفیت محفوظ نہیں ہو سکی۔';

  @override
  String get couldNotLoadReports => 'رپورٹس لوڈ نہیں ہو سکیں۔';

  @override
  String get monthJan => 'جنوری';

  @override
  String get monthFeb => 'فروری';

  @override
  String get monthMar => 'مارچ';

  @override
  String get monthApr => 'اپریل';

  @override
  String get monthMay => 'مئی';

  @override
  String get monthJun => 'جون';

  @override
  String get monthJul => 'جولائی';

  @override
  String get monthAug => 'اگست';

  @override
  String get monthSep => 'ستمبر';

  @override
  String get monthOct => 'اکتوبر';

  @override
  String get monthNov => 'نومبر';

  @override
  String get monthDec => 'دسمبر';

  @override
  String get startupLoadingTitle => 'حفاظ ٹریکر شروع ہو رہا ہے';

  @override
  String get startupLoadingMessage => 'آپ کا مقامی ایپ ڈیٹا لوڈ ہو رہا ہے۔';

  @override
  String get startupErrorTitle => 'ایپ شروع نہیں ہو سکی';

  @override
  String get startupErrorPreferences =>
      'ایپ کی ترجیحات لوڈ نہیں ہو سکیں۔ آپ کا محفوظ ڈیٹا تبدیل نہیں کیا گیا۔';

  @override
  String get startupErrorProfile =>
      'حافظ کی پروفائل لوڈ نہیں ہو سکی۔ آپ کا محفوظ ڈیٹا تبدیل نہیں کیا گیا۔';

  @override
  String get startupErrorDatabase =>
      'مقامی ایپ ڈیٹا نہیں کھل سکا۔ موجودہ ڈیٹا بیس ریکارڈز تبدیل نہیں کیے گئے۔';

  @override
  String get startupErrorStudents =>
      'طلبہ کی فہرست لوڈ نہیں ہو سکی۔ موجودہ ریکارڈز تبدیل نہیں کیے گئے۔';

  @override
  String get startupErrorGeneric =>
      'ایپ مکمل طور پر شروع نہیں ہو سکی۔ آپ کا محفوظ ڈیٹا تبدیل نہیں کیا گیا۔';

  @override
  String get startupRetry => 'دوبارہ کوشش';
}
