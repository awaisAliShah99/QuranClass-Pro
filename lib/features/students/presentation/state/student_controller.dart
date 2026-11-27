import 'package:flutter/foundation.dart';

import 'package:hifaz_tracker/features/students/data/student_repository.dart';
import 'package:hifaz_tracker/features/students/domain/student.dart';

class StudentController extends ChangeNotifier {
  StudentController(this._repository);
  StudentController.empty() : _repository = null;

  final StudentRepository? _repository;

  List<Student> _students = [];
  bool _isLoading = false;
  String? _errorMessage;

  List<Student> get students => List.unmodifiable(_students);
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  Future<void> load() async {
    if (_repository == null) {
      _isLoading = false;
      notifyListeners();
      return;
    }
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _students = await _repository.getAll();
    } catch (_) {
      _errorMessage = 'Could not load students.';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> addStudent(String name) async {
    final trimmedName = name.trim();
    if (trimmedName.isEmpty) {
      return false;
    }

    if (_repository == null) {
      final now = DateTime.now();
      final student = Student(
        id: now.microsecondsSinceEpoch,
        name: trimmedName,
        createdAt: now,
        updatedAt: now,
      );
      _students = [..._students, student]
        ..sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
      _errorMessage = null;
      notifyListeners();
      return true;
    }

    try {
      final student = await _repository.insert(trimmedName);
      _students = [..._students, student]
        ..sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
      _errorMessage = null;
      notifyListeners();
      return true;
    } catch (_) {
      _errorMessage = 'Could not add the student.';
      notifyListeners();
      return false;
    }
  }

  Future<bool> updateStudent(int id, String name) async {
    final trimmedName = name.trim();
    if (trimmedName.isEmpty) {
      return false;
    }

    if (_repository == null) {
      final now = DateTime.now();
      _students = [
        for (final student in _students)
          if (student.id == id)
            student.copyWith(name: trimmedName, updatedAt: now)
          else
            student,
      ]..sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
      _errorMessage = null;
      notifyListeners();
      return true;
    }

    try {
      final updatedStudent = await _repository.update(id, trimmedName);
      _students = [
        for (final student in _students)
          if (student.id == id) updatedStudent else student,
      ]..sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
      _errorMessage = null;
      notifyListeners();
      return true;
    } catch (_) {
      _errorMessage = 'Could not update the student.';
      notifyListeners();
      return false;
    }
  }

  Future<bool> deleteStudent(int id) async {
    if (_repository == null) {
      _students = _students.where((student) => student.id != id).toList();
      _errorMessage = null;
      notifyListeners();
      return true;
    }

    try {
      await _repository.delete(id);
      _students = _students.where((student) => student.id != id).toList();
      _errorMessage = null;
      notifyListeners();
      return true;
    } catch (_) {
      _errorMessage = 'Could not delete the student.';
      notifyListeners();
      return false;
    }
  }
}
