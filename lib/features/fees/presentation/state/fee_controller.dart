import 'package:flutter/foundation.dart';

import 'package:hifaz_tracker/features/fees/data/fee_repository.dart';
import 'package:hifaz_tracker/features/fees/domain/fee_record.dart';

class FeeController extends ChangeNotifier {
  FeeController(this._repository);
  FeeController.empty() : _repository = null;

  final FeeRepository? _repository;

  DateTime _selectedMonth = monthOnly(DateTime.now());
  Map<int, FeeStatus> _statuses = {};
  final Map<String, FeeRecord> _localRecords = {};
  final Set<int> _savingStudentIds = {};
  bool _isLoading = false;
  String? _errorMessage;
  int _loadRequestId = 0;
  int _cacheGeneration = 0;

  DateTime get selectedMonth => _selectedMonth;
  Map<int, FeeStatus> get statuses => Map.unmodifiable(_statuses);
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  bool isSaving(int studentId) => _savingStudentIds.contains(studentId);

  void removeStudentCache(int studentId) {
    _cacheGeneration++;
    _loadRequestId++;
    _isLoading = false;
    _statuses.remove(studentId);
    final hasLocalRecords = _localRecords.values.any(
      (record) => record.studentId == studentId,
    );
    if (hasLocalRecords) {
      _localRecords.removeWhere((key, record) => record.studentId == studentId);
    }
    _savingStudentIds.remove(studentId);

    notifyListeners();
  }

  Future<void> selectMonth(DateTime month) async {
    final requestedMonth = monthOnly(month);
    final requestId = ++_loadRequestId;
    final generation = _cacheGeneration;
    _selectedMonth = requestedMonth;
    _statuses = {};
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final records = _repository == null
          ? _localRecords.values
                .where(
                  (record) =>
                      feeMonthKey(record.month) == feeMonthKey(requestedMonth),
                )
                .toList()
          : await _repository.getForMonth(requestedMonth);
      if (requestId == _loadRequestId && generation == _cacheGeneration) {
        _statuses = {
          for (final record in records) record.studentId: record.status,
        };
      }
    } catch (_) {
      if (requestId == _loadRequestId) {
        _errorMessage = 'Could not load fee records.';
      }
    } finally {
      if (requestId == _loadRequestId) {
        _isLoading = false;
        notifyListeners();
      }
    }
  }

  Future<List<FeeRecord>> getStudentHistory(int studentId) {
    if (_repository != null) {
      return _repository.getForStudent(studentId);
    }
    return Future.value(
      _localRecords.values
          .where((record) => record.studentId == studentId)
          .toList()
        ..sort((a, b) => b.month.compareTo(a.month)),
    );
  }

  Future<bool> saveStatus(int studentId, FeeStatus status) async {
    if (_savingStudentIds.contains(studentId)) {
      return false;
    }

    final generation = _cacheGeneration;
    final month = _selectedMonth;
    _savingStudentIds.add(studentId);
    _errorMessage = null;
    notifyListeners();
    try {
      final record = _repository == null
          ? _saveLocally(studentId, month, status)
          : await _repository.save(
              studentId: studentId,
              month: month,
              status: status,
            );
      if (generation == _cacheGeneration &&
          feeMonthKey(month) == feeMonthKey(_selectedMonth)) {
        _statuses = {..._statuses, studentId: record.status};
      }
      return true;
    } catch (_) {
      _errorMessage = 'Could not save fee status.';
      return false;
    } finally {
      _savingStudentIds.remove(studentId);
      notifyListeners();
    }
  }

  FeeRecord _saveLocally(int studentId, DateTime month, FeeStatus status) {
    final key = '$studentId:${feeMonthKey(month)}';
    final existing = _localRecords[key];
    final now = DateTime.now();
    final record = FeeRecord(
      id: existing?.id ?? _localRecords.length + 1,
      studentId: studentId,
      month: monthOnly(month),
      status: status,
      createdAt: existing?.createdAt ?? now,
      updatedAt: now,
    );
    _localRecords[key] = record;
    return record;
  }
}
