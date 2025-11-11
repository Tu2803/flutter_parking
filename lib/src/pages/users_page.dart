import 'package:flutter/material.dart';
import 'package:firebase_database/firebase_database.dart';
import '../services/rt_database_service.dart';
import '../models.dart';

class UsersPage extends StatefulWidget {
  const UsersPage({super.key});

  @override
  State<UsersPage> createState() => _UsersPageState();
}

class _UsersPageState extends State<UsersPage> {
  late final RealtimeDbService service;

  @override
  void initState() {
    super.initState();
    service = RealtimeDbService(FirebaseDatabase.instance);
  }

  Future<void> _showAddDialog() async {
    final name = TextEditingController();
    final password = TextEditingController();
    final balance = TextEditingController(text: '0');
    final rfid = TextEditingController();
    await showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Thêm người dùng'),
        content: SizedBox(
          width: 400,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: name,
                decoration: const InputDecoration(labelText: 'Tên hiển thị'),
              ),
              TextField(
                controller: password,
                decoration: const InputDecoration(labelText: 'Mật khẩu'),
              ),
              TextField(
                controller: balance,
                decoration: const InputDecoration(labelText: 'Số dư (VND)'),
                keyboardType: TextInputType.number,
              ),
              TextField(
                controller: rfid,
                decoration: const InputDecoration(
                  labelText: 'Mã thẻ RFID (tuỳ chọn)',
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Huỷ'),
          ),
          FilledButton(
            onPressed: () async {
              final bal = int.tryParse(balance.text.trim()) ?? 0;
              await service.addUser(
                name: name.text.trim(),
                password: password.text.trim(),
                balance: bal,
                rfidCode: rfid.text.trim().isEmpty ? null : rfid.text.trim(),
              );
              if (context.mounted) Navigator.pop(context);
            },
            child: const Text('Lưu'),
          ),
        ],
      ),
    );
  }

  Future<void> _editBalance(AppUser u) async {
    final controller = TextEditingController(text: u.balance.toString());
    await showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text('Sửa số dư • ${u.name}'),
        content: TextField(
          controller: controller,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(labelText: 'Số dư (VND)'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Huỷ'),
          ),
          FilledButton(
            onPressed: () async {
              final bal = int.tryParse(controller.text.trim()) ?? u.balance;
              await service.updateBalance(u.id, bal);
              if (context.mounted) Navigator.pop(context);
            },
            child: const Text('Lưu'),
          ),
        ],
      ),
    );
  }

  Future<void> _setRfid(AppUser u) async {
    final controller = TextEditingController(text: u.rfidCode ?? '');
    await showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text('Set RFID • ${u.name}'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(
            labelText: 'Mã thẻ RFID (để trống để xoá)',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Huỷ'),
          ),
          FilledButton(
            onPressed: () async {
              final value = controller.text.trim();
              await service.setRfid(u.id, value.isEmpty ? null : value);
              if (context.mounted) Navigator.pop(context);
            },
            child: const Text('Lưu'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                const Expanded(
                  child: Text(
                    'Danh sách người dùng',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                ),
                FilledButton.icon(
                  onPressed: _showAddDialog,
                  icon: const Icon(Icons.add),
                  label: const Text('Thêm'),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Expanded(
              child: StreamBuilder<List<AppUser>>(
                stream: service.watchUsers(),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  final users = snapshot.data ?? [];
                  if (users.isEmpty) {
                    return const Center(child: Text('Chưa có người dùng'));
                  }
                  return SingleChildScrollView(
                    child: DataTable(
                      columns: const [
                        DataColumn(label: Text('Tên')),
                        DataColumn(label: Text('Số dư')),
                        DataColumn(label: Text('Lượt ra/vào')),
                        DataColumn(label: Text('RFID')),
                        DataColumn(label: Text('Hành động')),
                      ],
                      rows: [
                        for (final u in users)
                          DataRow(
                            cells: [
                              DataCell(Text(u.name)),
                              DataCell(Text('${u.balance} đ')),
                              DataCell(Text('${u.visitCount}')),
                              DataCell(Text(u.rfidCode ?? '-')),
                              DataCell(
                                Row(
                                  children: [
                                    IconButton(
                                      onPressed: () => _editBalance(u),
                                      icon: const Icon(
                                        Icons.account_balance_wallet_outlined,
                                      ),
                                      tooltip: 'Sửa số dư',
                                    ),
                                    IconButton(
                                      onPressed: () => _setRfid(u),
                                      icon: const Icon(Icons.nfc),
                                      tooltip: 'Set RFID',
                                    ),
                                    IconButton(
                                      onPressed: () async {
                                        final ok =
                                            await showDialog<bool>(
                                              context: context,
                                              builder: (_) => AlertDialog(
                                                title: const Text(
                                                  'Xoá người dùng?',
                                                ),
                                                content: Text(
                                                  'Bạn chắc muốn xoá ${u.name}?',
                                                ),
                                                actions: [
                                                  TextButton(
                                                    onPressed: () =>
                                                        Navigator.pop(
                                                          context,
                                                          false,
                                                        ),
                                                    child: const Text('Huỷ'),
                                                  ),
                                                  FilledButton(
                                                    onPressed: () =>
                                                        Navigator.pop(
                                                          context,
                                                          true,
                                                        ),
                                                    child: const Text('Xoá'),
                                                  ),
                                                ],
                                              ),
                                            ) ??
                                            false;
                                        if (ok) await service.deleteUser(u.id);
                                      },
                                      icon: const Icon(Icons.delete_outline),
                                      tooltip: 'Xoá',
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
