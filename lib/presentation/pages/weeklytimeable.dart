import 'package:flutter/material.dart';
import 'package:myfschools/data/datasources/schedule_controller.dart';

class Weeklytimetable extends StatefulWidget {
  final String studentId;
  const Weeklytimetable({super.key, required this.studentId});

  @override
  State<Weeklytimetable> createState() => _WeeklytimetableState();
}

class _WeeklytimetableState extends State<Weeklytimetable> {
  final ScheduleController _controller = ScheduleController();
  int _selectedDay = 2; // 2=Thứ 2, ... 8=CN

  List<ScheduleItem> _allItems = [];
  bool _isLoading = true;
  String? _error;

  // ===== TUẦN =====
  late DateTime _weekStart; // Thứ 2 đầu tuần

  final List<Map<String, dynamic>> _days = [
    {'day': 2, 'label': 'Th 2'},
    {'day': 3, 'label': 'Th 3'},
    {'day': 4, 'label': 'Th 4'},
    {'day': 5, 'label': 'Th 5'},
    {'day': 6, 'label': 'Th 6'},
    {'day': 7, 'label': 'Th 7'},
    {'day': 8, 'label': 'CN'},
  ];

  static const _slotInfo = {
    1: '7:30 - 9:50',
    2: '10:00 - 12:20',
    3: '12:50 - 15:10',
    4: '15:20 - 17:40',
  };

  @override
  void initState() {
    super.initState();
    // Tính thứ 2 đầu tuần hiện tại
    final now = DateTime.now();
    _weekStart = now.subtract(
      Duration(days: now.weekday - 1),
    ); // weekday: 1=Mon
    // Auto chọn ngày hiện tại
    final todayDay = now.weekday + 1; // weekday 1=Mon → day 2=Th2
    _selectedDay = (todayDay >= 2 && todayDay <= 8) ? todayDay : 2;
    _loadSchedule();
  }

  Future<void> _loadSchedule() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      final items = await _controller.fetchByStudent(widget.studentId);
      setState(() {
        _allItems = items;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
        _isLoading = false;
      });
    }
  }

  void _prevWeek() =>
      setState(() => _weekStart = _weekStart.subtract(const Duration(days: 7)));
  void _nextWeek() =>
      setState(() => _weekStart = _weekStart.add(const Duration(days: 7)));
  void _goToday() {
    final now = DateTime.now();
    setState(() {
      _weekStart = now.subtract(Duration(days: now.weekday - 1));
      _selectedDay = now.weekday + 1;
    });
  }

  bool get _isCurrentWeek {
    final now = DateTime.now();
    final currentWeekStart = now.subtract(Duration(days: now.weekday - 1));
    return _weekStart.year == currentWeekStart.year &&
        _weekStart.month == currentWeekStart.month &&
        _weekStart.day == currentWeekStart.day;
  }

  // Ngày tương ứng cho 1 thứ trong tuần đang chọn
  DateTime _dateForDay(int day) {
    // day: 2=Th2(+0), 3=Th3(+1), ..., 7=Th7(+5), 8=CN(+6)
    return _weekStart.add(Duration(days: day - 2));
  }

  String _formatDate(DateTime d) =>
      '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}';

  String get _weekLabel {
    final end = _weekStart.add(const Duration(days: 6));
    return '${_formatDate(_weekStart)} - ${_formatDate(end)}';
  }

  // Lọc lịch theo thứ đang chọn (CN = day 8, trong DB không có CN)
  List<ScheduleItem> get _todayItems =>
      _allItems.where((s) => s.dayOfWeek == _selectedDay).toList()
        ..sort((a, b) => a.slot.compareTo(b.slot));

  Color _slotColor(int slot) {
    switch (slot) {
      case 1:
        return const Color(0xFF3498DB);
      case 2:
        return const Color(0xFF2ECC71);
      case 3:
        return const Color(0xFFF39C12);
      case 4:
        return const Color(0xFF9B59B6);
      default:
        return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF0F2F5),
      appBar: AppBar(
        title: const Text(
          'Lịch học',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        backgroundColor: const Color(0xFF3498DB),
        iconTheme: const IconThemeData(color: Colors.white),
        elevation: 0,
        actions: [
          if (!_isCurrentWeek)
            TextButton(
              onPressed: _goToday,
              child: const Text(
                'Hôm nay',
                style: TextStyle(color: Colors.white, fontSize: 12),
              ),
            ),
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            onPressed: _loadSchedule,
          ),
        ],
      ),
      body: _isLoading
          ? const Center(
              child: CircularProgressIndicator(color: Color(0xFF3498DB)),
            )
          : _error != null
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.cloud_off, size: 48, color: Colors.red),
                  const SizedBox(height: 12),
                  Text(
                    _error!,
                    style: const TextStyle(color: Colors.red, fontSize: 12),
                  ),
                  const SizedBox(height: 12),
                  ElevatedButton.icon(
                    onPressed: _loadSchedule,
                    icon: const Icon(Icons.refresh),
                    label: const Text('Thử lại'),
                  ),
                ],
              ),
            )
          : Column(
              children: [
                // ===== WEEK SELECTOR =====
                Container(
                  color: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      IconButton(
                        onPressed: _prevWeek,
                        icon: const Icon(Icons.chevron_left_rounded, size: 28),
                        color: const Color(0xFF3498DB),
                      ),
                      GestureDetector(
                        onTap: _goToday,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: _isCurrentWeek
                                ? const Color(0xFF3498DB).withValues(alpha: 0.1)
                                : Colors.grey.shade100,
                            borderRadius: BorderRadius.circular(10),
                            border: _isCurrentWeek
                                ? Border.all(
                                    color: const Color(
                                      0xFF3498DB,
                                    ).withValues(alpha: 0.3),
                                  )
                                : null,
                          ),
                          child: Column(
                            children: [
                              Text(
                                _weekLabel,
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 15,
                                  color: _isCurrentWeek
                                      ? const Color(0xFF3498DB)
                                      : Colors.black87,
                                ),
                              ),
                              if (_isCurrentWeek)
                                const Text(
                                  'Tuần hiện tại',
                                  style: TextStyle(
                                    fontSize: 10,
                                    color: Color(0xFF3498DB),
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ),
                      IconButton(
                        onPressed: _nextWeek,
                        icon: const Icon(Icons.chevron_right_rounded, size: 28),
                        color: const Color(0xFF3498DB),
                      ),
                    ],
                  ),
                ),
                const Divider(height: 1),

                // ===== DAY SELECTOR (7 ngày) =====
                Container(
                  padding: const EdgeInsets.symmetric(
                    vertical: 10,
                    horizontal: 8,
                  ),
                  color: Colors.white,
                  child: Row(
                    children: _days.map((d) {
                      final dayNum = d['day'] as int;
                      final isSelected = _selectedDay == dayNum;
                      final date = _dateForDay(dayNum);
                      final isToday =
                          _isCurrentWeek &&
                          (DateTime.now().weekday + 1) == dayNum;
                      final count = _allItems
                          .where((s) => s.dayOfWeek == dayNum)
                          .length;
                      return Expanded(
                        child: GestureDetector(
                          onTap: () => setState(() => _selectedDay = dayNum),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            margin: const EdgeInsets.symmetric(horizontal: 2),
                            padding: const EdgeInsets.symmetric(vertical: 8),
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? const Color(0xFF3498DB)
                                  : isToday
                                  ? const Color(
                                      0xFF3498DB,
                                    ).withValues(alpha: 0.08)
                                  : Colors.transparent,
                              borderRadius: BorderRadius.circular(12),
                              boxShadow: isSelected
                                  ? [
                                      BoxShadow(
                                        color: const Color(
                                          0xFF3498DB,
                                        ).withValues(alpha: 0.3),
                                        blurRadius: 6,
                                        offset: const Offset(0, 2),
                                      ),
                                    ]
                                  : [],
                            ),
                            child: Column(
                              children: [
                                Text(
                                  d['label'] as String,
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.bold,
                                    color: isSelected
                                        ? Colors.white
                                        : Colors.grey.shade600,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  '${date.day}',
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.bold,
                                    color: isSelected
                                        ? Colors.white
                                        : isToday
                                        ? const Color(0xFF3498DB)
                                        : Colors.black87,
                                  ),
                                ),
                                const SizedBox(height: 3),
                                Container(
                                  width: 18,
                                  height: 18,
                                  decoration: BoxDecoration(
                                    color: isSelected
                                        ? Colors.white.withValues(alpha: 0.2)
                                        : count > 0
                                        ? const Color(
                                            0xFF3498DB,
                                          ).withValues(alpha: 0.1)
                                        : Colors.grey.shade100,
                                    borderRadius: BorderRadius.circular(5),
                                  ),
                                  child: Center(
                                    child: Text(
                                      '$count',
                                      style: TextStyle(
                                        fontSize: 10,
                                        fontWeight: FontWeight.bold,
                                        color: isSelected
                                            ? Colors.white
                                            : count > 0
                                            ? const Color(0xFF3498DB)
                                            : Colors.grey.shade400,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ),
                const SizedBox(height: 6),

                // ===== SCHEDULE LIST =====
                Expanded(
                  child: _todayItems.isEmpty
                      ? Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                _selectedDay == 8
                                    ? Icons.weekend_rounded
                                    : Icons.event_available_rounded,
                                size: 56,
                                color: Colors.grey.shade300,
                              ),
                              const SizedBox(height: 12),
                              Text(
                                _selectedDay == 8
                                    ? 'Chủ nhật nghỉ 🎉'
                                    : 'Không có lịch học',
                                style: TextStyle(
                                  fontSize: 16,
                                  color: Colors.grey.shade400,
                                ),
                              ),
                            ],
                          ),
                        )
                      : ListView(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          children: [
                            Padding(
                              padding: const EdgeInsets.symmetric(vertical: 6),
                              child: Text(
                                '${_todayItems.length} buổi  •  ${_days.firstWhere((d) => d['day'] == _selectedDay)['label']} ${_formatDate(_dateForDay(_selectedDay))}',
                                style: TextStyle(
                                  fontSize: 13,
                                  color: Colors.grey.shade500,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                            ...List.generate(4, (i) {
                              final slot = i + 1;
                              final item = _todayItems
                                  .where((s) => s.slot == slot)
                                  .toList();
                              return item.isEmpty
                                  ? _buildEmptySlot(slot)
                                  : _buildScheduleCard(item.first);
                            }),
                            const SizedBox(height: 20),
                          ],
                        ),
                ),
              ],
            ),
    );
  }

  Widget _buildScheduleCard(ScheduleItem item) {
    final color = _slotColor(item.slot);
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: color.withValues(alpha: 0.1),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: IntrinsicHeight(
        child: Row(
          children: [
            Container(
              width: 6,
              decoration: BoxDecoration(
                color: color,
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(16),
                  bottomLeft: Radius.circular(16),
                ),
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: color.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            'Slot ${item.slot}',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                              color: color,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          item.slotTime,
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey.shade500,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      item.subjectCode,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                    Text(
                      item.subjectName,
                      style: TextStyle(
                        fontSize: 13,
                        color: Colors.grey.shade600,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Icon(
                          Icons.room_rounded,
                          size: 15,
                          color: Colors.grey.shade400,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          item.room,
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey.shade600,
                          ),
                        ),
                        const SizedBox(width: 16),
                        Icon(
                          Icons.groups_rounded,
                          size: 15,
                          color: Colors.grey.shade400,
                        ),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            item.classCode.isNotEmpty
                                ? item.classCode
                                : item.teacher,
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.grey.shade600,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptySlot(int slot) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Row(
        children: [
          Icon(Icons.event_busy_rounded, size: 18, color: Colors.grey.shade300),
          const SizedBox(width: 10),
          Text(
            'Slot $slot  •  ${_slotInfo[slot] ?? ''}',
            style: TextStyle(fontSize: 13, color: Colors.grey.shade300),
          ),
          const Spacer(),
          Text(
            'Trống',
            style: TextStyle(fontSize: 12, color: Colors.grey.shade300),
          ),
        ],
      ),
    );
  }
}
