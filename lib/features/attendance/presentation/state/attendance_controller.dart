import 'package:flutter/foundation.dart';

import 'package:hifaz_tracker/features/attendance/data/attendance_repository.dart';
import 'package:hifaz_tracker/features/attendance/domain/attendance.dart';

class AttendanceController extends ChangeNotifier {
  AttendanceController(this._repository);
  AttendanceController.empty() : _repository = null;

  final AttendanceRepository? _repository;

  DateTime _selectedDate = dateOnly(DateTime.now());
  Map<int, AttendanceStatus> _statuses = {};
  final Map<String, Attendance> _localRecords = {};
  final Set<int> _savingStudentIds = {};
  bool _isLoading = false;
  String? _errorMessage;
  int _loadRequestId = 0;

  DateTime get selectedDate => _selectedDate;
  Map<int, AttendanceStatus> get statuses => Map.unmodifiable(_statuses);
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  bool isSaving(int studentId) => _savingStudentIds.contains(studentId);

  Future<void> selectDate(DateTime date) async {
    final requestedDate = dateOnly(date);
    final requestId = ++_loadRequestId;
    _selectedDate = requestedDate;
    _statuses = {};
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final records = _repository == null
          ? _localRecords.values
                .where(
                  (record) =>
                      attendanceDateKey(record.date) ==
                      attendanceDateKey(requestedDate),
                )
                .toList()
          : await _repository.getForDate(requestedDate);
      if (requestId == _loadRequestId) {
        _statuses = {
          for (final record in records) record.studentId: record.status,
        };
      }
    } catch (_) {
      if (requestId == _loadRequestId) {
        _errorMessage = 'Could not load attendance.';
      }
    } finally {
      if (requestId == _loadRequestId) {
        _isLoading = false;
        notifyListeners();
      }
    }
  }

  Future<List<Attendance>> getStudentHistory(int studentId) {
    if (_repository != null) {
      return _repository.getForStudent(studentId);
    }
    return Future.value(
      _localRecords.values
          .where((record) => record.studentId == studentId)
          .toList()
        ..sort((a, b) => b.date.compareTo(a.date)),
    );
  }

  Future<bool> saveStatus(int studentId, AttendanceStatus status) async {
    if (_savingStudentIds.contains(studentId)) {
      return false;
    }

    final date = _selectedDate;
    _savingStudentIds.add(studentId);
    _errorMessage = null;
    notifyListeners();
    try {
      final record = _repository == null
          ? _saveLocally(studentId, date, status)
          : await _repository.save(
              studentId: studentId,
              date: date,
              status: status,
            );
      if (attendanceDateKey(date) == attendanceDateKey(_selectedDate)) {
        _statuses = {..._statuses, studentId: record.status};
      }
      return true;
    } catch (_) {
      _errorMessage = 'Could not save attendance.';
      return false;
    } finally {
      _savingStudentIds.remove(studentId);
      notifyListeners();
    }
  }

  Attendance _saveLocally(
    int studentId,
    DateTime date,
    AttendanceStatus status,
  ) {
    final key = '$studentId:${attendanceDateKey(date)}';
    final existing = _localRecords[key];
    final now = DateTime.now();
    final record = Attendance(
      id: existing?.id ?? _localRecords.length + 1,
      studentId: studentId,
      date: dateOnly(date),
      status: status,
      createdAt: existing?.createdAt ?? now,
      updatedAt: now,
    );
    _localRecords[key] = record;
    return record;
  }
}
