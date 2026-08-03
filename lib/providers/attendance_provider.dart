import 'package:flutter/foundation.dart';
import '../models/attendance.dart';
import '../services/attendance_service.dart';

enum AttendanceLoadState { idle, loading, success, empty, error }

class AttendanceProvider extends ChangeNotifier {
  final AttendanceService _service = AttendanceService();

  List<AttendanceRecord> _records = [];
  AttendanceLoadState _state = AttendanceLoadState.idle;
  String? _error;
  int _currentPage = 1;
  int _totalPages = 1;
  int _total = 0;
  String? _employeeId;

  String _selectedStatus = 'All';
  DateTime? _startDate;
  DateTime? _endDate;

  List<AttendanceRecord> get records => _records;
  AttendanceLoadState get state => _state;
  String? get error => _error;
  int get currentPage => _currentPage;
  int get totalPages => _totalPages;
  int get total => _total;
  bool get isLoading => _state == AttendanceLoadState.loading;
  bool get hasMore => _currentPage < _totalPages;

  String get selectedStatus => _selectedStatus;
  DateTime? get startDate => _startDate;
  DateTime? get endDate => _endDate;

  void setEmployeeId(String? employeeId) {
    _employeeId = employeeId;
  }

  void setStatus(String status) {
    _selectedStatus = status;
    _currentPage = 1;
    loadAttendance();
  }

  void setDateRange(DateTime? start, DateTime? end) {
    _startDate = start;
    _endDate = end;
    _currentPage = 1;
    loadAttendance();
  }

  void clearFilters() {
    _selectedStatus = 'All';
    _startDate = null;
    _endDate = null;
    _currentPage = 1;
    loadAttendance();
  }

  Future<void> loadAttendance({bool append = false}) async {
    final eid = _employeeId;
    if (eid == null || eid.isEmpty) {
      if (!append) {
        _state = AttendanceLoadState.empty;
        _error = 'Employee ID not available';
        notifyListeners();
      }
      return;
    }

    if (!append) {
      _state = AttendanceLoadState.loading;
      _error = null;
      notifyListeners();
    }

    try {
      final response = await _service.getAttendance(
        page: _currentPage,
        limit: 10,
        employeeId: eid,
        startDate: _startDate != null
            ? '${_startDate!.year}-${_startDate!.month.toString().padLeft(2, '0')}-${_startDate!.day.toString().padLeft(2, '0')}'
            : null,
        endDate: _endDate != null
            ? '${_endDate!.year}-${_endDate!.month.toString().padLeft(2, '0')}-${_endDate!.day.toString().padLeft(2, '0')}'
            : null,
        status: _selectedStatus,
      );

      _totalPages = response.totalPages;
      _total = response.total;

      if (append) {
        _records = [..._records, ...response.records];
      } else {
        _records = response.records;
      }

      _state = _records.isEmpty ? AttendanceLoadState.empty : AttendanceLoadState.success;
    } catch (e) {
      _error = e.toString();
      _state = AttendanceLoadState.error;
    }

    notifyListeners();
  }

  Future<void> loadNextPage() async {
    if (_state == AttendanceLoadState.loading || !hasMore) return;
    _currentPage++;
    await loadAttendance(append: true);
  }

  Future<bool> regularizeAttendance({
    required String attendanceId,
    required String reason,
    required String clockIn,
    required String clockOut,
  }) async {
    try {
      await _service.regularizeAttendance(
        attendanceId: attendanceId,
        reason: reason,
        clockIn: clockIn,
        clockOut: clockOut,
      );
      await loadAttendance();
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }
}
