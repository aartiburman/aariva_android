class AttendanceRecord {
  final String id;
  final DateTime date;
  final String status;
  final String? clockIn;
  final String? clockOut;
  final String? workingHours;
  final String? tag;
  final bool isWfh;
  final String markedBy;
  final String? employeeId;
  final String? regularizationStatus;

  AttendanceRecord({
    required this.id,
    required this.date,
    required this.status,
    this.clockIn,
    this.clockOut,
    this.workingHours,
    this.tag,
    this.isWfh = false,
    this.markedBy = 'Self',
    this.employeeId,
    this.regularizationStatus,
  });

  factory AttendanceRecord.fromJson(Map<String, dynamic> json) {
    String? str(dynamic v) => v is String ? v : v?.toString();

    return AttendanceRecord(
      id: str(json['_id']) ?? str(json['id']) ?? str(json['attendance_id']) ?? '',
      date: DateTime.tryParse(str(json['date']) ?? str(json['attendance_date']) ?? '') ?? DateTime.now(),
      status: str(json['status']) ?? 'Present',
      clockIn: str(json['clockIn']) ?? str(json['clock_in']) ?? str(json['checkIn']) ?? str(json['check_in']),
      clockOut: str(json['clockOut']) ?? str(json['clock_out']) ?? str(json['checkOut']) ?? str(json['check_out']),
      workingHours: str(json['workingHours']) ?? str(json['working_hours']) ?? str(json['totalHours']) ?? str(json['total_hours']),
      tag: str(json['tag']) ?? str(json['attendanceTag']),
      isWfh: json['isWFH'] == true || json['is_wfh'] == true || json['wfh'] == true || json['isWfh'] == true,
      markedBy: str(json['markedBy']) ?? str(json['marked_by']) ?? str(json['markedByType']) ?? 'Self',
      employeeId: str(json['employeeId']) ?? str(json['employee_id']),
      regularizationStatus: str(json['regularizationStatus']) ?? str(json['regularization_status']),
    );
  }
}

class AttendanceResponse {
  final List<AttendanceRecord> records;
  final int total;
  final int page;
  final int limit;
  final int totalPages;

  AttendanceResponse({
    required this.records,
    required this.total,
    required this.page,
    required this.limit,
    required this.totalPages,
  });

  factory AttendanceResponse.fromJson(Map<String, dynamic> json) {
    final data = json['data'] as List<dynamic>? ??
        json['records'] as List<dynamic>? ??
        json['attendance'] as List<dynamic>? ??
        [];

    final pagination = json['pagination'] as Map<String, dynamic>? ??
        json['meta'] as Map<String, dynamic>? ??
        {};

    return AttendanceResponse(
      records: data.map((e) => AttendanceRecord.fromJson(e as Map<String, dynamic>)).toList(),
      total: (json['total'] as num?)?.toInt() ??
          (pagination['total'] as num?)?.toInt() ??
          data.length,
      page: (json['page'] as num?)?.toInt() ??
          (pagination['page'] as num?)?.toInt() ??
          (pagination['currentPage'] as num?)?.toInt() ??
          1,
      limit: (json['limit'] as num?)?.toInt() ??
          (pagination['limit'] as num?)?.toInt() ??
          (pagination['perPage'] as num?)?.toInt() ??
          10,
      totalPages: (json['totalPages'] as num?)?.toInt() ??
          (pagination['totalPages'] as num?)?.toInt() ??
          (pagination['lastPage'] as num?)?.toInt() ??
          1,
    );
  }
}
