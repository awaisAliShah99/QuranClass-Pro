import 'dart:async';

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
  int _cacheGeneration = 0;
  Map<int, AttendanceStatus>? _todayStatuses;
  String? _todayStatusesDateKey;
  Future<Map<int, AttendanceStatus>>? _todayStatusesLoad;
  String? _todayStatusesLoadDateKey;
  Future<void>? _todayEnsureLoad;
  String? _todayEnsureLoadDateKey;
  bool _isTodayLoading = false;
  String? _todayErrorMessage;

  DateTime get selectedDate => _selectedDate;
  Map<int, AttendanceStatus> get statuses => Map.unmodifiable(_statuses);
  Map<int, AttendanceStatus>? get todayStatuses {
    final todayKey = attendanceDateKey(DateTime.now());
    final statuses = _todayStatuses;
    if (_todayStatusesDateKey != todayKey || statuses == null) {
      return null;
    }
    return Map<int, AttendanceStatus>.unmodifiable(statuses);
  }

  bool get isTodayLoading => _isTodayLoading;
  String? get todayErrorMessage => _todayErrorMessage;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  bool isSaving(int studentId) => _savingStudentIds.contains(studentId);

  void removeStudentCache(int studentId) {
    _cacheGeneration++;
    _loadRequestId++;
    _isLoading = false;
    _todayStatusesLoad = null;
    _todayStatusesLoadDateKey = null;
    _todayEnsureLoad = null;
    _todayEnsureLoadDateKey = null;
    _isTodayLoading = false;
    _statuses.remove(studentId);
    final currentTodayStatuses = _todayStatuses;
    if (currentTodayStatuses?.containsKey(studentId) == true) {
      _todayStatuses = Map<int, AttendanceStatus>.from(currentTodayStatuses!)
        ..remove(studentId);
    }
    final hasLocalRecords = _localRecords.values.any(
      (record) => record.studentId == studentId,
    );
    if (hasLocalRecords) {
      _localRecords.removeWhere((key, record) => record.studentId == studentId);
    }
    _savingStudentIds.remove(studentId);

    notifyListeners();
  }

  Future<void> ensureTodayLoaded() {
    final today = dateOnly(DateTime.now());
    final todayKey = attendanceDateKey(today);
    final generation = _cacheGeneration;
    if (todayStatuses != null) {
      return Future<void>.value();
    }
    if (_todayEnsureLoadDateKey == todayKey && _todayEnsureLoad != null) {
      return _todayEnsureLoad!;
    }

    _isTodayLoading = true;
    _todayErrorMessage = null;
    notifyListeners();

    late final Future<void> load;
    load = _loadStatusesForDate(today)
        .then<void>((statuses) {
          if (generation == _cacheGeneration) {
            _todayStatuses = statuses;
            _todayStatusesDateKey = todayKey;
            _todayErrorMessage = null;
          }
        })
        .catchError((Object _) {
          if (generation == _cacheGeneration) {
            _todayErrorMessage = 'Could not load attendance.';
          }
        })
        .whenComplete(() {
          if (identical(_todayEnsureLoad, load)) {
            _todayEnsureLoad = null;
            _todayEnsureLoadDateKey = null;
            _isTodayLoading = false;
            notifyListeners();
          }
        });
    _todayEnsureLoad = load;
    _todayEnsureLoadDateKey = todayKey;
    return load;
  }

  Future<void> selectDate(DateTime date) async {
    final requestedDate = dateOnly(date);
    final requestId = ++_loadRequestId;
    final generation = _cacheGeneration;
    _selectedDate = requestedDate;
    _statuses = {};
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final statuses = await _loadStatusesForDate(requestedDate);
      if (requestId == _loadRequestId && generation == _cacheGeneration) {
        _statuses = statuses;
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

    final generation = _cacheGeneration;
    final date = _selectedDate;
    _savingStudentIds.add(studentId);
    _errorMessage = null;
    notifyListeners();
    try {
      final dateKey = attendanceDateKey(date);
      final todayKey = attendanceDateKey(DateTime.now());
      if (dateKey == todayKey &&
          _todayStatusesLoadDateKey == todayKey &&
          _todayStatusesLoad != null) {
        try {
          await _todayStatusesLoad;
        } catch (_) {
          // A failed summary load must not prevent saving attendance.
        }
      }

      final record = _repository == null
          ? _saveLocally(studentId, date, status)
          : await _repository.save(
              studentId: studentId,
              date: date,
              status: status,
            );
      if (generation == _cacheGeneration &&
          dateKey == attendanceDateKey(_selectedDate)) {
        _statuses = {..._statuses, studentId: record.status};
      }
      if (generation == _cacheGeneration && dateKey == todayKey) {
        final cachedStatuses = todayStatuses;
        if (cachedStatuses == null) {
          _todayErrorMessage = null;
          unawaited(ensureTodayLoaded());
        } else {
          _todayStatuses = {...cachedStatuses, studentId: record.status};
          _todayErrorMessage = null;
        }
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

  Future<Map<int, AttendanceStatus>> _loadStatusesForDate(DateTime date) {
    final dateKey = attendanceDateKey(date);
    final todayKey = attendanceDateKey(DateTime.now());
    final generation = _cacheGeneration;
    if (dateKey != todayKey) {
      return _queryStatuses(date);
    }

    if (_todayStatusesDateKey == dateKey && _todayStatuses != null) {
      return Future.value(_todayStatuses);
    }
    if (_todayStatusesLoadDateKey == dateKey && _todayStatusesLoad != null) {
      return _todayStatusesLoad!;
    }

    late final Future<Map<int, AttendanceStatus>> load;
    load = _queryStatuses(date)
        .then((statuses) {
          if (generation == _cacheGeneration) {
            _todayStatuses = statuses;
            _todayStatusesDateKey = dateKey;
          }
          return statuses;
        })
        .whenComplete(() {
          if (identical(_todayStatusesLoad, load)) {
            _todayStatusesLoad = null;
            _todayStatusesLoadDateKey = null;
          }
        });
    _todayStatusesLoad = load;
    _todayStatusesLoadDateKey = dateKey;
    return load;
  }

  Future<Map<int, AttendanceStatus>> _queryStatuses(DateTime date) async {
    final records = _repository == null
        ? _localRecords.values
              .where(
                (record) =>
                    attendanceDateKey(record.date) == attendanceDateKey(date),
              )
              .toList()
        : await _repository.getForDate(date);
    return {for (final record in records) record.studentId: record.status};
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
