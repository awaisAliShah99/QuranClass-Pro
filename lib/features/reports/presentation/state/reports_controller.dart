import 'package:flutter/foundation.dart';

import 'package:hifaz_tracker/features/attendance/domain/attendance.dart';
import 'package:hifaz_tracker/features/fees/domain/fee_record.dart';
import 'package:hifaz_tracker/features/reports/data/reports_repository.dart';
import 'package:hifaz_tracker/features/reports/domain/report_models.dart';
import 'package:hifaz_tracker/features/students/domain/student.dart';

enum ReportsSection { individual, overall, fees }

class ReportsController extends ChangeNotifier {
  ReportsController(this._repository);
  ReportsController.empty() : _repository = const ReportsRepository.empty();

  final ReportsRepository _repository;

  DateTime _selectedMonth = ReportCalculator.normalizeMonth(DateTime.now());
  ReportsSection _selectedSection = ReportsSection.individual;
  int? _selectedStudentId;
  List<Student> _students = const [];
  List<Attendance> _attendanceRecords = const [];
  List<FeeRecord> _feeRecords = const [];
  IndividualAttendanceReport? _individualReport;
  OverallAttendanceReport? _overallReport;
  MonthlyFeesReport? _feesReport;
  bool _isLoading = false;
  String? _errorMessage;
  int _loadRequestId = 0;
  int _cacheGeneration = 0;

  DateTime get selectedMonth => _selectedMonth;
  ReportsSection get selectedSection => _selectedSection;
  int? get selectedStudentId => _selectedStudentId;
  List<Student> get students => List.unmodifiable(_students);
  IndividualAttendanceReport? get individualReport => _individualReport;
  OverallAttendanceReport? get overallReport => _overallReport;
  MonthlyFeesReport? get feesReport => _feesReport;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  DateTime get firstAvailableMonth =>
      ReportCalculator.historyStart(DateTime.now());
  DateTime get currentMonth => ReportCalculator.normalizeMonth(DateTime.now());

  void removeStudentCache(int studentId) {
    _cacheGeneration++;
    _loadRequestId++;
    _isLoading = false;
    final studentsChanged = _students.any((student) => student.id == studentId);
    if (studentsChanged) {
      _students = _students
          .where((student) => student.id != studentId)
          .toList(growable: false);
    }
    final attendanceChanged = _attendanceRecords.any(
      (record) => record.studentId == studentId,
    );
    if (attendanceChanged) {
      _attendanceRecords = _attendanceRecords
          .where((record) => record.studentId != studentId)
          .toList(growable: false);
    }
    final feesChanged = _feeRecords.any(
      (record) => record.studentId == studentId,
    );
    if (feesChanged) {
      _feeRecords = _feeRecords
          .where((record) => record.studentId != studentId)
          .toList(growable: false);
    }

    if (studentsChanged || attendanceChanged || feesChanged) {
      if (!_students.any((student) => student.id == _selectedStudentId)) {
        _selectedStudentId = _students.isEmpty ? null : _students.first.id;
      }
      _rebuildReports(DateTime.now());
    }
    notifyListeners();
  }

  Future<void> refresh() async {
    final requestId = ++_loadRequestId;
    final generation = _cacheGeneration;
    final now = DateTime.now();
    final month = ReportCalculator.normalizeMonth(now);
    final start = ReportCalculator.historyStart(month);
    final end = DateTime(month.year, month.month + 1);
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final students = await _repository.getStudents();
      final attendance = await _repository.getAttendance(
        startInclusive: start,
        endExclusive: end,
      );
      final fees = await _repository.getFees(
        startInclusive: start,
        endExclusive: end,
      );
      if (requestId != _loadRequestId || generation != _cacheGeneration) {
        return;
      }

      _students = students;
      _attendanceRecords = attendance;
      _feeRecords = fees;
      if (!_isMonthAvailable(_selectedMonth)) {
        _selectedMonth = month;
      }
      if (!_students.any((student) => student.id == _selectedStudentId)) {
        _selectedStudentId = _students.isEmpty ? null : _students.first.id;
      }
      _rebuildReports(now);
    } catch (_) {
      if (requestId == _loadRequestId) {
        _errorMessage = 'Could not load reports.';
      }
    } finally {
      if (requestId == _loadRequestId) {
        _isLoading = false;
        notifyListeners();
      }
    }
  }

  void selectSection(ReportsSection section) {
    if (_selectedSection == section) {
      return;
    }
    _selectedSection = section;
    notifyListeners();
  }

  void selectStudent(int? studentId) {
    if (studentId != null &&
        !_students.any((student) => student.id == studentId)) {
      return;
    }
    if (_selectedStudentId == studentId) {
      return;
    }
    _selectedStudentId = studentId;
    _rebuildReports(DateTime.now());
    notifyListeners();
  }

  void selectMonth(DateTime month) {
    final requestedMonth = ReportCalculator.normalizeMonth(month);
    if (!_isMonthAvailable(requestedMonth)) {
      return;
    }
    if (requestedMonth.year == _selectedMonth.year &&
        requestedMonth.month == _selectedMonth.month) {
      return;
    }

    _selectedMonth = requestedMonth;
    _rebuildReports(DateTime.now());
    notifyListeners();
  }

  Future<List<FeeRecord>> getFeeHistory(int studentId) =>
      _repository.getFeeHistory(studentId);

  bool _isMonthAvailable(DateTime month) {
    final normalized = ReportCalculator.normalizeMonth(month);
    final first = firstAvailableMonth;
    final last = currentMonth;
    return !normalized.isBefore(first) && !normalized.isAfter(last);
  }

  void _rebuildReports(DateTime now) {
    final selectedMonth = _selectedMonth;
    Student? selectedStudent;
    for (final student in _students) {
      if (student.id == _selectedStudentId) {
        selectedStudent = student;
        break;
      }
    }
    _individualReport = selectedStudent == null
        ? null
        : ReportCalculator.individualAttendance(
            student: selectedStudent,
            month: selectedMonth,
            records: _attendanceRecords,
            today: now,
          );
    _overallReport = ReportCalculator.overallAttendance(
      students: _students,
      month: selectedMonth,
      records: _attendanceRecords,
      today: now,
    );
    _feesReport = ReportCalculator.monthlyFees(
      students: _students,
      month: selectedMonth,
      records: _feeRecords,
      today: now,
    );
  }
}
