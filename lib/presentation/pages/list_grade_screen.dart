// ============================================================
// FILE: lib/screens/list_grade_screen.dart
// MỤC ĐÍCH: Màn hình hiển thị danh sách điểm số từ Java Web Backend.
//           Tích hợp thêm chức năng thêm mới và xóa điểm.
// ============================================================

import 'package:flutter/material.dart';
import 'package:myfschools/data/datasources/grade_controller.dart';
import 'package:myfschools/domain/entities/grade.dart';

// StatefulWidget vì màn hình cần cập nhật lại khi có thay đổi (thêm, xóa)
class ListGradeScreen extends StatefulWidget {
  const ListGradeScreen({super.key});

  @override
  State<ListGradeScreen> createState() => _ListGradeScreenState();
}

class _ListGradeScreenState extends State<ListGradeScreen> {
  // Khởi tạo Dart GradeController (KHÔNG phải sqflite DatabaseHelper)
  final GradeController _controller = GradeController();

  // Future<List<Grade>>: "Lời hứa" sẽ có dữ liệu trong tương lai.
  // late: biến chắc chắn được gán giá trị trước khi được dùng.
  late Future<List<Grade>> _futureGrades;

  // ---- Biến cho Form Thêm Mới ----
  final _formKey = GlobalKey<FormState>();
  final _studentIDCtrl = TextEditingController();
  final _subjectCtrl = TextEditingController();
  final _semesterCtrl = TextEditingController();
  final _yearCtrl = TextEditingController();
  final _scoreCtrl = TextEditingController();
  final _letterCtrl = TextEditingController();
  final _remarkCtrl = TextEditingController();
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    // Ngay khi màn hình khởi chạy, lập tức ra lệnh cho Controller
    // gọi Java Web qua mạng để lấy danh sách điểm
    _loadGrades();
  }

  // Hàm tải lại danh sách (dùng để refresh sau khi thêm/xóa)
  void _loadGrades() {
    setState(() {
      // Grap lại Future mới từ Controller => FutureBuilder sẽ hiển thị loading
      _futureGrades = _controller.fetchAllGrades();
    });
  }

  @override
  void dispose() {
    // Giải phóng bộ nhớ khi màn hình bị đóng
    _studentIDCtrl.dispose();
    _subjectCtrl.dispose();
    _semesterCtrl.dispose();
    _yearCtrl.dispose();
    _scoreCtrl.dispose();
    _letterCtrl.dispose();
    _remarkCtrl.dispose();
    super.dispose();
  }

  // ======== XỬ LÝ THÊM MỚI ========
  // Hiện BottomSheet chứa form nhập liệu
  void _showAddForm() {
    // Xóa nội dung cũ trong form
    _studentIDCtrl.clear(); _subjectCtrl.clear();
    _semesterCtrl.clear(); _yearCtrl.clear();
    _scoreCtrl.clear(); _letterCtrl.clear(); _remarkCtrl.clear();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true, // Cho phép sheet mở rộng khi bàn phím xuất hiện
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => Padding(
        // Đẩy form lên trên bàn phím khi bàn phím xuất hiện
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
          left: 20, right: 20, top: 20,
        ),
        child: SingleChildScrollView(
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text('Add New Grade', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                const SizedBox(height: 12),
                // Ô nhập mã học sinh
                _buildField(_studentIDCtrl, 'Student ID *', required: true),
                _buildField(_subjectCtrl, 'Subject Code *', required: true),
                _buildField(_semesterCtrl, 'Semester (Fall/Spring) *', required: true),
                _buildField(_yearCtrl, 'Academic Year (e.g. 2025-2026) *', required: true),
                // Ô nhập điểm số - validate phải là số
                TextFormField(
                  controller: _scoreCtrl,
                  decoration: const InputDecoration(labelText: 'Score (0-100) *'),
                  keyboardType: TextInputType.number,
                  validator: (v) {
                    if (v == null || v.isEmpty) return 'Score is required';
                    final n = double.tryParse(v);
                    if (n == null || n < 0 || n > 100) return 'Score must be 0–100';
                    return null;
                  },
                ),
                const SizedBox(height: 4),
                _buildField(_letterCtrl, 'Letter Grade (A, B+, C...)'),
                _buildField(_remarkCtrl, 'Teacher Remarks'),
                const SizedBox(height: 16),
                // Nút Submit gọi hàm _submitAdd()
                StatefulBuilder(builder: (ctx, setSt) {
                  return ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.indigo,
                      minimumSize: const Size.fromHeight(48),
                    ),
                    onPressed: _isSubmitting ? null : () => _submitAdd(setSt),
                    child: _isSubmitting
                        ? const CircularProgressIndicator(color: Colors.white)
                        : const Text('Save Grade', style: TextStyle(color: Colors.white)),
                  );
                }),
                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // Widget tái sử dụng để tạo TextField nhanh
  Widget _buildField(TextEditingController ctrl, String label, {bool required = false}) {
    return Padding(
      padding: const EdgeInsets.only(top: 4),
      child: TextFormField(
        controller: ctrl,
        decoration: InputDecoration(labelText: label),
        validator: required ? (v) => (v == null || v.isEmpty) ? '$label is required' : null : null,
      ),
    );
  }

  // Gửi dữ liệu lên Java Web qua Dart Controller
  Future<void> _submitAdd(StateSetter setSt) async {
    if (!_formKey.currentState!.validate()) return; // Kiểm tra validation

    setSt(() => _isSubmitting = true); // Bật loading

    // Tạo đối tượng Grade từ dữ liệu người dùng nhập
    final newGrade = Grade(
      gradeID: 0, // ID sẽ được SQL Server tự sinh (IDENTITY)
      studentID: _studentIDCtrl.text.trim(),
      subjectCode: _subjectCtrl.text.trim().toUpperCase(),
      semester: _semesterCtrl.text.trim(),
      academicYear: _yearCtrl.text.trim(),
      score: double.parse(_scoreCtrl.text),
      letterGrade: _letterCtrl.text.isEmpty ? null : _letterCtrl.text.trim(),
      teacherRemarks: _remarkCtrl.text.isEmpty ? null : _remarkCtrl.text.trim(),
    );

    // GỌI qua Dart GradeController -> HTTP POST -> Java GradeController -> GradeDao -> SQL Server
    final success = await _controller.addGrade(newGrade);

    setSt(() => _isSubmitting = false);

    if (success && mounted) {
      Navigator.pop(context); // Đóng form
      _loadGrades();           // Tải lại danh sách từ server
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Grade added successfully!'), backgroundColor: Colors.green),
      );
    } else if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Failed to add. Check Java server!'), backgroundColor: Colors.red),
      );
    }
  }

  // ======== XỬ LÝ XÓA ========
  Future<void> _deleteGrade(int id) async {
    // Hỏi xác nhận trước khi xóa
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Confirm Delete'),
        content: Text('Delete grade ID $id?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    // GỌI qua Dart GradeController -> HTTP GET -> Java GradeController (api_delete) -> GradeDao
    final success = await _controller.deleteGrade(id);
    if (mounted) {
      _loadGrades(); // Tải lại sau khi xóa
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(success ? 'Deleted!' : 'Delete failed!'),
          backgroundColor: success ? Colors.green : Colors.red,
        ),
      );
    }
  }

  // ======== HÀM PHỤ: Màu theo điểm chữ ========
  Color _gradeColor(String? letter) {
    if (letter == null) return Colors.grey.shade400;
    if (letter.startsWith('A')) return Colors.green.shade600;
    if (letter.startsWith('B')) return Colors.blue.shade600;
    if (letter.startsWith('C')) return Colors.orange.shade600;
    return Colors.red.shade600;
  }

  // ======== BUILD UI ========
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade100,
      appBar: AppBar(
        title: const Text(
          '🎓 Grade Management',
          style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
        ),
        backgroundColor: Colors.indigo.shade700,
        // Nút refresh để tải lại danh sách từ server
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: Colors.white),
            onPressed: _loadGrades,
            tooltip: 'Refresh from Server',
          )
        ],
      ),

      // FAB: Nút thêm mới điểm
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _showAddForm,
        backgroundColor: Colors.indigo,
        icon: const Icon(Icons.add, color: Colors.white),
        label: const Text('Add Grade', style: TextStyle(color: Colors.white)),
      ),

      // Body: FutureBuilder lắng nghe kết quả từ Java Web
      body: FutureBuilder<List<Grade>>(
        future: _futureGrades, // Future từ _controller.fetchAllGrades()

        builder: (context, snapshot) {
          // TRẠNG THÁI 1: Đang chờ phản hồi HTTP từ Java Web (Hiển thị loading)
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(color: Colors.indigo),
                  SizedBox(height: 12),
                  Text('Connecting to Java Web Server...',
                      style: TextStyle(color: Colors.grey)),
                ],
              ),
            );
          }

          // TRẠNG THÁI 2: Có lỗi (Java Web chưa chạy, IP sai, Tomcat chưa start...)
          if (snapshot.hasError) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.cloud_off, size: 64, color: Colors.red),
                  const SizedBox(height: 12),
                  Text(
                    'Cannot reach Java Backend\n(${snapshot.error})',
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: Colors.red),
                  ),
                  const SizedBox(height: 8),
                  ElevatedButton(onPressed: _loadGrades, child: const Text('Retry')),
                ],
              ),
            );
          }

          // TRẠNG THÁI 3: Server trả về danh sách rỗng
          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.inbox_outlined, size: 64, color: Colors.grey),
                  SizedBox(height: 8),
                  Text('No grades found in SQL Server.',
                      style: TextStyle(color: Colors.grey)),
                ],
              ),
            );
          }

          // TRẠNG THÁI 4: Có dữ liệu - Hiển thị danh sách
          final grades = snapshot.data!;
          return Column(
            children: [
              // Header thống kê số bản ghi
              Container(
                padding: const EdgeInsets.all(12),
                color: Colors.indigo.shade50,
                child: Row(
                  children: [
                    const Icon(Icons.storage, color: Colors.indigo),
                    const SizedBox(width: 8),
                    Text(
                      'Total: ${grades.length} records from SQL Server 2019',
                      style: const TextStyle(fontWeight: FontWeight.w600, color: Colors.indigo),
                    ),
                  ],
                ),
              ),
              // ListView hiển thị từng dòng Grade
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.fromLTRB(12, 8, 12, 80),
                  itemCount: grades.length,
                  itemBuilder: (context, index) {
                    // Lấy từng đối tượng Grade từ List
                    final grade = grades[index];

                    // Card hiển thị thông tin Grade
                    return Card(
                      margin: const EdgeInsets.only(bottom: 10),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      elevation: 2,
                      child: ListTile(
                        // Avatar tròn chứa chữ điểm (A, B+, C...)
                        leading: CircleAvatar(
                          backgroundColor: _gradeColor(grade.letterGrade),
                          child: Text(
                            grade.letterGrade ?? '?',
                            style: const TextStyle(
                                color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13),
                          ),
                        ),
                        // Tiêu đề: Mã môn học và điểm số
                        title: Text(
                          '${grade.subjectCode}  —  ${grade.score.toStringAsFixed(1)} pts',
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        // Subtitle: Mã học sinh, học kỳ, năm học
                        subtitle: Text(
                          'Student: ${grade.studentID}\n${grade.semester} | ${grade.academicYear}',
                        ),
                        isThreeLine: true,
                        // Nút xóa
                        trailing: IconButton(
                          icon: const Icon(Icons.delete_outline, color: Colors.red),
                          onPressed: () => _deleteGrade(grade.gradeID),
                          tooltip: 'Delete',
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
