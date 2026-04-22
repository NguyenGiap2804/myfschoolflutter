import 'package:flutter/material.dart';
import 'package:myfschools/core/theme/app_colors.dart';
import 'package:myfschools/data/datasources/request_controller.dart';
import 'package:myfschools/presentation/pages/view_sendreport.dart';
import 'package:myfschools/presentation/widgets/app_button.dart';

class Sendreport extends StatefulWidget {
  const Sendreport({super.key});

  @override
  State<Sendreport> createState() => _SendreportState();
}

class _SendreportState extends State<Sendreport> {
  final TextEditingController _reasonController = TextEditingController();

  String _selectedType = 'Xin nghỉ phép';
  bool _isSubmitting = false;

  final List<String> _reportTypes = const [
    'Xin nghỉ phép',
    'Hoãn thi',
    'Phúc khảo điểm',
    'Khác',
  ];

  @override
  void dispose() {
    _reasonController.dispose();
    super.dispose();
  }

  Future<void> _handleSubmit() async {
    final reason = _reasonController.text.trim();
    if (reason.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Vui lòng nhập lý do hoặc nội dung chi tiết.'),
          backgroundColor: AppColors.warning,
        ),
      );
      return;
    }

    setState(() => _isSubmitting = true);

    final request = RequestModel(
      requestID: 0,
      studentID: '',
      topic: _selectedType,
      title: 'Đơn $_selectedType',
      content: reason,
      status: 'Chờ duyệt',
      createdAt: '',
    );

    final success = await RequestController().sendRequest(request);
    if (!mounted) {
      return;
    }

    setState(() => _isSubmitting = false);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          success
              ? 'Đã gửi đơn thành công.'
              : 'Không thể gửi đơn. Vui lòng thử lại.',
        ),
        backgroundColor: success ? AppColors.success : AppColors.danger,
      ),
    );

    if (!success) {
      return;
    }

    _reasonController.clear();
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const ViewSendreport()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text(
          'Gửi đơn',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        backgroundColor: AppColors.blue,
        iconTheme: const IconThemeData(color: Colors.white),
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.history, color: Colors.white),
            tooltip: 'Xem đơn đã gửi',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const ViewSendreport()),
              );
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Loại đơn',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.grey.shade300),
              ),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<String>(
                  value: _selectedType,
                  isExpanded: true,
                  items: _reportTypes
                      .map(
                        (type) =>
                            DropdownMenuItem(value: type, child: Text(type)),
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
              'Lý do / Nội dung chi tiết',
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
                controller: _reasonController,
                maxLines: 6,
                decoration: const InputDecoration(
                  hintText: 'Nhập nội dung vào đây...',
                  border: InputBorder.none,
                  contentPadding: EdgeInsets.all(16),
                ),
              ),
            ),
            const SizedBox(height: 32),
            _isSubmitting
                ? const Center(
                    child: CircularProgressIndicator(color: AppColors.blue),
                  )
                : AppButton(title: 'Gửi đơn', onPressed: _handleSubmit),
          ],
        ),
      ),
    );
  }
}
