import 'package:hifaz_tracker/features/attendance/data/attendance_repository.dart';
import 'package:hifaz_tracker/features/attendance/domain/attendance.dart';
import 'package:hifaz_tracker/features/fees/data/fee_repository.dart';
import 'package:hifaz_tracker/features/fees/domain/fee_record.dart';
import 'package:hifaz_tracker/features/students/data/student_repository.dart';
import 'package:hifaz_tracker/features/students/domain/student.dart';

class ReportsRepository {
  const ReportsRepository({
    required this._students,
    required this._attendance,
    required this._fees,
  });

  const ReportsRepository.empty()
    : _students = null,
      _attendance = null,
      _fees = null;

  final StudentRepository? _students;
  final AttendanceRepository? _attendance;
  final FeeRepository? _fees;

  Future<List<Student>> getStudents() async {
    final repository = _students;
    return repository == null ? const [] : repository.getAll();
  }

  Future<List<Attendance>> getAttendance({
    required DateTime startInclusive,
    required DateTime endExclusive,
  }) async {
    final repository = _attendance;
    return repository == null
        ? const []
        : repository.getForDateRange(
            startInclusive: startInclusive,
            endExclusive: endExclusive,
          );
  }

  Future<List<FeeRecord>> getFees({
    required DateTime startInclusive,
    required DateTime endExclusive,
  }) async {
    final repository = _fees;
    return repository == null
        ? const []
        : repository.getForMonthRange(
            startInclusive: startInclusive,
            endExclusive: endExclusive,
          );
  }

  Future<List<FeeRecord>> getFeeHistory(int studentId) async {
    final repository = _fees;
    return repository == null ? const [] : repository.getForStudent(studentId);
  }
}
