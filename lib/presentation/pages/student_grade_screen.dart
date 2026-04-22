import 'package:flutter/material.dart';
import 'package:myfschools/data/datasources/student_portal_controller.dart';
import 'package:myfschools/domain/entities/grade.dart';

class StudentGradeScreen extends StatefulWidget {
  final String studentId;

  const StudentGradeScreen({super.key, required this.studentId});

  @override
  State<StudentGradeScreen> createState() => _StudentGradeScreenState();
}

class _StudentGradeScreenState extends State<StudentGradeScreen> {
  final StudentPortalController _controller = StudentPortalController();
  late Future<List<Grade>> _futureGrades;

  List<Grade> _allGrades = [];
  List<String> _years = [];
  String _selectedYear = '';
  String _selectedSemester = '';

  @override
  void initState() {
    super.initState();
    _loadGrades();
  }

  void _loadGrades() {
    _futureGrades = _loadGradesFuture();
    _futureGrades.then((grades) {
      if (!mounted) {
        return;
      }

      setState(() {
        _allGrades = grades;
        _years = grades.map((grade) => grade.academicYear).toSet().toList()
          ..sort((a, b) => b.compareTo(a));

        if (_years.isNotEmpty &&
            (_selectedYear.isEmpty || !_years.contains(_selectedYear))) {
          _selectedYear = _years.first;
        }

        _autoSelectSemester();
      });
    });

    setState(() {});
  }

  Future<List<Grade>> _loadGradesFuture() async {
    final result = await _controller.fetchGrades();
    if (result.isFailure) {
      throw Exception(result.error.message);
    }

    return result.data
        .map(
          (grade) => Grade(
            gradeID: grade.gradeID,
            studentID: widget.studentId,
            subjectCode: grade.subjectCode,
            semester: grade.semester,
            academicYear: grade.academicYear,
            score: grade.score,
            letterGrade: grade.letterGrade,
            gpa: grade.gpa,
            teacherRemarks: grade.teacherRemarks,
          ),
        )
        .toList();
  }

  void _autoSelectSemester() {
    final semesters = _getSemestersForYear(_selectedYear);
    if (semesters.isNotEmpty && !semesters.contains(_selectedSemester)) {
      _selectedSemester = semesters.first;
    }
  }

  List<String> _getSemestersForYear(String year) {
    final semesters = _allGrades
        .where((grade) => grade.academicYear == year)
        .map((grade) => grade.semester)
        .toSet()
        .toList();

    const order = {'Spring': 1, 'Summer': 2, 'Fall': 3};
    semesters.sort((a, b) => (order[a] ?? 0).compareTo(order[b] ?? 0));
    return semesters;
  }

  List<Grade> get _filteredGrades {
    return _allGrades
        .where(
          (grade) =>
              grade.academicYear == _selectedYear &&
              grade.semester == _selectedSemester,
        )
        .toList();
  }

  Color _gradeColor(String? letter) {
    if (letter == null) {
      return Colors.grey;
    }
    if (letter.startsWith('A')) {
      return const Color(0xFF2ECC71);
    }
    if (letter.startsWith('B')) {
      return const Color(0xFF3498DB);
    }
    if (letter.startsWith('C')) {
      return const Color(0xFFF39C12);
    }
    return const Color(0xFFE74C3C);
  }

  List<Color> _gradeGradient(String? letter) {
    if (letter == null) {
      return [Colors.grey.shade400, Colors.grey.shade600];
    }
    if (letter.startsWith('A')) {
      return [const Color(0xFF2ECC71), const Color(0xFF27AE60)];
    }
    if (letter.startsWith('B')) {
      return [const Color(0xFF3498DB), const Color(0xFF2980B9)];
    }
    if (letter.startsWith('C')) {
      return [const Color(0xFFF39C12), const Color(0xFFE67E22)];
    }
    return [const Color(0xFFE74C3C), const Color(0xFFC0392B)];
  }

  IconData _semesterIcon(String semester) {
    switch (semester) {
      case 'Spring':
        return Icons.local_florist_rounded;
      case 'Summer':
        return Icons.wb_sunny_rounded;
      case 'Fall':
        return Icons.eco_rounded;
      default:
        return Icons.calendar_month_rounded;
    }
  }

  String _semesterLabel(String semester) {
    switch (semester) {
      case 'Spring':
        return 'Xuan';
      case 'Summer':
        return 'He';
      case 'Fall':
        return 'Thu';
      default:
        return semester;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF0F2F5),
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 120,
            floating: false,
            pinned: true,
            flexibleSpace: FlexibleSpaceBar(
              title: Text(
                'Bang diem - ${widget.studentId}',
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
              background: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      Color(0xFF3498DB),
                      Color(0xFF2980B9),
                      Color(0xFF1F6DAD),
                    ],
                  ),
                ),
                child: const Center(
                  child: Padding(
                    padding: EdgeInsets.only(bottom: 30),
                    child: Icon(
                      Icons.school_rounded,
                      size: 40,
                      color: Colors.white24,
                    ),
                  ),
                ),
              ),
            ),
            actions: [
              if (_years.isNotEmpty)
                Container(
                  margin: const EdgeInsets.only(right: 8, top: 8),
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<String>(
                      value: _selectedYear,
                      icon: const Icon(
                        Icons.expand_more,
                        color: Colors.white,
                        size: 18,
                      ),
                      dropdownColor: const Color(0xFF2980B9),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                      items: _years
                          .map(
                            (year) => DropdownMenuItem<String>(
                              value: year,
                              child: Text(year),
                            ),
                          )
                          .toList(),
                      onChanged: (value) {
                        if (value == null) {
                          return;
                        }

                        setState(() {
                          _selectedYear = value;
                          _autoSelectSemester();
                        });
                      },
                    ),
                  ),
                ),
              IconButton(
                icon: const Icon(Icons.refresh_rounded, color: Colors.white),
                onPressed: _loadGrades,
              ),
            ],
          ),
          SliverToBoxAdapter(
            child: FutureBuilder<List<Grade>>(
              future: _futureGrades,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const SizedBox(
                    height: 400,
                    child: Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          CircularProgressIndicator(color: Color(0xFF3498DB)),
                          SizedBox(height: 16),
                          Text(
                            'Dang tai bang diem...',
                            style: TextStyle(color: Colors.grey),
                          ),
                        ],
                      ),
                    ),
                  );
                }

                if (snapshot.hasError) {
                  return SizedBox(
                    height: 400,
                    child: Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(
                            padding: const EdgeInsets.all(20),
                            decoration: BoxDecoration(
                              color: Colors.red.shade50,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: const Icon(
                              Icons.cloud_off_rounded,
                              size: 48,
                              color: Colors.red,
                            ),
                          ),
                          const SizedBox(height: 16),
                          Text(
                            '${snapshot.error}',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: Colors.red.shade300,
                              fontSize: 12,
                            ),
                          ),
                          const SizedBox(height: 12),
                          ElevatedButton.icon(
                            onPressed: _loadGrades,
                            icon: const Icon(Icons.refresh),
                            label: const Text('Thu lai'),
                          ),
                        ],
                      ),
                    ),
                  );
                }

                if (!snapshot.hasData || snapshot.data!.isEmpty) {
                  return const SizedBox(
                    height: 400,
                    child: Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.inbox_rounded,
                            size: 48,
                            color: Colors.grey,
                          ),
                          SizedBox(height: 12),
                          Text(
                            'Chua co diem nao.',
                            style: TextStyle(color: Colors.grey, fontSize: 16),
                          ),
                        ],
                      ),
                    ),
                  );
                }

                final semesters = _getSemestersForYear(_selectedYear);
                final filtered = _filteredGrades;
                final avgGpa = _allGrades
                        .map((grade) => grade.gpa)
                        .reduce((a, b) => a + b) /
                    _allGrades.length;
                final semGpa = filtered.isNotEmpty
                    ? filtered
                            .map((grade) => grade.gpa)
                            .reduce((a, b) => a + b) /
                        filtered.length
                    : 0.0;

                return Column(
                  children: [
                    Container(
                      margin: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.05),
                            blurRadius: 10,
                            offset: const Offset(0, 3),
                          ),
                        ],
                      ),
                      child: Row(
                        children: semesters.map((semester) {
                          final isSelected = semester == _selectedSemester;
                          final count = _allGrades
                              .where(
                                (grade) =>
                                    grade.academicYear == _selectedYear &&
                                    grade.semester == semester,
                              )
                              .length;

                          return Expanded(
                            child: GestureDetector(
                              onTap: () {
                                setState(() {
                                  _selectedSemester = semester;
                                });
                              },
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 250),
                                curve: Curves.easeOut,
                                padding:
                                    const EdgeInsets.symmetric(vertical: 12),
                                decoration: BoxDecoration(
                                  color: isSelected
                                      ? const Color(0xFF3498DB)
                                      : Colors.transparent,
                                  borderRadius: BorderRadius.circular(12),
                                  boxShadow: isSelected
                                      ? [
                                          BoxShadow(
                                            color: const Color(
                                              0xFF3498DB,
                                            ).withValues(alpha: 0.3),
                                            blurRadius: 8,
                                            offset: const Offset(0, 3),
                                          ),
                                        ]
                                      : [],
                                ),
                                child: Column(
                                  children: [
                                    Icon(
                                      _semesterIcon(semester),
                                      size: 20,
                                      color: isSelected
                                          ? Colors.white
                                          : Colors.grey.shade400,
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      _semesterLabel(semester),
                                      style: TextStyle(
                                        fontSize: 13,
                                        fontWeight: FontWeight.bold,
                                        color: isSelected
                                            ? Colors.white
                                            : Colors.grey.shade500,
                                      ),
                                    ),
                                    Text(
                                      '$count mon',
                                      style: TextStyle(
                                        fontSize: 10,
                                        color: isSelected
                                            ? Colors.white70
                                            : Colors.grey.shade400,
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
                    Container(
                      margin: const EdgeInsets.all(16),
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.05),
                            blurRadius: 10,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Row(
                        children: [
                          _statItem(
                            'So mon',
                            '${filtered.length}',
                            Icons.menu_book_rounded,
                            const Color(0xFF3498DB),
                          ),
                          _statDivider(),
                          _statItem(
                            'GPA ky',
                            semGpa.toStringAsFixed(2),
                            Icons.star_rounded,
                            const Color(0xFFF39C12),
                          ),
                          _statDivider(),
                          _statItem(
                            'GPA tong',
                            avgGpa.toStringAsFixed(2),
                            Icons.emoji_events_rounded,
                            const Color(0xFF9B59B6),
                          ),
                        ],
                      ),
                    ),
                    if (filtered.isEmpty)
                      Container(
                        height: 200,
                        alignment: Alignment.center,
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.inbox_rounded,
                              size: 48,
                              color: Colors.grey.shade300,
                            ),
                            const SizedBox(height: 12),
                            Text(
                              'Chua co diem ky ${_semesterLabel(_selectedSemester)}',
                              style: TextStyle(
                                color: Colors.grey.shade400,
                                fontSize: 14,
                              ),
                            ),
                          ],
                        ),
                      )
                    else
                      ...filtered.map(_buildGradeCard),
                    const SizedBox(height: 20),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _statItem(String label, String value, IconData icon, Color color) {
    return Expanded(
      child: Column(
        children: [
          Icon(icon, color: color, size: 22),
          const SizedBox(height: 6),
          Text(
            value,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          Text(
            label,
            style: TextStyle(fontSize: 11, color: Colors.grey.shade500),
          ),
        ],
      ),
    );
  }

  Widget _statDivider() {
    return Container(width: 1, height: 36, color: Colors.grey.shade200);
  }

  Widget _buildGradeCard(Grade grade) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 5),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: _gradeGradient(grade.letterGrade),
                ),
                borderRadius: BorderRadius.circular(14),
                boxShadow: [
                  BoxShadow(
                    color: _gradeColor(
                      grade.letterGrade,
                    ).withValues(alpha: 0.3),
                    blurRadius: 8,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: Center(
                child: Text(
                  grade.letterGrade ?? '?',
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        grade.subjectCode,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 15,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: _gradeColor(
                            grade.letterGrade,
                          ).withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          '${grade.score.toStringAsFixed(1)} pts',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: _gradeColor(grade.letterGrade),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'GPA: ${grade.gpa.toStringAsFixed(1)}',
                    style: TextStyle(
                      color: Colors.grey.shade500,
                      fontSize: 12,
                    ),
                  ),
                  if (grade.teacherRemarks != null &&
                      grade.teacherRemarks!.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Text(
                        'Nhan xet: ${grade.teacherRemarks}',
                        style: TextStyle(
                          fontSize: 11,
                          color: Colors.grey.shade400,
                          fontStyle: FontStyle.italic,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
