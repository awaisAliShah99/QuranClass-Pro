import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_ur.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('ur'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'Hifaz Tracker'**
  String get appTitle;

  /// No description provided for @home.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get home;

  /// No description provided for @attendance.
  ///
  /// In en, this message translates to:
  /// **'Attendance'**
  String get attendance;

  /// No description provided for @fees.
  ///
  /// In en, this message translates to:
  /// **'Fees'**
  String get fees;

  /// No description provided for @reports.
  ///
  /// In en, this message translates to:
  /// **'Reports'**
  String get reports;

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// No description provided for @previousDay.
  ///
  /// In en, this message translates to:
  /// **'Previous day'**
  String get previousDay;

  /// No description provided for @nextDay.
  ///
  /// In en, this message translates to:
  /// **'Next day'**
  String get nextDay;

  /// No description provided for @todayAttendanceSummary.
  ///
  /// In en, this message translates to:
  /// **'Today\'s Attendance Summary'**
  String get todayAttendanceSummary;

  /// No description provided for @addStudentsToRecordAttendance.
  ///
  /// In en, this message translates to:
  /// **'Add students from Home to record attendance.'**
  String get addStudentsToRecordAttendance;

  /// No description provided for @attendanceHistoryFor.
  ///
  /// In en, this message translates to:
  /// **'Attendance history for {name}'**
  String attendanceHistoryFor(Object name);

  /// No description provided for @present.
  ///
  /// In en, this message translates to:
  /// **'Present'**
  String get present;

  /// No description provided for @absent.
  ///
  /// In en, this message translates to:
  /// **'Absent'**
  String get absent;

  /// No description provided for @leave.
  ///
  /// In en, this message translates to:
  /// **'Leave'**
  String get leave;

  /// No description provided for @studentAttendanceHistory.
  ///
  /// In en, this message translates to:
  /// **'{name} attendance history'**
  String studentAttendanceHistory(Object name);

  /// No description provided for @couldNotLoadAttendanceHistory.
  ///
  /// In en, this message translates to:
  /// **'Could not load attendance history.'**
  String get couldNotLoadAttendanceHistory;

  /// No description provided for @noAttendanceHistoryYet.
  ///
  /// In en, this message translates to:
  /// **'No attendance history yet.'**
  String get noAttendanceHistoryYet;

  /// No description provided for @close.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get close;

  /// No description provided for @previousMonth.
  ///
  /// In en, this message translates to:
  /// **'Previous month'**
  String get previousMonth;

  /// No description provided for @nextMonth.
  ///
  /// In en, this message translates to:
  /// **'Next month'**
  String get nextMonth;

  /// No description provided for @addStudentsToTrackFees.
  ///
  /// In en, this message translates to:
  /// **'Add students from Home to track monthly fees.'**
  String get addStudentsToTrackFees;

  /// No description provided for @feeHistoryFor.
  ///
  /// In en, this message translates to:
  /// **'Fee history for {name}'**
  String feeHistoryFor(Object name);

  /// No description provided for @paid.
  ///
  /// In en, this message translates to:
  /// **'Paid'**
  String get paid;

  /// No description provided for @unpaid.
  ///
  /// In en, this message translates to:
  /// **'Unpaid'**
  String get unpaid;

  /// No description provided for @studentFeeHistory.
  ///
  /// In en, this message translates to:
  /// **'{name} fee history'**
  String studentFeeHistory(Object name);

  /// No description provided for @couldNotLoadFeeHistory.
  ///
  /// In en, this message translates to:
  /// **'Could not load fee history.'**
  String get couldNotLoadFeeHistory;

  /// No description provided for @noFeeHistoryYet.
  ///
  /// In en, this message translates to:
  /// **'No fee history yet.'**
  String get noFeeHistoryYet;

  /// No description provided for @editStudent.
  ///
  /// In en, this message translates to:
  /// **'Edit Student'**
  String get editStudent;

  /// No description provided for @addStudent.
  ///
  /// In en, this message translates to:
  /// **'Add Student'**
  String get addStudent;

  /// No description provided for @studentName.
  ///
  /// In en, this message translates to:
  /// **'Student name'**
  String get studentName;

  /// No description provided for @enterStudentName.
  ///
  /// In en, this message translates to:
  /// **'Enter student name'**
  String get enterStudentName;

  /// No description provided for @nameIsRequired.
  ///
  /// In en, this message translates to:
  /// **'Name is required'**
  String get nameIsRequired;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @add.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get add;

  /// No description provided for @editStudentNamed.
  ///
  /// In en, this message translates to:
  /// **'Edit {name}'**
  String editStudentNamed(Object name);

  /// No description provided for @deleteStudentNamed.
  ///
  /// In en, this message translates to:
  /// **'Delete {name}'**
  String deleteStudentNamed(Object name);

  /// No description provided for @welcomeName.
  ///
  /// In en, this message translates to:
  /// **'Welcome, {name}'**
  String welcomeName(Object name);

  /// No description provided for @students.
  ///
  /// In en, this message translates to:
  /// **'Students'**
  String get students;

  /// No description provided for @studentCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{0 students} =1{1 student} other{{count} students}}'**
  String studentCount(int count);

  /// No description provided for @deleteStudentTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete Student'**
  String get deleteStudentTitle;

  /// No description provided for @deleteStudentQuestion.
  ///
  /// In en, this message translates to:
  /// **'Delete {name}?'**
  String deleteStudentQuestion(Object name);

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @noStudentsYet.
  ///
  /// In en, this message translates to:
  /// **'No students yet'**
  String get noStudentsYet;

  /// No description provided for @addFirstStudent.
  ///
  /// In en, this message translates to:
  /// **'Add your first student to get started'**
  String get addFirstStudent;

  /// No description provided for @welcomeToApp.
  ///
  /// In en, this message translates to:
  /// **'Welcome to Hifaz Tracker'**
  String get welcomeToApp;

  /// No description provided for @onboardingIntroduction.
  ///
  /// In en, this message translates to:
  /// **'Let’s get started. What should we call you?'**
  String get onboardingIntroduction;

  /// No description provided for @yourName.
  ///
  /// In en, this message translates to:
  /// **'Your name'**
  String get yourName;

  /// No description provided for @enterYourName.
  ///
  /// In en, this message translates to:
  /// **'Enter your name'**
  String get enterYourName;

  /// No description provided for @continueLabel.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get continueLabel;

  /// No description provided for @attendanceDistribution.
  ///
  /// In en, this message translates to:
  /// **'Attendance distribution'**
  String get attendanceDistribution;

  /// No description provided for @dailyAttendanceCounts.
  ///
  /// In en, this message translates to:
  /// **'Daily attendance counts'**
  String get dailyAttendanceCounts;

  /// No description provided for @attendancePercentageLast12Months.
  ///
  /// In en, this message translates to:
  /// **'Attendance percentage · last 12 months'**
  String get attendancePercentageLast12Months;

  /// No description provided for @noClassData.
  ///
  /// In en, this message translates to:
  /// **'No class data'**
  String get noClassData;

  /// No description provided for @classAttendanceUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Class attendance reports are not available.'**
  String get classAttendanceUnavailable;

  /// No description provided for @totalStudents.
  ///
  /// In en, this message translates to:
  /// **'Total students'**
  String get totalStudents;

  /// No description provided for @classAttendanceDistribution.
  ///
  /// In en, this message translates to:
  /// **'Class attendance distribution'**
  String get classAttendanceDistribution;

  /// No description provided for @studentAttendancePercentages.
  ///
  /// In en, this message translates to:
  /// **'Student attendance percentages'**
  String get studentAttendancePercentages;

  /// No description provided for @classAttendanceTrendLast12Months.
  ///
  /// In en, this message translates to:
  /// **'Class attendance trend · last 12 months'**
  String get classAttendanceTrendLast12Months;

  /// No description provided for @addStudentsForClassAttendance.
  ///
  /// In en, this message translates to:
  /// **'Add students to start tracking class attendance.'**
  String get addStudentsForClassAttendance;

  /// No description provided for @addStudentsForIndividualReports.
  ///
  /// In en, this message translates to:
  /// **'Add students to view individual attendance reports.'**
  String get addStudentsForIndividualReports;

  /// No description provided for @addStudentsForFeesReports.
  ///
  /// In en, this message translates to:
  /// **'Add students to view monthly fees reports.'**
  String get addStudentsForFeesReports;

  /// No description provided for @studentSelector.
  ///
  /// In en, this message translates to:
  /// **'Student'**
  String get studentSelector;

  /// No description provided for @monthlyFeeStatus.
  ///
  /// In en, this message translates to:
  /// **'Monthly fee status'**
  String get monthlyFeeStatus;

  /// No description provided for @paidUnpaidRecent12Months.
  ///
  /// In en, this message translates to:
  /// **'Paid and Unpaid · recent 12 months'**
  String get paidUnpaidRecent12Months;

  /// No description provided for @exportCanceled.
  ///
  /// In en, this message translates to:
  /// **'Export canceled.'**
  String get exportCanceled;

  /// No description provided for @pdfSaved.
  ///
  /// In en, this message translates to:
  /// **'PDF saved.'**
  String get pdfSaved;

  /// No description provided for @couldNotExportReport.
  ///
  /// In en, this message translates to:
  /// **'Could not export the report.'**
  String get couldNotExportReport;

  /// No description provided for @shareActionSelected.
  ///
  /// In en, this message translates to:
  /// **'Share action selected.'**
  String get shareActionSelected;

  /// No description provided for @sharingCanceled.
  ///
  /// In en, this message translates to:
  /// **'Sharing canceled.'**
  String get sharingCanceled;

  /// No description provided for @shareResultUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Share sheet opened; result is unavailable.'**
  String get shareResultUnavailable;

  /// No description provided for @couldNotShareReport.
  ///
  /// In en, this message translates to:
  /// **'Could not share the report.'**
  String get couldNotShareReport;

  /// No description provided for @changeMonth.
  ///
  /// In en, this message translates to:
  /// **'Change month'**
  String get changeMonth;

  /// No description provided for @attendanceSummary.
  ///
  /// In en, this message translates to:
  /// **'Attendance'**
  String get attendanceSummary;

  /// No description provided for @dailyAttendanceHistory.
  ///
  /// In en, this message translates to:
  /// **'Daily attendance history'**
  String get dailyAttendanceHistory;

  /// No description provided for @noMarkedAttendanceThisMonth.
  ///
  /// In en, this message translates to:
  /// **'No marked attendance records for this month.'**
  String get noMarkedAttendanceThisMonth;

  /// No description provided for @unmarked.
  ///
  /// In en, this message translates to:
  /// **'Unmarked'**
  String get unmarked;

  /// No description provided for @lowAttendanceBelow.
  ///
  /// In en, this message translates to:
  /// **'Low attendance · below {threshold}%'**
  String lowAttendanceBelow(Object threshold);

  /// No description provided for @noStudentsLowAttendance.
  ///
  /// In en, this message translates to:
  /// **'No students with low attendance this month.'**
  String get noStudentsLowAttendance;

  /// No description provided for @studentFeeStatus.
  ///
  /// In en, this message translates to:
  /// **'Student fee status'**
  String get studentFeeStatus;

  /// No description provided for @unpaidNoRecord.
  ///
  /// In en, this message translates to:
  /// **'Unpaid · no record saved'**
  String get unpaidNoRecord;

  /// No description provided for @savePdf.
  ///
  /// In en, this message translates to:
  /// **'Save PDF'**
  String get savePdf;

  /// No description provided for @sharePdf.
  ///
  /// In en, this message translates to:
  /// **'Share PDF'**
  String get sharePdf;

  /// No description provided for @noStudentsForReports.
  ///
  /// In en, this message translates to:
  /// **'Add students to view reports.'**
  String get noStudentsForReports;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retry;

  /// No description provided for @studentSection.
  ///
  /// In en, this message translates to:
  /// **'Student'**
  String get studentSection;

  /// No description provided for @classSection.
  ///
  /// In en, this message translates to:
  /// **'Class'**
  String get classSection;

  /// No description provided for @noChartData.
  ///
  /// In en, this message translates to:
  /// **'No chart data for this period.'**
  String get noChartData;

  /// No description provided for @settingsDescription.
  ///
  /// In en, this message translates to:
  /// **'Manage your profile, language, and appearance.'**
  String get settingsDescription;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @english.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get english;

  /// No description provided for @urdu.
  ///
  /// In en, this message translates to:
  /// **'Urdu'**
  String get urdu;

  /// No description provided for @appearance.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get appearance;

  /// No description provided for @system.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get system;

  /// No description provided for @light.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get light;

  /// No description provided for @dark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get dark;

  /// No description provided for @hafizProfile.
  ///
  /// In en, this message translates to:
  /// **'Hafiz profile'**
  String get hafizProfile;

  /// No description provided for @hafizName.
  ///
  /// In en, this message translates to:
  /// **'Hafiz name'**
  String get hafizName;

  /// No description provided for @saveName.
  ///
  /// In en, this message translates to:
  /// **'Save name'**
  String get saveName;

  /// No description provided for @nameUpdated.
  ///
  /// In en, this message translates to:
  /// **'Name updated'**
  String get nameUpdated;

  /// No description provided for @couldNotSaveName.
  ///
  /// In en, this message translates to:
  /// **'Could not save the name. Please try again.'**
  String get couldNotSaveName;

  /// No description provided for @preferencesSaveFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not save this preference. Please try again.'**
  String get preferencesSaveFailed;

  /// No description provided for @deleteNamedStudentTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete Student'**
  String get deleteNamedStudentTitle;

  /// No description provided for @deleteNamedStudentQuestion.
  ///
  /// In en, this message translates to:
  /// **'Delete {name}?'**
  String deleteNamedStudentQuestion(Object name);

  /// No description provided for @reportStudent.
  ///
  /// In en, this message translates to:
  /// **'Student: {name}'**
  String reportStudent(Object name);

  /// No description provided for @reportMonth.
  ///
  /// In en, this message translates to:
  /// **'Month: {month}'**
  String reportMonth(Object month);

  /// No description provided for @monthlyAttendanceReport.
  ///
  /// In en, this message translates to:
  /// **'Monthly Attendance Report'**
  String get monthlyAttendanceReport;

  /// No description provided for @attendanceLabel.
  ///
  /// In en, this message translates to:
  /// **'Attendance'**
  String get attendanceLabel;

  /// No description provided for @monthlyAttendanceDistribution.
  ///
  /// In en, this message translates to:
  /// **'Monthly attendance distribution'**
  String get monthlyAttendanceDistribution;

  /// No description provided for @dailyAttendanceLabel.
  ///
  /// In en, this message translates to:
  /// **'Daily attendance'**
  String get dailyAttendanceLabel;

  /// No description provided for @attendancePercentageTrend.
  ///
  /// In en, this message translates to:
  /// **'Attendance percentage trend - last 12 months'**
  String get attendancePercentageTrend;

  /// No description provided for @dateWiseAttendance.
  ///
  /// In en, this message translates to:
  /// **'Date-wise attendance'**
  String get dateWiseAttendance;

  /// No description provided for @monthlyFeesReport.
  ///
  /// In en, this message translates to:
  /// **'Monthly Fees Report'**
  String get monthlyFeesReport;

  /// No description provided for @reportTotalStudents.
  ///
  /// In en, this message translates to:
  /// **'Total students: {count}'**
  String reportTotalStudents(Object count);

  /// No description provided for @paidAndUnpaidStudents.
  ///
  /// In en, this message translates to:
  /// **'Paid and Unpaid students'**
  String get paidAndUnpaidStudents;

  /// No description provided for @recent12MonthComparison.
  ///
  /// In en, this message translates to:
  /// **'Recent 12-month comparison'**
  String get recent12MonthComparison;

  /// No description provided for @studentWiseStatus.
  ///
  /// In en, this message translates to:
  /// **'Student-wise status'**
  String get studentWiseStatus;

  /// No description provided for @noAttendanceDataThisMonth.
  ///
  /// In en, this message translates to:
  /// **'No attendance data for this month.'**
  String get noAttendanceDataThisMonth;

  /// No description provided for @noMarkedAttendanceDays.
  ///
  /// In en, this message translates to:
  /// **'No marked attendance days.'**
  String get noMarkedAttendanceDays;

  /// No description provided for @noAttendancePercentageHistory.
  ///
  /// In en, this message translates to:
  /// **'No attendance percentage history.'**
  String get noAttendancePercentageHistory;

  /// No description provided for @noStudentsToReport.
  ///
  /// In en, this message translates to:
  /// **'No students to report.'**
  String get noStudentsToReport;

  /// No description provided for @noStudentsToCompare.
  ///
  /// In en, this message translates to:
  /// **'No students to compare.'**
  String get noStudentsToCompare;

  /// No description provided for @date.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get date;

  /// No description provided for @status.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get status;

  /// No description provided for @attendancePercent.
  ///
  /// In en, this message translates to:
  /// **'Attendance %'**
  String get attendancePercent;

  /// No description provided for @nA.
  ///
  /// In en, this message translates to:
  /// **'N/A'**
  String get nA;

  /// No description provided for @savePdfReport.
  ///
  /// In en, this message translates to:
  /// **'Save PDF report'**
  String get savePdfReport;

  /// No description provided for @feesSection.
  ///
  /// In en, this message translates to:
  /// **'Fees'**
  String get feesSection;

  /// No description provided for @nameUpdatedMessage.
  ///
  /// In en, this message translates to:
  /// **'Name updated'**
  String get nameUpdatedMessage;

  /// No description provided for @applicationPreferences.
  ///
  /// In en, this message translates to:
  /// **'Application preferences'**
  String get applicationPreferences;

  /// No description provided for @settingsSaveName.
  ///
  /// In en, this message translates to:
  /// **'Save name'**
  String get settingsSaveName;

  /// No description provided for @couldNotLoadStudents.
  ///
  /// In en, this message translates to:
  /// **'Could not load students.'**
  String get couldNotLoadStudents;

  /// No description provided for @couldNotAddStudent.
  ///
  /// In en, this message translates to:
  /// **'Could not add the student.'**
  String get couldNotAddStudent;

  /// No description provided for @couldNotUpdateStudent.
  ///
  /// In en, this message translates to:
  /// **'Could not update the student.'**
  String get couldNotUpdateStudent;

  /// No description provided for @couldNotDeleteStudent.
  ///
  /// In en, this message translates to:
  /// **'Could not delete the student.'**
  String get couldNotDeleteStudent;

  /// No description provided for @couldNotLoadAttendance.
  ///
  /// In en, this message translates to:
  /// **'Could not load attendance.'**
  String get couldNotLoadAttendance;

  /// No description provided for @couldNotSaveAttendance.
  ///
  /// In en, this message translates to:
  /// **'Could not save attendance.'**
  String get couldNotSaveAttendance;

  /// No description provided for @couldNotLoadFees.
  ///
  /// In en, this message translates to:
  /// **'Could not load fee records.'**
  String get couldNotLoadFees;

  /// No description provided for @couldNotSaveFeeStatus.
  ///
  /// In en, this message translates to:
  /// **'Could not save fee status.'**
  String get couldNotSaveFeeStatus;

  /// No description provided for @couldNotLoadReports.
  ///
  /// In en, this message translates to:
  /// **'Could not load reports.'**
  String get couldNotLoadReports;

  /// No description provided for @monthJan.
  ///
  /// In en, this message translates to:
  /// **'Jan'**
  String get monthJan;

  /// No description provided for @monthFeb.
  ///
  /// In en, this message translates to:
  /// **'Feb'**
  String get monthFeb;

  /// No description provided for @monthMar.
  ///
  /// In en, this message translates to:
  /// **'Mar'**
  String get monthMar;

  /// No description provided for @monthApr.
  ///
  /// In en, this message translates to:
  /// **'Apr'**
  String get monthApr;

  /// No description provided for @monthMay.
  ///
  /// In en, this message translates to:
  /// **'May'**
  String get monthMay;

  /// No description provided for @monthJun.
  ///
  /// In en, this message translates to:
  /// **'Jun'**
  String get monthJun;

  /// No description provided for @monthJul.
  ///
  /// In en, this message translates to:
  /// **'Jul'**
  String get monthJul;

  /// No description provided for @monthAug.
  ///
  /// In en, this message translates to:
  /// **'Aug'**
  String get monthAug;

  /// No description provided for @monthSep.
  ///
  /// In en, this message translates to:
  /// **'Sep'**
  String get monthSep;

  /// No description provided for @monthOct.
  ///
  /// In en, this message translates to:
  /// **'Oct'**
  String get monthOct;

  /// No description provided for @monthNov.
  ///
  /// In en, this message translates to:
  /// **'Nov'**
  String get monthNov;

  /// No description provided for @monthDec.
  ///
  /// In en, this message translates to:
  /// **'Dec'**
  String get monthDec;

  /// No description provided for @startupLoadingTitle.
  ///
  /// In en, this message translates to:
  /// **'Starting Hifaz Tracker'**
  String get startupLoadingTitle;

  /// No description provided for @startupLoadingMessage.
  ///
  /// In en, this message translates to:
  /// **'Loading your local app data.'**
  String get startupLoadingMessage;

  /// No description provided for @startupErrorTitle.
  ///
  /// In en, this message translates to:
  /// **'Could not start the app'**
  String get startupErrorTitle;

  /// No description provided for @startupErrorPreferences.
  ///
  /// In en, this message translates to:
  /// **'Could not load app preferences. Your saved data has not been changed.'**
  String get startupErrorPreferences;

  /// No description provided for @startupErrorProfile.
  ///
  /// In en, this message translates to:
  /// **'Could not load the Hafiz profile. Your saved data has not been changed.'**
  String get startupErrorProfile;

  /// No description provided for @startupErrorDatabase.
  ///
  /// In en, this message translates to:
  /// **'Could not open local app data. Existing database records have not been changed.'**
  String get startupErrorDatabase;

  /// No description provided for @startupErrorStudents.
  ///
  /// In en, this message translates to:
  /// **'Could not load the student list. Existing records have not been changed.'**
  String get startupErrorStudents;

  /// No description provided for @startupErrorGeneric.
  ///
  /// In en, this message translates to:
  /// **'Could not finish starting the app. Your saved data has not been changed.'**
  String get startupErrorGeneric;

  /// No description provided for @startupRetry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get startupRetry;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'ur'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'ur':
      return AppLocalizationsUr();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
