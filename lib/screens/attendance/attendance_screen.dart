import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/attendance_provider.dart';
import '../../models/attendance.dart';

class AttendanceScreen extends StatefulWidget {
  const AttendanceScreen({super.key});

  @override
  State<AttendanceScreen> createState() => _AttendanceScreenState();
}

class _AttendanceScreenState extends State<AttendanceScreen> {
  final List<String> _statusOptions = ['All', 'Present', 'Absent', 'Off', 'Half Day', 'Leave'];

  final ScrollController _scrollController = ScrollController();

  static const Color primaryGreen = Color(0xFF4CAF7A);
  static const Color headerBgStart = Color(0xFF86E8B8);
  static const Color headerBgEnd = Color(0xFFB8F0D0);
  static const Color headerDark = Color(0xFF2F3A3F);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<AttendanceProvider>().loadAttendance();
    });
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 200) {
      final provider = context.read<AttendanceProvider>();
      if (provider.hasMore && !provider.isLoading) {
        provider.loadNextPage();
      }
    }
  }

  String _formatDate(DateTime date) {
    return '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}';
  }

  Future<void> _pickDateRange() async {
    final provider = context.read<AttendanceProvider>();
    final now = DateTime.now();
    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(now.year - 1),
      lastDate: DateTime(now.year + 1),
      initialDateRange: DateTimeRange(
        start: provider.startDate ?? DateTime(now.year, now.month, 1),
        end: provider.endDate ?? now,
      ),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: Color(0xFF4CAF7A),
              onPrimary: Colors.white,
              surface: Colors.white,
              onSurface: Color(0xFF263238),
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null && mounted) {
      provider.setDateRange(picked.start, picked.end);
    }
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(
      body: Column(
        children: [
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [headerBgStart, headerBgEnd],
              ),
            ),
            padding: const EdgeInsets.fromLTRB(16, 44, 16, 18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.arrow_back, color: headerDark, size: 26),
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 8),
                  child: Text(
                    'Attendance Records',
                    style: TextStyle(
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                      color: headerDark,
                      letterSpacing: -0.3,
                      height: 1.1,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  child: Text(
                    'Overview of all employees\' attendance with filters and details',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w400,
                      color: headerDark.withValues(alpha: 0.82),
                      height: 1.4,
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                Container(
                  padding: const EdgeInsets.fromLTRB(18, 18, 18, 18),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(28),
                  ),
                  child: Consumer<AttendanceProvider>(
                    builder: (context, provider, _) {
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Wrap(
                            spacing: 14,
                            runSpacing: 14,
                            alignment: WrapAlignment.start,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              _buildCalendarButton(primaryGreen),
                              _buildStatusDropdown(primaryGreen, provider),
                              _buildClearFiltersButton(primaryGreen, provider),
                            ],
                          ),
                          const SizedBox(height: 18),
                          _buildExportButton(primaryGreen),
                        ],
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: Container(
              color: headerBgEnd,
              child: Container(
                decoration: const BoxDecoration(
                  color: Color(0xFFF4F7F6),
                  borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
                ),
                child: Column(
                  children: [
                    _buildTableHeader(headerDark),
                    Expanded(
                      child: Consumer<AttendanceProvider>(
                        builder: (context, provider, _) {
                          switch (provider.state) {
                            case AttendanceLoadState.loading:
                              return _buildLoading();
                            case AttendanceLoadState.error:
                              return _buildError(provider.error);
                            case AttendanceLoadState.empty:
                              return _buildEmpty();
                            case AttendanceLoadState.success:
                            case AttendanceLoadState.idle:
                              return _buildRecordList(provider, primaryGreen);
                          }
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCalendarButton(Color primaryGreen) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: _pickDateRange,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
          decoration: BoxDecoration(
            color: primaryGreen.withValues(alpha: 0.10),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: primaryGreen.withValues(alpha: 0.35), width: 1.5),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.calendar_month_outlined, size: 24, color: primaryGreen),
              const SizedBox(width: 10),
              Text(
                'Calendar',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                  color: primaryGreen,
                ),
              ),
              const SizedBox(width: 6),
              Icon(Icons.keyboard_arrow_down, size: 22, color: primaryGreen),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatusDropdown(Color primaryGreen, AttendanceProvider provider) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: primaryGreen.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: primaryGreen.withValues(alpha: 0.35), width: 1.5),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: provider.selectedStatus,
          isDense: true,
          icon: Icon(Icons.keyboard_arrow_down, size: 22, color: primaryGreen),
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w500,
            color: primaryGreen,
          ),
          dropdownColor: Colors.white,
          items: _statusOptions.map((String value) {
            return DropdownMenuItem<String>(
              value: value,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
                child: Text(value),
              ),
            );
          }).toList(),
          onChanged: (String? newValue) {
            if (newValue != null) {
              provider.setStatus(newValue);
            }
          },
        ),
      ),
    );
  }

  Widget _buildClearFiltersButton(Color primaryGreen, AttendanceProvider provider) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: provider.clearFilters,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 26, vertical: 14),
          decoration: BoxDecoration(
            color: primaryGreen,
            borderRadius: BorderRadius.circular(14),
          ),
          child: const Text(
            'Clear filters',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w500,
              color: Colors.white,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildExportButton(Color primaryGreen) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () {},
        borderRadius: BorderRadius.circular(14),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 14),
          decoration: BoxDecoration(
            color: primaryGreen,
            borderRadius: BorderRadius.circular(14),
          ),
          child: const Text(
            'Export All',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w500,
              color: Colors.white,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTableHeader(Color headerDark) {
    const headerTextStyle = TextStyle(
      fontSize: 15,
      fontWeight: FontWeight.w700,
      color: Colors.white,
      letterSpacing: 0.2,
    );
    final cells = [
      _buildHeaderCell('Date', headerTextStyle, 130),
      _buildHeaderCell('Status', headerTextStyle, 130),
      _buildHeaderCell('Clockin', headerTextStyle, 120),
      _buildHeaderCell('Clockout', headerTextStyle, 120),
    ];

    return Container(
      margin: const EdgeInsets.fromLTRB(16, 20, 16, 0),
      decoration: BoxDecoration(
        color: headerDark,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: IntrinsicWidth(
          child: Row(
            children: cells,
          ),
        ),
      ),
    );
  }

  Widget _buildHeaderCell(String text, TextStyle style, double width) {
    return Container(
      width: width,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 18),
      alignment: Alignment.center,
      child: Text(text, style: style, textAlign: TextAlign.center),
    );
  }

  Widget _buildLoading() {
    return const Center(
      child: Padding(
        padding: EdgeInsets.all(32),
        child: CircularProgressIndicator(color: Color(0xFF4CAF7A)),
      ),
    );
  }

  Widget _buildError(String? error) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, size: 64, color: Color(0xFFBA1A1A)),
            const SizedBox(height: 16),
            const Text(
              'Failed to load records',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: Color(0xFF2F3A3F)),
            ),
            const SizedBox(height: 8),
            Text(
              error ?? 'Something went wrong',
              style: const TextStyle(fontSize: 14, color: Color(0xFF6B6B6B)),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: const Color(0xFF4CAF7A),
                foregroundColor: Colors.white,
              ),
              onPressed: () => context.read<AttendanceProvider>().loadAttendance(),
              child: const Text('Retry'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmpty() {
    return const Center(
      child: Padding(
        padding: EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.event_busy_outlined, size: 72, color: Color(0xFFB0B0B0)),
            SizedBox(height: 16),
            Text(
              'No attendance records',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: Color(0xFF2F3A3F)),
            ),
            SizedBox(height: 8),
            Text(
              'Records will appear here when available',
              style: TextStyle(fontSize: 14, color: Color(0xFF6B6B6B)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRecordList(AttendanceProvider provider, Color primaryGreen) {
    return Stack(
      children: [
        SingleChildScrollView(
          controller: _scrollController,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Column(
            children: [
              Container(
                decoration: const BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.vertical(bottom: Radius.circular(20)),
                ),
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: IntrinsicWidth(
                    child: Column(
                      children: [
                        for (int i = 0; i < provider.records.length; i++)
                          _buildTableRow(provider.records[i], primaryGreen,
                              i == provider.records.length - 1),
                      ],
                    ),
                  ),
                ),
              ),
              if (provider.isLoading && provider.hasMore)
                const Padding(
                  padding: EdgeInsets.all(16),
                  child: Center(child: CircularProgressIndicator(color: Color(0xFF4CAF7A))),
                ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildTableRow(AttendanceRecord record, Color primaryGreen, bool isLast) {
    final cells = [
      _buildCell(
        width: 130,
        child: Text(
          _formatDate(record.date),
          style: const TextStyle(
              fontSize: 15.5, fontWeight: FontWeight.w500, color: Color(0xFF2F3A3F)),
          textAlign: TextAlign.center,
        ),
      ),
      _buildCell(
        width: 130,
        child: _buildStatusBadge(record.status),
      ),
      _buildCell(
        width: 120,
        child: Text(
          record.clockIn ?? '-',
          style: const TextStyle(
              fontSize: 15.5, height: 1.3, color: Color(0xFF2F3A3F)),
          textAlign: TextAlign.center,
        ),
      ),
      _buildCell(
        width: 120,
        child: Text(
          record.clockOut ?? '-',
          style: const TextStyle(
              fontSize: 15.5, height: 1.3, color: Color(0xFF2F3A3F)),
          textAlign: TextAlign.center,
        ),
      ),
    ];

    final hasDivider = !isLast;
    return Container(
      decoration: BoxDecoration(
        border: hasDivider
            ? const Border(bottom: BorderSide(color: Color(0xFFE3E8E6), width: 1))
            : null,
      ),
      child: IntrinsicWidth(
        child: Row(
          children: cells,
        ),
      ),
    );
  }

  Widget _buildCell({required double width, required Widget child}) {
    return Container(
      width: width,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 18),
      alignment: Alignment.center,
      child: child,
    );
  }

  Widget _buildStatusBadge(String status) {
    final lower = status.toLowerCase();
    Color bg;
    Color fg;

    switch (lower) {
      case 'present':
        bg = const Color(0xFFE8F8F0);
        fg = const Color(0xFF4CAF7A);
        break;
      case 'absent':
        bg = const Color(0xFFFFE8E8);
        fg = const Color(0xFFBA1A1A);
        break;
      case 'off':
      case 'weekoff':
      case 'week off':
        bg = const Color(0xFFF0F0F0);
        fg = const Color(0xFF757575);
        break;
      case 'half day':
      case 'halfday':
        bg = const Color(0xFFFFF3E0);
        fg = const Color(0xFFFF8F00);
        break;
      case 'leave':
        bg = const Color(0xFFE8E8FF);
        fg = const Color(0xFF6B4CFF);
        break;
      default:
        bg = const Color(0xFFE8F8F0);
        fg = const Color(0xFF4CAF7A);
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Text(
        status,
        style: TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w700,
          color: fg,
        ),
      ),
    );
  }
}
