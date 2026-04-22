import 'package:flutter/material.dart';
import 'package:myfschools/core/theme/app_colors.dart';
import 'package:myfschools/data/datasources/parent_portal_controller.dart';
import 'package:myfschools/presentation/pages/parent_child_detail_page.dart';

class ParentChildrenPage extends StatefulWidget {
  const ParentChildrenPage({super.key});

  @override
  State<ParentChildrenPage> createState() => _ParentChildrenPageState();
}

class _ParentChildrenPageState extends State<ParentChildrenPage> {
  final ParentPortalController _controller = ParentPortalController();

  List<ParentChildItem> _children = [];
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadChildren();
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

    setState(() {
      _children = result.data;
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text(
          'Con của tôi',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        backgroundColor: AppColors.success,
        iconTheme: const IconThemeData(color: Colors.white),
        elevation: 0,
      ),
      body: RefreshIndicator(
        onRefresh: _loadChildren,
        color: AppColors.success,
        child: _buildBody(),
      ),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const Center(
        child: CircularProgressIndicator(color: AppColors.success),
      );
    }

    if (_error != null) {
      return ListView(
        children: [
          const SizedBox(height: 120),
          const Icon(Icons.cloud_off_rounded, size: 56, color: Colors.grey),
          const SizedBox(height: 16),
          Text(
            _error!,
            textAlign: TextAlign.center,
            style: const TextStyle(color: Colors.black54),
          ),
        ],
      );
    }

    if (_children.isEmpty) {
      return ListView(
        children: const [
          SizedBox(height: 220),
          Center(child: Text('Chưa có học sinh nào được liên kết.')),
        ],
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: _children.length,
      itemBuilder: (context, index) {
        final child = _children[index];
        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.04),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: ListTile(
            contentPadding: const EdgeInsets.all(16),
            leading: CircleAvatar(
              radius: 24,
              backgroundColor: child.attendanceWarning
                  ? AppColors.danger.withValues(alpha: 0.14)
                  : AppColors.success.withValues(alpha: 0.14),
              child: Icon(
                child.attendanceWarning
                    ? Icons.warning_amber_rounded
                    : Icons.school_rounded,
                color: child.attendanceWarning
                    ? AppColors.danger
                    : AppColors.success,
              ),
            ),
            title: Text(
              child.fullName,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            subtitle: Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('${child.studentCode} • ${child.relationshipLabel}'),
                  const SizedBox(height: 4),
                  Text(
                    'GPA ${child.currentGpa.toStringAsFixed(2)} • Vắng ${child.absentCount} buổi',
                  ),
                ],
              ),
            ),
            trailing: const Icon(Icons.chevron_right_rounded),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => ParentChildDetailPage(child: child),
                ),
              );
            },
          ),
        );
      },
    );
  }
}
