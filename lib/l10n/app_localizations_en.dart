// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Hifaz Tracker';

  @override
  String get home => 'Home';

  @override
  String get attendance => 'Attendance';

  @override
  String get fees => 'Fees';

  @override
  String get reports => 'Reports';

  @override
  String get settings => 'Settings';

  @override
  String get previousDay => 'Previous day';

  @override
  String get nextDay => 'Next day';

  @override
  String get todayAttendanceSummary => 'Today\'s Attendance Summary';

  @override
  String get addStudentsToRecordAttendance =>
      'Add students from Home to record attendance.';

  @override
  String attendanceHistoryFor(Object name) {
    return 'Attendance history for $name';
  }

  @override
  String get present => 'Present';

  @override
  String get absent => 'Absent';

  @override
  String get leave => 'Leave';

  @override
  String studentAttendanceHistory(Object name) {
    return '$name attendance history';
  }

  @override
  String get couldNotLoadAttendanceHistory =>
      'Could not load attendance history.';

  @override
  String get noAttendanceHistoryYet => 'No attendance history yet.';

  @override
  String get close => 'Close';

  @override
  String get previousMonth => 'Previous month';

  @override
  String get nextMonth => 'Next month';

  @override
  String get addStudentsToTrackFees =>
      'Add students from Home to track monthly fees.';

  @override
  String feeHistoryFor(Object name) {
    return 'Fee history for $name';
  }

  @override
  String get paid => 'Paid';

  @override
  String get unpaid => 'Unpaid';

  @override
  String studentFeeHistory(Object name) {
    return '$name fee history';
  }

  @override
  String get couldNotLoadFeeHistory => 'Could not load fee history.';

  @override
  String get noFeeHistoryYet => 'No fee history yet.';

  @override
  String get editStudent => 'Edit Student';

  @override
  String get addStudent => 'Add Student';

  @override
  String get studentName => 'Student name';

  @override
  String get enterStudentName => 'Enter student name';

  @override
  String get nameIsRequired => 'Name is required';

  @override
  String get cancel => 'Cancel';

  @override
  String get save => 'Save';

  @override
  String get add => 'Add';

  @override
  String editStudentNamed(Object name) {
    return 'Edit $name';
  }

  @override
  String deleteStudentNamed(Object name) {
    return 'Delete $name';
  }

  @override
  String welcomeName(Object name) {
    return 'Welcome, $name';
  }

  @override
  String get students => 'Students';

  @override
  String studentCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count students',
      one: '1 student',
      zero: '0 students',
    );
    return '$_temp0';
  }

  @override
  String get deleteStudentTitle => 'Delete Student';

  @override
  String deleteStudentQuestion(Object name) {
    return 'Delete $name?';
  }

  @override
  String get delete => 'Delete';

  @override
  String get noStudentsYet => 'No students yet';

  @override
  String get addFirstStudent => 'Add your first student to get started';

  @override
  String get welcomeToApp => 'Welcome to Hifaz Tracker';

  @override
  String get onboardingIntroduction =>
      'Let’s get started. What should we call you?';

  @override
  String get yourName => 'Your name';

  @override
  String get enterYourName => 'Enter your name';

  @override
  String get continueLabel => 'Continue';

  @override
  String get attendanceDistribution => 'Attendance distribution';

  @override
  String get dailyAttendanceCounts => 'Daily attendance counts';

  @override
  String get attendancePercentageLast12Months =>
      'Attendance percentage · last 12 months';

  @override
  String get noClassData => 'No class data';

  @override
  String get classAttendanceUnavailable =>
      'Class attendance reports are not available.';

  @override
  String get totalStudents => 'Total students';

  @override
  String get classAttendanceDistribution => 'Class attendance distribution';

  @override
  String get studentAttendancePercentages => 'Student attendance percentages';

  @override
  String get classAttendanceTrendLast12Months =>
      'Class attendance trend · last 12 months';

  @override
  String get addStudentsForClassAttendance =>
      'Add students to start tracking class attendance.';

  @override
  String get addStudentsForIndividualReports =>
      'Add students to view individual attendance reports.';

  @override
  String get addStudentsForFeesReports =>
      'Add students to view monthly fees reports.';

  @override
  String get studentSelector => 'Student';

  @override
  String get monthlyFeeStatus => 'Monthly fee status';

  @override
  String get paidUnpaidRecent12Months => 'Paid and Unpaid · recent 12 months';

  @override
  String get exportCanceled => 'Export canceled.';

  @override
  String get pdfSaved => 'PDF saved.';

  @override
  String get couldNotExportReport => 'Could not export the report.';

  @override
  String get shareActionSelected => 'Share action selected.';

  @override
  String get sharingCanceled => 'Sharing canceled.';

  @override
  String get shareResultUnavailable =>
      'Share sheet opened; result is unavailable.';

  @override
  String get couldNotShareReport => 'Could not share the report.';

  @override
  String get changeMonth => 'Change month';

  @override
  String get attendanceSummary => 'Attendance';

  @override
  String get dailyAttendanceHistory => 'Daily attendance history';

  @override
  String get noMarkedAttendanceThisMonth =>
      'No marked attendance records for this month.';

  @override
  String get unmarked => 'Unmarked';

  @override
  String lowAttendanceBelow(Object threshold) {
    return 'Low attendance · below $threshold%';
  }

  @override
  String get noStudentsLowAttendance =>
      'No students with low attendance this month.';

  @override
  String get studentFeeStatus => 'Student fee status';

  @override
  String get unpaidNoRecord => 'Unpaid · no record saved';

  @override
  String get savePdf => 'Save PDF';

  @override
  String get sharePdf => 'Share PDF';

  @override
  String get noStudentsForReports => 'Add students to view reports.';

  @override
  String get retry => 'Retry';

  @override
  String get studentSection => 'Student';

  @override
  String get classSection => 'Class';

  @override
  String get noChartData => 'No chart data for this period.';

  @override
  String get settingsDescription =>
      'Manage your profile, language, and appearance.';

  @override
  String get language => 'Language';

  @override
  String get english => 'English';

  @override
  String get urdu => 'Urdu';

  @override
  String get appearance => 'Appearance';

  @override
  String get system => 'System';

  @override
  String get light => 'Light';

  @override
  String get dark => 'Dark';

  @override
  String get hafizProfile => 'Hafiz profile';

  @override
  String get hafizName => 'Hafiz name';

  @override
  String get saveName => 'Save name';

  @override
  String get nameUpdated => 'Name updated';

  @override
  String get couldNotSaveName => 'Could not save the name. Please try again.';

  @override
  String get preferencesSaveFailed =>
      'Could not save this preference. Please try again.';

  @override
  String get deleteNamedStudentTitle => 'Delete Student';

  @override
  String deleteNamedStudentQuestion(Object name) {
    return 'Delete $name?';
  }

  @override
  String reportStudent(Object name) {
    return 'Student: $name';
  }

  @override
  String reportMonth(Object month) {
    return 'Month: $month';
  }

  @override
  String get monthlyAttendanceReport => 'Monthly Attendance Report';

  @override
  String get attendanceLabel => 'Attendance';

  @override
  String get monthlyAttendanceDistribution => 'Monthly attendance distribution';

  @override
  String get dailyAttendanceLabel => 'Daily attendance';

  @override
  String get attendancePercentageTrend =>
      'Attendance percentage trend - last 12 months';

  @override
  String get dateWiseAttendance => 'Date-wise attendance';

  @override
  String get monthlyFeesReport => 'Monthly Fees Report';

  @override
  String reportTotalStudents(Object count) {
    return 'Total students: $count';
  }

  @override
  String get paidAndUnpaidStudents => 'Paid and Unpaid students';

  @override
  String get recent12MonthComparison => 'Recent 12-month comparison';

  @override
  String get studentWiseStatus => 'Student-wise status';

  @override
  String get noAttendanceDataThisMonth => 'No attendance data for this month.';

  @override
  String get noMarkedAttendanceDays => 'No marked attendance days.';

  @override
  String get noAttendancePercentageHistory =>
      'No attendance percentage history.';

  @override
  String get noStudentsToReport => 'No students to report.';

  @override
  String get noStudentsToCompare => 'No students to compare.';

  @override
  String get date => 'Date';

  @override
  String get status => 'Status';

  @override
  String get attendancePercent => 'Attendance %';

  @override
  String get nA => 'N/A';

  @override
  String get savePdfReport => 'Save PDF report';

  @override
  String get feesSection => 'Fees';

  @override
  String get nameUpdatedMessage => 'Name updated';

  @override
  String get applicationPreferences => 'Application preferences';

  @override
  String get settingsSaveName => 'Save name';

  @override
  String get couldNotLoadStudents => 'Could not load students.';

  @override
  String get couldNotAddStudent => 'Could not add the student.';

  @override
  String get couldNotUpdateStudent => 'Could not update the student.';

  @override
  String get couldNotDeleteStudent => 'Could not delete the student.';

  @override
  String get couldNotLoadAttendance => 'Could not load attendance.';

  @override
  String get couldNotSaveAttendance => 'Could not save attendance.';

  @override
  String get couldNotLoadFees => 'Could not load fee records.';

  @override
  String get couldNotSaveFeeStatus => 'Could not save fee status.';

  @override
  String get couldNotLoadReports => 'Could not load reports.';

  @override
  String get monthJan => 'Jan';

  @override
  String get monthFeb => 'Feb';

  @override
  String get monthMar => 'Mar';

  @override
  String get monthApr => 'Apr';

  @override
  String get monthMay => 'May';

  @override
  String get monthJun => 'Jun';

  @override
  String get monthJul => 'Jul';

  @override
  String get monthAug => 'Aug';

  @override
  String get monthSep => 'Sep';

  @override
  String get monthOct => 'Oct';

  @override
  String get monthNov => 'Nov';

  @override
  String get monthDec => 'Dec';

  @override
  String get startupLoadingTitle => 'Starting Hifaz Tracker';

  @override
  String get startupLoadingMessage => 'Loading your local app data.';

  @override
  String get startupErrorTitle => 'Could not start the app';

  @override
  String get startupErrorPreferences =>
      'Could not load app preferences. Your saved data has not been changed.';

  @override
  String get startupErrorProfile =>
      'Could not load the Hafiz profile. Your saved data has not been changed.';

  @override
  String get startupErrorDatabase =>
      'Could not open local app data. Existing database records have not been changed.';

  @override
  String get startupErrorStudents =>
      'Could not load the student list. Existing records have not been changed.';

  @override
  String get startupErrorGeneric =>
      'Could not finish starting the app. Your saved data has not been changed.';

  @override
  String get startupRetry => 'Retry';
}
