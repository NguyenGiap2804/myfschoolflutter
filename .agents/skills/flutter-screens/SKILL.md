---
name: flutter-screens
description: Conventions viết màn hình Flutter (StatelessWidget, StatefulWidget, fetch API, hiển thị data). Đọc khi: tạo màn hình mới, viết UI, xử lý state, điều hướng.
---

# Flutter Screens — Conventions

## StatelessWidget vs StatefulWidget

| Dùng | Khi nào |
|------|---------|
| `StatelessWidget` | Chỉ hiển thị data truyền vào constructor, không fetch API |
| `StatefulWidget` | Có fetch API, form input, countdown, badge count, v.v. |

## Template: StatefulWidget với fetch API

```dart
class XxxScreen extends StatefulWidget {
  final String studentId;

  const XxxScreen({super.key, required this.studentId});

  @override
  State<XxxScreen> createState() => _XxxScreenState();
}

class _XxxScreenState extends State<XxxScreen> {
  List<XxxModel> _items = [];
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    try {
      final data = await XxxController().fetchAll();
      if (mounted) {
        setState(() {
          _items = data;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = 'Không thể tải dữ liệu. Hãy kiểm tra kết nối!';
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Tên màn hình')),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_isLoading) return const Center(child: CircularProgressIndicator());
    if (_error != null) return Center(child: Text(_error!));
    if (_items.isEmpty) return const Center(child: Text('Không có dữ liệu'));
    return ListView.builder(
      itemCount: _items.length,
      itemBuilder: (_, i) => _buildItem(_items[i]),
    );
  }

  Widget _buildItem(XxxModel item) {
    return Card(/* ... */);
  }
}
```

## Pull-to-refresh

```dart
RefreshIndicator(
  onRefresh: _loadData,
  child: ListView.builder(/* ... */),
)
```

## Điều hướng (Navigation)

```dart
// Push màn mới
Navigator.push(context,
    MaterialPageRoute(builder: (_) => XxxScreen(studentId: widget.studentId)));

// Pop về màn trước
Navigator.pop(context);

// Pop và trả result
Navigator.pop(context, true); // sau đó check result ở màn trước
```

## SnackBar thông báo

```dart
// Thành công
ScaffoldMessenger.of(context).showSnackBar(
  const SnackBar(content: Text('Đã lưu thành công!'), backgroundColor: Colors.green),
);

// Lỗi
ScaffoldMessenger.of(context).showSnackBar(
  SnackBar(content: Text('Lỗi: $message'), backgroundColor: Colors.red),
);
```

## Dialog xác nhận

```dart
final confirm = await showDialog<bool>(
  context: context,
  builder: (_) => AlertDialog(
    title: const Text('Xác nhận'),
    content: const Text('Bạn có chắc muốn xóa?'),
    actions: [
      TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Hủy')),
      TextButton(onPressed: () => Navigator.pop(context, true), child: const Text('Xóa')),
    ],
  ),
);
if (confirm == true) { /* thực hiện xóa */ }
```

## Màu sắc chuẩn của app

| Màu | Hex | Dùng cho |
|-----|-----|---------|
| Xanh chính | `0xFF3498DB` | Header, button chính |
| Xanh đậm | `0xFF2980B9` | Gradient |
| Đỏ | `0xFFE74C3C` | Xóa, cảnh báo |
| Xanh lá | `0xFF2ECC71` | Thành công, điểm số |
| Vàng | `0xFFF39C12` | Thông báo |
| Tím | `0xFF9B59B6` | Lịch thi |
| Xanh ngọc | `0xFF1ABC9C` | Điểm danh |
| Nền app | `0xFFF0F2F5` | Scaffold background |

## Style chung

```dart
// Header gradient (dùng ở đầu mọi màn chính)
decoration: const BoxDecoration(
  gradient: LinearGradient(
    colors: [Color(0xFF3498DB), Color(0xFF2980B9), Color(0xFF1F6DAD)],
  ),
  borderRadius: BorderRadius.only(
    bottomLeft: Radius.circular(32),
    bottomRight: Radius.circular(32),
  ),
),

// Card style
Card(
  elevation: 0,
  shape: RoundedRectangleBorder(
    borderRadius: BorderRadius.circular(16),
    side: BorderSide(color: Colors.grey.shade100),
  ),
)
```

## Truyền dữ liệu qua màn hình

Truyền `studentId`, `fullName`, `email` từ `AuthResult` sau login → `HomePage` constructor.  
Chỉ truyền những gì màn hình cần, không truyền toàn bộ object.
