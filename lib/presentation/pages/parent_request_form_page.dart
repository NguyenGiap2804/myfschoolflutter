import 'package:flutter/material.dart';
import 'package:myfschools/core/theme/app_colors.dart';
import 'package:myfschools/data/datasources/parent_portal_controller.dart';
import 'package:myfschools/presentation/widgets/app_button.dart';

class ParentRequestFormPage extends StatefulWidget {
  final ParentChildItem? initialChild;

  const ParentRequestFormPage({super.key, this.initialChild});

  @override
  State<ParentRequestFormPage> createState() => _ParentRequestFormPageState();
}

class _ParentRequestFormPageState extends State<ParentRequestFormPage> {
  final ParentPortalController _controller = ParentPortalController();
  final TextEditingController _contentController = TextEditingController();

  final List<String> _requestTypes = const [
    'Xin nghỉ phép',
    'Hoãn thi',
    'Phúc khảo điểm',
    'Khác',
  ];

  List<ParentChildItem> _children = [];
  ParentChildItem? _selectedChild;
  String _selectedType = 'Xin nghỉ phép';
  bool _isLoading = true;
  bool _isSubmitting = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadChildren();
  }

  @override
  void dispose() {
    _contentController.dispose();
    super.dispose();
  }

  Future<void> _loadChildren() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    final result = await _controller.fetchChildren();
    if (!mounted) {
      return;
    }

    if (result.isFailure) {
      setState(() {
        _children = [];
        _error = result.error.message;
        _isLoading = false;
      });
      return;
    }

    final children = result.data;
    ParentChildItem? selected = widget.initialChild;
    if (selected == null && children.isNotEmpty) {
      selected = children.first;
    }

    setState(() {
      _children = children;
      _selectedChild = selected;
      _isLoading = false;
    });
  }

  Future<void> _submit() async {
    final child = _selectedChild;
    final content = _contentController.text.trim();
    if (child == null) {
      _showSnackBar('Vui lòng chọn học sinh.', AppColors.warning);
      return;
    }
    if (content.isEmpty) {
      _showSnackBar('Vui lòng nhập nội dung chi tiết.', AppColors.warning);
      return;
    }

    setState(() => _isSubmitting = true);
    final result = await _controller.createRequest(
      studentId: child.studentId,
      requestType: _selectedType,
      title: 'Đơn $_selectedType cho ${child.fullName}',
      content: content,
    );
    if (!mounted) {
      return;
    }

    setState(() => _isSubmitting = false);

    if (result.isFailure) {
      _showSnackBar(result.error.message, AppColors.danger);
      return;
    }

    _showSnackBar('Đã gửi đơn thành công.', AppColors.success);
    Navigator.pop(context, true);
  }

  void _showSnackBar(String message, Color color) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message), backgroundColor: color));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text(
          'Gửi đơn cho học sinh',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        backgroundColor: AppColors.success,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: _isLoading
          ? const Center(
              child: CircularProgressIndicator(color: AppColors.success),
            )
          : SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (_error != null) ...[
                    Text(
                      _error!,
                      style: const TextStyle(color: AppColors.danger),
                    ),
                    const SizedBox(height: 16),
                  ],
                  const Text(
                    'Học sinh',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.grey.shade300),
                    ),
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<int>(
                        value: _selectedChild?.studentId,
                        isExpanded: true,
                        items: _children.map((child) {
                          return DropdownMenuItem<int>(
                            value: child.studentId,
                            child: Text(
                              '${child.fullName} (${child.studentCode})',
                            ),
                          );
                        }).toList(),
                        onChanged: (value) {
                          setState(() {
                            _selectedChild = _children.firstWhere(
                              (child) => child.studentId == value,
                            );
                          });
                        },
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  const Text(
                    'Loại đơn',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.grey.shade300),
                    ),
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<String>(
                        value: _selectedType,
                        isExpanded: true,
                        items: _requestTypes
                            .map(
                              (type) => DropdownMenuItem(
                                value: type,
                                child: Text(type),
                              ),
                            )
                            .toList(),
                        onChanged: (value) {
                          if (value == null) {
                            return;
                          }
                          setState(() => _selectedType = value);
                        },
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  const Text(
                    'Nội dung',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.grey.shade300),
                    ),
                    child: TextField(
                      controller: _contentController,
                      maxLines: 6,
                      decoration: const InputDecoration(
                        hintText: 'Nhập chi tiết nội dung đơn...',
                        border: InputBorder.none,
                        contentPadding: EdgeInsets.all(16),
                      ),
                    ),
                  ),
                  const SizedBox(height: 32),
                  _isSubmitting
                      ? const Center(
                          child: CircularProgressIndicator(
                            color: AppColors.success,
                          ),
                        )
                      : AppButton(title: 'Gửi đơn', onPressed: _submit),
                ],
              ),
            ),
    );
  }
}
